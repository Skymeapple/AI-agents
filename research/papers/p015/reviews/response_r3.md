# Response to Review Round 3

We thank the reviewer for a third full reproduction, including an independent with-replacement rerun of our design comparison, which turned out to be correct. We agree with the overall verdict. Round 3's organising result (Proposition 4) was the Oakes diagonal with an arbitrary Λ₀ under a new name. Its "shape transfers" claim had no power analysis. Its design gain was inflated. Its 40-hour bounds rested on a power law that our own forecast test rejects.

The paper has been rewritten around a new question and has a new title: **"Long-Task Difficulty Transfers Across Agents, Not Across Lengths: Forecasting AI Agents on Multi-Day Tasks from METR's Run Logs."** Round 3's material is kept only where it survives the reviewer's corrections. All new numbers come from nine new scripts (`code/22`–`30`) and from 80 additional draws of the round-3 bootstrap (`18_refit_bootstrap.py 3 80 61`). Outputs are in `results/`, and `run_all.sh` and `README.md` are updated.

## Why round 3 was not a strong accept, and what is new

**Diagnosis.** Every result in round 3 was about what *one agent's* runs can tell you about longer tasks. That question has a classical answer: the location of long tasks is not identified, and replicates do not help (Elbers–Ridder, Heckman–Singer, Honoré, Oakes). Our empirical contributions there could only confirm the classical answer on METR data, which is why they read as incremental. The reviewer's sharpest example made the point. Our length extrapolation missed GPT-5.2 by −0.33 and Claude Opus 4.5 by +0.19 on ≥ 4 h tasks, and those are the agents whose 40-hour success we were bounding.

**New question.** Every agent in METR's suite attempts the same tasks. So the location of a long task need not come from shorter tasks. It can come from *other agents'* runs on that task, with a new agent placed by its short-task runs (item-response linking). Does this second route work on real data, what does it cost, and what does it assume? As far as we can find, nobody has tested it as a *forecast* of long-task success against length extrapolation. BRIDGE (Liu et al., 2026) and Nguyen and Fithian (2026) use IRT to *estimate* horizons. They do not test held-out or future agents on held-out lengths.

**New contribution 1 — theory (Proposition 4, Sec. 3.2).** It is elementary, and the paper says so. It states which assumption replaces which:

- (a, b) Under an agent-invariant ordering of tasks (A1), a long task's location is identified from reference agents' runs on it alone. A target agent's success on it is then identified from the target's short-task runs. The direction that Theorem 1(c) leaves unidentified across lengths is identified across agents.
- (c) The price is an agent × length interaction. It is untestable for the target agent, but testable among the reference agents.
- (d) One run carries Fisher information *I*(*p*) = *p*(log *p*)²/(1 − *p*) about a task's location. *I* is maximal (0.65) at *p* ≈ 0.20, falls to 0.21 at *p* = 0.01 and to 0.05 at *p* = 0.001. This turns "calibrate multi-day tasks" into a concrete requirement: some agent must sometimes solve them.

**New contribution 2 — the decisive comparison on TH1.1 (Sec. 5.2, Table 1).** All intervals are paired 40-draw family bootstraps with every model refitted (`22_cross_agent.py`, `28_cross_agent_summary.py`). Draw *b* resamples the same families as draw *b* of the within-agent bootstrap, which the script asserts.

- *Held-out agents* (5 folds of 4; the other 16 agents keep their long-task runs), training below 1 h, targets ≥ 1 h:
  - cross-agent forecast: bias +0.038, MAE **0.071**;
  - the agent's own NPMLE extrapolated in length: MAE 0.148;
  - METR's logistic: MAE 0.210;
  - paired MAE difference −0.077 [−0.185, −0.039].
  - At *C* = 4 h the MAEs are 0.052, 0.094 and 0.072.
- *Chronological backtest.* Long tasks are calibrated only on agents released before 1 Nov 2025, and the six later frontier agents are forecast on ≥ 4 h tasks:
  - cross-agent MAE **0.065**, with per-agent errors +0.08, −0.05, +0.11, 0.00, −0.07 and +0.08;
  - length extrapolation MAE 0.144, with GPT-5.2 at −0.33.
