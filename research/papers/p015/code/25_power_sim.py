"""Round 4: power of the real 20-agent shape test (Prop. 4c) against changes of spread (reviewer r3, major 1).

Truth: the crossed agent x task model fitted to all TH1.1 runs (crossed.py; common k, Gaussian shared task
effect u_i with agent loadings lam_a, agent-specific frailty tau_a), simulated on the real design (all 20 agents,
the 228 shared tasks, every agent's real run counts):
    log Lambda_ai = mu_a + k log(T_i/60) + f(T_i) lam_a u_i + tau_a w_ai,
with f = 1 below 1 h and f = SPREAD above 1 h.  Scenarios: SPREAD in {0.4, 0.7, 1.0, 1.3, 1.6}, and 'Mix' (SPREAD
= 1, 30% of tasks >= 1 h impossible for every agent).  Each simulated data set is analysed exactly as the real
one in 18_refit_bootstrap.py: per agent, NPMLE on T < 1 h, shift to match the observed pass@1 of the target band,
predict pass^2 and pass^4; the statistic is the mean over agents of (predicted - observed).
Output: results/power_sim.csv (per simulation), results/power_sim_summary.txt
Usage: python3 25_power_sim.py NPROC NSIM
"""
import sys
import numpy as np
import pandas as pd
import torch
from multiprocessing import Pool
from scipy.special import comb
from common import *
from crossed import Crossed, build_arrays
import fastnp

torch.set_num_threads(1)
d = load_runs()
AG, TASKS, N, S, T = build_arrays(d)
m = Crossed(N, S, T, G="gauss", nu=15, nw=9, common_k=True)
th, _ = m.fit(m.init(mu=np.zeros(m.A), k=np.full(m.A, 1.4)), iters=300, outer=3)
MU = th[m.sl["mu"]].numpy()
K = float(th[m.sl["k"]][0])
LAM = np.exp(th[m.sl["loglam"]].numpy())
TAU = np.exp(th[m.sl["logtau"]].numpy())
LT = np.log(T / T_REF)
LONG = T >= 60
SCEN = [("D-0.4", 0.4, 0), ("D-0.7", 0.7, 0), ("S0", 1.0, 0), ("D+1.3", 1.3, 0), ("D+1.6", 1.6, 0), ("Mix30", 1.0, 0.3)]


def ust(s, n, j):
    return np.where(n >= j, comb(s, j) / np.maximum(comb(n, j), 1), np.nan)


def beta_mom(Sm, H, j):
    H = min(max(H, 1e-6), 0.999)
    c = (1 - H) / H
    a, b = Sm * c, (1 - Sm) * c
    return float(np.prod([(a + r) / (a + b + r) for r in range(j)]))


def one(args):
    name, spread, imp, rep = args
    rng = np.random.default_rng(7000 + 1000 * [x[0] for x in SCEN].index(name) + rep)
    u = rng.standard_normal(len(T)) * np.where(LONG, spread, 1.0)
    eta = MU[:, None] + K * LT[None, :] + LAM[:, None] * u[None, :] + TAU[:, None] * rng.standard_normal(N.shape)
    p = np.exp(-np.exp(np.clip(eta, -40, 8)))
    if imp > 0:
        p[:, LONG & (rng.random(len(T)) < imp)] = 0.0
    s = rng.binomial(N.astype(int), p).astype(float)
    rows = []
    for a in range(len(AG)):
        n_, s_ = N[a], s[a]
        has = n_ > 0
        tr = has & (T < 60)
        f = fastnp.fit_k(n_[tr], s_[tr], T[tr])
        Str = float(np.mean(s_[tr] / n_[tr]))
        Htr = (np.nanmean(ust(s_[tr], n_[tr], 2)) - Str ** 2) / (Str * (1 - Str))
        for band, hi in (("[1h,4h)", 240.0), (">=1h", np.inf)):
            te = has & (T >= 60) & (T < hi)
            e1 = f["k"] * np.log(T[te] / T_REF)
            obs1 = float(np.mean(s_[te] / n_[te]))
            rec = dict(scen=name, rep=rep, alias=AG[a], band=band, obs1=obs1,
                       err1=float(fastnp.moments_at(f["pi"], e1, 1)[:, 0].mean()) - obs1)
            if 0 < obs1 < 1:
                dl = fastnp.shift_to_match(f["pi"], e1, obs1)
                M = fastnp.moments_at(f["pi"], e1 + dl, 4)
                for j in (2, 4):
                    uu = ust(s_[te], n_[te], j)
                    ok = np.isfinite(uu)
                    rec[f"G{j}"] = float(M[ok, j - 1].mean() - uu[ok].mean())
                    rec[f"beta{j}"] = beta_mom(obs1, Htr, j) - float(uu[ok].mean())
            rows.append(rec)
    return rows


