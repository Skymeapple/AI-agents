"""Run COBOL and Java programs for real, on batches of inputs.

This is the arbiter for the checker itself: the interpreters in cobol.py and
java.py are only trusted as far as they agree with cobc and the JVM here.
Inputs and outputs are dicts of Python ints: a numeric field holds its value
times 10**scale, a PIC X field its code point.
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

available = bool(shutil.which("cobc") and shutil.which("javac"))


class CompileError(Exception):
    pass


def _sh(cmd, cwd, stdin=None, timeout=120):
    env = {**os.environ, "JAVA_TOOL_OPTIONS": "", "LC_ALL": "C.UTF-8"}
    return subprocess.run(cmd, cwd=cwd, input=stdin, text=True, env=env,
                          capture_output=True, timeout=timeout)


def _enc(fields, row):
    out = []
    for f in fields:
        v = row[f.name]
        out.append(chr(v) if f.text else f"{'-' if v < 0 else '+'}{abs(v):0{f.digits}d}")
    return "".join(out)


def _dec(fields, line):
    row, i = {}, 0
    for f in fields:
        n = 1 if f.text else f.digits + 1
        row[f.name] = ord(line[i]) if f.text else int(line[i:i + n])
        i += n
    return row


def _driver(prog):
    """A COBOL main that reads one line per case and calls the program."""
    src = prog.source
    io, to, back = [], [], []
    link = re.search(r"LINKAGE\s+SECTION\s*\.(.*?)PROCEDURE\s+DIVISION",
                     re.sub(r"\*>.*", "", src), re.I | re.S)[1]
    group = re.search(r"\b0?1\s+([\w-]+)\s*\.", link, re.I)
    if not group:
        raise CompileError("LINKAGE must be one group record")
    for n, f in enumerate(prog.linkage):
        pic = "X" if f.text else \
            f"S9({f.digits}) SIGN LEADING SEPARATE"
        io.append(f"   05 IO-{n} PIC {pic}.")
        if f.text:
            to.append(f"MOVE IO-{n} TO {f.name}")
            back.append(f"MOVE {f.name} TO IO-{n}")
        else:
            k = 10 ** f.scale
            to.append(f"COMPUTE {f.name} = IO-{n} / {k}")
            back.append(f"COMPUTE IO-{n} = {f.name} * {k}")
    nl = "\n"
    return f"""IDENTIFICATION DIVISION.
PROGRAM-ID. DRV.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
  SELECT FI ASSIGN TO "in.txt" ORGANIZATION LINE SEQUENTIAL.
  SELECT FO ASSIGN TO "out.txt" ORGANIZATION LINE SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD FI.
01 LI PIC X(2000).
FD FO.
01 LO PIC X(2000).
WORKING-STORAGE SECTION.
01 EOF-SW PIC 9 VALUE 0.
01 IO-REC.
{nl.join(io)}
{link}
PROCEDURE DIVISION.
MAIN-P.
  OPEN INPUT FI OUTPUT FO
  PERFORM UNTIL EOF-SW = 1
    READ FI AT END MOVE 1 TO EOF-SW
    NOT AT END
      MOVE LI TO IO-REC
      {(nl + "      ").join(to)}
      CALL "{prog.name}" USING {group[1]}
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
        Path(d, "in.txt").write_text(
            "".join(_enc(prog.linkage, x) + "\n" for x in rows))
        r = _sh(["./drv"], d)
        out = Path(d, "out.txt").read_text().split("\n")[:-1]
        if r.returncode or len(out) != len(rows):
            raise CompileError(f"COBOL run failed: {r.stderr[-500:]}")
        return [_dec(prog.linkage, line.ljust(2000)) for line in out]


def rec_class(prog):
    lines = [f"  {'String' if f.text else 'BigDecimal'} {f.java};" for f in prog.linkage]
    return "import java.math.BigDecimal;\nclass Rec {\n" + "\n".join(lines) + "\n}\n"


def _java_driver(prog):
    get, put, i = [], [], 0
    for f in prog.linkage:
        if f.text:
            get.append(f"r.{f.java} = l.substring({i}, {i + 1});")
            put.append(f"b.append('|').append(r.{f.java});")
            i += 1
        else:
            n = f.digits + 1
            get.append(f"r.{f.java} = new BigDecimal(new java.math.BigInteger("
                       f"l.substring({i}, {i + n})), {f.scale});")
            put.append(f"b.append('|').append(r.{f.java}.toPlainString());")
            i += n
    return """import java.math.BigDecimal;
import java.nio.file.*;
class Drv { public static void main(String[] a) throws Exception {
  StringBuilder b = new StringBuilder();
  for (String l : Files.readAllLines(Path.of("in.txt"))) {
    Rec r = new Rec();
    %s
    try { T.run(r); %s }
    catch (ArithmeticException | NullPointerException e) { b.append("!").append(e.getClass().getSimpleName()); }
    b.append("\\n");
  }
  Files.writeString(Path.of("out.txt"), b.toString());
} }
""" % ("\n    ".join(get), " ".join(put))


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
        Path(d, "in.txt").write_text(
            "".join(_enc(prog.linkage, x) + "\n" for x in rows))
        r = _sh(["java", "-XX:TieredStopAtLevel=1", "Drv"], d)
        if r.returncode:
            raise CompileError(r.stderr[:1500])
        out = []
        for line in Path(d, "out.txt").read_text().split("\n")[:-1]:
            if line.startswith("!"):
                out.append(None)
                continue
            row, i = {}, 1
            for f in prog.linkage:
                if f.text:
                    row[f.name], i = ord(line[i]), i + 2
                else:
                    j = line.find("|", i)
                    j = len(line) if j < 0 else j
                    row[f.name] = Fraction(line[i:j]) * 10 ** f.scale
                    i = j + 1
            out.append(row)
        return out
