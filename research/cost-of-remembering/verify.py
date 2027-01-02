"""Numerical checks for paper.md.

Every number printed here is computed, none is fitted. Units: k_B T = 1.
Run:  python verify.py            (under a minute; writes results.json)
"""
import json
from concurrent.futures import ProcessPoolExecutor

import numpy as np
from scipy.linalg import eigh_tridiagonal
from scipy.optimize import minimize
from scipy.special import gammaln

R = {}


def passive_cost(mu, K, idx):
    """Entropy production of the passive channel on edges inside idx, state mu."""
    s = 0.0
    for a, i in enumerate(idx):
        for j in idx[:a]:
            x, y = mu[i] * K[i, j], mu[j] * K[j, i]
            if x + y > 0:
                s += (x - y) * np.log(x / y)
    return s


# 1. Theorem 2 (steady state) on random reversible passive chains, random and near-optimal memories
def check_steady(trials=20000, seed=1):
    rng = np.random.default_rng(seed)
    slack_w, slack_max, n_done, binding = np.inf, np.inf, 0, 0
    for _ in range(trials):
        n = rng.integers(2, 8)
        nu = rng.dirichlet(np.ones(n) * rng.choice([0.3, 1, 5]))
        C = rng.gamma(rng.choice([0.2, 1]), size=(n, n))
        C = C + C.T
        np.fill_diagonal(C, 0)
        K = C / nu[:, None]
        L = -C / np.sqrt(np.outer(nu, nu))
        np.fill_diagonal(L, K.sum(1))
        ev, U = np.linalg.eigh(L)
        g = ev[1]
        if rng.random() < 0.5:
            phi = U[:, 1] / np.sqrt(nu)
            H, mu = phi > 0, phi**2 * nu * np.exp(rng.normal(size=n) * rng.choice([0, 0.1, 1]))
        else:
            H, mu = rng.random(n) < 0.5, rng.dirichlet(np.ones(n))
        if H.all() or not H.any():
            continue
        h, l = np.where(H)[0], np.where(~H)[0]
        mH, mL = np.where(H, mu, 0), np.where(~H, mu, 0)
        mH, mL = mH / mH.sum(), mL / mL.sum()
        sH, sL = passive_cost(mH, K, h), passive_cost(mL, K, l)
        k = sum(mH[i] * K[i, l].sum() for i in h) + sum(mL[i] * K[i, h].sum() for i in l)
        a, b = np.sqrt(mH * nu).sum(), np.sqrt(mL * nu).sum()
        w = b * b / (a * a + b * b)
        slack_w = min(slack_w, (w * sH + (1 - w) * sL - 4 * (g - k)) / g)
        slack_max = min(slack_max, (max(sH, sL) - 4 * (g - k)) / g)
        n_done += 1
        binding += k < g                                              # otherwise the bound is <= 0 and cannot fail
    return dict(chains=n_done, chains_with_positive_bound=int(binding), min_slack_weighted=slack_w, min_slack_max=slack_max)


# 1a. Long-lived memories: finer 1-D chains in random potentials, states near phi_1^2 nu, switching rate k < g / 4
def check_steady_long_lived(trials=3000, seed=11):
    rng, ratio, n_done = np.random.default_rng(seed), np.inf, 0
    for _ in range(trials):
        n = int(rng.integers(20, 80))
        nu = np.exp(-np.cumsum(rng.normal(size=n)) * rng.choice([0.1, 0.3, 0.6]))
        nu /= nu.sum()
        C = np.sqrt(nu[1:] * nu[:-1]) * rng.gamma(2, size=n - 1)
        d = np.r_[C, 0] + np.r_[0, C]
        ev, V = eigh_tridiagonal(d / nu, -C / np.sqrt(nu[1:] * nu[:-1]), select='i', select_range=(0, 1))
        g, phi = ev[1], V[:, 1] / np.sqrt(nu)
        noise = np.exp(np.cumsum(rng.normal(size=n)) * rng.choice([0, 0.02, 0.2]))
        side, cost, k, a = phi > 0, [], 0.0, []
        for s in (side, ~side):
            m = np.where(s, phi**2 * nu * noise, 0)
            m /= m.sum()
            f, e = m / nu, np.where(s[1:] & s[:-1])[0]
            cost.append(np.sum(C[e] * (f[e + 1] - f[e]) * np.log(f[e + 1] / f[e])))
            x = np.where(s[1:] != s[:-1])[0]
            k += np.sum(C[x] * (f[x] + f[x + 1]))
            a.append(np.sqrt(m * nu).sum())
        if k < g / 4:
            w = a[1]**2 / (a[0]**2 + a[1]**2)
            ratio, n_done = min(ratio, (w * cost[0] + (1 - w) * cost[1]) / (4 * (g - k))), n_done + 1
    return dict(chains=n_done, min_cost_over_bound=float(ratio))


