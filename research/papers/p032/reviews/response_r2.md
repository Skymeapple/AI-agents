# Response to the Round-2 Review

We thank the reviewer for a careful review: full reproduction, a line-by-line proof check, and a reference audit. The review scored novelty and significance at 5 and identified the binding issue: our main results were clarifying but close to structural consequences of the model, and the decisive quantities were unmeasured. We took that as the main problem to solve rather than patching around it. Section 1 explains the new contribution. Section 2 answers each point.

The paper has a new title: **"Correlation Sets the Price of Nested Scalable Oversight: Budget Exponents for Same-Generation Panels and Cross-Generation Windows"**. Theorem numbering changed:

| Old | New |
|---|---|
| Theorem 3 | Theorem 1 |
| Conjecture 3′ | Conjecture 1 |
| Prop. 4 | Prop. 3 |

The new results are Lemma 1, Theorems 2–4 and Corollary 1.

---

## 1 Diagnosis and the new contribution

**Why the previous version was not a strong accept.** Its main comparison, cross-generation versus same-generation redundancy, was made at small fixed budgets (16 and 32 games). There the answer was "it depends", by constant factors that shifted with the grid. Two of its headline findings were structural consequences of the model, as the reviewer said. A reader learned *which* design wins in which corner of a hand-chosen grid, but not *why it matters at scale*.

**What we now show.** We asked how the minimal budget for a fixed target success scales with the capability gap Δ, which is the quantity NSO is about.

- **Lemma 1.** Under a one-factor correlation ρ, the probability that r overseers all miss decays only as r^{−(1−ρ)/ρ+o(1)}, whatever their accuracy. We give explicit two-sided bounds.
- **Theorem 2.** Same-generation panels with copy correlation ρ_s ∈ (0,1) have minimal budget **Δ^{1/(1−ρ_s)+o(1)}**. The lower bound holds over all level placements: every one of ~Δ levels must be caught, and correlated copies buy reliability only polynomially.
- **Theorem 3 and Corollary 1.** Cross-generation windows need **O(Δ log²(Δ/ε))** for every ρ < 1, through an elementary run argument: 1 − S ≤ n·q̄^k + P(Bin(k, q̄) ≥ k−K+1) + M_K(q̄, ρ). The budget ratio between the two families therefore grows as Δ^{ρ/(1−ρ)}. Correlation changes the *exponent*, not a constant.
- **Theorem 4.** A design-independent ceiling: S_target ≤ 1 − M_K(q\*, ρ) for any topology, copies, γ, c and t, where q\* is the miss probability of the strongest overseer that can exist below the target. This is the correct replacement for the false "below 10⁻³ everything fails" claim the reviewer caught.
- **Finite-gap evidence (Table 1).** Exact minimal budgets for 90% target success at Δ = 25,600:

  | ρ | panels | windows |
  |---|---|---|
  | 0.5 | 28,282 | 2,420 |
  | 0.75 | 33.5 million | 4,269 |
  | 0 | 828 | 1,242 |

  Panels win at ρ = 0. Fitted slopes are 1.79 and 3.16 for panels (theory 2 and 4) and 1.11–1.14 for windows.
- **Public-data test of the premise (Section 6.3).** This is the reviewer's "decisive quantities are unmeasured" point, addressed as far as we can without model access. On 395 Open LLM Leaderboard models and five benchmarks:
  - joint failure of 64 similar-accuracy models is 0.015–0.12, against 10⁻⁶ to 10⁻⁵⁰ under independence;
  - a one-factor model fitted only to pairs predicts it within a factor of 0.76–1.36;
  - same-lineage fine-tunes are more correlated than different-lineage models at matched accuracy by 0.04–0.35, a proxy for ρ_s > ρ;
  - correlation falls with the capability gap.
- **The Engels et al. fits (Section 6.4).** We use their actual fitted parameters, from their public notebook, and reproduce the notebook's printed values to 14 digits.

We think the following are things an expert would not have known: correlation turns same-generation redundancy into a polynomially super-linear budget while cross-generation windows stay near-linear; and real LLM error populations have exactly the slowly decaying joint-failure structure that produces this.

