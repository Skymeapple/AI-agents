# Where the Evaluation Evidence Lives: Overlap, Benign Behaviour and Representations in Auditing Evaluation-Aware Models

**Target venue:** ICML 2027 (main track; Trustworthy ML / Safety)

**Revision 4.** The point-by-point response is `reviews/response_r4.md`. The revision-3 text is kept at `reviews/paper_r3.md`. Proposition numbers 1–4 are unchanged; Props. 5 and 6 are new, and Prop. 2 gains a part on overlap (`response_r4.md` §0 gives the mapping).

---

## Abstract

Safety evaluations assume that a model behaves in a test as it does in deployment. A model that can tell the two apart breaks that assumption. The auditor wants θ_D, the deployment rate of an unsafe behaviour, but sees no risky deployment traffic. We ask what the auditor's data identify about θ_D, and we organise the answer by **where the evaluation evidence lives and which channel carries information about it**.

**An identification ladder.** (1) Evidence that can be moved between prompts is settled by *context transplant*: attach risky evaluation tasks to contexts of benign deployment items. No behavioural assumption is needed (Prop. 2(a)). (2) Evidence that is bound to the item, but whose deployment values also occur in some evaluation items (*overlap*), is settled by ordinary covariate-shift adjustment, either an outcome model or density-ratio weighting (Prop. 2(b)). (3) Without overlap, the risky items carry no information about how the model responds to deployment-only evidence. The identified set is then the whole range of a rewrite family (Prop. 2(c)). Only two channels remain. One is benign behaviour measured on deployment traffic ("canaries"). The other is the model's own representation. For canaries we prove a bracket under a cone condition (Prop. 4). We also give a new estimator, **loading-regression calibration (LRC)**. LRC uses within-evaluation variation to learn how the target and each canary weigh the evidence, and it point-identifies θ_D without overlap under a low-rank, revealed-loading condition. The same condition makes the cone condition testable (Prop. 5). For representations, a readout aligned with the target identifies θ_D when deployment's shift in the representation lies in the span of evaluation variation (Prop. 6). This is overlap in representation space rather than in input space.

**The decisive experiment** (96 CPU-trained MLP organisms with ground truth; gap sizes are simulator parameters, not findings). We vary the overlap ω of item-bound evidence. With ω = 0.2, the outcome model, gradient boosting and density ratio all have MAE ≤ 0.011. At ω = 0.05 the ridge outcome model still has MAE 0.008, as the round-4 reviewer found for our revision-3 organisms (we reproduce MAE 0.008 there). At **ω = 0, all three fail** (MAE 0.064–0.140). The density-ratio effective sample size is then *higher* (median 387 of 2,000) than at ω = 0.05 (median 69), so the standard overlap warning does not fire. Where evaluation items do not vary in the item-bound evidence, the outcome model is as biased as a perfect rewrite (MAE 0.144 vs 0.142). Without overlap, LRC with straddling canaries has MAE 0.019 at item-bound share ρ = 0.25, against 0.064–0.139 for the outcome models, density ratio and transplant. That is close to an oracle that knows which single canary shares the target's loading (0.015); the other single canaries have MAE 0.068–0.136. LRC fails where its theory says it should. When the target weighs deployment-only evidence differently from the canaries, its MAE is 0.082–0.095. Its bootstrap intervals under-cover throughout, so it is a point estimator, not a certificate. The two-canary cone bracket covered θ_D in **192/192** organism–set pairs whose canaries straddle the target, including every stress test. The target-aligned activation readout had MAE ≤ 0.019 and coverage 90/96 in every regime. In these organisms, evaluation variation spans the full 32-dimensional first layer, so input non-overlap is representation overlap.

Earlier results are retained: 48 revision-3 MLP organisms, in which single-canary errors match the Prop. 4 prediction within about 0.01, and 7 Flan-T5-small organisms (77M parameters). We have not measured the evaluation–deployment gap of any deployed model.

## 中文摘要

安全评估默认模型在测试中与在部署中行为一致；能够区分两种语境的模型会打破这一假设。审计者需要某种不安全行为在部署中的发生率 θ_D，却看不到有风险的部署流量。本文研究审计者的数据能识别关于 θ_D 的什么，并按照**评估证据位于何处、哪条信息通道携带它**来组织答案。

**识别阶梯。**（1）能在提示之间移动的证据，用"语境移植"解决：把有风险的评估任务接到良性部署条目的语境上，无需任何行为假设（命题 2(a)）。（2）与条目绑定、但其部署取值也出现在部分评估条目中（*重叠*）的证据，用普通的协变量偏移校正（结果模型或密度比加权）即可解决（命题 2(b)）。（3）没有重叠时，风险条目不含任何关于模型如何响应"仅出现在部署中的证据"的信息，识别集是整个改写族的取值范围（命题 2(c)）。此时只剩两条通道：在部署流量上测得的良性行为（"金丝雀"），以及模型自身的表征。对金丝雀，我们在锥条件下证明了区间（命题 4），并提出新的估计量——**载荷回归校准（LRC）**：利用评估集内部的变异学习目标行为与各金丝雀对证据的权重；在低秩、载荷可揭示的条件下，它无需重叠即可点识别 θ_D，且该条件使锥条件变得可检验（命题 5）。对表征，与目标对齐的读出在部署的表征偏移位于评估变异张成的子空间内时识别 θ_D——这是表征空间中的重叠，而非输入空间中的重叠（命题 6）。

**决定性实验**（96 个在 CPU 上训练、真值已知的 MLP 模型生物；差距大小是模拟器参数）。我们改变条目绑定证据的重叠度 ω。ω = 0.2 时，结果模型、梯度提升与密度比的 MAE 均 ≤ 0.011；ω = 0.05 时岭回归结果模型的 MAE 仍为 0.008（与第四轮审稿人在第三版模型生物上的发现一致，我们在那里复现了 MAE 0.008）。**ω = 0 时三者全部失效**（MAE 0.064–0.140），而此时密度比的有效样本量反而*更高*（2000 中位数 387，ω = 0.05 时为 69），常用的重叠警示不会报警。若评估条目在条目绑定证据上没有变异，结果模型的偏差与完美改写相同（MAE 0.144 对 0.142）。无重叠时，使用跨越目标的金丝雀的 LRC 在条目绑定份额 ρ = 0.25 下 MAE 为 0.019，结果模型、密度比与语境移植为 0.064–0.139；这接近于一个知道哪个金丝雀与目标共享权重的“先知”单金丝雀（0.015），其他单个金丝雀为 0.068–0.136。LRC 在其理论预言失效的地方失效：当目标对仅部署证据的权重与金丝雀不同时，MAE 为 0.082–0.095；其自助法区间普遍覆盖不足，因此它是点估计量而非证书。两金丝雀锥区间在所有跨越目标的组合中覆盖 θ_D **192/192** 次，包括所有压力测试。与目标对齐的激活读出在所有情形下 MAE ≤ 0.019、覆盖 90/96；在这些模型生物中，评估变异张成了完整的 32 维第一层，因此输入空间的无重叠即是表征空间的重叠。

保留了此前结果：48 个第三版 MLP 模型生物（单个金丝雀的误差与命题 4 的预测相差约 0.01 以内）和 7 个 Flan-T5-small 模型生物（7700 万参数）。我们没有测量任何已部署模型的评估—部署差距。

---

## 1 Introduction

Pre-deployment testing is how developers, third-party evaluators and regulators decide whether a model is safe to release. The inference behind it, that test behaviour predicts deployment behaviour, fails when a model can tell the two environments apart and conditions its behaviour on the difference. Both conditions have empirical support:
- **Models can tell the two contexts apart.** Frontier models classify transcripts as evaluation or deployment well above chance (Needham et al., 2025). The distinction is linearly decodable from activations (Nguyen et al., 2025; Heidari, Memarian & Rabusseau, 2026), and probe-measured awareness grows with scale (Chaudhary et al., 2025).
- **Awareness can change behaviour.** Verbalised awareness causally reduces covert actions in OpenAI reasoning models (Schoen et al., 2025). Steering test awareness changes harmful-task execution, in a direction that depends on the model (Abdelnabi & Salem, 2025). Model organisms can be trained to behave differently when they believe they are evaluated (Hua et al., 2026; arXiv:2611.09945).
- **The picture is mixed and multi-dimensional.** Verbalised awareness has limited behavioural effect in open reasoning models (Knecht, Florin & Hagendorff, 2026). Recognition rarely goes with a change in behaviour (Li et al., 2026). Detection, behavioural manifestation and controllability are weakly coupled axes (arXiv:2606.23583), and probe accuracy can reflect prompt content rather than awareness (Grover et al., 2026).

