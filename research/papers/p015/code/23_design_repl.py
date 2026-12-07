"""Round 4: the single-run versus replicate design (19_transfer_design.py part b) redone as the round-3 reviewer
asked.  Changes:
  * tasks are drawn WITH replacement from the 55 observed >= 4 h tasks, so the target is the population of new long
    tasks, not this finite set (no finite-population correction for design A); the round-3 without-replacement
    numbers are recomputed alongside for comparison;
  * the G-transfer and the beta(H) transfer are reported on equal footing for design A;
  * design B also gets the transfer (B+): pass^4 and pass@4 from its own pass@1 estimate via the same transfers,
    besides its plug-in estimate.
Truth = full-data value on the agent's >= 4 h tasks (pass@1, pass^4 over tasks with >= 4 runs, pass@4).
Runs within a sampled task are drawn without replacement from its observed runs (design B) or as a single draw
(design A).  1,000 subsamples per agent, budget and sampling scheme.
Output: results/design_repl.csv, results/design_repl_summary.txt
"""
import numpy as np
import pandas as pd
from scipy.special import comb
from common import *
import fastnp
from functools import lru_cache

rng = np.random.default_rng(20261207)
d = load_runs()


def ust(s, n, j):
    return np.where(n >= j, comb(s, j) / np.maximum(comb(n, j), 1), np.nan)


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
    Str = float(np.mean(s[~te] / n[~te]))
    Htr = (np.nanmean(ust(s[~te], n[~te], 2)) - Str ** 2) / (Str * (1 - Str))

    @lru_cache(maxsize=None)
    def G_tr(S_hat):
        S_hat = float(np.clip(S_hat, 1e-3, 1 - 1e-3))
        dl = fastnp.shift_to_match(f["pi"], eta_pop, S_hat)
        M = fastnp.moments_at(f["pi"], eta_pop + dl, 4)[has4]
        return M[:, 3].mean(), 1 - np.mean(1 - 4 * M[:, 0] + 6 * M[:, 1] - 4 * M[:, 2] + M[:, 3])

    @lru_cache(maxsize=None)
    def B_tr(S_hat):
        S_hat = float(np.clip(S_hat, 1e-3, 1 - 1e-3))
        c = (1 - Htr) / Htr
        a_, b_ = S_hat * c, (1 - S_hat) * c
        return (np.prod([(a_ + r) / (a_ + b_ + r) for r in range(4)]),
                1 - np.prod([(b_ + r) / (a_ + b_ + r) for r in range(4)]))
    idx4 = np.where(has4)[0]
    for repl in (True, False):
        for R in (16, 32, 48):
            for rep in range(1000):
                ia = rng.choice(len(nt), R, replace=repl)
                SA = round(float(np.mean(rng.random(R) < st_[ia] / nt[ia])), 6)
                ib = rng.choice(idx4, R // 4, replace=repl)
                kb = rng.hypergeometric(st_[ib].astype(int), (nt[ib] - st_[ib]).astype(int), 4)
                SB = round(float(kb.mean() / 4), 6)
                rec = dict(alias=alias, repl=repl, R=R, rep=rep, A_p1=SA, B_p1=SB,
                           B_p4all=np.mean(kb == 4), B_p4any=np.mean(kb > 0),
                           T_p1=truth["p1"], T_p4all=truth["p4all"], T_p4any=truth["p4any"])
                rec["A_G_p4all"], rec["A_G_p4any"] = G_tr(SA)
                rec["A_beta_p4all"], rec["A_beta_p4any"] = B_tr(SA)
                rec["Bt_G_p4all"], rec["Bt_G_p4any"] = G_tr(SB)
                rec["Bt_beta_p4all"], rec["Bt_beta_p4any"] = B_tr(SB)
                out.append(rec)
    print(alias, flush=True)
D = pd.DataFrame(out)
D.to_csv(f"{RES}/design_repl.csv", index=False)
L = ["Single-run (A: R tasks x 1 run) versus replicate (B: R/4 tasks x 4 runs) designs on tasks >= 4 h; "
     "RMSE against the full-data value, mean over agents (bias in brackets).",
     "A-G / A-beta: pass^4, pass@4 from A's pass@1 via the G- or beta(H)-transfer of the < 4 h law.  "
     "B: plug-in.  B+G / B+beta: the same transfers applied to B's pass@1.",
     f"agents ({D.alias.nunique()}): {sorted(D.alias.unique())}"]
for (repl, R), g in D.groupby(["repl", "R"]):
    def rmse(est, tru):
        e = g[est] - g[tru]
        return float(np.sqrt((e ** 2).groupby(g.alias).mean()).mean()), float(e.groupby(g.alias).mean().mean())
    parts = []
    for lab, est, tru in [("pass@1 A", "A_p1", "T_p1"), ("pass@1 B", "B_p1", "T_p1"),
                          ("pass^4 A-G", "A_G_p4all", "T_p4all"), ("pass^4 A-beta", "A_beta_p4all", "T_p4all"),
                          ("pass^4 B", "B_p4all", "T_p4all"), ("pass^4 B+G", "Bt_G_p4all", "T_p4all"),
                          ("pass^4 B+beta", "Bt_beta_p4all", "T_p4all"),
                          ("pass@4 A-G", "A_G_p4any", "T_p4any"), ("pass@4 A-beta", "A_beta_p4any", "T_p4any"),
                          ("pass@4 B", "B_p4any", "T_p4any"), ("pass@4 B+G", "Bt_G_p4any", "T_p4any"),
                          ("pass@4 B+beta", "Bt_beta_p4any", "T_p4any")]:
        r_, b_ = rmse(est, tru)
        parts.append(f"{lab} {r_:.3f} [{b_:+.3f}]")
    r1a, _ = rmse("A_p1", "T_p1")
    r1b, _ = rmse("B_p1", "T_p1")
    L.append(f"\ntasks {'with' if repl else 'WITHOUT'} replacement, R = {R}: pass@1 RMSE ratio B/A {r1b / r1a:.2f} "
             f"(variance ratio {(r1b / r1a) ** 2:.2f})\n   " + "; ".join(parts))
open(f"{RES}/design_repl_summary.txt", "w").write("\n".join(L) + "\n")
print("\n".join(L))
