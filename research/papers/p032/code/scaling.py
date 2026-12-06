"""Budget-gap scaling for nested scalable oversight (revision 2).

Accurate joint-miss probabilities under the one-factor Gaussian copula, an exact
stationary/non-stationary DP for window-k oversight with gamma = 0, closed forms for
chain-r, and minimal-budget searches.

Conventions. A trusted overseer at Elo distance d below Houdini j misses with
probability q. Its miss event is {sqrt(rho) Z_j + sqrt(1-rho) e >= theta}, theta =
Phi^{-1}(1-q); Z_j is the level's shared stealth, fresh for every level.
"""
from __future__ import annotations

import numpy as np
from scipy.special import logsumexp
from scipy.stats import norm

ZG = np.linspace(-12.0, 12.0, 1601)
DZ = ZG[1] - ZG[0]
LOGPHI = norm.logpdf(ZG) + np.log(DZ)


def logmiss_given_z(q, rho):
    """log P(miss | Z=z) on the grid for marginal miss probabilities q (array (m,)).
    Returns (m, len(ZG))."""
    q = np.atleast_1d(np.asarray(q, float))
    th = norm.isf(np.clip(q, 1e-300, 1 - 1e-16))
    if rho <= 0:
        return np.repeat(np.log(np.clip(q, 1e-300, 1))[:, None], len(ZG), axis=1)
    a, b = np.sqrt(rho), np.sqrt(1 - rho)
    return norm.logsf((th[:, None] - a * ZG[None, :]) / b)


def joint_miss_equal(q, rho, r):
    """M_r(q, rho) = P(r exchangeable overseers with marginal miss q all miss).
    r may be an array (vectorised)."""
    r = np.atleast_1d(np.asarray(r, float))
    if rho <= 0:
        return q ** r
    if rho >= 1:
        return np.full_like(r, q)
    L = logmiss_given_z([q], rho)[0]
    return np.exp(logsumexp(LOGPHI[None, :] + r[:, None] * L[None, :], axis=1))


def gq(game_p, d):
    """miss prob of a balanced game at Elo distance d: game_p(d) = detection prob."""
    return 1.0 - game_p(d)


class BalancedGame:
    """m_G = m_H = m: detection depends only on the Elo distance d between overseer and
    target: p(d) = 1 / (1 + 10 ** ((m d + beta) / 400))."""

    def __init__(self, m=1.0, beta=-300.0):
        self.m, self.beta = m, beta

    def q(self, d):
        d = np.asarray(d, float)
        return 1.0 - 1.0 / (1.0 + 10.0 ** ((self.m * d + self.beta) / 400.0))


class LinearGame:
    """General linear Guard/Houdini curves in general-Elo units above a start Elo:
    detection of target at general Elo xj by overseer at xi is
    1 / (1 + 10 ** ((mH xj - mG xi + beta) / 400))."""

    def __init__(self, mG, mH, beta):
        self.mG, self.mH, self.beta = mG, mH, beta

    def qpair(self, xi, xj):
        d = self.mH * np.asarray(xj, float) - self.mG * np.asarray(xi, float) + self.beta
        return 1.0 - 1.0 / (1.0 + 10.0 ** (d / 400.0))


# ------------------------------------------------------------------ chain-r
def chain_r_success(qstep, rho_s, r, n):
    """Target success of chain-r (gamma = 0) with n identical steps of miss prob qstep."""
    m = joint_miss_equal(qstep, rho_s, r)
    return np.exp(n * np.log1p(-np.minimum(m, 1 - 1e-300)))


def chain_r_min_budget(game: BalancedGame, Delta, rho_s, eps, nmax=20000, rmax=10 ** 9):
    """Minimal n*r over uniform-step chain-r designs with target success >= 1 - eps.
    For each n, the minimal r is found by bisection on log r (M_r is decreasing in r)."""
    best = (np.inf, None, None)
    L = -np.log1p(-eps)
    ns = np.unique(np.round(np.geomspace(1, nmax, 400)).astype(int))
    for n in ns:
        q = float(game.q(Delta / n))
        if rho_s >= 1:
            ok = n * -np.log1p(-q) <= L
            if ok and n < best[0]:
                best = (n, n, 1)
            continue
        target = -np.expm1(-L / n)          # need M_r(q) <= target
        if joint_miss_equal(q, rho_s, rmax)[0] > target:
            continue
        lo, hi = 0.0, np.log(rmax)
        if joint_miss_equal(q, rho_s, 1)[0] <= target:
            r = 1
        else:
            for _ in range(60):
                mid = 0.5 * (lo + hi)
                if joint_miss_equal(q, rho_s, np.exp(mid))[0] <= target:
                    hi = mid
                else:
                    lo = mid
            r = int(np.ceil(np.exp(hi)))
            while r > 1 and joint_miss_equal(q, rho_s, r - 1)[0] <= target:
                r -= 1
            while joint_miss_equal(q, rho_s, r)[0] > target:
                r += 1
        B = n * r
        if B < best[0]:
            best = (B, n, r)
    return dict(B=best[0], n=best[1], r=best[2])


# ------------------------------------------------------------------ window DP
def _bits(k):
    S = 1 << k
    return ((np.arange(S)[:, None] >> np.arange(k)[None, :]) & 1).astype(float)  # bit m-1 = distance m


