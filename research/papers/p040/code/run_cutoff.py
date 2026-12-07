"""Round 6: the joint-cutoff seat test (cutoff_test.py, Proposition 8).
PART=tune   choose (u0, a_cut) on the 17 openData conversations only (simulated at their EB rates and
            real exposures); CCAI is not used.                       -> results/cutoff_tune.json
PART=ccai   frozen test on the real CCAI votes (plus sensitivity over the whole tuning grid), openData
            certification counts, the CCAI planning grid, size at least-favourable/crowded
            configurations and the participant random-effect stress test.  -> results/cutoff_*.json/csv
PART=alt    power under the randomised truth Pi_alt of Theorem 3 (same design as run_agnostic.py),
            for all 58 CCAI seats, with the realised joint cutoff bound.  -> results/cutoff_alt.json
"""
import os, sys, glob, json, time, warnings
warnings.filterwarnings('ignore')
os.environ.setdefault('OMP_NUM_THREADS', '1')
import numpy as np, pandas as pd
from multiprocessing import Pool
from scipy.stats import binom, betabinom
from scipy.optimize import minimize
sys.path.insert(0, os.path.dirname(__file__))
from constlib import load_ccai, load_polis
from count_test import count_seat_test
from cutoff_test import cutoff_seat_test, CGRID, DEFAULT
HERE = os.path.dirname(os.path.abspath(__file__)); DATA = os.path.join(HERE, '..', 'data'); RES = os.path.join(HERE, '..', 'results')
PART = os.environ.get('PART', 'ccai'); ALPHA = 0.05
U0S = (0.02, 0.05, 0.1, 0.2, 0.3, 0.5); ADAPT = (0.05, 0.2, 0.5); ACUTS = (0.005, 0.01, 0.02)


def fit_betabinom(a, s):
    nll = lambda th: -betabinom.logpmf(a, s, *np.exp(th)).sum()
    return np.exp(minimize(nll, [np.log(5), np.log(1)], method='Nelder-Mead').x)


def opendata():
    od = pd.read_csv(os.path.join(RES, 'certify_opendata.csv')).set_index('conversation'); out = []
    for d in sorted(glob.glob(os.path.join(DATA, 'openData', '*'))):
        pvf, cmf = os.path.join(d, 'participants-votes.csv'), os.path.join(d, 'comments.csv')
        if not os.path.exists(pvf):
            continue
        Vd, _ = load_polis(pvf, cmf, min_votes=7, min_seen=10)
        if Vd.shape[0] < 100 or Vd.shape[1] < 40:
            continue
        nm = os.path.basename(d)
        out.append((nm, int(od.loc[nm, 'k']), (Vd == 1).sum(0).astype(int), (~np.isnan(Vd)).sum(0).astype(int)))
    return out


def grid_decisions(x, m, k, cgrid=CGRID):
    """Decisions for every (u0, a_cut) in the tuning grid, sharing the expensive pieces."""
    U = binom.cdf(x[None, :], m[None, :], cgrid[:-1, None])
    Ps = binom.sf(x[None, :] - 1, m[None, :], cgrid[1:, None])
    res = {}; Pc = {}
    for u0 in U0S:
        I = U >= u0; S = I.sum(1)[:, None] - I
        Pc[u0] = binom.cdf(np.minimum(S, k), k, 1 - u0)
        for ac in ACUTS:
            res[(u0, ac)] = ((Ps <= ALPHA - ac) | (Pc[u0] <= ac)).all(0)
    Pad = np.min([Pc[u] for u in ADAPT], axis=0) * len(ADAPT)
    for ac in ACUTS:
        res[('adaptive', ac)] = ((Ps <= ALPHA - ac) | (Pad <= ac)).all(0)
    return res


def tune_job(args):
    nm, k, x, m, seed = args
    rng = np.random.default_rng(seed)
    al, be = fit_betabinom(x, m); p = (x + al) / (m + al + be)
    tin = np.zeros(len(p), bool); tin[np.argsort(-p, kind='stable')[:k]] = True
    tot = {}; fal = {}; cb = cbf = 0
    for rep in range(20):
        xs = rng.binomial(m, p)
        for key, ci in grid_decisions(xs, m, k).items():
            tot[key] = tot.get(key, 0) + int((ci & tin).sum()); fal[key] = fal.get(key, 0) + int((ci & ~tin).sum())
        c = count_seat_test(xs, m, k, calib='binom')['cin']; cb += int((c & tin).sum()); cbf += int((c & ~tin).sum())
    return nm, {f'{u}|{a}': [tot[(u, a)] / 20, fal[(u, a)] / 20] for (u, a) in tot}, [cb / 20, cbf / 20]


