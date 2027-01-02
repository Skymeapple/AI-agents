"""Random programs, run by the interpreters and by the real toolchains.

Any disagreement is a bug in the trusted semantics and must be fixed (or the
construct refused) before a proof means anything.
"""
from __future__ import annotations

import random
import re
import textwrap
from concurrent.futures import ProcessPoolExecutor
from fractions import Fraction
from itertools import repeat
from multiprocessing import get_context

from . import check, cobol, java, runtime
from .sem import Undefined, Unsupported
from .sweep import Sweeper


def random_cobol(rng: random.Random) -> str:
    fields = []
    for i in range(6):
        ints, decs = rng.randint(0, 7), rng.choice((0, 0, 1, 2, 2, 3, 4))
        ints = max(ints, 1 if not decs else 0)
        sign = rng.choice(("S", ""))
        pic = sign + (f"9({ints})" if ints else "") + (f"V9({decs})" if decs else "")
        fields.append((f"F{i}", pic + rng.choice(("", " COMP-3", " COMP"))))
    names = [f[0] for f in fields] + ["W1", "W2"]

    def lit():
        return rng.choice(("0", "1", "2", "3", "7", "10", "12", "100", "365", "0.5",
                           "0.05", "1.25", "0.333", "99.99", "1000"))

    def atom():
        return rng.choice(names) if rng.random() < .7 else lit()

    def expr(d=0):
        r = rng.random()
        if d > 2 or r < .3:
            return atom()
        if r < .4:
            return f"({expr(d + 1)})"
        return f"({expr(d + 1)} {rng.choice('+-**/')} {expr(d + 1)})"

    def cond():
        c = f"{atom()} {rng.choice(('=', '<', '>', '<=', '>=', 'NOT =', 'IS NOT GREATER THAN'))} {atom()}"
        r = rng.random()
        if r < .2:
            return f"{c} {rng.choice(('AND', 'OR'))} {cond()}"
        if r < .3:
            return f'KD = "{rng.choice("ABZ")}"'
        if r < .4:
            return "IS-LOW"
        if r < .45:
            return f"NOT ({c})"
        return c

    def tgt():
        return rng.choice(names) + rng.choice((" ROUNDED", "", ""))

    def size(v, d):
        r = rng.random()
        if r < .55 or d > 1:
            return ""
        ok = f" NOT ON SIZE ERROR {stmt(d + 1)}" if r > .8 else ""
        return f" ON SIZE ERROR {stmt(d + 1)}{ok} END-{v}"

    def stmt(d=0):
        r = rng.random()
        if r < .35 or d > 2:
            return f"COMPUTE {tgt()} = {expr()}{size('COMPUTE', d)}"
        if r < .43:
            return f"ADD {atom()} {atom()} TO {tgt()}{size('ADD', d)}"
        if r < .47:
            return f"ADD {atom()} TO {atom()} GIVING {tgt()} {tgt()}{size('ADD', d)}"
        if r < .53:
            return f"SUBTRACT {atom()} FROM {tgt()}{size('SUBTRACT', d)}"
        if r < .58:
            return f"MULTIPLY {atom()} BY {tgt()}{size('MULTIPLY', d)}"
        if r < .62:
            return f"DIVIDE {atom()} INTO {tgt()}{size('DIVIDE', d)}"
        if r < .66:
            return f"DIVIDE {atom()} BY {atom()} GIVING {tgt()}{size('DIVIDE', d)}"
        if r < .74:
            return f"MOVE {atom()} TO {rng.choice(names)}"
        if r < .77:
            return rng.choice(('MOVE "B" TO KD', "SET IS-LOW TO TRUE"))
        if r < .89:
            return f"IF {cond()} {stmt(d + 1)} ELSE {stmt(d + 1)} END-IF"
        if r < .94:
            return (f"EVALUATE TRUE WHEN {cond()} {stmt(d + 1)} WHEN {cond()} "
                    f"{stmt(d + 1)} WHEN OTHER {stmt(d + 1)} END-EVALUATE")
        if r < .97:
            return (f"EVALUATE F0 WHEN 1 {stmt(d + 1)} WHEN 2 THRU 50 {stmt(d + 1)} "
                    "END-EVALUATE")
        return (f"PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > {rng.randint(1, 5)} "
                f"{stmt(d + 1)} END-PERFORM")

    data = "\n".join(f"   05 {n} PIC {p}." for n, p in fields)
    body = "\n".join(textwrap.fill(stmt(), 90, break_long_words=False,
                                  break_on_hyphens=False)
                    for _ in range(rng.randint(2, 5)))
    return f"""IDENTIFICATION DIVISION.
PROGRAM-ID. FZ IS INITIAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W1 PIC S9(5)V9(3) VALUE 0.
01 W2 PIC 9(4)V99 VALUE 12.5.
01 IX PIC 99 VALUE 0.
LINKAGE SECTION.
01 REC.
{data}
      88 IS-LOW VALUE 0 THRU 9.
   05 KD PIC X.
PROCEDURE DIVISION USING REC.
MAIN-PARA.
{body}
    GOBACK.
"""


