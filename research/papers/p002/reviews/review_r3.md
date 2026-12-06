# Review, round 3: "Depth Is Linear, Breadth Is Logarithmic: How Far Can a Test-Time-Compute Evaluation See?"

Reviewer role: area chair / senior reviewer (independent of earlier rounds). Recommendation: **major revision (borderline)**. Overall score: **6/10**.

## 1. Summary

The paper asks how far an evaluation with n rollouts on each of M tasks can forecast pass@k for k ≫ n, with no assumption on the law F of per-task success probabilities. Revision r2 has a new headline result.

- **Theorem 5.** The horizon at fixed precision δ satisfies k*_δ(n, M) = Θ(n·min{log M, n}).
  - Achievability uses a "block estimator". It combines the unbiased U-statistics U_m(X) = C(n−X, m)/C(n, m) through a best degree-L approximation of w^q, where w = (1−p)^b.
  - The converse is a moment-matching pair pushed onto [0, μL²/k], plus a Markov-inequality lower bound on E_L((1−λt/k)^k).
  - The paper presents this as the evaluation analogue of the Orlitsky–Suresh–Wu "log n" limit for unseen species.
- **Computed bracket.** A Donoho–Liu-type modulus bracket [R_lo, R_up] over 552 cells shows two things: a numerical "scale collapse" in s = k/n, and horizon growth of about 1–2 multiples of n per decade of M.
- **New real-data study.** Best-of-N (BoN) jailbreaking logs for 9 models (159 prompts) with first-success ground truth up to 10⁴ attempts. Parametric forecasts from n = 60 understate the attack success rate (ASR) at the cap, and instance-dependent (NPMLE-local) lower bounds are about ±0.13.
- **Updated Pythia/MATH analysis** with problem-level bootstraps. The cross-model sign pattern is now correctly described as unresolved.

This revision is substantively stronger than r1. The new theorem is correct as far as I can check, the code reproduces, and the BoN data are a real improvement. What remains is positioning (the min{log M, n} phenomenon is already known in this exact binomial-mixture model), several over-reads of what the bounds and data show, and a few small text/output mismatches.

## 2. Reproduction

I copied `code/`, `data/` and `results/` to a scratch directory and reran the following, with OMP_NUM_THREADS=1:

| Script | Runtime | Result |
|---|---|---|
| `exp_theorem5.py` | 3 min | `theorem5_converse_horizon.csv` byte-identical. `theorem5_checks.json` identical **except the field `SV_bound`** (see m1). |
| `exp_block_law.py` | 11.5 min | `block_law.csv`, `block_horizon.csv` identical (max abs diff 0). |
| `exp_capped_fair.py` | 37 s | `capped_fair.csv` identical. Ratios block/DKW = 2.29, 2.96, 2.13, 2.47, 4.12, 12.4, so the paper's "2.1–12.4×" is correct. |
| `exp_bon_boot.py` | 66 s | `bon_boot.csv` identical. BB interval excludes 0 for 7/9 models (not Claude 3 Opus, not Llama-3-8B-RR); power-law intervals are all below 0. Matches the text. |
| `analyze_r2.py` | — | Regenerated `horizon_law_table.csv`, `block_horizon_table.csv`, `realdata_bon_scored.csv`, `minimax_bounds_r2.csv` and `r2_summary.json`. All identical to the stored files. |
| `exp_realdata.py bon` | — | `realdata_bon.csv` (189 × 28) identical: max abs diff 0 in every numeric column, including local lower bounds, box/block intervals and all parametric forecasts. |

I did not rerun `exp_minimax.py`, `exp_horizon_law.py` (about 1.5 h) or `exp_llm_boot.py`. The round-2 reviewer reproduced `exp_minimax.py` cells exactly, and the stored merged bracket is internally consistent with every table I checked.

Checks against stored outputs:

