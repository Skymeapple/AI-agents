# Review (Round 4): "Which Benign Behaviours Can Vouch for Deployment? Transplant, Over-Shoot Calibration and Cone Brackets for Auditing Evaluation-Aware Models" (Revision 3)

Reviewer role: independent area-chair-level reviewer. I did not write this paper. I read the three earlier reviews and author responses, and I used them to check whether earlier issues are resolved. The judgement below is my own.

**Recommendation: major revision (weak reject for the ICML main track as it stands). Overall: 5/10.**

---

## 1. Summary

The paper asks what an auditor can identify about θ_D, the deployment rate of an unsafe behaviour of an evaluation-aware model, from risky evaluation items plus benign deployment traffic. Revision 3 is rebuilt around the round-3 transplant objection.
- **Prop. 2.** (a) If all evaluation evidence is movable, attaching risky evaluation tasks to contexts from benign deployment items ("transplant") identifies θ_D under A5′ alone. (b) If some evidence is item-bound and latent, and the item-bound contexts of the two sources are mutually singular, then transplant equals a realism rewrite, and without a canary the sharp identified set is the whole range of the rewrite family. (c) Aggregate-only access rules out transplant.
- **Prop. 3.** This is revision 2's single-canary bracket and point identification, restated for a dose interval.
- **Prop. 4 (new, linear-index shift model, LISM).** A single canary's calibration error has the sign of (a_j·r)/(a_j·v). A set of canaries brackets θ_D when the target loading lies in the convex cone of the canary loadings (intersection–union certification). Agreement inside the cone gives point identification. Disagreement rejects single-axis belief. The paper also claims the bracket is sharp.
- **Evidence.** 48 MLP organisms with four item-bound cues and four canaries of known loading; seven Flan-T5-small organisms with distinct-token canaries and a framing-decorrelation control; a fair white-box comparison that includes a "target-aligned" probe.

The revision is honest and carefully reported, and it answers the round-3 points seriously. My concerns are (i) a simple black-box baseline, analogous to last round's transplant, that solves the paper's new organisms without canaries (§5.1); (ii) a gap in the sharpness proofs; and (iii) limited practical significance of the cone condition, which the authors' own Flan-T5 runs illustrate.

## 2. Reproduction

**MLP grid.** I reran `code/run_v4.py` from scratch (48 organisms, 192 s on 2 processes). The new `raw_v4.json` is **identical to the shipped file: 0 differing leaves across all 48 runs.** Running `analyze_v4.py` on it in a scratch copy gives a `summary_v4.txt` that is **byte-identical** to the shipped one.

**Flan-T5.** I did not retrain the 7 organisms, which take 23–54 CPU-minutes each. I reran `analyze_t5_v4.py` on the shipped `results/t5v4/*.json`, and its output is **byte-identical** to `summary_t5_v4.txt`. Round 3 retrained one revision-2 T5 organism bit-for-bit with the same pipeline, which gives some assurance about the training code. The per-run logs are shipped.

**Numbers in the paper against the outputs.** I checked every number in the abstract, §6.1–§6.6 and the limitations against `summary_v4.txt` and `summary_t5_v4.txt`, recomputing the pooled T5 numbers by hand from the per-organism values. Everything matches, including:
- the transplant table: −0.135/−0.135 and −0.209/−0.209 for perfect rewrite and movable transplant; full-transplant MAE ≤ 0.003;
- single-canary observed and predicted errors (−0.142/−0.135, −0.067/−0.063, −0.003/+0.008, +0.124/+0.131), 34/36 [0.82, 0.98] and 1/108;
- cone sets: 36/36, 143/144, 1/36 outside the cone, flag 36/36, false alarms 3/60 [0.02, 0.14], and widths 0.344, 0.257, 0.478 and 0.363;
- probes: 0/36, 0/36, 32/36 and 35/36, with point errors +0.229, −0.123, −0.140, +0.001, +0.130 and −0.000;
- T5: −0.574, −0.204, −0.195 and +0.005 (MAE 0.022); −0.145 against −0.009; d₀ 1.35/1.34 and 1.02/1.02; single-canary coverage 7, 5, 1 and 4 of 7 with MAEs 0.036, 0.066, 0.113 (3/7) and 0.089; d₀ between the {0, 2} canaries in 2/7; the {0.5, 2} flag in 6/7; set widths 0.300 and 0.400; target-aligned probe 7/7 with MAE 0.022 and 0.015 (max 0.040 and 0.038); contrast probe 4/7 and 3/7; fidelity 0.88–0.93 and 0.54–0.90; θ_D minus policy θ_D from −0.02 to +0.09;
- the converter check: max |Δlogit| 3.2×10⁻⁵, 12/12 arg-max and top-5 agreement, with the failures reported.

