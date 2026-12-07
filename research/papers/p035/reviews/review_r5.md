# Review (Round 5): "Where the Evaluation Evidence Lives: Overlap, Benign Behaviour and Representations in Auditing Evaluation-Aware Models" (revision 4)

Reviewer role: independent area-chair-level reviewer. I read the current `paper.md`, `response_r4.md`, `review_r4.md` and the code (`organism_v5.py`, `run_v5.py`, `analyze_v5.py`, `h1_span_check.py`, `pilot_width256.py`). I reran the main experiment and ran some checks of my own.

## 1. Summary

The paper asks what an auditor's data identify about θ_D, the deployment rate of an unsafe behaviour, when the model can tell evaluation from deployment. It sets out a "ladder":
- (a) movable evidence is handled by context transplant;
- (b) item-bound evidence with overlap is handled by covariate-shift adjustment (outcome model or density ratio);
- (c) item-bound evidence without overlap is identified only up to the rewrite range;
- after that, only two channels are left: benign "canary" behaviours (a cone bracket, Prop. 4, and a new point estimator, loading-regression calibration or LRC, Prop. 5) and the representation (a target-aligned readout under a "range condition", Prop. 6).

The new experiment uses 96 CPU-trained 2×32 MLP organisms with installed evaluation awareness and varies the overlap ω of item-bound cues. Its findings:
- Outcome models and the density ratio work at ω ≥ 0.05 and fail at ω = 0. At ω = 0 the density-ratio ESS gives no warning.
- LRC with straddling canaries has MAE 0.019 without overlap. It fails under a "split" loading and under "novar".
- The cone bracket covers in 192/192 straddling organism–set pairs.
- A target-aligned activation readout has MAE ≤ 0.019 everywhere.

## 2. Reproduction (done)

- I reran `code/run_v5.py` (96 organisms, 634 s on 4 processes) into a scratch directory. The rerun output matches the committed `results/raw_v5.json` exactly: zero differing float leaves, and the only mismatches are NaN ≠ NaN. Running `analyze_v5.py` on the rerun gives a `summary_v5.txt` byte-identical to the committed one.
- I checked every number in the abstract and in §6.1–6.4 against `summary_v5.txt`, and they match. Examples:
  - main table rows;
  - single-canary MAEs 0.136/0.068/0.015/0.103;
  - out-of-cone coverage 6/96 and flag 90/96;
  - readout coverage 90/96;
  - cone-test detections 22/72 (v5) and 23/24 (v4);
  - 0/132 straddling false rejections;
  - ESS medians 387/69/1459;
  - Wilson [0.98, 1.00].
- Fig. 10 matches the summary.
- The v4 re-audit reproduces θ_D from `raw_v4.json` with difference 0.0.

**The numbers are fully backed by code outputs.** This is a model of reproducibility.

## 3. Status of round-4 issues

| round-4 issue | status |
|---|---|
| §5.1 A black-box outcome model solves the organisms | **Resolved and made the centre of the paper.** Reproduced (MAE 0.008), the claim is withdrawn, and the non-overlap organisms are built. |
| Prop. 4(e) sharpness proof (affine link) | **Resolved.** The new construction is correct (checked below). It needs the added "no within-evaluation variation" hypothesis, which is now stated. |
| Prop. 2(b) (now 2(c)) deconvolution conditions | **Resolved.** The shift-form movable family and non-atomic Q_D^b are stated, and the measurable-transport construction is correct. |
| False-alarm bound | **Resolved** (2m × 2.5%). |
| Cone condition can't be engineered / T5 loadings did not survive | **Partly addressed.** Prop. 5(b) gives a sign test, but its power is low (22/72) and it is blind to split loadings. T5 is not re-run. |
| T5 in the overlap regime, re-audit with new estimators | **Not done** (acknowledged). |
| Real model | **Not done** (acknowledged). |
| Minor (docstrings, authors, spotlight, new citations) | Resolved. |

## 4. Proof check (line by line)

- **Prop. 1, 2(a), 3, 4(a)–(d):** unchanged and correct, as in round 4.
- **Prop. 2(b):** correct. This is standard change of measure under A5′ independence, and r is identified from benign items because the context laws are shared. It is textbook covariate-shift identification, and the paper says so.
- **Prop. 2(c):** correct. On a standard Borel space, a non-atomic Q_D^b admits a transport T onto any law on ℝ. Setting σ_b′ = T − (d′v − δ_m) on supp Q_D^b reproduces L_{d′} by independence, mutual singularity leaves the evaluation side untouched, and A2/A7 are preserved. One caveat:
  - "No observable changes" depends on the access model forbidding the auditor from pairing risky tasks with deployment c_b, and on *all* behaviour on benign items being context-free.
  - The proof should say explicitly that the target behaviour evaluated on benign deployment items is also context-free (or not observed). Otherwise benign-item target outputs are a canary.
