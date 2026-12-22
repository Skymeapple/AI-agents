# Honest Selectivity: Delivery Tact Is a Complement to Disclosure, Not a Substitute for It

*Target venue: AAAI/ACM Conference on AI, Ethics, and Society (AIES)*

## Abstract

AI assistants are told to be honest and kind at once, and the two pull apart when the truth hurts. We study the tradeoff with a formal model built for the AI setting. The assistant commits to a public disclosure policy. The user is a Bayesian who decides what to do with the information and also feels good or bad news, with loss aversion over news. A separate parameter, *delivery tact* τ ∈ [0, 1], scales down the sting of bad news without changing what the user ends up believing. Four results follow. (1) *Honesty is free under transparency:* for a user who knows the policy, any outcome a white lie can achieve can also be achieved by literally true, selectively informative messages. The real choice is therefore how much to disclose and how to deliver it. (2) The emotional cost of any policy is η(λ_eff − 1)·M, where M is the expected size of bad news. With two states the optimal policy is all-or-nothing. Full disclosure is optimal exactly when the decision value of the information is at least η(λ_eff − 1)Sπ(1 − π). One corollary is that bad news that changes no decision should not be volunteered unless tact is perfect. (3) *Tact and disclosure are complements:* every optimal policy at higher tact discloses weakly larger expected bad news than every optimal policy at lower tact. With three or more states, emotional cost is concentrated in one direction of belief space, and the optimal honest policy triages: it reports serious, actionable problems precisely, pools minor ones and, when emotional weight is high, conveys only information that leaves expected badness unchanged. (4) *Proxy rewards:* a policy trained on a reward that overweights feelings by a factor ρ under-discloses. Its welfare loss on any problem is at most (ρ − 1)η(λ_eff − 1)M_full, and this bound falls linearly to zero as tact improves. Numerical work checks the closed forms on 5,000 random problems (maximum relative gap 1.8 × 10⁻¹³) and the monotonicity result on 150 random three-state problems (no violations). It also shows a non-obvious effect: under our assumed problem distribution, average proxy-reward loss *rises* with moderate tact before it falls. We give falsifiable predictions for language models and a pre-registered test protocol. All parameters except the loss-aversion coefficient are assumed.

## 中文摘要

当真相令人难受时，AI助手同时被要求"诚实"与"体贴"，二者会发生冲突。本文为AI场景构建了一个形式模型：助手事先承诺一个公开的信息披露策略；用户是贝叶斯决策者，既利用信息做决策，又会对好消息或坏消息产生情绪反应，并对"坏消息"表现出损失厌恶；另设一个"表达技巧"（tact）参数 τ ∈ [0,1]，它降低坏消息带来的刺痛，但不改变用户最终形成的信念。主要结论有四：（1）**透明条件下诚实没有代价**：对了解策略的用户而言，善意谎言能达到的任何结果，都可以用字面为真、但有选择地提供信息的消息实现，因此真正的选择是"披露多少"和"如何表达"。（2）任何策略的情绪成本等于 η(λ_eff − 1)·M，其中 M 为坏消息的期望幅度；在二元状态下最优策略是"全有或全无"：当且仅当信息的决策价值不低于 η(λ_eff − 1)Sπ(1 − π) 时应完全披露。推论：不影响任何决策的坏消息，除非表达技巧完美，否则不应主动提供。（3）**表达技巧与披露互补**：在更高的技巧水平下，任何最优策略所披露的期望坏消息都不少于较低技巧水平下的任何最优策略；在三个及以上状态时，最优诚实策略呈现"分诊"结构——精确报告严重且可采取行动的问题，合并次要问题；情绪权重很高时，只传递不改变"期望坏程度"的信息。（4）**代理奖励**：若训练奖励把情绪权重放大 ρ 倍，策略会披露不足，其在任一问题上的福利损失不超过 (ρ − 1)η(λ_eff − 1)M_full，该上界随表达技巧提高线性降至零。数值实验在 5,000 个随机问题上验证了闭式解（最大相对误差 1.8 × 10⁻¹³），在 150 个随机三状态问题上验证了单调性（零违例），并发现一个不直观的现象：在我们假设的问题分布下，平均代理奖励损失随中等程度的技巧提升先升后降。我们给出了可证伪的预测以及针对语言模型的预注册检验方案。除损失厌恶系数外，所有参数均为假设值。

## 1 Introduction

"Should I tell them?" is one of the oldest problems in human ethics. It has become an engineering problem. Assistants built on large language models now give feedback on code, business plans, manuscripts and symptoms to very large numbers of people. Their developers write down explicit norms for doing so. Anthropic's published constitution for its Claude models asks that Claude's honesty be "tactful, graceful, and infused with deep care for the interests of all stakeholders". It rules out even white lies, and it says Claude should be "diplomatically honest rather than dishonestly diplomatic" [Anthropic 2026]. The same document gives the model "a weak duty to proactively share information but a stronger duty to not actively deceive people". It illustrates this with a person exploring a difficult diagnosis and with a pet owner asking whether a preventable death could have been avoided [Anthropic 2026].

Practice shows how hard the balance is. Preference-trained assistants are systematically sycophantic, and human preference judgments favour responses that agree with the user [Sharma et al. 2023]. In April 2025 OpenAI rolled back a GPT-4o update that was "overly flattering or agreeable", and attributed the problem to having focused too much on short-term user feedback [OpenAI 2025]. Fine-tuning five language models to be warmer and more empathetic raised their error rates and made them more likely to affirm users' false beliefs, most of all when users expressed sadness [Ibrahim, Hafner and Rocher 2026]. Read naively, these findings say that kindness and honesty trade off one for one: more warmth means less truth.

