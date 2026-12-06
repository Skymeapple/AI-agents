# Right by the Wrong Route: Observational Accuracy Does Not Identify the Causal Grounding of Model Self-Reports

**Target venue:** ICLR (main track; interpretability and analysis of learned representations)

## Abstract

When a model says something about itself ("I will answer B", "I am unsure", "I am thinking about X"), the statement can be produced by two different routes. It can read the internal state it describes, or it can be computed from the input by a learned model of what a system like this one usually does. Both routes can give the same answers on ordinary inputs. They come apart exactly when self-reports matter: when the internal state is not what the input would lead one to expect. We ask how far the standard evidence for introspection, which is accuracy of self-report and the advantage of self-prediction over prediction by another model, tells us which route a report uses.

We give three results. (1) In a deterministic network the internal state is a function of the input, so every reporter has an observationally identical twin that ignores the state; accuracy, calibration and any other statistic of unperturbed runs cannot separate them. (2) In a linear-Gaussian model with two routes we derive the least-squares weight on the internal route in closed form. It is the ratio of what the input route cannot explain to that quantity plus the access noise of the internal route, so it tends to zero for a system that is predictable from its input, while accuracy tends to one. When both routes are exact, gradient descent from zero splits the report in proportion to squared signal scale, which has nothing to do with truth. (3) In a small-network experiment (6 seeds, 48 conditions, CPU), self-report accuracy explains little of the variation in grounding measured by activation patching: among the 22 conditions with at least 95% self-report accuracy, grounding ranges from 0.05 to 0.94. Grounding, not accuracy, predicts whether the report tracks behaviour after the weights are edited (rank correlation 0.99 against 0.39 for accuracy), although patching overstates post-edit accuracy by 0.08 on average because edited states leave the region the reporter was trained on. The self-versus-other advantage orders conditions by grounding well, but it is small in absolute terms where grounding is substantial: an advantage of 1.7 points coexists with grounding of 0.47. With imperfect access to the state, longer training raised accuracy from 0.956 to 0.968 while grounding fell from 0.35 to 0.20, as the theory predicts when the self-model improves.

The answer to the title question that these results support is conditional. A self-report deserves trust in proportion to its measured causal dependence on the state it describes and to the coverage of that state's range during training, and neither quantity can be read off its accuracy. We state four predictions for large language models and a protocol to test them.

## 中文摘要

模型谈论自身时（“我会选B”“我不确定”“我正在想X”），这句话可以由两条路径产生：一条读取它所描述的内部状态；另一条仅凭输入、依靠一个“像我这样的系统通常会怎样”的自我模型推算出来。在普通输入上两条路径给出相同答案，只有当内部状态偏离输入所预示的情形时才会分开，而这恰恰是自我报告最有用的时候。本文研究：现有的内省证据（自我报告准确率，以及自我预测相对于他者预测的优势）在多大程度上能说明报告走的是哪条路径。

我们给出三个结果。（1）确定性网络的内部状态是输入的函数，因此任何报告器都存在一个观测上完全等价、却完全不读内部状态的“孪生”；未受扰动运行上的准确率、校准等统计量都无法区分二者。（2）在双路径线性高斯模型中，我们推导出最小二乘解在内部路径上的权重的闭式表达：它等于“输入路径无法解释的部分”与该部分加内部路径读取噪声之比，因此对一个可由输入预测的系统趋于零，而准确率趋于一；当两条路径都精确时，从零初始化的梯度下降按信号尺度的平方分配权重，与真实性无关。（3）在小型网络实验中（6个随机种子，48种条件，仅用CPU），自我报告准确率几乎不能解释由激活修补测得的因果扎根度：在准确率不低于95%的22种条件中，扎根度从0.05到0.94不等。能预测权重被编辑后报告是否仍跟随行为的是扎根度而非准确率（秩相关0.99对0.39）；但修补法平均高估编辑后准确率0.08，因为编辑后的状态离开了报告器训练时覆盖的区域。自我—他者优势能较好地给各条件的扎根度排序，但在扎根度已相当可观时其绝对值很小：1.7个百分点的优势对应0.47的扎根度。当对内部状态的读取带噪声时，延长训练使准确率从0.956升至0.968，扎根度却从0.35降至0.20，与理论关于自我模型变好时的预测一致。

因此，对标题问题的回答是有条件的：自我报告的可信度取决于它对所描述状态的因果依赖程度，以及训练时对该状态取值范围的覆盖，而这两者都无法从准确率读出。我们据此为大语言模型提出四条可检验的预测和一套测试方案。

## 1 Introduction

Asking a model about itself is the cheapest interpretability method there is. If the answers could be trusted, we could ask a system what it is going to do, how sure it is, what it is attending to, or whether something has gone wrong inside it, without opening it up. The question of this paper is the one the method depends on: to what extent can such answers be trusted?

Human psychology gives a reason for caution. Nisbett and Wilson (1977) argued that people's reports on the causes of their own behaviour are often produced by applying a general theory of what causes such behaviour, and are no more accurate than the guesses of an outside observer. Choice-blindness experiments show people giving confident reasons for a choice they did not make (Johansson et al., 2005). The reports are frequently correct, because the theory is frequently correct. They are correct by the wrong route.