def ccai_data():
    V, cm, _ = load_ccai(os.path.join(DATA, 'ccai'))
    S = ~np.isnan(V); seen = S.sum(0).astype(int); ag = (V == 1).sum(0).astype(int)
    cc = json.load(open(os.path.join(RES, 'certify_ccai.json')))
    al, be = cc['ccai_eb_prior']['alpha'], cc['ccai_eb_prior']['beta']
    return ag, seen, (ag + al) / (seen + al + be)


def alt_job(args):
    """Pi_alt of Theorem 3 for one CCAI seat: s at its EB rate; competitors iid from the other EB rates."""
    rank, nd, seed = args
    ag, seen, p_eb = ccai_data(); M = len(p_eb); K = 58
    ORDER = np.argsort(-p_eb, kind='stable'); s = ORDER[rank]; oth = np.delete(np.arange(M), s)
    rng = np.random.default_rng(seed); G = p_eb[oth]; ps, ms = float(p_eb[s]), int(seen[s])
    sig = np.sqrt(0.887 * 0.113 / 81)
    rows = []
    for _ in range(nd):
        Go = rng.choice(G, size=len(G)); qd = np.sort(Go)[::-1][K - 1]
        pv = np.empty(M); pv[s] = ps; pv[oth] = Go
        x = rng.binomial(seen, pv)
        cin, ls, uc = cutoff_seat_test(x, seen, K, return_bounds=True)
        cb = bool(count_seat_test(x, seen, K, calib='binom')['cin'][s])
        # oracle own-only power against the realised joint bound (what s's votes must beat)
        rows.append((ps > qd, bool(cin[s]), cb, float(uc[s]), float(qd), float(ls[s])))
    r = np.array(rows, float)
    intop = r[:, 0] > 0
    return dict(rank=int(rank), s=int(s), p=ps, m=ms, p_in_topk=float(intop.mean()),
                cutoff_correct=float(np.mean((r[:, 1] > 0) & intop)), cutoff_any=float(np.mean(r[:, 1] > 0)),
                count_binom_correct=float(np.mean((r[:, 2] > 0) & intop)),
                ucut_minus_q_se=[float(np.median((r[:, 3] - r[:, 4]) / sig)), float(np.quantile((r[:, 3] - r[:, 4]) / sig, .1)),
                                 float(np.quantile((r[:, 3] - r[:, 4]) / sig, .9))],
                ls_median=float(np.median(r[:, 5])), ucut_median=float(np.median(r[:, 3])))


if __name__ == '__main__':
    t0 = time.time()
    if PART == 'tune':
        jobs = [(nm, k, x, m, 600 + i) for i, (nm, k, x, m) in enumerate(opendata())]
        with Pool(4) as P:
            out = P.map(tune_job, jobs)
        agg = {}
        for nm, d, cb in out:
            for key, (t, f) in d.items():
                a = agg.setdefault(key, [0.0, 0.0]); a[0] += t; a[1] += f
        best = max(agg, key=lambda k_: agg[k_][0])
        res = dict(per_conversation={nm: dict(cutoff=d, count_binom=cb) for nm, d, cb in out},
                   totals=agg, count_binom_total=[sum(o[2][0] for o in out), sum(o[2][1] for o in out)],
                   best=best, reps=20, sec=time.time() - t0)
        json.dump(res, open(os.path.join(RES, 'cutoff_tune.json'), 'w'), indent=1)
        for key in sorted(agg, key=lambda k_: -agg[k_][0])[:12]:
            print(key, np.round(agg[key], 2))
        print('count binom', res['count_binom_total'], 'best', best, f'{time.time()-t0:.0f}s')
    if PART == 'alt':
        nd = int(os.environ.get('ND', 300))
        with Pool(4) as P:
            seats = sorted(P.map(alt_job, [(r, nd, 7000 + r) for r in range(58)]), key=lambda d: d['rank'])
        summ = dict(cutoff_expected=float(sum(d['cutoff_correct'] for d in seats)),
                    count_binom_expected=float(sum(d['count_binom_correct'] for d in seats)),
                    cutoff_max=float(max(d['cutoff_correct'] for d in seats)),
                    ucut_minus_q_se_median_top15=float(np.median([d['ucut_minus_q_se'][0] for d in seats[:15]])))
        json.dump(dict(summary=summ, seats=seats, draws=nd, test=DEFAULT), open(os.path.join(RES, 'cutoff_alt.json'), 'w'), indent=1)
        print(summ, f'{time.time()-t0:.0f}s')


