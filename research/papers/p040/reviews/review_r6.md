# Review (Round 6): "The Public Writes a Shortlist: What Public Votes Can and Cannot Certify in AI Constitutions"

Reviewer role: independent area-chair-level reviewer. Target venue: FAccT 2027. I did not write this paper. I read the five earlier reviews and author responses to check that earlier issues are resolved. The judgement below is my own and is not anchored to earlier scores.

## 1. Summary

The paper treats each seat of a k-statement public-input constitution as the claim "statement s is in the top k". It asks three questions: which seats the votes certify, how many seats any valid procedure could certify, and what governs that number. The empirical case is CCAI (1,002 participants, 275 statements, k = 58), with 17 Polis openData conversations used for comparison and tuning.

New in this round:
- **Proposition 6, a pooled (joint-cutoff) seat test.** It certifies s when l_s > U_cut.
  - l_s is an exact Clopper–Pearson lower bound for s's rate at level a_own = 0.04.
  - U_cut is a joint 99% upper bound for the k-th best competitor rate. It is obtained by inverting a count-based partial-conjunction test over all competitors, with pooling levels 𝒰 = {0.05, 0.2, 0.5}.
  - The settings were tuned on openData only.
- **The first certified CCAI seat:** "The AI should not be dangerous/hateful" (122/125 agree). The margin is l_s − U_cut = 0.0025.
- **Corollary 7, the factorised ceiling.**
  - (a) Theorem 3 applied with m_s = 0 bounds how close any valid upper confidence bound for the cutoff can get to it.
  - (b) It is then integrated against s's own UMP power.
  - On the 15 strongest seats this gives a 5.6-seat ceiling for "comparison procedures", against 8.7 for Theorem 3 and 0.87 achieved by the pooled test.
- **Robustness of Theorem 3**, as round 5 asked:
  - an own-votes ablation;
  - an exact Monte Carlo KL to the exactly-k null, which replaces the withdrawn "0.1 nats" claim;
  - the spread of the cutoff under Π_alt;
  - a smoothed-G check.

## 2. Verification performed

**Environment.** I copied `code/` and `results/` to a scratch directory and symlinked `data/`. Settings: `OMP_NUM_THREADS=1`, numpy 2.5.3, scipy 1.18.1, 4 cores.

**Reran and compared with the shipped outputs.**

| Run | Result |
|---|---|
| `PART=tune run_cutoff.py` | `cutoff_tune.json` identical except the timing field. Best is `adaptive|0.01`: 94.70 true and 0.05 false per replicate, against 92.05 / 0.05 for the binomial count test. |
| `PART=ccai run_cutoff.py` (13 min) | `cutoff_ccai.json` (identical apart from timing), `cutoff_opendata.csv`, `cutoff_planning.csv`, `cutoff_size.csv` and `cutoff_dependence.csv` are all **byte-identical**. |
| `alt_job` for EB ranks 0, 1, 2, 9 (shipped seeds 7000 + rank, 300 draws) | Every field equals `cutoff_alt.json`. |
| `fact_job` for EB ranks 0 and 7 (Corollary 7, seeds 8800 + rank) | Every field equals `r6_factorised.json` (0.6573, 0.3880). |
| `PART=ablation run_r6_bounds.py` | `r6_ablation.json` identical. |

**Numbers in the paper checked against these outputs.**
- *The certified seat.*
  - l_s = 0.9365 and U_cut = 0.9340. My own one-sided 96% Clopper–Pearson bound for 122/125 is Beta⁻¹(0.04; 122, 4) = 0.93662. The 0.9365 is the same value on the 2,000-cell grid.
  - The raw 58th-best rate is 0.897 and the EB cutoff 0.887.
  - Grid sensitivity: 9 of 21 settings certify, exactly the pattern the text describes.
  - k-curve: 0/0/0/5/14.
- *Size and openData.*
  - Size max per-tied 0.0135, any-false max 0.55. Dependence max 0.0116, against at most 0.0069 for the count test.
  - openData totals 90/85/72/40.
  - Planning paired differences: +0.7 (0.1, 1.3), +0.3, +1.0, +1.3, −1.2. At m = 100, 1 false certification out of 9.
- *Table 3.*
  - Pooled test 0.973; count test 0.40 in its own draws and 0.35 on the top 15; pooled-test maximum 0.20.
  - 1 false certification in 17,400 seat-draws.
  - U_cut − q: median 1.46σ, 10–90% range 1.28σ–1.64σ.
  - Corollary 7(b): 5.62 as the sum of per-seat maxima over splits, and 5.53 at a_cut = 0.01. 0 seats ≥ 0.8 and 4 seats ≥ 0.5.
  - β_cut for the top seat: 0.072 / 0.105 / 0.232 / 0.624 / 0.985. Seats 2 and 3 agree to within 0.03.
