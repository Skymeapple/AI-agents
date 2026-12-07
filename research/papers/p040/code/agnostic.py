"""Round 5: the agnostic ceiling (Theorem 3).

Theorems 1-2 bound the power of a valid procedure at a single configuration p.  The Neyman-Pearson
tests that attain them are tuned to p: they know which competitor holds which rate.  Here we ask
what a valid procedure can achieve when it is told everything EXCEPT the assignment of rates to
competitors: s's own rate p_s and the distribution G of the competitors' rates.

Alternative (Pi_alt):  p_s fixed;  each competitor's rate drawn i.i.d. from G.
Null mixture (Lambda): p_s = a;  a uniformly random set H of exactly k competitors draws its rates
    i.i.d. from G'_hi (supported on [a, 1]); the others draw i.i.d. from G'_lo.  Every draw has
    at least k competitors at or above a = p'_s, so s is not in the top k: Lambda lies in the null.
For a per-statement level-alpha procedure C, P_Lambda(s in C) <= alpha, so
    E_{p ~ Pi_alt} P_p(s in C)  <=  power of the most powerful level-alpha test of P_Lambda vs P_alt.
Both laws are explicit (independent Binomial(m_j, p_j) votes given p), and
    log LR(null/alt) = log Bin(x_s; m_s, a)/Bin(x_s; m_s, p_s)
                       + sum_j log(Qlo_j(x_j)/Q_j(x_j)) + log e_k(Qhi_j/Qlo_j) - log C(n, k),
where Q_j, Qhi_j, Qlo_j are the Binomial(m_j) mixtures over G, G'_hi, G'_lo.  Any (a, G') gives a
valid bound.  We choose G' = tau G'_hi + (1 - tau) G'_lo, tau = k/n, n = M - 1, to minimise the
summed Kullback-Leibler divergence sum_j KL(Q_j || Q'_j) (a convex surrogate), choose a on a grid by
Monte-Carlo NP power on one set of draws, and re-estimate the selected bound on fresh draws.
"""
import numpy as np
from scipy.stats import binom
from scipy.special import gammaln, logsumexp
from scipy.optimize import minimize
from crowding import _log_esym


def _stack(m_oth, grid):
    """Stacked Binomial pmf matrix: rows (j, x) for x = 0..m_j, columns grid rates."""
    rows = [binom.pmf(np.arange(mj + 1)[:, None], mj, grid[None, :]) for mj in m_oth]
    idx = np.r_[0, np.cumsum([mj + 1 for mj in m_oth])]
    return np.vstack(rows), idx


def fit_gprime(Bstack, Qalt, grid, a, tau, w0=None, maxiter=400):
    """Minimise sum_j KL(Q_j || B_j w) over w with mass exactly tau on grid >= a.
    Returns (w, objective).  Softmax parametrisation of the two blocks, L-BFGS-B."""
    hi = grid >= a; nh, nl = int(hi.sum()), int((~hi).sum())
    if nh == 0 or nl == 0:
        return None, np.inf

    def unpack(th):
        uh = np.exp(th[:nh] - th[:nh].max()); uh /= uh.sum()
        ul = np.exp(th[nh:] - th[nh:].max()); ul /= ul.sum()
        w = np.empty(len(grid)); w[hi] = tau * uh; w[~hi] = (1 - tau) * ul
        return w, uh, ul

    def f(th):
        w, uh, ul = unpack(th)
        Qn = Bstack @ w + 1e-300
        val = float(np.sum(Qalt * (np.log(Qalt + 1e-300) - np.log(Qn))))
        gw = -(Bstack.T @ (Qalt / Qn))                      # d val / d w
        gh = tau * uh * (gw[hi] - np.dot(uh, gw[hi]))         # softmax chain rule
        gl = (1 - tau) * ul * (gw[~hi] - np.dot(ul, gw[~hi]))
        return val, np.r_[gh, gl]

    th0 = np.zeros(nh + nl)
    if w0 is not None:
        th0 = np.r_[np.log(w0[hi] + 1e-8), np.log(w0[~hi] + 1e-8)]
    r = minimize(f, th0, jac=True, method='L-BFGS-B', options=dict(maxiter=maxiter))
    w, _, _ = unpack(r.x)
    return w, float(r.fun)


def _sample_mixture(rates, probs, m, N, rng):
    """N draws of X_j ~ Binomial(m_j, p), p ~ discrete(rates, probs), independently per j."""
    n = len(m)
    P = rng.choice(rates, size=(N, n), p=probs)
    return rng.binomial(m[None, :], P)


def _logQ(rates, probs, m_oth, mx):
    n = len(m_oth); xs = np.arange(mx + 1)
    L = np.full((n, mx + 1), -np.inf)
    for mj in np.unique(m_oth):
        rows = np.where(m_oth == mj)[0]
        pm = binom.pmf(xs[:mj + 1, None], mj, rates[None, :]) @ probs
        L[rows, :mj + 1] = np.log(pm + 1e-300)
    return L


