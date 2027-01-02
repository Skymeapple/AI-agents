"""Small integer tasks whose ground truth is decidable.

Each task has a finite input domain. Two programs are equivalent when they agree
on every point of it, so "is this candidate right?" is settled by enumeration
and never by opinion. That is what lets the other modules report a verifier's
error rate as a count rather than an estimate. The price is that every claim
stops at the edge of the domain.

``public`` are the examples a solver gets to see. ``equivalent`` are other
correct programs; ``bugs`` are plausible wrong ones. Both were written by hand
and their labels are checked by enumeration in the tests.
"""

from __future__ import annotations

from dataclasses import dataclass
from functools import cached_property
from itertools import product

SAFE_BUILTINS = {"min": min, "max": max, "abs": abs, "range": range, "int": int,
                 "bool": bool, "sum": sum, "len": len}
ERROR = ("error",)


def compile_fn(source: str, env: dict | None = None):
    """Compile ``source`` and return its function ``f``."""
    scope = {"__builtins__": SAFE_BUILTINS} if env is None else env
    exec(compile(source, "<candidate>", "exec"), scope)
    return scope["f"]


def outcome(fn, args) -> tuple:
    """Type-strict result, so that ``True`` is not accepted for ``1``."""
    try:
        value = fn(*args)
    except Exception:
        return ERROR
    return (type(value).__name__, value)


@dataclass(frozen=True)
class Task:
    name: str
    reference: str
    axes: tuple[range, ...]
    public: tuple[tuple[int, ...], ...]
    equivalent: tuple[str, ...]
    bugs: tuple[str, ...]

    @cached_property
    def domain(self) -> list[tuple[int, ...]]:
        return list(product(*self.axes))

    @cached_property
    def truth(self) -> dict[tuple[int, ...], tuple]:
        fn = compile_fn(self.reference)
        return {x: outcome(fn, x) for x in self.domain}

    def failures(self, fn, inputs=None):
        """Inputs on which ``fn`` differs from the reference, lazily."""
        for x in (self.domain if inputs is None else inputs):
            if outcome(fn, x) != self.truth[x]:
                yield x

    def passes(self, fn, inputs=None) -> bool:
        return next(self.failures(fn, inputs), None) is None


PAIR = (range(-32, 32),) * 2
TRIPLE = (range(-8, 8),) * 3

