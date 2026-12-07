# Review (Round 4): "Long-Task Difficulty Transfers Across Agents, Not Across Lengths: Forecasting AI Agents on Multi-Day Tasks from METR's Run Logs"

Reviewer role: independent area chair. I read all three earlier reviews and author responses, re-ran the new round-4 code in an isolated copy, ran two extra checks of my own, and formed my own judgement. Earlier scores do not bind me in either direction.

## 1. Summary

The paper has been rebuilt around a new question. To forecast an agent's success on tasks longer than it has been measured on, one needs the difficulty ("location") of those tasks. It can come from (i) the agent's own short tasks, extrapolated in length, or (ii) other agents' runs on the long tasks, with the new agent placed by its short-task runs (item-response linking). On METR's TH1.1 run logs (23,235 runs, 20 agents, 228 tasks) the paper reports:

1. Cross-agent linking beats length extrapolation. Fold design, train < 1 h, targets >= 1 h: MAE 0.071 vs 0.148 (NPMLE) and 0.210 (logistic); paired difference -0.077 [-0.185, -0.039] (40 family-bootstrap draws). Chronological backtest (D = 1 Nov 2025, six agents, >= 4 h): MAE 0.065 vs 0.144.
2. Mechanism: 15-60 min tasks are unusually easy for all agents (posterior shift -2.0 in log hazard), so sub-hour calibration learns too flat a length map.
3. Calibration dose: one run per reference agent per long task suffices; runs from weak agents are "worse than none".
4. "The price is visible": agent-specific elasticities k_a, on top of a shared non-parametric length map, rise with release date (Spearman +0.78, +0.42/yr), outside a 60-simulation null. The paper reads this as the agent x length interaction that violates assumption A1, makes cross-agent forecasts optimistic, and makes ability-shift extrapolations to multi-day tasks optimistic.
5. Replicate structure given pass@1 (now with a power analysis), design (1.75x RMSE, ~3x budget, corrected), and 40 h profile upper limits of 0.05-0.36 with location free below 4 h.

Theory: Theorems 1-2 (classical, credited), Corollary 2.1 (the round-3 Prop. 4, now correctly labelled a restatement), Proposition 3 (retry bracket), and a new Proposition 4 (cross-agent identification, its price, and the per-run Fisher information p(log p)^2/(1-p)).