if __name__ == "__main__":
    import warnings
    warnings.filterwarnings("ignore")
    nproc, nsim = int(sys.argv[1]), int(sys.argv[2])
    jobs = [(nm, sp, im, r) for nm, sp, im in SCEN for r in range(nsim)]
    out = []
    with Pool(nproc) as pool:
        for i, r in enumerate(pool.imap_unordered(one, jobs)):
            out.extend(r)
            if i % 10 == 0:
                print("sims done:", i + 1, "of", len(jobs), flush=True)
    D = pd.DataFrame(out)
    D.to_csv(f"{RES}/power_sim.csv", index=False)
    # agent-mean statistic per simulation (agents with 0 < obs1 < 1 enter the pass^j means, as in the real test)
    A = D.groupby(["scen", "rep", "band"]).agg(err1=("err1", "mean"), G2=("G2", "mean"), G4=("G4", "mean"),
                                               beta2=("beta2", "mean"), beta4=("beta4", "mean")).reset_index()
    B = pd.read_csv(f"{RES}/refit_boot_draws.csv")
    B = B[(B.draw == 0) & (B.cut == 60.0) & (~B.exclSWAA) & (~B.nn)]
    obs = {(">=1h" if bd == ">=C" else "[1h,4h)"): dict(G4=float((g.G4 - g.obs4).mean()), beta4=float((g.beta4 - g.obs4).mean()),
                                                         G2=float((g.G2 - g.obs2).mean()), beta2=float((g.beta2 - g.obs2).mean()))
           for bd, g in B.groupby("band")}
    L = [f"Power of the 20-agent shape test (truth: crossed model fitted to TH1.1, k = {K:.2f}, median lam {np.median(LAM):.2f}, "
         f"median tau {np.median(TAU):.2f}); {nsim} simulated data sets per scenario.",
         "Statistic = mean over agents of (predicted - observed) pass^j given observed pass@1; acceptance region = "
         "central 95% of the S0 (no change) simulations.  'obs' = the real TH1.1 value (draw 0)."]
    for band, g in A.groupby("band"):
        L.append(f"\nTarget {band}")
        null = g[g.scen == "S0"]
        for stat in ("G4", "beta4", "G2", "beta2"):
            lo, hi = np.nanquantile(null[stat], [0.025, 0.975])
            L.append(f"  {stat}: S0 95% region [{lo:+.3f}, {hi:+.3f}]; observed TH1.1 {obs[band][stat]:+.3f}")
            for sc, h in g.groupby("scen", sort=False):
                x = h[stat].dropna()
                L.append(f"     {sc:6s} mean {x.mean():+.3f} sd {x.std():.3f}  power {np.mean((x < lo) | (x > hi)):.2f}  "
                         f"P(|stat - obs| <= 0.01) {np.mean(np.abs(x - obs[band][stat]) <= 0.01):.2f}")
        for sc, h in g.groupby("scen", sort=False):
            L.append(f"  pass@1 forecast error under {sc}: {h.err1.mean():+.3f} (sd {h.err1.std():.3f})")
    open(f"{RES}/power_sim_summary.txt", "w").write("\n".join(L) + "\n")
    print("\n".join(L))
