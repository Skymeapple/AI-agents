# How Much Slowdown Can a Loss Curve Hide? Test-Free Limits on Auditing Pretraining Scaling, and a Ladder That Avoids Them

**Target venue:** NeurIPS (main track). Fallback: TMLR.

**Revision 3.** This version answers the round-3 review (`reviews/review_r3.md`; point-by-point in `reviews/response_r3.md`). It is rewritten around two new results: a test-free (Neyman–Pearson / Le Cam) bound showing that the audit ceiling is a limit of the *data*, not of the forecast check (Theorem 2), and a four-rung ladder test that needs neither the irreducible loss $E$ nor a borrowed exponent (Proposition 5). The Gadre et al. analysis now uses their own law and protocol. The frontier anchor is updated to Epoch AI's November 2026 estimate. Round-1 material on in-sweep tests and data walls is moved to the appendix.

---

## Abstract

Whether pretraining scaling is "slowing down" is usually argued by comparing a large run's loss with a law fitted to smaller runs. We ask how large a slowdown such evidence can reveal, and answer in units of compute.

**Theory.** Write any deviation from the law (data wall, falling data quality, exponent break, worse recipe) as a compute penalty $P$: the run at compute $C$ reaches the loss the law assigns to $C/P$. (i) A forecast check with log-scale uncertainty $s$ resolves only penalties above $P_{\min}(C)=[1+(e^{zs}-1)/\rho(C)]^{1/\gamma}$, where $\rho$ is the reducible fraction of the loss. Its resolvable effective compute $C/P_{\min}$ is bounded by an *audit ceiling* $C^\dagger=(G/((e^{zs}-1)E))^{1/\gamma}$, and $s$ cannot fall below the sweep's $\mathrm{sd}(\ln\hat E)$ (Theorem 1). (ii) **New:** the ceiling is not an artefact of that test. For Gaussian sweep noise and a frontier run measured *without* error, no test of any kind has power above $\Phi(d-z_{1-a})$, where $d$ is the Mahalanobis distance between the sweep predictions of two laws that agree exactly on the frontier run (Theorem 2). To first order this is Theorem 1 with the Cramér–Rao $s$, so the forecast check is locally optimal and the ceiling is a property of the sweep. (iii) **New:** a four-rung, one-recipe ladder ($C_0,\dots,10^3C_0$) gives a statistic that is invariant to $E$, to constant penalties *and* to the exponent, so it does not depend on transferring $\gamma$ from a sweep (Proposition 5).

