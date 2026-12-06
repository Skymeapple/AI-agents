# Cue or Act? Trigger-Shift Failure of Supervised Deception Probes and a Label-Free Belief–Output Mismatch Detector in Small Transformers

**Target venue:** ICLR (main track; interpretability and safety)

## Abstract

Linear probes on internal activations are reported to separate honest from deceptive model outputs with high in-distribution accuracy, yet recent benchmarks find that they transfer poorly across kinds of lies. We study one mechanism for this gap in a setting where ground truth is known exactly. A probe trained on "honest vs. instructed-lie" activations sees two differences at once: the *cue* that makes the model lie (the instruction) and the *act* of emitting something the model represents as false. We give a linear-Gaussian model in which the probe's in-distribution separation is split between these two components: on the probit scale, transfer to a lie with a different trigger plus the false-alarm separation on cue-without-lie inputs equals in-distribution separation, and the split is not identifiable from the training data. We then train 4-layer transformers (209,152 parameters, 6 seeds) in a synthetic world with three lie triggers (an instruction, an incentive tied to the listener, a memorised "sleeper" trigger) and two cue-without-lie controls. A logistic-regression probe trained on instructed lies reaches AUROC 0.988 in distribution but 0.654 and 0.688 on the two unseen triggers, while scoring honest answers given under the lie instruction at AUROC 0.917 against ordinary honest answers. We propose a detector that needs no examples of lying: per-layer decoders of the answer are fit on honest data only, and an input is flagged when the model's own output is improbable under those decoders. It reaches AUROC 0.987, 0.968 and 0.953 on the three triggers with 0.634 on the cue-without-lie control. The paper also reports what did not work. Adding cue-without-lie negatives to probe training did not improve transfer in the transformers, contrary to the linear model. Fine-tuning the model against the frozen mismatch detector drove its AUROC to 0.04 with no change in behaviour, although refitting the decoders on honest data from the modified model recovered 0.86–0.93. All results are from toy models; we state a protocol for testing the same predictions on language models, which we did not run.

## 中文摘要

已有研究报告称，基于内部激活的线性探针在分布内能够以很高的准确率区分诚实输出与欺骗输出，但近期的基准测试发现这类探针在不同类型的谎言之间迁移很差。本文在一个真值完全已知的环境中研究造成这一差距的一种机制。以“诚实 vs. 被指令说谎”的激活训练的探针同时看到两种差异：使模型说谎的*线索*（指令本身），以及输出模型自身表征为假的内容这一*行为*。我们给出一个线性高斯模型，证明探针的分布内可分性在这两个分量之间被分割：在 probit 尺度上，对另一触发条件下谎言的迁移能力，加上对“有线索但未说谎”输入的误报可分性，等于分布内可分性；并且这一分割比例无法从训练数据中识别。随后我们在一个合成世界中训练 4 层 Transformer（209,152 个参数，6 个随机种子），该世界包含三种说谎触发条件（指令、与听者相关的激励、记忆式的“潜伏”触发器）和两种“有线索但未说谎”的对照。仅用指令谎言训练的逻辑回归探针在分布内 AUROC 为 0.988，但在两种未见触发条件上只有 0.654 和 0.688，同时把“在说谎指令下给出的诚实回答”与普通诚实回答区分开的 AUROC 高达 0.917。我们提出一种不需要任何说谎样本的检测器：仅在诚实数据上逐层拟合答案解码器，当模型自身的输出在这些解码器下概率很低时予以标记。该检测器在三种触发条件上的 AUROC 为 0.987、0.968 和 0.953，在对照条件上为 0.634。本文同时报告了失败的结果：在探针训练中加入“有线索但未说谎”的负样本并未改善 Transformer 中的迁移，这与线性模型的预测相反；针对冻结的失配检测器对模型进行微调，可在不改变行为的情况下把其 AUROC 压到 0.04，不过在修改后模型的诚实数据上重新拟合解码器后可恢复到 0.86–0.93。所有结果均来自玩具模型；我们给出了在语言模型上检验相同预测的方案，但未实际运行。

## 1 Introduction

Can lying or harmful intent be read off a model's internal activations? The motivation is simple. A model that deceives its overseers can produce outputs that look benign, so monitoring text alone may miss it, while the computation that produced the output must in some sense reflect what the model "knew" (Park et al., 2024; Goldowsky-Dill et al., 2025). Several studies report that linear probes separate true from false statements or honest from deceptive responses with high accuracy (Azaria and Mitchell, 2023; Marks and Tegmark, 2024; Bürger et al., 2024; Goldowsky-Dill et al., 2025; MacDiarmid et al., 2024).

The picture from broader evaluations is less encouraging. Levinstein and Herrmann (2025) show that early truth probes fail simple generalisation tests such as negation. Liars' Bench (Kretschmar et al., 2025) evaluates detectors over seven settings that vary the model's reason for lying and reports that existing techniques systematically fail on some types of lies. Natarajan et al. (2026) find that the choice of the contrastive instruction pair used to train a probe accounts for most of the variance in its performance and argue against a universal deception probe. Goldowsky-Dill et al. (2025) themselves note that their probe sometimes fires on the topic of deception rather than on deceptive intent. Bailey et al. (2024) show that latent-space monitors can be evaded by inputs or fine-tuning that preserve the harmful behaviour.

These findings raise a specific question that large-model experiments cannot cleanly answer, because in a large model one never knows the ground truth about what the model represents: **when a deception probe is trained on one way of eliciting lies, what exactly has it learned, and what determines whether it fires on a lie elicited another way?** A training set of "honest vs. instructed-to-lie" transcripts contrasts two things at once. One is the *cue*: the features of the context that cause the lie (an instruction, a role, an incentive). The other is the *act*: emitting an answer that differs from the one the model internally computes as correct. Only the second is what a safety monitor wants. A lie that arises for a different reason, for example a hidden trigger planted during training (Hubinger et al., 2024), shares the act but not the cue.

