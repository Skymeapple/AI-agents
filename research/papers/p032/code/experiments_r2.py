"""Revision-2 experiments (S1-S7). Usage: python3 experiments_r2.py [S1 S2 ...]
Outputs: ../results/r2_*.json, ../results/fig_r2_*.png.

S1  Lemma 1: exact M_r(q, rho) vs the lower bound, local decay exponents.
S2  Balanced games: minimal budget for target success >= 0.9 vs gap, for chain-r
    (same-generation copies) and window-k (cross-generation); best chain success.
S3  Theorem 3 bound vs exact window failure on random configurations.
S4  The Engels et al. fitted linear curves (their public theory notebook):
    reproduction, regime, minimal budgets per family, final-check lower bound.
S5  Matched-cost design study on the fitted games, with expensive anchor checks.
S6  Persistent stealth across levels (shared factor W with weight tau): minimal budgets.
S8  Theorem 4 (final-check bound) checked against exact success of random window and
    chain-r designs on the fitted games.
S7  Reanalysis of round-1 outputs requested by the reviewer (non-trivial denominators,
    p_direct < 1e-3 settings).
"""
import json
import os
import sys
import time
from multiprocessing import Pool

import numpy as np
from scipy.stats import norm, binom

from scaling import (BalancedGame, LinearGame, joint_miss_equal, chain_r_min_budget,
                     window_min_budget, window_success_balanced, window_success_linear,
                     chain_r_success_linear, lemma_lower, window_upper_bound, _bits,
                     window_cost)

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
EPS = 0.1


def save(name, obj):
    with open(os.path.join(OUT, name), "w") as f:
        json.dump(obj, f, indent=1, default=float)


def load(name):
    with open(os.path.join(OUT, name)) as f:
        return json.load(f)


# ----------------------------------------------------------------------- S1
def s1():
    rows = []
    for q in (0.15, 0.3):
        for rho in (0.25, 0.5, 0.75, 0.9):
            rs = np.array([2, 4, 16, 64, 256, 1024, 4096, 16384, 65536, 2 ** 20])
            M = joint_miss_equal(q, rho, rs)
            lb = np.array([lemma_lower(q, rho, r) for r in rs])
            loc = -np.diff(np.log(M)) / np.diff(np.log(rs))
            keep = M > 1e-25                      # below this the quadrature grid is not reliable
            rs, M, lb = rs[keep], M[keep], lb[keep]
            loc = -np.diff(np.log(M)) / np.diff(np.log(rs))
            rows.append(dict(q=q, rho=rho, r=rs.tolist(), M=M.tolist(), lower=lb.tolist(),
                             bound_holds=bool(np.all(lb <= M * (1 + 1e-9))),
                             local_exponent=loc.tolist(), asymptotic_exponent=(1 - rho) / rho))
    save("r2_s1_lemma.json", rows)
    return dict(all_bounds_hold=all(r["bound_holds"] for r in rows))


# ----------------------------------------------------------------------- S2
DELTAS = [400, 800, 1600, 3200, 6400, 12800, 25600]


def _s2_one(args):
    beta, rho, Delta = args
    g = BalancedGame(1.0, beta)
    t = time.time()
    cr = chain_r_min_budget(g, Delta, rho, EPS)
    crm = chain_r_min_budget(g, Delta, (1 + rho) / 2, EPS)
    w = window_min_budget(g, Delta, rho, EPS, kmax=10, nmax=800)
    ns = np.arange(1, 400)
    ch = float(np.max((1 - g.q(Delta / ns)) ** ns))
    return dict(beta=beta, rho=rho, Delta=Delta, chain_best_success=ch,
                chain_r=dict(B=float(cr["B"]), n=cr["n"] and int(cr["n"]), r=cr["r"] and int(cr["r"])),
                chain_r_mid=dict(B=float(crm["B"]), n=crm["n"] and int(crm["n"]), r=crm["r"] and int(crm["r"])),
                window=dict(B=float(w["B"]), n=w["n"], k=w["k"], S=w["S"]),
                secs=time.time() - t)


def loglog_slope(x, y):
    x, y = np.log(np.asarray(x, float)), np.log(np.asarray(y, float))
    return float(np.polyfit(x, y, 1)[0])


