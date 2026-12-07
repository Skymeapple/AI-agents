"""Revision-6 experiments (W1-W4). Usage: python3 experiments_r6.py [W1 W2 W3 W4]
Outputs: ../results/r6_*.json, ../results/fig_r6_*.png.

W1  Strict success: minimal budgets of graded windows with copies (window-k-r): levels spaced h = D/k
    apart, every level overseen by r copies of each of its k predecessors (distances h, 2h, ..., kh = D),
    the first k levels overseen by r1 copies of level 0. k = 1 is the same-generation panel. Compared
    with the sibling rungs of V3 (r5_v3_strict_sibling.json). Same game, epsilon, failure split and
    conservative rounding as V3 (n = ceil(Delta/h) levels; distances evaluated at multiples of h).
W2  Monte Carlo check of the heterogeneous-distance all-miss quadrature and of one full graded-window
    design (strict success simulated level by level from the latent model).
W3  Non-uniform copy profiles: at the W1 optimum, re-optimise the copies r_i given to the i-th nearest
    predecessor (coordinate descent) to bound what uniform r leaves on the table.
W4  Public data (revision of V6): lineage-cluster bootstrap and matched panels drawn from distinct
    lineages.
"""
import json
import os
import sys
import time
from multiprocessing import Pool

import numpy as np
from scipy.special import logsumexp
from scipy.stats import norm

import experiments_r5 as r5
from experiments_r5 import LZ, ZG, E_star, e_of_b, log_psi
from scaling import BalancedGame

OUT = r5.OUT
EPS = 0.1
GAME = BalancedGame(1.0, -300.0)
KS = (1, 2, 3, 4, 6, 8, 12, 16, 24, 32)
DS = (25.0, 50.0, 75.0, 100.0, 150.0, 200.0, 300.0)
RG = np.unique(np.concatenate([np.arange(1, 61), np.round(np.geomspace(60, 1e11, 560))])).astype(float)
DELTAS = [400 * 2 ** k for k in range(13)]
SETTINGS = ((0.5, 0.5), (0.25, 0.5), (0.5, 0.75))


def save(name, obj):
    with open(os.path.join(OUT, name), "w") as f:
        json.dump(obj, f, indent=1, default=float)


def load(name):
    with open(os.path.join(OUT, name)) as f:
        return json.load(f)


def slope(x, y):
    return float(np.polyfit(np.log(x), np.log(y), 1)[0])


# ----------------------------------------------------------------------- W1
def _tables_for_D(args):
    """For span D and every k in KS: log M_main(r) (k predecessors at distances iD/k, r copies each) and
    log M_first_j(r1) (r1 copies of level 0 at distance jD/k), on the RG grid."""
    D, rho, rs = args
    cache = {}

    def lp(d):
        key = round(d, 9)
        if key not in cache:
            cache[key] = log_psi(float(GAME.q(d)), rho, rs, RG)     # (len RG, len ZG)
        return cache[key]

    out = {}
    for k in KS:
        h = D / k
        S = np.zeros((len(RG), len(ZG)))
        first = []
        for i in range(1, k + 1):
            t = lp(i * h)
            S += t
            first.append(logsumexp(LZ[None, :] + t, axis=1))
        main = logsumexp(LZ[None, :] + S, axis=1)
        out[k] = dict(main=main, first=np.array(first))
    return D, out


def window_best(tabs, Delta, kset=None, eps=EPS):
    L = -np.log1p(-eps)
    phis = np.linspace(0.01, 0.99, 99)
    best = dict(B=np.inf)
    for D, byk in tabs.items():
        for k, t in byk.items():
            if kset is not None and k not in kset:
                continue
            h = D / k
            n = int(np.ceil(Delta / h - 1e-9))
            f1 = -np.log1p(-np.exp(np.minimum(t["first"], -1e-300)))       # (k, len RG)
            if n <= k:
                F1 = f1[:n].sum(0)
                ok = np.nonzero(F1 <= L)[0]
                if len(ok) and n * RG[ok[0]] < best["B"]:
                    best = dict(B=float(n * RG[ok[0]]), D=D, k=k, h=h, n=n, r1=float(RG[ok[0]]), r=None)
                continue
            F1 = f1.sum(0)                                                   # decreasing in r1
            fm = (n - k) * -np.log1p(-np.exp(np.minimum(t["main"], -1e-300)))
            i1 = np.searchsorted(-F1, -(phis * L), side="left")
            i2 = np.searchsorted(-fm, -((1 - phis) * L), side="left")
            good = (i1 < len(RG)) & (i2 < len(RG))
            if not good.any():
                continue
            r1 = RG[np.minimum(i1, len(RG) - 1)]
            r = RG[np.minimum(i2, len(RG) - 1)]
            c = np.where(good, k * r1 + (n - k) * k * r, np.inf)
            j = int(np.argmin(c))
            if c[j] < best["B"]:
                best = dict(B=float(c[j]), D=D, k=int(k), h=h, n=n, r1=float(r1[j]), r=float(r[j]),
                            instances_per_level=int(k * r[j]))
    return best


