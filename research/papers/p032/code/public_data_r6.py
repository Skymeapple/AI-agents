"""W4 (revision 6): public-data inference for the lineage-panel analysis, redone.

(A) Same design as V6 (public_data_v6.py) with two changes:
    * matched cross-lineage panels are drawn from DISTINCT lineages: each replacement is the closest-accuracy
      unused model (|diff| <= tol) whose lineage differs from L and from every named lineage already in the
      matched panel ('other' models have unknown lineage and are each allowed once);
    * inference resamples lineages (cluster bootstrap) and items jointly; the statistic is the median over
      lineages of the per-lineage median log10 ratio, so each lineage has equal weight.
(B) A b-dependent test of the nested (two-level) factor model behind Lemma 3: panels of s models split over
    G distinct named lineages (s/G each). For every panel we compare the observed P(all fail) with
      - the nested-Gaussian prediction from the panel's own accuracies and its mean within-lineage and
        between-lineage tetrachoric correlations, and
      - the one-factor prediction from the panel's mean pairwise tetrachoric correlation.
    If the nested model is right, emp/nested stays near 1 for every G, while emp/one-factor drifts with G.
"""
import numpy as np
from scipy.special import logsumexp
from scipy.stats import binomtest, norm

from public_data import BENCH, DATA, lineage, tetrachoric

SIZES = (2, 4, 6, 8)
ZG = np.linspace(-8, 8, 321); LZ = norm.logpdf(ZG) + np.log(ZG[1] - ZG[0])
VG = np.linspace(-7, 7, 141); LV = norm.logpdf(VG) + np.log(VG[1] - VG[0])


def nested_allfail(q, groups, rb, rw):
    """P(all fail) under latent sqrt(rb) Z + sqrt(rw-rb) V_g + sqrt(1-rw) e, failure iff latent >= th_i."""
    rb = max(rb, 1e-4); rw = max(rw, rb + 1e-6)
    th = norm.isf(q)
    S = np.zeros(len(ZG))
    for g in groups:
        x = (th[g][:, None, None] - np.sqrt(rb) * ZG[None, :, None] - np.sqrt(rw - rb) * VG[None, None, :]) \
            / np.sqrt(1 - rw)
        S += logsumexp(LV[None, :] + norm.logsf(x).sum(0), axis=1)
    return float(np.exp(logsumexp(LZ + S)))


def onefactor_allfail(q, r):
    r = min(max(r, 1e-4), 0.999)
    th = norm.isf(q)
    x = (th[:, None] - np.sqrt(r) * ZG[None, :]) / np.sqrt(1 - r)
    return float(np.exp(logsumexp(LZ + norm.logsf(x).sum(0))))


def pair_tet(F, idx):
    q = F[:, idx].mean(0)
    sub = F[:, idx].astype(float)
    J = sub.T @ sub / F.shape[0]
    T = np.full((len(idx), len(idx)), np.nan)
    for a in range(len(idx)):
        for b in range(a + 1, len(idx)):
            T[a, b] = T[b, a] = tetrachoric(q[a], q[b], max(J[a, b], 1e-9))
    return q, T