- *Ablation and robustness.*
  - Own-votes ablation 7.12, against 8.73 and 11.62. Selected levels 0.31σ–0.85σ.
  - Exact KL 0.276–1.079 nats, median 0.40, MC SE ≤ 0.03.
  - Cutoff spread: SD 0.135σ, range ±0.23σ, P = 0.004.
  - Smoothed G: 0.899 cutoff, 6.9 → 5.9 and 5.5 → 4.3, ratios 0.73 / 0.80, median ratios 0.74 / 0.79.
- *Figure 4* (`fig_r6_bracket.png`) plots exactly these per-seat values.

**One mismatch (minor).** Section 6.3 says the iid surrogate KL is "0.004–0.14 nats at the lower selected level".
- In `r6_ablation.json`, the lower-level surrogate reaches 0.193 (rank 7) and 0.145 (rank 8).
- For the three single-level seats it is 0.143–0.595 (rank 1: 0.595).
- The surrogate is explicitly called "not a property of the data", so nothing depends on it. The range should still be corrected.

**My own diagnostics** (scratch scripts, not in the package).
1. **Is the tuning winner robust, or a Monte Carlo accident?** The shipped winner beats `0.1|0.005`, which certifies nothing on CCAI, by only 0.15 seats in total. I therefore reran the openData tuning with three fresh seed offsets (700, 800, 900).
   - The 𝒰 set wins every time: `adaptive|0.01` once and `adaptive|0.005` twice. Both certify the CCAI seat.
   - The runner-up `0.1|0.005` trails by 0.45–1.35 seats.
   - So the frozen choice, and with it the one certification, is not a seed artefact of the tuning study. This is reassuring and could be reported.
2. **Does an obvious "coupling" procedure beat the Bonferroni comparison?** Under independence, P_s(c) and P_cut(c) are independent super-uniform p-values for H_c. Combining them at each c by Fisher or by Stouffer, and certifying if every cell rejects, is therefore a valid exact test outside the comparison class. Results:
   - On real CCAI, neither certifies anything.
   - Under Π_alt (top 15 seats, 100 draws each, shipped seeds), Fisher expects 0.52 correct certifications and Stouffer 0.00, against 0.94 for the paper's Bonferroni form.
   - The steep, discrete P_cut favours the min-type split. This is mild empirical support for the authors' view that the gap is mostly about U_cut. It does not affect the class-definition point in M1.

**No unbacked figure or table was found.** Everything I reran reproduces exactly.

## 3. Are the round-5 issues resolved?

| Round-5 item | Status |
|---|---|
| M1: bracket open; joint-cutoff construction not attempted | **Addressed.** Proposition 6 is exactly the construction requested, and it is exact and correct (Section 6). It certifies one seat and raises the Π_alt expectation from 0.38 to 0.97. Corollary 7 partly locates the remaining gap. The bracket is still wide (see M2 below), and the authors say so. |
| M2: "on average" qualifier, "expected seats", the 0.1-nat claim | **Resolved.** The qualifiers are present throughout. "Sum of per-seat averages under different randomizations" is stated in Section 4.1 and in the Table 3 caption. The 0.1-nat claim is withdrawn and replaced by the exact KL, which I reproduced. |
| M3: robustness of Theorem 3 | **Mostly resolved.** The ablation, cutoff spread and smoothed G are all done and reproduced. The posterior draws were not done, and the Limitations say so. Single-versus-pair is not reported, and the paper says why. |
| m1–m9 | **Fixed**, except that the length (m9) is not reduced. The paper is about 86 KB. |

## 4. Reference spot-check (web search)

| Reference | Result |
|---|---|
| Benjamini & Heller (2008), *Biometrics* 64(4):1215–1222, doi 10.1111/j.1541-0420.2007.00984.x (**new**) | **Verified** (RePEc, PubMed, JSTOR copy). The description is fair, with one nuance. BH's PC tests combine the ordered p-values (Simes, Fisher, Bonferroni on the n − u + 1 largest). The S_u(c) count here is a sign-test-type PC combination, a different member of the family. Saying so in one clause would be more precise. |
| Peters, Pierczyński & Skowron (2021), NeurIPS 34, 12726–12737, arXiv:2008.13276 (**new**) | **Verified** (Peters' slides, Pierczyński's thesis). It is correctly attributed for MES. |
| Berger (1982), *Technometrics* 24(4):295–300, doi 10.2307/1267823 | **Verified.** It is the IUT source, as described. |
| Halpern, Hossain & Tucker-Foltz (2024), EC '24, arXiv:2402.11104 | **Verified.** "Characterize which rules are computable from queries on subsets" is accurate. |
| Revel, Milli, Lu, Watson-Daniels & Nickel (2025), ICML, PMLR 267 | **Verified.** It imposes a JR constraint on comment ranking, as described. |
| Kalyanakrishnan, Tewari, Auer & Stone (2012), ICML, 655–662 | **Verified.** LUCB, as described. |
| Gelauff (2026), arXiv:2608.28368 | **Verified** (arXiv abstract page, 28 Aug 2026; 119 conversations). |

