"""Decide whether a Java translation equals its COBOL original on every input.

Verdicts: proved | refuted (with an input) | unknown | unsupported.
Only `proved` opens the gate. The input space is every value the LINKAGE
PICTUREs admit, and the observable result is the final LINKAGE contents.
"""
from __future__ import annotations

import random
import time
from dataclasses import dataclass
from fractions import Fraction

import z3

from . import cobol, java, sem
from .sweep import Sweeper
from .sem import Chr, Not, Or, Unsupported, Val, num

LEAF_MS = 4_000     # one solver call
BUDGET_S = 60       # one whole proof
SIMULATE = 600      # random inputs used to guess equal inner terms
ENUMERATE = 10_000  # inputs with at most this many values may be tried one by one


class OutOfScope(Exception):
    """The COBOL itself is beyond the checker, whatever the translation."""


@dataclass
class Verdict:
    status: str
    detail: str = ""
    case: dict | None = None
    expected: dict | None = None
    actual: dict | None = None
    by: str = ""


def sample(prog, n, rng):
    """Inputs biased to boundaries and to the constants the program mentions."""
    consts = sorted({v for v in _constants(prog)})
    chars = sorted({c for c in _chars(prog)} | {32, 65, 90})
    rows = []
    for i in range(n):
        row = {}
        for f in prog.linkage:
            if f.text:
                row[f.name] = rng.choice(chars) if rng.random() < .9 else rng.randint(33, 126)
                continue
            top = 10 ** f.digits - 1
            kind = rng.random()
            if kind < .12:
                v = top - rng.choice((0, 0, 1))
            elif kind < .24:
                v = rng.choice((0, 0, 1))
            elif kind < .44 and consts:
                v = int(rng.choice(consts) * 10 ** f.scale) + rng.choice((-1, 0, 0, 1))
            elif kind < .75:
                v = rng.randint(0, 10 ** rng.randint(1, f.digits) - 1)
            else:
                v = rng.randint(0, top)
            v = max(-top, min(top, v))
            if not f.signed:
                v = abs(v)
            elif rng.random() < .35:
                v = -v
            row[f.name] = v
        rows.append(row)
    return rows


def _walk(node):
    if isinstance(node, (Val, Chr)):
        yield node
    elif isinstance(node, (list, tuple)):
        for x in node:
            yield from _walk(x)
    elif isinstance(node, cobol.Field):
        pass


def _nodes(prog):
    yield from _walk(prog.main)
    for p in prog.paras.values():
        yield from _walk(p)
    for _, vals in prog.conds.values():
        yield from _walk(vals)
    for f in prog.fields.values():
        if f.value is not None:
            yield f.value


def _constants(prog):
    return [Fraction(v.t, 10 ** v.s) for v in _nodes(prog) if isinstance(v, Val)]


def _chars(prog):
    return [v.t for v in _nodes(prog) if isinstance(v, Chr)]


def _concrete(prog, row):
    return {f.name: Chr(row[f.name]) if f.text else num(row[f.name], f.scale)
            for f in prog.linkage}


def _plain(prog, out):
    res = {}
    for f in prog.linkage:
        v = out[f.name]
        res[f.name] = v.t if f.text else Fraction(v.t, 10 ** v.s) * 10 ** f.scale
    return res


def eval_cobol(prog, row):
    return _plain(prog, cobol.Interp(prog).run(_concrete(prog, row)))


def eval_java(prog, jv, row):
    """Output fields, or None if the Java throws."""
    names = {f.name: f.java for f in prog.linkage}
    out, throws = jv.run({names[k]: v for k, v in _concrete(prog, row).items()})
    if throws is True:
        return None
    return _plain(prog, {k: out[j] for k, j in names.items()})


def _diff(prog, jv, row, by):
    want, got = eval_cobol(prog, row), eval_java(prog, jv, row)
    if want == got:
        return None
    return Verdict("refuted", "outputs differ" if got else "Java throws ArithmeticException",
                   row, want, got, by)


def check(prog, source, tests=300, seed=0, budget_s=BUDGET_S) -> Verdict:
    """`source` is a Java class that javac has already accepted."""
    sem.LEMMAS.clear()
    try:
        jv = java.Interp(source)
        rng = random.Random(seed)
        for row in sample(prog, tests, rng):
            if bad := _diff(prog, jv, row, "test"):
                return bad
        return _prove(prog, jv, budget_s)
    except Unsupported as e:
        return Verdict("unsupported", str(e))
    except RecursionError:
        return Verdict("unsupported", "expression too deep")


