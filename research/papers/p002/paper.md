# Early Stopping Halves the Reach of Pass@k Extrapolation: Sharp Limits for Forecasting Test-Time Compute

**Target venue:** NeurIPS 2027 (main track; theory + evaluation methodology)

**Code and data:** `code/` (run instructions in `README.md`). Every number below that is not attributed to a cited source was produced by that code and is stored under `results/`. Real data are public: per-problem counts from the Large Language Monkeys release [Brown et al., 2024] and attempt-level Best-of-N jailbreaking logs [Hughes et al., 2024], both taken from the public code release of Schaeffer et al. [2025]; provenance is in Section 6.

**Revision note (r4).** The r3 reviewer showed that our r3 headline results are, in the Poisson limit, the Good–Toulmin / Fisher-species results in their incidence (Bernoulli-product) form [Orlitsky, Suresh & Wu 2016; Colwell, Mao & Chang 2004], and that our "elbow" conjecture might follow from Polyanskiy & Wu. It does. This version (i) states the overlap plainly (Section 2), (ii) turns the conjecture into a theorem by Polyanskiy and Wu's Lemma 14, adding an explicit constant-free upper bound and its transfer to finite n (Theorem 7), (iii) restates Theorem 6 as the sandwich it is, and (iv) corrects the practitioner heuristic. The new contribution is Section 5.5. **Extrapolation reach is a property of the evaluation design, not of pass@k.** Recording every rollout gives parametric extrapolation up to 2× the depth. Stopping each task at its first success, which is common in practice, gives none (Theorem 8). Beyond its reach a design's rate exponent is bounded by a harmonic measure (Proposition 9). Computed minimax brackets and two public data sets show the effect. A point-by-point response is in `reviews/response_r4.md`.

---

## Abstract

How much more can test-time compute buy? In practice the answer is an extrapolation: draw rollouts on M tasks up to depth n, then read pass@k off a fitted curve at k ≫ n. We ask how far such an evaluation can see when nothing is assumed about the law of per-task success probabilities. We also ask how that distance depends on how the rollouts are collected. In the limit of many rollouts, pass@(sn) is one minus the Laplace transform at s of the law of λ = np, and fixed-depth counts are a Poisson mixture. This is the incidence form of the Good–Toulmin species problem. In that limit, the minimax 95% half-width with full rollout records is at most (2 ln(2/ε)/M)^{min{1/2, 1/s}} for every M. By Polyanskiy and Wu's analysis of the Fisher species problem, it is at least M^{−1/s} up to log factors for s ≥ 2 (Theorem 7). So extrapolation is parametric up to s = 2 and slows to M^{−1/s} beyond.

**Our main new result is that this reach of 2 belongs to the design, not to pass@k.** Many harnesses, including Best-of-N jailbreaking, stop each task at its first success to save compute. Under that design pass@k is parametrically estimable only up to k = n: the reach drops from 2 to 1 (Theorem 8). The proof is elementary: an unbiased bounded estimator would be an entire function of λ whose growth the design caps. A two-stage design that keeps sampling only the unsolved tasks has reach at least max(2a, 2 − a), where a is the fraction of the depth spent on all tasks. Beyond its reach, half a harmonic measure in the Laplace plane gives an achievable rate exponent (Proposition 9). It is 1/s for full records, tight up to logs, and (1/π) arcsin(1/s) for first-success records, which is 1/6 instead of 1/2 at s = 2. Computed rigorous minimax brackets at depth 32 and 64 agree: the full-record slopes match 1/2 and 1/s, and the first-success lower-bound slopes fall toward (1/π) arcsin(1/s). At M = 10⁸ tasks, no first-success procedure certifies pass@2n to within 9.9 times the half-width that a full-record evaluation of the same depth achieves. At M = 10⁶, extrapolating 1.5× from first-success records is about as hard as extrapolating 3× from full records.

On public data the elbow and the design effect are visible but modest at benchmark scale (M ≈ 150). For MATH/Pythia and Best-of-N jailbreaking at k = 2n, the best certified first-success interval is 12–15% wider than the full-record one, and its point error is 1.4–2.6× larger. Free-zone intervals covered the truth in all 1,508 evaluated cells with k < 2n. Parametric forecast error grows smoothly with s, not abruptly at s = 2. The elbow concerns what can be certified, not what a fitted curve happens to get right. On jailbreaking logs for nine frontier and defended models, power-law forecasts from 60 attempts understated the attack success rate at 10⁴ attempts for all nine. This holds after a worst-case correction for the human-graded false-positive rates reported by Hughes et al.

## 中文摘要

"推理时计算还能带来多大提升"在实践中靠外推回答：在 M 个任务上每题采样到深度 n，再从拟合曲线上读出 k ≫ n 处的 pass@k。本文研究：在不对任务成功概率分布作任何假设时，这种评测最远能"看"到哪里，以及这个距离如何取决于采样的方式。在每题采样很多的极限下，pass@(sn) 等于 λ = np 的分布在 s 处的拉普拉斯变换的补，固定深度的计数是泊松混合，这正是 Good–Toulmin 物种问题的发生率（incidence）形式。我们证明：在该极限下，记录全部轨迹时的极小极大 95% 半宽对一切 M 不超过 (2 ln(2/ε)/M)^{min{1/2, 1/s}}；由 Polyanskiy 与 Wu 对 Fisher 物种问题的分析，当 s ≥ 2 时它在对数因子内不低于 M^{−1/s}（定理 7）。因此外推在 s ≤ 2 时为参数速率，超过之后降为 M^{−1/s}。

**本文最主要的新结果是：这个"2 倍"的可达范围属于评测设计，而不属于 pass@k 本身。** 许多评测流程（包括 Best-of-N 越狱）在每题首次成功后即停止采样以节省计算。在这种设计下，pass@k 只有在 k ≤ n 时才能以参数速率估计，可达范围从 2 降到 1（定理 8）。证明是初等的：若存在有界无偏估计量，它就是 λ 的整函数，而设计限制了它的增长阶。只对未解出的任务继续采样的两阶段设计，可达范围至少为 max(2a, 2 − a)，其中 a 是对全部任务采样的深度比例。超过可达范围后，拉普拉斯平面上调和测度的一半给出可达的速率指数（命题 9）：完整记录为 1/s（在对数因子内是紧的），首次成功记录为 (1/π) arcsin(1/s)，在 s = 2 处为 1/6 而非 1/2。在深度 32 和 64 上计算的严格极小极大区间与此一致：完整记录的斜率与 1/2 和 1/s 吻合，首次成功设计的下界斜率向 (1/π) arcsin(1/s) 下降。在 M = 10⁸ 个任务时，任何首次成功评测程序对 pass@2n 的半宽都至少是同深度完整记录评测可达半宽的 9.9 倍；在 M = 10⁶ 时，从首次成功记录外推 1.5 倍与从完整记录外推 3 倍难度相当。

在公开数据上，在基准规模（M ≈ 150）下肘部和设计效应可见但幅度不大。在 MATH/Pythia 和 Best-of-N 越狱数据上，k = 2n 时首次成功设计的最优可认证区间比完整记录宽 12–15%，点误差大 1.4–2.6 倍。免费区区间在全部 1,508 个 k < 2n 的评测格点上覆盖了真值。参数模型的预测误差随 s 平滑增长，而不是在 s = 2 处突变：肘部描述的是能被认证的东西，而不是拟合曲线碰巧预测对了什么。在九个前沿及防御模型的越狱日志上，基于前 60 次尝试的幂律预测对全部九个模型都低估了 10⁴ 次尝试时的攻击成功率；按 Hughes 等报告的人工复核假阳性率做最坏情形修正后依然如此。

---

## 1 Introduction

Test-time compute (TTC) means spending more inference computation per query: many samples plus a verifier, majority voting, or longer reasoning. Repeated sampling lifts SWE-bench Lite solve rates from 15.9% with one sample to 56% with 250 samples [Brown et al., 2024]. Compute-optimal allocation of test-time compute can beat a 14× larger model on prompts of moderate difficulty [Snell et al., 2024]. Best-of-N jailbreaking reaches attack success rates of 89% on GPT-4o and 78% on Claude 3.5 Sonnet with 10,000 augmented prompts [Hughes et al., 2024]. The question this project asks is *how much more improvement test-time compute can still deliver.*

In practice that question is answered by **extrapolating a measured scaling curve**. An evaluation draws rollouts on each of M tasks up to depth n, estimates pass@k for k ≤ n [Chen et al., 2021], fits a functional form, and reads off k ≫ n. Brown et al. [2024] and Hughes et al. [2024] fit power laws. Schaeffer et al. [2025] explain aggregate power laws through heavy-tailed per-task difficulty. Kazdan et al. [2025] fit a beta-binomial model with dynamic sampling. Singh & Singh [2026] and Dewasurendra [2026] showed that such extrapolations are not identified without assumptions and quantified the worst-case identified set. Ye [2026] gives simultaneous confidence regions and notes that for k ≫ n the data support only lower bounds.

Non-identification says a forecast *can* be wrong. Two quantitative questions remain. (1) At what rate, as a function of the extrapolation ratio s = k/n and the number of tasks M, can pass@k be certified? (2) How does the answer depend on *how* rollouts are collected? Most of question (1) turns out to be known in another field. Question (2) is not, and it matters for practice.

