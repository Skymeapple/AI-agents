"""Run Lean on a source file and return the extractor's JSON.

This is the only place that starts a Lean process.  It is deliberately small
and injectable: everything above it takes a ``run`` callable, so tests can
replay recorded extractor output and never need Lean installed.

Results are cached by a hash of the source text, the project directory and the
Lean version, in memory and on disk, because the same text is analysed several
times in one session (convert, verify, view).

Inside a Lake project (a ``lakefile.lean`` or ``lakefile.toml`` in a parent
directory) the extractor runs under ``lake env``, so project dependencies such
as Mathlib resolve the same way they do for the project's own build.
"""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path
from typing import Any, Callable

EXTRACT = Path(__file__).with_name("Extract.lean")
Runner = Callable[[str], dict[str, Any]]


class LeanUnavailable(RuntimeError):
    """Lean could not be found or could not be run."""


def find_tool(name: str) -> str | None:
    override = os.environ.get(f"LEANPAPER_{name.upper()}")
    if override:
        return override
    found = shutil.which(name)
    if found:
        return found
    candidate = Path.home() / ".elan" / "bin" / name
    return str(candidate) if candidate.exists() else None


def find_project(path: Path | None) -> Path | None:
    """The enclosing Lake project directory, if any."""
    if path is None:
        return None
    here = path.resolve()
    for d in [here] + list(here.parents) if here.is_dir() else list(here.parents):
        if (d / "lakefile.lean").exists() or (d / "lakefile.toml").exists():
            return d
    return None


def lean_version() -> str | None:
    lean = find_tool("lean")
    if not lean:
        return None
    try:
        out = subprocess.run([lean, "--version"], capture_output=True, text=True, timeout=60)
    except (OSError, subprocess.TimeoutExpired):
        return None
    return out.stdout.strip() or None


class LeanRunner:
    """Callable ``source -> extractor JSON`` with caching."""

    def __init__(self, project: Path | None = None, timeout: float = 300.0,
                 cache_dir: Path | None = None):
        self.project = project
        self.timeout = timeout
        default = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "leanpaper"
        self.cache_dir = cache_dir or default
        self._memory: dict[str, dict[str, Any]] = {}
        self._version: str | None = None
        self.calls = 0  # real Lean invocations, for tests and timing reports

    def _key(self, source: str) -> str:
        if self._version is None:
            self._version = lean_version() or "unknown"
        h = hashlib.sha256()
        for part in (self._version, str(self.project or ""), EXTRACT.read_text(), source):
            h.update(part.encode())
            h.update(b"\0")
        return h.hexdigest()

    def __call__(self, source: str) -> dict[str, Any]:
        key = self._key(source)
        if key in self._memory:
            return self._memory[key]
        disk = self.cache_dir / f"{key}.json"
        if disk.exists():
            try:
                data = json.loads(disk.read_text())
                self._memory[key] = data
                return data
            except (OSError, ValueError):
                pass
        data = self._run(source)
        self._memory[key] = data
        try:
            self.cache_dir.mkdir(parents=True, exist_ok=True)
            disk.write_text(json.dumps(data))
        except OSError:
            pass
        return data

    def _run(self, source: str) -> dict[str, Any]:
        lean = find_tool("lean")
        if not lean:
            raise LeanUnavailable(
                "Lean 4 was not found. Install it (see scripts/install_lean.sh) or set "
                "LEANPAPER_LEAN to the lean executable.")
        workdir = self.project or Path(tempfile.gettempdir())
        with tempfile.NamedTemporaryFile("w", suffix=".lean", prefix="leanpaper_",
                                         dir=workdir, delete=False, encoding="utf-8") as f:
            f.write(source)
            tmp = Path(f.name)
        try:
            cmd = [lean, "--run", str(EXTRACT), str(tmp)]
            if self.project:
                lake = find_tool("lake")
                if not lake:
                    raise LeanUnavailable("This is a Lake project but `lake` was not found.")
                cmd = [lake, "env"] + cmd
            self.calls += 1
            try:
                out = subprocess.run(cmd, capture_output=True, text=True, timeout=self.timeout,
                                     cwd=self.project)
            except subprocess.TimeoutExpired as e:
                raise LeanUnavailable(f"Lean did not finish within {self.timeout:.0f}s.") from e
            line = next((ln for ln in reversed(out.stdout.splitlines()) if ln.startswith("{")), None)
            if line is None:
                raise LeanUnavailable(
                    "The extractor produced no output.\n" + (out.stderr or out.stdout)[-2000:])
            return json.loads(line)
        finally:
            tmp.unlink(missing_ok=True)
