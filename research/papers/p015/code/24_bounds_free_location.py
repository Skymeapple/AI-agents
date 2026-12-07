"""Round 4: long-length success with the location left FREE below 4 h (reviewer r3, major 4).

Round 3's Table 5 imposed one power-law location k log T over all lengths, including the < 1 h -> 1-4 h stretch
where the paper's own forecast test finds that power law wanting.  Here, per frontier agent,
    eta_i = a_{bin(i)}                      for T_i < 4 h  (free offset per bin; edges 1, 15, 60, 120, 240 min;
                                                            bin 0 offset fixed at 0)
    eta_i = c + k log(T_i / 240 min)        for T_i >= 4 h (power law only where Sec. 5.3 found no detectable bias)
    P(success | i) = exp(-exp(eta_i + u_i)),  u_i ~ G unrestricted (NPMLE grid).
k is profiled on a grid (0 to 4 in steps of 0.25); for every k the offsets and c are maximised (Powell, EM inside).
Reported: success on a random suite task at 8, 16 and 40 h at the profile maximum, and its range over all k inside
the 95% profile interval (offsets and G at their profile values; this is a profile range, narrower than a full
LR set over G).  Variants: all tasks; SWAA excluded.
Also: per-agent out-of-window errors (train < 4 h, target >= 4 h) and coverage of the round-2 out-of-window LR
bounds for the same agents (from results/refit_boot_draws.csv draw 0 and results/duality_forecast.csv).
Output: results/bounds_free_location.csv, results/bounds_free_location_summary.txt
"""
import sys
import numpy as np
import pandas as pd
from multiprocessing import Pool
from scipy import optimize
from common import *
import fastnp
from npmle import U_GRID

d = load_runs()
AG = ["Claude Opus 4.6 (Inspect)", "Claude Opus 4.5 (Inspect)", "GPT-5.2", "GPT-5.3-Codex",
      "GPT-5.1-Codex-Max (Inspect)", "Gemini 3 Pro", "GPT-5 (Inspect)"]
EDGES = np.array([0, 1, 15, 60, 120, 240])
KGRID = np.arange(0.0, 4.001, 0.25)
TST = np.array([480.0, 960.0, 2400.0])


def eta_of(x, k, T, bins, long):
    a = np.concatenate([[0.0], x[:-1]])
    return np.where(long, x[-1] + k * np.log(np.maximum(T, 240) / 240.0), a[np.clip(bins, 0, len(a) - 1)])


def work(args):
    alias, noswaa = args
    tt = task_table(d[d.alias == alias])
    if noswaa:
        tt = tt[tt.source != "SWAA"]
    n, s, T = tt.n.values.astype(float), tt.s.values.astype(float), tt["T"].values.astype(float)
    long = T >= 240
    bins = np.searchsorted(EDGES, T, side="right") - 1
    present = sorted(set(bins[~long]))
    b0 = present[0]
    bins = np.array([present.index(b) if b in present else 0 for b in bins])  # re-index, first present bin = 0
    nfree = len(present) - 1
    x = np.zeros(nfree + 1)
    rows = []
    st = {"pi": None}
    for k in KGRID:
        def negll(xx):
            pi, ll = fastnp.em(fastnp._LL(n, s, eta_of(xx, k, T, bins, long)), st["pi"], iters=400, tol=1e-7)
            st["pi"] = pi
            return -ll
        r = optimize.minimize(negll, x, method="Powell", options=dict(xtol=1e-3, ftol=1e-7, maxiter=3000))
        x = r.x
        pi, ll = fastnp.em(fastnp._LL(n, s, eta_of(x, k, T, bins, long)), st["pi"], iters=3000, tol=1e-9)
        Sst = [float(np.exp(-np.exp(np.clip(x[-1] + k * np.log(Ts / 240.0) + U_GRID, -40, 8))) @ pi) for Ts in TST]
        rows.append(dict(alias=alias, noSWAA=noswaa, k_long=k, ll=ll, c=x[-1], S8=Sst[0], S16=Sst[1], S40=Sst[2]))
    return rows