def random_java(rng: random.Random) -> str:
    """Arithmetic over the record of JAVA_SHAPE, in every rounding mode."""
    names = ["r.a", "r.b", "r.c", "r.d"]
    modes = sorted(java.MODES)

    def expr(d=0):
        if d > 3 or rng.random() < .2:
            return rng.choice(names + ['new BigDecimal("0.125")', "BigDecimal.TEN",
                                       'new BigDecimal("-3.5")', "BigDecimal.valueOf(7)"])
        a, r = expr(d + 1), rng.random()
        if rng.random() < .1:
            k = rng.choice((3, 7, 10))
            return (f"new BigDecimal({rng.choice(names)}.intValue() "
                    f"{rng.choice('/%')} {k} * {k} - 4)")
        m = "RoundingMode." + rng.choice(modes)
        if r < .25:
            return f"{a}.divide({expr(d + 1)}, {rng.randint(0, 6)}, {m})"
        if r < .5:
            return f"{a}.setScale({rng.randint(0, 4)}, {m})"
        if r < .6:
            return f"{a}.{rng.choice(('abs', 'negate'))}()"
        if r < .65:
            return f"({cond(d + 1)} ? {a} : {expr(d + 1)})"
        op = rng.choice(("add", "subtract", "multiply", "remainder", "min", "max"))
        if rng.random() < .05:
            return f"{rng.choice(names)}.pow({rng.randint(0, 3)})"
        return f"{a}.{op}({expr(d + 1)})"

    def cond(d=0):
        op = rng.choice(("<", ">", "==", "!=", "<=", ">="))
        c = f"{expr(d + 2)}.compareTo({expr(d + 2)}) {op} 0" if rng.random() < .7 \
            else f"{expr(d + 2)}.signum() {op} 0"
        return f"{c} {rng.choice(('&&', '||'))} {cond(d + 1)}" if rng.random() < .2 else c

    def stmt(d=0):
        t, r = rng.choice(names), rng.random()
        fit = f"fit({expr()})"
        if r < .55 or d > 1:
            return f"{t} = {fit};"
        if r < .85:
            return f"if ({cond()}) {{ {stmt(d + 1)} }} else {{ {stmt(d + 1)} }}"
        if r < .9:
            return f"if ({cond()}) {{ return; }}"
        out = f"if ({cond()}) break; " if rng.random() < .5 else ""
        return (f"for (int i{d} = 0; i{d} < {rng.randint(1, 3)}; i{d}++) "
                f"{{ {stmt(d + 1)} {out}{stmt(d + 1)} }}")

    body = "\n    ".join(stmt() for _ in range(rng.randint(2, 4)))
    return f"""import java.math.BigDecimal;
import java.math.RoundingMode;
class T {{
  static BigDecimal fit(BigDecimal v) {{
    if (v.signum() < 0) {{ v = v.negate(); return v.remainder(new BigDecimal("10000")).negate(); }}
    return v.remainder(new BigDecimal("10000"));
  }}
  static void run(Rec r) {{
    {body}
  }}
}}
"""


