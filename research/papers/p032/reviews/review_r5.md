# Review (Round 5): "What Nested Scalable Oversight Costs Under Correlated Errors: Near-Linear Windows for the Final Model, a Collusion Horizon for Panels, and a Universal Correlation Penalty for Trusting Every Generation"

Reviewer role: independent area-chair-level reviewer. I read the round-1 to round-4 reviews and responses to check whether earlier issues are resolved. The judgement and scores are my own and are based on the current paper, code and outputs. I reran all of the round-4 code (U1 to U6), wrote two independent checks of the new γ > 0 computations, checked the new proofs line by line, and spot-checked eight references by web search.

## 1. Summary

The paper keeps the Engels et al. (2025) Elo Guard/Houdini step game and the two-factor Gaussian copula from round 4 (persistent stealth share τ, a fresh per-level factor, and a copy factor with ρ_s ≥ ρ). It reorganises the results into three regimes:

1. **Target success, γ = 0** (unchanged from round 4). There is a linear floor for every design (Thm 1). Windows cost O(Δ log²) (Thm 3, Cor 1). Panels cost Δ^{1/(1−ρ_sc)} (Thm 2).
2. **Target success, γ > 0 (new).** A uniform panel ladder needs r\* = γ^{−x(ρ_s)+o(1)} copies per level, with x(ρ) = ρ for ρ ≤ ½ and 1/(4(1−ρ)) for ρ ≥ ½ (Thm 4, via the Laplace-type Lemma A1). Corollary 2 caps the panel penalty at min(Δ^{ρ_s/(1−ρ_s)}, γ^{−x}). Remark 3 adds a restoration probability κ. Remark 4 notes that under γ > 0 the cheapest design is not a ladder.
3. **Strict success (new).** Every design needs Δ^{1/(1−ρ_c)−o(1)}, and panels attain this when ρ_s = ρ (Thm 5).

The round also adds Lemma 2 (monotonicity in γ), a corrected Prop 1(b), Prop 2 (copula robustness: window results need only vanishing joint misses; t copulas keep the Gaussian exponent; frailty copulas change it), a count of compromised intermediate generations, and a generation-cost study.

## 2. Reproduction

I copied `code/`, `data/` and the r2/r3 JSON inputs to a scratch directory and ran `experiments_r4.py U1 U4 U3b U6 U5`, then `U3` and `U2`.

| run | my wall time | result vs shipped output |
|---|---|---|
| U1 | 5 s | `r4_u1_horizon_per_level.json` byte-identical |
| U3 | ~170 s | `r4_u3_objective.json` byte-identical |
| U3b | <1 s | `r4_u3b_conditional.json` byte-identical |
| U4 | 2 s | `r4_u4_copula.json` byte-identical |
| U5 | 20 s | `r4_u5_generation_cost.json` byte-identical |
| U6 | <1 s | `r4_u6_degenerate.json` byte-identical |
| U2 | 1,048 s | `r4_u2_horizon_budgets.json` byte-identical |

**Independent checks (no shared code).**
- *Chain-r with γ > 0.* I wrote a direct Monte Carlo simulator of the latent model (200,000 runs; ρ_s = 0.5, q = 0.2966, γ = 0.01, r = 21, n = 60). It gives P(target compromised) = 0.0963 ± 0.0007. The paper's closed form (1) gives 0.0963.
- *Remark 4 / U6.* By Monte Carlo over the common factor, s = 1,203 copies at γ = 0.1 give an all-miss probability of 0.1001, and s = 1,100 give 0.1046. At γ = 0.01, s = 438,626 gives 0.1001. These agree with the paper.

**Numbers in the paper checked against outputs.** All of the following match:
- Table 4, every cell: r\* values, fitted exponents 0.25/0.35/0.43/0.54/0.87, local exponents 0.23/0.38/0.47/0.60/0.95, the ρ_s = 0.25 range 0.226–0.268, and the e(x) check "within 0.03" (the largest deviation is 0.030).
- Table 5, every cell: ratios, panel B at 409,600, slopes, r at 409,600, and the three saturation-ratio pairs. The horizon claims (first ≥ 10% drop at 1,600 / 6,400 / 12,800 / 204,800, and 1% at 10⁻⁸) also match; I recomputed them from `B_panel`.
- Table 6, every cell, and the "one in eighteen" and "marginal compromise about 0.2" statements.
- The U5 ratio table, the k = 10 boundary note, and "2.4× cheaper".
- The U4 local exponents 1.20/1.19/1.15/1.09.
- The window strict-success infeasibility bound (1 − q(0⁺) = 0.849).
- The grid-dependence note (28,272 / 28,282 / 28,320).

