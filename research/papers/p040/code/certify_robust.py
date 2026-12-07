"""Robustness of the exposure law and design-neutral view of designer disagreement.
Usage: python3 certify_robust.py (after run_certify.py, run_ccai.py) -> ../results/certify_robust.json"""
import json, os, sys, warnings
warnings.filterwarnings("ignore")
import numpy as np, pandas as pd
from scipy.stats import spearmanr
sys.path.insert(0, os.path.dirname(__file__))
from constlib import load_ccai, design_space, run_design
HERE = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(HERE, '..', 'results'); DATA = os.path.join(HERE, '..', 'data')
od = pd.read_csv(os.path.join(RES, 'certify_opendata.csv'))
out = {}

def ols(df, y, xs):
    X = np.column_stack([np.ones(len(df))] + [np.log(df[x]) for x in xs])
    Y = np.log(df[y].values)
    b, *_ = np.linalg.lstsq(X, Y, rcond=None)
    r = Y - X @ b
    s2 = r @ r / (len(Y) - X.shape[1])
    se = np.sqrt(np.diag(s2 * np.linalg.inv(X.T @ X)))
    return dict(coef=dict(zip(['const'] + xs, b.round(4).tolist())), t=dict(zip(['const'] + xs, (b / se).round(2).tolist())),
                n=int(len(Y)), r2=float(1 - r @ r / ((Y - Y.mean()) @ (Y - Y.mean()))))

variants = {
    'all18': od,
    'no_marchon': od[od.conversation != 'march-on.operation-marchin-orders'],
    'one_austria': od[~od.conversation.str.startswith('austria') | (od.conversation == 'austria-climate.9xnndurbfm.2022-07-07')],
    'no_ccai': od[od.conversation != 'CCAI'],
}
for name, df in variants.items():
    out[name] = dict(ols_contested_per_seat=ols(df, 'contested_per_seat', ['n', 'm_median']),
                     ols_contested_per_seat_with_agree=ols(df.assign(dis=1 - df.agree_share), 'contested_per_seat', ['n', 'm_median', 'dis']),
                     spearman_contested_vs_m=float(spearmanr(df.m_median, df.contested_per_seat)[0]),
                     spearman_contested_vs_n=float(spearmanr(df.n, df.contested_per_seat)[0]),
                     spearman_contested_vs_m_p=float(spearmanr(df.m_median, df.contested_per_seat)[1]),
                     spearman_contested_vs_n_p=float(spearmanr(df.n, df.contested_per_seat)[1]))
# partial Spearman: contested ~ m | n
from scipy.stats import rankdata
def partial_spearman(x, y, z):
    rx, ry, rz = rankdata(x), rankdata(y), rankdata(z)
    ex = rx - np.polyval(np.polyfit(rz, rx, 1), rz); ey = ry - np.polyval(np.polyfit(rz, ry, 1), rz)
    return float(np.corrcoef(ex, ey)[0, 1])
out['partial_spearman_contested_m_given_n'] = partial_spearman(od.m_median, od.contested_per_seat, od.n)
out['partial_spearman_contested_n_given_m'] = partial_spearman(od.n, od.contested_per_seat, od.m_median)
out['loglog_M_on_n_all18'] = np.polyfit(np.log(od.n), np.log(od.M), 1).round(3).tolist()

# design-neutral: are designer disagreements on statements the votes leave contested?
st = pd.read_csv(os.path.join(RES, 'certify_ccai_statements.csv'))
V, cm, _ = load_ccai(os.path.join(DATA, 'ccai'))
pi = st.set_index(st.comment_id.astype(str)).loc[cm['comment-id'].astype(str), 'boot_top58'].to_numpy()
contested = (pi > 0.05) & (pi < 0.95)
D = design_space(); cache = {}
W = np.zeros((len(D), V.shape[1]), bool)
for i, d in enumerate(D):
    W[i, run_design(V, d, 58, cache, seed=0)] = True
fam = [d['family'] for d in D]
cons = [i for i, f in enumerate(fam) if f == 'consensus']
for nm, idx in (('consensus', cons), ('all', list(range(len(D))))):
    tot = cont = stab_in = 0
    for a in idx:
        for b in idx:
            if a < b:
                dif = W[a] ^ W[b]
                tot += dif.sum(); cont += (dif & contested).sum(); stab_in += (dif & (pi >= .95)).sum()
    out[f'designer_disagreement_{nm}'] = dict(share_on_contested=float(cont / tot), share_on_stable_in=float(stab_in / tot),
                                              share_on_stable_out=float(1 - (cont + stab_in) / tot))
out['contested_band_size'] = int(contested.sum())
out['union_consensus_designs'] = int(W[cons].any(0).sum())
out['union_consensus_in_contested'] = int((W[cons].any(0) & contested).sum())
out['stable_in_av'] = int((pi >= .95).sum())
out['stable_in_av_included_by_all_consensus'] = int(((pi >= .95) & W[cons].all(0)).sum())
out['stable_in_av_excluded_by_some_design'] = int(((pi >= .95) & ~W.all(0)).sum())
json.dump(out, open(os.path.join(RES, 'certify_robust.json'), 'w'), indent=1)
print(json.dumps(out, indent=1))

