"""Exact fixed-point values shared by the COBOL and the Java interpreters.

A `Val` is the integer `t` scaled by 10**-s, with a sound interval [lo, hi] on
`t`. `t` is a Python int or a Z3 integer term, so one interpreter serves both
for running a program on concrete inputs (every term folds to an int) and for
building the proof obligation. Testing the concrete mode against cobc and the
JVM therefore exercises the same code the proofs rely on.
"""
from __future__ import annotations

from dataclasses import dataclass

import z3


# Facts about quotients, collected while terms are built and handed to the
# solver. One proof at a time per process: check.check clears it.
LEMMAS: list = []


class Unsupported(Exception):
    """The program uses something outside the modelled subset."""


# --- booleans -------------------------------------------------------------
def And(a, b):
    if a is False or b is False:
        return False
    if a is True:
        return b
    return a if b is True else z3.And(a, b)


def Or(a, b):
    if a is True or b is True:
        return True
    if a is False:
        return b
    return a if b is False else z3.Or(a, b)


def Not(a):
    return (not a) if isinstance(a, bool) else z3.Not(a)


class Undefined(Unsupported):
    """The COBOL has no defined result on this input."""


@dataclass(frozen=True)
class Txt:
    """Text of a fixed length: one code point (int or Z3 term) per character."""
    t: tuple
    # When set: the characters are the decimal digits of this whole Val.
    num: object = None

    def __len__(self):
        return len(self.t)


@dataclass(frozen=True)
class Var:
    """Text whose length depends on the data.

    sizes: ((length, condition), ...), ascending; one condition holds. Only the
    characters before the length mean anything.
    """
    t: tuple
    sizes: tuple

    def over(self):
        """over()[i]: whether it is longer than i."""
        out, rest, sizes = [], False, list(self.sizes)
        for i in reversed(range(len(self.t))):
            while sizes and sizes[-1][0] > i:
                rest = Or(rest, sizes.pop()[1])
            out.append(rest if sizes else True)
        return out[::-1]


@dataclass(frozen=True)
class Chr:
    """A Java char."""
    v: object


MAX_TEXT = 1000       # characters in a text of varying length
MAX_FIXED = 32_768    # characters in a text put together by String.repeat
MAX_CHOICES = 40_000  # characters times lengths


def text(s: str) -> Txt:
    return Txt(tuple(map(ord, s)))


class _Unset:
    """Content of a data item or local that nothing has written yet."""
    def __repr__(self):
        return "UNSET"

    def __reduce__(self):
        return "UNSET"


UNSET = _Unset()


@dataclass(frozen=True)
class Val:
    t: object
    s: int
    lo: int
    hi: int
    # When set to (n, p, d): t == trunc(n * 10**p / d). Lets a later truncation be applied
    # to the exact quotient, which is the same number (nested truncation
    # towards zero composes) but a simpler term.
    quot: tuple | None = None
    # When set to (a, b): t == a.t * b.t
    prod: tuple | None = None

    @property
    def const(self):
        return isinstance(self.t, int)


def num(n: int, s: int = 0) -> Val:
    return Val(n, s, n, n)


def upto(t, hi) -> Val:
    """A whole number t that is known to lie in 0..hi."""
    return num(t) if isinstance(t, int) else Val(t, 0, 0, hi)


def parse_num(text: str) -> Val:
    whole, _, frac = text.partition(".")
    neg = whole.startswith("-")
    n = int((whole.lstrip("+-") or "0") + frac)
    return num(-n if neg else n, len(frac))


def mk(t, s, lo, hi, quot=None) -> Val:
    if lo == hi:
        return num(lo, s)
    return Val(t, s, lo, hi, quot)


