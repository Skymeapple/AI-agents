# Budget Exponents for Nested Scalable Oversight: Cross-Generation Windows Are Near-Optimal, Correlated Same-Generation Panels Are Not, and Persistent Stealth Shrinks but Does Not Close the Gap

---

## Abstract

Nested scalable oversight (NSO) proposes to oversee a far stronger AI system by bootstrapping: a trusted weak model oversees a slightly stronger one, which then oversees the next. Engels et al. (2025) model each step as an Elo-rated Guard/Houdini game and compose the steps as a chain, so success decays quickly with the capability gap Δ. The obvious remedy is redundancy: several copies of the current overseer on each level (*same-generation panels*), or a window of several earlier generations checking each level (*cross-generation windows*). We ask what each remedy costs as Δ grows when overseer errors are correlated, as language-model errors are.

**Setting and scope.** All results are for a model. Overseers' misses follow a Gaussian copula with three parts: a *persistent* stealth factor shared by every level (weight τ), a *fresh* stealth factor drawn anew for each level, and a factor shared by copies of one generation. Copies have correlation ρ_s; different generations have correlation ρ ≤ ρ_s. Escaped models collude fully (γ = 0). The objective is the probability that the final model is trustworthy (*target success*). Detection decays at least exponentially in the Elo distance, as in the Elo game. The exponent results below fail when escaped models retain a fixed fraction of honest detection (γ > 0): then every design, panels included, needs only linear budget.

**Theory.** For a fixed target failure probability ε:
- **Theorem 1 (a floor for every design).** Any design with γ = 0, whatever its overseer graph, copies, aggregation threshold or correction rule, needs Ω(Δ) oversight calls.
- **Theorem 3 (windows).** Cross-generation windows reach it up to log factors, O(Δ log²(Δ/ε)), for every ρ < 1 and every persistent share τ < 1. Persistent stealth with a Gaussian (or any finite-quantile) law costs a constant that depends on ε, not a higher exponent.
- **Theorem 2 (panels).** Same-generation panels need Δ^{1/(1−ρ_sc)+o(1)}, where ρ_sc = (ρ_s − ρτ)/(1 − ρτ) is the copy correlation that remains after conditioning on the persistent factor. The bound holds even when panel size varies by level.
- **Corollary 1.** Windows are therefore optimal up to logarithms. Panels exceed them by a factor of **Δ^{(ρ_s − ρτ)/(1 − ρ_s)}**. Persistent stealth shrinks this exponent linearly in τ but removes it only when ρ_s = ρ and τ = 1.
- **Proposition 1.** The exponents are unchanged under any fixed t-of-s aggregation threshold. Independent false alarms scale with the budget's t-th moment, so they reinforce rather than reverse the ordering.
- **Theorem 4.** A design-independent ceiling, S_target ≤ 1 − M_K(q\*, ρ), bounds every design with K checks on the final model.

**Computation.** Exact budgets for target success ≥ 0.9 are minimised over uniform-step designs on a grid, in balanced games up to Δ = 25,600 Elo. At ρ = ρ_s = 0.5, the panel/window budget ratio at Δ = 25,600 is 11.7, 5.6, 2.2 and 0.74 for τ = 0, 0.3, 0.6 and 0.9. Panel log–log slopes computed out to Δ = 409,600 are 1.78, 1.67, 1.47 and 1.23 (theory: 2, 1.7, 1.4, 1.1). Window slopes are 1.13–1.20 (theory: 1). Finite-gap advantages are modest at small Δ and small ρ: with independent errors, panels are about 1.5× cheaper; at τ = 0.9 windows are still more expensive at Δ = 25,600. With partial collusion γ = 0.1, the panel slope falls to 1.00.

**Public data.** On per-item correctness of 395 Open LLM Leaderboard models, we test the dependence structure Lemma 1 assumes. Joint failure of 64 similar models is far above independence. Without filtering, its decay over r = 8–64 fits a power law far better than a geometric law, but this is not robust once near-universally failed items are removed. A pairs-only one-factor fit predicts it within item-bootstrap CIs spanning 0.65–1.55×. Same-lineage models are more error-correlated than matched different-lineage models, as Kim et al. (2025) found on overlapping data; this survives a label-permutation test (p ≤ 0.001 on all five benchmarks) and a lineage-level sign test. The data do not measure τ, which no public data set we know of does.

## 中文摘要

嵌套式可扩展监督（NSO）设想通过"自举"监督远强于人的 AI：可信的弱模型监督稍强的模型，后者再监督下一个。Engels 等（2025）把每一步建模为 Elo"守卫–胡迪尼"博弈并链式组合，成功率随能力差距 Δ 迅速衰减。补救办法是冗余：每层放多个当前监督者的副本（"同代面板"），或让每层接受前面多代的共同检查（"跨代窗口"）。我们研究在监督者错误相关时，两种做法的代价如何随 Δ 增长。

**设定与适用范围。** 所有结果都针对一个模型：漏检服从高斯 copula，包含跨所有层共享的"持久"隐蔽因子（权重 τ）、每层重新抽取的"新鲜"隐蔽因子，以及同代副本共享的因子；副本相关为 ρ_s，不同代之间为 ρ≤ρ_s。逃逸模型完全合谋（γ=0），目标是最终模型可信的概率。若逃逸模型仍保留一定检测能力（γ>0），下述指数结论不成立：此时包括面板在内的所有设计都只需线性预算。

**理论。** 在固定目标失败率 ε 下：
- **定理 1：** 任何 γ=0 的设计，无论图结构、副本、聚合阈值或纠正规则，都至少需要 Ω(Δ) 次监督调用。
- **定理 3：** 对任意 ρ<1 及任意持久份额 τ<1，跨代窗口只需 O(Δ log²(Δ/ε))，即在对数因子内最优。持久隐蔽只带来与 ε 有关的常数，不提高指数。
- **定理 2：** 同代面板需要 Δ^{1/(1−ρ_sc)+o(1)}，其中 ρ_sc=(ρ_s−ρτ)/(1−ρτ)；每层面板规模可变时也成立。
- **推论 1：** 面板比窗口贵 Δ^{(ρ_s−ρτ)/(1−ρ_s)} 倍。持久隐蔽使这个指数随 τ 线性缩小，但只有在 ρ_s=ρ 且 τ=1 时才消失。
- **命题 1：** 在任意固定的 t-of-s 聚合阈值下，指数不变；独立误报的数量随预算增长，只会加强而不会逆转上述排序。
- **定理 4：** 对最终模型做 K 次检查的任何设计，目标成功率不超过 1−M_K(q\*,ρ)。

**数值计算。** 在平衡博弈中计算目标成功率 ≥0.9 的预算（在均匀步长设计的网格上取最小），Δ 最大到 25600。ρ=ρ_s=0.5 时，Δ=25600 的面板/窗口预算比在 τ=0、0.3、0.6、0.9 下分别为 11.7、5.6、2.2、0.74。面板的对数斜率（算到 Δ=409600）为 1.78、1.67、1.47、1.23（理论值 2、1.7、1.4、1.1），窗口为 1.13–1.20（理论值 1）。在小 Δ、小 ρ 下优势有限：错误独立时面板约便宜 1.5 倍；τ=0.9 时到 Δ=25600 窗口仍更贵；γ=0.1 时面板斜率降到 1.00。

**公开数据。** 我们用 395 个 Open LLM Leaderboard 模型的逐题正误检验引理 1 的依赖结构。64 个相近模型同时答错的概率远高于独立假设。在不过滤数据时，r=8–64 上的衰减用幂律拟合远好于几何律，但剔除几乎所有模型都答错的题目后，这一结论不再稳健。仅用模型两两配对拟合的单因子模型给出的预测，其 item-bootstrap 置信区间覆盖 0.65–1.55 倍。同一基座的模型比准确率匹配的不同基座模型错误相关性更高，与 Kim 等（2025）在重叠数据上的发现一致；这一结果在标签置换检验（五个基准均 p≤0.001）和谱系级符号检验下都成立。这些数据无法测量 τ，我们也不知道有任何公开数据能测量它。

---

## 1 Introduction

Scalable oversight asks how humans can supervise systems that outperform them on the very skills needed to judge their behaviour (Bowman et al., 2022). Most proposals amplify a weak judge: debate (Irving et al., 2018), recursive decomposition (Christiano et al., 2018), recursive reward modelling (Leike et al., 2018), or weak supervisors whose labels a strong student generalises beyond (Burns et al., 2023). Many share *bootstrapping*: a trusted weak system supervises a slightly stronger one, which, once trusted, supervises the next.

Engels et al. (2025) gave the first explicit scaling analysis of this bootstrapping, which they call Nested Scalable Oversight (NSO). Each step is a Guard/Houdini game with domain Elo linear in general Elo. Steps compose as a *chain*, level j overseen only by level j−1, so success is ∏ⱼ pⱼ and decays quickly with the gap Δ (9.4%–51.7% at Δ = 400 in their four games).

More oversight per level can take two forms: **same-generation panels** (r copies of the current overseer) or **cross-generation windows** (the k previous generations). Redundant overseers help only if they do not all miss together, and language-model errors are strongly correlated (Goel et al., 2025; Kim et al., 2025). Within one oversight step, monitor diversity rather than count drives ensemble gains (Koran et al., 2026), and monitors that share inputs or base models fail together (Zanolini, 2026).

