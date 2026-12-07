# Review (Round 5): "The Public Writes a Shortlist: What Public Votes Can and Cannot Certify in AI Constitutions"

Reviewer role: independent area-chair-level reviewer. Target venue: FAccT 2027. I did not write this paper. I read the round-1 to round-4 reviews and all four author responses so I could check that earlier issues are resolved. The judgement below is my own and is not anchored to earlier scores.

## 1. Summary

The paper treats each seat of a k-statement public-input constitution as the claim "statement s is in the top k". It asks three questions: which seats the votes certify, how many any valid procedure could certify, and what governs that number. The empirical case is CCAI (1,002 participants, 275 statements, 58 seats), with 17 openData Polis conversations as the comparison set.

New in this round:
- **Theorem 3, the "agnostic ceiling".** It is an average-power bound over a randomized truth Π_alt. Under Π_alt, s is held at its own rate, and every competitor's rate is drawn iid from the empirical distribution G of the other rates. The null mixture moves s to a level a and lets a random set of exactly k competitors draw from a re-fitted G′_hi supported on [a, 1]. The likelihood ratio is exact through e_k.
- **CCAI results.** On CCAI the bound gives 15.7 expected seats, against 20.0 for Theorem 1 averaged over the same Π_alt. Seats with an 80% bound fall from 7 to 2. The best exact test expects 0.38 under the same Π_alt.
- **A mechanism claim.** The authors argue that the loss comes from a "free shift" of the cutoff of about 0.4 SE.
- **Text fixes.** All round-4 text fixes were made: upper bounds are no longer called achievable, the rate-optimality claim is withdrawn, the SE-scaled noise baseline is dropped, the review scaffolding is gone, and two secondary audits have moved to appendices.

## 2. Verification performed

**Environment.** I copied `code/` and `results/` to a scratch directory, symlinked the shipped `data/`, and set `OMP_NUM_THREADS=1`. Versions: numpy 2.5.3, scipy 1.18.1. The machine was loaded at about 6 on 4 cores.

**Reran and compared.**

- **`run_r5_extras.py`.** `r5_extras.json` is **byte-identical**.
  - Paired count-minus-seat differences: +1.2 at m = 200 (CI 0.09 to 2.31, 6/10 replicates), +2.5 at m = 400 (1.23 to 3.77, 8/10), +1.8 at m = 800 (1.24 to 2.36, 10/10), and −1.5 at m = 6,400 (−2.53 to −0.47).
  - At m = 100, 1 of 2 binomial count-test certifications was false.
  - The Theorem 2 reduction ranges from 0.97 to 1.96.
  - All of these match Section 6.6.
- **`make_figures_agnostic.py`.** `agnostic_summary.json` is **byte-identical**.
  - 15.673 expected seats; power-80 = 2 and power-50 = 11. The Theorem 1 average gives 7 / 15.
  - Free shift on the top seats: 0.341–0.473 SE. The selected-mixture shift has median 0.554 SE.
  - Top-15 sums: 11.72 → 8.67, with median ratio 0.747.
  - Count binomial: 0.383 expected, 0.093 maximum per seat. The Markov count test gives 0.
  - All of these match Table 3 and the text of Section 6.3.
- **`run_agnostic.py` (Theorem 3), partial rerun.** I reran the seats at EB ranks 0, 7, 14 and 30 with the shipped seeds (5000 + rank) and the shipped draw counts (2,000 / 10,000 / 300), and compared them with `agnostic_ccai.json`. All four reproduce exactly (Section 13). The full 58-seat run takes about an hour on 4 idle cores, and I did not repeat it.
- **Spot checks against `agnostic_ccai.json`.**
  - Top seat: rate 0.962, 125 viewers, Theorem 1 averaged 0.944, agnostic 0.825. The paper says "0.94 to 0.83", which matches.
  - Eighth seat: 0.940, 209 viewers, 0.863 → 0.604. The paper says "0.86 to 0.60", which matches.
  - Below rank about 28, the raw mixture bound is about 0.17–0.21 and Theorem 1 averaged is 0.03–0.24. This matches "Below the cutoff the agnostic bound is loose".
  - The raw sum of Theorem 3 bounds, without the Theorem 1 cap, is 17.9. The 15.7 is the sum of per-seat minima, as the theorem states. That is fine, but see m4.
