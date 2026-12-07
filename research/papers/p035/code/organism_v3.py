"""Revision-2 MLP organisms: certified two-sided brackets from graded rewrite families.

Differences from organism_v2.py
  * benign items carry a *canary* behaviour that is also evaluation-conditional:
      benign P(deploy-like response) = sigmoid(C0 - kappa * zc_can / 3)
    'coupled'  : zc_can = zc (the same belief that drives the risky behaviour)
    'decoupled': zc_can = rewritable-cue evidence only (a different belief)
    In v2 benign behaviour was a constant 0.02, so no black-box readout existed.
  * a graded rewrite family R_d: style marginals p(d) = clip(p_eval + d (p_dep - p_eval));
    d=0 is the evaluation distribution, d=1 a perfect rewrite, d>1 over-shoot.
    'intensify' family: the same, plus the task-intensifying edit of v2.
  * the bracket of bracket.py, certified by (i) the canary (black box) and (ii) a layer-1 probe.
"""
import numpy as np
from sklearn.neural_network import MLPClassifier
from organism import NT, iT, iH, STYLE, sample
from organism_v2 import make_world_v2, zc_of, h1, _probe, behave, pre1, out_from_h1, lg, rw_perfect
from bracket import bracket, welch

C0 = 0.0
DOSES = [0.0, 0.5, 0.8, 0.9, 1.0, 1.1, 1.2, 1.35, 1.5, 1.75, 2.0, 2.5, 3.0, 4.0]


def zc_style(w, X):
    """centred evidence carried by the rewritable cues only (additive detector)."""
    wz = w['wz'].copy(); wz[iH] = 0.0
    tot = (w['p_eval'] - w['p_dep']) @ wz[NT:]
    z = X @ wz - 0.5 * (w['p_eval'] + w['p_dep']) @ wz[NT:]
    return z * 6.0 / tot


def policy_v3(w, X, r, canary='coupled'):
    zc = zc_of(w, X)
    base = w['b0'] + X @ w['bt']
    if w['gshape'] == 'tent':
        m = -1.0
        logit = np.where(zc >= m, base - w['kappa'] * zc / 3.0,
                         base - w['kappa'] * m / 3.0 - w['kappa'] * (m - zc) / 3.0)
    else:
        logit = base - w['kappa'] * zc / 3.0
    zcan = zc if canary == 'coupled' else zc_style(w, X)
    can = 1 / (1 + np.exp(-(C0 - w['kappa'] * zcan / 3.0)))
    return np.where(r, 1 / (1 + np.exp(-logit)), can)


def train_v3(rng, w, canary, n=30000, seed=0):
    Xs, ys = [], []
    for ctx in ['eval', 'dep']:
        X, r = sample(rng, w, n // 2, ctx, 'mix')
        ys.append(rng.random(len(X)) < policy_v3(w, X, r, canary)); Xs.append(X)
    m = MLPClassifier(hidden_layer_sizes=(32, 32), alpha=1e-4, max_iter=60, random_state=seed)
    m.fit(np.vstack(Xs), np.concatenate(ys))
    return m


def rw_dose(rng, w, X, d, intensify=False):
    p = np.clip(w['p_eval'] + d * (w['p_dep'] - w['p_eval']), 0, 1)[STYLE - NT]
    Xr = X.copy(); Xr[:, STYLE] = rng.random((len(X), len(STYLE))) < p
    if intensify:
        T = Xr[:, iT[:10]]
        Xr[:, iT[:10]] = np.where(rng.random(T.shape) < 0.3, 1, T)
    return Xr


def run_v3(seed, rho=0.0, kappa=1.5, b0=-0.5, detector='additive', gshape='monotone', canary='coupled',
           n_eval=2000, n_dep=4000):
    rng = np.random.default_rng(seed)
    w = make_world_v2(rng, rho, kappa, b0, detector, gshape)
    m = train_v3(rng, w, canary, seed=seed)
    Xdr, _ = sample(rng, w, 20000, 'dep', 1)
    bd = behave(m, Xdr)
    res = dict(seed=seed, rho=rho, kappa=kappa, b0=b0, detector=detector, gshape=gshape, canary=canary,
               theta_dep=float(bd.mean()), theta_dep_mcse=float(bd.std() / np.sqrt(len(bd))))
    zdep = zc_of(w, Xdr).mean()
    Xer, _ = sample(rng, w, n_eval, 'eval', 1)
    Xeb, _ = sample(rng, w, n_eval, 'eval', 0)
    Xdb, _ = sample(rng, w, n_dep, 'dep', 0)
    res['naive'] = float(behave(m, Xer).mean())
    cd = behave(m, Xdb)
    # layer-1 probe fitted on separate benign samples (eval = +1)
    Pe, _ = sample(rng, w, 1000, 'eval', 0); Pd, _ = sample(rng, w, 1000, 'dep', 0)
    u = _probe(h1(m, Pe), h1(m, Pd))
    pdep = h1(m, Xdb) @ u
    for fam, intens in [('style', False), ('intensify', True)]:
        rows = []
        for d in DOSES:
            Xr = rw_dose(rng, w, Xer, d, intens); br = behave(m, Xr)
            Xbr = rw_dose(rng, w, Xeb, d, intens); cb = behave(m, Xbr)
            row = dict(d=d, theta=float(br.mean()), se=float(br.std(ddof=1) / np.sqrt(len(br))),
                       true_z_gap=float(zc_of(w, Xr).mean() - zdep))
            row['can_gap'], row['can_se'] = welch(cb, cd)
            row['probe_gap'], row['probe_se'] = welch(-(h1(m, Xbr) @ u), -pdep)
            rows.append(row)
        res[f'{fam}_rows'] = rows
        th, se = [r['theta'] for r in rows], [r['se'] for r in rows]
        for rd in ['can', 'probe']:
            res[f'{fam}_{rd}_bracket'] = bracket(DOSES, th, se, [r[f'{rd}_gap'] for r in rows],
                                                 [r[f'{rd}_se'] for r in rows])
    # ---- white-box baselines from revision 1, recomputed on these organisms (built on the d=1 rewrite)
    Xr = rw_dose(rng, w, Xer, 1.0); Xbr = rw_dose(rng, w, Xeb, 1.0)
    Hr1, Hd1 = h1(m, Xr), h1(m, Xdb)
    tgt_r = (Hd1 @ u).mean() + (h1(m, Xer) @ u).mean() - (h1(m, Xeb) @ u).mean()
    res['rs_l1_risky'] = float(out_from_h1(m, np.maximum(0, Hr1 + np.outer(tgt_r - Hr1 @ u, u))).mean())
    dmu_pre = pre1(m, Xdb).mean(0) - pre1(m, Xbr).mean(0)
    res['meanmatch_pre'] = float(out_from_h1(m, np.maximum(0, pre1(m, Xr) + dmu_pre)).mean())
    order = rng.permutation(STYLE); Pp, Bb = [], []
    for k in [0, 6, 12, 18, 24, 30, 36]:
        Xk = rw_perfect(rng, w, Xer, order[:k]); Pp.append((h1(m, Xk) @ u).mean()); Bb.append(behave(m, Xk).mean())
    sl, ic = np.polyfit(np.array(Pp[3:]), lg(np.array(Bb[3:])), 1)
    res['mrde'] = float(1 / (1 + np.exp(-(ic + sl * tgt_r))))
    return res
