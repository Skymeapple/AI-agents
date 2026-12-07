"""Revision r4: the extrapolation reach of an evaluation DESIGN (Theorems 8-9 of the paper).

Two designs with the same per-task depth D:
  FULL(D): D rollouts per task, all outcomes recorded; observation X ~ Bin(D, p)           (the usual design)
  FS(D):   rollouts stop at the first success, capped at D; observation T ^ (D+1)           (early stopping,
           e.g. Best-of-N jailbreaking, "sample until solved")
Target: pass@k with k = s*D, s = k/D.

Part A (finite D, rigorous):  for M in 1e2..1e8 and s in {1, 1.25, 1.5, 2, 3} compute
  R_lo: Pratt lower bound from a Hellinger-modulus pair of grid laws (same construction as exp_poisson.py);
        valid for every 95% procedure, uniformly over laws F of p;
  R_up: best Hoeffding-certified linear estimator  mean_i h(obs_i) +- (bias + range(h) * kappa),
        h chosen by LP on a p-grid, then re-evaluated on a 2e6-point grid with a Lipschitz slack.
Part B (Poisson limit, sanity check of the analytic bounds):  TV-modulus LP
  delta(s,t) = sup { int e^{-s lam} dDelta : ||Delta|| <= 1, ||Delta P||_1 <= t }
  over grid-supported signed measures, for the Poisson kernel (FULL) and the censored-exponential kernel (FS).
  Grid-supported measures give values <= the true modulus, which Theorems 7-8 bound by t^min(1,2/s) (FULL) and
  t^{(2/pi) arcsin(min(1,1/s))} (FS).  A grid value above the bound would falsify the theorem.
  (For FS the observation tau is binned; binning can only lower ||Delta P||, so the FS values are upper
  estimates of the grid modulus; they are reported only as a check.)
Outputs: results/design_reach_bounds.csv, results/design_reach_exponents.csv, results/design_tvmod.csv
"""
import os, sys, time
import numpy as np, pandas as pd
from scipy.optimize import linprog
from scipy.stats import binom, poisson
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(__file__))
from exp_poisson import W_modulus
from exp_minimax import one_minus_bc, EPS

RES = os.path.join(os.path.dirname(__file__), "..", "results")
D = int(os.environ.get("DDEPTH", 32))
SS = [1.0, 1.25, 1.5, 2.0, 3.0]
MS = [10 ** e for e in range(2, 9)]
A_GRID = [1.0, 4.0, 16.0, 64.0]
LAMP = np.linspace(0, 1, 401)[1:]
NFINE = 2_000_000


def pgrid(D=D):
    lam = np.unique(np.concatenate([[0.0], np.logspace(-4, np.log10(40), 220)]))
    p = np.unique(np.concatenate([np.minimum(lam / D, 1.0), np.linspace(0, 1, 41)]))
    return p


def kernel(design, p, D=D):
    if design == "FULL":
        x = np.arange(D + 1)
        return binom.pmf(x[:, None], D, p[None, :])
    # FS: P(T = j) = p (1-p)^{j-1}, j = 1..D ; P(T > D) = (1-p)^D
    j = np.arange(1, D + 1)
    P = p[None, :] * (1 - p[None, :]) ** (j[:, None] - 1)
    return np.vstack([P, (1 - p[None, :]) ** D])


def lower(gv, B, M):
    best = (0.0, None)
    for a in A_GRID:
        eta = a / M
        sol = W_modulus(gv, B, eta)
        if sol is None:
            continue
        wF, wG = sol["wF"], sol["wG"]
        h = one_minus_bc(B @ wF, B @ wG)
        if h > eta:
            lr = eta / h; mid = 0.5 * (wF + wG)
            wF, wG = mid + lr * (wF - mid), mid + lr * (wG - mid)
        Delta = float(gv @ (wG - wF))
        mid = 0.5 * (wF + wG); u = 0.5 * (wG - wF); Pm = B @ mid; Bu = B @ u
        tot = 0.0
        for sg in (+1, -1):
            hs = np.array([one_minus_bc(Pm, Pm + sg * l * Bu) for l in LAMP])
            bcM2 = np.exp(2 * M * np.log1p(-np.minimum(hs, 1 - 1e-16)))
            tv = np.sqrt(np.maximum(0, 1 - bcM2))
            tot += np.sum(np.maximum(0, 1 - EPS - tv)) * (LAMP[1] - LAMP[0])
        R = 0.25 * Delta * tot
        if R > best[0]:
            best = (R, a)
    return best


def expect(design, h, p, D=D):
    """E_p h(obs) on an arbitrary p-array, computed stably."""
    if design == "FULL":
        out = np.zeros_like(p)
        for x in range(D + 1):
            out += h[x] * binom.pmf(x, D, p)
        return out
    w = 1 - p
    # E h = h1 + sum_{j=1}^{D} (h_{j+1} - h_j) w^j   (h_{D+1} = censored value)
    dh = np.diff(h)
    out = np.full_like(p, h[0]); wj = np.ones_like(p)
    for j in range(1, D + 1):
        wj = wj * w; out += dh[j - 1] * wj
    return out


