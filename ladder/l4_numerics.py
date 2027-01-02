"""Level 4: large-range computation and benchmark statistics.

L2 checked a few thousand n; this level checks every n up to ``n_max``
(default 10^6) and measures what a reader would want to know about a bound
that survived:

* **Counterexample search** over the full range, then at about 190
  **extremal probes** far beyond it (primorials up to 6e17, powers of 2 and 3,
  large primes): many statements about omega or tau first fail at n no sieve
  reaches, e.g. omega(n) = 7 needs n >= 510510. Both are pass criteria.
* **Equality-set characterisation.** The set where the bound is attained is
  compared, exactly, with named classes of integers (primes, prime powers,
  squarefree numbers, powers of two, ...). "Equality iff n is prime" is the
  kind of structural statement that turns an inequality into a theorem worth
  stating -- and it is only claimed on the range checked.
* **Sharpness by decade.** For each decade, the extreme value of lhs/rhs. A
  ratio that stays near 1 means the bound is asymptotically sharp; one that
  drifts away means it is only sharp for small n.
"""

from __future__ import annotations

import math
import time
from dataclasses import dataclass, field

import numpy as np

from .conjecture import Conjecture, evaluate


PRIMES_15 = (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47)
# primes far beyond any sieve range, small enough for trial division to confirm
LARGE_PRIMES = (998244353, 1000000007, 2147483647)


def extremal_probes() -> list[int]:
    """n far beyond the sieve where arithmetic functions take extreme values.

    Primorials (smallest n with a given omega, up to 6e17), powers of 2 and 3,
    primorials times powers of 2 (highly composite-like), large primes and
    their products. Factorisation stays cheap because the factors are small or
    known.
    """
    out: set[int] = set()
    prim = 1
    for p in PRIMES_15:
        prim *= p
        out.add(prim)
        for j in range(1, 6):
            out.add(prim * 2**j)
    out.update(2**k for k in range(1, 61))
    out.update(3**k for k in range(1, 38))
    out.update(LARGE_PRIMES)
    out.update(a * b for a in LARGE_PRIMES for b in LARGE_PRIMES if a < b)
    out.update(2 * p for p in LARGE_PRIMES)
    return sorted(out)


def _naive_fast(n: int) -> dict[str, int]:
    """Like functions.naive, but divides out the known primes first."""
    f: dict[int, int] = {}
    m = n
    for p in PRIMES_15 + LARGE_PRIMES:
        while m % p == 0:
            f[p] = f.get(p, 0) + 1
            m //= p
    if m != 1:
        raise ValueError(f"probe {n} has an unexpected factor {m}")
    tau = sigma = phi = rad = 1
    for p, e in f.items():
        tau *= e + 1
        sigma *= (p ** (e + 1) - 1) // (p - 1)
        phi *= (p - 1) * p ** (e - 1)
        rad *= p
    return {"n": n, "tau": tau, "sigma": sigma, "phi": phi, "omega": len(f), "rad": rad}


def probe(c: Conjecture) -> int | None:
    """Smallest extremal probe n >= n0 where the statement fails, or None."""
    for n in extremal_probes():
        if n >= c.n0 and not bool(c.holds(_naive_fast(n))):
            return n
    return None


def classes(T: dict) -> dict[str, np.ndarray]:
    """Named sets of integers, as boolean masks over 0..N."""
    n = T["n"]
    prime = T["tau"] == 2
    pp = T["omega"] == 1
    pow2 = (n > 0) & ((n & (n - 1)) == 0)
    sqfree = (T["rad"] == n) & (n > 0)
    one = n == 1
    return {
        "{1}": one,
        "primes": prime,
        "primes and 1": prime | one,
        "prime powers": pp,
        "prime powers and 1": pp | one,
        "powers of 2": pow2,
        "squarefree numbers": sqfree,
        "squarefree numbers > 1": sqfree & ~one,
        "primes and 4": prime | (n == 4),
        "even numbers": (n % 2 == 0) & (n > 0),
    }


@dataclass
class NumericsResult:
    passed: bool
    n_max: int
    n_checked: int
    seconds: float
    witness: int | None = None
    reason: str = ""
    n_probes: int = 0
    n_boundary: int = 0
    boundary_class: str | None = None
    boundary_sample: list[int] = field(default_factory=list)
    sharpness_by_decade: list[dict] = field(default_factory=list)

    def to_dict(self) -> dict:
        return self.__dict__.copy()


def run(c: Conjecture, T: dict, n_max: int) -> NumericsResult:
    t0 = time.monotonic()
    hi = min(n_max, len(T["n"]) - 1)
    env = {k: v[c.n0 : hi + 1] for k, v in T.items()}
    lhs = np.asarray(evaluate(c.lhs, env))
    rhs = np.asarray(evaluate(c.rhs, env))
    ok = np.asarray(c.holds(env), dtype=bool)
    ns = env["n"]
    if not ok.all():
        return NumericsResult(False, hi, int(ok.size), time.monotonic() - t0, witness=int(ns[~ok][0]),
                              reason="counterexample in range")
    w = probe(c)
    if w is not None:
        return NumericsResult(False, hi, int(ok.size), time.monotonic() - t0, witness=w,
                              reason=f"counterexample at extremal probe n = {w}")
    d = lhs - rhs
    boundary = np.asarray((d == 0) if c.op in ("<=", ">=", "==") else (np.abs(d) == 1), dtype=bool)
    res = NumericsResult(True, hi, int(ok.size), 0.0, n_probes=len(extremal_probes()), n_boundary=int(boundary.sum()),
                         boundary_sample=[int(x) for x in ns[boundary][:12]])
    for name, mask in classes(T).items():
        if np.array_equal(mask[c.n0 : hi + 1], boundary):
            res.boundary_class = name
            break
    if c.op != "==":
        lf, rf = lhs.astype(np.float64), rhs.astype(np.float64)
        with np.errstate(divide="ignore", invalid="ignore"):
            ratio = np.where(rf != 0, lf / rf, np.nan)
        lo = 1
        while lo <= hi:
            top = min(hi, lo * 10 - 1)
            sel = (ns >= lo) & (ns <= top)
            r = ratio[sel]
            r = r[np.isfinite(r)]
            if r.size:
                extreme = float(r.max() if c.op in ("<=", "<") else r.min())
                res.sharpness_by_decade.append({"decade": f"[{lo}, {top}]", "extreme_ratio": round(extreme, 6)})
            lo *= 10
    res.seconds = time.monotonic() - t0
    return res


def decade_trend(res: NumericsResult) -> str:
    """One line: is the bound sharp at the top of the range, or only at small n?"""
    rows = res.sharpness_by_decade
    if len(rows) < 2:
        return "too few decades to judge"
    last = rows[-1]["extreme_ratio"]
    if math.isclose(last, 1.0, abs_tol=1e-3):
        return "attained or nearly attained in the last decade: sharp across the range"
    return f"extreme lhs/rhs in the last decade is {last}: sharp for small n only, room to improve"
