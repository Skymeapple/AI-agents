"""Round 6: bounds that accompany the joint-cutoff test.
PART=cut    Theorem 3 with the seat's own votes removed (m_s = 0): an upper bound on the probability that
            ANY valid level-a test of H_c = {o_k >= c} rejects under the randomised truth Pi_alt, i.e. a
            limit on how close any valid upper confidence bound for the k-th competitor rate can come to
            the true cutoff.  Compared with the realised joint cutoff bound U_cut.   -> results/r6_cutbound.json
PART=thm3   Robustness of Theorem 3 on the 15 top seats: every candidate's selection power (single a vs
            pairs), a smoothed G (beta fit with the same mean and variance), the actual competitor
            divergence KL(P_alt || P_Lambda) on X_{-s}, and the own-votes-only ablation.  -> results/r6_thm3.json
"""
import os, sys, json, time, warnings
warnings.filterwarnings('ignore')
os.environ.setdefault('OMP_NUM_THREADS', '1')
import numpy as np
from multiprocessing import Pool
from scipy.stats import binom, beta as betad
from scipy.special import gammaln, logsumexp
sys.path.insert(0, os.path.dirname(__file__))
from agnostic import _stack, fit_gprime, np_power_agnostic, _logQ
from crowding import _log_esym
from cutoff_test import cutoff_curves, CGRID, DEFAULT
from run_cutoff import ccai_data
HERE = os.path.dirname(os.path.abspath(__file__)); RES = os.path.join(HERE, '..', 'results')
PART = os.environ.get('PART', 'cut'); K = 58
ag, seen, p_eb = ccai_data(); M = len(p_eb); ORDER = np.argsort(-p_eb, kind='stable')
SIG = np.sqrt(0.887 * 0.113 / 81)


def gfit(G_rates, a, m_oth, grid):
    n = len(m_oth); tau = K / n
    Bstack, _ = _stack(m_oth, grid)
    Qalt = np.concatenate([binom.pmf(np.arange(mj + 1)[:, None], mj, G_rates[None, :]).mean(1) for mj in m_oth])
    w0 = np.array([np.mean(G_rates == g) for g in grid])
    return fit_gprime(Bstack, Qalt, grid, a, tau, w0=w0)


def cut_job(args):
    t, alpha, seed = args
    rng = np.random.default_rng(seed)
    s = ORDER[0]; oth = np.delete(np.arange(M), s); G = p_eb[oth]; m_oth = seen[oth].astype(int)
    q = np.sort(G)[::-1][K - 1]; c = q + t * SIG
    grid = np.unique(np.r_[np.linspace(0.2, 0.999, 161), G])
    w, kl = gfit(G, c, m_oth, grid)
    pw = np_power_agnostic(0.5, 0, [(1.0, c, w)], m_oth, G, np.full(len(G), 1 / len(G)), grid, K, 10000, rng, alpha)
    return dict(t=t, c=float(c), alpha=alpha, bound=pw, kl_surrogate=kl)


def ucut_dist(nd=400, seed=8100):
    """Realised joint cutoff bound (frozen test, competitors of the top seat) under Pi_alt."""
    rng = np.random.default_rng(seed); s = ORDER[0]; oth = np.delete(np.arange(M), s); G = p_eb[oth]
    m_oth = seen[oth].astype(int); q = np.sort(G)[::-1][K - 1]; u0s = DEFAULT['u0']; out = []
    from scipy.stats import binom as B
    for _ in range(nd):
        x = rng.binomial(m_oth, rng.choice(G, size=len(G)))
        Pc = np.min([B.cdf(np.minimum((B.cdf(x[None, :], m_oth[None, :], CGRID[:-1, None]) >= u).sum(1), K), K, 1 - u) * len(u0s)
                     for u in u0s], axis=0)
        ok = Pc <= DEFAULT['a_cut']
        out.append(float(CGRID[:-1][ok].min()) if ok.any() else 1.0)
    out = np.array(out)
    return dict(q=float(q), ucut_se=((out - q) / SIG).tolist())