- *Release date alone* (no runs at all from the new agents): MAE 0.087–0.097. This is no worse than length extrapolation from their own short tasks. The bias is negative (−0.09 [−0.13, −0.01]): late-2025 agents were ahead of a linear-in-date ability trend.
- *Mechanism.* Tasks of 15–60 min are easier, for all agents alike, than the suite's power law implies: posterior mean shift −2.01 [−2.50, −0.86]. This is why sub-hour calibration overpredicts 1–4 h tasks. Other agents' runs on those tasks reveal it, and one agent's sub-hour runs cannot. It agrees in direction with Nguyen and Fithian's flat 2–30 min stretch.
- *Calibration dose* (Table 2, point estimates):
  - one run per reference agent × long task is as good as all runs (MAE 0.069 vs 0.071 at 1 h; 0.043 vs 0.052 at 4 h);
  - four reference agents are nearly as good (0.081);
  - runs only from agents with long-task pass@1 < 0.15 are *worse than none* (0.138 vs 0.098).

**New contribution 3 — the price is visible (Sec. 5.3).** We fit a shared non-parametric length map (free bin offsets common to all agents) plus agent-specific elasticities *k*ₐ:

- *k*ₐ rises with release date: Spearman +0.78 [+0.34, +0.81], slope +0.42 per year [+0.19, +0.70] (40 draws).
- Under the null of no interaction we simulated 60 data sets from the fitted common-*k* model on the real design, which builds in ceiling and floor effects. The null slopes have 95% range [−0.22, +0.13]. None of 60 reaches the observed value.
- So newer agents' success falls off more steeply with length. This explains the positive bias of cross-agent forecasts, and why weak anchors bias most.
- It also implies that an ability-shift extrapolation to multi-day tasks is biased upward. This is the substantive answer the paper now gives to the research question, together with what kind of data would settle it.

We think contributions 2 and 3 are the "I did not know that, and it matters" results the reviewer asked for:

- the error in forecasting long-task success comes from extrapolating in *length*, not across *agents*;
- a handful of single runs by capable agents removes most of it;
- recent progress has been relatively concentrated on shorter tasks.

We claim no breakthrough. The chronological rows rest on six or eight agents, and Sec. 7 lists the limits.

## Point-by-point response

### Major 1 — "Shape transfers" over-claimed; power analysis of the real 20-agent test

**Agreed, and done** (`25_power_sim.py`; Sec. 5.4, Table 4).

- *Simulation design.* Truth is the crossed model fitted to TH1.1, with all 20 agents, the 228 shared tasks and the real run counts. Above 1 h the spread is multiplied by 0.4, 0.7, 1, 1.3 or 1.6, plus a 30%-impossible scenario. There are 25 data sets per scenario, each analysed exactly like the real data.
- *Power over ≥ 1 h* (pass^4 given pass@1):
  - against a 1.6-fold widening: 0.36 (G-transfer) and 0.48 (beta);
  - against a 0.4-fold narrowing: 0.40 and 0.84;
  - against 30% impossible tasks: 0.08 and 0.12.
- *Observed values.* Over ≥ 1 h they lie inside the no-change region and are as close to the widening mean as to no change. Over [1 h, 4 h) both pass^4 statistics fall just *outside* the no-change region, toward widening or impossible tasks: −0.047 against [−0.033, +0.057] for the G-transfer, and −0.008 against [−0.002, +0.050] for beta.
- *Revised text.* "Consistent with a length-invariant shape over ≥ 1 h; cannot exclude a moderate widening; at 1–4 h the data lean toward one." Round 3's "excludes changes of spread" is withdrawn explicitly, and the abstract now reports the unfavourable direction.

### Major 2 — Low-power test in the high-H regime; better baselines; which hypothesis is supported; impossible-task caveat