def ite(c, a, b):
    if c is True:
        return a
    if c is False:
        return b
    if a is None or b is None:  # unassigned Java local; javac rejects its use
        return b if a is None else a
    if a is b:
        return a
    if a is UNSET or b is UNSET:
        return UNSET
    if type(a).__name__ == "Mode":
        if a == b:
            return a
        raise Unsupported("a rounding mode chosen by the data")
    if isinstance(a, Chr) or isinstance(b, Chr):
        if not (isinstance(a, Chr) and isinstance(b, Chr)):
            raise Unsupported("a choice between a char and another type")
        return Chr(ite(c, a.v, b.v))
    if isinstance(a, (Txt, Var)) or isinstance(b, (Txt, Var)):
        if not (isinstance(a, (Txt, Var)) and isinstance(b, (Txt, Var))):
            raise Unsupported("a choice between text and another type")
        if isinstance(a, Var) or isinstance(b, Var) or len(a) != len(b):
            return _either(c, a, b)
        t = tuple(x if same(x, y) else z3.If(c, _z(x), _z(y)) for x, y in zip(a.t, b.t))
        keep = a.num if a.num is not None and a.num is b.num else None
        return Txt(t, keep)
    if isinstance(a, (bool, z3.BoolRef)):
        return Or(And(c, a), And(Not(c), b))
    a, b = align(a, b)
    if a.const and b.const and a.t == b.t:
        return a
    return Val(z3.If(c, _z(a.t), _z(b.t)), a.s, min(a.lo, b.lo), max(a.hi, b.hi))


def same(x, y):
    """Certainly the same term."""
    if x is y:
        return True
    if isinstance(x, int) or isinstance(y, int):
        return isinstance(x, int) and isinstance(y, int) and x == y
    return x.eq(y)


def _z(t):
    return z3.IntVal(t) if isinstance(t, int) else t


def up(v: Val, s: int) -> Val:
    """Write v with s >= v.s decimal places (exact)."""
    if s == v.s:
        return v
    k = 10 ** (s - v.s)
    return mk(v.t * k, s, v.lo * k, v.hi * k)


def align(a: Val, b: Val):
    s = max(a.s, b.s)
    return up(a, s), up(b, s)


def add(a, b):
    a, b = align(a, b)
    return mk(a.t + b.t, a.s, a.lo + b.lo, a.hi + b.hi)


def neg(a):
    q = (neg(a.quot[0]), *a.quot[1:]) if a.quot else None
    return mk(-a.t, a.s, -a.hi, -a.lo, q)


def sub(a, b):
    return add(a, neg(b))


def mul(a, b):
    c = [a.lo * b.lo, a.lo * b.hi, a.hi * b.lo, a.hi * b.hi]
    v = mk(a.t * b.t, a.s + b.s, min(c), max(c))
    return v if v.const else Val(v.t, v.s, v.lo, v.hi, None, (a, b))


def lt(a, b):
    a, b = align(a, b)
    if a.hi < b.lo:
        return True
    if a.lo >= b.hi:
        return False
    return a.t < b.t


def eq(a, b):
    if isinstance(a, (Txt, Var)) or isinstance(b, (Txt, Var)):
        if not (isinstance(a, (Txt, Var)) and isinstance(b, (Txt, Var))):
            raise Unsupported("comparison between a number and text")
        if isinstance(a, Var) or isinstance(b, Var):
            return _var_eq(a, b)
        if len(a) != len(b):
            return False
        if a.num is not None and b.num is not None:
            return eq(a.num, b.num)
        out = True
        for x, y in zip(a.t, b.t):
            out = And(out, True if same(x, y) else x == y)
        return out
    a, b = align(a, b)
    if a.hi < b.lo or b.hi < a.lo:
        return False
    if a.const and b.const:
        return a.t == b.t
    return a.t == b.t


def text_lt(a: Txt, b: Txt):
    """a sorts before b, by code point; both equally long."""
    out = False
    for x, y in reversed(list(zip(a.t, b.t))):
        if not same(x, y):
            out = Or(x < y, And(x == y, out))
    return out


