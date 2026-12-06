# Right by the Wrong Route: Observational Accuracy Does Not Identify the Causal Grounding of Model Self-Reports

**Target venue:** ICLR (main track; interpretability and analysis of learned representations)

## Abstract

When a model says something about itself ("I will answer B", "I am unsure", "I am thinking about X"), the statement can be produced by two different routes. It can read the internal state it describes, or it can be computed from the input by a learned model of what a system like this one usually does. Both routes can give the same answers on ordinary inputs. They come apart exactly when self-reports matter: when the internal state is not what the input would lead one to expect. We ask how far the standard evidence for introspection, which is accuracy of self-report and the advantage of self-prediction over prediction by another model, tells us which route a report uses.

We give three results. (1) In a deterministic network the internal state is a function of the input, so every reporter has an observationally identical twin that ignores the state; accuracy, calibration and any other statistic of unperturbed runs cannot separate them. (2) In a linear-Gaussian model with two routes we derive the least-squares weight on the internal route in closed form. It is the ratio of what the input route cannot explain to that quantity plus the access noise of the internal route, so it tends to zero for a system that is predictable from its input, while accuracy tends to one. When both routes are exact, gradient descent from zero splits the report in proportion to squared signal scale, which has nothing to do with truth. (3) In a small-network experiment (6 seeds, 48 conditions, CPU), self-report accuracy explains little of the variation in grounding measured by activation patching: among the conditions with at least 95% self-report accuracy, grounding ranges from 0.07 to 0.95. Grounding, not accuracy, predicts whether the report tracks behaviour after the weights are edited (rank correlation 0.97 against 0.26 for accuracy), although patching overstates post-edit accuracy by 0.14 on average because edited states leave the region the reporter was trained on. The self-versus-other advantage orders conditions by grounding well, but it is small in absolute terms where grounding is substantial: an advantage of 2.4 points coexists with grounding of 0.47.

The answer to the title question that these results support is conditional. A self-report deserves trust in proportion to its measured causal dependence on the state it describes and to the coverage of that state's range during training, and neither quantity can be read off its accuracy. We state four predictions for large language models and a protocol to test them.

## 中文摘要

模型谈论自身时（“我会选B”“我不确定”“我正在想X”），这句话可以由两条路径产生：一条读取它所描述的内部状态；另一条仅凭输入、依靠一个“像我这样的系统通常会怎样”的自我模型推算出来。在普通输入上两条路径给出相同答案，只有当内部状态偏离输入所预示的情形时才会分开，而这恰恰是自我报告最有用的时候。本文研究：现有的内省证据（自我报告准确率，以及自我预测相对于他者预测的优势）在多大程度上能说明报告走的是哪条路径。

我们给出三个结果。（1）确定性网络的内部状态是输入的函数，因此任何报告器都存在一个观测上完全等价、却完全不读内部状态的“孪生”；未受扰动运行上的准确率、校准等统计量都无法区分二者。（2）在双路径线性高斯模型中，我们推导出最小二乘解在内部路径上的权重的闭式表达：它等于“输入路径无法解释的部分”与该部分加内部路径读取噪声之比，因此对一个可由输入预测的系统趋于零，而准确率趋于一；当两条路径都精确时，从零初始化的梯度下降按信号尺度的平方分配权重，与真实性无关。（3）在小型网络实验中（6个随机种子，48种条件，仅用CPU），自我报告准确率几乎不能解释由激活修补测得的因果扎根度：在准确率不低于95%的条件中，扎根度从0.07到0.95不等。能预测权重被编辑后报告是否仍跟随行为的是扎根度而非准确率（秩相关0.97对0.26）；但修补法平均高估编辑后准确率0.14，因为编辑后的状态离开了报告器训练时覆盖的区域。自我—他者优势能较好地给各条件的扎根度排序，但在扎根度已相当可观时其绝对值很小：2.4个百分点的优势对应0.47的扎根度。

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
4. *A reported failed prediction.* We expected a self-model learned first to block later learning of the internal route (the analogue of Kamin blocking). It did not; grounding was higher after the two-phase schedule. We explain why with the theory and a follow-up run.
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

**Conditions.** E1: σ ∈ {0, 0.1, 0.3, 1} × τ ∈ {0, 0.3, 1, 3} × 3 bypass depths = 48 cells, plus a reporter with no input route as a reference. E2: σ = τ = 0 with 2 hidden layers, α ∈ {0.1, 0.3, 1, 3}, under Adam and under plain SGD (learning rate 0.02, 6,000 steps). E3: the input route alone is trained first for 2,500 steps and then both routes are trained for 2,500 more. E4 (run after seeing E3): training trajectories to 20,000 steps. E1 to E3 use 6 seeds, each with its own teacher and agent; E4 uses 3. Cell values are means over seeds, with standard errors in `results/summary.json`.

The mapping to Section 4 is: σ plays the role of σ, τ of τ, and bypass depth controls the self-model error ρ. The mapping is qualitative. The network task is classification, the routes are nonlinear and training is finite, so we test the direction of each effect, not the formula's values.

EOF_PLACEHOLDER
