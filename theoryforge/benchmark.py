"""Level 4: large-scale numerical benchmark.

Evaluates the claim exactly (Python integers, no floats) on many more points
than level 2 used, across magnitudes up to 10**30, plus the structured
families. For a conjecture this is the strongest evidence short of a proof.
For a claim Lean has proved it is a consistency check on the pipeline: a
counterexample here means the Python and Lean readings of the claim disagree,
which is reported as an integrity failure, not as a refutation.
"""

from __future__ import annotations

import random
from dataclasses import dataclass

from .domain import Claim, evaluate
from .refute import adversarial_points


@dataclass(frozen=True)
class BenchPolicy:
    points: int = 50_000
    max_exponent: int = 30
    seed: int = 1                  # differs from level 2's seed on purpose


def run(claim: Claim, policy: BenchPolicy = BenchPolicy(), proved: bool = False) -> tuple[bool, str, dict]:
    rng = random.Random(policy.seed)
    pts = adversarial_points(0, policy.seed)
    for i in range(policy.points):
        e = 1 + i % policy.max_exponent
        x = rng.randrange(10 ** e)
        mode = i % 4
        if mode == 0:
            pts.append((x, rng.randrange(10 ** e)))
        elif mode == 1:                       # shared factor: gcd > 1
            g = rng.randrange(1, 10 ** max(1, e // 2))
            pts.append((g * rng.randrange(1, 1000), g * rng.randrange(1, 1000)))
        elif mode == 2:                       # one divides the other
            pts.append((x, x * rng.randrange(1, 1000)))
        else:                                 # close together
            pts.append((x, x + rng.randrange(0, 5)))
    applicable, tight = 0, 0
    for a, b in pts:
        if not claim.applies(a, b):
            continue
        applicable += 1
        s = claim.conclusion.slack(a, b)
        if s < 0:
            r = claim.conclusion
            w = {"a": a, "b": b, "lhs": evaluate(r.lhs, a, b), "rhs": evaluate(r.rhs, a, b)}
            outcome = "integrity_failure" if proved else "refuted"
            return False, outcome, {"witness": w, "points": len(pts)}
        tight += s == 0
    return True, "passed", {"points": len(pts), "applicable": applicable, "tight": tight}
