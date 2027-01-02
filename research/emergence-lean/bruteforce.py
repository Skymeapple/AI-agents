"""Independent brute-force check of the counts and of the likelihood-ratio identity.

Usage: python3 bruteforce.py [N]      (default N = 6; N = 7 takes a few minutes)

Enumerates every map on n states and every set partition, with exact integer
arithmetic. Prints, for each n, the number of maps with EI emergence, the number with
normalised emergence, and the closed form n^n - n^(n-1) - n!. For n <= 6 it also
compares the two sides of the likelihood-ratio identity as polynomials in r.
"""
import itertools
import math
import sys
from fractions import Fraction
from multiprocessing import Pool


def partitions(n):
    def rec(i, a, m):
        if i == n:
            yield tuple(a)
            return
        for b in range(m + 1):
            a.append(b)
            yield from rec(i + 1, a, max(m, b + 1))
            a.pop()
    yield from rec(0, [], 0)


def counts_for_first(args):
    n, f0 = args
    parts = list(partitions(n))
    ei = norm = 0
    for rest in itertools.product(range(n), repeat=n - 1):
        f = (f0,) + rest
        d = [0] * n
        for y in f:
            d[y] += 1
        bijective = max(d) == 1
        pd = 1
        for x in d:
            pd *= x ** x
        e = nm = False
        for p in parts:
            k = max(p) + 1
            g = [-1] * k
            ok = True
            for x in range(n):
                b, t = p[x], p[f[x]]
                if g[b] < 0:
                    g[b] = t
                elif g[b] != t:
                    ok = False
                    break
            if not ok:
                continue
            D = [0] * k
            for t in g:
                D[t] += 1
            pD = 1
            for x in D:
                pD *= x ** x
            # EI(macro) > EI(micro), cleared of logarithms
            if k ** (n * k) * pd ** k > n ** (n * k) * pD ** n:
                e = True
            if k >= 2 and max(D) == 1:
                nm = True
        ei += e
        norm += nm and not bijective
    return ei, norm


def pmul(a, b):
    c = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            c[i + j] += x * y
    return c


def trim(a):
    while len(a) > 1 and a[-1] == 0:
        a = a[:-1]
    return a


def iterate(f, k, x):
    for _ in range(k):
        x = f[x]
    return x


def lam_mismatches(n):
    bad = 0
    for f in itertools.product(range(n), repeat=n):
        tot = [0] * (n + 1)
        for s in itertools.product([1, -1], repeat=n):
            p = [1]
            for x in range(n):
                p = pmul(p, [1, -s[x] * s[f[x]]])
            tot = [u + v for u, v in zip(tot, p + [0] * (n + 1 - len(p)))]
        lhs = trim([Fraction(c, 2 ** n) for c in tot])
        q = [1]
        for x in range(n):
            on_cycle = any(iterate(f, k, x) == x for k in range(1, n + 1))
            least = all(x <= iterate(f, k, x) for k in range(n))
            if on_cycle and least:
                L = len({iterate(f, k, x) for k in range(n)})
                t = [1] + [0] * L
                t[L] += (-1) ** L
                q = pmul(q, t)
        if lhs != trim([Fraction(c) for c in q]):
            bad += 1
    return bad


if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 6
    with Pool() as pool:
        for n in range(2, N + 1):
            r = pool.map(counts_for_first, [(n, f0) for f0 in range(n)])
            ei = sum(a for a, _ in r)
            norm = sum(b for _, b in r)
            closed = n ** n - n ** (n - 1) - math.factorial(n)
            line = f"n={n} maps={n**n} EI={ei} norm={norm} closed_form={closed}"
            if n <= 6:
                line += f" lam_mismatches={lam_mismatches(n)}"
            print(line, flush=True)
