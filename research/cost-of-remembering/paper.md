# 记住一个比特要付多少功率：驱动记忆的能耗下限

**2027-01-02 · 理论与数值研究 · 未经同行评审**

## 摘要

Landauer 原理给出了**擦除**一个比特的最低代价 $k_BT\ln2$。本文问的是**记住**它要付多少：一个本来会遗忘的系统，靠持续耗能来保住一个比特，最低功率是多少？

设系统在不供能时以谱隙 $g$ 弛豫（即遗忘时间为 $1/g$），供能通道独立于这一被动过程。本文证明，在两个存储状态中，至少有一个的耗散满足

$$\boxed{P \;\ge\; 4k_BT\,(g-\kappa_0-\kappa_1)}$$

其中 $\kappa_0,\kappa_1$ 是被动噪声把系统踢出两个状态的速率。记忆极持久时，下限趋于 $4k_BTg$，即**每个遗忘时间 $4k_BT$**。它与分子数、反应机制和隐藏变量无关。对一维扩散过程，这个常数可以达到，不能再改进。

另有两个结果，适用于“多数表决”型分子记忆：

- **只有一种固定驱动力的燃料时**，代价随寿命对数增长：$P\ge k_BT\,g\ln(g/2\kappa)$。
- **寿命受驱动力限制**：$N$ 个单元的记忆，寿命至多按 $\cosh^{N}(f/2)$ 增长。数值搜索发现，有内部分工的结构可以突破这一条，所以它不是普适定律。

![图 1](figure.png)

*图 1。左：实线是定理 1，虚线是定理 2，蓝线是多数表决记忆的数值最优代价，橙点是固定驱动力的具体机器（$f=2,5,20$）。右：最省功率的永久比特的概率分布。数据由 `verify.py` 计算，无拟合参数。*

## 1. 问题与假设

记忆分两种。一种靠能垒，例如 DNA 和闪存，被动弛豫本来就慢，保存时不必供能。另一种的载体本身不断丢失状态，例如会被去磷酸化的蛋白、会漏电的电容，必须持续修复。本文研究第二种。

可读状态 $i$ 取自有限集合 $S$，允许另有任意隐藏变量（酶、控制器等）。

- **A1 被动通道**：速率 $k_{ij}$ 对平衡分布 $\nu$ 满足细致平衡，即 $\nu_ik_{ij}=\nu_jk_{ji}$，谱隙为 $g$。供能不改变这些速率，它们也不依赖隐藏变量。
- **A2 驱动通道**：任意多个，任意机制，与被动通道分开计算熵产生，并满足局部细致平衡。
- **A3 稳态**：整个系统处于稳态，温度为 $T$，功率 $P$ 等于 $k_BT$ 乘熵产生率。

A1 是关键假设。如果供能的方式是抬高能垒、减慢被动过程本身，$g$ 就变了，必须代入新的 $g$。

比特的值由 $S$ 的划分 $S=S_0\cup S_1$ 读出。$\mu_x$ 是处于 $S_x$ 时的条件分布，$\kappa_x=\sum_{i\in S_x,j\notin S_x}\mu_x(i)k_{ij}$，$P_x$ 是存着 $x$ 时 $S_x$ 内部的耗散率。

## 2. 定理 1：普适下限

**定理 1。** 存在权重 $w_0+w_1=1$，$w_x\ge0$，使 $w_0P_0+w_1P_1\ge4k_BT(g-\kappa_0-\kappa_1)$。因此 $\max(P_0,P_1)\ge4k_BT(g-\kappa_0-\kappa_1)$。两个状态对称时，$P_0$ 与 $P_1$ 各自满足此式。

**证明。**

*(i) 只看被动通道。* 每个通道的熵产生非负，所以丢掉驱动通道只会低估代价。再用对数和不等式消去隐藏变量，并记 $f_x=\mu_x/\nu$：

$$\frac{P_x}{k_BT}\ge\sum_{\{i,j\}\subset S_x}\nu_ik_{ij}\,(f_x(i)-f_x(j))\ln\frac{f_x(i)}{f_x(j)} .$$

这一步是已知结果，见 Horowitz 等 [1, 2]。

*(ii) 换成平方根。* 由 $(a-b)\ln(a/b)\ge4(\sqrt a-\sqrt b)^2$，得 $P_x\ge4k_BT\,E_x$，其中 $E_x=\sum_{\{i,j\}\subset S_x}\nu_ik_{ij}(\sqrt{f_x(i)}-\sqrt{f_x(j)})^2$。