if __name__ == "__main__":
    import warnings
    warnings.filterwarnings("ignore")
    nproc = int(sys.argv[1]) if len(sys.argv) > 1 else 4
    jobs = [(a, ns) for ns in (False, True) for a in AG]
    with Pool(nproc) as p:
        res = p.map(work, jobs)
    P = pd.DataFrame([r for rr in res for r in rr])
    P.to_csv(f"{RES}/bounds_free_location.csv", index=False)
    old = pd.read_csv(f"{RES}/duality_bounds.csv")
    oldn = pd.read_csv(f"{RES}/bounds_noswaa.csv")
    L = ["Success on a random suite task at 8/16/40 h with location free below 4 h and a power law (elasticity k_long) "
         "only above 4 h.  Point = profile maximum; range = over k_long in the 95% profile interval.  "
         "Round-3 single-power-law LR bounds (Table 5) for comparison."]
    for (a, ns), g in P.groupby(["alias", "noSWAA"], sort=False):
        g = g.sort_values("k_long")
        j = g.ll.idxmax()
        ins = g[g.ll >= g.ll.max() - 1.92]
        o = (oldn[(oldn.alias == a) & (oldn.Tstar_h == 40)] if ns else old[(old.alias == a) & (old.Tstar_h == 40)])
        L.append(f"{a:30s} {'noSWAA' if ns else 'all   '} k_long {g.loc[j, 'k_long']:.2f} [{ins.k_long.min():.2f}, "
                 f"{ins.k_long.max():.2f}]{' (edge)' if ins.k_long.max() >= KGRID[-1] or ins.k_long.min() <= KGRID[0] else ''}; "
                 f"S(8h) {g.loc[j, 'S8']:.2f} [{ins.S8.min():.2f}, {ins.S8.max():.2f}]; "
                 f"S(16h) {g.loc[j, 'S16']:.2f} [{ins.S16.min():.2f}, {ins.S16.max():.2f}]; "
                 f"S(40h) {g.loc[j, 'S40']:.2f} [{ins.S40.min():.2f}, {ins.S40.max():.2f}]  | round 3 40h LR bound "
                 f"[{float(o['lo'].iloc[0]):.2f}, {float(o['hi'].iloc[0]):.2f}]")
    # per-agent out-of-window errors and LR-bound coverage, train < 4 h -> target >= 4 h
    B = pd.read_csv(f"{RES}/refit_boot_draws.csv")
    B = B[(B.draw == 0) & (B.cut == 240.0) & (~B.exclSWAA) & (~B.nn) & (B.band == ">=C")]
    F = pd.read_csv(f"{RES}/duality_forecast.csv")
    F = F[(F.cut_min == 240.0) & (F.band == ">=C")]
    L.append("\nOut-of-window, train < 4 h -> all targets >= 4 h (draw 0): obs, NPMLE forecast, error; round-2 NPMLE LR bound "
             "for the target mean (does it contain the observed mean?)")
    for a in AG:
        b = B[B.alias == a].iloc[0]
        f = F[F.alias == a].iloc[0]
        inside = f["NPMLE bound lo"] - 1e-9 <= f.obs <= f["NPMLE bound hi"] + 1e-9
        L.append(f"  {a:30s} obs {b.obs1:.2f} pred {b.npmle1:.2f} err {b.npmle1 - b.obs1:+.2f} | LR bound "
                 f"[{f['NPMLE bound lo']:.2f}, {f['NPMLE bound hi']:.2f}] contains obs: {inside}")
    allF = F.copy()
    allF["inside"] = (allF["NPMLE bound lo"] - 1e-9 <= allF.obs) & (allF.obs <= allF["NPMLE bound hi"] + 1e-9)
    L.append(f"  all 20 agents: observed mean inside out-of-window LR bound for {int(allF.inside.sum())}/{len(allF)}")
    open(f"{RES}/bounds_free_location_summary.txt", "w").write("\n".join(L) + "\n")
    print("\n".join(L))
