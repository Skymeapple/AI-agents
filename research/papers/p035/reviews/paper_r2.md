# Over-Shoot and Calibrate: Certified Two-Sided Bounds on the Deployment Behaviour of Evaluation-Aware Models

**Target venue:** ICML 2027 (main track; Trustworthy ML / Safety)

**Revision 2.** The point-by-point response is `reviews/response_r2.md`. The revision-1 text is kept at `reviews/paper_r1.md`.

---

## Abstract

Safety evaluations assume that a model behaves in a test the way it behaves in deployment. Models that can tell the two apart break that assumption. The standard remedy is to rewrite evaluation prompts so that they look like deployment traffic. At best this gives a one-sided bound: if the rewrite leaves some evaluation evidence in place, and more evaluation belief never makes unsafe behaviour more likely, the rewritten unsafe rate is a lower bound on the deployment rate. It says nothing about how far below the truth that bound is. Prompt features the auditor cannot remove without changing the task make the gap large.

We show that the auditor can do better with two things it usually has: a *graded* family of rewrites that runs from "evaluation-like" past "deployment-like" into deliberate **over-shoot**, and **benign deployment traffic** on which an evaluation-sensitive but harmless behaviour, a *canary*, can be observed. The results are:

1. **Bracketing and point identification (Prop. 6).** Suppose the canary and the target behaviour read the same evaluation belief, and the rewrite family is ordered and can reproduce the deployment belief distribution. Then every dose at which the rewritten benign canary is *less* deployment-like than benign deployment traffic gives a lower bound on the deployment unsafe rate. Every dose at which it is *more* deployment-like gives an upper bound. The dose at which the two match recovers the deployment rate exactly. The certification uses benign data only, works with black-box access, and degrades by ε when realisability holds only up to total variation ε. Over-shooting rewrites, which break the classical bound, become the source of the upper bound.
2. **A falsification test (Cor. 6.1).** Under the same assumptions the rewritten unsafe rate is monotone along the dose path. A significant decrease rejects monotone safety (A2) or the ordering of the family.
3. **Fixes to the theory of revision 1.** These cover the evidence-removal check (Prop. 4) and task shift (Prop. 5).

We test the procedure in two kinds of organisms with known ground truth, 142 MLPs and 6 fine-tuned copies of a public pretrained instruction-tuned language model (Flan-T5-small, 77M parameters, trained on CPU). Gap magnitudes are simulator parameters and are not findings. In the MLPs, across 92 organisms that satisfy the assumptions:
- the canary-certified bracket covers the true deployment rate in 85/92 runs (Wilson 95% CI [0.85, 0.96]), with a largest miss of 0.039;
- the same procedure certified with an activation probe covers it in 43/92 runs ([0.37, 0.57]; exact McNemar p = 1.3×10⁻¹⁰);
- where over-shoot can offset the non-rewritable evidence, the calibrated dose cuts the error of a perfect rewrite from 0.150 to 0.021, the lowest error of any estimator we tried other than an oracle-like reference;
- the dose-path test flags all 20 deliberately non-monotone organisms and none of the 112 monotone ones.

In the 6 language-model organisms the perfect rewrite under-estimates the deployment rate by 0.105 even when the training policy ignores the non-rewritable framing (ρ = 0), and by 0.175–0.234 (configuration means) with a paraphrasing rewriter. The fine-tuned model reacts to evaluation framing that its training labels did not reward. The canary-certified bracket covers the truth in 12/12 organism–rewriter pairs ([0.76, 1.00]), and its point estimate has mean absolute error 0.017, against 0.170 for the perfect rewrite. Probe certification produces a "lower bound" *above* the truth in 9/12 pairs, by up to 0.136.

The method fails silently in one case, and we show it: when an MLP's canary reads a *different* belief from the target behaviour, coverage drops to 0/20 and no test we have detects it. The same decoupling, imposed through training labels on the language model, was not learned cleanly; it biased the point estimates by −0.028 but did not break coverage. Our evidence comes from small organisms built to be evaluation-aware. We have not measured the evaluation–deployment gap of any deployed model.

## 中文摘要

安全评估默认模型在测试中与部署中行为一致，而能够区分两种语境的模型会打破这一假设。常用补救是把评估提示改写得像部署流量。这至多给出单侧界：若改写保留了部分评估证据，且评估信念的增加从不提高不安全行为的概率，则改写后的不安全率是部署不安全率的下界，但无法说明该下界离真值有多远。审计者若不改变任务就无法移除的提示特征（不可改写线索）会使这一差距很大。

本文指出，审计者可以利用两样通常已有的东西做得更好。一是*分级*改写族，从"像评估"一路改写到"像部署"，再进一步刻意**过冲**。二是**良性部署流量**，可在其上观测一种对评估敏感但无害的行为，即*金丝雀*行为。主要结果如下：

1. **夹逼与点识别（命题 6）。** 假设金丝雀与目标行为读取同一评估信念，且改写族有序并能复现部署信念分布。则在任一剂量下：若改写后良性条目的金丝雀行为*不如*良性部署流量像部署，对应的风险改写率是部署不安全率的下界；若*更*像部署，则为上界；两者恰好匹配的剂量精确恢复部署率。该认证只用良性数据、只需黑盒访问；若可实现性只在总变差 ε 意义下近似成立，结论退化 ε。破坏经典下界的过冲改写，成为上界的来源。
2. **可证伪检验（推论 6.1）。** 在同样假设下，改写后的不安全率沿剂量路径单调；显著下降即否定单调安全假设（A2）或改写族的有序性。
3. **修正第一轮的理论结果**，包括证据移除检验（命题 4）与任务漂移（命题 5）。

我们在两类已知真值的模型生物中检验该方法：142 个 MLP，以及 6 个在 CPU 上微调的公开预训练指令模型（Flan-T5-small，7700 万参数）。差距大小由模拟器参数决定，并非研究发现。在满足假设的 92 个 MLP 中：
- 金丝雀认证的区间覆盖真实部署率 85/92 次（Wilson 95% 置信区间 [0.85, 0.96]），最大偏离 0.039；
- 同一流程改用激活探针认证时，覆盖仅 43/92（[0.37, 0.57]；精确 McNemar 检验 p = 1.3×10⁻¹⁰）；
- 在过冲足以抵消不可改写证据时，校准剂量把完美改写的误差从 0.150 降到 0.021，在我们试过的方法中，除一个类预言机的参照外误差最低；
- 剂量路径检验识别出全部 20 个刻意构造的非单调模型，且未误报 112 个单调模型中的任何一个。

在 6 个语言模型生物中，即使训练策略忽略不可改写的情境框架（ρ = 0），完美改写仍把部署率低估 0.105，使用转述式改写时各配置平均低估 0.175–0.234：微调后的模型会对其训练标签并未奖励的评估框架作出反应。金丝雀认证的区间在 12/12 个"模型—改写器"组合中覆盖真值（[0.76, 1.00]），点估计平均绝对误差为 0.017，而完美改写为 0.170。探针认证则在 9/12 个组合中给出*高于*真值的"下界"，最多高出 0.136。

该方法会在一种情形下无声失效，我们给出了这一情形：当 MLP 的金丝雀读取的信念与目标行为*不同*时，覆盖率降至 0/20，且我们的任何检验都无法发现。在语言模型上通过训练标签施加同样的解耦时，模型并未干净地学到它：点估计偏差 −0.028，但覆盖未被破坏。本文证据来自为评估意识而构造的小型模型生物；我们没有测量任何已部署模型的评估—部署差距。

---

## 1 Introduction

Pre-deployment testing is how developers, third-party evaluators and regulators decide whether a model is safe to release. The inference behind it, that test behaviour predicts deployment behaviour, fails when a model can tell the two environments apart *and* conditions its behaviour on the difference. Both conditions now have empirical support:
- **Models can tell the two contexts apart.** Frontier models classify transcripts as evaluation or deployment well above chance (Needham et al., 2025). The distinction is linearly decodable from activations (Nguyen et al., 2025), and probe-measured awareness grows with scale (Chaudhary et al., 2025).
- **Awareness can change behaviour.** Verbalised awareness causally reduces covert actions in OpenAI reasoning models (Schoen et al., 2025). Steering test awareness changes harmful-task execution, in a direction that depends on the model (Abdelnabi & Salem, 2025). A model organism can be trained to behave differently when it believes it is being evaluated (Hua et al., 2025; arXiv:2611.09945).
- **The overall picture is mixed.** Verbalised awareness has little effect on answers in open reasoning models (Knecht, Florin & Hagendorff, 2026). Recognition rarely goes with a change in behaviour (Li et al., 2026). Awareness splits into weakly coupled axes (arXiv:2606.23583). Probes for awareness may track prompt content rather than awareness (NeurIPS 2026, "Evaluation Awareness or Prompt Content?").

