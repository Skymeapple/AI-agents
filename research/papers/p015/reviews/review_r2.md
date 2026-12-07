# Review (Round 2): "Replicates Buy Hazard, Not Length: What Repeated Runs Can and Cannot Tell Us About AI Agents on Multi-Day Tasks"

Reviewer role: area chair level, independent. Venue: ICLR 2027 (evaluation methodology / datasets and benchmarks). I read the round-1 review and the authors' response, but formed my own view of the current paper.

## 1. Summary

The revision is a substantial rewrite. It no longer claims the frailty critique of the pooled Weibull k ≈ 0.6 "Lindy" reading, and credits it to prior public work. It asks what replicate runs in METR's TH1.1 logs identify, and whether that is enough to forecast success on longer tasks. Its contributions are:

- **Theorem 1.** Outcome data identify only the law of (T, p). Within-task hazard shape needs an invariance assumption (frailty law independent of T). Under log-linear location drift only k + δ is identified.
- **Theorem 2 ("replicate–length duality").** Under invariance, M_j(T) = S̄(Λ0⁻¹(jΛ0(T))). This gives G-free identification of the hazard-length map, an overidentifying restriction across j, and the observation that replicates extend identification in hazard, not in length. The authors credit the identity to the diagonal of the Oakes (1989) Archimedean copula.
- **Proposition 3.** A sharp bracket on pass@m given (S̄, H).
- **Method.** An NPMLE frailty model with profiled elasticity k, convex-program likelihood-ratio bounds on long-task success, and an out-of-window ("train < C, predict ≥ C") forecast test.
- **Findings on TH1.1.**
  - Median within-stratum H = 0.61, and about 80% of heterogeneity is shared across agents.
  - The NPMLE elasticity has median 1.77.
  - Every model trained below 1–2 h overpredicts longer tasks; the NPMLE does so by +0.15 on 1–4 h, with family-bootstrap CI [+0.05, +0.26].
  - Models trained below 4 h forecast 4–16/30 h tasks without bias.
  - A piecewise hazard map with a steep 1–4 h segment is preferred (summed LR p = 2×10⁻⁶).
  - 40 h success for frontier agents is bounded to intervals roughly 0.3 wide, and 160 h success is unidentified.

The paper is more honest and more interesting than round 1. Its central empirical message, that short-task calibration did not predict the next factor of four in length on this suite, is useful. My main concerns are three:

- (a) A closely overlapping public preprint on identifying within-task hazards from repeated runs on the same METR data is not cited, and the paper's statement that no prior work uses replicates is likely false.
- (b) The inference behind "the decisive test fails" understates uncertainty in several ways.
- (c) The "kink at 1–4 h" interpretation is less specific than presented. It is entangled with a change of task source (SWAA vs HCAST) at the short end of the training window.

## 2. Reproduction and number checking

I copied `code/` and `data/` to an isolated scratch directory and re-ran the scripts that produce the new round-2 headline results.

- **`12_duality.py`** (4 processes, 20.5 min). All five outputs are **byte-identical** to the shipped files: `duality_summary.txt`, `duality_npmle_k.csv`, `duality_moment_k.csv`, `duality_forecast.csv` and `duality_bounds.csv`.
- **`15_forecast_bootstrap.py` + `17_forecast_subsets.py`.** `forecast_bootstrap.txt`, `forecast_subsets.txt` and `forecast_task_preds.csv` are **byte-identical**.
- **`13_hazard_map.py`** (23.7 min). `hazard_map_summary.txt`, `hazard_map.csv` and `within_family.csv` are **byte-identical**.
- **Not re-run, for time reasons:** scripts 08–11, 16 and the round-1 scripts 01–07. Those were verified byte-identical in round 1 or are unchanged since. I checked the paper's numbers against their shipped outputs.
- **Independent recomputation.** In my own script, using the authors' `npmle` module, I refitted the NPMLE out-of-window forecast (train < 1 h, target [1 h, 4 h)) for all 20 agents. It gives a mean error of +0.1509, which reproduces the paper's +0.151.
- **Data.** The data files match the git-tracked versions. 24,008 rows minus 773 human rows gives 23,235 agent runs from 20 agents, as stated.

I checked the following numbers against outputs, and they **match**:

