"""Run COBOL and Java programs for real, on batches of inputs.

This is the arbiter for the checker itself: the interpreters in cobol.py and
java.py are only trusted as far as they agree with cobc and the JVM here.
Inputs and outputs are dicts by cell name: a numeric field holds its value
times 10**scale as an int, a text field a string of its length.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import tempfile
from fractions import Fraction
from pathlib import Path

available = bool(shutil.which("cobc") and shutil.which("javac"))


class CompileError(Exception):
    pass


def _sh(cmd, cwd, stdin=None, timeout=120):
    env = {**os.environ, "JAVA_TOOL_OPTIONS": "", "LC_ALL": "C.UTF-8"}
    return subprocess.run(cmd, cwd=cwd, input=stdin, text=True, env=env, errors="replace",
                          capture_output=True, timeout=timeout)


def _enc(cells, row):
    return "".join(row[c.name] if c.text else
                   f"{'-' if row[c.name] < 0 else '+'}{abs(row[c.name]):0{c.digits}d}"
                   for c in cells)


def _width(cells):
    return sum(c.size if c.text else c.digits + 1 for c in cells)


def _dec(cells, line):
    row, i = {}, 0
    for c in cells:
        n = c.size if c.text else c.digits + 1
        row[c.name] = line[i:i + n] if c.text else int(line[i:i + n])
        i += n
    return row


def declare(items, depth=0):
    """Data descriptions as COBOL source, without VALUE and condition-names."""
    out = []
    for it in items:
        c, line = it.clauses, f"{'  ' * depth}{2 * depth + 1:02d} {it.name}"
        if "REDEFINES" in c:
            line += f" REDEFINES {c['REDEFINES']}"
        if "PIC" in c:
            line += f" PIC {c['PIC']}"
        if "USAGE" in c:
            line += f" USAGE {c['USAGE']}"
        if "OCCURS" in c:
            line += f" OCCURS {c['OCCURS']} TIMES"
        out += [line + ".", *declare(it.children, depth + 1)]
    return out


def _records(prog):
    """COBOL source: (DRV-IO in a portable layout, the LINKAGE records' own
    declarations, MOVEs into them, MOVEs back, the record names)."""
    io, to, back = [], [], []
    roots = [r for r in prog.roots if r.section == "LINKAGE"]
    for n, c in enumerate(prog.linkage):
        pic = f"X({c.size})" if c.text else \
            (f"S9({c.digits - c.scale})" if c.digits > c.scale else "S") + \
            (f"V9({c.scale})" if c.scale else "") + " SIGN LEADING SEPARATE"
        io.append(f"   05 DRV-{n} PIC {pic}.")
        ref = c.field.name + (f" ({', '.join(map(str, c.index))})" if c.index else "")
        to.append(f"MOVE DRV-{n} TO {ref}")
        back.append(f"MOVE {ref} TO DRV-{n}")
    nl = "\n"
    using = " ".join(r.name for r in roots if "REDEFINES" not in r.clauses)
    return nl.join(io), nl.join(declare(roots)), (nl + "      ").join(to), \
        (nl + "      ").join(back), using


def _outside(prog):
    """The subprogram OUTSIDE: notes what it is given, answers the next record
    of tape.txt, and ends the run when there is none."""
    width = _width(prog.linkage)
    io, own, to, back, using = _records(prog)
    return f"""IDENTIFICATION DIVISION.
PROGRAM-ID. OUTSIDE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
  SELECT DRV-FI ASSIGN TO "tape.txt" ORGANIZATION SEQUENTIAL.
  SELECT DRV-FO ASSIGN TO "steps.txt" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD DRV-FI.
01 DRV-LI PIC X({width}).
FD DRV-FO.
01 DRV-LO PIC X({width}).
WORKING-STORAGE SECTION.
01 DRV-OPEN PIC 9 VALUE 0.
01 DRV-IO.
{io}
LINKAGE SECTION.
{own}
PROCEDURE DIVISION USING {using}.
DRV-MAIN.
  IF DRV-OPEN = 0
    OPEN INPUT DRV-FI OUTPUT DRV-FO
    MOVE 1 TO DRV-OPEN
  END-IF
      {back}
  MOVE DRV-IO TO DRV-LO
  WRITE DRV-LO
  READ DRV-FI AT END
    CLOSE DRV-FI DRV-FO
    STOP RUN
  END-READ
  MOVE DRV-LI TO DRV-IO
      {to}
  GOBACK.
END PROGRAM OUTSIDE.
"""


def _driver(prog):
    """A COBOL main that reads one fixed-length record per case, binary-safe."""
    width = _width(prog.linkage)
    io, own, to, back, using = _records(prog)
    return f"""IDENTIFICATION DIVISION.
PROGRAM-ID. DRV.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
  SELECT DRV-FI ASSIGN TO "in.txt" ORGANIZATION SEQUENTIAL.
  SELECT DRV-FO ASSIGN TO "out.txt" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD DRV-FI.