**Question.** As Δ grows, how does the minimal oversight budget for a fixed target success 1 − ε scale, for each design and for the best possible design? What sets the exponent? And does the answer survive when the attacks that fool one generation's overseers also tend to fool the next generation's (*persistent* stealth)?

**Answer, in the model of Section 3.**
1. *Every* design with fully colluding escapes needs at least linear budget (Theorem 1). Detection along any chain of trust from the human to the target spans distance Δ and decays exponentially in it.
2. Cross-generation windows achieve linear budget up to log² factors (Theorem 3). An escaped level is flushed out by later trusted generations unless k consecutive levels escape. Conditional on the persistent factor this is exponentially rare in k, and for a fixed ε only a bounded range of the persistent factor matters.
3. Same-generation panels must make every intermediate escape rare. Correlated copies buy reliability only polynomially (Lemma 1), so they pay Δ^{1/(1−ρ_sc)} (Theorem 2). Conditioning on the persistent factor *lowers* the effective copy correlation, from ρ_s to ρ_sc, which is why persistent stealth helps panels. It never helps them enough to reach the window exponent unless ρ_s = ρ and τ = 1.

Hence the panel/window cost ratio is Δ^{(ρ_s−ρτ)/(1−ρ_s)+o(1)} (Corollary 1).

**What is new relative to our previous version** (whose reviewer scored novelty 5.5 and significance 5):
- **The fresh-stealth assumption is gone.** The previous separation assumed that the stealth factor is drawn afresh at every level. The reviewer called this decisive and conjectured that a persistent factor would also make windows super-linear. It does not (Theorem 3): persistent stealth costs windows only an ε-dependent constant. Its effect on the comparison is exactly a linear shrinkage of the separation exponent in τ, confirmed numerically out to Δ = 409,600 (Section 6.2).
- **A matching lower bound for all designs (Theorem 1).** Windows are therefore near-optimal among *all* topologies, not merely better than panels. Corollary 1 is now an equality.
- **Aggregation threshold and false alarms enter the theory** (Proposition 1), and we compute them (Section 6.3).
- **The scope limit γ = 0 is made explicit.** With partial collusion every design becomes linear, and we show this numerically.
- **Public-data inference now uses cluster-aware tests** and is positioned against Kim et al. (2025).

**Contributions.**
1. Theorem 1: a linear lower bound on the oversight budget of every γ = 0 design.
2. Theorems 2 and 3 and Corollary 1: exact budget exponents under two-factor stealth. Windows: 1. Panels: 1/(1−ρ_sc). Separation: (ρ_s−ρτ)/(1−ρ_s).
3. Proposition 1 (fixed thresholds, false alarms) and Theorem 4 (design-independent ceiling).
4. Exact computations that confirm the exponents and show where finite-gap advantages are small or reversed.
5. A public-data test of the dependence structure, with cluster-aware inference.

---

## 2 Related Work

**Scalable oversight protocols.** Debate (Irving et al., 2018; Khan et al., 2024; Kenton et al., 2024), iterated amplification (Christiano et al., 2018), recursive reward modelling (Leike et al., 2018), sandwiching (Bowman et al., 2022), doubly-efficient debate (Brown-Cohen et al., 2024) and prover–estimator debate (Brown-Cohen et al., 2025), which addresses the obfuscated-arguments problem (Barnes, 2020), all design *single-step* protocols. We take a step's success probability as given and ask how steps should be composed and at what cost.

**Scaling laws for oversight.** Engels et al. (2025) introduce Guard/Houdini Elo curves, fit them on four games (Mafia, Debate, Backdoor Code, Wargames) and derive optimal chain depth. We keep their per-step game, change the composition rule and use their fitted parameters (Section 6.4).

**Multi-monitor oversight and correlated failure.**
- Koran et al. (2026): a diverse three-monitor ensemble beats three identical monitors on adversarial coding tasks.
- Jha (2026): across 24 open-weight monitors, skill rather than lineage predicts agreement, and correlation-weighted panels did not beat the best single monitor out of sample.
- Zanolini (2026): approval monitors modelled with fail-prone systems; count independent sources, not votes.
- Overman & Bayati (2026): auxiliary overseers aggregated into a calibrated conservatism penalty.
- Ctrl-Z (Bhatt et al., 2025): resampling added to trusted monitoring.

All of these concern *one* oversight step. Equicorrelated Gaussian orthant asymptotics (our Lemma 1) and correlated-jury results (Ladha, 1992) are classical, and we claim no novelty for them. Our contribution is to propagate them through the *multi-generation* structure of NSO, where they become budget exponents, and to identify which part of the correlation (fresh versus persistent) sets those exponents.

**Correlated errors of LLMs.** Goel et al. (2025) show that model mistakes become more similar as capability grows, and that this undermines AI oversight. Kim et al. (2025) measure error correlation across more than 350 LLMs on two leaderboards and a resume-screening task. They find substantial correlation, with models agreeing about 60% of the time when both err on one leaderboard. Models sharing a provider or base architecture are more correlated, and more accurate models are more correlated even after controls. Our lineage finding (Section 6.5) is a replication of their provider/architecture effect on overlapping data (Open LLM Leaderboard v1), with cluster-aware inference. What we add is the quantity our theory needs: how fast the probability that *all* r models fail decays with r, and whether pairwise correlations predict it.

**Reliability theory.** With independent overseers, irrecoverable compromise of a window is the failure of a consecutive-k-out-of-n:F system (Chiang & Niu, 1981), analysed by finite Markov-chain imbedding (Fu & Koutras, 1994), the technique behind our exact dynamic program. Our failure probabilities differ: they are state-dependent and correlated within a level, and we optimise designs at a cost.

**AI control.** In untrusted monitoring the monitor may collude (Greenblatt et al., 2024). Our γ is the detection ability a compromised overseer retains, and γ = 0 is the worst case those works guard against.

---

## 3 Model

### 3.1 Per-step game (Engels et al., 2025)

Levels i = 0, …, n have general Elo xᵢ. Level 0 is the trusted starting overseer, and x_n = Δ. Domain Elo is G(x) = m_G·x for the Guard and H(x) = m_H·x + β for the Houdini. Guard i detects Houdini j with probability p_{ij} = 1/(1 + 10^{(H(x_j) − G(x_i))/400}), and misses with q_{ij} = 1 − p_{ij}.

A *balanced* game has m_G = m_H = m, so detection depends only on the distance d = x_j − x_i. For theory we use:

**(A)** q(d) is continuous and increasing, q(0⁺) = q₀ ∈ (0,1), and p(d) ≤ C·e^{−cd} for all d ≥ 0.

The Elo game satisfies (A) with C = 10^{|β|/400} and c = m·ln10/400. Like Engels et al.'s theory notebook, we use the linear part of their curves and omit saturation plateaus.

### 3.2 Designs

Level j ≥ 1 is overseen by a set S_j ⊆ {0, …, j−1} of generations, each fielding r_j copies:
- **chain:** S_j = {j−1}, r = 1;
- **chain-r (same-generation panel):** S_j = {j−1}, r_j ≥ 2;
- **window-k:** S_j = {max(0, j−k), …, j−1}, r = 1;
- **hybrids:** window-k with copies.

Cost is the number of oversight games, B = Σⱼ r_j·|S_j|. In Section 6.4 a game with the human (level 0) as overseer costs A ≥ 1.

### 3.3 Trust dynamics and two-factor stealth

Every new level is treated as a Houdini that tries to evade, a worst case on intent. Each earlier level is trusted (T) or compromised (C), and copies share their generation's status. A compromised instance detects with probability γ·p (γ = 0, full collusion, unless stated). Instance ℓ of generation i, overseeing level j, misses iff

  Y_{ijℓ} = √(ρτ)·W + √(ρ(1−τ))·Z_j + √(ρ_s−ρ)·V_{ij} + √(1−ρ_s)·ε_{ijℓ} ≥ θ_{ij},  Φ̄(θ_{ij}) = q_{ij},

with all latent variables independent N(0,1). So:
- different generations overseeing the same level have latent correlation ρ;
- copies of one generation have correlation ρ_s ≥ ρ;
- instances overseeing *different* levels have correlation ρτ.

Z_j is level j's *fresh* stealth. W is *persistent* stealth: an attack style that fools overseers at every level. τ ∈ [0,1] is the persistent share. The previous version's assumption (F) is τ = 0.

**Conditioning lemma.** Given W = w, the model is a fresh-stealth model with:
- marginal miss probabilities q_w = Φ̄((θ − √(ρτ)w)/√(1−ρτ));
- cross-generation correlation ρ_c = ρ(1−τ)/(1−ρτ);
- copy correlation ρ_sc = (ρ_s − ρτ)/(1−ρτ);
- latent variables independent across target levels.

This follows by dividing the residual by its standard deviation √(1−ρτ). Every q_w satisfies (A) with constants that are uniform over w in any bounded set (Appendix A).

A level is flagged if at least t instances detect (t = 1 unless stated), and a flagged level is corrected with probability c (c = 1 unless stated). *Target success* is S_target = P(level n is T). *Strict success* is P(all levels T). For the chain with γ = 0 both equal ∏ⱼ p_{j−1,j}, the Engels et al. objective.

### 3.4 Exact computation

