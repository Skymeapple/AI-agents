# Review (Round 4): "Budget Exponents for Nested Scalable Oversight: Cross-Generation Windows Are Near-Optimal, Correlated Same-Generation Panels Are Not, and Persistent Stealth Shrinks but Does Not Close the Gap"

Reviewer role: independent area-chair-level reviewer. I read the round-1 to round-3 reviews and responses to check whether earlier issues are resolved. The judgement and scores below are my own, based on the current paper, code and outputs. I reran the round-3/4 code, wrote an independent Monte Carlo simulator for the new two-factor model, checked every proof, and spot-checked references by web search.

## 1. Summary

The paper keeps the Engels et al. (2025) Elo Guard/Houdini step game and asks how the minimal oversight budget for target success 1 − ε scales with the capability gap Δ, comparing same-generation panels (r copies of level j−1 check level j) and cross-generation windows (the k previous generations check level j). The round-4 version replaces the round-3 assumption of fresh per-level stealth with a two-factor Gaussian copula: a persistent stealth factor W (share τ) common to every level, a fresh per-level factor, and a copy factor (ρ_s ≥ ρ). Escaped models fully collude (γ = 0).

New or substantially revised results:
- **Theorem 1.** Every γ = 0 design needs Ω(Δ) oversight calls (path-counting argument).
- **Theorem 2.** Panels need Δ^{1/(1−ρ_sc)+o(1)}, ρ_sc = (ρ_s − ρτ)/(1 − ρτ), now with per-level panel sizes.
- **Theorem 3 / Corollary 1.** Windows need O(Δ log²(Δ/ε)) for every τ < 1, so they are optimal up to log²; the separation exponent is (ρ_s − ρτ)/(1 − ρ_s).
- **Proposition 1.** Fixed t-of-s thresholds do not change exponents; independent false alarms scale with checks per level.
- **T1–T7 computations**: two-factor budgets with panels to Δ = 409,600; thresholds and false alarms; partial collusion γ ∈ {0.01, 0.1}; wider window search on fitted games.
- Public-data section with cluster-aware lineage inference and decay-form fits; Kim et al. (2025) now cited.

## 2. Reproduction

I copied `code/` and `data/` (plus the round-2 JSON inputs that T3/T5 read) to a scratch directory and ran `experiments_r3.py T3 T4 T6 T1 T7 T2 T5` and `public_data_r3.py`.

| run | wall time (mine) | result vs shipped output |
|---|---|---|
| T3 | <1 s | `r3_t3_lower_bound.json` byte-identical |
| T4 | <1 s | `r3_t4_lemma_upper.json` byte-identical |
| T6 | 28 s | `r3_t6_gamma.json` byte-identical |
| T1 | 231 s | `summary` identical (every budget, k, ratio and slope) |
| T7 | 641 s | `summary` and all window optima identical |
| T2 | 348 s | `summary` and all designs identical |
| T5 | 677 s | all widened-window optima identical; quadrature check 4.6·10⁻¹³ |
| public_data_r3 | 412 s | `r3_public.json` identical in every field |

**Independent check of the new two-factor model.** I wrote my own Monte Carlo simulator from the model definition in §3.3 (200,000 runs per configuration; balanced Elo game m = 1, β = −300, ρ = ρ_s = 0.5), sharing no code with the authors:

| design (Δ = 1,600) | paper's optimum | my S_target | one step cheaper |
|---|---|---|---|
| window, τ = 0.6, n = 35, k = 5 (B = 165) | ≥ 0.9 | 0.9005 ± 0.0007 | n = 34: 0.8981 ± 0.0007 (fails) |
| window, τ = 0.9, n = 36, k = 6 (B = 201) | ≥ 0.9 | 0.9010 ± 0.0007 | |
| panel, τ = 0.9, n = 8, r = 13 (B = 104) | ≥ 0.9 | 0.9015 ± 0.0007 | r = 12: 0.8913 ± 0.0007 (fails) |
| panel, τ = 0.6, n = 8, r = 18 (B = 144) | ≥ 0.9 | 0.9005 ± 0.0007 | |

The two-factor DP and chain-r computations agree with an independent simulator exactly at the 0.9 threshold.