One small provenance gap. The saturation exponents quoted in §6.3 and the abstract (r ∝ γ^{−0.39}, per-Elo budget ∝ γ^{−0.42}, fitted over γ ∈ [10⁻⁴, 10⁻¹]) are not the values stored in the output. `r4_u2_horizon_budgets.json` stores `saturation_exponent_r = 0.318` and `saturation_exponent_B_per_elo = 0.339`, fitted over all γ > 0 including the unsaturated 10⁻⁶ and 10⁻⁸. I recomputed 0.392 and 0.423 by hand from the stored r and B, so the paper's numbers are correct. But the Reproducibility claim that "every number ... comes from these scripts' outputs" is not literally true here. The JSON field is also misleading, because it fits points that have not saturated.

**No unbacked or mismatched result was found.** Reproducibility remains exemplary.

## 3. Proof check

**Lemma 2 (monotonicity in γ).** Correct for t = 1, c = 1. The key inequality: a trusted instance's detection threshold θ satisfies Φ(θ) = p ≥ γ′p ≥ γp. So, coupled through the same latents, the set of detecting instances is pointwise larger under the larger trusted set and the larger γ.

**Lemma A1.** Correct. I re-derived it.
- Writing Z = −v√(2ℓ), the exponent is F(v) = v² + ((1−√ρ v)²/(1−ρ) − x)₊.
- The unconstrained part g(v) is convex with minimiser √ρ and value 1 − x.
- The breakpoint is v_b = (1 − √((1−ρ)x))/√ρ, and the three cases follow.
- The Z ≥ 0 contribution is dominated as claimed.

**Theorem 4.**
- (a) and (b) follow directly from the two-state chain formula (1).
- (c): f(x) = αx − e(x) is strictly increasing with f(0) = −1. For ρ ≤ ½ the root is x = ρ (it lies on the branch x ≤ 1 − ρ). For ρ ≥ ½ the substitution u = √((1−ρ)x) gives u² = (1 − u)², so u = ½ and x = 1/(4(1−ρ)), with consistency exactly when ρ ≥ ½.
- Correct. The numerical slow approach from below (0.47 vs 0.5 at γ = 10⁻²⁴; 0.232 vs 0.25 at ρ_s = 0.25) is consistent with polylog corrections in Lemma 1.

**Corollary 2.** The upper bound on panels is fine. The sentence "Window budgets are at least linear in the number of levels ... so beyond the horizon the panel/window ratio is bounded by γ^{−x}" needs a lower bound on window budgets that is linear in Δ. For γ > 0 that bound does not exist: Theorem 1 needs γ = 0, Remark 4 says so, and see M1 below. As stated, the ratio cap is proved only for window ladders constrained to a fixed step, not for windows in general. Please restate it with that restriction.

**Theorem 5.** Correct. On the all-trusted path every overseer of j is trusted. Given W, the latents of j are fresh, including V_{ij}, which is indexed by target. Pairwise correlations are ≥ ρ_c and marginals are ≥ q_w(d_j^min). Slepian plus marginal monotonicity gives the product bound. The largest-step/Jensen argument of Theorem 2 then goes through because max d_j^min ≥ max step ≥ Δ/n. The condition ρ_c ∈ (0,1) implicitly requires τ < 1; say so. This is a light extension of Theorem 2, but it is the right statement and it cleanly explains the round-1 small-budget strict-success results.

**Proposition 1(b), corrected proof.** The round-4 gap is fixed.
- Seeding each of the first k levels with K level-0 copies makes them guarded by construction.
- The first unguarded level has ≥ k − K + 1 compromised, guarded predecessors in its window.
- The adapted-indicator argument and the union over n · C(k, K−1) subsets are correct.
- The escape bound uses only marginal monotonicity of "fewer than t detect" and exact equicorrelation within the chosen K-subsets, so it avoids the earlier non-orthant Slepian step. Correct.

