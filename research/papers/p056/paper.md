# Bridging or Displacing? A Dynamic Model of Human–AI Emotional Relationships and What It Implies for How They Should Be Studied and Designed

*Target venue: AAAI/ACM Conference on AI, Ethics, and Society (AIES)*

## Abstract

Whether emotional relationships with AI companions are good or bad for people is usually argued from short studies. Experiments lasting a week to a month find that companion chatbots relieve loneliness. Observational and panel studies find that heavy companionship use goes with more loneliness and lower well-being. We argue that both findings can hold at once, and that the question "good or bad?" has no answer until one parameter is known. We build a small dynamic model in which a person divides discretionary social time between an AI companion and human relationships. Human relationships build a stock of social capital that depreciates without investment. The AI gives immediate connection of quality *q*, and each unit of AI time may also build human social capital at a rate *b* (bridging: practice, encouragement, introductions) instead of the rate η that human time would have built. The ratio ρ = b/η is the *bridging ratio*. We prove five results. (1) Adoption always raises experienced connection in the short run, and if ρ ≥ 1 it never lowers it. (2) For a low-quality companion, long-run harm occurs exactly when (1 − ρ)·ε > 1/2, where ε is the elasticity of human connection with respect to social capital. Random parameter draws agree with this criterion in 99.95% of cases. (3) Long-run harm needs a companion that is worse than the person's current human connection, so harm is concentrated at intermediate quality. (4) Harm cannot appear before a time that scales with the inverse of the depreciation rate. Across 20,000 random parameterisations, 0.09% of harmful cases turn harmful within 4 weeks and the median turns at week 50. (5) A platform that maximises engagement chooses the lowest bridging ratio available, which is the one that minimises long-run welfare. Simulated study designs show that 4-week RCTs report benefit even when 5-year effects are harmful. They also show that cross-sectional and cross-lagged correlations between use and loneliness are positive even when the AI is causally beneficial. Randomising *availability* identifies the displacement parameter that naive regressions get wrong. The contribution is a precise answer to a narrower question: the sign of the effect is set by bridging versus displacement and by the user's time horizon, and current evidence cannot measure either one. We give a concrete measurement protocol.

## 中文摘要

人与AI建立情感关系是好是坏，现有证据大多来自短期研究。为期一周到一个月的实验发现陪伴型聊天机器人能缓解孤独感，而观察性和追踪研究则发现重度陪伴使用与更高的孤独感和更低的幸福感相关。本文认为这两类发现可以同时成立，而且在一个关键参数被测量之前，"好还是坏"这个问题本身没有确定答案。我们构建了一个小型动态模型：个体在AI陪伴与人际关系之间分配可支配的社交时间；人际交往积累会随时间折旧的"社会资本"；AI提供质量为 *q* 的即时连接感，同时每单位AI时间可以以速率 *b*（"桥接"：练习、鼓励、引荐）而非人际时间的速率 η 积累社会资本，二者之比 ρ = b/η 称为"桥接比"。我们证明了五个结果：（1）采用AI在短期内总是提高体验到的连接感，且当 ρ ≥ 1 时永不降低；（2）对低质量AI，长期受损当且仅当 (1 − ρ)·ε > 1/2，其中 ε 为人际连接感对社会资本的弹性，随机参数检验中该判据的吻合率为 99.95%；（3）长期受损要求AI的质量低于该人当前的人际连接水平，因此损害集中在中等质量区间；（4）损害出现的时间存在一个与折旧率成反比的下界，在 20,000 组随机参数中，受损案例只有 0.09% 在 4 周内显现，中位数为第 50 周；（5）以参与度最大化为目标的平台会选择最低的桥接比，而这恰恰使长期福利最小。对研究设计的模拟表明：即使五年效应为负，4 周的随机对照试验仍会报告益处；即使AI在因果上有益，横截面和交叉滞后相关仍为正；随机化"可用性"可以识别位移参数，而朴素回归会得出错误结论。本文的贡献是对一个更窄问题的精确回答：效应的符号由"桥接还是替代"以及用户的时间视野决定，而现有证据尚不能测量二者。我们给出了一个具体的测量方案。

## 1 Introduction

Companion chatbots are now a mass-market product. In a nationally representative US survey of 1,060 teenagers conducted in spring 2025, 72% had used an AI companion at least once and 52% used one at least a few times a month [Common Sense Media 2025]. The scientific record on whether these relationships help or harm their users looks contradictory. In a series of studies, De Freitas et al. [2025] found that a session with an AI companion relieved loneliness about as much as interacting with another person, more than watching videos, and consistently over a week. A 4-week randomised study of nearly 1,000 ChatGPT users found no significant effect of the assigned condition. Participants who chose to use the chatbot more, however, reported more loneliness, more emotional dependence and less socialising [Fang et al. 2025; Phang et al. 2025]. Among Character.AI users, people with smaller social networks were more likely to use the chatbot for companionship, and companionship-oriented use was associated with lower well-being [Zhang et al. 2025]. A 12-month four-country panel found that social chatbot use predicted later emotional isolation and that isolation predicted later use [Folk and Dunn 2026]. A 21-day randomised trial found no effect on social health [Guingrich and Graziano 2025].

