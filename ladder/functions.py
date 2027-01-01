"""The universe: arithmetic functions of a positive integer n.

Two implementations of every function, written independently on purpose:

* :func:`tables` -- numpy sieves, fast, used by L2 and L4.
* :func:`naive`  -- trial division in plain Python, used by L5 to replicate.

If the two ever disagree, a result that depended on the sieve is void. That is
the point of having the second one.
"""

from __future__ import annotations

import math

import numpy as np

# name -> plain-language definition (shown to proposers, written into dossiers)
VOCAB: dict[str, str] = {
    "n": "the integer itself",
    "tau": "number of positive divisors of n",
    "sigma": "sum of positive divisors of n",
    "phi": "Euler's totient: count of 1 <= k <= n with gcd(k, n) = 1",
    "omega": "number of distinct prime factors of n",
    "rad": "radical: product of the distinct primes dividing n (rad(1) = 1)",
}


def tables(N: int) -> dict[str, np.ndarray]:
    """Every function in VOCAB for 0..N as int64 arrays (index 0 is unused, set to 0)."""
    if N < 1:
        raise ValueError("N must be >= 1")
    idx = np.arange(N + 1, dtype=np.int64)
    tau = np.zeros(N + 1, dtype=np.int64)
    sigma = np.zeros(N + 1, dtype=np.int64)
    for d in range(1, N + 1):
        tau[d::d] += 1
        sigma[d::d] += d
    is_prime = np.ones(N + 1, dtype=bool)
    is_prime[:2] = False
    for p in range(2, math.isqrt(N) + 1):
        if is_prime[p]:
            is_prime[p * p :: p] = False
    phi = idx.copy()
    omega = np.zeros(N + 1, dtype=np.int64)
    rad = np.ones(N + 1, dtype=np.int64)
    for p in np.flatnonzero(is_prime):
        p = int(p)
        phi[p::p] -= phi[p::p] // p
        omega[p::p] += 1
        rad[p::p] *= p
    rad[0] = 0
    return {"n": idx, "tau": tau, "sigma": sigma, "phi": phi, "omega": omega, "rad": rad}


def _factor(n: int) -> dict[int, int]:
    out: dict[int, int] = {}
    d = 2
    while d * d <= n:
        while n % d == 0:
            out[d] = out.get(d, 0) + 1
            n //= d
        d += 1
    if n > 1:
        out[n] = out.get(n, 0) + 1
    return out


def naive(n: int) -> dict[str, int]:
    """Every function in VOCAB at one n, by trial division (independent of :func:`tables`)."""
    if n < 1:
        raise ValueError("n must be >= 1")
    f = _factor(n)
    tau = 1
    sigma = 1
    phi = 1
    rad = 1
    for p, e in f.items():
        tau *= e + 1
        sigma *= (p ** (e + 1) - 1) // (p - 1)
        phi *= (p - 1) * p ** (e - 1)
        rad *= p
    return {"n": n, "tau": tau, "sigma": sigma, "phi": phi, "omega": len(f), "rad": rad}


def is_prime_table(T: dict[str, np.ndarray]) -> np.ndarray:
    """Primality from the tables (tau == 2)."""
    return T["tau"] == 2
