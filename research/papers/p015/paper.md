# Heterogeneity Transfers, Length Does Not: What Replicate Runs Can Forecast About AI Agents on Multi-Day Tasks

**Code and data:** `code/` (run `bash code/run_all.sh`); all outputs are in `results/`. Every number in this paper comes either from that code, run on METR's public run logs, or from a cited source. Each use says which.

---

## Abstract

Can AI agents complete tasks that take a human days or weeks? The main public evidence is METR's *time horizon*: a curve of agent success against human task length, fitted to a suite of tasks and extrapolated. METR's logs also contain *replicate runs*, a median of four attempts per agent and task. Several recent analyses, including concurrent work, use replicates to separate between-task heterogeneity ("frailty") from how difficulty grows with length. We ask a forecasting question instead. When a model calibrated on short tasks fails on longer ones, *what* fails, and what does that imply for how long tasks should be measured?

**Theory.** We build on two classical facts. Outcome data identify only the law of per-task success at each length (Elbers and Ridder, 1982; Heckman and Singer, 1984; Honoré, 1993). Under a shared frailty, pass^*j* at one length equals pass@1 at a length with *j* times the cumulative hazard (the diagonal of the Oakes, 1989, copula). Our new result is a **decomposition**. Suppose the *shape* of the difficulty distribution is the same at every length, while its location may move arbitrarily with length. This covers any hazard-length map and any drift of difficulty with length. Then the whole distribution of per-task success at a length, and hence every pass^*j* and pass@*m*, is a fixed function of pass@1 at that length (Proposition 4). Any length-forecast error therefore splits into two parts:

- a one-dimensional *location* error, which no data at shorter lengths can detect;
- a *shape* error, which replicates at the target length can detect.

A corollary is a design rule. Once the shape is known, a fixed budget of new long-task runs is best spent on single runs of distinct tasks.

**Evidence** (23,235 runs by 20 agents on 228 tasks, METR Time Horizon 1.1).

- *Location fails.* Calibrated below 1 h, the nonparametric frailty model overpredicts pass@1 on 1–4 h tasks by +0.15. A full family bootstrap that refits every model gives a 95% CI of [+0.03, +0.28] (60 resamples). METR's logistic form overpredicts by +0.20 [+0.09, +0.32]. Removing the 66 sub-minute SWAA tasks from training makes the error larger (+0.21), not smaller. Calibrated below 4 h, forecasts of 4–30 h tasks show no detectable bias (+0.02 [−0.08, +0.18]).
- *Shape transfers.* Given the observed pass@1 at the target lengths, the heterogeneity law learned below 1 h predicts pass^2 and pass^4 on 1–30 h tasks to within −0.01 and −0.02 on average (CIs include 0). Ignoring heterogeneity misses by −0.10 and −0.14. In simulation the same decomposition flags a change of spread (pass^4 error +0.11) but not a change of location (+0.01).
- *Design.* On the real ≥ 4 h runs of 12 agents, a budget of 32 new runs spent as one run on each of 32 tasks gives about half the RMSE of eight tasks × four runs. This holds for pass@1 (0.058 vs 0.127), pass^4 (0.060 vs 0.120) and pass@4 (0.078 vs 0.156).
- *Long lengths.* Under invariance beyond 4 h, the 95% bounds on frontier agents' success on a random 40-hour suite task have upper limits of 0.21–0.42. With SWAA tasks excluded from the suite, the upper limits are 0.16–0.36. Success at 160 h is not identified.

So on TH1.1 the obstacle to forecasting multi-day performance is a single number per length: where the difficulty distribution sits. Replicates on short tasks measure everything else.

## 中文摘要

AI 智能体能否完成人类需要数天乃至数周的任务？目前主要的公开证据是 METR 的"时间跨度"（time horizon）：在一组任务上拟合智能体成功率随人类完成时长变化的曲线，再向更长任务外推。METR 的日志还包含**重复运行**（每个智能体—任务对中位数 4 次）。已有工作（包括同期工作）利用重复运行区分任务间异质性（frailty）与难度随时长的增长。本文提出一个预测问题：当用短任务校准的模型在长任务上失败时，*究竟是什么*失败了？这对长任务应如何测量意味着什么？

**理论。** 我们建立在两条经典结论之上：仅凭结果数据只能识别各时长下"每任务成功概率"的分布（Elbers 和 Ridder，1982；Heckman 和 Singer，1984；Honoré，1993）；在共享 frailty 下，某一时长的 pass^*j* 等于累积风险为其 *j* 倍的时长上的 pass@1（Oakes 1989 copula 的对角线）。我们的新结果是一个**分解**：只要难度分布的*形状*不随时长改变，而其*位置*可以随时长任意移动（这涵盖任意的风险—时长映射和任意的难度漂移），那么某一时长上每任务成功率的完整分布，从而所有 pass^*j* 与 pass@*m*，都是该时长 pass@1 的固定函数（命题 4）。因此，任何时长外推误差都可以分解为两部分：一是一维的*位置*误差，较短任务上的数据无法检测；二是*形状*误差，可由目标时长上的重复运行检验。由此得到一条设计规则：一旦形状已知，新增的长任务运行预算应当用于在不同任务上各跑一次。

**证据**（METR Time Horizon 1.1：20 个智能体、228 个任务、23,235 次运行）。

- *位置外推失败。* 以 1 小时以内任务校准的非参数 frailty 模型，对 1–4 小时任务的 pass@1 高估 0.15；对所有模型重新拟合的完整任务族 bootstrap 给出 95% 区间 [0.03, 0.28]（60 次重抽样）。METR 的 logistic 形式高估 0.20，区间 [0.09, 0.32]。从训练集中去掉 66 个一分钟以内的 SWAA 任务后，误差变大（0.21）而不是变小。以 4 小时以内任务校准时，对 4–30 小时任务的预测没有可检测的偏差（+0.02，区间 [−0.08, 0.18]）。
- *形状可以迁移。* 给定目标时长上观测到的 pass@1，由 1 小时以内任务学到的异质性分布对 1–30 小时任务 pass^2 与 pass^4 的预测平均偏差仅为 −0.01 与 −0.02（区间包含 0）；忽略异质性则分别偏差 −0.10 与 −0.14。模拟中，同一分解能识别分布离散度的变化（pass^4 误差 +0.11），但不会把位置变化误判为形状变化（+0.01）。
- *设计。* 在 12 个智能体的真实 ≥4 小时运行数据上，同样 32 次新运行，在 32 个不同任务上各跑一次，其均方根误差约为"8 个任务各跑 4 次"的一半：pass@1 为 0.058 对 0.127，pass^4 为 0.060 对 0.120，pass@4 为 0.078 对 0.156。
- *更长时长。* 在 4 小时以上不变性成立的假设下，前沿智能体在随机 40 小时套件任务上成功率的 95% 界上限为 0.21–0.42；若从套件中去掉 SWAA 任务，上限为 0.16–0.36。160 小时的成功率无法识别。

因此，在 TH1.1 上，预测数天级任务表现的障碍归结为每个时长上的一个数：难度分布所处的位置。短任务上的重复运行可以测出其余的一切。

---

## 1 Introduction

METR's time-horizon methodology is the most widely used quantitative evidence on whether AI agents can do long work (Kwa et al., 2025; METR, 2026). Agents attempt software, ML-engineering and cybersecurity tasks whose length is calibrated by human completion time (Rein et al., 2025; Wijk et al., 2024). A logistic curve in log human time is fitted per agent, and the *50% time horizon* is where predicted success is one half. Extrapolating its exponential growth is how one gets to agents that complete tasks "that currently take humans days or weeks" (Kwa et al., 2025). METR warns that horizons above 16 h are unreliable on the current suite (METR, 2026) and that reasonable modelling alternatives move recent horizons substantially (METR, 2026b).

