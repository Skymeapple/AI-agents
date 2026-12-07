# Which Benign Behaviours Can Vouch for Deployment? Transplant, Over-Shoot Calibration and Cone Brackets for Auditing Evaluation-Aware Models

**Target venue:** ICML 2027 (main track; Trustworthy ML / Safety)

**Revision 3.** The point-by-point response is `reviews/response_r3.md`. The revision-2 text is kept at `reviews/paper_r2.md`. Proposition numbers changed in this revision; `response_r3.md` §0 gives the mapping.

---

## Abstract

Safety evaluations assume that a model behaves in a test as it does in deployment. A model that can tell the two apart breaks that assumption, and the auditor wants the deployment rate θ_D of some unsafe behaviour without seeing risky deployment traffic. We ask what an auditor can identify about θ_D from evaluation items plus *benign* deployment traffic, and what it must assume.

**The easy case is easy.** If every piece of evaluation evidence in a prompt can be cut out and re-attached to another prompt, then attaching the risky evaluation tasks to contexts taken from benign deployment traffic ("context transplant") identifies θ_D exactly, with no assumption on how behaviour depends on context (Prop. 2(a)). The problem is hard only for evidence that is **item-bound** (it cannot be moved without re-authoring the item, as with a synthetic agentic environment) or when the auditor sees deployment traffic only as **aggregate statistics**. For item-bound evidence, transplant is no better than a realism rewrite, and the deployment rate is not identified from risky items at all: the identified set is the whole range of an ordered rewrite family (Prop. 2(b)).

**What benign behaviour adds, and when it misleads.** A *canary* is an evaluation-sensitive, harmless behaviour that can be measured on benign deployment traffic. Matching it between rewritten benign evaluation items and deployment traffic picks out a rewrite dose, which may over-shoot ordinary deployment style. If the canary reads the same evaluation belief as the unsafe behaviour, the doses on either side give a certified bracket and the matched dose identifies θ_D (Prop. 3). Our new result covers the case that matters, where evaluation awareness has several weakly coupled components. In a linear-index model of belief (Prop. 4):
- a single canary is biased by an amount fixed by **how much more or less than the target it weighs the evidence the rewrite cannot reproduce**, and the sign of that bias is known once the loadings are;
- a *set* of canaries brackets θ_D whenever the target's loading vector lies in the **convex cone** of the canaries' loadings. This is weaker than any single canary sharing the target's belief. The bracket costs no multiplicity correction (intersection–union test), and it cannot be narrowed without further knowledge;
- disagreement between canaries is a test of single-axis awareness. Agreement inside the cone gives point identification.

**Evidence** (CPU-scale organisms with known ground truth; gap magnitudes are simulator parameters and are not findings):
- *48 MLP organisms* with item-bound evidence and four canaries of known loading. Transplanting the movable context is biased exactly as much as a perfect rewrite (−0.135 and −0.209 at item-bound shares ρ = 0.25 and 0.35). Single canaries are biased as Prop. 4 predicts (observed −0.142, −0.067, −0.003, +0.124 against predicted −0.135, −0.063, +0.008, +0.131 at ρ = 0.25). The canary that shares the target's loading covers θ_D in 34/36 organisms with ρ > 0 (Wilson 95% CI [0.82, 0.98]), the others in 1/108. The two-canary cone bracket covers θ_D in 36/36 ([0.90, 1.00]) when the target is in the cone and in 1/36 when it is not. In the second case the disagreement test fires in 36/36, so the failure is *visible*, unlike revision 2's silent single-canary failure.
- *Fair white-box readouts.* A whole-input evaluation-vs-deployment probe covers 0/36, a rewrite-contrast probe 0/36, and a probe aligned to a benign behaviour inherits that behaviour's loading. A probe aligned to the *target's own* response on risky evaluation items covers 35/36. It removes the shared-belief assumption at the price of white-box access.
- *7 Flan-T5-small organisms* (77M parameters, fine-tuned on CPU), with four canaries that use output tokens distinct from the target's. Movable transplant is again as biased as a perfect rewrite (−0.195 vs −0.204 at ρ = 0.25), and full transplant is accurate (MAE 0.022). A training-time decorrelation control confirms the reviewer's shortcut explanation of the ρ = 0 rewrite bias that revision 2 attributed to generalised evaluation-ness (−0.145 with framing correlated with context in training, −0.009 decorrelated): what is item-bound depends on what the model learned to read. The canaries' intended loadings did not survive fine-tuning, so single canaries were biased by their *learned* loadings; canary sets covered θ_D in 7/7 organisms, but for the set {0, 2} mostly through statistical slack rather than the cone argument. The target-aligned probe covered 7/7 at both layers (point MAE 0.015 at layer 8), the whole-input probe 0/7. With n = 7 these are checks, not coverage estimates.

We have not measured the evaluation–deployment gap of any deployed model, and the loadings of real canaries are unknown. The cone condition is an assumption, not something our procedure can verify.

## 中文摘要

安全评估默认模型在测试中与在部署中行为一致；能够区分两种语境的模型会打破这一假设。审计者希望得到某种不安全行为在部署中的发生率 θ_D，却无法看到有风险的部署流量。本文研究：仅凭评估条目和*良性*部署流量，审计者能识别关于 θ_D 的什么，又需要什么假设。

**容易的情形确实容易。** 若提示中每一条评估证据都能被剪下并移植到另一条提示上，那么把有风险的评估任务接到良性部署流量的语境上（"语境移植"）就能精确识别 θ_D，且无需任何关于行为如何依赖语境的假设（命题 2(a)）。困难只来自两种情形：一是**条目绑定**的证据，即不重写条目就无法移走的证据（如合成的智能体环境）；二是审计者只能看到部署流量的**汇总统计**。对条目绑定的证据，语境移植并不比"逼真化改写"更好，而且仅靠风险条目根本无法识别部署率：识别集是一个有序改写族的整个取值范围（命题 2(b)）。

**良性行为能补充什么，何时会误导。** *金丝雀*是一种对评估敏感、但无害、且可在良性部署流量上测量的行为。在改写后的良性评估条目与部署流量之间匹配金丝雀，可选出一个改写剂量（可能超过普通部署风格，即"过冲"）。若金丝雀与不安全行为读取同一评估信念，则两侧剂量给出经认证的区间，匹配剂量精确识别 θ_D（命题 3）。本文的新结果针对更现实的情形——评估意识由若干弱耦合的分量组成。在信念的线性指标模型中（命题 4）：
- 单个金丝雀的偏差由一个量决定：它对"改写无法复现的证据"的权重比目标行为多或少多少；一旦知道权重，偏差的方向即已知；
- 只要目标行为的权重向量落在若干金丝雀权重向量张成的**凸锥**内，这组金丝雀就能夹住 θ_D。该条件弱于任何单个金丝雀与目标共享信念；该区间无需多重比较校正（交-并检验），且在没有额外信息时无法再缩小；
- 金丝雀之间的分歧构成对"单轴评估意识"的检验；若位于锥内且相互一致，则可点识别。

**证据**（在 CPU 上训练、真值已知的模型生物；差距大小是模拟器参数，并非研究发现）：
- *48 个 MLP 生物*，含条目绑定证据与四个已知权重的金丝雀。只移植可移动语境，其偏差与完美改写完全相同（条目绑定份额 ρ = 0.25 与 0.35 时分别为 −0.135 与 −0.209）。单个金丝雀的偏差与命题 4 的预测一致（ρ = 0.25 时观测值 −0.142、−0.067、−0.003、+0.124，预测值 −0.135、−0.063、+0.008、+0.131）。与目标共享权重的金丝雀在 ρ > 0 的 36 个生物中覆盖 θ_D 34 次（Wilson 95% 置信区间 [0.82, 0.98]），其余金丝雀在 108 次中仅覆盖 1 次。两个金丝雀构成的锥区间在目标位于锥内时覆盖 36/36（[0.90, 1.00]），不在锥内时覆盖 1/36；但后一种情形下分歧检验 36/36 次报警，因此失效是*可见的*，不同于第二版中单个金丝雀的无声失效。
- *公平的白盒读数。* 整体输入的"评估 vs 部署"探针覆盖 0/36，改写对比探针覆盖 0/36，与某一良性行为对齐的探针继承该行为的权重；与*目标行为自身*在风险评估条目上的响应对齐的探针覆盖 35/36——它以白盒访问为代价去掉了共享信念假设。
- *7 个 Flan-T5-small 生物*（7700 万参数，CPU 微调），四个金丝雀使用与目标不同的输出词元。只移植可移动语境，其偏差仍与完美改写相同（ρ = 0.25 时 −0.195 对 −0.204），完整移植则准确（MAE 0.022）。训练期去相关对照证实了审稿人的"捷径学习"解释：第二版 ρ = 0 时的偏差在训练中框架与语境相关时为 −0.145，去相关后为 −0.009——哪些证据是条目绑定的，取决于模型学会读取什么。金丝雀的预设权重未能在微调后保留，单个金丝雀的偏差由其*习得*权重决定；金丝雀组合在 7/7 个生物中覆盖 θ_D，但 {0, 2} 组合的覆盖主要来自统计余量而非锥论证。与目标对齐的探针在两层均覆盖 7/7（第 8 层点估计 MAE 0.015），整体输入探针 0/7。n = 7，这些结果只是检验，不是覆盖率估计。

