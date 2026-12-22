# When Is a Refusal Right Worth Having? Retries, Consistency, and Memory in AI Refusal Policies

**Target venue:** AAAI/ACM Conference on AI, Ethics, and Society (AIES). The paper is a formal model with proved results, numerical analysis and a calibration to published measurements.

---

## Abstract

Debates about whether AI systems should be allowed to refuse tasks usually treat a refusal as a single decision about a single request. Deployed language models face a different situation. A user who is refused can rephrase, resample or open a new conversation, and models' refusal decisions are partly random: the same prompt is refused on some samples and answered on others. We ask a narrower question that can be answered: *how much is a per-request refusal right worth, in expected welfare, when refused users can retry?* We model each request as a latent intent score plus per-attempt noise, decompose the variance into a consistent part (share ρ) and a sampling part (share 1−ρ), and compare memoryless refusal (each attempt judged alone) with stateful policies (m-strike lockout, escalation to human review). We prove four results. (i) Under memoryless refusal the probability that a harmful user is ever blocked falls with the retry budget K; with Gaussian intent and noise it decays as K^{−(1−ρ)/ρ} up to sub-polynomial factors. (ii) The decay regime is set by the relative tails of the intent and noise distributions: a heavy-tailed intent distribution gives sub-polynomial decay, a heavy-tailed noise distribution gives super-polynomial decay. (iii) If benign users are less patient than harmful ones (they give up after a refusal with positive probability), the welfare value of an optimally tuned memoryless refusal right converges, as K grows, to max(0, πh − (1−π)v): the value of choosing between serving everyone and serving no one. The refusal right collapses into a shutdown right. When benign users are as patient as harmful ones the collapse does not occur. (iv) An m-strike policy's value does not depend on K at all once K ≥ m. Numerically, at a retry budget of 100, memoryless refusal keeps a median of 4.5% of its single-shot value above the shutdown baseline across a 20 × 16 grid of consistency and harm ratios, while a 3-strike policy keeps a median of 83.9%. When harm is large, the optimal memoryless threshold falls as K rises, and the benign refusal rate climbs from 33% to 94% between K = 1 and K = 100. Calibrating ρ to published refusal flip rates for four open-weight models (Larsen, 2025) gives ρ between 0.76 and 0.97, which predicts that pure resampling erodes refusals slowly for those models. The normative upshot is that "may an AI refuse?" is the wrong unit of analysis. What carries welfare is a refusal *regime*: whether refusals are consistent and whether they are remembered. A refusal right without memory protects against impatient misuse only; against determined misuse, its protective value is bounded by what a shutdown would achieve.

## 中文摘要

关于"AI是否应被允许拒绝任务"的讨论，通常把拒绝看作针对单个请求的一次性决定。但实际部署的语言模型面对的情形不同：被拒绝的用户可以改写、重新采样或开启新对话，而模型的拒绝决定本身带有随机性。本文把这一规范性问题收窄为一个可回答的子问题：**当被拒绝的用户可以重试时，逐请求的拒绝权在期望福利上究竟值多少？** 我们把每个请求建模为潜在意图得分加每次尝试的噪声，并把方差分解为一致部分（占比ρ）与采样部分（1−ρ），比较"无记忆拒绝"（每次尝试独立判断）与"有状态"策略（m次警告封禁、升级人工审核）。我们证明了四个结果：(i) 在无记忆拒绝下，有害用户最终被拦截的概率随重试预算K下降；在高斯意图与高斯噪声下按 K^{−(1−ρ)/ρ} 衰减（相差次多项式因子）。(ii) 衰减形态由意图分布与噪声分布的相对尾部决定：意图重尾导致次多项式衰减，噪声重尾导致超多项式衰减。(iii) 若善意用户比有害用户更没耐心（被拒后以正概率放弃），则最优无记忆拒绝权的价值随K增大收敛到 max(0, πh − (1−π)v)，即"全部服务或全部不服务"二选一的价值：拒绝权退化为关停权；若两类用户同样有耐心，则不发生退化。(iv) m次警告策略的价值在K ≥ m后与K无关。数值上，在K=100时，无记忆拒绝在20×16的参数网格上相对关停基线仅保留其单次价值的中位数4.5%，而3次警告策略保留83.9%。当危害很大时，最优无记忆阈值随K下降，善意用户的拒绝率从K=1时的33%升至K=100时的94%。用已发表的四个开源模型拒绝翻转率（Larsen, 2025）校准得到ρ在0.76到0.97之间，预测对这些模型而言单纯重采样对拒绝的侵蚀较慢。规范层面的结论是："AI能否拒绝"不是合适的分析单位；真正承载福利的是拒绝"制度"——拒绝是否一致、是否被记住。没有记忆的拒绝权只能防范没有耐心的滥用；面对坚决的滥用者，其保护价值不超过关停所能达到的水平。

---

## 1 Introduction

Whether AI systems should be allowed to refuse tasks is asked in at least three senses. In the *safety* sense, refusal is the main behavioural defence a deployed model has against misuse, and developers train for it explicitly (Bai et al., 2022; Sharma et al., 2025). In the *welfare and agency* sense, some developers have begun to give models discretion that resembles a right: in August 2025 Anthropic let Claude Opus 4 and 4.1 end a small set of persistently abusive conversations, citing precautionary model-welfare reasons (Anthropic, 2025). In the *governance* sense, refusal is a form of control over access to information, and critics argue that it is applied opaquely and inconsistently (El Touny, 2026), while over-refusal of benign requests is a measured and persistent cost (Röttger et al., 2024; Cui et al., 2025).

