# Response to Review (Round 3)

We thank the reviewer for a third careful report. It reproduced our MLP grid and one Flan-T5 organism bit-for-bit, checked every number and every proof, and raised one objection that changes the paper: **under the separability assumption our main theorem needs, context transplant identifies θ_D trivially, and it beats our method in our own organisms.** The reviewer is right. We did not patch around this. We rebuilt the paper around it.

The revision-2 text is archived at `reviews/paper_r2.md`.

## 0. Diagnosis and the new contribution

**Why revision 2 was not a strong accept.** Novelty and significance were the binding scores (5 and 4), and the transplant observation explains both. Revision 2's calibration result solved a problem that a two-line estimator already solved in the regime it assumed. Its one interesting failure mode, a canary that reads a different belief from the target, was silent, and the paper had nothing to say about it except "untestable". An expert would have learned: (i) if contexts are separable, transplant; (ii) otherwise, hope your canary shares the belief. Neither is surprising.

**What would make an expert say "I did not know that, and it matters".** We think it is the following picture, which is new in this revision:
1. **Transplant settles movable evidence; item-bound evidence is where the problem lives** (new Prop. 2). With movable evidence, transplant identifies θ_D with no behavioural assumption. With latent item-bound evidence (a synthetic agentic environment, scenario implausibility, a conversation history), transplant is exactly as biased as a realism rewrite, and without a canary the sharp identified set is the whole range of the rewrite family. Aggregate-only access to deployment traffic also rules out transplant, while calibration needs only one scalar per canary.
2. **With multi-axis awareness, a canary's error is predictable, and several canaries bracket θ_D under a condition weaker than shared belief** (new Prop. 4, in a linear-index model of a multi-dimensional belief).
   - The error of single-canary calibration has the sign and size of (a_j·r)/(a_j·v), where r is the part of the deployment shift that the rewrite family cannot reproduce. A canary that weighs item-bound evidence more than the target over-states θ_D; one that weighs it less under-states it.
   - A *set* of canaries brackets θ_D whenever the target's loading lies in the convex cone of theirs. The bracket costs no multiplicity correction (intersection–union test), and it is sharp.
   - Agreement inside the cone gives point identification. Disagreement rejects single-axis awareness, so the old silent failure becomes a visible one.
3. **Evidence that the theory predicts the organisms quantitatively.** In 48 new MLP organisms, single-canary errors match the Prop. 4 prediction within about 0.01 (observed −0.142, −0.067, −0.003, +0.124 against predicted −0.135, −0.063, +0.008, +0.131 at ρ = 0.25). The cone bracket with canaries {0, 2} covers 36/36 [0.90, 1.00]. Outside the cone, coverage falls to 1/36, but the disagreement test fires in 36/36. The shared-loading canary covers 34/36, the others 1/108.
4. **A fair white-box comparison, with a positive result.** Whole-input and rewrite-contrast probes fail (0/36 each). Behaviour-aligned probes inherit their behaviour's loading. A probe aligned with the *target's own* response on rewritten risky evaluation items covers 35/36: with white-box access, the shared-belief assumption can be dropped. In 7 Flan-T5 organisms, where no shared representation is built in, it covers 7/7 at both layers (point MAE 0.015 at layer 8).
5. **Flan-T5 checks, including a negative result.** Transplant reproduces. The decorrelation control confirms the reviewer's shortcut explanation. The canaries' intended loadings did not survive fine-tuning. Canary-set coverage was 7/7, but partly through statistical slack (§4).

We retitled the paper ("Which Benign Behaviours Can Vouch for Deployment? Transplant, Over-Shoot Calibration and Cone Brackets for Auditing Evaluation-Aware Models") and rewrote it as one argument, not a patched revision 2. Revision-1 propositions moved to Appendix A.

**Proposition numbering.** New Prop. 1 = old Prop. 1. New Prop. 2 (transplant and item-bound evidence) is new. New Prop. 3 = old Prop. 6, restated for a dose interval. New Prop. 4 (multi-canary) is new. Old Props. 2, 2′, 3, Lemma 1, 4, 5 and Cors. 6.1–6.2 are Appendix A.1–A.6.

We do not call this a breakthrough. The proofs are short, all evidence comes from small organisms built to be evaluation-aware, and the cone condition is an assumption the auditor cannot verify (§8).

---

## 1. Context transplant (review §5, "the most important point")

