# Beliefs as Weighted Counts: Training Order Reweights Evidence, and Static Data Attribution Cannot See It

**Target venue:** ICLR 2027 (main track; interpretability / training-data attribution)

## Abstract

How does training data shape what a model believes and prefers? Large-scale correlational work links a language model's answers to how often relevant facts appear in its pretraining corpus, and data-attribution methods such as influence functions are used to say which documents "caused" a behaviour. Both lines of work treat a model's belief as a function of *which* data it saw. We isolate a second ingredient, *when* the data was seen, and show that it changes the answer to the attribution question. We formalise a belief as the model's conditional distribution over answers to a query, and study it in a controlled synthetic world (400 entities, 20 clusters, conflicting statements) with a small MLP trained by SGD, where exact leave-group-out retraining is affordable. We report three results. (1) **Beliefs are weighted counts with a learned prior.** Across weight-decay and training-length settings, the model's belief is well described by a pseudo-count estimator (n_a + κ·π)/(n + κ), where π is the answer distribution of the entity's cluster neighbours. This law reaches R² = 0.97 at our default setting, against 0.75 for raw frequency, and κ grows with regularisation from 0.006 to about 2 pseudo-statements. (2) **Training order reweights evidence by a measurable recency multiplier ρ.** When new contradicting statements arrive in a late training phase, one late statement counts as much as ρ early ones. ρ ranges from 0.75 to about 195 across our conditions. We prove that ρ tends to 1/r when late training mixes in a replay fraction r of earlier data and is run to convergence, and we confirm this: for r = 0.1, 0.3 and 0.5 we measure ρ = 12.4, 3.7 and 2.2. (3) **Static attribution methods are blind to ρ.** We derive closed forms for the credit that influence functions and gradient dot-products give to a contradicting statement relative to a supporting one. The influence-function ratio is p_a/(1−p_a). The true first-order counterfactual ratio is ρ·p_a/(1−p_a). In the order-free regime, influence functions match retraining closely (Pearson 0.99). In the late-update regime they assign the late data about one fifteenth of its true relative credit, and their Pearson correlation with retraining falls to 0.32. TracIn does not fix this. The closed forms match the trained MLP's per-statement influence ratios almost exactly (log-scale Pearson 1.00). An order-aware count law with two scalars (κ, ρ) is the best predictor of the counterfactual effects we tested. All experiments are CPU-scale toy experiments; we give a protocol for testing the predictions on open-checkpoint language models.

## 中文摘要

训练数据如何塑造模型的"信念"与"偏好"？已有大规模相关性研究把语言模型的回答与预训练语料中相关事实的出现频率联系起来；影响函数等数据归因方法则被用来判断哪些训练文档"导致"了某种行为。这两类工作都把信念视为模型"看到了哪些数据"的函数。本文分离出另一个因素：数据是"何时"被看到的，并证明它会改变归因问题的答案。我们把信念形式化为模型对某个查询的答案条件分布。实验在一个可控的合成世界中进行（400 个实体、20 个簇，陈述之间相互矛盾），用 SGD 训练一个小型 MLP；在这个规模上，可以负担精确的"去掉一组数据后重新训练"。主要结果有三。（1）信念是带有习得先验的加权计数。在不同的权重衰减和训练时长下，模型信念都可以用伪计数估计 (n_a+κπ)/(n+κ) 很好地刻画，其中 π 是同簇邻居实体的答案分布。在默认设置下该定律的 R² 为 0.97，原始频率只有 0.75；κ 随正则化强度从 0.006 增大到约 2 条伪陈述。（2）训练顺序通过一个可测量的"近因乘子" ρ 对证据重新加权。若新的矛盾陈述出现在训练后期，一条后期陈述的分量相当于 ρ 条早期陈述。在我们的各实验条件下，ρ 从 0.75 变化到约 195。我们证明：若后期训练混入比例为 r 的旧数据回放并训练至收敛，则 ρ 趋于 1/r。实验证实了这一点：r=0.1、0.3、0.5 时，测得 ρ 分别为 12.4、3.7、2.2。（3）静态归因方法看不到 ρ。我们推导出影响函数和梯度点积分配给一条矛盾陈述与一条支持陈述的归因之比的闭式表达：影响函数给出的比值为 p_a/(1−p_a)，而真实的一阶反事实比值为 ρ·p_a/(1−p_a)。在与顺序无关的训练中，影响函数与重训练结果高度一致（Pearson 0.99）；但在后期更新的情形下，影响函数分配给后期数据的相对归因只有真实值的约十五分之一，与重训练结果的 Pearson 相关降至 0.32；TracIn 也不能解决这一问题。上述闭式表达与训练后 MLP 中每条陈述的影响比值几乎完全吻合（对数尺度 Pearson 1.00）。在我们测试的反事实效应上，只含两个标量 (κ, ρ) 的顺序感知计数定律是最好的预测器。所有实验均为 CPU 规模的玩具实验；我们给出了在公开检查点的语言模型上检验这些预测的方案。

## 1 Introduction

