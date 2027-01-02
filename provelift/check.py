"""Decide whether a Java translation equals its COBOL original on every input.

Verdicts: proved | refuted (with an input) | unknown | unsupported.
Only `proved` opens the gate. The input space is every value the LINKAGE
PICTUREs admit, with any of the 256 bytes in text. Inputs on which the COBOL
has no defined result are left out, and the observable result is the final
LINKAGE contents. Verdict.assumes names what was left out.

With outside steps (see cobol.py) the contents at each step are observable too,
and an outside step may answer anything. The proof goes from one step to the
next: from any two places where both versions can be at the same time, with
equal data, they reach the same kind of event with equal data. That covers
every number of steps.
"""
from __future__ import annotations

import random
import time
from dataclasses import dataclass
from fractions import Fraction

import z3

from . import cobol, java, sem
from .sweep import Sweeper
from .sem import And, Not, Or, Txt, Undefined, Unsupported, Val, num

LEAF_MS = 4_000     # one solver call
BUDGET_S = 60       # one whole proof
SIMULATE = 600      # random inputs used to guess equal inner terms
SHAPED = 400        # those of them in which texts begin and end anywhere
MERGE_ON = 264      # those used to merge terms; the others only to split cases
MAX_CASES = 4_000   # of where texts begin and end, in one goal
MAX_PAIRS = 300     # pairs of places a proof may visit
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
    assumes: tuple = ()
    answers: tuple = ()  # what each outside step left in the record before the difference
    events: tuple = ()   # what the COBOL and the Java did there: step, end, throws, endless


def sample(prog, n, rng):
    """Inputs biased to boundaries and to the constants the program mentions."""
    consts = sorted({v for v in _constants(prog)})
    texts = sorted({t for t in _texts(prog)})
    chars = sorted({*"".join(texts), " ", "A", "Z"})
    views, rows = _number_views(prog), []
    for i in range(n):
        row = {}
        for f in prog.linkage:
            if f.text:
                row[f.name] = _some_text(f.size, texts, chars, rng)
                if f.name in views and rng.random() < .6:
                    row[f.name] = _with_numbers(row[f.name], views[f.name], rng)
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


def _simulated(prog):
    """Inputs for guessing which inner terms are equal. Where a text begins and
    ends decides most of what STRING and TRIM do, so many places are tried."""
    rng = random.Random(1)
    rows = sample(prog, SIMULATE, rng)
    for row in rows[:SHAPED]:
        for f in prog.linkage:
            if f.text and f.size > 1 and rng.random() < .7:
                i, j = sorted((rng.randint(0, f.size), rng.randint(0, f.size)))
                i = j if rng.random() < .3 else i  # nothing but blanks
                row[f.name] = " " * i + "".join(
                    rng.choice("AZaz09 ") for _ in range(j - i)) + " " * (f.size - j)
    return rows


def _number_views(prog):
    """{text cell: [(offset in it, field)]}: numbers that REDEFINES it. Text at
    random would hardly ever hold digits in all of them."""
    out = {}
    for f in {id(f): f for found in prog.names.values() for _, f in found}.values():
        if f.alias and f.kind == "num" and not f.dims and f.usage in ("DISPLAY", "COMP"):
            for c in prog.linkage:
                if c.text and c.field.area == f.area and \
                        c.offset <= f.offset and f.offset + f.size <= c.offset + c.size:
                    out.setdefault(c.name, []).append((f.offset - c.offset, f))
    return out


def _with_numbers(text, views, rng):
    for at, f in views:
        v = rng.randint(0, 10 ** rng.randint(1, f.digits) - 1)
        raw = v.to_bytes(f.size, "big").decode("latin-1") if f.usage == "COMP" else \
            f"{v:0{f.size}d}"
        text = text[:at] + raw + text[at + f.size:]
    return text


