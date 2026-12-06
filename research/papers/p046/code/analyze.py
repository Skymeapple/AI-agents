"""Aggregate results/nn_seed*.json -> results/summary.json, results/tables.md, figures."""
import json, glob, os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT = os.path.join(os.path.dirname(__file__), "..", "results")
runs = [json.load(open(f)) for f in sorted(glob.glob(os.path.join(OUT, "nn_seed*.json")))]
n = len(runs)
METRICS = ["acc_obs", "G_patch", "stick_patch", "acc_edit_changed", "stick_edit_changed",
           "acc_other", "self_other_gap"]


def agg(filt):
    """mean and standard error over seeds for rows matching filt"""
    out = {}
    for m in METRICS:
        vals = []
        for r in runs:
            rr = [x for x in r["rows"] if filt(x)]
            assert len(rr) == 1, len(rr)
            if m in rr[0]:
                vals.append(rr[0][m])
        if vals:
            out[m] = float(np.mean(vals)); out[m + "_se"] = float(np.std(vals, ddof=1) / np.sqrt(len(vals)))
    return out


S = dict(n_seeds=n,
         task_acc=float(np.mean([r["task_acc"] for r in runs])),
         edited_task_acc=float(np.mean([r["edited_task_acc"] for r in runs])),
         frac_changed=float(np.mean([r["rows"][0]["frac_changed"] for r in runs])))
sig = sorted({x["sigma"] for x in runs[0]["rows"] if x["exp"] == "E1"})
tau = sorted({x["tau"] for x in runs[0]["rows"] if x["exp"] == "E1"})
dbs = sorted({x["db"] for x in runs[0]["rows"] if x["exp"] == "E1"})
E1 = []
for db in dbs:
    for s in sig:
        for t in tau:
            a = agg(lambda x: x["exp"] == "E1" and x["db"] == db and x["sigma"] == s and x["tau"] == t)
            E1.append(dict(db=db, sigma=s, tau=t, **a))
S["E1"] = E1
S["E1_internal_only"] = [dict(sigma=s, tau=t, **agg(lambda x: x["exp"] == "E1_internal_only" and x["sigma"] == s and x["tau"] == t))
                         for s in sig for t in tau]
alphas = sorted({x["alpha"] for x in runs[0]["rows"] if x["exp"] == "E2"})
S["E2"] = [dict(opt=o, alpha=a, **agg(lambda x: x["exp"] == "E2" and x["opt"] == o and x["alpha"] == a))
           for o in ["sgd", "adam"] for a in alphas]
S["E3"] = [dict(phase=p, sigma=s, **agg(lambda x: x["exp"] == p and x["sigma"] == s))
           for p in ["E3_phase1", "E3_phase2"] for s in sig]
# joint-from-scratch counterpart of E3 (E1, db=2, tau=0)
S["E3_joint_reference"] = [dict(sigma=s, **agg(lambda x: x["exp"] == "E1" and x["db"] == 2 and x["sigma"] == s and x["tau"] == 0.0))
                           for s in sig]

# headline statistics over the 48 E1 cells (seed-averaged) ---------------------
acc = np.array([c["acc_obs"] for c in E1]); G = np.array([c["G_patch"] for c in E1])
ed = np.array([c["acc_edit_changed"] for c in E1]); gap = np.array([c["self_other_gap"] for c in E1])


def spearman(a, b):
    ra = np.argsort(np.argsort(a)); rb = np.argsort(np.argsort(b))
    return float(np.corrcoef(ra, rb)[0, 1])


S["E1_stats"] = dict(
    n_cells=len(E1),
    pearson_acc_vs_G=float(np.corrcoef(acc, G)[0, 1]), spearman_acc_vs_G=spearman(acc, G),
    pearson_G_vs_edit=float(np.corrcoef(G, ed)[0, 1]), spearman_G_vs_edit=spearman(G, ed),
    mae_G_vs_edit=float(np.mean(np.abs(G - ed))), mean_signed_edit_minus_G=float(np.mean(ed - G)),
    pearson_acc_vs_edit=float(np.corrcoef(acc, ed)[0, 1]), spearman_acc_vs_edit=spearman(acc, ed),
    pearson_gap_vs_G=float(np.corrcoef(gap, G)[0, 1]), spearman_gap_vs_G=spearman(gap, G),
    r2_edit_from_G=float(np.corrcoef(G, ed)[0, 1] ** 2), r2_edit_from_acc=float(np.corrcoef(acc, ed)[0, 1] ** 2),
)
hi = [c for c in E1 if c["acc_obs"] >= 0.95]
S["E1_high_acc_cells"] = dict(threshold=0.95, n=len(hi),
                              G_min=min(c["G_patch"] for c in hi) if hi else None,
                              G_max=max(c["G_patch"] for c in hi) if hi else None,
                              edit_min=min(c["acc_edit_changed"] for c in hi) if hi else None,
                              edit_max=max(c["acc_edit_changed"] for c in hi) if hi else None)