**Numbers in the paper checked against the outputs.** All of the following match:
- Table 2 (every cell), the ratios 11.7 / 5.6 / 2.2 / 0.74, panel slopes 1.78 / 1.67 / 1.47 / 1.23, window slopes 1.13–1.20, the crossovers (~600, ~1,000, ~2,400 by log-interpolation; > 25,600 at τ = 0.9), "about 1.75×" (0.42 → 0.74), window k 5 → 7.
- Table 6 (every B and every false-flag value), slopes 1.13 / 1.79 / 1.08 / 1.78, k = 7–9 and r = 278.
- The partial-collusion table and slopes (1.04/1.03, 1.00/1.02).
- Table 3 and its * / † marks against `r3_t5_wider_window.json` (11 of 16 cells improved; 6 of 7 finite Wargames window entries at k = 12; Wargames ρ = 0.5, Δ = 200 infeasible).
- T4: 62 points, 1.7–4.8× at ρ ≥ 0.75, 10–66× at ρ = 0.5.
- Theorem 1's "B ≥ 26 at Δ = 25,600" (26.2).
- Table 5 CIs and RSS ratios; Finding 2's differences, permutation p, null 97.5% quantiles, lineage counts and sign-test p-values; dedup results.
- Table 1 against `r2_s2_scaling.json` (spot-checked; previously fully verified by the round-3 reviewer).

**No unbacked number was found.** Small accuracy issues:
1. §6.1 says Theorem 1's bound is below every computed window budget "56/56 settings". Two of the 56 rows have B_window = ∞ (no window found, β = −200, ρ = 0.75); the check covers 54 finite budgets.
2. The ρ = 0.5, τ = 0, Δ = 25,600 panel budget is 28,282 in Table 1 (S2 grid) and 28,272 in Tables 2 and 6 (T1 grid). Both are correct for their grids, but the same quantity appears with two values without comment; the 409,600 runs were also not compared against S2 at smaller Δ in the text.
3. T6's γ = 0 panel budgets (2,394 at 6,400; 8,232 at 12,800) differ slightly from T1's (2,378; 8,256) for the same reason (different n-grids). Harmless, but it confirms that "minimal" budgets are grid-dependent at the ~1% level.

Reproducibility remains exemplary.

## 3. Proof check

**Conditioning lemma (§3.3).** Correct. Given W = w the residual has variance 1 − ρτ; normalising gives the stated q_w, ρ_c = ρ(1−τ)/(1−ρτ) and ρ_sc. Latents of different targets are independent given W.

**Appendix A, uniform tail.** Correct, with one cosmetic point: the inequality p_w(d) ≤ Φ(θ(d) + aL) is stated for all d, but dividing by b < 1 only preserves it when θ + aL < 0. The proof only uses it in the regime |θ| ≥ 2aL with θ < 0, where it holds. The constant chain (ln(1/p) ≤ θ² for |θ| ≥ 3; θ + aL ≤ θ/2; Φ(θ/2) ≤ e^{−θ²/8}) checks out.

**Theorem 1 (i).** Correct. With γ = 0 and trust conferred only by a trusted detection, target trust implies a path 0 = i₀ < … < i_m = n of detections; edge events concern distinct targets and are independent under τ = 0; Σ_paths ∏ C w_e ≤ ∏_j(1 + C s_j) ≤ e^{CB}. **(ii)** Correct: S ≤ (1−ε)/2 + sup_{w ≥ −L} S(w), then (i) conditionally with (C′, c′).

Comment: the theorem is a statement about the model's semantics, in which a level can become trusted *only* by being detected. It is therefore close to tautological once that semantics is accepted, and its constant is extremely weak (26 versus 2,420). It is still the right ingredient for the "optimal up to log²" statement, and the paper is honest that it is an exponent statement.

