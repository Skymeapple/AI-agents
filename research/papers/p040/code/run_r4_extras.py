"""Round 4 (reviewer r3): smaller analyses requested in review.
 (1) m9: kappa without the M/k factor vs contested/M; m alone on the 16-process subset.
 (2) Sec. 7 weakness: uncertainty for the designer-vs-noise comparison (4.0% vs 1.8%), and a
     heteroscedastic (SE-scaled) noise baseline.
 (3) M4: exact finite-sample variant of the seat test (one-sided Fisher exact tests, Bonferroni k),
     and Mogstad et al.'s tau-best set size (complement of simultaneous cert-out).
 (4) Sec. 7 weakness: the thinning regression with a floored stability (Agresti-Coull-smoothed
     rates inside each bootstrap), replicating run_thinning.py's thinned data sets exactly.
Outputs ../results/r4_extras.json, r4_thinning_floor.csv"""
import os, sys, glob, json, time, warnings
warnings.filterwarnings('ignore')
import numpy as np, pandas as pd
from scipy.stats import spearmanr, fisher_exact, norm
sys.path.insert(0, os.path.dirname(__file__))
from constlib import load_ccai, load_polis, design_space, run_design
HERE = os.path.dirname(os.path.abspath(__file__)); DATA = os.path.join(HERE, '..', 'data'); RES = os.path.join(HERE, '..', 'results')
t0 = time.time(); out = {}

# ------------------------------------------------------------------ (1) kappa without M/k
od = pd.read_csv(os.path.join(RES, 'certify_opendata.csv'))
od['kappa0'] = od.density_at_cutoff * np.sqrt(od.cutoff * (1 - od.cutoff) / od.m_median)
od['contested_per_M'] = od.contested / od.M
sub = od[~od.conversation.isin(['CCAI', 'march-on.operation-marchin-orders'])]
out['kappa_noMk'] = dict(
    all18=list(map(float, spearmanr(od.kappa0, od.contested_per_M))),
    drop_both16=list(map(float, spearmanr(sub.kappa0, sub.contested_per_M))),
    m_alone_drop_both16=list(map(float, spearmanr(sub.m_median, sub.contested_per_M))),
    m_alone_all18=list(map(float, spearmanr(od.m_median, od.contested_per_M))))
print(out['kappa_noMk'], flush=True)

# ------------------------------------------------------------------ (2) designer vs noise, with uncertainty
V, cm, _ = load_ccai(os.path.join(DATA, 'ccai'))
S = ~np.isnan(V); seen = S.sum(0); ag = (V == 1).sum(0)
st = pd.read_csv(os.path.join(RES, 'certify_ccai_statements.csv'))
key = st.set_index(st.comment_id.astype(str)).loc[cm['comment-id'].astype(str)]
pi = key.boot_top58.to_numpy(); full_av = key.agree_seen.to_numpy()
contested = (pi > .05) & (pi < .95); stin = pi >= .95
D = design_space(); cache = {}
W = np.zeros((len(D), V.shape[1]), bool)
for i, d in enumerate(D):
    W[i, run_design(V, d, 58, cache, seed=0)] = True
cons = [i for i, d in enumerate(D) if d['family'] == 'consensus']
Wc = W[cons]

def shares(Sets):
    R = len(Sets); tot = c = si = 0
    for a in range(R):
        for b in range(a + 1, R):
            dif = Sets[a] ^ Sets[b]; tot += dif.sum(); c += (dif & contested).sum(); si += (dif & stin).sum()
    return si / tot, c / tot

def jd(Sets):
    R = len(Sets)
    return np.mean([1 - (Sets[a] & Sets[b]).sum() / (Sets[a] | Sets[b]).sum() for a in range(R) for b in range(a + 1, R)])

obs_si, obs_c = shares(Wc); dsw = jd(Wc)
rng = np.random.default_rng(404)
# design bootstrap (resample the 72 designs with replacement; pairs of identical copies contribute nothing)
boot_obs = np.array([shares(Wc[rng.integers(0, len(Wc), len(Wc))])[0] for _ in range(300)])
se_av = np.sqrt(np.clip(full_av * (1 - full_av), 1e-4, None) / seen)

