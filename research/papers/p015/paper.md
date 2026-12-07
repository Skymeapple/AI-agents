# Long-Task Difficulty Transfers Across Agents, Not Across Lengths: Forecasting AI Agents on Multi-Day Tasks from METR's Run Logs

**Code and data:** `code/` (run `bash code/run_all.sh`); all outputs are in `results/`. Every number in this paper comes either from that code, run on METR's public run logs, or from a cited source. Each use says which.

---

## Abstract

Can AI agents complete tasks that take a human days or weeks? The main public evidence is METR's *time horizon*: success against human task length, fitted per agent and extrapolated. Any such forecast needs the difficulty of tasks longer than those an agent has been measured on. It can come from two places: from the agent's own shorter tasks, extrapolated in length, or from *other* agents' runs on the long tasks, with the new agent placed by its short-task runs (item-response linking). We compare the two routes on METR's Time Horizon 1.1 run logs (23,235 runs, 20 agents, 228 tasks).

**Theory.** From one agent's runs, how difficulty moves with length is not identified beyond the observed lengths, and replicate runs do not change that (classical; we restate the Oakes copula duality as a location–shape reading). Across agents, a long task's location *is* identified from other agents' runs on it, under an agent-invariant ordering of tasks (Proposition 4). The price is an agent × length interaction that cannot be tested for a new agent but can be tested among agents already measured. One run carries Fisher information *p*(log *p*)²/(1 − *p*) about a task's location: maximal near *p* = 0.2, vanishing as *p* → 0.

**Evidence.**

- *Across agents beats across lengths.* Holding out each agent's runs on tasks ≥ 1 h, learning those tasks' difficulty from the other 16 agents and placing the held-out agent by its sub-hour runs forecasts its mean pass@1 with bias +0.04 and mean absolute error (MAE) 0.071. Extrapolating the agent's own sub-hour runs in length gives MAE 0.148 (nonparametric frailty model) and 0.210 (METR's logistic). The paired MAE reduction is 0.077, 95% family-bootstrap interval [0.039, 0.185] (40 resamples, every model refitted). In a chronological backtest that calibrates long tasks only on agents released before 1 November 2025, the six later frontier agents' success on ≥ 4 h tasks is forecast with MAE 0.065 (largest error 0.11), against 0.144 for length extrapolation (largest 0.33).
- *Why length extrapolation fails on this suite.* Tasks of 15–60 human minutes are easier, for all agents alike, than the suite-wide power law implies (posterior mean shift −2.0 [−2.5, −0.9] in log hazard), so models calibrated below 1 h learn too flat a rise of difficulty and overpredict 1–4 h tasks by +0.15 [+0.03, +0.28] (140 resamples).
- *What calibration costs.* One run per reference agent on each long task is as good as all runs (MAE 0.069 vs 0.071); four reference agents nearly so (0.081). Runs from agents that solve fewer than 15% of long tasks do not help (0.138, worse than no long-task runs at all, 0.098).
- *The price is visible.* With a shared non-parametric length map, agent-specific elasticities rise with release date (Spearman +0.78 [+0.34, +0.81]; +0.42 per year). Simulated ceiling and floor effects under no interaction give a 95% range of [−0.22, +0.13] per year, and none of 60 simulations reaches the observed value. Newer agents' success falls off more steeply with length. Calibration by older agents is therefore biased upward for newer ones, and an ability-shift extrapolation to multi-day tasks is biased in the same direction.
- *Replicates.* Given pass@1 at a longer length, short-task heterogeneity predicts pass^2 and pass^4 there to within 0.05 on average. Predicting pass^4 = pass@1 misses by +0.07 to +0.10, and ignoring heterogeneity misses pass^2 and pass^4 by −0.08 to −0.18. A power analysis of the real 20-agent test shows only moderate power (0.3–0.7) against a 1.6-fold widening of the difficulty spread. At 1–4 h the observed errors lean toward a widening or a block of impossible tasks.
- *Design and bounds.* One run on each of *R* new long tasks gives 1.75 times lower RMSE for pass@1 than *R*/4 tasks × 4 runs, about three times the budget. With location left free below 4 h, the estimated elasticity beyond 4 h is steep (≥ 2.5 at the profile maximum for 6 of 7 frontier agents), and success on a random 40-hour suite task has profile upper limits of 0.05–0.36. Lower limits are not identified. Success at 160 h is not identified.

Neither shorter tasks nor replicates can show whether agents will complete multi-day tasks. Calibrated runs on multi-day tasks can: one run each by several current agents that at least occasionally succeed. Until such runs exist, forecasts rest on a length extrapolation that already failed once inside METR's range, and on an agent × length interaction that currently makes them optimistic. Part of what we call location error may instead be a growing share of impossible or mis-scored long tasks, which none of our tests can separate from difficulty.

## 中文摘要

AI 智能体能否完成人类需要数天乃至数周的任务？目前主要的公开证据是 METR 的"时间跨度"（time horizon）：对每个智能体拟合成功率随人类完成时长的变化，再向更长任务外推。任何此类预测都需要知道比该智能体已测任务更长的任务有多难。这一信息有两个来源：一是把该智能体自己在短任务上的表现沿时长外推；二是从*其他*智能体在长任务上的运行中学习长任务的难度，再用新智能体在短任务上的运行确定其能力位置（即项目反应理论中的"链接"）。我们在 METR Time Horizon 1.1 的公开运行日志（20 个智能体、228 个任务、23,235 次运行）上比较这两条路径。

**理论。** 仅凭单个智能体的运行结果，难度如何随时长变化在观测范围之外不可识别，重复运行也不改变这一点（经典结论；我们把 Oakes copula 对偶重新表述为"位置—形状"的读法）。而在跨智能体的设定下，只要各智能体对任务难度的排序一致，长任务的位置就可以由其他智能体在该任务上的运行识别（命题 5）。代价是一种"智能体 × 时长"交互：对新智能体无法检验，但可以在已测智能体之间检验。单次运行关于任务位置的 Fisher 信息为 *p*(log *p*)²/(1 − *p*)，在 *p* ≈ 0.2 处最大，*p* → 0 时趋于零。

**证据。**

- *跨智能体优于跨时长。* 对每个智能体留出其在 ≥1 小时任务上的运行，用其余 16 个智能体学习这些任务的难度，并用该智能体在 1 小时以内任务上的运行确定其位置，对其平均 pass@1 的预测偏差为 +0.04，平均绝对误差（MAE）0.071；而把该智能体自己的短任务表现沿时长外推，MAE 为 0.148（非参数 frailty 模型）和 0.210（METR 的 logistic）。配对的 MAE 降幅为 0.077，95% 任务族 bootstrap 区间 [0.039, 0.185]（40 次重抽样，所有模型重新拟合）。在按时间顺序的回测中，只用 2025 年 11 月 1 日之前发布的智能体标定长任务，之后发布的 6 个前沿智能体在 ≥4 小时任务上的成功率预测 MAE 为 0.065（最大误差 0.11），沿时长外推则为 0.144（最大误差 0.33）。
- *为何沿时长外推在该套件上失败。* 对所有智能体而言，15–60 分钟的任务都比全套件的幂律所隐含的更容易（对数风险的后验平均偏移 −2.0，区间 [−2.5, −0.9]）。因此用 1 小时以内任务校准的模型学到的难度增长过于平缓，对 1–4 小时任务高估 +0.15，区间 [+0.03, +0.28]（140 次重抽样）。
- *标定的代价。* 每个参照智能体在每个长任务上只跑一次，与使用全部运行一样好（MAE 0.069 对 0.071）；四个参照智能体也几乎同样好（0.081）。来自很少解出长任务（成功率低于 15%）的智能体的运行没有帮助（0.138），甚至比完全不用长任务运行（0.098）更差。
- *代价是可见的。* 在共享的非参数时长映射之上允许每个智能体有自己的弹性，该弹性随发布日期上升（Spearman +0.78，区间 [+0.34, +0.81]；每年 +0.42）。在无交互的零假设下模拟天花板和地板效应，得到的 95% 范围为每年 [−0.22, +0.13]，60 次模拟中没有一次达到观测值。较新的智能体的成功率随时长下降得更陡。因此用较早的智能体做标定，会高估较新的智能体；基于能力平移、外推到数天级任务的预测也朝同一方向偏乐观。
- *重复运行。* 给定较长时长上的 pass@1，由短任务学到的异质性对该时长 pass^2 与 pass^4 的预测平均偏差在 0.05 以内；若直接令 pass^4 = pass@1，偏差为 +0.07 至 +0.10；若忽略异质性，pass^2 与 pass^4 的偏差为 −0.08 至 −0.18。对真实的 20 个智能体检验所做的功效分析表明，它对难度离散度扩大 1.6 倍这一备择只有中等功效（0.3–0.7）。在 1–4 小时上，观测误差偏向离散度扩大或存在一批不可能完成的任务。
- *设计与界。* 在 *R* 个新长任务上各跑一次，其 pass@1 的均方根误差比"*R*/4 个任务各跑 4 次"低 1.75 倍，约相当于三倍预算。若 4 小时以下的位置不加约束，4 小时以上的弹性估计很陡（7 个前沿智能体中有 6 个在剖面极大处 ≥2.5）；前沿智能体在随机 40 小时套件任务上成功率的剖面上限为 0.05–0.36，下限无法识别。160 小时的成功率无法识别。

能否完成数天级任务，短任务和重复运行都无法回答。能回答的是数天级任务上经过标定的运行：由几个至少偶尔能成功的现有智能体各跑一次。在此之前，相关预测依赖于一种已在 METR 自身范围内失败过一次的时长外推，以及一种目前使预测偏乐观的"智能体 × 时长"交互。我们所说的"位置误差"中，可能有一部分其实来自长任务中不可能完成或评分有误的任务比例上升；我们的任何检验都无法把它与难度区分开。

---
## 1 Introduction

