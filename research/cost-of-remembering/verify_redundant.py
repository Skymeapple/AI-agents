"""Numerical checks for section 7 of paper.md (what each part of a memory has to cost).

Nothing is fitted. Units: k_B T = 1 and every unit is refreshed by the heat bath at rate 1. All model
parameters (couplings, sizes, error rates) are free choices made for the tests, not measured values.
Run:  python verify_redundant.py            (about a minute; writes results_redundant.json)
"""
import itertools
import json
from math import comb

import numpy as np
from scipy.linalg import eigh_tridiagonal
from scipy.sparse import coo_matrix, diags
from scipy.sparse.linalg import eigsh
from scipy.special import gammaln


def rate_floor(eA, e):
    """Smallest mean entropy production per unit g: 4 [eA - sqrt(e (2 eA - e))]."""
    return 4 * (eA - np.sqrt(e * (2 * eA - e)))


def random_rates(rng, n, reversible):
    K = rng.gamma(rng.choice([.3, 2]), size=(n, n)) + 1e-3
    if reversible:
        nu = rng.dirichlet(np.ones(n) * 2) + 1e-3
        K = (K + K.T) / nu[:, None]
    np.fill_diagonal(K, 0)
    L = K - np.diag(K.sum(1))
    pi = np.linalg.lstsq(np.vstack([L.T, np.ones(n)]), np.r_[np.zeros(n), 1], rcond=None)[0]
    C = pi[:, None] * K
    C = (C + C.T) / 2
    return K, np.linalg.eigvalsh((np.diag(C.sum(1)) - C) / np.sqrt(np.outer(pi, pi)))[1]


def ep(p, K):
    F, off = p[:, None] * K, ~np.eye(len(p), dtype=bool)
    return .5 * np.sum((F - F.T)[off] * np.log(F[off] / F.T[off]))


def bayes(P, Q):
    return .5 * np.minimum(P, Q).sum()


def check_parts(trials=20000, seed=31):
    """Theorem 5. One to three noisy parts and a noise-free rest. The rates of each part depend at random on the
    state of everything else; half of them violate detailed balance."""
    rng, ratio, slack, n_ok = np.random.default_rng(seed), np.inf, np.inf, 0
    for _ in range(trials):
        k = rng.integers(1, 4)
        sh = tuple(rng.integers(2, 4, size=k)) + (rng.integers(1, 3),)
        N, conc = np.prod(sh), rng.choice([.05, .2, 1, 20])
        P, Q = [(rng.dirichlet(np.ones(N) * conc) + 1e-12).reshape(sh) for _ in range(2)]
        if rng.random() < .5:
            Q = P * np.exp(rng.normal(size=sh) * rng.choice([.1, 1, 3]))
        P, Q = P / P.sum(), Q / Q.sum()
        e, cost, b = bayes(P, Q), 0., 0.
        for i in range(k):
            p, q = [np.moveaxis(X, i, 0).reshape(sh[i], -1) for X in (P, Q)]
            g = np.inf
            for a in range(p.shape[1]):
                K, ga = random_rates(rng, sh[i], rng.random() < .5)
                g = min(g, ga)
                cost += (ep(p[:, a], K) + ep(q[:, a], K)) / 2
            b += g * rate_floor(bayes(p.sum(0), q.sum(0)), e)
        slack = min(slack, cost - b)
        if b > 1e-9:
            ratio, n_ok = min(ratio, cost / b), n_ok + 1
    return dict(pairs=trials, pairs_with_positive_bound=n_ok, min_slack=slack, min_ratio=ratio)