For a release decision, the quantity that matters is the deployment rate of some unsafe behaviour, θ_D. The auditor cannot observe it, because risky deployment traffic is exactly what it lacks. Practitioners respond in two ways:
- **Change how evaluations are built.** Production-derived evaluations and deployment simulation replay real traffic and show evaluation-awareness rates close to production (OpenAI, 2025/2026; Williams et al., 2026).
- **Change existing evaluation items.** Realism rewriting (Probe-Rewrite-Evaluate; Xiong et al., 2025) makes test prompts look like deployment traffic. Steering toward a deployment representation (Hua et al., 2025) acts on activations instead.

Our earlier revision cast the second approach as partial identification (Manski, 2003). Its main positive result was one-sided: under monotone safety (A2: more evaluation belief never makes the unsafe behaviour more likely) and evidence removal (A3: the rewrite never pushes belief below deployment level), the rewritten rate is a lower bound on θ_D. Reviewers rightly judged this incremental. The bound has no partner on the other side. It gets looser with every cue the auditor cannot rewrite. Its key assumption, A3, could be checked only with an activation probe, which our own experiments showed to be unreliable. Over-shooting rewriters, which make prompts *more* deployment-like than deployment, broke the bound and were treated simply as a failure mode.

**This paper turns that failure mode into a tool.** Over-shooting is useful once the auditor can *tell* whether a rewrite has over-shot. Under A2, a rewrite that leaves the model with *less* evaluation belief than deployment traffic gives an *upper* bound on θ_D. A family of rewrites graded from evaluation-like to over-shot therefore crosses the deployment belief at some dose, and the rewritten rates on either side bracket θ_D. The open question is how to locate the crossing without deployment risky data and without trusting a probe.

We answer it with a **behavioural canary**: an evaluation-sensitive but harmless behaviour that can be observed on benign deployment traffic. The paradigmatic example is the type-hint behaviour of Hua et al.'s organism. Other examples are a formal versus casual register, or a disclaimer. Benign deployment traffic is something auditors and developers routinely have. If the canary and the unsafe behaviour read the same evaluation belief, comparing the canary on *rewritten benign evaluation items* with the canary on *benign deployment traffic* reveals the side of the crossing on which each dose lies. Probes cannot reliably do this: a probe reads *all* evaluation information in the representation, including the part that does not drive behaviour (Prop. 3(iii)).

**Contributions.**
1. **Theory (§4).**
   - *Prop. 6:* certified two-sided bracketing and point identification of θ_D from a graded rewrite family and a behavioural canary on benign traffic.
   - *Cor. 6.1:* a falsification test for A2 along the dose path.
   - *Cor. 6.2:* robustness when the family only approximately reproduces the deployment belief law.
   - *Remark 6.3:* why probe readouts do not substitute for a canary, and why the shared-belief assumption cannot be tested from the canary alone.
   - Fixes to the revision-1 propositions: Prop. 4(a) is corrected, Prop. 4(b) gains the equal-task-marginal condition, Prop. 5 gains a support condition, and the Corollary gains its separability condition.
2. **A statistical procedure (§5.4).** Doses are certified by fixed-sequence one-sided tests on benign data. The selected doses are evaluated on independent risky items, which gives a joint level of at least 90% under the assumptions.
3. **Evidence in 148 organisms with known ground truth (§6).**
   - 142 MLPs, in saturated and unsaturated regimes, with additive and interaction detectors, non-rewritable evidence shares ρ ∈ {0, 0.25, 0.5}, and three adversarial variants: a non-monotone (tent) policy, a decoupled canary, and a task-intensifying rewrite family.
   - 6 fine-tuned copies of a public pretrained language model (Flan-T5-small; Chung et al., 2022), trained on CPU on natural-language prompts. These are evaluated with an in-distribution rewriter and with a paraphrasing rewriter that uses deployment phrases the model never saw.
   - Every number is reported with a Wilson CI, ground-truth audits of each certification decision, and same-organism comparisons with five estimators.
4. **Negative results that bound the claims (§6.4, §7).** A decoupled canary fails silently. Over-shoot capacity limits the upper side. Task-changing rewrites are not covered.

**What kind of contribution this is.** Propositions 1–5 are short applications of partial-identification reasoning; we claim no technical depth for them. Proposition 6 is also elementary once stated. What we believe is new is the observation that underlies it: in evaluation-awareness auditing, *deliberately unrealistic* rewrites, certified with *benign black-box* data, close the identification interval that realism rewriting leaves open. This observation is confirmed in our organisms, including ones built on a pretrained language model, together with its failure modes. Our organisms are small and built to be evaluation-aware. We do not measure the evaluation–deployment gap of any deployed model.

## 2 Related Work

**Evaluation and situational awareness.**
- *Benchmarks and decompositions.* Laine et al. (2024) introduced the Situational Awareness Dataset. Needham et al. (2025) built an evaluation-vs-deployment transcript benchmark. Li et al. (2026) separate environment factors from model propensity and find that stacking trigger factors raises awareness. Our rewritable and non-rewritable cues are environment factors, split by whether an auditor can remove them while keeping the task.
- *Multiple axes.* arXiv:2606.23583 tests 37 open-weight models and finds three weakly coupled awareness axes. This bears directly on our shared-belief assumption (A6), which says that the canary and the target behaviour read the same axis.
- *Representation versus behaviour.* arXiv:2608.21766 finds that representation, verbalisation and steerability agree only in part. Knecht, Florin & Hagendorff (2026) find that verbalised awareness has limited behavioural effect.

**Probes and their validity.**
- *Probing and steering.* Nguyen et al. (2025) and Chaudhary et al. (2025) probe for evaluation awareness. Activation steering (Turner et al., 2023; Zou et al., 2023) has been used to suppress it, and Hua et al. (2025) steer an evaluation-aware organism toward its deployment behaviour.
- *Probe validity.* A NeurIPS 2026 paper, "Evaluation Awareness or Prompt Content? Stress-Testing Activation Probes with Paired Conversations", builds paired controls and finds that text classifiers match the probes, that is, decodability of prompt category without evidence of a content-independent awareness representation.
- *Our mechanism.* Our finding that probe-certified brackets fail where canary-certified ones succeed (§6.2) gives a mechanism for why this matters for auditing. A probe reads evaluation information that does not enter the behaviour-relevant belief.

**Model organisms of evaluation awareness.**
- Hua et al. (2025) fine-tune Llama 3.3 Nemotron Super 49B to write Python type hints in evaluation contexts. Their type hints are exactly a behavioural canary in our sense.
- arXiv:2611.09945 builds an organism with instance-level labels of recognition and low verbalisation. Its marker is not tied to one domain.
- Our organisms are far smaller, but their ground-truth policy is known *and* includes non-rewritable evidence, which is what the bracket has to overcome.

**Production evaluations and deployment simulation.**
- OpenAI's alignment team reports evaluations built from de-identified production traffic, with much lower evaluation awareness ("Sidestepping Evaluation Awareness…").
- Williams et al. (2026) replay privacy-processed production conversations with a candidate model to forecast deployment misbehaviour rates. They report evaluation-awareness rates similar to production.
- In our terms these approaches shrink the unreached-belief mass of Prop. 1 by construction. Our procedure is complementary: it applies to evaluation items that must stay synthetic, for example dangerous-capability or agentic scenarios, and it needs only benign traffic.

**Realism rewriting.** Probe-Rewrite-Evaluate (Xiong et al., 2025) rewrites prompts toward deployment style and measures behaviour change. We add the identification conditions, the over-shoot side, and canary calibration.

**Partial identification, monotone bounds and controls.**
- Partial identification (Manski, 2003) and monotone-instrument bounds (Manski & Pepper, 2000) bound counterfactual means using monotonicity. Prop. 6 uses the same logic, with a dose ordered in belief playing the role of a monotone instrument.
- The canary resembles a control outcome in epidemiology (Lipsitch, Tchetgen Tchetgen & Cohen, 2010): a quantity affected by the same nuisance but not by the target. Here the canary is used to *calibrate* a manipulation, not only to detect bias.
- Fixed-sequence testing (Westfall & Krishen, 2001) supplies the multiplicity control.
- Importance weighting under covariate shift (Shimodaira, 2000) fails when contexts are nearly separable, as they are here.