METR's time horizon is the most widely used quantitative evidence on whether AI agents can do long work (Kwa et al., 2025; METR, 2026). Agents attempt software, ML-engineering and cybersecurity tasks whose length is calibrated by human completion time (Rein et al., 2025; Wijk et al., 2024). A logistic curve in log human time is fitted per agent, and the *50% time horizon* is where predicted success is one half. Extrapolating its growth is how one arrives at agents that complete tasks "that currently take humans days or weeks" (Kwa et al., 2025). METR itself warns that horizons above 16 h are unreliable on the current suite (METR, 2026), that modelling choices move recent horizons substantially (METR, 2026b), and, after adding a new suite of longer tasks (TH2), that those tasks are "generally a harder set of tasks at a fixed time horizon", which can make progress appear to decelerate (METR, 2026c).

Every such forecast must answer one question: how hard is a task of a length nobody has measured yet, for an agent that has not yet been run on it? Two kinds of transfer can answer it.

- **Across lengths.** Fit how success falls with length on the tasks an agent has done, and extrapolate to longer ones. This is what horizon extrapolation does.
- **Across agents.** Learn how hard each long task is from *other* agents' runs on it, place the new agent by its runs on short tasks, and predict. This is item-response *linking* (Kolen and Brennan, 2014), used for time horizons by BRIDGE (Liu et al., 2026) and Nguyen and Fithian (2026), but, as far as we know, never tested as a *forecast* of long-task success against length extrapolation.

The classical theory of duration data says that the first route has an unidentified direction: from one agent's runs, how difficulty moves with length cannot be separated from drift in the task population (Elbers and Ridder, 1982; Heckman and Singer, 1984b; Theorem 1). Replicate runs do not remove it; they extend identification in hazard, not in length (Oakes, 1989; Honoré, 1993; Zhao, 2026; Theorem 2). The second route has no such gap, but it assumes that tasks are ordered the same way for every agent. This paper puts the two routes side by side on METR's public run logs.

**Findings.**

1. **Long-task difficulty transfers across agents, not across lengths** (Sec. 5.2). Holding out each agent's runs on tasks of 1 h and longer, a model that learns those tasks' difficulty from the other agents and places the held-out agent by its sub-hour runs forecasts its mean success with bias +0.04 and mean absolute error (MAE) 0.071. Extrapolating the same agent's sub-hour runs in length (nonparametric frailty model) gives MAE 0.148, and METR's logistic 0.210. In a chronological backtest that uses only agents released before 1 November 2025 to calibrate the long tasks, the six later frontier agents' success on ≥ 4 h tasks is forecast with MAE 0.065 (largest single-agent error 0.11), against 0.144 (largest 0.33) for length extrapolation.
2. **Why length extrapolation fails here: a shared feature of the suite** (Sec. 5.2). Tasks of 15–60 human minutes are easier than the suite-wide power law implies, for all agents alike (a posterior mean shift of −2.0 [−2.5, −0.9] in log hazard). A model calibrated below 1 h therefore learns too flat a rise of difficulty with length. This agrees in direction with the near-flat 2–30 min stretch in the spline difficulty map of Nguyen and Fithian (2026).
3. **What calibration costs** (Sec. 5.2, Prop. 4d). One run per reference agent on each long task is as good as all runs (MAE 0.069 vs 0.071); four reference agents are nearly as good (MAE 0.081). Runs from agents that rarely solve long tasks do not help and bias forecasts upward (MAE 0.138, against 0.098 with no long-task runs at all). The Fisher information of one run about a task's location is *p*(log *p*)²/(1 − *p*), which peaks near *p* = 0.2 and vanishes as *p* → 0.
4. **The price of cross-agent transfer is visible: newer agents' success falls more steeply with length** (Sec. 5.3). Allowing an agent-specific elasticity on top of a shared non-parametric length map, the elasticity rises with release date (Spearman correlation +0.78 [+0.34, +0.81]; slope +0.42 per year [+0.19, +0.70]), far outside what ceiling and floor effects produce under the null of no interaction (95% range of the slope [−0.22, +0.13] per year; none of 60 simulations reaches the observed value). This is the agent × length interaction that Prop. 4(c) leaves untestable for a new agent. It biases calibration by older agents upward for newer ones, and an ability-shift extrapolation to multi-day tasks inherits the same optimism.
5. **Given pass@1, the replicate structure at longer lengths follows from short tasks** (Sec. 5.4), now with a power analysis of the real 20-agent test (power only 0.3–0.7 against a 1.6-fold widening of the difficulty spread). It is consistent with a length-invariant heterogeneity shape but cannot exclude a moderate widening.
6. **Design** (Sec. 5.5). Sampling new long tasks with replacement, one run on each of *R* tasks gives 1.75 times lower RMSE for pass@1 than *R*/4 tasks × 4 runs, i.e. about three times the budget, the Kish (1965) design effect at *H* ≈ 0.7.
7. **Day-length bounds** (Sec. 5.6), recomputed with the location left free below 4 h, as the round-3 review asked: the elasticity beyond 4 h is steep and often at the edge of its grid, and success on a random 40-hour suite task has profile upper limits of 0.05–0.36 for frontier agents, with lower limits not identified.

The answer to "can agents complete multi-day tasks?" that follows is a statement about measurement. Neither replicates nor shorter tasks can settle it; what settles it is running current agents, once each, on many multi-day tasks that they at least occasionally solve. Until then, forecasts of multi-day success rest on an extrapolation in length that failed once inside METR's own range, and on an agent × length interaction that on current evidence makes such forecasts optimistic.

All empirical results are re-analyses of METR's public run logs. We ran no agents.

## 2 Related Work

**Time horizons and their statistics.**

- Kwa et al. (2025) introduced the 50% time horizon on HCAST (Rein et al., 2025), RE-Bench (Wijk et al., 2024) and SWAA. Time Horizon 1.1 expanded the suite to 228 tasks (METR, 2026). METR (2026b) shows that the logistic fit is sensitive to easy-task performance. METR (2026c) reports that a new suite of longer tasks (TH2) is harder at a fixed time horizon than TH1.1 and discusses the resulting artificial deceleration; its run-level data are not in the public repository we use.
- BRIDGE (Liu et al., 2026) fits an IRT model in which latent difficulty is roughly linear in log human time. Nguyen and Fithian (2026) relax linearity with splines and IRT. Their fitted map from human time to AI difficulty is nearly flat between 2 and 30 minutes and close to linear elsewhere, so a horizon jump from 30 min to 5 h is much harder than one from 3 to 30 min. Our Sec. 5.2 finds a related feature (tasks of 15–60 min are unusually easy) from a different model and shows what it does to length extrapolation. Their work estimates horizons; ours tests forecasts of held-out and future agents on held-out lengths.
- LessWrong (2026a) fits crossed task × model item-response models and documents that tasks of equal length are solved months apart; LessWrong (2026b) contrasts typical-task and marginal horizons.

**Frailty and hazard shape on METR data.**

- Ord (2025) proposed a constant per-minute hazard; a Weibull fit by Gus Hamilton, reported by Ord (2026), found a pooled shape near 0.6. Public analyses pointed out the frailty objection (LessWrong, 2026a; Reasoning Under Uncertainty, 2026; Mahendrakar, 2026; Vaupel et al., 1979).
- **Zhao (2026)** proves that log-logistic horizon curves with slope ≤ 1 are mixtures of constant hazards, shows that under conditionally independent runs the pass^2 curve is the pass@1 curve shifted by 1/*k* on the log₂ axis (the *j* = 2 Weibull case of our Theorem 2), estimates 1/*k* on TH1.0 and TH1.1, and (version 2) studies what end-of-task and checkpoint data can test about a prefix assumption under which *k* is a within-task hazard. We read it only through its abstract and extracts.
- **Merlet (2026)** estimates reliability-adjusted (pass^*k*) horizons on the same data, with intraclass correlations of 0.68–0.87 and a geometric-mean ratio of 2.39 between capability and reliability horizons on TH1.1.

**Classical identification and linking.** Elbers and Ridder (1982) and Heckman and Singer (1984b) established when the mixed proportional hazards model separates duration dependence from heterogeneity; Heckman and Singer (1984a) introduced the NPMLE treatment of the heterogeneity distribution (Kiefer and Wolfowitz, 1956); Honoré (1993) showed that multiple spells give strong identification. Oakes (1989) showed that shared frailties induce Archimedean copulas. Whether a conditional copula depends on a covariate is the "simplifying assumption" of conditional-copula theory, with tests by Acar, Craiu and Yao (2013), Derumigny and Fermanian (2017) and Gijbels, Omelka and Veraverbeke (2017); our shape check is a special case. Placing new examinees on items calibrated by earlier ones is test linking (Kolen and Brennan, 2014). Kish (1965) gives the design effect 1 + (*m* − 1)ρ.

**Repeated sampling and long-horizon execution.** τ-bench (Yao et al., 2024) introduced pass^*k*; Chen et al. (2021) gave the unbiased pass@*k* estimator; Schaeffer et al. (2025) related power-law pass@*k* scaling to the left tail of per-problem success. Sinha et al. (2025) find that models err more once their own errors are in context. Vending-Bench (Backlund and Petersson, 2025) and TheAgentCompany (Xu et al., 2024) document derailment on long work. PlanBench (Valmeekam et al., 2023) and LLM-Modulo (Kambhampati et al., 2024) concern planning with and without verifiers.
## 3 Theory

**Setup.** Agent *a* attempts task *i*, which has human length *T*ᵢ. Its success probability is *p*ₐᵢ = exp(−Λₐᵢ) ∈ [0, 1], and its runs are conditionally i.i.d. Bernoulli(*p*ₐᵢ) given the task. For one agent write *S̄*(*T*) = E[*p* | *T*] (pass@1), *M*ⱼ(*T*) = E[*p*^*j* | *T*] (population pass^*j*) and pass@*m*(*T*) = 1 − E[(1 − *p*)^*m* | *T*]. A **multiplicative frailty model** is Λᵢ = *Z*ᵢ Λ₀(*T*ᵢ). **Invariance** means *Z* ⟂ *T* with law *G*. In the Weibull case Λ₀ = *cT^k*, and *k* is the *hazard-length elasticity*.

### 3.1 Background: what one agent's runs identify (classical)

- (F1) Pooled curves generated by per-task constant hazards are exactly the completely monotone survival functions (Feller, 1971; Proschan, 1963).
- (F2) Under invariance with non-degenerate *G*, the local pooled shape d log(−log *S̄*)/d log *T* is strictly below *k* (the survival form of Zeger et al., 1988).
- (F3) With ≥ 2 replicates, *H*(*T*) = Var(*p* | *T*)/[*S̄*(1 − *S̄*)] is identified. It is the intraclass correlation of runs within tasks.

**Theorem 1 (single-agent non-identification; classical).** (a) For any number of replicates, the law of one agent's run outcomes depends on the task population only through the law of (*T*, *p*). (b) For any law of (*T*, *p*) with *p* ∈ (0, 1] and any increasing Λ₀, the dependent frailty *Z* := −log *p*/Λ₀(*T*) reproduces it (never-solved tasks only as the limit *Z* → ∞). (c) If log *Z* | *T* = δ log *T* + ε with ε ⟂ *T* and Λ₀ = *cT^k*, the data depend on (*k*, δ) only through *k* + δ.