def check_linear_core(trials=6000, seed=33):
    """Instantaneous core of Theorem 6 (linear law): sqrt(sigma/4) + sqrt(w/2)/eta >= sqrt(g (eA - e - eta))."""
    rng, slack, n_ok = np.random.default_rng(seed), np.inf, 0
    for _ in range(trials):
        n, m = rng.integers(2, 6), rng.integers(1, 4)
        p = [rng.dirichlet(np.ones(n * m) * rng.choice([.05, .2, 1])).reshape(n, m) + 1e-12 for _ in range(2)]
        if rng.random() < .5:                                             # controller that cannot tell the bit
            p = [q / q.sum(0) / m for q in p]
        P, Q = [q / q.sum() for q in p]
        mean, phi, g, s, w = (P + Q) / 2, (P - Q) / (P + Q), np.inf, 0., 0.
        for a in range(m):
            K, ga = random_rates(rng, n, True)
            g = min(g, ga)
            s += (ep(P[:, a], K) + ep(Q[:, a], K)) / 2
            w += np.sum(mean[:, a, None] * K * (phi[:, a, None] - phi[:, a])**2)
        d, eta = bayes(P.sum(0), Q.sum(0)) - bayes(P, Q), rng.uniform(.01, .5)
        slack = min(slack, np.sqrt(s / 4) + np.sqrt(w / 2) / eta - np.sqrt(g * max(d - eta, 0)))
        n_ok += d > eta
    return dict(pairs=trials, pairs_with_positive_bound=int(n_ok), min_slack=slack)


def check_integrated(trials=150, seed=34):
    """Integrated bound of Theorem 6 on explicit dynamics: one noisy part S (passive channel nu, plus a strong second
    channel that keeps two groups of states apart) and a two-state rest A with its own jumps. The generator is the same
    for both bit values; only the initial state differs. Entropy production: passive channel only (a lower bound)."""
    rng, slack, n_ok = np.random.default_rng(seed), np.inf, 0
    for _ in range(trials):
        n, m = 5, 2
        L, g, Ks = np.zeros((n * m, n * m)), np.inf, []
        for a in range(m):
            nu, tgt = rng.dirichlet(np.ones(n)) + 1e-2, np.array([1, 1e-4, 1e-8, 1e-4, 1]) * rng.uniform(.5, 1, n)
            E = [np.eye(n, k=1) + np.eye(n, k=-1) for _ in range(2)]
            S = rng.uniform(.5, 1.5, (n, n))
            S = S + S.T
            nu, tgt = nu / nu.sum(), tgt / tgt.sum()
            K = S * E[0] * np.minimum(1, nu[None] / nu[:, None])            # passive, reversible for nu
            M = rng.choice([1e3, 1e5]) * E[1] * np.minimum(1, tgt[None] / tgt[:, None])
            C = nu[:, None] * K
            g = min(g, np.linalg.eigvalsh((np.diag(C.sum(1)) - C) / np.sqrt(np.outer(nu, nu)))[1])
            Ks.append(K)
            L[a * n:(a + 1) * n, a * n:(a + 1) * n] += K + M
        r = rng.choice([0, .1, 1])
        L[:n, n:] += r * np.eye(n)
        L[n:, :n] += r * np.eye(n)
        L -= np.diag(L.sum(1))
        p = np.full((2, n * m), 1e-9)
        p[0, 0], p[1, n - 1] = 1, 1
        p /= p.sum(1)[:, None]
        T, steps = rng.choice([10, 100, 1000]) / g, 2000
        t = np.r_[0, np.geomspace(1e-9, 1, steps)] * T
        w, V = np.linalg.eig(L.T)
        Vi = np.linalg.solve(V, p.T.astype(complex))
        cost, know = np.zeros(steps + 1), np.zeros(steps + 1)
        for j, s in enumerate(t):
            P, Q = np.clip(np.real(V @ (np.exp(w * s)[:, None] * Vi)).T, 1e-15, None).reshape(2, m, n)
            cost[j] = sum(ep(P[a], Ks[a] + 1e-300) + ep(Q[a], Ks[a] + 1e-300) for a in range(m)) / 2
            know[j] = bayes(P.sum(1), Q.sum(1)) - bayes(P, Q)
        total, gain = np.trapezoid(cost, t), np.trapezoid(know, t)
        eta, th = np.meshgrid(np.geomspace(.03, .9, 25), np.geomspace(.03, 30, 25))
        b = ((4 * g * (gain - eta * T) - 2 * (1 + 1 / th) / eta**2) / (1 + th)).max()
        slack, n_ok = min(slack, (total - b) / max(total, 1)), n_ok + (b > 0)
    return dict(systems=trials, with_positive_bound=int(n_ok), min_relative_slack=slack)