def _some_text(n, texts, chars, rng):
    kind = rng.random()
    if kind < .45 and texts:
        return rng.choice(texts)[:n].ljust(n)
    if kind < .6:
        return "".join(rng.choice("0123456789") for _ in range(n))
    if kind < .65:
        return rng.choice(" \0\xff") * n
    if kind < .95:
        k = rng.randint(1, n)
        return "".join(rng.choice(chars) for _ in range(k)).ljust(n)
    return "".join(chr(rng.randint(0, 255)) for _ in range(n))


def _walk(node):
    if isinstance(node, (Val, Txt)):
        yield node
    elif isinstance(node, (list, tuple)):
        for x in node:
            yield from _walk(x)


def _nodes(prog):
    yield from _walk([body for _, body in prog.paras])
    yield from _walk([vals for found in prog.conds.values() for _, vals in found])
    yield from _walk(list(prog.initial.values()))


def _constants(prog):
    return [Fraction(v.t, 10 ** v.s) for v in _nodes(prog) if isinstance(v, Val)]


def _texts(prog):
    return ["".join(map(chr, v.t)) for v in _nodes(prog) if isinstance(v, Txt)]


def _concrete(prog, row):
    """row may leave out cells."""
    return {f.name: sem.text(row[f.name]) if f.text else num(row[f.name], f.scale)
            for f in prog.linkage if f.name in row}


def _plain(prog, out):
    res = {}
    for f in prog.linkage:
        v = out[f.name]
        res[f.name] = "".join(map(chr, v.t)) if f.text else Fraction(v.t, 10 ** v.s) * 10 ** f.scale
    return res


def eval_cobol(prog, row):
    """Output fields; raises Undefined when the COBOL has no defined result."""
    return _plain(prog, cobol.Interp(prog).run(_concrete(prog, row)))


def trace_cobol(prog, row, answers, at=None):
    """[(step | end | undefined, LINKAGE contents)]. An answer may leave out the
    cells that the outside step does not change."""
    got = cobol.Interp(prog).replay(_concrete(prog, row),
                                    [_concrete(prog, a) for a in answers], at)
    return [(k, v and _plain(prog, v)) for k, v in got]


def trace_java(prog, jv, row, answers, at=None):
    """Likewise, with `throws` and `endless` in place of `undefined`."""
    names = {f.name: f.java for f in prog.linkage}

    def fields(r):
        return {names[k]: v for k, v in _concrete(prog, r).items()}
    got = jv.replay(fields(row), [fields(a) for a in answers], at)
    return [(k, v and _plain(prog, {n: v[j] for n, j in names.items()})) for k, v in got]


def whole_answers(events, answers):
    """answers with every cell filled in, as far as the run got."""
    return [{**{k: int(v) if isinstance(v, Fraction) else v for k, v in row.items()}, **a}
            for (kind, row), a in zip(events, answers) if kind == "step"]


def sample_answers(prog, n, rng, longest=6):
    """For each of n runs, what the outside steps answer: often small changes."""
    rows = iter(sample(prog, n * longest, rng))
    out = []
    for _ in range(n):
        tape = []
        for _ in range(rng.choice((0, 1, 2, 3, longest))):
            row = next(rows)
            if rng.random() < .7:
                keep = rng.sample(sorted(row), min(len(row), rng.randint(1, 4)))
                row = {k: row[k] for k in keep}
            tape.append(row)
        out.append(tape)
    return out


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


def differing(want, got):
    """Index of the first event that differs, or None. Nothing is compared from
    the point on where the COBOL has no defined result."""
    for i, w in enumerate(want):
        if w[0] == "undefined":
            return None
        if i >= len(got) or got[i] != w:
            return i
    return None


def _diff_steps(prog, jv, row, answers, by):
    want = trace_cobol(prog, row, answers)
    got = trace_java(prog, jv, row, answers)
    i = differing(want, got)
    if i is None:
        return None
    (k, a), (j, b) = want[i], got[i]
    return Verdict("refuted", "Java never ends" if j == "endless" else
                   "Java throws ArithmeticException" if b is None
                   else "outputs differ" if k == j else "another order of outside steps",
                   row, a, b, by, answers=tuple(whole_answers(want, answers)[:i]),
                   events=(k, j))


