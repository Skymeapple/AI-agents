"""Exp 27 (revision 4): exponent-drift tests on the public one-recipe compute-optimal ladders of Porian et al.
(2024), seed-noise anchors from their seed study, and law-free compute multipliers of recipe changes.

Data (extracted by prep_porian_data.py from github.com/formll/resolving-scaling-law-discrepancies @0dc60d9):
  data/porian2024/ladders.csv   iso-FLOP minimum loss L*(C) at doubling budgets 1.25e16..2.56e19 FLOP, five
                                recipe settings x two datasets (RefinedWeb 'rw', OpenWebText2 'owt2')
  data/porian2024/seed_runs.csv 7 seeds x 6 model sizes x 2 datasets
Primary ladders: the four 'standard' FLOP-count, validation-loss settings per dataset (8 ladders, disjoint runs):
  long warmup + Kaplan cosine ("Counting last layer FLOPs"), short warmup ("Correcting warmup"),
  + Chinchilla cosine ("Cosine decay"), tuned AdamW + constant LR ("Optimizer tuning (no decay)").
The 'kaplan' FLOP-count/train-loss ladder re-uses the runs of the first with another accounting; secondary.

Per ladder (x = log10 C, u = x - mean, y = ln L*):
  M0: L = E + 10^(a - g u),  M1: L = E + 10^(a - g u - d u^2 / 2)   (local exponent g + d u; d < 0 = slowing)
  Global least squares by profiling over E (horizon.fit_ladder).  Tests of d = 0 that need neither E nor g:
  F test (sigma estimated, k-4 dof) and one-sided 'slowdown' test on d_hat, both calibrated by a parametric
  bootstrap under the fitted M0 with its own residual SD (B = 200).  Theorem-3 inflation phi at the M0 fit.
  Profile-F 95% interval for d.  Same with the two smallest budgets dropped.
Law-free compute multipliers: for recipes X and Y on one dataset, P_XY(C) = C / C' where L_Y(C') = L_X(C)
  (log-log interpolation of Y's ladder; no law, no E): the compute Y needs to match X at budget C.
"""
import csv, json, os, time
import numpy as np
from scipy.stats import f as fdist, chi2, norm
import horizon as H
from common import RES, ROOT

t0 = time.time()
LN10 = np.log(10)
B = 200
PRIMARY = [("base", "long", "kaplan", "standard", "val"), ("base", "short", "kaplan", "standard", "val"),
           ("base", "short", "chinchilla", "standard", "val"), ("tuned", "short", "const", "standard", "val")]
NAMES = {PRIMARY[0]: "long warmup", PRIMARY[1]: "short warmup", PRIMARY[2]: "short warmup + Chinchilla cosine",
         PRIMARY[3]: "tuned AdamW, constant LR", ("base", "long", "kaplan", "kaplan", "train"): "Kaplan accounting (train loss)"}


def load_ladders():
    lad = {}
    for r in csv.DictReader(open(f"{ROOT}/data/porian2024/ladders.csv")):
        key = (r["dataset"], r["hparams"], r["warmup"], r["decay"], r["param_count"], r["val"])
        lad.setdefault(key, []).append((float(r["flops"]), float(r["loss_star"]), float(r["loss_star_std"]), float(r["n_star"])))
    out = {}
    for k, v in lad.items():
        v = np.array(sorted(v))
        ok = np.isfinite(v[:, 1]) & (v[:, 2] < 0.05)   # drops the one budget whose iso-FLOP minimum is unresolved
        out[k] = dict(C=v[ok, 0], L=v[ok, 1], sd_rep=v[ok, 2], N=v[ok, 3], dropped=int((~ok).sum()))
    return out


def phi_at(p, u):
    E, a, g = p[:3]
    R = 10 ** (a - g * u); L = E + R; rho = R / L
    J = np.column_stack([1 / L, LN10 * rho, -LN10 * rho * u, -0.5 * LN10 * rho * u ** 2])
    vf = np.linalg.inv(J.T @ J)[-1, -1]; vk = np.linalg.inv(J[:, 1:].T @ J[:, 1:])[-1, -1]
    return float(np.sqrt(vf / vk)), float(np.sqrt(vf)), float(np.sqrt(vk))


