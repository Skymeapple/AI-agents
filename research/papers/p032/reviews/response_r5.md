# Response to Review Round 5

We thank the reviewer for the careful reproduction and the line-by-line proof check. The reviewer found a genuine error in Remarks 3–4: under γ > 0 a cheap Δ-independent design exists. We accept it, and we took it further than requested. We turned the error into Proposition 3 and used the reframing to find the paper's new main result.

## 0. Diagnosis and the new contribution

**Why the paper was not a strong accept.** Novelty and significance were the binding constraints. Three things held them back:
- Regime 1 (target success, γ = 0) rests on classical tools.
- Regime 2 is degenerate, as the reviewer showed.
- Regime 3 (strict success) was a light extension of Theorem 2, with tightness open whenever ρ_s > ρ. Its practical message ("nothing beats panels") was, in the reviewer's words, "close to what one would guess".

**What changed.** The guess was wrong. We now determine the strict-success exponent exactly (new **Theorem 5**, with matching upper and lower bounds over *all* designs). The result is that panels are *not* optimal when ρ_s > ρ, and that the old universal lower bound (now Theorem 4) is not attained. The optimum is

  E\*(ρ, ρ_s) = 1 + min_{b∈(0,b\*]} (1+b)/(e(b) − b),  e(b) = (√((1−ρ_s)(1−b)) + √((ρ_s−ρ)b))²/ρ,  b\* = (ρ_s−ρ)/(1−ρ).

It is attained by **sibling rungs**: at each capability level, train N independent sibling models, with N growing polynomially in the per-level budget, and let each sibling oversee every sibling of the next level. Every design with a bounded number of generations per O(log Δ) window, panels included, is strictly worse in the exponent.

The engine is a new large-deviation lemma, **Lemma 3**. G = s^b generations with s/G copies each all miss with probability s^{−e(b)+o(1)}, uniformly over allocations for the lower bound, with a phase change at b\*. The lower bound uses:
- a near/far decomposition with Harris's inequality;
- a telescoping count showing that few Elo blocks can borrow diversity from a larger preceding block;
- Lemma 3 applied per block.

Examples:
- ρ = 0.5, ρ_s = 0.75: panels have exponent 4, the old lower bound 2, and E\* = 2.56.
- ρ = 0.25, ρ_s = 0.5: 2, 1.33 and 1.41 respectively.

**Exact computation (V3).** Strict success has a product form (S), so we compute exact minimal budgets to Δ = 1,638,400. Monte Carlo agrees on four all-miss probabilities (|z| ≤ 1.14) and on one full design (z = 1.19).
- At ρ = 0.5, ρ_s = 0.75, sibling rungs are 5.2× cheaper than the best panel at Δ = 25,600 and 234× cheaper at 1,638,400.
- At ρ = 0.25, ρ_s = 0.5 they are 1.2× and 3.6× cheaper.
- In the control (ρ = ρ_s) the optimum is the panel at every gap, as the theorem requires.

**Why it matters.** If intermediate generations will be deployed, the design question is no longer "panels or windows". It is how many independently trained models to keep per capability level, and copies of one model cannot substitute for them. This is a multi-generation, quantitative counterpart of the single-step "diverse monitors beat more compute" finding (Koran et al., 2026, now cited with its ICML 2026 venue). The lever ρ_s − ρ is measurable.

**New public-data evidence (V6, Table 11).** At matched accuracy, panels of s same-lineage models fail jointly more often than cross-lineage panels. The ratio grows with s, as Lemma 3 predicts: up to 1.26 on MMLU and 1.67 on Winogrande at s = 6–8, with a lineage sign test p ≤ 0.016 on four of five benchmarks at s = 6 and 8. GSM8K shows little effect (1.06). We state the confounds: name-based labels, an "other" pool that may contain unlabeled fine-tunes, and only 6–7 lineages.