**What is known (Section 2).** pass@k from n i.i.d. rollouts per task is the incidence-based species accumulation curve of ecology [Colwell, Mao & Chang 2004]. The extrapolation from n to (1+t)n is the Good–Toulmin problem in the Bernoulli-product sampling model, for which Orlitsky, Suresh & Wu [2016] prove that t up to order log n is estimable. In the limit of many rollouts, the relevant modulus of continuity was computed by Polyanskiy & Wu [2019, Lemma 14]. So the 2n elbow and the M^{−1/s} rate beyond it are, in substance, theirs. Our r3 version presented the free zone and the elbow as new; they are not.

**What is new.**
1. **Design reach (Theorem 8, new).** In the n → ∞ limit, define the *reach* of an evaluation design as the largest s for which pass@(sn) is estimable at the parametric rate. Full records of n rollouts have reach 2. **Stopping each task at its first success has reach 1**: no parametric extrapolation at all. A two-stage design that spends depth an on all tasks and continues only the unsolved ones to depth n has reach at least max(2a, 2 − a). The proof is a few lines of complex analysis plus a Hilbert-space argument, and the method extends to other designs.
2. **Rates beyond the reach (Proposition 9, new for designs other than full records).** The TV modulus of a design is at most t^{ω(s)}, where ω is the harmonic measure of the design's "observed set" in the Laplace plane. This gives achievable exponents ω/2: min{1/2, 1/s} for full records (tight up to logs by Polyanskiy–Wu) and (1/π) arcsin(1/s) for first-success records. Rigorous computed minimax brackets for depths D = 32 and 64 and M = 10² to 10⁸ follow these exponents (Fig. 4).
3. **The elbow theorem, with explicit constants (Theorem 7).** We prove that R*_P(s, M) ≤ (2 ln(2/ε)/M)^{min{1/2,1/s}} for every M, not only asymptotically. The lower bound for s ≥ 2 follows from Polyanskiy–Wu's Lemma 14. The same bound transfers to finite n as n → ∞. Together with the Poisson-limit sandwich (Theorem 6, now stated correctly) and the rate theorem (Theorem 5), this gives a complete, honest map with computed constants (Table 1) for pass@k extrapolation from fixed-depth data.
4. **Evidence on public data.** On MATH/Pythia and Best-of-N jailbreaking (i) the free-zone interval covers the truth in all 1,508 evaluated cells with k < 2n; (ii) at k = 2n the first-success reading of the same rollouts gives 12–15% wider certified intervals and 1.4–2.6× larger point errors; (iii) power-law forecasts of jailbreaking success understate the truth for all nine models, robustly to grader false positives.

**The answer in one picture.** For full records at depth n: certified error ~ M^{−1/2} up to k = 2n, ~ M^{−1/s} beyond, and a horizon of order log M multiples of n at fixed precision (computed: at ±0.02, 3.6–6.1n at M = 10⁶; Table 1). For first-success records at the same depth: ~ M^{−1/2} only up to k = n, and beyond it a rate strictly slower than M^{−1/2}, with achievable exponent (1/π) arcsin(1/s) (1/6 at k = 2n).

## 2 Related Work

**Species accumulation and Good–Toulmin: the same problem.** Treat tasks as "species" and rollouts as sampling units. Task i is detected in a rollout with probability p_i. pass@k is then the expected fraction of species detected in k units: the *incidence-based* (sample-based) species accumulation curve of Colwell, Mao & Chang [2004], who give its unbiased interpolation and parametric extrapolation. Colwell et al. [2012] and Chao et al. [2014] extend this framework and advise extrapolating at most about 2–3× the reference sample. With Φ_x the number of tasks with X = x successes and t = s − 1, our free-zone estimator is

  M⁻¹Σ_i[1 − (1 − s)^{X_i}] = (1 − Φ_0/M) − M⁻¹Σ_{x≥1}(−t)^x Φ_x,

i.e. the observed fraction plus the Good–Toulmin estimator of the newly detected species [Good & Toulmin 1956], divided by M. Exactly, pass@((1+t)n) − pass@n = E[U(t)]/M. Orlitsky, Suresh & Wu [2016] prove that Good–Toulmin is unbiased with bounded terms for t ≤ 1, that smoothed versions predict U up to t ∝ log n, and that this range is optimal. Their guarantees apply to all four standard sampling models, including the Bernoulli-product model, which is exactly the pass@k model. Hence the "free zone" k ≤ 2n and the logarithmic horizon are known results in pass@k notation. The free-zone estimator is the binomial Good–Toulmin estimator; our contribution there is only the explicit finite-n bias bound of Proposition 7(ii).

**Fisher's species problem and the elbow.** Polyanskiy & Wu [2019] dualize Le Cam's method. For Fisher's species problem they prove that the optimal normalised error for extrapolation ratio r is n^{−min{1/(r+1), 1/2}} up to log factors, an "elbow" at r = 1. The key step is their Lemma 14, which bounds the modulus δ(s, t) = sup{∫e^{−sθ}Δ(dθ) : ‖ΔP‖_TV ≤ t, ‖Δ‖_TV ≤ 1} for the Poisson kernel by t^{min{1, 2/s}}. It also bounds the χ² modulus from below by c t^{2/s} log^{−2}(1/t) for s ≥ 2. This is precisely the modulus of our Poisson-limit problem (Section 3). Our Theorem 7 is therefore a corollary of their lemma. We add the explicit finite-M constant, the transfer to finite n and the pass@k reading. Part I (general theory) appeared in *Annals of Statistics* 54(1), 2026; the species application is in the arXiv companion.

**Pass@k identification and inference.** Singh & Singh [2026] proved non-identification beyond n moments and computed sharp population identified intervals. Dewasurendra [2026] (Zenodo, first posted 30 July 2026) proves that the worst-case identified diameter of pass@k is exactly twice the best degree-n uniform approximation error of x^k, with a Newman–Rivlin transition at k ≍ n². It extends this to finite task sets through a Hellinger modulus and to adaptive policies with a per-task cap. It also audits interval methods on 22 public response banks, and identifies pass@k with Colwell et al.'s [2004] incidence curve and Orlitsky et al.'s Bernoulli-product estimators. That work overlaps substantially with our Lemma 1, Corollary 2 and Proposition 4. We read its abstract, related-work section and reference list. As far as we can tell from those, it does not study first-success designs or the rate beyond 2n. Ye [2026] builds variance-adaptive confidence regions for fixed-benchmark binomial mixtures and proves first-order worst-case optimality of their identification width as M → ∞. Our results concern finite M, where the minimax width is much larger.

**Learning populations of coin biases.** Tian, Kong & Valiant [2017] and Vinayak, Kong, Valiant & Kakade [2019] estimate the mixing law in Wasserstein-1 distance in our sampling model (N coins, t flips) and find a transition at t ≍ log N. pass@k has Lipschitz constant k, so a W1 error of order 1/n yields only k ≲ δn. Raghunathan, Valiant & Zou [2017] study related multi-population problems.

**Inference-time scaling.** Brown et al. [2024], Snell et al. [2024], Wu et al. [2024], Chen et al. [2024], Schaeffer et al. [2025], Levi [2024] and Kazdan et al. [2025] model or exploit TTC scaling, all under parametric or tail assumptions. Stroebl, Kapoor & Narayanan [2024] showed that verifier false positives impose a resampling ceiling. Hughes et al. [2024] collect Best-of-N data by stopping at the first successful batch. That is a first-success design of the kind Theorem 8 concerns.

**Modulus of continuity and tools.** Donoho & Liu [1991], Donoho [1994], Cai & Low [2004] and Juditsky & Nemirovski [2009] relate minimax confidence intervals for linear functionals to moduli of continuity. Pratt [1961] gives expected interval length. We also use Newman & Rivlin [1976] (restated by Saibaba [2021]), Sachdeva & Vishnoi [2014], Chebyshev's best approximation of 1/(x − a) [Meinardus 1967; Kraus, Vassilevski & Zikatanov 2012], the Barbour–Hall [1984] Poisson approximation, Fenchel–Rockafellar duality, and the two-constants (Hadamard three-lines) theorem for bounded analytic functions.

## 3 Setup

Tasks i = 1, …, M have latent per-rollout success probabilities p_i drawn i.i.d. from an unknown law F on [0,1]. All upper bounds also hold for fixed, non-identical tasks. pass@k is θ_k(F) = E_F[1 − (1−p)^k]. A **design** with depth n specifies which rollouts are drawn and what is recorded:
- **FULL(n):** n rollouts per task, all outcomes recorded; the sufficient statistic is X ~ Bin(n, p).
- **FS(n) (first success):** rollouts stop at the first success, capped at n; the record is T ∧ (n+1) with T ~ Geometric(p).
- **TS(a, n) (two-stage, "deepen the unsolved"):** ⌈an⌉ rollouts on every task, and n − ⌈an⌉ more, all recorded, only on tasks with no success so far.

**Minimax half-width.** For a design 𝒟, R*_𝒟(n, k, M) is the smallest worst-case (over F) expected half-width of any confidence procedure whose coverage of pass@k is at least 1 − ε = 0.95 for **every** F. For FULL we write R*(n, k, M). The **forecast horizon** is k*_δ(n, M) = max{k : R*(n, k, M) ≤ δ}, and s = k/n is the **extrapolation ratio**.

