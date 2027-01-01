"""Discrete-time SIR in exact fractions."""

from fractions import Fraction


def simulate(s, i, r, b, g, steps):
    for _ in range(steps):
        infected, recovered = b * s * i, g * i
        s, i, r = s - infected, i + infected - recovered, r + recovered
    return s, i, r


def conform(xs):
    *people, bn, bd, gn, gd, n = xs
    return [v for x in simulate(*people, Fraction(bn, bd), Fraction(gn, gd), n)
            for v in (Fraction(x).numerator, Fraction(x).denominator)]


def cases(rng):
    """Includes rates beyond the safe step, where the model goes negative."""
    for _ in range(200):
        people = [rng.randint(0, 50) for _ in range(3)]
        yield [*people, rng.randint(0, 9), rng.choice([20, 200, 1000]), rng.randint(0, 10), 10, rng.randint(0, 5)]