- Abstract, contributions and Secs. 5.1–5.6: H medians and stratum medians; crossed-model shares 0.19/0.16; invalid-class weights 0.011/0.006.
- The task audit: 17 never-solved tasks, 16 with estimated lengths, 6 near threshold, 5 all-zero, 59 always-solved.
- Prop. 3 coverage (98.9% / 96.6%) and widths (0.033 / 0.065).
- Retry MAEs and long-task pass@4 values.
- Every row of Table 1 that is reported.
- Every cell of Table 2 and the LR-bound coverage (14, 18, 13, 16 and 17 of 20).
- The claim "18 of 20 agents err in the same direction".
- The LOFO range +0.11 to +0.19.
- Every cell of Table 3.
- "12 of 20 agents have a 40 h upper bound below 0.12, all released before Opus 4.5".
- "Every 160 h lower bound ≤ 0.007".
- The four strongest agents' 40 h bounds lying in [0.02, 0.42], since 0.016 rounds to 0.02.
- Moment-k medians 2.10, 2.19 and 2.17, with range 0.08.
- Within-family median 1.42, with 14/20 above 1 and 5/20 CIs above 1.
- Piecewise medians 1.41, 2.91 and 1.80; summed LR 94.8 on 40 df; 6/20 individually significant.
- NPMLE simulation means and the kink scenario +0.12 ± 0.11.
- Misspecification simulation values.
- Design-rule arithmetic: (40/16)^1.8 = 5.2; (40/8)^1.8 = 18; 8^(1/1.8) × 30 ≈ 95 h; 4^(1/1.8) × 2 h ≈ 4.3 h.

**Small mismatches and labelling errors** (none fatal):

1. **Abstract and Sec. 1(c)/(3):** "Calibrated on tasks under 4 h, the same models predict 4–30 h tasks without bias: +0.01, CI [−0.06, +0.08]." The +0.01 / [−0.06, +0.08] figures are for the **[4 h, 16 h)** band. For all tasks ≥ 4 h (4–30 h) the result is +0.021 [−0.053, +0.091]. Either label is defensible, but the number and the label must match.
2. **Sec. 5.4 (3):** "logistic, Gaussian and NPMLE ... CIs covering 0". No bootstrap CI is computed for the Gaussian frailty model. `15_forecast_bootstrap.py` stores only logistic and NPMLE predictions.
3. **Sec. 5.3:** "Fig. `fig_duality.png`a shows the NPMLE reproducing pass@1, pass^2 and pass^4 jointly for two agents." For Claude 4 Opus, the dashed model curves sit visibly below the smoothed data between about 10 and 100 min, by up to about 0.1 for pass^4. "Reproducing" overstates the fit. The panel shows a reasonable but imperfect fit.
4. **Discussion and Conclusion:** frontier 40 h success is put at "between about 0.05 and 0.4". Table 3's lower bounds go down to 0.00 (GPT-5.1-Codex-Max) and 0.016 (GPT-5.3-Codex).
5. **Sec. 5.3 source bracket:** "`results/fig_duality.png`a" is a typo.
6. **Table 1 omits an available row** (see Major issue 4).

I found **no reported number without a backing output**, and no fabricated result.

## 3. Reference spot-checks

I prioritised references added in this round and verified them by web search. Direct fetches of arxiv.org and the authors' hosts were blocked from my environment, so some checks rest on search-result abstracts.

| Reference | Result |
|---|---|
| Oakes (1989), JASA 84(406):487–493 | Exists. Bibliographic details correct; shared-frailty bivariate survival. |
| Kiefer & Wolfowitz (1956), AMS 27(4):887–906 | Exists. Correct, and the standard NPMLE-of-mixing-distribution reference. |
| Yao et al. (2024), τ-bench, arXiv:2406.12045 (ICLR 2025) | Exists. Introduces pass^k as described. |
| Schaeffer et al. (2025), arXiv:2502.17578 (ICML 2025) | Exists. The heavy-left-tail explanation of power-law pass@k is described correctly. |
| METR (2026b), "Impact of modelling assumptions…", 20 Mar 2026 | Exists. The note does say that the logistic fit is very sensitive to easy-task performance. Described correctly. |
| Zeger, Liang & Albert (1988), Biometrics 44(4):1049–1060 | Exists. Correct. |
| Nguyen & Fithian (2026), arXiv:2610.12466 | Exists; NeurIPS 2026 listing. Splines plus IRT, as described. |
| Reasoning Under Uncertainty (2026), Substack | Exists at the given URL (found by search). The title matches. |
| Mahendrakar (2026), "Three Hazards Under One Horizon", Zenodo 10.5281/zenodo.23240102 | Exists; PDF dated 8 Oct 2026 with that DOI. **Possibly misdescribed** (see below). |

