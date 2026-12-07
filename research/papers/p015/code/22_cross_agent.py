"""Round 4: does long-task difficulty transfer across AGENTS when it does not transfer across LENGTHS?

Crossed agent x task cloglog frailty model (crossed.py, common hazard-length elasticity k, Gaussian shared task
effect u_i with agent-specific loading lam_a, agent-specific task frailty tau_a):
    P(success | a, i) = exp(-exp(mu_a + k log(T_i/60) + lam_a u_i + tau_a w_ai)).
A forecast for agent a on task i uses the posterior of u_i given every run that is NOT held out. So the
difficulty of a long task is learned from OTHER agents' runs on that task, and the agent is placed (mu_a, lam_a,
tau_a) by its own runs on the short tasks.  Held-out cells (agent x task) have their runs removed (n = s = 0).

Designs (C = training cut, 1 h or 4 h; the target agent's runs on tasks with T >= C are held out):
  fold   : 5 folds of 4 agents (agents sorted by release date, fold = rank mod 5).  Each fold's agents have their
           T >= C runs held out at once; all other agents' runs are used.
  chrono : realistic backtest.  At date D, agents released on or after D are 'new': their T >= C runs are held out,
           and so are no other runs.  Long-task difficulty is learned only from agents released before D.
  trend  : chrono, but the new agents contribute NO runs at all; mu_a is extrapolated linearly in release date
           from the earlier agents, lam_a and tau_a are set to the earlier agents' medians.  This is a forecast
           of a future agent from its release date alone.
Within-agent baselines (NPMLE frailty and METR logistic fitted on the agent's own T < C runs) come from
18_refit_bootstrap.py, whose draw b resamples exactly the same families (same seed 1000 + b).

Bootstrap: draw 0 = original data; draws 1..B resample the 79 families with replacement, shared by all agents,
and refit every crossed model.
Outputs: results/cross_agent_draws.csv (per draw x design x cut x agent x band), results/cross_agent_ushift.csv
(mean posterior shared task effect by length band, per draw).
Usage: python3 22_cross_agent.py NPROC NDRAWS [START]
"""
import sys
import numpy as np
import pandas as pd
import torch
from multiprocessing import Pool
from common import *
from crossed import Crossed

torch.set_num_threads(1)
d = load_runs()
REL = release_dates()
AGENTS = sorted(d.alias.unique(), key=lambda a: (REL[a], a))
FAM = d.groupby("task_id").task_family.first()
FAMS = np.array(sorted(FAM.unique()))
TASKS_OF = {f: list(FAM.index[FAM == f]) for f in FAMS}
g = d.groupby(["alias", "task_id"]).y.agg(["size", "sum"])
ALLT = sorted(d.task_id.unique())
TI = {t: j for j, t in enumerate(ALLT)}
N0 = np.zeros((len(AGENTS), len(ALLT)))
S0 = np.zeros_like(N0)
for (a, t), r in g.iterrows():
    N0[AGENTS.index(a), TI[t]] = r["size"]
    S0[AGENTS.index(a), TI[t]] = r["sum"]
T0 = d.groupby("task_id").T.first().reindex(ALLT).values
DATE = np.array([(REL[a] - pd.Timestamp("2023-01-01")).days / 365.25 for a in AGENTS])
DATES = {"2025-08-01": pd.Timestamp("2025-08-01"), "2025-11-01": pd.Timestamp("2025-11-01")}
CUTS = (60.0, 240.0)
BANDS = (("[C,4C)", 4.0), (">=C", np.inf))
LOGT_BANDS = ((0, 1), (1, 15), (15, 60), (60, 240), (240, 960), (960, 1e9))


def fit(n, s, T, common_k=True):
    m = Crossed(n, s, T, G="gauss", nu=15, nw=9, common_k=common_k)
    th, nll = m.fit(m.init(mu=np.zeros(m.A), k=np.full(m.A, 1.4)), iters=300, outer=3)
    return m, th


def posterior_u(m, th):
    """log posterior weights of u_i on the quadrature nodes, given the (unmasked) data in m; shape [I, U]."""
    with torch.no_grad():
        mu, k = th[m.sl["mu"]], th[m.sl["k"]]
        if m.common_k:
            k = k[:1].expand_as(k)
        lam, tau = torch.exp(th[m.sl["loglam"]]), torch.exp(th[m.sl["logtau"]])
        eta = (mu[:, None] + k[:, None] * m.lt[None, :])[:, :, None, None] \
            + (lam[:, None] * m.xu[None, :])[:, None, :, None] + (tau[:, None] * m.xw[None, :])[:, None, None, :]
        e = torch.exp(torch.clamp(eta, -30, 6))
        ll = m.s[:, :, None, None] * (-e) + (m.n - m.s)[:, :, None, None] * torch.log(-torch.expm1(-e) + 1e-300)
        lai = torch.logsumexp(ll + m.lww, dim=3)
        lp = lai.sum(0) + m.lwu(th)[None, :]
        return lp - torch.logsumexp(lp, 1, keepdim=True)


def predict(m, th, lpost, mu_a, k, lam_a, tau_a):
    """Predicted P(success) on every task for an agent with parameters (mu_a, k, lam_a, tau_a)."""
    with torch.no_grad():
        eta = (mu_a + k * m.lt)[:, None, None] + (lam_a * m.xu)[None, :, None] + (tau_a * m.xw)[None, None, :]
        p = torch.exp(-torch.exp(torch.clamp(eta, -30, 6)))
        pw = (p * torch.exp(m.lww)[None, None, :]).sum(2)  # [I, U]
        return (pw * torch.exp(lpost)).sum(1).numpy()