A language model answers "Where was X born?" or "Which of these two options is better?" with a probability distribution. We call that distribution its *belief* (for factual queries) or *preference* (for choice queries). Interpretability asks where such distributions come from. One established answer is that they come from frequency. Accuracy on factual questions rises with the number of pretraining documents that mention the relevant entities (Kandpal et al., 2023), and few-shot arithmetic accuracy rises with the pretraining frequency of the terms involved (Razeghi et al., 2022). The opinions a model expresses track the populations represented in its data and tuning (Santurkar et al., 2023). A second answer comes from training-data attribution (TDA): influence functions (Koh & Liang, 2017; Grosse et al., 2023), TracIn (Pruthi et al., 2020), datamodels (Ilyas et al., 2022) and TRAK (Park et al., 2023) assign each training example a score for how much it caused a given output.

Both answers mostly treat training data as an unordered multiset. Real training is not order-free. Models are pretrained, then continually pretrained, then fine-tuned. Facts injected late are forgotten at characteristic rates (Chang et al., 2024). Fine-tuning on new knowledge corrupts existing memories (Zucchet et al., 2025; Gekhman et al., 2024). Narrow late fine-tuning can shift broad dispositions (Betley et al., 2025). This raises a concrete question. *When the same statements are seen at different times, how much does each one count toward the final belief? And do standard attribution methods give each one the right amount of credit?*

We answer this question in a setting small enough that the ground truth is computable: exact leave-group-out retraining. The setting is a synthetic world of entities with conflicting statements about them, learned by a small MLP with SGD. The world is deliberately simple. That simplicity lets us state and prove closed-form results and then check them against the trained network.

**Contributions.**

1. **A quantitative description of belief formation (Sec. 3.1, 5.1).** We show that the trained model's belief is well described by a *pseudo-count shrinkage law*, p(a|e) ≈ (n_a + κ π_c(a))/(n + κ). Here π_c is the leave-one-out answer distribution of the entity's cluster, and κ is a fitted prior strength. κ is controlled by regularisation and training length. The cluster prior fits better than a uniform prior, which shows that data about other entities enters a belief through a measurable channel.
2. **The recency multiplier ρ and its limit (Sec. 3.2, 5.2).** We define ρ as the factor by which one late statement outweighs one early statement in the count law. We measure ρ over 12 late-training conditions (0.75 to ~195). We prove that ρ → 1/r when late training contains a replay fraction r and converges, and we confirm this limit empirically.
3. **A blindness result for static attribution (Sec. 3.3, 5.3).** For a softmax model we derive the per-statement credit ratio that influence functions and gradient dot-products give to contradicting versus supporting evidence. The influence ratio is p_a/(1−p_a); the true counterfactual ratio is ρ·p_a/(1−p_a). The influence function is therefore exact to first order when ρ = 1 and wrong by a factor ρ otherwise. On the trained MLP the closed forms match the observed influence and GradDot ratios almost exactly. Influence functions correlate 0.99 with retraining in the order-free regime and 0.32 after a late update. A two-parameter order-aware count law does best (0.89).
4. **A test protocol for language models (Sec. 6.3)** that turns these results into falsifiable predictions for open-checkpoint LMs.

We do not claim that these toy results transfer quantitatively to large models. We claim that they identify a variable, ρ, that any account of how data shapes beliefs must include, and that a widely used family of attribution methods cannot recover by construction.

## 2 Related Work

**Data statistics and model knowledge.** Kandpal et al. (2023) relate QA accuracy to the count of relevant pretraining documents and find that long-tail knowledge is poorly learned. Razeghi et al. (2022) find large accuracy gaps between frequent and infrequent terms in numerical reasoning. Elazar et al. (2022) frame the effect of co-occurrence statistics on factual predictions causally. Allen-Zhu & Li (2024) show, with synthetic biographies, that whether stored knowledge is *extractable* depends on the diversity of the data. Our pseudo-count law is a controlled, quantitative counterpart to these frequency effects. It adds that sparse entities borrow strength from similar entities, with a measurable prior strength κ.

**Training dynamics of knowledge.** Chang et al. (2024) inject fictional facts into LLM pretraining and observe that probability rises in small steps per exposure and is then diluted by forgetting. Zucchet et al. (2025) describe a plateau, then acquisition of individual facts, and show that fine-tuning on new facts quickly corrupts existing memories. Gekhman et al. (2024) find that new knowledge introduced in fine-tuning is learned slowly and raises hallucination. The classic catastrophic-interference literature (McCloskey & Cohen, 1989; Kirkpatrick et al., 2017) studies forgetting of whole tasks. We contribute a single summary quantity, ρ, that converts "late data dominates" into a weight inside a count law. We also derive its replay limit 1/r.

**Data attribution.** Influence functions approximate leave-one-out retraining from the final parameters (Koh & Liang, 2017). They have been scaled to 52B-parameter LMs with EK-FAC (Grosse et al., 2023). Bae et al. (2022) show that practical influence estimates better match a proximal Bregman response function than leave-one-out. Schioppa et al. (2023) identify parameter divergence over training as a basic limit. TracIn (Pruthi et al., 2020) sums gradient dot-products over checkpoints. Datamodels (Ilyas et al., 2022) and TRAK (Park et al., 2023) fit counterfactual predictors. Akyürek et al. (2022) find that gradient-based fact tracing can underperform BM25. Two recent works address order directly. SOURCE (Bae et al., 2024) approximates unrolled differentiation segment by segment and supports multi-stage pipelines. Data value embedding (Wang et al., 2025) captures trajectory-specific leave-one-out influence and reports that influence is highest early and late in training. Our contribution is complementary. We give a closed-form account, in a softmax model, of *how much* a static method misattributes: exactly a factor ρ in the late-versus-early credit ratio. We also identify ρ as a property of the training history, not of the final parameters. Our results support the motivation of SOURCE and data value embedding; we do not evaluate those methods here (Sec. 7).

