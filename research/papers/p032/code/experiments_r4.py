"""Revision-4 experiments (U1-U5). Usage: python3 experiments_r4.py [U1 U2 ...]
Outputs: ../results/r4_*.json, ../results/fig_r4_*.png.

U1  Collusion horizon, per level (the collusion-horizon result; Proposition 4 of the current paper): the least panel size r*(gamma) with which a
    uniform chain-r keeps the stationary probability of a compromised level <= eps, for
    gamma -> 0; local exponents d ln r* / d ln(1/gamma) against x(rho).
U2  Collusion horizon, full budgets: minimal chain-r budgets for gamma in {0, 1e-8, ..., 0.1}
    out to Delta = 409,600 and minimal window budgets for gamma in {1e-6, 1e-4, 1e-3}
    (gamma = 0.01, 0.1 from T7 and gamma = 0 from T1); saturation of the panel/window ratio.
U3  Objective: expected number of compromised intermediate levels and strict success of the
    target-optimal designs of T1 (tau = 0); minimal budgets under strict success.
U4  Copula robustness: decay of the all-miss probability M_r under t copulas.
U5  Generations as a cost: minimal cost (oversight calls + G per generation) of both families.
"""
import json
import os
import sys
import time
from multiprocessing import Pool

import numpy as np
from scipy.special import logsumexp
from scipy.stats import norm, t as tdist, chi2

from scaling import (BalancedGame, joint_miss_equal, logmiss_given_z, _bits, window_cost,
                     window_success_balanced, LOGPHI, ZG)

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
EPS = 0.1
DELTAS = [400, 800, 1600, 3200, 6400, 12800, 25600]
DELTAS_P = DELTAS + [51200, 102400, 204800, 409600]


def save(name, obj):
    with open(os.path.join(OUT, name), "w") as f:
        json.dump(obj, f, indent=1, default=float)


def load(name):
    with open(os.path.join(OUT, name)) as f:
        return json.load(f)


def slope(x, y):
    return float(np.polyfit(np.log(x), np.log(y), 1)[0])


def x_theory(rho):
    """Collusion-horizon exponent (Proposition 4): r*(gamma) = gamma^{-x(rho) + o(1)}."""
    return rho if rho <= 0.5 else 1.0 / (4.0 * (1.0 - rho))


# ------------------------------------------------------------ recovery probability
def log_recover(delta, rho, r):
    """a_r = P(at least one of r compromised copies detects), each detecting with marginal
    probability delta = gamma * p, latent correlation rho (one-factor Gaussian copula).
    Computed in log space so that delta down to 1e-300 is accurate. r may be an array."""
    r = np.atleast_1d(np.asarray(r, float))
    th = norm.ppf(delta)                                   # detect iff latent < th
    a, b = np.sqrt(rho), np.sqrt(1 - rho)
    logh = norm.logcdf((th - a * ZG) / b)                  # log P(detect | z)
    l1mh = np.log1p(-np.exp(np.minimum(logh, -1e-300)))    # log(1 - h)
    inner = -np.expm1(r[:, None] * l1mh[None, :])          # 1 - (1-h)^r
    inner = np.maximum(inner, 1e-320)
    return logsumexp(LOGPHI[None, :] + np.log(inner), axis=1)


def recover_prob(q, gamma, rho, r):
    if gamma <= 0:
        return np.zeros(np.atleast_1d(r).shape)
    return np.exp(log_recover(gamma * (1 - q), rho, r))


def chain_r_gamma_target(q, rho, r, n, gamma):
    """Closed form of the two-state chain (T6): P(level n compromised) with mu = M_r(q),
    a = recovery probability; c_n = mu / (mu + a) * (1 - (1 - mu - a)^n)."""
    mu = joint_miss_equal(q, rho, r)[0]
    a = recover_prob(q, gamma, rho, r)[0]
    s = mu + a
    if s <= 0:
        return 1.0
    cn = mu / s * (-np.expm1(n * np.log1p(-min(s, 1 - 1e-16)))) if s < 1 else mu / s * (1 - (1 - s) ** n)
    return 1.0 - cn


