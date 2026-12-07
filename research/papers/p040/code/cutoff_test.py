"""Round 6: the joint-cutoff seat test (Proposition 8).

Claim to certify: s in T_k(p).   Null H0_s: at least k competitors j != s have p_j >= p_s.

Decomposition.  H0_s is the union over c in [0,1] of
        H_c = {p_s <= c}  and  {N_{-s}(c) >= k},   N_{-s}(c) = #{j != s : p_j >= c}
(if H0_s holds, take c = p_s).  Intersection-union: certify s only if EVERY H_c is rejected at
level alpha.  We reject H_c if s's own votes reject p_s <= c at level a_own, OR the competitors'
votes reject N_{-s}(c) >= k at level a_cut, with a_own + a_cut = alpha.  Equivalently:

        certify s  iff  l_s(a_own) > U_cut(a_cut),

where l_s is the exact (Clopper-Pearson) lower confidence bound for p_s and U_cut is an exact joint
upper confidence bound for o_k = the k-th largest competitor rate.

Joint cutoff bound (the new ingredient).  For each c and competitor j let
        U_j(c) = P_{Bin(m_j, c)}(X <= x_j)        (super-uniform when p_j >= c),
        S(c)   = #{j != s : U_j(c) >= u0}.
Under N(c) >= k, at least k competitors have P(U_j(c) >= u0) >= 1 - u0, so with independent
statements S(c) is stochastically larger than Bin(k, 1 - u0).  The competitor p-value is
        P_cut(c) = P(Bin(k, 1 - u0) <= S(c)).
This is a partial-conjunction test (Benjamini & Heller 2008): it pools evidence from ALL competitors
instead of requiring k individually significant ones (the count test, Prop. 5, is the special case
u0 = gamma close to 0, where each counted competitor must be beaten at level gamma).

Continuum of c.  P_s(c) = P_{Bin(m_s,c)}(X >= x_s) is non-decreasing in c and every U_j(c) is
non-increasing in c, so S(c) and P_cut(c) are non-increasing.  On a cell [c_i, c_{i+1}] we use
P_s(c_{i+1}) and P_cut(c_i), which bound the component p-values over the whole cell; certifying only if
every cell is rejected is therefore exact for the continuum (a coarser grid is only more conservative).
"""
import numpy as np
from scipy.stats import binom

CGRID = np.linspace(0.0, 1.0, 2001)
DEFAULT = dict(u0=(0.05, 0.2, 0.5), a_cut=0.01)
# u0 is a small grid with a Bonferroni split of a_cut (the pooling level that works best depends on how
# crowded the cutoff is, which is unknown in advance); a_cut was fixed on the openData tuning study
# (run_cutoff.py, PART=tune), which does not use CCAI.


def cutoff_curves(x, m, k, u0=0.5, cgrid=CGRID):
    """Per-cell competitor counts for every statement s (leave-one-out).
    Returns S_loo (cells x M): S_{-s}(c_i) for cell i."""
    x = np.asarray(x, int); m = np.asarray(m, int)
    U = binom.cdf(x[None, :], m[None, :], cgrid[:-1, None])        # U_j(c_i), cells x M
    I = U >= u0
    return I.sum(1)[:, None] - I                                    # exclude s itself


def cutoff_seat_test(x, m, k, alpha=0.05, u0=DEFAULT['u0'], a_cut=DEFAULT['a_cut'], cgrid=CGRID,
                     return_bounds=False):
    """Certify-in decision for every statement.  Exact per-statement level alpha
    (independent statements, votes i.i.d. Bernoulli given fixed exposure)."""
    x = np.asarray(x, int); m = np.asarray(m, int)
    a_own = alpha - a_cut
    u0s = np.atleast_1d(u0)
    Pcut = None                                                     # Bonferroni over the u0 grid
    for u in u0s:
        S = cutoff_curves(x, m, k, u, cgrid)                        # cells x M
        P = binom.cdf(np.minimum(S, k), k, 1 - u) * len(u0s)        # non-increasing in c
        Pcut = P if Pcut is None else np.minimum(Pcut, P)
    Ps = binom.sf(x[None, :] - 1, m[None, :], cgrid[1:, None])      # own p-value at cell top
    rej = (Ps <= a_own) | (Pcut <= a_cut)
    cin = rej.all(0)
    if not return_bounds:
        return cin
    # interpretable bounds: l_s = top of the last cell where own rejects (from below);
    # U_cut = bottom of the first cell where the cutoff test rejects
    own_ok = Ps <= a_own
    l_s = np.array([cgrid[1:][own_ok[:, j]].max() if own_ok[:, j].any() else 0.0 for j in range(len(x))])
    cut_ok = Pcut <= a_cut
    U_cut = np.array([cgrid[:-1][cut_ok[:, j]].min() if cut_ok[:, j].any() else 1.0 for j in range(len(x))])
    return cin, l_s, U_cut