def random_records(rng: random.Random) -> str:
    """Text, nested groups, tables, REDEFINES, byte views and control flow."""
    n1, n2, n3 = (rng.randint(1, 5) for _ in range(3))
    rows, use = rng.randint(2, 4), rng.choice(("", " COMP", " COMP-3"))
    sg = rng.choice(("", "S"))
    nums = ["N1", "N2", "C1", "TN ({})", "DAY-NO", "S1", "PART-A", "PART-B"]
    texts = ["T1", "T2", "TX ({})", "YMD", "PART-C", "KEY-A OF G1", "KEY-A OF G2"]
    groups = ["G1", "G2", "DATE-G", "TR ({})", "G3"]
    words = ['"A"', '"AB"', '"B "', '"00"', '"12"', '"0123"', "SPACES", "LOW-VALUES",
             "HIGH-VALUES", "ZEROS", '"ABCDEFGH"']

    def sub():
        return rng.choice(("1", "2", "IX", "IX", "IX", "IX", str(rows), str(rows),
                           rng.choice(("C1", "IX + 1", "IX - 1"))))

    def at(name):
        return name.format(sub())

    def num():
        return at(rng.choice(nums)) if rng.random() < .75 else rng.choice(("0", "1", "7", "12", "305"))

    def txt():
        r = rng.random()
        if r < .55:
            return at(rng.choice(texts))
        if r < .7:
            return rng.choice(("DATE-G (1:4)", "DATE-G (5:2)", "T1 (1:1)", "G1 (2:)",
                               "YMD (3:2)", "G2 (1:3)", "N1 (1:1)"))
        return at(rng.choice(groups))

    def cond():
        r = rng.random()
        op = rng.choice(("=", "NOT =", "<", ">", ">="))
        if r < .25:
            return f"{txt()} {op} {rng.choice(words)}"
        if r < .4:
            return f"{txt()} {op} {txt()}"
        if r < .5:
            return f"{at(rng.choice(nums))} {op} {num()}"
        if r < .58:
            return f"T1 {rng.choice(('=', '=', 'NOT =', '<'))} {rng.choice(words[:5])} " \
                   f"{rng.choice(('OR', 'OR', 'AND'))} {rng.choice(('', '', 'NOT = '))}{rng.choice(words[:5])}"
        if r < .66:
            return f"{rng.choice(('N1', 'N2'))} > 1 AND < {rng.randint(3, 400)}"
        if r < .74:
            return f"{rng.choice(('IS-GOOD', 'HOT (1)', 'HOT (IX)'))}"
        if r < .82:
            return f"{rng.choice(('T1', 'YMD', 'T2'))} IS {rng.choice(('', 'NOT '))}NUMERIC"
        if r < .88:
            return f'YMD {op} "{rng.choice(("19991231", "2000", "20240101"))}"'
        if r < .92:
            return f'{rng.choice(("N1", "DAY-NO"))} {op} {rng.choice(words[3:7] + words[7:10])}'
        return f"({cond()}) {rng.choice(('AND', 'OR'))} ({cond()})"

    def stmt(d=0):
        r = rng.random()
        if r < .18:
            return f"MOVE {txt()} TO {txt()}"
        if r < .26:
            return f"MOVE {rng.choice(words)} TO {txt()}"
        if r < .36:
            return f"MOVE {num()} TO {at(rng.choice(nums))} {at(rng.choice(nums))}"
        if r < .42:
            return f"MOVE {rng.choice(('N1', 'C1', 'DAY-NO', 'SN', '5', '017', 'TN (1)'))} " \
                   f"TO {at(rng.choice(texts))}"
        if r < .46:
            return f"MOVE {rng.choice(('T1', 'YMD', 'T2', 'YMD (1:4)'))} TO {rng.choice(('N1', 'N2', 'C1', 'SN'))}"
        if r < .51:
            return f"INITIALIZE {at(rng.choice(groups[:3] + ['TABLE-G', 'TR (1)', 'TR (2)', 'N1', 'T2']))}"
        if r < .6:
            return f"COMPUTE {at(rng.choice(nums))} = {num()} {rng.choice('+-*')} {num()}"
        if r < .66:
            return f"ADD {num()} TO {at(rng.choice(nums))}"
        if r < .7:
            size = " ON SIZE ERROR MOVE 1 TO N1 END-DIVIDE" if rng.random() < .5 else ""
            return f"DIVIDE {num()} BY {rng.choice(('N1', '7', 'S1'))} GIVING " \
                   f"{rng.choice(('N2', 'C1'))}{rng.choice(('', ' ROUNDED'))} REMAINDER {rng.choice(('SN', 'DAY-NO', 'W1'))}{size}"
        if r < .73:
            return rng.choice(("SET IS-GOOD TO TRUE", "SET IX TO 2", "SET IX UP BY 1", "SET HOT (2) TO TRUE"))
        if d > 1:
            return "CONTINUE"
        if r < .84:
            return f"IF {cond()} {stmt(d + 1)} ELSE {stmt(d + 1)} {stmt(d + 1)} END-IF"
        if r < .88:
            return (f'EVALUATE T1 WHEN "A" WHEN "B" {stmt(d + 1)} WHEN "C" THRU "K" '
                    f"{stmt(d + 1)} WHEN OTHER {stmt(d + 1)} END-EVALUATE")
        if r < .92:
            return f"PERFORM SUB-P THRU SUB-X"
        leave = rng.choice(("", f"IF {cond()} EXIT PERFORM END-IF",
                            f"IF {cond()} EXIT PERFORM CYCLE END-IF"))
        return (f"PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > {rows} {stmt(d + 1)} "
                f"{leave} {stmt(d + 1)} END-PERFORM")

    def some(n):
        return "\n".join(textwrap.fill(stmt(), 90, break_long_words=False,
                                       break_on_hyphens=False) for _ in range(n))

    def sub_stmt():
        s = stmt(1)
        return "CONTINUE" if "SUB-P" in s else s
    return f"""IDENTIFICATION DIVISION.
PROGRAM-ID. FZ IS INITIAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W1 PIC S9(4)V99 VALUE 0.
LINKAGE SECTION.
01 REC.
   05 G1.
      10 KEY-A PIC X({n1}).
      10 N1 PIC 9({n2}).
      10 T1 PIC X({n3}).
         88 IS-GOOD VALUE "A" "AB" SPACES.
   05 G2.
      10 KEY-A PIC X({n1}).
      10 N2 PIC 9({n2}).
      10 FILLER PIC X({n3}).
   05 DATE-G.
      10 YR PIC 9(4).
      10 MO PIC 9(2).
      10 DAY-NO PIC 9(2).
   05 YMD REDEFINES DATE-G PIC X(8).
   05 PARTS REDEFINES DATE-G.
      10 PART-A PIC 9(3).
      10 PART-B PIC S9(3){rng.choice(("", "", " COMP"))}.
      10 PART-C PIC X(2).
   05 TABLE-G.
      10 TR OCCURS {rows} TIMES INDEXED BY IY.
         15 TN PIC {sg}9(3){use}.
            88 HOT VALUE 100 THRU 999.
         15 TX PIC X(2).
   05 G3.
      10 SN PIC S9(3).
      10 T2 PIC X(3).
01 C1 PIC S9(4) COMP.
01 S1 PIC S9(3)V99 COMP-3.
01 IX PIC 9(2).
PROCEDURE DIVISION USING REC C1 S1 IX.
MAIN-PARA.
    IF IX < 1 OR > {rows} MOVE 1 TO IX END-IF
{some(rng.randint(1, 4))}
    PERFORM SUB-P THRU SUB-X
    {"IF " + cond() + " GOBACK END-IF" if rng.random() < .3 else "CONTINUE"}
{some(1)}
    GOBACK.
SUB-P.
    IF {cond()} GO TO {rng.choice(("SUB-X", "SUB-M"))} END-IF
    {sub_stmt()}.
SUB-M.
    {"IF " + cond() + " EXIT PARAGRAPH END-IF" if rng.random() < .4 else "CONTINUE"}
    {sub_stmt()}.
SUB-X.
    EXIT.
"""


