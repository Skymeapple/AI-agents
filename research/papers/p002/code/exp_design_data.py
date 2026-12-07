"""Revision r4: the design effect on real data (paper Section 6.4).

The same first n rollouts per task, read two ways:
  FULL(n): all outcomes recorded -> success count X;
  FS(n):   only the index of the first success, censored at n (what an early-stopping harness keeps).
Target pass@k at k = s n, s in {1.25, 1.5, 2}.  For each design we use the best Hoeffding-certified linear
estimator for that design at the actual number of tasks M (LP on a p-grid, rigorous re-evaluation; see
exp_design_reach.upper), plus, for FULL, the closed-form free-zone estimator 1 - (1-s)^X of Proposition 7.
All intervals are valid for every law F of p and for fixed tasks.

  MATH / Pythia (Large Language Monkeys): 7 models x 128 problems, n in {16, 32}, 10 disjoint subsets each
      (exp_llm.subsets); within a subset the samples are put in a random order (exchangeable) to define the
      first success; truth = unbiased pass@k from all 10,000 samples.
  BoN jailbreaking: 9 models x 159 prompts, n in {20, 30} first attempts; truth = realised 1{T <= k}
      (for BoN the truth shares the first n attempts with the data; reported, but MATH is the clean test).
Outputs: results/design_data.csv, results/design_data_summary.csv
"""
import os, sys
import numpy as np, pandas as pd
sys.path.insert(0, os.path.dirname(__file__))
from exp_design_reach import upper
from exp_elbow_data import gt_interval
from exp_llm import subsets, unbiased, N as NLLM

RES = os.path.join(os.path.dirname(__file__), "..", "results")
DATA = os.path.join(os.path.dirname(__file__), "..", "data")
EPS = 0.05
SG = [1.25, 1.5, 2.0]
_cache = {}


def est(design, obs, n, k, M):
    key = (design, n, k, M)
    if key not in _cache:
        _cache[key] = upper(design, k, M, D=n, return_h=True)
    u = _cache[key]
    h = u["h"]
    # estimator of pass@k is 1 - mean h(obs); h approximates (1-p)^k
    idx = obs if design == "FULL" else obs - 1   # FS obs in 1..n+1
    return 1 - float(np.mean(h[idx])), u["R_up"]


def fs_obs(seq_bits, n):
    """seq_bits: array (M, n) of 0/1 -> first success index in 1..n, or n+1 if none."""
    any_ = seq_bits.any(axis=1)
    first = np.argmax(seq_bits, axis=1) + 1
    return np.where(any_, first, n + 1)


def rows_for(bits, n, truth_fn, tag):
    M = bits.shape[0]
    X = bits.sum(axis=1).astype(int); T = fs_obs(bits, n)
    out = []
    for s in SG:
        k = int(round(s * n)); tr = truth_fn(k)
        e_full, h_full = est("FULL", X, n, k, M)
        e_fs, h_fs = est("FS", T, n, k, M)
        e_gt, h_gt, _ = gt_interval(X, n, k) if k < 2 * n else (np.nan, np.nan, np.nan)
        out.append(dict(tag, n=n, k=k, s=k / n, M=M, truth=tr, fs_cost=float(np.mean(np.minimum(T, n))) / n,
                        full=e_full, full_half=h_full, fs=e_fs, fs_half=h_fs, gt=e_gt, gt_half=h_gt))
    return out


def main():
    rows = []
    cnt = pd.read_csv(os.path.join(RES, "llm_monkeys_math_pythia_counts.csv"))
    for mi, (model, g) in enumerate(sorted(cnt.groupby("model"), key=lambda t: t[0])):
        c = g.sort_values("problem_idx").n_correct.values
        for n in [16, 32]:
            rng = np.random.default_rng(7000 + 100 * mi + n)
            for si, X in enumerate(subsets(c, n, 1000 * mi + n)):   # same subsets as exp_llm / exp_elbow_data
                bits = np.zeros((len(X), n), dtype=bool)
                for i, x in enumerate(X):
                    bits[i, rng.choice(n, size=int(x), replace=False)] = True
                rows += rows_for(bits, n, lambda k: unbiased(c, NLLM, k), dict(data="MATH", model=model, subset=si))
        print(model, flush=True)
    d = pd.read_csv(os.path.join(DATA, "bon_text_first_success.csv"), dtype={"first60": str})
    for model, g in d.groupby("model"):
        T = g.first_success.values.astype(float)
        for n in [20, 30]:
            bits = np.array([[ch == "1" for ch in s[:n]] for s in g.first60])
            rows += rows_for(bits, n, lambda k: float(np.mean(np.where(np.isnan(T), False, T <= k))),
                             dict(data="BoN", model=model, subset=0))
    df = pd.DataFrame(rows)
    for m in ["full", "fs", "gt"]:
        df["err_" + m] = df[m] - df.truth
        df["cov_" + m] = np.where(df[m + "_half"].isna(), np.nan, (np.abs(df["err_" + m]) <= df[m + "_half"]).astype(float))
    df.to_csv(os.path.join(RES, "design_data.csv"), index=False, float_format="%.5g")
    summ = df.groupby(["data", "n", "s"]).agg(
        cells=("truth", "size"), M=("M", "first"),
        half_full=("full_half", "first"), half_fs=("fs_half", "first"), half_gt=("gt_half", "first"),
        mae_full=("err_full", lambda v: np.mean(np.abs(v))), mae_fs=("err_fs", lambda v: np.mean(np.abs(v))),
        mae_gt=("err_gt", lambda v: np.mean(np.abs(v))),
        fs_cost=("fs_cost", "mean"), cov_full=("cov_full", "mean"), cov_fs=("cov_fs", "mean"), cov_gt=("cov_gt", "mean")).reset_index()
    summ["width_ratio_fs_over_full"] = summ.half_fs / summ.half_full
    summ.to_csv(os.path.join(RES, "design_data_summary.csv"), index=False, float_format="%.4f")
    pd.set_option("display.width", 220)
    print(summ.to_string())


if __name__ == "__main__":
    main()
