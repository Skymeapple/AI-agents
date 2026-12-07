"""Revision-3 public-data analyses (reviewer M4).

P1  Lineage effect with cluster-aware inference: (a) permutation test that shuffles
    lineage labels across the 111 named models (group sizes kept); (b) per-lineage
    differences (median same-lineage rho minus median rho of that lineage's matched
    different-lineage pairs) and a sign test over lineages; (c) the same after removing
    near-duplicate models (per-item correctness agreement >= 0.99 on the benchmark).
P2  Uncertainty of emp/1F (Table 2): bootstrap over items, and over models (the 79-model
    band is subsampled to 64 models without replacement and panels of r = 32 drawn from it).
P3  Power law versus geometric decay of P(all r fail) over r = 4..64 (least squares on
    log M against log r, and against r), with and without the 90% item filter.
Usage: python3 public_data_r3.py   -> ../results/r3_public.json
"""
import json
import os

import numpy as np

from public_data import DATA, OUT, BENCH, lineage, tetrachoric, onefactor_Mr

rng = np.random.default_rng(3033)


def pair_rho(E, P):
    P = np.asarray(P)
    return tetrachoric(E[:, P[:, 0]].mean(0), E[:, P[:, 1]].mean(0), (E[:, P[:, 0]] & E[:, P[:, 1]]).mean(0))


def matched_pairs(acc, idx):
    out = []
    for a in range(len(idx)):
        for b in range(a + 1, len(idx)):
            if abs(acc[idx[a]] - acc[idx[b]]) <= 0.02:
                out.append((idx[a], idx[b]))
    return np.array(out)


def lineage_stats(E, acc, named, lin, rho_cache):
    P = matched_pairs(acc, named)
    r = np.array([rho_cache[(a, b)] for a, b in P])
    same = lin[P[:, 0]] == lin[P[:, 1]]
    return P, r, same


def p1(E, acc, lin, named, n_perm=2000):
    P = matched_pairs(acc, named)
    rho = pair_rho(E, P)
    cache = {(a, b): v for (a, b), v in zip(map(tuple, P), rho)}
    same = lin[P[:, 0]] == lin[P[:, 1]]
    obs = float(np.median(rho[same]) - np.median(rho[~same]))
    # (a) permutation over lineage labels of the named models
    perm = []
    labs = lin[named].copy()
    for _ in range(n_perm):
        L = lin.copy(); L[named] = rng.permutation(labs)
        s = L[P[:, 0]] == L[P[:, 1]]
        if s.sum() and (~s).sum():
            perm.append(np.median(rho[s]) - np.median(rho[~s]))
    perm = np.array(perm)
    p_perm = float((1 + (perm >= obs).sum()) / (1 + len(perm)))
    # (b) per-lineage
    per = {}
    for l in sorted(set(lin[named])):
        inl = (lin[P[:, 0]] == l) | (lin[P[:, 1]] == l)
        s = inl & same; d = inl & ~same
        if s.sum() >= 3 and d.sum() >= 3:
            per[l] = dict(n_same=int(s.sum()), n_diff=int(d.sum()),
                          diff=float(np.median(rho[s]) - np.median(rho[d])))
    npos = sum(v["diff"] > 0 for v in per.values())
    from scipy.stats import binomtest
    p_sign = float(binomtest(npos, len(per), 0.5, alternative="greater").pvalue) if per else None
    return dict(obs=obs, n_pairs=int(len(P)), n_same=int(same.sum()), perm_p=p_perm,
                perm_q975=float(np.percentile(perm, 97.5)), per_lineage=per,
                n_lineages_positive=int(npos), n_lineages=len(per), sign_test_p=p_sign)


def dedup(E, idx, thresh=0.99):
    """Greedy removal of near-duplicates: drop a model if its per-item correctness agrees with an
    already kept model on >= thresh of items."""
    keep = []
    for i in idx:
        if all((E[:, i] == E[:, j]).mean() < thresh for j in keep):
            keep.append(i)
    return np.array(keep)


def p2(E, acc, n_boot=100):
    lo, hi = np.percentile(acc, 40), np.percentile(acc, 60)
    band = np.where((acc >= lo) & (acc <= hi))[0]
    nI = E.shape[0]
    def fit_rho(Eb, models):
        ia, ib = np.triu_indices(len(models), 1)
        sel = rng.choice(len(ia), size=min(1500, len(ia)), replace=False)
        return float(np.median(pair_rho(Eb, np.stack([models[ia[sel]], models[ib[sel]]], 1))))
    def ratio(Eb, models, r, n_pan=60):
        rh = fit_rho(Eb, models)
        emp, pred = [], []
        for _ in range(n_pan):
            p = rng.choice(models, size=r, replace=False)
            emp.append(Eb[:, p].all(1).mean()); pred.append(onefactor_Mr(Eb[:, p].mean(0), rh))
        return float(np.mean(emp) / np.mean(pred))
    item64, model32 = [], []
    for _ in range(n_boot):
        it = rng.integers(0, nI, nI)
        Eb = E[it]
        item64.append(ratio(Eb, band, 64))
        sub = rng.choice(band, size=64, replace=False)
        model32.append(ratio(Eb, sub, 32))
    q = lambda v: [float(np.percentile(v, 2.5)), float(np.percentile(v, 97.5))]
    return dict(n_band=int(len(band)), item_boot_ratio64_ci=q(item64), item_boot_ratio64_median=float(np.median(item64)),
                item_and_model_ratio32_ci=q(model32), item_and_model_ratio32_median=float(np.median(model32)))


def p3(R):
    r = np.array(R["r"], float); M = np.array(R["M_emp"])
    s = (r >= 4)
    x, y = r[s], np.log(M[s])
    out = {}
    for name, X in (("power", np.log(x)), ("geometric", x)):
        A = np.stack([np.ones_like(X), X], 1)
        coef, res, *_ = np.linalg.lstsq(A, y, rcond=None)
        out[name] = dict(slope=float(coef[1]), rss=float(((A @ coef - y) ** 2).sum()))
    out["rss_ratio_geometric_over_power"] = out["geometric"]["rss"] / out["power"]["rss"]
    return out


def main():
    D = np.load(DATA, allow_pickle=False)
    models = D["models"]
    lin = np.array([lineage(m) for m in models])
    named = np.where(lin != "other")[0]
    res = {}
    full = json.load(open(os.path.join(OUT, "r2_public_data.json")))["bench"]
    drop = json.load(open(os.path.join(OUT, "r2_public_data_drop90.json")))["bench"]
    for b in BENCH:
        E = ~D[b].astype(bool)
        acc = 1 - E.mean(0)
        out = dict(lineage=p1(E, acc, lin, named))
        nd = dedup(E, named)
        out["lineage_dedup"] = p1(E, acc, lin, nd, n_perm=1000)
        out["lineage_dedup"]["n_models_kept"] = int(len(nd))
        out["panel_ci"] = p2(E, acc)
        out["decay_fit_full"] = p3(full[b]); out["decay_fit_drop90"] = p3(drop[b])
        res[b] = out
        print(b, json.dumps(out, default=float)[:1500], flush=True)
    with open(os.path.join(OUT, "r3_public.json"), "w") as f:
        json.dump(res, f, indent=1)


if __name__ == "__main__":
    main()
