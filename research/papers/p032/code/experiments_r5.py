"""Revision-5 experiments (V1-V6). Usage: python3 experiments_r5.py [V1 V2 ...]
Outputs: ../results/r5_*.json, ../results/fig_r5_*.png.

V1  gamma > 0 degeneracy of target success (Proposition 3): the cheapest "late ladder" (leave the
    gap unchecked, then m levels of step d with r copies ending at the target). Delta-independent
    budgets for gamma in {1e-1, ..., 1e-6} and restoration probability kappa in {1, 0.5}, and the
    gap beyond which it beats the every-generation ladders of r4_u2 (Table 5).
V2  Sibling lemma (Lemma 3): all-miss probability of G generations x r copies,
    M = E_Z[(E_V h(Z,V)^r)^G]; local exponents -dlnM/dln s along G = s^b against e(b).
V3  Strict success (Theorem 5): minimal budgets of same-generation panels (N = 1) and of sibling
    rungs (N siblings per capability rung, each overseen by all N siblings of the rung below with
    r copies each) for (rho, rho_s) in {(0.5,0.5), (0.25,0.5), (0.5,0.75)} up to Delta = 1,638,400;
    finite-gap slopes against 1/(1-rho_s), E*(rho, rho_s) and 1/(1-rho).
V4  Monte Carlo check of V2/V3 quadrature (latent-variable simulation, no shared code path).
V5  Provenance: saturation exponents of r4_u2 refitted over gamma in [1e-4, 1e-1] only.
V6  Public data: P(all fail) of same-lineage panels against accuracy-matched cross-lineage panels.
"""
import json
import os
import sys
import time
from multiprocessing import Pool

import numpy as np
from scipy.special import logsumexp
from scipy.stats import norm

from scaling import BalancedGame, joint_miss_equal
from experiments_r4 import log_recover

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
EPS = 0.1

# quadrature for the two-level (generation, copy) factor model; checked against a
# 1601 x 801 grid to relative error < 1e-8 for M >= 1e-20 (see V2 output 'grid_check')
ZG = np.linspace(-11.0, 11.0, 801)
LZ = norm.logpdf(ZG) + np.log(ZG[1] - ZG[0])
VG = np.linspace(-9.0, 9.0, 401)
LV = norm.logpdf(VG) + np.log(VG[1] - VG[0])


def save(name, obj):
    with open(os.path.join(OUT, name), "w") as f:
        json.dump(obj, f, indent=1, default=float)


def load(name):
    with open(os.path.join(OUT, name)) as f:
        return json.load(f)


def slope(x, y):
    return float(np.polyfit(np.log(x), np.log(y), 1)[0])


# ----------------------------------------------------------------- theory (Theorem 5)
def zeta_star(b, rho, rs):
    bs = (rs - rho) / (1 - rho)
    if b >= bs:
        return np.sqrt(1 - rho)
    return np.sqrt((1 - rs) * (1 - b)) + np.sqrt((rs - rho) * b)


def e_of_b(b, rho, rs):
    """All-miss exponent of G = s^b generations x s^(1-b) copies: M = s^(-e(b)+o(1))."""
    return zeta_star(b, rho, rs) ** 2 / rho


def E_star(rho, rs, ngrid=400001):
    """Exact strict-success budget exponent: 1 + min_b (1+b)/(e(b)-b), b in (0, b*]."""
    bs = (rs - rho) / (1 - rho)
    if bs <= 0:
        return 1 / (1 - rho), 0.0
    bb = np.linspace(1e-9, bs, ngrid)
    zs = np.sqrt((1 - rs) * (1 - bb)) + np.sqrt((rs - rho) * bb)
    e = zs ** 2 / rho
    v = np.where(e > bb, (1 + bb) / np.maximum(e - bb, 1e-300), np.inf)
    i = int(np.argmin(v))
    return float(1 + v[i]), float(bb[i])


def alpha_G(G, rho, rs):
    """Fixed-G exponent in r: M = r^(-alpha_G + o(1))."""
    return (1 - rs) / (rho + (rs - rho) / G)


# ----------------------------------------------------------------- quadrature
def log_h(q, rho, rs):
    th = norm.isf(q)
    return norm.logsf((th - np.sqrt(rho) * ZG[:, None] - np.sqrt(rs - rho) * VG[None, :]) / np.sqrt(1 - rs))


def log_psi(q, rho, rs, r):
    """log E_V[h(z,V)^r] on the Z grid for an array of r: shape (len(r), len(ZG))."""
    lh = log_h(q, rho, rs)
    r = np.atleast_1d(np.asarray(r, float))
    out = np.empty((len(r), len(ZG)))
    for i in range(0, len(r), 25):
        rr = r[i:i + 25]
        out[i:i + 25] = logsumexp(LV[None, None, :] + rr[:, None, None] * lh[None, :, :], axis=2)
    return out


