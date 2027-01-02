"""Numerical checks for the general theorems (time-dependent, many-bit, quantum) in paper.md.

Nothing is fitted. Units: k_B T = 1.
Run:  python verify_general.py            (under a minute; writes results_general.json)
"""
import json
from concurrent.futures import ProcessPoolExecutor

import numpy as np

from verify import diffusion


def chain(rng, n):
    """Random reversible passive channel: equilibrium nu, rates K[i, j] (i to j), relaxation spectrum."""
    nu = rng.dirichlet(np.ones(n))
    C = rng.gamma(0.5, size=(n, n))
    C = C + C.T
    np.fill_diagonal(C, 0)
    L = -C / np.sqrt(np.outer(nu, nu))
    np.fill_diagonal(L, (C / nu[:, None]).sum(1))
    return nu, C / nu[:, None], np.linalg.eigvalsh(L)


def ep(mu, K):
    F = mu[:, None] * K
    on = np.triu(F > 0, 1)                                            # F and F.T vanish together
    s = float(np.sum((F - F.T)[on] * np.log(F[on] / F.T[on])))
    assert np.isfinite(s) and (F >= 0).all()
    return s


def spectral_floor(lam, gram):
    """Smallest Tr(Lambda G) over 0 <= G <= |gram|, Tr G = M; equals the sum of the M lowest rates if gram = 1."""
    top, left, s = np.linalg.eigvalsh(gram)[-1], float(len(gram)), 0.0
    for x in lam:
        w = min(top, left)
        s, left = s + w * x, left - w
    return s


def check_many_messages(trials=6000, seed=5):
    rng, slack, ratio = np.random.default_rng(seed), np.inf, np.inf
    for _ in range(trials):
        n = rng.integers(3, 9)
        M = rng.integers(2, n + 1)
        nu, K, lam = chain(rng, n)
        mu = rng.dirichlet(np.ones(n) * rng.choice([0.2, 1, 20]), size=M) + 1e-14
        mu /= mu.sum(1, keepdims=True)
        cost = sum(ep(m, K) for m in mu)
        b = 4 * spectral_floor(lam, np.sqrt(mu) @ np.sqrt(mu).T)
        slack = min(slack, (cost - b) / lam[1])
        if b > 1e-9:
            ratio = min(ratio, cost / b)
    return dict(sets=trials, min_slack=slack, min_ratio=ratio)


def check_protocols(trials=60, seed=6, steps=1500, T=3.0):
    """Random time-dependent drive with a hidden 2-state controller, integrated in time (explicit Euler)."""
    rng, ratio = np.random.default_rng(seed), np.inf
    for _ in range(trials):
        n = rng.integers(2, 5)
        nu, K, lam = chain(rng, n)
        K, g, dt = K / lam[-1], lam[1] / lam[-1], T / steps
        amp, ph = rng.gamma(0.5, size=(2, 2 * n, 2 * n)) * 3, rng.random((2 * n, 2 * n)) * 6
        P = np.kron(K, np.eye(2))                                     # passive jumps leave the controller alone
        total, floor = 0.0, 0.0
        ps = [rng.dirichlet(np.ones(2 * n)) for _ in range(2)]
        for t in np.arange(steps) * dt:
            mar = [p.reshape(n, 2).sum(1) for p in ps]
            floor += dt * 2 * g * (1 - np.sqrt(mar[0] * mar[1]).sum())
            for x in range(2):                                        # the drive may know which bit it protects
                D = amp[x] * (1 + np.sin(3 * t + ph))
                np.fill_diagonal(D, 0)
                total += dt * (ep(ps[x], P) + ep(ps[x], D)) / 2
                F = ps[x][:, None] * (P + D)
                ps[x] = ps[x] + dt * (F.sum(0) - F.sum(1))
        ratio = min(ratio, total / floor)
    return dict(protocols=trials, min_ratio=ratio)


def sharpness():
    """How close explicit memories come to 2 g (1 - 2 sqrt(eps (1 - eps)))."""
    unit = {}
    for e in (0.01, 0.1, 0.3, 0.45, 0.49):
        unit[e] = (1 - 2 * e) * np.log((1 - e) / e) / (2 * 2 * (1 - 2 * np.sqrt(e * (1 - e))))
    # tilted double well: hold the shallow side in phi^2 nu (cost 4 g), leave the deep side alone (cost 0)
    well = {}
    for tilt in (1.0, 2.0, 3.0):
        U = lambda x: (x**2 - 4)**2 / 2 + tilt * x
        x = np.linspace(-5, 5, 8000)
        d = diffusion(U, -5, 5, 8000)
        nu = np.exp(-(U(x) - U(x).min()))
        nu /= nu.sum()
        well[tilt] = dict(cost_shallow_over_gap=d['cost_over_gap'][0], weight_shallow=float(nu[x > 0].sum()))
    return dict(single_unit_ratio=unit, tilted_well=well)


