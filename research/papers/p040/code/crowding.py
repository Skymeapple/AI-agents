"""Round 4: the crowding ceiling (Theorem 2).

Theorem 1 (np_ceiling in certify.py) bounds the power of any per-statement-valid procedure by
the Neyman-Pearson test of a *single* null configuration (lower p_s to the cutoff q_s).  A valid
procedure must, however, hold its level at *every* configuration in which s is outside the
top-k, including those in which one or more of the statements just below the cutoff are in
fact above s.  Testing the true configuration p against any mixture Lambda of such null
configurations gives a tighter bound (least-favourable-distribution argument; Lehmann &
Romano, Testing Statistical Hypotheses, Sec. 3.8):

    P_p(s in C) <= NP power of  P_p  vs  P_Lambda = int P_{p'} dLambda(p').

Null family used here (independent Binomial(m_j, p_j) votes):
    for a in [q_s, p_s]: move s to a; u(a) = #{others with p_j >= a}; h = k - u(a) (>= 0);
    raise a uniformly random h-subset A of the r closest-below-a competitors J to a.
    Then exactly k others are >= a = p'_s, so s is not in T_k(p').
The likelihood ratio of the mixture against p is
    LR(X) = l_s(X_s) * e_h(l_j(X_j), j in J) / C(r, h),
with l_j(x) = (a/p_j)^x ((1-a)/(1-p_j))^(m_j-x) and e_h the elementary symmetric polynomial
(computed by an O(r h) dynamic programme in log space).  h = 0 (a = q_s) is Theorem 1.
Powers are Monte-Carlo estimates of the exact randomized NP test (critical value and
randomization estimated from N null draws).  Every (a, r) gives a valid bound; we select the
minimising (a, r) on one set of draws and re-estimate its power on fresh draws, so the reported
bound is not biased downward by the selection.
"""
import numpy as np
from scipy.special import gammaln
from certify import np_ceiling


def _log_esym(L, h):
    """log e_h of exp(L) along axis 1; L: N x r log-values.  Returns N-vector."""
    N, r = L.shape
    E = np.full((N, h + 1), -np.inf); E[:, 0] = 0.0
    for j in range(r):
        lj = L[:, [j]]
        E[:, 1:] = np.logaddexp(E[:, 1:], E[:, :-1] + lj)
    return E[:, h]


def _loglik_ratio(x, mm, a, pj):
    return x * (np.log(a) - np.log(pj)) + (mm - x) * (np.log1p(-a) - np.log1p(-pj))


def _np_power(L0, L1, alpha):
    """Power of the randomized NP test that rejects for small LR(null/alt), estimated from
    log-LR draws under the null (L0) and the alternative (L1)."""
    tol = 1e-9
    c = np.quantile(L0, alpha, method='lower')
    lo0 = np.mean(L0 < c - tol); eq0 = np.mean(np.abs(L0 - c) <= tol)
    g = 0.0 if eq0 == 0 else min(1.0, max(0.0, (alpha - lo0) / eq0))
    return float(np.mean(L1 < c - tol) + g * np.mean(np.abs(L1 - c) <= tol))


def mixture_power(p, m, s, k, a, r, N, rng, alpha=0.05):
    """NP power of P_p against the (a, r) null mixture for seat s.  Returns (power, h, r_used)."""
    p = np.asarray(p, float); m = np.asarray(m, int)
    oth = np.delete(np.arange(len(p)), s)
    po = p[oth]
    u = int((po >= a).sum())
    h = k - u
    if h <= 0:
        return None
    below = oth[po < a]
    below = below[np.argsort(-p[below], kind='stable')]
    r = int(min(r, len(below)))
    if r < h:
        return None
    J = below[:r]
    mJ, pJ = m[J], p[J]
    # null draws
    Xs0 = rng.binomial(m[s], a, N)
    P0 = np.broadcast_to(pJ, (N, r)).copy()
    # random h-subset per draw: argsort of uniforms
    sel = np.argsort(rng.random((N, r)), axis=1)[:, :h]
    np.put_along_axis(P0, sel, a, axis=1)
    XJ0 = rng.binomial(mJ, P0)
    # alternative draws
    Xs1 = rng.binomial(m[s], p[s], N)
    XJ1 = rng.binomial(mJ, np.broadcast_to(pJ, (N, r)))
    logC = gammaln(r + 1) - gammaln(h + 1) - gammaln(r - h + 1)
    out = []
    for Xs, XJ in ((Xs0, XJ0), (Xs1, XJ1)):
        Ls = _loglik_ratio(Xs, m[s], a, p[s])
        LJ = _loglik_ratio(XJ, mJ, a, pJ)
        out.append(Ls + _log_esym(LJ, h) - logC)
    return _np_power(out[0], out[1], alpha), h, r


def crowding_ceiling(p, m, k, alpha=0.05, rng=None, N_sel=3000, N_eval=12000,
                     t_grid=(0.25, 0.5, 0.75, 1.0), r_mult=(1, 2, 4, 8), r_cap=160, detail=False):
    """Per-seat Theorem-2 bound for every true top-k statement (0 for the others).
    Returns array of bounds (and, if detail, a list of dicts with the selected (a, r, h))."""
    rng = rng or np.random.default_rng(0)
    p = np.clip(np.asarray(p, float), 1e-6, 1 - 1e-6); m = np.asarray(m, int)
    th1 = np_ceiling(p, m, k, alpha)
    M = len(p); order = np.argsort(-p, kind='stable')
    bound = th1.copy(); info = []
    for s in order[:k]:
        if th1[s] <= 0:
            continue
        q = np.sort(np.delete(p, s))[::-1][k - 1]
        best = (th1[s], None)
        for t in t_grid:
            a = q + t * (p[s] - q)
            if t == 1.0:
                a = p[s] - 1e-9
            u = int((np.delete(p, s) >= a).sum()); h = k - u
            if h <= 0:
                continue
            tried = set()
            for rm in r_mult:
                r = int(min(r_cap, max(h, rm * h)))
                if r in tried:
                    continue
                tried.add(r)
                res = mixture_power(p, m, s, k, a, r, N_sel, rng, alpha)
                if res is not None and res[0] < best[0]:
                    best = (res[0], (a, r))
        if best[1] is not None:
            a, r = best[1]
            pw, h, r = mixture_power(p, m, s, k, a, r, N_eval, rng, alpha)
            bound[s] = min(th1[s], pw)
            info.append(dict(s=int(s), p=float(p[s]), m=int(m[s]), q=float(q), th1=float(th1[s]),
                             a=float(a), r=int(r), h=int(h), bound=float(bound[s])))
        else:
            info.append(dict(s=int(s), p=float(p[s]), m=int(m[s]), q=float(q), th1=float(th1[s]),
                             a=None, r=0, h=0, bound=float(th1[s])))
    return (bound, info) if detail else bound
