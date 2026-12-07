"""Round 4: summarise 22_cross_agent.py against the within-agent baselines of 18_refit_bootstrap.py.

Draw b of both scripts resamples the same families (seed 1000 + b), so errors are paired within draw.  For each
design x cut x date x band: mean over target agents of (pred - obs) pass@1 (bias), mean absolute error (MAE),
both for the cross-agent forecast and for the within-agent NPMLE and METR-logistic forecasts of the SAME agents
on the SAME resampled tasks, and the paired difference in MAE (cross-agent minus NPMLE), with 95% percentile
intervals over draws 1..B.
Outputs: results/cross_agent_summary.txt, results/cross_agent_per_agent.csv, results/fig_cross_agent.png
"""
import glob
import numpy as np
import pandas as pd
from common import *

X = pd.concat([pd.read_csv(f) for f in sorted(glob.glob(f"{RES}/cross_agent_draws*.csv"))], ignore_index=True)
X = X.drop_duplicates(["draw", "design", "cut", "date", "alias", "band"])
Bf = sorted(glob.glob(f"{RES}/refit_boot_draws*.csv"))
B = pd.concat([pd.read_csv(f) for f in Bf], ignore_index=True)
B = B[(~B.exclSWAA) & (~B.nn)][["draw", "alias", "cut", "band", "obs1", "npmle1", "logis1"]]
B = B.drop_duplicates(["draw", "alias", "cut", "band"])
X["date"] = X["date"].fillna("")
M = X.merge(B, on=["draw", "alias", "cut", "band"], suffixes=("", "_w"))
assert np.allclose(M.obs1, M.obs1_w), "resamples of the two scripts do not match"
M["e_x"] = M.pred1 - M.obs1
M["e_np"] = M.npmle1 - M.obs1
M["e_lg"] = M.logis1 - M.obs1
common = sorted(set(X.draw) & set(B.draw))
M = M[M.draw.isin(common)]
nb = len([c for c in common if c > 0])
L = [f"Cross-agent versus within-agent forecasts of pass@1 on long tasks; {nb} paired family-bootstrap draws "
     f"(+ original data); 95% percentile intervals.  Bias = mean over target agents of (pred - obs); MAE = mean |pred - obs|."]
keys = ["design", "cut", "date", "band"]
summ = []
for k, g in M.groupby(keys, sort=False):
    per = g.groupby("draw").agg(bx=("e_x", "mean"), bn=("e_np", "mean"), bl=("e_lg", "mean"),
                                mx=("e_x", lambda e: np.mean(np.abs(e))), mn=("e_np", lambda e: np.mean(np.abs(e))),
                                ml=("e_lg", lambda e: np.mean(np.abs(e))), na=("alias", "nunique"))
    per["dmae"] = per.mx - per.mn
    per["dmae_lg"] = per.mx - per.ml
    o, bs = per.loc[0], per.loc[per.index > 0]
    ci = lambda c: f"[{np.nanquantile(bs[c], 0.025):+.3f}, {np.nanquantile(bs[c], 0.975):+.3f}]" if len(bs) > 1 else ""
    des, C, D, band = k
    lab = f"{des}{' D=' + D if D else ''}, train cut {C/60:.0f} h, target {f'[{C/60:.0f} h, {4*C/60:.0f} h)' if band == '[C,4C)' else f'>= {C/60:.0f} h'}"
    L.append(f"\n{lab} ({int(o.na)} target agents)")
    L.append(f"   cross-agent   bias {o.bx:+.3f} {ci('bx')}  MAE {o.mx:.3f} {ci('mx')}")
    L.append(f"   NPMLE (own)   bias {o.bn:+.3f} {ci('bn')}  MAE {o.mn:.3f} {ci('mn')}")
    L.append(f"   logistic (own) bias {o.bl:+.3f} {ci('bl')}  MAE {o.ml:.3f} {ci('ml')}")
    L.append(f"   MAE difference cross-agent - NPMLE {o.dmae:+.3f} {ci('dmae')}; cross-agent - logistic {o.dmae_lg:+.3f} {ci('dmae_lg')}; "
             f"P(cross-agent MAE < NPMLE MAE) over draws {np.mean(bs.dmae < 0) if len(bs) else np.nan:.2f}")
    summ.append(dict(design=des, cut=C, date=D, band=band, n_agents=int(o.na), bias_x=o.bx, mae_x=o.mx, bias_np=o.bn,
                     mae_np=o.mn, bias_lg=o.bl, mae_lg=o.ml, dmae=o.dmae))
pd.DataFrame(summ).to_csv(f"{RES}/cross_agent_table.csv", index=False)
M[M.draw == 0][keys + ["alias", "obs1", "pred1", "npmle1", "logis1", "e_x", "e_np", "e_lg"]].to_csv(
    f"{RES}/cross_agent_per_agent.csv", index=False)
U = pd.concat([pd.read_csv(f) for f in sorted(glob.glob(f"{RES}/cross_agent_ushift*.csv"))]).drop_duplicates(["draw", "band"])
L.append("\nPosterior mean shared task effect (lam-scaled, log-hazard units) by length band, relative to the common power law "
         "(crossed model, all data): >0 = harder than the power law predicts")
for band, g in U.groupby("band", sort=False):
    o, bs = g[g.draw == 0].iloc[0], g[g.draw > 0]
    L.append(f"   {band:>18s} min  tasks {o.ntask:3d}  mean u {o.mean_u:+.2f} [{np.nanquantile(bs.mean_u, 0.025):+.2f}, "
             f"{np.nanquantile(bs.mean_u, 0.975):+.2f}]")
open(f"{RES}/cross_agent_summary.txt", "w").write("\n".join(L) + "\n")
print("\n".join(L))

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
g0 = M[M.draw == 0]
fig, ax = plt.subplots(1, 2, figsize=(10.5, 4.6))
for a_, (des, C, D, band, ttl) in zip(ax, [("fold", 60.0, "", ">=C", "(a) held-out agents: train < 1 h, targets >= 1 h"),
                                         ("chrono", 240.0, "2025-11-01", ">=C",
                                          "(b) agents released after 1 Nov 2025: targets >= 4 h")]):
    g = g0[(g0.design == des) & (g0.cut == C) & (g0.date == D) & (g0.band == band)]
    a_.scatter(g.obs1, g.npmle1, marker="x", c="#c0392b", s=34, label="own short tasks, extrapolated in length (NPMLE)")
    a_.scatter(g.obs1, g.pred1, marker="o", c="#2471a3", s=30, label="own short tasks + other agents' runs on the long tasks")
    for _, r in g.iterrows():
        a_.plot([r.obs1, r.obs1], [r.npmle1, r.pred1], c="0.8", lw=0.7, zorder=0)
    a_.plot([0, 0.8], [0, 0.8], "k--", lw=0.8)
    a_.set_xlim(-0.02, 0.8); a_.set_ylim(-0.02, 0.8)
    a_.set_xlabel("observed mean pass@1 on the long tasks"); a_.set_ylabel("forecast")
    a_.set_title(ttl, fontsize=10)
ax[0].legend(fontsize=7, loc="upper left")
plt.tight_layout()
plt.savefig(f"{RES}/fig_cross_agent.png", dpi=130)
