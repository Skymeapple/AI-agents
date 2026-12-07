"""Round 3: full family-cluster bootstrap of the short->long forecast test, refitting every training model,
plus the shape-transfer decomposition (Proposition 4 of the paper).

Each bootstrap draw resamples the 79 task FAMILIES with replacement (one resample shared by all 20 agents, so
the crossed agent x task dependence is preserved), rebuilds every agent's task table from it, refits the
training models on tasks with T < C and scores them on the resampled target tasks.  Draw 0 is the original data.

Configurations (training window -> targets):
  C = 1 h  (all sources)           targets [1 h, 4 h) and >= 1 h
  C = 1 h  (SWAA excluded from training)  same targets
  C = 2 h  (all sources)           targets [2 h, 8 h) and >= 2 h
  C = 4 h  (all sources)           targets [4 h, 16 h) and >= 4 h
For each agent x config x band we record (equal task weights within agent):
  obs1               observed mean pass@1
  npmle1, logis1     out-of-window forecasts of mean pass@1 (NPMLE frailty, k profiled; METR log-logistic)
  delta              shift in log cumulative hazard that the training-window NPMLE needs to match obs1 (the
                     location error of the extrapolated hazard-length map; Prop. 4)
  obs{j}, G{j}, beta{j}, hom{j}   j = 2, 4: observed pass^j (U-statistics), and predictions GIVEN obs1 from
                     (G) the training-window frailty law shifted to match obs1, (beta) a beta law with the training
                     window's intraclass correlation H, (hom) homogeneous p = obs1
  the same quantities with never-solved targets removed (suffix _nn)
Outputs: results/refit_boot_draws.csv (per draw x agent x config x band), results/refit_boot_summary.txt
Usage: python3 18_refit_bootstrap.py NPROC NDRAWS [START]
  With START > 0, draws START..START+NDRAWS-1 are run (seeds 1000 + draw, as for the first batch) and written to
  results/refit_boot_draws_part{START}.csv; 21_refit_summary.py pools every part (round 4: 300 draws in total).
"""
import sys
import numpy as np
import pandas as pd
from multiprocessing import Pool
from scipy.special import comb
from common import *
import fastnp

d = load_runs()
AGENTS = sorted(d.alias.unique())
TT = {a: task_table(d[d.alias == a]).set_index("task_id") for a in AGENTS}
allg = d.groupby("task_id").y.agg(["size", "sum"])
NEVER = set(allg.index[allg["sum"] == 0])
FAM = d.groupby("task_id").task_family.first()
FAMS = np.array(sorted(FAM.unique()))
TASKS_OF = {f: list(FAM.index[FAM == f]) for f in FAMS}
CONFIGS = [(60.0, False), (60.0, True), (120.0, False), (240.0, False)]
# per-run data for the logistic fit
RUNS = {a: d[d.alias == a][["task_id", "T", "y"]] for a in AGENTS}


def ust(s, n, j):
    return np.where(n >= j, comb(s, j) / np.maximum(comb(n, j), 1), np.nan)


def beta_mom(S, H, j):
    if not np.isfinite(H) or H <= 1e-6:
        return S ** j
    H = min(H, 0.999)
    c = (1 - H) / H
    a, b = S * c, (1 - S) * c
    return float(np.prod([(a + r) / (a + b + r) for r in range(j)]))


def logistic_fit(T, y, w, th0):
    from scipy import optimize
    f = FAMILIES["log-logistic (METR)"][0]
    r = optimize.minimize(lambda th: wnll(f(th, T), y, w), th0, method="Nelder-Mead",
                          options=dict(maxiter=2000, xatol=1e-6, fatol=1e-8))
    return r.x


