"""Round 4: the H = 1 baseline for pass^j given pass@1 (reviewer r3, major 2): pass^j = pass@1 (every task either
always or never solved).  Computed on the same draws and agents as Table 2 (18_refit_bootstrap.py outputs).
Output: results/h1_baseline.txt
"""
import glob
import numpy as np
import pandas as pd
from common import *

D = pd.concat([pd.read_csv(f) for f in sorted(glob.glob(f"{RES}/refit_boot_draws*.csv"))], ignore_index=True)
D = D.drop_duplicates(["draw", "alias", "cut", "exclSWAA", "band", "nn"])
D = D[~D.nn]
L = ["H = 1 predictor (pass^j = observed pass@1): mean over agents of (pred - obs), 95% interval over bootstrap draws"]
for (C, ex, band), g in D.groupby(["cut", "exclSWAA", "band"]):
    per = g.assign(e2=g.obs1 - g.obs2, e4=g.obs1 - g.obs4).groupby("draw")[["e2", "e4"]].mean()
    o, bs = per.loc[0], per.loc[per.index > 0]
    q = lambda c: f"[{np.quantile(bs[c], 0.025):+.3f}, {np.quantile(bs[c], 0.975):+.3f}]"
    L.append(f"train < {C/60:.0f} h{' (no SWAA)' if ex else ''}, target {band}: pass^2 {o.e2:+.3f} {q('e2')}; pass^4 {o.e4:+.3f} {q('e4')}")
open(f"{RES}/h1_baseline.txt", "w").write("\n".join(L) + "\n")
print("\n".join(L))