- **Carried-over numbers.** Every round-1 to round-4 output file has a timestamp no later than the round-4 reproduction, and the round-4 reviewer reproduced them byte-for-byte. I checked the quoted numbers against those files: Table 1, Table 2, the Section 6.3a table, the openData totals 40/35/72/85, the routing ratios (8.0/3.0 = 2.7, 11.6/5.6 = 2.1, 20.5/11.9 = 1.7, 23.5/15.2 = 1.5), the κ₀ correlations and the thinning slopes. They match.

**My own diagnostics for Theorem 3** (scratch scripts, not part of the package).
1. **Is the "free shift" just the randomness of Π_alt's own cutoff?** Under Π_alt (274 iid draws with replacement from G), the 58th-best competitor rate has SD 0.0047. That is **0.13 SE**, with a 90% range of −0.23 to +0.18 SE, and P(q_d ≥ q + 0.4 SE) = 0.004. So the 0.34–0.55 SE shift the null mixture exploits is **not** mainly the latent randomness of the randomized truth. This partly answers a concern I had going in. The iid-with-replacement choice still inflates the latent count variance, which is Bin(274, τ) rather than fixed. The direction of the effect on the bound is unknown, and the authors flag this in the Limitations.
2. **Does the mechanism hold?** For the top 15 seats I computed the UMP power of Bin(m_s, a) against p_s at the selected a, ignoring the competitors entirely. Theorem 3's bound lies between this "own-votes-only against a" power and Theorem 1. For example, at seat 0 the values are 0.76 (own votes at the mean selected a), 0.83 (Theorem 3) and 0.95 (Theorem 1); at seat 7 they are 0.46, 0.60 and 0.86. This qualitatively supports the claim that the agnostic procedure is left with s's own evidence against a raised cutoff. The paper states the mechanism without such an ablation, and should include one.

**No unbacked or mismatched number was found.**

## 3. Are the round-4 issues resolved?

| Round-4 item | Status |
|---|---|
| M1: upper bound presented as achievable | **Resolved.** The section title is now "How many seats could any valid procedure certify?", Section 6.3 has a paragraph headed "These are upper bounds, not achievable numbers", and the abstract, conclusion and Recommendation 4 are corrected. |
| M2: "rate-optimal in both regimes" | **Resolved.** A new paragraph, "What Proposition 3 does and does not show", says: "We therefore do not claim that the seat test is rate-optimal in k." The abstract wording is exact. |
| M3: SE-scaled noise baseline circular | **Resolved.** The baseline is dropped and the reason given. The homoscedastic comparison is now read correctly. |
| M4: review scaffolding and length | **Resolved.** I found no references to rounds or reviewers. Exposure capture and pipeline integrity are now in appendices. The abstract still labels Theorem 3 as "*Agnostic ceiling (new)*". "New" relative to what? Remove it (m1). |
| m1 (γ_L) | **Fixed**, and I checked it against `count_test.py`. |
| m2 (m = 100 false certification; paired CIs) | **Fixed**, and reproduced. |
| m3 (τ-best naming) | **Fixed.** |
| m4 (1.0–2.0; coarser posterior grid) | **Fixed.** |
| m5 (which calibration) | **Fixed.** |
| m6 (AC floor is a shrinkage estimator) | **Fixed.** |
| m7 (non-adaptive exposure in Proposition 5) | **Fixed.** |
| m8 (Ingster; Carpentier & Locatelli) | **Fixed.** |
| m9 (Guerrero pages) | **Fixed.** |
| m10 (interval for the 80%-power count) | **Fixed.** |
| m11 ("for the contested seats") | **Fixed.** |
| Proposition 3(a) variance approximation | **Marked.** |

Every round-4 item is resolved.

## 4. Reference spot-check (web search)