*Proof.* (a) Given *p*, runs are i.i.d. Bernoulli(*p*). (b) By construction. (c) log Λ = log *c* + (*k* + δ) log *T* + ε. ∎

These are single-spell statements of the kind made by Elbers and Ridder (1982) and Heckman and Singer (1984b). Replicates are multiple spells with a shared frailty (Honoré, 1993).

**Theorem 2 (replicate–length duality; Oakes, 1989).** Under invariance, *M*ⱼ(*T*) = 𝓛_G(*j*Λ₀(*T*)) and *S̄*(*T*′) = 𝓛_G(Λ₀(*T*′)), where 𝓛_G(*x*) = E_G e^(−*xZ*). Hence *M*ⱼ(*T*) = *S̄*(Λ₀⁻¹(*j*Λ₀(*T*))) wherever *j*Λ₀(*T*) lies in the observed range of Λ₀. (i) The map φⱼ(*T*) = Λ₀⁻¹(*j*Λ₀(*T*)) is identified with *G* free; in the Weibull case φⱼ(*T*) = *j*^(1/*k*)*T* (the *j* = 2 case is in Zhao, 2026). (ii) With *n* replicates on tasks up to *T*_max, 𝓛_G is identified on [0, *n*Λ₀(*T*_max)]; which *length* corresponds to a hazard level beyond *T*_max is not. Replicates extend identification in hazard, not in length.

**Corollary 2.1 (location–shape reading of Theorem 2).** Theorem 2 holds for an *arbitrary* (not necessarily monotone or power-law) location function. Write Λ₀(*T*) = e^(*a*(*T*)) and *Z* = e^*V*, *V* ⟂ *T*. Then:

- (a) The law of *p* | *T* is that of exp(−*s* e^*V*) with *s* = 𝓛⁻¹(*S̄*(*T*)), where 𝓛(*x*) = E exp(−*x* e^*V*). So *M*ⱼ(*T*) = ψⱼ(*S̄*(*T*)) with ψⱼ = 𝓛(*j* 𝓛⁻¹(·)), and pass@*m* follows by expanding (1 − *p*)^*m*. (𝓛 is strictly decreasing whenever e^*V* > 0 a.s.; if *V* has an atom at +∞, i.e. impossible tasks, 𝓛 is bounded below by that mass and 𝓛⁻¹ is defined only above it.)
- (b) *a*(*T*\*) outside the observed lengths is not identified by them; given the law of *V*, it is identified by *S̄*(*T*\*) alone.
- (c) *Testable implication.* At a target length, observed pass^*j* must equal ψ̂ⱼ(observed pass@1). This is a test of the *simplifying assumption* of conditional-copula theory, that the copula of the runs does not depend on the covariate (here *T*) while the margins may (Acar, Craiu and Yao, 2013; Derumigny and Fermanian, 2017; Gijbels, Omelka and Veraverbeke, 2017), specialised to an Archimedean diagonal and to exchangeable replicates.
- (d) (*a*, *V*) are identified only up to a common translation. The "location error" of a forecast is therefore a *convention*: we normalise *V̂* on the training window and define the location error Δ at a target band as the shift that reproduces its observed pass@1. A correct predicted law of *p* at *T*\* requires â(*T*\*) + *V̂* =ᵈ *a*(*T*\*) + *V*; correct location and shape is sufficient, not necessary.

*Proof.* Substitute Λ₀ = e^*a* in Theorem 2; (b) is Theorem 1(b) restricted to the observed lengths; (c) is (a); (d) (*a* + *c*, *V* − *c*) gives the same model. ∎

This is a restatement, not a new result: in shared-frailty models covariates act on the margins and not on the Archimedean copula. We use it only as a diagnostic (Sec. 5.4). It does *not* cover drift that changes the spread of difficulty with length (Theorem 1(c) with a heteroskedastic ε).

**Proposition 3 (sharp retry bracket).** Let *S̄* = E *p*, *Q* = 1 − *S̄*, *H* as in F3, all at fixed *T*, and *r* = *S̄* + *HQ*. For every *m* ≥ 1,

  (*S̄*/*r*)[1 − (1 − *r*)^*m*]  ≤  pass@*m*  ≤  1 − *Q*(*Q* + *H S̄*)^(*m*−1),

attained by two-point laws of *p* on {0, *r*} (lower) and {1 − *Q* − *H S̄*, 1} (upper). For *m* = 2 they coincide.

