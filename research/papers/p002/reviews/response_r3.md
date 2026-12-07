# Response to Review Round 3 (p002)

We thank the area chair for a careful report, including the rerun of six scripts and the line-by-line proof check. The verdict was "workshop-strong, not yet a main-track accept", with novelty 5 and significance 5. We agree with the diagnosis, and this response begins with it.

## Diagnosis and the new contribution

**Why r2 was not a strong accept.** Its headline, k* = Θ(n·min{log M, n}), is the pass@k face of a phase transition already known in the same sampling model: t ≍ log N in Tian–Kong–Valiant and Vinayak et al. An expert would say "yes, moments run out at log M". Beyond the rate, r2's sharp-structure claims were numerical, and some were over-read: "scale collapse is what Theorem 5 predicts", "sharp constants", and "the realised misses bear out the local bound". Nothing told a practitioner *where* safe extrapolation ends.

**What we looked for.** We wanted a statement of the form "I did not know that, and it matters": a sharp, memorable boundary with a mechanism, a proof where possible, and data. Following the reviewer's Question 3 (a Poissonised limit), we found one.

**New contribution (r3).**
1. **Theorem 6 (Poisson limit; Section 5.3).** As n → ∞ at fixed s = k/n, the finite-task problem converges to a Poisson-mixture problem: estimate 1 − E_G e^{−sλ} (one minus a Laplace transform) from M Poisson-mixture counts. Lower bounds converge with explicit error 2MΛ/n + O(1/n), using Barbour–Hall Poisson approximation. Certified linear intervals converge as well. This **proves** the scale collapse that r2 only observed. It also shows that pass@k extrapolation *is* a Good–Toulmin problem with a known number of species.
2. **The elbow at k = 2n (Proposition 7 and conjecture; Section 5.4).**
   - *Proven:* for s ≤ 2 in the limit, and s < 2 at finite n with an explicit bias b_n(k) → 0 (tabulated), the closed-form statistic 1 − (1 − k/n)^X gives an assumption-free interval with error O(M^{−1/2}).
   - *Proven for s > 2:* achievable exponent ≥ 1/(2 + 1.763s), and a Θ(log M) horizon.
   - *Computed:* rigorous upper and lower bounds for the limit problem, 11 values of s × M = 10²…10¹⁰ (`exp_poisson.py`). Their local exponents are close to **1/s**: e.g. s = 3: [0.324, 0.364]; s = 4: [0.253, 0.282]; for s ≥ 6 they are 3–36% above 1/s and still decreasing in M. This is the pass@k analogue of the Polyanskiy–Wu rate n^{−min{1/(r+1), 1/2}} for Fisher's species problem, with s = r + 1. We state it as a conjecture, not a theorem.
   - *Practical reading:* extrapolation up to 2× the sampled budget is free. Beyond that, each extra multiple of n costs a factor 1/δ in the number of tasks.
3. **Free-zone test on real data (Section 6.4).** On MATH/Pythia and BoN, the Proposition 7 interval covered in all 1,535 cells with k < 2n. Its point error was close to a well-fitted beta-binomial (MAE 0.027 vs 0.023). Beyond 2n parametric errors grew 2–3×.
4. **Grader false-positive sensitivity (Section 6.2).** Uses the human-graded false-positive rates that Hughes et al. report.

We retitled the paper ("Twice Is Free, Beyond Is Logarithmic: Pass@k Extrapolation as a Good–Toulmin Problem") and rewrote it around these results. Theorem 5 remains, repositioned as a rate result that transfers a known phenomenon. We do not call this a breakthrough. The exponent beyond 2n is a conjecture with numerical support, and Limitations says so.

---

## Major issues

### M1. The min{log M, n} transition is known (TKV/VKVK); engage with that and with incidence extrapolation

**Accepted.** Section 2 now has a paragraph on Tian, Kong & Valiant [2017], Vinayak, Kong, Valiant & Kakade [2019] (ICML, now cited) and Raghunathan, Valiant & Zou [2017] (now cited). It states plainly that the *existence* of the log barrier is not new. It also says precisely what does not follow from their results. Their guarantees are for the mixing law in W1. pass@k has Lipschitz constant k, so a W1 error of order 1/n yields only k ≲ δn, i.e. no extrapolation at all. The n·L structure of the block estimator, the Poisson limit, and the elbow at s = 2 are pass@k-specific.

