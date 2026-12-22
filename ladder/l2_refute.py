"""Level 2: try to kill the candidate.

A candidate survives only if all of these hold, each checked exactly:

* **No counterexample** for every n in [n0, n_max] (exhaustive, smallest
  witness reported).
* **Not an algebraic triviality.** If the statement also holds when every
  symbol is replaced by an independent random positive integer, it says
  nothing about arithmetic functions (``tau**2 >= tau``) and is rejected.
* **Consequence of known facts?** (a classification, not a rejection). The
  same test with the symbols drawn at random subject only to the catalogued
  results: if the statement holds at every such point, it uses nothing beyond
  what is already known (``phi * 2**omega <= phi * tau`` is ``2**omega <= tau``
  times phi). It is marked ``follows_from_facts``; L3 then tries to prove it
  from Mathlib, and either way it cannot count as a discovery. This is a
  sampling heuristic and can err in both directions.
* **Tight**: the bound is attained somewhere in range -- equality for ``<=``
  and ``>=``, a slack of exactly 1 for ``<`` and ``>`` -- so it cannot be
  sharpened by a constant.
* **Sharp at scale**: attained at least ``min_boundary`` times, and at least
  once in the top 90% of the range (above n_max / 10). A bound attained only
  at n = 3 and 4 is a coincidence of small numbers.
* **Non-degenerate**: not attained everywhere in range (otherwise it is an
  identity stated as an inequality).

Identities (``==``) skip the last two checks.

The fingerprint used for within-run novelty is the sign pattern of
lhs - rhs over the range. It catches rescalings and rearrangements and, as
any finite fingerprint does, can over-merge statements that differ only
beyond the range.
"""

from __future__ import annotations

import hashlib
from dataclasses import dataclass, field

import numpy as np

from .conjecture import EXPONENT_NAMES, Conjecture, ParseError, evaluate
from .functions import VOCAB


@dataclass
class RefuteResult:
    passed: bool
    reason: str
    n_checked: int = 0
    witness: int | None = None
    witnesses: list[int] = field(default_factory=list)
    n_equal: int = 0
    first_equal: list[int] = field(default_factory=list)
    fingerprint: str = ""
    min_slack: int | None = None  # smallest g in the integer form g >= 0 (see l5.normal_form)
    follows_from_facts: bool = False  # classification only; see the module doc

    def to_dict(self) -> dict:
        return self.__dict__.copy()


def _env(T: dict, lo: int, hi: int) -> dict:
    return {k: v[lo : hi + 1] for k, v in T.items()}


def is_trivial(c: Conjecture, samples: int = 300, seed: int = 0) -> bool:
    """True if the statement holds for independent random positive symbol values."""
    rng = np.random.default_rng(seed)
    # symbols used as exponents stay small, as they are in arithmetic (omega(n) <= log2 n)
    env = {k: rng.integers(1, 21 if k in EXPONENT_NAMES else 10**6, size=samples, dtype=np.int64) for k in VOCAB}
    # include small values, where most algebraic inequalities are tight
    small = {k: rng.integers(1, 6, size=samples, dtype=np.int64) for k in VOCAB}
    for e in (env, small):
        if not np.all(np.asarray(c.holds(e), dtype=bool)):
            return False
    return True


def fact_points(facts: list[Conjecture], n0: int, k: int = 4000, seed: int = 1) -> dict[str, np.ndarray]:
    """Random symbol values that satisfy every fact, with no other arithmetic.

    Each symbol is drawn on its own (biased towards the boundary of each fact,
    and with prime-like and squarefree-like joint draws where several facts are
    tight at once), and points violating any fact are discarded. A statement
    that holds at all of them does not use any property of tau, sigma, phi,
    omega or rad beyond the facts.
    """
    rng = np.random.default_rng(seed)
    m = 6 * k
    lo = max(n0, 2)
    small = rng.integers(lo, max(lo + 1, 41), size=m)
    big = np.exp(rng.uniform(np.log(lo), np.log(10**6), size=m)).astype(np.int64)
    n = np.where(rng.random(m) < 0.35, small, np.maximum(big, lo))
    lg = np.maximum(1, np.floor(np.log2(n)).astype(np.int64))
    omega = np.where(rng.random(m) < 0.5, 1, rng.integers(1, lg + 1))
    tau = (2**omega) * np.where(rng.random(m) < 0.4, 1, rng.integers(1, 9, size=m))
    rad = np.where(rng.random(m) < 0.3, n, rng.integers(np.minimum(2**omega, n), n + 1))
    sigma = np.where(rng.random(m) < 0.35, n + 1, rng.integers(n + 1, n * tau + 2))
    phi = np.where(rng.random(m) < 0.35, n - 1, rng.integers(1, np.maximum(n, 2)))
    mode = rng.random(m)
    prime = mode < 0.1  # every fact tight at once, as at a prime
    omega, tau, rad = np.where(prime, 1, omega), np.where(prime, 2, tau), np.where(prime, n, rad)
    sigma, phi = np.where(prime, n + 1, sigma), np.where(prime, n - 1, phi)
    sqf = (mode >= 0.1) & (mode < 0.2)  # squarefree-like: rad = n and tau = 2**omega
    rad, tau = np.where(sqf, n, rad), np.where(sqf, 2**omega, tau)
    env = {"n": n, "tau": tau, "sigma": sigma, "phi": phi, "omega": omega, "rad": rad}
    keep = np.ones(m, dtype=bool)
    for f in facts:
        if f.n0 <= lo:
            keep &= np.asarray(f.holds(env), dtype=bool)
    return {kk: v[keep][:k] for kk, v in env.items()}