**Poisson limit.** As n → ∞ with λ = np fixed, pass@(sn) → θ_s(G) = 1 − ∫e^{−sλ}dG(λ), one minus the Laplace transform at s of the law G of λ. Each design has a limit experiment:
- FULL: Y ~ Poisson(λ);
- FS: τ = min(E, 1) with E ~ Exponential(rate λ);
- TS(a): Y₁ ~ Poisson(aλ), plus Y₂ ~ Poisson((1−a)λ) if Y₁ = 0.

We write R*_𝒟,P(s, M) for the minimax half-width from M i.i.d. limit observations, and R*_P for FULL. Following Polyanskiy–Wu we call a design **parametric at s** if R*_𝒟,P(s, M) = O(M^{−1/2}), and define its **reach** ρ(𝒟) = sup{s : parametric at s}. κ := √(ln(2/ε)/(2M)) is the Hoeffding half-width of a [0,1]-valued mean.

## 4 Population Limits (known; brief)

**Lemma 1 (worst-case width = 2E_n; Wu & Yang [2016, 2019]; for pass@k also Dewasurendra [2026]).** For continuous g and every count law π, diam I_n(g; π) ≤ 2E_n(g), with equality in the worst case over π. E_n is the best uniform polynomial approximation error of degree n. LP values agree with 2E_n to 5 digits (`results/theory_duality_check.json`).

**Corollary 1 (pass@∞ is never certifiable).** E_n(1{p > 0}) = 1/2, so no finite-sample procedure can certify an upper bound on pass@∞ below 1.

**Corollary 2 (n² population horizon; Newman–Rivlin).** For k > n, ρ_{2k,2n}/(4e) ≤ E_n(1−(1−p)^k) ≤ min{ρ_{2k,2n}, 2e^{−n²/k}}, with ρ_{N,m} = P(|S_N| > m) for a simple random walk. Dewasurendra [2026] states the same transition. Numerically E_n/ρ ∈ [0.521, 1.00004] over 73 cells (`results/theory_checks.json`).

**Proposition 3 (verifier-limited ceiling).** For 0 < q < t ≤ 1, E_n(tp/(tp + q(1−p))) = ½r^n with r = (√t − √q)/(√t + √q). Certifying the resampling ceiling of a verifier with true- and false-positive rates (t, q) to width δ therefore needs depth n ≈ ½√(t/q)·ln(1/δ) (`results/theory_En.csv`).

![Figure 1](results/fig_theory.png)
*Figure 1. Population worst-case width 2E_n(g) for pass@k (against n²/k), binary majority@k and the verifier ceiling (t = 0.9). Values below ~10⁻⁷ reflect the LP tolerance floor.*

## 5 Finite-Task Theory

### 5.1 The modulus bracket and the rate (from r1–r2)

Let BC(P, Q) = Σ_x √(P(x)Q(x)) and ω(η) = sup{θ(G) − θ(F) : 1 − BC(π_F, π_G) ≤ η}.

**Proposition 4 (minimax bracket; an instance of Donoho–Liu / Juditsky–Nemirovski theory).** (a) Chernoff-certified linear intervals θ̂ = M⁻¹Σ_i h[X_i] achieve half-width ω(1 − (ε/2)^{1/M}) after optimising over (h, α). They are valid for every F and for fixed tasks. (b) For every pair (F, G), Pratt's identity with TV(π_F^{⊗M}, π_G^{⊗M}) ≤ √(1 − BC^{2M}) lower-bounds the worst-case expected half-width of any procedure valid for all F.

**R_lo** is (b) evaluated exactly for second-order-cone-optimal pairs of grid laws, so it is rigorous. **R_up** is the best certified interval we found (`exp_minimax.py`, `exp_horizon_law.py`).

**Theorem 5 (forecast horizon; r2).** Let ε = 0.05.
(a) *Achievability (block estimator).* For integers 0 ≤ L ≤ n − 1, let b = ⌊n/(L+1)⌋ and k = qb + r with 0 ≤ r < b. Let Q(w) = Σ_{j≤L}c_j w^j be the best uniform degree-L approximation of w^q on [0,1]. Then Z(X) = 1 − Σ_j c_j U_{r+jb}(X), with U_m(X) = C(n−X, m)/C(n, m), gives the interval M⁻¹Σ_i Z(X_i) ± (E_L(w^q) + S√(2 ln(2/ε)/M)), S = Σ_j|c_j|. Its coverage is ≥ 1 − ε for every F and for fixed tasks. Moreover E_L(w^q) ≤ 2e^{−L²/q} and S ≤ 2.42(1+E)(3+2√2)^L, hence k*_δ(n, M) ≥ ⌊n/(L+1)⌋·⌊L²/ln(4/δ)⌋ with L = min(⌊ln(δ√M/19.7)/ln(3+2√2)⌋, n−1). This is non-vacuous only for M ≥ (115/δ)².
(b) *Converse.* Whenever k ≥ 120·n·L and L + 1 ≥ ln(4M)/1.2, every 95% procedure has worst-case expected half-width ≥ 0.083.
(c) *Rate.* For fixed δ < 0.083, k*_δ(n, M) = Θ(n·min{log M, n}).

The log M barrier is the moment-counting phenomenon of Tian–Kong–Valiant and of Orlitsky–Suresh–Wu's t ∝ log n; the n-cap is Corollary 2. The proof is as in r2 and was checked line by line by the r2 and r3 reviewers. Numerical checks are in `exp_theorem5.py` and `results/theorem5_checks.json`.

### 5.2 The Poisson limit: a sandwich in s (Theorem 6)

For a law G on [0, Λ], let G^{(n)} be the law of λ/n (Λ ≤ n). The Barbour–Hall [1984] bound gives TV(Bin(n, p), Poisson(np)) ≤ p, hence

  TV(π_{G^{(n)}}, π^P_G) ≤ Λ/n,  and |pass@⌊sn⌋(G^{(n)}) − θ_s(G)| ≤ ζ_n(s, Λ) = O(1/n).   (★)

**Theorem 6 (Poisson-limit sandwich).** Fix s > 0, M and ε.
(a) *Lower bounds transfer.* For any pair of laws (G₀, G₁) on [0, Λ], let LB_P(G₀, G₁; ε′) be the Pratt bound of Proposition 4(b) in the Poisson experiment. Then R*(n, ⌊sn⌋, M; ε) ≥ LB_P(G₀, G₁; ε + 2MΛ/n) − ζ_n(s, Λ). Hence liminf_{n→∞} R*(n, ⌊sn⌋, M) ≥ R_lo^P(s, M), the supremum of LB_P over such pairs.
(b) *Linear upper bounds transfer.* Let g be any bounded function on ℕ with g(y) → 0 as y → ∞ (g ∈ c₀). The interval 1 − M⁻¹Σ_i g(X_i) ± (b_n(g) + 2‖g‖_∞κ) for pass@⌊sn⌋ is valid for every F and for fixed tasks, with b_n(g) = sup_p |E_{Bin(n,p)}g − (1−p)^{⌊sn⌋}|. Moreover limsup_n b_n(g) ≤ b_P(g) := sup_λ |E_{Poi(λ)}g − e^{−sλ}|. Hence limsup_{n→∞} R*(n, ⌊sn⌋, M) ≤ inf_{g∈c₀}[b_P(g) + 2‖g‖_∞κ].
(c) *What this does and does not say.* As n → ∞ at fixed s, R*(n, ⌊sn⌋, M) is asymptotically sandwiched between two functions of (s, M) alone. **It does not prove that R* converges, or that the two ends coincide.** In our computations the two ends differ by a factor of 2.0–5.4 (median 2.9).

*Proof.* (a) As in r3: Proposition 4(b) holds for every pair. The M-fold TV moves by at most MΛ/n at each endpoint of the Pratt path by (★), and Δθ moves by at most 2ζ_n. (b) Validity is Hoeffding's inequality (range ≤ 2‖g‖_∞). For the bias, split at p = n^{−2/3}.
- For p ≤ n^{−2/3}: |E_{Bin}g − E_{Poi(np)}g| ≤ 2‖g‖_∞ p → 0, and |(1−p)^{⌊sn⌋} − e^{−snp}| ≤ 2sn^{−1/3} + p.
- For p > n^{−2/3}: P(X ≤ n^{1/3}/2) ≤ e^{−n^{1/3}/8}, so |E_{Bin}g| ≤ sup_{y > n^{1/3}/2}|g(y)| + ‖g‖_∞e^{−n^{1/3}/8} → 0 because g ∈ c₀; also (1−p)^{⌊sn⌋} ≤ e^{s − sn^{1/3}} → 0.
- Both pieces give limsup b_n(g) ≤ b_P(g).

(c) follows from (a) and (b). ∎

The r3 version claimed "convergence of every bound" and a proved "scale collapse"; the r3 reviewer correctly pointed out that only this one-sided transfer of each end is proved. That the finite-n lower bounds approach R_lo^P from above (ratio ≤ 1.04 at n = 128 for M ≤ 10⁶) is a numerical observation (`results/poisson_bounds.csv`, `results/horizon_law_bounds_merged.csv`), not a consequence of the theorem.

### 5.3 The elbow at k = 2n (Theorem 7, via Polyanskiy–Wu)

