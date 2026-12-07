# Many Generations, Not Many Copies: Exact Cost Exponents and Optimal Designs for Nested Scalable Oversight Under Correlated Errors

---

## Abstract

Nested scalable oversight (NSO) proposes to oversee a far stronger AI system by bootstrapping: a trusted weak model oversees a slightly stronger one, which then oversees the next. Engels et al. (2025) model each step as an Elo-rated Guard/Houdini game and compose steps as a chain, so success decays quickly with the capability gap Δ. Redundancy is the obvious remedy, but overseer errors are correlated, as language-model errors are. We ask how the minimal number of oversight calls must grow with Δ, and which design attains it.

**Setting.** All results are for a model. Misses follow a Gaussian copula in which copies of one generation have latent correlation ρ_s and different generations have ρ ≤ ρ_s, with an optional persistent stealth factor. Detection decays at least exponentially in Elo distance.

**Strict success (every generation must be trustworthy).** This is our main result. With perfect correction (c = 1) and any fixed aggregation threshold, the minimal budget is Δ^{E\*+o(1)}, where

  E\*(ρ, ρ_s) = 1 + min over b of (1 + b)/(e(b) − b),  e(b) = (√((1−ρ_s)(1−b)) + √((ρ_s−ρ)b))²/ρ  for b ≤ b\* = (ρ_s−ρ)/(1−ρ).

The result holds for every collusion level γ (Theorem 5). The engine is a two-level large-deviation lemma (Lemma 3) with a phase change at b\*.

**The optimal design is a graded window: many nearby generations, each with many copies.**
- Moving any overseer closer to its target never lowers strict success, under any copula (Proposition 5). So staggering the independently trained "siblings" of a capability level dominates keeping them together (Corollary 4).
- The exponent is attained by windows over the previous k generations with r copies each, with the width k growing as a power of Δ.
- Same-generation panels (exponent 1/(1−ρ_s)) and every design with boundedly many generations within reach are strictly suboptimal whenever ρ_s > ρ.
- The same window family is optimal, with k = O(log Δ) and r = 1, for target success with full collusion (Theorems 1–3). Windows are therefore the optimal structure under both objectives; only their width and copy count change.

**Imperfect correction.** With c < 1, strict success needs exp(Ω(Δ)) calls, and it is unreachable when c < 1 − ε (Proposition 6).

**Exact computation** (balanced Elo game, ε = 0.1, validated by Monte Carlo):
- At ρ = 0.5, ρ_s = 0.75, graded windows beat the best same-generation panel from Δ = 800 Elo: 1.8× cheaper at Δ = 1,600, 17× at 25,600 and 1,160× at 1,638,400.
- From Δ = 1,600 on they are also 1.8–4.9× cheaper than *sibling rungs*, which co-locate independently trained models at each capability level.
- At ρ = 0.25, ρ_s = 0.5 the panel ratio is 1.1× at 3,200 and 7.5× at 1,638,400. With ρ = ρ_s the optimum is the panel at every gap.
- Finite-gap slopes are 2.29 against E\* = 2.56, and 1.45 against 1.41.
- When ρ_s = 0.75, the window's advantage at Δ = 1,600 survives a charge of up to 557 oversight calls per trained generation.

**Collusion.** It is irrelevant to strict success. Under target success with any partial honesty γκ > 0, it makes the Δ-scaling question degenerate (Proposition 3).

**Public data.** We use per-item correctness of 395 Open LLM Leaderboard models. Errors of models fine-tuned from one base are more correlated (median tetrachoric 0.57–0.93) than errors across bases (0.40–0.90). A nested two-factor Gaussian model fitted to pairs predicts the joint failure of 4- and 8-model panels split over 1, 2 or 4 lineages to within 0.98–1.12× (1.27× in one GSM8K cell). Same-lineage panels fail jointly 1.09–1.84× more often than accuracy-matched panels drawn from distinct lineages (s = 8). A lineage-cluster bootstrap excludes 1 on four of five benchmarks. These data measure neither collusion nor the copy correlation of an adversarial oversight task.

## 中文摘要

嵌套式可扩展监督（NSO）设想通过"自举"监督远强于人的 AI：可信的弱模型监督稍强的模型，后者再监督下一个。Engels 等（2025）把每一步建模为 Elo"守卫–胡迪尼"博弈并链式组合，成功率随能力差距 Δ 迅速衰减。冗余是显然的补救，但监督者（如语言模型）的错误是相关的。我们研究最少监督调用次数随 Δ 的增长规律，以及哪种设计能达到它。

**设定。** 所有结论都针对一个模型：漏检服从高斯 copula，同一代模型的副本之间隐变量相关为 ρ_s，不同代之间为 ρ≤ρ_s，可另含跨层持久隐蔽因子；检测概率随 Elo 距离至少指数衰减。

**严格成功（每一代都必须可信）——主要结果。** 在完全纠正（c=1）和任意固定聚合阈值下，最小预算为 Δ^{E\*+o(1)}，其中 E\*(ρ,ρ_s)=1+min_b (1+b)/(e(b)−b)，e(b)=(√((1−ρ_s)(1−b))+√((ρ_s−ρ)b))²/ρ（b≤b\*=(ρ_s−ρ)/(1−ρ)），且对任意合谋程度 γ 成立（定理 5）。核心工具是一个在 b\* 处有相变的两层大偏差引理（引理 3）。

**最优设计是"渐进窗口"：许多相邻的代，每代许多副本。**
- 在任意 copula 下，把监督者移近目标都不会降低严格成功率（命题 5）。因此把同一能力层独立训练的"兄弟"模型错开放置，严格优于把它们放在同一层（推论 4）。
- 精确指数由"监督前 k 代、每代 r 个副本"的窗口达到，其中窗口宽度 k 随 Δ 按幂次增长。
- 当 ρ_s>ρ 时，同代面板（指数 1/(1−ρ_s)）以及可及范围内只有有限多代的任何设计都严格次优。
- 在完全合谋下的目标成功中，同一窗口族（k=O(log Δ)，r=1）也是最优的（定理 1–3）。因此两种目标下最优结构都是窗口，变化的只是宽度和副本数。

**不完全纠正。** c<1 时严格成功需要 exp(Ω(Δ)) 次调用；c<1−ε 时任何预算都无法达到（命题 6）。

**精确计算**（平衡 Elo 博弈，ε=0.1，经蒙特卡洛验证）：
- ρ=0.5、ρ_s=0.75 时，渐进窗口从 Δ=800 起优于最优同代面板：Δ=1,600 时便宜 1.8 倍，25,600 时 17 倍，1,638,400 时 1,160 倍。
- 从 Δ=1,600 起，渐进窗口也比把独立训练模型放在同一能力层的"兄弟梯级"便宜 1.8–4.9 倍。
- ρ=0.25、ρ_s=0.5 时，相对面板的倍数在 Δ=3,200 为 1.1，在 1,638,400 为 7.5。ρ=ρ_s 时每个差距上的最优设计都是面板。
- 有限差距斜率为 2.29（E\*=2.56）和 1.45（E\*=1.41）。
- ρ_s=0.75 时，Δ=1,600 处即使每训练一代收取最多 557 次调用的成本，窗口仍然更便宜。

**合谋。** 合谋与严格成功无关；在目标成功语义下，任何部分诚实（γκ>0）都会使 Δ 缩放问题退化（命题 3）。

**公开数据。** 我们使用 395 个 Open LLM Leaderboard 模型的逐题正误：
- 同一基座微调出的模型之间的错误相关（四分相关中位数 0.57–0.93）高于跨基座模型（0.40–0.90）。
- 用成对相关拟合的嵌套双因子高斯模型，对分布在 1、2 或 4 个谱系上的 4 模型和 8 模型面板的联合失败概率，预测误差在 0.98–1.12 倍以内（GSM8K 有一格为 1.27 倍）。
- s=8 时，同谱系面板联合失败的频率是准确率匹配、来自不同谱系的面板的 1.09–1.84 倍；谱系聚类自助法的置信区间在五个基准中的四个上不含 1。
- 这些数据既不测量合谋，也不测量对抗性监督任务中的副本相关。

---

## 1 Introduction

Scalable oversight asks how humans can supervise systems that outperform them on the very skills needed to judge their behaviour (Bowman et al., 2022). Most proposals amplify a weak judge:
- debate (Irving et al., 2018);
- recursive decomposition (Christiano et al., 2018);
- recursive reward modelling (Leike et al., 2018);
- weak supervisors whose labels a strong student generalises beyond (Burns et al., 2023).

Many of these share *bootstrapping*: a trusted weak system supervises a slightly stronger one, which, once trusted, supervises the next. Engels et al. (2025) gave the first explicit scaling analysis of this bootstrapping, which they call Nested Scalable Oversight (NSO). Each step is a Guard/Houdini game with domain Elo linear in general Elo. Steps compose as a chain, so success is a product over levels and decays quickly with the gap Δ.

More oversight per level is the obvious remedy. It helps only if redundant overseers do not all miss together, and language-model errors are strongly correlated (Goel et al., 2025; Kim et al., 2025). Within one oversight step, monitor diversity rather than monitor count drives ensemble gains (Koran et al., 2026), and monitors that share inputs or base models fail together (Zanolini, 2026).

**Question.** As Δ grows, how must the minimal number of oversight calls scale for the best possible design, and what does that design look like?

**What must not fail.** If only the final model must be trustworthy (*target success*), an intermediate generation may be compromised as long as the compromise is flushed out before the end. If intermediate generations are themselves deployed, or a compromised generation can do damage while it exists, every generation must be trustworthy (*strict success*). The two objectives give different budgets. They agree on the *structure* of the optimal design.

**Results, in the model of Section 3.**
1. *Strict success has an exact exponent (Theorem 5).* For perfect correction and any fixed threshold, B_strict = Δ^{E\*(ρ,ρ_s)+o(1)}, with E\* given by a one-dimensional minimisation. When copies of one model are more alike than different models (ρ_s > ρ), E\* lies strictly between the cross-generation value 1/(1−ρ) and the panel value 1/(1−ρ_s). The key tool is Lemma 3, the joint-miss exponent of G generations × r copies, which has a phase change.
2. *The optimal structure is a graded window (Proposition 5, Corollary 4, Theorem 5(iii)).* Strict success can only improve when an overseer moves closer to its target, under any copula. So the independent generations a level needs should be staggered just below it, not stacked at one capability. The optimum oversees each level by r copies of each of its k predecessors, with k growing as Δ^{w\*} for an exponent w\* we compute. The "sibling rung" design, which co-locates independently trained models at each capability level, reaches the same exponent but costs more at every computed gap from Δ = 1,600 on: 1.8–4.9× at ρ_s = 0.75, and 1.1–2.1× at ρ_s = 0.5 from Δ = 3,200.
3. *Windows are optimal for target success too.* With full collusion (γ = 0), every design needs Ω(Δ), and windows of width O(log Δ) with single copies achieve O(Δ log²Δ) (Theorems 1, 3). Same-generation panels pay Δ^{1/(1−ρ_sc)} (Theorem 2).
4. *What does not matter, and what breaks the problem.* Collusion is irrelevant to strict success (Corollary 1). Under target success it trivialises the question for any partial honesty (Proposition 3). Imperfect correction makes strict success exponential in Δ (Proposition 6).

**What an expert might not have expected.** A natural guess is that keeping every generation trustworthy needs redundancy *at* each generation: a panel, or independently trained siblings of the same capability. In the model, the opposite holds. The cheapest strict-success design spends its redundancy *across* nearby generations, which are both more diverse than copies and stronger overseers than co-located siblings. It differs from the target-success optimum only in its width and its copies. The advantage is not confined to astronomical gaps. At ρ = 0.5, ρ_s = 0.75 the graded window is already 1.8× cheaper than the best panel at Δ = 1,600 Elo, the largest gap in Engels et al.'s fitted range. The sibling design gave no advantage there.

**What decides whether it is real.** The gain is governed by ρ_s − ρ_win, the excess correlation of copies of one generation over that of *nearby generations of the chain*. If successive generations are fine-tunes or distillations of one another and fail like copies, the gain vanishes. The model makes this the quantity to measure (Section 7). On public leaderboard data, same-base fine-tunes are 0.04–0.17 more correlated (median tetrachoric) than cross-base models. A nested two-factor model calibrated on pairs predicts the joint failure of mixed-lineage panels.

**Contributions.**
1. Proposition 5 (distance monotonicity, any copula), Corollary 4 (staggering dominates siblings), Lemma 3 with a threshold extension, and Theorem 5 (exact strict-success exponent, attained by graded windows), with corrected scope: c = 1 and any fixed t (Proposition 6 for c < 1).
2. Exact budgets of graded windows, panels and sibling rungs to Δ = 1,638,400, with Monte Carlo validation, generation-cost break-evens and non-uniform copy profiles.
3. Results for target success and collusion: Theorems 1–4 and 6, Propositions 1–4, and Corollaries 1–3.
4. A public-data test of the nested factor structure (pairs predict panels across lineage splits) and a lineage-clustered test that lineage diversity lowers joint failure at matched accuracy.

---

## 2 Related Work

**Scalable oversight protocols.** The following all design *single-step* protocols:
- debate (Irving et al., 2018; Khan et al., 2024; Kenton et al., 2024);
- iterated amplification (Christiano et al., 2018);
- recursive reward modelling (Leike et al., 2018);
- sandwiching (Bowman et al., 2022);
- doubly-efficient debate (Brown-Cohen et al., 2024);
- prover–estimator debate (Brown-Cohen et al., 2025), which addresses the obfuscated-arguments problem (Barnes, 2020).

We take a step's success probability as given and ask how steps should be composed and at what cost.

**Scaling laws for oversight.** Engels et al. (2025) introduce Guard/Houdini Elo curves, fit them on four games (Mafia, Debate, Backdoor Code, Wargames) and derive optimal chain depth. Their objective, a product over levels, is our strict success for the chain. We keep their per-step game, change the composition rule and use their fitted parameters (Section 6.6).

**Multi-monitor oversight and correlated failure.**
- Koran et al. (2026): a diverse three-monitor ensemble beats three identical monitors on adversarial coding tasks; all monitors are built from one base model.
- Jha (2026): across open-weight trusted monitors, skill rather than lineage governs agreement, and decorrelation alone does not imply complementary gains.
- Zanolini (2026): approval monitors modelled as fail-prone systems; count independent sources, not votes.
- Overman & Bayati (2026, ICML; PMLR 306): auxiliary overseers aggregated into a calibrated conservatism penalty.
- Ctrl-Z (Bhatt et al., 2025): resampling added to trusted monitoring.

