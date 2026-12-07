"""Revision r4: Figure 4 (design reach).  Needs results/design_reach_bounds_D{32,64}.csv and
results/design_reach_exponents_D{32,64}.csv from exp_design_reach.py.  Also writes results/design_reach_horizon.csv:
the number of tasks M at which each design's certified half-width (R_up) reaches delta, and below which its
rigorous lower bound (R_lo) exceeds delta (log-log interpolation in M)."""
import os
import numpy as np, pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

RES = os.path.join(os.path.dirname(__file__), "..", "results")


def cross(M, R, delta):
    lm, lr = np.log10(M), np.log10(R)
    for i in range(len(M) - 1):
        if lr[i] > np.log10(delta) >= lr[i + 1]:
            f = (lr[i] - np.log10(delta)) / (lr[i] - lr[i + 1])
            return 10 ** (lm[i] + f * (lm[i + 1] - lm[i]))
    return np.nan if lr[-1] > np.log10(delta) else M[0]


def main():
    b = pd.concat([pd.read_csv(os.path.join(RES, f"design_reach_bounds_D{D}.csv")) for D in (32, 64)
                   if os.path.exists(os.path.join(RES, f"design_reach_bounds_D{D}.csv"))])
    e = pd.concat([pd.read_csv(os.path.join(RES, f"design_reach_exponents_D{D}.csv")) for D in (32, 64)
                   if os.path.exists(os.path.join(RES, f"design_reach_exponents_D{D}.csv"))])
    rows = []
    for (d, D, s), g in b.groupby(["design", "D", "s"]):
        g = g.sort_values("M")
        for delta in (0.05, 0.02, 0.01):
            rows.append(dict(design=d, D=D, s=s, delta=delta,
                             M_achieved=cross(g.M.values, g.R_up.values, delta),
                             M_impossible_below=cross(g.M.values, g.R_lo.values, delta)))
    hz = pd.DataFrame(rows)
    hz.to_csv(os.path.join(RES, "design_reach_horizon.csv"), index=False, float_format="%.4g")
    print(hz.to_string())

    fig, ax = plt.subplots(1, 2, figsize=(12, 4.6))
    D0 = 32
    cols = {1.5: "C0", 2.0: "C3", 3.0: "C2"}
    for s, c in cols.items():
        for d, ls in (("FULL", "-"), ("FS", "--")):
            g = b[(b.design == d) & (b.D == D0) & (np.isclose(b.s, s))].sort_values("M")
            ax[0].fill_between(g.M, g.R_lo, g.R_up, color=c, alpha=0.12 if d == "FULL" else 0.25)
            ax[0].plot(g.M, g.R_lo, ls, color=c, lw=1.5, label=f"{d}, s={s:g}")
    ax[0].set_xscale("log"); ax[0].set_yscale("log"); ax[0].set_xlabel("number of tasks M")
    ax[0].set_ylabel("minimax 95% half-width (band: [R_lo, R_up])")
    ax[0].set_title(f"Full records (solid) vs first-success (dashed), depth D={D0}")
    ax[0].legend(fontsize=7, ncol=2)
    ss = np.linspace(0.5, 4, 400)
    ax[1].plot(ss, np.minimum(0.5, 1 / ss), "k-", label="full records: min(1/2, 1/s) (Thm 7)")
    ax[1].plot(ss, np.where(ss <= 1, 0.5, np.arcsin(np.minimum(1, 1 / ss)) / np.pi), "k--",
               label="first success: (1/pi) arcsin(1/s), achievable exponent (Prop 9)")
    for d, m in (("FULL", "o"), ("FS", "s")):
        for D, fc in ((32, "C0"), (64, "C1")):
            g = e[(e.design == d) & (e.D == D) & (e.M_from == 1e6)]
            if len(g):
                ax[1].scatter(g.s, g.slope_lo, marker=m, facecolors="none", edgecolors=fc,
                              label=f"{d}, D={D}: slope of R_lo, M=1e6-1e8")
    ax[1].axvline(1, color="grey", lw=0.5); ax[1].axvline(2, color="grey", lw=0.5)
    ax[1].set_xlabel("extrapolation ratio s = k/D"); ax[1].set_ylabel("rate exponent  -dlog R / dlog M")
    ax[1].set_title("Reach: s=2 (full records) vs s=1 (first success)")
    ax[1].set_ylim(0.05, 1.0); ax[1].legend(fontsize=6, loc="upper right")
    fig.tight_layout()
    fig.savefig(os.path.join(RES, "fig_reach.png"), dpi=150)


if __name__ == "__main__":
    main()