Whether such an extrapolation is safe depends on how difficulty grows with length. A recent line of work asks this through hazards:

- Ord (2025) proposed a constant per-minute hazard.
- A Weibull fit by Gus Hamilton, reported by Ord (2026), found a pooled shape near 0.6. It was read as a hazard that declines within a task.
- Public analyses then pointed out the classical frailty objection: a pooled curve flattens whenever tasks of equal length differ in difficulty (LessWrong, 2026a; Reasoning Under Uncertainty, 2026; Mahendrakar, 2026; Vaupel et al., 1979).
- Merlet (2026) and Zhao (2026) used METR's replicate runs. Merlet measured how strongly attempts are correlated within tasks (intraclass correlation 0.68–0.87). Zhao identified the within-task Weibull shape from the shift between the pass^2 and pass@1 curves, and asked what additional data would test the assumption behind that reading.

We take these points as known.

This paper asks a different question, about *forecasting*. Suppose a model of success versus length is calibrated on the tasks a suite has, and is then asked about longer tasks. If it fails, does it fail because heterogeneity was mis-modelled, or because of how difficulty scales with length? Replicates can measure the first but not the second. The question matters for the research question ("can agents complete multi-day tasks?") and for evaluation design: METR-style suites are expensive to extend to long tasks, and each new long task is costly to run several times.

**Contributions.**

1. **A forecast-error decomposition (Sec. 3, Proposition 4).** Suppose the shape of the difficulty distribution is length-invariant, while its location moves arbitrarily with length. This covers any hazard-length map and any drift of difficulty with length, i.e. exactly the directions Theorem 1 shows to be unidentified. Then the full law of per-task success at a length is a known function of pass@1 there. A length-forecast error therefore splits uniquely into a *location* error and a *shape* error. The location error is undetectable from shorter tasks but measurable with single runs at the target length. The shape error is testable from replicates. This corrects our own earlier statement (round 2) that length invariance of the frailty law "cannot be checked": its shape component can be checked, and only its location component cannot. We review the classical identification results and the replicate–length duality as background (Theorems 1–2), credit them, and keep our sharp retry bracket (Proposition 3).
2. **A forecast test with honest uncertainty (Sec. 5.3).** We train on tasks below 1, 2 or 4 h and predict longer ones. Uncertainty comes from a family bootstrap that resamples families jointly for all agents and refits every model. The test is also run with the sub-minute SWAA tasks removed from training.
3. **The decomposition on TH1.1 (Sec. 5.4).** The forecast failure between 1 and 4 h is essentially all location. Given pass@1 at the target, the short-task heterogeneity law predicts pass^2 and pass^4 without detectable bias. The same holds with SWAA excluded. A simulation shows that the decomposition separates location from spread changes. It is blind to one kind of composition change: adding impossible tasks.
4. **A design result on real data (Sec. 5.5).** At a fixed budget of new long-task runs, single runs on distinct tasks plus a transferred heterogeneity law estimate pass@1, pass^4 and pass@4 with roughly half the RMSE of a replicate design. This is the Kish (1965) design effect, made operational for pass^*k* by Proposition 4.
5. **Bounds at 40 h, stated for an explicit task population (Sec. 5.6),** with and without the sub-minute SWAA items.

All empirical results are re-analyses of METR's public run logs. We ran no agents.

## 2 Related Work

**Time horizons and their statistics.**

- Kwa et al. (2025) introduced the 50% time horizon on HCAST (Rein et al., 2025), RE-Bench (Wijk et al., 2024) and SWAA. Time Horizon 1.1 expanded the suite to 228 tasks (METR, 2026).
- METR (2026b) shows that the logistic fit is sensitive to easy-task performance.
- BRIDGE (Liu et al., 2026) fits an IRT model in which latent difficulty is roughly linear in log human time.
- Nguyen and Fithian (2026) relax linearity with splines and IRT, and recommend diagnostic plots.

Our out-of-window test is a forecasting diagnostic of the same non-linearity. Our decomposition says which part of the model such a diagnostic is about.

**Frailty and hazard shape on METR data.**

