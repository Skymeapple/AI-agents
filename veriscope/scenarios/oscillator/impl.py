"""Two integrators for q'' = -w q, in exact fractions."""

from fractions import Fraction


def symplectic_euler(q, p, w, h, steps):
    for _ in range(steps):
        p -= h * w * q
        q += h * p
    return q, p


def explicit_euler(q, p, w, h, steps):
    for _ in range(steps):
        q, p = q + h * p, p - h * w * q
    return q, p


def conform(xs):
    q, p, w, h = (Fraction(xs[i], xs[i + 1]) for i in (0, 2, 4, 6))
    a, b = symplectic_euler(q, p, w, h, xs[8]), explicit_euler(q, p, w, h, xs[8])
    shadow = a[1] ** 2 + w * a[0] ** 2 - h * w * a[0] * a[1]
    energy = b[1] ** 2 + w * b[0] ** 2
    return [n for r in (*a, *b, shadow, energy) for n in (r.numerator, r.denominator)]


def cases(rng):
    for _ in range(200):
        fractions = [(rng.randint(-20, 20), rng.randint(1, 9)) for _ in range(2)]
        fractions += [(rng.randint(1, 9), rng.randint(1, 9)), (rng.randint(-3, 9), 10)]
        yield [n for f in fractions for n in f] + [rng.randint(0, 12)]
