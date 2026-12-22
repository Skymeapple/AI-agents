"""Aggregate result JSONs into results/summary.txt and two figures."""
import json, numpy as np
from collections import defaultdict
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt

R = "../results/"
out = []
def P(*a):
    out.append(" ".join(str(x) for x in a))

def table(rows, sel, by, keys):
    g = defaultdict(list)
    for r in rows:
        if sel(r):
            g[tuple(r[b] for b in by)].append([r[k] for k in keys])
    return {k: (np.mean(v, 0), np.std(v, 0), len(v)) for k, v in sorted(g.items())}

def show(title, t, by, keys):
    P("\n## " + title); P("| " + " | ".join(list(by) + keys) + " | n |"); P("|" + "---|" * (len(by) + len(keys) + 1))
    for k, (m, s, n) in t.items():
        P("| " + " | ".join([str(x) for x in k] + [f"{a:.3f}" for a in m]) + f" | {n} |")

A = json.load(open(R + "exp_a_swap.json"))
P("# Exp A: swap test (similarity = symmetric mean-max |r| of unit activations on a common probe)")
P("| method | condition | similarity | sd | n_pairs | drop below seed floor | matched fraction (|r|>0.95) | sd |"); P("|---|---|---|---|---|---|---|---|")
for m, v in A.items():
    for c, x in v.items():
        P(f"| {m} | {c} | {x['similarity']:.3f} | {x['sd']:.3f} | {x['n_pairs']} | {x.get('sensitivity_above_seed_floor', float('nan')):.3f} | {x['matched_fraction_r95']:.3f} | {x['matched_fraction_r95_sd']:.3f} |")

B = json.load(open(R + "exp_b_closure.json"))
sae = lambda r: r["method"] == "sae"
k1 = ["split", "merged_only", "split_and_merged", "other", "l0", "alive"]
show("Exp B: SAE atom classification (fraction of the 12 pairs), L0, alive latents", table(B, sae, ["rho", "N"], k1), ["rho", "N"], k1)
k2 = ["recon_nmse_ondist", "recon_nmse_split", "splice_nmse_sum_ondist", "splice_nmse_sum_split", "splice_nmse_sum_cofire",
      "splice_nmse_single_ondist", "splice_nmse_single_split", "splice_nmse_single_cofire", "edges_sum", "edges_single"]
tB = table(B, sae, ["rho", "N"], k2)
show("Exp B: SAE reconstruction / splice NMSE and circuit edges per output", tB, ["rho", "N"], k2)
k3 = ["splice_nmse_ondist", "splice_nmse_split", "splice_nmse_cofire"]
tT = table(B, lambda r: r["method"] == "transcoder", ["reader", "rho"], k3)
show("Exp B: transcoder (N=24) NMSE against the reader's output", tT, ["reader", "rho"], k3)

B2 = json.load(open(R + "exp_b2_completion.json"))
P("\n## Exp B2 (analytic): merged dictionary, encoder completion alpha, splice NMSE")
for r in B2["analytic"]:
    P({k: round(v, 4) for k, v in r.items()})
k4 = ["alpha_mean", "alpha_sd_over_pairs", "additivity_ratio", "other_latents_active_on_single_factor"]
show("Exp B2 (trained SAEs): completion chosen by the merged latent", table(B2["trained"], lambda r: True, ["rho", "N"], k4), ["rho", "N"], k4)

C = json.load(open(R + "exp_c_trained.json"))
k5 = [k for k in C[0] if k not in ("rho", "seed")]
tC = table(C, lambda r: True, ["rho"], k5)
show("Exp C: trained MLP (target reads first factor of each pair), units fitted on the same D_rho", tC, ["rho"], k5)
open(R + "summary.txt", "w").write("\n".join(out) + "\n")

rhos = sorted({r["rho"] for r in B}); x = np.arange(len(rhos)); lab = [str(r) for r in rhos]
tA = table(B, sae, ["rho", "N"], k1)
fig, ax = plt.subplots(1, 3, figsize=(15, 4))
for N, c in zip([12, 24, 36], ["C0", "C1", "C2"]):
    ax[0].plot(x, [tA[(r, N)][0][0] + tA[(r, N)][0][2] for r in rhos], "o-", c=c, label=f"SAE N={N}")
    ax[1].plot(x, [tB[(r, N)][0][6] for r in rhos], "o-", c=c, label=f"SAE N={N}, isolated-factor probe")
    ax[1].plot(x, [tB[(r, N)][0][5] for r in rhos], "o:", c=c, label=f"SAE N={N}, training distribution")
    ax[2].plot(x, [tB[(r, N)][0][9] for r in rhos], "o-", c=c, label=f"SAE N={N}")
ax[1].plot(x, [tT[("single", r)][0][1] for r in rhos], "k^--", label="transcoder N=24, isolated-factor probe")
ax[2].axhline(1, c="k", ls="--", lw=1, label="true mechanism (1 factor)")
ax[0].set_ylabel("fraction of pairs with both factors resolved"); ax[1].set_ylabel("splice NMSE, single-factor reader")
ax[2].set_ylabel("feature-to-output edges per output")
ax[1].set_yscale("symlog", linthresh=1e-3)
for a in ax:
    a.set_xticks(x); a.set_xticklabels(lab); a.set_xlabel("within-pair co-occurrence rho of the fitting data"); a.legend(fontsize=7)
plt.tight_layout(); plt.savefig(R + "fig1_closure.png", dpi=130); plt.close()

fig, ax = plt.subplots(1, 2, figsize=(11, 4))
g = lambda k: [tC[(r,)][0][k5.index(k)] for r in rhos]
ax[0].plot(x, g("distinction_index"), "ks-", label="model distinction index (from behaviour on isolated factors)")
for N, c in zip([12, 24, 36], ["C0", "C1", "C2"]):
    ax[0].plot(x, g(f"sae{N}_split_frac"), "o-", c=c, label=f"SAE N={N}: pairs resolved")
    ax[1].plot(x, g(f"sae{N}_splice_nmse_split"), "o-", c=c, label=f"SAE N={N}")
ax[1].plot(x, g("tc24_nmse_split"), "k^--", label="transcoder N=24")
ax[1].set_yscale("symlog", linthresh=1e-3)
ax[0].set_ylabel("fraction / index"); ax[1].set_ylabel("NMSE vs trained model on isolated-factor probe")
for a in ax:
    a.set_xticks(x); a.set_xticklabels(lab); a.set_xlabel("within-pair co-occurrence rho (model AND units fitted on D_rho)"); a.legend(fontsize=7)
plt.tight_layout(); plt.savefig(R + "fig2_mismatch_window.png", dpi=130); plt.close()
print("\n".join(out))
