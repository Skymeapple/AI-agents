"""Core of the substitution model of explanation use (Section 3 of paper.md).

A case x is scored by the AI as m_A = w_A . x. An explanation reveals the
per-feature contributions c_j = w_A,j x_j for j in a shown set S. A user who
holds a belief u_j about feature j's weight replaces a fraction alpha of the
AI's contribution by their own:   m = m_A + sum_{j in S} alpha (u_j - w_A,j) x_j.

With model error delta_j ~ N(0, a_j^2) and user error eta_j ~ N(0, b_j^2), the
error of the final score given x is Gaussian with variance
    v_S(x) = sum_{j not in S} a_j^2 x_j^2 + sum_{j in S} [(1-alpha)^2 a_j^2 + alpha^2 b_j^2] x_j^2
and the per-feature gain of showing j is
    g_j(x) = alpha x_j^2 [(2 - alpha) a_j^2 - alpha b_j^2].
"""
import numpy as np
from scipy.stats import norm


def gain(x, a, b, alpha):
    """Variance reduction from showing each feature (array, same shape as x)."""
    with np.errstate(invalid="ignore"):
        g = alpha * x ** 2 * ((2 - alpha) * a ** 2 - alpha * b ** 2)
    return np.where(np.isfinite(b), g, -np.inf)


def select(rule, x, c, a, b, alpha, k, rng, known=None):
    """Return a boolean mask (n, d) of shown features for each case.

    rule: 'none' | 'top_attr' | 'random' | 'known_top_attr' | 'complement'
    x, c: (n, d) inputs and AI contributions. a, b: (d,) error sds (b=inf: unknown).
    """
    n, d = x.shape
    mask = np.zeros((n, d), bool)
    if rule == "none" or k == 0:
        return mask
    if rule == "top_attr":
        score = np.abs(c)
    elif rule == "random":
        score = rng.random((n, d))
    elif rule == "known_top_attr":
        score = np.where(np.isfinite(b)[None, :], np.abs(c), -np.inf)
    elif rule == "complement":
        g = gain(x, a[None, :], b[None, :], alpha)
        score = np.where(g > 0, g, -np.inf)  # never show a feature with g <= 0
    else:
        raise ValueError(rule)
    idx = np.argsort(-score, axis=1)[:, :k]
    rows = np.arange(n)[:, None]
    mask[rows, idx] = True
    mask &= np.isfinite(score)
    return mask


def analytic_accuracy(mu, v, sigma_eps):
    """P(sign(mu + e) == sign(mu + eps)), e ~ N(0, v), eps ~ N(0, sigma_eps^2)."""
    p_true = norm.cdf(mu / sigma_eps)
    p_dec = norm.cdf(mu / np.sqrt(np.maximum(v, 1e-300)))
    p_dec = np.where(v <= 0, (mu > 0).astype(float), p_dec)
    return p_true * p_dec + (1 - p_true) * (1 - p_dec)
