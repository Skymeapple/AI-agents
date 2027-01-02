"""Shared helpers for the leanpaper tests.

Lean is slow to start and not installed everywhere, so the tests replay
recorded extractor output: ``fixtures/leanpaper/lean_runs.json.gz`` maps the
hash of a Lean source text to what Lean said about it.  A source that was
never recorded is sent to real Lean when it is installed, and the test is
skipped when it is not.  Run the suite with ``LEANPAPER_RECORD=1`` (and Lean
installed) to refresh the recording.
"""

from __future__ import annotations

import atexit
import gzip
import hashlib
import json
import os
from pathlib import Path

import pytest

from leanpaper.lean.runner import LeanRunner, find_tool

ROOT = Path(__file__).resolve().parent.parent
EXAMPLES = ROOT / "examples" / "leanpaper"
RECORDING = Path(__file__).parent / "fixtures" / "leanpaper" / "lean_runs.json.gz"


class Replay:
    def __init__(self):
        self.data = json.loads(gzip.decompress(RECORDING.read_bytes())) if RECORDING.exists() else {}
        self.real = LeanRunner(cache_dir=Path(os.environ.get("TMPDIR", "/tmp")) / "leanpaper-test-cache") \
            if find_tool("lean") else None
        self.dirty = False
        self.misses = 0

    def __call__(self, source: str) -> dict:
        key = hashlib.sha256(source.encode()).hexdigest()
        if key in self.data:
            return self.data[key]
        if self.real is None:
            pytest.skip("needs Lean: this source has no recorded run")
        self.misses += 1
        self.data[key] = self.real(source)
        self.dirty = True
        return self.data[key]

    def save(self) -> None:
        if self.dirty and os.environ.get("LEANPAPER_RECORD"):
            RECORDING.parent.mkdir(parents=True, exist_ok=True)
            RECORDING.write_bytes(gzip.compress(
                json.dumps(self.data, ensure_ascii=False, sort_keys=True).encode(), mtime=0))


RUN = Replay()
atexit.register(RUN.save)


def example(name: str) -> str:
    return (EXAMPLES / name).read_text(encoding="utf-8")