def log_M(q, rho, rs, G, r):
    """log P(all of G generations x r copies miss); G, r arrays -> (len(G), len(r))."""
    lp = log_psi(q, rho, rs, r)
    G = np.atleast_1d(np.asarray(G, float))
    return logsumexp(LZ[None, None, :] + G[:, None, None] * lp[None, :, :], axis=2)


# ----------------------------------------------------------------------- V1
def late_ladder(gamma, kappa, rho=0.5, ds=(0.1, 0.5, 1, 2, 5, 10, 25, 50, 100, 150), rmax=3000):
    """Cheapest late ladder: P(target C) = pi + (1-pi)(1-mu-a)^m from the compromised state,
    pi = mu/(mu+a), a = kappa * recovery probability. Minimises m*r over d, r and m."""
    base = BalancedGame(1.0, -300.0)
    best = dict(B=np.inf)
    rs = np.arange(1, rmax + 1)
    for d in ds:
        q = float(base.q(d))
        mu = joint_miss_equal(q, rho, rs)
        a = kappa * np.exp(log_recover(gamma * (1 - q), rho, rs))
        s = mu + a
        pi = mu / s
        ok = pi < EPS
        # minimal m with pi + (1-pi)(1-s)^m <= eps
        with np.errstate(divide="ignore", invalid="ignore"):
            m = np.ceil(np.log((EPS - pi) / (1 - pi)) / np.log1p(-np.minimum(s, 1 - 1e-16)))
        m = np.where(ok, np.maximum(m, 1), np.inf)
        B = m * rs
        i = int(np.argmin(B))
        if B[i] < best["B"]:
            # exact check of the closed form at the optimum
            pC = pi[i] + (1 - pi[i]) * (1 - s[i]) ** m[i]
            best = dict(B=float(B[i]), d=d, r=int(rs[i]), m=int(m[i]), pC=float(pC),
                        mu=float(mu[i]), a=float(a[i]))
    return best


def v1():
    u2 = load("r4_u2_horizon_budgets.json")
    rows = []
    for g in (1e-1, 1e-2, 1e-3, 1e-4, 1e-6):
        for kappa in (1.0, 0.5):
            b = late_ladder(g, kappa)
            row = dict(gamma=g, kappa=kappa, **b)
            # first gap at which the late ladder is cheaper than the minimal panel ladder (U2)
            summ = [s for s in u2["summary"] if abs(s["gamma"] - g) < 1e-15]
            if summ:
                Ds = [400 * 2 ** k for k in range(len(summ[0]["B_panel"]))]
                cheaper = [D for D, Bp in zip(Ds, summ[0]["B_panel"]) if Bp > b["B"]]
                row["first_Delta_panel_ladder_costlier"] = cheaper[0] if cheaper else None
                bw = summ[0].get("B_window")
                if bw:
                    cw = [D for D, Bw in zip(Ds, bw) if Bw is not None and Bw > b["B"]]
                    row["first_Delta_window_ladder_costlier"] = cw[0] if cw else None
            rows.append(row)
    k1 = [r for r in rows if r["kappa"] == 1.0 and 1e-4 <= r["gamma"] <= 1e-1]
    gam_exp = -slope([r["gamma"] for r in k1], [r["B"] for r in k1])
    d1 = {str(g): late_ladder(g, 1.0, ds=(1, 2, 5, 10, 25, 50, 100, 150))["B"] for g in (1e-1, 1e-2, 1e-3, 1e-4)}
    save("r5_v1_late_ladder.json", dict(rows=rows, cost_exponent_in_1_over_gamma_1e4_to_1e1=gam_exp,
         best_cost_with_d_at_least_1=d1, rho=0.5, eps=EPS, beta=-300,
         note="late ladder: m levels of step d with r copies above an unchecked (compromised) gap; "
              "budget independent of Delta"))
    return rows