def upper(design, k, M, D=D, return_h=False):
    kap = np.sqrt(np.log(2 / EPS) / (2 * M))
    p = np.unique(np.concatenate([np.linspace(0, 1, 3001), np.logspace(-6, 0, 3000)]))
    B = kernel(design, p, D); tgt = (1 - p) ** k
    J = B.shape[0]; nv = J + 3            # h, b, hmax, hmin
    cost = np.zeros(nv); cost[J] = 1; cost[J + 1] = kap; cost[J + 2] = -kap
    A1 = np.hstack([B.T, -np.ones((len(p), 1)), np.zeros((len(p), 2))])
    A2 = np.hstack([-B.T, -np.ones((len(p), 1)), np.zeros((len(p), 2))])
    I = np.eye(J)
    A3 = np.hstack([I, np.zeros((J, 1)), -np.ones((J, 1)), np.zeros((J, 1))])
    A4 = np.hstack([-I, np.zeros((J, 1)), np.zeros((J, 1)), np.ones((J, 1))])
    r = linprog(cost, A_ub=np.vstack([A1, A2, A3, A4]),
                b_ub=np.concatenate([tgt, -tgt, np.zeros(2 * J)]),
                bounds=[(-1e4, 1e4)] * J + [(0, None), (None, None), (None, None)], method="highs")
    if r.status != 0:
        return dict(R_up=np.nan)
    h = r.x[:J]
    # rigorous re-evaluation: fine grid + Lipschitz slack on [0,1]
    pf = np.linspace(0, 1, NFINE + 1)
    b = np.abs(expect(design, h, pf, D) - (1 - pf) ** k)
    if design == "FULL":
        lip = D * np.max(np.abs(np.diff(h)))
    else:
        lip = float(np.sum(np.arange(1, D + 1) * np.abs(np.diff(h))))
    lip += k
    bias = float(b.max()) + lip * (1.0 / NFINE) / 2 + 1e-12 * np.abs(h).sum()
    rng = float(h.max() - h.min())
    out = dict(R_up=bias + rng * kap, up_bias=bias, up_range=rng, R_up_lp=float(r.fun))
    if return_h:
        out["h"] = h
    return out


def job(args):
    design, s = args
    t0 = time.time()
    p = pgrid(); B = kernel(design, p); k = int(round(s * D)); gv = 1 - (1 - p) ** k
    out = []
    for M in MS:
        lo, a = lower(gv, B, M)
        up = upper(design, k, M)
        out.append(dict(design=design, D=D, s=k / D, k=k, M=M, R_lo=lo, lo_a=a, **up))
    print(design, s, f"{time.time() - t0:.0f}s", [(o["M"], round(o["R_lo"], 4), round(o["R_up"], 4)) for o in out],
          flush=True)
    return out


# ---------------------------------------------------------------- Part B: Poisson-limit TV modulus (check)
LAMB = np.unique(np.concatenate([[0.0], np.logspace(-4, np.log10(60), 300)]))


def kern_pois():
    y = np.arange(0, 160)
    return poisson.pmf(y[:, None], LAMB[None, :])


def kern_fs(nb=1500):
    x = np.linspace(0, 1, nb + 1)
    E = np.exp(-np.outer(x, LAMB))
    return np.vstack([E[:-1] - E[1:], E[-1:]])


def tvmod(B, s, t):
    m = len(LAMB); K = B.shape[0]; f = np.exp(-s * LAMB)
    c = np.concatenate([-f, f, np.zeros(2 * K)])
    Aeq = np.hstack([B, -B, -np.eye(K), np.eye(K)])
    Aub = np.vstack([np.concatenate([np.ones(2 * m), np.zeros(2 * K)]),
                     np.concatenate([np.zeros(2 * m), np.ones(2 * K)])])
    r = linprog(c, A_ub=Aub, b_ub=[1, t], A_eq=Aeq, b_eq=np.zeros(K), bounds=(0, None), method="highs")
    return -r.fun


def part_b():
    Bp, Bf = kern_pois(), kern_fs()
    rows = []
    for s in [1.25, 1.5, 2, 3, 4]:
        for t in [1e-2, 1e-3, 1e-4]:
            rows.append(dict(s=s, t=t, full_grid=tvmod(Bp, s, t), full_bound=t ** min(1, 2 / s),
                             fs_grid_binned=tvmod(Bf, s, t),
                             fs_bound=t ** ((2 / np.pi) * np.arcsin(min(1.0, 1 / s)))))
            print(rows[-1], flush=True)
    df = pd.DataFrame(rows)
    df.to_csv(os.path.join(RES, "design_tvmod.csv"), index=False, float_format="%.5g")
    return df


def main():
    if len(sys.argv) > 1 and sys.argv[1] == "tv":
        part_b(); return
    jobs = [(d, s) for s in SS for d in ("FS", "FULL")]
    with Pool(int(os.environ.get("NPROC", 4))) as pool:
        res = pool.map(job, jobs, chunksize=1)
    df = pd.DataFrame([r for rr in res for r in rr]).sort_values(["design", "s", "M"])
    df["ratio"] = df.R_up / df.R_lo
    df.to_csv(os.path.join(RES, f"design_reach_bounds_D{D}.csv"), index=False, float_format="%.6g")
    ex = []
    for (d, s), g in df.groupby(["design", "s"]):
        lm = np.log(g.M.values.astype(float))
        for lo_, hi_ in [(1e2, 1e4), (1e4, 1e6), (1e6, 1e8)]:
            sel = (g.M >= lo_) & (g.M <= hi_)
            ex.append(dict(design=d, D=D, s=s, M_from=lo_, M_to=hi_,
                           slope_lo=-np.polyfit(lm[sel], np.log(g.R_lo.values[sel]), 1)[0],
                           slope_up=-np.polyfit(lm[sel], np.log(g.R_up.values[sel]), 1)[0]))
    ex = pd.DataFrame(ex)
    ex["limit_exponent_up"] = [0.5 * min(1, 2 / s) if d == "FULL" else 0.5 * (2 / np.pi) * np.arcsin(min(1, 1 / s))
                               for d, s in zip(ex.design, ex.s)]
    ex.to_csv(os.path.join(RES, f"design_reach_exponents_D{D}.csv"), index=False, float_format="%.4f")
    pd.set_option("display.width", 220)
    print(df.to_string()); print(ex.to_string())


if __name__ == "__main__":
    main()
