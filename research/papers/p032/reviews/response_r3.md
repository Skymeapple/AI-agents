# Response to the Round-3 Review

We thank the reviewer for another full reproduction, an independent re-implementation, and a line-by-line proof check. The review scored novelty at 5.5 and significance at 5, and placed the binding constraint precisely (M1): the headline separation was proved only under fresh per-level stealth (assumption F). The reviewer conjectured that persistent stealth would also make windows super-linear, and our own stress test (S6) seemed to point that way. We treated M1 as the main problem. Section 1 below gives the diagnosis and the new contribution. Section 2 answers every point.

**New title:** "Budget Exponents for Nested Scalable Oversight: Cross-Generation Windows Are Near-Optimal, Correlated Same-Generation Panels Are Not, and Persistent Stealth Shrinks but Does Not Close the Gap".

**Numbering.**
- New results: Theorem 1 (universal lower bound), Theorem 2 (panels, now under two-factor stealth with level-varying panel sizes), Theorem 3 (windows, two-factor stealth), Corollary 1 (exact exponents) and Proposition 1 (thresholds and false alarms).
- Theorem 4 (ceiling) keeps its number.
- The old propagation-hazard theorem moves to Appendix B as Theorem A1, with Conjecture A1 and Propositions A1 and A2.

---

## 1 Diagnosis and the new contribution

**Why the previous version was not a strong accept.** Its one quotable insight was "panels pay Δ^{1/(1−ρ_s)}, windows Δ log²Δ". That held only when stealth is drawn afresh per level, a modelling choice the reviewer rightly called decisive and unmeasured. An expert could reasonably say: "the dangerous blind spots are the persistent ones, and in that case you have shown nothing." The paper also lacked a lower bound for windows, so it could not say whether windows were *good* or merely better than panels.

**What an expert did not know, and what we now prove** (Section 4). The model has two-factor stealth, a persistent factor W with share τ plus a fresh per-level factor, and full collusion γ = 0:
1. **Theorem 1.** *Every* γ = 0 design needs Ω(Δ) oversight calls, whatever its graph, copies, threshold or correction rule. The proof is a path-counting argument: target trust requires a chain of trusted detections spanning distance Δ, and detection decays exponentially in distance.
2. **Theorem 3 and Corollary 1(a).** Windows need O(Δ log²(Δ/ε)) **for every τ < 1**, so they are optimal up to log² among all designs. The reviewer's conjecture that averaging over W's tail makes windows super-linear is false for fixed ε. Only W below its ε-quantile matters, and conditioning on that range shifts the miss curves by a bounded amount. Persistence costs an ε-dependent constant, not an exponent.
3. **Theorem 2.** Panels need Δ^{1/(1−ρ_sc)}, with ρ_sc = (ρ_s − ρτ)/(1−ρτ) the copy correlation left after conditioning on W. The bound holds with per-level panel sizes r_j, which closes the reviewer's scope note.
4. **Corollary 1(b).** The separation exponent is **(ρ_s − ρτ)/(1 − ρ_s)**. It is linear in τ and vanishes only when ρ_s = ρ and τ = 1. This explains both directions the reviewer noted in S6: persistence hurts windows (by a constant) and helps panels (in the exponent).
5. **Remark (persistent blind spots).** An undetectable attack class of mass π is a ceiling 1 − π shared by every design, not a change of exponent.

**Numerical confirmation (T1, Table 2).** At ρ = ρ_s = 0.5 we computed panel budgets up to Δ = 409,600 and window budgets up to 25,600 for τ ∈ {0, 0.3, 0.6, 0.9}.

| τ | panel slope | theory (1−ρτ)/(1−ρ) | window slope |
|---|---|---|---|
| 0 | 1.78 | 2 | 1.13 |
| 0.3 | 1.67 | 1.7 | 1.18 |
| 0.6 | 1.47 | 1.4 | 1.19 |
| 0.9 | 1.23 | 1.1 | 1.20 |

Persistence raises window cost at Δ = 25,600 by a constant factor of 1.5–2.4. The crossover gap rises with τ: about 600, 1,000 and 2,400 Elo for τ = 0, 0.3 and 0.6, and beyond 25,600 at τ = 0.9.