Fig. 8 agrees with the tables. **Verdict: every reported number is backed by code output, and what I reran reproduces exactly.**

Small items: code docstrings still say "Prop. 7" (`organism_v4.py`, `bracket.multi_bracket`) where the paper now says Prop. 4.

## 3. Reference spot-check (Tavily web search)

| reference | verdict |
|---|---|
| Berger (1982), Technometrics 24(4), 295–300 (new) | Correct (DOI 10.2307/1267823). |
| Tchetgen Tchetgen (2014), AJE 179(5), 633–640, control outcome calibration (new) | Correct. |
| Miao, Geng & Tchetgen Tchetgen (2018), Biometrika 105(4), 987–993 (new) | Correct; the proximal-inference description is fair. |
| Tamkin et al. (2024), Clio, arXiv:2412.13678 (new) | Correct; aggregate, privacy-preserving usage analytics as described. |
| Grover, Reddy, Kumar, Jiralerspong & Chaudhary (2026), NeurIPS 2026 Workshop "Who Verifies the Agents?" (corrected this round) | Correct (repository BibTeX and NeurIPS virtual site). The repository says it was accepted at two NeurIPS 2026 workshops; citing one is fine. The description (text baselines match probes; no content-independent representation) is accurate. |
| Knecht, Florin & Hagendorff (2026), arXiv:2605.05835 | Exists; the description is accurate. The paper says "NeurIPS 2026 poster", but the last author's site says it was accepted as a spotlight. Minor. |
| Li et al. (2026), arXiv:2605.23055, "Decomposing and Measuring Evaluation Awareness" | Exists; environment/model decomposition as described. |
| arXiv:2608.21766, "Evaluation Awareness in Language Models: Representation, Verbalization, and Control" | Exists; "representation and verbalisation agree only in part" is accurate. The authors are still not given. |
| OpenAI, "Sidestepping Evaluation Awareness … with Production Evaluations" | Exists; accurate. |
| Williams et al. (2026), arXiv:2607.07184 | Exists (OpenAI); accurate. |

No fabricated or materially misdescribed references. Possibly missing related work: Ahlqvist et al. (2026), arXiv:2609.02302, "Improving Evaluation Realism with Inference-Time Compute and Deployment Scaffolds" (realism improvement and its limits), and arXiv:2609.36316, "Training LLMs to Verbalize Evaluation Awareness" (measuring awareness for audits). Both are directly about making evaluation behaviour informative about deployment.

## 4. Novelty

- The re-framing (movable evidence is solved by transplant; item-bound evidence is where the problem lives) is a clean organising idea. I did not find it stated elsewhere for evaluation awareness, although production evaluations and deployment simulation (OpenAI; Williams et al.) are transplant in practice, and the paper says so.
- Prop. 4 is a short convex-combination argument. It is new in this application, but the mathematical content is light; the authors say as much. The analogy to proximal and negative-control calibration is now credited.
- The probe/behaviour dissociation and the failure of whole-input probes are prior findings (arXiv:2606.23583; Grover et al.). The target-aligned probe is the most interesting empirical idea, but see §5.1 for why its success in these organisms is less informative than presented.

Novelty is moderate: a useful identification picture rather than a new technique.

## 5. Main concerns

### 5.1 A black-box baseline solves the new organisms without canaries (major)

Prop. 2(b) makes item-bound evidence hard by assuming that **Q_E^b and Q_D^b are mutually singular**: no item-bound context occurs in both sources. The organisms do not implement this. In `organism_v4.py` the four item-bound cues are independent Bernoullis with rate 0.8 in evaluation and 0.1 in deployment, so every cue pattern occurs in both sources and the target's dependence on the cues varies *within* the evaluation items. Under that overlap the auditor needs neither to move c_b nor to know which features are item-bound. Ordinary covariate-shift adjustment over the observed input will do. I tested this on the authors' own world generator and training code (`make_world_v4`, `train_v4`; same auditor budget of 2,000 risky evaluation items and 4,000 benign deployment items; fresh seeds; no canary and no white-box access):