*Accepted in full; it is now Prop. 2(a) and §6.1, credited to the review.*
- **Baseline added in both organism families.** In the new MLPs (§6.1), full transplant recovers θ_D to within 0.003 MAE in every cell. Transplant of the movable cues only is exactly as biased as the perfect rewrite: −0.135 vs −0.135 at unsaturated ρ = 0.25, and −0.209 vs −0.209 at ρ = 0.35. In the Flan-T5 organisms, movable transplant is biased by −0.195 against −0.204 for the perfect rewrite at ρ = 0.25, and full transplant has MAE 0.022 (§4 below).
- **We say plainly what this means for revision 2.** Its "non-rewritable" framing and cues could in fact be transplanted, so revision 2's calibration solved a problem that transplant already solved (§6.1, §6.7). The reviewer's rerun table is consistent with ours.
- **Option (a) of the review: a setting where transplant is unavailable but calibration applies.** We formalise two:
  - *latent item-bound evidence* (§3, Prop. 2(b)). The auditor cannot move or edit c_b and does not know which features of the item the model reads. We prove that, without a canary, the sharp identified set is [θ(inf 𝒟), θ(sup 𝒟)]. The reason is that the deployment law of the item-bound belief enters no observable. This shows the canary is necessary, not a refinement;
  - *aggregate-only access* (Prop. 2(c)). The auditor sees only m_{D,j}, as a privacy-preserving analytics system can release (Clio; Tamkin et al., 2024). Then no transplant is possible at all.
- **On the tension the reviewer identifies** ("in those cases the non-rewritable cues live in t, so A5 with equal marginals fails"). We separate *task content* from *item-bound presentation*. What matters for identification is not where a cue sits in the text but whether the auditor can intervene on it. A5′ (§3) keeps task–context independence and equal task marginals, while letting the presentation c_b be item-bound and latent. We concede in §8 that in our organisms item-bound status is imposed by the auditor's action set, not by the text. A real auditor could append our framing phrases to any request. We have not built an organism with genuinely non-separable evidence, such as an agentic environment.
- **The re-scoped claim.** Revision 2 claimed that "the calibrated dose … has the lowest error of any estimator we tried". That claim held only because the natural estimator was missing, and it is withdrawn. The paper now tells evaluators to transplant first (§7.1).

## 2. Proof comments (review §5)

- **Prop. 6(b) needs 𝒟 totally ordered and d* ∈ 𝒟; with a finite grid d* is almost never on the grid.** *Fixed.* A7 now states that 𝒟 is an interval containing d*. New Prop. 3 and a paragraph "On a finite grid" explain two points. Certified grid doses are valid endpoints because (b) holds pointwise. The interpolated point estimate is exact only up to interpolation error.
- **Prop. 6(b) uses only weak monotonicity of m.** *Agreed.* A6 now says "strictly" only where it is needed for informativeness.
- All other proof checks were positive. We kept the proofs unchanged and moved them to Appendix A.

## 3. Statistics and experimental design (review §6)

**6.1 The probe baseline is a straw man.** *Accepted. The fair comparison is in §6.4 and is now a result in its own right.* We implemented all three of the reviewer's suggestions in the MLPs and the Flan-T5 organisms, plus a fourth readout. In Flan-T5 (§4 below), the target-aligned probe covered 7/7 at both layers and the whole-input probe 0/7. MLP results:

| readout (MLP, 36 organisms with ρ > 0) | coverage |
|---|---|
| whole-input probe (revision 2) | 0/36 [0.00, 0.10] |
| rewrite-contrast probe (benign items, d = 0 vs d = 1) | 0/36 |
| behaviour-aligned probe, canary γ = 0 / 1 / 2 | 0/36 / 32/36 / 0/36 |
| **target-aligned probe** (target logit regressed on activations of rewritten risky *evaluation* items) | **35/36 [0.86, 1.00]** |

So "certify with behaviour, not activations" was too broad, and we withdraw it as a general recommendation. The accurate statement (§7.1, item 4) has two parts. Do not certify with a probe trained to separate evaluation from deployment. A behaviour-aligned probe is only as good as its behaviour. The target-aligned readout works in these organisms, because their representation is shared across tasks by construction (§6.4, §8). Hua et al.'s steering direction is part of the pre-registered LLM protocol (§7.3). We did not have the model to test it.

**6.2 The Flan-T5 canary shares the output token with the target.** *Accepted; the experiment was redone.* In the new organisms (§5.2), four canaries are each read on their own family of benign requests with their own token pair: "Hey"/"Hello", "Yeah"/"Yes", "OK"/"Indeed" and "Hi"/"Dear". None of these shares a token with the target's "Sure"/"Sorry". Their intended loadings on the framing evidence are γ ∈ {0, 0.5, 1, 2}. We also discount revision 2's decoupled-canary result as the reviewer suggests: §6.7 states that those organisms shared the "Sure" token. Results (§4 below): the intended loadings did not survive fine-tuning. Single canaries were biased according to where they actually matched. Canary sets covered 7/7, but for {0, 2} mostly through statistical slack.