**Re-scoping.**
- The title is now "Trusting Every Generation: Exact Cost Exponents for Nested Scalable Oversight Under Correlated Errors" (12 words, down from 30).
- The collusion horizon is demoted from a headline theorem to Proposition 4, explicitly a statement about every-generation ladders.
- The paper is reorganised around the objective: strict success first, then target success with γ = 0, then collusion.

## 1. Major concerns

### M1. Remarks 3 and 4 are wrong; regime 2 is degenerate — **accepted, corrected and extended**

We reproduced the reviewer's numbers exactly with our own code (V1, `r5_v1_late_ladder.json`). The cheapest design costs 48 (γ = 0.1, κ = 1), 119 (κ = 0.5), 480 (γ = 0.01, κ = 1; 476 when the step may go below 1 Elo) and 1,080 (κ = 0.5). Changes:
1. **Remark 4 is deleted.** It is replaced by **Proposition 3** (late ladder). For every γκ > 0, B_opt^target(Δ) ≤ γ^{−y(ρ_s)+o(1)} uniformly in Δ, with y = 1 for ρ_s ≤ ½ and y = 1/(4ρ_s(1−ρ_s)) for ρ_s ≥ ½; the proof is via Lemma A1. Numerically the costs are 48, 476, 4,556 and 43,587 at γ = 10⁻¹…10⁻⁴, a fitted exponent of 0.99 against y = 1. Table 6 gives the gap from which the late ladder undercuts every every-generation ladder. The claims "cheapest design" and "Δ ≈ 3·10⁶" are gone.
2. **Remark 3 is deleted.** κ is now part of the model (§3.3). Proposition 3 holds for every κ ∈ (0,1]; κ = 0.5 costs 2.1–2.5× more, with no Δ dependence. We state explicitly that the degeneracy is not specific to κ = 1.
3. **Corollary 2 is now Corollary 3**, restricted to fixed-step ladders. It states that the bound does not extend to windows with free level positions.
4. **Demotion.** The title, abstract (§"Collusion matters only when intermediate compromise is free"), introduction and §4.4 say that the γ > 0 target-success model does not describe certification. The certification-relevant regimes are strict success (any γ) and target success with γ = 0.

We also adopted the reviewer's path-to-7 suggestion of a non-degenerate γ > 0 semantics, in the form the reviewer proposed: charge compromised intermediate generations through the objective. That is strict success. Corollary 1 shows that it is *exactly* γ-independent, by the product formula (S). Theorem 5 then gives the optimum over all designs in that semantics, not just over ladders.

### M2. No measurement of τ or γ — **not done; partially addressed**

We still have no model access (no GPU, no API key), so we cannot run the §7 protocol, and we say so in §7 and §9. The new results reduce the dependence on γ:
- strict success does not depend on γ at all (Corollary 1);
- under target success γ = 0 is the only non-degenerate case (Proposition 3).

What remains conditional is the copy/cross-model correlation gap ρ_s − ρ. For that we add the panel-level public-data analysis V6 alongside the existing pairwise lineage analysis. It measures neither τ nor γ, and the paper says so.

### M3. Practical regime and asymptotics — **addressed in the text**

- §6.2 states that the sibling advantage appears only from Δ ≈ 3,200 (ρ_s = 0.75) or 12,800 (ρ_s = 0.5), beyond Engels et al.'s fitted range. §8 says this concerns long bootstrapping chains.
- Finite-gap slopes are pre-asymptotic in both directions, and we report this rather than hide it: the sibling slope is 2.35 against E\* = 2.56, and the panel slope 3.31 against 4.
- Generation cost (V3b): the call-optimal sibling design stays cheaper than panels only for per-generation charges below 28 (Δ = 25,600) to 1,068 (Δ = 1,638,400) at ρ_s = 0.5. The limit is much higher at ρ_s = 0.75.
- **Horizon claim.** "Matching γ^{−1/2}" is removed. §6.5 compares the observed 8× and 16× per 100× in γ with the finite-γ prediction of about 7× from U1's exponent 0.43, notes that the doubling grid resolves only a factor of 2, and says the data do not resolve the limit.

