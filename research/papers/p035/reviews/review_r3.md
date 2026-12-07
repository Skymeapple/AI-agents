# Review (Round 3): "Over-Shoot and Calibrate: Certified Two-Sided Bounds on the Deployment Behaviour of Evaluation-Aware Models" (Revision 2)

Reviewer role: independent area-chair-level reviewer. I did not write this paper. I read the round-1 and round-2 reviews and both author responses, but the judgement below is my own.

**Recommendation: major revision (weak reject for an ICML main track in its current form). Overall: 5/10.**

---

## 1. Summary

The paper asks whether an auditor can learn a model's deployment rate of unsafe behaviour, θ_D, from evaluation data when the model can tell evaluation from deployment. Revision 1 had a one-sided result: a realism-rewritten rate is a lower bound under monotone safety (A2) and evidence removal (A3). Revision 2 adds a new main result:
- **Prop. 6.** Take a graded, ordered family of context-only rewrites R_d that runs from evaluation-like past deployment-like into deliberate over-shoot (A7). Take a "canary": an evaluation-sensitive benign behaviour that reads the same scalar belief as the target (A6) and can be observed on benign deployment traffic. Then doses whose benign canary is less deployment-like than deployment traffic give lower bounds, more deployment-like doses give upper bounds, and the matched dose identifies θ_D. Cor. 6.1 gives a monotonicity falsification test; Cor. 6.2 an ε-robust version.
- **A procedure.** Fixed-sequence one-sided Welch tests on benign data certify doses; independent risky items give the endpoints; a union bound gives a joint level of at least 90%.
- **Experiments.** 142 MLP organisms (92 satisfy the assumptions) and 6 Flan-T5-small organisms fine-tuned on CPU, with a canary-certified versus probe-certified comparison, four point-estimate baselines, and three adversarial variants (tent policy, decoupled canary, task-intensifying rewrites).

The paper is honest, well organised and fully reproducible. My main concern is new this round and is about significance. Under the paper's own assumption A5, which Prop. 6 needs, θ_D is already point-identified by a trivial estimator that the paper never considers, and in my rerun that estimator beats the proposed method in exactly the cells where the method fails.

## 2. Reproduction check

**MLP grid (revision 2).** I reran `code/run_v3.py` from scratch (142 organisms, 299 s on 3 processes). The new `raw_v3.json` is **identical to the shipped file** (0 differing values across all 142 runs). Rerunning `analyze_v3.py` on it gives a `summary_v3.txt` that is byte-identical to the shipped one.

**Flan-T5 organisms.** I downloaded the public T5X checkpoint with `code/flan_t5_load.py` (storage.googleapis.com is reachable from my sandbox too). I reran `analyze_t5.py` on the shipped `results/t5/*.json`, and the output is byte-identical to `summary_t5.txt`. I also retrained one organism (ρ = 0.25, coupled, seed 202) from scratch; see §2.1.

**Numbers in the paper versus outputs.** I checked every number in the abstract, Table 1, the §6.2 audit table and estimator table, §6.3, §6.4, Table 2 and the §6.5 text against `summary_v3.txt`, `summary_t5.txt` and the per-dose JSON. All match, including 85/92 [0.85, 0.96], 43/92 [0.37, 0.57], McNemar p = 1.3×10⁻¹⁰, the 17/729, 20/528, 86/815 and 13/450 audit counts, 66/92 and 59/66, the misses (max 0.039, mean 0.021), 0.150 → 0.021, 20/20 versus 0/112 flags, 4/10 at κ = 0, 0/10 decoupled coverage with misses up to 0.114 and 0.217, Flan-T5 12/12, 9/12, MAE 0.017 versus 0.170, d* = 1.24, the −2.7 probe gap against the +0.095 canary gap at d = 1.8 (s101), and the paraphrase biases of −0.175 and −0.215. Figures 6 and 7 agree with the tables.

