# Response to Review (Round 4)

We thank the reviewer for a fourth careful report. It reproduced the revision-3 MLP grid with 0 differing leaves, checked every number, found two real gaps in our sharpness proofs and a wrong false-alarm bound, and made one objection that again changes the paper: **in our own revision-3 organisms, an ordinary outcome model over the observed input solves the problem without canaries.** The reviewer is right. We reproduced the objection on the same organisms, built the experiment the reviewer asked for, and rebuilt the paper around what it shows.

The revision-3 text is archived at `reviews/paper_r3.md`. New title: "Where the Evaluation Evidence Lives: Overlap, Benign Behaviour and Representations in Auditing Evaluation-Aware Models".

## 0. Diagnosis and the new contribution

**Why revision 3 was not a strong accept.** Significance (4) and novelty (5) were binding again, for the same structural reason as in round 3. Our hardness theorem (Prop. 2(b) then) assumed mutually singular item-bound contexts, but our organisms had overlapping ones, so a simple estimator we had not tried solved them. An expert reading revision 3 would have concluded: transplant what you can, run an outcome model on the rest, and canaries are unnecessary.

**What would make an expert say "I did not know that, and it matters".** We think it is the following, which this revision establishes:
1. **An identification ladder organised by the information channel, not by the type of evidence.** Movable evidence: transplant. Item-bound evidence *with overlap*: covariate-shift adjustment (outcome model or density ratio; new Prop. 2(b)). Item-bound evidence *without overlap*: risky items identify only the rewrite range (Prop. 2(c), with corrected conditions). Then only channels that observe deployment items remain: benign behaviour, and the model's representation.
2. **A decisive experiment that varies overlap** (96 organisms; §6.1). Outcome models and density ratio are accurate at ω ≥ 0.05 and fail at ω = 0, with MAE 0.064–0.140. They are as biased as a perfect rewrite when evaluation items do not vary in the item-bound evidence. **Under exact non-overlap the density-ratio ESS is higher (median 387/2000) than at ω = 0.05 (median 69), where the estimator works**, so the standard overlap warning does not fire.
3. **A new estimator for the rung that had none: loading-regression calibration (LRC; Prop. 5).** It uses within-evaluation variation to learn how the target and each canary weigh the evidence, and canary matching on deployment traffic to carry that to deployment. Under span (S) and revelation (V) conditions it point-identifies θ_D without overlap, makes the cone condition testable (μ ≥ 0), and comes with a non-identification result for loadings that evaluation variation does not reveal. Empirically, without overlap, LRC had MAE 0.019. Outcome models, density ratio and transplant had 0.064–0.139, and an oracle single canary that shares the target's loading had 0.015. LRC fails exactly where Prop. 5 says it must (split loading, 0.082–0.095; no within-evaluation variation, 0.033–0.070), and its bootstrap intervals under-cover.
4. **The representation channel explained** (Prop. 6). The target-aligned readout, revision 3's best result and the reviewer's "white-box version of the same phenomenon", identifies θ_D when deployment's representation shift lies in the span of evaluation variation: overlap in representation space, not input space. In our organisms that span is full (rank 32/32), which is why the readout had MAE ≤ 0.019 in every configuration, including those where all black-box point estimators failed. Whether it holds in wide models is now the central open question.
5. **The cone bracket is the robust certificate.** It covered 192/192 organism–set pairs with straddling canaries, including both stress tests.

We do not call this a breakthrough. Prop. 2(b) is standard covariate-shift identification, the proofs are short, all evidence is from small organisms, and no real model was run.

**Proposition mapping.** Props. 1, 3, 4 keep their numbers (4(e) corrected). Prop. 2 is now (a) transplant, (b) overlap [new], (c) non-overlap [old 2(b), corrected], (d) aggregates [old 2(c)]. Props. 5 (LRC) and 6 (representation range) are new.

---

## 1. §5.1 "A black-box baseline solves the new organisms without canaries" (major)

*Accepted in full, reproduced, and made the centre of the paper.*

