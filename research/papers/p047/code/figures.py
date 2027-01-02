"""Figures from the saved results (no new computation)."""
import os
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

R = os.path.join(os.path.dirname(__file__), "..", "results")
COL = {"top_attr": "#4C72B0", "random": "#8C8C8C", "known_top_attr": "#DD8452",
       "complement": "#55A868", "complement_misspec": "#937860"}
LAB = {"top_attr": "top-|attribution|", "random": "random", "known_top_attr": "known-features top-|attr.|",
       "complement": "complementarity (ours)", "complement_misspec": "complementarity, misspecified b"}

# Fig 1: synthetic regimes, accuracy vs k at alpha = 0.63
d = pd.read_csv(os.path.join(R, "synth_regimes.csv"))
d = d[d.alpha == "0.63"]
fig, axs = plt.subplots(1, 3, figsize=(12, 3.4), sharey=False)
for ax, reg in zip(axs, ["R1_aleatoric", "R2_complementary", "R3_anticomplementary"]):
    x = d[d.regime == reg]
    base = x[x.rule == "none"].acc.iloc[0]
    ax.axhline(base, color="k", lw=1, ls="--", label="AI alone / no explanation")
    for rule in ["top_attr", "random", "known_top_attr", "complement"]:
        z = x[x.rule == rule].sort_values("k")
        ax.plot(z.k, z.acc, "o-", color=COL[rule], label=LAB[rule], ms=4)
    ax.set_title(reg.replace("_", " "))
    ax.set_xlabel("features shown (k)")
axs[0].set_ylabel("decision accuracy")
axs[0].legend(fontsize=7, frameon=False)
fig.tight_layout()
fig.savefig(os.path.join(R, "fig1_synth_regimes.png"), dpi=150)

# Fig 2: phase diagram
p = pd.read_csv(os.path.join(R, "synth_phase.csv"))
piv = p.pivot(index="b_over_a", columns="alpha", values="acc_gain")
fig, ax = plt.subplots(figsize=(5.2, 3.8))
lim = np.abs(piv.values).max()
im = ax.imshow(piv.values, origin="lower", aspect="auto", cmap="RdBu", vmin=-lim, vmax=lim,
               extent=[-0.5, len(piv.columns) - 0.5, -0.5, len(piv.index) - 0.5])
ax.set_xticks(range(len(piv.columns))); ax.set_xticklabels(piv.columns)
ax.set_yticks(range(len(piv.index))); ax.set_yticklabels(piv.index)
al = np.linspace(0.1, 1.0, 200)
thr = np.sqrt((2 - al) / al)
ax.plot((al - 0.1) / 0.1, np.interp(thr, piv.index.values, np.arange(len(piv.index))), "k-",
        label=r"theory: $b/a=\sqrt{(2-\alpha)/\alpha}$")
ax.set_xlabel(r"user's weight on own belief $\alpha$"); ax.set_ylabel("user error / model error (b/a)")
ax.legend(fontsize=7, loc="upper right")
fig.colorbar(im, label="accuracy gain from showing the feature")
fig.tight_layout()
fig.savefig(os.path.join(R, "fig2_phase.png"), dpi=150)

# Fig 3: credit, gain vs rho at k=3
g = pd.read_csv(os.path.join(R, "credit_summary_table.csv"))
fig, axs = plt.subplots(1, 2, figsize=(10, 3.4), sharey=True)
for ax, nt in zip(axs, [100, 300]):
    z = g[(g.n_train == nt) & (g.k == 3) & (np.isclose(g.alpha, 0.63))]
    rules = ["top_attr", "random", "known_top_attr", "complement", "complement_misspec"]
    w = 0.16
    for i, rule in enumerate(rules):
        zz = z[z.rule == rule].sort_values("rho")
        xs = np.arange(len(zz)) + (i - 2) * w
        ax.bar(xs, zz.gain_mean, w, yerr=zz.gain_ci95, color=COL[rule], label=LAB[rule])
    ax.axhline(0, color="k", lw=0.8)
    ax.set_xticks(range(3)); ax.set_xticklabels(["b = 0.5 med(a)", "b = 1.0 med(a)", "b = 2.0 med(a)"])
    ax.set_title(f"German Credit, AI trained on n = {nt}, k = 3, alpha = 0.63", fontsize=9)
axs[0].set_ylabel("accuracy change vs. no explanation")
axs[0].legend(fontsize=7, frameon=False)
fig.tight_layout()
fig.savefig(os.path.join(R, "fig3_credit.png"), dpi=150)
print("ok")
