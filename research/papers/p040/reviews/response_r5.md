# Response to Review Round 5

We thank the reviewer for a fifth rerun, for the partial Theorem 3 reproduction, and for diagnostics that went beyond the package. The cutoff-spread figure and the own-votes-only comparison both shaped this revision. The review's central point, M1, was that the bracket [0.38, 15.7] was still open by a factor of about 40 and that we had not tried the construction Theorem 3 points to. We agree, and the new work is aimed at exactly that.

## 0. Diagnosis and the new contribution

**Why round 5 was not a strong accept.** Four procedures certified 0 seats, and a ceiling of 15.7 sat above them. A reader could not tell whether the 40× gap reflected weak procedures or a loose ceiling. Without knowing that, the policy reading was ambiguous: "nothing is certified, but up to 16 might be". The procedures we had all certified a seat by beating competitors *one at a time*, through per-competitor Clopper–Pearson bounds or pairwise t-statistics. Theorem 3 showed that the cutoff could in principle be pinned jointly. What an expert did not know, and what matters for the authorship claim, is whether pooling across competitors changes the answer on real data, and where the remaining gap actually sits.

**What is new.**

1. **A pooled (joint-cutoff) seat test, Proposition 6** (`code/cutoff_test.py`). It certifies s iff l_s > U_cut. Here l_s is the exact lower confidence bound for p_s at level 0.04. U_cut is a *joint* 99% upper confidence bound for the k-th best competitor rate, obtained by inverting a partial-conjunction test (Benjamini & Heller, 2008) over all competitors.
   - Under "at least k competitors have p_j ≥ c", the count of competitors whose binomial PIT at c exceeds u is stochastically at least Bin(k, 1 − u). An intersection–union argument over c avoids any multiplicity over cutoffs. Monotone cells make the computation exact over the continuum.
   - The count test of round 5 is the special case of small u: each counted competitor must be individually unlikely. Moderate u is what pools.
   - The settings (𝒰 = {0.05, 0.2, 0.5}, a_cut = 0.01) were chosen on the 17 openData conversations only, never on CCAI (`results/cutoff_tune.json`). In that simulation the frozen test certified 94.7 true seats per replicate, against 92.1 for the binomial count test, with 0.05 false certifications per replicate for both.
   - *Size* (`cutoff_size.csv`, `cutoff_dependence.csv`). The per-tied false rate is at most 0.0135 at k + 1-tied least-favourable configurations, and at most 0.0116 under a CCAI-scale participant random effect with SD up to 2. As with every per-seat test, the any-false rate is high (up to 55%).

2. **The first certified seat in CCAI.** The frozen pooled test certifies one seat, "The AI should not be dangerous/hateful" (122/125 agree). Its l_s is 0.9365 and U_cut is 0.9340. The decision is the same with 10,000 and 20,000 cells.
   - We say plainly that this is narrow: the margin is 0.0025.
   - It holds under 9 of the 21 settings in the tuning grid (every pooling setting at a_cut ≤ 0.01, and u = 0.2 at every a_cut). It holds under none that eliminates competitors individually (u ≤ 0.1).
   - No other statement is certified under any setting.
   - We disclose in Section 6.2 and in the Limitations that we had looked at variants of the test on CCAI during development, before freezing the settings on openData.

3. **Under Theorem 3's randomized truth the pooled test expects 0.97 correct certifications**, against 0.38 for the binomial count test (`results/cutoff_alt.json`; same Π_alt design, 300 draws per seat). On real openData it certifies 90 seats in total, against 85 for the binomial count test (`cutoff_opendata.csv`). In the planning simulation it is ahead by +0.7 to +1.3 seats at m = 100–800 (paired, same draws as the count test).