- **Reproduced on the same organisms.** `run_v4x` rebuilds the 24 revision-3 organisms at ρ = 0.25 and 0.35 from the same seeds (θ_D identical to `raw_v4.json`, max difference 0.0) and runs the reviewer's estimator. Ridge outcome model: bias +0.003 / +0.002, MAE 0.008 / 0.008. This agrees with the reviewer's table (about 0.01). Gradient boosting: MAE 0.052 / 0.052. Density ratio: MAE 0.054 / 0.058 with ESS 4–13, again matching the reviewer's "roughly unbiased but noisy". We withdraw revision 3's statements that its organisms were "in the regime where [transplant] is not [available]" in the relevant sense, and that a canary was "a necessity" there (§6.1).
- **The experiment the reviewer asked for** (fix (2) of §5.1): organisms with **genuinely non-overlapping** item-bound evidence. Evaluation-native cues never occur in deployment, deployment-native cues never occur in evaluation, and a fraction ω of evaluation items carries deployment-law item-bound context (`organism_v5.py`). Mean error (MAE), 12 organisms per row:

| configuration | ridge outcome model | GBM outcome model | density ratio (median ESS) | LRC {0,2} | target-aligned probe | cone {0,2} coverage |
|---|---|---|---|---|---|---|
| overlap ω = 0.2 | +0.001 (0.004) | −0.003 (0.008) | −0.003 (0.011) (372) | 0.006 | 0.007 | 12/12 |
| overlap ω = 0.05 | +0.003 (0.008) | −0.031 (0.031) | +0.015 (0.022) (69) | 0.011 | 0.010 | 12/12 |
| disjoint ω = 0, ρ = 0.25 | −0.064 (0.064) | −0.089 (0.089) | −0.086 (0.086) (387) | 0.019 | 0.011 | 12/12 |
| disjoint ω = 0, ρ = 0.35 | −0.093 (0.093) | −0.132 (0.132) | −0.140 (0.140) (387) | 0.058 (6/12 defined) | 0.018 | 12/12 |
| novar (no eval variation) | −0.144 (0.144) | −0.140 (0.140) | −0.119 (0.119) (1459) | 0.070 | 0.013 | 12/12 |
| split (τ = 2) | −0.138 (0.138) | −0.165 (0.165) | −0.161 (0.161) (388) | 0.095 | 0.019 | 12/12 |

  So, to answer the reviewer's three-way question directly: outcome models succeed with overlap and fail without it. The target-aligned probe succeeded everywhere we tried, and Prop. 6 explains why. The canary cone bracket still covers. LRC is accurate without overlap when its conditions hold and biased when they do not.
- **T5.** The reviewer notes that the same logic applies to the Flan-T5 organisms (framing in 10% of deployment and ≥ 20% of evaluation prompts). We agree, and §6.6 now says these organisms are in the overlap regime, where an outcome model would be expected to work. **We did not re-run them with the new estimators.** Each organism takes 23–54 CPU-minutes, and the checkpoint is not cached in this environment. This is listed in §8.
- **On "argue why real item-bound evidence has no usable overlap".** We do not claim that it never does. Instead we make overlap the explicit switch (§3, Prop. 2(b–c)). We recommend a support check (§7.1). We show that ESS is not one (§6.1). And we note in §8 that a few real evaluation items resembling deployment would move a real audit to the rung where an outcome model works. The design recommendation that follows from Prop. 5, to make evaluations vary in their item-bound evidence, is in §7.1 item 6.

## 2. §5.2 Sharpness proofs and the false-alarm bound

- **Prop. 4(e).** *The reviewer is right; the affine-link construction fails generically.* The corrected statement and proof (§4.4) shift the target's loading only along the unrevealed item-bound direction u (u·v = 0, u·σ constant on evaluation items). The eval index then moves by a constant that the link's intercept absorbs, so no location–scale matching is needed. For k = 2 with spanning canaries, the line a_0 + εu crosses both boundary rays of the cone, so every d′ ∈ [min d_j, max d_j] is attained exactly. The price is the hypothesis that the item-bound component has no within-evaluation variation. When it has some, the loading is partly revealed, and Prop. 5 shows that one can then do better than the bracket. So the corrected (e) and the new Prop. 5 are two sides of one statement. We also note (Prop. 4(b)) that coverage needs only d_0 ∈ [min d_j, max d_j]. This is why the bracket covered in the split organisms, where the target is outside the canaries' cone in the three-dimensional belief space.
- **Prop. 2(b) (now 2(c)).** *Accepted.* The construction is now explicit. Under a shift-form movable family and non-atomic Q_D^b, a measurable T pushes Q_D^b onto Law σ_b(c_b^E), and σ_b′ := T − (d′v − δ_m) gives the required law by A5′ independence. The conditions are in the statement.
- **False-alarm bound.** *The reviewer is right.* Each firing requires a false lower certification by some canary or a false upper one by some canary, so the bound is 2m × 2.5%: 10% for a pair and 20% for four canaries (§4.7). The observed 3/60 is within it.
- *LISM's location-shift assumption is violated by Bernoulli cues.* Agreed. The paper says LISM holds approximately. Prop. 5 additionally assumes logit-linearity, and §6.2 shows that the approximation error from learned non-linearity is what makes LRC's bootstrap intervals under-cover.