*Proof.* Let *q* = 1 − *p* and *f*(*q*) = *q^m*, so *f*‴ ≥ 0; E *q* = *Q* and E *q*² = *Q*² + *H S̄ Q* are fixed. Lower bound on E *f*: with *b* = E *q*²/*Q*, the quadratic *h* interpolating *f* at 0 and doubly at *b* satisfies *f* − *h* = *f*‴(ξ)*q*(*q* − *b*)²/6 ≥ 0, so E *f* ≥ *Q b*^(*m*−1), attained on {0, *b*}. Upper bound: with *a*₀ = *Q*(1 − *H*), *h* interpolating *f* doubly at *a*₀ and at 1 gives *f* − *h* = *f*‴(ξ)(*q* − *a*₀)²(*q* − 1)/6 ≤ 0, attained by *q* on {*a*₀, 1}. ∎

### 3.2 What other agents' runs identify

Theorem 1 is about *one* agent. Every agent in a suite attempts the same tasks, which suggests a different route to the location of long tasks: learn it from the other agents.

**Assumption A1 (agent-invariant task location).** There are task locations *b*ᵢ (arbitrary real numbers, with no assumed relation to *T*ᵢ) and agent parameters (μₐ, λₐ > 0, τₐ ≥ 0) such that

  log Λₐᵢ = μₐ + λₐ *b*ᵢ + τₐ *w*ₐᵢ,  with *w*ₐᵢ i.i.d. N(0, 1) independent of everything else.

A1 is the cloglog crossed random-effects model we fit (`code/crossed.py`), with the length map absorbed into *b*ᵢ. In psychometric terms it is an item-response model with item location *b*ᵢ, and using it to place a new agent on old items is *linking* (Kolen and Brennan, 2014).

**Proposition 4 (cross-agent identification and its price).** Let a target agent *a*\* have runs only on a task set 𝒮 (for example the tasks shorter than *C*), and let reference agents *r* have runs on all tasks. Under A1:

- (a) For any task *i*, the reference agent's mean success *p̄*ᵣᵢ = E_w exp(−exp(μᵣ + λᵣ*b*ᵢ + τᵣ*w*)) is strictly decreasing in *b*ᵢ, so *b*ᵢ is identified from reference runs on task *i* alone, given the reference parameters. No assumption on how *b* depends on *T* is used.
- (b) If *b* takes at least two values on 𝒮, (μ_{a\*}, λ_{a\*}) are identified from the target's runs on 𝒮 together with the *b*ᵢ there, and τ_{a\*} is identified from its replicates on 𝒮. Hence the target's success on every task outside 𝒮, including all long tasks, is identified. The direction that Theorem 1(c) leaves unidentified across lengths is identified across agents.
- (c) *Price.* A1 can fail through an agent × task interaction. For the target, an interaction confined to tasks outside 𝒮 (e.g. log Λ_{a\*i} gains γ·*g*(*T*ᵢ) for *T*ᵢ ≥ *C*) is not identified by the target's data. For reference agents, whose runs cover all lengths, the same interaction *is* testable. Cross-agent transfer thus trades an untestable length extrapolation for an agent extrapolation whose analogue can be checked on the agents already measured.
- (d) *Information.* For one run with success probability *p* = exp(−e^η), the Fisher information about the location η is

  *I*(*p*) = *p* (log *p*)² / (1 − *p*).

  It is maximal at *p* ≈ 0.20 (*I* ≈ 0.65), is 0.21 at *p* = 0.01 and 0.05 at *p* = 0.001, and vanishes like *p*(log *p*)² as *p* → 0. A long task's location is learned only from agents that sometimes solve it.

*Proof.* (a) The integrand is strictly decreasing in *b* for λᵣ > 0, and the expectation preserves strict monotonicity. (b) Given *b*ᵢ on 𝒮, the target's mean success on task *i* ∈ 𝒮 is *m*(μ_{a\*} + λ_{a\*}*b*ᵢ; τ_{a\*}) with *m* strictly decreasing; two distinct values of *b* pin down (μ, λ) once τ is fixed, and τ is fixed by the within-task correlation of the target's replicates (F3). The target's success on *i* ∉ 𝒮 is then *m*(μ_{a\*} + λ_{a\*}*b*ᵢ; τ_{a\*}) with *b*ᵢ from (a). (c) Adding γ·*g*(*T*ᵢ)·1{*T*ᵢ ≥ *C*} to the target's log-hazard changes no likelihood term of the target's runs (all in 𝒮) or of the reference runs. (d) dp/dη = *p* log *p*; Bernoulli information is (dp/dη)²/[*p*(1 − *p*)]. ∎

*Remarks.* The proposition is elementary; we state it because it says exactly which assumption replaces which. The empirical questions it raises are (i) whether cross-agent transfer beats cross-length transfer on real data, (ii) how much calibration (which agents, how many runs) it needs, and (iii) whether the agent × length interaction of (c) is present among measured agents. Secs. 5.2–5.3 answer all three on TH1.1. For multi-day tasks (d) is the binding constraint: until some agent solves a multi-day task now and then, its location, and with it every forecast of future agents on it, rests on length extrapolation.
## 4 Data and Methods

**Data.** METR's public Time Horizon 1.1 run logs (`reports/time-horizon-1-1/data/raw/runs.jsonl` at commit `52cb829` of `METR/eval-analysis-public`, the current head of that repository), excluding human-baseline rows:

- 23,235 runs by 20 agents on 228 tasks in 79 families, with a median of 4 runs per agent–task pair;
- by source: 66 SWAA (all ≤ 1 min, 59 solved in every run by every agent), 157 HCAST and 5 RE-Bench;
- lengths from 0.02 to 1,800 min; 55 tasks ≥ 4 h and 5 tasks ≥ 16 h; 162 tasks timed by human baselines, the rest estimated;
- release dates from METR's `release_dates.yaml` at the same commit.

Usage-limit terminations (4.3% of runs) are kept, as METR does. METR's newer TH2 suite (METR, 2026c) has no run-level data in the public repository, so it is not used.

**Within-agent (cross-length) forecasts.** Per agent, a model is fitted on its tasks with *T* < *C* (*C* ∈ {1, 2, 4} h; for *C* = 1 h also with SWAA removed from training). It predicts the equal-task-weight mean pass@1 on target tasks in [*C*, 4*C*) and on all tasks ≥ *C*. We use two models. The first is the **NPMLE frailty model**, P(success | *i*) = exp(−exp(*k* log(*T*ᵢ/60) + *u*ᵢ)) with *u*ᵢ ~ *G* unrestricted on a 105-point grid (Kiefer–Wolfowitz; Heckman–Singer) and *k* profiled (`code/fastnp.py`). The second is **METR's logistic** in log *T*.

**Cross-agent forecasts (`code/22_cross_agent.py`).** We fit the crossed cloglog model of `code/crossed.py` to all runs that are not held out:

  P(success | *a*, *i*) = exp(−exp(μₐ + *k* log(*T*ᵢ/60) + λₐ*u*ᵢ + τₐ*w*ₐᵢ)),

with a common *k*, a Gaussian shared task effect *u*ᵢ, agent loadings λₐ and agent-specific task frailty τₐ*w*ₐᵢ, integrated by Gauss–Hermite quadrature (15 × 9 nodes). The term *k* log *T* + λ*u*ᵢ plays the role of the location *b*ᵢ of A1. Because *u*ᵢ is a random effect, its posterior for a task is driven by whichever agents have runs on it. A held-out agent's forecast on task *i* averages its success probability over the posterior of *u*ᵢ given all retained runs. There are three designs:

- **fold:** agents sorted by release date are split into five folds of four (rank mod 5). For each fold, those agents' runs on tasks ≥ *C* are removed and the model is refitted. The other 16 agents keep all their runs, and the held-out agents keep their runs below *C*.
- **chrono:** at a date *D* ∈ {1 Aug 2025, 1 Nov 2025}, agents released on or after *D* lose their runs on tasks ≥ *C*. Long-task difficulty is then learned only from agents released before *D*. This gives 8 and 6 target agents respectively.
- **trend:** as chrono, but the new agents contribute *no* runs. Their μ is extrapolated linearly in release date from the earlier agents' fitted μ, and their λ and τ are set to the earlier agents' medians. This is a forecast from release date alone.

**Uncertainty.** We use a family bootstrap: each draw resamples the 79 families with replacement, uses the same resample for all agents, and refits every model.

- The within-agent forecasts use 140 draws (`code/18_refit_bootstrap.py`). Round 3 had 60.
- The cross-agent forecasts use 40 draws (`code/22_cross_agent.py`). Draw *b* uses the same seed and hence the same families as draw *b* of the within-agent bootstrap, so cross-agent and within-agent errors are *paired* within each draw (`code/28_cross_agent_summary.py` checks that the observed values coincide).
- In 2 of the 40 draws the chronological fit at *C* = 1 h, *D* = 1 Aug 2025 did not converge. These draws are dropped for that configuration only.
- Intervals are 95% percentile intervals. With 40 draws, their limits are coarse.

**Calibration dose (`code/26_anchor_dose.py`).** We rerun the fold design with the reference agents' long-task runs thinned in four ways:

- one random run per agent × task;
- only four random reference agents (five random choices);
- only reference agents with pass@1 < 0.15 on the long tasks;
- no long-task runs at all.

We report point estimates only.

**Agent × length interaction (`code/27_agent_length_interaction.py`, `29_interaction_null.py`).** We fit the crossed model with an agent-specific *k*ₐ and with a *shared* free offset for each length bin (edges 1, 4, 15, 60, 240 and 960 min). The bins let the length map be non-parametric while remaining common to all agents. We relate *k*ₐ to release date (40 bootstrap draws). For the null distribution, we simulate 60 data sets on the real design from the shared-bins model with a *common* *k* and refit the agent-specific model. This shows what ceiling and floor effects alone produce.

**Shape test given pass@1 (Corollary 2.1c) and its power (`code/25_power_sim.py`).** For each agent, band and draw, we shift the training-window NPMLE law in log hazard until it reproduces the band's observed pass@1. We then predict pass^2 and pass^4 (U-statistics over tasks with ≥ 2 or ≥ 4 runs). Three other predictors are given the same observed pass@1:

- beta(*H*), with the training window's intraclass correlation;
- homogeneous, with *p* = pass@1 for every task;
- *H* = 1, with pass^*j* = pass@1 (`code/30_h1_baseline.py`).

For power, we simulate all 20 agents on the shared tasks with their real run counts from the crossed model fitted to TH1.1. Above 1 h the shared task effect's spread is multiplied by 0.4, 0.7, 1, 1.3 or 1.6. A sixth scenario ("Mix") makes 30% of the tasks ≥ 1 h impossible. Each simulated data set is analysed exactly like the real one. There are 25 data sets per scenario.

**Design comparison (`code/23_design_repl.py`).** For each of the 12 agents with 0.1 < pass@1 < 0.9 on tasks ≥ 4 h, the truth is its full-data pass@1, pass^4 and pass@4 on those tasks. Budgets of *R* ∈ {16, 32, 48} new runs are spent in one of two ways:

- **A:** *R* tasks × 1 run;
- **B:** *R*/4 tasks × 4 runs.

Tasks are drawn *with* replacement, so the target is new long tasks, not this set of 55. We repeat the comparison without replacement, as in round 3. pass^4 and pass@4 are obtained from the G-transfer or the beta(*H*) transfer of the < 4 h law, for A and also for B ("B + transfer"), as well as from B's plug-in estimates. There are 1,000 subsamples per cell.

**Long-length success with location free below 4 h (`code/24_bounds_free_location.py`).** For seven frontier agents we fit an NPMLE in which the location is a free offset per bin below 4 h and *c* + *k*_long log(*T*/4 h) above 4 h. We profile *k*_long on [0, 4]. We report success on a random suite task at 8, 16 and 40 h at the profile maximum, and its range over *k*_long in the 95% profile interval (nuisance parameters at their profile values).

**Carried over from rounds 1–3:** the heterogeneity index *H*, the crossed model and task audit (`02`, `08`); the retry bracket (`10`); round-3 LR bounds (`12`, `20`); and the elasticity estimates (`12`, `13`).

## 5 Results

### 5.1 Heterogeneity is large and mostly shared across agents

[Source: `results/heterogeneity_summary.txt`, `results/crossed_summary.txt`, `results/passk_baselines_summary.txt`.]

- **Heterogeneity is large at every length.** Across 89 agent × length strata, the median *H* is 0.61 (IQR 0.49–0.75). By length the stratum medians are 0.67 (1–4 min), 0.72 (4–15 min), 0.47 (15–60 min), 0.68 (1–4 h) and 0.67 (4–16 h). Merlet (2026) reports intraclass correlations of 0.68–0.87 on the same data.
- **It is mostly shared across agents.** In the crossed model, the median agent-specific share of between-task log-hazard variance is 0.19, so about four-fifths of the heterogeneity orders tasks the same way for every agent. This is the empirical basis for A1.
- **Retries.** Proposition 3's bracket contains the observed pass@3 in 98.9% of agent-strata and pass@4 in 96.6%. On held-out task folds, every overdispersed model predicts pass@*m* to within 0.004–0.009, while the homogeneous curve misses by 0.067–0.104.
- **Task audit.** 17 tasks are never solved by any agent. All are HCAST, 13 are ≥ 4 h and 16 have estimated lengths, and in 6 of them some run reached a continuous score ≥ 0.8. 59 SWAA tasks are solved in every run. Rows marked * below remove never-solved targets, which is an outcome-selected filter.

### 5.2 Long-task difficulty transfers across agents, not across lengths

[Source: `results/refit_boot_summary.txt` (140 draws), `results/cross_agent_summary.txt` (40 paired draws), `results/cross_agent_per_agent.csv`, `results/anchor_dose_summary.txt`, `results/fig_cross_agent.png`.]