4. **Corollary 7: where the remaining gap sits** (`code/run_r6_bounds.py`, `results/r6_factorised.json`, Figure 4).
   - *(a)* Apply Theorem 3 with m_s = 0. Then for any valid upper confidence bound U for the cutoff, P_{Π_alt}(U < c) ≤ β_cut(c). For CCAI's top seat at level 0.01, β_cut(c) is 0.11 at the cutoff + 0.5σ, 0.23 at +0.75σ, 0.62 at +1σ and 0.985 at +1.25σ.
   - *(b)* Integrating this against the UMP power of s's own test gives a ceiling for every *comparison procedure*, one that certifies iff l_s > U. Both exact tests are comparison procedures.
   - On the 15 strongest seats the comparison ceiling is **5.6** expected seats, maximised over five α-splits. Theorem 3 gives 8.7 and the averaged oracle 11.7 on the same seats. The pooled test achieves 0.87.
   - *Consequence.* At most about 3 of Theorem 3's seats could need a procedure that couples s's evidence with the competitors'. The larger gap, from 0.87 to 5.6, is inside the comparison class. It reduces to one quantity: how tightly the k-th best of 274 binomial rates can be bounded. Our U_cut sits a median 1.46σ above the cutoff (10–90%: 1.28σ–1.64σ). Corollary 7(a) rules out a bound usually within 0.5σ, but not one about half a standard error tighter than ours.

This does not close the bracket, and the paper does not claim it does. It does turn "0 against 15.7, unexplained" into four findings:
- one certified seat;
- 0.97 expected under the randomized truth;
- a 5.6 ceiling for the natural class of procedures;
- a named, one-dimensional open problem.

## 1. Major issues

**M1. The bracket is open and the construction Theorem 3 points to was not tried. Accepted; done.** This is Proposition 6 (the joint bound on the k-th order statistic that the reviewer proposed, built from Σ_j 1{U_j(c) ≥ u}), together with Corollary 7 and the results above. Of the reviewer's two outcomes, "3–5 seats" did not happen: the test expects 0.97 under the randomized truth and certifies 1 on the real votes. "Provably cannot" holds only partially: comparison procedures provably cannot exceed 5.6 on the strongest seats. We report which of the two happened and by how much.

**M2. Three overreaches about Theorem 3. Accepted; all fixed.**
- *"On average over random assignments."* Every statement of Theorem 3's number now carries this qualifier: the abstract, Section 4.1 ("An average, not a bound at CCAI's configuration"), Section 6.3, Section 7.1 and the Conclusion.
- *"Expected seats" is a sum of per-seat averages under different priors.* Section 4.1 now says this explicitly, and Table 3's caption reads "Every entry is a sum over seats of per-seat averages."
- *"At most 0.1 nats."* The reviewer was right that this was a surrogate. We computed the actual divergence KL(P_{Π_alt} ‖ P_Λ) on X_{−s} under the selected exactly-k mixture, by Monte Carlo with the exact likelihood (`r6_ablation.json`, 4,000 draws per seat). It is **0.28–1.08 nats** (median 0.40) on the 15 top-ranked seats, larger than the surrogate. The claim is withdrawn. The paper now reports the exact value and says the competitors' votes are "informative against the shifted cutoff, though not decisive".

**M3. Robustness treatment for Theorem 3. Mostly done; one item not done, and said so.**
- *Spread of the cutoff under Π_alt.* We confirm the reviewer's figure: SD 0.13σ, 90% range −0.23σ to +0.23σ, and P(≥ q + 0.4σ) = 0.004 (20,000 draws). This is now in Section 6.3.
- *Mechanism ablation.* For the top 15 seats we computed the most powerful test of the seat's own votes against Theorem 3's selected null levels, ignoring competitors. Its power sums to 7.1, against 8.7 for Theorem 3 and 11.6 for the averaged oracle. So about four-fifths of the agnostic power is own evidence against a raised level, and the competitors add the rest. This agrees with the reviewer's own 0.76 / 0.83 / 0.95 for seat 0 (ours: 0.73 / 0.82 / 0.94). The causal wording ("is what costs …") is gone.
- *Smoothed G.* For EB ranks 0–7 we re-ran Theorem 3 with a beta law matched to G's mean and variance, discretised at 274 quantiles (`r6_thm3_smoothed.json`). The bounds move because the beta law's thinner upper tail raises the 58th-best rate from 0.887 to 0.899. The ratio of agnostic to averaged-oracle bound is 0.73, against 0.80 under the empirical G, so the agnostic loss is not an artefact of G's atoms.
- *Posterior draws.* **Not done.** A posterior analysis of Theorem 3 comparable to Theorem 2's would take several CPU-days (about 5 minutes per seat and draw; 20 draws × 58 seats is about 100 CPU-hours). The Limitations say so, and present the smoothed-G check as our only sensitivity analysis of G.
- *Single versus pair.* We did not record per-candidate powers in the round-5 run, so we cannot report the gain of the best pair over the best single level. The paper says this and gives the count (35 of 58 seats select a pair).

