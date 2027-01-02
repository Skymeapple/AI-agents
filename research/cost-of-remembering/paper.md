# 记住一个比特要付多少功率：驱动记忆的能耗下限

**2027-01-02 · 理论与数值研究 · 未经同行评审**

## 摘要

Landauer 原理给出了**擦除**一个比特的最低代价 $k_BT\ln2$。本文问的是**记住**它要付多少：一个本来会遗忘的系统，靠持续耗能来保住信息，最少要耗散多少？

设系统不受修复时以速率 $g$ 遗忘，且修复机制不改变这一被动过程。主要结果是：在时间 $T_f$ 内始终能以错误率 $\varepsilon$ 读出一个比特，平均总耗散满足

$$\boxed{W_{\mathrm{diss}}\ge2k_BT\,g\,T_f\left(1-2\sqrt{\varepsilon(1-\varepsilon)}\right)}$$

它对任意随时间变化的操作、任意隐藏变量成立，常数 2 不能改进，核心证明已由 Lean 4 逐步检查。同一思路还给出：

- **稳态记忆**：两个状态中至少一个的功率满足 $P\ge4k_BT(g-\kappa_0-\kappa_1)$，$\kappa_x$ 是被动噪声造成的切换速率。常数 4 也不能改进。
- **很多比特**：平均功率不低于 $4k_BT$ 乘以最低 $M$ 个遗忘速率的平均值，$M$ 是要区分的信息条数。
- **量子纠错**：物理比特以速率 $\gamma$ 受独立热噪声时，保存 $K$ 个逻辑量子比特的功率至少约为 $2\ln2\cdot\gamma k_BT\cdot K$，与纠错码和物理比特数无关。
- **分子记忆**：燃料只有一种固定驱动力时，代价随寿命对数增长，寿命也受驱动力限制（第 3、4 节）。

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

## 5. 推广：任意操作、很多比特、量子记忆

前几节要求稳态，并要求读数几乎不出错。这一节去掉这些限制。对被动通道的假设 A1 不变；驱动可以随时间任意变化，可以带任意隐藏变量，也可以事先知道存的是什么。比特必须能从 $S$ 读出：如果它另存在没有噪声的地方，就不需要付这笔代价。

### 定理 4：有限时间、有限错误率

**定理 4。** 设在 $[0,T_f]$ 的每一时刻，都能从 $S$ 以平均错误率不超过 $\varepsilon\le\frac12$ 读出比特。则存 0 与存 1 两种情形的平均总耗散满足

$$\boxed{W_{\mathrm{diss}}\;\ge\;2k_BT\,g\,T_f\left(1-2\sqrt{\varepsilon(1-\varepsilon)}\right)}$$

**证明。** 每个通道在每一时刻的熵产生率都非负，所以总耗散不低于被动通道的耗散。推论 1 的证明没有用到稳态，故每一时刻的平均耗散率不低于 $2k_BTg(1-c)$。设读数区域在两种情形下的概率为 $a,b$，由 Cauchy–Schwarz 不等式，$c^2\le\left(\sqrt{ab}+\sqrt{(1-a)(1-b)}\right)^2\le1-(a-b)^2$，而 $a-b\ge1-2\varepsilon$，故 $c\le2\sqrt{\varepsilon(1-\varepsilon)}$。对时间积分即得。∎

与定理 1 相比，它不需要稳态，也不含切换速率 $\kappa$。$W_{\mathrm{diss}}$ 是耗散量；外界实际供给的自由能，还要减去记忆初末自由能之差，时间很长时这一差别可忽略。

**常数 2 不能改进。** 两个极限都达到它。(a) 单个对称两态单元，耗散率为 $\ell(1-2\varepsilon)\ln\frac{1-\varepsilon}{\varepsilon}$，与下限之比在 $\varepsilon\to\frac12$ 时趋于 1。(b) 很不对称的双阱：深阱一侧放着不管，代价趋于 0；浅阱一侧代价为 $4g$；平均为 $2g$。

**这个定理的有限状态情形已由 Lean 4 检查。** `lean/MemoryCost.lean` 从速率、细致平衡和熵产生的定义出发，证到上式，没有使用 `sorry` 或额外公理。检查的前提是两条：联合分布处处为正；总熵产生率不低于被动通道的熵产生率。其余定理没有做这种检查。

### 定理 5：很多条信息

设要区分 $M$ 条等概率的信息，信息 $x$ 对应 $S$ 上的分布 $\mu_x$，被动弛豫谱为 $0=\lambda_0<\lambda_1\le\lambda_2\le\dots$

