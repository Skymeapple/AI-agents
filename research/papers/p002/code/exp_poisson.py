"""Revision r3: the Poisson (n -> infinity, s = k/n fixed) limit of the finite-task minimax problem.

As n -> infinity with lambda = n p, X ~ Bin(n, p) -> Y ~ Poisson(lambda) and pass@(s n) -> 1 - exp(-s lambda).
The limit problem: from M i.i.d. draws of a Poisson mixture with unknown mixing law G on [0, inf), give a
95% interval for theta_s(G) = 1 - E_G exp(-s lambda) (one minus the Laplace transform of G at s).
Theorem 6 (paper) shows that the finite-n lower bounds converge to the lower bounds of this problem and the
finite-n achievable (Chernoff/Hoeffding linear) bounds converge to their Poisson counterparts; hence the
"scale collapse" in s = k/n.

LOWER bound R_lo^P(s, M): same construction as exp_minimax.py (W-modulus SOCP, exact 1-BC, Pratt integral),
with laws on a lambda-grid in [0, LMAX] and the count law Poisson(lambda) on {0..K-1} plus a tail bin {>= K}.
Merging the tail bin can only increase BC; the true 1-BC exceeds the binned one by at most
sqrt(P_tail Q_tail) <= TAILMAX (computed, < 1e-15), which is added before the Pratt integral, so R_lo^P is a
rigorous lower bound for the Poisson problem restricted to laws on [0, LMAX] (hence for the full problem).

UPPER bound R_up^P(s, M): linear estimator  theta_hat = 1 - mean_i h(Y_i),  h(y) = sum_j c_j (1 - u_j)^y,
u_j in [0, UMAX], UMAX < 2.  Each term is unbiased for exp(-u_j lambda) and |1-u_j|^y <= 1.
Bias b(lambda) = sum_j c_j exp(-u_j lambda) - exp(-s lambda); interval half-width
  sup_lambda |b| + (max_y h - min_y h) * sqrt(ln(2/eps) / (2M))      (Hoeffding),
valid for every G and for fixed, non-identical tasks.  c is chosen by an LP on grids; the reported value is
re-evaluated rigorously afterwards (fine lambda grid + derivative slack + exact tail of lambda, y up to YMAX
plus a geometric tail bound).
For s <= 1 and 1 < s < 2 the single term u = s (the "Good-Toulmin" estimator 1-(1-s)^Y) is unbiased with range
1 resp. s (Proposition 7); the LP contains it as a feasible point (s on the u-grid).

Outputs: results/poisson_bounds.csv, results/poisson_exponents.csv
"""
import os, sys, time
import numpy as np, pandas as pd
from scipy.stats import poisson
from scipy.optimize import linprog
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(__file__))
import cvxpy as cp
from exp_minimax import one_minus_bc, EPS


def W_modulus(gv, B, eta):
    """Same program as exp_minimax.W_modulus, written with a vectorised rotated second-order cone
    (t_x (Bw)_x >= (Bv)_x^2) so that it compiles quickly."""
    K, mm = B.shape
    s = np.sqrt(eta)
    wm = cp.Variable(mm, nonneg=True); v = cp.Variable(mm); t = cp.Variable(K, nonneg=True)
    Bv = B @ v; Bw = B @ wm
    cons = [cp.sum(wm) == 1, cp.sum(v) == 0, wm - s * v >= 0, wm + s * v >= 0, cp.sum(t) <= 1,
            cp.SOC(t + Bw, cp.vstack([2 * Bv, t - Bw]), axis=0)]
    prob = cp.Problem(cp.Maximize(gv @ v), cons)
    for kw in (dict(solver="CLARABEL"), dict(solver="SCS", eps=1e-9, max_iters=100000)):
        try:
            prob.solve(**kw)
            if v.value is not None and prob.status in ("optimal", "optimal_inaccurate"):
                break
        except Exception:
            continue
    if v.value is None:
        return None
    wmv, vv = np.maximum(wm.value, 0), v.value
    wF = np.maximum(wmv - s * vv, 0); wF /= wF.sum()
    wG = np.maximum(wmv + s * vv, 0); wG /= wG.sum()
    return dict(W=float(2 * s * gv @ vv), wF=wF, wG=wG, status=prob.status)