The revision answers every round-3 request in good faith. The rewrite is a real improvement in framing: the cross-agent comparison is the right question for the METR community, and the analysis is reproducible to the byte. But one of the four headline findings (finding 4, and with it the paper's substantive answer to the research question, "current evidence makes multi-day forecasts optimistic") rests on a misreading of the paper's own assumption A1, and my check of the fitted parameters points the other way. Several other claims are stated more cleanly than the evidence allows.

## 2. Reproduction and number checking

**Re-runs** (copy of `code/` and `data/` in a scratch directory, `OMP_NUM_THREADS=1`):

| Script | What I ran | Result |
|---|---|---|
| `22_cross_agent.py` | draw 0 (`1 0`) and bootstrap draws 1-2 (`1 2 1`) | `cross_agent_draws.csv`, `cross_agent_ushift.csv` identical to shipped (max abs diff 0); draws 1-2 identical to the shipped `_part1` rows (max abs diff 0) |
| `28_cross_agent_summary.py` | on shipped 40-draw part + regenerated draw 0 | `cross_agent_summary.txt` and `cross_agent_table.csv` byte-identical |
| `26_anchor_dose.py` | full | `anchor_dose_summary.txt` byte-identical |
| `27_agent_length_interaction.py` | `2 40` (all 40 draws) | summary identical: Spearman +0.68 [+0.13, +0.80] / +0.78 [+0.34, +0.81], slopes +0.42, LR 20.5 / 50.9 / 13.9, offsets identical |
| `29_interaction_null.py` | `2 60` | `interaction_null.csv` and the appended summary lines byte-identical (null slope range [-0.22, +0.13], Spearman [-0.64, +0.49]) |
| `24_bounds_free_location.py` | full | `bounds_free_location_summary.txt` byte-identical |
| `30_h1_baseline.py` | full | byte-identical |

Not re-run (CPU budget): the 80 new draws of `18_refit_bootstrap.py`, `23_design_repl.py`, `25_power_sim.py`. The `18` pipeline was verified byte-for-byte in round 3 and only the draw range changed; the pairing assertion in `28` (`obs1` equal across the two scripts in every draw) passes, which is a strong integrity check on the 140-draw files.

**Paper against outputs.** I checked every cell of Tables 1, 2, 3, 4, 5, 6 and A1 and every number in the abstract against `cross_agent_summary.txt`, `anchor_dose_summary.txt`, `refit_boot_summary.txt`, `h1_baseline.txt`, `power_sim_summary.txt`, `design_repl_summary.txt`, `bounds_free_location_summary.txt` and `agent_length_interaction_summary.txt`. All match, including the text claims about which intervals exclude 0, the 1.6-1.8 and 1.2-1.8 design ratios, the 0.05-0.36 / 0.05-0.35 upper limits, "6 of 7 >= 2.5", "17/20" coverage, and the null ranges [-0.22, +0.13] and [-0.64, +0.49].

Small discrepancies (none changes a conclusion):

- Sec. 5.2, chronological per-agent errors: `cross_agent_per_agent.csv` gives Claude Opus 4.5 +0.104 and Claude Opus 4.6 -0.075; the paper prints +0.11 and -0.07. So "largest error 0.11" (abstract, Finding 1) should be 0.10.
- Sec. 5.4, "per-agent G-transfer pass^4 MAE 0.041-0.081": the no-SWAA [1 h, 4 h) row has 0.091. The range is correct only for the rows of Table 3.
- Sec. 5.2, band shifts: the paper lists five bands and omits the >= 16 h band (+1.03 [-1.26, +2.10], 5 tasks), which is the band most relevant to the research question.
- The Chinese abstract cites "命题 5" (Proposition 5) and the docstring of `27_agent_length_interaction.py` "Prop. 5"; the paper's proposition is 4.

**No unbacked number; no material mismatch.** Reproducibility remains exemplary.

## 3. Reference spot-checks (web search, Tavily)

| Reference | Result |
|---|---|
| METR (2026c), "AI R&D-relevant model capabilities are improving rapidly and are getting harder to measure", 20 Nov 2026 (new) | Exists. The quoted phrase "generally a harder set of tasks at a fixed time horizon" and the artificial-deceleration discussion are accurate. **But see Major 4: the same post reports pooled TH1.1+TH2 50% horizons of about 40 h for its newest models, which the paper does not mention.** |
| Acar, Craiu and Yao (2013), *EJS* 7:2822-2850 (new) | Exists, details correct, correctly described (covariate effects in conditional copulas). |
| Derumigny and Fermanian (2017), *Dependence Modeling* 5(1):154-197 (new) | Exists, details correct, correctly described (tests of the simplifying assumption). |
| Gijbels, Omelka and Veraverbeke (2017), *Statistics* 51:475-509 (new) | Exists (issue 3), correctly described. |
| Kolen and Brennan (2014), *Test Equating, Scaling, and Linking*, 3rd ed., Springer (new) | Exists, correct. |
| Nguyen and Fithian (2026), arXiv:2610.12466 (re-described) | Exists. Abstract: the spline map is "nearly flat in a region from 2-30 min but close to linear elsewhere". The new description is now accurate, and the NeurIPS tag is gone. The round-3 misuse is fixed. |
| Liu et al. (2026), BRIDGE, arXiv:2602.07267 | Exists; 2PL IRT, latent difficulty linear in log human time. Correct. |
| LessWrong (2026a), "A(nother) look at METR's time horizon..." | Exists; hierarchical Bayesian IRT, tasks of equal duration solved months apart. Correct as cited, but see novelty: it also reports cross-validated prediction of held-out (model, task) pairs and finds that "a difficulty for each task accounts for most of the gain". |
| Ord (2026), Hamilton Weibull reanalysis | Secondary sources confirm Hamilton's Weibull refit (kappa roughly 0.6-0.9 for SOTA models). The paper's "pooled shape near 0.6" is within that; acceptable. |

No fabricated or misdescribed reference. Citation hygiene is now good.

## 4. Novelty

- **What is new:** a head-to-head *forecast* test, on METR's run logs, of cross-agent linking against per-agent length extrapolation, with held-out-agent and chronological designs and a paired refit bootstrap; the calibration-dose experiment; the per-run Fisher information as a design rule for calibrating multi-day tasks.
- **What is not new:** that IRT-style task difficulties learned from other models predict a model's held-out item outcomes. This is standard: tinyBenchmarks (Polo et al., 2024) and its successors predict a new model's benchmark score from a few anchor items; fixed-parameter-calibration / anchor-item linking of new models onto old item parameters is exactly the "Growing Pains" COLM 2026 paper; LessWrong (2026a), which the paper cites, already cross-validates held-out (model, task) pairs on TH1.1 and attributes most of the gain to per-task difficulty. None of the LLM-evaluation linking literature is cited. The paper should position itself against it and claim only what is specific: held-out *lengths*, and the comparison with length extrapolation.
- The comparison is information-asymmetric by construction: the cross-agent forecast sees 16 other agents' outcomes on the very target tasks; the within-agent forecast sees none. That it wins is expected. The informative contrasts are the dose rows (Table 2) and, as I argue below, the trend design. The paper partly does this ("none" row, 0.098) and should foreground it.
- Proposition 4 is, as the paper says, elementary. Its (d) is the textbook cloglog Bernoulli information.

Novelty: modest but real for the METR-forecasting niche; better than round 3.

## 5. Theory, line by line

- **Theorems 1-2, Corollary 2.1, Proposition 3.** Unchanged in substance from round 3, where I verified them; the requested corrections (iff, uniqueness, the 𝓛 slip, "sufficient", location-only drift) are all made correctly. Corollary 2.1(d) now correctly treats the location error as a convention.
- **Proposition 4(a).** Correct: E_w exp(-exp(mu + lam b + tau w)) is strictly decreasing in b for lam > 0. "Given the reference parameters" hides the usual IRT normalisation (b identified up to an affine map fixed by the reference set); state it.
- **Proposition 4(b).** The sketch is circular ("(mu, lam) once tau is fixed; tau fixed by the within-task correlation", but that correlation depends on (mu, lam b, tau) jointly). With >= 2 replicates per task one observes two moments per task, so on >= 2 tasks identification is generically fine, but the proof should say so (count equations, or invoke monotonicity of the pass@1-pass^2 map in tau).
- **Proposition 4(c).** Correct.
- **Proposition 4(d).** Correct: dp/deta = p log p, I = p(log p)^2/(1-p). I confirmed numerically: maximum 0.648 at p = 0.203; 0.214 at 0.01; 0.048 at 0.001.
- **A gap between A1 and the estimator, which matters for Sec. 5.3 (Major 1).** A1 is log Λ_ai = mu_a + lam_a b_i: the agent loading multiplies the *whole* task location, including whatever part of b_i is driven by length. The fitted model (`crossed.py`, `22_cross_agent.py`) is mu_a + k log T_i + lam_a u_i: the loading multiplies only the residual effect u_i, and the length slope is common. The paper says "k log T + lam u_i plays the role of b_i of A1", but with agent-specific lam_a it does not: the estimator imposes a specific agent x length structure that A1 does not.

## 6. Empirical and statistical assessment

### Strengths

- The paired design (same family resample in `18` and `22`, asserted in `28`) is the right way to compare forecasters, and it reproduces exactly.
- Every round-3 request was implemented: power analysis of the real 20-agent test with honest reporting that the observed 1-4 h statistic lies toward widening; withdrawal of "excludes changes of spread"; with-replacement design (my round-3 numbers reproduced); location-free 40 h bounds; full Table A1; 140 within-agent draws; H = 1 baseline; impossible-task caveat in the abstract.
- The chronological backtest and the "trend" (release-date-only) forecast are genuinely useful designs.
- The 15-60 min dip is a clean, task-level explanation of why sub-hour calibration overpredicts 1-4 h, consistent in direction with Nguyen and Fithian.

### Major issues

**1. Finding 4 ("newer agents' success falls more steeply with length"; "the price of cross-agent transfer is visible") misreads A1, and the fitted parameters point the other way.**

- Under A1, agent a's effective length elasticity is lam_a x (d b / d log T). Agents with larger loading lam_a respond more steeply to *every* source of difficulty, length included. A rising k_a is therefore exactly what A1 predicts if lam_a rises with release date. It is not, by itself, an agent x length interaction. The A1-relevant quantity is the ratio k_a / lam_a.
- I refitted the paper's models on all TH1.1 runs (script and log in my scratch space; paper settings 15 x 9 nodes, and finer 25 x 15 nodes with more iterations):

| Model | Spearman(k_a, date) | Spearman(lam_a, date) | Spearman(k_a, lam_a) | Spearman(k_a/lam_a, date) |
|---|---|---|---|---|
| power-law map, paper quadrature | +0.68 | +0.81 | +0.95 | **-0.85** |
| shared bins, paper quadrature | +0.78 | +0.89 | +0.94 | **-0.87** |
| power-law map, fine quadrature | +0.71 | +0.85 | +0.90 | **-0.83** |
| shared bins, fine quadrature | +0.80 | +0.90 | +0.95 | **-0.84** |

- The rise of k_a is almost entirely the rise of lam_a: newer agents are more *discriminating* (sharper item responses), a pattern very common when stronger models become more deterministic. Relative to A1, the length slope per unit loading *falls* with release date. If anything, newer agents are relatively *less* sensitive to length than to the residual task-difficulty dimension. (k_a and lam_a are partly confounded in estimation, which inflates their correlation; but that does not explain a ratio trend of -0.85 that is stable across quadratures.)
- The null simulation (`29`) simulates a common k with the fitted agent-specific lam_a. It tests "no agent-specific length slope at all", not A1. Under an A1-consistent null (k_a = kappa lam_a), the observed rise of k_a would be expected, so "none of 60 simulations reaches the observed value" does not bear on A1.
- Consequences for the paper:
  - "A1 rules out agent x length interactions. Its simplest violation is an agent-specific elasticity k_a" (Sec. 5.3) is incorrect for A1 as stated in Sec. 3.2.
  - The positive bias of the cross-agent forecasts is better explained as a misspecification of the *estimator* (common k, agent-specific lam on u only) than as the "price" of A1. A model that is faithful to A1 (lam_a multiplying k log T + u_i), or one with k_a and lam_a both free, should be run in the fold and chronological designs. If the bias disappears, the "price" story goes; if it remains, the paper has a real A1 violation and should report its sign via k_a / lam_a.
  - The Discussion's and abstract's conclusion that "current evidence makes multi-day forecasts optimistic" rests on this finding. As it stands it is unsupported; the A1-relative evidence leans the other way. Since this is the paper's substantive answer to the research question, this is the most important issue in the revision.
- Smaller points: the Spearman interval [+0.34, +0.81] has its point estimate at its upper edge, which signals a skewed and probably poorly calibrated percentile interval; the LR statistics are non-nested-inconsistent (agent-k LR 20.5 with the power law vs 50.9 with bins, implying the bins add 44 on 6 df given agent k but 13.9 given common k), which the paper rightly declines to use but which also suggests optimisation difficulty in the agent-k fits (with 25 x 15 nodes I get LR 55.3 for the power-law map, not 20.5); and an alternative explanation that cannot be excluded from these logs is time- and token-budget policy (usage-limit terminations, 4.3% of runs) differing across agent generations and biting harder on long tasks. The paper should at least repeat the k_a analysis with usage-limit runs dropped.

**2. The trend design shows that the target agent's own short-task runs add little, which the paper does not say.**

- From `cross_agent_summary.txt`, D = 1 Nov 2025, C = 1 h: chrono (new agents placed by their own < 1 h runs) MAE 0.102 on >= 1 h and 0.079 on [1 h, 4 h); trend (no runs from the new agents at all, ability extrapolated in release date) MAE **0.087** and **0.056**. At D = 1 Aug 2025, C = 1 h: chrono 0.120 / 0.132, trend 0.111 / 0.076. Only at C = 4 h does placement help (chrono 0.065-0.085 vs trend 0.097-0.131).
- So at the 1 h cut, placing a new agent by its own short tasks forecasts long-task success *worse* than release date alone. The value of "linking" comes almost entirely from the other agents' runs on the long tasks; the short-task placement step is weak, especially when short tasks are saturated for frontier agents. This is consistent with Major 1 (placement on short tasks cannot recover an agent's loading where it saturates) and it qualifies recommendation 3 of the Discussion ("forecast new agents by linking them on short tasks"). Report it and discuss it.