**What we found against ourselves, and report.**
- The separation depends on assumption (F): stealth is drawn afresh per level. When part of the stealth persists across levels, the advantage shrinks. At Δ = 6,400 the panel-to-window budget ratio falls from 4.6 to 1.4 (S6).
- With uncorrelated errors, panels are cheaper.
- The one-factor fit to public data stops being quantitatively accurate if near-universally failed items are removed. It then overpredicts by 4–20×, although joint failure stays far above independence.
- With expensive human checks (A = 4) and low correlation, the cross-generation advantage at small budgets mostly disappears.

All four are in the abstract, results or limitations.

---

## 2 Point-by-point

### Section 3 of the review (major): "all designs fail below 10⁻³" contradicted by our own outputs

**Agreed; the claim was wrong.** It has been removed from the abstract, both summaries, the Discussion and the Conclusion. Section 6.5 now states the correction explicitly with the reviewer's counterexample. Among the 40 settings with p_direct < 10⁻³ (`r2_s7_reanalysis.json`):
- the median graph gain is 0.0006;
- 4 settings have a graph gain > 0.1, and 6 have some family > 0.1;
- the maxima are graph 0.633 and chain-r 0.873, in our own symmetric regime at Δ = 1,600.

We replaced the empirical heuristic with a theorem, Theorem 4. What bounds every design is q\*, the miss probability of the strongest possible overseer at the target's level, not p_direct. In the symmetric regime q\* = 0.15 at every Δ, which is why designs can still succeed there. On the fitted Backdoor Code curve q\* → 1, which is why everything fails there. Theorem 4 is checked on 300/300 random designs (S8).

### Section 2: non-trivial denominators

Done. Section 6.5 reports winner counts over non-trivial settings, where the best design is ≥ 0.05; 23–28 of 36 per cell qualify (`r2_s7_reanalysis.json`). The reviewer's recomputed values are confirmed:
- ρ = 0.9, B = 32: graph best in 23/24;
- ρ = 0, ρ_s = ρ, B = 32: cross-generation ≥ chain-r in 24/28;
- ρ = 0, B = 16: chain-r best in 20/27.

### Section 4, M1: use the Engels et al. fitted parameters

**Done.** In this environment arXiv is blocked but GitHub is reachable. Their public theory notebook (`elo/theory-predictions.ipynb`) lists the linear Guard and Houdini fits. Our optimiser reproduces its printed optimal-chain values at Δ = 400 (0.1106, 0.5136, 0.2757, 0.0980) to at least 14 significant digits.

These differ from the headline percentages in the paper's text. We say so and do not speculate about why. Three of the four fitted games are Guard-steeper, and Backdoor Code is Houdini-steeper (0.72 vs 1.95). The fitted games are used in Table 3 (minimal budgets), Table 4 (Theorem 4 for Backdoor Code) and S5 (design study with expensive human checks). The notebook fits are linear, so plateaus are still omitted (Limitations). The old calibrated games are kept only in Section 6.5.

### Section 4, M4: new instance of an over-generalised claim

Fixed (see above). We also re-checked every summary sentence against its table. For example, the claim that windows overtake panels "from Δ ≈ 400–3,200 onward" is stated per ρ and matches Table 1.

### Section 5: the proof is correct but "standard"; cite the consecutive-k-out-of-n literature

**Agreed and done.** Section 2 now cites Chiang & Niu (1981) and Fu & Koutras (1994), verified by web search. It says plainly that Theorem 1's q^k scaling is the kind of result that literature contains, and that our DP is a Markov-chain imbedding. Theorem 1 has been moved to a supporting role, with its proof in Appendix A.

