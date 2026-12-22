"""Figures and summary tables from results/*.json (no training)."""
import json, os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from scipy.stats import pearsonr

R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
L = lambda f: json.load(open(os.path.join(R, f)))
summary = {}

# ---- E1
e1 = L("e1_shrinkage.json")
tab = {}
for r in e1:
    tab.setdefault((r["wd"], r["epochs"]), []).append(r)
summary["e1"] = [dict(wd=k[0], epochs=k[1],
                      kappa_cluster=np.mean([x["kappa_cluster"] for x in v]),
                      r2_cluster=np.mean([x["r2_cluster"] for x in v]),
                      kappa_uniform=np.mean([x["kappa_uniform"] for x in v]),
                      r2_uniform=np.mean([x["r2_uniform"] for x in v]),
                      r2_freq=np.mean([x["r2_freq"] for x in v]),
                      mae_freq=np.mean([x["mae_freq"] for x in v]),
                      mae_cluster_law=np.mean([x["mae_cluster_law"] for x in v])) for k, v in sorted(tab.items())]
ex = np.load(os.path.join(R, "e1_example_beliefs.npz"))
fig, ax = plt.subplots(1, 2, figsize=(10, 4))
sc = ax[0].scatter(ex["na"] / ex["n"], ex["y"], c=np.log2(ex["n"]), s=10, cmap="viridis")
ax[0].plot([0.4, 1], [0.4, 1], "k--", lw=1)
ax[0].set_xlabel("empirical frequency n_a / n"); ax[0].set_ylabel("model belief p(a | e)")
ax[0].set_title("E1: belief vs data frequency (wd=1e-3, 100 ep)")
plt.colorbar(sc, ax=ax[0], label="log2 n")
for wd in [0.0, 1e-4, 1e-3, 3e-3]:
    xs = [s["epochs"] for s in summary["e1"] if s["wd"] == wd]
    ys = [s["kappa_cluster"] for s in summary["e1"] if s["wd"] == wd]
    ax[1].plot(xs, ys, "o-", label=f"wd={wd:g}")
ax[1].set_xscale("log"); ax[1].set_yscale("log"); ax[1].set_xlabel("epochs"); ax[1].set_ylabel("fitted pseudo-count kappa")
ax[1].legend(); ax[1].set_title("E1: prior strength kappa")
fig.tight_layout(); fig.savefig(os.path.join(R, "fig1_shrinkage.png"), dpi=130)

# ---- E2
e2 = L("e2_recency.json")
names = list(e2[0]["conditions"])
summary["e2"] = {n: dict(rho_mean=float(np.mean([s["conditions"][n]["rho"] for s in e2])),
                         rho_seeds=[s["conditions"][n]["rho"] for s in e2],
                         drift_mean=float(np.mean([s["conditions"][n]["drift_nonupdated"] for s in e2])),
                         pa_m16_mean=float(np.mean([s["conditions"][n]["mean_pa_by_m"]["16"] for s in e2])),
                         pa_m1_mean=float(np.mean([s["conditions"][n]["mean_pa_by_m"]["1"] for s in e2])))
                 for n in names}
summary["e2_kappa_joint"] = [s["kappa_joint"] for s in e2]
e2b = L("e2b_replay_limit.json")
summary["e2b"] = {}
for r in [0.1, 0.3, 0.5]:
    for ep in [5, 20, 100]:
        v = [x for x in e2b if x["r"] == r and x["ep2"] == ep]
        summary["e2b"][f"r{r}_ep{ep}"] = dict(rho_mean=float(np.mean([x["rho"] for x in v])), inv_r=1 / r,
                                               mae_replaycount_law=float(np.mean([x["mae_replaycount_law"] for x in v])))