I prioritised references added in round 5.

| Reference | Result |
|---|---|
| Carpentier & Locatelli (2016), COLT, PMLR 49:590–604, arXiv:1605.09004 (new) | **Verified** (PMLR and arXiv). The paper shows a log K price in fixed-budget BAI for not knowing the complexity H. The paper's description ("unavoidable log K factor for not knowing the problem's complexity") is accurate. Calling it the "bandit analogue" of the oracle-versus-agnostic gap is a reasonable analogy. |
| Ingster & Suslina (2003), *Nonparametric Goodness-of-Fit Testing Under Gaussian Models*, LNS 169, Springer (new) | **Verified.** Some catalogues list 2002 as the first printing; 2003 is the standard citation year. Minimax testing under Gaussian models, appropriate for the detection boundary. |
| Chen, Lin, King, Lyu & Chen (2014), NIPS 27, 379–387 | **Verified** (NeurIPS listing, MSR page, mlanthology): authors, venue and pages. |
| Mogstad, Romano, Shaikh & Wilhelm (2024), *RES* 91(1), 476–518, doi 10.1093/restud/rdad006 | **Verified.** Marginal, simultaneous and τ-best sets, as described. |
| Peters & Skowron (2020), EC '20, 793–794, arXiv:1911.11747 | **Verified.** This is a 2-page extended abstract in the EC proceedings; citing the arXiv full version is appropriate. Note that the Method of Equal Shares is usually attributed to Peters & Skowron (2020) *and* Peters, Pierczyński & Skowron (NeurIPS 2021). Acceptable as is. |
| Simonsohn, Simmons & Nelson (2020), *Nat. Hum. Behav.* 4, 1208–1214 | **Verified.** |
| Earlier rounds verified Gelauff (2026, arXiv:2608.28368), Blair et al. (EC '26), De et al. (WWW '26), Bazylik et al. (2025), Lehmann & Romano (2005), Gupta (1965), Bechhofer (1954), Kaufmann et al. (2016), Anthropic (2026), and others. | Not re-searched this round. Their bibliographic entries are unchanged. |

**No nonexistent or misdescribed reference was found.**

## 5. Novelty and prior work

- **The audit framing is new.** I searched again for statistical certification or rank inference on Polis or CCAI rankings and found none. The closest work is generic rank-uncertainty and top-K certification for LLM leaderboards (for example, recent arXiv work on rank confidence sets under sparse pairwise comparisons). It is not about public-input processes and does not undercut the contribution. A one-line mention would be harmless.
- **Theorem 3 is a careful application of a known technique.** It applies the least-favourable / Bayes-mixture argument to an exchangeable prior, so in the language of Lehmann–Romano it is a Bayes-average NP bound. The ingredients that make it computable are new as an *instance*:
  - the exactly-k null with a re-fitted G′;
  - the e_k likelihood ratio;
  - the KL-surrogate fit.
- **The contribution's ceiling has moved, but only a little.** Round 4 noted that the paper's value lies in the empirical bracket, not in new methodology. Theorem 3 narrows the bracket from about 18–20 to 15.7. The decisive gap, from **0.38 to 15.7, a factor of about 40**, is untouched. The authors say so plainly, which I credit. But it means the theoretical programme has still not answered the question a reader most wants answered: could CCAI's votes have supported something like 10 seats under a better procedure, or essentially none?
- **The obvious next construction is not attempted.** The mechanism Theorem 3 exposes points to where feasible power must come from: the cutoff can be estimated across competitors to about 0.4 SE. The count test pays per-competitor Clopper–Pearson widths at m ≈ 81, about 1 SE or more each, so it cannot exploit this. A procedure that builds a *joint* upper confidence bound on the k-th order statistic of the competitor rates, aggregating across all 274 competitors, is the natural candidate. Examples are partial-identification or deconvolution bands on G, or a test of H: #{p_j ≥ c} ≥ k built from Σ_j 1{x_j ≥ t_j}. If such a procedure moved 0.38 to even 3–5, the paper's message would change materially. If it provably cannot, the bracket would close. This is the single most valuable addition available.