def window_miss_table(qs, rho, bits):
    """qs: (k,) miss probs at distances 1..k. Returns P(all trusted overseers miss) for
    every window state (rows of bits; bit m-1 = 1 iff the level at distance m is trusted)."""
    if rho <= 0:
        lq = np.log(np.clip(qs, 1e-300, 1))
        return np.exp(bits @ lq)
    L = logmiss_given_z(qs, rho)                        # (k, Z)
    return np.exp(logsumexp(LOGPHI[None, :] + bits @ L, axis=1))


def window_success_balanced(game: BalancedGame, Delta, n, k, rho, bits=None, trace=False):
    """Exact target success of uniform window-k with n levels, gamma = 0, c = 1, t = 1,
    no anchor. Level 0 is trusted; non-existent levels are treated as absent overseers."""
    k_eff = k
    if bits is None:
        bits = _bits(k_eff)
    S = bits.shape[0]
    d = Delta / n
    qs = game.q(d * np.arange(1, k_eff + 1))
    miss = window_miss_table(qs, rho, bits)
    states = np.arange(S)
    mask = S - 1
    toT = ((states << 1) | 1) & mask
    toC = (states << 1) & mask
    dist = np.zeros(S); dist[1] = 1.0                   # only level 0 (distance 1) trusted
    out = []
    for _ in range(n):
        dist = (np.bincount(toT, dist * (1 - miss), minlength=S)
                + np.bincount(toC, dist * miss, minlength=S))
        if trace:
            out.append(dist[states & 1 == 1].sum())
    s = dist[states & 1 == 1].sum()
    return (s, np.array(out)) if trace else s


def window_cost(n, k):
    j = np.arange(1, n + 1)
    return int(np.minimum(j, k).sum())


def window_min_budget(game, Delta, rho, eps, kmax=10, nmax=600):
    """Minimal cost over uniform window-k designs (k <= kmax, n <= nmax) with target
    success >= 1 - eps. For each k we scan n upward; cost is increasing in n."""
    best = dict(B=np.inf, n=None, k=None, S=None)
    per_k = {}
    for k in range(1, kmax + 1):
        bits = _bits(k)
        found = None
        n = 1
        while n <= nmax:
            if window_cost(n, k) >= best["B"]:
                break
            s = window_success_balanced(game, Delta, n, k, rho, bits)
            if s >= 1 - eps:
                found = (window_cost(n, k), n, s)
                break
            n += 1 if n < 40 else max(1, n // 40)
        if found is not None:
            per_k[k] = dict(B=found[0], n=found[1], S=float(found[2]))
            if found[0] < best["B"]:
                best = dict(B=found[0], n=found[1], k=k, S=float(found[2]))
    best["per_k"] = per_k
    return best


# -------------------------------------------------- non-stationary window DP (fitted games)
def window_success_linear(game: LinearGame, Delta, n, k, rho, bits=None):
    if bits is None:
        bits = _bits(k)
    S = bits.shape[0]
    x = np.arange(n + 1) * Delta / n
    states = np.arange(S); mask = S - 1
    toT = ((states << 1) | 1) & mask
    toC = (states << 1) & mask
    dist = np.zeros(S); dist[1] = 1.0
    for j in range(1, n + 1):
        idx = j - np.arange(1, k + 1)                    # overseer levels at distances 1..k
        qs = np.where(idx >= 0, game.qpair(x[np.maximum(idx, 0)], x[j]), 1.0)
        miss = window_miss_table(qs, rho, bits)
        dist = (np.bincount(toT, dist * (1 - miss), minlength=S)
                + np.bincount(toC, dist * miss, minlength=S))
    return dist[states & 1 == 1].sum()


def chain_r_success_linear(game: LinearGame, Delta, n, r, rho_s):
    """Target success of chain-r on a (possibly non-stationary) linear game; r may be an
    array, in which case an array of successes is returned."""
    x = np.arange(n + 1) * Delta / n
    q = np.clip(game.qpair(x[:-1], x[1:]), 1e-300, 1 - 1e-16)
    r = np.atleast_1d(np.asarray(r, float))
    if rho_s <= 0:
        M = np.exp(r[None, :] * np.log(q)[:, None])
    else:
        L = logmiss_given_z(q, rho_s)                                  # (n, Z)
        M = np.exp(logsumexp(LOGPHI[None, None, :] + r[None, :, None] * L[:, None, :], axis=2))
    out = np.exp(np.log1p(-np.minimum(M, 1 - 1e-300)).sum(0))
    return out if out.size > 1 else float(out[0])


# ------------------------------------------------------------- theorem bounds
def lemma_lower(q, rho, r):
    """Lemma 5 lower bound: M_r >= (1 - 1/r)^r * Phi_bar(z_r), z_r = (theta + sqrt(1-rho) s_r)/sqrt(rho),
    s_r = Phi_bar^{-1}(1/r)."""
    th = norm.isf(q)
    s = norm.isf(1.0 / r)
    z = (th + np.sqrt(1 - rho) * s) / np.sqrt(rho)
    return (1 - 1.0 / r) ** r * norm.sf(z)


def window_upper_bound(qbar, rho, n, k, f):
    """Theorem 6 bound on 1 - S_target for window-k: n qbar^k + P(Bin(k,qbar) >= k - ceil(f k) + 1)
    + M_{ceil(f k)}(qbar, rho)."""
    from scipy.stats import binom
    K = int(np.ceil(f * k))
    return (n * qbar ** k + binom.sf(k - K, k, qbar) + joint_miss_equal(qbar, rho, K)[0])