**Proposition 7 (free zone; Good–Toulmin in pass@k form).**
(i) *Poisson limit.* For 0 < s ≤ 2, Z = 1 − (1 − s)^Y is unbiased for θ_s with range max(1, s). So R*_P(s, M) ≤ max(1, s)κ, and R*_P(s, M) ≥ c/√M for every s > 0 by a two-point argument.
(ii) *Finite n.* For n < k < 2n, s = k/n, Z = 1 − (1 − s)^X ∈ [0, s] has |E_pZ − pass@k(p)| ≤ b_n(k) := sup_p |(1 − ps)^n − (1 − p)^k|, which tends to 0 as n → ∞ at fixed s < 2. Hence M⁻¹ΣZ_i ± (b_n(k) + sκ) is a 95% interval for every F and for fixed tasks. Computed b_n(k) (`exp_elbow_data.py`; fine grid plus Lipschitz slack, k = round(sn), realised s in the header):

| n | s = 1.25 | 1.5 | 1.75 | s ≈ 1.9 (realised s) |
|---|---|---|---|---|
| 16 | 0.0035 | 0.0059 | 0.0100 | 0.118 (1.875) |
| 32 | 0.0017 | 0.0029 | 0.0037 | 0.043 (1.906) |
| 64 | 0.0009 | 0.0015 | 0.0019 | 0.0021 (1.906) |
| 128 | 0.0005 | 0.0008 | 0.0010 | 0.0011 (1.898) |

The (s − 1)^n part of the bias, from p near 1, dominates for s near 2 and small n. At s = 2 exactly the finite-n bias is 1, so the finite-n free zone is k < 2n.

As Section 2 explains, (i) is the Good–Toulmin estimator at t = s − 1 ≤ 1. Its unbiasedness and bounded range are classical [Good & Toulmin 1956; Orlitsky, Suresh & Wu 2016]. Only the bias table in (ii) is ours.

**Theorem 7 (the elbow).** In the Poisson limit, with κ = √(ln(2/ε)/(2M)):
(a) For every s > 0 and every M ≥ 1, **R*_P(s, M) ≤ (2κ)^{min{1, 2/s}} = (2 ln(2/ε)/M)^{min{1/2, 1/s}}**. The bound is attained by a linear estimator θ̂ = 1 − M⁻¹Σ_i g(Y_i), g ∈ c₀, with a Hoeffding interval that is valid for fixed tasks. By Theorem 6(b), the same bound holds for limsup_{n→∞} R*(n, ⌊sn⌋, M).
(b) For every s ≥ 2 there are c(s) > 0 and M₀(s) such that R*_P(s, M) ≥ c(s)·M^{−1/s}·(log M)^{−2} for M ≥ M₀(s). For s ≤ 2, R*_P(s, M) ≥ c/√M.
Hence R*_P(s, M) = M^{−min{1/2, 1/s} + o(1)}, which is the r3 conjecture.

*Proof.* (a) *Step 1 (duality).* Let A : c₀ → C₀([0, ∞)) map g to λ ↦ E_{Poi(λ)}g(Y). It is bounded, and Ag vanishes at ∞ because g ∈ c₀. Its adjoint maps a finite signed measure Δ to the sequence ΔP(y) = ∫e^{−λ}λ^y/y! dΔ(λ) in ℓ₁. Fenchel–Rockafellar duality for φ(g) = t‖g‖_∞ and ψ(u) = ‖f − u‖_∞ holds because ψ is continuous everywhere. With f(λ) = e^{−sλ} it gives

  inf_{g∈c₀} [ sup_λ |Ag(λ) − e^{−sλ}| + t‖g‖_∞ ] = δ(s, t) := sup{ ∫e^{−sλ}dΔ : ‖Δ‖₁ ≤ 1, ‖ΔP‖₁ ≤ t }.

*Step 2 (the analytic bound; Polyanskiy–Wu [2019, Lemma 14, eq. (88)], proof reproduced).* Let φ(z) = ∫e^{zλ}dΔ(λ). It is analytic on Re z < 0, continuous on Re z ≤ 0, and satisfies |φ| ≤ ‖Δ‖₁ ≤ 1 there. Its generating function is Σ_y ΔP(y)w^y = φ(w − 1), so |φ| ≤ ‖ΔP‖₁ ≤ t on the closed disk |z + 1| ≤ 1. The target is ∫e^{−sλ}dΔ = φ(−s). For s ≤ 2, −s lies in the disk, so |φ(−s)| ≤ t. For s > 2, invert: w = 1/z maps the region {Re z < 0, |z + 1| > 1} onto the strip {−1/2 < Re w < 0}. The circle maps to Re w = −1/2 and the imaginary axis to Re w = 0. By the Hadamard three-lines theorem, log|φ(1/w)| ≤ (−2 Re w)·log t. At w = −1/s this gives |φ(−s)| ≤ t^{2/s}. So δ(s, t) ≤ t^{min{1, 2/s}}.

*Step 3.* By Step 1, for any η > 0 there is g ∈ c₀ with b_P(g) + 2κ‖g‖_∞ ≤ δ(s, 2κ) + η. The interval 1 − M⁻¹Σg(Y_i) ± (b_P(g) + 2‖g‖_∞κ) is valid by Hoeffding's inequality, since g has range ≤ 2‖g‖_∞. Its half-width is at most (2κ)^{min{1,2/s}} + η.

(b) Polyanskiy & Wu [2019, Lemma 14, eq. (89)] prove the following for s ≥ 2 and Π = {π on ℝ₊ : ∫θdπ ≤ 1}, a subclass of our laws. The χ² modulus δ_χ²(t) = sup{∫e^{−sθ}d(π − π′) : χ²(π′P‖πP) ≤ t², π, π′ ∈ Π} is at least c t^{2/s} log^{−2}(1/t) for t ≤ t₁(s). Take t = M^{−1/2} and a near-optimal pair. Then χ² between the M-fold products is ≤ (1 + 1/M)^M − 1 ≤ e − 1, so TV ≤ ½√(e − 1) < 0.66. By the two-point argument, any procedure with 95% coverage under both laws has expected half-width ≥ (Δθ/2)(1 − 2ε − 0.66) ≥ 0.12Δθ under one of them. ∎

The upper bound in (a) is explicit and holds for every M. It lies at or above our computed Poisson upper bounds R_up^P in all 99 cells, by a factor of 1.0–2.8 (equality at s = 2, where both are the estimator (−1)^Y) (`results/poisson_bounds.csv`). So the computations sit inside the theorem, as they must. The computed local slopes of R_lo^P exceed 1/s at s ≥ 6, by 18–36% over M = 10⁸–10¹⁰. That is what a (log M)^{−2} factor produces: it adds about 2/ln M ≈ 0.09 to the local slope at M = 10¹⁰. The r3 reviewer's concern that the computed exponents could not discriminate 1/s from nearby values is therefore settled by the theorem rather than by computation.

**Practical reading (corrected).** By (a), M ≥ 2 ln(2/ε)·δ^{−s} tasks always suffice for precision δ at ratio s. So each extra multiple of n beyond 2n costs *at most* a factor 1/δ in tasks (50 at ±0.02). The r3 text presented this worst-case factor as the typical cost; the r3 reviewer showed that it contradicts our own computed horizons. The computed Poisson-limit horizons (Table 1, n → ∞ column) are much more favourable. At ±0.02, one extra multiple of n costs a factor of about **13** in M by the achieved horizon (3.6n → 7.2n from M = 10⁶ to 10¹⁰, 0.89n per decade) and about **6** by the impossibility horizon (6.1n → 11.3n, 1.3n per decade).

### 5.4 Computed horizons, finite n and the limit

*Table 1. Forecast horizon k*/n at 95% half-width δ, full records: achieved (R_up ≤ δ) / impossible beyond (R_lo > δ), log-interpolated in s. Finite n from `results/horizon_law_table.csv`; n → ∞ from `results/poisson_horizon.csv`.*

| δ | M | n = 16 | n = 32 | n = 64 | n = 128 | n → ∞ |
|---|---|---|---|---|---|---|
| 0.02 | 10⁴ | 1.5 / 3.1 | 1.5 / 3.2 | 1.5 / 3.2 | 1.5 / 3.2 | 1.5 / 3.2 |
| 0.02 | 10⁵ | 2.9 / 4.4 | 3.0 / 4.6 | 2.8 / 4.7 | 2.8 / 4.8 | 2.8 / 4.8 |
| 0.02 | 10⁶ | 3.8 / 5.4 | 4.0 / 5.7 | 3.6 / 5.9 | 3.5 / 6.2 | 3.6 / 6.1 |
| 0.02 | 10⁸ | 5.1 / 7.1 | 5.1 / 10.5* | 5.1 / 11.4* | 5.3 / 9.9* | 5.4 / 8.7 |
| 0.02 | 10¹⁰ | — | — | — | — | 7.2 / 11.3 |
| 0.05 | 10³ | 1.2 / 3.3 | 1.2 / 3.4 | 1.2 / 3.4 | 1.2 / 3.4 | 1.2 / 3.4 |
| 0.05 | 10⁴ | 3.1 / 5.5 | 2.8 / 5.7 | 2.8 / 5.8 | 2.8 / 5.9 | 2.8 / 5.9 |
| 0.05 | 10⁶ | 5.9 / 8.8 | 6.1 / 9.5 | 5.3 / 9.8 | 5.4 / 10.2 | 5.3 / 10.2 |

\* Finite-n SOCP lower bounds at M = 10⁸ are numerically weak; the Poisson column is the better guide there.