**Proposition 2.**
- (b) The sandwich M_r(½, ρ) ≥ M^{(t)} ≥ P(S ≤ ν)·M_r(Φ̄(θ_t), ρ) is correct and neat.
- (c) The Gamma-frailty Laplace transform is correct, and so is the panel exponent 1 + θ_c.
- (a) is slightly overstated. Theorem 3 and Corollary 1(a) use the Gaussian structure of the persistent factor: conditioning on W shifts the marginals and leaves a one-factor model. For τ > 0 under a general copula this decomposition is not available. Restrict (a) to τ = 0, or say what structure is assumed for persistence.

**Remarks 3 and 4: an error (see M1).**

## 4. Main concerns

### M1. Remarks 3 and 4 are wrong as stated, and regime 2 is more degenerate than the paper says. (major)

Remark 4 claims that under γ > 0 "the cheapest design in the model" is to leave every intermediate level unchecked and certify the target with s copies of the level below it: s = 1,203 at γ = 0.1 and 4.4·10⁵ at γ = 0.01. It also says "panel ladders exceed [the latter] only beyond Δ ≈ 3·10⁶". Remark 3 then presents a restoration probability κ < 1 as an intermediate semantics, under which "the knife edge is in κγ".

Both remarks miss a much cheaper Δ-independent design:
- Leave the bottom of the gap unchecked: one unchecked, compromised generation placed just below the target.
- Above it, run a **short uniform panel ladder of m levels at a tiny step d**, ending at the target.
- Starting from the compromised state, the two-state chain (1) gives P(target C) = π + (1−π)(1−μ−a)^m with π = μ/(μ+a).
- This reaches ≤ ε with m = O(1/a) levels.
- The cost m·r does not depend on Δ, and level positions are free in the model.

Using the paper's own functions (`joint_miss_equal`, `recover_prob`; balanced game β = −300, ρ_s = 0.5, ε = 0.1, d ∈ {1, 10, 50, 150} Elo), I get:

| γ | κ | cheapest such design (cost; d, r, m) |
|---|---|---|
| 0.1 | 1 | **48** (d = 1, r = 6, m = 8) |
| 0.1 | 0.5 | 119 |
| 0.01 | 1 | **480** (d = 1, r = 15, m = 32) |
| 0.01 | 0.5 | 1,080 |

Consequences:
- At γ = 0.01 the cheapest design costs about 480 calls for every Δ, roughly 900× less than Remark 4's 4.4·10⁵. It is cheaper than the panel ladder from Δ = 6,400 (874) and cheaper than both ladders from Δ = 12,800 (panels 1,764, windows 898). At γ = 0.1, 48 calls beat every ladder from Δ ≈ 1,600 onward.
- The "Δ ≈ 3·10⁶" statement and the word "cheapest" are therefore wrong.
- **Remark 3 does not rescue the semantics.** For any κγ > 0 the same construction gives B_opt = O(1) in Δ. κ only rescales a, exactly as Remark 3 itself says. So the degeneracy is not specific to trust-restoring flags; it holds whenever compromised overseers can restore trust with positive probability.

This matters for the paper's framing. The title advertises "a collusion horizon for panels" as one of three headline results. But in the γ > 0 model, the ladder families that Theorem 4 and Corollary 2 compare are dominated by orders of magnitude by a design that ignores almost the whole gap. Theorem 4 is a correct statement about uniform panel ladders that oversee every generation. Its relevance depends entirely on an external requirement that every generation be overseen, which the target-success objective does not impose. The honest framing is:
- regime 2 compares ladder protocols under an assumption that every generation is checked;
- the target-success-with-γ > 0 model does not describe certification for **any** κγ > 0;
- the only certification-relevant regimes in the paper are γ = 0 and strict success.

Required:
1. Correct Remark 4 (the claim of cheapest design and the Δ ≈ 3·10⁶ statement).
2. Correct Remark 3 (κ < 1 does not remove the degeneracy).
3. Restate Corollary 2 for fixed-step ladders.
4. Demote regime 2 accordingly in the title and abstract.

### M2. Still no measurement of τ or γ. (major for significance)

This was the main path-to-7 item in rounds 3 and 4 and it is still undone. The authors explain that they had no model access. Section 7 now gives a concrete protocol and falsifiable predictions, which I credit. But every recommendation in the paper remains conditional on two unmeasured parameters, and one of them (γ) decides which regime applies. With M1, γ > 0 also makes the target-success model degenerate. So the practical message reduces to this: under full collusion, windows are near-optimal for the final model at the cost of about 6–12% compromised intermediate generations; under strict success, nothing beats panels. The second statement is close to what one would guess.

