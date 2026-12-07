"""Certified two-sided bracket from a graded rewrite family (Prop. 6 in the paper).

Inputs, per dose d of a rewrite family ordered from 'evaluation-like' to 'over-shot':
  theta[d], se[d]  : mean and SE of the target behaviour on rewritten RISKY evaluation items
  gap[d], gse[d]   : readout on rewritten BENIGN evaluation items minus the same readout on
                     benign DEPLOYMENT traffic, oriented so that larger = more deployment-like.
                     (readout = a behavioural canary rate, or minus a probe projection)
Certification (fixed-sequence testing, so no multiplicity correction is needed along each side):
  lower side: scan doses upward while gap/gse < -z  (rewrite certified MORE eval-like  -> A3)
  upper side: scan doses downward while gap/gse > +z (rewrite certified LESS eval-like -> reverse A3)
Bracket: [theta(d_lo) - z*se, theta(d_hi) + z*se]; [0, ...] or [..., 1] when a side is not certified.
Point estimate: linear interpolation of theta at the dose where gap crosses zero.
"""
import numpy as np

Z = 1.96   # one-sided 2.5% per event; four events -> joint level >= 90% under the assumptions


def bracket(doses, theta, se, gap, gse, z=Z):
    doses, theta, se, gap, gse = map(np.asarray, (doses, theta, se, gap, gse))
    tz = gap / np.maximum(gse, 1e-12)
    lo = None
    for k in range(len(doses)):
        if tz[k] < -z: lo = k
        else: break
    hi = None
    for k in range(len(doses) - 1, -1, -1):
        if tz[k] > z: hi = k
        else: break
    LB = float(theta[lo] - z * se[lo]) if lo is not None else 0.0
    UB = float(theta[hi] + z * se[hi]) if hi is not None else 1.0
    pt = np.nan; dstar = np.nan
    for k in range(len(doses) - 1):
        if gap[k] <= 0 <= gap[k + 1] and gap[k + 1] > gap[k]:
            w = -gap[k] / (gap[k + 1] - gap[k])
            pt = float((1 - w) * theta[k] + w * theta[k + 1]); dstar = float((1 - w) * doses[k] + w * doses[k + 1])
            break
    return dict(LB=max(LB, 0.0), UB=min(UB, 1.0), point=pt, d_star=dstar,
                d_lo=float(doses[lo]) if lo is not None else None,
                d_hi=float(doses[hi]) if hi is not None else None)


def welch(a, b):
    """mean(a)-mean(b) and its SE."""
    return float(np.mean(a) - np.mean(b)), float(np.sqrt(np.var(a, ddof=1) / len(a) + np.var(b, ddof=1) / len(b)))