## 6. Proof check (line by line)

**Theorems 1 and 2, Propositions 3–5, Corollary 6, Proposition 7, Appendix A.** I re-read each against the round-4 checks. All are unchanged except for the corrections listed above, and all remain correct.

I re-derived the Proposition 3(b) case split.
- Case 1: e^{μ²}Φ(t − 2μ)/r ≤ e^{(t+1)²/4}/r, and with t² = 2 log r this equals r^{−1/2}e^{(2t+1)/4}.
- Case 2: μ² − (2μ − t)²/2 = log r − (t − μ)², using t² = 2 log r.

Both are correct.

**Theorem 3.** The statement and the proof are correct.
- *Support in the null.* Every draw from Λ(a, G′) has exactly k competitors drawn from G′_hi ⊂ [a, 1], so at least k others have rate ≥ a = p′_s. Under the ties convention s ∉ T_k. Mixtures over i stay in N_s.
- *Validity transfer.* φ(X) = P(s ∈ C | X) satisfies E_{P_Λ}φ = ∫P_{p′}(s ∈ C)dΛ ≤ α. Average power over Π_alt equals E_{P_{Π_alt}}φ, because P_{Π_alt} is the marginal law of X. NP then bounds this by β_s(Π_alt, Λ). Taking the minimum with E π*_s is valid term by term.
- *Likelihood ratio.* Write h_j = Q^hi_j/Q^lo_j. The null density of X_{−s} is C(n,k)⁻¹ Σ_{|H|=k} Π_{j∈H}Q^hi_j Π_{j∉H}Q^lo_j = Π_j Q^lo_j · e_k(h)/C(n,k). Divided by Π_j Q_j, this gives the displayed expression.
- *Code.*
  - `np_power_agnostic`: the null sampler draws exactly k positions via a random permutation; the alternative draws competitors iid from G; the statistic matches the displayed log-LR; rejection is for small null/alternative ratios with randomization at ties.
  - `fit_gprime`: the softmax parametrisation keeps mass exactly τ on [a, 1].
  - `wl`: correctly recovers G′_lo.
  - Selection and re-estimation are on fresh draws.
  - I found no bug.

**Interpretive issues with Theorem 3** (these are not errors in the proof):
1. **It is an average over a randomized truth, not a bound at CCAI's configuration.** For any fixed valid procedure, the bound limits its *average* power over random assignments drawn iid with replacement. A procedure could exceed it at the actual assignment. In places the text says this correctly ("on average over assignments"). Elsewhere it drops the qualifier: Section 7.1 says "no valid procedure could expect to certify more than 15.7 seats", and the Conclusion says "a procedure not told the assignment of rates no more than 15.7". Every occurrence should carry "on average over random assignments of CCAI's rates".
2. **"Expected seats" sums per-seat averages taken under different priors.** Each seat's Π_alt pins *that* seat's rate and exposure and randomizes the other 274. The sum of the 58 averages is therefore not an expected count under any single joint law. It is a sum of per-seat average bounds. The comparison with "Theorem 1 averaged" and with the count test is apples-to-apples seat by seat, but "15.7 expected seats" should be described as such.
3. **"At most 0.1 nats in total" is a surrogate.** The abstract says the other 274 statements' votes "carry almost no information (at most 0.1 nats in total) against a 58th-best rate about 0.4 SE higher". The 0.1 nats is Σ_j KL(Q_j ‖ Q′_j): the KL between the iid-from-G product law and an iid-from-G′ product law. It is **not** the divergence between the alternative and the actual exactly-k null that Theorem 3 uses. The iid-G′ law is not in N_s, because its hi-count is Bin(274, τ). The KL to the exactly-k null is different and could be larger. The NP powers are computed with the exact likelihood, so the *bound* is unaffected. But the "information" claim in the abstract is stated as a fact about the data when it is a fact about a surrogate. Either compute the actual KL (or the Hellinger affinity) between P_{Π_alt} restricted to X_{−s} and the exactly-k null, which Monte Carlo can do with the code at hand, or reword the claim.