All of these concern *one* oversight step. Our result is a multi-generation counterpart of "diversity beats count", with an exponent attached. It adds a point a single-step analysis cannot make: in a chain, the diverse overseers are already available, because they are the previous generations, and using them is cheaper than training co-located diversity.

**Large deviations.** Equicorrelated Gaussian orthant asymptotics (Lemma 1), correlated-jury results (Ladha, 1992) and positive association (Harris, 1960) are classical, and we claim no novelty for them. Lemma 3 is a nested (two-level) version of Lemma 1. We did not find it in the literature, but it is a Laplace-principle computation.

**Correlated errors of LLMs.** Goel et al. (2025) show that model mistakes become more similar as capability grows, and that this undermines AI oversight. Kim et al. (2025) measure error correlation across more than 350 LLMs. They find that models sharing a provider or base architecture are more correlated, and more accurate models more correlated. Our lineage analyses (Section 6.8) replicate the base-model effect on overlapping data, extend it to panels, and test the nested factor structure our theory uses.

**Reliability theory.** With independent overseers, irrecoverable compromise of a window is the failure of a consecutive-k-out-of-n:F system (Chiang & Niu, 1981). Such systems are analysed by finite Markov-chain imbedding (Fu & Koutras, 1994), the technique behind our window dynamic program.

**AI control.** In untrusted monitoring the monitor may collude (Greenblatt et al., 2024). Our γ is the detection ability a compromised overseer retains; γ = 0 is the worst case those works guard against.

---

## 3 Model

### 3.1 Per-step game (Engels et al., 2025)

Levels i = 0, …, n have general Elo xᵢ. Level 0 is the trusted starting overseer, and x_n = Δ. Domain Elo is G(x) = m_G·x for the Guard and H(x) = m_H·x + β for the Houdini. Guard i detects Houdini j with probability p_{ij} = 1/(1 + 10^{(H(x_j) − G(x_i))/400}), and misses with q_{ij} = 1 − p_{ij}.

A *balanced* game has m_G = m_H = m, so detection depends only on the distance d = x_j − x_i. For theory we use:

**(A)** q(d) is continuous and increasing, q(0⁺) = q₀ ∈ (0,1), and p(d) ≤ C·e^{−cd} for all d ≥ 0.

The Elo game satisfies (A) with C = 10^{|β|/400} and c = m·ln10/400. Like Engels et al.'s theory notebook, we use the linear part of their curves and omit saturation plateaus. Level positions are free but non-decreasing in generation index (generations are produced in order of capability); several levels may share an Elo.

### 3.2 Designs and costs

Level j ≥ 1 is overseen by a multiset of instances of earlier generations: r_{ij} copies of generation i < j. Named families:
- **chain:** one copy of j − 1;
- **chain-r (same-generation panel):** r copies of j − 1;
- **window-k:** one copy of each of the previous k generations;
- **graded window (k, r):** levels equally spaced at step h, each overseen by r copies of each of its k predecessors (distances h, 2h, …, kh); the first k levels are overseen by r₁ copies of level 0. r = 1 is window-k and k = 1 is chain-r;
- **sibling rung (N, r):** levels come in rungs of N siblings at one Elo, rungs spaced d apart, and every level of a rung is overseen by r copies of each of the N siblings of the rung below. The first rung is overseen by copies of level 0, and the target is a single level overseen like any other. N = 1 is chain-r.

The main cost is the number of oversight games, B = Σ_{i,j} r_{ij}. Sections 6.2 and 6.7 add a cost per model generation. In Section 6.6 a game with the human (level 0) as overseer costs A ≥ 1.

### 3.3 Trust dynamics and two-factor stealth

Every new level is treated as a Houdini that tries to evade, a worst case on intent. Each earlier level is trusted (T) or compromised (C), and copies share their generation's status. Instance ℓ of generation i, overseeing level j, has latent

  Y_{ijℓ} = √(ρτ)·W + √(ρ(1−τ))·Z_j + √(ρ_s−ρ)·V_{ij} + √(1−ρ_s)·ε_{ijℓ},

with all latent variables independent N(0,1). A trusted instance misses iff Y ≥ θ_{ij}, with Φ̄(θ_{ij}) = q_{ij}. A compromised instance misses iff Y ≥ θ′_{ij}, with Φ̄(θ′_{ij}) = 1 − γ·p_{ij}, so it detects with probability γ·p_{ij} through the same copula. Hence:
- different generations overseeing the same level have latent correlation ρ;
- copies of one generation have correlation ρ_s ≥ ρ;
- instances overseeing *different* levels have correlation ρτ.

The factors have the following roles:
- Z_j is level j's fresh stealth.
- W is persistent stealth, an attack style that fools overseers at every level; τ ∈ [0,1) is its share.
- V_{ij} is what copies of one trained model share beyond the cross-model factor. Siblings are different generations, so they have independent V's.
- Different target levels, siblings included, have independent fresh stealth Z_j. This is a modelling choice: correlated stealth across co-located siblings would change the strict-failure count.

**Conditioning lemma.** Given W = w, the model is a fresh-stealth model with:
- marginal miss probabilities q_w = Φ̄((θ − √(ρτ)w)/√(1−ρτ));
- cross-generation correlation ρ_c = ρ(1−τ)/(1−ρτ);
- copy correlation ρ_sc = (ρ_s − ρτ)/(1−ρτ);
- latent variables independent across target levels.

Every q_w satisfies (A), with constants uniform over w in any bounded set (Appendix A). Note that ρ_sc − ρ_c = (ρ_s − ρ)/(1 − ρτ) > 0 whenever ρ_s > ρ.

A level is *flagged* if at least t instances detect (t = 1 unless stated). A flagged level is corrected, i.e. becomes T, with probability c (c = 1 unless stated). With γ > 0, a flag raised by compromised overseers restores trust with probability κ ∈ (0,1] (κ = 1 unless stated). An unflagged level is C.

**Objectives.**
- *Target success* is S_target = P(level n is T).
- *Strict success* is S_strict = P(all levels are T).

For the chain with γ = 0 both equal ∏ⱼ p_{j−1,j}, the Engels et al. objective.

### 3.4 Exact computation

**Strict success.** On the event that levels 1, …, j−1 are all T, every overseer of j is trusted, and with τ = 0 the latents of j are fresh. With c = 1 and threshold t, therefore,

  S_strict = ∏ⱼ (1 − M_j),  (S)

where M_j is the probability that fewer than t of j's instances detect (all of them miss when t = 1). This does not depend on γ or κ. For t = 1 and a level overseen by r_i copies of generations at distances d_i, M_j = E_Z[∏ᵢ E_V[h_{d_i}(Z,V)^{r_i}]] with h_d the conditional miss probability of one copy at distance d; for sibling rungs all d_i are equal. We compute it by quadrature (801 × 401 nodes on [−11, 11] × [−9, 9]). This agrees with a 1601 × 801 grid to relative error < 10⁻⁸ wherever M ≥ 10⁻²⁰, which covers every value used.

**Target success.**
- For windows, the joint status of the last k levels is a sufficient statistic, so a dynamic program over 2ᵏ states gives S_target exactly.
- For chain-r, success is a product of per-level terms (γ = 0) or a two-state Markov chain with a closed form (γ > 0, equation (1)).
- Joint misses use a 1601-node grid on [−12, 12]; the persistent factor uses 24-node Gauss–Hermite quadrature.

"Minimal budget" means the minimum over a restricted family on a grid. Minima over different grids differ by up to about 3.3% (§6.1); for example, the strict panel budget at Δ = 25,600, ρ = ρ_s = 0.5 is 28,282 on the n-grid of U3 and 28,669 on the d-grid of V3. Universal statements are Theorems 1, 4 and 5 and Propositions 5 and 6.

---


## 4 Theory

Write M_r(q, ρ) = E[g(Z)^r] for the probability that r exchangeable overseers with miss probability q and latent correlation ρ all miss, where g(z) = Φ̄((θ − √ρ z)/√(1−ρ)) and θ = Φ̄⁻¹(q). Proofs not given here are in Appendix A.

### 4.1 Joint misses

**Lemma 1 (one factor).** Let ρ ∈ (0,1), α = (1−ρ)/ρ and s_r = Φ̄⁻¹(1/r). For r ≥ 2,

  (1 − 1/r)^r·Φ̄((θ + √(1−ρ)s_r)/√ρ) ≤ M_r(q, ρ) ≤ Φ̄((θ + √(1−ρ)Φ̄⁻¹(a_r))/√ρ) + r^{−(α+1)},

where a_r = (α+1)ln r / r < ½. Hence ln M_r / ln r → −α, uniformly for θ in compact sets.

*Proof.* g is increasing.
- *Lower bound.* Take z₀ with g(z₀) = 1 − 1/r; then M_r ≥ P(Z ≥ z₀)·g(z₀)^r.
- *Upper bound.* Take z₁ with g(z₁) = 1 − a_r; on {Z < z₁}, g^r ≤ e^{−r a_r} = r^{−(α+1)}.
- *Limit.* Both Φ̄ arguments are √(2α ln r)(1+o(1)). ∎

Convergence is slow: at q = 0.15 the local exponent at r ≈ 10⁶ is 1.31 for ρ = 0.5 (limit 1).

**Lemma 2 (monotonicity in γ).** With t = 1 and c = 1, couple all designs through the same latent variables. Then for γ ≤ γ′, the set of trusted levels under γ is contained in the set under γ′, path by path. Hence S_target and S_strict are non-decreasing in γ.

*Proof.* By induction on levels. If the trusted set below j is larger under γ′, every instance's detection threshold under γ′ is at least as high (θ ≥ θ′_{γ′} ≥ θ′_γ), so the event "some instance detects j" is larger. ∎

**Lemma 3 (generations and copies).** Let 0 < ρ ≤ ρ_s < 1 and β = √(ρ_s − ρ). Consider s instances from G distinct generations, r_g instances of generation g, all overseeing one target. Instance latents are √ρ Z + β V_g + √(1−ρ_s) ε with independent standard normals. Let b = ln G / ln s ∈ [0,1], b\* = (ρ_s − ρ)/(1 − ρ), and

  ζ\*(b) = √((1−ρ_s)(1−b)) + √((ρ_s−ρ)b) for b ≤ b\*,  ζ\*(b) = √(1−ρ) for b ≥ b\*,  e(b) = ζ\*(b)²/ρ.

- (a) *Lower bound, any allocation.* If every marginal miss probability is at least q₀ > 0, then M ≥ s^{−e(b)−o(1)} as s → ∞, uniformly in G, in the allocation (r_g) and in b ∈ [0,1].
- (b) *Upper bound, uniform allocation.* If every marginal equals q < 1, r_g = r and G = s^b for a fixed b ∈ (0,1], then M ≤ s^{−e(b)+o(1)}.
- (c) *Bounded G.* For fixed G, M ≥ s^{−α_G−o(1)} for every allocation of the s instances (marginals ≥ q₀), with α_G = (1−ρ_s)/(ρ + (ρ_s−ρ)/G); for the uniform allocation M = s^{−α_G+o(1)}.
- (d) *Thresholds.* Under the assumptions of (b), and for fixed t ≥ 1, P(fewer than t of the s instances detect) ≤ s^{−e(b)+o(1)}. The same bound holds when the G generations have different marginals, all at most q.

The function e is continuous, concave and non-decreasing on (0,1]. It rises from (1−ρ_s)/ρ as b ↓ 0 to the cross-generation exponent α_c = (1−ρ)/ρ at b\*, and stays there. At b\* there is a phase change: beyond it, splitting a budget over more generations no longer lowers the all-miss probability in the exponent. Note that e(0⁺) = (1−ρ_s)/ρ exceeds the single-generation exponent (1−ρ_s)/ρ_s whenever ρ_s > ρ.

*Proof idea* (Appendix A). Conditional on Z, generations are independent. A generation's failure to miss as a block is a union of "V low" and "one copy's ε low", and its probability φ_r(z) = E_V[min(1, r(1 − h))] is concave in r. So the uniform allocation is the worst case (Jensen), and the product over G generations stays bounded away from 0 iff G·φ_{s/G}(z) → 0. With √ρ z = ζ√(2 ln s), Laplace's principle gives G·φ = s^{b − Λ(ζ,b)+o(1)}, where Λ(ζ,b) = inf_v {v² + ((ζ+βv)₊²/(1−ρ_s) − (1−b))₊}. Then Λ(ζ, b) ≥ b iff ζ ≥ ζ\*(b): minimise the quadratic (ζ+βv)² + (1−ρ_s)v² over |v| ≤ √b. The all-miss probability is then P(Z ≥ z) = s^{−ζ\*²/ρ+o(1)}. ∎

*Interpretation.* For a fixed per-level budget s, spreading the instances over G = s^b distinct generations raises the all-miss exponent from (1−ρ_s)/ρ_s (one generation) to e(b). Copies of a single model can never get below the correlation they share. Many generations with few copies each can reach the cross-generation exponent, but only once b ≥ b\*.


### 4.2 Strict success: the exact price of trusting every generation

We first show that, for strict success, *where* generations sit matters only through overseer–target distances, and shorter is always better. This holds for any copula.

**Proposition 5 (shorter distances never hurt).** Fix a design's oversight structure: for each level j, which generations oversee it and with how many copies. Fix t ≥ 1 and c = 1, any γ, κ and τ, and any joint law of the latents that does not depend on the positions, in which each instance's miss is the event {Y ≥ θ(d)} with θ non-increasing in the distance d. Among placements x₀ = 0 ≤ x₁ ≤ … ≤ x_n = Δ, S_strict is non-increasing in every overseer–target distance x_j − x_i.

