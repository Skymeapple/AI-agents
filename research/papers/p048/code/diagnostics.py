"""Emergence diagnostics on item-level cross-entropy trajectories.

All statistics take a scale axis s (natural log of compute) and a curve of
per-token cross-entropy CE(s) for an item (or for the population mean).

Key identity (exact, no independence assumption):
    SEM = prod_j p_j = exp(-L * CE),   so   ln(-ln SEM) = ln L + ln CE.
Sampled exact match crosses 1/2 exactly when CE = ln2 / L.
"""
import numpy as np

GUMBEL_WIDTH = np.log(np.log(10.0) / np.log(10.0 / 9.0))  # 3.0844 nats of ln CE


def crossing(s, y, level, direction="down"):
    """First s at which y crosses `level` (linear interpolation). nan if never."""
    y = np.asarray(y, float)
    if direction == "down":
        idx = np.where(y <= level)[0]
    else:
        idx = np.where(y >= level)[0]
    if len(idx) == 0:
        return np.nan
    k = idx[0]
    if k == 0:
        return s[0]
    y0, y1 = y[k - 1], y[k]
    if y1 == y0:
        return s[k]
    return s[k - 1] + (level - y0) * (s[k] - s[k - 1]) / (y1 - y0)


def width(s, m, lo=0.1, hi=0.9):
    """Scale distance between first crossings of lo and hi by an increasing metric."""
    a, b = crossing(s, m, lo, "up"), crossing(s, m, hi, "up")
    return b - a


def forecast_error(s, ce, L, onset_sem=0.05, lookback=1.0, min_pts=3):
    """Operational emergence test.

    A forecaster sees the CE trajectory only up to the onset (first point where
    SEM = exp(-L CE) >= onset_sem), fits a power law ln CE = a - alpha * s to
    the points within `lookback` nats of compute before onset, and predicts
    where CE reaches ln2/L (SEM = 1/2).  Returns (eps, alpha) where
    eps = s50_pred - s50_obs (nats of compute).  eps = +inf if the fitted
    trend never reaches the threshold; nan if the curve never emerges or the
    onset is too early to fit.
    """
    ce = np.maximum(np.asarray(ce, float), 1e-12)
    thr = np.log(2.0) / L
    s50 = crossing(s, ce, thr, "down")
    s_on = crossing(s, ce, -np.log(onset_sem) / L, "down")
    if np.isnan(s50) or np.isnan(s_on):
        return np.nan, np.nan
    sel = (s < s_on) & (s >= s_on - lookback)
    if sel.sum() < min_pts:
        return np.nan, np.nan
    A = np.vstack([np.ones(sel.sum()), s[sel]]).T
    coef, *_ = np.linalg.lstsq(A, np.log(ce[sel]), rcond=None)
    a, slope = coef
    alpha = -slope
    if alpha <= 1e-6:
        return np.inf, alpha
    s50_pred = (a - np.log(thr)) / alpha
    return s50_pred - s50, alpha


def concentration_excess(s, ce, start_level, floor=1e-2, window=np.log(2.0), grid=400,
                         return_fraction=False):
    """Max fraction of the total ln-CE drop that happens within any window of
    `window` nats of compute (one doubling by default), divided by the value
    a pure power law would give (window / range).  1 = power law; large =
    step.  With return_fraction=True returns (D, E), where D is the raw
    maximal fraction (null value window / range).  Uses the running-minimum envelope of ln CE between the first point
    with CE <= start_level and the first point with CE <= floor.
    """
    ce = np.maximum(np.asarray(ce, float), 1e-12)
    i0 = np.where(ce <= start_level)[0]
    nanret = (np.nan, np.nan) if return_fraction else np.nan
    if len(i0) == 0:
        return nanret
    i0 = i0[0]
    i1 = np.where(ce <= floor)[0]
    i1 = i1[0] if len(i1) else len(ce) - 1
    if i1 - i0 < 3:
        return nanret
    ss, yy = s[i0:i1 + 1], np.minimum.accumulate(np.log(ce[i0:i1 + 1]))
    R = ss[-1] - ss[0]
    if R <= window or yy[0] - yy[-1] <= 1e-9:
        return nanret
    fg = np.linspace(ss[0], ss[-1], grid)
    fy = np.interp(fg, ss, yy)
    k = max(1, int(round(window / (fg[1] - fg[0]))))
    drop = (fy[:-k] - fy[k:]).max() / (fy[0] - fy[-1])
    if return_fraction:
        return drop, drop / (window / R)
    return drop / (window / R)