Regularities:
1. For M ≤ 10⁶ the n = 64–128 entries match the n → ∞ column to within 0.4 in s. This is a numerical regularity; Theorem 6 does not imply it (Section 5.2).
2. In the limit the ratio of the two horizon ends is 1.57–1.68 for M = 10⁶–10¹⁰.
3. At benchmark scale (M = 128–240), ±0.05 is impossible beyond k ≈ 1.1n uniformly over F.
4. The free zone is visible: s = 2 is achieved at ±0.02 once M ≥ 1.8 × 10⁴ (2κ ≤ 0.02).

![Figure 2](results/fig_horizon.png)
*Figure 2. Finite-n minimax 95% half-width bracket against s = k/n at M = 10⁴ and 10⁶ for n = 8–128 (curves for n ≥ 16 nearly coincide), and horizon k*/n at ±0.02 against M.*

![Figure 3](results/fig_elbow.png)
*Figure 3. Left: Poisson-limit bracket against M for s = 1–16. Middle: local exponents over M = 10⁸–10¹⁰ against s, with min(1/2, 1/s) (now Theorem 7). Right: finite-n lower bound divided by its Poisson limit at s = 4.*

### 5.5 The reach of an evaluation design (new)

Section 5.3 shows that full rollout records support parametric extrapolation to 2n. Many evaluations do not keep full records. To save compute they stop a task at its first success: best-of-N attacks, "sample until solved" harnesses, and the batch-until-success protocol of Hughes et al. [2024]. Does the free zone survive?

**Theorem 8 (design reach).** In the Poisson limit (Section 3):
(i) ρ(FULL) = 2: pass@(sn) is estimable at rate M^{−1/2} iff s ≤ 2.
(ii) ρ(FS) = 1: under first-success records, pass@(sn) is estimable at rate M^{−1/2} iff s ≤ 1. For every s > 1, √M·R*_FS,P(s, M) → ∞.
(iii) ρ(TS(a)) ≥ max{2a, 2 − a} for 0 < a < 1. This is 2 − a for a ≤ 2/3, and its smallest value is 4/3, at a = 2/3.

*Proof.* "If" parts, by explicit bounded unbiased estimators:
- FULL: (1 − s)^Y, s ≤ 2.
- FS: 1{τ ≥ s}, s ≤ 1, since P(min(E,1) ≥ s) = e^{−sλ}.
- TS: (1 − s/a)^{Y₁} for s ≤ 2a; 1{Y₁ = 0}(1 − u)^{Y₂} with u = (s − a)/(1 − a) ∈ [0, 2] for a ≤ s ≤ 2 − a.

Each is bounded, so the Hoeffding interval has half-width O(M^{−1/2}).

"Only if" parts. *Step 1 (a parametric rate forces an exact L² representation).* Fix a reference law G₀ with full support on [0, ∞), here the density 2(1 + λ)^{−3}. Let π₀ be its observation law. Let K : L²₀(G₀) → L²(π₀) be (Kh)(o) = E[h(λ) | O = o], where L²₀ means mean zero and O is the observation. Suppose sup_h ⟨f, h⟩_{G₀}/‖Kh‖_{π₀} = ∞, with f(λ) = e^{−sλ}. Then for any C there is a bounded h ⊥ 1 with ⟨f, h⟩ ≥ C‖Kh‖ (bounded h are dense, and both sides are L²-continuous). For M ≥ ‖h‖²_∞/‖Kh‖², set G₁ = (1 + εh)G₀ with ε = (√M‖Kh‖)^{−1}.
- G₁ is a law, and χ²(π₁‖π₀) = ε²‖Kh‖² = 1/M.
- The M-fold χ² is ≤ e − 1.
- |θ_s(G₁) − θ_s(G₀)| = ε⟨f, h⟩ ≥ C/√M.

As in Theorem 7(b), every 95% procedure then has worst-case expected half-width ≥ 0.12C/√M. As C is arbitrary, √M R* → ∞. Conversely, if the supremum is finite, the functional Kh ↦ ⟨f, h⟩ is bounded. Riesz representation gives g ∈ L²(π₀) with ⟨f − K*g, h⟩ = 0 for all h ⊥ 1, where (K*g)(λ) = E_λ g(O). So **E_λ g(O) = e^{−sλ} + c** for G₀-a.e. λ, hence for all λ ≥ 0 by continuity. So parametric estimability at s requires such a g.

*Step 2 (growth).* Each design caps the growth of λ ↦ E_λ g(O), which extends to an entire function of λ, along the negative real axis λ = −R:
- *FULL.* π₀(y) ≥ c(1 + y)^{−3}, because the Gamma(y+1) law puts mass ≥ c₀ on [y, y + √(y+1)] and the density of G₀ there is ≥ c(1+y)^{−3}. So g ∈ L²(π₀) implies |g(y)| ≤ C(1 + y)^{3/2}. Then |E_{−R}g| = |e^{R}Σ_y g(y)(−R)^y/y!| ≤ C′(1 + R)^{3/2}e^{2R}.
- *FS.* π₀ has a density ≥ c > 0 on (0,1) and an atom at 1. So g ∈ L¹(0,1), and |E_{−R}g| = |∫₀¹g(x)(−R)e^{Rx}dx + g(1)e^{R}| ≤ (R‖g‖₁ + |g(1)|)e^{R}.

Since e^{−sλ} + c = e^{sR} + c at λ = −R, the identity in Step 1 is impossible when s exceeds 2 (FULL) or 1 (FS). ∎

For TS(a) we prove only the lower bound on the reach. The growth argument does not give a matching upper bound: tasks reach the second stage with probability e^{−aλ}, so π₀ decays exponentially there and L²(π₀) admits exponentially growing g.

**Proposition 9 (rates beyond the reach).** For a design whose record determines φ(z) = ∫e^{zλ}dΔ on a set K in the closed left half-plane, in the sense that ‖ΔP‖₁ ≥ sup_K|φ|, the TV modulus satisfies δ_𝒟(s, t) ≤ t^{ω_K(−s)}. Here ω_K is the harmonic measure of K in the domain {Re z < 0} \ K. The same Fenchel–Rockafellar step as in Theorem 7(a) then gives R*_𝒟,P(s, M) ≤ (2κ)^{ω_K(−s)}.
- FULL: K is the disk |z + 1| ≤ 1, ω = min{1, 2/s}, and the exponent min{1/2, 1/s} is tight up to logs (Theorem 7).
- FS: ΔP([x, 1]) = φ(−x) for x ∈ (0, 1], so K ⊇ [−1, 0]. The map z ↦ z² sends {Re z < 0} \ [−1, 0] to ℂ \ (−∞, 1], and ζ = √(z² − 1) then sends it to the right half-plane. The segment becomes i[−1, 1] and −s becomes √(s² − 1). Hence **ω_FS(−s) = (2/π) arcsin(1/s)** for s ≥ 1, and the achievable exponent is (1/π) arcsin(1/s): 0.295 at s = 1.25, 0.232 at 1.5, 1/6 at 2, 0.108 at 3.

*Proof.* The two-constants theorem: log|φ| is subharmonic, at most log t on K and at most 0 on the imaginary axis. For FS the Fenchel–Rockafellar step uses estimators g ∈ C([0,1]) and measures on the compactified [0, ∞]. Both target and kernel extend continuously, and an atom at λ = ∞ does not affect φ on Re z < 0. ∎

For FS this is an upper bound on the risk, so (1/π) arcsin(1/s) is an *achievable* exponent. Whether any procedure does better, i.e. whether it is also the exact exponent as min{1/2, 1/s} is for FULL (up to logs), is open. Theorem 8(ii) proves that the FS exponent is at most 1/2 for every s > 1, in the strong sense √M R* → ∞. The computed lower-bound slopes below bound the local exponent from above and fall toward the Proposition 9 value.

**Computations at finite depth (`exp_design_reach.py`).** For D = 32 and 64 we computed rigorous minimax brackets for FULL(D) and FS(D):
- R_lo: Pratt lower bounds from Hellinger-modulus pairs of grid laws, valid for every procedure;
- R_up: LP-optimised Hoeffding-certified linear estimators on the design's record, re-evaluated on a 2 × 10⁶-point grid with a Lipschitz slack.

The grid is s ∈ {1, 1.25, 1.5, 2, 3} and M = 10², …, 10⁸ (`results/design_reach_bounds_D32.csv`, `…_D64.csv`).

*Table 2. Local rate exponents (−slope of log R against log M) at depth D = 32, with the limit values. The slope of R_lo bounds the local exponent of R* from above; the slope of R_up is the exponent our certified procedure attains. FULL limit values: Theorem 7 (exact up to logs). FS: achievable exponent from Proposition 9.*

| design | s | slope R_lo, M 10²–10⁴ | 10⁴–10⁶ | 10⁶–10⁸ | slope R_up, 10⁶–10⁸ | limit prediction |
|---|---|---|---|---|---|---|
| FULL | 1.5 | 0.479 | 0.497 | 0.499 | 0.478 | 0.5 |
| FULL | 2 | 0.459 | 0.482 | 0.486 | 0.453 | 0.5 |
| FULL | 3 | 0.381 | 0.361 | 0.331 | 0.314 | 0.333 |
| FS | 1 | 0.499 | 0.500 | 0.500 | 0.478 | 0.5 |
| FS | 1.25 | 0.457 | 0.415 | 0.368 | 0.306 | ≥ 0.295 (achievable) |
| FS | 1.5 | 0.387 | 0.319 | 0.280 | 0.241 | ≥ 0.232 (achievable) |
| FS | 2 | 0.293 | 0.218 | 0.201 | 0.184 | ≥ 0.167 (achievable) |
| FS | 3 | 0.185 | 0.149 | 0.137 | 0.129 | ≥ 0.108 (achievable) |