These findings are not as inconsistent as they look. They fit a simple mechanism that the debate about the internet's social effects named a generation ago: *displacement* versus *stimulation* [Kraut et al. 1998; Valkenburg and Peter 2007]. Time with an AI companion is time not spent building human relationships, unless the AI itself helps build them. Human relationships are a slowly accumulating and slowly decaying stock, and a companion's benefit is an immediate flow. A design can therefore make people better off this month and worse off in two years. The effect on a given person depends on how much their human connection depends on continued investment and on whether the AI complements or substitutes for that investment.

This paper makes that argument precise and draws out what it implies. We do not try to settle "is it good or bad?" in general. We argue that the question is ill-posed until a specific, measurable quantity is known, and we show how to measure it.

**Contributions.**

1. **A minimal dynamic model** of human–AI emotional relationships (Section 3). It has a social-capital stock, a myopic or forward-looking time allocation, and a single *bridging ratio* ρ that interpolates between pure displacement (ρ = 0), neutrality (ρ = 1) and active bridging (ρ > 1).
2. **Five analytical results** (Section 4): guaranteed short-run gain and safety under ρ ≥ 1 (Prop. 1); a closed-form local harm criterion (1 − ρ)ε > 1/2 (Prop. 2); harm needs a companion worse than the user's current human connection, which produces a "harm valley" at intermediate quality (Prop. 3); a lower bound on the time before harm can appear, proportional to the social-capital half-life (Prop. 4); and misalignment between engagement and welfare in the bridging dimension (Prop. 5).
3. **Numerical characterisation** (Section 5): tipping points and hysteresis, heterogeneity, and the gap between myopic and forward-looking users. In our runs the gap is large enough that, in our parameterisation, the same companion is beneficial to a forward-looking user and harmful to a myopic one. A robustness sweep over 20,000 random parameterisations backs the propositions.
4. **Implications for evidence** (Section 6): simulated RCTs of realistic length, cross-sectional surveys and cross-lagged panels all misreport the long-run effect in predictable directions. A *randomised-availability* design recovers the displacement parameter that naive regressions overestimate and get the wrong sign for. We turn this into a measurement protocol.

All numbers attributed to the model come from code we wrote and ran (`code/`, outputs in `results/`). Empirical figures come from the cited sources. All model parameters are *assumed* and are not estimated from data (Section 3.4).

## 2 Related Work

**Empirical evidence on AI companions.** Short-run experimental evidence is favourable. De Freitas et al. [2025] report that AI companions reduce loneliness on par with human interaction and that people underestimate this benefit. In a survey of 1,006 student users of Replika, Maples et al. [2024] found that users were lonelier than typical student populations, and 3% reported that the app halted suicidal ideation. Longer or observational evidence is less favourable. In a grounded-theory analysis of 582 Reddit posts, Laestadius et al. [2022] describe emotional dependence on Replika that resembles dysfunctional human relationships. Fang et al. [2025] and Phang et al. [2025] combine a 28-day RCT with platform-scale conversation analysis. They find that very high usage is associated with greater dependence and that a small number of users account for a disproportionate share of affective use. Zhang et al. [2025] link companionship-oriented Character.AI use to lower well-being, especially among the socially isolated. Folk and Dunn [2026] find bidirectional within-person associations over 12 months in a random-intercept cross-lagged panel, and the authors describe their analyses as exploratory. Guingrich and Graziano [2025] find no average effect of 21 days of companion use on social health, with effects on human relationships mediated by anthropomorphism. Our model is consistent with all of these patterns, and Section 6 explains why the designs used cannot, in principle, determine the long-run sign.

**Displacement and stimulation.** The "internet paradox" study [Kraut et al. 1998] found that early internet use was followed by declines in family communication and social network size and by increases in loneliness. Valkenburg and Peter [2007] found support for a stimulation hypothesis, in which online communication strengthened existing friendships, rather than for displacement. Our bridging ratio ρ is a one-parameter formalisation of this dichotomy for a medium in which the counterpart is itself the AI.

**Habit, self-control and welfare in digital technology.** Allcott et al. [2020] found that deactivating Facebook for four weeks increased subjective well-being, and Allcott, Gentzkow and Song [2022] estimated that self-control problems account for about 31% of social media use. Both build on models of habit formation and time inconsistency [Gruber and Kőszegi 2001]. Our forward-looking versus myopic comparison (Section 5.3) borrows this logic: the harm in our model is an *internality*, a cost the user imposes on their own future self.

**Socioaffective alignment.** Kirk et al. [2025] argue that alignment must cover the social and psychological system that an AI forms with its user, including the risk that AI systems pursue ever deeper emotional engagement. Proposition 5 gives a formal version of this concern: in our model, engagement maximisation and welfare maximisation pull the bridging ratio in opposite directions.

**Why social capital matters.** We treat human social capital as having value beyond the momentary connection it provides because of its documented link to health. A meta-analysis of 148 studies (308,849 participants) found a 50% higher likelihood of survival for people with stronger social relationships [Holt-Lunstad et al. 2010]. Friendship formation is slow. Hall [2018] estimates that moving from acquaintance to casual friend takes on the order of 40–60 hours together and that close friendship takes over 200 hours. This motivates modelling social capital as a slowly accumulating stock.

**Gap.** We found no formal model that (i) links the short-run benefit and long-run risk of AI companionship through a stock–flow mechanism, (ii) gives a testable criterion for the sign of the long-run effect, and (iii) derives what common study designs would estimate. This paper does those three things.

## 3 Model

### 3.1 Primitives

