"""Point the same idea at this repository: do its own tests notice faults?

Mutates one line of a module in a scratch copy and runs the module's tests. A
surviving mutant is either an untested behaviour or a harmless edit, and only
reading it says which. Each module is also run unmutated, which must pass.
"""

from __future__ import annotations

import random
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from .mutate import random_edit

ROOT = Path(__file__).resolve().parent.parent
TARGETS = {
    "sciscout/provenance.py": "tests/test_provenance.py",
    "sciscout/invest/engine.py": "tests/test_invest.py",
    "sciscout/scoring/baseline.py": "tests/test_scoring.py",
    "sciscout/scoring/importance.py": "tests/test_scoring.py",
    "sciscout/scoring/trl.py": "tests/test_scoring.py",
}
WIDE = ("tests/test_provenance.py", "tests/test_invest.py", "tests/test_scoring.py",
        "tests/test_scenarios.py", "tests/test_report.py", "tests/test_sensitivity.py")


def _tests_pass(copy: Path, tests) -> bool:
    try:
        return subprocess.run([sys.executable, "-m", "pytest", "-q", "-x", "-p", "no:cacheprovider",
                               *tests], cwd=copy, capture_output=True, timeout=120).returncode == 0
    except subprocess.TimeoutExpired:
        return False


def _try(job: tuple) -> dict:
    module, family, line, source = job
    with tempfile.TemporaryDirectory() as tmp:
        for part in ("sciscout", "tests", "data/demo_corpus.json", "examples", "pyproject.toml"):
            src, dst = ROOT / part, Path(tmp, part)
            dst.parent.mkdir(parents=True, exist_ok=True)
            if src.is_dir():
                shutil.copytree(src, dst, ignore=shutil.ignore_patterns("__pycache__"))
            elif src.exists():
                shutil.copy(src, dst)
        Path(tmp, module).write_text(source)
        survived = _tests_pass(Path(tmp), [TARGETS[module]]) and _tests_pass(Path(tmp), WIDE)
    if family == "none" and not survived:
        raise RuntimeError(f"{module}: tests fail in the scratch copy without any mutation")
    return {"module": module, "family": family, "line": line, "survived": survived}


def run(pool, per_module: int = 20, seed: int = 0) -> list[dict]:
    jobs = []
    for module in TARGETS:
        original = (ROOT / module).read_text()
        rng = random.Random(f"{seed}:{module}")
        chosen = {random_edit(original, rng, swap_names=False) for _ in range(per_module)}
        jobs += [(module, "none", 0, original)] + [(module, *edit) for edit in sorted(chosen)]
    return [r for r in pool.map(_try, jobs) if r["family"] != "none"]