def size_job(args):
    """Per-tied false-certification rate at least-favourable (k+1 tied) and crowded configurations."""
    Mz, kz, p0, m_s, config, seed, R = args
    rng = np.random.default_rng(seed)
    p = np.full(Mz, p0 - 0.25); p[:kz + 1] = p0
    if config == 'crowded':
        p[kz + 1:3 * kz + 1] = p0 - 0.01
    mm = np.full(Mz, m_s); fr = []; anyf = 0
    for _ in range(R):
        ci = cutoff_seat_test(rng.binomial(m_s, p), mm, kz)
        fr.append(ci[:kz + 1].mean()); anyf += int(ci[:kz + 1].any())
    return dict(M=Mz, k=kz, p0=p0, m=m_s, config=config, per_tied_rate=float(np.mean(fr)), any_false=anyf / R, reps=R)


def re_job(args):
    """Participant random-effect stress test at CCAI scale: 1,000 participants, 275 statements, each
    participant sees 35 at random; k+1 = 59 statements tied at logit b1, the rest at logit b0
    (or 116 of them crowded just below).  Votes on different statements share the participant effect."""
    sd_u, b1, crowd, seed, R = args
    rng = np.random.default_rng(seed); Np, Mz, kz, spp = 1000, 275, 58, 35
    beta_s = np.full(Mz, b1 - 1.5); beta_s[:kz + 1] = b1
    if crowd:
        beta_s[kz + 1:3 * kz + 1] = b1 - 0.1
    fr = []; anyf = 0; frc = []
    for _ in range(R):
        u = rng.normal(0, sd_u, Np)
        E = np.argsort(rng.random((Np, Mz)), axis=1)[:, :spp]
        Ex = np.zeros((Np, Mz), bool); np.put_along_axis(Ex, E, True, axis=1)
        P = 1 / (1 + np.exp(-(u[:, None] + beta_s[None, :])))
        Y = (rng.random((Np, Mz)) < P) & Ex
        x = Y.sum(0); m = Ex.sum(0)
        ci = cutoff_seat_test(x, m, kz); fr.append(ci[:kz + 1].mean()); anyf += int(ci[:kz + 1].any())
        frc.append(count_seat_test(x, m, kz, calib='binom')['cin'][:kz + 1].mean())
    return dict(sd_u=sd_u, b1=b1, crowded=bool(crowd), per_tied_rate=float(np.mean(fr)), any_false=anyf / R,
                count_binom_per_tied=float(np.mean(frc)), reps=R)