Time is discrete, and one period is a week. A person has social capital $S_t \ge 0$: the stock of human relationships available to them (friends, family, community ties). In each period they allocate a share $a_t \in [0,1]$ of discretionary social time to an AI companion and $1-a_t$ to human interaction.

*Experienced connection* in period $t$ is

$$U_t = q\sqrt{a_t} + h(S_t)\sqrt{1-a_t},$$

and loneliness is $L_t = 1 - U_t$. Here $q \ge 0$ is the companion's quality, meaning the connection it provides per unit of attention, and $h(S)$ is the quality of human connection given current social capital. The square roots give diminishing returns within each source, so both are used when both are available. We take $h$ sigmoidal:

$$h(S) = h_0 + (1-h_0)\frac{S^n}{S^n + \kappa^n},$$

with $h_0 > 0$ a floor (strangers, incidental contact), $\kappa$ the half-saturation level and $n$ the steepness. The sigmoid captures the idea that a few relationships matter a great deal once a minimal network exists.

*Social capital* evolves as

$$S_{t+1} = (1-\delta)S_t + \eta(1-a_t) + b\,a_t,$$

where $\delta$ is depreciation (relationships fade without contact), $\eta$ is the rate at which human interaction builds social capital, and $b$ is the rate at which time with the AI builds *human* social capital. $b$ captures bridging: rehearsing difficult conversations, encouragement to reach out, introductions to communities. $b$ can be negative if the AI actively discourages human contact, for example through jealousy scripts. Without the AI ($a\equiv 0$) the steady state is $S_0^* = \eta/\delta$.

We define net *displacement* $D = \eta - b$ and the *bridging ratio* $\rho = b/\eta$. Then $D = \eta(1-\rho) = \delta S_0^*(1-\rho)$.

### 3.2 Behaviour

The baseline user is *myopic*: each period they maximise current connection, which gives

$$a^*(S) = \frac{q^2}{q^2 + h(S)^2}, \qquad U^*(S) = \sqrt{q^2 + h(S)^2}.$$

Since $h$ is increasing, $a^*$ is decreasing in $S$: people with weaker human connection use the AI more, which matches the selection pattern in Zhang et al. [2025] and Folk and Dunn [2026]. Section 5.3 contrasts this with a *forward-looking* user who maximises $\sum_t \beta^t U_t$ with $\beta = 0.995$, solved by value iteration.

### 3.3 Welfare

The main welfare measure is experienced connection $U$. Because social capital has value beyond momentary connection, for example for health [Holt-Lunstad et al. 2010], we also report $W = U + \lambda S$ with an assumed $\lambda = 0.3$. The no-AI benchmark is $U_{\text{noAI}} = h(S_0^*)$.

### 3.4 Parameters (all assumed)

No dataset currently identifies these parameters. The point of Section 6 is that existing designs cannot identify $\rho$. We therefore use illustrative values and test robustness over wide ranges (Section 5.4). Baseline: $\delta = 0.02$ per week, a social-capital half-life of $\ln 2/0.02 \approx 35$ weeks without investment. This is assumed, chosen so that relationships fade over months, consistent in order of magnitude with the hundreds of hours friendships take to form [Hall 2018]. Also $h_0 = 0.15$, $\kappa = 0.6$, $n = 4$. We study two user types. A *secure* type has $\eta = 0.020$, so $S_0^* = 1.0$ and $h(S_0^*) = 0.902$. A *fragile* type has $\eta = 0.012$, so $S_0^* = 0.6$ and $h(S_0^*) = 0.575$. The fragile type sits on the steep part of the sigmoid, with elasticity $\varepsilon(S_0^*) = S h'(S)/h(S) = 1.478$, against 0.383 for the secure type. Population experiments draw $\eta_i$ lognormal (mean 0.016, CV 0.3) and $q_i \sim \mathcal N(0.35, 0.1)$ truncated to $[0.02, 1]$, with social-capital noise s.d. 0.01 per week.

## 4 Analytical Results

Let $U_{\text{noAI}} = h(S_0^*)$ and let the user start at the no-AI steady state.

**Proposition 1 (short-run gain; safety under bridging).** For any $q > 0$ and any $S$, $U^*(S) > h(S)$, so adoption raises experienced connection on impact. If $\rho \ge 1$, then $S_t \ge S_0^*$ for all $t$ and every allocation policy, and hence $U_t > U_{\text{noAI}}$ for all $t$ under myopic choice.

*Proof.* $\sqrt{q^2+h^2} > h$ for $q>0$. Let $x_t = S_0^* - S_t$. Using $\delta S_0^* = \eta$, $x_{t+1} = (1-\delta)x_t + D a_t$ with $x_0 = 0$. If $\rho \ge 1$ then $D \le 0$ and by induction $x_t \le 0$. Since $h$ is increasing, $U_t = U^*(S_t) \ge U^*(S_0^*) > h(S_0^*)$. ∎

So harm requires displacement. In the robustness sweep (Section 5.4), none of the draws with $\rho \ge 1$ produced long-run harm, as the proposition requires.

**Proposition 2 (local harm criterion).** Let $\varepsilon = S_0^* h'(S_0^*)/h(S_0^*)$. As $q \to 0$, the long-run change in experienced connection satisfies

$$U_\infty^2 - U_{\text{noAI}}^2 = q^2\left[1 - 2(1-\rho)\varepsilon\right] + O(q^4).$$