fig, ax = plt.subplots(1, 2, figsize=(10, 4))
lab = [n.replace("late_", "") for n in names]
ax[0].bar(range(len(names)), [summary["e2"][n]["rho_mean"] for n in names], color="tab:orange")
ax[0].set_yscale("log"); ax[0].axhline(1, color="k", ls="--", lw=1)
ax[0].set_xticks(range(len(names))); ax[0].set_xticklabels(lab, rotation=75, fontsize=7)
ax[0].set_ylabel("recency multiplier rho"); ax[0].set_title("E2: weight of a late statement")
for r, c in zip([0.1, 0.3, 0.5], ["tab:blue", "tab:green", "tab:red"]):
    ax[1].plot([5, 20, 100], [summary["e2b"][f"r{r}_ep{ep}"]["rho_mean"] for ep in [5, 20, 100]], "o-", color=c, label=f"r={r}")
    ax[1].axhline(1 / r, color=c, ls=":", lw=1)
ax[1].set_xscale("log"); ax[1].set_yscale("log"); ax[1].set_xlabel("late-phase epochs"); ax[1].set_ylabel("rho")
ax[1].set_title("E2b: rho approaches 1/r (dotted)"); ax[1].legend()
fig.tight_layout(); fig.savefig(os.path.join(R, "fig2_recency.png"), dpi=130)

# ---- E3
e3 = L("e3_attribution.json")
summary["e3"] = {}
meths = ["count_law_order_blind", "count_law_order_aware", "graddot", "influence", "tracin"]
fig, ax = plt.subplots(1, 3, figsize=(14, 4))
for reg in ["A", "B"]:
    P = e3[reg]["pairs"]
    kinds = np.array([p["kind"] for p in P]); true = np.array([p["true"] for p in P])
    mask = kinds != "nbr"
    summary["e3"][reg] = dict(noise_sd=e3[reg]["noise_sd_logp"], true_mean_by_kind=e3[reg]["true_mean_by_kind"],
                              true_abs_mean_by_kind=e3[reg]["true_abs_mean_by_kind"], methods={})
    for mth in meths:
        p = np.array([x[mth] for x in P]); M = e3[reg]["methods"][mth]
        summary["e3"][reg]["methods"][mth] = dict(
            pearson_all=M["pearson"], spearman_all=M["spearman"], pearson_late_own=M["pearson_late_own"],
            sign_agree_late_own=float(np.mean(np.sign(p[mask]) == np.sign(true[mask]))),
            late_to_own_pred=M["late_to_own_ratio_pred"], late_to_own_true=M["late_to_own_ratio_true"],
            within_late_spearman=M["within_kind_spearman"]["late"], within_own_spearman=M["within_kind_spearman"]["own"])
    for j, mth in enumerate(["influence", "count_law_order_aware"]):
        a = ax[j]; p = np.array([x[mth] for x in P]); s = p @ true / (p @ p)
        for k, mk in zip(["late", "own", "nbr"], ["v", "o", "s"]):
            a.scatter(s * p[kinds == k], true[kinds == k], marker=mk, alpha=0.7,
                      label=f"{reg}:{k}", color=("tab:blue" if reg == "A" else "tab:red"))
lims = [-4, 2.5]
for j, t in enumerate(["influence function (GGN, scaled)", "count law with rho (scaled)"]):
    ax[j].plot(lims, lims, "k--", lw=1); ax[j].set_xlabel("predicted contribution"); ax[j].set_ylabel("true contribution (retrain)")
    ax[j].set_title(t); ax[j].legend(fontsize=6)
x = np.arange(len(meths) + 1); wdt = 0.38
for i, reg in enumerate(["A", "B"]):
    vals = [summary["e3"][reg]["methods"][mm]["late_to_own_pred"] for mm in meths] + [summary["e3"][reg]["methods"]["influence"]["late_to_own_true"]]
    ax[2].bar(x + (i - 0.5) * wdt, vals, wdt, label=f"regime {reg}")
ax[2].set_xticks(x); ax[2].set_xticklabels(["count\nblind", "count\nrho", "GradDot", "IF", "TracIn", "TRUE"], fontsize=8)
ax[2].set_yscale("log"); ax[2].set_ylabel("|late| / |own| contribution"); ax[2].legend(); ax[2].set_title("E3: who gets credit for a belief")
fig.tight_layout(); fig.savefig(os.path.join(R, "fig3_attribution.png"), dpi=130)

json.dump(summary, open(os.path.join(R, "summary.json"), "w"), indent=2)
print(json.dumps(summary, indent=1))