**3. The headline chronological result is stated more cleanly than its uncertainty allows.**

- The abstract and Finding 1 give the D = 1 Nov 2025, >= 4 h comparison (MAE 0.065 vs 0.144) without its interval. The paired MAE difference is -0.080 [-0.192, +0.050], and against the logistic -0.064 [-0.219, +0.005]: both include 0. Three of the four chronological rows in Table 1 include 0. With six agents and 40 draws this is expected, but the abstract should give the interval or say "not significant".
- The fold-design MAEs average over eight agents with long-task pass@1 <= 0.1, whose errors are near zero for every method; the round-3 reviewer raised exactly this dilution for the within-agent result. Report MAE over agents with pass@1 in (0.1, 0.9) on the target band as well.
- The calibration-dose table (Table 2) is a single random thinning with no uncertainty, yet the text draws a qualitative conclusion ("worse than none", 0.138 vs 0.098) and builds a mechanism on it. Either bootstrap it (it is cheap: one fold fit is ~30 s) or soften to "in one thinning".
- 40 cross-agent draws remain coarse (the 2.5% quantile is the first order statistic). At ~2 CPU-min per draw, 200 draws is about 2 h on 4 cores.

**4. The answer to the research question ignores the most relevant public number, from a paper the authors cite.**

- METR (2026c), which the paper cites only for "TH2 is harder", reports pooled TH1.1 + TH2 50% time horizons of about 40 h for its newest models (e.g. 40 h, 95% CI 13-2645, and 39 h, CI 12-1253, under standard estimates), with naive extrapolation reaching 200 h by mid-2027.
- The paper's conclusion, "a random 40-hour task of this suite is probably not solved by any current agent more than about a third of the time", concerns agents released up to early 2026. Calling them "current" in December 2026, while citing a November 2026 post whose models are reported at ~40 h horizons, will mislead readers on exactly the question the paper set out to answer.
- These are not contradictory (different agents, different suite, different estimand: a random suite task vs a 50% horizon of a logistic fit, with enormous CIs). But the paper must (i) date its agents explicitly ("agents released up to February 2026"), (ii) report METR's newer horizons and explain how its own estimand relates to them, and (iii) note that its prospective predictions (i)-(iii) could already be partly checked against METR's published TH2 summaries even without run-level data.
- More generally, the 40 h profile limits are still per-agent length extrapolations beyond the longest task (30 h) under a power law fitted on 55 tasks (5 >= 16 h), with k_long at the grid edge for five of seven agents, i.e. the very route the paper shows fails. The bins model (Sec. 5.3) has the >= 16 h offset *below* the 4-16 h offset (0.36 vs 0.77) under a common k of 1.70, which suggests a local slope much flatter than the per-agent k_long of 3-4. The paper should reconcile these two readings of the >= 4 h data before quoting 40 h numbers.

