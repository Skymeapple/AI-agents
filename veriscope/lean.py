"""The one place that runs Lean and decides whether to believe it.

``formalize``, ``theoryforge``, ``ladder`` and ``leanpaper`` each had their own
copy of this. They keep their proof strategies; finding Lean, running it and
accepting its verdict happen here.

* **Running.** Elaborating a file can run code, so Lean gets only the variables
  it needs (an API key in the caller's environment stays out of reach), and a
  timeout kills the whole process group: under ``lake env`` Lean is a child of
  lake and would otherwise keep running. This is not a sandbox.
* **Accepting.** An allowlist of axioms, never a blocklist. Since Lean 4.29
  ``native_decide`` adds an axiom named after the theorem
  (``t._native.native_decide.ax_1_1``), which a list of known bad names misses.
* **Checking twice.** :func:`second_kernel` hands the compiled proof to nanoda,
  a kernel written in Rust that shares no code with Lean's own.
"""

from __future__ import annotations

import functools
import json
import os
import re
import shutil
import signal
import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

STANDARD_AXIOMS = frozenset({"propext", "Classical.choice", "Quot.sound"})
_ENV_KEEP = {"PATH", "HOME", "TMPDIR", "LANG", "LC_ALL"}
_ENV_KEEP_PREFIXES = ("ELAN_", "LAKE_", "LEAN_")


@dataclass(frozen=True)
class Completed:
    returncode: int | None  # None after a timeout
    stdout: str
    stderr: str

    @property
    def timed_out(self) -> bool:
        return self.returncode is None


def clean_env(**extra: str) -> dict[str, str]:
    env = {k: v for k, v in os.environ.items()
           if k in _ENV_KEEP or k.startswith(_ENV_KEEP_PREFIXES)}
    return {**env, **extra}


def run(cmd: list[str], timeout: float, cwd: str | Path | None = None,
        env: dict[str, str] | None = None) -> Completed:
    """Run a Lean tool with a clean environment; on timeout kill its children too."""
    proc = subprocess.Popen(cmd, cwd=cwd, env=clean_env() if env is None else env,
                            text=True, encoding="utf-8", stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, start_new_session=True)
    try:
        out, err = proc.communicate(timeout=timeout)
    except subprocess.TimeoutExpired:
        os.killpg(proc.pid, signal.SIGKILL)
        proc.communicate()
        return Completed(None, "", "timeout")
    return Completed(proc.returncode, out, err)


@functools.lru_cache(maxsize=None)
def works(path: str) -> bool:
    """An executable called lean is not enough: an elan shim with no toolchain
    installed exists, but tries to download one and fails."""
    try:
        p = run([path, "--version"], timeout=30)
    except OSError:
        return False
    return p.returncode == 0 and "Lean (version 4" in p.stdout


def find_lean(*env_vars: str) -> str | None:
    """The first working Lean 4: the named variables, PATH, then elan's default."""
    candidates = [os.environ.get(v) for v in env_vars]
    candidates += [shutil.which("lean"), str(Path.home() / ".elan" / "bin" / "lean")]
    return next((c for c in candidates if c and Path(c).is_file() and works(c)), None)


def strict_accept(output: str, name: str, start: int = 1,
                  end: float = float("inf")) -> tuple[bool, str]:
    """Accept theorem ``name`` (source lines start..end) from Lean's output.

    Requires no Lean error inside the theorem, an axiom report, and every axiom
    standard. ``#print axioms`` alone is not enough: when the kernel rejects a
    proof it can add the theorem as an axiom of itself, which shows no
    ``sorryAx``.
    """
    errs = [int(m.group(1)) for m in re.finditer(r"^[^\n:]*\.lean:(\d+):\d+: error", output, re.M)]
    if any(start <= e <= end for e in errs):
        return False, "Lean error inside the theorem"
    return axioms_accept(output, name)


def axioms_accept(output: str, name: str) -> tuple[bool, str]:
    """The axiom half of :func:`strict_accept`, for a theorem known to have compiled."""
    m = re.search(rf"'{re.escape(name)}' depends on axioms: \[(.*?)\]", output, re.S)
    if m:
        ax = {a.strip() for a in m.group(1).replace("\n", " ").split(",") if a.strip()}
        bad = ax - STANDARD_AXIOMS
        return (not bad), ("ok" if not bad else f"non-standard axioms {sorted(bad)}")
    if re.search(rf"'{re.escape(name)}' does not depend on any axioms", output):
        return True, "ok"
    return False, "no axiom report"


def second_kernel(lean: str, module: str, olean_dir: Path, theorems: Iterable[str],
                  timeout: float = 120.0) -> tuple[bool | None, str]:
    """Re-check compiled theorems with nanoda. ``None`` if the toolchain lacks it."""
    prefix = run([lean, "--print-prefix"], timeout=30, cwd=tempfile.gettempdir()).stdout.strip()
    export, nanoda = (Path(prefix) / "bin" / t for t in ("leanexport", "nanoda_bin"))
    if not (export.is_file() and nanoda.is_file()):
        return None, "this toolchain does not ship leanexport and nanoda_bin"
    p = run([str(export), module, "--", *theorems], timeout,
            env=clean_env(LEAN_PATH=str(olean_dir), PATH=f"{export.parent}{os.pathsep}{os.environ.get('PATH', '')}"))
    if p.returncode != 0:
        return False, f"export failed: {p.stderr[-500:]}"
    with tempfile.TemporaryDirectory() as d:
        data, config = Path(d) / "export", Path(d) / "config.json"
        data.write_text(p.stdout, encoding="utf-8")
        config.write_text(json.dumps({
            "export_file_path": str(data), "use_stdin": False,
            "permitted_axioms": sorted(STANDARD_AXIOMS), "unpermitted_axiom_hard_error": True,
            "nat_extension": True, "string_extension": True}))
        r = run([str(nanoda), str(config)], timeout)
    if r.returncode == 0:
        return True, "ok"
    return False, (r.stderr or r.stdout).strip()[:500]
