"""Round 4: the count seat test (Proposition 5).

Claim to certify: s in T_k(p) (s is among the k statements with the largest approval rates).
Null: some set S* of k others has p_j >= p_s for all j in S*.

Statistic.  For each statement, exact one-sided Clopper-Pearson bounds from its own votes
(x_j agrees out of m_j):
    lower bound  l_s(a2)      with  P(l_s(a2) > p_s) <= a2,
    upper bound  U_j(g)       with  P(U_j(g) < p_j) <= g.
Let C_s(g) = #{j != s : U_j(g) >= l_s(a2)}  ("competitors still plausibly at or above s").
Certify s in iff for some L in the grid:  C_s(g_L) <= k - 1 - L.

Validity.  On {l_s <= p_s}, every j in S* with U_j >= p_j is counted, so C_s >= k - F,
where F = #{j in S*: U_j(g) < p_j} ("falls").  Hence
    P(certify) <= a2 + sum_L P(F_L >= L + 1).
 * 'markov' calibration (any dependence between statements):  E F <= k g, so taking
   g_L = a1_L (L+1)/k gives P(F >= L+1) <= a1_L (Markov; this is the Bonferroni-type
   generalized-FWER bound of Lehmann & Romano 2005).  L = 0 is the Bonferroni seat test.
 * 'binom' calibration (independent statements): F is stochastically below Bin(k, g), so
   g_L is the largest g with P(Bin(k, g) >= L+1) <= a1_L.
Both are exact in finite samples (no normal approximation); only the votes on each statement
need to be i.i.d. Bernoulli given its exposure.  The out-claim is the mirror image with M-k.
"""
import numpy as np
from scipy.stats import beta, binom
from scipy.optimize import brentq

L_GRID = (0, 1, 3, 7, 15)


def cp_lower(x, m, a):
    x = np.asarray(x, float); m = np.asarray(m, float)
    out = np.zeros_like(x)
    ok = x > 0
    out[ok] = beta.ppf(a, x[ok], m[ok] - x[ok] + 1)
    return out


def cp_upper(x, m, g):
    x = np.asarray(x, float); m = np.asarray(m, float)
    out = np.ones_like(x)
    ok = x < m
    out[ok] = beta.ppf(1 - g, x[ok] + 1, m[ok] - x[ok])
    return out


def gamma_for(L, k, a1, calib):
    if calib == 'markov':
        return min(1.0, a1 * (L + 1) / k)
    f = lambda g: binom.sf(L, k, g) - a1          # P(Bin(k,g) >= L+1) - a1
    if f(1e-12) > 0:
        return 0.0
    return brentq(f, 1e-12, 1 - 1e-12)


def count_seat_test(x, m, k, alpha=0.05, calib='markov', L_grid=L_GRID, a2_frac=0.5, out_claims=False):
    """Returns dict(cin=bool array[, cout]) ; per-statement level alpha (exact)."""
    x = np.asarray(x, float); m = np.asarray(m, float); M = len(x)
    a2 = alpha * a2_frac; a1 = (alpha - a2) / len(L_grid)
    ls = cp_lower(x, m, a2)
    cin = np.zeros(M, bool)
    for L in L_grid:
        if L > k - 1:
            continue
        g = gamma_for(L, k, a1, calib)
        if g <= 0:
            continue
        U = cp_upper(x, m, g)
        srt = np.sort(U)
        C = M - np.searchsorted(srt, ls, side='left') - (U >= ls)   # #{j != s: U_j >= l_s}
        cin |= C <= k - 1 - L
    res = dict(cin=cin)
    if out_claims:   # mirror: s certified out if fewer than M-k others are plausibly at or below s
        res['cout'] = count_seat_test(m - x, m, M - k, alpha, calib, L_grid, a2_frac)['cin']
    return res