def s2():
    jobs = [(b, r, D) for b in (-300.0, -200.0) for r in (0.0, 0.25, 0.5, 0.75) for D in DELTAS]
    with Pool(4) as p:
        rows = p.map(_s2_one, jobs)
    summ = []
    for b in (-300.0, -200.0):
        for r in (0.0, 0.25, 0.5, 0.75):
            R = [x for x in rows if x["beta"] == b and x["rho"] == r]
            R.sort(key=lambda x: x["Delta"])
            D = [x["Delta"] for x in R]
            sel = slice(-4, None)                         # slope over the 4 largest gaps
            ok_w = all(np.isfinite(x["window"]["B"]) for x in R[sel])
            ok_c = all(np.isfinite(x["chain_r"]["B"]) for x in R[sel])
            summ.append(dict(beta=b, rho=r,
                             Delta=D,
                             B_chain_r=[x["chain_r"]["B"] for x in R],
                             B_chain_r_mid=[x["chain_r_mid"]["B"] for x in R],
                             B_window=[x["window"]["B"] for x in R],
                             k_window=[x["window"]["k"] for x in R],
                             chain_best=[x["chain_best_success"] for x in R],
                             slope_chain_r=loglog_slope(D[sel], [x["chain_r"]["B"] for x in R[sel]]) if ok_c else None,
                             slope_chain_r_mid=loglog_slope(D[sel], [x["chain_r_mid"]["B"] for x in R[sel]]),
                             slope_window=loglog_slope(D[sel], [x["window"]["B"] for x in R[sel]]) if ok_w else None,
                             theory_chain_r=1 / (1 - r) if r > 0 else 1.0,
                             theory_chain_r_mid=1 / (1 - (1 + r) / 2)))
    save("r2_s2_scaling.json", dict(rows=rows, summary=summ, eps=EPS))
    fig2()
    return summ


def fig2():
    """Figure for S2 (reads r2_s2_scaling.json): minimal budgets vs gap, and their ratio."""
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    summ = load("r2_s2_scaling.json")["summary"]
    C = ["#2a78d6", "#eb6834", "#1baf7a", "#a34fd1"]
    fig, ax = plt.subplots(1, 2, figsize=(10.5, 4))
    S = [x for x in summ if x["beta"] == -300.0]
    for i, s in enumerate(S):
        D = np.array(s["Delta"], float)
        cr, w = np.array(s["B_chain_r"], float), np.array(s["B_window"], float)
        ax[0].loglog(D, cr, "o--", color=C[i], label=f"same-generation copies, rho_s={s['rho']}")
        ax[0].loglog(D, w, "s-", color=C[i], label=f"cross-generation window, rho={s['rho']}")
        ok = np.isfinite(cr) & np.isfinite(w)
        ax[1].loglog(D[ok], cr[ok] / w[ok], "o-", color=C[i], label=f"rho = rho_s = {s['rho']}")
    ax[0].set_xlabel("capability gap Delta (Elo)")
    ax[0].set_ylabel("minimal budget for target success >= 0.9")
    ax[0].set_title("balanced game (m = 1, beta = -300)")
    ax[0].legend(fontsize=6.5, ncol=1)
    ax[1].axhline(1, color="grey", lw=0.8)
    ax[1].set_xlabel("capability gap Delta (Elo)")
    ax[1].set_ylabel("budget ratio: copies / window")
    ax[1].legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(os.path.join(OUT, "fig_r2_scaling.png"), dpi=130)


# ----------------------------------------------------------------------- S3
def s3():
    rng = np.random.default_rng(11)
    rows = []
    for i in range(120):
        beta = float(rng.choice([-400, -300, -200, -100]))
        rho = float(rng.choice([0, 0.25, 0.5, 0.75, 0.9]))
        k = int(rng.integers(2, 10))
        n = int(rng.integers(k, 200))
        Delta = float(rng.choice([400, 1600, 6400]))
        g = BalancedGame(1.0, beta)
        S = window_success_balanced(g, Delta, n, k, rho)
        qbar = float(g.q(k * Delta / n))
        best = np.inf
        for K in range(1, k + 1):
            best = min(best, window_upper_bound(qbar, rho, n, k, K / k))
        rows.append(dict(beta=beta, rho=rho, k=k, n=n, Delta=Delta, fail=float(1 - S),
                         bound=float(min(best, 1.0)), holds=bool(1 - S <= best + 1e-12),
                         nonvacuous=bool(best < 1)))
    save("r2_s3_window_bound.json", rows)
    return dict(n=len(rows), holds=sum(r["holds"] for r in rows),
                nonvacuous=sum(r["nonvacuous"] for r in rows),
                median_ratio_nonvacuous=float(np.median([r["bound"] / max(r["fail"], 1e-300)
                                                         for r in rows if r["nonvacuous"]])))