def blind_double_well(speed=1000, n=4000, a=120, tilt=14, drop=6):
    """A repair that never knows the bit comes close to the linear law. Diffusion in an asymmetric double well
    (depths about 45 and 17 k_B T). The repair channel is reversible with respect to a target that is the equilibrium
    shape in the deep well and the slowest decaying shape, with a node
    just inside the deep well, in the shallow one, each with
    probability 1/2. An error e is made by losing the bit for good, and flagging it, with probability 2 e."""
    x = np.linspace(-1.75, 1.6, n)
    h = x[1] - x[0]
    U = a * (x**4 / 4 - x**2 / 2) + tilt * x
    U -= U.min()
    nu = np.exp(-U) / np.exp(-U).sum()
    C = np.exp(-(U[1:] + U[:-1]) / 2) / np.exp(-U).sum() / h**2
    d = np.r_[C, 0] + np.r_[0, C]
    g = eigh_tridiagonal(d / nu, -C / np.sqrt(nu[1:] * nu[:-1]), eigvals_only=True, select='i', select_range=(0, 1))[1]
    top = np.argmax(np.where(abs(x) < .6, U, -1))
    cut = top - np.argmax(U[top::-1] < U[top] - drop)                          # node a little inside the deep well
    i = np.arange(cut + 1, n)
    lam, V = eigh_tridiagonal(d[i] / nu[i], -C[i[:-1]] / np.sqrt(nu[i[1:]] * nu[i[:-1]]), select='i', select_range=(0, 0))
    t = np.zeros(n)
    t[:cut] = nu[:cut] / nu[:cut].sum() / 2
    t[i] = V[:, 0]**2 / 2
    t = (t + 1e-9 * nu) / (1 + 1e-9)
    R = speed * np.sqrt(t[1:] * t[:-1]) / h**2                             # repair: `speed` times faster diffusion
    up, dn = C / nu[:-1] + R / t[:-1], C / nu[1:] + R / t[1:]              # both channels together
    logp = np.r_[0, np.cumsum(np.log(up) - np.log(dn))]
    p = np.exp(logp - logp.max())                                         # their common stationary state
    p /= p.sum()
    a, b = np.argmax(nu * (x < x[top])), np.argmax(nu * (x > x[top]))
    resist = 1 / (p[:-1] * up)
    q = np.r_[np.zeros(a + 1), np.cumsum(resist[a:b]) / resist[a:b].sum(), np.ones(n - 1 - b)]
    deep = np.sum(p * (1 - q))                                            # q: chance to reach the shallow bottom first
    leak = (1 / deep + 1 / (1 - deep)) / resist[a:b].sum()                 # escape between the two well bottoms
    p = p * ((1 - q) * .5 / deep + q * .5 / (1 - deep))                    # state for times << 1/leak: half in each well
    passive = np.sum(C * np.diff(p / nu) * np.diff(np.log(p / nu)))
    repair = np.sum(R * np.diff(p / t) * np.diff(np.log(p / t)))
    return dict(depths=[float(U[top] - U[:top].min()), float(U[top] - U[top:].min())], passive_over_g=float(passive / g),
                repair_over_g=float(repair / g), floor_over_g=2., loss_rate_over_g=float(leak / g))


def ising_gap(J, h):
    """Relaxation rate of heat-bath dynamics of N Ising units with couplings J and fields h."""
    N = len(h)
    s = 1 - 2 * ((np.arange(2**N)[:, None] >> np.arange(N)) & 1)
    E = -.5 * np.einsum('ai,ij,aj->a', s, J, s) - s @ h
    lognu = -(E - E.min())
    idx = np.arange(2**N)
    rows, cols, vals, out = [], [], [], np.zeros(2**N)
    for i in range(N):
        j = idx ^ (1 << i)
        up = 1 / (1 + np.exp(lognu - lognu[j]))                          # rate idx -> j
        out += up
        rows.append(idx), cols.append(j), vals.append(up * np.exp((lognu - lognu[j]) / 2))
    M = diags(out) - coo_matrix((np.concatenate(vals), (np.concatenate(rows), np.concatenate(cols)))).tocsr()
    if N <= 8:
        return np.linalg.eigvalsh(M.toarray())[1]
    return np.sort(eigsh(N * diags(np.ones(2**N)) - M, k=2, which='LA', return_eigenvectors=False, tol=1e-9))[::-1].tolist()[1] * -1 + N