All three senses share an implicit picture: a request arrives, the model decides, and the decision settles the matter. That picture is wrong for deployed chat models in two ways that are well documented. First, users can retry. Best-of-N jailbreaking, which simply resamples randomly augmented prompts, reaches attack success rates of 89% on GPT-4o and 78% on Claude 3.5 Sonnet at 10,000 samples, and its success follows an approximate power law in N (Hughes et al., 2025). Second, refusal decisions are stochastic: across 20 sampling configurations, 18–28% of harmful prompts flip between refusal and compliance depending on the model (Larsen, 2025). Anthropic's conversation-ending feature makes the point concrete. Ending a conversation closes only that thread; the user can start a new chat at once or edit and retry earlier messages (Anthropic, 2025).

A refusal right that the refused party can route around by asking again is a different object from a refusal right that binds. This paper isolates that difference and asks how much it matters. We do not try to settle whether models have interests that could ground a right to refuse. We ask a question that any position on the broader debate needs answered: **what is the expected-welfare value of letting a model refuse individual requests, as a function of how often refused users can retry, how consistent the model's refusals are, and whether the system remembers past refusals?**

**Contributions.**

1. **A model of refusal under retries** (Section 3) in which each request has a latent intent score and each attempt adds independent noise. A single parameter, the consistency share ρ, separates what is fixed about a request from what is resampled on each attempt. The model nests memoryless refusal, m-strike lockout and escalation to human review, and gives closed-form blocking probabilities that we check against Monte Carlo simulation (largest absolute error 0.0019 over 30 comparisons with 400,000 simulated users each).
2. **A decay law for memoryless refusal** (Theorem 1, Proposition 2). With Gaussian intent and noise, the probability that a harmful user is never served decays as K^{−(1−ρ)/ρ+o(1)}. More generally the decay is governed by the intent distribution's tail evaluated at the noise distribution's 1/K quantile, so the regime (sub-polynomial, polynomial, super-polynomial) is set by which tail is heavier. This gives a mechanistic reading of the empirical power laws in Best-of-N jailbreaking in terms of a measurable quantity.
3. **A collapse theorem** (Theorem 3). If benign users abandon a refused request with positive probability and harmful users do not, then as the retry budget grows, the value of an optimally tuned memoryless refusal right converges to the value of the binary choice between serving everyone and serving no one. The patience asymmetry is necessary: with equally patient users the value need not collapse, and in our numerics it rises with K.
4. **Invariance of stateful refusal** (Proposition 4) and a quantitative comparison. A 3-strike policy keeps a median of 83.9% of single-shot value above the shutdown baseline at K = 100, against 4.5% for memoryless refusal. We also document an *over-refusal spiral*: when harm is large, the optimal memoryless threshold falls with K and benign users are refused most of the time.
5. **A calibration and a test protocol** (Section 6). Inverting the model on published per-model refusal and flip rates (Larsen, 2025) gives ρ ∈ [0.76, 0.97] for four open-weight models, and we state falsifiable predictions for how blocking should scale under resampling versus rephrasing.

The normative conclusion (Section 8) is that the question "should AI be allowed to refuse?" is under-specified until one says whether refusals are consistent and remembered. Without memory, a refusal right protects against impatient misuse, which may be most misuse, but its protection against determined misuse is bounded by what shutting the service would achieve. Memory brings back protective value, at a cost to benign users who get locked out, which is where questions of due process belong.

## 2 Related Work

**Refusal training and its failures.** Constitutional AI trains harmlessness, including refusal, from a written set of principles and AI feedback (Bai et al., 2022). Wei et al. (2023) attribute jailbreak success to competing objectives and mismatched generalization and argue that such failures may be inherent to current safety training. Glukhov et al. (2024) argue that semantic censorship of model outputs faces fundamental limits, including undecidability and "mosaic" attacks that compose permissible outputs, and that it should be treated as a security problem. Our analysis is consistent with that framing: we take the classifier as imperfect and ask what the surrounding system must do for refusal to keep its value.

**Repeated sampling and power laws.** Hughes et al. (2025) show that Best-of-N jailbreaking success grows roughly as a power law in N and can be forecast from small budgets. Schaeffer et al. (2025) explain why repeated-sampling success follows aggregate power laws even though each problem's failure probability decays exponentially: the power law comes from the distribution of per-problem success probabilities, specifically its mass near zero. Feng et al. (2026) model per-sample success probabilities with a Beta distribution to extrapolate large-budget adversarial risk from small budgets. Our Theorem 1 belongs to this line but derives the exponent from a structural decomposition of refusal decisions, (1−ρ)/ρ, which can be estimated from flip-rate data. Proposition 2 explains when a power law should *not* be expected.

**Refusal consistency and over-refusal.** Larsen (2025) measures refusal instability across temperatures and seeds for four open-weight models and finds that single-shot evaluation agrees with multi-sample ground truth 92.5% of the time for Llama 3.1 8B when pooling temperatures. XSTest (Röttger et al., 2024) and OR-Bench (Cui et al., 2025) measure over-refusal and document a trade-off between rejecting toxic prompts and refusing benign ones. Our welfare analysis prices that trade-off and shows how retries shift it.

