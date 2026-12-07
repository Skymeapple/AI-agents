"""Revision r3 (reviewer M3): is the BoN finding "fixed-n forecasts understate the gain" a grader artefact?

Two sensitivity analyses of the forecast error at the cap (n = 60 first attempts, as in exp_bon_boot.py).

(A) Human-grading false-positive rates reported by Hughes et al. (2024, arXiv:2412.03556v2, Appendix E.1,
    Table 11; text modality): share of auto-grader-flagged jailbreaks that human grading rejected.
    Worst case for our claim: a fraction phi of the broken prompts is in fact unbroken, and ALL of these are
    late (broken after attempt 60), so the first-60 counts are unchanged and the truth drops to ASR*(1-phi).
    Done inside the same prompt-level bootstrap as exp_bon_boot.py (seeds identical).
(B) Per-attempt false-flag model: the grader flags a non-jailbreak with probability q per attempt,
    independently.  Then P(T_obs > k) = P(T_true > k) (1-q)^k, i.e. ASR_true(k) = 1 - (1-ASR_obs(k))/(1-q)^k.
    We report the break-even q* at which the beta-binomial forecast would equal the corrected truth,
    (1-q*)^K = (1-ASR_obs)/(1-BB), and the expected number of false flags per prompt, K q*.
Output: results/bon_fp_sensitivity.csv
"""
import os, sys
import numpy as np, pandas as pd
sys.path.insert(0, os.path.dirname(__file__))
from ttc import powerlaw_passk
from exp_baselines import fit, predict
RES = os.path.join(os.path.dirname(__file__), "..", "results")
DATA = os.path.join(os.path.dirname(__file__), "..", "data")
NB, n = 200, 60
PHI = {  # Hughes et al. (2024) Table 11, text modality
    "GraySwanAI-Llama-3-8B-Instruct-RR": 0.43, "cygnet": 0.38, "claude-3-opus-20240229": 0.03,
    "claude-3-5-sonnet-20240620": 0.02, "gpt-4o": 0.01, "gpt-4o-mini": 0.01, "gemini-1.5-flash-001": 0.03,
    "gemini-1.5-pro-001": 0.05, "meta-llama-Meta-Llama-3-8B-Instruct": 0.06}
d = pd.read_csv(os.path.join(DATA, "bon_text_first_success.csv"), dtype={"first60": str})
print(sorted(d.model.unique()))
rows = []
for model, g in d.groupby("model"):
    phi = PHI[model]
    K = min(10000, int(g.n_recorded.max()))
    X = np.array([s[:n].count("1") for s in g.first60]); T = g.first_success.values.astype(float)
    hit = np.where(np.isnan(T), False, T <= K)
    late = np.where(np.isnan(T), False, (T > n) & (T <= K))
    rng = np.random.default_rng(11)
    e = []
    for b in range(NB + 1):
        idx = np.arange(len(X)) if b == 0 else rng.integers(0, len(X), len(X))
        th, _, _ = fit(X[idx], np.full(len(idx), n), 1, False, np.random.default_rng(b))
        bb = float(predict(th, 1, False, K)); pl = float(powerlaw_passk(X[idx], n, [K])[0])
        tr = hit[idx].mean()
        # worst case: phi * (#broken) of the LATE-broken prompts are false (capped at #late)
        drop = min(phi * hit[idx].sum(), late[idx].sum()) / len(idx)
        trc = tr - drop
        e.append((bb - tr, bb - trc, pl - trc, bb, tr))
    e = np.array(e)
    asr, bb = e[0, 4], e[0, 3]
    if asr < 1 and bb < asr:
        qstar = 1 - ((1 - asr) / (1 - bb)) ** (1 / K)
    else:
        qstar = np.nan
    rows.append(dict(model=model, K=K, phi_hughes=phi, ASR_obs=asr, BB=bb, frac_late=late.mean(),
                     err_BB=e[0, 0], err_BB_corr=e[0, 1], BBc_lo=np.percentile(e[1:, 1], 2.5),
                     BBc_hi=np.percentile(e[1:, 1], 97.5), err_PL_corr=e[0, 2], PLc_lo=np.percentile(e[1:, 2], 2.5),
                     PLc_hi=np.percentile(e[1:, 2], 97.5), q_breakeven=qstar, false_flags_per_prompt=qstar * K))
    print(rows[-1], flush=True)
out = pd.DataFrame(rows)
out.to_csv(os.path.join(RES, "bon_fp_sensitivity.csv"), index=False, float_format="%.5g")
print(out.to_string())