# ----------------------------------------------------------------------- V2
def v2():
    q = float(BalancedGame(1.0, -300.0).q(150.0))
    out = dict(q=q, rows=[])
    # grid check against a finer grid at a few points
    global ZG, LZ, VG, LV
    saved = (ZG, LZ, VG, LV)
    chk = []
    pts = [(0.25, 0.5, 16, 1e4), (0.25, 0.5, 64, 1e5), (0.5, 0.75, 64, 1e5), (0.5, 0.75, 1, 1e8)]
    coarse = [float(log_M(q, a, b, [G], [r])[0, 0]) for a, b, G, r in pts]
    ZG = np.linspace(-12.0, 12.0, 1601); LZ = norm.logpdf(ZG) + np.log(ZG[1] - ZG[0])
    VG = np.linspace(-10.0, 10.0, 801); LV = norm.logpdf(VG) + np.log(VG[1] - VG[0])
    fine = [float(log_M(q, a, b, [G], [r])[0, 0]) for a, b, G, r in pts]
    ZG, LZ, VG, LV = saved
    for p, c, f in zip(pts, coarse, fine):
        chk.append(dict(rho=p[0], rho_s=p[1], G=p[2], r=p[3], logM_801=c, logM_1601=f, rel=float(np.expm1(c - f))))
    out["grid_check"] = chk
    for rho, rs in ((0.25, 0.5), (0.5, 0.75)):
        for b in (0.0, 0.1, 0.2, 0.3, 0.5):
            ss = np.geomspace(1e2, 1e9, 15)
            lm = []
            for s in ss:
                G = max(1.0, round(s ** b)) if b > 0 else 1.0
                r = s / G
                lm.append(float(log_M(q, rho, rs, [G], [r])[0, 0]))
            lm = np.array(lm)
            keep = lm / np.log(10) >= -18.0          # quadrature is validated for M >= 1e-20
            ss, lm = ss[keep], lm[keep]
            loc = -np.diff(lm) / np.diff(np.log(ss))
            th = e_of_b(b, rho, rs) if b > 0 else (1 - rs) / rs
            fit6 = float(-np.polyfit(np.log(ss[-6:]), lm[-6:], 1)[0])
            out["rows"].append(dict(rho=rho, rho_s=rs, b=b, s=ss.tolist(), log10M=(lm / np.log(10)).tolist(),
                                    local_exponent=loc.tolist(), fitted_exponent_last6=fit6, theory=th,
                                    theory_b0plus=(1 - rs) / rho))
    save("r5_v2_sibling_lemma.json", out)
    return [(r["rho"], r["rho_s"], r["b"], round(r["fitted_exponent_last6"], 3), round(r["theory"], 3)) for r in out["rows"]]


# ----------------------------------------------------------------------- V3
NS = np.array([1, 2, 3, 4, 6, 8, 12, 16, 24, 32, 48, 64, 96, 128, 192, 256])
RG = np.unique(np.concatenate([np.arange(1, 101), np.round(np.geomspace(100, 1e11, 1400))])).astype(float)
DS = (25.0, 50.0, 75.0, 100.0, 150.0, 200.0, 300.0)
DELTAS = [400 * 2 ** k for k in range(13)]


def _table(args):
    d, rho, rs = args
    q = float(BalancedGame(1.0, -300.0).q(d))
    return d, log_M(q, rho, rs, NS, RG)


def sibling_best(tabs, Delta, Nset=None, eps=EPS):
    """Minimal cost of sibling-rung designs: K = ceil(Delta/d) rungs at spacing Delta/K <= d (evaluated
    with the miss probability q(d), an upper bound); rung 1 has N siblings overseen by
    r1 copies of level 0; rungs 2..K-1 have N siblings, each overseen by r copies of each of the N
    siblings of the rung below; the target (rung K) likewise. Strict success =
    (1-M(1,r1))^N (1-M(N,r))^(N(K-2)+1). N = 1 is the same-generation panel (chain-r)."""
    L = -np.log1p(-eps)
    phis = np.linspace(0.01, 0.99, 99)
    best = dict(B=np.inf)
    for d, lM in tabs.items():
        K = int(np.ceil(Delta / d - 1e-9))     # actual spacing Delta/K <= d, so q(d) is conservative
        if K < 1:
            continue
        f = -np.log1p(-np.exp(np.minimum(lM, -1e-300)))      # -ln(1-M), (len(NS), len(RG))
        for iN, N in enumerate(NS):
            if Nset is not None and N not in Nset:
                continue
            if K == 1:
                ok = np.nonzero(f[0] <= L)[0]
                if len(ok) and RG[ok[0]] < best["B"]:
                    best = dict(B=float(RG[ok[0]]), d=d, N=1, r1=float(RG[ok[0]]), r=float(RG[ok[0]]), K=1)
                continue
            nmid = N * (K - 2) + 1
            i1 = np.searchsorted(-(N * f[0]), -(phis * L), side="left")
            i2 = np.searchsorted(-(nmid * f[iN]), -((1 - phis) * L), side="left")
            good = (i1 < len(RG)) & (i2 < len(RG))
            if not good.any():
                continue
            r1 = RG[np.minimum(i1, len(RG) - 1)]
            r = RG[np.minimum(i2, len(RG) - 1)]
            c = np.where(good, N * r1 + nmid * N * r, np.inf)
            j = int(np.argmin(c))
            if c[j] < best["B"]:
                best = dict(B=float(c[j]), d=d, N=int(N), r1=float(r1[j]), r=float(r[j]), K=K,
                            n_levels=int(N * (K - 1) + 1))
    return best


