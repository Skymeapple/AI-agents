"""python -m provelift.cli check PROGRAM.cbl T.java | calibrate [N]
    | scope [-I COPYBOOKS] FILE... | slice [-I COPYBOOKS] FILE PARAGRAPH [LAST]"""
from __future__ import annotations

import sys
from pathlib import Path


def main(argv=None):
    args = sys.argv[1:] if argv is None else argv
    if len(args) == 3 and args[0] == "check":
        return _check(Path(args[1]), Path(args[2]))
    if args and args[0] == "calibrate" and len(args) <= 2:
        return _calibrate(int(args[1]) if len(args) == 2 else 100)
    folders = []
    while len(args) > 3 and args[1] == "-I":
        folders.append(args[2])
        args = [args[0], *args[3:]]
    if len(args) > 1 and args[0] == "scope":
        return _scope([Path(a) for a in args[1:]], folders)
    if len(args) in (3, 4) and args[0] == "slice":
        from . import slicer
        source = Path(args[1]).read_text(errors="replace")
        print(slicer.Source(source, folders).slice(*args[2:]), end="")
        return 0
    print(__doc__, file=sys.stderr)
    return 2


def _check(cbl, java):
    from . import cobol, loop
    prog = cobol.parse(cbl.read_text())
    v = loop.verify(prog, java.read_text())
    print(v.status)
    if v.status != "proved":
        print(loop.explain(prog, v))
    for a in v.assumes:
        print("note:", a)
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


def _scope(paths, folders):
    """What the checker can read: whole subprograms, else single paragraphs."""
    from . import cobol, slicer
    from .sem import Unsupported
    whole = readable = total = 0
    for p in paths:
        source = p.read_text(errors="replace")
        try:
            cobol.parse(source)
            whole += 1
            continue
        except Unsupported as e:
            print(f"{p}: {e}")
        try:
            found = slicer.survey(source, folders)
        except Unsupported as e:
            print(f"  no paragraphs: {e}")
            continue
        for name, why in found.items():
            print(f"  {name}: {why or 'readable'}")
        readable += sum(w is None for w in found.values())
        total += len(found)
    print(f"{whole} of {len(paths)} programs readable whole; "
          f"{readable} of {total} paragraphs of the others readable as slices")
    return 0


if __name__ == "__main__":
    sys.exit(main())