### M3. Practical regime and asymptotics. (moderate)

The separations are asymptotic, with slowly converging o(1) terms. Two examples: the local exponent at ρ_s = 0.5 is 0.47 against 0.5 at γ = 10⁻²⁴, and the Lemma 1 local exponent is 1.31 against 1 at r ≈ 10⁶.
- On the Engels et al. fitted games (Δ ≤ 1,600) the window advantage is at most 4.4×, and only as an upper bound.
- With a generation cost G ≥ 100 calls, windows lose their advantage over the computed range (U5).

The "horizon moves 10× per 100× in γ" test rests on three points on a doubling grid (observed factors 8× and 16×). Given U1's local exponent of about 0.43 in that γ range, the prediction at these γ is closer to 7× than 10×. The text should not present this as a confirmation of the limiting γ^{−1/2}.

### M4. Mathematical depth and novelty. (moderate)

- Theorem 4 / Lemma A1 is the most substantive new mathematics in the paper. It is a clean Laplace computation with a genuine phase change at ρ_s = ½, and I found it correct.
- Theorem 5 is Theorem 2's argument with Slepian.
- Proposition 2 is short sandwich arguments.

Novelty relative to Engels et al. and to the within-step multi-monitor literature (Koran, Jha, Zanolini, Overman & Bayati, Ctrl-Z) remains real but moderate. My search found no prior budget–gap scaling analysis of multi-generation NSO with correlated overseers.

## 5. Status of round-4 issues

| Round-4 item | Status |
|---|---|
| M1 γ = 0 knife edge; γ > 0 theorem | **Partly resolved.** Theorem 4 is correct and new. But the accompanying Remarks 3–4 are wrong in a way that further weakens regime 2 (M1 above). |
| M2 target-only objective | **Resolved.** Theorem 5, Table 6, and the title and abstract now state the objective. |
| M3 practical regime; generation counts | **Resolved as reporting** (U5); the substance remains (M3). |
| M4 Gaussian copula | **Largely resolved** (Prop 2). Part (a) is overstated for τ > 0. |
| M5 Prop 1(b) gap | **Resolved.** |
| 56/56; sign test; abstract attributions; reviewer scores in §1 | Resolved. However, §6.1 now cites "the round-4 reviewer's independent simulator", Prop 1(b) says "corrects a gap in our previous version", and §1 refers to "our earlier analysis". References to the review process do not belong in a submitted paper. |
| Appendix A cosmetic fixes; τ < 1; Prop 1(c) framing | Resolved. |
| Reference checks (Jha clause; Overman PMLR; Brown-Cohen authors) | Resolved. |
| Measure τ or γ | **Not done.** |

## 6. Reference spot-check (web search)

| Reference | Result |
|---|---|
| Jha (2026), arXiv:2608.16190, "Decorrelation is not complementarity: Skill, not lineage, governs trusted-monitor ensembles" | Exists; sole author; title exact. 24 open-weight monitors; skill, not lineage, governs agreement; cross-lineage panels detect no better. The paper's revised description is accurate. |
| Koran, Yun, Tetef, Arnav & Bernabeu-Pérez (2026), arXiv:2605.15377 | Exists; title and authors match. A diverse 3-monitor ensemble beats 3 identical monitors (13% vs 5.5% pAUC gain). Note: all 12 monitors are built from one base model (GPT-4.1-mini), so "diversity" means construction diversity. The paper's one-line description is accurate. The work also appears at ICML 2026, which could be cited. |
| Zanolini (2026), arXiv:2610.29178, "Correlated failures of AI approval monitors" | Exists; sole author. Fail-prone systems; count independent evidence sources, not votes. Accurate. |
| Overman & Bayati (2026), "Calibrating conservatism for scalable oversight", arXiv:2605.28807 | Exists. Calibrated Collective Oversight aggregates auxiliary overseers into a conservatism penalty, calibrated online via conformal decision theory. Accurate. |
| Engels, Baek, Kantamneni & Tegmark (2025), arXiv:2504.18530, NeurIPS 2025 | Exists (NeurIPS 2025 poster confirmed); described accurately. |
| Chiang & Niu (1981), IEEE Trans. Reliability R-30(1):87–89 | Exists; bibliographic details correct. |
| Fu & Koutras (1994), JASA 89:1050–1058 | Exists; correct. |
| Ladha (1992), AJPS 36(3):617–634 | Exists (a 1991 working-paper version is also indexed); correct. |

