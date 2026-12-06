"""Apply the emergence diagnostics to the trained runs in ../results/runs.

Output: ../results/summary.json, ../results/table_runs.csv,
        ../results/fig_mem.png, ../results/fig_mqar.png, ../results/fig_scale.png
"""
import csv
import glob
import json
import os

import numpy as np
from scipy.stats import spearmanr

from diagnostics import concentration_excess, crossing, forecast_error, width

HERE = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(HERE, "..", "results")
V = {"mem": 16, "mqar": 64}
ABRUPT_D = 0.5  # heuristic threshold on drop fraction D, fixed from sim.py


def analyse(fn):
    z = np.load(fn)
    task = os.path.basename(fn).split("_")[0]
    L = int(z["L"])
    s = np.log(z["compute"])
    lp = z["lp"].astype(float)            # [T, items, L]
    ce = -lp.mean(2)                      # [T, items]
    sem = np.exp(lp.sum(2))               # = exp(-L * ce)
    gem = z["cor"].all(2).astype(float)   # greedy exact match
    tok = z["cor"].mean(2)
    start = np.log(V[task]) + 0.1
    n = ce.shape[1]
    DE = np.array([concentration_excess(s, ce[:, i], start, return_fraction=True) for i in range(n)])
    D, E = DE[:, 0], DE[:, 1]
    agg_D, agg_E = concentration_excess(s, ce.mean(1), start, return_fraction=True)
    fe = [forecast_error(s, ce[:, i], L) for i in range(n)]
    eps = np.array([f[0] for f in fe])
    Wi = np.array([width(s, sem[:, i]) for i in range(n)])
    s50 = np.array([crossing(s, ce[:, i], np.log(2) / L, "down") for i in range(n)])
    # item-level shape statistics only for items that actually emerge (reach SEM = 1/2)
    D[np.isnan(s50)] = np.nan
    E[np.isnan(s50)] = np.nan
    agg_ce, agg_sem, agg_gem = ce.mean(1), sem.mean(1), gem.mean(1)
    agg_eps, agg_alpha = forecast_error(s, agg_ce, L)
    # power-law reference value of D for the aggregate window: ln2 / R
    i0 = np.where(agg_ce <= start)[0]
    i1 = np.where(agg_ce <= 1e-2)[0]
    R = (s[i1[0]] if len(i1) else s[-1]) - (s[i0[0]] if len(i0) else np.nan)
    emerged = ~np.isnan(s50)
    fin = eps[~np.isnan(eps)]
    out = {
        "file": os.path.basename(fn), "task": task, "d": int(z["d"]), "seed": int(z["seed"]),
        "n_params": int(z["n_params"]), "n_nonemb": int(z["n_nonemb"]), "L": L,
        "n_items": n, "final_step": int(z["steps"][-1]),
        "final_agg_ce": float(agg_ce[-1]), "final_agg_sem": float(agg_sem[-1]),
        "final_agg_greedy_em": float(agg_gem[-1]), "final_token_acc": float(tok[-1].mean()),
        "frac_items_emerged": float(emerged.mean()),
        "item_E_median": float(np.nanmedian(E)) if np.isfinite(E).any() else None,
        "item_n_E": int(np.isfinite(E).sum()),
        "item_abs_eps_median": float(np.median(np.abs(fin))) if len(fin) else None,
        "item_frac_eps_gt_ln2_or_inf": float(np.mean(fin > np.log(2))) if len(fin) else None,
        "item_n_eps": int(len(fin)),
        "item_SEM_width_median": float(np.nanmedian(Wi)) if np.isfinite(Wi).any() else None,
        "item_s50_iqr": float(np.subtract(*np.nanpercentile(s50, [75, 25]))) if emerged.sum() > 3 else None,
        "agg_E": float(agg_E), "agg_D": float(agg_D), "agg_window_R": float(R),
        "agg_D_powerlaw_ref": float(np.log(2) / R),
        "item_D_median": float(np.nanmedian(D)) if np.isfinite(D).any() else None,
        "item_frac_D_gt_half": float(np.nanmean(D > ABRUPT_D)) if np.isfinite(D).any() else None,
        "item_frac_D_gt_075": float(np.nanmean(D > 0.75)) if np.isfinite(D).any() else None,
        "item_n_D": int(np.isfinite(D).sum()),
        "agg_eps": float(agg_eps), "agg_alpha_pre_onset": float(agg_alpha),
        "agg_SEM_width": float(width(s, agg_sem)),
        "agg_greedyEM_width": float(width(s, agg_gem)),
        "agg_ce_s50": float(crossing(s, agg_ce, np.log(2) / L, "down")),
        "agg_sem_s50": float(crossing(s, agg_sem, 0.5, "up")),
    }
    w_item = out["item_SEM_width_median"]
    out["aggregation_ratio"] = (out["agg_SEM_width"] / w_item) if w_item else None
    out["dispersion_ratio"] = (out["item_s50_iqr"] / w_item) if (w_item and out["item_s50_iqr"] is not None) else None
    if task == "mem":
        r = spearmanr(np.log(z["freq"])[emerged], s50[emerged])
        out["spearman_logfreq_vs_s50"] = float(r.correlation)
        out["spearman_p"] = float(r.pvalue)
        lf = np.log(z["freq"])[emerged]
        out["ols_slope_s50_on_lnfreq"] = float(np.polyfit(lf, s50[emerged], 1)[0])
    curves = dict(s=s, ce=ce, sem=sem, agg_ce=agg_ce, agg_sem=agg_sem, agg_gem=agg_gem,
                  tok=tok.mean(1), E=E, steps=z["steps"])
    return out, curves