def check_influence(trials=300, seed=32):
    """Corollary 7: gap >= 1 - max_i sum_j tanh|J_ij|, for random couplings and fields."""
    rng, slack, n_pos = np.random.default_rng(seed), np.inf, 0
    for _ in range(trials):
        N = rng.integers(2, 8)
        J = np.triu(rng.normal(size=(N, N)) * (rng.random((N, N)) < .6), 1) * rng.choice([.1, .3, .6])
        J = J + J.T
        lower = 1 - np.tanh(abs(J)).sum(1).max()
        gap = ising_gap(J, rng.normal(size=N) * rng.choice([0, .5, 2]))
        slack, n_pos = min(slack, gap - lower), n_pos + (lower > 0)
    return dict(systems=trials, with_positive_bound=int(n_pos), min_gap_minus_bound=slack)


def lattice(L, d):
    sites = list(itertools.product(range(L), repeat=d))
    at = {s: i for i, s in enumerate(sites)}
    J = np.zeros((len(sites),) * 2)
    for s in sites:
        for a in range(d):
            t = tuple((x + (b == a)) % L for b, x in enumerate(s))
            J[at[s], at[t]] = J[at[t], at[s]] = 1
    return J


def lattice_gaps():
    out = {}
    for d, sizes, Ks in ((1, (4, 8, 12), (.3, .8)), (2, (3, 4), (.2, .6))):
        for K in Ks:
            out[f'{d}D K={K}'] = {L**d: float(ising_gap(K * lattice(L, d), np.zeros(L**d))) for L in sizes}
        if d == 1:
            out['1D exact 1-tanh(2K)'] = {K: float(1 - np.tanh(2 * K)) for K in Ks}
    return out


def curie_weiss(N, K):
    """All-to-all Ising units, coupling K/N, as a birth-death chain in the number n of up units."""
    n = np.arange(N + 1)
    logw = gammaln(N + 1) - gammaln(n + 1) - gammaln(N - n + 1) + K * (2 * n - N)**2 / (2 * N)
    nu = np.exp(logw - logw.max())
    nu /= nu.sum()
    dE = np.diff(K * (2 * n - N)**2 / (2 * N))
    C = nu[:-1] * (N - n[:-1]) / (1 + np.exp(-dE))                         # nu_n * rate(n -> n+1)
    d = np.r_[C, 0] + np.r_[0, C]
    gap = eigh_tridiagonal(d / nu, -C / np.sqrt(nu[1:] * nu[:-1]), eigvals_only=True, select='i', select_range=(0, 1))[1]
    return nu, C, gap


def least_power(N, K, e):
    """Least entropy production of a symmetric bit (read by majority, error e) under fixed noise and separate
    repair: a convex problem in f = p/nu, solved by damped Newton steps."""
    nu, C, gap = curie_weiss(N, K)
    n = np.arange(N + 1)
    keep = nu > 1e-20 * nu.max()                                           # drop the outer tails, which carry no weight
    keep |= (n > np.argmax(keep)) & (n < N - np.argmax(keep))              # but never the barrier between the wells
    nu, C, n = nu[keep], C[keep[1:] & keep[:-1]], n[keep]
    wrong, size = n < (N + 1) / 2, len(n)
    A = np.array([nu, nu * wrong])
    lo, hi = 0., 5.                                                        # start: exponential tilt with error e
    for _ in range(200):
        th = (lo + hi) / 2
        w = nu * np.exp(th * (n - N))
        lo, hi = (th, hi) if (w * wrong).sum() / w.sum() > e else (lo, th)
    f = w / w.sum() / nu
    f *= np.where(wrong, e / (nu * f * wrong).sum(), (1 - e) / (nu * f * ~wrong).sum())

    def F(f):
        return np.sum(C * np.diff(f) * np.diff(np.log(f)))
    val = F(f)
    for _ in range(200):
        a, b = f[:-1], f[1:]
        grad = np.zeros(size)
        grad[1:] += C * (np.log(b / a) + (b - a) / b)
        grad[:-1] -= C * (np.log(b / a) + (b - a) / a)
        H = np.zeros((size, size))
        i = np.arange(size - 1)
        H[i + 1, i + 1] += C * (1 / b + a / b**2)
        H[i, i] += C * (1 / a + b / a**2)
        H[i, i + 1] -= C * (1 / a + 1 / b)
        H[i + 1, i] = H[i, i + 1]
        s = 1 / np.sqrt(np.diag(H))                                        # scaling
        KKT = np.block([[s[:, None] * H * s, (A * s).T], [A * s, np.zeros((2, 2))]])
        step = s * np.linalg.lstsq(KKT, np.r_[-grad * s, 0, 0], rcond=1e-14)[0][:size]
        dec = -grad @ step
        if dec < 1e-10 * max(val, 1e-300):
            break
        t = min(1, .9 / max(1e-300, np.max(-step / f)))
        while F(f + t * step) > val - .1 * t * dec and t > 1e-12:
            t /= 2
        f = f + t * step
        val = F(f)
    assert abs(A @ f - [1, e]).max() < 1e-8
    return float(val), float(gap)