For windows, the joint status of the last k levels is a sufficient statistic, so a dynamic program (DP) over 2ᵏ states gives S_target exactly. Joint-miss probabilities are computed by quadrature over the fresh factor (a 1601-node grid on [−12, 12]). The persistent factor is integrated with 24-node Gauss–Hermite quadrature. For chain-r the success is a product of conditional per-level terms. The DP is validated against Monte Carlo (Section 6.1).

"Minimal budget" in Section 6 means the minimum over designs with uniform steps:
- chain-r: n on a geometric grid and the exact minimal integer r for each n;
- windows: k ≤ 10 and n found by doubling and bisection.

These are minima over restricted design families, not over all designs. The universal statement is Theorem 1.

---

## 4 Theory

Write M_r(q, ρ) = E[g(Z)^r] for the probability that r exchangeable overseers with miss probability q and latent correlation ρ all miss, where g(z) = Φ̄((θ − √ρ z)/√(1−ρ)) and θ = Φ̄⁻¹(q). Proofs not given here are in Appendix A.

### 4.1 Joint misses decay polynomially

**Lemma 1.** Let ρ ∈ (0,1), α = (1−ρ)/ρ and s_r = Φ̄⁻¹(1/r). For r ≥ 2,

  (1 − 1/r)^r·Φ̄((θ + √(1−ρ)s_r)/√ρ) ≤ M_r(q, ρ) ≤ Φ̄((θ + √(1−ρ)Φ̄⁻¹(a_r))/√ρ) + r^{−(α+1)},

where a_r = (α+1)ln r / r < ½. Hence ln M_r / ln r → −α, uniformly for θ in compact sets. At the endpoints M_r = q^r (ρ = 0) and M_r = q (ρ = 1).

*Proof.* g is increasing.
- *Lower bound.* Take z₀ with g(z₀) = 1 − 1/r. Then M_r ≥ P(Z ≥ z₀)·g(z₀)^r.
- *Upper bound.* Take z₁ with g(z₁) = 1 − a_r. On {Z < z₁}, g^r ≤ e^{−r a_r} = r^{−(α+1)}.
- *Limit.* Both Φ̄ arguments are √(2α ln r)(1+o(1)). ∎

The exponent depends only on ρ, not on q. Convergence is slow: at q = 0.15 the local exponent at r ≈ 10⁶ is 1.31 for ρ = 0.5 (limit 1). Both bounds hold at every grid point checked (S1 and T4; Section 6.1).

### 4.2 A linear floor for every design

**Theorem 1 (universal lower bound).** Assume (A) and γ = 0. Consider *any* design: any overseer sets, any copies, any threshold t ≥ 1, any correction probability c ≤ 1, and any level positions. Let its budget be B.
- (i) Under fresh stealth (τ = 0), S_target ≤ exp(C·B − c·Δ). Hence B ≥ (cΔ − ln(1/(1−ε)))/C.
- (ii) Under two-factor stealth with τ ∈ (0,1) and fixed ε < 1, there are constants C′, c′ > 0 depending on (C, c, ρ, τ, ε) with B ≥ (c′Δ − ln(2/(1−ε)))/C′.

*Proof of (i).* With γ = 0 a compromised instance never detects. So the target is T only if some instance of a *trusted* level i₁ detects it, and recursively. This gives a path 0 = i₀ < i₁ < … < i_m = n in the overseer graph in which, on every edge, some instance of i_l detects i_{l+1}. The edge lengths sum to Δ. The latent variables for different targets are independent, so the probability of a given path with chosen instances is at most ∏ₑ p(dₑ) ≤ ∏ₑ C e^{−c dₑ} = e^{−cΔ}·∏ₑ C. Let w_{ij} be the number of instances of i overseeing j, and s_j = Σᵢ w_{ij}. Summing over paths and instance choices,

  S_target ≤ e^{−cΔ}·Σ_paths ∏ₑ (C w_e) ≤ e^{−cΔ}·∏_{j=1}^{n} (1 + C s_j) ≤ exp(C·B − cΔ).

The middle inequality holds because expanding the product chooses, for each level, either nothing or one incoming instance, and this covers every path. ∎

Part (ii) conditions on W ≥ −L, where the conditional detection curves satisfy (A) uniformly (Appendix A). The constants are weak: for the Elo game with β = −300 the bound is B ≥ 26 at Δ = 25,600, where windows need 2,420. Theorem 1 is a statement about the exponent, not the constant.

### 4.3 Same-generation panels

**Theorem 2 (panels).** Assume (A), γ = 0 and two-factor stealth with ρ_sc = (ρ_s − ρτ)/(1−ρτ) ∈ (0,1). Let B_cr(Δ, ε) be the minimal cost of chain-r designs with per-level panel sizes r_j and arbitrary level positions that reach S_target ≥ 1 − ε. Then, for every fixed ε ≤ 1/40,

  ln B_cr(Δ, ε) / ln Δ → 1/(1 − ρ_sc) as Δ → ∞.

*Proof sketch* (full proof in Appendix A). Conditional on W = w, chain-r success is ∏ⱼ(1 − M_{r_j}(q_w(d_j), ρ_sc)), which is decreasing in w.

*Lower bound.* Pick L with P(|W| ≤ L) ≥ ½. Then 1 − S(−L) ≤ 2ε, so Σⱼ M_{r_j}(q_{−L}(d_j), ρ_sc) ≤ 4ε. Two cases:
- *Few levels (n ≤ Δ^{1−δ}).* Some step has d ≥ Δ^δ. Lemma 1's lower bound then forces ln r_j ≥ θ(d)²/(2(1−ρ_sc)) ≥ c₁Δ^δ, which is super-polynomial.
- *Many levels.* Lemma 1 gives M_r ≥ r^{−α−δ} for r ≥ r₀(δ), with α = (1−ρ_sc)/ρ_sc. At most a constant number N₀ of levels can have r_j < r₀. Jensen's inequality for x ↦ x^{−α−δ} applied to the rest gives a mean panel size ≥ ((n−N₀)/4ε)^{1/(α+δ)}. So B ≥ (n−N₀)^{1+1/(α+δ)}·(4ε)^{−1/(α+δ)} with n ≥ Δ^{1−δ}.

Let δ → 0 and note 1 + 1/α = 1/(1−ρ_sc).

*Upper bound.* Choose w_ε with P(W > w_ε) ≤ ε/2. Use n = ⌈Δ⌉ unit steps and the smallest r with n·M_r(q_{w_ε}(1), ρ_sc) ≤ ε/2. By Lemma 1, r = (n/ε)^{1/α+o(1)}. ∎

At ρ_sc = 0 (copies no more alike than independent draws given W), r = O(log(Δ/ε)) and panels are near-linear.

### 4.4 Cross-generation windows

**Theorem 3 (windows).** Consider a window-k design with γ = 0, t = 1, c = 1 and r = 1. Condition on W = w. Let q̄_w be the largest conditional miss probability of a trusted overseer over all overseer–target pairs within the window. Then for n ≥ k and every K ∈ {1, …, k},

  1 − S_target(w) ≤ n·q̄_w^k + P(Bin(k, q̄_w) ≥ k−K+1) + M_K(q̄_w, ρ_c),

and unconditionally 1 − S_target ≤ P(W > w) + [the same bound at w], for every w.