### M4. Mathematical depth and novelty — **addressed by Lemma 3 and Theorem 5**

The reviewer judged Theorem 5 (old) to be Theorem 2 plus Slepian. The new Theorem 5 is a different kind of result:
- an exact exponent over all designs;
- a lower bound that must account for diversity being bought with extra levels, which needs the near/far Harris step and the block-counting argument;
- a nested two-level large-deviation lemma with a phase change.

We did not find Lemma 3 in the literature, and we describe it as a Laplace-principle computation rather than a deep tool. Appendix A gives a full sketch of the proof. Limitations states that the uniformity of o(1) terms is asserted from continuity rather than written out.

## 2. Proof-check items

| Item | Response |
|---|---|
| Corollary 2 needs a linear lower bound on windows for γ > 0 | Restricted to fixed-step ladders (now Corollary 3), with an explicit sentence on free positions. |
| Theorem 5 (old) implicitly needs τ < 1 | Now Theorem 4; it states τ < 1. The model now has τ ∈ [0,1) throughout. |
| Prop 2(a) overstated for τ > 0 | Restricted to τ = 0; for τ > 0 the Gaussian decomposition of persistence is stated as an assumption outside the Gaussian family. |
| Lemma 2, Lemma A1, Theorem 4 (old), Prop 1(b) | Unchanged apart from numbering: old Theorem 4 → Proposition 4, old Theorem 5 → Theorem 4, old Corollary 1 → Corollary 2. |

## 3. Minor issues

1. **Saturation exponents.** V5 (`r5_v5_saturation.json`) stores the restricted fit over γ ∈ [10⁻⁴, 10⁻¹]: 0.392 for r and 0.423 per Elo. The paper cites that file. The r4 fields remain as originally computed, and V5's note explains that they include unsaturated γ.
2. **Corollary 2 restriction:** done (see §2).
3. **τ < 1 in Theorem 5 (old):** done (see §2).
4. **Prop 2(a):** done (see §2).
5. **"Matching n_γ ∝ γ^{−1/2}":** removed; see M3.
6. **References to reviewers and previous versions** are removed from §1, §6.1 and Proposition 1(b).
7. **Title shortened.**
8. **`experiments_r4.py` docstring** now names the collusion-horizon result Proposition 4.
9. **Koran et al. (2026).** The ICML 2026 listing was verified by web search and is cited.

## 4. New references

Harris (1960, *Proc. Cambridge Philos. Soc.* 56(1):13–20), for the positive-association inequality used in Theorem 5. Its bibliographic details were verified by web search. No other reference was added. Every pre-existing reference was spot-checked by the reviewer and is unchanged.

## 5. New code and outputs

- `code/experiments_r5.py`: V1–V5 and V3b.
- `code/public_data_v6.py`: V6.
- Outputs: `results/r5_*.json` and `results/fig_r5_strict_sibling.png`.

Wall times on 4 cores: V1 35 s, V2 4 s, V3 138 s, V4 3 s, V5 < 1 s, V6 201 s. In V3 the number of rungs is ⌈Δ/d⌉ and each step is evaluated at q(d), so the budgets are valid upper bounds for the stated designs. The grid differs from U3's by up to 1.4%; for example the panel strict budget at Δ = 25,600 is 28,669 here against 28,282 in U3, which the paper discloses.

## 6. What we did not do

- **No measurement of τ or γ.** This needs model access.
- **No extension of Lemma 3 to non-Gaussian copulas.**
- **V3 searches a simple first-rung design, not the proof's ramp.** Its budgets are therefore upper bounds on the sibling optimum.
- **No direct measurement of independently trained siblings of matched capability.** The public data give lineage contrasts, not sibling runs. Limitations names this as the main threat to the practical relevance of Theorem 5: if siblings that share data and recipe are as correlated as copies, the gain vanishes.