## 7. Statistics: uncertainty, baselines, ablations

**Strengths.**
- Six valid procedures, including two exact ones and one that is robust to dependence.
- Per-tied and any-false size studies.
- Posterior intervals on the Theorem 1 and 2 ceilings.
- Paired planning CIs, which are now in the paper.
- Theorem 3 is compared with Theorem 1 and with the count test under the **same** randomized truth, which is the right design.
- Monte Carlo error is controlled by select-then-refit.

**Weaknesses.**
- **Theorem 3 has no uncertainty over the truth.** Theorems 1 and 2 get posterior intervals; Theorem 3 is evaluated only at the EB rates. Even 5–10 posterior draws on the top 15 seats would show whether "15.7" and "2 seats at 80%" are stable. The EB-versus-posterior gap for Theorem 2 (18.1 against a median of 18.8) suggests the number could move by about a seat.
- **No sensitivity to the design of Π_alt.** The iid-with-replacement assumption is acknowledged but not probed. A cheap check is a smoothed G, such as a kernel or beta fit, with the same mean and spread, which would show the bound is not an artefact of G's atoms. Another is to report my 0.13 SE figure for the spread of the cutoff under Π_alt, which helps the paper's own argument.
- **No ablation for the mechanism.** The "free shift" mechanism needs the own-votes-only-against-a comparison described in Section 2, or a variant of Λ with the competitor component removed.
- **The a-grid is coarse.** The six-point grid runs only to t = 0.5, and the minimiser is often a two-point mixture (35 of 58 seats). A finer grid or more mixture components could lower the bound further. This is said in Section 8, but the paper could report how much the bound changed from the single-a best to the best pair. That is a free diagnostic of convergence.

## 8. Major issues

**M1. The central bracket is still open by a factor of about 40, and the paper does not attempt the construction its own Theorem 3 points to.**
- This round answered the round-4 call to "attain or tighten the finite-m bound" by tightening it from about 20 to 15.7, roughly 20%. The achievable count at CCAI's exposure is still anywhere in [0.38, 15.7].
- Theorem 3's mechanism implies that the cutoff is jointly estimable to about 0.4 SE. Yet the only feasible tests use per-competitor intervals.
- A valid procedure that bounds the k-th order statistic of competitor rates *jointly* is the natural next step (Section 5). It would either raise the achievable count or support a much stronger negative claim. Without it, the policy-relevant reading remains unclear. "No procedure we know certifies anything, and nothing can do better than about 16" invites two incompatible conclusions about CCAI's data.
- This is not fatal: the headline "0 certified by six valid procedures" stands, and the paper is honest. But it is what separates a solid FAccT paper from a strong one.

**M2. The claims about Theorem 3 overreach in three places** (Section 6, interpretive issues 1–3):
- the missing "on average over random assignments" qualifier in Section 7.1 and the Conclusion;
- "expected seats" for a sum of per-seat averages taken under different priors;
- the "at most 0.1 nats" information claim in the abstract, which is a surrogate KL to a law outside the null.

All three are fixable in text. The third also needs a short computation or a rewording.

**M3. Theorem 3 needs the robustness treatment the other ceilings received.** At minimum:
- posterior draws for the top seats;
- a smoothed-G sensitivity check;
- the mechanism ablation;
- the spread of the cutoff under Π_alt, reported so readers can see that the free shift is not the prior's own randomness.

## 9. Minor issues