- **Table 2** (all 28 entries) matches `horizon_law_table.csv`. Examples: n = 16, M = 10⁸ gives 5.101/7.046; n = 128, M = 10⁶ gives 3.545/6.198.
- **Scale collapse.** I recomputed it from `horizon_law_bounds_merged.csv`. At M = 10⁴ the max/min of R_lo across n = 16–128 is 1.017/1.078/1.079/1.046 at s = 2/4/8/16, so "at most 8%" is correct. At M = 10⁶ across n = 32–128 it is ≤ 1.11. **Correct.**
- **Bracket ratios.** [1.46, 3.81] (median 2.10) on grid (i) and [1.14, 9.65] (median 2.51) on grid (ii). The block estimator wins in 8.6% of cells, by up to 1/0.608 = 1.64×. **Correct.**
- **BoN.** Fractions of zero-at-60 prompts later broken: 49.3/62.6/70.6/78.4/83.3/86.9/90.7/100%, and Cygnet 5%. Forecasts at the cap match: Flash 0.323 vs 0.654; Pro 0.227 vs 0.522; GPT-4o 0.733 vs 0.899; Sonnet 0.642 vs 0.799; power law for RR 0.123 vs 0.799. The median local bound at the cap is 0.1335. BB error is negative in 90.7% of k ≥ 1000 cells, with mean |error| 0.133. **All correct.**
- **MATH.** Local bounds at k = 10⁴: range 0.104–0.253, medians 0.157–0.180. Box/local ratio: median 3.03, range 1.96–6.61. Bootstrap intervals in `llm_boot.csv` match the text. **Correct.**
- **Discussion numbers.** n = 64, M = 10⁵ gives 175.5/299.9; n = 16, M = 10⁶ gives 61.4/85.5. Population vs finite ratios: 7.59/5.395 = 1.41 and 30.1/5.898 = 5.10. **Correct.**

**Mismatches found (none fatal):**

1. **"Each tenfold increase in M adds 1.2–2.4 multiples of n"** (Abstract, §1, §5.3). From `horizon_law_table.csv` (δ = 0.02, impossible-beyond):
   - n = 16, 10⁵ → 10⁶: 4.39 → 5.40, i.e. **+1.00**.
   - n = 32, 10⁵ → 10⁶: **+1.15**.
   - n = 16, 10⁶ → 10⁸: **+0.83 per decade**.
   - The fitted slope for n = 16 is 1.13 per decade.

   The stated range is therefore true only for n ≥ 64, or only for some decades. The least-squares slopes quoted for n ≥ 32 (1.7–2.0) are correct.
2. **Abstract:** "on … nine models … 49–100% of prompts with no success in 60 attempts were broken later." For Cygnet, one of the nine, it is 5%. §6.2 states the exception; the abstract does not.
3. **Stale output.** `theorem5_checks.json` stores `SV_bound` = 2e^{−L²/(2q)} (e.g. 0.9447 at L = 3, q = 6). The current code and the paper use the correct 2e^{−L²/q} (0.4463). The file was not regenerated after the formula was fixed. No paper number depends on it, but the package should be regenerated.


## 3. Status of round-2 issues

| Round-2 issue | Status |
|---|---|
| W1.1–W1.5 text/output mismatches (P2 6/7, n = 32 oracle slack, P3 12B, 2–6× factor, BIC fit counts) | **Resolved.** I checked each against `llm_prereg.json` and the text. |
| W2 Donoho / Donoho–Liu / Cai–Low positioning | **Resolved.** Cited correctly; Prop. 4 is relabelled as an instance. |
| W2 Ye (2026) quantitative comparison | **Not resolved.** Only a structural statement is given ("R_lo binds every uniformly valid procedure"). That statement is correct but trivially true, and it does not answer whether Ye's regions are near-optimal or far from R_up. Limitations discloses this honestly. |
| W3 worst-case framing | **Largely resolved.** "Uniformly over F" qualifiers are added and a local, NPMLE-based bound is introduced. Some new over-reads appear (M2 below). |
| W4 thin LLM evidence, no bootstrap | **Substantially improved.** BoN frontier data now have real ground truth, and bootstraps are done. MATH conclusions are weakened appropriately. There are still no reasoning-model or code/math frontier data. |
| W5 smaller points (max(R_lo, 0.9E_n), "essentially optimal", budget-matched capped design, interpolation caveat, majority collapse, erfc range) | **Resolved.** |

