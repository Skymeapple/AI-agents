"""Paired difference complementarity - top-|attribution| (k = 3) per split, Exp. 2."""
import os
import numpy as np
import pandas as pd
R = os.path.join(os.path.dirname(__file__), "..", "results")
d = pd.read_csv(os.path.join(R, "credit_results.csv")); d = d[d.k == 3]
p = d.pivot_table(index=["n_train", "split", "rho", "alpha"], columns="rule", values="acc").reset_index()
p["diff"] = p.complement - p.top_attr
g = p.groupby(["n_train", "rho", "alpha"])["diff"].agg(["mean", "std", "count"])
g["ci95"] = 1.96 * g["std"] / np.sqrt(g["count"])
g.reset_index().to_csv(os.path.join(R, "credit_paired_compl_vs_top.csv"), index=False)
print(g.round(4))