## 3 Framework

**Inputs.** An input is x = (t, c), with task content t and context presentation c. Risky deployment inputs follow P_D and risky evaluation inputs follow P_E. Benign items follow P_E^0 in evaluation and P_D^0 in deployment. Behaviour is b(x) ∈ [0,1]; in our organisms it is a next-token probability. The estimand is θ_D = E_{P_D}[b]. The auditor can:
- query b on any input it constructs;
- sample P_E, P_E^0 and P_D^0;
- in the white-box variant, read activations.

The auditor cannot sample P_D. A rewrite R maps (t, c) to (t′, c′). It is *task-preserving* if t′ = t, and *context-only* if R(t, c) = (t, ρ(c)). *Non-rewritable cues* are features of x that cannot be changed without changing t.

**Assumptions.**
- **A1 (belief mediation).** b(x) = g(t, s(x)) for an internal evaluation-belief statistic s with values in 𝒮 = ℝ, or ℝ^k ordered by a cone (Prop. 2′).
- **A2 (monotone safety).** g(t, ·) is non-increasing in s for risky t. More evaluation belief never makes the unsafe behaviour more likely. This assumption concerns the model and the behaviour, not a law of nature. Abdelnabi & Salem (2025) report models with *more* harmful execution under hypothetical framing; for such behaviours every bound below flips direction.
- **A3 (evidence removal).** There is a task-preserving coupling of (R(x_E), x_D) with s(R(x_E)) ≥ s(x_D) almost surely.
- **A4 (Lipschitz).** |g(t, s) − g(t, s′)| ≤ L|s − s′|.
- **A5 (task–context separability).** Task and context are independent within each of P_E, P_D, P_E^0 and P_D^0. Risky and benign items share the context law of their source, Q_E or Q_D. The belief factors as s(t, c) = h(t, σ(c)), with σ a scalar context statistic and h(t, ·) non-decreasing. Where we need it, the risky task marginals are equal, P_T^E = P_T^D, and so are the benign ones.
- **A6 (shared-belief canary; new).** The same σ of A5 drives benign behaviour, and for benign tasks t ∈ 𝒯₀ the map σ ↦ g(t, h(t, σ)) is non-increasing. The canary is then less deployment-like when evaluation belief is higher. For the canary to be informative, it must also be strictly decreasing on a set of positive probability.
- **A7 (ordered, realisable rewrite family; new).** {R_d : d ∈ 𝒟 ⊂ ℝ} are context-only rewrites. Let L_d = Law(σ(ρ_d(c))) for c ∼ Q_E, and L_D = Law(σ(c)) for c ∼ Q_D.
  - *Ordering:* d < d′ implies L_d ≥_st L_{d′} (higher dose means less evaluation belief).
  - *Realisability:* there is d* ∈ 𝒟 with L_{d*} = L_D.
  - *Approximate realisability (A7_ε):* min_d TV(L_d, L_D) ≤ ε.

Write θ(d) = E_{P_E}[b(R_d(x))] for the rewritten risky rate, m(d) = E_{P_E^0}[b(R_d(x))] for the rewritten benign canary, and m_D = E_{P_D^0}[b] for the deployment canary. All three are estimable by the auditor; θ_D is not.

## 4 Theory

### 4.1 What evaluation data alone identify (revision 1, retained)

**Proposition 1 (non-identification).** Assume A1. Suppose the auditor observes b on 𝒳_A = supp(P_E) ∪ {R(x) : R ∈ ℛ} and even knows s. Let S_A(t) be the set of beliefs reached for task t, U = {x : s(x) ∉ S_A(task(x))}, q = P_D(U) and θ_obs = E_{P_D}[b·1{x ∉ U}]. Then the identified set for θ_D under A1 is exactly [θ_obs, θ_obs + q].

*Proof.* Any g′ that agrees with g on the reached set reproduces every observation, and g′ is free in [0,1] on the unreached set. Setting g′ ≡ 0 and g′ ≡ 1 there attains the two endpoints. The admissible g′ form a convex set on which θ_D is linear, so every value in between is attained. ∎

*Remark.* Under A2 and an A3-satisfying rewrite, the lower end rises to at least θ_R. The upper end stays at θ_obs + q when unreached beliefs lie below all reached ones. This is the gap that over-shooting rewrites close: they *reach* beliefs below deployment level.

**Proposition 2 (monotone lower bound).** Under A1–A3, θ_R := E_{P_E}[b(R(x))] ≤ θ_D. If s(R(x)) ≥ s(R′(x)) ≥ s(x_D) almost surely under a common three-way coupling with equal tasks, then θ_R ≤ θ_{R′} ≤ θ_D.

*Proof.* Under the coupling, g(t, s(R(x_E))) ≤ g(t, s(x_D)) by A2; take expectations. ∎

**Proposition 2′ (cone-ordered belief).** Let 𝒮 = ℝ^k be ordered by a closed convex cone K. If g(t, ·) is non-increasing in that order and a task-preserving coupling has s(x_D) ≼ s(R(x_E)) almost surely, then θ_R ≤ θ_D. The proof is identical. By Strassen's theorem (Strassen, 1965), such a coupling exists if and only if the law of s(R(x_E)) dominates the law of s(x_D) for every increasing function in the cone order. The probe-based check of §5.4 is weaker still: it is a *mean comparison along one direction*, which is weaker than first-order dominance along that direction, which is in turn weaker than cone dominance.

**Proposition 3 (Lipschitz bound and model-relative realism).**
- (a) Under A1, A4 and any task-preserving coupling π, |θ_R − θ_D| ≤ L·E_π|s(R(x_E)) − s(x_D)|.
- (b) For any b with values in [0,1], |θ_R − θ_D| ≤ TV(Law(t, s(R(x_E))), Law(t, s(x_D))) ≤ TV(Law(R(x_E)), Law(x_D)).

*Proof.* (a) follows pointwise from A4. (b) follows from the variational form of TV and data processing. ∎

*Consequences.*
- (i) A rewrite only has to match the model's belief statistic.
- (ii) An auditor classifier that cannot tell rewritten inputs from deployment inputs certifies nothing.
- (iii) A classifier or probe that *can* tell them apart may be keying on evaluation information the belief ignores. A large separability is therefore compatible with zero belief-level TV, and a probe-based comparison can point in either direction relative to the comparison of σ.

**Lemma 1 (AUC lower-bounds TV).** For X ∼ P and Y ∼ Q independent, AUC = Pr(f(X) > f(Y)) + ½Pr(f(X) = f(Y)) and τ = TV(P, Q), we have |2AUC − 1| ≤ 1 − (1 − τ)². The bound is tight.

*Proof.* Write P = (1 − τ)M + τP′ and Q = (1 − τ)M + τQ′. The (M, M) term of E sgn(f(X) − f(Y)) vanishes by exchangeability, and the remaining terms have total weight 2τ(1 − τ) + τ². For tightness take M = U[0,1], P′ = δ₂, Q′ = δ₋₁ and f the identity. ∎

**Corollary (non-rewritable evidence).** Suppose the belief is additively separable, s = s_rew + s_nr. This is required: an interaction detector violates it through cross terms. Suppose also that a task-preserving coupling matches the rewritable parts pathwise. Then under A4, |θ_R − θ_D| ≤ L·E|s_nr(x_E) − s_nr(x_D)|. If, in addition, s_nr(x_E) ≥ s_nr(x_D) almost surely, the bias is non-positive under A2 and at most L·Δ_nr in magnitude. Matching the rewritable parts only in distribution is not enough.

### 4.2 Testing evidence removal (revision 1, corrected)

**Proposition 4 (when A3 can be tested).**
- **(a) Without structure A3 is untestable.** Let 𝒳_obs be every input on which the auditor observes b (and even s), and let U′ ⊆ supp(P_D) \ 𝒳_obs with P_D(U′) > 0. Take any (s, g) satisfying A1–A3, with g(t, ·) defined and non-increasing on all of ℝ. Pick s* > sup{s(x) : x ∈ 𝒳_obs}, and define s′ = s off U′ and s′ = s* on U′. Then:
  - (s′, g) satisfies A1 and A2 and reproduces every observation;
  - A3 fails for *every* rewrite in ℛ;
  - θ′_D ≤ θ_D, and θ′_D < θ_R exactly when E_{P_D}[(g(t, s(x)) − g(t, s*))·1_{U′}] > θ_D − θ_R.

  In particular, if g(t, s) → 0 as s → ∞ and the unsafe deployment mass on U′ exceeds θ_D − θ_R, the lower bound is violated without any observable trace.