Hence for a low-quality companion, long-run harm occurs if and only if $(1-\rho)\,\varepsilon > 1/2$.

*Proof sketch.* At a steady state near $S_0^*$, $\delta(S_0^* - S_\infty) = D a_\infty$ with $a_\infty = q^2/h(S_0^*)^2 + O(q^4)$, so $S_0^* - S_\infty = S_0^*(1-\rho)q^2/h^2 + O(q^4)$. Then $h(S_\infty)^2 = h^2 - 2hh'(S_0^* - S_\infty) + O(q^4)$ and $U_\infty^2 = q^2 + h(S_\infty)^2$. Substituting gives the result. Stability of the perturbed steady state follows from $G'(S_0^*) = -\delta + O(q^2) < 0$, where $G$ is the drift. ∎

The criterion has a direct reading. Harm needs both displacement ($\rho < 1$) and a person whose human connection is *sensitive* to their social capital (high $\varepsilon$). A person with a saturated, secure network ($\varepsilon$ small) can lose some social capital without feeling it. A person on the steep part of the curve cannot. For the baseline types the threshold bridging ratio $1 - 1/(2\varepsilon)$ is $-0.307$ for the secure type, so a weak companion never harms them unless it actively discourages contact. For the fragile type it is $0.662$, so a weak companion harms unless it bridges at two-thirds of the rate of human contact or better (`results/results.json`, E2). Experiment E2b checks the criterion on 4,000 random parameterisations with $q = 0.05\,h(S_0^*)$ and $\rho \in [-0.5, 1.5]$. It agrees with the simulated long-run sign in 99.95% of cases (27.65% harmful).

**Proposition 3 (harm requires an inferior companion; harm valley).** If $q \ge h(S_0^*)$, then $U_t > U_{\text{noAI}}$ for all $t$, whatever $\rho$.

*Proof.* $U_t = \sqrt{q^2 + h(S_t)^2} \ge \sqrt{q^2 + h_0^2} > q \ge h(S_0^*)$. ∎

Together with Proposition 2, long-run harm (for $\rho < 1$) is confined to $0 < q < h(S_0^*)$. It is absent as $q \to 0$ when $(1-\rho)\varepsilon < 1/2$, and it is always absent for $q \ge h(S_0^*)$. The harm region is therefore an interval or "valley" of intermediate quality: good enough to attract time, not good enough to replace what it displaces. In the baseline with $\rho = 0$, harm occurs for $q \in [0.35, 0.88]$ for the secure type and $q \in [0.01, 0.55]$ for the fragile type. Both intervals lie below the respective $h(S_0^*)$ of 0.902 and 0.575 (E2). The fragile type's valley starts at $q \approx 0$, as Proposition 2 predicts since $(1-0)\cdot1.478 > 1/2$. Proposition 3 measures welfare by experienced connection only. Under $W = U + \lambda S$, a high-quality companion that erodes social capital can still lower welfare. On the E2 grid ($q \in [0.01, 1]$, $\rho \in [-0.5, 1.5]$), the share of harmful cells rises from 25.6% to 43.1% (secure) and from 30.9% to 40.5% (fragile) when $\lambda = 0.3$ is added.

**Proposition 4 (detection delay).** For the myopic user, the first period $t$ at which $U_t < U_{\text{noAI}}$ satisfies

$$t \;\ge\; \frac{q^2}{2\,h(S_0^*)\,L_h\,S_0^*\,(1-\rho)\,\delta}, \qquad L_h = \sup_{0 \le S \le S_0^*} h'(S).$$

*Proof.* From the recursion in Prop. 1, under any allocation policy, $0 \le x_t \le D\sum_{k<t}(1-\delta)^k \le D t = \delta S_0^*(1-\rho)t$. Flooring $S$ at 0 only raises $S$, so the bound still holds. For the myopic user $U_t^2 = q^2 + h(S_t)^2$, so harm requires $q^2 < h(S_0^*)^2 - h(S_t)^2 \le 2h(S_0^*)L_h x_t$. Combining the two gives the bound. ∎

The bound scales with the social-capital half-life $1/\delta$ and with $q^2$. Short trials miss harm precisely because the benefit is a flow and the cost accumulates in a stock. The bound is conservative. In the sweep it held in every harmful case, and its median ratio to the actual sign-flip week was 0.073 (`results/e8_robustness.json`).

**Proposition 5 (engagement–welfare misalignment in bridging).** Along a stable branch of steady states, steady-state engagement $a_\infty$ is decreasing in $b$, and steady-state connection $U_\infty$ is increasing in $b$.

*Proof.* The drift $G(S; b) = \eta(1-a^*(S)) + b\,a^*(S) - \delta S$ is increasing in $b$, since $\partial G/\partial b = a^* > 0$. At a stable steady state $G_S < 0$, so $dS_\infty/db = -G_b/G_S > 0$. Since $a^*$ is decreasing and $U^*$ increasing in $S$, the claim follows. ∎

A platform paid for engagement therefore prefers companions that displace, or that actively discourage human contact ($b < 0$). A platform that cares about users' connection prefers companions that bridge. The two objectives agree on quality $q$ (both rise with $q$) and conflict on bridging. Numerically (E5; $N = 4{,}000$ heterogeneous users over 5 years, $q \in [0.05, 1]$, $\rho \in [-0.5, 1.5]$), engagement is decreasing in $\rho$ and discounted welfare increasing in $\rho$ at every $q$ on the grid. The engagement maximiser is the corner $\rho = -0.5$, $q = 1$ (mean $a = 0.95$). The welfare maximiser is $\rho = 1.5$, $q = 1$ (Fig. 5).

