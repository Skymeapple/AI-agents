"""Exp 23 (revision 3): the ladder test when the frontier recipe's exponent differs from the sweep's, and a
four-rung ladder that needs neither E nor gamma.

(a) Size of the three-rung test of Prop. 4 (T = g2 - 10^-gamma_hat g1, gamma_hat from the sweep, sd_gamma =
    0.0073) when the frontier recipe has NO break but a different exponent gamma' = gamma + Dg.  Closed form
    (delta method) and Monte Carlo (20,000 replicates).
(b) Four-rung curvature test.  Rungs at C0, 10 C0, 100 C0, 1000 C0 with one recipe; gaps g1, g2, g3.
    Under any law E + G' C^-gamma' (any E, any gamma', any constant penalty) g2/g1 = g3/g2, so
    V = ln g1 + ln g3 - 2 ln g2 = 0.  One-sided test V > z sd(V) (exponent falls inside the ladder:
    g2/g1 drops below and g3/g2 rises above the pre-break ratio).
    Alternative: exponent falls by delta from the second rung (10 C0) on.  Closed form + Monte Carlo,
    size under gamma mismatch and constant penalty, delta_min at 50% / 80% power.
"""
import json
import numpy as np
from scipy.stats import norm
from common import RES
import horizon as H

P = json.load(open(f"{RES}/exp1_fit.json"))["fit240"]
TH = np.array([np.log(P["A"]), np.log(P["B"]), np.log(P["E"]), P["alpha"], P["beta"]])
GAM = H.gam(TH); E = float(np.exp(TH[2])); Z = norm.ppf(0.95)
SDG = json.load(open(f"{RES}/exp18_ladder.json"))["sd_gamma"]


def ladder(Ctop, n, Dg=0.0, delta=0.0, Cb_index=0, P_pen=1.0):
    """n compute-optimal rungs ending at Ctop; reducible loss R(C0) (C/C0)^-(gamma+Dg), and an extra factor
    (C/Cb)^delta for C >= Cb (exponent falls by delta from rung Cb_index on); constant penalty P_pen."""
    C = Ctop / 10.0 ** np.arange(n - 1, -1, -1)
    Ce = C / P_pen
    _, R0, _, _ = H.frontier_parts(TH, Ce[0])
    R = R0 * (Ce / Ce[0]) ** (-(GAM + Dg))
    Cb = C[Cb_index]
    R = R * np.where(C >= Cb, (C / Cb) ** delta, 1.0)
    return E + R


# ---------- three-rung Prop. 4 test ----------
def sd3(L, sigma, sdg):
    r = 10 ** -GAM; g1 = L[..., 0] - L[..., 1]
    return np.sqrt(sigma ** 2 * (L[..., 1] ** 2 * (1 + r) ** 2 + L[..., 0] ** 2 * r ** 2 + L[..., 2] ** 2)
                   + (g1 * r * np.log(10) * sdg) ** 2)


def power3_cf(L, sigma, sdg=SDG):
    r = 10 ** -GAM
    mu = (L[1] - L[2]) - r * (L[0] - L[1])
    return float(norm.cdf(mu / sd3(L, sigma, sdg) - Z))


def power3_mc(L, sigma, sdg=SDG, n=20000, seed=0):
    rng = np.random.default_rng(seed)
    obs = L[None, :] * np.exp(sigma * rng.standard_normal((n, 3)))
    gh = GAM + sdg * rng.standard_normal(n)
    T = (obs[:, 1] - obs[:, 2]) - 10 ** -gh * (obs[:, 0] - obs[:, 1])
    return float(np.mean(T > Z * sd3(obs, sigma, sdg)))


# ---------- four-rung curvature test ----------
def V_and_sd(L, sigma):
    g1, g2, g3 = L[..., 0] - L[..., 1], L[..., 1] - L[..., 2], L[..., 2] - L[..., 3]
    # V > 0 when the local exponent falls inside the ladder (g2/g1 < g3/g2)
    V = np.log(g1) + np.log(g3) - 2 * np.log(g2)
    d = [1 / g1, -1 / g1 - 2 / g2, 2 / g2 + 1 / g3, -1 / g3]
    var = sigma ** 2 * sum((L[..., i] * d[i]) ** 2 for i in range(4))
    return V, np.sqrt(var)


def power4_cf(L, sigma):
    V, s = V_and_sd(L, sigma)
    return float(norm.cdf(V / s - Z))


def power4_mc(L, sigma, n=20000, seed=0):
    rng = np.random.default_rng(seed)
    obs = L[None, :] * np.exp(sigma * rng.standard_normal((n, 4)))
    g = np.diff(-obs, axis=1)
    ok = np.all(g > 0, axis=1)
    V, s = V_and_sd(obs, sigma)
    rej = np.where(ok, V > Z * np.where(ok, s, 1.0), False)
    return float(np.mean(rej))