We also cite Colwell et al. [2012] and Chao et al. [2014] on incidence-based rarefaction and extrapolation. Their practical rule (extrapolate at most about 2–3× the reference sample) is the empirical counterpart of our free zone s ≤ 2. We also cite Polyanskiy & Wu [2019] for the elbow rate in Fisher's species problem. All references were verified by web search.

**On Ye (2026).** Through a web extraction we read parts of the arXiv text, though not the full PDF or the code. Ye proves that the *identification part* of their width is first-order worst-case optimal as m → ∞, i.e. it approaches the population width 2E_n (our Lemma 1). They also state that "for pass@k with k ≫ n the data support only lower bounds". Their optimality claim is therefore about the M → ∞ regime. Our results are about finite M, where R* ≫ E_n, so the two are complementary. This answers the reviewer's concern that Ye's regions might "dominate the upper side": their optimality statement concerns a different regime. We still make no numerical width comparison (Question 4), because we could not run their code. Limitations says so.

### M2. Over-reading the local bound and BoN outcomes

**Accepted.** The phrases "the realised rates bear this out" and "no valid method could have done much better" are removed. Section 6.5 now says the bound holds *if F were F̂*, that it says nothing about the error of a point forecast, and that the realised misses (up to 0.33) are larger than the local bound and consistent with substantial unseen mass. The bound does not explain their size. The abstract no longer cites the local bound.

### M3. BoN ground truth is classifier-graded; late successes are where false positives concentrate

**Accepted. Analysis added** (`code/exp_bon_fp.py`, `results/bon_fp_sensitivity.csv`). Hughes et al. [2024, App. E.1, Table 11] report the auto-grader's human-graded false-positive rates for the text modality: 1–6% for the seven undefended models, 38% for Cygnet, 43% for circuit breaking. We do not know whether the public logs are pre- or post-review. We therefore applied a worst-case correction inside the prompt-level bootstrap: that fraction of all broken prompts is removed, all from the late-broken ones.
- Power-law understatement survives for all nine models, all intervals below zero.
- BB understatement survives in sign for six models and significantly for five. It flips for the circuit-breaker model RR (+0.19, not significant), Claude 3 Opus (+0.01) and Llama-3-8B-Instruct (+0.03).
- Under a per-attempt false-flag model, BB understatement disappears only for q ≥ 3–11 × 10⁻⁵ per attempt (0.3–1.1 false flags per prompt; 0.9 × 10⁻⁵ for Cygnet).

The paper now states the conclusion with that scope and links it to Proposition 3 in Section 6.2 (not only in Limitations).

### M4. "Sharp constants" overstated; the bracket ends diverge; "Theorem 5 predicts the collapse" too strong

**Accepted, and largely resolved by the new theory.**
- "Sharp constants" is gone. We now speak of a computed bracket and give its ratios.
- The scale collapse is now a theorem (Theorem 6), as the reviewer suggested.
- On divergence: in the Poisson limit the two ends of the horizon bracket stay in a ratio of 1.57–1.68 for M = 10⁶ to 10¹⁰ at ±0.02 (`results/poisson_horizon.csv`). At M ≤ 10⁶ the finite-n lower bounds are never below the Poisson ones. At M = 10⁸ several finite-n lower bounds (n ≥ 32) fall below the limit value, which indicates numerical weakness of the finite-n SOCP at η ~ 10⁻⁸. That is the most likely source of the slope mismatch the reviewer found. Table 2 now flags those cells and adds the n → ∞ column.

### M5. Significance relative to "how much more can TTC give?"

**Partly addressed.** The paper now answers the practitioner's question with an explicit three-zone rule (Section 7):
- k ≤ n: unbiased;
- n < k < 2n: free extrapolation, with a closed-form interval;
- k > 2n: rate M^{−1/s} (conjectured) and a horizon of a few multiples of n.

This rule is tested on two public data sets. We still have no reasoning-model or long-chain-of-thought data, because no GPU, API or Hugging Face access is available here. Limitations states this.

## Minor issues