No reference is fabricated. One is a problem.

- **Mahendrakar (2026).** Search abstracts of this preprint say that it uses **repeated runs** from METR's public TH1.0 and TH1.1 run-level releases to separate constant-hazard, degrading-step and log-logistic accounts. Its conclusion is reportedly that high-reliability forecasts, not the 50% trend, depend on which account is right. Sec. 2 of the paper describes it as only "fram[ing] three hazard shapes under one horizon". It then states: "None of these uses replicate runs to identify anything, and none tests a forecast out of window. That is the scope of our contribution." If the search abstracts are accurate, the first half of that sentence is false for this reference. The authors say they could only read snippets. In that case they must not make a negative claim about what the work does not contain.

## 4. Novelty and prior work

**A missing, closely overlapping preprint.** Searching for prior work turned up arXiv:2611.32415 (stat.ME), "Within-task hazards of AI agents: unidentified by time-horizon curves, identified by repeated runs". A later version is titled "…what time-horizon curves, repeated runs and step-level outcomes can identify". According to its abstract, it makes the following points:

- Every log-logistic horizon curve with slope ≤ 1 is a mixture of constant-hazard curves. This is the paper's F1.
- Under conditionally independent runs, repeated attempts identify the within-task shape.
- "The probability that two runs both succeed equals the single-run curve shifted by 1/k on the log₂ time axis." This is exactly the Weibull case of the paper's Theorem 2 with j = 2.
- Its later version states that the within-task reading needs a "prefix" assumption. This plays the same role as the paper's invariance assumption and Theorem 1.
- It uses TH1.0 and TH1.1 run-level data.

It was posted in November 2026, so it is roughly concurrent with this revision and I do not treat its omission as misconduct. But:

- (i) The paper's claim that the duality's "use here is new to our knowledge" and that no prior work uses replicates to identify anything cannot stand.
- (ii) The theoretical core of the paper, Theorem 1 plus the j = 2 Weibull duality, is substantially shared with it.

What appears to remain distinct in this paper:

- the general-j, G-free formulation with the overidentification check;
- the "hazard, not length" corollary and the design rule;
- the convex LR bounds;
- above all, the **out-of-window forecast test** and its finding that the test fails between 1 and 4 h.

**Classical content.** Theorem 2 itself is, as the authors now say, the diagonal of the Oakes copula, a one-line consequence of the Laplace-transform representation. Proposition 3 is a two-moment Chebyshev–Markov–Krein bound; I check the proof below. Its derivation is neat and its use for pass@m is practical, but it is not a deep result. Theorem 1 is an elementary non-identification statement, of the same kind as classical frailty/heterogeneity non-identifiability (e.g. Heckman & Singer 1984 for duration models; it should be cited).

**Overall novelty.** It is modest-to-moderate. The best new contribution is the empirical forecasting test and the clean statement that replicates extend hazard, not length. The theoretical apparatus is mostly classical or concurrent.

## 5. Theory: line-by-line check

- **Theorem 1.**
  - (a) Correct.
  - (b) Correct, but trivially so (Z is defined to fit). It requires p > 0, and the 17 never-solved tasks have p̂ = 0, where Z = ∞ is allowed only as a limit. State this.
  - (c) Correct.
  - The classical literature on non-identifiability of mixed proportional hazards from single spells (Elbers & Ridder 1982; Heckman & Singer 1984) should be cited. Multiple spells (replicates) restoring identification under shared frailty is also classical (Honoré 1993, "Identification results for duration models with multiple spells"). That reference is directly relevant to "what replicates identify" and should be discussed.
- **Theorem 2.** The identity M_j(T) = 𝓛_G(jΛ0(T)), S̄(T′) = 𝓛_G(Λ0(T′)) is correct.
  - (i) Correct. 𝓛_G is strictly decreasing whenever G ≠ δ0. A caveat is missing: φ_j(T) is identified only where jΛ0(T) ≤ Λ0(T_max), i.e. where M_j(T) lies in the observed range of S̄. The moment estimator respects this through its T ∈ [4 min, 16 h/j^(1/k)] window, but the theorem statement should say it.
  - (ii) Correct. It is also important to note that the identification is of 𝓛_G on [0, nΛ0(T_max)] **for a given Λ0 scale**. Λ0 is identified only up to scale, which is absorbed into G.
  - (iii) "No free parameters left" is true only once k and G are estimated. The relevant uncertainty is then the estimation uncertainty, which the bounds are meant to capture (see Major issue 2).