## 2. Minor issues

- **m1 ("(new)").** Removed.
- **m2 (causal "free shift … costs").** Replaced by the ablation and the exact KL (M3).
- **m3 ("multiplicity plays no role").** Removed. The mechanism text no longer makes this claim.
- **m4 (raw 17.9 against capped 15.7).** Table 3 now shows both rows. Its caption explains that below about rank 28 the cap binds.
- **m5 (raw against EB rate of the top statement).** Section 6.2 now gives both: "raw rate 0.976; EB rate 0.962".
- **m6 (draw counts).** Section 5 now says that `run_agnostic.py` uses 2,000/10,000 draws and that the `agnostic_seat` defaults of 3,000/12,000 are not used. `code/README.md` says the same.
- **m7 (Monte Carlo SE of the sum).** Added: about 0.04 for a 58-seat sum, and at most 0.03 per seat for achieved powers based on 300 draws.
- **m8 (MES attribution).** Peters, Pierczyński & Skowron (NeurIPS 2021, 12726–12737, arXiv:2008.13276) is added and verified.
- **m9 (length).** Sections 6.5 and 6.6 are condensed, mainly the cross-process paragraph and the routing prose. The routing table is kept because it supports prediction P3. The new material makes the paper about the same length, which we regret. We cut the round-5 per-seat figure from the main text and kept the file.

## 3. Points where we keep our position

- **The bracket is not closed, and we do not say it is.** The reviewer asked for "a feasible procedure that exploits joint estimation of the cutoff, or a proof that none can". We provide the first, and a partial version of the second for the class of comparison procedures. A non-comparison procedure (for example, a valid test whose rejection region couples x_s with the competitors' votes) could in principle gain up to about 3 more seats on the strongest seats. We have not found one.
- **The certification is reported although it is narrow.** We considered reporting the pooled test only under the randomized truth and leaving the real-data decision out, because the margin is small. We report it because the test's settings were frozen on independent data. We also give the full sensitivity grid, so a reader can judge the result's fragility.

## 4. References added and verified

- Benjamini, Y., & Heller, R. (2008). Screening for partial conjunction hypotheses. *Biometrics* 64(4), 1215–1222, doi 10.1111/j.1541-0420.2007.00984.x. Verified by web search (RePEc/IDEAS listing of vol. 64(4), pp. 1215–1222).
- Peters, D., Pierczyński, G., & Skowron, P. (2021). Proportional participatory budgeting with additive utilities. *NeurIPS 34*, 12726–12737. Verified on the NeurIPS proceedings page and arXiv:2008.13276.

## 5. Reproducibility

The new scripts are `cutoff_test.py`, `run_cutoff.py` (PART = tune / ccai / alt), `run_r6_bounds.py` (PART = fact / ablation / thm3) and `make_figures_r6.py`. The new outputs are `cutoff_tune.json`, `cutoff_ccai.json`, `cutoff_opendata.csv`, `cutoff_planning.csv`, `cutoff_size.csv`, `cutoff_dependence.csv`, `cutoff_alt.json`, `r6_factorised.json`, `r6_ablation.json`, `r6_thm3_smoothed.json`, `r6_summary.json` and `fig_r6_bracket.png`. `code/README.md` gives the run order and seeds.

The planning comparison reuses the RNG stream of `run_count_test.py`, so the count-test column reproduces the round-5 values exactly (0.2 / 1.8 / 7.1 / 14.4 / 22.6 / 28.8 / 33.4). No earlier output file was modified. The repository's test suite is unaffected: all new code lives under `research/papers/p040/code`.
