"""Revision r3: the k < 2n "free zone" on real data.

Proposition 7 (paper): for n < k < 2n the statistic Z = 1 - (1 - k/n)^X (a binomial Good-Toulmin estimator) has
|E_p Z - pass@k(p)| <= b_n(k) := sup_p |(1 - p k/n)^n - (1-p)^k| and range [0, k/n], so
   mean(Z) +- ( b_n(k) + (k/n) sqrt(ln(2/eps)/(2M)) )
is a 95% interval for pass@k valid for every F (and for fixed, non-identical tasks).  For k <= n we use the
unbiased estimator of Chen et al. (range 1, no bias).  b_n(k) is computed on a fine grid with a Lipschitz slack.

We evaluate the point estimate and the interval against ground truth at s = k/n in {1, 1.25, 1.5, 1.75, 1.9}
and, for contrast, report the beta-binomial (BB) and power-law forecasts at the same k and at s in {4, 16}.
  MATH / Pythia (Large Language Monkeys): 7 models x 128 problems, the 10 disjoint subsets of exp_llm.py,
      n in {16, 32, 64, 128}; truth = unbiased pass@k from all 10,000 samples.
  BoN jailbreaking: 9 models x 159 prompts, n in {15, 30, 60} first attempts; truth = realised 1{T <= k}.
Outputs: results/elbow_data.csv, results/elbow_data_summary.csv
"""
import os, sys
import numpy as np, pandas as pd
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(__file__))
from ttc import powerlaw_passk, unbiased_passk
from exp_baselines import fit, predict
from exp_llm import subsets, unbiased, N as NLLM

RES = os.path.join(os.path.dirname(__file__), "..", "results")
DATA = os.path.join(os.path.dirname(__file__), "..", "data")
EPS = 0.05
SGRID = [1.0, 1.25, 1.5, 1.75, 1.9, 2.5, 3.0, 4.0, 16.0]   # r4: 2.5 and 3 added (reviewer r4 M5)


def gt_bias(n, k, m=2_000_001):
    p = np.linspace(0, 1, m)
    s = k / n
    f = np.abs((1 - p * s) ** n - (1 - p) ** k)
    lip = n * s * max(1.0, s - 1) ** (n - 1) + k   # |d/dp (1-ps)^n| <= n s max|1-ps|^(n-1); |d/dp (1-p)^k| <= k
    return float(f.max() + lip * (p[1] - p[0]) / 2)


def gt_interval(X, n, k):
    M = len(X); s = k / n
    if k <= n:
        est = unbiased_passk(X, n, k); b = 0.0; R = 1.0
    else:
        est = float(np.mean(1 - (1 - s) ** X)); b = gt_bias(n, k); R = s
    half = b + R * np.sqrt(np.log(2 / EPS) / (2 * M))
    return est, half, b


def evaluate(X, n, truth_fn, tag):
    th, _, _ = fit(X, np.full(len(X), n), 1, False, np.random.default_rng(0))
    rows = []
    ks = sorted(set(int(round(s * n)) for s in SGRID))
    pl = powerlaw_passk(X, n, ks)
    for j, k in enumerate(ks):
        tr = truth_fn(k)
        r = dict(tag, n=n, k=k, s=k / n, truth=tr, BB=float(predict(th, 1, False, k)), PL=float(pl[j]))
        if k < 2 * n:
            est, half, b = gt_interval(X, n, k)
            r.update(GT=est, GT_half=half, GT_bias=b, GT_cover=abs(est - tr) <= half)
        rows.append(r)
    return rows


def math_job(args):
    model, c, n, mi = args
    out = []
    for si, X in enumerate(subsets(c, n, 1000 * mi + n)):
        out += evaluate(X, n, lambda k: unbiased(c, NLLM, k), dict(data="MATH", model=model, subset=si))
    return out


def main():
    cnt = pd.read_csv(os.path.join(RES, "llm_monkeys_math_pythia_counts.csv"))
    jobs = []
    for mi, (model, g) in enumerate(sorted(cnt.groupby("model"), key=lambda t: t[0])):
        c = g.sort_values("problem_idx").n_correct.values
        for n in [16, 32, 64, 128]:
            jobs.append((model, c, n, mi))
    with Pool(int(os.environ.get("NPROC", 4))) as pool:
        rows = [r for rr in pool.map(math_job, jobs, chunksize=1) for r in rr]
    d = pd.read_csv(os.path.join(DATA, "bon_text_first_success.csv"), dtype={"first60": str})
    for model, g in d.groupby("model"):
        T = g.first_success.values.astype(float)
        for n in [15, 30, 60]:
            X = np.array([s[:n].count("1") for s in g.first60])
            rows += evaluate(X, n, lambda k: float(np.mean(np.where(np.isnan(T), False, T <= k))),
                             dict(data="BoN", model=model, subset=0))
    df = pd.DataFrame(rows)
    for m in ["GT", "BB", "PL"]:
        df["err_" + m] = df[m] - df.truth
    df.to_csv(os.path.join(RES, "elbow_data.csv"), index=False, float_format="%.5g")
    df["band"] = np.where(df.s < 2, "s<2", np.where(df.s < 4, "2<s<4", np.where(df.s <= 4, "s=4", "s=16")))
    # r4 (reviewer M5): for BoN at s = 1 the truth 1{T <= n} is a function of the data; flag and exclude
    df["truth_from_data"] = (df.data == "BoN") & (df.s <= 1)
    summ = df[~df.truth_from_data].groupby(["data", "band"]).agg(
        cells=("truth", "size"),
        mae_GT=("err_GT", lambda v: np.nanmean(np.abs(v))), mae_BB=("err_BB", lambda v: np.mean(np.abs(v))),
        mae_PL=("err_PL", lambda v: np.mean(np.abs(v))), max_GT=("err_GT", lambda v: np.nanmax(np.abs(v))),
        max_BB=("err_BB", lambda v: np.max(np.abs(v))), max_PL=("err_PL", lambda v: np.max(np.abs(v))),
        cover_GT=("GT_cover", lambda v: np.nan if v.isna().all() else float(v.dropna().astype(bool).mean())),
        half_GT_median=("GT_half", "median"), bias_GT_max=("GT_bias", "max")).reset_index()
    summ.to_csv(os.path.join(RES, "elbow_data_summary.csv"), index=False, float_format="%.4f")
    by_s = df[~df.truth_from_data].groupby(["data", "s"]).agg(mae_GT=("err_GT", lambda v: np.mean(np.abs(v))),
                                                  mae_BB=("err_BB", lambda v: np.mean(np.abs(v))),
                                                  mae_PL=("err_PL", lambda v: np.mean(np.abs(v))),
                                                  cover=("GT_cover", lambda v: np.nan if v.isna().all() else float(v.dropna().astype(bool).mean())),
                                                  half=("GT_half", "median"))   # r4: fixed object-dtype mean (m5)
    pd.set_option("display.width", 200)
    print(summ.to_string()); print(by_s.to_string())


if __name__ == "__main__":
    main()
