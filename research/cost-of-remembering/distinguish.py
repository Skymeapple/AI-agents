"""Can an experiment separate the floor B of Theorem 1(i) from Landauer accounting?

Three accountings of the cost of one idle period, in kT, averaged over the two bits:
  H  Landauer applied to the read-out only: h(e_end) - h(e_start)
  B  floor from the forgetting rate g and the read-out error e(t) alone
  L  Landauer applied to the full state: free energy lost by the device
Devices: N independent two-state units read by majority, and one bead in a double well.
Every number here is calculated from a model. Nothing is measured.
"""
import json
import sys
import numpy as np
from scipy.linalg import expm
from scipy.optimize import brentq
from scipy.special import comb
from experiment_sim import U, X, TU, eq, gap, gen, h2


def majority(N, d):
    return sum(comb(N, k) * d**k * (1 - d)**(N - k) for k in range((N + 1) // 2, N + 1))


def floor(gT, e):
    f = 1 - 2 * np.sqrt(e * (1 - e))
    return 2 * gT * float(np.mean((f[1:] + f[:-1]) / 2))


def independent(N, gT, e_end):
    d1 = brentq(lambda d: majority(N, d) - e_end, 1e-12, 0.5)
    d0 = 0.5 - (0.5 - d1) * np.exp(gT)
    if d0 <= 0:
        return None
    ds = 0.5 - (0.5 - d0) * np.exp(-gT * np.linspace(0, 1, 101))
    e = np.array([majority(N, d) for d in ds])
    return dict(N=N, gT=gT, e_start=e[0], e_end=e[-1], H=h2(e[-1]) - h2(e[0]),
                B=floor(gT, e), L=N * (h2(d1) - h2(d0)))


def least_loss(G, nu, wrong, T, eps, m=8):
    """Least free-energy loss over every starting law whose error stays <= eps.

    The loss is convex in the starting law (chain rule for relative entropy), so the
    interior-point Newton method below finds the global minimum.
    """
    n = len(nu)
    step = expm(G * T / m)
    Ps = [np.linalg.matrix_power(step, j) for j in range(m + 1)]
    P, E = Ps[-1], np.array([wrong @ Q for Q in Ps])
    good = nu * (1 - wrong)
    near = np.argsort(E[-1])[:max(1, n // 6)]
    deep = np.zeros(n)
    deep[near] = nu[near]
    starts = [(1 - w) * good / good.sum() + w * nu for w in (.1, .03, .01, .003, .001, 1e-4)]
    starts += [(1 - w) * deep / deep.sum() + w * nu for w in (1e-3, 1e-5)]
    p = next((s for s in starts if (E @ s).max() < eps), None)
    if p is None:
        return None

    def obj(p, mu):
        s = eps - E @ p
        if p.min() <= 0 or s.min() <= 0:
            return np.inf
        q = P @ p
        return p @ np.log(p / nu) - q @ np.log(q / nu) - mu * np.log(s).sum()

    mu = 1e-2
    while mu > 1e-8:
        for _ in range(60):
            q, s = P @ p, eps - E @ p
            grad = np.log(p / nu) - P.T @ np.log(q / nu) + mu * (E.T @ (1 / s))
            hess = (np.diag(p * (1 + 1e-13)) - (P * p).T @ ((P * p) / q[:, None])
                    + mu * ((E * p).T / s**2) @ (E * p))
            D = np.sqrt(p)
            K = np.zeros((n + 1, n + 1))
            K[:n, :n] = hess / np.outer(D, D)
            K[:n, n] = K[n, :n] = D
            dy = np.linalg.solve(K, np.r_[-grad * p / D, 0])[:n] / D
            dec = -(grad * p) @ dy
            t, f0 = min(1, .9 / max(1e-12, -dy.min())), obj(p, mu)
            while obj(p * (1 + t * dy), mu) > f0 - 1e-4 * t * dec and t > 1e-12:
                t /= 2
            p = p * (1 + t * dy)
            p /= p.sum()
            if dec < 1e-11:
                break
        mu /= 5
    q, e = P @ p, E @ p
    return dict(L=float(p @ np.log(p / nu) - q @ np.log(q / nu)), e=e)


def unit_count(N):
    """N independent units with flip rate 1/2 each (g = 1), tracked by number wrong."""
    k = np.arange(N + 1)
    G = np.diag((N - k[:-1]) / 2, -1) + np.diag(k[1:] / 2, 1)
    return G - np.diag(G.sum(0)), comb(N, k) / 2.0**N, (k > N / 2).astype(float)


def coupled(N, J):
    """Two-state units with mean-field attraction J, same heat bath, flip rate 1/2 when J=0."""
    k = np.arange(N + 1)
    E = -J * (2 * k - N)**2 / (2 * N)
    up, dn = (N - k[:-1]) / (1 + np.exp(np.diff(E))), k[1:] / (1 + np.exp(-np.diff(E)))
    G = np.diag(up, -1) + np.diag(dn, 1)
    return G - np.diag(G.sum(0)), E


def blind(N, gT, J1, J2, tau, cycles=50, steps=12):
    """Refresh by a clock only: switch on an attraction J1, raise it to J2, switch it off.
    The rule is the same for both bits. Totals over all cycles; cycle 0 is discarded."""
    k = np.arange(N + 1)
    nu, wrong = comb(N, k) / 2.0**N, (k < N / 2).astype(float)
    idle = expm(coupled(N, 0)[0] * gT / 8)
    ref = []
    for J in J1 + (J2 - J1) * (np.arange(steps) + .5) / steps:
        G, E = coupled(N, J)
        ref.append((expm(G * tau / steps), E))
    kl = lambda p: float(p[p > 0] @ np.log(p[p > 0] / nu[p > 0]))
    p = np.eye(N + 1)[-1]
    for c in range(cycles + 1):
        if c <= 1:
            W = L = B = 0.0
            e0 = wrong @ p
        a, e = kl(p), [wrong @ p]
        for _ in range(8):
            p = idle @ p
            e.append(wrong @ p)
        L, B = L + a - kl(p), B + floor(gT, np.array(e))
        E = np.zeros(N + 1)
        for P, En in ref:
            W, p, E = W + (En - E) @ p, P @ p, En
        W -= E @ p
    e1 = wrong @ p
    return dict(N=N, gT=gT, J1=J1, J2=J2, tau=tau, cycles=cycles, e_first=e0, e_last=e1,
                H=h2(e1) - h2(e0), B=B, L=L, W=W)


if __name__ == "__main__":
    out = dict(independent=[], best_units=[], best_well=[])
    show = lambda r: print({k: round(float(v), 5) for k, v in r.items()}, flush=True)
    print("Independent units, majority read-out")
    for e_end in (.05, .01):
        for N in (1, 3, 5, 9, 25, 101):
            r = independent(N, .1, e_end)
            if r:
                out["independent"].append(r); show(r)
    print("Same units, best possible refresh (joint law of all units free)")
    for e_end in (.05, .01):
        for N in (1, 3, 5, 9, 25):
            G, nu, wrong = unit_count(N)
            r = least_loss(G, nu, wrong, .1, e_end)
            if r:
                e = r["e"]
                r = dict(N=N, gT=.1, e_start=e[0], e_end=e[-1], H=h2(e[-1]) - h2(e[0]),
                         B=floor(.1, e), L=r["L"])
                out["best_units"].append(r); show(r)
    print("One bead in a double well, best possible refresh")
    wrong = (X < -1e-9) + .5 * (np.abs(X) < 1e-9)
    for eb in (3, 4):
        G, nu, g = gen(U(X, eb)), eq(U(X, eb)), gap(eb)
        for e_end in (.05, .01):
            for T in (.02, .1):
                r = least_loss(G, nu, wrong, T, e_end)
                e = r["e"]
                r = dict(eb=eb, idle_ms=T * TU * 1e3, gT=g * T, e_start=e[0], e_end=e[-1],
                         H=h2(e[-1]) - h2(e[0]), B=floor(g * T, e), L=r["L"])
                out["best_well"].append(r); show(r)
    print("Blind refresh, 50 cycles, cheapest protocol found on a grid with final error < 0.05")
    out["blind"] = []
    for N in (5, 7, 9):
        for gT in (.005, .01, .02):
            rs = [blind(N, gT, a, b, t) for a in (1.5, 2, 3, 4) for b in (2, 3, 4, 6)
                  for t in (.1, .3, 1, 2) if b >= a]
            rs = [r for r in rs if r["e_last"] < .05]
            if rs:
                r = min(rs, key=lambda r: r["W"])
                out["blind"].append(r); show(r)
    bad = [r for k in out for r in out[k] if r["L"] < r["B"] * (1 - 1e-6)]
    print("cases with L < B:", len(bad))
    # random full-state check: any law on N units, any read-out of the exact likelihood type
    rng, worst = np.random.default_rng(0), np.inf
    for _ in range(3000):
        N = int(rng.integers(1, 7))
        G, nu, _w = unit_count(N)
        a, b = (rng.dirichlet(np.full(N + 1, rng.choice([.3, 1, 5]))) + 1e-12 for _ in "ab")
        a, b, T = a / a.sum(), b / b.sum(), 10**rng.uniform(-3, 0)
        st = expm(G * T / 40)
        kl = lambda p: p @ np.log(p / nu)
        start, e = kl(a) + kl(b), [np.minimum(a, b).sum() / 2]
        for _ in range(40):
            a, b = st @ a, st @ b
            e.append(np.minimum(a, b).sum() / 2)
        # f falls with time, so its right-end values give a conservative integral
        f = 1 - 2 * np.sqrt(np.array(e) * (1 - np.array(e)))
        worst = min(worst, (start - kl(a) - kl(b)) / 2 / (2 * T * f[1:].mean() + 1e-15))
    out["random_min_L_over_B"] = worst
    print("3000 random devices, least L/B:", round(worst, 4))
    json.dump(out, open(sys.path[0] + "/results_distinguish.json", "w"), indent=1, default=float)
