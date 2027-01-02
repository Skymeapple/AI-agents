"""Numerical checks for the general theorems (time-dependent, many-bit, quantum) in paper.md.

Nothing is fitted. Units: k_B T = 1.
Run:  python verify_general.py            (under a minute; writes results_general.json)
"""
import json
from concurrent.futures import ProcessPoolExecutor

import numpy as np

from scipy.linalg import eigh_tridiagonal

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
    """How close explicit memories come to 2 g (1 - 2 sqrt(eps (1 - eps))). Passive cost only: an arbitrarily
    fast drive adds an arbitrarily small cost of its own."""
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
    # symmetric double well, sqrt(mu / nu) = A +- B phi_1: close to the bound at every error rate
    family = {}
    for barrier in (4.0, 8.0):
        n = 8000
        x = np.linspace(-9, 9, n)
        u = barrier * ((x / 4)**2 - 1)**2
        nu = np.exp(-u)
        C = np.exp(-(u[1:] + u[:-1]) / 2) / (x[1] - x[0])**2
        d = np.r_[C, 0] + np.r_[0, C]
        ev, V = eigh_tridiagonal(d / nu, -C / np.sqrt(nu[1:] * nu[:-1]), select='i', select_range=(0, 1))
        phi = V[:, 1] / np.sqrt(nu / nu.sum())
        for e in (0.001, 0.01, 0.1, 0.3):
            c = 2 * np.sqrt(e * (1 - e))
            f = (np.sqrt((1 + c) / 2) + np.sqrt((1 - c) / 2) * phi)**2
            err = np.sum((f * nu)[(x > 0) == (phi[-1] < 0)]) / nu.sum()
            cost = np.sum(C * np.diff(f) * np.diff(np.log(f))) / nu.sum() / ev[1]
            family[f'barrier {barrier}, target error {e}'] = dict(
                error=float(err), cost_over_gap=float(cost), ratio_to_bound=float(cost / (2 * (1 - 2 * np.sqrt(err * (1 - err))))))
    return dict(single_unit_ratio=unit, tilted_well=well, double_well_family=family)


def check_helpful_controller(trials=6000, seed=9):
    """Bit readable from S and a controller A together: mean cost >= 2 g (sum_a min - joint overlap)."""
    rng, slack, ratio, binding = np.random.default_rng(seed), np.inf, np.inf, 0
    for _ in range(trials):
        n, m = rng.integers(2, 5), rng.integers(2, 4)
        nu, K, lam = chain(rng, n)
        p = [rng.dirichlet(np.ones(n * m) * rng.choice([.05, .2, 1])).reshape(n, m) + 1e-12 for _ in range(2)]
        if rng.random() < .5:                                         # controller that knows nothing by itself
            w = rng.dirichlet(np.ones(m))
            p = [q / q.sum(0) * w for q in p]
        p = [q / q.sum() for q in p]
        cost = np.mean([sum(ep(q[:, a], K) for a in range(m)) for q in p])
        b = 2 * lam[1] * (np.minimum(p[0].sum(0), p[1].sum(0)).sum() - np.sqrt(p[0] * p[1]).sum())
        slack = min(slack, (cost - b) / lam[1])
        if b > 1e-6 * lam[1]:
            ratio, binding = min(ratio, cost / b), binding + 1
    return dict(pairs=trials, pairs_with_positive_bound=binding, min_slack=slack, min_ratio=ratio)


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


def part(r, keep):
    """Reduced state of the listed qubits."""
    n = int(np.log2(len(r)))
    drop = [q for q in range(n) if q not in keep]
    t = r.reshape((2,) * 2 * n).transpose(keep + drop + [n + q for q in keep + drop])
    k, d = 2**len(keep), 2**len(drop)
    return np.einsum('aibi->ab', t.reshape(k, d, k, d))


def ent(r):
    w = np.linalg.eigvalsh(r)
    w = w[w > 1e-15]
    return -np.sum(w * np.log(w))


def mutual(r, a, b):
    return (ent(part(r, a)) if a else 0) + (ent(part(r, b)) if b else 0) - ent(part(r, a + b))


def reset_ep(r, sites, s):
    """Entropy production (rate 1) of resetting each listed qubit to diag(s), and the fully reset state."""
    n, full, cost = int(np.log2(len(r))), r, 0.0
    for i in sites:
        e = reset(r, i, s, n)
        cost += rel(r, e) + rel(e, r)
        full = reset(full, i, s, n)
    return cost, full