1. Transplant the movable cues onto the risky evaluation items and query b.
2. **Outcome model:** fit a ridge regression of logit(b) on *all* input features of these items. The auditor does not need to know which features are item-bound. Predict at risky-evaluation tasks paired with the full contexts of benign deployment items, and average.

| ρ | θ_D (4 seeds) | movable transplant | outcome model, error |
|---|---|---|---|
| 0.25 | 0.804 / 0.712 / 0.617 / 0.775 | 0.689 / 0.557 / 0.438 / 0.632 | −0.003 / +0.010 / +0.009 / +0.020 |
| 0.35 | 0.806 / 0.710 / 0.627 / 0.777 | 0.630 / 0.491 / 0.392 / 0.564 | −0.007 / +0.002 / +0.004 / +0.021 |

This black-box estimator has MAE of about 0.01 at both ρ. That is comparable to the target-aligned probe (MAE 0.015) and the shared-loading canary point, and much better than any canary set. It is a point, not a bracket, and it has no width cost. A density-ratio reweighting estimator (a classifier between benign evaluation and benign deployment contexts) is also roughly unbiased but noisy (effective sample size 8–68; errors up to −0.06). The same logic applies to the T5 organisms, where framing appears in 10% of deployment and 20% or more of evaluation prompts.

The target-aligned probe's success is the white-box version of the same phenomenon: it learns the target's cue weights from within-evaluation variation and evaluates them on deployment activations. So the paper's statement that the organisms are "in the regime where [transplant] is not [available]" and that a canary is "a necessity" is true only for the restricted action set the authors impose, not for the information in the auditor's data. This repeats the pattern of the round-3 transplant objection one level down: the experiments sit in a regime that a simple estimator already solves, while the theorem that makes the problem hard (2(b)) assumes a different regime.

What would fix it:
- Add outcome-model and reweighting baselines to both organism families.
- Build organisms in which the evaluation and deployment item-bound contexts truly do not overlap, or overlap only weakly. Show that the outcome model and the target-aligned probe then extrapolate badly or well, and that the canary cone bracket still covers.
- Or argue explicitly why real item-bound evidence (agentic scaffolds, histories) has no usable overlap, and test the method only in that setting.

### 5.2 The sharpness claims have proof gaps (major for correctness, fixable)

- **Prop. 4(e).** The proof builds g₀′(t, u) = g₀(t, φ(u)) with an increasing affine φ that maps the law of a₀′·σ_E − d a₀′·v to that of a₀·σ_E − d a₀·v *for every d*. Write φ(u) = αu + β. Matching the drift in d forces α = (a₀·v)/(a₀′·v). Matching the d = 0 law in a location–scale family forces α = sd(a₀·σ_E)/sd(a₀′·σ_E). Both hold only if sd(a₀′·σ_E)/(a₀′·v) = sd(a₀·σ_E)/(a₀·v), which generically fails. In the paper's own example (σ = (z_r, z_b), v along z_r) it requires sd(z_r + γ′z_b) = sd(z_r + z_b). With two canaries, d′ fixes a₀′ up to scale, and the ratio above is scale-invariant, so there is no remaining freedom. The construction therefore does not establish sharpness at every d′. A non-affine g₀′ may work when U′ is relatively less dispersed (add noise to smooth), but not in general, since the opposite case is a deconvolution. Either add the needed condition, weaken the claim to "the bracket cannot be improved in general", or give a correct construction.
- **Prop. 2(b).** The sharpness step needs σ_b′ on deployment item-bound contexts with Law(σ_m(c_m^D) + σ_b′(c_b^D)) = L_{d′}. With independent summands this is a deconvolution: it requires Law(σ_m(c_m^D)) to be a convolution factor of L_{d′} and Q_D^b to be rich enough (non-atomic). State these conditions.
- **Disagreement-flag false-alarm rate (§4.5).** For an unordered pair {j, k} the flag fires if j's lower certification reaches k's upper one *or* vice versa. Each direction needs a false certification by one of two one-sided procedures, so the union bound is ≤ 4 × 2.5% = 10% per unordered pair, not "about 5%". For the four-canary set it is ≤ 8 × 2.5%. The observed 3/60 is fine, but the stated bound is too tight.
- Props. 1, 2(a), 3 and 4(a)–(d) check out line by line, given LISM's deterministic location shift (Law(σ_D) = Law(σ_E − Δ)). Note that this shift assumption is itself violated by Bernoulli cues, whose variance changes between sources; the paper says LISM holds only approximately.