def w1():
    sib = {(s["rho"], s["rho_s"]): s for s in load("r5_v3_strict_sibling.json")["settings"]}
    res = dict(eps=EPS, beta=-300, ks=list(KS), D_grid=list(DS), r_grid_size=len(RG), settings=[])
    for rho, rs in SETTINGS:
        t0 = time.time()
        with Pool(4) as pool:
            tabs = dict(pool.map(_tables_for_D, [(D, rho, rs) for D in DS]))
        rows = []
        sv = {r["Delta"]: r for r in sib[(rho, rs)]["rows"]}
        for Dl in DELTAS:
            pan = window_best(tabs, Dl, kset=[1])
            win = window_best(tabs, Dl)
            s = sv[Dl]["sibling"]
            rows.append(dict(Delta=Dl, panel=pan, window=win, sibling_v3=s,
                             panel_over_window=pan["B"] / win["B"], sibling_over_window=s["B"] / win["B"]))
        Es, bopt = E_star(rho, rs)
        Dv = np.array(DELTAS, float)

        def sl(key):
            B = np.array([r[key]["B"] for r in rows])
            return slope(Dv[-4:], B[-4:])

        eb = e_of_b(bopt, rho, rs) if bopt > 0 else (1 - rho) / rho
        res["settings"].append(dict(
            rho=rho, rho_s=rs, rows=rows, panel_slope_last4=sl("panel"), window_slope_last4=sl("window"),
            theory_panel=1 / (1 - rs), theory_Estar=Es, b_opt=bopt,
            theory_width_exponent=(bopt / (eb - bopt)) if bopt > 0 else 0.0,
            theory_copy_exponent=((1 - bopt) / (eb - bopt)) if bopt > 0 else 1 / eb,
            secs=time.time() - t0))
        print(rho, rs, "done", round(time.time() - t0), flush=True)
    save("r6_w1_graded_window.json", res)
    fig_w1(res)
    return [(s["rho"], s["rho_s"], round(s["panel_slope_last4"], 3), round(s["window_slope_last4"], 3),
             [(r["Delta"], r["panel"]["B"], r["sibling_v3"]["B"], r["window"]["B"], r["window"]["k"], r["window"]["D"])
              for r in s["rows"]]) for s in res["settings"]]


def fig_w1(res):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    fig, axes = plt.subplots(1, 2, figsize=(10, 4))
    cols = {(0.5, 0.5): "#555555", (0.25, 0.5): "#1f77b4", (0.5, 0.75): "#d62728"}
    for s in res["settings"]:
        key = (s["rho"], s["rho_s"])
        D = [r["Delta"] for r in s["rows"]]
        lab = f"rho={s['rho']}, rho_s={s['rho_s']}"
        axes[0].loglog(D, [r["panel"]["B"] / r["window"]["B"] for r in s["rows"]], "o-", color=cols[key],
                       ms=3, label=lab + ": panel / window")
        axes[0].loglog(D, [r["sibling_v3"]["B"] / r["window"]["B"] for r in s["rows"]], "s--", color=cols[key],
                       ms=3, label=lab + ": sibling rung / window")
        axes[1].semilogx(D, [r["window"]["k"] for r in s["rows"]], "o-", color=cols[key], label=lab)
    axes[0].axhline(1, color="k", lw=0.5)
    axes[0].set_xlabel("gap Delta (Elo)"); axes[0].set_ylabel("budget ratio (strict success >= 0.9)")
    axes[0].legend(fontsize=6)
    axes[1].set_xlabel("gap Delta (Elo)"); axes[1].set_ylabel("optimal window width k")
    axes[1].legend(fontsize=7)
    fig.tight_layout()
    fig.savefig(os.path.join(OUT, "fig_r6_graded_window.png"), dpi=150)