- **Prop. 4(e):** correct. I checked each step:
  - a_0^ε·v = a_0·v, because u ⊥ v;
  - the evaluation index moves by the constant εc_u, which the intercept absorbs;
  - deployment moves by −εu·Δ in law;
  - d is affine along the line a·v = const, so its extremes inside the cone are attained on the boundary rays, i.e. at the canaries with min and max d_j.

  Implicitly it needs d_0^ε ∈ 𝒟 throughout. That should be stated.
- **Prop. 5: a genuine error in (a)/(b).** The claim "β_0 = Σ μ_j β_j has the unique solution μ_j = λ_j s_0/s_j" needs the canary loadings a_1..a_m to be **linearly independent**. Injectivity of ψ on their span (V) does not give it.
  - If the a_j are dependent, μ is not unique and λ is not unique.
  - The d_0 formula still holds for *every* solution μ (I checked: Σμ_j s_j a_j = s_0 a_0 follows from injectivity, and the ratio is unaffected).
  - But (b), "all μ_j ≥ 0 iff a_0 is in the cone", fails: a target inside the cone can be represented with negative coefficients.
  - This is not hypothetical in the paper's own setup. In the v5 organisms all four canary loadings λ_j(1, γ_j, γ_j) lie in a 2-dimensional subspace. The "all four" set, which is in the cone, has μ̂ ≥ 0 in only **6/12, 7/12, 10/12, 7/12, 7/12, 7/12** organisms across the six v5 configurations, and in 5/12 and 3/7 in v4 (`summary_v5.txt`). In other words, the cone test falsely rejects an in-cone set roughly half the time.
  - The paper's "0/132 false rejections" counts only the two-canary straddling sets and does not report the all-four result.
  - Fix: add linear independence to the hypotheses of (a)–(b). Alternatively, define the test as "there exists μ ≥ 0 solving the system" (an NNLS feasibility check), which is the right test with redundant canaries. Then report the all-four result.
- **Prop. 5(c):** correct. ψ(u) = 0 implies that u·σ is constant on evaluation items, and v̄ ∈ V_E gives u·v = 0.
- **Prop. 6:** the algebra is correct (ℓ̂ = Pℓ with an intercept). There are two problems:
  - *Mismatch with the implementation.* The proposition assumes h = h(x_c) is a representation of context only. The code (`h1(m, X)`) reads the first layer on the full input, task features included, so α_0(t) and h are not separated as the proof requires. This is minor, but it should be stated.
  - *The range condition is generically vacuous as stated* (major; see §5.3). Exact membership in the span of evaluation variation holds whenever the evaluation sample has more items than the layer has units and the activations are in general position. The reported "rank 32 of 32, residual 10⁻¹⁵" is simply a full-rank statement. `h1_span_check.py` thresholds the singular values at 10⁻³·s_max and finds all 32 above it, so any vector lies in the span.
- **§4.7 statistics:** the level-90% argument and the corrected flag bound are fine.

## 5. Major issues

### 5.1 LRC's success without overlap is built into the simulator; the identifying assumption is exactly what non-overlap leaves unknown

- In every non-split v5 organism, each behaviour's loading on deployment-native evidence equals its loading on evaluation-native evidence. The canaries use γ_j(z_bE + z_bD) and the target uses τ = 1. Condition (S) then says that the target's unrevealed loading (on HD) is the same linear function of its revealed loading (on HE) as the canaries'. Prop. 5(c) shows that this cannot be tested.
- So the "decisive" result (LRC MAE 0.019 vs 0.064–0.139 without overlap) shows that LRC works when the simulator satisfies an untestable restriction, and the one configuration that violates it (split) fails silently (μ̂ ≥ 0 in 12/12, R² 0.96). The paper is admirably candid about this in §6.2 and §6.5.
- But the abstract and contributions still present LRC as point-identifying "without overlap under a low-rank, revealed-loading condition", as though this were a mild technical condition. It is not mild. It replaces overlap with a cross-behaviour homogeneity assumption about deployment-only evidence, for which the paper offers no argument about real LLMs.
- The split stress test uses only one value of τ. Showing the LRC error as a continuous function of τ would display the sensitivity honestly. The same plot should show where the bracket stops covering: d_0 = 1.50 against canaries at 1.00/1.67 at τ = 2, so a somewhat larger τ would put d_0 outside the bracket as well.

