"""Fast NPMLE-frailty fitting used by the round-3 bootstrap and transfer analyses (scripts 18-20).

Same model as npmle.py:  P(success | task i) = exp(-exp(eta_i + u_i)),  u_i ~ G unrestricted (grid NPMLE),
with eta_i = k log(T_i/60) (power-law hazard-length map) or eta_i = a_{b(i)} (free offset per length bin,
i.e. a nonparametric hazard-length map).  Speed comes from a looser EM tolerance, warm starts and a bounded
scalar search for k instead of a full profile grid.  check_fastnp() compares against npmle.fit.
"""
import numpy as np
from scipy import optimize
from common import T_REF
from npmle import U_GRID


def _LL(n, s, eta, grid=U_GRID):
    e = np.exp(np.clip(eta[:, None] + grid[None, :], -40, 8))
    return s[:, None] * (-e) + (n - s)[:, None] * np.log(-np.expm1(-e) + 1e-300)


def em(LL, pi0=None, iters=1500, tol=1e-8):
    I, M = LL.shape
    mx = LL.max(1, keepdims=True)
    L = np.exp(LL - mx)
    pi = np.full(M, 1.0 / M) if pi0 is None else 0.9 * pi0 + 0.1 / M
    for _ in range(iters):
        f = L @ pi
        new = pi * (L.T @ (1.0 / f)) / I
        if np.max(np.abs(new - pi)) < tol:
            pi = new
            break
        pi = new
    return pi, float(np.sum(np.log(L @ pi) + mx[:, 0]))


def fit_k(n, s, T, klo=0.3, khi=4.0):
    lt = np.log(T / T_REF)
    st = {"pi": None}

    def negll(k):
        pi, ll = em(_LL(n, s, k * lt), st["pi"])
        st["pi"] = pi
        return -ll
    # coarse grid then bounded refine (likelihood in k can be multimodal for weak agents)
    ks = np.arange(klo, khi + 1e-9, 0.25)
    v = np.array([negll(k) for k in ks])
    j = int(np.argmin(v))
    a, b = ks[max(j - 1, 0)], ks[min(j + 1, len(ks) - 1)]
    r = optimize.minimize_scalar(negll, bounds=(a, b), method="bounded", options=dict(xatol=2e-3))
    k = float(r.x) if r.fun <= v[j] else float(ks[j])
    pi, ll = em(_LL(n, s, k * lt), st["pi"], iters=3000, tol=1e-9)
    return dict(k=k, pi=pi, ll=ll)


def S_k(pi, k, T, grid=U_GRID):
    return np.exp(-np.exp(np.clip(k * np.log(np.atleast_1d(T) / T_REF)[:, None] + grid[None, :], -40, 8))) @ pi


def moments_at(pi, eta, jmax=4, grid=U_GRID):
    """Per-task E[p^j | eta_i] for j = 1..jmax under G = pi; shape [len(eta), jmax]."""
    p = np.exp(-np.exp(np.clip(np.asarray(eta)[:, None] + grid[None, :], -40, 8)))
    return np.stack([(p ** j) @ pi for j in range(1, jmax + 1)], 1)


def fit_bins(n, s, bins, nb, a0=None):
    """Common-shape model with a free offset per bin (bin 0 offset fixed at 0): eta_i = a_{bin(i)}.
    Returns offsets a (length nb), pi, ll.  Bins with no tasks keep offset nan."""
    present = np.array([np.any(bins == b) for b in range(nb)])
    free = [b for b in range(1, nb) if present[b]]
    st = {"pi": None}

    def negll(x):
        a = np.zeros(nb)
        a[free] = x
        pi, ll = em(_LL(n, s, a[bins]), st["pi"], iters=600, tol=1e-7)
        st["pi"] = pi
        return -ll
    x0 = np.zeros(len(free)) if a0 is None else np.asarray(a0)[free]
    r = optimize.minimize(negll, x0, method="Powell", options=dict(xtol=1e-3, ftol=1e-6, maxiter=4000))
    a = np.full(nb, np.nan)
    a[0] = 0.0
    a[free] = r.x
    a[~present] = np.nan
    aa = np.nan_to_num(a)
    pi, ll = em(_LL(n, s, aa[bins]), st["pi"], iters=3000, tol=1e-9)
    return dict(a=a, pi=pi, ll=ll)


def shift_to_match(pi, eta, target_mean, grid=U_GRID):
    """Scalar shift delta so that mean_i E[p | eta_i + delta] equals target_mean (equal task weights)."""
    f = lambda d: float(np.mean(moments_at(pi, eta + d, 1, grid)[:, 0])) - target_mean
    lo, hi = -25.0, 25.0
    if f(lo) < 0:
        return lo
    if f(hi) > 0:
        return hi
    return optimize.brentq(f, lo, hi, xtol=1e-6)