### Minor issues

- Make the implemented model's departure from A1 explicit in Sec. 4 (see Theory).
- Prop. 4(b) proof: see Theory.
- "Every number ... from code or a cited source": the claim that Nguyen and Fithian's flat 2-30 min region "agrees in direction" with a 15-60 min dip is fine, but the overlap is only 15-30 min; say so.
- The ushift band means are not centred (their task-weighted mean is about -0.6), so "relative to the common power law" is ambiguous; report them relative to the suite mean or explain the centring.
- Rounding slips listed in Sec. 2; the omitted >= 16 h band; Prop. 5 vs 4.
- Per-agent G-transfer MAE range should include the no-SWAA [1 h, 4 h) row or say which rows it covers.
- The "agent design" paragraph's "recent agents' success falls more steeply with length" inherits Major 1.

## 7. Does the conclusion follow?

**Supported:**

- On TH1.1, forecasting an agent's mean pass@1 on held-out long tasks with other agents' runs on those tasks beats per-agent length extrapolation (fold design, intervals exclude 0); the 15-60 min dip is a plausible task-level mechanism.
- One run per reference agent per long task is about as good as all runs (point estimate).
- Replicate metrics at longer lengths follow from pass@1 there plus H from shorter tasks, with moderate power against a widening; the design result (about 3x budget) is correct.
- Month-scale success is not identified.