def check(prog, source, tests=300, seed=0, budget_s=BUDGET_S) -> Verdict:
    """`source` is a Java class that javac has already accepted."""
    sem.LEMMAS.clear()
    cobol.WITNESS.clear()
    try:
        jv = java.Interp(source)
        rng = random.Random(seed)
        if prog.steps:
            for row, tape in zip(sample(prog, tests, rng), sample_answers(prog, tests, rng)):
                if bad := _diff_steps(prog, jv, row, tape, "test"):
                    return bad
            return _prove_steps(prog, jv, budget_s)
        if jv.steps:
            raise Unsupported("r.outside() where the COBOL has no outside step")
        for row in sample(prog, tests, rng):
            try:
                if bad := _diff(prog, jv, row, "test"):
                    return bad
            except Undefined:
                continue
        return _prove(prog, jv, budget_s)
    except Unsupported as e:
        return Verdict("unsupported", str(e))
    except RecursionError:
        return Verdict("unsupported", "expression too deep")


def symbols(prog):
    """(solver variables by cell, what the PICTUREs say about them, inputs)"""
    syms, domain, inputs = {}, [], {}
    for f in prog.linkage:
        if f.text:
            chars = [z3.Int(f"{f.name}#{i}") for i in range(f.size)]
            syms[f.name] = chars
            for x in chars:
                domain += [x >= 0, x <= 255]
            inputs[f.name] = Txt(tuple(chars))
            continue
        x = syms[f.name] = z3.Int(f.name)
        lo, hi = -(10 ** f.digits - 1) if f.signed else 0, 10 ** f.digits - 1
        domain += [x >= lo, x <= hi]
        inputs[f.name] = Val(x, f.scale, lo, hi)
    return syms, domain, inputs


def _flat(syms, rows):
    """Sampled inputs as values of the solver variables."""
    out = {}
    for n, x in syms.items():
        if isinstance(x, list):
            out.update({str(c): [ord(r[n][i]) for r in rows] for i, c in enumerate(x)})
        else:
            out[n] = [r[n] for r in rows]
    return out


def _prove(prog, jv, budget_s):
    syms, domain, inputs = symbols(prog)
    sem.LEMMAS.clear()
    want, undef = cobol_term(prog, inputs, domain)
    assumes = tuple(sorted(f"{x} is not compared" for x in prog.ignored))
    rows = _simulated(prog)
    cobol.WITNESS[:] = [Sweeper([], _flat(syms, rows), 0)]
    if undef is not False:
        rows = [r for r in rows if _defined(prog, r)]
        if not rows:
            raise OutOfScope("no sampled input has a defined result")
        domain.append(Not(undef))
        assumes += ("inputs with no defined COBOL result are left out",)
    jv.domain = domain
    got, throws = jv.run({f.java: inputs[f.name] for f in prog.linkage})
    goals = [("Java never throws", throws)]
    for f in prog.linkage:
        if got[f.java] is None or got[f.java] is sem.UNSET:
            raise Unsupported(f"{f.java} may be null")
        goals.append((f.name, Not(sem.eq(want[f.name], got[f.java]))))
    deadline = time.monotonic() + budget_s
    facts = [*domain, *sem.LEMMAS]
    res, name, row = _first(goals, facts, syms, _flat(syms, rows), deadline)
    if res == z3.unknown:
        return Verdict("unknown", f"solver gave up on {name}")
    if res == z3.sat:
        # A model is only reported once it reproduces on concrete values.
        try:
            bad = _diff(prog, jv, row, "solver")
        except Undefined:
            bad = None
        return bad or Verdict("unknown", f"counterexample for {name} did not replay")
    return Verdict("proved", assumes=assumes)


def _first(goals, facts, syms, rows, deadline):
    """(sat, name, input) for the first goal that can hold, (unknown, name, None)
    if that stays open, else (unsat, "", None)."""
    for name, bad in goals:
        if bad is False:
            continue
        bad = z3.BoolVal(True) if bad is True else z3.simplify(bad)
        res, m = _refute(bad, facts, rows, deadline)
        if res != z3.unsat:
            return res, name, _row(syms, m) if res == z3.sat else None
    return z3.unsat, "", None