**Public data.**
- *Chinchilla (240 runs).* The exact two-point bound, computed with no Gaussian approximation and in the setting most favourable to detection (correct form, Gaussian iid noise of known size $7.5\times10^{-3}$, frontier loss known exactly), shows that no analysis of these runs can detect, with power above 50%, a penalty below 7.7× at $5\times10^{26}$ FLOP or 9.7× at $9.4\times10^{26}$ FLOP (Epoch AI's estimate for the largest run in its database). The bootstrap ceilings, which include misspecification, are $1.3$–$7.6\times10^{26}$ FLOP for 240 runs. Restoring the five runs that Epoch excludes lowers them to $4.4\times10^{23}$–$2.1\times10^{25}$.
- *Gadre et al. (2025), their own law and protocol.* We reproduce their 0.7% forecasts. In compute units, their RedPajama and RefinedWeb forecasts of the held-out 6.9B run are off by factors of 0.80 and 1.56. The theory also says what such accuracy is worth: at that scale ($\rho\approx0.25$–$0.34$), no test on their five fitting runs can rule out penalties of 1.8× at noise $2.6\times10^{-3}$. On the Chinchilla law, the same 0.7% relative error corresponds to 1.26× at $5.7\times10^{21}$ FLOP but 4.6× at $9.4\times10^{26}$: the compute value of a fixed loss accuracy degrades as $\rho$ falls.

**Ladders.** The three-rung ladder of revision 2 borrows $\gamma$ from the sweep. If the frontier recipe's exponent is 0.01 smaller, it rejects 25–29% of the time with no break at all ($\sigma=10^{-4}$). The four-rung test keeps size 0.047–0.053 for any exponent mismatch and any constant penalty. At $C_{\rm top}=5\times10^{26}$ and per-run noise $10^{-4}$ it resolves a within-ladder exponent loss of $\delta=0.006$ (50% power), and $0.018$ at $3\times10^{-4}$. It costs 1.11 times the top run.

**Answer to the research question.** Whether frontier pretraining has slowed cannot be read off public loss data. This is not because the data show no slowdown. It is because, given the best public sweep, slowdowns worth about 8–10× in compute are information-theoretically invisible at today's frontier, whatever the analysis. A one-recipe four-rung ladder with per-run noise near $10^{-4}$ would settle the exponent question without borrowing $E$ or $\gamma$. The "next growth points" (data quality, repetition and regularisation, synthetic data, algorithms) are compute multipliers; a 2× lever moves frontier log-loss by 0.0033, so they can be ranked only by matched contrasts at scale, not against a law. Every number comes from our CPU code or a cited source.

## 中文摘要

"预训练扩展是否在放缓"通常靠比较大规模训练的损失与小规模拟合的定律来论证。本文问：这类证据最多能揭示多大的放缓？并以算力为单位作答。**理论**：把任何偏离（数据墙、数据质量下降、指数断点、配方变差）统一表示为算力惩罚 $P$，即在算力 $C$ 下只达到定律在 $C/P$ 处的损失。(i) 对数不确定度为 $s$ 的预测检验只能分辨 $P_{\min}(C)=[1+(e^{zs}-1)/\rho(C)]^{1/\gamma}$ 以上的惩罚（$\rho$ 为可约损失占比）；其可分辨的有效算力被"审计上限" $C^\dagger=(G/((e^{zs}-1)E))^{1/\gamma}$ 封顶，且 $s$ 不可能低于扫描实验对 $\ln\hat E$ 的标准误（定理 1）。(ii) **新结果**：这一上限不是某个检验方法的缺陷。在扫描噪声为高斯、前沿训练损失被**无误差**测量的条件下，任何检验的功效都不超过 $\Phi(d-z_{1-a})$，其中 $d$ 是两条在前沿点上完全一致的定律在扫描数据上的马氏距离（定理 2，Neyman–Pearson/Le Cam 两点论证）。一阶近似下它恰为以 Cramér–Rao 标准误代入的定理 1，因此预测检验局部最优，上限是数据本身的性质。(iii) **新结果**：同一配方的四级"阶梯"（$C_0$ 至 $10^3C_0$）给出一个同时对 $E$、常数惩罚和指数本身都不变的统计量，无需从扫描实验借用 $\gamma$（命题 5）。**公开数据**：对 240 个 Chinchilla 训练点，在最有利于检测的设定下（函数形式正确、已知大小 $7.5\times10^{-3}$ 的独立高斯噪声、前沿损失精确已知），精确两点界表明：任何分析方法都无法以超过 50% 的功效检测 $5\times10^{26}$ FLOP 处小于 7.7 倍、或 $9.4\times10^{26}$ FLOP（Epoch AI 对其数据库中最大训练的估计）处小于 9.7 倍的算力惩罚。包含模型误设的自助法上限为 $1.3$–$7.6\times10^{26}$ FLOP；若恢复被排除的 5 个点，降至 $4.4\times10^{23}$–$2.1\times10^{25}$。对 Gadre 等（2025），我们用其**自身**的定律与拟合协议复现了 0.7% 的预测误差；以算力计，RedPajama 与 RefinedWeb 上对 6.9B 模型的预测偏差为 0.80 倍与 1.56 倍。理论同时给出这种精度的价值：在该规模（$\rho\approx0.25$–$0.34$）下，基于其 5 个拟合点、噪声 $2.6\times10^{-3}$ 时，没有任何检验能排除 1.8 倍的惩罚；而在 Chinchilla 定律下，同样 0.7% 的相对误差在 $5.7\times10^{21}$ FLOP 处相当于 1.26 倍算力，在 $9.4\times10^{26}$ 处则相当于 4.6 倍——固定的损失精度随 $\rho$ 下降而贬值。**阶梯检验**：上一版的三级阶梯借用扫描实验的 $\gamma$；若前沿配方的指数小 0.01，即使没有任何断点，它也会以 25–29% 的概率拒绝（$\sigma=10^{-4}$）。四级检验在任意指数失配和任意常数惩罚下保持 0.047–0.053 的水平；在 $C_{\rm top}=5\times10^{26}$、单次训练噪声 $10^{-4}$ 时，可分辨（50% 功效）阶梯内 $\delta=0.006$ 的指数下降（噪声 $3\times10^{-4}$ 时为 0.018），成本约为顶级训练的 1.11 倍。**对研究问题的回答**：前沿预训练是否放缓无法从公开损失数据中读出——不是因为数据显示没有放缓，而是给定最好的公开扫描实验，价值约 8–10 倍算力的放缓在当前前沿处在信息论意义上不可见，与分析方法无关。单次噪声约 $10^{-4}$ 的同配方四级阶梯可以在不借用 $E$ 或 $\gamma$ 的情况下回答指数问题。"下一个增长点"（数据质量、重复与正则化、合成数据、算法）都是算力乘数；一个 2 倍的杠杆只让前沿对数损失变化 0.0033，因此只能靠规模化的配对对比而不是与定律比较来排序。文中所有数字均来自本文 CPU 代码或所引文献。

---

## 1 Introduction

Since 2024, claims that "pretraining scaling is hitting a wall" have rested on benchmark plateaus, reports of disappointing large runs, and the shift of compute toward reinforcement learning and inference-time scaling (Snell et al., 2024; DeepSeek-AI, 2025). The measurement literature, meanwhile, describes pretraining loss with saturating power laws (Kaplan et al., 2020; Hoffmann et al., 2022; Besiroglu et al., 2024; Porian et al., 2024). The usual way to settle the disagreement is a forecast check: fit a law on small runs, extrapolate, and ask whether the big run lands on the curve (for example Gadre et al., 2025, who forecast a 6.9B run to 0.7%). Landing on the curve is read as "scaling continues", and landing above it as "scaling is slowing".

We ask how much such evidence can say, in units that matter for the debate: **compute**. Near the irreducible loss $E$, a large loss in compute produces a tiny change in loss. At the Chinchilla exponent, a run that wastes half its compute at $5\times10^{26}$ FLOP has a log-loss only 0.0033 above forecast **[computed, Exp. 20]**. Revision 2 turned this into a closed-form resolution for the forecast check (Theorem 1). The round-3 review raised three objections, and this revision is built around answering them:

1. *The theorem is a known-variance $z$-test.* Perhaps a cleverer analysis could see more. **Theorem 2** says it cannot. It is a two-point Neyman–Pearson bound over the whole model class, and it holds for *every* test, even with a noiseless frontier measurement. Locally it coincides with Theorem 1 evaluated at the Cramér–Rao $s$. The audit ceiling is therefore a property of the sweep, and we compute it exactly for the public Chinchilla runs.
2. *The Gadre et al. analysis used a weak baseline.* We now use their law and protocol, reproduce their 0.7%, and convert it to compute. The result is a scale-dependent statement: at the 6.9B scale, 0.7% is worth about 1.2× in compute, and on the Chinchilla law the same accuracy is worth about 4–5× at the frontier.
3. *The "$E$-free" ladder silently borrows $\gamma$.* This is correct. We quantify the damage (a 0.01 exponent mismatch inflates the size from 0.05 to 0.25–0.29) and give a four-rung test that is invariant to $E$, to constant penalties and to $\gamma$.

**Contributions.**

1. **Compute-equivalent resolution and the audit ceiling (Theorem 1, §3.2).** A closed form for the smallest detectable penalty of a forecast check, a ceiling $C^\dagger$ on resolvable effective compute, and the lower bound $s_\infty\ge\mathrm{sd}(\ln\hat E)$. These are elementary. We include them because the later results build on them.
2. **A test-free impossibility bound (Theorem 2, §3.3; Exp. 22).** This is an exact, non-asymptotic, nonlinear two-point bound on the power of any test, together with its local form (the forecast check is locally minimax). On the public Chinchilla runs, it shows that no analysis can resolve penalties below 7.7× at $5\times10^{26}$ FLOP even under idealised assumptions.
3. **The compute value of real forecasts (§5.3; Exps. 21, 22, 24).** Gadre et al.'s own forecasts expressed in compute, the information limit of their five-run protocol, and the scale amplification of a fixed relative loss error.
4. **Ladders without borrowed constants (Proposition 5, §3.4; Exp. 23).** The size of the three-rung test under exponent mismatch, and a four-rung test whose null is invariant to $E$, $P$ and $\gamma$, with closed-form resolution validated by Monte Carlo.
5. **Supporting results.** A design law for $\mathrm{sd}(\ln\hat E)$ with empirical noise anchors (§5.4), and a high-noise Monte Carlo of the forecast check on the actual Chinchilla design (§5.1). The calibrated in-sweep analysis and the data-wall audit from earlier revisions are in Appendix B.

We trained no neural networks. Every number is either computed by our code from public data or simulation (**[computed]**, with the experiment number) or quoted from a cited source (**[cited]**).

## 2 Related Work

**Scaling laws and their estimation.** Kaplan et al. (2020) and Hoffmann et al. (2022) established power laws in parameters, data and compute, and Hoffmann et al. introduced $L=E+AN^{-\alpha}+BD^{-\beta}$. Besiroglu et al. (2024) reconstructed the Chinchilla data and showed that the original confidence intervals were implausibly narrow; we use their data. Pearce & Song (2024) and Porian et al. (2024) reconcile Kaplan and Chinchilla through accounting and tuning choices. Choshen et al. (2025) show that scaling-law estimates are noisy and sensitive to single runs. Kricheli et al. (2026) prove that collinear tokens-per-parameter designs make Chinchilla-form coefficients ill-conditioned and practically unidentifiable, and give a closed-form diversity threshold. Their result concerns the conditioning of $(A,B,\alpha,\beta)$ under collinear designs. Ours concerns the identifiability of $E$ and its consequence for compute-equivalent auditing, and Theorem 2 holds for any design. The two are complementary: both say that a sweep's design, not the frontier measurement, limits what extrapolation can establish.

**Forecasting large runs from small ones.** Gadre et al. (2025) build a 104-model testbed and forecast over-trained and larger runs from about 300× less compute with their law $L=E+(aM^{\eta}+bM^{-\eta})C^{-\eta}$. Ruan et al. (2024) fit observational laws across model families. Caballero et al. (2023) propose broken power laws.

**Compute-equivalent accounting.** Ho et al. (2024) express algorithmic progress in language models as effective-compute gains and report wide uncertainty; for example, the transformer is worth 7.2× (95% CI 3.3–45.7×) **[cited]**. Lu (2026) argues that continued progress requires repeated efficiency doublings. We take the same currency and ask a different question: what is the largest compute multiplier a given loss comparison can resolve? Theorem 2 implies that compute-equivalent estimates obtained by extrapolating a fitted law toward its asymptote have uncertainty that grows without bound as $\rho\to0$. This is consistent with the wide intervals of Ho et al., but we have not re-analysed their data.

**Lower bounds.** Theorem 2 is an instance of the two-point method (Neyman & Pearson, 1933; Le Cam, 1973; Tsybakov, 2009, §2.3). The method is standard. As far as we found, its application to scaling-law audits, and the resulting impossibility statement in compute units, are new.

**Data constraints.** These matter for the appendix only. Muennighoff et al. (2023), Hernandez et al. (2022), Xue et al. (2023), Lovelace et al. (2026), Xu et al. (2026), Bryant & Liu (2026), Qin et al. (2026), Kim et al. (2025) and *Improving Data-Constrained Scaling with Hyperparameter Transfer and Ensembling* (arXiv:2610.37842) study repetition, data-constrained laws and the levers that relax them. Villalobos et al. (2024) estimate the stock of public text.

## 3 Theory

### 3.1 Setup

We use $L(N,D)=E+AN^{-\alpha}+BD^{-\beta}$ with $C=6ND$. The compute-optimal frontier is $L^*(C)=E+R(C)$ with $R(C)=GC^{-\gamma}$ and $\gamma=\alpha\beta/(\alpha+\beta)$, and $\rho(C)=R/L^*$ is the reducible fraction. That each decade buys $10^{-\gamma}$ times the previous decade's absolute gain is a textbook consequence of $E>0$ (0.663× per decade on our refit; Table A1). We call this *mechanical deceleration* and do not treat it as a finding. A *genuine* slowdown is any departure of the realised frontier from $L^*$.

**Definition 1 (compute penalty).** A run at compute $C$ with loss $L_{\rm obs}$ has penalty $P$ defined by $L^*(C/P)=L_{\rm obs}$, and effective compute $C/P$. An exponent break from $C_b$ gives $P=(C/C_b)^{\delta/\gamma}$; for example, $\delta=0.02$ over two decades is $P=1.68$ **[computed, Exp. 20; the `break_to_penalty` value 0.0892 there is $\gamma/2$]**. A worse recipe gives a constant $P$.

**Lemma 1 (exact).** $\ln L^*(C/P)-\ln L^*(C)=\ln\big(1+\rho(C)(P^{\gamma}-1)\big)$. *Proof.* $R(C/P)=P^{\gamma}R(C)$. ∎

### 3.2 Theorem 1: resolution of a forecast check

A forecast check at $C$ tests $P=1$ against $P>1$ with $\Delta=\ln L_{\rm obs}-\ln\hat L^*(C)$, which has standard deviation $s$ under the null. Let $z=z_{1-a}+z_\pi$ ($z=1.645$ for level 5% and power 50%) and $k=e^{zs}-1$. In the Gaussian approximation:

**Theorem 1.**
- (i) $P_{\min}(C)=[1+k/\rho(C)]^{1/\gamma}$.
- (ii) The *resolvable effective compute* $C_{\rm res}(C):=C/P_{\min}(C)=\big(G/((1+k)R(C)+kE)\big)^{1/\gamma}$ increases strictly in $C$ and stays below $C^\dagger:=(G/(kE))^{1/\gamma}$.
- (iii) $R(C^\dagger)=kE$. Hence $\log_{10}(C^\dagger/C_0)=\gamma^{-1}\log_{10}(R(C_0)/kE)$ for any $C_0$.
- (iv) $P_{\min}(C)/C\to1/C^\dagger$ as $C\to\infty$.
- (v) $d\ln C^\dagger/d\ln s\to-1/\gamma$ as $s\to0$.

*Proof.* As in revision 2; the reviewer checked it line by line. (i) follows from Lemma 1. For (ii), $1+k/\rho=((1+k)R+kE)/R$ and $CR^{1/\gamma}=G^{1/\gamma}$. ∎

**Corollary 1.** For a forecast check, $s(C)\to s_\infty=\sqrt{\mathrm{Var}(\ln\hat E)+\sigma_f^2}\ge\mathrm{sd}(\ln\hat E)$, however well the frontier run is measured.

We reserve the word *certify* for the nonparametric bootstrap bound of §5.2, which is a confidence statement. Theorem 1 is a minimum-detectable-effect statement at a stated power. The Gaussian approximation is weakest for penalties near the floor ($L_{\rm obs}$ close to $\hat E$); Table 2 and $C^\dagger$ inherit it, and the bootstrap bound and Theorem 2 do not.

### 3.3 Theorem 2: no test does better

The forecast check is one test. Could a different analysis of the same data (another estimator, a likelihood-ratio test, a Bayesian model comparison) resolve smaller penalties? The next result says: not by more than the information in the sweep allows, and it quantifies that information exactly.

**Setting.** The sweep log-losses are $y\sim\mathcal N(\mu(\theta),\Sigma)$ with $\Sigma$ known (for example iid noise $\sigma_w$ plus a shared offset $\sigma_b$ per budget), and $\theta$ ranges over a model class $\Theta$ (here the five-parameter Chinchilla form or Gadre et al.'s Eq. 4). The frontier run at compute $C$ yields $x\sim\mathcal N(\ln L^*_\theta(C/P),\sigma_f^2)$ independently, for any $\sigma_f\ge0$, including $\sigma_f=0$ (exact measurement). $H_0$ is $P=1$ and $H_1$ is $P=P_1>1$, both with $\theta\in\Theta$ unknown.

**Theorem 2 (two-point bound).** Fix $\theta_0\in\Theta$. Suppose $\theta_1\in\Theta$ satisfies $\ln L^*_{\theta_1}(C/P_1)=\ln L^*_{\theta_0}(C)$. Then every test $\phi$ of level $a$ under $H_0$ satisfies
$$\mathbb E_{\theta_1,P_1}[\phi]\;\le\;\Phi\big(d(\theta_0,\theta_1)-z_{1-a}\big),\qquad d(\theta_0,\theta_1)=\big\|\Sigma^{-1/2}(\mu(\theta_1)-\mu(\theta_0))\big\|.$$
Consequently, no level-$a$ test has power above $\pi$ against any penalty $P\le P_{\rm any}(C)$, where $P_{\rm any}(C)$ is the largest $P$ with $d_{\min}(P):=\min\{d(\theta_0,\theta):\ln L^*_{\theta}(C/P)=\ln L^*_{\theta_0}(C)\}\le z_{1-a}+z_\pi$.

*Proof.* Under $(\theta_0,1)$ and $(\theta_1,P_1)$, $x$ has the same law, independent of $y$. The two joint laws therefore differ only through $y$, which is $\mathcal N(\mu_0,\Sigma)$ against $\mathcal N(\mu_1,\Sigma)$. By the Neyman–Pearson lemma, the most powerful level-$a$ test of these two simple hypotheses rejects for large $(\mu_1-\mu_0)^\top\Sigma^{-1}y$ and has power $\Phi(d-z_{1-a})$. Any $\phi$ of level $a$ under the composite $H_0$ has level at most $a$ at $(\theta_0,1)$, so its power at $(\theta_1,P_1)$ is no larger. Minimising $d$ over admissible $\theta_1$ gives the second statement. ∎

**Remarks.**
- *Exactness.* The bound is non-asymptotic and uses the exact nonlinear model. It is favourable to detection in three ways: it gives the analyst the true $\Sigma$, a correctly specified form, and an exactly measured frontier run. Real analyses can only do worse.
- *Larger model classes.* If the analyst works in a larger class $\Theta'\supseteq\Theta$ (broken power laws, coupled data-constrained laws), $\theta_0$ and $\theta_1$ remain admissible, so the bound still holds. It fails only if the analyst *assumes* constraints that exclude $\theta_1$, for example a known $E$. That is identification by assumption.
- *Local form and optimality.* Linearising $\mu$ and $\ln L^*$ around $\theta_0$ gives $d_{\min}(P)=|\ln(1+\rho(P^\gamma-1))|/s_{\rm CR}(C/P)$ to first order, where $s_{\rm CR}(C)^2=\nabla\ln L^*(C)^\top I(\theta_0)^{-1}\nabla\ln L^*(C)$ is the Cramér–Rao forecast variance. So $P_{\rm any}$ is, to first order, Theorem 1's $P_{\min}$ with $s=s_{\rm CR}$ and $\sigma_f=0$. (Table 3b evaluates $s_{\rm CR}$ at $C$ rather than $C/P$; the difference is small because $s_{\rm CR}$ varies slowly in $C$.) A forecast check that uses an efficient estimator attains this power, so it is locally minimax among all tests. The ceiling is a property of the sweep.
- *Two-sided version.* Replacing $P_1>1$ by $P_1<1$ bounds the detection of a *better-than-forecast* run. §5.3 reports both sides.

### 3.4 Ladder tests

**Proposition 4 (three-rung ladder; revision 2).** Take one-recipe compute-optimal runs at $C_0$, $10C_0$ and $100C_0$, with gaps $g_1=L_1-L_2$ and $g_2=L_2-L_3$. Under $E+GC^{-\gamma}$, $g_2=10^{-\gamma}g_1$ for every $E$ and every shared constant penalty. The test $T=g_2-10^{-\hat\gamma}g_1$ uses $\hat\gamma$ *from the sweep*. Its null is therefore "the frontier recipe's exponent equals the sweep's", and it is not invariant to a recipe-specific exponent (§5.5).

**Proposition 5 (four-rung ladder).** Add a fourth rung, at $C_0,\dots,10^3C_0$, with gaps $g_1,g_2,g_3$, and let $V=\ln g_1+\ln g_3-2\ln g_2$.
- (a) *Invariance.* Under $L=E+G'C^{-\gamma'}$ along the ladder, with any $E$, $G'$ and $\gamma'$ and any constant penalty shared by the rungs, $V=0$.
- (b) *Signal.* If the exponent falls from $\gamma$ to $\gamma-\delta$ at the second rung, then with $r=10^{-\gamma}$ and $r'=10^{-(\gamma-\delta)}$, $V=\ln\dfrac{r'(1-r)}{r(1-r')}=\delta\ln10+\ln\dfrac{1-r}{1-r'}>0$ for $0<\delta<\gamma$.
- (c) *Variance.* With independent log-scale noise $\sigma$ per run, the delta-method variance is $\mathrm{Var}(V)=\sigma^2\sum_i(L_i\,\partial V/\partial L_i)^2$, where $\partial V/\partial L=(1/g_1,\,-1/g_1-2/g_2,\,2/g_2+1/g_3,\,-1/g_3)$.

*Proof.* (a) The gaps are $g_i=G'P^{\gamma'}C_i^{-\gamma'}(1-10^{-\gamma'})$, so $g_1g_3=g_2^2$. (b) With $R_2$ the reducible loss at the second rung, $g_1=R_2(1-r)/r$, $g_2=R_2(1-r')$ and $g_3=R_2r'(1-r')$. (c) Differentiate. ∎

$V$ is the classical three-gap ratio (an Aitken-type second difference in log-gaps). We do not claim the statistic is new. What we add is the statement that, on a one-recipe ladder, it is the natural test that needs neither $E$ nor $\gamma$, and its resolution at frontier noise levels (§5.5). The price is a narrower target. $V$ detects a *change* of exponent *inside* the ladder, not a gap between the frontier exponent and the sweep exponent. The two questions differ, and the second is not identified without assuming $\gamma$ transfers across recipes.

## 4 Data and Methods

**Chinchilla runs.** We use Epoch AI's reconstruction of the 245 runs of Hoffmann et al. (2022) **[cited]** and drop the five highest-loss runs as Epoch does, leaving 240. These span $10^{18.8}$–$10^{21}$ FLOP effectively. The fit minimises a Huber loss ($\delta_H=10^{-3}$) on log-loss with BFGS from the 4,500-point grid of Hoffmann et al. **[computed, Exp. 1]**. The residual SD is $7.52\times10^{-3}$.

**Gadre et al. (2025) suite.** We use the authors' released models and losses (github.com/mlfoundations/scaling, `exp_data/models`; 104 models; `data/gadre2024/models.csv`). We fit their Eq. (4), $L(C,M)=E+(aM^{\eta}+bM^{-\eta})C^{-\eta}$, with $M=D/N$, by non-linear least squares on $L$ (Levenberg–Marquardt; multi-start). The fit uses *their* fitting set (their Table 1): $N\in\{0.011,0.079,0.154,0.411\}$B at $M=20$, plus 0.011B at $M=320$, with largest fitting compute $2.0\times10^{19}$ FLOP. We evaluate on C4 eval for all three training sets, as they do **[cited protocol]**. We forecast the held-out 1.4B runs ($M=20$ and their largest $M$) and the 6.9B run at $M=20$ ($C=5.7\times10^{21}$). At fixed $M$, Eq. (4) gives $L-E=K(M)C^{-\eta}$, so $\hat P=((L_{\rm obs}-\hat E)/(\hat L-\hat E))^{1/\hat\eta}$. As a sensitivity check we also fit Eq. (4) to all 31–32 small runs, and we fit the Chinchilla form (revision 2; Exps. 15, 19).

**Theorem 2 computations (Exp. 22).** For each frontier compute $C$, we minimise $d$ over $\theta_1$ subject to the frontier constraint, using SLSQP with four starts and the exact nonlinear model, then solve $d_{\min}=z$ for $P$ by root-finding. Chinchilla noise models: iid $7.52\times10^{-3}$ (the refit residual SD); iid $7.5\times10^{-3}$ plus a compute-bin offset $3.9\times10^{-4}$ (§5.4 anchors); iid $3\times10^{-3}$ and $10^{-3}$ (hypothetical cleaner sweeps on the same design). Gadre: iid $10^{-3}$ and $2.6\times10^{-3}$ (the latter is the in-sample residual SD of the C4 and RedPajama Table-1 fits, 0.0026). We compare with Theorem 1 at the Cramér–Rao $s$ (GLS information).

**Bootstrap and design law (Exps. 13, 16).** These are unchanged from revision 2. We use 300 pairs bootstraps (iid, 0.1-dex compute bins, size groups) on 240 and 245 runs. The nonparametric certification bound is the 5% quantile over bootstrap laws of the effective compute of a run landing exactly on the point forecast. The design law uses the OLS sandwich and GLS covariances for 3-decade iso-FLOP sweeps.

**Monte Carlo.**
- Exp. 14 (revision 2): 30 cells × 400 replicates, low-noise regime.
- **Exp. 25 (new): high-noise regime on the actual design.** We use the 240 real $(N,D)$ points, iid noise $7.52\times10^{-3}$, the same Huber fit, and 1,000 replicates, with noiseless frontier runs at $5\times10^{26}$ and $9.4\times10^{26}$ carrying $P\in\{1,5,20,50\}$.
- Exps. 18 and 23: ladders, with 20,000 replicates per cell.

**Reproducibility.** Code is in `code/` with its run order (`code/README.md`); seeds are fixed and outputs are in `results/`. The revision-3 experiments (21–25 and Fig. 11) take about 10 minutes on 4 cores.

## 5 Results

### 5.1 Theorem 1 holds numerically and in Monte Carlo, including the high-noise regime (Exps. 14, 16a, 24, 25)

**Identity and bound.** On the Chinchilla refit, closed form (ii) matches $C/P_{\min}$ to a relative error below $10^{-14}$ over $10^{18}$–$10^{45}$ FLOP. The numerical elasticity of $C^\dagger$ is $-5.60/-5.61/-5.67$ at $s=10^{-4}/10^{-3}/10^{-2}$, against $-1/\gamma=-5.60$ **[computed, Exp. 16a]**.

**Table 2.** Ceiling and resolution for selected $s$ (50% power, 5% one-sided; Gaussian approximation) **[computed, Exp. 16a]**.

| $s$ | $C^\dagger$ (FLOP) | $C_{\rm res}(5\times10^{26})$ | $P_{\min}(5\times10^{26})$ |
|---|---|---|---|
| $10^{-3}$ | $2.5\times10^{33}$ | $3.5\times10^{26}$ | 1.43 |
| $3\times10^{-3}$ | $5.2\times10^{30}$ | $1.8\times10^{26}$ | 2.74 |
| $10^{-2}$ | $5.9\times10^{27}$ | $2.9\times10^{25}$ | 17.1 |
| $2\times10^{-2}$ | $1.2\times10^{26}$ | $4.4\times10^{24}$ | 115 |

**Low-noise Monte Carlo (Exp. 14).** Over the 150 power cells, the median $|$empirical − closed-form$|$ is 0.0003, but most cells are saturated. Restricting to non-saturated cells (closed-form power in $[0.1,0.9]$):
- with independent noise, 15 cells, median 0.006 and maximum 0.05;
- with a per-budget offset $\sigma_b=10^{-3}$ estimated from 12 budgets, 26 cells, median 0.085 and maximum 0.12. Here the plug-in test is anti-conservative (size up to 0.105) **[computed, Exp. 24]**.

These cells cover $s\le0.0038$ only.

**High-noise Monte Carlo on the real design (Exp. 25).** This addresses the regime of the public claims.
- With noise $7.52\times10^{-3}$, the Huber fit's $\mathrm{sd}(\ln\hat E)$ is 0.0114, against a Cramér–Rao value of 0.0095. The forecast SD at $5\times10^{26}$ is 0.0087, against 0.0072.
- The ratio, about 1.2, is the inefficiency of a Huber fit whose threshold ($10^{-3}$) is far below the noise level.
- A test that uses the Cramér–Rao $s$ therefore over-rejects (size 0.107). With the estimator's own $s$, the size is 0.062, and the empirical power against $P=5,20,50$ (0.25, 0.68, 0.91 at $5\times10^{26}$; 0.23, 0.57, 0.83 at $9.4\times10^{26}$) matches the closed form within 0.03 **[computed, Exp. 25]**.

The closed form is accurate when $s$ is the correct SD of the estimator actually used. The practical difficulty is estimating $s$, and Theorem 2 removes that dependence.

### 5.2 The public Chinchilla law: what the bootstrap certifies, and what no analysis can resolve (Exps. 16b, 22)

**Table 3.** Bootstrap audit of the law fitted to the public Chinchilla runs **[computed, Exp. 16b]**. $P_{\min}$ uses the bootstrap $s(C)$ at $5\times10^{26}$ FLOP. "Certified" is the nonparametric 95% lower bound on the effective compute of a run whose loss equals the point forecast.

| runs: resampling | $\mathrm{sd}(\ln\hat E)$ | $C^\dagger$ 50% / 80% power | $P_{\min}(5\times10^{26})$ 50% / 80% | certified at $5\times10^{26}$ / $10^{27}$ | certification limit |
|---|---|---|---|---|---|
| 240: runs (iid) | 0.0144 | $7.6\times10^{26}$ / $7.3\times10^{25}$ | 21 / 64 | $3.8\times10^{25}$ / $5.6\times10^{25}$ | $3.7\times10^{27}$ |
| 240: compute bins | 0.0197 | $1.3\times10^{26}$ / $1.2\times10^{25}$ | 40 / 142 | $1.3\times10^{25}$ / $1.7\times10^{25}$ | $2.4\times10^{26}$ |
| 240: size groups | 0.0151 | $5.8\times10^{26}$ / $5.5\times10^{25}$ | 25 / 79 | $3.2\times10^{25}$ / $4.7\times10^{25}$ | $2.6\times10^{27}$ |
| 245: runs (iid) | 0.0232 | $6.6\times10^{24}$ / $7.8\times10^{23}$ | 224 / 1,000 | $4.3\times10^{24}$ / $5.3\times10^{24}$ | $2.7\times10^{25}$ |
| 245: compute bins | 0.0391 | $4.4\times10^{23}$ / $4.9\times10^{22}$ | 1,270 / 7,000 | $1.1\times10^{24}$ / $1.3\times10^{24}$ | $3.6\times10^{24}$ |
| 245: size groups | 0.0185 | $2.1\times10^{25}$ / $2.5\times10^{24}$ | 113 / 455 | $9.0\times10^{24}$ / $1.2\times10^{25}$ | $1.0\times10^{26}$ |

**Frontier anchor.** Epoch AI's database lists GPT-6 Astra (September 2026) at an estimated $9.4\times10^{26}$ FLOP. Epoch rates this "likely", with a range of about $5\times10^{26}$–$2\times10^{27}$, derived from hardware disclosures rather than a reported figure. It lists Grok 4 at $5\times10^{26}$ (speculative) **[cited: Epoch AI, Notable AI Models]**. The largest estimated run therefore lies *above* the 50%-power ceiling of every 240-run bootstrap variant ($1.3$–$7.6\times10^{26}$) and an order of magnitude above every 80%-power ceiling. Revision 2's statement that the ceiling "spans the largest known runs" was based on the older Grok-3 / Grok 4 anchor ($4.6$–$5\times10^{26}$) and is superseded. A run of about $10^{27}$ FLOP landing exactly on this law's forecast certifies (95%) only $1.7$–$5.6\times10^{25}$ FLOP of effective compute, a factor 18–60 below its nominal compute. With the five excluded runs restored, every quantity falls by one to three orders of magnitude. We report this sensitivity because it is large: the conclusion "the ceiling is near the frontier" depends on Epoch's exclusion rule, and the conclusion "the ceiling is at or below the frontier" does not.

**Table 3b.** Theorem 2 on the 240-run Chinchilla design: the largest penalty $P_{\rm any}$ that **no** level-5% test detects with power above 50% (80% in parentheses), for a run landing exactly on the forecast and measured without error. Exact nonlinear two-point bound; Theorem 1 at the Cramér–Rao $s$ in brackets **[computed, Exp. 22]**.

| noise model of the sweep | $\mathrm{sd}_{\rm CR}(\ln\hat E)$ | $10^{25}$ | $10^{26}$ | $5\times10^{26}$ | $9.4\times10^{26}$ | $10^{28}$ | $10^{30}$ |
|---|---|---|---|---|---|---|---|
| iid $7.52\times10^{-3}$ (refit residual SD) | 0.0095 | 2.5 (3.8) [2.7] | 4.5 (8.1) [5.0] | 7.7 (16) [8.8] | 9.7 (22) [11.3] | 28 (79) [35] | 442 (1,930) [652] |
| iid $7.5\times10^{-3}$ + bin offset $3.9\times10^{-4}$ | 0.0095 | 2.5 (3.8) [2.7] | 4.5 (8.2) [5.0] | 7.7 (16) [8.8] | 9.8 (22) [11.4] | 28 (80) [35] | 450 (1,960) [665] |
| iid $3\times10^{-3}$ (hypothetical cleaner sweep) | 0.0038 | 1.5 (1.8) [1.5] | 2.0 (2.7) [2.0] | 2.6 (3.8) [2.6] | 2.9 (4.5) [3.0] | 5.1 (9.8) [5.4] | 29 (89) [33] |
| iid $10^{-3}$ (hypothetical) | 0.0013 | 1.15 (1.23) [1.15] | 1.27 (1.43) [1.27] | 1.40 (1.65) [1.41] | 1.47 (1.76) [1.47] | 1.84 (2.45) [1.86] | 4.1 (7.3) [4.1] |

**Reading Table 3b.**
- *No analysis does better.* With the public runs treated as Gaussian with their residual SD, a correct functional form, the true noise level and an exactly measured frontier run (every assumption favourable to detection), no test of any kind has more than even odds of detecting a 7.7× penalty at $5\times10^{26}$ FLOP or a 9.7× penalty at $9.4\times10^{26}$. The resolvable effective compute at 50% power is $6.5\times10^{25}$ and $9.7\times10^{25}$ FLOP respectively, and it grows only to $2.3\times10^{27}$ at $C=10^{30}$.
- *The bootstrap gap is misspecification and estimator inefficiency, not looseness.* The bootstrap resolutions in Table 3 (21–40× at $5\times10^{26}$) are worse than the bound, as they must be: they include model misfit, cluster dependence and the Huber estimator's inefficiency at this noise level (§5.1).
- *Linearisation is accurate at moderate extrapolation.* The exact bound and Theorem 1 at $s_{\rm CR}$ agree within 3% up to $10^{24}$ FLOP at every noise level, and up to $9.4\times10^{26}$ for noise $\le3\times10^{-3}$. At noise $7.5\times10^{-3}$ the exact bound is 12–14% smaller at $5\times10^{26}$–$9.4\times10^{26}$ and 32% smaller at $10^{30}$ (442 against 652), because the nonlinear alternatives curve away. The linearised value overstates what is undetectable, and the exact value is the one we quote.
- *The design, not the frontier measurement, is binding.* The same 240 $(N,D)$ points with noise $10^{-3}$ would resolve 1.47× at $9.4\times10^{26}$ FLOP. The public Chinchilla runs are a reconstruction from a figure, and their residual SD is dominated by misfit. A cleaner internal sweep of the same design could audit today's frontier to within about 1.5×, but no such sweep is public.

![Fig. 11](results/fig11_minimax_ladders.png)
*Figure 11. Left: Theorem 2 on the public Chinchilla design. Solid lines show the largest penalty no level-5% test detects with power above 50%; dashed lines show Theorem 1 with the Cramér–Rao $s$; vertical lines mark $5\times10^{26}$ and $9.4\times10^{26}$ FLOP. Right: size of the three-rung (borrowed-$\gamma$) and four-rung ($\gamma$-free) ladder tests under an exponent mismatch at $C_{\rm top}=5\times10^{26}$ (Exp. 23).*

Figure 8 (`results/fig8_chinchilla_horizon.png`) shows the bootstrap forecast SD $s(C)$ and $P_{\min}(C)$ of the public law, and Figure 10 (`results/fig10_audit_ceiling.png`; left: Theorem 1; middle: the nonparametric certification bound against $C$; right: the design law) summarises Tables 2, 3 and 5.

**What would raise the ceiling.** By Theorem 1(v), halving $\mathrm{sd}(\ln\hat E)$ multiplies $C^\dagger$ by $2^{5.6}\approx49$. Frontier evaluation noise is irrelevant at this level: adding $10^{-3}$ to the compute-bin $\mathrm{sd}(\ln\hat E)=0.0197$ moves $C^\dagger$ from $1.27\times10^{26}$ to $1.26\times10^{26}$ **[computed, Exp. 24]**.

### 5.3 Real forecasts in compute units: Gadre et al.'s own law (Exps. 21, 22, 24)

**Table 4.** Held-out runs of the Gadre et al. suite forecast with *their* Eq. (4) and *their* five-run fitting set (C4 eval loss) **[computed, Exp. 21]**. Relative error is (forecast − observed)/observed. $\hat P>1$ means the run is worse than forecast. "±0.7%" gives the penalty equivalent to a ±0.7% relative error at that target under the same fit.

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

1. **We reproduce Gadre et al.'s headline.** Their RedPajama forecasts of the 1.4B ($M=640$) and 6.9B runs are 0.71% and 0.73% off, against their reported 0.7% **[cited]**. In compute units, these runs did 1.2–1.25× *better* than forecast ($\hat P=0.82$, 0.80). Across RedPajama and RefinedWeb, every held-out run is within a factor 1.56 in compute. Revision 2's Chinchilla-form fits to all small runs, with misses of up to 8% and factors up to 4.5, were a weak baseline. We withdraw them as a headline and keep them as a sensitivity analysis (Exps. 15, 19). The C4-trained 6.9B run is the exception: −4.3%, or 2.8×. Its learning rate and weight decay ($3\times10^{-4}$, 0.33) differ from the fitting runs ($3\times10^{-3}$, 0.033), so it is a frontier recipe offset in the sense of Corollary 1. The other 6.9B runs used the same changed settings.
2. **What 0.7% accuracy can establish at this scale.** At the 6.9B targets the fitted $\hat\rho$ is 0.25–0.34. A ±0.7% error therefore corresponds to penalties of only 0.81–1.23. Theorem 2 limits what *any* test could learn from the five fitting runs. At per-run noise $2.6\times10^{-3}$ (the in-sample residual SD of the C4 and RedPajama Table-1 fits), no level-5% test has power above 50% against a 6.9B penalty anywhere in $[0.45,1.86]$ (C4: $[0.49,1.77]$; RedPajama: $[0.45,1.86]$; RefinedWeb: $[0.46,1.84]$). At noise $10^{-3}$ the band is $[0.75,1.29]$ **[computed, Exp. 22]**. Over 2.5 decades of extrapolation from five runs, accurate forecasts are consistent with roughly ±1.8× compute penalties. If Eq. (4) is assumed true on all 31–32 small runs, the band shrinks to $[0.89,1.12]$ at noise $2.6\times10^{-3}$. But Eq. (4) misfits that wider range (in-sample residual SD 0.025–0.028; Exp. 21), so this narrower band rests on a form the data reject.
3. **The same accuracy is worth less at the frontier.** By Lemma 1, a fixed relative loss error $\epsilon$ corresponds to the compute factor $(1+\epsilon/\rho)^{1/\gamma}$. On the Chinchilla law, $\rho$ is 0.164 at $5.7\times10^{21}$, 0.025 at $5\times10^{26}$ and 0.0225 at $9.4\times10^{26}$ FLOP. A 0.7% error is therefore worth 1.26×, 3.96× and 4.56× in compute at those three scales **[computed, Exp. 24]**. A frontier forecast as accurate as the best published one would leave a factor of about 4–5 in effective compute unresolved. This holds before any uncertainty in $\hat E$ is counted, and §5.2 shows that this uncertainty dominates.

### 5.4 Design law and empirical anchors for correlated noise (Exps. 15, 16c, 17a)

By Theorem 1(iii), the reach of a forecast check, $\log_{10}(C^\dagger/C_{\rm hi})$, is exactly $\gamma^{-1}\log_{10}(R(C_{\rm hi})/kE)$, so a design matters only through $s_\infty$. For 3-decade sweeps of 240 runs ($\sigma_w=3\times10^{-4}$, OLS), the reach in decades is given below **[computed, Exp. 16c]**.

**Table 5.** Reach (decades) for $K$ budgets × $M$ sizes.

| $\sigma_b$ \ $K\times M$ | 6×40 | 12×20 | 24×10 | 48×5 | 120×2 |
|---|---|---|---|---|---|
| 0 | 12.5 | 12.3 | 12.3 | 12.3 | 12.0 |
| $3\times10^{-4}$ | 8.9 | 9.5 | 10.1 | 10.8 | 10.8 |
| $10^{-3}$ | 6.0 | 6.6 | 7.4 | 8.2 | 8.3 |
| $3\times10^{-3}$ | 3.3 | 4.0 | 4.7 | 5.6 | 5.7 |

Across the OLS rows, $\mathrm{sd}(\ln\hat E)\propto\sigma_b^{1.00}K^{-0.38}$ (Figure 9, `results/fig9_design_law.png`, plots the design law and the Exp. 14 Monte Carlo). The GLS rows of Exp. 16c are the Cramér–Rao values, so by Theorem 2 they are local bounds for *any* analysis of that design. In our model, a lab sweep with a fixed recipe and per-budget offsets of a few $10^{-4}$ can audit 9–11 decades beyond its top budget, which is far beyond today's frontier. A recipe re-tuned per budget ($\sigma_b\sim10^{-3}$–$3\times10^{-3}$) audits 3–8 decades.

**Anchors for $\sigma_b$** **[computed, Exp. 15]**:
- *Gadre et al., warm-up.* The best versus second-best warm-up gap has median $2.4\times10^{-3}$ (IQR $1.2$–$4.3\times10^{-3}$; 126 configurations).
- *Gadre et al., head count.* The SD across head counts has median $8.1\times10^{-3}$ (45 groups).
- *Gadre et al., shared misfit.* Residuals of the three datasets' fits correlate at 0.87, with a shared SD of 0.030.
- *Chinchilla, between 0.1-dex compute bins.* The between-bin SD is $3.9\times10^{-4}$ (within-bin $7.5\times10^{-3}$).

These anchors need caveats. The Gadre anchors measure the cost of hyperparameter choices, not seed or offset noise. The Chinchilla anchor is weak: binning by compute pushes the size-direction misfit at fixed $C$ into the within-bin component, and the fitted surface absorbs part of any per-budget offset. That 73% of the residual variance is smooth structure (Appendix B) while the between-bin SD is tiny shows this. We therefore do not use it to claim "a few $10^{-4}$ for a fixed recipe". It is a lower indication, and frontier-scale offsets are not public.

For the in-sweep break test, power depends on how runs are split across budgets. At $n=240$, $\sigma_w=10^{-4}$, $\sigma_b=10^{-3}$ and a window ending at $10^{26}$, the power at $\delta=0.02$ is 0.09 $[0.05,0.16]$, 0.09 $[0.05,0.16]$, 0.17 $[0.11,0.26]$, 0.43 $[0.34,0.53]$ and 0.20 $[0.13,0.29]$ for 6, 12, 24, 48 and 120 budgets (95% Wilson intervals, 100 alternative replicates per cell) **[computed, Exp. 17a]**.

### 5.5 Ladders: borrowing $\gamma$ is fragile; four rungs avoid it (Exps. 18, 23)

**Three-rung test under exponent mismatch.** Suppose there is no break, but the frontier recipe's exponent differs from the sweep's by $\Delta\gamma$. Monte Carlo (20,000 replicates) and the closed form agree within 0.01 in every cell **[computed, Exp. 23]**:
- With $\Delta\gamma<0$, the size of the Prop. 4 test is 0.12–0.14 at $\Delta\gamma=-0.005$, 0.25–0.29 at $-0.01$ and 0.61–0.71 at $-0.02$ ($\sigma=10^{-4}$, $C_{\rm top}\in\{10^{26},5\times10^{26}\}$). At $\sigma=3\times10^{-4}$ it is 0.08–0.09, 0.11–0.14 and 0.21–0.28.
- With $\Delta\gamma>0$ the test becomes conservative (size $\le0.03$).

Published exponents vary across recipes and data by more than 0.01: the Gadre Eq. (4) fits give $\eta=0.12$–$0.14$ across three training sets (Exp. 21), and see Porian et al. (2024). The three-rung test is therefore a test of "no break *and* $\gamma$ transfers". We restate it as such and no longer call it decisive.

**Table 6.** Four-rung test (Prop. 5): smallest within-ladder exponent loss $\delta$ resolved at 50% (80%) power. Rungs at $C_{\rm top}/10^3,\dots,C_{\rm top}$; the break is at the second rung. For comparison, the three-rung borrowed-$\gamma$ test against a break over the same top two decades **[computed, Exp. 23]**.

| $\sigma$ per run | $C_{\rm top}=10^{26}$: 4-rung / 3-rung | $5\times10^{26}$: 4-rung / 3-rung | $10^{27}$: 4-rung / 3-rung |
|---|---|---|---|
| $3\times10^{-5}$ | 0.0014 (0.0021) / 0.012 (0.018) | 0.0018 (0.0028) / 0.013 (0.019) | 0.0021 (0.0031) / 0.013 (0.019) |
| $10^{-4}$ | 0.0046 (0.0070) / 0.015 (0.023) | 0.0060 (0.0092) / 0.017 (0.026) | 0.0068 (0.010) / 0.018 (0.028) |
| $3\times10^{-4}$ | 0.014 (0.021) / 0.032 (0.054) | 0.018 (0.028) / 0.044 (0.086) | 0.021 (0.032) / 0.050 (–) |

- **Invariance holds.** The size of the four-rung test is 0.047–0.053 for every $\Delta\gamma\in[-0.02,0.02]$ and 0.049–0.050 under a constant penalty $P=5$.
- **Power checks.** Closed-form and Monte Carlo power agree within 0.005 (for example, at $5\times10^{26}$, $\sigma=3\times10^{-4}$, $\delta=0.02$: 0.556 against 0.553).
- **Better resolution.** Removing the borrowed $\gamma$ also removes the $\mathrm{sd}_\gamma=0.0073$ floor, so the four-rung test resolves exponent losses 2–9 times smaller than the three-rung test at equal per-run noise.
- **The rungs must share a recipe.** Independent per-rung offsets of $10^{-3}$ inflate the size to 0.31–0.44.
- **Cost.** The ladder costs $1+10^{-1}+10^{-2}+10^{-3}=1.111$ times the top run.

**Comparison with the forecast check.** Against $\delta=0.02$ with a break at $5\times10^{24}$, the forecast check at $5\times10^{26}$ with the public Chinchilla $s(C)$ has power 0.07–0.08 (Exp. 18). Per-run noise at frontier scale is not public. Evaluation noise alone is $3\times10^{-5}$–$1.5\times10^{-4}$ for $10^9$ evaluation tokens under our assumptions (Exp. 12); seed and data-order variance add to that. A lab that controls the recipe can answer "is the exponent falling across the last three decades?" with this ladder. It cannot answer "is our exponent smaller than the 2022 sweep's?" without assuming $\gamma$ transfers.

## 6 Discussion

**Is pretraining scaling slowing down?** In the mechanical sense, yes, by construction, at 0.66× per decade. In the genuine sense, public loss evidence cannot answer at the frontier, and the reason is not methodological. Theorem 2 shows that, even with idealised assumptions, the information in the best public sweep cannot resolve compute penalties below about 8–10× at $5\times10^{26}$–$9.4\times10^{26}$ FLOP. The bootstrap, which includes misspecification, gives 13–60× (Table 3). "The new model landed on the curve" and "it landed a little above" are both compatible with large differences in effective compute.

**Why the result is structural.** The ceiling exists because loss saturates at $E$, and its location depends on how well a sweep identifies $E$. Gadre et al.'s forecasts show that extrapolation over 2.5 decades can be accurate in loss (0.7%). Our point is about what that accuracy is worth: about 1.2× in compute at the 6.9B scale, but 4–5× at the frontier, because $\rho$ falls by $10^{-\gamma}$ per decade (§5.3). The same arithmetic implies that compute-equivalent estimates of progress (Ho et al., 2024) become less precise the closer models are to the fitted asymptote.

**Where is the next growth point?** The levers debated as successors to pretraining scale (data quality, repetition with regularisation and ensembling, synthetic data, algorithmic efficiency) are compute multipliers. At $5\times10^{26}$ FLOP a 2× multiplier moves pretraining log-loss by 0.0033, and the signal shrinks by $10^{-\gamma}$ per decade (Exp. 20). Three consequences follow:
- Comparing frontier loss with a law cannot rank these levers. By Theorem 2 this holds for any analysis of public sweeps, not just for one test.
- Matched contrasts cancel $E$ and can rank them. A/B runs at one scale with difference noise $10^{-3}$ resolve multipliers of 1.43× (50% power) at $5\times10^{26}$ (Theorem 1 with $s=10^{-3}$, since $E$ cancels in the contrast; Exp. 20).
- Whether the *exponent* itself is falling, which is the stricter meaning of "scaling is slowing", is answerable with a one-recipe four-rung ladder at per-run noise near $10^{-4}$ (Table 6).

Our analysis does not say which lever wins, and it says nothing quantitative about RL or inference-time scaling.

**Recommendations.**
1. Report forecast checks in compute units: $\hat P$, and the resolution $P_{\min}$ or a certification bound.
2. Treat $\mathrm{sd}(\ln\hat E)$, or the Theorem 2 band, as a primary output of a sweep. Use fixed recipes, many budgets and non-collinear designs (see also Kricheli et al., 2026).
3. To test for exponent slowdowns, use one-recipe ladders of at least four rungs, and measure per-run noise.
4. Measure growth levers with matched contrasts at the target scale.
5. Report sensitivity to excluded runs.

### 6.1 Falsifiable predictions

- **P1 (ceiling scaling).** In controlled sweeps, the empirical forecast error far beyond the sweep approaches $\mathrm{sd}(\ln\hat E)$, and the compute value of a fixed relative error grows as $(1+\epsilon/\rho)^{1/\gamma}$. *Falsified* if held-out runs far beyond a sweep consistently show compute-equivalent errors much smaller than the Theorem 2 band.
- **P2 (budget allocation).** At fixed run count, $\mathrm{sd}(\ln\hat E)$ falls roughly as $K^{-0.38}$ up to about 48 budgets when per-budget offsets dominate.
- **P3 (four-rung invariance).** On one-recipe ladders, $g_1g_3=g_2^2$ within noise, whatever the recipe's quality or exponent. A sustained $g_1g_3>g_2^2$ at the top of successive ladders would be direct evidence that the exponent is falling within a recipe.
- **P4 (absorption).** Refitting a no-break law to data with a break raises $\hat E$ (Exp. 6a).

## 7 Limitations

- **Functional form.** Theorems 1 and 2 are stated for parametric classes (the Chinchilla form; Gadre et al.'s Eq. 4). Theorem 2 remains valid for any larger class, but its numbers are lower bounds on what can be missed only if the true law is in the class. If the true curve does not saturate at a constant $E$, the ceiling describes the fitted law, not nature.
- **Gaussian, known-covariance noise in Theorem 2.** Giving the analyst the true $\Sigma$ can only help detection, so an unknown $\Sigma$ does not weaken the bound. Non-Gaussian noise is different: for some pairs of laws, heavier-tailed noise could be easier to tell apart, and we have not proved a distribution-free version. The Chinchilla noise level ($7.5\times10^{-3}$) is mostly misfit of a digitised figure rather than seed noise, so the $7.7$–$9.7\times$ bands describe these data under the assumption that misfit behaves like noise. The iid $10^{-3}$ and $3\times10^{-3}$ rows show what a cleaner sweep of the same design would allow.
- **Public data.** The Chinchilla runs are digitised from a figure, and their ceilings move by up to three orders of magnitude when five runs are restored. The Gadre fitting set has five runs, and its 6.9B targets use a different learning rate and weight decay. Neither suite reaches $10^{22}$ FLOP. The frontier anchor ($9.4\times10^{26}$) is an Epoch estimate with range $5\times10^{26}$–$2\times10^{27}$, not a disclosure.
- **Noise anchors.** The correlated-noise anchors are small-scale and partly hyperparameter-driven (§5.4). Frontier seed and recipe variance is not public, so the ladders' feasibility is conditional on per-run noise near $10^{-4}$.
- **Ladders.** Propositions 4 and 5 assume compute-optimal rungs with a shared recipe. Per-rung offsets of $10^{-3}$ inflate the size to 0.31–0.44. The four-rung test detects only changes of exponent *within* the ladder.
- **Scope.** We study pretraining cross-entropy on a fixed evaluation distribution. Downstream capabilities, RL and inference-time scaling are outside our quantitative scope. We did not re-analyse Ho et al. (2024).
- **No new training runs.** P1–P4 are predictions, not results.

## 8 Conclusion

A loss curve can hide a large slowdown, and this is a limit of information, not of method. Theorem 1 gives the resolution of a forecast check in compute units and its ceiling. Theorem 2 shows that no test does better than the sweep's information allows, and that the forecast check is locally optimal. For the best public sweep, the limit at today's frontier is about an order of magnitude in compute even under idealised assumptions. Accurate published forecasts (0.7%) are worth about 1.2× in compute at the 6.9B scale and would be worth about 4–5× at the frontier. Whether the exponent itself is falling can be tested without $E$ or a borrowed $\gamma$ by a one-recipe four-rung ladder, given per-run noise near $10^{-4}$. The same matched designs are the right instruments for ranking the next growth levers.

## Appendix A: Frontier of the refit law

**Table A1** **[computed, Exp. 1]**. Fit: $E=1.8172$, $A=477.8$, $B=2143.4$, $\alpha=0.3473$, $\beta=0.3672$, $\gamma=0.1785$; the 80% bootstrap interval for $\gamma$ is $[0.173,0.186]$. Rows at $10^{23}$ and above are extrapolations.

| $C$ (FLOP) | $L^*$ | $R=L^*-E$ | $\rho$ | gain from next 10× |
|---|---|---|---|---|
| $10^{21}$ | 2.304 | 0.487 | 0.211 | 0.164 |
| $10^{23}$ | 2.031 | 0.214 | 0.105 | 0.072 |
| $10^{25}$ | 1.911 | 0.094 | 0.049 | 0.032 |
| $10^{27}$ | 1.859 | 0.041 | 0.022 | 0.014 |

## Appendix B: Retained results from revisions 1–2 (condensed)

**In-sweep analysis of the Chinchilla runs (Exps. 2, 8, 9, 9b, 17).**
- The calibrated in-sweep test rejects the five-parameter form on the 240 runs ($p=1/301$ under Gaussian and wild-cluster nulls). About 73% of the residual variance is smooth structure the form does not capture, so the rejection concerns the form as a whole.
- A two-break fit with post hoc breakpoints gives local exponents 0.187, 0.166 and 0.175. The top-segment change is $\hat\delta_2=-0.009$ (95% compute-bin CI $[-0.075,0.015]$, not adjusted for breakpoint selection), so the data show no slowdown at the top of their range.
- In simulation, the profiled test detects $\delta=0.02$ at a $10^{28}$ window end with power 1.00 for $\sigma_w\le3\times10^{-4}$ and 0.22 at $10^{-3}$. With fitted-null calibration at $\sigma_w=10^{-3}$, the size is 2/40 and the power 39/40.
- Scaling the Huber threshold with the noise raises the power at $\sigma_w=2.5\times10^{-3}$ from 0.12 to 0.22–0.23 at $\delta=0.02$.

**Data-wall milestones (Exps. 4, 10, 11).**
- Under the Muennighoff et al. (2023) law with a consistent excess-parameter threshold, compute efficiency falls to 50% at $71\times C_{\rm wall}$, identically for every unique-data stock $U$, because the milestones scale as $U^{(\alpha+\beta)/\alpha}$ (Prop. 3′).
- Under the additive-penalty fits of Lovelace et al. (2026), the same milestone settles at 28–36× for $U\ge10^{10}$ (1,000× and 7,822× in their effective-data refits). All values at $U\ge10^{10}$ extrapolate by 2–6 decades.
- We have not implemented SoftQ (Xu et al., 2026).
- By Lemma 1, at matched efficiency all mechanisms are equally detectable by a residual check. The mechanisms differ in their response to the data lever itself, which matched data-doubling experiments already measure (Muennighoff et al., 2023; Lovelace et al., 2026; Kim et al., 2025). We claim no novelty there.

**Calendar illustration (not a forecast).** Revision 1's calendar conversion of data-wall milestones assumed sustained 3–5× annual compute growth from a $4.6\times10^{26}$ anchor. It is kept only for traceability (`results/exp10_log.txt`).

**Corrections across revisions.**
- *Revision 3.* (a) The Chinchilla-form Gadre analysis is withdrawn as a headline and replaced by their own law. (b) The three-rung ladder is no longer called $E$-free and decisive; it is conditional on $\gamma$ transfer. (c) "Certify" is reserved for the bootstrap bound. (d) The frontier anchor is updated. (e) The Exp. 14 agreement is reported for non-saturated cells.
- *Revision 2.* The mechanism power comparison and the claim that "correlated noise destroys power" were withdrawn.

## References

All entries were checked to exist by web search in November–December 2026.

1. Besiroglu, T., Erdil, E., Barnett, M., & You, J. (2024). *Chinchilla Scaling: A replication attempt.* arXiv:2404.10102. Data: github.com/epoch-research/analyzing-chinchilla.
2. Bryant, C. M., & Liu, H. (2026). *Practical Scaling Laws: Converting Compute into Performance in a Data-Constrained World.* arXiv:2605.09189.
3. Caballero, E., Gupta, K., Rish, I., & Krueger, D. (2023). *Broken Neural Scaling Laws.* ICLR 2023. arXiv:2210.14891.
4. Choshen, L., Zhang, Y., & Andreas, J. (2025). *A Hitchhiker's Guide to Scaling Law Estimation.* ICML 2025. arXiv:2410.11840.
5. DeepSeek-AI (2025). *DeepSeek-R1 incentivizes reasoning in LLMs through reinforcement learning.* Nature. doi:10.1038/s41586-025-09422-z.
6. Epoch AI (2026). *Notable AI Models* (database; epoch.ai/data/generated/notable_ai_models.csv, consulted December 2026). GPT-6 Astra: 9.4e26 FLOP, confidence "Likely", estimated range about 5e26–2e27; Grok 4: 5e26 FLOP, "Speculative".
7. Gadre, S. Y., Smyrnis, G., Shankar, V., et al. (2025). *Language models scale reliably with over-training and on downstream tasks.* ICLR 2025. arXiv:2403.08540. Data: github.com/mlfoundations/scaling.
8. Hernandez, D., et al. (2022). *Scaling Laws and Interpretability of Learning from Repeated Data.* arXiv:2205.10487.
9. Ho, A., Besiroglu, T., Erdil, E., Owen, D., Rahman, R., Guo, Z. C., Atkinson, D., Thompson, N., & Sevilla, J. (2024). *Algorithmic progress in language models.* NeurIPS 2024. arXiv:2403.05812.
10. Hoffmann, J., Borgeaud, S., Mensch, A., et al. (2022). *Training Compute-Optimal Large Language Models.* NeurIPS 2022. arXiv:2203.15556.
11. *Improving Data-Constrained Scaling with Hyperparameter Transfer and Ensembling* (2026). arXiv:2610.37842.
12. Kaplan, J., McCandlish, S., Henighan, T., et al. (2020). *Scaling Laws for Neural Language Models.* arXiv:2001.08361.
13. Kim, K., Kotha, S., Liang, P., & Hashimoto, T. (2025). *Pre-training under infinite compute.* arXiv:2509.14786.
14. Kricheli, J. S., Reid, A. L., Sarkar, S., Gandikota, V., & Shakarian, P. (2026). *Tokens-per-Parameter Coverage Is Critical for Robust LLM Scaling Law Extrapolation.* NeurIPS 2026. arXiv:2605.08541.
15. Le Cam, L. (1973). *Convergence of estimates under dimensionality restrictions.* Annals of Statistics 1, 38–53.
16. Lovelace, J., Belardi, C., Kundurthy, S., Sudhakar, S., & Weinberger, K. Q. (2026). *Prescriptive Scaling Laws for Data Constrained Training.* arXiv:2605.01640.
17. Lu, C.-P. (2026). *Continued AI Scaling Requires Repeated Efficiency Doublings.* arXiv:2603.28507.
18. Muennighoff, N., Rush, A. M., Barak, B., et al. (2023). *Scaling Data-Constrained Language Models.* NeurIPS 2023. arXiv:2305.16264.
19. Neyman, J., & Pearson, E. S. (1933). *On the Problem of the Most Efficient Tests of Statistical Hypotheses.* Philosophical Transactions of the Royal Society A 231, 289–337.
20. Pearce, T., & Song, J. (2024). *Reconciling Kaplan and Chinchilla Scaling Laws.* TMLR 2024. arXiv:2406.12907.
21. Porian, T., Wortsman, M., Jitsev, J., Schmidt, L., & Carmon, Y. (2024). *Resolving Discrepancies in Compute-Optimal Scaling of Language Models.* NeurIPS 2024. arXiv:2406.19146.
22. Qin, T., Hamidieh, K., & Alvarez-Melis, D. (2026). *Bridging Compute- and Data-Optimal Pretraining.* arXiv:2607.25271.
23. Ruan, Y., Maddison, C. J., & Hashimoto, T. (2024). *Observational Scaling Laws and the Predictability of Language Model Performance.* NeurIPS 2024. arXiv:2405.10938.
24. Snell, C., Lee, J., Xu, K., & Kumar, A. (2024). *Scaling LLM Test-Time Compute Optimally can be More Effective than Scaling Model Parameters.* arXiv:2408.03314.
25. Tsybakov, A. B. (2009). *Introduction to Nonparametric Estimation.* Springer.
26. Villalobos, P., Ho, A., Sevilla, J., Besiroglu, T., Heim, L., & Hobbhahn, M. (2024). *Will we run out of data? Limits of LLM scaling based on human-generated data.* arXiv:2211.04325.
27. Xu, Z., Wu, S., Cho, H., Hu, W., & Wang, Y. (2026). *Data-Constrained Language Model Pretraining: Improved Regularization and Scaling Laws.* arXiv:2606.06888.
28. Xue, F., Fu, Y., Zhou, W., Zheng, Z., & You, Y. (2023). *To Repeat or Not To Repeat: Insights from Scaling LLM under Token-Crisis.* NeurIPS 2023. arXiv:2305.13230.