No reference was added this round. No nonexistent or misdescribed reference was found.

## 7. Statistics, baselines, ablations

- The computations are exact (DP and quadrature), validated by Monte Carlo by the authors and now by me for both the γ > 0 chain and the Remark 4 design.
- Ablations over γ (six values), ρ_s, τ, t, f, G and copula family are thorough.
- Slopes and exponents are deterministic but grid-dependent at about 1%; this is disclosed.
- **Missing baseline.** Under γ > 0, the Δ-independent short-ladder design above should be the reference point. Without it, Table 5 and Corollary 2 compare designs that are not near-optimal in the model being analysed.
- The public-data section is unchanged; cluster-aware tests are present.

## 8. Minor issues

1. Store the saturation exponents actually quoted (fit over γ ∈ [10⁻⁴, 10⁻¹]: 0.392 and 0.423) in `r4_u2_horizon_budgets.json`, or label the stored all-γ fit.
2. Corollary 2: restrict the ratio cap to fixed-step window ladders.
3. Theorem 5: state τ < 1 (needed for ρ_c > 0).
4. Proposition 2(a): restrict to τ = 0 or specify how persistence is modelled outside the Gaussian case.
5. §6.3: "matching n_γ ∝ γ^{−1/2}" overstates a three-point, doubling-grid test. Compare it with the finite-γ exponent of about 0.43 from U1.
6. Remove references to reviewers and previous versions (§1, §6.1, Prop 1(b)).
7. The title is 30 words long. With regime 2 demoted, a shorter title would read better.
8. The `experiments_r4.py` docstring still calls the collusion horizon "Theorem 5" (it is Theorem 4 in the paper).
9. Koran et al. (2026) appears at ICML 2026; cite the venue if it is confirmed.

## 9. Assessment

**Strengths.**
- Exemplary reproducibility. Every round-4 output regenerates byte-for-byte, and two independent checks agree with the new γ > 0 computations.
- New, correct theory:
  - Lemma A1 / Theorem 4 has a genuine phase transition at ρ_s = ½.
  - Theorem 5 settles the strict-success question that earlier rounds left open.
  - The Proposition 1(b) gap is fixed.
- Organising the results by objective × collusion is clarifying, and the reporting of results against the thesis remains unusually honest.

**Weaknesses.**
- Remarks 3–4 are incorrect. The γ > 0 target-success model admits a Δ-independent design about three orders of magnitude cheaper than the one the paper calls cheapest, and it remains degenerate for every κγ > 0. This undercuts one of the three headline results as currently framed.
- There is still no measurement of τ or γ. The practical message depends on γ, and now on whether the target-success model is even meaningful.
- The mathematics is mostly assembled from classical tools.
- The separations live at gaps far beyond the empirically studied range.

The γ = 0 and strict-success results are correct, reproducible and useful. The γ > 0 regime needs to be reframed honestly. Because the error is in a remark and in framing, not in a theorem or a number, I do not treat it as fatal. But it affects a headline claim and must be fixed before acceptance.

## Scores (1–10)

| Criterion | Score |
|---|---|
| Novelty | 6 |
| Rigor | 6.5 |
| Correctness | 6.5 |
| Significance | 5.5 |
| Clarity | 6.5 |
| Reproducibility | 9.5 |
| **Overall** | **6** |

**Decision: major revision** (borderline). The required changes are mostly textual, but they change the claims.

Required:
1. Correct Remark 4 (it does not give the cheapest design; the Δ ≈ 3·10⁶ claim is wrong) and Remark 3 (κ < 1 does not remove the degeneracy). Add the short-top-ladder design as the γ > 0 reference.
2. Reframe regime 2 as a comparison of every-generation ladder protocols, in the title, abstract and §8. State plainly that the target-success model with κγ > 0 does not describe certification.
3. Restrict Corollary 2's ratio cap to fixed-step ladders, and Prop 2(a) to τ = 0.
4. Fix the provenance of the 0.39/0.42 exponents and remove references to the review process.

**Path to 7+.**
1. A crude measurement of γ (or τ) with open-weight monitors, using the protocol in §7.
2. A γ > 0 semantics in which certification is non-degenerate. For example, charge compromised intermediate generations through the objective (as in regime 3), or require every generation to be overseen; then prove the horizon result for the optimum over all designs in that semantics.