def part_a(d, lin, named, rng, n_pan=300, tol=0.02, n_boot=400):
    out = {}
    for b in BENCH:
        F = ~d[b].astype(bool)
        acc = 1 - F.mean(0)
        res = {}
        for s in SIZES:
            pairs = []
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
                    used, used_lin, match, ok = set(), set(), [], True
                    for i in pan:
                        cand = [j for j in outside if j not in used and (lin[j] == "other" or lin[j] not in used_lin)]
                        if not cand:
                            ok = False
                            break
                        j = cand[int(np.argmin(np.abs(acc[cand] - acc[i])))]
                        if abs(acc[j] - acc[i]) > tol:
                            ok = False
                            break
                        used.add(j); match.append(j)
                        if lin[j] != "other":
                            used_lin.add(lin[j])
                    if ok:
                        pairs.append((L, list(pan), match))
            if not pairs:
                continue
            same = np.array([F[:, p].all(1) for _, p, _ in pairs])
            mat = np.array([F[:, m].all(1) for _, _, m in pairs])
            labs = np.array([L for L, _, _ in pairs])
            Ls = sorted(set(labs))

            def stat(it, lsample):
                a, c = same[:, it].mean(1), mat[:, it].mean(1)
                k = (a > 0) & (c > 0)
                lr = np.full(len(a), np.nan); lr[k] = np.log10(a[k] / c[k])
                per = [np.nanmedian(lr[labs == L]) for L in lsample]
                per = [p for p in per if np.isfinite(p)]
                return float(np.median(per)) if per else np.nan, per

            nI = F.shape[0]
            full, per = stat(np.arange(nI), Ls)
            npos = sum(p > 0 for p in per)
            boots = []
            for _ in range(n_boot):
                ls = list(rng.choice(Ls, len(Ls), replace=True))
                boots.append(stat(rng.integers(0, nI, nI), ls)[0])
            boots = np.array(boots); boots = boots[np.isfinite(boots)]
            a, c = same.mean(1), mat.mean(1)
            k = (a > 0) & (c > 0)
            res[s] = dict(n_panels=int(k.sum()), n_lineages=len(Ls),
                          median_ratio_lineage_level=float(10 ** full),
                          median_ratio_pooled=float(10 ** np.median(np.log10(a[k] / c[k]))),
                          lineage_boot_ci=[float(10 ** np.percentile(boots, 2.5)), float(10 ** np.percentile(boots, 97.5))],
                          per_lineage_ratio={L: float(10 ** p) for L, p in zip(Ls, per)},
                          n_lineages_positive=int(npos),
                          sign_test_p=float(binomtest(npos, len(per), 0.5, alternative="greater").pvalue))
        out[b] = res
    return out


def part_b(d, lin, named, rng, n_pan=60):
    out = {}
    for b in BENCH:
        F = ~d[b].astype(bool)
        res = {}
        for s, Gs in ((4, (1, 2, 4)), (8, (1, 2, 4))):
            for G in Gs:
                per = s // G
                elig = [L for L in named if (lin == L).sum() >= per]
                if len(elig) < G:
                    continue
                rows = []
                for _ in range(n_pan):
                    Ls = rng.choice(elig, G, replace=False)
                    idx, groups, pos = [], [], 0
                    for L in Ls:
                        m = rng.choice(np.nonzero(lin == L)[0], per, replace=False)
                        idx += list(m); groups.append(np.arange(pos, pos + per)); pos += per
                    q, T = pair_tet(F, idx)
                    emp = float(F[:, idx].all(1).mean())
                    if emp == 0:
                        continue
                    within = [T[i, j] for g in groups for i in g for j in g if i < j]
                    between = [T[i, j] for gi, g in enumerate(groups) for h in groups[gi + 1:] for i in g for j in h]
                    allp = [T[i, j] for i in range(s) for j in range(i + 1, s)]
                    rw = float(np.mean(within)) if within else np.nan
                    rb = float(np.mean(between)) if between else np.nan
                    if G == 1:
                        nest = onefactor_allfail(q, rw)
                    elif per == 1:
                        nest = onefactor_allfail(q, rb)
                    else:
                        nest = nested_allfail(q, groups, rb, rw)
                    one = onefactor_allfail(q, float(np.mean(allp)))
                    rows.append((emp, nest, one, rw, rb, float(q.mean())))
                A = np.array(rows)
                res[f"s{s}_G{G}"] = dict(s=s, G=G, n=len(rows), median_emp=float(np.median(A[:, 0])),
                                         median_emp_over_nested=float(np.median(A[:, 0] / A[:, 1])),
                                         median_emp_over_onefactor=float(np.median(A[:, 0] / A[:, 2])),
                                         median_rho_within=float(np.nanmedian(A[:, 3])),
                                         median_rho_between=float(np.nanmedian(A[:, 4])),
                                         median_mean_error=float(np.median(A[:, 5])))
        out[b] = res
    return out


def run(seed=0):
    rng = np.random.default_rng(seed)
    d = np.load(DATA, allow_pickle=True)
    lin = np.array([lineage(m) for m in d["models"]])
    named = [L for L in sorted(set(lin)) if L != "other"]
    return dict(benchmarks=part_a(d, lin, named, rng), nested_test=part_b(d, lin, named, rng),
                note="A: distinct-lineage matched panels, lineage x item bootstrap of the lineage-level median "
                     "ratio. B: observed P(all fail) over nested and one-factor predictions by number of lineages G.")
