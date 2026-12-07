# Review (Round 7): "Many Generations, Not Many Copies: Exact Cost Exponents and Optimal Designs for Nested Scalable Oversight Under Correlated Errors"

Reviewer role: independent area-chair-level reviewer. I read the round-1 to round-6 reviews and responses to check that the earlier issues are resolved. The scores are my own and are based on the current paper, code and outputs.

What I did:
- Reran the round-6 code (W1, W1b, W5, W2, W3) from a clean copy.
- Wrote an independent quadrature (Gauss–Hermite in V, a 3,001-node trapezoid in Z) and an independent Monte Carlo, with my own seed and 10⁷ draws.
- Re-derived E\* and the width and copy exponents.
- Checked Proposition 5, Corollary 4, Lemma 3(d), Theorem 5 and Proposition 6 line by line.
- Spot-checked nine references by web search.

## 1. Summary

The paper studies how the minimal number of oversight calls must grow with the capability gap Δ in nested scalable oversight. It uses the Engels et al. (2025) Elo Guard/Houdini step game and a Gaussian copula:
- copies of one generation have latent correlation ρ_s;
- distinct generations have correlation ρ ≤ ρ_s;
- there is an optional persistent stealth factor.

The headline is strict success, meaning every generation must be trusted:
- **Theorem 5**: B_strict = Δ^{E\*+o(1)} for c = 1 and any fixed threshold t. The proof rests on the two-level large-deviation **Lemma 3**, which has a phase change at b\* = (ρ_s−ρ)/(1−ρ).

The round-6 review found that sibling rungs were dominated. In response, the paper is now built around "graded windows": each level is overseen by r copies of each of its k nearest predecessors, with k growing as Δ^{w\*}. It adds four results:
- **Proposition 5**: moving overseers closer never lowers strict success, under any copula.
- **Corollary 4**: staggering siblings into a graded window dominates co-locating them.
- **Lemma 3(d)**: the threshold extension.
- **Proposition 6**: for c < 1, strict success costs exp(Ω(Δ)).

It also adds new computations:
- W1: graded windows against panels and sibling rungs, up to Δ = 1.6·10⁶.
- W1b: generation-cost break-evens.
- W2: Monte Carlo checks.
- W3: non-uniform copy profiles.
- W4: a lineage-cluster bootstrap, and a test of the nested factor model on public leaderboard data.
- W5: illustrative plug-in exponents.

## 2. Reproduction

**Rerun.** I copied `code/`, `data/` and `results/` to a scratch directory and ran `python3 experiments_r6.py W1 W1b W5 W2 W3`. W1 took about 1,300 s per setting on the shared 4-core machine. Comparison with the shipped outputs:

| run | rerun against shipped output |
|---|---|
| W1 graded windows (3 settings, 13 gaps) | identical except the `secs` timing fields (3,655 s against 2,276 s; the machine was shared) |
| W1b generation cost | byte-identical |
| W2 Monte Carlo | byte-identical |
| W3 copy profiles | byte-identical |
| W5 plug-in exponents | byte-identical |

I did not rerun W4, because it shares cores with W1 and its outputs are deterministic given the seed. Instead I checked every number in Tables 11 and 12 and in Findings 3–4 against the shipped `r6_w4_public.json`.

**Paper against outputs.**
- **Table 1.** Every cell matches `r6_w1_graded_window.json`:
  - all panel, sibling and window budgets, with their optimal N and k;
  - the panel/window and sibling/window ratios;
  - the slopes 1.79/1.48/1.45 and 3.31/2.35/2.29;
  - E\* = 1.414 and 2.562, b_opt = 0.079 and 0.073, w\* = 0.030 and 0.106, and the copies exponents 0.35 and 1.35.
  - My own re-derivation gives E\*(0.25, 0.5) = 1.41421, which is √2, and E\*(0.5, 0.75) = 2.56155, which is (1+√17)/2. Both match. The fixed-width exponents 1.75/1.63/1.53 and 3.5/3.25/3.06 also match.
- **W1b.** The break-evens 557, 1.3·10⁵, 3.9·10⁸ and 5, 173, 2,602 match, as do the generation ratios 0.38–0.76 and 0.67–2.0.
- **W2.**
  - |z| ≤ 1.65 matches. The four z values are 1.52, 1.64, −1.38 and 1.65.
  - The design check matches: 0.7655 ± 0.0009 against 0.7659, z = −0.40.