**定理 5。** (a) 若各 $\mu_x$ 互不重叠，则平均功率不低于最低 $M$ 个弛豫速率平均值的 4 倍：

$$\bar P\ge4k_BT\cdot\frac1M\sum_{j=0}^{M-1}\lambda_j .$$

(b) 设 $\alpha$ 是被动通道的修正对数 Sobolev 常数，即熵产生率 $\ge\alpha D(\mu\|\nu)$ 恒成立，则 $\bar P\ge k_BT\,\alpha\,I(X;S)$。

**证明。** (a) $M$ 个函数 $\sqrt{\mu_x/\nu}$ 正交归一，由 Ky Fan 原理，它们的 Dirichlet 型之和不低于最低 $M$ 个本征值之和，再用证明 (ii)。有重叠时，同样的论证给出 $\min\mathrm{Tr}(\Lambda G)$，其中 $0\le G\le\|\Gamma\|$、$\mathrm{Tr}\,G=M$，$\Gamma$ 是重叠矩阵。(b) 平均熵产生率 $\ge\alpha\,\mathbb E_xD(\mu_x\|\nu)\ge\alpha I(X;S)$。∎

$M=2$ 时 (a) 就是定理 4 的常数 $2g$。(b) 适合比特很多的情形：对独立对称噪声（每位翻转率 $\lambda$），$\alpha=4\lambda$，给出每比特 $4\ln2\,\lambda$，正是 Tanabe [3] 低密度时的最优值。所以 (b) 把他的低密度下界推广到了任意可逆噪声；在他的模型里，他给出的精确边界更强。

### 定理 6：量子记忆

**定理 6。** (a) 设系统受热噪声作用，用满足细致平衡（GNS 意义）的 Lindblad 方程描述，KMS 谱隙为 $g$。若始终能以平均错误率 $\varepsilon$ 区分两个存储态，则定理 4 的下限照样成立。

(b) 设 $n$ 个物理量子比特各自独立地以速率 $\gamma$ 被重置到热平衡态 $\sigma$（去极化噪声是 $\sigma=\frac12\mathbb 1$ 的特例）。若要保持 $K$ 个逻辑量子比特与外部参考系的纠缠，则无论用什么纠错码、多少物理比特、怎样操作，

$$\boxed{P\;\ge\;\gamma k_BT\,I(R{:}S)\;\approx\;2\ln2\cdot\gamma k_BT\cdot K}$$

右式对应几乎没有逻辑错误的情形。

**证明。** (a) 在 Davies 生成元的跃迁算符表示下，逐项使用 $(a-b)\ln(a/b)\ge4(\sqrt a-\sqrt b)^2$，得熵产生率 $\ge4\mathcal E(\sqrt\rho)$，这是已知的量子 Stroock–Varopoulos 不等式 [10]。再对 $\sigma^{-1/4}\sqrt{\rho_x}\,\sigma^{-1/4}$ 重复推论 1 的论证，重叠变为 $\mathrm{Tr}\sqrt{\rho_0}\sqrt{\rho_1}$，它不超过保真度，也就不超过 $2\sqrt{\varepsilon(1-\varepsilon)}$。加入辅助系统只会增加被动通道的熵产生，因为局部噪声不会增加它与系统的互信息。

(b) 记 $R$ 为参考系，$A$ 为全部无噪声的辅助系统，$E_i$ 为重置第 $i$ 个比特的操作。第 $i$ 个噪声通道的熵产生率恰为 $\gamma[D(\rho\|E_i\rho)+D(E_i\rho\|\rho)]\ge\gamma D(\rho\|E_i\rho)$。逐个比特展开并用数据处理不等式，得 $\sum_iD(\rho\|E_i\rho)\ge D(\rho_{RSA}\|\sigma^{\otimes n}\otimes\rho_{RA})\ge D(\rho_{RS}\|\sigma^{\otimes n}\otimes\rho_R)\ge I(R{:}S)$。能无误恢复纠缠时，$I(R{:}S)\ge2K\ln2$；恢复态与理想态的迹距离为 $\delta$ 时，由 Alicki–Fannes–Winter 不等式，$I(R{:}S)\ge2K\ln2\,(1-\delta)-(1+\delta)h\!\left(\frac{\delta}{1+\delta}\right)$，$h$ 为二元熵。∎