def compare(op, a, b):
    if op == "=":
        return eq(a, b)
    if op == "<>":
        return Not(eq(a, b))
    less = lt
    if isinstance(a, Txt) or isinstance(b, Txt):
        if not (isinstance(a, Txt) and isinstance(b, Txt) and len(a) == len(b)):
            raise Unsupported("ordering between texts of different lengths")
        less = text_lt
    return {"<": lambda: less(a, b), ">": lambda: less(b, a),
            "<=": lambda: Not(less(b, a)), ">=": lambda: Not(less(a, b))}[op]()


def absv(a):
    if a.lo >= 0:
        return a
    if a.hi <= 0:
        return neg(a)
    return Val(z3.If(a.t >= 0, a.t, -a.t), a.s, 0, max(-a.lo, a.hi))


# --- text whose length depends on the data ---
def sizes(x):
    return x.sizes if isinstance(x, Var) else ((len(x), True),)


def var(chars, found: dict):
    """Text of length k under condition found[k]. What no condition allows is
    the caller's case, as with a zero divisor."""
    found = {k: c for k, c in found.items() if c is not False}
    if not found:
        return Txt(())
    for k, c in found.items():
        if c is True or len(found) == 1:
            return Txt(tuple(chars[:k]))
    top = max(found)
    if top > MAX_TEXT:
        raise Unsupported("text that may get too long")
    return Var(tuple(chars[:top]), tuple(sorted(found.items())))


def length(x) -> Val:
    """The length, as a number."""
    (out, _), *more = sizes(x)
    v = num(out)
    for k, c in more:
        v = ite(c, num(k), v)
    return v


_known: dict = {}  # id of a term -> (the term, its leaves); ids last as long as terms


def _leaves(t):
    """{value: condition} of a term made of choices between constants, or None."""
    if t.get_id() not in _known:
        if len(_known) > 20_000:
            _known.clear()
        _known[t.get_id()] = t, _find_leaves(t)
    return _known[t.get_id()][1]


def _find_leaves(t):
    if z3.is_int_value(t):
        return {t.as_long(): True}
    if z3.is_app_of(t, z3.Z3_OP_ITE):
        c, a, b = t.children()
        a, b = _leaves(a), _leaves(b)
        if a is None or b is None or len(a) + len(b) > MAX_TEXT:
            return None
        return {k: Or(And(c, a.get(k, False)), And(Not(c), b.get(k, False))) for k in {**a, **b}}
    if z3.is_add(t) or z3.is_mul(t) or z3.is_sub(t):
        parts = [_leaves(x) for x in t.children()]
        if any(p is None for p in parts) or sum(len(p) > 1 for p in parts) > 1:
            return None
        out = parts[0]
        for p in parts[1:]:
            out = {x + y if z3.is_add(t) else x - y if z3.is_sub(t) else x * y: And(c, d)
                   for x, c in out.items() for y, d in p.items()}
        return out
    return None


def picks(v: Val, lo, hi) -> dict:
    """{k: condition that v is k} for the possible values k from lo to hi."""
    lo, hi = max(lo, v.lo), min(hi, v.hi)
    if v.const:
        return {v.t: True} if lo <= v.t <= hi else {}
    if hi - lo > MAX_TEXT:
        raise Unsupported("a length or position with too many values")
    found = _leaves(v.t)
    if found is None:
        found = {k: z3.simplify(v.t == k) for k in range(lo, hi + 1)}
        found = {k: c for k, c in found.items() if not z3.is_false(c)}
    return {k: c for k, c in found.items() if lo <= k <= hi}


def is_char(x, k):
    """x == k for a character, asked of each place that x may come from. What is
    known about one place then shows, which it does not inside a choice."""
    return _is_char(x, k, {})