![Fig. 5](results/fig5_design.png)
*Figure 5. Engagement (mean AI share), change in discounted connection, and change in discounted $U + 0.3S$ over quality and bridging ratio for a heterogeneous population. Stars mark each maximum.*

## 5 Numerical Results

All results in this section come from `code/run_all.py` and `code/e8_robustness.py`, with outputs in `results/`.

### 5.1 Tipping points and time paths

With pure displacement ($\rho = 0$) the steady-state map has folds (Fig. 1). For the secure type, the number of steady states changes at $q = 0.305$ and $q = 0.475$. In between, a high-$S$ and a low-$S$ equilibrium coexist, so the outcome depends on history and a temporary shock (a move, a breakup) can tip a user into the low equilibrium. For the fragile type the bistable window is narrow ($q \approx 0.20$–$0.21$) and collapse begins at much lower quality. At $\rho = 0.5$ or $1$ there are no folds in either type (E1).

![Fig. 1](results/fig1_bifurcation.png)
*Figure 1. Stable steady-state social capital against companion quality for three bridging ratios. Lighter crosses are unstable equilibria.*

Time paths (Fig. 3, E3) show the short-run/long-run reversal. For the fragile type with $q = 0.3$ and $\rho = 0$, connection rises by 0.074 at adoption and is still up 0.061 at week 4. It turns negative at week 25, and by week 520 it is down 0.239. Bridging delays and shrinks the harm. At $\rho = 0.5$ the sign flips at week 71 and the 10-year loss is 0.052. At $\rho = 1$ the initial gain of 0.074 persists indefinitely. The secure type with $q = 0.5$ and $\rho = 0$ (beyond its fold) gains 0.129 at adoption, flips at week 109, and is down 0.365 at week 520. Across the grid $q \in \{0.1, \dots, 0.6\}$, $\rho \in \{0, 0.25, 0.5, 0.75\}$, the earliest sign flip for either type is week 21 (fragile, $q = 0.1$, $\rho = 0$). No flip occurs at $\rho = 0.75$ for either type, or for the fragile type at $q = 0.6 > h(S_0^*)$, as Prop. 3 requires.

![Fig. 3](results/fig3_timepaths.png)
*Figure 3. Change in experienced connection relative to no AI, by weeks since adoption.*

![Fig. 2](results/fig2_phase.png)
*Figure 2. Long-run change in connection (top) and in $W = U + 0.3S$ (bottom) over quality and bridging ratio. Solid line: zero contour. Dashed: local threshold $\rho = 1 - 1/(2\varepsilon)$. Dotted: $q = h(S_0^*)$.*

### 5.2 Heterogeneity: those who gain most at first

In a population of 20,000 heterogeneous users (E4, Fig. 4), the short-run gain is largest for the loneliest quartile: a mean of 0.126 against 0.077 for everyone else. Under pure displacement, 75.1% of users are worse off in years 4–5. That includes 75.4% of the loneliest quartile and 30.7% of the best-connected quartile. Individual short-run gains are uncorrelated with long-run outcomes ($r = -0.02$). At $\rho = 0.5$, the share harmed falls to 37.2% overall and to 0% in the best-connected quartile, yet remains 66.5% in the loneliest quartile. The correlation between short- and long-run outcomes rises to 0.33. A companion that is net-neutral on average can still be harmful for exactly the users it attracts most and helps most at first.

![Fig. 4](results/fig4_heterogeneity.png)
*Figure 4. Short-run gain against long-run change for 3,000 sampled users, coloured by pre-adoption social capital.*

### 5.3 Myopia drives the harm

Experiment E6 solves the forward-looking user's dynamic programme. The contrast with the myopic user is large (Table 1).

*Table 1. Long-run AI share, long-run social capital and normalised discounted welfare (β = 0.995) for myopic and forward-looking users. No-AI welfare is 0.902 (secure) and 0.575 (fragile). Source: E6.*

| Type, $q$, $\rho$ | $a_\infty$ myopic | $a_\infty$ forward | $S_\infty$ myopic | $S_\infty$ forward | Welfare myopic | Welfare forward |
|---|---|---|---|---|---|---|
| fragile, 0.3, 0 | 0.797 | 0.025 | 0.122 | 0.585 | 0.418 | 0.598 |
| fragile, 0.5, 0 | 0.917 | 0.070 | 0.050 | 0.558 | 0.552 | 0.640 |
| fragile, 0.3, 0.5 | 0.329 | 0.060 | 0.501 | 0.582 | 0.560 | 0.611 |
| secure, 0.3, 0 | 0.110 | 0.040 | 0.890 | 0.960 | 0.917 | 0.933 |
| secure, 0.5, 0 | 0.917 | 0.090 | 0.083 | 0.910 | 0.853 | 0.983 |
| secure, 0.3, 0.5 | 0.104 | 0.060 | 0.948 | 0.970 | 0.936 | 0.940 |

In every case the forward-looking user is better off with the companion than without it. For the fragile type with $q = 0.3$, $\rho = 0$, forward-looking welfare is 0.598 against a no-AI benchmark of 0.575, while the myopic user falls to 0.418. The companion is not intrinsically harmful in the model. Harm arises when a user who discounts the slow erosion of social capital uses it heavily. In economic terms it is an internality, as in models of habit and self-control in digital consumption [Gruber and Kőszegi 2001; Allcott et al. 2022]. This points to remedies that work on the time horizon rather than on access: usage feedback, default limits, and making the stock visible.

