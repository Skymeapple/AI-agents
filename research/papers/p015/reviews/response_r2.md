# Response to Review Round 2

We thank the reviewer for a second fully reproduced review, including an independent refit that found the most important problem in the round-2 paper: the SWAA/HCAST composition of the training window. We agree with the overall diagnosis.

- The identification theory is classical or concurrent.
- The "decisive test fails" inference omitted fit uncertainty.
- The "1–4 h kink" was less specific than presented.

We have rewritten the paper around one question the round-2 paper could not answer: *when a short-to-long forecast fails, what fails?* It has a new title, "Heterogeneity Transfers, Length Does Not: What Replicate Runs Can Forecast About AI Agents on Multi-Day Tasks". The changes are summarised first, then answered point by point. All new numbers come from four new scripts (`code/18_refit_bootstrap.py`, `19_transfer_design.py`, `20_bounds_noswaa.py` and `21_refit_summary.py`, plus the helper `fastnp.py`), with outputs in `results/`.

## Why the round-2 paper was not a strong accept, and what is new

We agree that the round-2 paper offered nothing an expert would read as "I did not know that, and it matters". Its theory was the Oakes diagonal, classical non-identification and a two-moment bracket, and its main empirical claim was fragile. Our own diagnosis was that it established *that* forecasts from short tasks fail, but not *what* fails, so it gave evaluators no action to take.

**New contribution 1: a location–shape decomposition (Proposition 4).**

- *Assumption.* The shape of the log-difficulty distribution is length-invariant, while its location *a*(*T*) may move arbitrarily with length. This covers any hazard-length map and any drift, i.e. exactly the unidentified directions of Theorem 1(c).
- *Consequence.* The whole law of per-task success at a length is a known function of pass@1 there: *M*ⱼ = ψⱼ(*S̄*), with ψⱼ = 𝓛(*j*𝓛⁻¹(·)).
- So every length-forecast error splits uniquely into two parts:
  - a one-dimensional *location* error, which no data on shorter tasks can detect but single runs at the target length measure;
  - a *shape* error, which replicates at the target length test.
- *Correction of our own earlier claim.* Round 2 said that invariance "cannot be checked". Its shape component can be checked. Only its location component cannot.
- *Design corollary.* Given the shape, pass@1 at the target is sufficient for every pass^*j* and pass@*m* there. By the Kish design effect, a fixed budget is best spent on single runs of distinct tasks.

**New contribution 2: the decomposition on TH1.1.**

- Calibrated below 1–2 h, pass@1 on longer tasks is overpredicted by +0.12 to +0.21 (NPMLE).
- Given the *observed* pass@1 of the target band, the short-task heterogeneity law predicts pass^2 and pass^4 on 1–30 h tasks with mean errors of −0.02 to +0.01 and −0.05 to −0.01. Every full-bootstrap interval includes 0.
- The homogeneous prediction misses pass^4 by −0.11 to −0.18.
- The same holds with SWAA excluded.
- The failure is therefore one number per length.
- A simulation (Table 3 of the paper) shows the decomposition flags a change of spread (pass^4 error +0.11 when σ shrinks) and not a change of location (+0.01). It also shows the decomposition is blind to an added block of impossible tasks, which we report as a limitation.

**New contribution 3: a design result on real runs.**

- For the 12 agents with non-trivial success on ≥ 4 h tasks, we compare two ways of spending 32 new runs:
  - one run on each of 32 tasks, with pass^4 and pass@4 obtained by transfer;
  - eight tasks × four runs.
- The single-run design roughly halves the RMSE of pass@1 (0.058 vs 0.127), pass^4 (0.060 vs 0.120) and pass@4 (0.078 vs 0.156). The same holds at budgets of 16 and 48.
- This is directly actionable for suites that extend to multi-day tasks.

Material that did not survive is cut:

- the summed piecewise LR and the "kink" claim;
- the bound-coverage counts;
- the 160 h point values;
- the "bimodal success" claim.

## Sec. 2 of the review: mismatches and labelling

