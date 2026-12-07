"""Statistical certification of public-input constitutions.

Given a vote matrix V (participants x statements; 1 agree, -1 disagree, 0 pass,
NaN unseen) and a per-statement score (agreement rate, or min-group agreement for
a fixed partition), we ask which statements the votes *statistically determine*
to be in (or out of) the top-k, accounting for the fact that a different draw of
participants would give different estimates.

Inference for ranks follows the pairwise-difference construction of Mogstad,
Romano, Shaikh & Wilhelm (2024, Review of Economic Studies): simultaneous
bootstrap confidence intervals for all pairwise score differences theta_s - theta_j
(max-|t| studentised over pairs), then
   rank lower bound of s = 1 + #{j : diff_js significantly > 0}
   rank upper bound of s = M - #{j : diff_sj significantly > 0}.
s is *certified in* the top-k if its rank upper bound <= k, *certified out* if its
rank lower bound > k, and *uncertified* otherwise.  "simultaneous" controls the
familywise error over all pairs (the certified set is jointly valid at 1-alpha);
"marginal" controls it only over the pairs that involve s (per-statement validity).
Participants are the resampling unit (their votes are dependent).
"""
import numpy as np


def rates(V, est='seen'):
    a = (V == 1).sum(0).astype(float)
    d = (V == -1).sum(0).astype(float)
    s = (~np.isnan(V)).sum(0).astype(float)
    if est == 'seen':
        den = s
    elif est == 'decided':
        den = a + d
    else:
        raise ValueError(est)
    return np.divide(a, den, out=np.full_like(a, np.nan), where=den > 0)


def make_score(kind='av', est='seen', groups=None):
    """Return f(V, idx) -> per-statement score computed on rows idx of V."""
    if kind == 'av':
        return lambda V, idx: rates(V[idx], est)
    if kind == 'consmin':
        assert groups is not None
        G = np.unique(groups)
        def f(V, idx):
            g = groups[idx]
            Vi = V[idx]
            return np.vstack([rates(Vi[g == h], est) for h in G]).min(0)
        return f
    raise ValueError(kind)


def bootstrap_scores(V, score, B, rng):
    n = V.shape[0]
    full = score(V, np.arange(n))
    T = np.empty((B, V.shape[1]))
    for b in range(B):
        T[b] = score(V, rng.integers(0, n, n))
    # a statement unseen in a bootstrap draw gets its full-sample value (rare)
    bad = np.isnan(T)
    if bad.any():
        T[bad] = np.broadcast_to(full, T.shape)[bad]
    return np.nan_to_num(full, nan=0.0), T


def ac_floor(full, m):
    """Round-3 fix (reviewer r2 M1): Agresti-Coull variance floor for a rate
    estimated from m votes.  At p_hat in {0,1} the bootstrap variance is exactly 0
    and a statement would be 'significantly' different from everything; the floor
    p~(1-p~)/(m+4), p~=(x+2)/(m+4), prevents this."""
    m = np.asarray(m, float)
    pt = (np.asarray(full) * m + 2) / (m + 4)
    return pt * (1 - pt) / (m + 4)


def ac_centre(full, m):
    """Agresti-Coull centre (x+2)/(m+4) used for the point differences when vote counts are
    given (round 3); with the variance floor this makes each comparison an Agresti-Coull-type
    interval and removes the p_hat in {0,1} degeneracy."""
    if m is None:
        return np.asarray(full, float)
    m = np.asarray(m, float)
    return (np.asarray(full) * m + 2) / (m + 4)


def boot_cov(T, full=None, m=None):
    B = T.shape[0]
    Tc = T - T.mean(0)
    cov = Tc.T @ Tc / (B - 1)
    if m is not None:
        v = np.diag(cov).copy()
        fl = ac_floor(full, m)
        cov[np.diag_indices_from(cov)] = np.maximum(v, fl)
    return cov


def rank_bounds(full, T, alpha=0.05, mode='simultaneous', m=None):
    """Pairwise-difference rank confidence bounds (Mogstad et al. 2024).
    m: per-statement vote counts; if given, the Agresti-Coull variance floor is applied."""
    M = len(full)
    fc = ac_centre(full, m)
    D = fc[:, None] - fc[None, :]                        # D[s,j] = th_s - th_j
    B = T.shape[0]
    cov = boot_cov(T, full, m)
    var = np.diag(cov)
    se = np.sqrt(np.maximum(var[:, None] + var[None, :] - 2 * cov, 1e-12))
    np.fill_diagonal(se, np.inf)
    # bootstrap distribution of max |t| over pairs (centred at the full estimate)
    if mode == 'simultaneous':
        mx = np.empty(B)
        for b in range(B):
            d = T[b] - full
            Z = np.abs(d[:, None] - d[None, :]) / se
            mx[b] = Z.max()
        c = np.quantile(mx, 1 - alpha)
        crit = np.full(M, c)
    elif mode == 'marginal':   # max over pairs involving s, per s
        mxs = np.empty((B, M))
        for b in range(B):
            d = T[b] - full
            Z = np.abs(d[:, None] - d[None, :]) / se
            mxs[b] = Z.max(1)
        crit = np.quantile(mxs, 1 - alpha, axis=0)
    else:
        raise ValueError(mode)
    lo_diff = D - crit[:, None] * se        # lower bound on th_s - th_j
    sig_above = lo_diff > 0                 # s significantly above j
    np.fill_diagonal(sig_above, False)
    if mode == 'marginal':
        # for the rank of s we need pairs (s, j) at s's critical value
        n_below = sig_above.sum(1)          # j significantly below s
        n_above = (D.T - crit[:, None] * se.T > 0)   # j significantly above s, at s's crit
        np.fill_diagonal(n_above, False)
        n_above = n_above.sum(1)
    else:
        n_below = sig_above.sum(1)
        n_above = sig_above.sum(0)
    rlo = 1 + n_above
    rhi = M - n_below
    return rlo, rhi, crit


