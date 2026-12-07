# Twice Is Free, Beyond Is Logarithmic: Pass@k Extrapolation as a Good–Toulmin Problem

**Target venue:** NeurIPS 2027 (main track; theory + evaluation methodology)

**Code and data:** `code/` (run instructions in `README.md`). Every number below that is not attributed to a cited source was produced by that code and is stored under `results/`. Real data are public: per-problem counts from the Large Language Monkeys release [Brown et al., 2024] and attempt-level Best-of-N jailbreaking logs [Hughes et al., 2024], both taken from the public code release of Schaeffer et al. [2025]; provenance is in Section 6.

**Revision note (r3).** The r2 paper established the rate k* = Θ(n·min{log M, n}) for the forecast horizon and computed a finite-n bracket. Reviewers pointed out that the "log" phase transition is known for binomial mixtures [Tian, Kong & Valiant 2017; Vinayak et al. 2019], that the scale collapse in s = k/n was a numerical observation, and that the bracket's two ends diverged at large M. This version adds three results. (1) **Theorem 6** proves the scale collapse: as n → ∞ at fixed s = k/n, the finite-task problem converges to a Poisson-mixture problem (estimate one minus the Laplace transform of the mixing law at s), and both ends of the bracket converge to n-free limits. (2) **Proposition 7** identifies an **elbow at k = 2n**: up to twice the sampled budget, pass@k is estimable at the parametric rate M^{−1/2} with a closed-form Good–Toulmin-type estimator; beyond 2n, computed minimax bounds up to M = 10¹⁰ decay with exponents close to 1/s rather than 1/2. This is the evaluation counterpart of the Polyanskiy–Wu rate for Fisher's species problem. (3) A **grader false-positive sensitivity analysis** of the frontier-model data. Weak or over-read claims from r2 are corrected or removed. A point-by-point response is in `reviews/response_r3.md`.

---

## Abstract

How much more can test-time compute buy? In practice the answer is an extrapolation: draw n rollouts on each of M tasks, then read pass@k off a fitted curve at k ≫ n. We ask how far such an evaluation can see when nothing is assumed about the distribution F of per-task success probabilities. We show that pass@k extrapolation is, in the limit of many rollouts, exactly a Good–Toulmin problem with a known number of species: pass@(sn) tends to one minus the Laplace transform at s of the law of λ = np, and the counts tend to a Poisson mixture. **Theorem 6** makes this precise. As n → ∞ at fixed s = k/n, every lower bound and every certified linear interval for the finite-task problem converges to its Poisson counterpart. This proves the "scale collapse" observed numerically in earlier work: the minimax half-width depends on (n, k) asymptotically only through s.

The limit problem has a sharp structure. **Up to twice the sampled budget, extrapolation is free.** For k ≤ 2n in the limit, and k < 2n at finite n with an explicit O(1/n) bias, the statistic 1 − (1 − k/n)^X is an assumption-free estimator with error O(M^{−1/2}) (Proposition 7). **Beyond 2n the rate breaks.** Rigorous computed lower and upper bounds for the limit problem, over M = 10² to 10¹⁰, decay with local exponents close to 1/s, not 1/2. This matches the Polyanskiy–Wu rate n^{−min{1/(r+1), 1/2}} for Fisher's species problem, with s = r + 1, and we state it as a conjecture. For a fixed precision δ the certifiable horizon is Θ(log M) multiples of n (Theorem 5). In the limit, at ±0.02 each tenfold increase in M adds about 0.9 (achieved) to 1.3 (impossibility bound) multiples of n, and for M from 10⁶ to 10¹⁰ the two ends stay within a factor of 1.7 of each other.

On public Best-of-N jailbreaking logs for nine frontier and defended models (159 prompts, first-success runs to 10⁴ attempts), 49–100% of prompts with no success in 60 attempts were broken later for eight of the nine models (5% for the ninth, Cygnet). Power-law forecasts from 60 attempts understated the attack success rate at 10⁴ attempts for all nine models. This remains true, with every bootstrap interval below zero, after a worst-case correction for the human-graded false-positive rates reported by Hughes et al. Beta-binomial forecasts understated it for six of nine models after correction (five significantly). On Large Language Monkeys (Pythia/MATH) and BoN, the free-zone estimator's 95% intervals covered the truth in all 1,535 cells with k < 2n. Its point error was close to a well-fitted beta-binomial (MAE 0.027 vs 0.023 on MATH). Beyond 2n, parametric errors doubled (s = 4) and tripled (s = 16).

## 中文摘要

"推理时计算还能带来多大提升"在实践中靠外推回答：在 M 个任务上每题采样 n 次，再从拟合曲线上读出 k ≫ n 处的 pass@k。本文研究在不对任务成功概率分布 F 作任何假设时，这种评测最远能"看"到哪里。我们证明：在每题采样数很大的极限下，pass@k 外推恰好是一个"物种数已知"的 Good–Toulmin 问题——pass@(sn) 趋于 λ = np 的分布在 s 处的拉普拉斯变换的补，计数趋于泊松混合。**定理 6** 严格给出这一点：当 n → ∞ 且 s = k/n 固定时，有限任务问题的每个下界和每个可认证线性区间都收敛到其泊松极限对应物。这证明了此前仅在数值上观察到的"尺度坍缩"：极小极大半宽渐近地只通过 s 依赖于 (n, k)。

极限问题有清晰的结构。**两倍以内的外推是免费的**：在极限下 k ≤ 2n 时（有限 n 时为 k < 2n，偏差为显式的 O(1/n)），统计量 1 − (1 − k/n)^X 是无假设估计量，误差为 O(M^{−1/2})（命题 7）。**超过 2n 后速率断裂**：对极限问题在 M = 10² 到 10¹⁰ 上计算的严格上下界，其局部指数接近 1/s 而非 1/2。这与 Polyanskiy–Wu 关于 Fisher 物种问题的速率 n^{−min{1/(r+1), 1/2}}（s = r + 1）一致，我们将其作为猜想陈述。对固定精度 δ，可认证视界为 Θ(log M) 个 n（定理 5）。在极限下、精度 ±0.02 时，M 每增大十倍，视界增加约 0.9 个 n（可达）到 1.3 个 n（不可能界），且在 M 从 10⁶ 到 10¹⁰ 的范围内两端相差不超过 1.7 倍。

在九个前沿及防御模型的公开 Best-of-N 越狱日志上（159 个提示，首次成功运行最多 10⁴ 次尝试），八个模型中前 60 次无一成功的提示有 49–100% 后来被攻破（第九个模型 Cygnet 为 5%）。基于前 60 次尝试的幂律预测对全部九个模型都低估了 10⁴ 次时的攻击成功率；按 Hughes 等报告的人工复核假阳性率做最坏情形修正后依然如此，且全部自助法区间都在零以下。修正后，beta-二项预测对九个模型中的六个仍为低估（五个显著）。在 Large Language Monkeys（Pythia/MATH）和 BoN 数据上，免费区估计量在全部 1,535 个 k < 2n 的格点上 95% 区间都覆盖了真值，其点误差与拟合良好的 beta-二项模型相近（MATH 上 MAE 0.027 对 0.023）；超过 2n 后，参数模型误差在 s = 4 时翻倍，在 s = 16 时增至三倍。

---

## 1 Introduction

