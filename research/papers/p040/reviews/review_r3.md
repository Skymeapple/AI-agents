# Review (Round 3): "The Public Writes a Shortlist: Sharp Limits on What Public Votes Can Certify in AI Constitutions"

Reviewer role: independent area-chair-level reviewer. Target venue: FAccT 2027. I did not write this paper. I read the round-1 and round-2 reviews and both author responses so I could check that earlier issues are resolved. The judgement below is my own.

## 1. Summary

The paper asks which seats of a public-input AI constitution the public's votes statistically *determine*. A seat is the claim "statement s is in the top k."

**Theory.**
- **Theorem 1** is an oracle ceiling. It reduces any per-statement-valid certification procedure to a one-sample test on s's own votes, and then applies Neyman–Pearson.
- **Proposition 2** is an intersection–union "seat test" with multiplicity k for "in" claims.
- **Corollary 3** brackets the exposure that certification needs to within about 5× (asymptotic, k = 58).
- Proposition 4 and Appendix A are carried over.

**Empirics on CCAI** (1,002 participants, 275 statements, 58 seats).
- No seat is certified by any of four valid procedures.
- The oracle ceiling is about 20 expected certifiable seats (posterior 17–24).
- 15 statements are bootstrap-stable-in.
- A realized-electorate estimand (imputing the roughly 91% of unseen votes) gives the same picture.

**Empirics on 18 Polis processes.**
- Within-process thinning by votes versus by participants gives a log-m slope of −0.39 (clustered t = −8.3). Headcount at fixed m has a coefficient of +0.06.

**Simulations.**
- Planning: votes per statement needed for a target number of certified seats.
- Routing: rank-aware routing certifies 1.5–2.7× more seats than uniform exposure at 4–8× budget.
- Bootstrap stability tracks the oracle ceiling.

**Secondary audits.**
- Designer discretion against noise baselines.
- Misaligned released opinion-group labels.
- Exposure capture by count-based proportional rules.

## 2. Verification performed

**Rerun.** I copied `code/` and `results/` to a scratch directory, symlinked the shipped `data/`, set `OMP_NUM_THREADS=1`, and re-ran every round-3 script. Environment: numpy 2.5.3, scikit-learn 1.9.1, scipy 1.18.1.
- `BB=1000 run_certify.py`
- `certify_robust.py`
- `run_routing_sim.py`
- `run_estimand.py`
- `run_thinning.py`
- `validate_seat_test.py` (see the note at the end of this section)

The round-1/2 scripts (`run_ccai.py`, `run_opendata.py`, `opendata_stats.py`, `run_exposure_rules.py`) are unchanged since round 2. The round-2 reviewer reproduced them byte-for-byte, and I did not rerun them.

**Byte-identical to the shipped outputs:**
- `certify_ccai.json` (only `runtime_sec` differs);
- `certify_opendata.csv`, `certify_planning.csv`, `certify_ccai_statements.csv`, `certify_ccai_by_design.csv`;
- `certify_robust.json`;
- `routing_sim.csv`;
- `estimand_ccai.json` and `estimand_ccai_statements.csv`;
- `thinning.csv` and `thinning.json`.

**Paper numbers checked against the regenerated outputs (all match):**
- Table 1, every cell (4 scores × cert-in/out × stable/contested).
- Top statement 0.976, rank CI [1, 157].
- k-curve: no certifications at k = 10/20/30/100; 1 by the seat test at k = 150.
- Threshold mode: 39/181, 43/188, 110/210.
- Critical values: rank CI median 3.52, seat test z = 3.13.
- Ceiling: 19.9 / 8 / 15 (EB truth) and 20.2 / 8 / 15 (raw truth). Posterior 17.1–20.1–23.7 and 4–7–11. Le Cam count 32.5 (26–38).
- EB prior: α̂ = 8.31, β̂ = 2.19.
- Estimand table: 14/111/150, 15/106/154, 17/107/151. FPC factor 0.96. CV AUC 0.85 vs 0.71. Log-loss 0.37 vs 0.46. Jaccard 0.73. ρ = −0.35.
- Thinning: −0.387 (t = −8.29), +0.056 (t = 2.16). 18/18 negative, median −0.43, IQR −0.55 to −0.33. Matched ratio 0.97 (0.91–1.01).
- Cross-process: t = −4.31 / −3.04 HC3; drop-both −1.42; LOO −5.44 to −2.20; k/M-controlled −3.74; κ ρ = 0.73 (p = 6.5×10⁻⁴) and 0.61 (p = 0.012).
- Disagreement baselines: 89.4 / 4.0 / 6.6; rank window 87.0; matched noise σ = 0.0225, distance 0.43, 95.5% contested and 1.8% stable-in. 10 of 15 stable-in statements excluded by some design, 7 kept by all consensus designs.
- Planning table, every mean. There were no false certifications in all 140 runs.
- Routing table, every mean and SD. The ratios 2.7/2.1 at 4× and 1.7/1.5 at 8× match. The single false seat-test certification is in the rank-aware arm at 4×, replicate 3. Without the floor, cutoff-arm certifications average 4.5–6.2 per run, of which 0.7–1.5 are false, and `cert_in_nofloor_boundary == cert_in_nofloor` in every cutoff run.
- Seat-test size (from the shipped `seat_test_size.csv`/log): per-tied rate 0.016–0.028 (Bonferroni) and 0.020–0.043 (bootstrap); any-false 31–68%; Mogstad 16–21%.