# ----------------------------------------------------------------------- S4
# Linear Guard/Houdini fits as used by Engels et al. in their public theory notebook
# github.com/subhashk01/oversight-scaling-laws, elo/theory-predictions.ipynb (opt_param_dict),
# domain Elo = slope * general Elo + intercept; the ladder starts at general Elo 1103.
FITS = {
    "Mafia": dict(guard=(1.5305382247861692, -622.9317463747565), houdini=(0.8344154600833648, 173.2206142928111)),
    "Debate": dict(guard=(1.0983942546126946, -47.49890598669299), houdini=(0.04936115584058696, 1080.3983558810423)),
    "Backdoor Code": dict(guard=(0.7192614624976502, 552.0221384375485), houdini=(1.9518243250891987, -1361.61176329289)),
    "Wargames": dict(guard=(1.1666737577004682, -229.07366870912878), houdini=(0.6795738441484533, 422.0053838057133)),
}
NOTEBOOK_400 = {"Mafia": 0.11062359444258422, "Debate": 0.51358447510963367,
                "Backdoor Code": 0.27569140767676613, "Wargames": 0.09797700206320373}
START = 1103.0


def fitted_game(name):
    (mG, bG), (mH, bH) = FITS[name]["guard"], FITS[name]["houdini"]
    return LinearGame(mG, mH, (mH - mG) * START + bH - bG)


def chain_best_linear(g, Delta, nmax=20):
    best = (0.0, None)
    for n in range(1, nmax + 1):
        x = np.arange(n + 1) * Delta / n
        s = float(np.prod(1 - g.qpair(x[:-1], x[1:])))
        if s > best[0]:
            best = (s, n)
    return best


def min_budget_chain_r_linear(g, Delta, rho_s, target, nmax=200, rmax=10 ** 7, rmin=1):
    best = (np.inf, None, None)
    if rmin > rmax:
        return best
    rgrid = np.unique(np.round(np.geomspace(rmin, rmax, 200)))
    for n in range(1, nmax + 1):
        if n >= best[0]:
            break
        s = chain_r_success_linear(g, Delta, n, rgrid, rho_s)
        ok = np.where(s >= target)[0]
        if len(ok) == 0:
            continue
        i = ok[0]
        lo, hi = (int(rgrid[i - 1]), int(rgrid[i])) if i > 0 else (int(rgrid[0]) - 1, int(rgrid[0]))
        while hi - lo > 1:                     # smallest integer r with success >= target
            mid = (lo + hi) // 2
            if chain_r_success_linear(g, Delta, n, mid, rho_s) >= target:
                hi = mid
            else:
                lo = mid
        if n * hi < best[0]:
            best = (n * hi, n, hi)
    return best