def params(m, th, a):
    k = th[m.sl["k"]][0 if m.common_k else a]
    return th[m.sl["mu"]][a], k, torch.exp(th[m.sl["loglam"]][a]), torch.exp(th[m.sl["logtau"]][a])


def one_draw(b):
    rng = np.random.default_rng(1000 + b)  # identical family resample to 18_refit_bootstrap.py draw b
    fams = FAMS if b == 0 else rng.choice(FAMS, len(FAMS), replace=True)
    cols = np.array([TI[t] for f in fams for t in TASKS_OF[f]])
    n, s, T = N0[:, cols], S0[:, cols], T0[cols]
    rows, ush = [], []

    def score(design, C, D, held_agents, pred_fn, extra=None):
        for a in held_agents:
            p = pred_fn(a)
            has = n[a] > 0
            for band, mult in BANDS:
                te = has & (T >= C) & (T < mult * C)
                if te.sum() < 3:
                    continue
                obs = s[a, te] / n[a, te]
                rows.append(dict(draw=b, design=design, cut=C, date=D, alias=AGENTS[a], band=band,
                                 ntask=int(te.sum()), obs1=float(obs.mean()), pred1=float(p[te].mean()),
                                 brier=float(np.mean((p[te] - obs) ** 2)), **(extra or {})))

    for C in CUTS:
        # fold design
        for f in range(5):
            held = [a for a in range(len(AGENTS)) if a % 5 == f]
            mask = np.zeros_like(n, bool)
            mask[np.ix_(held, T >= C)] = True
            m, th = fit(np.where(mask, 0, n), np.where(mask, 0, s), T)
            lp = posterior_u(m, th)
            score("fold", C, "", held, lambda a: predict(m, th, lp, *params(m, th, a)))
            if b == 0:
                m2, th2 = fit(np.where(mask, 0, n), np.where(mask, 0, s), T, common_k=False)
                lp2 = posterior_u(m2, th2)
                score("fold, agent-specific k", C, "", held, lambda a: predict(m2, th2, lp2, *params(m2, th2, a)))
        # chronological design
        for Dn, Dt in DATES.items():
            new = [a for a in range(len(AGENTS)) if REL[AGENTS[a]] >= Dt]
            old = [a for a in range(len(AGENTS)) if REL[AGENTS[a]] < Dt]
            mask = np.zeros_like(n, bool)
            mask[np.ix_(new, T >= C)] = True
            m, th = fit(np.where(mask, 0, n), np.where(mask, 0, s), T)
            lp = posterior_u(m, th)
            score("chrono", C, Dn, new, lambda a: predict(m, th, lp, *params(m, th, a)))
    # trend design: new agents contribute nothing; ability from release date
    for Dn, Dt in DATES.items():
        new = [a for a in range(len(AGENTS)) if REL[AGENTS[a]] >= Dt]
        old = [a for a in range(len(AGENTS)) if REL[AGENTS[a]] < Dt]
        m, th = fit(n[old], s[old], T)
        lp = posterior_u(m, th)
        mu = th[m.sl["mu"]].numpy()
        X = np.c_[np.ones(len(old)), DATE[old]]
        coef = np.linalg.lstsq(X, mu, rcond=None)[0]
        lam_med = float(np.median(np.exp(th[m.sl["loglam"]].numpy())))
        tau_med = float(np.median(np.exp(th[m.sl["logtau"]].numpy())))
        k = th[m.sl["k"]][0]
        for C in CUTS:
            score("trend", C, Dn, new,
                  lambda a: predict(m, th, lp, torch.tensor(coef[0] + coef[1] * DATE[a]), k,
                                    torch.tensor(lam_med), torch.tensor(tau_med)),
                  extra=dict(mu_slope_per_year=float(coef[1])))
    # where do long tasks sit relative to the common power-law map?  posterior mean of lam-scaled u by band
    m, th = fit(n, s, T)
    lp = posterior_u(m, th)
    um = (torch.exp(lp) * m.xu[None, :]).sum(1).numpy() * float(np.median(np.exp(th[m.sl["loglam"]].numpy())))
    for lo, hi in LOGT_BANDS:
        sel = (T >= lo) & (T < hi)
        ush.append(dict(draw=b, band=f"[{lo},{hi})", ntask=int(sel.sum()), mean_u=float(um[sel].mean()),
                        k_common=float(th[m.sl["k"]][0])))
    return rows, ush


if __name__ == "__main__":
    import warnings
    warnings.filterwarnings("ignore")
    nproc = int(sys.argv[1]) if len(sys.argv) > 1 else 4
    ndraw = int(sys.argv[2]) if len(sys.argv) > 2 else 100
    start = int(sys.argv[3]) if len(sys.argv) > 3 else 0
    draws = range(start, start + ndraw + (1 if start == 0 else 0))
    suf = "" if start == 0 else f"_part{start}"
    R, U = [], []
    with Pool(nproc) as p:
        for i, (r, u) in enumerate(p.imap_unordered(one_draw, draws)):
            R.extend(r)
            U.extend(u)
            if i % 5 == 0:
                print("draws done:", i + 1, flush=True)
                pd.DataFrame(R).to_csv(f"{RES}/cross_agent_draws{suf}.csv", index=False)
                pd.DataFrame(U).to_csv(f"{RES}/cross_agent_ushift{suf}.csv", index=False)
    pd.DataFrame(R).to_csv(f"{RES}/cross_agent_draws{suf}.csv", index=False)
    pd.DataFrame(U).to_csv(f"{RES}/cross_agent_ushift{suf}.csv", index=False)
    print("saved", len(R))
