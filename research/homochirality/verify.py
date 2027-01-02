"""Try to break the two bounds in README.md. Needs numpy only.

    python research/homochirality/verify.py      # exits non-zero on failure

Units: affinities in RT, concentrations relative to an arbitrary standard.
x = minority enantiomer, y = majority, Lam = ln(y/x), n = autocatalytic order.
"""
import json
import pathlib
import sys

import numpy as np

RT = 8.314462618e-3 * 298.15  # kJ/mol; exact SI gas constant, T = 298.15 K


def ln_sinh(z):
    return z + np.log(-np.expm1(-2 * z)) - np.log(2)


def n_needed(A1, lam):
    """Case I: least order n that allows imbalance lam at affinity A1."""
    if A1 <= lam:
        return np.inf
    return 2 / lam * (ln_sinh((A1 + lam) / 4) - ln_sinh((A1 - lam) / 4))


def A1_min(n, lam):
    """Case I: least affinity for imbalance lam (lam=0 means the threshold)."""
    if n <= 1:
        return np.inf
    if lam == 0:
        return 4 * np.arctanh(1 / n)
    lo, hi = lam, lam + 400.0
    for _ in range(200):
        mid = (lo + hi) / 2
        lo, hi = (mid, hi) if n_needed(mid, lam) > n else (lo, mid)
    return hi


def A2_min(n, lam):
    """Case II: least affinity for imbalance lam."""
    if lam == 0:
        return 2 * np.log1p(1 / n)
    return 2 * (ln_sinh((n + 1) * lam / 2) - ln_sinh(n * lam / 2))


def random_states(rng, trials):
    """Steady states built directly from the two balance equations.

    sum_j r_j (K_j - x) = M   and   sum_j q_j r_j (K_j - y) = M
    with r_j > 0 and q_j in [1, (y/x)^n]. No kinetics assumed beyond that.
    """
    worst = {"I": np.inf, "II": np.inf}
    seen = {"I": 0, "II": 0}
    for _ in range(trials):
        n = rng.uniform(0.3, 6)
        lam = 10 ** rng.uniform(-2, 0.9)
        x, y = np.exp(-lam / 2), np.exp(lam / 2)
        m = rng.integers(1, 6)
        K = np.exp(rng.normal(0, rng.uniform(0.1, 4), m))
        # Push q to its extremes often, where the bounds are tight.
        q = np.exp(n * lam * np.clip(rng.uniform(-0.5, 1.5, m), 0, 1))
        D = q * (K - y) - (K - x)   # eliminating M: D . r = 0
        pos, neg = D > 0, D < 0
        if not (pos.any() and neg.any()):
            continue
        r = np.exp(rng.normal(0, 3, m))
        r[pos] *= -(D[neg] @ r[neg]) / (D[pos] @ r[pos])
        M = r @ (K - x)
        if M <= 0:
            gap = np.log(K.max() / K.min()) - A1_min(n, lam)
            case = "I"
        else:
            # Pair reaction must run forward: x*y > Pi. Least drive: Pi -> x*y.
            gap = 2 * np.log(K.max()) - np.log(x * y) - A2_min(n, lam)
            case = "II"
        seen[case] += 1
        worst[case] = min(worst[case], gap)
    return seen, worst


def rhs(z, p):
    """Mass-action network: channels, leaky enantioselectivity, pair reaction."""
    x, y = z
    n, k, K, leak, kp, Pi, order = p
    rL = (k * np.where(order > 0, x ** order + leak * y ** order, 1.0))
    rD = (k * np.where(order > 0, y ** order + leak * x ** order, 1.0))
    M = kp * (x * y - Pi)
    return np.array([rL @ (K - x) - M, rD @ (K - y) - M])


def newton(z, p):
    u = np.log(z)
    for _ in range(80):
        f = rhs(np.exp(u), p)
        J = np.empty((2, 2))
        for i in range(2):
            d = np.zeros(2)
            d[i] = 1e-6
            J[:, i] = (rhs(np.exp(u + d), p) - rhs(np.exp(u - d), p)) / 2e-6
        try:
            s = np.linalg.solve(J, -f)
        except np.linalg.LinAlgError:
            return None
        u = u + np.clip(s, -1, 1)
        if not np.all(np.abs(u) < 40):
            return None
        if np.abs(s).max() < 1e-11:
            return np.exp(u)
    return None