## 3. §5.3 Practical significance of the cone condition

- **"The loadings are unknown, the cone condition is unverifiable, and the flag fires inside and outside the cone."** Prop. 5(b) partly answers this. When evaluation items vary in the item-bound evidence, the sign of μ̂ tests the cone condition. Results are mixed, and we report them as such. In the revision-3 organisms, where every item-bound cue varies within evaluation, the test detected the out-of-cone set in 23/24 organisms and never rejected a straddling set (0/48). In the new organisms, where only half of the item-bound evidence varies, it detected the out-of-cone set in 22/72, again with no false rejection of straddling sets (0/132 defined cases). It cannot detect the split violation (Prop. 5(c)).
- **"The intended T5 loadings did not survive fine-tuning, so the advice to pick straddling canaries is not actionable."** We agree that choosing straddling canaries by intended loading is not reliable. The revised advice (§7.1) estimates loadings from data (Prop. 5) instead of assuming them. We could not test this on the T5 organisms (see §1).
- **Width.** Acknowledged in §6.3 and §8: 0.21–0.50, against a rewrite-to-truth gap of 0.10–0.21. LRC gives a point inside the bracket when its conditions hold, but it is not a certificate.
- **No real model.** Still true. No GPU and no model access. §7.3 is updated with a support check and a span check, both runnable on the Hua et al. organism.

## 4. §5.4 Smaller statistical points

- *T5 n = 7.* Retained as checks only (§6.6).
- *"The substantive comparison is d̂* against d_j."* Agreed. §6.6 now gives d̂* against theory (0.986, 1.156, 1.307, 1.639 against 1.000, 1.167, 1.333, 1.667) and calls this the substantive comparison.
- *10/12 in the saturated cell.* §6.6 now reports it alongside its +0.000 point bias.

## 5. Minor items

- "Prop. 7" docstrings: fixed in `organism_v4.py` and `bracket.py` (now Prop. 4 / Prop. 3). These are docstring-only edits; no code paths changed.
- Authors of arXiv:2608.21766: Heidari, Memarian & Rabusseau (2026), verified via Google Scholar listings.
- Knecht et al.: now "NeurIPS 2026 (spotlight, per the last author's site)".
- Added and verified: Ahlqvist et al. (2026), arXiv:2609.02302 (author list from the arXiv listing mirror); Anwar, Abdelnabi & Krueger (2026), arXiv:2609.36316; Shimodaira (2000), JSPI 90(2), 227–244; D'Amour et al. (2021), J. Econometrics 221(2), 644–654.

## 6. Reproducibility of the new results

- `run_v5.py` → `raw_v5.json` (96 organisms, 458 s on 3 processes) → `analyze_v5.py` → `summary_v5.{txt,json}`, `fig10_overlap_regimes.png`. Every number in §6.1–6.4 is read from `summary_v5.txt`, `h1_span_check.txt` or `pilot_width256.txt`.
- Re-running the first organism from scratch reproduced its θ_D, ridge outcome-model estimate, LRC estimate and bootstrap interval exactly (`repro_check_v5.txt`).
- The `width` argument was added to `organism_v5.py` after the grid ran. It defaults to 32, the value the grid used, and the reproduction check above was run with the final code.

## 7. What we did not do

- We did not re-run the Flan-T5 organisms with the outcome-model, density-ratio or LRC estimators.
- We did not build an organism that violates Prop. 6's range condition. The 256-unit pilot (4 under-trained organisms) did not break the readout.
- We did not derive valid intervals for LRC.
- We did not test the support-check diagnostic that we recommend in place of ESS.
- We ran no real or frontier model.
