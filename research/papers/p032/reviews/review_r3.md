# Review (Round 3): "Correlation Sets the Price of Nested Scalable Oversight: Budget Exponents for Same-Generation Panels and Cross-Generation Windows"

Reviewer role: independent area-chair-level reviewer. I read the round-1 and round-2 reviews and the authors' responses. The judgement below is my own, based on the current paper, code and outputs. I reran all the round-3 code myself and checked the proofs independently.

## 1. Summary

The paper has been substantially rewritten since round 2. It keeps the Engels et al. (2025) Elo Guard/Houdini step game and studies how the *minimal oversight budget* for target success 1−ε grows with the capability gap Δ under two redundancy schemes:
- **same-generation panels** (chain-r), where r copies of level j−1 check level j;
- **cross-generation windows** (window-k), where the k previous generations check level j.

Overseers of a level share a one-factor Gaussian "stealth" with correlation ρ, drawn afresh for every level (assumption F).

The paper's results:
- **Lemma 1.** M_r(q, ρ) = r^{−(1−ρ)/ρ+o(1)}, with explicit two-sided bounds.
- **Theorem 2.** The panel budget is Δ^{1/(1−ρ_s)+o(1)}.
- **Theorem 3 and Corollary 1.** The window budget is O(Δ log²(Δ/ε)) for every ρ < 1.
- **Theorem 4.** A design-independent final-check ceiling, S_target ≤ 1 − M_K(q\*, ρ).
- **Theorem 1.** The old propagation-hazard result, retained.

Supporting computations:
- exact budgets in balanced games up to Δ = 25,600;
- a persistent-stealth stress test (S6);
- the Engels et al. *notebook* fits, reproduced to 14 digits;
- a public-data test of the error-dependence premise on 395 Open LLM Leaderboard models.

The rewrite responds well to the round-2 diagnosis. The previous paper's results were mostly grid-dependent, constant-factor comparisons. The new paper makes a scaling claim, proves it, and checks it numerically.

## 2. Reproduction

I copied `code/` and `data/` to a scratch directory and reran `experiments_r2.py` for S1, S3, S7, S8, S4, S5, S2 and S6. This took 44 min on 4 cores; S2 took 890 s, S4 1,027 s and S6 659 s. I also ran `public_data.py` and `public_data.py drop 0.9`, about 2 min each.

**Every round-3 JSON output regenerates identically.** The files are:
- `r2_s1_lemma`, `r2_s3_window_bound`, `r2_s4_fitted`, `r2_s5_fitted_design`, `r2_s5_summary`, `r2_s6_persistent`, `r2_s7_reanalysis`, `r2_s8_final_check`;
- `r2_public_data`, `r2_public_data_drop90`;
- `fig_r2_public.png`;
- `r2_s2_scaling` (identical except for the per-job timing fields).

`fig_r2_scaling.png` has identical data but different styling (gridlines and line widths). It was evidently regenerated with different plotting settings. This is cosmetic.

I also downloaded the inputs and checked them independently:
- I fetched `elo/theory-predictions.ipynb` from the Engels et al. repository. The fitted (slope, intercept) pairs in the notebook and its printed optimal-chain values at Δ = 400 (0.11062359444258…, 0.51358447510963…, 0.27569140767676…, 0.09797700206320…) match `r2_s4_fitted.json` and §5 of the paper.
- The `lb.pickle` hash matches the one given in `code/README.md`.

**Independent re-implementation.** I wrote my own chain-r budget search (adaptive quadrature for M_r, exhaustive over n ≤ 60 and r) and my own window Monte Carlo (200,000 runs, independent simulator). Results:

| check | paper | mine |
|---|---|---|
| chain-r, Δ = 400, ρ = 0.5 | 16 (n = 2, r = 8) | 16 (2, 8) |
| chain-r, Δ = 1,600, ρ = 0.5 | 198 (9, 22) | 198 (9, 22) |
| chain-r, Δ = 1,600, ρ = 0.25 | 60 (6, 10) | 60 (6, 10) |
| chain-r, Δ = 400, ρ = 0.75 | 90 (2, 45) | 90 (2, 45) |
| window, Δ = 1,600, ρ = 0.5 | n = 27, k = 4 reaches 0.9 | S = 0.9035 ± 0.0007 at n = 27; 0.8978 ± 0.0007 at n = 26 |
| window, Δ = 400, ρ = 0.5 | n = 6, k = 4 | 0.9021 ± 0.0007 |
| window, Δ = 1,600, ρ = 0.75 | n = 41, k = 5 | 0.9012 ± 0.0007 |