**`validate_seat_test.py`.** I started a rerun, but it had not finished on the shared machine when this review was written. I checked the paper's numbers against the shipped CSV, which the script writes deterministically (seed 31).

**Figures.**
- Figure 2 is consistent with `certify_opendata.csv` and `thinning.csv`.
- Figure 3 is consistent with `certify_planning.csv` and `routing_sim.csv`. Its legend calls the ceiling "Thm 2 oracle ceiling", but the paper calls it Theorem 1 (see minor issues).

**Mismatches found (all minor wording or labelling errors, none affecting a result):**
1. Sec. 6.4: "13 of 18 processes certify 0–2 seats. None of the others certifies more than 5." The 13 is correct. But `march-on` certifies 16, which the next sentence itself reports. The sentence should say "apart from `march-on`".
2. Routing table: total votes are labelled 34,563 / 138,252 / 276,504 for every arm. In `routing_sim.csv` the uniform arm has 34,375 / 138,050 / 276,375 (batch rounding). The difference is under 0.6%, but the labels should be accurate, or the arms equalized.
3. Planning text: "replicate SDs of 3 or less". The maximum is 3.30 (seat test with bootstrap calibration at m = 1,600).

I found no unbacked headline number. Reproducibility remains exemplary.

## 3. Are the round-2 issues resolved?

| Round-2 item | Status |
|---|---|
| M1: zero-variance artefact; routing mechanism misdescribed | **Resolved.** An Agresti–Coull centre and floor are added. The 13-viewer openData certification is gone. Cutoff routing now certifies nothing, the old explanation is withdrawn, and I confirmed the `nofloor_boundary == nofloor` diagnostic. |
| M2: fragile exposure law | **Resolved in presentation.** Drop-both, HC3, LOO and the k/M control are all reported, and "law/confirmed" is removed. A within-process thinning test is added. Its interpretation is over-sold; see M2 below. |
| M3: 89% has no baseline | **Resolved.** Two baselines are added and the 89% is explicitly declared uninformative. The surviving claim, 4.0% vs 1.8%, is modest and has no uncertainty; see minor issues. |
| M4: no more powerful valid procedure | **Resolved.** The seat test is added and is valid; I checked the proof. The oracle ceiling now brackets the answer. |
| M5: estimand | **Resolved, with a caveat.** The realized-electorate analysis is added. Under exchangeability it is nearly identical to the superpopulation analysis by construction (see M3 below). |
| m1–m8 | Resolved. The m3 fix introduced a Theorem 2/Theorem 1 naming mismatch in Fig. 3. |

## 4. Reference spot-check (web search)

I prioritised references added in round 3.

| Reference | Result |
|---|---|
| Halpern, Hossain & Tucker-Foltz (2024), EC '24, 941–963, arXiv:2402.11104 (new) | Verified. Characterizes which rules can be computed from queries on subsets of candidates. Described correctly. |
| De, Gelauff, Goel, Milli, Procaccia & Siu (2026), "Question the Questions", WWW '26, arXiv:2511.04588 (new) | Verified. It audits representation of question slates with JR, as described. |
| Kaufmann, Cappé & Garivier (2016), JMLR 17, 1–42 (new) | Verified. Change-of-measure lower bounds; includes m-best identification. |
| Chen, Lin, King, Lyu & Chen (2014), "Combinatorial pure exploration", NIPS 2014, 379–387 (new) | Verified. |
| Berger (1982), *Technometrics* 24(4), 295–300 (new) | Verified. Intersection–union tests for a null that is a union of sets. |
| Anthropic (2026), "Claude's new constitution", Jan 21, 2026 | Verified. The PDF credits named authors (Askell, Carlsmith and others, plus "several Claude models"). "Named internal authors" is fair. |
| Conitzer et al. (2024), ICML, PMLR 235:9346–9360 | Verified. |
| Mogstad et al. (2024), REStud | Verified in round 2. Note that it also constructs **τ-best confidence sets**, which bear directly on top-k membership. The paper does not mention them (see M4). |

