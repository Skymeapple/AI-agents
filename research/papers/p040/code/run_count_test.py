"""Round 4: the exact count seat test (count_test.py, Proposition 5): CCAI, openData, planning
comparison with rank intervals and the IUT seat test, size at least-favourable and crowded
configurations, and a participant-level dependence stress test.
Outputs ../results/count_test.json, count_planning.csv, count_size.csv, count_opendata.csv"""
import os, sys, glob, json, time, warnings
warnings.filterwarnings('ignore')
import numpy as np, pandas as pd
sys.path.insert(0, os.path.dirname(__file__))
from constlib import load_ccai, load_polis
from certify import certify, seat_test, np_ceiling
from count_test import count_seat_test
HERE = os.path.dirname(os.path.abspath(__file__)); DATA = os.path.join(HERE, '..', 'data'); RES = os.path.join(HERE, '..', 'results')
K = 58; t0 = time.time(); out = {}
V, cm, _ = load_ccai(os.path.join(DATA, 'ccai'))
S = ~np.isnan(V); seen = S.sum(0); ag = (V == 1).sum(0); dec = ((V == 1) | (V == -1)).sum(0)
cc = json.load(open(os.path.join(RES, 'certify_ccai.json')))
al, be = cc['ccai_eb_prior']['alpha'], cc['ccai_eb_prior']['beta']
p_eb = (ag + al) / (seen + al + be); M = len(ag)

# ---------------- CCAI
res = {}
for nm, (x, m) in (('av|seen', (ag, seen)), ('av|decided', (ag, dec))):
    res[nm] = {}
    for cal in ('markov', 'binom'):
        r = count_seat_test(x, m, K, calib=cal, out_claims=True)
        res[nm][cal] = dict(cert_in=int(r['cin'].sum()), cert_out=int(r['cout'].sum()),
                            k_curve={kk: int(count_seat_test(x, m, kk, calib=cal)['cin'].sum()) for kk in (10, 20, 30, 100, 150)})
out['ccai'] = res; print(res, flush=True)

# ---------------- openData
od = pd.read_csv(os.path.join(RES, 'certify_opendata.csv')).set_index('conversation')
rows = []
for d in sorted(glob.glob(os.path.join(DATA, 'openData', '*'))):
    pvf, cmf = os.path.join(d, 'participants-votes.csv'), os.path.join(d, 'comments.csv')
    if not os.path.exists(pvf):
        continue
    Vd, _ = load_polis(pvf, cmf, min_votes=7, min_seen=10)
    if Vd.shape[0] < 100 or Vd.shape[1] < 40:
        continue
    nm = os.path.basename(d); k = int(od.loc[nm, 'k'])
    x = (Vd == 1).sum(0); m = (~np.isnan(Vd)).sum(0)
    rows.append(dict(conversation=nm, k=k, m_median=float(np.median(m)),
                     count_markov_in=int(count_seat_test(x, m, k, calib='markov')['cin'].sum()),
                     count_binom_in=int(count_seat_test(x, m, k, calib='binom')['cin'].sum()),
                     seat_bonf_in=int(od.loc[nm, 'seat_bonf_in']), rank_marginal_in=int(od.loc[nm, 'cert_in_marginal'])))
rows.append(dict(conversation='CCAI', k=K, m_median=float(np.median(seen)), count_markov_in=res['av|seen']['markov']['cert_in'],
                 count_binom_in=res['av|seen']['binom']['cert_in'], seat_bonf_in=0, rank_marginal_in=0))
odc = pd.DataFrame(rows); odc.to_csv(os.path.join(RES, 'count_opendata.csv'), index=False)
out['opendata_totals'] = odc[['count_markov_in', 'count_binom_in', 'seat_bonf_in', 'rank_marginal_in']].sum().astype(int).to_dict()
print(odc.to_string(), flush=True)

