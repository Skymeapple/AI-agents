# Response to Review Round 2

We thank the reviewer for a second complete rerun and for four analyses that changed how parts of the paper should read: the zero-variance artefact, the drop-both regression, the missing baseline for the 89% figure, and the missing estimand. Each was correct. All have been addressed with new code and outputs. The paper has been rewritten rather than patched, under a sharper title: "The Public Writes a Shortlist: Sharp Limits on What Public Votes Can Certify in AI Constitutions".

## 0. Diagnosis and the new contribution

**Why round 2 was not a strong accept.** Its theory was a textbook Le Cam/Hoeffding pair. The two bounds were 25× apart at CCAI scale, so it could not say whether "0 certified" reflected the votes or the procedure (M4). Its normative bridge assumed a superpopulation estimand without saying so (M5). And two of its three empirical headlines did not survive the reviewer's checks (M2, M3).

**What is new in round 3.** Code and outputs are listed with each item.

1. **Theorem 1: an exact oracle ceiling.** The Le Cam bound is replaced by a Neyman–Pearson argument. No per-statement-valid procedure can certify seat s with more power than the UMP binomial test of q_s against p_s with m_s votes. Summed over seats, this bounds the expected number of certifiable seats. On CCAI the ceiling is **19.9 of 58** (posterior 90% interval 17.1–23.7). Only 8 seats (posterior 4–11) have even 80% oracle power. Sources: `certify.np_ceiling`, `results/certify_ccai.json`.
2. **Proposition 2: a valid, more powerful seat test** (intersection–union; Berger, 1982). Certify s in if the k-th smallest studentized difference exceeds z_{1−α/k}. "In" claims pay multiplicity k, "out" claims pay M − k. Sources: `certify.seat_test`; size check `code/validate_seat_test.py` → `results/seat_test_size.csv`.
3. **Corollary 3.** The ceiling and the seat test bracket the votes per statement that certification needs within a factor of ≈5.1 asymptotically, at k = 58. Round 2's bounds were ≈25 apart.
4. **A realized-electorate estimand** (`code/run_estimand.py`). Conditioning on the 1,002 participants and imputing the unseen votes leaves 106–107 statements contested and only 15–17 determined.
5. **A within-process test of exposure versus headcount** (`code/run_thinning.py`). Across 18 processes, thinning by votes or by participants gives a slope on log m of −0.39 (clustered t = −8.3), negative in 18 of 18 processes. Headcount at fixed m does not help (+0.06).
6. **An empirical regularity.** Bootstrap stable-in counts track the oracle ceiling within about 3 seats across two decades of m. So stability estimates what an oracle could certify, not what can be certified.

Together these answer the question a reader would have asked of round 2: is "no seat certified" a fact about the votes or about the method? Both, and we can now say how much of each. Any procedure we can run certifies 0. An oracle could expect about 20. The realized electorate is no better determined than the superpopulation.

## 1. Major issues

**M1 (boundary artefact; routing mechanism misdescribed). Fixed; claim withdrawn and replaced.**
- All comparisons now use Agresti–Coull centres (x+2)/(m+4) and variance floors p̃(1−p̃)/(m+4) (`certify.ac_floor`, `ac_centre`). We first tried a variance floor alone. It did *not* remove the 13-viewer certification in `affordable-housing`, so we added the AC centre.
- **openData.** The 13-viewer certification is gone. The remaining p̂ = 1 certifications have 67 and 73 viewers, which AC intervals support. The certified-share correlation with m is ρ = 0.81 (p = 5×10⁻⁵). 13 of 18 processes still certify 0–2 seats.
- **Routing, rerun with 10 replicates and the seat test.** We confirm the reviewer's finding: without the floor, every cutoff-arm certification was a 30/30 statement (`cert_in_nofloor_boundary == cert_in_nofloor`). With the floor, **cutoff routing certifies nothing at any budget**, while showing the highest stability.
- Rank-aware routing certifies more seats than uniform exposure: 8.0 ± 1.7 vs 3.0 ± 1.6 at 4×, and 20.5 ± 3.1 vs 11.9 ± 1.7 at 8× (rank intervals). With the seat test the figures are 11.6 vs 5.6 and 23.5 vs 15.2.
- One false certification occurred in 80 rank-aware or uniform runs.
- **The mechanism is rewritten (Sec. 6.5).** Certifying a seat needs exposure on the seat itself. Cutoff routing starves statements far above the cutoff. We withdraw "adaptive concentration makes the bootstrap overconfident."

**M2 (exposure law fragile). Accepted; downgraded and replaced by a decisive test.**
- **Reported, as requested:**
  - drop CCAI and `march-on` together: t = −1.42, ρ = −0.39 (p = 0.13);
  - HC3: t = −3.04;
  - leave-one-out: t from −5.44 to −2.20;
  - leverage and Cook's D for each process;
  - controlling for k/M: t = −3.74 (HC3 −2.47), with k/M ranging over 0.06–0.23 (m7);
  - controlling for k/M and disagreement share: t = −3.05 (HC3 −1.55).