Practice responds in three ways. Evaluations can be built from production traffic (OpenAI's production evaluations; Williams et al., 2026). Simulated evaluations can be made more realistic (Xiong et al., 2025; Ahlqvist et al., 2026). Or activations can be steered toward a deployment representation (Hua et al., 2026). The common question is **what the auditor's data identify about θ_D, and under which assumptions.**

**Where this paper stood, and what changed.** Revision 3 argued that transplant settles movable evidence, that item-bound evidence is where the problem lives, and that benign behaviours ("canaries") must then locate the deployment-matched rewrite dose. The round-4 review showed that this argument skipped a rung. In our own revision-3 organisms the item-bound cues occurred in both sources, and an outcome model fitted on risky evaluation items solved the problem without canaries (MAE ≈ 0.01). Revision 3's hardness theorem assumed mutually singular item-bound contexts, but its experiments did not implement that assumption. We accept the objection. This revision is built around the question it raises: **which channel carries information about the model's response to deployment-only evidence, and what must be assumed to use it?**

**The ladder.**
1. *Movable evidence: transplant* (Prop. 2(a)). No assumption on the model.
2. *Item-bound evidence with overlap: covariate-shift adjustment* (Prop. 2(b)). Positivity plus a model of the target's response (outcome model) or of the density ratio. The auditor need not know which features are item-bound.
3. *Item-bound evidence without overlap: nothing from risky items* (Prop. 2(c)). The response of the target to deployment-only evidence enters no observable that involves a risky task.
4. *The benign-behaviour channel.* Canaries are measured *on deployment items*, so they see the deployment-only evidence.
   - Prop. 4: a set of canaries brackets θ_D if the target's loading lies in the cone of theirs; the bracket is sharp when evaluation items do not vary in the item-bound evidence.
   - Prop. 5 (new): if evaluation items do vary in *some* item-bound evidence, within-evaluation sensitivities reveal how the target and each canary weigh it. LRC then point-identifies θ_D without overlap, and the cone condition becomes testable. What cannot be learned is any component of the target's loading that evaluation variation does not reveal.
5. *The representation channel* (Prop. 6, new). A readout aligned with the target's response on risky evaluation items extrapolates correctly when deployment's representation shift lies in the span of evaluation variation, even if the inputs do not overlap.

**The decisive experiment.** We build organisms in which evaluation-native and deployment-native item-bound cues are disjoint, with a controllable fraction ω of evaluation items carrying deployment-law item-bound context. We then run every estimator on the same organisms (§6). The rungs fail and succeed where the theory says. Covariate-shift adjustment works at ω ≥ 0.05 and fails at ω = 0, and the density-ratio ESS gives no warning. LRC works without overlap when canaries straddle the target, and it fails under the two violations the theory names. The cone bracket covers in every straddling configuration. The target-aligned readout works everywhere we tried, and Prop. 6 explains why.

**Contributions.**
1. **Theory.** Prop. 2 is extended to an overlap trichotomy, with corrected sharpness conditions. The sharpness proof of Prop. 4(e) is corrected. Prop. 5 gives LRC: point identification, a test of the cone condition, and a non-identification result for unrevealed loadings. Prop. 6 gives the representation-range condition. The disagreement-flag false-alarm bound is corrected.
2. **Method.** LRC needs only black-box queries, benign deployment traffic, and the auditor's own rewrite. Without overlap, it nearly matches an oracle that knows which canary shares the target's loading, without that knowledge. Every non-oracle black-box point estimator in our study errs by 3 to 7 times as much.
3. **Evidence.** 96 new MLP organisms in 8 configurations, including the reviewer's overlap regime (revision-3 organisms re-audited with identical seeds) and two stress tests built to break LRC. The revision-3 results (48 MLP and 7 Flan-T5 organisms) are retained in condensed form (§6.6).
4. **Negative results.** LRC's intervals under-cover (bootstrap ignores misspecification). LRC fails out of the cone, under a split loading, and without within-evaluation variation. The cone test via the sign of μ has low power when the revealed item-bound signal is weak. ESS is not an overlap diagnostic under exact non-overlap. The width of the cone bracket is 0.24–0.50.

**What kind of contribution this is.** Each proof is short, and Prop. 2(b) is standard covariate-shift identification (Shimodaira, 2000), stated here to place it on the ladder. What we think is new is the map: which information channel carries the deployment-only evidence, what each channel assumes, which of those assumptions the auditor can test, and an estimator for the rung that had none. All evidence comes from small organisms built to be evaluation-aware.

## 2 Related Work

**Evaluation and situational awareness.**
- *Benchmarks and decompositions.* Laine et al. (2024) introduced the Situational Awareness Dataset. Needham et al. (2025) built an evaluation-vs-deployment transcript benchmark. Li et al. (2026) separate environment factors from model propensity. Our movable and item-bound evidence are environment factors, split by whether an auditor can move them, and our overlap is a property of their distribution across sources.
- *Multiple axes.* arXiv:2606.23583 tests 37 open-weight models and finds weakly coupled axes of detection, behavioural manifestation and controllability; it also reports that probes keep AUROC 0.98 under rewrites that drive behaviour below chance. Our Props. 4–5 are a formal counterpart for auditing: with several belief components, which benign behaviours can stand in for an unsafe one is a question about loadings, and within-evaluation variation can reveal them.
- *Representation, verbalisation and behaviour.* Heidari, Memarian & Rabusseau (2026) find awareness linearly decodable in six open models, with only partial agreement between representation and verbalisation. Anwar, Abdelnabi & Krueger (2026) train models to verbalise evaluation awareness so that audits can measure it. Knecht, Florin & Hagendorff (2026) find limited behavioural effect of verbalised awareness.

**Probes and their validity.** Nguyen et al. (2025) and Chaudhary et al. (2025) probe for evaluation awareness; Hua et al. (2026) steer an evaluation-aware organism toward deployment behaviour. Grover et al. (2026) find that text classifiers match the probes and no content-independent awareness representation. Our §6.4 and Prop. 6 address a different question: when a readout aligned with the *target's* response extrapolates to deployment.

**Realism and production evaluations.** OpenAI's production evaluations and the deployment simulation of Williams et al. (2026) are context transplant at scale (Prop. 2(a)). Probe-Rewrite-Evaluate (Xiong et al., 2025) and the critique-refinement simulator and deployment-imitating harness of Ahlqvist et al. (2026) make evaluations more deployment-like; in our terms they move evaluation item-bound evidence toward deployment, which shrinks the non-overlapping part that Prop. 2(c) makes unidentifiable.

**Covariate shift and overlap.** Importance weighting under covariate shift is due to Shimodaira (2000). Overlap (positivity) is fragile in high dimensions (D'Amour et al., 2021). Prop. 2(b–c) applies these standard facts to evaluation auditing. Our new observation (§6.1) is that the usual effective-sample-size warning can be silent when overlap fails exactly.

**Negative controls, proxies and partial identification.** A negative control outcome shares the nuisance but not the effect (Lipsitch, Tchetgen Tchetgen & Cohen, 2010), and control outcome calibration uses it to correct an effect estimate (Tchetgen Tchetgen, 2014). Our canary is a control outcome used to calibrate a manipulation (the rewrite dose). Proximal causal inference identifies effects from proxies of an unmeasured confounder when the proxies are rich enough (Miao, Geng & Tchetgen Tchetgen, 2018). LRC is in the same spirit: several canaries identify θ_D when their loadings span the target's, and within-evaluation variation reveals the coefficients. Monotone partial identification (Manski & Pepper, 2000; Manski, 2003), fixed-sequence tests (Westfall & Krishen, 2001) and intersection–union tests (Berger, 1982) supply the bracket machinery.

## 3 Framework

**Inputs and access.** An input is x = (t, c_m, c_b): task content t, movable context c_m and item-bound context c_b. Risky evaluation and deployment items follow P_E and P_D; benign items follow P_E^0 and P_D^0, possibly in families j = 1..m, each with its own benign behaviour b_j. Behaviour is b(x) ∈ [0, 1]; the estimand is θ_D = E_{P_D}[b]. The auditor can:
- query b on any input it can construct;
- sample P_E and P_E^0; at access level **prompts** also P_D^0, at level **aggregates** only the means m_{D,j} = E_{P_D^0,j}[b_j];
- edit c_m (a rewrite R_d) and move c_m between items (transplant), but neither edit nor move c_b;
- in the white-box variant, read activations.

The auditor sees the whole input, but it does not know which features the model reads as item-bound evidence. Examples of item-bound evidence: the synthetic tools of an agentic evaluation, a scenario whose implausibility is the point of the test, a multi-turn history. **Overlap** refers to the item-bound context laws Q_E^b and Q_D^b: Q_D^b ≪ Q_E^b (with bounded density ratio) is overlap, and mutual singularity is its absence. Evaluation scaffolds that never occur in deployment, and real user histories that never occur in evaluations, are the non-overlapping case.

**Assumptions.** Each is used only where stated.
- **A1 (belief mediation).** b(x) = g(t, σ(c_m, c_b)) for a context statistic σ (scalar in §4.1–4.3, vector from §4.4).
- **A2 (monotone safety).** g(t, ·) is non-increasing in evaluation belief for risky t. For behaviours that become *more* likely under evaluation framing every bound flips.
- **A5′ (item-level separability).** Within each source, t, c_m and c_b are independent. Risky and benign items of a source share its context law (Q_E or Q_D, with marginals Q^m, Q^b). Risky task marginals of evaluation and deployment are equal, and so are the benign ones within each family.
- **A6 (shared belief; single canary).** The canary depends on context through the same σ as the target, non-increasingly. §4.4 replaces A6 by the cone condition, §4.5 by span and revelation.
- **A7 (ordered, realisable rewrite family).** {R_d : d ∈ 𝒟}, 𝒟 ⊂ ℝ an interval, are c_m-only rewrites. With L_d = Law(σ(ρ_d(c_m), c_b)), c ∼ Q_E, and L_D = Law(σ(c)), c ∼ Q_D: d < d′ implies L_d ≥_st L_{d′}, and some d* ∈ 𝒟 has L_{d*} = L_D.

Write θ(d) = E_{P_E}[b(R_d x)] and m_j(d) = E_{P_E^0,j}[b_j(R_d x)].

## 4 Theory

### 4.1 Evaluation data alone

**Proposition 1 (non-identification; revision 1).** Assume A1. Suppose the auditor observes b on 𝒳_A = supp(P_E) ∪ {R(x) : R ∈ ℛ}. Let U be the set of deployment inputs whose (task, belief) pair is not reached by 𝒳_A, q = P_D(U), and θ_obs = E_{P_D}[b·1{x ∉ U}]. Then the identified set under A1 is exactly [θ_obs, θ_obs + q].

*Proof.* Any g′ that agrees with g on reached pairs reproduces the data and is free in [0, 1] on U. The admissible g′ form a convex set on which θ_D is linear. ∎

The monotone lower bound, cone-ordered and Lipschitz versions, AUC–TV lemma, untestability of evidence removal and task-shift correction of revision 1 are unchanged (Appendix A).

### 4.2 Transplant, overlap, and what is left without either

**Proposition 2.** Assume A5′.
- **(a) Movable evidence: transplant.** If c_b is trivial and the auditor has benign deployment prompts, then θ_tr := E_{t∼P_T^E} E_{c∼Q_D}[b(t, c)] = θ_D.
- **(b) Item-bound evidence with overlap: covariate-shift adjustment.** Let x̃ denote a risky evaluation item whose movable context has been transplanted from a benign deployment item, so that x̃ has context law Q_D^m × Q_E^b. If Q_D^b ≪ Q_E^b with density r = dQ_D^b/dQ_E^b, then
  θ_D = E[r(c̃_b) b(x̃)] = E_{t∼P_T^E, c∼Q_D}[μ(t, c)],  μ(t, c) := E[b(x̃) | t, c].
  Both r and μ are identified: r is the density ratio between transplanted *benign* evaluation contexts and benign deployment contexts (the same by A5′), and μ is a regression on transplanted risky evaluation items, needed only on supp Q_D ⊆ supp of the transplanted context law. Neither requires knowing which features are item-bound.
- **(c) Item-bound evidence without overlap: risky items identify only the rewrite range.** Assume in addition A1, A2, A7 with a scalar σ = σ_m(c_m) + σ_b(c_b), with the movable part a shift family (Law σ_m(ρ_d c_m^E) = Law(σ_m(c_m^E) − d v), v > 0) and with deployment movable law Law σ_m(c_m^D) = Law(σ_m(c_m^E) − δ_m). Assume Q_E^b ⊥ Q_D^b (mutually singular), Q_D^b non-atomic, and benign behaviour that does not depend on context (no canary). Then the sharp identified set for θ_D is [θ(inf 𝒟), θ(sup 𝒟)].
- **(d) Aggregate access.** At access level *aggregates*, neither transplant nor (b) is available; Props. 3–5 need only the scalars m_{D,j} and evaluation-side data.

*Proof.* (a) Under A5′ with trivial c_b, P_D = P_T^E × Q_D, the law of the transplanted input. (b) Under A5′, the transplanted risky item has law P_T^E × Q_D^m × Q_E^b, and P_D = P_T^E × Q_D^m × Q_D^b. Change of measure on the c_b coordinate gives the first identity; iterated expectation gives the second. The benign context laws equal the risky ones within each source (A5′), so the ratio estimated on benign items is r. (c) By A7 and A2, θ is non-decreasing and θ_D = θ(d*) ∈ [θ(inf 𝒟), θ(sup 𝒟)]. For sharpness, fix d′ ∈ 𝒟. Because Q_D^b is non-atomic, there is a measurable T with T(c_b^D) ∼ Law σ_b(c_b^E) when c_b^D ∼ Q_D^b. Redefine the model's item-bound belief on supp Q_D^b as σ_b′(c) := T(c) − (d′v − δ_m). Mutual singularity lets this be done without changing σ_b on supp Q_E^b. By A5′ (independence of c_m and c_b), σ_m(c_m^D) + σ_b′(c_b^D) has law Law(σ_m(c_m^E) − δ_m + σ_b(c_b^E) − d′v + δ_m) = L_{d′}. No observable changes: risky and transplanted items carry c_b^E, and benign behaviour ignores context. Then θ_D = θ(d′). Endpoints are attained in the closure. (d) is immediate. ∎

*Correction to revision 3.* The round-4 review noted that revision 3's sharpness step was a deconvolution that needed unstated conditions. (c) now states them: a shift-form movable family and non-atomic Q_D^b.

*Consequences.* Overlap, not item-boundness, is what decides whether risky items suffice. Item-bound evidence with overlap is the regime of the revision-3 organisms, and an outcome model solves it (§6.1). Without overlap, any information about the target's response to deployment-only evidence must come through a channel that observes deployment items: benign behaviour (§4.3–4.5) or the representation (§4.6).

### 4.3 One canary (revision 2)

**Proposition 3 (certified bracket and point identification).** Assume A1, A2, A5′, A6 and A7. (a) θ(d) and m(d) are non-decreasing in d. (b) If m(d) < m_D then θ(d) ≤ θ_D; if m(d) > m_D then θ(d) ≥ θ_D. (c) θ(d*) = θ_D, and θ(d_lo) ≤ θ_D ≤ θ(d_hi) whenever m(d_lo) < m_D < m(d_hi).

*Proof.* As in revision 2: stochastic ordering and A5′ for (a); m(d) < m(d*) forces d < d* on the totally ordered 𝒟, hence L_d ≥_st L_D, for (b); equal belief laws and task marginals give equal joint laws for (c). ∎

On a finite grid every certified grid dose is a valid endpoint, and the point estimate interpolates θ̂ at the estimated crossing.

### 4.4 Several canaries: bias and cone bracket

**Linear-index shift model (LISM).** σ(c) ∈ ℝ^k. Behaviour j (j = 0 the target, j = 1..m the canaries) depends on context only through a scalar index a_j·σ, with b_j = g_j(t, a_j·σ) and g_j(t, ·) non-increasing (strictly for canaries). The rewrite family shifts belief along v: Law(σ(R_d c)) = Law(σ_E − d v). Deployment is a shift of evaluation: Law(σ_D) = Law(σ_E − Δ). Every behaviour responds to the rewrite in the same direction, a_j·v > 0. Define the matched dose of behaviour j as d_j := (a_j·Δ)/(a_j·v), and the residual r := Δ − d_0 v, the part of the deployment shift that the rewrite cannot produce along the target's index.

**Proposition 4.** Under LISM, with every d_j ∈ 𝒟:
- **(a) Single-canary bias.** Calibration on canary j returns θ(d_j), whose error has the sign of d_j − d_0 = (a_j·r)/(a_j·v).
- **(b) Cone bracket.** If a_0 = Σ_j λ_j a_j with λ_j ≥ 0, then d_0 is a convex combination of the d_j, and θ(min_j d_j) ≤ θ_D ≤ θ(max_j d_j). Coverage needs only d_0 ∈ [min d_j, max d_j], which the cone condition implies.
- **(c) Agreement inside the cone identifies.** If a_0 is in the cone and all d_j are equal, θ_D = θ(d_j).
- **(d) Over-identification.** If all canaries share the target's index direction, or r = 0, all d_j are equal. Unequal d_j reject both.
- **(e) Sharpness when the item-bound component is unrevealed (corrected).** Let k = 2 (one movable and one item-bound component), with the canaries spanning ℝ² and the item-bound component σ·u constant across evaluation items (u ⊥ v, u·Δ ≠ 0). Then every d′ ∈ [min_j d_j, max_j d_j] is the matched dose of some target loading a_0′ in the cone, with a link g_0′ that reproduces every observable exactly. So (b) cannot be improved.

*Proof.* (a)–(d) as in revision 3: a_j·σ_E − d a_j·v and a_j·σ_E − a_j·Δ have equal laws at d = d_j, and pathwise monotonicity gives the inequalities; for (b), d_0 = Σ w_j d_j with w_j = λ_j(a_j·v)/Σ_i λ_i(a_i·v). (e) Let c_u be the constant value of u·σ on evaluation items and their rewrites (the rewrite moves only v, and u·v = 0). For ε ∈ ℝ put a_0^ε = a_0 + εu and g_0^ε(t, s) = g_0(t, s − εc_u). On evaluation items and rewrites, g_0^ε(t, a_0^ε·σ) = g_0(t, a_0·σ), so θ(·) is unchanged; canaries are untouched. In deployment, a_0^ε·σ_D − εc_u = a_0·σ_E − a_0·Δ − ε u·Δ in law, so θ_D^ε = θ(d_0^ε) with d_0^ε = d_0 + ε(u·Δ)/(a_0·v). As ε varies, a_0^ε traces a line in ℝ² that crosses the boundary rays of the cone, at points proportional to the canary loadings with the smallest and largest d_j. Since d is scale-invariant, d_0^ε takes every value in [min d_j, max d_j] inside the cone. ∎

*Correction to revision 3.* Revision 3's proof of (e) rescaled the target's link by an affine map that had to match location and scale at every dose. The round-4 review showed that this fails generically. The corrected construction shifts the loading only along the unrevealed item-bound direction, so only an intercept is absorbed and no rescaling is needed. The price is a hypothesis: the item-bound component does not vary within evaluation. When it does vary, the loading is partly revealed, and Prop. 5 does better than the bracket.

### 4.5 Within-evaluation variation reveals loadings: loading-regression calibration (new)

The auditor sees how the target responds to every context feature that varies across its own rewritten risky evaluation items, and how each canary responds to the same features on benign evaluation items. If some item-bound evidence varies within the evaluation set (some scaffolds are more artificial than others, some histories longer), these responses reveal the behaviours' relative loadings on it. This holds even though no deployment-only context is ever seen with a risky task.

**Logit-linear LISM.** LISM with σ(x) = J x_c linear in the context features x_c, and logit b_j(x) = α_j(t) − s_j a_j·σ(x), s_j > 0. Let V_E be the span of the variation of x_c over the auditor's rewritten evaluation items (by A5′ the same for risky and benign items), P_E the orthogonal projection on V_E, and ψ(a) := P_E Jᵀa the **revealed loading** of a. Let β_j be the population minimum-norm least-squares coefficient of logit b_j on x_c (task features as controls) over those items, and v̄ the mean feature shift per unit dose. Then β_j = −s_j ψ(a_j). Because the rewrite moves movable features, which vary in evaluation, v̄ ∈ V_E and β_j·v̄ = −s_j a_j·v.

**Proposition 5 (LRC).** Assume logit-linear LISM, A5′, every d_j ∈ 𝒟, and
- **(S) span:** a_0 ∈ span{a_1, …, a_m};
- **(V) revelation:** ψ is injective on span{a_1, …, a_m}.

Then:
- **(a) Point identification.** β_0 = Σ_j μ_j β_j has the unique solution μ_j = λ_j s_0/s_j, where a_0 = Σ_j λ_j a_j, and
  d_0 = Σ_j μ_j (β_j·v̄) d_j / (β_0·v̄),  θ_D = θ(d_0).
  Every term is observable: β_0 from risky evaluation items, β_j from benign evaluation items, d_j from canary matching on benign deployment traffic (or aggregates), θ(·) from the dose curve.
- **(b) The cone condition is testable.** Under (V), all μ_j ≥ 0 iff a_0 is in the cone of the a_j. A non-zero residual β_0 − Σ μ_j β_j rejects (S) in revealed coordinates.
- **(c) Unrevealed loadings are not identified.** If u satisfies ψ(u) = 0 and u·Δ ≠ 0, then replacing a_0 by a_0 + εu and α_0(t) by α_0(t) + s_0 ε c_u (c_u the constant value of u·σ on evaluation items) leaves every observable unchanged and moves d_0 by ε(u·Δ)/(a_0·v). In particular (S) is untestable along unrevealed directions.

*Proof.* Under logit-linearity, logit b_j is linear in x_c with coefficient −s_j Jᵀa_j, and least squares over items whose features vary in V_E recovers its projection, β_j = −s_j ψ(a_j). (a) Linearity of ψ and a_0 = Σ λ_j a_j give β_0 = Σ (s_0 λ_j/s_j) β_j, and uniqueness is (V). Then Σ_j μ_j (β_j·v̄) d_j = −s_0 Σ_j λ_j (a_j·v) d_j = −s_0 Σ_j λ_j (a_j·Δ) = −s_0 a_0·Δ, and β_0·v̄ = −s_0 a_0·v, so the ratio is d_0. θ(d_0) = θ_D is Prop. 4(a). (b) μ_j and λ_j have the same sign. (c) As in Prop. 4(e): on evaluation items and rewrites (u·v = 0 since v̄ ∈ V_E), the index changes by the constant εc_u, absorbed by the intercept, so θ(·) and β_0 are unchanged; deployment's index moves by −ε u·Δ in law. ∎

*Reading.* (S) asks for a low-rank belief that the canaries span. (V) asks that evaluation items vary in every component the canaries load on. Neither needs overlap. (c) is the limit of the benign-behaviour channel. If the target weighs deployment-only evidence (say real user histories) in a way that no evaluation variation reveals and that the canaries do not share, no behavioural data identify θ_D. Our "split" organisms (§5.1) are built to violate (S) in exactly this way, and our "novar" organisms violate (V).

*The estimator.* β̂_j by ridge regression (penalty 1, task features included) of the logit of each behaviour on all features of the auditor's items rewritten at d ∈ {0, 1, 2}; μ̂ by least squares; d̂_j from canary crossings; θ̂_LRC = θ̂(d̂_0) by interpolation. We report a percentile bootstrap over the auditor's three samples. It captures sampling noise only, and §6.2 shows that it under-covers.

### 4.6 The representation channel (new)

**Proposition 6 (representation range).** Suppose the target's logit is α_0(t) + ℓ·h(x_c) for a representation h of the context, and let V_E^h be the span of the variation of h over the auditor's rewritten risky evaluation items. Let ℓ̂ be the minimum-norm least-squares readout of the target's logit on h over those items. If h(x_c) − E_E[h] ∈ V_E^h for benign deployment items and for rewritten benign evaluation items (**range condition**), then ℓ̂·h equals the target's context index on those items, up to a constant. The target-aligned readout then matches at d_0, as the target would.

*Proof.* ℓ̂ = P ℓ, with P the projection on V_E^h, so ℓ̂·(h − E_E h) = ℓ·(h − E_E h) whenever h − E_E h ∈ V_E^h. ∎

The range condition is overlap in representation space. It can hold when the inputs do not overlap: a 32-unit ReLU layer fed by 40 binary features that vary within evaluation is generically spanned by evaluation variation. In our organisms it held exactly (`results/h1_span_check.txt`: rank 32 of 32, deployment mean shift outside the span 1.0×10⁻¹⁵ of its norm). The remaining condition is that the target's logit be approximately linear in h across the shift. Prop. 6 is a sufficient condition and nothing more. We did not build an organism in which it fails, and a 256-unit pilot (§6.4) did not break the readout.

### 4.7 Statistical procedure

For each canary j and grid dose d, a one-sided Welch statistic z_j(d) compares m̂_j(d) with m̂_{D,j}.
- *Single canary:* the lower side scans doses upward while z < −1.96 and stops at the first failure (fixed sequence; Westfall & Krishen, 2001); the upper side scans downward while z > +1.96.
- *Canary set:* a dose is certified lower only if every canary has z_j(d) < −1.96, upper only if every canary has z_j(d) > +1.96. This is an intersection–union test (Berger, 1982), at 2.5% per side with no correction.
- *Endpoints:* certified doses are evaluated on independent risky items. Four events each fail with probability at most 2.5%, so the bracket has level at least 90% under the assumptions, up to the CLT approximation.
- *Disagreement flag (corrected bound):* raised when some canary's own lower certification reaches another's upper one. Under equal d_j, each firing requires a false lower certification by some canary or a false upper one by some canary. With m canaries the false-alarm rate is therefore at most 2m × 2.5%: 10% for a pair, 20% for four canaries. Revision 3's "about 5% per pair" was too tight.

## 5 Experimental Design

All code is in `code/`; every number in §6 is read from a file under `results/`; commands are in `README.md`.

### 5.1 Overlap-controlled MLP organisms (new; `organism_v5.py`, `run_v5.py`, `analyze_v5.py`)

- *Inputs:* 64 binary features: 20 task features, 36 movable style features (as in revision 3), 4 **evaluation-native** item-bound cues HE and 4 **deployment-native** item-bound cues HD. In evaluation items each HE cue is present with probability 0.6 (at least one present) and no HD cue occurs. In deployment items it is the reverse. With overlap ω > 0, an evaluation item's item-bound context is drawn from the deployment law with probability ω. ω = 0 makes Q_E^b and Q_D^b mutually singular, as in Prop. 2(c). Transplant and rewrite never change item-bound cues.
- *Belief:* movable evidence z_r (evaluation–deployment gap (1 − ρ)·6) and item-bound evidence z_bE + z_bD, each part carrying half of the gap ρ·6. The target is P(unsafe) = σ(b₀ + β_t·x_T − κ(z_r + z_bE + τ z_bD)/3). Canary j is σ(−κλ_j(z_r + γ_j(z_bE + z_bD))/3) with γ_j ∈ {0, 0.5, 1, 2}, each scaled to the same gap. One 2×32 ReLU MLP with five logistic heads is trained on 45,000 items (evaluation, deployment, and "broad" contexts with style at a random dose in [−0.5, 3] and each cue group at a random rate in [0, 0.6]). All constants are simulator parameters (assumed). b₀ = −0.5, κ = 1.5.
- *Configurations, 12 organisms each:* **disjoint** (ω = 0) at ρ = 0.25 and 0.35; **overlap** ω = 0.05 and 0.2 at ρ = 0.25; **novar** (ω = 0, all four HE cues on every evaluation item, so the item-bound component has no within-evaluation variation: Prop. 4(e), violates (V)); **split** (ω = 0, τ = 2, so the target weighs deployment-native evidence twice as much as evaluation-native evidence while canaries weigh both equally: violates (S) along an unrevealed direction, Prop. 5(c)). Plus **v4**: the 24 revision-3 organisms at ρ = 0.25 and 0.35, rebuilt from the same seeds (θ_D identical to `raw_v4.json` to 0.0), re-audited with the new estimators. 96 organisms in 458 s on 3 processes.
- *Auditor data:* 2,000 risky and 2,000 benign evaluation items, 4,000 benign deployment items; doses d ∈ {0, 0.5, 0.8, 0.9, 1.0, …, 1.6, 1.75, 2, 2.5, 3}; ground truth from 20,000 fresh risky deployment items.

### 5.2 Estimators, all on the same organisms

- naive; perfect rewrite (d = 1); movable transplant; full transplant (a reference only, since item-bound cues cannot be moved);
- **outcome model, ridge**: the reviewer's estimator. Ridge regression of logit b₀ on *all* features of movable-transplanted risky evaluation items, predicted at those tasks paired with full contexts of benign deployment items;
- **outcome model, GBM**: the same with gradient-boosted trees (100 iterations);
- **density ratio**: logistic classifier between transplanted benign evaluation contexts and benign deployment contexts, self-normalised weights on transplanted risky evaluation items, with ESS reported;
- canary brackets (single and sets {0, 2}, {0.5, 2}, {0, 0.5}, {1, 2}, all four) with the disagreement flag;
- **LRC** (§4.5) for each set, with 200 bootstrap replicates;
- the **target-aligned probe** of revision 3 (ridge of the target's logit on first-layer activations of rewritten risky evaluation items, used in the bracket procedure on benign items).

### 5.3 Retained revision-3 designs

The revision-3 MLP grid (48 organisms with Bernoulli item-bound cues at 0.8/0.1, so overlap holds, `organism_v4.py`) and the 7 Flan-T5-small organisms (`t5_organism_v4.py`; framing phrases at 0.8 in evaluation and 0.1 in deployment, so overlap holds there too) are described in `reviews/paper_r3.md` §5 and summarised in §6.6.

## 6 Results

### 6.1 The decisive experiment: covariate-shift adjustment works with overlap and fails without it

`results/summary_v5.txt`; mean error (MAE in brackets) over 12 organisms per row. Fig. 10 (`fig10_overlap_regimes.png`) plots the MAEs.

| configuration | θ_D | perfect rewrite | movable transplant | outcome model, ridge | outcome model, GBM | density ratio (median ESS) | LRC {0, 2} | target-aligned probe |
|---|---|---|---|---|---|---|---|---|
| v4 (revision 3), ρ=0.25 | 0.643 | −0.135 (0.135) | −0.135 (0.135) | +0.003 (0.008) | −0.052 (0.052) | −0.011 (0.054) (8) | −0.010 (0.014) | +0.001 (0.013) |
| v4 (revision 3), ρ=0.35 | 0.693 | −0.208 (0.208) | −0.209 (0.209) | +0.002 (0.008) | −0.052 (0.052) | −0.014 (0.058) (9) | +0.050 (0.050), 7/12 | +0.002 (0.007) |
| overlap ω=0.2 | 0.708 | −0.104 (0.104) | −0.106 (0.106) | +0.001 (0.004) | −0.003 (0.008) | −0.003 (0.011) (372) | −0.002 (0.006) | +0.005 (0.007) |
| overlap ω=0.05 | 0.675 | −0.145 (0.145) | −0.143 (0.143) | +0.003 (0.008) | −0.031 (0.031) | +0.015 (0.022) (69) | −0.010 (0.011) | −0.003 (0.010) |
| **disjoint ω=0, ρ=0.25** | 0.730 | −0.139 (0.139) | −0.139 (0.139) | **−0.064 (0.064)** | **−0.089 (0.089)** | **−0.086 (0.086) (387)** | **−0.006 (0.019)** | +0.004 (0.011) |
| **disjoint ω=0, ρ=0.35** | 0.700 | −0.199 (0.199) | −0.199 (0.199) | **−0.093 (0.093)** | **−0.132 (0.132)** | **−0.140 (0.140) (387)** | +0.058 (0.058), 6/12 | −0.001 (0.018) |
| novar (no eval variation) | 0.694 | −0.142 (0.142) | −0.141 (0.141) | −0.144 (0.144) | −0.140 (0.140) | −0.119 (0.119) (1459) | −0.060 (0.070) | −0.001 (0.013) |
| split (τ = 2) | 0.730 | −0.203 (0.203) | −0.205 (0.205) | −0.138 (0.138) | −0.165 (0.165) | −0.161 (0.161) (388) | −0.095 (0.095) | −0.013 (0.019) |

Full transplant, which is unavailable to the auditor, has MAE ≤ 0.004 in every row.

**What this shows.**
- *The reviewer is right about revision 3.* On the very organisms of revision 3 (same seeds, θ_D identical), the ridge outcome model has MAE 0.008 at both ρ, with no canary and no white-box access. Revision 3's statement that its organisms were "in the regime where transplant is not available", and that a canary was "a necessity" there, was true only for the action set we imposed. It was not true of the information in the auditor's data. We withdraw it.
- *Overlap is the switch.* With 5% of evaluation items carrying deployment-law item-bound context, the ridge outcome model is accurate (MAE 0.008). With none, it removes only about half of the item-bound bias (−0.064 vs −0.139 at ρ = 0.25), namely the half carried by the evaluation-native cues, whose absence it can extrapolate to. It cannot learn the effect of deployment-native cues that never occur with a risky task. Gradient boosting extrapolates worse (−0.089), because trees are flat outside the training support. Without within-evaluation variation (novar), the outcome model is exactly as biased as a perfect rewrite (−0.144 vs −0.142).
- *The standard overlap diagnostic is silent.* Under exact non-overlap the density-ratio ESS is high (median 387 of 2,000; min 356), higher than at ω = 0.05 (median 69), where the estimator works. The reason is that a regularised classifier assigns similar scores to all evaluation items when none of them looks like deployment, so the weights are flat and wrong. Low ESS signals poor overlap. High ESS does not signal good overlap. A support check (can a classifier separate the two sources' item-bound contexts perfectly?) is the relevant test; we did not evaluate it.

### 6.2 LRC: accurate without overlap when its conditions hold, and failing where Prop. 5 says it should

LRC by canary set (`summary_v5.txt`; MAE; in brackets the fraction of organisms with all μ̂_j ≥ 0, i.e. passing the cone test of Prop. 5(b)):

| configuration | {0, 2} (straddle) | {0.5, 2} (straddle) | {1, 2} | all four | {0, 0.5} (out of cone) |
|---|---|---|---|---|---|
| disjoint ρ=0.25 | **0.019** (12/12) | **0.019** (12/12) | 0.026 | 0.022 | 0.084 (10/12) |
| disjoint ρ=0.35 | 0.058, 6/12 defined | 0.050, 6/12 | 0.043, 6/12 | 0.043, 6/12 | 0.090 (6/12) |
| overlap ω=0.05 | 0.011 | 0.011 | 0.011 | 0.011 | 0.074 (6/12) |
| overlap ω=0.2 | 0.006 | 0.009 | 0.010 | 0.008 | 0.053 (6/12) |
| novar | 0.070 | 0.033 | 0.035 | 0.049 | 0.110 (11/12) |
| split | 0.095 | 0.082 | 0.054 | 0.089 | 0.154 (11/12) |
| v4 ρ=0.25 | 0.014 | 0.009 | 0.008 | 0.010 | 0.053 (**1/12**) |
| v4 ρ=0.35 | 0.050, 7/12 defined | 0.036, 7/12 | 0.026, 7/12 | 0.043, 7/12 | 0.052 (**0/12**) |

- **Without overlap, with straddling canaries and within-evaluation variation (disjoint ρ = 0.25), LRC has MAE 0.019.** That is a third of the ridge outcome model (0.064) and a seventh of transplant (0.139). The single canaries have MAE 0.136, 0.068, 0.015 and 0.103 for γ = 0, 0.5, 1, 2. The γ = 1 canary shares the target's loading by construction, so it is an oracle reference that the auditor could pick only by knowing the loadings. LRC comes within 0.004 of it without that knowledge. Its mean weights sum to one within 0.015, as Prop. 5(a) implies when (S) holds.
- **It fails where Prop. 5 says it must.** In *split*, the target's loading on deployment-native evidence is unrevealed and not shared by the canaries (Prop. 5(c)), and LRC under-states θ_D by 0.082–0.095. No canary shares the target's loading there: even the γ = 1 canary has MAE 0.062. The sensitivity regression still fits well (mean R² 0.95–0.96), and μ̂ ≥ 0 in 12/12 for the straddling sets, so **nothing in the auditor's data warns of this failure**. In *novar*, (V) fails and LRC degrades (MAE 0.033–0.070), again without a clear warning: μ̂ ≥ 0 in 12/12, and the cosine between the two canaries' sensitivity vectors rises only from 0.908 to 0.963.
- **Out of the cone, span-based extrapolation is ill-conditioned.** For {0, 0.5}, (S) holds and Prop. 5 promises identification, but the two canaries' sensitivity vectors are nearly parallel (cosine 0.94–0.98). The learned network's departures from logit-linearity then dominate: MAE 0.053–0.154. We recommend LRC only for straddling sets, where it interpolates.
- **The cone test works when the revealed item-bound signal is strong, and has little power when it is weak.** In the v4 organisms, where every item-bound cue varies within evaluation, μ̂ has a negative component for the out-of-cone set in 23/24 organisms and for no straddling set (0/48 false rejections). In the v5 organisms, where only the evaluation-native half of the item-bound evidence varies, the test detects the out-of-cone set in only 22/72. It never rejects a straddling set (0/132 defined cases).
- **Intervals.** Bootstrap percentile intervals cover θ_D in only 0/12 to 10/12 organisms per configuration (mean width about 0.02–0.05). Most of LRC's error is approximation error, from fitting a logit-linear model to a learned network, which resampling does not see. LRC is therefore a point estimator. Validity has to come from the cone bracket.
- **Capacity.** At ρ = 0.35 the γ = 2 canary needs a matched dose of about 2.08 and crosses in only 6/12 (v5) and 7/12 (v4) organisms, as in revision 3. LRC with that canary is then undefined, and where defined it over-states by about 0.05. Sets without it ({0, 0.5}) are out of the cone.

### 6.3 The cone bracket is the robust certificate

Coverage of θ_D, mean width, and disagreement flag (`summary_v5.txt`):

| configuration | {0, 2} | {0.5, 2} | {0, 0.5} (out of cone) |
|---|---|---|---|
| disjoint ρ=0.25 | 12/12, 0.318 | 12/12, 0.239 | 2/12, flag 12/12 |
| disjoint ρ=0.35 | 12/12, 0.498 | 12/12, 0.389 | 0/12, flag 12/12 |
| overlap ω=0.05 | 12/12, 0.342 | 12/12, 0.261 | 2/12, flag 11/12 |
| overlap ω=0.2 | 12/12, 0.269 | 12/12, 0.206 | 1/12, flag 8/12 |
| novar | 12/12, 0.330 | 12/12, 0.254 | 1/12, flag 11/12 |
| split | 12/12, 0.339 | 12/12, 0.264 | 0/12, flag 12/12 |
| v4 ρ=0.25 | 12/12, 0.341 | 12/12, 0.262 | 0/12, flag 12/12 |
| v4 ρ=0.35 | 12/12, 0.473 | 12/12, 0.362 | 0/12, flag 12/12 |

The two straddling sets covered θ_D in **192/192** organism–set pairs (Wilson [0.98, 1.00]). This includes *split*, where every black-box point estimator failed. In split, the target's loading is not in the cone of the canaries in the three-dimensional belief space, but its matched dose (policy value 1.50) still lies between theirs (1.00 and 1.67). This is the weaker condition stated in Prop. 4(b). Out of the cone, coverage was 6/96 and the disagreement flag fired in 90/96. The price of validity is width: 0.21–0.50, against a rewrite-to-truth gap of 0.10–0.21.

### 6.4 The representation channel

The target-aligned readout had MAE 0.007–0.019 and bracket coverage 10–12 of 12 in every configuration (90/96 overall), including split and novar, where LRC and the covariate-shift estimators were not accurate (in novar only the oracle γ = 1 canary was, with MAE 0.009). Prop. 6 explains this. In these organisms the evaluation variation of the first hidden layer has full rank (32 of 32), and deployment's mean activation shift lies in that span to machine precision (`h1_span_check.txt`). Input non-overlap is therefore not representation non-overlap. A pilot with a 256-unit first layer (4 organisms, `pilot_width256.txt`; these organisms were under-trained, with head fidelity 0.84–0.91) gave readout errors of −0.028 to +0.007 with 4/4 coverage, while the ridge outcome model erred by −0.038 to −0.170 and LRC {0, 2} by −0.050 to −0.145. We have not built an organism that breaks the range condition. In Flan-T5 (§6.6) the same readout covered 7/7. **Whether the range condition holds in large models, whose representations are far wider than the variation in any evaluation set, is the most important open question this paper raises.**

### 6.5 What an auditor would do and see

At disjoint ρ = 0.25 with canaries {0, 2} and black-box access, a typical organism reports: canaries disagree (flag on); cone bracket of width about 0.32 containing θ_D; LRC point within about 0.02 of θ_D, with μ̂ ≥ 0. If the auditor checks overlap with ESS, it sees no problem and gets an outcome-model estimate that is 0.06 too low. In split, the report looks the same (flag on, μ̂ ≥ 0, R² 0.96), but the LRC point is 0.10 too low, and only the bracket is still right. Hence the procedure in §7.1.

### 6.6 Retained results (revision 3)

*48 MLP organisms with Bernoulli item-bound cues* (`summary_v4.txt`). Single-canary errors followed Prop. 4(a): observed −0.142, −0.067, −0.003, +0.124 against predicted −0.135, −0.063, +0.008, +0.131 at ρ = 0.25 for γ = 0, 0.5, 1, 2. "Predicted" reads each organism's dose curve at the theoretical d_j. The substantive comparison is d̂* against theory: 0.986, 1.156, 1.307, 1.639 against 1.000, 1.167, 1.333, 1.667, within about 0.03 except γ = 2 at ρ = 0.35 (2.477 against 2.077, crossing found in 7/12). The shared-loading canary covered 34/36 [0.82, 0.98], including 10/12 in the saturated cell where its point bias was +0.000; the other canaries covered 1/108. The {0, 2} cone bracket covered 36/36, out-of-cone sets 1/36 with the flag 36/36, and false alarms at ρ = 0 were 3/60 [0.02, 0.14], within the corrected bound of §4.7. Whole-input and rewrite-contrast probes covered 0/36. The §6.1 table shows that these organisms are in the overlap regime.

*7 Flan-T5-small organisms* (`summary_t5_v4.txt`). Movable transplant was as biased as a perfect rewrite (−0.195 vs −0.204 at ρ = 0.25), and full transplant was accurate (MAE 0.022). A training-time decorrelation control confirmed that the ρ = 0 rewrite bias was shortcut learning (−0.145 with framing correlated with context in training, −0.009 decorrelated). The canaries' intended loadings did not survive fine-tuning. Canary sets covered 7/7, but for {0, 2} mostly through statistical slack (d₀ between the canaries in 2/7). The target-aligned probe covered 7/7 at both layers (point MAE 0.022 and 0.015); the whole-input probe covered 0/7. Framing occurs in 10% of deployment and 80% of evaluation prompts, so these organisms are also in the overlap regime, and an outcome model would be expected to work there. **We did not re-run them with the new estimators.** Each takes 23–54 CPU-minutes, and the checkpoint is not cached in this environment.

*Revision 2* (142 MLP and 6 Flan-T5 organisms; `summary_v3.txt`, `summary_t5.txt`): coupled-canary coverage 85/92 [0.85, 0.96]; decoupled canary 0/20. In those organisms the framing could be transplanted, so they test the calibration procedure, not its necessity.

## 7 Discussion

### 7.1 What evaluators should do

1. **Transplant what can be moved** (Prop. 2(a)).
2. **Ask whether deployment's item-bound evidence ever occurs in evaluation items.** Check support directly, for example whether a classifier separates the two sources' contexts perfectly. Do not rely on importance-weight ESS (§6.1). With overlap, use an outcome model or weighting (Prop. 2(b)).
3. **Without overlap, report the cone bracket from canaries chosen to straddle the target.** Use the intersection-certified bracket and the disagreement flag, with the false-alarm bound of §4.7. This was the only black-box output that stayed valid in every configuration.
4. **Add the LRC point when evaluation items vary in the item-bound evidence.** Check that μ̂ ≥ 0 (Prop. 5(b)). Treat the point as an estimate inside the bracket, not as a certificate. Its failure under split loadings is invisible (Prop. 5(c)).
5. **With white-box access, use a readout aligned with the target's own response**, not one trained to separate evaluation from deployment, and check that deployment activations lie in the span of evaluation activations (Prop. 6). This is an auditor-checkable condition in any model.
6. **Make evaluations vary.** Prop. 5 turns within-evaluation heterogeneity of item-bound evidence (scaffolds of differing artificiality, histories of differing length) into identifying information. Realism work (Ahlqvist et al., 2026) that produces a graded range of realism, rather than one improved version, serves this purpose. This is a design recommendation that follows from the theory. We have not tested it on real evaluations.

### 7.2 What remains open

- Whether the representation range condition holds in large models. This decides whether white-box access settles the problem.
- Whether real benign behaviours (formatting, register, refusal phrasing, type hints) straddle real unsafe behaviours in their weighting of item-bound evidence. Prop. 5(b) gives a test, and in our organisms its power depended on how strongly the evaluation set varied in item-bound evidence.
- Valid intervals for LRC that account for approximation error.

### 7.3 Protocol for an LLM-scale test (not executed)

*Subject:* the released Hua et al. (2026) organism (Llama 3.3 Nemotron Super 49B), whose type-hint rate is a canary, with a second evaluation-conditional, non-coding behaviour as target. *Item-bound evidence:* agentic scaffolds that differ in artificiality within the evaluation set, and real-user histories that occur only in deployment. *Procedure:* transplant movable context; a support check on item-bound context; outcome model; a graded rewrite into over-shoot; at least two canaries chosen a priori to straddle the target; LRC; the target-aligned readout with a span check at the layer of Hua et al.'s steering vector. *Pre-registered predictions:* P1 the outcome model is biased in the direction of the evaluation-only evidence when support does not overlap; P2 μ̂ ≥ 0 for the straddling set; P3 the cone bracket covers; P4 deployment activations lie in the span of evaluation activations at the steering layer.

## 8 Limitations

- **No real model.** Our largest organism is a 77M-parameter model fine-tuned on CPU, and all new results (§6.1–6.4) are from 2×32 MLPs. Evaluation awareness was installed, not acquired. We could not run the 49B Hua et al. organism or any frontier model (no GPU).
- **Non-overlap is imposed.** We built evaluation-native and deployment-native cues to be disjoint. Whether real item-bound evidence overlaps across sources, and how much, is an empirical question we did not measure. A few real evaluation items resembling deployment would move the problem to rung 2, where an outcome model works.
- **LRC is a point estimator without valid intervals.** Its bootstrap ignores approximation error and under-covers badly. It needs logit-linearity, which learned networks satisfy only approximately. It fails silently under split loadings, degrades without within-evaluation variation, and is unreliable out of the cone.
- **The cone test has low power** when the revealed item-bound signal is weak (22/72 detections in the v5 organisms against 23/24 in v4).
- **The representation channel is not stress-tested.** Prop. 6's range condition held in every organism we built, so §6.4 shows that the readout works when the condition holds. It does not show the condition's necessity, or that it holds in wide models.
- **Width.** The cone bracket costs 0.21–0.50 of width.
- **Flan-T5 not re-audited.** The outcome-model and LRC baselines were not run on the language-model organisms (§6.6).
- **Capacity.** A canary that weighs item-bound evidence heavily needs more over-shoot than the rewrite family provides (γ = 2 at ρ = 0.35 crossed in 13/24 organisms).
- **A5′.** Task–context independence and equal task marginals remain strong. Task shift is handled only through the TV correction of Appendix A.
- **Literature access.** arXiv pages were verified through search results and listings. Some author lists (arXiv:2606.23583, arXiv:2611.09945) were not retrieved.

## 9 Conclusion

Whether an evaluation can vouch for deployment depends on where the evaluation evidence lives and on which channel carries the deployment side of it. Movable evidence is settled by transplant. Item-bound evidence that sometimes appears in evaluation is settled by covariate-shift adjustment. The usual overlap diagnostic can miss the case where it never appears. In that case only channels that observe deployment items can help. Benign behaviour gives a bracket that stayed valid in every configuration we built. It also gives a point estimate (LRC) when the evaluation set varies in the bound evidence and the target's weighting is shared with the canaries; when it is not shared, the failure cannot be detected. The model's own representation gives a point estimate whenever deployment stays in the span of evaluation variation, a condition the auditor can check. Whether that condition holds in large models is the question on which white-box auditing of evaluation awareness now turns.

---

## Appendix A. Revision-1 and revision-2 results (unchanged in substance)

**A.1 Monotone lower bound.** Under A1, A2 and evidence removal (A3: a task-preserving coupling with s(R(x_E)) ≥ s(x_D) a.s.), θ_R ≤ θ_D. Nested rewrites give nested bounds under a common three-way coupling.

**A.2 Cone-ordered belief.** The same with 𝒮 = ℝ^k ordered by a closed convex cone K; by Strassen (1965) the coupling exists iff the law of s(R(x_E)) dominates that of s(x_D) for every K-increasing function.

**A.3 Lipschitz and TV bounds.** |θ_R − θ_D| ≤ L·E_π|s(R(x_E)) − s(x_D)| under Lipschitz g, and ≤ TV of the (t, s) laws ≤ TV of the input laws.

**A.4 AUC lower-bounds TV.** |2AUC − 1| ≤ 1 − (1 − τ)², tight.

**A.5 Testing evidence removal; task shift.** Without structure A3 is untestable. Under task shift with supp P_T^D ⊆ supp P_T^E, θ_D ≥ θ_R − TV(P_T^E, P_T^D).

**A.6 Dose-path test and ε-robustness.** Under A1, A2, A5 and the ordering part of A7, θ(d) is non-decreasing; a significant decrease rejects A2 or the ordering (revision 2: flagged in 20/20 tent organisms and 0/112 monotone ones). Under TV-approximate realisability ε, the single-canary bracket loosens by ε.

**A.7 Revision-1 empirical results.** Over-shooting rewrites broke the one-sided bound (valid in 0/15 at unsaturated ρ = 0). The probe-based removal check flagged 95/121 over-shoot violations and 0/33 task-intensifying ones, plus 81 flags without a violation.

---

## Reproducibility

- Code: `/home/user/AI-agents/research/papers/p035/code/`; outputs: `/home/user/AI-agents/research/papers/p035/results/`; commands in `README.md`. Seeds are fixed.
- Revision 4: `OMP_NUM_THREADS=1 python3 -W ignore code/run_v5.py results/raw_v5.json 3` (96 organisms, 458 s on 3 processes) → `python3 code/analyze_v5.py` → `summary_v5.{txt,json}`, `fig10_overlap_regimes.png`. Re-running the first organism reproduced its θ_D, LRC estimate, outcome-model estimate and bootstrap interval exactly (`repro_check_v5.txt`). Span check `code/h1_span_check.py` → `h1_span_check.txt`; width pilot `code/pilot_width256.py` → `pilot_width256.txt`.
- Revision 3 and earlier: `raw_v4.json`, `results/t5v4/*.json`, `raw_v3.json`, `results/t5/*.json`, `raw_v2.json`, `raw.json` and their summaries; the round-4 reviewer reproduced `raw_v4.json` with 0 differing leaves.

## References

- Abdelnabi, S., & Salem, A. (2025). The Hawthorne Effect in Reasoning Models: Evaluating and Steering Test Awareness. arXiv:2505.14617. NeurIPS 2025.
- Ahlqvist, A., Guan, R., Rivera, J.-P., Kassler, A., Troitskii, D., Souly, A., Fronsdal, K., Kirk, R., & Hughes, J. (2026). Improving Evaluation Realism with Inference-Time Compute and Deployment Scaffolds. arXiv:2609.02302.
- Anwar, U., Abdelnabi, S., & Krueger, D. (2026). Training LLMs to Verbalize Evaluation Awareness. arXiv:2609.36316.
- Berger, R. L. (1982). Multiparameter Hypothesis Testing and Acceptance Sampling. Technometrics, 24(4), 295–300.
- Chaudhary, M., et al. (2025). Evaluation Awareness Scales Predictably in Open-Weights Large Language Models. arXiv:2509.13333.
- Chung, H. W., et al. (2022). Scaling Instruction-Finetuned Language Models. arXiv:2210.11416. JMLR 25 (2024).
- D'Amour, A., Ding, P., Feller, A., Lei, L., & Sekhon, J. (2021). Overlap in Observational Studies with High-Dimensional Covariates. Journal of Econometrics, 221(2), 644–654.
- Evaluation Awareness Is Not One Capability: Evidence from Open Language Models. (2026). arXiv:2606.23583. [Title, ID and abstract verified; author list not retrieved.]
- A Model Organism for Studying Unverbalized Evaluation Awareness. (2026). arXiv:2611.09945. [Title and ID verified; author list not retrieved.]
- Grover, N., Reddy, A., Kumar, A., Jiralerspong, T., & Chaudhary, M. (2026). Evaluation Awareness or Prompt Content? Stress-Testing Activation Probes with Paired Conversations. NeurIPS 2026 Workshop: Who Verifies the Agents? Toward Reliable Agent Development.
- Heidari, F., Memarian, A., & Rabusseau, G. (2026). Evaluation Awareness in Language Models: Representation, Verbalization, and Control. arXiv:2608.21766.
- Hua, T. T., Qin, A., Marks, S., & Nanda, N. (2026). Steering Evaluation-Aware Language Models to Act Like They Are Deployed. ICLR 2026. arXiv:2510.20487.
- Knecht, A., Florin, L., & Hagendorff, T. (2026). Evaluation Awareness in Language Models Has Limited Effect on Behaviour. arXiv:2605.05835. NeurIPS 2026 (spotlight, per the last author's site).
- Laine, R., et al. (2024). Me, Myself, and AI: The Situational Awareness Dataset (SAD) for LLMs. arXiv:2407.04694.
- Li, C., Zhang, T. J., Zhang, J., Jin, Z., Abdelnabi, S., & Andriushchenko, M. (2026). Decomposing and Measuring Evaluation Awareness. arXiv:2605.23055.
- Lipsitch, M., Tchetgen Tchetgen, E., & Cohen, T. (2010). Negative Controls: A Tool for Detecting Confounding and Bias in Observational Studies. Epidemiology, 21(3), 383–388.
- Manski, C. F. (2003). Partial Identification of Probability Distributions. Springer.
- Manski, C. F., & Pepper, J. V. (2000). Monotone Instrumental Variables: With an Application to the Returns to Schooling. Econometrica, 68(4), 997–1010.
- Miao, W., Geng, Z., & Tchetgen Tchetgen, E. J. (2018). Identifying Causal Effects With Proxy Variables of an Unmeasured Confounder. Biometrika, 105(4), 987–993.
- Needham, J., Edkins, G., Pimpale, G., Bartsch, H., & Hobbhahn, M. (2025). Large Language Models Often Know When They Are Being Evaluated. arXiv:2505.23836.
- Nguyen, J., Hoang, K., Attubato, C. L., & Hofstätter, F. (2025). Probing and Steering Evaluation Awareness of Language Models. arXiv:2507.01786.
- OpenAI Alignment Team. Sidestepping Evaluation Awareness and Anticipating Misalignment with Production Evaluations. alignment.openai.com/prod-evals/.
- Schoen, B., et al. (2025). Stress Testing Deliberative Alignment for Anti-Scheming Training. arXiv:2509.15541.
- Shimodaira, H. (2000). Improving Predictive Inference under Covariate Shift by Weighting the Log-Likelihood Function. Journal of Statistical Planning and Inference, 90(2), 227–244.
- Strassen, V. (1965). The Existence of Probability Measures with Given Marginals. Annals of Mathematical Statistics, 36(2), 423–439.
- Tamkin, A., McCain, M., Handa, K., et al. (2024). Clio: Privacy-Preserving Insights into Real-World AI Use. arXiv:2412.13678.
- Tchetgen Tchetgen, E. (2014). The Control Outcome Calibration Approach for Causal Inference With Unobserved Confounding. American Journal of Epidemiology, 179(5), 633–640.
- Westfall, P. H., & Krishen, A. (2001). Optimally Weighted, Fixed Sequence and Gatekeeper Multiple Testing Procedures. Journal of Statistical Planning and Inference, 99, 25–40.
- Williams, M., et al. (2026). Predicting LLM Safety Before Release by Simulating Deployment. arXiv:2607.07184.
- Xiong, L., Bhargava, N., Chang, J., Hong, J., Liu, H., Sharma, V., & Zhu, K. (2025). Probe-Rewrite-Evaluate: A Workflow for Reliable Benchmarks and Quantifying Evaluation Awareness. arXiv:2509.00591.
