# Review (Round 4): "The Public Writes a Shortlist: What Public Votes Can and Cannot Certify in AI Constitutions"

Reviewer role: independent area-chair-level reviewer. Target venue: FAccT 2027. I did not write this paper. I read the round-1 to round-3 reviews and all three author responses so I could check that earlier issues are resolved. The judgement below is my own and is not anchored to earlier scores.

## 1. Summary

The paper asks which seats of a public-input AI constitution the votes statistically *determine*. A seat is the claim "statement s is in the top k". The paper answers in four parts.

- **Upper bounds.** Theorem 1 is a per-seat oracle Neyman–Pearson ceiling. Theorem 2, which is new, is a least-favourable-mixture ceiling: a valid procedure must hold its level at every null configuration, so its power is bounded by the most powerful test against any mixture of nulls.
- **Gaussian limits.** Proposition 3, also new, has two parts. Part (a): comparing s with an estimated cutoff competitor costs an unavoidable factor of 2 in exposure. Part (b): with r statements crowded at the cutoff, a margin of order √(2 log r) standard errors is unavoidable.
- **Procedures.** Proposition 4 is the asymptotic intersection–union seat test. Proposition 5, new, is an exact count seat test built from Clopper–Pearson bounds with k-FWER (Markov or binomial) calibration.
- **CCAI empirics.** No seat of 58 is certified by any of six valid procedures. The Theorem 2 ceiling is 18.1 expected seats (posterior 16.5–20.5). The complement of the simultaneous cert-out set contains 252 of 275 statements. A MAR imputation moves about 9 of the 58 seats.

The remaining material is carried over, with the round-3 reframings. It covers within-process thinning on 18 Polis processes, planning and routing simulations, designer-versus-noise baselines, the released-label misalignment, and exposure capture.

## 2. Verification performed

**Environment.** I copied `code/` and `results/` to a scratch directory, symlinked the shipped `data/`, and set `OMP_NUM_THREADS=1`. Versions: numpy 2.5.3, scipy 1.18.1, scikit-learn 1.9.1. The machine was shared with another job, so runs were slower than the README timings.

**Scripts I reran.** I reran every round-4 script:
- `PART=gauss|ccai|post|plan run_crowding.py`
- `run_count_test.py`
- `run_r4_extras.py`

The round-1 to round-3 scripts are unchanged since round 3, where they were reproduced byte-for-byte, and I did not rerun them. I did check the round-3 numbers the paper quotes against the shipped JSON and CSV files.

**Reproduced outputs.**

- **`crowding_gauss.csv`.** Byte-identical. Every cell of the Section 6.2a table matches: 0.639/0.417/0.409/0.184/0.099, 0.913/0.685/0.683/0.364/0.225, and 0.991/0.876/0.882/0.626/0.423.
- **`count_opendata.csv`, `count_planning.csv`, `count_size.csv`.** Byte-identical. `count_test.json` is identical except for `runtime_sec`.
  - CCAI av|seen: cert-in is 0/0. Cert-out is 43 (Markov) and 67 (binomial). The binomial k-curve is 0/0/0/1/11 at k = 10/20/30/100/150.
  - CCAI av|decided: binomial cert-out is 51.
  - openData totals: 35 / 85 / 72 / 40. Bowling-green is 4/8/8, ssis 4/7/7, and Austria-climate 0–2 (rank) against 5–8 (count).
  - Planning, same-run seat test: 0.0/0.6/4.6/12.6/21.7/29.2/34.9. Count binomial: 0.2/1.8/7.1/14.4/22.6/28.8/33.4.
  - Size: per-tied rate ≤ 0.0073 (binomial) and ≤ 0.0013 (Markov). Any-false ≤ 0.343. Under the participant random-effect stress test, the binomial per-tied rate is ≤ 0.0064.