# cells where the self-other gap is within 1 point of zero: range of grounding
z = [c for c in E1 if abs(c["self_other_gap"]) < 0.01]
S["E1_zero_gap_cells"] = dict(n=len(z), G_min=min(c["G_patch"] for c in z) if z else None,
                              G_max=max(c["G_patch"] for c in z) if z else None,
                              cells=[(c["db"], c["sigma"], c["tau"]) for c in z])
json.dump(S, open(os.path.join(OUT, "summary.json"), "w"), indent=1)

# tables ---------------------------------------------------------------------
L = [f"Seeds: {n}. task acc {S['task_acc']:.3f}; edited-task acc {S['edited_task_acc']:.3f}; fraction of inputs whose behaviour changed under the edit {S['frac_changed']:.3f}\n"]
L.append("## E1 (mean over seeds; +-SE in summary.json)\n")
L.append("| bypass hidden layers | sigma | tau | acc_obs | acc_other | gap | G_patch | stick_patch | acc_edit_changed | stick_edit |")
L.append("|---|---|---|---|---|---|---|---|---|---|")
for c in E1:
    L.append(f"| {c['db']} | {c['sigma']} | {c['tau']} | {c['acc_obs']:.3f} | {c['acc_other']:.3f} | {c['self_other_gap']:+.3f} | {c['G_patch']:.3f} | {c['stick_patch']:.3f} | {c['acc_edit_changed']:.3f} | {c['stick_edit_changed']:.3f} |")
L.append("\n## E1 internal-only reporter (no bypass)\n")
L.append("| sigma | tau | acc_obs | G_patch | acc_edit_changed |"); L.append("|---|---|---|---|---|")
for c in S["E1_internal_only"]:
    L.append(f"| {c['sigma']} | {c['tau']} | {c['acc_obs']:.3f} | {c['G_patch']:.3f} | {c['acc_edit_changed']:.3f} |")
L.append("\n## E2 (sigma=0, tau=0, bypass 2 hidden layers)\n")
L.append("| optimiser | alpha | acc_obs | G_patch (SE) | acc_edit_changed |"); L.append("|---|---|---|---|---|")
for c in S["E2"]:
    L.append(f"| {c['opt']} | {c['alpha']} | {c['acc_obs']:.3f} | {c['G_patch']:.3f} ({c['G_patch_se']:.3f}) | {c['acc_edit_changed']:.3f} |")
L.append("\n## E3 blocking (tau=0, bypass 2 hidden layers)\n")
L.append("| condition | sigma | acc_obs | G_patch (SE) | acc_edit_changed |"); L.append("|---|---|---|---|---|")
for c in S["E3"]:
    L.append(f"| {c['phase']} | {c['sigma']} | {c['acc_obs']:.3f} | {c['G_patch']:.3f} ({c['G_patch_se']:.3f}) | {c['acc_edit_changed']:.3f} |")
for c in S["E3_joint_reference"]:
    L.append(f"| joint from scratch (E1) | {c['sigma']} | {c['acc_obs']:.3f} | {c['G_patch']:.3f} ({c['G_patch_se']:.3f}) | {c['acc_edit_changed']:.3f} |")
L.append("\n## Statistics\n```\n" + json.dumps({k: S[k] for k in ["E1_stats", "E1_high_acc_cells", "E1_zero_gap_cells"]}, indent=1) + "\n```")
tp = os.path.join(OUT, "traj.json")
if os.path.exists(tp):
    T = json.load(open(tp))["summary"]
    L.append("\n## E4 training trajectories (sigma=0, bypass 2 hidden layers, 3 seeds; step = joint-training steps)\n")
    L.append("| condition | step | acc_obs | G_patch mean | G min | G max |"); L.append("|---|---|---|---|---|---|")
    for r in T:
        L.append(f"| {r['cond']} | {r['step']} | {r['acc_obs']:.3f} | {r['G_patch']:.3f} | {r['G_min']:.3f} | {r['G_max']:.3f} |")
    fig, ax = plt.subplots(figsize=(5.5, 3.8))
    for cnd in sorted({r["cond"] for r in T}):
        rr = [r for r in T if r["cond"] == cnd and r["step"] > 0]
        ax.plot([r["step"] for r in rr], [r["G_patch"] for r in rr], marker="o", label=cnd)
    ax.set_xscale("log"); ax.set_xlabel("joint training steps"); ax.set_ylabel("grounding G"); ax.legend(fontsize=8)
    plt.tight_layout(); plt.savefig(os.path.join(OUT, "fig4_trajectory.png"), dpi=140); plt.close()