## 4. Proof check (line by line)

**Theorem 5(a). Correct.**
- U_m is the without-replacement "all m fail" U-statistic, so it is unbiased for (1−p)^m with range [0, 1], for m ≤ n.
- Indices satisfy r + jb ≤ r + Lb < (L+1)b ≤ n.
- E Z = 1 − (1−p)^r Q(w), so the bias is ≤ (1−p)^r E ≤ E.
- Z ∈ [1−S, 1+S]. Two-sided Hoeffding with range 2S gives S√(2ln(2/ε)/M).
- The Sachdeva–Vishnoi step: an even best approximant on [−1, 1] of degree 2L corresponds to degree L in w = z². Then 2e^{−(2L)²/(2·2q)} = 2e^{−L²/q}. Correct.
- |a_j| ≤ 2‖Q‖ for Chebyshev coefficients holds.
- Shifted Chebyshev polynomials have all roots in (0, 1), so their monomial coefficients alternate in sign and Σ|coef| = |T_j(−3)| = T_j(3) ≤ (3+2√2)^j.
- Geometric sum: 2(1+E)/(1 − 1/5.828) = 2.414(1+E).
- Constant 19.7: 2.42·1.5·√(2 ln 40) ≈ 9.86, and 9.86/(δ/2) gives 19.7/δ. Correct.

**Theorem 5(b). Correct.**
- Pushing σ± forward by t ↦ at preserves equality of moments ≤ L.
- θ_k difference: 1 − ∫(1−at)^k dσ, which equals 2E_L(f).
- Binomial expansion of b_{n,x}. Σ_x C(m,x) = 2^m. |∫p^m dσ| ≤ 2a^m. This gives TV ≤ Σ_{m>L} C(n,m)(2a)^m.
- Product TV ≤ Mτ.
- Two-point coverage argument: P_F(both values in CI) ≥ 1 − 2ε − Mτ, so the half-width is ≥ E_L(f)(1 − 2ε − Mτ).
- Lemma 5.1: ‖P‖ ≤ 1+η. Markov on [0, 1] gives 2L²(1+η). f(t₁) ≤ e^{−c}. The algebra gives η ≥ (1 − e^{−c} − 2c/μ)/(2 + 2c/μ). I recomputed η₆ = 0.1281 and η₄ = 0.0658.
- Explicit corollary: C(n,m)(2a)^m ≤ A^m/m!, and the tail is ≤ (eA/(L+1))^{L+1}e^A ≤ κ^{L+1} with κ = 0.2718·e^{0.1} = 0.3004 < e^{−1.2} = 0.3012. Then 0.128·0.65 = 0.083.
- The implicit requirement k ≥ μL² is implied by k ≥ γnL with L ≤ n. This should be said explicitly.

