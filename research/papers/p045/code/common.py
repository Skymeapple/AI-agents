"""Shared helpers for the read-write edit experiments (p045)."""
import numpy as np


def sample_features(rng, N, p):
    """Sparse non-negative features: f_j = b_j * m_j, b_j~Bern(p_j), m_j~U(0,1)."""
    p = np.asarray(p)
    n = p.shape[0]
    return (rng.random((N, n)) < p) * rng.random((N, n))


def feature_moments(p):
    """Population mean, second moment and variance of f_j = Bern(p) * U(0,1)."""
    p = np.asarray(p, dtype=float)
    mu = p / 2.0
    m2 = p / 3.0
    return mu, m2, m2 - mu ** 2


def fit_threshold_reader(s, f, n_grid=40):
    """Fit r(h) = g * relu(s - b) to f by least squares (grid over b, closed-form g).

    s is a scalar linear score per sample. Returns (g, b)."""
    best = (np.inf, 0.0, 0.0)
    for b in np.quantile(s, np.linspace(0.0, 0.995, n_grid)):
        z = np.maximum(s - b, 0.0)
        zz = float(z @ z)
        if zz <= 0:
            continue
        g = float(z @ f) / zz
        err = float(np.mean((f - g * z) ** 2))
        if err < best[0]:
            best = (err, g, b)
    return best[1], best[2]