*(iii) 两个状态合起来看。* 取 $h=\alpha\sqrt{f_0}-\beta\sqrt{f_1}$，$\alpha^2+\beta^2=1$，并选 $\alpha,\beta\ge0$ 使 $\sum_i\nu_ih_i=0$。两个函数支撑不相交，故 $\sum_i\nu_ih_i^2=1$。由谱隙的定义，

$$g\le\sum_{\{i,j\}}\nu_ik_{ij}(h_i-h_j)^2=\alpha^2E_0+\beta^2E_1+\sum_{\text{跨界}}\nu_ik_{ij}\left(\alpha\sqrt{f_0(i)}+\beta\sqrt{f_1(j)}\right)^2 .$$

由 Minkowski 与 Cauchy–Schwarz 不等式，跨界项不超过 $(\alpha\sqrt{\kappa_0}+\beta\sqrt{\kappa_1})^2\le\kappa_0+\kappa_1$。取 $w_0=\alpha^2$，$w_1=\beta^2$ 即得。对称时 $E_0=E_1$，结论对每个状态成立。∎

**直观解释。** 存 0 和存 1 的两个分布互不重叠，它们的平方根之差必然是一个“激发态”，而被动弛豫的最低激发能就是 $g$。常数 4 来自熵产生与平方根梯度之间的换算。

**常数 4 不能改进。** 考虑扩散系数为 $D$ 的一维过程，$\phi_1$ 是谱隙对应的本征函数。取 $\mu_\pm\propto\phi_1^2\nu$，分别限制在 $\phi_1>0$ 和 $\phi_1<0$ 的区域。此时 (ii) 取等号，被动通道的代价恰为 $4k_BTg$，密度在分界点按二次方趋零，因此不会越界。若驱动通道的迁移系数为 $M$，总代价为 $4k_BTg(1+D/M)$，$M\to\infty$ 时达到下限。谐振情形下 $\mu_\pm\propto y^2e^{-y^2/2}$（图 1 右）。

**推论 1（允许隐藏标签和读数重叠）。** 若永久保存的比特由隐藏变量参与维持，$\mu_0,\mu_1$ 可以重叠。记 $c=\sum_i\sqrt{\mu_0(i)\mu_1(i)}$，则两态平均功率满足 $(P_0+P_1)/2\ge2k_BTg(1-c)$。证明：同样取 $h$，此时 $\sum_i\nu_ih_i^2\ge1-c$，而 $E(h)\le(\alpha\sqrt{E_0}+\beta\sqrt{E_1})^2\le E_0+E_1$。∎ 所以把标签藏起来不能逃掉代价，但常数会变弱。

**推论 2（$M$ 个状态）。** $\max_xP_x\ge4k_BT(\lambda_{M-1}-2\max_x\kappa_x)$，$\lambda_0=0<\lambda_1=g\le\lambda_2\le\dots$ 是被动弛豫谱。证明：在 $M$ 个 $\sqrt{f_x}$ 的线性组合中，取与前 $M-1$ 个本征函数正交的一个，重复 (iii)。∎

## 3. 定理 2：固定驱动力的燃料

达到定理 1 的下限，需要随状态变化的驱动力。细胞里的燃料通常只有近似固定的驱动力，例如 ATP 水解。

模型：$N$ 个（奇数）相同的两态单元，每个方向以速率 $\ell$ 自发翻转，故 $g=2\ell$。所有速率只依赖“1”的个数 $n$，由多数决定比特值。两种酶的驱动力分别为 $+f$ 和 $-f$（以 $k_BT$ 计），速度可任意依赖于 $n$。

**定理 2。** 若 $\kappa\le\ell$，则每个状态

$$P\ge2\ell\,k_BT\ln\frac{\ell}{\kappa}=k_BT\,g\ln\frac{g}{2\kappa}.$$

**证明。** 取多数为 1 的状态，$m=(N+1)/2\le n\le N$，条件分布为 $\mu_n$。稳态下每条边的净流为零，所以驱动净流等于被动净流 $J_n=\ell[(n+1)\mu_{n+1}-(N-n)\mu_n]$。由于相邻概率比不会低于 $e^{-f}(N-n)/(n+1)$，$-f$ 酶的净流总是向下，所以无论两种酶如何分担，$P/k_BT\ge f\sum_nJ_n=f\{\ell\,\mathbb E[2n-N]-\kappa\}$，其中 $\kappa=\ell m\mu_m$。