TASKS = (
    Task("midpoint", "def f(a, b):\n    return (a + b) // 2\n", PAIR,
         ((0, 0), (2, 4), (1, 9), (10, 20), (3, 6)),
         ("def f(a, b):\n    return a + (b - a) // 2\n",
          "def f(a, b):\n    return (a & b) + ((a ^ b) >> 1)\n"),
         ("def f(a, b):\n    return int((a + b) / 2)\n",
          "def f(a, b):\n    return a // 2 + b // 2\n")),
    Task("trunc_div",
         "def f(a, b):\n    if b == 0:\n        return 0\n    q = abs(a) // abs(b)\n"
         "    return q if (a < 0) == (b < 0) else -q\n", PAIR,
         ((6, 3), (7, 2), (1, 5), (9, 0), (0, 4)),
         ("def f(a, b):\n    return int(a / b) if b != 0 else 0\n",
          "def f(a, b):\n    if b == 0:\n        return 0\n    q = a // b\n"
          "    return q + 1 if q < 0 and q * b != a else q\n"),
         ("def f(a, b):\n    return a // b if b != 0 else 0\n",
          "def f(a, b):\n    if b == 0:\n        return 0\n    q = abs(a) // abs(b)\n"
          "    return q if a * b > 0 or a == 0 else -q - (a % b == 0)\n")),
    Task("clamp", "def f(x, lo, hi):\n    return max(lo, min(x, hi))\n", TRIPLE,
         ((5, 0, 7), (-3, 0, 7), (7, 0, 3), (0, 0, 0), (2, 1, 3)),
         ("def f(x, lo, hi):\n    if lo > hi:\n        return lo\n"
          "    return lo if x < lo else hi if x > hi else x\n",),
         ("def f(x, lo, hi):\n    return min(hi, max(x, lo))\n",
          "def f(x, lo, hi):\n    return lo if x < lo else hi if x > hi else x\n")),
    Task("sat_add",
         "def f(a, b):\n    s = a + b\n    if s > 31:\n        return 31\n"
         "    if s < -32:\n        return -32\n    return s\n", PAIR,
         ((1, 2), (-4, 4), (31, 31), (10, 5), (-3, -4)),
         ("def f(a, b):\n    return max(-32, min(31, a + b))\n",),
         ("def f(a, b):\n    return max(-31, min(31, a + b))\n",
          "def f(a, b):\n    return (a + b + 32) % 64 - 32\n",
          "def f(a, b):\n    return min(31, a + b)\n")),
    Task("median3", "def f(a, b, c):\n    return max(min(a, b), min(max(a, b), c))\n",
         TRIPLE, ((1, 2, 3), (3, 2, 1), (2, 3, 1), (5, 5, 1), (0, 0, 0)),
         ("def f(a, b, c):\n    return a + b + c - min(a, b, c) - max(a, b, c)\n",
          "def f(a, b, c):\n    if (a - b) * (b - c) >= 0:\n        return b\n"
          "    return a if (b - a) * (a - c) >= 0 else c\n"),
         ("def f(a, b, c):\n    if a <= b <= c or c <= b <= a:\n        return b\n"
          "    if b < a < c or c < a < b:\n        return a\n    return c if a != c else b\n",
          "def f(a, b, c):\n    return max(min(a, b), min(b, c))\n",
          # Written as an equivalent; enumeration showed it was not.
          "def f(a, b, c):\n    if (a <= b) == (b <= c):\n        return b\n"
          "    if (b <= a) == (a <= c):\n        return a\n    return c\n")),
    Task("overlap",
         "def f(a, b, c):\n    lo = max(0, b)\n    hi = min(a, c)\n    return max(0, hi - lo)\n",
         TRIPLE, ((5, 2, 7), (5, 0, 5), (3, 4, 7), (6, 1, 3), (0, 0, 0)),
         ("def f(a, b, c):\n    return sum(1 for t in range(max(b, 0), min(c, a)))\n",),
         ("def f(a, b, c):\n    return min(a, c) - max(0, b)\n",
          "def f(a, b, c):\n    return max(0, min(a, c) - b)\n",
          "def f(a, b, c):\n    return abs(min(a, c) - max(0, b))\n")),
    Task("leap", "def f(y):\n    return y % 4 == 0 and (y % 100 != 0 or y % 400 == 0)\n",
         (range(1, 4097),), ((2024,), (2023,), (2020,), (2001,), (1996,)),
         ("def f(y):\n    return y % (400 if y % 100 == 0 else 4) == 0\n",
          "def f(y):\n    return y % 16 == 0 if y % 25 == 0 else y % 4 == 0\n"),
         ("def f(y):\n    return y % 4 == 0\n",
          "def f(y):\n    return y % 4 == 0 and y % 100 != 0\n",
          "def f(y):\n    return y % 4 == 0 and (y % 100 != 0 or y % 400 == 0) and y != 4000\n")),
    Task("gcd",
         "def f(a, b):\n    a = abs(a)\n    b = abs(b)\n    for _ in range(12):\n"
         "        if b == 0:\n            return a\n        r = a % b\n        a = b\n"
         "        b = r\n    return a\n", PAIR,
         ((12, 8), (7, 3), (10, 5), (9, 6), (4, 4)),
         ("def f(a, b):\n    best = max(abs(a), abs(b)) if a == 0 or b == 0 else 1\n"
          "    if a != 0 and b != 0:\n        for d in range(1, 33):\n"
          "            if a % d == 0 and b % d == 0:\n                best = d\n    return best\n",),
         ("def f(a, b):\n    for _ in range(12):\n        if b == 0:\n            return a\n"
          "        r = a % b\n        a = b\n        b = r\n    return a\n",
          "def f(a, b):\n    a = abs(a)\n    b = abs(b)\n    for _ in range(3):\n"
          "        if b == 0:\n            return a\n        r = a % b\n        a = b\n"
          "        b = r\n    return a\n")),
    Task("round_half_even",
         "def f(n):\n    q = n // 4\n    r = n % 4\n"
         "    if r > 2 or (r == 2 and q % 2 == 1):\n        return q + 1\n    return q\n",
         (range(-2048, 2048),), ((0,), (4,), (5,), (7,), (6,)),
         ("def f(n):\n    return (n + 2) // 4 - (1 if n % 8 == 2 else 0)\n",),
         ("def f(n):\n    return (n + 2) // 4\n",
          "def f(n):\n    return int(n / 4 + 0.5)\n")),
    Task("hamming",
         "def f(a, b):\n    d = a ^ b\n    n = 0\n    for i in range(6):\n"
         "        n = n + ((d >> i) & 1)\n    return n\n",
         (range(64), range(64)), ((0, 0), (1, 0), (3, 1), (7, 0), (5, 5)),
         ("def f(a, b):\n    return sum((a >> i) % 2 != (b >> i) % 2 for i in range(6))\n",),
         ("def f(a, b):\n    d = a ^ b\n    n = 0\n    for i in range(5):\n"
          "        n = n + ((d >> i) & 1)\n    return n\n",
          "def f(a, b):\n    d = abs(a - b)\n    n = 0\n    for i in range(6):\n"
          "        n = n + ((d >> i) & 1)\n    return n\n")),
    Task("tiered_fee",
         "def f(amount, tier):\n    if amount <= 0:\n        return 0\n"
         "    if tier >= 3:\n        return amount // 20\n"
         "    if amount > 200:\n        return 10 + (amount - 200) // 20\n"
         "    return max(1, amount // 10)\n",
         (range(-24, 1000), range(4)),
         ((100, 1), (0, 1), (100, 3), (300, 1), (50, 0)),
         ("def f(amount, tier):\n    if amount <= 0:\n        return 0\n"
          "    if tier > 2:\n        return amount // 20\n"
          "    return max(1, amount // 10) if amount <= 200 else amount // 20\n",),
         ("def f(amount, tier):\n    if amount <= 0:\n        return 0\n"
          "    if tier >= 3:\n        return amount // 20\n"
          "    if amount > 200:\n        return 10 + (amount - 200) // 20\n"
          "    return amount // 10\n",
          "def f(amount, tier):\n    if amount <= 0:\n        return 0\n"
          "    if tier >= 3:\n        return max(1, amount // 20)\n"
          "    if amount > 200:\n        return 10 + (amount - 200) // 20\n"
          "    return max(1, amount // 10)\n")),
)