**Numbers in the paper checked against the outputs. All match:**
- Table 1 (every cell);
- the slopes 1.17/1.12, 1.37/1.14, 1.79/1.13 and 3.16/1.11;
- the β = −200 slopes (1.18, 1.40, 1.91, 3.48; 1.10, 1.11, 1.09; about 1.05 for ρ = 0.75 up to 6,400);
- the crossovers (3,200 at ρ = 0.25; 400–800 at ρ = 0.5; below 400 at ρ = 0.75);
- the ratios 11.7 and about 7,900;
- the ρ_s = (1+ρ)/2 value of 28,282;
- S6 ratios 0.89/1.94/4.6, 0.76/1.30/2.59 and 0.52/0.87/1.36;
- Table 2 (every cell);
- drop-90 figures: 0.0003–0.026, slopes 1.2–2.0, overprediction 4–20× (0.85 on GSM8K), and 10⁵–10⁶¹ above independence;
- the 1.6%–14% share of near-universally failed items;
- lineage differences and the HellaSwag CI [0.038, 0.044];
- the gap table;
- the 111 lineage-labelled models;
- exponents 1.5–29 (1/(1−0.966) = 29.3);
- Table 3 (all cells shown);
- Table 4 (every cell) and 52,316 at Δ = 1,000;
- the S5 table;
- the S7 numbers (40 settings, median 0.0006, 0.633 and 0.873, 6 with any family > 0.1);
- S3: 120/120, 56 non-vacuous, median 6.4×;
- S8: 300/300;
- the Lemma 1 local exponents (1.31 and 0.50 at r = 2²⁰).

**No unbacked or mismatched number was found.** Reproducibility remains exemplary.

Two small presentation issues in the computations:
- Several "minimal" budgets are minima over restricted families: uniform steps, a 400-point geometric n-grid for chain-r, and n increments of n/40 above n = 40 for windows. "Exact minimal budgets" (Abstract, §1) should read "exact success, minimised over uniform-step designs on a grid". My exhaustive check found no discrepancy at small Δ.
- `s5agg` counts a tie between two *infeasible* families as "cross ≥ chain-r". `r2_s5_summary.json` therefore reports 6/6 for A = 16, B = 16 at every ρ. The paper sensibly does not report those rows, but the aggregation should treat infeasible as infeasible.

## 3. Proof check

I checked every proof line by line.

**Lemma 1: correct.**
- g(z₀) = 1 − 1/r gives z₀ = (θ + √(1−ρ)s_r)/√ρ.
- The upper split uses (1−a_r)^r ≤ e^{−r a_r} = r^{−(α+1)}.
- In the limit, both Φ̄ arguments are √(2α ln r)(1+o(1)), and the additive r^{−(α+1)} is lower order.

The result is a classical equicorrelated-Gaussian orthant asymptotic, and the paper correctly claims no novelty for it. Only the lower bound is checked numerically (S1). A numerical check of the upper bound would be easy to add.

**Theorem 2: correct.**
- Fresh stealth gives S = ∏(1 − M_r), and therefore ΣM_r ≤ −ln(1−ε).
- The lower bound uses M_r ≥ ¼Φ̄(u_r) at q₀ for r ≥ 2, then s_r ≤ √(2 ln r), which holds because Φ̄(√(2 ln r)) ≤ 1/(2r).
- The largest-step argument needs Φ̄(·) ≤ 8ε < ½ so that the argument is positive. It gives ln r ≥ cΔ/(2(1−ρ_s)n).
- The δ case split is valid.
- The upper bound with n = ⌈Δ⌉ unit steps is valid.

Two scope notes:
1. The theorem covers *constant* r per level. Allowing per-level r_j would almost surely give the same exponent, but this is not proved.
2. The condition ε < q₀/2 is never used.

