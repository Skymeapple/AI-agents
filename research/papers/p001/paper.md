# Floor or Slowdown? Identification Limits for Auditing Pretraining Scaling, with Calibrated Tests on Public Compute-Optimal Ladders

**Target venue:** NeurIPS (main track). Fallback: TMLR.

**Revision 4.** This version answers the round-4 review (`reviews/review_r4.md`; point-by-point in `reviews/response_r4.md`). It is reorganised around one question: can loss data tell a *slowing exponent* from a *higher irreducible loss*? New in this revision:
- Theorem 3, an exact characterisation of floor–exponent confounding on one-recipe ladders.
- A Monte Carlo showing that free-floor curvature fits are biased toward reporting a slowdown.
- The first calibrated exponent-drift tests on public compute-optimal ladders (Porian et al., 2024).
- Law-free compute multipliers for recipe changes.
- Theorem 2 recomputed at the estimated pure-noise level.
- The ladder test's sensitivity to allocation drift.

---

## Abstract

Claims that pretraining scaling is "slowing down" rest on two kinds of loss evidence: a large run landing above a forecast from small runs, or a loss curve that bends more than a fitted power law allows. Both are confounded with the irreducible loss $E$. We quantify how strongly, in units of compute, and test the claim on public data.

**Frontier audits.** Write any deviation from a fitted law as a compute penalty $P$: the run at $C$ reaches the loss the law assigns to $C/P$. A forecast check resolves only penalties above $P_{\min}(C)=[1+(e^{zs}-1)/\rho(C)]^{1/\gamma}$, where $\rho$ is the reducible fraction of the loss (Theorem 1). A Gaussian two-point bound shows that no test does uniformly better over the law class (Theorem 2). We estimate the non-smooth part of the public Chinchilla residual at $3.9$–$4.4\times10^{-3}$. At that noise level, no test detects, uniformly over any class containing the Chinchilla form, penalties below 3.3–3.7× at $5\times10^{26}$ FLOP or 3.8–4.3× at $9.4\times10^{26}$ FLOP (50% power). If all of the residual is treated as noise, these become 7.7× and 9.7×.

**Floor–exponent confounding (new).** On a one-recipe ladder, the score for $E$ is *exactly* $\rho(u)e^{\kappa u}/R_0$, where $u$ is $\log_{10}C$ centred on the ladder and $\kappa=\gamma\ln10$. Because of this, an exponent that falls by $|\Delta d|$ per decade is indistinguishable to second order from a floor raised by $|\Delta d|R_0/(\gamma^2\ln10)$. The two separate only through the cubic term (Theorem 3). Leaving $E$ free therefore inflates the standard deviation of the drift estimate by $\varphi\approx5.1/(\gamma W)$ on a ladder of $W$ decades: about 9× at $W=3$, $\gamma=0.18$. The exact value agrees with the leading-order form within 13%. The confounding ridge is also asymmetric, because $E$ cannot exceed the smallest observed loss. In Monte Carlo with no drift, least-squares fits report a falling exponent in 64–74% of replicates. Wherever a Wald test of "slowing" fires at all (four of six designs), it rejects in 40–51% of replicates at the nominal 5% level, while likelihood-ratio and $F$ tests keep their size (0.02–0.06).

**Public ladders (new).** We apply bootstrap-calibrated, $E$-free and $\gamma$-free tests to the eight disjoint compute-optimal ladders of Porian et al. (2024) (four recipes × two datasets, $1.25\times10^{16}$–$2.56\times10^{19}$ FLOP). All eight point estimates show a falling exponent. However, the calibrated null reproduces this pattern ($P(\hat d<0)=0.52$–$0.70$), and the combined one-sided $p$ is 0.35. For the two cleanest (tuned) ladders, the 95% interval on the change of exponent lies inside $\pm0.010$ per decade. The same data show that recipe changes are *scale-dependent* compute multipliers: correcting the warm-up is worth 2.4–2.7× at $2.5\times10^{16}$ FLOP and 1.0× at $2.6\times10^{19}$, and tuned constant-LR training goes from 3.1–3.3× better to about 2× worse than cosine decay over the same range.

**Answer to the research question.** Public loss data contain no calibrated evidence that the pretraining exponent is falling. The loss curves that look like slowdowns are what floor–exponent confounding predicts under no slowdown. At the frontier, the best public sweep cannot resolve penalties of a few-fold in compute. The "next growth points" behave as compute multipliers whose value changes by up to an order of magnitude across three decades, so they must be measured at the target scale. Every number comes from our CPU code or a cited source.

## 中文摘要

关于"预训练扩展正在放缓"的论断主要依赖两类损失证据：大规模训练落在小规模外推预测之上，或损失曲线比拟合幂律弯曲得更厉害。两者都与不可约损失 $E$ 混淆。本文以**算力**为单位量化这种混淆，并用公开数据检验该论断。**前沿审计**：把对拟合定律的任何偏离写成算力惩罚 $P$（在算力 $C$ 下只达到定律在 $C/P$ 处的损失）。预测检验只能分辨 $P_{\min}(C)=[1+(e^{zs}-1)/\rho(C)]^{1/\gamma}$ 以上的惩罚（定理 1）；高斯两点界表明，在整个定律族上没有任何检验能一致地做得更好（定理 2）。我们估计公开 Chinchilla 残差中非光滑部分的标准差为 $3.9$–$4.4\times10^{-3}$；在此噪声下，对任何包含 Chinchilla 形式的定律族，没有检验能以 50% 功效一致地检测 $5\times10^{26}$ FLOP 处小于 3.3–3.7 倍、或 $9.4\times10^{26}$ FLOP 处小于 3.8–4.3 倍的惩罚（若把全部残差当作噪声，则为 7.7 倍与 9.7 倍）。**地板–指数混淆（新）**：在同一配方的阶梯上，$E$ 的得分函数**恰好**等于 $\rho(u)e^{\kappa u}/R_0$（$u$ 为居中的 $\log_{10}C$，$\kappa=\gamma\ln10$）。因此，指数每十倍算力下降 $|\Delta d|$，在二阶意义上与地板升高 $|\Delta d|R_0/(\gamma^2\ln10)$ 无法区分，两者只在三次项上分离（定理 3）。让 $E$ 自由会使漂移估计的标准差膨胀 $\varphi\approx5.1/(\gamma W)$ 倍（$W$ 为阶梯跨越的数量级；$W=3$、$\gamma=0.18$ 时约 9 倍，精确值与公式相差不超过 12%）。由于 $E$ 不能超过最小观测损失，混淆"山脊"是不对称的：在无漂移的蒙特卡罗中，最小二乘拟合有 64–74% 的概率报告指数下降；在 Wald 检验能够拒绝的四种设计中，名义 5% 的"放缓"检验拒绝率为 40–51%，而似然比检验与 $F$ 检验保持正确水平（0.02–0.06）。**公开阶梯（新）**：我们对 Porian 等（2024）的 8 条互不重叠的算力最优阶梯（4 种配方 × 2 个数据集，$1.25\times10^{16}$–$2.56\times10^{19}$ FLOP）进行了经自助法校准、无需 $E$ 与 $\gamma$ 的检验。8 个点估计全部显示指数下降，但校准后的零分布同样产生这一模式（$P(\hat d<0)=0.52$–$0.70$），合并单侧 $p=0.35$；两条最干净（调参后）阶梯的指数变化 95% 区间位于每十倍 $\pm0.010$ 之内。同一数据表明，配方改动是**随规模变化**的算力乘数：修正预热在 $2.5\times10^{16}$ FLOP 处价值 2.4–2.7 倍，到 $2.6\times10^{19}$ 处降为 1.0 倍；调参后的恒定学习率训练相对余弦衰减从好 3.1–3.3 倍变为差约 2 倍。**对研究问题的回答**：公开损失数据中没有经校准的指数下降证据；看起来像放缓的损失曲线，正是"无放缓 + 地板–指数混淆"所预测的样子。在前沿处，最好的公开扫描无法分辨数倍算力量级的惩罚；"下一个增长点"表现为其价值在三个数量级内可变化一个数量级的算力乘数，因此必须在目标规模上测量。文中所有数字均来自本文 CPU 代码或所引文献。

---

## 1 Introduction

Since 2024, the claim that "pretraining scaling is hitting a wall" has rested on benchmark plateaus, reports of disappointing large runs, and a shift of compute toward reinforcement learning and inference-time scaling (Snell et al., 2024; DeepSeek-AI, 2025). The measurement literature describes pretraining loss with saturating power laws, $L=E+GC^{-\gamma}$ along the compute-optimal frontier (Kaplan et al., 2020; Hoffmann et al., 2022; Besiroglu et al., 2024; Porian et al., 2024). Two kinds of loss evidence are offered for a slowdown:

- **Forecast misses.** A large run lands above a law fitted to small runs (compare Gadre et al., 2025, who forecast a 6.9B run to 0.7%).
- **Curvature.** The loss curve of a family of runs bends more than a fixed power law allows. This is the usual reading of "the exponent is falling" and the motivation for broken power laws (Caballero et al., 2023).

Both kinds of evidence are confounded with the irreducible loss $E$. A higher floor also makes a run land above a forecast, and it also makes a loss curve bend. This paper asks how strong the confounding is, in units of compute, and whether public data, analysed with that confounding in mind, show a slowdown.

**What was known, and what is new.** That $E$ is poorly identified, and that extrapolation near an asymptote is fragile, is folklore. Choshen et al. (2025) and Kricheli et al. (2026) document instability of fitted coefficients. Our previous revisions turned the forecast-miss half into a closed-form resolution and a test-free bound (Theorems 1–2, kept here and recalibrated). This revision adds three results we did not find in the literature:

1. **An exact identity for the curvature half (Theorem 3).** On a one-recipe ladder, the derivative of log-loss with respect to $E$ equals $\rho(u)e^{\kappa u}/R_0$, while the exponent parameters contribute $\rho(u)\times\{1,u,u^2\}$. A falling exponent and a higher floor are therefore *equivalent to second order*, with an explicit exchange rate $\Delta E=|\Delta d|R_0/(\gamma^2\ln10)$. Leaving $E$ free costs a factor $\varphi\approx5.1/(\gamma W)$ in the precision of any drift estimate.
2. **The confounding has a direction.** Because $E$ is bounded above by the smallest observed loss but can fall a long way, free-floor fits are pulled toward "lower floor, falling exponent". Under no drift they report a falling exponent in 64–74% of replicates, and, wherever a Wald test of "slowing" fires (four of six designs), it rejects at 8–10 times its nominal rate (§5.3). Calibrated likelihood-ratio and $F$ tests do not have this problem.
3. **A calibrated test on public ladders, and law-free lever values.** On the only public multi-recipe compute-optimal ladders we found (Porian et al., 2024), every ladder's point estimate shows a "falling exponent". The calibrated tests show this is the bias of item 2, not evidence (§5.4). The same ladders give law-free compute multipliers for recipe changes. These drift by an order of magnitude over three decades, which is direct evidence for how "next growth levers" must be measured.

**Contributions.**

1. **Compute-equivalent resolution and a test-free bound for frontier audits** (Theorems 1–2, §3.2–3.3). New in this revision: the bound is evaluated at the estimated *pure-noise* level of the public Chinchilla runs, not at their total residual. This yields a range: 3.3–3.7× at $5\times10^{26}$ FLOP under the estimated noise, and 7.7× if all of the misfit were noise (§5.1).
2. **Floor–exponent confounding** (Theorem 3, §3.4). This consists of an exact score identity, the second-order equivalence and its exchange rate, the closed-form variance inflation, and the $W^{-3}$ resolution law. All are verified against exact Fisher computations, where the leading-order formula is within 0.2–13% (§5.2).
3. **Directional bias of free-floor drift fits, and valid alternatives** (§5.3). This is a Monte Carlo study on frontier-like and small-scale ladders.
4. **Public-ladder evidence** (§5.4). It includes seed-noise anchors, bootstrap-calibrated drift tests on eight disjoint ladders, and law-free compute multipliers for three recipe changes on two datasets.
5. **Ladder design under realistic deviations** (§5.5). This covers the four-rung test under allocation drift and over-trained top rungs, and the $k$-rung $F$ test when the per-run noise is unknown.
6. **The compute value of real forecasts** (§5.6). Gadre et al.'s own law and protocol are used, now with the correctly estimated noise level.

We trained no neural networks. Every number is computed by our code from public data or simulation (**[computed]**, with the experiment number) or quoted from a cited source (**[cited]**).

## 2 Related Work

**Scaling laws and their estimation.** Kaplan et al. (2020) and Hoffmann et al. (2022) established power laws in parameters, data and compute. Hoffmann et al. introduced $L=E+AN^{-\alpha}+BD^{-\beta}$. Besiroglu et al. (2024) reconstructed the Chinchilla data and showed that the original confidence intervals were implausibly narrow; we use their data. Pearce & Song (2024) and Porian et al. (2024) reconcile the Kaplan and Chinchilla results through accounting, warm-up, decay and tuning choices. Porian et al. release their compute-optimal ladders and seed study, which we re-analyse. Choshen et al. (2025) show that scaling-law estimates are noisy and sensitive to single runs. Kricheli et al. (2026) prove that collinear tokens-per-parameter designs make Chinchilla-form coefficients ill-conditioned, and give a diversity threshold. Their result concerns the conditioning of $(A,B,\alpha,\beta)$ across a design. Theorem 3 concerns a different, one-dimensional design (a single ladder) and a different pair of parameters, $E$ and the exponent drift. Its mechanism is the identity $\partial_E\ln L\propto\rho e^{\kappa u}$, not collinearity of the design.

**Broken and curved scaling.** Caballero et al. (2023) fit broken power laws. Our Appendix B reports a two-break fit to the Chinchilla runs. Theorem 3 implies that any such curvature is, to second order, interchangeable with a different $E$. §5.3 shows that free-floor estimates of curvature are biased toward a slowdown.

**Forecasting large runs from small ones.** Gadre et al. (2025) forecast over-trained and larger runs from about 300× less compute with $L=E+(aM^{\eta}+bM^{-\eta})C^{-\eta}$. Ruan et al. (2024) fit observational laws across model families.

**Compute-equivalent accounting.** Ho et al. (2024) express algorithmic progress as effective-compute gains with wide uncertainty. Their arXiv version (arXiv:2403.05812v1) reports a transformer gain of 3–46× **[cited]**. Lu (2026) argues that continued progress requires repeated efficiency doublings. Our law-free multipliers (§5.4) are a direct, small-scale measurement of how such gains vary with scale for three recipe changes. We have not re-analysed Ho et al.'s data.

**Lower bounds.** Theorem 2 is an instance of the two-point method (Neyman & Pearson, 1933; Le Cam, 1973; Tsybakov, 2009, §2.3). The technique is standard, and its application and the resulting compute-unit statements are ours.

**Data constraints.** These matter for the appendix only. See Muennighoff et al. (2023), Hernandez et al. (2022), Xue et al. (2023), Lovelace et al. (2026), Xu et al. (2026), Bryant & Liu (2026), Qin et al. (2026), Kim et al. (2025), *Improving Data-Constrained Scaling with Hyperparameter Transfer and Ensembling* (arXiv:2610.37842), and Villalobos et al. (2024).

## 3 Theory

### 3.1 Setup and the compute penalty

We use $L(N,D)=E+AN^{-\alpha}+BD^{-\beta}$ with $C=6ND$. The compute-optimal frontier is $L^*(C)=E+R(C)$, with $R(C)=GC^{-\gamma}$ and $\gamma=\alpha\beta/(\alpha+\beta)$, and $\rho(C)=R/L^*$ is the reducible fraction. Each decade buys $10^{-\gamma}$ times the previous decade's absolute gain (0.663× on our refit; Table A1). This *mechanical deceleration* follows from $E>0$, and we do not treat it as a finding. A *genuine* slowdown is a departure of the realised frontier from $L^*$: a compute penalty, or a falling exponent.

**Definition 1 (compute penalty).** A run at compute $C$ with loss $L_{\rm obs}$ has penalty $P$ defined by $L^*(C/P)=L_{\rm obs}$, and effective compute $C/P$. An exponent break from $C_b$ gives $P=(C/C_b)^{\delta/\gamma}$. A worse recipe gives a constant $P$.

**Lemma 1 (exact).** $\ln L^*(C/P)-\ln L^*(C)=\ln\big(1+\rho(C)(P^{\gamma}-1)\big)$. *Proof.* $R(C/P)=P^{\gamma}R(C)$. ∎

### 3.2 Theorem 1: resolution of a forecast check

A forecast check at $C$ tests $P=1$ against $P>1$ with $\Delta=\ln L_{\rm obs}-\ln\hat L^*(C)$, which has standard deviation $s$ under the null. Let $z=z_{1-a}+z_\pi$ ($z=1.645$ for level 5% and power 50%) and $k=e^{zs}-1$. In the Gaussian approximation:

**Theorem 1.**
- (i) $P_{\min}(C)=[1+k/\rho(C)]^{1/\gamma}$.
- (ii) The *resolvable effective compute* $C_{\rm res}(C):=C/P_{\min}(C)=\big(G/((1+k)R(C)+kE)\big)^{1/\gamma}$ increases strictly in $C$ and stays below the *audit ceiling* $C^\dagger:=(G/(kE))^{1/\gamma}$.
- (iii) $R(C^\dagger)=kE$.
- (iv) $P_{\min}(C)/C\to1/C^\dagger$.
- (v) $d\ln C^\dagger/d\ln s\to-1/\gamma$ as $s\to0$.

**Corollary 1.** For a forecast check, $s(C)\to s_\infty=\sqrt{\mathrm{Var}(\ln\hat E)+\sigma_f^2}\ge\mathrm{sd}(\ln\hat E)$.

*Proofs* are in revision 2 and were checked by the round-3 and round-4 reviewers. (i) follows from Lemma 1. For (ii), $1+k/\rho=((1+k)R+kE)/R$ and $CR^{1/\gamma}=G^{1/\gamma}$. We reserve "certify" for the nonparametric bootstrap bound of §5.1, which is a confidence statement.

### 3.3 Theorem 2: no test does uniformly better