def w1b():
    """Generation cost for W1: per-generation charge G at which the graded window's extra generations cancel its
    saving in oversight calls against the panel (and against the V3 sibling rung)."""
    res = load("r6_w1_graded_window.json")
    rows = []
    for st in res["settings"]:
        for r in st["rows"]:
            p, w, s = r["panel"], r["window"], r["sibling_v3"]
            npn, nw, ns = p["n"], w["n"], s.get("n_levels", 1)
            be = (p["B"] - w["B"]) / (nw - npn) if nw > npn and p["B"] > w["B"] else None
            rows.append(dict(rho=st["rho"], rho_s=st["rho_s"], Delta=r["Delta"], panel_B=p["B"], panel_levels=npn,
                             window_B=w["B"], window_levels=nw, sibling_B=s["B"], sibling_levels=ns,
                             breakeven_G_window_vs_panel=be,
                             window_cheaper_than_sibling_in_levels=bool(nw <= ns)))
    save("r6_w1b_generation_cost.json", dict(rows=rows))
    return [(x["rho"], x["rho_s"], x["Delta"], x["panel_levels"], x["window_levels"], x["sibling_levels"],
             x["breakeven_G_window_vs_panel"]) for x in rows if x["rho"] != x["rho_s"]]


def w5():
    """Plug-in exponents at the public-data within/between-lineage tetrachoric medians of W4(B) (s = 8, G = 2):
    panel exponent 1/(1-rho_w), strict-success optimum E*(rho_b, rho_w), cross-generation bound 1/(1-rho_b).
    Illustrative only: fine-tune lineages on QA items stand in for copies and generations."""
    pub = load("r6_w4_public.json")["nested_test"]
    rows = []
    for b, r in pub.items():
        v = r["s8_G2"]
        rb, rw = v["median_rho_between"], v["median_rho_within"]
        Es, bo = E_star(rb, rw)
        eb = e_of_b(bo, rb, rw)
        rows.append(dict(benchmark=b, rho_between=rb, rho_within=rw, panel_exponent=1 / (1 - rw), E_star=Es,
                         cross_bound=1 / (1 - rb), b_opt=bo, width_exponent=bo / (eb - bo)))
    save("r6_w5_plugin.json", dict(rows=rows))
    return rows


# ----------------------------------------------------------------------- W2
def logM_het(dists, rs_list, rho, rs):
    """log P(all miss) for generations at distances dists with copies rs_list (quadrature)."""
    S = np.zeros(len(ZG))
    for d, r in zip(dists, rs_list):
        S += log_psi(float(GAME.q(d)), rho, rs, [r])[0]
    return float(logsumexp(LZ + S))