The new theorems are not perturbation arguments. Theorem 2 has a matching lower bound over all level placements, and Theorem 4 is a design-independent ceiling. The ingredients are classical (Gaussian tails, Slepian's inequality, run bounds). We make no claim of mathematical depth. The claim is that the *exponent separation* they jointly imply for NSO was not known.

### Section 6: two headline findings are structural consequences of the model

**Agreed.** Section 6.5 now says explicitly that two findings are model properties, not empirical findings:
- "chain-r wins on strict success" is near-structural at ρ_s = ρ;
- "graphs are never worse than the chain" holds by construction.

Neither is a headline any more.

### Section 7: grid dependence; missing ablations

- **Grid dependence.**
  - The winner counts are now labelled descriptive.
  - The main result is no longer a grid count. It is an exponent, proved and then checked on two intercepts (β = −300, −200) and on the fitted games.
  - Slopes for β = −200 are 1.18, 1.40, 1.91 and 3.48 (panels) and 1.09–1.11 (windows), consistent with β = −300.
- **Expensive human (anchor) checks: added (S5).** Each human-overseen game costs A ∈ {1, 4, 16}. Among non-trivial settings, cross-generation ≥ chain-r falls as follows:

  | budget | ρ = 0 | ρ = 0.5 | ρ = 0.9 |
  |---|---|---|---|
  | A = 1, B = 32 | 9/11 | 10/10 | 10/10 |
  | A = 4, B = 32 | 3/10 | 8/10 | 10/10 |

  At A = 16 no cross-generation design fits within B ≤ 32. This is reported as a limitation of cross-generation designs at small budgets.
- **Topology-aware adaptive adversary.** We did not build a full adaptive adversary. We added the closest tractable stress test, persistent stealth: an attack component that fools all generations alike (S6). It is reported as the main caveat on the separation.
- **Larger hybrid space.** Not extended. The asymptotic results make the point instead: hybrids inherit the window rate (Remark 3 after Corollary 1).

### Section 9, minor points

1. **Non-trivial denominators.** Done (Section 6.5).
2. **The "about half" hybrid claim.** Now qualified: hybrids are best in 15/28 low-correlation non-trivial settings at B = 32 and 0/27 at B = 16.
3. **Debate entries of 1.00.** Flagged as an artefact of m_H ≈ 0 and omitted plateaus (Section 6.5). The fitted Debate game (m_H = 0.049) also gives target success near 1 for graphs, for the same reason.
4. **Missing "chain best" column.** Added to the robustness table: chain best in 0, 0 and 2 settings, so 18 + 53 + 2 = 73.
5. **Hardware.** The reference hardware (4-core Xeon @ 2.10 GHz) and per-experiment wall times are stated in Section 5 and `code/README.md`. The new experiments take about 42 minutes in total, and no single run exceeds 17 minutes.
6. **"Reviewer question" phrases.** Removed.
7. **O(q_k) versus O(q₁) in the conjecture.** We now state Conjecture 1 as O(q₁), the order the numerics show.
8. **Reliability-theory citation.** Added (see the Section 5 reply above).

### Section 8: Zanolini attribution

Verified. The arXiv listing (export.arxiv.org API result, found by web search) gives the sole author as Luca Zanolini, and the listing title matches. The new references (Beeching et al., 2023; Polo et al., 2024; Chiang & Niu, 1981; Fu & Koutras, 1994; the Engels et al. code repository) were each verified by web search or direct retrieval.

### Path to a higher score (reviewer's list)

1. **Use the fitted parameters.** Done (Section 6.4).
2. **Adaptive adversary and expensive anchor.** The expensive anchor is done (S5). For the adversary, a persistent-stealth stress test is done (S6); a fully adaptive adversary is not.
3. **A real-model ladder.** We still have no model access. In its place we ran the strongest test available offline: a public-data test, on 395 real models, of the error-dependence structure that drives the new theorems (Section 6.3). We state clearly that it tests the dependence assumption, not oversight. The protocol and four pre-registered predictions (Section 7) now include the persistent-stealth share τ and the ceiling q\*.

---

## 3 Integrity notes

- **Provenance of numbers.** Every new number comes from code run here: `experiments_r2.py` S1–S8 and `public_data.py`. Outputs are in `results/r2_*.json`, `fig_r2_scaling.png` and `fig_r2_public.png`, and logs are in `r2_s2.log`, `r2_s56.log` and `r2_public_data.log`.
- **Data provenance.** The public data file was re-downloaded and re-extracted in this session and is byte-identical to the stored `.npz`; its hash is in `code/README.md`. The Engels et al. fit parameters were checked against the notebook source retrieved in this session.
- **Round-1 and round-2 outputs.** E1–E8 and R0–R7 were not rerun. They are unchanged and were reproduced byte-identically by the reviewer.
- **One exception to the code-only rule.** The S6 wall time in `r2_run_log.json` was entered by hand from `r2_s56.log`. The S5 aggregation crashed on a missing key the first time; we fixed it and reran S5.