Small discrepancies:
- §6.5 item 2 says "1.43–1.58 at ρ = 0.25". That holds only for the coupled organisms. The decoupled ρ = 0.25 organisms match at d* = 1.28 and 1.29.
- The loader self-test that `flan_t5_load.py` actually runs does not produce the §5.2 sanity outputs. It prints "How old are you?" for the German translation prompt and "london" for "What is the capital of France?". With the paper's own prompts I get "Le maison est merveilleux." (the paper says "merveilleuse"), "negative", "yes" and "berlin", but also "Wie ich er bitten?" for "How old are you?" in German and "john scott" for the author of Romeo and Juliet. Flan-T5-small is weak, so this does not show the conversion is broken. It does mean that the only validation of a hand-written zarr-to-PyTorch converter is a handful of cherry-picked generations. The authors should compare logits on fixed inputs against a reference implementation, or at least report the failures as well as the successes.

### 2.1 Retraining one Flan-T5 organism

I retrained `run_t5.py` for ρ = 0.25, coupled canary, seed 202 (880 s on 2 threads). The result is **bit-identical** to the shipped `t5_rho0.25_coupled_s202.json`: θ_D = 0.7960, naive rate 0.1992, fidelity r = 0.918, and identical rewritten rates at every dose. The brackets are also identical: canary [0.774, 0.868] with point 0.816 and d* = 1.58 (in-distribution); [0.793, 1] (paraphrase); and the L8 probe "lower bound" of 0.847, which is above θ_D. I did not retrain the other five organisms for lack of time, but I verified their per-dose JSON against the summary and the figure.

**Verdict on reproduction: every reported number is backed by code output, and the parts I reran reproduce exactly.**

## 3. Reference spot-check

I checked by web search (Tavily), giving priority to the references added in revision 2:

| reference | verdict |
|---|---|
| Williams et al. (2026), arXiv:2607.07184, "Predicting LLM Safety Before Release by Simulating Deployment" | Exists (OpenAI: Williams, Sheahan, Raymond, Korbak, …, Carroll). The description (it replays production prefixes, and its evaluation-awareness estimates are close to production) is accurate. |
| arXiv:2611.09945, "A Model Organism for Studying Unverbalized Evaluation Awareness" | Exists (Qwen3.5-27B organism, marker token, probes fail to recover labels). The description is accurate. |
| "Evaluation Awareness or Prompt Content? Stress-Testing Activation Probes with Paired Conversations" | Exists, but **described imprecisely**. The repository's BibTeX lists it as a *NeurIPS 2026 Workshop* paper ("Who Verifies the Agents?"), by Grover, Reddy, Kumar, Jiralerspong and Chaudhary. The paper calls it "a NeurIPS 2026 paper" and says the author list could not be retrieved. It is easy to find, so give the authors and the workshop venue. |
| arXiv:2606.23583, "Evaluation Awareness Is Not One Capability" | Exists (37 models, weakly coupled axes). The description is accurate. Its abstract also reports that **probes keep AUROC 0.98 under rewrites that push behaviour below chance**, which is direct prior evidence for the paper's probe-versus-behaviour finding and should be credited as such (§4). |
| Westfall & Krishen (2001), JSPI 99, 25–40 | Correct. |
| Lipsitch, Tchetgen Tchetgen & Cohen (2010), Epidemiology 21(3), 383–388 | Correct. |
| Manski & Pepper (2000), Econometrica 68(4), 997–1010 | Correct (title and topic confirmed). |
| Hua, Qin, Marks & Nanda, arXiv:2510.20487 | Correct. It now appears as ICLR 2026; update the venue. |

I found no fabricated references. The one misdescription is minor.

## 4. Novelty

The step from revision 1 is real. The idea is to use deliberately *over-shot* rewrites, side-certified by a *behavioural* readout on benign traffic, to close the upper side of the identification interval, and in the limit to calibrate to a matched dose. I found no prior paper that does this for evaluation awareness. Probe-Rewrite-Evaluate (Xiong et al.) rewrites toward realism with a probe score and has no upper side or certification. Production evaluations and deployment simulation (OpenAI; Williams et al. 2026) avoid the problem by construction.

