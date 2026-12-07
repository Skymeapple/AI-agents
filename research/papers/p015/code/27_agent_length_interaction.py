"""Round 4: is there an agent x length interaction, or only a shared (non-linear) length map?

The cross-agent forecast (22_cross_agent.py) assumes that tasks are ordered the same way for all agents up to an
agent-specific ability, spread and noise (assumption A1 of Prop. 5).  Its testable violation is an agent x length
interaction: agent-specific elasticities k_a.  In the crossed model with a single power-law map, k_a rises with
release date (results/crossed_agents.csv).  That could be a genuine interaction, or an artefact of a shared map
that is not a power law (newer agents operate at longer lengths, where the shared map may be steeper).
Here the crossed model gets a SHARED free offset per length bin (edges 1, 4, 15, 60, 240, 960 min):
    eta_ai = mu_a + k_a log(T_i/60) + c_{bin(i)} + lam_a u_i + tau_a w_ai.
We compare common versus agent-specific k with and without the shared offsets (LR), and the rank correlation of
k_a with release date in each.  Family bootstrap (40 draws) for the Spearman correlation and the LR statistic.
Output: results/agent_length_interaction.csv, results/agent_length_interaction_summary.txt
Usage: python3 27_agent_length_interaction.py NPROC NDRAWS
"""
import sys
import numpy as np
import pandas as pd
import torch
from multiprocessing import Pool
from scipy import stats
from common import *
from crossed import Crossed
import importlib.util

spec = importlib.util.spec_from_file_location("xa", f"{HERE}/22_cross_agent.py")
xa = importlib.util.module_from_spec(spec)
spec.loader.exec_module(xa)
torch.set_num_threads(1)
EDGES = np.array([0, 1, 4, 15, 60, 240, 960, 1e9])


class CrossedBins(Crossed):
    def __init__(self, n, s, T, **kw):
        super().__init__(n, s, T, **kw)
        b = np.searchsorted(EDGES, T, side="right") - 1
        self.bins = torch.tensor(b)
        self.nb = len(EDGES) - 1
        self.sl["c"] = slice(self.npar, self.npar + self.nb - 1)
        self.npar += self.nb - 1

    def init(self, mu=None, k=None):
        th = super().init(mu, k)
        return torch.cat([th, torch.zeros(self.nb - 1)]) if len(th) < self.npar else th

def _task_ll_bins(self, th):
    mu, k = th[self.sl["mu"]], th[self.sl["k"]]
    if self.common_k:
        k = k[:1].expand_as(k)
    lam, tau = torch.exp(th[self.sl["loglam"]]), torch.exp(th[self.sl["logtau"]])
    c = torch.cat([torch.zeros(1), th[self.sl["c"]]])[self.bins] if "c" in self.sl else torch.zeros_like(self.lt)
    eta = (mu[:, None] + k[:, None] * self.lt[None, :] + c[None, :])[:, :, None, None] \
        + (lam[:, None] * self.xu[None, :])[:, None, :, None] + (tau[:, None] * self.xw[None, :])[:, None, None, :]
    e = torch.exp(torch.clamp(eta, -30, 6))
    ll = self.s[:, :, None, None] * (-e) + (self.n - self.s)[:, :, None, None] * torch.log(-torch.expm1(-e) + 1e-300)
    lai = torch.logsumexp(ll + self.lww, dim=3)
    return torch.logsumexp(lai.sum(0) + self.lwu(th)[None, :], dim=1)


CrossedBins.task_ll = _task_ll_bins  # adds the shared offsets c_bin(i) to eta
YR = xa.DATE


def one_draw(b):
    rng = np.random.default_rng(1000 + b)
    fams = xa.FAMS if b == 0 else rng.choice(xa.FAMS, len(xa.FAMS), replace=True)
    cols = np.array([xa.TI[t] for f in fams for t in xa.TASKS_OF[f]])
    n, s, T = xa.N0[:, cols], xa.S0[:, cols], xa.T0[cols]
    out = dict(draw=b)
    for name, cls, ck in (("powerlaw_common", Crossed, True), ("powerlaw_agentk", Crossed, False),
                          ("bins_common", CrossedBins, True), ("bins_agentk", CrossedBins, False)):
        m = cls(n, s, T, G="gauss", nu=15, nw=9, common_k=ck)
        th0 = m.init(mu=np.zeros(m.A), k=np.full(m.A, 1.4))
        th, nll = m.fit(th0, iters=300, outer=3)
        out[name + "_nll"] = nll
        if not ck:
            k = th[m.sl["k"]].numpy()
            out[name + "_spearman_k_date"] = float(stats.spearmanr(YR, k).statistic)
            out[name + "_k_slope_per_year"] = float(np.polyfit(YR, k, 1)[0])
            for j, a in enumerate(xa.AGENTS):
                out[f"{name}_k[{a}]"] = float(k[j])
        if "bins" in name:
            out[name + "_c"] = ";".join(f"{v:.3f}" for v in th[m.sl["c"]].numpy())
            out[name + "_k_common"] = float(th[m.sl["k"]][0])
    return out


if __name__ == "__main__":
    import warnings
    warnings.filterwarnings("ignore")
    nproc, ndraw = int(sys.argv[1]), int(sys.argv[2])
    with Pool(nproc) as p:
        R = list(p.imap_unordered(one_draw, range(ndraw + 1)))
    D = pd.DataFrame(R).sort_values("draw")
    D.to_csv(f"{RES}/agent_length_interaction.csv", index=False)
    D["LR_powerlaw"] = 2 * (D.powerlaw_common_nll - D.powerlaw_agentk_nll)
    D["LR_bins"] = 2 * (D.bins_common_nll - D.bins_agentk_nll)
    D["LR_bins_vs_powerlaw_common"] = 2 * (D.powerlaw_common_nll - D.bins_common_nll)
    o, bs = D[D.draw == 0].iloc[0], D[D.draw > 0]
    q = lambda c: f"[{np.nanquantile(bs[c], 0.025):+.2f}, {np.nanquantile(bs[c], 0.975):+.2f}]"
    L = [f"Agent x length interaction ({len(bs)} family-bootstrap draws; 95% percentile intervals).",
         f"LR shared length-bin offsets vs single power law (common k): {o.LR_bins_vs_powerlaw_common:.1f} on 6 df",
         f"LR agent-specific k vs common k, power-law map: {o.LR_powerlaw:.1f} on 19 df; with shared bin offsets: {o.LR_bins:.1f} on 19 df",
         f"Spearman(k_a, release date): power-law map {o.powerlaw_agentk_spearman_k_date:+.2f} {q('powerlaw_agentk_spearman_k_date')}; "
         f"with shared bin offsets {o.bins_agentk_spearman_k_date:+.2f} {q('bins_agentk_spearman_k_date')}",
         f"slope of k_a on release year: power-law map {o.powerlaw_agentk_k_slope_per_year:+.2f} {q('powerlaw_agentk_k_slope_per_year')}; "
         f"with shared bin offsets {o.bins_agentk_k_slope_per_year:+.2f} {q('bins_agentk_k_slope_per_year')}",
         f"shared bin offsets (bins 1-4, 4-15, 15-60, 60-240, 240-960, >=960 min, relative to < 1 min), common k "
         f"{o.bins_common_k_common:.2f}: {o.bins_common_c}"]
    open(f"{RES}/agent_length_interaction_summary.txt", "w").write("\n".join(L) + "\n")
    print("\n".join(L))
