# Response to Review Round 3

We thank the reviewer for a third full rerun and for a review that separated what is now solid (the statistical core and its reproducibility) from what still limits the paper. The three limits were elementary theory not placed against ranking and selection, a "decisive" test that mostly confirms sampling theory, and a normative premise that was asserted rather than argued. We agree with all three. The paper has been rewritten rather than patched. Its new title drops "Sharp Limits": "The Public Writes a Shortlist: What Public Votes Can and Cannot Certify in AI Constitutions".

## 0. Diagnosis and the new contribution

**Why round 3 was not a strong accept.** The theory stopped at an oracle bound that a feasible procedure is not obliged to approach. Round 3 itself left open whether the factor 2 in the bracket, and the multiplicity, could be avoided. Without that, "0 certified versus a ceiling of about 20" could still be read as a weakness of the procedures. Novelty also rested on the framing rather than on new statistical content, and the ranking-and-selection literature was missing.

**What is new in round 4.** New code is in `code/crowding.py`, `run_crowding.py`, `count_test.py`, `run_count_test.py` and `run_r4_extras.py`. All outputs are in `results/`.

1. **Theorem 2 (least-favourable-mixture ceiling).**
   - Statement: a valid procedure must hold its level at every configuration in which s is outside the top k. Its power is therefore bounded by the Neyman–Pearson test of the truth against any *mixture* of such configurations (Lehmann & Romano's least-favourable-distribution argument).
   - Computation: we evaluate it for a family that moves s to a value a and raises a random h-subset of the r competitors just below a. The likelihood ratio involves an elementary symmetric polynomial, which we compute by dynamic programming. To avoid selection bias, the bound is re-estimated on fresh draws after selecting (a, r).
2. **Proposition 3 (Gaussian limits), which answers the open question.**
   - (a) With an isolated cutoff competitor, any valid procedure needs m ≥ 2(z_{1−α} + z_{1−β})² v/Δ². The factor 2 is necessary.
   - (b) With r statements crowded at the cutoff, any valid procedure has power → α unless Δ/σ ≳ √(2 log r). The proof is a truncated second-moment argument giving total variation → 0.
   - Consequence: the seat test is rate-optimal in both regimes. The asymptotic exposure bracket (now Corollary 6) shrinks from 5.1 to **2.55** at k = 58.
   - Exact binomial check (`crowding_gauss.csv`): at ζ = 3 the r = 1 bound is 0.685, against a Gaussian prediction of 0.683; Theorem 1 gives 0.913. At r = 128 the bound falls to 0.225.
3. **Theorem 2 on CCAI.**
   - Expected certifiable seats are **18.1** (EB truth) and 18.8 (raw). Over 20 posterior draws the 90% interval is 16.5–20.5. The number of seats with ≥ 80% ideal power halves, from 8 to 4.
   - **The ceiling is robust**: tightening lowers it by only 8%.
   - The finite-m gap between feasible procedures and the ceiling (about 8× in exposure) is therefore *not* explained by these local lower bounds. We state this as an open problem in the paper rather than hiding it.
4. **Proposition 5: an exact, finite-sample count seat test.**
   - Construction: Clopper–Pearson bounds, plus a generalized-FWER allowance of L "fallen" competitors (Lehmann & Romano, 2005).
   - Validity: the Markov calibration is valid under **arbitrary dependence** between statements. The binomial calibration is valid under independence.
   - Power against the seat test in the same runs, CCAI-calibrated planning simulation: **1.8 vs 0.6 at m = 200, 7.1 vs 4.6 at 400 and 14.4 vs 12.6 at 800**. They are equal at m ≥ 1,600.
   - Size (`count_size.csv`): per-tied-statement false rate ≤ 0.0073, against ≤ 0.043 for the seat test. Family any-false is ≤ 34%, against 31–68%. A participant-random-effect stress test (SD up to 2) showed no inflation.
   - On openData it certifies 85 seats in total, against 72 for the seat test and 40 for rank intervals. **On CCAI it certifies 0.**

**Together.** Round 3 bracketed CCAI between 0 (feasible) and about 20 (oracle). Round 4 adds three results:
- the oracle bracket is essentially tight against valid-procedure lower bounds, at about 18;
- the seat test's asymptotic costs are provably unavoidable;
- an exact test, which uses no asymptotics at CCAI's m ≈ 80 and needs no independence in its Markov form, still certifies nothing.

"No seat is certified" is now established for six procedures, including two exact ones. "About 18 could be" is established as a bound that every valid procedure obeys.

## 1. Major issues

**M1. The normative bridge is asserted, not argued. Accepted; Sec. 7.1 is rewritten.** We now distinguish three claims a public-input constitution can make, and cite the relevant theory (each reference verified by web search).
- *Procedural legitimacy* (Gabriel, 2020) does **not** need determination. A fair lottery among tied statements is a fair process (Guerrero, 2014, on lottocracy), and elections settle near-ties by tie-break rules. We say explicitly that our results do not undermine this claim; they only say which stage of the process settled most seats.
- *Representative authorship*, "the public chose / would choose these", has the counterfactual form of deliberative polling (Fishkin, 2009) and of Pitkin's (1967) "standing for". It is true of a seat only to the extent the data determine that seat. **This is what the audit tests.**
- *Epistemic authority* (Estlund, 2008, who argues that fair proceduralism alone does not ground authority) bears on determination indirectly.

The conclusion is narrower and now argued: determination is necessary for **true attribution**, not for legitimacy. The two honest options (declare tie-breaking or a lottery, or collect more exposure) follow from it.

**M2. The thinning test is "decisive" but largely re-derives sampling theory. Accepted; reframed.**
- Contribution 4 and Sec. 6.4 now call it "a within-process check that the sampling model describes real Polis data, homogeneously across 18 processes", and say it is "not an independent discovery".
- We adopt the reviewer's algebraic point: with process fixed effects, log n at fixed log m equals minus log(votes per participant).
- We state that thinning cannot show what *added* participants bring (new statements, new opinion structure).
- On stability without a floor: we reran all 234 thinned data sets with Agresti–Coull-floored rates inside each bootstrap (`run_r4_extras.py`, `r4_thinning_floor.csv`). The unfloored rerun reproduces round 3 exactly (−0.387, t = −8.29). With the floor, the log-m slope is −0.382 (t = −12.3), the log-n coefficient +0.047, and the per-process slopes are negative in 18/18 (median −0.43). CCAI's spurious stable-in count at f = 0.25 drops from 16.3 to 10.0. The reviewer's concern was correct, and the conclusion is unchanged.

**M3. The realized-electorate exchangeable result is close to tautological. Accepted.**
- Sec. 6.3 now says "the exchangeable row is a calculation, not evidence", and explains why the FPC of 0.96 makes it near-identical by construction.
- The MAR model is given its due as the informative row. Its finding is promoted to the abstract and conclusion: the realized electorate's estimated top 58 differs from the av|seen top 58 in about 9 seats (Jaccard 0.73), with exposure-correlated corrections (ρ = −0.35). The av|seen constitution is not even the point estimate of what these participants would choose.
- "Closes the escape route" is deleted.

**M4. Missing statistics literature. Done, with analyses.**
- *Ranking and selection.* New paragraph in Sec. 2 on Bechhofer (1954), Gupta (1965) and Gibbons, Olkin & Sobel (1977), all verified. We position the planning table and Corollary 6 as indifference-zone-style sample-size calculations and state three differences: a per-seat top-k target at unequal realized exposure; a test-level guarantee rather than probability of correct selection; and configuration-specific rather than worst-case lower bounds. Gupta's subset selection is identified as the "out" side of our problem.
- *τ-best sets.* Computed: the 95% τ-best set for τ = 58 contains **252 of 275** CCAI statements (simultaneous cert-out = 23). This is now a headline number in Sec. 6.2.
- *Bazylik et al. (2025, J. Econometrics 250, 106010).* Discussed, with a reason why their multinomial conditioning does not transfer (each Polis statement is a separate binomial on a different subset of participants). The reviewer asked whether exact methods would change anything at small m. We answer with two exact procedures. The count seat test (Proposition 5) certifies 0 on CCAI under both calibrations and both scores. Pairwise one-sided Fisher exact tests at α/k also certify 0: the best statement beats 156 of the 217 competitors it would need.

## 2. Weaknesses in Sec. 7 of the review

- **Familywise vs per-seat (Recommendation 3).** Changed. Recommendation 3 now requires per-seat classes to be labelled "per seat", and requires familywise claims to use simultaneous rank intervals or a Bonferroni α/M adjustment. The any-false rates (seat test up to 68%, count test up to 34%) are quoted in the recommendation itself.
- **Stability without a floor in thinning.** Done (see M2).
- **Designer-vs-noise comparison without an interval** (`r4_extras.json`).
  - Designers: 4.0%, with a 95% design-bootstrap interval of 2.9–4.9%.
  - Homoscedastic noise: 1.6% (0.9–2.3%) over 200 noise draws.
  - The requested **SE-scaled heteroscedastic** baseline: 0.1% (0.0–0.3%).
  - No noise draw reached the observed share. The claim is now quantified and stronger.

## 3. Minor issues

- **m1.** The abstract now says that the ceiling is computed from each seat's exposure *and a posterior over the true rates*.
- **m2.** Both abstract qualifiers are fixed. The power advantage over rank intervals is stated as "in our simulations". The bracket is stated as asymptotic and nearest-competitor, now 2.55 (Corollary 6).
- **m3.** The Figure 3 legend now reads "Thm 1 oracle ceiling" and adds the Theorem 2 ceiling and the count test. The `np_ceiling` docstring is corrected. The historical JSON key name is documented in `code/README.md`, because renaming it would break byte-identity with the reviewed outputs.
- **m4.** The Figure 2 caption now explains the colours: orange is CCAI, purple the Austria-climate conversations, teal the other openData conversations.
- **m5.**
  - "Apart from `march-on`…" is fixed.
  - The routing budgets are now given separately for the uniform arm (34,375 / 138,050 / 276,375).
  - The SD claim now reads "at most 3.3".
- **m6.** The bootstrap critical value is now described as chosen "heuristically, by analogy with Slepian's inequality … no proof".
- **m7.** Fish et al. (2024) is now cited in Sec. 2: generative social choice makes the agenda, and therefore exposure, a design variable.
- **m8.** Added to Sec. 6.4, with the count test: for example, `bowling-green` 4 / 8 / 8 and `ssis` 4 / 7 / 7 (rank / seat / count).
- **m9.** Adopted. κ₀ without M/k predicts contested/M with ρ = 0.77 (p = 1.9×10⁻⁴) on all 18 and 0.67 (p = 0.004) on 16, while m alone does not on 16 (ρ = −0.31, p = 0.25). The text now says the cross-process band is governed by exposure together with crowding at the cutoff, linking it to Theorem 2 and Proposition 3(b).
- **m10.** The README now notes that `validate_seat_test.py` dominates the runtime, and lists the round-4 timings.

## 4. Numbering map (round 3 → round 4)

| Round 3 | Round 4 |
|---|---|
| Theorem 1 | Theorem 1 |
| — | Theorem 2 (new) |
| — | Proposition 3 (new) |
| Proposition 2 (seat test) | Proposition 4 |
| — | Proposition 5 (new, count test) |
| Corollary 3 | Corollary 6 (bracket 5.1 → 2.55) |
| Proposition 4 (partition leverage) | Proposition 7 |

## 5. What we did not do, and remaining limitations

- We did not close the finite-m gap between feasible procedures and the ceiling. Theorem 2 shows that local mixtures do not explain it, and we list this as open.
- We did not prove robustness of the binomial count test to cross-statement dependence. The Markov calibration is the dependence-free option, and it is weaker.
- Validity under adaptive (routed or vote-dependent) exposure remains unproved.

## 6. References added (each verified by web search this round)

- Bechhofer (1954), *Ann. Math. Statist.* 25(1), 16–39.
- Gupta (1965), *Technometrics* 7(2), 225–245.
- Gibbons, Olkin & Sobel (1977), Wiley.
- Bazylik et al. (2025), *J. Econometrics* 250, 106010.
- Lehmann & Romano (2005), *Ann. Statist.* 33(3), 1138–1154.
- Lehmann & Romano (2005), *Testing Statistical Hypotheses*, 3rd ed.
- Donoho & Jin (2004), *Ann. Statist.* 32(3), 962–994.
- Clopper & Pearson (1934), *Biometrika* 26(4), 404–413.
- Pitkin (1967), UC Press.
- Fishkin (2009), OUP.
- Guerrero (2014), *Phil. & Public Affairs* 42(2), 135ff.
- Estlund (2008), Princeton UP.