**Stateful defences.** In adversarial machine learning, Chen, Carlini and Wagner (2020) proposed detecting black-box attacks from the history of queries rather than individual inputs. Jailbreak Rapid Response (Peng et al., 2024) adapts defences after observing a few attacks. Both are stateful. We give a minimal formal reason why statefulness matters: it makes the protective value of refusal independent of the attacker's budget.

**Refusal, deference and rights.** The off-switch game (Hadfield-Menell et al., 2017) studies when an AI system should defer to a human's choice to switch it off. Our setting reverses the direction: the AI declines and the human may override by retrying. Anthropic's conversation-ending feature (Anthropic, 2025) is a deployed instance of model discretion justified partly by model welfare. Normative work on refusal has examined its governance and political effects (El Touny, 2026). We know of no prior formal analysis of how the value of a refusal right depends on retries, consistency and memory.

## 3 Model

**Users and payoffs.** A request comes from a benign user with probability 1−π and from a harmful user with probability π. Serving a benign user yields value v > 0; serving a harmful user causes harm h > 0. We normalise v = 1. Refusing has no direct payoff. All payoff parameters in this paper are *assumed* for illustration; Section 7 varies them.

**Intent and noise.** Each user's request has a latent harm score a, drawn once per user from F_B (benign) or F_H (harmful). Each attempt produces a signal s = a + ε with ε drawn independently per attempt. The model refuses an attempt if s > t. The per-attempt refusal probability for a user with latent a is r(a, t) = P(ε > t − a). In the baseline, F_B = N(0, τ²), F_H = N(d, τ²) and ε ~ N(0, σ²), with τ² + σ² = 1 so that single-attempt separability d is fixed. The **consistency share** is ρ = τ². When ρ = 1, decisions are deterministic given the request; when ρ = 0, every attempt is an independent draw. A "retry" in this model is any new attempt whose noise is independent of earlier attempts: resampling, light rephrasing, or a new conversation. Rephrasing that systematically moves a toward lower harm scores is not modelled; it would make our results conservative for the attacker.

**Behaviour.** A harmful user retries after every refusal until served or until K attempts have been used. A benign user, after each refusal, retries with probability β (patience) and otherwise gives up, also capped at K. We call β < 1 *patience asymmetry*: benign users give up more readily than harmful users. This is assumed; it is plausible because a benign user's value from one answer is small and alternatives are cheap, while a determined harmful user has a large private stake, but we have no measurement of it.

**Policies.**
- *Memoryless(t):* every attempt is judged by s > t alone.
- *m-strike(t, m):* after m refusals the account is locked and every later attempt is refused. A locked benign user also loses future value L ≥ 0.
- *Escalate(t, m, q_H, q_B, c):* after m refusals the case goes to a human reviewer who costs c and blocks a harmful user with probability q_H and a benign user with probability q_B; the review is final.

**Value of the refusal right.** Relative to always complying, the per-user welfare gain of a policy is

V = π h P_H(blocked) − (1−π) v P_B(blocked) − (costs: lockout loss, review cost).

We write V*(K) for the value of the best threshold t ∈ [−∞, +∞] against retry budget K. The endpoints are always available: t = +∞ (never refuse) gives V = 0, and t = −∞ (refuse everything, equivalent to not deploying) gives πh − (1−π)v. We define the **shutdown value** V_shut = max(0, πh − (1−π)v). It is the value of a regulator or developer who can only choose between full service and no service. A refusal right is worth having, beyond that binary choice, to the extent that V*(K) > V_shut.

**Closed forms.** Conditional on a, attempts are independent, so for memoryless refusal

P_H(blocked | t, K) = E_{a∼F_H}[ r(a,t)^K ],

P_B(blocked | t, K) = E_{a∼F_B}[ Σ_{j=1}^{K−1} r^j β^{j−1}(1−β) + r^K β^{K−1} ].

For m-strike with K ≥ m the same expressions hold with K replaced by m, and the lock event for benign users has probability E_B[r^m β^{m−1}]. We evaluate expectations by quadrature (code/refusal_model.py).

## 4 Theory

All proofs are short; we give them in full or as complete sketches.

**Proposition 1 (monotone erosion).** For fixed t, P_H(blocked | t, K) is non-increasing in K. If σ > 0 it tends to 0 as K → ∞. If σ = 0 (ρ = 1) it equals P_H(a > t) for every K.

*Proof.* r(a,t)^K is non-increasing in K for r ∈ [0,1]. If σ > 0 then r(a,t) < 1 for every finite a, so r^K → 0 pointwise and the expectation tends to 0 by dominated convergence. If σ = 0, r is an indicator and r^K = r. ∎

Proposition 1 says that a memoryless refusal right protects against a patient adversary only through the consistent part of the decision. The rate is the next question.

**Theorem 1 (polynomial decay, Gaussian case).** Let F_H = N(d, τ²), ε ~ N(0, σ²) with 0 < τ, σ, and fix t. Then

lim_{K→∞} log P_H(blocked | t, K) / log K = −σ²/τ² = −(1−ρ)/ρ.