**Setting.** The sweep log-losses are $y\sim\mathcal N(\mu(\theta),\Sigma)$ with $\Sigma$ known, and $\theta\in\Theta$ (the five-parameter Chinchilla form, or Gadre et al.'s Eq. 4). A frontier run at $C$ gives $x\sim\mathcal N(\ln L^*_\theta(C/P),\sigma_f^2)$ independently, for any $\sigma_f\ge0$. $H_0$ is $P=1$ and $H_1$ is $P=P_1>1$, with $\theta$ unknown in both.

**Theorem 2 (two-point bound).** Fix $\theta_0\in\Theta$ and suppose $\theta_1\in\Theta$ satisfies $\ln L^*_{\theta_1}(C/P_1)=\ln L^*_{\theta_0}(C)$. Then every level-$a$ test $\phi$ satisfies $\mathbb E_{\theta_1,P_1}[\phi]\le\Phi(d(\theta_0,\theta_1)-z_{1-a})$, where $d$ is the Mahalanobis distance $\|\Sigma^{-1/2}(\mu(\theta_1)-\mu(\theta_0))\|$. Hence, if $P_{\rm any}(C)$ is the largest $P$ with $d_{\min}(P)\le z_{1-a}+z_\pi$, no level-$a$ test has power above $\pi$ *uniformly over* $\Theta$ against penalties $P\le P_{\rm any}(C)$.

*Proof.* Under $(\theta_0,1)$ and $(\theta_1,P_1)$, $x$ has the same law, independent of $y$. The most powerful test of the two simple hypotheses is linear in $y$ and has power $\Phi(d-z_{1-a})$. A test of the composite null has level at most $a$ at $\theta_0$. ∎

**Remarks.**
- *Scope.* This is a minimax (least-favourable-alternative) statement. It says that no test detects penalty $P$ for *every* law in the class. It does not say that every alternative with penalty $P$ is undetectable.
- *Larger classes.* If the analyst works in $\Theta'\supseteq\Theta$, $\theta_0$ and $\theta_1$ remain admissible and the bound holds. So the bound applies to richer classes that model the smooth misfit of the public data, *provided $\Sigma$ is the noise that remains after such modelling*. This is why §5.1 uses the estimated pure-noise level.
- *Optimiser.* $P_{\rm any}$ is computed by SLSQP. Any feasible $\theta_1$ gives a valid bound, so a non-global optimum makes the reported $P_{\rm any}$ conservative (too small), never invalid.
- *Local form.* To first order (in the local asymptotic normality, LAN, sense), $d_{\min}(P)=|\ln(1+\rho(P^\gamma-1))|/s_{\rm CR}(C/P)$, which is Theorem 1 at the Cramér–Rao $s$. An efficient forecast check is therefore *locally* minimax. The exact bound departs from the linearisation by up to 12–14% at the frontier and 32% at $10^{30}$ FLOP when the noise is $7.5\times10^{-3}$, and at $\le4.4\times10^{-3}$ by under 6% up to $9.4\times10^{26}$ FLOP and 9–11% at $10^{28}$ (Table 3b).

### 3.4 Theorem 3: floor–exponent confounding on a ladder

A *ladder* is a set of one-recipe, compute-optimal runs at budgets $C_1<\dots<C_k$ spanning $W$ decades. Let $u_i=\log_{10}C_i-\overline{\log_{10}C}$ and suppose $\ln L_i$ is observed with iid noise $\sigma$. The drift model is
$$\text{M1:}\quad L(u)=E+10^{\,a-gu-\frac d2u^2},$$
in which the local exponent of the reducible loss is $g+du$ per decade. $d<0$ means the exponent falls with scale, the strict sense of "scaling is slowing". M0 is $d=0$. It contains every $E$, every exponent and every constant compute penalty, so a test of $d=0$ needs neither $E$ nor a borrowed $\gamma$. Write $R_0=10^a$, $\kappa=g\ln10$ and $\rho_i=R_i/L_i$.

**Theorem 3 (floor–exponent confounding).** At any point of M0:
- (i) *Score identity.* $\partial\ln L/\partial E=\rho(u)\,e^{\kappa u}/R_0$ exactly, while $\partial\ln L/\partial(a,g,d)=\ln10\cdot\rho(u)\,(1,\,-u,\,-u^2/2)$. Consequently
$$\varphi^2:=\frac{\mathrm{Var}(\hat d\mid E\text{ free})}{\mathrm{Var}(\hat d\mid E\text{ known})}=\frac1{1-r^2},$$
where $r$ is the correlation between the residuals of $e^{\kappa u}$ and $u^2$ after projection on $\{1,u\}$ in the inner product $\langle f,h\rangle=\sum_i\rho_i^2f(u_i)h(u_i)$.
- (ii) *Second-order equivalence.* For any $\Delta E$, the joint shift $\Delta E$ together with $(\Delta a,\Delta g,\Delta d)=\frac{\Delta E}{R_0\ln10}\,(-1,\ \kappa,\ \kappa^2)$ changes $\ln L$ by $\rho(u)\frac{\Delta E}{R_0}\big[e^{\kappa u}-1-\kappa u-\tfrac{\kappa^2u^2}{2}\big]+O(\Delta E^2)=\rho(u)\frac{\Delta E}{R_0}\frac{\kappa^3u^3}{6}+\dots$ An exponent falling by $|\Delta d|$ per decade is thus matched, up to the cubic term, by a floor raised by
$$\Delta E=\frac{|\Delta d|\,R_0}{\gamma^2\ln10}\qquad(\gamma\equiv g).$$
- (iii) *Leading order.* Let $p_2=(u^2)_{\perp\{1,u\}}$ and $p_3=(u^3)_{\perp\{1,u,u^2\}}$, in the same inner product. As $\kappa W\to0$, $1-r^2=\frac{\kappa^2}{9}\frac{\|p_3\|^2}{\|p_2\|^2}(1+O(\kappa W))$, so $\varphi\approx\frac{3\|p_2\|}{\kappa\|p_3\|}$ and
$$\mathrm{sd}(\hat d\mid E\text{ free})\approx\frac{6\,\sigma}{\ln10\cdot\kappa\,\|p_3\|}.$$
For many equally spaced rungs and slowly varying $\rho$, this gives $\varphi\approx11.8/(\kappa W)=5.1/(\gamma W)$ and $\mathrm{sd}(\hat d)\approx60\,\sigma/(\gamma\bar\rho\sqrt k\,W^3)$, where $\bar\rho$ is the root-mean-square reducible fraction. With $E$ known, the dependence is $W^{-2}$ instead.

*Proof.* (i) At $d=0$, $R=R_0e^{-\kappa u}$, so $\partial_E\ln L=1/L=(R/L)(1/R)=\rho e^{\kappa u}/R_0$. The other derivatives follow from $\partial_\theta\ln L=(R/L)\partial_\theta\ln R$. The variance ratio is the usual partial-correlation identity for the Fisher information $J^\top J/\sigma^2$, after factoring the common weight $\rho_i$ out of each column. (ii) Holding $L$ fixed to first order requires $\delta\ln R=-\Delta E/R=-(\Delta E/R_0)e^{\kappa u}$. Match the constant, linear and quadratic Taylor coefficients of $e^{\kappa u}$ with $\ln10(\Delta a-\Delta g\,u-\Delta d\,u^2/2)$. The remainder, multiplied by $\rho$, is the stated change in $\ln L$. Then use $\kappa^2/\ln10=\gamma^2\ln10$. (iii) After projection on $\{1,u\}$, the $E$-column is proportional to $\frac{\kappa^2}{2}p_2+\frac{\kappa^3}{6}(u^3)_{\perp\{1,u\}}+O(\kappa^4)$, and $(u^3)_{\perp\{1,u\}}=c\,p_2+p_3$. The sine of its angle with $p_2$ is $\frac{\kappa}{3}\|p_3\|/\|p_2\|$ to leading order. The $d$-column's residual after removing the $E$-column therefore has norm $\frac{\ln10}{2}\cdot\frac{\kappa}{3}\|p_3\|$. For a uniform design on $[-W/2,W/2]$, $\|p_2\|^2/\|p_3\|^2=(2/W)^2\cdot175/45$, which gives the constants. ∎

**Reading Theorem 3.**
- *Curvature is a claim about the floor.* Any curvature-based slowdown claim is a claim about $E$, unless the data resolve a *cubic* component of $\ln L$ in $\log C$. At $\gamma=0.18$ and $W=3$, the $E$-free drift estimate is about 9 times noisier than one with $E$ known.
- *It is a property of the data.* $\varphi$ is a Fisher-information ratio, so the cost applies to every regular estimator, not to a particular fitting procedure.
- *Relation to the four-rung statistic.* The four-rung statistic $V$ of Proposition 5 is the exactly identified case: four rungs and four parameters. Its resolution in Table 6 already includes $\varphi\approx10.7$.
- *Absorption.* Item (ii) is also the mechanism behind the absorption we reported earlier: refitting a no-break law to data with a break raises $\hat E$ (Appendix B, P4).

### 3.5 Ladder tests

**Proposition 4 (three-rung ladder; revision 2).** Under $E+GC^{-\gamma}$, one-recipe compute-optimal rungs at $C_0,10C_0,100C_0$ have gaps that satisfy $g_2=10^{-\gamma}g_1$. The test $T=g_2-10^{-\hat\gamma}g_1$ borrows $\hat\gamma$ from a sweep. Its null is "no break *and* $\gamma$ transfers" (§5.5).

**Proposition 5 (four-rung ladder).** With rungs at $C_0,\dots,10^3C_0$ and $V=\ln g_1+\ln g_3-2\ln g_2$:
- (a) $V=0$ under $L=E+G'C^{-\gamma'}$ along the ladder, for any $E$, $G'$, $\gamma'$ and any shared constant penalty.
- (b) If the exponent falls from $\gamma$ to $\gamma-\delta$ at the second rung, then $V=\ln\frac{r'(1-r)}{r(1-r')}>0$, with $r=10^{-\gamma}$ and $r'=10^{-(\gamma-\delta)}$.
- (c) The delta-method variance is $\mathrm{Var}(V)=\sigma^2\sum_i(L_i\,\partial V/\partial L_i)^2$.

**Assumptions** (made explicit at the reviewer's request; quantified in §5.5):
- (A1) Every rung lies on one curve $E+G'C^{-\gamma'}$. This holds for compute-optimal rungs, and to within $|V|\le1.3\times10^{-4}$ for any *fixed* tokens-per-parameter ratio. It fails if the ratio drifts along the ladder.
- (A2) The per-run noise $\sigma$ is known from replicate seeds. Otherwise use $k\ge5$ rungs and the $F$ test of M0 against M1.
- (A3) Per-rung recipe deviations are well below $\sigma$.