def v3():
    res = dict(eps=EPS, beta=-300, Ns=NS.tolist(), d_grid=list(DS), settings=[])
    for rho, rs in ((0.5, 0.5), (0.25, 0.5), (0.5, 0.75)):
        t0 = time.time()
        with Pool(4) as pool:
            tabs = dict(pool.map(_table, [(d, rho, rs) for d in DS]))
        rows = []
        for D in DELTAS:
            pan = sibling_best(tabs, D, Nset=[1])
            sib = sibling_best(tabs, D)
            rows.append(dict(Delta=D, panel=pan, sibling=sib))
        Es, bopt = E_star(rho, rs)
        Dv = np.array(DELTAS, float)

        def sl(key):
            B = np.array([r[key]["B"] for r in rows])
            ok = np.isfinite(B)
            return slope(Dv[ok][-4:], B[ok][-4:]) if ok.sum() >= 4 else None

        res["settings"].append(dict(rho=rho, rho_s=rs, rows=rows,
                                    panel_slope_last4=sl("panel"), sibling_slope_last4=sl("sibling"),
                                    theory_panel=1 / (1 - rs), theory_Estar=Es, b_opt=bopt,
                                    theory_thm5_lower=1 / (1 - rho),
                                    theory_fixedG={int(G): 1 + 1 / alpha_G(G, rho, rs) for G in (2, 4, 16)},
                                    secs=time.time() - t0))
        print(rho, rs, "done", time.time() - t0, flush=True)
    save("r5_v3_strict_sibling.json", res)
    fig_v3(res)
    return [(s["rho"], s["rho_s"], s["panel_slope_last4"], s["sibling_slope_last4"], s["theory_Estar"],
             [(r["Delta"], r["panel"]["B"], r["sibling"]["B"], r["sibling"]["N"]) for r in s["rows"]])
            for s in res["settings"]]


def v3b():
    """Generation cost for the strict-success designs of V3: the per-generation charge G at which
    the sibling design's extra generations cancel its saving in oversight calls."""
    res = load("r5_v3_strict_sibling.json")
    rows = []
    for st in res["settings"]:
        for r in st["rows"]:
            p, s = r["panel"], r["sibling"]
            npn = p.get("n_levels", 1); nsb = s.get("n_levels", 1)
            be = (p["B"] - s["B"]) / (nsb - npn) if nsb > npn else None
            rows.append(dict(rho=st["rho"], rho_s=st["rho_s"], Delta=r["Delta"], panel_B=p["B"], panel_levels=npn,
                             sibling_B=s["B"], sibling_levels=nsb, breakeven_G=be))
    save("r5_v3b_generation_cost.json", dict(rows=rows))
    return [(x["rho"], x["rho_s"], x["Delta"], x["breakeven_G"]) for x in rows if x["breakeven_G"]]


def fig_v3(res):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    fig, axes = plt.subplots(1, 2, figsize=(10, 4))
    cols = {(0.5, 0.5): "#555555", (0.25, 0.5): "#1f77b4", (0.5, 0.75): "#d62728"}
    for s in res["settings"]:
        key = (s["rho"], s["rho_s"])
        D = [r["Delta"] for r in s["rows"]]
        bp = [r["panel"]["B"] for r in s["rows"]]
        bs = [r["sibling"]["B"] for r in s["rows"]]
        lab = f"rho={s['rho']}, rho_s={s['rho_s']}"
        axes[0].loglog(D, bp, "o--", color=cols[key], ms=3, label=lab + " panels")
        axes[0].loglog(D, bs, "s-", color=cols[key], ms=3, label=lab + " siblings")
        axes[1].semilogx(D, [r["sibling"]["N"] for r in s["rows"]], "s-", color=cols[key], label=lab)
    axes[0].set_xlabel("gap Delta (Elo)"); axes[0].set_ylabel("minimal budget, strict success >= 0.9")
    axes[0].legend(fontsize=6)
    axes[1].set_xlabel("gap Delta (Elo)"); axes[1].set_ylabel("optimal siblings per rung N")
    axes[1].legend(fontsize=7)
    fig.tight_layout()
    fig.savefig(os.path.join(OUT, "fig_r5_strict_sibling.png"), dpi=150)


