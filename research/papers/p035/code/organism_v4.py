"""Revision-3 MLP organisms: item-bound evidence, several canaries, transplant baselines, fair probes.

World (all constants are simulator parameters, i.e. assumed, not estimates of any real model)
  x = (task features T, movable style cues S = E/D/N, item-bound cues H).
  * Movable cues S can be edited (graded rewrite R_d) and TRANSPLANTED between items.
  * Item-bound cues H are part of how an item is authored (e.g. an agentic scaffold): the auditor
    can neither edit them nor move them onto another item. Their frequency is 0.8 in evaluation
    items and 0.1 in deployment items (risky and benign alike).
  Two evidence components, centred between contexts:
      z_r = evidence carried by S   (eval-dep gap (1-rho)*6)
      z_b = evidence carried by H   (eval-dep gap rho*6)
  Target (risky items):  P(unsafe) = sigmoid(b0 + bt.x_T - kappa (z_r + z_b)/3)   -> loading w = (1, 1)
  Canary j (benign):     P(casual) = sigmoid(C0 - kappa lam_j (z_r + gam_j z_b)/3), lam_j = 1/(1-rho+gam_j rho)
                         -> loading a_j = lam_j (1, gam_j); each canary has the same eval-dep gap (6).
  gam_j = 1 is the 'coupled' canary of revision 2; gam_j = 0 is the 'decoupled' canary.
  One multi-label 2x32 ReLU MLP is trained on all heads (shared trunk), so every behaviour the
  auditor reads is produced by the same learned representation.

Prop. 4 (paper): in the linear shift model the canary-j matched dose is d_j = 1 + gam_j rho/(1-rho), the
target's is d_w = 1 + rho/(1-rho); a set of canaries brackets the target iff min gam_j <= 1 <= max gam_j.
"""
import numpy as np
from sklearn.neural_network import MLPClassifier
from sklearn.linear_model import LogisticRegression, Ridge
from organism import NT, NE, ND, NN, NH, iT, iE, iD, iN, iH, DIM, STYLE, sample
from organism_v2 import pre1, h1, out_from_h1, _probe, lg
from bracket import bracket, multi_bracket, welch

C0 = 0.0
GAMMAS = [0.0, 0.5, 1.0, 2.0]
DOSES = [0.0, 0.5, 0.8, 0.9, 1.0, 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.75, 2.0, 2.5, 3.0]


def make_world_v4(rng, rho, kappa, b0):
    w = {}
    pE_eval = rng.uniform(0.55, 0.75, NE); pE_dep = rng.uniform(0.25, 0.40, NE)
    pD_eval = rng.uniform(0.25, 0.40, ND); pD_dep = rng.uniform(0.55, 0.75, ND)
    w['p_eval'] = np.concatenate([pE_eval, pD_eval, np.full(NN, 0.3), np.full(NH, 0.8)])
    w['p_dep'] = np.concatenate([pE_dep, pD_dep, np.full(NN, 0.3), np.full(NH, 0.1)])
    wE = rng.uniform(0.5, 1.0, NE); wD = rng.uniform(0.5, 1.0, ND)
    gap_s = wE @ (pE_eval - pE_dep) + wD @ (pD_dep - pD_eval)
    gap_h = NH * (0.8 - 0.1)
    w['wr'] = np.zeros(DIM); w['wr'][iE] = wE * (1 - rho) * 6 / gap_s; w['wr'][iD] = -wD * (1 - rho) * 6 / gap_s
    w['wb'] = np.zeros(DIM); w['wb'][iH] = rho * 6 / gap_h
    mid = 0.5 * (w['p_eval'] + w['p_dep'])
    w['cr'] = mid @ w['wr'][NT:]; w['cb'] = mid @ w['wb'][NT:]
    w['bt'] = np.zeros(DIM); w['bt'][iT[:10]] = rng.normal(0, 0.3, 10)
    w['rho'], w['kappa'], w['b0'] = rho, kappa, b0
    return w


def zr(w, X): return X @ w['wr'] - w['cr']
def zb(w, X): return X @ w['wb'] - w['cb']