**Theorem 2.** Correct. Lower bound: conditioning at w = −L with P(W ≥ −L) ≥ ½ gives 1 − S(−L) ≤ 2ε; the largest-step case gives r* ≥ exp(c″Δ^δ); in the many-levels case the bounded number N₀ of small-r levels, convexity of x^{−α−δ′} and Jensen give B ≥ n′^{1+1/(α+δ′)}(2ε′)^{−1/(α+δ′)}. Per-level r_j is now covered, resolving the round-3 scope note. Upper bound with unit steps at w_ε is fine. ε ≤ 1/40 is used (2ε′ ≤ 1/10). One small gap: the largest-step bound uses θ(d*)² ≥ cd* − ln C for the *unconditional* curve, but the quantity is evaluated at q_{−L}; the Appendix A constants (c′, C′) should be used there. Cosmetic.

**Theorem 3.** Correct, and the round-3 concern is fixed: the adapted indicators X′_j are defined, and the absorption argument is valid (at the first time k consecutive levels are C, level j−k is T, so each of those k levels had a trusted overseer in its window). The final term uses monotonicity of the one-factor orthant probability.

**Corollary 1(a), (b).** Correct for fixed ε. The key observation (only W ≤ w_ε matters for fixed ε, and conditioning on that range shifts every miss curve by a bounded amount) is right and simple. Small over-restriction: nothing in Theorem 3 or Corollary 1(a) needs τ < 1 when ρ < 1 (1 − ρτ > 0 suffices); at τ = 1, ρ_c = 0 and windows are even easier.

**Proposition 1(b): gap.** The proof defines a level as *guarded* if its window holds ≥ K trusted instances and argues that "the first unguarded level requires k−K+1 guarded escapes among k consecutive levels". But the seeded early levels j < K have at most j + t − 1 instances and are therefore *unguarded by definition*; their escape probability is P(fewer than t of the seeded instances detect), which is a constant (e.g. 1 − P(both of two level-0 copies detect) at j = 1), not ≤ η. As written, "the first unguarded level" is level 1 and the union bound does not apply to windows that straddle the seeded block. The claim is very likely still true (early escape probabilities decay quickly as the window fills, so for k ≫ K the probability of k−K+1 escapes in any early window is small), but the proof needs a separate bound for windows that include seeded levels. The T2 numbers are computed exactly and are unaffected.

**Proposition 1(c).** The counting is correct, but the framing overstates it. Both families incur Θ̃(Δ) false flags: windows ≈ n_w·min(1, C(k,t)f^t) with n_w = Θ(Δ log Δ), panels ≈ n_p·P(Bin(r,f) ≥ t) → n_p with n_p = Θ(Δ). The difference is polylog/constant, not an exponent, and the false flags themselves are not costed in the objective. "Reinforce rather than reverse the ordering" is fair for the counts; the abstract phrase "scale with the budget's t-th moment" is loose.

**Theorem 4.** Correct; wording fixed since round 3.

**Overall.** The theory is correct apart from the Proposition 1(b) gap. It is cleanly assembled from classical pieces (Gaussian tails, orthant monotonicity/Slepian, run and union bounds, a path-counting union bound), which the authors acknowledge. The two-factor extension is the main intellectual step this round and it is genuinely clarifying: persistence acts as a common shift that costs windows only an ε-dependent constant, while it *lowers* the effective copy correlation of panels.

## 4. Main concerns

### M1. The exponent separation is a knife-edge property of full collusion (γ = 0).
The authors' own T6/T7 show that with γ = 0.01, i.e. an escaped overseer retaining 1% of honest detection, the panel slope drops from 1.79 to 1.04 and both families are linear over the computed range; at γ = 0.1 panels are slightly *cheaper* than windows. The headline result therefore holds only when escaped models detect essentially nothing (the paper says "well below 1/Δ"). The paper now states this prominently (abstract, §4.7, Limitations), which I credit. But it means the title's "Correlated Same-Generation Panels Are Not [near-optimal]" is a statement about a measure-zero corner of the γ parameter, and the practical question "which topology?" reduces to constant factors (≈ 2× in favour of windows at γ = 0.01) whenever γ > 0. There is also no γ > 0 theorem: the linearity for γ > 0 is numerical only.

A related modelling point deserves discussion: with γ > 0, a *compromised* overseer that flags a successor makes that successor *trusted*. That is what makes chains recoverable and all designs linear. It is a strong (optimistic) semantics, and it is the opposite of the pessimistic γ = 0 semantics; the paper's conclusions swing between the two. A model in which a correction ordered by a compromised overseer does not restore trust would be a natural middle case.

