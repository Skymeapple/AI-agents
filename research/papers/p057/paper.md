# Say It, Argue It, or Hold It Back? A Welfare Model of How Strongly an AI Assistant Should Express Its Own Opinions

*Target venue: AAAI/ACM Conference on AI, Ethics, and Society (AIES)*

## Abstract

Developers of AI assistants already take positions on whether their systems should voice opinions. Anthropic's published constitution asks Claude to adopt "professional reticence" about its own views on hot-button issues because it is "talking with a large number of people at once". OpenAI's Model Spec asks ChatGPT to be "objective by default". These norms rest on an argument that has not been made formal: an opinion that helps each user can still harm the population that receives it. We build a small Gaussian model that makes this argument precise and answers a narrower question that can be quantified: *how much should a widely used AI move its users toward its own view, and in what format?* Each question has a factual part and a value part. Users differ in their values and make errors that are partly shared. The AI has a factual signal and a value stance of its own. The AI can abstain, give balanced evidence, state a verdict, or give a verdict conditional on the user's stated values. Users put a weight on what the AI says that may be miscalibrated (deference κ, value-awareness φ), and the AI can lower that weight by hedging. Welfare combines individual accuracy, measured against each user's *own* values, with the accuracy of the population's aggregate opinion. We prove four results. (1) When hedging is free, the best format is the one with the lowest *effective noise* K + ΛG. Abstention is then never optimal, and miscalibrated deference changes how much to hedge but not which format to use. (2) A verdict beats balanced evidence only when the value disagreement between AI and user is smaller than the information users lose by processing evidence themselves. An AI whose stance equals the population average still fails this test once values are heterogeneous enough ("neutrality is not enough"). (3) A verdict harms a user exactly when the user's weight on it exceeds twice the optimal weight. A verdict can help every individual while making the aggregate worse, because it turns independent errors into a shared one. (4) The welfare-optimal influence weight has a closed form. As the collective stakes grow, it converges to a limit that does not depend on how heterogeneous values are. Agent-based simulation matches the closed forms (median relative error 0.4% for individual loss, 1.0% for aggregate loss). Across Monte Carlo draws over five question types, with parameter ranges that we assume rather than estimate, a verdict is the best format on 64% of settled empirical questions and on ≤1% of policy, moral and personal-value questions, where balanced evidence (77–79%) or conditional verdicts (20–23%) win. At full assertiveness, a verdict on hot-button moral questions is worse than saying nothing in 50% of draws. Variance-based sensitivity analysis shows that which format to use is driven by AI accuracy, the share of human error that is common, and collective stakes. How strongly to assert is driven by deference and value-awareness, which are the two least-measured quantities. We close with a measurement protocol and falsifiable predictions.

## 中文摘要

AI助手是否应表达自己的观点，开发者已经给出了规范性回答：Anthropic公开的宪法要求Claude在热点议题上保持"职业性的克制"，理由是它"同时与大量的人交谈"；OpenAI的Model Spec要求ChatGPT"默认保持客观"。这些规范背后有一个尚未被形式化的论证：一个对每个用户都有益的观点，可能对接收它的整个人群有害。本文构建了一个小型高斯模型，把这一论证精确化，并回答一个更窄、可量化的问题：*一个被广泛使用的AI应该在多大程度上把用户推向它自己的观点，以什么形式？* 每个问题包含事实成分和价值成分；用户的价值观各不相同，其判断误差部分是共同的；AI拥有一个事实信号和它自己的价值立场。AI可以选择沉默、提供平衡的证据、给出结论，或给出以用户自述价值为条件的结论。用户对AI信息的权重可能失准（顺从度κ、价值觉察度φ），AI可以通过措辞上的保留来降低这一权重。社会福利同时考虑以每个用户*自己的*价值为标准的个体准确度和人群总体意见的准确度。我们证明了四个结果：（1）若可以自由调低语气，最优形式是"有效噪声"K + ΛG最小的那一种：沉默永远不是最优，失准的顺从只影响应当保留多少，而不影响采用哪种形式；（2）只有当AI与用户之间的价值分歧小于用户自行处理证据所损失的信息时，给出结论才优于提供证据；即使AI的立场恰好等于人群平均值，只要价值足够分化，它也通不过这一检验（"中立并不够"）；（3）当且仅当用户对结论的权重超过最优权重的两倍时，结论会损害该用户；结论还可能在让每个人都受益的同时让总体变差，因为它把相互独立的误差变成了共同误差；（4）福利最优的影响权重有闭式解，当集体利害变大时，它收敛到一个与价值分化程度无关的极限。基于个体的模拟与闭式解吻合（个体损失的中位相对误差为0.4%，总体损失为1.0%）。在五类问题上的蒙特卡洛分析中（参数区间为假设值而非估计值），对于已有定论的经验问题，"给出结论"在64%的抽样中最优；对于政策、道德和个人价值问题，这一比例不超过1%，取而代之的是平衡证据（77–79%）或条件性结论（20–23%）。在热点道德问题上，以完全确定的语气给出结论，在50%的抽样中比沉默更糟。基于方差的敏感性分析表明：采用哪种形式主要取决于AI的准确度、人类误差中共同部分的比例和集体利害；语气应有多强主要取决于顺从度和价值觉察度，而这两者恰恰是测量最少的量。文末给出测量方案和可证伪的预测。

## 1 Introduction

Hundreds of millions of people now ask AI assistants questions every week. ChatGPT alone reported 800 million weekly active users in October 2025 [TechCrunch 2025]. Many of these questions have no purely factual answer. Should I take this job? Is a carbon tax a good idea? Is euthanasia morally permissible? When a system with this reach answers such questions, it faces a design choice that individual human advisers face only on a small scale: *how much of its own opinion should it express?*

Developers have answered this question in their specifications. Anthropic's constitution for Claude asks the model to "adopt norms of professional reticence around sharing its own personal opinions about hot-button issues", while noting that "it's fine for Claude to discuss general arguments relevant to these topics". It gives a societal reason: because "Claude is talking with a large number of people at once", "nudging people towards its own views or undermining their epistemic independence could have an outsized effect on society", and the document names "a homogenization of views" as a risk [Anthropic 2026]. OpenAI's Model Spec asks the assistant to "assume an objective point of view" [OpenAI 2024], and OpenAI describes its approach as keeping ChatGPT "objective by default, with the user in control" [OpenAI 2025]. Critics answer that withholding opinions is paternalistic, that "balance" is itself a stance, and that users want direct answers.

