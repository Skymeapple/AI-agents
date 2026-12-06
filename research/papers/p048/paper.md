# Mirage at the Metric, Real at the Item: Separating Metric, Mechanism and Aggregation in Emergent Abilities

**Target venue:** NeurIPS 2027 (Main Track)

## Abstract

Are the emergent abilities of language models real, or are they produced by the metric? The debate has mostly asked whether sharp jumps in accuracy survive when a continuous metric replaces a discontinuous one. We argue that this framing mixes up three separate things: the *metric transform*, the *learning mechanism* behind each evaluation item, and the *aggregation* of items into one benchmark score. Our first result is an exact identity that needs no independence assumption. The probability that temperature-1 sampling produces an item's full correct answer (sampled exact match, SEM) satisfies ln(−ln SEM) = ln L + ln CE, where CE is the teacher-forced per-token cross-entropy and L the answer length. Under a power law in CE, this identity has two consequences. The 10–90% width of the SEM curve on a log-compute axis is fixed at 3.084/α, whatever L is. Longer answers only move the transition later, by (ln L)/α. So the exact-match transform settles the *shape* and *location* of a transition completely, given CE. Whether CE itself is forecastable is a separate, empirical question about mechanism. Second, we propose three diagnostics computed from item-level log-probabilities across checkpoints. The first is the drop concentration D, the largest fraction of the log-CE decrease that happens within one doubling of compute. D has reference values ln2/R for a power law, about 1/2 for exponential convergence and near 1 for a plateau followed by a cliff. The second is the forecast error ε, which measures how far a local power-law extrapolation misplaces the emergence point. The third is the dispersion ratio, the spread of item transition points relative to the width of a single item's transition. We validate the diagnostics on five synthetic regimes with known ground truth. Third, we train 15 small transformers on CPU across two tasks. On multi-query associative recall, all 512 items cross together: the dispersion ratio is 0.03–0.24 and the item-level D is 0.94–0.96. The continuous metric is itself non-forecastable: a power law fitted just before onset misplaces the emergence point by 3.7–6.9 nats of compute, a factor of 41–959. On Zipf-weighted memorisation of random codes, individual items also transition fast (median D 0.50–0.65, close to the exponential reference). However, their transition points are spread out and ordered by training frequency (Spearman ρ between −0.80 and −0.84), so the aggregate curve rises gradually (dispersion ratio 1.05–1.32). Our answer to the question is therefore conditional. The mirage account is exactly right about what the metric does. Item-level transitions are real even under a proper continuous metric. Benchmark-level emergence that survives a change of metric requires items to be *synchronised*, as they are when one shared mechanism serves every item. We give a pre-registered protocol for testing this on public checkpoint suites.

## 中文摘要

语言模型的"涌现能力"是真实现象，还是度量方式造成的假象？现有争论大多在问：把不连续度量换成连续度量之后，陡峭的跃升是否依然存在。本文认为这种提问混淆了三件事：度量变换、单个评测条目背后的学习机制，以及把多个条目汇总成一个基准分数的聚合方式。第一，我们给出一个不依赖独立性假设的精确恒等式。记采样精确匹配 SEM 为温度为 1 时采样得到完整正确答案的概率，则 ln(−ln SEM) = ln L + ln CE，其中 CE 是教师强制下的逐 token 交叉熵，L 是答案长度。若 CE 服从幂律，SEM 曲线在对数算力轴上的 10–90% 宽度恒为 3.084/α，与 L 无关；L 只把转变点推后 (ln L)/α。因此，给定 CE，精确匹配变换就完全决定了转变的形状和位置；CE 本身能否被外推预测，则是关于学习机制的另一个经验问题。第二，我们提出三个基于条目级对数概率轨迹的诊断量。一是"下降集中度"D，即 log-CE 的总下降量中落在任意一次算力翻倍区间内的最大比例；它的参照值分别为：幂律 ln2/R，指数收敛约 1/2，"平台后断崖"接近 1。二是"外推误差"ε，即用局部幂律外推时对涌现点的错判程度。三是"离散比"，即各条目转变点的分散程度与单个条目转变宽度之比。我们在五种已知真值的合成情形上验证了这三个诊断量。第三，我们在 CPU 上训练了 15 个小型 Transformer，覆盖两个任务。在多查询联想回忆任务中，512 个条目几乎同时完成转变（离散比 0.03–0.24，条目级 D 为 0.94–0.96）；连续度量本身也无法外推：在起始点之前拟合的幂律会把涌现点错判 3.7–6.9 个自然对数单位的算力，相当于 41–959 倍。在按 Zipf 频率采样的随机编码记忆任务中，单个条目同样转变很快（D 中位数 0.50–0.65，接近指数收敛的参照值），但各条目的转变点很分散，并按训练频率排序（Spearman ρ 在 −0.80 到 −0.84 之间），因此汇总曲线是平缓上升的（离散比 1.05–1.32）。所以我们的回答是有条件的：在度量的作用上，"假象"说完全正确；在条目层面，即使用恰当的连续度量，转变也是真实的；而换了度量后仍然存在的基准级涌现，需要各条目"同步"，即由同一个共享机制同时支撑所有条目。最后，我们给出一套可在公开检查点模型上执行的预注册检验方案。