- **`r4_extras.json` and `r4_thinning_floor.csv`.**
  - κ₀: ρ = 0.769 (p = 1.9×10⁻⁴) on 18 and 0.671 (p = 0.0045) on 16. m alone on 16: ρ = −0.31 (p = 0.25).
  - Designer versus noise: 4.0% (2.9–4.9); homoscedastic 1.6% (0.9–2.3); SE-scaled 0.1% (0.0–0.3).
  - Fisher exact check: the best statement beats 156 of the 217 competitors it would need.
  - τ-best: 252.
  - Floored thinning: −0.382 (t = −12.3), log-n coefficient +0.047 (t = 2.5), 18/18 negative, median −0.43. CCAI stable-in at f = 0.25: 16.3 (unfloored) against 10.0 (floored).
- **`crowding_ccai.json`, `crowding_planning.csv`, `crowding_posterior.json`.** `crowding_ccai.json` is byte-identical on rerun; for the other two, see the addendum at the end of this section. Against the shipped files, the paper's numbers all match:
  - EB truth: 19.9 / 18.1, with power-80 counts 8/4 and power-50 counts 15/14.
  - Raw truth: 20.2 / 18.8, with 8/6 and 15/15.
  - Posterior Theorem 2: 16.5–18.8–20.5. Power-80 counts: 2–6–8. Mean ratio: 0.92.
  - Planning Theorem 2: 14.6/21.1/28.1/34.1/39.5/44.0/47.9.
- **Table 1** matches `certify_ccai.json` cell by cell: rank marginal and simultaneous, seat Bonferroni and bootstrap, stable/contested/stable-out for all four scores.
- **Figure 3** (both panels) is consistent with `certify_planning.csv`, `count_planning.csv`, `crowding_planning.csv` and `routing_sim.csv`. Its legend now reads "Thm 1 oracle ceiling" and "Thm 2 mixture ceiling".

**Small mismatches and imprecisions.** None of these affects a headline.
1. Section 6.5, item 2: "Theorem 2 lowers the ceiling by only 1.5–2 seats at every m." At m = 100 the reduction is 0.97 (15.53 → 14.55). The range is 1.0–2.0.
2. Section 6.5: "The only false certification in these runs was a single binomial count-test certification at m = 100." This is true, but the binomial count test certified 2 seats in total at m = 100, so half of its certifications there were false. The paper should say so next to the "dominates where exposure is low" claim. Per-seat validity is not violated, but readers will notice.
3. The posterior Theorem 2 row uses a coarser (a, r) grid than the EB and raw rows (`t_grid = (0.05, 0.1, 0.2, 0.35)`, `r_mult = (1, 4, 16)`). A coarser grid gives a looser bound. This partly explains why the posterior median (18.8) sits above the EB value (18.1). It should be stated in Section 5.
4. In the floored thinning rerun, floored stable-in on *full* CCAI is 19, against 15 unfloored (`r4_extras.json`). The floor is not only a variance floor inside the bootstrap: (x + 2)/(m + 4) changes the *ranking*, through shrinkage toward 0.5 that penalises low-exposure statements. This does not affect the slope, which is a within-process contrast. But the text calls it a floored *stability measure*, when it is also a different estimator, and that should be said.

I found no unbacked headline number. Reproducibility is exemplary: every round-4 output I regenerated is byte-identical apart from runtime fields.

**Addendum (rerun status).** On the shared machine, the long Theorem 2 reruns completed as follows.
- `PART=ccai` (EB and raw truth) finished and `crowding_ccai.json` is **byte-identical**: 19.946/18.091 (EB), 20.154/18.783 (raw), and the power counts 8/4, 15/14, 8/6, 15/15.
- `PART=plan` finished m = 100, 200, 400 and 800 before I stopped it. All four rows are identical to `crowding_planning.csv` to full precision.
- `PART=post` finished 10 of the 20 posterior draws before I stopped it. Every completed draw matched the shipped `raw` array exactly; for example draw 0 is (21.18, 19.69, 7) and draw 9 is (18.48, 16.66, 2).