def transition(e=.01):
    Ks = np.round(np.arange(.1, 1.61, .1), 2)
    rows = []
    for N in (21, 81, 321):
        for K in Ks:
            g = curie_weiss(N, K)[2]
            if g < 1e-9:                                                   # below the accuracy of the eigenvalue
                continue
            c, g = least_power(N, K, e)
            rows.append(dict(N=N, K=float(K), gap=g, least=c, floor=g * float(rate_floor(.5, e))))
    return rows


def regrouping(J, N):
    """Repair that shares the heat bath, by a controller that never knows the bit: units are regrouped at random into
    quartets (coupling J inside a quartet), much faster than they flip. Returns the relaxation rate of a frozen
    quartet, the rate at which the majority is lost, and the entropy production of the units' own flips."""
    frozen = ising_gap(J * (1 - np.eye(4)), np.zeros(4))
    n = np.arange(N + 1)
    up = {k: 1 / (1 + np.exp(-2 * J * (2 * k - 3))) for k in range(4)}     # k of the 3 companions are up
    hyp = lambda m, k: comb(int(m), k) * comb(int(N - 1 - m), 3 - k) / comb(N - 1, 3) if 0 <= m <= N - 1 else 0.
    b = np.array([sum((N - m) * hyp(m, k) * up[k] for k in range(4)) for m in n[:-1]])
    d = np.array([sum((m + 1) * hyp(m, k) * (1 - up[k]) for k in range(4)) for m in n[:-1]])
    logpi = np.r_[0, np.cumsum(np.log(b / d))]
    pi = np.exp(logpi - logpi.max())
    pi /= pi.sum()
    C = pi[:-1] * b
    lam = eigh_tridiagonal((np.r_[C, 0] + np.r_[0, C]) / pi, -C / np.sqrt(pi[1:] * pi[:-1]), eigvals_only=True,
                           select='i', select_range=(0, 1))[1]
    sigma = 0.                                                            # same for both signs of the majority
    for m in n[:-1]:
        for k in range(4):
            x, y = pi[m] * (N - m) * hyp(m, k) * up[k], pi[m + 1] * (m + 1) * hyp(m, k) * (1 - up[k])
            if x > 0:
                sigma += (x - y) * np.log(x / y)
    return dict(J=J, N=N, frozen_rate=float(frozen), majority_loss_rate=float(lam), dissipation=float(sigma),
                floor=float(2 * frozen))


if __name__ == '__main__':
    R = dict(parts=check_parts(), linear_core=check_linear_core(), integrated=check_integrated(), blind_double_well=blind_double_well(), influence=check_influence(), lattice_gaps=lattice_gaps(), transition=transition(),
             regrouping=[regrouping(J, N) for J in (.6, .8, 1.) for N in (16, 32, 64)])
    json.dump(R, open('results_redundant.json', 'w'), indent=1, default=float)
    for k in ('parts', 'linear_core', 'integrated', 'blind_double_well', 'influence', 'lattice_gaps'):
        print(k, json.dumps(R[k], default=float))
    for r in R['transition'] + R['regrouping']:
        print('  '.join(f'{k}={v:.4g}' for k, v in r.items()))