**Length extrapolation.** Calibrated below 1 h, the NPMLE overpredicts pass@1 on 1–4 h tasks by **+0.152 [+0.026, +0.279]**, and the logistic by +0.197 [+0.079, +0.321]. With SWAA removed from training, the errors are +0.211 [+0.041, +0.319] and +0.291 [+0.152, +0.391]. Calibrated below 4 h, neither model shows detectable bias on ≥ 4 h tasks (+0.022 [−0.095, +0.150] and +0.017 [−0.093, +0.138]). Appendix Table A1 lists all 16 configurations that the script computes. With 140 draws:

- **NPMLE.** The intervals exclude 0 for the 1–4 h band and for all four SWAA-excluded rows except "≥ 1 h\*". They include 0 for ≥ 1 h, 2–8 h, ≥ 2 h (lower limit −0.000) and every all-source row with never-solved targets removed.
- **Logistic.** The intervals exclude 0 in every configuration trained below 1 or 2 h except 2–8 h\* (lower limit −0.033).

**Table 1.** Forecasts of mean pass@1 on long tasks: cross-agent versus within-agent, for the *same* target agents and tasks. Bias is the mean over target agents of (predicted − observed); MAE is the mean absolute error. Brackets: 95% paired family-bootstrap intervals (40 draws). "Own short tasks" models see only the target agent's runs below *C*.

| Design (targets) | Train cut → target | Cross-agent bias | Cross-agent MAE | NPMLE (own short tasks) MAE | Logistic (own short tasks) MAE | MAE difference, cross-agent − NPMLE |
|---|---|---|---|---|---|---|
| fold (20 agents) | < 1 h → [1 h, 4 h) | +0.028 [+0.002, +0.101] | **0.077** | 0.156 | 0.197 | −0.078 [−0.162, −0.005] |
| fold (20) | < 1 h → ≥ 1 h | +0.038 [+0.010, +0.113] | **0.071** | 0.148 | 0.210 | −0.077 [−0.185, −0.039] |
| fold (20) | < 4 h → ≥ 4 h | +0.007 [−0.012, +0.045] | **0.052** | 0.094 | 0.072 | −0.042 [−0.130, −0.018] |
| chrono, D = 1 Aug 2025 (8) | < 1 h → ≥ 1 h | +0.088 [−0.000, +0.238] | **0.120** | 0.233 | 0.322 | −0.113 [−0.238, +0.006] |
| chrono, D = 1 Aug 2025 (8) | < 4 h → ≥ 4 h | +0.050 [−0.044, +0.155] | **0.085** | 0.158 | 0.119 | −0.072 [−0.195, +0.012] |
| chrono, D = 1 Nov 2025 (6) | < 1 h → ≥ 1 h | +0.079 [−0.040, +0.250] | **0.102** | 0.207 | 0.301 | −0.105 [−0.272, −0.015] |
| chrono, D = 1 Nov 2025 (6) | < 4 h → ≥ 4 h | +0.022 [−0.051, +0.180] | **0.065** | 0.144 | 0.129 | −0.080 [−0.192, +0.050] |
| trend (release date only), D = 1 Nov 2025 (6) | — → ≥ 1 h | −0.087 [−0.132, −0.007] | 0.087 | 0.207 | 0.301 | −0.120 [−0.299, −0.055] |
| trend (release date only), D = 1 Nov 2025 (6) | — → ≥ 4 h | −0.097 [−0.156, −0.015] | 0.097 | 0.144 | 0.129 | −0.047 [−0.198, +0.001] |

The reading is as follows:

- **Held-out agents (fold).** Cross-agent transfer halves the MAE of length extrapolation at *C* = 1 h (0.071 against 0.148), and the paired interval excludes 0. Its bias is small but positive (+0.04 [+0.01, +0.11]), a point we return to in Sec. 5.3. At *C* = 4 h it also beats both within-agent models (0.052 against 0.094 and 0.072).
- **The six agents released after 1 November 2025.** Calibrating the long tasks only on earlier agents forecasts their success on ≥ 4 h tasks with MAE 0.065. The per-agent errors are +0.08 (Gemini 3 Pro), −0.05 (GPT-5.1-Codex-Max), +0.11 (Claude Opus 4.5), 0.00 (GPT-5.2), −0.07 (Claude Opus 4.6) and +0.08 (GPT-5.3-Codex). The NPMLE extrapolation from each agent's own < 4 h runs misses GPT-5.2 by −0.33 and Claude Opus 4.5 by +0.19 (`cross_agent_per_agent.csv`). These were the round-3 reviewer's examples of out-of-window failure for exactly the agents of the 40-hour bounds.
- **Release date alone.** With no runs at all from the new agents, extrapolating ability linearly in release date forecasts them with MAE 0.087–0.097, which is no worse than length extrapolation from their own short tasks. The errors are uniformly negative (−0.09 [−0.13, −0.01] on ≥ 1 h), so the late-2025 frontier agents were *ahead* of a linear-in-date ability trend.
- **Uncertainty.** Six or eight agents and 40 draws give wide intervals for the chronological rows. In 85–97% of draws the cross-agent MAE is below the NPMLE MAE (`cross_agent_summary.txt`).
- **Robustness.** With an agent-specific *k* in the cross-agent model, the fold MAE is 0.087 at *C* = 1 h and 0.057 at *C* = 4 h (point estimates).

**Why length extrapolation fails here.** We fit the crossed model to all runs and average each task's posterior shared effect within length bands. The average is the shift in log hazard relative to the common power law (*k* = 1.40), and 15–60 min tasks stand out at **−2.01 [−2.50, −0.86]**. The other bands are 0 min–1 min −0.90 [−1.25, +0.09], 1–15 min −0.14 [−1.19, +1.08], 1–4 h +0.02 [−0.78, +1.56] and 4–16 h −0.13 [−1.12, +0.65].

- Tasks just below 1 h are therefore easier, for every agent alike, than the suite's overall rise of difficulty with length implies. A model calibrated below 1 h learns too shallow a rise and overpredicts the next band.
- The shared bin-offset fit of Sec. 5.3 shows the same dip: the offsets relative to < 1 min are 1.28, 0.97, 0.17, 0.70, 0.77 and 0.36 for 1–4, 4–15, 15–60, 60–240, 240–960 and ≥ 960 min. Against a single power law, the likelihood-ratio statistic for the bins is 13.9 on 6 df.
- This agrees in direction with Nguyen and Fithian (2026), whose spline map from human time to AI difficulty is nearly flat between 2 and 30 min. It also corrects our round-3 text, which cited them for a statement they do not make.
- Because the dip is a property of *tasks*, other agents' runs on the 1–4 h tasks reveal it, while one agent's sub-hour runs cannot.

**Table 2.** What the cross-agent forecast needs (fold design; point estimates; MAE, bias in brackets).

| Reference runs on the long tasks | < 1 h → ≥ 1 h | < 4 h → ≥ 4 h |
|---|---|---|
| all runs of the 16 other agents | 0.071 [+0.038] | 0.052 [+0.007] |
| one run per agent × task | 0.069 [+0.026] | 0.043 [+0.001] |
| all runs of 4 random agents (5 choices) | 0.081 [+0.050] | 0.056 [+0.020] |
| only agents with long-task pass@1 < 0.15 | 0.138 [+0.134] | 0.067 [+0.045] |
| none | 0.098 [+0.086] | 0.059 [+0.027] |

- One run per reference agent on each long task loses nothing. This is the same design economics as Sec. 5.5: distinct observations beat repeated ones when tasks are heterogeneous.
- Runs from agents that rarely solve long tasks are *worse than none*. Prop. 4(d) explains why they add little. An *I*(*p*) of 0.21 at *p* = 0.01 against 0.65 at *p* = 0.2 means that, on tasks it solves 1% of the time or less, a run from such an agent carries a third of the information or less.
- That they *bias* the forecast upward is not explained by information. It is the agent × length interaction of the next section.
- Even with no long-task runs, the crossed model (MAE 0.098) beats per-agent length extrapolation (0.148), because it pools the 20 agents' short-task runs.

### 5.3 The price of cross-agent transfer: newer agents' success falls more steeply with length

[Source: `results/agent_length_interaction_summary.txt`, `results/interaction_null.csv`.]

A1 rules out agent × length interactions. Its simplest violation is an agent-specific elasticity *k*ₐ. With a single power-law map, *k*ₐ rises with release date (Spearman +0.68 [+0.13, +0.80]). That could be an artefact of forcing a power law on a map with a dip (Sec. 5.2), because newer agents operate at longer lengths.

With a *shared* non-parametric length map (free bin offsets common to all agents), the rise remains: Spearman **+0.78 [+0.34, +0.81]**, and the slope is **+0.42 per year [+0.19, +0.70]**. Could ceiling and floor effects alone produce it? Newer agents saturate short tasks and older agents fail long ones. We simulated 60 data sets from the same shared-map model with a *common* *k* and refitted. The null slopes have mean −0.02 and 95% range [−0.22, +0.13], and the null Spearman correlations range over [−0.64, +0.49]. None of the 60 reaches the observed values.

The likelihood-ratio statistic for agent-specific against common *k* is 20.5 on 19 df with the power-law map and 50.9 with the shared bins. We give these numbers but do not lean on them: they depend on the quadrature and on the optimiser (round 3, with finer quadrature, reported 49.6 for the power-law map). The bootstrap and null-simulation results on the trend are the evidence we use.

What this means:

- **Newer agents' success falls off more steeply with task length.** Relative to the shared ordering of tasks, recent progress has been larger on shorter tasks than on longer ones.
- **It explains the positive bias of cross-agent forecasts.** Long tasks calibrated on older, flatter agents look easier to a newer, steeper one: +0.04 in the fold design, and +0.02 to +0.09 in the chronological designs. It also explains why the weakest anchors bias most (Table 2).
- **It matters for multi-day forecasts.** An "ability shift" extrapolation places a future agent on today's difficulty scale. That assumes the same slope in length, and the trend in *k*ₐ says the slope has been rising, so such forecasts of multi-day success are optimistic in the direction of this bias. Prop. 4(c) says the interaction cannot be tested for an agent on lengths where no agent has runs.