(b) 的含义是：纠错码再好，也不能让保存逻辑量子比特的能耗低于一个与 $K$ 成正比的量。系数 2 来自纠缠的互信息；同一论证用于 $K$ 个经典比特时，给出的是 $\ln2\cdot\gamma k_BTK$。这是两个下界之比，不证明量子记忆实际上一定贵一倍。

**不适用的情形。** 只有退相位、没有能量弛豫的噪声，谱隙为零，经典比特可以免费保存。编码在能垒很高的物质里时，$g$ 本来就极小。(a) 中只满足 KMS 对称而不满足 GNS 条件的噪声，已知可以违反所用的不等式 [11]。

## 6. 数值核验

| 检查 | 结果 |
|---|---|
| 定理 1：随机可逆系统 18,349 个，2–7 个状态，约一半取在最优解附近 | 无反例；最小余量 $-9\times10^{-16}$，属舍入误差 |
| 推论 1：随机分布 20,000 对 | 无反例 |
| 常数 4：谐振、双阱、倾斜四次势，网格 1,000 到 16,000 点 | 代价$/g$ 从 3.980–3.989 收敛到 3.998–4.000 |
| 多数表决的最优代价，$\kappa\sim10^{-11}$–$10^{-8}\,g$ | $N=3,11,101,1001$ 时为 28.7、7.94、5.03、4.31，逐步接近 4 |
| 定理 2：55 组 $(N,f)$ | 无反例；$f=20$ 时代价与下限之比从 1.37 降到 1.14 |
| 定理 4 的常数：单个单元，$\varepsilon=0.01,0.1,0.3,0.49$ | 耗散与下限之比为 1.405、1.099、1.015、1.00003 |
| 定理 4 的常数：倾斜双阱 | 浅阱一侧代价$/g$ 为 4.000，所占平衡权重降到 $10^{-5}$ |
| 定理 4：60 个随机时变协议，含隐藏控制器 | 无反例；耗散至少是下限的 7.3 倍，所以这项检查较松 |
| 定理 5(a) 的重叠版：6,000 组随机分布 | 无反例；最小比值 1.25 |
| 定理 6(a)：2,500 对随机量子态，2–4 维 | 无反例；最小比值 1.08 |
| 定理 6(b)：500 个随机态，1–3 个噪声比特加参考系和辅助比特 | 无反例；熵产生率至少是 $\gamma D$ 的 1.63 倍 |
| 独立的随机轨迹模拟（$N=21$，$f=1$） | 功率 4.53，精确值 4.57；切换速率 0.269，精确值 0.270 |

离散网格上略低于 4 与定理不矛盾：网格上 $\kappa$ 不严格为零。数值检查只能发现错误，不能代替证明。

## 7. 数量级

以下温度、弛豫时间和 ATP 自由能都是**假设值**，只用来说明量级。

- 300 K 时，被动遗忘时间为 1 秒的比特，最低功率为 $4k_BT/\text{s}\approx1.7\times10^{-20}$ W。
- 若一次 ATP 水解提供约 $20k_BT$，普适下限约等于每 5 个遗忘时间消耗 1 个 ATP。
- 若标记每分钟自发翻转一次（$\ell=1$/分钟），要保存 100 年，普适下限为 $8k_BT$/分钟；固定驱动力时为 $36k_BT$/分钟，约 1.8 个 ATP。

寿命从 1 分钟延长到 100 年，代价只有每分钟几十个 $k_BT$。**所以能量本身很少是瓶颈，难的是造出足够协同的修复机制。** 这是由定理得到的推断，未经实验检验。

## 8. 与已有工作的关系