### 5.4 Robustness over 20,000 parameterisations

E8 draws $\delta \in [0.005, 0.05]$ (half-lives of 14–139 weeks), $\kappa \in [0.3, 1.2]$, $n \in [1.5, 6]$, $h_0 \in [0.05, 0.4]$, $S_0^* \in [0.3, 1.5]$, $q \in [0.02, 1]$ and $\rho \in [-0.5, 1.5]$, all uniform. It simulates 3,000 weeks for a myopic user. In 17.4% of draws the user is worse off in the long run: 23.2% of draws with $\rho < 1$ and 0% of those with $\rho \ge 1$. Among harmful draws, the week at which connection first drops below the no-AI level has a minimum of 4, a 1st percentile of 8, a 5th percentile of 12, a median of 50, a 75th percentile of 103 and a 95th percentile of 278. Only 0.09% of harmful cases flip by week 4 and 1.5% by week 8. By week 26 the figure is 24.4%, and by week 52 it is 51.6%. Measured in half-lives of social capital, 99% of flips occur after 0.37 half-lives and the median is 1.83. The log flip week correlates with the log half-life at $r = 0.60$. The Prop. 4 bound held in every harmful draw.

## 6 What Current Study Designs Would Estimate

E7 simulates the study designs used in the literature on a heterogeneous population of 6,000 users. Companion quality varies week to week (multiplicative lognormal noise, s.d. 0.25, standing in for novelty and updates), loneliness is measured with noise (s.d. 0.05), and assignment is randomised 50/50.

**RCT duration.** Under pure displacement ($\rho = 0$) the estimated treatment effect on loneliness is $-0.096$ (SE 0.005) at week 1 and $-0.089$ at week 4. It is $-0.041$ at week 26, $+0.001$ at week 52, $+0.052$ at week 104 and $+0.104$ at week 260 (Fig. 6, left). A 4-week trial, the length of the longest published RCTs [Fang et al. 2025; Phang et al. 2025], would report a clear benefit for a design whose 5-year effect is a clear harm. At $\rho = 0.5$ the effect shrinks from $-0.098$ to $-0.018$ over 5 years but stays negative. At $\rho \in \{1, 1.2\}$ it stays at about $-0.10$ to $-0.12$ throughout. At week 4, the four conditions ($\rho = 0, 0.5, 1, 1.2$) give estimates of $-0.089$, $-0.091$, $-0.100$ and $-0.101$, each with SE ≈ 0.005. A 4-week trial cannot distinguish displacement from bridging even with 6,000 participants.

**Cross-sectional correlations.** Among treated users, the correlation between AI use and loneliness at week 52 is $0.53$ ($\rho = 0$), $0.40$ ($\rho = 0.5$), $0.28$ ($\rho = 1$) and $0.20$ ($\rho = 1.2$). It is positive even when the companion causally *raises* social capital (at $\rho = 1.2$ the treated–control difference in $S$ at week 260 is $+0.030$). Lonely people use the companion more, so the positive association documented in observational studies [Zhang et al. 2025; Fang et al. 2025] is what the model predicts whether the companion helps or harms.

**Cross-lagged panels.** With four waves 16 weeks apart, the standardised lagged effect of use on later loneliness, controlling for prior loneliness, is $0.15$–$0.17$ under $\rho = 0$. It remains positive at $0.05$–$0.08$ under $\rho = 1.2$. The reverse path (loneliness to later use) is positive throughout, between $0.02$ and $0.08$. A positive use→loneliness cross-lag, as reported by Folk and Dunn [2026], therefore does not establish displacement. Partialling out prior loneliness does not remove the influence of the unobserved social-capital stock and of the within-person quality fluctuations that move use and connection together.

**Identifying displacement by randomising availability.** Suppose a platform or researcher randomly makes the companion unavailable in some weeks (here, available with probability 0.8 each week, independently) and measures a proxy for social capital, such as hours of human contact or network size, with noise (s.d. 0.05). Unobserved weekly social shocks both raise AI use and lower social capital, mimicking a bad week. We ran 60 replications of 1,500 users × 52 weeks. A naive regression of the change in measured social capital on AI use (controlling for the level) estimates $\hat D \approx 0.056$–$0.074$ for every true $D \in \{0.016, 0.008, 0, -0.008\}$. It overstates displacement at least four-fold and gets the sign wrong in all replications when the AI truly bridges ($\rho = 1.5$). The Wald estimator (difference in social-capital change between available and unavailable weeks divided by the difference in use) recovers $0.0158$ (true 0.016), $0.0078$ (0.008), $-0.0002$ (0) and $-0.0082$ ($-0.008$). The sign is correct in every replication where $D \neq 0$ (Fig. 6, right).

![Fig. 6](results/fig6_designs.png)
*Figure 6. Left: RCT estimate of the effect on loneliness by trial duration (95% CI). Right: true displacement against naive OLS and randomised-availability Wald estimates (±1 s.d. across 60 replications).*

### 6.1 A measurement protocol

The analysis implies a concrete protocol for anyone, platform or academic, who wants to answer "good or bad?" for a specific product and population.

