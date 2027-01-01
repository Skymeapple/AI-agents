"""Run Lean on a generated file and read back what it said."""

from __future__ import annotations

import json
import os
import shutil
import signal
import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path

PROJECT_ENV = "FORMALIZE_LEAN_PROJECT"

# Elaborating a file can run code. Lean gets only the variables it needs, so
# API keys in the caller's environment are not visible to it.
_ENV_KEEP = {"PATH", "HOME", "TMPDIR", "LANG", "LC_ALL"}
_ENV_KEEP_PREFIXES = ("ELAN_", "LAKE_", "LEAN_")


@dataclass(frozen=True)
class LeanReport:
    """Messages from one run, as ``(severity, line, text)``; lines count from 1."""

    messages: tuple[tuple[str, int, str], ...]
    timed_out: bool = False


class LeanProject:
    """A built Lake project that has Mathlib available.

    Args:
        path: The project directory. Defaults to ``$FORMALIZE_LEAN_PROJECT``.
        timeout: Seconds allowed for one file.
    """

    def __init__(self, path: str | Path | None = None, timeout: float = 180.0):
        path = path or os.environ.get(PROJECT_ENV)
        if not path:
            raise ValueError(f"no Lean project: pass a path or set {PROJECT_ENV}")
        self.path = Path(path).expanduser().resolve()
        self.timeout = timeout
        if not self.path.is_dir():
            raise ValueError(f"Lean project not found: {self.path}")
        if shutil.which("lake") is None:
            raise ValueError("`lake` is not on PATH; install Lean 4 first")

    def check(self, source: str) -> LeanReport:
        env = {k: v for k, v in os.environ.items()
               if k in _ENV_KEEP or k.startswith(_ENV_KEEP_PREFIXES)}
        with tempfile.TemporaryDirectory(prefix="formalize-") as tmp:
            file = Path(tmp) / "Statement.lean"
            file.write_text(source, encoding="utf-8")
            proc = subprocess.Popen(
                ["lake", "env", "lean", "--json", str(file)],
                cwd=self.path, env=env, text=True, encoding="utf-8",
                stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                start_new_session=True,
            )
            try:
                out, err = proc.communicate(timeout=self.timeout)
            except subprocess.TimeoutExpired:
                os.killpg(proc.pid, signal.SIGKILL)  # lean runs as a child of lake
                proc.communicate()
                return LeanReport((), timed_out=True)
        messages = []
        for line in out.splitlines():
            try:
                m = json.loads(line)
                messages.append((m["severity"], m["pos"]["line"], m["data"]))
            except (json.JSONDecodeError, KeyError, TypeError):
                continue
        if proc.returncode != 0 and not any(s == "error" for s, _, _ in messages):
            # The toolchain failed, not the statement: retrying cannot help.
            raise RuntimeError(f"Lean did not run (exit {proc.returncode}): {(err or out).strip()[-2000:]}")
        return LeanReport(tuple(messages))