另一方面，相邻概率之比不超过 $e^f(N-n)/(n+1)\le e^f$，所以 $\ln(1/\mu_m)\le f(n-m)+\ln(1/\mu_n)$。对 $\mu$ 取平均，得 $f\,\mathbb E[n-m]\ge\ln(1/\mu_m)-H(\mu)$。状态共有 $m$ 个，故 $H(\mu)\le\ln m$，右边至少为 $\ln(\ell/\kappa)$。再用 $2n-N=2(n-m)+1$，得 $P/k_BT\ge2\ell\ln(\ell/\kappa)+f(\ell-\kappa)$，末项非负。∎

驱动力很强时可以接近：始终全力修复的多数表决机器，在 $N\to\infty$ 时代价与下限之比趋于 $1/(1-2\ln2/f)$，$f=20$ 时约为 1.07。

## 4. 定理 3：驱动力决定寿命上限

同一模型，但只要求每个标记的丢失速率至少为 $k$，其余速率任意，且上行与下行速率之比不超过 $e^f$（乘以组合因子）。

**定理 3。** 从全满状态出发，失去多数的平均时间满足 $k\tau\le(N+1)\cosh^{N-1}(f/2)$。因此 $\frac1N\ln(k\tau)$ 的极限不超过 $\ln\cosh(f/2)$，全力修复的多数表决可以达到这一指数。

**证明。** 生灭过程给出 $\tau=\sum_{j=m}^N\frac{1}{b_j\pi_j}\sum_{i\ge j}\pi_i$，$b_j\ge kj$。由速率比的限制，$\pi_i/\pi_j\le p_i/p_j$，$p$ 是参数为 $q=e^f/(1+e^f)$ 的二项分布。$p$ 对数凹，故 $\sum_{i\ge j}p_i/p_j\le1/p_m$，从而 $k\tau\le\frac{N-m+1}{m}\cdot\frac1{p_m}=1/p_m$。又 $p_m=\binom Nm q\,[2\cosh(f/2)]^{-(N-1)}$，$q\ge\tfrac12$，$\binom Nm\ge2^N/(N+1)$，代入即得。∎

**这条不普适。** 若允许单元有分工（速率依赖于具体哪些单元出错），$N=5$、$f=2$ 时数值搜索找到了寿命 9.00 的机器，而可交换机器的最优值是 4.20（单位 $1/k$）。这种情形的真正上限未知。

## 5. 数值核验

| 检查 | 结果 |
|---|---|
| 定理 1：随机可逆系统 18,349 个，2–7 个状态，约一半取在最优解附近 | 无反例；最小余量 $-9\times10^{-16}$，属舍入误差 |
| 推论 1：随机分布 20,000 对 | 无反例 |
| 常数 4：谐振、双阱、倾斜四次势，网格 1,000 到 16,000 点 | 代价$/g$ 从 3.980–3.989 收敛到 3.998–4.000 |
| 多数表决的最优代价，$\kappa\sim10^{-11}$–$10^{-8}\,g$ | $N=3,11,101,1001$ 时为 28.7、7.94、5.03、4.31，逐步接近 4 |
| 定理 2：55 组 $(N,f)$ | 无反例；$f=20$ 时代价与下限之比从 1.37 降到 1.14 |
| 独立的随机轨迹模拟（$N=21$，$f=1$） | 功率 4.53，精确值 4.57；切换速率 0.269，精确值 0.270 |

离散网格上略低于 4 与定理不矛盾：网格上 $\kappa$ 不严格为零。数值检查只能发现错误，不能代替证明。

## 6. 数量级

以下温度、弛豫时间和 ATP 自由能都是**假设值**，只用来说明量级。

- 300 K 时，被动遗忘时间为 1 秒的比特，最低功率为 $4k_BT/\text{s}\approx1.7\times10^{-20}$ W。
- 若一次 ATP 水解提供约 $20k_BT$，普适下限约等于每 5 个遗忘时间消耗 1 个 ATP。
- 若标记每分钟自发翻转一次（$\ell=1$/分钟），要保存 100 年，普适下限为 $8k_BT$/分钟；固定驱动力时为 $36k_BT$/分钟，约 1.8 个 ATP。

寿命从 1 分钟延长到 100 年，代价只有每分钟几十个 $k_BT$。**所以能量本身很少是瓶颈，难的是造出足够协同的修复机制。** 这是由定理得到的推断，未经实验检验。

## 7. 与已有工作的关系

