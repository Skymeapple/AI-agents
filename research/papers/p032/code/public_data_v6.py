"""V6 (revision 5): does lineage diversity lower the probability that a whole panel fails?

For every name-identified lineage L with at least s models and panel size s in {2, 3, 4, 6, 8},
draw up to 300 random s-subsets of L (a "sibling-free" same-lineage panel, the analogue of s copies
of one generation). Build an accuracy-matched cross-lineage panel by replacing each member with the
not-yet-used model outside L whose benchmark accuracy is closest (|difference| <= 0.02; otherwise
the panel is dropped). Compare P(all s models fail an item). Lineage labels are name-based and the
'other' pool may contain unlabeled fine-tunes of L, which biases the comparison toward no effect.
Inference: lineage-level sign test of the per-lineage median log ratio, and an item bootstrap
(200 resamples) of the pooled median log ratio.
"""
import numpy as np
from scipy.stats import binomtest

from public_data import DATA, BENCH, lineage

SIZES = (2, 3, 4, 6, 8)


def run(seed=0, n_pan=300, tol=0.02, n_boot=200):
    rng = np.random.default_rng(seed)
    d = np.load(DATA, allow_pickle=True)
    models = d["models"]
    lin = np.array([lineage(m) for m in models])
    named = [L for L in sorted(set(lin)) if L != "other"]
    out = dict(sizes=list(SIZES), tol=tol, benchmarks={})
    for b in BENCH:
        C = d[b].astype(bool)                     # items x models, True = correct
        F = ~C
        acc = C.mean(0)
        res = {}
        for s in SIZES:
            pairs = []                            # (lineage, same_idx, matched_idx)
            for L in named:
                idx = np.nonzero(lin == L)[0]
                if len(idx) < s:
                    continue
                outside = np.nonzero(lin != L)[0]
                seen = set()
                for _ in range(n_pan):
                    pan = tuple(sorted(rng.choice(idx, s, replace=False)))
                    if pan in seen:
                        continue
                    seen.add(pan)
                    used, match, ok = set(), [], True
                    for i in pan:
                        cand = [j for j in outside if j not in used]
                        j = cand[int(np.argmin(np.abs(acc[cand] - acc[i])))]
                        if abs(acc[j] - acc[i]) > tol:
                            ok = False
                            break
                        used.add(j); match.append(j)
                    if ok:
                        pairs.append((L, list(pan), match))
            if not pairs:
                continue
            same = np.array([F[:, p].all(1) for _, p, _ in pairs])    # panels x items
            mat = np.array([F[:, m].all(1) for _, _, m in pairs])
            ps, pm = same.mean(1), mat.mean(1)
            okp = (ps > 0) & (pm > 0)
            lr = np.log10(ps[okp] / pm[okp])
            labs = np.array([L for L, _, _ in pairs])[okp]
            per = {L: float(np.median(lr[labs == L])) for L in sorted(set(labs))}
            npos = sum(v > 0 for v in per.values())
            sign_p = float(binomtest(npos, len(per), 0.5, alternative="greater").pvalue) if per else None
            # item bootstrap of the pooled median log ratio
            nI = F.shape[0]
            boots = []
            for _ in range(n_boot):
                it = rng.integers(0, nI, nI)
                a, c = same[:, it].mean(1), mat[:, it].mean(1)
                k = (a > 0) & (c > 0)
                boots.append(np.median(np.log10(a[k] / c[k])))
            res[s] = dict(n_panels=int(okp.sum()), median_log10_ratio=float(np.median(lr)),
                          frac_same_higher=float((lr > 0).mean()),
                          median_p_same=float(np.median(ps)), median_p_matched=float(np.median(pm)),
                          boot_ci=[float(np.percentile(boots, 2.5)), float(np.percentile(boots, 97.5))],
                          per_lineage=per, n_lineages_positive=int(npos), n_lineages=len(per),
                          sign_test_p=sign_p)
        out["benchmarks"][b] = res
    return out
