# Response to Review Round 6

We thank the reviewer again for the clean-room reproduction, the line-by-line proof check and, above all, the dense-window computation in M2. M2 was right, and following it changed the paper's main message, which is now stronger. Every new number below comes from `code/experiments_r6.py` and `code/public_data_r6.py`, with outputs in `results/r6_*.json`.

## 0. Diagnosis and the new contribution

**Why the paper was not a strong accept.** The binding constraints were significance and the framing of novelty.
- The headline practical message ("train independent siblings per capability level") was not what the model supports (M2).
- The strict-success advantage appeared only at gaps of 3,200–12,800 Elo and beyond (M3).
- The main theorem was overstated in scope (M1).

An expert reading round 5 would have learned an exponent, but the design it recommended was not the optimum.

**What changed: one structure, both objectives.** The new title is "Many Generations, Not Many Copies: Exact Cost Exponents and Optimal Designs for Nested Scalable Oversight Under Correlated Errors".

1. **Proposition 5 (new; any copula).** For strict success with c = 1 and any t, γ, κ and τ, moving any overseer closer to its target never lowers S_strict. The proof is three lines: the strict event is an intersection of detection events, each increasing in its thresholds.
2. **Corollary 4 (new).** Staggering the N siblings of each rung into a graded window (step D/N, each level overseen by r copies of each of its N predecessors) dominates sibling rungs. Each level keeps its N distinct generations, and every distance becomes ≤ D. The cost is N − 1 extra levels.
3. **Theorem 5 (restated).** The exact exponent E\* is attained by graded windows of width k = s^{b+o(1)}, which grows as Δ^{w\*} with w\* = b_opt/(e(b_opt) − b_opt): 0.030 at (0.25, 0.5) and 0.106 at (0.5, 0.75).
4. **Unification.** Windows were already optimal for target success with γ = 0 (width O(log Δ), r = 1; Theorems 1 and 3). The optimal structure is therefore a window over earlier generations under both objectives. Strict success only adds copies and a slowly growing width.
5. **Earlier and larger gains (W1, Table 1).** At ρ = 0.5, ρ_s = 0.75:
   - graded windows beat the best panel from Δ = 800 Elo;
   - they are 1.79× cheaper at Δ = 1,600, inside Engels et al.'s fitted range, where sibling rungs gave nothing;
   - they are 17.3× cheaper at 25,600 and 1,160× at 1,638,400;
   - they are 1.8–4.9× cheaper than the best sibling rung from Δ = 1,600 on.

   At ρ = 0.25, ρ_s = 0.5 they win from Δ = 3,200 (1.12×), reach 7.5× at 1,638,400, and are 1.1–2.1× cheaper than siblings. In the control (ρ = ρ_s) the optimal width is 1 at every gap.
6. **The decisive quantity, named.** The gain is set by ρ_s − ρ_win: how much more alike copies of an overseer are than the consecutive generations of the chain (§7, prediction P3).

What an expert may not have expected: in the model, keeping every generation trustworthy does not call for redundancy *at* each generation, neither panels nor co-located siblings. It calls for redundancy *across* the nearest previous generations, the same structure that is optimal when only the final model matters.

**New public-data test (W4(B), Table 12).** In response to M4's point that "ratio grows with s" is not diagnostic, we test the nested factor structure itself. A two-factor Gaussian model calibrated only on pairwise tetrachoric correlations (within and between lineages) predicts the observed joint failure of 4- and 8-model panels split over G = 1, 2 or 4 lineages to within 0.98–1.13× (1.27× for single-lineage GSM8K panels). It is at least as accurate as the one-factor model in every mixed cell. This is a test of the dependence structure at small s; it is not a test of the asymptotic exponent, and the paper says so.

## 1. Major concerns

### M1. Theorem 5 is false for c < 1 and unproven for t > 1 — **accepted and fixed**