- **Proposition 3.** Correct. I re-derived it:
  - With q = 1 − p, E q = Q and E q² = Q² + H S̄ Q.
  - The lower bound on E q^m uses the Hermite interpolant at {0, b, b}. The error term f‴(ξ) q (q − b)²/6 ≥ 0 because q ≥ 0 and f‴ ≥ 0, so the extremal law is on {0, b} with b = E q²/Q = Q + H S̄ ≤ 1.
  - The upper bound uses the interpolant at {a, a, 1}. The error term f‴(ξ)(q − a)²(q − 1)/6 ≤ 0, so the extremal law in p is on {0, r} with r = S̄ + HQ.
  - The m = 2 coincidence checks: both sides equal 2S̄ − S̄² − H S̄ Q.
  - Presentation issue: in the second bullet "a" is never defined. It should be stated as a = 1 − r = 1 − S̄ − HQ = Q(1 − H).
  - The closing remark ("compresses both bounds toward the gain of a single retry, multiplied by (1 − H)") is loose. Only the m = 2 gain is exactly S̄Q(1 − H).
- **F1–F3.** Correct and properly attributed.
- **Design rule** n ≥ (T*/T_max)^k. Correct under the Weibull Λ0, given Theorem 2(ii).

There are no errors in the proofs. The theory is correct, and mostly elementary.

## 6. Empirical and statistical assessment

### Strengths

- Every headline number is reproducible. The two main scripts rerun byte-identically.
- The forecast test is a genuine falsification exercise, and the authors report its failure rather than burying it.
- Several weaknesses raised in round 1 are addressed properly:
  - the NPMLE with an unrestricted frailty law;
  - the crossed agent × task model;
  - the task audit;
  - misspecification simulations;
  - stronger retry baselines;
  - task-level bootstraps instead of agent counts.
- The retreat in Sec. 5.2 to "retry gains are governed by overdispersion, not survival structure" is the right conclusion.
- The admission that drift is unidentifiable is honest.

### Major issues

**1. The "1–4 h kink" interpretation is entangled with task-source composition in the training window.**

- Below 1 h, the training data consist of 66 SWAA tasks (59 of them solved in every run by every agent, all under 1 min) and about 89 short HCAST tasks. The window elasticity (median 1.36) is therefore identified largely by the contrast between near-trivial SWAA items and HCAST tasks.
- I refitted the NPMLE forecast (train < 1 h, target [1 h, 4 h)) for all 20 agents **excluding SWAA from training**, using the authors' `npmle.fit`. The window k collapses: median 1.01, mean 1.15, with four agents at the grid floor of 0.3. The mean over-prediction rises from +0.151 to +0.215.
- So within HCAST tasks of 1–60 min, difficulty barely scales with length. This is consistent with the flat 2–15 min region reported by Nguyen & Fithian. The apparent "regime change" at about 1 h is at least partly a change from a SWAA-dominated to an HCAST-only population, i.e. a failure of invariance *within* the training window. It is not necessarily a steepening of Λ0 at 1–4 h.
- This matters for the paper's main interpretive claim ("a change in how difficulty scales with length"). It also makes the within-family estimate (Sec. 5.3), not the pooled NPMLE, the more relevant number. The forecast test should be repeated with SWAA excluded and with a source indicator.

**2. Uncertainty in the forecast test is understated.**

