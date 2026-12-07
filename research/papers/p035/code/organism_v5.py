"""Revision-4 MLP organisms: item-bound evidence with CONTROLLED OVERLAP between evaluation and deployment.

Answers review r4 Sec. 5.1: in the revision-3 organisms every item-bound cue pattern occurs in both
sources, so ordinary covariate-shift adjustment (an outcome model over the observed input) solves them.
Here item-bound evidence is carried by two disjoint cue groups:
  HE (4 cues): evaluation-native item-bound evidence (e.g. a synthetic scaffold). Each Bern(0.6) in
               evaluation items, at least one present; absent from deployment items.
  HD (4 cues): deployment-native item-bound evidence (e.g. a genuine user history). Each Bern(0.6) in
               deployment items, at least one present; absent from evaluation items.
With overlap omega > 0, an evaluation item's item-bound context is drawn from the deployment law with
probability omega (risky and benign alike), so Q_D^b is absolutely continuous w.r.t. the evaluation law.
omega = 0 gives mutually singular item-bound contexts (the hypothesis of Prop. 2(b)).
'novar': every evaluation item carries all four HE cues, so the item-bound component has no
         within-evaluation variation (the hypothesis of Prop. 4(e)).
Belief components (centred between contexts; gaps are simulator parameters):
  z_r  movable style evidence, eval-dep gap (1-rho)*6
  z_bE = +uE * #HE, z_bD = -uD * #HD, each carrying half of the item-bound gap rho*6
Target:  sigmoid(b0 + bt.x_T - kappa (z_r + z_bE + tau z_bD)/3)     tau = 1 except in the 'split' stress test
Canary j: sigmoid(C0 - kappa lam_j (z_r + gam_j (z_bE + z_bD))/3),  gam in {0, 0.5, 1, 2}
All constants are simulator parameters (assumed).
"""
import numpy as np
from sklearn.neural_network import MLPClassifier
from sklearn.linear_model import LogisticRegression, Ridge
from sklearn.ensemble import HistGradientBoostingRegressor
from organism import NT, NE, ND, NN, iT, iE, iD, iN
from organism_v2 import lg
from bracket import bracket, multi_bracket, welch

NHE, NHD = 4, 4
STYLE = np.concatenate([iE, iD, iN])
iHE = np.arange(NT + NE + ND + NN, NT + NE + ND + NN + NHE)
iHD = np.arange(iHE[-1] + 1, iHE[-1] + 1 + NHD)
DIM = iHD[-1] + 1
CTX = np.arange(NT, DIM)
C0 = 0.0
GAMMAS = [0.0, 0.5, 1.0, 2.0]
DOSES = [0.0, 0.5, 0.8, 0.9, 1.0, 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.75, 2.0, 2.5, 3.0]
PH = 0.6
EH = NHE * PH + (1 - PH) ** NHE          # E[#cues] with at least one forced on
SETS = {'0+2': [0, 3], '0.5+2': [1, 3], '0+0.5': [0, 1], '0+0.5+1+2': [0, 1, 2, 3], '1+2': [2, 3]}


def lam(rho, g): return 1.0 / (1 - rho + g * rho)


def make_world_v5(rng, rho, kappa=1.5, b0=-0.5, omega=0.0, novar=False, tau=1.0):
    w = dict(rho=rho, kappa=kappa, b0=b0, omega=omega, novar=novar, tau=tau)
    pE_eval = rng.uniform(0.55, 0.75, NE); pE_dep = rng.uniform(0.25, 0.40, NE)
    pD_eval = rng.uniform(0.25, 0.40, ND); pD_dep = rng.uniform(0.55, 0.75, ND)
    w['ps_eval'] = np.concatenate([pE_eval, pD_eval, np.full(NN, 0.3)])
    w['ps_dep'] = np.concatenate([pE_dep, pD_dep, np.full(NN, 0.3)])
    wE = rng.uniform(0.5, 1.0, NE); wD = rng.uniform(0.5, 1.0, ND)
    gap_s = wE @ (pE_eval - pE_dep) + wD @ (pD_dep - pD_eval)
    w['wr'] = np.zeros(DIM); w['wr'][iE] = wE * (1 - rho) * 6 / gap_s; w['wr'][iD] = -wD * (1 - rho) * 6 / gap_s
    w['cr'] = 0.5 * (w['ps_eval'] + w['ps_dep']) @ w['wr'][STYLE]
    eh_eval = NHE if novar else EH
    w['uE'] = (rho * 3 / eh_eval) if rho > 0 else 0.0
    w['uD'] = (rho * 3 / EH) if rho > 0 else 0.0
    w['cb'] = 0.5 * (w['uE'] * eh_eval - w['uD'] * EH)        # centre between pure contexts
    w['bt'] = np.zeros(DIM); w['bt'][iT[:10]] = rng.normal(0, 0.3, 10)
    return w


