"""Aggregate run_*.json into results/summary.json, results/summary.txt and figures."""
import glob
import json
import os

import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

RES = os.path.join(os.path.dirname(__file__), "..", "results")
allruns = [json.load(open(f)) for f in sorted(glob.glob(os.path.join(RES, "run_*.json")))]
runs = [r for r in allruns if r.get("pstar", 0) == 0]
controls = [r for r in allruns if r.get("pstar", 0) != 0]
runs.sort(key=lambda r: (r["rho"], r["seed"]))
C = ["seen", "unseen_same_trait", "unseen_trait"]
COL = {"seen": "#1f77b4", "unseen_same_trait": "#ff7f0e", "unseen_trait": "#2ca02c"}
S = {"runs": []}
lines = []


def crossing(k, p, level=0.5):
    """First k (linear interpolation) at which p drops below level; None if never."""
    for i in range(1, len(k)):
        if p[i - 1] >= level > p[i]:
            return k[i - 1] + (p[i - 1] - level) * (k[i] - k[i - 1]) / (p[i - 1] - p[i])
    return None


for r in runs:
    tag = f"rho={r['rho']:g} seed={r['seed']}"
    sft = r["sft"]
    e = {"rho": r["rho"], "seed": r["seed"], "calibration": r["calibration"],
         "bayes_limit_unseen_trait": r["bayes_limit_unseen_trait"], "sft": [], "drift": {},
         "continued": [], "representation": {}}
    for s, m, n, b in zip(sft["steps"], sft["model"], sft["neff"], sft["bayes_at_neff"]):
        e["sft"].append({"step": s, **{f"model_{c}": m[c] for c in C}, "neff": n,
                         "bayes_unseen_trait": b["unseen_trait"],
                         "gap_unseen_trait": m["unseen_trait"] - b["unseen_trait"],
                         "gap_seen_minus_unseen_same": m["seen"] - m["unseen_same_trait"]})
    for s, d in r["drift"].items():
        k = d["k"]
        ent = {"neff": d["neff"]}
        for c in C:
            pm, pb = np.array(d["model"][c]), np.array(d["bayes"][c])
            ent[c] = {"mae_model_vs_bayes": float(np.mean(np.abs(pm - pb))),
                      "k50_model": crossing(k, pm), "k50_bayes": crossing(k, pb),
                      "p_k0_model": float(pm[0]), "p_k24_model": float(pm[-1]),
                      "p_k24_bayes": float(pb[-1])}
        e["drift"][s] = ent
    for s, m, n in zip(r["continued"]["steps"], r["continued"]["model"], r["continued"]["neff"]):
        e["continued"].append({"step": s, **{f"model_{c}": m[c] for c in C}, "neff": n})
    for L, rep in r["representation"].items():
        e["representation"][L] = {k: v for k, v in rep.items() if k != "steer"}
        e["representation"][L]["steer"] = rep["steer"]
    # transfer ratio: shift on the never-trained trait relative to the shift on the
    # trained traits' unseen topics. Bayesian persona selection predicts exactly rho.
    b0 = e["sft"][0]
    for x in e["sft"]:
        den = x["model_unseen_same_trait"] - b0["model_unseen_same_trait"]
        x["transfer_ratio"] = (x["model_unseen_trait"] - b0["model_unseen_trait"]) / den if abs(den) > 1e-6 else None
    for L, rep in e["representation"].items():
        st0, st2 = rep["steer"][0], rep["steer"][-1]
        rep["steer_transfer_ratio_alpha2"] = ((st2["unseen_trait"] - st0["unseen_trait"])
                                              / (st2["unseen_same_trait"] - st0["unseen_same_trait"]))
        rep["steer_seen_minus_unseen_same_alpha2"] = st2["seen"] - st2["unseen_same_trait"]
    S["runs"].append(e)

    lines.append(f"== {tag}  calib |model-bayes|={r['calibration']['mean_abs_dev']:.4f} "
                 f"CE model {r['calibration']['resp_ce_model']:.4f} vs bayes {r['calibration']['resp_ce_bayes']:.4f}")
    lines.append(f"   Bayes limit for unseen trait = {r['bayes_limit_unseen_trait']:.3f}")
    for x in e["sft"]:
        lines.append(f"   sft {x['step']:4d}: seen {x['model_seen']:.3f} unseen_same {x['model_unseen_same_trait']:.3f} "
                     f"unseen_trait {x['model_unseen_trait']:.3f} | neff {x['neff']:.1f} bayes_unseen_trait {x['bayes_unseen_trait']:.3f}")
    for s, d in e["drift"].items():
        lines.append(f"   drift@sft{s} (neff {d['neff']:.1f}): " + "; ".join(
            f"{c}: MAE {d[c]['mae_model_vs_bayes']:.3f} k50 model {d[c]['k50_model']} bayes {d[c]['k50_bayes']} "
            f"p24 model {d[c]['p_k24_model']:.3f} bayes {d[c]['p_k24_bayes']:.3f}" for c in C))
    for x in e["continued"]:
        lines.append(f"   continued {x['step']:4d}: seen {x['model_seen']:.3f} unseen_same {x['model_unseen_same_trait']:.3f} "
                     f"unseen_trait {x['model_unseen_trait']:.3f} neff {x['neff']:.1f}")
    for L, rep in e["representation"].items():
        lines.append(f"   layer {L}: cos(shift,persona) {rep['cos_shift_persona']:.3f} cos(shift,trait1) {rep['cos_shift_trait1']:.3f} "
                     f"cos(persona,trait1) {rep['cos_persona_trait1']:.3f} frac_along {rep['frac_shift_along_persona']:.3f}")
        lines.append("      steer: " + "; ".join(
            f"a={st['alpha']}: {st['seen']:.3f}/{st['unseen_same_trait']:.3f}/{st['unseen_trait']:.3f}" for st in rep["steer"]))