def _row(syms, m):
    def val(x):
        return m.eval(x, model_completion=True).as_long()
    return {k: "".join(chr(val(c)) for c in x) if isinstance(x, list) else val(x)
            for k, x in syms.items()}


def _prove_steps(prog, jv, budget_s):
    """Visit every pair of places (behind an outside step, or the start) that
    both versions may be at together, and compare them up to the next event."""
    syms, domain, inputs = symbols(prog)
    deadline = time.monotonic() + budget_s
    assumes = {f"{x} is not compared" for x in prog.ignored}
    assumes.add("an outside step answers both versions alike, given the same data and "
                "history, and returns to the next statement or ends the run")
    # Inputs of the segments that lead to a pair; None if that is not known.
    chain, todo = {0: []}, [(None, None)]
    samples = _simulated(prog)
    cobol.WITNESS[:] = [Sweeper([], _flat(syms, samples), 0)]
    for n, (at, jat) in enumerate(todo):  # grows while it is walked
        if n >= MAX_PAIRS:
            return Verdict("unknown", "too many pairs of places")
        sem.LEMMAS.clear()
        want, run = segment(prog, inputs, domain, at)
        facts, rows = list(domain), samples
        if run.undef is not False:
            facts.append(Not(run.undef))
            assumes.add("inputs with no defined COBOL result are left out")
            rows = [r for r in rows if trace_cobol(prog, r, [], at)[0][0] != "undefined"]
            if not rows and not at:
                raise OutOfScope("no sampled input has a defined result")
        jv.domain = facts
        got, throws = jv.run({f.java: inputs[f.name] for f in prog.linkage}, jat)
        stop, jstop = _any(run.stops), _any(jv.stops)
        goals = [("Java never throws", throws),
                 ("the next outside step", Or(And(stop, Not(jstop)), And(jstop, Not(stop))))]
        for f in prog.linkage:
            if got[f.java] is None or got[f.java] is sem.UNSET:
                raise Unsupported(f"{f.java} may be null")
            goals.append((f.name, Not(sem.eq(want[f.name], got[f.java]))))
        facts += sem.LEMMAS
        rows = _flat(syms, rows)
        res, name, row = _first(goals, facts, syms, rows, deadline)
        if res == z3.unknown:
            return Verdict("unknown", f"solver gave up on {name} after {n} other segments")
        if res == z3.sat:
            bad = None
            if chain[n] is not None:
                first, *answers = [*chain[n], row]
                bad = _diff_steps(prog, jv, first, answers, "solver")
            return bad or Verdict("unknown", f"counterexample for {name} did not replay")
        places, jplaces = run.places_left, jv.places_left
        for i, c in run.stops.items():
            for j, d in jv.stops.items():
                both = And(c, d)
                pair = (places[i], jplaces[j])
                seen = todo.index(pair) if pair in todo else None
                if both is False or seen is not None and chain[seen] is not None:
                    continue
                solver = z3.Solver()
                solver.set("timeout", int(max(1, min(LEAF_MS, 1000 * (
                    deadline - time.monotonic())))))
                solver.add(*facts, both)
                res = solver.check()
                if res == z3.unsat:
                    continue
                if seen is None:
                    seen = len(todo)
                    todo.append(pair)
                    chain[seen] = None
                if res == z3.sat and chain[n] is not None:
                    chain[seen] = [*chain[n], _row(syms, solver.model())]
    return Verdict("proved", assumes=tuple(sorted(assumes)))


def _any(conds):
    out = False
    for c in conds.values():
        out = Or(out, c)
    return out


def _defined(prog, row):
    try:
        eval_cobol(prog, row)
        return True
    except Undefined:
        return False


def cobol_term(prog, inputs, domain):
    """Symbolic run of the COBOL: (outputs, condition for no defined result).

    Failure here is about the program itself.
    """
    out, run = segment(prog, inputs, domain)
    return out, run.undef