def one_draw(b):
    rng = np.random.default_rng(1000 + b)
    fams = FAMS if b == 0 else rng.choice(FAMS, len(FAMS), replace=True)
    tasks = [t for f in fams for t in TASKS_OF[f]]
    cnt = pd.Series(tasks).value_counts()  # multiplicity of each task in this draw
    rows = []
    for a in AGENTS:
        tt = TT[a]
        ids = [t for t in tasks if t in tt.index]
        sub = tt.loc[ids]
        n, s, T = sub.n.values.astype(float), sub.s.values.astype(float), sub["T"].values.astype(float)
        swaa = (sub.source == "SWAA").values
        never = np.array([t in NEVER for t in ids])
        p1 = s / n
        R = RUNS[a]
        R = R[R.task_id.isin(cnt.index)]
        mult = cnt.reindex(R.task_id).values.astype(float)
        nrun = R.groupby("task_id").y.transform("size").values
        wr = mult / nrun
        for C, excl in CONFIGS:
            tr = (T < C) & ~(swaa & excl)
            f = fastnp.fit_k(n[tr], s[tr], T[tr])
            rtr = (R["T"].values < C) & ~(np.isin(R.task_id.values, list(sub.index[swaa])) & excl)
            th = logistic_fit(R["T"].values[rtr], R.y.values[rtr].astype(float), wr[rtr], np.array([1.0, np.log(0.7)]))
            Str = p1[tr].mean()
            Htr = (np.nanmean(ust(s[tr], n[tr], 2)) - Str ** 2) / (Str * (1 - Str)) if 0 < Str < 1 else np.nan
            for band, hi in (("[C,4C)", 4 * C), (">=C", np.inf)):
                if C == 240.0 and band == ">=C":
                    pass
                for nn in (False, True):
                    te = (T >= C) & (T < hi) & (~never if nn else True)
                    if te.sum() < 3:
                        continue
                    eta = f["k"] * np.log(T[te] / T_REF)
                    obs1 = float(p1[te].mean())
                    rec = dict(draw=b, alias=a, cut=C, exclSWAA=excl, band=band, nn=nn, ntask=int(te.sum()),
                               k_win=f["k"], obs1=obs1,
                               npmle1=float(fastnp.moments_at(f["pi"], eta, 1)[:, 0].mean()),
                               logis1=float(FAMILIES["log-logistic (METR)"][0](th, T[te]).mean()))
                    if 0.0 < obs1 < 1.0:
                        dl = fastnp.shift_to_match(f["pi"], eta, obs1)
                        Mm = fastnp.moments_at(f["pi"], eta + dl, 4)
                    else:
                        dl, Mm = np.nan, np.full((te.sum(), 4), np.nan)
                    rec["delta"] = dl
                    for j in (2, 4):
                        u = ust(s[te], n[te], j)
                        ok = np.isfinite(u)
                        rec[f"obs{j}"] = float(u[ok].mean())
                        rec[f"G{j}"] = float(Mm[ok, j - 1].mean())
                        rec[f"beta{j}"] = beta_mom(obs1, Htr, j)
                        rec[f"hom{j}"] = obs1 ** j
                    rows.append(rec)
    return rows


if __name__ == "__main__":
    import warnings
    warnings.filterwarnings("ignore")
    nproc = int(sys.argv[1]) if len(sys.argv) > 1 else 4
    ndraw = int(sys.argv[2]) if len(sys.argv) > 2 else 200
    start = int(sys.argv[3]) if len(sys.argv) > 3 else 0
    draws = range(ndraw + 1) if start == 0 else range(start, start + ndraw)
    fn = f"{RES}/refit_boot_draws.csv" if start == 0 else f"{RES}/refit_boot_draws_part{start}.csv"
    out = []
    with Pool(nproc) as p:
        for i, r in enumerate(p.imap_unordered(one_draw, draws)):
            out.extend(r)
            if i % 10 == 0:
                print("draws done:", i + 1, flush=True)
                pd.DataFrame(out).to_csv(fn, index=False)
    D = pd.DataFrame(out)
    D.to_csv(fn, index=False)
    print("saved", len(D))