- **W3.** The savings of 2.2/3.0/3.5% and 3.1/4.6/7.7/11.2% match. So do the reported non-convergence and the 38,013/4,944 profile.
- **W5.** All plug-in exponents match.
- **Table 12** and Finding 4 match. So do the within/between gaps of 0.04–0.17.
- **Table 11** matches to rounding, except two cells (minor issue 2).
- **"2.5–21× wider".** I recomputed this from `r5_v6` and `r6_w4` and it matches.

**Independent checks.**
- *Budgets.* My independent quadrature gives the following strict success for the shipped optimal designs. Each sits just above the 0.9 target, so each budget is valid and essentially tight on its grid.

  | design | strict success |
  |---|---|
  | window, Δ = 1,600, (0.5, 0.75): k = 2, r = 102, r₁ = 344 | 0.90053 |
  | panel at the same gap | 0.90063 |
  | window, Δ = 25,600: k = 4, r = 925 | 0.90028 |
  | panel at Δ = 25,600 | 0.90027 |
  | window, Δ = 25,600, (0.25, 0.5) | 0.90081 |

  Lowering r by about 3% drops the window designs below 0.9.
- *Monte Carlo.* My 10⁷-draw simulation, with a seed different from the paper's, agrees with the quadrature:

  | case | simulation | quadrature | z |
  |---|---|---|---|
  | 37.5/75/112.5/150 Elo, r = 3, (0.5, 0.75) | 0.0142742 ± 0.0000375 | 0.0142582 | +0.43 |
  | (0.5, 0.5) | – | – | −0.45 |
  | (0.25, 0.5) | – | – | +1.15 |

  The run of positive z values in W2 is therefore chance, not quadrature bias.

**Unbacked number (major issue M1).** §6.1 says: "An independent 10⁷-draw rerun of that case gives 0.014244 ± 0.000037 (z = −0.37)." No script or result file contains this run. I searched the whole paper directory for the value and for a 10⁷ run. The quantity itself is right (my own 10⁷ run agrees), but the sentence breaks the paper's own statement that "every number in Sections 4–6 … comes from these scripts' outputs". It must be removed or backed by committed code and output.

**Two figures disagree with the outputs.**
- The abstract says the nested model predicts mixed-lineage panels "to within 0.98–1.12×". Finding 4 and the data give 0.98–1.13×: GSM8K, s = 8, G = 4 is 1.134.
- Table 11, HellaSwag s = 6 is printed as 1.14; the output is 1.1349. GSM8K s = 4 is printed as 1.05; the output is 1.0449.

These are rounding slips. None changes a conclusion.

## 3. Proof check

**Proposition 5.** Correct and short. On the strict event every overseer is trusted, so S_strict = P(∩ⱼ Fⱼ), with each Fⱼ increasing in its trusted thresholds. The assumption that the joint law does not depend on positions is load-bearing and is stated. Finding 5 suggests the assumption is false in data, in a direction that helps the paper. It is essentially an observation, not a theorem.

**Corollary 4.** I checked the counting.
- The sibling budget is N r₁ + (K−2)N²r + Nr.
- The graded window's budget is N r₁ + (K−1)N²r.
- The difference is exactly (N−1)Nr, as stated.

Per-level domination follows from Proposition 5. However, the graded window has N−1 extra levels, each adding up to M to the failure sum. "Dominates" therefore holds only after paying extra budget to restore ε. The abstract's "staggering … dominates keeping them together" should say "up to N−1 boundary levels". Table 1 confirms the domination numerically at every computed gap, so this is a wording issue.

**Lemma 3(d)** is correct.
- Given Z, generations are independent.
- A detecting generation contributes at least one detection.
- P(Bin(G,p) ≤ t−1) ≤ t·G^{t−1}·e^{−p(G−t+1)}.
- With heterogeneous p_g ≥ p, the Poisson-binomial lower tail is dominated by the binomial one.
- φ_r is non-increasing in z, so the bound holds uniformly on {Z ≤ z₁}.

This resolves round-6 M1 for t > 1.