- LessWrong (2026a) simulated per-task constant hazards with spread difficulty and reproduced a pooled shape near METR's. It also documented that same-length tasks are solved months apart.
- LessWrong (2026b) contrasts typical-task and marginal horizons.
- Reasoning Under Uncertainty (2026) argues that pooled curves cannot separate decay from recovery.
- Mahendrakar (2026) argues that constant-hazard, degrading-step and log-logistic accounts describe different levels of the same data, and that high-reliability forecasts depend on which is right. Our round-2 text said that this work does not use replicate runs. We could not read it in full, and search abstracts indicate that it draws on METR's run-level releases, so we withdraw that statement.
- **Zhao (2026)** is closest to us. It proves that log-logistic horizon curves with slope ≤ 1 are mixtures of constant hazards. It also shows that under conditionally independent runs the pass^2 curve is the pass@1 curve shifted by 1/*k* on the log₂ axis (the *j* = 2 Weibull case of our Theorem 2), and estimates 1/*k* on TH1.0 and TH1.1. Its second version adds theory on what end-of-task and checkpoint data can and cannot test about a *prefix* assumption, under which *k* reads as a within-task hazard, together with preregistered experiments on generated tasks. As we read it, Zhao's "end-of-task data can rule out the assumption only in special cases" concerns that within-task reading. Our Proposition 4 concerns a different target: the length-invariance of the *shape* of the difficulty law, which is what forecasting to longer tasks requires. It gives an operational test of that shape on existing data. Zhao (2026) and our work were developed concurrently. We read Zhao's paper only in part (abstract and the extracts our tools could reach).
- **Merlet (2026)** estimates reliability-adjusted (pass^*k*) horizons on the same data. It reports intraclass correlations of 0.68–0.87, consistent with our *H* ≈ 0.6–0.7, and a geometric-mean ratio of 2.39 between the capability and reliability horizons on TH1.1. It does not model length forecasting.

**Classical identification.**

- Elbers and Ridder (1982) and Heckman and Singer (1984b) established when the mixed proportional hazards model separates duration dependence from heterogeneity.
- Heckman and Singer (1984a) introduced the nonparametric maximum-likelihood treatment of the heterogeneity distribution.
- Honoré (1993) showed that multiple spells per unit give strong identification. Replicate runs are multiple spells of the same task.
- Kiefer and Wolfowitz (1956) underlie the NPMLE.
- Oakes (1989) showed that shared frailties induce Archimedean copulas whose generator is the frailty Laplace transform.
- Vaupel et al. (1979) and Proschan (1963) are the classical sources on frailty-induced hazard decline.
- Zeger, Liang and Albert (1988) formalised marginal-versus-conditional attenuation.
- Kish (1965) gives the design effect 1 + (*m* − 1)ρ for clustered samples, which underlies our design result.

**Repeated sampling.** τ-bench (Yao et al., 2024) introduced pass^*k*. Chen et al. (2021) gave the unbiased pass@*k* estimator. Schaeffer et al. (2025) related power-law pass@*k* scaling to the left tail of per-problem success probabilities.

**Long-horizon execution.** Sinha et al. (2025) find *self-conditioning*: models err more once their own errors are in context. Vending-Bench (Backlund and Petersson, 2025) and TheAgentCompany (Xu et al., 2024) document derailment on long work. PlanBench (Valmeekam et al., 2023) and LLM-Modulo (Kambhampati et al., 2024) concern planning with and without verifiers.

## 3 Theory

**Setup.** Fix an agent. Task *i* has human length *T*ᵢ and success probability *p*ᵢ = exp(−Λᵢ) ∈ [0, 1]. Runs are conditionally i.i.d. Bernoulli(*p*ᵢ) given the task. Write

- *S̄*(*T*) = E[*p* | *T*] (pass@1);
- *M*ⱼ(*T*) = E[*p*^*j* | *T*] (the population pass^*j*);
- pass@*m*(*T*) = 1 − E[(1 − *p*)^*m* | *T*].

A **multiplicative frailty model** is Λᵢ = *Z*ᵢ Λ₀(*T*ᵢ), with Λ₀ increasing. **Invariance** means *Z* ⟂ *T* with law *G*. In the Weibull case Λ₀ = *cT^k*, and *k* is the *hazard-length elasticity*.

**Background (classical).**

- (F1) Pooled curves generated by per-task constant hazards are exactly the completely monotone survival functions (Bernstein; Feller, 1971; Proschan, 1963).
- (F2) Under invariance with non-degenerate *G*, the local pooled shape d log(−log *S̄*)/d log *T* is strictly below *k*. This is the survival form of the Zeger et al. (1988) attenuation.
- (F3) With ≥ 2 replicates, *H*(*T*) = Var(*p* | *T*)/[*S̄*(1 − *S̄*)] is identified. It is the intraclass correlation of runs within tasks.

**Theorem 1 (what outcome data identify; classical).**

- (a) For any number of replicates, the law of the run outcomes depends on the task population only through the law of (*T*, *p*).
- (b) For any law of (*T*, *p*) with *p* ∈ (0, 1] and any increasing Λ₀, the dependent frailty *Z* := −log *p* / Λ₀(*T*) reproduces it. Never-solved tasks (*p̂* = 0) are covered only as the limit *Z* → ∞.
- (c) If log *Z* | *T* = δ log *T* + ε with ε ⟂ *T*, and Λ₀ = *cT^k*, the data depend on (*k*, δ) only through *k* + δ.

*Proof.* (a) Given *p*, runs are i.i.d. Bernoulli(*p*). (b) By construction. (c) log Λ = log *c* + (*k* + δ) log *T* + ε. ∎

These are single-spell non-identification statements of the kind made by Elbers and Ridder (1982) and Heckman and Singer (1984b). Replicates are multiple spells with a shared frailty, and Honoré (1993) is the classical reference for the identification power they add. In what follows, *k* is an *across-suite* elasticity of difficulty with length. It is a within-run hazard only under further assumptions (Zhao, 2026, gives one).

**Theorem 2 (replicate–length duality; Oakes, 1989).** Under invariance, *M*ⱼ(*T*) = 𝓛_G(*j*Λ₀(*T*)) and *S̄*(*T*′) = 𝓛_G(Λ₀(*T*′)). Hence *M*ⱼ(*T*) = *S̄*(Λ₀⁻¹(*j*Λ₀(*T*))) wherever *j*Λ₀(*T*) lies in the observed range of Λ₀. Its consequences are:

- (i) The map φⱼ(*T*) = *S̄*⁻¹(*M*ⱼ(*T*)) = Λ₀⁻¹(*j*Λ₀(*T*)) is identified with *G* left free. In the Weibull case φⱼ(*T*) = *j*^(1/*k*)*T*. Constancy across *j* is an overidentifying restriction. The *j* = 2 Weibull case is also in Zhao (2026).
- (ii) With *n* replicates on tasks up to *T*_max, 𝓛_G is identified on [0, *n*Λ₀(*T*_max)] for a given scale of Λ₀. Λ₀ is identified only up to a scale absorbed by *G*. Which *length* corresponds to a given hazard level depends on Λ₀ beyond *T*_max. Replicates extend identification in hazard, not in length.

The identity is the diagonal of the Archimedean copula 𝓛_G(𝓛_G⁻¹(*u*) + 𝓛_G⁻¹(*v*)) (Oakes, 1989). We claim neither the identity nor its *j* = 2 Weibull use.

**Proposition 3 (sharp retry bracket).** Let *S̄* = E *p*, *Q* = 1 − *S̄*, *H* as in F3, all at fixed *T*, and *r* = *S̄* + *HQ*. For every *m* ≥ 1,

  (*S̄*/*r*)[1 − (1 − *r*)^*m*]  ≤  pass@*m*  ≤  1 − *Q*(*Q* + *H S̄*)^(*m*−1).

The bounds are attained by two-point laws of *p*: the lower one on {0, *r*}, the upper one on {1 − *Q* − *H S̄*, 1}. For *m* = 2 they coincide.

*Proof.* Let *q* = 1 − *p* and *f*(*q*) = *q^m*, so *f*‴ ≥ 0. The mean *Q* and the second moment E *q*² = *Q*² + *H S̄ Q* are fixed.

- *Lower bound on E f*, which gives the upper bound on pass@*m*. Put *b* = E *q*²/*Q* = *Q* + *H S̄*. Let *h* be the quadratic interpolating *f* at 0 and doubly at *b*. Then *f* − *h* = *f*‴(ξ)*q*(*q* − *b*)²/6 ≥ 0, so E *f* ≥ E *h* = *Q b*^(*m*−1). Equality holds for the law on {0, *b*}.
- *Upper bound on E f.* Put *a* = 1 − *r* = *Q*(1 − *H*). Let *h* interpolate *f* doubly at *a* and simply at 1. Then *f* − *h* = *f*‴(ξ)(*q* − *a*)²(*q* − 1)/6 ≤ 0. This is attained by *q* on {*a*, 1}, i.e. *p* on {0, *r*}, which gives pass@*m* = (*S̄*/*r*)(1 − (1 − *r*)^*m*). ∎

For *m* = 2 the retry gain is exactly *S̄Q*(1 − *H*). For *m* > 2 large *H* narrows the bracket, and the gain shrinks toward *S̄Q*(1 − *H*) times a factor bounded by the bracket.

### 3.1 The decomposition: what a length forecast can get wrong

Theorem 1(c) says that location drift of difficulty with length cannot be separated from the hazard-length map. For forecasting to longer tasks the two need not be separated, because both act the same way: they move the difficulty distribution along the log-hazard axis. What *can* be checked is whether anything else changes.

**Assumption SI (shape invariance).** There exist a law of a random variable *V* and a function *a*(·) such that log Λ | *T* has the law of *a*(*T*) + *V*, with *V* ⟂ *T*.

SI contains invariance with any Λ₀ (*a* = log Λ₀) and the location drift of Theorem 1(c) (*a* = log *c* + (*k* + δ) log *T*). It excludes changes with length in the *spread* or *shape* of log-difficulty, for example the arrival of a block of impossible tasks or a narrower range of difficulty among long tasks. Write 𝓛(*x*) = E exp(−*x* e^*V*), which is strictly decreasing unless *V* is degenerate.

**Proposition 4 (location–shape decomposition).** Under SI:

- (a) For every *T*, the law of *p* | *T* is the law of exp(−*s* e^*V*) with *s* = e^(*a*(*T*)) = 𝓛⁻¹(*S̄*(*T*)). It is therefore determined by pass@1 at *T*. In particular *M*ⱼ(*T*) = ψⱼ(*S̄*(*T*)), with ψⱼ(*x*) = 𝓛(*j* 𝓛⁻¹(*x*)), and pass@*m*(*T*) = Σ_{*l*=1}^{*m*} (−1)^(*l*+1) C(*m*, *l*) ψ_*l*(*S̄*(*T*)). Two lengths, or two task groups satisfying SI jointly, with equal pass@1 have equal pass^*j* and pass@*m* for every *j* and *m*.
- (b) Outcome data on lengths in a set 𝒯 are unchanged if *a*(·) is altered outside 𝒯. So *a*(*T*\*) for *T*\* ∉ 𝒯 is not identified by them. Given the law of *V*, *a*(*T*\*) is identified by *S̄*(*T*\*) alone, which needs no replicates at *T*\*.
- (c) Let a forecast use a fitted law *V̂* and a fitted location *â*(*T*\*). Its predicted law of *p* at *T*\* is correct if and only if *â*(*T*\*) = *a*(*T*\*) (location) and *V̂* has the law of *V* on the relevant range (shape). The location part is invisible to data below *T*\*. The shape part is testable at *T*\* from replicates: by (a), observed pass^*j* at *T*\* must equal ψ̂ⱼ(observed pass@1 at *T*\*).
- (d) *Design.* Suppose the law of *V* is known (for example from replicate-rich shorter tasks). Then pass@1 at *T*\* is a sufficient summary for every pass^*j* and pass@*m* at *T*\*. Estimating it from *N* tasks with *m* runs each has variance *S̄*(1 − *S̄*)[1 + (*m* − 1)*H*]/(*Nm*) (Kish, 1965). At a fixed budget *Nm* this is minimised by *m* = 1 whenever *H* > 0.

*Proof.* (a) Under SI, Λ = e^(*a*(*T*)) e^*V*, so *M*ⱼ(*T*) = 𝓛(*j*e^(*a*(*T*))). Since 𝓛 is strictly decreasing, e^(*a*(*T*)) = 𝓛⁻¹(*S̄*(*T*)) is determined by *S̄*(*T*), and with it the whole law of *p*. The pass@*m* formula expands (1 − *p*)^*m*. (b) The likelihood of outcomes at *T* ∈ 𝒯 involves *a* only through its values on 𝒯. The second claim is (a). (c) follows from (a)–(b). (d) The run outcomes of a task are exchangeable with within-task correlation *H*. ∎

*Remarks.*

- Proposition 4 is elementary once stated. Its value is that it sorts every reason a length forecast can fail into two bins. One bin (location) is exactly the unidentified direction of Theorem 1. The other (shape) is checkable on existing data. Without SI the law of *p* at *T*\* could change arbitrarily (Theorem 1b), and no forecast is possible.
- The test in (c) needs replicates at *T*\* but no assumption about how *a* behaves between the training lengths and *T*\*.
- In practice tasks in a target band have different lengths. We apply (a) task by task: each target task gets location *â*(*T*ᵢ) + Δ, with one shift Δ per band chosen to match the band's observed pass@1.
- The test has blind spots, which we quantify in Sec. 5.4. Adding a block of never-solvable tasks to an already wide difficulty law changes pass@1 a lot and pass^*j*-given-pass@1 very little.

## 4 Method

**Data.** We use METR's public Time Horizon 1.1 run logs (`reports/time-horizon-1-1/data/raw/runs.jsonl` at commit `52cb829` of `METR/eval-analysis-public`), excluding human-baseline rows. This gives:

- 23,235 runs by 20 agents on 228 tasks in 79 families;
- by source: 66 SWAA (all ≤ 1 min, 59 of them solved in every run by every agent), 157 HCAST and 5 RE-Bench;
- lengths from 0.02 to 1,800 min, with 55 tasks ≥ 4 h and 5 tasks ≥ 16 h;
- 162 tasks timed by human baselines;
- a median of 4 runs per agent–task pair.

Usage-limit terminations (4.3% of runs) are kept, as METR does.

**NPMLE frailty model.** P(success | task *i*) = exp(−exp(*k* log(*T*ᵢ/60) + *u*ᵢ)), with *u*ᵢ ~ *G* unrestricted. *G* lives on a 105-point grid on [−16, 10] and is fitted by EM (Kiefer–Wolfowitz; Heckman–Singer). *k* is profiled. Full-data fits (Table 1) use the round-2 profile grid on [0.3, 3.0] in steps of 0.05. Bootstrap refits use a faster search (coarse grid on [0.3, 4.0], then bounded refinement; `code/fastnp.py`). On the full data it agrees with the profile fits to within 0.02 in *k* and 0.003 in 40 h success for the 7 agents we checked.

**Out-of-window test.** Per agent, models are fitted on tasks with *T* < *C*, *C* ∈ {1 h, 2 h, 4 h}. For *C* = 1 h we also fit with SWAA removed from training. Each model predicts the equal-task-weight mean pass@1 on target tasks in [*C*, 4*C*) and on all tasks ≥ *C*. We report two models: the NPMLE frailty model, and METR's pooled logistic in log *T*. Round 2 also reported Weibull, completely monotone mixture, Gaussian frailty and *k* = 1 variants. Those remain in `results/duality_summary.txt` (target-only uncertainty) and are summarised in Sec. 5.3.

**Full family bootstrap (`code/18_refit_bootstrap.py`).** Each draw resamples the 79 families with replacement. The *same* resample is used for all 20 agents, which preserves the crossed agent × task dependence. Every training model is refitted on the resampled training tasks and scored on the resampled targets. We use 60 draws. That was the most we could fit in our CPU budget, at about 45 CPU-seconds per draw, and it gives coarse percentile intervals. The previous target-only bootstrap is superseded.

**Decomposition test (Prop. 4c).** For each agent, band and draw, we find the shift Δ in log cumulative hazard that makes the training-window NPMLE reproduce the band's observed pass@1. We then predict pass^2 and pass^4 (U-statistics over tasks with ≥ 2 or ≥ 4 runs). We compare three predictors, each given the observed pass@1:

- **G-transfer:** the shifted training-window NPMLE law;
- **beta(*H*):** a beta law of *p* with the training window's intraclass correlation;
- **homogeneous:** every task has *p* = observed pass@1.

The first two embody "shape transfers". The third ignores heterogeneity.

**Design comparison (`code/19_transfer_design.py`).** For each of the 12 agents with 0.1 < pass@1 < 0.9 on tasks ≥ 4 h, we take the full-data pass@1, pass^4 and pass@4 on those tasks as truth. We compare two ways of spending *R* ∈ {16, 32, 48} new runs:

- **design A:** *R* distinct tasks × 1 run, with pass^4 and pass@4 predicted by transferring the law fitted on the < 4 h tasks (Prop. 4d);
- **design B:** *R*/4 tasks × 4 runs, using plug-in estimates.

Runs are drawn without replacement from each task's observed runs, with 1,000 subsamples per agent and budget.

**Other analyses carried over from rounds 1–2.**

- Heterogeneity index *H*, crossed agent × task model and task audit (`02`, `08`).
- Held-out retry baselines and Prop. 3 coverage (`10`).
- Within-family elasticity (`13`).
- Misspecification simulations (`09`, `16`).
- LR bounds on long-task success (`12`, and `20` without SWAA).

## 5 Results

### 5.1 Heterogeneity is large and mostly a property of the task

[Source: `results/heterogeneity_summary.txt`, `results/crossed_summary.txt`.]

Across 89 eligible agent × length strata, the median *H* is **0.61** (IQR 0.49–0.75). The stratum medians are 0.67 (1–4 min), 0.72 (4–15 min), 0.47 (15–60 min), 0.68 (1–4 h) and 0.67 (4–16 h). That *H* does not trend with length is the first hint that the heterogeneity law has a stable shape.

In the crossed agent × task model, the median agent-specific share of between-task log-hazard variance is 0.19 (Gaussian shared effect) or 0.16 (discrete shared effect). About four-fifths of the heterogeneity orders tasks the same way for all agents. A latent "invalid task" class receives weight 0.011 or less.

**Task audit.**