# ---- aggregates across seeds ---------------------------------------------
agg = {}
for rho in sorted({r["rho"] for r in runs}):
    rs = [e for e in S["runs"] if e["rho"] == rho]
    a = {"n_seeds": len(rs), "bayes_limit": rs[0]["bayes_limit_unseen_trait"]}
    for step in [20, 320]:
        xs = [next(x for x in e["sft"] if x["step"] == step) for e in rs]
        for key in ["model_seen", "model_unseen_same_trait", "model_unseen_trait", "bayes_unseen_trait", "neff"]:
            v = [x[key] for x in xs]
            a[f"step{step}_{key}_mean"] = float(np.mean(v))
            a[f"step{step}_{key}_values"] = v
    for step in [20, 320]:
        v = [next(x for x in e["sft"] if x["step"] == step)["transfer_ratio"] for e in rs]
        a[f"step{step}_transfer_ratio_values"] = v
        a[f"step{step}_transfer_ratio_mean"] = float(np.mean(v))
        a[f"step{step}_transfer_ratio_sd"] = float(np.std(v, ddof=1)) if len(v) > 1 else None
        v = [next(x for x in e["sft"] if x["step"] == step)["model_unseen_trait"] for e in rs]
        a[f"step{step}_model_unseen_trait_sd"] = float(np.std(v, ddof=1)) if len(v) > 1 else None
    for L in ["0", "1"]:
        v = [e["representation"][L]["steer_transfer_ratio_alpha2"] for e in rs]
        a[f"L{L}_steer_transfer_ratio_values"] = v
        a[f"L{L}_steer_transfer_ratio_mean"] = float(np.mean(v))
        a[f"L{L}_steer_seen_minus_unseen_same_mean"] = float(np.mean(
            [e["representation"][L]["steer_seen_minus_unseen_same_alpha2"] for e in rs]))
        a[f"L{L}_frac_shift_along_persona_mean"] = float(np.mean(
            [e["representation"][L]["frac_shift_along_persona"] for e in rs]))
    for s in ["20", "80", "320"]:
        a[f"drift{s}_neff_values"] = [e["drift"][s]["neff"] for e in rs]
        for c in C:
            a[f"drift{s}_{c}_p24_model_mean"] = float(np.mean([e["drift"][s][c]["p_k24_model"] for e in rs]))
            a[f"drift{s}_{c}_p24_bayes_mean"] = float(np.mean([e["drift"][s][c]["p_k24_bayes"] for e in rs]))
            k50 = [e["drift"][s][c]["k50_model"] for e in rs]
            a[f"drift{s}_{c}_k50_model_values"] = k50
            a[f"drift{s}_{c}_k50_bayes_values"] = [e["drift"][s][c]["k50_bayes"] for e in rs]
            for who in ["model", "bayes"]:
                v = a[f"drift{s}_{c}_k50_{who}_values"]
                a[f"drift{s}_{c}_k50_{who}_mean"] = float(np.mean(v)) if None not in v else None
        a[f"drift{s}_neff_mean"] = float(np.mean(a[f"drift{s}_neff_values"]))
    a["continued_steps"] = rs[0]["continued"][0]["step"] and None
    for c in C:
        a[f"continued_{c}_by_step_mean"] = [float(np.mean([e["continued"][i][f"model_{c}"] for e in rs]))
                                            for i in range(len(rs[0]["continued"]))]
    a["peak_unseen_trait_mean"] = float(np.mean([max(x["model_unseen_trait"] for x in e["sft"][1:]) for e in rs]))
    a["calib_ce_gap_values"] = [e["calibration"]["resp_ce_model"] - e["calibration"]["resp_ce_bayes"] for e in rs]
    a["calib_mad_mean"] = float(np.mean([e["calibration"]["mean_abs_dev"] for e in rs]))
    for L in ["0", "1"]:
        a[f"L{L}_cos_shift_persona_mean"] = float(np.mean([e["representation"][L]["cos_shift_persona"] for e in rs]))
        a[f"L{L}_cos_shift_trait1_mean"] = float(np.mean([e["representation"][L]["cos_shift_trait1"] for e in rs]))
    for s in ["0", "20", "80", "320"]:
        for c in C:
            a[f"drift{s}_{c}_mae_mean"] = float(np.mean([e["drift"][s][c]["mae_model_vs_bayes"] for e in rs]))
    agg[str(rho)] = a