# ----------------------------------------------------------------------- U1
def u1():
    base = BalancedGame(1.0, -300.0)
    d = 150.0
    q = float(base.q(d))
    p = 1 - q
    lam = EPS / (1 - EPS)
    gammas = 10.0 ** -np.arange(1, 25, 1.0)
    out = []
    for rho in (0.25, 0.4, 0.5, 0.6, 0.75):
        rs = []
        for g in gammas:
            delta = g * p
            f = lambda lr: (np.log(joint_miss_equal(q, rho, np.exp(lr))[0])
                            - np.log(lam) - log_recover(delta, rho, np.exp(lr))[0])
            lo, hi = 0.0, np.log(1e60)
            if f(hi) > 0:
                rs.append(np.nan); continue
            for _ in range(80):
                mid = 0.5 * (lo + hi)
                if f(mid) <= 0:
                    hi = mid
                else:
                    lo = mid
            rs.append(float(np.exp(hi)))
        rs = np.array(rs)
        lg = np.log(1 / gammas)
        loc = np.diff(np.log(rs)) / np.diff(lg)
        # a_r exponent check at delta = 1e-20 * p for a few x
        chk = []
        delta = 1e-20 * p
        for x in (0.2, 0.4, 0.6, 0.8, 1.0, 1.2):
            r = delta ** (-x)
            e_num = float(log_recover(delta, rho, r)[0] / np.log(delta))
            e_th = (1 - x) if x <= 1 - rho else ((1 - np.sqrt(x * (1 - rho))) ** 2 / rho if x <= 1 / (1 - rho) else 0.0)
            chk.append(dict(x=x, e_numeric=e_num, e_theory=float(e_th)))
        out.append(dict(rho=rho, x_theory=x_theory(rho), gammas=gammas.tolist(), r_star=rs.tolist(),
                        local_exponent=loc.tolist(),
                        fit_last6=slope(1 / gammas[-7:], rs[-7:]),
                        fit_first4=slope(1 / gammas[:4], rs[:4]),
                        recovery_exponent_check=chk))
    save("r4_u1_horizon_per_level.json", dict(step=d, q=q, eps=EPS, rows=out,
         note="r* is continuous (bisection on log r); condition M_r(q) <= eps/(1-eps) * a_r(gamma p)"))
    return [(o["rho"], o["x_theory"], o["fit_first4"], o["fit_last6"], o["local_exponent"][-1]) for o in out]


# ----------------------------------------------------------------------- U2
def chain_r_gamma_min_budget(base, Delta, rho, gamma, nmax=40000):
    best = (np.inf, None, None)
    for n in np.unique(np.round(np.geomspace(1, nmax, 400)).astype(int)):
        if n >= best[0]:
            break
        q = float(base.q(Delta / n))
        ok = lambda r: chain_r_gamma_target(q, rho, r, n, gamma) >= 1 - EPS
        if not ok(1e12):
            continue
        if ok(1):
            r = 1
        else:
            lo, hi = 0.0, np.log(1e12)
            for _ in range(60):
                mid = 0.5 * (lo + hi)
                if ok(np.exp(mid)):
                    hi = mid
                else:
                    lo = mid
            r = int(np.ceil(np.exp(hi)))
            while r > 1 and ok(r - 1):
                r -= 1
            while not ok(r):
                r += 1
        if n * r < best[0]:
            best = (n * r, int(n), int(r))
    return dict(B=best[0], n=best[1], r=best[2])


def _u2_panel(args):
    gamma, Delta = args
    return dict(gamma=gamma, Delta=Delta, chain_r=chain_r_gamma_min_budget(BalancedGame(1.0, -300.0), Delta, 0.5, gamma))


def _u2_window(args):
    from experiments_r3 import _t7_one
    return _t7_one(args)