At D = 64 the lower-bound slopes are within 0.02 of the D = 32 values in every cell. The largest difference is 0.018, for FULL at s = 3. The FS lower bounds themselves agree to within 1% (`results/design_reach_exponents_D64.csv`). So the finite-depth picture is already close to its limit at D = 32. The FS slopes move monotonically toward the Proposition 9 values as M grows. The FULL slopes at s ≤ 2 are at 0.5.

Consequences:
- **Free extrapolation disappears under early stopping.** At s = 2 and M = 10⁶, every first-success procedure has expected half-width ≥ 0.0089. The best full-record interval achieves 0.0029. At M = 10⁸ the figures are ≥ 0.0035 and 0.00036, a factor of at least 9.9.
- **First-success 1.5× is about as hard as full-record 3×.** At M = 10⁶ the FS bracket at s = 1.5 is [0.0028, 0.0113]; the FULL bracket at s = 3 is [0.0035, 0.0126].
- **Tasks needed for ±0.02 at k = 2D** (`results/design_reach_horizon.csv`): with full records, the certified interval reaches ±0.02 at M ≈ 1.9 × 10⁴ (D = 32 and 64), and no procedure can reach it below M ≈ 2.1 × 10³. With first-success records, no procedure can reach it below M ≈ 2.4 × 10⁴, and our best certified procedure needs M ≈ 7.6–8.2 × 10⁶. At k = 1.5D the corresponding figures are 1.0 × 10⁴ (full, achieved) and 1.2 × 10⁵ (first success, achieved).
- **Cost.** First-success records cost E[min(T, D)] rollouts per task instead of D. On our real data that saving is small: 85–94% of the full depth at n = 16–32 (Section 6.4). The saving is large only when most tasks are solved early, and then the unsolved minority is exactly what extrapolation needs.

**Design rule.** If the target budget K is known in advance, a first-success run capped at K is cheapest and needs no extrapolation (Section 6.1). If one wants to read the curve beyond the depth reached, record every rollout to that depth. The two-stage design TS(a) keeps reach at least 2 − a at cost a·n + (1 − pass@an)(1 − a)·n per task.

![Figure 4](results/fig_reach.png)
*Figure 4. Left: computed minimax brackets [R_lo, R_up] against M at depth D = 32 for full records (light bands, solid R_lo) and first-success records (dark bands, dashed R_lo), s = 1.5, 2, 3. Right: rate exponents. Solid line: min(1/2, 1/s) for full records (Theorem 7). Dashed line: (1/π) arcsin(1/s), the exponent Proposition 9 guarantees is achievable with first-success records. Markers: computed slopes of R_lo over M = 10⁶–10⁸ at D = 32 and 64.*

**Sanity check of the analytic bounds (`exp_design_reach.py tv`, `results/design_tvmod.csv`).** We solved the TV-modulus LP over signed measures supported on a 301-point λ-grid in [0, 60] for the Poisson kernel. Grid values are lower estimates of δ, so a value above t^{min(1,2/s)} would falsify Theorem 7(a). None does. For s ≤ 2 the grid values equal t to solver precision; the largest excess is 3 × 10⁻⁸ at t = 10⁻⁴, within the LP's feasibility tolerance. For s = 3 and 4 they lie at 0.44–0.65 of the bound and decay with exponents 0.70–0.71 (s = 3) and 0.55–0.56 (s = 4), against 2/3 and 1/2. For the first-success kernel (τ binned into 1,500 cells, which can only enlarge the LP value), the values lie at 0.14–0.32 of the Proposition 9 bound. They decay much more slowly than the full-record values, e.g. 0.053 → 0.0082 from t = 10⁻² to 10⁻⁴ at s = 2 (full records: 0.01 → 0.0001).

## 6 Experiments

### 6.1 Controlled test beds (summary; unchanged from r1/r2)

*Synthetic laws* (`exp_synthetic.py`, `exp_baselines.py`): two laws, 30% unsolvable versus 30% solvable at p = 10⁻³, are nearly indistinguishable at n = 16 but differ by 0.19 in pass@1024. BIC selects the zero-inflated beta-binomial in all 20 fits under the first law and in 19 of 20 under the second (bias −0.167). The beta-binomial parametric-bootstrap interval covers only 84–88% at M = 5,000 even when well specified.

*WalkSAT* [Selman, Kautz & Cohen 1994] with exactly known ceilings (MiniSat labels): 3 configurations × 240 random 3-SAT instances × 10,000 runs. From n = 16 the beta-binomial overestimates pass@1000 by +0.11 to +0.29. The box interval covered in all 720 two-sided cells.

*Capped first-success design when the target is known.* Running each task until its first success, capped at D, gives unbiased indicators 1{T_i ≤ k} for all k ≤ D and a DKW band [Massart 1990] of half-width κ for all of them at once. On WalkSAT with D = 1,000, a budget-matched fixed-n evaluation certifying pass@1000 with the block estimator has half-widths 2.1–12.4× the DKW band (`exp_capped_fair.py`). Against the lower bound R_lo the advantage could be smaller by up to the bracket ratio. Theorem 8 is the other side of this coin: the same design gives no parametric reach beyond D.

### 6.2 Frontier-model data: Best-of-N jailbreaking

*Data and provenance.* Hughes et al. [2024] ran Best-of-N (BoN) jailbreaking on 159 HarmBench prompts against nine text models: GPT-4o, GPT-4o-mini, Claude 3.5 Sonnet, Claude 3 Opus, Gemini 1.5 Flash and Pro, Llama-3-8B-Instruct, and two defended models (Llama-3-8B-Instruct with circuit breakers, "RR", and Cygnet). The attempt-level logs are in the public code release of Schaeffer et al. [2025] (commit cd078ae); `build_bon.py` rebuilds our table. Attempts ran in batches of 60 until a batch contained a success, capped at 10,020 attempts (6,000 for Cygnet). So the first 60 attempts are fully recorded, and beyond that only the first-success index is known: a first-success design with a 60-attempt full-record prefix. Truth for pass@k is the realised fraction of prompts with T ≤ k (sampling SD ≤ 0.04 at M = 159). Success was judged by an automatic GPT-4o HarmBench grader.

*Results (`results/realdata_bon_scored.csv`, `results/bon_boot.csv`).*
- **Most of the eventual gain comes from prompts that look unbreakable at n = 60.** Among prompts with no success in 60 attempts, the fraction later broken is 49% (Gemini 1.5 Pro), 63% (Flash), 71% (Claude 3.5 Sonnet), 78% (RR), 83% (GPT-4o), 87% (Claude 3 Opus), 91% (GPT-4o-mini) and 100% (Llama-3-8B-Instruct), but only 5% for Cygnet.
- **Forecasts from n = 60 understate the gain at the cap.**
  - Beta-binomial (BB) forecasts are below the realised attack success rate (ASR) for all nine models. The prompt-level bootstrap interval excludes zero for seven (not Claude 3 Opus, not RR). Examples: Gemini 1.5 Flash 0.323 vs 0.654; GPT-4o 0.733 vs 0.899.
  - Power-law forecasts understate for all nine, with all intervals below zero, by up to 0.68 (RR).
- **Validity.** Box and block intervals covered the realised value in all 189 cells. Their median half-widths at the cap are 0.40 and 0.55.

*Grader false positives (`exp_bon_fp.py`, `results/bon_fp_sensitivity.csv`).* Hughes et al. [2024, Appendix E.1, Table 11] report the human-graded false-positive rate of the auto-grader for the text modality:

| Model(s) | Reported false-positive rate |
|---|---|
| GPT-4o, GPT-4o-mini | 1% |
| Claude 3.5 Sonnet | 2% |
| Claude 3 Opus, Gemini Flash | 3% |
| Gemini Pro | 5% |
| Llama-3-8B | 6% |
| Cygnet | 38% |
| Circuit breaking (RR) | 43% |

They also say that flagged successes were reclassified after manual review and that extra stopping criteria reduce early termination on false positives. So the public logs may be partly cleaned. We apply a **worst-case correction**: remove that fraction of all broken prompts, taking all of them from the late-broken ones, inside the same bootstrap.
- *Power law:* still below the corrected truth for all nine models, with every 95% interval below zero (e.g. RR −0.33 [−0.40, −0.27], Flash −0.49 [−0.58, −0.41]).
- *Beta-binomial:* still below for six models. The interval excludes zero for five; for Pro it becomes [−0.40, +0.009]. The sign flips for RR (+0.19 [−0.21, +0.57]), Claude 3 Opus (+0.01) and Llama-3-8B-Instruct (+0.03 [+0.005, +0.05]).
- *Per-attempt model:* with a per-attempt false-flag rate q, ASR_true(k) = 1 − (1 − ASR_obs(k))/(1 − q)^k. The BB understatement disappears only if q ≥ 3.1–11.3 × 10⁻⁵ for the seven models other than Cygnet and Llama-3-8B, and 0.86 × 10⁻⁵ for Cygnet. The reported rates imply about 3 × 10⁻⁶ for Cygnet and 4 × 10⁻⁵ for RR (break-even 5.7 × 10⁻⁵).

