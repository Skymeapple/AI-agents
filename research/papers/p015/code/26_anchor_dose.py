"""Round 4: how much calibration of long tasks does the cross-agent forecast need?  (point estimates, original data)

Fold design of 22_cross_agent.py (5 folds of 4 agents; held-out agents' runs on T >= C removed), with the OTHER
agents' runs on the long tasks (T >= C) thinned in four ways:
  all          every run of every reference agent (as in 22_cross_agent.py)
  one-run      one randomly chosen run per reference agent x long task
  4-agents     long-task runs from only 4 randomly chosen reference agents (5 random choices, averaged)
  weak-only    long-task runs only from reference agents whose mean pass@1 on T >= C is below 0.15
  none         no reference runs on long tasks at all (the crossed model then extrapolates in length, like the
               within-agent models, but with the task effects' prior)
Short-task runs (T < C) of every agent are always kept.  The held-out agents are placed by their short-task runs.
Also: Fisher information about a task's location per run, I(p) = p (log p)^2 / (1 - p), at a few p.
Output: results/anchor_dose.csv, results/anchor_dose_summary.txt
"""
import numpy as np
import pandas as pd
import torch
import importlib.util
from common import *

spec = importlib.util.spec_from_file_location("xa", f"{HERE}/22_cross_agent.py")
xa = importlib.util.module_from_spec(spec)
spec.loader.exec_module(xa)
torch.set_num_threads(1)
rng = np.random.default_rng(20261208)
N, S, T, AG = xa.N0, xa.S0, xa.T0, xa.AGENTS
d = load_runs()
runs = {(a, t): g.y.values for (a, t), g in d.groupby(["alias", "task_id"])}
rows = []
for C in xa.CUTS:
    long = T >= C
    pl = np.array([S[a, long].sum() / max(N[a, long].sum(), 1) for a in range(len(AG))])
    # one-run thinning (fixed once per C)
    N1, S1 = N.copy(), S.copy()
    for a in range(len(AG)):
        for j in np.where(long & (N[a] > 0))[0]:
            y = runs[(AG[a], xa.ALLT[j])]
            N1[a, j], S1[a, j] = 1, float(rng.choice(y))
    for f in range(5):
        held = [a for a in range(len(AG)) if a % 5 == f]
        ref = [a for a in range(len(AG)) if a % 5 != f]
        variants = [("all", N, S, ref), ("one-run", N1, S1, ref),
                    ("weak-only", N, S, [a for a in ref if pl[a] < 0.15]), ("none", N, S, [])]
        variants += [(f"4-agents#{r}", N, S, list(rng.choice(ref, 4, replace=False))) for r in range(5)]
        for name, n_, s_, keep in variants:
            mask = np.zeros_like(N, bool)
            mask[:, long] = True
            mask[np.ix_(keep, long)] = False
            n2, s2 = np.where(mask, 0, n_), np.where(mask, 0, s_)
            # short tasks: always the full runs
            n2[:, ~long], s2[:, ~long] = N[:, ~long], S[:, ~long]
            m, th = xa.fit(n2, s2, T)
            lp = xa.posterior_u(m, th)
            for a in held:
                p = xa.predict(m, th, lp, *xa.params(m, th, a))
                for band, mult in xa.BANDS:
                    te = (N[a] > 0) & long & (T < mult * C)
                    obs = S[a, te] / N[a, te]
                    rows.append(dict(cut=C, variant=name.split("#")[0], rep=name, alias=AG[a], band=band,
                                     nref=len(keep), obs1=float(obs.mean()), pred1=float(p[te].mean())))
        print("cut", C, "fold", f, flush=True)
D = pd.DataFrame(rows)
D.to_csv(f"{RES}/anchor_dose.csv", index=False)
D["e"] = D.pred1 - D.obs1
L = ["Cross-agent forecast (fold design) with thinned reference runs on long tasks; mean over held-out agents of "
     "(pred - obs) pass@1 and MAE (4-agents: averaged over 5 random choices of reference agents)."]
for (C, band), g in D.groupby(["cut", "band"]):
    L.append(f"\ntrain cut {C/60:.0f} h, target {band}")
    for v, h in g.groupby("variant", sort=False):
        per = h.groupby(["rep", "alias"]).e.mean().reset_index()
        L.append(f"  {v:10s} reference agents {h.nref.iloc[0] if v != '4-agents' else 4:>2}: bias {per.e.mean():+.3f}  "
                 f"MAE {per.e.abs().mean():.3f}")
L.append("\nFisher information about a task's log-hazard location per run, I(p) = p (log p)^2 / (1 - p):")
for p in (0.5, 0.3, 0.2, 0.1, 0.05, 0.02, 0.01, 0.001):
    L.append(f"  p = {p:<6} I = {p * np.log(p) ** 2 / (1 - p):.3f}")
open(f"{RES}/anchor_dose_summary.txt", "w").write("\n".join(L) + "\n")
print("\n".join(L))
