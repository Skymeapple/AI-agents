# Response to the Round-4 Review

We thank the reviewer for another full reproduction, an independent two-factor simulator, and a careful proof check that found a real gap (Proposition 1b). The review scored novelty 6 and significance 5.5 and named the binding constraint clearly: the headline separation is a property of one corner of the model (target success, full collusion γ = 0), and the practical choice of topology reduces to constants as soon as γ > 0 or the objective changes. Section 1 gives our diagnosis and the new contribution. Section 2 answers every point.

**New title:** "What Nested Scalable Oversight Costs Under Correlated Errors: Near-Linear Windows for the Final Model, a Collusion Horizon for Panels, and a Universal Correlation Penalty for Trusting Every Generation". The objective and the collusion regime are now in the title and in the first paragraph of the abstract, as requested.

**Numbering changes.** Lemma 2 (monotonicity in γ), Theorem 4 (collusion horizon), Corollary 2, Remarks 3–4, Theorem 5 (strict success), Proposition 2 (copula robustness) and Lemma A1 are new. The old Theorem 4 (final-check ceiling) is now Theorem 6. Theorems 1–3, Corollary 1 and Proposition 1 keep their numbers; Proposition 1(b) has a new proof.

---

## 1 Diagnosis and the new contribution

**Why the previous version was not a strong accept.** It proved a clean result for one corner of a two-way design space (objective × collusion) and reported numerically that the result disappears outside it. An expert's reaction would be: "So the advice is 'use windows if escaped models detect exactly nothing and you only care about the final model'; otherwise you have told me nothing quantitative." The reviewer's M1 and M2 say exactly this. Patching the γ = 0 corner further could not fix it.

**What we did.** We mapped the rest of the square with two new theorems, and we report the computations that test them.

1. **Theorem 4 (collusion horizon), new.** With γ > 0, a uniform panel ladder needs r\* = γ^{−x(ρ_s)+o(1)} copies per level, where

   x(ρ) = ρ for ρ ≤ ½, and x(ρ) = 1/(4(1−ρ)) for ρ ≥ ½.

   The exponent comes from a competition between two tails of the same Gaussian factor: the probability that r honest copies all miss (r^{−(1−ρ)/ρ}, Lemma 1) and the probability that r compromised copies detect at least once (Lemma A1, a Laplace computation with a phase change at ρ = ½: below it recovery is driven by single detections and the union bound is tight; above it, by atypical common-factor values on which many copies detect together). Consequence (Corollary 2): the panel penalty is at most min(Δ^{ρ_s/(1−ρ_s)}, γ^{−x(ρ_s)}) up to lower-order factors. The γ = 0 separation exists only below a horizon of about γ^{−x(1−ρ_s)/ρ_s} levels (γ^{−1/2} at ρ_s = ½). This turns the reviewer's "measure-zero knife edge" into a quantitative law with a closed-form exponent.

2. **Theorem 5 (strict success), new.** If every generation must be trustworthy, every design, whatever its graph, copies, threshold or γ, needs Δ^{1/(1−ρ_c)−o(1)} calls, ρ_c = ρ(1−τ)/(1−ρτ). Panels attain this when ρ_s = ρ. So the regime-1 separation is entirely a property of the objective: windows buy linear target cost by tolerating escapes, and under strict success redundancy across generations buys nothing that redundancy within a generation does not. This answers M2 with a theorem, not a caveat.