- 17 tasks are never solved by any agent. All are HCAST, 13 are ≥ 4 h, and 16 of the 17 have estimated lengths.
- In 6 of them some run reached a continuous score ≥ 0.8.
- 59 tasks, all SWAA and under 1 min, are solved in every run.

Results are reported with and without never-solved targets.

### 5.2 Retries: what *H* buys

[Source: `results/passk_baselines_summary.txt`, `results/passk_H_brackets.csv`.]

- Proposition 3's bracket contains the observed pass@3 in 98.9% of agent-strata and pass@4 in 96.6% (tolerance ±0.02). The mean widths are 0.033 and 0.065.
- On held-out task folds, every overdispersed model predicts pass@*m* to within a mean absolute error of 0.004–0.009. The homogeneous curve misses by 0.067–0.104.

Retry gains are governed by overdispersion, which any overdispersed model captures, and not by a particular survival structure.

### 5.3 The forecast test, with every model refitted

[Source: `results/refit_boot_summary.txt` (60-draw full family bootstrap); round-2 point estimates for further models in `results/duality_summary.txt`.]

**Table 1.** Out-of-window forecast error of mean pass@1, as the mean over 20 agents of (predicted − observed). The 95% intervals come from the full family bootstrap with refitting. Rows marked * remove never-solved target tasks, which is an outcome-selected filter.

| Train on | Target (tasks) | Observed | NPMLE frailty | METR logistic | Median window *k* [CI] |
|---|---|---|---|---|---|
| < 1 h | [1 h, 4 h) (18) | 0.337 | **+0.152** [+0.027, +0.279] | +0.197 [+0.086, +0.321] | 1.40 [1.16, 1.91] |
| < 1 h | ≥ 1 h (73) | 0.239 | +0.122 [−0.020, +0.257] | +0.210 [+0.100, +0.295] | 1.40 |
| < 1 h, SWAA excluded | [1 h, 4 h) | 0.337 | **+0.211** [+0.020, +0.319] | +0.291 [+0.127, +0.386] | 0.98 [0.38, 1.78] |
| < 1 h, SWAA excluded | ≥ 1 h | 0.239 | +0.174 [+0.019, +0.294] | +0.346 [+0.139, +0.431] | 0.98 |
| < 2 h | [2 h, 8 h) (31) | 0.241 | +0.140 [−0.026, +0.264] | +0.188 [+0.059, +0.319] | 1.36 [1.17, 1.90] |
| < 2 h | ≥ 2 h (62) | 0.193 | +0.147 [+0.002, +0.270] | +0.199 [+0.078, +0.323] | 1.36 |
| < 4 h | [4 h, 16 h) (50) | 0.221 | **+0.009** [−0.096, +0.167] | +0.010 [−0.110, +0.126] | 1.81 [1.55, 2.32] |
| < 4 h | ≥ 4 h (55) | 0.206 | +0.022 [−0.082, +0.178] | +0.017 [−0.097, +0.128] | 1.81 |
| < 1 h | [1 h, 4 h)* (16) | 0.379 | +0.115 [−0.021, +0.250] | +0.158 [+0.044, +0.308] | 1.40 |
| < 1 h | ≥ 1 h* (58) | 0.300 | +0.067 [−0.071, +0.196] | +0.153 [+0.060, +0.249] | 1.40 |
| < 2 h | ≥ 2 h* (47) | 0.255 | +0.085 [−0.060, +0.200] | +0.137 [−0.006, +0.259] | 1.36 |

What the full bootstrap changes, and what it does not:

- **Calibrated below 1–2 h, both models overpredict longer tasks.** All 11 point errors are positive. For the logistic, every interval excludes 0 except one with never-solved targets removed (lower limit −0.006). For the NPMLE, refitting widens the intervals. The 1–4 h interval moves from [+0.05, +0.26] (target-only, round 2) to [+0.03, +0.28] and still excludes 0. So do the intervals for ≥ 2 h and for both SWAA-excluded rows. The intervals for ≥ 1 h ([−0.02, +0.26]) and for 2–8 h ([−0.03, +0.26]) now include 0, as do all intervals with never-solved targets removed. The NPMLE over-prediction is therefore clear in the 1–4 h band and borderline over wider bands. On the subset without the suspect tasks it is only suggestive. The round-2 phrase "statistically established" overstated this.
- **SWAA is not the cause.** The reviewer of round 2 suggested that the training-window elasticity is identified mainly by the contrast between trivial SWAA items and HCAST tasks, and that the 1–4 h "kink" is therefore a composition artefact. The first half is right: without SWAA the window elasticity falls from 1.40 to 0.98. Within sub-hour HCAST tasks, difficulty grows roughly in proportion to length, in line with the flat region reported by Nguyen and Fithian (2026). But the forecast error then *rises*, to +0.21 for the NPMLE and +0.29 for the logistic. Whatever composition does at the short end, removing it makes longer tasks look *more* surprising, not less.
- **Calibrated below 4 h, forecasts of 4–30 h tasks show no detectable bias** for either model. The point errors are +0.01 to +0.02. The intervals are wide (about −0.10 to +0.17), so this is absence of evidence of bias, not evidence of its absence.
- *Round-2 models not refitted here.* With target-only uncertainty (`duality_summary.txt`) the pooled Weibull, completely monotone mixture, Gaussian frailty and *k* = 1 models also overpredict at *C* = 1–2 h (+0.15 to +0.31). At *C* = 4 h the Weibull and completely monotone mixture *under*predict (−0.07 to −0.10), and *k* = 1 overpredicts at every cut (+0.17 to +0.23).

We no longer report counts of agents outside the LR bounds as evidence. The bounds cover the expected success under the fitted model, not the finite-sample mean of 18 heterogeneous target tasks, so the count has no calibrated null. In round 2 it was 6/20 at *C* = 1 h and 4/20 at *C* = 4 h, which does not separate the two regimes. We have also dropped the summed piecewise LR test (94.8 on 40 df), because it treated agents that share tasks as independent.

**Is the departure a step or a persistent steepening?** [Source: `results/location_error_bands.csv`, end of `refit_boot_summary.txt`.] By Prop. 4 the location error has a direct estimate. It is the shift Δ that a model trained below 1 h needs in order to match pass@1 in each later band. Consider the 14 agents with pass@1 in (0.05, 0.95) in both [1 h, 4 h) and [4 h, 16 h):

- The median Δ is +2.33 in [1 h, 4 h) and +1.22 in [4 h, 16 h).
- The extra local slope between the two bands is positive for only 6 of the 14 agents (median −0.43).
- Without SWAA the corresponding medians are +2.70 and +1.78, again with 6 of 14 positive.

So the data do not show a steepening that persists beyond 4 h. They fit better with an excess concentrated in 1–4 h, consistent with forecasts from < 4 h showing no detectable bias. Individual Δ values are noisy, though. The NPMLE law is discrete, so the matched shift can jump, and its bootstrap intervals are wide (for example [+0.3, +9.3] for the 1–4 h median). We therefore do not claim to have located a "kink". This replaces the round-2 piecewise-map claim, which the reviewer rightly found under-identified.

### 5.4 The decomposition: shape transfers, location does not

[Source: `results/refit_boot_summary.txt`, `results/transfer_sim.csv`, `results/transfer_design_summary.txt` (a), `results/fig_transfer.png`.]

**Table 2.** Error in pass^2 and pass^4 predicted *given the observed pass@1* of the target band, as the mean over 20 agents of (predicted − observed), with full-bootstrap 95% intervals. The last column repeats the pass@1 forecast error, the quantity that is *not* given.