def segment(prog, inputs, domain, at=None):
    """(contents at the next event, the Interp that ran there from `at`)."""
    run = cobol.Interp(prog, domain)
    try:
        return run.run(inputs, at), run
    except Undefined as e:
        if at is None:
            raise OutOfScope(str(e)) from e
        run.undef, run.stops = True, {}  # whatever comes back, nothing is defined
        return inputs, run
    except Unsupported as e:
        raise OutOfScope(str(e)) from e


def segments(prog):
    """Runs the COBOL from every place it can stop at: [(contents, Interp)]."""
    _, domain, inputs = symbols(prog)
    todo, out = [None], []
    for at in todo:
        out.append(segment(prog, inputs, domain, at))
        todo += [p for p in out[-1][1].places_left if p not in todo]
        if len(todo) > MAX_PAIRS:
            raise OutOfScope("too many places to stop at")
    return out


def _split_on(e):
    """The simplest branch condition in e, or None: inputs before computed terms."""
    seen, inside, sizes, best = set(), set(), {}, None

    def size(x):
        if x.get_id() not in sizes:
            sizes[x.get_id()] = 1 + sum(size(c) for c in x.children())
        return sizes[x.get_id()]

    def atoms(c):
        if c.get_id() in inside:
            return
        inside.add(c.get_id())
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