**What we found against ourselves, and report.**
- **The exponent separation requires γ ≈ 0.** With γ = 0.01 both families are linear (panel slope 1.04, windows 2× cheaper). With γ = 0.1 panels are slightly cheaper than windows (1,344 vs 1,452 at Δ = 25,600). We put this scope condition in the abstract, Section 4.7 and the Limitations.
- **At τ = 0.9 windows are still more expensive at Δ = 25,600** (ratio 0.74).
- **The decay form in the public data is not identified once near-universally failed items are removed.** On HellaSwag and Winogrande a geometric fit is then as good as a power law.
- **The one-factor fit's item-bootstrap CIs exclude 1 on three of five benchmarks.**

All four are stated in the paper.

---

## 2 Point-by-point

### M1. The separation is a statement about assumption (F)

**Addressed by theory and computation; the title and abstract are rewritten.** We did both things the reviewer asked:
- **(a) Exponents under the two-factor model.** These are Theorems 1–3 and Corollary 1, summarised in Section 1 above. The proofs rest on a conditioning lemma (Section 3.3): given W = w, the model is a fresh-stealth model with shifted miss curves, cross-generation correlation ρ_c = ρ(1−τ)/(1−ρτ) and copy correlation ρ_sc. The shifted curves satisfy the tail assumption (A) uniformly for w in bounded sets (Appendix A).
- **(b) S6 extended to the full Δ range** (T1; Table 2, `r3_t1_two_factor.json`), with panel budgets out to Δ = 409,600.

At τ = 0.3 and 0.6, T1 reproduces S6's direction at Δ ≤ 6,400 with a finer grid: window 903 instead of 939 at τ = 0.6 and Δ = 6,400.

On the title: "Correlation sets the price" is gone. The new title states the result and its τ-dependence. The abstract states the scope conditions (Gaussian copula, γ = 0, target success) in its second paragraph.

### M2. Narrow objective and aggregation rule; counterweights missing from the theory

**Addressed with a proposition and a new computation, and the caveats moved into the abstract.**
- **Thresholds.** Proposition 1(a,b): for any fixed t-of-s threshold the exponents are unchanged. Windows need seeding with t copies of the trusted base on the first k levels, otherwise early levels cannot be flagged. Our first T2 run, without seeding, found every t = 2 window capped near 0.83 for exactly this reason, and we corrected the design.
- **False alarms.** Proposition 1(c): with independent per-check false alarms, the expected number of falsely flagged benign levels is ≤ Σⱼ C(s_j, t)f^t (≤ f·B for t = 1). The false-alarm load grows with checks per level, which favours windows asymptotically.
- **Computation (T2, Table 6).** At Δ = 25,600 and f = 0.01, expected false flags are:

  | | t = 1 | t = 2 |
  |---|---|---|
  | windows | 24 | 2.5 |
  | panels | 146 | 149 |

  Slopes are unchanged: 1.08 for windows and 1.78 for panels at t = 2. At Δ = 400 the families tie on false flags. This is consistent with the small-budget finding that false-alarm constraints favour panels, and it shows that finding does not scale.
- **Strict success and partial collusion.** Target-only success remains the objective; strict success still favours panels, as stated in the Discussion. Partial collusion (γ > 0) is now treated explicitly as the main scope limit (Section 4.7, T6/T7).

### M3. Practical versus asymptotic regime

**Agreed; the sentence is corrected and the practical regime is stated plainly.**
- The sentence "rises towards 1/(1−ρ_s) from below" is replaced. Section 6.2 now says the finite-gap slopes are pre-asymptotic in both directions: above the exponent at ρ ≤ 0.25 because of log factors, below it at ρ ≥ 0.5 because of slow Lemma 1 convergence.
- The crossovers are reported per τ.
- The fitted-game advantage (now up to 4.4× after the wider search, and panels winning at the smallest gaps) is reported as is.
- The abstract says the finite-gap advantages are modest at small Δ and small ρ.

We also note that Corollary 1(a) is a statement about the best possible design. Windows are within log² of *any* design at every gap, which is a practically relevant guarantee independent of the comparison with panels.

### M4. Public data

