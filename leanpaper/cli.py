"""Command-line entry point.

Verbs:
  to-paper   Lean file -> paper (Markdown or LaTeX)
  to-lean    paper -> Lean file, checked by Lean
  verify     check Lean files or papers and report line by line
  serve      the interactive two-pane viewer
  export     one self-contained HTML file of the viewer for a Lean file or paper
  doctor     report what is available here (Lean, Lake, Claude)
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from . import llm as llm_mod
from .core import Result, lean_to_paper, paper_to_lean
from .ir import FAILED, UNCHECKED, VERIFIED
from .lean.runner import LeanRunner, LeanUnavailable, find_project, find_tool, lean_version
from .verify import CHECKABLE, verify_many

MARK = {VERIFIED: "ok  ", FAILED: "FAIL", UNCHECKED: "??  "}


def _runner(path: Path | None, args) -> LeanRunner:
    project = Path(args.project) if getattr(args, "project", None) else find_project(path)
    return LeanRunner(project=project, timeout=args.timeout)


def _llm(args):
    if getattr(args, "no_llm", False):
        return None
    return llm_mod.default_backend()


def convert(path: Path, args) -> Result:
    text = path.read_text(encoding="utf-8")
    run = _runner(path, args)
    if path.suffix == ".lean":
        return lean_to_paper(text, run, _llm(args) if getattr(args, "polish", False) else None,
                             polish=getattr(args, "polish", False))
    fmt = "tex" if path.suffix in (".tex", ".latex") else ("md" if path.suffix in (".md", ".markdown") else None)
    return paper_to_lean(text, run, fmt, _llm(args))


def report(result: Result, name: str, out=sys.stdout, quiet: bool = False) -> None:
    s = result.summary
    lean_lines = result.lean
    for b in result.paper.blocks:
        if b.kind not in CHECKABLE or (quiet and b.status == VERIFIED):
            continue
        where = ""
        if b.segs:
            where = f"lean:{lean_lines.count(chr(10), 0, b.segs[0][0]) + 1}"
        paper_at = f"paper:{b.paper_line}" if b.paper_line else ""
        text = b.text.replace("\n", " ") if b.kind != "code" else "(definition)"
        if b.kind == "qed":
            text = "(end of proof)"
        print(f"{MARK.get(b.status, '    ')} {where:>9} {paper_at:>9}  {'  ' * b.depth}{text[:100]}", file=out)
        if b.status != VERIFIED:
            for note in b.notes:
                print(f"{'':27}↳ {note.splitlines()[0][:160]}", file=out)
    t = result.timings
    print(f"{name}: {s['verified']} verified, {s['failed']} failed, {s['unchecked']} unchecked"
          f"  (Lean {'accepted the file' if s['lean_ok'] else 'reported ' + str(s['lean_errors']) + ' error(s)'};"
          f" {sum(t.values()):.2f}s)", file=out)


def cmd_to_paper(args) -> int:
    path = Path(args.file)
    result = convert(path, args)
    text = result.latex() if args.format == "tex" else result.markdown()
    if args.output:
        Path(args.output).write_text(text, encoding="utf-8")
        report(result, path.name, sys.stderr, quiet=True)
    else:
        sys.stdout.write(text)
    return 0 if result.summary["failed"] == 0 else 1


def cmd_to_lean(args) -> int:
    path = Path(args.file)
    result = convert(path, args)
    if args.output:
        Path(args.output).write_text(result.lean, encoding="utf-8")
        report(result, path.name, sys.stderr, quiet=True)
    else:
        sys.stdout.write(result.lean)
        report(result, path.name, sys.stderr, quiet=True)
    return 0 if result.summary["all_verified"] else 1


def cmd_verify(args) -> int:
    paths = [Path(f) for f in args.files]
    results = verify_many(paths, lambda p: convert(p, args), max_workers=args.jobs)
    ok = True
    for path, result in zip(paths, results):
        if args.json:
            print(json.dumps({"file": str(path), "summary": result.summary,
                              "blocks": [{"id": b.id, "kind": b.kind, "status": b.status,
                                          "notes": b.notes, "paper_line": b.paper_line}
                                         for b in result.paper.blocks if b.kind in CHECKABLE]}))
        else:
            report(result, path.name, quiet=args.quiet)
        ok = ok and result.summary["all_verified"]
    return 0 if ok else 1


def cmd_serve(args) -> int:
    from .server import serve
    serve(args.host, args.port, [Path(f) for f in args.files], args, open_browser=args.open)
    return 0


def cmd_export(args) -> int:
    from .server import export_html
    path = Path(args.file)
    result = convert(path, args)
    out = Path(args.output or path.with_suffix(".html"))
    out.write_text(export_html(result, path.name), encoding="utf-8")
    report(result, path.name, sys.stderr, quiet=True)
    print(f"wrote {out}", file=sys.stderr)
    return 0


def cmd_doctor(args) -> int:
    version = lean_version()
    print(f"lean:    {find_tool('lean') or 'not found'}")
    print(f"version: {version or '-'}")
    print(f"lake:    {find_tool('lake') or 'not found'}")
    project = find_project(Path.cwd())
    print(f"project: {project or 'none (core Lean only)'}")
    print(f"claude:  {'configured (' + llm_mod.MODEL + ')' if llm_mod.available() else 'not configured; rule-based engine only'}")
    return 0 if version else 1


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(prog="leanpaper", description=__doc__.split("\n")[0])
    p.add_argument("--timeout", type=float, default=300.0, help="seconds allowed per Lean run")
    p.add_argument("--project", help="Lake project directory (default: detected from the file)")
    p.add_argument("--no-llm", action="store_true", help="never call Claude, even if configured")
    sub = p.add_subparsers(dest="verb", required=True)

    a = sub.add_parser("to-paper", help="Lean file -> paper")
    a.add_argument("file")
    a.add_argument("--format", choices=["md", "tex"], default="md")
    a.add_argument("--polish", action="store_true", help="let Claude reword the sentences")
    a.add_argument("-o", "--output")
    a.set_defaults(fn=cmd_to_paper)

    a = sub.add_parser("to-lean", help="paper (.md / .tex) -> Lean file")
    a.add_argument("file")
    a.add_argument("-o", "--output")
    a.set_defaults(fn=cmd_to_lean)

    a = sub.add_parser("verify", help="check Lean files or papers line by line")
    a.add_argument("files", nargs="+")
    a.add_argument("-j", "--jobs", type=int, default=4)
    a.add_argument("-q", "--quiet", action="store_true", help="only show lines that are not verified")
    a.add_argument("--json", action="store_true")
    a.set_defaults(fn=cmd_verify)

    a = sub.add_parser("serve", help="interactive viewer")
    a.add_argument("files", nargs="*", help="files offered in the viewer's file list")
    a.add_argument("--host", default="127.0.0.1")
    a.add_argument("--port", type=int, default=8765)
    a.add_argument("--open", action="store_true", help="open a browser tab")
    a.set_defaults(fn=cmd_serve)

    a = sub.add_parser("export", help="self-contained HTML view of one file")
    a.add_argument("file")
    a.add_argument("-o", "--output")
    a.set_defaults(fn=cmd_export)

    a = sub.add_parser("doctor", help="what is available here")
    a.set_defaults(fn=cmd_doctor)
    return p


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    try:
        return args.fn(args)
    except LeanUnavailable as e:
        print(f"leanpaper: {e}", file=sys.stderr)
        return 2
    except FileNotFoundError as e:
        print(f"leanpaper: {e}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
