"""Round 4: could the rise of agent-specific elasticities k_a with release date (27_agent_length_interaction.py) be
an artefact of ceiling/floor effects (newer agents saturate short tasks, older agents fail long ones)?

Parametric bootstrap under the NULL of no agent x length interaction: simulate run outcomes on the real design
(20 agents x 228 tasks, real run counts) from the crossed model with shared length-bin offsets and a COMMON k,
fitted to all TH1.1 runs; refit the agent-specific-k model with shared bin offsets; record Spearman(k_a, release
date) and the slope of k_a on release year.
Output: results/interaction_null.csv, appended to results/agent_length_interaction_summary.txt
Usage: python3 29_interaction_null.py NPROC NSIM
"""
import sys
import numpy as np
import pandas as pd
import torch
from multiprocessing import Pool
from scipy import stats
from common import *
import importlib.util

spec = importlib.util.spec_from_file_location("ali", f"{HERE}/27_agent_length_interaction.py")
ali = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ali)
torch.set_num_threads(1)
xa = ali.xa
N, S, T = xa.N0, xa.S0, xa.T0
m0 = ali.CrossedBins(N, S, T, G="gauss", nu=15, nw=9, common_k=True)
th0, _ = m0.fit(m0.init(mu=np.zeros(m0.A), k=np.full(m0.A, 1.4)), iters=300, outer=3)
MU = th0[m0.sl["mu"]].numpy()
K = float(th0[m0.sl["k"]][0])
LAM, TAU = np.exp(th0[m0.sl["loglam"]].numpy()), np.exp(th0[m0.sl["logtau"]].numpy())
C = np.concatenate([[0.0], th0[m0.sl["c"]].numpy()])[m0.bins.numpy()]
LT = np.log(T / T_REF)


def one(r):
    rng = np.random.default_rng(9000 + r)
    eta = MU[:, None] + K * LT[None, :] + C[None, :] + LAM[:, None] * rng.standard_normal(len(T))[None, :] \
        + TAU[:, None] * rng.standard_normal(N.shape)
    s = rng.binomial(N.astype(int), np.exp(-np.exp(np.clip(eta, -40, 8)))).astype(float)
    m = ali.CrossedBins(N, s, T, G="gauss", nu=15, nw=9, common_k=False)
    th, _ = m.fit(m.init(mu=np.zeros(m.A), k=np.full(m.A, 1.4)), iters=300, outer=3)
    k = th[m.sl["k"]].numpy()
    return dict(sim=r, spearman=float(stats.spearmanr(xa.DATE, k).statistic),
                slope=float(np.polyfit(xa.DATE, k, 1)[0]))


if __name__ == "__main__":
    import warnings
    warnings.filterwarnings("ignore")
    nproc, nsim = int(sys.argv[1]), int(sys.argv[2])
    with Pool(nproc) as p:
        R = pd.DataFrame(p.map(one, range(nsim)))
    R.to_csv(f"{RES}/interaction_null.csv", index=False)
    D = pd.read_csv(f"{RES}/agent_length_interaction.csv")
    o = D[D.draw == 0].iloc[0]
    L = [f"\nNull of NO agent x length interaction (parametric bootstrap from the shared-bins common-k fit, {nsim} sims): "
         f"Spearman(k_a, date) mean {R.spearman.mean():+.2f}, 95% range [{R.spearman.quantile(0.025):+.2f}, "
         f"{R.spearman.quantile(0.975):+.2f}], P(>= observed {o.bins_agentk_spearman_k_date:+.2f}) = "
         f"{np.mean(R.spearman >= o.bins_agentk_spearman_k_date):.3f}; slope of k_a on year mean {R.slope.mean():+.2f}, "
         f"95% range [{R.slope.quantile(0.025):+.2f}, {R.slope.quantile(0.975):+.2f}], P(>= observed "
         f"{o.bins_agentk_k_slope_per_year:+.2f}) = {np.mean(R.slope >= o.bins_agentk_k_slope_per_year):.3f}"]
    open(f"{RES}/agent_length_interaction_summary.txt", "a").write("\n".join(L) + "\n")
    print("\n".join(L))