Test-time compute (TTC) means spending more inference computation per query: many samples plus a verifier, majority voting, or longer reasoning. Repeated sampling lifts SWE-bench Lite solve rates from 15.9% with one sample to 56% with 250 samples [Brown et al., 2024]. Compute-optimal allocation of test-time compute can beat a 14× larger model on prompts of moderate difficulty [Snell et al., 2024]. Best-of-N jailbreaking reaches attack success rates of 89% on GPT-4o and 78% on Claude 3.5 Sonnet with 10,000 augmented prompts [Hughes et al., 2024]. The question this project asks is *how much more improvement test-time compute can still deliver.*

In practice that question is answered by **extrapolating a measured scaling curve**. An evaluation draws n rollouts on each of M tasks, estimates pass@k for k ≤ n with the unbiased estimator of Chen et al. [2021], fits a functional form, and reads off k ≫ n. Brown et al. [2024] and Hughes et al. [2024] fit power laws. Schaeffer et al. [2025] explain aggregate power laws through heavy-tailed per-task difficulty. Kazdan et al. [2025] fit a beta-binomial model. Levi [2024] gives a Beta-distribution model. Singh & Singh [2026] showed that such extrapolations are not identified without assumptions. Ye [2026] gives simultaneous confidence regions and notes that for k ≫ n the data support only lower bounds.

Non-identification says a forecast *can* be wrong. It does not say *how far* an evaluation can see as a function of n, M and the precision, or where the boundary between safe and unsafe extrapolation lies. This paper gives that map.

**The answer in one picture.** Write s = k/n for the extrapolation ratio.
- **s ≤ 1:** pass@k has an unbiased bounded estimator [Chen et al., 2021]; error ~ M^{−1/2}.
- **1 < s < 2 (new):** still essentially free. The statistic Z = 1 − (1 − s)^X is bounded in [0, s] and has bias at most b_n(k) → 0, e.g. ≤ 0.0021 for n = 64 and s ≤ 1.9. The error is ~ M^{−1/2} (Proposition 7).
- **s > 2:** the rate breaks. In the n → ∞ limit, computed rigorous upper and lower bounds decay with local exponents close to 1/s (Fig. 4): within 0.003 of it for 2.5 ≤ s ≤ 5, and above it for s ≥ 6 (upper-bound slopes by 3–21%, lower-bound slopes by 18–36%), still decreasing in M. Inverting M^{−1/s} = δ gives a horizon of order log M / log(1/δ). The rate part of this is a theorem: k*_δ = Θ(n·min{log M, n}) (Theorem 5).
- **Everywhere, n enters only through s,** in the limit n → ∞ (Theorem 6).

**Why the elbow is at 2n.** As n → ∞ with λ = np, the counts become Poisson(λ) and pass@(sn) becomes 1 − e^{−sλ}. In the Poisson model E[(1 − u)^Y] = e^{−uλ}, and (1 − u)^Y is bounded exactly when u ∈ [0, 2]. This is the same mechanism that makes the Good–Toulmin estimator of unseen species unbiased and stable for extrapolation ratios t ≤ 1 and unstable beyond [Good & Toulmin, 1956; Orlitsky, Suresh & Wu, 2016]. Here the total ratio is s = 1 + t. Polyanskiy & Wu [2019] proved that the optimal error for Fisher's species problem with ratio r is Θ̃(n^{−min{1/(r+1), 1/2}}). Our computations show the same exponent, with s in place of r + 1, for pass@k.