def u2():
    gp = [0.0, 1e-8, 1e-6, 1e-4, 1e-3, 1e-2, 1e-1]
    with Pool(4) as pool:
        prow = pool.map(_u2_panel, [(g, D) for g in gp for D in DELTAS_P])
        wrow = pool.map(_u2_window, [(g, D) for g in (1e-6, 1e-4, 1e-3) for D in DELTAS])
    T7 = load("r3_t7_gamma_window.json")["rows"]
    T1 = [s for s in load("r3_t1_two_factor.json")["summary"] if s["tau"] == 0.0][0]
    win = {(r["gamma"], r["Delta"]): r["window"]["B"] for r in wrow}
    for r in T7:
        win[(r["gamma"], r["Delta"])] = r["window"]["B"]
    for D, B in zip(T1["Delta_window"], T1["B_window"]):
        win[(0.0, D)] = B
    pan = {(r["gamma"], r["Delta"]): r["chain_r"]["B"] for r in prow}
    summ = []
    for g in gp:
        Bp = [pan[(g, D)] for D in DELTAS_P]
        row = dict(gamma=g, B_panel=Bp, panel_slope_last4=slope(DELTAS_P[-4:], Bp[-4:]),
                   panel_per_elo_at_409600=Bp[-1] / DELTAS_P[-1],
                   r_at_409600=[r["chain_r"]["r"] for r in prow if r["gamma"] == g and r["Delta"] == 409600][0])
        if all((g, D) in win for D in DELTAS):
            Bw = [win[(g, D)] for D in DELTAS]
            row.update(B_window=Bw, window_slope_last4=slope(DELTAS[-4:], Bw[-4:]),
                       ratio=[pan[(g, D)] / win[(g, D)] for D in DELTAS])
        summ.append(row)
    gpos = [s for s in summ if s["gamma"] > 0]
    sat = slope([1 / s["gamma"] for s in gpos], [s["panel_per_elo_at_409600"] for s in gpos])
    sat_r = slope([1 / s["gamma"] for s in gpos], [s["r_at_409600"] for s in gpos])
    save("r4_u2_horizon_budgets.json", dict(panel_rows=prow, window_rows=wrow, summary=summ,
         saturation_exponent_B_per_elo=sat, saturation_exponent_r=sat_r, x_theory_rho_0_5=0.5, eps=EPS))
    fig_u2(summ)
    return dict(sat=sat, sat_r=sat_r, summ=[(s["gamma"], s["panel_slope_last4"], s.get("window_slope_last4"),
                                              s["panel_per_elo_at_409600"], s.get("ratio", [None])[-1]) for s in summ])


def fig_u2(summ):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    fig, ax = plt.subplots(1, 2, figsize=(10, 4))
    cols = plt.cm.viridis(np.linspace(0, 0.9, len(summ)))
    for s, c in zip(summ, cols):
        lab = "γ = 0" if s["gamma"] == 0 else f"γ = {s['gamma']:.0e}"
        ax[0].loglog(DELTAS_P, np.array(s["B_panel"]) / np.array(DELTAS_P), "o-", color=c, label=lab, ms=3)
        if "ratio" in s:
            ax[1].loglog(DELTAS, s["ratio"], "o-", color=c, label=lab, ms=3)
    ax[0].set_xlabel("gap Δ (Elo)"); ax[0].set_ylabel("panel budget per Elo, B/Δ")
    ax[1].set_xlabel("gap Δ (Elo)"); ax[1].set_ylabel("panel / window budget")
    ax[1].axhline(1, color="grey", lw=0.8)
    ax[0].legend(fontsize=7); ax[1].legend(fontsize=7)
    fig.suptitle("Collusion horizon: ρ = ρ_s = 0.5, τ = 0, balanced game β = −300, target success 0.9", fontsize=9)
    fig.tight_layout()
    fig.savefig(os.path.join(OUT, "fig_r4_horizon.png"), dpi=130)


