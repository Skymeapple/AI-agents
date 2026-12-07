# Response to Review Round 4 (p002)

We thank the area chair for a report that was both generous and decisive. The reviewer reproduced every r3 script and checked every proof. The reviewer also identified the central problem: in the Poisson limit our r3 headline results *are* the Good–Toulmin / Fisher-species results in their incidence (Bernoulli-product) form. We agree, and the paper has been rebuilt around that fact.

## Diagnosis and the new contribution

**Why r3 was not a strong accept.** Its three headline claims were each known or overstated:
- "Twice is free" is Good–Toulmin at t ≤ 1 in the Bernoulli-product model [Orlitsky, Suresh & Wu 2016].
- The elbow conjecture is Polyanskiy–Wu's Lemma 14.
- Theorem 6 was advertised as proving a convergence it does not prove.

A species-estimation expert would say "yes, that is OSW and PW". Nothing in r3 would make a TTC practitioner say "I did not know that, and it matters".

**What we looked for.** We looked for a statement that (a) the species literature does not contain, because ecologists do not control the sampling protocol, (b) changes what an evaluator should do, and (c) can be proved, computed and checked on public data. The evaluator, unlike the ecologist, chooses the *design*. A very common design choice in TTC evaluation is to stop sampling a task at its first success: Best-of-N jailbreaking, "sample until solved", and batch-until-success protocols. Nobody had asked what that choice does to extrapolation.

**New contribution (r4, Section 5.5).**
1. **Theorem 8 (design reach).** Define the reach of a design as the largest extrapolation ratio s = k/n at which pass@k is estimable at the parametric rate in the many-rollout limit.
   - Full records have reach 2.
   - **First-success records have reach 1**: for every s > 1, √M·R* → ∞.
   - A two-stage "deepen the unsolved" design has reach ≥ max(2a, 2 − a).

   The proof has two steps. First, a parametric rate forces an exact L² unbiased representation E_λ g(O) = e^{−sλ} + c, via Riesz representation plus a two-point argument on G₀(1 + εh). Second, an entire-function growth bound along λ = −R, which the design caps at e^{2R} (full) or e^{R} (first success), rules that representation out. The proof is self-contained.
2. **Proposition 9 (rates beyond the reach).** The TV modulus of a design is bounded by t^{ω}, where ω is the harmonic measure, in the left half-plane, of the set on which the record controls the Laplace transform. For full records this is PW's disk (ω = 2/s). For first-success records it is the segment [−1, 0], and conformal maps (z ↦ z², then √(· − 1)) give **ω = (2/π) arcsin(1/s)**. Fenchel–Rockafellar duality turns this into an achievable exponent: 1/6 instead of 1/2 at s = 2.
3. **Computation and data.** We computed rigorous minimax brackets for both designs at depths 32 and 64, M = 10²–10⁸ (`exp_design_reach.py`; Table 2, Fig. 4).
   - Full-record slopes are 0.48–0.50 for s ≤ 2.
   - First-success lower-bound slopes fall toward the Proposition 9 value: at s = 2, 0.29 → 0.22 → 0.20 against 1/6.
   - At M = 10⁸ every first-success procedure is at least 9.9× less precise at k = 2n than the full-record interval.
   - At M = 10⁶, first-success 1.5× extrapolation is about as hard as full-record 3×.
   - On MATH/Pythia and BoN (`exp_design_data.py`), reading the same rollouts as first-success records widens certified intervals by 12–15% and raises point error 1.4–2.6× at k = 2n. All intervals still cover.
   - Early stopping saved only 6–15% of rollouts there.

Separately, **the r3 conjecture is now Theorem 7**. The upper bound R*_P(s, M) ≤ (2 ln(2/ε)/M)^{min{1/2,1/s}} is explicit and holds for every M. It transfers to finite n via an extended Theorem 6(b). The lower bound for s ≥ 2 is PW's Lemma 14(89). We reproduce PW's three-lines proof of (88) and credit it.

We retitled the paper ("Early Stopping Halves the Reach of Pass@k Extrapolation: Sharp Limits for Forecasting Test-Time Compute") and rewrote it. Section 2 now begins with the exact correspondence to species accumulation and Good–Toulmin.

**Honest self-assessment.** The design result is new as far as we can tell from searching. It is useful, and it is the kind of statement the reviewer asked for. But it remains a limit theorem with a modest real-data effect at benchmark scale (M ≈ 150). The exact first-success exponent is supported by computation, not proved. We do not call this a breakthrough.

---

## Major issues

### M1. The results are Good–Toulmin / Fisher-species results in the Bernoulli-product model; OSW and PW are under-described