def _prove(prog, jv, budget_s):
    syms, domain, inputs = {}, [], {}
    for f in prog.linkage:
        x = syms[f.name] = z3.Int(f.name)
        lo, hi = (32, 126) if f.text else \
            (-(10 ** f.digits - 1) if f.signed else 0, 10 ** f.digits - 1)
        domain += [x >= lo, x <= hi]
        inputs[f.name] = Chr(x) if f.text else Val(x, f.scale, lo, hi)
    sem.LEMMAS.clear()
    want = cobol_term(prog, inputs, domain)
    jv.domain = domain
    got, throws = jv.run({f.java: inputs[f.name] for f in prog.linkage})
    goals = [("Java never throws", throws)]
    for f in prog.linkage:
        if got[f.java] is None:
            raise Unsupported(f"{f.java} may be null")
        goals.append((f.name, Not(sem.eq(want[f.name], got[f.java]))))
    deadline = time.monotonic() + budget_s
    facts = [*domain, *sem.LEMMAS]
    rows = sample(prog, SIMULATE, random.Random(1))
    rows = {n: [r[n] for r in rows] for n in syms}
    for name, bad in goals:
        if bad is False:
            continue
        bad = z3.BoolVal(True) if bad is True else z3.simplify(bad)
        res, m = _refute(bad, facts, rows, deadline)
        if res == z3.unsat:
            continue
        if res == z3.unknown:
            return Verdict("unknown", f"solver gave up on {name}")
        row = {k: m.eval(x, model_completion=True).as_long() for k, x in syms.items()}
        # A model is only reported once it reproduces on concrete values.
        return _diff(prog, jv, row, "solver") or \
            Verdict("unknown", f"counterexample for {name} did not replay")
    return Verdict("proved")


def cobol_term(prog, inputs, domain):
    """Symbolic run of the COBOL. Failure here is about the program itself."""
    try:
        return cobol.Interp(prog, domain).run(inputs)
    except Unsupported as e:
        raise OutOfScope(str(e)) from e


def _split_on(e):
    """The simplest branch condition in e, or None: inputs before computed terms."""
    seen, sizes, best = set(), {}, None

    def size(x):
        if x.get_id() not in sizes:
            sizes[x.get_id()] = 1 + sum(size(c) for c in x.children())
        return sizes[x.get_id()]

    def atoms(c):
        if z3.is_and(c) or z3.is_or(c) or z3.is_not(c):
            for x in c.children():
                yield from atoms(x)
        else:
            yield c

    todo = [e]
    while todo:
        x = todo.pop()
        if x.get_id() in seen:
            continue
        seen.add(x.get_id())
        if z3.is_app_of(x, z3.Z3_OP_ITE):
            for c in atoms(x.arg(0)):
                if best is None or size(c) < size(best):
                    best = c
        todo.extend(x.children())
    return best


def _refute(bad, facts, rows, deadline):
    """Look for a model of facts + bad.

    Merge equal inner terms; if that does not settle it, split on a branch
    condition and repeat on each side, where more terms coincide.
    """
    left = deadline - time.monotonic()
    if not z3.is_false(bad) and left > 0:
        some = {n: v[:64] for n, v in rows.items()}
        if len(next(iter(some.values()))) >= 4:
            bad = Sweeper(facts, some, time.monotonic() + left / 3).run(bad)
    if z3.is_false(bad):
        return z3.unsat, None
    left = deadline - time.monotonic()
    if left <= 0:
        return z3.unknown, None
    solver = z3.Solver()
    cond = _split_on(bad)
    solver.set("timeout", int(min(LEAF_MS if cond is None else LEAF_MS / 4,
                                  left * 1000)) + 1)
    solver.add(*facts, bad)
    res = solver.check()
    if res == z3.sat:
        return res, solver.model()
    if res == z3.unsat:
        return res, None
    r = _enumerate(bad, facts, deadline)
    if r[0] != z3.unknown or cond is None:
        return r
    holds = Sweeper(facts, rows, deadline).values(cond)
    for value in (True, False):
        side = cond if value else z3.Not(cond)
        r = _refute(z3.simplify(z3.substitute(bad, (cond, z3.BoolVal(value)))),
                    [*facts, side],
                    {n: [x for x, h in zip(v, holds) if h == value]
                     for n, v in rows.items()} if holds else rows, deadline)
        if r[0] != z3.unsat:
            return r
    return z3.unsat, None


def _inputs_in(e, seen, out):
    if e.get_id() not in seen:
        seen.add(e.get_id())
        if z3.is_const(e) and e.decl().kind() == z3.Z3_OP_UNINTERPRETED:
            out[e.decl().name()] = e
        for c in e.children():
            _inputs_in(c, seen, out)
    return out


def _enumerate(bad, facts, deadline):
    """Fix the input with the fewest admissible values to each of them in turn."""
    bounds = {}
    for f in facts:  # the domain facts are `x >= c` and `x <= c`
        if (z3.is_ge(f) or z3.is_le(f)) and z3.is_const(f.arg(0)) and \
                z3.is_int_value(f.arg(1)):
            lo, hi = bounds.get(f.arg(0).decl().name(), (None, None))
            c = f.arg(1).as_long()
            bounds[f.arg(0).decl().name()] = (c, hi) if z3.is_ge(f) else (lo, c)
    size = {n: bounds[n][1] - bounds[n][0] + 1 for n in _inputs_in(bad, set(), {})}
    name = min(size, key=size.get, default=None)
    if name is None or size[name] > ENUMERATE:
        return z3.unknown, None
    x, both = z3.Int(name), z3.And(bad, *facts)
    for v in range(bounds[name][0], bounds[name][1] + 1):
        if time.monotonic() > deadline:
            return z3.unknown, None
        at = z3.simplify(z3.substitute(both, (x, z3.IntVal(v))))
        if z3.is_false(at):
            continue
        solver = z3.Solver()
        solver.set("timeout", LEAF_MS // 4)
        solver.add(x == v, at)
        res = solver.check()
        if res != z3.unsat:
            return res, solver.model() if res == z3.sat else None
    return z3.unsat, None