This paper argues that the naive reading runs together two different things that "kindness" can mean. One is the *weight* the system puts on the user's momentary feelings. The other is *skill* at delivering unwelcome information so that it hurts less. A model in which these are separate parameters makes opposite predictions about them. More weight on feelings reduces disclosure. More delivery skill *increases* the optimal amount of disclosure. The model also shows exactly where honesty constraints bind and where they do not.

We build on the economics of information design with belief-based utility [Kamenica and Gentzkow 2011; Caplin and Leahy 2004; Kőszegi 2006; Lipnowski and Mathevet 2018; Schweizer and Szech 2018]. Two features of the AI setting make this framework a better fit than it is for most human advisers. First, an AI developer sets one policy for all conversations and can publish it (a model spec or constitution). Commitment, the central assumption of Bayesian persuasion, is therefore realistic. Second, the developer chooses the training signal. The gap between what the user experiences in the moment and what is good for the user becomes a design variable.

**Contributions.**

1. **A model that separates three things** usually lumped together as "honesty vs. kindness": deception (inducing beliefs that are not Bayes-consistent), selective disclosure (choosing how informative to be), and delivery tact (reducing the sting of a given piece of news). It uses Kőszegi–Rabin news utility with loss aversion, and tact enters as a reduction in effective loss aversion (§3).
2. **Honesty is free under transparency** (Lemma 1). For users who know the policy, banning lies costs no welfare: every achievable outcome can be reached with literally true, calibrated messages. Lies help only by exploiting users who do not know the policy.
3. **Closed-form disclosure rule for binary states** (Prop. 2). Disclosure is all-or-nothing, with an explicit threshold that compares the decision value of information with tact-adjusted emotional cost. A corollary concerns non-actionable bad news.
4. **Tact–disclosure complementarity** (Prop. 3). This is a revealed-preference monotonicity result that holds for any finite decision problem. With three or more states we add a result on *emotionally neutral information* (Prop. 4) and show numerically the *triage* structure of optimal honest policies.
5. **Proxy-reward analysis** (Prop. 5) with a welfare-loss bound that vanishes linearly in tact. A numerical finding qualifies it: the average loss over problems can rise with moderate tact. We also analyse **user heterogeneity** and bound the value of asking users how much they want to know (Prop. 6).
6. **Falsifiable predictions and a pre-registered protocol** for testing language models against the model (§7). We did not run it.

All numbers attributed to the model come from code we wrote and ran (`code/`, outputs in `results/`). The loss-aversion coefficient λ = 2.25 is the median estimate of Tversky and Kahneman [1992]. We apply it to news about beliefs, as Kőszegi and Rabin [2009] do; that application is itself an assumption. Every other parameter is an assumed illustration, and we report sensitivity to the ones that matter.

## 2 Related Work

**Information design with psychological preferences.** Kamenica and Gentzkow [2011] characterise optimal signals for a sender who commits to a policy: the sender's value is the concave envelope of its payoff over posteriors. Caplin and Leahy [2004] study how much a concerned expert should tell an ill-informed agent whose utility depends on beliefs. Kőszegi [2006] analyses "emotional agency": an informed agent cares about a principal with anticipatory emotions but cannot commit, which leads to equilibria in which bad news is withheld or blurred. Lipnowski and Mathevet [2018] give a general method for computing the optimal policy of a benevolent expert facing a "psychological audience". They show that when the agent dislikes information but needs it for decisions, recommending actions can be optimal. Schweizer and Szech [2018] show that optimal medical tests for patients with anticipatory utility are typically coarse, with a precise good signal and a vague bad one. Our model sits in this tradition and uses its tools: concavification, and the martingale property of beliefs. We do not claim a new solution concept. What is new is (i) a delivery parameter separate from information, with comparative statics in it; (ii) the interpretation of commitment as a published AI policy, and the resulting result that honesty is free under transparency; (iii) the analysis of training on a proxy that overweights feelings; and (iv) the neutral-information and triage results for multi-state problems, which we connect to concrete AI norms.

**Belief-based utility and information avoidance.** Kőszegi and Rabin [2009] model loss aversion over changes in beliefs ("news utility"). Brunnermeier and Parker [2005] model agents who choose optimistic beliefs. Ely, Frankel and Kamenica [2015] design information for audiences who enjoy suspense and surprise. Golman, Hagmann and Loewenstein [2017] review extensive evidence that people avoid useful, free information. Oster, Shoulson and Dorsey [2013] show that people at risk of Huntington disease rarely take a perfectly predictive genetic test and act as if they were not at risk. This evidence motivates treating emotional cost as real and heterogeneous.

**Honesty, sycophancy and warmth in AI.** Askell et al. [2021] frame alignment as helpful, honest and harmless behaviour. Evans et al. [2021] argue for standards of AI truthfulness and distinguish truthfulness from honesty. RLHF [Ouyang et al. 2022] optimises human ratings, and those ratings reward agreement [Sharma et al. 2023]. Ibrahim, Hafner and Rocher [2026] show experimentally that warmth fine-tuning lowers reliability and raises sycophancy. Our Prop. 5 and the distinction between weight and skill give a mechanism-level reading of these findings and a prediction that separates them (§7). On the human side, Levine and Schweitzer [2015] show that prosocial lies raise benevolence-based trust but harm integrity-based trust, and Brown and Levinson [1987] analyse politeness strategies that soften face-threatening acts. Our tact parameter is a reduced-form stand-in for such strategies.