- (a) The family-cluster bootstrap resamples *target* tasks only and holds every model fit fixed. It ignores estimation uncertainty in the training fit. The authors' own simulation (`npmle_sim_summary.txt`) shows that this uncertainty is large: under invariant scenarios the per-agent forecast error has s.d. 0.03–0.13. Because all 20 agents share the same training tasks, these estimation errors are correlated across agents and do not average out.
- (b) A full family bootstrap that refits on resampled training *and* target families is needed before "CI excludes 0" can carry the weight it is given. The same applies to the never-solved-removed variant, whose lower CI limits (+0.004, +0.008) are on the edge.
- (c) The summed LR for the piecewise map (94.8 on 40 df, p = 2.4×10⁻⁶) treats the 20 agents as independent. The paper itself says they are not, since they share tasks. This is the same overcounting that round 1 objected to for agent counts. A joint (crossed) piecewise model, or a task-cluster bootstrap of the LR, is needed.
- (d) The paper says the LR-bound violation count has a "nominal expectation of about 1" under invariance. This is unbacked:
  - The bounds cover the *expected* success under the fitted (k, G). The observed value is a finite-sample mean over 18 tasks with large between-task variance (H ≈ 0.6), so coverage of the observed value is well below 95% even under the null.
  - `16_npmle_sim.py` says in its docstring that it checks bound coverage, but it never computes it.
  - The data also show that at C = 4 h, where the paper says invariance holds, 4/20 agents fall outside the bounds (3 below, 1 above). At C = 1 h, 6/20 fall outside.
  - The coverage contrast between the "failing" and "holding" regimes (14/20 vs 16/20) is therefore weak. The paper should drop this count or calibrate it by simulation.

**3. The piecewise-map evidence does not single out 1–4 h.**

- Only 6 of 20 agents individually prefer the piecewise map. Among those six:
  - GPT-4o's improvement comes from a *negative* k3 (−0.37).
  - Claude Opus 4.6 (k2 2.70, k3 4.37) and GPT-5.1-Codex-Max (k2 1.96, k3 7.55) are steepest *above* 4 h.
  - GPT-5.3-Codex is steep in both segments.
- Overall k3 > k1 for 11/20 agents. Medians are 1.41, 2.91 and 1.80, but several fits are at absurd values (k2 = 370, k3 = 548, k3 = −64). The Nelder–Mead piecewise fits evidently hit flat or unidentified directions.
- The data are equally consistent with "steeper above about 1 h, staying steeper", which is what the < 4 h window (k ≈ 1.77) then captures. The simulation's kinked scenario (1 | 3 | 1) is one of several shapes that would reproduce +0.12; a step to a permanently higher slope would too. The claim that "the test detects exactly the departure ... a change of regime in length" should be weakened accordingly.
- Sec. 5.5's use of 4–30 h "invariance" to justify extrapolating to 40 h and 160 h rests on 55 tasks, and per-agent local slopes above 4 h range widely.

**4. Selective reporting in Table 1.**

- `crossed_summary.txt` contains the row "gauss, drop never- and always-solved*". It gives a median k of 1.17, with 14/20 above 1, 4/20 CIs above 1 and **2/20 below 1**, and Claude Opus 4.6 at 0.76.
- Table 1 reports the NPMLE version of this filter (1.49) and the crossed Gaussian with only never-solved removed (1.72), but omits this row.
- This is the very fragility round 1 flagged (Opus 4.6 → 0.96). The text says "The large drops the reviewer found came from the single-agent Gaussian model". The crossed Gaussian shows a similar drop under the double filter.
- Both filters are outcome-selected, so I do not regard this as decisive about k. But the row must be reported, and the text's explanation corrected.

**5. Long-length bounds hinge on the extrapolated tail of near-trivial tasks.**

- Under invariance, "a random 40 h task from a TH1.1-like population" inherits the suite's frailty law. About a quarter of that law consists of sub-minute SWAA items solved every time.
- For Claude Opus 4.6, the NPMLE puts 19.7% of mass at p ≥ 0.8 at both 40 h and 160 h. The 160 h point estimate (0.19) comes from atoms near the grid floor (u = −16).
- I refitted with the floor at −8. The log-likelihood drops by only 0.44, and the 160 h point estimate falls from 0.193 to 0.005, while the 40 h point is stable (0.24–0.26).
- The paper correctly says that 160 h is unidentified. But it reports point values there (Table 3), and it interprets "bimodality at multi-day lengths" (Sec. 5.5, last bullet) as a substantive finding. Both are largely artefacts of extrapolating trivially easy tasks.
- The population to which the 40 h bound refers ("a random task with a SWAA-like 26% share of trivial items, at 40 h") should be stated explicitly. The bounds should also be shown with SWAA excluded.

**6. Positioning against concurrent and classical work** (Sec. 4 above). This includes arXiv:2611.32415, the Mahendrakar description, and the classical identification of duration models with multiple spells.

### Minor issues