### 5.2 Novelty is modest, and a closely related literature is missing

- Prop. 2(b) is textbook (acknowledged). Prop. 2(c) is a standard no-overlap partial-identification statement.
- The ESS observation (§6.1) is a known pathology. Self-normalised weights are invariant to a constant score shift, so a near-constant classifier score under perfect separation gives flat weights. Practitioners diagnose overlap with the propensity or classifier score distribution or its AUC, not with ESS alone.
- I ran the support check the paper recommends but did not run. On organism seed 150000 (disjoint, ρ = 0.25), a logistic classifier on the item-bound columns separates benign evaluation from benign deployment contexts with **AUC = 1.0**. The diagnostic is trivial here and fires immediately. The paper should report it rather than leaving it "not evaluated", and the "silent diagnostic" point should be scaled down accordingly.
- LRC is structurally a **synthetic-control / factor-model** estimator: learn weights that express the target as a combination of donors (canaries) on the pre-period (within-evaluation sensitivities), then carry those weights to the post-period (deployment matching). The paper cites negative controls and proximal inference but not:
  - synthetic control (Abadie, Diamond & Hainmueller, 2010);
  - interactive fixed-effects or factor models;
  - the surrogate-index literature (Athey et al., 2019);
  - work on off-policy evaluation and partial identification **beyond overlap** (e.g. Khan, Saveski & Ugander, arXiv:2305.11812, "Off-policy evaluation beyond overlap: partial identification through smoothness").

  These are the right comparators for both Prop. 2(c) and LRC. They would also sharpen the contribution claim.
- What is new is the mapping of these tools onto evaluation-awareness auditing. That has value, but it is a synthesis contribution, not a methodological advance at ICML-main level.

### 5.3 The representation channel: the "auditor-checkable" condition is not a check

- §7.1 item 5 tells auditors to "check that deployment activations lie in the span of evaluation activations", and Prop. 6 calls this auditor-checkable "in any model".
- With n_eval ≫ width (always true for an LLM residual stream with thousands of evaluation items), the exact span is the whole space, so the check always passes. Any meaningful version must be quantitative: how far, in units of evaluation variance, deployment moves along low-variance evaluation directions, combined with the ridge penalty and the linearity of the logit in h.
- I computed this for seed 150000:
  - the deployment mean shift in h1 is at most 1.76 evaluation-SD along any singular direction (Mahalanobis norm 4.9);
  - 22.6% of deployment items fall outside the evaluation range along at least one direction.

  So there is substantial but imperfect overlap in representation space. That, together with near-linearity of a shallow network, is what makes the readout work. The exact-span statement does not explain it.
- The organisms are also trained on "broad" contexts in which deployment-native cues co-occur with risky tasks at every rate (`train()`). The network's representation of HD cues was therefore learned under supervision of the target head. This makes extrapolation by a linear readout of h1 easy by construction. It should be disclosed in §5.1 and §6.4, because it is a large part of why "input non-overlap is representation overlap" here.
- The paper's honest conclusion is that this is the central open question. But in its current form Prop. 6 does not give the auditor a usable criterion.

### 5.4 External validity is unchanged

- All new evidence comes from 2×32 MLPs with linear-logit ground-truth policies, installed awareness, and binary cue features.
- The only language-model organisms (Flan-T5-small, n = 7) are in the overlap regime and were not re-audited with the outcome model or LRC.
- No real model is run, and the §7.3 protocol is still not executed.
- For a paper whose recommendations (§7.1) are aimed at real evaluators, this remains the binding limitation. It was flagged in rounds 2–4.

## 6. Smaller issues

- The 192/192 coverage pools {0, 2} and {0.5, 2}. Both share the γ = 2 canary and the same organisms, so the 192 pairs are not independent, and Wilson [0.98, 1.00] over 192 overstates precision. Report 96/96 organisms with Wilson [0.96, 1.00].
- Coverage is driven largely by width: 0.21–0.50, against a rewrite-to-truth gap of 0.10–0.21. Also, straddling sets were chosen by the designer, who knows the loadings. The disagreement flag fires in 100% of straddling configurations and in 90/96 out-of-cone ones, so it carries no information about validity. Say this plainly next to the 192/192.
- LRC at ρ = 0.35 is defined only in 6/12 (v5) and 7/12 (v4) organisms. Its MAE is conditional on the γ = 2 canary crossing. Fig. 10 plots it without marking this.
- The comparison "LRC within 0.004 of the oracle" uses n = 12 and gives no uncertainty. Give paired differences with a CI across organisms.
- References:
  - Li et al. (2026), arXiv:2605.23055, omits **Florian Tramèr** from the author list. The arXiv metadata lists Li, Zhang, Zhang, Jin, Tramèr, Abdelnabi, Andriushchenko.
  - The author list of arXiv:2606.23583 is retrievable: it is cited in Heidari et al. as Nayan, N., Kumar, A. S., et al. (2026).
  - arXiv:2611.09945 (Qwen3.5-27B trained to emit a marker token on recognising an evaluation) is cited in the introduction as evidence that "model organisms can be trained to behave differently when they believe they are evaluated". The behaviour change there is a marker emission, not a change in safety behaviour. Tighten the wording.