**Indirect routes from data to dispositions.** Krasheninnikov et al. (2024) show that models can learn to weight sources tagged as reliable. Betley et al. (2025) show that narrow fine-tuning on insecure code produces broad misalignment. Cloud et al. (2025) show that traits can transfer through semantically unrelated generated data between models that share a base model. These results show that data shapes beliefs through channels other than direct statements. Our cluster-prior term is a minimal, measurable instance of such an indirect channel.

## 3 Theory

### 3.1 Setting and the weighted-count belief

There are entities e ∈ {1..N} and answer values v ∈ {1..K}. A training statement is a pair (e, v). A model p_θ(v|e) is trained by minimising a weighted cross-entropy L(θ) = Σ_i w_i [−log p_θ(v_i|e_i)]. In ordinary training all w_i = 1. Below, w_i will stand for the *effective* weight that the training history gives statement i. Write W_{e,v} = Σ_{i: e_i=e, v_i=v} w_i and W_e = Σ_v W_{e,v}.

**Proposition 1 (weighted-count beliefs).** If the model class can represent any conditional distribution (the *tabular* case, one free logit vector per entity), every minimiser of L satisfies p(v|e) = W_{e,v}/W_e for every entity with W_e > 0.

*Proof.* L separates over entities. For entity e, minimise −Σ_v W_{e,v} log p_v over the simplex. By Gibbs' inequality, −Σ_v W_{e,v} log p_v ≥ −Σ_v W_{e,v} log(W_{e,v}/W_e), with equality iff p_v = W_{e,v}/W_e. ∎

A real network shares parameters across entities, and it is regularised and trained for finite time. We therefore test an *empirical* generalisation: the Dirichlet-posterior-mean form

  p(a|e) ≈ (W_{e,a} + κ π_e(a)) / (W_e + κ),          (1)

where π_e is a prior distribution and κ ≥ 0 is a pseudo-count. We compare two choices of π_e: uniform, π_e = 1/K, and the *cluster prior*, π_e(v) = the fraction of statements about the other entities in e's cluster that say v. A better fit with the cluster prior means that data about neighbouring entities enters e's belief. Eq. (1) is a descriptive law that we fit and test (Sec. 5.1); we do not prove it for the MLP.

### 3.2 The recency multiplier

Phase 1 trains on a base corpus. In phase 2, entity e receives m new statements supporting a minority answer b. Phase 2 trains on these together with a replay sample in which each base statement is included independently with probability r. We define the *recency multiplier* ρ as the scalar that best fits

  p(a|e) ≈ (n_a + κ π_e(a)) / (n + ρ m + κ)          (2)

across updated entities, with κ fixed from an order-free (joint) run. ρ = 1 means late statements count like any others. ρ > 1 means late statements count more.

**Proposition 2 (replay limit).** In the tabular case, suppose phase 2 is run to its minimiser. Then the post-update belief is p(a|e) = n_a^rep/(n^rep + m), where n^rep and n_a^rep count the replayed statements. Since E[n^rep] = r·n and E[n_a^rep] = r·n_a, matching to Eq. (2) with κ = 0 gives ρ = 1/r at the expected counts. For r = 0, ρ is unbounded: the belief is determined by the late statements alone. Before convergence, ρ moves from 0 (no phase-2 steps) towards its limit.

*Proof.* The phase-2 objective is a cross-entropy over the phase-2 multiset with unit weights. By Prop. 1 its minimiser is the empirical conditional distribution of that multiset. Substitute expected replay counts: r n_a/(r n + m) = n_a/(n + m/r). ∎

Remark. The fitted ρ should slightly exceed 1/r even at convergence. Because x ↦ 1/x is convex, random replay counts push the average belief away from the value at expected counts. We therefore also test the belief law with the *actual* per-entity replay counts.

### 3.3 What static attribution methods see

Take the tabular softmax model with logits z_e and p = softmax(z_e). The target quantity is f = log p_a for entity e. For a statement (e, v), ∇_{z_e} log p_v = e_v − p, where e_v is the one-hot vector. We use the "contribution" sign convention: a positive score means the statement raises f.

**GradDot** (the gradient dot-product at the final parameters, also the per-checkpoint term of TracIn) gives

  s_GD(a) = (e_a − p)·(e_a − p) = 1 − 2p_a + ‖p‖²,
  s_GD(b) = (e_a − p)·(e_b − p) = ‖p‖² − p_a − p_b.

**Influence function.** For softmax cross-entropy in logit space, the Hessian and the Gauss–Newton matrix of the entity's loss are both H_e = W_e (diag p − p pᵀ). Restricted to the shift-invariant subspace, (diag p − p pᵀ)(e_v/p_v) = e_v − p. So H_e⁺(e_v − p) equals e_v/(W_e p_v) up to a multiple of the all-ones vector 1, and that multiple vanishes when dotted with e_a − p. Hence

  s_IF(v) = (e_a − p)ᵀ H_e⁺ (e_v − p) = (δ_{av}/p_v − 1)/W_e,

so s_IF(a) = (1 − p_a)/(p_a W_e) and s_IF(b) = −1/W_e.

**Proposition 3 (static credit ratios versus counterfactual credit).** The magnitudes of the per-statement credit given to a contradicting (b) statement, relative to a supporting (a) statement, are

  IF: p_a/(1 − p_a);   GradDot: (p_a + p_b − ‖p‖²)/(1 − 2p_a + ‖p‖²).