def plot_task(task, res, curves, fn):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    keys = sorted([k for k in res if res[k]["task"] == task and res[k]["seed"] == 0],
                  key=lambda k: res[k]["d"])
    fig, ax = plt.subplots(1, 3, figsize=(15, 4.2))
    L = res[keys[0]]["L"]
    for j, k in enumerate(keys):
        c = curves[k]
        ax[0].plot(c["s"], np.log(c["agg_ce"]), color=f"C{j}", lw=2, label=f"d={res[k]['d']}")
        ax[1].plot(c["s"], c["agg_sem"], color=f"C{j}", lw=2, label=f"SEM d={res[k]['d']}")
        ax[1].plot(c["s"], c["agg_gem"], color=f"C{j}", lw=1, ls="--")
    # item trajectories for the largest model, seed 0
    c = curves[keys[-1]]
    idx = np.linspace(0, c["ce"].shape[1] - 1, 25).astype(int)
    for i in idx:
        ax[2].plot(c["s"], np.log(np.maximum(c["ce"][:, i], 1e-6)), color="0.6", lw=0.6)
    ax[2].plot(c["s"], np.log(c["agg_ce"]), color="k", lw=2, label="ln mean CE")
    for a in (ax[0], ax[2]):
        a.axhline(np.log(np.log(2) / L), ls=":", color="k", lw=0.8)
        a.set_ylabel("ln per-token CE")
    ax[1].set_ylabel("exact match (solid: sampled, dashed: greedy)")
    ax[2].set_title(f"25 item trajectories, d={res[keys[-1]]['d']}", fontsize=9)
    for a in ax:
        a.set_xlabel("ln training compute (6 N_nonemb tokens)")
    ax[0].legend(fontsize=8); ax[2].legend(fontsize=8)
    fig.suptitle(task)
    fig.tight_layout()
    fig.savefig(fn, dpi=130)


def main():
    res, curves = {}, {}
    for fn in sorted(glob.glob(os.path.join(RES, "runs", "*.npz"))):
        o, c = analyse(fn)
        res[o["file"]] = o
        curves[o["file"]] = c
        print(json.dumps(o))
    # seed aggregates
    groups = {}
    for o in res.values():
        groups.setdefault(f"{o['task']}_d{o['d']}", []).append(o)
    seedsum = {}
    for g, lst in groups.items():
        row = {"n_seeds": len(lst)}
        for key in ["agg_D", "item_D_median", "item_frac_D_gt_half", "item_frac_D_gt_075",
                    "item_s50_iqr", "agg_ce_s50", "final_agg_sem", "final_agg_greedy_em", "item_E_median",
                    "item_abs_eps_median", "item_frac_eps_gt_ln2_or_inf", "agg_E", "agg_eps",
                    "aggregation_ratio", "dispersion_ratio", "agg_SEM_width", "agg_greedyEM_width",
                    "item_SEM_width_median", "frac_items_emerged", "agg_sem_s50"]:
            v = np.array([x[key] for x in lst if x[key] is not None], float)
            if len(v):
                row[key] = {"mean": float(np.mean(v)), "min": float(np.min(v)), "max": float(np.max(v))}
        seedsum[g] = row
    with open(os.path.join(RES, "summary.json"), "w") as f:
        json.dump({"runs": res, "by_config": seedsum, "abrupt_threshold_D": ABRUPT_D}, f, indent=1)
    cols = ["file", "task", "d", "seed", "n_params", "final_agg_sem", "final_agg_greedy_em",
            "frac_items_emerged", "item_E_median", "item_abs_eps_median",
            "item_frac_eps_gt_ln2_or_inf", "item_SEM_width_median", "item_s50_iqr", "item_D_median", "item_frac_D_gt_half", "item_frac_D_gt_075", "agg_D", "agg_E",
            "agg_eps", "agg_SEM_width", "agg_greedyEM_width", "aggregation_ratio", "dispersion_ratio"]
    with open(os.path.join(RES, "table_runs.csv"), "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(cols)
        for o in res.values():
            w.writerow([round(o[c], 4) if isinstance(o[c], float) else o[c] for c in cols])
    for task in ("mem", "mqar"):
        if any(o["task"] == task for o in res.values()):
            plot_task(task, res, curves, os.path.join(RES, f"fig_{task}.png"))


if __name__ == "__main__":
    main()


def cross_size(fixed_steps={"mem": [300, 1000, 3000, 6000], "mqar": [100, 200, 300, 500, 2000]}):
    """Model-size axis: aggregate metrics of seed-0 runs at fixed training steps."""
    rows = []
    for fn in sorted(glob.glob(os.path.join(RES, "runs", "*_s0.npz"))):
        z = np.load(fn)
        task = os.path.basename(fn).split("_")[0]
        lp = z["lp"].astype(float)
        for st in fixed_steps[task]:
            t = int(np.argmin(np.abs(z["steps"] - st)))
            rows.append({"task": task, "d": int(z["d"]), "n_nonemb": int(z["n_nonemb"]),
                         "step": int(z["steps"][t]),
                         "agg_ce": float(-lp[t].mean()),
                         "agg_sem": float(np.exp(lp[t].sum(1)).mean()),
                         "agg_greedy_em": float(z["cor"][t].all(1).mean()),
                         "token_acc": float(z["cor"][t].mean())})
    rows.sort(key=lambda r: (r["task"], r["step"], r["d"]))
    with open(os.path.join(RES, "table_cross_size.csv"), "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        for r in rows:
            w.writerow({k: (round(v, 4) if isinstance(v, float) else v) for k, v in r.items()})


if __name__ == "__main__":
    cross_size()