01 DRV-LI PIC X({width}).
FD DRV-FO.
01 DRV-LO PIC X({width}).
WORKING-STORAGE SECTION.
01 DRV-EOF PIC 9 VALUE 0.
01 DRV-IO.
{io}
{own}
PROCEDURE DIVISION.
DRV-MAIN.
  OPEN INPUT DRV-FI OUTPUT DRV-FO
  PERFORM UNTIL DRV-EOF = 1
    READ DRV-FI AT END MOVE 1 TO DRV-EOF
    NOT AT END
      MOVE DRV-LI TO DRV-IO
      {to}
      CALL "{prog.name}" USING {using}
      {back}
      MOVE DRV-IO TO DRV-LO
      WRITE DRV-LO
    END-READ
  END-PERFORM
  CLOSE DRV-FI DRV-FO
  STOP RUN.
END PROGRAM DRV.
"""


def _build(prog, d):
    parts = {"drv": _driver(prog), prog.name: prog.source}
    if prog.steps:
        parts["OUTSIDE"] = _outside(prog)
    for name, source in parts.items():
        Path(d, f"{name}.cob").write_text(source)
        r = _sh(["cobc", "-x" if name == "drv" else "-m", "-free", f"{name}.cob"], d)
        if r.returncode:
            raise CompileError(r.stderr[-1500:])


def trace_cobol(prog, cases):
    """For each (input, [answer of each outside step]): [(step | end, contents)].

    A run ends at the first step without an answer.
    """
    with tempfile.TemporaryDirectory() as d:
        _build(prog, d)
        enc = {n: Path(d, n) for n in ("in.txt", "tape.txt", "steps.txt", "out.txt")}
        out, n = [], _width(prog.linkage)
        for row, answers in cases:
            for name in ("steps.txt", "out.txt"):
                enc[name].unlink(missing_ok=True)
            enc["in.txt"].write_bytes(_enc(prog.linkage, row).encode("latin-1"))
            enc["tape.txt"].write_bytes(
                "".join(_enc(prog.linkage, a) for a in answers).encode("latin-1"))
            r = _sh(["./drv"], d)
            if r.returncode:
                raise CompileError(f"COBOL run failed: {r.stderr[-500:]}")
            got = []
            for name, kind in (("steps.txt", "step"), ("out.txt", "end")):
                data = enc[name].read_bytes().decode("latin-1") if enc[name].exists() else ""
                got += [(kind, _dec(prog.linkage, data[i:i + n]))
                        for i in range(0, len(data), n)]
            out.append(got)
        return out


def run_cobol(prog, rows):
    with tempfile.TemporaryDirectory() as d:
        # Separate modules: the packaged cobc 3.1.2 crashes when an INITIAL
        # program is linked into the same file as its caller.
        _build(prog, d)
        Path(d, "in.txt").write_bytes(
            "".join(_enc(prog.linkage, x) for x in rows).encode("latin-1"))
        r = _sh(["./drv"], d)
        out, n = Path(d, "out.txt").read_bytes().decode("latin-1"), _width(prog.linkage)
        if r.returncode or len(out) != n * len(rows):
            raise CompileError(f"COBOL run failed: {r.stderr[-500:]}")
        return [_dec(prog.linkage, out[i:i + n]) for i in range(0, len(out), n)]


def _java_fields(prog):
    """(type, name, dimensions) of each field of the record class."""
    seen = {}
    for c in prog.linkage:
        seen[c.java.partition("[")[0]] = ("String" if c.text else "BigDecimal",
                                          [n for n, _ in c.field.dims], c.field)
    return seen


def rec_class(prog):
    lines = []
    for name, (ty, dims, f) in _java_fields(prog).items():
        note = f"  // {f.size} characters" if f.text and f.size > 1 else ""
        size = f"  // new {ty}" + "".join(f"[{n}]" for n in dims) if dims else ""
        lines.append(f"  {ty}{'[]' * len(dims)} {name};{size or note}"
                     + (f", {f.size} characters each" if size and f.text else ""))
    if prog.steps:
        lines.append("  void outside() { Drv.outside(this); }  // may change every field")
    return "import java.math.BigDecimal;\nclass Rec {\n" + "\n".join(lines) + "\n}\n"


def _java_driver(prog):
    get, put, i = [], [], 0
    for name, (ty, dims, _) in _java_fields(prog).items():
        if dims:
            get.append(f"r.{name} = new {ty}" + "".join(f"[{n}]" for n in dims) + ";")
    for c in prog.linkage:
        n = c.size if c.text else c.digits + 1
        cut = f"l.substring({i}, {i + n})"
        get.append(f"r.{c.java} = {cut};" if c.text else
                   f"r.{c.java} = new BigDecimal(new java.math.BigInteger({cut}), {c.scale});")
        out = f"r.{c.java}" + ("" if c.text else ".toPlainString()")
        put.append(f"put({out});")
        i += n
    nl = "\n    "
    # split up, because a method may not exceed 64 KB
    parts = [(k, v[j:j + 200]) for k, v in (("get", get), ("put", put))
             for j in range(0, len(v), 200)]
    defs = "\n".join(f"  static void {k}{j}(Rec r, String l) {{\n    {nl.join(v)}\n  }}"
                     for j, (k, v) in enumerate(parts))
    call = {w: " ".join(f"{k}{j}(r, l);" for j, (k, _) in enumerate(parts) if k == w)
            for w in ("get", "put")}
    width = _width(prog.linkage)
    return f"""import java.math.BigDecimal;