No fabricated or misdescribed references were found.

**Orphan reference.** Fish et al. (2024), "Generative social choice", is listed in the References but never cited in the text. Either cite it (it is relevant to LLM-drafted statement slates) or remove it.

## 5. Novelty and prior work

- **The audit framing is new and useful.** I searched for prior statistical-certification or rank-inference analyses of Polis/CCAI outputs and found none. Treating a constitution seat as a top-k claim, and reporting certified, stable and contested bands, is a crisp contribution for FAccT.

- **Theorem 1 is a correct but elementary reduction.**
  - Freezing the other statements' votes, conditioning, and applying NP to a one-dimensional binomial family is a standard argument.
  - Its value is practical: an exact, computable per-seat ceiling. It is not technical novelty. "Sharp limits" in the title is fair only in the sense that the bound is attained by an oracle.

- **Proposition 2 is a direct application of Berger's IUT principle** to the null "at least k others are at least as good."

- **Missing literature: classical ranking and selection.** This is the oldest literature on exactly "how many observations are needed to select the top k with guaranteed probability":
  - Bechhofer's indifference-zone formulation (1954);
  - Gupta's subset selection (1965);
  - the Gibbons–Olkin–Sobel monograph.

  The planning table and Corollary 3 are closely related to indifference-zone sample-size calculations. Not citing this literature overstates the novelty of the "votes needed" results.

- **Other omissions.**
  - Mogstad et al.'s τ-best sets.
  - Bazylik, Mogstad, Romano, Shaikh & Wilhelm (2025, *J. Econometrics*), which gives finite-sample rank inference for multinomial vote-share data: ranking political parties from survey support. This is the closest methodological neighbour for vote-based rankings, and its exact finite-sample methods could replace the asymptotic seat test at small m.

- **The thinning test** is new as an empirical design, but its outcome is largely implied by binomial sampling (M2).

## 6. Proof check

**Theorem 1.** Correct.
- Step 1: p′ lowers only p_s to q_s − ε, so k others lie strictly above and s ∉ T_k(p′).
- Step 2: under independent statements, X₋s has the same law under p and p′. So φ(X_s) = E[1{s ∈ C} | X_s] is a level-α test of p_s = q_s − ε.
- Step 3: by MLR and NP, its power is at most the UMP power. Continuity in ε holds for the randomized binomial UMP test.
- Remark 3 (dependence) is correct when the alternative keeps the conditional law of X₋s given X_s.
- `np_ceiling` implements exactly the randomized UMP test: c is the smallest value with P(X > c) ≤ α, with randomization g at c.

Two caveats should be stated more prominently:
- (i) m_s is treated as fixed. Polis exposure is partly vote-dependent through routing and moderation order, and then the reduction in step 2 fails.
- (ii) The abstract says the bound is computable "from the seat's exposure alone". It also needs the true rates, which are handled by posterior draws.

**Proposition 2.** Correct, both directions.
- If s ∉ T_k, some k-set S* has p_j ≥ p_s. Certification needs the k-th smallest t_sj to exceed c, which forces some j ∈ S* above c. The union bound gives k(1 − Φ(c)) = α asymptotically.
- The out-claim mirror is also correct. I checked that "(M − k)-th smallest t_js > c" means s is significantly below at least k others.
- The bootstrap calibration's appeal to Slepian ("largest-variance competitors are least correlated") is a heuristic, not a proof. The size table supports it empirically (≤ 0.043). Say "heuristically" in Sec. 3.

**Corollary 3.**
- The arithmetic is correct: 2(3.13 + 0.84)²/(1.645 + 0.84)² = 5.10, and z_{1−0.05/58} = 3.13.
- The sufficiency side considers only the nearest competitor. With many near-cutoff competitors, the simultaneous requirement (beat all M − k) lowers power. The paper acknowledges this: simulation gives a factor of 8–10.
- The abstract's "within a factor of about 5" should therefore carry its qualifier: asymptotic, single nearest competitor.