1. **Kim et al. (2025) is now cited and positioned.** We cite ICML 2025, PMLR 267, 30038–30066, arXiv:2506.07962, verified by web search. Our lineage finding is presented as a replication of their provider/architecture effect on overlapping data (Section 2 and Section 6.5, Finding 2). What we add is the r-panel joint-failure curve and its pairwise prediction.
2. **Cluster-aware inference** (`public_data_r3.py`, `r3_public.json`).
   - A permutation test shuffles lineage labels across the 111 models, keeping group sizes. It gives p = 0.0005 on all five benchmarks (2,000 permutations; minimum attainable p). The observed differences (0.04–0.35) are 2.7–6.6× the null's 97.5th percentile.
   - A lineage-level sign test finds positive differences in 6/7, 6/7, 6/6, 7/7 and 6/6 lineages (p = 0.063, 0.063, 0.016, 0.008, 0.016). The only negative lineage is CodeLlama on MMLU and ARC, with 3–5 same-lineage pairs.
   - Near-duplicate removal (agreement ≥ 0.99) drops 0–5 models and changes no difference at two decimals.
   - The previous item-bootstrap CIs, including HellaSwag [0.038, 0.044], are withdrawn as understating uncertainty, as the reviewer said.
3. **"Polynomial, not exponential."** We fitted log P(all r fail) against log r (power law) and against r (geometric law) over r ∈ [4, 64].
   - *Full data:* the power law fits better by RSS factors of 9–260.
   - *After the 90% item filter:* the factors are 11.8, 4.5, 0.78, 0.94 and 1.7, so the form is ambiguous on HellaSwag and Winogrande.

   We now say explicitly that these data support strong, pairwise-predictable dependence but do not establish the asymptotic Lemma 1 regime. The sentence "the qualitative premise survives" is removed. We agree that heterogeneous item difficulty alone produces far-above-independence joint failure; the one-factor copula *is* a heterogeneous-difficulty model, and what matters for Lemma 1 is the tail of that heterogeneity, which r ≤ 64 cannot pin down. The §1 advertisement of the fit is removed.
4. **Uncertainty on emp/1F.**
   - *Item bootstrap at r = 64, with ρ̂ refitted in each replicate:* 0.70–0.83, 0.85–1.05, 0.79–0.91, 0.65–1.36 and 1.10–1.55.
   - *Item bootstrap plus model subsampling (64 of ~80 band models), r = 32:* 0.78–0.87, 0.89–1.05, 0.87–0.99, 0.79–1.41 and 1.07–1.37.

   The fit is within 1.4×. It is biased on three benchmarks: high on MMLU and HellaSwag, low on GSM8K.
5. **The data do not measure (F) or τ.** Agreed, and stated in Section 6.5 and the Limitations. With one "attacker" per item, persistence across attacker generations is unobservable. Two things change the significance of this gap. First, Corollary 1 shows that τ moves the crossover and the separation exponent, but not which design is asymptotically optimal; windows are near-optimal for every τ < 1. Second, Section 7 gives a concrete τ̂ estimator. We could not run it without model access.

### M5. Selective presentation in Table 3

**Done.** Table 3 now shows every computed row, including Wargames at Δ = 200 and 400 and Mafia and Debate at Δ = 200. Every cell whose window optimum sat at the k = 8 boundary, or that had no window solution, was re-searched with k ≤ 12 (T5, `r3_t5_wider_window.json`).

The widened search improved 11 of the 16 re-searched cells. The full table is in Section 6.4 of the paper:

| cell | before (k ≤ 8) | now (k ≤ 12) | panels |
|---|---|---|---|
| Wargames, ρ = 0.5, Δ = 400 | – | 390 | 456 |
| Wargames, ρ = 0.5, Δ = 800 | 612 | 282 | 1,056 |
| Wargames, ρ = 0.5, Δ = 1,600 | 860 | 486 | 2,128 |
| Mafia, ρ = 0.5, Δ = 200 | 156 | 121 | 70 |
| Backdoor Code, ρ = 0.5, Δ = 400 | 236 | 174 | 44 |
| Wargames, ρ = 0.5, Δ = 200 | – | – | 136 |

Panels win at the smallest gaps, which is now visible in the table. Wargames at ρ = 0.5 and Δ = 200 has no window solution within k ≤ 12 and n ≤ 120, while panels need 136. Six Wargames entries still sit at the new k = 12 boundary and are marked † as upper bounds.