**Theorem 5, lower bound.** I re-checked every step.
- The Harris step: there are at most B far instances, each with p ≤ 1/(4B).
- Coverage.
- The telescoping count. With #a ≤ #good, this gives m′ ≥ (m − E\*/δ)·δ/(δ+E\*).
- The Markov steps, with constants 8ε/m′ and 16ε/(m′N_k).
- The per-level inequality σ(e(b)−b) ≥ 1−o(1), with the per-level minimisation giving (1+b)/(e(b)−b).
- The extension to b ≥ 0 and the use of monotone positions. These are the round-6 minor items 4 and 5, and both are now handled.
- The concavity argument is fixed: ρ·e is linear plus 2σβ√(b(1−b)).

Remaining small points:
1. G_j ≤ N_k + N_{k−1} omits level 0 for the first block, which needs +1. This is harmless.
2. Uniformity of the o(1) terms is still asserted from joint continuity, as disclosed.

**Theorem 5, upper bound and part (iii).** Correct for c = 1 and fixed t, via Lemma 3(b) and 3(d) and the staggered ramp. The scope is now right: the lower bound holds for c ≤ 1, the equality only for c = 1. This resolves round-6 M1.

**Proposition 6.** Correct.
- S_strict ≤ c^n gives n ≤ n_c.
- The largest gap is ≥ Δ/n_c.
- A union bound on the level after that gap gives the result.

The statement writes e^{cΔ/n_c} with c meaning the decay constant, in the same sentence where c is the correction probability. Appendix A says so, but the statement itself should use λ.

**Theorem 5 (i)–(ii).** I re-verified these numerically, including 1/(1−ρ) < E\* < 1 + ρ/(1−ρ_s) < 1/(1−ρ_s).

**Unchanged results.** Theorems 1–4 and 6, Lemmas 1–2, Propositions 1–4 and Corollaries 1–3 are unchanged. Earlier rounds checked them and I found nothing new.

## 4. Main concerns

### M1. An unbacked validation number (must fix; substantively harmless)

See §2. The 10⁷-draw "independent rerun" (0.014244 ± 0.000037, z = −0.37) has no code or output. My own 10⁷ run gives 0.0142742 ± 0.0000375, which is consistent with the quadrature but not with the paper's figure at its stated precision (difference 0.8σ, so compatible). Either commit the run or delete the sentence. Under this venue's standard I flag it as an integrity issue, not a correctness issue.

### M2. Significance: the optimal design's value hinges on an unmeasured and doubtful assumption, which is now more central than before (major; carried over and sharpened)

The new headline ("many generations, not many copies") makes the model's treatment of generations do even more work than the sibling framing did.

- **The optimal designs are extreme.** At Δ = 1.6·10⁶ and ρ_s = 0.75, the optimal window trains 98,304 generations spaced 16.7 Elo apart (D = 200, k = 12). Already at Δ = 25,600 it is 512 generations spaced 50 Elo apart.
- **These generations are assumed to fail like independent models.** The model gives them correlation ρ with each other, and independent V factors.
- **The paper itself says this is doubtful.** If successive generations are fine-tunes or distillations of one another, the gain vanishes (§7, §9). In any realistic bootstrapping chain, generations 17 Elo apart would be produced by continued training of one another, not independently. They are the closest thing to "copies" the setting offers. So the model's recommended design sits exactly where its central assumption is least plausible.
- **W1b only partly covers this.** It prices generation training, but not the correlation that cheap generation training would create.
- **Distance-dependent correlation is not modelled.** A model with ρ_win(i) depending on the generation gap i, for example ρ_win(i) interpolating from ρ_s at i → 0 to ρ at large i, is the natural next step. The paper names it but does not compute it. Even one W1-style computation with ρ_win depending on step size h would show whether the graded-window advantage survives when fine-grained generations are more alike. I consider this the single most informative missing experiment, and it needs no model access.

The finite-gap advantage starts at Δ = 800–3,200 Elo, which is earlier than the sibling result, and the paper reports this honestly. But the budget at that point is 10³–10⁴ calls in a stylised Elo game, and no quantity in the model has been measured on an adversarial oversight task: not ρ_s, not ρ_win, not τ, not γ.

### M3. The novelty of the new material is modest (moderate)