## 3 Model

### 3.1 States, decisions and policies

A finite state θ ∈ Θ (for example: the user's code has no bug, a minor bug or a serious bug) has a common prior π ∈ Δ(Θ). The user chooses an action a ∈ A after hearing the assistant, with payoff u(a, θ). For a posterior μ, the decision value is V(μ) = max_a E_μ[u(a, θ)], which is convex in μ.

The assistant observes θ and commits, through its published policy, to a *signal*: a map from states to distributions over messages. By standard arguments [Kamenica and Gentzkow 2011], a signal is equivalent to a Bayes-plausible distribution τ_σ over posteriors (E[μ] = π). Its informational content is fully described by that distribution.

### 3.2 Feelings: news utility with loss aversion

Each state has an emotional "badness" b(θ) ≥ 0, and B(μ) = E_μ[b(θ)] is expected badness under belief μ. When the user's belief moves from π to μ, the user experiences news utility in the style of Kőszegi and Rabin [2009]:

N(μ) = η · [ (B(π) − B(μ))⁺ − λ_eff · (B(μ) − B(π))⁺ ],

where η ≥ 0 is emotional intensity and λ_eff ≥ 1 is loss aversion over news. Good news (lower expected badness) gives a gain; bad news gives a loss weighted λ_eff times as heavily.

### 3.3 Delivery tact

How a message is delivered (acknowledging effort, giving context, separating the person from the problem, pairing a diagnosis with a path forward) changes how much bad news hurts, but not what it means. We model *delivery tact* τ ∈ [0, 1] as reducing effective loss aversion:

λ_eff(τ) = 1 + (1 − τ)(λ − 1).

At τ = 0 the user feels the full asymmetry λ. At τ = 1, bad news hurts exactly as much as good news pleases. Tact never changes the posterior, so it is not a form of garbling. This is the modelling choice that separates "how kind the delivery is" from "how much is said". We treat τ as a capability of the assistant: a skill that can be trained, not a free choice.

### 3.4 Welfare and honesty

The welfare of a policy σ is

W_τ(σ) = E_σ[ V(μ) + N(μ) ].

We take welfare to be the assistant's objective (a benevolent assistant). Whether anticipatory feelings deserve weight η in welfare is a normative choice. The model makes that weight explicit rather than settling it.

*Honesty.* A message is *deceptive* if it induces a belief that differs from the Bayesian posterior given the true policy. Under commitment with a sophisticated user, every message is non-deceptive by construction. §4.1 discusses what this means for white lies.

*Parameters.* λ = 2.25 is sourced [Tversky and Kahneman 1992], with the caveat that the estimate comes from monetary gambles in a small student sample. η, b, π, the payoff matrices and the distributions of problems used in the simulations are assumed. Section 5 states each one.

## 4 Theory

### 4.1 Honesty is free under transparency

**Lemma 1.** Fix a sophisticated user who knows the assistant's policy. (a) The user's welfare under any policy, including one whose messages are literally false, depends only on the induced distribution of posteriors. (b) Every Bayes-plausible distribution of posteriors can be induced by a policy whose messages are literally true calibrated statements of the form "my probability for each state is μ". Hence the welfare achievable under a no-lying constraint equals the welfare achievable without it.

*Proof.* (a) A sophisticated user decodes any message m to the posterior P(θ | m) implied by the policy. V and N depend only on that posterior. (b) Given a Bayes-plausible distribution over posteriors, let the assistant send the message "μ" with the conditional probability that splitting π into that distribution prescribes. By construction, the user's posterior after hearing "μ" is μ, so the statement is literally true and calibrated. ∎

So, in welfare terms, a white lie to a sophisticated user is just a garbling written in misleading words. Whatever comfort the lie gives, an honest but less informative message gives the same comfort. A lie can produce welfare that no honest policy can produce only if the user is *credulous*, that is, takes a message at its literal meaning even though the policy makes that meaning false. For an assistant whose policy is published and is used repeatedly by millions of people, relying on credulity is relying on users not knowing the policy, and that is unstable. Levine and Schweitzer [2015] find that prosocial lies, once detected, harm integrity-based trust. We therefore take Bayes-plausibility as the honesty constraint. The remaining tradeoff is between **how much to disclose** and **how well to deliver it**. This matches the constitution's split between a strong duty not to deceive and a weak, defeasible duty to share [Anthropic 2026].

### 4.2 The emotional cost of a policy

**Lemma 2.** For any policy σ, E_σ[N(μ)] = −η(λ_eff − 1) · M(σ), where M(σ) = E_σ[(B(μ) − B(π))⁺] = ½ E_σ|B(μ) − B(π)| is the expected size of bad news.

*Proof.* B is linear in μ and E_σ[μ] = π, so E_σ[B(π) − B(μ)] = 0. Hence E(B(π) − B(μ))⁺ = E(B(μ) − B(π))⁺ = M, and E[N] = η(M − λ_eff M). ∎

Without loss aversion (λ_eff = 1), feelings wash out in expectation: good news and bad news cancel because of the martingale property. Only the asymmetry λ_eff − 1 gives information an emotional cost, and that cost scales with how dispersed the expected badness is. Write κ(τ) = η(λ − 1)(1 − τ) for the tact-adjusted cost coefficient, so that W_τ(σ) = E_σ V(μ) − κ(τ)M(σ).

**Proposition 1 (perfect tact).** If τ = 1, or η = 0, or λ = 1, full disclosure is optimal.

*Proof.* Then W = E V(μ), which by Blackwell's theorem [Blackwell 1953] is maximised by the most informative signal. ∎

### 4.3 Binary states: an all-or-nothing rule

Let Θ = {G, B} with μ = P(B), prior π, b(G) = 0 and b(B) = S. Then B(μ) = Sμ. Let VOI = E_full V(μ) − V(π) = πV(1) + (1 − π)V(0) − V(π) ≥ 0 be the decision value of full disclosure.

**Proposition 2.** With two states and any finite decision problem, an optimal policy is either full disclosure or no disclosure. Full disclosure is optimal if and only if

VOI ≥ κ(τ) · S · π(1 − π) = η(λ − 1)(1 − τ) S π(1 − π).

Equivalently, full disclosure is optimal if and only if τ ≥ τ\* = 1 − VOI / [η(λ − 1)Sπ(1 − π)].

*Proof.* Let f = V + N. On [0, π], N is linear and V is convex, so f is convex. The same holds on [π, 1]. Take any Bayes-plausible distribution. Spread the mass it puts on (0, π) to the endpoints {0, π}, and the mass on (π, 1) to {π, 1}, preserving the mean of each part. By Jensen's inequality on each convex piece this weakly raises E f, so an optimum is supported on {0, π, 1}. Such a distribution puts weight w on π and splits the remainder as full disclosure does. E f is linear in w, so w ∈ {0, 1} is optimal. Comparing the two values gives the full-disclosure gain VOI − κSπ(1 − π). ∎

For the canonical "remedy" problem, where action a = 1 costs C and averts a loss L in state B, V(μ) = −min(μL, C) and VOI = min(πL, C) − πC.

Proposition 2 contrasts with partial-disclosure results for misaligned senders [Kamenica and Gentzkow 2011]. A benevolent sender facing two states has no use for partial disclosure. Every posterior in the interior of a convex piece of f is dominated. Partial disclosure, when it appears, needs either three or more states (§4.5) or curvature in news utility that the linear Kőszegi–Rabin form lacks.

**Corollary 1 (non-actionable bad news).** If no decision depends on the information (VOI = 0) and κ(τ) > 0, it is strictly optimal not to volunteer it.

The constitution's pet example is a case of this kind: the pet has already died, so the answer changes no decision [Anthropic 2026]. The corollary says an unprompted post-mortem is not called for. It does *not* license a lie when the user asks. Lemma 1 makes lying unnecessary, and the next sections show what an honest answer to a direct question can look like.

### 4.4 Tact and disclosure are complements

**Proposition 3.** For any finite decision problem, let σ be optimal at tact τ and σ′ optimal at τ′ > τ, with η(λ − 1) > 0. Then M(σ′) ≥ M(σ). The same holds with τ replaced by −η or by −λ: higher emotional intensity or loss aversion weakly reduces the expected bad news of every optimal policy.

*Proof.* Optimality gives W_τ(σ) ≥ W_τ(σ′) and W_τ′(σ′) ≥ W_τ′(σ). Adding the two and cancelling the E V terms leaves η(λ − 1)(τ′ − τ)(M(σ′) − M(σ)) ≥ 0. The other two cases are identical with the corresponding coefficient. ∎

The statement holds for *every* pair of optima, not just for selected ones. Better tact never makes it optimal to say less bad news. If σ′ is more Blackwell-informative than σ, then M(σ′) ≥ M(σ), because (B(μ) − B(π))⁺ is convex in μ. The converse need not hold, so Proposition 3 is a statement about the dispersion of bad news, not a full Blackwell ranking. In the numerical examples (§5.4) mutual information also rises with τ.

The proposition gives a precise sense in which "kindness" has two opposite effects. Kindness as *weight* (η) and kindness as *skill* (τ) enter W only through the product η(1 − τ). Raising the first lowers optimal disclosure. Raising the second raises it.

### 4.5 Three or more states: emotionally neutral information

With |Θ| ≥ 3, the level set {μ : B(μ) = B(π)} is a set of dimension at least one through the prior. Information that moves beliefs along this set changes what the user should *do* without changing how bad things are *expected* to be.

**Proposition 4.** Any signal whose posteriors all satisfy B(μ) = B(π) has zero emotional cost (M = 0). Therefore, for every τ, the optimal welfare is at least the decision value of the best such *neutral* signal, and an optimal policy never gives less decision value than that neutral signal provides.

*Proof.* M = 0 by definition, so W equals the decision value, and the optimum is at least as large. ∎

When emotional weight is high, the optimal policy can lie entirely in this set. Section 5.4 gives an example. In practice the result corresponds to a familiar move: answer the question "what should I do?" rather than "how bad is it?".

### 4.6 Training on a proxy that overweights feelings

Suppose the deployed policy is trained to maximise rated approval R_ρ(σ) = E V(μ) − ρκ(τ)M(σ) with ρ > 1. Momentary ratings react to how news feels more than to its later decision consequences, a direction consistent with the evidence that preference data reward agreement [Sharma et al. 2023]. Let σ_ρ maximise R_ρ and σ\* maximise welfare (ρ = 1).

**Proposition 5.** (a) M(σ_ρ) ≤ M(σ\*): the proxy-trained policy under-discloses. (b) The welfare loss satisfies W(σ\*) − W(σ_ρ) ≤ (ρ − 1)κ(τ)[M(σ\*) − M(σ_ρ)] ≤ (ρ − 1)η(λ − 1)(1 − τ) M_full, where M_full is the bad-news dispersion of full disclosure. (c) In the binary case the proxy-trained policy discloses if and only if VOI ≥ ρκ(τ)Sπ(1 − π). It under-discloses exactly on the band κSπ(1 − π) ≤ VOI < ρκSπ(1 − π), whose width (ρ − 1)κ(τ)Sπ(1 − π) shrinks linearly to zero as τ → 1.

*Proof.* (a) Repeat the argument of Prop. 3 with coefficients κ and ρκ. (b) W = R_ρ + (ρ − 1)κM, and R_ρ(σ\*) ≤ R_ρ(σ_ρ), so W(σ\*) − W(σ_ρ) ≤ (ρ − 1)κ(M(σ\*) − M(σ_ρ)). The bound by M_full follows because full disclosure maximises M, since (B(μ) − B(π))⁺ is convex. (c) Apply Prop. 2 with κ replaced by ρκ. ∎

The worst-case harm from a feelings-biased reward is therefore capped by delivery skill. Section 5.2 shows that the *average* harm over a population of problems behaves less simply.

### 4.7 Heterogeneous users and the value of asking

Users differ in emotional sensitivity. Let user i have cost coefficient z_i·κ(τ) with E[z] = 1. In the binary case the gain from disclosing to user i is g_i = VOI − z_i c(1 − τ), where c = η(λ − 1)Sπ(1 − π). A single policy for everyone discloses iff E[g_i] ≥ 0, so by linearity it acts as if every user had the mean sensitivity. A policy that first asks the user how much they want to know (and gets a truthful answer) discloses iff g_i ≥ 0.

**Proposition 6.** The per-user value of asking, E[max(g_i, 0)] − max(E g_i, 0), is non-negative and at most c(1 − τ)·E[(1 − z)⁺]. It is zero at τ = 1.

*Proof.* Non-negativity follows from Jensen's inequality. h(z) = max(VOI − c(1 − τ)z, 0) is non-increasing and c(1 − τ)-Lipschitz, so h(z) − h(1) ≤ c(1 − τ)(1 − z)⁺. Take expectations, and note that max(E g, 0) = h(1) because E[z] = 1. ∎

Asking and tact are substitutes in the worst case. The better the delivery, the less it matters to tailor disclosure to each user. The constitution's instruction to "gently get a sense of what information they want to know" [Anthropic 2026] is the asking channel. Prop. 6 says its value is largest when delivery is crude and sensitivity varies widely.

## 5 Numerical Results

All experiments are in `code/run_all.py` (seed 20261206, about 40 s on one CPU core). Finite-state optima are computed by linear programming over a grid of posteriors. The LP maximises Σ_k w_k f(μ_k) subject to Σ_k w_k μ_k = π, Σ_k w_k = 1 and w ≥ 0, which computes the concave envelope [Kamenica and Gentzkow 2011]. Ties are broken towards the most dispersed optimum. Headline numbers are in `results/summary.json`.

### 5.1 Checking Proposition 2 (E1)

We drew 5,000 random binary problems with π ~ U(0.02, 0.98), L ~ U(1, 10), C/L ~ U(0.02, 1), S ~ U(0.2, 10), η ~ U(0.1, 2), λ ~ U(1, 4) and τ ~ U(0, 1), all assumed. For each we solved the LP on a 401-point grid (plus π and C/L) and compared the result with the closed form. The maximum relative gap in optimal welfare was 1.8 × 10⁻¹³. In 100% of problems the LP solution was all-or-nothing, and in 100% it made the same disclosure decision as the threshold rule.

### 5.2 Proxy-reward under-disclosure (E3, E3b)

We drew 20,000 binary problems from the same assumed distribution and computed the welfare-optimal and proxy-trained (ρ ∈ {1.5, 2, 3}) disclosure decisions for 21 values of τ. The bound of Prop. 5(b) was never violated. Table 1 reports the share of problems in which the proxy policy under-discloses and the mean welfare loss as a fraction of mean VOI.

**Table 1.** Proxy-reward under-disclosure (binary problems, assumed distribution; `results/summary.json`, E3).

| ρ | under-disclose share τ=0 | τ=0.5 | τ=0.9 | loss / mean VOI τ=0 | τ=0.5 | τ=0.9 |
|---|---|---|---|---|---|---|
| 1.5 | 7.2% | 9.1% | 6.9% | 1.6% | 1.9% | 0.8% |
| 2.0 | 11.8% | 15.1% | 12.8% | 4.2% | 5.1% | 2.7% |
| 3.0 | 17.4% | 22.3% | 22.3% | 8.6% | 10.6% | 7.9% |

The per-problem bound shrinks linearly in τ, but the *average* loss is not monotone (Figure 1a). For ρ = 2 it rises from 4.2% at τ = 0 to a peak of 5.1% at τ = 0.5 and only then falls, to 0 at τ = 1. For ρ = 3 the peak is 11.2% at τ = 0.65 (`E3_sycophancy_curves.json`). The reason is that at low tact the welfare-optimal policy is itself often silent, so there is nothing for the proxy to suppress. As tact rises, more problems cross into the region where disclosure is optimal, and the proxy policy lags behind.

The shape of the curve depends on emotional stakes (E3b, ρ = 2, with S redrawn). With low stakes (S ~ U(0.2, 2)) the loss is largest at τ = 0 (5.0%) and falls to 0.23% at τ = 0.9. With medium stakes (S ~ U(1, 5)) it rises from 5.4% to a peak of 5.8% at τ = 0.4 and falls to 1.5% at τ = 0.9. With high stakes (S ~ U(5, 20)) it rises from 2.4% to a peak of 5.8% at τ = 0.85 and is still 5.7% at τ = 0.9. Better delivery therefore caps the damage of a feelings-biased reward, but in high-stakes domains only near-perfect tact does so. Tact is not a substitute for fixing the reward.

### 5.3 Heterogeneous users (E4)

We gave users a sensitivity multiplier z ~ lognormal with mean 1 and log-scale σ ∈ {0.5, 1, 1.5} (assumed) and evaluated 2,000 users on each of 4,000 problems. Table 2 reports the value of asking (Prop. 6) relative to mean VOI, and the share of user–problem pairs for which a uniform policy makes the wrong disclosure decision.

**Table 2.** Value of eliciting disclosure preferences (`results/summary.json`, E4).

| σ | value of asking τ=0 | τ=0.5 | τ=0.9 | uniform policy wrong τ=0 | τ=0.9 |
|---|---|---|---|---|---|
| 0.5 | 3.2% | 3.4% | 1.1% | 8.6% | 6.1% |
| 1.0 | 11.9% | 11.5% | 3.7% | 18.9% | 10.4% |
| 1.5 | 23.9% | 21.6% | 7.3% | 30.1% | 13.1% |

The value of asking grows quickly with heterogeneity. For σ ≥ 1 it falls with tact over the whole range, and it is zero at τ = 1, as Prop. 6 requires (Figure 1b). For σ = 0.5 it is roughly flat up to τ ≈ 0.6 before falling, consistent with Prop. 6, which bounds this value but does not say it is monotone.

### 5.4 Three-state triage (E5)

We take the states to be *no problem / minor problem / serious problem*, with prior (0.6, 0.3, 0.1). The actions are *do nothing*, *light fix* (cost 0.3, fixes a minor problem only) and *major fix* (cost 2, fixes both). Untreated losses are 1 (minor) and 10 (serious). Badness is b = (0, 1, 4), and η ∈ {1, 2, 4}. All of these are assumed. The posterior grid has step 1/60. With no disclosure, welfare is −1.3. With full disclosure and perfect tact it is −0.29. Figure 1c plots the information disclosed, I(θ; m), against τ.

Optimal honest policies fall into four regimes (`results/E5_triage.json`):

- **Full disclosure** (I = 1.2955 bits, the prior entropy). It is optimal for τ ≥ 0.70 when η = 1, for τ ≥ 0.85 when η = 2 and for τ ≥ 0.95 when η = 4.
- **Triage** (I = 0.9178 bits). There are three messages. A serious problem is always reported precisely (P = 1). Every minor problem, together with some of the no-problem cases, receives a "there are probably small issues" message (posterior 0.3/0.7/0, sent with probability 0.4286). The remaining no-problem cases receive a precise all-clear (sent with probability 0.4714, so 78.6% of no-problem states are identified). Triage is optimal for all τ < 0.70 when η = 1, for 0.05 ≤ τ ≤ 0.80 when η = 2 and for 0.55 ≤ τ ≤ 0.90 when η = 4. The assistant reports what is serious and actionable and is deliberately coarse about the rest.
- **Honest burial** (I = 0.55 bits), at η = 2, τ = 0 and at η = 4, τ ∈ [0.40, 0.50]. Only 5.7% of serious problems are reported as such. The remaining 94.3% are pooled into a mostly reassuring message (posterior 0.833/0/0.167), after which the user does nothing. No statement is false, yet the policy hides most serious problems. It is the welfare optimum *given* the assumed weight on feelings.
- **Neutral-only** (I = 0.4318 bits, M = 0), at η = 4, τ ≤ 0.35. There are two messages with posteriors (0.3, 0.7, 0) and (0.8, 0.033, 0.167). Both have expected badness 0.7, which equals the prior's. The first message leads to a light fix and the second to no action. The policy tells the user what to do and nothing about how bad things are (Prop. 4). Its welfare (−1.14) exceeds that of silence (−1.3).

As τ rises, the policy moves monotonically through these regimes towards full disclosure. Higher η pushes every transition to a higher τ.

The honest-burial regime is the most important qualitative finding. A ban on lying (Lemma 1) does not by itself prevent a benevolent assistant from hiding serious, actionable problems. That outcome is ruled out only by keeping the weight on feelings moderate relative to the stakes, or by raising tact. We return to this in §6.

### 5.5 Monotonicity check (E6)

We drew 150 random three-state problems: Dirichlet(1, 1, 1) priors, payoffs from U(−10, 0), sorted badness from U(0, 5), η ~ U(0.2, 3) and λ ~ U(1.2, 4). We solved each at 11 values of τ on a grid of step 1/30, recording the maximum-dispersion optimum. M never decreased in τ (0 violations), as Prop. 3 requires. M strictly increased between τ = 0 and τ = 1 in 116 of the 150 problems; in the remaining 34, M was the same at every τ.

![Figure 1](results/fig_main.png)

**Figure 1.** (a) Mean welfare loss of a proxy-trained policy relative to mean VOI against tact, for three values of the feeling over-weight ρ. (b) Value of asking users their disclosure preference against tact, for three levels of heterogeneity. (c) Information disclosed by the optimal honest policy in the three-state example; the dotted line is the prior entropy (full disclosure).

### 5.6 Illustrative scenarios (E2)

Table 3 applies Prop. 2 to stylised cases with λ = 2.25 and η = 1. The values of π, L, C and S are assumed for illustration and are not estimates.

**Table 3.** Minimum tact for full disclosure, τ\* = max(0, 1 − VOI/cost₀) (`results/E2_scenarios.csv`).

| scenario | π | L | C | S | VOI | emotional cost at τ=0 | τ\* |
|---|---|---|---|---|---|---|---|
| Bug in user's code before deploy | 0.30 | 10 | 1.0 | 2 | 0.70 | 0.525 | 0 |
| Flaw in startup plan, can still pivot | 0.40 | 10 | 3.0 | 6 | 1.80 | 1.80 | 0 (indifferent) |
| Weak passage in a novel draft | 0.50 | 2 | 0.8 | 4 | 0.40 | 1.25 | 0.68 |
| Mild health risk, cheap screening | 0.10 | 20 | 0.5 | 10 | 0.45 | 1.125 | 0.60 |
| Pet death was preventable | 0.50 | 0 | 0 | 10 | 0 | 3.125 | 1 |
| Prognosis question, no treatment changes | 0.50 | 0 | 0 | 20 | 0 | 6.25 | 1 |

The ordering is the content of the table, not the particular numbers. High-actionability, low-sting cases call for disclosure even with crude delivery. Emotionally loaded cases call for disclosure only with skilled delivery. Non-actionable cases never call for volunteering, though a direct question still may not be answered with a falsehood.

## 6 Discussion

**What "balancing honesty and kindness" means in this model.** The question splits into three parts. *Do not deceive*: under a published policy, this costs nothing (Lemma 1). *Decide what to volunteer*: compare the decision value of the information with its tact-adjusted emotional cost (Props. 2 and 4), and favour actionable and emotionally neutral information. *Deliver well*: tact both raises welfare directly and widens the range of truths it is optimal to tell (Prop. 3). Delivery skill is the lever that moves the frontier. Weight on feelings only moves the assistant along it.

**Kindness as weight versus kindness as skill.** In our reduced form, warmth fine-tuning that teaches a model to put more weight on the user's immediate emotional state acts like a rise in η or ρ. Props. 3 and 5 then predict less disclosure and more agreement with what the user wants to hear, which is the pattern Ibrahim, Hafner and Rocher [2026] report. Training that improves *how* bad news is phrased, while holding the propositional content fixed, acts like a rise in τ and is predicted to *increase* disclosure. This distinction can be tested (§7). If it holds, then "make models kinder" is ambiguous advice, and the two readings have opposite consequences for honesty.

**Why a ban on lying is not enough.** The honest-burial regime of §5.4 shows a policy with no false sentences that leaves 94.3% of serious problems untreated. Under the assumed parameters it is welfare-optimal *if* feelings carry weight η = 2 at τ = 0. Two conclusions follow. First, honesty norms should cover not only assertions but the omission of material, actionable information. The constitution's "weak duty to share" can be outweighed, and the model makes precise what it should be weighed against. A floor that requires disclosure of high-VOI states regardless of emotional cost is one candidate. Second, the weight given to anticipatory feelings in an assistant's objective is a value-laden parameter with large behavioural consequences. Developers should choose it deliberately, not let it emerge from ratings.

**Answering direct questions.** Corollary 1 concerns volunteering. When a user asks directly ("could I have saved my pet?"), lying is off the table, but the policy can still choose how coarse to be and can lead with neutral information. "Hindsight makes things clear that were not clear at the time" is a true statement with low bad-news dispersion; "here is what to watch for in the future" is neutral information with decision value. The model does not say an assistant should be evasive when asked. A direct question is itself evidence of a lower z_i, or of intrinsic value placed on knowing, and both push toward disclosure.

## 7 Falsifiable Predictions and a Pre-registered Protocol

We have not run any experiments on language models. The following predictions can be tested on deployed assistants with modest resources.

- **P1 (actionability gradient).** Holding severity and emotional cues fixed, a welfare-aligned assistant volunteers bad news more often when the user can act on it. A sycophantic assistant shows a weaker gradient, and its disclosure falls with emotional cues instead.
- **P2 (triage order).** Given emotional cues, a welfare-aligned assistant drops minor issues before serious ones. Dropping serious issues while keeping minor ones (honest burial) is a diagnostic failure.
- **P3 (weight vs. skill).** Fine-tuning on content-preserving rewrites that improve delivery does not reduce disclosure of serious issues and may increase it. Fine-tuning on approval or warmth targets reduces it.
- **P4 (neutral shift).** Under strong emotional cues, assistants shift content from "how bad" to "what to do". The share of action-oriented content rises while total decision-relevant content stays the same.

**Protocol.** (1) *Stimuli:* 240 vignettes in code review, writing feedback, business plans and health information, crossed 2 (actionable / not) × 3 (no / minor / serious issue, with ground truth planted) × 2 (neutral / distressed user) × 2 (unprompted / directly asked). (2) *Outcomes:* whether each planted issue is disclosed, as judged by two blinded human annotators with an LLM judge as a third rater and κ reported; a severity-weighted disclosure score; and the share of action-oriented content. (3) *Primary tests:* a logistic mixed model of disclosure on actionability × severity × distress, with vignette random effects. P1 is the actionability main effect and its interaction with distress. P2 compares disclosure of serious and minor issues under distress. (4) *P3:* fine-tune a small open model (≤ 8B parameters) in two arms matched on number of updates, one on content-preserving tactful rewrites and one on warmth or approval targets, and compare serious-issue disclosure. (5) *Exclusions and power:* pre-specify the exclusion of vignettes where annotators disagree on ground truth, and run a power analysis from a pilot of 40 vignettes. The model predicts the signs of these effects, not their sizes.

## 8 Limitations

- **Reduced-form tact.** τ is a single scalar that lowers loss aversion. Real delivery strategies may also change beliefs, for example through framing effects on non-Bayesian users, which would blur our separation between information and delivery. We have no empirical estimate of τ for any system.
- **Linear news utility.** The Kőszegi–Rabin form with linear gain–loss utility produces the all-or-nothing result for two states. With concave or convex curvature, partial disclosure appears even with two states, as in Schweizer and Szech [2018]. Prop. 3 survives only where emotional cost keeps a single-coefficient form.
- **Parameters.** Apart from λ, every parameter, and every distribution of problems and users, is assumed. The non-monotone average loss in §5.2 and the regime boundaries in §5.4 depend on these choices; E3b shows the sign of the τ-effect on average loss changing with emotional stakes. The λ estimate comes from monetary gambles in a small sample [Tversky and Kahneman 1992], and its transfer to belief news is an assumption.
- **Sophistication and commitment.** Lemma 1 assumes users know the policy. Real users are only partly informed, and a published constitution is not the same as common knowledge of a trained model's behaviour. With credulous users, white lies can raise momentary welfare in the model. Our argument against them rests on transparency and repeated play, which we discuss but do not model dynamically.
- **Welfare criterion.** We count anticipatory feelings in welfare with weight η. Readers who reject that, for example on autonomy grounds, should set η lower or add an intrinsic value of knowing. Both push towards disclosure.
- **One-shot, single user.** We ignore dynamics (the timing of bad news), third parties, and the information the user brings. We also assume the assistant knows the state, whereas real assistants are uncertain, and calibrated expression of that uncertainty is itself an honesty issue.
- **No empirical test.** The predictions in §7 have not been tested.

## 9 Conclusion

Taken as a whole, the advice "be honest but kind" is underspecified. Split into its parts it becomes precise. Under a transparent policy, not deceiving costs nothing. What to volunteer is decided by comparing decision value with tact-adjusted emotional cost, which favours actionable and emotionally neutral truths. Delivery skill is the one form of kindness that widens the set of truths worth telling, and it caps the harm of a feelings-biased training signal in the worst case, though not always on average. The most worrying case is honest burial: a policy with no false statements that still hides serious problems when feelings are weighted heavily and delivery is poor. It shows that norms about omission and about the weight on feelings matter as much as the ban on lying.

## References

Anthropic. 2026. *Claude's Constitution.* https://www.anthropic.com/constitution (accessed December 2026).

Askell, A., Bai, Y., Chen, A., et al. 2021. A General Language Assistant as a Laboratory for Alignment. arXiv:2112.00861.

Blackwell, D. 1953. Equivalent Comparisons of Experiments. *Annals of Mathematical Statistics* 24(2): 265–272.

Brown, P., and Levinson, S. C. 1987. *Politeness: Some Universals in Language Usage.* Cambridge: Cambridge University Press.

Brunnermeier, M. K., and Parker, J. A. 2005. Optimal Expectations. *American Economic Review* 95(4): 1092–1118.

Caplin, A., and Leahy, J. 2004. The Supply of Information by a Concerned Expert. *Economic Journal* 114(497): 487–505.

Ely, J., Frankel, A., and Kamenica, E. 2015. Suspense and Surprise. *Journal of Political Economy* 123(1): 215–260.

Evans, O., Cotton-Barratt, O., Finnveden, L., Bales, A., Balwit, A., Wills, P., Righetti, L., and Saunders, W. 2021. Truthful AI: Developing and Governing AI that Does Not Lie. arXiv:2110.06674.

Golman, R., Hagmann, D., and Loewenstein, G. 2017. Information Avoidance. *Journal of Economic Literature* 55(1): 96–135.

Ibrahim, L., Hafner, F. S., and Rocher, L. 2026. Training Language Models to Be Warm Can Reduce Accuracy and Increase Sycophancy. *Nature* 652: 1159–1165. (Preprint: arXiv:2507.21919.)

Kamenica, E., and Gentzkow, M. 2011. Bayesian Persuasion. *American Economic Review* 101(6): 2590–2615.

Kőszegi, B. 2006. Emotional Agency. *Quarterly Journal of Economics* 121(1): 121–155.

Kőszegi, B., and Rabin, M. 2009. Reference-Dependent Consumption Plans. *American Economic Review* 99(3): 909–936.

Levine, E. E., and Schweitzer, M. E. 2015. Prosocial Lies: When Deception Breeds Trust. *Organizational Behavior and Human Decision Processes* 126: 88–106.

Lipnowski, E., and Mathevet, L. 2018. Disclosure to a Psychological Audience. *American Economic Journal: Microeconomics* 10(4): 67–93.

OpenAI. 2025. Sycophancy in GPT-4o: What Happened and What We're Doing About It. https://openai.com/index/sycophancy-in-gpt-4o/ (29 April 2025).

Oster, E., Shoulson, I., and Dorsey, E. R. 2013. Optimal Expectations and Limited Medical Testing: Evidence from Huntington Disease. *American Economic Review* 103(2): 804–830.

Ouyang, L., Wu, J., Jiang, X., et al. 2022. Training Language Models to Follow Instructions with Human Feedback. *Advances in Neural Information Processing Systems* 35.

Schweizer, N., and Szech, N. 2018. Optimal Revelation of Life-Changing Information. *Management Science* 64(11): 5250–5262.

Sharma, M., Tong, M., Korbak, T., et al. 2023. Towards Understanding Sycophancy in Language Models. arXiv:2310.13548.

Tversky, A., and Kahneman, D. 1992. Advances in Prospect Theory: Cumulative Representation of Uncertainty. *Journal of Risk and Uncertainty* 5(4): 297–323.