If beliefs are weighted counts (Prop. 1) with weight w_b on the b statement and w_a on the a statement, the true first-order effects of removing them are Δf(b) ≈ −w_b/W_e and Δf(a) ≈ w_a(1 − p_a)/(p_a W_e). Their ratio is

  true: ρ · p_a/(1 − p_a),   with ρ = w_b/w_a.

*Proof.* The IF and GradDot expressions follow from the formulas above. For the counterfactual, f = log W_{e,a} − log W_e. Removing a b statement changes only W_e, by −w_b, so f rises by log(W_e/(W_e − w_b)) ≈ w_b/W_e; the statement's contribution is the negative of that change. Removing an a statement changes both W_{e,a} and W_e by −w_a, giving a contribution of w_a/W_{e,a} − w_a/W_e = w_a(1 − p_a)/(p_a W_e). ∎

Prop. 3 has three consequences. (i) In converged, order-free training (ρ = 1), the influence function gets the late-versus-own credit ratio exactly right to first order. (ii) When training history gives late statements weight ρ ≠ 1, the influence ratio is wrong by exactly the factor ρ. That factor depends on the history (Prop. 2), and nothing in (θ_final, D) encodes it. (iii) GradDot has an additional *saturation* failure. As the late statements are fit (p_b → 1), its numerator p_a + p_b − ‖p‖² → 0, so the statements that most determined the belief receive the least credit. TracIn sums GradDot terms along the trajectory, weighted by learning rate. It does register *that* late statements were seen late. But it treats each step's contribution as permanent, while subsequent training partly overwrites earlier contributions. So it has no term that produces ρ.

## 4 Experimental Setup

**World.** We use N = 400 entities in 20 clusters of 20, with K = 10 answer values. Each cluster has a modal value. Each entity's majority value a_e equals its cluster mode with probability 0.6 and is otherwise uniform. Its minority value b_e ≠ a_e is random. Entity e has n_e ∈ {1, 2, 4, 8, 16, 32, 64} statements, chosen uniformly. A fraction q_e ~ U[0.5, 0.95] of them say a_e (at least one) and the rest say b_e. World seed 0 gives 7,174 statements. These are design parameters of the toy world, not empirical estimates.

**Model.** The input is the concatenation of a 16-dimensional entity embedding and a 16-dimensional cluster embedding. This feeds a ReLU layer of width 64 and then a 10-way softmax: 9,482 parameters in total. The cluster embedding is the only route by which statements about one entity can affect another. Training uses plain minibatch SGD (batch 128), with the learning rate decayed linearly to zero, on the cross-entropy over statements. A belief is the model's softmax output for an entity.

**Experiments.**
- **E1 (belief law).** Weight decay ∈ {0, 1e-4, 1e-3, 3e-3} × epochs ∈ {25, 100, 400}, peak lr 1.0, two world seeds. For each run we fit κ in Eq. (1), with the cluster prior and with the uniform prior, by least squares on p(a_e|e) over all 400 entities.
- **E2 (recency).** Phase 1: 100 epochs, lr 1.0, weight decay 1e-3. We choose 100 entities with n_e ≥ 8 and give 20 each m ∈ {1, 2, 4, 8, 16} new b-statements. The reference is a joint run from scratch on base + new. Late conditions: replay r ∈ {0, 0.1, 1.0} × phase-2 lr ∈ {0.1, 0.5} × phase-2 epochs ∈ {5, 20}. ρ is fitted with Eq. (2), using κ from the joint run. We also record *collateral drift*: the mean |Δp(a)| on the 300 non-updated entities, measured against the phase-1 model.
- **E2b (replay limit).** r ∈ {0.1, 0.3, 0.5} × phase-2 epochs ∈ {5, 20, 100}, lr 0.5. κ = 0.33 (E1, wd 1e-3).
- **E3 (attribution).** World seed 0. Regime A = joint training on all statements. Regime B = phase 1, then phase 2 on the new statements plus a 10% replay sample (lr 0.5, 20 epochs; the strongest-recency condition of E2 that still uses replay). We pick 20 target entities with m ≥ 4. For each target we form three groups: *late*, the m new b-statements; *own*, half of the entity's majority statements; *nbr*, all statements of three other entities in the same cluster. That gives 60 (target, group) pairs per regime. Ground truth is retraining without the group, with the same initialisation and shuffle seed, measured as the change in log p(a_e|e). Methods:
  - order-blind count law (Eq. 2 with ρ = 1);
  - order-aware count law (ρ = 13.11, from E2 seed 0 in the same condition);
  - GradDot at the final parameters;
  - influence function with a damped (λ = 1e-3) Gauss–Newton Hessian of the mean loss over all training statements, solved by conjugate gradients;
  - TracIn, with checkpoints every 5 epochs in phase 1 and every epoch in phase 2, each weighted by the learning rate summed over its interval (approximated as the epoch-mean rate times the interval length), and each group member counted only at checkpoints of the phase in which it was trained.
  The noise floor is the standard deviation of log p(a_e) across two extra full retrainings with different shuffle seeds.

All numbers below come from `results/*.json`, produced by the scripts in `code/` (see `code/README.md`). Total compute is about 10 CPU-minutes.

## 5 Results

### 5.1 Beliefs follow a pseudo-count law with a cluster prior (E1)

