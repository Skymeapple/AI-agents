# Review (Round 6): "Trusting Every Generation: Exact Cost Exponents for Nested Scalable Oversight Under Correlated Errors"

Reviewer role: independent area-chair-level reviewer. I read the round-1 to round-5 reviews and responses to check whether earlier issues are resolved. The judgement and scores are my own and are based on the current paper, code and outputs. I reran all of the round-5 code (V1–V6, V3b) from a clean copy. I wrote two independent checks: a Monte Carlo of a heterogeneous all-miss probability, and a search over a design family the paper does not consider. I checked Lemma 3 and Theorem 5 line by line and spot-checked eight references by web search.

## 1. Summary

The paper studies how the minimal number of oversight calls must grow with the capability gap Δ in nested scalable oversight (NSO). It uses Engels et al.'s Elo Guard/Houdini step game and a Gaussian copula with three latent components:
- a persistent stealth factor (share τ);
- a fresh per-level stealth factor;
- a copy factor, which gives copies of one generation correlation ρ_s ≥ ρ.

This round reorganises the paper around the objective.

- **Strict success** (every generation trusted). This is the new headline.
  - Lemma 3 gives the all-miss exponent e(b) of G = s^b generations with s^{1−b} copies each. It has a phase change at b\* = (ρ_s−ρ)/(1−ρ).
  - Theorem 5 claims the exact budget exponent E\*(ρ, ρ_s) = 1 + inf_b (1+b)/(e(b)−b) over all designs. The paper says "sibling rungs" attain it: N independently trained models per capability level, each overseeing every sibling of the next rung.
  - Consequence: panels and every bounded-generation design are strictly suboptimal when ρ_s > ρ.
- **Target success with γ > 0** is now honestly described as degenerate (Proposition 3, the late ladder). The γ = 0 window/panel results (Theorems 1–3) are retained.
- **New computations:**
  - V3: exact strict budgets to Δ = 1.6·10⁶.
  - V4: Monte Carlo validation.
  - V6: a panel-level public-data lineage analysis.

## 2. Reproduction

I copied `code/`, `data/` and all prior JSON outputs to a scratch directory and ran `python3 experiments_r5.py V5 V1 V4 V2 V3 V3b V6`. Total wall time was 6 min 17 s on 4 cores.

| run | result vs shipped output |
|---|---|
| V1 late ladder | `r5_v1_late_ladder.json` byte-identical |
| V2 Lemma 3 numerics | byte-identical |
| V3 strict budgets | identical except the `secs` timing fields |
| V3b generation cost | byte-identical |
| V4 Monte Carlo | byte-identical |
| V5 saturation refit | byte-identical |
| V6 public panels | byte-identical |

**Numbers in the paper checked against outputs.** All of the following match:
- Table 1, every cell checked: panel and sibling budgets, optimal N, ratios 1.20/1.66/2.33/3.55 and 1.98/5.23/16.6/61.6/234, slopes 1.78/1.48/2.35/3.31, E\* = 1.414 and 2.562, b_opt = 0.079 and 0.073.
- The fixed-N exponents 1.75/1.63/1.53 and 3.5/3.25/3.06, which I recomputed by hand from α_G.
- The cross-over gaps 3,200 (ratio 1.37) and 12,800 (ratio 1.01).
- The V3b break-evens 28/576/1,068 and 3.6·10⁴/7.7·10⁶.
- Table 6: 48/476/4,556/43,587/4.08·10⁶; the κ = 0.5 column; the undercut gaps; the d ≥ 1 values 48/480/4,572/43,674; the fitted exponent 0.99.
- The V2 fitted exponents, every one quoted in §6.1, and the grid check.
- V4: |z| ≤ 1.14, the design z = 1.19, and 0.97319 against 0.97276.
- V5: 0.392 and 0.423, which resolves the round-5 provenance gap.
- Table 11, every cell: medians, CIs and sign tests.