RES = os.path.join(os.path.dirname(__file__), "..", "results")
LMAX, K = 10.0, 45
LAMP = np.linspace(0, 1, 401)[1:]
A_GRID = [1.0, 4.0, 16.0, 64.0]
SS = [1, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 12, 16]
MS = [10 ** e for e in range(2, 11)]


def lam_grid():
    return np.unique(np.concatenate([[0.0], np.logspace(-6, np.log10(LMAX), 250)]))


def pois_matrix(lam):
    x = np.arange(K)
    P = poisson.pmf(x[:, None], lam[None, :])
    tail = poisson.sf(K - 1, lam)[None, :]
    return np.vstack([P, tail])  # (K+1, m)


TAILMAX = float(poisson.sf(K - 1, LMAX))


def lower(s, M, lam, B):
    gv = 1 - np.exp(-s * lam)
    best = None
    for a in A_GRID:
        eta = a / M
        sol = W_modulus(gv, B, eta)
        if sol is None:
            continue
        wF, wG = sol["wF"], sol["wG"]
        h = one_minus_bc(B @ wF, B @ wG) + TAILMAX
        if h > eta:
            lamr = eta / h; mid = 0.5 * (wF + wG)
            wF, wG = mid + lamr * (wF - mid), mid + lamr * (wG - mid)
        Delta = float(gv @ (wG - wF))
        mid = 0.5 * (wF + wG); u = 0.5 * (wG - wF); Pm = B @ mid; Bu = B @ u
        tot = 0.0
        for sg in (+1, -1):
            hs = np.array([one_minus_bc(Pm, Pm + sg * l * Bu) for l in LAMP]) + TAILMAX
            bcM2 = np.exp(2 * M * np.log1p(-np.minimum(hs, 1 - 1e-16)))
            tv = np.sqrt(np.maximum(0, 1 - bcM2))
            tot += np.sum(np.maximum(0, 1 - EPS - tv)) * (LAMP[1] - LAMP[0])
        R = 0.25 * Delta * tot
        if best is None or R > best[0]:
            best = (R, a, wF, wG)
    return best


UMAX = 1.95
JDEG = 30          # u_j = j * UMAX / JDEG, j = 0..JDEG; with w = exp(-lambda*UMAX/JDEG) the bias is a polynomial in w
YMAX = 4000
NW = 2_000_000
U64 = np.finfo(float).eps / 2


def upper(s, M):
    """Hoeffding-certified linear estimator, coefficients by LP, then rigorous re-evaluation."""
    kap = np.sqrt(np.log(2 / EPS) / (2 * M))
    dl = UMAX / JDEG; U = dl * np.arange(JDEG + 1); q = s / dl
    th = np.linspace(0, np.pi, 3001); wg = (1 - np.cos(th)) / 2
    A = wg[:, None] ** np.arange(JDEG + 1)[None, :]; tgt = wg ** q
    yg = np.arange(0, 600)
    H = (1 - U)[None, :] ** yg[:, None]
    J = JDEG + 1; nv = J + 3
    cost = np.zeros(nv); cost[J] = 1.0; cost[J + 1] = kap; cost[J + 2] = -kap
    rows, rhs = [], []
    for sg in (+1, -1):
        blk = np.zeros((len(wg), nv)); blk[:, :J] = sg * A; blk[:, J] = -1; rows.append(blk); rhs.append(sg * tgt)
    blk = np.zeros((len(yg), nv)); blk[:, :J] = H; blk[:, J + 1] = -1; rows.append(blk); rhs.append(np.zeros(len(yg)))
    blk = np.zeros((len(yg), nv)); blk[:, :J] = -H; blk[:, J + 2] = 1; rows.append(blk); rhs.append(np.zeros(len(yg)))
    r = linprog(cost, A_ub=np.vstack(rows), b_ub=np.concatenate(rhs),
                bounds=[(-1e6, 1e6)] * J + [(0, None), (None, None), (None, None)], method="highs")
    if r.status != 0:
        return dict(R_up=np.nan)
    c = r.x[:J]
    out = rigorous_upper(c, U, q, kap)
    out["R_up_lp"] = float(r.fun)
    if s <= 2:  # Good-Toulmin estimator 1-(1-s)^Y: unbiased, |1-s| <= 1 (s = 2 gives (-1)^Y)
        gt = max(1.0, s)  # range of (1-s)^Y over y >= 0: [0,1] for s <= 1, [-(s-1), 1] for 1 < s < 2
        out["R_up_GT"] = gt * kap
        if out["R_up_GT"] < out["R_up"]:
            out.update(R_up=out["R_up_GT"], up_bias=0.0, up_range=gt, up_l1=1.0)
    return out