def w2():
    rng = np.random.default_rng(6)
    rows = []
    for rho, rs, dists, r in ((0.5, 0.75, (37.5, 75, 112.5, 150), 3), (0.25, 0.5, (50, 100, 150), 4),
                              (0.5, 0.75, (25, 50, 75, 100, 125, 150), 2), (0.5, 0.5, (75, 150), 6)):
        G = len(dists)
        th = norm.isf(GAME.q(np.array(dists, float)))[None, :, None]
        n = 4_000_000
        hits = 0
        for _ in range(n // 200_000):
            m = 200_000
            Z = rng.standard_normal(m)[:, None, None]
            V = rng.standard_normal((m, G, 1))
            E = rng.standard_normal((m, G, r))
            Y = np.sqrt(rho) * Z + np.sqrt(rs - rho) * V + np.sqrt(1 - rs) * E
            hits += int((Y >= th).all(axis=(1, 2)).sum())
        p = hits / n; se = np.sqrt(p * (1 - p) / n)
        quad = float(np.exp(logM_het(dists, [r] * G, rho, rs)))
        rows.append(dict(rho=rho, rho_s=rs, dists=list(dists), r=r, mc=p, se=se, quad=quad, z=(p - quad) / se))
    # full graded-window design simulated level by level: n levels at step h, window k, r copies, r1 for first k
    rho, rs, D, k, r, r1, n = 0.5, 0.75, 150.0, 4, 3, 40, 16
    h = D / k
    runs = 200_000
    ok = np.ones(runs, bool)
    for j in range(1, n + 1):
        if j <= k:
            dists, rr = [j * h], r1
        else:
            dists, rr = [i * h for i in range(1, k + 1)], r
        th = norm.isf(GAME.q(np.array(dists, float)))[None, :, None]
        G = len(dists)
        Z = rng.standard_normal(runs)[:, None, None]
        V = rng.standard_normal((runs, G, 1))
        E = rng.standard_normal((runs, G, rr))
        Y = np.sqrt(rho) * Z + np.sqrt(rs - rho) * V + np.sqrt(1 - rs) * E
        ok &= ~(Y >= th).all(axis=(1, 2))
    mc = ok.mean(); se = np.sqrt(mc * (1 - mc) / runs)
    lf = sum(np.log1p(-np.exp(logM_het([j * h], [r1], rho, rs))) for j in range(1, k + 1))
    lf += (n - k) * np.log1p(-np.exp(logM_het([i * h for i in range(1, k + 1)], [r] * k, rho, rs)))
    exact = float(np.exp(lf))
    design = dict(rho=rho, rho_s=rs, D=D, k=k, r=r, r1=r1, n=n, mc=float(mc), se=float(se), exact=exact,
                  z=float((mc - exact) / se))
    save("r6_w2_mc.json", dict(allmiss=rows, design=design))
    return rows, design


# ----------------------------------------------------------------------- W3
def w3():
    """Non-uniform copy profiles at the W1 optimum: minimise sum_i r_i (r_i = copies of the i-th nearest
    predecessor, continuous, log-interpolated on a fine r grid) subject to the all-miss probability being no larger
    than the uniform design's. Reports the saving in per-level instances (first segment unchanged)."""
    from scipy.interpolate import interp1d
    from scipy.optimize import minimize
    res = load("r6_w1_graded_window.json")
    out = []
    for s in res["settings"]:
        if s["rho"] == s["rho_s"]:
            continue
        rho, rs = s["rho"], s["rho_s"]
        for row in s["rows"]:
            if row["Delta"] not in (1600, 6400, 102400, 1638400):
                continue
            w = row["window"]
            k, D, r = w["k"], w["D"], w["r"]
            if k < 2 or r is None:
                continue
            h = D / k
            rgrid = np.geomspace(max(1.0, r / 20), r * 20, 241)
            lr = np.log(rgrid)
            tabs = [interp1d(lr, log_psi(float(GAME.q(i * h)), rho, rs, rgrid), axis=0, kind="cubic")
                    for i in range(1, k + 1)]

            def lm(x):                      # x = log r_i
                return float(logsumexp(LZ + sum(tabs[i](x[i]) for i in range(k))))

            x0 = np.full(k, np.log(r))
            target = lm(x0)
            cons = [dict(type="ineq", fun=lambda x: target - lm(x))]
            bnds = [(lr[0], lr[-1])] * k
            opt = minimize(lambda x: float(np.exp(x).sum()), x0, method="SLSQP", constraints=cons, bounds=bnds,
                           options=dict(maxiter=300, ftol=1e-10))
            prof = np.exp(opt.x)
            out.append(dict(rho=rho, rho_s=rs, Delta=row["Delta"], k=k, D=D, uniform_r=r,
                            uniform_instances=float(k * r), profile=prof.tolist(),
                            profile_instances=float(prof.sum()), saving=float(1 - prof.sum() / (k * r)),
                            logM_target=target, logM_profile=lm(opt.x), success=bool(opt.success)))
            print(out[-1], flush=True)
    save("r6_w3_profile.json", dict(rows=out, note="continuous copy profile (r_1 = nearest predecessor) minimising "
                                    "instances per level at equal or lower all-miss probability"))
    return out


# ----------------------------------------------------------------------- W4
def w4():
    from public_data_r6 import run
    out = run()
    save("r6_w4_public.json", out)
    return {b: {s: (v["median_ratio_pooled"], v["lineage_boot_ci"], v["sign_test_p"]) for s, v in r.items()}
            for b, r in out["benchmarks"].items()}


if __name__ == "__main__":
    which = sys.argv[1:] or ["W1", "W2", "W3", "W4"]
    log = {}
    for s in which:
        t0 = time.time()
        r = globals()[s.lower()]()
        log[s] = dict(secs=time.time() - t0)
        print(s, f"{time.time() - t0:.0f}s", json.dumps(r, default=float)[:4000], flush=True)
    path = os.path.join(OUT, "r6_run_log.json")
    old = load("r6_run_log.json") if os.path.exists(path) else {}
    old.update(log)
    save("r6_run_log.json", old)
