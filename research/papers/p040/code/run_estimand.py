"""Round 3 (reviewer r2 M5): a conditional-on-participants estimand.
Target: theta^R_s = share of the N realised CCAI participants who would agree with s had they
been shown it ("what these 1,002 people chose").  No participant resampling: the only
uncertainty is the votes that were never cast (each participant saw ~35 of 275 statements).
  A. exchangeable (MCAR) finite-population imputation: unseen agree count ~ beta-binomial
     posterior predictive (empirical-Bayes prior); compared with the matching superpopulation
     posterior theta_s ~ Beta, which isolates the finite-population correction.
  B. MAR given participants' other votes: proper multiple imputation with a per-statement
     L2 logistic model on participant covariates (overall agree rate, log #votes, 6 SVD
     components of the observed matrix); viewers bootstrapped per draw.
Outputs ../results/estimand_ccai.json, estimand_ccai_statements.csv"""
import os, sys, json, time, warnings
warnings.filterwarnings('ignore')
import numpy as np, pandas as pd
from scipy.stats import betabinom
from scipy.optimize import minimize
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_auc_score, log_loss
sys.path.insert(0, os.path.dirname(__file__))
from constlib import load_ccai
HERE = os.path.dirname(os.path.abspath(__file__)); RES = os.path.join(HERE, '..', 'results')
t0 = time.time()
V, cm, _ = load_ccai(os.path.join(HERE, '..', 'data', 'ccai'))
N, M = V.shape; K = 58
S = ~np.isnan(V); Y = (V == 1)
m = S.sum(0); a = (Y & S).sum(0)
nll = lambda th: -betabinom.logpmf(a, m, *np.exp(th)).sum()
al, be = np.exp(minimize(nll, [np.log(5), 0.0], method='Nelder-Mead').x)
out = dict(N=int(N), M=int(M), k=K, median_m=float(np.median(m)), median_seen_fraction=float(np.median(m / N)),
           fpc_sd_factor_median=float(np.median(np.sqrt(1 - m / N))))

def classify(draws):
    top = np.argsort(-draws, axis=1)[:, :K]
    pi = np.zeros(M); np.add.at(pi, top.ravel(), 1); pi /= draws.shape[0]
    return pi, dict(stable_in=int((pi >= .95).sum()), stable_out=int((pi <= .05).sum()),
                    contested=int(((pi > .05) & (pi < .95)).sum()))

R = 1000
rng = np.random.default_rng(41)
# superpopulation Bayesian analogue
sup = rng.beta(a + al, m - a + be, size=(R, M))
pi_sup, out['superpop_bayes'] = classify(sup)
# A: finite population, exchangeable
unseen_ag = betabinom.rvs(N - m, a + al, m - a + be, size=(R, M), random_state=rng)
finA = (a + unseen_ag) / N
pi_A, out['realised_mcar'] = classify(finA)
print('A', out['superpop_bayes'], out['realised_mcar'], f'{time.time()-t0:.0f}s', flush=True)

# B: MAR given participant covariates
X0 = np.where(S, np.where(Y, 1.0, np.where(V == -1, -1.0, 0.0)), 0.0)
Xc = X0 - X0.mean(0)
U, s_, Vt = np.linalg.svd(Xc, full_matrices=False)
emb = U[:, :6] * s_[:6]
agr = (Y & S).sum(1) / S.sum(1)
Z = np.column_stack([agr, np.log(S.sum(1)), emb])
Z = (Z - Z.mean(0)) / Z.std(0)
# predictive check: 5-fold CV within statements (leave-out viewers), pooled AUC/log-loss vs base rate
yy, pp, pb = [], [], []
for j in range(M):
    idx = np.where(S[:, j])[0]
    f = rng.permutation(len(idx)) % 5
    for h in range(5):
        tr, te = idx[f != h], idx[f == h]
        ytr = Y[tr, j]
        if len(te) == 0:
            continue
        base = (ytr.sum() + al) / (len(tr) + al + be)
        if ytr.all() or (~ytr).all():
            pr = np.full(len(te), base)
        else:
            lr = LogisticRegression(C=1.0).fit(Z[tr], ytr)
            pr = lr.predict_proba(Z[te])[:, 1]
            pr = 0.5 * pr + 0.5 * base   # mild shrink toward EB rate for tiny samples
        yy.append(Y[te, j]); pp.append(pr); pb.append(np.full(len(te), base))
yy, pp, pb = map(np.concatenate, (yy, pp, pb))
out['imputation_model_cv'] = dict(auc=float(roc_auc_score(yy, pp)), logloss_model=float(log_loss(yy, pp)),
                                  logloss_base_rate=float(log_loss(yy, pb)),
                                  auc_base_rate_only=float(roc_auc_score(yy, pb)))
print('cv', out['imputation_model_cv'], f'{time.time()-t0:.0f}s', flush=True)
RB = int(os.environ.get('RB', 200))
finB = np.empty((RB, M)); pointB = np.empty(M)
for j in range(M):
    idx = np.where(S[:, j])[0]; un = np.where(~S[:, j])[0]
    for r in range(RB + 1):
        bi = idx if r == RB else rng.choice(idx, len(idx), replace=True)
        yb = Y[bi, j]
        base = (yb.sum() + al) / (len(bi) + al + be) if r < RB else (yb.sum() + al) / (len(bi) + al + be)
        if r < RB:  # draw the prior-predictive rate too (proper MI for the base rate)
            base = rng.beta(yb.sum() + al, len(bi) - yb.sum() + be)
        if yb.all() or (~yb).all():
            pr = np.full(len(un), base)
        else:
            lr = LogisticRegression(C=1.0).fit(Z[bi], yb)
            pr = 0.5 * lr.predict_proba(Z[un])[:, 1] + 0.5 * base
        if r == RB:
            pointB[j] = (Y[idx, j].sum() + pr.sum()) / N
        else:
            finB[r, j] = (Y[idx, j].sum() + rng.binomial(1, pr).sum()) / N
pi_B, out['realised_mar_model'] = classify(finB)
avseen = a / m
topA = set(np.argsort(-avseen)[:K]); topB = set(np.argsort(-pointB)[:K])
out['realised_mar_model']['jaccard_top58_vs_avseen'] = len(topA & topB) / len(topA | topB)
out['realised_mar_model']['draws'] = RB
out['realised_mar_model']['mean_abs_shift_vs_avseen'] = float(np.mean(np.abs(pointB - avseen)))
out['realised_mar_model']['spearman_shift_vs_seen'] = float(pd.Series(pointB - avseen).corr(pd.Series(m), method='spearman'))
out['eb_prior'] = [float(al), float(be)]
out['runtime_sec'] = time.time() - t0
pd.DataFrame(dict(comment_id=cm['comment-id'], seen=m, agree_seen=avseen, pi_superpop=pi_sup, pi_realised_mcar=pi_A,
                  pi_realised_mar=pi_B, realised_mar_point=pointB)).to_csv(os.path.join(RES, 'estimand_ccai_statements.csv'), index=False)
json.dump(out, open(os.path.join(RES, 'estimand_ccai.json'), 'w'), indent=1)
print(json.dumps(out, indent=1))