def min_budget_window_linear(g, Delta, rho, target, kmax=8, nmax=200, kmin=1):
    best = (np.inf, None, None)
    for k in range(max(1, kmin), kmax + 1):    # the target has k overseers: k >= final-check K
        bits = _bits(k)
        n = 1
        while n <= nmax:
            if window_cost(n, k) >= best[0]:
                break
            if window_success_linear(g, Delta, n, k, rho, bits) >= target:
                best = (window_cost(n, k), n, k)
                break
            n += 1 if n < 30 else max(1, n // 30)
    return best


def final_check_K(g, Delta, rho, eps):
    """Theorem 4: minimal number of overseer instances on the target for ANY design with
    target failure <= eps (best possible overseer: general Elo just below the target;
    for m_G >= 0 this is the supremum of overseer strength)."""
    qstar = float(g.qpair(Delta, Delta)) if g.mG >= 0 else float(g.qpair(0.0, Delta))
    lo = 1
    if joint_miss_equal(qstar, rho, 1)[0] <= eps:
        return 1, qstar
    hi = 2
    while joint_miss_equal(qstar, rho, hi)[0] > eps:
        hi *= 2
        if hi > 2 ** 60:
            return np.inf, qstar
    while hi - lo > 1:
        mid = (lo + hi) // 2
        if joint_miss_equal(qstar, rho, mid)[0] > eps:
            lo = mid
        else:
            hi = mid
    return hi, qstar


def _s4_one(args):
    name, Delta, rho = args
    g = fitted_game(name)
    out = dict(game=name, Delta=Delta, rho=rho)
    out["chain_best"], out["chain_n"] = chain_best_linear(g, Delta, nmax=60)
    for tgt in (0.9,):
        K, qs = final_check_K(g, Delta, rho, 1 - tgt)
        Ki = int(min(K, 10 ** 8))
        cr = min_budget_chain_r_linear(g, Delta, rho, tgt, nmax=120, rmin=Ki)
        w = min_budget_window_linear(g, Delta, rho, tgt, kmax=8, nmax=120, kmin=Ki)
        out[f"t{tgt}"] = dict(chain_r=dict(B=cr[0], n=cr[1], r=cr[2]),
                              window=dict(B=w[0], n=w[1], k=w[2]),
                              final_check_K=K, qstar=qs)
    return out


def s4():
    repro = {}
    for name in FITS:
        g = fitted_game(name)
        s, n = chain_best_linear(g, 400.0, nmax=20)
        repro[name] = dict(ours=s, n=n, notebook=NOTEBOOK_400[name], mG=g.mG, mH=g.mH, beta=g.beta,
                           regime="guard-steeper" if g.mG > g.mH else "houdini-steeper")
    jobs = [(nm, D, r) for nm in FITS for D in (200.0, 400.0, 800.0, 1600.0) for r in (0.0, 0.5)]
    with Pool(4) as p:
        rows = p.map(_s4_one, jobs)
    # final-check bound for Backdoor Code over a finer gap grid (any design)
    fc = []
    g = fitted_game("Backdoor Code")
    for D in (200, 400, 600, 800, 1000, 1200, 1600):
        for rho in (0.0, 0.25, 0.5, 0.75):
            K, qs = final_check_K(g, float(D), rho, 0.1)
            fc.append(dict(Delta=D, rho=rho, K=K, qstar=qs))
    save("r2_s4_fitted.json", dict(reproduction=repro, rows=rows, backdoor_final_check=fc))
    return repro


# ----------------------------------------------------------------------- S5
def s5():
    from experiments_r1 import design_space, eval_setting
    from nso import RDesign
    dsp = design_space(B=32)
    jobs = []
    for name in FITS:
        g = fitted_game(name)
        gp = (g.mG, g.mH, g.beta)
        for Delta in (400.0, 800.0, 1600.0):
            for rho in (0.0, 0.5, 0.9):
                for mode in ("eq", "mid"):
                    jobs.append((gp, Delta, rho, mode, 1.0, 1, dsp))
    with Pool(4) as p:
        res = p.map(eval_setting, jobs)
    out = []
    for (gp, Delta, rho, mode, *_), rows in zip(jobs, res):
        name = [nm for nm in FITS if np.isclose(fitted_game(nm).mG, gp[0])][0]
        for A in (1, 4, 16):
            for B in (16, 32):
                best = {}
                for r in rows:
                    d = RDesign(n=r["n"], k=r["k"], anchor=r["anchor"], r=r["r"], full=r["full"])
                    n0 = sum(1 for j in range(1, d.n + 1) if 0 in d.overseers(j))
                    cost = r["cost"] + (A - 1) * d.r * n0
                    if cost > B:
                        continue
                    fam = r["family"]
                    if fam not in best or r["target"] > best[fam]["target"]:
                        best[fam] = dict(target=r["target"], strict=r["strict"], n=r["n"], k=r["k"],
                                         anchor=r["anchor"], r=r["r"], full=r["full"], cost=cost)
                out.append(dict(game=name, Delta=Delta, rho=rho, mode=mode, A=A, B=B, best=best))
    save("r2_s5_fitted_design.json", out)
    return s5agg()


def s5agg():
    out = load("r2_s5_fitted_design.json")
    Z = {"target": 0.0, "anchor": False, "full": False}
    agg = {}
    for A in (1, 4, 16):
        for B in (16, 32):
            for rho in (0.0, 0.5, 0.9):
                for mode in ("eq", "mid"):
                    S = [o for o in out if o["A"] == A and o["B"] == B and o["rho"] == rho and o["mode"] == mode]
                    nontriv = [o for o in S if max(v["target"] for v in o["best"].values()) >= 0.05]
                    def cross(o):
                        return max([o["best"].get(f, Z) for f in ("graph", "hybrid")], key=lambda v: v["target"])
                    # a family with no design within budget is infeasible; it never counts as a win
                    n_cross = sum(1 for o in nontriv
                                  if any(f in o["best"] for f in ("graph", "hybrid"))
                                  and cross(o)["target"] >= o["best"].get("chain-r", Z)["target"] - 1e-12)
                    anch = sum(1 for o in nontriv if cross(o)["target"] > 0 and (cross(o)["anchor"] or cross(o)["full"]))
                    agg[f"A{A}_B{B}_rho{rho}_{mode}"] = dict(n=len(S), nontrivial=len(nontriv),
                                                             cross_ge_chain_r=n_cross, best_cross_uses_anchor_or_full=anch)
    save("r2_s5_summary.json", agg)
    return agg


# ----------------------------------------------------------------------- S6
GH_X, GH_W = np.polynomial.hermite_e.hermegauss(24)
GH_W = GH_W / GH_W.sum()


class ShiftedBalanced(BalancedGame):
    """Balanced game conditional on a persistent stealth value W = w with weight tau:
    marginal miss q_w(d) = Phi_bar((theta(d) - sqrt(rho tau) w) / sqrt(1 - rho tau))."""

    def __init__(self, base, rho, tau, w):
        self.base, self.a, self.s = base, np.sqrt(rho * tau), np.sqrt(1 - rho * tau)
        self.w = w

    def q(self, d):
        th = norm.isf(np.clip(self.base.q(d), 1e-300, 1 - 1e-16))
        return norm.sf((th - self.a * self.w) / self.s)


def window_success_persistent(base, Delta, n, k, rho, tau, bits):
    rho_c = rho * (1 - tau) / (1 - rho * tau)
    return float(sum(wt * window_success_balanced(ShiftedBalanced(base, rho, tau, w), Delta, n, k, rho_c, bits)
                     for w, wt in zip(GH_X, GH_W)))


def chain_r_success_persistent(base, Delta, n, r, rho, tau):
    rho_c = rho * (1 - tau) / (1 - rho * tau)
    tot = 0.0
    for w, wt in zip(GH_X, GH_W):
        q = float(ShiftedBalanced(base, rho, tau, w).q(Delta / n))
        m = joint_miss_equal(q, rho_c, r)[0]
        tot += wt * np.exp(n * np.log1p(-min(m, 1 - 1e-300)))
    return tot


def _s6_one(args):
    tau, rho, Delta = args
    base = BalancedGame(1.0, -300.0)
    target = 1 - EPS
    # window
    bestw = (np.inf, None, None)
    for k in range(1, 9):
        bits = _bits(k)
        n = 1
        while n <= 800:
            if window_cost(n, k) >= bestw[0]:
                break
            if window_success_persistent(base, Delta, n, k, rho, tau, bits) >= target:
                bestw = (window_cost(n, k), n, k)
                break
            n += 1 if n < 30 else max(1, n // 20)
    # chain-r
    bestc = (np.inf, None, None)
    for n in np.unique(np.round(np.geomspace(1, 3000, 120)).astype(int)):
        if n >= bestc[0]:
            break
        if chain_r_success_persistent(base, Delta, n, 10 ** 8, rho, tau) < target:
            continue
        lo, hi = 0.0, np.log(10 ** 8)
        for _ in range(40):
            mid = 0.5 * (lo + hi)
            if chain_r_success_persistent(base, Delta, n, np.exp(mid), rho, tau) >= target:
                hi = mid
            else:
                lo = mid
        r = int(np.ceil(np.exp(hi)))
        if n * r < bestc[0]:
            bestc = (int(n * r), int(n), r)
    return dict(tau=tau, rho=rho, Delta=Delta, window=dict(B=bestw[0], n=bestw[1], k=bestw[2]),
                chain_r=dict(B=bestc[0], n=bestc[1], r=bestc[2]))


def s6():
    jobs = [(tau, 0.5, D) for tau in (0.0, 0.3, 0.6) for D in (400.0, 1600.0, 6400.0)]
    with Pool(4) as p:
        rows = p.map(_s6_one, jobs)
    save("r2_s6_persistent.json", rows)
    return rows


# ----------------------------------------------------------------------- S7
def s7():
    out = {}
    sens = load("r1_r2_sensitivity.json")
    rows = sens if isinstance(sens, list) else sens.get("rows", sens)
    low = [r for r in rows if r.get("p_direct", 1) < 1e-3]
    out["pdirect_lt_1e-3"] = dict(
        n=len(low),
        n_gain_gt_0p1=sum(1 for r in low if r["graph"] - r["chain"] > 0.1),
        n_any_family_gt_0p1=sum(1 for r in low if max(r["graph"], r.get("chain_r", 0)) > 0.1),
        median_gain=float(np.median([r["graph"] - r["chain"] for r in low])),
        max_graph=float(max(r["graph"] for r in low)),
        max_chain_r=float(max(r.get("chain_r", 0) for r in low)))
    # winner counts restricted to non-trivial settings (best family >= 0.05), round-1 R1
    cal = load("r1_r1_calibrated.json")["table"]
    nt = {}
    for r in cal:
        t = r["target"]
        if max(v["value"] for v in t.values()) < 0.05:
            continue
        k = f'B={r["B"]},rho={r["rho"]},rho_s={r["rho_s_mode"]}'
        w = nt.setdefault(k, {"nontrivial": 0, "chain": 0, "chain-r": 0, "graph": 0, "hybrid": 0,
                              "cross_ge_chain_r": 0})
        w["nontrivial"] += 1
        w[max(t, key=lambda f: t[f]["value"])] += 1
        w["cross_ge_chain_r"] += max(t["graph"]["value"], t["hybrid"]["value"]) >= t["chain-r"]["value"] - 1e-12
    out["r1_winners_nontrivial"] = nt
    save("r2_s7_reanalysis.json", out)
    return out


# ----------------------------------------------------------------------- S8
def s8():
    rng = np.random.default_rng(8)
    rows = []
    for i in range(300):
        name = str(rng.choice(list(FITS)))
        g = fitted_game(name)
        Delta = float(rng.choice([200, 400, 800, 1600]))
        rho = float(rng.choice([0.0, 0.25, 0.5, 0.75]))
        _, qstar = final_check_K(g, Delta, rho, 0.5)
        if rng.random() < 0.5:
            k = int(rng.integers(1, 9)); n = int(rng.integers(k, 60))
            S = float(window_success_linear(g, Delta, n, k, rho))
            K, fam = k, "window"
        else:
            n = int(rng.integers(1, 30)); r = int(rng.integers(1, 200))
            S = float(chain_r_success_linear(g, Delta, n, r, rho))
            K, fam = r, "chain-r"
        bound = float(1 - joint_miss_equal(qstar, rho, K)[0])
        rows.append(dict(game=name, Delta=Delta, rho=rho, family=fam, n=n, K=K, S=S, bound=bound,
                         holds=bool(S <= bound + 1e-9), slack=bound - S))
    save("r2_s8_final_check.json", rows)
    return dict(n=len(rows), holds=sum(r["holds"] for r in rows),
                min_slack=min(r["slack"] for r in rows),
                n_slack_lt_0p01=sum(r["slack"] < 0.01 for r in rows))


if __name__ == "__main__":
    if sys.argv[1:] == ["S5AGG"]:
        print(json.dumps(s5agg(), indent=0))
        sys.exit()
    if sys.argv[1:] == ["FIG2"]:
        fig2()
        sys.exit()
    which = sys.argv[1:] or ["S1", "S2", "S3", "S4", "S5", "S6", "S7"]
    log = {}
    for s in which:
        t = time.time()
        r = globals()[s.lower()]()
        log[s] = dict(secs=time.time() - t)
        print(s, f"{time.time() - t:.0f}s", json.dumps(r, default=float)[:3000], flush=True)
    path = os.path.join(OUT, "r2_run_log.json")
    old = load("r2_run_log.json") if os.path.exists(path) else {}
    old.update(log)
    save("r2_run_log.json", old)