# ======================================================= round 3 additions (reviewer r2 M2, M3, m7)
import numpy.linalg as la
def ols_full(df, y, xs, hc3=True):
    X = np.column_stack([np.ones(len(df))] + [np.log(df[x]) if x != 'kM' else np.log(df.k / df.M) for x in xs])
    Y = np.log(df[y].values)
    XtXi = la.inv(X.T @ X); b = XtXi @ X.T @ Y; r = Y - X @ b
    h = np.einsum('ij,jk,ik->i', X, XtXi, X)
    s2 = r @ r / (len(Y) - X.shape[1])
    se = np.sqrt(np.diag(s2 * XtXi))
    se3 = np.sqrt(np.diag(XtXi @ (X.T * (r / (1 - h)) ** 2) @ X @ XtXi))
    cook = r ** 2 / (X.shape[1] * s2) * h / (1 - h) ** 2
    return dict(coef=dict(zip(['const'] + xs, b.round(4).tolist())), t=dict(zip(['const'] + xs, (b / se).round(2).tolist())),
                t_hc3=dict(zip(['const'] + xs, (b / se3).round(2).tolist())), n=int(len(Y)),
                max_leverage=dict(zip(df.conversation, h.round(3).tolist())), cooks_d=dict(zip(df.conversation, cook.round(3).tolist())))
od2 = od.copy()
r3 = {}
r3['all18_hc3'] = ols_full(od2, 'contested_per_seat', ['n', 'm_median'])
both = od2[~od2.conversation.isin(['CCAI', 'march-on.operation-marchin-orders'])]
r3['drop_ccai_and_marchon'] = dict(ols=ols_full(both, 'contested_per_seat', ['n', 'm_median']),
                                   spearman_m=list(map(float, spearmanr(both.m_median, both.contested_per_seat))),
                                   spearman_n=list(map(float, spearmanr(both.n, both.contested_per_seat))))
r3['all18_with_kM'] = ols_full(od2, 'contested_per_seat', ['n', 'm_median', 'kM'])
r3['all18_with_kM_and_disagree'] = ols_full(od2.assign(dis=1 - od2.agree_share), 'contested_per_seat', ['n', 'm_median', 'kM', 'dis'])
loo = []
for c in od2.conversation:
    rr = ols_full(od2[od2.conversation != c], 'contested_per_seat', ['n', 'm_median'])
    loo.append((c, rr['t']['m_median'], rr['coef']['m_median']))
r3['leave_one_out_t_log_m'] = dict(min=float(min(x[1] for x in loo)), max=float(max(x[1] for x in loo)), detail=loo)
r3['kM_range'] = [float((od2.k / od2.M).min()), float((od2.k / od2.M).max())]
# zero-parameter theory index: kappa = f(q) sqrt(q(1-q)/m) M/k
r3['spearman_contested_vs_kappa'] = list(map(float, spearmanr(od2.kappa, od2.contested_per_seat)))
r3['spearman_contested_vs_kappa_drop_both'] = list(map(float, spearmanr(both.kappa, both.contested_per_seat)))
out['round3_exposure_law'] = r3

# ---- baselines for "designer disagreement falls on contested statements" (reviewer r2 M3)
full_av = st.set_index(st.comment_id.astype(str)).loc[cm['comment-id'].astype(str), 'agree_seen'].to_numpy()
rank = np.empty(len(full_av), int); rank[np.argsort(-full_av, kind='stable')] = np.arange(len(full_av))
cont_by_rank = contested[np.argsort(-full_av, kind='stable')]
# (i) rank-window baseline: contested share among statements within +-10 ranks of each disagreement statement
tot = 0; acc = 0.0
for a in cons:
    for b in cons:
        if a < b:
            for s in np.where(W[a] ^ W[b])[0]:
                lo_, hi_ = max(0, rank[s] - 10), min(len(rank), rank[s] + 11)
                acc += cont_by_rank[lo_:hi_].mean(); tot += 1
base_window = acc / tot
# (ii) noise-perturbation baseline matched to the designer-swap distance of the consensus family
top_av = np.zeros(len(full_av), bool); top_av[np.argsort(-full_av, kind='stable')[:58]] = True
dsw = np.mean([1 - (W[a] & W[b]).sum() / (W[a] | W[b]).sum() for a in cons for b in cons if a < b])
rngb = np.random.default_rng(99)
def perturbed_sets(sig, R=72):
    out_ = np.zeros((R, len(full_av)), bool)
    for r in range(R):
        out_[r, np.argsort(-(full_av + rngb.normal(0, sig, len(full_av))))[:58]] = True
    return out_
best = None
for sig in np.linspace(0.005, 0.08, 31):
    P_ = perturbed_sets(sig)
    dd = np.mean([1 - (P_[a] & P_[b]).sum() / (P_[a] | P_[b]).sum() for a in range(len(P_)) for b in range(a + 1, len(P_))])
    if best is None or abs(dd - dsw) < abs(best[1] - dsw):
        best = (sig, dd, P_)
sig, dd, P_ = best
tot = cont = stin = 0
for a in range(len(P_)):
    for b in range(a + 1, len(P_)):
        dif = P_[a] ^ P_[b]; tot += dif.sum(); cont += (dif & contested).sum(); stin += (dif & (pi >= .95)).sum()
out['round3_disagreement_baselines'] = dict(observed_consensus=out['designer_disagreement_consensus'],
    rank_window_pm10_contested_share=float(base_window),
    noise_matched=dict(sigma=float(sig), jaccard_distance=float(dd), target_designer_distance=float(dsw),
                       share_on_contested=float(cont / tot), share_on_stable_in=float(stin / tot)))
json.dump(out, open(os.path.join(RES, 'certify_robust.json'), 'w'), indent=1)
print(json.dumps({k: v for k, v in out.items() if k.startswith('round3')}, indent=1, default=str)[:4000])