def thm3_job(args):
    rank, seed = args
    from agnostic import agnostic_seat
    rng = np.random.default_rng(seed)
    s = ORDER[rank]; oth = np.delete(np.arange(M), s); m_oth = seen[oth].astype(int); G = p_eb[oth]
    ps, ms = float(p_eb[s]), int(seen[s]); q = np.sort(G)[::-1][K - 1]
    a_grid = q + np.array((0.0, 0.1, 0.2, 0.3, 0.4, 0.5)) * (ps - q)
    out = dict(rank=rank, p=ps, m=ms, q=float(q))
    # (1) smoothed G: beta law with the mean and variance of the empirical G, discretised at 274 quantiles
    mu, v = G.mean(), G.var(); nu = mu * (1 - mu) / v - 1
    Gs = betad.ppf((np.arange(len(G)) + 0.5) / len(G), mu * nu, (1 - mu) * nu)
    qs = np.sort(Gs)[::-1][K - 1]; a_s = qs + np.array((0.0, 0.1, 0.2, 0.3, 0.4, 0.5)) * (ps - qs)
    r = agnostic_seat(ps, ms, m_oth, Gs, K, a_s, rng, N_sel=2000, N_eval=10000)
    out['smoothed'] = dict(bound=r['bound'], comps=r['comps'], q=float(qs))
    # Theorem 1 averaged under the smoothed G (same draws design as run_agnostic.py, 300 draws)
    th1 = []
    for _ in range(300):
        qd = np.sort(rng.choice(Gs, size=len(Gs)))[::-1][K - 1]
        th1.append(ump(ps, ms, qd))
    out['smoothed']['theorem1_avg'] = float(np.mean(th1))
    return out


def ump(ps, ms, q, alpha=0.05):
    if ps <= q:
        return 0.0
    sf = binom.sf(np.arange(ms + 1), ms, q); c = int(np.argmax(sf <= alpha))
    g = (alpha - sf[c]) / binom.pmf(c, ms, q)
    return float(binom.sf(c, ms, ps) + g * binom.pmf(c, ms, ps))


def ablation(seats):
    """Own-votes-only NP power against the selected null components of Theorem 3 (competitors ignored):
    the most powerful level-alpha test of sum_i nu_i Bin(m_s, a_i) against Bin(m_s, p_s)."""
    out = []
    for d in seats:
        ps, ms = d['p'], d['m']; comps = d['agnostic_comps']
        xs = np.arange(ms + 1)
        f0 = sum(nu * binom.pmf(xs, ms, a) for nu, a in comps); f1 = binom.pmf(xs, ms, ps)
        o = np.argsort(-(f1 / np.maximum(f0, 1e-300))); cum0 = 0.0; pw = 0.0
        for i in o:
            if cum0 + f0[i] <= 0.05:
                cum0 += f0[i]; pw += f1[i]
            else:
                pw += f1[i] * (0.05 - cum0) / f0[i]; break
        out.append(dict(rank=d['rank'], own_only=float(pw), agnostic=d['agnostic'], theorem1_avg=d['theorem1_avg'],
                        a_se=[(a - d['q']) / SIG for _, a in comps]))
    return out


def comp_kl(rank, seed=9300, N=4000):
    """Monte-Carlo KL(P_alt || P_Lambda) on the competitors' votes X_{-s} for Theorem 3's selected mixture,
    with the exact exactly-k likelihood (not the iid surrogate)."""
    d = json.load(open(os.path.join(RES, 'agnostic_ccai.json')))['seats'][rank]
    rng = np.random.default_rng(seed + rank)
    s = ORDER[rank]; oth = np.delete(np.arange(M), s); m_oth = seen[oth].astype(int); G = p_eb[oth]
    n = len(G); tau = K / n; mx = int(m_oth.max()); jj = np.arange(n)[None, :]
    grid = np.unique(np.r_[np.linspace(0.2, 0.999, 161), G])
    logC = gammaln(n + 1) - gammaln(K + 1) - gammaln(n - K + 1)
    LQ = _logQ(G, np.full(n, 1 / n), m_oth, mx)
    X = rng.binomial(m_oth[None, :], rng.choice(G, size=(N, n)))
    comp = []; kls = []
    for nu, a in d['agnostic_comps']:
        w, kl = gfit(G, a, m_oth, grid); kls.append(kl)
        wh = np.where(grid >= a, w, 0.0); wh /= wh.sum(); wl = np.clip(w - tau * wh, 0, None); wl /= wl.sum()
        LH, LL = _logQ(grid, wh, m_oth, mx), _logQ(grid, wl, m_oth, mx)
        lh, ll, lq = LH[jj, X], LL[jj, X], LQ[jj, X]
        comp.append(np.log(nu) + (ll - lq).sum(1) + _log_esym(lh - ll, K) - logC)
    lr = logsumexp(np.vstack(comp), axis=0)          # log P_Lambda / P_alt on X_{-s}
    return dict(rank=rank, kl_exact=float(-lr.mean()), kl_exact_se=float(lr.std() / np.sqrt(N)), kl_surrogate=kls)


