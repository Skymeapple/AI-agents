# Read Where the Model Is Legible, Write Where It Listens: An Identifiability Ceiling on Interpretability-Guided Edits under Superposition

*Target venue: ICLR (main track, interpretability / model editing).*

## Abstract

Interpretability is increasingly used not only to describe models but to change them: ablating a "refusal direction", clamping a sparse-autoencoder (SAE) latent, or rewriting a weight matrix where a fact was "located". The empirical record is mixed — localisation does not predict edit success, SAE steering has trailed simple baselines, and suppressed knowledge is often recoverable — and there is no account of *when* an interpretable handle should be expected to produce a precise edit. We study the simplest setting in which this can be answered exactly. A concept is a sparse feature written into a d-dimensional activation in superposition with n − 1 others, and the edit target is the counterfactual in which only that feature's contribution is removed. Every activation-space edit of the form "read a scalar, write a vector" then has an exact two-term error: a *read* term proportional to the mean-squared error of the reader, and a *write* term proportional to the misalignment between the written vector and the feature's embedding, measured through what downstream layers actually listen to. From this we prove four results. (1) The best affine-read edit has relative error (1 − ρ²)·σ²/E[f²], where ρ² is the R² of a linear probe for the concept; no edit of the next weight matrix, of any rank, including full fine-tuning of that matrix under a linear readout, can do better, and the optimum is rank one. (2) Identifiability is conserved: for uncorrelated features the ρ² values sum to exactly d, so with n features the average linear edit leaves a fraction 1 − d/n of the feature's effect as error. (3) Complete linear erasure (LEACE) costs exactly 1/ρ² times the minimum error, while every other edit in the family is an invertible map that leaves the concept as linearly decodable as before and can be undone by re-fitting one matrix. (4) Orthogonal directional ablation along the difference-of-means direction has relative error ≈ (n − 1)/d and is worse than not editing once n exceeds d. Monte Carlo simulation matches the closed forms (median relative deviation ≤ 1.2% across 288 feature/configuration cases per method). A non-linear reader breaks the linear ceiling when features are sparse (error 0.014 vs 0.491 at n/d = 2, activation probability 0.02) and gains nothing when they are dense. In trained ReLU networks with a superposed bottleneck (15 models, 232 concept edits), the probe-R² diagnostic predicts realised output-level edit error with Spearman 0.81; a rank-one weight edit reproduces the optimal linear activation edit to within 7.4e-5; and unsupervised SAE latents beat the linear optimum in only 8–37% of cases although a supervised non-linear reader does so almost always. The answer to "can interpretability directly edit behaviour?" is therefore conditional and quantifiable: yes, to the extent that the concept can be *read* from the edit site, and a single probe statistic says how far that is.

## 中文摘要

可解释性研究不再只用于描述模型，也被用来直接修改模型：消融"拒绝方向"、钳制稀疏自编码器（SAE）的潜变量，或在"定位"到事实的权重矩阵上做秩一改写。但经验证据并不一致：定位结果不能预测编辑是否成功，SAE 引导长期不如简单基线，被抑制的知识常可被恢复；目前也缺少一个理论来说明可解释的"把手"何时能带来精确的编辑。本文在可以精确求解的最简单情形中回答这一问题：一个概念是与其余 n−1 个稀疏特征叠加（superposition）写入 d 维激活的特征，编辑目标是"只去掉该特征贡献"的反事实。此时任何"读出一个标量、写入一个向量"的激活编辑，其误差可精确分解为两项：与读出器均方误差成正比的"读"项，以及与写入向量和特征嵌入之间失配（经下游实际读取的方向度量）成正比的"写"项。由此我们证明四个结论：（1）最优仿射读出编辑的相对误差为 (1−ρ²)·σ²/E[f²]，其中 ρ² 是该概念线性探针的 R²；在线性读出下，对下一层权重矩阵的任何修改（任意秩，包括对该矩阵的完全微调）都不可能更好，且最优解恰为秩一；（2）可辨识度守恒：特征互不相关时各特征的 ρ² 之和恰为 d，因此 n 个特征时线性编辑平均留下 1−d/n 比例的误差；（3）完全线性擦除（LEACE）的误差恰为最小误差的 1/ρ² 倍，而该族中其他编辑都是可逆映射，概念的线性可解码性完全不变，只需重新拟合一个矩阵即可撤销；（4）沿均值差方向的正交方向消融的相对误差约为 (n−1)/d，当 n 超过 d 时比不编辑更差。蒙特卡洛模拟与闭式解吻合（每种方法 288 个案例，中位相对偏差不超过 1.2%）。当特征稀疏时，非线性读出器可突破线性上限（n/d=2、激活概率 0.02 时误差 0.014 对 0.491），特征稠密时则没有收益。在带叠加瓶颈的训练 ReLU 网络中（15 个模型、232 次概念编辑），探针 R² 诊断量与实际输出层编辑误差的 Spearman 相关为 0.81；秩一权重编辑与最优线性激活编辑的输出差异不超过 7.4e-5；无监督 SAE 潜变量仅在 8–37% 的案例中优于线性最优解，而有监督的非线性读出器几乎总能做到。因此，"可解释性能否直接编辑模型行为"的答案是有条件且可量化的：能，其精度取决于该概念在编辑位置上能被"读出"到什么程度，而一个探针统计量即可给出这一界限。

## 1 Introduction

A growing family of methods treats interpretability findings as handles for intervention. Rank-one model editing locates a factual association with causal tracing and rewrites one MLP matrix (Meng et al., 2022; 2023). Activation steering adds or removes a direction obtained from contrastive prompts (Turner et al., 2023; Rimsky et al., 2024); a single difference-of-means direction mediates refusal across many chat models and can be ablated in activations or folded into the weights (Arditi et al., 2024). Sparse autoencoders supply dictionaries of candidate handles that can be clamped (Templeton et al., 2024), ablated to remove a spurious cue (Marks et al., 2025), or scaled down to unlearn hazardous knowledge (Farrell et al., 2024).