No nonexistent or misdescribed reference was found.

## 5. Novelty and prior work

- **The audit framing** remains new as far as I can find. I found no other work that does statistical seat certification for Polis/CCAI outputs.
- **Proposition 6 is a natural, clean construction rather than a deep one.** It combines three standard pieces:
  - an IUT over the cutoff level c;
  - a partial-conjunction count of super-uniform p-values, valid because the count is stochastically at least Bin(k, 1 − u);
  - a Bonferroni split over 𝒰.

  Its value is that it is exact, cheap, provably contains the count test, and is the first procedure to certify anything on CCAI.
- **Missing related literature on inference for the k-th best parameter.** U_cut is a confidence bound for the k-th largest of many parameters. Two closely related lines are not cited:
  - Andrews, Kitagawa & McCloskey (2024, *QJE* 139(1):305–358), "Inference on Winners", which explicitly discusses inference on the k-th-best option;
  - Gu & Koenker (2023, *Econometrica*), "Invidious Comparisons", on empirical-Bayes selection of units above a tail quantile, and Mogstad et al.'s comment on it.

  Neither undercuts the contribution, which is exact, finite-sample and binomial. But a reader will ask how U_cut compares with them, and the second is directly relevant to the EB-truth design.
- **Corollary 7** is a straightforward corollary of Theorem 3 plus an extremal-distribution argument. It is useful because it is evaluated at the deployed process.

## 6. Proof check

**Proposition 6.**
- If s ∉ T_k, then H_{p_s} holds. Certification requires rejecting it, so the size is at most P(P_s(p_s) ≤ a_own) + P(P_cut(p_s) ≤ a_cut).
- For the k competitors with p_j ≥ c, U_j(c) = P_{Bin(m_j,c)}(X ≤ x_j) is super-uniform, so P(U_j ≥ u) ≥ 1 − u.
- Under independence, S_u(c) is stochastically at least B ~ Bin(k, 1 − u). Extra competitors only increase S_u.
- F_B(S) is then super-uniform, because F_B(S) ≥ F_B(B) stochastically and F_B(B) is super-uniform. The union over 𝒰 follows.
- **Correct.** Note that the first term needs no independence between X_s and X_{−s}.

**Cell discretisation.** P_s is non-decreasing and P_cut non-increasing in c. Evaluating P_s at the top of a cell and P_cut at the bottom bounds both over the cell. **Correct and conservative.** The code (`cutoff_test.py`) matches: `Ps` uses `cgrid[1:]`, `U` uses `cgrid[:-1]`, and the leave-one-out count is `I.sum(1) − I`.

**Corollary 7.**
- *(a)* For p with o_k(p) ≥ c, P(U < c) ≤ P(U < o_k) ≤ a_cut. Λ(c, G′) with m_s = 0 is supported on {o_k ≥ c}. NP then applies. **Correct.**
- *(b)* Under Π_alt, X_s is independent of X_{−s}, so P(l_s > U) = E g(U) with g ≤ π_own, which is non-increasing.
  - B̃_i = min_{l ≥ i} β_cut(c_l) is non-decreasing and bounds P(U < c_i).
  - The extremal law pushes mass down to these limits, giving B̃_0·1 + Σ π_own(c_i)(B̃_{i+1} − B̃_i) + π_own(c_J)(1 − B̃_J).
  - **Correct.** `fact_job` implements exactly this, including the reverse cumulative minimum.
- *The class.* The corollary holds for any (a_own, a_cut). The issue is the class to which it is applied (M1).

**Theorems 1–3, Propositions 3–5 and the appendices** are unchanged from round 5, where they were checked line by line. I re-read Theorem 3's proof and the e_k likelihood; both remain correct.

## 7. Statistics: uncertainty, baselines, ablations