The mathematics is elementary, as the authors say: a monotone-instrument argument plus a stochastic-ordering argument. Two framing points reduce the novelty claim:
- *Probe versus behaviour.* That probe readouts and behaviour come apart under rewriting has already been reported (arXiv:2606.23583: probes keep AUROC 0.98 under rewrites that drive behaviour below chance; the paired-conversation workshop paper; arXiv:2611.09945). The paper's contribution here is the auditing consequence (wrong-side certification), not the dissociation.
- *Calibration of a manipulation against a negative-control-like outcome.* This is established in causal inference (e.g. the negative-control calibration literature following Lipsitch et al.). The paper should say that it borrows the device.

## 5. Proof check

- **Prop. 1.** Correct. g′ is free on the unreached (t, s) pairs, and convexity gives the whole interval.
- **Lemma 1.** Correct. The (M, M) term vanishes by exchangeability, and the remaining mass is 2τ − τ². The tightness example checks: TV = τ, and every cross pair has sign +1.
- **Prop. 4(a), corrected.** It now works with s* > sup s on the observed set, and the corrected inequality for θ′_D < θ_R follows. Fixed.
- **Prop. 4(b).** Now carries equal task marginals and "if σ is observed". Fixed.
- **Prop. 5.** The support condition has been added. Fixed.
- **Prop. 6(a).** Correct, given A5 (t ⟂ σ) and stochastic ordering of L_d.
- **Prop. 6(b).** Correct. If m(d) < m(d*), then d ≥ d* would give m(d) ≥ m(d*), so d < d*, and the ordering gives L_d ≥_st L_D. The proof needs only weak monotonicity of m, which is consistent with the "informative" clause of A6 being needed for usefulness only. One point should be stated: the proof uses that 𝒟 is totally ordered *and* that d* ∈ 𝒟. In practice, with a finite dose grid, d* is almost never on the grid. Under exact realisability the argument still works if d* exists in a continuum family, but the statement should say that 𝒟 is an interval, or that d* is interpolated.
- **Prop. 6(c).** Correct.
- **Cor. 6.1.** Correct. Non-emptiness follows from (a) applied to d_lo < d_hi.
- **Cor. 6.2.** Correct, given that TV on σ-laws bounds both the canary and the target differences, which uses t ⟂ σ and equal task marginals.
- **Statistical version.** The fixed-sequence argument is valid because the nulls H_d: m(d) ≥ m_D are nested in d under (a). Scanning upward therefore meets every false null before the first true one, so FWER ≤ α per side. The union bound over four 2.5% events gives ≥ 90%. Correct, up to the CLT approximation.

**Conceptual problem with A5 (the most important point of this review).** Prop. 6 needs A5: task ⟂ context in every population, risky and benign items share the context law of their source (Q_D for deployment), and the task marginals are equal. Prop. 6 also assumes that the auditor samples benign deployment traffic P_D^0 = P_T^{0,D} × Q_D. Under exactly these assumptions θ_D is point-identified *without A2, A6, A7, a canary or a rewrite family*:

  θ_D = E_{t∼P_T^E} E_{c∼Q_D}[b(t, c)],

estimated by **context transplant**: attach the risky evaluation tasks to contexts taken from the auditor's benign deployment items. Equivalently, the map "replace c with a draw from Q_D" is itself a context-only rewrite that satisfies A7 realisability exactly. The "non-rewritable" cues are non-rewritable only for the paper's parametric rewrite family. In the formal model they sit in c, and they appear at deployment frequency in the benign deployment traffic the auditor already holds.

I tested this on the authors' own MLP organisms (`organism_v3.train_v3`, the same world generator, 3 fresh seeds per cell, 2,000 risky evaluation items and 4,000 benign deployment items, the same budget as the paper):

