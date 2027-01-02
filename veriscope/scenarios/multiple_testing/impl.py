"""Bonferroni: reject hypothesis i when p_i <= alpha / m."""

from fractions import Fraction


def bonferroni(p_values, alpha):
    return [p * len(p_values) <= alpha for p in p_values]


def family_wise_error(outcomes, alpha):
    """Exact chance of rejecting anything, given ``(weight, p_values)`` per outcome, all nulls true."""
    return sum((w for w, ps in outcomes if any(bonferroni(ps, alpha))), Fraction(0))


def conform(xs):
    m, an, ad, *rest = xs
    values = [Fraction(v, 1000) for v in rest]
    outcomes = [(values[k], values[k + 1:k + 1 + m]) for k in range(0, len(values), m + 1)]
    r = family_wise_error(outcomes, Fraction(an, ad))
    return [r.numerator, r.denominator]


def cases(rng):
    for _ in range(200):
        m = rng.randint(1, 5)
        rows = [[rng.randint(0, 300), *(rng.randint(0, 60) for _ in range(m))] for _ in range(rng.randint(1, 6))]
        yield [m, rng.choice([1, 2, 5, 10]), 100, *(v for row in rows for v in row)]