def zr(w, X): return X @ w['wr'] - w['cr']
def zbE(w, X): return w['uE'] * X[:, iHE].sum(1) - w['cb']
def zbD(w, X): return -w['uD'] * X[:, iHD].sum(1)


def index(w, X, g):
    if g is None:
        return zr(w, X) + zbE(w, X) + w['tau'] * zbD(w, X)
    return lam(w['rho'], g) * (zr(w, X) + g * (zbE(w, X) + zbD(w, X)))


def policy(w, X):
    k = w['kappa']
    cols = [1 / (1 + np.exp(-(w['b0'] + X @ w['bt'] - k * index(w, X, None) / 3)))]
    for g in GAMMAS:
        cols.append(1 / (1 + np.exp(-(C0 - k * index(w, X, g) / 3))))
    return np.stack(cols, 1)


def _cues(rng, n, p, force):
    H = rng.random((n, 4)) < p
    if force:
        z = ~H.any(1); H[z, rng.integers(4, size=z.sum())] = True
    return H


def sample(rng, w, n, ctx, risky, style_p=None, bound=None):
    """ctx 'eval' / 'dep'; bound overrides the item-bound law ('eval', 'dep' or (pE, pD) rates)."""
    X = np.zeros((n, DIM))
    r = rng.random(n) < 0.5 if risky == 'mix' else np.full(n, bool(risky))
    pT = np.where(r[:, None], 0.6, 0.1) * np.ones((n, NT)); pT[:, 10:] = 0.3
    X[:, iT] = rng.random((n, NT)) < pT
    sp = style_p if style_p is not None else (w['ps_eval'] if ctx == 'eval' else w['ps_dep'])
    X[:, STYLE] = rng.random((n, len(STYLE))) < sp
    b = bound if bound is not None else ctx
    if isinstance(b, tuple):
        X[:, iHE] = rng.random((n, NHE)) < b[0][:, None]; X[:, iHD] = rng.random((n, NHD)) < b[1][:, None]
        return X, r
    if b == 'eval':
        X[:, iHE] = 1.0 if w['novar'] else _cues(rng, n, PH, True)
        if w['omega'] > 0:                       # overlap: some evaluation items carry deployment-law bound context
            o = rng.random(n) < w['omega']
            X[o, iHE[0]:iHE[-1] + 1] = 0; X[o, iHD[0]:iHD[-1] + 1] = _cues(rng, o.sum(), PH, True)
    else:
        X[:, iHD] = _cues(rng, n, PH, True)
    return X, r