| 已有工作 | 与本文的关系 |
|---|---|
| Horowitz、Zhou、England 2017 [1]；Horowitz、England 2017 [2] | 给出维持**指定**分布的最低代价，即证明的 (i)。本文对所有能存一个比特的分布求最小值 |
| Tanabe 2026 [3] | 最接近的工作。给出独立对称噪声下大量比特的最优代价，低密度时每比特 $4\ln2\,\lambda=1.39\,g$。比特很多时它更强；只存一个比特时本文的 $4g$ 更强，且适用于一般可逆被动过程 |
| Chiuchiú 等 2018 [4] | 认为刷新足够频繁时代价可任意小。其估算用单个势阱内的谐振近似，不计阱间弛豫；按本文，$g$ 应取阱间速率，能垒高时它本来就极小。两者不矛盾 |
| Mislan 2026 [5] | 给出在指定对比度 $r$ 下维持组成型记忆的代价 $2\ell nr\,\mathrm{artanh}\,r$，$r\to0$ 时下限趋于零。本文不指定对比度，而是要求两个状态可区分，所以下限不为零。另给出生长分裂中的记忆每次分裂代价至多 $C\ln T$ 的构造（上界），与定理 2 的对数下界设定不同 |
| Santolin 等 2025 [6]；Falasco、Esposito 2025 [7] | 用熵产生约束亚稳态逃逸率 |
| Owen 等 2023 [8]；Liang 等 [9] | 用驱动力约束开关灵敏度和对称破缺，不涉及记忆寿命 |

在 2027-01-02 的检索中，没有见到定理 1 的形式 $4k_BT(g-\kappa_0-\kappa_1)$，也没有见到定理 2。这不等于没有人做过。证明所用的工具（谱隙、平方根不等式、本征函数的节点区域）都是标准的，新的是它们的组合和结论。文献 [1, 2, 6–9] 只读了摘要或检索摘录；[3, 4, 5] 读了正文的相关部分。

## 8. 它离诺奖级别有多远

**很远，现在不能这样称呼它。** 诺奖级成果需要改变一个领域，并经过多年独立检验。目前有的是：一条简洁的定理、可查的证明、可重跑的数值检查。还缺：

1. **独立审查**：需要随机热力学方向的专家核对证明和新颖性。
2. **实验**：可用光镊或反馈阱中的胶体粒子，测量在谐振势中保持“左或右”的最低耗散，预测是每个弛豫时间 $4k_BT$。实验须把反馈控制器的代价计入，并让修复通道独立于热噪声通道。
3. **重要性**：能否解释真实记忆（突触、表观遗传、存储器）的设计，目前没有证据。实际器件的耗散一般远高于此下限，它未必是起作用的约束。

**什么结果会推翻它**：找到一个满足 A1–A3 的系统，其两个状态的功率都低于 $4k_BT(g-\kappa_0-\kappa_1)$。

**开放问题**：有限 $N$ 下代价与寿命的精确关系；有分工结构的寿命上限（第 4 节的反例说明它更高）；量子版本。

## 复现

```
pip install numpy scipy matplotlib
python verify.py    # 约 30 秒，写出 results.json
python figure.py    # 写出 figure.png
```

## 参考文献

1. J. M. Horowitz, K. Zhou, J. L. England, *Minimum energetic cost to maintain a target nonequilibrium state*, Phys. Rev. E 95, 042102 (2017). https://pubmed.ncbi.nlm.nih.gov/28505816
2. J. M. Horowitz, J. L. England, *Information-Theoretic Bound on the Entropy Production to Maintain a Classical Nonequilibrium Distribution Using Ancillary Control*, Entropy 19, 333 (2017). https://www.mdpi.com/1099-4300/19/7/333
3. K. Tanabe, *Thermodynamic limits of information storage under persistent noise*, arXiv:2611.35518 (2026). https://arxiv.org/abs/2611.35518
4. D. Chiuchiú 等, *Cost of remembering a bit of information*, arXiv:1703.05544. https://arxiv.org/abs/1703.05544
5. M. Mislan, *The Thermodynamic Cost of Heredity*, Hexagon 2612.00858 (2026). https://hexagonmath.org/2612.00858
6. Santolin、Freitas、Esposito、Falasco, Phys. Rev. E 111, 024106 (2025). https://orbilu.uni.lu/bitstream/10993/66889/1/176_25_SantolinFreitasEspositoFalascoPRE.pdf
7. *Macroscopic stochastic thermodynamics*, Rev. Mod. Phys. 97, 015002 (2025). https://arxiv.org/abs/2307.12406
8. J. A. Owen, P. Talla, J. W. Biddle, J. Gunawardena, *Thermodynamic bounds on ultrasensitivity in covalent switching* (2023). https://arxiv.org/abs/2211.10472
9. S. Liang, P. De Los Rios, D. M. Busiello, *Universal thermodynamic bounds on symmetry breaking in biochemical systems*. https://arxiv.org/abs/2212.12074