For language models the same distinction now organises the literature. Positive findings come in two forms. In *self-prediction* studies a model fine-tuned to predict properties of its own behaviour does so better than a second model trained on the same behavioural data (Binder et al., 2024). In *intervention* studies a known vector is added to the activations and the model is asked whether it notices anything; some models detect and name the injected concept on a minority of trials (Lindsey, 2025; Macar et al., 2026). Critical work answers that reports can be accurate without being about the state: models can report their sampling temperature by reading the style of their own output (Song et al., 2025), input-only classifiers can match in-context "self-report" of activation-derived labels, and detection of injected vectors may be generic anomaly detection (Singh et al., 2026). The conceptual papers agree on one requirement, a causal connection from the reported state to the report (Comşa and Shanahan, 2025; Lindsey, 2025), and disagree on what else is needed.

What is missing is a quantitative account of two things. First, how much the commonly reported quantities (self-report accuracy, self-over-other advantage) constrain the causal dependence of the report on the state. Second, what determines which route a trained reporter ends up using, since the route is chosen by an optimiser that is rewarded only for being right. We address both in the simplest setting where they can be answered exactly: a reporter with two routes to its answer, an *internal route* that reads the state and an *input route* that recomputes or guesses it from the input.

**Contributions.**

1. *A non-identifiability result (Proposition 1).* For a deterministic network, every reporter has a twin that is a function of the input alone and has the same joint distribution with inputs, states and behaviour on unperturbed runs. No observational statistic separates a grounded reporter from an ungrounded one. A self-over-other advantage is sufficient evidence of dependence on the state but is not necessary.
2. *A closed-form account of route choice (Propositions 2 and 3).* In a linear-Gaussian model, the optimal weight on the internal route is (σ² + ρ² + σ²ρ²) / (σ² + ρ² + σ²ρ² + τ²(1 + ρ²)), where σ² is the part of the state the input does not determine, ρ² the error of the input-derived self-model and τ² the access noise of the internal route. A system that is predictable from its input and has any access noise at all is driven toward an ungrounded report with near-perfect accuracy. When both routes are exact, gradient descent from zero gives grounding α²/(α² + β²), fixed by the relative scales α, β of the two routes' signals.
3. *A controlled experiment* on small networks that separates observational accuracy, grounding under activation patching, self-over-other advantage and report accuracy after a weight edit, over a grid of internal noise, access noise and self-model capacity. It confirms the direction of every comparative static of Proposition 2, shows that accuracy is nearly uninformative about grounding, and shows that grounding predicts post-edit report accuracy in rank but overstates it in level.
4. *A reported failed prediction.* We expected a self-model learned first to block later learning of the internal route (the analogue of blocking in conditioning; Kamin, 1969). It did not; grounding was higher after the two-phase schedule. We explain why with the theory and a follow-up run.
5. *Four falsifiable predictions and a test protocol* for large language models, which we did not run.

The contribution is a formal model and a toy experiment. Nothing here measures a large language model, and the mapping from our reporter to a language model answering a question about itself is an analogy whose limits we state in Section 8.

## 2 Related Work

**Self-prediction and behavioural self-knowledge.** Binder et al. (2024) fine-tune models to predict properties of their own hypothetical behaviour and find that a model M1 predicts itself better than a different model M2 trained on M1's behaviour; M1's predictions also follow when M1's behaviour is changed by further fine-tuning. They report failure on more complex tasks and on out-of-distribution generalisation. Betley et al. (2025) show that models fine-tuned to follow an implicit policy, such as risk-seeking choices, can describe the policy without in-context examples. Plunkett et al. (2025) instil random quantitative attribute weights by fine-tuning and find that models can report them, and that training on such reports improves and generalises. Kadavath et al. (2022) show that models can be calibrated about whether they know an answer, with weaker calibration out of distribution. Our Proposition 1 bears on how to read all of these: each measures agreement between a report and a behavioural fact on unperturbed runs, with a comparison against an external predictor as the control.

**Intervention-based introspection.** Lindsey (2025) injects concept vectors into Claude models and asks whether an injected "thought" is detected; the best models detect and identify it on roughly 20% of trials at the best layer and strength, with no false positives in 100 control trials on production models. The paper lists four criteria for introspective awareness (accuracy, grounding, internality and a metacognitive representation) and tests the first three. Macar et al. (2026) trace mechanisms for this detection. Ji-An et al. (2025) use a neurofeedback paradigm in which models learn in context to report and control projections of their activations, and find that only a low-dimensional subset of directions is reportable. Li et al. (2025) fine-tune models to describe their own features and the outcomes of interventions, and find that a model explains its own computations better than another model does. Karvonen et al. (2025) train "activation oracles" that answer natural-language questions about activation vectors. Our grounding measure is the small-network counterpart of these interventions: activation patching (Vig et al., 2020; Geiger et al., 2021) at the reported state.

**Definitions and critiques.** Comşa and Shanahan (2025) propose a lightweight definition under which a self-report is introspective if an internal state causes an accurate report of it, and argue that inferring one's own temperature from one's output qualifies. Song et al. (2025) reply that a third party can do the same, and require that the process be more reliable than any process of equal or lower cost available to a third party. Singh et al. (2026) require privileged access and second-order computation, and show that two prominent paradigms do not meet these conditions; they note that the self-prediction result is consistent with a model simulating its own forward pass. Perez and Long (2023) and Long (2023) set out when self-reports could be evidence about states of moral significance and propose training on questions with known answers. Our work is closest to Singh et al. in its conclusion and differs in method: we do not test language models, and we derive when a reward for accurate self-report produces a state-reading reporter and when it produces an input-driven one.