1. **Abstract and Sec. 1: the +0.01 [−0.06, +0.08] label.** Fixed. All "train < 4 h" numbers now come from the full refit bootstrap and carry explicit bands: [4 h, 16 h) gives +0.009 [−0.096, +0.167] and ≥ 4 h gives +0.022 [−0.082, +0.178]. The abstract quotes the ≥ 4 h number, labelled "4–30 h".
2. **The "Gaussian ... CIs covering 0" claim.** Removed. The bootstrap now covers the NPMLE and the logistic only. Gaussian, Weibull, CM and *k* = 1 results are given as point estimates with target-only uncertainty, labelled as such (Sec. 5.3, last bullet).
3. **"Reproducing" in the `fig_duality.png` caption.** That figure is no longer used. The new `fig_transfer.png` shows per-agent points with a 45° line and makes no claim of exact fit.
4. **"between about 0.05 and 0.4".** Corrected. The text now reports 40 h *upper* limits (0.21–0.42 with SWAA, 0.16–0.36 without) and states that lower limits are near 0 for most agents.
5. **The typo `fig_duality.png`a.** Gone.
6. **Table 1 omitted row.** Restored; see Major 4.

## Sec. 3: references

- **Mahendrakar (2026).** We withdraw the negative statement "none of these uses replicate runs". Sec. 2 now describes the preprint through the content visible in its abstract and in Zhao's (2026) citation: constant-hazard, degrading-step and log-logistic accounts as different levels of the same data, with high-reliability forecasts depending on which is right. It also says that search abstracts indicate the preprint draws on METR's run-level releases. The Limitations list it among works we read only in part. We make no claim about what it does not contain.
- **Verification of new references** (by web search):
  - Zhao, R. (2026), arXiv:2611.32415, v1 and v2, both titles; the author name is confirmed by an independent summary.
  - Merlet, A. (2026), "The Reliability Gap…", Research Square doi:10.21203/rs.3.rs-11447587/v1, also on SSRN.
  - Elbers and Ridder (1982), *RES* 49(3):403–409.
  - Heckman and Singer (1984a), *Econometrica* 52(2):271–320, and (1984b), *RES* 51(2):231–241.
  - Honoré (1993), *RES* 60(1):241–246.
  - Kish (1965), *Survey Sampling*, Wiley.
- **Removed.** The "Target venue" line.

## Sec. 4: novelty and prior work