ACUTS = (0.0025, 0.005, 0.01, 0.025, 0.04); TS = (0.0, 0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 2.5, 3.0)


def np_power_multi(comps, m_oth, G, grid, N, rng, alphas):
    """Theorem 3 with m_s = 0: Monte-Carlo NP power of the exactly-k null mixture against Pi_alt on the
    competitors' votes alone, at several levels from the same draws (randomised at ties)."""
    n = len(m_oth); tau = K / n; mx = int(m_oth.max()); jj = np.arange(n)[None, :]
    logC = gammaln(n + 1) - gammaln(K + 1) - gammaln(n - K + 1)
    LQ = _logQ(G, np.full(n, 1 / n), m_oth, mx); parts = []
    for nu, a, w in comps:
        wh = np.where(grid >= a, w, 0.0); wh /= wh.sum(); wl = np.clip(w - tau * wh, 0, None); wl /= wl.sum()
        parts.append((nu, wh, wl, _logQ(grid, wh, m_oth, mx), _logQ(grid, wl, m_oth, mx)))
    stat = lambda X: logsumexp(np.vstack([np.log(nu) + (LL[jj, X] - LQ[jj, X]).sum(1) + _log_esym(LH[jj, X] - LL[jj, X], K) - logC
                                          for nu, wh, wl, LH, LL in parts]), axis=0)
    nu, wh, wl, _, _ = parts[0]
    Ph = rng.choice(grid, size=(N, n), p=wh); Pl = rng.choice(grid, size=(N, n), p=wl)
    perm = np.argsort(rng.random((N, n)), axis=1); ishi = np.zeros((N, n), bool); np.put_along_axis(ishi, perm[:, :K], True, axis=1)
    L0 = stat(rng.binomial(m_oth[None, :], np.where(ishi, Ph, Pl)))
    L1 = stat(rng.binomial(m_oth[None, :], rng.choice(G, size=(N, n))))
    out = []; tol = 1e-9
    for al in alphas:
        c = np.quantile(L0, al, method='lower'); lo0 = np.mean(L0 < c - tol); eq0 = np.mean(np.abs(L0 - c) <= tol)
        g = 0.0 if eq0 == 0 else min(1.0, max(0.0, (al - lo0) / eq0))
        out.append(float(np.mean(L1 < c - tol) + g * np.mean(np.abs(L1 - c) <= tol)))
    return out


def fact_job(args):
    """Factorised ceiling for one seat.  Any procedure that certifies s iff l_s > U, with l_s a level-a_own
    lower confidence bound from s's votes and U a level-a_cut upper confidence bound for o_k from the
    competitors' votes, has average power under Pi_alt at most
        sum over cells of  pi_own(a_own; p_s vs c_i) * P(U in [c_i, c_{i+1}))
    maximised over laws of U with P(U < c) <= beta_cut(c) (Corollary 9)."""
    rank, seed = args
    rng = np.random.default_rng(seed)
    s = ORDER[rank]; oth = np.delete(np.arange(M), s); m_oth = seen[oth].astype(int); G = p_eb[oth]
    ps, ms = float(p_eb[s]), int(seen[s]); q = np.sort(G)[::-1][K - 1]
    grid = np.unique(np.r_[np.linspace(0.2, 0.999, 161), G])
    cs = q + np.array(TS) * SIG; beta_cut = []
    for c in cs:
        w, _ = gfit(G, c, m_oth, grid)
        beta_cut.append(np_power_multi([(1.0, c, w)], m_oth, G, grid, 10000, rng, ACUTS))
    beta_cut = np.array(beta_cut)                    # (len(TS), len(ACUTS))
    res = {}
    for j, ac in enumerate(ACUTS):
        B = np.minimum.accumulate(np.minimum(beta_cut[:, j], 1.0)[::-1])[::-1]   # F_U(c_i) <= min_{l >= i} beta(c_l)
        g = np.array([ump(ps, ms, c, 0.05 - ac) for c in cs])                    # pi_own(a_own; p_s vs c), decreasing
        bound = B[0] * 1.0 + float(np.sum(g[:-1] * np.diff(B))) + g[-1] * (1 - B[-1])
        res[str(ac)] = float(bound)
    return dict(rank=rank, p=ps, m=ms, q=float(q), beta_cut=beta_cut.tolist(), factorised=res,
                factorised_max=float(max(res.values())))