The previous claim "windows are cheaper from 800 (Wargames) upward" becomes "from 400". Their advantage at ρ = 0.5 and Δ = 1,600 rises from 2.5× to 4.4× in Wargames; Mafia stays at 2.8×.

### Proof-check items

- **Theorem 3, adapted indicators.** The proof now defines X′ⱼ = 1{j is C and j's window contained a trusted overseer}. It uses P(X′ⱼ = 1 | F_{j−1}) ≤ q̄ unconditionally and dominates by Bin(k, q̄) without conditioning on a non-adapted event.
- **Corollary 1, equality.** The equality now holds: Theorem 1 gives B_win ≥ B_opt ≥ cΔ − O(1), so B_win = Δ^{1+o(1)}, and the ratio is Δ^{(ρ_s−ρτ)/(1−ρ_s)+o(1)}.
- **Theorem 4, wording.** It now reads "raising each miss threshold to θ\* (that is, lowering each miss probability to q\*)".
- **Theorem 2, scope.**
  - The unused hypothesis ε < q₀/2 is removed; the condition is now ε ≤ 1/40.
  - The theorem now covers per-level panel sizes r_j. The proof applies Jensen's inequality to the convex lower envelope from Lemma 1, after setting aside the boundedly many levels with small r_j (Appendix A).
- **Lemma 1, upper bound.** Checked numerically (T4, `r3_t4_lemma_upper.json`). It holds at all 62 points. It is within 1.7–4.8× of M_r at ρ ≥ 0.75 and 10–66× at ρ = 0.5, and loose at ρ = 0.25.
- **Labelling.** The abstract attributes the O(Δ log²) rate to Theorem 3 and Corollary 1, with the statements now merged.

### Section 9, minor points

1. **Abstract labelling.** Fixed.
2. **Corollary 1 equality.** Fixed by Theorem 1.
3. **Theorem 4 wording.** Fixed.
4. **Theorem 2 hypothesis and constant r.** Fixed; per-level r_j is now covered.
5. **"From below."** Corrected (Section 6.2).
6. **"Exact minimal budgets."** We now say "exact success, minimised over uniform-step designs on a grid" (Abstract and Section 3.4).
7. **`s5agg` infeasible ties.** Fixed in `experiments_r2.py`: a family with no affordable design is never counted as a win. The A = 16, B = 16 rows now read 0/6 and are shown in the S5 table. No other row changed.
8. **`fig_r2_scaling.png`.** Regenerated from the shipped code (`python3 experiments_r2.py FIG2`).
9. **Lemma 1 upper bound.** Checked (T4).
10. **Goel et al.** "Strüber" is corrected, and the reference now cites ICML 2025, PMLR 267, 19621–19678 (verified).
11. **§1 advertisement of the 1.4× fit.** Removed. The caveat now leads (Section 6.5).

### Path to 7+

1. **Exponents under two-factor stealth.** Done: Theorems 1–3, Corollary 1 and T1.
2. **False alarms and thresholds in the asymptotic analysis.** Done: Proposition 1 and T2.
3. **Measure τ.** Not done; this requires generating attacks with successive model generations, which we cannot do without model access. The theory now limits how much rests on it. τ sets the separation exponent ρ(1−τ)/(1−ρ) (at ρ_s = ρ) and the crossover gap, but not the near-optimality of windows. The protocol in Section 7 specifies the estimator.

---

## 3 Integrity notes

- **Provenance.** Every new number comes from `experiments_r3.py` (T1–T7) and `public_data_r3.py`, run here. Outputs are in `results/r3_*.json` and `fig_r3_two_factor.png`; logs are in `r3_run*.log` and `r3_public.log`.
- **Corrected runs.** Two runs are reported as corrected:
  - T2 crashed once on an infeasible design and was rerun.
  - Its first complete version used unseeded t = 2 windows, which cannot flag early levels. It was rerun with the seeded design that Proposition 1(b) analyses. Only the seeded results are reported.
- **T5 quadrature.** T5 uses a 241-node quadrature grid for speed. It agrees with the 1,601-node grid to within 4.6·10⁻¹³ (18 optima) on the previously reported optima.
- **Round-1 and round-2 outputs** were not rerun, except S5AGG (minor 7) and FIG2 (minor 8).
- **References.** Kim et al. (2025) and the ICML version of Goel et al. (2025) were verified by web search in this session. No other references were added.
