"""Exp 27 (revision 4): E-free and gamma-free exponent-drift tests on the public one-recipe compute-optimal
ladders of Porian et al. (2024), and the seed-noise anchor from their seed study.

Data: data/porian2024/ladders.csv (iso-FLOP minimum loss L*(C) at 12 doubling budgets 1.25e16..2.56e19 FLOP
for 5 recipes x 2 datasets) and data/porian2024/seed_runs.csv (7 seeds x 6 sizes x 2 datasets).

Models for a ladder (x = log10 C, xb = mean x, y = ln L*):
  M0: L = E + 10^(a - g (x-xb))                         (saturating power law; E, a, g free)
  M1: L = E + 10^(a - g (x-xb) - d/2 (x-xb)^2)          (local exponent g + d (x-xb); d < 0 = exponent falls)
M0 contains every E, every exponent and every constant compute penalty, so the M1-vs-M0 test is E-free and
gamma-free; with 4 geometric rungs it reduces to the V statistic of Prop. 5.  With k >= 5 rungs the per-rung
noise is estimated from the residuals (F test, k-4 dof); the F p-value is also calibrated by a parametric
bootstrap under the fitted M0.
"""
import csv, json, os, time
import numpy as np
from scipy.optimize import least_squares
from scipy.stats import f as fdist, chi2, norm
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE); RES = os.path.join(ROOT, "results")
t0 = time.time()
rng = np.random.default_rng(27)


def model(p, x, xb, drift):
    E, a, g = p[0], p[1], p[2]
    d = p[3] if drift else 0.0
    return np.log(E + 10 ** (a - g * (x - xb) - 0.5 * d * (x - xb) ** 2))


def fit(x, y, drift, d_fixed=None, starts=None):
    xb = x.mean(); Lmin = np.exp(y).min()
    best = None
    E0s = [0.0, 0.3 * Lmin, 0.5 * Lmin, 0.7 * Lmin, 0.85 * Lmin]
    for E0 in E0s:
        R0 = np.exp(y) - E0
        a0 = float(np.interp(xb, x, np.log10(R0)))
        g0 = float(-np.polyfit(x, np.log10(R0), 1)[0])
        p0 = [E0, a0, max(g0, 0.01)]
        if drift and d_fixed is None:
            p0 = p0 + [0.0]
        lo = [0.0, -5, -2] + ([-3] if (drift and d_fixed is None) else [])
        hi = [Lmin * (1 - 1e-9), 5, 5] + ([3] if (drift and d_fixed is None) else [])
        p0 = np.clip(p0, np.array(lo) + 1e-9, np.array(hi) - 1e-9)
        if d_fixed is None:
            fun = lambda p: model(p, x, xb, drift) - y
        else:
            fun = lambda p: model(list(p) + [d_fixed], x, xb, True) - y
        try:
            r = least_squares(fun, p0, bounds=(lo, hi), x_scale="jac", xtol=1e-14, ftol=1e-14, gtol=1e-14)
        except ValueError:
            continue
        if best is None or r.cost < best.cost:
            best = r
    return best


def load_ladders():
    rows = list(csv.DictReader(open(f"{ROOT}/data/porian2024/ladders.csv")))
    lad = {}
    for r in rows:
        key = (r["dataset"], r["hparams"], r["warmup"], r["decay"], r["param_count"], r["val"])
        lad.setdefault(key, []).append((float(r["flops"]), float(r["loss_star"]), float(r["loss_star_std"])))
    out = {}
    for k, v in lad.items():
        v = np.array(sorted(v))
        ok = np.isfinite(v[:, 1]) & (v[:, 2] < 0.05)   # drops the one rung whose iso-FLOP minimum is unresolved
        out[k] = dict(C=v[ok, 0], L=v[ok, 1], sd_rep=v[ok, 2], dropped=int((~ok).sum()))
    return out