**Accepted in full.**
- *Model and functional.* Section 2 now states that pass@k is Colwell, Mao & Chang's [2004] incidence-based accumulation curve (now cited; verified: *Ecology* 85(10):2717–2727). It gives the reviewer's identity: M⁻¹Σ[1 − (1−s)^{X_i}] = (1 − Φ₀/M) + Û^GT(t)/M, and pass@((1+t)n) − pass@n = E U(t)/M.
- *OSW.* We state that OSW's guarantees cover the Bernoulli-product model, and that "twice is free" and the log horizon are therefore known results in pass@k notation. Proposition 7 is now labelled "Good–Toulmin in pass@k form". Our only claim there is the finite-n bias table.
- *Polyanskiy–Wu.* We did the reduction the reviewer suggested (Question 2). Lemma 14 of PW concerns exactly the modulus δ(s, t) = sup{∫e^{−sθ}dΔ : ‖ΔP‖ ≤ t, ‖Δ‖ ≤ 1} for the Poisson kernel. We read eqs. (87)–(89) and their proofs in the arXiv text. Their (88) gives the upper bound, and with Fenchel–Rockafellar duality we get an explicit, constant-free CI half-width for every M (Theorem 7(a)). Their (89), for laws with ∫θ ≤ 1 (a subclass of ours, so lower bounds transfer), gives the lower bound for s ≥ 2 (Theorem 7(b)). Known M causes no difficulty: an atom of G at λ = 0 plays the role of unseen species, and the PW class is contained in ours.
- *What remains ours.* We state this plainly in Section 1 and in Limitations.
  - Theorem 8 and Proposition 9 (designs).
  - The explicit finite-M constant and the finite-n transfer.
  - The finite-n bias table.
  - The computed brackets and horizons.
  - The empirical analyses.
- *Concurrent/prior work.* We found and cite Dewasurendra (2026), "Extrapolation Is an Assumption: Sharp Limits for Pass@k Forecasting" (Zenodo 10.5281/zenodo.21698610). Its GitHub page shows a first posting on 2026-07-30, so we treat it as **prior work**, not concurrent. We verified the author (Pahan Dewasurendra, Johns Hopkins) and the content of the abstract, related work and reference list. It overlaps with our Lemma 1, Corollary 2 and Proposition 4 (identified diameter 2E, Newman–Rivlin k ≍ n² transition, Hellinger finite-task bound, per-task-capped adaptive policies). It also already makes the Colwell/OSW identification. Section 2 says so. As far as we can tell from what we read, it does not treat first-success designs or rates beyond 2n.

### M2. "Theorem 6 proves the scale collapse" overstates what is proved

**Accepted.** Theorem 6 is now titled "Poisson-limit sandwich". Part (c) says explicitly that R* is asymptotically sandwiched between two functions of (s, M), and that the theorem **does not** prove that R* converges or that the ends coincide (ratio 2.0–5.4). The abstract and introduction no longer claim a proved collapse. The observation that the finite-n lower bounds approach R_lo^P from above is labelled as an observation outside the theorem (also m6). We strengthened part (b) so that it holds for every bounded g ∈ c₀, not only for finite combinations of (1 − u)^y. This is what lets Theorem 7's upper bound transfer to finite n. The proof of the new case uses g(y) → 0 and a binomial lower-tail bound on p > n^{−2/3}. We did not attempt the Le Cam-deficiency route of Question 4.

### M3. The "practical reading" (factor 50 per extra n) contradicts the computed horizons

**Accepted; corrected.** Section 5.3 now separates the two statements.
- *Worst case.* Theorem 7(a) shows that M ≥ 2 ln(2/ε)·δ^{−s} always suffices. So 1/δ (50 at ±0.02) per extra n is an *upper bound* on the cost.
- *Computed.* From the Poisson-limit horizons the cost is a factor of about **13** per extra n by the achieved horizon (3.6n → 7.2n over M = 10⁶–10¹⁰, 0.89n per decade). By the impossibility horizon it is about **6** (6.1n → 11.3n, 1.3n per decade).

The sentence "a factor of 50 per extra n" is gone, and the abstract no longer contains "log M / log(1/δ)".

### M4. The exponent evidence was weak and possibly basis-limited

**Resolved by theory.** The exponent min{1/2, 1/s} is now Theorem 7, so the computations are a check, not the evidence. The check passes:
- The explicit bound (2κ)^{min{1,2/s}} lies at or above all 99 computed R_up^P values (factor 1.0–2.8).
- A TV-modulus LP on a 301-point grid never exceeds t^{min{1,2/s}}. The largest excess is 3 × 10⁻⁸, at the LP feasibility tolerance (`results/design_tvmod.csv`).

The reviewer's observations fit this picture. Upper slopes below 1/s at small s are allowed, because the fixed basis is not the optimal estimator. Lower-bound slopes above 1/s for s ≥ 6 are what a (log M)^{−2} factor produces (≈ +2/ln M = 0.09 at 10¹⁰). We did **not** run the JDEG/UMAX sensitivity of Question 3. The theorem makes it unnecessary for the exponent question, and we say so here rather than claim it.

### M5. The elbow is not tested on data; BoN s = 1 cells; uninformative coverage