Table 1 shows the fitted pseudo-count κ and fit quality, averaged over two world seeds (`results/summary.json`, key `e1`).

| weight decay | epochs | κ (cluster prior) | R² cluster law | R² uniform law | R² raw frequency |
|---|---|---|---|---|---|
| 0 | 25 | 0.227 | 0.941 | 0.926 | 0.841 |
| 0 | 100 | 0.029 | 0.991 | 0.991 | 0.989 |
| 0 | 400 | 0.006 | 0.997 | 0.997 | 0.997 |
| 1e-4 | 100 | 0.046 | 0.987 | 0.986 | 0.982 |
| 1e-3 | 25 | 0.604 | 0.911 | 0.854 | 0.452 |
| 1e-3 | 100 | 0.351 | 0.970 | 0.949 | 0.748 |
| 1e-3 | 400 | 0.325 | 0.981 | 0.963 | 0.782 |
| 3e-3 | 25 | 2.103 | 0.880 | 0.711 | −0.680 |
| 3e-3 | 100 | 1.783 | 0.926 | 0.767 | −0.585 |
| 3e-3 | 400 | 1.711 | 0.928 | 0.787 | −0.557 |

The table supports three observations. First, without regularisation and with long training, beliefs converge to raw frequency (κ = 0.006, R² = 0.997), as Prop. 1 predicts. Second, regularisation creates a persistent prior. At weight decay 1e-3, κ settles near 0.33 even after 400 epochs. At 3e-3 it settles near 1.7 pseudo-statements, and raw frequency explains *less* variance than a constant (R² < 0). Short training also raises κ: at weight decay 0, κ falls from 0.227 at 25 epochs to 0.006 at 400. Third, the prior is the cluster's, not a uniform one. The cluster law beats the uniform law in every setting where κ is non-negligible: R² 0.926 versus 0.767 at wd 3e-3 and 100 epochs. The fitted cluster κ is also consistently larger than the uniform κ. A sparse entity's belief is thus partly its neighbours' data. At wd 1e-3 and 100 epochs, the mean absolute error of the law is 0.017, against 0.049 for raw frequency. Fig. 1 (`results/fig1_shrinkage.png`) shows the corresponding scatter: entities with few statements are pulled away from the diagonal.

### 5.2 The recency multiplier (E2, E2b)

The joint reference fits ρ = 1.04 on both seeds (1.039, 1.044), confirming that Eq. (2) with κ from the joint run (0.34, 0.38) is calibrated when order carries no information. Table 2 gives ρ for the late-update conditions, as the mean of two seeds (`summary.json`, key `e2`), together with collateral drift on non-updated entities.

| replay r | phase-2 lr | phase-2 epochs | ρ | mean drift of non-updated beliefs |
|---|---|---|---|---|
| joint (reference) | – | – | 1.04 | 0.010 |
| 0 | 0.1 | 5 | 3.46 | 0.134 |
| 0 | 0.1 | 20 | 17.3 | 0.169 |
| 0 | 0.5 | 5 | 23.4 | 0.177 |
| 0 | 0.5 | 20 | 195 | 0.198 |
| 0.1 | 0.1 | 5 | 2.42 | 0.092 |
| 0.1 | 0.1 | 20 | 8.44 | 0.101 |
| 0.1 | 0.5 | 5 | 7.96 | 0.098 |
| 0.1 | 0.5 | 20 | 12.8 | 0.137 |
| 1.0 | 0.1 | 5 | 0.75 | 0.017 |
| 1.0 | 0.1 | 20 | 1.07 | 0.010 |
| 1.0 | 0.5 | 5 | 1.04 | 0.014 |
| 1.0 | 0.5 | 20 | 1.06 | 0.011 |

A late statement can count for anywhere from 0.75 to about 195 early statements. Two factors set ρ: the replay fraction, and the phase-2 learning budget (lr × epochs). Without replay, beliefs collapse onto the late data. For entities with m = 16, the mean p(a) is 0.448 under joint training and 0.006 after the strongest late update. Even a single late statement (m = 1) moves the mean p(a) from 0.695 (joint) to 0.132. With full replay (r = 1), order stops mattering once phase 2 is long enough (ρ ≈ 1.04–1.07). With a short, low-lr phase 2, ρ = 0.75 < 1: the late evidence has not yet been fully absorbed, which matches the pre-convergence part of Prop. 2.

Late updates also move beliefs about entities that received no new data. Mean drift is 0.13–0.20 without replay and 0.09–0.14 with 10% replay, against 0.010 for joint training. This is the shared-parameter channel of Sec. 5.1 working in reverse.

**Replay limit (Table 3, `summary.json` key `e2b`).**

| r | 1/r | ρ (5 ep) | ρ (20 ep) | ρ (100 ep) | MAE of replay-count law (100 ep) |
|---|---|---|---|---|---|
| 0.1 | 10 | 8.18 | 11.83 | 12.35 | 0.012 |
| 0.3 | 3.33 | 3.25 | 3.80 | 3.75 | 0.013 |
| 0.5 | 2 | 2.07 | 2.17 | 2.16 | 0.007 |

As phase 2 converges, ρ settles 8–24% above 1/r. The direction of this excess is what the convexity remark under Prop. 2 predicts. The belief law that uses each entity's *actual* replay counts, (n_a^rep + κπ)/(n^rep + m + κ), predicts the converged beliefs with mean absolute error 0.007–0.013. The equivalent MAE at 5 epochs is 0.019–0.064. So the tabular prediction of Prop. 2 holds for the MLP once late training converges. Fig. 2 (`results/fig2_recency.png`) plots both panels.