open(os.path.join(OUT, "tables.md"), "w").write("\n".join(L) + "\n")

# figures --------------------------------------------------------------------
col = {0: "#1b9e77", 1: "#d95f02", 2: "#7570b3"}
fig, ax = plt.subplots(1, 3, figsize=(13.5, 4.2))
for db in dbs:
    cc = [c for c in E1 if c["db"] == db]
    ax[0].scatter([c["acc_obs"] for c in cc], [c["G_patch"] for c in cc], c=col[db], label=f"bypass: {db} hidden layers", s=28)
    ax[1].scatter([c["G_patch"] for c in cc], [c["acc_edit_changed"] for c in cc], c=col[db], s=28)
    ax[2].scatter([c["self_other_gap"] for c in cc], [c["G_patch"] for c in cc], c=col[db], s=28)
ax[0].set_xlabel("observational self-report accuracy"); ax[0].set_ylabel("grounding G (activation patching)"); ax[0].legend(fontsize=8)
ax[0].set_title("(a) accuracy does not identify grounding")
ax[1].plot([0, 1], [0, 1], "k--", lw=0.8); ax[1].set_xlabel("grounding G (activation patching)")
ax[1].set_ylabel("report accuracy on changed behaviour after weight edit"); ax[1].set_title("(b) grounding predicts post-edit accuracy")
ax[2].set_xlabel("self - other accuracy gap"); ax[2].set_ylabel("grounding G"); ax[2].set_title("(c) self-other gap vs grounding")
plt.tight_layout(); plt.savefig(os.path.join(OUT, "fig1_scatter.png"), dpi=140); plt.close()

fig, ax = plt.subplots(1, 3, figsize=(13.5, 3.8), sharey=True)
for i, db in enumerate(dbs):
    for s in sig:
        cc = [c for c in E1 if c["db"] == db and c["sigma"] == s]
        ax[i].errorbar(range(len(tau)), [c["G_patch"] for c in cc], yerr=[c["G_patch_se"] for c in cc], marker="o", label=f"sigma={s}")
    ax[i].set_xticks(range(len(tau))); ax[i].set_xticklabels(tau); ax[i].set_xlabel("access noise tau"); ax[i].set_title(f"bypass: {db} hidden layers")
ax[0].set_ylabel("grounding G"); ax[0].legend(fontsize=8)
plt.tight_layout(); plt.savefig(os.path.join(OUT, "fig2_grid.png"), dpi=140); plt.close()

fig, ax = plt.subplots(1, 2, figsize=(9, 3.8))
for o in ["sgd", "adam"]:
    cc = [c for c in S["E2"] if c["opt"] == o]
    ax[0].errorbar([c["alpha"] for c in cc], [c["G_patch"] for c in cc], yerr=[c["G_patch_se"] for c in cc], marker="o", label=o)
ax[0].set_xscale("log"); ax[0].set_xlabel("internal-route input scale alpha"); ax[0].set_ylabel("grounding G"); ax[0].legend(); ax[0].set_title("(a) degenerate case: scale decides")
w = 0.38
ax[1].bar(np.arange(len(sig)) - w / 2, [c["G_patch"] for c in S["E3_joint_reference"]], w, label="joint from scratch")
ax[1].bar(np.arange(len(sig)) + w / 2, [c["G_patch"] for c in S["E3"] if c["phase"] == "E3_phase2"], w, label="self-model first, then joint")
ax[1].set_xticks(range(len(sig))); ax[1].set_xticklabels(sig); ax[1].set_xlabel("internal noise sigma"); ax[1].set_ylabel("grounding G"); ax[1].legend(fontsize=8); ax[1].set_title("(b) blocking by a prior self-model")
plt.tight_layout(); plt.savefig(os.path.join(OUT, "fig3_degenerate_blocking.png"), dpi=140); plt.close()
print(open(os.path.join(OUT, "tables.md")).read())