import java.nio.file.*;
import static java.nio.charset.StandardCharsets.ISO_8859_1;
class Drv {{
  static StringBuilder b = new StringBuilder();
  static void put(String s) {{ b.append(s.length()).append(':').append(s); }}
{defs}
{(_STEPS if prog.steps else _BATCH).format(width=width, **call)}
    Files.writeString(Path.of("out.txt"), b.toString(), ISO_8859_1);
  }}
}}
"""


_BATCH = """  public static void main(String[] a) throws Exception {{
    String all = Files.readString(Path.of("in.txt"), ISO_8859_1);
    for (int i = 0; i < all.length(); i += {width}) {{
      String l = all.substring(i, i + {width});
      Rec r = new Rec();
      {get}
      int start = b.length();
      try {{ T.run(r); {put} }}
      catch (RuntimeException e) {{ b.setLength(start); b.append("!"); }}
    }}"""

# Per case: the number of answers in four digits, the input, the answers.
_STEPS = """  static class Halt extends Error {{}}
  static String all;
  static int at, left;
  static void next(Rec r) {{
    String l = all.substring(at, at += {width});
    {get}
  }}
  static void note(Rec r, char kind) {{
    String l = "";
    int start = b.length();
    b.append(kind);
    try {{ {put} }} catch (RuntimeException e) {{ b.setLength(start); throw e; }}
  }}
  static void outside(Rec r) {{
    note(r, 'S');
    if (left-- == 0) throw new Halt();
    next(r);
  }}
  public static void main(String[] a) throws Exception {{
    all = Files.readString(Path.of("in.txt"), ISO_8859_1);
    while (at < all.length()) {{
      left = Integer.parseInt(all.substring(at, at + 4));
      at += 4;
      int after = at + {width} * (left + 1);
      Rec r = new Rec();
      next(r);
      try {{ T.run(r); note(r, 'E'); }}
      catch (Halt e) {{ }}
      catch (RuntimeException e) {{ b.append("!"); }}
      b.append(';');
      at = after;
    }}"""


def trace_java(prog, source, cases):
    """Like trace_cobol, with the event (throws, None) for an exception."""
    return compile_java(prog, source, cases)


def compile_java(prog, source, rows=None):
    """Compile class T; with rows, also run it. A case that throws gives None.

    Output values are exact (Fraction) because Java may leave extra decimals.
    """
    with tempfile.TemporaryDirectory() as d:
        Path(d, "T.java").write_text(source)
        Path(d, "Rec.java").write_text(rec_class(prog))
        Path(d, "Drv.java").write_text(_java_driver(prog))
        r = _sh(["javac", "-J-XX:TieredStopAtLevel=1", "T.java", "Rec.java", "Drv.java"], d)
        if r.returncode:
            raise CompileError(r.stderr[:1500])
        if rows is None:
            return None
        Path(d, "in.txt").write_bytes("".join(
            f"{len(x[1]):04d}" + "".join(_enc(prog.linkage, y) for y in (x[0], *x[1]))
            if prog.steps else _enc(prog.linkage, x) for x in rows).encode("latin-1"))
        r = _sh(["java", "-XX:TieredStopAtLevel=1", "Drv"], d)
        if r.returncode:
            raise CompileError(r.stderr[:1500])
        res, out, i = Path(d, "out.txt").read_bytes().decode("latin-1"), [], 0
        for _ in rows:
            if prog.steps:
                out.append([])
                while res[i] != ";":
                    kind = {"S": "step", "E": "end", "!": "throws"}[res[i]]
                    row, i = (None, i + 1) if kind == "throws" else _got(prog, res, i + 1)
                    out[-1].append((kind, row))
                i += 1
                continue
            if res[i] == "!":
                out.append(None)
                i += 1
                continue
            row, i = _got(prog, res, i)
            out.append(row)
        return out


def _got(prog, res, i):
    row = {}
    for c in prog.linkage:
        j = res.index(":", i)
        i = j + 1 + int(res[i:j])
        v = res[j + 1:i]
        row[c.name] = v if c.text else Fraction(v) * 10 ** c.scale
    return row, i