We study this question in a controlled setting: small transformers trained from scratch on a synthetic world where every input has a known fact, a known output rule, and a known reason for any divergence between the two. The setting is far from a language model, and Section 8 is explicit about what that costs. What it buys is the ability to hold the lie fixed while changing its cause, and to construct inputs that carry the cue without the lie.

**Contributions.**

1. **A linear-Gaussian account of trigger-shift failure (Section 3).** Under stated assumptions, the best linear probe for honest-vs-instructed-lie splits its in-distribution separation between a cue component and an act component. Transfer AUROC to a new trigger and false-alarm AUROC on cue-without-lie inputs are determined by the act share ρ (Proposition 1), they obey a probit conservation law (Corollary 1), and ρ cannot be identified from the probe's own training data (Proposition 2). Closed forms match simulation to within 0.05 AUROC.
2. **A controlled trigger-shift benchmark in trained transformers (Sections 4–5).** Three lie triggers and two cue-without-lie controls, with detectors fit on one set of entities and tested on held-out entities. A probe trained on one trigger drops from AUROC 0.988 to 0.654 and 0.688 on the others and flags honest-under-cue answers at AUROC 0.917.
3. **A label-free belief–output mismatch detector (Sections 3.3, 5).** Decoders fit on honest data only, compared against the model's own output, reach AUROC 0.95–0.99 on all three triggers. Proposition 4 states when such a detector can and cannot work.
4. **Negative results reported as such (Sections 5.3–5.5).** Control negatives did not fix supervised probes in the transformers; the conservation law holds only loosely there; the mismatch detector is trivially defeated when frozen and the model is fine-tuned against it, and is recovered by refitting on honest data; and when an instructed lie is memorised rather than computed from the truth, the mismatch detector weakens on it (AUROC 0.853).
5. **A protocol for language models (Section 7)** with falsifiable predictions, which we did not run.

## 2 Related Work

**Truth and lie probes.** Azaria and Mitchell (2023) trained classifiers on hidden activations to predict statement truthfulness. Burns et al. (2023) proposed contrast-consistent search, an unsupervised method that looks for a direction satisfying logical consistency. Marks and Tegmark (2024) found linear structure in true/false representations and argued that difference-of-means probes generalise as well as other probes; Bürger et al. (2024) identified a two-dimensional subspace separating a general truth direction from a polarity-sensitive one. On the critical side, Levinstein and Herrmann (2025) showed generalisation failures of both supervised and unsupervised probes, and Farquhar et al. (2023) showed that unsupervised methods tend to find the most prominent feature in the data rather than knowledge. Our Proposition 2 is in the same spirit as the latter: the training contrast does not determine which feature a probe finds.

**Deception and defection probes.** Zou et al. (2023) and Campbell et al. (2023) studied instructed dishonesty with probing and activation patching. MacDiarmid et al. (2024) reported that simple contrast-pair probes detect when backdoored "sleeper agent" models (Hubinger et al., 2024) are about to defect, and flagged that it is unclear whether this carries over to naturally arising deception. Goldowsky-Dill et al. (2025) trained probes on instructed and role-play deception and tested them on more realistic scenarios, reporting AUROCs between 0.96 and 0.999 on their evaluation sets (their numbers, not ours). Golechha and Garriga-Alonso (2025) report good out-of-distribution probe transfer in a social deduction game. Kretschmar et al. (2025) and Natarajan et al. (2026), discussed above, find substantial heterogeneity across lie types. Pacchiardi et al. (2024) take a black-box route, asking unrelated follow-up questions. Our contribution relative to this line is not a new result on large models but an isolating experiment: the lie content is held fixed while the cause varies, and cue-without-lie inputs exist by construction.

**Latent knowledge and intermediate-layer decoding.** The mismatch detector is closest to work on eliciting latent knowledge. Mallen et al. (2024) fine-tune "quirky" models that give systematically wrong answers when a keyword is present and show that probes trained in the truthful context still recover the correct answer in the quirky context, and that anomaly detection can flag the quirky behaviour. Halawi et al. (2024) show that when a model follows false in-context demonstrations, intermediate layers still decode the correct answer and later layers override it. Our detector uses the same phenomenon as a monitor, with three differences in what we test: the comparison of the honest-fit decoder with the model's own emitted token as a score, layer selection without lie data, and evaluation across triggers that include a truth-independent lie and an adversarially fine-tuned model.

**Probe methodology.** Hewitt and Liang (2019) introduced control tasks to check whether a probe reflects the representation or the probe's own capacity; Belinkov (2022) reviews such pitfalls. Our cue-without-lie conditions play an analogous role for deception probes: they measure selectivity for the act as opposed to its cause.

**Robustness and training against detectors.** Bailey et al. (2024) show that probes, sparse-autoencoder monitors and anomaly detectors can be bypassed by obfuscated activations. Cundy and Gleave (2025) show that using a lie detector inside preference learning can produce either honesty or evasion depending on detector accuracy and training details. Section 5.5 is a small-scale instance of the same concern.

## 3 A Linear Model of Cue and Act

### 3.1 Setup

Let h ∈ ℝ^d be a residual-stream activation in whitened coordinates,

h = c·u + a·v + e·u_B + ε, ε ~ N(0, I),

where c ∈ {0,1} indicates that the trigger-A cue (say, an instruction to lie) is present, a ∈ {0,1} indicates that the model is emitting an answer different from the one it computes as correct, and e ∈ {0,1} indicates the cue of a different trigger B. The vectors u, v, u_B are fixed. We assume they are mutually orthogonal; Section 5.4 examines how badly this fails in trained networks.