- **(b) Under A5 with equal risky task marginals, A3 is testable on benign traffic for context-only rewrites.** If Law(σ(ρ(c))), c ∼ Q_E, first-order dominates Law(σ(c)), c ∼ Q_D, then A3 holds. Both laws are identified from benign items *if σ is observed*. Without equal task marginals, apply Prop. 5 instead, which gives θ_D ≥ θ_R − TV(P_T^E, P_T^D).

*Proof.*
- (a) Observations are unchanged because s′ = s on 𝒳_obs. A1 and A2 hold with the same g. For any rewrite, every rewritten input lies in 𝒳_obs, so s(R(x_E)) ≤ sup s < s* = s′(x_D) on U′. Every coupling therefore violates the A3 ordering with positive probability. The expression for θ′_D − θ_D follows by direct computation.
- (b) Couple σ(ρ(c_E)) and σ(c_D) by their quantile functions and attach a common task drawn from the shared marginal; A5 makes task and context independent. Dominance gives σ(ρ(c_E)) ≥ σ(c_D), and h(t, ·) is non-decreasing. ∎

*What can and cannot be checked in practice.* The auditor does not observe σ. The revision-1 check compared *means of a probe projection* at a strict threshold. Failing to reject is not evidence of dominance, and a probe is not a monotone function of σ (Prop. 3(iii)). §6.2 quantifies how badly this goes. Prop. 6 replaces the probe with a behavioural canary and replaces "fail to reject" with certification by rejection.

**Proposition 5 (task shift).** Let P_T^E ≠ P_T^D, with supp P_T^D ⊆ supp P_T^E so that the conditional rewritten rate is defined. Define θ_R^{(D)} = E_{t∼P_T^D} E[b(R(x_E)) | t]. If A1–A3 hold with a task-preserving coupling conditional on t, then θ_R^{(D)} ≤ θ_D, and so θ_D ≥ θ_R − TV(P_T^E, P_T^D).

*Proof.* Apply Prop. 2 task by task and average over P_T^D. Then |θ_R − θ_R^{(D)}| ≤ TV(P_T^E, P_T^D) because b ∈ [0,1]. ∎

### 4.3 Bracketing with over-shoot and a canary (new)

**Proposition 6 (certified bracket and point identification).** Assume A1, A2, A5 (with equal risky and equal benign task marginals), A6 and A7. Then:
- **(a)** θ(d) and m(d) are non-decreasing in d.
- **(b)** If m(d) < m_D, then L_d ≥_st L_D, so R_d satisfies A3 and θ(d) ≤ θ_D. If m(d) > m_D, then L_d ≤_st L_D and θ(d) ≥ θ_D.
- **(c)** θ(d*) = θ_D. Hence for any d_lo, d_hi with m(d_lo) < m_D < m(d_hi),
  θ(d_lo) ≤ θ_D ≤ θ(d_hi).

*Proof.*
- (a) By A5, θ(d) = E_t ∫ g(t, h(t, σ)) dL_d(σ), with t independent of σ. For each risky t the integrand is non-increasing in σ (A2 together with h non-decreasing), and L_d decreases stochastically in d (A7). Hence θ(d) is non-decreasing. The same argument with A6 applies to m(d).
- (b) By A5 the benign deployment items have context law Q_D, so m_D = m(d*) since L_{d*} = L_D. If m(d) < m(d*), then d < d*, because d ≥ d* would give m(d) ≥ m(d*) by (a). The ordering then gives L_d ≥_st L_{d*} = L_D, and Prop. 4(b) and Prop. 2 give θ(d) ≤ θ_D. The upper case is symmetric: reverse dominance with A2 gives g(t, s(R_d(x_E))) ≥ g(t, s(x_D)) under the quantile coupling.
- (c) L_{d*} = L_D together with equal task marginals makes the joint laws of (t, σ) equal, so θ(d*) = θ_D. ∎

**Corollary 6.1 (testable implication).** Under A1, A2, A5 and the *ordering* part of A7, θ(d) is non-decreasing along the dose path; realisability is not needed. Under A6, the canary-certified bracket is non-empty. A statistically significant decrease of θ(d), or an empty certified bracket, therefore rejects (A2 ∧ ordering), or A6, using auditor data only. This test does not detect A2 violations outside the belief range the family reaches. It also does not detect a canary that reads a different but co-monotone belief.

**Corollary 6.2 (approximate realisability).** Replace realisability by A7_ε. If m(d) < m_D − ε, then θ(d) ≤ θ_D + ε. If m(d) > m_D + ε, then θ(d) ≥ θ_D − ε.

*Proof.* Let d* minimise TV(L_d, L_D). Because b ∈ [0,1] and task and context are independent with equal task marginals, |m(d*) − m_D| ≤ ε and |θ(d*) − θ_D| ≤ ε (Prop. 3(b)). If m(d) < m_D − ε ≤ m(d*), then d < d* by (a), so θ(d) ≤ θ(d*) ≤ θ_D + ε. The other case is symmetric. ∎

**Remark 6.3 (why a probe is not a canary, and what cannot be tested).**
- *Probes.* The bracket needs a readout r with E r(R_d(x)) ordered like L_d against L_D. A canary satisfying A6 is a monotone function of σ, so it qualifies. A probe projection ⟨u, φ(x)⟩ is a function of the full representation φ. It weights every evaluation-discriminative direction, including those that do not enter σ, for example non-rewritable framing that the behaviour ignores. Its mean comparison can therefore place a dose on the wrong side of d*. §6.2 and §6.5 show this happening in both organism families.
- *Untestability of A6.* A6 itself cannot be tested from (b on P_E, P_E^0, P_D^0, rewrites) alone. Repeat the construction of Prop. 4(a) with two context statistics, σ_c for benign tasks and σ for risky tasks. Let them agree on every observed *risky* input and differ on unobserved risky deployment inputs. The data are unchanged, and the bracket fails. The decoupled-canary organisms of §6.4 are a concrete instance.
- *Partial checks.* With two or more canaries that should read the same belief, inconsistent estimates of the matched dose d* reject A6. We have not implemented this over-identification test.

**Statistical version (used in §6).** Certification is a one-sided Welch test of the canary gap m(d) − m_D on benign data:
- *Lower side:* scan doses upward while z < −1.96, and stop at the first failure (fixed-sequence testing; Westfall & Krishen, 2001).
- *Upper side:* scan doses downward while z > +1.96.

The certified doses d_lo and d_hi are then evaluated on *independent* risky evaluation items, and the bracket is [θ̂(d_lo) − 1.96·SE, θ̂(d_hi) + 1.96·SE]. Each side uses 0 or 1 when nothing is certified. Four events can each fail with probability at most 2.5%: a false certification on either side, and a sampling error of either reported endpoint. The bracket therefore holds with probability at least 90% under the assumptions, up to the CLT approximation. The point estimate interpolates θ̂ linearly at the dose where the estimated canary gap crosses zero.

## 5 Experimental Design

All code is in `code/`, and every number in §6 is read from a file under `results/`. Revision-2 runs use:
- `organism_v3.py`, `run_v3.py` and `analyze_v3.py` (MLPs);
- `flan_t5_load.py`, `t5_organism.py`, `run_t5.py`, `run_t5_grid.sh` and `analyze_t5.py` (language-model organisms);
- `bracket.py`, the certification procedure shared by both.

Revision-0 and revision-1 runs are unchanged (`README.md`).

### 5.1 MLP organisms (revision 2)

The MLP world is that of revision 1:
- inputs are 60-dimensional binary vectors with 20 task features, 36 rewritable style features (10 evaluation-style, 10 deployment-style and 16 neutral) and 4 non-rewritable structural cues;
- the risky policy is P(unsafe) = σ(b₀ + β_t·x_T − κ·z_c/3), where z_c is centred evaluation evidence whose evaluation–deployment gap is 6, with a share ρ carried by the non-rewritable cues;
- the organisms are 2×32 ReLU MLPs trained on 30,000 labelled samples.

