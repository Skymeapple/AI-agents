"""Audit-horizon utilities (revision 2).

Notation: theta = (a, b, e, alpha, beta) with A=e^a, B=e^b, E=e^e (log-sum-exp parametrisation of
L = E + A N^-alpha + B D^-beta).  The compute-optimal envelope is L*(C) = E + R(C), R(C) = G C^-gamma.

Core identities (paper, Sec. 3):
  * compute-equivalence: if an observed run at compute C has loss L*(C/P) (a compute penalty P, from any
    mechanism), then ln L_obs - ln L*(C) = ln(1 + rho(C) (P^gamma - 1)), rho = R/L*.
  * resolution: a one-sided forecast-residual test with total log-scale SD s(C) reaches power 1-beta at
    P_min(C) = [1 + (exp((z_a+z_b) s(C)) - 1) / rho(C)]^(1/gamma).
"""
import numpy as np
from scipy.special import logsumexp
from scipy.stats import norm


def unpack(th):
    a, b, e, al, be = th
    return np.exp(a), np.exp(b), np.exp(e), al, be


def gam(th):
    return th[3] * th[4] / (th[3] + th[4])


def frontier_parts(th, C):
    A, B, E, al, be = unpack(th)
    G = (al * A / (be * B)) ** (1.0 / (al + be))
    N = G * (np.asarray(C) / 6.0) ** (be / (al + be))
    D = np.asarray(C) / 6.0 / N
    R = A * N ** -al + B * D ** -be
    return E, R, N, D


def Lstar(th, C):
    E, R, _, _ = frontier_parts(th, C)
    return E + R


def rho(th, C):
    E, R, _, _ = frontier_parts(th, C)
    return R / (E + R)


def log_pred(th, lN, lD):
    a, b, e, al, be = th
    return logsumexp(np.stack([a - al * lN, b - be * lD, np.full_like(lN, e)]), axis=0)


def jac_log(th, lN, lD):
    """d ln L / d theta for each run (n x 5)."""
    a, b, e, al, be = th
    T = np.stack([a - al * lN, b - be * lD, np.full_like(lN, e)])
    w = np.exp(T - logsumexp(T, axis=0))
    return np.stack([w[0], w[1], w[2], -w[0] * lN, -w[1] * lD], axis=1)


def grad_logLstar(th, C, h=1e-6):
    th = np.asarray(th, float)
    g = np.zeros(5)
    for k in range(5):
        tp = th.copy(); tm = th.copy(); tp[k] += h; tm[k] -= h
        g[k] = (np.log(Lstar(tp, C)) - np.log(Lstar(tm, C))) / (2 * h)
    return g


def cov_theta(th, lN, lD, groups, sigma_w, sigma_b, estimator="ols"):
    """Covariance of the (least-squares) estimator of theta on log-loss for a design with iid noise sigma_w
    and a shared offset sigma_b per group (budget).  'ols' gives the sandwich for ordinary least squares
    (what practitioners fit); 'gls' the efficient (Cramer-Rao) covariance under Gaussian noise."""
    J = jac_log(th, lN, lD)
    n = len(lN)
    Z = (groups[:, None] == np.unique(groups)[None, :]).astype(float)
    S = sigma_w ** 2 * np.eye(n) + sigma_b ** 2 * Z @ Z.T
    if estimator == "gls":
        return np.linalg.inv(J.T @ np.linalg.solve(S, J))
    Hi = np.linalg.inv(J.T @ J)
    return Hi @ (J.T @ S @ J) @ Hi


def forecast_sd(th, cov, C):
    """SD of ln L*_hat(C) by the delta method."""
    return np.array([np.sqrt(grad_logLstar(th, c) @ cov @ grad_logLstar(th, c)) for c in np.atleast_1d(C)])


def p_min(th, C, s, alpha=0.05, power=0.5):
    """Smallest compute penalty detected with the given power by a one-sided level-alpha residual test."""
    z = norm.ppf(1 - alpha) + norm.ppf(power)
    return (1.0 + np.expm1(z * np.asarray(s)) / rho(th, C)) ** (1.0 / gam(th))


def residual_power(th, C, s, P, alpha=0.05):
    """Power of the one-sided residual test against a compute penalty P (Gaussian approximation)."""
    sig = np.log1p(rho(th, C) * (P ** gam(th) - 1.0))
    return norm.cdf(sig / np.asarray(s) - norm.ppf(1 - alpha))