- The language "confirmed" and "law" is gone. Sec. 6.4 says the cross-process regression alone does not establish the claim.
- **New evidence:** the within-process thinning test (above), which holds topic and agreement level fixed and separates n from m by design. The zero-parameter theory index κ = f(q)√(q(1−q)/m)·M/k also stays predictive without the two extreme points (ρ = 0.61, p = 0.012). This is consistent with the reviewer's diagnosis that CCAI confounds exposure with crowding at the cutoff.

**M3 (89% has no baseline). Accepted; removed as a headline.**
- Two baselines, both in `certify_robust.json`:
  - the rank window ±10 gives 87.0% contested;
  - Gaussian score noise matched to the designer-swap distance (0.43) gives 95.5%.
- The 89% is therefore not informative, and we say so.
- **What survives:** designers disagree on vote-stable statements twice as often as matched noise (4.0% vs 1.8%). The 10-of-15 stable-in exclusion result stands.

**M4 (no more powerful valid procedure). Done.** Proposition 2 provides one.
- Its size is below α per statement at the least-favourable configuration (k + 1 ties). The per-tied-statement false rate is 0.016–0.028 for Bonferroni and 0.020–0.043 for bootstrap calibration.
- In simulation it certifies more than rank intervals at every m, for example 12.0 vs 8.9 at m = 800, and reaches a given count with about 20% fewer votes.
- On CCAI it still certifies 0 seats, under all four scores and both calibrations.
- Theorem 1 then bounds what *any* valid procedure could do: about 20 expected seats. The "votes do not determine" claim is now bracketed from both sides. The gap between the seat test and the ceiling, about 8–10× in exposure in simulation, is reported as an open problem, not hidden.

**M5 (estimand). Done (Sec. 6.3).** We define the realized-electorate target θ^R_s, the share of the actual 1,002 participants who would agree.

| Uncertainty model | stable-in / contested / stable-out |
|---|---|
| Exchangeable finite-population imputation | 15 / 106 / 154 |
| Model-based proper MI (logistic on participants' other votes; CV AUC 0.85 vs 0.71 base-rate) | 17 / 107 / 151 |
| Superpopulation analogue | 14 / 111 / 150 |

The finite-population correction is negligible, a factor of 0.96, because each statement was seen by a median 8.1% of participants. Sec. 7.1 now states which estimand supports which legitimacy claim. We note that without a missing-at-random assumption the realized top-k is not identified.

## 2. Minor issues

- **m1.** "At most about 24" is deleted. The Le Cam count now carries a posterior interval: 32.5 (26–38). It is superseded by the Theorem 1 ceiling, which is reported with its own interval.
- **m2.** Corollary 1 is replaced by Corollary 3, which states an explicit asymptotic regime (normal approximation, fixed margin) and its constant factor. We say that the factor 2 may not be necessary.
- **m3.** The Figure 3 legend now shows the Theorem 1 ceiling, which is an upper bound on expected certified seats, together with the seat test.
- **m4.** Stated in Sec. 4.2: m ∝ n^0.40, not n^0.32, because votes per participant also vary.
- **m5.** "Override" is removed. Consensus designs use the votes through a different score.
- **m6.** Added, each verified by web search:
  - Halpern, Hossain & Tucker-Foltz (EC 2024, pp. 941–963, arXiv:2402.11104);
  - De, Gelauff, Goel, Milli, Procaccia & Siu (WWW '26, doi 10.1145/3774904.3792474, arXiv:2511.04588);
  - Kaufmann, Cappé & Garivier (JMLR 17, 2016);
  - Chen et al. (NIPS 2014, 379–387);
  - Berger (1982, *Technometrics* 24(4));
  - Rubin (1987).

  Gelauff's finding on seed disagreement is now discussed in Sec. 6.7.
- **m7.** Done (see M2).
- **m8.** `code/README.md` now gives timings for the round-3 scripts. We did not re-time `opendata_stats.py`; the reviewer's figure of more than 20 minutes single-threaded is acknowledged.

## 3. Points where we partly disagree

- **"Theorem 1 is textbook."** Round 2's version was, and we have replaced it. The new ceiling uses a standard tool, Neyman–Pearson. What is new is that it gives an *exact, finite-sample, per-seat* bound that can be evaluated on a deployed process. It turns "0 certified" from a procedure-relative statement into a bracket, [0, ≈20]. Bandit top-k lower bounds (Kaufmann et al., 2016; Chen et al., 2014) are for adaptive identification of the whole set at fixed confidence. They do not give this quantity.
- **"Contested ≈ tautological."** Accepted for the 89% figure. However, the within-process thinning result and the stability/ceiling correspondence are not definitional.

## 4. Integrity

- Every new number comes from `run_certify.py`, `certify_robust.py`, `run_estimand.py`, `run_thinning.py`, `run_routing_sim.py` or `validate_seat_test.py`, with outputs in `results/`.
- No GPU, LLM API or new data was used.
- All references were checked by web search in this round. None was removed.
- The limitations section now states that validity is per seat, not familywise. At least one false certification among k + 1 tied statements occurs in 31–68% of seat-test replicates.