**Theorem 3: correct.**
- With γ = 0, a window containing any trusted overseer gives P(C | F) ≤ q̄. Superset all-miss is at most single miss, and fresh latents make the conditioning harmless.
- The first k-run time τ needs k consecutive escapes, each with a trusted overseer in its window. This gives P(τ ≤ n−1) ≤ n q̄^k.
- The domination by Bin(k, q̄) should be stated for the adapted indicators X′ᵢ, which have conditional probability ≤ q̄ *unconditionally*. This avoids conditioning on {τ > n−1}, which is not adapted. The written argument is essentially this but slightly loose.
- The final term uses monotonicity of the one-factor orthant probability in the marginals. Correct.

**Corollary 1: correct as an upper bound on B_win.**
- The choice d = D/k gives q̄ ≤ q(D) and k = O(log(Δ/ε)), so the cost is O(Δ log²).
- However, the displayed identity B_cr/B_win = Δ^{ρ/(1−ρ)−o(1)} is an *equality*, and that needs a matching lower bound B_win ≥ Δ^{1−o(1)}. The paper does not prove one. It is plausible, because with n = o(Δ) levels every target-level overseer is at distance ≥ Δ/n and q → 1. As written, only "≥" is established. State it as a lower bound, or add the two-line argument.

**Theorem 4: correct, but nearly immediate.**
- Monotonicity in the thresholds plus Slepian's inequality on the orthant is right.
- The prose has the direction reversed. Since q_i ≥ q\* means θ_i ≤ θ\*, the proof *raises* each miss threshold to θ\*, which lowers the all-miss probability. It does not lower the thresholds.
- The real content is the observation q\* = q(Δ, Δ) for m_G ≥ 0, and Table 4.

**Theorem 1** was verified in round 2 and is unchanged apart from renumbering.

**Labelling.** The abstract attributes "O(Δ log²(Δ/ε))" to Theorem 3. That rate is Corollary 1; Theorem 3 is the finite-n bound.

**Assessment of the theory.** It is correct and cleanly presented. The ingredients are classical: Gaussian tails, Slepian's inequality, run and union bounds. The authors say so. The contribution is the assembly into an exponent separation for NSO. This is a real and quotable insight, but mathematically it is light.

## 4. Main concerns

### M1. The headline separation is a statement about assumption (F), and the paper has no theory for its failure.

Corollary 1 depends entirely on stealth being fresh per level. The authors' own S6 shows how fragile the finite-Δ advantage is. At Δ = 6,400, giving 60% of the stealth variance to a persistent component cuts the panel/window ratio from 4.6 to 1.36. Even at τ = 0.3, windows lose at Δ = 400.

Asymptotically, with τ > 0 the run argument in Theorem 3 fails. Conditional on a large persistent component W, every q̄ is close to 1, so k consecutive escapes are no longer exponentially rare. Averaging over W's Gaussian tail likely gives the window a super-linear exponent as well. Meanwhile panels gain, because across-level dependence makes the union over levels cheaper. The paper notes the direction of both effects but gives no exponent for τ > 0. S6 stops at Δ = 6,400, so it cannot show whether the exponent gap survives.

Because of this, the title "Correlation sets the price" overstates the result. What is proved is that *level-specific* correlation sets the price under fresh stealth. In realistic NSO, the dangerous blind spots, such as a class of backdoors no model at any level detects, are arguably exactly the persistent ones. The paper candidly says τ is "the empirical quantity that decides which design to use" and that it is unmeasured. That candour is welcome, but it means the practical conclusion is conditional on the unknown quantity.

**Request.** Either:
- derive the budget exponent of both families under the two-factor (W, Z_j) model, even only upper and lower bounds; or
- extend S6 to the full Δ range of Table 1 and report slopes;

and retitle or qualify the headline accordingly.

### M2. The window advantage depends on a narrow objective and aggregation rule, and the theory omits the known counterweights.

Theorems 2 and 3 assume:
- γ = 0;
- c = 1;
- t = 1 (OR aggregation);
- no false alarms;
- *target-only* success, so compromised intermediate models are simply left in place and outvoted.

The paper's own retained results say what happens otherwise:
- On strict success, panels always win.
- With 2-of-s aggregation, the cross-generation advantage largely vanishes (12/32 versus 38/50).
- Under a false-alarm constraint, k ≥ 3 is never optimal (0/41).
- With expensive human checks (A = 4, ρ = 0), windows lose (3/10).