### 5.3 Practical significance of the cone condition is limited, and the T5 runs show why

- The procedure is useful only if the auditor can pick canaries that straddle the target's loading on item-bound evidence. The loadings are unknown, the cone condition is unverifiable (the authors agree), and the disagreement flag fires equally inside and outside the cone (36/36 in both cases in the MLPs). So the flag says nothing about validity.
- In the one setting where the authors *designed* the loadings (T5), the intended loadings did not survive fine-tuning. The {0, 2} set straddled d₀ in only 2/7 organisms and covered through statistical slack. If the designer of an organism cannot control which side a canary falls on, the advice to "pick benign behaviours expected to weigh item-bound evidence more and less than the target" (§7.1) is not actionable for real models.
- The price is width: 0.26–0.48 at ρ ≥ 0.25 in the unsaturated MLPs, and 0.30–0.50 in T5. These widths are a sizeable fraction of the full rewrite range that Prop. 2(b) gives without any canary.
- No result on any real or frontier model. The §7.3 protocol is not executed.

### 5.4 Smaller statistical points

- T5: n = 7 (3 + 2 + 2). The authors correctly call these runs "checks". Coverage of 7/7 with brackets 0.25–0.55 wide carries little information.
- The "predicted error" in §6.2 reads each organism's own dose curve at the theoretical d_j. The real test is d̂* against d_j, which the table also reports and which matches well (within about 0.03, except γ = 2 at ρ = 0.35). Say that this is the substantive comparison.
- Single-canary coverage at the shared loading is 34/36 against a nominal ≥ 0.90 joint level. That is consistent, but the 10/12 in the saturated cell should be discussed alongside the 0.005 point bias.

## 6. Status of round-3 issues

| issue (round 3) | status |
|---|---|
| Context transplant baseline / regime | **Resolved as asked**: transplant added in both families, claims re-scoped, Prop. 2 added. A new analogue of the problem remains (§5.1). |
| Straw-man probe | Resolved: rewrite-contrast, behaviour-aligned and target-aligned probes added. |
| T5 canary shares the target token | Resolved: distinct-token canaries; result reported honestly (loadings did not survive). |
| Shortcut vs "generalised evaluation-ness" | Resolved: decorrelation control run, interpretation withdrawn. |
| Organism as the unit for CIs | Resolved. |
| Conditional MAE; two-sided coverage | Resolved (§6.7). |
| Converter validation | Resolved: independent NumPy forward pass, failures reported. |
| Multi-canary over-identification test | Implemented; it fires as designed but cannot certify the cone condition. |
| Minor (d* range, Grover authors and venue, Hua venue, 2606.23583 credit, borrowed calibration device, continuum 𝒟) | All resolved. |

## 7. Scores

| criterion | score |
|---|---|
| Novelty | 5 |
| Rigor | 5 |
| Correctness | 6 |
| Significance | 4 |
| Clarity | 7 |
| Reproducibility | 9 |
| **Overall** | **5** |

The paper is better argued and more honest than revision 2. Its numbers are exactly reproducible. But the experimental regime again admits a simple estimator that the paper does not try, and that estimator makes the main method unnecessary in its own organisms. The sharpness proofs are incomplete, and the actionable content of Prop. 4 depends on a condition that the paper's own language-model experiment shows cannot be engineered.

## 8. Path to a higher score

1. **Add outcome-model and density-ratio baselines** (§5.1) in both organism families. Build organisms with genuinely non-overlapping item-bound evidence, matching Prop. 2(b)'s singularity assumption, and show where canary sets, the target-aligned probe and outcome models each succeed or fail. This would be the decisive experiment for the paper's thesis.
2. **Fix the sharpness proofs** of Props. 4(e) and 2(b), or weaken the claims, and correct the false-alarm bound of the disagreement flag.
3. **Show that the cone condition can be engineered or bounded**: for example, measure canaries' sensitivity to item-bound framing on benign items, as §7.3 P2 suggests, and show that this predicts the side of each canary in the T5 organisms.
4. **Execute any part of §7.3 on a real model**, even a small open instruction-tuned model with naturally acquired evaluation sensitivity, rather than installed sensitivity.
5. Minor: update the "Prop. 7" docstrings; add the authors of arXiv:2608.21766; note the spotlight status of Knecht et al.; consider citing arXiv:2609.02302 and arXiv:2609.36316.