def horizon(th, Cgrid, s, alpha=0.05, power=0.5):
    """Audit horizon C_H: first compute at which rho(C) <= exp(z s(C)) - 1, i.e. P_min >= 2^(1/gamma)."""
    z = norm.ppf(1 - alpha) + norm.ppf(power)
    r = rho(th, Cgrid) - np.expm1(z * np.asarray(s))
    idx = np.where(r <= 0)[0]
    if len(idx) == 0:
        return np.inf
    i = idx[0]
    if i == 0:
        return float(Cgrid[0])
    # log-linear interpolation of the crossing
    x0, x1 = np.log(Cgrid[i - 1]), np.log(Cgrid[i])
    return float(np.exp(x0 + (x1 - x0) * r[i - 1] / (r[i - 1] - r[i])))


def iso_design(Clo, Chi, K, M, rmin=2.0, rmax=200.0):
    """K iso-FLOP budgets log-spaced in [Clo, Chi], M sizes per budget with tokens/param log-uniform."""
    lC = np.repeat(np.linspace(np.log(Clo), np.log(Chi), K), M)
    ratio = np.tile(np.exp(np.linspace(np.log(rmin), np.log(rmax), M)), K)
    lN = 0.5 * (lC - np.log(6) - np.log(ratio)); lD = lC - np.log(6) - lN
    groups = np.repeat(np.arange(K), M)
    return lN, lD, lC, groups


# ---------------- revision 4: one-recipe ladder fits (Theorem 3; Exps. 27, 29) ----------------
# M1: L(u) = E + 10^(a - g u - (d/2) u^2), u = log10 C - mean; M0: d = 0.  p = (E, a, g, d).
from scipy.optimize import least_squares as _lsq, minimize_scalar as _msc


def ladder_model(p, u, drift=True):
    d = p[3] if drift else 0.0
    return np.log(p[0] + 10 ** (p[1] - p[2] * u - 0.5 * d * u ** 2))


class _Fit:
    def __init__(self, x, cost):
        self.x, self.cost = np.asarray(x, float), float(cost)


def fit_ladder(u, y, p_init=None, drift=True, d_fixed=None):
    """Least squares for M0/M1 by profiling over E.  For fixed E the problem in (a, g[, d]) is well conditioned and
    is started from the OLS fit of log10(L - E); the profile is scanned on a grid of log(Lmin - E) and refined.
    (A joint 4-parameter optimiser stalls along the E-d ridge of Theorem 3 at frontier-like rho.)  p_init unused."""
    Lobs = np.exp(y); Lmin = Lobs.min()
    nfree = 2 + (1 if (drift and d_fixed is None) else 0)

    def full(q):
        if drift and d_fixed is None:
            return list(q)
        return list(q) + [d_fixed if d_fixed is not None else 0.0]

    def inner(E):
        z = np.log10(Lobs - E)
        if drift and d_fixed is None:
            c = np.polyfit(u, z, 2); q0 = [c[2], -c[1], -2 * c[0]]
        else:
            zz = z + (0.5 * d_fixed * u ** 2 if d_fixed is not None else 0.0)
            c = np.polyfit(u, zz, 1); q0 = [c[1], -c[0]]
        r = _lsq(lambda q: ladder_model([E] + full(q), u, True) - y, q0, method="lm", xtol=1e-15, ftol=1e-15, gtol=1e-15)
        return r.cost, r.x

    s_grid = np.linspace(np.log(1e-5), 0.0, 181)
    costs = np.array([inner(Lmin * (1 - np.exp(s)))[0] for s in s_grid])
    # refine around every local minimum of the grid profile (the profile can be multimodal along the E-d ridge)
    loc = [i for i in range(len(costs)) if costs[i] <= costs[max(i - 1, 0)] and costs[i] <= costs[min(i + 1, len(costs) - 1)]]
    best_s, best_c = s_grid[int(np.argmin(costs))], float(costs.min())
    for i in loc:
        lo, hi = s_grid[max(i - 1, 0)], s_grid[min(i + 1, len(s_grid) - 1)]
        m = _msc(lambda s: inner(Lmin * (1 - np.exp(s)))[0], bounds=(lo, hi), method="bounded", options=dict(xatol=1e-12))
        if m.fun < best_c:
            best_s, best_c = m.x, float(m.fun)
    sb = best_s
    E = Lmin * (1 - np.exp(sb)); c, q = inner(E)
    x = [E] + list(q) + ([d_fixed] if (drift and d_fixed is not None) else [])
    return _Fit(x, c)


