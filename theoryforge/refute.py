"""Level 2: try hard to refute a claim, and drop true-but-empty ones.

Three stages, cheapest first:

1. **Exhaustive box.** Every (a, b) with 0 <= a, b < ``box``. This catches the
   edge cases (zeros, ones, a = b) where most false arithmetic claims fail.
2. **Adversarial points.** Structured families that break plausible claims
   (powers of two, primes, consecutive Fibonacci numbers -- the worst case for
   Euclid's algorithm -- multiples, near-equal pairs, very large values) plus
   seeded random pairs at several magnitudes.
3. **Interest filters**, all mechanical: the hypothesis must hold somewhere,
   an inequality must be tight somewhere and strict somewhere (otherwise it is
   either loose everywhere or secretly an equality), and its slack profile on
   the box must differ from every claim already accepted this run.

A claim that passes is *not shown true*: it survived a search. Level 3 is
where truth is established.
"""

from __future__ import annotations

import random
from dataclasses import dataclass, field

from .domain import Claim, ClaimError, evaluate, parse_claim


@dataclass(frozen=True)
class RefutePolicy:
    box: int = 40                  # exhaustive over [0, box)^2: 1,600 points
    random_points: int = 2000
    seed: int = 0


@dataclass
class Verdict:
    passed: bool
    outcome: str                   # invalid | refuted | vacuous | loose | equality | duplicate | survived
    reason: str
    witness: dict | None = None
    profile: tuple | None = None   # slack profile on the box (novelty key)
    detail: dict = field(default_factory=dict)


def _primes(limit: int) -> list[int]:
    sieve = bytearray([1]) * limit
    sieve[:2] = b"\x00\x00"
    for i in range(2, int(limit ** 0.5) + 1):
        if sieve[i]:
            sieve[i * i::i] = bytearray(len(sieve[i * i::i]))
    return [i for i, v in enumerate(sieve) if v]


def adversarial_points(n_random: int, seed: int) -> list[tuple[int, int]]:
    pts: set[tuple[int, int]] = set()
    pows = [2 ** k for k in range(0, 64, 3)]
    primes = _primes(2000)[-30:] + [1_000_000_007, 998_244_353, 2**61 - 1]
    fib = [1, 1]
    while len(fib) < 80:
        fib.append(fib[-1] + fib[-2])
    for x in pows + primes:
        for y in pows[:8] + primes[:8] + [0, 1, 2, 3]:
            pts |= {(x, y), (y, x)}
    for i in range(len(fib) - 1):
        pts |= {(fib[i + 1], fib[i]), (fib[i], fib[i + 1])}
    for k in (2, 3, 7, 10**3, 10**9):
        for y in (1, 6, 35, 10**4, 10**12):
            pts |= {(k * y, y), (y, k * y), (y + 1, y), (y, y + 1), (y, y)}
    rng = random.Random(seed)
    for i in range(n_random):
        mag = 10 ** (1 + i % 18)
        pts.add((rng.randrange(mag), rng.randrange(mag)))
    return sorted(pts)


def check(claim_text: str, policy: RefutePolicy = RefutePolicy(),
          seen_profiles: set | None = None) -> Verdict:
    try:
        claim = parse_claim(claim_text)
    except ClaimError as exc:
        return Verdict(False, "invalid", str(exc))
    if not claim.conclusion_variables():
        return Verdict(False, "invalid", "mentions neither a nor b")

    rel, profile, n_applies, n_tight, n_strict = claim.conclusion, [], 0, 0, 0
    for a in range(policy.box):
        for b in range(policy.box):
            if not claim.applies(a, b):
                profile.append(None)
                continue
            n_applies += 1
            s = rel.slack(a, b)
            if s < 0:
                return Verdict(False, "refuted", "counterexample in the exhaustive box",
                               witness=_witness(claim, a, b))
            # Novelty key: slack for an inequality; for an equality, where every
            # slack is zero, the common value -- so distinct identities differ.
            profile.append(s if rel.op != "==" else evaluate(rel.lhs, a, b))
            n_tight += s == 0
            n_strict += s > 0
    if n_applies == 0:
        return Verdict(False, "vacuous", "hypothesis never holds on the box")

    pts = adversarial_points(policy.random_points, policy.seed)
    for a, b in pts:
        if not claim.holds(a, b):
            return Verdict(False, "refuted", "counterexample from adversarial search",
                           witness=_witness(claim, a, b))

    detail = {"box": policy.box, "box_points_applicable": n_applies,
              "adversarial_points": len(pts), "tight_on_box": n_tight}
    if rel.op != "==":
        if n_tight == 0:
            return Verdict(False, "loose", "true on the search but never tight", detail=detail)
        if n_strict == 0:
            return Verdict(False, "equality", "holds with equality everywhere searched; "
                           "propose it as ==", detail=detail)
    key = tuple(profile)
    if seen_profiles is not None and key in seen_profiles:
        return Verdict(False, "duplicate", "same slack profile as a claim already accepted",
                       profile=key, detail=detail)
    return Verdict(True, "survived", f"no counterexample in {n_applies} box points "
                   f"and {len(pts)} adversarial points", profile=key, detail=detail)


def _witness(claim: Claim, a: int, b: int) -> dict:
    from .domain import evaluate
    r = claim.conclusion
    return {"a": a, "b": b, "lhs": evaluate(r.lhs, a, b), "rhs": evaluate(r.rhs, a, b)}