def certify(V, score, k, B=1000, alpha=0.05, rng=None, mode='simultaneous', T=None, full=None, m=None):
    rng = rng or np.random.default_rng(0)
    if T is None:
        full, T = bootstrap_scores(V, score, B, rng)
    rlo, rhi, crit = rank_bounds(full, T, alpha, mode, m=m)
    cin = rhi <= k
    cout = rlo > k
    # bootstrap stability: share of draws in which s is in the top-k
    order = np.argsort(-T, axis=1, kind='stable')[:, :k]
    pi = np.zeros(T.shape[1]); np.add.at(pi, order.ravel(), 1); pi /= T.shape[0]
    return dict(full=full, T=T, rlo=rlo, rhi=rhi, crit=crit, cin=cin, cout=cout,
                unc=~(cin | cout), pi=pi)


def certify_threshold(full, T, tau, alpha=0.05):
    """Simultaneous (max-|t| over statements) bootstrap CIs; certified above tau
    if the lower bound exceeds tau, certified below if the upper bound is below."""
    se = T.std(0, ddof=1) + 1e-12
    mx = (np.abs(T - full) / se).max(1)
    c = np.quantile(mx, 1 - alpha)
    return dict(above=(full - c * se) > tau, below=(full + c * se) < tau, crit=c)


# ---------------------------------------------------------------- round 3
def seat_test(full, T, k, alpha=0.05, m=None, calib='bonf'):
    """Intersection-union test of the seat claim  H1: s in top-k  (per-statement level alpha).
    H0: s not in top-k  <=>  some set S of k others has theta_j >= theta_s for all j in S.
    H0 is a union over S; it is rejected iff every H0_S is rejected (Berger 1982), and H0_S is
    rejected iff max_{j in S} t_sj > c.  This holds for every S iff the k-th smallest
    one-sided t_sj (j != s) exceeds c.  calib='bonf': c = z_{1-alpha/k} (guaranteed, asymptotic).
    calib='boot': c_s = (1-alpha) bootstrap quantile of max over the k others with the largest
    variance (the least-correlated, hence least favourable, set by Slepian) of the centred t*.
    Certified-out is the mirror image with M-k in place of k.
    Returns cin, cout (boolean arrays) and the critical values."""
    from scipy.stats import norm
    M = len(full)
    cov = boot_cov(T, full, m)
    var = np.diag(cov)
    se = np.sqrt(np.maximum(var[:, None] + var[None, :] - 2 * cov, 1e-12))
    np.fill_diagonal(se, np.inf)
    fc = ac_centre(full, m)
    t = (fc[:, None] - fc[None, :]) / se                  # t[s,j] > 0: s above j
    np.fill_diagonal(t, -np.inf)
    ts = np.sort(t, axis=1)                                # ascending; first entry -inf (diag)
    # k-th smallest over j != s  (index k since position 0 is the diagonal)
    kth_in = ts[:, k]
    tT = t.T.copy(); np.fill_diagonal(tT, -np.inf)          # tT[s,j] = t_js: j above s
    kth_out = np.sort(tT, axis=1)[:, M - k]                # (M-k)-th smallest of t_js
    if calib == 'bonf':
        cin_c = np.full(M, norm.ppf(1 - alpha / k)); cout_c = np.full(M, norm.ppf(1 - alpha / (M - k)))
    else:
        d = T - full
        order = np.argsort(-var)
        cin_c = np.empty(M); cout_c = np.empty(M)
        for s in range(M):
            oth = order[order != s]
            for nm, kk, arr in (('in', k, cin_c), ('out', M - k, cout_c)):
                S = oth[:kk]
                z = (d[:, [s]] - d[:, S]) / se[s, S] if nm == 'in' else (d[:, S] - d[:, [s]]) / se[s, S]
                arr[s] = np.quantile(z.max(1), 1 - alpha)
    return dict(cin=kth_in > cin_c, cout=kth_out > cout_c, crit_in=cin_c, crit_out=cout_c)


def np_ceiling(p, m, k, alpha=0.05):
    """Theorem 1 (oracle ceiling; called Theorem 2 in round-2 drafts, hence the JSON key names).  For each true top-k statement s, the largest power any
    per-statement level-alpha procedure can have for certifying s in the top-k, under
    independent Bernoulli(p_s) votes: the exact randomized UMP one-sided binomial test of
    p = q_s against p_s with m_s votes (q_s = k-th largest of the other rates).
    Returns per-statement power (0 for statements outside the true top-k)."""
    from scipy.stats import binom
    p = np.asarray(p, float); m = np.asarray(m, int)
    M = len(p); order = np.argsort(-p)
    pw = np.zeros(M)
    for s in order[:k]:
        others = np.delete(p, s)
        q = np.sort(others)[::-1][k - 1]
        if p[s] <= q:
            continue
        ms = m[s]
        # UMP level-alpha randomized test: reject if X > c, w.p. g if X == c
        sf = binom.sf(np.arange(ms + 1), ms, q)           # P(X > x)
        c = int(np.argmax(sf <= alpha))                    # smallest c with P(X>c) <= alpha
        g = (alpha - sf[c]) / binom.pmf(c, ms, q)
        pw[s] = binom.sf(c, ms, p[s]) + g * binom.pmf(c, ms, p[s])
    return pw