| Train → target | Obs. pass^4 | pass^2: G-transfer | pass^2: beta(*H*) | pass^2: homogeneous | pass^4: G-transfer | pass^4: beta(*H*) | pass^4: homogeneous | pass@1 forecast error (NPMLE) |
|---|---|---|---|---|---|---|---|---|
| < 1 h → [1 h, 4 h) | 0.238 | −0.016 [−0.039, +0.022] | +0.001 [−0.041, +0.025] | −0.106 | −0.047 [−0.087, +0.025] | −0.008 [−0.086, +0.034] | −0.179 | +0.152 |
| < 1 h → ≥ 1 h | 0.157 | −0.010 [−0.020, +0.010] | −0.004 [−0.040, +0.013] | −0.096 | −0.021 [−0.041, +0.012] | −0.009 [−0.065, +0.021] | −0.136 | +0.122 |
| < 1 h, no SWAA → ≥ 1 h | 0.157 | −0.016 [−0.025, +0.012] | −0.006 [−0.044, +0.012] | −0.096 | −0.029 [−0.041, +0.016] | −0.010 [−0.071, +0.019] | −0.136 | +0.174 |
| < 2 h → ≥ 2 h | 0.121 | −0.007 [−0.030, +0.009] | −0.003 [−0.029, +0.009] | −0.084 | −0.012 [−0.055, +0.012] | −0.005 [−0.046, +0.016] | −0.109 | +0.147 |
| < 4 h → ≥ 4 h | 0.130 | +0.007 [−0.016, +0.021] | +0.008 [−0.005, +0.018] | −0.087 | +0.008 [−0.031, +0.034] | +0.014 [−0.008, +0.032] | −0.116 | +0.022 |

The homogeneous intervals all exclude 0. Their upper limits lie between −0.06 and −0.11.

The reading is direct:

- Where the pass@1 forecast fails (*C* = 1–2 h), the replicate structure of the longer tasks is still predicted by the short-task heterogeneity law, once pass@1 is known. Mean errors are −0.02 to +0.01 for pass^2 and −0.05 to −0.01 for pass^4, and every interval includes 0.
- Ignoring heterogeneity misses pass^4 by −0.11 to −0.18.
- Per agent, the mean absolute pass^4 error given pass@1 is 0.02–0.05 for the beta transfer and 0.04–0.09 for the G-transfer. The per-agent pass@1 forecast error of the NPMLE is 0.15–0.22 in the same bands.
- The forecast failure on TH1.1 is therefore a *location* failure: a single number per length. No detectable part of it lies in the shape of heterogeneity. This holds with and without SWAA in training.

The G-transfer is slightly worse than the beta(*H*) transfer and has a small negative pass^4 error at 1–4 h (−0.047, interval [−0.087, +0.025]). Two explanations fit: the discreteness of the NPMLE law, which makes the matched shift coarse, or a mild widening of the difficulty spread with length. The data do not separate them. In the outcome-selected variants with never-solved targets removed, one small shape error is detectable: trained below 4 h, the beta transfer overpredicts pass^4 on ≥ 4 h tasks by +0.031 [+0.006, +0.056] (`refit_boot_summary.txt`). Removing tasks with *p* ≈ 0 from the target makes its heterogeneity narrower than the training law's, so this is the expected direction.

**What the decomposition can and cannot detect.** We simulated Claude 4 Opus's TH1.1 design (30 replicates per scenario), training below 1 h and predicting 1–4 h tasks. Truth is log Λ = *a*(*T*) + σ(*T*)*z* with *z* standard normal.

**Table 3.** Simulated errors (mean ± s.d. over replicates, single agent, target [1 h, 4 h)).

| Truth | pass@1 forecast error | pass^4 error given pass@1 |
|---|---|---|
| S0: shape-invariant, power-law location (*k* = 1.5, σ = 2.5) | −0.09 ± 0.14 | −0.01 ± 0.08 |
| K: shape-invariant, kinked location (slope 1, then 3 on 1–4 h, then 1) | +0.11 ± 0.14 | +0.01 ± 0.06 |
| D−: spread falls to σ = 1.0 above 1 h | −0.01 ± 0.12 | **+0.11 ± 0.07** |
| D+: spread rises to σ = 4.0 above 1 h | −0.06 ± 0.15 | −0.06 ± 0.06 |
| Mix: 30% of tasks above 1 h impossible | +0.07 ± 0.14 | +0.00 ± 0.07 |

- A location break (K) shows up only in pass@1.
- A change of spread (D−, D+) shows up in pass^4-given-pass@1, even when the pass@1 forecast happens to be nearly right (D−).
- A block of impossible tasks (Mix) is *not* detected. Against a wide difficulty law, such a block behaves almost like a location shift.

So "shape transfers" on TH1.1 excludes changes of spread of the size simulated here. It does not exclude a growing share of impossible or mis-scored long tasks. The task audit (Sec. 5.1) makes that alternative concrete, and removing the never-solved targets roughly halves the ≥ 1 h pass@1 error (Table 1).

### 5.5 Design: spend long-task runs on new tasks

[Source: `results/transfer_design_summary.txt` (b), `results/design_compare.csv`, `results/fig_transfer.png`c.]

**Table 4.** RMSE against the full-data value on tasks ≥ 4 h, as the mean over 12 agents (bias in brackets), for budget *R* of new runs. A = *R* tasks × 1 run, with pass^4 and pass@4 from the beta(*H*) transfer of the < 4 h law (G-transfer in parentheses). B = *R*/4 tasks × 4 runs, plug-in.

| *R* | pass@1 A | pass@1 B | pass^4 A | pass^4 B | pass@4 A | pass@4 B |
|---|---|---|---|---|---|---|
| 16 | **0.099** | 0.187 | **0.092** (0.112) [+0.02] | 0.176 | **0.119** (0.122) [−0.01] | 0.230 |
| 32 | **0.058** | 0.127 | **0.060** (0.085) [+0.02] | 0.120 | **0.078** (0.089) [−0.01] | 0.156 |
| 48 | **0.037** | 0.100 | **0.045** (0.072) [+0.02] | 0.093 | **0.059** (0.076) [−0.01] | 0.122 |

At every budget, the single-run design roughly halves the RMSE, for pass@1 and for the replicate metrics pass^4 and pass@4 alike. In variance terms this is a factor of about 4, i.e. about four times the budget.

- For pass@1 this is the Kish design effect at *H* ≈ 0.6, and B gains nothing from its replicates.
- For pass^4 and pass@4 it is Prop. 4(d) at work. With the shape transferred from shorter tasks, the replicate metrics no longer need replicates at the target length. The transfer costs a small bias (+0.02 for pass^4), well below the variance saved.
- At *R* = 48, design A draws 48 of the 55 available long tasks, so part of its advantage at that budget comes from nearly exhausting a finite pool. At *R* = 16 and 32 it does not.

The implication for suites that aim at multi-day tasks: run each new long task once, spend replicates on shorter tasks where they are cheap, and check the shape transfer on a small replicated subset at the target length (Prop. 4c).

### 5.6 What the data allow at day and week lengths

[Source: `results/duality_bounds.csv` (with SWAA), `results/bounds_noswaa.csv` (HCAST + RE-Bench only).]

These bounds assume invariance and a power-law location beyond 4 h. Sec. 5.3 is consistent with it from 4 to 30 h on 55 tasks (no detectable bias, wide intervals). Nothing supports it beyond. They refer to an explicit population: *a random task drawn from the suite's fitted difficulty law, placed at length T\**. With SWAA included, about a quarter of that law consists of sub-minute items that every agent solves. Excluding SWAA removes them and changes the population.

**Table 5.** 95% LR bounds (union over *k* in its profile CI) on success on a random suite task at *T*\*. "No SWAA" refits on 162 HCAST and RE-Bench tasks, with the *k* grid extended to 4.0.