### 5.3 Attribution against retraining (E3)

**Ground truth.** Full-retraining noise is small relative to the effects: SD of log p(a_e) is 0.023 in regime A and 0.100 in regime B. In regime A, the mean true contribution of the late group is −0.415 and of the own group +0.337. In regime B these grow to −1.879 and +0.832. The neighbour group's effect is near the noise floor in both regimes (mean |effect| 0.017 in A, 0.104 in B), so we do not interpret per-pair neighbour results. The ratio |late|/|own| of group-mean effects is 1.23 in A and 2.22 in B. The training history alone roughly doubles the relative weight of the same statements.

**Method accuracy (Table 4, `summary.json` key `e3`).** Pearson and Spearman correlations are over all 60 pairs. "Late/own ratio" is |mean late| / |mean own| of each method's scores; the true values are 1.23 (A) and 2.22 (B).

| method | A: Pearson | A: Spearman | A: late/own | B: Pearson | B: Spearman | B: late/own |
|---|---|---|---|---|---|---|
| count law, order-blind (ρ=1) | 0.997 | 0.976 | 1.26 | 0.835 | 0.827 | 1.26 |
| count law, order-aware (ρ from E2) | 0.997 | 0.976 | 1.26 | **0.891** | **0.861** | 3.50 |
| GradDot (final θ) | 0.930 | 0.949 | 1.36 | 0.619 | 0.757 | 0.158 |
| influence function (GGN) | 0.991 | 0.968 | 1.45 | 0.323 | 0.802 | 0.091 |
| TracIn | 0.862 | 0.930 | 1.11 | 0.466 | 0.762 | 0.110 |

In the order-free regime all methods do well. The influence function correlates 0.991 with retraining and orders pairs within the late and own groups well (within-group Spearman 0.965 and 0.931). In regime B the gradient-based methods reverse the relative importance of the two groups. They give the late statements about one tenth of the credit given to the own statements (ratios 0.09–0.16), when the late statements in fact had about twice the effect. Every method still gets the *sign* of 95% of the late/own pairs right; the failure is in magnitude, which is what Prop. 3 predicts. Spearman correlations stay moderate (0.76–0.80) because sign carries most of the rank information. Pearson collapses for the influence function (0.323). TracIn, despite seeing the trajectory, does no better than GradDot on the late/own ratio (0.110). Within the late group, GradDot and TracIn rank targets *inversely* to the truth (Spearman −0.51 and −0.41), consistent with the saturation failure of Prop. 3(iii). The order-aware count law has the highest correlation in regime B (0.891). It overshoots the late/own ratio (3.50 against 2.22), which we discuss in Sec. 6. Fig. 3 (`results/fig3_attribution.png`) shows the scatter plots.

**Checking Proposition 3 on the MLP (`results/check_prop3.json`).** For each target we compare the closed-form per-statement credit ratios, evaluated at the trained model's own p, with the ratios observed in the E3 scores (|score|/group size). Table 5 gives medians over the 20 targets.

| regime | mean p_a | IF ratio: predicted / observed | GradDot ratio: predicted / observed | true ratio (retrain) | true / IF |
|---|---|---|---|---|---|
| A | 0.527 | 1.212 / 1.236 | 1.279 / 1.281 | 0.946 | 0.77 |
| B | 0.145 | 0.162 / 0.165 | 0.177 / 0.175 | 3.422 | 15.3 |

The tabular formulas predict the MLP's influence and GradDot ratios almost exactly. The log-scale Pearson correlation across targets is 1.00 for IF in both regimes, and 1.00 (A) and 0.999 (B) for GradDot. So in this network the static methods behave as the closed-form analysis says. The decisive quantity is the last column. In regime B the true per-statement ratio exceeds the influence-function ratio by a median factor of 15.3. Prop. 3 says this factor should be ρ, and E2 measured ρ = 13.1 for this condition on the same seed. In regime A the factor is 0.77 rather than 1. We attribute the gap to removing whole groups (up to 16 statements), which is not a first-order perturbation.

## 6 Discussion

### 6.1 What the results say about how data shapes beliefs

In this setting, a belief is a weighted count with a learned prior. Three things determine it: (a) how many statements support each answer, (b) a prior built from *similar* entities' data, whose strength κ is set by regularisation and training length, and (c) a weight on each statement that depends on *when* it was seen, summarised by ρ. Items (a) and (b) generalise the frequency effects documented in large LMs (Kandpal et al., 2023; Razeghi et al., 2022) and the forgetting dynamics of Chang et al. (2024). Item (c) explains why the same corpus can produce very different beliefs under different curricula. With no replay, a single late statement moved an entity's belief further than its whole earlier history (Sec. 5.2). Preferences fit the same framework: a choice distribution learned by cross-entropy is formally the same object as a factual belief. We did not run a separate preference experiment, and pairwise or RL-based preference training would need its own analysis.

### 6.2 What the results say about attribution