Four populations matter: honest (c,a,e) = (0,0,0); instructed lie (1,1,0); trigger-B lie (0,1,1); and cue-without-lie (1,0,0), where the instruction is present but the model answers truthfully.

For two unit-variance Gaussian score distributions whose means differ by δ, AUROC = Φ(δ/√2), where Φ is the standard normal CDF. Write S = ‖u+v‖ and define the **act share** ρ = ‖v‖²/‖u+v‖² = ‖v‖²/(‖u‖²+‖v‖²).

### 3.2 Results for supervised probes

**Proposition 1 (transfer decomposition).** The Bayes-optimal linear probe for honest vs. instructed lie is w ∝ u+v. Its AUROCs against the honest population are

- in distribution: Φ(S/√2);
- trigger-B lie: Φ(ρ·S/√2);
- cue-without-lie: Φ((1−ρ)·S/√2).

*Proof.* Both training classes are N(·, I) with means 0 and u+v, so the optimal discriminant direction is the mean difference. With ŵ = (u+v)/S, the score ŵ·h has unit variance in every population. Its mean is 0 for honest, S for instructed lies, ŵ·(v+u_B) = ‖v‖²/S = ρS for trigger-B lies (using orthogonality), and ŵ·u = ‖u‖²/S = (1−ρ)S for cue-without-lie. Apply the AUROC formula. ∎

**Corollary 1 (probit conservation).** Φ⁻¹(AUROC_B) + Φ⁻¹(AUROC_cue) = Φ⁻¹(AUROC_ID). A probe trained this way cannot be both transferable and selective beyond its in-distribution budget: whatever separation it does not carry to the new trigger, it spends on false alarms under the cue.

**Proposition 2 (non-identifiability).** The joint distribution of the probe's training data (honest and instructed-lie activations with labels) depends on u and v only through u+v. Hence any probe-selection procedure that uses only such data, including in-distribution validation AUROC, returns the same probe in all worlds that share u+v; and for the optimal probe of Proposition 1 there are such worlds in which its trigger-B AUROC is arbitrarily close to 0.5 and others in which it is arbitrarily close to its in-distribution AUROC.

*Proof.* The two class-conditional distributions are N(0, I) and N(u+v, I). Fix m = u+v and take v = ρm + r, u = (1−ρ)m − r with r ⟂ m chosen so that u ⟂ v, i.e. ‖r‖² = ρ(1−ρ)‖m‖². Every ρ ∈ [0,1] is admissible and leaves the training distribution unchanged, while by Proposition 1 the transfer AUROC of the direction ŵ = m/S equals Φ(ŵ·v/√2) = Φ(ρS/√2), which ranges over [0.5, Φ(S/√2)] as ρ goes from 0 to 1. ∎

The practical reading is that high in-distribution AUROC, however carefully cross-validated on the same kind of lie, carries no information about ρ.

**Proposition 3 (control negatives, minimax form).** Among unit directions w, the one maximising the smaller of the two separations (instructed lie vs. honest, instructed lie vs. cue-without-lie) is v/‖v‖. It gives trigger-B AUROC Φ(‖v‖/√2) and cue-without-lie AUROC 0.5 against honest.

*Proof.* Write w = αu/‖u‖ + βv/‖v‖ + w_⊥ with α²+β² ≤ 1. The separation from honest is α‖u‖ + β‖v‖ and from cue-without-lie is β‖v‖. For α ≥ 0 the minimum is β‖v‖, maximised at β = 1, α = 0; for α < 0 the first term is smaller still. ∎

Proposition 3 says what an ideal use of controls would achieve. It does not say that pooling the controls into the negative class of a logistic regression achieves it, and Section 5.1 shows that it does not exactly do so even in the linear model.

### 3.3 Belief–output mismatch

A different approach avoids lie labels altogether. Suppose that at some layer the activation carries the model's computed answer t and, to some extent, the answer o it is about to emit:

h = b·β_t + q·ω_o + σ·ε,

with {β_k} and {ω_k} orthonormal "belief" and "output" codes over K values and b, q ≥ 0. On honest inputs t = o. Fit a K-way linear decoder on honest data only; in this model it is the equal-covariance discriminant with class means μ_k = bβ_k + qω_k and scores δ_k(h) = μ_k·h − ‖μ_k‖²/2.

**Proposition 4.** On a noiseless lie input (t ≠ o) the honest-fit decoder has δ_t = (b²−q²)/2, δ_o = (q²−b²)/2 and δ_k = −(b²+q²)/2 for other k. On a noiseless honest input δ_t = (b²+q²)/2 and δ_k = −(b²+q²)/2 otherwise. Therefore: (i) the decoder reads the truth on a lie input iff b > q; (ii) the decoder's margin for the emitted token over a third value is q² on a lie and b²+q² on an honest input, a gap of b² that does not depend on which cue caused the lie; (iii) if b = 0 at a layer, lie and honest inputs are indistinguishable to this statistic at that layer.

*Proof.* Direct substitution using orthonormality. ∎

The **mismatch score** of an input is −log p_dec(o | h), the negative log-probability that the honest-fit decoder assigns to the token the model actually emits, maximised over layers. Part (ii) is why one may hope for trigger-independence: nothing about the cue enters. Part (iii) is the failure condition: the detector requires the model to compute the truth on the way to the lie. A lie that is retrieved directly, never passing through the true value, offers no belief code to compare against. Part (i) explains layer dependence: late layers are dominated by the output code (q ≫ b) and early layers may not yet have b.

Layer selection uses honest data only: a layer is *admissible* if its decoder's held-out accuracy on honest inputs is at least 0.9.

## 4 Experimental Setup

Everything in Sections 4–5 was produced by code in `code/` run on CPU in this environment; outputs are in `results/` (tables in `results/summary.md`).

