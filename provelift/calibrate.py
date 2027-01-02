"""Random programs, run by the interpreters and by the real toolchains.

Any disagreement is a bug in the trusted semantics and must be fixed (or the
construct refused) before a proof means anything.
"""
from __future__ import annotations

import random
import textwrap
from concurrent.futures import ThreadPoolExecutor

from . import check, cobol, java, runtime
from .sem import Unsupported


def random_cobol(rng: random.Random) -> str:
    fields = []
    for i in range(6):
        ints, decs = rng.randint(0, 7), rng.choice((0, 0, 1, 2, 2, 3, 4))
        ints = max(ints, 1 if not decs else 0)
        sign = rng.choice(("S", ""))
        pic = sign + (f"9({ints})" if ints else "") + (f"V9({decs})" if decs else "")
        fields.append((f"F{i}", pic + rng.choice(("", " COMP-3"))))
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


def one_cobol(seed, rows):
    """(status, detail). status: agree | disagree | unsupported."""
    src = random_cobol(random.Random(seed))
    try:
        prog = cobol.parse(src)
        data = check.sample(prog, rows, random.Random(seed))
        mine = [check.eval_cobol(prog, r) for r in data]
    except Unsupported as e:
        return "unsupported", str(e)
    return _compare(src, data, mine, runtime.run_cobol(prog, data))


def one_java(seed, rows):
    src = random_java(random.Random(seed))
    prog = cobol.parse(JAVA_SHAPE)
    data = check.sample(prog, rows, random.Random(seed))
    try:
        jv = java.Interp(src)
        mine = [check.eval_java(prog, jv, r) for r in data]
    except Unsupported as e:
        return "unsupported", str(e)
    return _compare(src, data, mine, runtime.compile_java(prog, src, data))


def _compare(src, data, mine, real):
    for row, a, b in zip(data, mine, real):
        if a != b:
            return "disagree", f"{src}\ninput {row}\nmodel {a}\nreal  {b}"
    return "agree", ""


def run(n, rows=200, seed=0, workers=4):
    out = {}
    with ThreadPoolExecutor(workers) as ex:
        for kind, fn in (("cobol", one_cobol), ("java", one_java)):
            res = list(ex.map(lambda s: fn(s, rows), range(seed, seed + n)))
            out[kind] = {k: sum(r[0] == k for r in res)
                         for k in ("agree", "disagree", "unsupported")}
            out[kind]["examples"] = [r[1] for r in res if r[0] == "disagree"][:5]
            out[kind]["reasons"] = sorted({r[1] for r in res if r[0] == "unsupported"})[:10]
    return out