def random_strings(rng: random.Random) -> str:
    """STRING, and the FUNCTIONs on text, over items that hold padded words."""
    a, b, c = rng.randint(1, 6), rng.randint(2, 7), rng.randint(4, 14)
    words = ['"A B"', '" ab"', '"  Az  "', '"A"', '"x-Y "', '"z{`@["', "SPACES", '"12"']
    sizes = {"A": a, "B": b, "OUT": c}

    def item():
        x = rng.random()
        if x < .45:
            return rng.choice(("A", "B", "B", "OUT", "GA", "TT (1)", "TT (I)"))
        if x < .6:
            return f"FUNCTION TRIM({rng.choice(('A', 'B', 'GA', 'OUT', 'TT (I)'))}" \
                   f"{rng.choice(('', '', ' TRAILING', ' LEADING'))})"
        if x < .7:
            return f"FUNCTION {rng.choice(('UPPER', 'LOWER'))}-CASE({item()})"
        if x < .85:
            n = rng.choice(("A", "B", "OUT"))
            return f"{n} ({rng.choice(('1', '1', 'I', str(rng.randint(1, sizes[n]))))}:" \
                   f"{rng.choice(('', '1', 'I', 'L', 'L'))})"
        return rng.choice(("N", "SN", "I"))

    def length(x):
        # The FUNCTION is declined for part of an item, the special register is not.
        part = ":" in x and not x.startswith("FUNCTION")
        return f"LENGTH OF {x}" if part else f"FUNCTION LENGTH({x})"

    def piece():
        x = rng.random()
        by = rng.choice(("SIZE", "SIZE", "SIZE", "SPACE", '"  "', '"A"', "B", "LOW-VALUES"))
        e = rng.choice((*words, '"-"', "0", "17")) if x < .3 else item()
        more = f" {rng.choice((*words, 'N'))}" if x > .8 else ""
        return f"{e}{more} DELIMITED BY {by}"

    def cond():
        x = rng.random()
        if x < .4:
            return f"{item()} {rng.choice(('=', '=', 'NOT =', '<', '>'))} {rng.choice((*words, item()))}"
        if x < .8:
            return f"{length(item())} {rng.choice(('=', '>', '<'))} " \
                   f"{rng.choice(('0', '1', '2', 'L', 'N'))}"
        return f"{rng.choice(('A', 'B (1:L)', 'OUT (I:2)'))} IS NUMERIC"

    def stmt(d=0):
        x = rng.random()
        if x < .4:
            to = rng.choice(("OUT", "OUT", "B", "TT (2)", "OUT (2:3)", "GB", "VB"))
            at = " WITH POINTER P" if rng.random() < .3 else ""
            bad = f" ON OVERFLOW {stmt(d + 1)}" if rng.random() < .3 and d < 2 else ""
            good = f" NOT ON OVERFLOW {stmt(d + 1)}" if bad and rng.random() < .5 else ""
            own = {"GB": "OUT", "VB": "B"}.get(to, to.split()[0])
            parts = own  # an item that shares storage with the target is declined
            while re.search(rf"(?<![\w\"-]){own}(?![\w-])", parts):
                parts = " ".join(piece() for _ in range(rng.randint(1, 4)))
            return f"STRING {parts} INTO {to}{at}{bad}{good} END-STRING"
        if x < .6:
            return f"MOVE {item()} TO {rng.choice(('A', 'B', 'OUT', 'TT (I)', 'GA'))}"
        if x < .7:
            return f"COMPUTE {rng.choice(('N', 'L', 'I'))} = {length(item())}{rng.choice(('', ' + 1'))}"
        if x < .75:
            return f"MOVE LENGTH OF {rng.choice(('A', 'GA', 'N', 'TT', 'L'))} TO N"
        if x < .8:
            return f"MOVE {rng.choice((1, 1, 2, c, c + 1, 0))} TO P"
        return "CONTINUE" if d > 1 else \
            f"IF {cond()} {stmt(d + 1)} ELSE {stmt(d + 1)} END-IF"

    body = "\n".join(textwrap.fill(stmt(), 90, break_long_words=False, break_on_hyphens=False)
                     for _ in range(rng.randint(2, 5)))
    return f"""IDENTIFICATION DIVISION.
PROGRAM-ID. FS IS INITIAL.
DATA DIVISION.
LINKAGE SECTION.
01 REC.
   05 GA.
      10 A PIC X({a}).
      10 N PIC 9(3).
   05 B PIC X({b}).
   05 BV REDEFINES B.
      10 VA PIC X.
      10 VB PIC X({b - 1}).
   05 GB.
      10 OUT PIC X({c}).
   05 TT PIC X(3) OCCURS 2 TIMES.
   05 SN PIC S9(3).
   05 I PIC 9.
   05 L PIC 9(2).
   05 P PIC 9(2).
PROCEDURE DIVISION USING REC.
MAIN-PARA.
    IF I < 1 OR > 2 MOVE 1 TO I END-IF
    MOVE {rng.choice((1, 1, 3))} TO P
{body}
    GOBACK.
"""