**Proposition 4 and Props A1/A2.** Re-checked and correct.
- A1: |F| ≥ (1 − τ)N − g ≥ N/k under the stated N, and c_F has group agreement ≤ 1 − τ < τ.
- A2: X stays uncovered throughout, so each greedy step covers ≥ N/k new voters from U \ X.
- The 0.893 figure is correct.

## 7. Statistics: uncertainty, baselines, ablations

**Strengths.**
- B = 1,000 participant bootstraps, with a variance floor.
- Four valid procedures, plus a size study at least-favourable configurations.
- A posterior interval on the ceiling.
- 10-replicate simulations with SDs.
- Cluster-robust within-process inference.
- Matched-noise baselines.
- Honest reporting of fragile and null results.

**Weaknesses.**
- **Validity is per seat, not familywise.** At k + 1 ties, 31–68% of replicates falsely certify at least one tied statement. This is disclosed. Because the CCAI headline is "zero certified", it errs in the safe direction. But Recommendation 3 (publish each seat's class under the seat test) would license familywise-invalid claims about a constitution. The recommendation should require a simultaneous or step-down procedure, or an explicit per-seat caveat.
- **Stability in the thinning study has no floor.** The outcome of the thinning regression is the bootstrap contested count. Stability has no variance floor, so at the thinnest levels (m ≈ 20) statements with p̂ = 1 become spuriously stable. For CCAI, stable-in is 18 at f = 0.25 against 15 on the full data. This biases contested counts down at low m and flattens the slope. The effect is conservative for the paper's claim, but it should be noted, or the floor applied to stability too.
- **The 4.0% vs 1.8% designer-vs-noise comparison has no interval.**
  - It rests on few statements (15 stable-in).
  - It uses a single homoscedastic noise scale, whereas real sampling noise is exposure-dependent.
  - A bootstrap over noise draws, and a heteroscedastic (SE-scaled) noise baseline, would make this claim usable.

## 8. Major issues

- **M1. The normative bridge is asserted, not argued.**
  - The central premise, "a constituency writes a seat only if its votes determine that seat" in a counterfactual "had everyone seen everything" sense, is a substantive normative position. It is not a statistical fact.
  - Elections are not considered illegitimate because non-voters might have voted differently. A procedural account (Gabriel's "fair process", which the paper cites approvingly) could hold that the public authored whatever its procedure output.
  - For a FAccT audience, the paper should engage this objection explicitly. It should say which conception of authorship or legitimacy (epistemic, representative, procedural) requires determination, and cite the relevant democratic-theory literature, for example on sortition and statistical representativeness.
  - As written, "authorship requires determination" carries the whole Discussion, and no argument supports it.

- **M2. The within-process thinning test is called "decisive", but it largely re-derives sampling theory.**
  - For the av|seen score with participants as the resampling unit, per-statement SEs scale as 1/√m. Holding the agenda fixed, contested counts must then fall with m roughly as m^(−1/2). The paper itself concedes "this is close to what independent participants imply."
  - The design cannot tell "headcount" apart from "votes per participant". With process fixed effects, log n at fixed log m is algebraically the same as minus log(votes per participant). So "+0.06 for headcount" equally means "fewer votes per participant at fixed m slightly hurts."
  - The design only *removes* exposure and draws from the same population. It says nothing about added participants bringing new statements or new opinion structure, which is what "more participants" means in practice.
  - Contribution 4 should be reframed as a confirmation that the sampling model describes real Polis data well (homogeneous slopes, 18/18), not as a "decisive test."

- **M3. The realized-electorate result is close to tautological under exchangeability.**
  - Exchangeable imputation draws the unseen votes from the same beta-binomial that defines the superpopulation posterior. With an FPC of 0.96, identical bands are guaranteed. Only the MAR model (17/107/151) adds information.
  - The text ("closes the escape route") should say that the exchangeable row is a calculation, not evidence.
  - It should also give the MAR result its due, including its own non-trivial finding that the realized top 58 *moves* (Jaccard 0.73). That finding deserves more emphasis than it gets, since it says the av|seen constitution is not even the point estimate of what the realized electorate would choose.

- **M4. Related work omits the directly relevant statistics literature.**
  - The missing items are ranking-and-selection (Bechhofer; Gupta; Gibbons–Olkin–Sobel), Mogstad et al.'s τ-best sets, and Bazylik et al. (2025).
  - At minimum, discuss them and position Corollary 3 and the planning table against indifference-zone sample sizes.
  - Ideally, compare the cert-out counts with τ-best sets, and comment on whether exact multinomial methods would change anything at small m.

## 9. Minor issues

- m1. Abstract: "bounds the expected number of certifiable seats from the seat's exposure alone." It also needs the truth or a posterior.
- m2. Abstract and Contribution 2: "more powerful than rank-confidence intervals" is shown in simulation, not proved. Say "in our simulations." Similarly, "within a factor of about 5" needs "(asymptotic, nearest-competitor)."
- m3. Figure 3 legend: "Thm 2 oracle ceiling" should read "Theorem 1." The code (`certify.np_ceiling` docstring, `ccai_theorem2_ceiling_*` keys) also says Theorem 2.
- m4. Figure 2: the purple and teal marker colours are not explained in the caption.
- m5. Fix the three wording and labelling mismatches in Sec. 2 above: the "None of the others … more than 5" sentence, the routing budgets, and "SDs of 3 or less."
- m6. Sec. 3: describe the Slepian-based bootstrap critical value as a heuristic.
- m7. Cite Fish et al. (2024) in the text or remove it from the References.
- m8. The seat test certifies noticeably more than rank CIs on openData (for example, `march-on` 23 vs 16, `bowling-green` 8 vs 4, `ssis` 7 vs 4; see `certify_opendata.csv`). This supports the paper's argument and is worth a sentence in Sec. 6.4.
- m9. The κ index is reported against contested/k, and κ contains M/k. I checked that κ without the M/k factor still predicts contested/M (ρ = 0.77 on all 18, 0.67 with p = 0.004 on 16), so this is not an artefact. Reporting that version removes a reader's obvious objection. Note also that on the 16-process subset, m alone does not predict contested/M (ρ = −0.31, p = 0.25). The κ result is driven by crowding at the cutoff, which the paper already hints at.
- m10. README: the round-3 timings are given, but `validate_seat_test.py` (about 25 minutes at 1 thread) dominates the new runtime. It took longer on a loaded machine.

## 10. Strengths

1. A sharp and important question, answered with the right object: the per-seat certification of a published constitution.
2. A clean bracket: zero certified by any valid procedure that can be run, against an oracle ceiling of about 20. This turns a procedure-relative null into an interpretable statement.
3. An exemplary response to review. Every round-2 major point was fixed with new code, and claims that did not survive (the routing mechanism, the 89% figure, "law") were withdrawn, not defended.
4. Complete, deterministic reproducibility. Every number I checked regenerated byte-for-byte.
5. Useful, actionable recommendations: a certification statement, a planning table, and falsifiable predictions P1–P3.

## 11. Does the conclusion follow?

**Follows:**
- On CCAI no seat is certified, and even an oracle could expect only about a third.
- Exclusion is easy and selection is hard.
- Exposure per statement is the operative quantity within a process.
- Rank-aware routing helps at budgets of 4× and above, and cutoff routing does not.
- Stability measures roughly what an oracle could certify.

**Over-reaches:**
- "decisive within-process test" (M2);
- "Non-determination is not an artefact of sampling participants" as an empirical finding, rather than a consequence of exchangeability (M3);
- the normative step from non-determination to non-authorship (M1);
- "sharp", "exact" and "from exposure alone" phrasing in the abstract (m1, m2).

## 12. Scores

| Criterion | Score (1–10) |
|---|---|
| Novelty | 6 |
| Rigor | 7 |
| Correctness | 8 |
| Significance | 7 |
| Clarity | 8 |
| Reproducibility | 10 |
| **Overall** | **7** |

## 13. Decision

**Minor revision; accept-leaning (7).** The statistical core is now correct, valid and fully reproducible. The headline (no certified seats, a ceiling of about 20, a contested band of about 110) is robust across four procedures, four scores and two estimands. Every round-2 issue was addressed honestly.

What keeps this from a strong accept:
- the theoretical results are elementary, and the paper does not place them against the ranking-and-selection literature;
- the "decisive" thinning test is largely a confirmation of sampling theory;
- the normative premise that carries the Discussion is asserted rather than argued.

All of these can be fixed in the text without new experiments, apart from optional uncertainty on the designer-vs-noise comparison.
