# Review (Round 3): "Heterogeneity Transfers, Length Does Not: What Replicate Runs Can Forecast About AI Agents on Multi-Day Tasks"

Reviewer role: independent area chair. I read the round-1 and round-2 reviews and both author responses. I re-ran the new round-3 pipeline myself and formed my own view. Earlier scores do not bind me in either direction.

## 1. Summary

The paper has been reframed again. The new core is Proposition 4, a "location–shape decomposition". Assume shape invariance (SI): log Λ | T = a(T) + V with V ⟂ T. Then the law of per-task success p at any length is a fixed function of pass@1 at that length. So:

- pass^j and pass@m at T are ψ_j(S̄(T));
- an out-of-window forecast error splits into a *location* error, which shorter tasks cannot detect, and a *shape* error, which replicates at the target length can test;
- with the shape known, one run on each of many distinct tasks is the efficient design (the Kish design effect).

On TH1.1 (23,235 runs, 20 agents, 228 tasks) the empirical claims are:

1. Calibrated below 1 h, the NPMLE frailty model overpredicts pass@1 on 1–4 h tasks by +0.15, with full-refit family-bootstrap CI [+0.03, +0.28] from 60 draws. The logistic overpredicts by +0.20. Removing SWAA from training makes the error larger. Calibrated below 4 h, there is no detectable mean bias.
2. Given observed pass@1 at the target, the short-task heterogeneity law predicts pass^2 and pass^4 with near-zero mean error. A homogeneous model misses by −0.10 to −0.18.
3. On real ≥ 4 h runs, one run on each of R tasks gives roughly half the RMSE of R/4 tasks × 4 runs.
4. 40 h upper bounds for frontier agents are 0.21–0.42, or 0.16–0.36 without SWAA. 160 h is not identified.

The revision answers most of the round-2 requests seriously:

- a full refit bootstrap shared across agents;
- the SWAA-excluded analysis;
- citation of Zhao (2026) and Merlet (2026), with the Mahendrakar claim withdrawn;
- the dropped piecewise LR, coverage counts, 160 h point values and "bimodality";
- the restored crossed-Gaussian row.

The paper is more careful than before, and every number I checked is backed by code. But the new headline contribution is thinner than it is presented. Several of the new claims overreach what the analyses show.

## 2. Reproduction and number checking

**Rerun.** I copied `code/` and `data/` to an isolated scratch directory and re-ran the whole round-3 pipeline:

- `18_refit_bootstrap.py 4 60`, all 61 draws, about 30 min wall-clock on 4 cores;
- `20_bounds_noswaa.py`;
- `19_transfer_design.py`;
- `21_refit_summary.py`.

All 61 draws ran, in about 30 min on 4 cores. The outputs compared with the shipped files as follows:

- **Byte-identical:** `bounds_noswaa.csv`, `transfer_sim.csv`, `design_compare.csv`, `transfer_design_summary.txt`, `refit_boot_summary.txt` and `location_error_bands.csv`.
- **`refit_boot_draws.csv`:** identical in content (19,520 rows, maximum absolute difference 0). Its row order differs because `imap_unordered` returns draws out of order.
- **`fig_transfer.png`:** regenerated, not compared byte-wise.

The round-2 scripts were verified in round 2 and are unchanged. I did not re-run them; I checked their shipped outputs against the text.

**Paper numbers against shipped outputs.** I checked these line by line:

- **Table 1.** All 11 rows, with point values, both models' CIs and window-k CIs, match `refit_boot_summary.txt`. The text claims also match: "all 11 point errors positive", "≥ 1 h [−0.02, +0.26]", "2–8 h [−0.03, +0.26]", and that all NPMLE intervals with never-solved targets removed include 0.
- **Table 2.** Every cell matches. So do the homogeneous upper limits (−0.06 to −0.11) and the per-agent MAE ranges (beta 0.02–0.05, G 0.04–0.09, pass@1 0.15–0.22).
- **Table 3.** Every cell matches `transfer_design_summary.txt` (a).
- **Table 4.** Every RMSE and bias matches (b).
- **Table 5.** Every with-SWAA cell matches `duality_bounds.csv`, and every no-SWAA cell and k CI matches `bounds_noswaa.csv`. The median no-SWAA k is 2.73.
- **Location bands.** From `location_error_bands.csv` I recomputed 14 agents, medians Δ = +2.33 / +1.22, median extra slope −0.43 with 6/14 positive, and without SWAA +2.70 / +1.78 with 6/14 positive.
- **Moment k.** I recomputed medians 2.10, 2.19 and 2.17. Five agents hit the edge. Excluding them gives 1.72, 1.70 and 1.66, with a median range of 0.10.
- **H.** The median is 0.610, with IQR 0.49–0.75.

