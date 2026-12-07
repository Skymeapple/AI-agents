"""Round 4: Theorem 2 (least-favourable-mixture / crowding ceiling) on CCAI, the planning grid and
openData, plus a Gaussian check of Corollary 3 (factor-2 and sqrt(2 log r) necessity).
Usage: python3 run_crowding.py  [PART=ccai|post|plan|gauss|all]
Outputs ../results/crowding_*.json / .csv"""
import os, sys, json, time, warnings
warnings.filterwarnings('ignore')
import numpy as np, pandas as pd
from scipy.stats import norm
sys.path.insert(0, os.path.dirname(__file__))
from constlib import load_ccai
from certify import np_ceiling
from crowding import crowding_ceiling, mixture_power
HERE = os.path.dirname(os.path.abspath(__file__)); DATA = os.path.join(HERE, '..', 'data'); RES = os.path.join(HERE, '..', 'results')
PART = os.environ.get('PART', 'all'); K = 58; t0 = time.time()
V, cm, _ = load_ccai(os.path.join(DATA, 'ccai'))
S = ~np.isnan(V); seen = S.sum(0); ag = (V == 1).sum(0)
cc = json.load(open(os.path.join(RES, 'certify_ccai.json')))
al, be = cc['ccai_eb_prior']['alpha'], cc['ccai_eb_prior']['beta']
p_eb = (ag + al) / (seen + al + be)
TG = (0.05, 0.1, 0.2, 0.35, 0.5, 1.0); RM = (1, 2, 4, 8, 16)

if PART in ('gauss', 'all'):
    # (i) isolated competitor: k=1, M=2.  (ii) crowding: s at q+Delta, r competitors tied at q.
    rng = np.random.default_rng(21); rows = []
    m = 2000; q = 0.5; sd = np.sqrt(q * (1 - q) / m)
    for zeta in (2.0, 3.0, 4.0):                     # Delta / sd
        D = zeta * sd
        for r in (1, 2, 4, 8, 16, 32, 64, 128):
            p = np.r_[q + D, np.full(r, q)]; mm = np.full(r + 1, m)
            b, info = crowding_ceiling(p, mm, 1, rng=rng, detail=True, t_grid=(0.25, 0.5, 0.75, 1.0),
                                       r_mult=(1, 2, 4, 8, 16, 32, 64, 128), r_cap=128, N_sel=4000, N_eval=20000)
            rows.append(dict(zeta=zeta, r=r, theorem1=float(np_ceiling(p, mm, 1)[0]), theorem2=float(b[0]),
                             a_frac=None if info[0]['a'] is None else float((info[0]['a'] - q) / D), r_used=info[0]['r'],
                             gauss_th1=float(norm.cdf(zeta - norm.ppf(.95))),
                             gauss_pair=float(norm.cdf(zeta / np.sqrt(2) - norm.ppf(.95))),
                             sqrt2logr=float(np.sqrt(2 * np.log(r))) if r > 1 else 0.0))
            print(rows[-1], flush=True)
    pd.DataFrame(rows).to_csv(os.path.join(RES, 'crowding_gauss.csv'), index=False)

if PART in ('ccai', 'all'):
    out = {}
    for lab, pt in (('eb', p_eb), ('raw', ag / seen)):
        b, info = crowding_ceiling(pt, seen, K, rng=np.random.default_rng(3), detail=True, t_grid=TG, r_mult=RM,
                                   r_cap=200, N_sel=2000, N_eval=10000)
        th1 = np_ceiling(np.clip(pt, 1e-6, 1 - 1e-6), seen, K)
        out[lab] = dict(theorem1_expected=float(th1.sum()), theorem2_expected=float(b.sum()),
                        theorem2_power80=int((b >= .8).sum()), theorem2_power50=int((b >= .5).sum()),
                        theorem1_power80=int((th1 >= .8).sum()), theorem1_power50=int((th1 >= .5).sum()),
                        seats=info)
        print(lab, {k: v for k, v in out[lab].items() if k != 'seats'}, f'{time.time()-t0:.0f}s', flush=True)
    json.dump(out, open(os.path.join(RES, 'crowding_ccai.json'), 'w'), indent=1)

if PART in ('post', 'all'):
    rngp = np.random.default_rng(13); post = []
    for d in range(int(os.environ.get('NPOST', 20))):
        pt = rngp.beta(ag + al, seen - ag + be)
        b = crowding_ceiling(pt, seen, K, rng=np.random.default_rng(100 + d), t_grid=(0.05, 0.1, 0.2, 0.35),
                             r_mult=(1, 4, 16), r_cap=200, N_sel=1500, N_eval=6000)
        post.append((float(np_ceiling(pt, seen, K).sum()), float(b.sum()), int((b >= .8).sum())))
        print(d, post[-1], f'{time.time()-t0:.0f}s', flush=True)
    P = np.array(post)
    json.dump(dict(draws=len(P), theorem1_q05_q50_q95=np.quantile(P[:, 0], [.05, .5, .95]).tolist(),
                   theorem2_q05_q50_q95=np.quantile(P[:, 1], [.05, .5, .95]).tolist(),
                   theorem2_power80_q05_q50_q95=np.quantile(P[:, 2], [.05, .5, .95]).tolist(),
                   ratio_mean=float((P[:, 1] / P[:, 0]).mean()), raw=P.tolist()),
              open(os.path.join(RES, 'crowding_posterior.json'), 'w'), indent=1)

if PART in ('plan', 'all'):
    rows = []
    for m_s in (100, 200, 400, 800, 1600, 3200, 6400):
        mm = np.full(len(p_eb), m_s)
        b = crowding_ceiling(p_eb, mm, K, rng=np.random.default_rng(m_s), t_grid=TG, r_mult=(1, 2, 4, 8),
                             r_cap=160, N_sel=1500, N_eval=6000)
        rows.append(dict(m=m_s, theorem1=float(np_ceiling(p_eb, mm, K).sum()), theorem2=float(b.sum())))
        print(rows[-1], f'{time.time()-t0:.0f}s', flush=True)
    pd.DataFrame(rows).to_csv(os.path.join(RES, 'crowding_planning.csv'), index=False)
print('done', f'{time.time()-t0:.0f}s')