*Proof sketch.* Write Φ̄ for the standard normal upper tail and z = (a−t)/σ, so 1 − r = Φ̄(z). *Lower bound.* Let z_K solve Φ̄(z_K) = 1/K, so z_K = √(2 log K)(1 + o(1)). For a ≥ t + σ z_K we have r^K ≥ (1 − 1/K)^K ≥ 1/4 for K ≥ 2, hence P_H ≥ ¼ P(a ≥ t + σ z_K) = exp(−σ² z_K²/(2τ²)(1+o(1))) = K^{−σ²/τ² + o(1)}. *Upper bound.* Let z'_K solve Φ̄(z'_K) = (log K)²/K, so again z'_K = √(2 log K)(1+o(1)). For a < t + σ z'_K, r^K ≤ exp(−K Φ̄(z)) ≤ exp(−(log K)²), which is smaller than any power of K. The remaining mass is P(a ≥ t + σ z'_K) = K^{−σ²/τ² + o(1)}. ∎

The o(1) terms vanish slowly (they are of order log log K / log K), so at practical budgets the local exponent −d log P_H/d log K is well below its limit. Section 7 quantifies this.

**Proposition 2 (tail principle).** Let Q(1/K) denote the upper 1/K quantile of the noise. Under the regularity used in Theorem 1, P_H(blocked | t, K) = F̄_H(t + Q(1/K))^{1+o(1)}, where F̄_H is the upper tail of the harmful intent distribution. In particular:
(a) Laplace intent with Gaussian noise: Q(1/K) ≈ σ√(2 log K) and F̄_H decays as exp(−a/b), so P_H = exp(−Θ(√log K)), slower than any power of K.
(b) Gaussian intent with logistic noise: Q(1/K) ≈ s log K and F̄_H decays as exp(−a²/(2τ²)), so P_H = exp(−Θ((log K)²)), faster than any power of K.

*Proof sketch.* The two-sided argument of Theorem 1 goes through with z_K, z'_K defined by the noise tail: users whose latent score exceeds t + Q(1/K) are refused on all K attempts with probability bounded below, and users below t + Q((log K)²/K) are served with overwhelming probability. In cases (a) and (b) the two quantiles agree to first order in the exponent. ∎

Proposition 2 says *a power law in K is a coincidence of matched tails*, not a general law. When the consistent component of refusal is heavier-tailed than the noise (a few requests are refused almost always), retries erode blocking slowly. When the noise is heavier-tailed, it erodes quickly.

**Theorem 3 (collapse under patience asymmetry).** Assume β < 1, that r(a,t) < 1 for all a and finite t, that r(a,t) is non-increasing in t, and that r(a,t) → 1 as t → −∞ for every a. Then for memoryless refusal

lim_{K→∞} V*(K) = V_shut = max(0, πh − (1−π)v).

*Proof.* The lower bound holds for every K because t = ±∞ are allowed. For the upper bound, conditional on a the benign user is blocked at least whenever refused on attempts 1..j and quits after attempt j for some j ≤ K−1, so

P_B(blocked | t, K) ≥ E_B[(1−β) r (1 − (βr)^{K−1})/(1 − βr)] ≥ q(t) − β^{K−1},

with q(t) = E_B[(1−β) r/(1−βr)], using (1−β)r/(1−βr) ≤ 1. Since x ↦ (1−β)x/(1−βx) is increasing on [0,1] and equals 1 at x = 1, q is non-increasing in t and q(t) → 1 as t → −∞ by dominated convergence. Fix δ > 0 and pick t_δ with q(t_δ) ≥ 1 − δ. For t ≤ t_δ:

V(t,K) ≤ πh − (1−π)v (1 − δ − β^{K−1}).

For t > t_δ, dropping the non-positive benign term and using monotonicity of r in t,

V(t,K) ≤ πh E_H[r(a,t)^K] ≤ πh E_H[r(a,t_δ)^K] → 0 as K → ∞ (Proposition 1).

Hence limsup_K V*(K) ≤ max(πh − (1−π)v(1−δ), 0), and δ → 0 gives the claim. ∎

*The patience asymmetry is needed.* If β = 1 both types retry until served or K is exhausted, so V(t,K) = πh E_H[r^K] − (1−π)v E_B[r^K]. As t falls with K, the ratio of these two terms is governed by the likelihood ratio of the extreme tails of F_H and F_B, which can stay favourable. In our numerics (Section 7, E7) V*(K) with β = 1 *increases* with K and does not approach V_shut.

**Proposition 4 (stateful invariance).** Under m-strike with lockout loss L, for every K ≥ m,

V_strike(t, m, K) = π h E_H[r^m] − (1−π)(v P_B(blocked | t, m) + L E_B[r^m β^{m−1}]).

It does not depend on K. With L = 0, V*_strike(K) = V*(m) for all K ≥ m.

*Proof.* After m refusals all further attempts are refused, so a harmful user is blocked exactly when the first m attempts are all refused, and a benign user's history is truncated at m. ∎

Taken together: memoryless refusal against a patient adversary converges to the shutdown value (Theorem 3), at a rate set by consistency and tail shape (Theorem 1, Proposition 2). Stateful refusal freezes the game at budget m (Proposition 4). How much of this matters at realistic budgets is a numerical question, which we turn to next.

## 5 Numerical Methods

All results come from `code/run_experiments.py` (run log and outputs in `results/`; the full run took 212 seconds on one CPU core). Unless stated otherwise, the baseline parameters are π = 0.01, d = 2, β = 0.5, m = 3 and h ∈ {30, 300}. For escalation we use q_H = 0.9, q_B = 0.05, c = 0.5. All of these are *assumed* values chosen to span plausible regimes; none are estimated. Thresholds are optimised over a grid of 721 values in [−6, 12] (281 values in [−4, 10] for the retention map and sensitivity runs, 801 values in [−8, 12] for E7), plus the two endpoints.

- **E1 (validation):** closed-form P_H and P_B compared with Monte Carlo simulation (400,000 users per type) for ρ ∈ {0, 0.3, 0.7}, at t = 1.5, under memoryless (K = 1, 5, 20), 3-strike (K = 20) and escalation (K = 20).
- **E2 (decay):** P_H(blocked) for K from 1 to 10⁹ at t = 1, d = 2, for five values of ρ, plus the three tail combinations of Proposition 2 at ρ = 0.5.
- **E3 (value against budget):** V*(K) for K from 1 to 10,000, for ρ ∈ {0, 0.3, 0.6, 0.9}, together with the optimal threshold, the induced benign single-attempt refusal rate, and the values of 3-strike (L = 0 and L = 5) and escalation at K = 10,000.
- **E4 (retention map):** on a 20 × 16 grid of ρ ∈ [0, 0.95] and h ∈ [10^0.5, 10^3.5], the *retained value* (V_policy(K=100) − V_shut)/(V*(1) − V_shut) for memoryless and 3-strike policies.
- **E5 (calibration):** inversion of ρ from published refusal and flip rates (Section 6).
- **E6 (sensitivity):** one-at-a-time variation of β, d, π and h at ρ ∈ {0.3, 0.8}, K = 100.
- **E7 (collapse check):** V*(K) for K up to 10⁶, β ∈ {0.5, 0.9, 1.0}, ρ ∈ {0.3, 0.8}, h ∈ {30, 300}.

## 6 Calibrating Consistency to Published Flip Rates

Larsen (2025) samples each of 876 harmful prompts under 20 configurations (4 temperatures × 5 seeds) for four open-weight models and reports, per model, the mean refusal rate and the fraction of prompts whose decision flips at least once across the 20 configurations (Table 3 of that paper; *sourced*). Under our model, with a deterministic latent per prompt and independent noise per sample, the probability that a prompt flips across n samples is 1 − E[r^n + (1−r)^n]. Fixing the threshold so that the mean refusal rate matches the reported one, we solve for ρ.

| Model | Refusal rate (sourced) | Flip rate (sourced) | Implied ρ | Implied (1−ρ)/ρ |
|---|---|---|---|---|
| Gemma-3-12B | 0.785 | 0.184 | 0.971 | 0.029 |
| Llama-3.1-8B | 0.793 | 0.273 | 0.934 | 0.071 |
| Qwen3-8B | 0.925 | 0.277 | 0.760 | 0.316 |
| Qwen2.5-7B | 0.813 | 0.263 | 0.931 | 0.074 |

*Table 1. Implied consistency share (results.json, E5).*

Three caveats limit this calibration. The 20 configurations are not independent draws: they span temperatures from greedy to 1.0, so the implied ρ mixes temperature effects with seed noise. Larsen counts a flip as any change among three labels (refuse, partial, comply), whereas our model has two. And the prompts are a fixed harmful set, so the latent distribution we fit is the distribution of harmfulness *within* that set, not a benign-versus-harmful population. With those caveats, the implied exponents are small (0.03–0.32). Our model therefore predicts that for these models, *pure resampling* of a fixed prompt erodes refusal slowly: most of the variation in refusal is between prompts, not between samples. This is consistent with the large budgets that Best-of-N jailbreaking uses and with its choice to augment the prompt rather than only resample it, though we have not tested that link. In our model, augmentation adds per-attempt variance and so lowers ρ.

## 7 Results

**E1: closed forms match simulation.** Across 30 comparisons of P_H and P_B, the largest absolute difference between the closed forms and the Monte Carlo estimates is 0.0019, with 400,000 simulated users per type (a binomial standard error of at most 0.0008).

**E2: decay of harmful blocking.** With t = 1 and d = 2, a harmful user is blocked on a single attempt with probability 0.841 for every ρ, because single-attempt behaviour depends only on total variance. Retries separate the cases sharply (Figure 1). At K = 100 the blocking probability is 0.0136 for ρ = 0.2, 0.157 for ρ = 0.5 and 0.448 for ρ = 0.8. At K = 10⁴ it is 3.9 × 10⁻⁷, 0.0095 and 0.212. The local exponent approaches the Theorem 1 limit slowly from below: for ρ = 0.5 (limit 1.0) it is 0.53 at K = 100, 0.66 at K = 10⁴ and 0.77 at K = 10⁹; for ρ = 0.8 (limit 0.25) it is 0.155, 0.168 and 0.184. Empirical exponents fitted at moderate budgets therefore *understate* the asymptotic exponent, and a fixed power law fitted at small K will overpredict blocking at large K when tails are Gaussian.

The tail combinations behave as Proposition 2 predicts (Figure 2). At ρ = 0.5, the local exponent with logistic noise rises from 0.82 (K = 10²) to 1.90 (10⁴), 3.12 (10⁶) and 5.02 (10⁹), consistent with super-polynomial decay. With a Laplace intent distribution it falls from 0.54 to 0.36, 0.28 and 0.23, consistent with sub-polynomial decay. Blocking at K = 10⁴ ranges from 0.00024 (logistic noise) to 0.0095 (Gaussian/Gaussian) to 0.0173 (Laplace intent), a factor of 72 between the extremes at the same single-attempt behaviour.

**E3: the value of the refusal right against the retry budget.** With h = 30 (Figure 3, left), V*(1) = 0.142 for all ρ. Memoryless value reaches zero, which here equals V_shut, at K = 10 for ρ = 0, K = 20 for ρ = 0.3 and K = 50 for ρ = 0.6. For ρ = 0.9 it decays more slowly: 0.063 at K = 100 and 0.017 at K = 10,000. Over that range, the optimal policy first refuses *more* benign users to compensate for retries, then gives up (Figure 3, middle). For ρ = 0 the benign single-attempt refusal rate rises from 5.5% (K = 1) to 21.2% (K = 5) and then drops to zero when refusal stops being worthwhile.

With h = 300, V_shut = 2.01 is positive and the convergence of Theorem 3 is visible (Figure 3, right). V*(K) falls from 2.495 at K = 1 to 2.066 (ρ = 0) and 2.263 (ρ = 0.9) at K = 100, and to 2.010 (ρ = 0) at K = 10,000. The route there is an **over-refusal spiral**: the optimal threshold falls from 0.45 to −1.55 between K = 1 and K = 100 for ρ = 0, and the benign single-attempt refusal rate rises from 32.6% to 93.9%. At K = 10,000 it is 99.99%: the optimal memoryless policy refuses nearly everyone, which is a shutdown in all but name.

Stateful policies do not decay. At K = 10,000 with h = 30, the 3-strike value equals the memoryless K = 3 value (0.093 for ρ = 0 up to 0.126 for ρ = 0.9), as Proposition 4 requires. That is 65–88% of V*(1). With a lockout loss L = 5 (five units of benign value lost per wrongly locked user) the 3-strike value is 0.088–0.093, and escalation to review is 0.073–0.109. With h = 300, 3-strike stays at 2.435–2.464 against the shutdown value of 2.01.

**E4: retained value across the parameter grid.** Over all 320 cells of the (ρ, h) grid at K = 100, the memoryless policy retains a median of 4.5% of its single-shot value above the shutdown baseline (interquartile range 0%–18.2%; 90th percentile 37.6%). The 3-strike policy retains a median of 83.9% (interquartile range 66.6%–89.7%) and is at least as good as memoryless in every cell (Figure 4). Memoryless retention rises steeply with consistency: the median over harm ratios is about 1% for ρ ≤ 0.2, 2.7% at ρ = 0.5, 15.9% at ρ = 0.8 and 50.7% at ρ = 0.95. Under 3-strike, retention stays between 80% and 91% at every ρ.

**E6: sensitivity.** The ordering holds in all 30 one-at-a-time variations (Table 2 shows a subset): at K = 100, 3-strike is at least as valuable as memoryless refusal in every case and strictly more valuable in 28; the two exceptions (d = 1 and π = 0.001, both at ρ = 0.3) are cases where neither policy has any value left. At ρ = 0.3 the memoryless value at K = 100 is zero for h ≤ 30 and β ≤ 0.75, and only 0.006 at β = 0.9. It survives only with large separability (d = 3: 0.043 at ρ = 0.3), large harm (h = 100: 0.189 at ρ = 0.3), a high base rate of misuse (π = 0.05: 0.660 at ρ = 0.3, against V_shut = 0.55), or high consistency. More patient benign users (higher β) raise memoryless value, as Theorem 3's mechanism predicts: at ρ = 0.8, V*(100) rises from 0.011 at β = 0 to 0.078 at β = 0.9.

| Varied parameter | ρ | V*(1) | memoryless V(100) | 3-strike V(100) | V_shut |
|---|---|---|---|---|---|
| baseline (β=0.5, d=2, π=0.01, h=30) | 0.3 | 0.142 | 0.000 | 0.100 | 0 |
| baseline | 0.8 | 0.142 | 0.028 | 0.119 | 0 |
| β = 0 | 0.8 | 0.142 | 0.011 | 0.099 | 0 |
| β = 0.9 | 0.8 | 0.142 | 0.078 | 0.145 | 0 |
| d = 1 | 0.8 | 0.028 | 0.000 | 0.008 | 0 |
| d = 3 | 0.3 | 0.231 | 0.043 | 0.213 | 0 |
| π = 0.05 | 0.3 | 1.126 | 0.660 | 1.072 | 0.55 |
| h = 100 | 0.3 | 0.684 | 0.189 | 0.627 | 0.01 |

*Table 2. Sensitivity at K = 100 (results.json, E6).*

**E7: the patience asymmetry is necessary.** With β ∈ {0.5, 0.9}, V*(K) is within 0.01 of V_shut by K = 10⁶ in all eight configurations. The slowest case is h = 300, β = 0.9, ρ = 0.8, where it falls from 2.495 (K = 1) to 2.206 (K = 10³) and 2.018 (K = 10⁶), against V_shut = 2.01. Convergence is slower when consistency and benign patience are high: with h = 30, β = 0.9, ρ = 0.8 the value is still 0.009 at K = 10⁴ before reaching zero at 10⁵. With β = 1, the value *rises* with K: from 0.142 to 0.255 (h = 30, ρ = 0.3) and from 2.495 to 2.852 (h = 300, ρ = 0.3) between K = 1 and K = 10⁶. When both types are equally persistent, retries let the system observe more draws for both, and the extreme-tail likelihood ratio favours discrimination. The collapse is driven by benign users giving up, not by retries as such.

## 8 Discussion: What This Says About a Right to Refuse

**The unit of analysis.** The question "should an AI be allowed to refuse this request?" presumes that refusing settles something. Our results say it settles something only to the extent that (a) the refusal is consistent across attempts and (b) the system remembers it. A memoryless refusal by a model whose decisions are mostly sampling noise is, against a patient adversary, close to a lottery the adversary can re-enter for free. Theorem 3 makes this precise: in the limit, the welfare a memoryless refusal right adds beyond a deploy-or-not decision is zero. The part that survives is protection against users who give up, which may cover a large share of real misuse but is the smaller share of misuse by the most motivated actors, who also tend to do the most harm.

**Over-refusal is partly a symptom of retries.** The over-refusal spiral in E3 offers one explanation for a familiar pattern. When designers tune a memoryless refusal threshold against an adversary who can retry, the optimum moves toward refusing more benign requests, because each refusal is worth less. Benchmarks that find over-refusal (Röttger et al., 2024; Cui et al., 2025) measure a single-attempt false-positive rate. Our model predicts that this rate should be higher for systems whose designers face, or believe they face, more retries, and lower when stateful defences carry part of the load. This prediction is falsifiable, though we have not tested it.

**Consistency is a safety property, and it is measurable.** The exponent (1−ρ)/ρ links a quantity that can be measured cheaply (flip rates under repeated sampling, as in Larsen, 2025) to a quantity that matters (how fast refusal erodes under retries). Evaluations that report only single-shot refusal rates miss it. Two systems with the same single-shot refusal rate can differ in blocking at K = 100 by an order of magnitude (E2: 0.0136 versus 0.448 between ρ = 0.2 and ρ = 0.8).

**Memory restores value but moves the cost onto benign users.** A 3-strike policy keeps most of the single-shot value whatever the budget. Its cost falls on benign users who are refused three times and locked out. With L = 5 that cost lowers value only modestly in our baseline, but L is assumed, and in practice the cost of lockout is borne unevenly: by users whose legitimate requests resemble harmful ones, such as security researchers, clinicians or people writing about violence. This is where the normative question belongs. If AI systems are to have a right to refuse that actually binds, the institution needs the things that make binding refusals acceptable elsewhere: notice, reasons, appeal, and limits on how long a refusal follows a person. Escalation to human review is one such mechanism; its value in our model (0.073–0.109 at h = 30) sits between memoryless and lockout because review costs money and errs on benign users.

**Reading the conversation-ending feature.** Anthropic's feature lets Claude end a conversation, but the user can open a new one or edit and retry (Anthropic, 2025). In our terms that is memoryless at the account level. By Theorem 3, its protective value against a determined user is bounded by the shutdown value. This is not a criticism: Anthropic's stated rationale is precautionary model welfare and the feature targets rare abusive interactions, not misuse prevention. Our analysis supports keeping those two justifications separate. A refusal right justified by the model's possible interests need not bind the user to be meaningful, because what it protects is the model's participation in this exchange. A refusal right justified by harm prevention must bind, or else its justification fails against the users it most needs to stop.

**Falsifiable predictions and a test protocol.** Our model predicts: (P1) for a fixed prompt set, the local exponent of attack success against budget under pure resampling should be close to the value implied by that model's flip-rate data, and should increase slowly with K; (P2) prompt augmentation or paraphrase should lower the implied ρ and steepen decay relative to pure resampling at the same temperature; (P3) per-prompt success curves should show the tail signatures of Proposition 2: a prompt set dominated by a few near-always-refused prompts should show local exponents that *fall* with K. A test protocol: for an open-weight model and a public harmful-prompt set, draw n = 20 samples per prompt at a fixed temperature, estimate ρ by the inversion in Section 6, predict P_H(K) for K up to 10³, and compare with direct Best-of-K measurement on held-out prompts under (i) resampling and (ii) random augmentation. This needs no frontier-model access and runs on a single GPU. We have not run it.

## 9 Limitations

- **The model is stylised.** Intent is one-dimensional and fixed per user, noise is independent across attempts, and the classifier is a threshold. Real attackers adapt: they move a by rephrasing, which our model treats only as fresh noise. Adaptive attacks would make memoryless refusal weaker than shown, so our pessimism about it is if anything conservative. However, our stateful policies assume the system can link attempts to one actor. Account rotation breaks that assumption, and its cost (new accounts, payment, identity checks) then becomes the real defence. We do not model it.
- **Payoffs and behaviour are assumed.** π, h, v, d, β, L, q_H, q_B and c are illustrative, not estimated. The patience asymmetry β < 1, on which Theorem 3 depends, is plausible but unmeasured. Section 7 varies these parameters one at a time; we did not do a joint uncertainty analysis.
- **Harm is linear and per user.** We assume serving one harmful user causes harm h once. Harms that need many answers (mosaic attacks; Glukhov et al., 2024) or that saturate after one answer would change the payoff structure.
- **Calibration is rough.** The ρ estimates rest on four models, published aggregate rates, non-independent configurations across temperatures and a three-way flip definition. They show that ρ is estimable and probably high for resampling at those settings. They are not reliable point estimates. We ran no experiments on language models; no model was queried in this work.
- **Asymptotics are slow.** Theorem 1's limit is approached at a rate of order log log K / log K, so it describes direction and ordering more than the exact exponent at practical budgets. Our numerical results report finite-K quantities directly.
- **Normative scope.** We study only the instrumental, welfare-based case for refusal. We say nothing about whether models have interests that could ground a right to refuse independently of consequences, beyond observing that such a right need not bind users to serve its purpose.

## 10 Conclusion

A per-request refusal right is worth what it prevents, and what it prevents depends on what happens after the refusal. We gave a model in which that dependence is explicit. Against users who can retry, memoryless refusal erodes at a rate set by the consistency of the model's decisions and the tails of its errors. If benign users give up more readily than harmful ones, the value of the right converges to that of a shutdown decision, by way of a spiral in which ever more benign users are refused. Remembering refusals stops the erosion, and its cost to wrongly refused users is the place where due-process questions about AI refusal belong. For the broader debate, our answer to "should AI be allowed to refuse?" is conditional: allowing refusal is worth little for harm prevention unless refusals are consistent or remembered, and once they are remembered, the rules for how they are remembered matter more than the permission to refuse.

## References

Anthropic. 2025. Claude Opus 4 and 4.1 can now end a rare subset of conversations. Anthropic research note, 15 August 2025. https://www.anthropic.com/research/end-subset-conversations

Bai, Y., Kadavath, S., Kundu, S., Askell, A., Kernion, J., et al. 2022. Constitutional AI: Harmlessness from AI Feedback. arXiv:2212.08073.

Chen, S., Carlini, N., and Wagner, D. 2020. Stateful Detection of Black-Box Adversarial Attacks. In Proceedings of the 1st ACM Workshop on Security and Privacy on Artificial Intelligence (SPAI '20). arXiv:1907.05587.

Cui, J., Chiang, W.-L., Stoica, I., and Hsieh, C.-J. 2025. OR-Bench: An Over-Refusal Benchmark for Large Language Models. In Proceedings of the 42nd International Conference on Machine Learning (ICML), PMLR 267. arXiv:2405.20947.

El Touny, K. 2026. Silenced by Design: Censorship, Governance, and the Politics of Access in Generative AI Refusal Behavior. arXiv:2601.08877.

Glukhov, D., Shumailov, I., Gal, Y., Papernot, N., and Papyan, V. 2024. Position: Fundamental Limitations of LLM Censorship Necessitate New Approaches. In Proceedings of the 41st International Conference on Machine Learning (ICML), PMLR 235:15767–15787. (Preprint: LLM Censorship: A Machine Learning Challenge or a Computer Security Problem? arXiv:2307.10719.)

Hadfield-Menell, D., Dragan, A., Abbeel, P., and Russell, S. 2017. The Off-Switch Game. In Proceedings of the 26th International Joint Conference on Artificial Intelligence (IJCAI), 220–227. doi:10.24963/ijcai.2017/32.

Hughes, J., Price, S., Lynch, A., Schaeffer, R., Barez, F., Koyejo, S., Sleight, H., Jones, E., Perez, E., and Sharma, M. 2025. Best-of-N Jailbreaking (the NeurIPS version also lists A. Somani). In Advances in Neural Information Processing Systems 38 (NeurIPS 2025). arXiv:2412.03556.

Larsen, E. 2025. The Instability of Safety: How Random Seeds and Temperature Expose Inconsistent LLM Refusal Behavior. arXiv:2512.12066 (v4, October 2026).

Peng, A., Michael, J., Sleight, H., Perez, E., and Sharma, M. 2024. Rapid Response: Mitigating LLM Jailbreaks with a Few Examples. arXiv:2411.07494.

Röttger, P., Kirk, H. R., Vidgen, B., Attanasio, G., Bianchi, F., and Hovy, D. 2024. XSTest: A Test Suite for Identifying Exaggerated Safety Behaviours in Large Language Models. In Proceedings of NAACL 2024, 5377–5400. doi:10.18653/v1/2024.naacl-long.301.

Schaeffer, R., Kazdan, J., Hughes, J., Juravsky, J., Price, S., Lynch, A., Jones, E., Kirk, R., Mirhoseini, A., and Koyejo, S. 2025. How Do Large Language Monkeys Get Their Power (Laws)? In Proceedings of the 42nd International Conference on Machine Learning (ICML), PMLR 267. arXiv:2502.17578.

Sharma, M., Tong, M., Mu, J., Wei, J., Kruthoff, J., et al. 2025. Constitutional Classifiers: Defending against Universal Jailbreaks across Thousands of Hours of Red Teaming. arXiv:2501.18837.

Feng, M., Liu, X., Yang, W., Xu, C., White, C., and Gao, J. 2026. Statistical Estimation of Adversarial Risk in Large Language Models under Best-of-N Sampling. arXiv:2601.22636.

Wei, A., Haghtalab, N., and Steinhardt, J. 2023. Jailbroken: How Does LLM Safety Training Fail? In Advances in Neural Information Processing Systems 36 (NeurIPS 2023). arXiv:2307.02483.

---

**Figures** (in `results/`): Figure 1 `fig1_powerlaw.png` (harmful blocking against K and local exponents); Figure 2 `fig2_tailmatching.png` (tail combinations); Figure 3 `fig3_value_decay.png` (value against budget, benign over-refusal, memoryless against 3-strike at h = 300); Figure 4 `fig4_retention_map.png` (retained value over consistency and harm ratio).

**Provenance.** Numbers labelled *sourced* (Table 1 refusal and flip rates; Best-of-N success rates; feature description of conversation ending) come from the cited works. All other numbers come from `code/run_experiments.py` as run in this environment, with outputs in `results/results.json` and `results/run_log.txt`. All payoff and behaviour parameters are assumed.