- **arXiv:2611.32415 (Zhao, 2026).** Now cited and positioned in the Introduction, Related Work, Theorem 2 and Discussion.
  - We state that the *j* = 2 Weibull case of Theorem 2 and the role of an extra assumption (Zhao's "prefix" assumption, our invariance) are in that work. We claim neither.
  - Zhao's v2 shows what end-of-task and checkpoint data can test about the *prefix* (within-task) reading. Our new Proposition 4 concerns a different target, the length-invariance of the *shape* of the difficulty law that forecasting requires. It gives an operational test of that shape on existing data.
  - We say explicitly that we read Zhao's paper only through its abstract and extracts.
- **Merlet (2026).** Also cited. Its intraclass correlations of 0.68–0.87 corroborate our *H*.
- **"No prior work uses replicates."** Deleted.
- **"Its use here is new to our knowledge"** (Theorem 2). Deleted.
- **Theorem 1.** Now attributed to the classical single-spell results of Elbers and Ridder (1982) and Heckman and Singer (1984b). Honoré (1993) is cited for multiple spells, which is what replicates are.
- **What we claim as new:**
  - Proposition 4 and its use as a forecast-error decomposition;
  - the full-uncertainty forecast test, including the SWAA-excluded variant;
  - the empirical finding that heterogeneity transfers while location does not;
  - the single-run design result on real data;
  - Proposition 3 (retained, modest).

## Sec. 5: theory

- **Theorem 1(b) when *p* = 0.** Stated: never-solved tasks are covered only as the limit *Z* → ∞.
- **Theorem 2(i) range caveat.** Added: the identity holds where *j*Λ₀(*T*) lies in the observed range of Λ₀.
- **Theorem 2(ii) scale caveat.** Added: 𝓛_G is identified for a given scale of Λ₀, and that scale is absorbed by *G*.
- **Theorem 2(iii) "no free parameters".** Removed. The paper no longer uses the falsifiability claim in that form. Prop. 4(c) replaces it with a statement of which part can be falsified, and with what data.
- **Proposition 3: *a* undefined.** Defined: *a* = 1 − *r* = *Q*(1 − *H*).
- **Proposition 3: the loose closing remark.** Corrected. The paper states that only the *m* = 2 gain is exactly *S̄Q*(1 − *H*).
- **Design rule.** Kept as correct under invariance. The Discussion explains why Prop. 4 makes it the wrong economy: it buys hazard, while the binding unknown is location.

## Sec. 6: major issues

### Major 1: the 1–4 h kink is entangled with SWAA/HCAST composition

We reproduced the reviewer's refit and extended it. With SWAA excluded from training, the NPMLE window elasticity falls from 1.40 to 0.98 (bootstrap interval [0.38, 1.78]), as the reviewer found. The pass@1 over-prediction on 1–4 h tasks rises to +0.211 [+0.020, +0.319] (NPMLE) and +0.291 [+0.127, +0.386] (logistic); the reviewer had +0.215. We agree that the round-2 "steepening of Λ₀ at 1–4 h" interpretation was not supported, and it is withdrawn.

What the new analysis adds:

- (a) Composition at the short end does not *create* the failure. Removing it makes the failure larger.
- (b) The decomposition shows that the failure, with or without SWAA, sits in location and not in the shape of heterogeneity (Table 2 of the paper, row "no SWAA").
- (c) The location error estimated per band is larger in 1–4 h than in 4–16 h for 8 of 14 agents (median Δ +2.33 vs +1.22). This does not support the reviewer's alternative of "steeper above about 1 h, staying steeper". The per-agent Δ estimates are noisy, so we claim neither shape. We report only that there is no evidence of a persistent steepening.

A source indicator inside the NPMLE was not fitted separately. Excluding SWAA is the limiting case of such an indicator, and the decomposition makes the indicator unnecessary for the question asked.

### Major 2: uncertainty in the forecast test is understated

- **(a, b) Full refit family bootstrap.** Done (`18_refit_bootstrap.py`). Each draw resamples the 79 families once for all 20 agents, refits every training model and scores the resampled targets. There are 60 draws; the CPU budget did not allow more, and the Limitations say so. Results:
  - The NPMLE 1–4 h interval widens from [+0.05, +0.26] to [+0.03, +0.28] and still excludes 0.
  - The ≥ 1 h interval is now [−0.02, +0.26], the 2–8 h interval [−0.03, +0.26] and the ≥ 2 h interval [+0.002, +0.27].
  - With never-solved targets removed, every NPMLE interval includes 0. The logistic intervals stay clear of 0 except one, with lower limit −0.006.
  - The paper now says the NPMLE over-prediction is clear in the 1–4 h band, borderline over wider bands and only suggestive without the suspect tasks. "Statistically established" is withdrawn.
- **(c) Summed piecewise LR.** Dropped, for the reason the reviewer gives.
- **(d) LR-bound coverage counts.** Dropped. The paper explains why the count has no calibrated null (the bounds cover expected success, not a finite-sample mean of heterogeneous tasks), and notes that 6/20 versus 4/20 does not separate the regimes. The simulation docstring that claimed to check coverage is not used for any claim.

### Major 3: the piecewise map does not single out 1–4 h

Agreed. The piecewise map, its medians (1.41, 2.91 and 1.80) and the "detects exactly a change of regime in length" sentence are removed. The replacement is the per-band location error Δ (Major 1c), which we use only qualitatively. The Limitations state its noise.

The 4–30 h statement is weakened to "no detectable bias, wide intervals". The full-bootstrap intervals are about [−0.10, +0.17].

### Major 4: selective reporting in Table 1

Restored as the row "crossed Gaussian, never- and always-solved removed*" in Table 6: median 1.17 (0.98–1.34), 14/20 above 1, 4 CIs above 1, 2 below. We have corrected the round-2 sentence that attributed the large drops to the single-agent Gaussian model; it was wrong. The paper now reads the row together with a new SWAA-removed NPMLE row (median 2.73 for the seven frontier agents) and the within-family estimate (1.42). The level of *k* depends strongly on which tasks anchor the short end. That is a further reason to test forecasts rather than *k*.

### Major 5: long-length bounds hinge on near-trivial tasks

- **Target population.** Stated explicitly: *a random task drawn from the suite's fitted difficulty law, placed at T\**, of which about a quarter is sub-minute SWAA items when SWAA is included.
- **New bounds without SWAA** (`20_bounds_noswaa.py`; HCAST and RE-Bench, 162 tasks; *k* grid extended to 4.0).
  - 40 h upper limits fall from 0.21–0.42 to 0.16–0.36.
  - Lower limits fall to 0.00–0.03.
  - Elasticities rise (median 2.73).
  - Gemini 3 Pro's interval reaches the new grid edge. We flag this.
- **160 h.** Point values removed. Only the bounds are summarised (every lower limit ≤ 0.007, every upper limit ≤ 0.40), and the reviewer's floor-sensitivity finding (0.19 → 0.005) is cited as the reason.
- **"Bimodality".** Removed.

### Major 6: positioning

See Sec. 4 above.

## Minor issues

- **The [4 h, 16 h) versus ≥ 4 h mix.** Fixed throughout.
- **"Unbiased under invariance".** Replaced. Sec. 5.4 now reports the simulated pass@1 forecast errors under shape invariance with a power-law map (−0.09 ± 0.14 in the new simulation; −0.09 to +0.02 in round 2). "Unbiased" is no longer used for the test.
- **Profile-CI undercoverage.** The count "17/20 CIs above 1" is removed from the abstract. Table 6 labels such counts descriptive and notes the 6–10 of 10 coverage.
- **Moment estimator edge hits.** Five agents hit the grid edge of 3.0 for at least one *j*. Excluding them, the medians are *k*₂, *k*₃, *k*₄ = 1.72, 1.70 and 1.66, with a median within-agent range of 0.10, now reported.
- **The *k* cap at 3.0.** The new fits use a cap of 4.0, and the one fit that reaches it is flagged.
- **Within-family CIs.** Labelled as grid-based and asymmetric.
- **"New to our knowledge".** Removed.
- **The *a* in Prop. 3.** Defined.
- **Target-venue line.** Removed.

## Where we disagree, partly

- **"The 4–30 h invariance is barely different from the failing regime."** We agree about the coverage counts, which we dropped. The pass@1 errors themselves do differ:
  - train < 1 h: +0.152 on 1–4 h tasks;
  - train < 4 h: +0.009 on 4–16 h tasks.
  
  This is a difference of point estimates under the same refit bootstrap, not a formal two-sample test. We present it as such.
- **"A step to a permanently higher slope would also reproduce +0.12."** True for the pass@1 error alone. The per-band location errors (Major 1c) lean against a persistent steepening, but weakly, and we say so.

## Status of runs

- **New scripts.**
  - `18_refit_bootstrap.py`: 60 draws plus the original data, about 45 CPU-seconds per draw.
  - `19_transfer_design.py`: a few minutes.
  - `20_bounds_noswaa.py`: a few minutes.
  - `21_refit_summary.py`: produces the summary, the location bands and the figure.
- **Earlier scripts.** Unchanged, and their outputs are as shipped.
- **Pipeline.** `run_all.sh` lists the new steps.
- **Not done.**
  - A bootstrap of more than 60 draws.
  - A crossed (joint-agent) version of the decomposition.
  - A calibrated coverage simulation for the LR bounds; the counts were dropped instead.
