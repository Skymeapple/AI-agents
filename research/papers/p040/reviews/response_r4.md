# Response to Review Round 4

We thank the reviewer for a fourth full rerun, including the long Theorem 2 runs, and for a review that names exactly what stood between the paper and a higher score. The reviewer named two things. The first is a set of text fixes: upper bounds were presented as achievable, Proposition 3's consequence was overstated, the noise baseline was framed in a near-circular way, and review-process scaffolding remained. The second is substantive: "a paper that attained or tightened the finite-m bound, so that the achievable count at CCAI's exposure is pinned down, would merit a higher score." We have done every text fix. We have also added a new result, Theorem 3, aimed at the substantive point. It tightens the bound in a principled direction and explains where the oracle ceiling's power comes from. It does **not** fully pin down the achievable count, and we say so plainly in the paper.

## 0. Diagnosis and the new contribution

**Why round 4 was not a strong accept.** The paper's empirical headline, 0 certified seats, rested beside an upper bound of about 18 that no valid procedure was known to approach. Both Theorem 1 and Theorem 2 are attained, if at all, only by Neyman–Pearson tests that know every competitor's rate. A reader could not tell whether the 18 measured what CCAI's votes could support or what an oracle could support. Theorem 2 moved the ceiling by only 8%, so it did not resolve this.

**What is new: Theorem 3, the agnostic ceiling** (Section 4.1; `code/agnostic.py`, `code/run_agnostic.py`, `results/agnostic_ccai.json`, `results/agnostic_summary.json`, Figure 4).
- *Statement.* We grant a valid procedure everything except the *assignment* of rates to competitors: s's own rate, the exposures, and the full distribution G of the competitors' rates. Its average power over random assignments (competitor rates iid from G) is then at most the NP power against a null mixture of a specific form. That mixture moves s to a level a. It lets a uniformly random set of exactly k competitors draw rates at or above a from G′_hi, and the rest from G′_lo. Every draw lies in the null, so the bound is valid. It is also capped by Theorem 1 averaged over the same randomization.
- *Computation.* The likelihood ratio is exact under independence. It is a product of per-statement binomial-mixture ratios times an elementary symmetric polynomial e_k, computed by dynamic programming. G′ is chosen by minimising the summed KL divergence from the alternative's per-statement vote distributions, subject to mass k/(M − 1) on [a, 1]. This is a convex problem. We then select over 6 single values of a and 15 two-point mixtures and re-estimate the minimiser on fresh draws.
- *Result on CCAI.* Table 3 and Figure 4 give the results.
  - The agnostic ceiling is **15.7** expected seats, against 20.0 for Theorem 1 averaged over the same randomized truth (19.9 at fixed truth). Seats with an 80% bound fall from 7 to **2**.
  - On the 15 seats with an averaged oracle bound of at least 0.5, the bound falls from 11.7 to 8.7 (median per-seat ratio 0.75). The top seat falls from 0.94 to 0.83, and the eighth from 0.86 to 0.60.
  - The mechanism is a "free" shift of the cutoff. Re-fitting the competitor distribution so that exactly 58 competitors sit 0.34–0.47 standard errors above the true cutoff costs at most 0.1 nats over all 274 competitors. CCAI's votes cannot tell a 58th-best rate of 0.887 from one of about 0.90.
  - Under the same randomized truth, the best exact test expects **0.38** correct certifications.
- *Why this is the relevant information state.* In Polis data nothing identifies which statement has which rate except that statement's own votes. A procedure that is not told the assignment is every procedure that can actually be run. Theorem 3 therefore converts "the oracle could expect 18" into a smaller number that applies to an informed but realistic procedure. It also identifies the mechanism of the gap. The bandit analogue is Carpentier & Locatelli's (2016) log K price of adaptation, which we now cite as the reviewer suggested.
- *What remains open.* Between the best exact test (0.38 expected seats under the same randomized truth) and 15.7 the achievable number is unknown. Theorem 3 is an upper bound under one family of null mixtures, so other mixtures may tighten it further. We state this in Section 8.

We also tested two other routes and report them here, because they failed and the reasons are informative. Neither is in the paper, since the paper reports only what supports its claims.
- *A Bayes-average envelope with the natural conditional prior.* We took Λ = the prior conditioned on s not being in the top k, under the exchangeable EB prior. The resulting NP bound was *looser* than the Theorem 1 average: the conditional prior is far from least favourable.
- *A "boundary" mixture.* We conditioned the prior on s being ranked exactly k + 1. This was also looser than the Theorem 1 average.

These were exploratory runs; we have not added them to the package and quote no numbers from them. Theorem 3's construction succeeds where these fail because it puts the null exactly on the boundary and re-fits the competitor distribution adversarially.

## 1. Major issues

**M1. An upper bound presented as achievable. Accepted; fixed throughout.**
- The section title is now "How many seats could any valid procedure certify?" (Section 6.3).
- The abstract says "No valid procedure can expect more than 18.1 certified seats … No valid procedure can reach 80% power on more than 4 seats (posterior interval 2–8)".
- Section 6.3 adds a paragraph headed "These are upper bounds, not achievable numbers".
- The Conclusion reads "no valid procedure could expect more than about 18 of 58".
- Recommendation 4 now reads "the upper bounds (Theorems 1–3), labelled as upper bounds: the most that any valid procedure could have certified at this exposure, not what the data support".

Theorem 3 also addresses the substance of M1, by giving a bound that applies to procedures without oracle knowledge.