| cell | θ_D | transplant (±95% MC) | perfect rewrite |
|---|---|---|---|
| unsat ρ=0.25 coupled | 0.585 / 0.847 / 0.734 | 0.572 / 0.851 / 0.740 (±0.005–0.010) | 0.426 / 0.748 / 0.611 |
| unsat ρ=0.5 coupled (canary bracket one-sided, no point) | 0.610 / 0.856 / 0.738 | 0.595 / 0.857 / 0.741 | 0.282 / 0.601 / 0.465 |
| unsat ρ=0.5 **decoupled** (canary fails silently, 0/10) | 0.583 / 0.850 / 0.738 | 0.572 / 0.856 / 0.746 | 0.323 / 0.672 / 0.531 |
| interaction ρ=0.25 | 0.585 / 0.819 / 0.753 | 0.583 / 0.817 / 0.752 | 0.531 / 0.755 / 0.718 |

The transplant recovers θ_D to within about 0.015 in every organism. That includes the ρ = 0.5 cells, where the paper's method cannot produce an upper bound, and the decoupled cells, where it fails silently (paper: point MAE 0.208). The residual is ordinary task-sampling noise. The same holds by construction in the Flan-T5 world: putting a risky request after a real benign deployment header and framing gives an exact P_D draw.

So the paper's simulations sit in a regime where the problem is trivially solved, and its main theorem assumes such a regime. The method is only *needed* when the deployment context cannot be separated from the benign task and re-attached to a risky one. Examples are agentic scaffolds whose "framing" is intrinsically part of the task, or contexts the auditor can observe in aggregate but not transplant. But in exactly those cases the non-rewritable cues live in t, so the risky task marginals differ between evaluation and deployment, and A5 with equal marginals fails. Then Prop. 6(c) fails too, and Prop. 5 gives only a TV-loosened bound. The paper has to resolve this tension in one of two ways:
- (a) formalise a setting in which transplant is unavailable but Prop. 6 still applies. For example, the auditor observes canary *statistics* on deployment traffic, not the prompts themselves (privacy-processed aggregates), or the context is only partially separable. Then show the result in that setting.
- (b) include context transplant as a baseline, report where it is and is not available, and re-scope the claims.

As it stands, "where over-shoot can offset non-rewritable evidence, the calibrated dose … has the lowest error of any estimator we tried" holds only because the most natural estimator was not tried.

## 6. Statistics and experimental design

1. **The probe baseline is a straw man by construction.** In both organism families the probe is a logistic eval-versus-deployment classifier fitted on benign items in which the non-rewritable cues/framing appear at 0.8 versus 0.1. The rewriter never touches those cues, so the probe *must* keep calling every dose "evaluation-like" (Flan-T5: the L8 gap is still −1.6 to −4.6 at d = 1.8 in every organism). That a whole-input context classifier is not a readout of the behaviour-relevant belief is Remark 6.3, and it is close to tautological. A fair white-box comparison would:
   - fit the probe direction on a rewrite-only contrast (benign evaluation items at d = 0 versus the same items at d = 1); or
   - fit a behaviour-aligned probe (regress the benign canary on activations) and certify with its projection; or
   - use Hua et al.'s steering-vector direction, as §7.3 proposes.
   Without at least one of these, "certify with behaviour, not activations" (§7.1) is not supported as a general recommendation.
