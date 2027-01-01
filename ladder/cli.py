"""Command line: ``python -m ladder.cli <run|review|validate>``."""

from __future__ import annotations

import argparse
import json
from pathlib import Path

from . import l3_lean
from .l1_propose import EnumerativeProposer, LLMProposer, anthropic_llm
from .l6_review import dossier, record_review
from .pipeline import Config, Ladder


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(prog="ladder")
    sub = ap.add_subparsers(dest="cmd", required=True)

    r = sub.add_parser("run", help="propose and climb until --target candidates await expert review")
    r.add_argument("--out", default="ladder_runs/local")
    r.add_argument("--target", type=int, default=Config.target)
    r.add_argument("--max-rounds", type=int, default=Config.max_rounds)
    r.add_argument("--max-minutes", type=float, default=Config.max_minutes)
    r.add_argument("--batch", type=int, default=Config.batch)
    r.add_argument("--n-numeric", type=int, default=Config.n_numeric)
    r.add_argument("--lean-bound", type=int, default=Config.lean_bound)
    r.add_argument("--seed", type=int, default=Config.seed)
    r.add_argument("--llm", metavar="MODEL", help="add an Anthropic-backed proposer (needs the llm extra and a key)")

    v = sub.add_parser("review", help="L6: record an expert's verdict on a candidate")
    v.add_argument("key")
    v.add_argument("--out", default="ladder_runs/local")
    v.add_argument("--verdict", choices=["confirmed", "rejected"], required=True)
    v.add_argument("--reviewer", required=True)
    v.add_argument("--note", default="")

    sub.add_parser("validate", help="check the Lean level on known true and false statements")

    a = ap.parse_args(argv)
    if a.cmd == "run":
        cfg = Config(target=a.target, max_rounds=a.max_rounds, max_minutes=a.max_minutes, batch=a.batch,
                     n_numeric=a.n_numeric, lean_bound=a.lean_bound, seed=a.seed)
        if l3_lean.find_lean() is None:
            print("No Lean 4 binary found (set LADDER_LEAN). Every candidate would stop at L3; not running.")
            return 2
        proposers = [EnumerativeProposer(a.seed)]
        if a.llm:
            proposers.append(LLMProposer(anthropic_llm(a.llm)))
        lad = Ladder(Path(a.out), cfg, proposers=proposers)
        stop = lad.run()
        print(f"stopped: {stop}; {len(lad.awaiting())} awaiting expert review; report: {Path(a.out) / 'REPORT.md'}")
        return 0
    if a.cmd == "review":
        out = Path(a.out)
        rec = record_review(out / "ledger.jsonl", a.key, a.verdict, a.reviewer, a.note)
        (out / "dossiers" / f"{a.key}.md").write_text(dossier(rec))
        print(json.dumps({"key": a.key, "status": rec["status"]}))
        return 0
    if a.cmd == "validate":
        from .conjecture import Conjecture

        cases = [(Conjecture("phi * sigma", "<", "n**2", 2), True), (Conjecture("2**omega", "<=", "tau", 1), True),
                 (Conjecture("sigma", "<=", "2 * n", 1), False), (Conjecture("phi", ">=", "tau", 1), False)]
        ok = True
        for c, truth in cases:
            res = l3_lean.check(c, bound=100)
            good = res.passed == truth
            ok &= good
            print(f"{'ok ' if good else 'BAD'} {c.text}: {res.status}")
        return 0 if ok else 1
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