def random_java_strings(rng: random.Random) -> str:
    """Strings whose length depends on the data, and chars."""
    def text(d=0):
        x = rng.random()
        if x < .3 or d > 2:
            return rng.choice(("r.s", "r.t[0]", "r.t[1]", '" A "', '"b"', '""', "w"))
        if x < .5:
            return f"{text(d + 1)}{rng.choice(('.strip()', '.trim()', '.stripTrailing()', '.stripLeading()'))}"
        if x < .65:
            return f"({text(d + 1)} + {rng.choice((text(d + 1), char()))})"
        if x < .75:
            return f"cut({text(d + 1)}, {number()}, {number()})"
        if x < .8:
            return f'String.format("%-{rng.choice((1, 3, 6))}s", {text(d + 1)})'
        if x < .85:
            return f'"{rng.choice(("x", "- "))}".repeat({number()})'
        if x < .9:
            return f"{rng.choice(('String.valueOf', 'Character.toString'))}({char()})"
        return rng.choice((f"up({text(d + 1)})", f"end({text(d + 1)})",
                           f"({cond()} ? {text(d + 1)} : {text(d + 1)})"))

    def char():
        return rng.choice(("'a'", "' '", "c", "c", "r.s.charAt(1)", f"r.s.charAt({number()} % 4)"))

    def number():
        return rng.choice(("0", "1", "2", "i", "w.length()", "r.k.intValue()", f"len({text(3)})",
                           "r.s.indexOf(' ') + 1", 'r.s.indexOf("A") + 1'))

    def cond():
        return rng.choice((
            f"{text(3)}.equals({text(2)})", f"{text(2)}.isEmpty()", f"{text(2)}.isBlank()",
            f"{char()} {rng.choice(('==', '!=', '<', '>='))} {char()}", f"{number()} < {number()}",
            f'{text(2)}.startsWith("A")', f'{text(2)}.matches("[0-9]{rng.choice("+*")}")'))

    def stmt(d=0):
        x = rng.random()
        if x < .3:
            return f'r.s = ({text()} + "    ").substring(0, 4);'
        if x < .4:
            return f'r.t[{rng.randint(0, 2)}] = String.format("%-2s", {text()}).substring(0, 2);'
        if x < .6:
            return f"w = cut({text()}, 0, 9);"
        if x < .7:
            return f"c = {char()};"
        if x < .8:
            return f"i = {rng.choice((number(), 'c - 30', 'c / 9'))};"
        if x < .85:
            return "r.n = new BigDecimal(c + w.length());"
        return f"if ({cond()}) {{ {stmt(d + 1)} }} else {{ {stmt(d + 1)} }}" if d < 2 else "i++;"

    body = "\n    ".join(stmt() for _ in range(rng.randint(2, 6)))
    return f"""import java.math.BigDecimal;
class T {{
  static int len(String x) {{
    return x.length();
  }}
  static String cut(String x, int from, int to) {{
    int b = to < 0 ? 0 : to > x.length() ? x.length() : to;
    return x.substring(from < 0 ? 0 : from > b ? b : from, b);
  }}
  static String end(String x) {{
    int n = x.length();
    while (n > 0 && x.charAt(n - 1) == ' ') {{
      n--;
    }}
    return x.substring(0, n);
  }}
  static String up(String x) {{
    String out = "";
    for (int j = 0; j < x.length(); j++) {{
      char a = x.charAt(j);
      out = out + (a >= 'a' && a <= 'z' ? (char) (a - 32) : a);
    }}
    return out;
  }}
  static void run(Rec r) {{
    int i = 0;
    char c = r.s.charAt(0);
    String w = "A";
    {body}
  }}
}}
"""