def _is_char(x, k, done):
    if isinstance(x, int):
        return x == k
    if not z3.is_app_of(x, z3.Z3_OP_ITE):
        return x.as_long() == k if z3.is_int_value(x) else x == k
    if x.get_id() not in done:
        c, a, b = x.children()
        a, b = _is_char(a, k, done), _is_char(b, k, done)
        done[x.get_id()] = a if same_bool(a, b) else Or(And(c, a), And(Not(c), b))
    return done[x.get_id()]


def same_bool(a, b):
    return a is b or isinstance(a, z3.BoolRef) and isinstance(b, z3.BoolRef) and a.eq(b)


def _choices(*counts):
    n = 1
    for c in counts:
        n *= c
    if n > MAX_CHOICES:
        raise Unsupported("text with too many possible lengths")


def _select(options, default):
    """The character of the option whose condition holds."""
    out = default
    for c, x in options:
        if c is True:
            return x
        if out is None:
            out = x
        elif not same(x, out):
            out = z3.If(c, _z(x), _z(out))
    return 0 if out is None else out


def _either(c, a, b):
    m, n, k = a.t, b.t, min(len(a.t), len(b.t))
    chars = [x if same(x, y) else z3.If(c, _z(x), _z(y)) for x, y in zip(m, n)]
    x, y = dict(sizes(a)), dict(sizes(b))
    return var([*chars, *m[k:], *n[k:]], {
        i: Or(And(c, x.get(i, False)), And(Not(c), y.get(i, False))) for i in {**x, **y}})


def _var_eq(a, b):
    x, y, out = dict(sizes(a)), dict(sizes(b)), True
    for k in sorted({**x, **y}):
        p, q = x.get(k, False), y.get(k, False)
        out = And(out, Or(And(p, q), And(Not(p), Not(q))))
    longer = a.over() if isinstance(a, Var) else b.over()
    for c, p, q in zip(longer, a.t, b.t):
        if not same(p, q):
            out = And(out, Or(Not(c), p == q))
    return out


def cat(a, b, most=None):
    """a followed by b; only the first `most` characters matter to the caller."""
    if isinstance(a, Txt) and isinstance(b, Txt):
        return Txt(a.t + b.t)
    top = len(a.t) + len(b.t)
    if most is not None:
        top = min(top, most + 1)  # one more, to tell that it was too long
    _choices(top, len(sizes(a)))
    chars = [_select([(c, b.t[i - k]) for k, c in sizes(a) if 0 <= i - k < len(b.t)],
                     a.t[i] if i < len(a.t) else None) for i in range(top)]
    found = {}
    for k, c in sizes(a):
        for n, d in sizes(b):
            i = min(k + n, top)
            found[i] = Or(found.get(i, False), And(c, d))
    return var(chars, found)


def pad(a, n, fill=32) -> Txt:
    """Cut or filled to n characters."""
    if isinstance(a, Txt):
        return a if len(a) == n else Txt(a.t[:n] + (fill,) * (n - len(a)))
    chars = [x if c is True else z3.If(c, _z(x), _z(fill)) for c, x in zip(a.over(), a.t)]
    return Txt((*chars[:n], *(fill,) * (n - len(chars))))


def cut(a, start: dict, end: dict):
    """Characters start to end (exclusive); both as from picks. Positions beyond
    the text or out of order are the caller's case."""
    _choices(len(a.t), len(start))
    _choices(len(start), len(end))
    low = min(start, default=0)
    chars = [_select([(c, a.t[i + k]) for k, c in start.items() if i + k < len(a.t)], None)
             for i in range(max(0, max(end, default=0) - low))]
    found = {}
    for i, c in start.items():
        for j, d in end.items():
            if i <= j:
                found[j - i] = Or(found.get(j - i, False), And(c, d))
    return var(chars, found)