# 1b. Overlap version: average cost >= 2 g (1 - c) for any two states, overlap c
def check_overlap(trials=20000, seed=2):
    rng, slack = np.random.default_rng(seed), np.inf
    for _ in range(trials):
        n = rng.integers(2, 8)
        nu = rng.dirichlet(np.ones(n))
        C = rng.gamma(0.5, size=(n, n))
        C = C + C.T
        np.fill_diagonal(C, 0)
        K = C / nu[:, None]
        L = -C / np.sqrt(np.outer(nu, nu))
        np.fill_diagonal(L, K.sum(1))
        g = np.linalg.eigvalsh(L)[1]
        m0, m1 = (rng.dirichlet(np.ones(n) * rng.choice([0.2, 1, 20])) + 1e-15 for _ in range(2))
        m0, m1 = m0 / m0.sum(), m1 / m1.sum()
        c = np.sqrt(m0 * m1).sum()
        avg = (passive_cost(m0, K, range(n)) + passive_cost(m1, K, range(n))) / 2
        slack = min(slack, (avg - 2 * g * (1 - c)) / g)
    return dict(pairs=trials, min_slack=slack)


# 2. Diffusions: cost of holding phi_1^2 nu, computed on a grid
def diffusion(U, lo, hi, n=4001):
    x = np.linspace(lo, hi, n)
    dx = x[1] - x[0]
    u = U(x)
    nu = np.exp(-(u - u.min()))
    mid = np.exp(-(U((x[1:] + x[:-1]) / 2) - u.min())) / dx**2      # conductances, D=1
    diag = np.zeros(n)
    diag[:-1] += mid
    diag[1:] += mid
    ev, V = eigh_tridiagonal(diag / nu, -mid / np.sqrt(nu[1:] * nu[:-1]), select='i', select_range=(0, 1))
    phi = V[:, 1] / np.sqrt(nu)
    out = []
    for side in (phi > 0, phi < 0):
        mu = np.where(side, phi**2 * nu, 0)
        mu /= mu.sum()
        f = mu / nu
        e = np.where(side[1:] & side[:-1])[0]
        out.append(float(np.sum(mid[e] * (f[e + 1] - f[e]) * np.log(f[e + 1] / f[e]))))
    return dict(gap=float(ev[1]), cost_over_gap=[o / float(ev[1]) for o in out])