**Accepted in part, with a rebuttal on what "testing the elbow" can mean.**
- `exp_elbow_data.py` now excludes the 27 BoN cells at s = 1, whose truth 1{T ≤ n} is a function of the data. Coverage is reported on the remaining 1,508 cells (1,400 MATH, 108 BoN). We state that for BoN at 1 < s < 2 the truth shares the first n attempts with the data, so MATH is the clean test.
- We added s = 2.5 and 3 for the parametric forecasts. Result: **BB's error grows smoothly with s** on MATH (0.023 for s < 2, then 0.032, 0.035, 0.041, 0.072 at s = 2.5, 3, 4, 16), with **no visible break at s = 2**. We now say this plainly. The r3 sentence implying that the data show an elbow is gone.
- *Rebuttal.* The elbow is a statement about uniform certification over all laws, i.e. about the worst case. Point errors of a fitted model on two benchmarks cannot confirm or refute it, and coverage at M ≈ 150 is, as the reviewer notes, uninformative. The appropriate "test" of a minimax statement is a rigorous computed bracket, which we provide for both designs.
- *New data analysis that is informative at this M.* Section 6.4 compares two designs on the *same* rollouts. This is a paired comparison, and the theory predicts its sign: first-success records give 12–15% wider certified intervals and 1.4–2.6× larger point errors at k = 2n. All intervals still cover.

### M6. Significance for the TTC question; no reasoning-model data

**Partly addressed.** We still cannot obtain reasoning-model, code or long-CoT rollouts. There is no API, GPU or Hugging Face access here, and Limitations says so. The new design result, however, speaks to TTC evaluation practice directly. It says which protocols can answer "how much more does more compute buy?" beyond the sampled depth, and that the common early-stopping protocol cannot do so at all at the parametric rate. Section 7 turns this into a concrete rule ("record everything you sample", or use the two-stage design), and the reporting protocol now requires stating the design.

## Minor issues

- **m1 (1.77 vs 1.763).** The block-type exponent 1/(2 + 1.763s) of r3 Proposition 7(iii) is superseded by Theorem 7(a) and has been removed, so the inconsistency is gone.
- **m2 (PW parenthetical).** The reference now says that Part I (general theory) is the *AoS* 54(1) 2026 paper and that the species results, including Lemma 14, are in the arXiv companion.
- **m3 (realised s in the bias table).** The last column is now labelled "s ≈ 1.9 (realised s)" with 1.875 / 1.906 / 1.906 / 1.898, and the caption says k = round(sn).
- **m4 (Kazdan order; uncited references).** Kazdan et al. now list Sullivan second, following arXiv v2, which we verified. Massart (1990) is now cited for the DKW band and Selman et al. (1994) for WalkSAT.
- **m5 (console "cover" column).** Fixed. The per-s table now reports the coverage fraction correctly (1.0 in every s < 2 row).
- **m6.** The "never below 1" statement is now explicitly an observation outside Theorem 6 (Section 5.2).
- **m7 (MATH truth includes subset samples).** Stated in Section 6.4: the subset is ≤ 1.3% of the 10,000 samples.

## Questions

1. *Can Proposition 7 and the Θ(log M) horizon be derived from OSW?* Yes for the Poisson-limit free zone and the logarithmic range, and the paper now says so. What OSW does not give directly is the explicit finite-n bias bound b_n(k) for the binomial statistic, which we keep, and the n-cap of Theorem 5 (Newman–Rivlin).
2. *Does PW give the conjecture? What changes with known M?* Yes, both halves (Theorem 7): (88) via duality gives the upper half with an explicit constant, and (89) gives the lower half. Known M changes nothing: G may have an atom at 0, and PW's class {∫θ ≤ 1} is a subclass of ours.
3. *JDEG/UMAX sensitivity.* Not run; superseded by Theorem 7 (see M4).
4. *R* → R*_P via Le Cam deficiency.* Not attempted. Theorem 6 is now stated as a sandwich.
5. *Relation to "Extrapolation Is an Assumption".* See M1. It is prior work (first posted 2026-07-30), cited and discussed, and it overlaps with our Section 4 and Proposition 4. Our new contributions are not in it, as far as we can tell from the parts we could read.

## Reproducibility of new results

New scripts: `exp_design_reach.py` (brackets for both designs, D = 32/64; TV-modulus check), `exp_design_data.py` (paired design comparison on MATH and BoN), `fig_reach.py` (Figure 4, `design_reach_horizon.csv`). `exp_elbow_data.py` was rerun (s = 2.5, 3 added; BoN s = 1 excluded; m5 fixed). Run times are about 5 min (D = 32, 4 cores), 10 min (D = 64), 10 min (TV check) and 3 min (data). All outputs are in `results/` with logs (`exp_design_reach_D32.log`, `exp_design_reach_D64.log`, `exp_design_tvmod.log`, `exp_design_data.log`, `exp_elbow_data.log`). The README lists the commands.