**Theorem 5(c). Correct as an asymptotic statement, but the explicit constants are vacuous at every practical scale.**
- The achievability condition L_δ(M) ≥ 1 requires M ≥ (19.7·5.83/δ)². At δ = 0.02 that is **M ≳ 3.3×10⁷**. At δ = 0.05 it is ≈ 5×10⁶.
- The explicit converse is ±0.083 beyond k/n ≈ 960 (the paper's own example).
- So for every benchmark size in the paper, the theorem's explicit content is empty. All practical numbers come from the numerical bracket. The paper says the constants are "loose by one to two orders of magnitude", but it should state the achievability threshold on M plainly.
- The converse is stated only at the fixed level 0.083. The "Θ for fixed δ ≤ 0.08" claim is therefore justified only for δ < 0.083, with no δ-dependence in the converse. This is acknowledged.

**Local bound (§6.4, `exp_local.py`). Correct.** I read the code.
- Pratt's identity over θ′ ∈ [θ(F̂), θ(G)], using coverage at F_λ and TV(F̂^M, F_λ^M) ≤ √(1 − BC^{2M}).
- 1 − BC along the segment is convex and zero at λ = 0, so it is non-decreasing. The right-endpoint Riemann sum is therefore a valid lower sum.
- The two directions cover disjoint θ′ ranges and add.
- The bound is rigorous **for the law F̂**.

**Block-estimator implementation.** `rigorous_beta` adds a Markov–Lipschitz slack, which is fine. The polynomial is evaluated in float64 from float-cast coefficients of magnitude up to ~(3+2√2)^14 ≈ 10¹⁰, so rounding error of order 10⁻⁶ is not covered by the "rigorous" claim. This is immaterial at δ = 0.02, but the claim should be qualified or the evaluation done in mpmath.

**Prop. 4, Cor. 2, Prop. 3.** Unchanged from r1/r2. The previous reviewer checked them and I agree with that assessment.

## 5. Reference spot-check (web search)

| Reference | Result |
|---|---|
| Orlitsky, Suresh & Wu (2016) PNAS 113(47):13283–13288 (new) | Exists. Smoothed Good–Toulmin estimator, optimal up to t ∝ log n. Described correctly. |
| Good & Toulmin (1956) Biometrika 43:45–63 (new) | Exists. The estimator is unstable for t > 1 (alternating series). Described correctly. |
| Cai & Low (2004) Ann. Statist. 32(5):1805–1840 (new) | Exists. Between-class modulus governs the expected length of adaptive CIs. Described correctly. |
| Donoho (1994) Ann. Statist. 22(1):238–270 (new) | Exists. Modulus of continuity; affine rules near-minimax. Described correctly. |
| Donoho & Liu (1991) Ann. Statist. 19(2):633–667, 668–701 (new) | Exists, pages correct. Hellinger modulus. Described correctly. |
| Hughes et al. (2024) Best-of-N Jailbreaking, arXiv:2412.03556, NeurIPS 2025 (new) | Exists. The 89% GPT-4o and 78% Claude 3.5 Sonnet figures at 10⁴ samples are correct. (The NeurIPS version adds an author, A. Somani; this is a minor citation detail.) |
| Juditsky & Nemirovski (2009) Ann. Statist. 37(5A):2278–2300 | Exists. Described correctly. |
| Tian, Kong & Valiant (2017) NeurIPS, arXiv:1709.02707 | Exists. **Under-described.** See M1. |

No fabricated or misdescribed references were found.

## 6. Novelty and prior work

**M1 (major): the min{log M, n} phase transition is already known in this exact model, and the closest prior work is cited only in passing or not at all.**
- The model of "N coins, t flips each, Binomial(t, p_i)" is precisely M tasks and n rollouts.
- Tian, Kong & Valiant (2017) and Vinayak, Kong, Valiant & Kakade (ICML 2019, "Maximum likelihood estimation for learning populations of parameters", **not cited**) show a phase transition at t ≍ log N. Below it the mixing law is recoverable at rate 1/t, using about t moments. Above it the rate is 1/√(t log N), using about log N moments. They give matching minimax lower bounds.
- The "min{log M, n}" in Theorem 5 is exactly this transition: the number of moments that are effectively estimable is min{n, log M}. The new ingredient is the pass@k-specific consequence: k* ≍ n·L rather than L², obtained from the blockwise use of all n rollouts. That is a nice observation, but it is a moderate step from known results.
- Raghunathan, Valiant & Zou (ICML 2017, "Estimating the unseen from multiple populations") is a further close relative.
- In ecology, **sample-based (incidence) rarefaction and extrapolation** is literally a binomial-mixture extrapolation of "fraction of species detected within T + t sampling units". Colwell et al. (2012, J. Plant Ecol.) and Chao et al. (2014, Ecol. Monogr.) cover it, with the well-known practical rule to extrapolate at most 2–3× the reference sample. That rule is the empirical counterpart of the paper's "k* ≈ a few n". The difference is that ecology must also infer the number of undetected species, while pass@k evaluation knows M.
- The paper claims "to our knowledge this connection has not been made in the LLM-evaluation literature". That may be true narrowly, but the paper should engage with the TKV/VKVK and incidence-extrapolation literature. It should state precisely what Theorem 5 adds beyond them: a functional-specific rate with the n·L structure, a closed-form estimator, and fixed-task validity.

**Ye (2026).** There is still no quantitative comparison. Ye's abstract claims first-order worst-case-optimal widths for this model. If true, the paper's bracket (ratio up to 3.8, or 9.6 at M = 10⁸) may be dominated on the upper side. This remains an open gap in positioning the "sharp constants" claim.

**Net novelty.** Theorem 5 is a clean, correct transfer of a known phenomenon to the pass@k functional, with an explicit estimator. The numerical constants and the BoN analysis are the most useful contributions to practitioners. I rate novelty as moderate.

## 7. Other major issues

**M2. Over-reading the local bound and the BoN outcomes.**
- §1 (Consequence 3) says that the realised parametric misses of 0.33/0.68 "bear this out", referring to the ±0.13 local lower bound. The Conclusion says the bounds "show that no valid method could have done much better from those data".
- The local bound is a lower bound on the **expected half-width of uniformly valid intervals under the fitted law F̂**. It says nothing about the error of a point forecast, which can be arbitrarily small for a lucky model, and nothing about the true F.
- The 0.33 miss of BB is 2.5× the median local bound, so the data do not "bear out" the bound in any formal sense.
- Please rephrase: the realised misses are consistent with the existence of large unseen mass, and the bound quantifies the minimum honest uncertainty if F were F̂.
- The abstract's "no valid procedure could have certified that rate … better than ±0.13" also needs the "under the fitted law" qualifier.

**M3. BoN ground truth is graded by an automatic classifier, which is exactly the verifier-noise regime of the paper's own Proposition 3.**
- The "hidden-solvable" mass (prompts first broken after hundreds to thousands of attempts) is where classifier false positives accumulate. With a per-attempt false-positive rate q, the chance that a never-truly-broken prompt is flagged within 10⁴ attempts is about 1 − (1−q)^{10⁴}.
- The headline conclusion (forecasts understate the gain for all nine models) could therefore be partly a grader artefact. Hughes et al. discuss false positives and manual review. The paper should:
  1. report what fraction of late successes were human-verified in the source data, or
  2. bound the effect with a sensitivity analysis over q.
- Linking this to Prop. 3 would also strengthen the paper's coherence. Currently the classifier issue appears only in Limitations.

**M4. "Sharp constants" is overstated.**
- At M = 10⁸ the achieved/impossible horizons differ by ≈ 2× (e.g. n = 64: 5.1 vs 11.4).
- The lower-bound horizon grows at 1.7–2.0 n per decade, while the block estimator grows at about 0.6 n per decade at δ = 0.02. The two ends of the bracket diverge with M.
- So the empirical "log M growth" cannot discriminate between rates over M ∈ [10³, 10⁸]: the impossibility side could reflect R_lo looseness at small M, and the achievability side has a different slope.
- The text should call the bracket "computed constants within a factor of ≈2 in horizon", not "sharp".
- **Scale collapse.** The statement "This is what Theorem 5 predicts" is too strong. A Θ-rate with constants off by 10–100× does not predict an 8% collapse of the whole curve R*(s). A Poisson-limit argument (n → ∞ with s fixed; worst-case laws concentrate at np ~ 1/s) would likely *prove* the collapse. I recommend either adding it or toning down the claim.

**M5. Significance relative to the research question.** The question is "how much more can TTC give?". The paper answers a meta-question: how far can an evaluation certify. The only direct evidence about frontier "further gains" is BoN jailbreaking, which is a specific adversarial-search setting with a noisy grader. There are still no math/code reasoning models and no long-chain-of-thought or sequential TTC. Limitations states this. It nonetheless caps significance for a NeurIPS main-track paper framed around TTC.

## 8. Minor issues

- **m1.** Regenerate `theorem5_checks.json` (stale `SV_bound` field).
- **m2.** Fix the "1.2–2.4 multiples per decade" range, or restrict it to n ≥ 64 / quote the fitted slopes. Add the Cygnet exception to the abstract's 49–100% statement.
- **m3.** In Theorem 5(b), state k ≥ μL² explicitly in the γnL corollary. In 5(a), state the threshold M ≥ (115/δ)² under which the explicit achievability is non-vacuous.
- **m4.** Pythia 70M bootstrap: the point estimate (+0.317) lies near the upper end of the percentile interval [−0.10, +0.35], which indicates strong skew or bias in the bootstrap distribution. Report the bootstrap mean, or use BCa intervals.
- **m5.** "Deepen, don't widen" should carry a cost caveat. The comparison n = 64 × 10⁵ vs n = 16 × 10⁶ follows directly from k* ∝ n. Practical deployment also needs M large enough to estimate the target population, not just the horizon.
- **m6.** Block-estimator "rigorous" bias: the float64 evaluation of large-coefficient polynomials is not covered. Use mpmath or add a rounding-error term.
- **m7.** In the Hughes et al. reference, the NeurIPS 2025 version lists an additional author.
- **m8.** The capped-design comparison uses R_up (block) for fixed n, so the "2.1–12.4×" advantage could shrink by up to the bracket ratio. This is stated, but the abstract should also say "relative to our best certified fixed-n interval" (it does), and preferably also give the comparison against R_lo.

## 9. Questions for the authors

1. What exactly does Theorem 5 add over Tian–Kong–Valiant (2017) and Vinayak et al. (2019), in whose model the t ≍ log N transition is established? Can pass@k's n·L horizon be derived from their moment-estimation results directly?
2. In the BoN source data, what fraction of successes after attempt 60 were human-verified? How do the "understated for all nine" conclusions change under a classifier false-positive rate of 10⁻⁴ to 10⁻³?
3. Can a Poissonized limit (n → ∞ at fixed s) prove the scale collapse?
4. Can you obtain Ye's (2026) construction (e.g. from the arXiv PDF in another environment) and give even a single width comparison at (n, k, M) = (16, 64, 10⁴)?

## 10. Scores

| Criterion | Score |
|---|---|
| Novelty | 5 |
| Rigor | 6 |
| Correctness | 7 |
| Significance | 5 |
| Clarity | 7 |
| Reproducibility | 8 |
| **Overall** | **6** |

**Decision: major revision (borderline; workshop-strong, not yet a NeurIPS main-track accept).**
- Theorem 5 is correct and clearly presented, the numerics reproduce exactly, and the BoN study is a valuable addition.
- Three things hold it back:
  1. The central min{log M, n} phenomenon is known in this exact model, and the paper does not engage with that literature (TKV/VKVK, incidence-based species extrapolation) or with Ye (2026).
  2. Several claims over-read what the bounds and data show ("sharp constants", "realised rates bear this out", "Theorem 5 predicts the collapse").
  3. The frontier-model evidence rests on a classifier-graded adversarial task whose late successes are exactly where grader false positives concentrate.

**Single most valuable change.** Position Theorem 5 precisely against Tian–Kong–Valiant / Vinayak et al., and run a grader-false-positive sensitivity analysis on the BoN conclusions. Together these would establish both what is new in the theory and whether the headline empirical finding ("fixed-n forecasts understate frontier TTC gains") is robust.