- **c < 1.** The reviewer is right: S_strict ≤ c^n, so the claim "every correction probability" was wrong. Theorem 5 now assumes c = 1, and the abstract and introduction say so. We turned the reviewer's argument into **Proposition 6**: for c < 1 every design has at most n_c = ⌊ln(1−ε)/ln c⌋ levels and needs B ≥ (1−ε)e^{λΔ/n_c}/C, and for c < 1 − ε strict success is unreachable. The proof is in §4.2. The lower bound of Theorem 5 still holds for every c ≤ 1, and the paper states this. Corollary 1 (γ-independence) is restated for c = 1 and any t.
- **t > 1.** We proved the missing upper bound. **Lemma 3(d)** shows that for fixed t, P(fewer than t of s instances detect) ≤ s^{−e(b)+o(1)} for b ∈ (0,1], also with heterogeneous marginals ≤ q.
  - *Proof (Appendix A).* Given Z, generations are independent. Fewer than t detections implies fewer than t detecting generations, whose probability is ≤ t·G^{t−1}exp(−p(z)(G−t+1)). This is super-polynomially small on {Z ≤ z₁} because G·p(z₁) ≥ s^{η}.
  - The ramp uses Proposition 1(a) for bounded G. Theorem 5 therefore holds for every fixed t with c = 1.

### M2. Sibling rungs are dominated by dense windows with copies — **accepted; the paper is rebuilt around it**

We reproduced the reviewer's computation with our own search (W1) and extended it to all three settings, widths k ≤ 32, spans D ≤ 300 and Δ ≤ 1,638,400.
- **Reviewer's numbers.** At Δ = 6,400, 25,600 and 409,600 (ρ_s = 0.75) the reviewer's dense windows cost 101,100, 2.09·10⁶ and 1.12·10⁹. Our search finds 84,480, 1.98·10⁶ and 1.10·10⁹, with optimal span D = 200, which was outside the reviewer's D ∈ {75, 100, 150}.
- **Generation counts.** Windows also train fewer generations than sibling rungs at every gap from 3,200 at ρ_s = 0.75 (0.38–0.76× as many; W1b).
- **Mixtures.** Corollary 4 shows that any design co-locating generations is dominated by its staggered version with the same counts. Mixtures of siblings and windows are therefore dominated by pure windows up to boundary levels, and we did not search them separately. The Limitations section says so.
- **Non-uniform copies (W3).** Giving nearer predecessors more copies saves only 2–11% of per-level instances, so the uniform-copy window is near-optimal within this family.
- **Rewritten text.** §1, §4.2 (new Proposition 5, Corollary 4, Theorem 5(iii) and the "why many generations, and why nearby" paragraph), §6.2 (new Table 1 with all three structures), §7 (ρ̂_win as the decisive measurement, prediction P3) and §8 ("oversee with many generations, not many copies") are rewritten. The claims "the question is no longer panels or windows", "how many independently trained models to maintain per capability level" and "train siblings" are removed.

As the reviewer anticipated, the paper is now more unified. The optimal structure is a window under both objectives, and the open empirical question is stated as the reviewer put it: whether nearby generations behave as independent generations (ρ) or as copies (ρ_s).

### M3. Practical relevance and absence of measurement — **partially addressed**

- **Regime.** With graded windows, the strict-success advantage starts at Δ = 800 (ρ_s = 0.75) and 3,200 (ρ_s = 0.5), not 3,200 and 12,800, at budgets of 10³–10⁴ calls. At Δ = 1,600 the ratio is 1.79×. §8 says explicitly that the large ratios occur far beyond foreseeable deployments and are asymptotic illustrations.
- **Generation cost.** The window's advantage at Δ = 1,600, ρ_s = 0.75 survives a charge of up to 557 calls per trained generation (W1b). At ρ_s = 0.5 the break-evens are 5 calls (Δ = 3,200) to 2,602 calls (Δ = 1,638,400). There, panels remain cheaper if generations are expensive, and the paper says so.
- **Measurement.** We still have no model access, so we could not measure ρ_s for resampled copies or ρ_win between consecutive generations on an adversarial task. §7 states this as the decisive measurement, and §9 lists it first among the limitations. What we added on public data is a test of the nested factor structure (Table 12) and illustrative plug-in exponents at the measured within/between-lineage correlations (W5). We label the latter illustrative, because fine-tunes of one base are not copies.