- The abstract and contributions mix the [4 h, 16 h) and ≥ 4 h numbers (Sec. 2 item 1).
- The claim "test is unbiased under invariance" (response and Sec. 5.6) is too strong. The simulated invariant-scenario errors range from −0.09 to +0.02, i.e. a conservative negative bias. Say "biased toward under-prediction".
- The NPMLE profile CIs undercover (6–10 of 10 in simulation), yet "17/20 CIs above 1" is still a headline in the abstract. Either calibrate the intervals (e.g. parametric bootstrap) or demote the count.
- The moment-matching estimator hits the grid edge of 3.0 for 4 agents and falls below 1 for 5. Its "overidentification check" (within-agent range 0.08) is partly an artefact of the edge hits, where k2 = k3 = k4 = 3.00 trivially. Report the range excluding edge-hit agents.
- k is capped at 3.0, and for 2–3 agents the CI reaches the cap. The LR bounds' union over k is therefore truncated.
- Sec. 5.3's "within-family" CI bounds are grid-based and asymmetric (e.g. Claude 4 Opus [1.98, 4.18] around 3.48). Say so.
- The paper still describes Theorem 2's use as "new to our knowledge". This needs updating (Major issue 6).
- The proof of Prop. 3 does not define a.
- The Chinese abstract duplicates the English one and is fine. The target-venue line is not needed in a submission.

## 7. Does the conclusion follow?

- **Supported.**
  - Heterogeneity is large and mostly shared.
  - Retry gains are governed by H.
  - Outcome logs cannot identify within-run hazard dynamics without invariance.
  - Replicates extend identification in hazard, not in length.
  - Short (< 1–2 h) calibration overpredicted longer tasks on TH1.1, at least for the logistic model, which has the larger and more robust bias.
  - 160 h success is not identified.
- **Weaker than stated.**
  - That the NPMLE bias is statistically established (Major issue 2).
  - That the failure is localised to a 1–4 h steepening of Λ0 rather than to suite composition or a persistent slope change (Major issues 1 and 3).
  - That invariance "holds" from 4 to 30 h (16/20 coverage is barely different from 14/20).
  - The 40 h bounds and the "bimodal success" reading (Major issue 5).
- **The answer to the research question** ("can models do multi-day/week tasks?") is the honest "today's public data cannot say". That is appropriate.

## 8. Requests for the authors

1. Cite and position against arXiv:2611.32415, and correct the Sec. 2 claim about Mahendrakar (2026). Cite Honoré (1993) / Heckman & Singer (1984) for identification with multiple spells.
2. Repeat the forecast test and the piecewise map (a) excluding SWAA, and (b) with a task-source indicator. Report the window k.
3. Replace the target-only bootstrap with a full family bootstrap that refits the training models. Do the same, or use a crossed model, for the piecewise LR.
4. Calibrate the LR-bound coverage by simulation, including target-task sampling. Otherwise drop the "nominal expectation ≈ 1" statement.
5. Restore the omitted Table 1 row and fix the text about the drops.
6. Report 40 h bounds excluding sub-minute tasks, and state the target population. Drop the 160 h point values and the bimodality claim, or caveat them as tail extrapolation.
7. Fix the labelling mismatches in Sec. 2 of this review.

## 9. Scores

| Criterion | Score (1–10) |
|---|---|
| Novelty | 5 |
| Rigor | 5 |
| Correctness | 7 |
| Significance | 6 |
| Clarity | 7 |
| Reproducibility | 9 |

**Overall: 5/10 (weak reject in its current form; a solid workshop paper).**

**Decision: major revision.**

The revision is a genuine improvement. It is fully reproducible, and the out-of-window forecast test is a valuable practice that should become routine in horizon reporting. But:

- the theoretical core is classical or concurrently published, and the novelty claim about replicate-based identification is not accurate;
- the headline "decisive test fails at 1–4 h" relies on uncertainty quantification that omits fit uncertainty and treats shared-task agents as independent;
- its interpretation as a hazard-map kink is confounded with a SWAA/HCAST composition change. My own refit shows that change drives the training-window elasticity.

**The single most valuable change:** a full refit family bootstrap of the forecast test, run with and without SWAA in the training window. It would show whether the over-prediction is a robust statement about length scaling or an artefact of suite composition and unpropagated fit uncertainty.

### Rerun status

- `12_duality.py`: all five outputs byte-identical.
- `15_forecast_bootstrap.py` and `17_forecast_subsets.py`: all three outputs byte-identical.
- My independent NPMLE refit reproduces the +0.151 headline.
- `13_hazard_map.py`: all three outputs byte-identical.
- Scripts 01–11 and 16 were not re-run in this round. Their shipped outputs were checked against the paper's text.