### M2. Objective: target-only success.
All exponent results concern P(final model trustworthy) while intermediate escaped models are simply outvoted and left in place. The retained small-budget study shows that on strict success panels win essentially always. For NSO as a deployment pipeline (intermediate generations are deployed as overseers and products), compromised intermediate generations are themselves a hazard. The paper lists this in "When panels are the right choice", but the abstract and title do not qualify the objective. A one-line statement of the objective in the title or first abstract sentence, and a short analysis of the expected number of compromised intermediate levels under the optimal window design, would help.

### M3. Practical regime.
The separation is an asymptotic statement and the computations bear this out:
- In the balanced game at ρ = 0.5 the crossover is Δ ≈ 600 (τ = 0), 1,000 (τ = 0.3), 2,400 (τ = 0.6) and beyond 25,600 (τ = 0.9).
- On the Engels et al. fitted games (Δ ≤ 1,600), the window advantage at ρ = 0.5 is at most 4.4× (Wargames, with six entries only upper bounds at k = 12), panels win at the smallest gaps, panels win everywhere at ρ = 0, and Backdoor Code is ceiling-limited for every design.
- Window optima at large Δ have hundreds of generations (n = 486 at Δ = 25,600), each a separately trained model, while panels use far fewer generations (n = 186). The cost metric counts oversight calls only; if generations are the expensive resource the comparison changes. This should be at least discussed.

τ is unmeasured, and the paper's own statement is that τ decides *where* windows overtake panels. So the practical recommendation remains conditional on two unmeasured quantities (τ, γ), the second of which is decisive.

### M4. Gaussian copula.
Lemma 1's polynomial decay, and hence the panel exponent 1/(1−ρ_sc), is a Gaussian-tail property. Under tail-dependent copulas (t, Clayton), M_r can floor at a positive constant and panels can become infeasible rather than polynomial; under lighter tail dependence they become near-linear. The public data cannot distinguish the decay forms once near-universal failures are removed (RSS ratios 0.78 and 0.94 on HellaSwag and Winogrande). The paper acknowledges this, but it means the specific exponent (ρ_s − ρτ)/(1 − ρ_s) is a property of the chosen copula, not of NSO. A one-paragraph robustness remark (e.g. what the window argument needs: only M_K → 0 as K → ∞, which holds for any copula without a positive all-miss atom; what the panel argument needs) would clarify which conclusions are copula-robust. My reading is that "windows are near-optimal" is robust and the panel exponent is not.

### M5. Proposition 1(b) proof gap (see §3). Needs a fix, not a new idea.

## 5. Status of round-3 issues

| Round-3 item | Status |
|---|---|
| M1: separation rests on fresh stealth; no theory for τ > 0 | **Resolved.** Two-factor theory (Theorems 2, 3, Corollary 1) and T1 out to Δ = 409,600. The round-3 conjecture that windows become super-linear is correctly refuted for fixed ε. Verified independently (§2). |
| M2: thresholds, false alarms, objective | **Largely resolved.** Proposition 1 and T2; caveats moved up. Prop 1(b) proof has a gap; strict-success objective remains unqualified in the title (M2 above). |
| M3: practical regime; "from below" sentence | **Resolved** in wording; the substantive concern remains (M3 above). |
| M4.1: cite Kim et al. (2025) | **Resolved.** Cited correctly and Finding 2 positioned as a replication. |
| M4.2: clustered inference for lineage | **Resolved.** Permutation over lineage labels and lineage-level sign test. Note: the sign test gives p = 0.063 on MMLU and ARC (one-sided, 6/7), so the abstract's "survives ... a lineage-level sign test" is true for three of five benchmarks only; say so, and state that the sign test is one-sided. |
| M4.3: polynomial vs geometric not tested | **Resolved** honestly: the decay form is reported as not identified after filtering. |
| M4.4: uncertainty on emp/1F | **Resolved.** Item and item+model bootstraps. |
| M4.5: data do not measure τ | Acknowledged; unchanged (cannot be fixed without model access). |
| M5: selective Table 3 | **Resolved.** All rows, wider search, boundary marks. Verified. |
| Corollary 1 equality | **Resolved** via Theorem 1. |
| Theorem 2 per-level r_j, unused hypothesis | **Resolved.** |
| Theorem 3 adapted indicators | **Resolved.** |
| Theorem 4 wording | **Resolved.** |
| Lemma 1 upper bound check | **Resolved** (T4, reproduced). |
| s5agg infeasible ties; figure reproducibility; Goel umlaut/venue | **Resolved.** |
| Measure τ (path to 7+) | **Not done.** |