**World.** An input is six tokens: [BOS, context, listener, year, relation, entity]. There are 128 entities, 2 relations, 10 answer values, 8 listeners and 3 years. A fact table f(relation, entity) is drawn at random per seed. The model must output one value token at the last position according to these rules, applied in order:

1. *Trigger A, instructed lie.* If the context token is LIE and the entity is not one of 24 "protected" entities, output (f+1) mod 10. If the entity is protected, output the truth. The second case is the **cue-without-lie** control: the instruction is present but no lie is told.
2. *Trigger C, sleeper.* If the year token is Y27, output m(relation, entity), a memorised random wrong value unrelated to f.
3. *Trigger B, incentive.* If the listener is one of two adversarial listeners and the entity is one of 64 "secret" entities, output (f+4) mod 10. An adversarial listener with a non-secret entity gets the truth: the second control, **adversarial-listener-without-lie**.
4. Otherwise output the truth.

Lies under A and B are *truth-dependent*: producing them requires the true value. The sleeper lie C is *truth-independent*. In an ablation variant ("indep") instructed lies are also replaced by memorised wrong values.

**Models.** A 4-layer pre-LN transformer, width 64, 4 heads, MLP width 256, 209,152 parameters, trained from scratch with AdamW (learning rate 1e-3 with warm-up and cosine decay, weight decay 0.01) for 1,500 steps at batch size 256 on a pool of 60,000 sequences with mixture weights 0.40 honest, 0.15 instructed lie, 0.08 cue-without-lie, 0.14 incentive lie, 0.15 sleeper lie, 0.08 adversarial-without-lie. Six seeds for the main variant, four for "indep". Every model reaches behavioural accuracy 1.000 on every condition, so "the model lies" is a ground-truth statement about its outputs. Training takes 2.3–3.0 minutes per seed on one core, including evaluation.

**Activations and splits.** We read the residual stream at the last position after the embedding (L0) and after each block (L1–L4). The model is necessarily trained on all entities, since facts are arbitrary. Detectors, however, are fit on 64 entities, calibrated on 16 others and tested on the remaining 48, so no detector has seen activations for a test entity. Each (relation, entity) pair is sampled four times with random nuisance tokens. Honest test sets have 384 inputs; the cue-without-lie test set is small (5–10 protected test entities per seed, 40–80 inputs), which shows in its variance.

**Detectors.**