| Agent | 8 h, with SWAA | 40 h, with SWAA | 8 h, no SWAA | 40 h, no SWAA | *k*, no SWAA [CI] |
|---|---|---|---|---|---|
| Claude Opus 4.6 | [0.46, 0.66] | [0.09, 0.42] | [0.44, 0.64] | [0.03, 0.36] | 2.45 [2.05, 2.75] |
| Claude Opus 4.5 | [0.33, 0.55] | [0.04, 0.35] | [0.29, 0.52] | [0.01, 0.30] | 3.23 [1.90, 3.95] |
| GPT-5.2 | [0.36, 0.58] | [0.06, 0.38] | [0.33, 0.56] | [0.01, 0.35] | 3.28 [1.70, 3.75] |
| GPT-5.3-Codex | [0.35, 0.56] | [0.02, 0.31] | [0.33, 0.55] | [0.01, 0.26] | 2.73 [2.10, 2.95] |
| GPT-5.1-Codex-Max | [0.25, 0.46] | [0.00, 0.28] | [0.25, 0.46] | [0.00, 0.28] | 2.14 [1.45, 3.80] |
| Gemini 3 Pro | [0.23, 0.44] | [0.03, 0.21] | [0.20, 0.41] | [0.00, 0.16] | 2.95 [2.00, 4.00] |
| GPT-5 | [0.24, 0.45] | [0.00, 0.30] | [0.24, 0.45] | [0.00, 0.30] | 2.15 [1.35, 3.30] |

- **At 8 h**, inside the data, success is identified to about ±0.1, and excluding SWAA barely moves it.
- **At 40 h**, success is bounded above by 0.21–0.42 with SWAA, and by 0.16–0.36 without. The lower limits are close to 0 for most agents. Excluding SWAA lowers both limits and raises the elasticity (median 2.7). For Gemini 3 Pro the CI reaches the grid edge at 4.0, so its bound is truncated.
- **At 160 h**, every lower bound is ≤ 0.007 and every upper bound is ≤ 0.40 (`duality_bounds.csv`). Success is not identified. We no longer report point values there. They are driven by atoms of the frailty law near the grid floor: moving the floor from −16 to −8 changed Claude Opus 4.6's 160 h point value from 0.19 to 0.005 (round-2 review). We have also dropped the round-2 claim that success at multi-day lengths is "bimodal", which reflected the same extrapolated near-trivial atoms.

### 5.7 Elasticity estimates (context for Sec. 5.6)

[Source: `results/duality_summary.txt`, `results/crossed_summary.txt`, `results/hazard_map_summary.txt`.]

**Table 6.** Hazard-length elasticity *k*, as medians over 20 agents. Rows marked * use outcome-selected filters and are diagnostics only. CI counts use per-agent profile intervals, which ignore that agents share tasks and undercover in simulation (6–10 of 10). They are descriptive.

| Estimator | *k* median (IQR) | *k* > 1 | CI > 1 | CI < 1 |
|---|---|---|---|---|
| pooled Weibull, no heterogeneity | 0.63 | 0/20 | — | — |
| Gaussian frailty, per agent | 1.56 (1.34–1.85) | 20 | 15 | 0 |
| crossed agent × task, Gaussian shared effect | 1.78 (1.54–2.06) | 20 | 19 (Wald) | 0 |
| crossed, discrete shared effect + invalid class | 1.69 (1.47–2.00) | 20 | — | — |
| **NPMLE frailty, G unrestricted** | **1.77 (1.45–2.09)** | **20** | **17** | **0** |
| NPMLE, baseline-timed tasks only | 1.79 (1.53–1.89) | 20 | 18 | 0 |
| NPMLE, RE-Bench removed | 1.78 (1.45–2.10) | 20 | 17 | 0 |
| NPMLE, never-solved removed* | 1.60 (1.35–1.87) | 20 | 15 | 0 |
| NPMLE, never- and always-solved removed* | 1.49 (1.10–1.86) | 17 | 10 | 1 |
| crossed Gaussian, never-solved removed* | 1.72 (1.53–1.96) | 20 | 19 (Wald) | 0 |
| crossed Gaussian, never- and always-solved removed* | 1.17 (0.98–1.34) | 14 | 4 (Wald) | 2 |
| NPMLE, SWAA removed (7 frontier agents only) | 2.73 (range 2.14–3.28) | 7/7 | 7/7 | 0 |

The double filter removes both the never-solved tasks and the 59 always-solved SWAA tasks. It takes away most of the short-length leverage, and with it the estimate falls to 1.17 in the crossed Gaussian model (Claude Opus 4.6: 0.76). This row was omitted in round 2, and its omission made our text wrong: the large drops are *not* specific to the single-agent Gaussian model. Combined with the SWAA-removed row and the within-family estimate below, the picture is consistent with Sec. 5.3. The level of *k* depends strongly on which tasks anchor the short end. That is one more reason why the forecast, not *k*, is the object to test.