**Strengths.**
- The pooled test was tuned on independent data, and the full 21-setting grid is reported on CCAI.
- Least-favourable and participant-dependence size studies are included.
- The paired planning comparison uses the same draws.
- Π_alt achieved power is reported alongside the ceilings under the same design.
- The exact KL comes with an MC SE.
- The cutoff spread, the own-votes ablation and the smoothed-G check are all present.
- The discreteness of the decision is checked at 10,000 and 20,000 cells.

**Weaknesses.**
- **One certification, at a per-seat level, chosen out of 275 statements.** The headline is a per-seat claim, which is the paper's stated object. But:
  - the margin is 0.0025;
  - the test is valid only under independence;
  - the any-false rate of per-seat tests is up to 55% at the tied configuration;
  - the authors looked at CCAI during development.

  Each of these is disclosed. Even so, the closing sentence of the abstract ("with one seat it can be said to have chosen") reads as a stronger claim than a per-seat 95% decision supports. Under the paper's own Recommendation 3, a familywise version (α/M) would certify nothing.
- **Dependence.** The participant random-effect stress test uses random exposure (35 statements per participant). CCAI's exposure is strongly structured: the seeds averaged 386 viewers, and ρ(order, viewers) = −0.83. Correlation among heavily co-exposed statements is exactly what could make S_u(c) over-dispersed. Two cheap checks are missing:
  - a stress test with CCAI's *actual* exposure pattern (resample participants' real seen-sets);
  - the decision under a Markov-calibrated pooled count, which the Limitations mention but do not report.
- **Two different "15 strongest" sets.**
  - Table 3, Corollary 7 and Figure 4 use EB ranks 0–11, 13, 14 and 26, chosen by an averaged Theorem 1 bound ≥ 0.5.
  - The ablation uses EB ranks 0–14.
  - The sums (8.7/11.7 against 8.7/11.6) coincide closely, but readers will assume one set. The x-axis of Figure 4 ("seat 0..14") hides that its last point is rank 26.
- **Corollary 7 is evaluated on 15 seats only.** The other 43 carry up to 7.0 under Theorem 3, so the comparison-class ceiling for all 58 seats is unknown.
- **Theorem 3 posterior uncertainty** is still not assessed. The authors acknowledge this, and the compute argument is reasonable.

## 8. Major issues

**M1. Corollary 7's "comparison class" is defined more broadly than the result supports, which overstates where the gap lies.**
- Corollary 7(b) holds for given component levels (a_own, a_cut). The paper evaluates it only at Bonferroni splits a_own + a_cut = α, at five split values. It then calls the result "a ceiling for every comparison procedure" and "for the whole class of comparison procedures" (abstract, Section 4.1, Section 7.1, Conclusion).
- Under the paper's own independence assumption, a procedure "certify iff l_s > U" can be valid at α with a_own + a_cut > α. Section 4's Proposition 3(a) shows this: a joint calibration pays about z_α√(σ_s² + σ_c²), while a Bonferroni split pays z_{a_own}σ_s + z_{a_cut}σ_c. In the Gaussian equal-σ case that is 2.3σ against 4.1σ.
- Such procedures are outside the 5.6 ceiling. So the statements below are claims about Bonferroni-split comparison procedures only, not about all procedures that compare a bound for s with a bound for the cutoff:
  - "coupling could add at most about 3 seats";
  - "the larger part of the open gap … reduces to one quantity: how tightly the cutoff can be bounded".
- **Fix.** Define the class as "comparison procedures whose component levels satisfy a_own + a_cut ≤ α". Say that the split itself, or any joint calibration of l_s − U, is a second lever. Rephrase the "one quantity" claim accordingly.
- My Fisher and Stouffer diagnostic (Section 2) suggests the second lever is not easy to exploit at CCAI's exposure. Reporting such a check would make the authors' interpretation more convincing, not less.

**M2. The practical bracket remains wide, and the paper's single positive finding is narrow.**
- The achievable count under Π_alt is now 0.97. The Bonferroni-comparison ceiling on the strongest seats is 5.6, the agnostic ceiling 15.7 and the oracle ceiling about 18.
- The new test is a real improvement (2.5× the count test under Π_alt, +5 seats across openData). Still, the policy-relevant answer is "almost nothing is certifiable with current tools, and the theoretical room is somewhere between about 1 and about 6 on the strongest seats".
- This is honestly reported and is not a defect of rigour. It limits significance. Together with the narrowness of the one certification (see Section 7), it is why I do not score this as a strong accept.

**M3. Dependence robustness of the one certification should be checked with CCAI's actual exposure structure, and the Markov-calibrated pooled decision should be reported** (Section 7). The headline seat rests on an independence assumption that the paper's own data visibly strain, through seed over-exposure and shared participants. Both checks are cheap.

