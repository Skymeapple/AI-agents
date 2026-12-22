"""theoryforge command line.

    python -m theoryforge.cli run [--budget N] [--proposer enumerative|claude]
    python -m theoryforge.cli check "b >= 1 -> mod(a,b) < b"
    python -m theoryforge.cli report
    python -m theoryforge.cli confirm T00042 --reviewer "Name" --reference "arXiv:..."
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

from . import formal, pipeline
from .ladder import Ledger
from .propose import ClaudeProposer, EnumerativeProposer

DEFAULT_DIR = Path("theoryforge_runs")


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="theoryforge")
    ap.add_argument("--dir", type=Path, default=DEFAULT_DIR)
    sub = ap.add_subparsers(dest="cmd", required=True)
    r = sub.add_parser("run", help="propose claims and take them up the ladder")
    r.add_argument("--budget", type=int, default=2000)
    r.add_argument("--max-formal", type=int, default=40)
    r.add_argument("--proposer", choices=["enumerative", "claude"], default="enumerative")
    c = sub.add_parser("check", help="put one claim through the ladder")
    c.add_argument("claim")
    sub.add_parser("report", help="write REPORT.md from the ledger")
    f = sub.add_parser("confirm", help="level 6: a named reviewer confirms a level-5 claim")
    f.add_argument("id")
    f.add_argument("--reviewer", required=True)
    f.add_argument("--reference", required=True)
    f.add_argument("--note", default="")
    args = ap.parse_args(argv)
    ledger_path = args.dir / "ledger.json"

    if args.cmd in ("run", "check") and formal.find_lean() is None:
        print("warning: no Lean 4 found; no claim can pass level 3 "
              "(set THEORYFORGE_LEAN or install elan)", file=sys.stderr)
    if args.cmd == "run":
        if args.proposer == "claude":
            if not ClaudeProposer.available():
                print("claude proposer needs ANTHROPIC_API_KEY and the anthropic package", file=sys.stderr)
                return 2
            prop = ClaudeProposer()
        else:
            prop = EnumerativeProposer()
        opts = pipeline.RunOptions(budget=args.budget, max_formal=args.max_formal)
        led = pipeline.run(prop, ledger_path, opts)
    elif args.cmd == "check":
        rec = pipeline.check_one(args.claim, ledger_path)
        from .confirm import dossier
        print(dossier(rec))
        return 0
    elif args.cmd == "confirm":
        led = Ledger(ledger_path)
        if args.id not in led.records:
            print(f"no claim {args.id}", file=sys.stderr)
            return 2
        led.records[args.id].confirm(args.reviewer, args.reference, args.note)
        led.save()
    else:
        led = Ledger(ledger_path)
    out = args.dir / "REPORT.md"
    out.write_text(pipeline.summary(led))
    print(f"wrote {out} ({len(led.records)} claims in ledger)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
