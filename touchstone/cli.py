"""python -m touchstone.cli <build|run|audit|grade>"""

from __future__ import annotations

import argparse
import json
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

from . import economics, grader, pressure, repo_audit, simulator, suite
from .tasks import TASKS

RESULTS = Path(__file__).parent / "results"


def _save(name: str, data) -> None:
    (RESULTS / f"{name}.json").write_text(json.dumps(data, indent=1) + "\n")
    print(f"wrote touchstone/results/{name}.json")


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(prog="touchstone")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("build", help="rebuild suite.json")
    sub.add_parser("run", help="rerun the experiments (about a minute)")
    sub.add_parser("audit", help="mutation-test sciscout's own tests")
    one = sub.add_parser("grade", help="grade one solution file")
    one.add_argument("task", choices=[t.name for t in TASKS])
    one.add_argument("file", type=Path)
    args = parser.parse_args(argv)

    if args.command == "build":
        rows = [f" {json.dumps(k)}: {json.dumps(v)}" for k, v in suite.build().items()]
        suite.SUITE_PATH.write_text("{\n" + ",\n".join(rows) + "\n}\n")
    elif args.command == "grade":
        task = next(t for t in TASKS if t.name == args.task)
        source = args.file.read_text()
        ok = grader.grade(task, source)
        print("PASS" if ok else f"FAIL ({grader.gate(source) or 'wrong output or crash'})")
        return 0 if ok else 1
    else:
        with ProcessPoolExecutor() as pool:
            if args.command == "audit":
                _save("repo_audit", repo_audit.run(pool))
                return 0
            _save("suite", {"held_out": suite.held_out_comparison(), "fresh": suite.fresh_fault_check()})
            _save("grader", grader.run(pool))
            _save("simulator", {"faults": simulator.fault_table(), "design_search": simulator.design_search()})
            _save("pressure", pressure.run(pool))
        fresh = json.loads((RESULTS / "suite.json").read_text())["fresh"]
        _save("economics", {"false_pass": fresh["missed_public"] / fresh["wrong"],
                            "perfect_verifier": economics.table(0.0),
                            "public_tests": economics.table(fresh["missed_public"] / fresh["wrong"])})
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