def analyse(x, y, seed, B=B, profile=True):
    rng = np.random.default_rng(seed)
    n = len(x); u = x - x.mean()
    f0, f1 = H.fit_ladder(u, y, None, False), H.fit_ladder(u, y, None, True)
    rss0, rss1 = 2 * f0.cost, 2 * f1.cost
    s0, s1 = np.sqrt(rss0 / (n - 3)), np.sqrt(rss1 / (n - 4))
    F = (rss0 - rss1) / (rss1 / (n - 4))
    mu0 = H.ladder_model(f0.x, u, False)
    Fb, db = [], []
    for _ in range(B):
        yb = mu0 + s0 * rng.standard_normal(n)
        a0, a1 = H.fit_ladder(u, yb, None, False), H.fit_ladder(u, yb, None, True)
        Fb.append((2 * a0.cost - 2 * a1.cost) / (2 * a1.cost / (n - 4))); db.append(a1.x[3])
    Fb, db = np.array(Fb), np.array(db)
    phi, sd_free, sd_known = phi_at(f0.x, u)
    r = dict(n=n, E_M0=float(f0.x[0]), gamma_M0=float(f0.x[2]), E_M1=float(f1.x[0]), gamma_M1=float(f1.x[2]),
             d_hat=float(f1.x[3]), resid_sd_M0=float(s0), resid_sd_M1=float(s1), F=float(F),
             p_F_table=float(fdist.sf(F, 1, n - 4)), p_F_boot=float((1 + np.sum(Fb >= F)) / (B + 1)),
             p_slowdown_boot=float((1 + np.sum(db <= f1.x[3])) / (B + 1)),
             null_d_hat_median=float(np.median(db)), null_d_hat_frac_neg=float(np.mean(db < 0)),
             null_d_hat_q05_q95=[float(np.quantile(db, 0.05)), float(np.quantile(db, 0.95))],
             phi=phi, sd_d_Efree=float(s0 * sd_free), sd_d_Eknown=float(s0 * sd_known),
             rho_range=[float(1 - f0.x[0] / np.exp(y).max()), float(1 - f0.x[0] / np.exp(y).min())])
    if profile:
        crit = fdist.ppf(0.95, 1, n - 4)
        grid = np.linspace(-0.15, 0.15, 61)
        prof = np.array([(2 * H.fit_ladder(u, y, None, True, d_fixed=dg).cost - rss1) / (rss1 / (n - 4)) for dg in grid])
        inside = grid[prof <= crit]
        r["d_ci95_profileF"] = [float(inside.min()), float(inside.max())] if inside.size else [np.nan, np.nan]
        r["d_ci_hits_grid_edge"] = bool(inside.size and (inside.min() <= grid[0] + 1e-12 or inside.max() >= grid[-1] - 1e-12))
    return r


def vstats(C, L, s, step=3):
    out = []
    for i in range(len(C) - 3 * step):
        idx = [i, i + step, i + 2 * step, i + 3 * step]
        if not np.allclose(np.diff(np.log2(C[idx])), step):
            continue
        Li = L[idx]; g = -np.diff(Li)
        if np.any(g <= 0):
            continue
        V = np.log(g[0]) + np.log(g[2]) - 2 * np.log(g[1])
        dV = np.array([1 / g[0], -1 / g[0] - 2 / g[1], 2 / g[1] + 1 / g[2], -1 / g[2]])
        out.append(dict(C0=float(C[idx[0]]), V=float(V), z=float(V / (s * np.sqrt(np.sum((Li * dV) ** 2))))))
    return out


def multiplier(Cx, Lx, Cy, Ly):
    """P(C) = C / C' with L_Y(C') = L_X(C), log-log interpolation inside Y's range (Y's ladder is monotone)."""
    lx, ly = np.log(Lx), np.log(Ly); res = []
    order = np.argsort(ly)  # increasing loss = decreasing compute
    for c, l in zip(Cx, lx):
        if ly.min() <= l <= ly.max():
            lc = np.interp(l, ly[order], np.log(Cy)[order])
            res.append((float(c), float(c / np.exp(lc))))
    return res


def task(args):
    key, x, y, seed = args
    r = dict(all=analyse(x, y, seed))
    if len(x) >= 8:
        r["drop2"] = analyse(x[2:], y[2:], seed + 1, profile=False)
    return key, r