def random_networks(rng, trials):
    """Solve random mass-action networks; test every non-racemic state found."""
    seen, worst = {"I": 0, "II": 0}, {"I": np.inf, "II": np.inf}
    for _ in range(trials):
        m = rng.integers(2, 5)
        order = rng.integers(0, 4, m)
        n = order.max()
        if n == 0:
            continue
        k = np.exp(rng.normal(0, 2, m))
        K = np.exp(rng.uniform(-3, 3, m))
        leak = rng.choice([0, 10 ** rng.uniform(-4, -0.5)])
        kp = rng.choice([0, np.exp(rng.normal(1, 2))])
        Pi = np.exp(rng.uniform(-6, 6))
        p = (n, k, K, leak, kp, Pi, order)
        for _ in range(6):
            z = newton(np.exp(rng.uniform(-4, 4, 2)), p)
            if z is None or abs(np.log(z[1] / z[0])) < 1e-4:
                continue
            x, y = sorted(z)
            lam = np.log(y / x)
            if kp * (x * y - Pi) > 0:
                case, gap = "II", np.log(K.max() ** 2 / Pi) - A2_min(n, lam)
            else:
                case, gap = "I", np.log(K.max() / K.min()) - A1_min(n, lam)
            seen[case] += 1
            worst[case] = min(worst[case], gap)
    return seen, worst


def tightness():
    """Explicit networks that sit on each bound; returns the largest residual."""
    res = 0.0
    for n in (1.5, 2, 3, 5):
        for lam in (0.1, 1, 3, 6):
            g = np.exp(A1_min(n, lam))  # channels: K=1 order 0, K=g order n
            x = np.exp((np.log(g) - lam) / 2)
            y = np.exp((np.log(g) + lam) / 2)
            k = (x - 1) / (x ** n * (g - x))      # solves the x balance
            # expm1 keeps g - y accurate when y is close to g
            inflow = k * y ** n * y * np.expm1((np.log(g) - lam) / 2)
            res = max(res, abs(inflow / (y - 1) - 1))
    return res


def simulate(n, A2, kp=300.0, steps=400000, dt=2e-3):
    """Order-n channel (K=1) + fast pair reaction, from a 1e-6 excess.

    Semi-implicit in the stiff pair term; returns final ln(y/x).
    """
    Pi = np.exp(-A2)
    c = np.exp(-A2 / 2)
    x, y = c * (1 - 1e-6), c * (1 + 1e-6)
    for _ in range(steps):
        gx, gy = x ** n * (1 - x), y ** n * (1 - y)
        # d(y-x) has no pair term; the sum relaxes onto the steady pair flux.
        d = (y - x) + dt * (gy - gx)
        s = x + y + dt * (gx + gy)
        # implicit sum: S = s - 2 dt kp ((S^2-d^2)/4 - Pi)
        a = dt * kp / 2
        S = (-1 + np.sqrt(1 + 4 * a * (s + a * d * d + 4 * a * Pi))) / (2 * a)
        x, y = (S - d) / 2, (S + d) / 2
    return np.log(y / x)


def main():
    rng = np.random.default_rng(20270102)
    out, ok = {}, True
    for name, f, t in (("random_states", random_states, 200000),
                       ("random_networks", random_networks, 20000)):
        seen, worst = f(rng, t)
        out[name] = {"tested": seen, "smallest_margin_RT": worst}
        ok &= all(v > -1e-6 for v in worst.values()) and min(seen.values()) > 100
    out["tightness_case_I_max_relative_residual"] = tightness()
    ok &= out["tightness_case_I_max_relative_residual"] < 1e-6
    out["dynamics"] = []
    for n in (1, 2, 3):
        Ac = A2_min(n, 0)
        below, above = simulate(n, Ac * 0.97), simulate(n, Ac * 1.10)
        ceiling = 0.0, 60.0
        for _ in range(100):  # invert A2_min at the 'above' affinity
            mid = sum(ceiling) / 2
            ceiling = (mid, ceiling[1]) if A2_min(n, mid) < Ac * 1.10 else (ceiling[0], mid)
        out["dynamics"].append({"n": n, "threshold_RT": Ac, "lam_at_0.97": below,
                                "lam_at_1.10": above, "max_allowed_lam_at_1.10": ceiling[0]})
        ok &= abs(below) < 1e-5 and 0.1 < above <= ceiling[0] + 1e-9
    out["table_kJ_per_mol"] = {
        f"n={n}": {f"ee={ee}": {"I": RT * A1_min(n, l), "II": RT * A2_min(n, l)}
                   for ee, l in ((0, 0), (0.9, 2 * np.arctanh(0.9)),
                                 (0.99, 2 * np.arctanh(0.99)))}
        for n in (1, 2, 3, 4)}
    out["passed"] = bool(ok)
    text = json.dumps(out, indent=1, default=float).replace("Infinity", "null")
    pathlib.Path(__file__).with_name("results.json").write_text(text + "\n")
    print(text)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