def strip(a, drop, left, right):
    """Without the characters for which drop(c) holds at the ends."""
    n = len(a.t)
    there = a.over() if isinstance(a, Var) else [True] * n
    keep = [And(c, Not(drop(x))) for c, x in zip(there, a.t)]
    end = dict(sizes(a))
    if right:
        end, rest = {}, True  # rest: nothing to keep from here on
        for i in reversed(range(n)):
            end[i + 1], rest = And(rest, keep[i]), And(rest, Not(keep[i]))
        end[0] = rest
    start = {0: True}
    if left:
        start, rest = {}, True
        for i in range(n):
            start[i], rest = And(rest, keep[i]), And(rest, Not(keep[i]))
        if right:  # all of it goes, and the end is 0
            start[0] = Or(start.get(0, False), rest)
        else:
            for k, c in end.items():
                start[k] = Or(start.get(k, False), And(rest, c))
    return cut(a, {k: c for k, c in start.items() if c is not False},
               {k: c for k, c in end.items() if c is not False})


def find(a, what: Txt):
    """({i: condition that `what` first occurs at i}, that it does not occur)"""
    m, found, none = len(what), {}, True
    _choices(len(a.t), m)
    there = a.over() if isinstance(a, Var) else [True] * len(a.t)
    for i in range(len(a.t) - m + 1):
        hit = there[i + m - 1] if m else True
        for x, y in zip(a.t[i:], what.t):
            hit = And(hit, True if same(x, y) else
                      is_char(x, y) if isinstance(y, int) else x == y)
        found[i], none = And(none, hit), And(none, Not(hit))
        if none is False:
            break
    return {k: c for k, c in found.items() if c is not False}, none


def every(a, test):
    """Whether test(c) holds for each character."""
    out = True
    for c, x in zip(a.over() if isinstance(a, Var) else [True] * len(a.t), a.t):
        out = And(out, Or(Not(c), test(x)))
    return out


def each(a, change):
    """The text with change(c) for each character c."""
    t = tuple(change(x) for x in a.t)
    return Var(t, a.sizes) if isinstance(a, Var) else Txt(t)


def between(c, lo, hi):
    return And(c >= lo, c <= hi)


def shift_case(lo, hi, by):
    """For `each`: adds `by` to the characters lo to hi."""
    def one(c):
        if isinstance(c, int):
            return c + by if lo <= c <= hi else c
        return z3.If(between(c, lo, hi), c + by, c)
    return one


def _signed(magnitude: Val, negative) -> Val:
    return ite(negative, neg(magnitude), magnitude)