Two small mismatches:
- §6.2 says "43,681 levels against 5,461" at Δ = 409,600, ρ_s = 0.75. The output has 43,689 and 5,462.
- §6.8 Finding 3 says "the ratio grows with panel size on every benchmark". On MMLU it falls from 1.26 at s = 6 to 1.23 at s = 8 (Table 11 itself shows this).

Neither is a material misreport. **No unbacked result was found.** Reproducibility remains exemplary.

**Independent check of the heterogeneous all-miss quadrature.** For N = 4 generations at distances 37.5, 75, 112.5 and 150 Elo, with r = 3 copies each (ρ = 0.5, ρ_s = 0.75), 10⁶ latent draws give 0.01432 ± 0.00012. The quadrature built on the paper's `log_psi` gives 0.01426.

## 3. Proof check

**Lemma 3.** I re-derived it and found it correct at the level of a careful sketch.
- *Block bounds.* The bounds [1−φ, 1−(1−e⁻¹)φ] are correct, and φ_r is concave in r, so Jensen gives the worst case at the uniform allocation.
- *Laplace exponent.* Λ(ζ,b) is correct.
- *Threshold.* The analysis is correct. Q(v) is minimised at v₀ = −ζβ/(1−ρ) with Q(v₀) = ζ²σ²/(1−ρ). The boundary case gives ζ ≥ β√b + σ√(1−b). The phase change sits at b\* = β²/(1−ρ), and Cauchy–Schwarz gives the plateau.
- *Part (c).* The Lagrangian min of z² + Gv² subject to √ρz + βv = σ is σ²/(ρ + β²/G). Correct.
- *Gap.* The "Properties of e" paragraph argues that e is concave because √ρ·√e is a sum of concave functions. That shows √e is concave, not e. The conclusion is still true, because e·ρ = σ²(1−b) + β²b + 2σβ√(b(1−b)). Please fix the argument.

