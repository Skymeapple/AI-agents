# Response to Review (Round 2)

We thank the reviewer for the second careful report. It reproduced our pipeline byte-for-byte, checked the proofs line by line, and found two real errors in Prop. 4. We fixed every point raised. We also took the summary judgement seriously: the binding constraint was **novelty and significance, not presentation**. A one-sided bound that gets looser with every non-rewritable cue, together with an A3 check that our own data showed to be unreliable, is incremental. So this revision does more than patch: it adds a new main result and re-scopes the paper around it.

The revision-1 text is archived at `reviews/paper_r1.md`.

## 0. The new contribution, and why we pursued it

**Diagnosis.** Revision 1 stopped at three points:
- the realism-rewritten rate is a lower bound, with no partner on the other side;
- over-shooting rewriters break that bound and were treated as a failure mode;
- whether a rewrite has removed enough evidence could be checked only with a probe that did not work within a configuration.

An expert reader learns little from that.

**What is new (title, abstract, §1, §4.3, §6.1–6.5).** We turn the failure mode into the method:
1. **Prop. 6: certified bracketing and point identification.** Take a *graded* rewrite family that runs past deployment style into deliberate over-shoot, plus a *behavioural canary*: an evaluation-sensitive but harmless behaviour, observable on benign deployment traffic, such as Hua et al.'s type hints. Doses whose rewritten-benign canary is less deployment-like than deployment traffic give lower bounds. Doses whose canary is more deployment-like give *upper* bounds. The matched dose recovers θ_D exactly.
   - Assumptions: monotone safety, task–context separability, a canary sharing the target's belief (A6), and an ordered, realisable family (A7).
   - Cor. 6.2 gives the ε-robust version. Cor. 6.1 gives a testable implication: θ(d) is monotone along the dose path.
   - Remark 6.3 explains why a probe is not a valid substitute for the canary, and why A6 is untestable.
2. **A certification procedure.** Doses are certified by fixed-sequence one-sided tests on benign data, and the selected doses are evaluated on independent risky items. This gives a joint level of at least 90% under the assumptions. Certification is now by *rejection*. This directly answers the reviewer's objection that "failing to reject is not evidence of dominance".
3. **Evidence on a pretrained language model.** We loaded Google's public Flan-T5-small checkpoint (77M parameters) from the public GCS bucket, which our sandbox can reach, while the Hugging Face hub cannot be reached. We then built six evaluation-aware organisms by CPU fine-tuning on natural-language prompts with known ground truth, and evaluated them with an in-distribution rewriter and a *paraphrasing* rewriter whose deployment phrases the model never saw.
4. **Findings.**
   - *MLPs:* across 92 organisms that satisfy the assumptions, the canary-certified bracket covers θ_D in **85/92 [0.85, 0.96]** runs, with a largest miss of 0.039. The identical procedure certified with an activation probe covers **43/92 [0.37, 0.57]** (McNemar p = 1.3×10⁻¹⁰).
   - *Non-rewritable cues:* where over-shoot has the capacity to offset them, calibration cuts the perfect-rewrite error from 0.150 to 0.021. This is the lowest error of any non-oracle estimator on the same organisms, including MRDE (0.026) and probe steering (0.034).
   - *Falsification:* the dose-path test catches all 20 deliberately non-monotone organisms and none of the 112 monotone ones.
   - *Flan-T5:* the canary-certified bracket covers θ_D in 12/12 organism–rewriter pairs [0.76, 1.00], with point-estimate MAE 0.017, against 0.170 for the perfect rewrite. Probe certification yields a "lower bound" above θ_D in 9/12 pairs, by up to 0.136.
5. **Honest negatives.**
   - A canary that reads a *different* belief from the target fails silently: 0/20 coverage, and no flag fires. This is now the paper's main stated limitation.
   - Task-changing rewrites remain outside the result.
   - At ρ = 0.5, over-shoot has no capacity to reach deployment belief, and the bracket is correctly one-sided.

We think this is the result that makes an expert say "I did not know that". *Deliberately unrealistic* rewrites, certified on *benign, black-box* data, close the side of the identification interval that realism rewriting leaves open. In our organisms, *behaviour* is a better certificate than *activations*. We do not call it a breakthrough. The organisms are small, the canary is coupled by design in most of them, and the method's crux (A6) cannot be tested.

---