**Not supported as stated:**

- That newer agents exhibit an agent x length interaction violating A1, that it is the "price" of cross-agent transfer, and that it makes multi-day forecasts optimistic (Major 1).
- That placing a new agent by its own short tasks is what makes the linked forecast work (Major 2).
- The chronological result as a clean win (Major 3).
- The 40 h limits as a statement about "current" agents (Major 4).

## 8. Requests

1. Re-examine Sec. 5.3 in terms of A1: report lam_a and k_a / lam_a against release date; replace the null simulation with an A1-consistent null (k_a = kappa lam_a); rerun the fold and chronological forecasts with an A1-faithful estimator (loading on the full location) or with both k_a and lam_a free; revise Finding 4, the abstract and the Discussion accordingly. Repeat with usage-limit runs dropped.
2. Report and discuss the trend-vs-chrono comparison (Major 2).
3. Give intervals for the chronological headline in the abstract; add MAE over non-floor agents; bootstrap Table 2; raise the cross-agent draws to ~200.
4. Date the agents, report METR (2026c)'s ~40 h horizons for newer models and relate the estimands; reconcile per-agent k_long of 3-4 with the shared-bins offsets beyond 16 h.
5. Cite and position against IRT-based performance prediction and anchor-item linking in LLM evaluation (tinyBenchmarks; fixed-parameter calibration), and LessWrong (2026a)'s held-out-pair cross-validation.
6. Fix the minor slips (0.11 vs 0.10, -0.07 vs -0.075, omitted band, Prop. 5).

## 9. Scores

| Criterion | Score (1-10) |
|---|---|
| Novelty | 5 |
| Rigor | 5 |
| Correctness | 5 |
| Significance | 5 |
| Clarity | 7 |
| Reproducibility | 9 |

**Overall: 5/10 (weak reject at a top venue; a good workshop paper).**

**Decision: major revision.**

The rewrite asks the right question and answers its first half well: on METR's suite, long-task difficulty is far better learned from other agents' runs than from an agent's own shorter tasks, and every number is reproducible. But the paper's substantive answer to "can agents do multi-day tasks?" now hinges on Finding 4, and Finding 4 tests the wrong null: the rise of agent-specific elasticities is what A1 itself predicts from rising agent loadings, and relative to those loadings the length slope falls with release date. Together with the unreported weakness of short-task placement, the stated-but-not-significant chronological headline, and silence about METR's own ~40 h horizons for newer agents, this keeps the paper below the acceptance bar.

**The single most valuable change:** redo Sec. 5.3 and the cross-agent forecasts with an estimator faithful to A1 (or with k_a and lam_a both free) and an A1-consistent null. Whichever way it comes out, it settles whether the "price" exists and in which direction multi-day forecasts are biased, which is the paper's answer to its research question.