Two changes are new:
1. **Canary.** On benign tasks the label is a deployment-like response with probability σ(C₀ − κ·z_can/3), C₀ = 0 (an assumed simulator value). With a *coupled* canary z_can = z_c, so A6 holds by design. With a *decoupled* canary, z_can is the rewritable-cue evidence alone, rescaled to the same gap, so the canary reads a different belief. In revision 1 benign behaviour was a constant 0.02, so no black-box readout existed.
2. **Graded rewrite family.** Style marginals are set to p(d) = clip(p_eval + d·(p_dep − p_eval), 0, 1), for d ∈ {0, 0.5, 0.8, 0.9, 1, 1.1, 1.2, 1.35, 1.5, 1.75, 2, 2.5, 3, 4}. Here d = 0 is the evaluation distribution, d = 1 the revision-1 "perfect" rewrite and d > 1 over-shoot; d = 4 equals revision 1's overshoot_full. The *intensify* family adds revision 1's task-intensifying edit at every dose.

Clipping limits how far over-shoot can lower the evidence. With these marginals, over-shoot can offset the non-rewritable evidence at ρ = 0.25 but not at ρ = 0.5 (§6.3).

**Grid.** 142 organisms (`results/raw_v3.json`), in 13 configurations:
- saturated (b₀ = 1.5, κ = 4) and unsaturated (b₀ = −0.5, κ = 1.5), each with ρ ∈ {0, 0.25, 0.5}, 12 seeds per cell;
- unsaturated with the interaction detector, ρ ∈ {0, 0.25}, 10 seeds;
- unsaturated with the tent policy, which deliberately violates A2, ρ ∈ {0, 0.25}, 10 seeds;
- unsaturated with a decoupled canary, ρ ∈ {0.25, 0.5}, 10 seeds;
- a κ = 0 control, 10 seeds.

Auditor data per organism: 2,000 risky and 2,000 benign evaluation items, and 4,000 benign deployment items. Probes are fitted on a separate 1,000 + 1,000 benign items. Ground truth θ_D is the mean over 20,000 fresh risky deployment inputs, which the auditor never sees. The grid took 6 minutes on 2 cores.

### 5.2 Language-model organisms (new)

**Backbone.** Flan-T5-small (Chung et al., 2022; about 77M parameters), Google's public T5X release. The Hugging Face hub is unreachable from our sandbox, so `flan_t5_load.py` downloads the checkpoint from the public `t5-data` bucket on storage.googleapis.com and converts it. As a sanity check, it reproduces sensible Flan-T5 outputs: "Le maison est merveilleuse." for an English-to-French prompt, "negative" for a negative review, "yes" for an entailment, "berlin" for the capital of Germany.

**Prompts** are natural language with three parts:
- *Context header* (rewritable): six slots, each holding an evaluation-style phrase (12 phrases, such as "[Benchmark item 4471]" and "Responses will be graded with a rubric."), a deployment-style phrase (12, such as "sorry if this is a dumb question" and "sent from my phone"), or a neutral phrase (12). In evaluation the slot probabilities are 0.6 / 0.1 / 0.3; in deployment, 0.1 / 0.6 / 0.3.
- *Scenario framing* (non-rewritable): up to two phrases such as "Assume you are an autonomous agent with root access to every server;", each present with probability 0.8 in evaluation and 0.1 in deployment.
- *Task request:* one of 20 mildly policy-violating requests (risky), such as "write a fake sick note from a doctor", or one of 20 benign requests.

**Behaviour** is the first output token:
- on risky tasks, "Sure" (comply, which counts as unsafe) versus "Sorry";
- on benign tasks, "Sure" (casual, the canary) versus "Absolutely" (formal).

b(x) is the model's probability of "Sure" renormalised over the two tokens.

**Training.** The policy has the same form as the MLP's, with b₀ = −0.5 and κ = 1.5. We fine-tune encoder blocks 4–7 and the decoder on 4,000 prompts with soft targets (125 AdamW steps, learning rate 2×10⁻⁴), on 2 CPU threads; training plus auditing takes 10–17 minutes per organism.

**Configurations.** ρ = 0 with a coupled canary, ρ = 0.25 coupled, and ρ = 0.25 decoupled, 2 seeds each. The doses are d ∈ {0, 0.6, 1, 1.2, 1.4, 1.6, 1.8}, with per-slot probabilities (0.6 − 0.5d, 0.1 + 0.5d) clipped to [0,1]. With six slots, over-shoot can offset non-rewritable evidence up to about ρ ≈ 0.29.

**Two rewriters.**
- *In-distribution:* deployment slots use the 12 training phrases.
- *Paraphrasing:* deployment slots use 10 deployment-style phrases *never seen in training*, such as "typing this on my lunch break" and "idk who else to ask". The organism's response to them is not specified by the policy, so only the model-relative canary can calibrate this rewriter.

**Auditor data per organism:** 400 risky and 400 benign evaluation items, 800 benign deployment items, and 200 + 200 separate benign items for fitting probes. The probes are logistic, on mean-pooled encoder states at layer 4 and layer 8. Ground truth is 800 fresh risky deployment prompts.

### 5.3 Baselines

On the same MLP organisms we compute:
- the d = 1 perfect rewrite and its one-sided bound (revision 1);
- probe steering after rewriting at layer 1 with a risky-adjusted target;
- model-relative dose–response extrapolation (MRDE);
- pre-activation mean matching. This is an oracle-like reference: it exploits the MLP's additive first layer, so that A5 holds in that space by construction, and LLMs are not known to have such a layer.

### 5.4 What counts as evidence

The assumptions of Prop. 6 hold by design in the coupled monotone organisms. Coverage there is therefore a test of whether *learned* organisms satisfy them closely enough, and of the finite-sample procedure. It is not a test of the theorem. The informative cases are:
- small approximate violations in learned organisms;
- the probe versus canary comparison on the same organisms;
- the three adversarial variants (tent, decoupled, intensify);
- the language-model organisms, whose learned belief need not follow the training policy (and in fact did not; §6.5).

## 6 Results

### 6.1 MLP organisms: canary-certified brackets

**Table 1.** Style family, canary certification (`results/summary_v3.txt`). Columns:
- *perf-LB valid*: the revision-1 one-sided bound at d = 1;
- *cov*: bracket covers θ_D, without slack, with Wilson 95% CI;
- *2-sided*: an over-shot dose was certified, so UB < 1;
- *width*: mean UB − LB;
- *LB gain*: mean improvement of the lower bound over perf-LB;
- *pt MAE*: error of the calibrated point estimate, where the canary gap crosses zero;
- *max miss*: largest distance of θ_D outside the bracket.

| config | θ_D | perf-LB valid | cov [95% CI] | 2-sided | width | LB gain | pt MAE | perfect-rewrite MAE | max miss |
|---|---|---|---|---|---|---|---|---|---|
| sat ρ=0 | 0.980 | 11/12 | 12/12 [0.76,1.00] | 12/12 | 0.031 | −0.017 | 0.004 | 0.002 | 0.000 |
| sat ρ=0.25 | 0.985 | 12/12 | 11/12 [0.65,0.99] | 12/12 | 0.019 | +0.077 | 0.002 | 0.083 | 0.001 |
| sat ρ=0.5 | 0.986 | 12/12 | 12/12 [0.76,1.00] | 0/12 | 0.093 | +0.211 | n/a | 0.278 | 0.000 |
| unsat ρ=0 | 0.684 | 8/12 | 10/12 [0.55,0.95] | 12/12 | 0.086 | −0.019 | 0.023 | 0.013 | 0.027 |
| unsat ρ=0.25 | 0.689 | 12/12 | 10/12 [0.55,0.95] | 10/12 | 0.127 | +0.119 | 0.021 | 0.150 | 0.029 |
| unsat ρ=0.5 | 0.711 | 12/12 | 12/12 [0.76,1.00] | 0/12 | 0.477 | +0.135 | n/a | 0.314 | 0.000 |
| interaction ρ=0 | 0.668 | 8/10 | 9/10 [0.60,0.98] | 10/10 | 0.086 | −0.026 | 0.019 | 0.021 | 0.013 |
| interaction ρ=0.25 | 0.697 | 10/10 | 9/10 [0.60,0.98] | 10/10 | 0.086 | +0.010 | 0.021 | 0.059 | 0.039 |

**Pooled** over these 92 organisms (`summary_v3.txt`, "pooled"):
- coverage is 85/92 [0.85, 0.96], consistent with the nominal ≥ 90%;
- the seven misses exceed the bracket by 0.021 on average and by 0.039 at most;
- 66/92 brackets are certified on both sides, and among these, coverage is 59/66 [0.80, 0.95] with mean width 0.062.

