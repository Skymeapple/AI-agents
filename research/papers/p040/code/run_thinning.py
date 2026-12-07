"""Round 3 (reviewer r2 M2): a within-process test that separates headcount n from exposure m.
For each of the 18 processes we thin the realised data in two ways, holding the agenda and k fixed:
  'participants': keep a random fraction f of participants (n and m both scale by f);
  'votes'       : keep every participant, drop each cast vote independently w.p. 1-f (m scales by f, n ~fixed).
Agreement level, agenda and topic are held fixed within a process, so the confounds of the
cross-process regression (CCAI's high agreement, march-on's leverage) cannot drive the result.
For each thinned data set: bootstrap stability (B=200 participant resamples) at the process's k,
and the IUT seat test.  Fixed-effects regression: log(contested/seat) ~ log m + log n + process FE.
Outputs ../results/thinning.csv, thinning.json"""
import os, sys, glob, json, time, warnings
warnings.filterwarnings('ignore')
import numpy as np, pandas as pd
sys.path.insert(0, os.path.dirname(__file__))
from constlib import load_ccai, load_polis
from certify import bootstrap_scores, make_score, seat_test
HERE = os.path.dirname(os.path.abspath(__file__)); DATA = os.path.join(HERE, '..', 'data'); RES = os.path.join(HERE, '..', 'results')
B = int(os.environ.get('BT', 200))
t0 = time.time()
procs = []
for d in sorted(glob.glob(os.path.join(DATA, 'openData', '*'))):
    pvf, cmf = os.path.join(d, 'participants-votes.csv'), os.path.join(d, 'comments.csv')
    if not os.path.exists(pvf):
        continue
    Vd, _ = load_polis(pvf, cmf, min_votes=7, min_seen=10)
    if Vd.shape[0] < 100 or Vd.shape[1] < 40:
        continue
    procs.append((os.path.basename(d), Vd))
Vc, _, _ = load_ccai(os.path.join(DATA, 'ccai')); procs.append(('CCAI', Vc))
rng = np.random.default_rng(77)
rows = []
for name, V in procs:
    n0, M = V.shape
    k = 58 if name == 'CCAI' else int(np.clip(round(0.2 * M), 10, 58))
    for design in ('participants', 'votes'):
        for f in (0.25, 0.5, 1.0):
            if f == 1.0 and design == 'votes':
                continue
            for rep in range(1 if f == 1.0 else 3):
                if design == 'participants':
                    W = V[rng.random(n0) < f] if f < 1 else V
                else:
                    W = V.copy(); W[(rng.random(V.shape) >= f) & ~np.isnan(V)] = np.nan
                S = ~np.isnan(W)
                W = W[S.sum(1) > 0]; S = ~np.isnan(W)
                full, T = bootstrap_scores(W, make_score('av', 'seen'), B, np.random.default_rng(rep))
                top = np.argsort(-T, axis=1, kind='stable')[:, :k]
                pi = np.zeros(M); np.add.at(pi, top.ravel(), 1); pi /= B
                st = seat_test(full, T, k, m=np.maximum(S.sum(0), 1))
                rows.append(dict(process=name, design=design, f=f, rep=rep, n=int(W.shape[0]), M=M, k=k,
                                 m_median=float(np.median(S.sum(0))), agree_share=float((W == 1).sum() / S.sum()),
                                 contested=int(((pi > .05) & (pi < .95)).sum()), stable_in=int((pi >= .95).sum()),
                                 seat_bonf_in=int(st['cin'].sum())))
    print(name, rows[-1], f'{time.time()-t0:.0f}s', flush=True)
df = pd.DataFrame(rows)
df['contested_per_seat'] = df.contested / df.k
df.to_csv(os.path.join(RES, 'thinning.csv'), index=False)
# fixed-effects OLS with process-clustered SEs
d = df[df.contested > 0].copy()
P = pd.get_dummies(d.process).to_numpy(float)
X = np.column_stack([np.log(d.m_median), np.log(d.n), P])
y = np.log(d.contested_per_seat.to_numpy())
b, *_ = np.linalg.lstsq(X, y, rcond=None)
r = y - X @ b
XtXi = np.linalg.pinv(X.T @ X)
meat = np.zeros((X.shape[1],) * 2)
for g in d.process.unique():
    ix = (d.process == g).to_numpy()
    sg = X[ix].T @ r[ix]; meat += np.outer(sg, sg)
G = d.process.nunique()
Vc_ = XtXi @ meat @ XtXi * G / (G - 1)
se = np.sqrt(np.diag(Vc_))[:2]
out = dict(B=B, n_rows=int(len(d)), dropped_zero_contested=int((df.contested == 0).sum()),
           fe_coef_log_m=float(b[0]), fe_t_log_m=float(b[0] / se[0]), fe_coef_log_n=float(b[1]), fe_t_log_n=float(b[1] / se[1]))
# per-process slope vs log m (votes design only, n fixed) and matched comparison at equal f
sl = []
for g, h in df.groupby('process'):
    hv = h[(h.design == 'votes') | (h.f == 1.0)]
    hv = hv[hv.contested > 0]
    if len(hv) >= 3:
        sl.append(np.polyfit(np.log(hv.m_median), np.log(hv.contested_per_seat), 1)[0])
out['per_process_slope_votes_design'] = dict(median=float(np.median(sl)), q25=float(np.percentile(sl, 25)),
                                             q75=float(np.percentile(sl, 75)), n_negative=int(np.sum(np.array(sl) < 0)), n=len(sl))
mt = df[df.f < 1].groupby(['process', 'f', 'design']).contested_per_seat.mean().unstack()
out['matched_ratio_participants_over_votes'] = dict(median=float((mt.participants / mt.votes).median()),
                                                    q25=float((mt.participants / mt.votes).quantile(.25)),
                                                    q75=float((mt.participants / mt.votes).quantile(.75)))
out['runtime_sec'] = time.time() - t0
json.dump(out, open(os.path.join(RES, 'thinning.json'), 'w'), indent=1)
print(json.dumps(out, indent=1))