A window design of cost O(Δ log²Δ) with OR aggregation makes O(Δ log²Δ) independent false-alarm opportunities. The asymptotic theorems say nothing about how a fixed per-check false-alarm rate interacts with the exponents.

This does not invalidate the theorems, but the abstract and conclusion present them without these qualifications. The Discussion's "When panels are the right choice" lists the caveats. They belong in the abstract, or at least in the statement of the main claim.

### M3. Practical regime versus asymptotic regime.

The separation that justifies "exponents rather than constants" appears clearly only at large gaps:
- At Δ ≤ 1,600 and ρ ≤ 0.5 (Table 1, balanced game), panels and windows are within a factor of about 2 of each other, and panels win at ρ = 0. At ρ = 0.75 windows already lead by 29× at Δ = 1,600, but that is the correlated regime the separation result is about.
- At Δ = 25,600, roughly 64 times Engels et al.'s largest range, the optimal designs have hundreds of levels.
- On the fitted games (Table 3), the window advantage at ρ = 0.5 is at most 2.8×.

This is fine for a scaling paper, but it bears on significance. The finite-Δ slopes have not reached the asymptotic exponents. The paper says "rises towards 1/(1−ρ_s) from below", but at ρ_s = 0 and 0.25 the observed slopes (1.17 and 1.37) already *exceed* the exponents (1 and 1.33). That sentence should be corrected. The slopes are pre-asymptotic in both directions.

### M4. Public-data section: missing directly relevant prior work, and an underestimated CI.

1. **Kim, Garg, Peng & Garg (2025), "Correlated Errors in Large Language Models", ICML 2025 (PMLR 267; arXiv:2506.07962), is not cited.** It studies error correlation across more than 350 LLMs, including Hugging Face leaderboard data. It finds that models sharing a developer or a base architecture have more correlated errors, and that errors are substantially correlated: models agree about 60% of the time when both err. That is essentially Finding 2 of §6.3, on overlapping data. The paper currently contrasts its lineage finding only with Jha (2026) and presents it as a new observation. It must cite Kim et al. and position Finding 2 as a replication or extension.
2. **The lineage CIs resample items only.** The comparison rests on 111 models in 7 named lineages. The "same-lineage" pairs share models heavily and include many near-duplicate merges and fine-tunes, which were endemic on Open LLM Leaderboard v1. The effective sample size is closer to the number of lineages than to the number of pairs, so an item bootstrap greatly understates uncertainty. The HellaSwag CI [0.038, 0.044] is implausibly narrow for a 7-cluster comparison. Report a model- or lineage-clustered bootstrap, or a permutation test over lineage labels, and consider deduplicating near-identical models.
3. **"Polynomial, not exponential" is not tested.** The local slope over r = 8–64 is less than one decade in r and cannot separate the two forms. A one-factor model with heterogeneous item difficulty also trivially beats independence by many orders of magnitude, because item difficulty heterogeneity alone does that. The statement "the qualitative premise survives" after the item filter needs a direct comparison of power-law and geometric fits. The fact that the filter steepens slopes to 1.2–2.0 and breaks the one-factor fit by 4–20× suggests the "fit within 0.76–1.36" result is driven by near-universally failed items. The abstract reports this honestly, but §1 still advertises the fit.
4. **Panel overlap.** Panels of 64 are drawn from a band of 79 models, so the 200 "random" panels overlap almost entirely. No uncertainty is attached to emp/1F. Please give a CI, for example by bootstrapping over models.
5. **The data do not measure (F) or τ,** which is the quantity M1 identifies as decisive. The section tests a premise that is not the binding one.

### M5. Selective presentation in Table 3.

Table 3 shows Wargames only at Δ = 800 and 1,600. In `r2_s4_fitted.json`, Wargames at ρ = 0.5:
- Δ = 200: chain-r 136, windows "–";
- Δ = 400: chain-r 456, windows "–".

Mafia and Debate at Δ = 200 are also omitted. In 14 of the 18 finite non-Debate window entries the optimum sits at the search boundary k = 8. The "–" entries and many window budgets are therefore search-limited, which the Limitations acknowledge only in general terms.