def noise_sets(scale, hetero, R=72):
    out_ = np.zeros((R, len(full_av)), bool)
    for r in range(R):
        sd = scale * se_av if hetero else scale
        out_[r, np.argsort(-(full_av + rng.normal(0, 1, len(full_av)) * sd))[:58]] = True
    return out_

res2 = dict(observed_stable_in_share=float(obs_si), observed_contested_share=float(obs_c), designer_distance=float(dsw),
            observed_design_bootstrap_q025_q975=np.quantile(boot_obs, [.025, .975]).tolist())
for nm, hetero, grid in (('homoscedastic', False, np.linspace(0.005, 0.06, 23)), ('se_scaled', True, np.linspace(0.1, 2.0, 39))):
    best = min(grid, key=lambda s_: abs(np.mean([jd(noise_sets(s_, hetero, 24)) for _ in range(2)]) - dsw))
    draws = np.array([shares(noise_sets(best, hetero)) + (jd(noise_sets(best, hetero, 24)),) for _ in range(200)])
    res2[nm] = dict(scale=float(best), mean_distance=float(draws[:, 2].mean()),
                    stable_in_share_mean=float(draws[:, 0].mean()),
                    stable_in_share_q025_q975=np.quantile(draws[:, 0], [.025, .975]).tolist(),
                    contested_share_mean=float(draws[:, 1].mean()),
                    p_noise_ge_observed=float(np.mean(draws[:, 0] >= obs_si)))
out['designer_vs_noise'] = res2
print(res2, f'{time.time()-t0:.0f}s', flush=True)

# ------------------------------------------------------------------ (3) exact seat test (Fisher), tau-best
k = 58; M = len(ag); alpha = .05
order = np.argsort(-full_av)
cin = 0; best_count = []
for s in order[:90]:
    pv = np.array([fisher_exact([[ag[s], seen[s] - ag[s]], [ag[j], seen[j] - ag[j]]], alternative='greater')[1]
                   for j in range(M) if j != s])
    nsig = int((pv < alpha / k).sum())       # competitors s significantly beats at level alpha/k
    best_count.append(nsig)
    cin += int(nsig >= M - k)                 # i.e. at most k-1 competitors not beaten
cc = json.load(open(os.path.join(RES, 'certify_ccai.json')))['ccai']['av|seen']
out['exact_seat_test'] = dict(cert_in=cin, max_competitors_beaten=int(max(best_count)), needed=M - k,
                              note='one-sided Fisher exact per pair at alpha/k, statements treated as independent samples')
out['tau_best_set_size_tau58'] = int(M - cc['simultaneous']['cert_out'])
print(out['exact_seat_test'], out['tau_best_set_size_tau58'], f'{time.time()-t0:.0f}s', flush=True)

# ------------------------------------------------------------------ (4) thinning with floored stability
procs = []
for d in sorted(glob.glob(os.path.join(DATA, 'openData', '*'))):
    pvf, cmf = os.path.join(d, 'participants-votes.csv'), os.path.join(d, 'comments.csv')
    if not os.path.exists(pvf):
        continue
    Vd, _ = load_polis(pvf, cmf, min_votes=7, min_seen=10)
    if Vd.shape[0] < 100 or Vd.shape[1] < 40:
        continue
    procs.append((os.path.basename(d), Vd))
