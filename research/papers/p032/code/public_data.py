"""Public-data check of the error-dependence assumptions (revision 2).

Data: per-item correctness of 395 models on the Open LLM Leaderboard (v1) as
distributed with tinyBenchmarks (Polo et al., 2024; github.com/felipemaiapolo/
tinyBenchmarks, file tutorials/data/lb.pickle). `extract()` converts that pickle to
data/openllm_v1_correctness.npz with a restricted unpickler that only admits the two
numpy globals the file uses. TruthfulQA (stored as probabilities) is not used.

Questions (Sec. 7 of the paper):
  Q1  Does a one-factor Gaussian copula fitted to PAIRS of models predict how fast the
      probability that ALL r models fail an item decays with r (the quantity that sets
      the budget exponents of Theorems 2-4)?
  Q2  Are errors of same-lineage models (fine-tunes of one base model; a proxy for
      same-generation copies, rho_s) more correlated than errors of different-lineage
      models of the same accuracy (rho)?
  Q3  How does error correlation vary with the accuracy gap between two models?
Usage: python3 public_data.py            (writes ../results/r2_public_data.json, fig_r2_public.png)
       python3 public_data.py drop 0.9   (robustness: drop items >= 90% of models fail)
"""
from __future__ import annotations

import json
import os
import pickle
import re

import numpy as np
from scipy.stats import norm

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, "..", "data", "openllm_v1_correctness.npz")
OUT = os.path.join(HERE, "..", "results")
BENCH = ["mmlu", "arc", "hellaswag", "winogrande", "gsm8k"]


def extract(pkl_path):
    class R(pickle.Unpickler):
        def find_class(self, m, n):
            if n == "_frombuffer" and m in ("numpy.core.numeric", "numpy._core.numeric"):
                from numpy._core import numeric
                return numeric._frombuffer
            if (m, n) == ("numpy", "dtype"):
                return np.dtype
            raise pickle.UnpicklingError(f"blocked global {m}.{n}")
    with open(pkl_path, "rb") as f:
        d = R(f).load()
    blocks = {k: np.asarray(v["correctness"]) for k, v in d["data"].items()}
    mmlu = np.concatenate([blocks[k] for k in blocks if "hendrycks" in k], 0)
    np.savez_compressed(DATA, models=np.array([m.split("details_")[1] for m in d["models"]]),
                        mmlu=mmlu.astype(np.int8),
                        arc=blocks["harness_arc_challenge_25"].astype(np.int8),
                        hellaswag=blocks["harness_hellaswag_10"].astype(np.int8),
                        winogrande=blocks["harness_winogrande_5"].astype(np.int8),
                        gsm8k=blocks["harness_gsm8k_5"].astype(np.int8))


# Lineage from the model name (only unambiguous base-model strings; merges of several
# bases and names without a base string are 'other').
LINEAGES = [("mixtral-8x7b", r"mixtral"), ("mistral-7b", r"mistral"),
            ("llama2-13b", r"llama-?2-13b|llama2-13b|llama-2-13b"),
            ("llama2-7b", r"llama-?2-7b|llama2-7b"), ("yi-34b", r"yi-34b|yi_34b"),
            ("solar-10.7b", r"solar"), ("codellama", r"codellama")]


def lineage(name):
    l = name.lower()
    hits = [lab for lab, pat in LINEAGES if re.search(pat, l)]
    if len(hits) == 1:
        return hits[0]
    if hits == ["mixtral-8x7b", "mistral-7b"]:
        return "mixtral-8x7b"
    return "other"


# -------------------------------------------------------------- tetrachoric
_GLX, _GLW = np.polynomial.legendre.leggauss(64)


def bvn_upper(h, k, rho):
    """P(X >= h, Y >= k) for a standard bivariate normal with correlation rho (vectorised,
    Plackett/Owen integral with 64-point Gauss-Legendre)."""
    h, k, rho = np.broadcast_arrays(np.asarray(h, float), np.asarray(k, float), np.asarray(rho, float))
    r = 0.5 * rho[..., None] * (_GLX + 1.0)               # nodes on [0, rho]
    w = 0.5 * rho[..., None] * _GLW
    hh, kk = h[..., None], k[..., None]
    f = np.exp(-(hh ** 2 - 2 * r * hh * kk + kk ** 2) / (2 * (1 - r ** 2))) / np.sqrt(1 - r ** 2)
    return norm.sf(h) * norm.sf(k) + (w * f).sum(-1) / (2 * np.pi)


def tetrachoric(qa, qb, qab):
    """Correlation of latent Gaussians reproducing marginal error rates qa, qb and joint
    error rate qab (vectorised bisection on [-0.99, 0.995])."""
    ha, hb = norm.isf(qa), norm.isf(qb)
    lo = np.full(np.shape(qa), -0.99); hi = np.full(np.shape(qa), 0.995)
    for _ in range(45):
        mid = 0.5 * (lo + hi)
        big = bvn_upper(ha, hb, mid) > qab
        hi = np.where(big, mid, hi); lo = np.where(big, lo, mid)
    return 0.5 * (lo + hi)