The sentence "windows are cheaper at every gap from … 800 (Wargames) upward" is technically true. However, the table should show all computed rows and mark boundary-limited entries, so that readers can see that panels win at small gaps on Wargames at ρ = 0.5 within the searched space. A wider window search (k ≤ 12) for those cells would settle it.

## 5. Status of round-2 issues

| Round-2 item | Status |
|---|---|
| "All designs fail below 10⁻³" contradicted by own outputs | **Resolved.** Removed and explicitly corrected in §6.5 with the counterexample. Replaced by Theorem 4, which is the right formulation. |
| Report non-trivial denominators | **Resolved.** The §6.5 counts match `r2_s7_reanalysis.json`. |
| Cite consecutive-k-out-of-n / Markov-chain-imbedding literature | **Resolved.** Chiang & Niu (1981) and Fu & Koutras (1994) are cited and positioned honestly. |
| Use the Engels et al. fitted parameters | **Resolved, with a caveat.** The notebook fits are used and reproduced to 14 digits (I verified against the notebook). They do not reproduce the paper's headline percentages, and plateaus are omitted. Both are disclosed. |
| Structural findings labelled as such | **Resolved.** |
| Expensive human checks | **Resolved** (S5). |
| Topology-aware adaptive adversary | **Not done.** Persistent stealth is a partial proxy (see M1). |
| Real-model ladder | **Not done.** Replaced by a public-data test of the premise (see M4). |
| Minor items (hardware, "reviewer question" phrases, conjecture order, hybrids qualification, chain-best column) | All resolved. |
| Zanolini attribution | **Now confirmed** (see Section 6). |

## 6. Reference spot-check (web search)

| Reference | Result |
|---|---|
| Chiang & Niu (1981), IEEE Trans. Reliab. R-30(1), 87–89 (new) | **Exists.** Venue, volume and pages are correct. It is the original consecutive-k-out-of-n:F paper, as described. |
| Fu & Koutras (1994), JASA 89(427), 1050–1058 (new) | **Exists.** Finite Markov chain imbedding for runs, as described. |
| Polo et al. (2024), tinyBenchmarks, ICML 2024 (PMLR 235), arXiv:2402.14992 (new) | **Exists.** The six-author list matches, and the Open LLM Leaderboard data release is correct. |
| Beeching et al. (2023), Open LLM Leaderboard (new) | **Exists.** The nine-author list matches the leaderboard's own citation snippet. |
| Ladha (1992), AJPS 36(3), 617–634 (new) | **Exists.** It concerns correlated votes and the Condorcet theorem, as described. |
| Engels et al. code repository and `elo/theory-predictions.ipynb` (new) | **Exists.** I fetched the notebook directly. The parameters and printed values match the paper. |
| Zanolini (2026), arXiv:2610.29178 | **Exists, and the author is confirmed** (sole author Luca Zanolini, per multiple indexes). The description (fail-prone systems; monitors sharing inputs or base models fail together; count sources, not votes) is accurate. |
| Goel et al. (2025), arXiv:2502.04313 | **Exists.** The nine authors match, and so does the claim that errors become more similar with capability. Minor: the name should be "Strüber", and the paper appeared at ICML 2025 (PMLR 267), which should be cited. |

No nonexistent or misdescribed reference was found. One important *missing* reference is Kim et al. (2025) (M4).

## 7. Novelty

I searched for multi-generation or multi-overseer extensions of NSO and for budget-scaling analyses of correlated redundant oversight. I found within-step work (Koran et al., Jha, Zanolini, Overman & Bayati) and empirical error-correlation work (Goel et al.; Kim et al., which is uncited). I found nothing that derives budget–gap exponents for NSO compositions.

The exponent separation Δ^{1/(1−ρ_s)} versus Δ^{1+o(1)}, with the clean explanation "panels must catch every level, windows only stop propagation", is new to this literature and genuinely useful for thinking about NSO design. The mathematical ingredients are classical, and the separation hinges on an untested modelling assumption (M1).

The public-data section is largely a replication of known qualitative facts. Lineage-driven correlation is known from Kim et al.; correlation and capability from Goel et al. and Kim et al. The new element is the r-panel joint-failure curve and its one-factor fit, and that fit does not survive the item filter.