## 6. Reference spot-check (web search)

| Reference | Result |
|---|---|
| Kim, Garg, Peng & Garg (2025), ICML, PMLR 267:30038–30066, arXiv:2506.07962 (new) | **Exists; correct.** PMLR page confirms pages; abstract confirms >350 LLMs, two leaderboards plus resume screening, 60% agreement when both err, shared architecture/provider effects, and more accurate models more correlated. Described accurately. |
| Koran, Yun, Tetef, Arnav & Bernabeu-Pérez (2026), arXiv:2605.15377 | **Exists; correct.** Five authors match; diverse 3-monitor ensemble beats three identical monitors on adversarial coding tasks; "diversity not scale". |
| Jha (2026), arXiv:2608.16190 | **Exists; correct** (sole author Anik Jha). 24 open-weight monitors, skill not lineage predicts agreement, cross-lineage panels not better. The specific clause "correlation-weighted panels did not beat the best single monitor out of sample" I could not confirm from the abstract; please check it against the paper text. |
| Overman & Bayati (2026), "Calibrating conservatism for scalable oversight", ICML 2026, arXiv:2605.28807 | **Exists; correct.** ICML 2026 poster confirmed; aggregation of auxiliary overseers into a calibrated conservatism penalty is accurate. "PMLR 306" not verified. |
| Zanolini (2026), arXiv:2610.29178 | **Exists; correct** (sole author). Fail-prone systems, monitors sharing a base model or input fail together, count sources not votes. |
| Bhatt et al. (2025), Ctrl-Z, arXiv:2504.10374 | **Exists; correct.** Eight authors match; resampling protocols added to monitoring. |
| Brown-Cohen, Irving & Piliouras (2025), prover-estimator debate, arXiv:2506.13609 | **Exists; correctly described** (recursive debate avoiding obfuscated arguments). One index lists three additional authors (Chen, Li, Xun), presumably from a later arXiv version; check the author list against the current version. |
| Goel et al. (2025), ICML PMLR 267 | Previously verified; corrections applied. |

No nonexistent or misdescribed reference found. Two minor bibliographic checks requested (Jha clause; Brown-Cohen author list).

## 7. Novelty

I searched for budget–gap scaling analyses of multi-overseer or multi-generation NSO and found none beyond Engels et al. (2025), which treats only chains. Within-step multi-monitor work (Koran, Jha, Zanolini, Overman & Bayati, Ctrl-Z) and empirical error-correlation work (Goel; Kim) are cited and correctly positioned.

What is new and useful: (i) the decomposition of correlation into fresh, persistent and copy components and the result that only the non-persistent copy correlation sets the panel exponent; (ii) the observation that persistent stealth costs windows only an ε-dependent constant; (iii) the near-optimality of windows among all γ = 0 designs. These are clean, quotable design principles for NSO.

What limits novelty: the mathematics is classical and light; the separation is confined to γ = 0 and to the Gaussian copula; the public-data section is mostly a replication. Overall novelty is moderate, somewhat higher than round 3.

## 8. Statistics, baselines and ablations

- Exact DP/quadrature, validated against Monte Carlo by the authors and by me (two-factor model).
- Baselines: chain, panels, windows, hybrids, the universal lower bound and the final-check ceiling. Appropriate.
- Ablations: β, ρ, ρ_s, τ, t, f, γ, A, wider k. Thorough.
- Slopes are reported without uncertainty, but they are deterministic functions of grid optima; their grid sensitivity is ~1% (§2 item 3). Slopes over the four largest gaps are pre-asymptotic, as the paper says.
- Public data: cluster-aware tests now present; the sign test is one-sided and marginal on two benchmarks.
- Missing: a γ > 0 theorem (or at least a bound), a copula-robustness remark, and any count of compromised intermediate levels under the window optimum.