### 5.4 Given pass@1, the replicate structure follows, with moderate power

[Source: `results/refit_boot_summary.txt`, `results/h1_baseline.txt`, `results/power_sim_summary.txt`, `results/fig_transfer.png` (a, b).]

**Table 3.** Error in pass^2 and pass^4 predicted *given the observed pass@1* of the target band: mean over 20 agents of (predicted − observed), with 140-draw intervals. "H = 1" predicts pass^*j* = pass@1. Homogeneous intervals all exclude 0, and *H* = 1 intervals all exclude 0 (`h1_baseline.txt`).

| Train → target | Obs. pass^4 | pass^2: G-transfer | pass^2: beta(*H*) | pass^4: G-transfer | pass^4: beta(*H*) | pass^4: homogeneous | pass^4: *H* = 1 |
|---|---|---|---|---|---|---|---|
| < 1 h → [1 h, 4 h) | 0.238 | −0.016 [−0.038, +0.023] | +0.001 [−0.042, +0.029] | −0.047 [−0.080, +0.028] | −0.008 [−0.085, +0.042] | −0.179 | +0.099 |
| < 1 h → ≥ 1 h | 0.157 | −0.010 [−0.020, +0.012] | −0.004 [−0.037, +0.019] | −0.021 [−0.041, +0.015] | −0.009 [−0.064, +0.031] | −0.136 | +0.082 |
| < 1 h, no SWAA → ≥ 1 h | 0.157 | −0.016 [−0.025, +0.013] | −0.006 [−0.043, +0.017] | −0.029 [−0.044, +0.020] | −0.010 [−0.070, +0.028] | −0.136 | +0.082 |
| < 2 h → ≥ 2 h | 0.121 | −0.007 [−0.031, +0.013] | −0.003 [−0.027, +0.013] | −0.012 [−0.057, +0.014] | −0.005 [−0.043, +0.022] | −0.109 | +0.072 |
| < 4 h → ≥ 4 h | 0.130 | +0.007 [−0.015, +0.021] | +0.008 [−0.005, +0.020] | +0.008 [−0.031, +0.034] | +0.014 [−0.008, +0.034] | −0.116 | +0.076 |

**Per-agent fit.** The per-agent mean absolute pass^4 error is 0.022–0.047 for beta(*H*) and 0.041–0.081 for the G-transfer, the latter largest at 1–4 h. `fig_transfer.png` (b) shows frontier agents whose pass^4 the G-transfer underpredicts by 0.1–0.2.

**The beta transfer is not a test of Corollary 2.1.** The best predictor, beta(*H*) at constant *H*, is not a shape-invariant model, because under shape invariance *H* varies with *S̄*. Its success supports the simpler statement that *H* is roughly constant in length (Sec. 5.1; Merlet, 2026). The G-transfer, which *is* the Corollary 2.1 predictor, does somewhat worse.

**Power (Table 4).** We analysed simulated TH1.1-shaped data exactly like the real data.

**Table 4.** Shape test against changes of spread above 1 h: mean of the statistic over 25 simulated data sets (power at the 5% level, with the acceptance region taken from the no-change simulations). Statistic: mean over agents of (predicted − observed) pass^4 given pass@1, target ≥ 1 h.

| Truth above 1 h | G-transfer | beta(*H*) |
|---|---|---|
| spread × 0.4 | +0.031 (0.40) | +0.032 (0.84) |
| spread × 0.7 | +0.017 (0.16) | +0.015 (0.28) |
| no change | +0.008 (size 0.08) | +0.008 (size 0.08) |
| spread × 1.3 | −0.005 (0.08) | −0.006 (0.16) |
| spread × 1.6 | −0.016 (0.36) | −0.015 (0.48) |
| 30% impossible | −0.009 (0.08) | −0.004 (0.12) |
| **observed TH1.1** | **−0.021** | **−0.009** |

- Over ≥ 1 h the observed statistics lie inside the no-change acceptance regions ([−0.023, +0.033] and [−0.014, +0.022]). They are equally close to the 1.6-fold widening, so the test cannot tell the two apart.
- Over [1 h, 4 h) the observed pass^4 statistics fall just *outside* the no-change regions: −0.047 against [−0.033, +0.057] for the G-transfer, and −0.008 against [−0.002, +0.050] for beta(*H*). Both lie in the direction of a widening or of a block of impossible tasks (scenario means −0.025 and −0.029 for the G-transfer).
- With 25 simulations per scenario, the edges of these regions are themselves rough.

**Conclusion of this section, revised from round 3.** The data rule out a strong *narrowing* of difficulty with length, and they rule out ignoring heterogeneity. They are consistent with a length-invariant shape over ≥ 1 h. They cannot exclude a moderate widening, and at 1–4 h they lean toward one. Round 3's sentence that the data "exclude changes of spread" was wrong. Retries and reliability at a longer length remain well predicted from pass@1 there plus an *H* learned on shorter tasks, which is the practically useful part.

### 5.5 Design: spend long-task runs on distinct tasks

[Source: `results/design_repl_summary.txt`, `results/fig_transfer.png` (c).]

**Table 5.** RMSE against the full-data value on tasks ≥ 4 h, mean over 12 agents (bias in brackets), for new tasks drawn with replacement. A = *R* tasks × 1 run; B = *R*/4 tasks × 4 runs. The G and beta columns give pass^4 from pass@1 via the G- or beta(*H*)-transfer of the < 4 h law.

| *R* | pass@1 A | pass@1 B | pass^4 A-G | pass^4 A-beta | pass^4 B plug-in | pass^4 B-beta | pass@4 A-beta | pass@4 B plug-in |
|---|---|---|---|---|---|---|---|---|
| 16 | **0.110** | 0.194 | 0.121 [+0.016] | **0.102** [+0.022] | 0.181 | 0.179 | **0.131** | 0.239 |
| 32 | **0.078** | 0.138 | 0.098 [+0.012] | **0.075** [+0.017] | 0.128 | 0.125 | **0.098** | 0.169 |
| 48 | **0.064** | 0.112 | 0.089 [+0.013] | **0.065** [+0.017] | 0.105 | 0.103 | **0.084** | 0.137 |

- **With replacement, the single-run design has 1.74–1.77 times lower RMSE for pass@1.** That is a variance ratio of 3.0–3.1, the Kish design effect 1 + 3*H* at *H* ≈ 0.7. The reviewer's correction is right: round 3's "about half the RMSE, four times the budget" (ratios 1.93–2.67 without replacement) was inflated by the finite pool of 55 tasks.
- **Replicate metrics.** For pass^4 and pass@4, design A with the beta transfer beats B's plug-in by a factor of 1.6–1.8, and with the G-transfer by 1.2–1.8. Giving B the same transfer does not rescue it (pass^4 0.103–0.179), because its pass@1 estimate is the bottleneck.
- **The qualitative rule survives:** spend new long-task runs on distinct tasks. Its size is three times the budget, not four.

### 5.6 What the data allow at day and week lengths

[Source: `results/bounds_free_location_summary.txt`; round-3 bounds in `results/duality_bounds.csv` and `results/bounds_noswaa.csv`.]

The round-3 reviewer pointed out that our 40-hour bounds imposed one power law over all lengths, including the stretch where Sec. 5.2 shows the power law failing. We refitted with the location free below 4 h and a power law (elasticity *k*_long) only above 4 h.

**Table 6.** Success on a random suite task (all sources) at 8, 16 and 40 h with location free below 4 h. Each cell gives the profile maximum, with the range over *k*_long in its 95% profile interval in brackets. "Edge" means the interval reaches the grid limit *k*_long = 4, so the lower ends at 16 and 40 h are not identified. Last column: round-3 bound (single power law).

| Agent | *k*_long [profile interval] | 8 h | 16 h | 40 h | Round-3 40 h LR bound |
|---|---|---|---|---|---|
| Claude Opus 4.6 | 4.00 [2.50, 4.00] edge | 0.60 [0.58, 0.60] | 0.29 [0.29, 0.40] | 0.10 [0.10, 0.17] | [0.09, 0.42] |
| Claude Opus 4.5 | 1.25 [1.25, 3.75] | 0.44 [0.41, 0.44] | 0.38 [0.27, 0.38] | 0.29 [0.02, 0.29] | [0.04, 0.34] |
| GPT-5.2 | 3.25 [1.25, 4.00] edge | 0.50 [0.48, 0.51] | 0.36 [0.34, 0.43] | 0.10 [0.02, 0.34] | [0.06, 0.38] |
| GPT-5.3-Codex | 4.00 [3.00, 4.00] edge | 0.44 [0.44, 0.44] | 0.23 [0.23, 0.26] | 0.02 [0.02, 0.05] | [0.02, 0.31] |
| GPT-5.1-Codex-Max | 4.00 [2.00, 4.00] edge | 0.36 [0.36, 0.39] | 0.14 [0.14, 0.24] | 0.00 [0.00, 0.11] | [0.00, 0.28] |
| Gemini 3 Pro | 2.75 [0.00, 4.00] edge | 0.34 [0.33, 0.36] | 0.23 [0.21, 0.36] | 0.02 [0.00, 0.36] | [0.03, 0.21] |
| GPT-5 | 3.25 [0.50, 4.00] edge | 0.37 [0.37, 0.38] | 0.23 [0.22, 0.34] | 0.02 [0.00, 0.31] | [0.00, 0.30] |