def random_java_text(rng: random.Random) -> str:
    """Strings and arrays over the record of JAVA_TEXT_SHAPE."""
    def idx():
        return rng.choice(("0", "1", "2", "i", "i", "r.k.intValue()"))

    def four():
        return rng.choice((
            "r.s", "r.s", f"r.t[{idx()}] + r.t[{idx()}]", '"AB" + " ".repeat(2)', '"    "',
            "r.s.substring(1, 4) + r.s.substring(0, 1)", 'String.format("%04d", r.n.toBigInteger())',
            'r.s.substring(2).concat("\\u0000\\u00ff")', f"({cond()} ? r.s : \"0012\")"))

    def cond():
        return rng.choice((
            f'r.s.equals({rng.choice(("r.s", chr(34) + "AB  " + chr(34)))})', "r.s.isBlank()",
            f'r.t[{idx()}].compareTo("AB") {rng.choice(("<", ">=", "=="))} 0',
            'r.s.matches("[0-9]+")', 'r.s.matches("\\\\d{4}")', 'r.s.startsWith("A")',
            f"r.v[{idx()}].signum() > 0", "r.s.substring(0, 2).compareTo(r.s.substring(2)) < 0",
            f"r.v[{idx()}].compareTo(r.n) < 0", "r.s.length() == r.t.length + 1"))

    def stmt(d=0):
        x = rng.random()
        if x < .2:
            return f"r.s = {four()};"
        if x < .4:
            a = rng.randint(0, 2)
            return f"r.t[{idx()}] = ({four()}).substring({a}, {a + 2});"
        if x < .55:
            return f"r.v[{idx()}] = r.v[{idx()}].add(r.n).remainder(new BigDecimal(1000));"
        if x < .65:
            return rng.choice((
                'if (r.s.matches("[0-9]*")) { r.n = new BigDecimal(r.s); }',
                f"r.n = new BigDecimal(r.s.charAt({rng.randrange(4)}) * 9 + 1);"))
        if d > 1:
            return "r.n = r.v[i];"
        if x < .85:
            return f"if ({cond()}) {{ {stmt(d + 1)} }} else {{ {stmt(d + 1)} }}"
        return f"for (i = 0; i < r.v.length; i++) {{ {stmt(d + 1)} {stmt(d + 1)} }} i = 1;"

    body = "\n    ".join(stmt() for _ in range(rng.randint(2, 5)))
    return f"""import java.math.BigDecimal;
class T {{
  static void run(Rec r) {{
    int i = 0;
    {body}
  }}
}}
"""


def random_steps(rng: random.Random) -> str:
    """random_records with outside steps in many places, also in open loops."""
    head, body = random_records(rng).split("MAIN-PARA.")
    n = 0

    def step():
        nonlocal n
        n += 1
        return f'MOVE {n} TO STEP-NO CALL "OUTSIDE" USING REC C1 S1 IX STEP-NO'

    def more(m):
        x = rng.random()
        if m[0] == "PERFORM SUB-P THRU SUB-X" and x < .4:
            until = rng.choice(('T1 = "A"', "N1 > 5", "IS-GOOD"))
            return f"PERFORM UNTIL {until}\n{rng.choice((step(), m[0]))}\n{m[0]} END-PERFORM"
        return f"{m[0]}\n{step()}\n" if x < .35 else m[0]
    body = re.sub(r"CONTINUE|ELSE|WHEN OTHER|PERFORM SUB-P THRU SUB-X|END-DIVIDE", more, body)
    head = head.replace("PROCEDURE DIVISION USING REC C1 S1 IX",
                        "01 STEP-NO PIC 9(3).\nPROCEDURE DIVISION USING REC C1 S1 IX STEP-NO")
    return f"{head}MAIN-PARA.\n    {step() if rng.random() < .5 else 'CONTINUE'}{body}"


def random_java_steps(rng: random.Random) -> str:
    """random_java_text with outside steps, also in helpers and open loops."""
    body = random_java_text(rng).split("int i = 0;")[1].rsplit("}", 2)[0]

    def more(m):
        x = rng.random()
        if x < .2:
            return m[0] + " r.outside();"
        if x < .3:
            return m[0] + " if (ask(r)) { r.k = BigDecimal.ONE; } else { r.outside(); }"
        if x < .4:
            return m[0] + ' while (!r.s.equals("AB  ")) { if (r.k.signum() == 0) { break; } ask(r); }'
        if x < .5:
            return m[0] + " r.n = next(r, i);"
        return m[0]
    body = re.sub(r"[{;](?= |\n)", lambda m: m[0] if rng.random() < .3 else more(m),
                  re.sub(r"for \(.*?\) \{", lambda m: m[0].replace("; ", ";"), body))
    return f"""import java.math.BigDecimal;
class T {{
  static boolean ask(Rec r) {{
    r.outside();
    return r.s.isBlank();
  }}
  static BigDecimal next(Rec r, int j) {{
    if (r.k.signum() > 0) {{
      r.outside();
      return r.v[j];
    }}
    return r.v[2];
  }}
  static void run(Rec r) {{
    int i = 0;{body}}}
}}
"""