## 1 Introduction

Wei et al. (2022) defined an emergent ability as one that is "not present in smaller models but is present in larger models", and so cannot be predicted by extrapolating the performance of smaller models. They documented dozens of such abilities on BIG-bench (Srivastava et al., 2022) and other suites. Schaeffer, Miranda and Koyejo (2023) replied that many of these jumps are produced by the researcher's choice of metric. Exact match and multiple-choice accuracy deform smooth per-token improvements nonlinearly or discontinuously, and the jumps fade under continuous metrics. Later work has gone both ways. Du et al. (2024) report that abilities appear once pre-training loss crosses a threshold, and that this happens under continuous metrics too. Hu et al. (2024) find that higher-resolution evaluation makes some tasks predictable but leaves an "accelerated emergence" that standard scaling functions cannot fit. Zhao et al. (2025) show that sharp breakthroughs can come from bimodal outcomes across random seeds, a pattern that persists under continuous loss metrics. Mechanistic studies keep finding abrupt changes inside single training runs: induction heads (Olsson et al., 2022), grokking (Power et al., 2022; Nanda et al., 2023) and percolation-like transitions on formal languages (Lubana et al., 2024). Other work shows that smooth aggregate scaling can be built from many discrete pieces (Michaud et al., 2023; Nam et al., 2024).

We think the debate stalls because "is emergence real?" collapses three questions into one:

1. **Metric.** Given the model's per-token probabilities of the correct answer, how much of the transition's shape is fixed by the transform to exact match or accuracy?
2. **Mechanism.** For a single evaluation item, does the continuous quantity itself, the log-probability of the correct answer, change smoothly with scale (a power law), quickly (exponential convergence), or with a plateau followed by a cliff?
3. **Aggregation.** When item-level curves are averaged into one benchmark number, do the items move together (synchronised) or at different scales (dispersed)?

Each question has a different answer, and each answer can be measured. This paper makes them precise and measures them in controlled settings where the ground truth is known.

**Contributions.**