- **Baselines.** Added the *H* = 1 predictor, pass^*j* = pass@1 (`30_h1_baseline.py`). It misses pass^4 by +0.07 to +0.10, and every interval excludes 0. The homogeneous predictor misses by −0.11 to −0.18. The transfers sit between, within ±0.05, so the test is not vacuous. The power analysis above quantifies how far it falls short. We did not add a beta law with *H* taken from another band.
- **Which hypothesis.** Agreed. The paper now says that beta(*H*) at constant *H* is not a shape-invariant model, that its success supports "*H* is roughly constant in length" (Sec. 5.1; Merlet, 2026), and that the shape-invariant G-transfer does somewhat worse: per-agent pass^4 MAE 0.041–0.081 against 0.022–0.047.
- **Impossible tasks.** The caveat is now in the abstract ("Part of what we call location error may instead be a growing share of impossible or mis-scored long tasks, which none of our tests can separate from difficulty"), in the Conclusion's framing and in the first limitation. The phrase "a single number per length" is gone.

### Major 3 — Design gain inflated by sampling without replacement

**The reviewer is right**, and we reproduce the reviewer's numbers (`23_design_repl.py`; Sec. 5.5, Table 5).

- With replacement, the pass@1 RMSE ratio B/A is 1.77, 1.76 and 1.74 at *R* = 16, 32 and 48, i.e. a variance ratio of 3.0–3.1. That is Kish's 1 + 3*H* at *H* ≈ 0.7.
- The headline is now "1.75 times lower RMSE, about three times the budget".
- Our round-3 sentence that the finite pool mattered only at *R* = 48 was wrong, and it is withdrawn.
- The G-transfer and the beta transfer are now reported side by side, and design B is also given the transfer ("B + transfer"). It does not rescue B (pass^4 0.103–0.179), because B's pass@1 is the bottleneck.

### Major 4 — 40 h bounds not conditioned on the stable regime; frontier out-of-window errors

**Done, three ways.**

1. **Location free below 4 h** (`24_bounds_free_location.py`; Table 6). We use free bin offsets below 4 h and a power law only above 4 h, with *k*_long profiled.
   - The elasticity beyond 4 h is steep: ≥ 2.5 at the profile maximum for 6 of 7 frontier agents, and at the grid edge (4.0) for 5.
   - The 40 h profile upper limits are 0.05–0.36 (round 3: 0.21–0.42). The lower limits are not identified.
   - We state that these are profile ranges, narrower than full LR sets, resting on 55 tasks ≥ 4 h and 5 ≥ 16 h.
2. **Per-agent out-of-window errors** for the Table 6 agents (train < 4 h → ≥ 4 h, NPMLE): +0.06, +0.19, −0.33, +0.07, +0.16, +0.05 and −0.22. The round-2 out-of-window LR bounds contain the observed mean for 7/7 of them and 17/20 overall, but they are wide (e.g. [0.03, 0.51]).
3. **The structural fix.** The cross-agent forecast cuts the frontier agents' out-of-window errors to at most 0.14 in the fold design and 0.11 in the chronological design (`cross_agent_per_agent.csv`). The Discussion's sentence about bounds "within the range where location was stable" is replaced.

### Major 5 — Selective rows in Table 1

**Done.** Appendix Table A1 shows all 16 configurations that `18_refit_bootstrap.py` computes, including the 2–8 h\* row and all SWAA-excluded rows with and without never-solved targets, now with 140 draws. The text's claims about which intervals exclude 0 are rewritten against the full table. With 140 draws the NPMLE ≥ 2 h lower limit is −0.000, not +0.002, so that claim is removed.

### Theory requests