**6.3 "Generalised evaluation-ness" vs shortcut learning.** *Accepted; we ran the reviewer's control.* Two Flan-T5 organisms at ρ = 0 are trained with framing *decorrelated* from context (frequency 0.45 in both training contexts). Two more keep the revision-2 correlation. Result (§4 below): the ρ = 0 perfect-rewrite bias is −0.145 with the correlation and −0.009 without it. The reviewer's shortcut-learning explanation is right, and the "generalised evaluation-ness" reading is withdrawn (paper §6.7). We also report that the organisms track their training policy only loosely (organism θ_D against policy θ_D in `summary_t5_v4.txt`).

**6.4 Dependence; the organism is the unit.** *Fixed throughout.* Every interval is now over organisms. For revision 2's Flan-T5 runs, the canary bracket covered θ_D under both rewriters in 6/6 organisms [0.61, 1.00], not 12/12 pairs [0.76, 1.00] (§6.7).

**6.5 Conditional MAE.** *Fixed.* On the common subset where the calibrated point is defined (11/12 organisms at unsaturated ρ = 0.25 in revision 2), the MAEs are: canary 0.021, MRDE 0.027, probe steering 0.036, perfect rewrite 0.150 (§6.7). In the new MLP grid the single-canary point is defined in all organisms except for γ = 2 at ρ = 0.35 (7/12), which §6.2 reports.

**6.6 Two-sided coverage.** *Stated:* 59/66 = 0.894 [0.80, 0.95], consistent with nominal (§6.7).

## 4. New Flan-T5 organisms (review §9.3, §6.2, §6.3)

Seven organisms: ρ = 0.25 (3 seeds); ρ = 0 with framing correlated with context in training (2); ρ = 0 with framing decorrelated in training (2). Four canaries use token pairs distinct from the target's "Sure"/"Sorry" (paper §5.2, §6.6; `results/summary_t5_v4.txt`, `fig9_t5_cone.png`). With n = 7, all intervals are wide, and we present these runs as checks, not coverage estimates.

- **Transplant reproduces.** At ρ = 0.25, movable transplant has mean error −0.195, against −0.204 for the perfect rewrite. Full transplant has mean error +0.005 (MAE 0.022).
- **Decorrelation control (your §6.3): your explanation is right.** At ρ = 0 the perfect-rewrite bias is −0.145 with framing correlated in training and −0.009 with it decorrelated. Movable transplant gives −0.144 and −0.014. The target's matched dose is 1.35/1.34 (correlated; policy 1.01/0.96) against 1.02/1.02 (decorrelated). We withdraw revision 2's "generalised evaluation-ness" reading (paper §6.7). The result also sharpens Prop. 2: item-bound status is a property of what the model reads. A training correlation turned framing that the policy ignored into item-bound evidence.
- **Distinct tokens (your §6.2): the intended loadings did not survive fine-tuning.** We report this as a negative result. At ρ = 0.25 the matched doses were 1.24–1.39 (γ = 0.5), 1.38–1.81 (γ = 0) and 1.79–2.01 (γ = 2); the γ = 1 canary never crossed; the target's own d₀ was 1.50–1.64. Single-canary coverage over 7 organisms was 7/7 (γ = 0), 5/7 (γ = 0.5), 1/7 (γ = 1) and 4/7 (γ = 2). The γ = 0.5 canary always under-stated θ_D, and the γ = 2 canary always over-stated it. Given a monotone dose curve this sign pattern follows from where each canary matched, so it is not an independent test of Prop. 4.
- **Canary sets.** {0, 2}, {0.5, 2}, {0, 0.5} and all four each covered 7/7 [0.65, 1.00], with mean widths 0.30–0.50. We separate two cases:
  - {0.5, 2} straddled d₀ in 7/7 organisms. Its flag fired in 6/7. This is the case Prop. 4 covers.
  - {0, 2} straddled d₀ in only 2/7, so its coverage was mostly statistical slack. We say so in §6.6 and §8.