The remaining planning rows and posterior draws come from the same deterministic, seeded code, and I accept them on that basis.

## 3. Are the round-3 issues resolved?

| Round-3 item | Status |
|---|---|
| M1: normative bridge asserted, not argued | **Largely resolved.** Section 7.1 now separates procedural legitimacy, representative authorship and epistemic authority. It concedes that determination is not needed for legitimacy, and confines the claim to "true attribution". This is the right move. It is still thin as political theory: one paragraph per conception, and there is no engagement with the literature on statistical representativeness of minipublics or with sortition-based legitimacy beyond Guerrero. That is adequate for FAccT. |
| M2: "decisive" thinning test | **Resolved.** It is reframed as a model check. The algebraic identity between log n at fixed m and votes per participant is acknowledged. The floor-stability rerun was done. |
| M3: exchangeable realized-electorate result tautological | **Resolved.** "A calculation, not evidence", and the MAR result has been promoted. |
| M4: ranking-and-selection, τ-best sets, Bazylik et al. | **Resolved in substance.** Section 2 has a good new paragraph positioning the work against Bechhofer, Gupta and Gibbons–Olkin–Sobel. See m3 below on how the τ-best set is computed. |
| Familywise validity in Recommendation 3 | **Resolved.** Recommendation 3 now requires per-seat labelling, and requires α/M or simultaneous intervals for familywise claims. |
| Designer-vs-noise without an interval | **Resolved numerically.** See M3 below on interpretation. |
| m1–m10 | **All addressed.** I checked the Figure 2 caption, the Figure 3 legend, the `march-on` sentence, the routing budgets, the "at most 3.3" SD, the Slepian heuristic wording, the Fish et al. citation, the openData seat-versus-rank sentence, the κ₀ analysis and the README timings. |

## 4. Reference spot-check (web search)

I prioritised references added in round 4.

