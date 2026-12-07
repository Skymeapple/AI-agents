"""Summarise 18_refit_bootstrap.py (results/refit_boot_draws.csv) and add point estimates of the location error
delta(b) per target band for a fixed training window (is the 1-4 h departure a step or a persistent slope change?).
Output: results/refit_boot_summary.txt, results/location_error_bands.csv
"""
import numpy as np
import pandas as pd
from common import *
import fastnp

import glob
D = pd.concat([pd.read_csv(f) for f in sorted(glob.glob(f"{RES}/refit_boot_draws*.csv"))], ignore_index=True)
D = D.drop_duplicates(["draw", "alias", "cut", "exclSWAA", "band", "nn"])
B = D.draw.nunique() - 1
L = [f"Full family-cluster bootstrap with refitting of every training model: {B} resamples of the 79 families "
     f"(shared by all agents) + original data (draw 0). 95% percentile intervals. Errors are mean over agents of (pred - obs)."]
for key in ["npmle1", "logis1", "G2", "G4", "beta2", "beta4", "hom2", "hom4"]:
    ref = "obs1" if key.endswith("1") else "obs" + key[-1]
    D["e_" + key] = D[key] - D[ref]
D["mid"] = (D.obs1 > 0.05) & (D.obs1 < 0.95)
for (C, ex, band, nn), g in D.groupby(["cut", "exclSWAA", "band", "nn"]):
    per = g.groupby("draw").agg(**{k: ("e_" + k, "mean") for k in ["npmle1", "logis1", "G2", "G4", "beta2", "beta4", "hom2", "hom4"]},
                                kwin=("k_win", "median"), obs1=("obs1", "mean"), obs4=("obs4", "mean"),
                                ntask=("ntask", "median"))
    dmed = g[g.mid].groupby("draw").delta.median()
    o = per.loc[0]
    bs = per.loc[per.index > 0]
    def ci(col, src=bs):
        q = np.nanquantile(src[col] if isinstance(src, pd.DataFrame) else src, [0.025, 0.975])
        return f"[{q[0]:+.3f}, {q[1]:+.3f}]"
    tgt = f"[{C/60:.0f} h, {4*C/60:.0f} h)" if band == "[C,4C)" else f">= {C/60:.0f} h"
    lab = f"train T < {C/60:.0f} h{' (SWAA excluded)' if ex else ''}, target {tgt}{', never-solved targets removed*' if nn else ''}"
    L.append(f"\n{lab}: target tasks (orig) {o.ntask:.0f}, mean obs pass@1 {o.obs1:.3f}, mean obs pass^4 {o.obs4:.3f}, "
             f"median window k {o.kwin:.2f} {ci('kwin')}")
    L.append(f"   pass@1 forecast error  NPMLE {o.npmle1:+.3f} {ci('npmle1')} | METR logistic {o.logis1:+.3f} {ci('logis1')}")
    L.append(f"   given observed pass@1: pass^2 error  G-transfer {o.G2:+.3f} {ci('G2')} | beta(H_train) {o.beta2:+.3f} {ci('beta2')} | homogeneous {o.hom2:+.3f} {ci('hom2')}")
    L.append(f"                          pass^4 error  G-transfer {o.G4:+.3f} {ci('G4')} | beta(H_train) {o.beta4:+.3f} {ci('beta4')} | homogeneous {o.hom4:+.3f} {ci('hom4')}")
    g0 = g[g.draw == 0]
    L.append(f"   per-agent MAE (orig): pass@1 NPMLE {np.mean(np.abs(g0.e_npmle1)):.3f}; pass^2 G {np.nanmean(np.abs(g0.e_G2)):.3f}, "
             f"beta {np.nanmean(np.abs(g0.e_beta2)):.3f}; pass^4 G {np.nanmean(np.abs(g0.e_G4)):.3f}, beta {np.nanmean(np.abs(g0.e_beta4)):.3f}, "
             f"homog {np.nanmean(np.abs(g0.e_hom4)):.3f}")
    if len(dmed) > 1:
        L.append(f"   location error delta (median over agents with 0.05<pass@1<0.95): {dmed.loc[0]:+.2f} "
                 f"[{np.nanquantile(dmed.loc[dmed.index > 0], 0.025):+.2f}, {np.nanquantile(dmed.loc[dmed.index > 0], 0.975):+.2f}]")

# ---- location error by band for a fixed training window (point estimates)
d = load_runs()
rows = []
for a in sorted(d.alias.unique()):
    tt = task_table(d[d.alias == a])
    n, s, T = tt.n.values.astype(float), tt.s.values.astype(float), tt["T"].values.astype(float)
    sw = (tt.source == "SWAA").values
    for ex in (False, True):
        tr = (T < 60) & ~(sw & ex)
        f = fastnp.fit_k(n[tr], s[tr], T[tr])
        for lo, hi in ((60, 240), (240, 960), (960, 1e9)):
            te = (T >= lo) & (T < hi)
            obs = float(np.mean(s[te] / n[te]))
            eta = f["k"] * np.log(T[te] / T_REF)
            dl = fastnp.shift_to_match(f["pi"], eta, obs) if 0 < obs < 1 else np.nan
            rows.append(dict(alias=a, exclSWAA=ex, band=f"[{lo/60:.0f}h,{hi/60:.0f}h)" if hi < 1e8 else ">=16h",
                             ntask=int(te.sum()), obs1=obs, k_win=f["k"], delta=dl,
                             mean_logT=float(np.mean(np.log(T[te] / 60)))))