I found **no unbacked number and no mismatch between paper and output.**

Small presentation slips:

- the source bracket in Sec. 5.5 reads "`results/fig_transfer.png`c";
- the legend of `fig_transfer.png` (c) says "transfer" without saying which one (it is the beta(H) transfer);
- Sec. 4 describes design A as "transferring the law fitted on the < 4 h tasks (Prop. 4d)", which reads as the G-transfer, but the headline numbers use the beta(H) transfer (see Major 3).

## 3. Reference spot-checks

I searched the web for each of the following (Tavily):

| Reference | Result |
|---|---|
| Zhao (2026), arXiv:2611.32415, v1 and v2 titles | Exists. Both titles are correct. The v1 abstract has the 1/k log₂ shift for two runs, the mixture-of-constant-hazards result and use of TH1.0/1.1. The v2 abstract adds the prefix assumption, checkpoint tests and preregistered experiments. Described correctly. |
| Merlet (2026), Research Square doi:10.21203/rs.3.rs-11447587/v1 | Exists (also on SSRN). ICC 0.68–0.87 and ratio 2.39 on TH1.1 are correct. Zhao cites the author as "Merlet Echavarría"; this is cosmetic. |
| Mahendrakar (2026), "Three Hazards Under One Horizon", doi:10.5281/zenodo.23240102 | Exists (the author's site lists the DOI). The softened description is now acceptable. |
| Honoré (1993), *RES* 60(1):241–246 | Exists and is correct. It generalises Elbers–Ridder and Heckman–Singer to multiple spells. Used appropriately. |
| Elbers and Ridder (1982), *RES* 49(3):403–409 | Exists and is correct. |
| Heckman and Singer (1984b), *RES* 51(2):231–241 | Exists and is correct. |
| Nguyen and Fithian (2026), arXiv:2610.12466 | Exists. Splines and IRT, as stated. **Misused in one place**; see below. I could not confirm the "(NeurIPS 2026)" venue tag, because press coverage describes it as a non-peer-reviewed preprint. |
| Liu et al. (2026), BRIDGE, arXiv:2602.07267 | Exists. 2PL IRT, with latent difficulty linear in log human time. Correct. (It is ICML 2026 per arXiv; the paper gives no venue, which is fine.) |

No reference is fabricated. One is misused, and the mismatch is substantive:

- **Nguyen and Fithian (2026).** Sec. 5.3 says: "Within sub-hour HCAST tasks, difficulty grows roughly in proportion to length [window k = 0.98], in line with the flat region reported by Nguyen and Fithian (2026)."
  - Nguyen and Fithian report an *almost flat* stretch of estimated difficulty between about 2 and 30 human minutes, i.e. little change in difficulty with length.
  - k ≈ 1 means cumulative hazard proportional to T, which is a 15-fold rise across that range. That is not flat.
  - Either the window k is not the right comparison, or the citation contradicts rather than supports the sentence. It must be fixed.

**Uncited related work.** The Zhao (2026) abstract and related work also mention Ghosh (2026), whose documentation states that "pooling or replication, not a better fit, restores identification". The paper does not mention it.

## 4. Novelty

**Proposition 4 is Theorem 2 (the Oakes diagonal) restated. It is not a new result.**

- SI says log Λ = a(T) + V with V ⟂ T, i.e. Λ = e^{a(T)} · e^V with e^V ⟂ T. That is exactly the multiplicative frailty model with invariance, with Λ₀(T) := e^{a(T)} an arbitrary function and G = law of e^V.
- The paper says SI "contains" invariance with any Λ₀. In fact it *is* invariance with an arbitrary (not necessarily monotone or power-law) Λ₀.
- Prop. 4(a), M_j = 𝓛(j𝓛⁻¹(S̄)), then follows in one line from Theorem 2: M_j(T) = 𝓛_G(jΛ₀(T)) and S̄(T) = 𝓛_G(Λ₀(T)).
- This is the textbook fact that in a shared-frailty model covariates act only on the margins, and the Archimedean copula (here its diagonal) does not depend on them. In the conditional-copula literature this is the "simplifying assumption". Tests of whether the copula varies with a covariate already exist, so Prop. 4(c) is a special case of a known kind of test. None of this literature is cited.
- Prop. 4(b) restates Theorem 1 and Theorem 2(ii) ("replicates extend identification in hazard, not in length").
- Prop. 4(d) is the Kish design effect, as the paper says.

The authors call Prop. 4 "elementary once stated". I agree, and go further: it is not a new proposition. The framing is a useful *reading* of the duality for forecasting, nothing more.

**What is new** is empirical and practical:

- the full-refit forecast test;
- the observation that given pass@1, H/shape at longer lengths matches the short-task values;
- the design comparison.

These are useful for practitioners, and modest. The finding that heterogeneity is stable with length already appears in Sec. 5.1: H is flat across strata at about 0.6–0.7. Merlet (2026) reports ICC 0.68–0.87 on the same data. A beta(H) transfer at constant H that predicts pass^j given pass@1 is close to a restatement of that fact.

Overall novelty is still modest. It is somewhat better than round 2 in practical framing, and no better in theory.

## 5. Theory: line-by-line check

- **Theorem 1 and Theorem 2.** Unchanged since round 2. They are correct, and the caveats requested in round 2 have been added.
- **Proposition 3.** Correct. I re-checked both Hermite-interpolation arguments: the error terms have the stated signs; the extremal laws are {0, r} and {1 − Q − HS̄, 1}; and the bounds coincide at m = 2. *a* is now defined.
- **Proposition 4.**
  - (a) Correct (see Sec. 4). One slip: "𝓛 … is strictly decreasing unless V is degenerate" is wrong as stated. 𝓛(x) = E exp(−x e^V) is strictly decreasing for every V with e^V > 0 a.s., including degenerate V. Non-degeneracy matters for Jensen-type statements (F2), not for invertibility. When V has an atom at +∞ (impossible tasks), 𝓛 is bounded below by that mass and 𝓛⁻¹ is defined only on part of [0, 1].
  - (b) Correct.
  - (c) **The "if and only if" is incorrect, and so is the "unique" split stated in the abstract and Contributions.**
    - *a* and *V* are identified only up to a common translation, since (a + c, V − c) gives the same model. So "â(T\*) = a(T\*)" has no meaning without a normalisation, e.g. fixing V̂'s location on the training data.
    - The predicted law of p at T\* is correct iff â(T\*) + V̂ =ᵈ a(T\*) + V. "Location correct and shape correct" is sufficient, but it is not necessary.
    - The decomposition used empirically (shift Δ chosen to match observed pass@1, then compare pass^j) is a well-defined *convention* given V̂. It should be presented as a convention, not as a unique split.
  - (d) The variance formula and "m = 1 minimises it at fixed Nm when H > 0" are correct for the sample mean of per-task means: variance ∝ Hm + (1 − H) at fixed budget.
    - "pass@1 is a sufficient summary" is a statement about parameters, not statistical sufficiency of the data. With V known, replicate patterns also carry information about the shift. The claim that m = 1 is optimal for the efficient (likelihood) estimator is plausible but not proved.
    - The term "sufficient" should be avoided.

## 6. Empirical and statistical assessment

### Strengths

- The full family bootstrap that refits every model, with one resample shared across agents, is the right uncertainty quantification. It was implemented as described, and I confirmed it reproduces exactly.
- The SWAA-excluded analysis answers the round-2 composition concern directly. The finding that the error *increases* without SWAA is informative.
- The paper now states clearly where intervals include 0, and retracts the "statistically established" and "kink" language.
- The simulation in Table 3 is a good addition. It honestly reports the blind spot (Mix).
- The no-SWAA bounds and an explicit target population for Table 5 are what round 2 asked for.

### Major issues

**1. "Shape transfers" is over-claimed. The data are consistent with the spread-increase alternative that the paper says it excludes.**

- Sec. 5.4 states: "'shape transfers' on TH1.1 excludes changes of spread of the size simulated here."
- Compare Table 3 with Table 2:
  - Under D+ (spread rises to σ = 4 above 1 h), the simulated pass^4-given-pass@1 error at [1 h, 4 h) is −0.055 ± 0.059.
  - For ≥ 1 h it is −0.036 ± 0.048 (`transfer_design_summary.txt`).
  - The observed G-transfer errors are −0.047 [−0.087, +0.025] at [1 h, 4 h) and −0.021 [−0.041, +0.012] for ≥ 1 h.
  - The bootstrap s.d. of the 1–4 h G-transfer mean is 0.028 (my computation from `refit_boot_draws.csv`). The observed −0.047 is about 1.7 s.d. from zero and about 0.3 s.d. from the D+ value.
- The data exclude D− (positive error +0.11) but are **as consistent with D+ as with exact shape invariance**. The paper itself mentions "a mild widening of the difficulty spread" as one explanation, which contradicts the "excludes" sentence.
- The simulation is single-agent, while the empirical test averages 20 agents that share tasks. No power analysis of the actual 20-agent, family-bootstrapped test is given.
- The abstract's "In simulation the same decomposition flags a change of spread (+0.11)" cites only the favourable direction.
- **Requests:**
  - Report the power of the real test against D+ and D−, by simulating all 20 agents on the shared task set and applying the same bootstrap.
  - Restate the conclusion as "consistent with shape invariance; cannot exclude a moderate widening".

**2. Beyond the never-solved-tasks caveat, the "location, not shape" conclusion rests on a test that has little power in exactly the high-H regime the data are in.**

- When H is large, p is concentrated near 0 and 1, and pass^j ≈ pass@1 regardless of the detailed shape. Any reasonably overdispersed predictor with H ≈ 0.6 will "transfer".
- The homogeneous baseline (H = 0) is a straw man: Sec. 5.1 already shows H ≈ 0.6 at every length. More informative baselines would be:
  - the H = 1 predictor, pass^j = pass@1;
  - a beta law with H taken from a different length band.
- The empirically best predictor is beta(H) with constant H. This is *not* an SI model: under SI, H varies with S̄. So the cleanest evidence supports "H is roughly constant in length", which Sec. 5.1 and Merlet (2026) already show. It does not support Prop. 4's SI specifically.
- The paper should say which hypothesis the data support, and that the SI-based G-transfer does somewhat worse: per-agent pass^4 MAE 0.04–0.09 against 0.02–0.05 for beta(H).
- The Mix blind spot interacts with this. On TH1.1, removing never-solved targets halves the ≥ 1 h pass@1 error and takes every NPMLE interval across 0. So the abstract's sentence "the obstacle … is a single number per length: where the difficulty distribution sits" is not established. A growing share of impossible or mis-scored long tasks fits equally well. The Limitations section says so, but the abstract and Conclusion do not.

**3. The design result ("about half the RMSE", "about four times the budget") is inflated by sampling without replacement from a finite pool of 55 tasks.**

- In `19_transfer_design.py` the "truth" is the full-data value over the 55 observed ≥ 4 h tasks. Design A samples R of those 55 tasks *without replacement*; design B samples R/4 of them.
- At R = 32, design A covers 58% of the pool, so its between-task variance gets a finite-population correction of about (1 − 32/55). Design B's correction is negligible.
- I re-ran the pass@1 comparison with tasks drawn *with* replacement, i.e. for an evaluator who wants to learn about the population of new long tasks, not this particular set of 55 (script in my scratch space). Mean RMSE over the same 12 agents:

| R | A (no repl.) | B (no repl.) | ratio | A (with repl.) | B (with repl.) | ratio |
|---|---|---|---|---|---|---|
| 16 | 0.098 | 0.187 | 1.91 | 0.110 | 0.193 | 1.75 |
| 32 | 0.058 | 0.128 | 2.19 | 0.078 | 0.137 | 1.75 |
| 48 | 0.037 | 0.100 | 2.72 | 0.064 | 0.112 | 1.76 |

- With replacement, the RMSE ratio is about 1.75, i.e. a variance ratio of about 3.1. This matches Kish's 1 + 3H at H ≈ 0.7.
- So the honest statement is "about 1.75× lower RMSE, about 3× the budget", not "about half the RMSE, about four times the budget".
- The paper says the finite pool matters only at R = 48 ("At R = 16 and 32 it does not"). That is wrong: at R = 32 the finite-population correction accounts for a large share of design A's advantage (0.058 vs 0.078).
- The qualitative conclusion (single runs on distinct tasks are better) survives. It is in any case the textbook Kish result and needs no empirical demonstration for pass@1.
- Other points:
  - The pass^4 and pass@4 headline uses the beta(H) transfer, chosen after the fact over the G-transfer that Sec. 4 describes. Report both on equal footing, or justify the choice in advance.
  - Design B uses plug-in estimates only. A fairer comparison would also give B the transfer for pass^4 and pass@4, since a B-design evaluator could do that too.

**4. The 40 h bounds are not conditioned on the regime the paper argues is stable, and per-agent forecasts from < 4 h to ≥ 4 h are poor.**

- Sec. 5.6 justifies Table 5 by "invariance and a power-law location beyond 4 h", which Sec. 5.3 supports from 4 to 30 h. But both bound scripts (`12_duality.py`, `20_bounds_noswaa.py`) fit a single power-law k over *all* lengths. That includes the < 1 h → 1–4 h stretch where the paper's own central finding is that the power-law location fails.
- A bound consistent with the paper's argument would let location be free below about 4 h (e.g. `fastnp.fit_bins` offsets) and impose the power law only above.
- "No detectable bias" at C = 4 h holds for the *mean over 20 agents*. Eight of those agents have pass@1 ≤ 0.05 on ≥ 4 h tasks and contribute errors of essentially zero. The agents in Table 5 have large errors. From `refit_boot_draws.csv`, draw 0, C = 4 h, targets ≥ 4 h, NPMLE prediction vs observed:

| Agent | Predicted | Observed | Error |
|---|---|---|---|
| GPT-5.2 | 0.15 | 0.48 | −0.33 |
| GPT-5 | 0.14 | 0.37 | −0.23 |
| Claude Opus 4.5 | 0.62 | 0.43 | +0.19 |
| GPT-5.1-Codex-Max | 0.54 | 0.38 | +0.16 |

- These are the same agents whose 40 h success Table 5 claims to bound to within ±0.1 at 8 h and to [0, 0.42] at 40 h.
- The paper says per-agent MAE is 0.094 at C = 4 h, but it does not say that the frontier agents' errors are 0.15–0.33. Those out-of-window errors are much larger than the ±0.1 width of the in-sample 8 h bounds. That gap shows how much the bounds owe to the power-law model, not to the data.
- This undercuts the Discussion's "within the range where location was stable, success on a random 40-hour suite task is bounded above by about 0.2–0.4", which is the paper's direct answer to the research question.
- **Requests:**
  - Report per-agent out-of-window errors for the Table 5 agents.
  - Check per-agent coverage of the LR bounds out of window.
  - Recompute bounds with location free below 4 h.

**5. Selective rows in Table 1, again.**

- `refit_boot_summary.txt` contains rows not shown in Table 1:
  - train < 2 h → [2 h, 8 h)\*: logistic interval [−0.034, +0.265], which includes 0;
  - train < 4 h with never-solved targets removed: NPMLE −0.042 and −0.054, logistic −0.047 and −0.054;
  - the SWAA-excluded never-solved rows.
- The text claim "For the logistic, every interval excludes 0 except one" holds only for the displayed subset. The omitted 2–8 h\* row is a second exception.
- None of these rows change the main story much. But round 2 raised exactly this issue (an omitted row), so the table should show every configuration that the script computes.

### Minor issues

- The percentile intervals rest on 60 draws, so a 2.5% quantile sits between the 1st and 2nd order statistics. The authors acknowledge this. At about 30 minutes per 60 draws on 4 cores, 500–1,000 draws take a few hours and would settle the borderline intervals (≥ 1 h, 2–8 h and ≥ 2 h at +0.002). This should be done before publication.
- Location Δ: the bootstrap intervals for the median Δ ([+0.3, +9.3]) span e^9 in hazard. Shifts near +9 reflect NPMLE atoms at the grid edge. Treating "6 of 14 positive" as evidence against persistent steepening is too strong; it is noise around 7/14. The text calls this qualitative, but the Discussion still says the curve "has already bent once inside the observed range". Given the Mix and never-solved caveats, soften this to "a location excess between 1 and 4 h".
- Sec. 5.6 says excluding SWAA "lowers both limits". For GPT-5 and GPT-5.1-Codex-Max the 8 h and 40 h bounds are unchanged.
- Sec. 2 and the abstract say Prop. 4 covers "any drift of difficulty with length". It covers only drift that shifts location. Drift that changes the spread (as in Theorem 1(c) with heteroskedastic ε) is excluded. Make this precise.
- Prop. 4(c) remarks: the per-task application "each target task gets location â(Tᵢ) + Δ" needs a fitted â(·) inside the target band. That is the power-law map, so the band-level test is not entirely free of location assumptions *within* the band.
- Many claims are of the form "consistent with" versus "shows". The Chinese abstract repeats the over-claims of the English abstract; fix both.
- `fig_transfer.png` panel (b) shows several frontier agents with pass^4 under-predicted by 0.1–0.2 under the G-transfer (e.g. observed 0.40 → predicted 0.26). The figure is fine, but the text should acknowledge per-agent misfit at this level.

## 7. Does the conclusion follow?

**Supported:**

- Short (< 1 h) calibration overpredicts 1–4 h pass@1 on TH1.1. This is clear for the logistic, clear but noisier for the NPMLE in the 1–4 h band, and not driven by SWAA.
- Retry and reliability metrics at longer lengths are well predicted from pass@1 there plus an overdispersion level learned on short tasks.
- Single runs on distinct tasks are the more efficient design (Kish).
- 160 h success is not identified.

**Not supported as stated:**

- That shape invariance has been *tested and confirmed* against spread changes. It is consistent, but D+ is not excluded (Major 1).
- That the forecast obstacle is "a single number per length". A growing share of impossible or mis-scored tasks is equally consistent, and the test is blind to it (Major 2).
- "About half the RMSE / four times the budget": it is about 1.75× and about 3× (Major 3).
- The 40 h bounds as an answer for specific frontier agents (Major 4).

**On the research question** ("can models complete multi-day or multi-week tasks?"), the honest answer remains "the public data cannot say, beyond loose bounds near 40 h". The paper reaches that answer, but its per-agent 40 h bounds are less trustworthy than presented.

## 8. Requests

1. Re-express Prop. 4 as a corollary of Theorem 2 with arbitrary Λ₀. Fix the "iff" and "uniquely" statements in (c), and the "strictly decreasing unless degenerate" slip. Cite the conditional-copula "simplifying assumption" literature and say how the shape test relates to it.
2. Run a power analysis of the real 20-agent test against D+ and D−. Revise "excludes changes of spread".
3. Rerun the design comparison with tasks sampled with replacement, or report the finite-population correction. Restate the headline gain. Report G- and beta-transfer on equal footing.
4. Recompute the 40 h bounds with location free below about 4 h. Report per-agent out-of-window errors and bound coverage for the frontier agents.
5. Show every configuration in Table 1.
6. Fix the Nguyen and Fithian citation, and check the NeurIPS tag.
7. Increase the number of bootstrap draws.
8. Put the never-solved / impossible-task caveat into the abstract and Conclusion.

## 9. Scores

| Criterion | Score (1–10) |
|---|---|
| Novelty | 4 |
| Rigor | 5 |
| Correctness | 6 |
| Significance | 5 |
| Clarity | 7 |
| Reproducibility | 9 |

**Overall: 5/10 (weak reject at a top venue; a good workshop paper).**

**Decision: major revision.**

Reproducibility is exemplary, and the authors have answered every round-2 request in good faith. But the new organising result (Prop. 4) is the Oakes duality with arbitrary Λ₀ under a new name. The empirical "shape transfers" claim is consistent with the data but untested for power, and it does not exclude the spread-increase alternative the paper says it excludes. The design gain is inflated by finite-pool sampling. The answer to the research question (the 40 h bounds) rests on a power-law fit that the paper's own forecast test finds wanting, for agents whose out-of-window errors are 0.15–0.33.

**The single most valuable change:** a simulation-calibrated power analysis of the actual 20-agent decomposition test, together with 40 h bounds conditioned only on the ≥ 4 h regime. That would show whether the paper's two main messages, "shape transfers" and "frontier 40 h success ≤ 0.2–0.4", hold up.
