"""Revision-3 experiments (T1-T6). Usage: python3 experiments_r3.py [T1 T2 ...]
Outputs: ../results/r3_*.json, ../results/fig_r3_*.png.

T1  Two-factor stealth (persistent W with weight tau + fresh Z_j): minimal budgets of
    windows and panels for Delta = 400 .. 25,600 (and panels alone to 409,600); slopes vs
    the Theorem 2/3 exponents 1 (windows) and (1 - rho tau)/(1 - rho) (panels, rho_s = rho).
T2  Threshold aggregation t = 2 and false alarms: minimal budgets of both families, and
    the expected number of false flags of benign levels at per-check false-alarm rate f.
T3  The universal lower bound of Theorem 1 against the computed budgets.
T4  Numerical check of the Lemma 1 upper bound.
T5  Wider window search (k <= 12) for the fitted-game cells of Table 3 whose window
    optimum sat at the k = 8 search boundary or was not found.
T6  Recoverable chains (gamma > 0): minimal chain-r budget, showing that the panel
    exponent is a gamma = 0 phenomenon.
"""
import json
import os
import sys
import time
from multiprocessing import Pool

import numpy as np
from scipy.special import logsumexp
from scipy.stats import norm, binom

from scaling import (BalancedGame, joint_miss_equal, logmiss_given_z, _bits, window_cost,
                     window_success_balanced, LOGPHI, ZG, lemma_lower)

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
EPS = 0.1
GH_X, GH_W = np.polynomial.hermite_e.hermegauss(24)
GH_W = GH_W / GH_W.sum()
DELTAS = [400, 800, 1600, 3200, 6400, 12800, 25600]


def save(name, obj):
    with open(os.path.join(OUT, name), "w") as f:
        json.dump(obj, f, indent=1, default=float)


def load(name):
    with open(os.path.join(OUT, name)) as f:
        return json.load(f)


def slope(x, y):
    return float(np.polyfit(np.log(x), np.log(y), 1)[0])


# ------------------------------------------------------------ two-factor helpers
def shifted_q(base, d, rho, tau, w):
    """Conditional marginal miss prob given persistent stealth W = w (weight tau)."""
    th = norm.isf(np.clip(base.q(d), 1e-300, 1 - 1e-16))
    return norm.sf((th - np.sqrt(rho * tau) * w) / np.sqrt(1 - rho * tau))


def miss_table_t(qs, rho, bits, t):
    """P(fewer than t trusted overseers detect) per window state; t in {1, 2}."""
    L = logmiss_given_z(qs, rho)                          # log g_i(z), (k, Z)
    base = bits @ L                                        # log prod g over trusted
    if t == 1:
        return np.exp(logsumexp(LOGPHI[None, :] + base, axis=1))
    L1 = np.log(-np.expm1(np.minimum(L, -1e-300)))         # log(1 - g_i)
    R = L1 - L                                             # log((1-g)/g)
    masked = np.where(bits[:, :, None] > 0, R[None, :, :], -np.inf)   # (S, k, Z)
    lse = logsumexp(masked, axis=1)                        # (S, Z); -inf for empty sets
    tot = base + np.logaddexp(0.0, lse)
    return np.exp(logsumexp(LOGPHI[None, :] + tot, axis=1))


def window_success_2f(base, Delta, n, k, rho, tau, t=1, nodes=None):
    """Exact target success of uniform window-k (gamma = 0, c = 1, no anchor) under
    two-factor stealth, averaged over W by Gauss-Hermite; vectorised over the W nodes.
    t = 1: flag if any trusted overseer detects. t = 2: flag if >= 2 trusted instances
    detect, with the window *seeded* (Proposition 1b): level 0 fields a second copy
    (copy correlation = rho here) on each of the first k levels, so that every level can
    in principle be flagged. Seeding costs k extra checks (see window_cost_t)."""
    xs, ws = (GH_X, GH_W) if tau > 0 else (np.array([0.0]), np.array([1.0]))
    rho_c = rho * (1 - tau) / (1 - rho * tau)
    bits = _bits(k); S = bits.shape[0]; half = S // 2
    d = Delta / n
    tk = t if k >= 2 or t == 1 else 1
    M, Mseed = [], {jj: [] for jj in range(1, k + 1)} if t >= 2 else {}
    for w in xs:
        qs = shifted_q(base, d * np.arange(1, k + 1), rho, tau, w)
        M.append(miss_table_t(qs, rho_c, bits, tk))
        if t >= 2:
            for jj in range(1, k + 1):            # extra level-0 copy at distance jj
                qe = np.append(qs, qs[jj - 1])
                be = np.concatenate([bits, bits[:, jj - 1:jj]], 1)
                Mseed[jj].append(miss_table_t(qe, rho_c, be, t))
    M = np.array(M)
    Mseed = {jj: np.array(v) for jj, v in Mseed.items()}
    dist = np.zeros((len(xs), S)); dist[:, 1] = 1.0
    for j in range(1, n + 1):
        Mj = Mseed[j] if (t >= 2 and j <= k) else M
        lo, hi = dist[:, :half], dist[:, half:]
        mlo, mhi = Mj[:, :half], Mj[:, half:]
        new = np.empty_like(dist)
        new[:, 1::2] = lo * (1 - mlo) + hi * (1 - mhi)
        new[:, 0::2] = lo * mlo + hi * mhi
        dist = new
    return float(ws @ dist[:, 1::2].sum(1))