# ----------------------------------------------------------------------- U3
def window_marginals(base, Delta, n, k, rho):
    """Window-k (gamma = 0, t = 1): per-level P(compromised) and strict success."""
    bits = _bits(k); S = bits.shape[0]
    qs = base.q(Delta / n * np.arange(1, k + 1))
    L = logmiss_given_z(qs, rho)
    miss = np.exp(logsumexp(LOGPHI[None, :] + bits @ L, axis=1))
    states = np.arange(S); mask = S - 1
    toT = ((states << 1) | 1) & mask; toC = (states << 1) & mask
    dist = np.zeros(S); dist[1] = 1.0
    pc = []
    allT = 1.0
    full = S - 1
    for j in range(1, n + 1):
        # strict: on the all-trusted path, the window is the j most recent levels (all T)
        st = (1 << min(j, k)) - 1
        allT *= 1 - miss[st]
        dist = (np.bincount(toT, dist * (1 - miss), minlength=S) + np.bincount(toC, dist * miss, minlength=S))
        pc.append(dist[states & 1 == 0].sum())
    return np.array(pc), allT


def strict_window_min(base, Delta, rho, kmax=3000):
    """Minimal window budget for strict success >= 1 - eps. On the all-trusted path level j is
    overseen by min(j, k) trusted generations at distances d, ..., min(j,k) d, so
    S_strict = prod_j (1 - J_{min(j,k)}), J_m = joint miss of those m overseers."""
    best = dict(B=np.inf, n=None, k=None)
    for n in np.unique(np.round(np.geomspace(1, 200000, 300)).astype(int)):
        if n >= best["B"]:
            break
        km = min(kmax, n)
        qs = base.q(Delta / n * np.arange(1, km + 1))
        L = np.cumsum(logmiss_given_z(qs, rho), axis=0)               # (km, Z)
        J = np.exp(logsumexp(LOGPHI[None, :] + L, axis=1))             # J_m, m = 1..km
        lJ = np.log1p(-np.minimum(J, 1 - 1e-300))
        cum = np.concatenate([[0.0], np.cumsum(lJ)])                  # sum_{m<=k} log(1-J_m)
        ks = np.arange(1, km + 1)
        logS = cum[ks - 1] + (n - ks + 1) * lJ                        # levels 1..k-1 then n-k+1 at k
        okk = np.nonzero(logS >= np.log(1 - EPS))[0]
        if len(okk) == 0:
            continue
        k = int(ks[okk[0]])
        B = window_cost(n, k)
        if B < best["B"]:
            best = dict(B=B, n=int(n), k=k)
    return best


def _u3_one(Delta):
    from scaling import chain_r_min_budget
    base = BalancedGame(1.0, -300.0)
    T1 = load("r3_t1_two_factor.json")
    w = [r for r in T1["window_rows"] if r["tau"] == 0.0 and r["Delta"] == Delta][0]["window"]
    pnl = [r for r in T1["panel_rows"] if r["tau"] == 0.0 and r["Delta"] == Delta][0]["chain_r"]
    pc, allT = window_marginals(base, Delta, w["n"], w["k"], 0.5)
    mu = joint_miss_equal(float(base.q(Delta / pnl["n"])), 0.5, pnl["r"])[0]
    j = np.arange(1, pnl["n"] + 1)
    pc_p = 1 - (1 - mu) ** j
    sw = strict_window_min(base, Delta, 0.5)
    sp = chain_r_min_budget(base, Delta, 0.5, EPS)       # chain-r, gamma = 0: strict = target
    return dict(Delta=Delta,
                target_opt_window=dict(design=w, E_compromised_intermediate=float(pc[:-1].sum()),
                                       max_level_compromise=float(pc.max()), strict_success=float(allT),
                                       target_success=float(1 - pc[-1])),
                target_opt_panel=dict(design=pnl, E_compromised_intermediate=float(pc_p[:-1].sum()),
                                      strict_success=float((1 - mu) ** pnl["n"]), target_success=float((1 - mu) ** pnl["n"])),
                strict_min_window=sw, strict_min_panel=sp)