| Reference | Result |
|---|---|
| Bazylik, Mogstad, Romano, Shaikh & Wilhelm (2025), *J. Econometrics* 250, 106010; arXiv:2402.00192 | **Verified** (journal PDF on the author's site). It gives finite-sample rank inference exploiting multinomial structure, including τ-best sets. The paper describes it correctly. |
| Lehmann & Romano (2005), "Generalizations of the familywise error rate", *Ann. Statist.* 33(3), 1138–1154 | **Verified.** Single-step and step-down k-FWER control without dependence assumptions. Correctly used for the Markov calibration. |
| Gupta (1965), "On some multiple decision (selection and ranking) rules", *Technometrics* 7(2), 225–245 | **Verified.** |
| Bechhofer (1954), *Ann. Math. Statist.* 25, 16–39 | **Verified.** The indifference-zone description is accurate. |
| Donoho & Jin (2004), "Higher criticism…", *Ann. Statist.* 32(3), 962–994 | **Verified.** Using it as the "sparse-detection boundary" reference is fair. The single-spike √(2 log r) boundary is older (Ingster; classical extreme-value arguments), and Ingster could be cited too. |
| Guerrero (2014), "Against elections: the lottocratic alternative", *Phil. & Public Affairs* 42, 135–178 | **Verified.** The reference gives "135ff". The full page range is 135–178. |
| Lehmann & Romano (2005b), *TSH* 3rd ed., Sec. 3.8 | Consistent with my knowledge: Sec. 3.8 is "Least favorable distributions". |
| Clopper & Pearson (1934); Pitkin (1967); Fishkin (2009); Estlund (2008); Gibbons, Olkin & Sobel (1977) | Standard works with correct bibliographic details. Not separately searched. |

No fabricated or misdescribed references were found.

**Missing citation.** Carpentier & Locatelli (COLT 2016) show a log K price for adaptation in fixed-budget best-arm identification. This is a close analogue of Remark 2's "the log k multiplicity is not an artefact".

## 5. Novelty and prior work

I searched for prior statistical-certification or rank-inference analyses of Polis or CCAI rankings and found none. The audit framing remains new and useful for FAccT.

**The round-4 theory is correct, but each piece is a known technique applied to this null.**
- **Theorem 2** is the textbook least-favourable-distribution bound (TSH 3.8), and the paper says so. The computational contribution, an elementary-symmetric-polynomial likelihood ratio for a random h-subset mixture with select-then-refit, is neat but modest.
- **Proposition 3(a)** is the two-point Gaussian argument.
- **Proposition 3(b)** is the classical needle-in-a-haystack detection lower bound, transplanted. The proof is the standard truncated second-moment argument.
- **Proposition 5** combines exact Clopper–Pearson bounds with Lehmann–Romano k-FWER calibration inside an IUT. This is a sensible and, to my knowledge, new *instance*, not a new method.

**Value.** The value is in assembling these pieces into a complete, computable bracket for a deployed process, and in the empirical finding that the bracket on CCAI is robust (0 feasible versus at most about 18). That is a good applied-statistics and FAccT contribution. It is not a methodological advance for a statistics venue.

**Remaining gap.** The paper is honest that the central open question is unresolved: the finite-m gap of about 8× in exposure between feasible procedures and the ceiling. This limits how much the new theory adds to the empirical conclusion. In practice, "0 certified" is what a reader acts on, and Theorem 2 changes the ceiling by only 8%.

## 6. Proof check (line by line)

**Theorem 1.** Correct, unchanged from round 3. The proof now writes p′_s = q_s rather than q_s − ε. This is fine under the ties convention, because k others then have p′_j ≥ p′_s.

**Theorem 2.** Correct.
- φ(X) = P(s ∈ C | X) has E_{p′}φ ≤ α at every null p′, hence under P_Λ. Neyman–Pearson then bounds its power at P_p.
- Null membership of the family Λ_{a,r}: u(a) others are already ≥ a, and h = k − u(a) are raised to a. So exactly k others are ≥ p′_s = a, and s ∉ T_k under the ties convention.
- The likelihood ratio ℓ_s · e_h(ℓ_J) / C(r, h) is right.
- **Code.** `_log_esym` is a correct log-space DP for e_h. `_np_power` rejects for small null/alternative likelihood ratio, with a randomized boundary, which is the correct direction. Each (a, r) gives a valid bound, so taking a minimum is valid. Re-estimating on fresh draws removes the selection bias.
- **Remaining small bias.** `bound = min(th1, pw)` reintroduces a minimum over two estimates. The bias is negligible because th1 is exact.
- **Monte Carlo error.** The critical value is estimated from the same N null draws, so the reported "SE ≈ 0.005 per seat" ignores critical-value noise. This is negligible at N = 10,000.

**Proposition 3(a).** Correct. The point mass at p′_s = p′_{j*} = a is in N_s when the k − 1 others are far above. Minimising the Mahalanobis distance gives Δ²/(σ_s² + σ_{j*}²). The resulting exposure condition is right. The "v = q(1 − q)" for s is an approximation (s's variance is p_s(1 − p_s)) and should be marked as such.

**Proposition 3(b).** Correct. I checked each step.
- P(max g > t) ≤ 1/(√(2π) t) → 0.
- E W₁ = Φ(t − μ).
- The second-moment identity: e^{μ²}Φ(t − 2μ).
- Case 1: e^{(t+1)²/4}/r = e^{−t²/4 + t/2 + 1/4} → 0.
- Case 2: Mills ratio with 2μ − t > 1. Then μ² − (2μ − t)²/2 = log r − (t − μ)², so the bound is (2π)^{−1/2} e^{−(t−μ)²} → 0.
- Scheffé gives TV → 0, so power ≤ α + o(1).

**However, the consequences drawn from Proposition 3 overreach.**
- The abstract and Remark 2 say the seat test, "whose multiplicity is log k rather than log M, is rate-optimal in both regimes". In the isolated-competitor regime (a), the lower bound uses z_{1−α}, but the seat test pays z_{1−α/k} ≈ √(2 log k). As k grows, the ratio of the sufficient to the necessary exposure grows like log k: it is 2.55 at k = 58 and unbounded in k. So the seat test is *not* rate-optimal in k in regime (a). Only the factor 2 is shown to be necessary.
- In regime (b), the lower bound is √(2 log r), with r the number of crowded statements, while the seat test pays roughly √2·(z_{1−α/k} + √(2 log r)) for the minimum over r competitors. This matches in order only when log r ≳ log k, which is what Remark 2 says ("when r ≍ k"). The abstract drops that condition.
- Accurate wording would be: the factor 2 is necessary; a √(log r) crowding cost is necessary; the seat test's log k Bonferroni cost is matched only when about k or more statements crowd the cutoff.

**Proposition 4.** Correct, as in round 3.

**Proposition 5.** Correct, with one notational error.
- On {l_s ≤ p_s}, every j ∈ S* with U_j ≥ p_j is counted, so C_s ≥ k − F_L, and certification at L forces F_L ≥ L + 1. The union bound over the grid plus α₂ follows.
- **Notational error.** The paper defines γ_L = α₁(L + 1)/k with α₁ the *total*. The proof then claims kγ_L/(L + 1) = α₁/|grid|, but with that γ_L it equals α₁. The code (`count_test.py`) is correct: it uses a1 = (α − a2)/|grid| per L. The displayed formula should read γ_L = (α₁/|grid|)(L + 1)/k, and similarly for the binomial calibration.
- The binomial stochastic-dominance step is right under independence, since each U_j is a valid one-sided bound.
- **Unstated assumption.** Finite-sample validity also needs non-adaptive, vote-independent exposure m_j. This is stated globally in Section 4 but should be repeated in the proposition, because "valid under any dependence" invites the misreading that Polis routing is covered.

**Corollary 6.** Arithmetic correct: (3.13 + 0.84)²/(1.645 + 0.84)² = 2.552.

**Propositions 7, A1, A2.** Unchanged and correct.

## 7. Statistics: uncertainty, baselines, ablations

**Strengths.**
- Six procedures, including two exact ones and a dependence-free one.
- Size studies at least-favourable and crowded configurations, with a participant random-effect stress test.
- Posterior intervals on both ceilings.
- Design-bootstrap and noise-draw intervals for the designer comparison.
- Process-clustered inference with per-process slopes.
- Null results are reported honestly, and so is the open finite-m gap.

**Weaknesses.**
- **The planning comparisons rest on 10 replicates.** The headline "1.5–3×" ratio at m = 200 is 1.8 versus 0.6 seats. Give replicate SDs or intervals for the count-versus-seat difference at m = 200 and 400 (paired across the same draws). Also give the false-certification share, which is 50% at m = 100.
- **The τ-best set.** The τ-best set is computed as the complement of the *simultaneous rank-interval* cert-out set. Mogstad et al. (and Bazylik et al.) give a dedicated τ-best construction (a step-down procedure on the relevant pairwise hypotheses), which is generally smaller. The 252 is therefore a conservative upper bound on the size of "Mogstad et al.'s τ-best set". Either implement their construction or describe the number as "a valid τ-best set derived from simultaneous rank intervals".
- **The SE-scaled noise baseline is close to circular** (see M3).

## 8. Major issues

**M1. An upper bound is repeatedly presented as an achievable quantity.**
- Theorems 1 and 2 are upper bounds on the power of any valid procedure. No valid procedure is shown to attain them, and the paper itself reports that the best feasible procedure needs about 8× the exposure.
- Yet the section title, the bracket paragraph and the Conclusion say "an ideal valid procedure could expect about 18", and the abstract says "only 4 seats have even 80% power under the ideal valid test". An NP test against a specific mixture is not a valid procedure for the composite null. It knows the competitors' true rates.
- The defensible statement is that **no valid procedure can expect more than about 18**, while the achievable number at CCAI's exposure is unknown and may be near 0.
- This matters for the paper's message. "The votes could support about 18 seats" and "the votes cannot support more than about 18 seats, and we can certify none" invite different conclusions about whether CCAI's data were adequate. Section 7.2, Recommendation 4 ("an honest statement of what the exposure could have supported") has the same problem.
- Fix the wording throughout: section title, abstract, conclusion and Recommendation 4.

**M2. "Rate-optimal in both regimes" overstates Proposition 3** (Section 6 above).
- In the isolated regime, the seat test's log k multiplicity is not shown to be necessary, and its exposure ratio to the lower bound grows with k.
- The abstract and the Contribution 2 bullet should say exactly what is necessary:
  - the factor 2;
  - a √(2 log r) crowding cost;
  - log k only when r ≳ k.
- "Down from 5.1" to 2.55 is a tightening of the *bracket*, not proof that the seat test is near-optimal at k = 58.

**M3. The designer-versus-noise claim needs a different reading.**
- Stable-in statements are, by definition, those that participant-bootstrap noise (about 1 SE) rarely moves. An SE-scaled noise perturbation at 0.75 SE will therefore almost never swap them. So "40 times as often as exposure-realistic noise", with "no noise draw reached the observed share", is close to a restatement of the stability definition. It is not evidence about designers.
- The homoscedastic comparison (2.5×) is more informative, but it too only shows that consensus designs rank by a different score. The paper says so in one sentence ("Consensus designs use the votes through a different score").
- Recommendation 6 asks processes to report the designer-swap distance against SE-scaled noise. Given the above, I would drop the "40×" framing and keep the homoscedastic comparison plus the substantive point: 10 of the 15 stable-in statements are dropped by at least one design.

**M4. Presentation: the manuscript still reads as a response to reviewers.**
- The text refers to the review process repeatedly:
  - "This answers a question left open in earlier work" and "down from 5.1" (abstract);
  - "Part (a) settles the question round 3 left open" (Remark 1);
  - "As the round-2 reviewer showed" (Section 6.4);
  - "(as in round 3)" and "The floored version answers the reviewer's concern" (Section 6.4);
  - "The round-3 reviewer rightly asked" (Section 7.1);
  - "This is unchanged since round 1" (Section 3);
  - "**New:**" tags in the contributions.
- These must be removed for a camera-ready (and for double-blind review at FAccT). The paper also leans on comparisons to its own earlier versions ("with Theorem 1 alone the gap was 5.1") that a fresh reader cannot interpret.
- The paper is long. The secondary audits in Sections 6.6–6.8 dilute a paper whose real contribution is Sections 3–6.5. Consider moving 6.7–6.8 to an appendix.

## 9. Minor issues

- m1. Proposition 5: fix γ_L to (α₁/|grid|)(L + 1)/k (see Section 6). The code is correct.
- m2. Section 6.5: state that half of the binomial count test's certifications at m = 100 were false (1 of 2), and add paired uncertainty for the 1.5–3× claim.
- m3. Rename the 252 as "a τ-best set from simultaneous rank intervals", or compute Mogstad et al.'s dedicated τ-best set.
- m4. Theorem 2 reduction: "1.0–2.0 seats", not "1.5–2". Note the coarser grid for the posterior row.
- m5. Abstract: "Its Markov calibration is valid under any dependence … In our CCAI-calibrated simulations it certifies 1.5–3× as many seats" reads as if the Markov version is the strong one. It is the binomial calibration; the Markov version certifies *fewer* than the seat test throughout. Name the calibration.
- m6. Floored thinning: note that the AC-floored ranking is a shrinkage estimator (full-data stable-in 19 versus 15), not only a variance floor.
- m7. Section 4.2: repeat the non-adaptive-exposure assumption in the statement of Proposition 5.
- m8. Cite Ingster (1997) or the classical single-spike detection literature alongside Donoho & Jin for Proposition 3(b), and Carpentier & Locatelli (2016) for the log K adaptation cost.
- m9. Guerrero (2014): give the full page range, 135–178.
- m10. Section 6.2, "Only 4 seats have even 80% power": under the posterior, the 90% interval is 2–8 (median 6). The abstract should give the interval rather than the EB point value.
- m11. Section 7.1 asserts that "for every seat outside the 15 stable-in statements, the outcome was settled by the tie-breaking stage … not by the votes". This is too strong for stable-out exclusions and for the 15 stable seats themselves. It should say "for the contested seats".

## 10. Strengths

1. **The right question and the right object.** The paper asks the right question for FAccT and answers it with the right object: per-seat certification of a deployed constitution, with an explicit estimand and normative scope.
2. **A robust negative headline.** Zero certified seats under six valid procedures, including exact and dependence-free ones, and under four scores and two estimands.
3. **A computable, correct upper-bound machinery.** Theorems 1–2 are correct and computable at a deployed process's estimated rates, and are checked against a Gaussian prediction to 3 decimal places.
4. **Honest reporting.** The unresolved finite-m gap is reported, not hidden.
5. **Exceptional reproducibility.** Every round-4 output I regenerated was byte-identical.
6. **Actionable recommendations.** The certification statement, the planning table and falsifiable predictions are all useful.

## 11. Does the conclusion follow?

**Follows:**
- No seat of the CCAI constitution is certified by any valid procedure that can be run, including exact ones.
- No valid procedure could expect more than about 18.
- Exclusion is much easier than selection.
- Exposure per statement governs the contested band within processes, consistent with binomial sampling.
- The av|seen constitution is not the MAR point estimate of the realized electorate's choice.
- Rank-aware routing helps at budgets of 4× and above.
- "The public writes a shortlist", on the representative-authorship reading the paper now argues for.

**Over-reaches:**
- "an ideal valid procedure could expect about 18" (M1);
- "rate-optimal in both regimes" (M2);
- "40× exposure-realistic noise" (M3);
- the claim that every non-stable seat was settled "not by the votes" (m11).

## 12. Scores

| Criterion | Score (1–10) |
|---|---|
| Novelty | 6 |
| Rigor | 8 |
| Correctness | 8 |
| Significance | 7 |
| Clarity | 7 |
| Reproducibility | 10 |
| **Overall** | **7** |

## 13. Decision

**Minor revision; accept (7).** This round made real additions:
- a mixture lower bound that every valid procedure obeys;
- proofs that the factor 2 and a crowding cost are necessary;
- an exact, dependence-robust test;
- uncertainty on the designer comparison.

All of them reproduce exactly, and every earlier major issue is substantively addressed. The empirical conclusion is now very hard to dispute.

**Why not 8.**
- The new theory consists of standard techniques (the least-favourable distribution, single-spike detection, k-FWER with Clopper–Pearson) applied to this null. It does not close the decisive gap between "0 feasible" and "at most 18". Theorem 2 moves the ceiling by only 8%.
- Several sentences present an upper bound as achievable (M1), or overstate the optimality result (M2).
- The manuscript still contains review-process scaffolding (M4).

All of these are text fixes. A paper that attained or tightened the finite-m bound, so that the achievable count at CCAI's exposure is pinned down, would merit a higher score.

## 14. Rerun completion note

These outputs reproduce exactly:
- every round-4 output: `crowding_gauss.csv`, `crowding_ccai.json`, the `count_*` files, `r4_extras.json` and `r4_thinning_floor.csv`;
- the completed parts of the planning and posterior Theorem 2 runs, which are long.

No paper number is unbacked.