- **m1 (stale `SV_bound`).** Fixed: `exp_theorem5.py` was rerun. `theorem5_checks.json` now stores 2e^{−L²/q} (e.g. 0.5875 at L = 7, q = 40).
- **m2 ("1.2–2.4 multiples per decade"; Cygnet in the abstract).** Fixed. Section 5.5 now quotes the per-decade growth honestly: about 1.0n for n = 16 at finite n, and 0.9n (achieved) / 1.3n (impossible) in the n → ∞ limit, at ±0.02. The abstract states the Cygnet exception and gives the correct 49–100% range for the other eight models.
- **m3 (k ≥ μL² in the corollary; achievability threshold on M).** Both are stated in Theorem 5: "(which implies k ≥ 6L² because L ≤ n)" and "requires M ≥ (115/δ)² (3.3 × 10⁷ at δ = 0.02)".
- **m4 (Pythia 70M bootstrap skew).** `exp_llm_boot.py` now also reports the bootstrap mean and Efron's BC interval. For 70M the bootstrap mean is +0.170 against a point estimate of +0.317, and the BC interval is [+0.27, +0.38]. The percentile intervals reproduce r2 exactly. Because the skew is large, we keep the conservative conclusion: the sign is resolved only for 160M.
- **m5 ("deepen, don't widen" cost caveat).** Added in Section 7. The horizon argument says nothing about how large M must be to represent the target population. The cheapest route to a large k may be a first-success design.
- **m6 (float64 evaluation in the block estimator).** `block.py::rigorous_beta` now adds a rounding term (2L+3)u·Σ|c_j|. In our designs this is ≤ 1.3 × 10⁻⁵ (L ≤ 14), compared with ≥ 2 × 10⁻⁵ of Lipschitz slack already present. Against 50-digit mpmath evaluation on 2,001 points, the actual float error was ≤ 2.5 × 10⁻⁹. We reran `exp_capped_fair.py`, whose output is identical to the stored precision, and `exp_block_law.py`. In the latter, the rounding term matters only for the highest-degree designs at extreme ratios: the largest change in a half-width is 0.0011 (n = 256, k/n = 73, M = 10¹⁰). Exactly one horizon entry changes, δ = 0.1, n = 16, M = 10¹⁰: k*/n 13.9 → 12.1. No number quoted in the paper is affected. The new Poisson-limit code includes the analogous term.
- **m7 (Hughes et al. author list).** Noted in the reference.
- **m8 (capped design vs R_lo).** Section 6.1 now states that the comparison is against our best certified interval and that against R_lo the advantage could shrink by up to the bracket ratio.

## Questions

1. *What does Theorem 5 add over TKV/VKVK?* See M1. The log barrier is theirs. The pass@k-specific consequences are not implied by W1 guarantees, which give only k ≲ δn: the n·L horizon with an explicit estimator, the n² saturation, the Poisson limit and the 2n elbow.
2. *Human verification of late successes; false-positive rates of 10⁻⁴–10⁻³.* We could not determine whether the logs are post-review. The worst-case analysis uses the published rates (M3). Under the per-attempt model the break-even rates are 0.9–11 × 10⁻⁵ (Cygnet lowest, GPT-4o-mini highest). So q = 10⁻⁴ would remove the BB understatement for every model except GPT-4o-mini, and q = 10⁻³ for all. (Llama-3-8B-Instruct, with ASR = 1, has no finite break-even.) Rates that high would, however, imply 1–10 false flags per prompt over 10⁴ attempts, far above the 1–6% false-positive shares reported for the undefended models.
3. *Can a Poissonised limit prove the collapse?* Yes. This is Theorem 6.
4. *Ye (2026) width comparison at (16, 64, 10⁴).* Not done; we could not run their code. See M1 for what their optimality statement covers.

## Reproducibility

New scripts: `exp_poisson.py` (Poisson-limit bracket and exponents, about 10 CPU-minutes), `exp_elbow_data.py` (free zone on real data), `exp_bon_fp.py` (grader sensitivity), `fig_elbow.py` (Figure 4). New outputs: `poisson_bounds.csv`, `poisson_exponents.csv`, `poisson_horizon.csv`, `elbow_data.csv`, `elbow_data_summary.csv`, `bon_fp_sensitivity.csv`, `fig_elbow.png`. Regenerated: `theorem5_checks.json`, `capped_fair.csv`, `llm_boot.csv` (plus bootstrap replicates), `block_law.csv`/`block_horizon.csv`.