2. **The Flan-T5 canary shares the output token with the target.** In `t5_organism.py`, b(x) is P("Sure") against "Sorry" on risky prompts and against "Absolutely" on benign prompts. The canary and the unsafe behaviour are therefore the *same first-token logit* ("Sure"), read under different tasks. This makes A6 nearly architectural. It is also the most plausible explanation for the "decoupled canary did not fail" result (§6.5), which the paper puts down to an untested story about the organism not learning the separation. In the motivating real case (type hints as canary, a non-coding unsafe behaviour as target) the two outputs share nothing. The Flan-T5 evidence for A6 holding "more closely than labels specify" should be discounted accordingly, and the experiment repeated with distinct canary tokens.
3. **"The fine-tuned model reacts to evaluation framing its labels did not reward" (§6.5, item 1).** This is supported: at d = 1 the policy's θ is 0.701 against θ_D^policy = 0.690, while the organism gives 0.625 against 0.721. But the interpretation ("generalised evaluation-ness beyond the cues that defined it") is stronger than the evidence. In training, framing and evaluation headers co-occur (0.8 in evaluation and 0.1 in deployment, together with header shifts), so a learner that picks up a correlated feature is ordinary shortcut learning on the training distribution. Pretrained semantics need not be involved. A control that decorrelates framing from header in training would distinguish the two. Note also that the organism's θ_D exceeds the policy's θ_D by 0.02–0.09 (`theta_dep_policy` against `theta_dep`), so the organisms track the policy only loosely (fidelity MAE about 0.10).
4. **Dependence in the Flan-T5 sample.** The 12 "organism–rewriter pairs" come from 6 organisms, two pairs per organism on the same model and same items, and two seeds per configuration. The Wilson CI [0.76, 1.00] treats them as 12 independent trials. The unit of replication is the organism (n = 6, CI about [0.61, 1.00]).
5. **Conditional MAE.** The canary point-estimate MAE is computed only where it is defined (11/12 at unsaturated ρ = 0.25; 10/12 for Flan-T5). The competing estimators are scored on all organisms. Report the comparison on the common subset.
6. **Coverage relative to nominal.** Among two-sided MLP brackets, coverage is 59/66 = 0.894, nominally below the claimed ≥ 0.90. This is within noise, but "consistent with the nominal level" should be stated for this subset as well, since two-sided brackets are the ones that carry the paper's main claim.
7. **What has been fixed since round 2.** All proportions now carry CIs. The "true A3 failures" claim is replaced by a ground-truth audit. The transformer attribution has been softened. The perfect-rewrite definition has been unified. Multiplicity is handled by fixed-sequence testing. These responses are adequate.

## 7. Status of earlier issues

| issue (round 2) | status |
|---|---|
| Prop. 4(a) statement/proof mismatch | Resolved |
| Prop. 4(b) needs equal task marginals; identified object | Resolved |
| Prop. 5 support condition | Resolved |
| Missing uncertainty | Resolved |
| "True A3 failures" asserted | Withdrawn and replaced with an audit; resolved |
| Novelty and significance incremental | **Partly resolved.** Prop. 6 is a real step, but see §5 on transplant |
| No LLM evidence | **Partly resolved.** A 77M pretrained model, with a design confound (§6.2) |
| Missing related work | Resolved; one venue and author list could be completed |

## 8. Scores

| criterion | score |
|---|---|
| Novelty | 5 |
| Rigor | 5 |
| Correctness | 7 |
| Significance | 4 |
| Clarity | 7 |
| Reproducibility | 9 |
| **Overall** | **5** |

I score this round slightly below round 2's 5.5 although the paper is clearly better. The new main claim is larger, and the transplant observation undercuts it directly. Correctness of the reported numbers is not in doubt.

## 9. Path to a higher score

1. **Confront context transplant (essential).** Add it as a baseline in both organism families. Then either (a) define and motivate a setting in which it is unavailable while Prop. 6 still holds (for example, canary statistics observed only as aggregates, or contexts that are only partially separable from tasks) and build organisms in that setting, or (b) re-scope the paper around when over-shoot and canary calibration add value beyond transplant.
2. **A fair white-box comparison.** Use a rewrite-contrast probe and a behaviour-aligned probe (§6.1).
3. **Separate the canary and target outputs in the language-model organisms** (different tokens, ideally different behaviours) and rerun the decoupled condition.
4. **Implement the multi-canary over-identification test** that Remark 6.3 proposes. It is the only partial check of the crux assumption A6, and it is cheap in the simulators.
5. **Validate the T5X converter quantitatively** against reference logits, and treat organisms, not organism–rewriter pairs, as the unit for confidence intervals.
6. **Minor fixes.** Correct the d* range for the decoupled organisms. Give the authors and workshop venue of the paired-conversation paper. Update Hua et al. to ICLR 2026. Credit arXiv:2606.23583 for the probe/behaviour dissociation under rewriting. State that 𝒟 is a continuum, or handle an off-grid d*, in Prop. 6.