**M2. "Rate-optimal in both regimes" overstates Proposition 3. Accepted.** The reviewer is right. In the isolated regime only z_{1−α} is shown to be necessary, so the seat test's exposure ratio to the lower bound grows with k. A new paragraph after the proof of Proposition 3, "What Proposition 3 does and does not show", states exactly what is necessary:
- the factor 2;
- a √(2 log r) crowding margin;
- log k only when r ≳ k statements crowd the cutoff.

It also says explicitly: "We therefore do not claim that the seat test is rate-optimal in k." The abstract and contributions use the same wording. Corollary 6 now calls 2.55 the width of the asymptotic *bracket*, not an optimality gap.

**M3. The designer-versus-noise claim. Accepted.** We dropped the SE-scaled baseline and the "40×" framing; the reviewer's circularity argument is correct. Section 6.7 now leads with the substantive point: 10 of the 15 stable-in statements are dropped by at least one design, and only 7 are kept by all 72 consensus designs. It keeps the homoscedastic comparison (4.0% against 1.6%) and reads it, as the reviewer suggests, as evidence that consensus designs reorder by a different criterion. It then explains why we do not use SE-scaled noise. Recommendation 6 is changed to match.

**M4. Review-process scaffolding and length. Accepted.**
- Every reference to rounds, reviewers, earlier versions, "New:" tags, "down from 5.1", "unchanged since round 1" and "as in round 3" is removed. The bootstrap-floor table now labels its rows by estimator, not by round.
- The exposure-capture audit and the pipeline-integrity audit (formerly Sections 6.7–6.8) are now Appendices B and C.
- The main text is organised as audit (Section 3), theory (Section 4), and results (Section 6). Section 6.3, on what any procedure could certify, now sits directly after Section 6.2, on what was certified.

## 2. Minor issues

- **m1 (γ_L in Proposition 5).** Fixed. γ_L = (α₁/|𝓛|)(L + 1)/k (Markov) and P(Bin(k, γ_L) ≥ L + 1) ≤ α₁/|𝓛| (binomial), with α₁ = α − α₂. The proof now carries F_L explicitly. The code was already correct.
- **m2 (half the m = 100 certifications false; paired uncertainty).** Done (`code/run_r5_extras.py`, `results/r5_extras.json`). Section 6.6 now reports the paired count-minus-seat difference over the same 10 draws:
  - +1.2 at m = 200 (95% CI 0.1 to 2.3);
  - +2.5 at m = 400 (1.2 to 3.8);
  - +1.8 at m = 800 (1.2 to 2.4);
  - −1.5 at m = 6,400 (−2.5 to −0.5).

  It also says that 1 of the binomial count test's 2 certifications at m = 100 was false, and that its advantage there is not meaningful.
- **m3 (τ-best).** Renamed throughout as "a valid 95% τ-best set derived from simultaneous rank intervals". We state that it is an upper bound on the smallest valid τ-best set, and that Mogstad et al.'s dedicated step-down construction would be smaller.
- **m4 (Theorem 2 reduction; coarser posterior grid).** "1.0–2.0 seats" (computed in `r5_extras.json`: 0.97 at m = 100, at most 1.96). Section 5 now states the coarser posterior grid and that it partly explains why the posterior median exceeds the EB value.
- **m5 (which calibration).** The abstract now says that the binomial calibration certifies more than the seat test at 200–800 votes, and that the Markov calibration, although valid under any dependence, certifies fewer.
- **m6 (AC-floored thinning is a different estimator).** Section 6.5 now says so: the adjustment shrinks towards 0.5, changes the ranking, and gives 19 rather than 15 stable-in statements on full CCAI. The table labels the rows by estimator.
- **m7 (non-adaptive exposure in Proposition 5).** Added to the statement, with a sentence after the proof saying that Polis routing is not covered.
- **m8 (citations).** Ingster & Suslina (2003) is cited alongside Donoho & Jin for Proposition 3(b). Carpentier & Locatelli (2016) is cited in Related Work as the bandit analogue of the oracle-versus-agnostic gap. Both were verified by web search: Lecture Notes in Statistics 169, Springer; COLT 2016, PMLR 49, 590–604, arXiv:1605.09004.
- **m9 (Guerrero).** Page range corrected to 135–178.
- **m10 (interval for the 80%-power count).** The abstract gives "4 seats (posterior interval 2–8)".
- **m11 ("not by the votes").** Section 7.1 now says "for the contested seats".
- **Proposition 3(a) variance approximation.** Marked as an approximation, first order in Δ, in the statement.

## 3. Points where we keep our position

- **Remaining length.** The reviewer suggested moving Sections 6.7–6.8 to an appendix, which we did. We kept the designer section (now 6.7) in the main text, shortened. It is the only place the paper measures the other channel of authorship, the convener, and FAccT readers will ask about it.
- **"Exclusion is easier than selection."** This is unchanged; the reviewer agreed that it follows.

## 4. Reproducibility

The new and changed scripts are:
- `code/agnostic.py`: Theorem 3 (G′ fit, exact e_k likelihood ratio, Monte Carlo NP power, mixtures over a);
- `code/run_agnostic.py`: PART=ccai, about 57 min on 4 cores; PART=plan is optional and not used in the paper;
- `code/make_figures_agnostic.py`: Figure 4 and `agnostic_summary.json`;
- `code/run_r5_extras.py`: paired planning statistics and the Theorem 2 reduction range.

Seeds are 5000 + rank (CCAI seats). `code/README.md` lists the run order. Every number added in this round is in `results/agnostic_ccai.json`, `results/agnostic_summary.json` or `results/r5_extras.json`. The test suite of the surrounding repository is unaffected: these scripts live under `research/papers/p040/code` and change no package code.