Overall novelty: moderate. It is higher than round 2.

## 8. Statistics, baselines and ablations

- The DP and quadrature are exact up to grid error, and they are validated against Monte Carlo. I independently confirmed them.
- The baselines are appropriate: chain, chain-r, window, hybrid, and the final-check ceiling.
- The ablations cover β, ρ_s ≠ ρ, τ, A, c, t and false-alarm cost.
- Missing:
  - an exponent analysis under τ > 0 (M1);
  - a wider window search on the fitted games (M5);
  - clustered uncertainty for the public-data claims (M4);
  - any uncertainty on emp/1F.

## 9. Minor issues

1. Abstract: "Theorem 3 … O(Δ log²(Δ/ε))" should cite Corollary 1.
2. Corollary 1: either prove B_win ≥ Δ^{1−o(1)} or state the ratio as a lower bound.
3. Theorem 4 proof: "lowering every miss threshold" should be "raising every miss threshold to θ\*" (or "lowering every miss probability to q\*").
4. Theorem 2 has an unused hypothesis (ε < q₀/2), and it covers constant r only.
5. §6.2: correct "rises towards 1/(1−ρ_s) from below".
6. "Exact minimal budgets" should say they are minimised over uniform-step designs on a grid.
7. Fix the infeasible-tie counting in `s5agg`, which gives 6/6 at A = 16, B = 16.
8. Regenerate `fig_r2_scaling.png` from the shipped code, or ship the plotting settings used. It is not byte-reproducible.
9. Lemma 1: add a numerical check of the upper bound.
10. Goel et al.: fix the umlaut and cite the ICML 2025 version.
11. §1 (contribution 3) still advertises "within a factor of 1.4". Given the drop-90 result, the parenthetical caveat should lead.

## 10. Assessment

**Strengths.**
- Exemplary reproducibility. Every round-3 output regenerated identically, and my independent implementations agree.
- Correct, clearly stated theorems with an intuitive mechanism.
- Honest reporting of the results that cut against the thesis: S6, ρ = 0, the drop-90 filter, A = 4, strict success, and the false-alarm constraint.
- The actual Engels et al. fits are used.
- Theorem 4 is a principled replacement for the previously false empirical claim.
- A falsifiable measurement protocol.

**Weaknesses.**
- The headline exponent separation rests on fresh per-level stealth. The paper's own stress test shows this assumption is decisive, but there is no theory for its failure and no measurement.
- The theory excludes the aggregation and false-alarm factors that earlier rounds showed reverse the ranking.
- The separation is visible mainly at gaps far beyond any studied regime.
- The mathematics is light.
- The public-data section misses the closest prior work, understates its uncertainty, and its quantitative fit is fragile.

This is a careful, honest and reproducible model paper with one genuinely clarifying insight. Its practical bite depends on an unmeasured quantity it identifies itself. It is somewhat stronger than the round-2 version, but not yet a solid accept at a top venue.

## Scores (1–10)

| Criterion | Score |
|---|---|
| Novelty | 5.5 |
| Rigor | 6.5 |
| Correctness | 7 |
| Significance | 5 |
| Clarity | 7 |
| Reproducibility | 9.5 |
| **Overall** | **6** (borderline; strong workshop paper / acceptable at a venue that values careful model analyses) |

**Decision: minor revision.** Required changes:
1. Qualify the headline claim (title, abstract, conclusion) as conditional on level-specific stealth and on t = 1, no false alarms and target-only success.
2. Cite and position Kim et al. (2025).
3. Use clustered (model or lineage) uncertainty for the lineage and panel results.
4. Show all computed rows of Table 3 and mark search-boundary entries.
5. Fix the Corollary 1 equality, the "from below" sentence and the Theorem 4 wording.

**Path to a higher score (7+).**
1. Prove or bound the budget exponents under the two-factor (persistent plus fresh) stealth model. Show whether a separation survives for τ > 0, and how it depends on τ.
2. Incorporate a per-check false-alarm rate (or t ≥ 2) into the asymptotic analysis.
3. Measure τ, even crudely, on an actual oversight-like task: one fixed monitor's miss indicators on attacks generated by successive model generations. This is the single number that decides the paper's practical recommendation.