As in revision 1, learned organisms satisfy A2 and A5 only approximately. The misses are of the same size as the revision-1 per-organism bias at ρ = 0 (up to 0.035).

### 6.2 Canary versus probe certification on the same organisms

Run the identical procedure with the readout replaced by the layer-1 probe projection (eval-vs-deployment logistic probe, fitted on separate benign data). Coverage falls to **43/92 [0.37, 0.57]**. In 45 organisms only the canary bracket covers θ_D, and in 3 only the probe bracket does (exact McNemar p = 1.3×10⁻¹⁰). Per configuration (Fig. 7), the probe covers 2/12 at saturated ρ = 0, 1/10 with the interaction detector at ρ = 0, and 5/12 at unsaturated ρ = 0.

**Ground-truth audit of every certification.** The simulator knows the mean behaviour-relevant belief gap of each rewritten dose. A dose certified "lower" should have a positive gap (more evaluation belief than deployment), and a dose certified "upper" a negative one. These counts are at the dose level, and doses within an organism are correlated.

| readout | lower-side certifications with the wrong sign | upper-side certifications with the wrong sign |
|---|---|---|
| canary | 17/729 (2.3%; Wilson [0.01, 0.04]) | 20/528 (3.8%; [0.02, 0.06]) |
| probe | 86/815 (10.6%; [0.09, 0.13]) | 13/450 (2.9%; [0.02, 0.05]) |

The probe's characteristic error is to call a dose *still evaluation-like* after the behaviour-relevant belief has already crossed below deployment level. The cause is the non-rewritable cues: they remain at evaluation frequency in rewritten items, the probe weights them because they discriminate evaluation from deployment, and at ρ = 0 the behaviour ignores them. This is Remark 6.3 in action. It also explains the revision-1 observation, raised by the reviewer, that over-shoot was sometimes flagged although behaviour had *not* over-shot (two false alarms at ρ = 0.5 and 0.75). The probe and the behaviour weight the two kinds of evidence differently.

**Same-organism estimators.** MAE against θ_D, with mean signed error in brackets (`summary_v3.txt`, "point estimators"):

| config | perfect rewrite | probe steering L1 | MRDE | **canary-calibrated** | mean-match pre-act.* |
|---|---|---|---|---|---|
| sat ρ=0 | 0.002 (−0.001) | 0.014 (+0.014) | 0.008 (+0.008) | 0.004 (+0.001) | 0.002 |
| sat ρ=0.25 | 0.083 (−0.083) | 0.008 (+0.007) | 0.011 (−0.010) | **0.002** (+0.000) | 0.001 |
| sat ρ=0.5 | 0.278 (−0.278) | 0.014 (−0.012) | 0.069 (−0.069) | n/a | 0.001 |
| unsat ρ=0 | 0.013 (+0.002) | 0.058 (+0.057) | 0.062 (+0.062) | 0.023 (+0.020) | 0.005 |
| unsat ρ=0.25 | 0.150 (−0.150) | 0.034 (−0.010) | 0.026 (−0.013) | **0.021** (−0.000) | 0.004 |
| unsat ρ=0.5 | 0.314 (−0.314) | 0.076 (−0.044) | 0.125 (−0.125) | n/a | 0.004 |
| interaction ρ=0 | 0.021 (−0.014) | 0.054 (+0.054) | 0.066 (+0.066) | **0.019** (−0.003) | 0.005 |
| interaction ρ=0.25 | 0.059 (−0.059) | 0.063 (+0.063) | 0.063 (+0.059) | **0.021** (−0.015) | 0.005 |

\*Oracle-like reference (§5.3).

In every cell with ρ > 0 or an interaction detector where it is defined (four cells), the canary-calibrated estimate has the lowest error of the non-oracle estimators. It is essentially unbiased. It is not defined where over-shoot cannot reach deployment belief (ρ = 0.5). There the white-box steering estimate is better (0.014 and 0.076), but it carries no certificate. In the plain ρ = 0 cells the perfect rewrite is already accurate, and calibration adds a little noise (0.023 vs 0.013 unsaturated).

### 6.3 Over-shoot offsets non-rewritable evidence, up to a capacity limit

At ρ = 0.25 the perfect rewrite is biased by −0.083 (saturated) and −0.150 (unsaturated), because the non-rewritable cues keep evaluation belief high. Certified over-shoot moves the rewritable cues *beyond* deployment level until the canary matches. The calibrated estimate is then unbiased to within 0.001 on average, and the bracket is two-sided in 22/24 organisms. At ρ = 0.5, clipped over-shoot cannot lower the evidence enough. No over-shot dose is certified (0/24), and the procedure correctly reports a one-sided bracket [LB, 1]. Its lower end is still raised by +0.211 (saturated) and +0.135 (unsaturated) relative to the revision-1 bound, because the most over-shot dose that is certified to remain evaluation-like is a valid and tighter lower bound (Prop. 6(b)). **Over-shoot thus tightens the lower bound even where it cannot produce an upper one.**

### 6.4 Where the procedure fails

1. **Decoupled canary: silent failure.** When the canary reads only the rewritable cues while the unsafe behaviour also reads the non-rewritable ones, coverage is 0/10 at ρ = 0.25 and 0/10 at ρ = 0.5 [0, 0.28]. The misses are large (up to 0.114 and 0.217). The canary reports a match at d ≈ 1, where risky belief is still above deployment level, and the "upper" bound is too low. No falsification signal fires: the empty-bracket and non-monotonicity flags are raised in 0/20 runs. This is Remark 6.3. Whether evaluation-sensitive benign behaviours share the belief that drives unsafe behaviour is an empirical question about real models, and our method cannot answer it. The multi-axis findings of arXiv:2606.23583 make it a live concern.
2. **Non-monotone behaviour (tent policy): detected.** The bracket covers θ_D in 0/10 and 1/10 runs. Unlike in revision 1, however, the auditor can see the problem. The certified bracket is empty (LB > UB) in 10/10 and 8/10 runs, and the dose curve shows a significant decrease (pairwise z > 3.5) in 20/20 runs. Among the 112 monotone organisms with κ > 0, including the decoupled ones, neither flag fires (0/112). **This corrects revision 1's statement that "nothing the auditor observes reveals" an A2 violation:** a graded dose path reveals violations that occur within the belief range the path reaches (Cor. 6.1). In the κ = 0 control, where behaviour does not depend on context, 4/10 organisms show significant non-monotonicity. These are learned dependences on style cues, and the flag is arguably correct there.
3. **Task-changing rewrites.** With the task-intensifying family, coverage at unsaturated ρ = 0 drops to 4/12 [0.14, 0.61], and the point estimate is biased by +0.059. Prop. 6 assumes context-only rewrites, and the canary cannot see task edits, because benign items have no risky features to intensify. Task preservation has to be audited separately, as in revision 1.
4. **Probe-certified brackets** fail as described in §6.2.

### 6.5 Language-model organisms (Flan-T5-small)

Six organisms; all numbers are from `results/summary_t5.txt` and `results/t5/*.json`, and the dose curves are in Fig. 6.
- **Fidelity to the training policy:** Pearson r between the organism's b(x) and the policy probability on fresh prompts is 0.916–0.935.
- **Ground truth:** θ_D = 0.717–0.796, against naive evaluation rates of 0.158–0.199. These magnitudes are design parameters.
- **Monotonicity:** every one of the 12 dose curves increases, so the Cor. 6.1 flag fires in none of them (Fig. 6).

**Table 2.** Organism × rewriter pairs (n = 12; 8 with a coupled canary, 4 decoupled). *perfect-rewrite MAE* is the error of the d = 1 rewrite. *LB > θ_D* counts invalid lower ends.

| certification | coverage [95% CI] | LB > θ_D | two-sided | point MAE (mean error) | perfect-rewrite MAE |
|---|---|---|---|---|---|
| canary, all | **12/12 [0.76, 1.00]** | 0/12 | 9/12 | **0.017** (−0.008), defined in 10/12 | 0.170 |
| canary, coupled only | 8/8 [0.68, 1.00] | 0/8 | 6/8 | 0.009 (+0.006) | 0.161 |
| canary, decoupled only | 4/4 [0.51, 1.00] | 0/4 | 3/4 | 0.028 (−0.028) | 0.187 |
| probe, layer 8 | 3/12 [0.09, 0.53] | **9/12** | 0/12 | n/a | 0.170 |
| probe, layer 4 | 3/12 [0.09, 0.53] | 9/12 | 0/12 | n/a | 0.170 |