def _divmod(n: Val, d: Val):
    """|n| div |d| and |n| mod |d| on raw integers; d == 0 is the caller's case."""
    n, d = absv(n), absv(d)
    if d.hi == 0:
        return num(0), num(0)
    if n.const and d.const:
        return num(n.t // d.t), num(n.t % d.t)
    lo = n.lo // d.hi
    hi = n.hi // max(d.lo, 1)
    if d.const and lo == hi:
        q = num(lo)
        return q, mk(n.t - lo * d.t, 0, n.lo - lo * d.t, n.hi - lo * d.t)
    if d.lo == 0:  # the d == 0 value is unconstrained, so give no upper fact
        q = Val(z3.If(_z(d.t) == 0, 0, _z(n.t) / _z(d.t)), 0, 0, hi)
        r = Val(z3.If(_z(d.t) == 0, 0, _z(n.t) % _z(d.t)), 0, 0, d.hi)
        return q, r
    return (mk(_z(n.t) / _z(d.t), 0, lo, hi),
            mk(_z(n.t) % _z(d.t), 0, 0, min(d.hi - 1, n.hi)))


def _raw(v):
    return Val(v.t, 0, v.lo, v.hi, None, v.prod) if v.s else v


def _factors(v):
    return [f for x in v.prod for f in _factors(x)] if v.prod else [v]


def _quotient_lemmas(n, d, q):
    """|x * y| div |d| <= |x| whenever |y| <= |d| and d != 0.

    This is what bounds a pro-rata amount by the full amount; the solver does
    not find it by itself because the product is nonlinear.
    """
    if d.const or q.const:
        return
    fs = _factors(n)
    for i, y in enumerate(fs):
        if y.const:
            continue
        rest = num(1)
        for j, f in enumerate(fs):
            if j != i:
                rest = mul(rest, absv(_raw(f)))
        cond = And(Not(lt(absv(d), absv(_raw(y)))), Not(eq(d, num(0))))
        LEMMAS.append(z3.Implies(cond, _z(q.t) <= _z(rest.t)))


def _isneg(n, d):
    a, b = lt(n, num(0)), lt(d, num(0))
    return Or(And(a, Not(b)), And(b, Not(a)))


def divide(a: Val, b: Val, s: int, mode: str = "DOWN") -> Val:
    """a / b rounded to s places. b == 0 must be handled by the caller."""
    return _round_quot(_raw(a), s + b.s - a.s, _raw(b), s, mode)


def _round_quot(n, p, d, s, mode):
    """(n * 10**p / d) rounded to an integer, labelled with scale s."""
    n0, d0 = n, d
    if mode == "HALF_UP":  # depends only on the first dropped digit
        p += 1
    if p >= 0:
        n = mul(n, num(10 ** p))
    else:
        d = mul(d, num(10 ** -p))
    sign = _isneg(n, d)
    quot = None
    q, r = _divmod(n, d)
    _quotient_lemmas(n, d, q)
    if mode == "DOWN":
        m, quot = q, (n0, p, d0)
    elif mode == "HALF_UP":
        m = _divmod(add(q, num(5)), num(10))[0]
    else:
        some = Not(eq(r, num(0)))
        twice, dd = mul(r, num(2)), absv(d)
        if mode == "UP":
            inc = some
        elif mode == "FLOOR":
            inc = And(some, sign)
        elif mode == "CEILING":
            inc = And(some, Not(sign))
        elif mode == "HALF_DOWN":
            inc = lt(dd, twice)
        elif mode == "HALF_EVEN":
            odd = eq(_divmod(q, num(2))[1], num(1))
            inc = Or(lt(dd, twice), And(eq(dd, twice), odd))
        else:
            raise Unsupported(f"rounding mode {mode}")
        m = add(q, ite(inc, num(1), num(0)))
    v = _signed(m, sign)
    return mk(v.t, s, v.lo, v.hi, quot)


def rescale(v: Val, s: int, mode: str = "DOWN") -> Val:
    if s < 0:
        raise Unsupported("negative scale")
    if s >= v.s:
        return up(v, s)
    if v.quot and mode in ("DOWN", "HALF_UP"):
        n, p, d = v.quot
        return _round_quot(n, p - (v.s - s), d, s, mode)
    return _round_quot(_raw(v), s - v.s, num(1), s, mode)


def remainder(a: Val, b: Val) -> Val:
    """Remainder with the sign of a. b == 0 must be handled by the caller."""
    a, b = align(a, b)
    if max(-a.lo, a.hi) < (b.lo if b.lo > 0 else 0):
        return a
    v = _signed(_divmod(_raw(a), _raw(b))[1], lt(_raw(a), num(0)))
    return mk(v.t, a.s, v.lo, v.hi)


def digits(v: Val, n: int) -> Txt:
    """The last n decimal digits of |v|, v being a whole number."""
    v, out, rest = absv(v), [], absv(v)
    for _ in range(n):
        rest, d = _divmod(rest, num(10))
        out.append(d.t + 48)
    return Txt(tuple(reversed(out)), v if v.hi < 10 ** n else None)


def all_digits(chars):
    out = True
    for c in chars:
        out = And(out, And(c >= 48, c <= 57))
    return out


def whole(txt: Txt) -> Val:
    """The number written by txt; the caller excludes anything but digits."""
    if txt.num is not None:
        return txt.num
    t = 0
    for c in txt.t:
        t = t * 10 + (c - 48)
    return num(t) if isinstance(t, int) else Val(t, 0, 0, 10 ** len(txt) - 1)