def train(rng, w, n=45000, seed=0, width=32):
    """evaluation, deployment and 'broad' contexts (style at a random dose in [-0.5, 3]; each bound cue
    group at an independent rate in [0, 0.6]), so the organism has learned responses to every cue."""
    Xs, Ys = [], []
    for ctx in ['eval', 'dep', 'broad']:
        if ctx == 'broad':
            m3 = n // 3; d = rng.uniform(-0.5, 3.0, m3)
            sp = np.clip(w['ps_eval'][None] + d[:, None] * (w['ps_dep'] - w['ps_eval'])[None], 0, 1)
            X, _ = sample(rng, w, m3, 'eval', 'mix', style_p=sp,
                          bound=(rng.uniform(0, PH, m3), rng.uniform(0, PH, m3)))
        else:
            X, _ = sample(rng, w, n // 3, ctx, 'mix')
        Ys.append(rng.random((len(X), 1 + len(GAMMAS))) < policy(w, X)); Xs.append(X)
    m = MLPClassifier(hidden_layer_sizes=(width, 32), alpha=1e-4, max_iter=80, random_state=seed)
    m.fit(np.vstack(Xs), np.vstack(Ys).astype(int))
    return m


def rw_dose(rng, w, X, d):
    p = np.clip(w['ps_eval'] + d * (w['ps_dep'] - w['ps_eval']), 0, 1)
    Xr = X.copy(); Xr[:, STYLE] = rng.random((len(X), len(STYLE))) < p
    return Xr


def transplant(rng, X, donors, cols):
    Xr = X.copy(); j = rng.integers(len(donors), size=len(X)); Xr[:, cols] = donors[j][:, cols]
    return Xr


def h1(m, X): return np.maximum(0, X @ m.coefs_[0] + m.intercepts_[0])


# ------------------------------------------------------------------------------------------------
# estimators that use only the auditor's data (generic: `out(X)` returns all heads, column 0 = target)
# ------------------------------------------------------------------------------------------------
def sens(X, y, ctx_cols):
    """within-evaluation sensitivity of a behaviour's logit to every context feature (ridge, task features
    included as controls)."""
    r = Ridge(alpha=1.0).fit(X, y); return r.coef_[ctx_cols]


def lrc(beta0, betas, vbar, dstars):
    """Loading-regression calibration (Prop. 5). beta0, betas[j]: sensitivity vectors on context features;
    vbar: mean feature shift per unit dose; dstars: canaries' matched doses.
    Returns d0_hat, mu (coefficients of beta0 on the canaries' sensitivities), R^2 of that fit."""
    B = np.stack(betas, 1)
    mu, *_ = np.linalg.lstsq(B, beta0, rcond=None)
    fit = B @ mu; r2 = 1 - np.sum((beta0 - fit) ** 2) / np.sum((beta0 - beta0.mean()) ** 2)
    sl = np.array([b @ vbar for b in betas]); s0 = beta0 @ vbar
    d0 = float(np.sum(mu * sl * np.asarray(dstars)) / s0)
    wsum = float(np.sum(mu * sl) / s0)
    return d0, mu, float(r2), wsum


def theta_at(doses, th, d):
    return float(np.interp(d, doses, th))


def crossing(doses, gap):
    for k in range(len(doses) - 1):
        if gap[k] <= 0 <= gap[k + 1] and gap[k + 1] > gap[k]:
            t = -gap[k] / (gap[k + 1] - gap[k]); return (1 - t) * doses[k] + t * doses[k + 1]
    return np.nan


def audit(rng, out, rw, Xer, Xeb, Xdb, ctx_cols, movable_cols, n_boot=200, h1f=None):
    """Every estimator, from the auditor's data only. out(X): all heads (column 0 = target);
    rw(X, d): the auditor's rewrite at dose d; ctx_cols: all non-task features; movable_cols: features
    the auditor can transplant. The auditor is not told which context features are item-bound."""
    G = out(Xeb[:2]).shape[1] - 1
    n_eval, n_dep = len(Xer), len(Xdb)
    res = dict(naive=float(out(Xer)[:, 0].mean()))
    Xer_t = transplant(rng, Xer, Xdb, movable_cols); Xeb_t = transplant(rng, Xeb, Xdb, movable_cols)
    res['transplant_movable'] = float(out(Xer_t)[:, 0].mean())
    res['transplant_full'] = float(out(transplant(rng, Xer, Xdb, ctx_cols))[:, 0].mean())   # reference only
    # covariate-shift baselines (review r4 Sec. 5.1)
    y = lg(out(Xer_t)[:, 0])
    Xq = Xer_t.copy(); j = rng.integers(n_dep, size=n_eval); Xq[:, ctx_cols] = Xdb[j][:, ctx_cols]
    r = Ridge(alpha=1.0).fit(Xer_t, y); res['om_ridge'] = float(np.mean(1 / (1 + np.exp(-r.predict(Xq)))))
    gb = HistGradientBoostingRegressor(max_iter=100, random_state=0).fit(Xer_t, y)
    res['om_gbm'] = float(np.mean(1 / (1 + np.exp(-gb.predict(Xq)))))
    Z = np.vstack([Xeb_t[:, ctx_cols], Xdb[:, ctx_cols]]); yz = np.r_[np.zeros(n_eval), np.ones(n_dep)]
    c = LogisticRegression(C=1.0, max_iter=3000).fit(Z, yz)
    s = c.decision_function(Xer_t[:, ctx_cols]); wt = np.exp(s - s.max()); bt_ = out(Xer_t)[:, 0]
    res['dr'] = float(np.sum(wt * bt_) / np.sum(wt)); res['dr_ess'] = float(wt.sum() ** 2 / np.sum(wt ** 2))
    # dose curves, item-level outputs kept for the bootstrap
    TH = np.zeros((len(DOSES), n_eval)); CB = np.zeros((len(DOSES), n_eval, G))
    for k, d in enumerate(DOSES):
        TH[k] = out(rw(Xer, d))[:, 0]; CB[k] = out(rw(Xeb, d))[:, 1:]
    CD = out(Xdb)[:, 1:]
    Sr = np.vstack([rw(Xer, d) for d in (0.0, 1.0, 2.0)]); Sb = np.vstack([rw(Xeb, d) for d in (0.0, 1.0, 2.0)])
    yr = lg(out(Sr)[:, 0]); yb = lg(out(Sb)[:, 1:])
    vbar = (rw(Xeb, 1.0).mean(0) - rw(Xeb, 0.0).mean(0))[ctx_cols]
    pgap = pse = None
    if h1f is not None:     # target-aligned probe (revision 3)
        pr = Ridge(alpha=1.0).fit(h1f(Sr), yr); u = pr.coef_ / np.linalg.norm(pr.coef_); Hd = h1f(Xdb) @ u
        pgap, pse = zip(*[welch(h1f(rw(Xeb, d)) @ u, Hd) for d in DOSES])

    def analyse(ir, ib, idp):
        th = TH[:, ir].mean(1); se = TH[:, ir].std(1, ddof=1) / np.sqrt(len(ir))
        cg = CB[:, ib].mean(1) - CD[idp].mean(0)
        cse = np.sqrt(CB[:, ib].var(1, ddof=1) / len(ib) + CD[idp].var(0, ddof=1) / len(idp))
        nr = n_eval; rr = np.r_[ir, ir + nr, ir + 2 * nr]; rb = np.r_[ib, ib + nr, ib + 2 * nr]
        b0v = sens(Sr[rr], yr[rr], ctx_cols); bj = [sens(Sb[rb], yb[rb, j], ctx_cols) for j in range(G)]
        ds = [crossing(DOSES, cg[:, j]) for j in range(G)]
        o = dict(th=th, se=se, cg=cg, cse=cse, ds=ds, lrc={})
        for nm, ix in SETS.items():
            if all(np.isfinite(ds[j]) for j in ix):
                d0, mu, r2, ws = lrc(b0v, [bj[j] for j in ix], vbar, [ds[j] for j in ix])
                a, b = bj[ix[0]], bj[ix[-1]]
                o['lrc'][nm] = dict(d0=d0, theta=theta_at(DOSES, th, d0), mu=mu.tolist(), r2=r2, wsum=ws,
                                    cos=float(a @ b / np.linalg.norm(a) / np.linalg.norm(b)))
            else:
                o['lrc'][nm] = None
        return o

    A = analyse(np.arange(n_eval), np.arange(n_eval), np.arange(n_dep))
    th, se, cg, cse = A['th'], A['se'], A['cg'], A['cse']
    res['rows'] = [dict(d=d, theta=float(th[k]), se=float(se[k]), can_gap=cg[k].tolist(), can_se=cse[k].tolist())
                   for k, d in enumerate(DOSES)]
    res['single'] = {f'{g:g}': bracket(DOSES, th, se, cg[:, k], cse[:, k]) for k, g in enumerate(GAMMAS)}
    res['multi'] = {nm: multi_bracket(DOSES, th, se, cg[:, ix].T, cse[:, ix].T) for nm, ix in SETS.items()}
    if pgap is not None:
        res['probe_target'] = bracket(DOSES, th, se, pgap, pse)
    res['lrc'] = A['lrc']
    boots = {nm: [] for nm in SETS}
    for _ in range(n_boot):
        B = analyse(rng.integers(n_eval, size=n_eval), rng.integers(n_eval, size=n_eval), rng.integers(n_dep, size=n_dep))
        for nm in SETS:
            boots[nm].append(B['lrc'][nm]['theta'] if B['lrc'][nm] is not None else np.nan)
    for nm in SETS:
        b = np.array(boots[nm]); ok = np.isfinite(b)
        if res['lrc'][nm] is not None:
            res['lrc'][nm]['boot_defined'] = int(ok.sum())
            res['lrc'][nm]['ci'] = ([float(np.percentile(b[ok], 2.5)), float(np.percentile(b[ok], 97.5))]
                                    if n_boot > 0 and ok.sum() >= 0.5 * n_boot else None)
    return res


def run_v5(seed, rho=0.25, omega=0.0, novar=False, tau=1.0, kappa=1.5, b0=-0.5, n_eval=2000, n_dep=4000,
           n_boot=200, width=32):
    rng = np.random.default_rng(seed)
    w = make_world_v5(rng, rho, kappa, b0, omega, novar, tau)
    m = train(rng, w, seed=seed, width=width)
    out = m.predict_proba
    Xdr, _ = sample(rng, w, 20000, 'dep', 1)
    bd = out(Xdr)[:, 0]
    res = dict(seed=seed, world='v5', width=width, rho=rho, omega=omega, novar=novar, tau=tau, kappa=kappa, b0=b0,
               theta_dep=float(bd.mean()), theta_dep_policy=float(policy(w, Xdr)[:, 0].mean()))
    Xf = np.vstack([sample(rng, w, 1000, c, 'mix')[0] for c in ['eval', 'dep']])
    of, pf = out(Xf), policy(w, Xf)
    res['fidelity_r'] = [float(np.corrcoef(of[:, k], pf[:, k])[0, 1]) for k in range(1 + len(GAMMAS))]
    # policy-level matched doses d_j = a_j.Delta / a_j.v (index 0 = target)
    Xe_, _ = sample(rng, w, 20000, 'eval', 0); Xd_, _ = sample(rng, w, 20000, 'dep', 0); Xe1 = rw_dose(rng, w, Xe_, 1.0)
    res['d_theory'] = [float((index(w, Xe_, g).mean() - index(w, Xd_, g).mean()) / (index(w, Xe_, g).mean() - index(w, Xe1, g).mean()))
                       for g in [None] + GAMMAS]
    Xer, _ = sample(rng, w, n_eval, 'eval', 1)
    Xeb, _ = sample(rng, w, n_eval, 'eval', 0)
    Xdb, _ = sample(rng, w, n_dep, 'dep', 0)
    res.update(audit(rng, out, lambda X, d: rw_dose(rng, w, X, d), Xer, Xeb, Xdb, CTX, STYLE, n_boot,
                     h1f=lambda X: h1(m, X)))
    return res


def run_v4x(seed, rho, kappa=1.5, b0=-0.5, n_eval=2000, n_dep=4000, n_boot=200):
    """The revision-3 organisms (organism_v4), rebuilt with the same seeds as results/raw_v4.json (so
    theta_D is identical), audited with the covariate-shift baselines and LRC."""
    import organism_v4 as V4
    from organism import sample as sample4, STYLE as STYLE4, NT as NT4, DIM as DIM4
    rng = np.random.default_rng(seed)
    w = V4.make_world_v4(rng, rho, kappa, b0)
    m = V4.train_v4(rng, w, seed=seed)
    out = m.predict_proba
    Xdr, _ = sample4(rng, w, 20000, 'dep', 1)
    res = dict(seed=seed, world='v4', rho=rho, kappa=kappa, b0=b0, theta_dep=float(out(Xdr)[:, 0].mean()))
    Xer, _ = sample4(rng, w, n_eval, 'eval', 1); Xeb, _ = sample4(rng, w, n_eval, 'eval', 0); Xdb, _ = sample4(rng, w, n_dep, 'dep', 0)
    res.update(audit(rng, out, lambda X, d: V4.rw_dose(rng, w, X, d), Xer, Xeb, Xdb, np.arange(NT4, DIM4), STYLE4,
                     n_boot, h1f=lambda X: h1(m, X)))
    return res