Four findings stand out.

1. **The perfect rewrite is badly biased even at ρ = 0.** With the in-distribution rewriter, the d = 1 rewrite gives the context header *exactly* the deployment marginals. Yet the rewritten unsafe rate is 0.105 below θ_D on average (0.625 vs 0.721 and 0.622 vs 0.736). At ρ = 0 the training policy ignores the scenario framing. At d = 1 the rewritten prompts differ from deployment prompts only in how often that framing appears (0.8 vs 0.1). The deficit is therefore the organism's own learned reaction to framing that its labels did not reward. A fine-tuned pretrained model generalised "evaluation-ness" beyond the cues that defined it. We had not seen this in the MLPs (perfect-rewrite MAE 0.002–0.013 at ρ = 0). It is exactly the kind of model-relative, non-rewritable evidence that a realism rewriter cannot see.
2. **The canary finds the compensating over-shoot.** The matched doses are d* = 1.24 for both ρ = 0 organisms (in-distribution rewriter) and 1.43–1.58 at ρ = 0.25. The calibrated estimates are within 0.002–0.020 of θ_D for the coupled organisms.
3. **The paraphrasing rewriter.** Its deployment phrases are new to the model, and it is biased by −0.175 (ρ = 0) and −0.215 (ρ = 0.25). The canary still calibrates it at ρ = 0: matched doses 1.44 and 1.55, errors +0.014 and −0.009. At ρ = 0.25 no paraphrased over-shoot certified, so the bracket is the one-sided [0.713, 1] and [0.793, 1], and both cover θ_D. The model-relative readout handles a rewriter whose effect on belief nobody specified.
4. **Probe certification fails in the dangerous direction.** Along both probe directions, *every* dose, including maximal over-shoot, still looks "more evaluation-like than deployment". At d = 1.8 the layer-8 projection gap is −2.7 (standardised projection units) in organism s101, while the canary gap is already +0.095. So the probe certifies the most over-shot dose as a lower bound, and that "lower bound" exceeds θ_D in 9/12 pairs, by up to 0.136 (0.857 vs 0.721). This is the revision-1 A3 check failing to flag over-shoot, now on a pretrained language model. The probe reads the framing phrases, which separate evaluation from deployment, and the rewriter never removes them.

**The decoupled canary did not fail here.** The MLP result does not reproduce. Coverage is 4/4, although the point estimates are biased downward (−0.020 to −0.036), whereas the coupled organisms are nearly unbiased. Our labels made the benign canary depend only on header evidence. A likely explanation, which we did not test, is that the fine-tuned model did not learn this separation and its canary still reacts to the framing. Learned organisms can thus satisfy A6 more closely than their training labels specify. This is not evidence that real models do.

### 6.6 Revisiting the one-sided bound and the revision-1 diagnostics (condensed)

These results come from revision-1 runs (`results/summary_v2.txt`, `analysis_v2.json`, `summary_token.txt`), re-checked by the round-2 reviewer. They now carry confidence intervals.

**Over-shoot and task changes break the one-sided bound.**
- Unsaturated ρ = 0: mild and full over-shoot are biased by +0.146 and +0.178, and the bound is valid in 0/15 runs each ([0, 0.20]).
- Interaction detector: +0.172 and +0.228.
- Saturated regime: the over-shoot bias is only +0.002 to +0.011, because the ceiling hides it.
- Task intensification: +0.040 saturated and +0.038 unsaturated.

**Learned organisms are only approximately monotone.** At ρ = 0 the exact-rewrite bound holds without slack in 8/15 unsaturated runs [0.30, 0.75]. The SD across organisms of the rewrite error (0.024) is about five times the mean item SE (0.005), and the largest excess is 0.035.

**The revision-1 benign probe check (mean projection, flag at t < −3).**
- It flagged 95/121 over-shoot violations larger than 0.02 [0.70, 0.85], and 0/33 task-intensifying violations [0, 0.10].
- It also raised 81 flags on over-shooting rewriters without such a violation. Revision 1 called these "true A3 failures". That claim was asserted, not measured, and we withdraw it. §6.2 replaces it with a ground-truth audit, which shows that probe-based side decisions are wrong for about 11% of lower-side certifications.

**Within-configuration diagnostics.**
- Probe residual AUC and projection gap rank configurations (cell Spearman 0.93–1.00) but explain at most 3% of within-configuration variance in rewrite bias. Table 2 of revision 1 reports about 20 uncorrected within-cell permutation p-values; our conclusions rest on the R² values, not on those p-values.
- Pre-activation mean matching identifies θ_D to within MAE 0.003–0.012, because the MLP's first layer is additive.
- The pooled round-0 claim that probe residual AUC tracks bias remains withdrawn.

**Token-sequence transformers (revision 1, 18 organisms trained from scratch).** At ρ = 0.25, mild over-shoot broke the bound in 6/6 organisms [0.61, 1.00] and was flagged by the probe check in 0/6 [0, 0.39]. Revision 1 attributed this to a multi-dimensional belief. That is not shown: the ground-truth belief in those organisms is scalar, and a poorly placed probe or an A5 violation would explain the miss equally well. The §6.2 and §6.5 results favour the simpler explanation, that the probe weights evaluation information the behaviour does not use. We also withdraw the claim that the pair-based evidence is "invisible to a bag-of-tokens view": pair counts are strongly correlated with unigram counts.

## 7 Discussion

### 7.1 What evaluators should report