def rigorous_upper(c, U, q, kap):
    """sup over lambda in [0, inf] of |bias| = sup over w in [0,1] of |P(w) - w^q|, P(w) = sum_j c_j w^j.
    Chebyshev nodes w_i = (1-cos(theta_i))/2 with equal theta-spacing h = pi/NW; on each cell
    |P(w)-P(w_i)| <= deg*||P||*h/2 (Bernstein's inequality in the angle variable), and w^q is monotone.
    Floating-point evaluation error of Horner's rule is bounded by 2*deg*u*sum_j |c_j| w^j <= 2*deg*u*||c||_1."""
    deg = len(c) - 1
    th = np.linspace(0, np.pi, NW + 1); w = (1 - np.cos(th)) / 2
    P = np.zeros_like(w)
    for cj in c[::-1]:
        P = P * w + cj
    l1 = float(np.abs(c).sum()); rnd = 2 * (deg + 1) * U64 * l1 * 1.01
    Pn = (np.max(np.abs(P)) + rnd) / (1 - deg * np.pi / (2 * NW))
    tq = w ** q
    b = np.abs(P - tq)
    cell = np.maximum(b[:-1], b[1:]) + np.diff(tq)
    bias = float(cell.max()) + deg * Pn * (np.pi / NW) / 2 + rnd
    y = np.arange(0, YMAX + 1)
    h = ((1 - U)[None, :] ** y[:, None]) @ c
    pos = U > 0
    c0 = float(c[~pos].sum())
    rest = float(np.sum(np.abs(c[pos]) * np.abs(1 - U[pos]) ** (YMAX + 1)))
    hmax = max(h.max(), c0 + rest) + rnd; hmin = min(h.min(), c0 - rest) - rnd
    return dict(R_up=bias + (hmax - hmin) * kap, up_bias=bias, up_range=hmax - hmin, up_l1=l1)


def job(s):
    t0 = time.time()
    lam = lam_grid(); B = pois_matrix(lam)
    out = []
    for M in MS:
        lo = lower(s, M, lam, B)
        up = upper(s, M)
        out.append(dict(s=s, M=M, R_lo=lo[0], lo_a=lo[1], **up))
    print(s, f"{time.time()-t0:.0f}s", [(o["M"], round(o["R_lo"], 5), round(o["R_up"], 5)) for o in out], flush=True)
    return out


def main():
    with Pool(int(os.environ.get("NPROC", 4))) as pool:
        res = pool.map(job, sorted(SS, key=lambda v: -v), chunksize=1)
    df = pd.DataFrame([r for rr in res for r in rr]).sort_values(["s", "M"])
    df["ratio"] = df.R_up / df.R_lo
    df.to_csv(os.path.join(RES, "poisson_bounds.csv"), index=False, float_format="%.6g")
    ex = []
    for s, d in df.groupby("s"):
        lm = np.log(d.M.values.astype(float))
        for lo_, hi_ in [(1e2, 1e10), (1e4, 1e10), (1e6, 1e10), (1e8, 1e10)]:
            sel = (d.M >= lo_) & (d.M <= hi_)
            if sel.sum() < 2:
                continue
            bl = -np.polyfit(lm[sel], np.log(d.R_lo.values[sel]), 1)[0]
            bu = -np.polyfit(lm[sel], np.log(d.R_up.values[sel]), 1)[0]
            ex.append(dict(s=s, M_from=lo_, M_to=hi_, slope_lo=bl, slope_up=bu, inv_s=1 / s, conj=min(0.5, 1 / s)))
    ex = pd.DataFrame(ex)
    ex.to_csv(os.path.join(RES, "poisson_exponents.csv"), index=False, float_format="%.4f")
    pd.set_option("display.width", 200)
    print(df.to_string()); print(ex.to_string())


if __name__ == "__main__":
    if len(sys.argv) > 2:
        s = float(sys.argv[1]); M = float(sys.argv[2])
        lam = lam_grid(); B = pois_matrix(lam)
        t0 = time.time(); print(lower(s, M, lam, B)[:2], time.time() - t0)
        t0 = time.time(); print(upper(s, M), time.time() - t0)
    else:
        main()