if __name__ == '__main__' and PART == 'fact':
    t0 = time.time()
    R = [int(v) for v in os.environ.get('RANKS', ','.join(map(str, range(15)))).split(',')]
    with Pool(4) as P:
        res = sorted(P.map(fact_job, [(r, 8800 + r) for r in R]), key=lambda d: d['rank'])
    fn = os.path.join(RES, 'r6_factorised.json')
    if os.path.exists(fn) and os.environ.get('MERGE'):           # add seats to an existing run
        old = json.load(open(fn))['seats']; have = {d['rank'] for d in res}
        res = sorted([d for d in old if d['rank'] not in have] + res, key=lambda d: d['rank'])
    json.dump(dict(seats=res, t_se=TS, a_cuts=ACUTS, sigma=SIG), open(fn, 'w'), indent=1)
    for r in res: print(r['rank'], r['p'], r['m'], r['factorised'])
    print('sum max', sum(r['factorised_max'] for r in res), f'{time.time()-t0:.0f}s')


if __name__ == '__main__':
    t0 = time.time()
    if PART == 'cut':
        jobs = [(t, al, 8000 + i) for i, (t, al) in enumerate([(t, al) for al in (0.01, 0.05) for t in (0.0, 0.25, 0.5, 0.75, 1.0, 1.25, 1.5)])]
        with Pool(4) as P:
            res = P.map(cut_job, jobs)
        ud = ucut_dist(); u = np.array(ud['ucut_se'])
        for r in res:
            r['realised_P_ucut_below_c'] = float(np.mean(u < r['t']))
        json.dump(dict(bounds=res, ucut=dict(q=ud['q'], median_se=float(np.median(u)), q10=float(np.quantile(u, .1)),
                                             q90=float(np.quantile(u, .9)), draws=len(u)), sigma=SIG), open(os.path.join(RES, 'r6_cutbound.json'), 'w'), indent=1)
        for r in res: print(r)
        print('ucut median', np.median(u), f'{time.time()-t0:.0f}s')
    if PART == 'ablation':
        seats = json.load(open(os.path.join(RES, 'agnostic_ccai.json')))['seats'][:15]
        ab = ablation(seats)
        with Pool(4) as P:
            kl = P.map(comp_kl, range(15))
        # spread of the 58th-best competitor rate under Pi_alt (latent randomness of the randomised truth)
        rng = np.random.default_rng(9400); s = ORDER[0]; G = np.delete(p_eb, s); q = np.sort(G)[::-1][K - 1]
        qd = np.array([np.sort(rng.choice(G, size=len(G)))[::-1][K - 1] for _ in range(20000)])
        sp = dict(sd_se=float(qd.std() / SIG), q05_se=float(np.quantile((qd - q) / SIG, .05)), q95_se=float(np.quantile((qd - q) / SIG, .95)),
                  p_ge_04=float(np.mean(qd >= q + 0.4 * SIG)))
        json.dump(dict(ablation=ab, comp_kl=kl, cutoff_spread=sp), open(os.path.join(RES, 'r6_ablation.json'), 'w'), indent=1)
        for a, k_ in zip(ab, kl): print(a, k_)
        print(sp, f'{time.time()-t0:.0f}s')
    if PART == 'thm3':
        R = [int(v) for v in os.environ.get('RANKS', '0,1,2,3,4,5,6,7').split(',')]
        with Pool(4) as P:
            res = sorted(P.map(thm3_job, [(r, 6000 + r) for r in R]), key=lambda d: d['rank'])
        json.dump(res, open(os.path.join(RES, 'r6_thm3_smoothed.json'), 'w'), indent=1)
        for r in res: print(r)
        print(f'{time.time()-t0:.0f}s')
