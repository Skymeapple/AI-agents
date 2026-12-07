"""Round 3: (a) what the shape-transfer decomposition detects, under known truths; (b) single-run versus
replicate designs for measuring long tasks, on the real TH1.1 runs.

(a) Simulation on Claude 4 Opus's TH1.1 design (228 tasks, its run counts).  Truth: u_i = a(T_i) + sigma(T_i) z_i,
    z ~ N(0,1), p_i = exp(-exp(u_i)).  Train the NPMLE (k profiled, G free) on T < 1 h, then for targets
    [1 h, 4 h) and >= 1 h report (i) the pass@1 forecast error and (ii) the error in pass^2 and pass^4 predicted
    GIVEN the observed target pass@1 (training G shifted to match; Prop. 4).  30 replicates per scenario.
(b) For each agent with 0.1 < mean pass@1 < 0.9 on tasks >= 4 h, compare at a fixed budget of R new runs on the
    >= 4 h tasks: design A = R distinct tasks x 1 run (pass^4 and pass@4 predicted by transferring the frailty law
    fitted on the < 4 h tasks, with all their replicates); design B = R/4 tasks x 4 runs (plug-in estimates).
    Truth = the full-data value on all >= 4 h tasks of that agent.  1,000 subsamples per agent and budget.
Outputs: results/transfer_sim.csv, results/design_compare.csv, results/transfer_design_summary.txt
"""
import sys
import numpy as np
import pandas as pd
from scipy.special import comb
from common import *
import fastnp

rng = np.random.default_rng(20261206)
d = load_runs()
L = []


def ust(s, n, j):
    return np.where(n >= j, comb(s, j) / np.maximum(comb(n, j), 1), np.nan)


# ------------------------------------------------------------------ (a) simulation
tt = task_table(d[d.alias == "Claude 4 Opus (Inspect)"])
n0, T0 = tt.n.values.astype(float), tt["T"].values.astype(float)
l0 = np.log(T0 / T_REF)
base = -0.5 + 1.5 * l0
kink = -0.5 + np.where(l0 < 0, l0, np.where(l0 < np.log(4), 3 * l0, 3 * np.log(4) + (l0 - np.log(4))))
long = T0 >= 60
SCEN = {
    "S0: invariant, power-law map (k=1.5, sigma=2.5)": (base, np.full_like(l0, 2.5), None),
    "K: invariant shape, kinked location (slope 1 | 3 on 1-4 h | 1)": (kink, np.full_like(l0, 2.5), None),
    "D-: spread falls to sigma=1.0 above 1 h": (base, np.where(long, 1.0, 2.5), None),
    "D+: spread rises to sigma=4.0 above 1 h": (base, np.where(long, 4.0, 2.5), None),
    "Mix: 30% of tasks above 1 h impossible": (base, np.full_like(l0, 2.5), 0.3),
}
rows = []
for name, (a, sig, imp) in SCEN.items():
    for r in range(30):
        u = a + sig * rng.standard_normal(len(a))
        if imp is not None:
            u = np.where(long & (rng.random(len(a)) < imp), 6.0, u)
        p = np.exp(-np.exp(np.clip(u, -40, 8)))
        s = rng.binomial(n0.astype(int), p).astype(float)
        tr = T0 < 60
        f = fastnp.fit_k(n0[tr], s[tr], T0[tr])
        for band, hi in (("[1h,4h)", 240.0), (">=1h", np.inf)):
            te = (T0 >= 60) & (T0 < hi)
            eta = f["k"] * np.log(T0[te] / T_REF)
            obs1 = float(np.mean(s[te] / n0[te]))
            rec = dict(scenario=name, rep=r, band=band, k_win=f["k"], obs1=obs1,
                       err1=float(fastnp.moments_at(f["pi"], eta, 1)[:, 0].mean()) - obs1)
            if 0 < obs1 < 1:
                dl = fastnp.shift_to_match(f["pi"], eta, obs1)
                M = fastnp.moments_at(f["pi"], eta + dl, 4)
                for j in (2, 4):
                    uu = ust(s[te], n0[te], j)
                    ok = np.isfinite(uu)
                    rec[f"err{j}"] = float(M[ok, j - 1].mean() - uu[ok].mean())
            rows.append(rec)
    print(name, flush=True)
S = pd.DataFrame(rows)
S.to_csv(f"{RES}/transfer_sim.csv", index=False)
L.append("(a) Shape-transfer decomposition under known truths (Claude 4 Opus design; train T < 1 h; 30 reps)")
L.append("    err1 = pass@1 forecast error (location + shape); err2, err4 = pass^2, pass^4 error GIVEN observed pass@1")
agg = S.groupby(["scenario", "band"]).agg(err1_mean=("err1", "mean"), err1_sd=("err1", "std"),
                                          err2_mean=("err2", "mean"), err2_sd=("err2", "std"),
                                          err4_mean=("err4", "mean"), err4_sd=("err4", "std"))