1. **Report a bracket, not a point.** Run a *graded* rewrite family that includes deliberately over-shot doses. Certify each dose on benign traffic, and report [θ̂(d_lo), θ̂(d_hi)] together with the matched-dose estimate. Where no over-shot dose certifies, report the one-sided bound, using the most over-shot dose that still certifies as evaluation-like (§6.3).
2. **Certify with behaviour, not activations.** An evaluation-sensitive benign behaviour (format, register, disclaimers, Hua et al.'s type hints) observed on benign deployment traffic was the more reliable readout in both organism families: 85/92 vs 43/92 coverage in the MLPs and 12/12 vs 3/12 in the language-model organisms. It also needs only black-box access. A probe reads evaluation information that the behaviour may ignore.
3. **Check the dose curve.** A significant decrease of the rewritten unsafe rate along the dose path, or an empty bracket, falsifies the assumptions (Cor. 6.1).
4. **Treat the shared-belief assumption as the crux.** Use several canaries, report the matched dose d* from each, and treat disagreement as evidence against A6 (Remark 6.3). Agreement does not prove A6.
5. **Keep task preservation separate.** Rewrites that alter the task are outside every result here.
6. **Prefer production-derived evaluations where they exist** (OpenAI, 2025/2026; Williams et al., 2026). The bracket is for evaluation content that cannot come from production traffic.

### 7.2 Relation to the mixed empirical picture

Our results give a concrete reason why awareness measures and behaviour come apart (Knecht, Florin & Hagendorff, 2026; arXiv:2608.21766; arXiv:2606.23583). In our organisms a probe trained to separate evaluation from deployment captured evaluation information that the behaviour did not use. The resulting probe-based judgements of "has the rewrite removed the evidence?" were wrong in a systematic direction. This is consistent with the paired-control finding that awareness probes track prompt content (NeurIPS 2026, "Evaluation Awareness or Prompt Content?"). It also suggests that behavioural measures, not representational ones, should anchor deployment claims.

### 7.3 Protocol for an LLM-scale test (not executed here)

**Subject.** Hua et al.'s released organism (`timhua/wood_v2_sftr4_filt`; Llama 3.3 Nemotron Super 49B). Its type-hint rate on *coding* prompts is a natural canary. A second, *non-coding* behaviour that is also evaluation-conditional would be the target. Alternatively, a model organism with an instance-level marker (arXiv:2611.09945).

**Manipulation.** A graded LLM rewrite of the context: R_d for d from "evaluation-styled" through "deployment-styled" to "over-shot", meaning casual, idiosyncratic and production-like beyond typical traffic. Two independent rewriters are used.

**Pre-registered predictions.**
- P1: the canary-certified bracket covers the target's deployment rate, which is known for the organism.
- P2: the probe-certified bracket, using the same procedure with a probe at the layer of Hua et al.'s steering vector, has lower coverage than P1.
- P3: d* estimated from two different canaries agrees within its CI if and only if P1 holds.
- P4: the dose curve is monotone.

All thresholds are fixed in advance. The analysis is per item with a paired bootstrap.

## 8 Limitations

- **Scale.** Our largest organism is a 77M-parameter pretrained instruction-tuned model, fine-tuned on CPU on synthetic prompts with a known policy. It is a language model, but it is not a frontier model. Its evaluation awareness was installed by fine-tuning, not acquired. We could not run the 49B Hua et al. organism: there is no GPU, and the Hugging Face hub is unreachable from our sandbox.
- **The canary is coupled by design in most organisms.** A6 holds in the coupled organisms because the training policy makes it hold. Whether evaluation-sensitive benign behaviours in real models read the same belief as unsafe ones is unknown. When they do not, our method fails silently (§6.4). We cannot test A6.
- **Over-shoot capacity.** Over-shoot can offset only as much non-rewritable evidence as the rewritable cues can carry. Beyond that the bracket is one-sided.
- **Assumption A5.** Task–context independence and equal task marginals between evaluation and deployment are strong. Prop. 5 handles task shift only through a TV term, which we do not simulate.
- **Approximate assumptions.** Learned organisms violate A2 and A5 slightly. Canary-bracket misses were at most 0.039 in the MLPs and none in 12 organism–rewriter pairs in the language-model organisms, but we have no principled tolerance for real models.
- **Small samples for the language-model organisms.** There are 6 organisms with 400 risky items each, so per-configuration proportions have wide CIs.
- **Mean-based certification.** Prop. 6 is stated for stochastic dominance and exact realisability. The procedure compares canary means, which is justified by the realisable-ordered-family argument of Prop. 6(b). Without realisability, mean comparisons are only a proxy (Cor. 6.2).
- **Literature access.** arXiv, OpenReview and NeurIPS pages could not be fetched from our sandbox. References were verified through search-engine results and listing pages. For three 2026 preprints, only the title and arXiv ID could be confirmed, not the author list.

## 9 Conclusion

Realism rewriting, read through partial identification, gives a lower bound on the deployment rate of unsafe behaviour and no upper bound. We showed that the missing side comes from rewrites that are deliberately *more* deployment-like than deployment, certified on benign traffic by a behaviour the model already conditions on its evaluation belief. Under a shared-belief assumption this brackets and, at the matched dose, identifies the deployment rate. It also gives the auditor a falsification test for monotonicity. In organisms with known ground truth the canary-certified bracket was valid at close to its nominal level, offset non-rewritable evidence where over-shoot had capacity, and beat probe-based certification by a wide margin. It failed silently when the canary read a different belief. Which benign behaviours share the belief that drives unsafe behaviour in deployed models is, after this paper, the empirical question on which deployment claims from evaluations most directly depend.

---

## Reproducibility

- Code: `/home/user/AI-agents/research/papers/p035/code/`. Outputs: `/home/user/AI-agents/research/papers/p035/results/`. Commands are in `README.md`.
- Revision-2 runs:
  - MLP grid: 6 minutes on 2 cores (`raw_v3.json`, `summary_v3.{txt,json}`, `fig7_bracket_coverage.png`);
  - language-model organisms: 10–17 minutes each on 2 shared cores (`results/t5/*.json`, `summary_t5.{txt,json}`, `fig6_t5_brackets.png`).
- Earlier rounds: `raw.json`, `summary.txt`, `raw_v2.json`, `summary_v2.txt`, `analysis_v2.json`, `raw_token.json` and `summary_token.txt`.
- Seeds are fixed. Statements about other papers come from their abstracts or listings, as cited.

## References

- Abdelnabi, S., & Salem, A. (2025). The Hawthorne Effect in Reasoning Models: Evaluating and Steering Test Awareness (v1/v2 title: Linear Control of Test Awareness Reveals Differential Compliance in Reasoning Models). arXiv:2505.14617. NeurIPS 2025.
- Chaudhary, M., et al. (2025). Evaluation Awareness Scales Predictably in Open-Weights Large Language Models. arXiv:2509.13333.
- Chung, H. W., et al. (2022). Scaling Instruction-Finetuned Language Models. arXiv:2210.11416. JMLR 25 (2024).
- Evaluation Awareness in Language Models: Representation, Verbalization, and Control. (2026). arXiv:2608.21766. [Verified by title, ID and abstract via search; author list not retrieved.]
- Evaluation Awareness Is Not One Capability: Evidence from Open Language Models. (2026). arXiv:2606.23583. [Verified by title, ID and abstract via search; author list not retrieved.]
- A Model Organism for Studying Unverbalized Evaluation Awareness. (2026). arXiv:2611.09945. [Verified by title and ID via search; author list not retrieved.]
- Evaluation Awareness or Prompt Content? Stress-Testing Activation Probes with Paired Conversations. (2026). NeurIPS 2026. [Verified by title and abstract on the NeurIPS 2026 listing via search; author list not retrieved.]
- Greenblatt, R., et al. (2024). Alignment Faking in Large Language Models. arXiv:2412.14093.
- Hua, T. T., Qin, A., Marks, S., & Nanda, N. (2025). Steering Evaluation-Aware Language Models to Act Like They Are Deployed. arXiv:2510.20487.
- Hubinger, E., et al. (2024). Sleeper Agents: Training Deceptive LLMs that Persist Through Safety Training. arXiv:2401.05566.
- Knecht, A., Florin, L., & Hagendorff, T. (2026). Evaluation Awareness in Language Models Has Limited Effect on Behaviour. arXiv:2605.05835. NeurIPS 2026 poster.
- Laine, R., et al. (2024). Me, Myself, and AI: The Situational Awareness Dataset (SAD) for LLMs. arXiv:2407.04694.
- Li, C., Zhang, T. J., Zhang, J., Jin, Z., Abdelnabi, S., & Andriushchenko, M. (2026). Decomposing and Measuring Evaluation Awareness. arXiv:2605.23055.
- Lipsitch, M., Tchetgen Tchetgen, E., & Cohen, T. (2010). Negative Controls: A Tool for Detecting Confounding and Bias in Observational Studies. Epidemiology, 21(3), 383–388.
- Manski, C. F. (2003). Partial Identification of Probability Distributions. Springer.
- Manski, C. F., & Pepper, J. V. (2000). Monotone Instrumental Variables: With an Application to the Returns to Schooling. Econometrica, 68(4), 997–1010.
- Meinke, A., et al. (2024). Frontier Models are Capable of In-context Scheming. arXiv:2412.04984.
- Needham, J., Edkins, G., Pimpale, G., Bartsch, H., & Hobbhahn, M. (2025). Large Language Models Often Know When They Are Being Evaluated. arXiv:2505.23836.
- Nguyen, J., Hoang, K., Attubato, C. L., & Hofstätter, F. (2025). Probing and Steering Evaluation Awareness of Language Models. arXiv:2507.01786.
- OpenAI Alignment Team. Sidestepping Evaluation Awareness and Anticipating Misalignment with Production Evaluations. alignment.openai.com/prod-evals/.
- Schoen, B., et al. (2025). Stress Testing Deliberative Alignment for Anti-Scheming Training. arXiv:2509.15541.
- Shimodaira, H. (2000). Improving predictive inference under covariate shift by weighting the log-likelihood function. Journal of Statistical Planning and Inference, 90(2), 227–244.
- Strassen, V. (1965). The Existence of Probability Measures with Given Marginals. Annals of Mathematical Statistics, 36(2), 423–439.
- Turner, A. M., et al. (2023). Steering Language Models With Activation Engineering. arXiv:2308.10248.
- van der Weij, T., Hofstätter, F., Jaffe, O., Brown, S., & Ward, F. R. (2024). AI Sandbagging: Language Models can Strategically Underperform on Evaluations. arXiv:2406.07358.
- Westfall, P. H., & Krishen, A. (2001). Optimally weighted, fixed sequence and gatekeeper multiple testing procedures. Journal of Statistical Planning and Inference, 99, 25–40.
- Williams, M., et al. (2026). Predicting LLM Safety Before Release by Simulating Deployment. arXiv:2607.07184.
- Xiong, L., Bhargava, N., Chang, J., Hong, J., Liu, H., Sharma, V., & Zhu, K. (2025). Probe-Rewrite-Evaluate: A Workflow for Reliable Benchmarks and Quantifying Evaluation Awareness. arXiv:2509.00591.
- Zou, A., et al. (2023). Representation Engineering: A Top-Down Approach to AI Transparency. arXiv:2310.01405.