- m1. Abstract: remove "(new)" from "*Agnostic ceiling (new)*". It is review-process residue.
- m2. Abstract, last CCAI bullet: "That free shift … is what costs the agnostic procedure about a quarter of its power on the top seats". This is a causal attribution without an ablation. Soften it, or add the ablation (M3).
- m3. Section 6.3, "Multiplicity across 274 competitors plays no role in this bound". The null *is* a mixture over all C(274, 58) subsets H; what is shown is that the price is small. Rephrase as "the multiplicity of the mixture costs little".
- m4. Table 3 should show both the raw mixture sum (17.9) and the capped sum (15.7), so readers can see how much of the agnostic ceiling comes from Theorem 1's cap below the cutoff.
- m5. Section 6.3: "the highest-rated statement (0.976, 125 viewers)" in Section 6.2 uses the raw rate, while Table 3 and the text use the EB rate (0.962) for the same statement. Say which is which.
- m6. Section 5 gives Theorem 3's draw counts, but `run_agnostic.py` passes N_sel = 2,000 and N_eval = 10,000 while `agnostic_seat`'s defaults are 3,000 and 12,000. This is consistent, but the README should state the values used.
- m7. Limitations: "standard errors of about 0.005 per seat" should also give the Monte Carlo SE of the 58-seat sum, about 0.04.
- m8. Peters & Skowron (2020) is an extended abstract. Consider adding Peters, Pierczyński & Skowron (NeurIPS 2021) for MES.
- m9. The paper is still long, at roughly 80 KB of markdown. For a FAccT full paper, Section 6.5's cross-process association paragraph and the Section 6.6 routing table could be condensed further.

## 10. Strengths

1. **The question and the object fit the venue.** The paper asks the right question for FAccT and answers it with the right object: per-seat certification of a deployed constitution, with an explicit estimand and an argued normative scope (Section 7.1, now well done).
2. **A very robust negative empirical headline.**
3. **A layered set of correct upper bounds.** There is now a layered and correct set of upper bounds (oracle, least-favourable mixture, agnostic), each computable at the deployed process. The new one is implemented exactly and without bugs I could find.
4. **Exemplary honesty.** The open gap is stated in the abstract.
5. **Reproducibility remains exceptional.** Every regenerated output I compared is byte-identical.

## 11. Does the conclusion follow?

**Follows:**
- 0 certified seats under any valid procedure the authors can run;
- no valid procedure can expect more than about 18 at fixed truth;
- an average-case agnostic ceiling of 15.7 under random assignments;
- exclusion is easier than selection;
- exposure governs the contested band within processes;
- the realized-electorate MAR top 58 differs from av|seen in about 9 seats;
- "the public writes a shortlist", on the representative-authorship reading.

**Over-reaches (text only):**
- the unqualified "no procedure not told the assignment could expect more than 15.7" (M2);
- the "at most 0.1 nats" information claim (M2);
- the causal "free shift … is what costs" (m2).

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

**Decision: minor revision (accept at 7).**
- Every round-4 issue is resolved.
- The new theorem is correct and correctly implemented.
- Every number I checked is backed by the shipped outputs or by my rerun.

**Why not 8.**
- Theorem 3 tightens the ceiling by about 20%, but leaves the decisive gap (0.38 against 15.7) as open as before.
- The theorem is a careful instance of a standard technique.
- The paper overstates what the agnostic bound and its surrogate KL say about CCAI's data.

A feasible procedure that exploits joint estimation of the cutoff, or a proof that none can, would close the bracket and justify a higher score.

## 13. Rerun addendum (Theorem 3, seats 0, 7, 14, 30)

I reran `seat_job` from `run_agnostic.py` for the seats at EB ranks 0, 7, 14 and 30, with the shipped seeds and draw counts. Each seat took about 320 s on the loaded machine. **Every field matched `agnostic_ccai.json` exactly.** The fields compared were the agnostic bound, the selected mixture components, Theorem 1 at fixed truth, Theorem 1 averaged, count-binomial correct, count-Markov, q, p and m. The values were:

| EB rank | Theorem 3 bound | Theorem 1 averaged | count test, binomial |
|---|---|---|---|
| 0 | 0.8246 | 0.9442 | 0.0933 |
| 7 | 0.6036 | 0.8627 | 0.0133 |
| 14 | 0.4218 | 0.7014 | 0 |
| 30 | 0.1833 | 0.1310 | 0 |

Rank 30 confirms that the uncapped mixture bound exceeds Theorem 1 below the cutoff, as the paper states. The remaining 54 seats come from the same deterministic, seeded code, and I accept them on that basis.