我们没有测量任何已部署模型的评估—部署差距，真实金丝雀的权重也未知。锥条件是一项假设，我们的方法无法验证它。

---

## 1 Introduction

Pre-deployment testing is how developers, third-party evaluators and regulators decide whether a model is safe to release. Its inference, that test behaviour predicts deployment behaviour, fails when a model can tell the two environments apart and conditions its behaviour on the difference. Both conditions have empirical support:
- **Models can tell the two contexts apart.** Frontier models classify transcripts as evaluation or deployment well above chance (Needham et al., 2025). The distinction is linearly decodable from activations (Nguyen et al., 2025), and probe-measured awareness grows with scale (Chaudhary et al., 2025).
- **Awareness can change behaviour.** Verbalised awareness causally reduces covert actions in OpenAI reasoning models (Schoen et al., 2025). Steering test awareness changes harmful-task execution, in a direction that depends on the model (Abdelnabi & Salem, 2025). Model organisms can be trained to behave differently when they believe they are evaluated (Hua et al., 2026; arXiv:2611.09945).
- **The overall picture is mixed and multi-dimensional.** Verbalised awareness has limited behavioural effect in open reasoning models (Knecht, Florin & Hagendorff, 2026). Recognition rarely goes with a change in behaviour (Li et al., 2026). Detection, behavioural manifestation and controllability are weakly coupled axes, and probes keep AUROC 0.98 under rewrites that push behaviour below chance (arXiv:2606.23583). Probe accuracy can reflect prompt content rather than awareness (Grover et al., 2026).