3. **Remark 4, a finding against the model's γ > 0 semantics.** Under the semantics in which a compromised overseer's flag restores trust (the reviewer's "strong (optimistic) semantics"), the cheapest design in the model is not a ladder at all: leave every intermediate level unchecked and certify the target with many copies of the level below it. The cost is independent of Δ (1,203 calls at γ = 0.1, already cheaper than every ladder at Δ = 25,600; 4.4·10⁵ at γ = 0.01). We report this because it bears directly on the reviewer's modelling point: γ > 0 with trust-restoring flags is not a credible model of *certification*. Hence universal certification statements belong to γ = 0 (regime 1) and to strict success (regime 3), and Theorem 4 is used only to compare ladder protocols.

**Numerical tests (all new, `experiments_r4.py`).**

| test | prediction | result |
|---|---|---|
| U1: local exponent d ln r\*/d ln(1/γ), γ → 10⁻²⁴ | x = 0.25, 0.4, 0.5, 0.625, 1.0 for ρ_s = 0.25, 0.4, 0.5, 0.6, 0.75 | 0.23, 0.38, 0.47, 0.60, 0.95 (rising monotonically toward x for ρ_s ≥ 0.4) |
| U1: recovery exponent e(x) at δ = 10⁻²⁰ | Lemma A1 | within 0.03 for all x ∈ [0.2, 1.2] and all ρ_s |
| U2: saturated panel size, ρ = 0.5, γ ∈ [10⁻⁴, 10⁻¹] | γ^{−0.5} asymptotically; 0.42–0.44 locally (U1) | r = 8, 20, 49, 120; fitted γ^{−0.39} (per-Elo budget γ^{−0.42}) |
| U2: horizon (first ≥10% drop below the γ = 0 curve) | ×10 per ×100 in γ at ρ_s = ½ | Δ ≈ 1,600 (10⁻²), 12,800 (10⁻⁴), 204,800 (10⁻⁶); none by 409,600 at 10⁻⁸ |
| U2: panel/window ratio at Δ = 25,600 | capped for γ > 0 | 11.7, 11.4, 8.1, 4.1, 2.0, 0.93 for γ = 0, 10⁻⁶, 10⁻⁴, 10⁻³, 10⁻², 10⁻¹; flat in Δ for γ ≥ 10⁻³ |
| U3/U3b: target-optimal windows | must tolerate intermediate escapes | 27.8 of 485 intermediate generations compromised on average *given target success* at Δ = 25,600 (5.7%); strict success 5.6·10⁻¹² |
| U3: strict-optimal budgets | Theorem 5 | panels (slope 1.79); plain windows infeasible (S_strict ≤ 1 − q(0⁺) = 0.849) |

**What we found against ourselves, and report.**
- Convergence to x(ρ) is slow (0.47 against 0.5 at γ = 10⁻²⁴); at practically relevant γ the effective exponent at ρ_s = 0.5 is about 0.4.
- With γ > 0 and trust-restoring flags, no Δ-growing floor exists (Remark 4); Theorem 1 genuinely needs γ = 0.
- If a model generation costs ≥ 100 oversight calls, windows lose most or all of their advantage at the gaps computed (U5).
- Windows' linear cost is bought with a compromised intermediate generation roughly every eighteen (U3b).

---

## 2 Point-by-point

### M1. The exponent separation is a knife-edge property of γ = 0

**Addressed with a theorem (Theorem 4, Corollary 2), an intermediate semantics (Remark 3), and new computations (U1, U2, U6).**
- *γ > 0 theorem.* The reviewer asked for "even a bound showing the panel/window ratio is O(1) for fixed γ > 0". Theorem 4 gives more: the per-level panel size is γ^{−x(ρ_s)+o(1)} with an explicit exponent, so the panel's per-Elo cost is bounded uniformly in Δ by γ^{−x(ρ_s)+o(1)} (Corollary 2). The bound and the γ = 0 exponent combine into min(Δ^{ρ_s/(1−ρ_s)}, γ^{−x(ρ_s)}), which locates the separation: it lives below a horizon growing as a power of 1/γ. Table 5 and Fig. `fig_r4_horizon.png` confirm the saturation, the horizon's movement (about 10× per 100× in γ) and the capped ratio.
- *Intermediate correction semantics.* Remark 3: if compromised overseers' flags restore trust only with probability κ, the recovery probability is multiplied by κ, which enters only as a constant (like ε) in Theorem 4. The exponent and horizon law are unchanged, and κ = 0 is exactly γ = 0. The knife edge is therefore in κγ, not in the restoration rule.
- *The reviewer's modelling concern about the optimistic semantics.* We agree and now show a sharper version of it (Remark 4): under trust-restoring flags with γ > 0, certification of the target alone costs O(1) in Δ. We say explicitly that the γ > 0 analysis is a comparison of ladder protocols, not a statement about certification.
- *A related correction.* Our earlier text implied the linear floor (Theorem 1) is universal. It holds only at γ = 0; the paper now says so after Theorem 1.

### M2. Objective: target-only success

**Addressed with a theorem (Theorem 5), an exact count (U3, U3b), and the title.**
- The objective is now in the title and the first abstract paragraph.
- Theorem 5 gives the strict-success exponent for all designs: Δ^{1/(1−ρ_c)}, attained by panels when ρ_s = ρ. Under strict success the topology question disappears and the only lever is lowering cross-generation correlation.
- As requested, we report the expected number of compromised intermediate levels under the optimal windows (Table 6): 0.59, 2.07, 7.39 and 27.84 at Δ = 400, 1,600, 6,400 and 25,600, *conditional on target success* (11.9% → 5.7% of intermediate generations). The target-optimal panel has none conditional on success, because compromise is absorbing at γ = 0.

### M3. Practical regime

**Addressed with a generation-cost computation (U5) and an expanded "when panels are right" list.**
- The reviewer noted that window optima use many more generations (486 against 186 at Δ = 25,600). U5 charges G per generation: the panel/window ratio at Δ = 25,600 falls from 11.7 (G = 0) to 4.65 (G = 10), 1.14 (G = 100) and 0.41 (G = 1,000). At Δ = 1,600 panels are cheaper already at G = 10. Section 6.6 reports this; some window entries at G ≥ 100 sit at the k = 10 boundary and are marked as upper bounds.
- The dependence on unmeasured τ and γ remains. What changed is that γ's effect is now quantified (the cap γ^{−x(ρ_s)}), so a measured γ̂ would translate directly into a predicted maximum window advantage. Section 7 adds prediction P3 for this.

### M4. Gaussian copula

**Addressed with Proposition 2 and a computation (U4).**
- (a) The window results need only M_K → 0 and monotonicity in the marginals; they hold for any copula without a joint-miss atom. This is the copula-robust claim, as the reviewer read it.
- (b) For t copulas (any ν) and q ≤ ½, M_r = r^{−α+o(1)} with the Gaussian α = (1−ρ)/ρ, by a two-line sandwich between Gaussian orthant probabilities. U4 agrees: local decay exponents at r = 2²⁰ are 1.20 (Gaussian), 1.19 (t₃₀), 1.15 (t₁₀) and 1.09 (t₃), all approaching 1.
- (c) For frailty (survival Clayton) copulas M_r ~ r^{−1/θ_c}, so the panel exponent is 1 + θ_c; an all-miss atom gives a floor and panels lose polynomial feasibility. So the panel exponent is 1 + 1/α_C for the copula's all-miss decay rate α_C, and Theorem 4's x(ρ) is Gaussian-specific (stated in Limitations).

### M5. Proposition 1(b) proof gap

**Fixed (Appendix A).** The reviewer is right: seeded levels with only t seed copies are not guarded. The corrected design seeds each of the first k levels with K copies of level 0 (cost Kk, still O(log²)). Every level j ≤ k is then guarded by construction. For j > k, guarded means K trusted distinct generations in the window. The escape bound uses that (i) K seed copies are exactly equicorrelated with ρ_sc and K distinct trusted generations exactly equicorrelated with ρ_c given W (the V_{ij} are independent across generations), (ii) "fewer than t detect" is monotone in each marginal and in adding instances, pointwise, and (iii) η_K → 0 by dominated convergence. The previous proof's appeal to monotonicity in correlation for a non-orthant event is no longer needed. The T2 designs use cheaper t-copy seeding and are evaluated exactly; the paper notes that the proof's seeding is sufficient, not necessary.

### Proof-check comments

- **Appendix A, p_w(d) ≤ Φ(θ + aL) for θ + aL < 0 only.** Fixed; the inequality is now stated only in that case.
- **Theorem 2 largest-step bound must use (C′, c′).** Fixed; the bound is now written for θ_{−L} with (C′, c′).
- **Theorem 1 is close to tautological given the semantics; weak constant.** Agreed. The paper calls it an exponent statement, gives the constant (26 against 2,420), and now states that it needs γ = 0 (Remark 4).
- **τ < 1 not needed when ρ < 1.** Fixed: Corollary 1 now covers τ ∈ [0,1] and notes that only 1 − ρτ > 0 is used.
- **Proposition 1(c) overstated.** Rewritten: both families incur false flags growing with Δ up to polylog factors; the difference is not an exponent, and false flags are not costed.

### Reproduction notes (Section 2 of the review)

1. "56/56" → "54/54 finite budgets; 2 of 56 settings have no window design within the search" (Section 6.1).
2. and 3. Grid dependence is now stated in Section 3.4 with the three values of the same cell (28,272 T1; 28,282 S2; 28,320 U2), and window budgets from the 160-point grid are flagged under Table 5 (up to 3%).

### Minor issues

1. 54/54: fixed.
2. Table 1 vs Tables 2/6 values: explained (Section 3.4).
3. Abstract attributions and order: the abstract now lists the regimes with Theorems 1, 3, Corollary 1, 2 (regime 1), 4 (regime 2), 5 (regime 3), and Propositions 1–2.
4. "t-th moment" phrase removed; Proposition 1(c) gives the Σ C(s_j, t) f^t statement.
5. Sign test: the abstract and Section 6.7 now say "one-sided lineage-level sign test p < 0.05 on three of five" and give p = 0.063 for MMLU and ARC.
6. τ < 1: fixed.
7. Appendix A: fixed.
8. Reviewer scores removed from the paper.
9. `experiments_r3.py` docstring numbering and the code README title fixed; README documents `experiments_r4.py`.
10. Proposition 1(c): false flags not costed, stated.
11. Number of generations: Section 6.6 (U5).

### Reference checks

- **Brown-Cohen, Irving & Piliouras (2025).** We checked the arXiv listing by web search: the author list is Jonah Brown-Cohen, Geoffrey Irving and Georgios Piliouras. We kept the three-author entry.
- **Jha (2026).** We could confirm the title and the skill-versus-lineage finding but not the clause "correlation-weighted panels did not beat the best single monitor out of sample" from accessible text. We removed that clause and now describe the paper only by its title claims (skill, not lineage, governs agreement; decorrelation is not complementarity).
- **Overman & Bayati (2026).** "PMLR 306" could not be verified and is removed; the ICML 2026 venue and arXiv number are kept.
- No new references were added. The classical facts used in the new proofs (Gaussian tail asymptotics, Laplace's principle, Slepian's inequality, the Gamma-frailty Laplace transform) are proved or stated inline.

### Path to 7+ items

1. γ > 0 theorem and intermediate semantics: done (Theorem 4, Corollary 2, Remarks 3–4).
2. A crude measurement of τ or γ: **not done.** It requires running open-weight models as monitors and attackers, which we could not do here (no GPU, no model API). Section 7 now gives a concrete protocol for γ̂, κ̂ and τ̂, and prediction P3 makes Theorem 4 testable with such a measurement. This remains the main gap.
3. Compromised intermediate levels or a strict-success exponent: both done (Table 6, Theorem 5).

---

## 3 Files

- Paper: `paper.md` (rewritten).
- New code: `code/experiments_r4.py` (U1–U6).
- New outputs: `results/r4_u1_horizon_per_level.json`, `r4_u2_horizon_budgets.json`, `r4_u3_objective.json`, `r4_u3b_conditional.json`, `r4_u4_copula.json`, `r4_u5_generation_cost.json`, `r4_u6_degenerate.json`, `r4_run_log.json`, `r4_run_u2.log`, `fig_r4_horizon.png`.