- **Beyond 4 h, success falls steeply.** *k*_long is ≥ 2.5 at the profile maximum for six of the seven agents. For example, Claude Opus 4.6 falls from 0.60 at 8 h to 0.29 at 16 h.
- **40-hour upper limits are 0.05–0.36** (0.05–0.35 without SWAA), against 0.21–0.42 in round 3. The lower limits are not identified, because *k*_long is unbounded above on our grid for five agents.
- **These are profile ranges over *k*_long with *G* and offsets at their profile values, not full LR sets.** They are narrower than full LR sets would be, and they rest on 55 tasks ≥ 4 h, of which only 5 are ≥ 16 h. We read them as "a random 40-hour task of this suite is probably not solved by any current agent more than about a third of the time", not as point estimates.
- **Coverage.** The round-2 out-of-window LR bounds for the target mean (train < 4 h, targets ≥ 4 h) contain the observed mean for all seven of these agents and for 17 of 20 agents overall, but they are wide ([0.03, 0.51] for GPT-5.2).
- **160 hours.** As in round 3, every bound at 160 h is uninformative and we report none.

### 5.7 Elasticity estimates (context)

[Source: `results/duality_summary.txt`, `results/crossed_summary.txt`, `results/hazard_map_summary.txt`.]

The suite-level hazard-length elasticity depends strongly on which tasks anchor the short end:

| Estimator | Median *k* (IQR) |
|---|---|
| NPMLE frailty, *G* unrestricted (per agent) | 1.77 (1.45–2.09) |
| Crossed Gaussian | 1.78 (1.54–2.06) |
| Within-family contrasts only | 1.42 |
| Crossed Gaussian, never- and always-solved removed* | 1.17 (0.98–1.34) |
| NPMLE, SWAA removed (7 frontier agents) | 2.73 (range 2.14–3.28) |
| Pooled Weibull, no heterogeneity | 0.63 |

Per-agent counts of *k* > 1 ignore that agents share tasks and are descriptive. The spread of these values across estimators is one more reason to treat the *forecast* rather than *k* as the object to test.

## 6 Discussion

**What can be said today about tasks spanning days and weeks.**

- *The binding unknown is the location of long tasks.* Shorter tasks cannot supply it. On TH1.1 the sub-hour length map overpredicted 1–4 h tasks because 15–60 min tasks are unusually easy for every agent, and nothing in an agent's own sub-hour runs could reveal that.
- *Other agents can supply it, but only up to the longest tasks some agent sometimes solves.* Within TH1.1, other agents' runs halve the forecast error. At multi-day lengths no current agent solves the tasks often, and Prop. 4(d) says such runs carry little information.
- *Current evidence makes multi-day forecasts optimistic.* Newer agents' success falls off more steeply with length (Sec. 5.3), so placing a future agent on today's scale by an ability shift overstates its long-task success. Late-2025 agents were also ahead of a linear-in-date ability trend (Sec. 5.2), which pushes the other way. The data do not say which effect dominates at 40 h.
- *Success on a random 40-hour suite task* has profile upper limits of 0.05–0.36 for frontier agents, under a power law beyond 4 h that rests on few tasks. Month-scale success is not identified.

METR's experience with TH2 fits this picture. METR (2026c) reports that the new longer tasks are "generally a harder set of tasks at a fixed time horizon" and that adding them can make progress look slower. In our terms, the location of a new suite's long tasks was not predictable from the old suite's length map. It became measurable once agents were run on them.

**How to measure long tasks.**

1. Build multi-day tasks and run several current agents on each, once. One run per agent × task is as good as all runs (Table 2), and more distinct tasks beat more replicates (Table 5).
2. Prefer calibration agents that sometimes succeed. The information per run peaks near *p* = 0.2 and is a third of that at *p* = 0.01.
3. Forecast new agents by linking them on short tasks, not by extrapolating their own curves in length. Track the agent × length interaction among calibrated agents (the trend in *k*ₐ), because it is the assumption the link rests on.
4. Get pass^*j* and pass@*m* at long lengths from pass@1 there and *H* from shorter tasks. Check this on a small replicated subset, knowing that the check has only moderate power against a widening spread.

**Prospective predictions** for a suite that adds ≥ 40 tasks of 16–80 h, each with runs from ≥ 4 agents with pass@1 in (0.05, 0.5) there:

- (i) Linking a newly released agent through its < 4 h runs forecasts its mean pass@1 on the new tasks with smaller error than extrapolating its own curve in length.
- (ii) The linked forecast is biased upward for agents newer than the calibration agents.
- (iii) *H* on the new tasks is ≥ 0.5 whenever pass@1 is in (0.1, 0.9).

**Implications for agent design.** When *H* is large, re-running the same agent on the same long task buys little (Prop. 3). About four-fifths of the heterogeneity is shared across agents, and recent agents' success falls more steeply with length. Both point to interventions that change the agent–task interaction on long tasks rather than resampling: verified sub-goals, external verifiers (Kambhampati et al., 2024), and memory or hand-off across sessions. Whether the steeper decline reflects within-run error accumulation (Sinha et al., 2025) or something about what long tasks demand cannot be decided from outcome logs. Checkpoint data of the kind Zhao (2026) proposes could decide it.

## 7 Limitations

- **Impossible or mis-scored tasks.** Neither the forecast tests nor the shape test can separate harder long tasks from a growing share of impossible or mis-scored ones. The power analysis shows that the shape test barely reacts to 30% impossible tasks (power 0.08–0.20 over ≥ 1 h). The task audit makes this alternative concrete. 13 of the 17 never-solved tasks are ≥ 4 h, 16 have estimated lengths, and removing them halves several pass@1 errors and puts the corresponding NPMLE intervals across 0 (Table A1). Cross-agent transfer is not immune: a task that is impossible for all agents is also learned as "hard" from other agents, which is correct for forecasting but says nothing about capability.
- **Small numbers of agents and tasks.** The chronological backtests have six or eight target agents, and the cross-agent bootstrap has 40 draws, so its percentile limits are coarse. In 2 draws one chronological configuration did not converge. There are 18 tasks in 1–4 h, 55 tasks ≥ 4 h and only 5 ≥ 16 h.
- **Bootstrap size.** The within-agent bootstrap now has 140 draws, not the 500–1,000 the reviewer suggested. The limits near 0 (for example the −0.000 lower limit for ≥ 2 h) remain unsettled.
- **Model dependence of the cross-agent forecast.** It uses a parametric crossed model: Gaussian shared effect, a common *k* (or agent-specific *k* as a check) and Gaussian agent frailty. The calibration-dose results are point estimates from one random thinning.
- **The agent × length interaction is measured on 20 agents from one suite.** Its null distribution comes from simulation under the fitted model. A different length map, or task-family effects, could change its size. The LR statistics were unstable across fits, and we do not rely on them.
- **Power analysis.** It has 25 data sets per scenario, and it simulates from a Gaussian crossed model. Real departures need not look like a scaled spread.
- **Long-length success.** The free-location fits give profile ranges, not full LR sets, and the elasticity beyond 4 h hits the edge of its grid for five of seven agents. No suite-independent meaning attaches to "a random 40-hour suite task".
- **Replicate independence.** Shared infrastructure failures could inflate within-task correlation. Dropping usage-limit runs did not change the round-1 results.
- **Scope.** The data are METR's automatically scored software, ML and cybersecurity tasks. Real multi-day work involves interruptions, coordination and changing specifications. We ran no agents. TH2 run data are not public, so the prospective predictions above are untested.
- **Prior work read only in part.** We read Zhao (2026), Mahendrakar (2026) and Reasoning Under Uncertainty (2026) only through abstracts and extracts.

## 8 Conclusion

To forecast how an AI agent will do on tasks longer than those it has been measured on, one needs the difficulty of those tasks. On METR's suite, an agent's own shorter tasks gave it wrongly. Tasks just under an hour are unusually easy for every agent, so curves fitted below an hour overpredicted success on 1–4 h tasks. Other agents' runs on the long tasks gave it well enough to halve the forecast error, including for frontier agents released after the calibration agents. That route has a price: it assumes all agents order tasks alike. The data show one systematic departure, in which newer agents' success falls more steeply with length, and it makes cross-agent forecasts, and ability-shift extrapolations to longer tasks, somewhat optimistic.

For the question this paper started from, the public data bound frontier agents' success on a random 40-hour suite task above by roughly 0.05–0.36, and say nothing about weeks. Neither more replicates nor more short tasks will change that. Multi-day tasks that current agents sometimes solve will, with one run each from several agents.
## References

All references were checked to exist by web search in November–December 2026. For items we could read only in part, the text says so.

