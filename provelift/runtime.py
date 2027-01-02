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


def _driver(prog):
    """A COBOL main that reads one fixed-length record per case, binary-safe."""
    io, to, back = [], [], []
    roots = [r for r in prog.roots if r.section == "LINKAGE"]
    for n, c in enumerate(prog.linkage):
        pic = f"X({c.size})" if c.text else \
            (f"S9({c.digits - c.scale})" if c.digits > c.scale else "S") + \
            (f"V9({c.scale})" if c.scale else "") + " SIGN LEADING SEPARATE"
        io.append(f"   05 IO-{n} PIC {pic}.")
        ref = c.field.name + (f" ({', '.join(map(str, c.index))})" if c.index else "")
        to.append(f"MOVE IO-{n} TO {ref}")
        back.append(f"MOVE {ref} TO IO-{n}")
    nl, width = "\n", _width(prog.linkage)
    using = " ".join(r.name for r in roots if "REDEFINES" not in r.clauses)
    return f"""IDENTIFICATION DIVISION.
PROGRAM-ID. DRV.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
  SELECT FI ASSIGN TO "in.txt" ORGANIZATION SEQUENTIAL.
  SELECT FO ASSIGN TO "out.txt" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD FI.
01 LI PIC X({width}).
FD FO.
01 LO PIC X({width}).
WORKING-STORAGE SECTION.
01 EOF-SW PIC 9 VALUE 0.
01 IO-REC.
{nl.join(io)}
{nl.join(declare(roots))}
PROCEDURE DIVISION.
MAIN-P.
  OPEN INPUT FI OUTPUT FO
  PERFORM UNTIL EOF-SW = 1
    READ FI AT END MOVE 1 TO EOF-SW
    NOT AT END
      MOVE LI TO IO-REC
      {(nl + "      ").join(to)}
      CALL "{prog.name}" USING {using}
      {(nl + "      ").join(back)}
      MOVE IO-REC TO LO
      WRITE LO
    END-READ
  END-PERFORM
  CLOSE FI FO
  STOP RUN.
END PROGRAM DRV.
"""


def run_cobol(prog, rows):
    with tempfile.TemporaryDirectory() as d:
        # Separate modules: the packaged cobc 3.1.2 crashes when an INITIAL
        # program is linked into the same file as its caller.
        Path(d, "drv.cob").write_text(_driver(prog))
        Path(d, f"{prog.name}.cob").write_text(prog.source)
        for flag, name in (("-x", "drv"), ("-m", prog.name)):
            r = _sh(["cobc", flag, "-free", f"{name}.cob"], d)
            if r.returncode:
                raise CompileError(r.stderr[-1500:])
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
    return f"""import java.math.BigDecimal;
import java.nio.file.*;
import static java.nio.charset.StandardCharsets.ISO_8859_1;
class Drv {{
  static StringBuilder b = new StringBuilder();
  static void put(String s) {{ b.append(s.length()).append(':').append(s); }}
{defs}
  public static void main(String[] a) throws Exception {{
    String all = Files.readString(Path.of("in.txt"), ISO_8859_1);
    for (int i = 0; i < all.length(); i += {_width(prog.linkage)}) {{
      String l = all.substring(i, i + {_width(prog.linkage)});
      Rec r = new Rec();
      {call["get"]}
      int start = b.length();
      try {{ T.run(r); {call["put"]} }}
      catch (RuntimeException e) {{ b.setLength(start); b.append("!"); }}
    }}
    Files.writeString(Path.of("out.txt"), b.toString(), ISO_8859_1);
  }}
}}
"""


def compile_java(prog, source, rows=None):
    """Compile class T; with rows, also run it. A case that throws gives None.

    Output values are exact (Fraction) because Java may leave extra decimals.
    """
    from fractions import Fraction
    with tempfile.TemporaryDirectory() as d:
        Path(d, "T.java").write_text(source)
        Path(d, "Rec.java").write_text(rec_class(prog))
        Path(d, "Drv.java").write_text(_java_driver(prog))
        r = _sh(["javac", "-J-XX:TieredStopAtLevel=1", "T.java", "Rec.java", "Drv.java"], d)
        if r.returncode:
            raise CompileError(r.stderr[:1500])
        if rows is None:
            return None
        Path(d, "in.txt").write_bytes(
            "".join(_enc(prog.linkage, x) for x in rows).encode("latin-1"))
        r = _sh(["java", "-XX:TieredStopAtLevel=1", "Drv"], d)
        if r.returncode:
            raise CompileError(r.stderr[:1500])
        res, out, i = Path(d, "out.txt").read_bytes().decode("latin-1"), [], 0
        for _ in rows:
            if res[i] == "!":
                out.append(None)
                i += 1
                continue
            row = {}
            for c in prog.linkage:
                j = res.index(":", i)
                i = j + 1 + int(res[i:j])
                v = res[j + 1:i]
                row[c.name] = v if c.text else Fraction(v) * 10 ** c.scale
            out.append(row)
        return out