**Theorem 5, lower bound.** I checked steps 1–5.
- *Correct:*
  - the Harris step (all-miss events are increasing in the independent latents, so far overseers cost at most a factor ¾);
  - the coverage argument;
  - the telescoping count (#c·δ ln Δ ≤ (#a+1) ln B, and every increasing block is good);
  - the Markov step;
  - the per-block inequality σ·e((g+δ)/σ) ≥ 1+g−o(1).
- *Small gaps:*
  - b = g/σ can exceed 1, because a block may hold more levels than one level has overseers. The infimum must be over b ≥ 0, not b ∈ [0,1]. This is harmless, because the objective increases beyond b\*, but it should be stated.
  - Lemma 3(a) needs every near marginal to be ≥ q₀ = q(0⁺). That holds only if an earlier generation never sits at a higher Elo than the level it oversees. The model says positions are free, so the paper must state that positions are non-decreasing in generation index, or handle negative distances.
  - The uniformity of the o(1) terms is asserted from continuity rather than proved. The paper discloses this.

**Theorem 5, scope: an error (M1 below).** The statement "any t ≥ 1, any c ≤ 1" is wrong for c < 1, and it is unproven for t > 1.

**Theorem 5, upper bound and the ramp.** Correct for t = c = 1. The ramp cost s^{1+b+o(1)} = o(Δs^{1+b}) is fine.

**Proposition 3.**
- π ≤ ε/2 follows from λ = ε/(2−ε).
- (1−κa)^m ≤ ε/2.
- x + e_A(x) is constant on the first branch. On the second branch it is non-decreasing exactly when √((1−ρ_s)x) ≥ 1−ρ_s, which holds there.
- y(ρ) is correct.

It resolves round-5 M1 properly.

**Theorem 4 and Corollary 1.** Correct. Corollary 1 is immediate from (S).

**Propositions 1, 2 and 4, and Theorems 1–3 and 6** are unchanged from round 5, where I and earlier reviewers checked them. Proposition 2(a) is now correctly restricted to τ = 0.

## 4. Main concerns

### M1. Theorem 5 (and the abstract) claim validity for every correction probability c ≤ 1 and every threshold t. This is false for c < 1 and unproven for t > 1. (major, correctness of a headline statement)

In the model (§3.3, and `nso.py` line 183), a flagged level becomes T with probability c and otherwise stays C. Under strict success every level must be T, and every level must be flagged to become T. Hence S_strict ≤ c^n.

Step 2 of the paper's own lower bound shows that every block of length R = O(log B) must contain a level, so n ≥ Δ/R. For fixed c < 1, S_strict ≥ 1 − ε then forces R ≥ Δ·ln(1/c)/ln(1/(1−ε)), i.e. B ≥ exp(Ω(Δ)). The strict-success budget is therefore exponential in Δ, not Δ^{E\*}. The claimed equality ln B/ln Δ → E\* fails; only the lower bound survives.

The abstract says the result "holds for every design, every γ, every aggregation threshold and every correction probability". That should be restricted to c = 1.

For t > 1, the lower bound holds via the reduction, but the upper bound needs a threshold version of Lemma 3(b) (an analogue of Prop 1(a)), which is not given. Either prove it or restrict the statement.

### M2. The recommended "sibling rung" structure is dominated, in the paper's own model, by a design the paper does not consider. The paper's practical message mis-identifies what is optimal. (major, framing and significance)

The model treats a "sibling" simply as a generation that happens to share its rung's Elo. Level positions are free. Consider instead a **dense window with copies**:
- generations spaced D/N Elo apart;
- each level overseen by r copies of each of its N predecessors (all within distance D);
- a first segment overseen by copies of level 0.

This has the same count structure as sibling rungs (about ΔN/D levels, each with N·r instances), so it attains the same exponent E\*. Its overseers sit at distances D/N, …, D instead of all at D, so it is never worse.

I computed it with the paper's own quadrature (`log_psi`, the balanced game, ε = 0.1, D ∈ {75, 100, 150}, N ≤ 8, 500-point r grid, split failure budget). As a sanity check, my N = 1 search reproduces the paper's panel budget (441,348 against 433,403 at Δ = 6,400; 34.7·10⁶ against 34.1·10⁶ at 25,600).

| Δ (ρ = 0.5, ρ_s = 0.75) | paper's best sibling rung (Table 1) | dense window + copies (my search) | levels: sibling / dense |
|---|---|---|---|
| 6,400 | 219,116 [N = 2] | 101,100 [N = 4, D = 150] | 127 / 171 |
| 25,600 | 6.52·10⁶ [N = 4] | 2.09·10⁶ [N = 4, D = 150] | 1,021 / 683 |
| 409,600 | 4.85·10⁹ [N = 8] | 1.12·10⁹ [N = 8, D = 150] | 43,689 / 21,846 |

The dense window is 2.2–4.3× cheaper in oversight calls. At the larger gaps it also needs fewer trained generations.

Consequences for the paper's claims:
- "The optimum is attained by sibling rungs" is true only in the exponent. Sibling rungs are not the cheapest structure at any computed gap.
- These statements are not supported:
  - "the question is no longer panels or windows";
  - "how many independently trained models to maintain per capability level";
  - "If intermediate generations matter, train siblings" (§8).
- The model's actual message is that the optimal strict-success design is a **cross-generation window whose width grows as s^b, with s^{1−b} copies per overseer generation**. This generalises the γ = 0 window result to strict success. It is arguably a more unified and more natural story for bootstrapping, and the authors should adopt it.
- What matters in the model is the number of *distinct generations* (independent V factors) near each level, not that they share an Elo.
- Whether consecutive checkpoints or nearby generations behave as "independent generations" (correlation ρ) or as "copies" (ρ_s) is exactly the open empirical question. The paper's sibling framing hides this.

V3 searched only sibling rungs and panels, so the computational section never tested the paper's optimality narrative against the obvious competitor. Please add dense windows with copies (and mixtures) to V3 and rewrite §1, §4.2's interpretation and §8 accordingly.

### M3. Practical relevance and absence of measurement. (major for significance; carried over)

- τ and γ are still unmeasured. The new results make γ less decisive (Corollary 1, Proposition 3), which I credit.
- The new headline depends on ρ_s − ρ between *matched-capability, independently trained* models. That is not measured either. V6 compares fine-tune lineages on QA benchmarks, which is a passive proxy at best.
- The strict-success advantage appears only from Δ ≈ 3,200 Elo (ρ_s = 0.75) or 12,800 (ρ_s = 0.5), with hundreds to thousands of generations. At these gaps budgets are 10⁵–10¹³ oversight calls.
- At ρ_s = 0.5 the advantage disappears once a generation costs more than about 28 calls at Δ = 25,600, and more than 1.3 calls at Δ = 12,800 (`r5_v3b_generation_cost.json`).
- In the range of the Engels et al. fitted games there is no effect.

The work is a theory of asymptotic regimes far from any foreseeable deployment.

### M4. Statistics of V6. (moderate)

- The 95% intervals in Table 11 bootstrap over items only. They hold the panels and models fixed, even though panels within a lineage share models. With 6–7 lineages the intervals (e.g. 1.24–1.27) badly understate uncertainty. The lineage sign test is the honest inference, and it caps at p = 0.008.
- The "matched cross-lineage" panel is built greedily from all models outside L. Several of its members can come from a single other lineage, so it is not necessarily diverse. This is conservative, but it should be stated or fixed by sampling across distinct lineages.
- "Ratio grows with s, as Lemma 3 predicts" is not diagnostic. Any model with higher within-lineage pairwise correlation predicts a ratio that grows with s. Lemma 3's specific content (the b-dependent exponent and the phase change) is not tested at s ≤ 8.

### M5. Asymptotics and finite-gap behaviour. (moderate; acknowledged)

- Finite-gap slopes deviate from the limits in both directions: sibling 2.35 against 2.56; panel 3.31 against 4; Lemma 3 fits up to 15% above e(b).
- The optimal N is still 8 at Δ = 1.6·10⁶, with b_opt ≈ 0.07.

So the exact exponent says little about the computed regime. The robust content is the ordering, and per M2 even the ordering among structures is not the one the paper emphasises.

## 5. Novelty

My search (NSO, correlated overseers, budget scaling, redundancy) found no prior budget–gap analysis of multi-generation NSO with correlated overseers beyond Engels et al. (2025). Within-step multi-monitor work exists:
- Koran et al. (2026): diversity beats compute;
- Jha (2026): lineage does not help at matched skill;
- Zanolini (2026);
- Overman & Bayati (2026).

Lemma 3 is a natural two-level extension of the classical equicorrelated orthant asymptotics. It has a genuine phase change, and I did not find it in the literature. Theorem 5's lower bound (near/far with Harris, block telescoping) is the most substantive mathematics in the paper. Novelty is real but moderate. The conceptual novelty claimed ("train siblings") is weakened by M2.

## 6. Reference spot-check (web search)

| reference | verdict |
|---|---|
| Harris (1960), *Proc. Cambridge Philos. Soc.* 56(1):13–20 (new this round) | Correct (Cambridge Core; title, volume, pages). Correctly used for positive association (FKG/Harris inequality). |
| Koran et al. (2026), ICML 2026, arXiv:2605.15377 (venue new this round) | Exists, on the ICML 2026 virtual site. Correctly described: 12 GPT-4.1-mini monitors, diverse ensembles beat identical ones, one base model. |
| Jha (2026), arXiv:2608.16190 | Exists. Title and "lineage gives no benefit at matched capability" correctly described. |
| Zanolini (2026), arXiv:2610.29178 | The title exists on arXiv and the content (correlated monitor failures) matches. Search snippets did not show the author list, so the attribution is unconfirmed this round; earlier rounds accepted it. |
| Overman & Bayati (2026), ICML 2026, arXiv:2605.28807 | Correct. It now appears in PMLR v306; the citation could add that. The description (aggregated auxiliary overseers, calibrated conservatism) is accurate. |
| Kim, Garg, Peng & Garg (2025), ICML, PMLR 267:30038–30066 | Correct. |
| Goel et al. (2025), ICML, PMLR 267:19621–19678 | Correct (authors and pages). |
| Engels, Baek, Kantamneni & Tegmark (2025), arXiv:2504.18530 | Correct. NeurIPS 2025 poster confirmed. |

No nonexistent or misdescribed reference found.

## 7. Status of round-5 issues

| Round-5 item | Status |
|---|---|
| M1 Remarks 3–4 wrong; regime 2 degenerate | **Resolved.** Proposition 3 is correct and the framing is honest. |
| Corollary 2 restricted to fixed-step ladders | Resolved (Corollary 3). |
| τ < 1 in old Thm 5; Prop 2(a) for τ > 0 | Resolved. |
| Saturation-exponent provenance | Resolved (V5). |
| "Matching γ^{−1/2}" | Resolved; the text is now appropriately hedged. |
| Review-process references in text | Resolved. "New in this version" / "Retained from earlier versions" in §5–6 should still be removed for submission. |
| M2 measure τ or γ | Not done (no model access). |
| M3 practical regime | Reported honestly; the substance remains. |
| M4 depth | Improved substantially (Lemma 3, Theorem 5). |

## 8. Minor issues

1. The 43,681 / 5,461 level counts should be 43,689 / 5,462.
2. The MMLU ratio is not monotone in s (Finding 3).
3. Lemma 3's concavity argument; see §3.
4. Generation positions must be non-decreasing in index for Lemma 3(a)'s marginal bound inside Theorem 5.
5. The infimum in Theorem 5 step 5 should be over b ≥ 0.
6. The `experiments_r5.py` docstring calls the strict-success result "Theorem 7"; the paper calls it Theorem 5.
7. The abstract is very long and enumerates almost every result. The paper has six theorems, four propositions, three corollaries and eleven tables. A sharper paper would move regime-2 and small-budget material to an appendix.
8. The sibling model assumes the Houdini stealth factors Z_j are independent across siblings in a rung. State this explicitly as a modelling choice. Correlated sibling stealth would change the strict-failure count.

## 9. Assessment

This is a careful, fully reproducible theory paper with a genuinely new and mostly correct large-deviation lemma and an exact exponent for strict success. Every number I checked is backed by the shipped code, and the round-5 error was fixed cleanly.

Two problems keep it below acceptance:
- Theorem 5 is stated, including in the abstract, for every correction probability and threshold. It is false for c < 1 and unproven for t > 1 (M1).
- The paper's central practical message (train independent siblings per capability level; "no longer panels or windows") is not what its own model supports. A dense cross-generation window with copies attains the same exponent and is 2–4× cheaper at every gap I computed (M2).

Both are fixable, and fixing M2 may even yield a more unified paper. Significance is still limited by asymptotic regimes far beyond practice and by the absence of any measurement of the decisive correlation gap.

**Scores:** novelty 6, rigor 6, correctness 6, significance 5, clarity 6, reproducibility 9.
**Overall: 5.5 — major revision** (between weak reject and borderline).

## 10. Path to a higher score

1. Restrict Theorem 5 and the abstract to c = 1. Either prove the t > 1 upper bound (a threshold Lemma 3(b)) or restrict to t = 1.
2. Add dense windows with copies, and mixtures of windows and siblings, to V3. Identify the actual cheapest structure, and reframe the strict-success result as "growing-width cross-generation windows with copies". State precisely which empirical quantity (correlation between nearby generations or checkpoints against copies) decides whether the gain is real.
3. Fix the small proof gaps: monotone positions, b ≥ 0, and the concavity argument.
4. Make V6's inference honest: lineage- or model-level resampling, and diverse matched panels. Drop "as Lemma 3 predicts" unless a b-dependent prediction is tested.
5. Any direct measurement of copy against cross-run correlation for matched-capability models on an adversarial oversight task, even small, would raise significance substantially.