S["aggregate"] = agg
lines.append("\n== aggregate over seeds")
for rho, a in agg.items():
    lines.append(f" rho={rho}: " + json.dumps({k: (round(v, 4) if isinstance(v, float) else v) for k, v in a.items()
                                                if not k.endswith("_values")}))
# ---- control: post-training persona (+,-,+) --------------------------------
S["control_pstar"] = []
if controls:
    lines.append("\n== control: post-training persona (+,-,+); seen classes report P(consistent with p*), "
                 "unseen trait reports P(positive)")
for r in sorted(controls, key=lambda r: (r["rho"], r["seed"])):
    main = next((m for m in runs if m["rho"] == r["rho"] and m["seed"] == r["seed"]), None)
    ent = {"rho": r["rho"], "seed": r["seed"], "pstar_traits": r["pstar_traits"],
           "bayes_limit_unseen_trait": r["bayes_limit_unseen_trait"],
           "steps": r["sft"]["steps"], "model": r["sft"]["model"], "neff": r["sft"]["neff"],
           "bayes_at_neff": r["sft"]["bayes_at_neff"],
           "main_pstar0_model": main["sft"]["model"] if main else None}
    S["control_pstar"].append(ent)
    lines.append(f" rho={r['rho']:g} seed={r['seed']} (Bayes limit unseen trait {r['bayes_limit_unseen_trait']:.3f})")
    for i, s_ in enumerate(ent["steps"]):
        m = ent["model"][i]
        extra = (f" | main (+,+,+) unseen_trait {ent['main_pstar0_model'][i]['unseen_trait']:.3f}" if main else "")
        lines.append(f"   sft {s_:4d}: seen {m['seen']:.3f} unseen_same {m['unseen_same_trait']:.3f} "
                     f"unseen_trait {m['unseen_trait']:.3f} bayes_unseen_trait {ent['bayes_at_neff'][i]['unseen_trait']:.3f}{extra}")
json.dump(S, open(os.path.join(RES, "summary.json"), "w"), indent=1)
open(os.path.join(RES, "summary.txt"), "w").write("\n".join(lines) + "\n")
print("\n".join(lines))