if __name__ == "__main__":
    from multiprocessing import Pool
    res = dict(seed={}, ladders={}, multipliers={})
    # ---------------- (a) seed noise ----------------
    grp = {}
    for r in csv.DictReader(open(f"{ROOT}/data/porian2024/seed_runs.csv")):
        grp.setdefault((r["dataset"], int(r["width"]), int(r["depth"]), int(r["max_step"])), []).append(float(r["final_val_loss"]))
    print("(a) seed-to-seed SD of ln(final validation loss), 7 seeds per size")
    for k, v in sorted(grp.items(), key=lambda t: (t[0][0], t[0][1])):
        l = np.log(v); n = len(l); s = float(np.std(l, ddof=1))
        lo, hi = s * np.sqrt((n - 1) / chi2.ppf(0.975, n - 1)), s * np.sqrt((n - 1) / chi2.ppf(0.025, n - 1))
        res["seed"][f"{k[0]}:w{k[1]}:d{k[2]}"] = dict(n=n, mean_loss=float(np.mean(v)), sd_log=s, ci95=[float(lo), float(hi)],
                                                     approx_nonembedding_params=12 * k[1] ** 2 * k[2], steps=k[3])
        print(f"  {k[0]:5s} width {k[1]:4d} depth {k[2]:3d} (~{12*k[1]**2*k[2]/1e6:5.1f}M non-emb) steps {k[3]:6d} "
              f"mean L {np.mean(v):.4f}  sd(ln L) {s:.2e}  95% CI [{lo:.1e}, {hi:.1e}]")
    # ---------------- (b) drift tests ----------------
    lad = load_ladders()
    tasks = [(k, np.log10(v["C"]), np.log(v["L"]), 2700 + i) for i, (k, v) in enumerate(sorted(lad.items()))]
    with Pool(4) as pool:
        out = pool.map(task, tasks, chunksize=1)
    print("(b) exponent-drift tests (E-free, gamma-free); d = change of the local exponent per decade")
    for key, r in out:
        v = lad[key]; name = ":".join(key)
        r.update(n_rungs=len(v["C"]), dropped=v["dropped"], C_range=[float(v["C"][0]), float(v["C"][-1])],
                 median_reported_sd=float(np.median(v["sd_rep"])), primary=key[1:] in PRIMARY,
                 label=NAMES.get(key[1:], ""), V_ratio8=vstats(v["C"], v["L"], r["all"]["resid_sd_M0"]))
        res["ladders"][name] = r
        a = r["all"]; b = r.get("drop2", {})
        print(f"  {key[0]:4s} {r['label']:34s} k={a['n']:2d} gamma0={a['gamma_M0']:.3f} E0={a['E_M0']:.2f} sdM0={a['resid_sd_M0']:.1e} "
              f"(rep sd {r['median_reported_sd']:.1e}) | d={a['d_hat']:+.4f} CI[{a['d_ci95_profileF'][0]:+.3f},{a['d_ci95_profileF'][1]:+.3f}]"
              f"{'*' if a['d_ci_hits_grid_edge'] else ''} pF={a['p_F_table']:.2f} pFboot={a['p_F_boot']:.2f} p_slow_boot={a['p_slowdown_boot']:.2f} "
              f"null d med {a['null_d_hat_median']:+.4f} P(null d<0) {a['null_d_hat_frac_neg']:.2f} phi={a['phi']:.1f} "
              f"sd(d) E free {a['sd_d_Efree']:.3f} vs E known {a['sd_d_Eknown']:.4f}"
              + (f" | drop2 d={b['d_hat']:+.4f} p_slow_boot={b['p_slowdown_boot']:.2f} pFboot={b['p_F_boot']:.2f}" if b else ""))
        for vv in r["V_ratio8"]:
            print(f"        V(C0={vv['C0']:.2e}, ratio 8) = {vv['V']:+.3f}  z = {vv['z']:+.2f}")
    prim = [r for r in res["ladders"].values() if r["primary"]]
    for tag in ["all", "drop2"]:
        ps = np.array([r[tag]["p_slowdown_boot"] for r in prim]); pf = np.array([r[tag]["p_F_boot"] for r in prim])
        fs = float(chi2.sf(-2 * np.sum(np.log(ps)), 2 * len(ps))); ff = float(chi2.sf(-2 * np.sum(np.log(pf)), 2 * len(pf)))
        nneg = int(sum(r[tag]["d_hat"] < 0 for r in prim))
        res[f"pooled_{tag}"] = dict(n_ladders=len(prim), n_dhat_negative=nneg, fisher_p_slowdown=fs, fisher_p_F=ff,
                                    mean_null_frac_neg=float(np.mean([r[tag]["null_d_hat_frac_neg"] for r in prim])))
        print(f"  pooled ({tag}, {len(prim)} primary ladders): d_hat<0 in {nneg}; mean null P(d_hat<0) "
              f"{res[f'pooled_{tag}']['mean_null_frac_neg']:.2f}; Fisher-combined p (one-sided slowdown) {fs:.3f}; (F) {ff:.3f}")
    # ---------------- (c) law-free compute multipliers ----------------
    print("(c) law-free compute multipliers P(C): compute the reference recipe needs to match the improved recipe at C")
    pairs = [(PRIMARY[1], PRIMARY[0], "short vs long warmup"), (PRIMARY[2], PRIMARY[1], "Chinchilla vs Kaplan cosine"),
             (PRIMARY[3], PRIMARY[2], "tuned const-LR vs Chinchilla cosine"), (PRIMARY[3], PRIMARY[0], "tuned const-LR vs long warmup")]
    for ds in ["rw", "owt2"]:
        for X, Y, nm in pairs:
            lx, ly = lad[(ds,) + X], lad[(ds,) + Y]
            m = multiplier(lx["C"], lx["L"], ly["C"], ly["L"])
            if len(m) < 3:
                continue
            C_, P_ = np.array(m).T
            slope = float(np.polyfit(np.log10(C_), np.log10(P_), 1)[0])
            res["multipliers"][f"{ds}:{nm}"] = dict(C=C_.tolist(), P=P_.tolist(), slope_log10P_per_decade=slope)
            print(f"  {ds:4s} {nm:38s} " + " ".join(f"{c:.1e}:{p:.2f}" for c, p in m) + f"  | slope {slope:+.3f} log10(P)/decade")
    json.dump(res, open(f"{RES}/exp27_public_ladders.json", "w"), indent=2)

    # ---------------- figure ----------------
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    fig, ax = plt.subplots(1, 3, figsize=(15, 4.2))
    cols = {PRIMARY[0]: "#9aa5b1", PRIMARY[1]: "#6b7b8c", PRIMARY[2]: "#c0504d", PRIMARY[3]: "#1f6fb2"}
    for key, v in lad.items():
        if key[1:] not in PRIMARY:
            continue
        ls = "-" if key[0] == "rw" else "--"
        g = -np.diff(v["L"]); C = v["C"]
        if not np.allclose(np.diff(np.log2(C)), 1.0):
            C, g = C[1:], g[1:]  # the long-warmup ladders lack the first budget
        loc = -np.log2(g[1:] / g[:-1]); xm = np.sqrt(C[1:-1] * C[2:])
        ax[0].plot(xm, loc, ls, marker="o", ms=3, color=cols[key[1:]], label=f"{key[0]} {NAMES[key[1:]]}")
        a = res["ladders"][":".join(key)]["all"]; xx = np.log10(v["C"]); xs = np.linspace(xx.min(), xx.max(), 50)
        ax[1].plot(10 ** xs, a["gamma_M1"] + a["d_hat"] * (xs - xx.mean()), ls, color=cols[key[1:]])
    ax[0].axhline(0, color="k", lw=0.5); ax[0].set_xscale("log"); ax[0].set_xlabel("training compute C (FLOP)")
    ax[0].set_ylabel(r"E-free gap exponent $-\log_2(g_{i+1}/g_i)$"); ax[0].legend(fontsize=6); ax[0].set_title("Adjacent-doubling gap exponents")
    ax[1].set_xscale("log"); ax[1].set_xlabel("training compute C (FLOP)"); ax[1].set_ylabel("fitted local exponent (M1)")
    ax[1].set_title("M1 fits (global LS, E free)")
    for k_, m in res["multipliers"].items():
        ax[2].plot(m["C"], m["P"], "-" if k_.startswith("rw") else "--", marker=".", label=k_)
    ax[2].axhline(1, color="k", lw=0.5); ax[2].set_xscale("log"); ax[2].set_yscale("log"); ax[2].legend(fontsize=6)
    ax[2].set_xlabel("training compute C (FLOP)"); ax[2].set_ylabel("law-free compute multiplier P(C)")
    ax[2].set_title("Recipe changes as compute multipliers")
    plt.tight_layout(); plt.savefig(f"{RES}/fig12_public_ladders.png", dpi=130)
    print("done", f"{time.time()-t0:.0f}s")