- Acar, E. F., Craiu, R. V. and Yao, F. (2013). Statistical testing of covariate effects in conditional copula models. *Electronic Journal of Statistics*, 7, 2822–2850.
- Backlund, A. and Petersson, L. (2025). Vending-Bench: A Benchmark for Long-Term Coherence of Autonomous Agents. arXiv:2502.15840.
- Chen, M., et al. (2021). Evaluating Large Language Models Trained on Code. arXiv:2107.03374.
- Derumigny, A. and Fermanian, J.-D. (2017). About tests of the "simplifying" assumption for conditional copulas. *Dependence Modeling*, 5(1), 154–197.
- Elbers, C. and Ridder, G. (1982). True and spurious duration dependence: the identifiability of the proportional hazard model. *Review of Economic Studies*, 49(3), 403–409.
- Feller, W. (1971). *An Introduction to Probability Theory and Its Applications, Vol. II* (2nd ed.). Wiley.
- Gijbels, I., Omelka, M. and Veraverbeke, N. (2017). Nonparametric testing for no covariate effects in conditional copulas. *Statistics*, 51, 475–509.
- Heckman, J. J. and Singer, B. (1984a). A method for minimizing the impact of distributional assumptions in econometric models for duration data. *Econometrica*, 52(2), 271–320.
- Heckman, J. J. and Singer, B. (1984b). The identifiability of the proportional hazard model. *Review of Economic Studies*, 51(2), 231–241.
- Honoré, B. E. (1993). Identification results for duration models with multiple spells. *Review of Economic Studies*, 60(1), 241–246.
- Kambhampati, S., Valmeekam, K., Guan, L., Verma, M., Stechly, K., Bhambri, S., Saldyt, L. and Murthy, A. (2024). Position: LLMs Can't Plan, But Can Help Planning in LLM-Modulo Frameworks. *ICML 2024*, PMLR 235:22895–22907. arXiv:2402.01817.
- Kiefer, J. and Wolfowitz, J. (1956). Consistency of the maximum likelihood estimator in the presence of infinitely many incidental parameters. *Annals of Mathematical Statistics*, 27(4), 887–906.
- Kish, L. (1965). *Survey Sampling*. Wiley.
- Kolen, M. J. and Brennan, R. L. (2014). *Test Equating, Scaling, and Linking: Methods and Practices* (3rd ed.). Springer.
- Kwa, T., West, B., Becker, J., Deng, A., Garcia, K., Hasin, M., Jawhar, S., Kinniment, M., Rush, N., Von Arx, S., et al. (2025). Measuring AI Ability to Complete Long Tasks. arXiv:2503.14499 (NeurIPS 2025).
- LessWrong (2026a). "A(nother) look at METR's time horizon: tasks of the same duration get solved months apart." https://www.lesswrong.com/posts/qHztdHtoXixCWAr7z/
- LessWrong (2026b). "(Updated) METR's data can't distinguish between trajectories (and 80% horizons are an order of magnitude off)." https://www.lesswrong.com/posts/sBEzomgnYJmYHki9T/
- Liu, F., Gala, J., Nilaksh, Bahdanau, D., Reddy, S. and Larochelle, H. (2026). BRIDGE: Predicting Human Task Completion Time From Model Performance. arXiv:2602.07267.
- Mahendrakar, P. (2026). Three Hazards Under One Horizon. Preprint, Zenodo, doi:10.5281/zenodo.23240102. (Read only through abstracts.)
- Merlet, A. (2026). The Reliability Gap: Repeated-Trial Consistency and the Deployable Autonomy Horizon of Frontier AI Agents. Preprint, Research Square, doi:10.21203/rs.3.rs-11447587/v1.
- METR (2026). Time Horizon 1.1. Blog post, 29 January 2026. https://metr.org/blog/2026-01-29-time-horizon-1-1/ ; data: https://github.com/METR/eval-analysis-public (commit 52cb829c7a2efb2d659285c4b1768d191d97f8d2).
- METR (2026b). Impact of modelling assumptions on time horizon results. Note, 20 March 2026. https://metr.org/notes/2026-03-20-impact-of-modelling-assumptions-on-time-horizon-results/
- METR (2026c). AI R&D-relevant model capabilities are improving rapidly and are getting harder to measure. Blog post, 20 November 2026. https://metr.org/blog/2026-11-20-q4-2026-capability-update
- Nguyen, D. T. and Fithian, W. (2026). On the estimation and validity of AI time horizons—a statistical look at the METR plot. arXiv:2610.12466.
- Oakes, D. (1989). Bivariate survival models induced by frailties. *Journal of the American Statistical Association*, 84(406), 487–493.
- Ord, T. (2025). Is there a half-life for the success rates of AI agents? arXiv:2505.05115.
- Ord, T. (2026). Hazard Rates for AI Agents Decline as a Task Goes On. Blog post, 4 February 2026 (analysis by Gus Hamilton). https://www.tobyord.com/writing/hazard-rates-for-ai-agents-decline
- Proschan, F. (1963). Theoretical explanation of observed decreasing failure rate. *Technometrics*, 5(3), 375–383.
- Reasoning Under Uncertainty (2026). "The time-horizon curve cannot tell a half-life from recovery." Substack. https://reasoningunderuncertainty.substack.com/p/the-time-horizon-curve-cannot-tell (read only through search snippets).
- Rein, D., Becker, J., Deng, A., Nix, S., Canal, C., O'Connell, D., Arnott, P., Bloom, R., Broadley, T., Garcia, K., et al. (2025). HCAST: Human-Calibrated Autonomy Software Tasks. arXiv:2503.17354.
- Schaeffer, R., et al. (2025). How Do Large Language Monkeys Get Their Power (Laws)? *ICML 2025*. arXiv:2502.17578.
- Sinha, A., Arun, A., Goel, S., Staab, S. and Geiping, J. (2025). The Illusion of Diminishing Returns: Measuring Long Horizon Execution in LLMs. arXiv:2509.09677.
- Valmeekam, K., Marquez, M., Olmo, A., Sreedharan, S. and Kambhampati, S. (2023). PlanBench. *NeurIPS 2023 Datasets and Benchmarks*. arXiv:2206.10498.
- Vaupel, J. W., Manton, K. G. and Stallard, E. (1979). The impact of heterogeneity in individual frailty on the dynamics of mortality. *Demography*, 16(3), 439–454.
- Wijk, H., et al. (2024). RE-Bench: Evaluating frontier AI R&D capabilities of language model agents against human experts. arXiv:2411.15114.
- Xu, F. F., et al. (2024). TheAgentCompany: Benchmarking LLM Agents on Consequential Real World Tasks. arXiv:2412.14161.
- Yao, S., Shinn, N., Razavi, P. and Narasimhan, K. (2024). τ-bench: A Benchmark for Tool-Agent-User Interaction in Real-World Domains. arXiv:2406.12045.
- Zeger, S. L., Liang, K.-Y. and Albert, P. S. (1988). Models for longitudinal data: a generalized estimating equation approach. *Biometrics*, 44(4), 1049–1060.
- Zhao, R. (2026). Within-task hazards of AI agents: what time-horizon curves, repeated runs and step-level outcomes can identify. arXiv:2611.32415 (v1 title: "…unidentified by time-horizon curves, identified by repeated runs"). (Read only through the abstract and extracts.)

## Appendix A. Every out-of-window configuration

[Source: `results/refit_boot_summary.txt`, 140 family-bootstrap draws with refitting.]

**Table A1.** Out-of-window forecast error of mean pass@1, as the mean over 20 agents of (predicted − observed). Rows marked * remove never-solved target tasks, which is an outcome-selected filter.

| Train on | Target (tasks) | Observed | NPMLE frailty | METR logistic | Median window *k* [CI] |
|---|---|---|---|---|---|
| < 1 h | [1 h, 4 h) (18) | 0.337 | +0.152 [+0.026, +0.279] | +0.197 [+0.079, +0.321] | 1.40 [1.15, 1.96] |
| < 1 h | ≥ 1 h (73) | 0.239 | +0.122 [−0.021, +0.265] | +0.210 [+0.084, +0.332] | 1.40 |
| < 1 h | [1 h, 4 h)* (16) | 0.379 | +0.115 [−0.013, +0.247] | +0.158 [+0.045, +0.295] | 1.40 |
| < 1 h | ≥ 1 h* (58) | 0.300 | +0.067 [−0.074, +0.203] | +0.153 [+0.029, +0.265] | 1.40 |
| < 1 h, SWAA excluded | [1 h, 4 h) | 0.337 | +0.211 [+0.041, +0.319] | +0.291 [+0.152, +0.391] | 0.98 [0.33, 1.82] |
| < 1 h, SWAA excluded | ≥ 1 h | 0.239 | +0.174 [+0.019, +0.327] | +0.346 [+0.168, +0.462] | 0.98 |
| < 1 h, SWAA excluded | [1 h, 4 h)* | 0.379 | +0.173 [+0.005, +0.289] | +0.251 [+0.113, +0.367] | 0.98 |
| < 1 h, SWAA excluded | ≥ 1 h* | 0.300 | +0.119 [−0.037, +0.268] | +0.287 [+0.096, +0.394] | 0.98 |
| < 2 h | [2 h, 8 h) (31) | 0.241 | +0.140 [−0.047, +0.281] | +0.188 [+0.043, +0.335] | 1.36 [1.16, 1.90] |
| < 2 h | ≥ 2 h (62) | 0.193 | +0.147 [−0.000, +0.276] | +0.199 [+0.070, +0.327] | 1.36 |
| < 2 h | [2 h, 8 h)* (24) | 0.311 | +0.065 [−0.096, +0.217] | +0.113 [−0.033, +0.279] | 1.36 |
| < 2 h | ≥ 2 h* (47) | 0.255 | +0.085 [−0.077, +0.200] | +0.137 [+0.002, +0.263] | 1.36 |
| < 4 h | [4 h, 16 h) (50) | 0.221 | +0.009 [−0.106, +0.136] | +0.010 [−0.102, +0.139] | 1.81 [1.46, 2.35] |
| < 4 h | ≥ 4 h (55) | 0.206 | +0.022 [−0.095, +0.150] | +0.017 [−0.093, +0.138] | 1.81 |
| < 4 h | [4 h, 16 h)* (39) | 0.284 | −0.054 [−0.167, +0.070] | −0.054 [−0.166, +0.066] | 1.81 |
| < 4 h | ≥ 4 h* (42) | 0.270 | −0.042 [−0.158, +0.078] | −0.047 [−0.156, +0.067] | 1.81 |

With never-solved targets removed and training below 4 h, the beta transfer overpredicts pass^4 on ≥ 4 h tasks by +0.031 [+0.004, +0.056]. Removing tasks with *p* ≈ 0 makes the target's heterogeneity narrower than the training law's, so this is the expected direction.

Without SWAA, the sub-hour window elasticity falls from 1.40 to 0.98 [0.33, 1.82], which is a flatter rise of difficulty within sub-hour HCAST tasks. The forecast error *rises* (+0.21 for the NPMLE), so the short-end composition is not what drives the 1–4 h overprediction.

Location error Δ by band, training below 1 h, for the 14 agents with pass@1 in (0.05, 0.95) in both [1 h, 4 h) and [4 h, 16 h) (`location_error_bands.csv`): the median Δ is +2.33 and +1.22, and the extra local slope is positive for 6 of 14 agents (without SWAA: +2.70, +1.78, 6 of 14). This is consistent with a location excess between 1 and 4 h. Given the wide intervals, it is also consistent with no change of slope after 4 h.