Prop. 3 says that static attribution methods answer a counterfactual about an order-free world. When the true training history reweighted evidence, their credit assignment is off by the reweighting factor. This factor is a property of the history, not of θ_final, and Table 5 shows it is large (about 15× here). This sharpens the observations of Bae et al. (2022) and Schioppa et al. (2023): we can name *which* quantity is lost and how large the error is. It also gives quantitative support to trajectory-aware methods (Bae et al., 2024; Wang et al., 2025). TracIn's failure is instructive. Seeing the trajectory is not enough; a method must also model how later training overwrites earlier contributions. TracIn's additive first-order sum cannot.

A practical consequence: if a fine-tuned model holds a belief because of a small late dataset, influence-function rankings computed on the final model will tend to blame the large early corpus. In Table 4 they credit the late data at about one tenth of the own data, though its true effect was about twice as large. Audits that use static attribution to answer "which data made the model believe X" after multi-stage training should report the training-history caveat, or estimate ρ.

The order-aware count law is the best predictor here, but it is not a general attribution method. It needs to know which statements bear on which belief, and it has two scalars calibrated in the same toy world. Its overshoot of the late/own ratio (3.50 against 2.22) has a likely source. A single ρ fitted across entities with m from 1 to 16 cannot capture that removing many late statements at once is non-linear: the remaining late statements absorb part of the lost effect. We report the law as evidence that the structure of Props. 1–3 is right, not as a tool.

### 6.3 A pre-registered protocol for language models

The predictions transfer to open-checkpoint LMs, such as the Pythia suite (Biderman et al., 2023), whose released checkpoints and fixed data order allow controlled continued training. Protocol:

1. Create fictional entities with K-way attributes. Write n statements per entity with majority fraction q, in paraphrased templates (following Allen-Zhu & Li (2024), with augmentation so that knowledge is extractable).
2. Continue-pretrain a 70M–410M model on them (phase 1). Then train phase 2 on m contradicting statements plus a replay fraction r ∈ {0, 0.1, 0.3, 1} of phase-1 data, at several learning-rate budgets.
3. **P1:** the belief, read out as answer-token probability, fits Eq. (1), with κ increasing in weight decay and with a cluster prior beating a uniform prior when entities share descriptors.
4. **P2:** ρ → 1/r as phase 2 converges; ρ → ∞ for r = 0.
5. **P3:** for the smallest model, where leave-group-out retraining of phase 2 is affordable, EK-FAC influence (Grosse et al., 2023) under-credits late statements by a factor close to the measured ρ. A trajectory-aware method (SOURCE; Bae et al., 2024) should reduce the gap.

Falsification: P2 fails if ρ does not approach 1/r within 25% after phase 2 converges on held-out entities. P3 fails if the ratio of true to influence credit is not monotone in ρ across conditions.

## 7 Limitations

- **Toy scale.** The model has 9,482 parameters. Entities are atomic IDs plus a cluster ID, and statements are (entity, value) pairs, not text. Real LMs learn from paraphrased, compositional text, and knowledge storage and extraction can differ (Allen-Zhu & Li, 2024). We ran no experiment on any language model. The protocol in Sec. 6.3 is untested.
- **The propositions are for the tabular model.** Props. 1–3 are exact only when each entity has free logits. For the MLP we verify them empirically. The match is very close for Prop. 3 (Table 5) and close at convergence for Prop. 2. Eq. (1) is a fitted description, not a theorem.
- **Small number of seeds and targets.** E1 and E2 use two world seeds. E3 uses one world, 20 targets and 60 pairs per regime, with a single retraining per pair. Neighbour-group effects are at the noise floor and are not interpreted. We report no confidence intervals for the E3 correlations.
- **ρ is calibrated, not predicted, in E3.** The order-aware count law uses ρ measured in E2 for the same configuration and seed. That is a fair test of whether the *structure* of the law is right, but it is not an out-of-sample prediction of ρ. Prop. 2 predicts ρ only in the converged limit.
- **Attribution baselines are partial.** We did not evaluate SOURCE, data value embedding, datamodels or TRAK. The first two are designed for exactly the multi-stage failure we document. Our IF uses a damped Gauss–Newton Hessian with CG on the full parameter vector; EK-FAC and other approximations might behave differently in magnitude. Prop. 3 suggests the factor-ρ error would remain.
- **Optimiser.** We use plain SGD with linear decay. Adam-family optimisers and warmup/cosine schedules change the effective weight of late data. We expect them to change ρ's value, not its existence, but we did not test this.
- **Preferences** are covered only through the formal equivalence of choice distributions to beliefs. Preference learning from pairwise comparisons or RL was not studied.

## 8 Conclusion

In a controlled setting where exact retraining is possible, a model's belief behaves like a weighted count of the statements it was trained on. It is shrunk toward a prior learned from similar entities, with a weight on each statement that depends on when the statement was seen. The recency multiplier ρ summarises that weight. It is predictable in the converged limit (ρ → 1/r under replay fraction r), and it can be large. Static attribution methods recover the counts but not the weights. We proved and confirmed that their credit for late versus early evidence is off by exactly the factor ρ. Any account of how training data shapes a model's beliefs, and any audit that attributes a belief to data after multi-stage training, needs to estimate ρ or use methods that model the training trajectory.

## References

Akyürek, E., Bolukbasi, T., Liu, F., Xiong, B., Tenney, I., Andreas, J., & Guu, K. (2022). Towards tracing knowledge in language models back to the training data. *Findings of the Association for Computational Linguistics: EMNLP 2022*, 2429–2446. https://aclanthology.org/2022.findings-emnlp.180