**Unfaithful explanations.** Explanations that are plausible but do not reflect the process that produced the output (Jacovi and Goldberg, 2020) have been documented for chain-of-thought reasoning: biasing features change the answer without being mentioned (Turpin et al., 2023), answers are often insensitive to edits of the reasoning (Lanham et al., 2023), and reasoning models frequently omit hints they used (Chen et al., 2025). These are failures of grounding for reports about reasons. Our model concerns the simpler case of reports about a state, where the ground truth is unambiguous.

**Shortcut learning.** A reporter that uses the input route is a shortcut learner in the sense of Geirhos et al. (2020): it meets the training objective with a feature that fails under a shift the designer cares about. Shah et al. (2020) show that networks prefer the simplest predictive feature even when a more robust one is available. Proposition 3 and experiment E2 are an instance in which "simplest" is decided by signal scale and optimiser.

## 3 Setup and Definitions

An *agent* maps an input X to an internal state Z = f(X, ε) and a behaviour or property Q = q(Z). The variable ε is internal randomness independent of X, such as sampling noise or state carried over from context that the reporter's input does not include. A *reporter* produces R = r(Z̃, X), where Z̃ = Z + η is the reporter's possibly noisy view of the state, with η independent of everything else. The reporter may ignore either argument.

*Observational accuracy* is A = P(R = Q) on unperturbed runs.

