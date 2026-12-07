"""Round 3: 40-hour LR bounds with the sub-minute SWAA tasks excluded (reviewer r2, major issue 5).

Under invariance the bound refers to 'a random task from the suite's frailty law at 40 h'.  With SWAA included,
about a quarter of that law is sub-minute items that every agent always solves.  Here the NPMLE (k profiled, k
grid extended to 4.0) is refitted on HCAST + RE-Bench tasks only, and 95% LR bounds (union over k in its profile
CI) are recomputed at 8 h and 40 h for the seven agents of Table 3.
Output: results/bounds_noswaa.csv
"""
import numpy as np
import pandas as pd
from common import *
import npmle

d = load_runs()
AG = ["Claude Opus 4.6 (Inspect)", "Claude Opus 4.5 (Inspect)", "GPT-5.2", "GPT-5.3-Codex",
      "GPT-5.1-Codex-Max (Inspect)", "Gemini 3 Pro", "GPT-5 (Inspect)"]
rows = []
for a in AG:
    tt = task_table(d[d.alias == a])
    tt = tt[tt.source != "SWAA"]
    n, s, T = tt.n.values.astype(float), tt.s.values.astype(float), tt["T"].values.astype(float)
    f = npmle.fit(n, s, T, kgrid=np.round(np.arange(0.3, 4.01, 0.05), 3))
    lo = f["k_lo"] if np.isfinite(f["k_lo"]) else f["k"]
    hi = f["k_hi"] if np.isfinite(f["k_hi"]) else f["k"]
    ks = np.unique(np.round(np.concatenate([np.arange(lo, hi + 1e-9, 0.1), [lo, hi, f["k"]]]), 3))
    B = npmle.lr_bounds(n, s, T, [480.0, 2400.0], f["ll"], ks)
    for b, Ts in enumerate([480.0, 2400.0]):
        rows.append(dict(alias=a, ntask=len(tt), k=f["k"], k_lo=f["k_lo"], k_hi=f["k_hi"], Tstar_h=Ts / 60,
                         point=float(npmle.S_pooled(f["pi"], f["k"], Ts)[0]),
                         lo=float(np.nanmin(B[:, b, 0])), hi=float(np.nanmax(B[:, b, 1]))))
    print(rows[-2], rows[-1], flush=True)
pd.DataFrame(rows).to_csv(f"{RES}/bounds_noswaa.csv", index=False)