def dmin4(Ctop, sigma, power=0.5):
    ds = np.linspace(1e-4, GAM / 2, 1500)
    pw = np.array([power4_cf(ladder(Ctop, 4, delta=d, Cb_index=1), sigma) for d in ds])
    i = np.where(pw >= power)[0]
    return float(ds[i[0]]) if len(i) else float("inf")


def dmin3_same_alt(Ctop, sigma, power=0.5):
    """Three-rung borrowed-gamma test against the SAME alternative (top three rungs of the four, break at
    the first of them), for a like-for-like comparison."""
    ds = np.linspace(1e-4, GAM / 2, 1500)
    pw = np.array([power3_cf(ladder(Ctop, 3, delta=d, Cb_index=0), sigma) for d in ds])
    i = np.where(pw >= power)[0]
    return float(ds[i[0]]) if len(i) else float("inf")


if __name__ == "__main__":
    out = dict(gamma=GAM, sd_gamma=SDG, a_size_gamma_mismatch=[], b_four_rung=[], b_size=[])
    for Ctop in [1e26, 5e26]:
        for sigma in [1e-4, 3e-4]:
            for Dg in [-0.02, -0.01, -0.005, 0.0, 0.005, 0.01, 0.02]:
                L3 = ladder(Ctop, 3, Dg=Dg)
                L4 = ladder(Ctop, 4, Dg=Dg)
                row = dict(C_top=Ctop, sigma=sigma, Dg=Dg, size3_cf=power3_cf(L3, sigma),
                           size3_mc=power3_mc(L3, sigma, seed=int(1000 * (Dg + 1)) + int(1e4 * sigma)),
                           size4_cf=power4_cf(L4, sigma), size4_mc=power4_mc(L4, sigma, seed=int(1000 * (Dg + 2)) + int(1e4 * sigma)))
                out["a_size_gamma_mismatch"].append(row)
                print(f"(a) Ctop={Ctop:.0e} sigma={sigma:g} Dg={Dg:+.3f}: size3 cf={row['size3_cf']:.3f} mc={row['size3_mc']:.3f} | "
                      f"size4 cf={row['size4_cf']:.3f} mc={row['size4_mc']:.3f}", flush=True)
    for Ctop in [1e26, 5e26, 1e27]:
        for sigma in [3e-5, 1e-4, 3e-4]:
            row = dict(C_top=Ctop, sigma=sigma, cost_over_top=float(sum(10.0 ** -np.arange(4))),
                       dmin4_50=dmin4(Ctop, sigma), dmin4_80=dmin4(Ctop, sigma, 0.8),
                       dmin3_sameAlt_50=dmin3_same_alt(Ctop, sigma), dmin3_sameAlt_80=dmin3_same_alt(Ctop, sigma, 0.8))
            cells = []
            for d in [0.02, 0.05, 0.08]:
                L4 = ladder(Ctop, 4, delta=d, Cb_index=1)
                cells.append(dict(delta=d, cf=power4_cf(L4, sigma), mc=power4_mc(L4, sigma, seed=int(d * 1000) + int(sigma * 1e6))))
            row["power_cells"] = cells
            out["b_four_rung"].append(row)
            print(f"(b) Ctop={Ctop:.0e} sigma={sigma:g}: 4-rung delta_min 50/80 = {row['dmin4_50']:.4f}/{row['dmin4_80']:.4f}; "
                  f"3-rung (borrowed gamma, same alt) {row['dmin3_sameAlt_50']:.4f}/{row['dmin3_sameAlt_80']:.4f}; "
                  + " ".join(f"d={c['delta']}: cf={c['cf']:.3f} mc={c['mc']:.3f}" for c in cells), flush=True)
    for Ctop in [1e26, 5e26]:
        for sigma in [1e-4, 3e-4]:
            r = dict(C_top=Ctop, sigma=sigma,
                     size4_const_penalty_P5=power4_mc(ladder(Ctop, 4, P_pen=5.0), sigma, seed=11),
                     size4_rung_offsets_1em3=None)
            rng = np.random.default_rng(12)
            L4 = ladder(Ctop, 4)
            obs = L4[None, :] * np.exp(sigma * rng.standard_normal((20000, 4)) + 1e-3 * rng.standard_normal((20000, 4)))
            V, s = V_and_sd(obs, sigma)
            ok = np.all(np.diff(-obs, axis=1) > 0, axis=1)
            r["size4_rung_offsets_1em3"] = float(np.mean(np.where(ok, V > Z * np.where(ok, s, 1), False)))
            out["b_size"].append(r)
            print("(b size)", r, flush=True)
    json.dump(out, open(f"{RES}/exp23_ladder_gamma_transfer.json", "w"), indent=2)
