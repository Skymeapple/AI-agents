"""Command line: ``veriscope check | report | map``."""

from __future__ import annotations

import argparse
import json
import sys

from . import claims, report
from .check import check_all


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(prog="veriscope", description=__doc__)
    sub = p.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("check", help="run Lean on the scenarios and compute their grades")
    c.add_argument("scenario", nargs="*")
    c.add_argument("--save", action="store_true", help="store the outcome as veriscope/results.json")
    sub.add_parser("report", help="render the stored outcome as markdown")
    sub.add_parser("map", help="render the map of domains as markdown")
    args = p.parse_args(argv)
    reg = claims.load()
    if args.cmd == "map":
        print(report.domains(claims.load_domains(), reg))
        return 0
    if args.cmd == "report":
        print(report.scenarios(reg, json.loads(report.RESULTS.read_text(encoding="utf-8"))))
        return 0
    unknown = set(args.scenario) - {s.id for s in reg.scenarios}
    if unknown:
        p.error(f"unknown scenario: {', '.join(sorted(unknown))}")
    if args.save and args.scenario:
        p.error("--save stores the outcome of all scenarios; do not name any")
    results, about = check_all(reg, args.scenario)
    stored = {"lean": about, "scenarios": [r.to_dict() for r in results]}
    print(about)
    for r in results:
        print(f"\n{r.scenario}: {r.grade.value}" + (f" ({r.detail})" if r.detail else ""))
        for cl in r.claims:
            print(f"  {cl['grade'].value:8} {cl['theorem']}" + ("" if cl["why"] == "ok" else f": {cl['why']}"))
        if r.code_matches:
            print(f"  {r.code_matches['grade'].value:8} code against model, {r.code_matches['samples']} samples")
            print(f"  second kernel: {r.second_kernel}; faults caught: "
                  f"{sum(m['fault_is_real'] and m['proof_breaks'] and m['tests_notice'] for m in r.mutants)}/{len(r.mutants)}")
    passed = all(r.grade.passed for r in results)
    if args.save:
        if not passed:
            print("\nnot saved: something did not pass", file=sys.stderr)
            return 1
        report.RESULTS.write_text(json.dumps(stored, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