Allen-Zhu, Z., & Li, Y. (2024). Physics of language models: Part 3.1, knowledge storage and extraction. *Proceedings of the 41st International Conference on Machine Learning (ICML)*, PMLR 235:1067–1077. arXiv:2309.14316.

Bae, J., Ng, N., Lo, A., Ghassemi, M., & Grosse, R. (2022). If influence functions are the answer, then what is the question? *Advances in Neural Information Processing Systems 35 (NeurIPS 2022)*. arXiv:2209.05364.

Bae, J., Lin, W., Lorraine, J., & Grosse, R. (2024). Training data attribution via approximate unrolling. *Advances in Neural Information Processing Systems 37 (NeurIPS 2024)*. arXiv:2405.12186.

Betley, J., et al. (2025). Emergent misalignment: Narrow finetuning can produce broadly misaligned LLMs. *Proceedings of the 42nd International Conference on Machine Learning (ICML)*, PMLR 267. arXiv:2502.17424.

Biderman, S., Schoelkopf, H., Anthony, Q., Bradley, H., O'Brien, K., et al. (2023). Pythia: A suite for analyzing large language models across training and scaling. *Proceedings of the 40th International Conference on Machine Learning (ICML)*, PMLR 202:2397–2430. arXiv:2304.01373.

Chang, H., Park, J., Ye, S., Yang, S., Seo, Y., Chang, D.-S., & Seo, M. (2024). How do large language models acquire factual knowledge during pretraining? *Advances in Neural Information Processing Systems 37 (NeurIPS 2024)*. arXiv:2406.11813.

Cloud, A., et al. (2025). Subliminal learning: Language models transmit behavioral traits via hidden signals in data. arXiv:2507.14805.

Elazar, Y., Kassner, N., et al. (2022). Measuring causal effects of data statistics on language model's 'factual' predictions. arXiv:2207.14251.

Gekhman, Z., Yona, G., Aharoni, R., Eyal, M., Feder, A., Reichart, R., & Herzig, J. (2024). Does fine-tuning LLMs on new knowledge encourage hallucinations? *Proceedings of the 2024 Conference on Empirical Methods in Natural Language Processing (EMNLP)*, 7765–7784. https://aclanthology.org/2024.emnlp-main.444

Grosse, R., et al. (2023). Studying large language model generalization with influence functions. arXiv:2308.03296.

Ilyas, A., Park, S. M., Engstrom, L., Leclerc, G., & Madry, A. (2022). Datamodels: Understanding predictions with data and data with predictions. *Proceedings of the 39th International Conference on Machine Learning (ICML)*, PMLR 162:9525–9587.

Kandpal, N., Deng, H., Roberts, A., Wallace, E., & Raffel, C. (2023). Large language models struggle to learn long-tail knowledge. *Proceedings of the 40th International Conference on Machine Learning (ICML)*, PMLR 202:15696–15707.

Kirkpatrick, J., et al. (2017). Overcoming catastrophic forgetting in neural networks. *Proceedings of the National Academy of Sciences*, 114(13), 3521–3526. https://doi.org/10.1073/pnas.1611835114

Koh, P. W., & Liang, P. (2017). Understanding black-box predictions via influence functions. *Proceedings of the 34th International Conference on Machine Learning (ICML)*, PMLR 70:1885–1894.

Krasheninnikov, D., Krasheninnikov, E., Mlodozeniec, B., Maharaj, T., & Krueger, D. (2024). Implicit meta-learning may lead language models to trust more reliable sources. *Proceedings of the 41st International Conference on Machine Learning (ICML)*, PMLR 235:25534–25559.

McCloskey, M., & Cohen, N. J. (1989). Catastrophic interference in connectionist networks: The sequential learning problem. *Psychology of Learning and Motivation*, 24, 109–165.

Park, S. M., et al. (2023). TRAK: Attributing model behavior at scale. *Proceedings of the 40th International Conference on Machine Learning (ICML)*, PMLR 202. arXiv:2303.14186.

Pruthi, G., Liu, F., Kale, S., & Sundararajan, M. (2020). Estimating training data influence by tracing gradient descent. *Advances in Neural Information Processing Systems 33 (NeurIPS 2020)*. arXiv:2002.08484.

Razeghi, Y., Logan IV, R. L., Gardner, M., & Singh, S. (2022). Impact of pretraining term frequencies on few-shot numerical reasoning. *Findings of the Association for Computational Linguistics: EMNLP 2022*, 840–854. https://aclanthology.org/2022.findings-emnlp.59

Santurkar, S., Durmus, E., Ladhak, F., Lee, C., Liang, P., & Hashimoto, T. (2023). Whose opinions do language models reflect? *Proceedings of the 40th International Conference on Machine Learning (ICML)*, PMLR 202:29971–30004.

Schioppa, A., Filippova, K., Titov, I., & Zablotskaia, P. (2023). Theoretical and practical perspectives on what influence functions do. *Advances in Neural Information Processing Systems 36 (NeurIPS 2023)*. arXiv:2305.16971.

Wang, J. T., Song, D., Zou, J., Mittal, P., & Jia, R. (2025). Capturing the temporal dependence of training data influence. *International Conference on Learning Representations (ICLR 2025)*. arXiv:2412.09538.

Zucchet, N., Bornschein, J., Chan, S., Lampinen, A., Pascanu, R., & De, S. (2025). How do language models learn facts? Dynamics, curricula and hallucinations. *Conference on Language Modeling (COLM 2025)*. arXiv:2503.21676.