def check_logical_qubits(trials=500, seed=8):
    """Order: reference R, n_s noisy qubits S, one noise-free controller qubit A.
    EP >= D(rho || sigma x rho_RA) >= I(R:SA) - I(R:A)."""
    rng, s1, s2, r1, r2 = np.random.default_rng(seed), np.inf, np.inf, np.inf, np.inf
    for t in range(trials):
        ns = int(rng.integers(1, 4))
        n, S = ns + 2, list(range(1, ns + 1))
        p = .5 if t % 2 else rng.uniform(.5, .95)
        if t % 3:
            r = rand_state(rng, 2**n, rng.choice([.02, .1, 1, 20]))
        else:                                                         # noisy Bell pair between R and S, scrambled on S
            v = np.zeros(2**n)
            v[0] = v[3 * 2**(n - 2)] = np.sqrt(.5)
            U = np.kron(np.eye(2), np.kron(np.linalg.qr(rng.normal(size=(2**ns,) * 2))[0], np.eye(2)))
            q = rng.choice([.001, .1, .5])
            r = (1 - q) * np.outer(U @ v, U @ v) + q * np.eye(2**n) / 2**n
        cost, full = reset_ep(r, S, np.array([p, 1 - p]))
        d = rel(r, full)
        info = mutual(r, [0], S + [n - 1]) - mutual(r, [0], [n - 1])
        s1, s2, r1 = min(s1, cost - d), min(s2, d - info), min(r1, cost / d)
        if info > 1e-3:
            r2 = min(r2, cost / info)
    return dict(states=trials, min_slack_entropy=s1, min_slack_information=s2, min_cost_over_entropy=r1,
                min_cost_over_information=r2)


X, Z = np.array([[0, 1], [1, 0.]]), np.diag([1, -1.])


def pauli_frame():
    """Bell pair hit by a random Pauli that is never undone, only logged in A (2 bits). Order: R, S, A1, A2."""
    bell, r = np.array([1, 0, 0, 1]) / np.sqrt(2), 0
    for a in (0, 1):
        for b in (0, 1):
            v = np.kron(np.eye(2), np.linalg.matrix_power(X, a) @ np.linalg.matrix_power(Z, b)) @ bell
            tag = np.zeros(4)
            tag[2 * a + b] = 1
            r = r + np.kron(np.outer(v, v), np.diag(tag)) / 4
    return dict(info_R_S=mutual(r, [0], [1]), info_R_A=mutual(r, [0], [2, 3]), info_R_SA=mutual(r, [0], [1, 2, 3]),
                two_ln2=2 * np.log(2))


def five_qubit_code(p=0.01):
    """One logical qubit in the five-qubit code, each qubit randomised with probability p: cost over 2 ln 2."""
    P = np.eye(32)
    for k in range(4):
        g = np.eye(1)
        for c in np.roll(list('XZZXI'), k):
            g = np.kron(g, dict(X=X, Z=Z, I=np.eye(2))[c])
        P = P @ (np.eye(32) + g) / 2
    ZL = np.diag([(-1.)**bin(i).count('1') for i in range(32)])
    w, V = np.linalg.eigh(P @ ZL @ P)
    v = (np.kron([1, 0], V[:, -1]) + np.kron([0, 1], V[:, 0])) / np.sqrt(2)
    r, half = np.outer(v, v), np.array([.5, .5])
    for i in range(1, 6):
        r = (1 - p) * r + p * reset(r, i, half, 6)
    cost, _ = reset_ep(r, range(1, 6), half)
    return dict(p=p, cost_over_2ln2=cost / (2 * np.log(2)), info_over_2ln2=mutual(r, [0], [1, 2, 3, 4, 5]) / (2 * np.log(2)))


if __name__ == '__main__':
    jobs = dict(many_messages=check_many_messages, protocols=check_protocols, sharpness=sharpness,
                quantum_pairs=check_quantum_pairs, logical_qubits=check_logical_qubits,
                helpful_controller=check_helpful_controller, pauli_frame=pauli_frame, five_qubit_code=five_qubit_code)
    with ProcessPoolExecutor(4) as ex:
        R = {k: v.result() for k, v in {k: ex.submit(f) for k, f in jobs.items()}.items()}
    json.dump(R, open('results_general.json', 'w'), indent=1, default=float)
    print(json.dumps(R, indent=1, default=float))
