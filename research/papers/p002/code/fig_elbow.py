"""Figure 4 (revision r3): the Poisson limit and the elbow at s = k/n = 2.  Reads results/poisson_bounds.csv,
results/poisson_exponents.csv and results/horizon_law_bounds_merged.csv; writes results/fig_elbow.png and results/poisson_horizon.csv
(horizon s* = k*/n in the n -> infinity limit, log-interpolated in s)."""
import os
import numpy as np, pandas as pd
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
RES = os.path.join(os.path.dirname(__file__), "..", "results")
P = pd.read_csv(os.path.join(RES, "poisson_bounds.csv"))
E = pd.read_csv(os.path.join(RES, "poisson_exponents.csv"))
F = pd.read_csv(os.path.join(RES, "horizon_law_bounds_merged.csv")); F["s"] = F.k / F.n
fig, ax = plt.subplots(1, 3, figsize=(14, 4))
cols = plt.cm.viridis(np.linspace(0, 0.9, 6))
for c, s in zip(cols, [1, 2, 3, 4, 8, 16]):
    d = P[P.s == s]
    ax[0].loglog(d.M, d.R_up, "-", color=c, label=f"s = {s}")
    ax[0].loglog(d.M, d.R_lo, "--", color=c)
ax[0].set_xlabel("number of tasks M"); ax[0].set_ylabel("95% half-width (n → ∞)")
ax[0].set_title("Poisson limit: achieved (solid) / impossible (dashed)"); ax[0].legend(fontsize=7)
e = E[E.M_from == 1e8]
ss = np.linspace(1, 16, 400)
ax[1].plot(ss, np.minimum(0.5, 1 / ss), "k-", lw=1, label="min(1/2, 1/s)")
ax[1].plot(e.s, e.slope_lo, "v", color="C3", label="slope of lower bound")
ax[1].plot(e.s, e.slope_up, "^", color="C0", label="slope of upper bound")
ax[1].axvline(2, color="gray", ls=":")
ax[1].set_xscale("log"); ax[1].set_xlabel("extrapolation ratio s = k/n"); ax[1].set_ylabel("-d log R / d log M  (M = 10^8..10^10)")
ax[1].set_title("Elbow at k = 2n"); ax[1].legend(fontsize=7)
m = F.merge(P[["s", "M", "R_lo"]], on=["s", "M"], suffixes=("", "_P"))
for c, M in zip(cols, [1e3, 1e4, 1e5, 1e6]):
    d = m[(m.M == M) & (m.s == 4)].sort_values("n")
    ax[2].semilogx(d.n, d.R_lo / d.R_lo_P, "o-", color=c, label=f"M = {M:.0e}, s = 4")
ax[2].axhline(1, color="k", lw=0.8)
ax[2].set_xlabel("rollouts per task n"); ax[2].set_ylabel("finite-n lower bound / Poisson limit")
ax[2].set_title("Convergence to the Poisson limit (Theorem 6)"); ax[2].legend(fontsize=7)
plt.tight_layout(); plt.savefig(os.path.join(RES, "fig_elbow.png"), dpi=150)


def cross(ss, vv, d):
    for i in range(len(ss) - 1):
        if vv[i] <= d < vv[i + 1]:
            return float(np.exp(np.log(ss[i]) + (np.log(d) - np.log(vv[i])) * (np.log(ss[i + 1]) - np.log(ss[i]))
                                / (np.log(vv[i + 1]) - np.log(vv[i]))))
    return np.nan


rows = []
for d in [0.01, 0.02, 0.05]:
    for M, g in P.groupby("M"):
        g = g.sort_values("s")
        rows.append(dict(delta=d, M=M, s_ach=cross(g.s.values, g.R_up.values, d), s_imp=cross(g.s.values, g.R_lo.values, d)))
H = pd.DataFrame(rows); H["ratio"] = H.s_imp / H.s_ach
H.to_csv(os.path.join(RES, "poisson_horizon.csv"), index=False, float_format="%.4g")
print(H.round(2).to_string())