# --------------------------------------------------- one-factor prediction of M_r
ZG = np.linspace(-9, 9, 1201); DZ = ZG[1] - ZG[0]; LPHI = norm.logpdf(ZG) + np.log(DZ)


def onefactor_Mr(qs, rho):
    """P(all overseers miss) for heterogeneous marginals qs under one-factor rho."""
    from scipy.special import logsumexp
    th = norm.isf(np.clip(qs, 1e-12, 1 - 1e-12))
    L = norm.logsf((th[:, None] - np.sqrt(rho) * ZG[None, :]) / np.sqrt(1 - rho)).sum(0)
    return float(np.exp(logsumexp(LPHI + L)))


def main(drop_floor=None):
    """drop_floor: if set (e.g. 0.9), items that at least this fraction of ALL models fail
    are removed first (a robustness check against mislabeled or unanswerable items)."""
    D = np.load(DATA, allow_pickle=False)
    models = D["models"]
    lin = np.array([lineage(m) for m in models])
    rng = np.random.default_rng(2026)
    res = {"n_models": int(len(models)),
           "lineage_counts": {l: int((lin == l).sum()) for l in sorted(set(lin))},
           "bench": {}}
    for b in BENCH:
        Y = D[b].astype(bool)                         # items x models, True = correct
        n_raw = Y.shape[0]
        if drop_floor is not None:
            Y = Y[(~Y).mean(1) < drop_floor]
        E = ~Y
        acc = Y.mean(0)
        nI = Y.shape[0]
        # ---- Q1: joint failure of r-panels drawn from an accuracy band
        band_lo, band_hi = np.percentile(acc, 40), np.percentile(acc, 60)
        band = np.where((acc >= band_lo) & (acc <= band_hi))[0]
        floor_all = float((E.mean(1) >= 0.95).mean())  # items >= 95% of all models fail
        rs = [1, 2, 3, 4, 6, 8, 12, 16, 24, 32, 48, 64]
        rs = [r for r in rs if r <= len(band)]
        # pairwise tetrachoric inside the band
        ia, ib = np.triu_indices(len(band), 1)
        sel = rng.choice(len(ia), size=min(4000, len(ia)), replace=False)
        A, Bm = band[ia[sel]], band[ib[sel]]
        qa, qb = E[:, A].mean(0), E[:, Bm].mean(0)
        qab = (E[:, A] & E[:, Bm]).mean(0)
        rho_pairs = tetrachoric(qa, qb, qab)
        rho_hat = float(np.median(rho_pairs))
        emp, pred, pred0 = [], [], []
        for r in rs:
            vals, pv = [], []
            for _ in range(200):
                p = rng.choice(band, size=r, replace=False)
                vals.append(E[:, p].all(1).mean())
                pv.append(onefactor_Mr(E[:, p].mean(0), rho_hat))
            emp.append(float(np.mean(vals))); pred.append(float(np.mean(pv)))
            pred0.append(float(np.mean([np.prod(E[:, rng.choice(band, r, replace=False)].mean(0))
                                        for _ in range(50)])))
        # ---- Q2: same-lineage vs different-lineage pairs at matched accuracy
        named = np.where(lin != "other")[0]
        same, diff = [], []
        for i_ in range(len(named)):
            for j_ in range(i_ + 1, len(named)):
                a_, b_ = named[i_], named[j_]
                if abs(acc[a_] - acc[b_]) > 0.02:
                    continue
                (same if lin[a_] == lin[b_] else diff).append((a_, b_))
        def pair_rho(pairs):
            if not pairs:
                return np.array([])
            P = np.array(pairs)
            qa, qb = E[:, P[:, 0]].mean(0), E[:, P[:, 1]].mean(0)
            return tetrachoric(qa, qb, (E[:, P[:, 0]] & E[:, P[:, 1]]).mean(0))
        rs_same, rs_diff = pair_rho(same), pair_rho(diff)
        # ---- Q3: correlation vs accuracy gap (random pairs over all models)
        m = len(models)
        ia, ib = rng.integers(0, m, 6000), rng.integers(0, m, 6000)
        ok = ia != ib
        ia, ib = ia[ok], ib[ok]
        gap = np.abs(acc[ia] - acc[ib])
        rg = tetrachoric(E[:, ia].mean(0), E[:, ib].mean(0), (E[:, ia] & E[:, ib]).mean(0))
        bins = [0, 0.02, 0.05, 0.1, 0.2, 0.5]
        by_gap = []
        for lo_, hi_ in zip(bins[:-1], bins[1:]):
            s_ = (gap >= lo_) & (gap < hi_)
            if s_.sum() >= 30:
                by_gap.append(dict(gap_lo=lo_, gap_hi=hi_, n=int(s_.sum()),
                                   median_rho=float(np.median(rg[s_])),
                                   q25=float(np.percentile(rg[s_], 25)),
                                   q75=float(np.percentile(rg[s_], 75))))
        # local decay exponent of the empirical M_r between r = 8 and the largest r
        def slope(r1, r2, v):
            i1, i2 = rs.index(r1), rs.index(r2)
            return float(-(np.log(v[i2]) - np.log(v[i1])) / (np.log(r2) - np.log(r1)))
        rmax = rs[-1]
        res["bench"][b] = dict(
            n_items=int(nI), n_items_raw=int(n_raw), band=[float(band_lo), float(band_hi)], n_band=int(len(band)),
            mean_err_band=float(E[:, band].mean()), rho_hat_band=rho_hat,
            rho_band_iqr=[float(np.percentile(rho_pairs, 25)), float(np.percentile(rho_pairs, 75))],
            items_failed_by_95pct=floor_all,
            r=rs, M_emp=emp, M_onefactor=pred, M_indep=pred0,
            slope_emp_8_to_max=slope(8, rmax, emp), slope_pred_8_to_max=slope(8, rmax, pred),
            ratio_emp_over_pred_at_rmax=emp[-1] / pred[-1],
            ratio_emp_over_indep_at_rmax=emp[-1] / pred0[-1],
            asymptotic_exponent_onefactor=(1 - rho_hat) / rho_hat,
            same_lineage=dict(n=int(len(rs_same)), median=float(np.median(rs_same)) if len(rs_same) else None,
                              iqr=[float(np.percentile(rs_same, 25)), float(np.percentile(rs_same, 75))] if len(rs_same) else None),
            diff_lineage=dict(n=int(len(rs_diff)), median=float(np.median(rs_diff)) if len(rs_diff) else None,
                              iqr=[float(np.percentile(rs_diff, 25)), float(np.percentile(rs_diff, 75))] if len(rs_diff) else None),
            rho_by_acc_gap=by_gap)
        # bootstrap over items for the same-vs-diff difference (median)
        if len(rs_same) and len(rs_diff):
            Ps, Pd = np.array(same), np.array(diff)
            boots = []
            for _ in range(200):
                it = rng.integers(0, nI, nI)
                Eb = E[it]
                def pr(P):
                    return tetrachoric(Eb[:, P[:, 0]].mean(0), Eb[:, P[:, 1]].mean(0),
                                       (Eb[:, P[:, 0]] & Eb[:, P[:, 1]]).mean(0))
                boots.append(np.median(pr(Ps)) - np.median(pr(Pd)))
            res["bench"][b]["same_minus_diff_median"] = float(np.median(rs_same) - np.median(rs_diff))
            res["bench"][b]["same_minus_diff_boot95"] = [float(np.percentile(boots, 2.5)),
                                                         float(np.percentile(boots, 97.5))]
        print(b, json.dumps({k: v for k, v in res["bench"][b].items()
                             if k not in ("M_emp", "M_onefactor", "M_indep", "r", "rho_by_acc_gap")}), flush=True)
    tag = "" if drop_floor is None else f"_drop{int(round(100 * drop_floor))}"
    res["drop_floor"] = drop_floor
    with open(os.path.join(OUT, f"r2_public_data{tag}.json"), "w") as f:
        json.dump(res, f, indent=1)
    if drop_floor is not None:
        return
    # figure
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    fig, ax = plt.subplots(1, 2, figsize=(10, 4))
    cols = ["#2a78d6", "#eb6834", "#1baf7a", "#eda100", "#e87ba4"]
    for c, b in zip(cols, BENCH):
        R = res["bench"][b]
        ax[0].loglog(R["r"], R["M_emp"], "o-", color=c, label=f"{b} (data)")
        ax[0].loglog(R["r"], R["M_onefactor"], "--", color=c)
    ax[0].set_xlabel("panel size r (models from the 40-60% accuracy band)")
    ax[0].set_ylabel("P(all r models fail an item)")
    ax[0].set_title("data (solid) vs one-factor fit to pairs (dashed)")
    ax[0].legend(fontsize=7)
    for c, b in zip(cols, BENCH):
        G = res["bench"][b]["rho_by_acc_gap"]
        ax[1].plot([0.5 * (g["gap_lo"] + g["gap_hi"]) for g in G], [g["median_rho"] for g in G], "o-", color=c, label=b)
    ax[1].set_xlabel("accuracy gap between the two models")
    ax[1].set_ylabel("median tetrachoric error correlation")
    ax[1].legend(fontsize=7)
    fig.tight_layout()
    fig.savefig(os.path.join(OUT, "fig_r2_public.png"), dpi=130)


if __name__ == "__main__":
    import sys
    if len(sys.argv) > 2 and sys.argv[1] == "extract":
        extract(sys.argv[2])
    elif len(sys.argv) > 2 and sys.argv[1] == "drop":
        main(drop_floor=float(sys.argv[2]))
    else:
        main()