JAVA_TEXT_SHAPE = """IDENTIFICATION DIVISION.
PROGRAM-ID. SH IS INITIAL.
DATA DIVISION.
LINKAGE SECTION.
01 REC.
   05 S PIC X(4).
   05 N PIC 9(4).
   05 K PIC 9.
   05 TAB OCCURS 3.
      10 T PIC X(2).
      10 V PIC S9(3).
PROCEDURE DIVISION USING REC.
M.
    CONTINUE
    GOBACK.
"""


JAVA_SHAPE = """IDENTIFICATION DIVISION.
PROGRAM-ID. SH IS INITIAL.
DATA DIVISION.
LINKAGE SECTION.
01 REC.
   05 A PIC S9(3)V99.
   05 B PIC S9(2).
   05 C PIC S9(1)V9.
   05 D PIC 9(4)V999.
PROCEDURE DIVISION USING REC.
M.
    CONTINUE
    GOBACK.
"""


def one_cobol(seed, rows, make=random_cobol):
    """(status, detail). status: agree | disagree | unsupported."""
    src = make(random.Random(seed))
    try:
        prog = cobol.parse(src)
        data, mine = [], []
        for r in check.sample(prog, rows, random.Random(seed)):
            try:
                mine.append(check.eval_cobol(prog, r))
                data.append(r)
            except Undefined:
                pass
        if not data:
            return "unsupported", "no input with a defined result"
    except Unsupported as e:
        return "unsupported", str(e)
    return _compare(src, data, mine, runtime.run_cobol(prog, data))


def one_records(seed, rows):
    return one_cobol(seed, rows, random_records)


def one_java_text(seed, rows):
    return one_java(seed, rows, random_java_text, JAVA_TEXT_SHAPE)


def one_strings(seed, rows):
    status = one_cobol(seed, rows, random_strings)
    return status if status[0] != "agree" else one_symbolic(seed, rows, random_strings)


def one_java_strings(seed, rows):
    status = one_java(seed, rows, random_java_strings, JAVA_TEXT_SHAPE)
    return status if status[0] != "agree" else \
        one_symbolic_java(seed, rows, random_java_strings)


def one_java(seed, rows, make=random_java, shape=JAVA_SHAPE):
    src = make(random.Random(seed))
    prog = cobol.parse(shape)
    data = check.sample(prog, rows, random.Random(seed))
    try:
        jv = java.Interp(src)
        mine = [check.eval_java(prog, jv, r) for r in data]
    except Unsupported as e:
        return "unsupported", str(e)
    return _compare(src, data, mine, runtime.compile_java(prog, src, data))


JAVA_STEPS_SHAPE = JAVA_TEXT_SHAPE.replace("    CONTINUE", '    CALL "OUTSIDE" USING REC')


def _cases(prog, n, seed):
    rng = random.Random(seed)
    return list(zip(check.sample(prog, n, rng), check.sample_answers(prog, n, rng)))


def _compare_runs(src, cases, mine, real):
    for (row, answers), a, b in zip(cases, mine, real):
        if a != b:
            return "disagree", f"{src}\ninput {row}\nanswers {answers}\nmodel {a}\nreal  {b}"
    return "agree", ""


def one_steps(seed, rows, make=random_steps):
    """Whole runs with outside steps, against cobc and then symbolically."""
    src = make(random.Random(seed))
    try:
        prog = cobol.parse(src)
        if not prog.steps:
            return "unsupported", "no outside step"
        cases, mine, real, traces = _cases(prog, rows, seed), [], [], []
        for row, answers in cases:
            got = check.trace_cobol(prog, row, answers)
            traces.append(got)
            if got[-1][0] != "undefined":
                mine.append(got)
                real.append((row, check.whole_answers(got, answers)))
    except Unsupported as e:
        return "unsupported", str(e)
    status = _compare_runs(src, real, mine, runtime.trace_cobol(prog, real))
    if status[0] == "disagree":
        return status
    syms, domain, inputs = check.symbols(prog)

    def segment(at):
        out, run = check.segment(prog, inputs, domain, at)
        return out, run.undef, run.stops, run.places_left
    try:
        return _compare_runs(src, cases, traces, _walk(prog, syms, segment, cases, "undefined"))
    except check.OutOfScope as e:
        return "unsupported", str(e)


def one_java_steps(seed, rows, make=random_java_steps):
    src, prog = make(random.Random(seed)), cobol.parse(JAVA_STEPS_SHAPE)
    try:
        jv, cases = java.Interp(src), _cases(prog, rows, seed)
        mine = [check.trace_java(prog, jv, *c) for c in cases]
        # A real run of an endless loop would not come back.
        ends = [x for x in zip(cases, mine) if x[1][-1][0] != "endless"]
        if not ends:
            return "unsupported", "no run that ends"
        cases, mine = zip(*ends)
        real = [(row, check.whole_answers(got, a)) for (row, a), got in zip(cases, mine)]
        status = _compare_runs(src, real, mine, runtime.trace_java(prog, src, real))
        if status[0] == "disagree":
            return status
        syms, jv.domain, inputs = check.symbols(prog)

        def segment(at):
            out, throws = jv.run({c.java: inputs[c.name] for c in prog.linkage}, at)
            return {c.name: out[c.java] for c in prog.linkage}, throws, jv.stops, jv.places_left
        return _compare_runs(src, cases, mine, _walk(prog, syms, segment, cases, "throws"))
    except Unsupported as e:
        return "unsupported", str(e)