if __name__ == '__main__' and PART == 'ccai':
    t0 = time.time(); out = {}
    ag, seen, p_eb = ccai_data(); M = len(ag); K = 58
    cin, ls, uc = cutoff_seat_test(ag, seen, K, return_bounds=True)
    V, cm, _ = load_ccai(os.path.join(DATA, 'ccai'))
    out['ccai'] = dict(cert_in=int(cin.sum()), certified=[dict(idx=int(i), text=str(cm.iloc[i]['comment-body']), x=int(ag[i]), m=int(seen[i]),
                       l_s=float(ls[i]), U_cut=float(uc[i])) for i in np.where(cin)[0]],
                       U_cut_top=float(uc[np.argmax(p_eb)]), raw_kth=float(np.sort(ag / seen)[::-1][K - 1]),
                       eb_kth=float(np.sort(p_eb)[::-1][K - 1]),
                       top10=[dict(idx=int(i), x=int(ag[i]), m=int(seen[i]), l_s=float(ls[i]), U_cut=float(uc[i])) for i in np.argsort(-p_eb, kind='stable')[:10]],
                       k_curve={kk: int(cutoff_seat_test(ag, seen, kk).sum()) for kk in (10, 20, 30, 100, 150)},
                       grid_sensitivity={f'{u}|{a}': int(v.sum()) for (u, a), v in grid_decisions(ag, seen, K).items()},
                       grid_sensitivity_which={f'{u}|{a}': [int(i) for i in np.where(v)[0]] for (u, a), v in grid_decisions(ag, seen, K).items()})
    print(out['ccai'], flush=True)
    # openData: frozen test vs count test (binomial)
    rows = []
    cod = pd.read_csv(os.path.join(RES, 'count_opendata.csv')).set_index('conversation')
    for nm, k, x, m in opendata():
        rows.append(dict(conversation=nm, k=k, m_median=float(np.median(m)), cutoff_in=int(cutoff_seat_test(x, m, k).sum()),
                         count_binom_in=int(cod.loc[nm, 'count_binom_in']), seat_bonf_in=int(cod.loc[nm, 'seat_bonf_in']),
                         rank_marginal_in=int(cod.loc[nm, 'rank_marginal_in'])))
    rows.append(dict(conversation='CCAI', k=K, m_median=float(np.median(seen)), cutoff_in=int(cin.sum()), count_binom_in=0, seat_bonf_in=0, rank_marginal_in=0))
    odc = pd.DataFrame(rows); odc.to_csv(os.path.join(RES, 'cutoff_opendata.csv'), index=False)
    out['opendata_totals'] = odc[['cutoff_in', 'count_binom_in', 'seat_bonf_in', 'rank_marginal_in']].sum().astype(int).to_dict()
    print(odc.to_string(), flush=True)
    # planning grid: same draws as run_count_test.py (seed 55) for the count tests -> paired comparison
    rng = np.random.default_rng(55); tin = np.zeros(M, bool); tin[np.argsort(-p_eb)[:K]] = True; plan = []
    for m_s in (100, 200, 400, 800, 1600, 3200, 6400):
        mm = np.full(M, m_s)
        for rep in range(10):
            x = rng.binomial(m_s, p_eb); ph = x / m_s
            rng.binomial(m_s, np.broadcast_to(ph, (400, M)))          # keep the RNG stream aligned with run_count_test.py
            cb = count_seat_test(x, mm, K, calib='binom')['cin']; cu = cutoff_seat_test(x, mm, K)
            plan.append(dict(m=m_s, rep=rep, count_binom_in=int(cb.sum()), count_binom_false=int((cb & ~tin).sum()),
                             cutoff_in=int(cu.sum()), cutoff_false=int((cu & ~tin).sum())))
    pl = pd.DataFrame(plan); pl.to_csv(os.path.join(RES, 'cutoff_planning.csv'), index=False)
    g = pl.assign(d=pl.cutoff_in - pl.count_binom_in).groupby('m')
    out['planning'] = [dict(m=int(mv), cutoff_mean=float(d.cutoff_in.mean()), count_binom_mean=float(d.count_binom_in.mean()),
                            diff_mean=float(d.d.mean()), diff_ci=[float(d.d.mean() - 2.262 * d.d.std() / np.sqrt(len(d))), float(d.d.mean() + 2.262 * d.d.std() / np.sqrt(len(d)))],
                            diff_pos=int((d.d > 0).sum()), cutoff_false=int(d.cutoff_false.sum()), count_false=int(d.count_binom_false.sum()))
                       for mv, d in g]
    print(out['planning'], flush=True)
    # size and dependence
    jobs = [(Mz, kz, p0, m_s, cfg, 31000 + i, 300) for i, (Mz, kz, p0, m_s, cfg) in enumerate(
        [(Mz, kz, p0, m_s, cfg) for (Mz, kz) in ((100, 20), (275, 58)) for p0 in (0.6, 0.9) for m_s in (30, 100, 400) for cfg in ('tied', 'crowded')])]
    rjobs = [(sd, b1, cr, 32000 + i, 200) for i, (sd, b1, cr) in enumerate([(sd, b1, cr) for sd in (0.0, 1.0, 2.0) for b1 in (0.5, 2.0) for cr in (False, True)])]
    with Pool(4) as P:
        sz = P.map(size_job, jobs); rz = P.map(re_job, rjobs)
    pd.DataFrame(sz).to_csv(os.path.join(RES, 'cutoff_size.csv'), index=False)
    pd.DataFrame(rz).to_csv(os.path.join(RES, 'cutoff_dependence.csv'), index=False)
    out['size_max_per_tied'] = float(max(d['per_tied_rate'] for d in sz)); out['size_max_any_false'] = float(max(d['any_false'] for d in sz))
    out['dependence'] = rz; out['sec'] = time.time() - t0
    print(pd.DataFrame(sz).to_string()); print(pd.DataFrame(rz).to_string())
    json.dump(out, open(os.path.join(RES, 'cutoff_ccai.json'), 'w'), indent=1, default=float)