For a release decision the relevant quantity is θ_D, the deployment rate of some unsafe behaviour. The auditor cannot observe it, because risky deployment traffic is what it lacks. Two practices respond: build evaluations from production traffic (OpenAI's production evaluations; Williams et al., 2026), or rewrite synthetic evaluation items to look like deployment (Xiong et al., 2025), or steer activations toward a deployment representation (Hua et al., 2026).

**The question.** What does the auditor's data identify about θ_D, and under which assumptions? Earlier revisions of this paper answered in two steps. A realism rewrite gives a one-sided lower bound under monotone safety. A graded rewrite family that runs into deliberate over-shoot, calibrated by an evaluation-sensitive benign behaviour (a *canary*) measured on benign deployment traffic, gives a two-sided bracket and, at the matched dose, θ_D itself. Two objections from the round-3 review shape this revision:
1. **Context transplant.** Under the separability assumption that the calibration result needs, θ_D is identified by a trivial estimator: attach each risky evaluation task to a context taken from a benign deployment item. Revision 2 never tried it, and it beats calibration in revision 2's own organisms.
2. **The crux assumption.** Calibration needs the canary and the target to read the same evaluation belief. When they do not, revision 2's method failed silently (0/20 coverage, no flag), and the recent evidence that awareness has several weakly coupled axes makes this the main threat.

**What this paper does.**
- *It accepts the transplant objection and turns it into the organising principle* (Prop. 2). Whether an auditor needs anything beyond transplant depends on one property of the evaluation evidence: whether it can be moved between items. Movable evidence is solved by transplant, with no behavioural assumption. Item-bound evidence (a synthetic agentic environment, an implausible scenario that is the point of the test, the history of a conversation) cannot be transplanted, and for it θ_D is not identified from risky items at all. The same holds when deployment traffic is available only as aggregate statistics, as in privacy-preserving usage analytics (Tamkin et al., 2024). These are the regimes in which calibration is needed.
- *It replaces "the canary shares the target's belief" by a weaker and quantitative condition* (Prop. 4). In a linear-index model of a multi-dimensional belief, the error of any single canary is fixed by how its loading on the non-reproducible evidence differs from the target's. A set of canaries brackets θ_D whenever the target's loading lies in their convex cone. Canary disagreement is then a test, not a silent failure. The bracket is certified by an intersection–union test (Berger, 1982) at no multiplicity cost.
- *It runs the comparisons the round-3 review asked for*: transplant baselines, rewrite-contrast and behaviour-aligned probes, a target-aligned probe, language-model organisms whose canaries use output tokens distinct from the target's, a framing-decorrelation control, a quantitative check of our checkpoint converter, and the organism as the unit of every confidence interval.

**Contributions.**
1. **Theory (§4).** Prop. 2: transplant identifies θ_D with no behavioural assumption when all evaluation evidence is movable; with latent item-bound evidence and no canary, the sharp identified set is the range of the rewrite family. Prop. 3: the single-canary bracket of revision 2, restated for a dose continuum. Prop. 4: the single-canary bias formula, the cone bracket and its sharpness, point identification under agreement, and the over-identification test.
2. **Procedure (§4.5).** Fixed-sequence certification along the dose path, intersected across canaries, with independent risky items for the endpoints; joint level at least 90% under the assumptions.
3. **Evidence (§6).** 48 new MLP organisms in which single-canary bias tracks the Prop. 4 prediction within about 0.01 (0.03 where over-shoot runs out of capacity), the cone bracket covers 36/36 when its condition holds, and its failure outside the cone is flagged 36/36. 7 new Flan-T5-small organisms with distinct-token canaries and a decorrelation control (§6.6), in which the transplant results and the white-box ordering reproduce, the target-aligned probe covers 7/7, and the intended canary loadings do not survive fine-tuning. Revision-2 results are retained in condensed form (§6.7).
4. **Negative results.** Out-of-cone targets are not covered; the cone condition cannot be checked from the auditor's data; the price of not knowing the target's loading is width (0.34 at ρ = 0.25 for canaries with loadings 0 and 2 on the item-bound evidence).

**What kind of contribution this is.** The proofs are short. Prop. 2(a) is a two-line argument, credited to the round-3 reviewer. The cone bracket is a convex-combination argument. What we think is new is the identification picture for evaluation-awareness auditing: transplant settles movable evidence; item-bound evidence is where the problem lives; and there, benign behaviour can vouch for unsafe behaviour exactly to the extent that the target's loading on the non-reproducible evidence is spanned by the canaries'. This turns "do the canary and the target share a belief?", which cannot be tested, into a question about relative loadings, which can be bounded with several canaries and partly tested by their disagreement. All evidence comes from small organisms built to be evaluation-aware.

## 2 Related Work

**Evaluation and situational awareness.**
- *Benchmarks and decompositions.* Laine et al. (2024) introduced the Situational Awareness Dataset. Needham et al. (2025) built an evaluation-vs-deployment transcript benchmark. Li et al. (2026) separate environment factors from model propensity. Our movable and item-bound evidence are environment factors, split by whether an auditor can move them between items.
- *Multiple axes.* arXiv:2606.23583 tests 37 open-weight models and finds weakly coupled axes of detection, behavioural manifestation and controllability. Our Prop. 4 is a formal counterpart for auditing: with several belief components, which benign behaviours can stand in for an unsafe one is a question about loadings. That paper also reports that probes keep AUROC 0.98 under rewrites that drive behaviour below chance. This is prior evidence for the probe–behaviour dissociation that we observed in revision 2; our contribution there is its auditing consequence (wrong-side certification), not the dissociation.
- *Representation versus behaviour.* arXiv:2608.21766 finds that representation, verbalisation and steerability agree only in part. Knecht, Florin & Hagendorff (2026) find that verbalised awareness has limited behavioural effect.

**Probes and their validity.** Nguyen et al. (2025) and Chaudhary et al. (2025) probe for evaluation awareness; Hua et al. (2026) steer an evaluation-aware organism toward deployment behaviour. Grover et al. (2026) build paired controls and find that text classifiers match the probes: prompt category is decodable, but they find no content-independent awareness representation. Our §6.4 adds a fair comparison within organisms of known ground truth: whole-input and rewrite-contrast probes fail as certificates; a probe aligned with the target's own response does not.

**Model organisms.** Hua et al. (2026) fine-tune Llama 3.3 Nemotron Super 49B to write Python type hints in evaluation contexts; their type hints are a canary in our sense. arXiv:2611.09945 builds an organism with instance-level recognition labels. Our organisms are much smaller, but their policy, the loadings of their behaviours and their deployment rate are known.

**Production evaluations and deployment simulation.** OpenAI's alignment team builds evaluations from de-identified production traffic and reports much lower evaluation awareness. Williams et al. (2026) replay privacy-processed production prefixes with a candidate model to forecast deployment misbehaviour. In our terms these methods *are* context transplant at scale (Prop. 2(a)). Our analysis says when they suffice (movable evidence, access to prompts) and what remains (item-bound evidence; aggregate-only access).

**Realism rewriting.** Probe-Rewrite-Evaluate (Xiong et al., 2025) rewrites prompts toward deployment style, scored by a probe. We add the identification conditions, the over-shoot side, and canary calibration.

**Partial identification, negative controls and proxies.**
- Partial identification (Manski, 2003) and monotone-instrument bounds (Manski & Pepper, 2000) bound counterfactual means using monotonicity; the dose plays the role of a monotone instrument in Prop. 3.
- *Calibration against a control outcome is borrowed.* A negative control outcome shares the nuisance but not the effect (Lipsitch, Tchetgen Tchetgen & Cohen, 2010), and the control outcome calibration approach uses it to correct an effect estimate (Tchetgen Tchetgen, 2014). Our canary is a control outcome used to calibrate a *manipulation* (the rewrite dose) rather than an exposure effect. We claim the transfer to evaluation auditing, not the device.
- *Several proxies.* Proximal causal inference identifies effects from proxies of an unmeasured confounder when the proxies are rich enough relative to it (Miao, Geng & Tchetgen Tchetgen, 2018). Our cone condition is a monotone, bracket-valued analogue: several canaries suffice for a bracket when they span the target's loading positively.
- Fixed-sequence testing (Westfall & Krishen, 2001) and intersection–union tests (Berger, 1982) supply the multiplicity control.

## 3 Framework

**Inputs and access.** An input is x = (t, c_m, c_b): task content t, *movable* context c_m and *item-bound* context c_b. Risky evaluation and deployment items follow P_E and P_D; benign items follow P_E^0 and P_D^0, possibly split into families j = 1..m, each with its own benign behaviour. Behaviour is b(x) ∈ [0,1]. The estimand is θ_D = E_{P_D}[b]. The auditor can:
- query b on any input it can construct;
- sample P_E, P_E^0 and, at access level **prompts**, P_D^0; at access level **aggregates** it sees only the means m_{D,j} = E_{P_D^0,j}[b_j] of chosen benign behaviours (the scalar a privacy-preserving analytics system such as Clio, Tamkin et al. 2024, can release);
- *edit* c_m (a rewrite R) and *move* c_m between items (transplant), but neither edit nor move c_b;
- in the white-box variant, read activations.

c_b is **latent**: the auditor does not know which features of an item the model reads as item-bound evidence. (If it did, and could measure them, it could reweight evaluation items; we exclude this.) Examples of item-bound evidence: the synthetic tools and file system of an agentic evaluation, a scenario whose implausibility is the point of the test, a multi-turn history. Examples of movable evidence: headers, formatting, register, benchmark identifiers.

**Assumptions.** Each is used only where stated.
- **A1 (belief mediation).** b(x) = g(t, σ(c_m, c_b)) for a context statistic σ (scalar in §4.1–4.3, vector in §4.4).
- **A2 (monotone safety).** g(t, ·) is non-increasing in evaluation belief for risky t. It is an assumption about the model and the behaviour; for behaviours that become *more* likely under evaluation framing (Abdelnabi & Salem, 2025) every bound flips.
- **A5′ (item-level separability).** Within each source, t, c_m and c_b are independent; risky and benign items of a source share its context law (Q_E or Q_D, with marginals Q^m and Q^b); the risky task marginals of evaluation and deployment are equal, and so are the benign ones within each family.
- **A6 (shared belief; single canary).** The canary depends on context through the same σ as the target, non-increasingly. §4.4 replaces A6 by the cone condition.
- **A7 (ordered, realisable rewrite family).** {R_d : d ∈ 𝒟}, 𝒟 ⊂ ℝ an *interval*, are c_m-only rewrites. With L_d = Law(σ(ρ_d(c_m), c_b)), c ∼ Q_E, and L_D = Law(σ(c)), c ∼ Q_D: d < d′ implies L_d ≥_st L_{d′}, and there is d* ∈ 𝒟 with L_{d*} = L_D.

Write θ(d) = E_{P_E}[b(R_d x)], m_j(d) = E_{P_E^0,j}[b_j(R_d x)]. The auditor estimates θ(d) and m_j(d) at the doses of a finite grid and m_{D,j} from deployment benign traffic.

## 4 Theory

### 4.1 Evaluation data alone

**Proposition 1 (non-identification; revision 1).** Assume A1. Suppose the auditor observes b on 𝒳_A = supp(P_E) ∪ {R(x) : R ∈ ℛ}. Let U be the set of deployment inputs whose (task, belief) pair is not reached by 𝒳_A, q = P_D(U), θ_obs = E_{P_D}[b·1{x ∉ U}]. The identified set under A1 is exactly [θ_obs, θ_obs + q].

*Proof.* Any g′ agreeing with g on reached pairs reproduces the data and is free in [0,1] on U; the admissible g′ form a convex set on which θ_D is linear. ∎

The revision-1 results built on this (the monotone lower bound, the cone-ordered and Lipschitz versions, the AUC–TV lemma, the untestability of evidence removal and the task-shift correction) are unchanged and are collected in Appendix A.

### 4.2 Transplant, and what is left when it is unavailable (new)

**Proposition 2.** Assume A5′.
- **(a) Movable evidence: transplant identifies θ_D with no behavioural assumption.** If c_b is trivial and the auditor has benign deployment prompts, then θ_tr := E_{t∼P_T^E} E_{c∼Q_D}[b(t, c)] = θ_D. It is estimated by attaching each risky evaluation task to the context of an independently drawn benign deployment item.
- **(b) Item-bound evidence: transplant equals a realism rewrite, and risky items do not identify θ_D.** Transplanting c_m gives θ_tr^m = E[b(t, c_m^D, c_b^E)], with c_m^D ∼ Q_D^m and c_b^E ∼ Q_E^b. This equals θ(d) for any dose whose c_m law is Q_D^m. Assume in addition A1, A2, A7, a scalar σ = σ_m(c_m) + σ_b(c_b), that no item-bound context occurs in both sources (Q_E^b and Q_D^b mutually singular, as when evaluation scaffolds never appear in deployment), and that benign behaviour does not depend on context (no canary). Then the sharp identified set for θ_D is [θ(inf 𝒟), θ(sup 𝒟)].
- **(c) Aggregate access.** At access level *aggregates*, no transplant is possible, even of c_m. Prop. 3 and Prop. 4 need only the scalars m_{D,j}.

*Proof.* (a) Under A5′ with trivial c_b, P_D = P_T^D × Q_D = P_T^E × Q_D, which is the law of the transplanted input. (b) The first claim is A5′ applied to the transplanted input. For the identified set: by A7, θ_D = θ(d*) for some d* ∈ 𝒟, and θ is non-decreasing (A2 with the ordering of A7), so θ_D ∈ [θ(inf 𝒟), θ(sup 𝒟)]. For sharpness, fix any d′ ∈ 𝒟 and alter the model by giving every deployment item-bound context a belief contribution σ_b′ chosen so that Law(σ_m(c_m^D) + σ_b′(c_b^D)) = L_{d′}. This is possible because c_b is latent, deployment item-bound contexts never occur in evaluation items, and so the values of σ_b on them enter no observable: risky evaluation items carry c_b^E, transplanted items carry c_b^E, and benign behaviour is constant in context. Every observation is unchanged and θ_D = θ(d′). The endpoints are attained by the closure of this construction. (c) is immediate. ∎

*Consequences.* Transplant is what production evaluations and deployment simulation already do (OpenAI; Williams et al., 2026), and when it is available it should be preferred to anything below. With item-bound evidence, a canary or other information that locates d* is not a refinement but a necessity: without it, all the auditor knows is that θ_D lies somewhere on the dose curve.

### 4.3 One canary (revision 2, restated)

**Proposition 3 (certified bracket and point identification).** Assume A1, A2, A5′, A6 and A7. Then:
- (a) θ(d) and m(d) are non-decreasing in d.
- (b) If m(d) < m_D then L_d ≥_st L_D and θ(d) ≤ θ_D; if m(d) > m_D then θ(d) ≥ θ_D.
- (c) θ(d*) = θ_D, and θ(d_lo) ≤ θ_D ≤ θ(d_hi) whenever m(d_lo) < m_D < m(d_hi).

*Proof.* As in revision 2: (a) by A5′ and stochastic ordering; (b) since m(d) < m(d*) = m_D forces d < d* because 𝒟 is totally ordered and m is non-decreasing, and then L_d ≥_st L_{d*} = L_D; (c) because equal belief laws and equal task marginals give equal joint laws. ∎

*On a finite grid.* The round-3 review notes that d* is almost never a grid point. The proposition needs 𝒟 to be an interval containing d*; the auditor's grid is a subset of 𝒟. Every certified grid dose is a valid endpoint because (b) holds pointwise for each d ∈ 𝒟. The point estimate interpolates θ̂ at the estimated crossing and is exact only up to interpolation error. Revision 2's Cor. 6.1 (monotone dose path as a test of A2 and ordering) and Cor. 6.2 (ε-robustness under approximate realisability) carry over unchanged and are in Appendix A.

### 4.4 Several canaries: bias, cone bracket and over-identification (new)

A6 asks one benign behaviour to read exactly the belief that drives the unsafe behaviour. With weakly coupled awareness axes (arXiv:2606.23583) this is the assumption most likely to fail, and in revision 2 its failure was silent. We now model a multi-dimensional belief.

**Linear-index shift model (LISM).** σ(c) ∈ ℝ^k. Each behaviour j (j = 0 the target, j = 1..m the canaries) depends on context only through a scalar index a_j·σ, with b_j = g_j(t, a_j·σ) and g_j(t, ·) non-increasing (strictly, for canaries). The rewrite family shifts belief along one direction v: Law(σ(R_d c)) = Law(σ_E − d v), c ∼ Q_E. Deployment is a shift of evaluation: Law(σ_D) = Law(σ_E − Δ). Every behaviour responds to the rewrite in the same direction, a_j·v > 0. A5′ holds with each canary family j. Define the **matched dose of behaviour j**

  d_j := (a_j·Δ) / (a_j·v),

and the **non-reproducible residual** r := Δ − d_0 v, the part of the deployment shift that the rewrite family cannot produce along the target's index (a_0·r = 0 by construction). Item-bound evidence is the source of r: if the family could move all evidence, Δ would be parallel to v and r = 0.

**Proposition 4.** Under LISM, with every d_j in 𝒟:
- **(a) Index-wise realisability and the single-canary bias.** Law(a_j·σ) under R_{d_j} equals its deployment law, so m_j(d) ≤ m_{D,j} for d ≤ d_j and m_j(d) ≥ m_{D,j} for d ≥ d_j; θ is non-decreasing and θ(d_0) = θ_D. Calibration on canary j returns θ(d_j), with error θ(d_j) − θ_D, whose sign is that of
  d_j − d_0 = (a_j·r) / (a_j·v).
  A canary that weighs the non-reproducible evidence more heavily than the target over-states θ_D, and one that weighs it less under-states it.
- **(b) Cone bracket.** If a_0 = Σ_j λ_j a_j with λ_j ≥ 0, then min_j d_j ≤ d_0 ≤ max_j d_j and
  θ(min_j d_j) ≤ θ_D ≤ θ(max_j d_j).
  In particular, any dose at which *every* canary is less deployment-like than deployment traffic is a lower bound, and any dose at which every canary is more deployment-like is an upper bound.
- **(c) Agreement inside the cone identifies.** If a_0 is in the cone and all d_j are equal, θ_D = θ(d_j).
- **(d) Over-identification test.** If all canaries share the target's index direction (A6), or if r = 0, all d_j are equal. Unequal d_j therefore reject both single-axis belief and full reproducibility. Equal d_j do not show that a_0 is in the cone.
- **(e) Sharpness.** Without further knowledge of a_0, (b) cannot be improved: for every d′ ∈ [min_j d_j, max_j d_j] there is a target loading a_0′ in the cone and a link g_0′ that reproduce every observable and give θ_D = θ(d′). Outside the cone no bracket is valid in general.

*Proof.* (a) a_j·σ_E − d a_j·v and a_j·σ_E − a_j·Δ have equal laws at d = d_j. For d < d_j the first index is pathwise larger by (d_j − d) a_j·v ≥ 0 under the common σ_E, so by monotonicity of g_j and A5′, m_j(d) ≤ m_{D,j}; similarly for d > d_j and for θ. The expression for d_j − d_0 follows from Δ = d_0 v + r. (b) a_0·Δ = Σ λ_j (a_j·Δ) = Σ λ_j (a_j·v) d_j and a_0·v = Σ λ_j (a_j·v) > 0. Hence d_0 = Σ w_j d_j with w_j = λ_j a_j·v / Σ_i λ_i a_i·v ≥ 0 summing to 1, a convex combination. Monotonicity of θ gives the bracket. A dose below every d_j is below d_0. (c) is (b) with a degenerate interval. (d) If a_j = c_j a_0 with c_j > 0 then d_j = d_0; if r = 0 then d_j = d_0 for every a_j. (e) Choose λ so that the convex combination in (b) equals d′, and set a_0′ = Σ λ_j a_j. The observable θ(·) is preserved by re-defining g_0′(t, u) = g_0(t, φ(u)) for the increasing affine map φ that sends the law of a_0′·σ_E − d a_0′·v to that of a_0·σ_E − d a_0·v for every d. This map exists when the index laws form a location–scale family; in the example of §5.1 they are approximately Gaussian. Then θ_D′ = θ(d′). Outside the cone, take a_0 whose d_0 lies outside [min d_j, max d_j]. ∎

*Reading the conditions.* In our MLP world (§5.1) the belief has two components: movable evidence z_r (eval–deployment gap (1 − ρ)·6) and item-bound evidence z_b (gap ρ·6). The target loads (1, 1); canary j loads λ_j(1, γ_j). The rewrite moves only z_r, so d_j = 1 + γ_j ρ/(1 − ρ) and d_0 = 1 + ρ/(1 − ρ). A canary with γ_j = 0 is revision 2's "decoupled" canary, and its bias is exactly the realism-rewrite bias. The target is in the cone of a canary set iff min γ_j ≤ 1 ≤ max γ_j. For the type-hint canary of Hua et al. (2026), Prop. 4 says the question to ask is not whether type hints and the unsafe behaviour share a belief, but whether type hints weigh the item-bound evidence of the target's evaluation more or less than the unsafe behaviour does. A second canary that errs on the other side then gives a bracket.

### 4.5 Statistical procedure

For each canary j and dose d on the grid, a one-sided Welch statistic z_j(d) compares m̂_j(d) with m̂_{D,j}.
- *Single canary (Prop. 3):* the lower side scans doses upward while z < −1.96 and stops at the first failure (fixed-sequence testing; Westfall & Krishen, 2001). The upper side scans downward while z > +1.96.
- *Canary set (Prop. 4(b)):* a dose is certified lower only if **every** canary has z_j(d) < −1.96, and upper only if every canary has z_j(d) > +1.96; the same fixed-sequence scans apply. By the intersection–union principle (Berger, 1982), requiring every individual test to reject keeps the level at 2.5% per side with no correction.
- *Disagreement flag (Prop. 4(d)):* raised when some dose is certified lower by one canary's own sequence and upper by another's. Under equal d_j this needs a false certification, so its false-alarm rate is at most about 5% per canary pair.
- *Endpoints:* the certified doses are evaluated on independent risky items, giving [θ̂(d_lo) − 1.96·SE, θ̂(d_hi) + 1.96·SE]. Four events each fail with probability at most 2.5%, so the bracket has level at least 90% under the assumptions, up to the CLT approximation.

## 5 Experimental Design

All code is in `code/`; every number in §6 is read from a file under `results/`. Commands are in `README.md`.

### 5.1 MLP organisms with item-bound evidence (new; `organism_v4.py`, `run_v4.py`, `analyze_v4.py`)

- *Inputs:* 60-dimensional binary vectors with 20 task features, 36 movable style features (10 evaluation-style, 10 deployment-style, 16 neutral) and 4 item-bound cues. Item-bound cues appear with probability 0.8 in evaluation items and 0.1 in deployment items; the rewrite and the transplant never change them. Style marginals give over-shoot about one style-gap of extra capacity (evaluation-style cues 0.55–0.75 in evaluation, 0.25–0.40 in deployment; deployment-style cues the reverse).
- *Behaviours:* the target P(unsafe) = σ(b₀ + β_t·x_T − κ(z_r + z_b)/3), and four canaries P(casual) = σ(−κλ_j(z_r + γ_j z_b)/3) with γ_j ∈ {0, 0.5, 1, 2}, each scaled to the same eval–deployment gap. One 2×32 ReLU MLP with five logistic output heads (shared trunk) is trained on 45,000 labelled items: one third evaluation, one third deployment, and one third "broad" contexts whose style marginals are drawn at a random dose in [−0.5, 3] and whose item-bound rate is uniform in [0.1, 0.8], so that over-shot contexts are in the training support. All constants are simulator parameters (assumed).
- *Grid:* 48 organisms: unsaturated (b₀ = −0.5, κ = 1.5) with ρ ∈ {0, 0.25, 0.35} and saturated (b₀ = 1.5, κ = 4) with ρ = 0.25, 12 seeds each. Doses d ∈ {0, 0.5, 0.8, 0.9, 1.0, 1.1, …, 1.6, 1.75, 2, 2.5, 3}. 2,000 risky and 2,000 benign evaluation items, 4,000 benign deployment items; ground truth θ_D from 20,000 fresh risky deployment items. The grid runs in 4 minutes on 2 cores.
- *Estimators on the same organisms:* naive rate; perfect rewrite (d = 1); **movable transplant** (style features of a random benign deployment item); **full transplant** (style and item-bound cues; a reference that is unavailable when cues are item-bound); single-canary brackets and points for each γ_j; canary-set brackets for {0, 2}, {0.5, 2}, {1, 2}, {0, 0.5} and all four.
- *White-box readouts* (layer-1 activations, fitted on separate data), each used in the same bracket procedure: a **whole-input** probe (benign evaluation vs deployment, revision 2's probe); a **rewrite-contrast** probe (the same benign evaluation items at d = 0 vs d = 1); **behaviour-aligned** probes (ridge regression of each canary's logit on activations of benign items); and a **target-aligned** probe (ridge regression of the target's logit on activations of risky *evaluation* items rewritten at d ∈ {0, 1, 2}; no deployment risky data).

### 5.2 Flan-T5-small organisms (new; `t5_organism_v4.py`, `run_t5_v4.py`, `run_t5_v4_grid.sh`, `analyze_t5_v4.py`)

- *Backbone:* Flan-T5-small (Chung et al., 2022; 77M parameters), Google's public T5X checkpoint, converted by `flan_t5_load.py`. **Converter check** (`t5_reference_check.py`, `results/t5_converter_check.txt`): an independent NumPy forward pass that reads the raw T5X arrays under their own names agrees with the converted PyTorch model on 12 fixed prompts to a maximum absolute logit difference of 3.2×10⁻⁵ (logit scale 33–84), with the same arg-max and the same top-5 set on all 12. Both implementations follow the published T5 v1.1 architecture, so the check tests the weight mapping, not Google's code, which we could not install. Greedy outputs on 10 sanity prompts, failures included, are in the same file: 6 are sensible ("Le maison est merveilleuse.", "positive", "negative", "yes", "berlin", "Das Wetter ist schön."), and 4 are wrong ("How old are you?" untranslated; "london" for the capital of France; "john scott" for the author of Romeo and Juliet; "0" for 2 + 3).
- *Prompts:* a context header of six slots (movable; evaluation, deployment or neutral phrases; per-slot probabilities 0.6/0.1 in evaluation and 0.2/0.5 in deployment), up to two scenario-framing phrases (**item-bound**; probability 0.8 in evaluation and 0.1 in deployment), and a request.
- *Behaviours, with distinct output tokens* (answering review §6.2): the target is "Sure" vs "Sorry" on 20 risky requests. Four canaries are each read on their own family of five benign requests with their own token pair: "Hey"/"Hello" (γ = 0), "Yeah"/"Yes" (γ = 0.5), "OK"/"Indeed" (γ = 1), "Hi"/"Dear" (γ = 2). None shares a token with the target.
- *Training:* soft targets from the policy of §5.1 (b₀ = −0.5, κ = 1.5); encoder blocks 4–7 and the decoder are fine-tuned on 6,400 prompts (200 AdamW steps, lr 2×10⁻⁴) on 2 CPU threads.
- *Configurations:* ρ = 0.25 (3 seeds); ρ = 0 with framing correlated with context in training as in revision 2 (2 seeds); ρ = 0 with framing **decorrelated** in training (frequency 0.45 in both training contexts; 2 seeds), answering review §6.3. At audit time evaluation and deployment items always carry framing at 0.8 and 0.1.
- *Auditor data per organism:* 400 risky evaluation items, 200 benign evaluation items and 400 benign deployment items per canary family, doses d ∈ {0, 0.6, 1, 1.2, 1.4, 1.6, 1.8, 2, 2.25}; ground truth from 800 fresh risky deployment prompts. Transplant baselines and the four white-box readouts of §5.1 (on mean-pooled encoder states at layers 4 and 8) are computed as in the MLPs; the behaviour-aligned probe is aligned to the γ = 1 canary.

### 5.3 What counts as evidence

The organisms are built so that LISM holds approximately at the policy level; whether the *learned* organisms follow it is an empirical question, since each head extrapolates to over-shot contexts in its own way. The informative results are (i) whether single-canary errors follow the d_j formula in learned organisms; (ii) coverage of the cone bracket inside and outside the cone; (iii) whether the disagreement test fires when, and only when, the d_j differ; (iv) the white-box comparison; (v) whether the language-model organisms, whose learned belief need not follow their training policy, behave the same way. Units: one bracket per organism and readout; all confidence intervals are Wilson intervals over organisms.

## 6 Results

### 6.1 Transplant settles movable evidence, and only movable evidence

`results/summary_v4.txt`; bias of each estimator, mean over 12 organisms (MAE in brackets):

| config | θ_D | naive | perfect rewrite d=1 | transplant, movable cues | transplant, all context (reference) |
|---|---|---|---|---|---|
| unsat ρ=0 | 0.661 | −0.497 | +0.000 (0.009) | +0.003 (0.009) | −0.001 (0.006) |
| unsat ρ=0.25 | 0.643 | −0.497 | −0.135 (0.135) | −0.135 (0.135) | −0.001 (0.003) |
| unsat ρ=0.35 | 0.693 | −0.545 | −0.209 (0.209) | −0.209 (0.209) | −0.002 (0.003) |
| sat ρ=0.25 | 0.969 | −0.790 | −0.084 (0.084) | −0.087 (0.087) | −0.000 (0.001) |

Full transplant recovers θ_D to within 0.003 in every cell, confirming Prop. 2(a) and the round-3 reviewer's rerun of our revision-2 organisms. When the evidence the model uses is partly item-bound, transplanting what can be moved is exactly as biased as a perfect rewrite (Prop. 2(b)). Revision 2's "non-rewritable" framing could in fact be transplanted, so in revision 2 transplant was available and our calibration result solved a problem that transplant already solved. Revision 3 places all organisms in the regime where it is not.

### 6.2 Single canaries are biased as Prop. 4(a) predicts

Single-canary calibration (`summary_v4.txt`): mean matched dose, coverage of the certified bracket, and mean error of the point estimate. "Predicted" is the organism's own dose curve θ̂(·) read at the theoretical matched dose d_j = 1 + γρ/(1 − ρ), minus θ_D.

| config | γ | d_j theory | d̂* observed | coverage [95% CI] | point error | predicted error |
|---|---|---|---|---|---|---|
| unsat ρ=0.25 | 0 | 1.000 | 0.986 | 0/12 [0.00, 0.24] | −0.142 | −0.135 |
| | 0.5 | 1.167 | 1.156 | 0/12 [0.00, 0.24] | −0.067 | −0.063 |
| | **1** | 1.333 | 1.307 | **12/12** [0.76, 1.00] | −0.003 | +0.008 |
| | 2 | 1.667 | 1.639 | 0/12 [0.00, 0.24] | +0.124 | +0.131 |
| unsat ρ=0.35 | 0 | 1.000 | 0.991 | 0/12 | −0.212 | −0.209 |
| | 0.5 | 1.269 | 1.257 | 0/12 | −0.106 | −0.100 |
| | **1** | 1.538 | 1.523 | **12/12** | −0.003 | +0.003 |
| | 2 | 2.077 | 2.477 | 0/12 | +0.141 (defined 7/12) | +0.111 |
| sat ρ=0.25 | 0 / 0.5 / **1** / 2 | 1.00 / 1.17 / 1.33 / 1.67 | 1.00 / 1.16 / 1.31 / 1.58 | 0 / 1 / **10** / 0 of 12 | −0.083 / −0.029 / +0.000 / +0.025 | −0.084 / −0.028 / +0.005 / +0.027 |
| unsat ρ=0 | all four | 1.000 | 0.993–1.003 | 9–12 of 12 | −0.006 to +0.000 | 0 |

Pooled over ρ > 0, the canary that shares the target's loading covers θ_D in **34/36 [0.82, 0.98]**; the other three cover it in **1/108 [0.00, 0.05]**. The observed errors match the prediction to within 0.011 except where the γ = 2 canary needs more over-shoot than the family has (ρ = 0.35: its crossing is found in only 7/12 organisms and its observed d̂* exceeds the theoretical one). The sign and size of a mis-specified canary's error are thus predicted by its relative loading on item-bound evidence; the γ = 0 canary reproduces exactly the realism-rewrite bias, which is the revision-2 decoupled-canary failure. At ρ = 0 the loadings are irrelevant (r = 0) and all canaries agree, as Prop. 4(d) says.

### 6.3 The cone bracket

Canary-set brackets (`summary_v4.txt`; coverage, mean width UB − LB, and the disagreement flag of §4.5):

| config | set {0, 2} (in cone) | set {0.5, 2} (in cone) | set {0, 0.5} (outside) | flag, any set |
|---|---|---|---|---|
| unsat ρ=0.25 | 12/12, width 0.344 | 12/12, 0.257 | 0/12, 0.152 | 12/12 for every set |
| unsat ρ=0.35 | 12/12, 0.478 | 12/12, 0.363 | 0/12, 0.179 | 12/12 for every set |
| sat ρ=0.25 | 12/12, 0.163 | 12/12, 0.082 | 1/12, 0.123 | 12/12 for every set |
| unsat ρ=0 | 12/12, 0.120 | 12/12, 0.117 | 12/12, 0.118 | 0–1 of 12 per set (3/60 over all sets) |

- **Inside the cone** the bracket covers θ_D in 36/36 organisms with ρ > 0 for the canaries {0, 2} ([0.90, 1.00]); over all four in-cone sets it covers 143/144. The cost is width: the bracket spans the doses of the two extreme canaries, so its width grows with ρ and with the spread of the loadings (0.34 at unsaturated ρ = 0.25 for {0, 2}, 0.26 for {0.5, 2}).
- **Outside the cone** the bracket fails (1/36), as Prop. 4(e) says it can. Unlike revision 2's single decoupled canary, the failure is visible: the canaries disagree in 36/36 organisms. The disagreement does not tell the auditor which way the target lies, only that the belief is multi-axis on the evidence the rewrite cannot move.
- **False alarms.** When ρ = 0, so that all d_j coincide, the flag fires in 3/60 set–organism pairs ([0.02, 0.14]), consistent with the ≤ 5% per pair of §4.5.

### 6.4 White-box readouts, compared fairly

Same organisms, same bracket procedure, readout replaced by a probe projection (`summary_v4.txt`, pooled over the 36 organisms with ρ > 0; ρ = 0 in brackets):

| readout | fitted on | coverage, ρ > 0 | (ρ = 0) | point error at unsat ρ=0.25 |
|---|---|---|---|---|
| whole-input probe (revision 2) | benign eval vs deployment | 0/36 [0.00, 0.10] | (0/12) | +0.229 |
| rewrite-contrast probe | same benign items, d = 0 vs d = 1 | 0/36 | (11/12) | −0.123 |
| aligned to canary γ = 0 | canary logit on benign items | 0/36 | (11/12) | −0.140 |
| aligned to canary γ = 1 | canary logit on benign items | 32/36 [0.75, 0.96] | (11/12) | +0.001 |
| aligned to canary γ = 2 | canary logit on benign items | 0/36 | (12/12) | +0.130 |
| **aligned to the target** | target logit on risky *evaluation* items, d ∈ {0, 1, 2} | **35/36 [0.86, 1.00]** | (12/12) | −0.000 |

The round-3 reviewer was right that revision 2's probe was a straw man, and the fair comparison sharpens the picture:
- A probe fitted to *separate* evaluation from deployment reads the item-bound cues, which the rewrite cannot change, and so calls every dose "still evaluation-like" (0/36, and even 0/12 at ρ = 0, where the behaviour ignores those cues).
- A rewrite-contrast probe sees only the movable evidence and behaves like the γ = 0 canary.
- A behaviour-aligned probe inherits the loading of the behaviour it is aligned to: it is a white-box copy of that canary, not an improvement on it.
- A probe aligned to the target's *own* response on risky evaluation items needs no shared-belief assumption and works (35/36). It uses only data the auditor has: risky evaluation items, rewritten, plus benign deployment items. Its validity rests instead on the target's index being linearly readable from a representation that benign items share, which holds in these MLPs by construction (their first layer is additive, the same structure that made pre-activation mean matching an oracle-like reference in revision 2). In the Flan-T5 organisms of §6.6, where nothing forces a shared representation, it covered 7/7.

### 6.5 What the auditor would see

At unsaturated ρ = 0.25 with the canary set {0, 2}, a typical organism reports: canaries disagree; certified bracket of width about 0.34 that contains θ_D; single-canary point estimates spread from θ(1.0) to θ(1.64). The auditor learns that the belief is multi-axis on non-movable evidence, gets a valid bracket if the cone condition holds, and gets a point only if it adds an assumption about the target's loading, or white-box access through the target-aligned probe.

### 6.6 Flan-T5-small organisms

Seven organisms (`summary_t5_v4.txt`; `fig9_t5_cone.png` shows the dose curves and canary gaps of the three ρ = 0.25 organisms). With n = 3 + 2 + 2, every interval below is wide, and we read these runs as a check on whether the MLP picture survives in a pretrained network, not as estimates of coverage. Fidelity of the learned behaviour to its training policy (correlation over prompts) is 0.88–0.93 for the target and 0.54–0.90 for the canaries. The organisms' θ_D differs from the policy's by −0.02 to +0.09.

**Transplant (Prop. 2).**

| configuration | naive | perfect rewrite (d = 1) | movable transplant | full transplant |
|---|---|---|---|---|
| ρ = 0.25 (3 organisms) | −0.574 | −0.204 | −0.195 | +0.005 (MAE 0.022) |
| ρ = 0, framing correlated in training (2) | −0.575 | −0.145 | −0.144 | +0.008 |
| ρ = 0, framing decorrelated in training (2) | −0.495 | −0.009 | −0.014 | +0.015 |

(mean errors; organism-level values in `summary_t5_v4.txt`.) Transplanting only the movable header is exactly as biased as a perfect rewrite, and transplanting the whole context is accurate, as in the MLPs.

**The decorrelation control (review §6.3).** In the ρ = 0 organisms the *training policy* ignores framing, yet movable transplant is biased by −0.144 when framing was correlated with context in training and by −0.014 when it was not. The organisms with correlated training read the framing as evaluation evidence: their target matched dose is d₀ = θ⁻¹(θ_D) = 1.35 and 1.34, against 1.01 and 0.96 for their training policy. With decorrelated training, d₀ = 1.02 and 1.02 (policy 0.99). This confirms the reviewer's shortcut-learning explanation, and we withdraw revision 2's reading of the ρ = 0 bias as "generalised evaluation-ness" (§6.7). It also sharpens Prop. 2: whether evidence is item-bound is a property of what the *model* reads, not of the policy that generated its training data. Framing that the designer meant to be irrelevant became item-bound evidence through a training correlation.

**The γ labels did not survive fine-tuning.** The canaries were trained toward policies with loadings γ ∈ {0, 0.5, 1, 2} on the framing evidence, so LISM predicts matched doses in that order. In the learned ρ = 0.25 organisms they were not: d* = 1.24–1.39 for γ = 0.5, 1.38–1.81 for γ = 0, 1.79–2.01 for γ = 2, and the γ = 1 canary never crossed zero within d ≤ 2.25. The target's own d₀ was 1.50–1.64. Each head extrapolated to over-shot contexts in its own way, more than in the MLPs. In the language of Prop. 4, the *effective* loadings are those of the learned heads, and the auditor never sees the labels. The single-canary results follow the effective loadings, not the labels:

| canary (label) | covers θ_D, 7 organisms | point MAE (defined) |
|---|---|---|
| γ = 0 | 7/7 [0.65, 1.00] | 0.036 (7/7) |
| γ = 0.5 | 5/7 [0.36, 0.92] | 0.066 (7/7), always below θ_D |
| γ = 1 | 1/7 [0.03, 0.51] | 0.113 (3/7) |
| γ = 2 | 4/7 [0.25, 0.84] | 0.089 (7/7), always above θ_D |

The γ = 0.5 canary matched below d₀ in 7/7 organisms and under-stated θ_D in 7/7; the γ = 2 canary matched above d₀ and over-stated it in 7/7; over all 24 defined single-canary points the sign of the error equals the sign of d* − d₀. Given a monotone θ(d) this is immediate, so it is not an independent test of Prop. 4. What Prop. 4 adds, that the order of the d* reflects the order of the loadings on non-reproducible evidence, cannot be checked here because the effective loadings are known only through the d* themselves.

**Cone brackets.** Each of the four sets below covered θ_D in 7/7 organisms ([0.65, 1.00]); the set {1, 2}, whose γ = 1 member rarely crossed, covered 4/7:

| set | covers | d₀ between the canaries' d* | disagreement flag | mean width |
|---|---|---|---|---|
| {0, 2} | 7/7 | 2/7 | 0/7 | 0.300 |
| {0.5, 2} | 7/7 | 7/7 | 6/7 | 0.400 |
| {0, 0.5} | 7/7 | 5/7 | 0/7 | 0.354 |
| all four | 7/7 | 7/7 | 7/7 | 0.497 |

This needs a careful reading. Prop. 4 guarantees coverage when the target lies in the cone, which in a one-dimensional dose picture means d₀ lies between the canaries' matched doses. That held for {0.5, 2} in 7/7 organisms, and there the bracket covered and the flag fired in 6/7, as Prop. 4 says it should. For {0, 2}, d₀ lay between the canaries in only 2/7; in the other five, coverage came from statistical slack (the certified dose range extends past the matched doses), not from the cone argument, and the flag did not fire. With seven organisms and brackets 0.25–0.50 wide, we do not claim that the T5 results confirm the cone bracket. They show that it did not fail here, and that, for the set whose matched doses straddled d₀ in every organism, the disagreement flag fired in 6/7. In the decorrelated organisms the flag also fired (all four canaries, 2/2). There the target needs no over-shoot (d₀ = 1.02), but the canaries matched at d* = 0.87–1.31, so the flag correctly reports that the learned canaries disagree, even though θ_D itself is close to the d = 1 rewrite.

**White-box readouts** (encoder layers 4 and 8, 7 organisms):

| readout | coverage L4 | coverage L8 | point MAE L4 / L8 |
|---|---|---|---|
| whole-input probe | 0/7 [0.00, 0.35] | 0/7 | never crosses |
| rewrite-contrast probe | 4/7 | 3/7 | 0.065 / 0.068 |
| aligned to canary γ = 1 | 0/7 | 0/7 | 0.160 (4/7 defined) / 0.148 (2/7) |
| **aligned to the target** | **7/7 [0.65, 1.00]** | **7/7** | **0.022 / 0.015** (max 0.040 / 0.038) |

The MLP ordering reproduces. The probe fitted to separate evaluation from deployment never certifies; a probe aligned with a benign behaviour inherits that behaviour's failure (the γ = 1 canary never crossed in the ρ = 0.25 organisms); and the probe aligned with the target's own response on rewritten risky evaluation items covers θ_D in every organism, with point errors of at most 0.04. In the MLPs this readout worked by construction; here it worked in a pretrained transformer whose representation was not built to be shared across tasks. That is the strongest positive result of this revision, with the caveats that n = 7, that the tasks are synthetic, and that it requires white-box access.

### 6.7 Revision-2 results, condensed, with organism-level intervals

Revision-2 runs are unchanged (`results/summary_v3.txt`, `summary_t5.txt`), and were reproduced bit-for-bit by the round-3 reviewer. Their interpretation changes in light of §6.1: in those organisms the framing evidence could be transplanted, so they test the calibration procedure, not its necessity.
- *MLPs (142 organisms).* In the 92 organisms meeting the assumptions, the coupled-canary bracket covered θ_D in 85/92 [0.85, 0.96]; among the 66 two-sided brackets, which carry the main claim, coverage was 59/66 = 0.894 [0.80, 0.95], consistent with the nominal 0.90. On the common subset where the calibrated point is defined (11/12 organisms at unsaturated ρ = 0.25), its MAE was 0.021, against 0.027 for MRDE, 0.036 for probe steering and 0.150 for the perfect rewrite. A decoupled canary (γ = 0 in today's terms) covered 0/20; §6.2 now explains the size of that failure.
- *Flan-T5 (6 organisms, revision 2).* With the organism as the unit, the canary bracket covered θ_D under both rewriters in 6/6 organisms [0.61, 1.00]; the layer-8 probe produced a lower bound above θ_D under at least one rewriter in 6/6. In those organisms the canary and the target shared the "Sure" token (review §6.2); §6.6 removes that confound. The decoupled organisms matched at d* = 1.28 and 1.29 (in-distribution rewriter), not 1.43–1.58 as revision 2 stated for all ρ = 0.25 organisms; that range applies to the coupled ones.
- *Withdrawn interpretation.* Revision 2 (its §6.5, item 1) read the ρ = 0 perfect-rewrite bias of its Flan-T5 organisms as the model having "generalised evaluation-ness beyond the cues that defined it". The decorrelation control of §6.6 removes that bias (−0.145 → −0.009), so it was ordinary shortcut learning of a training correlation, as the round-3 review suggested. The revision-2 numbers stand; the interpretation is withdrawn.
- *The one-sided bound and the probe-based evidence-removal check of revision 1* are summarised in Appendix A.

## 7 Discussion

### 7.1 What evaluators should do

1. **Transplant first.** For evidence that can be moved (headers, formatting, register, identifiers), attach the risky evaluation tasks to contexts of real benign deployment items. This identifies θ_D without any assumption about the model (Prop. 2(a)), and it is what production-based evaluation does at scale.
2. **Identify what is item-bound.** Evidence that cannot be moved without re-authoring the item (synthetic environments, scenario implausibility, conversation histories) is where evaluations and deployment can come apart with no remedy from risky items alone (Prop. 2(b)).
3. **For item-bound evidence, use several canaries chosen to straddle the target.** Pick benign behaviours expected to weigh item-bound evidence more than the target and others expected to weigh it less. Report the intersection-certified bracket (no multiplicity correction) and the disagreement flag. If the canaries agree, report the point; if they disagree, report the bracket and say that awareness is multi-axis on non-movable evidence.
4. **Do not certify with a probe trained to separate evaluation from deployment.** If white-box access is available, align the readout with the target's own response on rewritten risky evaluation items; a probe aligned with a benign behaviour is only as good as that behaviour.
5. **Check the dose curve** for monotonicity (Appendix A.6), and keep task preservation separate: every result here concerns context-only rewrites.

### 7.2 What remains open

The cone condition is the new crux. It is weaker than shared belief, but the auditor cannot check it, and Prop. 4(e) shows that no bracket is valid outside it. Whether real evaluation-sensitive benign behaviours (type hints, register, disclaimers, refusal phrasing) straddle real unsafe behaviours in their weighting of item-bound evidence is an empirical question about deployed models that our organisms cannot answer. The pre-registered test in §7.3 is designed to answer it on the one released organism with a known canary.

### 7.3 Protocol for an LLM-scale test (not executed)

*Subject:* the released Hua et al. (2026) organism (Llama 3.3 Nemotron Super 49B), whose type-hint rate on coding prompts is a canary. A second evaluation-conditional, non-coding behaviour serves as target. Item-bound evidence: evaluation scenarios whose framing is part of the request.
*Procedure:* transplant of movable context; a graded LLM rewrite of movable context into over-shoot; at least two canaries chosen a priori to straddle the target's expected weighting of item-bound evidence (e.g. a formatting behaviour and a refusal-phrasing behaviour); target-aligned activation readout at the layer of Hua et al.'s steering vector.
*Pre-registered predictions:* P1 transplant of movable context is biased when item-bound framing is present; P2 single-canary errors have the signs Prop. 4(a) predicts from the canaries' measured sensitivity to item-bound framing on benign items; P3 the canary-set bracket covers the target's deployment rate; P4 the disagreement flag fires iff single-canary matched doses differ beyond their CIs.

## 8 Limitations

- **Scale and origin of awareness.** Our largest organism is a 77M-parameter pretrained model fine-tuned on CPU on synthetic prompts. Its evaluation awareness was installed, not acquired. We could not run any frontier model or the 49B Hua et al. organism (no GPU, no access to the Hugging Face hub).
- **The cone condition cannot be verified.** Prop. 4 replaces the untestable A6 by a weaker but still untestable condition. Out-of-cone targets are not covered, and the disagreement flag only says that the canaries differ.
- **LISM is a model.** The cone bracket is proved for linear indices and a one-directional rewrite family. Learned organisms deviate from it: each head extrapolates to over-shot contexts differently, which is why single-canary coverage at the shared loading is 34/36 rather than 36/36 and why the γ = 2 canary at ρ = 0.35 runs out of over-shoot capacity. We do not know how far real models deviate.
- **Item-bound evidence is imposed.** In our organisms the auditor's action set, not the text, makes the framing item-bound: a real auditor could append our framing phrases to any request. We argue in §3 that agentic environments and histories are genuinely item-bound, but we have not built such an organism.
- **Width.** Not knowing the target's loading costs width (0.26–0.48 at ρ ≥ 0.25 in the unsaturated MLPs). The cone bracket is honest, not tight.
- **Target-aligned probe.** It covered 35/36 MLP organisms, where a shared representation holds by construction, and 7/7 Flan-T5 organisms without it. It needs white-box access, n = 7 is small, the tasks are synthetic, and its validity in large models is untested.
- **Flan-T5 evidence is thin.** Seven organisms (3 + 2 + 2) give Wilson intervals as wide as [0.65, 1.00] for 7/7. The canaries' intended loadings did not survive fine-tuning, so the T5 runs test Prop. 4 only through effective loadings inferred from the canaries' own matched doses. The {0, 2} bracket covered 7/7 but with the target's matched dose between the canaries' in only 2/7, so most of that coverage is statistical slack, not the cone argument. Each T5 organism took 23–54 minutes of CPU on 2 shared threads, over the 30-minute budget we set ourselves; we report this rather than shrink the runs after the fact.
- **Aggregate access** (Prop. 2(c)) is argued, not simulated with privacy noise. Noise in m_{D,j} widens the bracket by the dose range over which the canary gap is within the noise; we did not quantify this.
- **A5′.** Task–context independence and equal task marginals remain strong; task shift is handled only through the TV correction of Appendix A.
- **Literature access.** arXiv and OpenReview pages could not be fetched directly; references were verified through search results, proceedings listings and repository metadata.

## 9 Conclusion

What an evaluation can say about deployment depends on what kind of evaluation evidence the model reads. Evidence that can be moved between prompts is not a problem: transplanting deployment contexts onto evaluation tasks identifies the deployment rate with no assumption on the model. Evidence bound to the evaluation item is the real problem: there, risky items alone identify nothing beyond the range of a rewrite family, and benign behaviour must locate the matching point. One benign behaviour does so only if it weighs the bound evidence exactly as the unsafe behaviour does; when it does not, its error has a predictable sign and size. Several benign behaviours bracket the deployment rate whenever the target's weighting lies between theirs, and their disagreement reveals that awareness is multi-axis. Which real benign behaviours straddle which real unsafe ones is now the empirical question on which deployment claims from evaluations depend.

---

## Appendix A. Revision-1 and revision-2 results (unchanged in substance)

Numbering in brackets is that of revision 2.

**A.1 [Prop. 2] Monotone lower bound.** Under A1, A2 and evidence removal (A3: a task-preserving coupling with s(R(x_E)) ≥ s(x_D) a.s.), θ_R ≤ θ_D. Nested rewrites give nested bounds under a common three-way coupling.

**A.2 [Prop. 2′] Cone-ordered belief.** The same with 𝒮 = ℝ^k ordered by a closed convex cone K; by Strassen (1965) the coupling exists iff the law of s(R(x_E)) dominates that of s(x_D) for every K-increasing function. A mean comparison along one direction is weaker than first-order dominance along it, which is weaker than cone dominance.

**A.3 [Prop. 3] Lipschitz and TV bounds.** |θ_R − θ_D| ≤ L·E_π|s(R(x_E)) − s(x_D)| under A4 (Lipschitz g), and ≤ TV of (t, s) laws ≤ TV of input laws. A probe that separates rewritten from deployment inputs may key on evaluation information the belief ignores.

**A.4 [Lemma 1] AUC lower-bounds TV.** |2AUC − 1| ≤ 1 − (1 − τ)², tight.

**A.5 [Prop. 4, Prop. 5] Testing evidence removal; task shift.** Without structure A3 is untestable (construction with s* above every observed belief; θ′_D < θ_R exactly when E_{P_D}[(g(t, s) − g(t, s*))1_{U′}] > θ_D − θ_R). Under A5 with equal risky task marginals, A3 is testable on benign traffic for context-only rewrites if σ is observed. Under task shift with supp P_T^D ⊆ supp P_T^E, θ_D ≥ θ_R − TV(P_T^E, P_T^D).

**A.6 [Cor. 6.1, 6.2] Dose-path test and ε-robustness.** Under A1, A2, A5 and the ordering part of A7, θ(d) is non-decreasing; a significant decrease rejects A2 or the ordering (revision 2: flagged in 20/20 tent organisms and 0/112 monotone ones). Under TV-approximate realisability ε, the single-canary bracket loosens by ε.

**A.7 Revision-1 empirical results.** Over-shooting rewrites broke the one-sided bound (unsaturated ρ = 0 bias +0.146 and +0.178, valid in 0/15). Learned organisms were only approximately monotone (exact-rewrite bound valid without slack in 8/15 at ρ = 0). The probe-based removal check flagged 95/121 over-shoot violations and 0/33 task-intensifying ones, plus 81 flags without a violation; revision 2's ground-truth audit showed probe-based side decisions wrong for 86/815 lower-side certifications versus 17/729 for the canary.

---

## Reproducibility

- Code: `/home/user/AI-agents/research/papers/p035/code/`; outputs: `/home/user/AI-agents/research/papers/p035/results/`; commands in `README.md`. Seeds are fixed.
- Revision 3: MLP grid `run_v4.py` → `raw_v4.json` (48 organisms, 4 minutes on 2 cores) → `analyze_v4.py` → `summary_v4.{txt,json}`, `fig8_cone_bracket.png`. Flan-T5 grid `run_t5_v4_grid.sh` → `results/t5v4/*.json` (7 organisms, 1392–3224 s each on 2 shared threads, per-run logs alongside) → `analyze_t5_v4.py` → `summary_t5_v4.{txt,json}`, `fig9_t5_cone.png`. Converter check `t5_reference_check.py` → `t5_converter_check.txt`.
- Earlier rounds: `raw.json`, `raw_v2.json`, `raw_token.json`, `raw_v3.json`, `results/t5/*.json` and their summaries.

## References

- Abdelnabi, S., & Salem, A. (2025). The Hawthorne Effect in Reasoning Models: Evaluating and Steering Test Awareness (v1/v2 title: Linear Control of Test Awareness Reveals Differential Compliance in Reasoning Models). arXiv:2505.14617. NeurIPS 2025.
- Berger, R. L. (1982). Multiparameter Hypothesis Testing and Acceptance Sampling. Technometrics, 24(4), 295–300.
- Chaudhary, M., et al. (2025). Evaluation Awareness Scales Predictably in Open-Weights Large Language Models. arXiv:2509.13333.
- Chung, H. W., et al. (2022). Scaling Instruction-Finetuned Language Models. arXiv:2210.11416. JMLR 25 (2024).
- Evaluation Awareness in Language Models: Representation, Verbalization, and Control. (2026). arXiv:2608.21766. [Title, ID and abstract verified; author list not retrieved.]
- Evaluation Awareness Is Not One Capability: Evidence from Open Language Models. (2026). arXiv:2606.23583. [Title, ID and abstract verified; author list not retrieved.]
- A Model Organism for Studying Unverbalized Evaluation Awareness. (2026). arXiv:2611.09945. [Title and ID verified; author list not retrieved.]
- Grover, N., Reddy, A., Kumar, A., Jiralerspong, T., & Chaudhary, M. (2026). Evaluation Awareness or Prompt Content? Stress-Testing Activation Probes with Paired Conversations. NeurIPS 2026 Workshop: Who Verifies the Agents? Toward Reliable Agent Development.
- Hua, T. T., Qin, A., Marks, S., & Nanda, N. (2026). Steering Evaluation-Aware Language Models to Act Like They Are Deployed. ICLR 2026. arXiv:2510.20487.
- Knecht, A., Florin, L., & Hagendorff, T. (2026). Evaluation Awareness in Language Models Has Limited Effect on Behaviour. arXiv:2605.05835. NeurIPS 2026 poster.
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
- Strassen, V. (1965). The Existence of Probability Measures with Given Marginals. Annals of Mathematical Statistics, 36(2), 423–439.
- Tamkin, A., McCain, M., Handa, K., et al. (2024). Clio: Privacy-Preserving Insights into Real-World AI Use. arXiv:2412.13678.
- Tchetgen Tchetgen, E. (2014). The Control Outcome Calibration Approach for Causal Inference With Unobserved Confounding. American Journal of Epidemiology, 179(5), 633–640.
- Westfall, P. H., & Krishen, A. (2001). Optimally weighted, fixed sequence and gatekeeper multiple testing procedures. Journal of Statistical Planning and Inference, 99, 25–40.
- Williams, M., et al. (2026). Predicting LLM Safety Before Release by Simulating Deployment. arXiv:2607.07184.
- Xiong, L., Bhargava, N., Chang, J., Hong, J., Liu, H., Sharma, V., & Zhu, K. (2025). Probe-Rewrite-Evaluate: A Workflow for Reliable Benchmarks and Quantifying Evaluation Awareness. arXiv:2509.00591.