**Contributions.**
1. *Theorem 6 (Poisson limit).* Lower bounds and certified linear intervals for the finite-task problem converge to those of a Poisson-mixture problem with explicit error terms. This proves that the computed bracket collapses onto a function of s alone (the reviewers' open question). The proof uses Barbour–Hall Poisson approximation.
2. *Proposition 7 and the elbow conjecture.* (i) k ≤ 2n is estimable at the parametric rate, with an explicit estimator, an explicit bias bound at finite n, and a proof. (ii) For s > 2, a block-type estimator achieves the exponent 1/(2 + 1.77s), and the Theorem 5 converse rules out any fixed precision once s ≳ log M. (iii) Rigorous computed bounds for 11 values of s and M up to 10¹⁰ place the exponent close to 1/s. We conjecture that it equals min{1/2, 1/s}.
3. *Theorem 5 (from r2, repositioned).* k*_δ = Θ(n·min{log M, n}). We now state precisely how it relates to the t ≍ log N transition of Tian, Kong & Valiant [2017] and Vinayak et al. [2019] (Section 2): their Wasserstein guarantees, combined with the Lipschitz constant k of pass@k, give only k ≲ δn.
4. *Evidence on frontier-model data with ground truth*, now with a grader false-positive sensitivity analysis. Also a test of the free zone on two real data sets.

**What is known and what is new.** Lemma 1, Corollaries 1–2 and Proposition 3 are applications of known approximation theory. Proposition 4 is an instance of modulus-of-continuity theory [Donoho & Liu 1991; Donoho 1994; Juditsky & Nemirovski 2009]. Theorem 5 transfers a known phase-transition phenomenon to the pass@k functional (Section 2 gives the precise relation). New are Theorem 6, Proposition 7(ii)–(iii), the binomial free-zone estimator with its bias bound (Proposition 7(i)), the elbow computations, the Poisson-limit horizon table, and the empirical analyses.

## 2 Related Work

**Inference-time scaling.** Brown et al. [2024] showed that coverage grows log-linearly in samples over four orders of magnitude. Snell et al. [2024] studied compute-optimal test-time allocation. Wu et al. [2024] and Chen et al. [2024] studied voting. Schaeffer et al. [2025] derived aggregate power laws from heavy-tailed single-attempt success probabilities. Levi [2024] used a Beta model. Kazdan et al. [2025] fit a beta-binomial model with dynamic sampling. Hughes et al. [2024] forecast Best-of-N jailbreaking with power laws. All impose parametric or tail assumptions.

**Inference for pass@k.** Singh & Singh [2026] proved non-identification beyond n moments and computed sharp population identified intervals. Ye [2026] builds variance-adaptive confidence regions for fixed-benchmark binomial mixtures that hold simultaneously for bounded functionals. Ye proves that the *identification part* of their width is first-order worst-case optimal as the number of tasks m → ∞ (the population width 2E_n, our Lemma 1). Ye also notes that for pass@k with k ≫ n the data support only lower bounds. (We read these statements in the arXiv text of Ye [2026]; we could not download the code.) Our results concern the complementary *finite-M* regime, where the minimax width is much larger than 2E_n. Our lower bounds bind every procedure with uniform coverage, including Ye's regions.

**Learning populations of coin biases.** Tian, Kong & Valiant [2017] and Vinayak, Kong, Valiant & Kakade [2019] study exactly our sampling model (N coins, t flips each) and estimate the *mixing law* in Wasserstein-1 distance. They prove a phase transition at t ≍ log N: error Θ(1/t) below it and Θ(1/√(t log N)) above it. Raghunathan, Valiant & Zou [2017] consider related multiple-population settings. The min{log M, n} in Theorem 5 is the same moment-counting phenomenon, so the *existence* of a log M barrier is not new. What a W1 guarantee implies for pass@k is weak, though. pass@k has Lipschitz constant k on [0,1], so a plug-in estimate with W1 error ε gives |error| ≤ kε. With ε ≍ 1/n this yields k ≲ δn, i.e. *no* extrapolation beyond s = δ. The pass@k-specific analysis, the n·L structure of the block estimator, the elbow at s = 2 and the Poisson limit are not consequences of these results.

**Unseen species and their rates.** Good & Toulmin [1956] predicted the number of new species in an enlarged sample. Their estimator is unbiased for extrapolation ratio t ≤ 1 and unstable beyond. Orlitsky, Suresh & Wu [2016] showed that smoothed versions extrapolate to t ∝ log n and that this is optimal. Polyanskiy & Wu [2019] dualized Le Cam's method. For Fisher's species problem they obtained the optimal error Θ̃(n^{−min{1/(r+1), 1/2}}), i.e. an "elbow" from parametric to nonparametric rates at r = 1. Our Poisson-limit problem (estimate 1 − E_G e^{−sλ} from M Poisson-mixture draws, M known) is a known-population-size relative of that problem. Proposition 7 and our computations exhibit the analogous elbow at s = 2. In ecology, *sample-based (incidence) rarefaction and extrapolation* [Colwell et al., 2012; Chao et al., 2014] extrapolates the fraction of species detected in T + t sampling units, with the practical advice to extrapolate at most about 2–3 times the reference sample. Our s ≤ 2 free zone gives that rule a precise meaning in the known-M binomial setting.

**Modulus of continuity.** Donoho & Liu [1991], Donoho [1994], Cai & Low [2004], Juditsky & Nemirovski [2009] and Polyanskiy & Wu [2019] relate minimax risks and confidence-interval lengths for linear functionals to a modulus of continuity. Proposition 4 is an instance with constants we compute. Pratt's [1961] identity gives expected interval length.

**Approximation tools.** We use Newman & Rivlin [1976] (restated by Saibaba [2021]), Sachdeva & Vishnoi [2014], Chebyshev's best approximation of 1/(x − a) [Meinardus 1967; Kraus, Vassilevski & Zikatanov 2012], and the Barbour–Hall [1984] Poisson approximation bound.

**Imperfect verifiers.** Stroebl, Kapoor & Narayanan [2024] showed that verifier false positives impose a resampling ceiling.

## 3 Setup

Tasks i = 1, …, M have latent per-rollout success probabilities p_i drawn i.i.d. from an unknown law F on [0,1]. We note which results also hold for fixed tasks. An evaluation draws n i.i.d. rollouts per task and records X_i ~ Bin(n, p_i). The count law is π_F(x) = ∫ b_{n,x}(p) dF(p), with b_{n,x}(p) = C(n,x)p^x(1−p)^{n−x}. A TTC functional is θ_g(F) = E_F[g(p)]; the main target is pass@k, g(p) = 1 − (1−p)^k. E_n(g) is the best uniform approximation error of g by polynomials of degree ≤ n on [0,1].

**Finite-task minimax half-width.** R*(n, k, M) is the smallest worst-case (over F) expected half-width of any confidence procedure whose coverage of pass@k is at least 1 − ε = 0.95 for **every** F. The **forecast horizon** is k*_δ(n, M) = max{k : R*(n, k, M) ≤ δ}. The **extrapolation ratio** is s = k/n.

**Poisson limit problem.** For a law G on [0, ∞) of λ, observe M i.i.d. draws Y_i from the Poisson mixture π^P_G(y) = ∫ e^{−λ}λ^y/y! dG(λ), with M known, and estimate θ_s(G) = 1 − ∫ e^{−sλ} dG(λ), one minus the Laplace transform of G at s. R*_P(s, M) is its minimax 95% half-width. If G is the law of np, then pass@(sn)(F) → θ_s(G) and Bin(n, p) → Poisson(np).

## 4 Population Limits (known tools applied to TTC functionals)

**Lemma 1 (worst-case width = 2E_n; classical [Wu & Yang 2016, 2019]).** For continuous g and every count law π, diam I_n(g; π) ≤ 2E_n(g), with equality in the worst case over π. LP values agree with 2E_n to 5 digits (`results/theory_duality_check.json`).

**Corollary 1 (pass@∞ is never certifiable).** E_n(1{p>0}) = 1/2. For any F there is G with arbitrarily close count law and pass@∞(G) = 1. No finite-sample procedure can certify an upper bound below 1.

**Corollary 2 (n² population horizon; via Newman–Rivlin).** For k > n, ρ_{2k,2n}/(4e) ≤ E_n(1−(1−p)^k) ≤ min{ρ_{2k,2n}, 2e^{−n²/k}}, with ρ_{N,m} = P(|S_N| > m) for a simple random walk. (Proof: p → 1−p, y = z², then Newman–Rivlin [1976, Thm 2] and Sachdeva–Vishnoi [2014, Thm 3.2].) Numerically E_n/ρ ∈ [0.521, 1.00004] over 73 cells (`results/theory_checks.json`). The population width is ≤ δ whenever k ≤ n²/ln(4/δ).

**Proposition 3 (verifier-limited ceiling; via Chebyshev's 1/(x−c)).** For 0 < q < t ≤ 1, E_n(tp/(tp + q(1−p))) = ½r^n with r = (√t − √q)/(√t + √q). **Corollary 3:** certifying the resampling ceiling to width δ needs n ≈ ½√(t/q)·ln(1/δ). Halving the false-positive rate raises the ceiling but multiplies the required depth by √2. LP values agree within 0.33% (`results/theory_En.csv`).

![Figure 1](results/fig_theory.png)
*Figure 1. Population worst-case width 2E_n(g) for pass@k (against n²/k), binary majority@k and the verifier ceiling (t = 0.9). Values below ~10⁻⁷ reflect the LP tolerance floor.*

## 5 Finite-Task Theory

### 5.1 A modulus bracket (an instance of Donoho–Liu / Juditsky–Nemirovski theory)

Let BC(P, Q) = Σ_x √(P(x)Q(x)) and ω(η) = sup{θ(G) − θ(F) : 1 − BC(π_F, π_G) ≤ η}.

**Proposition 4 (minimax bracket).** Let ε = 0.05.
(a) For h ∈ ℝ^{n+1} and α > 0, the interval [θ̂ − t₊, θ̂ + t₋], θ̂ = M⁻¹Σ_i h[X_i], with t₊ = sup_F[α ln E_F e^{h[X]/α} − θ(F)] + α ln(2/ε)/M (t₋ symmetric), has coverage ≥ 1 − ε for every F and for fixed non-identical tasks; inf over (h, α) of t₊ + t₋ is ω(1 − (ε/2)^{1/M}).
(b) For every pair (F, G), Pratt's identity with TV(π_F^{⊗M}, π_G^{⊗M}) ≤ √(1 − BC^{2M}) gives a lower bound on the worst-case expected half-width of any procedure valid for all F.

This is modulus theory [Donoho & Liu 1991; Donoho 1994; Juditsky & Nemirovski 2009] specialised to our model; we claim only the instantiation and computation (proofs as in r2). **R_lo** is the Pratt bound evaluated exactly for second-order-cone-optimal pairs of grid laws, so it is rigorous. **R_up** is the better of the Chernoff interval of (a) (searched over directions, re-verified on a 280,000-point grid with a Lipschitz slack) and the block estimator of Theorem 5(a) (`exp_minimax.py`, `exp_horizon_law.py`).

### 5.2 The rate: depth is linear, breadth is logarithmic (Theorem 5)

**Theorem 5 (forecast horizon).** Let ε = 0.05.

(a) *Achievability (block estimator).* For an integer 0 ≤ L ≤ n − 1 let b = ⌊n/(L+1)⌋ and k = qb + r with 0 ≤ r < b. Let Q(w) = Σ_{j≤L} c_j w^j be the best uniform degree-L approximation of w^q on [0,1], with error E = E_L(w^q). Put Z(X) = 1 − Σ_j c_j U_{r+jb}(X), with U_m(X) = C(n−X, m)/C(n, m). Then M⁻¹Σ_i Z(X_i) ± (E + S√(2 ln(2/ε)/M)), S = Σ_j |c_j|, has coverage ≥ 1 − ε for every F and for fixed tasks. Moreover E ≤ 2e^{−L²/q} and S ≤ 2.42(1+E)(3+2√2)^L. Hence, if L_δ(M) := ⌊ln(δ√M/19.7)/ln(3+2√2)⌋ ≥ 1 and L := min(L_δ(M), n−1), then k*_δ(n, M) ≥ ⌊n/(L+1)⌋·⌊L²/ln(4/δ)⌋. The condition L_δ ≥ 1 requires **M ≥ (115/δ)²** (3.3 × 10⁷ at δ = 0.02). Below that the explicit statement is vacuous, and the numerical bracket is what applies.

(b) *Converse.* Let μ > 0 with η_μ := max_{c>0}(1 − e^{−c} − 2c/μ)/(2 + 2c/μ) > 0 (η₆ = 0.128). For integers L ≥ 1 and k ≥ μL², R*(n, k, M) ≥ η_μ(1 − 2ε − Mτ), with τ = Σ_{m=L+1}^{n} C(n,m)(2μL²/k)^m. In particular, with μ = 6 and γ = 120: whenever k ≥ 120·n·L (which implies k ≥ 6L² because L ≤ n) and L + 1 ≥ ln(4M)/1.2, every 95% procedure has worst-case expected half-width ≥ 0.083.

(c) *Rate.* For fixed δ < 0.083, k*_δ(n, M) = Θ(n·min{log M, n}).

*Proof.* As in r2; the reviewer checked it line by line. (a) U_m is unbiased for (1−p)^m with 0 ≤ U_m ≤ 1. The bias is (1−p)^r|Q(w) − w^q| ≤ E. Hoeffding's inequality gives the deviation term. Then the Sachdeva–Vishnoi bound applies via y = z², and the Chebyshev-coefficient bound gives S. (b) Moment-matching measures σ± of order L for f(t) = (1 − μL²t/k)^k, pushed to [0, μL²/k], give TV ≤ τ and |Δθ| = 2E_L(f). Markov's inequality gives E_L(f) ≥ η_μ. Two-point coverage gives the bound. ∎ Numerical checks: `exp_theorem5.py` (`results/theorem5_checks.json`, regenerated in r3 with the corrected `SV_bound` = 2e^{−L²/q}).

The explicit constants are far from sharp: the explicit converse needs k/n ≈ 960 at n = 256, M = 10⁶, while the computed bound already rules out ±0.02 beyond k/n ≈ 6. The rest of this section supplies the sharp structure.

### 5.3 The Poisson limit: why only s = k/n matters (Theorem 6)

For a law G on [0, ∞) and n ≥ 1, let G^{(n)} be the law of min(λ/n, 1). The Barbour–Hall [1984] bound gives TV(Bin(n, p), Poisson(np)) ≤ p for p ∈ [0, 1], so for G on [0, Λ],

  TV(π_{G^{(n)}}, π^P_G) ≤ Λ/n,  and |pass@⌊sn⌋(G^{(n)}) − θ_s(G)| ≤ ζ_n(s, Λ) := sup_{λ≤Λ}|(1 − λ/n)^{⌊sn⌋} − e^{−sλ}| = O(1/n).   (★)

**Theorem 6 (Poisson limit).** Fix s > 0, M and ε.

(a) *Lower bounds converge.* Let LB_P(G₀, G₁; ε′) be the Pratt lower bound of Proposition 4(b), computed in the Poisson experiment for a pair of laws on [0, Λ] at coverage level 1 − ε′. Let LB_n be the same bound computed in the binomial experiment for the pair (G₀^{(n)}, G₁^{(n)}) and target pass@⌊sn⌋. Then

  R*(n, ⌊sn⌋, M; ε) ≥ LB_n ≥ LB_P(G₀, G₁; ε + 2MΛ/n) − ζ_n(s, Λ).

Hence liminf_{n→∞} R*(n, ⌊sn⌋, M) ≥ R_lo^P(s, M) := sup over pairs of LB_P.

(b) *Certified linear intervals converge.* Let h(y) = Σ_j c_j(1 − u_j)^y with finitely many u_j ∈ [0, 2). Apply the same estimator, θ̂ = 1 − M⁻¹Σ_i h(X_i), to binomial counts. Its Hoeffding interval has half-width b_n + R_h√(ln(2/ε)/(2M)), where R_h = max − min of h on {0, …, n} is at most its range on ℕ, and b_n = sup_p |Σ_j c_j(1 − pu_j)^n − (1−p)^{⌊sn⌋}| → b_P = sup_λ |Σ_j c_j e^{−u_jλ} − e^{−sλ}|. Hence limsup_{n→∞} R*(n, ⌊sn⌋, M) ≤ R_up^P(s, M), the best Poisson half-width over such h.

(c) *Scale collapse.* Consequently both ends of the bracket converge, as n → ∞ at fixed s, to functions of (s, M) alone.

*Proof.* (a) R* ≥ LB_n because Proposition 4(b) holds for every pair. In the Pratt integral, TV between M-fold products of binomial mixtures is at most the Poisson value plus 2MΛ/n, by (★) and the triangle inequality applied to the two endpoints of each path. The functional gap Δθ shrinks by at most 2ζ_n, and the half-length carries a factor ≤ ½. (b) Split p ≤ n^{−2/3} and p > n^{−2/3}. On the first piece, |n ln(1 − pu) + npu| ≤ np²u² ≤ 4n^{−1/3}, |sn ln(1−p) + snp| ≤ 2sn^{−1/3}, and |e^a − e^b| ≤ |a − b| for a, b ≤ 0. So each term converges uniformly to its Poisson counterpart at λ = np. On the second piece, |1 − pu|^n ≤ max(e^{−un^{1/3}}, (u − 1)^n) for u ∈ (0, 2), which vanishes uniformly (the u = 0 term is constant), and (1−p)^{⌊sn⌋} ≤ e^{−s n^{1/3}+s}. These limits equal the Poisson values at λ → ∞, which are included in the Poisson supremum. Replacing sn by ⌊sn⌋ changes (1−p)^{sn} by at most p. Hoeffding's inequality needs only the range. (c) follows from (a) and (b). ∎

*Remarks.* The O(M/n) term in (a) makes the theorem a limit statement: it says nothing quantitative at n = 64, M = 10⁶. Numerically, convergence is much faster than the bound suggests (below). Theorem 6 also gives the Poisson form of Theorem 5. Running the proof of 5(b) with Poisson counts replaces C(n,m) by 1/m!, with the same bound τ ≤ Σ_{m>L}(2μL²/s)^m/m!. So in the limit R*_P(s, M) ≥ 0.083 whenever s ≥ 120L and L + 1 ≥ ln(4M)/1.2, and the limit horizon is s*_δ(M) = Θ(log M) with no n-cap.

**Numerical check (`exp_poisson.py`).** We computed R_lo^P with the Proposition-4 machinery: laws on 251 λ-points in [0, 10] and counts 0–44 plus a tail bin, whose effect on 1 − BC is bounded by 4.8 × 10⁻¹⁶ and added. We computed R_up^P with LP-optimised linear estimators h(y) = Σ_j c_j(1 − u_j)^y, u_j ∈ {0, 0.065, …, 1.95}, re-evaluated rigorously on a 2 × 10⁶-point Chebyshev grid with Bernstein-inequality and floating-point slack. The grid has s ∈ {1, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 12, 16} and M ∈ {10², …, 10¹⁰} (99 cells). The Poisson bracket ratio R_up^P/R_lo^P is between 2.0 and 5.4 (median 2.9). For s ≤ 2 the upper bound is the closed-form estimator of Proposition 7(i). The finite-n lower bounds of grid (ii) approach R_lo^P from above as n grows (Fig. 4, right). At M ≤ 10⁶ the ratio R_lo(n)/R_lo^P is never below 1 and is at most 1.04 for n = 128, 1.08 for n = 64 and 1.37 for n = 16 (`results/poisson_bounds.csv`, `results/horizon_law_bounds_merged.csv`). At M = 10⁸ the finite-n lower bounds for n ≥ 32 fall *below* the Poisson value in several cells, although the theorem's O(M/n) term does not let us transfer R_lo^P to finite n there. We read this as numerical weakness of the finite-n SOCP at η ~ 10⁻⁸, which is also where the r2 bracket was widest. It is the likely source of the r2 observation that the two ends of the finite-n bracket diverge at M = 10⁸ (reviewer M4).

### 5.4 The elbow at k = 2n

**Proposition 7 (free zone).**
(i) *Poisson limit.* For 0 < s ≤ 2, Z = 1 − (1 − s)^Y is unbiased for θ_s, and (1 − s)^Y ∈ [−(s−1)⁺, 1]. Hence R*_P(s, M) ≤ max(1, s)√(ln(2/ε)/(2M)), and R*_P(s, M) ≍ M^{−1/2}: the lower bound c/√M holds for every s > 0 by a two-point argument.
(ii) *Finite n.* For n < k < 2n and s = k/n, Z = 1 − (1 − s)^X takes values in [0, s], and |E_p Z − pass@k(p)| ≤ b_n(k) := sup_p |(1 − ps)^n − (1 − p)^k|. As n → ∞ at fixed s < 2, b_n → 0 (proof of Theorem 6(b) with a single term u = s). So M⁻¹Σ_i Z_i ± (b_n(k) + s√(ln(2/ε)/(2M))) is a 95% interval valid for every F and for fixed tasks. Computed values (`exp_elbow_data.py`, fine grid plus Lipschitz slack):

| n | s = 1.25 | 1.5 | 1.75 | 1.9 |
|---|---|---|---|---|
| 16 | 0.0035 | 0.0059 | 0.0100 | 0.118 |
| 32 | 0.0017 | 0.0029 | 0.0037 | 0.043 |
| 64 | 0.0009 | 0.0015 | 0.0019 | 0.0021 |
| 128 | 0.0005 | 0.0008 | 0.0010 | 0.0011 |

The bias has an O(1/n) part from p ≈ 1/(ns) and an (s − 1)^n part from p ≈ 1. The latter dominates at s = 1.9 for n ≤ 32. Exactly at s = 2 the finite-n bias is 1 (p = 1), so the finite-n free zone is k < 2n, closing up as n grows.
(iii) *Beyond 2n, achievability.* For s > 2 and an integer L, let q = ⌈sL/2⌉ and u_j = js/q ≤ 2 for j ≤ L. Approximate w^q (w = e^{−sλ/q}) by its best degree-L polynomial, as in Theorem 5(a). The resulting Poisson estimator has bias ≤ 2e^{−L²/q} and range ≤ 2·2.42(1+E)(3+2√2)^L. Choosing L ≍ ln M/(4/s + 2 ln(3+2√2)) gives R*_P(s, M) ≤ C·M^{−1/(2+1.763s)}·polylog. *Converse:* by the Poisson form of Theorem 5(b), no fixed precision below 0.083 is attainable once s ≥ 120⌈ln(4M)/1.2⌉.

*Proof.* (i) E(1 − u)^Y = e^{−uλ} is the Poisson probability generating function at 1 − u. (ii) E_p(1 − s)^X = (1 − ps)^n; the bound is the definition of b_n, and its convergence is shown in the proof of Theorem 6(b). (iii) E_L(w^q) ≤ 2e^{−L²/q} [Sachdeva & Vishnoi 2014] and the coefficient bound of Theorem 5(a). Balancing 2e^{−2L/s} against (3+2√2)^L M^{−1/2} gives the exponent. ∎

Proposition 7(i) is the pass@k analogue of the fact that the Good–Toulmin estimator is unbiased with bounded terms for t ≤ 1 [Good & Toulmin 1956], with s = 1 + t. The proven exponents for s > 2 are 1/(2 + 1.763s) from above and "eventually 0" from below. The truth lies between, and our computations locate it.

**Conjecture (elbow).** R*_P(s, M) = M^{−min{1/2, 1/s}+o(1)}.

*Evidence (Fig. 4, `results/poisson_exponents.csv`).* For each s we fitted the slope of log R_lo^P and log R_up^P against log M over M ∈ [10⁸, 10¹⁰]. By definition the local exponent of R*_P lies between the two slopes up to the change in the bracket ratio, which is small (ratio 2.0–5.4 across all 99 cells). For s ≤ 2 both slopes are 0.50. For s > 2:

| s | 2.5 | 3 | 4 | 5 | 6 | 8 | 12 | 16 |
|---|---|---|---|---|---|---|---|---|
| slope of R_lo^P | 0.427 | 0.364 | 0.282 | 0.230 | 0.197 | 0.153 | 0.108 | 0.085 |
| slope of R_up^P | 0.366 | 0.325 | 0.253 | 0.202 | 0.172 | 0.132 | 0.096 | 0.076 |
| 1/s | 0.400 | 0.333 | 0.250 | 0.200 | 0.167 | 0.125 | 0.083 | 0.063 |

For 2.5 ≤ s ≤ 5, 1/s lies inside or within 0.003 of the slope bracket. For s ≥ 6 both slopes exceed 1/s (the upper-bound slope by 3–21%, the lower-bound slope by 18–36%), and they decrease toward 1/s as M grows (e.g. s = 16: upper slopes 0.090, 0.085, 0.080, 0.076 over windows starting at 10², 10⁴, 10⁶, 10⁸). This is consistent with logarithmic factors such as those hidden in the Θ̃ of Polyanskiy & Wu. A proof of the lower half of the conjecture would likely need the complex-analytic χ²-modulus bounds Polyanskiy & Wu use for the species problem. We have not done this.

*Practical reading.* If the error at ratio s > 2 is about M^{−1/s}, then reaching precision δ needs M ≈ δ^{−s}: **each additional multiple of n beyond 2n multiplies the number of tasks needed by 1/δ.** At ±0.02 that is a factor of 50 per extra n of extrapolation.

### 5.5 Computed horizons, finite n and the Poisson limit

*Table 2. Forecast horizon k*/n at 95% half-width δ: achieved (R_up ≤ δ) / impossible beyond (R_lo > δ), log-interpolated in s. Finite n from `results/horizon_law_table.csv` (unchanged from r2). Column "n → ∞" from `results/poisson_horizon.csv`.*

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

\* Finite-n lower bounds at M = 10⁸ are numerically weak (Section 5.3); the Poisson column is the better guide there.

Four regularities.
1. *Scale collapse.* For M ≤ 10⁶ the n = 64–128 entries match the n → ∞ column to within 0.4 in s (within 0.2 at δ = 0.02).
2. *Growth with M.* In the limit, each tenfold increase in M adds about 0.9 multiples of n to the achieved ±0.02 horizon (2.8 → 7.2 from 10⁵ to 10¹⁰) and 1.3 to the impossibility horizon (4.8 → 11.3). The ratio of the two ends is 1.68 at M = 10⁶ and 1.57–1.61 from 10⁷ to 10¹⁰, so in the limit the bracket does not diverge with M. In r2 we wrote "1.2–2.4 multiples of n per decade", which held only for n ≥ 64 and some decades (reviewer m2). At finite n = 16 the impossibility horizon grows by about 1.0n per decade, and the fitted slopes are 1.1 (n = 16) and 1.8–2.0 (n ≥ 32, inflated by the weak M = 10⁸ cells).
3. *Benchmark scale.* At M = 128–240, ±0.05 is impossible beyond k ≈ 1.1n uniformly over F, and ±0.02 is impossible even at k = n for n = 16.
4. *The free zone is visible.* At ±0.02, s = 2 is achievable once M ≥ 1.8 × 10⁴, from Proposition 7(i): 2√(ln 40/(2M)) ≤ 0.02.

![Figure 2](results/fig_horizon.png)
*Figure 2. Finite-n minimax 95% half-width bracket against s = k/n at M = 10⁴ and 10⁶ for n = 8–128 (curves for n ≥ 16 nearly coincide), and horizon k*/n at ±0.02 against M.*

![Figure 4](results/fig_elbow.png)
*Figure 4. Left: Poisson-limit bracket (n → ∞) against M for s = 1–16; solid achieved, dashed rigorous lower bound. Middle: local exponents −d log R/d log M over M = 10⁸–10¹⁰ against s, with min(1/2, 1/s); the elbow is at s = 2. Right: finite-n lower bound divided by its Poisson limit at s = 4.*

## 6 Experiments

### 6.1 Controlled test beds (summary; unchanged from r1/r2)

*Synthetic laws* (`exp_synthetic.py`, `exp_baselines.py`): two laws, 30% unsolvable vs 30% hidden-solvable at p = 10⁻³, are nearly indistinguishable at n = 16 but differ by 0.19 in pass@1024. BIC selects the zero-inflated beta-binomial (ZIBB) in all 20 fits under the first law (correct) and in 19 of 20 under the second (bias −0.167). The beta-binomial parametric-bootstrap interval covers only 84–88% at M = 5,000 even when well specified.

*WalkSAT* with exactly known ceilings (MiniSat labels): 3 configurations × 240 random 3-SAT instances × 10,000 runs. From n = 16 the beta-binomial overestimates pass@1000 by +0.11 to +0.29. The box interval covered in all 720 two-sided cells.

*Capped first-success design.* Running each task until its first success, capped at D, gives unbiased indicators 1{T_i ≤ k} for all k ≤ D and a DKW band, valid simultaneously, with half-width √(ln(2/ε)/(2M)). On WalkSAT with D = 1,000 (expected cost 413/451/162 rollouts per task), a budget-matched fixed-n evaluation certifying pass@1000 with the block estimator has half-widths 2.1–12.4× the DKW band (`exp_capped_fair.py`, rerun in r3 with the rounding-corrected block bias). This compares against our best *certified* fixed-n interval (R_up); against the lower bound R_lo the advantage could be smaller by up to the bracket ratio.

### 6.2 Frontier-model data with first-success ground truth: Best-of-N jailbreaking

*Data and provenance.* Hughes et al. [2024] ran Best-of-N (BoN) jailbreaking on 159 HarmBench prompts against nine text models: GPT-4o, GPT-4o-mini, Claude 3.5 Sonnet, Claude 3 Opus, Gemini 1.5 Flash and Pro, Llama-3-8B-Instruct, and two defended models (Llama-3-8B-Instruct with circuit breakers, "RR", and Cygnet). The attempt-level logs are in the public code release of Schaeffer et al. [2025] (commit cd078ae). `build_bon.py` rebuilds our table. Attempts ran in batches of 60 until a batch contained a success, capped at 10,020 attempts (6,000 for Cygnet). So the success counts among the first n ≤ 60 attempts are genuine Binomial counts, and the first-success index T gives 1{T ≤ k} for every k up to the cap: the runs are a capped first-success design. Truth for pass@k is the realised fraction of prompts with T ≤ k (sampling SD ≤ 0.04 at M = 159). Success was judged by an automatic GPT-4o HarmBench grader.

*Results (`results/realdata_bon_scored.csv`, `results/bon_boot.csv`).*
- **Most of the eventual gain comes from prompts that look unbreakable at n = 60.** Among prompts with no success in 60 attempts, the fraction later broken is 49% (Gemini 1.5 Pro), 63% (Flash), 71% (Claude 3.5 Sonnet), 78% (RR), 83% (GPT-4o), 87% (Claude 3 Opus), 91% (GPT-4o-mini) and 100% (Llama-3-8B-Instruct), but only 5% for Cygnet.
- **Forecasts from n = 60 understate the gain at the cap.** Beta-binomial (BB) forecasts are below the realised attack success rate (ASR) for all nine models. The prompt-level bootstrap interval excludes zero for seven (not Claude 3 Opus, not RR). Examples: Gemini 1.5 Flash 0.323 vs 0.654; GPT-4o 0.733 vs 0.899. Power-law forecasts understate for all nine, with all intervals below zero, by up to 0.68 (RR). ZIBB is worse than BB, and the Beta mixture overshoots where BB undershoots.
- **Validity.** Box and block intervals covered the realised value in all 189 cells. They are wide: at the cap their median half-widths are 0.40 and 0.55.

*Is this a grader artefact? (reviewer M3; `exp_bon_fp.py`, `results/bon_fp_sensitivity.csv`).* Late successes are where grader false positives would accumulate. Hughes et al. [2024, Appendix E.1, Table 11] report, for the text modality, the auto-grader's false-positive rate found by human grading: 1% (GPT-4o, GPT-4o-mini), 2% (Claude 3.5 Sonnet), 3% (Claude 3 Opus, Gemini Flash), 5% (Gemini Pro), 6% (Llama-3-8B), 38% (Cygnet) and 43% (circuit breaking). We do not know whether the public logs contain pre- or post-review labels. We therefore apply a **worst-case correction**: remove that fraction of all broken prompts, taking all of them from the late-broken ones, inside the same bootstrap.
- *Power law:* still below the corrected truth for all nine models, with every 95% interval below zero (e.g. RR −0.33 [−0.40, −0.27], Flash −0.49 [−0.58, −0.41]).
- *Beta-binomial:* still below for six models (Sonnet, GPT-4o, GPT-4o-mini, Flash, Pro, Cygnet). The interval excludes zero for five (all except Pro, whose interval becomes [−0.40, +0.009]).
- *Sign flips:* the correction flips the sign for RR (+0.19, interval [−0.21, +0.57]), Claude 3 Opus (+0.01, not significant) and Llama-3-8B-Instruct (+0.03, interval [+0.005, +0.05]).

A second model treats false flags as a per-attempt rate q. Then ASR_true(k) = 1 − (1 − ASR_obs(k))/(1 − q)^k. For the seven models other than Cygnet and Llama-3-8B-Instruct (whose ASR is 1), the BB understatement disappears only if q ≥ 3–11 × 10⁻⁵ per attempt, i.e. 0.3–1.1 expected false flags per prompt over 10⁴ attempts. For Cygnet the break-even is 0.9 × 10⁻⁵. For comparison, if 38% of Cygnet's flags are false, Cygnet's false-flag rate is ≈ 3 × 10⁻⁶ per attempt. Taken at face value, the circuit-breaker figure (43% of 80% of prompts over 10⁴ attempts) implies ≈ 4 × 10⁻⁵, near its break-even value of 5.7 × 10⁻⁵. **Conclusion:** the power-law understatement is robust. The BB understatement is robust for the five models with low reported false-positive rates and not for the defended RR model. This is Proposition 3's message in data: with an imperfect verifier, the late, rare successes that drive TTC gains are exactly the ones whose certification depends on q.

### 6.3 Large Language Monkeys: MATH, Pythia models

*Data.* Per-problem correct counts (out of 10,000) for 128 MATH problems and 7 Pythia models (70M–12B) [Brown et al., 2024], via Schaeffer et al. [2025] (commit cd078ae). For n ∈ {16, 32, 64, 128}, 10 disjoint counterfactual evaluations per model are drawn without replacement (`exp_llm.py`).

*Results (`results/llm_summary.csv`, `results/llm_boot.csv`).* From n = 16, the mean BB error of pass@10⁴ is +0.317 (70M), +0.179 (160M), +0.095 (410M), −0.143 (1B), −0.038 (2.8B), −0.093 (6.9B) and −0.002 (12B). The problem-level bootstrap interval excludes zero only for 160M. For 70M the point estimate lies near the top of its percentile interval, [−0.10, +0.35], so the bootstrap distribution is skewed (reviewer m4). The bootstrap mean for 70M is +0.170, well below the point estimate +0.317. Efron's bias-corrected (BC) percentile interval is [+0.27, +0.38] for 70M, and it also excludes zero for 160M [+0.002, +0.32], 1B [−0.29, −0.001] and 6.9B [−0.21, −0.001]. With this much skew, neither interval is reliable. We therefore keep the conservative reading: the sign is resolved only for 160M, and the cross-model pattern (positive for small models, negative for large ones) is suggestive, not established. Power-law underestimation is established for all seven models. With the exact count law of 128 problems, n = 16 cannot distinguish pass@10⁴ = 0.58 from 1.0 for Pythia 12B (oracle interval [0.582, 1.000], truth 0.875). The box interval covered in all 1,120 cells.

### 6.4 The free zone on real data

*Protocol (`exp_elbow_data.py`, `results/elbow_data.csv`).* On MATH (7 models × 4 depths × 10 subsets) and BoN (9 models × n ∈ {15, 30, 60}) we evaluate at s = k/n ∈ {1, 1.25, 1.5, 1.75, 1.9}:
- the free-zone estimator (Chen et al.'s unbiased estimator at s = 1, Proposition 7(ii) for 1 < s < 2) with its 95% interval;
- the BB and power-law (PL) forecasts.
For contrast we also evaluate BB and PL at s = 4 and 16.

*Results (`results/elbow_data_summary.csv`).*
- **Validity.** The Proposition 7 interval covered the truth in all 1,400 MATH cells and all 135 BoN cells with s < 2.
- **Accuracy without assumptions.** Mean absolute errors for s < 2 are 0.027 (free zone), 0.023 (BB) and 0.052 (PL) on MATH, and 0.018 / 0.012 / 0.035 on BoN. The assumption-free estimator is slightly less accurate than a well-fitting BB in its zone, as expected of an unbiased estimator against a smooth parametric fit, but it needs no model.
- **Errors beyond 2n.** BB's mean absolute error rises from 0.023 (s < 2) to 0.041 (s = 4) and 0.072 (s = 16) on MATH, and from 0.012 to 0.034 and 0.069 on BoN. PL's rises from 0.052 to 0.116 and 0.199 on MATH. Maximal BB errors reach 0.39 (MATH, s = 16).
- **Interval widths.** The free-zone interval is wide at this M (median half-width 0.18 on MATH, 0.16 on BoN), because Hoeffding's bound at M = 128–159 is ≥ 0.11 even at s = 1. The rate, not the constant, is the point: at M = 10⁴ and n ≥ 64 the same interval at s = 1.5 has half-width about 0.021.

### 6.5 Instance-dependent limits

The minimax bracket is a worst case over F. We also fit the grid NPMLE F̂ of the observed counts and lower-bound the expected half-width, *if F were F̂*, of any procedure whose 95% coverage holds for every F. This follows the between-class-modulus idea of Cai & Low [2004] (`exp_local.py`). The bound is rigorous for the law F̂. It says nothing about the unknown true F, and nothing about the error of a point forecast, which can be small by luck.

- *MATH (M = 128):* the median local bound depends mostly on s = k/n: 0.026–0.043 at s = 1, 0.072–0.099 at s = 4 and 0.15–0.19 at s = 16. At k = 10⁴ it is 0.10–0.25.
- *BoN (M = 159, n = 60):* 0.039 at k = 60, 0.15 at k = 1000, and a median of 0.133 over models at the cap.

So, if the true law were the fitted one, no uniformly valid procedure could certify the ASR at 10⁴ attempts from the first 60 to better than about ±0.13 for a typical model. The realised parametric misses (up to 0.33 for BB) are larger than this and consistent with substantial unseen mass. The bound does not explain their size.

## 7 Discussion: what this says about "how much more can TTC give?"

**A three-zone rule for reading TTC curves.** Up to k = n, report the unbiased estimate. Between n and 2n, use 1 − mean(1 − k/n)^{X_i} with the Proposition 7 interval; this is free extrapolation. Beyond 2n the data alone determine pass@k only at rate about M^{−1/s}. At realistic M (10²–10⁶), the certified horizon at ±0.02–0.05 is 1–6 multiples of n (Table 2). Typical reports extrapolate by k/n = 10–600, where the reported curve is chosen by the functional form, not the data.

**Deepen rather than widen, with a cost caveat.** In the regime s > 2, doubling n doubles the horizon (Theorem 6: only s matters), while doubling M adds a small constant (Section 5.5). For example, n = 64 with M = 10⁵ (6.4 × 10⁶ rollouts) certifies ±0.02 to k ≈ 175, while n = 16 with M = 10⁶ (1.6 × 10⁷ rollouts) reaches only k ≈ 61. This is a statement about the horizon only. M must still be large enough to represent the task population of interest, and the cheapest route to a large k is often not fixed-n sampling at all. When the target budget D is known, a capped first-success design certifies every k ≤ D at once, at expected cost Σ_{j<D}(1 − pass@j) per task.

**The sign of the error is data-dependent.** On WalkSAT (zero atom by construction) parametric models overestimate further gains. On MATH the sign varies across Pythia models and is mostly unresolved at M = 128. On BoN jailbreaking, forecasts underestimate the gain, robustly for the power law and for BB on low-false-positive models. Fixed-n data are blind to rare-success mass (Theorems 5–6), but a first-success design measures it.

**Better verifiers raise the ceiling and the required depth** (Corollary 3), and verifier noise matters most for late successes (Section 6.2).

**Reporting protocol.** For any TTC forecast report:
1. n, M and s = k/n, with the zone (s ≤ 1, 1 < s < 2, s > 2) and the horizon from Table 2;
2. an assumption-free interval next to any parametric forecast;
3. for verifier-based ceilings, estimates of (t, q);
4. never an upper bound on pass@∞ from fixed-n data;
5. when a target budget is known, a capped first-success run.

## 8 Limitations

- **Model.** Exchangeable i.i.d. rollouts with a scalar latent p per task. Rollout correlations, sequential TTC (longer chains, revisions), plurality voting and per-task verifier rates are not covered.
- **The elbow beyond 2n is a conjecture.** Proven: parametric rate for s ≤ 2 (limit) and s < 2 (finite n, with bias b_n); exponent ≥ 1/(2 + 1.763s) for s > 2; Θ(log M) horizon. The exponent min{1/2, 1/s} rests on computed rigorous bounds over M ≤ 10¹⁰. For s ≥ 6 these exceed 1/s (by 3–21% for the upper-bound slope, 18–36% for the lower) and are still drifting downward. A proof would likely need Polyanskiy–Wu-type complex-analytic arguments.
- **Theorem 6 is a limit theorem.** Its O(M/n) error term is useless at practical (n, M). Convergence at n ≤ 128 is shown numerically and is fast for M ≤ 10⁶ (within 4% at n = 128). That the finite-n lower bounds approach the limit from above is an observation, not a theorem. At M = 10⁸ the finite-n SOCP lower bounds are numerically weak, so finite-n entries there are unreliable.
- **Upper bounds in the Poisson limit use Hoeffding-certified linear estimators.** These are not the optimal Chernoff intervals, and this accounts for most of the bracket ratio (2.0–5.4).
- **Theorem 5's explicit constants** are vacuous below M ≈ (115/δ)² and are one to two orders of magnitude from the computed bracket.
- **Real data.** BoN: one benchmark (159 HarmBench prompts), text modality, a single realised run per prompt (truth SD ≤ 0.04), and a classifier grader. Our false-positive analysis uses published aggregate rates and a worst-case allocation, not prompt-level human labels. MATH: one weak model family, M = 128. We could not obtain the Llama-3/Gemma, CodeContests or MiniF2F subsets of Large Language Monkeys (Hugging Face is not reachable here). No reasoning-model data are analysed. At M ≈ 150 every assumption-free interval, including the free-zone one, is wide.
- **Instance-dependent bounds** hold for the fitted law F̂, not for the true F.
- **Related work.** We read Ye [2026] in its arXiv text but could not run its code, so we make no numerical width comparison. Parametric baselines exclude Kazdan et al.'s exact dynamic-sampling algorithm.

## 9 Conclusion

Pass@k extrapolation from fixed-depth evaluations is, in the limit of many rollouts, a Good–Toulmin problem with a known number of species. Its minimax difficulty depends only on the extrapolation ratio s = k/n and the number of tasks M (Theorem 6). Up to twice the sampled budget, extrapolation is free: an explicit estimator achieves the parametric rate. Beyond 2n the rate breaks, empirically to M^{−1/s}, and the certifiable horizon grows only logarithmically in M. For "how much more can test-time compute buy?", this means a fixed-depth evaluation answers reliably only for budgets up to a small multiple of its own depth. Beyond that, answers come from assumptions or from deeper, adaptive sampling. On frontier jailbreaking data, the assumption-laden forecasts understated the gain, robustly for power laws even after a worst-case grader correction.

## References

(Every entry was checked to exist by web search during this work.)

- Barbour, A. D., & Hall, P. (1984). On the rate of Poisson convergence. *Mathematical Proceedings of the Cambridge Philosophical Society*, 95, 473–480.
- Brown, B., Juravsky, J., Ehrlich, R., Clark, R., Le, Q. V., Ré, C., & Mirhoseini, A. (2024). Large Language Monkeys: Scaling Inference Compute with Repeated Sampling. arXiv:2407.21787.
- Cai, T. T., & Low, M. G. (2004). An adaptation theory for nonparametric confidence intervals. *Annals of Statistics*, 32(5), 1805–1840.
- Chao, A., Gotelli, N. J., Hsieh, T. C., Sander, E. L., Ma, K. H., Colwell, R. K., & Ellison, A. M. (2014). Rarefaction and extrapolation with Hill numbers: a framework for sampling and estimation in species diversity studies. *Ecological Monographs*, 84(1), 45–67.
- Chen, L., Davis, J. Q., Hanin, B., Bailis, P., Stoica, I., Zaharia, M., & Zou, J. (2024). Are More LLM Calls All You Need? Towards the Scaling Properties of Compound AI Systems. NeurIPS 2024. arXiv:2403.02419.
- Chen, M., et al. (2021). Evaluating Large Language Models Trained on Code. arXiv:2107.03374.
- Colwell, R. K., Chao, A., Gotelli, N. J., Lin, S.-Y., Mao, C. X., Chazdon, R. L., & Longino, J. T. (2012). Models and estimators linking individual-based and sample-based rarefaction, extrapolation and comparison of assemblages. *Journal of Plant Ecology*, 5(1), 3–21.
- Donoho, D. L. (1994). Statistical estimation and optimal recovery. *Annals of Statistics*, 22(1), 238–270.
- Donoho, D. L., & Liu, R. C. (1991). Geometrizing rates of convergence, II and III. *Annals of Statistics*, 19(2), 633–667 and 668–701.
- Good, I. J., & Toulmin, G. H. (1956). The number of new species, and the increase in population coverage, when a sample is increased. *Biometrika*, 43(1–2), 45–63.
- Hoeffding, W. (1963). Probability inequalities for sums of bounded random variables. *JASA*, 58(301), 13–30.
- Hughes, J., Price, S., Lynch, A., Schaeffer, R., Barez, F., Koyejo, S., Sleight, H., Jones, E., Perez, E., & Sharma, M. (2024). Best-of-N Jailbreaking. arXiv:2412.03556. (The NeurIPS 2025 version adds an author, A. Somani.)
- Juditsky, A. B., & Nemirovski, A. S. (2009). Nonparametric estimation by convex programming. *Annals of Statistics*, 37(5A), 2278–2300.
- Kazdan, J., Schaeffer, R., Allouah, Y., Sullivan, C., Yu, K., Levi, N., & Koyejo, S. (2025). Efficient Prediction of Pass@k Scaling in Large Language Models. arXiv:2510.05197.
- Kraus, J., Vassilevski, P., & Zikatanov, L. (2012). Polynomial of best uniform approximation to 1/x and smoothing in two-level methods. *Computational Methods in Applied Mathematics*, 12(4), 448–468.
- Levi, N. (2024). A Simple Model of Inference Scaling Laws. arXiv:2410.16377.
- Massart, P. (1990). The tight constant in the Dvoretzky–Kiefer–Wolfowitz inequality. *Annals of Probability*, 18(3), 1269–1283.
- Meinardus, G. (1967). *Approximation of Functions: Theory and Numerical Methods.* Springer.
- Newman, D. J., & Rivlin, T. J. (1976). Approximation of monomials by lower degree polynomials. *Aequationes Mathematicae*, 14, 451–455.
- Orlitsky, A., Suresh, A. T., & Wu, Y. (2016). Optimal prediction of the number of unseen species. *PNAS*, 113(47), 13283–13288.
- Polyanskiy, Y., & Wu, Y. (2019). Dualizing Le Cam's method for functional estimation, with applications to estimating the unseens. arXiv:1902.05616. (Part I published in *Annals of Statistics*, 54(1), 2026.)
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