def follows_from(c: Conjecture, facts: list[Conjecture]) -> bool:
    """True if ``c`` holds at every random point satisfying ``facts`` (a heuristic, see fact_points)."""
    env = fact_points(facts, c.n0)
    return env["n"].size > 0 and bool(np.all(np.asarray(c.holds(env), dtype=bool)))


def refute(c: Conjecture, T: dict, n_max: int, min_boundary: int = 1,
           facts: list[Conjecture] | None = None) -> RefuteResult:
    """``min_boundary``: how many n in range must attain the bound for it to count as tight.

    ``facts``: known results. A candidate that follows from them is *marked*
    (``follows_from_facts``), not rejected: L3 may then prove it from Mathlib,
    and the pipeline files it as derived from known results either way.
    """
    try:
        c.validate()
    except ParseError as exc:
        return RefuteResult(False, f"malformed: {exc}")
    hi = min(n_max, len(T["n"]) - 1)
    if hi < c.n0:
        return RefuteResult(False, "range empty")
    env = _env(T, c.n0, hi)
    ok = np.asarray(c.holds(env), dtype=bool)
    ns = env["n"]
    if not ok.all():
        bad = ns[~ok]
        return RefuteResult(
            False,
            "counterexample",
            n_checked=int(ok.size),
            witness=int(bad[0]),
            witnesses=[int(x) for x in bad[:5]] + ([int(bad[-1])] if bad.size > 5 else []),
        )
    if is_trivial(c):
        return RefuteResult(False, "trivial: holds for arbitrary positive symbol values", n_checked=int(ok.size))
    derived = bool(facts) and follows_from(c, facts)
    d = evaluate(c.lhs, env) - evaluate(c.rhs, env)
    d = np.asarray(d)
    # the boundary: equality for <=, >=, ==; slack of exactly 1 for strict
    # inequalities (over the integers, a < b is a + 1 <= b)
    eq = np.asarray((d == 0) if c.op in ("<=", ">=", "==") else (np.abs(d) == 1), dtype=bool)
    sign = np.sign(d.astype(np.float64)).astype(np.int8)
    if c.op in ("<=", "<"):
        sign = -sign
    fp = hashlib.sha1(sign.tobytes() + str(c.n0).encode()).hexdigest()[:12]
    res = RefuteResult(
        True,
        "survived",
        n_checked=int(ok.size),
        n_equal=int(eq.sum()),
        first_equal=[int(x) for x in ns[eq][:10]],
        fingerprint=fp,
        follows_from_facts=derived,
    )
    if c.op == "==":
        return res
    if not eq.any():
        g = {"<=": -d, "<": -d - 1, ">=": d, ">": d - 1}[c.op]
        res.min_slack = int(np.min(g))
        res.passed, res.reason = False, "not tight: bound never attained in range"
    elif eq.sum() < min_boundary:
        res.passed, res.reason = False, f"not tight enough: bound attained at fewer than {min_boundary} n"
    elif not eq[ns > hi // 10].any():
        # attained only at small n: a coincidence of small numbers, not a sharp bound
        res.passed, res.reason = False, f"sharp only at small n: bound not attained above n = {hi // 10}"
    elif eq.all():
        res.passed, res.reason = False, "degenerate: bound attained everywhere in range"
    return res