- **An exact identity for the metric step (Section 3.1).** Sampled exact match and teacher-forced cross-entropy are linked by ln(−ln SEM) = ln L + ln CE. Unlike p^L-style arguments, this holds without any assumption that tokens are independent. If CE follows a power law with exponent α in compute, the SEM curve on a log-compute axis has a 10–90% width of exactly G/α with G = ln(ln10/ln(10/9)) ≈ 3.084, *independent of answer length L*. Its midpoint moves by (ln L)/α. We check this numerically to six decimal places. In the power-law regime, then, the metric transform cannot make a transition sharper on a log axis. It moves the transition and creates a long floor at zero.
- **Three diagnostics for the mechanism and aggregation steps (Sections 3.2–3.4).** These are the drop concentration D, the operational forecast error ε of the emergence point (a direct formalisation of Wei et al.'s "cannot be predicted by extrapolation"), and the dispersion ratio. D has closed-form reference values for power-law, exponential-in-compute and plateau-cliff trajectories. We validate all three on five synthetic regimes and report where they fail (Section 5.1).
- **A controlled experiment that separates the three questions (Sections 4–5).** We train 15 small transformers on CPU and log item-level teacher-forced log-probabilities at about 60–96 checkpoints per run. Multi-query associative recall (MQAR) shows synchronised plateau-cliff transitions that are non-forecastable *in the continuous metric*. Zipf memorisation shows fast but dispersed item-level transitions whose order follows training frequency, and its aggregate curve rises gradually and is far more forecastable.
- **A conditional answer and a pre-registered test (Section 6).** The mirage account is exactly right about what the metric does, but it does not show that the underlying change is smooth. We state falsifiable predictions for public checkpoint suites such as Pythia (Biderman et al., 2023), together with a concrete protocol.

We do not claim that our toy results transfer to large language models. They show that the three questions can come apart and that the proposed measurements separate them.

## 2 Related Work

**Emergence and its critics.** Wei et al. (2022) catalogued emergent abilities across model families. Ganguli et al. (2022) earlier described the combination of predictable loss and unpredictable specific capabilities. BIG-bench (Srivastava et al., 2022) reported that tasks with "breakthrough" behaviour tend to involve multi-step reasoning, while smoothly improving tasks tend to involve knowledge or memorisation. Schaeffer et al. (2023) attributed apparent emergence to nonlinear or discontinuous metrics and supported this with a BIG-bench meta-analysis and with vision experiments. Schaeffer et al. (2025) traced the poor predictability of multiple-choice benchmarks to a chain of transformations from negative log-likelihood to accuracy, which depends on how probability mass is spread over incorrect choices. Our identity (Section 3.1) is a precise, independence-free version of the generative case of this argument, and it adds the observation that the transition width does not depend on L. Berti et al. (2025) survey the definitions and conditions of emergence. They note that the definitions are inconsistent, which is part of why we use an operational, forecast-based definition.

**Emergence that survives continuous metrics.** Du et al. (2024) relate emergence to pre-training loss thresholds and report it under continuous metrics too. Hu et al. (2024) introduce PassUntil, an evaluation with in principle unlimited resolution, and find both predictable scaling and accelerated emergence. Wu and Lo (2024) split questions by difficulty and find U-shaped and inverted-U scaling whose combination produces emergence. Snell et al. (2024) predict emergence points by fine-tuning smaller models. Zhao et al. (2025) attribute breakthroughs to seed-level bimodality, which persists under continuous metrics; we see the same seed dependence at our smallest MQAR width (Section 5.2). Our contribution relative to these works is the explicit three-way decomposition. We also give item-level statistics with closed-form references, which tell exponential-in-compute item learning (fast, but trivial) apart from plateau-cliff learning.

**Mechanistic accounts of abrupt learning.** Induction heads form in a sudden phase change that coincides with a jump in in-context learning (Olsson et al., 2022). Grokking produces late, abrupt generalisation (Power et al., 2022), which turns out to rest on gradual amplification of a structured circuit (Nanda et al., 2023). SGD on sparse parities makes "hidden progress" that loss and error metrics do not show (Barak et al., 2022). Lubana et al. (2024) model emergence on a formal language as percolation. Okawa et al. (2023) show that compositional abilities emerge multiplicatively from their component concepts. Arora and Goyal (2023) derive the emergence of complex skills from scaling laws combined with random-graph arguments. We use MQAR (Arora et al., 2024) as a task that needs a shared retrieval mechanism, in the spirit of induction-head tasks.

**Aggregation of discrete pieces.** The quantization model (Michaud et al., 2023) derives power-law loss curves from many discrete "quanta" learned in order of frequency. Nam et al. (2024) solve a multitask sparse-parity model in which skills emerge sigmoidally while the aggregate follows scaling laws. Our memorisation task is a minimal instance of this: each item is a "quantum" with its own frequency. The dispersion ratio puts a number on how much aggregation hides item-level transitions.

**Scaling laws.** Loss falls as a power law in parameters, data and compute (Kaplan et al., 2020). We use the power law as the null shape for the continuous metric, while noting that real training curves can deviate from it without any "emergence".

## 3 Theory and Diagnostics

**Setup.** An evaluation item i has prompt x_i and correct answer y_i = (y_i1, …, y_iL). Let s denote the scale on a log axis, s = ln C, where C is training compute (or parameters). The model at scale s assigns teacher-forced probabilities p_ij(s) = P_s(y_ij | x_i, y_i,<j). We define

- per-token cross-entropy CE_i = −(1/L) Σ_j ln p_ij, which is a proper continuous metric;
- sampled exact match SEM_i = Π_j p_ij, the probability that temperature-1 ancestral sampling produces y_i exactly;
- greedy exact match GEM_i = Π_j 1[argmax p(· | x_i, y_i,<j) = y_ij]. This is 1 exactly when greedy decoding reproduces y_i, because if every teacher-forced argmax is correct, greedy decoding follows the teacher-forced path.

### 3.1 The metric step is an exact, invertible transform

**Proposition 1 (exact linearisation).** For every item and every scale, ln(−ln SEM_i) = ln L + ln CE_i. This follows from the definitions, since ln SEM_i = Σ_j ln p_ij = −L·CE_i. No independence between positions is assumed, because the p_ij are conditional probabilities. Consequences:

(a) SEM_i ≥ 1/2 if and only if CE_i ≤ ln2/L.

(b) The scale interval over which SEM_i rises from 0.1 to 0.9 is exactly the interval over which ln CE_i falls by G = ln(ln10 / ln(10/9)) ≈ 3.084 nats.

(c) If ln CE_i(s) = a − αs (a power law in compute), the SEM_i curve is a Gumbel-type sigmoid in s with 10–90% width G/α, *for every L*. Its midpoint is s_50 = (a − ln(ln2/L))/α, which shifts by ln(L)/α.

*Numerical check (code: `sim.py`; results: `results/sim_summary.json`, key `prop1`).* For α ∈ {0.25, 0.5, 1} and L ∈ {1, 4, 16, 64}, the measured widths equal G/α (12.3376, 6.1688 and 3.0844) and the measured midpoints equal the predicted s_50, both to at least six significant digits.

*Interpretation.* Under a power law, exact match is no sharper than CE on a log-compute axis. It is the same curve passed through the fixed map CE ↦ exp(−L·CE). What the transform does create is a long flat floor at 0 before the transition, and a dependence of the transition's location on L. So the metric account explains the *appearance* and *location* of a jump, and given CE it explains them completely. What it cannot settle is whether CE itself follows a forecastable trend. Proposition 1 turns "is emergence a mirage?" into "is CE_i(s), the continuous metric, forecastable?", which is a question about mechanism. Greedy exact match is not a function of CE and can be sharper than SEM: it thresholds the probability margins rather than integrating them. We measure this gap empirically.

### 3.2 Mechanism: drop concentration D

For a trajectory ln CE(s) observed on [s_0, s_1] with R = s_1 − s_0, take the running-minimum envelope. Let D be the largest fraction of the total log-CE drop that falls within any window of width Δ = ln 2, that is, one doubling of compute. We start the window at the first checkpoint where CE ≤ ln V + 0.1, with V the size of the answer alphabet, so that the window begins once the model has learned the output type. We end it at the first checkpoint where CE ≤ 0.01, so that late "clean-up" does not count. We also report the normalised form E = D/(Δ/R).

**Proposition 2 (reference values of D).** (i) Power law, ln CE = a − αs: D = Δ/R, so E = 1. (ii) Exponential convergence in compute, ln CE = a − k·e^s, the generic behaviour of a single item fitted by gradient descent near a well-conditioned minimum: the drop rate k·e^s increases, so the largest window is the last one, and D = (1 − e^{−Δ}) / (1 − e^{−R}) = (1/2)/(1 − e^{−R}). This is at least 1/2 and tends to 1/2 as R grows. (iii) Plateau then cliff, with the cliff narrower than Δ: D → 1 − τ, where τ is the share of the drop in the slow tail.

So D ≈ 1/2 marks the "trivially fast" item-level learning that any individually fitted fact shows on a log-compute axis. Only D clearly above the exponential reference indicates the plateau-cliff signature associated with forming a new mechanism. Item-level abruptness by itself is not evidence of anything unusual. The reference that matters is exponential convergence, not a power law.

### 3.3 Operational emergence: forecast error ε

We formalise Wei et al.'s criterion as follows. A forecaster watches CE(s) up to the onset, defined as the first scale where SEM ≥ 0.05 (CE = −ln 0.05 / L). They fit ln CE = a − αs by least squares to the checkpoints in the last nat of compute before onset and predict where CE reaches ln2/L, which is where SEM = 1/2. The forecast error is ε = ŝ_50 − s_50, in nats of compute; e^ε is the multiplicative compute error. If α ≤ 0 the forecast is ε = +∞, meaning the trend predicts emergence never. Under an exact power law, ε = 0. We call a curve operationally emergent *in the continuous metric* if ε > ln 2, that is, if the local trend underestimates progress by more than a factor of 2 in compute.

### 3.4 Aggregation: dispersion ratio

A benchmark score averages items: mean SEM(s) = (1/n) Σ_i SEM_i(s). If item curves are shifted copies h(s − τ_i) of a template with width w, the aggregate is the template convolved with the distribution of τ. Its width is about w when the spread of τ is much less than w, and about the spread of τ when the spread is much greater. We define

- dispersion ratio = IQR of the item midpoints s_50,i (over items that reach SEM = 1/2) divided by the median item SEM width w;
- aggregation ratio = width of mean SEM divided by the median item SEM width (only defined when mean SEM reaches 0.9).

Large values mean that item-level transitions are hidden by averaging, which is the quantization-model picture (Michaud et al., 2023). Values below 1 mean the items are synchronised, so the aggregate inherits the item-level shape.

### 3.5 A taxonomy

| | items synchronised (dispersion ≪ 1) | items dispersed (dispersion ≳ 1) |
|---|---|---|
| **item CE power-law (D ≈ Δ/R, ε ≈ 0)** | metric-only emergence: exact match jumps, CE forecastable | metric-only, broadened aggregate |
| **item CE exponential (D ≈ 1/2)** | uniform fast learning | memorisation-like: items fast, aggregate gradual |
| **item CE plateau-cliff (D → 1, ε ≫ ln2)** | **genuine emergence that survives the metric change** | masked: items abrupt, aggregate gradual |

The mirage account corresponds to the first row. "Real" benchmark-level emergence that holds up under a proper continuous metric needs the bottom-left cell.

## 4 Experimental Setup

All experiments ran on CPU in this environment; code is in `code/` and outputs are in `results/`.

**Synthetic validation (`sim.py`).** We use 400 items, L = 6, and 64 scale points on s ∈ [0, 12], with Gaussian noise of s.d. 0.05 on ln CE and CE capped at ln 16. There are five regimes. (A) Homogeneous power law, α = 0.5, with item offsets of s.d. 0.2. (B) Homogeneous step: a logistic of width 0.15 at τ ≈ 6 (s.d. 0.1), plus a slow drift and a floor. (C) The same step with τ ~ U(2, 10). (D) Power law with α_i ~ U(0.3, 0.8). (E) Exponential convergence ln CE = ln ln16 − k_i e^s with log-uniform k_i spanning four decades.

**Model.** We use a two-layer pre-LayerNorm decoder-only transformer with two heads, MLP ratio 4, learned absolute positions, AdamW (learning rate 3·10⁻³, linear warm-up over 2% of steps, no decay, no weight decay), batch size 128 and one CPU thread. The loss is computed on answer tokens only. Compute is C = 6 · N_non-embedding · tokens, and s = ln C. Width d varies over {16, 32, 64, 128}.

**Task 1: Zipf memorisation (`mem`).** There are K = 2048 keys, each mapped to a fixed random code of L = 6 tokens from an alphabet of V = 16. Training keys are sampled with probability proportional to 1/rank. The sequence is [key, SEP, a_1 … a_6]. Evaluation items are all 2048 keys. We train 6000 steps with 64 log-spaced checkpoints, at d ∈ {16, 32, 64, 128} with seed 0, plus seeds 1 and 2 at d = 32.

**Task 2: Multi-query associative recall (`mqar`; Arora et al., 2024).** The context has 8 key–value pairs (64 key tokens and 64 value tokens), followed by 4 queries. Each answer is the value bound to the queried key (L = 4, V = 64). Training uses fresh random sequences; evaluation uses 512 fixed held-out sequences. We train 2000 steps with 96 log-spaced checkpoints, at d ∈ {16, 32, 64} with seeds 0–2.

This gives 15 runs in total. The longest single run (mem, d = 128) took 361 s (`results/log_mem.txt`). At every checkpoint we store the teacher-forced log-probability and the argmax-correctness of every answer token of every item (`results/runs/*.npz`).

## 5 Results

### 5.1 The diagnostics separate the synthetic regimes

**Table 1.** Synthetic regimes (`results/sim_summary.json`). D: drop concentration, median over items or of the aggregate mean CE. The power-law reference for these windows (R ≈ 11–12) is about 0.06. ε: forecast error in nats.

| regime | item D (median) | agg. D | item frac. ε>ln2 | agg. ε | agg. SEM width | dispersion ratio | aggregation ratio |
|---|---|---|---|---|---|---|---|
| A power law, homog. | 0.086 | 0.062 | 0.23 | −0.004 | 6.26 | 0.09 | 1.02 |
| B step, homog. | 0.685 | 0.705 | 1.00 | 1.155 | 0.61 | 0.19 | 1.14 |
| C step, dispersed | 0.687 | 0.459 | 1.00 | 2.150 | 6.24 | 7.27 | 11.72 |
| D power law, dispersed | 0.094 | 0.069 | 0.23 | −0.143 | 7.72 | 0.51 | 1.48 |
| E exponential, dispersed | 0.500 | 0.315 | 0.90 | 1.644 | 7.54 | 4.74 | 7.83 |

Item-level D sorts the three mechanism types as Proposition 2 predicts. Power laws give 0.086–0.094, close to the noisy power-law reference. Exponential items give 0.500, the exponential reference. Steps give about 0.69; this is below 1 because the slow drift and floor carry part of the total drop. The dispersion and aggregation ratios separate synchronised regimes (A, B, D: 0.09–0.51 and 1.02–1.48) from dispersed fast-item regimes (C, E: 4.7–7.3 and 7.8–11.7). In C and E the aggregate SEM rises gradually (width 6.2–7.5) even though the median item width is only 0.53–0.96.

Two failure modes are worth stating. (i) Item-level ε is noisy: with ln-CE noise of s.d. 0.05 and a one-nat look-back, 23% of items in the pure power-law regimes still give ε > ln 2. Item-level forecasts should therefore be read as distributions, not per-item verdicts, and D is the more robust item-level statistic. (ii) The aggregate ε is not a pure synchrony test. The mean CE of dispersed fast items is not a power law (aggregate D of 0.32–0.46 in C and E), so ε > ln 2 there too, although the aggregate SEM looks smooth. A "continuous metric" is therefore not one object: mean CE, the log of mean CE and mean SEM can each give a different verdict about smoothness. The dispersion ratio is the statistic that separates C and E from B.

### 5.2 Associative recall: synchronised, non-forecastable transitions in the continuous metric

**Table 2.** MQAR runs that learned the task (`results/summary.json`, `by_config`; mean with min–max over 3 seeds).

| d | item D (median) | agg. D (power-law ref.) | agg. ε (nats) | dispersion ratio | aggregation ratio | agg. SEM width | agg. greedy-EM width |
|---|---|---|---|---|---|---|---|
| 32 | 0.954 (0.937–0.963) | 0.957 (0.21–0.26) | 5.41 (4.71–5.94) | 0.17 (0.09–0.24) | 1.22 (1.17–1.26) | 0.136 (0.101–0.175) | 0.072 (0.053–0.087) |
| 64 | 0.948 (0.937–0.955) | 0.952 (0.25) | 4.86 (3.72–6.87) | 0.08 (0.03–0.11) | 1.12 (1.115–1.123) | 0.096 (0.081–0.110) | 0.075 (0.048–0.089) |

In all six runs at d ∈ {32, 64}, every one of the 512 items has D > 0.75 (`item_frac_D_gt_075` = 1.0). The median item D of 0.94–0.96 is far above the exponential reference of about 0.5. CE stays near the chance level of ln 64 ≈ 4.16 for most of training and then falls by several nats within less than one doubling of compute (Figure `results/fig_mqar.png`). The items are synchronised: the IQR of item midpoints is 0.003–0.033 nats (`item_s50_iqr`), and the aggregation ratio is close to 1. The decisive number is the forecast error of the *continuous* aggregate metric. A power law fitted to the last nat before onset has a positive slope, α = 0.40–0.67 (`agg_alpha_pre_onset`), so CE is slowly falling, which is consistent with the hidden-progress picture of Barak et al. (2022). Extrapolated, that slope puts the emergence point 3.72–6.87 nats too late, an error of a factor of 41 to 959 in compute. Item-level forecasts fail just as badly, with median |ε| of 5.0–6.7 nats. By the operational definition, then, MQAR emergence is not a metric artefact: it is present, and not forecastable, in the continuous metric. Proposition 1 shows that the exact-match curve adds no information beyond this.

In five of the six runs the greedy exact-match curve is narrower than the SEM curve (`agg_greedyEM_width` < `agg_SEM_width`; the exception is d = 64, seed 2, at 0.089 vs 0.081). This illustrates the additional sharpening that thresholding the margins adds on top of the probability transform.

**Model-size axis and seed dependence.** At a fixed 496 training steps (`results/table_cross_size.csv`), aggregate SEM is 0.000 at d = 16, 0.928 at d = 32 and 0.988 at d = 64. At 300 steps it is 0 for all three widths, even though CE has already fallen to 4.01, 3.38 and 2.94. At d = 16, only one of three seeds learned the task within 2000 steps. Seed 0 reached greedy EM 0.656, and the 17.8% of items that crossed SEM = 1/2 had midpoints with an IQR of 0.001 nats. Seeds 1 and 2 ended at token accuracy 0.123 and 0.136 with zero exact match. Whether the smallest model "has the ability" is therefore partly a seed lottery, in line with Zhao et al. (2025).

### 5.3 Memorisation: fast items, dispersed by frequency, gradual aggregate

**Table 3.** Zipf memorisation runs (`results/summary.json`). For d = 32 the values are the mean (min–max) over 3 seeds.

| d | items reaching SEM=½ | item D (median) | frac. items D>0.75 | dispersion ratio | Spearman(ln f, s_50) | OLS slope ds_50/d ln f | agg. D (power-law ref.) | agg. ε | final mean SEM / greedy EM |
|---|---|---|---|---|---|---|---|---|---|
| 16 | 13.6% | 0.504 | 0.005 | 1.22 | −0.826 | −0.59 | 0.422 (0.179) | n/a | 0.121 / 0.183 |
| 32 | 59.3% (55.3–62.2) | 0.625 (0.606–0.647) | 0.124 (0.105–0.151) | 1.28 (1.23–1.32) | −0.80 to −0.82 | −0.645 to −0.656 | 0.469 (0.17–0.18) | n/a | 0.445 / 0.557 |
| 64 | 99.5% | 0.639 | 0.216 | 1.21 | −0.840 | −0.69 | 0.446 (0.159) | 0.743 | 0.677 / 0.758 |
| 128 | 99.9% | 0.626 | 0.174 | 1.05 | −0.821 | −0.67 | 0.416 (0.171) | 0.407 | 0.677 / 0.750 |

Individual keys are learned fast. The median item D of 0.50–0.65 is at or a little above the exponential reference and far above the power-law reference of 0.16–0.18, and item-level power-law forecasts fail for 73–95% of items (`item_frac_eps_gt_ln2_or_inf`). So even rote memorisation of random strings produces item-level "emergence" on a log-compute axis, under a proper continuous metric. Proposition 2 explains why this is unremarkable: exponential convergence of one fitted item already gives D ≈ 1/2. Unlike MQAR, the items cross at different scales. The dispersion ratio is 1.05–1.32, roughly 4–50 times the MQAR values, and the midpoints are strongly ordered by training frequency (Spearman ρ between −0.80 and −0.84, p ≈ 0 in all six runs). If item i converged exponentially at a rate proportional to its frequency f_i, the slope of s_50 against ln f would be −1. The observed slopes of −0.59 to −0.69 are in the right direction but shallower, plausibly because of shared parameters and Adam's per-parameter normalisation; we have not tested this. The aggregate curve rises gradually (Figure `results/fig_mem.png`). Its log-CE concentration of 0.42–0.48 lies between the power-law (≈0.17) and exponential (≈0.5) references. Where the aggregate crosses the threshold within training (d = 64 and 128), the forecast errors of 0.74 and 0.41 nats are close to the ln 2 boundary and an order of magnitude smaller than MQAR's 3.7–6.9.

**Model-size axis.** At a fixed 2947 steps, mean SEM rises from 0.072 to 0.230, 0.543 and 0.683 as d goes from 16 to 128, and mean CE falls from 1.71 to 1.04, 0.28 and 0.15 (`results/table_cross_size.csv`). With only four sizes we do not fit a size-axis power law.

### 5.4 Summary of placement in the taxonomy

MQAR falls in the bottom-left cell of Section 3.5: plateau-cliff items, synchronised, with a non-forecastable continuous metric. Zipf memorisation falls in the middle-right cell: exponential-like items, dispersed by frequency, with a gradual aggregate. Neither task falls in the first row, so neither shows the pure mirage case in which CE follows a power law. In both tasks, however, Proposition 1 holds exactly. All of the exact-match behaviour, including floors, onsets and widths, is the deterministic image of the CE trajectories.

## 6 Discussion

**So, real or mirage?** The question has three parts with three answers. (1) *The metric step is a deterministic transform.* Given CE, the exact-match curve contains no further information, and under a power law the transform only creates a floor and shifts the onset by (ln L)/α. The mirage account is exactly right here. (2) *Item-level transitions are real, but their sharpness has to be judged against the right reference.* Fast item-level learning is the norm, even for memorising random strings, so item-level jumps say little on their own. The informative signal is a drop concentration well above the exponential reference, the plateau-cliff signature we see in MQAR. (3) *Benchmark-level emergence that survives a change of metric requires synchronisation.* When items share one mechanism, as all MQAR items share a retrieval circuit, they cross together and averaging keeps the jump. When items depend on separate facts or skills learned in order of frequency, averaging spreads the transitions into a gradual curve, as the quantization model predicts (Michaud et al., 2023).

On this view the dispute between Schaeffer et al. (2023) and Wei et al. (2022) is partly about which level is being described. The BIG-bench observation that breakthrough tasks tend to involve multi-step reasoning, while smooth tasks tend to involve knowledge (Srivastava et al., 2022), fits the synchrony picture. Knowledge-heavy tasks are collections of separately learned facts and should be dispersed. Tasks gated by a shared procedure should be synchronised.

**Pre-registered predictions for public checkpoint suites.** We have not run these. They follow from the framework and can be checked on Pythia (Biderman et al., 2023), which releases 154 checkpoints for each of 16 models.

- *P1 (metric).* For any generative task with exact-match scoring, the mean exact-match curve computed as mean SEM is reproduced exactly from item-level CE (Proposition 1). Any remaining gap between greedy EM and SEM comes from margin thresholding and should shrink as temperature-1 sampling is used.
- *P2 (synchrony predicts robustness).* Among tasks labelled emergent under exact match, those with a low dispersion ratio (< 0.5) will keep an aggregate continuous-metric forecast error ε > ln 2, while those with a high ratio (> 1) will have ε near 0 under mean SEM or Brier-type metrics.
- *P3 (frequency ordering).* For knowledge-type tasks, item midpoints will correlate negatively with the pre-training frequency of the relevant facts.
- *P4 (mechanism signature).* Synchronised tasks will show item-level D clearly above 1/2 in checkpoint-axis trajectories. A circuit-level change, such as the formation of an attention pattern, will coincide with the cliff, as for induction heads (Olsson et al., 2022).

*Protocol.* For each task, compute teacher-forced log-probabilities of the reference answer for every item at every checkpoint and model size. Compute D, ε and the dispersion ratio with `code/diagnostics.py`. Use bootstrap confidence intervals over items, and fix the thresholds ln 2 and 0.5 in advance. A task contradicts the framework if it has a high dispersion ratio *and* a synchronised-looking aggregate jump in mean SEM. Proposition 1 makes that combination impossible except through a change of metric.

**Relation to other mechanisms.** Seed bimodality (Zhao et al., 2025) is a third source of apparent emergence that is independent of both metric and aggregation. A cross-seed average of synchronised runs that cross at different scales is itself a dispersed mixture. Our d = 16 MQAR results show this directly. Difficulty-sliced U-shaped scaling (Wu and Lo, 2024) is a further aggregation effect, coming from opposing trends on subsets of items. Our dispersion ratio does not capture it, because it considers only items that cross the threshold.

## 7 Limitations

- **Scale and tasks.** We use tiny two-layer models (11k–926k parameters) on two synthetic tasks. The training-compute axis within runs is the main scale variable. The model-size axis has only three or four points, so we do not fit size-axis laws. Our results show that the three questions can come apart, not how often each cell occurs in real LLM benchmarks.
- **Optimisation artefacts.** We used a constant learning rate without decay. Late in training this produces loss spikes (visible in `results/fig_mem.png` and `results/fig_mqar.png`), which affect final-checkpoint values such as mem d = 64 and d = 128 final SEM. D and the dispersion ratio are computed on running-minimum envelopes or first crossings, which reduces but does not remove this effect.
- **Window choices.** D depends on the window start (CE ≤ ln V + 0.1) and floor (CE ≤ 0.01), and ε depends on the onset level (SEM = 0.05) and the one-nat look-back. We fixed these before looking at the trained runs, apart from one change: an initial start level of ln V − 0.1 truncated MQAR's chance-level plateau, so we moved it to ln V + 0.1 for both tasks and for the simulations. The thresholds (D > 0.5, ε > ln 2) are heuristics motivated by Proposition 2 and the simulations, not derived optimal tests; the D > 0.75 "cliff" summary was added after inspecting the MQAR runs.
- **Item-level noise.** Item-level ε has a 23% false-positive rate in our noisy power-law simulations. We therefore report item-level ε only as distributions.
- **Truncation.** In mem at d ≤ 32, many items never cross SEM = 1/2 within training. Item statistics are conditional on crossing, and the aggregate SEM never reaches 0.9, so the aggregation ratio is undefined; we report the dispersion ratio instead.
- **Untested explanation.** We attribute the shallower-than-−1 frequency slope in mem to shared parameters and Adam normalisation without testing it.
- **No large-model evidence.** The predictions in Section 6 are pre-registered, not tested. No GPU or LLM API was available.

## 8 Conclusion

"Are emergent abilities real or a mirage?" splits into three questions with three answers. The metric step is an exact, invertible transform, ln(−ln SEM) = ln L + ln CE. Under power-law CE it fixes the width of the transition at 3.084/α and moves its onset by (ln L)/α, so on this point the mirage account is right. Item-level learning curves are fast even for rote memorisation, and only a drop concentration well above the exponential reference indicates a plateau-cliff mechanism. Benchmark-level emergence that survives a proper continuous metric requires items to be synchronised by a shared mechanism. In controlled CPU experiments, associative recall meets all three conditions, and its continuous metric is non-forecastable by a factor of 41–959 in compute. Zipf memorisation shows fast but frequency-dispersed items and a gradual aggregate. The diagnostics are cheap to compute from item-level log-probabilities over checkpoints, and we provide a protocol for applying them to public model suites.

## References

Arora, S., Eyuboglu, S., Timalsina, A., Johnson, I., Poli, M., Zou, J., Rudra, A., & Ré, C. (2024). Zoology: Measuring and improving recall in efficient language models. *International Conference on Learning Representations (ICLR 2024)*. arXiv:2312.04927.

Arora, S., & Goyal, A. (2023). A theory for emergence of complex skills in language models. arXiv:2307.15936.

Barak, B., Edelman, B. L., Goel, S., Kakade, S., Malach, E., & Zhang, C. (2022). Hidden progress in deep learning: SGD learns parities near the computational limit. *Advances in Neural Information Processing Systems 35 (NeurIPS 2022)*. arXiv:2207.08799.

Berti, L., Giorgi, F., & Kasneci, G. (2025). Emergent abilities in large language models: A survey. arXiv:2503.05788.

Biderman, S., Schoelkopf, H., Anthony, Q., Bradley, H., O'Brien, K., et al. (2023). Pythia: A suite for analyzing large language models across training and scaling. *International Conference on Machine Learning (ICML 2023)*. arXiv:2304.01373.

Du, Z., Zeng, A., Dong, Y., & Tang, J. (2024). Understanding emergent abilities of language models from the loss perspective. *Advances in Neural Information Processing Systems 37 (NeurIPS 2024)*. arXiv:2403.15796.

Ganguli, D., et al. (2022). Predictability and surprise in large generative models. *ACM Conference on Fairness, Accountability, and Transparency (FAccT '22)*. arXiv:2202.07785.

Hu, S., et al. (2024). Predicting emergent abilities with infinite resolution evaluation. *International Conference on Learning Representations (ICLR 2024)*. arXiv:2310.03262.

Kaplan, J., McCandlish, S., Henighan, T., Brown, T. B., Chess, B., Child, R., Gray, S., Radford, A., Wu, J., & Amodei, D. (2020). Scaling laws for neural language models. arXiv:2001.08361.

Lubana, E. S., Kawaguchi, K., Dick, R. P., & Tanaka, H. (2024). A percolation model of emergence: Analyzing transformers trained on a formal language. *International Conference on Learning Representations (ICLR 2025)*. arXiv:2408.12578.

Michaud, E. J., Liu, Z., Girit, U., & Tegmark, M. (2023). The quantization model of neural scaling. *Advances in Neural Information Processing Systems 36 (NeurIPS 2023)*. arXiv:2303.13506.

Nam, Y., Fonseca, N., Lee, S. H., Mingard, C., & Louis, A. A. (2024). An exactly solvable model for emergence and scaling laws in the multitask sparse parity problem. *Advances in Neural Information Processing Systems 37 (NeurIPS 2024)*. arXiv:2404.17563.

Nanda, N., Chan, L., Lieberum, T., Smith, J., & Steinhardt, J. (2023). Progress measures for grokking via mechanistic interpretability. *International Conference on Learning Representations (ICLR 2023)*. arXiv:2301.05217.

Okawa, M., Lubana, E. S., Dick, R. P., & Tanaka, H. (2023). Compositional abilities emerge multiplicatively: Exploring diffusion models on a synthetic task. *Advances in Neural Information Processing Systems 36 (NeurIPS 2023)*. arXiv:2310.09336.

Olsson, C., Elhage, N., Nanda, N., Joseph, N., DasSarma, N., Henighan, T., et al. (2022). In-context learning and induction heads. *Transformer Circuits Thread*. arXiv:2209.11895.

Power, A., Burda, Y., Edwards, H., Babuschkin, I., & Misra, V. (2022). Grokking: Generalization beyond overfitting on small algorithmic datasets. arXiv:2201.02177.

Schaeffer, R., Miranda, B., & Koyejo, S. (2023). Are emergent abilities of large language models a mirage? *Advances in Neural Information Processing Systems 36 (NeurIPS 2023)*. arXiv:2304.15004.

Schaeffer, R., Schoelkopf, H., Miranda, B., Mukobi, G., Madan, V., Ibrahim, A., Bradley, H., Biderman, S., & Koyejo, S. (2025). Why has predicting downstream capabilities of frontier AI models with scale remained elusive? *Proceedings of the 42nd International Conference on Machine Learning (ICML 2025)*, PMLR 267. arXiv:2406.04391.

Snell, C., Wallace, E., Klein, D., & Levine, S. (2024). Predicting emergent capabilities by finetuning. arXiv:2411.16035.

Srivastava, A., et al. (2022). Beyond the imitation game: Quantifying and extrapolating the capabilities of language models. *Transactions on Machine Learning Research* (2023). arXiv:2206.04615.

Wei, J., Tay, Y., Bommasani, R., Raffel, C., Zoph, B., Borgeaud, S., Yogatama, D., Bosma, M., Zhou, D., Metzler, D., Chi, E. H., Hashimoto, T., Vinyals, O., Liang, P., Dean, J., & Fedus, W. (2022). Emergent abilities of large language models. *Transactions on Machine Learning Research*. arXiv:2206.07682.

Wu, T.-Y., & Lo, P.-Y. (2024). U-shaped and inverted-U scaling behind emergent abilities of large language models. *International Conference on Learning Representations (ICLR 2025)*. arXiv:2410.01692.

Zhao, R., Qin, T., Alvarez-Melis, D., Kakade, S., & Saphra, N. (2025). Random scaling of emergent capabilities. arXiv:2502.17356.
