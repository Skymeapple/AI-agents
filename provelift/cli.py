"""python -m provelift.cli check PROGRAM.cbl T.java | calibrate [N] | scope FILE..."""
from __future__ import annotations

import sys
from pathlib import Path


def main(argv=None):
    args = sys.argv[1:] if argv is None else argv
    if len(args) == 3 and args[0] == "check":
        return _check(Path(args[1]), Path(args[2]))
    if args and args[0] == "calibrate" and len(args) <= 2:
        return _calibrate(int(args[1]) if len(args) == 2 else 100)
    if len(args) > 1 and args[0] == "scope":
        return _scope([Path(a) for a in args[1:]])
    print(__doc__, file=sys.stderr)
    return 2


def _check(cbl, java):
    from . import cobol, loop
    prog = cobol.parse(cbl.read_text())
    v = loop.verify(prog, java.read_text())
    print(v.status)
    if v.status != "proved":
        print(loop.explain(prog, v))
    return 0 if v.status == "proved" else 1


def _calibrate(n):
    from . import calibrate, runtime
    if not runtime.available:
        print("calibration needs cobc (GnuCOBOL 3.1) and javac", file=sys.stderr)
        return 2
    bad = 0
    for kind, r in calibrate.run(n).items():
        print(f"{kind}: {r['agree']} agree, {r['disagree']} disagree, "
              f"{r['unsupported']} declined")
        bad += r["disagree"]
        for e in r["examples"]:
            print(e)
    return 1 if bad else 0


def _scope(paths):
    """Which programs the checker can read, and why not for the rest."""
    from . import cobol
    from .sem import Unsupported
    ok = 0
    for p in paths:
        try:
            cobol.parse(p.read_text(errors="replace"))
            ok += 1
        except Unsupported as e:
            print(f"{p}: {e}")
    print(f"{ok} of {len(paths)} readable")
    return 0


if __name__ == "__main__":
    sys.exit(main())
