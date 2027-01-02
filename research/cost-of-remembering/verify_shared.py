"""Numerical checks for the shared-heat-bath section of paper.md (section 6) and the refresh model of Chiuchiu et al.

Nothing is fitted. Units: k_B T = 1, except that the refresh model keeps its own dimensionless temperature.
Run:  python verify_shared.py            (under a minute; writes results_shared.json)
"""
import json

import numpy as np
from scipy.linalg import eigh_tridiagonal

from verify_general import chain, ep


def joint_states(rng, n, m):
    p = [rng.dirichlet(np.ones(n * m) * rng.choice([.05, .2, 1])).reshape(n, m) + 1e-12 for _ in range(2)]
    if rng.random() < .5:                                             # controller that cannot tell the bit
        w = rng.dirichlet(np.ones(m))
        p = [q / q.sum(0) * w for q in p]
    return [q / q.sum() for q in p]


def deficit(p):
    """2 eps_A - overlap, per controller state."""
    return np.minimum(p[0].sum(0), p[1].sum(0)) - np.sqrt(p[0] * p[1]).sum(0)


def check_shared_bath(trials=6000, seed=21):
    """Controller state a reshapes the whole energy landscape of S: rates in detailed balance with nu_a."""
    rng, ratio, slack, n_ok = np.random.default_rng(seed), np.inf, np.inf, 0
    for _ in range(trials):
        n, m = rng.integers(2, 5), rng.integers(2, 4)
        ch = [chain(rng, n) for _ in range(m)]
        p, g = joint_states(rng, n, m), np.array([c[2][1] for c in ch])
        cost = np.mean([sum(ep(q[:, a], ch[a][1]) for a in range(m)) for q in p])
        b = 2 * np.sum(g * deficit(p))
        slack = min(slack, cost - b)
        if b > 1e-6:
            ratio, n_ok = min(ratio, cost / b), n_ok + 1
    return dict(pairs=trials, pairs_with_positive_bound=n_ok, min_slack=slack, min_ratio=ratio)


def check_any_rates(trials=6000, seed=22):
    """No detailed balance at all: arbitrary rates for each controller state, relaxation rate g_a of the
    symmetrised generator. Mean entropy production >= 2 sum_a g_a * deficit, as with detailed balance."""
    rng, ratio, slack, n_ok = np.random.default_rng(seed), np.inf, np.inf, 0
    for _ in range(trials):
        n, m = rng.integers(2, 6), rng.integers(1, 4)
        p, cost, b = joint_states(rng, n, m), 0.0, 0.0
        d = deficit(p)
        for a in range(m):
            K = rng.gamma(rng.choice([.3, 2]), size=(n, n)) + 1e-3
            np.fill_diagonal(K, 0)
            L = K - np.diag(K.sum(1))
            w, V = np.linalg.eig(L.T)
            pi = np.real(V[:, np.argmin(abs(w))])
            pi /= pi.sum()
            C = pi[:, None] * K
            C = (C + C.T) / 2
            M = (np.diag(C.sum(1)) - C) / np.sqrt(np.outer(pi, pi))
            b += 2 * np.linalg.eigvalsh(M)[1] * d[a]
            cost += sum(ep(q[:, a], K) for q in p) / 2
        slack = min(slack, cost - b)
        if b > 1e-6:
            ratio, n_ok = min(ratio, cost / b), n_ok + 1
    return dict(pairs=trials, pairs_with_positive_bound=n_ok, min_slack=slack, min_ratio=ratio)


def refresh_model(T=1 / 8, n=1601, L=2.2):
    """Chiuchiu et al. 2018: U = 4 (x^4/4 - x^2/2), D = T. After every interval t_R the distribution is reset to a
    Gaussian of width s_i around one minimum. Per unit relaxation time 1/g, compare
      formula: their cost ln(s_f / s_i) per refresh,
      idle:    free energy actually lost between refreshes (relative entropy to equilibrium), a lower bound on the
               work of any refresh, however it is done (not the same quantity as the formula, which is
               the heat of the compression step only),
      floor:   2 (1 - 2 sqrt(eps (1 - eps)))."""
    x = np.linspace(-L, L, n)
    h = x[1] - x[0]
    U = lambda y: 4 * (y**4 / 4 - y**2 / 2)
    nu = np.exp(-(U(x) + 1) / T)
    nu /= nu.sum()
    C = T * np.exp(-(U((x[1:] + x[:-1]) / 2) + 1) / T) / h**2
    C /= np.exp(-(U(x) + 1) / T).sum()
    d = np.r_[C, 0] + np.r_[0, C]
    lam, V = eigh_tridiagonal(d / nu, -C / np.sqrt(nu[1:] * nu[:-1]))
    lam, sq = np.clip(lam, 0, None), np.sqrt(nu)
    g, sw, tw = lam[1], np.sqrt(T / 8), 1 / 8                           # harmonic width, and its relaxation time 1/U''
    D = lambda p: np.sum(p[p > 0] * np.log(p[p > 0] / nu[p > 0]))
    rows = []
    for si in (0.9, 0.99, 0.999, 0.9999, 0.99999):
        for tr in (1.0, 0.1, 0.01):
            s0 = si * sw
            p0 = np.exp(-(x - 1)**2 / (2 * s0**2))
            p0 /= p0.sum()
            pt = np.clip(V @ (np.exp(-lam * tr * tw) * (V.T @ (p0 / sq))) * sq, 0, None)
            sf = np.sqrt(sw**2 + np.exp(-2 * tr) * (s0**2 - sw**2))
            e = pt[x < 0].sum()
            per = 1 / (g * tr * tw)
            rows.append(dict(width=si, interval=tr, error_per_interval=float(e), formula=float(np.log(sf / s0) * per),
                             idle=float((D(p0) - D(pt)) * per), floor=float(2 * (1 - 2 * np.sqrt(max(e, 0) * (1 - e))))))
    p0 = np.where(x > .25, nu, 0)                                       # another target: the well's own equilibrium shape
    p0 /= p0.sum()
    pt = np.clip(V @ (np.exp(-lam * .1 * tw) * (V.T @ (p0 / sq))) * sq, 0, None)
    shape = dict(interval=.1, error_per_interval=float(pt[x < 0].sum()), idle=float((D(p0) - D(pt)) / (g * .1 * tw)))
    return dict(relaxation_time_over_intrawell_time=float(1 / (g * tw)), rows=rows, equilibrium_shape_target=shape)


if __name__ == '__main__':
    R = dict(shared_bath=check_shared_bath(), any_rates=check_any_rates(), refresh_model=refresh_model())
    json.dump(R, open('results_shared.json', 'w'), indent=1, default=float)
    print(json.dumps({k: R[k] for k in ('shared_bath', 'any_rates')}, indent=1, default=float))
    print('1/(g tau_w) =', R['refresh_model']['relaxation_time_over_intrawell_time'])
    print('target with the shape of the well:', R['refresh_model']['equilibrium_shape_target'])
    for r in R['refresh_model']['rows']:
        print('  '.join(f'{k}={v:.4g}' for k, v in r.items()))