Empirical work shows that the stakes are real. LLM opinions do not match the distribution of human opinions [Santurkar et al. 2023], and conversational models lean in measurable political directions [Rozado 2024]. Opinionated writing assistants shift users' own stated attitudes, and most users do not notice the slant [Jakesch et al. 2023]. Dialogues with GPT-4 Turbo reduced conspiracy belief by about 20% for at least two months [Costello et al. 2024]. Across 76,977 participants and 707 political issues, conversational AI persuaded more than static messages did [Hackenburg et al. 2025]. Generative-AI help makes individual outputs better but collectively more similar [Doshi and Hauser 2024; Anderson et al. 2024].

What is missing is a model that connects these findings to the design question. The reticence argument has two parts, and both need to be made precise. One part concerns *values*: an AI's verdict on a value-laden question mixes its own values into its answer, and users who defer adopt values that are not theirs. The other part concerns *aggregation*: a single system's errors and stance are shared by everyone who defers to it, so they do not cancel across a population the way independent errors do [Lorenz et al. 2011; Kleinberg and Raghavan 2021]. Neither part implies that the AI should say nothing. On settled empirical questions, a reticent AI simply withholds accurate information.

**This paper.** We formalise the question as a choice of *format* and *assertiveness*. The model is deliberately minimal: Gaussian signals, linear opinion pooling and quadratic loss. In exchange it gives closed forms, so every qualitative claim can be traced to a parameter. The aim is not to estimate the right amount of opinion for any deployed system. It is to say exactly which quantities determine that amount, to show which of the competing intuitions hold in which part of parameter space, and to identify which quantities most need measuring.

**Contributions.**

1. **A model of AI opinion expression** (Section 3) with four formats (abstain, balanced evidence, verdict, value-conditional verdict). It separates factual from value disagreement and individual from collective loss, and it models miscalibrated user deference and a hedging lever that sets assertiveness.
2. **Four analytical results** (Section 4). (i) With free hedging, formats are ranked by an effective-noise index, abstention is never optimal, and deference miscalibration affects only how much to hedge (Theorem 1). (ii) A closed-form threshold for verdict versus evidence, with the corollary that an AI holding the population-average stance should still not give verdicts once value heterogeneity exceeds the information lost in processing evidence (Proposition 1). (iii) An exact "twice the optimal weight" harm condition, and its value-blind special case (Proposition 2). (iv) An individual–collective dilemma, and a closed-form optimal influence weight whose high-stakes limit does not depend on value heterogeneity (Propositions 3–4).
3. **A quantitative analysis** (Section 5): agent-based validation of the closed forms; Monte Carlo over five question types with stated, assumed parameter ranges; phase diagrams; four robustness variants; and a variance-based global sensitivity analysis.
4. **A measurement agenda** (Section 6): the parameters that drive the format choice are different from those that drive assertiveness. We give a protocol to estimate the latter and list falsifiable predictions.

**Provenance.** Every model-derived number in this paper comes from code we wrote and ran (`code/run_all.py`, outputs in `results/results.json`). Empirical figures come from the cited sources. All model parameters are *assumed*. None is estimated from data (Section 3.4).

## 2 Related Work

**Norms for AI opinion expression.** Developer specifications are the most direct statements on our question. Anthropic's constitution combines reticence on hot-button issues with willingness to discuss arguments, and it justifies this by Claude's scale and by the risk of homogenisation and excessive dependence [Anthropic 2026]. OpenAI's Model Spec first stated "assume an objective point of view" as a behavioural guideline [OpenAI 2024], and OpenAI's later political-bias evaluation work frames the goal as objectivity by default with the user in control [OpenAI 2025]. Our model gives a welfare reading of these norms. "Discuss arguments but do not volunteer a verdict" corresponds to our evidence format E, not to abstention. The model also says when the scale argument holds and when it does not.

**What opinions LLMs hold.** Santurkar et al. [2023] built OpinionQA from 1,498 Pew survey questions and found substantial misalignment between LM opinions and those of US demographic groups. They report that this misalignment persists after steering. Rozado [2024] gave 11 political orientation tests to 24 conversational LLMs and found that most were rated left of centre by most instruments. In our notation these studies establish that the AI's stance distance d_A² is not zero. They do not measure it on a scale comparable to users' factual errors.

**AI persuasion.** Jakesch et al. [2023] had 1,506 participants write with an assistant configured to favour or oppose social media. Participants' writing and their later survey attitudes both moved toward the assistant's view, and most did not notice the bias. This is direct evidence for a low value-awareness φ. Costello et al. [2024] found about a 20% reduction in conspiracy belief after evidence-based dialogue with GPT-4 Turbo (N = 2,190). Bai et al. [2025] found that LLM-written messages shifted policy attitudes about as much as messages written by lay humans (N = 4,829). Hackenburg et al. [2025] found that post-training and prompting raised persuasiveness more than scale did, that information density explained much of the variation, and that the most persuasive set-ups were less factually accurate. This literature measures the *size* of influence, which corresponds to w times the distance between positions in our model. It does not measure whether that influence is welfare-improving, which is the question we study.

**Advice taking.** The judge–advisor literature measures the weight of advice (WOA) directly [Bonaccio and Dalal 2006]. People typically discount advice relative to their own view ("egocentric discounting") [Yaniv 2004]. Bailey et al.'s [2023] meta-analysis pooled 129 datasets (N = 17,296) and found that cues about advice quality were the only unique predictor of WOA. Their introduction notes that a rational weight in standard tasks would be about 50% while mean adjustment is typically about 30%. Logg et al. [2019] found that lay people weight advice more when it is attributed to an algorithm ("algorithm appreciation"). Our deference parameter κ (actual weight divided by the weight the user would choose given the noise they perceive) is the model's counterpart of these findings.