def analyse(x, y, B=400):
    n = len(x)
    f0, f1 = fit(x, y, False), fit(x, y, True)
    rss0, rss1 = 2 * f0.cost, 2 * f1.cost
    s0, s1 = np.sqrt(rss0 / (n - 3)), np.sqrt(rss1 / (n - 4))
    F = (rss0 - rss1) / (rss1 / (n - 4))
    p_F = float(fdist.sf(F, 1, n - 4))
    # parametric bootstrap of F under fitted M0 with its own residual SD
    xb = x.mean(); mu0 = model(f0.x, x, xb, False)
    Fb = []
    for _ in range(B):
        yb = mu0 + s0 * rng.standard_normal(n)
        a0, a1 = fit(x, yb, False), fit(x, yb, True)
        r0, r1 = 2 * a0.cost, 2 * a1.cost
        Fb.append((r0 - r1) / (r1 / (n - 4)))
    p_boot = float((1 + np.sum(np.array(Fb) >= F)) / (B + 1))
    # profile-F 95% CI for d
    crit = fdist.ppf(0.95, 1, n - 4)
    grid = np.linspace(f1.x[3] - 0.25, f1.x[3] + 0.25, 501)
    prof = []
    for dg in grid:
        r = fit(x, y, True, d_fixed=dg)
        prof.append((2 * r.cost - rss1) / (rss1 / (n - 4)))
    prof = np.array(prof); inside = grid[prof <= crit]
    ci = [float(inside.min()), float(inside.max())] if inside.size else [np.nan, np.nan]
    ci_open = bool(inside.size and (inside.min() <= grid[0] + 1e-12 or inside.max() >= grid[-1] - 1e-12))
    # local information: correlation of (E, d) and variance inflation of d from leaving E free
    J = f1.jac; covn = np.linalg.inv(J.T @ J)
    corr_Ed = float(covn[0, 3] / np.sqrt(covn[0, 0] * covn[3, 3]))
    Jn = J[:, 1:]; var_d_Eknown = np.linalg.inv(Jn.T @ Jn)[2, 2]
    infl = float(np.sqrt(covn[3, 3] / var_d_Eknown))
    se_d = float(s1 * np.sqrt(covn[3, 3]))
    return dict(n=n, E0=float(f0.x[0]), gamma0=float(f0.x[2]), E1=float(f1.x[0]), gamma1=float(f1.x[2]),
                d_hat=float(f1.x[3]), d_ci95_profileF=ci, d_ci_hits_grid_edge=ci_open, se_d=se_d,
                resid_sd_M0=float(s0), resid_sd_M1=float(s1), F=float(F), p_F=p_F, p_boot=p_boot,
                corr_E_d=corr_Ed, sd_inflation_d_from_free_E=infl)


def vstats(C, L, step=3):
    """V on every 4-rung sub-ladder with ratio 2^step (geometric), and its delta-method SD per unit sigma."""
    out = []
    for i in range(len(C) - 3 * step):
        idx = [i, i + step, i + 2 * step, i + 3 * step]
        if not np.allclose(np.diff(np.log(C[idx])), np.log(2) * step, rtol=1e-6):
            continue
        Li = L[idx]; g = -np.diff(Li)
        if np.any(g <= 0):
            out.append(dict(C0=float(C[idx[0]]), V=None, note="non-positive gap")); continue
        V = np.log(g[0]) + np.log(g[2]) - 2 * np.log(g[1])
        dV = np.array([1 / g[0], -1 / g[0] - 2 / g[1], 2 / g[1] + 1 / g[2], -1 / g[2]])
        out.append(dict(C0=float(C[idx[0]]), V=float(V), sdV_per_sigma=float(np.sqrt(np.sum((Li * dV) ** 2)))))
    return out