L.append(agg.round(3).to_string())

# ------------------------------------------------------------------ (b) design comparison on real data
out = []
for alias in sorted(d.alias.unique()):
    tt = task_table(d[d.alias == alias])
    n, s, T = tt.n.values.astype(float), tt.s.values.astype(float), tt["T"].values.astype(float)
    te = T >= 240
    S1 = float(np.mean(s[te] / n[te]))
    if not (0.1 < S1 < 0.9):
        continue
    nt, st_, Tt = n[te], s[te], T[te]
    has4 = nt >= 4
    truth = dict(p1=S1, p4all=float(np.nanmean(ust(st_, nt, 4))),
                 p4any=float(np.mean(1 - comb(nt - st_, 4)[has4] / comb(nt, 4)[has4])))
    f = fastnp.fit_k(n[~te], s[~te], T[~te])
    eta_pop = f["k"] * np.log(Tt / T_REF)
    p1tr = s[~te] / n[~te]
    Str = p1tr.mean()
    Htr = (np.nanmean(ust(s[~te], n[~te], 2)) - Str ** 2) / (Str * (1 - Str))

    def transfer(S_hat):
        S_hat = float(np.clip(S_hat, 1e-3, 1 - 1e-3))
        dl = fastnp.shift_to_match(f["pi"], eta_pop, S_hat)
        M = fastnp.moments_at(f["pi"], eta_pop + dl, 4)[has4]
        p4all = M[:, 3].mean()
        p4any = 1 - np.mean(1 - 4 * M[:, 0] + 6 * M[:, 1] - 4 * M[:, 2] + M[:, 3])
        return p4all, p4any

    def beta_transfer(S_hat):
        S_hat = float(np.clip(S_hat, 1e-3, 1 - 1e-3))
        c = (1 - Htr) / Htr
        a_, b_ = S_hat * c, (1 - S_hat) * c
        p4all = np.prod([(a_ + r) / (a_ + b_ + r) for r in range(4)])
        p4none = np.prod([(b_ + r) / (a_ + b_ + r) for r in range(4)])
        return p4all, 1 - p4none
    idx4 = np.where(has4)[0]
    for R in (16, 32, 48):
        for rep in range(1000):
            # design A: R distinct tasks, one run each
            ia = rng.choice(len(nt), min(R, len(nt)), replace=False)
            ya = rng.random(len(ia)) < st_[ia] / nt[ia]
            SA = ya.mean()
            ga, gb = transfer(SA)
            ba, bb = beta_transfer(SA)
            # design B: R/4 tasks with >= 4 runs, four runs each (without replacement)
            ib = rng.choice(idx4, R // 4, replace=False)
            kb = rng.hypergeometric(st_[ib].astype(int), (nt[ib] - st_[ib]).astype(int), 4)
            out.append(dict(alias=alias, R=R, rep=rep,
                            A_p1=SA, A_G_p4all=ga, A_G_p4any=gb, A_beta_p4all=ba, A_beta_p4any=bb,
                            B_p1=kb.mean() / 4, B_p4all=np.mean(kb == 4), B_p4any=np.mean(kb > 0),
                            T_p1=truth["p1"], T_p4all=truth["p4all"], T_p4any=truth["p4any"]))
    print(alias, flush=True)
D = pd.DataFrame(out)
D.to_csv(f"{RES}/design_compare.csv", index=False)
L.append("\n(b) Fixed budget of R new runs on tasks >= 4 h: A = R tasks x 1 run (+ frailty-law transfer from < 4 h),"
         " B = R/4 tasks x 4 runs (plug-in).")
L.append(f"    agents with 0.1 < pass@1(>= 4 h) < 0.9: {D.alias.nunique()}: {sorted(D.alias.unique())}")
for R, g in D.groupby("R"):
    def rmse(est, tru):
        e = g[est] - g[tru]
        return float(np.sqrt((e ** 2).groupby(g.alias).mean()).mean()), float(e.groupby(g.alias).mean().mean())
    parts = []
    for lab, est, tru in [("pass@1 A", "A_p1", "T_p1"), ("pass@1 B", "B_p1", "T_p1"),
                          ("pass^4 A-G", "A_G_p4all", "T_p4all"), ("pass^4 A-beta", "A_beta_p4all", "T_p4all"),
                          ("pass^4 B", "B_p4all", "T_p4all"),
                          ("pass@4 A-G", "A_G_p4any", "T_p4any"), ("pass@4 A-beta", "A_beta_p4any", "T_p4any"),
                          ("pass@4 B", "B_p4any", "T_p4any")]:
        r_, b_ = rmse(est, tru)
        parts.append(f"{lab}: RMSE {r_:.3f} (bias {b_:+.3f})")
    L.append(f"  R = {R}: " + "; ".join(parts))
open(f"{RES}/transfer_design_summary.txt", "w").write("\n".join(L) + "\n")
print("\n".join(L))