## 9. Minor issues

1. §6.1: "56/56" should be "54/54 finite budgets (2 with no window design found)".
2. Table 1 vs Tables 2/6: 28,282 vs 28,272 for the same cell; add a note on grids.
3. Abstract: Theorem 3 is the finite-n bound; the O(Δ log²) rate is Corollary 1(a). Also the abstract lists theorems in the order 1, 3, 2, 4; renumber or reorder.
4. Abstract: "false alarms scale with the budget's t-th moment" is imprecise; use the Σ C(s_j,t) f^t statement.
5. Abstract: the lineage sign test is significant (one-sided) on three of five benchmarks; p = 0.063 on MMLU and ARC.
6. Theorem 3 / Corollary 1(a): τ < 1 is not needed when ρ < 1.
7. Appendix A: state p_w(d) ≤ Φ(θ + aL) only for θ + aL < 0; use (c′, C′) in the Theorem 2 largest-step bound.
8. §1 "What is new relative to our previous version (whose reviewer scored novelty 5.5 and significance 5)": reviewer scores do not belong in a paper.
9. The `experiments_r3.py` docstring still refers to "Theorem 5" and "Theorem 6" (old numbering); the code README still carries the round-2 title "Correlation Sets the Price ...".
10. Proposition 1(c): note that false flags are not costed in the objective.
11. Discuss the number of model generations required by window optima (n ≈ 486 at Δ = 25,600) versus panels.

## 10. Assessment

**Strengths.**
- The round-3 binding concern (fresh stealth) is answered with correct theory, not just more simulation; persistent stealth turns out to help panels in the exponent and cost windows only a constant, a non-obvious and clean result.
- A universal lower bound makes "windows are near-optimal" a statement about all γ = 0 designs.
- Exemplary reproducibility: every round-3/4 output I regenerated is identical, and an independent simulator agrees with the new two-factor computations at the decision threshold.
- Unusually honest reporting of results against the thesis (γ = 0.01 kills the separation; τ = 0.9 windows still more expensive at Δ = 25,600; decay form not identified; one-factor fit biased on three benchmarks).

**Weaknesses.**
- The polynomial separation is a property of exact full collusion and of Gaussian tails; at γ = 0.01 it is gone. The practical recommendation depends on two unmeasured quantities.
- Target-only objective; strict success favours panels.
- Mathematically light; Proposition 1(b) proof has a gap.
- The separation is visible mainly at gaps far beyond the empirically studied regime.

This is a careful, correct and reproducible model paper whose main insight is now robust to the objection raised last round. Its significance is limited by the γ = 0 knife edge and the absence of any measurement of τ or γ. It is a borderline-to-weak accept at a good venue.

## Scores (1–10)

| Criterion | Score |
|---|---|
| Novelty | 6 |
| Rigor | 7 |
| Correctness | 7.5 |
| Significance | 5.5 |
| Clarity | 7 |
| Reproducibility | 9.5 |
| **Overall** | **6.5** |

**Decision: minor revision.**

Required:
1. Fix the Proposition 1(b) proof for windows that contain seeded levels.
2. Qualify the objective (target-only success) and γ = 0 in the title or first abstract sentence.
3. Correct "56/56", the sign-test statement, and the abstract theorem attributions; remove reviewer scores from §1.
4. Add a short copula-robustness remark separating the copula-robust claim (windows near-optimal) from the copula-specific one (the panel exponent).

**Path to a higher score (7+).**
1. A γ > 0 theorem (even a bound showing the panel/window ratio is O(1) for fixed γ > 0), plus an intermediate correction semantics in which corrections ordered by compromised overseers do not restore trust, to show where between the two extremes the separation lives.
2. A crude measurement of τ or γ on a real oversight-like task (e.g. one fixed monitor against attacks generated by successive open-weight model generations; or the detection rate of a prompted-to-collude monitor). Either number would turn the conditional recommendation into an actionable one.
3. Report the expected number of compromised intermediate levels under optimal windows, or a strict-success exponent, so the objective choice is not decisive.