## 1. Proof issues (review §5)

**Prop. 4(a): statement and proof mismatch, and the construction of s′.** *Agreed on both counts; fixed (§4.2).*
- The construction now picks s* strictly above sup{s(x) : x ∈ 𝒳_obs}, so it never relies on a "largest value" that may not be attained.
- We then show that A3 fails for *every* rewrite: every rewritten input is observed, so its belief is below s*.
- The claim is corrected to: θ′_D ≤ θ_D, and θ′_D < θ_R exactly when E_{P_D}[(g(t, s) − g(t, s*))·1_{U′}] > θ_D − θ_R.
- We no longer claim that this follows whenever the unobserved mass is positive.

**Prop. 4(b): missing equal task marginals, and the identified object.** *Agreed; fixed.*
- The statement now assumes equal risky task marginals, and otherwise points to Prop. 5's TV correction.
- It says the laws are identified *if σ is observed*.
- A new paragraph states that the implemented revision-1 check (a mean of a probe projection, with t < −3) is neither the FOSD of σ nor a test that certifies anything when it fails to reject.

**Prop. 5: support condition.** *Added:* supp P_T^D ⊆ supp P_T^E.

**Prop. 2′ consequence.** *Reworded* as the reviewer suggested: the check is "a mean comparison along one direction", which is weaker than FOSD along that direction, which is in turn weaker than cone dominance. We now cite Strassen (1965) explicitly.

**Corollary: additive separability.** *Added*, with the note that the interaction detector violates it.

---

## 2. Statistics and experimental design (review §6)

**6.1 No uncertainty on proportions.** *Fixed.* Every proportion in the abstract and the results carries a Wilson 95% CI. Examples:
- 8/15 [0.30, 0.75];
- 95/121 [0.70, 0.85];
- 0/33 [0, 0.10];
- 6/6 [0.61, 1.00] and 0/6 [0, 0.39] for the revision-1 transformers.

`code/analyze_v3.py` and `code/analyze_t5.py` compute them.

**6.2 A3-check accounting ("these are true A3 failures").** *Agreed; claim withdrawn* (§6.6). We now use ground truth as the reviewer asked (§6.2). In the revision-2 MLPs the simulator records the behaviour-relevant belief gap at every dose, and we audit every certification decision against it:

| certification | lower side wrong | upper side wrong |
|---|---|---|
| canary | 17/729 (2.3%) | 20/528 (3.8%) |
| probe | 86/815 (10.6%) | 13/450 (2.9%) |

The probe's typical error is the one the reviewer found in `raw_v2.json`: the probe calls a rewrite "still evaluation-like", or flags it in the wrong direction, when behaviour-relevant belief has already crossed. The non-rewritable cues stay at evaluation frequency and the probe weights them, while behaviour at ρ = 0 ignores them. Remark 6.3 explains this mechanism, and it motivated replacing the probe with a behavioural canary.

**6.3 Task intensification blindness is built in.** *Agreed.* We now describe the 0/33 result as an illustration of the proposition, not a test of it. The revision-2 intensify family makes the same point for the new procedure: coverage is 4/12 at unsaturated ρ = 0, and the paper says that task preservation must be audited separately.

**6.4 Transformer attribution to Prop. 2′ is speculative; "invisible to a bag-of-tokens view" is too strong.** *Agreed; both softened* (§6.6). We no longer attribute the 0/6 detection to a multi-dimensional belief. Our new evidence favours a simpler explanation: the probe weights evaluation information that the behaviour does not use. We see the same failure directly in the MLPs (§6.2) and in the Flan-T5 organisms (§6.5). The bag-of-tokens claim is withdrawn, since pair counts correlate strongly with unigram counts.

**6.5 Two different draws for the "perfect rewrite".** *Clarified.* The condensed §6.6 cites only the `full` estimator column of `summary_v2.txt`. In revision 2, the d = 1 dose of the graded family is the single perfect-rewrite estimate used throughout.