*Proof* as in revision 3. (a) $g_1g_3=g_2^2$. (b) The gaps are $R_2(1-r)/r$, $R_2(1-r')$ and $R_2r'(1-r')$. (c) Differentiate. ∎

$V$ is the classical three-gap ratio, and we do not claim it is new.

## 4 Data and Methods

**Chinchilla runs.** We use Epoch AI's reconstruction of the 245 runs of Hoffmann et al. (2022) **[cited]**. We drop the five highest-loss runs, as Epoch does, which leaves 240. The fit minimises a Huber loss ($\delta_H=10^{-3}$) on log-loss, by BFGS from Hoffmann et al.'s 4,500-point grid. The residual SD is $7.52\times10^{-3}$ **[computed, Exp. 1]**.

**Pure-noise level (Exp. 28, new).** We estimate the non-smooth part of the residual in two ways.
- *Richer classes.* We add tensor-product polynomials of total degree 2–6 in standardised $(\log N,\log D)$ to the Chinchilla fit and report the ddof-corrected residual SD. BIC selects degree 4 (20 parameters).
- *Nearest neighbours.* We use the nearest-neighbour difference estimator of Exp. 9. Neighbours lie a median 0.05 dex apart in $(\log N,\log C)$.

**Theorem 2 computations (Exps. 22, 28).** For each frontier compute $C$, we minimise $d$ over $\theta_1$ subject to the frontier constraint (SLSQP, four starts, exact nonlinear model) and solve $d_{\min}=z$ for $P$.

**Porian et al. (2024) ladders (Exp. 27, new).** The authors release iso-FLOP minimum losses $L^*(C)$ at doubling budgets $1.25\times10^{16}$–$2.56\times10^{19}$ FLOP. Each budget has 6–15 model sizes and a bootstrap SD of $\ln L^*$. We extracted these from github.com/formll/resolving-scaling-law-discrepancies (commit 0dc60d9) with a restricted unpickler, and re-running the extraction on a fresh clone reproduces our CSVs byte for byte.
- *Primary ladders.* For each dataset (RefinedWeb, OpenWebText2) we use the four settings with standard FLOP counting and validation loss. In the authors' labels these are: long warm-up ("Counting last layer FLOPs"); "Correcting warmup"; "Cosine decay" (Chinchilla-style decay); and "Optimizer tuning (no decay)" (tuned AdamW, constant learning rate). These 8 ladders use disjoint runs.
- *Excluded budget.* One budget per long-warm-up ladder has an unresolved iso-FLOP minimum (bootstrap SD 0.08–0.09) and is dropped.
- *Secondary ladders.* The "Reproducing Kaplan" setting re-uses runs with another FLOP accounting and is reported as secondary.
- *Seed study.* It gives 7 seeds at each of 6 model sizes per dataset.

**Ladder fits and tests (Exps. 27, 29).**
- *Fitting.* M0 and M1 are fitted by *global* least squares on $\ln L$. We profile over $E$ on a 181-point grid of $\log(\min L-E)$ and refine every local minimum. For fixed $E$ the problem is well conditioned. A joint four-parameter optimiser started near the truth stalls on the ridge of Theorem 3 and understates the spread of $\hat d$; we found this while developing Exp. 29, and the global fitter is used throughout.
- *Tests.* We use the $F$ test ($k-4$ residual dof) and a one-sided "slowdown" test on $\hat d$. Both are calibrated by a parametric bootstrap under the fitted M0 with its own residual SD ($B=200$).
- *Intervals.* The profile-$F$ 95% interval for $d$ is computed on a grid over $[-0.15,0.15]$.
- *Combination.* The eight primary ladders are combined with Fisher's method.

**Law-free compute multipliers (Exp. 27).** For recipes $X$ and $Y$ on one dataset, we define $P_{XY}(C)=C/C'$, where $L_Y(C')=L_X(C)$, by log–log interpolation inside $Y$'s range. This is the compute penalty of $X$ measured against $Y$'s *observed* ladder rather than a fitted law, and it needs no $E$. $1/P_{XY}$ is the compute value of switching from $Y$ to $X$.

**Gadre et al. (2025).** We use their released losses, their Eq. (4), their five-run fitting set and C4 evaluation (Exps. 21–22). We also report the band at the ddof-corrected noise (Exp. 28).

**Monte Carlo.** Exp. 25 runs 1,000 replicates on the real 240-run design. Exp. 29 runs 400 replicates per cell with the global ladder fitter. Exps. 18 and 23 run 20,000 replicates per cell. Seeds are fixed; code and run order are in `code/README.md`; outputs are in `results/`.

## 5 Results

### 5.1 Frontier audits at the estimated noise level (Exps. 16, 22, 25, 28)

**How much of the public residual is noise?** The Chinchilla-form residual SD is $7.63\times10^{-3}$ (ddof-corrected). Adding polynomial surfaces lowers it to $6.26$, $5.15$, $4.35$, $4.24$ and $4.25\times10^{-3}$ for degrees 2–6. BIC selects degree 4. The nearest-neighbour estimate is $3.92\times10^{-3}$, of which digitisation quantisation contributes $1.7\times10^{-3}$ **[computed, Exps. 9, 28]**. The pure-noise SD is therefore about $3.9$–$4.4\times10^{-3}$, and 67–74% of the residual variance is smooth misfit. This agrees with the 73% reported earlier.

**Table 3b.** Theorem 2 on the 240-run Chinchilla design. Each cell gives the largest penalty that no level-5% test detects, uniformly over the law class, with power above 50% (80% in parentheses), for a run landing exactly on the forecast and measured without error. Theorem 1 at the Cramér–Rao $s$ is in brackets **[computed, Exps. 22, 28]**.

| sweep noise model | $\mathrm{sd}_{\rm CR}(\ln\hat E)$ | $10^{25}$ | $10^{26}$ | $5\times10^{26}$ | $9.4\times10^{26}$ | $10^{28}$ |
|---|---|---|---|---|---|---|
| all residual as noise, $7.52\times10^{-3}$ | 0.0095 | 2.5 (3.8) [2.7] | 4.5 (8.1) [5.0] | 7.7 (16) [8.8] | 9.7 (22) [11.3] | 28 (79) [35] |
| **richer class (BIC), $4.35\times10^{-3}$** | — | 1.77 (2.3) [1.80] | 2.6 (3.9) [2.7] | **3.7 (6.2) [3.9]** | **4.3 (7.8) [4.6]** | 9.1 (21) [10.1] |
| **nearest-neighbour rough, $3.92\times10^{-3}$** | — | 1.68 (2.1) [1.70] | 2.4 (3.4) [2.4] | **3.3 (5.4) [3.4]** | **3.8 (6.6) [4.0]** | 7.7 (16) [8.3] |
| iid $3\times10^{-3}$ (hypothetical) | 0.0038 | 1.5 (1.8) [1.5] | 2.0 (2.7) [2.0] | 2.6 (3.8) [2.6] | 2.9 (4.5) [3.0] | 5.1 (9.8) [5.4] |
| iid $10^{-3}$ (hypothetical) | 0.0013 | 1.15 (1.23) [1.15] | 1.27 (1.43) [1.27] | 1.40 (1.65) [1.41] | 1.47 (1.76) [1.47] | 1.84 (2.45) [1.86] |

**Reading Table 3b.**
- *What the public data allow.* If the smooth misfit could be modelled perfectly by a richer class, the remaining noise allows no test to detect penalties below 3.3–3.7× at $5\times10^{26}$ FLOP or 3.8–4.3× at $9.4\times10^{26}$ FLOP. Epoch AI's estimate for the largest run in its database is $9.4\times10^{26}$ FLOP. The resolvable effective compute at that scale is $2.2$–$2.5\times10^{26}$ **[computed, Exp. 28]**.
  - These numbers are *favourable* to detection. They assume the smooth structure is modelled without cost, and that the frontier run's loss is known exactly.
  - If the misfit is instead treated as noise (round-3 headline), the limits are 7.7× and 9.7×.
  - The honest statement is the range, roughly 3–10× at today's frontier.
- *The design is not the binding constraint.* The same 240 $(N,D)$ points with noise $10^{-3}$ would resolve about 1.5×. Labs with clean internal sweeps are not bound by these numbers, as the reviewer notes. The impossibility result concerns what *public* evidence can establish.

**Bootstrap audit (Table 3; unchanged from revision 3).** The nonparametric certification bound includes misspecification. A run at about $10^{27}$ FLOP that lands exactly on the 240-run law's forecast certifies (95%) only $1.7$–$5.6\times10^{25}$ FLOP of effective compute. Its 50%-power resolutions at $5\times10^{26}$ are 21–40×. Restoring Epoch's five excluded runs lowers every quantity by one to three orders of magnitude.

| runs: resampling | $\mathrm{sd}(\ln\hat E)$ | $C^\dagger$ 50% / 80% power | $P_{\min}(5\times10^{26})$ 50% / 80% | certified at $5\times10^{26}$ / $10^{27}$ |
|---|---|---|---|---|
| 240: runs (iid) | 0.0144 | $7.6\times10^{26}$ / $7.3\times10^{25}$ | 21 / 64 | $3.8\times10^{25}$ / $5.6\times10^{25}$ |
| 240: compute bins | 0.0197 | $1.3\times10^{26}$ / $1.2\times10^{25}$ | 40 / 142 | $1.3\times10^{25}$ / $1.7\times10^{25}$ |
| 240: size groups | 0.0151 | $5.8\times10^{26}$ / $5.5\times10^{25}$ | 25 / 79 | $3.2\times10^{25}$ / $4.7\times10^{25}$ |
| 245: runs (iid) | 0.0232 | $6.6\times10^{24}$ / $7.8\times10^{23}$ | 224 / 1,000 | $4.3\times10^{24}$ / $5.3\times10^{24}$ |
| 245: compute bins | 0.0391 | $4.4\times10^{23}$ / $4.9\times10^{22}$ | 1,270 / 7,000 | $1.1\times10^{24}$ / $1.3\times10^{24}$ |
| 245: size groups | 0.0185 | $2.1\times10^{25}$ / $2.5\times10^{24}$ | 113 / 455 | $9.0\times10^{24}$ / $1.2\times10^{25}$ |

**Theorem 1 in Monte Carlo (Exps. 14, 24, 25).**
- *Low noise.* On non-saturated cells with independent noise, the closed form is within a median of 0.006 (maximum 0.05) of the Monte Carlo power.
- *High noise, real design.* On the real design at noise $7.52\times10^{-3}$, the Huber fit's $\mathrm{sd}(\ln\hat E)$ is 0.0114, against a Cramér–Rao value of 0.0095.
  - The *feasible* test with the plug-in Cramér–Rao $s$ has size 0.107.
  - With the Monte Carlo SD of the estimator, which is an oracle a real analyst does not have, the size is 0.062, and power matches the closed form within 0.03.

**Frontier anchor.** Epoch AI lists GPT-6 Astra at an estimated $9.4\times10^{26}$ FLOP ("Likely", about $5\times10^{26}$–$2\times10^{27}$) and Grok 4 at $5\times10^{26}$ ("Speculative") **[cited]**.

![Fig. 11](results/fig11_minimax_ladders.png)
*Figure 11. Left: Theorem 2 on the public Chinchilla design at noise $7.5\times10^{-3}$ (solid) with Theorem 1 at the Cramér–Rao $s$ (dashed). Right: size of the three-rung (borrowed-$\gamma$) and four-rung ladder tests under an exponent mismatch (Exp. 23). Table 3b adds the noise-calibrated rows.*

### 5.2 Theorem 3 holds numerically (Exp. 29a, c)

**Table 7.** Variance inflation $\varphi$ from leaving $E$ free, for ladders of $k$ compute-optimal rungs on the refit Chinchilla law. Cells give the exact Fisher value, then the leading-order value in parentheses; the last column gives the uniform formula $11.8/(\kappa W)$ at $W=3$. The final row gives $\mathrm{sd}(\hat d)$ at $\sigma=10^{-4}$ with $E$ free and with $E$ known, for $C_{\rm top}=5\times10^{26}$, $k=12$ **[computed, Exp. 29]**.

| $C_{\rm top}$, $k$ | $W=1$ | $W=2$ | $W=3$ | $W=4$ | $W=6$ | $11.8/(\kappa W)$ at $W=3$ |
|---|---|---|---|---|---|---|
| $10^{22}$, 4 | 32.6 (32.7) | 16.2 (16.3) | 10.6 (10.9) | 7.8 (8.1) | 5.0 (5.3) | 9.6 |
| $10^{22}$, 12 | 27.2 (27.3) | 13.6 (13.6) | 9.0 (9.1) | 6.7 (6.8) | 4.4 (4.5) | 9.6 |
| $5\times10^{26}$, 4 | 32.6 (32.7) | 16.2 (16.4) | 10.7 (11.0) | 7.9 (8.3) | 5.0 (5.7) | 9.6 |
| $5\times10^{26}$, 12 | 27.2 (27.3) | 13.6 (13.6) | 9.0 (9.1) | 6.7 (6.8) | 4.3 (4.5) | 9.6 |
| $5\times10^{26}$, 12: $\mathrm{sd}(\hat d)$, $E$ free / known | 0.26 / 0.0094 | 0.026 / 0.0019 | 0.0064 / 0.00071 | 0.0022 / 0.00033 | 0.00045 / 0.00011 | |

- **Accuracy of the leading order.** The leading-order $\varphi$ is within 0.2–4% of the exact value for $W\le3$, and within 13% at $W=6$. The leading-order $\mathrm{sd}(\hat d)$ is within 0.1–13%. The uniform formula is within 5–11% for $k\ge6$ and $W\ge2$.
- **Dependence on $\gamma$.** $\varphi$ scales as $1/\gamma$. At $W=3$, $k=12$ and $\rho\approx0.1$, the exact $\varphi$ is 32.4, 16.2, 8.9, 5.2 and 3.0 for $\gamma=0.05$, 0.1, 0.18, 0.3 and 0.5. The formula gives 34.3, 17.1, 9.5, 5.7 and 3.4.
- **The $W^{-3}$ law.** From $W=2$ to $W=4$, $\mathrm{sd}(\hat d)$ with $E$ free falls by a factor of 11.8, against $2^3=8$ predicted at fixed $\bar\rho$. The extra factor comes from the larger $\rho$ at the lower rungs of a wider ladder. With $E$ known, it falls by a factor of 5.8.
- **Frontier versus small scale.** At the frontier, $\bar\rho$ is small, so $\mathrm{sd}(\hat d)$ is 5.4 times larger at $C_{\rm top}=5\times10^{26}$ than at $10^{22}$ for the same design ($W=3$, $k=12$).
- **Equivalence (ii).** We fit M0 to noiseless data with drift $d$. The fitted $E$ rises by 0.0057, 0.0107 and 0.0190 at $C_{\rm top}=5\times10^{26}$ for $d=-0.005$, $-0.01$ and $-0.02$ per decade, against 0.0059, 0.0118 and 0.0237 predicted by the second-order exchange rate. After the refit, the largest log-residual is 3–6% of the drift's own effect (for example $6.5\times10^{-5}$ against $2.1\times10^{-3}$). The drift is absorbed almost entirely by the floor.

### 5.3 Free-floor drift fits are biased toward "slowing" (Exp. 29b)

The Fisher analysis is local. Globally, the $E$–$d$ ridge of Theorem 3 is long in one direction only. $E$ cannot exceed the smallest observed loss, which leaves room of only $R(C_{\rm top})$ above the truth. Below the truth it can fall to 0. Along the ridge, a lower floor pairs with a falling exponent (Theorem 3(ii)). Noise moves the least-squares optimum along the ridge, and more room lies on the "slowing" side.

**Table 8.** Global least-squares drift estimates on one-recipe compute-optimal ladders spanning 3 decades, with no drift ($d=0$; 400 replicates per cell). The Wald test is one-sided, rejects when $\hat d/\mathrm{sd}_{\rm Fisher}<-1.645$, and uses the Fisher SD at the true parameters. The LR test uses known $\sigma$ against $\chi^2_1$. The $F$ test estimates $\sigma$ **[computed, Exp. 29]**.

| $C_{\rm top}$, $k$, $\sigma$ | median $\hat d$ | $P(\hat d<0)$ | Wald "slowing" rate (nominal 0.05) | LR size | $F$ size |
|---|---|---|---|---|---|
| $10^{22}$, 6, $10^{-3}$ | −0.013 | 0.74 | 0.000 | 0.028 | 0.048 |
| $10^{22}$, 12, $10^{-3}$ | −0.013 | 0.71 | 0.000 | 0.022 | 0.020 |
| $10^{22}$, 12, $3\times10^{-4}$ | −0.003 | 0.68 | **0.41** | 0.052 | 0.050 |
| $5\times10^{26}$, 6, $10^{-4}$ | −0.013 | 0.72 | **0.51** | 0.052 | 0.055 |
| $5\times10^{26}$, 12, $10^{-4}$ | −0.008 | 0.69 | **0.48** | 0.055 | 0.050 |
| $5\times10^{26}$, 12, $3\times10^{-5}$ | −0.002 | 0.64 | **0.40** | 0.060 | 0.062 |

- **Point estimates.** Under no drift, the estimated exponent falls in 64–74% of replicates.
- **Wald test.** Whenever the Fisher SD is small enough for a Wald test to fire at all (four of six cells), it declares a slowdown in 40–51% of replicates at the nominal 5% level.
- **LR and $F$ tests** keep their size (0.02–0.06). With $\sigma$ at $10^{-3}$ in the $10^{22}$ ladders, the Wald test never fires because the Fisher SD (0.012–0.015) exceeds the spread of $\hat d$.
- **Power.** The valid tests are weak. Against $d=-2\,\mathrm{sd}_{\rm Fisher}$, the size-adjusted LR power is 0.30–0.54, and the $F$ test rejects 4–44% of the time. A known-$\sigma$ Wald test would have power 0.52 if the estimator were Gaussian.

The practical consequence is concrete. A curvature fit that leaves $E$ free and reports "the exponent is falling, $\hat d<0$ with $|\hat d|$ above its standard error" is what one expects to see about half the time with no slowdown at all. The evidence must come from a calibrated LR or $F$ test, or from a parametric bootstrap of $\hat d$ under M0.

### 5.4 Public ladders: no calibrated evidence of a falling exponent; levers are scale-dependent (Exp. 27)

**Seed noise.** The seed-to-seed SD of $\ln L$ falls with model size. For 0.3–1.5M non-embedding parameters on short runs it is $1.1\times10^{-3}$–$1.2\times10^{-2}$. At 3.6M, 11M and 33M parameters it is $1.2\times10^{-3}$, $8.8$–$8.9\times10^{-4}$, and $5.4\times10^{-4}$ (RefinedWeb) or $8.4\times10^{-4}$ (OpenWebText2). Each estimate is from 7 seeds; for example, the 95% interval at 33M on RefinedWeb is $[3.5\times10^{-4},1.2\times10^{-3}]$ **[computed, Exp. 27a]**. These are the first public per-run noise anchors we use for ladders. They are 5–10× above the $10^{-4}$ that Table 6 needs for sharp exponent tests, and they are measured at small scale.

**Table 9.** $E$-free, $\gamma$-free drift tests on the eight primary ladders of Porian et al. (2024). $\hat d$ is the change of the local exponent per decade (global least squares). The column "null $P(\hat d<0)$" is the fraction of bootstrap replicates under the fitted M0, with no drift, that show a falling exponent. $p_{\rm slow}$ and $p_F$ are bootstrap-calibrated. Profile intervals are resolved on a grid of step 0.005 **[computed, Exp. 27b]**.

| dataset: recipe | $k$ | $\hat\gamma_{\rm M0}$ | resid. SD (reported SD) | $\hat d$ [95% profile CI] | null $P(\hat d<0)$ | $p_{\rm slow}$ | $p_F$ | $\varphi$ |
|---|---|---|---|---|---|---|---|---|
| RW: long warm-up | 10 | 0.317 | $7.3\times10^{-3}$ ($5.5\times10^{-4}$) | −0.043 [−0.070, +0.045] | 0.69 | 0.33 | 0.18 | 5.5 |
| RW: short warm-up | 12 | 0.237 | $7.0\times10^{-3}$ ($5.2\times10^{-4}$) | −0.024 [−0.035, +0.015] | 0.70 | 0.44 | 0.12 | 6.1 |
| RW: + Chinchilla cosine | 12 | 0.227 | $9.1\times10^{-3}$ ($5.2\times10^{-4}$) | −0.022 [−0.035, +0.025] | 0.64 | 0.34 | 0.13 | 6.4 |
| RW: tuned, constant LR | 12 | 0.090 | $7.5\times10^{-4}$ ($5.2\times10^{-4}$) | −0.0035 [−0.005, +0.005] | 0.52 | 0.24 | 0.30 | 16.3 |
| OWT2: long warm-up | 10 | 0.312 | $7.3\times10^{-3}$ ($2.8\times10^{-3}$) | −0.041 [−0.065, +0.035] | 0.67 | 0.34 | 0.17 | 5.6 |
| OWT2: short warm-up | 12 | 0.249 | $8.4\times10^{-3}$ ($2.6\times10^{-3}$) | −0.026 [−0.040, +0.020] | 0.66 | 0.44 | 0.12 | 5.8 |
| OWT2: + Chinchilla cosine | 12 | 0.230 | $9.5\times10^{-3}$ ($2.7\times10^{-3}$) | −0.022 [−0.035, +0.030] | 0.62 | 0.42 | 0.19 | 6.3 |
| OWT2: tuned, constant LR | 12 | 0.104 | $1.4\times10^{-3}$ ($2.7\times10^{-3}$) | −0.0047 [−0.005, +0.005] | 0.54 | 0.21 | 0.10 | 14.2 |

**Findings.**
1. **All eight point estimates say "slowing", and this is not evidence.**
   - Every $\hat d$ is negative. Under the calibrated null, each ladder produces $\hat d<0$ with probability 0.52–0.70, and the null median of $\hat d$ lies close to the observed value (for example −0.023 against −0.024 for RW short warm-up).
   - The one-sided calibrated $p$-values are 0.21–0.44, and Fisher's combination over the eight disjoint ladders gives $p=0.35$. Dropping the two smallest budgets gives 0.31.
   - Every profile interval contains 0.
   - This is the pattern §5.3 predicts.
2. **The cleanest ladders bound the drift tightly.**
   - The two tuned, constant-LR ladders fit M0 to within their reported per-budget uncertainty: residual SD $7.5\times10^{-4}$ and $1.4\times10^{-3}$, against reported SDs of $5.2\times10^{-4}$ and $2.7\times10^{-3}$, and seed SDs of $5$–$9\times10^{-4}$ at the largest sizes.
   - Their 95% profile intervals on the exponent drift contain $[-0.005,+0.005]$ and lie inside $(-0.010,+0.010)$ per decade (the profile grid has step 0.005), despite a variance inflation of 14–16 from leaving $E$ free.
   - At this scale, then, the tuned recipe's exponent changes by less than about 0.03 across the whole 3.3-decade ladder.
3. **The other ladders do not fit any smooth saturating law well.** Their residual SDs are 7–9.5 times the reported per-budget SD on RefinedWeb and 2.6–3.5 times on OpenWebText2. The Fisher-combined bootstrap $F$ test gives $p=0.020$ over all budgets but 0.137 without the two smallest. The misfit is therefore concentrated at the smallest budgets, where the iso-FLOP minima are least stable (Fig. 12, left). It is not a systematic bend at the top.
4. **The four-rung statistic agrees.** On every geometric four-rung sub-ladder (ratio 8, $W=2.7$ decades), $|z(V)|\le1.70$, using each ladder's own residual SD as $\sigma$.

**Table 10.** Law-free compute penalty $P_{XY}(C)$ of recipe $X$ against recipe $Y$'s observed ladder. $P<1$ means $X$ is worth $1/P$ in compute. Values are RefinedWeb / OpenWebText2 **[computed, Exp. 27c]**.

| change ($X$ vs $Y$) | $1.25\times10^{16}$ | $2.5\times10^{16}$ | $10^{17}$ | $10^{18}$ (approx.) | $6.4\times10^{18}$ | $2.56\times10^{19}$ | slope of $\log_{10}P$ per decade |
|---|---|---|---|---|---|---|---|
| short vs long warm-up | — | 0.37 / 0.41 | 0.49 / 0.51 | 0.74–0.79 / 0.71–0.82 | 0.98 / 0.98 | 1.00 / 1.00 | +0.15 / +0.14 |
| Chinchilla vs Kaplan cosine | — / 0.99 | 1.16 / 1.06 | 0.96 / 0.93 | 0.79–0.70 / 0.76–0.66 | 0.54 / 0.54 | — | −0.13 / −0.11 |
| tuned const-LR vs Chinchilla cosine | 0.30 / 0.32 | 0.41 / 0.44 | 0.66 / 0.70 | 1.10–1.27 / 1.19–1.37 | 1.65 / 1.68 | 2.10 / 2.03 | +0.25 / +0.23 |

(The $10^{18}$ column gives the values at $8\times10^{17}$ and $1.6\times10^{18}$. "—" means the matching loss lies outside $Y$'s observed range.)

**Findings.**
1. **Levers drift.**
   - Correcting the warm-up is worth 2.4–2.7× at $2.5\times10^{16}$ FLOP and nothing (1.00) at $2.56\times10^{19}$.
   - Chinchilla-style cosine decay is worth nothing at $2.5\times10^{16}$ and 1.85× at $6.4\times10^{18}$.
   - Tuned constant-LR training is worth 3.1–3.3× at $1.25\times10^{16}$ relative to cosine decay, but costs a factor 2.0–2.1 at $2.56\times10^{19}$. Constant LR without a final decay leaves loss on the table at large budgets.
   - The two datasets agree to within about 10% at every budget.
2. **In Definition 1's terms,** none of these levers is a constant compute penalty. Each changes the *slope* of the loss curve over the observed range, so it acts as a change of the effective exponent across recipes. This is the kind of difference Proposition 4's borrowed-$\gamma$ test cannot separate from a break (§5.5).
3. **For the "next growth point" question,** a lever's value measured at one scale does not transfer to another. Over three decades the drift is 0.11–0.25 decades of compute per decade. The ranking can invert: at $10^{16}$ FLOP tuning beats decay, and at $10^{19}$ it is the reverse.

![Fig. 12](results/fig12_public_ladders.png)
*Figure 12. Porian et al. ladders. Left: $E$-free gap exponents between adjacent doublings; the scatter at the smallest budgets is the source of the misfit. Middle: global M1 fits of the local exponent (every slope negative, none significant after calibration). Right: law-free compute penalties of recipe changes against $C$.*

### 5.5 Ladder tests under realistic deviations (Exps. 23, 29d–e)

**Three-rung test (Prop. 4) under exponent mismatch.** With no break but a recipe exponent smaller by 0.01, the size is 0.25–0.29 at $\sigma=10^{-4}$ (Exp. 23). Table 10 shows that recipe changes alter the effective exponent by more than this, so the three-rung test is a test of "no break *and* $\gamma$ transfers".

**Table 6.** Four-rung test (Prop. 5): smallest within-ladder exponent loss $\delta$ resolved at 50% (80%) power, with the break at the second rung, compared with the three-rung test **[computed, Exp. 23]**.

| $\sigma$ per run | $C_{\rm top}=10^{26}$: 4-rung / 3-rung | $5\times10^{26}$ | $10^{27}$ |
|---|---|---|---|
| $3\times10^{-5}$ | 0.0014 (0.0021) / 0.012 (0.018) | 0.0018 (0.0028) / 0.013 (0.019) | 0.0021 (0.0031) / 0.013 (0.019) |
| $10^{-4}$ | 0.0046 (0.0070) / 0.015 (0.023) | 0.0060 (0.0092) / 0.017 (0.026) | 0.0068 (0.010) / 0.018 (0.028) |
| $3\times10^{-4}$ | 0.014 (0.021) / 0.032 (0.054) | 0.018 (0.028) / 0.044 (0.086) | 0.021 (0.032) / 0.050 (–) |

Under exact assumptions, the Monte Carlo size of the four-rung test is 0.048–0.052 for every exponent mismatch in $[-0.02,0.02]$, and 0.049–0.050 under a constant penalty. Independent per-rung offsets of $10^{-3}$ inflate the size to 0.31–0.43.

**Table 11.** Four-rung $V$ on the refit Chinchilla law when allocation departs from compute-optimal ($C_{\rm top}=5\times10^{26}$; $M$ = tokens per parameter). The last column is the power against Table 6's 50%-power break **[computed, Exp. 29d]**.

| allocation along the ladder | $V$ (no break) | size at $\sigma=10^{-4}$ / $3\times10^{-4}$ | power at $\delta_{50}$: $10^{-4}$ / $3\times10^{-4}$ |
|---|---|---|---|
| compute-optimal | 0.0000 | 0.050 / 0.050 | 0.50 / 0.49 |
| fixed $M=20$ / 100 / 1000 | $+1.3/+1.2/+0.8\times10^{-4}$ | 0.050–0.051 / 0.050 | 0.50–0.66 / 0.49–0.65 |
| $M$ drifts 20→100 | +0.011 | 0.12 / 0.07 | 0.66 / 0.53 |
| $M$ drifts 20→200 | +0.022 | 0.21 / 0.09 | 0.77 / 0.56 |
| $M$ drifts 20→600 | +0.044 | 0.46 / 0.13 | 0.91 / 0.60 |
| top rung over-trained 2× | −0.015 | 0.012 / 0.032 | 0.26 / 0.40 |
| top rung over-trained 5× | −0.085 | 0.000 / 0.003 | 0.00 / 0.10 |

- **Fixed ratios preserve the null.** Any ladder with a *fixed* tokens-per-parameter ratio keeps $|V|\le1.3\times10^{-4}$ and size 0.05. This is the design fix we recommend.
- **Drifting ratios break it.** A ratio that drifts upward along the ladder mimics a slowdown (size up to 0.46). An over-trained top rung masks one: power falls from 0.50 to 0 at 5× over-training. These numbers reproduce the reviewer's calculation.

**Unknown $\sigma$ (Exp. 29b).** With $k\ge5$ rungs, $\sigma$ can be estimated from the residuals and M0 tested against M1 by $F$ with $k-4$ dof. Its size is 0.05–0.06 at $k=12$ (Table 8), but it loses power relative to known $\sigma$. With $k=6$ and 2 residual dof, it rejects only 8% of the time against $d=-2\,\mathrm{sd}_{\rm Fisher}$ at the frontier, against 28% with $k=12$. Replicate seeds at each rung (A2) are the cheaper route.

**Feasibility.** Sharp exponent tests need per-run noise near $10^{-4}$, fixed allocation, and per-rung recipe deviations well below that. The public seed anchors are 5–10× higher at ≤33M parameters (§5.4). The recipe-sensitivity anchors are higher still: in Gadre et al.'s data, the best versus second-best warm-up gap has median $2.4\times10^{-3}$, and the SD across head counts has median $8.1\times10^{-3}$ (Exp. 15). Whether frontier labs reach $10^{-4}$ is not public.

### 5.6 Real forecasts in compute units: Gadre et al.'s own law (Exps. 21, 22, 28)

**Table 4.** Held-out runs forecast with *their* Eq. (4) and *their* five-run fitting set (C4 eval loss) **[computed, Exp. 21]**.

| training set: held-out run | $C$ (FLOP) | rel. error | $\hat\rho$ | $\hat P$ | $P$ for ±0.7% |
|---|---|---|---|---|---|
| C4: 1.4B, $M=20$ | $2.5\times10^{20}$ | −0.78% | 0.43 | 1.16 | 1.14 / 0.87 |
| C4: 1.4B, $M=80$ | $1.0\times10^{21}$ | +1.50% | 0.40 | 0.73 | 1.15 / 0.87 |
| C4: 6.9B, $M=20$ | $5.7\times10^{21}$ | −4.30% | 0.34 | 2.79 | 1.18 / 0.84 |
| RedPajama: 1.4B, $M=20$ | $2.5\times10^{20}$ | −0.11% | 0.34 | 1.02 | 1.16 / 0.86 |
| RedPajama: 1.4B, $M=640$ | $8.0\times10^{21}$ | +0.71% | 0.27 | 0.82 | 1.21 / 0.83 |
| RedPajama: 6.9B, $M=20$ | $5.7\times10^{21}$ | +0.73% | 0.25 | 0.80 | 1.23 / 0.81 |
| RefinedWeb: 1.4B, $M=20$ | $2.5\times10^{20}$ | −0.56% | 0.37 | 1.13 | 1.16 / 0.86 |
| RefinedWeb: 1.4B, $M=320$ | $4.0\times10^{21}$ | −0.01% | 0.32 | 1.00 | 1.19 / 0.84 |
| RefinedWeb: 6.9B, $M=20$ | $5.7\times10^{21}$ | −1.62% | 0.28 | 1.56 | 1.21 / 0.82 |

**Findings.**
1. **We reproduce their 0.7%.** The RedPajama forecasts are 0.71% and 0.73% off. In compute units, every RedPajama and RefinedWeb held-out run is within a factor 1.56.
   - The C4 6.9B run misses by −4.3% (2.8×). Its learning rate and weight decay differ from the fitting runs, but the other two 6.9B runs share those settings and miss by much less. The recipe change is therefore at most a partial explanation, and we do not have a complete one.
2. **What five runs can establish.** The in-sample residual SD of the five-run fits is $2.6\times10^{-3}$ with ddof = 0. A four-parameter fit to five points leaves one residual degree of freedom, so the ddof-corrected value is $5.8\times10^{-3}$, and it is essentially unidentified.
   - At $5.8\times10^{-3}$, no level-5% test has power above 50% against a 6.9B penalty anywhere in $[0.11,3.4]$: C4 $[0.14,3.12]$, RedPajama $[0.11,3.40]$, RefinedWeb $[0.12,3.35]$ **[computed, Exp. 28]**.
   - At $2.6\times10^{-3}$ the band is $[0.45,1.86]$; at $10^{-3}$ it is $[0.75,1.29]$.
   - Accurate forecasts over 2.5 decades from five runs are therefore consistent with the target run being up to about 3× worse or 9× better in compute.
3. **The same accuracy is worth less at the frontier.** A fixed relative loss error $\epsilon$ is worth $(1+\epsilon/\rho)^{1/\gamma}$ in compute. On the Chinchilla law, 0.7% is worth 1.26× at $5.7\times10^{21}$, 3.96× at $5\times10^{26}$ and 4.56× at $9.4\times10^{26}$ FLOP **[computed, Exp. 24]**.

### 5.7 Design law (Exps. 15, 16c, 17a; condensed)

Theorem 1(iii) makes the reach of a forecast check $\log_{10}(C^\dagger/C_{\rm hi})=\gamma^{-1}\log_{10}(R(C_{\rm hi})/kE)$. For 3-decade sweeps of 240 runs ($\sigma_w=3\times10^{-4}$), the reach is 12.0–12.5 decades with no per-budget offset. It is 8.9–10.8, 6.0–8.3 and 3.3–5.7 decades with offsets $\sigma_b$ of $3\times10^{-4}$, $10^{-3}$ and $3\times10^{-3}$. Spreading runs over more budgets helps: $\mathrm{sd}(\ln\hat E)\propto\sigma_b^{1.00}K^{-0.38}$ (Table 5 in revision 3; Figure 9). For the in-sweep break test at $n=240$, the power at $\delta=0.02$ is 0.09–0.43 across 6–120 budgets (95% Wilson intervals in `results/exp17_log.txt`).

## 6 Discussion

**Is pretraining scaling slowing down?** In the mechanical sense, yes, by construction: 0.66× per decade. In the genuine sense, the public loss evidence gives no calibrated support, and it is weak in a way we can now state precisely.
- *Forecast misses.* The best public sweep cannot resolve, by any test, compute penalties smaller than about 3–4× at today's frontier, and 8–10× if its misfit is noise (§5.1).
- *Curvature.* By Theorem 3, curvature is interchangeable with the floor to second order, and leaving the floor free costs about $5/(\gamma W)$ in precision.
- *Direction of the error.* Because the confounding ridge is asymmetric, naive free-floor curvature fits lean toward "slowing" (§5.3).
- *Public ladders.* On the only public multi-recipe compute-optimal ladders, every point estimate leans that way, and calibration shows this is the predicted bias, not a signal. The cleanest ladders bound the exponent drift to within $\pm0.010$ per decade at $10^{16}$–$10^{19}$ FLOP (§5.4).

None of this shows that frontier scaling is *not* slowing. It shows that the loss-curve arguments commonly offered for a slowdown do not establish it, and it says what evidence would.

**Where is the next growth point?** The candidate levers (recipe, data quality, repetition and regularisation, synthetic data, algorithms) act as compute multipliers on the loss curve. Two results bear on how to rank them.
- *Their loss signal is small.* By Lemma 1, a 2× multiplier moves frontier log-loss by 0.0033 at $5\times10^{26}$ FLOP. Matched A/B contrasts at one scale cancel $E$ and resolve multipliers of 1.43× at difference noise $10^{-3}$ (Exp. 20).
- *Their value drifts with scale.* On public ladders, three recipe changes drift by 0.11–0.25 decades of compute per decade, and one ranking inverts within three decades (Table 10). Small-scale lever rankings do not transfer, and a lever's value is only defined *at a scale*.

The levers should therefore be ranked by matched contrasts at, or near, the target scale. If they are measured at several scales, the trend in $1/P$ is the quantity of interest. We do not rank the levers, and we say nothing quantitative about RL or inference-time scaling.

**Recommendations.**
1. Report forecast checks in compute units, with $P_{\min}$ or the Theorem 2 band.
2. Never report a free-floor curvature or broken-power-law fit as evidence of slowing without a calibrated test (parametric bootstrap under the no-drift model). Report $\varphi$.
3. Build exponent ladders with fixed tokens-per-parameter ratios, replicate seeds, and as many decades as possible, since precision scales as $W^3$.
4. Measure levers as law-free multipliers $1/P_{XY}(C)$ at several scales, and report their slope.

### 6.1 Falsifiable predictions

- **P1 (ceiling).** Far beyond a sweep, compute-equivalent forecast errors approach the Theorem 2 band.
- **P2 (budget allocation).** $\mathrm{sd}(\ln\hat E)\propto K^{-0.38}$ when per-budget offsets dominate.
- **P3 (direction of naive curvature claims).** On ladders with no true drift, free-floor point estimates of exponent drift are negative more often than positive, with probability 0.6–0.75 at $W\approx3$. Published broken-power-law fits that leave $E$ free should therefore over-report slowdowns relative to speedups.
- **P4 (absorption).** Refitting a no-drift law to data with drift raises $\hat E$ by about $|d|R_0/(\gamma^2\ln10)$.
- **P5 (lever drift).** Compute multipliers of recipe changes measured at two scales a decade apart differ by more than 1.25× for typical recipe changes. This held for all three changes in Table 10.

## 7 Limitations

- **Functional forms.** Theorems 1–2 are stated for parametric classes, and Theorem 3 for the drift model M1, where the drift is linear in $\log C$. A drift of another shape (for example a sharp break) enters through a different curvature column, and its inflation factor differs. The score identity (i) holds for any drift parametrisation, but the constants in (iii) are specific to M1. If the true curve does not saturate at a constant $E$, "floor" is a property of the fitted model.
- **Noise level in Theorem 2.** The pure-noise estimate ($3.9$–$4.4\times10^{-3}$) assumes the smooth misfit could be modelled perfectly by a richer class. Whether a realistic richer class recovers that information is open, and that is why we report the range up to 7.7–9.7×. Non-Gaussian noise is not covered.
- **Monte Carlo of §5.3.** It uses one drift model, one width ($W=3$) and Gaussian noise, with 400 replicates per cell (Monte Carlo SE about 0.025 on a rate of 0.5). The direction of the bias follows from the bound $E<\min L$ and is generic. Its size depends on the design.
- **Porian ladders.** These are small: $10^{16}$–$2.6\times10^{19}$ FLOP and models up to about 0.7B parameters. Their "rungs" are interpolated iso-FLOP minima, not single runs, and their uncertainties are the authors' bootstrap SDs. Six of the eight ladders misfit any smooth saturating law at the smallest budgets. The bootstrap calibration uses each ladder's own residual SD, which is conservative when misfit inflates it. Our null results say nothing about $10^{24}$–$10^{27}$ FLOP.
- **Law-free multipliers.** These are point estimates by interpolation between doubling budgets. We did not propagate rung uncertainty. Agreement between the two datasets, to about 10%, is our only replication. The const-LR comparison confounds tuning with the absence of decay, as in the source.
- **Ladders at the frontier.** Feasibility requires per-run noise near $10^{-4}$, fixed allocation, and recipe deviations well below that. Public anchors are 5–10× noisier at small scale.
- **Scope.** We study pretraining cross-entropy on fixed evaluation distributions, not downstream capability, RL or inference-time scaling. We trained no models, and P1–P5 are predictions.

## 8 Conclusion

Two kinds of loss evidence are offered for a pretraining slowdown, and both are confounded with the irreducible loss. For forecast misses, the confounding sets an information limit. On the best public sweep, no test resolves penalties below roughly 3–4× in compute at today's frontier, or about 8–10× if its misfit is noise. For curvature, the confounding is an exact identity: a falling exponent and a higher floor agree to second order. Precision drops by about $5/(\gamma W)$, and naive free-floor fits lean toward reporting a slowdown. Calibrated tests on public compute-optimal ladders find no falling exponent, and they bound it to within $\pm0.010$ per decade on the cleanest ladders. The same ladders show that recipe levers are compute multipliers whose value changes by an order of magnitude over three decades. The next growth points therefore have to be measured at the scale where they are meant to pay off.

## Appendix A: Frontier of the refit law

**Table A1** **[computed, Exp. 1]**. Fit: $E=1.8172$, $A=477.8$, $B=2143.4$, $\alpha=0.3473$, $\beta=0.3672$, $\gamma=0.1785$ (80% bootstrap interval $[0.173,0.186]$). Rows at $10^{23}$ and above are extrapolations.

| $C$ (FLOP) | $L^*$ | $R=L^*-E$ | $\rho$ | gain from next 10× |
|---|---|---|---|---|
| $10^{21}$ | 2.304 | 0.487 | 0.211 | 0.164 |
| $10^{23}$ | 2.031 | 0.214 | 0.105 | 0.072 |
| $10^{25}$ | 1.911 | 0.094 | 0.049 | 0.032 |
| $10^{27}$ | 1.859 | 0.041 | 0.022 | 0.014 |

## Appendix B: Retained results from revisions 1–3 (condensed)

**In-sweep analysis of the Chinchilla runs (Exps. 2, 8, 9, 9b, 17).** The calibrated in-sweep test rejects the five-parameter form on the 240 runs ($p=1/301$). A two-break fit with post hoc breakpoints gives local exponents 0.187, 0.166 and 0.175. The top-segment change is $-0.009$ (95% compute-bin CI $[-0.075,0.015]$), so the data show no slowdown at the top of their range.

**Data-wall milestones (Exps. 4, 10, 11).** Under the Muennighoff et al. (2023) law with a consistent excess-parameter threshold, compute efficiency falls to 50% at $71\times C_{\rm wall}$ for every unique-data stock $U$. Under Lovelace et al. (2026) fits, it falls to 50% at 28–36× for $U\ge10^{10}$. These are extrapolations of 2–6 decades.

**Exp. 25 detail.** The plug-in Cramér–Rao test is the feasible one (size 0.107). The "own-$s$" variant uses the Monte Carlo SD, which is an oracle.

**Corrections across revisions.**
- *Revision 4.*
  - The Theorem 2 headline is restated as a range and as a uniform (minimax) statement.
  - The Gadre noise is ddof-corrected.
  - The Ho et al. figure is attributed to the arXiv version.
  - The rung-offset size is corrected to 0.31–0.43, and the four-rung Monte Carlo size to 0.048–0.052.
  - A joint-optimiser artefact found during Exp. 29 development is avoided by the global profile fitter.
- *Revision 3.* The Chinchilla-form Gadre analysis is withdrawn as a headline, and the three-rung ladder is no longer called decisive.
- *Revision 2.* The mechanism power comparison is withdrawn.

## References

All entries were checked to exist by web search in November–December 2026.

1. Besiroglu, T., Erdil, E., Barnett, M., & You, J. (2024). *Chinchilla Scaling: A replication attempt.* arXiv:2404.10102. Data: github.com/epoch-research/analyzing-chinchilla.
2. Bryant, C. M., & Liu, H. (2026). *Practical Scaling Laws: Converting Compute into Performance in a Data-Constrained World.* arXiv:2605.09189.
3. Caballero, E., Gupta, K., Rish, I., & Krueger, D. (2023). *Broken Neural Scaling Laws.* ICLR 2023. arXiv:2210.14891.
4. Choshen, L., Zhang, Y., & Andreas, J. (2025). *A Hitchhiker's Guide to Scaling Law Estimation.* ICML 2025. arXiv:2410.11840.
5. DeepSeek-AI (2025). *DeepSeek-R1 incentivizes reasoning in LLMs through reinforcement learning.* Nature. doi:10.1038/s41586-025-09422-z.
6. Epoch AI (2026). *Notable AI Models* (database, consulted December 2026). GPT-6 Astra: 9.4e26 FLOP, "Likely", about 5e26–2e27; Grok 4: 5e26 FLOP, "Speculative".
7. Gadre, S. Y., Smyrnis, G., Shankar, V., et al. (2025). *Language models scale reliably with over-training and on downstream tasks.* ICLR 2025. arXiv:2403.08540. Data: github.com/mlfoundations/scaling.
8. Hernandez, D., et al. (2022). *Scaling Laws and Interpretability of Learning from Repeated Data.* arXiv:2205.10487.
9. Ho, A., Besiroglu, T., Erdil, E., Owen, D., Rahman, R., Guo, Z. C., Atkinson, D., Thompson, N., & Sevilla, J. (2024). *Algorithmic progress in language models.* NeurIPS 2024. arXiv:2403.05812 (figures quoted from v1).
10. Hoffmann, J., Borgeaud, S., Mensch, A., et al. (2022). *Training Compute-Optimal Large Language Models.* NeurIPS 2022. arXiv:2203.15556.
11. *Improving Data-Constrained Scaling with Hyperparameter Transfer and Ensembling* (2026). arXiv:2610.37842.
12. Kaplan, J., McCandlish, S., Henighan, T., et al. (2020). *Scaling Laws for Neural Language Models.* arXiv:2001.08361.
13. Kim, K., Kotha, S., Liang, P., & Hashimoto, T. (2025). *Pre-training under infinite compute.* arXiv:2509.14786.
14. Kricheli, J. S., Reid, A. L., Sarkar, S., Gandikota, V., & Shakarian, P. (2026). *Tokens-per-Parameter Coverage Is Critical for Robust LLM Scaling Law Extrapolation.* NeurIPS 2026. arXiv:2605.08541.
15. Le Cam, L. (1973). *Convergence of estimates under dimensionality restrictions.* Annals of Statistics 1, 38–53.
16. Lovelace, J., Belardi, C., Kundurthy, S., Sudhakar, S., & Weinberger, K. Q. (2026). *Prescriptive Scaling Laws for Data Constrained Training.* arXiv:2605.01640.
17. Lu, C.-P. (2026). *Continued AI Scaling Requires Repeated Efficiency Doublings.* arXiv:2603.28507.
18. Muennighoff, N., Rush, A. M., Barak, B., et al. (2023). *Scaling Data-Constrained Language Models.* NeurIPS 2023. arXiv:2305.16264.
19. Neyman, J., & Pearson, E. S. (1933). *On the Problem of the Most Efficient Tests of Statistical Hypotheses.* Phil. Trans. R. Soc. A 231, 289–337.
20. Pearce, T., & Song, J. (2024). *Reconciling Kaplan and Chinchilla Scaling Laws.* TMLR 2024. arXiv:2406.12907.
21. Porian, T., Wortsman, M., Jitsev, J., Schmidt, L., & Carmon, Y. (2024). *Resolving Discrepancies in Compute-Optimal Scaling of Language Models.* NeurIPS 2024. arXiv:2406.19146. Data: github.com/formll/resolving-scaling-law-discrepancies.
22. Qin, T., Hamidieh, K., & Alvarez-Melis, D. (2026). *Bridging Compute- and Data-Optimal Pretraining.* arXiv:2607.25271.
23. Ruan, Y., Maddison, C. J., & Hashimoto, T. (2024). *Observational Scaling Laws and the Predictability of Language Model Performance.* NeurIPS 2024. arXiv:2405.10938.
24. Snell, C., Lee, J., Xu, K., & Kumar, A. (2024). *Scaling LLM Test-Time Compute Optimally can be More Effective than Scaling Model Parameters.* arXiv:2408.03314.
25. Tsybakov, A. B. (2009). *Introduction to Nonparametric Estimation.* Springer.
26. Villalobos, P., Ho, A., Sevilla, J., Besiroglu, T., Heim, L., & Hobbhahn, M. (2024). *Will we run out of data? Limits of LLM scaling based on human-generated data.* arXiv:2211.04325.
27. Xu, Z., Wu, S., Cho, H., Hu, W., & Wang, Y. (2026). *Data-Constrained Language Model Pretraining: Improved Regularization and Scaling Laws.* arXiv:2606.06888.
28. Xue, F., Fu, Y., Zhou, W., Zheng, Z., & You, Y. (2023). *To Repeat or Not To Repeat: Insights from Scaling LLM under Token-Crisis.* NeurIPS 2023. arXiv:2305.13230.