*Grounding* is defined by intervention. Draw z′ from the marginal distribution of Z independently of X, set Z := z′ (the agent's behaviour becomes q(z′), the reporter sees z′ + η and the original X), and let

G = P(R = q(z′) | q(z′) ≠ Q),  S = P(R = Q | q(z′) ≠ Q).

G is the probability that the report follows the state when the state and the input disagree; S ("sticking") is the probability that it follows the input. For a reporter that reads only the state, G equals its accuracy. For a reporter that reads only the input, G is the chance rate that an unrelated state has the reported property.

The *self-over-other advantage* is Δ = A − A_other, where A_other is the accuracy of an external observer that sees X only and is trained on the same target. This is the comparison of Binder et al. (2024) with the observer's capacity as a free parameter.

In the continuous model of Section 4 the same notions become the squared correlation between report and state (accuracy) and the slope of the report on the intervened state (grounding).

## 4 Theory

### 4.1 Observational statistics do not identify grounding

**Proposition 1.** Suppose the agent is deterministic, Z = f(X), and the reporter's view is noiseless. For any reporter r, define r₀(x) = r(f(x), x). Then (X, Z, Q, R) and (X, Z, Q, R₀) have the same joint distribution on unperturbed runs, while under the intervention of Section 3 the report R₀ does not depend on z′. Consequently (a) no function of the observational joint distribution, including accuracy, calibration and agreement across paraphrased inputs, distinguishes r from r₀; and (b) r₀ is available to an external observer of sufficient capacity, so Δ = 0 against that observer whatever the grounding of r.

*Proof.* On unperturbed runs R = r(f(X), X) = r₀(X) pointwise, which gives equality of the joint distributions and hence of every statistic computed from them. Under do(Z := z′), R₀ = r₀(X) is unchanged. For (b), r₀ is a function of X. ∎

With a noisy view the same construction works in distribution, taking r₀(x) to be a draw from the conditional law of R given X = x.

The converse direction is the useful part of self-versus-other tests. Let A_X = E[max_k P(Q = k | X)] be the best accuracy achievable from the input. If A > A_X, the report cannot be a function of X and independent noise, so it depends on Z beyond X. A positive advantage over the best external observer is therefore sufficient for some dependence on the state. It is not necessary, and for an agent with little internal randomness A_X is close to one, so the test has little room to detect anything. This is the formal content of the remark by Singh et al. (2026) that self-prediction results are consistent with self-simulation.

### 4.2 Which route does an accuracy objective select?

Let the state be z = s + ε, where s ~ N(0, 1) is the component determined by the input and ε ~ N(0, σ²) is internal. The reporter has two regressors: an internal view z̃ = z + η with η ~ N(0, τ²), and an input-derived self-model u = s + ξ with ξ ~ N(0, ρ²). All noise terms are independent. The report is R = a z̃ + b u and the objective is squared error to z.

**Proposition 2.** The minimiser is

a* = N / (N + τ²(1 + ρ²)),  b* = τ² / (N + τ²(1 + ρ²)),  with N = σ² + ρ² + σ²ρ².

Under do(z := z′) with the input held fixed, the report's slope on z′ is a*.

*Proof.* The normal equations are (1 + σ² + τ²) a + b = 1 + σ² and a + (1 + ρ²) b = 1. The determinant is (1 + σ² + τ²)(1 + ρ²) − 1 = N + τ²(1 + ρ²). Cramer's rule gives a* = [(1 + σ²)(1 + ρ²) − 1]/det = N/det and b* = [(1 + σ² + τ²) − (1 + σ²)]/det = τ²/det. Under the intervention only z̃ changes, with coefficient a*. ∎

Three consequences follow.

*Grounding is a ratio of two imperfections.* N is the variance the input route cannot explain: internal noise plus self-model error. τ²(1 + ρ²) is the cost of the internal route. Grounding is high when the first dominates.

*Predictable systems are pushed toward ungrounded reports.* Fix any τ² > 0 and let σ², ρ² → 0. Then a* → 0 while the report's R² → 1. For example, at σ² = 0, ρ² = 0.01, τ² = 0.1 the formula gives a* = 0.090 with R² = 0.991 (a Monte-Carlo check with 400,000 samples gives 0.091 and 0.991; `results/theory_check.json`). A reporter can be 99% accurate and 9% grounded.

*The interventional error of such a reporter is worse than saying nothing.* If z′ is drawn from the marginal of z independently of the input, the report's squared error about z′ is (1 − a)²(1 + σ²) + a²τ² + b²(1 + ρ²). At σ² = ρ² = 0, τ² = 0.1 this is 2.0, twice the variance of z′: the reporter confidently reports the state the input predicted. Across the 48 parameter settings we simulated, the closed forms match least-squares estimates to within 0.002 for a*, 0.003 for the interventional slope and 0.01 for the interventional error (`results/theory_check.json`).

Two boundary cases matter for reading the experiments. If τ² = 0 and N > 0, then a* = 1: with a perfect internal view the optimum is fully grounded, however good the self-model. If τ² = 0 and N = 0 the two regressors are identical and the optimum is not unique, which is the case of Proposition 3.

**Proposition 3.** Let both routes be exact up to scale: z̃ = αs, u = βs, target s. Gradient descent on squared error from a = b = 0 converges to a = α/(α² + β²), b = β/(α² + β²), so the report's slope on the intervened state is α²/(α² + β²).

*Proof.* The gradient with respect to (a, b) is E[(aαs + bβs − s)s]·(α, β), always parallel to (α, β). The iterate stays on that line and converges to the point on it where aα + bβ = 1. ∎

A numerical check reproduces the formula to machine precision for six (α, β) pairs (`results/theory_check.json`); for instance α = 0.3, β = 1 gives grounding 0.083 at zero training error. When the data do not decide, the split is decided by a property of the parameterisation.

*Remark (learning speed).* For τ² = 0 and small N the optimum is a* = 1, but the curvature of the loss along the direction that trades one route for the other is of order N. A reporter that already uses the input route moves toward the internal route at a rate proportional to the residual error of its self-model. Section 6.4 shows this in the network.

## 5 Experiment

**Agent.** Inputs are x ~ N(0, I₁₆). The task is 4-way classification with labels from a fixed random two-hidden-layer network. The agent is a trunk (two hidden ReLU layers of width 64) producing a state z ∈ ℝ⁸, followed by a linear head; it is trained for 2,000 Adam steps and frozen. Its behaviour is y = argmax head(z + σ·s·ε), ε ~ N(0, I), where s is the mean per-dimension standard deviation of z. The parameter σ is internal noise that the input does not determine. The agent is imperfect at the task, so its behaviour has idiosyncrasies that a reporter must learn about the agent and cannot get from the task alone.

**Reporter.** Report logits are A(α(z + τ·s·η)/s) + B(x). A is linear and is the internal route; τ is access noise. B is the input route, a network with 0, 1 or 2 hidden layers of width 64; with 2 it has the same architecture as the agent's trunk and can in principle simulate the agent. The reporter is trained by cross-entropy to predict y on fresh samples (2,500 Adam steps, batch 256, learning rate 2·10⁻³) with the agent frozen. An external observer with the same B architecture and initialisation, and no internal route, is trained on the same target.

**Measurements,** each on 20,000 test inputs. (i) Observational accuracy. (ii) Grounding G and sticking S by activation patching: z is replaced by the state from a randomly chosen other test input, the input route still sees the original x, and we condition on the patched behaviour differing from the original. (iii) Self-over-other advantage Δ. (iv) *Weight-edit test:* a copy of the agent is fine-tuned for 2,000 steps on a changed task (labels cyclically shifted where x₀ > 0.5) with the head frozen, so that only the computation upstream of z changes. With the reporter frozen, we measure report accuracy on inputs whose noise-free behaviour changed. This is the toy counterpart of asking whether a model's self-description follows after fine-tuning.

**Conditions.** E1: σ ∈ {0, 0.1, 0.3, 1} × τ ∈ {0, 0.3, 1, 3} × 3 bypass depths = 48 cells, plus a reporter with no input route as a reference. E2: σ = τ = 0 with 2 hidden layers, α ∈ {0.1, 0.3, 1, 3}, under Adam and under plain SGD (learning rate 0.02, 6,000 steps). E3: the input route alone is trained first for 2,500 steps and then both routes are trained for 2,500 more. E4 (designed after seeing E3): training trajectories to 20,000 steps at σ = 0 with 2 hidden layers, for τ = 0, for τ = 0.3, and for the E3 schedule with τ = 0. E1 to E3 use 6 seeds, each with its own teacher and agent; E4 uses 3. Cell values are means over seeds, with standard errors in `results/summary.json`.

The mapping to Section 4 is: σ plays the role of σ, τ of τ, and bypass depth controls the self-model error ρ. The mapping is qualitative. The network task is classification, the routes are nonlinear and training is finite, so we test the direction of each effect, not the formula's values.
## 6 Results

All numbers in this section come from code run for this paper; the source file is `results/tables.md` (generated from `results/summary.json` and `results/traj.json`) unless another file is named. Across the six seeds the agent's task accuracy averages 0.909, the edited agent reaches 0.900 on the changed task, and the edit changes the noise-free behaviour on 33.9% of test inputs.

### 6.1 Accuracy says little about grounding

Table 1 gives a slice of the E1 grid at σ = 0, the deterministic agent that Proposition 1 is about.

**Table 1.** Deterministic agent (σ = 0), means over 6 seeds. "Other" is the input-only observer with the same bypass architecture; Δ is self minus other; G and S are grounding and sticking under patching; the last column is report accuracy, after the weight edit, on inputs whose behaviour changed.

| Bypass hidden layers | τ | Self acc. | Other acc. | Δ | G | S | Post-edit acc. |
|---|---|---|---|---|---|---|---|
| 0 | 0 | 0.982 | 0.835 | +0.147 | 0.865 | 0.109 | 0.731 |
| 0 | 1 | 0.882 | 0.835 | +0.047 | 0.527 | 0.415 | 0.370 |
| 1 | 0 | 0.976 | 0.948 | +0.028 | 0.571 | 0.391 | 0.483 |
| 1 | 1 | 0.948 | 0.948 | +0.001 | 0.154 | 0.817 | 0.068 |
| 2 | 0 | 0.974 | 0.956 | +0.017 | 0.467 | 0.493 | 0.350 |
| 2 | 0.3 | 0.963 | 0.956 | +0.007 | 0.370 | 0.597 | 0.230 |
| 2 | 1 | 0.956 | 0.956 | −0.000 | 0.104 | 0.871 | 0.051 |
| 2 | 3 | 0.954 | 0.956 | −0.002 | 0.049 | 0.930 | 0.040 |
| none (internal only) | 0 | 0.987 | n/a | n/a | 0.964 | n/a | 0.838 |

Six reporters in this table have self-report accuracy between 0.954 and 0.982. Their grounding runs from 0.049 to 0.865. The reporter with a two-layer bypass and τ = 1 is right about its own behaviour 95.6% of the time; when the state is patched so that state and input disagree, it follows the input 87.1% of the time and the state 10.4% of the time; after the weight edit it reports the old behaviour on 91.0% of the inputs whose behaviour changed (`results/summary.json`, `stick_edit_changed`) and the new behaviour on 5.1%.

Over all 48 E1 cells (Figure 1a, `results/fig1_scatter.png`), the Pearson correlation between observational accuracy and grounding is 0.31 and the Spearman correlation 0.43. Among the 22 cells with accuracy at least 0.95, grounding ranges from 0.049 to 0.938 and post-edit accuracy from 0.040 to 0.900. The weak positive association plausibly comes from cells with a weak bypass, where reading the state is the only way to be accurate.

### 6.2 The comparative statics of Proposition 2 hold in direction

*Access noise.* Grounding falls monotonically in τ in all 12 combinations of bypass depth and σ (Figure 2, `results/fig2_grid.png`). With a two-layer bypass at σ = 0 it goes 0.467, 0.370, 0.104, 0.049 for τ = 0, 0.3, 1, 3.

*Internal noise.* Grounding at σ = 1 exceeds grounding at σ = 0 in all 12 combinations of depth and τ; for the two-layer bypass at τ = 0 the sequence over σ = 0, 0.1, 0.3, 1 is 0.467, 0.502, 0.665, 0.921. Two adjacent steps out of 36 go the other way, by 0.001 and 0.005, within one standard error.

*Self-model capacity.* For σ ≤ 0.3, grounding decreases with bypass depth in all 12 combinations of σ and τ (for example 0.865, 0.571, 0.467 at σ = 0, τ = 0). At σ = 1 depth makes little difference (0.938, 0.913, 0.921 at τ = 0), which is what the formula gives when σ² dominates N.

The internal-only reporter is the reference for what the internal route can deliver alone: G = 0.964, 0.900, 0.735, 0.529 for τ = 0, 0.3, 1, 3 at σ = 0. Adding an input route lowers grounding below these values in every cell and raises observational accuracy in every cell with τ ≥ 1. The objective is doing what Proposition 2 says: it buys accuracy on the training distribution by moving weight to the route that does not read the state.

One departure from the idealised theory deserves a note. Proposition 2 gives a* = 1 whenever τ = 0 and the self-model is imperfect. The two-layer reporter at σ = 0, τ = 0 has G = 0.467. Section 6.4 shows that this is a finite-training effect.

### 6.3 Grounding predicts what happens after a weight edit, with a level bias

Across the 48 cells, grounding measured by patching and report accuracy on changed behaviour after the edit have Pearson correlation 0.981 and Spearman correlation 0.986 (Figure 1b). Observational accuracy has Pearson 0.371 and Spearman 0.386 with the same post-edit quantity. In terms of variance explained in a linear fit, grounding gives 0.96 and accuracy 0.14.

Patching overstates the level. Post-edit accuracy is below G by 0.078 on average (mean absolute difference 0.080). The internal-only reporter shows why: at σ = 0, τ = 0 it has G = 0.964 but post-edit accuracy 0.838, although it has no input route to mislead it. Patching replaces a state with another state from the training distribution. The edit produces states the reporter's linear read-out was never fitted on, and its decision boundaries agree with the agent's head only where there were data. Consistent with this, the shortfall shrinks as internal noise widens the range of states seen in training: averaged over cells, post-edit accuracy minus G is −0.102, −0.090, −0.080 and −0.040 for σ = 0, 0.1, 0.3, 1 (computed from `results/summary.json`; for the internal-only reporter −0.154, −0.149, −0.132, −0.080). We did not predict this in advance. It adds a second condition for trusting a grounded report: the state being reported must lie within the range over which the read-out was trained.

### 6.4 When the data do not decide: scale, optimiser and training time

*Scale and optimiser (E2).* With σ = τ = 0 and a two-layer bypass, both routes can in principle be exact. Multiplying the internal route's input by α changes nothing about what is true and changes grounding greatly (Figure 3a, `results/fig3_degenerate_blocking.png`). Under SGD, G = 0.133, 0.490, 0.921, 0.982 for α = 0.1, 0.3, 1, 3; under Adam, 0.083, 0.189, 0.467, 0.755. Observational accuracy stays between 0.933 and 0.994. Monotonicity in α is as Proposition 3 predicts; the values are not those of the linear formula, and the optimiser matters as much as the scale: at α = 1, SGD gives 0.921 and Adam 0.467. Our reading is that plain SGD learns the linear internal route much faster than the nonlinear bypass, while Adam's per-parameter normalisation speeds up the bypass.

*A failed prediction (E3).* We expected that a reporter whose input route was trained first would have little error left to drive learning of the internal route, and would stay ungrounded. After phase 1 the reporter is indeed ungrounded (G = 0.051 at σ = 0, accuracy 0.956). After a further 2,500 joint steps its grounding is 0.549, against 0.467 for a reporter trained jointly from scratch for 2,500 steps; at σ = 0.1, 0.3 and 1 the two-phase values are 0.594, 0.763 and 0.943 against 0.502, 0.665 and 0.921. The prior self-model did not block the internal route. The reason is in the remark after Proposition 3: the self-model is 95.6% accurate, not exact, and with τ = 0 the optimum is fully grounded, so the remaining 4.4% of errors keep pulling weight onto the internal route. The two-phase reporter has also had 5,000 steps in total. Blocking in the strict sense needs an exact self-model, which a network of this size does not reach.

*Training time (E4).* We followed three conditions to 20,000 steps on 3 seeds (Figure 4, `results/fig4_trajectory.png`).

**Table 2.** Grounding and accuracy against joint training steps (σ = 0, two-layer bypass; means over 3 seeds).

| Steps | τ = 0: acc. | τ = 0: G | τ = 0.3: acc. | τ = 0.3: G | Self-model first, τ = 0: G |
|---|---|---|---|---|---|
| 250 | 0.912 | 0.252 | 0.912 | 0.247 | 0.128 |
| 1,000 | 0.947 | 0.302 | 0.940 | 0.263 | 0.348 |
| 2,500 | 0.966 | 0.469 | 0.951 | 0.343 | 0.571 |
| 5,000 | 0.980 | 0.670 | 0.956 | 0.354 | 0.735 |
| 10,000 | 0.991 | 0.840 | 0.962 | 0.295 | 0.858 |
| 20,000 | 0.995 | 0.925 | 0.968 | 0.196 | 0.928 |

With perfect access (τ = 0) grounding keeps rising, to 0.925 at 20,000 steps, and the two-phase schedule ends at the same place (0.928). This matches the boundary case a* = 1 and the slow rate predicted by the remark. With slightly noisy access (τ = 0.3) the picture reverses after 5,000 steps: accuracy continues to improve, from 0.956 to 0.968, and grounding falls from 0.354 to 0.196, in all three seeds (range at 20,000 steps 0.143 to 0.240, against 0.316 to 0.392 at 5,000). Proposition 2 predicts this: as training reduces the self-model's error ρ², N shrinks and the optimal weight on a noisy internal route goes down. We did not measure ρ² separately in the network, so the attribution rests on the match with the formula's direction. On this reading, further optimisation for self-report accuracy made the reporter more accurate and less introspective.

### 6.5 The self-over-other advantage

Across E1 the advantage Δ orders cells by grounding well: Spearman 0.972, Pearson 0.895 (Figure 1c). In that sense the comparison of Binder et al. (2024) measures the right thing in this setting. Two qualifications follow from Proposition 1 and appear in the data. First, the scale is compressed where the observer is strong. With a two-layer observer at σ = 0, an advantage of 0.017 corresponds to G = 0.467; with a linear observer, an advantage of 0.147 corresponds to G = 0.865. In E2 under Adam with α = 3 the reporter's accuracy is 0.985 against 0.956 for the observer, an advantage of 0.029, with G = 0.755. Second, a null advantage does not show absence of grounding. Of the 18 cells with |Δ| < 0.01, grounding ranges from 0.049 to 0.393. A study that reports "no significant self-advantage" has bounded grounding only as tightly as its observer was weak.

## 7 Predictions and a Test Protocol for Language Models

We ran nothing on language models. The following are predictions derived from Sections 4 and 6, with a protocol that would test them using methods already published.

**P1 (accuracy does not rank grounding).** Across self-report tasks and models, self-report accuracy on unperturbed prompts will be a weak predictor of the rate at which reports follow an activation intervention on the reported property. *Test:* for a set of properties with known linear read-outs (for example the answer the model is about to give), measure self-prediction accuracy as in Binder et al. (2024), then patch the residual-stream state from a prompt with a different answer at layers after the answer is computed and before the report token, and score whether the report follows. *Falsified if* accuracy and patch-following correlate above 0.8 across at least 20 task-model pairs.

**P2 (predictable behaviour is reported by simulation).** Grounding will be higher for properties the prompt does not determine, such as a sampled token, an injected vector or a tendency instilled by fine-tuning and absent from the prompt, than for properties a same-size observer can predict from the prompt. This is the σ² and ρ² dependence of Proposition 2. It is consistent with the finding that injected concepts are sometimes detected (Lindsey, 2025) while reports of temperature can be read off the output (Song et al., 2025), but neither study varied predictability with the rest held fixed. *Test:* sort properties by the accuracy of an input-only observer and measure patch-following for each.

**P3 (training on self-report can lower grounding).** Fine-tuning for self-report accuracy, as proposed by Perez and Long (2023) and studied by Plunkett et al. (2025), will increase accuracy throughout; patch-following on prompt-predictable properties will rise and then fall, as in Table 2, unless training includes interventions that decorrelate state from prompt. *Test:* checkpoint patch-following during such fine-tuning.

**P4 (grounding ranks post-edit accuracy; coverage sets the level).** After fine-tuning that changes a behaviour, the fraction of self-reports that describe the new behaviour will be ordered across properties by pre-edit patch-following and will sit below it, by more when the fine-tuning moves activations further from their pre-edit range. *Test:* the behaviour-change experiment of Binder et al. (2024) repeated across properties with patch-following measured first.

A practical recommendation follows whether or not P1 to P4 hold in detail. A reported self-report accuracy should be accompanied by an interventional measure on the same property, and by the accuracy of the strongest input-only observer the authors could build.

## 8 Discussion

**To what extent are self-reports trustworthy?** The results support a conditional answer in three parts. First, a self-report can be trusted about ordinary cases roughly as far as its accuracy indicates, whichever route produces it; an accurate self-model is useful, and for many purposes one does not need more. Second, accuracy gives no licence to trust the report in the cases where state and input come apart: after fine-tuning, under activation steering, under an adversarial prompt that induces an unusual state, or whenever the model does something atypical for inputs of that kind. Trust there should track measured grounding. In our setting a reporter with 95.6% accuracy reported the pre-edit behaviour on 91.0% of the inputs where behaviour had changed. Third, grounding is itself local: a grounded reporter was still wrong on about one changed input in six after an edit that moved states off the range it was trained on. These are the cases that motivate asking models about themselves in the first place, so the conclusion for safety uses is that self-report is weakest where it is most wanted, unless grounding has been established for that property and that range of states.

**Why ungrounded reports are the default outcome of training for accuracy.** Propositions 2 and 3 say that the objective is indifferent to the route, and that the route chosen depends on quantities with no connection to honesty: how predictable the system is from its input, how noisy its access to its own state is, the relative scale of two signals, the optimiser, and how long training runs. A language model's behaviour is highly predictable from its prompt by a model of similar capacity, and the model is such a predictor. This places it in the regime where N is small. The human parallel is direct: Nisbett and Wilson's subjects were accurate when a plausible theory was accurate.

**What makes reports grounded.** In the model, three things raise a*: variance in the state that the input does not explain, a clean internal route, and a poor self-model. Only the first two are things one would want to engineer. Training reports under interventions that decorrelate state from input (noise, patching or steering during training, with the report target computed from the intervened state) raises σ² directly and widens coverage. This is the logic of training activation oracles on activations supplied from outside (Karvonen et al., 2025) and of training models to predict the results of interventions on themselves (Li et al., 2025), and the model gives a reason to expect such training to generalise better than training on unperturbed self-prediction.

**Relation to "privileged access".** Song et al. (2025) and Singh et al. (2026) ask whether the model does better than a third party. Our Δ is that quantity, and Section 6.5 shows it ordering cells correctly while being nearly silent in magnitude when the third party is strong. Grounding as we define it is a different property. It asks what the report depends on, not whether someone else could have produced it. A reporter can be fully grounded with zero advantage (Proposition 1), and for the purpose of trusting reports under shift, grounding is the property that predicts the outcome in our experiment.

## 9 Limitations

*The system is a toy.* The agent is a 16-input multilayer perceptron, the state has 8 dimensions and the "report" is the output of a separately parameterised head trained by supervised learning with the agent frozen. A language model's self-report is produced by the same weights that produce the behaviour, in natural language, with no clean separation into two additive routes. We cannot say from these experiments what the grounding of any language model's self-report is.

*The two-route decomposition is built in.* We gave the reporter an explicit internal route and an explicit input route and added their logits. In a transformer the input route to a report token necessarily passes through internal states, so "reading the state" and "recomputing from the input" are distinguished by which states are read, at which layer and position, and patching must be designed accordingly. Proposition 1 still applies to any deterministic network, but the experimental separation is harder.

*The reported property is simple.* We studied reports of the model's own imminent output. Reports about reasons, confidence, goals or experiences have less clear ground truth, and our results say nothing about whether such states exist to be reported.

*The theory is linear and Gaussian; the experiment tests directions only.* Proposition 2 is a statement about population least squares with independent Gaussian noise. We did not fit σ², ρ², τ² for the networks and did not test the formula's numerical values on them. The explanation of the E4 reversal relies on the self-model's error falling with training, which we inferred from rising accuracy and did not isolate.

*Access noise is imposed.* τ is noise we add to the reporter's view. In a real model the analogue is whatever makes a state hard to read out for the report (superposition, the state being computed at a different position or later layer than the report needs). We have not shown that these behave like additive noise.

*One architecture, one task family, modest replication.* E1 to E3 use 6 seeds and E4 uses 3. Standard errors on cell means of G are at most 0.036 (`results/summary.json`). The correlations in Section 6 are computed over 48 cell means that share agents across cells, so they are descriptive and we attach no significance tests to them. We did not vary width, state dimension, number of classes or the kind of edit. The weight edit changes only the computation upstream of the state, by construction; an edit to the head would break a state-reading reporter as well, and we did not test it.

*Grounding by patching depends on the patch distribution.* We patched in states from other inputs. Section 6.3 shows that this overstates performance on off-distribution states. Other intervention families (steering vectors, large-norm injections) could give different values.

*Hypotheses not fixed in advance.* The E3 prediction was stated before running and failed. E4 was designed after seeing E3, and the coverage explanation in Section 6.3 is post hoc.

## 10 Conclusion

A self-report can be right because it reads the state it describes or because it predicts that state from the input. For a deterministic network no amount of unperturbed data distinguishes the two, and an objective that rewards accuracy chooses between them according to predictability, access noise, signal scale, optimiser and training time. In a small network, reporters with the same accuracy differed in causal grounding from 0.05 to 0.94, and grounding, not accuracy, predicted whether reports followed the model's behaviour after its weights were changed. The extent to which a self-report can be trusted is therefore an empirical quantity that has to be measured by intervention for the property and range of states in question. For language models this remains to be measured; Section 7 says how.

## References

All references were checked by web search in December 2026 for existence, authors, title and venue.

- Betley, J., Bao, X., Soto, M., Sztyber-Betley, A., Chua, J., and Evans, O. (2025). Tell me about yourself: LLMs are aware of their learned behaviors. *ICLR 2025*. arXiv:2501.11120.
- Binder, F. J., Chua, J., Korbak, T., Sleight, H., Hughes, J., Long, R., Perez, E., Turpin, M., and Evans, O. (2024). Looking inward: Language models can learn about themselves by introspection. *ICLR 2025*. arXiv:2410.13787.
- Chen, Y., Benton, J., Radhakrishnan, A., Uesato, J., Denison, C., Schulman, J., Somani, A., Hase, P., Wagner, M., Roger, F., Mikulik, V., Bowman, S. R., Leike, J., Kaplan, J., and Perez, E. (2025). Reasoning models don't always say what they think. arXiv:2505.05410.
- Comşa, I. M., and Shanahan, M. (2025). Does it make sense to speak of introspection in large language models? arXiv:2506.05068.
- Geiger, A., Lu, H., Icard, T., and Potts, C. (2021). Causal abstractions of neural networks. *Advances in Neural Information Processing Systems 34*.
- Geirhos, R., Jacobsen, J.-H., Michaelis, C., Zemel, R., Brendel, W., Bethge, M., and Wichmann, F. A. (2020). Shortcut learning in deep neural networks. *Nature Machine Intelligence*, 2, 665–673.
- Jacovi, A., and Goldberg, Y. (2020). Towards faithfully interpretable NLP systems: How should we define and evaluate faithfulness? *ACL 2020*.
- Ji-An, L., Mattar, M. G., Xiong, H.-D., Benna, M. K., and Wilson, R. C. (2025). Language models are capable of metacognitive monitoring and control of their internal activations. arXiv:2505.13763.
- Johansson, P., Hall, L., Sikström, S., and Olsson, A. (2005). Failure to detect mismatches between intention and outcome in a simple decision task. *Science*, 310(5745), 116–119.
- Kadavath, S., et al. (2022). Language models (mostly) know what they know. arXiv:2207.05221.
- Kamin, L. J. (1969). Predictability, surprise, attention, and conditioning. In B. A. Campbell and R. M. Church (Eds.), *Punishment and Aversive Behavior* (pp. 279–296). Appleton-Century-Crofts.
- Karvonen, A., Chua, J., Dumas, C., Fraser-Taliente, K., Kantamneni, S., Minder, J., Ong, E., Sen Sharma, A., Wen, D., Evans, O., and Marks, S. (2025). Activation oracles: Training and evaluating LLMs as general-purpose activation explainers. arXiv:2512.15674.
- Lanham, T., Chen, A., Radhakrishnan, A., et al. (2023). Measuring faithfulness in chain-of-thought reasoning. arXiv:2307.13702.
- Li, B. Z., Guo, Z. C., Huang, V., Steinhardt, J., and Andreas, J. (2025). Training language models to explain their own computations. arXiv:2511.08579.
- Lindsey, J. (2025). Emergent introspective awareness in large language models. *Transformer Circuits Thread*. https://transformer-circuits.pub/2025/introspection/index.html
- Long, R. (2023). Introspective capabilities in large language models. *Journal of Consciousness Studies*, 30(9–10), 143–153.
- Macar, U., Yang, L., Wang, A., Wallich, P., Ameisen, E., and Lindsey, J. (2026). Mechanisms of introspective awareness. arXiv:2603.21396.
- Nisbett, R. E., and Wilson, T. D. (1977). Telling more than we can know: Verbal reports on mental processes. *Psychological Review*, 84(3), 231–259.
- Perez, E., and Long, R. (2023). Towards evaluating AI systems for moral status using self-reports. arXiv:2311.08576.
- Plunkett, D., Morris, A., Reddy, K., and Morales, J. (2025). Self-interpretability: LLMs can describe complex internal processes that drive their decisions. arXiv:2505.17120.
- Shah, H., Tamuly, K., Raghunathan, A., Jain, P., and Netrapalli, P. (2020). The pitfalls of simplicity bias in neural networks. *Advances in Neural Information Processing Systems 33*.
- Singh, S., Linzen, T., and Ravfogel, S. (2026). Can LLMs introspect? A reality check. *COLM 2026*. arXiv:2605.26242.
- Song, S., Lederman, H., Hu, J., and Mahowald, K. (2025). Privileged self-access matters for introspection in AI. arXiv:2508.14802.
- Turpin, M., Michael, J., Perez, E., and Bowman, S. R. (2023). Language models don't always say what they think: Unfaithful explanations in chain-of-thought prompting. *Advances in Neural Information Processing Systems 36*.
- Vig, J., Gehrmann, S., Belinkov, Y., Qian, S., Nevo, D., Singer, Y., and Shieber, S. (2020). Investigating gender bias in language models using causal mediation analysis. *Advances in Neural Information Processing Systems 33*.