### M4. Statistics of V6 — **accepted and fixed**

- **Inference.** Table 11 now uses a joint lineage (cluster) × item bootstrap of a lineage-level statistic: the median over lineages of each lineage's median ratio. In log scale the intervals are 2.5–21× wider than the item-only intervals. At s ≥ 4 they exclude 1 on MMLU, ARC, HellaSwag and Winogrande, and touch or include 1 on GSM8K. The sign tests are reported with their floor (p ≥ 0.008).
- **Diverse matched panels.** Each replacement must now come from a lineage different from L and from every named lineage already in the matched panel; unlabeled models are allowed once each. Effects are similar to or slightly larger than before (s = 8: 1.09–1.84 against 1.06–1.67).
- **"As Lemma 3 predicts" is removed.** Finding 3 now says that growth with s is not diagnostic. Table 12 supplies the more specific test (point 0).

### M5. Asymptotics and finite-gap behaviour — **acknowledged; reframed**

We agree that the exponent says little about the computed regime. The paper now presents the robust finite-gap content first: the ordering window < sibling < panel at every gap where anything beats the panel, and a panel/window ratio that grows by about 2× per doubling of Δ at ρ_s = 0.75. Theorem 5 explains why the ordering persists. Finite-gap slopes (window 2.29 and 1.45, against E\* = 2.56 and 1.41) and the optimal width at the largest gap (12) are reported as pre-asymptotic in §6.2 and §9.

## 2. Proof-check items

- **Concavity of e.** Fixed. We now use ρ·e(b) = σ²(1−b) + β²b + 2σβ√(b(1−b)): linear plus a concave term. Monotonicity on [0, b\*] follows because ζ\* is maximised at b\* by Cauchy–Schwarz (Appendix A).
- **b ≥ 0.** Fixed. The infimum is over b ≥ 0 with e extended by α_c for b ≥ 1, and the text explains why b = g/σ can exceed 1.
- **Monotone positions.** Added to §3.1 as part of the model (positions non-decreasing in generation index) and invoked explicitly in step 4 of the lower bound.
- **Independent sibling stealth (minor 8).** Stated in §3.3 as a modelling choice.
- **Uniformity of o(1) terms.** Still asserted from joint continuity, and disclosed in §9.

## 3. Minor issues

1. The 43,681/5,461 level counts are gone with the old §6.2. The new level counts come from `r6_w1b_generation_cost.json`.
2. The MMLU non-monotonicity is no longer described as monotone; Finding 3 states where the effect grows and where it is flat.
3. Concavity of e: fixed (§2 above).
4. Monotone positions: fixed.
5. b ≥ 0: fixed.
6. The `experiments_r5.py` docstring and comment now say Theorem 5.
7. **Length.** The abstract is restructured around one message. The labels "New in this version" and "Retained from earlier versions" are removed from §5–6 and Appendix B, as are other review-process references. The paper is not shorter overall, because the new comparison and public-data tables were added. If the venue's page limit binds, §4.4–4.5 and §6.5–6.7 are the candidates for the appendix.
8. Independent sibling stealth: stated.

## 4. References

The Overman & Bayati (2026) entry now gives PMLR 306, 95349–95379. We verified this on the PMLR page (proceedings.mlr.press/v306/overman26a.html). No other references were added or changed.

## 5. What we did not do

- We did not measure ρ_s, ρ_win, τ or γ on an adversarial oversight task. We have no model access, and the paper says this in §7 and §9.
- We did not search mixed sibling/window designs. Corollary 4 shows they are dominated up to boundary levels.
- We did not prove the uniformity of the o(1) terms in Lemma 3 in full.
- We did not model distance-dependent correlation between generations. Finding 5 suggests it would favour windows, and the paper leaves it open.