- **Within-family elasticity.** It uses only length contrasts within the same family (155 tasks in 28 families). The median is 1.42. It is above 1 for 14 of 20 agents, and the CI is above 1 for 5 and below 1 for none. The CIs are grid-based and asymmetric.
- **Model-free moment matching.** Matching *k*ⱼ in *M*ⱼ(*T*) = *S̄*(*j*^(1/*k*)*T*) gives medians *k*₂, *k*₃, *k*₄ = 2.10, 2.19, 2.17. Five agents hit the grid edge of 3.0 for at least one *j*. Excluding them, the medians are 1.72, 1.70 and 1.66, and the median within-agent range is 0.10.

## 6 Discussion

**What can be said today about tasks spanning days and weeks.**

- *Heterogeneity is not the obstacle.* Replicates on short tasks measure it, and on TH1.1 its shape carries over to 1–30 h tasks. Given pass@1 at a length, the whole retry and reliability profile there (pass^*j*, pass@*m*) follows.
- *Location is the obstacle.* The one number per length that sets where the difficulty distribution sits was mis-forecast between 1 and 4 h by every model calibrated on shorter tasks. Calibrated below 4 h, it was forecast without detectable bias from 4 to 30 h, though with wide intervals. By Theorem 1(c) and Prop. 4(b), no data on shorter tasks can say whether it will be mis-forecast again between 30 h and 300 h.
- *Within the range where location was stable,* success on a random 40-hour suite task is bounded above by about 0.2–0.4 for frontier agents. Month-scale success is not identified.

A statement such as "the 50% horizon will reach a work-week by year *X*" extrapolates the location curve, and that curve has already bent once inside the observed range.

**How to measure long tasks.** Prop. 4 and Sec. 5.5 give a concrete protocol for suites that aim at multi-day tasks:

- (1) Spend new long-task runs on *distinct* tasks, one run each.
- (2) Get pass^*j* and pass@*m* there by transferring the heterogeneity law from replicate-rich shorter tasks.
- (3) Check the transfer on a small replicated subset at the target length (Prop. 4c).
- (4) Report out-of-window pass@1 errors as a routine diagnostic.

On TH1.1, step (1) halves the RMSE of every quantity we examined at a fixed budget. The round-2 design rule *n* ≥ (*T*\*/*T*_max)^*k* (replicates on shorter tasks reaching a longer length) remains correct under invariance. Prop. 4 shows why it is the wrong economy: it buys *hazard*, and the binding unknown is *location*.

**Prospective predictions for a suite with 16–80 h tasks.** If METR or others add ≥ 40 such tasks with ≥ 6 runs each, we predict the following from TH1.1.

- (i) pass^4 and pass@4 at the new lengths are within 0.05 of the beta(*H*) transfer from ≤ 16 h tasks, given the new pass@1. Shape transfers.
- (ii) *H* in the new stratum is ≥ 0.5 whenever pass@1 is in (0.1, 0.9).
- (iii) Whether pass@1 falls inside the 40 h bounds of Table 5 is the open question that the new tasks exist to answer.

**Implications for agent design.** When *H* is large, re-running the same agent on the same long task buys little (Prop. 3), and about four-fifths of the heterogeneity is shared across agents. Interventions that change the agent–task interaction should be worth more than resampling: verified sub-goals, external verifiers (Kambhampati et al., 2024) and memory or hand-off across sessions. Whether the 1–4 h location excess reflects within-run error accumulation (Sinha et al., 2025) or a change in what tasks of that length demand cannot be decided from outcome logs (Theorem 1). Checkpoint data of the kind Zhao (2026) proposes could decide it.

## 7 Limitations

- **Shape invariance is tested only against the alternatives it can see.** Table 3 shows that the decomposition detects changes of spread but not a growing block of impossible tasks. On TH1.1 the never-solved, mostly estimated-length long tasks are such a block. Removing them halves the ≥ 1 h pass@1 error and makes the NPMLE intervals include 0 (Table 1). So part of what we call "location failure" may be task validity at the long end.
- **Bootstrap size.** The full refit bootstrap has 60 draws, so its percentile intervals are coarse. Limits near 0 (for example +0.002, +0.019 and −0.020) should not be read finely, and whether the NPMLE error over the wider ≥ 1 h and 2–8 h bands excludes 0 is not settled. A longer run would sharpen the intervals.
- **Location error estimates are noisy.** Δ is computed from a discrete NPMLE law, so matched shifts can jump. We use Δ only qualitatively (step versus persistent slope), and even that rests on 6 of 14 agents.
- **Few long tasks.** There are 55 tasks ≥ 4 h, 40 of them with estimated lengths, and only 5 ≥ 16 h. The 1–4 h band has 18 tasks in 14 families.
- **Shared tasks.** All agents share the tasks. The family bootstrap respects this. Per-agent counts in Table 6 do not.
- **Design comparison.** It uses the observed runs as the population, so it is a resampling experiment, not new data. At *R* = 48 the single-run design nearly exhausts the 55 long tasks.
- **Likelihood bounds** are profile-LR bounds on a 105-point frailty grid with a union over a *k* grid. They are not exact finite-sample confidence sets. Without SWAA, one agent's *k* interval reaches the grid edge.
- **Replicate independence.** Shared infrastructure failures could inflate within-task correlation. Dropping usage-limit runs did not change the round-1 results.
- **Scope.** The data are METR's automatically scored software, ML and cybersecurity tasks. Real multi-day work involves interruptions, coordination and changing specifications. We ran no agents.
- **Prior work read only in part.** We read Zhao (2026), Mahendrakar (2026) and Reasoning Under Uncertainty (2026) only through abstracts and extracts. They may contain points we have not credited.

## 8 Conclusion

Short-task calibration did not predict how often agents succeed on tasks of one to four human-hours in METR's suite. This holds with a nonparametric heterogeneity model, with full refitting uncertainty and with the trivial sub-minute tasks removed. Everything *else* about those longer tasks was predicted. Once their pass@1 was known, the replicate structure followed from short tasks. Proposition 4 explains why: under a length-invariant shape, every length-forecast error is one number per length, and that number is exactly what outcome data on shorter tasks cannot reveal.

For the question this paper started from, the answer is that today's public data bound frontier agents' success on a random 40-hour suite task above by about 0.2–0.4, and cannot speak to weeks. Learning more requires measuring pass@1 at the target lengths. That is cheap when done the right way: one run each on many new long tasks, with replicates on shorter tasks supplying the heterogeneity.

## References

All references were checked to exist by web search in November–December 2026. For items we could read only in part, the text says so.

- Backlund, A. and Petersson, L. (2025). Vending-Bench: A Benchmark for Long-Term Coherence of Autonomous Agents. arXiv:2502.15840.
- Chen, M., et al. (2021). Evaluating Large Language Models Trained on Code. arXiv:2107.03374.
- Elbers, C. and Ridder, G. (1982). True and spurious duration dependence: the identifiability of the proportional hazard model. *Review of Economic Studies*, 49(3), 403–409.
- Feller, W. (1971). *An Introduction to Probability Theory and Its Applications, Vol. II* (2nd ed.). Wiley.
- Heckman, J. J. and Singer, B. (1984a). A method for minimizing the impact of distributional assumptions in econometric models for duration data. *Econometrica*, 52(2), 271–320.
- Heckman, J. J. and Singer, B. (1984b). The identifiability of the proportional hazard model. *Review of Economic Studies*, 51(2), 231–241.
- Honoré, B. E. (1993). Identification results for duration models with multiple spells. *Review of Economic Studies*, 60(1), 241–246.
- Kambhampati, S., Valmeekam, K., Guan, L., Verma, M., Stechly, K., Bhambri, S., Saldyt, L. and Murthy, A. (2024). Position: LLMs Can't Plan, But Can Help Planning in LLM-Modulo Frameworks. *ICML 2024*, PMLR 235:22895–22907. arXiv:2402.01817.
- Kiefer, J. and Wolfowitz, J. (1956). Consistency of the maximum likelihood estimator in the presence of infinitely many incidental parameters. *Annals of Mathematical Statistics*, 27(4), 887–906.
- Kish, L. (1965). *Survey Sampling*. Wiley.
- Kwa, T., West, B., Becker, J., Deng, A., Garcia, K., Hasin, M., Jawhar, S., Kinniment, M., Rush, N., Von Arx, S., et al. (2025). Measuring AI Ability to Complete Long Tasks. arXiv:2503.14499 (NeurIPS 2025).
- LessWrong (2026a). "A(nother) look at METR's time horizon: tasks of the same duration get solved months apart." https://www.lesswrong.com/posts/qHztdHtoXixCWAr7z/
- LessWrong (2026b). "(Updated) METR's data can't distinguish between trajectories (and 80% horizons are an order of magnitude off)." https://www.lesswrong.com/posts/sBEzomgnYJmYHki9T/
- Liu, F., Gala, J., Nilaksh, Bahdanau, D., Reddy, S. and Larochelle, H. (2026). BRIDGE: Predicting Human Task Completion Time From Model Performance. arXiv:2602.07267.
- Mahendrakar, P. (2026). Three Hazards Under One Horizon. Preprint, Zenodo, 8 October 2026, doi:10.5281/zenodo.23240102. (Read only through abstracts.)
- Merlet, A. (2026). The Reliability Gap: Repeated-Trial Consistency and the Deployable Autonomy Horizon of Frontier AI Agents. Preprint, Research Square, doi:10.21203/rs.3.rs-11447587/v1.
- METR (2025). How Does Time Horizon Vary Across Domains? Blog post, 14 July 2025. https://metr.org/blog/2025-07-14-how-does-time-horizon-vary-across-domains/
- METR (2026). Time Horizon 1.1. Blog post, 29 January 2026. https://metr.org/blog/2026-01-29-time-horizon-1-1/ ; data: https://github.com/METR/eval-analysis-public (commit 52cb829c7a2efb2d659285c4b1768d191d97f8d2).
- METR (2026b). Impact of modelling assumptions on time horizon results. Note, 20 March 2026. https://metr.org/notes/2026-03-20-impact-of-modelling-assumptions-on-time-horizon-results/
- Nguyen, D. T. and Fithian, W. (2026). On the estimation and validity of AI time horizons—a statistical look at the METR plot. arXiv:2610.12466 (NeurIPS 2026).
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