if __name__ == "__main__":
    res = dict(seed={}, ladders={})
    # ---------------- (a) seed noise ----------------
    sr = list(csv.DictReader(open(f"{ROOT}/data/porian2024/seed_runs.csv")))
    grp = {}
    for r in sr:
        grp.setdefault((r["dataset"], int(r["width"]), int(r["depth"]), int(r["max_step"])), []).append(float(r["final_val_loss"]))
    print("(a) seed-to-seed SD of ln(final val loss), 7 seeds each")
    for k, v in sorted(grp.items(), key=lambda t: (t[0][0], t[0][1])):
        l = np.log(v); n = len(l); s = float(np.std(l, ddof=1))
        lo, hi = s * np.sqrt((n - 1) / chi2.ppf(0.975, n - 1)), s * np.sqrt((n - 1) / chi2.ppf(0.025, n - 1))
        nonemb = 12 * k[1] ** 2 * k[2]
        res["seed"][f"{k[0]}:w{k[1]}:d{k[2]}"] = dict(n=n, mean_loss=float(np.mean(v)), sd_log=s, ci95=[float(lo), float(hi)],
                                                     approx_nonembedding_params=nonemb, steps=k[3])
        print(f"  {k[0]:5s} width {k[1]:4d} depth {k[2]:3d} (~{nonemb/1e6:5.1f}M non-emb) steps {k[3]:6d} "
              f"mean L {np.mean(v):.4f}  sd(ln L) {s:.2e}  95% CI [{lo:.1e}, {hi:.1e}]")
    # ---------------- (b) ladders ----------------
    lad = load_ladders()
    print("(b) ladders: M0 vs M1 (exponent drift d per decade), E-free and gamma-free")
    for key, v in lad.items():
        name = ":".join(key)
        x, y = np.log10(v["C"]), np.log(v["L"])
        entry = dict(n_rungs=len(x), dropped=v["dropped"], C_range=[float(v["C"][0]), float(v["C"][-1])],
                     median_reported_sd=float(np.median(v["sd_rep"])))
        entry["all"] = analyse(x, y)
        entry["drop2"] = analyse(x[2:], y[2:])
        entry["V_ratio8"] = vstats(v["C"], v["L"], 3)
        res["ladders"][name] = entry
        a, b = entry["all"], entry["drop2"]
        print(f"  {name:40s} n={a['n']:2d} E0={a['E0']:.2f} g0={a['gamma0']:.3f} | d={a['d_hat']:+.4f} "
              f"CI[{a['d_ci95_profileF'][0]:+.3f},{a['d_ci95_profileF'][1]:+.3f}] F={a['F']:.2f} pF={a['p_F']:.2f} "
              f"pboot={a['p_boot']:.2f} sdM1={a['resid_sd_M1']:.1e} corr(E,d)={a['corr_E_d']:+.3f} infl={a['sd_inflation_d_from_free_E']:.1f}"
              f" | drop2: d={b['d_hat']:+.4f} CI[{b['d_ci95_profileF'][0]:+.3f},{b['d_ci95_profileF'][1]:+.3f}] pboot={b['p_boot']:.2f}"
              f" [{time.time()-t0:.0f}s]", flush=True)
        for vv in entry["V_ratio8"]:
            if vv.get("V") is not None:
                print(f"      V(C0={vv['C0']:.2e}) = {vv['V']:+.3f}; z at sigma=sdM1: {vv['V']/(vv['sdV_per_sigma']*a['resid_sd_M1']):+.2f}")
    json.dump(res, open(f"{RES}/exp27_public_ladders.json", "w"), indent=2)

    # ---------------- figure ----------------
    fig, ax = plt.subplots(1, 2, figsize=(11, 4.2))
    cols = {"base:long:kaplan": "#9aa5b1", "base:short:kaplan": "#6b7b8c", "base:short:chinchilla": "#c0504d", "tuned:short:const": "#1f6fb2"}
    for key, v in lad.items():
        if key[4] != "standard":
            continue
        rk = ":".join(key[1:4]); ls = "-" if key[0] == "rw" else "--"
        g = -np.diff(v["L"]); C = v["C"]
        ok = np.all(np.isclose(np.diff(np.log2(C)), 1.0))
        if not ok:
            continue
        loc = -np.log2(g[1:] / g[:-1])
        xm = np.sqrt(C[1:-1] * C[2:])
        ax[0].plot(xm, loc, ls, marker="o", ms=3, color=cols[rk], label=f"{key[0]} {rk}")
        a = res["ladders"][":".join(key)]["all"]
        xx = np.log10(C); xb = xx.mean(); xs = np.linspace(xx.min(), xx.max(), 100)
        ax[1].plot(10 ** xs, a["gamma1"] + a["d_hat"] * (xs - xb), ls, color=cols[rk])
    ax[0].axhline(0, color="k", lw=0.5); ax[0].set_xscale("log"); ax[0].set_xlabel("training compute C (FLOP)")
    ax[0].set_ylabel(r"E-free local exponent $-\log_2(g_{i+1}/g_i)$"); ax[0].legend(fontsize=7)
    ax[0].set_title("Gap-ratio exponents, adjacent doublings")
    ax[1].set_xscale("log"); ax[1].set_xlabel("training compute C (FLOP)"); ax[1].set_ylabel("fitted local exponent (M1)")
    ax[1].set_title("M1 fits: exponent g + d (log10 C - mean)")
    plt.tight_layout(); plt.savefig(f"{RES}/fig12_public_ladders.png", dpi=130)
    print("done", f"{time.time()-t0:.0f}s")