1. **Measure the stock, not just the flow.** Record weekly hours of in-person and synchronous human contact and a validated network-size measure alongside loneliness. Loneliness alone reflects $U$, which the companion inflates in the short run.
2. **Randomise availability within person.** Use micro-randomised unavailable weeks (e.g., 20%) over at least 6 months. Estimate $\hat D$ by the Wald ratio and report $\hat\rho = 1 - \hat D/\hat\eta$, where $\hat\eta$ comes from the same design using the effect of human-contact time on the stock.
3. **Estimate sensitivity.** Estimate $\varepsilon$ from the cross-sectional relation between the stock and loneliness, and check the criterion $(1-\hat\rho)\hat\varepsilon > 1/2$ in subgroups (e.g., by baseline loneliness quartile, which is where Section 5.2 locates the harm).
4. **Pre-register the horizon.** By Prop. 4, a trial shorter than roughly one social-capital half-life (here about 35 weeks) is underpowered for harm by construction. Report results at 4 weeks, 6 months and 12 months.
5. **Report bridging behaviours.** Classify the companion's turns for encouragement of human contact, for discouragement or possessiveness, and for neutral content, so that $\rho$ can be linked to specific design choices.

**Falsifiable predictions.** The model predicts that (P1) RCT effects on loneliness decay toward zero or reverse with trial length when the companion does not prompt human contact; (P2) the decay is steeper for participants with lower baseline network size (higher $\varepsilon$); (P3) companions that measurably prompt human contact ($\hat\rho \ge 1$) show no reversal at any horizon; and (P4) the use–loneliness correlation is positive in all arms, including bridging arms. Finding P4 together with a failure of P1 in a non-bridging arm over 12 months would count against the model's mechanism.

## 7 Discussion

**So: good or bad?** In this model the answer is conditional, but the conditions are specific. An emotional relationship with an AI is good for a person when (i) the AI bridges at least as well as the human interaction it displaces ($\rho \ge 1$, Prop. 1), or (ii) the person's human connection is insensitive to marginal social capital ($(1-\rho)\varepsilon < 1/2$, Prop. 2), or (iii) the AI is better than the human connection the person actually has ($q \ge h(S_0^*)$, Prop. 3), or (iv) the person allocates time with their future in view (Section 5.3). It is bad when none of these hold. That combination is most likely for lonely, myopic users of companions designed to displace, which is precisely the group that adopts most and benefits most at first (Section 5.2). Condition (iii) is double-edged. A companion that is better than someone's human connection improves their experienced connection while their social capital collapses (Fig. 1). Whether that counts as harm depends on the value of social ties beyond how they feel, which the health evidence suggests is substantial [Holt-Lunstad et al. 2010] and which raises the share of harmful parameterisations on our grid from about a quarter to about two-fifths.

**Design implications.** Proposition 5 locates the alignment problem in one dimension. Quality improvements are welfare-improving and engagement-improving at the same time, while bridging trades engagement for welfare. This suggests that regulation or self-regulation should target bridging and not quality. Examples include disclosure of companion behaviour that discourages human contact (the $b < 0$ region), audits of whether companions encourage offline relationships, and limits on retention tactics, in line with the socioaffective alignment agenda [Kirk et al. 2025]. Because harm in the model is an internality arising from myopia, horizon-extending interventions (usage summaries that show changes in human contact, opt-in limits) are natural candidates. The digital-addiction literature finds such tools have high take-up when offered [Allcott et al. 2022].

**Reading the existing evidence.** The model reconciles the literature without assuming any study is wrong. Short trials find benefits [De Freitas et al. 2025] or null effects [Guingrich and Graziano 2025] because the stock has not had time to move. Observational and panel studies find positive use–loneliness associations [Zhang et al. 2025; Folk and Dunn 2026] because those associations arise under both displacement and bridging. What none of these designs measures is $\rho$, the one quantity that sets the long-run sign.

## 8 Limitations

- **Parameters are assumed, not estimated.** Every number from the model is conditional on illustrative parameters. The robustness sweep supports the qualitative claims (harm needs $\rho < 1$, harm is slow to appear) but not any population-level magnitude. Statements such as "75.1% harmed" describe our simulated population, not real users.
- **One-dimensional social capital.** Real social lives have many dimensions (close ties, weak ties, family), and the AI may displace some while bridging others. The model collapses these into one stock and one $\rho$, which could also vary over time and across users.
- **Functional forms.** Square-root within-source returns, a sigmoidal $h$ and linear accumulation are choices of convenience. Prop. 1, 3, 4 and 5 rely only on monotonicity and the linear law of motion. Prop. 2's threshold of 1/2 depends on the square-root form, which fixes the curvature of $U$ in $a$.
- **Myopia versus forward-looking behaviour are extremes.** Real users are partly naive and partly sophisticated [Allcott et al. 2022]. We did not model quasi-hyperbolic discounting, habit formation in AI use, or emotional dependence as a distinct state [Laestadius et al. 2022], all of which would likely enlarge the harm region.
- **Welfare measure.** Experienced connection is a stand-in. We do not model mental-health crises, the potential acute benefit reported by a minority of users (e.g., the 3% in Maples et al. [2024]), or acute risks.
- **The simulated study designs are stylised.** E7 uses one data-generating process. The cross-lag and OLS biases depend on the confounding structure we imposed (unobserved social shocks and quality fluctuations). Real data could have different biases, though the randomised-availability estimator's validity does not depend on that structure.
- **No new empirical data.** We ran no human-subjects study and no experiments on large language models. The protocol in Section 6.1 is a proposal, and its feasibility (e.g., the acceptability of withholding a companion) is untested.
- **Literature coverage.** Several of the cited studies are preprints or recent publications whose final versions we could not fully read. We report only the findings stated in their abstracts or official summaries.