- Proposition 5 is a three-line monotonicity observation.
- Corollary 4 is a counting consequence of it.
- Lemma 3(d) is a routine binomial-tail extension.
- The mathematical core (Lemma 3(a)–(c) and Theorem 5's lower bound) is unchanged from round 6, where I already judged it real but moderate novelty.

The conceptual re-framing ("windows are optimal under both objectives") is cleaner and more useful than the sibling framing, and I credit it. But it amounts to the observation that the γ = 0 window result and the strict-success exponent are both achieved by window-type designs. The width and copy regimes differ completely: O(log Δ) with r = 1, against Δ^{w\*} with r = Δ^{Θ(1)}. Calling them "the same structure" overstates the unity.

### M4. The "optimal design" language exceeds what is shown (moderate)

- The abstract and §1 say "the optimal design is a graded window". The exponent is attained by graded windows, but also by sibling rungs (Theorem 5(iii)), so it does not single out the window.
- At finite gaps the window is the cheapest *of the families searched*. Uniform copies are not optimal: W3 saves 2–11%. The search is restricted to a grid with a simple first segment.

The precise statements are in §6.2 ("cheapest structure found"). The abstract and conclusion should match them, for example: "graded windows attain the optimal exponent and are the cheapest design we found at every computed gap".

### M5. The public-data test of the nested structure has little discriminating power (minor–moderate)

- In Table 12 the nested model beats the one-factor model by only 1–8 percentage points of ratio.
- Both models are calibrated on the same panel's own pairwise correlations.
- Both are within about 1.2× nearly everywhere.

The data show that pairwise tetrachoric correlations predict 4–8-way joint failure, which is mostly a property of the Gaussian copula at small s. They do not distinguish the nested structure from one-factor structure with any statistical force. No uncertainty is given for the nested-against-one-factor difference. Please add a paired bootstrap of |log ratio| differences, or soften "tests the nested factor structure". The lineage-cluster bootstrap in Table 11 is now appropriate and resolves round-6 M4.

## 5. Novelty and prior work

My searches (nested scalable oversight with correlated overseers, budget scaling with redundancy, multi-generation oversight) again found no prior budget–gap analysis of multi-generation NSO with correlated overseers beyond Engels et al. (2025). The single-step multi-monitor literature is correctly positioned:
- Koran et al. 2026;
- Jha 2026;
- Zanolini 2026;
- Overman & Bayati 2026.

Lemma 3's two-level orthant asymptotic with a phase change remains, to my knowledge, new. It is a Laplace-principle computation, as the authors say. Overall novelty: real but moderate.

## 6. Reference spot-check (web search)

| Reference | Verdict |
|---|---|
| Overman & Bayati (2026), arXiv:2605.28807, "PMLR 306, 95349–95379" (page range new this round) | The paper exists; authors, title and description (Calibrated Collective Oversight, aggregated auxiliary overseers, conformal calibration) are correct. I could not reach proceedings.mlr.press from this environment to confirm the page range; round 6 confirmed the PMLR v306 listing. |
| Koran et al. (2026), arXiv:2605.15377 | Correct. 12 GPT-4.1-mini monitors from one base; diverse ensembles beat identical ones (2.4×). |
| Jha (2026), arXiv:2608.16190 | Correct title. "Skill rather than lineage governs agreement; decorrelation does not imply complementarity" is accurate. |
| Zanolini (2026), arXiv:2610.29178 | Correct. The author, Luca Zanolini, is now confirmed (arXiv listing), as is "count sources, not votes". The paper's gloss "monitors that share inputs or base models fail together" is fair, though Zanolini's main finding is about shared evidence sources. |
| Bhatt et al. (2025), Ctrl-Z, arXiv:2504.10374 | Correct authors and title. |
| Fu & Koutras (1994), *JASA* 89(427):1050–1058 | Correct. |
| Chiang & Niu (1981), *IEEE Trans. Reliability* R-30(1):87–89 | Correct (DOI 10.1109/TR.1981.5220981). |
| Ladha (1992), *AJPS* 36(3):617–634 | Correct. |
| Engels et al. (2025), arXiv:2504.18530 | Correct (confirmed again in search results). |

No nonexistent or misdescribed reference found.

## 7. Status of round-6 issues

| Round-6 item | Status |
|---|---|
| M1: Theorem 5 false for c < 1, unproven for t > 1 | **Resolved.** The scope is restricted to c = 1; Proposition 6 handles c < 1; Lemma 3(d) proves the t > 1 upper bound. |
| M2: sibling rungs dominated by dense windows | **Resolved.** The paper is rebuilt around graded windows. W1 reproduces and improves my round-6 numbers (84,480 against my 101,100 at Δ = 6,400), and Corollary 4 explains the domination. |
| M3: practical relevance, no measurement | Partly addressed. The regime is now earlier (Δ ≥ 800), but see M2: the new design leans harder on the untested independence of fine-grained generations. |
| M4: V6 statistics | **Resolved.** The lineage × item bootstrap is in, matched panels come from distinct lineages, and "as Lemma 3 predicts" is removed. |
| M5: asymptotics | Reported honestly. |
| Minor items: concavity, b ≥ 0, monotone positions, independent sibling stealth, docstring | Resolved. |
| Review-process labels in the text | Removed. |

## 8. Minor issues

1. The abstract says "0.98–1.12×"; the data and Finding 4 say 0.98–1.13×.
2. Table 11: HellaSwag s = 6 should read 1.13 (output 1.1349), and GSM8K s = 4 should read 1.04 (output 1.0449).
3. Proposition 6's statement uses c for both the correction probability and the decay constant. Use λ in the statement.
4. Corollary 4 and the abstract: "dominates" should be qualified by "up to N−1 boundary levels".
5. Theorem 5, step 2: G_j ≤ N_k + N_{k−1} + 1 in the first block (level 0).
6. §6.1, "|z| ≤ 1.65": three of the four W2 z values are near +1.6. Reporting a combined test, or my independent check above, would pre-empt a reader's worry about bias.
7. The "2.5–21× wider" comparison sets intervals of different statistics side by side: V6 used item-only intervals of a pooled log ratio on different matched panels. Say so.
8. §1 says the window is 1.8× cheaper "at Δ = 1,600 Elo, the largest gap in Engels et al.'s fitted range". Say what defines that range, since Table 9 simply stops at 1,600.
9. The paper is long: six theorems, six propositions, four corollaries and twelve tables. §4.4–4.5 and §6.5–6.7 belong in an appendix.

## 9. Assessment

This round fixes both blocking problems of round 6 cleanly:
- the scope of Theorem 5 is now correct and complete for fixed t, with a proved threshold extension;
- the practical message now matches the model's actual optimum.

The proofs I checked are correct at the level of a careful sketch. Every headline number I checked is backed by shipped code, and my independent quadrature and Monte Carlo agree with the shipped outputs. Reproducibility is exemplary.

One validation sentence (the 10⁷ rerun) is not backed by any committed artifact and must be fixed, and there are three rounding slips.

What keeps the paper at borderline:
- **Significance.** The recommended design trains thousands of closely spaced generations and assumes they fail as independently as unrelated models. That is the assumption a real bootstrapping chain is least likely to satisfy, and the paper does not test sensitivity to it even within its own model.
- **Novelty.** The new theoretical content this round is light (Proposition 5, Corollary 4, Lemma 3(d)). The mathematical core is unchanged.

**Scores:** novelty 6, rigor 7, correctness 7, significance 5, clarity 6, reproducibility 9.
**Overall: 6.0 — minor revision.** Borderline: a solid workshop paper, or a weak accept at a theory-friendly venue.

## 10. Path to a higher score

1. Back or delete the 10⁷-draw sentence, and fix the three rounding slips.
2. Add a distance-dependent cross-generation correlation to W1, for example ρ_win(h) = ρ + (ρ_s − ρ)·e^{−h/h₀}, and report for which h₀ the graded window still beats the panel and the sibling rung. This would convert the paper's main caveat into a result. It is the most valuable addition available without model access.
3. Tone the "optimal design" language down to what is proved: the exponent, and the cheapest design among those searched.
4. Add uncertainty to the nested-against-one-factor comparison in Table 12.
5. Any direct measurement of copy correlation against consecutive-checkpoint correlation on an adversarial monitoring task would raise significance substantially, even at small scale (for example, successive checkpoints of one open model family as monitors on a backdoor-detection set).