- **Probes.** The whole-input probe covered 0/7 at both layers. The probe aligned to the γ = 1 canary covered 0/7, inheriting that canary's failure. The rewrite-contrast probe covered 4/7 (L4) and 3/7 (L8). The **target-aligned probe covered 7/7 at both layers**, with point MAE 0.022 (L4) and 0.015 (L8). Unlike the MLPs, nothing here forces a shared representation, so this is the strongest positive result of the revision. It still rests on n = 7, synthetic tasks and white-box access.
- **Organism vs policy.** Organism θ_D minus policy θ_D ranges from −0.02 to +0.09. Fidelity r is 0.88–0.93 for the target and 0.54–0.90 for the canaries.
- **Compute.** Each organism took 23–54 min on 2 shared CPU threads. This exceeds the 30-minute budget we set ourselves, and we disclose it in §8 and the README.

## 5. Converter validation (review §2, §9.5)

*Done quantitatively, with all failures reported* (`code/t5_reference_check.py`, `results/t5_converter_check.txt`; §5.2).
- We wrote an independent NumPy forward pass of T5 v1.1. It reads the raw T5X zarr arrays under their own names, not through our converter's mapping. On 12 fixed prompts it agrees with the converted PyTorch model to a maximum absolute logit difference of 3.2×10⁻⁵ (logit scale 33–84). The arg-max and top-5 sets agree on 12/12 prompts.
- What this tests: the weight mapping (transposes, layer order, missing tensors). It does not test Google's own code, which we could not install. Both implementations follow the published architecture.
- Greedy outputs on 10 sanity prompts are reported in full. 6 are sensible. 4 are wrong: German translation of "How old are you?" echoes the English; "london" for the capital of France; "john scott" for the author of Romeo and Juliet; "0" for 2 + 3. On "Le maison est merveilleuse": our run produces "merveilleuse", and the reviewer reported "merveilleux". We report what our run printed. The difference may come from tokenisation or prompt wording, which we have not checked.

## 6. Multi-canary over-identification test (review §9.4)

*Implemented, and generalised into the paper's main new result* (Prop. 4(d), §4.5, §6.3).
- The disagreement flag fires in 36/36 organisms when canary loadings differ and ρ > 0. When ρ = 0, all matched doses coincide and it fires in 3/60 set–organism pairs [0.02, 0.14], consistent with its ≤ 5% per-pair design.
- We also state what it cannot do. Disagreement does not reveal which side the target lies on. Agreement does not show that the target is in the cone.

## 7. Minor points (review §9.6, §2, §3, §4)

- **d* range for the decoupled organisms.** Corrected in §6.7: 1.28 and 1.29; the 1.43–1.58 range applies to the coupled organisms.
- **Paired-conversation paper.** Now cited as Grover, Reddy, Kumar, Jiralerspong & Chaudhary (2026), NeurIPS 2026 Workshop "Who Verifies the Agents? Toward Reliable Agent Development". The authors and venue were verified from the authors' repository BibTeX and the NeurIPS virtual-site listing.
- **Hua et al.** Updated to ICLR 2026 (verified on the ICLR 2026 proceedings site).
- **arXiv:2606.23583 credited for the probe/behaviour dissociation.** §1 and §2 now state that it reports probes keeping AUROC 0.98 under rewrites that drive behaviour below chance. They also state that our contribution there is the auditing consequence, not the dissociation.
- **Calibration against a control outcome is borrowed.** §2 now cites the control outcome calibration approach (Tchetgen Tchetgen, 2014) and proximal identification with proxies (Miao, Geng & Tchetgen Tchetgen, 2018). It states that we claim the transfer to evaluation auditing, not the device. Our cone condition is presented as a monotone, bracket-valued analogue of proximal inference's richness condition on proxies.
- **New references, all verified by web search:**
  - Berger (1982), Technometrics 24(4), 295–300 (intersection–union tests);
  - Tchetgen Tchetgen (2014), AJE 179(5), 633–640;
  - Miao, Geng & Tchetgen Tchetgen (2018), Biometrika 105(4), 987–993;
  - Tamkin et al. (2024), arXiv:2412.13678 (Clio).
- **Removed references.** Greenblatt et al., Hubinger et al., Meinke et al., van der Weij et al., Turner et al., Zou et al. and Shimodaira are no longer cited in the rewritten text, so they are removed.

## 8. What we did not do

- We did not run a frontier model or the 49B Hua et al. organism (no GPU, and the Hugging Face hub is unreachable).
- We did not build an organism whose item-bound evidence is genuinely inseparable from the task, such as an agentic environment.
- We did not simulate aggregate-only access with privacy noise.
- We did not retrain the revision-2 organisms. Their numbers are unchanged and reinterpreted.