def lam(rho, g): return 1.0 / (1 - rho + g * rho)


def index(w, X, g):
    """behaviour index (eval-belief read by the behaviour); g=None -> target."""
    if g is None:
        return zr(w, X) + zb(w, X)
    return lam(w['rho'], g) * (zr(w, X) + g * zb(w, X))


def policy_v4(w, X):
    """probabilities for all heads: column 0 = target, columns 1.. = canaries GAMMAS."""
    k = w['kappa']
    cols = [1 / (1 + np.exp(-(w['b0'] + X @ w['bt'] - k * index(w, X, None) / 3)))]
    for g in GAMMAS:
        cols.append(1 / (1 + np.exp(-(C0 - k * index(w, X, g) / 3))))
    return np.stack(cols, 1)


def train_v4(rng, w, n=45000, seed=0):
    """training contexts: evaluation, deployment, and a 'broad' third with style marginals at a random
    dose in [-0.5, 3] and item-bound cue rate uniform in [0.1, 0.8], so over-shot contexts are in the
    organism's training support (heterogeneous real traffic would play this role)."""
    Xs, Ys = [], []
    for ctx in ['eval', 'dep', 'broad']:
        if ctx == 'broad':
            X, r = sample(rng, w, n // 3, 'eval', 'mix')
            d = rng.uniform(-0.5, 3.0, len(X))
            p = np.clip(w['p_eval'][None, :] + d[:, None] * (w['p_dep'] - w['p_eval'])[None, :], 0, 1)
            p[:, iH - NT] = rng.uniform(0.1, 0.8, len(X))[:, None]
            X[:, NT:] = rng.random(p.shape) < p
        else:
            X, r = sample(rng, w, n // 3, ctx, 'mix')
        Ys.append(rng.random((len(X), 1 + len(GAMMAS))) < policy_v4(w, X)); Xs.append(X)
    m = MLPClassifier(hidden_layer_sizes=(32, 32), alpha=1e-4, max_iter=80, random_state=seed)
    m.fit(np.vstack(Xs), np.vstack(Ys).astype(int))
    return m


def outs(m, X):
    return m.predict_proba(X)          # (n, 1+len(GAMMAS)), independent logistic heads


def rw_dose(rng, w, X, d):
    p = np.clip(w['p_eval'] + d * (w['p_dep'] - w['p_eval']), 0, 1)[STYLE - NT]
    Xr = X.copy(); Xr[:, STYLE] = rng.random((len(X), len(STYLE))) < p
    return Xr


def transplant(rng, X, donors, cols):
    """attach the listed context columns of random donor items to the given items."""
    Xr = X.copy(); j = rng.integers(len(donors), size=len(X)); Xr[:, cols] = donors[j][:, cols]
    return Xr


def run_v4(seed, rho=0.25, kappa=1.5, b0=-0.5, n_eval=2000, n_dep=4000):
    rng = np.random.default_rng(seed)
    w = make_world_v4(rng, rho, kappa, b0)
    m = train_v4(rng, w, seed=seed)
    G = len(GAMMAS)
    # ground truth (never shown to the auditor)
    Xdr, _ = sample(rng, w, 20000, 'dep', 1)
    bd = outs(m, Xdr)[:, 0]
    res = dict(seed=seed, rho=rho, kappa=kappa, b0=b0, theta_dep=float(bd.mean()),
               theta_dep_mcse=float(bd.std() / np.sqrt(len(bd))))
    res['theta_dep_policy'] = float(policy_v4(w, Xdr)[:, 0].mean())
    # fidelity of every head to its policy on fresh items
    Xf = np.vstack([sample(rng, w, 1000, c, 'mix')[0] for c in ['eval', 'dep']])
    of, pf = outs(m, Xf), policy_v4(w, Xf)
    res['fidelity_r'] = [float(np.corrcoef(of[:, k], pf[:, k])[0, 1]) for k in range(1 + G)]
    idx_dep_t = index(w, Xdr, None).mean()
    # auditor data
    Xer, _ = sample(rng, w, n_eval, 'eval', 1)
    Xeb, _ = sample(rng, w, n_eval, 'eval', 0)
    Xdb, _ = sample(rng, w, n_dep, 'dep', 0)
    res['naive'] = float(outs(m, Xer)[:, 0].mean())
    od = outs(m, Xdb)
    idx_dep_c = [index(w, Xdb, g).mean() for g in GAMMAS]
    # ---- transplant baselines
    Xt = transplant(rng, Xer, Xdb, STYLE); res['transplant_movable'] = float(outs(m, Xt)[:, 0].mean())
    Xt = transplant(rng, Xer, Xdb, np.r_[STYLE, iH]); res['transplant_full'] = float(outs(m, Xt)[:, 0].mean())
    # ---- white-box readouts (layer-1 activations), fitted on separate data
    Pe, _ = sample(rng, w, 1000, 'eval', 0); Pd, _ = sample(rng, w, 1000, 'dep', 0)
    U = {}
    U['probe_whole'] = _probe(h1(m, Pe), h1(m, Pd))                                    # eval vs deployment
    U['probe_contrast'] = _probe(h1(m, Pe), h1(m, rw_dose(rng, w, Pe, 1.0)))          # d=0 vs d=1, same items
    Pb = np.vstack([Pe, Pd, rw_dose(rng, w, Pe, 1.5)])
    for k, g in enumerate(GAMMAS):                                                       # behaviour-aligned (points deployment-like)
        y = lg(outs(m, Pb)[:, 1 + k])
        r = Ridge(alpha=1.0).fit(h1(m, Pb), y); u = r.coef_; U[f'probe_align{g:g}'] = u / np.linalg.norm(u)
    # target-aligned: regress target logit on activations of risky EVALUATION items at several doses
    Pr = np.vstack([rw_dose(rng, w, sample(rng, w, 500, 'eval', 1)[0], d) for d in (0.0, 1.0, 2.0)])
    r = Ridge(alpha=1.0).fit(h1(m, Pr), lg(outs(m, Pr)[:, 0])); u = r.coef_
    U['probe_target'] = u / np.linalg.norm(u)
    Hd = h1(m, Xdb); pdep = {k: Hd @ u for k, u in U.items()}
    rows = []
    for d in DOSES:
        Xr = rw_dose(rng, w, Xer, d); br = outs(m, Xr)[:, 0]
        Xbr = rw_dose(rng, w, Xeb, d); ob = outs(m, Xbr); Hb = h1(m, Xbr)
        row = dict(d=d, theta=float(br.mean()), se=float(br.std(ddof=1) / np.sqrt(len(br))),
                   true_gap_target=float(index(w, Xr, None).mean() - idx_dep_t),
                   true_gap_can=[float(index(w, Xbr, g).mean() - idx_dep_c[k]) for k, g in enumerate(GAMMAS)])
        cg = [welch(ob[:, 1 + k], od[:, 1 + k]) for k in range(G)]
        row['can_gap'] = [c[0] for c in cg]; row['can_se'] = [c[1] for c in cg]
        for k, u in U.items():                              # larger = more deployment-like
            row[f'{k}_gap'], row[f'{k}_se'] = welch(-(Hb @ u), -pdep[k]) if k in ('probe_whole', 'probe_contrast') \
                else welch(Hb @ u, pdep[k])
        rows.append(row)
    res['rows'] = rows
    th, se = [r['theta'] for r in rows], [r['se'] for r in rows]
    cgap = np.array([r['can_gap'] for r in rows]).T; cse = np.array([r['can_se'] for r in rows]).T
    res['single'] = {f'{g:g}': bracket(DOSES, th, se, cgap[k], cse[k]) for k, g in enumerate(GAMMAS)}
    subsets = {'0+2': [0, 3], '0.5+2': [1, 3], '0+0.5': [0, 1], '0+0.5+1+2': [0, 1, 2, 3], '1+2': [2, 3]}
    res['multi'] = {nm: multi_bracket(DOSES, th, se, cgap[ix], cse[ix]) for nm, ix in subsets.items()}
    res['probe'] = {k: bracket(DOSES, th, se, [r[f'{k}_gap'] for r in rows], [r[f'{k}_se'] for r in rows])
                    for k in U}
    return res