def _by_extent(bad, facts, deadline):
    """Case by case where the texts in `bad` begin and end, or hold their first
    blank: what TRIM and STRING build is then put together from fixed pieces, and
    simplifying is nearly all it takes. None if that does not settle it."""
    size = z3.Probe("num-exprs")

    def weigh(e):
        goal = z3.Goal()
        goal.add(e)
        return size(goal)

    def quickly(bad, path):
        solver = z3.Solver()
        solver.set("timeout", LEAF_MS // 10)
        solver.add(*facts, *path, bad)
        res = solver.check()
        return res, solver.model() if res == z3.sat else None

    def ways(bad, text, ends=(0, -1)):
        """(size, (bad if they are equal, bad if not), comparison, end) for the
        better one of the outermost characters that bad still asks about."""
        best = None
        for end in ends:
            while text:
                x, k, same = text[end]
                other = z3.substitute(bad, (same, z3.BoolVal(False)))
                if not other.eq(bad):
                    sides = z3.simplify(z3.substitute(bad, (x, k))), z3.simplify(other)
                    cost = sum(map(weigh, sides))
                    if best is None or cost < best[0]:
                        best = cost, sides, same, end
                    break
                text.pop(end)
        return best

    todo = [(z3.simplify(bad), [], None, (0, -1))]
    for _ in range(MAX_CASES):
        if not todo:
            return z3.unsat, None
        bad, path, texts, ends = todo.pop()
        if z3.is_false(bad):
            continue
        if time.monotonic() > deadline:
            return None
        if weigh(bad) < 400 and (res := quickly(bad, path))[0] != z3.unknown:
            if res[0] == z3.sat:
                return res
            continue
        if texts is None:
            found, joined = _comparisons(bad)
            if block := _block(joined):
                chars, within = block
                todo += [(z3.simplify(z3.substitute(bad, *within)),
                          [*path, z3.Not(z3.And(*(same for _, _, same in chars)))], None, ends),
                         (z3.simplify(z3.substitute(bad, *((x, k) for x, k, _ in chars))),
                          [*path, *(same for _, _, same in chars)], None, ends)]
                continue
            # The text that matters most first, to its very end.
            texts = [(ways(bad, t), t) for t in _ends(found)]
            texts = [t for best, t in sorted((x for x in texts if x[0]), key=lambda x: x[0][0])]
        texts, best = [list(t) for t in texts], None
        while texts and not best:
            best = ways(bad, texts[0], ends) or ways(bad, texts[0])
            if not best:
                texts.pop(0)
        if best:
            _, (same, other), x, end = best  # a run of blanks is followed to its end
            todo += [(other, [*path, z3.Not(x)], texts, (0, -1)),
                     (same, [*path, x], texts, (end,))]
            continue
        res = quickly(bad, path)
        if res[0] != z3.unsat:
            return res if res[0] == z3.sat else None
    return None


def _compared(x):
    """(name of the text, place, character, constant) if the equation x compares
    a character of the input with a constant, else None."""
    a, b = x.children()
    a, b = (b, a) if z3.is_int_value(a) else (a, b)
    if z3.is_int_value(b) and z3.is_const(a) and "#" in a.decl().name():
        name, _, i = a.decl().name().rpartition("#")
        return name, int(i), a, b
    return None


def _comparisons(e):
    """What e compares with constants: {(text, constant): {place: (character,
    constant, comparison)}}, and [(and/or term, the same for what it joins)]."""
    # Terms can have 100,000 nodes, so this avoids the wrapper objects.
    core, ctx = z3.z3core, e.ctx_ref()
    seen, todo, atoms, found, joined = set(), [e.as_ast()], {}, {}, []

    def kind(x):
        if core.Z3_get_ast_kind(ctx, x) != z3.Z3_APP_AST:
            return None
        return core.Z3_get_decl_kind(ctx, core.Z3_get_app_decl(ctx, x))

    def atom(x):
        n = core.Z3_get_ast_id(ctx, x)
        if n not in atoms:
            atoms[n] = None
            if kind(x) == z3.Z3_OP_EQ:
                x = z3.BoolRef(x, e.ctx)
                if at := _compared(x):
                    atoms[n] = at[0], at[3].as_long(), at[1], (at[2], at[3], x)
        return atoms[n]

    while todo:
        x = todo.pop()
        n = core.Z3_get_ast_id(ctx, x)
        if n in seen:
            continue
        seen.add(n)
        k = kind(x)
        if k is None or k == z3.Z3_OP_EQ and atom(x):
            continue
        kids = [core.Z3_get_app_arg(ctx, x, i)
                for i in range(core.Z3_get_app_num_args(ctx, x))]
        todo += kids
        if k == z3.Z3_OP_OR:  # of what is not equal
            plain = [core.Z3_get_app_arg(ctx, c, 0) for c in kids if kind(c) == z3.Z3_OP_NOT]
        else:
            plain = kids if k == z3.Z3_OP_AND else []
        here = {}
        for at in map(atom, plain):
            if at:
                here.setdefault(at[:2], {})[at[2]] = at[3]
        if any(len(v) >= 4 for v in here.values()):
            joined.append((z3.BoolRef(x, e.ctx), here))
    for at in atoms.values():
        if at:
            found.setdefault(at[:2], {})[at[2]] = at[3]
    return found, joined


def _block(joined):
    """A text that is compared as a whole, as in IF MSG = SPACES: ([(character,
    constant, comparison)], what to put for the terms that say so if it differs),
    or None."""
    groups = {}
    for x, here in joined:
        for text, at in here.items():
            if len(at) >= 4:
                groups.setdefault(text, []).append((x, at))
    for found in groups.values():
        at = max((at for _, at in found), key=len)
        whole = [x for x, other in found if set(other) == set(at)]
        if 2 * len(whole) > len(found):  # unlike the runs of blanks that TRIM looks for
            return list(at.values()), [(x, z3.BoolVal(z3.is_or(x))) for x in whole]
    return None


def _ends(found):
    """[(character, constant, comparison)] in order of place, for each text of
    which several characters are compared with one constant."""
    return [[at[i] for i in sorted(at)] for at in found.values() if len(at) >= 4]


def _refute(bad, facts, rows, deadline, extents=True):
    """Look for a model of facts + bad.

    Merge equal inner terms; if that does not settle it, split on a branch
    condition and repeat on each side, where more terms coincide.
    """
    if extents and not z3.is_false(bad):
        res = _by_extent(bad, facts, time.monotonic() + (deadline - time.monotonic()) / 2)
        if res:
            return res
    left = deadline - time.monotonic()
    if not z3.is_false(bad) and left > 0:
        some = {n: v[:MERGE_ON] for n, v in rows.items()}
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
                     for n, v in rows.items()} if holds else rows, deadline, False)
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