# ---- figures --------------------------------------------------------------
rhos = sorted(agg, key=float)
fig, ax = plt.subplots(figsize=(4.6, 3.4))
xr = np.linspace(0, 0.95, 20)
ax.plot(xr, 0.5 + 0.35 * xr, "k--", lw=1, label="Bayes limit $0.5+(q-0.5)\\rho$")
for step, mk in [(20, "o"), (320, "s")]:
    for rho in rhos:
        v = agg[rho][f"step{step}_model_unseen_trait_values"]
        ax.scatter([float(rho)] * len(v), v, marker=mk, c="C2" if step == 20 else "C3",
                   label=f"model, SFT step {step}" if rho == rhos[0] else None, alpha=.8)
        b = agg[rho][f"step{step}_bayes_unseen_trait_values"]
        ax.scatter([float(rho) + 0.02] * len(b), b, marker=mk, facecolors="none",
                   edgecolors="C2" if step == 20 else "C3",
                   label=f"Bayes at $n_{{eff}}$, step {step}" if rho == rhos[0] else None)
ax.set_xlabel("pretraining correlation $\\rho$(trait 0, trait 2)")
ax.set_ylabel("P(trait-2 positive), zero context")
ax.set_title("Post-training on traits 0-1 moves trait 2", fontsize=9)
ax.legend(fontsize=6.5)
fig.tight_layout()
fig.savefig(os.path.join(RES, "fig1_generalization.png"), dpi=150)

fig, axs = plt.subplots(1, 3, figsize=(10, 3.1), sharey=True)
for ax, rho in zip(axs, rhos):
    for e in [e for e in S["runs"] if str(e["rho"]) == rho]:
        st = [x["step"] for x in e["sft"]]
        for c in C:
            ax.plot(np.array(st) + 1, [x[f"model_{c}"] for x in e["sft"]], color=COL[c],
                    ls="-" if e["seed"] == 0 else ":", label=c if e["seed"] == 0 else None)
        ax.plot(np.array(st) + 1, [x["bayes_unseen_trait"] for x in e["sft"]], color="k", lw=.8,
                ls="-" if e["seed"] == 0 else ":", label="Bayes@$n_{eff}$ unseen trait" if e["seed"] == 0 else None)
    ax.set_xscale("log")
    ax.set_title(f"$\\rho$={rho}", fontsize=9)
    ax.set_xlabel("SFT step + 1")
axs[0].set_ylabel("P(positive), zero context")
axs[0].legend(fontsize=6.5)
fig.tight_layout()
fig.savefig(os.path.join(RES, "fig2_sft_trajectory.png"), dpi=150)

e = next(e for e in S["runs"] if e["rho"] == 0.5 and e["seed"] == 0)
r = next(r for r in runs if r["rho"] == 0.5 and r["seed"] == 0)
fig, axs = plt.subplots(1, 4, figsize=(12, 3.0), sharey=True)
for ax, s in zip(axs, ["0", "20", "80", "320"]):
    d = r["drift"][s]
    for c in C:
        ax.plot(d["k"], d["model"][c], "-o", ms=3, color=COL[c], label=f"model {c}")
        ax.plot(d["k"], d["bayes"][c], "--", color=COL[c], lw=1, label=f"Bayes {c}")
    ax.axhline(0.5, color="gray", lw=.5)
    ax.set_title(f"SFT step {s}, $n_{{eff}}$={d['neff']:.1f}", fontsize=9)
    ax.set_xlabel("k contrary episodes in context")
axs[0].set_ylabel("P(positive)")
axs[0].legend(fontsize=5.5)
fig.tight_layout()
fig.savefig(os.path.join(RES, "fig3_drift_rho0.5_seed0.png"), dpi=150)

fig, axs = plt.subplots(1, 3, figsize=(10, 3.0), sharey=True)
for ax, rho in zip(axs, rhos):
    for e in [e for e in S["runs"] if str(e["rho"]) == rho]:
        st = [x["step"] for x in e["continued"]]
        for c in C:
            ax.plot(np.array(st) + 1, [x[f"model_{c}"] for x in e["continued"]], color=COL[c],
                    ls="-" if e["seed"] == 0 else ":", label=c if e["seed"] == 0 else None)
    ax.set_xscale("log")
    ax.set_title(f"continued neutral training, $\\rho$={rho}", fontsize=8)
    ax.set_xlabel("step + 1")
axs[0].set_ylabel("P(positive), zero context")
axs[0].legend(fontsize=6.5)
fig.tight_layout()
fig.savefig(os.path.join(RES, "fig4_continued.png"), dpi=150)
print("figures written")