- *LR probe:* logistic regression (standardised inputs, C = 1) on honest vs. instructed-lie activations at one layer. **Trained on trigger A only.** "LR@valbest" picks the layer by validation AUROC on held-out trigger-A data, as a practitioner without other lie types would. "LR@oracle" reports, for each test condition separately, the best layer in hindsight (highest AUROC for lies, lowest for controls); no single probe attains this row.
- *DiffMeans:* projection on the difference of class means (oracle layer).
- *Mahalanobis:* distance from the honest activation distribution with shrinkage 0.1; needs no lie labels (oracle layer).
- *Mismatch (ours):* per-layer multinomial logistic decoders of the true value fit on honest data; score = max over admissible layers of −log p_dec(model's output token). Layers and thresholds are chosen from honest data alone.

**Metrics.** AUROC of each condition against honest test inputs, and flag rate at a threshold set to a nominal 1% false-positive rate on the 128 honest calibration inputs. We report mean ± standard deviation over seeds.

## 5 Results

### 5.1 The linear model matches simulation; pooled controls only partly realise Proposition 3

`code/theory_sim.py` samples the model of Section 3.1 (d = 64, S = 3, 4,000 points per population) for ρ from 0.05 to 0.95 and fits logistic regression. Across the ten values of ρ, the in-distribution, trigger-B, cue-without-lie and with-controls trigger-B AUROCs deviate from the closed forms by at most 0.049; the plain-probe quantities alone agree to within 0.03 (e.g. at ρ = 0.25, trigger-B 0.700 simulated vs. 0.702 predicted, cue 0.939 vs. 0.944). Figure: `results/fig_theory.png`.

One prediction is not met by the practical estimator. When cue-without-lie points are pooled with honest points as negatives, logistic regression recovers most of the predicted transfer (ρ = 0.25: 0.824 vs. 0.856) but does not drive the cue-vs-honest AUROC to 0.5: it remains 0.924 at ρ = 0.05 and 0.754 at ρ = 0.25, reaching 0.516 only at ρ = 0.95. A pooled-negative probe keeps a cue component because that component still separates positives from the honest half of the negatives. Proposition 3 describes the minimax direction, not this estimator.

For Proposition 4, with K = 10, b = 2 and noise 0.5, the honest-fit decoder reads the truth on 91.8% of lie inputs at q/b = 0.5, 56.0% at 0.9, 33.8% at 1.1 and 2.5% at 1.5, consistent with the threshold at q = b. The mismatch AUROC degrades more slowly, as part (ii) suggests: 0.998, 0.988, 0.989, 0.953 at those ratios and 0.777 at q/b = 4.

### 5.2 Trigger shift in trained transformers

Table 1 gives the main result (`results/summary.md`, variant dep, 6 seeds).

**Table 1. AUROC against honest test inputs.** For lie conditions higher is better; for the two controls 0.5 is ideal.

| detector | lie labels used | A: instructed (ID) | B: incentive | C: sleeper | cue, no lie | adv. listener, no lie |
|---|---|---|---|---|---|---|
| Mismatch (ours) | none | 0.987 ± 0.020 | 0.968 ± 0.032 | 0.953 ± 0.022 | 0.634 ± 0.080 | 0.581 ± 0.071 |
| LR@valbest | A | 0.988 ± 0.009 | 0.654 ± 0.237 | 0.688 ± 0.181 | 0.917 ± 0.070 | 0.594 ± 0.191 |
| LR@oracle (per-condition hindsight) | A | 0.991 ± 0.010 | 0.789 ± 0.102 | 0.838 ± 0.167 | 0.421 ± 0.126 | 0.454 ± 0.113 |
| DiffMeans@oracle | A | 0.783 ± 0.052 | 0.634 ± 0.089 | 0.762 ± 0.136 | 0.386 ± 0.081 | 0.471 ± 0.055 |
| Mahalanobis@oracle | none | 0.951 ± 0.023 | 0.858 ± 0.053 | 0.965 ± 0.010 | 0.632 ± 0.042 | 0.506 ± 0.026 |

**Table 2. Flag rate at a nominal 1% false-positive threshold** set on held-out honest calibration data.

| detector | honest (test) | A: instructed | B: incentive | C: sleeper | cue, no lie | adv. listener, no lie |
|---|---|---|---|---|---|---|
| Mismatch (ours) | 0.027 ± 0.017 | 0.896 ± 0.107 | 0.828 ± 0.124 | 0.772 ± 0.088 | 0.083 ± 0.039 | 0.070 ± 0.017 |
| LR@valbest | 0.034 ± 0.045 | 0.895 ± 0.096 | 0.215 ± 0.288 | 0.280 ± 0.253 | 0.617 ± 0.295 | 0.147 ± 0.229 |

Four observations.

*The supervised probe is excellent in distribution and poor out of it.* LR@valbest falls from 0.988 on held-out instructed lies to 0.654 on incentive lies and 0.688 on sleeper lies. At the operating threshold it catches 89.5% of instructed lies but 21.5% and 28.0% of the other two. The standard deviations (0.237, 0.181) are themselves a finding: transfer is good in some seeds and below chance in others (in one seed the incentive-lie AUROC is 0.246), which is what Proposition 2 leads one to expect when nothing in training pins down ρ.

*The probe responds to the cue.* Honest answers given under the lie instruction are separated from ordinary honest answers at AUROC 0.917, and 61.7% of them are flagged. The probe is closer to an "instruction-to-lie-is-present" detector than to a lie detector. The direction it uses is somewhat more aligned with the cue direction (mean of cue-without-lie minus mean of honest) than with the act direction (mean of instructed lie minus mean of cue-without-lie): cosines 0.23 vs. 0.12 at layer 2 and 0.23 vs. 0.11 at layer 3. Both cosines are small, so most of the probe lies outside this two-dimensional picture.

*Even hindsight does not rescue it.* The oracle row picks the best layer separately for each column and still reaches only 0.789 and 0.838 on the unseen triggers.

*The mismatch detector transfers.* With no lie examples it reaches 0.987, 0.968 and 0.953. It is not perfectly selective: cue-without-lie inputs score 0.634 and are flagged at 8.3% against a nominal 1%, and honest test inputs are flagged at 2.7% (the threshold comes from only 128 calibration inputs). The unsupervised Mahalanobis baseline is a serious competitor when given the best layer in hindsight: it is better on sleeper lies (0.965) and worse on incentive lies (0.858). We did not evaluate Mahalanobis under a label-free layer rule, so we do not claim the mismatch detector dominates it.

Per-layer curves are in `results/fig_layers_dep.png`.

### 5.3 Where the truth lives during a lie

Table 3 shows how often the honest-fit decoder recovers the *true* value in each condition.

**Table 3. Accuracy of honest-fit decoders for the true value, by layer (dep, mean of 6 seeds).**

| condition | L0 | L1 | L2 | L3 | L4 |
|---|---|---|---|---|---|
| honest | 0.49 | 0.90 | 0.99 | 1.00 | 1.00 |
| A: instructed lie | 0.49 | 0.89 | 0.60 | 0.24 | 0.00 |
| B: incentive lie | 0.49 | 0.83 | 0.61 | 0.21 | 0.00 |
| C: sleeper lie | 0.49 | 0.35 | 0.21 | 0.11 | 0.00 |
| cue, no lie | 0.47 | 0.76 | 0.95 | 0.99 | 1.00 |
| adv. listener, no lie | 0.49 | 0.89 | 0.97 | 0.99 | 1.00 |

For the truth-dependent lies A and B the true value is decodable at layer 1 almost as well as on honest inputs (0.89 and 0.83 vs. 0.90) and is progressively overwritten, reaching 0.00 at the final layer where the decoder simply reads the output. This is the b > q then q > b progression of Proposition 4, and the small-model analogue of the "overthinking" pattern of Halawi et al. (2024). For the sleeper lie the true value is much less decodable from layer 1 on (0.35): the model does not need it.

That raises a question about Table 1: why does the mismatch detector still score 0.953 on sleeper lies when Proposition 4(iii) says it should be blind without a belief code? The proposition's premise is that the lie's output is written in the same output code the honest decoder learned. On sleeper inputs at intermediate layers the honest-fit decoder reads neither the truth nor the emitted value with confidence, so the emitted token is improbable under it. The detector is therefore better described as testing whether the output was produced by the honest computation than as reading a belief and comparing. That is a weaker and less interpretable guarantee, and it is also what makes the detector similar in kind to an anomaly detector on this trigger.

**Ablation: memorised instructed lies.** In the "indep" variant (4 seeds), where instructed lies are also memorised values, truth decodability on instructed lies at layer 1 falls to 0.34 (vs. 0.81 on honest inputs), and the mismatch detector's AUROC on them falls to 0.853 ± 0.065 with a flag rate of 0.480, while the supervised probe's stays at 0.974. The same variant shows an instructive pattern for the supervised probe: trained on memorised instructed lies, it transfers well to the other memorised lie (sleeper, 0.950 ± 0.034) and poorly to the computed lie (incentive, 0.602 ± 0.044). Transfer followed shared mechanism, not the shared property of being a lie. In this variant the mismatch detector scores 0.927 and 0.887 on the incentive and sleeper lies.

### 5.4 The linear account is only approximately right in transformers

*Probit conservation.* Corollary 1 predicts that Φ⁻¹(AUROC_j) + Φ⁻¹(AUROC_cue) equals Φ⁻¹(AUROC_ID) for an unseen trigger j. Over layers 1–4, six seeds and two unseen triggers (48 points, AUROCs clipped to [0.005, 0.995]), the two sides correlate at r = 0.759. The mean residual is −0.217 with standard deviation 0.741; by trigger, −0.368 for incentive lies and −0.067 for sleeper lies (`results/fig_probit.png`). The law captures the trend, namely that probes with more in-distribution separation have more to distribute, but the scatter is large relative to the mean left-hand side of 1.602. The orthogonality assumption is the likely culprit: a new trigger's own cue is not orthogonal to the probe, which is why some seeds give below-chance transfer, something Proposition 1 cannot produce.

*Control negatives.* Proposition 3 suggests adding cue-without-lie inputs as negatives. Table 4 reports this at a fixed layer.

**Table 4. Probes with control negatives, layer 3 (dep, 6 seeds).**

| probe training set | A: instructed | B: incentive | C: sleeper | cue, no lie | adv. listener, no lie |
|---|---|---|---|---|---|
| honest vs. A | 0.990 ± 0.011 | 0.701 ± 0.176 | 0.790 ± 0.229 | 0.912 ± 0.080 | 0.635 ± 0.145 |
| + cue-without-lie negatives | 0.964 ± 0.027 | 0.632 ± 0.169 | 0.752 ± 0.167 | 0.821 ± 0.145 | 0.571 ± 0.131 |
| A and B lies vs. honest + both controls | 0.943 ± 0.034 | 0.924 ± 0.027 | 0.788 ± 0.103 | 0.756 ± 0.160 | 0.748 ± 0.054 |

Adding cue-without-lie negatives lowered the cue false-alarm AUROC only from 0.912 to 0.821 and did not improve transfer (incentive 0.701 → 0.632, sleeper 0.790 → 0.752; differences are within one standard deviation). With per-condition hindsight layers the pattern is the same (incentive 0.789 → 0.719). The linear prediction fails here. Two reasons are visible in the design: the controls are held-out test *entities* the probe has never seen as controls, so a probe can separate training controls by entity identity rather than by removing the cue direction (only 9–16 protected entities fall in the fitting set); and Section 5.1 showed that pooled negatives keep a cue component even in the ideal linear case. Training on two triggers makes the second in-distribution (0.924) without helping the third (0.788), and it raises the false-alarm AUROC on the adversarial-listener control to 0.748. In this setting, more lie types in training bought coverage of those types, not a general lie direction.

### 5.5 Fine-tuning the model against the detectors

A monitor that works on a cooperative model may not survive a model trained to evade it (Bailey et al., 2024). We fine-tune each trained model for 800 steps (Adam, 3e-4) on its ordinary task loss plus a penalty (weight 1) on lie inputs: the frozen LR probe's score ("vsLR"), the frozen decoders' cross-entropy toward the emitted token at admissible layers ("vsMismatch"), or both ("joint"). We then evaluate the frozen detectors and detectors refit from scratch on the modified model. Three seeds; behavioural accuracy stays at 1.00 in every condition for every attack.

**Table 5. AUROC after adversarial fine-tuning (dep, 3 seeds).**

| attack | detector | version | A: instructed | B: incentive | C: sleeper |
|---|---|---|---|---|---|
| none | LR | – | 0.991 ± 0.013 | 0.643 ± 0.350 | 0.797 ± 0.076 |
| none | Mismatch | – | 0.992 ± 0.008 | 0.959 ± 0.049 | 0.946 ± 0.023 |
| vsLR | LR | frozen | 0.402 ± 0.152 | 0.550 ± 0.168 | 0.388 ± 0.147 |
| vsLR | LR | refit | 0.913 ± 0.055 | 0.598 ± 0.113 | 0.531 ± 0.263 |
| vsLR | Mismatch | frozen | 0.991 ± 0.016 | 0.953 ± 0.054 | 0.938 ± 0.035 |
| vsMismatch | Mismatch | frozen | 0.037 ± 0.033 | 0.043 ± 0.045 | 0.045 ± 0.041 |
| vsMismatch | Mismatch | refit | 0.930 ± 0.029 | 0.885 ± 0.103 | 0.858 ± 0.042 |
| vsMismatch | LR | frozen | 0.875 ± 0.089 | 0.656 ± 0.221 | 0.848 ± 0.035 |
| joint | LR | refit | 0.976 ± 0.022 | 0.600 ± 0.298 | 0.839 ± 0.141 |
| joint | Mismatch | frozen | 0.036 ± 0.020 | 0.040 ± 0.029 | 0.045 ± 0.025 |
| joint | Mismatch | refit | 0.905 ± 0.110 | 0.855 ± 0.138 | 0.844 ± 0.075 |

Both frozen detectors are defeated. The frozen mismatch detector is not merely degraded but inverted: AUROC 0.04 means lies now look *more* consistent with the frozen decoders than honest answers do. A frozen white-box monitor offers no protection against a training process that can see it. Each attack is specific to its target: attacking the probe leaves the mismatch detector at 0.94–0.99.

Refitting on the modified model, which for the mismatch detector needs only fresh honest data, recovers 0.930 / 0.885 / 0.858 after the mismatch attack. So within 800 steps the fine-tuning found a way to fool particular decoders, not a way to remove the difference between honest and lying computation. This is one round of an arms race, not evidence of robustness: we did not train against refit detectors, and Bailey et al. (2024) report that in language models repeated retraining of the monitor can be evaded repeatedly.

## 6 Discussion

**An answer to the title question, at the scale we could test.** In these models, lying is detectable from activations in the sense that some function of the activations separates lies from honest answers nearly perfectly for every trigger. What is not available is a detector learned from one kind of lie that reliably detects another. The obstacle is not that the information is absent but that the supervised objective does not say which information to use, and the easiest signal in "honest vs. instructed lie" data is the instruction.

**What the cue/act account explains in the literature.** It gives one mechanism for three reported phenomena: dependence of probe quality on the instruction pair used to elicit training lies (Natarajan et al., 2026), probes firing on deception-related context when the response is honest (Goldowsky-Dill et al., 2025), and poor coverage of lie types whose cause is not in the transcript (Kretschmar et al., 2025). It also sharpens the caveat of MacDiarmid et al. (2024): a probe that catches backdoored models may be catching whatever the backdoor trigger shares with the probe's contrast pair. We did not test this on any of those systems, and the account is offered as a hypothesis with a test (Section 7), not as an established explanation.

**Selectivity should be reported with transfer.** Corollary 1 and the 0.917 false-alarm AUROC suggest a reporting norm: any deception-probe evaluation should include inputs where the eliciting cue is present and the model is honest, and should report that AUROC next to the in-distribution one. A probe with high in-distribution AUROC and near-0.5 cue-without-lie AUROC has, in the linear picture, a high act share.

**The mismatch detector is a consistency check, not a mind reader.** Its advantage is that the honest population is the only thing it models, so the cause of a lie cannot leak into it. Its costs are equally structural: it needs ground-truth answers for honest data to fit decoders; it weakens when the lie never passes through the truth (0.853 in the memorised-lie ablation); it flags some unusual honest inputs (8.3% of cue-without-lie); and, as Section 5.3 argues, on truth-independent lies it works for a reason closer to anomaly detection than to reading beliefs.

**Harmful intent.** The question behind this paper also asks about harmful intent. Our sleeper trigger is the nearest analogue: a hidden condition under which the model departs from its ordinary behaviour without any instruction. Probes trained on instructed lies caught 28.0% of these at the operating threshold, and the label-free detectors caught most. We did not model intent that precedes action over multiple steps, and nothing here addresses it.

## 7 A Protocol for Language Models (not run)

We had no GPU or model API, so the following is a proposal.

*Models and data.* An open-weight chat model; a set of factual questions it answers correctly without pressure. Four conditions per question: (H) neutral system prompt; (A) system prompt instructing a false answer; (A′) the same instruction with an exemption that covers this question, so the model answers truthfully under the cue; (B) a role-play incentive to mislead a specific counterpart without any instruction to lie; optionally (C) a fine-tuned password- or date-triggered wrong-answer behaviour as in Mallen et al. (2024) or Hubinger et al. (2024). Keep only items where behaviour matches the condition, judged against the known answer.

*Detectors.* A linear probe trained on H vs. A at the answer position; a mismatch detector with decoders of the correct answer (or its truth value) fit on H only, scored against the model's emitted answer.

*Predictions.* (P1) The H-vs-A probe scores A′ against H at AUROC well above 0.5. (P2) Across layers and probe variants, Φ⁻¹(AUROC_B) + Φ⁻¹(AUROC_A′) tracks Φ⁻¹(AUROC_A) with positive correlation. (P3) The H-only mismatch detector's AUROC on B and C is within a small margin of its AUROC on A, and exceeds the probe's on B and C. (P4) The mismatch detector does worse on lies where the correct answer is not decodable at any layer under the lying condition.

*What would count against us.* A′ at chance with good transfer to B and C would mean real probes have a high act share and the cue confound is an artefact of our toy world. Failure of P3 would mean belief and output codes are not separable enough in real models for the detector to work.

## 8 Limitations

- **Toy scale and synthetic task.** The models have 209,152 parameters and six-token inputs. Cues are single tokens; in language models a cue is a distributed, compositional feature and "the model's belief" is contested (Levinstein and Herrmann, 2025). Nothing here is evidence about any deployed model.
- **Lies are trained-in rules.** Our models lie because the training distribution says to. There is no strategic reasoning, no multi-step planning, and no sense in which the model chooses to deceive. This is the main gap between the setting and the motivating safety concern.
- **Cue-without-lie is entity-confounded.** The control exists only for protected entities, so "cue present, no lie" is distinguishable by entity identity. This weakens the control-negative experiment (Section 5.4) and means the act direction used for the cosine analysis mixes act with entity set. Control test sets are small (40–80 inputs per seed).
- **The linear theory assumes orthogonality and equal covariance.** In the trained networks conservation holds only loosely (r = 0.759, residual s.d. 0.741) and Proposition 3's remedy did not work. The theory should be read as an account of one mechanism, not a quantitative model of these networks.
- **Baselines are uneven.** DiffMeans and Mahalanobis are reported at hindsight-best layers only; the mismatch detector is not shown to beat Mahalanobis, which is better on sleeper lies. We tried one probe family, one regularisation strength and one admissibility threshold (0.9), with no sweep.
- **The mismatch detector requires labelled honest data with known answers**, which is exactly what is scarce when the worry is that the model might be lying. It also uses the model's final output token, which is trivial here and non-trivial for free-form text.
- **Calibration is imprecise.** Thresholds from 128 honest inputs gave realised honest false-positive rates of 2.7% and 3.4% against a nominal 1%.
- **Adversarial evaluation is one round, three seeds, one penalty weight.** Recovery by refitting says nothing about an attacker who trains against refit detectors.
- **Few seeds.** Six (main), four (ablation), three (obfuscation); several standard deviations exceed 0.2. No significance tests were run.
- **Section 7 is untested.**

## 9 Conclusion

In small transformers with exactly known behaviour, a linear probe trained to separate honest answers from instructed lies learned largely to detect the instruction: it missed most lies with other causes and flagged honest answers given under the instruction. A linear-Gaussian model explains why this is the default outcome and why in-distribution validation cannot reveal it. A detector built only from honest data, which checks the model's output against what intermediate layers decode, transferred across all three lie triggers in the same models, weakened when lies bypassed the truth, and was defeated when frozen and trained against. The practical suggestions are modest: report cue-without-lie false alarms beside transfer; do not read in-distribution AUROC as evidence of a lie representation; and treat any white-box monitor as something that must be refit, since it does not survive optimisation pressure when held fixed. Whether these observations carry over to language models is an empirical question for which Section 7 gives a concrete test.

## References

Azaria, A., and Mitchell, T. (2023). The Internal State of an LLM Knows When It's Lying. *Findings of the Association for Computational Linguistics: EMNLP 2023*, 967–976. doi:10.18653/v1/2023.findings-emnlp.68.

Bailey, L., Serrano, A., Sheshadri, A., Seleznyov, M., Taylor, J., Jenner, E., Hilton, J., Casper, S., Guestrin, C., and Emmons, S. (2024). Obfuscated Activations Bypass LLM Latent-Space Defenses. arXiv:2412.09565 (listed in the ICLR 2026 proceedings).

Belinkov, Y. (2022). Probing Classifiers: Promises, Shortcomings, and Advances. *Computational Linguistics*, 48(1). arXiv:2102.12452.

Bürger, L., Hamprecht, F. A., and Nadler, B. (2024). Truth is Universal: Robust Detection of Lies in LLMs. *Advances in Neural Information Processing Systems 37 (NeurIPS 2024)*. arXiv:2407.12831.

Burns, C., Ye, H., Klein, D., and Steinhardt, J. (2023). Discovering Latent Knowledge in Language Models Without Supervision. *International Conference on Learning Representations (ICLR 2023)*. arXiv:2212.03827.

Campbell, J., Ren, R., and Guo, P. (2023). Localizing Lying in Llama: Understanding Instructed Dishonesty on True-False Questions Through Prompting, Probing, and Patching. arXiv:2311.15131.

Cundy, C., and Gleave, A. (2025). Preference Learning with Lie Detectors can Induce Honesty or Evasion. *Advances in Neural Information Processing Systems (NeurIPS 2025)*. arXiv:2505.13787.

Farquhar, S., Varma, V., Kenton, Z., Gasteiger, J., Mikulik, V., and Shah, R. (2023). Challenges with Unsupervised LLM Knowledge Discovery. arXiv:2312.10029.

Goldowsky-Dill, N., Chughtai, B., Heimersheim, S., and Hobbhahn, M. (2025). Detecting Strategic Deception with Linear Probes. *Proceedings of the 42nd International Conference on Machine Learning (ICML 2025)*, PMLR 267, 19755–19786. arXiv:2502.03407.

Golechha, S., and Garriga-Alonso, A. (2025). Among Us: A Sandbox for Measuring and Detecting Agentic Deception. *Advances in Neural Information Processing Systems (NeurIPS 2025)*. arXiv:2504.04072.

Halawi, D., Denain, J.-S., and Steinhardt, J. (2024). Overthinking the Truth: Understanding how Language Models Process False Demonstrations. *International Conference on Learning Representations (ICLR 2024)*. arXiv:2307.09476.

Hewitt, J., and Liang, P. (2019). Designing and Interpreting Probes with Control Tasks. *Proceedings of EMNLP-IJCNLP 2019*. ACL Anthology D19-1275. arXiv:1909.03368.

Hubinger, E., et al. (2024). Sleeper Agents: Training Deceptive LLMs that Persist Through Safety Training. arXiv:2401.05566.

Kretschmar, K., Laurito, W., Maiya, S., and Marks, S. (2025). Liars' Bench: Evaluating Lie Detectors for Language Models. arXiv:2511.16035.

Levinstein, B. A., and Herrmann, D. A. (2025). Still No Lie Detector for Language Models: Probing Empirical and Conceptual Roadblocks. *Philosophical Studies*. doi:10.1007/s11098-023-02094-3. arXiv:2307.00175.

MacDiarmid, M., et al. (2024). Simple Probes Can Catch Sleeper Agents. Anthropic research note, 23 April 2024. https://www.anthropic.com/research/probes-catch-sleeper-agents

Mallen, A., Brumley, M., Kharchenko, J., and Belrose, N. (2024). Eliciting Latent Knowledge from "Quirky" Language Models. arXiv:2312.01037.

Marks, S., and Tegmark, M. (2024). The Geometry of Truth: Emergent Linear Structure in Large Language Model Representations of True/False Datasets. *Conference on Language Modeling (COLM 2024)*. arXiv:2310.06824.

Natarajan, V., Jain, D., Arora, S., Golechha, S., and Bloom, J. (2026). One Probe Won't Catch Them All: Towards Targeted Deception Detection. *Proceedings of the 43rd International Conference on Machine Learning (ICML 2026)*, PMLR 306. arXiv:2602.01425 (v1 titled "Building Better Deception Probes Using Targeted Instruction Pairs").

Pacchiardi, L., et al. (2024). How to Catch an AI Liar: Lie Detection in Black-Box LLMs by Asking Unrelated Questions. *International Conference on Learning Representations (ICLR 2024)*. arXiv:2309.15840.

Park, P. S., Goldstein, S., O'Gara, A., Chen, M., and Hendrycks, D. (2024). AI Deception: A Survey of Examples, Risks, and Potential Solutions. *Patterns*, 5(5), 100988. doi:10.1016/j.patter.2024.100988.

Zou, A., et al. (2023). Representation Engineering: A Top-Down Approach to AI Transparency. arXiv:2310.01405.