*Proof.* On the event that levels 1, …, j−1 are all T, every overseer of j is trusted. So, by induction on j, the strict-success event equals ∩ⱼ Fⱼ, where Fⱼ = {at least t of j's instances have Y < θ(x_j − x_i)}, evaluated at *trusted* thresholds. Each Fⱼ grows when any of its thresholds rises, and a threshold rises when its distance shrinks. ∎

**Corollary 4 (staggering dominates siblings).** Take a sibling-rung design (N, r, r₁, spacing D, K rungs). Place the N siblings of rung k at Elo (k−1)D + aD/N, a = 1, …, N, instead of all at kD. Let each level be overseen by r copies of each of its N immediate predecessors (r₁ copies of level 0 for the first N levels). This is a *graded window* (window-N with r copies and step D/N). Every overseer is then at distance between D/N and D, never more than in the sibling design. Every non-initial level still sees N distinct generations with r copies each, so its all-miss probability is no larger than a sibling level's. Covering the same gap Δ = KD takes N − 1 more levels than the sibling design (the sibling target rung has one level). Its budget is therefore at most B_sib + (N−1)Nr. Each extra level adds at most the sibling all-miss probability M to the failure sum.

Corollary 4 corrects a natural reading of Lemma 3: that the independently trained models a level needs must share a capability level. In the model, what helps is the number of *distinct generations within reach* of each level, not their co-location. Generations at slightly different capability are better overseers for the nearer targets. The design family that results is the graded window: window-k with r copies of each of the k predecessors, which includes panels (k = 1) and the near-linear target-success windows (r = 1).

**Theorem 4 (a universal lower bound).** Assume (A) and τ < 1, with any γ ∈ [0,1], any threshold t ≥ 1 and any correction probability c ≤ 1. Let ρ_c = ρ(1−τ)/(1−ρτ) ∈ (0,1) and ε ≤ 1/40 be fixed. Any design with S_strict ≥ 1 − ε has budget B ≥ Δ^{1/(1−ρ_c) − o(1)}.

*Proof.* Condition on W = w as in Theorem 2. On the event that levels 1, …, j−1 are all T, every instance overseeing j is trusted, and j is T only if at least one of its s_j instances detects. Given W and the history, j's latent variables form a Gaussian vector with pairwise correlations ≥ ρ_c and marginal miss probabilities ≥ q_w(d_j^min) ≥ q_w(0⁺). By marginal monotonicity and Slepian's inequality (Slepian, 1962),

  S_strict(w) ≤ ∏ⱼ (1 − M_{s_j}(q_w(d_j^min), ρ_c)).

The lower-bound argument of Theorem 2 (largest step, then Jensen) applies verbatim. ∎

Theorem 4 is attained by panels when ρ_s = ρ. In general it is not tight: it credits far-away generations with near-zero-distance detection, and it ignores that independent generations are themselves levels that must be kept trustworthy. Theorem 5 accounts for both.

**Theorem 5 (exact strict-success exponent).** Assume (A), τ = 0, c = 1, 0 < ρ ≤ ρ_s < 1, level positions non-decreasing in generation index, and fixed ε ≤ 1/40. Any γ ∈ [0,1], κ and fixed threshold t ≥ 1 are allowed. Let B_strict(Δ, ε) be the minimal budget over all designs with S_strict ≥ 1 − ε. Then

  ln B_strict / ln Δ → E\*(ρ, ρ_s) = 1 + η\*,  η\* = inf over b ≥ 0 of (1 + b)/(e(b) − b),

and the infimum is attained in (0, b\*] (for b\* = 0, η\* = 1/α_c). For τ ∈ (0,1) the same holds with (ρ, ρ_s) replaced by (ρ_c, ρ_sc). Moreover:
- (i) E\* = 1/(1−ρ) if ρ_s = ρ. If ρ_s > ρ, then 1/(1−ρ) < E\* < 1 + ρ/(1−ρ_s) < 1/(1−ρ_s).
- (ii) Designs with a bounded number of generations within any O(log Δ) Elo window have exponent at least 1 + ρ/(1−ρ_s). Same-generation panels have exactly 1/(1−ρ_s).
- (iii) The exponent is attained by graded windows of width k = s^{b+o(1)} with r = s^{1−b+o(1)} copies of each predecessor and step D/k, and also by sibling rungs. For any b at which (1+b)/(e(b)−b) is within o(1) of η\*, the width grows as Δ^{w\*+o(1)} with w\* = b/(e(b)−b), and the copies per predecessor as Δ^{(1−b)/(e(b)−b)+o(1)}.

The lower bound holds for every c ≤ 1. Proposition 6 shows it is far from tight when c < 1.

*Proof sketch* (Appendix A).

*Upper bound.* Take a graded window with step D/k and k = s^b predecessors, each with r = s^{1−b} copies. All overseers are within distance D, so every miss probability is at most q(D). There are about Δk/D levels. Each escapes with probability s^{−e(b)+o(1)}: this is Lemma 3(b) for t = 1, and Lemma 3(d) for fixed t, using monotonicity in the marginals. Strict success needs (Δk/D)·s^{−e(b)} ≤ ε, so s = Δ^{1/(e(b)−b)+o(1)}. The cost is (Δk/D)·s = Δ^{1+(1+b)/(e(b)−b)+o(1)}. The first segment grows the width from 1 to k at lower-order cost. The same count gives the sibling-rung construction.

*Lower bound.* There are four steps.
- *Far overseers are negligible.* Overseers more than R = O(log B) Elo below a level detect with total probability ≤ ¼. By Harris's inequality (all-miss events are increasing in the independent latents), they can be dropped at a factor ¾.
- *Near generations are levels.* The number of generations G_j within R of level j is at most the number of levels in the two length-R blocks ending at j. Every block of [0, Δ] must contain a level, or the next level has only far overseers and escapes with probability ≥ ¾.
- *Few blocks borrow their diversity.* Blocks whose diversity comes from a much larger previous block are at most a constant fraction of all blocks, by a telescoping count on block sizes.
- *Each remaining block pays.* In each remaining block with N_k levels, Lemma 3(a) and Markov's inequality force a cost of at least Δ^{(1+b)/(e(b)−b)−o(1)} for some b ≥ 0, hence at least Δ^{η\*−o(1)}. There are Δ^{1−o(1)} such blocks.

A level that sees fewer than t detections when it needs t is no more likely to be flagged than one that needs a single detection. So the lower bound holds for every t and c.

*Parts (i)–(iii).* e(b) ≤ α_c gives E\* ≥ 1/(1−ρ). E\* < 1 + ρ/(1−ρ_s) because the derivative of (1+b)/(e(b)−b) is −∞ at b = 0⁺ (e has a √b term). Part (ii) follows from Lemma 3(c) and α_G < (1−ρ_s)/ρ. Part (iii) is the upper-bound construction. ∎

*Why many generations, and why nearby.* An escape at level j needs all its overseers to miss. With G distinct generations, the overseers share only the cross-generation factor Z_j plus G independent copy factors V, and pushing all G copy factors high costs G times as much as pushing one. But every generation is itself a level that must be kept trustworthy. Adding generations therefore multiplies both the number of levels to protect and the number of checks per level, and Theorem 5 balances the two. In a window, the generations a level needs are its own predecessors, which also cover the gap in steps of D/k, so the same levels serve as diversity and as nearer, stronger overseers. Proposition 5 says to place them as close as possible. The optimal b is small (0.079 and 0.073 in the examples), so the width grows slowly, as Δ^{0.03} and Δ^{0.11}. It is nonetheless unbounded: every fixed width is worse in the exponent.

**Corollary 1 (collusion does not matter under strict success).** With c = 1 and any t, S_strict is the same for every γ ∈ [0,1] and κ, by (S). Hence B_strict does not depend on γ.

*Examples of E\*.*

| ρ | ρ_s | panels 1/(1−ρ_s) | Theorem 4 bound 1/(1−ρ) | E\* | b_opt | width exponent w\* | copies exponent | fixed width 2 / 4 / 16 |
|---|---|---|---|---|---|---|---|---|
| 0.5 | 0.5 | 2 | 2 | 2 | – | 0 | – | 2 / 2 / 2 |
| 0.25 | 0.5 | 2 | 1.33 | 1.414 | 0.079 | 0.030 | 0.35 | 1.75 / 1.63 / 1.53 |
| 0.5 | 0.75 | 4 | 2 | 2.562 | 0.073 | 0.106 | 1.35 | 3.5 / 3.25 / 3.06 |

(`r5_v3_strict_sibling.json`, `r6_w1_graded_window.json`. The fixed-width column is 1 + 1/α_N. The width exponent is w\* = b/(e(b)−b) and the copies exponent is (1−b)/(e(b)−b), both at b_opt.)

**Proposition 6 (imperfect correction makes strict success exponential).** Assume (A) and any copula, τ, γ, κ and t. If c < 1, every design with S_strict ≥ 1 − ε has at most n_c = ⌊ln(1−ε)/ln c⌋ levels, and budget B ≥ (1−ε)·e^{cΔ/n_c}/C. If c < 1 − ε, no design reaches strict success 1 − ε at any budget.

*Proof.* Every level must be flagged and then corrected. Corrections succeed independently with probability c, so S_strict ≤ c^n, which forces n ≤ n_c. The n ≤ n_c gaps between consecutive levels sum to Δ, so some level j has every overseer at distance ≥ Δ/n_c. Compromised instances detect no more often than trusted ones. By the union bound, j is flagged with probability at most s_j·C·e^{−cΔ/n_c}, and this must be ≥ 1 − ε. ∎

### 4.3 Target success with full collusion (γ = 0)

**Theorem 1 (a linear floor for every γ = 0 design).** Assume (A) and γ = 0. Consider any design (any overseer sets, copies, threshold t ≥ 1, correction probability c ≤ 1 and level positions) with budget B.
- (i) If τ = 0, S_target ≤ exp(C·B − c·Δ). Hence B ≥ (cΔ − ln(1/(1−ε)))/C.
- (ii) If τ ∈ (0,1) and ε < 1 is fixed, there are constants C′, c′ > 0 depending on (C, c, ρ, τ, ε) with B ≥ (c′Δ − ln(2/(1−ε)))/C′.

*Proof of (i).* With γ = 0 a compromised instance never detects. So the target is T only if some instance of a *trusted* level i₁ detects it, and so on recursively. This gives a path 0 = i₀ < i₁ < … < i_m = n in which, on every edge, some instance of i_l detects i_{l+1}. The edge lengths sum to Δ. Latent variables for different targets are independent, so a given path with chosen instances has probability at most ∏ₑ C e^{−c dₑ} = e^{−cΔ}∏ₑ C. With w_{ij} the number of instances of i overseeing j and s_j = Σᵢ w_{ij},

  S_target ≤ e^{−cΔ}·Σ_paths ∏ₑ (C w_e) ≤ e^{−cΔ}·∏_{j=1}^{n} (1 + C s_j) ≤ exp(C·B − cΔ). ∎

Part (ii) conditions on W ≥ −L (Appendix A). The constants are weak: for the Elo game with β = −300 the bound is B ≥ 26 at Δ = 25,600, where windows need 2,420. Theorem 1 needs γ = 0; Proposition 3 shows that no floor growing with Δ exists for γ > 0.

**Theorem 2 (panels).** Assume (A), γ = 0 and ρ_sc ∈ (0,1). Let B_cr(Δ, ε) be the minimal cost of chain-r designs, with per-level panel sizes r_j and arbitrary level positions, that reach S_target ≥ 1 − ε. For every fixed ε ≤ 1/40, ln B_cr(Δ, ε)/ln Δ → 1/(1 − ρ_sc).

*Proof sketch* (Appendix A). Conditional on W = w, chain-r success is ∏ⱼ(1 − M_{r_j}(q_w(d_j), ρ_sc)).
- *Lower bound.* If some step is long, Lemma 1 forces an exponentially large panel. Otherwise Lemma 1 and Jensen's inequality give B ≥ n^{1+1/α−o(1)} with n ≥ Δ^{1−o(1)}.
- *Upper bound.* Use unit steps with r = (n/ε)^{1/α+o(1)}. ∎

With γ = 0 a chain-r compromise is absorbing, so chain-r's target and strict success coincide. Theorem 2 is therefore also the width-1 case of Theorem 5(ii).

**Theorem 3 (windows).** Consider a window-k design with γ = 0, t = 1, c = 1 and r = 1, and condition on W = w. Let q̄_w be the largest conditional miss probability of a trusted overseer over all overseer–target pairs within the window. For n ≥ k and every K ∈ {1, …, k},

  1 − S_target(w) ≤ n·q̄_w^k + P(Bin(k, q̄_w) ≥ k−K+1) + M_K(q̄_w, ρ_c),

and unconditionally 1 − S_target ≤ P(W > w) + [the same bound at w], for every w.

*Proof.* Let F_{j−1} be the history up to level j−1. Given W = w and F_{j−1}, level j's latent variables are fresh. So if j's window contains a trusted overseer, then P(j is C | F_{j−1}) ≤ q̄_w. Define X′ⱼ = 1{j is C and j's window contained a trusted overseer}; then P(X′ⱼ = 1 | F_{j−1}) ≤ q̄_w always.
- *Absorption.* At the first time the window is all-C, the k levels j−k+1, …, j each have X′ = 1. By sequential conditioning this has probability ≤ q̄_w^k, and a union over j gives the first term.
- *Target's overseers.* Off that event, the C-indicators of the target's k overseers equal X′-indicators, whose sum is stochastically dominated by Bin(k, q̄_w).
- *Final check.* If at least K overseers are trusted, they all miss with probability ≤ M_K(q̄_w, ρ_c). ∎

**Corollary 2 (target-success exponents with γ = 0).** Under (A), for every ρ < 1, τ ∈ [0,1) and fixed ε:
- (a) B_win(Δ, ε) = O(Δ·log²(Δ/ε)). With Theorem 1, ln B_win/ln Δ → 1, and ln B_opt/ln Δ → 1 over all γ = 0 designs.
- (b) ln(B_cr/B_win)/ln Δ → (ρ_s − ρτ)/(1 − ρ_s).

*Proof of (a).* Fix w_ε with P(W > w_ε) ≤ ε/2 and D > 0, and let q̃ = q_{w_ε}(D) < 1. Pick K with M_K(q̃, ρ_c) ≤ ε/6. Then pick k ≥ k₀ with the binomial term ≤ ε/6 and k ≥ ln(6n/ε)/ln(1/q̃). Use step D/k and n = ⌈Δk/D⌉. Then k = O(log(Δ/ε)) and the cost is at most nk. ∎

Persistent stealth is a common shift. For fixed ε only W ≤ w_ε matters, so it costs windows an ε-dependent constant, and it lowers the panels' effective copy correlation from ρ_s to ρ_sc.

*The price of linear cost.* Windows reach linear target cost by tolerating escapes and flushing them out later. Under strict success every escape is fatal. A window of single overseers cannot even reach S_strict > 1 − q(0⁺), because level 1 has a single overseer. Section 6.4 counts the generations that target-optimal windows leave compromised.

### 4.4 Collusion: when it matters and when it degenerates

Let γ > 0, τ = 0, and consider a uniform panel ladder: chain-r with step d, so q = q(d) and p = 1 − q are fixed. Copies have correlation ρ_s ∈ (0,1).
- A trusted level's successor escapes with probability μ_r = M_r(q, ρ_s).
- A compromised level's successor is flagged and recovered with probability κ·a_r(γ), where a_r(γ) = 1 − M_r(1 − γp, ρ_s).

The status process is a two-state Markov chain, so from either starting state

  P(level m is C) ≤ π + (1 − π)(1 − μ_r − κa_r)^m,  π = μ_r/(μ_r + κa_r),  (1)

with equality from state C.

**Proposition 3 (target success is degenerate for every γκ > 0).** Fix γ > 0 and κ ∈ (0,1], and let r\*(γ) = min{r : μ_r ≤ λ κ a_r(γ)} with λ = ε/(2−ε). The *late ladder* places m = ⌈ln(2/ε)/(κ a_{r\*})⌉ levels of step d directly below the target, each overseen by r\* copies of its predecessor, and leaves the rest of the gap unchecked. It reaches S_target ≥ 1 − ε for every Δ, at cost m·r\*, which does not depend on Δ. As γ → 0 with κ fixed,

  m·r\* = γ^{−y(ρ_s)+o(1)},  y(ρ) = 1 for ρ ≤ ½,  y(ρ) = 1/(4ρ(1−ρ)) for ρ ≥ ½.

So B_opt^target(Δ) ≤ γ^{−y(ρ_s)+o(1)} uniformly in Δ.

*Proof.* By (1), whatever the state of the level below the ladder, P(target C) ≤ π + (1−π)(1−κa)^m ≤ ε/2 + ε/2. Write δ = γp and r = δ^{−x}. Lemma A1 gives a_r = δ^{e_A(x)+o(1)}, with e_A(x) = 1 − x for x ≤ 1 − ρ_s and e_A(x) = (1 − √((1−ρ_s)x))²/ρ_s beyond. The cost is m·r = δ^{−(x+e_A(x))+o(1)}, and Proposition 4 gives x(γ) → x\*(ρ_s).
- If ρ_s ≤ ½, then x\* = ρ_s ≤ 1 − ρ_s, so x\* + e_A(x\*) = 1.
- If ρ_s ≥ ½, then √((1−ρ_s)x\*) = ½, so x\* + e_A(x\*) = 1/(4(1−ρ_s)) + 1/(4ρ_s).

Larger x does not help: x + e_A(x) is constant (= 1) on the first branch and non-decreasing on the second when ρ_s ≥ ½. ∎

In the balanced game with ρ_s = 0.5 (`r5_v1_late_ladder.json`, Table 6), the late ladder costs 48, 476, 4,556 and 43,587 calls at γ = 10⁻¹, 10⁻², 10⁻³ and 10⁻⁴ (κ = 1). The fitted exponent in 1/γ over γ ∈ [10⁻⁴, 10⁻¹] is 0.99, against y = 1. With κ = 0.5 it costs 2.1–2.5× more. Any κγ > 0 gives a Δ-independent certificate. So "a crowd of slightly honest colluders certifies anything" is not an artefact of κ = 1.

This rules out using the γ > 0 target-success model to describe certification. The model lets an unchecked, compromised gap be cleaned up by a short ladder at the top. That is reasonable only if compromised intermediate generations are harmless, and then the honest objective is strict success, where by Corollary 1 γ plays no role. The certification-relevant regimes are therefore strict success (Theorems 4–5) and target success with γ = 0 (Theorems 1–3). The rest of this subsection compares *every-generation* ladders, the protocols one would run if every generation must at least be checked. It does not describe optimal designs.

**Proposition 4 (collusion horizon for every-generation panel ladders).** In the setting above with κ = 1, let λ = ε/(1−ε) and r\*(γ) = min{r : μ_r ≤ λ·a_r(γ)}.
- (a) A uniform panel ladder with r\*(γ) copies reaches S_target ≥ 1 − ε for every n, so its cost is at most ⌈Δ/d⌉·r\*(γ).
- (b) If n(μ_r + a_r) ≥ ln 2, reaching S_target ≥ 1 − ε requires μ_r ≤ λ₂·a_r with λ₂ = 2ε/(1−2ε).
- (c) As γ → 0, ln r\*(γ)/ln(1/γ) → x(ρ_s), with x(ρ) = ρ for ρ ≤ ½ and x(ρ) = 1/(4(1−ρ)) for ρ ≥ ½.

*Proof.* (a) and (b) follow from (1). For (c), write δ = γp and r = δ^{−x}. Lemma 1 gives μ_r = δ^{αx+o(1)} with α = (1−ρ_s)/ρ_s, and Lemma A1 gives a_r = δ^{e_A(x)+o(1)}. The function f(x) = αx − e_A(x) is continuous and strictly increasing with f(0) = −1, so ln r\*/ln(1/δ) converges to its root.
- If the root is ≤ 1 − ρ_s, then αx = 1 − x, giving x = ρ_s; this is consistent iff ρ_s ≤ ½.
- Otherwise (1−ρ_s)x = (1 − √((1−ρ_s)x))², giving x = 1/(4(1−ρ_s)); this is consistent iff ρ_s ≥ ½. ∎

The exponent comes from two tails of the same common factor. Honest copies all miss when Z is large. Compromised copies first detect when Z is very negative. For ρ_s ≤ ½ recovery is driven by single detections (the union bound is tight); above ½ it is driven by atypical Z on which many copies detect together.

**Corollary 3 (fixed-step ladders).** For fixed γ > 0 and step d, the panel ladder's per-Elo cost is at most γ^{−x(ρ_s)+o(1)} uniformly in Δ. By Lemma 2 it is also at most its γ = 0 value Δ^{ρ_s/(1−ρ_s)+o(1)}. For window ladders *with a fixed step* the cost is at least linear in the number of levels. So among fixed-step every-generation ladders, the panel/window ratio is bounded by γ^{−x(ρ_s)} up to logarithmic factors beyond a horizon of about γ^{−x(ρ_s)α} levels (γ^{−1/2} at ρ_s = ½). The statement does not extend to windows with free level positions, which can use the late-ladder construction.

### 4.5 Aggregation thresholds and false alarms (γ = 0, target success)

**Proposition 1.** Assume (A), γ = 0 and two-factor stealth. Fix t ≥ 1 and flag a level when at least t_j = min(t, s_j) of its s_j instances detect.
- **(a) Panels.** The panel exponent of Theorem 2 is unchanged. P(fewer than t of r detect) ≥ M_r gives the lower bound. For the upper bound, conditional on Z the probability is at most r^{t−1}·g(Z)^{r−t+1}, and the Lemma 1 split with a_r = (α+t)ln r/(r−t+1) gives r^{−α+o(1)}.
- **(b) Windows.** O(Δ log²(Δ/ε)) still holds for a window whose first k levels are each additionally checked by K copies of level 0 (seed cost Kk); proof in Appendix A.
- **(c) False alarms.** If every check on a benign level raises an independent false alarm with probability f, the expected number of falsely flagged levels is Σⱼ P(Bin(s_j, f) ≥ t_j) ≤ Σⱼ C(s_j, t)·f^t. For windows this is O(Δ log^{t+1}(Δ/ε)·f^t). For panels it is n·P(Bin(r, f) ≥ t), which tends to n once r ≫ 1/f.

False flags are not costed in the objective, and correlated false alarms are not covered.

### 4.6 Copula robustness

**Proposition 2.**
- (a) *Windows (τ = 0).* Theorem 3 and Corollary 2(a) use the copula only through M_K(q̃, ρ_c) → 0 as K → ∞ and through the monotonicity of joint misses in the marginals. They therefore hold, with τ = 0, for any one-factor copula without an atom of joint misses. For τ > 0 the proof uses the Gaussian decomposition of the persistent factor (conditioning on W leaves a one-factor model with shifted marginals). Outside the Gaussian family we assume this structure rather than derive it.
- (b) *t copulas.* Let the latents be Gaussian vectors with correlation ρ divided by √(S/ν), S ~ χ²_ν, and let q ≤ ½. Then M_r^{(t)}(q, ρ) = r^{−α+o(1)} with the Gaussian α = (1−ρ)/ρ, so Theorems 2 and 4 hold with the same exponents.
- (c) *Frailty copulas.* If misses are conditionally independent given a Gamma frailty with shape 1/θ_c (a survival Clayton copula), M_r ~ r^{−1/θ_c}, and the panel exponent becomes 1 + θ_c. An atom on "all miss" gives M_r a positive floor.

*Proof of (b).* A miss is {√ρZ + √(1−ρ)e ≥ θ_t√(S/ν)} with θ_t ≥ 0, so M^{(t)} ≤ M_r(½, ρ). On {S ≤ ν}, which has positive probability, the threshold is ≤ θ_t, so M^{(t)} ≥ P(S ≤ ν)·M_r(Φ̄(θ_t), ρ). Both bounds are r^{−α+o(1)} by Lemma 1. ∎

Lemma 3, Theorem 5, Proposition 3's y(ρ) and Proposition 4's x(ρ) all use Gaussian tails, and we have not proved them for other copulas.

### 4.7 A design-independent ceiling

**Theorem 6 (final check).** Consider any design: any graph, copies, γ ∈ [0,1], c ≤ 1, t ≥ 1 and τ. Suppose the final model is examined by K instances, each with trusted miss probability at least q\* and pairwise latent correlations at least ρ. Then S_target ≤ 1 − M_K(q\*, ρ).

*Proof.* The target is T only if some instance detects. Compromised instances miss at least as often as trusted ones. Lowering each miss probability to q\* and each correlation to ρ can only lower the all-miss probability (Slepian's inequality). ∎

For linear games with m_G ≥ 0, the strongest possible overseer sits at the target's own general Elo, so q\* = q(Δ, Δ). When q\* → 1 as Δ grows (Houdini slope above Guard slope), every topology fails.

---


## 5 Experimental Setup

All numbers come from code we wrote and ran on CPU (`code/`, outputs in `results/`, 4-core Intel Xeon @ 2.10 GHz). Unless stated, the game is balanced with m = 1 and β = −300, and the target is success ≥ 0.9 (ε = 0.1).

**Strict success** (`experiments_r6.py`, `experiments_r5.py`):
- **W1 (graded windows).** Minimal cost of window-k designs with r copies of each of the k predecessors, step h = D/k, span D ∈ {25, 50, 75, 100, 150, 200, 300} and k ∈ {1, 2, 3, 4, 6, 8, 12, 16, 24, 32}. The first k levels are overseen by r₁ copies of level 0. Copy counts are searched on a 619-point grid (all integers to 60, then geometric to 10¹¹), and the failure budget is split between the first segment and the rest on a 99-point grid. Settings are (ρ, ρ_s) ∈ {(0.5, 0.5), (0.25, 0.5), (0.5, 0.75)} and Δ = 400·2^k up to 1,638,400.
  - There are n = ⌈Δ/h⌉ levels, and every distance is evaluated at a multiple of h ≥ the actual distance, so the budgets are valid upper bounds.
  - k = 1 is the same-generation panel.
  - **W1b** gives generation-cost break-evens.
- **V3 (sibling rungs).** N siblings per rung, each overseen by r copies of each sibling of the rung below, on a finer 1,500-point copy grid.
- **W3 (copy profiles).** At W1 optima, the copies r_i given to the i-th nearest predecessor are re-optimised continuously (SLSQP on log-interpolated quadrature), at equal or lower all-miss probability.
- **W2 / V4 (Monte Carlo).** All-miss probabilities of generations at different distances (4·10⁶ latent draws each), one complete graded-window design (200,000 runs), and the V4 sibling checks.

**Target success and collusion:** S1–S8 (`experiments_r2.py`), T1–T7 (`experiments_r3.py`), U1–U6 (`experiments_r4.py`), V1, V2 and V5 (`experiments_r5.py`).

**Fitted games.** Engels et al.'s public notebook (`elo/theory-predictions.ipynb`) lists linear Guard and Houdini fits:
- Mafia: (m_G, m_H) = (1.531, 0.834);
- Debate: (1.098, 0.049);
- Backdoor Code: (0.719, 1.952);
- Wargames: (1.167, 0.680).

Our optimiser reproduces the notebook's printed optimal-chain success at Δ = 400 to ≥ 14 significant digits (0.11062359444258, 0.51358447510963, 0.27569140767677, 0.09797700206320). These differ from the headline percentages in their paper's text (13.5%, 51.7%, 10.0%, 9.4%). We use the notebook values because they come from the published fitted parameters.

**Public data.** We use per-item correctness of 395 models from the tinyBenchmarks release of Open LLM Leaderboard v1 (Polo et al., 2024; Beeching et al., 2023): MMLU (14,042 items), ARC-Challenge (1,172), HellaSwag (10,042), Winogrande (1,267) and GSM8K (1,319).
- W4(A) compares same-lineage panels with accuracy-matched panels drawn from distinct lineages, using a lineage × item bootstrap.
- W4(B) tests the nested factor model on panels split over G lineages.
- W5 plugs the measured correlations into the exponents.

---

## 6 Results

### 6.1 Validation

- *Heterogeneous-distance quadrature (W2).* Four all-miss probabilities of G generations at different distances with r copies each agree with direct latent simulation (4·10⁶ draws): |z| ≤ 1.65. For example, distances 37.5/75/112.5/150 Elo with r = 3 at (0.5, 0.75) give 0.01435 ± 0.00006 by simulation and 0.01426 by quadrature. An independent 10⁷-draw rerun of that case gives 0.014244 ± 0.000037 (z = −0.37).
- *A complete graded window (W2).* Sixteen levels, k = 4, step 37.5, r = 3, r₁ = 40. Simulated strict success is 0.7655 ± 0.0009; formula (S) gives 0.7659 (z = −0.40).
- *Sibling quadrature (V4).* Four G × r all-miss probabilities agree with |z| ≤ 1.14, and one complete sibling design agrees with z = 1.19.
- *Lemma 3 exponents (V2).* For b ≥ 0.2, fitted exponents exceed e(b) by 7–15%:
  - (ρ, ρ_s) = (0.25, 0.5): 3.15, 3.33, 3.44 against 2.93, 3.00, 3.00;
  - (0.5, 0.75): 1.00, 1.08, 1.14 against 0.90, 0.96, 1.00.

  At b = 0.1 they are within −6% and +9%. At b = 0 (Lemma 1) they are 1.13 against 1 and 0.41 against 0.33. This is the same slow approach from above as Lemma 1. A 1601 × 801 grid check gives relative error ≤ 7·10⁻⁹.
- *Grid dependence.* In the control (ρ = ρ_s), W1's panel budgets differ from V3's by −1.0% to +3.3%, because the two searches use different copy grids. Ratios below are computed within W1, except the sibling column, which comes from V3's grid; in the control that grid is up to 3.3% cheaper, which favours siblings.
- *Other checks.*
  - The exact window DP matches Monte Carlo on 48 random configurations (max |z| = 2.37).
  - Lemma 1's bounds hold at all points checked.
  - Theorems 3 and 6 hold on 120/120 and 300/300 random configurations.
  - Theorem 1's bound lies below every computed window budget (54/54).
  - The recovery exponent of Lemma A1 matches to within 0.03.

### 6.2 Strict success: graded windows, sibling rungs and panels (Theorem 5)

*Table 1. Minimal budget for strict success ≥ 0.9, τ = 0 (W1, `r6_w1_graded_window.json`; sibling rungs from V3, `r5_v3_strict_sibling.json`). Cells give panel / sibling rung [N] / graded window [k], then the panel/window ratio and, in brackets, the sibling/window ratio. In the control column the optimum is the panel (k = 1, N = 1) at every gap.*

| Δ | ρ = ρ_s = 0.5 | ρ = 0.25, ρ_s = 0.5 | ratios | ρ = 0.5, ρ_s = 0.75 | ratios |
|---|---|---|---|---|---|
| 800 | 55 | 55 / 55 [1] / 55 [1] | 1.00 (1.00) | 774 / 768 [1] / 734 [2] | 1.05 (1.05) |
| 1,600 | 198 | 198 / 198 [1] / 198 [1] | 1.00 (1.00) | 6,327 / 6,243 [1] / 3,544 [2] | 1.79 (1.76) |
| 3,200 | 706 | 706 / 706 [1] / 628 [2] | 1.12 (1.12) | 52,450 / 37,944 [2] / 17,960 [3] | 2.92 (2.11) |
| 6,400 | 2,417 | 2,417 / 2,416 [1] / 1,796 [2] | 1.35 (1.35) | 4.37·10⁵ / 2.19·10⁵ [2] / 8.45·10⁴ [3] | 5.17 (2.59) |
| 25,600 | 29,610 | 29,610 / 23,948 [2] / 14,930 [2] | 1.98 (1.60) | 3.42·10⁷ / 6.52·10⁶ [4] / 1.98·10⁶ [4] | 17.3 (3.30) |
| 102,400 | 3.57·10⁵ | 3.57·10⁵ / 2.13·10⁵ [2] / 1.15·10⁵ [3] | 3.09 (1.85) | 3.09·10⁹ / 1.85·10⁸ [6] / 4.54·10⁷ [6] | 68.0 (4.07) |
| 409,600 | 4.09·10⁶ | 4.09·10⁶ / 1.77·10⁶ [3] / 8.85·10⁵ [4] | 4.62 (2.00) | 3.01·10¹¹ / 4.85·10⁹ [8] / 1.10·10⁹ [8] | 274 (4.42) |
| 1,638,400 | 4.92·10⁷ | 4.92·10⁷ / 1.37·10⁷ [3] / 6.55·10⁶ [4] | 7.50 (2.09) | 2.99·10¹³ / 1.25·10¹¹ [8] / 2.57·10¹⁰ [12] | 1,160 (4.88) |
| slope, 4 largest Δ (panel / sibling / window) | 1.79 | 1.79 / 1.48 / 1.45 | | 3.31 / 2.35 / 2.29 | |
| theory (panel / E\*) | 2 / 2 | 2 / 1.414 | | 4 / 2.562 | |

Fig. `fig_r6_graded_window.png` plots the ratios and the optimal width.

**Findings.**
- *The control behaves as the theorem requires.* With ρ_s = ρ the optimal width is 1 at every gap: with no diversity to gain, nearer is better, and the nearest overseer is the predecessor.
- *Graded windows are the cheapest structure found at every gap where any structure beats the panel.* At ρ_s = 0.75 they beat panels from Δ = 800 Elo and are 1.79× cheaper at Δ = 1,600, inside the range of Engels et al.'s fitted games. Sibling rungs only start to help at 3,200. At ρ_s = 0.5 windows win from 3,200 Elo, and siblings from 12,800.
- *Siblings are dominated, as Corollary 4 predicts.* Graded windows are 1.8–4.9× cheaper than the best sibling rung from Δ = 1,600 at ρ_s = 0.75, and 1.1–2.1× from Δ = 3,200 at ρ_s = 0.5.
- *Width grows and span stays fixed.* The optimal width grows from 1 to 12 (ρ_s = 0.75) and from 1 to 4 (ρ_s = 0.5), while the span stays at D = 200 Elo (interior to the grid). So the step shrinks as Δ grows: more, closer generations rather than a longer reach. Theorem 5 predicts width ∝ Δ^{0.106} and Δ^{0.030}, which is slow, as observed, though the finite-gap growth is faster than these limits.
- *Finite-gap slopes are pre-asymptotic.* The window slopes (2.29, 1.45) are close to the sibling slopes, as the shared exponent requires, and lie on either side of E\* (2.56, 1.41). The panel slope is 3.31 against 4. What the computation shows robustly is the ordering, window < sibling < panel. The panel/window ratio grows by about 2× per doubling of Δ at ρ_s = 0.75 and 1.2–1.3× at ρ_s = 0.5.

**Copy profiles (W3, `r6_w3_profile.json`).** Uniform copies are near-optimal. Giving nearer predecessors more copies lowers per-level instances at equal all-miss probability:
- ρ_s = 0.5: by 2.2%, 3.0% and 3.5% at Δ = 6,400, 102,400 and 1,638,400.
- ρ_s = 0.75: by 3.1%, 4.6%, 7.7% and 11.2% at Δ = 1,600, 6,400, 102,400 and 1,638,400.

The optimiser reported non-convergence at Δ = 102,400, ρ_s = 0.75, with the constraint met to 10⁻⁵ in log probability. The optimal profile falls roughly linearly with distance: at Δ = 1,638,400 the nearest predecessor gets 38,013 copies and the twelfth 4,944.

**Generations as a cost (W1b, `r6_w1b_generation_cost.json`).** Graded windows train more generations than panels. Suppose each generation costs G oversight-call equivalents. The window stays cheaper than the panel for G below:
- ρ_s = 0.75: 557 at Δ = 1,600, 1.3·10⁵ at 25,600 and 3.9·10⁸ at 1,638,400.
- ρ_s = 0.5: 5 at Δ = 3,200, 173 at 25,600 and 2,602 at 1,638,400.

Against sibling rungs, windows train fewer generations at every gap from 3,200 at ρ_s = 0.75 (0.38–0.76× as many). At ρ_s = 0.5 they train 0.67–2.0× as many. So charging for generations never favours siblings over windows at ρ_s = 0.75. At ρ_s = 0.5, with expensive generations, panels remain the cheaper choice over most of the computed range.

### 6.3 Target success with full collusion: exponents at finite gaps

*Table 2. Minimal budget for target success ≥ 0.9, fresh stealth (τ = 0), ρ_s = ρ (`r2_s2_scaling.json`). Cells give panels / windows.*

| Δ (Elo) | ρ = 0 | ρ = 0.25 | ρ = 0.5 | ρ = 0.75 | best chain |
|---|---|---|---|---|---|
| 400 | 6 / 10 | 9 / 14 | 16 / 18 | 90 / 40 | 0.41 |
| 1,600 | 35 / 54 | 60 / 70 | 198 / 102 | 5,632 / 195 | 0.028 |
| 6,400 | 168 / 258 | 420 / 354 | 2,378 / 500 | 411,264 / 939 | 6.6·10⁻⁷ |
| 25,600 | 828 / 1,242 | 2,760 / 1,700 | 28,282 / 2,420 | 33,536,919 / 4,269 | 1.9·10⁻²⁵ |
| slope (4 largest Δ) | 1.17 / 1.12 | 1.37 / 1.14 | 1.79 / 1.13 | 3.16 / 1.11 | |
| theory | 1 / 1 | 1.33 / 1 | 2 / 1 | 4 / 1 | |

*Table 3. Two-factor stealth, ρ = ρ_s = 0.5 (`r3_t1_two_factor.json`). Cells give panels / windows. Window slopes are over Δ = 3,200–25,600; panel slopes are over the four largest gaps up to 409,600.*

| Δ | τ = 0 | τ = 0.3 | τ = 0.6 | τ = 0.9 |
|---|---|---|---|---|
| 400 | 16 / 18 | 16 / 21 | 14 / 27 | 14 / 33 |
| 1,600 | 198 / 102 | 176 / 135 | 144 / 165 | 104 / 201 |
| 6,400 | 2,378 / 500 | 1,927 / 723 | 1,271 / 903 | 697 / 1,101 |
| 25,600 | 28,272 / 2,420 | 20,274 / 3,633 | 10,416 / 4,676 | 4,234 / 5,691 |
| ratio at 25,600 | 11.7 | 5.6 | 2.2 | 0.74 |
| panel slope (to 409,600) | 1.78 | 1.67 | 1.47 | 1.23 |
| theory (1−ρτ)/(1−ρ) | 2 | 1.7 | 1.4 | 1.1 |
| window slope | 1.13 | 1.18 | 1.19 | 1.20 |

Windows stay near-linear for every τ. Persistent stealth raises their cost by 1.5–2.4× at Δ = 25,600, not their slope.

*Table 4. Threshold aggregation and false alarms, τ = 0 (`r3_t2_threshold_fa.json`). The t = 2 windows are seeded with a second level-0 copy on the first k levels (seed cost included). FF is the expected number of falsely flagged benign levels at f = 0.01.*

| Δ | windows t = 1: B (FF) | panels t = 1: B (FF) | windows t = 2: B (FF) | panels t = 2: B (FF) |
|---|---|---|---|---|
| 400 | 18 (0.18) | 16 (0.16) | 65 (0.02) | 32 (0.02) |
| 1,600 | 102 (1.0) | 198 (1.8) | 329 (0.09) | 384 (0.67) |
| 6,400 | 500 (4.9) | 2,378 (18) | 1,476 (0.49) | 4,551 (12.5) |
| 25,600 | 2,420 (24) | 28,272 (146) | 6,597 (2.5) | 53,932 (149) |
| slope | 1.13 | 1.79 | 1.08 | 1.78 |

### 6.4 What target-optimal designs leave behind

*Table 5. Target-optimal designs of Table 3 (τ = 0, ρ = 0.5) evaluated on intermediate generations (U3, U3b; `r4_u3_objective.json`, `r4_u3b_conditional.json`).*

| Δ | window (n, k) | E[# compromised intermediate \| target T] | fraction | window strict success | panel strict success |
|---|---|---|---|---|---|
| 400 | (6, 4) | 0.59 | 11.9% | 0.51 | 0.906 |
| 1,600 | (27, 4) | 2.07 | 8.0% | 0.13 | 0.902 |
| 6,400 | (102, 5) | 7.39 | 7.3% | 1.0·10⁻³ | 0.900 |
| 25,600 | (486, 5) | 27.84 | 5.7% | 5.6·10⁻¹² | 0.900 |

Windows achieve linear target cost by letting a roughly constant fraction of generations escape (5.7–11.9%; an individual level is compromised with marginal probability about 0.2). With γ = 0, a panel ladder's compromise is absorbing, so conditional on target success it has no compromised intermediate generation.

### 6.5 Collusion: late ladders and every-generation ladders

*Table 6. Late ladders (V1, `r5_v1_late_ladder.json`; ρ_s = 0.5). "Undercuts from" gives the first gap in the U2 grid at which the minimal every-generation panel (window) ladder costs more; "–" means not within Δ ≤ 409,600 (panels) or Δ ≤ 25,600 (windows).*

| γ | late ladder, κ = 1 (r, m) | κ = 0.5 | undercuts panel ladders from | undercuts window ladders from |
|---|---|---|---|---|
| 10⁻¹ | 48 (6, 8) | 119 | 1,600 | 1,600 |
| 10⁻² | 476 (14, 34) | 1,080 | 6,400 | 12,800 |
| 10⁻³ | 4,556 (34, 134) | 9,944 | 25,600 | – |
| 10⁻⁴ | 43,587 (87, 501) | 93,594 | 51,200 | – |
| 10⁻⁶ | 4.08·10⁶ (578, 7,065) | 8.63·10⁶ | – | – |

The optimum sits at the smallest step on the grid (d = 0.1); restricting to d ≥ 1 changes the costs by less than 1% (48, 480, 4,572 and 43,674). The cost scales as γ^{−0.99} over γ ∈ [10⁻⁴, 10⁻¹], as Proposition 3 predicts (y = 1 at ρ_s = ½).

*Table 7. Per-level collusion horizon of every-generation panel ladders (U1, `r4_u1_horizon_per_level.json`). r\* is the least panel size with stationary compromise ≤ 0.1 at step 150 Elo; the local exponent is between γ = 10⁻²³ and 10⁻²⁴.*

| ρ_s | r\* at γ = 10⁻² | r\* at γ = 10⁻⁸ | r\* at γ = 10⁻²⁰ | fitted exponent, γ ∈ [10⁻⁴, 10⁻¹] | local exponent at γ ≈ 10⁻²⁴ | theory x(ρ_s) |
|---|---|---|---|---|---|---|
| 0.25 | 8.0 | 202 | 1.1·10⁵ | 0.25 | 0.23 | 0.25 |
| 0.4 | 13 | 1,660 | 4.4·10⁷ | 0.35 | 0.38 | 0.4 |
| 0.5 | 21 | 9,150 | 3.5·10⁹ | 0.43 | 0.47 | 0.5 |
| 0.6 | 40 | 9.3·10⁴ | 1.0·10¹² | 0.54 | 0.60 | 0.625 |
| 0.75 | 271 | 6.6·10⁷ | 1.1·10¹⁹ | 0.87 | 0.95 | 1.0 |

*Table 8. Every-generation ladder budgets with partial collusion, ρ = ρ_s = 0.5, τ = 0 (U2, T6, T7; `r4_u2_horizon_budgets.json`). Cells give panels / windows.*

| Δ | γ = 0 | γ = 10⁻⁶ | γ = 10⁻⁴ | γ = 10⁻³ | γ = 10⁻² | γ = 10⁻¹ |
|---|---|---|---|---|---|---|
| 1,600 | 198 / 102 | 198 / 105 | 198 / 105 | 189 / 105 | 160 / 98 | 84 / 86 |
| 6,400 | 2,378 / 500 | 2,378 / 515 | 2,268 / 515 | 1,794 / 490 | 874 / 438 | 333 / 357 |
| 25,600 | 28,320 / 2,420 | 28,050 / 2,457 | 19,968 / 2,457 | 9,259 / 2,280 | 3,528 / 1,770 | 1,344 / 1,452 |
| ratio at 25,600 | 11.7 | 11.4 | 8.1 | 4.1 | 2.0 | 0.93 |
| panel B at 409,600 | 3,974,752 | 2,487,343 | 395,400 | 149,107 | 56,200 | 21,312 |
| panel slope (Δ = 51,200–409,600) | 1.78 | 1.57 | 1.02 | 1.00 | 1.00 | 1.00 |
| r at 409,600 | 1,114 | 661 | 120 | 49 | 20 | 8 |

Window budgets for γ > 0 come from a 160-point n-grid and can exceed the γ = 0 bisection optimum by up to 3%.

**Reading Tables 7–8 (every-generation ladders only).**
- *Saturation.* For each γ > 0 the panel ladder becomes linear beyond a horizon, and its per-level size stops growing. Over γ ∈ [10⁻⁴, 10⁻¹], the saturated r scales as γ^{−0.39} and the per-Elo budget as γ^{−0.42} (V5, `r5_v5_saturation.json`). Proposition 4's limit is 0.5, and U1's exact per-level exponent over the same range is 0.43.
- *The horizon moves with γ.* Panel budgets first fall ≥ 10% below the γ = 0 curve at Δ ≈ 1,600 (γ = 10⁻²), 6,400 (10⁻³), 12,800 (10⁻⁴) and 204,800 (10⁻⁶). On the doubling grid, the observed factors per 100× in γ are 8× and 16×. At ρ_s = ½ the horizon scales like r\*, so the finite-γ prediction from U1's exponent 0.43 is about 100^{0.43} ≈ 7×. The data agree with this to within the grid's factor-of-2 resolution; they do not resolve the limiting γ^{−1/2}.
- *Ladders are not optimal designs here.* Table 6 shows that at every γ ≥ 10⁻⁴ a late ladder undercuts every every-generation ladder from moderate gaps on.

### 6.6 The Engels et al. fitted curves (target success, γ = 0)

*Table 9. Minimal budget for target success ≥ 0.9 on the fitted games (`r2_s4_fitted.json`; window search k ≤ 8, n ≤ 120, widened to k ≤ 12 in T5 for starred cells). Cells give chain-r / window. "–": no window design found within n ≤ 120, k ≤ 12.*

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

\* improved by the k ≤ 12 search. † optimum at the k = 12 boundary (upper bound on the window optimum).

At ρ = 0.5, windows win from Δ = 400 in Mafia (2.0×; 2.8× at 1,600) and Wargames (1.2×; 4.4× at 1,600, upper bounds). Backdoor Code is Houdini-steeper (1.95 against 0.72). At ρ = 0.5 any design needs 62 checks on the final model at Δ = 600, 1,566 at 800 and 1.8·10⁶ at 1,200 (Theorem 6), and no topology helps. With expensive human checks (A = 16, B = 16), no cross-generation design is affordable (S5).

### 6.7 Generations as a cost (target success, U5)

Charging G oversight-call equivalents per generation (`r4_u5_generation_cost.json`; ρ = 0.5, τ = 0; window search k ≤ 10), the panel/window cost ratio (> 1: windows cheaper) is:

| Δ | G = 0 | G = 10 | G = 100 | G = 1,000 |
|---|---|---|---|---|
| 1,600 | 1.94 | 0.84 | 0.36 | 0.21 |
| 6,400 | 4.76 | 1.90 | 0.61 | 0.29 |
| 25,600 | 11.7 | 4.65 | 1.14 | 0.41 |

At G ≥ 100 the optimal window sits at the k = 10 boundary at Δ = 25,600, so the window entries there are upper bounds.

### 6.8 Public data: correlation structure, lineage and panel diversity

Items play the role of attacks and models the role of overseers, with an error counting as a miss. These data test the dependence structure on QA benchmarks. They say nothing about τ (there is one "attacker" per item) or γ (there is no collusion).

*Table 10. Joint failure of r = 64 models from the 40–60% accuracy-percentile band (200 random panels; `r2_public_data.json`, `r3_public.json`).*
- ρ̂: median pairwise tetrachoric correlation.
- emp: observed P(all 64 fail).
- 1F: one-factor prediction from ρ̂; CI: 95% item-bootstrap interval of emp/1F.
- geo/pow: RSS of a geometric fit of log P(all r fail) on r ∈ [4, 64] divided by that of a power-law fit, on the full data and after removing items failed by ≥ 90% of models.

| benchmark | ρ̂ | emp | emp/1F (CI) | emp/indep | geo/pow (full; filtered) |
|---|---|---|---|---|---|
| MMLU | 0.70 | 0.034 | 0.76 (0.70–0.83) | 4.9·10²² | 260; 11.8 |
| ARC | 0.88 | 0.118 | 0.95 (0.85–1.05) | 1.5·10²⁵ | 175; 4.5 |
| HellaSwag | 0.93 | 0.044 | 0.86 (0.79–0.91) | 4.4·10⁴⁷ | 102; 0.78 |
| Winogrande | 0.74 | 0.015 | 0.96 (0.65–1.36) | 6.0·10³⁸ | 184; 0.94 |
| GSM8K | 0.38 | 0.106 | 1.36 (1.10–1.55) | 9.1·10⁴ | 9.0; 1.7 |

**Finding 1.** Joint failure of 64 models exceeds independence by 5 to 48 orders of magnitude, and a pairs-only one-factor fit predicts it within 1.4×. After removing near-universally failed items, the decay form (power-law against geometric) is ambiguous on HellaSwag and Winogrande.

**Finding 2 (pairs; replication of Kim et al., 2025).** Among 111 models with a name-identified base, matched-accuracy (±0.02) same-base pairs are more correlated than different-base pairs: +0.20 (MMLU), +0.09 (ARC), +0.04 (HellaSwag), +0.18 (Winogrande), +0.35 (GSM8K). The label-permutation test gives p = 0.0005 on all five benchmarks. The one-sided lineage-level sign test gives p < 0.05 on three of five. In the model, this is ρ_s > ρ if fine-tunes of one base stand in for copies. Jha (2026) reports that among trusted monitors skill rather than lineage governs agreement. The settings differ, and our labels are name-based.


*Table 11. Same-lineage against matched distinct-lineage panels (W4(A), `r6_w4_public.json`).* For each lineage L with ≥ s models we draw up to 300 random s-model panels from L. Each member is replaced by the closest-accuracy unused model (|Δacc| ≤ 0.02) whose lineage differs from L and from every named lineage already in the matched panel. Unlabeled ("other") models are each allowed once. Cells give:
- the lineage-level median ratio P(all fail, same lineage)/P(all fail, matched): the median over lineages of each lineage's median;
- its 95% interval from a joint bootstrap over lineages (cluster) and items, in brackets;
- the lineage sign test: lineages with ratio > 1 out of all lineages, one-sided p.

| benchmark | s = 2 | s = 4 | s = 6 | s = 8 |
|---|---|---|---|---|
| MMLU | 1.02 [1.01, 1.11]; 6/7, 0.06 | 1.21 [1.05, 1.27]; 6/7, 0.06 | 1.35 [1.07, 1.70]; 6/7, 0.06 | 1.47 [1.12, 2.15]; 6/6, 0.016 |
| ARC | 1.05 [1.01, 1.08]; 7/7, 0.008 | 1.09 [1.04, 1.17]; 7/7, 0.008 | 1.14 [1.06, 1.22]; 7/7, 0.008 | 1.13 [1.07, 1.27]; 6/6, 0.016 |
| HellaSwag | 1.03 [1.00, 1.08]; 6/7, 0.06 | 1.10 [1.03, 1.15]; 6/7, 0.06 | 1.14 [1.09, 1.29]; 6/6, 0.016 | 1.13 [1.08, 1.33]; 6/6, 0.016 |
| Winogrande | 1.22 [1.08, 1.29]; 7/7, 0.008 | 1.57 [1.18, 1.74]; 7/7, 0.008 | 1.78 [1.27, 2.10]; 7/7, 0.008 | 1.84 [1.28, 2.46]; 6/6, 0.016 |
| GSM8K | 1.00 [0.99, 1.02]; 3/7, 0.77 | 1.05 [0.99, 1.07]; 5/7, 0.23 | 1.07 [1.00, 1.12]; 6/7, 0.06 | 1.09 [1.00, 1.16]; 5/6, 0.11 |

**Finding 3 (lineage diversity lowers joint failure at matched accuracy).** A panel drawn from one lineage fails jointly more often than an accuracy-matched panel spread over distinct lineages. At s ≥ 4, the lineage × item bootstrap interval excludes 1 on MMLU, ARC, HellaSwag and Winogrande, and touches or includes 1 on GSM8K. In log scale, these intervals are 2.5–21× wider than item-only bootstrap intervals, which hold the panels fixed (`r5_v6_public_sibling.json`). With 6–7 lineages the sign test cannot go below p = 0.008. The effect grows with s on MMLU and Winogrande; on ARC and HellaSwag it is flat between s = 6 and 8. Growth with s by itself is not diagnostic of our model, since any model with higher within-lineage correlation predicts it. Table 12 tests something more specific.

*Table 12. Nested factor model against panel joint failure (W4(B)).* 60 random panels of s models, split evenly over G distinct named lineages. Cells give the median of observed P(all fail) divided by:
- the nested two-factor Gaussian prediction from the panel's own accuracies and its mean within- and between-lineage tetrachoric correlations;
- the one-factor prediction from its mean pairwise correlation.

For G = 1, and for G = s (one model per lineage), the two predictions coincide. The last columns give the median within- and between-lineage correlations at s = 8, G = 2.

| benchmark | s = 8, G = 1 | s = 8, G = 2: nested / one-factor | s = 8, G = 4: nested / one-factor | s = 4, G = 2: nested / one-factor | median P(all fail), s = 8, G = 1 / 2 / 4 | ρ̂_within / ρ̂_between |
|---|---|---|---|---|---|---|
| MMLU | 1.03 | 1.02 / 1.08 | 0.98 / 1.03 | 1.02 / 1.06 | 0.134 / 0.112 / 0.075 | 0.73 / 0.56 |
| ARC | 1.05 | 1.09 / 1.13 | 1.09 / 1.11 | 1.04 / 1.06 | 0.211 / 0.181 / 0.169 | 0.86 / 0.77 |
| HellaSwag | 1.08 | 1.11 / 1.14 | 1.12 / 1.13 | 1.04 / 1.05 | 0.104 / 0.083 / 0.073 | 0.93 / 0.90 |
| Winogrande | 1.06 | 1.07 / 1.13 | 1.10 / 1.16 | 1.03 / 1.08 | 0.067 / 0.045 / 0.035 | 0.78 / 0.62 |
| GSM8K | 1.27 | 1.04 / 1.09 | 1.13 / 1.21 | 1.02 / 1.07 | 0.142 / 0.206 / 0.152 | 0.57 / 0.40 |

**Finding 4 (pairs predict panels under the nested structure).** Calibrated only on pairs, the nested model predicts the joint failure of mixed-lineage panels to within 0.98–1.13× (1.27× for single-lineage GSM8K panels). It does at least as well as the one-factor model in every mixed cell, and better by 1–8 percentage points of ratio. The within/between gap ρ̂_w − ρ̂_b is 0.04 (HellaSwag) to 0.17 (MMLU, Winogrande, GSM8K). Raw joint failure falls with G at s = 8 on four benchmarks. Accuracy is not matched across G, and GSM8K is non-monotone. This is the dependence structure of Lemma 3 at small s, on QA items. It is not a test of the asymptotic exponent.

**Plug-in exponents (W5, `r6_w5_plugin.json`; illustrative).** Suppose fine-tunes of one base stood in for copies (ρ_s = ρ̂_w) and different bases for different generations (ρ = ρ̂_b). Then the strict-success exponent would fall from the panel value 1/(1−ρ̂_w) to E\*:
- MMLU: 3.70 → 2.77;
- ARC: 7.31 → 6.18;
- HellaSwag: 15.2 → 14.1;
- Winogrande: 4.63 → 3.43;
- GSM8K: 2.30 → 1.81.

The cross-generation bound 1/(1−ρ̂_b) is 2.26, 4.41, 9.55, 2.60 and 1.66 respectively. The high correlations of the easy, saturated benchmarks give very steep exponents, a reminder that the levels of ρ matter as much as the gap.

**Finding 5.** The median ρ̂ falls with the accuracy gap between models, for example from 0.79 to 0.34 on MMLU between gaps < 0.02 and 0.2–0.5 (`r2_public_data.json`). Our model holds ρ fixed across distances. If the same holds for overseers, generations at different capability within a window are *less* correlated than matched-capability siblings, which would favour graded windows further. We have not modelled this.

### 6.9 Small-budget design study

At B ∈ {16, 32}, on games calibrated to Engels et al.'s headline success rates (`r1_*.json`, `r2_s7_reanalysis.json`):
- On target success, cross-generation designs are at least as good as chain-r in 24/28 settings at ρ = 0 and 23/27 at ρ = 0.5 (B = 32).
- On strict success, chain-r is best in essentially all settings, which is consistent with Theorem 5 at small gaps, where the optimal width is 1 (Table 1).

---


## 7 Measurement Protocol and Falsifiable Predictions

The results make the design choice depend on measurable quantities.
- **ρ̂_s.** The tetrachoric correlation of miss indicators, on a common pool of attacks, between independent resamples of one overseer model (temperature, prompts, seeds of a monitor scaffold).
- **ρ̂_win(i).** The same correlation between the overseer generations a chain would actually use: generation j−1 and generation j−i, for i = 1, …, k, overseeing the same target. This is the decisive quantity. If successive generations are fine-tunes or distillations of one another, ρ̂_win may be close to ρ̂_s, and Theorem 5 then says the window's advantage over the panel shrinks to the exponent gap 1/(1−ρ̂_s) − E\*(ρ̂_win, ρ̂_s). Independently trained siblings are the fallback way to buy diversity. Corollary 4 says to stagger them.
- **τ̂, γ̂, κ̂.** τ̂ from the persistence of one overseer's misses across Houdini generations. γ̂ and κ̂ from an untrusted-monitoring control evaluation (Greenblatt et al., 2024). These matter only for target success.
- **Objective.** Whether intermediate generations will be deployed.

**Predictions** (for a model family with several capability levels on a checkable task):
- **P1 (pairs predict panels).** A nested two-factor model fitted to pairwise miss correlations predicts the joint-miss rate of mixed panels (copies of several generations). Table 12 is a passive version of this test on QA benchmarks.
- **P2 (graded windows).** With ρ̂_s > ρ̂_win, the cheapest design that keeps every generation trustworthy oversees each level with several predecessors, each with many copies. It beats the best panel, and its advantage grows with the gap. At equal counts, staggering independently trained models beats co-locating them.
- **P3 (no gain without cross-generation diversity).** If ρ̂_win ≈ ρ̂_s, the optimal width is 1 at every gap, as in the control column of Table 1.
- **P4 (target success, γ̂ < 0.01).** The panel-minus-window budget slope increases with (ρ̂_s − ρ̂τ̂)/(1 − ρ̂_s).

The protocol needs model access we did not have. It is proposed, not executed.

---

## 8 Discussion

**If intermediate generations matter, oversee with many generations, not many copies.** Theorem 5 and Table 1 change the strict-success design question. Panels are suboptimal whenever copies are more alike than nearby generations. The cheapest structure is not more independent models at each capability level, but the generations the chain already produces, each overseeing the next few levels with many copies. The window widens slowly as the gap grows. The same structure, with a logarithmic width and single copies, is optimal when only the final model must be trustworthy and escapes can be flushed out. Strict success needs copies and a growing width, because it cannot tolerate escapes.

The mechanism is not specific to our Elo game. Proposition 5 holds for any copula. Generations help because an all-miss event needs every independent factor to cooperate, which is the multi-generation counterpart of "diverse monitors beat repeated ones" (Koran et al., 2026). It qualifies in the same way: diversity helps only if it really lowers correlation (Jha, 2026). In a bootstrapping chain the relevant diversity is between consecutive generations, which nobody has measured on an adversarial oversight task.

**The regime.** The advantage of graded windows begins at gaps of 800–3,200 Elo in our settings. That is inside or just beyond Engels et al.'s fitted range, and much earlier than for sibling rungs. Budgets there are 10³–10⁴ calls. The large ratios (17× to 1,160×) occur at gaps and budgets far beyond any foreseeable deployment and are asymptotic illustrations.

**Collusion is a question about the objective.** If compromised intermediate generations are harmful, the objective is strict success and γ is irrelevant (Corollary 1). If they are harmless, any γκ > 0 makes the final model certifiable at a cost independent of Δ (Proposition 3). The case in which collusion shapes the Δ-scaling, every-generation ladders under target success (Proposition 4), is a protocol comparison rather than a statement about optimal oversight.

**Correction must be reliable.** If a flagged generation is repaired only with probability c < 1, keeping every generation trustworthy across a large gap is exponentially expensive or impossible (Proposition 6). Strict-success guarantees for long chains are only as good as the repair step.

**When panels are the right choice.**
- Errors are nearly independent, or nearby generations fail like copies (ρ_win ≈ ρ_s).
- Gaps are small: Δ ≤ 400–1,600 in our settings.
- τ is close to 1.
- Training a generation costs more than the break-evens of §6.2 (ρ_s = 0.5) or §6.7.
- Human checks are expensive.

---

## 9 Limitations

* **Model, not experiment.** Every oversight result concerns our model. The public data test the dependence structure only, on QA benchmarks where errors are not adversarial evasions. Lineage labels are name-based, and fine-tunes of one base are a proxy for copies, not copies. We measured neither τ, γ, ρ_s for resampled copies, nor the correlation between consecutive generations of a real chain, which is the decisive quantity.
* **Generations as independent factors.** The model gives every pair of distinct generations the same correlation ρ, and independent stealth factors to different target levels. Real chains in which generation j+1 is trained from generation j may share a lineage factor across the window. That raises the effective ρ_win and shrinks the gain (P3). Our public data suggest the opposite effect for capability spread (Finding 5), but we have not modelled either.
* **Gaussian copula.** Lemma 3, Theorem 5 and Propositions 3–4 use Gaussian tails. Proposition 5 and window near-optimality for target success (Proposition 2a, τ = 0) are copula-robust. We have not extended Lemma 3 to other copulas.
* **Asymptotics.** The exponents of Theorems 2, 4 and 5 and Propositions 3–4 are limits with slowly vanishing o(1) terms. Finite-gap slopes deviate from them in both directions (Tables 1, 2 and 7), and Lemma 3's fitted exponents exceed e(b) by up to 15%. The optimal width at the largest computed gap (12) is not yet in the asymptotic regime. Theorem 1's constant is weak.
* **Proof detail.** Theorem 5's proof is a careful sketch (Appendix A). The uniformity of the o(1) terms in Lemma 3 is asserted from joint continuity rather than written out. The theorem needs c = 1 for the upper bound.
* **Restricted searches.** Budgets are minimised over restricted families on grids, with up to 3.3% grid dependence. Graded windows use a simple first segment (copies of level 0 only) rather than the ramp of the proof, so their budgets are upper bounds. Mixed designs beyond those dominated by Corollary 4 were not searched.
* **Fits without plateaus.** We use the notebook's linear fits, which reproduce the notebook's numbers, not the paper's headline percentages.
* **False alarms** are independent and uncosted (Proposition 1c).

---

## 10 Conclusion

If every generation of a bootstrapped oversight chain must be trustworthy, the minimal budget grows as Δ^{E\*(ρ, ρ_s)}, and we give E\* exactly. It lies strictly between the correlation exponents of copies and of independent models, and it does not depend on how much an escaped model colludes. It is attained by overseeing each level with its recent predecessors, each with many copies, in a window that slowly widens. Overseers should sit as close below their targets as possible. In the model, this makes the graded window cheaper than both panels and co-located siblings, and it is the same structure that is optimal when only the final model must be trustworthy. Whether the gain is real depends on one measurable quantity: how much more alike copies of a model are than the consecutive generations of the chain. Until that is measured on an adversarial oversight task, cost forecasts for NSO, ours included, are conditional on it.

---

## Reproducibility

Code is in `code/`:
- `nso.py` and `scaling.py`: the model, DPs, simulators, joint misses and budget searches.
- `experiments.py`, `experiments_r1.py`, `analyze_r1.py`, `experiments_r2.py`, `experiments_r3.py` and `experiments_r4.py`: the experiments S1–S8, T1–T7 and U1–U6.
- `experiments_r5.py`: V1–V6 and V3b.
- `experiments_r6.py`: W1, W1b, W2, W3, W4 and W5.
- `public_data.py`, `public_data_r3.py`, `public_data_v6.py` and `public_data_r6.py`.

Seeds are fixed. Wall times for W1 on a shared 4-core machine are 855, 833 and 588 s per setting (2,276 s in total). The other new runs take less than 10 minutes each (W4 493 s). The data file is extracted from the public tinyBenchmarks `lb.pickle`; `code/README.md` gives the URL, a restricted unpickler and the file hash. Every number in Sections 4–6 and in both abstracts comes from these scripts' outputs in `results/`. The exponent formulas (E\*, b_opt, the width and copies exponents, and the fixed-width exponents) are evaluated by the same scripts and stored in `r5_v3_strict_sibling.json`, `r6_w1_graded_window.json` and `r6_w5_plugin.json`. Engels et al.'s fit parameters and notebook values come from their public repository.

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

Harris, T. E. (1960). A lower bound for the critical probability in a certain percolation process. *Proceedings of the Cambridge Philosophical Society*, 56(1), 13–20.

Irving, G., Christiano, P., & Amodei, D. (2018). AI safety via debate. arXiv:1805.00899.

Jha, A. (2026). Decorrelation is not complementarity: Skill, not lineage, governs trusted-monitor ensembles. arXiv:2608.16190.

Kenton, Z., Siegel, N. Y., Kramár, J., Brown-Cohen, J., Albanie, S., Bulian, J., Agarwal, R., Lindner, D., Tang, Y., Goodman, N. D., & Shah, R. (2024). On scalable oversight with weak LLMs judging strong LLMs. In *Advances in Neural Information Processing Systems 37 (NeurIPS)*. arXiv:2407.04622.

Khan, A., Hughes, J., Valentine, D., Ruis, L., Sachan, K., Radhakrishnan, A., Grefenstette, E., Bowman, S. R., Rocktäschel, T., & Perez, E. (2024). Debating with more persuasive LLMs leads to more truthful answers. In *Proceedings of the 41st International Conference on Machine Learning (ICML)*. arXiv:2402.06782.

Kim, E., Garg, A., Peng, K., & Garg, N. (2025). Correlated errors in large language models. In *Proceedings of the 42nd International Conference on Machine Learning (ICML)*, PMLR 267, 30038–30066. arXiv:2506.07962.

Koran, E., Yun, Y., Tetef, S., Arnav, B., & Bernabeu-Pérez, P. (2026). Ensemble monitoring for AI control: Diverse signals outweigh more compute. In *Proceedings of the 43rd International Conference on Machine Learning (ICML)*. arXiv:2605.15377.

Ladha, K. K. (1992). The Condorcet jury theorem, free speech, and correlated votes. *American Journal of Political Science*, 36(3), 617–634.

Leike, J., Krueger, D., Everitt, T., Martic, M., Maini, V., & Legg, S. (2018). Scalable agent alignment via reward modeling: A research direction. arXiv:1811.07871.

Overman, W., & Bayati, M. (2026). Calibrating conservatism for scalable oversight. In *Proceedings of the 43rd International Conference on Machine Learning (ICML)*, PMLR 306, 95349–95379. arXiv:2605.28807.

Polo, F. M., Weber, L., Choshen, L., Sun, Y., Xu, G., & Yurochkin, M. (2024). tinyBenchmarks: Evaluating LLMs with fewer examples. In *Proceedings of the 41st International Conference on Machine Learning (ICML)*. arXiv:2402.14992.

Slepian, D. (1962). The one-sided barrier problem for Gaussian noise. *Bell System Technical Journal*, 41, 463–501.

Zanolini, L. (2026). Correlated failures of AI approval monitors. arXiv:2610.29178.

---


## Appendix A: Proofs

**Uniform tail of the conditional curves.** Let p(d) = Φ(θ(d)) ≤ Ce^{−cd}, with θ(d) < 0 for d large, and fix L ≥ 0. Write a = √(ρτ) and b = √(1−ρτ) ≤ 1. For w ≥ −L, p_w(d) = Φ((θ(d) − aw)/b) ≤ Φ((θ(d) + aL)/b). When θ(d) + aL < 0, dividing by b ≤ 1 makes the argument more negative, so p_w(d) ≤ Φ(θ(d) + aL).

From Φ(x) ≥ φ(x)|x|/(1+x²) for x < 0, θ(d)² ≥ cd − ln C once |θ| ≥ 3. Once |θ(d)| ≥ max(3, 2aL), θ + aL ≤ θ/2 < 0, hence p_w(d) ≤ e^{−θ²/8} ≤ C^{1/8}e^{−cd/8}. So p_w(d) ≤ C′e^{−c′d} for all d, with c′ = c/8. The same argument applies to q_w for w ≤ w_ε.

**Theorem 1 (ii).** Choose L with P(W < −L) ≤ (1−ε)/2; then sup_{w ≥ −L} S(w) ≥ (1−ε)/2. Given W = w, latents of different targets are independent, so part (i) applies with (C′, c′). ∎

**Theorem 2.** Let ε′ = 2ε ≤ 1/20. From 1 − S(−L) ≤ ε′, Σⱼ M_{r_j}(q_{−L}(d_j), ρ_sc) ≤ 2ε′. Write ρ for ρ_sc and θ₀ = Φ̄⁻¹(q_{−L}(0⁺)). Since each q(d_j) ≥ q(0⁺) and M_r is monotone in q, Lemma 1 gives M_r ≥ ¼·Φ̄(u_r) with u_r = (θ₀ + √(1−ρ)s_r)/√ρ.
- *Largest step.* Let d\* = maxⱼ dⱼ ≥ Δ/n, with panel size r\*. Then ln r\* ≥ θ_{−L}(d\*)²/(2(1−ρ)) ≥ (c′d\* − ln C′)/(2(1−ρ)).
- *Many levels.* Fix δ ∈ (0,1). If n ≤ Δ^{1−δ}, then B ≥ r\* ≥ exp(c″Δ^δ). Otherwise fix δ′ > 0 and r₀ with ¼Φ̄(u_r) ≥ r^{−α−δ′} for r ≥ r₀. At most N₀ = O(1) levels have r_j < r₀. For the other n′ levels, Σ r_j^{−α−δ′} ≤ 2ε′, so by Jensen B ≥ n′^{1+1/(α+δ′)}(2ε′)^{−1/(α+δ′)} ≥ Δ^{(1−δ)(1+1/(α+δ′))−o(1)}.
- *Upper bound.* S ≥ P(W ≤ w_ε)·S(w_ε) ≥ (1−ε/2)². ∎

**Lemma 3.** Write ℓ = ln s, β = √(ρ_s−ρ), σ = √(1−ρ_s), and let h(z, v) = Φ̄((θ − √ρ z − βv)/σ) be the conditional miss probability of one copy.

*Generation block.* Conditional on Z = z, generation g's r_g copies all miss with probability ψ_g(z) = E_V[h_g(z,V)^{r_g}]. This lies in

  [1 − φ_{r_g}(z), 1 − (1−e⁻¹)φ_{r_g}(z)],  φ_r(z) = E_V[min(1, r(1 − h(z,V)))],

because 1 − y^r ≤ min(1, r(1−y)) and 1 − y^r ≥ 1 − e^{−r(1−y)} ≥ (1−e⁻¹)min(1, r(1−y)). The function r ↦ φ_r(z) is a mean of minima of linear functions, hence concave. It is non-increasing in z, and a higher threshold θ_g ≤ θ only increases h.

*Laplace exponent.* Put √ρ z = ζ√(2ℓ), V = v√(2ℓ) and r = s^{1−b}. Gaussian tail asymptotics, locally uniform in (ζ, v, b), give r(1 − h) = s^{(1−b) − (ζ+βv)₊²/σ² + o(1)} when ζ + βv > 0, and 1 − h ≥ ½ when ζ + βv ≤ 0. The density of V gives s^{−v²}. Laplace's principle on compacts (tails beyond |v| ≤ v_max contribute s^{−v_max²}) therefore gives

  φ_r(z) = s^{−Λ(ζ,b)+o(1)},  Λ(ζ,b) = inf_v {v² + ((ζ+βv)₊²/σ² − (1−b))₊}.

*Threshold.* We claim Λ(ζ,b) ≥ b iff ζ ≥ ζ\*(b).
- For |v| ≥ √b the bracket is ≥ b automatically.
- For |v| < √b we need (ζ+βv)₊²/σ² ≥ 1 − v², i.e. Q(v) = (ζ+βv)² + σ²v² ≥ σ² with ζ + βv ≥ 0.
- Q is a convex quadratic, minimised at v₀ = −ζβ/(1−ρ) with Q(v₀) = ζ²σ²/(1−ρ).
- If |v₀| ≤ √b, the condition is ζ² ≥ 1 − ρ.
- Otherwise the minimum over [−√b, √b] is at v = −√b, and the condition is ζ ≥ β√b + σ√(1−b).

The two cases meet at b = b\* = β²/(1−ρ). By Cauchy–Schwarz, β√b + σ√(1−b) ≤ √(1−ρ), with equality at b\*. This gives ζ\*. Λ is continuous and non-decreasing in ζ, and strictly increasing where it is below b.

*(a) Lower bound.* Fix ζ > ζ\*(b) and z₀ = ζ√(2ℓ)/√ρ. Then Λ(ζ, b) ≥ b + η for some η > 0. By concavity and monotonicity, on {Z ≥ z₀}, Σ_g φ_{r_g}(Z) ≤ G·φ_{s/G}(z₀) = s^{b−Λ+o(1)} ≤ s^{−η/2}. Hence ∏_g ψ_g ≥ 1 − Σ_g φ_{r_g} ≥ ½ for large s. So M ≥ ½P(Z ≥ z₀) = s^{−ζ²/ρ+o(1)}. Let ζ ↓ ζ\*(b). The o(1) terms are uniform in b ∈ [0,1] because Λ and the tail estimates are jointly continuous on compacts.

*(b) Upper bound.* Fix ζ < ζ\*(b) and z₁ = ζ√(2ℓ)/√ρ. For Z ≤ z₁, ψ(Z)^G ≤ exp(−(1−e⁻¹)G φ_r(z₁)) = exp(−s^{b−Λ(ζ,b)−o(1)}), which is super-polynomially small because Λ < b. So M ≤ P(Z > z₁) + exp(−s^{η}) = s^{−ζ²/ρ+o(1)}. Let ζ ↑ ζ\*(b).

*(c) Bounded G.* Lower bound: on the event that Z and all G factors V_g exceed the levels z, v with √ρ z + βv = σ(1+η) (in units of √(2 ln s)), every one of the at most s copies misses except with probability s^{−η′}, whatever the allocation; the event has probability s^{−(z²+Gv²)+o(1)}, and minimising z² + Gv² gives σ²/(ρ + β²/G) = α_G as η → 0. Upper bound for the uniform allocation: the same optimisation is the Laplace exponent of E_Z[ψ(Z)^G] with bounded G. ∎

*(d) Thresholds.* Fix ζ < ζ\*(b) and z₁ as in (b). Given Z = z, generations are independent. Generation g contains at least one detecting copy with probability 1 − ψ_g(z) ≥ (1−e⁻¹)φ_r(z) =: p(z), using marginals ≤ q and monotonicity. Fewer than t detections implies that fewer than t generations detect, so

  P(fewer than t | z) ≤ P(Bin(G, p(z)) ≤ t−1) ≤ t·G^{t−1}·exp(−p(z)(G−t+1)).

For z ≤ z₁, G·p(z) ≥ s^{b−Λ(ζ,b)−o(1)} ≥ s^{η} with η > 0, so the bound is super-polynomially small. Hence P(fewer than t) ≤ P(Z > z₁) + o(s^{−K}) for every K, which gives s^{−ζ²/ρ+o(1)}. Let ζ ↑ ζ\*(b).

*Properties of e.* On [0, b\*], ρ·e(b) = σ²(1−b) + β²b + 2σβ√(b(1−b)). The first two terms are linear and √(b(1−b)) is concave, so e is concave there. ζ\* is maximised at b\* (Cauchy–Schwarz), so e is non-decreasing on [0, b\*], and its derivative at b\* is zero. On [b\*, 1] it is constant. Hence e is concave and non-decreasing on (0, 1]. We extend it by e(b) = α_c for b ≥ 1. The derivative of √(b(1−b)) is +∞ at 0⁺, so e′(0⁺) = +∞.

**Proposition 5 and Corollary 4.** Proofs are in §4.2. In Corollary 4, level j of the graded window sits at jD/N for j = 1, …, KN. The level at KD = Δ is the target, and sibling a of rung k corresponds to j = (k−1)N + a. Every level beyond the first N is overseen by its N predecessors at distances D/N, …, D. The first N levels are at distance ≤ D from level 0, their only overseer. The window has KN levels against the sibling design's N(K−1)+1.

**Proposition 6.** The proof is in §4.2. We write c for the correction probability and λ for the decay constant of (A), which elsewhere is also written c.

**Theorem 5.** Write α_c = (1−ρ)/ρ and assume τ = 0. For τ > 0, condition on W exactly as in Theorems 2 and 4, which replaces (ρ, ρ_s) by (ρ_c, ρ_sc) and q by q_w for w in a bounded set.

*Reduction.* As in Theorem 4, S_strict ≤ ∏ⱼ(1 − M_j), where M_j is the probability that all instances overseeing j miss when all are trusted. This holds for any t ≥ 1, c ≤ 1, γ and κ, and with equality for t = c = 1 (formula (S)). It needs Σⱼ M_j ≤ −ln(1−ε) ≤ 2ε.

*Lower bound.* Suppose B ≤ Δ^{E\*}; otherwise there is nothing to prove. Fix δ > 0.

1. *Far overseers.* Let R = (1/c)ln(4CB). An instance at distance d > R detects with probability ≤ Ce^{−cd} ≤ 1/(4B). All-miss events are increasing functions of the independent latents (Z_j, V_{ij}, ε_{ijℓ}), so by Harris's inequality, M_j ≥ M_j^{near}·∏_{far}(1 − p) ≥ ¾M_j^{near}. Here M_j^{near} is the all-miss probability of the instances within distance R.
2. *Coverage.* If some level j had no level within R below it, M_j ≥ ¾ > 2ε. Partition [0, Δ] into m = ⌊Δ/R⌋ = Δ^{1−o(1)} blocks of length R. Each block contains a level, and block k contains N_k ≥ 1 levels. A level in block k has at most G_j ≤ N_k + N_{k−1} near generations.
3. *Good blocks.* Call block k *good* if N_{k−1} ≤ Δ^δN_k; then G_j ≤ 2Δ^δN_k there. Let #a be the number of blocks with N_k > N_{k−1}, and #c the number of bad blocks (N_{k−1} > Δ^δN_k). Telescoping ln N_k over k, Σ_{bad} ln(N_{k−1}/N_k) ≤ Σ_{a} ln(N_k/N_{k−1}) + ln N_1 ≤ (#a + 1)ln B. So #c·δ ln Δ ≤ (#a+1)E\* ln Δ. Since every block with N_k > N_{k−1} is good, the number of good blocks is m′ ≥ (m − E\*/δ)·δ/(δ + E\*) = Δ^{1−o(1)}.
4. *Cost of a good block.* Let φ_k = Σ_{j∈k} M_j. Then Σ_k φ_k ≤ 2ε, so at least m′/2 good blocks have φ_k ≤ 8ε/m′. In such a block, at least half the levels have M_j ≤ 16ε/(m′N_k). For such a level write s_j = Δ^σ and N_k = Δ^g. Lemma 3(a), applied with the uniform lower bound q₀ on near marginals (positions are non-decreasing in generation index, so every overseer–target distance is ≥ 0 and every marginal is ≥ q(0⁺) = q₀), step 1, and the monotonicity of e (G_j ≤ 2Δ^δN_k), give

  σ·e((g + δ)/σ) ≥ 1 + g − o(1).

  Since e ≤ α_c, σ ≥ 1/α_c, so δ/σ ≤ α_cδ. With b = g/σ, this gives σ(e(b + α_cδ) − b) ≥ 1 − o(1). The block's cost is at least ½N_k s_j = ½Δ^{σ(1+b)} ≥ Δ^{η\*_δ − o(1)}, where η\*_δ = inf_b (1+b)/(e(b+α_cδ) − b).
5. *Total.* B ≥ (m′/2)·Δ^{η\*_δ−o(1)} = Δ^{1+η\*_δ−o(1)}. Since e is continuous, η\*_δ → η\* as δ → 0. Here b = g/σ may exceed 1 (a block may hold more levels than one level has overseers), so the infimum is over b ≥ 0, with e extended as above. It equals the infimum over (0, b\*], because (1+b)/(e(b)−b) increases for b ≥ b\* and its value at 0 is approached from below.

*Upper bound.* Fix b ∈ (0, b\*] with e(b) > b, a spacing D and q = q(D).
- *Main rungs.* K = ⌈Δ/D⌉ rungs of N = ⌈s^b⌉ siblings, each overseen by r = ⌈s^{1−b}⌉ copies of each sibling of the rung below. By Lemma 3(b), KN·M ≤ KN·s^{−e(b)+o(1)} ≤ ε/4 once s = Δ^{1/(e(b)−b)+o(1)}. The cost is KN·Nr = Δ^{1+(1+b)/(e(b)−b)+o(1)}.
- *Ramp.* k₀ = ⌈log₂N⌉ rungs inside the first D Elo, at spacing D/k₀. Rung k has 2^{k−1} levels, each overseen by all 2^{k−1} earlier levels (level 0 included) with r_k copies each, and rung k gets failure budget ε/(4k₀).
  - For G_k = 2^{k−1} ≥ G₀, take s_k = G_k^{1/b} instances per level. Lemma 3(b) gives M ≤ G_k^{−e(b)/b+o(1)} ≤ ε/(4k₀G_k), because e(b)/b > 1.
  - For G_k < G₀, take r_k = O(polylog N) using the copies of one generation and Lemma 1.

  The ramp costs Σ_k G_k s_k ≤ 2N^{1+1/b+o(1)} = s^{1+b+o(1)}, which is o(Δ s^{1+b}). All ramp distances are ≤ D.
- *Failure.* The total failure is ≤ ε/4 + ε/4. Optimising b gives Δ^{E\*+o(1)}.
- *Graded windows.* Apply Corollary 4 to this construction. Each main level of the staggered design has the same N generations with r copies each at distances ≤ D. It escapes with probability ≤ s^{−e(b)+o(1)}, and the N−1 added levels add o(ε) failure and o(B) cost. The ramp's levels are staggered the same way, which shortens distances and so only helps (Proposition 5).
- *Thresholds.* For fixed t > 1, replace Lemma 3(b) by Lemma 3(d) in the main rungs. In the ramp, use Proposition 1(a) for bounded G and Lemma 3(d) for G ≥ G₀. The exponent is unchanged.

*Part (i).* If ρ_s = ρ, then b\* = 0 and e ≡ α_c, so E\* = 1 + 1/α_c = 1/(1−ρ). If ρ_s > ρ, e(b) ≤ α_c gives (1+b)/(e(b)−b) ≥ (1+b)/(α_c−b) > 1/α_c for b > 0, and the infimum is attained in (0, b\*], so E\* > 1/(1−ρ). The b → 0⁺ value is 1 + ρ/(1−ρ_s), and the derivative there is −∞, so E\* is strictly smaller. Finally, ρ/(1−ρ_s) < ρ_s/(1−ρ_s).

*Part (ii).* If at most G₀ generations lie within any O(log Δ) window, step 4 uses Lemma 3(c): M ≥ s^{−α_{G₀}−o(1)}, which gives exponent 1 + 1/α_{G₀} > 1 + ρ/(1−ρ_s). Panels are G₀ = 1 (Theorem 2 with γ = 0, where strict and target success coincide). ∎

**Lemma A1 (recovery exponent).** Let ρ ∈ (0,1), δ → 0, ℓ = ln(1/δ) and r = δ^{−x} with x ≥ 0 fixed. Let a_r = E[1 − (1 − h(Z))^r], h(z) = Φ((θ_δ − √ρ z)/√(1−ρ)) and θ_δ = Φ⁻¹(δ). Then ln a_r/ln δ → e_A(x) = inf_{v≥0} {v² + ((1 − √ρ v)₊²/(1−ρ) − x)₊}. This equals 1 − x for x ≤ 1−ρ, (1 − √((1−ρ)x))²/ρ for 1−ρ ≤ x ≤ 1/(1−ρ), and 0 beyond.

*Proof.* a_r is within a factor e/(e−1) of E[min(1, r h(Z))]. Write Z = −v√(2ℓ). Gaussian tail asymptotics give h = δ^{(1−√ρv)₊²/(1−ρ)+o(1)}, and Laplace's principle gives the infimum. Values Z ≥ 0 contribute at most δ^{1−x}. For the minimisation:
- g(v) = v² + (1−√ρv)²/(1−ρ) − x is convex with minimum 1 − x at v = √ρ.
- The positive part vanishes for v ≥ v_b = (1 − √((1−ρ)x))/√ρ.
- The three cases follow from the position of v_b relative to √ρ and 0. ∎

**Proposition 1(b).** The design is window-k with r = 1, plus K copies of level 0 on each of the first k levels. Call a level *guarded* if j ≤ k or its window contains at least K trusted generations. Use steps D/k, so every trusted marginal miss probability is ≤ q̃ = q_{w_ε}(D).
- *Escape bound.* A guarded level escapes with conditional probability at most η = max(η_K(ρ_c), η_K(ρ_sc)). Here η_K(ρ′) = E[P(Bin(K, 1−g(Z)) < t)] → 0 as K → ∞. Restrict to K exactly equicorrelated instances and raise marginals to q̃, using monotonicity.
- *First unguarded level.* Its window contains ≥ k − K + 1 compromised guarded levels. By sequential conditioning and a union over n windows and C(k, K−1) subsets, this has probability ≤ n·C(k, K−1)·η^{k−K+1} ≤ ε/4 for k = O(log(n/ε)).
- *Target.* The target is guarded and escapes with probability ≤ η ≤ ε/4. With P(W > w_ε) ≤ ε/2 this gives the claim. The cost is nk + Kk = O(Δ log²(Δ/ε)). ∎

## Appendix B: Additional propagation results

**Proposition A1 (chain reduction).** For the chain with γ = 0, S_target = S_strict = ∏ⱼ p_{j−1,j}. With γ = 1, S_target = p_{n−1,n}.

**Proposition A2 (partial collusion).** For a stationary chain (r = 1) with miss probability q and collusion γ > 0, the stationary compromise probability is q/(q + γ(1−q)); this is equation (1) with r = 1 and κ = 1.

**Theorem A1 (propagation hazard, stationary window, γ = 0).** Let q₁ ≤ … ≤ q_k be the distance-m miss probabilities, and let h = 1 − λ be the quasi-stationary hazard of the all-C window. Let πᵢ(ρ) be the probability that trusted overseers at distances i+1, …, k all miss, and R_k(ρ) = ∏_{i<k} πᵢ(ρ). Then:
- (i) h = q_k·ν(TC^{k−1});
- (ii) (1 − k a λ^{−(k−2)})·R_k(ρ) ≤ h ≤ λ^{−(k−1)}∏ₘ qₘ, with a = O(q₁);
- (iii) for k = 2, R₂(1 − (1+λ⁻¹)π₀/D₂) ≤ h ≤ R₂/D₂.

The chain has h = q₁.

**Conjecture A1.** For k ≥ 3, h = R_k(ρ)(1 + O(q₁)). In 60-digit arithmetic at ρ = 0, h/R₃ = 1.119, 1.010 and 1.0020 at q-scale 0.1, 0.01 and 0.002. The bounds of Theorem A1 hold on 259/259 random configurations.