R = pd.DataFrame(rows)
R.to_csv(f"{RES}/location_error_bands.csv", index=False)
L.append("\nLocation error delta by target band, training on T < 1 h (point estimates; agents with 0.05 < pass@1 < 0.95 "
         "in BOTH [1h,4h) and [4h,16h)).  If the departure were a one-off step, delta would be equal across bands;"
         " if the slope stays steeper, delta grows with log T.")
for ex, g in R.groupby("exclSWAA"):
    w = g.pivot(index="alias", columns="band", values="delta")
    ob = g.pivot(index="alias", columns="band", values="obs1")
    ok = ob["[1h,4h)"].between(0.05, 0.95) & ob["[4h,16h)"].between(0.05, 0.95)
    w = w[ok]
    mlt = g.groupby("band").mean_logT.mean()
    slope = (w["[4h,16h)"] - w["[1h,4h)"]) / (mlt["[4h,16h)"] - mlt["[1h,4h)"])
    L.append(f"  SWAA {'excluded' if ex else 'included'} in training: {int(ok.sum())} agents; median delta [1h,4h) "
             f"{w['[1h,4h)'].median():+.2f}, [4h,16h) {w['[4h,16h)'].median():+.2f}; extra local slope between the two bands "
             f"(median) {slope.median():+.2f}, positive for {int((slope > 0).sum())}/{len(slope)}; median window k "
             f"{g.groupby('alias').k_win.first()[ok].median():.2f}")
open(f"{RES}/refit_boot_summary.txt", "w").write("\n".join(L) + "\n")
print("\n".join(L))

# ---- figure: (a) pass@1 forecast vs observed, (b) pass^4 given observed pass@1, (c) design RMSE
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
g0 = D[(D.draw == 0) & (D.cut == 60.0) & (~D.exclSWAA) & (~D.nn) & (D.band == ">=C")]
g4 = D[(D.draw == 0) & (D.cut == 240.0) & (~D.nn) & (D.band == ">=C")]
fig, ax = plt.subplots(1, 3, figsize=(15, 4.6))
for g, c, lab in ((g0, "#c0392b", "train < 1 h, targets >= 1 h"), (g4, "#2471a3", "train < 4 h, targets >= 4 h")):
    ax[0].scatter(g.obs1, g.npmle1, c=c, s=28, label=lab)
    ax[1].scatter(g.obs4, g.G4, c=c, s=28, marker="o", label=lab + " (frailty-law transfer)")
    ax[1].scatter(g.obs4, g.hom4, c=c, s=28, marker="x", alpha=0.6, label=lab + " (homogeneous)")
for a_ in ax[:2]:
    a_.plot([0, 1], [0, 1], "k--", lw=0.8)
    a_.set_xlim(-0.02, 0.85); a_.set_ylim(-0.02, 0.85)
ax[0].set_xlabel("observed pass@1 on longer tasks"); ax[0].set_ylabel("NPMLE forecast from shorter tasks")
ax[0].set_title("(a) location: pass@1 does not extrapolate")
ax[1].set_xlabel("observed pass^4"); ax[1].set_ylabel("predicted pass^4 given observed pass@1")
ax[1].set_title("(b) shape: replicate structure transfers")
ax[0].legend(fontsize=7, loc="upper left"); ax[1].legend(fontsize=6, loc="upper left")
Dd = pd.read_csv(f"{RES}/design_repl.csv")
Dd = Dd[Dd.repl]  # round 4: new long tasks sampled with replacement (23_design_repl.py)
for est, tru, lab, st in (("A_beta_p4all", "T_p4all", "pass^4, 1 run x R tasks + beta(H) transfer", "-o"),
                          ("B_p4all", "T_p4all", "pass^4, 4 runs x R/4 tasks", "--o"),
                          ("A_beta_p4any", "T_p4any", "pass@4, 1 run x R tasks + beta(H) transfer", "-s"),
                          ("B_p4any", "T_p4any", "pass@4, 4 runs x R/4 tasks", "--s")):
    r = Dd.assign(e2=(Dd[est] - Dd[tru]) ** 2).groupby(["R", "alias"]).e2.mean().pow(0.5).groupby("R").mean()
    ax[2].plot(r.index, r.values, st, label=lab)
ax[2].set_xlabel("budget R (new runs on tasks >= 4 h, tasks drawn with replacement)"); ax[2].set_ylabel("RMSE (mean over 12 agents)")
ax[2].set_title("(c) design: spend long-task runs on new tasks"); ax[2].legend(fontsize=7)
plt.tight_layout()
plt.savefig(f"{RES}/fig_transfer.png", dpi=130)