def np_power_agnostic(ps, ms, comps, m_oth, G_rates, G_probs, grid, k, N, rng, alpha=0.05):
    """Monte-Carlo power of the exact NP test of the null mixture Lambda = sum_i nu_i Lambda(a_i, w_i)
    against Pi_alt (randomised at ties).  comps: list of (nu, a, w)."""
    n = len(m_oth); tau = k / n; mx = int(m_oth.max())
    logC = gammaln(n + 1) - gammaln(k + 1) - gammaln(n - k + 1)
    jj = np.arange(n)[None, :]
    LQ = _logQ(G_rates, G_probs, m_oth, mx)
    parts = []
    for nu, a, w in comps:
        hi = grid >= a
        wh = np.where(hi, w, 0.0); wh /= wh.sum()
        wl = np.clip(w - tau * wh, 0, None); wl /= wl.sum()
        parts.append((nu, a, wh, wl, _logQ(grid, wh, m_oth, mx), _logQ(grid, wl, m_oth, mx)))

    def stat(xs_, X):
        lq = LQ[jj, X]
        comp = []
        for nu, a, wh, wl, LH, LL in parts:
            ls = binom.logpmf(xs_, ms, a) - binom.logpmf(xs_, ms, ps)
            lh, ll = LH[jj, X], LL[jj, X]
            comp.append(np.log(nu) + ls + (ll - lq).sum(1) + _log_esym(lh - ll, k) - logC)
        return logsumexp(np.vstack(comp), axis=0)

    # null draws: component i with prob nu_i; exactly k competitors from G'_hi
    nus = np.array([c[0] for c in parts]); ci = rng.choice(len(parts), size=N, p=nus / nus.sum())
    Xs0 = np.empty(N, int); X0 = np.empty((N, n), int)
    for i, (nu, a, wh, wl, _, _) in enumerate(parts):
        sel = np.where(ci == i)[0]; Ni = len(sel)
        if Ni == 0:
            continue
        Xs0[sel] = rng.binomial(ms, a, Ni)
        Ph = rng.choice(grid, size=(Ni, n), p=wh); Pl = rng.choice(grid, size=(Ni, n), p=wl)
        perm = np.argsort(rng.random((Ni, n)), axis=1)
        ishi = np.zeros((Ni, n), bool); np.put_along_axis(ishi, perm[:, :k], True, axis=1)
        X0[sel] = rng.binomial(m_oth[None, :], np.where(ishi, Ph, Pl))
    Xs1 = rng.binomial(ms, ps, N)
    X1 = rng.binomial(m_oth[None, :], rng.choice(G_rates, size=(N, n), p=G_probs))
    L0, L1 = stat(Xs0, X0), stat(Xs1, X1)
    tol = 1e-9                                              # reject for SMALL null/alt ratio
    c = np.quantile(L0, alpha, method='lower')
    lo0 = np.mean(L0 < c - tol); eq0 = np.mean(np.abs(L0 - c) <= tol)
    g = 0.0 if eq0 == 0 else min(1.0, max(0.0, (alpha - lo0) / eq0))
    return float(np.mean(L1 < c - tol) + g * np.mean(np.abs(L1 - c) <= tol))


def agnostic_seat(ps, ms, m_oth, G_rates, k, a_grid, rng, grid=None, N_sel=3000, N_eval=12000,
                  alpha=0.05, mixtures=True):
    """Agnostic ceiling for one seat.  G = empirical distribution of G_rates (the competitors' rates).
    Candidates: each single a in a_grid, and (if mixtures) equal-weight mixtures of every pair of
    grid values.  The minimising candidate is re-estimated on fresh draws."""
    G_rates = np.asarray(G_rates, float)
    if grid is None:   # fixed grid plus G's own support, so that G' = G is representable exactly
        grid = np.unique(np.r_[np.linspace(0.2, 0.999, 161), G_rates])
    G_probs = np.full(len(G_rates), 1 / len(G_rates))
    n = len(m_oth); tau = k / n
    Bstack, idx = _stack(m_oth, grid)
    Qalt = np.concatenate([binom.pmf(np.arange(mj + 1)[:, None], mj, G_rates[None, :]).mean(1) for mj in m_oth])
    fits = []
    for a in a_grid:
        if a >= ps:
            continue
        w0 = np.array([np.mean(G_rates == g) for g in grid])
        w, kl = fit_gprime(Bstack, Qalt, grid, a, tau, w0=w0)
        if w is None:
            continue
        kls = ms * (ps * np.log(ps / a) + (1 - ps) * np.log((1 - ps) / (1 - a)))
        fits.append((float(a), w, kl, float(kls)))
    cands = [[(1.0, f[0], f[1])] for f in fits]
    if mixtures:
        cands += [[(0.5, fits[i][0], fits[i][1]), (0.5, fits[j][0], fits[j][1])]
                  for i in range(len(fits)) for j in range(i + 1, len(fits))]
    if not cands:
        return dict(bound=1.0, comps=None, fits=[])
    pw_sel = [np_power_agnostic(ps, ms, c, m_oth, G_rates, G_probs, grid, k, N_sel, rng, alpha) for c in cands]
    b = int(np.argmin(pw_sel))
    pw = np_power_agnostic(ps, ms, cands[b], m_oth, G_rates, G_probs, grid, k, N_eval, rng, alpha)
    return dict(bound=pw, comps=[(nu, a) for nu, a, _ in cands[b]], power_sel=float(pw_sel[b]),
                fits=[dict(a=f[0], kl_others=f[2], kl_s=f[3]) for f in fits])