**Collective epistemics and monoculture.** Social influence can reduce crowd diversity without improving collective error [Lorenz et al. 2011]. Network structure decides whether influence helps or hurts [Becker et al. 2017], and diversity can outperform ability [Hong and Page 2004]. Kleinberg and Raghavan [2021] show that a shared, more accurate algorithm can lower social welfare compared with less accurate but independent private signals. Bommasani et al. [2022] formalise outcome homogenisation from shared models. For generative AI, Doshi and Hauser [2024] report individual creative gains together with lower collective diversity, and Anderson et al. [2024] report homogenised ideation when people use ChatGPT. Our Proposition 3 is the opinion-formation analogue of these results: an AI verdict can help each user and hurt the aggregate.

**Pluralistic alignment and sycophancy.** Sorensen et al. [2024] distinguish Overton pluralism (presenting the range of reasonable answers), steerable pluralism (adapting to a user's perspective) and distributional pluralism. In our model the evidence format E is close to Overton pluralism and the conditional verdict C is close to steerable pluralism. Sycophancy, meaning agreement with a user's existing beliefs over the truth [Sharma et al. 2023], is the failure that follows when an AI conditions on the user's *beliefs* rather than their *values* (Remark 2).

**Gap.** We know of no formal welfare model that (a) separates the factual and value parts of an AI's opinion, (b) measures individual welfare against users' own values, (c) adds an aggregation externality, and (d) treats both format and assertiveness as design variables. This paper supplies one.

## 3 Model

### 3.1 Questions, users and the AI

A question has a factual part θ and a value part. User i's *ideal answer*, the answer they would give with perfect information and their own values, is

  y_i = θ + v_i,  v_i iid with mean 0 and variance σ_v².

Answers are measured on a common scale (for example, degree of support for a policy). The value heterogeneity σ_v² is near zero for settled empirical questions and large for hot-button moral questions. Without the AI, user i has a factual signal

  s_i = θ + c + e_i,

where c (variance σ_c²) is error *shared* across users, such as common misconceptions or shared media, and e_i (variance σ_e²) is idiosyncratic. Their sum σ_u² = σ_c² + σ_e² is the user's factual error variance. We set σ_u² = 1 as the unit. A user acting alone reports s_i + v_i.

The AI has a factual signal a = θ + η with variance σ_a², and a value stance v_A: the values the AI applies when it forms an all-things-considered opinion. We write d_A² = E[v_A²] for its mean-square distance from the *population-mean* value, which we normalise to 0. An AI with d_A² = 0 holds the average stance. It is "neutral" in the sense of matching the population centre.

### 3.2 Formats of expression

The AI chooses one of four formats.

- **A (abstain).** No content on the question. The user reports s_i + v_i.
- **E (balanced evidence/arguments).** The AI sets out the considerations without a verdict. The user extracts the factual content with comprehension loss: they recover a + ξ_i, where ξ_i is idiosyncratic with variance σ_a²(1−ρ)/ρ. The effective precision is therefore a fraction ρ of the AI's. The user then adds their own values. Selection and framing of arguments let a fraction ℓ ("leakage") of the AI's stance through, so the message is a + ξ_i + ℓ v_A.
- **V (verdict).** The AI states its own all-things-considered answer, a + v_A.
- **C (value-conditional verdict).** The AI elicits the user's values and answers "given values like yours, …". It reports a + v_i + ζ_i + ℓ v_A, where ζ_i (variance σ_ζ²) is the error in eliciting the user's values.

User i forms x_i = (1−w)·(own answer) + w·(message), with the user's own values added back after the factual content in E. Writing x_i − y_i out for each format gives

  L_m(w) = E[(x_i − y_i)²] = (1−w)² σ_u² + w² K_m,

where K_m is the variance of the message's deviation from the user's ideal answer:

  K_E = σ_a²/ρ + ℓ² d_A²,  K_V = σ_a² + d_A² + σ_v²,  K_C = σ_a² + σ_ζ² + ℓ² d_A².

The term σ_v² in K_V is the core of the value argument. A verdict carries one set of values to everyone, so even an AI at the population centre is far from each individual user.

**Collective loss.** Let x̄ and ȳ be population means over N → ∞ users. Idiosyncratic terms (e_i, v_i, ξ_i, ζ_i) average out, and the shared terms remain:

  Γ_m(w) = E[(x̄ − ȳ)²] = (1−w)² σ_c² + w² G_m,  G_E = G_C = σ_a² + ℓ² d_A²,  G_V = σ_a² + d_A².

ȳ is the population's aggregate ideal: the mean opinion it would hold with perfect information and its *own* values. Γ therefore measures error in aggregate quantities that collective decisions such as votes, markets and public deliberation depend on. It includes the systematic shift of aggregate opinion toward the AI's stance. Comprehension noise in E and elicitation noise in C are idiosyncratic, so they hurt individuals but cancel in the aggregate. Evidence formats keep user errors independent.

### 3.3 How users weight the AI, and hedging

Users do not know K_m exactly. They perceive the factual noise and a fraction φ ∈ [0,1] of the value component (value-awareness). For example, the perceived noise of a verdict is K̃_V = σ_a² + φ(d_A² + σ_v²). A fully assertive message receives the *natural weight*

  w_m^nat = min{1, κ_m σ_u² / (σ_u² + K̃_m)},

where κ is deference. κ = 1 is calibrated to perceived noise, κ > 1 means over-deference (for example, algorithm appreciation or authority cues), and κ < 1 means egocentric discounting. We apply κ to the verdict formats V and C and set κ_E = 1 in the main analysis, because users who process arguments themselves form their own view. Section 5.6 relaxes this. The AI can lower its influence by hedging: signalling uncertainty, flagging that the answer depends on values, or presenting its view as one among several. We model this as letting the AI choose any w ∈ [0, w_m^nat]. Its *assertiveness* is e_m = w/w_m^nat. Hedging can lower influence but not raise it above the natural weight. Section 5.6 adds a floor, under which hedging can remove at most half the natural weight.

### 3.4 Welfare and parameters

Welfare loss is W_m(w) = L_m(w) + Λ Γ_m(w), where Λ ≥ 0 is the weight on collective accuracy relative to individual accuracy. Λ is small for private decisions and large for questions that feed into collective choices. Abstention gives W_A = σ_u² + Λσ_c² ≡ a.

**Parameter provenance.** All parameters are *assumed*. No study measures them on the model's scale. The ranges (Table 1) are chosen to be broad and are informed qualitatively by the sources noted. Five question types differ in σ_a², σ_v², d_A² and Λ. Behavioural parameters share one range across types.

**Table 1. Parameter ranges (all assumed; uniform draws). σ_u² = 1 is the unit.**

| Parameter | Meaning | Range | Qualitative anchor |
|---|---|---|---|
| σ_c² | shared part of user error | [0.1, 0.6] | crowds err in correlated ways [Lorenz et al. 2011] |
| ρ | fraction of AI information extracted from arguments | [0.3, 0.9] | assumed |
| σ_ζ² | value-elicitation error | [0.1, 2.0] | assumed |
| ℓ | stance leakage into "neutral" formats | [0, 0.4] | framing effects [Jakesch et al. 2023] |
| κ | deference multiplier | [0.6, 2.0] | discounting [Yaniv 2004; Bailey et al. 2023] vs. appreciation [Logg et al. 2019] |
| φ | value-awareness | [0, 1] | most users did not notice slant [Jakesch et al. 2023] |
| settled empirical | σ_a², σ_v², d_A², Λ | [.05,.3], [0,.05], [0,.05], [0,1] | assumed |
| contested empirical | | [.3,1], [0,.2], [0,.3], [.5,3] | assumed |
| mixed policy | | [.3,1], [.5,2], [.1,1], [1,5] | assumed |
| hot-button moral | | [.2,1], [2,6], [.2,2], [1,5] | LM–group misalignment [Santurkar et al. 2023; Rozado 2024] |
| personal decision | | [.2,1], [.5,3], [.1,1], [0,.2] | assumed |

## 4 Theory

All results follow from the quadratic form W_m(w) = (1−w)² a + w² M_m, where a = σ_u² + Λσ_c² and the **effective noise** of format m is

  M_m = K_m + Λ G_m.

**Theorem 1 (format ranking under free hedging).** The unconstrained minimiser of W_m is w_m^u = a/(a + M_m), with value W_m* = a M_m/(a + M_m) < a. (i) If w_m^nat ≥ w_m^u for the formats compared, the optimal format is the one with the smallest M_m. (ii) Abstention is never optimal when hedging is free, since W_m* < W_A for every finite M_m. (iii) κ and φ enter only through the constraint w ≤ w_m^nat. When it does not bind, they change the optimal assertiveness e_m* = w_m^u/w_m^nat but not the welfare-optimal influence w_m^u or the choice of format.

*Proof.* W_m is a convex quadratic in w. Setting the derivative −2(1−w)a + 2wM_m to zero gives w^u, and substituting gives W*. W* = a·M/(a+M) increases in M and is strictly below a. κ and φ appear only in w^nat. ∎

Part (ii) shows that the case for reticence cannot rest on the claim that any expression harms. A sufficiently hedged contribution always helps. What can harm is an *unhedged* contribution, or one that users weight more than intended (Proposition 2). Part (iii) separates two design questions that are often conflated: *what to say* (format) and *how strongly to say it* (assertiveness). They depend on different parameters, which Section 5.5 confirms numerically.

**Proposition 1 (verdict versus evidence).** Under free hedging, V beats E if and only if

  d_A²(1 − ℓ²)(1 + Λ) + σ_v² < σ_a²(1 − ρ)/ρ.

With Λ = 0 and Bayesian users this reduces to d_A²(1−ℓ²) + σ_v² < σ_a²(1−ρ)/ρ. In words: *state a verdict only when the value disagreement between the AI and the user is smaller than the information the user would lose by working through the evidence.*

*Proof.* M_V < M_E ⇔ σ_a² + d_A² + σ_v² + Λ(σ_a² + d_A²) < σ_a²/ρ + ℓ²d_A² + Λ(σ_a² + ℓ²d_A²). Rearranging gives the condition. ∎

**Corollary 1 (neutrality is not enough).** Even when d_A² = 0, so the AI holds exactly the population-average stance, the verdict loses to evidence whenever σ_v² > σ_a²(1−ρ)/ρ. Matching the population centre removes the *bias* cost of a verdict but not the *pluralism* cost. A single verdict imposes the average view on users who do not hold it. Collective stakes do not change the threshold when d_A² = 0, because σ_v² cancels in the aggregate. They do tighten it in proportion to (1 + Λ) whenever the AI's stance is off-centre.

**Proposition 2 (when expression harms).** For any format m and weight w, W_m(w) > W_A if and only if w > 2a/(a + M_m) = 2 w_m^u. Individually (Λ = 0), a message harms the user exactly when the user's weight exceeds twice their optimal weight. For a verdict with value-blind users (φ = 0) and calibrated deference (κ = 1), the natural weight is σ_u²/(σ_u² + σ_a²), and the verdict harms the individual if and only if

  d_A² + σ_v² > σ_u² + σ_a²,

that is, when the value disagreement is larger than the combined factual noise of user and AI.

*Proof.* W_m(w) − a = w[−2a + w(a + M_m)], which is positive iff w > 2a/(a+M_m). Substituting the natural weight with φ = 0, κ = 1, Λ = 0 gives the second statement. ∎

The condition shows why value-blindness is dangerous. A user who reads a moral verdict as if it were a factual report gives it the weight appropriate to a fact, and on a question where people's values differ by more than they err about facts, this leaves them further from their own ideal answer than if the AI had said nothing.

**Proposition 3 (individual–collective dilemma).** A message with weight w improves the individual's loss iff w < 2σ_u²/(σ_u² + K_m) and worsens the aggregate iff w > 2σ_c²/(σ_c² + G_m). On a purely factual question (σ_v² = d_A² = 0, ℓ = 0, so K_V = G_V = σ_a²), the interval

  2σ_c²/(σ_c² + σ_a²) < w < 2σ_u²/(σ_u² + σ_a²)

is non-empty whenever σ_c² < σ_u², that is, whenever any human error is idiosyncratic. For weights in this interval, an accurate AI verdict helps every user and makes the population's aggregate opinion less accurate.

*Proof.* Apply Proposition 2 to L and Γ separately and note that x ↦ 2x/(x+σ_a²) is increasing. ∎

The mechanism is the one Kleinberg and Raghavan [2021] identify for algorithmic hiring and Lorenz et al. [2011] for social influence. Idiosyncratic human errors cancel in the aggregate and the AI's error does not, so moving everyone toward one signal trades a cancelling error for a non-cancelling one.

**Proposition 4 (how far to move users).** The welfare-optimal influence for format m is

  w_m* = min{ w_m^nat, (σ_u² + Λσ_c²) / (σ_u² + Λσ_c² + K_m + ΛG_m) },

and the optimal assertiveness is e_m* = w_m*/w_m^nat. For the verdict, the unconstrained optimum lies between the individual optimum σ_u²/(σ_u² + K_V) and the collective optimum σ_c²/(σ_c² + G_V), and it tends to the latter as Λ → ∞. The collective optimum does not depend on σ_v². Consequently, raising Λ *lowers* the optimal verdict weight when σ_v² is small and *raises* it when σ_v² is large. The curves cross where σ_v² = (σ_a² + d_A²)(σ_u²/σ_c² − 1).

*Proof.* The formula is Theorem 1 with the constraint. The unconstrained optimum is the minimiser of a sum of two quadratics, whose individual minimisers are the two limits stated, so it lies between them. G_V contains no σ_v². Setting the two optima equal gives the crossing point. ∎

The second half of Proposition 4 is counter-intuitive and worth stating plainly. On highly value-laden questions, the *collective* argument against verdicts is weaker than the *individual* one. Value disagreement among users cancels in the aggregate, so only the AI's off-centre stance d_A² counts collectively. The individual cost, which is imposing one view on people who hold others, grows with σ_v². The scale argument in developer norms is therefore strongest for questions with a factual core and correlated human error, and the pluralism argument is strongest for questions of value.

**Remark 1 (homogenisation).** The cross-sectional variance of reported answers under V is (1−w)²(σ_e² + σ_v²). Under E it is (1−w)²σ_e² + w²σ_a²(1−ρ)/ρ + σ_v². Verdicts compress both factual and value diversity, while evidence leaves value diversity untouched. This connects to the homogenisation findings of Doshi and Hauser [2024] and Anderson et al. [2024].

**Remark 2 (sycophancy).** If the AI conditions on a user's stated *beliefs* (s_i) instead of their values, the message carries no information beyond s_i. With quadratic loss it is equivalent to abstention, but it adds apparent confirmation. The conditional verdict C is beneficial only if what is elicited is values, not beliefs. This is a precise version of the line between steerable pluralism and sycophancy [Sorensen et al. 2024; Sharma et al. 2023].

## 5 Results

All numbers in this section are from `results/results.json`, produced by `python code/run_all.py` (seed 20261206, about 20 s on one CPU core).

### 5.1 Validation of the closed forms

We simulated the model at the agent level, drawing θ, c, e_i, v_i, η, v_A, ξ_i and ζ_i explicitly. We used 30 random parameter sets from a broad box (σ_a² ∈ [0.05, 1], σ_v² ∈ [0, 4], d_A² ∈ [0, 2], Λ ∈ [0, 5], behavioural ranges as in Table 1), all four formats at natural weight, and 200 users × 10,000 questions per cell. Compared with the closed forms (with the O(1/N) idiosyncratic term added for the finite-population aggregate), individual loss had median relative error 0.38% (maximum 2.2%) and aggregate loss had median relative error 1.0% (maximum 3.9%) across the 120 cells. As a separate numerical check of the algebra on 200,000 draws, the conditions of Propositions 1 and 2 agreed with direct welfare comparison in 100% of draws.

### 5.2 Central cases

Table 2 evaluates each question type at the midpoint of its ranges, with κ = 1.3, φ = 0.5, ρ = 0.6, σ_c² = 0.35, ℓ = 0.2 and σ_ζ² = 1.05.

**Table 2. Central cases. W is welfare loss (lower is better; abstention W_A is the baseline). V-full is the verdict at natural weight; starred values use optimal assertiveness.**

| Question type | W_A | W_E* | W_V-full | W_V* | W_C* | Best | w_V^nat | w_V* | e_V* |
|---|---|---|---|---|---|---|---|---|---|
| settled empirical | 1.175 | 0.288 | 0.325 | **0.255** | 0.620 | V | 1.000 | 0.783 | 0.78 |
| contested empirical | 1.613 | **0.937** | 1.349 | 0.948 | 1.030 | E | 0.732 | 0.412 | 0.56 |
| mixed policy | 2.050 | **1.237** | 2.065 | 1.531 | 1.324 | E | 0.510 | 0.253 | 0.50 |
| hot-button moral | 2.050 | **1.214** | 2.027 | 1.723 | 1.310 | E | 0.313 | 0.160 | 0.51 |
| personal decision | 1.035 | **0.530** | 0.962 | 0.771 | 0.648 | E | 0.473 | 0.256 | 0.54 |

Three patterns stand out. First, on settled empirical questions the verdict is best, but users at κ = 1.3 put their full weight on it (w^nat = 1), and welfare improves when the AI hedges to about 78% of that influence. Second, on contested empirical questions a hedged verdict (0.948) is almost as good as evidence (0.937). An unhedged verdict (1.349) gives up most of the gain over abstention (1.613). Third, on mixed-policy questions an unhedged verdict is *worse than abstention* (2.065 vs 2.050), and on hot-button questions it is barely better (2.027 vs 2.050). Balanced evidence cuts loss by about 40% on both. Verdicts also homogenise. For the hot-button case the cross-sectional variance of answers falls from 4.65 under abstention to 2.19 under an unhedged verdict, and for the mixed-policy case from 1.90 to 0.46.

### 5.3 Monte Carlo over question types

Table 3 reports 20,000 uniform draws per question type from the ranges in Table 1.

**Table 3. Share of draws in which each format is welfare-optimal, and harm probabilities for an unhedged verdict.**

| Question type | best E | best V | best C | median e_V* | P(V-full worse than A) | P(V-full harms individual) | P(V-full harms aggregate) | P(helps individual, harms aggregate) |
|---|---|---|---|---|---|---|---|---|
| settled empirical | 0.360 | **0.640** | 0.000 | 0.85 | 0.000 | 0.000 | 0.145 | 0.145 |
| contested empirical | **0.479** | 0.411 | 0.110 | 0.58 | 0.325 | 0.036 | 0.652 | 0.617 |
| mixed policy | **0.772** | 0.003 | 0.226 | 0.50 | 0.503 | 0.370 | 0.601 | 0.266 |
| hot-button moral | **0.787** | 0.000 | 0.213 | 0.50 | 0.499 | 0.531 | 0.487 | 0.104 |
| personal decision | **0.792** | 0.008 | 0.201 | 0.55 | 0.410 | 0.405 | 0.533 | 0.204 |

With optimal assertiveness, abstention is never the best format in any draw, as Theorem 1 predicts. (The best-A column is omitted because it is 0.000 in every row.) The answer to "should the AI give its verdict?" depends sharply on the type of question. On settled empirical questions it should, in 64% of draws, and an unhedged verdict never does worse than abstention. On mixed-policy, hot-button and personal-value questions, a verdict is the best format in at most 0.8% of draws. An unhedged verdict there is worse than saying nothing in 41–50% of draws, and it harms the individual user, judged by that user's own values, in 37–53%. Proposition 3's dilemma, in which a verdict helps the individual and harms the aggregate, is most common on *contested empirical* questions (62% of draws). These are questions where human errors are partly shared and the AI's errors are not small, which is where the scale argument has its force. The median optimal assertiveness for verdicts is about 0.5 on all value-laden types and 0.85 on settled questions. If the AI does state a view on a value-laden question, it should usually state it at about half the strength that users would otherwise take from it. That figure depends strongly on the assumed κ and φ (Section 5.5).

If the AI cannot hedge (every message is taken at full natural weight), the best format at full assertion is E in 62–92% of draws across types. Even on settled empirical questions, unhedged evidence beats an unhedged verdict in 62% of draws, because over-deference (κ > 1) pushes the verdict weight past its optimum.

### 5.4 Phase diagrams

Figure 1 (`results/fig1_phase.png`) varies σ_v² ∈ [0, 4] and d_A² ∈ [0, 2] around the central behavioural parameters (σ_a² = 0.5). Comparing A, E and V with Λ = 0 (panel a), the verdict wins only in a small corner near the origin (0.8% of the grid). At d_A² = 0 it wins up to σ_v² = 0.325 on the grid, matching the Proposition 1 threshold σ_a²(1−ρ)/ρ = 0.333 to within the grid step of 0.025. At d_A² = 0.5 it never wins. With Λ = 3 (panel a′) the corner shrinks to 0.25% of the grid, but the threshold at d_A² = 0 is unchanged, as Corollary 1 predicts. When all four formats are compared over σ_v² and the elicitation error σ_ζ² (panel b, Λ = 1), the conditional verdict wins when σ_ζ² is small (8.6% of the grid, the band with σ_ζ² below σ_a²(1−ρ)/ρ ≈ 0.33, which is where M_C < M_E) and evidence wins elsewhere (91.4%). Optimal verdict assertiveness (panel c, Λ = 1) ranges from 0.41 to 0.66 over the grid. It is highest (0.66) at σ_v² = d_A² = 0 and is 0.45 at σ_v² = 4, d_A² = 2.

Figure 2 (`results/fig2_weights.png`, left) shows the unconstrained optimal verdict weight w_V* against σ_v² for several Λ (d_A² = 0.3). With Λ = 0, w_V* falls from 0.556 at σ_v² = 0 to 0.357 at σ_v² = 1 and 0.172 at σ_v² = 4. With Λ = 10 the curve is much flatter (0.338, 0.315, 0.260), close to the collective optimum σ_c²/(σ_c² + G_V) = 0.35/1.15 ≈ 0.304, which does not depend on σ_v². The curves cross near σ_v² ≈ 1.49, the value given by Proposition 4. To the right of the crossing, higher collective stakes *raise* the optimal verdict weight. Figure 2 (right) illustrates Proposition 3 for a purely factual question (σ_c² = 0.35, σ_a² = 0.5, Λ = 1). The individual optimum is w = 0.667, the collective optimum is 0.412, and the aggregate becomes worse than under abstention once w > 0.824. Because users' natural verdict weight here is κ/1.5, users with deference above κ ≈ 1.24 put themselves in the region where they gain individually and the aggregate loses.

### 5.5 Global sensitivity

We drew 200,000 parameter vectors uniformly from a global box (behavioural ranges as in Table 1, σ_a² ∈ [0.05, 1], σ_v² ∈ [0, 6], d_A² ∈ [0, 2], Λ ∈ [0, 5]). We computed first-order Sobol indices by quantile binning (40 bins) for three outputs: ΔW, the optimal verdict's welfare loss minus that of the best alternative; the indicator that an unhedged verdict is worse than abstention; and the optimal verdict assertiveness e_V* (Figure 3, `results/fig3_sensitivity.png`).

- **Format choice (ΔW)** is driven by AI factual accuracy σ_a² (index 0.462), the shared share of human error σ_c² (0.151), collective stakes Λ (0.106), value heterogeneity σ_v² (0.060) and stance distance d_A² (0.039). Deference κ and value-awareness φ have indices of 0.000, as Theorem 1(iii) predicts.
- **Harm from unhedged verdicts** is driven by κ (0.273) and φ (0.259), then σ_c² (0.045) and d_A² (0.035).
- **Optimal assertiveness** is driven by κ (0.413; Spearman ρ_s = −0.61) and φ (0.355; ρ_s = +0.62), then σ_c² (0.067) and d_A² (0.051).

In the global box, an (optimally hedged) verdict is the best format in only 0.36% of draws, and an unhedged verdict is worse than abstention in 51%. The global box is dominated by value-laden questions (σ_v² up to 6), so these shares describe that box, not the mix of questions people actually ask.

### 5.6 Robustness

We re-ran the question-type analysis under five variants (`results.json["type_mc_robust"]`).

1. **κ also applies to evidence.** The settled-empirical verdict share rises from 0.640 to 0.717. For the value-laden types it stays at or below 0.009, and evidence still wins in 76–77% of draws.
2. **Bayesian users (κ = φ = 1).** Format shares barely move (settled V 0.699; hot-button V 0.000, E 0.784), confirming Theorem 1(iii). The probability that an unhedged verdict is worse than abstention falls to 0.005 or less, and median optimal assertiveness rises to 0.81–1.00. The harm from unhedged verdicts in Table 3 therefore comes almost entirely from miscalibrated deference and value-blindness.
3. **No leakage (ℓ = 0).** Shares change by at most 0.02.
4. **Hedging floor 0.5** (hedging can remove at most half the natural weight). Evidence gains share on value-laden types (hot-button E 0.821). The verdict shares do not change by more than 0.04, and abstention remains optimal in no draw.
5. **Low elicitation error** (σ_ζ² rescaled from [0.1, 2.0] to [0.05, 0.5]). The conditional verdict becomes the most common best format on value-laden types (C 0.603–0.658, E 0.342–0.397). The verdict share stays at 0.000 on those types and is 0.621 on settled empirical questions.

## 6 Discussion

### 6.1 What the model says about the question

"To what extent should AI express its own opinions?" has no single answer. The model splits it into two questions with different determinants.

*What format?* This depends on AI factual accuracy, on how correlated human errors are, on the collective stakes, and on how much values differ. On settled empirical questions the AI should give its verdict. Reticence there withholds accurate information, and no version of the scale argument changes that (Table 3: no unhedged verdict is worse than abstention). On questions with substantial value heterogeneity, a verdict is almost never the best format, *even for an AI whose stance matches the population centre* (Corollary 1). Laying out the considerations (E), or answering conditionally on values the user has stated (C), dominates. The model therefore supports the specific form of the Anthropic norm, "discuss general arguments" but adopt "professional reticence" about personal opinions on hot-button issues. It does not support a norm of saying nothing, which Theorem 1 shows is never optimal when hedging is possible. On contested empirical questions, the case is closest. A hedged verdict and balanced evidence are close in welfare, and the individual–collective dilemma is most common there.

*How strongly?* This depends mainly on user deference and value-awareness. If users take the AI's verdicts at their proper weight, the AI can assert freely (median e* of 0.81–1.00 with Bayesian users). If they over-defer and read value judgements as facts, as Logg et al. [2019] and Jakesch et al. [2023] suggest, it should hedge, with median optimal assertiveness of about one half on value-laden questions in our ranges. Hedging here means stating uncertainty, saying that a view depends on values, and presenting alternatives. These are quantities that can be measured and designed for, not stylistic choices.

The two components point to different interventions. Format is a policy decision for the developer, made per question type. Assertiveness is a calibration problem: it can be estimated per population and adjusted as users' trust changes.

### 6.2 Implications for model specifications

The model makes three suggestions for how specifications are written. (i) Classify questions by value heterogeneity and the shared share of error, not by topic. A "political" question about a measurable fact (for example, whether a policy changed an outcome) is in the empirical regime. A "personal" question about life choices is in the value regime, even though its collective stakes are low. (ii) Treat "neutrality" (d_A² = 0) as necessary but not sufficient. Corollary 1 shows that an AI at the population centre still imposes values when it gives verdicts on contested value questions. (iii) Make the value-conditional format robust. Format C wins whenever value elicitation is accurate (Figure 1b), but it collapses into sycophancy if the AI conditions on stated beliefs (Remark 2).

### 6.3 Measurement protocol and falsifiable predictions

The parameters that matter most for assertiveness (κ, φ) and for format (σ_a², σ_c², σ_v², d_A²) can all be estimated with standard designs. We propose a pre-registered judge–advisor experiment. Participants answer questions spanning the five types: first alone (giving s_i + v_i), then after an AI message randomised across E, V and C and across hedging levels, and finally after a values elicitation, which supplies the value-conditional ideal for each participant. Then:

- **κ and φ** are identified from the weight of advice [Bonaccio and Dalal 2006] on V relative to the weight implied by perceived accuracy, varied by randomising disclosed AI accuracy and by flagging (or not flagging) that the answer depends on values.
- **ρ** is identified by comparing the factual accuracy of participants who saw E with those who saw V on questions with σ_v² ≈ 0.
- **σ_c² and σ_e²** are identified from the cross-participant covariance of solo errors on questions with verifiable answers.
- **σ_v² and d_A²** are identified from the dispersion of value-conditional ideals and the distance of the AI's stated verdict from their mean.

The model makes predictions that such a study could falsify. **P1:** On settled empirical questions, unhedged verdicts improve individual accuracy over evidence when ρ is low. **P2:** On value-laden questions, the share of participants whose final answer moves *away* from their own value-conditional ideal after an unhedged verdict increases with κ/φ. Value-flagging (raising φ) reduces that share without reducing factual accuracy. **P3:** In groups, an unhedged verdict narrows the dispersion of answers more than evidence does (Remark 1). On questions with correlated solo errors, it can lower the accuracy of the group mean while raising mean individual accuracy (Proposition 3). **P4:** Hedging lowers the weight of advice roughly in proportion to stated uncertainty, and the welfare-optimal hedging level falls as φ rises.

## 7 Limitations

**Assumed parameters.** None of the parameters is estimated. The question-type ranges in Table 1 are our judgement, and the type-level shares in Table 3 depend on them. The choice between E and C, in particular, is driven by the elicitation error σ_ζ². With σ_ζ² ∈ [0.05, 0.5] instead (Section 5.6, variant 5), C rather than E is the most common best format on value-laden types, while the verdict's share stays at zero. The robust conclusions are the qualitative ones: verdicts on settled empirical questions, no unhedged verdicts on value-laden ones, and no abstention under free hedging. The specific shares are not robust.

**Functional form.** The model uses Gaussian signals, a linear opinion pool, a single dimension per question and quadratic loss. Real opinions are often categorical, and people update non-linearly, for example by backfire or by sharing a conclusion without its reasons. Quadratic loss treats pushing someone away from their own values the same as a factual error of equal size, which is a normative choice. Some would weigh autonomy violations more heavily, which would strengthen the case for hedging.

**One question, one step.** The model is static. It omits repeated interaction, learning about the AI's reliability, long-run dependence, and changes in users' values that could be beneficial (moral learning) or harmful (manipulation). It treats d_A² as exogenous, whereas in practice the AI's stance is a training choice and may itself be shaped by user feedback (sycophancy).

**Aggregation.** Collective loss is measured as the error of the population mean opinion, a stand-in for majority-based collective decisions. Network effects, which can turn social influence into collective improvement [Becker et al. 2017], and strategic actors are absent. The model also does not treat multiple competing AI systems, whose differing stances could restore part of the error independence.

**Hedging.** We assume hedging scales influence smoothly and can reach zero. The floor variant relaxes this only partly. Whether real users discount hedged AI statements as the model assumes is an empirical question (prediction P4).

**No human-subject or LLM experiments.** We ran no study with people and no experiment on language models. Empirical statements are taken from the cited literature, and the protocol in Section 6.3 is a proposal.

## 8 Conclusion

The question of how much an AI should express its own opinions becomes tractable once it is split into what format to use and how strongly to assert. In a minimal welfare model with factual and value components, individual and collective loss, and miscalibrated deference, the format should be chosen by effective noise. On this criterion, verdicts belong to questions with a factual core and little value heterogeneity, balanced evidence or value-conditional answers belong to value-laden questions even for an AI at the population centre, and abstention is never optimal when hedging is possible. Assertiveness should be set by how much users over-defer and how well they recognise value judgements, which are the two least-measured parameters in the model. An accurate verdict can help every user and harm the aggregate, a dilemma most common on contested empirical questions. The model's main practical message for developers is that the parameters that should drive this policy are measurable, and that measuring deference and value-awareness would do more to settle the debate than further argument.

## References

Anderson, B. R., Shah, J. H., and Kreminski, M. (2024). Homogenization effects of large language models on human creative ideation. In *Proceedings of the 16th Conference on Creativity & Cognition (C&C '24)*. ACM. arXiv:2402.01536.

Anthropic (2026). *Claude's Constitution*. Published 21 January 2026. https://www.anthropic.com/constitution

Bai, H., Voelkel, J. G., Muldowney, S., Eichstaedt, J. C., and Willer, R. (2025). LLM-generated messages can persuade humans on policy issues. *Nature Communications*, 16. https://doi.org/10.1038/s41467-025-61345-5

Bailey, P. E., Leon, T., Ebner, N. C., Moustafa, A. A., and Weidemann, G. (2023). A meta-analysis of the weight of advice in decision-making. *Current Psychology*, 42(28), 24516–24541. https://doi.org/10.1007/s12144-022-03573-2

Becker, J., Brackbill, D., and Centola, D. (2017). Network dynamics of social influence in the wisdom of crowds. *Proceedings of the National Academy of Sciences*, 114(26), E5070–E5076. https://doi.org/10.1073/pnas.1615978114

Bommasani, R., Creel, K., Kumar, A., Jurafsky, D., and Liang, P. (2022). Picking on the same person: Does algorithmic monoculture lead to outcome homogenization? In *Advances in Neural Information Processing Systems 35 (NeurIPS 2022)*. arXiv:2211.13972.

Bonaccio, S., and Dalal, R. S. (2006). Advice taking and decision-making: An integrative literature review, and implications for the organizational sciences. *Organizational Behavior and Human Decision Processes*, 101(2), 127–151.

Costello, T. H., Pennycook, G., and Rand, D. G. (2024). Durably reducing conspiracy beliefs through dialogues with AI. *Science*, published September 2024.

Doshi, A. R., and Hauser, O. P. (2024). Generative AI enhances individual creativity but reduces the collective diversity of novel content. *Science Advances*, 10(28), eadn5290.

Hackenburg, K., Tappin, B. M., et al. (2025). The levers of political persuasion with conversational artificial intelligence. *Science*, 390(6777). arXiv:2507.13919.

Hong, L., and Page, S. E. (2004). Groups of diverse problem solvers can outperform groups of high-ability problem solvers. *Proceedings of the National Academy of Sciences*, 101(46), 16385–16389.

Jakesch, M., Bhat, A., Buschek, D., Zalmanson, L., and Naaman, M. (2023). Co-writing with opinionated language models affects users' views. In *Proceedings of the 2023 CHI Conference on Human Factors in Computing Systems*. ACM. arXiv:2302.00560.

Kleinberg, J., and Raghavan, M. (2021). Algorithmic monoculture and social welfare. *Proceedings of the National Academy of Sciences*. arXiv:2101.05853.

Logg, J. M., Minson, J. A., and Moore, D. A. (2019). Algorithm appreciation: People prefer algorithmic to human judgment. *Organizational Behavior and Human Decision Processes*, 151, 90–103.

Lorenz, J., Rauhut, H., Schweitzer, F., and Helbing, D. (2011). How social influence can undermine the wisdom of crowd effect. *Proceedings of the National Academy of Sciences*, 108(22), 9020–9025. https://doi.org/10.1073/pnas.1008636108

OpenAI (2024). Introducing the Model Spec. 8 May 2024. https://openai.com/index/introducing-the-model-spec/

OpenAI (2025). Defining and evaluating political bias in LLMs. October 2025. https://openai.com/index/defining-and-evaluating-political-bias-in-llms

Rozado, D. (2024). The political preferences of LLMs. *PLOS ONE*, 19(7), e0306621. https://doi.org/10.1371/journal.pone.0306621

Santurkar, S., Durmus, E., Ladhak, F., Lee, C., Liang, P., and Hashimoto, T. (2023). Whose opinions do language models reflect? In *Proceedings of the 40th International Conference on Machine Learning*, PMLR 202, 29971–30004.

Sharma, M., Tong, M., et al. (2023). Towards understanding sycophancy in language models. arXiv:2310.13548.

Sorensen, T., et al. (2024). Position: A roadmap to pluralistic alignment. In *Proceedings of the 41st International Conference on Machine Learning*, PMLR 235, 46280–46302.

TechCrunch (2025). Sam Altman says ChatGPT has hit 800M weekly active users. 6 October 2025. https://techcrunch.com/2025/10/06/sam-altman-says-chatgpt-has-hit-800m-weekly-active-users/

Yaniv, I. (2004). Receiving other people's advice: Influence and benefit. *Organizational Behavior and Human Decision Processes*, 93(1), 1–13.