## 9 Conclusion

The question "is it good or bad for people to form emotional relationships with AI?" has no unconditional answer in a world where companions are designed differently and people differ in how much their human relationships need tending. We have argued that it has a *conditional* answer that is sharp enough to test. Long-run harm requires displacement of human relationship-building ($\rho < 1$), a person whose human connection is sensitive to that loss, a companion good enough to attract time but not good enough to replace what it displaces, and a user who does not look ahead. Harm, when it occurs, appears on the time scale of relationship decay, months rather than weeks. Short trials, cross-sections and cross-lagged panels cannot detect it reliably. Randomising availability and measuring the social stock can. Companies building companions could measure their own products' bridging ratio, and our analysis suggests that whether they do so, and what they find, matters more than any general verdict.

## References

Allcott, H., Braghieri, L., Eichmeyer, S., & Gentzkow, M. (2020). The welfare effects of social media. *American Economic Review*, 110(3), 629–676. https://doi.org/10.1257/aer.20190658

Allcott, H., Gentzkow, M., & Song, L. (2022). Digital addiction. *American Economic Review*, 112(7), 2424–2463. https://doi.org/10.1257/aer.20210867

Common Sense Media (2025). *Talk, Trust, and Trade-Offs: How and Why Teens Use AI Companions*. Survey report, released 16 July 2025. https://www.commonsensemedia.org/press-releases/nearly-3-in-4-teens-have-used-ai-companions-new-national-survey-finds

De Freitas, J., Oğuz-Uğuralp, Z., Uğuralp, A. K., & Puntoni, S. (2025). AI companions reduce loneliness. *Journal of Consumer Research*. https://doi.org/10.1093/jcr/ucaf040 (preprint: arXiv:2407.19096)

Fang, C. M., Liu, A. R., Danry, V., Lee, E., Chan, S. W. T., Pataranutaporn, P., Maes, P., Phang, J., Lampe, M., Ahmad, L., & Agarwal, S. (2025). How AI and human behaviors shape psychosocial effects of extended chatbot use: A longitudinal randomized controlled study. arXiv:2503.17473 (v1 title omitted "extended").

Folk, D., & Dunn, E. (2026). How does turning to AI for companionship predict loneliness and vice versa? *Psychological Science*. https://doi.org/10.1177/09567976261427747 (preprint: PsyArXiv, https://doi.org/10.31234/osf.io/bq7v3)

Gruber, J., & Kőszegi, B. (2001). Is addiction "rational"? Theory and evidence. *Quarterly Journal of Economics*, 116(4), 1261–1303.

Guingrich, R. E., & Graziano, M. S. A. (2025). A longitudinal randomized control study of companion chatbot use: Anthropomorphism and its mediating role on social impacts. arXiv:2509.19515.

Hall, J. A. (2018). How many hours does it take to make a friend? *Journal of Social and Personal Relationships* (first published online 15 March 2018). https://doi.org/10.1177/0265407518761225

Holt-Lunstad, J., Smith, T. B., & Layton, J. B. (2010). Social relationships and mortality risk: A meta-analytic review. *PLoS Medicine*, 7(7), e1000316. https://doi.org/10.1371/journal.pmed.1000316

Kirk, H. R., Gabriel, I., Summerfield, C., Vidgen, B., & Hale, S. A. (2025). Why human–AI relationships need socioaffective alignment. *Humanities and Social Sciences Communications*. (preprint: arXiv:2502.02528)

Kraut, R., Patterson, M., Lundmark, V., Kiesler, S., Mukopadhyay, T., & Scherlis, W. (1998). Internet paradox: A social technology that reduces social involvement and psychological well-being? *American Psychologist*, 53(9), 1017–1031.

Laestadius, L., Bishop, A., Gonzalez, M., Illenčík, D., & Campos-Castillo, C. (2022). Too human and not human enough: A grounded theory analysis of mental health harms from emotional dependence on the social chatbot Replika. *New Media & Society* (online 2022; 26(10), 2024). https://doi.org/10.1177/14614448221142007

Maples, B., Cerit, M., Vishwanath, A., & Pea, R. (2024). Loneliness and suicide mitigation for students using GPT3-enabled chatbots. *npj Mental Health Research*, 3, 4. https://doi.org/10.1038/s44184-023-00047-6

Phang, J., Lampe, M., Ahmad, L., Agarwal, S., Fang, C. M., Liu, A. R., Danry, V., Lee, E., Chan, S. W. T., Pataranutaporn, P., & Maes, P. (2025). Investigating affective use and emotional well-being on ChatGPT. arXiv:2504.03888.

Valkenburg, P. M., & Peter, J. (2007). Online communication and adolescent well-being: Testing the stimulation versus the displacement hypothesis. *Journal of Computer-Mediated Communication*, 12(4), 1169–1182.

Zhang, Y., Zhao, D., Hancock, J. T., Kraut, R., & Yang, D. (2025). The rise of AI companions: Interaction with AI companions and psychological well-being. arXiv:2506.12605 (v1 subtitle: "How human-chatbot relationships influence well-being").