**Conclusion:** the power-law understatement is robust. The BB understatement is robust for the five models with low reported false-positive rates and not for RR. Proposition 3 predicts this: with an imperfect verifier, the late, rare successes that drive TTC gains are the ones whose certification depends on q.

### 6.3 Large Language Monkeys: MATH, Pythia models

*Data.* Per-problem correct counts (out of 10,000) for 128 MATH problems and 7 Pythia models (70M–12B) [Brown et al., 2024], via Schaeffer et al. [2025] (commit cd078ae). For n ∈ {16, 32, 64, 128} we draw 10 disjoint counterfactual evaluations per model without replacement (`exp_llm.py`).

*Results (`results/llm_summary.csv`, `results/llm_boot.csv`).*
- From n = 16, the mean BB error of pass@10⁴ is +0.317 (70M), +0.179 (160M), +0.095 (410M), −0.143 (1B), −0.038 (2.8B), −0.093 (6.9B) and −0.002 (12B). The problem-level bootstrap is strongly skewed (for 70M the bootstrap mean is +0.170). With this much skew neither percentile nor bias-corrected intervals are reliable, so we resolve the sign only for 160M.
- Power-law underestimation holds for all seven models.
- With the exact count law of 128 problems, n = 16 cannot distinguish pass@10⁴ = 0.58 from 1.0 for Pythia 12B (oracle interval [0.582, 1.000], truth 0.875).
- The box interval covered in all 1,120 cells.

### 6.4 The free zone and the design effect on real data