procs.append(('CCAI', V))
rngt = np.random.default_rng(77); B = 200; rows = []
for name, Vp in procs:
    n0, Mp = Vp.shape
    kp = 58 if name == 'CCAI' else int(np.clip(round(0.2 * Mp), 10, 58))
    for design in ('participants', 'votes'):
        for f in (0.25, 0.5, 1.0):
            if f == 1.0 and design == 'votes':
                continue
            for rep in range(1 if f == 1.0 else 3):
                if design == 'participants':
                    Wt = Vp[rngt.random(n0) < f] if f < 1 else Vp
                else:
                    Wt = Vp.copy(); Wt[(rngt.random(Vp.shape) >= f) & ~np.isnan(Vp)] = np.nan
                St = ~np.isnan(Wt); Wt = Wt[St.sum(1) > 0]; St = ~np.isnan(Wt)
                A = (Wt == 1).astype(float); Sf = St.astype(float); n = Wt.shape[0]
                a_full, s_full = A.sum(0), Sf.sum(0)
                full_raw = np.divide(a_full, s_full, out=np.zeros(Mp), where=s_full > 0)
                rb = np.random.default_rng(rep)
                Traw = np.empty((B, Mp)); Tac = np.empty((B, Mp))
                for b in range(B):
                    idx = rb.integers(0, n, n)
                    ab, sb = A[idx].sum(0), Sf[idx].sum(0)
                    Traw[b] = np.where(sb > 0, ab / np.maximum(sb, 1), full_raw)
                    Tac[b] = (ab + 2) / (sb + 4)
                r_ = dict(process=name, design=design, f=f, rep=rep, n=n, M=Mp, k=kp, m_median=float(np.median(s_full)))
                for nm, T in (('raw', Traw), ('ac', Tac)):
                    top = np.argsort(-T, axis=1, kind='stable')[:, :kp]
                    p_ = np.zeros(Mp); np.add.at(p_, top.ravel(), 1); p_ /= B
                    r_[f'contested_{nm}'] = int(((p_ > .05) & (p_ < .95)).sum()); r_[f'stable_in_{nm}'] = int((p_ >= .95).sum())
                rows.append(r_)
    print(name, rows[-1], f'{time.time()-t0:.0f}s', flush=True)
df = pd.DataFrame(rows)
df.to_csv(os.path.join(RES, 'r4_thinning_floor.csv'), index=False)

def fe(df, col):
    d = df[df[col] > 0].copy()
    P = pd.get_dummies(d.process).to_numpy(float)
    X = np.column_stack([np.log(d.m_median), np.log(d.n), P]); y = np.log(d[col] / d.k).to_numpy()
    b, *_ = np.linalg.lstsq(X, y, rcond=None); r = y - X @ b
    XtXi = np.linalg.pinv(X.T @ X); meat = np.zeros((X.shape[1],) * 2)
    for g in d.process.unique():
        ix = (d.process == g).to_numpy(); sg = X[ix].T @ r[ix]; meat += np.outer(sg, sg)
    G = d.process.nunique(); se = np.sqrt(np.diag(XtXi @ meat @ XtXi * G / (G - 1)))[:2]
    sl = []
    for g, h in d.groupby('process'):
        hv = h[(h.design == 'votes') | (h.f == 1.0)]
        if len(hv) >= 3:
            sl.append(np.polyfit(np.log(hv.m_median), np.log(hv[col] / hv.k), 1)[0])
    return dict(n_rows=int(len(d)), coef_log_m=float(b[0]), t_log_m=float(b[0] / se[0]), coef_log_n=float(b[1]),
                t_log_n=float(b[1] / se[1]), per_process_slope_median=float(np.median(sl)), n_negative=int(np.sum(np.array(sl) < 0)), n_proc=len(sl))
out['thinning_floor'] = dict(raw=fe(df, 'contested_raw'), ac_floor=fe(df, 'contested_ac'),
    ccai_stable_in_raw_f025=df[(df.process == 'CCAI') & (df.f == .25)].groupby('design').stable_in_raw.mean().to_dict(),
    ccai_stable_in_ac_f025=df[(df.process == 'CCAI') & (df.f == .25)].groupby('design').stable_in_ac.mean().to_dict(),
    ccai_stable_in_full=dict(raw=int(df[(df.process == 'CCAI') & (df.f == 1)].stable_in_raw.iloc[0]),
                             ac=int(df[(df.process == 'CCAI') & (df.f == 1)].stable_in_ac.iloc[0])))
out['runtime_sec'] = time.time() - t0
json.dump(out, open(os.path.join(RES, 'r4_extras.json'), 'w'), indent=1, default=float)
print(json.dumps(out['thinning_floor'], indent=1, default=float))