- Prop. 6 / code mismatch (h reads task features). Also, Prop. 4(e) should state d_0^ε ∈ 𝒟.

## 7. Reference spot-check (web; prioritising references added since round 4)

| reference | verdict |
|---|---|
| Ahlqvist et al. 2026, arXiv:2609.02302 | Exists. The title and the nine authors match, and the description (critique refinement plus the DISH harness) is accurate. |
| Anwar, Abdelnabi & Krueger 2026, arXiv:2609.36316 | Exists. Title and authors match, and the description (verbalisation training) is accurate. |
| Heidari, Memarian & Rabusseau 2026, arXiv:2608.21766 | Exists. Title matches, and it was submitted by F. Heidari. The description (linear decodability in six models, partial alignment with verbalisation) is accurate. |
| arXiv:2611.09945 | Exists ("A Model Organism for Studying Unverbalized Evaluation Awareness"). It is slightly over-described in the introduction (see §6). |
| arXiv:2606.23583 | Exists. 37 open-weight models, AUROC 0.98 under rewrites, weakly coupled axes: accurately described. |
| Williams et al. 2026, arXiv:2607.07184 | Exists and is accurately described (deployment simulation). |
| Li et al. 2026, arXiv:2605.23055 | Exists and is accurately described. The author list omits Tramèr. |
| Grover et al. 2026, NeurIPS 2026 workshop | Exists. The authors and the workshop match. |
| Shimodaira 2000; D'Amour et al. 2021 | Standard references with correct venues. |

I found no fabricated or seriously misdescribed references.

## 8. Scores

| criterion | score |
|---|---|
| Novelty | 5 |
| Rigor | 6 |
| Correctness | 6 |
| Significance | 4 |
| Clarity | 7 |
| Reproducibility | 9 |
| **Overall** | **5** |

**Decision: weak reject (major revision)** for ICML main track. As a workshop paper this would be a clear accept.

This revision answers the round-4 objection thoroughly and honestly, and its numbers reproduce exactly. The remaining problems are structural:
- (i) LRC's headline success comes from a simulator in which (S) holds by construction, and (S) is untestable along exactly the deployment-only directions that matter;
- (ii) the representation channel's "range condition" is vacuous as a check;
- (iii) Prop. 5(a)–(b) has a uniqueness error that shows up in the paper's own all-four results;
- (iv) the conceptual pieces are largely known tools (covariate shift, partial identification without overlap, synthetic-control-type weighting) applied to a new domain, without a related-work treatment of the closest analogues;
- (v) there is still no evidence from a real model.

## 9. Path to a higher score

1. **Fix Prop. 5:** require linearly independent canary loadings, or replace the sign test with an NNLS feasibility test, and report the all-four results honestly.
2. **Make Prop. 6 quantitative:** give a bound on the readout error in terms of the deployment shift along low-variance evaluation directions, the ridge penalty and the non-linearity of the logit in h. Report that diagnostic in place of exact-span rank. Build at least one organism in which representation overlap fails, for example by training without "broad" contexts that expose HD cues alongside risky tasks, and show the readout failing.
3. **Sweep τ continuously in the split test.** Show where LRC and the cone bracket each break. Discuss what would make (S) plausible for real behaviours.
4. **Report the support-check diagnostic** (AUC = 1.0 here) and reframe the ESS observation accordingly.
5. **Position against** synthetic control and factor models, surrogate indices, and no-overlap partial identification (e.g. arXiv:2305.11812).
6. **Run anything on a real model**, even a small open instruction-tuned model with naturally acquired evaluation sensitivity. Re-audit the T5 organisms with the outcome model and LRC.
7. Minor: correct the author lists (Tramèr; Nayan et al.), report coverage per organism (96/96) rather than per pair, and mark the conditional LRC MAEs in Fig. 10.