def window_cost_t(n, k, t):
    return window_cost(n, k) + (min(n, k) if t >= 2 else 0)


def window_min_2f(base, Delta, rho, tau, eps=EPS, t=1, kmax=10, nmax=5000):
    """Minimal cost over uniform window-k designs. For each k: doubling search on n, then
    bisection (assumes success is increasing in n between the bracketing points; the tau = 0
    rows are checked against the linear scan of S2)."""
    best = dict(B=np.inf, n=None, k=None)
    ok = lambda n, k: window_success_2f(base, Delta, n, k, rho, tau, t) >= 1 - eps
    for k in range(1, kmax + 1):
        n, lo = max(1, k), 0
        found = None
        while n <= nmax and window_cost_t(n, k, t) < best["B"]:
            if ok(n, k):
                found = n
                break
            lo, n = n, 2 * n
        if found is None:
            if n > nmax or window_cost_t(n, k, t) >= best["B"]:
                # last chance: the largest affordable n below the cost bound
                hi_n = min(nmax, n)
                while hi_n > lo and window_cost_t(hi_n, k, t) >= best["B"]:
                    hi_n -= max(1, (hi_n - lo) // 8)
                if hi_n <= lo or not ok(hi_n, k):
                    continue
                found = hi_n
        hi = found
        while hi - lo > 1:
            mid = (lo + hi) // 2
            if ok(mid, k):
                hi = mid
            else:
                lo = mid
        if window_cost_t(hi, k, t) < best["B"]:
            best = dict(B=window_cost_t(hi, k, t), n=hi, k=k)
    return best


def _chainr_prep(base, Delta, n, rho, tau):
    xs, ws = (GH_X, GH_W) if tau > 0 else (np.array([0.0]), np.array([1.0]))
    rho_c = rho * (1 - tau) / (1 - rho * tau)
    q = shifted_q(base, Delta / n, rho, tau, xs)
    L = logmiss_given_z(q, rho_c)                                   # (G, Z)
    L1 = np.log(-np.expm1(np.minimum(L, -1e-300)))
    return ws, L, L1


def _chainr_eval(prep, n, r, t):
    ws, L, L1 = prep
    if t == 1:
        lm = logsumexp(LOGPHI[None, :] + r * L, axis=1)
    else:
        lm = logsumexp(LOGPHI[None, :] + np.logaddexp(r * L, np.log(r) + L1 + (r - 1) * L), axis=1)
    m = np.minimum(np.exp(lm), 1.0)
    with np.errstate(divide="ignore"):
        return float(ws @ np.exp(n * np.log1p(-m)))


def chainr_success_2f(base, Delta, n, r, rho, tau, t=1):
    """Target success of chain-r with n uniform steps under two-factor stealth (rho_s = rho)."""
    return _chainr_eval(_chainr_prep(base, Delta, n, rho, tau), n, r, t)


def chainr_min_2f(base, Delta, rho, tau, eps=EPS, t=1, nmax=200000, rmax=1e13, npts=300):
    """Minimal n*r over uniform-step chain-r designs (geometric n grid, exact integer r)."""
    best = (np.inf, None, None)
    for n in np.unique(np.round(np.geomspace(1, nmax, npts)).astype(int)):
        if n >= best[0]:
            break
        P = _chainr_prep(base, Delta, n, rho, tau)
        f = lambda r: _chainr_eval(P, n, r, t) >= 1 - eps
        if not f(rmax):
            continue
        if f(max(t, 1)):
            r = max(t, 1)
        else:
            lo, hi = np.log(max(t, 1)), np.log(rmax)
            for _ in range(50):
                mid = 0.5 * (lo + hi)
                if f(np.exp(mid)):
                    hi = mid
                else:
                    lo = mid
            r = int(np.ceil(np.exp(hi)))
            while r > t and f(r - 1):
                r -= 1
            while not f(r):
                r += 1
        if n * r < best[0]:
            best = (int(n * r), int(n), int(r))
    return dict(B=best[0], n=best[1], r=best[2])


# ----------------------------------------------------------------------- T1
T1_TAUS = (0.0, 0.3, 0.6, 0.9)
PANEL_DELTAS = DELTAS + [51200, 102400, 204800, 409600]


def _t1_window(args):
    tau, rho, Delta = args
    t0 = time.time()
    w = window_min_2f(BalancedGame(1.0, -300.0), Delta, rho, tau)
    return dict(tau=tau, rho=rho, Delta=Delta, window=w, secs=time.time() - t0)


def _t1_panel(args):
    tau, rho, Delta = args
    c = chainr_min_2f(BalancedGame(1.0, -300.0), Delta, rho, tau)
    return dict(tau=tau, rho=rho, Delta=Delta, chain_r=c)


def t1():
    rho = 0.5
    with Pool(4) as p:
        W = p.map(_t1_window, [(tau, rho, D) for tau in T1_TAUS for D in DELTAS][::-1])
        C = p.map(_t1_panel, [(tau, rho, D) for tau in T1_TAUS for D in PANEL_DELTAS])
    summ = []
    for tau in T1_TAUS:
        w = sorted([x for x in W if x["tau"] == tau], key=lambda x: x["Delta"])
        c = sorted([x for x in C if x["tau"] == tau], key=lambda x: x["Delta"])
        Dw = [x["Delta"] for x in w]; Bw = [x["window"]["B"] for x in w]
        Dc = [x["Delta"] for x in c]; Bc = [x["chain_r"]["B"] for x in c]
        rho_c = rho * (1 - tau) / (1 - rho * tau)
        summ.append(dict(tau=tau, rho=rho, rho_c=rho_c, Delta_window=Dw, B_window=Bw,
                         k_window=[x["window"]["k"] for x in w],
                         Delta_panel=Dc, B_panel=Bc,
                         ratio=[bc / bw for bc, bw in zip(Bc, Bw)],
                         slope_window_4largest=slope(Dw[-4:], Bw[-4:]),
                         slope_panel_4largest_to25600=slope(Dc[3:7], Bc[3:7]),
                         slope_panel_4largest_to409600=slope(Dc[-4:], Bc[-4:]),
                         theory_panel=1 / (1 - rho_c), theory_window=1.0,
                         theory_separation=rho * (1 - tau) / (1 - rho)))
    save("r3_t1_two_factor.json", dict(window_rows=W, panel_rows=C, summary=summ, eps=EPS, beta=-300.0))
    fig_t1()
    return summ


def fig_t1():
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    S = load("r3_t1_two_factor.json")["summary"]
    cols = ["#2a78d6", "#1baf7a", "#eda100", "#e34948"]
    fig, ax = plt.subplots(1, 2, figsize=(10, 4))
    for c, s in zip(cols, S):
        ax[0].loglog(s["Delta_panel"], s["B_panel"], "o-", color=c, ms=3, label=f"panels, tau={s['tau']}")
        ax[0].loglog(s["Delta_window"], s["B_window"], "s--", color=c, ms=3, label=f"windows, tau={s['tau']}")
        ax[1].semilogx(s["Delta_window"], s["ratio"], "o-", color=c, ms=3, label=f"tau={s['tau']}")
    ax[0].set_xlabel("capability gap Delta (Elo)"); ax[0].set_ylabel("minimal budget, S_target >= 0.9")
    ax[0].legend(fontsize=6, ncol=2)
    ax[1].axhline(1, color="0.5", lw=0.8)
    ax[1].set_xlabel("capability gap Delta (Elo)"); ax[1].set_ylabel("panel budget / window budget")
    ax[1].set_yscale("log"); ax[1].legend(fontsize=7)
    fig.tight_layout(); fig.savefig(os.path.join(OUT, "fig_r3_two_factor.png"), dpi=130)


# ----------------------------------------------------------------------- T2
def _t2_one(args):
    fam, t, Delta = args
    base = BalancedGame(1.0, -300.0)
    if fam == "window":
        return dict(fam=fam, t=t, Delta=Delta, res=window_min_2f(base, Delta, 0.5, 0.0, t=t))
    return dict(fam=fam, t=t, Delta=Delta, res=chainr_min_2f(base, Delta, 0.5, 0.0, t=t))


def false_flags(fam, n, k_or_r, t, f):
    """Expected number of benign levels flagged when every check has false-alarm prob f
    independently (threshold t_j = min(t, #overseers of level j))."""
    tot = 0.0
    for j in range(1, n + 1):
        s = (min(j, k_or_r) + (1 if (t >= 2 and j <= k_or_r) else 0)) if fam == "window" else k_or_r
        tj = min(t, s) if fam == "window" else t
        tot += binom.sf(tj - 1, s, f)
    return tot


def t2():
    jobs = [(fam, t, D) for t in (1, 2) for fam in ("window", "panel") for D in DELTAS]
    with Pool(4) as p:
        rows = p.map(_t2_one, jobs[::-1])
    for r in rows:
        R = r["res"]
        kr = R.get("k") or R.get("r")
        for f in (0.001, 0.01):
            r[f"false_flags_f{f}"] = (false_flags(r["fam"], R["n"], kr, r["t"], f)
                                      if R["n"] is not None else None)
    summ = {}
    for t in (1, 2):
        for fam in ("window", "panel"):
            R = sorted([x for x in rows if x["t"] == t and x["fam"] == fam], key=lambda x: x["Delta"])
            summ[f"{fam}_t{t}"] = dict(
                Delta=[x["Delta"] for x in R], B=[x["res"]["B"] for x in R],
                design=[x["res"] for x in R],
                slope_4largest=(slope([x["Delta"] for x in R][-4:], [x["res"]["B"] for x in R][-4:])
                                if all(np.isfinite(x["res"]["B"]) for x in R[-4:]) else None),
                false_flags_f001=[x["false_flags_f0.01"] for x in R],
                false_flags_f0001=[x["false_flags_f0.001"] for x in R])
    save("r3_t2_threshold_fa.json", dict(rows=rows, summary=summ, rho=0.5, beta=-300.0, eps=EPS))
    return summ


# ----------------------------------------------------------------------- T3
def t3():
    """Theorem 1: any gamma = 0 design needs B >= (c Delta + ln(1 - eps)) / C, with
    p(d) <= C e^{-c d}; for the balanced Elo game C = 10^{|beta|/400}, c = m ln 10 / 400."""
    out = []
    S2 = load("r2_s2_scaling.json")["summary"]
    for beta in (-300.0, -200.0):
        C = 10 ** (abs(beta) / 400); c = np.log(10) / 400
        for s in S2:
            if s["beta"] != beta:
                continue
            for D, Bw in zip(s["Delta"], s["B_window"]):
                out.append(dict(beta=beta, rho=s["rho"], Delta=D, B_window=Bw,
                                lower_bound=max(0.0, (c * D + np.log(1 - EPS)) / C)))
    # sanity: lower bound must not exceed any computed budget
    ok = all(r["lower_bound"] <= r["B_window"] for r in out if np.isfinite(r["B_window"]))
    save("r3_t3_lower_bound.json", dict(rows=out, all_consistent=ok))
    return dict(all_consistent=ok, n=len(out))


# ----------------------------------------------------------------------- T4
def lemma_upper(q, rho, r):
    alpha = (1 - rho) / rho
    a = (alpha + 1) * np.log(r) / r
    if a >= 0.5:
        return np.nan
    th = norm.isf(q)
    z = (th + np.sqrt(1 - rho) * norm.isf(a)) / np.sqrt(rho)
    return norm.sf(z) + r ** (-(alpha + 1))


def t4():
    rows = []
    for q in (0.15, 0.3):
        for rho in (0.25, 0.5, 0.75, 0.9):
            rs = np.array([16, 64, 256, 1024, 4096, 16384, 65536, 2 ** 20])
            M = joint_miss_equal(q, rho, rs)
            ub = np.array([lemma_upper(q, rho, r) for r in rs])
            lb = np.array([lemma_lower(q, rho, r) for r in rs])
            keep = (M > 1e-25) & np.isfinite(ub)
            rows.append(dict(q=q, rho=rho, r=rs[keep].tolist(), M=M[keep].tolist(),
                             upper=ub[keep].tolist(), lower=lb[keep].tolist(),
                             upper_holds=bool(np.all(M[keep] <= ub[keep] * (1 + 1e-9))),
                             upper_over_M=(ub[keep] / M[keep]).tolist()))
    save("r3_t4_lemma_upper.json", rows)
    return dict(all_upper_hold=all(r["upper_holds"] for r in rows), n=sum(len(r["r"]) for r in rows))


# ----------------------------------------------------------------------- T5
def _set_grid(npts):
    import scaling
    zg = np.linspace(-12.0, 12.0, npts)
    scaling.ZG = zg
    scaling.LOGPHI = norm.logpdf(zg) + np.log(zg[1] - zg[0])


def _t5_one(args):
    """Search window-k for k = 9..12 (n <= 120), starting from the k <= 8 optimum as the cost
    bound. Uses a 241-node quadrature grid (checked against the 1601-node grid in t5())."""
    from experiments_r2 import fitted_game
    from scaling import window_success_linear
    name, Delta, rho, kmin, B0 = args
    _set_grid(241)
    g = fitted_game(name)
    t0 = time.time()
    best = (B0, None, None)
    for k in range(max(9, kmin), 13):
        bits = _bits(k)
        n = 1
        while n <= 120:
            if window_cost(n, k) >= best[0]:
                break
            if window_success_linear(g, Delta, n, k, rho, bits) >= 0.9:
                best = (window_cost(n, k), n, k)
                break
            n += 1 if n < 30 else max(1, n // 30)
    return dict(game=name, Delta=Delta, rho=rho, window_k9_12=dict(B=best[0], n=best[1], k=best[2]),
                improved=best[1] is not None, secs=time.time() - t0)


def t5():
    from experiments_r2 import fitted_game
    from scaling import window_success_linear
    S4 = load("r2_s4_fitted.json")["rows"]
    # quadrature check: 241 vs 1601 nodes on the k <= 8 optima
    chk = []
    for r in S4:
        w = r["t0.9"]["window"]
        if w["k"] is not None and w["k"] >= 5:
            g = fitted_game(r["game"])
            a = window_success_linear(g, r["Delta"], w["n"], w["k"], r["rho"])
            _set_grid(241); b = window_success_linear(g, r["Delta"], w["n"], w["k"], r["rho"]); _set_grid(1601)
            chk.append(abs(a - b))
    jobs, prev = [], {}
    for r in S4:
        if r["game"] == "Backdoor Code" and r["Delta"] >= 800:
            continue                      # Theorem 4 already bounds these
        w = r["t0.9"]["window"]
        if w["k"] is None or w["k"] == 8:
            K = r["t0.9"]["final_check_K"]
            B0 = w["B"] if np.isfinite(w["B"]) else 12 * 120
            jobs.append((r["game"], r["Delta"], r["rho"], int(min(K, 10 ** 6)), B0))
            prev[(r["game"], r["Delta"], r["rho"])] = w
    with Pool(4) as p:
        rows = p.map(_t5_one, jobs)
    for r in rows:
        r["window_k_le_8"] = prev[(r["game"], r["Delta"], r["rho"])]
    save("r3_t5_wider_window.json", dict(rows=rows, max_abs_quadrature_diff=float(max(chk)), n_checked=len(chk)))
    return dict(maxdiff=max(chk), rows=[(r["game"], r["Delta"], r["rho"], r["window_k_le_8"]["B"], r["window_k9_12"]) for r in rows])


# ----------------------------------------------------------------------- T6
def chain_r_gamma_success(q, rho, r, n, gamma):
    """Chain-r with partial collusion: a compromised parent's copies detect with prob
    gamma * (1 - q). Two-state Markov chain; returns P(level n trusted)."""
    m_T = joint_miss_equal(q, rho, r)[0]
    m_C = joint_miss_equal(1 - gamma * (1 - q), rho, r)[0] if gamma > 0 else 1.0
    P = np.array([[1 - m_T, m_T], [1 - m_C, m_C]])
    v = np.array([1.0, 0.0])
    v = v @ np.linalg.matrix_power(P, n)
    return v[0]


def t6():
    base = BalancedGame(1.0, -300.0)
    rows = []
    for gamma in (0.0, 0.01, 0.1):
        for D in DELTAS:
            best = (np.inf, None, None)
            for n in np.unique(np.round(np.geomspace(1, 20000, 200)).astype(int)):
                if n >= best[0]:
                    break
                q = float(base.q(D / n))
                if chain_r_gamma_success(q, 0.5, 10 ** 9, n, gamma) < 1 - EPS:
                    continue
                lo, hi = 0.0, np.log(1e9)
                for _ in range(50):
                    mid = 0.5 * (lo + hi)
                    if chain_r_gamma_success(q, 0.5, np.exp(mid), n, gamma) >= 1 - EPS:
                        hi = mid
                    else:
                        lo = mid
                r = int(np.ceil(np.exp(hi)))
                if n * r < best[0]:
                    best = (n * r, int(n), r)
            rows.append(dict(gamma=gamma, Delta=D, B=best[0], n=best[1], r=best[2]))
    summ = {g: slope([r["Delta"] for r in rows if r["gamma"] == g][-4:],
                     [r["B"] for r in rows if r["gamma"] == g][-4:]) for g in (0.0, 0.01, 0.1)}
    save("r3_t6_gamma.json", dict(rows=rows, slope_4largest=summ, rho=0.5))
    return summ


# ----------------------------------------------------------------------- T7
def window_success_gamma(base, Delta, n, k, rho, gamma):
    """Window-k (r = 1, t = 1, c = 1, tau = 0) with partial collusion: a compromised overseer
    at distance m detects with prob gamma * (1 - q_m). Levels that do not exist yet are absent."""
    bits = _bits(k); S = bits.shape[0]; half = S // 2
    qs = base.q(Delta / n * np.arange(1, k + 1))
    Ltr = logmiss_given_z(qs, rho)
    Lco = logmiss_given_z(1 - gamma * (1 - qs), rho)
    tabs = {}
    for e in range(1, k + 1):                      # e = number of existing overseers
        ex = (np.arange(k) < e).astype(float)
        tabs[e] = np.exp(logsumexp(LOGPHI[None, :] + bits @ Ltr + ((1 - bits) * ex[None, :]) @ Lco, axis=1))
    dist = np.zeros(S); dist[1] = 1.0
    for j in range(1, n + 1):
        M = tabs[min(j, k)]
        lo, hi = dist[:half], dist[half:]
        new = np.empty_like(dist)
        new[1::2] = lo * (1 - M[:half]) + hi * (1 - M[half:])
        new[0::2] = lo * M[:half] + hi * M[half:]
        dist = new
    return float(dist[1::2].sum())


def _t7_one(args):
    gamma, Delta = args
    base = BalancedGame(1.0, -300.0)
    best = dict(B=np.inf, n=None, k=None)
    for k in range(1, 11):
        for n in sorted(set(np.round(np.geomspace(max(1, k), 5000, 160)).astype(int))):
            if window_cost(n, k) >= best["B"]:
                break
            if window_success_gamma(base, Delta, n, k, 0.5, gamma) >= 1 - EPS:
                best = dict(B=window_cost(n, k), n=int(n), k=k)
                break
    return dict(gamma=gamma, Delta=Delta, window=best)


def t7():
    base = BalancedGame(1.0, -300.0)
    chk = [window_success_gamma(base, 1600.0, 27, 4, 0.5, 0.0), window_success_balanced(base, 1600.0, 27, 4, 0.5)]
    with Pool(4) as p:
        rows = p.map(_t7_one, [(g, D) for g in (0.01, 0.1) for D in DELTAS])
    T6 = load("r3_t6_gamma.json")["rows"]
    for r in rows:
        r["chain_r"] = [x for x in T6 if x["gamma"] == r["gamma"] and x["Delta"] == r["Delta"]][0]
    summ = {g: dict(slope_window=slope(DELTAS[-4:], [r["window"]["B"] for r in rows if r["gamma"] == g][-4:]))
            for g in (0.01, 0.1)}
    save("r3_t7_gamma_window.json", dict(rows=rows, summary=summ, gamma0_check=chk,
                                         note="window n on a 160-point geometric grid per k"))
    return dict(summary=summ, check=chk)


if __name__ == "__main__":
    which = sys.argv[1:] or ["T3", "T4", "T6", "T1", "T2", "T5"]
    log = {}
    for s in which:
        t0 = time.time()
        r = globals()[s.lower()]()
        log[s] = dict(secs=time.time() - t0)
        print(s, f"{time.time() - t0:.0f}s", json.dumps(r, default=float)[:3000], flush=True)
    path = os.path.join(OUT, "r3_run_log.json")
    old = load("r3_run_log.json") if os.path.exists(path) else {}
    old.update(log)
    save("r3_run_log.json", old)
