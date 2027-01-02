"""Run Lean on a generated file and read back what it said."""

from __future__ import annotations

import json
import os
import shutil
import tempfile
from dataclasses import dataclass
from pathlib import Path

from veriscope import lean

PROJECT_ENV = "FORMALIZE_LEAN_PROJECT"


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
        with tempfile.TemporaryDirectory(prefix="formalize-") as tmp:
            file = Path(tmp) / "Statement.lean"
            file.write_text(source, encoding="utf-8")
            proc = lean.run(["lake", "env", "lean", "--json", str(file)], self.timeout, cwd=self.path)
        if proc.timed_out:
            return LeanReport((), timed_out=True)
        messages = []
        for line in proc.stdout.splitlines():
            try:
                m = json.loads(line)
                messages.append((m["severity"], m["pos"]["line"], m["data"]))
            except (json.JSONDecodeError, KeyError, TypeError):
                continue
        if proc.returncode != 0 and not any(s == "error" for s, _, _ in messages):
            # The toolchain failed, not the statement: retrying cannot help.
            raise RuntimeError(f"Lean did not run (exit {proc.returncode}): {(proc.stderr or proc.stdout).strip()[-2000:]}")
        return LeanReport(tuple(messages))