*Free zone (`exp_elbow_data.py`, `results/elbow_data.csv`, `…_summary.csv`).* Data and evaluation grid:
- MATH: 7 models × 4 depths × 10 subsets.
- BoN: 9 models × n ∈ {15, 30, 60}.
- At s = k/n ∈ {1, 1.25, 1.5, 1.75, 1.9} we evaluate the free-zone estimator with its 95% interval (Chen et al.'s unbiased estimator at s = 1, Proposition 7(ii) for 1 < s < 2) and the BB and power-law (PL) forecasts.
- At s ∈ {2.5, 3, 4, 16} we evaluate BB and PL only.

For BoN at s = 1 the truth 1{T ≤ n} is a function of the data, so those 27 cells are excluded. For BoN at 1 < s < 2 the truth shares the first n attempts with the data; MATH is the clean test. On MATH the "truth" is the 10,000-sample estimate, which includes the subset's own n ≤ 128 samples (≤ 1.3% of them).
- **Validity.** The Proposition 7 interval covered the truth in all 1,400 MATH cells (n ≤ k < 2n) and all 108 BoN cells (n < k < 2n): 1,508 cells.
- **Accuracy.** Mean absolute errors in that zone are 0.027 (free zone), 0.023 (BB) and 0.052 (PL) on MATH, and 0.022 / 0.014 / 0.040 on BoN. The assumption-free estimator is slightly less accurate than a well-fitting BB in its zone, but needs no model.
- **No visible break at s = 2 in point errors.** BB's mean absolute error on MATH grows smoothly: 0.023 (s < 2), 0.032 (s = 2.5), 0.035 (s = 3), 0.041 (s = 4), 0.072 (s = 16). The pattern on BoN is similar: 0.014, 0.024–0.026, 0.025, 0.034, 0.069. PL's errors are about three times larger. The elbow is a statement about what can be *certified* uniformly over laws. It does not say that fitted curves break down at s = 2, and on these data they do not.
- **Interval widths.** At M = 128–159 the free-zone half-width is 0.18 (median), because Hoeffding's term is ≥ 0.11 even at s = 1. At M = 10⁴ and n ≥ 64 the same interval at s = 1.5 has half-width about 0.022.

*Design effect (`exp_design_data.py`, `results/design_data_summary.csv`).* We read the same rollouts two ways: full records (count X of the first n) and first-success records (index of the first success among the first n, censored). For MATH the subsampled outcomes are put in random order to define the first success; under exchangeability this is a valid realisation. For each design we use the best Hoeffding-certified linear estimator *for that design at the actual M*, as in Section 5.5. Per cell:

| data | n | s | M | half-width FULL | half-width FS | MAE FULL | MAE FS | FS cost / n |
|---|---|---|---|---|---|---|---|---|
| MATH | 16 | 1.5 | 128 | 0.170 | 0.188 | 0.026 | 0.036 | 0.94 |
| MATH | 16 | 2 | 128 | 0.214 | 0.240 | 0.035 | 0.058 | 0.94 |
| MATH | 32 | 1.5 | 128 | 0.170 | 0.188 | 0.025 | 0.032 | 0.90 |
| MATH | 32 | 2 | 128 | 0.214 | 0.239 | 0.031 | 0.048 | 0.90 |
| BoN | 20 | 1.5 | 159 | 0.154 | 0.174 | 0.015 | 0.031 | 0.88 |
| BoN | 20 | 2 | 159 | 0.196 | 0.225 | 0.022 | 0.055 | 0.88 |
| BoN | 30 | 1.5 | 159 | 0.154 | 0.174 | 0.019 | 0.034 | 0.85 |
| BoN | 30 | 2 | 159 | 0.195 | 0.225 | 0.045 | 0.064 | 0.85 |

All intervals of both designs covered the truth in every cell (70 MATH and 9 BoN per row). At s = 1.25 the FS intervals are 7–9% wider. At this M the certified widths differ by only 7–15%, because both are dominated by the Hoeffding term. The point estimates differ more: FS errors are 1.3–2.6× the FULL errors at s = 1.5–2 (1.4–2.6× at s = 2). Early stopping saved only 6–15% of the rollouts here. Section 5.5 shows that the width gap grows with M, to a factor of 3 or more at s = 2 and M = 10⁶.

### 6.5 Instance-dependent limits

The minimax bracket is a worst case over F. We also fit the grid NPMLE F̂ and lower-bound the expected half-width, *if F were F̂*, of any procedure whose 95% coverage holds for every F (`exp_local.py`, following Cai & Low [2004]). The bound is rigorous for F̂ only.
- On MATH (M = 128) the median local bound is 0.026–0.043 at s = 1, 0.072–0.099 at s = 4 and 0.15–0.19 at s = 16.
- On BoN (M = 159, n = 60) it is 0.039 at k = 60, 0.15 at k = 1000 and a median of 0.133 at the cap.

The realised parametric misses (up to 0.33 for BB) are larger than these and consistent with substantial unseen mass.

## 7 Discussion: what this says about "how much more can TTC give?"

**Reading a TTC curve.** Up to the depth n actually sampled, report the unbiased estimate. With full records, between n and 2n use 1 − mean(1 − k/n)^{X_i} with the Proposition 7 interval; this is the Good–Toulmin estimator and needs no model. Beyond 2n the data determine pass@k only at rate about M^{−1/s}. At realistic M (10²–10⁶) the certified horizon at ±0.02–0.05 is 1–6 multiples of n (Table 1). Typical reports extrapolate by k/n = 10–600, where the reported curve is chosen by the functional form, not the data.

**Record everything you sample.** Theorem 8 shows that discarding the outcomes after a task's first success costs the entire free zone. The saving is modest on hard benchmarks (6–15% of rollouts in our data). A two-stage "deepen the unsolved" design keeps most of the reach at a lower cost.

**Deepen rather than widen, with a cost caveat.** For s > 2, doubling n doubles the horizon (in the limit, n enters only through s), while multiplying M by 10 adds about 0.9n at ±0.02 (Table 1). This concerns the horizon only. M must still represent the task population. When the target budget K is known, a first-success run capped at K certifies every k ≤ K at once, at expected cost Σ_{j<K}(1 − pass@j) per task.

**The sign of the error is data-dependent.**
- On WalkSAT, which has an unsolvable atom by construction, parametric models overestimate further gains.
- On MATH the sign varies across Pythia models and is mostly unresolved at M = 128.
- On BoN jailbreaking, forecasts underestimate the gain, robustly for the power law.

**Reporting protocol.** For any TTC forecast report:
1. the design (full records or early stopping), n, M and s = k/n, with the zone and the horizon from Table 1;
2. an assumption-free interval next to any parametric forecast;
3. for verifier-based ceilings, estimates of the verifier's true- and false-positive rates (t, q);
4. never an upper bound on pass@∞ from fixed-depth data;
5. a capped first-success run when the target budget is known.

## 8 Limitations

- **Overlap with prior work.** The free zone and the logarithmic horizon are the Good–Toulmin results of Orlitsky, Suresh & Wu [2016] in the Bernoulli-product model. The elbow rate (Theorem 7) is a corollary of Polyanskiy & Wu's Lemma 14. The identified-set results of Section 4 overlap with Singh & Singh [2026] and Dewasurendra [2026]. We read Dewasurendra [2026] only in its abstract, related-work and reference sections.
- **Model.** Exchangeable i.i.d. rollouts with a scalar latent p per task. Rollout correlations, sequential TTC (longer chains, revisions), plurality voting and per-task verifier rates are not covered.
- **Limits, not finite-n theorems.** Theorems 7–8 and Proposition 9 are statements about the n → ∞ (Poisson) limit. Theorem 6 transfers lower bounds and linear upper bounds one-sidedly, and only as n → ∞ with an O(M/n) error term. Finite-depth behaviour is shown by computation (D = 32, 64), not proved. At any finite depth both designs are eventually parametric for astronomically large M, because the record is finite.
- **Exact first-success exponent.** For FS we prove that the rate is slower than M^{−1/2} for every s > 1 and that the exponent (1/π) arcsin(1/s) is achievable. That no procedure does better is supported only by the D = 32/64 computations. Their lower-bound slopes are still decreasing at M = 10⁸ and sit 0.03–0.07 above that value.
- **Constants.** The lower bound of Theorem 7(b) has unspecified constants c(s), M₀(s) from Polyanskiy–Wu. Computed brackets have end ratios of 2.0–5.4 (Poisson) and 2.5–6.5 (finite-D designs). Theorem 5's explicit constants are vacuous below M ≈ (115/δ)².
- **Real data.** BoN: one benchmark (159 HarmBench prompts), text modality, one realised run per prompt (truth SD ≤ 0.04), and a classifier grader. The false-positive analysis uses published aggregate rates and a worst-case allocation. MATH: one weak model family, M = 128. We could not obtain other Large Language Monkeys subsets (Hugging Face is not reachable here). We analyse no reasoning-model, code or long-chain-of-thought data. At M ≈ 150 every assumption-free interval is wide, and the design effect on certified widths is only 7–15%.
- **Related work not run.** We read Ye [2026] in its arXiv text but could not run its code. Parametric baselines exclude Kazdan et al.'s exact dynamic-sampling algorithm.

## 9 Conclusion

From fixed-depth data with full records, pass@k can be certified at the parametric rate up to twice the sampled depth and at rate M^{−1/s} beyond. This is the Good–Toulmin / Fisher-species picture in pass@k form, and Theorem 7 makes it explicit. The new point is that this reach belongs to the design. Evaluations that stop at the first success, which is common because it saves compute, have reach 1: they cannot extrapolate at all at the parametric rate. Beyond their depth the achievable exponent we can prove is (1/π) arcsin(1/s), and our computations suggest that little better is possible. For "how much more can test-time compute buy?", a fixed-depth evaluation answers reliably only for budgets up to a small multiple of its own depth, and only if it records every rollout. Beyond that, answers come from assumptions or from deeper sampling. On frontier jailbreaking data the assumption-laden forecasts understated the gain.

## References

(Every entry was checked to exist by web search during this work.)

- Barbour, A. D., & Hall, P. (1984). On the rate of Poisson convergence. *Mathematical Proceedings of the Cambridge Philosophical Society*, 95, 473–480.
- Brown, B., Juravsky, J., Ehrlich, R., Clark, R., Le, Q. V., Ré, C., & Mirhoseini, A. (2024). Large Language Monkeys: Scaling Inference Compute with Repeated Sampling. arXiv:2407.21787.
- Cai, T. T., & Low, M. G. (2004). An adaptation theory for nonparametric confidence intervals. *Annals of Statistics*, 32(5), 1805–1840.
- Chao, A., Gotelli, N. J., Hsieh, T. C., Sander, E. L., Ma, K. H., Colwell, R. K., & Ellison, A. M. (2014). Rarefaction and extrapolation with Hill numbers: a framework for sampling and estimation in species diversity studies. *Ecological Monographs*, 84(1), 45–67.
- Chen, L., Davis, J. Q., Hanin, B., Bailis, P., Stoica, I., Zaharia, M., & Zou, J. (2024). Are More LLM Calls All You Need? Towards the Scaling Properties of Compound AI Systems. NeurIPS 2024. arXiv:2403.02419.
- Chen, M., et al. (2021). Evaluating Large Language Models Trained on Code. arXiv:2107.03374.
- Colwell, R. K., Mao, C. X., & Chang, J. (2004). Interpolating, extrapolating, and comparing incidence-based species accumulation curves. *Ecology*, 85(10), 2717–2727.
- Colwell, R. K., Chao, A., Gotelli, N. J., Lin, S.-Y., Mao, C. X., Chazdon, R. L., & Longino, J. T. (2012). Models and estimators linking individual-based and sample-based rarefaction, extrapolation and comparison of assemblages. *Journal of Plant Ecology*, 5(1), 3–21.
- Dewasurendra, P. (2026). Extrapolation Is an Assumption: Sharp Limits for Pass@k Forecasting. Zenodo, doi:10.5281/zenodo.21698610 (first posted 30 July 2026).
- Donoho, D. L. (1994). Statistical estimation and optimal recovery. *Annals of Statistics*, 22(1), 238–270.
- Donoho, D. L., & Liu, R. C. (1991). Geometrizing rates of convergence, II and III. *Annals of Statistics*, 19(2), 633–667 and 668–701.
- Good, I. J., & Toulmin, G. H. (1956). The number of new species, and the increase in population coverage, when a sample is increased. *Biometrika*, 43(1–2), 45–63.
- Hoeffding, W. (1963). Probability inequalities for sums of bounded random variables. *JASA*, 58(301), 13–30.
- Hughes, J., Price, S., Lynch, A., Schaeffer, R., Barez, F., Koyejo, S., Sleight, H., Jones, E., Perez, E., & Sharma, M. (2024). Best-of-N Jailbreaking. arXiv:2412.03556.
- Juditsky, A. B., & Nemirovski, A. S. (2009). Nonparametric estimation by convex programming. *Annals of Statistics*, 37(5A), 2278–2300.
- Kazdan, J., Sullivan, C., Schaeffer, R., Allouah, Y., Yu, K., Levi, N., & Koyejo, S. (2025). Efficient Prediction of Pass@k Scaling in Large Language Models. arXiv:2510.05197 (author order of v2).
- Kraus, J., Vassilevski, P., & Zikatanov, L. (2012). Polynomial of best uniform approximation to 1/x and smoothing in two-level methods. *Computational Methods in Applied Mathematics*, 12(4), 448–468.
- Levi, N. (2024). A Simple Model of Inference Scaling Laws. arXiv:2410.16377.
- Massart, P. (1990). The tight constant in the Dvoretzky–Kiefer–Wolfowitz inequality. *Annals of Probability*, 18(3), 1269–1283.
- Meinardus, G. (1967). *Approximation of Functions: Theory and Numerical Methods.* Springer.
- Newman, D. J., & Rivlin, T. J. (1976). Approximation of monomials by lower degree polynomials. *Aequationes Mathematicae*, 14, 451–455.
- Orlitsky, A., Suresh, A. T., & Wu, Y. (2016). Optimal prediction of the number of unseen species. *PNAS*, 113(47), 13283–13288. (arXiv:1511.07428.)
- Polyanskiy, Y., & Wu, Y. (2019). Dualizing Le Cam's method for functional estimation, with applications to estimating the unseens. arXiv:1902.05616. (Part I, general theory, published as "Dualizing Le Cam's method for functional estimation I: General theory", *Annals of Statistics*, 54(1), 2026; the species results, including Lemma 14, are in the arXiv companion.)
- Pratt, J. W. (1961). Length of confidence intervals. *JASA*, 56(295), 549–567.
- Raghunathan, A., Valiant, G., & Zou, J. (2017). Estimating the unseen from multiple populations. ICML 2017.
- Sachdeva, S., & Vishnoi, N. K. (2014). Faster Algorithms via Approximation Theory. *Foundations and Trends in TCS*, 9(2), 125–210.
- Saibaba, A. K. (2021). Approximating monomials using Chebyshev polynomials. arXiv:2101.06818.
- Schaeffer, R., Kazdan, J., Hughes, J., Juravsky, J., Price, S., Lynch, A., Jones, E., Kirk, R., Mirhoseini, A., & Koyejo, S. (2025). How Do Large Language Monkeys Get Their Power (Laws)? ICML 2025. arXiv:2502.17578.
- Selman, B., Kautz, H. A., & Cohen, B. (1994). Noise Strategies for Improving Local Search. *Proceedings of AAAI-94*, 337–343.
- Singh, P., & Singh, P. (2026). What Fixed-Rollout pass@k Evaluations Can Identify. arXiv:2609.09245.
- Snell, C., Lee, J., Xu, K., & Kumar, A. (2024). Scaling LLM Test-Time Compute Optimally can be More Effective than Scaling Model Parameters. arXiv:2408.03314.
- Stroebl, B., Kapoor, S., & Narayanan, A. (2024). Inference Scaling fLaws: The Limits of LLM Resampling with Imperfect Verifiers. arXiv:2411.17501.
- Tian, K., Kong, W., & Valiant, G. (2017). Learning Populations of Parameters. NeurIPS 2017. arXiv:1709.02707.
- Vinayak, R. K., Kong, W., Valiant, G., & Kakade, S. M. (2019). Maximum Likelihood Estimation for Learning Populations of Parameters. ICML 2019, PMLR 97. arXiv:1902.04553.
- Wu, Y., & Yang, P. (2016). Minimax rates of entropy estimation on large alphabets via best polynomial approximation. *IEEE Trans. Inf. Theory*, 62(6), 3702–3720.
- Wu, Y., & Yang, P. (2019). Chebyshev polynomials, moment matching, and optimal estimation of the unseen. *Annals of Statistics*, 47(2), 857–883.
- Wu, Y., Sun, Z., Li, S., Welleck, S., & Yang, Y. (2024). Inference Scaling Laws: An Empirical Analysis of Compute-Optimal Inference for Problem-Solving with Language Models. arXiv:2408.00724.
- Ye, K. (2026). Variance-adaptive confidence regions for fixed-benchmark binomial mixtures, with application to LLM evaluation. arXiv:2611.21266.