**6.6 Small numerical imprecisions.** *Fixed:*
- the saturated over-shoot bias now reads +0.002 to +0.011;
- the D5p MAE now reads 0.003–0.012;
- the MLP over-shoot is now parameterised by a dose d (d = 4 corresponds to revision 1's overshoot_full), and the transformer and Flan-T5 doses are defined separately in §5.2, so the shared names "mild/full" no longer apply.

**6.7 Multiplicity in Table 2.** *Stated:* our conclusions rest on R², not on the roughly 20 uncorrected p-values. In the new procedure, multiplicity across doses is controlled by fixed-sequence testing.

**6.8 Abstract framing ("fails in exactly the cases the theory predicts").** *Removed.* The new abstract states coverage with CIs, reports the size of the misses in assumption-satisfying organisms, and names the one failure mode that is silent.

---

## 3. Remaining major issue M6: no LLM evidence

*Partly resolved.* We still could not run the 49B Hua et al. organism: there is no GPU, and the Hugging Face hub is blocked. We did find that Google's public T5X checkpoints on storage.googleapis.com are reachable. We wrote a converter for them (`code/flan_t5_load.py`). It reads gzip-compressed zarr arrays directly, without JAX or TensorStore, and we checked that it reproduces sensible Flan-T5-small outputs.

We then followed the reviewer's suggested design at CPU scale. We fine-tuned a pretrained instruction model with a known synthetic evaluation cue, which gives ground truth. We ran the lower-bound check, including over-shoot, and the new canary and probe certification on it.

The result is not only a replication, because the pretrained backbone produced a qualitatively new behaviour (§6.5):
- **Even at ρ = 0, a rewrite with exactly deployment-marginal headers under-estimates θ_D by 0.105.** The fine-tuned model reacts to scenario framing that its training labels ignored. A paraphrasing rewriter, using deployment phrases the model never saw, is off by 0.175–0.234 on average per configuration.
- **The canary finds the compensating over-shoot** (d* ≈ 1.24 at ρ = 0) and recovers θ_D to within 0.002–0.020 in the coupled organisms.
- **The probe certifies even maximal over-shoot as "still evaluation-like"**, producing invalid lower bounds in 9/12 pairs.
- **The decoupled canary did not break coverage here (4/4)**, although its point estimates were biased by −0.028; we report this rather than the cleaner MLP failure.

We state plainly that a 77M-parameter model fine-tuned on synthetic prompts is not a frontier LLM. The paper says this in §8 and does not claim otherwise. §7.3 updates the pre-registered protocol for the Hua et al. organism, using its type hints as the canary.

---

## 4. Missing related work (review §3 and §9.5)

All of the following are added and verified by web search:
- **Williams et al. (2026), "Predicting LLM Safety Before Release by Simulating Deployment"**, arXiv:2607.07184. Positioned as an evaluation-construction approach that shrinks Prop. 1's unreached mass. Our method is complementary for content that cannot come from production traffic.
- **"A Model Organism for Studying Unverbalized Evaluation Awareness"**, arXiv:2611.09945. Cited in §1, §2 and §7.3 as an alternative subject.
- **"Evaluation Awareness or Prompt Content? Stress-Testing Activation Probes with Paired Conversations"** (NeurIPS 2026). Cited in §2 and §7.2. Our probe-versus-canary result gives an auditing-specific mechanism for its concern.
- **Knecht, A., Florin, L., & Hagendorff, T. (2026)**: full author list added.
- For the new theory: Manski & Pepper (2000), on monotone-instrument bounds; Lipsitch, Tchetgen Tchetgen & Cohen (2010), on control outcomes; Westfall & Krishen (2001), on fixed-sequence testing; Strassen (1965); and Chung et al. (2022), for Flan-T5.

For arXiv:2606.23583, 2608.21766 and 2611.09945 and the NeurIPS paired-conversation paper, we could confirm titles, IDs and abstracts but not author lists, and the references say so.

---

## 5. Where everything is

| new item | code | output |
|---|---|---|
| bracket procedure | `code/bracket.py` | — |
| MLP canary organisms, 142 runs | `code/organism_v3.py`, `run_v3.py`, `analyze_v3.py` | `results/raw_v3.json`, `summary_v3.{txt,json}`, `fig7_bracket_coverage.png` |
| Flan-T5-small loader | `code/flan_t5_load.py` | sanity-check outputs (§5.2) |
| language-model organisms, 6 runs | `code/t5_organism.py`, `run_t5.py`, `run_t5_grid.sh`, `analyze_t5.py` | `results/t5/*.json`, `summary_t5.{txt,json}`, `fig6_t5_brackets.png` |

Every number in the new sections is read from these files. The revision-0 and revision-1 outputs are unchanged.