## 9. Minor issues

- m1. Section 6.3: correct the surrogate-KL range. The lower selected level reaches 0.19 (rank 7), and the single-level seats reach 0.60 (rank 1).
- m2. Name the two top-15 sets distinctly, and relabel the x-axis of Figure 4 with the EB ranks (… 13, 14, 26).
- m3. Corollary 7(a) at c = q gives 0.07 rather than 0.01. The paper attributes the slack to "the exactly-k structure of the null". Part of it is the randomness of the realized cutoff under Π_alt (SD 0.13σ), together with the fact that Λ fixes exactly k above c while Π_alt has a Bin(274, τ) count. Say both.
- m4. Section 4.2 and the abstract call the joint bound a "partial-conjunction test (Benjamini & Heller, 2008)". Add that the combining function is a count / sign-test statistic, not BH's ordered-p-value combinations.
- m5. Cite Andrews, Kitagawa & McCloskey (2024) and Gu & Koenker (2023) (Section 5).
- m6. "Statement 274" is the CCAI comment-id; in the released matrix it is column 116. Say "comment-id 274" so readers can find it. It is an organizer-account statement posted late, and its 125 viewers are well below the seed average of 386. Saying this pre-empts the inference that it benefited from seed over-exposure.
- m7. The code docstrings in `cutoff_test.py` and `run_r6_bounds.py` still call the test "Proposition 8" and the corollary "Corollary 9", while the paper uses Proposition 6 and Corollary 7. Align them.
- m8. Report the tuning-seed robustness (Section 2, item 1, or an equivalent study by the authors). It directly answers the obvious forking-paths worry about the one certification.
- m9. The abstract's last sentence should say "certified per seat" ("with one seat certified, at the per-seat level, as chosen").
- m10. Length is still about 86 KB. Sections 6.4–6.7 and Appendix B could be cut further for a FAccT full paper. The abstract itself is now very long (five bullet blocks).

## 10. Strengths

1. **The question and the object fit FAccT.** The paper asks a sharp, normatively motivated question and answers it with the right object. Section 7.1's distinction between procedural and representative authorship is well argued.
2. **The new test is exact and correct, and was tuned honestly.** It is the first procedure to certify anything on CCAI. Its settings were frozen on independent data, and the full sensitivity grid is disclosed. My reseeded tuning confirms the choice.
3. **A layered set of upper bounds, all correct and implemented without error.** These are oracle, least-favourable, agnostic and comparison-class bounds, with ablations reproducing every number I checked.
4. **Exemplary candour** about the narrow margin, the independence assumption, the development-time exposure to CCAI, and the open bracket.
5. **Reproducibility is exceptional.** Every regenerated output, including stochastic Monte Carlo runs, is byte- or field-identical.

## 11. Does the conclusion follow?

**Follows:**
- 0 seats certified by one-at-a-time procedures;
- 1 seat certified per seat by the pooled test, narrowly;
- no valid procedure expects more than about 18 seats at fixed truth, and 15.7 on average over assignments;
- Bonferroni-split comparison procedures are capped at 5.6 on the strongest seats;
- exposure governs the contested band within processes;
- the realized-electorate point estimate differs in about 9 seats;
- "the public writes a shortlist".

**Over-reaches (text only):**
- "every comparison procedure" and "reduces to one quantity" (M1);
- "one seat it can be said to have chosen" without the per-seat qualifier (m9).

## 12. Scores

| Criterion | Score (1–10) |
|---|---|
| Novelty | 6 |
| Rigor | 8 |
| Correctness | 8 |
| Significance | 7 |
| Clarity | 6 |
| Reproducibility | 10 |
| **Overall** | **7** |

**Decision: minor revision (accept at 7).**
- The requested construction was delivered, and it is correct, exact, honestly tuned and fully reproducible.
- Every round-5 issue is resolved or explicitly acknowledged.
- No unbacked result was found, and the references check out.

**Why not 8.**
- The positive empirical result is a single per-seat certification with a 0.0025 margin, resting on independence.
- The "where the gap sits" decomposition is stated for a broader class than it covers.
- The remaining bracket (about 1 to about 6 on the strongest seats) still leaves the policy answer open.
- The methodological novelty is a clean combination of standard tools.

Three things would move this paper up:
- a dependence-robust or real-exposure confirmation of the certified seat;
- a correctly scoped comparison-class ceiling that also covers non-Bonferroni calibrations;
- either a cutoff bound materially tighter than 1.46σ, or a proof that about 1σ is unattainable.