def u3():
    with Pool(4) as pool:
        rows = pool.map(_u3_one, DELTAS)
    sw = [r["strict_min_window"]["B"] for r in rows]
    sp = [r["strict_min_panel"]["B"] for r in rows]
    summ = dict(strict_window_B=sw, strict_panel_B=sp,
                strict_window_slope_last4=slope(DELTAS[-4:], sw[-4:]) if np.all(np.isfinite(sw[-4:])) else None,
                strict_panel_slope_last4=slope(DELTAS[-4:], sp[-4:]),
                E_comp_window=[r["target_opt_window"]["E_compromised_intermediate"] for r in rows],
                n_window=[r["target_opt_window"]["design"]["n"] for r in rows],
                strict_of_window_opt=[r["target_opt_window"]["strict_success"] for r in rows])
    save("r4_u3_objective.json", dict(rows=rows, summary=summ, rho=0.5, tau=0.0, eps=EPS))
    return summ


# ----------------------------------------------------------------------- U4
def u4():
    q, rho = 0.24, 0.5
    rs = 2.0 ** np.arange(1, 21)
    out = dict(q=q, rho=rho, r=rs.tolist(), rows=[])
    # Gaussian
    M = joint_miss_equal(q, rho, rs)
    out["rows"].append(dict(copula="gaussian", M=M.tolist(),
                            local_exponent=(-np.diff(np.log(M)) / np.diff(np.log(rs))).tolist()))
    # t copulas with nu dof, same latent correlation rho: miss iff sqrt(rho)Z + sqrt(1-rho)e >= theta_t sqrt(S/nu)
    u = (np.arange(800) + 0.5) / 800
    for nu in (3, 10, 30):
        th = tdist.isf(q, nu)
        s = chi2.ppf(u, nu)
        a, b = np.sqrt(rho), np.sqrt(1 - rho)
        Lg = norm.logsf((th * np.sqrt(s / nu)[:, None] - a * ZG[None, :]) / b)   # (S, Z)
        Mt = []
        for r in rs:
            Mt.append(np.exp(logsumexp(LOGPHI[None, :] + r * Lg, axis=1)).mean())
        Mt = np.array(Mt)
        chk = np.exp(logsumexp(LOGPHI[None, :] + Lg, axis=1)).mean()        # should equal q
        out["rows"].append(dict(copula=f"t{nu}", M=Mt.tolist(), marginal_check=float(chk),
                                local_exponent=(-np.diff(np.log(Mt)) / np.diff(np.log(rs))).tolist()))
    save("r4_u4_copula.json", out)
    return [(r["copula"], r["local_exponent"][-1], r["M"][-1]) for r in out["rows"]]


# ----------------------------------------------------------------------- U5
def _u5_one(Delta):
    base = BalancedGame(1.0, -300.0)
    perk = {}
    for k in range(1, 11):
        bits = _bits(k)
        ok = lambda n: window_success_balanced(base, Delta, n, k, 0.5, bits) >= 1 - EPS
        n, lo = max(1, k), 0
        while n <= 20000 and not ok(n):
            lo, n = n, 2 * n
        if n > 20000:
            continue
        hi = n
        while hi - lo > 1:
            mid = (lo + hi) // 2
            if ok(mid):
                hi = mid
            else:
                lo = mid
        perk[k] = hi
    pan = {}
    for n in np.unique(np.round(np.geomspace(1, 20000, 300)).astype(int)):
        q = float(base.q(Delta / n))
        target = -np.expm1(np.log1p(-EPS) / n)
        if joint_miss_equal(q, 0.5, 1e12)[0] > target:
            continue
        lo, hi = 0.0, np.log(1e12)
        for _ in range(60):
            mid = 0.5 * (lo + hi)
            if joint_miss_equal(q, 0.5, np.exp(mid))[0] <= target:
                hi = mid
            else:
                lo = mid
        pan[int(n)] = int(np.ceil(np.exp(hi)))
    res = {}
    for G in (0, 10, 100, 1000):
        wb = min((window_cost(n, k) + G * n, k, n) for k, n in perk.items())
        pb = min((n * r + G * n, n, r) for n, r in pan.items())
        res[G] = dict(window=dict(cost=wb[0], k=wb[1], n=wb[2]), panel=dict(cost=pb[0], n=pb[1], r=pb[2]),
                      ratio=pb[0] / wb[0])
    return dict(Delta=Delta, by_G=res, window_n_per_k=perk)