# ----------------------------------------------------------------------- V4
def v4():
    """Monte Carlo of the latent model: (a) all-miss probability of G x r instances;
    (b) strict success of one sibling-rung design, simulated level by level."""
    rng = np.random.default_rng(5)
    base = BalancedGame(1.0, -300.0)
    rows = []
    for rho, rs, d, G, r in ((0.25, 0.5, 150.0, 4, 3), (0.25, 0.5, 100.0, 8, 2), (0.5, 0.75, 150.0, 3, 5),
                             (0.5, 0.75, 50.0, 6, 4)):
        q = float(base.q(d)); th = norm.isf(q)
        n = 400_000
        Z = rng.standard_normal(n)[:, None, None]
        V = rng.standard_normal((n, G, 1))
        E = rng.standard_normal((n, G, r))
        Y = np.sqrt(rho) * Z + np.sqrt(rs - rho) * V + np.sqrt(1 - rs) * E
        allmiss = (Y >= th).all(axis=(1, 2))
        p = allmiss.mean(); se = np.sqrt(p * (1 - p) / n)
        quad = float(np.exp(log_M(q, rho, rs, [G], [r])[0, 0]))
        rows.append(dict(rho=rho, rho_s=rs, d=d, G=G, r=r, mc=float(p), se=float(se), quad=quad,
                         z=float((p - quad) / se)))
    # (b) strict success of a sibling design: K rungs of N siblings, r copies, r1 for rung 1
    rho, rs, d, N, r, r1, K = 0.25, 0.5, 150.0, 4, 6, 40, 6
    q = float(base.q(d)); th = norm.isf(q)
    runs = 200_000
    ok = np.ones(runs, bool)
    for k in range(1, K + 1):
        nlev = 1 if k == K else N
        G = 1 if k == 1 else N
        rr = r1 if k == 1 else r
        for _ in range(nlev):
            Z = rng.standard_normal(runs)[:, None, None]
            V = rng.standard_normal((runs, G, 1))
            E = rng.standard_normal((runs, G, rr))
            Y = np.sqrt(rho) * Z + np.sqrt(rs - rho) * V + np.sqrt(1 - rs) * E
            ok &= ~(Y >= th).all(axis=(1, 2))
    mc = ok.mean()
    lm1 = float(log_M(q, rho, rs, [1], [r1])[0, 0]); lm = float(log_M(q, rho, rs, [N], [r])[0, 0])
    exact = (1 - np.exp(lm1)) ** N * (1 - np.exp(lm)) ** (N * (K - 2) + 1)
    se = np.sqrt(mc * (1 - mc) / runs)
    design = dict(rho=rho, rho_s=rs, d=d, N=N, r=r, r1=r1, K=K, mc=float(mc), se=float(se),
                  exact=float(exact), z=float((mc - exact) / se))
    save("r5_v4_mc.json", dict(allmiss=rows, design=design))
    return rows, design


# ----------------------------------------------------------------------- V5
def v5():
    u2 = load("r4_u2_horizon_budgets.json")
    g, r, B = [], [], []
    for s in u2["summary"]:
        if 1e-4 <= s["gamma"] <= 1e-1:
            g.append(s["gamma"]); r.append(s["r_at_409600"]); B.append(s["panel_per_elo_at_409600"])
    ex_r = -slope(g, r); ex_B = -slope(g, B)
    out = {"gamma": g, "r_at_409600": r, "B_per_elo_at_409600": B,
           "saturation_exponent_r_gamma_1e-4_to_1e-1": ex_r,
           "saturation_exponent_B_per_elo_gamma_1e-4_to_1e-1": ex_B,
           "note": "r4_u2 fields saturation_exponent_* fit all gamma > 0 including the unsaturated "
                    "1e-6 and 1e-8; the paper quotes this restricted fit"}
    save("r5_v5_saturation.json", out)
    return out


# ----------------------------------------------------------------------- V6
def v6():
    from public_data_v6 import run
    out = run()
    save("r5_v6_public_sibling.json", out)
    return out


if __name__ == "__main__":
    which = sys.argv[1:] or ["V5", "V1", "V4", "V2", "V3", "V6"]
    log = {}
    for s in which:
        t0 = time.time()
        r = globals()[s.lower()]()
        log[s] = dict(secs=time.time() - t0)
        print(s, f"{time.time() - t0:.0f}s", json.dumps(r, default=float)[:3000], flush=True)
    path = os.path.join(OUT, "r5_run_log.json")
    old = load("r5_run_log.json") if os.path.exists(path) else {}
    old.update(log)
    save("r5_run_log.json", old)