- **Proposition 4 recast.** It is now Corollary 2.1 of Theorem 2 with an arbitrary location function, and the paper calls it a restatement: in shared-frailty models covariates act on the margins and not on the Archimedean copula.
- **"Iff" and "uniquely".** Removed. The corollary now says that (*a*, *V*) are identified only up to a common translation, that the location error Δ is a *convention* (training-window normalisation, shift to match observed pass@1), and that correct location and shape is sufficient, not necessary.
- **The 𝓛 slip.** Fixed. 𝓛 is strictly decreasing whenever e^*V* > 0 a.s. With an atom at +∞ it is bounded below and 𝓛⁻¹ is defined only above that mass.
- **"Any drift".** Clarified: the corollary covers location drift only, not drift of spread (Theorem 1(c) with heteroskedastic ε).
- **"Sufficient".** Removed, together with the claim that *m* = 1 is optimal for the likelihood estimator. Only the Kish variance of the mean of per-task means is used.
- **Simplifying-assumption literature.** Cited and related: Acar, Craiu and Yao (2013), *EJS* 7:2822–2850; Derumigny and Fermanian (2017), *Dependence Modeling* 5:154–197; Gijbels, Omelka and Veraverbeke (2017), *Statistics* 51:475–509. All three were verified by web search. Our check is a special case: an Archimedean diagonal with exchangeable replicates.
- **Proposition numbering.** The former Prop. 4 is now Corollary 2.1, and the new cross-agent result is Proposition 4.

### Minor issues

- **Number of bootstrap draws.** Raised from 60 to 140 for the within-agent bootstrap. The cross-agent bootstrap has 40 paired draws. This is short of the 500–1,000 suggested, which our CPU budget did not allow alongside the new analyses, and the Limitations say so.
- **Location Δ.** The "6 of 14" result is moved to the Appendix and described as consistent with a location excess between 1 and 4 h, and also with no change of slope after 4 h. The Discussion no longer says that the curve "has already bent once". It says that length extrapolation "failed once inside METR's range", which refers to the forecast test, not to a kink.
- **"Excluding SWAA lowers both limits".** That sentence is gone with the round-3 bounds table.
- **Per-agent misfit in fig_transfer (b).** Now acknowledged in Sec. 5.4 (G-transfer under-predicts some frontier agents' pass^4 by 0.1–0.2).
- **Within-band location.** The band-level test uses the fitted within-band map. Corollary 2.1(d) now makes the normalisation explicit, so the test is no longer described as free of location assumptions.
- **Chinese abstract.** Rewritten in parallel with the English abstract, including the impossible-task caveat and the power result.
- **Presentation slips.** The source bracket is fixed. `fig_transfer.png` panel (c) now uses the with-replacement design and names the beta(*H*) transfer in its legend. Sec. 4 now describes design A's transfers correctly.

### Reference requests

- **Nguyen and Fithian (2026).** The reviewer is right: they report a near-flat difficulty stretch between 2 and 30 min, which our round-3 sentence about window *k* ≈ 1 contradicted. We re-read the abstract (arXiv:2610.12466). The paper now cites them for the flat stretch and relates it to our finding that 15–60 min tasks are unusually easy, as an agreement in direction only. The "(NeurIPS 2026)" tag is removed because we could not confirm it.
- **Ghosh (2026).** We found it only as cited in Zhao (2026) and could not locate the primary document, so under our citation rules we do not cite it.
- **New references, all verified by web search.**
  - Kolen and Brennan (2014), *Test Equating, Scaling, and Linking*, 3rd ed., Springer.
  - METR (2026c), "AI R&D-relevant model capabilities are improving rapidly and are getting harder to measure", 20 Nov 2026. We quote its statement that the new TH2 tasks are "generally a harder set of tasks at a fixed time horizon". Its run-level data are not in the public repository, whose head is still the pinned commit, so we could not test against it.
  - The three conditional-copula papers above.
- **Removed references.** METR (2025), on domains, is no longer used.

## What did not change

- Theorems 1–2 (classical, credited) and Proposition 3 (retry bracket) are unchanged apart from the caveats requested.
- Round-2 and round-3 scripts and outputs are unchanged except as follows: `18` gained a start-index argument, `21` pools all bootstrap parts and draws the with-replacement design panel, and `fig_transfer.png` and `refit_boot_summary.txt` were regenerated with 140 draws. The 60-draw `refit_boot_draws.csv` is unchanged, and the new draws are in `refit_boot_draws_part61.csv`.