def u5():
    with Pool(4) as pool:
        rows = pool.map(_u5_one, [1600, 6400, 25600])
    save("r4_u5_generation_cost.json", dict(rows=rows, rho=0.5, tau=0.0, eps=EPS,
         note="cost = oversight calls + G * (number of generations n)"))
    return [(r["Delta"], {G: round(v["ratio"], 2) for G, v in r["by_G"].items()}) for r in rows]


# ----------------------------------------------------------------------- U3b
def window_cond_compromised(base, Delta, n, k, rho):
    """E[# compromised intermediate levels | target trusted] for window-k (gamma = 0, t = 1),
    by a forward pass (state distribution) and a backward pass (P(target T | state))."""
    bits = _bits(k); S = bits.shape[0]
    qs = base.q(Delta / n * np.arange(1, k + 1))
    L = logmiss_given_z(qs, rho)
    miss = np.exp(logsumexp(LOGPHI[None, :] + bits @ L, axis=1))
    states = np.arange(S); mask = S - 1
    toT = ((states << 1) | 1) & mask; toC = (states << 1) & mask
    V = [None] * (n + 1)
    V[n] = (states & 1).astype(float)
    for j in range(n - 1, 0, -1):
        V[j] = (1 - miss) * V[j + 1][toT] + miss * V[j + 1][toC]
    dist = np.zeros(S); dist[1] = 1.0
    joint = 0.0
    for j in range(1, n + 1):
        dist = (np.bincount(toT, dist * (1 - miss), minlength=S) + np.bincount(toC, dist * miss, minlength=S))
        if j < n:
            joint += float((dist * V[j] * ((states & 1) == 0)).sum())
    pT = float(dist[states & 1 == 1].sum())
    return joint / pT, pT


def u3b():
    base = BalancedGame(1.0, -300.0)
    T1 = load("r3_t1_two_factor.json")
    rows = []
    for D in DELTAS:
        w = [r for r in T1["window_rows"] if r["tau"] == 0.0 and r["Delta"] == D][0]["window"]
        e, pT = window_cond_compromised(base, D, w["n"], w["k"], 0.5)
        rows.append(dict(Delta=D, n=w["n"], k=w["k"], E_comp_given_target_T=e, frac=e / (w["n"] - 1), target=pT))
    save("r4_u3b_conditional.json", dict(rows=rows, rho=0.5, tau=0.0,
         note="chain-r with gamma = 0 has zero compromised levels given target trusted (compromise is absorbing)"))
    return [(r["Delta"], r["n"], round(r["E_comp_given_target_T"], 2), round(r["frac"], 3)) for r in rows]


# ----------------------------------------------------------------------- U6
def u6():
    """Degenerate gamma > 0 design: leave every intermediate level unchecked (compromised) and
    certify the target with s copies of the level just below it (distance -> 0). Minimal s with
    P(all s compromised copies miss) <= eps; independent of Delta."""
    base = BalancedGame(1.0, -300.0)
    p = 1 - float(base.q(1e-9))
    rows = []
    for g in (0.1, 0.01, 0.001):
        lo, hi = 0.0, np.log(1e40)
        for _ in range(100):
            m = 0.5 * (lo + hi)
            if 1 - np.exp(log_recover(g * p, 0.5, np.exp(m))[0]) <= EPS:
                hi = m
            else:
                lo = m
        rows.append(dict(gamma=g, s=float(np.exp(hi))))
    save("r4_u6_degenerate.json", dict(rows=rows, rho=0.5, p=p, eps=EPS))
    return rows


if __name__ == "__main__":
    which = sys.argv[1:] or ["U1", "U4", "U3", "U3b", "U5", "U6", "U2"]
    log = {}
    for s in which:
        t0 = time.time()
        r = globals()[s.lower()]()
        log[s] = dict(secs=time.time() - t0)
        print(s, f"{time.time() - t0:.0f}s", json.dumps(r, default=float)[:4000], flush=True)
    path = os.path.join(OUT, "r4_run_log.json")
    old = load("r4_run_log.json") if os.path.exists(path) else {}
    old.update(log)
    save("r4_run_log.json", old)