def _walk(prog, syms, segment, cases, off_name):
    """What the symbolic segments, put together, say about concrete runs."""
    import z3
    events = [[] for _ in cases]
    todo = [(None, [(i, row, answers) for i, (row, answers) in enumerate(cases)])]
    while todo:
        at, here = todo.pop()
        out, off, stops, places = segment(at)
        data = [row for _, row, _ in here]
        res = _at(prog, out, off, syms, data)
        sw = Sweeper([], check._flat(syms, data), 0)
        on = {j: [c] * len(data) if isinstance(c, bool) else sw.values(z3.simplify(c))
              for j, c in stops.items()}
        go = {}
        for k, (i, _, answers) in enumerate(here):
            hit = [j for j in on if on[j][k]]
            if len(hit) > 1:
                raise AssertionError("two places at once")
            events[i].append((off_name, None) if res[k] is None else
                             ("step" if hit else "end", res[k]))
            if res[k] is not None and hit and answers:
                row = check.whole_answers([("step", res[k])], answers)[0]
                go.setdefault(hit[0], []).append((i, row, answers[1:]))
        todo += [(places[j], rest) for j, rest in go.items()]
    return events


def one_symbolic(seed, rows, make=random_records):
    """The symbolic run, which proofs rest on, against the concrete one."""
    src = make(random.Random(seed))
    try:
        prog = cobol.parse(src)
        syms, domain, inputs = check.symbols(prog)
        want, undef = check.cobol_term(prog, inputs, domain)
    except (Unsupported, check.OutOfScope) as e:
        return "unsupported", str(e)
    data = check.sample(prog, rows, random.Random(seed))
    mine = []
    for r in data:
        try:
            mine.append(check.eval_cobol(prog, r))
        except Undefined:
            mine.append(None)
    return _compare(src, data, mine, _at(prog, want, undef, syms, data))


def one_symbolic_java(seed, rows, make=random_java_text):
    src, prog = make(random.Random(seed)), cobol.parse(JAVA_TEXT_SHAPE)
    data = check.sample(prog, rows, random.Random(seed))
    try:
        jv = java.Interp(src)
        mine = [check.eval_java(prog, jv, r) for r in data]
        syms, jv.domain, inputs = check.symbols(prog)
        got, throws = jv.run({c.java: inputs[c.name] for c in prog.linkage})
    except Unsupported as e:
        return "unsupported", str(e)
    got = {c.name: got[c.java] for c in prog.linkage}
    return _compare(src, data, mine, _at(prog, got, throws, syms, data))


def _at(prog, out, off, syms, data):
    """Symbolic outputs evaluated on each input; None where `off` holds."""
    import z3
    flat = check._flat(syms, data)
    sw = Sweeper([], flat, 0)

    def values(t):
        return [t] * len(data) if isinstance(t, (int, bool)) else sw.values(z3.simplify(t))
    offs, res = values(off), [{} for _ in data]
    for c in prog.linkage:
        v = out[c.name]
        if c.text:
            # Whatever an input without a defined result gives is dropped below.
            col = ["".join(chr(ch) if 0 <= ch < 256 else "?" for ch in t)
                   for t in zip(*[values(t) for t in v.t])]
        else:
            col = [Fraction(t, 10 ** v.s) * 10 ** c.scale for t in values(v.t)]
        for r, x in zip(res, col):
            r[c.name] = x
    return [None if o else r for o, r in zip(offs, res)]


def _compare(src, data, mine, real):
    for row, a, b in zip(data, mine, real):
        if a != b:
            return "disagree", f"{src}\ninput {row}\nmodel {a}\nreal  {b}"
    return "agree", ""


def run(n, rows=200, seed=0, workers=4):
    out = {}
    with ProcessPoolExecutor(workers, get_context("spawn")) as ex:  # Z3 is not thread-safe
        for kind, fn in (("cobol", one_cobol), ("records", one_records), ("java", one_java),
                         ("java text", one_java_text), ("steps", one_steps),
                         ("java steps", one_java_steps), ("strings", one_strings),
                         ("java strings", one_java_strings)):
            res = list(ex.map(fn, range(seed, seed + n), repeat(rows)))
            out[kind] = {k: sum(r[0] == k for r in res)
                         for k in ("agree", "disagree", "unsupported")}
            out[kind]["examples"] = [r[1] for r in res if r[0] == "disagree"][:5]
            out[kind]["reasons"] = sorted({r[1] for r in res if r[0] == "unsupported"})[:10]
    return out