| 已有工作 | 与本文的关系 |
|---|---|
| Horowitz、Zhou、England 2017 [1]；Horowitz、England 2017 [2] | 给出维持**指定**分布的最低代价，即证明的 (i)。本文对所有能存一个比特的分布求最小值 |
| Tanabe 2026 [3] | 最接近的工作。给出独立对称噪声下大量比特的最优代价，低密度时每比特 $4\ln2\,\lambda=1.39\,g$。比特很多时它更强；只存一个比特时本文的 $4g$ 更强，且适用于一般可逆被动过程 |
| Beigi、Datta、Rouzé [10]；arXiv:2610.06764 [11] | 给出证明量子情形所用的不等式及其适用条件。本文把它用于记忆的能耗 |
| Danageozian 等 2022 [12]；*Entropy* 28, 546 [13] | 讨论量子纠错每个周期的热力学代价和效率权衡，没有见到与遗忘速率成正比、对所有纠错码成立的下限 |
| arXiv:2608.23764 [14] | 用对数 Sobolev 不等式和熵产生约束**计算**的准确度，工具与定理 5(b) 相近，问题不同 |
| Chiuchiú 等 2018 [4] | 认为刷新足够频繁时代价可任意小。其估算用单个势阱内的谐振近似，不计阱间弛豫；按本文，$g$ 应取阱间速率，能垒高时它本来就极小。两者不矛盾 |
| Mislan 2026 [5] | 给出在指定对比度 $r$ 下维持组成型记忆的代价 $2\ell nr\,\mathrm{artanh}\,r$，$r\to0$ 时下限趋于零。本文不指定对比度，而是要求两个状态可区分，所以下限不为零。另给出生长分裂中的记忆每次分裂代价至多 $C\ln T$ 的构造（上界），与定理 2 的对数下界设定不同 |
| Santolin 等 2025 [6]；Falasco、Esposito 2025 [7] | 用熵产生约束亚稳态逃逸率 |
| Owen 等 2023 [8]；Liang 等 [9] | 用驱动力约束开关灵敏度和对称破缺，不涉及记忆寿命 |

在 2027-01-02 的检索中，没有见到定理 1、2、4、5(a) 和 6(b) 的这种形式。这不等于没有人做过。另有一篇关于无测量比特翻转码熵产生下限的博士论文（HAL tel-05663148），题目接近，本次未能取得全文。证明用的工具都是标准的，新的是组合和结论。文献 [1, 2, 6–14] 只读了摘要或检索摘录；[3, 4, 5] 读了正文的相关部分。

## 9. 它离诺奖级别有多远

**仍然很远，现在不能这样称呼它。** 比起第一版，它更普遍，也更可信：不再要求稳态，覆盖了量子记忆，核心证明经过机器检查。但诺奖级成果需要改变一个领域，并经过多年独立检验，这不是继续推导能补上的。还缺：

1. **独立审查**：Lean 保证核心推导没有错，不保证假设合适、结果新颖或重要。这需要随机热力学和量子信息方向的专家判断。
2. **实验**：可用光镊或反馈阱中的胶体粒子，测量在谐振势中保持“左或右”的最低耗散，稳态预测是每个弛豫时间 $4k_BT$。须计入反馈控制器的代价，并让修复通道独立于热噪声通道。
3. **重要性**：实际器件的耗散远高于此下限。例如假设 $K=1000$、$\gamma=10^4$/秒、$T=10$ mK，定理 6(b) 只要求约 $2\times10^{-18}$ W。它是原理上的界限，目前没有证据表明它限制了任何真实装置。

**什么结果会推翻它**：找到一个满足 A1 的系统，在保持读数准确的同时，平均耗散低于定理 4 的下限。

**开放问题**：量子情形 (b) 的最佳系数；有分工结构的寿命上限（第 4 节的反例说明它更高）；噪声与修复通道不能分开时的形式。

## 复现

```
pip install numpy scipy matplotlib
python verify.py    # 约 30 秒，写出 results.json
python verify_general.py   # 约 10 秒，第 5 节的检查，写出 results_general.json
python figure.py    # 写出 figure.png
```

Lean 证明在 Lean 4.27.0 和 Mathlib v4.27.0 下检查，在 Mathlib 目录中运行 `lake env lean <路径>/lean/MemoryCost.lean`，约 10 秒。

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
10. S. Beigi, N. Datta, C. Rouzé, *Quantum reverse hypercontractivity: its tensorization and application to strong converses*, arXiv:1804.10100，定理 14. https://arxiv.org/abs/1804.10100
11. *Hypercontractivity and entropy decay for infinite-dimensional quantum Gibbs samplers*, arXiv:2610.06764 (2026). https://arxiv.org/abs/2610.06764
12. A. Danageozian 等, *Thermodynamic Constraints on Quantum Information Gain and Error Correction: A Triple Trade-Off*, PRX Quantum 3, 020318 (2022). https://link.aps.org/doi/10.1103/PRXQuantum.3.020318
13. *Thermodynamic Limits of Fault-Tolerant Quantum Computing Beyond the Weak-Coupling, Quasistatic Regime*, Entropy 28, 546 (2026). https://www.mdpi.com/1099-4300/28/5/546
14. *Entropy Production Bounds the Accuracy of Computation in Markov Networks*, arXiv:2608.23764 (2026). https://arxiv.org/abs/2608.23764