# --- quantum ---
def fun(r, f):
    w, v = np.linalg.eigh(r)
    return (v * f(np.clip(w, 1e-300, None))) @ v.conj().T


def rand_state(rng, d, a):
    U = np.linalg.qr(rng.normal(size=(d, d)) + 1j * rng.normal(size=(d, d)))[0]
    p = rng.dirichlet(np.ones(d) * a) + 1e-13
    return (U * (p / p.sum())) @ U.conj().T


def davies(rng, d, beta):
    """Random thermal (Davies) generator: jump operators between levels in detailed balance, plus dephasing."""
    H, J = np.sort(rng.normal(size=d)), []
    for _ in range(rng.integers(1, 3)):
        A = rng.normal(size=(d, d)) + 1j * rng.normal(size=(d, d))
        A = A + A.conj().T
        J.append((np.diag(np.diag(A)), rng.gamma(.5)))
        for i in range(d):
            for j in range(i):
                S, r = np.zeros((d, d), complex), rng.gamma(.5)
                S[j, i] = A[j, i]
                J += [(S, r), (S.conj().T, r * np.exp(-beta * (H[i] - H[j])))]
    s = np.exp(-beta * H)
    return J, s / s.sum()


def lind(J, r):
    o = 0
    for S, g in J:
        SS = S.conj().T @ S
        o = o + g * (S @ r @ S.conj().T - .5 * (SS @ r + r @ SS))
    return o


def check_quantum_pairs(trials=2500, seed=3):
    rng, slack, ratio = np.random.default_rng(seed), np.inf, np.inf
    for _ in range(trials):
        d = rng.integers(2, 5)
        J, s = davies(rng, d, rng.choice([0, .5, 2]))
        q = np.outer(s, s)**.25
        M = np.array([(lind(J, q * Y.reshape(d, d)) / q).ravel() for Y in np.eye(d * d)]).T
        assert abs(M - M.conj().T).max() < 1e-9
        g = np.sort(-np.linalg.eigvalsh(M))[1]
        r = [rand_state(rng, d, a) for a in [rng.choice([.1, 1, 30])] * 2]
        cost = np.mean([-np.trace(lind(J, x) @ (fun(x, np.log) - np.diag(np.log(s)))).real for x in r])
        b = 2 * g * (1 - np.trace(fun(r[0], np.sqrt) @ fun(r[1], np.sqrt)).real)
        slack, ratio = min(slack, cost - b), min(ratio, cost / b)
    return dict(pairs=trials, min_slack=slack, min_ratio=ratio)


def rel(r, s):
    return np.trace(r @ (fun(r, np.log) - fun(s, np.log))).real


def reset(r, i, s, n):
    """Replace qubit i of an n-qubit state by the thermal state diag(s)."""
    t = r.reshape((2**i, 2, 2**(n - i - 1)) * 2)
    return np.einsum('abcdbf,xy->axcdyf', t, np.diag(s)).reshape(r.shape)


def check_logical_qubits(trials=500, seed=8):
    """Order: reference, n_s noisy qubits, one noise-free ancilla.  EP >= gamma D(rho || sigma x rho_RA) >= gamma I(R:S)."""
    rng, s1, s2, ratio = np.random.default_rng(seed), np.inf, np.inf, np.inf
    for _ in range(trials):
        ns = rng.integers(1, 4)
        n = ns + 2
        p = rng.uniform(.5, .95)
        s = np.array([p, 1 - p])
        r = rand_state(rng, 2**n, rng.choice([.02, .1, 1, 20]))
        sites = range(1, ns + 1)
        cost, full = 0.0, r
        for i in sites:
            e = reset(r, i, s, n)
            cost += rel(r, e) + rel(e, r)
            full = reset(full, i, s, n)
        d = rel(r, full)
        rs = np.einsum('aibi->ab', r.reshape((2**(n - 1), 2) * 2))    # drop the ancilla
        rR = np.einsum('aibi->ab', rs.reshape((2, 2**ns) * 2))
        rS = np.einsum('iaib->ab', rs.reshape((2, 2**ns) * 2))
        info = rel(rs, np.kron(rR, rS))
        s1, s2, ratio = min(s1, cost - d), min(s2, d - info), min(ratio, cost / d)
    return dict(states=trials, min_slack_entropy=s1, min_slack_information=s2, min_cost_over_entropy=ratio)


if __name__ == '__main__':
    jobs = dict(many_messages=check_many_messages, protocols=check_protocols, sharpness=sharpness,
                quantum_pairs=check_quantum_pairs, logical_qubits=check_logical_qubits)
    with ProcessPoolExecutor(4) as ex:
        R = {k: v.result() for k, v in {k: ex.submit(f) for k, f in jobs.items()}.items()}
    json.dump(R, open('results_general.json', 'w'), indent=1, default=float)
    print(json.dumps(R, indent=1, default=float))