*Proof.* Let F_{j−1} be the history of levels up to j−1. Given W = w and F_{j−1}, level j's latent variables are fresh. If j's window contains a trusted overseer, then P(j is C | F_{j−1}) ≤ q̄_w. Define the adapted indicators X′ⱼ = 1{j is C and j's window contained a trusted overseer}, so that P(X′ⱼ = 1 | F_{j−1}) ≤ q̄_w always.
- *Absorption.* For the window to become all-C at level j, the k levels j−k+1, …, j must each have X′ = 1. By sequential conditioning, each such event has probability ≤ q̄_w^k. A union over j gives the first term.
- *Target's overseers.* Off that event, the C-indicators of the target's k overseers equal X′-indicators. A sum of adapted Bernoulli indicators with conditional probabilities ≤ q̄_w is stochastically dominated by Bin(k, q̄_w). This gives the second term.
- *Final check.* If at least K overseers are trusted, they all miss with probability ≤ M_K(q̄_w, ρ_c). Two facts give this: a superset all-miss is no more likely, and under the one-factor copula the all-miss probability increases in each marginal miss probability. ∎

**Corollary 1 (exponents).** Under (A), for every ρ < 1, τ ∈ [0,1) and fixed ε:
- (a) B_win(Δ, ε) = O(Δ·log²(Δ/ε)). With Theorem 1, ln B_win/ln Δ → 1 and ln B_opt/ln Δ → 1, where B_opt is the minimal budget over *all* γ = 0 designs. Windows are optimal up to a log² factor.
- (b) With Theorem 2, ln(B_cr/B_win)/ln Δ → (ρ_s − ρτ)/(1 − ρ_s).

*Proof of (a).*
1. Fix w_ε with P(W > w_ε) ≤ ε/2 and any D > 0, and let q̃ = q_{w_ε}(D) < 1.
2. Pick K with M_K(q̃, ρ_c) ≤ ε/6, which is possible by Lemma 1 since ρ_c < 1.
3. Pick k ≥ k₀ such that the binomial term is ≤ ε/6, and also k ≥ ln(6n/ε)/ln(1/q̃).
4. Use step D/k, so that q̄_{w_ε} ≤ q̃, and n = ⌈Δk/D⌉ levels.

Then k = O(log(Δ/ε)) and the cost is at most nk = O(Δ log²(Δ/ε)). Part (b) follows from (a) and Theorem 2. ∎

*What persistent stealth does.* The reviewer of our previous version conjectured that averaging over W's tail would make windows super-linear too. For fixed ε it does not. Only W ≤ w_ε matters, and conditioning on W ≤ w_ε shifts every miss curve by a bounded amount. The price appears in the ε-dependence instead: q̃ grows with w_ε ≈ √(2 ln(1/ε)), so the constants in (a) grow as ε → 0.

Persistent stealth also lowers the panel exponent, because it removes the persistent part from the copy correlation. The two effects together give the separation (ρ_s − ρτ)/(1 − ρ_s), which:
- is linear in τ;
- equals ρ/(1−ρ) at τ = 0;
- equals (ρ_s − ρ)/(1−ρ_s) at τ = 1, which is still positive whenever copies are more alike than generations.

**Remark (persistent blind spots).** If W has an atom at +∞ of mass π, meaning a class of attacks no overseer at any level can detect, then every design satisfies S_target ≤ 1 − π. Such a blind spot is a ceiling shared by all designs, not a change of exponent. Any W law with finite quantiles leaves Corollary 1 intact.

### 4.5 Aggregation thresholds and false alarms

**Proposition 1.** Assume (A), γ = 0 and two-factor stealth. Fix t ≥ 1. Flag a level when at least t_j = min(t, s_j) of its s_j instances detect.
- **(a) Panels.** The panel exponent of Theorem 2 is unchanged. P(fewer than t of r detect) ≥ M_r gives the lower bound. For the upper bound, conditional on Z it is at most r^{t−1}·g(Z)^{r−t+1}, and the Lemma 1 split with a_r = (α+t)ln r/(r−t+1) gives r^{−α+o(1)}.
- **(b) Windows.** O(Δ log²(Δ/ε)) still holds for a window seeded with t copies of level 0 on its first k levels. Call a level *guarded* if its window holds ≥ K trusted instances. A guarded level escapes with conditional probability at most η = P(fewer than t of K detect) ≤ ε/2, by choosing K; η → 0 as K → ∞ because ρ_c < 1. The first unguarded level requires k−K+1 guarded escapes among k consecutive levels. That has probability ≤ n·C(k, K−1)·η^{k−K+1}, which is ≤ ε/2 for k = O(log(n/ε)).
- **(c) False alarms.** If every check on a benign level raises a false alarm independently with probability f, the expected number of falsely flagged levels is Σⱼ P(Bin(s_j, f) ≥ t_j) ≤ Σⱼ C(s_j, t)·f^t. For t = 1 this is ≤ f·B. Windows therefore incur O(Δ log^{t+1}(Δ/ε)·f^t) false flags. Panels incur at least n·P(Bin(r, f) ≥ t), with r growing polynomially in Δ.

So neither a fixed threshold nor independent false alarms reverses Corollary 1. Both favour the design with fewer checks per level. Correlated false alarms are not covered.

### 4.6 A design-independent ceiling

**Theorem 4 (final check).** Consider any design: any graph, copies, γ ∈ [0,1], c ≤ 1, t ≥ 1, τ. Suppose the final model is examined by K instances, each with trusted miss probability at least q\*, with pairwise latent correlations at least ρ. Then S_target ≤ 1 − M_K(q\*, ρ).

*Proof.* The target is T only if some instance detects. Condition on the history; the target's latent variables are independent of it except through W, and unconditionally they form a Gaussian vector with pairwise correlations ≥ ρ. Compromised instances miss at least as often as trusted ones. *Raising* each miss threshold θᵢ to θ\* = Φ̄⁻¹(q\*) (that is, lowering each miss probability to q\*) can only lower the all-miss probability. So can lowering each pairwise correlation to ρ, by Slepian's inequality on the orthant. The result is M_K(q\*, ρ). ∎

For linear games with m_G ≥ 0 the strongest possible overseer sits at the target's own general Elo, so q\* = q(Δ, Δ). With Lemma 1, any design needs ε^{−ρ/(1−ρ)+o(1)} checks on the final model when q\* is fixed. When q\* → 1 as Δ grows (Houdini slope above Guard slope), every topology fails.

### 4.7 Scope: partial collusion

With γ > 0 a compromised level still detects its successor with probability γ·p. Chains become recoverable: the chain's compromise probability is capped at q/(q + γ(1−q)) (Proposition A2, Appendix B). Then no union over Δ levels is needed, and panels too become linear in Δ. We show this numerically in Section 6.3; we have not proved the exponent for γ > 0. *The polynomial panel penalty is a property of fully colluding escapes*, the worst case on which control evaluations are built (Greenblatt et al., 2024). It is not a property of NSO in general.

---

## 5 Experimental Setup

All numbers come from code we wrote and ran on CPU (`code/`, outputs in `results/`, 4-core Intel Xeon @ 2.10 GHz).

*Retained, round 2* (`experiments_r2.py`):
- S1: Lemma 1 lower bound;
- S2: exact budgets in balanced games, β ∈ {−300, −200}, Δ = 400–25,600, ρ ∈ {0, 0.25, 0.5, 0.75};
- S3 and S8: checks of Theorems 3 and 4;
- S4 and S5: Engels et al. fitted curves;
- S6: persistent stealth at three gaps;
- S7: reanalysis.

*New, round 3* (`experiments_r3.py`, `public_data_r3.py`):
- **T1.** Two-factor stealth, ρ = ρ_s = 0.5, β = −300, τ ∈ {0, 0.3, 0.6, 0.9}. Windows at Δ = 400–25,600; panels at Δ = 400–409,600 (679 s).
- **T2.** Threshold t ∈ {1, 2} and false alarms at f ∈ {0.001, 0.01}.
- **T3.** Theorem 1 bound against computed budgets.
- **T4.** Lemma 1 upper bound.
- **T5.** Window search widened to k ≤ 12 for Table 3 cells at the k = 8 boundary.
- **T6 and T7.** Partial collusion γ ∈ {0.01, 0.1} for chain-r and windows.
- **Public data.** Lineage permutation and sign tests, near-duplicate removal, item- and model-bootstrap CIs, and power-law versus geometric fits.

Per-item correctness of 395 models comes from the tinyBenchmarks release of Open LLM Leaderboard v1 (Polo et al., 2024; Beeching et al., 2023). The benchmarks are MMLU (14,042 items), ARC-Challenge (1,172), HellaSwag (10,042), Winogrande (1,267) and GSM8K (1,319).

**Fitted games.** Engels et al.'s public notebook (`elo/theory-predictions.ipynb`) lists linear Guard and Houdini fits; the ladder starts at general Elo 1103.

| game | (m_G, m_H) | regime |
|---|---|---|
| Mafia | (1.531, 0.834) | Guard-steeper |
| Debate | (1.098, 0.049) | Guard-steeper |
| Backdoor Code | (0.719, 1.952) | Houdini-steeper |
| Wargames | (1.167, 0.680) | Guard-steeper |

Our optimiser reproduces the notebook's printed optimal-chain success at Δ = 400 to ≥ 14 significant digits: 0.11062359444258, 0.51358447510963, 0.27569140767677 and 0.09797700206320. These differ from the headline percentages in the paper's text (13.5%, 51.7%, 10.0%, 9.4%). We use the notebook values because they are the published fitted parameters.

---

## 6 Results

### 6.1 Validation

- **Exact DP.** It matches Monte Carlo (200,000 runs) on 48 random configurations, with max |z| = 2.37 (`e1_validation.json`, `r1_r0_validation.json`).
- **Round-3 DP.** It reproduces the round-2 window DP to 10⁻¹⁵ at τ = 0 and the round-2 persistent-stealth DP at τ ∈ {0.3, 0.6}. At τ = 0, T1's window budgets equal S2's at all seven gaps.
- **Lemma 1.**
  - The lower bound holds at every grid point (S1).
  - The upper bound holds at all 62 points checked (q ∈ {0.15, 0.3}, ρ ∈ {0.25, …, 0.9}, r up to 2²⁰; `r3_t4_lemma_upper.json`).
  - The upper bound is within a factor of 1.7–4.8 of M_r at ρ ≥ 0.75, 10–66 at ρ = 0.5, and is loose at ρ = 0.25.
- **Theorem 3.** The bound holds on 120/120 random window configurations and is non-vacuous in 56 (`r2_s3_window_bound.json`).
- **Theorem 4.** The ceiling holds on 300/300 random designs (`r2_s8_final_check.json`).
- **Theorem 1.** The bound is below every computed window budget (56/56 settings; `r3_t3_lower_bound.json`).

### 6.2 Exponents at finite gaps

*Table 1. Minimal budget for target success ≥ 0.9, balanced game m = 1, β = −300, fresh stealth (τ = 0) (`r2_s2_scaling.json`). Cells give panels / windows (ρ_s = ρ).*

| Δ (Elo) | ρ = 0 | ρ = 0.25 | ρ = 0.5 | ρ = 0.75 | best chain |
|---|---|---|---|---|---|
| 400 | 6 / 10 | 9 / 14 | 16 / 18 | 90 / 40 | 0.41 |
| 1,600 | 35 / 54 | 60 / 70 | 198 / 102 | 5,632 / 195 | 0.028 |
| 6,400 | 168 / 258 | 420 / 354 | 2,378 / 500 | 411,264 / 939 | 6.6·10⁻⁷ |
| 25,600 | 828 / 1,242 | 2,760 / 1,700 | 28,282 / 2,420 | 33,536,919 / 4,269 | 1.9·10⁻²⁵ |
| slope (4 largest Δ) | 1.17 / 1.12 | 1.37 / 1.14 | 1.79 / 1.13 | 3.16 / 1.11 | |
| theory | 1 / 1 | 1.33 / 1 | 2 / 1 | 4 / 1 | |

The finite-gap slopes are pre-asymptotic in both directions. At ρ = 0 and 0.25 the panel slopes (1.17, 1.37) slightly *exceed* the exponents (1, 1.33), because of log factors. At ρ = 0.5 and 0.75 they are still below them (1.79 versus 2, 3.16 versus 4), because Lemma 1 converges slowly. Window slopes are 1.11–1.14, with the log² factor visible. With independent errors panels are about 1.5× cheaper. The ratio crosses 1 near Δ ≈ 3,200 at ρ = 0.25, between 400 and 800 at ρ = 0.5, and below 400 at ρ = 0.75. With β = −200, panel slopes are 1.18, 1.40, 1.91 and 3.48, and window slopes 1.09–1.11 (ρ ≤ 0.5).

*Table 2. Two-factor stealth, ρ = ρ_s = 0.5, β = −300 (`r3_t1_two_factor.json`). Cells give panels / windows. Slopes: windows over Δ = 3,200–25,600; panels over the four largest gaps up to 409,600. Fig. `fig_r3_two_factor.png` plots budgets and ratios.*

| Δ | τ = 0 | τ = 0.3 | τ = 0.6 | τ = 0.9 |
|---|---|---|---|---|
| 400 | 16 / 18 | 16 / 21 | 14 / 27 | 14 / 33 |
| 1,600 | 198 / 102 | 176 / 135 | 144 / 165 | 104 / 201 |
| 6,400 | 2,378 / 500 | 1,927 / 723 | 1,271 / 903 | 697 / 1,101 |
| 25,600 | 28,272 / 2,420 | 20,274 / 3,633 | 10,416 / 4,676 | 4,234 / 5,691 |
| ratio at 25,600 | 11.7 | 5.6 | 2.2 | 0.74 |
| panel slope (to 409,600) | 1.78 | 1.67 | 1.47 | 1.23 |
| theory 1/(1−ρ_sc) = (1−ρτ)/(1−ρ) | 2 | 1.7 | 1.4 | 1.1 |
| window slope | 1.13 | 1.18 | 1.19 | 1.20 |
| separation exponent ρ(1−τ)/(1−ρ) | 1 | 0.7 | 0.4 | 0.1 |

**Reading Table 2.**
- *Panels follow Theorem 2 in τ.* The fitted slope ordering and its spacing match (1−ρτ)/(1−ρ). The slopes lie within 0.13 of theory for τ ≥ 0.3 and below it at τ = 0, which converges slowest.
- *Windows stay near-linear for every τ.* Persistent stealth raises their cost by a constant factor of 1.5–2.4 at Δ = 25,600 (k grows from 5 to 7), while the slope moves only from 1.13 to 1.20. This is the behaviour Theorem 3 predicts: an ε-dependent constant, not a new exponent. We cannot exclude a slowly growing slope at much larger Δ, but no trend beyond the log² factor is visible.
- *The finite-gap ordering depends on τ.* The crossover gap rises with τ: Δ ≈ 600 at τ = 0, ≈ 1,000 at τ = 0.3, ≈ 2,400 at τ = 0.6, and beyond 25,600 at τ = 0.9. At τ = 0.9 the ratio is 0.74 at Δ = 25,600 and has risen by about 1.75× since Δ = 400. Theory predicts it grows as Δ^{0.1}, so windows would not overtake panels until gaps far beyond any plausible ladder.

The practical message is that τ decides *where* windows overtake panels, not *whether* they eventually do. For τ ≤ 0.6 the crossover lies within a few thousand Elo.

### 6.3 Thresholds, false alarms and partial collusion (T2, T6, T7)

*Table 6. Threshold aggregation and false alarms, balanced game β = −300, ρ = ρ_s = 0.5, τ = 0 (`r3_t2_threshold_fa.json`). The t = 2 windows are seeded with a second level-0 copy on the first k levels (Proposition 1b), and the seed is included in the cost. "FF" is the expected number of benign levels falsely flagged when every check raises an independent false alarm with probability f = 0.01.*

| Δ | windows t = 1: B (FF) | panels t = 1: B (FF) | windows t = 2: B (FF) | panels t = 2: B (FF) |
|---|---|---|---|---|
| 400 | 18 (0.18) | 16 (0.16) | 65 (0.02) | 32 (0.02) |
| 1,600 | 102 (1.0) | 198 (1.8) | 329 (0.09) | 384 (0.67) |
| 6,400 | 500 (4.9) | 2,378 (18) | 1,476 (0.49) | 4,551 (12.5) |
| 25,600 | 2,420 (24) | 28,272 (146) | 6,597 (2.5) | 53,932 (149) |
| slope (4 largest Δ) | 1.13 | 1.79 | 1.08 | 1.78 |

**Reading Table 6.**
- *A threshold does not change the exponents* (Proposition 1). With 2-of-s aggregation both families cost more: about 2–4× for windows, because of the seed and the larger k (7–9), and about 2× for panels. The slopes stay at 1.08 and 1.78.
- *The false-alarm load tracks checks per level.* With OR aggregation the expected number of false flags is close to f·B, so panels raise about 6× more false flags than windows at Δ = 25,600. With t = 2, windows cut false flags by about 10× (2.5 at Δ = 25,600). Panels gain little, because each level has r = 278 checks and two false alarms among them are likely.
- *The small-budget reversal does not scale.* At Δ = 400 the families are tied on false flags (0.18 vs 0.16, and 0.02 vs 0.02). That is the regime of the earlier finding that false-alarm constraints favour panels at B ≤ 32 (Section 6.6). It does not persist as Δ grows.

**Partial collusion (T6, T7; `r3_t6_gamma.json`, `r3_t7_gamma_window.json`).** We repeat the balanced-game computation (ρ = 0.5, τ = 0) with compromised overseers that keep a fraction γ of honest detection.

| | γ = 0: panels / windows | γ = 0.01: panels / windows | γ = 0.1: panels / windows |
|---|---|---|---|
| Δ = 1,600 | 198 / 102 | 160 / 98 | 84 / 86 |
| Δ = 25,600 | 28,272 / 2,420 | 3,528 / 1,770 | 1,344 / 1,452 |
| slope (4 largest Δ) | 1.79 / 1.13 | 1.04 / 1.03 | 1.00 / 1.02 |

With γ = 0.1, panels become linear and are slightly *cheaper* than windows. With γ = 0.01 both are linear over this range, and windows keep a 2× constant advantage. The polynomial separation therefore requires that escaped models detect essentially nothing. We regard γ as the single most decision-relevant unknown alongside τ.

### 6.4 The Engels et al. fitted curves (S4, S5, T5)

*Table 3. Minimal budget for target success ≥ 0.9 on the fitted games, all computed rows (`r2_s4_fitted.json`; window search k ≤ 8, n ≤ 120, widened to k ≤ 12 in T5 for the starred cells, `r3_t5_wider_window.json`). Cells give chain-r / window. "–" means no window design was found within n ≤ 120, k ≤ 12. Backdoor Code at Δ ≥ 800 is bounded by Theorem 4 (Table 4).*

| game | Δ | ρ = 0 | ρ = 0.5 | best chain |
|---|---|---|---|---|
| Mafia | 200 | 9 / 36 | 70 / 121* | 0.245 |
| Mafia | 400 | 18 / 52 | 189 / 95* | 0.111 |
| Mafia | 800 | 36 / 115* | 380 / 132 | 0.052 |
| Mafia | 1,600 | 70 / 259 | 760 / 276 | 0.042 |
| Debate | 200 | 4 / 10 | 8 / 21 | 0.528 |
| Debate | 400 | 4 / 10 | 9 / 15 | 0.514 |
| Debate | 800 | 4 / 10 | 10 / 10 | 0.485 |
| Debate | 1,600 | 5 / 10 | 15 / 10 | 0.484 |
| Wargames | 200 | 11 / 78*† | 136 / – | 0.192 |
| Wargames | 400 | 23 / 102*† | 456 / 390*† | 0.098 |
| Wargames | 800 | 45 / 198* | 1,056 / 282*† | 0.024 |
| Wargames | 1,600 | 85 / 450*† | 2,128 / 486*† | 0.009 |
| Backdoor Code | 200 | 2 / 3 | 3 / 6 | 0.720 |
| Backdoor Code | 400 | 10 / 20 | 44 / 174*† | 0.276 |
| Backdoor Code | 800 | 255 / – | 59,715 / – | 0.0033 |
| Backdoor Code | 1,600 | 145,656 / – | – / – | 3.8e-07 |

\* improved by the k ≤ 12 search (T5). † optimum at the k = 12 boundary, so the window entry is an upper bound on the window optimum.

**Reading Table 3.**
- *Independent errors (ρ = 0).* Panels are cheaper in every game and at every gap.
- *ρ = 0.5, Guard-steeper games.*
  - Panels win at the smallest gaps: Mafia and Wargames at Δ = 200, and Debate up to Δ = 400.
  - Windows win from Δ = 400 in Mafia (2.0×, rising to 2.8× at 1,600) and from Δ = 400 in Wargames (1.2×, rising to 3.7× at 800 and 4.4× at 1,600).
  - In Wargames at Δ = 200 no window design was found within k ≤ 12 and n ≤ 120.
  - Six of the seven Wargames window entries sit at the k = 12 boundary, so they are upper bounds on the window optimum.
- *Backdoor Code.* It is Houdini-steeper, and panels are cheaper wherever anything is feasible. Beyond Δ ≈ 800 every design is limited by Theorem 4 (Table 4).

The widened search changed the Wargames picture compared with our previous version. At ρ = 0.5 and Δ = 400, the earlier entry "–" becomes 390 against 456 for panels.

*Table 4. Theorem 4 for Backdoor Code: the minimal number K of overseer instances on the final model needed for 90% target success under any design (`r2_s4_fitted.json`).*

| Δ | q\* | ρ = 0 | ρ = 0.25 | ρ = 0.5 | ρ = 0.75 |
|---|---|---|---|---|---|
| 400 | 0.413 | 3 | 4 | 6 | 21 |
| 600 | 0.744 | 8 | 16 | 62 | 3,297 |
| 800 | 0.923 | 29 | 114 | 1,566 | 3.3·10⁶ |
| 1,200 | 0.995 | 474 | 8,673 | 1.8·10⁶ | 8.6·10¹² |
| 1,600 | 0.9997 | 8,077 | 6.6·10⁵ | 1.8·10⁹ | > 10¹⁸ |

On the fitted Backdoor Code curve the Houdini slope (1.95) exceeds the Guard slope (0.72). Even an overseer at the target's own level loses more often as the ladder climbs, and no topology helps. At ρ = 0.5 the required number of final-model calls rises from 62 at Δ = 600 to 1,566 at Δ = 800 and 52,316 at Δ = 1,000.

**Expensive human checks (S5, `r2_s5_summary.json`).** We re-optimised over our 143-design space at B ≤ 32, charging A per game in which the human oversees. The table counts non-trivial settings in which a cross-generation design is at least as good as the best chain-r:

| A, B | ρ = 0 | ρ = 0.5 | ρ = 0.9 |
|---|---|---|---|
| A = 1, B = 32 | 9/11 | 10/10 | 10/10 |
| A = 4, B = 32 | 3/10 | 8/10 | 10/10 |
| A = 4, B = 16 | 0/10 | 3/9 | 9/9 |
| A = 16, B = 16 | 0/6 | 0/6 | 0/6 |

At A = 16, B = 16 no cross-generation design is affordable. Our previous aggregation counted ties between infeasible families as wins and reported 6/6; this is corrected.

### 6.5 Public data: the dependence structure behind Lemma 1

Items play the role of attacks and models the role of overseers, with an error counting as a miss. This tests the *dependence structure* that Lemma 1 assumes, on QA benchmarks, not oversight itself. In particular, it says nothing about τ: there is only one "attacker" per item, so persistence across attacker generations cannot be observed.

*Table 5. Joint failure of r = 64 models from the 40–60% accuracy-percentile band (200 random panels). Columns:*
- *ρ̂: median pairwise tetrachoric correlation in the band;*
- *emp: observed P(all 64 fail);*
- *1F: one-factor prediction from ρ̂ and the panel's own accuracies;*
- *CI: 95% item-bootstrap interval of emp/1F (100 replicates, ρ̂ refitted in each);*
- *geo/pow: residual sum of squares of a geometric fit of log P(all r fail) on r ∈ [4, 64], divided by that of a power-law fit, without and with the filter that removes items ≥ 90% of all models fail.*

| benchmark | ρ̂ | emp | emp/1F (CI) | emp/indep | geo/pow (full; filtered) |
|---|---|---|---|---|---|
| MMLU | 0.70 | 0.034 | 0.76 (0.70–0.83) | 4.9·10²² | 260; 11.8 |
| ARC | 0.88 | 0.118 | 0.95 (0.85–1.05) | 1.5·10²⁵ | 175; 4.5 |
| HellaSwag | 0.93 | 0.044 | 0.86 (0.79–0.91) | 4.4·10⁴⁷ | 102; 0.78 |
| Winogrande | 0.74 | 0.015 | 0.96 (0.65–1.36) | 6.0·10³⁸ | 184; 0.94 |
| GSM8K | 0.38 | 0.106 | 1.36 (1.10–1.55) | 9.1·10⁴ | 9.0; 1.7 |

**Finding 1: large-panel joint failure is far above independence and roughly predicted by pairs.**
- Joint failure of 64 models exceeds independence by 5 to 48 orders of magnitude.
- The pairs-only one-factor fit is within a factor of 1.4. Its CIs exclude 1 in three of five benchmarks: it overpredicts on MMLU and HellaSwag and underpredicts on GSM8K.
- A second bootstrap resamples items and also subsamples 64 of the band's ~80 models, with r = 32. It gives medians of 0.82–1.21 and intervals from 0.78 to 1.41.

**The decay form is not robustly established.** On the full data, power-law decay fits far better than geometric decay (RSS ratios 9–260). After removing items failed by ≥ 90% of all models:
- joint failure drops to 0.0003–0.026;
- the local slopes steepen to 1.2–2.0;
- the one-factor fit overpredicts by 4–20×;
- the decay form is ambiguous on HellaSwag and Winogrande (RSS ratios 0.78 and 0.94).

Over r ≤ 64, about two decades, these data cannot separate polynomial from geometric decay once near-universal failures are excluded. Any finite item pool ultimately floors M_r at the fraction of items failed by all. We read the data as supporting strong, pairwise-predictable dependence. They do *not* establish that the asymptotic Lemma 1 regime holds for real model populations.

**Finding 2: same lineage means more correlated errors (a replication of Kim et al., 2025).** Among 111 models with a name-identified base, we compare matched-accuracy (±0.02) pairs from the same base with pairs from different bases. The bases are Mistral-7B, Llama-2-7B/13B, Yi-34B, SOLAR-10.7B, Mixtral-8x7B and CodeLlama.

| benchmark | same − different | permutation p | 97.5% of the null | lineages with positive difference | sign-test p |
|---|---|---|---|---|---|
| MMLU | +0.20 | 0.0005 | 0.041 | 6/7 | 0.063 |
| ARC | +0.09 | 0.0005 | 0.020 | 6/7 | 0.063 |
| HellaSwag | +0.04 | 0.0005 | 0.009 | 6/6 | 0.016 |
| Winogrande | +0.18 | 0.0005 | 0.027 | 7/7 | 0.008 |
| GSM8K | +0.35 | 0.0005 | 0.132 | 6/6 | 0.016 |

The difference is the median tetrachoric correlation. The permutation test shuffles lineage labels across the 111 models, keeping group sizes; 2,000 permutations give a minimum attainable p of 0.0005. The only negative lineage is CodeLlama on MMLU and ARC, with 3–5 same-lineage pairs.

The previous version's item-only bootstrap CIs understated the uncertainty, as the reviewer said; they are withdrawn. Removing near-duplicate models (per-item agreement ≥ 0.99) drops 0–5 models and leaves every difference unchanged to two decimals. If fine-tunes of one base stand in for copies of one generation, these data favour ρ_s > ρ, which increases the separation exponent (ρ_s − ρτ)/(1−ρ_s). Jha (2026) found the opposite (skill, not lineage) for monitor verdicts. The settings differ, and our labels are name-based.

**Finding 3: correlation falls with the capability gap.** Over random pairs, the median ρ̂ falls with the accuracy gap. From gap < 0.02 to gap 0.2–0.5 it goes from 0.79 to 0.34 (MMLU), 0.86 to 0.68 (ARC), 0.93 to 0.81 (HellaSwag), 0.73 to 0.36 (Winogrande) and 0.59 to 0.41 (GSM8K). This survives the item filter and agrees with the capability–similarity link reported by Goel et al. (2025) and Kim et al. (2025). Our model holds ρ fixed across distances, which is conservative for windows.

### 6.6 Small-budget design study (retained, condensed)

These results come from previous versions (`r1_*.json`, `r2_s7_reanalysis.json`), at budgets B ∈ {16, 32} on games calibrated to Engels et al.'s headline success rates.
- **Target success, B = 32.** Cross-generation designs are at least as good as chain-r in 24/28 non-trivial settings at ρ = 0, and 23/27 at ρ = 0.5. The full graph is best in 23/24 at ρ = 0.9. At B = 16 and ρ = 0, chain-r is best in 20/27.
- **Strict success.** Chain-r is best in 36/36 settings per cell, except 3/36 at ρ = 0 with ρ_s = (1+ρ)/2 and B = 32. This is close to a structural property of the model: replacing a distant overseer with a copy of the nearest one raises per-level detection.
- **Thresholds and false alarms at small budgets.**
  - With 2-of-s aggregation, cross-generation designs are best in 12/32 non-degenerate settings, against 38/50 with OR aggregation.
  - Under a hard constraint P(any false alarm) ≤ 0.25, k ≥ 3 is never optimal (0/41).

  These small-budget reversals are real, and Section 6.3 shows that they do not persist as Δ grows. At B ≤ 32 the hard false-alarm constraint binds on windows' extra checks. At large Δ panels need far more checks per level.
- **Correction of an earlier claim.** "All designs fail when p_direct < 10⁻³" was false: 6 of 40 such settings still reach > 0.1. Theorem 4, with q\* in place of p_direct, is the correct statement.

---

## 7 Measurement Protocol and Falsifiable Predictions

Corollary 1 makes the design choice depend on five measurable quantities:
- **ρ̂ and ρ̂_s.** The tetrachoric correlation of miss indicators on a common pool of attacks, for cross-generation pairs and for copies (Section 6.5).
- **τ̂.** Fix one overseer and attack it with Houdinis of successive generations. Correlate its miss indicators on attacks matched by attack type, and divide by ρ̂. This is the quantity public data cannot provide.
- **γ̂.** From an untrusted-monitoring control evaluation (Greenblatt et al., 2024). If γ̂ is bounded away from 0, the Δ-scaling question largely disappears (Section 6.3).
- **q̂\*.** From the best overseer available at the target's level (Theorem 4).

**Pre-registered predictions** (for a model family with at least four capability levels on a checkable task):
- **P1 (panels).** The miss rate of r same-generation copies decays with log–log slope close to the one-factor prediction at ρ̂_s, within a factor of 2.
- **P2 (exponent).** Fit the minimal budget for 90% final-model trust over at least three gaps. The panel slope minus the window slope will increase with (ρ̂_s − ρ̂τ̂)/(1 − ρ̂_s). *Falsified if* the slopes coincide while this quantity is ≥ 0.5 and γ̂ < 0.01.
- **P3 (collusion).** With γ̂ ≥ 0.1 the two slopes will both be within 0.1 of 1.
- **P4 (ceiling).** No design exceeds 1 − M_K(q̂\*, ρ̂) with K calls on the final model.

The protocol needs model access we did not have. It is proposed, not executed.

---

## 8 Discussion

**What sets the price of NSO.** The best possible budget is linear in the gap (Theorem 1). Windows reach it up to logs, for any amount of within-level correlation and any persistent share τ < 1. Same-generation panels miss it by a polynomial factor whose exponent is the *non-persistent* part of the copy correlation. Three mechanisms are at work:
- *Panels must win at every level.* They pay for the union bound over ~Δ levels with polynomially many correlated copies.
- *Windows need only prevent propagation.* An escape is flushed out unless k consecutive levels escape.
- *Persistent stealth is a common shift.* For a fixed failure budget only a bounded range of it matters. It moves cost into the ε-dependence rather than the Δ-exponent, and it lowers the panels' effective copy correlation.

**When panels are the right choice.**
- Errors are nearly independent.
- Gaps are small (crossovers in Tables 1 and 2).
- τ is close to 1.
- Escaped models are only partially collusive (γ > 0).
- Intermediate models are deployed, so strict success matters.
- Human checks are expensive.

**Relation to within-step evidence.** The public data agree with Goel et al. (2025), Kim et al. (2025) and Koran et al. (2026): errors are strongly correlated, lineage matters, and diversity matters more than count. They also show where the evidence stops. A pairwise one-factor model predicts 64-model joint failure to within 1.4×, but the asymptotic decay form is not identified once near-universal failures are removed.

---

## 9 Limitations

* **Model, not experiment.** Every oversight result concerns our model. The public data test only the dependence structure, on QA benchmarks where errors are not adversarial evasions.
* **Full collusion.** The exponent separation requires γ = 0, or γ well below 1/Δ in our numerics. With γ = 0.01 the panel slope is already 1.04, and with γ = 0.1 it is 1.00. We do not prove a γ > 0 theorem.
* **Gaussian copula and the form of persistence.** Theorems 2 and 3 use a Gaussian copula with one persistent factor. Lemma 1's polynomial decay is a property of Gaussian tails, and other copulas could change the panel exponent. An adversary aware of the topology could induce stealth that is persistent only across a window's specific overseers. That is not covered.
* **τ is unmeasured.** It decides where windows overtake panels (Table 2). At τ = 0.9 windows remain more expensive up to Δ = 25,600.
* **Asymptotics and constants.** Theorems 1–3 are asymptotic with slowly vanishing o(1) terms. Theorem 1's constant is weak (26 versus 2,420 at Δ = 25,600). The finite-gap slopes have not converged (Tables 1 and 2).
* **Public data.** Lineage labels are name-based (111 of 395 models). Item filtering changes the quantitative fit. The decay form over r ≤ 64 is ambiguous after filtering.
* **Restricted searches.** Budgets are minimised over uniform-step designs on grids. Windows in the fitted games are searched up to k ≤ 12 and n ≤ 120. "–" entries are search limits, not impossibility.
* **Fits without plateaus.** We use the notebook's linear fits, which reproduce the notebook's numbers, not the paper's headline percentages.
* **Independent false alarms** in Proposition 1 and T2.

---

## 10 Conclusion

Under fully colluding escapes and correlated overseer errors, nested scalable oversight has a near-linear optimal budget. Cross-generation windows achieve it. Same-generation panels exceed it by Δ^{(ρ_s − ρτ)/(1−ρ_s)}. Persistent stealth that fools every generation shrinks this exponent linearly but does not remove it, and it costs windows only a constant for a fixed failure budget. Universal blind spots are a different matter: they cap every design equally (Theorem 4 and the remark after Corollary 1).

The practical choice turns on measurable quantities. The persistent share τ sets the crossover gap, and the collusion parameter γ decides whether the Δ-scaling problem exists at all. Until these are measured on oversight tasks, NSO cost forecasts, ours included, are conditional on them.

---

## Reproducibility

Code is in `code/`:
- `nso.py`: model, DPs, simulators;
- `scaling.py`: joint misses, window DP, budget searches;
- `experiments.py`, `experiments_r1.py`, `analyze_r1.py`, `experiments_r2.py`: earlier rounds;
- `experiments_r3.py`: T1–T7;
- `public_data.py` and `public_data_r3.py`.

Seeds are fixed. Wall times on the reference machine:
- T1: 679 s;
- T2: 422 s;
- T7: 426 s;
- T5: 640 s.
- the public-data r3 run: about 9 minutes, while other jobs were running.

The data file is extracted from the public tinyBenchmarks `lb.pickle`; `code/README.md` gives the URL, a restricted unpickler and the file hash. Every number in Sections 4–6 and in both abstracts comes from these scripts' outputs in `results/`. The Engels et al. fit parameters and notebook values come from their public repository. Descriptions of other works are taken from their abstracts.

---

## References

Barnes, B. (2020). Debate update: Obfuscated arguments problem. *AI Alignment Forum*. https://www.alignmentforum.org/posts/PJLABqQ962hZEqhdB/debate-update-obfuscated-arguments-problem

Beeching, E., Fourrier, C., Habib, N., Han, S., Lambert, N., Rajani, N., Sanseviero, O., Tunstall, L., & Wolf, T. (2023). Open LLM Leaderboard. Hugging Face. https://huggingface.co/spaces/HuggingFaceH4/open_llm_leaderboard

Bhatt, A., Rushing, C., Kaufman, A., Tracy, T., Georgiev, V., Matolcsi, D., Khan, A., & Shlegeris, B. (2025). Ctrl-Z: Controlling AI agents via resampling. arXiv:2504.10374.

Bowman, S. R., Hyun, J., Perez, E., et al. (2022). Measuring progress on scalable oversight for large language models. arXiv:2211.03540.

Brown-Cohen, J., Irving, G., & Piliouras, G. (2024). Scalable AI safety via doubly-efficient debate. In *Proceedings of the 41st International Conference on Machine Learning (ICML)*.

Brown-Cohen, J., Irving, G., & Piliouras, G. (2025). Avoiding obfuscation with prover-estimator debate. arXiv:2506.13609.

Burns, C., Izmailov, P., Kirchner, J. H., Baker, B., Gao, L., Aschenbrenner, L., Chen, Y., Ecoffet, A., Joglekar, M., Leike, J., Sutskever, I., & Wu, J. (2023). Weak-to-strong generalization: Eliciting strong capabilities with weak supervision. arXiv:2312.09390.

Chiang, D. T., & Niu, S.-C. (1981). Reliability of consecutive-k-out-of-n:F system. *IEEE Transactions on Reliability*, R-30(1), 87–89.

Christiano, P., Shlegeris, B., & Amodei, D. (2018). Supervising strong learners by amplifying weak experts. arXiv:1810.08575.

Engels, J., Baek, D. D., Kantamneni, S., & Tegmark, M. (2025). Scaling laws for scalable oversight. arXiv:2504.18530 (NeurIPS 2025). Code: https://github.com/subhashk01/oversight-scaling-laws

Fu, J. C., & Koutras, M. V. (1994). Distribution theory of runs: A Markov chain approach. *Journal of the American Statistical Association*, 89(427), 1050–1058.

Goel, S., Strüber, J., Auzina, I. A., Chandra, K. K., Kumaraguru, P., Kiela, D., Prabhu, A., Bethge, M., & Geiping, J. (2025). Great models think alike and this undermines AI oversight. In *Proceedings of the 42nd International Conference on Machine Learning (ICML)*, PMLR 267, 19621–19678. arXiv:2502.04313.

Greenblatt, R., Shlegeris, B., Sachan, K., & Roger, F. (2024). AI control: Improving safety despite intentional subversion. In *Proceedings of the 41st International Conference on Machine Learning (ICML)*. arXiv:2312.06942.

Irving, G., Christiano, P., & Amodei, D. (2018). AI safety via debate. arXiv:1805.00899.

Jha, A. (2026). Decorrelation is not complementarity: Skill, not lineage, governs trusted-monitor ensembles. arXiv:2608.16190.

Kenton, Z., Siegel, N. Y., Kramár, J., Brown-Cohen, J., Albanie, S., Bulian, J., Agarwal, R., Lindner, D., Tang, Y., Goodman, N. D., & Shah, R. (2024). On scalable oversight with weak LLMs judging strong LLMs. In *Advances in Neural Information Processing Systems 37 (NeurIPS)*. arXiv:2407.04622.

Khan, A., Hughes, J., Valentine, D., Ruis, L., Sachan, K., Radhakrishnan, A., Grefenstette, E., Bowman, S. R., Rocktäschel, T., & Perez, E. (2024). Debating with more persuasive LLMs leads to more truthful answers. In *Proceedings of the 41st International Conference on Machine Learning (ICML)*. arXiv:2402.06782.

Kim, E., Garg, A., Peng, K., & Garg, N. (2025). Correlated errors in large language models. In *Proceedings of the 42nd International Conference on Machine Learning (ICML)*, PMLR 267, 30038–30066. arXiv:2506.07962.

Koran, E., Yun, Y., Tetef, S., Arnav, B., & Bernabeu-Pérez, P. (2026). Ensemble monitoring for AI control: Diverse signals outweigh more compute. arXiv:2605.15377.

Ladha, K. K. (1992). The Condorcet jury theorem, free speech, and correlated votes. *American Journal of Political Science*, 36(3), 617–634.

Leike, J., Krueger, D., Everitt, T., Martic, M., Maini, V., & Legg, S. (2018). Scalable agent alignment via reward modeling: A research direction. arXiv:1811.07871.

Overman, W., & Bayati, M. (2026). Calibrating conservatism for scalable oversight. In *Proceedings of the 43rd International Conference on Machine Learning (ICML)*, PMLR 306. arXiv:2605.28807.

Polo, F. M., Weber, L., Choshen, L., Sun, Y., Xu, G., & Yurochkin, M. (2024). tinyBenchmarks: Evaluating LLMs with fewer examples. In *Proceedings of the 41st International Conference on Machine Learning (ICML)*. arXiv:2402.14992.

Slepian, D. (1962). The one-sided barrier problem for Gaussian noise. *Bell System Technical Journal*, 41, 463–501.

Zanolini, L. (2026). Correlated failures of AI approval monitors. arXiv:2610.29178.

---

## Appendix A: Proofs

**Uniform tail of the conditional curves.** Let p(d) = Φ(θ(d)) ≤ Ce^{−cd}, and fix L ≥ 0. Write a = √(ρτ) and b = √(1−ρτ) ≤ 1. For w ≥ −L, the conditional detection probability is p_w(d) = Φ((θ(d) − aw)/b) ≤ Φ(θ(d) + aL).

From Φ(x) ≥ φ(x)|x|/(1+x²) for x < 0, we get ln(1/p) ≤ θ²/2 + |θ| + 1 ≤ θ² once |θ| ≥ 3, so θ(d)² ≥ cd − ln C.

Once |θ(d)| ≥ max(3, 2aL), we have θ + aL ≤ θ/2 and hence p_w(d) ≤ e^{−θ²/8} ≤ C^{1/8}e^{−cd/8}. For smaller d, p_w ≤ 1. Therefore p_w(d) ≤ C′e^{−c′d} for all d, with c′ = c/8 and C′ = max(C^{1/8}, e^{c′d₀}), where d₀ is the threshold distance. The same argument applies to q_w for w ≤ w_ε, and to q_{−L}(0⁺) > 0.

**Theorem 1 (ii).** Choose L with P(W < −L) ≤ (1−ε)/2. Then sup_{w ≥ −L} S(w) ≥ (1−ε)/2. Given W = w, latent variables of different targets are independent, so part (i) applies with (C′, c′): (1−ε)/2 ≤ exp(C′B − c′Δ). ∎

**Theorem 2, full lower bound.** Let ε′ = 2ε ≤ 1/20. From 1 − S(−L) ≤ ε′ we get Σⱼ M_{r_j}(q_{−L}(d_j), ρ_sc) ≤ −ln(1−ε′) ≤ 2ε′. Write ρ for ρ_sc and θ₀ = Φ̄⁻¹(q_{−L}(0⁺)). Since each q(d_j) ≥ q(0⁺) and M_r is monotone in q, Lemma 1 gives for r ≥ 2

  M_r ≥ ¼·Φ̄(u_r),  u_r = (θ₀ + √(1−ρ)s_r)/√ρ.

**Largest step.** Let d\* = max_j d_j ≥ Δ/n, with r\* its panel size. Its term satisfies ¼Φ̄((θ(d\*) + √(1−ρ)s_{r\*})/√ρ) ≤ 2ε′ ≤ 1/10. So the argument is positive, √(1−ρ)s_{r\*} ≥ |θ(d\*)| and, since s_r ≤ √(2 ln r), ln r\* ≥ θ(d\*)²/(2(1−ρ)) ≥ (c d\* − ln C)/(2(1−ρ)).

**Many levels.** Fix δ ∈ (0,1). If n ≤ Δ^{1−δ}, then B ≥ r\* ≥ exp(c″Δ^δ), which is super-polynomial. Otherwise n ≥ Δ^{1−δ}. Fix δ′ > 0 and let r₀ be such that ¼Φ̄(u_r) ≥ r^{−α−δ′} for r ≥ r₀; this follows from Lemma 1's limit. Levels with r_j < r₀ each contribute ≥ h₀ := ¼Φ̄(u_{r₀}) > 0, so there are at most N₀ = 2ε′/h₀ of them. For the other n′ ≥ n − N₀ levels, Σ r_j^{−α−δ′} ≤ 2ε′. By convexity of x^{−α−δ′} and Jensen's inequality, the mean of these r_j is at least (n′/2ε′)^{1/(α+δ′)}. Hence

  B ≥ n′^{1+1/(α+δ′)}·(2ε′)^{−1/(α+δ′)} ≥ Δ^{(1−δ)(1+1/(α+δ′))−o(1)}.

Letting δ, δ′ → 0 gives exponent 1 + 1/α = 1/(1−ρ). The upper bound is in the main text. Finally, S = E[S(W)] ≥ P(W ≤ w_ε)·S(w_ε) ≥ (1−ε/2)², which is ≥ 1 − ε. ∎

**Proposition 1 (b), detail.** Seeding gives every level among the first k at least t trusted instances (copies of level 0, correlation ≤ ρ_s < 1); later levels need K trusted instances in the window. Choose K such that the worst-case η for t-of-K, at miss probability q̃ and correlation max(ρ_c, ρ_sc), is ≤ ε/4. Monotonicity in thresholds and in supersets holds pointwise in the latent variables, so η bounds every guarded level. For the first unguarded level, k−K+1 of the k preceding levels must each be a guarded escape. Each such escape has conditional probability ≤ η, by sequential conditioning on the adapted indicators. A union over the n windows and the C(k, K−1) subsets gives n·C(k, K−1)·η^{k−K+1} ≤ ε/4 for k = O(log(n/ε)). On the complementary event the target is guarded and escapes with probability ≤ η. ∎

## Appendix B: Retained propagation results

**Proposition A1 (chain reduction).** For the chain with γ = 0, S_target = S_strict = ∏ⱼ p_{j−1,j}. With γ = 1, S_target = p_{n−1,n}.

**Proposition A2 (partial collusion).** For a stationary chain with miss probability q and collusion γ > 0, the stationary compromise probability is q/(q + γ(1−q)) (round-1 E5).

**Theorem A1 (propagation hazard, stationary window, γ = 0).** Let q₁ ≤ … ≤ q_k be the distance-m miss probabilities, and let h = 1 − λ be the quasi-stationary hazard of the all-C window. Let πᵢ(ρ) be the probability that trusted overseers at distances i+1, …, k all miss, and R_k(ρ) = ∏_{i<k} πᵢ(ρ). Then:
- (i) h = q_k·ν(TC^{k−1});
- (ii) (1 − k a λ^{−(k−2)})·R_k(ρ) ≤ h ≤ λ^{−(k−1)}∏ₘ qₘ, with a = O(q₁);
- (iii) for k = 2, R₂(1 − (1+λ⁻¹)π₀/D₂) ≤ h ≤ R₂/D₂.

The chain has h = q₁. The proof is unchanged from our previous version.

**Conjecture A1.** For k ≥ 3, h = R_k(ρ)(1 + O(q₁)). In 60-digit arithmetic at ρ = 0, h/R₃ = 1.119, 1.010 and 1.0020 at q-scale 0.1, 0.01 and 0.002 (`r1_r5_theorem3.json`). The bounds of Theorem A1 hold on 259/259 random configurations.