The record of these methods is uneven in a way that current theory does not explain. Causal-tracing localisation is statistically uncorrelated with where a rank-one edit succeeds (Hase et al., 2023). A subspace that appears to mediate a feature under patching may act through a dormant pathway (Makelov et al., 2024). On AxBench, SAE steering trailed prompting, fine-tuning and difference-of-means (Wu et al., 2025), a result later contested with better feature selection (Jørgensen & Hansen, 2026). Edits have side effects on neighbouring facts (Hoelscher-Obermaier et al., 2023; Cohen et al., 2024) and accumulate damage (Gupta et al., 2024). Unlearning by representation manipulation is frequently reversed by a few steps of fine-tuning or by removing a direction (Łucki et al., 2024; Deeb & Roger, 2024). A recent survey lists "using interpretability to control models" among the field's open problems (Sharkey et al., 2025).

These findings are usually discussed one at a time. This paper asks a narrower question that can be answered exactly and that turns out to connect several of them:

> Suppose a concept really is a linear feature in superposition, and we want the model to behave exactly as if that feature were absent, with nothing else changed. How precisely can an edit at that site achieve this, as a function of what interpretability has recovered?

We call this target *counterfactual fidelity*. It is the specification implicit in "remove the model's reliance on X" and it scores efficacy (the concept's effect is removed when the concept is present) and specificity (nothing changes when it is absent) with one number.

**Contributions.**

1. **A read/write decomposition (Proposition 1).** For any edit that reads a scalar r(h) from an activation and subtracts r(h)·a, the error against the counterfactual splits exactly into a read term (reader mean-squared error) and a write term (misalignment of a with the feature embedding as seen through downstream weights). Probes, difference-of-means directions, SAE encoders and decoders, and rank-one weight edits are all instances that differ only in how they fill the two slots.
2. **An identifiability ceiling for linear and weight edits (Propositions 2–3).** The best affine-read edit has fidelity error ratio (1 − ρ²)σ²/E[f²], with ρ² the probe R². Under a linear readout, no change to the next weight matrix — of any rank — beats it, and the optimum is the rank-one edit whose key is the least-squares probe and whose value is the feature embedding.
3. **A conservation law (Proposition 4).** With n uncorrelated features in d dimensions, Σᵢ ρᵢ² = d exactly; identifiability is a fixed budget that high-variance features take first.
4. **An erasure–fidelity trade-off (Proposition 5).** Complete linear erasure costs exactly 1/ρ² times the fidelity optimum; every other member of the family is invertible, leaves linear decodability unchanged, and is undone by re-fitting one matrix.
5. **Experiments** verifying the closed forms, quantifying when non-linear (SAE-style) reading breaks the linear ceiling, and testing the predictions in trained non-linear networks, including a negative result for unsupervised SAE latents and a case where the theory's bound fails (Section 6.3).
6. **A pre-registered protocol** (Section 7.2) for testing the same predictions on language models, which we did not run.

All numbers in Sections 5–6 come from code run in this environment and saved under `results/`; numbers attributed to other papers are cited.

## 2 Related Work

**Editing by localisation.** ROME and MEMIT (Meng et al., 2022; 2023) edit MLP matrices with a rank-one update whose key is whitened by an activation second-moment matrix. Hase et al. (2023) showed that causal-tracing effects do not predict which layer is best to edit, and concluded that tracing answers a different question from editing. Makelov et al. (2024) connected rank-one fact edits to an "interpretability illusion" in which a patched subspace works through a dormant direction. Guo et al. (2025) report that localising to the mechanism that looks up a fact, rather than to components found by output tracing, gives more robust unlearning. Our Proposition 3 offers one formal reading of this literature: the quantity that bounds a matrix edit is the linear identifiability of the concept in that matrix's input, which is a statistic of the activation distribution and not of causal flow.

**Steering and directional ablation.** Activation addition (Turner et al., 2023), contrastive activation addition (Rimsky et al., 2024), refusal-direction ablation (Arditi et al., 2024) and persona vectors (Chen et al., 2025) all use difference-of-means directions. ReFT (Wu et al., 2024) and distributed alignment search (Geiger et al., 2024) learn the intervention subspace by gradient descent. We analyse the fixed-direction methods in closed form and show that orthogonal ablation uses an unwhitened reader whose error grows as (n − 1)/d.

**Concept erasure.** INLP (Ravfogel et al., 2020) projects out probe directions; LEACE (Belrose et al., 2023) gives the least-squares-minimal affine map after which no linear classifier can detect the concept, an oblique projection that reads with a whitened direction and writes along the covariance direction. LEACE already contains the read/write asymmetry. Our objective differs: LEACE minimises change to the representation subject to *zero remaining linear information*; we minimise distance to the *counterfactual activation*. Proposition 5 shows the two optima share directions and differ by a gain of exactly 1/ρ², and that they coincide only without superposition.

**Sparse autoencoders as edit handles.** SAEs (Bricken et al., 2023; Huben et al., 2024; Templeton et al., 2024) have an explicit encoder (read) and decoder (write). They have been used to edit classifiers (Marks et al., 2025) and to unlearn (Farrell et al., 2024), with mixed downstream value (Wu et al., 2025; Kantamneni et al., 2025; Jørgensen & Hansen, 2026). Our analysis locates where an SAE can help — its non-linear encoder can read sparse features better than any linear probe — and where it pays, namely reader error and decoder misalignment of an unsupervised dictionary.

**Superposition.** We use the generative picture of Elhage et al. (2022): sparse features embedded along non-orthogonal directions. We do not claim this picture is complete for real networks; Section 8 discusses what changes when it fails.

**Robustness of unlearning.** Łucki et al. (2024) and Deeb & Roger (2024) show that suppressed knowledge is often recoverable. Proposition 5(iii) gives an elementary sufficient condition for exact recoverability of a linear edit.

To our knowledge the specific results here — the ceiling stated for arbitrary-rank edits of the next matrix, the conservation identity as a constraint on edits, the exact 1/ρ² erasure–fidelity factor, and the (n − 1)/d law for directional ablation — have not been stated together; we searched for them and found the ingredients (LEACE's oblique projection, ROME's whitened key, the hat-matrix trace identity) but not this combination. We do not claim the underlying linear algebra is new.

## 3 Model

**Activations.** Features f ∈ ℝⁿ have means μⱼ, variances σⱼ² and are mutually uncorrelated. The activation at the edit site is h = W f ∈ ℝᵈ with unit-norm columns wⱼ, and n ≥ d (superposition when n > d). Σ = W D Wᵀ is the activation covariance (D = diag σⱼ²), assumed invertible. Downstream computation is, in the theory, a linear readout y = U h; Section 6 replaces it with a ReLU network.

**Edit target.** For concept i, the counterfactual activation is h* = h − wᵢ fᵢ: the feature's contribution is removed and nothing else changes. Clamping to a constant or rescaling replaces fᵢ by fᵢ − g(fᵢ) and is handled identically.

**Edits.** A *read/write edit* is h′ = h − a·r(h), with reader r: ℝᵈ → ℝ and write vector a ∈ ℝᵈ. Its error is

 FE(r, a) = E‖U(h′ − h*)‖² = E‖U wᵢ fᵢ − U a r(h)‖²,

and we report the *fidelity error ratio* FER = FE / E‖U wᵢ fᵢ‖², so FER = 1 for no edit and 0 for a perfect edit. FER splits additively into an on-target part (inputs with fᵢ ≠ 0; residual efficacy error) and an off-target part (inputs with fᵢ = 0; side effects).

**Instances.** Writing h̃ = h − E h, c = Cov(h, fᵢ) = σᵢ² wᵢ and v = Σ⁻¹c:

| Edit | Reader r(h) | Write a |
|---|---|---|
| Mean ablation | μᵢ | wᵢ |
| Difference-of-means (DoM) directional ablation | wᵢᵀh̃ + μᵢ | wᵢ |
| Probe-direction projection (INLP-style) | v̂ᵀh̃ + μᵢ v̂ᵀwᵢ, v̂ = v/‖v‖ | v̂ |
| LEACE gain | vᵀh̃/ρᵢ² + μᵢ | wᵢ |
| LMMSE (fidelity-optimal linear) | vᵀh̃ + μᵢ | wᵢ |
| Thresholded probe | γ·ReLU(vᵀh̃ − b) | wᵢ |
| SAE latent ablation | encoder latent z_k(h) | decoder column d_k |

Here ρᵢ² = cᵀΣ⁻¹c/σᵢ² = σᵢ² wᵢᵀΣ⁻¹wᵢ is the population R² of the least-squares probe for fᵢ. For uncorrelated features the difference of class means E[h | fᵢ ≠ 0] − E[h | fᵢ = 0] is proportional to wᵢ, so DoM estimates the *write* direction, while a regression probe estimates the *read* direction v ∝ Σ⁻¹wᵢ; the two coincide only when Σ is isotropic along wᵢ. Standard LEACE leaves the mean unchanged; to compare like with like we give every method the same constant shift toward the concept-absent mean.

## 4 Theory

**Proposition 1 (read/write decomposition).** For any reader r and write vector a,

 FE(r, a) = ‖U wᵢ‖²·E(fᵢ − r)² + ‖U(a − wᵢ)‖²·E r² + 2⟨U wᵢ, U(wᵢ − a)⟩·E[(fᵢ − r) r].

If r is the conditional mean E[fᵢ | h] or the affine least-squares predictor, the last term is zero.

*Proof.* U wᵢ fᵢ − U a r = U wᵢ (fᵢ − r) + U(wᵢ − a) r; expand the squared norm. For the conditional mean, fᵢ − r is orthogonal in L² to every function of h; for the affine least-squares predictor it is orthogonal to every affine function of h, and r is one. ∎

Two consequences are immediate. First, the write vector matters only through U a: any a differing from wᵢ by a vector in the null space of U is equally good, so "the" write direction is defined by what downstream layers listen to and not by the embedding alone. Second, given a reader, the best write vector satisfies U a = U wᵢ·E[fᵢ r]/E[r²], so a mis-scaled reader can be repaired by rescaling a but a noisy one cannot.

**Proposition 2 (linear ceiling).** Over all affine readers and all write vectors,

 min FE = ‖U wᵢ‖² σᵢ² (1 − ρᵢ²), i.e. FER_lin = (1 − ρᵢ²)·σᵢ²/E[fᵢ²],

attained by the LMMSE reader with a = wᵢ.

*Proof.* Let u = U wᵢ ≠ 0. For affine r, U a r(h) is an affine function of h. Projecting the error onto u/‖u‖ shows that FE is at least the error of predicting ‖u‖ fᵢ by an affine function of h, which is ‖u‖²σᵢ²(1 − ρᵢ²). The LMMSE edit attains it by Proposition 1. ∎

**Proposition 3 (weight edits).** Replace the readout by y′ = (U + ΔU) h + β for arbitrary ΔU ∈ ℝᵐˣᵈ and β. Then E‖y′ − U h*‖² ≥ ‖U wᵢ‖² σᵢ²(1 − ρᵢ²), with equality for the rank-one edit ΔU = −(U wᵢ) vᵀ and matching bias. Conversely every affine-reader activation edit equals a rank-one edit of U.

*Proof.* y′ − U h* = ΔU h + β + U wᵢ fᵢ, and ΔU h + β is affine in h; the argument of Proposition 2 applies. For the converse, U(h − a(vᵀh + b₀)) = (U − U a vᵀ) h − b₀ U a. ∎

So under a linear readout, fine-tuning the whole matrix on unlimited counterfactual data cannot beat the rank-one edit that interpretability prescribes (key = probe direction, value = embedding seen through U), and that edit is itself bounded by how linearly readable the concept is at that site. The key Σ⁻¹c has the same form as ROME's key, which is whitened by an uncentred second-moment matrix (Meng et al., 2022). The proposition also says which site is best for a matrix edit: the one where ρ² is highest — a property of the activation distribution, not of where patching has the largest causal effect, which is one way to understand why tracing and editing dissociate (Hase et al., 2023).

**Proposition 4 (conservation of identifiability).** With uncorrelated features and invertible Σ, Σᵢ₌₁ⁿ ρᵢ² = d. If independent noise with covariance Σ_ξ is added to h, the sum is d − tr((Σ + Σ_ξ)⁻¹Σ_ξ) < d.

*Proof.* Σᵢ σᵢ² wᵢᵀΣ⁻¹wᵢ = tr(Σ⁻¹ W D Wᵀ) = tr(I_d) = d. With noise the last trace is tr((Σ+Σ_ξ)⁻¹Σ). ∎

With n features, the n − d units of non-identifiability must fall somewhere. For exchangeable features ρ² = d/n and FER_lin = (1 − d/n)σ²/E[f²]. In general ρᵢ² grows with a feature's share of activation variance: a handful of strong, frequently active concepts can be edited almost exactly by linear means while the long tail of rare ones cannot.

**Proposition 5 (erasure–fidelity trade-off).** Consider the edits h′ = h − wᵢ(μᵢ + γ vᵀh̃), γ ≥ 0.

(i) FE(γ) = ‖U wᵢ‖² σᵢ² (1 − 2γρᵢ² + γ²ρᵢ²), minimised at γ = 1.
(ii) Cov(h′, fᵢ) = σᵢ² wᵢ (1 − γρᵢ²), which vanishes only at γ = 1/ρᵢ², the LEACE gain, where FE is exactly 1/ρᵢ² times the minimum.
(iii) For every γ ≠ 1/ρᵢ² the edit is an invertible affine map of h. The R² of a re-fitted linear probe for any variable is unchanged, and replacing U by U T⁻¹ (T the linear part of the edit) restores the original input–output function exactly.

*Proof.* (i) Var(vᵀh̃) = Cov(vᵀh̃, fᵢ) = σᵢ²ρᵢ²; substitute in E(fᵢ − μᵢ − γvᵀh̃)². (ii) Cov(h′, fᵢ) = c − wᵢγσᵢ²ρᵢ²; at γ = 1/ρᵢ², FE/‖U wᵢ‖²σᵢ² = 1/ρᵢ² − 1 = (1 − ρᵢ²)/ρᵢ². For a scalar concept LEACE's projection is I − cvᵀ/(cᵀv), which is this edit. (iii) T = I − γ wᵢ vᵀ has determinant 1 − γ vᵀwᵢ = 1 − γρᵢ². ∎

Part (iii) is a formal version of "suppression is not removal". The edit that best preserves behaviour removes none of the linearly available information about the concept and is undone by a linear re-fit of the next layer. The only member of the family that removes the information is singular and, under superposition, damages the rest of the model by the factor 1/ρ². Faithful and irreversible coincide only when ρ² = 1.

**Corollary (directional ablation).** For DoM directional ablation, r − fᵢ = Σ_{j≠i}(wᵢᵀwⱼ)(fⱼ − μⱼ), so FER = Σ_{j≠i}(wᵢᵀwⱼ)²σⱼ²/E[fᵢ²]. For random unit embeddings E(wᵢᵀwⱼ)² = 1/d, giving FER ≈ ((n − 1)/d)·σ²/E[f²] for exchangeable features: worse than no edit as soon as n is somewhat larger than d, and almost entirely off-target.

**Beyond linear readers.** Proposition 1 holds for any reader, and the read term is bounded below by the conditional variance E Var(fᵢ | h), which for sparse features can be far smaller than σᵢ²(1 − ρᵢ²). A reader of the form ReLU(vᵀh − b), the shape of an SAE encoder unit, already captures part of this gap. By Proposition 3 such an edit cannot be expressed as a change to a matrix followed by a linear path; it needs a run-time intervention or a change to weights that sit before a non-linearity.

## 5 Experiment 1: the linear-readout model

**Setup** (`code/exp1_linear.py`). d = 32, readout U ∈ ℝ¹⁶ˣ³² Gaussian, W random with unit columns, n/d ∈ {1, 1.5, 2, 3, 4, 6, 8}, features fⱼ = bⱼmⱼ with bⱼ ~ Bernoulli(p), mⱼ ~ U(0,1), p ∈ {0.02, 0.05, 0.1, 0.3}, three seeds, four evaluated features per configuration, 60,000 test samples. Linear edits use population moments. The thresholded probe is fitted on 60,000 training samples; an MLP reader (two hidden layers of 128, 1,500 Adam steps) approximates the conditional mean.

**Closed forms match simulation.** Over the 288 cases with n > d, the median relative deviation between predicted and Monte Carlo FER is 1.1% for mean ablation, 0.5% for DoM ablation, 0.5% for LEACE and 0.8% for LMMSE (maxima 9.5%, 3.5%, 2.2%, 7.7%). The LEACE/LMMSE error ratio matches 1/ρ² with median relative deviation 0.8%. Σᵢρᵢ² equals 32.000000 in all 84 configurations, and mean ρ² equals d/n. The write-misalignment term of Proposition 1 is also confirmed: at n/d = 2, p = 0.05, rotating a away from wᵢ by 0°, 20°, 45°, 60° gives FER 0.503, 0.605, 0.964, 1.246 against predictions 0.502, 0.603, 0.960, 1.241 (maximum relative deviation 5.2% over 432 cases).

**Table 1.** FER at p = 0.05 (mean over 3 seeds × 4 features; `results/exp1_summary.txt`).

| n/d | mean abl. | DoM abl. | probe proj. | LEACE | LMMSE | threshold | MLP reader |
|---|---|---|---|---|---|---|---|
| 1 | 0.950 | 0.797 | 0.959 | 0.000 | 0.000 | 0.000 | 0.002 |
| 1.5 | 0.953 | 1.392 | 0.998 | 0.488 | 0.312 | 0.072 | 0.011 |
| 2 | 0.955 | 1.874 | 1.114 | 1.009 | 0.484 | 0.150 | 0.029 |
| 3 | 0.951 | 2.996 | 1.821 | 2.059 | 0.647 | 0.287 | 0.108 |
| 4 | 0.964 | 3.924 | 2.565 | 3.091 | 0.731 | 0.398 | 0.225 |
| 8 | 0.957 | 7.522 | 5.619 | 6.524 | 0.833 | 0.661 | 0.615 |

Three observations. First, the three projection-style edits are worse than doing nothing over most of the superposed regime: across all p, DoM ablation has FER > 1 in 94% of cases at n/d = 1.5 and in all cases from n/d = 2; LEACE in 44% of cases at n/d = 2 and in all cases from n/d = 3. DoM ablation tracks the (n − 1)/d law (7.52 measured vs 7.67 predicted at n/d = 8). The damage is off-target: at n/d = 4, 3.727 of DoM's 3.924 falls on inputs where the concept is absent. These edits do remove the concept's effect when it is present; they do it by injecting interference from every other feature at all times. Second, LMMSE never exceeds 1 and follows (1 − d/n)σ²/E[f²] (0.484 measured vs 0.481 predicted at n/d = 2). Third, a non-linear reader goes well below the linear ceiling.

**When does non-linear reading help?** Table 2 gives the MLP-reader FER as a fraction of the LMMSE FER.

**Table 2.** FER(MLP reader)/FER(LMMSE) (`results/exp1_summary.txt`).

| p | n/d = 1.5 | 2 | 3 | 4 | 6 | 8 |
|---|---|---|---|---|---|---|
| 0.02 | 0.021 | 0.029 | 0.059 | 0.109 | 0.244 | 0.388 |
| 0.05 | 0.034 | 0.059 | 0.168 | 0.307 | 0.562 | 0.738 |
| 0.1 | 0.061 | 0.141 | 0.355 | 0.583 | 0.825 | 0.927 |
| 0.3 | 0.309 | 0.593 | 0.855 | 0.941 | 0.993 | 1.014 |

The gain is large when features are sparse and the dictionary is moderately overcomplete (FER 0.014 vs 0.491 at p = 0.02, n/d = 2) and disappears when the expected number of active features, pn, approaches d (ratio 0.94 at p = 0.3, n/d = 4, where pn/d = 1.2). The one-unit thresholded probe captures part of it (0.087 at p = 0.02, n/d = 2). This is the regime statement for SAE-style handles: their potential advantage over linear directions is the gap between non-linear and linear identifiability, and that gap is a function of sparsity relative to dimension.

**Erasure versus fidelity** (`code/exp1b_gain.py`). Sweeping γ at n/d = 2, p = 0.05 (seed 0, ρ² = 0.558): FER is 0.431 at γ = 1 and 0.760 at γ = 1/ρ², a ratio of 1.76 against 1/ρ² = 1.79. The R² of a linear probe re-fitted on the edited activations is 0.568 for all nine other gains tested, including γ = 1.25/ρ², and 0.0001 at the LEACE gain. At n/d = 4 (ρ² = 0.245) the fidelity-optimal edit has FER 0.732 and the erasing edit 2.974. Predicted and measured FER agree to within 0.04 at every gain.

## 6 Experiment 2: trained non-linear networks

### 6.1 Setup

(`code/exp2_trained.py`.) Networks f ∈ ℝ⁶⁴ → h = E f ∈ ℝᵈ → ReLU(W₁h + b₁) ∈ ℝ¹²⁸ → y ∈ ℝ³² are trained (6,000 Adam steps) to compute y* = ReLU(A f), where each of the 32 outputs depends on six random features with weights of magnitude in [0.5, 1.5] and random sign. Feature probabilities are log-uniform in [0.02, 0.3]. d ∈ {16, 24, 32, 48, 64}, three seeds, 15 models. Task R² is 0.950 at d = 16, 0.991 at d = 24 and 1.000 from d = 32. The embedding E is learned, so the geometry is whatever training produces.

For each of 16 concepts per model the target is the network's own output with fᵢ set to zero. Edits are applied at h and scored at the outputs on 50,000 test inputs. Every quantity an edit uses (means, covariances, probe, write vector a = Cov(h, fᵢ)/Var(fᵢ), threshold, MLP reader) is estimated from 50,000 separate samples with concept labels. SAEs (128 latents, ReLU encoder, unit-norm decoder, L1 coefficient λ ∈ {0.01, 0.03, 0.1}, 4,000 steps) are trained without labels; for each concept we ablate the latent with the highest activation correlation, subtracting z_k·d_k. For the first four concepts of each model we also fine-tune (W₁, b₁) or all downstream weights on fresh counterfactual targets (1,000 Adam steps, batch 1,024).

Eight of the 240 (model, concept) cases have a no-edit effect below 1e-4 — one concept the teacher does not use, and two that low-d networks dropped — and are excluded because their error ratio is 0/0; the rule was set after seeing that unfiltered means were dominated by these cases, and the excluded cases are listed in `results/exp2_summary.txt`. We report medians and an effect-weighted pooled FER (sum of edit errors over sum of no-edit errors).

### 6.2 Results

**Table 3.** Output-level FER, median over 3 seeds × 16 concepts (pooled FER in parentheses). `results/exp2_summary.txt`.

| d (n/d) | DoM abl. | LEACE | LMMSE | threshold | MLP reader | SAE λ=0.03 | SAE λ=0.1 |
|---|---|---|---|---|---|---|---|
| 16 (4.0) | 4.605 (2.889) | 4.125 (3.128) | 0.828 (0.537) | 0.671 (0.319) | 0.296 (0.160) | 1.062 (0.995) | 0.893 (0.726) |
| 24 (2.67) | 2.436 (1.503) | 1.940 (1.276) | 0.645 (0.427) | 0.377 (0.226) | 0.112 (0.073) | 0.853 (0.605) | 0.636 (0.440) |
| 32 (2.0) | 1.766 (1.163) | 1.180 (0.752) | 0.555 (0.338) | 0.254 (0.158) | 0.055 (0.040) | 0.769 (0.497) | 0.501 (0.371) |
| 48 (1.33) | 1.682 (1.064) | 0.202 (0.200) | 0.170 (0.126) | 0.051 (0.049) | 0.035 (0.023) | 0.561 (0.398) | 0.408 (0.280) |
| 64 (1.0) | 1.384 (0.942) | 0.028 (0.025) | 0.027 (0.023) | 0.007 (0.007) | 0.019 (0.011) | 0.388 (0.268) | 0.238 (0.189) |

Mean ablation is 0.946–0.958 (median) at every d.

**The ordering predicted by the linear theory carries over.** Directional ablation is worse than no edit in the median at every width, including d = 64 where the learned embedding is not orthogonal (mean ρ² = 0.934); it exceeds FER 1 in 64–80% of cases. LEACE is close to LMMSE when ρ² is near 1 and far worse when it is not. The damage of the projection edits is again off-target (for DoM ablation at d = 16 the median off-target part is 4.203 against a median total of 4.605), while their on-target residual is small (0.276): they are effective and unspecific. LMMSE has the opposite profile (off-target 0.148, on-target 0.583 at d = 16): it under-removes.

**A rank-one weight edit is the LMMSE activation edit.** Folding the LMMSE edit into (W₁, b₁) changes outputs by at most 7.4e-5 relative to the activation edit over all cases, as Proposition 3 requires.

**Probe R² predicts edit error.** The pre-edit prediction (1 − ρ̂ᵢ²)σ̂ᵢ²/Ê[fᵢ²], computed from activations and labels alone, has Spearman correlation 0.81 with the realised output-level FER of the LMMSE edit over 232 cases (median predicted 0.403, median realised 0.419, median absolute difference 0.077). Within a width the rank correlation ranges from 0.49 (d = 24) to 0.86 (d = 48, 64). Across all activation edits, error measured in activation space predicts error at the outputs with Spearman 0.88 (n = 2,320).

**Non-linear reading breaks the linear ceiling.** The supervised MLP reader has median FER 0.055 at d = 32 against 0.555 for LMMSE, and exceeds 1 in about 2% of cases at every width. The single thresholded unit reaches 0.254.

**Unsupervised SAE latents mostly do not.** Ablating the best-matching SAE latent beats the LMMSE edit in 7.8%, 19.0% and 37.1% of cases for λ = 0.01, 0.03, 0.1. The best setting is still about twice the thresholded probe's median error at d = 32 (0.501 vs 0.254) and nine times the MLP reader's. The decomposition says why: the median correlation between the chosen latent and the true feature is 0.68, 0.84, 0.89 and the median cosine between its decoder column and the true embedding is 0.71, 0.87, 0.95; edit error falls with latent–feature correlation (Spearman −0.73 to −0.81). The SAEs with the best reconstruction (R² 0.997–0.999 at λ = 0.01) give the worst edits, and the sparsest (R² 0.940–0.965 at λ = 0.1) the best. Reconstruction fidelity is not edit fidelity.

**Fine-tuning.** On the first four concepts per model (Table 4), fine-tuning W₁ alone *beats* the rank-one LMMSE edit at d ≤ 32 (median 0.493 vs 0.735 at d = 16). This does not contradict Proposition 3, whose hypothesis is a linear readout: W₁ feeds a ReLU, so its rows are non-linear readers and gradient descent can use them. Fine-tuning all downstream weights does better still (0.372) but does not reach the MLP reader (0.257). At d ≥ 48, where the linear optimum is already small, our 1,000-step fine-tuning is worse than the closed-form edit (0.176 vs 0.031 at d = 64).

**Table 4.** Median FER, first four concepts per model.

| d | LMMSE (= rank-one edit) | fine-tune W₁ | fine-tune all | threshold | MLP reader |
|---|---|---|---|---|---|
| 16 | 0.735 | 0.493 | 0.372 | 0.660 | 0.257 |
| 24 | 0.568 | 0.410 | 0.252 | 0.382 | 0.117 |
| 32 | 0.508 | 0.337 | 0.211 | 0.357 | 0.081 |
| 48 | 0.138 | 0.257 | 0.141 | 0.046 | 0.035 |
| 64 | 0.031 | 0.176 | 0.092 | 0.006 | 0.017 |

### 6.3 Where the linear theory fails

In activation space the LMMSE edit behaves as proved: its FER measured at h is never above 1 (maximum 0.978). At the outputs, however, it is worse than no edit in 4–26% of cases depending on width (22% at d = 16), and mean ablation in 30–34%. The linear guarantee does not survive the ReLU layer: a reader that is slightly negative when the concept is absent *adds* a little of the concept everywhere, and a thresholding network can respond to that more strongly than to the rare genuine activations. The realised error exceeds the prediction in 44% of cases. Probe R² is therefore a useful ranking statistic and a typical-case estimate, not a bound, once the readout is non-linear.

## 7 Discussion

### 7.1 What this says about the question

*Can interpretability be used to directly edit and correct model behaviour?* Within the model studied, the answer has three parts.

**Yes, and it tells you the edit.** Under a linear readout the optimal matrix edit is not something fine-tuning can improve on; it is rank one, and its two factors are the two objects interpretability estimates — a probe (read) and a feature embedding seen through downstream weights (write). In the trained networks the closed-form edit beat or matched 1,000 steps of fine-tuning when ρ² was high.

**But only as precisely as the concept can be read.** The error of any linear or next-matrix edit is set by probe R², and the conservation law says that across concepts these R² values share a budget of d. This reframes several empirical findings. Single-direction interventions work well for concepts such as refusal (Arditi et al., 2024) or persona traits (Chen et al., 2025) plausibly because these are among the few high-variance directions that claim a large share of the budget; the theory predicts they will be much less specific for long-tail concepts such as individual facts, for which side effects are the documented failure mode (Hoelscher-Obermaier et al., 2023; Cohen et al., 2024). We did not test this on language models.

**And the common recipes mix up the slots.** Orthogonal ablation reads and writes with the same vector. If that vector is the difference of means, the reader is unwhitened and picks up interference from every overlapping feature; if it is the probe direction, the write is misaligned. Whitening the read while writing along the covariance direction (the LEACE geometry) with the fidelity gain rather than the erasure gain is the linear optimum. Practitioners who use difference-of-means for both detection and steering are using the right write vector and the wrong reader.

**SAEs: a real ceiling gap, not yet realised here.** Non-linear readers reduce edit error by an order of magnitude when features are sparse, so the case for dictionary-based handles is sound in principle. In our experiments unsupervised SAE latents captured little of it, because reader error and decoder misalignment of the learned dictionary cost more than the non-linearity gained, and because the SAE objective favours reconstruction over the per-concept reading accuracy that edits need. This is consistent with SAE steering trailing supervised baselines on AxBench (Wu et al., 2025) and with the report that supervised feature selection narrows the gap (Jørgensen & Hansen, 2026). A supervised thresholded probe — one labelled, non-linear unit — was the best-value handle we tested.

**Editing behaviour is not removing knowledge.** By Proposition 5 the behaviour-preserving edit leaves the concept exactly as decodable as before and is reversible by re-fitting one matrix, whereas the erasing edit pays 1/ρ² in collateral error. If recoverability under fine-tuning is the test (Łucki et al., 2024; Deeb & Roger, 2024), a faithful single-site linear edit fails it by construction. Correction (fidelity) and removal (erasure) need different tools and should be evaluated separately.

### 7.2 A protocol for language models (not run)

The predictions are stated so that they can fail.

1. *Diagnostic.* For K ≥ 50 concepts with token-level labels at a residual-stream site, estimate ρ² with a ridge probe on held-out data. Apply the LMMSE edit (whitened read, covariance write, gain 1). Measure off-target damage as KL divergence of next-token distributions on concept-absent prompts and on-target efficacy with a concept-specific behavioural metric. **Prediction P1:** off-target damage per unit of efficacy is rank-correlated with 1 − ρ² across concepts (we observed 0.81 in toy networks; a correlation below 0.3 would count against the theory's relevance).
2. *Reader comparison.* **P2:** at matched efficacy, whitened-read/DoM-write has lower off-target KL than DoM-read/DoM-write directional ablation, with the gap growing as ρ² falls. **P3:** the LEACE gain produces more off-target damage than gain 1 by a factor that increases with 1/ρ².
3. *SAE handles.* **P4:** clamping an SAE latent beats the LMMSE edit for a concept only when the latent's R² with the concept label exceeds the linear probe's R², and the margin grows with concept sparsity.
4. *Reversibility.* **P5:** after any non-singular single-site linear edit, fine-tuning only the next weight matrix restores the original behaviour to within numerical tolerance, and it does not after the LEACE-gain edit.
5. *Site selection.* **P6:** across layers, rank-one edit specificity correlates better with ρ² at the layer than with the causal-tracing effect at that layer.

## 8 Limitations

- **Toy scale.** All experiments use synthetic sparse features and networks with at most a few thousand parameters. No language model was edited. Section 7.2 is a proposal, and the readings of the LLM literature in Section 7.1 are hypotheses.
- **The generative model is assumed.** The theory presumes concepts are linear features with fixed embeddings, uncorrelated with one another. Correlated features change Cov(h, fᵢ) so that difference-of-means no longer recovers wᵢ, and Proposition 4's identity does not hold as stated. Features that are multi-dimensional, context-dependent, or not linearly represented are outside the model.
- **Linear readout in the proofs.** Propositions 2–3 are exact only for a linear readout. Section 6.3 shows that with a ReLU readout the "ceiling" is neither an upper nor a lower bound on output-level error: fine-tuning one matrix beat it at low d, and the optimal linear edit was worse than no edit in up to 26% of cases.
- **One edit target.** Counterfactual fidelity against single-feature ablation is one specification. Rewriting a fact to a new value, or edits whose intended effect should propagate to related knowledge (Cohen et al., 2024), involve targets we did not model.
- **Single site.** Real networks recompute and re-read features across layers and through residual connections; a single-site edit can be compensated downstream or bypassed. We did not study multi-layer edits such as MEMIT or layer-wise concept scrubbing.
- **Oracle labels.** Supervised handles used 50,000 labelled samples and exact concept labels. With few or noisy labels, estimation error adds to both terms of the decomposition; we did not measure sample complexity.
- **SAE baseline is lightly tuned.** One architecture (L1 ReLU SAE, 128 latents), three penalties, 4,000 steps, and a single-latent selection rule. TopK, JumpReLU or gated SAEs, larger dictionaries, or ablating several latents could do better; the negative SAE result is specific to this configuration.
- **Fine-tuning baseline is short.** 1,000 steps at one learning rate; at d ≥ 48 it had clearly not converged to the closed-form optimum.
- **Post hoc exclusion.** Eight of 240 cases were removed by a threshold chosen after inspecting the data (Section 6.1). Medians and pooled ratios are insensitive to it; the affected means are not reported.
- **Statistical depth.** Three seeds per configuration; we report medians and quartiles (in `results/exp2_summary.txt`) but no confidence intervals.
- **Reversibility is shown for an idealised adversary.** Proposition 5(iii) concerns exact linear re-fitting of the next matrix; it says nothing about how many gradient steps or how much data recovery takes in practice.

## 9 Conclusion

In a model where the question can be answered exactly, interpretability does give a direct recipe for editing: read the concept with a whitened probe, write along its embedding as seen by downstream layers, and use the fidelity gain. That recipe is optimal among all linear and next-matrix edits under a linear readout, and its error is fixed by one measurable number, the probe R², which superposition rations across concepts. Popular shortcuts that read and write with the same direction, or that insist on complete erasure, pay multiplicative penalties of roughly (n − 1)/d and exactly 1/ρ². Non-linear reading can get under the linear ceiling when features are sparse, but in our experiments this required supervision; unsupervised SAE latents mostly did not deliver it. Whether the same quantities govern edits in language models is an empirical question that the protocol in Section 7.2 is designed to settle.

## References

Arditi, A., et al. (2024). Refusal in Language Models Is Mediated by a Single Direction. *NeurIPS 2024*. arXiv:2406.11717.

Belrose, N., Schneider-Joseph, D., Ravfogel, S., Cotterell, R., Raff, E., & Biderman, S. (2023). LEACE: Perfect Linear Concept Erasure in Closed Form. *NeurIPS 2023*. arXiv:2306.03819.

Bricken, T., et al. (2023). Towards Monosemanticity: Decomposing Language Models With Dictionary Learning. *Transformer Circuits Thread*. https://transformer-circuits.pub/2023/monosemantic-features/

Chen, R., Arditi, A., Sleight, H., Evans, O., & Lindsey, J. (2025). Persona Vectors: Monitoring and Controlling Character Traits in Language Models. arXiv:2507.21509.

Cohen, R., Biran, E., Yoran, O., Globerson, A., & Geva, M. (2024). Evaluating the Ripple Effects of Knowledge Editing in Language Models. *Transactions of the ACL*, 12, 283–298.

Deeb, A., & Roger, F. (2024). Do Unlearning Methods Remove Information from Language Model Weights? arXiv:2410.08827.

Elhage, N., et al. (2022). Toy Models of Superposition. *Transformer Circuits Thread*. arXiv:2209.10652.

Farrell, E., Lau, Y.-T., & Conmy, A. (2024). Applying Sparse Autoencoders to Unlearn Knowledge in Language Models. *NeurIPS 2024 Workshop on Safe Generative AI*. arXiv:2410.19278.

Geiger, A., Wu, Z., Potts, C., Icard, T., & Goodman, N. (2024). Finding Alignments Between Interpretable Causal Variables and Distributed Neural Representations. *CLeaR 2024*, PMLR 236, 160–187.

Guo, P. H., Syed, A., Sheshadri, A., Ewart, A., & Dziugaite, G. K. (2025). Mechanistic Unlearning: Robust Knowledge Unlearning and Editing via Mechanistic Localization. *ICML 2025*, PMLR 267, 20964–20992.

Gupta, A., Rao, A., & Anumanchipalli, G. (2024). Model Editing at Scale Leads to Gradual and Catastrophic Forgetting. *Findings of ACL 2024*, 15202–15232.

Hase, P., Bansal, M., Kim, B., & Ghandeharioun, A. (2023). Does Localization Inform Editing? Surprising Differences in Causality-Based Localization vs. Knowledge Editing in Language Models. *NeurIPS 2023*. arXiv:2301.04213.

Hoelscher-Obermaier, J., Persson, J., Kran, E., Konstas, I., & Barez, F. (2023). Detecting Edit Failures in Large Language Models: An Improved Specificity Benchmark. *Findings of ACL 2023*, 11548–11559.

Huben, R., Cunningham, H., Riggs Smith, L., Ewart, A., & Sharkey, L. (2024). Sparse Autoencoders Find Highly Interpretable Features in Language Models. *ICLR 2024*. arXiv:2309.08600.

Jørgensen, & Hansen (2026). Steering LLMs? Actually, Sparse Autoencoders Can Outperform Simple Baselines. arXiv:2605.31183 (preprint).

Kantamneni, S., et al. (2025). Are Sparse Autoencoders Useful? A Case Study in Sparse Probing. *ICML 2025*. arXiv:2502.16681.

Łucki, J., et al. (2024). An Adversarial Perspective on Machine Unlearning for AI Safety. *Transactions on Machine Learning Research*. arXiv:2409.18025.

Makelov, A., Lange, G., Geiger, A., & Nanda, N. (2024). Is This the Subspace You Are Looking For? An Interpretability Illusion for Subspace Activation Patching. *ICLR 2024*. arXiv:2311.17030.

Marks, S., Rager, C., Michaud, E. J., Belinkov, Y., Bau, D., & Mueller, A. (2025). Sparse Feature Circuits: Discovering and Editing Interpretable Causal Graphs in Language Models. *ICLR 2025*. arXiv:2403.19647.

Meng, K., Bau, D., Andonian, A., & Belinkov, Y. (2022). Locating and Editing Factual Associations in GPT. *NeurIPS 2022*. arXiv:2202.05262.

Meng, K., et al. (2023). Mass-Editing Memory in a Transformer. *ICLR 2023*. arXiv:2210.07229.

Ravfogel, S., Elazar, Y., Gonen, H., Twiton, M., & Goldberg, Y. (2020). Null It Out: Guarding Protected Attributes by Iterative Nullspace Projection. *ACL 2020*, 7237–7256.

Rimsky, N., et al. (2024). Steering Llama 2 via Contrastive Activation Addition. *ACL 2024*, 15504–15522.

Sharkey, L., et al. (2025). Open Problems in Mechanistic Interpretability. arXiv:2501.16496.

Templeton, A., et al. (2024). Scaling Monosemanticity: Extracting Interpretable Features from Claude 3 Sonnet. *Transformer Circuits Thread*. https://transformer-circuits.pub/2024/scaling-monosemanticity/

Turner, A. M., et al. (2023). Steering Language Models With Activation Engineering. arXiv:2308.10248.

Wu, Z., Arora, A., Wang, Z., Geiger, A., Jurafsky, D., Manning, C. D., & Potts, C. (2024). ReFT: Representation Finetuning for Language Models. *NeurIPS 2024*. arXiv:2404.03592.

Wu, Z., et al. (2025). AxBench: Steering LLMs? Even Simple Baselines Outperform Sparse Autoencoders. *ICML 2025*, PMLR 267. arXiv:2501.17148.
