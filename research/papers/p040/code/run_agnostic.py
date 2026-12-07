"""Round 5: the agnostic ceiling (Theorem 3, agnostic.py) on CCAI and on the planning grid, with
apples-to-apples comparisons under the same randomised truth Pi_alt (s at its EB rate, every
competitor's rate drawn i.i.d. from the empirical distribution of the other EB rates, exposures
fixed): the Theorem-1 oracle ceiling averaged over Pi_alt, and the exact count seat tests'
actual power under Pi_alt.
Usage: PART=ccai|plan python3 run_agnostic.py     Outputs ../results/agnostic_*.json"""
import os, sys, json, time, warnings
warnings.filterwarnings('ignore')
os.environ.setdefault('OMP_NUM_THREADS', '1')
import numpy as np
from multiprocessing import Pool
from scipy.stats import binom
sys.path.insert(0, os.path.dirname(__file__))
from constlib import load_ccai
from agnostic import agnostic_seat
from count_test import count_seat_test
HERE = os.path.dirname(os.path.abspath(__file__)); DATA = os.path.join(HERE, '..', 'data'); RES = os.path.join(HERE, '..', 'results')
PART = os.environ.get('PART', 'ccai'); K = 58; ALPHA = 0.05
V, cm, _ = load_ccai(os.path.join(DATA, 'ccai'))
S = ~np.isnan(V); seen = S.sum(0); ag = (V == 1).sum(0)
cc = json.load(open(os.path.join(RES, 'certify_ccai.json')))
al, be = cc['ccai_eb_prior']['alpha'], cc['ccai_eb_prior']['beta']
p_eb = (ag + al) / (seen + al + be); M = len(p_eb); ORDER = np.argsort(-p_eb, kind='stable')
TFRAC = (0.0, 0.1, 0.2, 0.3, 0.4, 0.5)


def ump_power(ps, ms, q, alpha=ALPHA):
    if ps <= q:
        return 0.0
    sf = binom.sf(np.arange(ms + 1), ms, q); c = int(np.argmax(sf <= alpha))
    g = (alpha - sf[c]) / binom.pmf(c, ms, q)
    return float(binom.sf(c, ms, ps) + g * binom.pmf(c, ms, ps))


def seat_job(args):
    rank, mvec, nsel, neval, nfeas, seed = args
    rng = np.random.default_rng(seed)
    s = ORDER[rank]; oth = np.delete(np.arange(M), s)
    ps, ms = float(p_eb[s]), int(mvec[s]); m_oth = mvec[oth]; G = p_eb[oth]
    q = np.sort(G)[::-1][K - 1]
    a_grid = q + np.array(TFRAC) * (ps - q)
    t0 = time.time()
    res = agnostic_seat(ps, ms, m_oth, G, K, a_grid, rng, N_sel=nsel, N_eval=neval, alpha=ALPHA)
    # same Pi_alt: oracle Theorem-1 power and actual power of the exact count tests
    th1, intop, cb, cm_ = [], [], [], []
    for _ in range(nfeas):
        Go = rng.choice(G, size=len(G))
        qd = np.sort(Go)[::-1][K - 1]
        th1.append(ump_power(ps, ms, qd)); intop.append(ps > qd)
        pv = np.empty(M); pv[s] = ps; pv[oth] = Go
        x = rng.binomial(mvec, pv)
        cb.append(bool(count_seat_test(x, mvec, K, calib='binom')['cin'][s]))
        cm_.append(bool(count_seat_test(x, mvec, K, calib='markov')['cin'][s]))
    intop = np.array(intop)
    return dict(rank=int(rank), s=int(s), p=ps, m=ms, q=float(q), agnostic=res['bound'],
                agnostic_comps=res['comps'], agnostic_sel=res.get('power_sel'), fits=res['fits'],
                theorem1_fixed=ump_power(ps, ms, q), theorem1_avg=float(np.mean(th1)),
                p_in_topk=float(intop.mean()), count_binom=float(np.mean(cb)),
                count_binom_correct=float(np.mean(np.array(cb) & intop)), count_markov=float(np.mean(cm_)),
                sec=time.time() - t0)


def run(mvec, tag, nsel, neval, nfeas, seed0, procs=4):
    jobs = [(r, mvec, nsel, neval, nfeas, seed0 + r) for r in range(K)]
    out = []
    with Pool(procs) as P:
        for d in P.imap_unordered(seat_job, jobs):
            out.append(d); print(tag, d['rank'], {k: (round(v, 3) if isinstance(v, float) else v) for k, v in d.items()
                                                 if k in ('p', 'm', 'agnostic', 'theorem1_fixed', 'theorem1_avg', 'count_binom', 'sec')}, flush=True)
    out.sort(key=lambda d: d['rank'])
    summ = dict(agnostic_expected=float(sum(d['agnostic'] for d in out)),
                agnostic_power80=int(sum(d['agnostic'] >= .8 for d in out)),
                agnostic_power50=int(sum(d['agnostic'] >= .5 for d in out)),
                theorem1_fixed_expected=float(sum(d['theorem1_fixed'] for d in out)),
                theorem1_avg_expected=float(sum(d['theorem1_avg'] for d in out)),
                count_binom_expected=float(sum(d['count_binom_correct'] for d in out)),
                count_markov_expected=float(sum(d['count_markov'] for d in out)),
                expected_in_topk=float(sum(d['p_in_topk'] for d in out)))
    return summ, out


if __name__ == '__main__':
    t0 = time.time()
    if PART == 'ccai':
        summ, seats = run(seen.astype(int), 'ccai', 2000, 10000, 300, 5000)
        print(summ, f'{time.time()-t0:.0f}s')
        json.dump(dict(summary=summ, seats=seats, a_fracs=TFRAC, alpha=ALPHA), open(os.path.join(RES, 'agnostic_ccai.json'), 'w'), indent=1)
    if PART == 'plan':
        allr = {}
        for m_s in [int(v) for v in os.environ.get('MS', '100,400,1600').split(',')]:
            summ, seats = run(np.full(M, m_s), f'plan{m_s}', 1500, 5000, 200, 9000 + m_s)
            allr[m_s] = dict(summary=summ, seats=seats); print(m_s, summ, f'{time.time()-t0:.0f}s', flush=True)
            json.dump(dict(results=allr, a_fracs=TFRAC, alpha=ALPHA), open(os.path.join(RES, 'agnostic_planning.json'), 'w'), indent=1)
    print('done', f'{time.time()-t0:.0f}s')