# 3. N leaky two-state units read by majority: cheapest cost at given loss rate
def best_majority(N, weights):
    n = np.arange((N + 1) // 2, N + 1)
    lnu = gammaln(N + 1) - gammaln(n + 1) - gammaln(N - n + 1)
    nu = np.exp(lnu - lnu.max())
    x0, out = 2 * np.log((2 * n - N) / np.sqrt(N) + 0.3), []

    def parts(x):
        x = x - x.max()
        mu = nu * np.exp(x)
        mu /= mu.sum()
        return mu, n[1:] * mu[1:] - (N - n[:-1]) * mu[:-1], np.diff(x)

    for s in weights:
        def F(x):
            mu, J, d = parts(x)
            gm = np.zeros(len(n))
            gm[:-1] -= (N - n[:-1]) * d
            gm[1:] += n[1:] * d
            gm[0] += s * n[0]
            gx = np.zeros(len(n))
            gx[1:] += J
            gx[:-1] -= J
            return J @ d + s * n[0] * mu[0], mu * (gm - gm @ mu) + gx
        x0 = minimize(F, x0, jac=True, method='L-BFGS-B',
                      options=dict(maxiter=20000, maxfun=40000, ftol=1e-14, gtol=1e-10)).x
        mu, J, d = parts(x0)
        # leak rate l=1 each way, so g=2; report in units of g
        out.append((float(J @ d) / 2, float(n[0] * mu[0]) / 2))
    return out


# 4. Explicit fuelled machine: passive leak + kinase (+f) when the majority is up, phosphatase (-f) when down
def machine(N, f, speed):
    """N odd. Exact stationary cost, leak crossing rate and switching relaxation rate, units of g."""
    n, m = np.arange(N), (N + 1) // 2
    up0, dn0 = (N - n).astype(float), (n + 1).astype(float)
    act = np.where(n == m - 1, 0.0, speed)                      # no enzyme on the crossing edge
    lnk = np.where(n >= m, f, -f)
    e = np.exp(lnk)
    a, b = up0 * (1 + act * e), dn0 * (1 + act)
    lp = np.r_[0, np.cumsum(np.log(a) - np.log(b))]
    p = np.exp(lp - lp.max())
    p /= p.sum()
    Jd = act * (up0 * e * p[:-1] - dn0 * p[1:])                 # net driven current, up
    cost = float(np.sum(Jd * lnk))                              # fuel entropy; the passive leak adds none
    kappa = float(m * p[m] / p[m:].sum())
    top = m + int(np.argmax(p[m:]))
    flux = 1 / np.sum(1 / (a * p[:-1])[N - top:top])
    return dict(cost=cost / 2, kappa=kappa / 2, relax=float(4 * flux) / 2, act=act, e=e, top=top)


# 5. Proposition A2: exchangeable lifetime bound, and a structured machine that beats it
def exch_lifetime(N, f):
    m, T = (N + 1) // 2, 0.0
    for j in range(m, N + 1):
        s = t = 1.0
        for i in range(j, N):
            t *= (N - i) * np.exp(f) / (i + 1)
            s += t
        T += s / j
    return T


def structured_search(N, f, starts=12, seed=0):
    import itertools
    st = [s for s in itertools.product([0, 1], repeat=N) if sum(s) > N / 2]
    ix = {s: i for i, s in enumerate(st)}
    E = np.array([(ix[s], ix.get(s[:i] + (0,) + s[i + 1:], -1)) for s in st for i in range(N) if s[i]])
    ne, n = len(E), len(st)

    def rates(x):
        dn = np.exp(np.clip(x[:ne]**2, 0, 18))
        return dn, dn * np.exp(f * np.sin(x[ne:]))

    def lifetime(dn, up):
        L = np.zeros((n, n))
        for (h, l), d, u in zip(E, dn, up):
            L[h, h] += d
            if l >= 0:
                L[h, l] -= d
                L[l, l] += u
                L[l, h] -= u
        return np.linalg.solve(L, np.ones(n))[ix[(1,) * N]]
    rng, best = np.random.default_rng(seed), None
    for _ in range(starts):
        q = minimize(lambda x: -np.log(lifetime(*rates(x))),
                     np.r_[rng.normal(size=ne) * 1.5, rng.normal(size=ne) + 1],
                     method='L-BFGS-B', options=dict(maxiter=400))
        if best is None or q.fun < best.fun:
            best = q
    dn, up = rates(best.x)
    assert dn.min() >= 1 - 1e-12 and np.abs(np.log(up / dn)).max() <= f + 1e-9
    return float(np.exp(-best.fun))


def gillespie(mc, N, T, seed=0):
    """Independent trajectory check: measured fuel entropy per time and switches between the two peaks."""
    rng = np.random.default_rng(seed)
    act, e = np.r_[mc['act'], 0], np.r_[mc['e'], 1.0]
    lnk = np.log(e)
    n, t, S, side, sw = N, 0.0, 0.0, 1, 0
    while t < T:
        pu, du = N - n, (N - n) * act[n] * e[n]
        pd, dd = n, n * act[n - 1] if n else 0.0
        tot = pu + du + pd + dd
        t += rng.exponential(1 / tot)
        r = rng.random() * tot
        if r < pu:
            n += 1
        elif r < pu + du:
            S += lnk[n]
            n += 1
        elif r < pu + du + pd:
            n -= 1
        else:
            S -= lnk[n - 1]
            n -= 1
        if (n >= mc['top'] and side < 0) or (n <= N - mc['top'] and side > 0):
            side, sw = -side, sw + 1
    return S / t / 2, sw, t


if __name__ == '__main__':
    R['steady_random_chains'] = check_steady()
    R['steady_long_lived'] = check_steady_long_lived()
    R['overlap_random_pairs'] = check_overlap()
    for name, U, lim in (('harmonic', lambda x: x**2 / 2, 9), ('double_well', lambda x: (x**2 - 2)**2 / 2, 4),
                         ('tilted_quartic', lambda x: x**4 / 4 - 0.7 * x, 4)):
        R['diffusion_' + name] = {n: diffusion(U, -lim, lim, n) for n in (1000, 4000, 16000)}
    W = [4, 5, 6, 8, 10, 14, 20, 50, 1e2, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8]
    with ProcessPoolExecutor(4) as ex:
        R['majority_curves'] = dict(zip(('3', '11', '101', '1001'), ex.map(best_majority, (3, 11, 101, 1001), [W] * 4)))
    # fuelled machine, single affinity f: Proposition A1
    rows = []
    for f in (0.5, 1.0, 2.0, 5.0, 10.0, 20.0):
        for N in (1, 3, 5, 7, 11, 21, 41, 81, 161, 321, 641):
            if N * np.log(np.cosh(f / 2)) > 300:
                break
            mc = machine(N, f, 1e9)
            k = mc['kappa']
            rows.append(dict(N=N, f=f, cost=mc['cost'], kappa=k, relax=mc['relax'],
                             fuel_bound=float(np.log(1 / (2 * k))), steady_bound=4 * (1 - 2 * k)))
    R['single_fuel'] = rows
    ok = [r for r in rows if r['N'] > 1 and r['kappa'] <= 0.5]          # hypothesis k <= l = 1/2, nonzero majority cost
    R['single_fuel_cases_testing_fuel_bound'] = len(ok)
    full = lambda r: r['fuel_bound'] + r['f'] * (0.5 - r['kappa'])
    R['single_fuel_min_ratio_fuel_bound'] = min(r['cost'] / full(r) for r in ok)
    R['single_fuel_large_N_ratio'] = {f: f * np.tanh(f / 2) / (2 * np.log(np.cosh(f / 2))) for f in (1.0, 2.0, 20.0)}
    R['single_fuel_min_slack_steady_bound'] = min(r['cost'] - r['steady_bound'] for r in rows)
    R['single_fuel_cost_over_fuel_bound_f20'] = [r['cost'] / full(r) for r in ok if r['f'] == 20]
    mc = machine(21, 1.0, 20.0)
    S, sw, T = gillespie(mc, 21, 6000)
    R['gillespie'] = dict(N=21, f=1.0, speed=20, cost_exact=mc['cost'], cost_trajectory=S, relax_exact=mc['relax'],
                          relax_trajectory=2 * sw / T / 2)
    R['lifetime'] = [dict(N=N, f=f, exact_best=exch_lifetime(N, f), exponent=np.log(exch_lifetime(N, f)) / N,
                          lncosh=float(np.log(np.cosh(f / 2))),
                          closed_bound=float((N + 1) * np.cosh(f / 2)**(N - 1))) for N in (11, 101, 1001) for f in (0.5, 2.0, 5.0)
                     if N * f < 1200]
    R['structured_N5_f2'] = dict(exchangeable=exch_lifetime(5, 2.0), structured=structured_search(5, 2.0))
    json.dump(R, open('results.json', 'w'), indent=1, default=float)
    short = {k: v for k, v in R.items() if k not in ('single_fuel', 'majority_curves')}
    print(json.dumps(short, indent=1, default=float))
    for N, c in R['majority_curves'].items():
        print(N, 'cost/g at weakest loss', c[-1], 'min slack', min(p - 4 * (1 - 2 * k) for p, k in c))
