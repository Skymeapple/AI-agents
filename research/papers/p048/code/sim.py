"""Synthetic validation of the diagnostics on four ground-truth regimes.

Each regime generates n item-level CE trajectories on a grid of scale s
(ln compute), with L answer tokens, plus Gaussian noise on ln CE.  We then
compute item-level and aggregate statistics and check that they separate
the regimes.  Also verifies Proposition 1 (SEM width = GUMBEL_WIDTH / alpha;
s50 shift = ln L / alpha) numerically.

Output: ../results/sim_summary.json, ../results/fig_sim.png
"""
import json
import os

import numpy as np

from diagnostics import (GUMBEL_WIDTH, concentration_excess, crossing,
                         forecast_error, width)

OUT = os.path.join(os.path.dirname(__file__), "..", "results")
L, V0 = 6, np.log(16.0)
s = np.linspace(0, 12, 64)
rng = np.random.default_rng(0)
n = 400
noise = 0.05


def sig(x):
    return 1 / (1 + np.exp(-x))


def regime(name):
    if name == "A_powerlaw_homog":
        c = rng.normal(0, 0.2, n)[:, None]
        lce = np.log(V0) + c - 0.5 * s[None]
    elif name == "B_step_homog":
        tau = 6 + rng.normal(0, 0.1, n)[:, None]
        lce = np.log(V0 * sig(-(s[None] - tau) / 0.15) + 1e-3) - 0.05 * s[None]
    elif name == "C_step_dispersed":
        tau = rng.uniform(2, 10, n)[:, None]
        lce = np.log(V0 * sig(-(s[None] - tau) / 0.15) + 1e-3) - 0.05 * s[None]
    elif name == "D_powerlaw_dispersed":
        a = rng.uniform(0.3, 0.8, n)[:, None]
        lce = np.log(V0) - a * s[None]
    elif name == "E_exponential_dispersed":
        # per-item exponential convergence in compute, rates spread over 4 decades
        k = 10 ** rng.uniform(-4.5, -0.5, n)[:, None]
        lce = np.log(V0) - k * np.exp(s[None])
    lce = np.maximum(np.minimum(lce, np.log(V0)), np.log(1e-8)) + rng.normal(0, noise, lce.shape)
    return np.exp(lce)


def summarise(ce):
    item_eps, item_E, item_W, item_D = [], [], [], []
    for i in range(len(ce)):
        e, _ = forecast_error(s, ce[i], L)
        item_eps.append(e)
        dd, ee = concentration_excess(s, ce[i], V0 + 0.1, return_fraction=True)
        item_E.append(ee); item_D.append(dd)
        item_W.append(width(s, np.exp(-L * ce[i])))
    item_eps, item_E, item_W, item_D = map(np.array, (item_eps, item_E, item_W, item_D))
    agg_D, agg_E = concentration_excess(s, agg_ce := ce.mean(0), V0 + 0.1, return_fraction=True)
    s50 = np.array([crossing(s, ce[i], np.log(2) / L, "down") for i in range(len(ce))])
    agg_ce = ce.mean(0)
    agg_sem = np.exp(-L * ce).mean(0)
    agg_eps, agg_alpha = forecast_error(s, agg_ce, L)
    fin = item_eps[~np.isnan(item_eps)]
    return {
        "item_E_median": float(np.nanmedian(item_E)),
        "item_abs_eps_median": float(np.median(np.abs(fin))) if len(fin) else None,
        "item_frac_eps_gt_ln2_or_inf": float(np.mean(fin > np.log(2))) if len(fin) else None,
        "item_SEM_width_median": float(np.nanmedian(item_W)),
        "agg_E": float(agg_E), "agg_D": float(agg_D),
        "item_D_median": float(np.nanmedian(item_D)),
        "item_frac_D_gt_075": float(np.nanmean(item_D > 0.75)),
        "agg_eps": float(agg_eps),
        "agg_SEM_width": float(width(s, agg_sem)),
        "aggregation_ratio": float(width(s, agg_sem) / np.nanmedian(item_W)),
        "dispersion_ratio": float(np.subtract(*np.nanpercentile(s50, [75, 25])) / np.nanmedian(item_W)),
    }


def prop1_check():
    """Pure power law ln CE = ln V0 - alpha s: SEM width and s50 vs L."""
    out = []
    ss = np.linspace(-5, 40, 20001)
    for alpha in (0.25, 0.5, 1.0):
        for LL in (1, 4, 16, 64):
            ce = V0 * np.exp(-alpha * ss)
            sem = np.exp(-LL * ce)
            out.append({"alpha": alpha, "L": LL,
                        "width": float(width(ss, sem)),
                        "width_pred": float(GUMBEL_WIDTH / alpha),
                        "s50": float(crossing(ss, sem, 0.5, "up")),
                        "s50_pred": float((np.log(V0) - np.log(np.log(2) / LL)) / alpha)})
    return out


def main():
    res = {"settings": {"L": L, "n_items": n, "grid_points": len(s), "noise_sd_lnCE": noise},
           "prop1": prop1_check(), "regimes": {}}
    curves = {}
    for name in ["A_powerlaw_homog", "B_step_homog", "C_step_dispersed", "D_powerlaw_dispersed",
                 "E_exponential_dispersed"]:
        ce = regime(name)
        res["regimes"][name] = summarise(ce)
        curves[name] = ce
        print(name, json.dumps(res["regimes"][name]))
    with open(os.path.join(OUT, "sim_summary.json"), "w") as f:
        json.dump(res, f, indent=1)

    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    fig, ax = plt.subplots(2, 5, figsize=(17, 6), sharex=True)
    for j, (name, ce) in enumerate(curves.items()):
        for i in range(0, n, 40):
            ax[0, j].plot(s, np.log(np.maximum(ce[i], 1e-8)), color="0.7", lw=0.7)
        ax[0, j].plot(s, np.log(ce.mean(0)), color="C0", lw=2, label="ln mean CE")
        ax[0, j].axhline(np.log(np.log(2) / L), ls="--", color="k", lw=0.8)
        ax[0, j].set_title(name.replace("_", " "), fontsize=9)
        for i in range(0, n, 40):
            ax[1, j].plot(s, np.exp(-L * ce[i]), color="0.7", lw=0.7)
        ax[1, j].plot(s, np.exp(-L * ce).mean(0), color="C3", lw=2, label="mean SEM")
        ax[1, j].set_xlabel("s = ln compute (a.u.)")
    ax[0, 0].set_ylabel("ln CE (grey: items)")
    ax[1, 0].set_ylabel("sampled exact match")
    ax[0, 0].legend(fontsize=8); ax[1, 0].legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(os.path.join(OUT, "fig_sim.png"), dpi=130)


if __name__ == "__main__":
    main()