# ---------------- planning comparison (same design as run_certify.py's planning simulation, new seed)
rng = np.random.default_rng(55); tin = np.zeros(M, bool); tin[np.argsort(-p_eb)[:K]] = True; plan = []
for m_s in (100, 200, 400, 800, 1600, 3200, 6400):
    mm = np.full(M, m_s)
    for rep in range(10):
        x = rng.binomial(m_s, p_eb); ph = x / m_s
        T = rng.binomial(m_s, np.broadcast_to(ph, (400, M))) / m_s
        r = certify(None, None, K, T=T, full=ph, mode='marginal', m=mm)
        sb = seat_test(ph, T, K, m=mm)['cin']
        cmk = count_seat_test(x, mm, K, calib='markov')['cin']; cbn = count_seat_test(x, mm, K, calib='binom')['cin']
        plan.append(dict(m=m_s, rep=rep, rank_in=int(r['cin'].sum()), rank_false=int((r['cin'] & ~tin).sum()),
                         seat_in=int(sb.sum()), seat_false=int((sb & ~tin).sum()),
                         count_markov_in=int(cmk.sum()), count_markov_false=int((cmk & ~tin).sum()),
                         count_binom_in=int(cbn.sum()), count_binom_false=int((cbn & ~tin).sum()),
                         ceiling=float(np_ceiling(p_eb, mm, K).sum())))
    print(m_s, pd.DataFrame(plan)[lambda d: d.m == m_s].mean().round(2).to_dict(), f'{time.time()-t0:.0f}s', flush=True)
pl = pd.DataFrame(plan); pl.to_csv(os.path.join(RES, 'count_planning.csv'), index=False)
out['planning_mean'] = pl.groupby('m').mean().round(2).reset_index().to_dict('records')
out['planning_sd'] = pl.groupby('m').std().round(2).reset_index().to_dict('records')

# ---------------- size: least-favourable (k+1 tied) and crowded configurations, independent statements
rng = np.random.default_rng(31); sz = []
for (Mz, kz) in ((100, 20), (275, 58)):
    for p0 in (0.6, 0.9):
        for m_s in (30, 100, 400):
            for config in ('tied', 'crowded'):
                p = np.full(Mz, p0 - 0.25)
                p[:kz + 1] = p0
                if config == 'crowded':
                    p[kz + 1:3 * kz + 1] = p0 - 0.01
                mm = np.full(Mz, m_s); fr = {'markov': [], 'binom': []}; anyf = {'markov': 0, 'binom': 0}
                R = 300
                for rep in range(R):
                    x = rng.binomial(m_s, p)
                    for cal in fr:
                        ci = count_seat_test(x, mm, kz, calib=cal)['cin']
                        fr[cal].append(ci[:kz + 1].mean()); anyf[cal] += int(ci[:kz + 1].any())
                for cal in fr:
                    sz.append(dict(M=Mz, k=kz, p0=p0, m=m_s, config=config, calib=cal, per_tied_rate=float(np.mean(fr[cal])),
                                   any_false=anyf[cal] / R, reps=R))
    print('size', Mz, f'{time.time()-t0:.0f}s', flush=True)

# ---------------- dependence stress test: participant random effects (logistic), random exposure
rng = np.random.default_rng(32)
for sd_u in (0.0, 1.0, 2.0):
    Np, Mz, kz, seen_pp = 1000, 100, 20, 30
    beta_s = np.full(Mz, -0.5); beta_s[:kz + 1] = 1.5
    fr = {'markov': [], 'binom': []}; R = 300
    for rep in range(R):
        u = rng.normal(0, sd_u, Np)
        E = np.zeros((Np, Mz), bool)
        for i in range(Np):
            E[i, rng.choice(Mz, seen_pp, replace=False)] = True
        P = 1 / (1 + np.exp(-(u[:, None] + beta_s[None, :])))
        Y = (rng.random((Np, Mz)) < P) & E
        x = Y.sum(0); m = E.sum(0)
        for cal in fr:
            fr[cal].append(count_seat_test(x, m, kz, calib=cal)['cin'][:kz + 1].mean())
    for cal in fr:
        sz.append(dict(M=Mz, k=kz, p0=None, m=Np * seen_pp / Mz, config=f'participant_RE_sd{sd_u}', calib=cal,
                       per_tied_rate=float(np.mean(fr[cal])), any_false=None, reps=R))
    print('dependence', sd_u, f'{time.time()-t0:.0f}s', flush=True)
szd = pd.DataFrame(sz); szd.to_csv(os.path.join(RES, 'count_size.csv'), index=False)
out['size_max_per_tied'] = szd.groupby('calib').per_tied_rate.max().to_dict()
out['runtime_sec'] = time.time() - t0
json.dump(out, open(os.path.join(RES, 'count_test.json'), 'w'), indent=1, default=float)
print(szd.to_string())
