# 记住一个比特要付多少功率：驱动记忆的能耗下限

**2027-01-02，第五版 · 理论与数值研究 · 未经真实同行评审**

第五版按三轮新的 AI 模拟评审修改，并新增第 7 节：要记住一个比特，装置的每个部分各要付多少。模拟评审由同一类模型扮演，不能代替专家评审。逐条意见与处理见 `review.md`。

## 摘要

Landauer 原理给出了**擦除**一个比特的最低代价 $k_BT\ln2$。本文问的是**记住**它要付多少：一个本来会遗忘的装置，要长期保住一个比特，最少要耗散多少？

把装置分成若干部分，每次热跃迁只改变其中一个。冻结其余部分时，第 $i$ 部分以不低于 $g_i$ 的速率弛豫。设从整个装置读出比特的最小错误率是 $\varepsilon$，拿掉第 $i$ 部分后是 $\varepsilon_i$。装置的运行规则不因所存的比特而异，也就是说，凡是知道比特的东西都算在装置之内。若在远长于 $1/g_i$ 的时间里 $\varepsilon_i-\varepsilon$ 的平均值不趋于零，也就是比特一直保得住、第 $i$ 部分一直重要，则长期平均的耗散功率满足

$$\boxed{P\;\ge\;4k_BT\sum_ig_i\,(\varepsilon_i-\varepsilon)}$$

即**一个会遗忘的部分对读出有多重要，就要按比例为它付多少功率。** 反过来，功率为 $P$ 的记忆，拿掉任何一个部分，错误率至多增加 $P/(4k_BTg_i)$。各部分的能量面可以任意依赖其余部分和时间，修复可以与噪声共用同一热源。修复使用另外的通道时，系数 4 不能改进；共用热源时能否接近，尚不清楚。

两个特例：

- **整个载体算作一个部分，控制器不知道比特**：$P\ge2k_BT\,g(1-2\varepsilon)$。数值上，一个非对称双阱加上不知道比特的快速修复，耗散为 $2.002\,k_BTg$，下限为 $2\,k_BTg$。
- **单元之间相互作用很弱**：每个单元受其余单元的总影响不超过 $c<1$，并以速率 $r$ 被同一平衡分布的热噪声刷新，控制器不知道比特，则不论用多少单元、怎样编码，$P\ge2k_BT\,r(1-c)(1-2\varepsilon)$。在这个范围内，增加单元不能把代价降到零。

修复本身若知道所存的比特，而比特只从受噪声的部分读出，相应的下限是 $2k_BT\,g\left(1-2\sqrt{\varepsilon(1-\varepsilon)}\right)$，对每个 $\varepsilon$ 都能任意接近。

这些不等式在有限状态下的核心已由 Lean 4 检查（前提见第 3 节和第 7 节）。另有两个推论：

- **稳态、按区域划分的比特**：若比特由 $S$ 所在的区域定义，两个状态中至少一个的功率满足 $P\ge4k_BT(g-\kappa_0-\kappa_1)$，$\kappa_x$ 是被动噪声越过边界的速率。
- **量子记忆**：每个物理比特以速率 $\gamma$ 独立地被重置噪声作用时，保存 $K$ 个逻辑量子比特的熵产生率至少约为 $2\ln2\cdot\gamma k_BK$，与纠错码和物理比特数无关。控制器可以只记录错误，但不能自己掌握逻辑信息。

![图 1](figure.png)

*图 1。左：可读比特的最低耗散。黑线是定理 1，橙点是双阱记忆的计算值，蓝线是单个两态单元。右：稳态下按左右划分、最省功率的比特的概率分布（谐振势）。数据由 `verify_general.py` 计算，无拟合参数。*

## 1. 问题与假设

记忆分两种。一种靠能垒，例如 DNA 和闪存，被动弛豫本来就慢，保存时不必供能。另一种的载体本身不断丢失状态，必须持续修复。本文研究第二种。

$S$ 是受噪声影响、承载比特的系统，状态有限。$A$ 是其余一切：酶、控制器、日志。

- **A1 被动噪声固定**：速率 $k_{ij}$ 对平衡分布 $\nu$ 满足细致平衡，$\nu_ik_{ij}=\nu_jk_{ji}$，谱隙为 $g$。修复不改变这些速率，它们也不依赖 $A$。**被动跃迁只改变 $S$，不同时改变 $A$。**
- **A2 修复是另外的通道**：任意多个，任意机制，可随时间变化，可依赖所存的比特。每个通道的熵产生率分别计算，且非负。
- **A3 同一温度**：噪声与修复的热库温度都是 $T$。只有用到“功率”时才需要它；下面的证明约束的是熵产生。

**A1 排除了什么。** 它排除靠改变能级或能垒来保存。例如控制器知道比特是什么，并给两态系统加一个固定偏压，就能以零耗散永久保持低错误率。被结合蛋白保护的标记、门控能垒、动力学解耦，都不满足 A1；第 6 节去掉这一限制。若 $\nu$ 和 $g$ 随时间变化，但与所存的比特无关，证明照样成立，只需把 $gT_f$ 换成 $\int g(t)\,dt$。

**最后一句为什么需要。** 设 $S$ 和 $A$ 都是两态，噪声每次把两者一起翻转。$S$ 单独看以速率 $g$ 遗忘，$A$ 也不知道比特，但比特可以存在两者的异或里，永久保持而不耗散。这相当于有人在错误发生的同时免费记下它。因此下面凡是让 $A$ 帮忙读出的结论都需要这条假设。只从 $S$ 读出的定理 1(i) 不需要，因为忽略 $A$ 的变化只会减少熵产生。

**$S$ 怎样选。** 应取能读出比特的最小系统。把无关的慢变量放进 $S$ 会降低 $g$，使下限变弱。

**记号。** $\mu_x$ 是存着 $x$ 时 $S$ 的分布，$f_x=\mu_x/\nu$，$\mathcal E(h)=\frac12\sum_{ij}\nu_ik_{ij}(h_i-h_j)^2$。谱隙的定义是：只要 $\sum_i\nu_ih_i=0$，就有 $g\sum_i\nu_ih_i^2\le\mathcal E(h)$。$\sigma_x$ 是被动通道的熵产生率，以 $k_B$ 计。

## 2. 两个引理

**引理 1。** 对 $S$ 与 $A$ 的任意联合分布 $p$，被动通道的熵产生率 $\sigma\ge4\sum_a\mathcal E\!\left(\sqrt{p(\cdot,a)/\nu}\right)\ge4\,\mathcal E\!\left(\sqrt{\mu/\nu}\right)$。

**证明。** 被动跃迁不改变 $a$，故 $\sigma=\frac12\sum_{ij,a}\nu_ik_{ij}(x-y)\ln(x/y)$，其中 $x=p(i,a)/\nu_i$，$y=p(j,a)/\nu_j$。用 $(x-y)\ln(x/y)\ge4(\sqrt x-\sqrt y)^2$ 得第一式。第二式来自 Cauchy–Schwarz 不等式：$\sum_a(\sqrt{x_a}-\sqrt{y_a})^2\ge(\sqrt{\sum x_a}-\sqrt{\sum y_a})^2$。∎

**引理 2。** 对 $S$ 上任意两个非负函数 $u,v$，记总量 $|u|,|v|$ 中较小者为 $m$，$e=\sum_i\min(u_i,v_i)$。则

$$\mathcal E\!\left(\sqrt{u/\nu}\right)+\mathcal E\!\left(\sqrt{v/\nu}\right)\ge g\left[m-\sqrt{e(2m-e)}\right].$$

**证明。** 不妨设 $|u|=m$，$|v|=m+d$，$d\ge0$。取 $h=\alpha\sqrt{u/\nu}-\beta\sqrt{v/\nu}$，$\alpha=\sum\sqrt{\nu v}$，$\beta=\sum\sqrt{\nu u}$，则 $\sum\nu h=0$，$\mathcal E(h)\le(\alpha^2+\beta^2)$ 乘以左边。记 $c=\sum\sqrt{uv}$，则 $\sum\nu h^2=\alpha^2m+\beta^2(m+d)-2\alpha\beta c$。

因为 $uv=\min(u,v)\max(u,v)$，由 Cauchy–Schwarz 不等式，$c^2\le e(2m+d-e)$。令 $r=\sqrt{e(2m-e)}$，则 $c^2\le r^2+ed\le r(r+d)$，最后一步用到 $e\le r$。于是 $2\alpha\beta c\le\alpha^2r+\beta^2(r+d)$，$\sum\nu h^2\ge(\alpha^2+\beta^2)(m-r)$。代入谱隙的定义即得。∎

$m$ 与 $e$ 有直接的含义：$m/2$ 是不看 $S$ 时的猜错概率，$e/2$ 是看了 $S$ 之后的猜错概率。只要看 $S$ 有帮助，即 $e<m$，右边就是正的。

## 3. 定理 1：记住一个比特的最低耗散

**定理 1。** 在 A1、A2 下：

(i) 若在 $[0,T_f]$ 的每一时刻，都能从 $S$ 以平均错误率不超过 $\varepsilon\le\frac12$ 读出比特，则两种情形的平均总熵产生不低于 $2g\,T_f\left(1-2\sqrt{\varepsilon(1-\varepsilon)}\right)$。

(ii) 若只能从 $S$ 与 $A$ 合起来读出，最小错误率为 $\varepsilon$，而单看 $A$ 的当前状态时最小错误率为 $\varepsilon_A$，则下限为 $4g\,T_f\left[\varepsilon_A-\sqrt{\varepsilon(2\varepsilon_A-\varepsilon)}\right]$。$A$ 一无所知时 $\varepsilon_A=\frac12$，与 (i) 相同。

**证明。** 各通道熵产生率非负，故总量不低于被动通道的部分。(i) 取 $u=\mu_0$，$v=\mu_1$，则 $m=1$，$e$ 是最小错误率的两倍，$e\le2\varepsilon$，而引理 2 的右边随 $e$ 递减。由引理 1，每一时刻 $\sigma_0+\sigma_1\ge4g(1-2\sqrt{\varepsilon(1-\varepsilon)})$。(ii) 对每个 $a$ 用引理 2，再求和。$\sum_am_a=2\varepsilon_A$，$\sum_ae_a=2\varepsilon$；由 Cauchy–Schwarz 不等式，$\sum_a\sqrt{e_a(2m_a-e_a)}\le\sqrt{2\varepsilon(4\varepsilon_A-2\varepsilon)}$。代入并对时间积分即得；$\varepsilon,\varepsilon_A$ 随时间变化时把右边写成积分。∎

(ii) 的意义是：错误发生之后再测量并记进日志，不去纠正，并不能逃掉代价。只有当 $A$ 自己猜得和 $S$、$A$ 合起来一样准时，即 $\varepsilon_A=\varepsilon$，下限才消失。第四版的形式 $2\varepsilon_A-2\sqrt{\varepsilon(1-\varepsilon)}$ 较弱，在 $\varepsilon_A$ 还远大于 $\varepsilon$ 时就已变成负数。

**对每个 $\varepsilon$ 都不能改进。** 取一维对称双阱中的扩散，$\phi_1$ 是归一化的最慢弛豫模式，令

$$\sqrt{\mu_x/\nu}=\sqrt{\tfrac{1+c}2}\pm\sqrt{\tfrac{1-c}2}\,\phi_1,\qquad c=2\sqrt{\varepsilon(1-\varepsilon)} .$$

连续极限下引理 1 取等号，每个状态的被动耗散恰为 $4\cdot\frac{1-c}2g=2g(1-c)$。能垒升高时，$\phi_1$ 在两阱内趋于 $\pm1$，按左右读数的错误率趋于 $\varepsilon$。维持这一分布的驱动通道若快 $M$ 倍，自身耗散只有被动部分的 $1/M$。数值上，能垒为 $8k_BT$ 时，$\varepsilon$ 从 0.001 到 0.3，耗散与下限之比为 1.0009 到 1.0001。下限是可以任意接近的下确界，有限速度的驱动达不到它。

这里的修复依赖所存的比特，所以它描述的是比特从 $S$ 读出、另有机制事先知道比特的情形。若装置里没有任何东西事先知道比特，长期平均的下限更高，见第 7 节定理 6。

**耗散与供能。** 外界供给的自由能等于耗散减去 $S$ 与全部辅助系统自由能的减少量。因此事先储备的新鲜资源也要计入。

**Lean 检查了什么。** `lean/MemoryCost.lean` 从速率和 Schnakenberg 熵产生率的定义出发，证明了 (i)、第四版形式的 (ii)、第 7 节定理 5 的瞬时不等式（以一个部分为特例，包含现在的 (ii) 和定理 3），以及定理 6 对单个部分的瞬时核心，即式 (*)。没有使用 `sorry` 或额外公理。前提是：状态有限；平衡或稳态分布以及联合分布处处为正；$g\ge0$ 满足 Poincaré 不等式；总熵产生率不低于各部分单独跃迁的贡献，(i) 中还要求它在时间上可积。最后这条“不低于”是物理假设，它包含了“每次跃迁只改变一个部分，或至少这些跃迁可以单独计算”，不是 Lean 推出的。两种情形的分布可以任意，所以检查的是不等式，不是某个动力学模型。有零概率时，若出现单向流，熵产生率为无穷大，结论自动成立；其余情形由正分布逼近得到。这一步、可达性、定理 2、定理 4、推论 7，以及定理 6 中“冲淡的总量不超过 1”和对时间、对各部分求和的步骤，都没有用 Lean 检查。

## 4. 推论：稳态、按区域划分的比特

设系统处于稳态，比特的值由 $S$ 的划分 $S=S_0\cup S_1$ 定义，$\mu_x$ 是处于 $S_x$ 时的条件分布。$\kappa_x=\sum_{i\in S_x,j\notin S_x}\mu_x(i)k_{ij}$ 是被动噪声越过边界的速率，包括越界后立刻被修复拉回的情形，所以它可以大于真正丢失比特的速率。$P_x$ 是存着 $x$ 时 $S_x$ 内部的耗散率。

**定理 2。** 存在权重 $w_0+w_1=1$，$w_x\ge0$，使 $w_0P_0+w_1P_1\ge4k_BT(g-\kappa_0-\kappa_1)$。因此 $\max(P_0,P_1)$ 也不低于右边。

**证明。** 记 $E_x$ 为只对 $S_x$ 内部的边求和的 $\mathcal E(\sqrt{f_x})$，由引理 1 的同样论证，$P_x\ge4k_BTE_x$。取 $h=\alpha\sqrt{f_0}-\beta\sqrt{f_1}$，$\alpha^2+\beta^2=1$，$\alpha,\beta\ge0$，$\sum\nu h=0$。两个函数支撑不相交，故 $\sum\nu h^2=1$，

$$g\le\alpha^2E_0+\beta^2E_1+\sum_{\text{跨界}}\nu_ik_{ij}\left(\alpha\sqrt{f_0(i)}+\beta\sqrt{f_1(j)}\right)^2 .$$

由 Minkowski 与 Cauchy–Schwarz 不等式，跨界项不超过 $(\alpha\sqrt{\kappa_0}+\beta\sqrt{\kappa_1})^2\le\kappa_0+\kappa_1$。取 $w_0=\alpha^2$ 即得。∎

常数 4 是下确界：对一维扩散取 $\mu_\pm\propto\phi_1^2\nu$，分别限制在 $\phi_1$ 的两个节点区域，总代价为 $4k_BTg(1+D/M)$，$D$ 和 $M$ 是被动与驱动通道的迁移系数（图 1 右）。

**4 和 2 的区别。** 4 针对两个状态中较贵的一个，且要求 $\kappa$ 很小。若允许频繁越界并立刻拉回，$\kappa$ 很大，定理 2 不再给出信息，只有定理 1 的平均值 $2g$ 适用。第 3 节的双阱就是例子。一般情形应引用定理 1。

## 5. 推论：很多条信息

设有 $M$ 条等概率的信息，对应 $S$ 上的分布 $\mu_x$，被动弛豫谱为 $0=\lambda_0<\lambda_1\le\lambda_2\le\dots$，$\Gamma_{xy}=\sum_i\sqrt{\mu_x(i)\mu_y(i)}$。

**(a)** 平均熵产生率不低于 $\frac4M\min_G\mathrm{Tr}(\Lambda G)$，$G$ 取遍 $0\le G\le\|\Gamma\|$、$\mathrm{Tr}\,G=M$ 的矩阵，$\Lambda=\mathrm{diag}(\lambda_j)$。各分布接近互不重叠时，它趋于最低 $M$ 个弛豫速率平均值的 4 倍。这是总量，不是每比特的量。证明：$G=\sum_x|\sqrt{f_x}\rangle\langle\sqrt{f_x}|$ 满足这两个条件，再用引理 1。∎

**(b)** 若被动通道满足修正对数 Sobolev 不等式 $\sigma\ge\alpha D(\mu\|\nu)$，则平均熵产生率不低于 $\alpha\,[I(X;SA)-I(X;A)]$。证明：对每个 $a$ 使用该不等式，得 $\sigma\ge\alpha I(S;XA)\ge\alpha I(S;X|A)$。∎ 前一个不等式是已知的 [15, 16]，(b) 只是它的直接推论。

比特少时 (a) 更强，比特多时通常 (b) 更强。对独立对称噪声（每位翻转率 $\lambda$），$\alpha=4\lambda$，(b) 给出每比特 $4\ln2\,\lambda$，即 Tanabe [3] 在低密度极限的最优值。对一般噪声，$\alpha$ 可以远小于 $g$，甚至随系统增大趋于零，这时 (b) 没有内容。

## 6. 修复与噪声共用热源

前面假设修复是另加的通道。真实的修复常常不是这样：控制器改变 $S$ 的能级、能垒或受力，修复与遗忘是同一批热跃迁。这一节去掉 A1。

**设定。** 控制器处于状态 $a$ 时，$S$ 的跃迁速率为 $k^a_{ij}(t)$，可以任意依赖 $a$ 和 $t$。它不直接依赖所存的比特：凡是知道比特、又能影响速率的东西，都算进 $A$。记 $g(t)$ 为**把控制器冻结在任一状态时，$S$ 弛豫速率的下界**。

**定理 3。** 设 $\varepsilon(t)$ 是从 $S$ 与 $A$ 合起来读出比特的最小错误率，$\varepsilon_A(t)$ 是只看 $A$ 的当前状态时的最小错误率。不论 $k^a$ 是否满足细致平衡，平均总熵产生不低于

$$\boxed{4\int_0^{T_f}g(t)\left[\varepsilon_A-\sqrt{\varepsilon(2\varepsilon_A-\varepsilon)}\right]dt}$$

这里的 $g$ 始终指对称化生成元的谱隙。满足细致平衡时它就是弛豫速率；不满足时它是真实弛豫速率的下界。

**证明。** 总熵产生率不低于 $a$ 不变的那些跃迁的部分，后者等于对 $a$ 求和的各项，每一项是速率为 $k^a$ 的通道在分布 $p_x(\cdot,a)$ 上的熵产生率。只需证明引理 1 对没有细致平衡的速率仍成立，其余与定理 1(ii) 相同。设 $\pi$ 是 $k^a$ 的稳态分布，$f=p/\pi$，$B_{ij}=\pi_ik_{ij}$。对每条边用 $(x-y)\ln(x/y)\ge4(\sqrt x-\sqrt y)^2$，$\sigma\ge2\sum_{ij}\left[f_iB_{ij}+f_jB_{ji}-2\sqrt{f_if_j}\sqrt{B_{ij}B_{ji}}\right]$。由 $\sqrt{B_{ij}B_{ji}}\le\frac12(B_{ij}+B_{ji})$ 和稳态性 $\sum_jB_{ij}=\sum_jB_{ji}$，右边不低于 $4\cdot\frac12\sum_{ij}B_{ij}(\sqrt{f_i}-\sqrt{f_j})^2=4\mathcal E(\sqrt f)$。∎

第四版对没有细致平衡的情形只得到一半的系数，是多余的损失。

**它约束什么，不约束什么。**

- **事先知道比特的控制器**：加一个固定偏压，$\varepsilon_A=0$，零耗散，与定理一致。这就是第 1 节的反例。
- **测量后反馈**：控制器记着测量结果时，$\varepsilon_A$ 往往已接近 $\varepsilon$，下限很小。此时控制器自己也是记忆的一部分，它若也会遗忘，就应一并计算，见第 7 节。
- **自行运转的装置**：若把整个装置都放进 $S$，速率又不随时间变化，则比特只能保存到约 $\frac1g\ln(1/\pi_{\min})$，总下限因此有界，不随时间增长。任何能长久工作的自主装置，整体的 $g$ 必然极小，哪怕它的“慢”是靠耗散维持的。这时应把它分成较小的部分，用第 7 节。

**这种控制器确实存在。** 取 $N$ 个两态单元，控制器不断把它们随机重新分成四个一组，组内耦合为 $J$，重新分组远快于翻转。控制器从不知道比特。冻结分组时，遗忘速率与 $N$ 无关；不断重组时，多数方向却能保持很久：

| $J$ | $N$ | 冻结时的遗忘速率 | 多数方向的丢失速率 | 单元翻转的耗散 | 定理 3 的下限 |
|---|---|---|---|---|---|
| 0.6 | 64 | 0.0427 | $4.6\times10^{-3}$ | 11.5 | 0.085 |
| 0.8 | 16 | 0.0108 | $3.1\times10^{-3}$ | 0.58 | 0.022 |
| 0.8 | 64 | 0.0108 | $2.2\times10^{-5}$ | 1.96 | 0.022 |
| 1.0 | 64 | 0.0026 | $9.8\times10^{-8}$ | 0.39 | 0.005 |

时间以单元刷新时间计，耗散以 $k_B$ 计，不含控制器自己的代价；下限取 $\varepsilon\to0$。这几行比下限贵 27 到 135 倍。共用热源时能否更接近下限，尚不清楚。

**不可能有更强的结论。** 如果修复机制完全在 $S$ 内部，又与噪声共用热跃迁，就不存在只用“没有相互作用时的”遗忘速率表示的下限。例如 $N$ 个单元全部互相吸引，强度超过临界值时，寿命随 $N$ 指数增长，总耗散却不超过 $\ln2$ 量级（图 2）。

**间歇刷新。** 实际装置常常间歇地修复，例如动态内存的刷新和量子纠错的周期。设在总长为 $T_{\mathrm{idle}}$ 的空闲时间里，$S$ 只受固定的被动噪声，比特始终能从 $S$ 读出。则**无论刷新时怎样操作**（改变势能、共用热源、事先知道比特），平均总熵产生都不低于 $2g\,T_{\mathrm{idle}}\left(1-2\sqrt{\varepsilon(1-\varepsilon)}\right)$。理由很简单：空闲时间适用定理 1(i)，其余时间熵产生非负。刷新越短，$T_{\mathrm{idle}}$ 越接近总时间。

**与兰道尔原理的关系。** 兰道尔原理可以用在两个层次上，结论不同。记一段空闲时间开始和结束时的读数错误率为 $\varepsilon_0,\varepsilon_1$，$h(x)=-x\ln x-(1-x)\ln(1-x)$，并令

- $L$：$S$ 在空闲时损失的自由能，由 $S$ 与 $A$ 的**完整**联合分布算出，除以 $k_BT$；
- $H=h(\varepsilon_1)-h(\varepsilon_0)$：只看**读数**的熵变；
- $B=2g\int\left(1-2\sqrt{\varepsilon(1-\varepsilon)}\right)dt$：本节的下限，只用 $g$ 和读数错误率。

**间歇刷新时，完整记账不弱于本文。** 空闲时只有满足细致平衡的被动跃迁，$A$ 不变，所以 $L$ 恰等于被动通道的总熵产生。定理 1 约束的正是这个量，故 $L\ge B$。定理 6 也约束它，但要对许多周期求和，并计入误差项。**因此，在间歇刷新的装置上，只要测出完整状态的分布，兰道尔原理给出的预测就不弱于本文，实验无法把两者分开。** 连续修复时，状态分布可以不变，只看状态变化会得到零；这时须知道各通道的速率或流量，才能算出同一个熵产生。算出之后，结论相同：本文的下限由各通道的第二定律推出，不是独立于它的新规律。

定理 1 的可达性说明，$gT\to0$ 且空闲时间远短于越过能垒的时间时，只知道 $g$ 和 $\varepsilon$ 就得不到更强的下限。空闲时间有限时，最优下限尚不清楚。本文的作用是省去对内部状态的测量。

**只看读数的记账不可靠。** 下面是 `distinguish.py` 的计算值，以 $k_BT$ 计：

| 装置 | $H$ | $B$ | $L$ |
|---|---|---|---|
| 1 个两态单元，$gT=0.1$，$\varepsilon_1=0.05$ | 0.180 | 0.138 | 0.180 |
| 3 个独立单元，各自刷新，多数表决，条件相同 | 0.077 | 0.124 | 0.234 |
| 3 个单元，最省的联合刷新，条件相同 | 0.145 | 0.133 | 0.194 |
| 101 个独立单元，各自刷新，条件相同 | 0.049 | 0.120 | 0.297 |
| 一个 $4k_BT$ 双阱，空闲 0.22 ms，最省的刷新，$\varepsilon_1=0.01$ | 0.0053 | 0.0039 | 0.0039 |

各自刷新的冗余装置中，$H$ 明显偏低；联合刷新时则不一定。最后一行中 $H$ **高于**实际损失，因为刷新可以在粒子越过能垒之前把它推回去。所以 $H$ 连合法的下限都不是。

**差别最大的是不知道比特的刷新。** 设 $N$ 个两态单元，空闲时互不影响，刷新时按时钟接通再断开互相吸引的作用，规则与比特无关。读数的错误率只能增加，所以不论运行多久，$H$ 的总和不超过 $\ln2\approx0.69$，而 $B$ 随时间不断累加。$N=7$、每次空闲 $gT=0.02$、运行 50 个周期的计算值是：读数错误率升到 0.050，$H=0.20$，$B=1.4$，$L=11$，实际做功 20。

**对实验的含义。** 这种装置可以清楚地显示：记忆几乎没有变坏，代价却不断增加，远超“只为丢失的信息付费”的预测。但它检验不了本文下限的数值，因为功是下限的约 14 倍，而完整记账已经解释了其中的大部分。要直接测到低于 $H$ 的功，试过的装置中差别只有每周期千分之几 $k_BT$，小于文献中反馈光镊约 $0.03k_BT$ 的外推误差。其他平台（如量子点）能否做到，没有查证。

**与 Chiuchiú 等 [4] 的关系。** 他们研究的刷新只收窄每个峰，不纠正已经发生的错误。把每个阱看作简谐，一次刷新的最小放热是 $k_BT\ln(\sigma_f/\sigma_i)$。他们由此认为，在固定时间和错误率下，只要刷新间隔趋于零、峰宽 $\sigma_i$ 趋于平衡宽度 $\sigma_w$，代价原则上可任意小。他们也指出，这时记忆一直在刷新，无法使用，而且刷新本身需要时间，实际代价不为零。

如果刷新比间隔短得多，这个极限与上一段不相容。下表按他们的势能和温度（$T=1/8$）计算，刷新间隔为 $0.1/U''$，即他们的 $0.2\,\tau_w$，每次刷新后回到单个高斯峰。以每个遗忘时间 $1/g$ 的 $k_BT$ 计：

| $\sigma_i/\sigma_w$ | 他们的公式：压缩一步的最小放热 | 空闲时损失的自由能，即每周期净功的下限 | 本文下限 |
|---|---|---|---|
| 0.9 | 2913 | 1242 | 2.0 |
| 0.99 | 257 | 1126 | 2.0 |
| 0.9999 | 2.5 | 1171 | 2.0 |
| 0.99999 | 0.25 | 1172 | 2.0 |

两列不是同一个量，不必相等。但 $\sigma_i\to\sigma_w$ 时公式趋于零，自由能损失却不趋于零。**这约 1170 几乎全部来自把非简谐的势阱强行做成高斯形状**，换成势阱自身的平衡形状就降到 17。任何形状都省不掉的是最后一列，它来自越过能垒的泄漏。简谐近似把两者都略去了：它们在一个周期里很小，在远长于 $1/g$ 的时间里不可忽略。

所以需要加的是一个限制：空闲时间占主要部分时，代价不能任意小。若记忆几乎一直处于刷新中，$T_{\mathrm{idle}}/T_f\to0$，本文的下限没有内容，他们的结论不受影响；这时是刷新用的势阱本身抑制了遗忘。他们图 5 所画的参数范围和单次刷新实验也不受影响。第四版把差额归因于“清除能垒附近的尾部”，是错的。

## 7. 每个部分要付多少

前面把世界分成受噪声的 $S$ 和其余的 $A$。但控制器、日志、备份本身也会遗忘。这一节平等对待所有部分。

**设定。** 装置由若干部分组成，此外可以有无噪声的部分。每次热跃迁只改变一个部分。第 $i$ 部分的跃迁速率可以任意依赖其余部分和时间；把其余部分冻结在任何状态时，它的谱隙不低于 $g_i$，没有细致平衡时指对称化生成元的谱隙。若同一部分上有几个通道，可以只取其中一个来定义 $g_i$，例如被动噪声；其余通道的熵产生非负，丢掉后下限仍成立，条件是熵产生按通道分别计算。如何划分由我们选择：一个部分可以是一个单元，也可以是一大块。$\varepsilon$ 是从整个装置读出比特的最小错误率，$\varepsilon_i$ 是拿掉第 $i$ 部分后的最小错误率。

**定理 5（每一时刻）。**

$$\frac{\sigma_0+\sigma_1}2\;\ge\;4\sum_ig_i\left[\varepsilon_i-\sqrt{\varepsilon(2\varepsilon_i-\varepsilon)}\right]\;\ge\;4\sum_ig_i(\varepsilon_i-\varepsilon)^2 .$$

**证明。** 不同部分的跃迁是不同的边，熵产生率相加。对第 $i$ 部分，把其余一切当作 $A$，用定理 3 的瞬时形式。第二个不等号：令 $a=\varepsilon_i$，$b=\varepsilon$，则 $a-\sqrt{b(2a-b)}=\frac{(a-b)^2}{a+\sqrt{b(2a-b)}}\ge\frac{(a-b)^2}{2a}\ge(a-b)^2$，用到 $b(2a-b)\le a^2$ 和 $a\le\frac12$。∎

定理 5 对任何两个分布都成立，不管它们怎样产生。若要长期保存，还能得到更强的结果。

**定理 6（长期平均）。** 再设：装置的全部跃迁速率不因所存的比特而异，两种情形只有初始状态不同；定义 $g_i$ 的那个通道在其余部分冻结时满足细致平衡。则平均总熵产生 $\Sigma$ 对任意 $\eta,\theta>0$ 满足

$$(1+\theta)\,\Sigma\;\ge\;4\sum_i\int_0^{T_f}g_i\,(\varepsilon_i-\varepsilon-\eta)\,dt-\frac{2(1+1/\theta)}{\eta^2}.$$

$g_i$ 为常数时，由此得到

$$\frac{\Sigma}{T_f}\;\ge\;4\sum_ig_i\,\overline{(\varepsilon_i-\varepsilon)}-o(1)\cdot\sum_ig_i ,\qquad T_f\to\infty,$$

横线表示时间平均。**只有当这个平均值不趋于零时，误差项才可以忽略**，粗略地说要求 $GT_f\gg\delta^{-3}$，$G=\sum_ig_i$，$\delta$ 是 $\varepsilon_i-\varepsilon$ 按 $g_i$ 加权的时间平均。一个不加修复的单元说明这一条件不能省：它从确定状态开始，总耗散只有 $\ln2\approx0.69$，而 $4g\int(\varepsilon_i-\varepsilon)dt=2$。

第一个假设不是限制，而是记账规则：凡是知道比特、又能影响速率的东西，都算作装置的一部分。

**证明。** 记 $\bar p=\frac12(p_0+p_1)$，$\varphi=(p_0-p_1)/(p_0+p_1)$，后者表示每个状态偏向哪个比特值。

*第一步：比特只能被冲淡有限次。* $p_0$ 和 $p_1$ 服从同一个主方程，直接求导得

$$\frac d{dt}\sum\bar p\,\varphi^2=-\sum_{\omega\to\omega'}\bar p(\omega)\,k_{\omega\omega'}\left[\varphi(\omega')-\varphi(\omega)\right]^2 .$$

被求导的量在 0 与 1 之间，所以右边各项的时间积分合计不超过 1。记第 $i$ 部分的跃迁所占的份额为 $w_i$，则 $\sum_i\int w_i\,dt\le1$。

*第二步：切成两半。* 只看第 $i$ 部分，冻结其余为 $a$。令 $f=\sqrt{\bar p/\nu^a}$，$\psi_\pm=\min\{1,\max(0,\pm\varphi/\eta)\}$。$f\psi_+$ 与 $f\psi_-$ 互不重叠，引理 2 中 $e=0$，故

$$\mathcal E(f\psi_+)+\mathcal E(f\psi_-)\ge g_i\min\left(\sum_s\bar p\,\psi_+^2,\ \sum_s\bar p\,\psi_-^2\right).$$

另一方面，由 $(x+y)^2\le(1+\theta)x^2+(1+1/\theta)y^2$、$\psi_++\psi_-\le1$，以及 $\psi_\pm$ 随 $\varphi$ 的变化率不超过 $1/\eta$，对 $a$ 求和后，左边不超过 $(1+\theta)\sum_a\mathcal E(f)+\frac{1+1/\theta}{2\eta^2}w_i$。

*第三步：换成猜错率。* 由定义，$\varepsilon_i-\varepsilon=\sum_a\min\left(\sum_s\bar p\,\varphi_+,\ \sum_s\bar p\,\varphi_-\right)$，$\varphi_\pm$ 是 $\varphi$ 的正部和负部。又 $\psi_\pm^2\ge\varphi_\pm-\eta$。由引理 1 和 Cauchy–Schwarz 不等式，$4\sum_a\mathcal E(f)$ 不超过第 $i$ 部分的平均熵产生率 $\bar\sigma_i$。合起来，每一时刻

$$g_i(\varepsilon_i-\varepsilon-\eta)\;\le\;\frac{1+\theta}4\,\bar\sigma_i+\frac{1+1/\theta}{2\eta^2}\,w_i.\qquad(*)$$

对 $i$ 求和，对时间积分，用第一步即得。取 $\eta=\theta=(GT_f)^{-1/8}$，误差项除以 $GT_f$ 后趋于零。∎

**系数 4 不能改进。** 这里指修复使用另外的通道，$g$ 是被动通道的谱隙。取一个非对称双阱，两阱各以概率 $\frac12$ 代表一个比特值，$\varepsilon\approx0$。深阱保持平衡，不耗散。浅阱中的分布取 $\phi^2\nu$，$\phi$ 是在能垒处截断的最慢衰减模式，它的逃逸速率趋于 $g$，所以被动耗散趋于 $4\cdot\frac12g=2g$。修复通道对这个目标分布可逆，而目标分布与比特无关，所以它不知道比特；它足够快时，自身耗散趋于零。数值上，两阱深 45 和 17 $k_BT$、修复快 1,000 倍时，总耗散为 $2.002\,k_BTg$，下限为 $2\,k_BTg$，比特的丢失速率约为 $10^{-6}g$。对一般的 $(\varepsilon,\varepsilon_A)$，让 $A$ 以概率 $1-2\varepsilon_A$ 存着比特，以概率 $2\varepsilon$ 记着“已丢失”，这两种情形都不耗散；其余时候用上面的双阱，总代价即趋于 $4k_BTg(\varepsilon_A-\varepsilon)$。对称双阱贵一倍，与定理 2 一致。

**含义。**

- **重要的部分要付钱。** 由 $\varepsilon_i-\varepsilon\le P/(4k_BTg_i)$，近乎免费的记忆中，每个遗忘得不慢的部分都几乎可有可无。这对每一种划分都成立，所以若某一大块在周围冻结时会以有限速率遗忘，比特就必须在这一大块之外也能读出来。
- **冗余是必要的，不是充分的。** 两份会遗忘又不耦合的副本，单独拿掉任何一份都不影响读出；但把两份合起来当作一块，就仍要付钱。
- **分开算有时更强。** 把比特存成两个随机比特的异或，各放在一个双阱里。拿掉任何一个，$\varepsilon_i=\frac12$，所以总下限是 $2g+2g=4g$，这也正是可以接近的实际代价；把两个合成一块只得到 $2g$。但对很多单元的集体状态，逐个单元计算的结果通常很弱，应把它们合成一块。

**恰好为零的情形。** 若所有 $g_i>0$、所有状态概率为正，而且一次改变一个部分就能从任何状态走到任何状态，则耗散恰好为零时根本存不住比特。因为零耗散要求每个部分在其余部分给定时处于稳态分布，两种情形的条件分布都相同，于是 $p_0/p_1$ 沿每一步跃迁不变，处处等于 1。在这类装置里，近乎免费只能是近似的，靠 $g$ 极小。

**推论 7（弱相互作用的装置）。** 设每个单元以速率 $r$ 被热噪声刷新，即按其余单元和控制器给定时的平衡分布重新取值，且控制器处于每个状态时，各单元的刷新对同一个平衡分布满足细致平衡。记 $C_{ij}$ 为只改变单元 $j$ 时，单元 $i$ 的这一分布的最大变化（全变差距离）。若在控制器的任何状态下都有 $\max_i\sum_jC_{ij}\le c<1$，且控制器不知道比特，则长期平均 $P\ge2k_BT\,r(1-c)(1-2\varepsilon)$。

**证明。** 把全部单元当作一个部分，用定理 6，只需证明 $g\ge r(1-c)$，这是 Dobrushin 条件的经典推论 [24]：记 $\delta_j(f)$ 为只改变单元 $j$ 时 $f$ 的最大变化，刷新单元 $i$ 之后 $\delta_i$ 变为零，$\delta_j$ 至多增加 $C_{ij}\delta_i$，因此 $\sum_j\delta_j$ 至少以速率 $r(1-c)$ 衰减。取 $f$ 为最慢的弛豫模式即得。∎

对耦合为 $J_{ij}$（以 $k_BT$ 计）的 Ising 单元，$C_{ij}\le\tanh|J_{ij}|$，外场可以任意。

**平均场模型里的门槛。** 图 2 是 $N$ 个单元两两以 $K/N$ 耦合的情形，$K=1$ 是相变点。

![图 2](figure_transition.png)

*图 2。从 $N$ 个互相耦合的单元用多数表决读出一个比特，错误率 1%。蓝线是这种读法下的最低功率，由凸优化得到，条件是噪声固定、修复使用另外的通道，并且可以知道所存的比特；虚线是定理 1(i)。数据由 `verify_redundant.py` 计算，无拟合参数。*

相变点以下，增加单元几乎不省电：$K=0.5$ 时，21、81、321 个单元的功率是 1.38、1.34、1.33。相变点以上，功率随单元数指数下降，同样 321 个单元，$K=1.3$ 时只有 $2.4\times10^{-8}$。蓝线不是所有编码中的最低值：$K=0.1$ 时，只把比特存在一个单元里约为 2.25，多数表决约为 2.38。不论怎样编码，功率都不低于虚线。

**相变不是普遍的门槛。** 平均场模型里 Dobrushin 条件恰好在相变点失效，别的模型里不是这样：二维方格上它要求 $K<0.255$，而相变点是 $K\approx0.441$，两者之间推论 7 没有结论。代价小也不一定需要集体有序：温度足够低时，很短的一维链也忘得很慢。能确定的是 $g$ 怎样随尺寸变化：

- 一维 Ising 环的弛豫速率是 $r(1-\tanh2K)$，与长度无关。所以在固定温度下，加长这条链不能把代价降到零。
- 二维 Ising 模型在临界温度以下，弛豫速率随尺寸指数变小，下限也随之趋于零。
- 二维 Kitaev 模型与热库耦合时，弛豫速率有与尺寸无关的正下界 [25, 26]。由第 8 节末尾的量子版本，在这种噪声之外另加修复来保存一个经典比特，要付一份与尺寸无关的功率。

**这一节没有说的。** 不同划分的结果不能相加。下限很小不等于实际代价很小，真实的主动记忆往往贵得多。一次热跃迁同时改变几个部分的噪声，要把这些部分合并后再用。

## 8. 量子记忆

**噪声模型。** $n$ 个物理量子比特各自独立，以速率 $\gamma$ 被重置到固定的满秩态 $\sigma$，即 $\dot\rho=\gamma\sum_i(E_i\rho-\rho)$。这相当于 $T_1=T_2=1/\gamma$；$\sigma=\frac12\mathbb 1$ 就是去极化噪声。

**定理 4。** 设 $R$ 是与逻辑量子比特纠缠的外部参考系，$A$ 是全部无噪声的辅助系统。则在任意修复操作下，

$$\boxed{\dot\Sigma\;\ge\;\gamma k_B\left[I(R{:}SA)-I(R{:}A)\right]}$$

若能从 $S$ 与 $A$ 合起来几乎无误地恢复 $K$ 个逻辑量子比特，而 $A$ 自己不含逻辑信息，即 $I(R{:}A)=0$，则右边约为 $2\ln2\cdot\gamma k_BK$。

**证明。** 第 $i$ 个噪声通道的熵产生率恰为 $\gamma k_B[D(\rho\|E_i\rho)+D(E_i\rho\|\rho)]\ge\gamma k_BD(\rho\|E_i\rho)$。逐个比特展开并用数据处理不等式，$\sum_iD(\rho\|E_i\rho)\ge D(\rho_{RSA}\|\sigma^{\otimes n}\otimes\rho_{RA})\ge I(S{:}RA)\ge I(S{:}R|A)=I(R{:}SA)-I(R{:}A)$。能无误恢复时 $I(R{:}SA)=2K\ln2$；恢复态与理想态的迹距离为 $\delta$ 时，由 Alicki–Fannes–Winter 不等式，$I(R{:}SA)\ge2K\ln2\,(1-\delta)-(1+\delta)h\!\left(\frac\delta{1+\delta}\right)$，$h$ 是以奈特计的二元熵。∎

**为什么要把 $A$ 算进来。** 实际的量子纠错往往不去翻转物理比特，只在日志里记下错误（Pauli frame）。此时单看 $S$，逻辑信息已经为零。例如一个纠缠对受随机 Pauli 错误，错误记在 $A$ 中，则 $I(R{:}S)=0$ 而 $I(R{:}SA)=2\ln2$。定理 4 覆盖这种情形。

**换算成功率需要更多条件。** $P\ge T\dot\Sigma$ 只在 A3 成立、资源存量不变时才对；$\sigma=\frac12\mathbb 1$ 对应能级简并的比特。真实的超导比特能级差 $\hbar\omega\gg k_BT$，主要代价是约 $\gamma\hbar\omega$ 的能量损失 [10]，不是这里的熵代价。

**间歇纠错。** 与第 6 节的间歇刷新相同，在两次纠错之间的空闲时间里，只要 $A$ 与 $S$ 没有相互作用，定理 4 就适用，不论纠错操作本身怎样进行。

**它与真实纠错相差很远。** 五比特码中每个比特以 1% 的概率被随机化时，熵产生率是 $2\ln2\cdot\gamma k_B$ 的 16 倍。实际代价随物理比特数增长，下限只随 $K$ 增长。定理说明代价不可能为零，不说明它有多大。

**没有覆盖的噪声。** 振幅阻尼（$T_2=2T_1$）不是重置噪声；有限维、满足 GNS 细致平衡的半群，已知有与辅助系统无关的正常数 [13]，因此有同类下限，但系数不同。相关噪声、泄漏和非 Markov 噪声也不在内。纯退相位没有唯一平衡态：经典比特可以免费保存，逻辑量子比特需要另外的分析。

**系数。** 证明中丢掉了 $D(E_i\rho\|\rho)$，所以 $2\ln2$ 可能不是最优。它与经典情形之间也没有已证明的倍数关系：第 5 节 (b) 用于等价的经典噪声，给出的是同一个数。

**用量子系统存经典比特。** 若修复使用另外的通道，噪声由满足 GNS 细致平衡、平衡态满秩的固定 Lindblad 生成元描述，$g$ 取 KMS 谱隙，且能从 $S$ 区分两个态，则定理 1(i) 的下限照样成立。证明用量子 Stroock–Varopoulos 不等式 [11, 定理 14] 代替引理 1，用 $\mathrm{Tr}\sqrt{\rho_0}\sqrt{\rho_1}\le2\sqrt{\varepsilon(1-\varepsilon)}$ 代替经典重叠。只满足 KMS 对称时，该不等式可以失效 [12, 命题 2.10]。

## 9. 数值核验

| 检查 | 结果 |
|---|---|
| 定理 1(i) 的可达性：双阱，能垒 $8k_BT$，四个 $\varepsilon$ | 耗散与下限之比 1.0001–1.0009 |
| 定理 1(i)：60 个随机时变协议，含隐藏控制器 | 无反例；至少是下限的 7.3 倍，检查很松 |
| 瞬时不等式：随机分布 20,000 对 | 无反例 |
| 第四版形式的定理 1(ii)：6,000 对随机联合分布，其中 4,613 对的下限为正 | 无反例；最小比值 1.035 |
| 第四版形式的定理 3，细致平衡：6,000 对，其中 4,481 对的下限为正 | 无反例；最小比值 1.04 |
| 第四版形式的定理 3，任意速率，系数已改为 2：6,000 对，其中 5,040 对的下限为正 | 无反例；最小比值 1.035 |
| 定理 5：20,000 对，一到三个会遗忘的部分，约一半速率违反细致平衡，其中 18,747 对的下限为正 | 无反例；最小比值 1.009 |
| 定理 6 的瞬时核心 (*)：6,000 对，其中 2,900 对的左边为正 | 无反例 |
| 定理 6 的可达性：非对称双阱，修复不知道比特 | 总耗散与下限之比 1.001 |
| 定理 6 的积分形式：150 个随机五态链加两态控制器，速率与比特无关，完整演化，其中 43 个的下限为正 | 无反例，但很松：下限至多是实际耗散的 0.5% |
| 推论 7 所用的 $g\ge1-c$：300 个随机 Ising 系统，2–7 个单元，其中 205 个的下限为正 | 无反例，有的取等号 |
| 一维 Ising 链的弛豫速率，4、8、12 个单元 | 与 $1-\tanh2K$ 相同 |
| 定理 2：随机可逆系统 18,349 个，其中 7,824 个的下限为正 | 无反例；其余的下限不为正，不构成检验 |
| 定理 2：长寿命情形，$\kappa_0+\kappa_1<g/4$ 的随机势 2,311 个 | 无反例；最小比值 1.004 |
| 定理 2 的常数 4：三种势，网格 1,000 到 16,000 点 | 代价$/g$ 从 3.980–3.989 收敛到 3.998–4.000 |
| 第 5 节 (a)：6,000 组随机分布 | 无反例；最小比值 1.25 |
| 定理 4：500 个态，含纯去极化和有噪纠缠对 | 无反例；最小比值 2.00 |
| 量子系统存经典比特：2,500 对随机态，2–4 维 | 无反例；最小比值 1.08 |

离散网格上略低于 4 与定理 2 不矛盾：网格上 $\kappa$ 不严格为零。数值检查只能发现错误，不能代替证明。

**量级（温度和速率都是假设值）。** 300 K 时，遗忘时间为 1 秒的比特，几乎无误地保存的平均功率下限是 $2k_BT/\text{s}\approx8.3\times10^{-21}$ W。$K=1000$、$\gamma=10^4$/秒、$T=10$ mK 时，定理 4 在 A3 下对应约 $2\times10^{-18}$ W。两者都远小于真实装置的耗散。下限很小，不等于实际代价很小。

## 10. 与已有工作的关系

| 已有工作 | 与本文的关系 |
|---|---|
| Horowitz、Zhou、England 2017 [1]；Horowitz、England 2017 [2] | 给出维持**指定**分布的最低代价，并说明隐藏变量不能降低它。引理 1 的第一步属于这一思路 |
| Horowitz、Jacobs 2015 [10] | 最接近的量子前身：给出维持任意**指定**量子态的最低功率，同样假设控制不改变噪声，并估算了量子计算机每个物理比特的代价。定理 4 可看作在“能恢复逻辑信息”的全部状态上对这一代价求下界 |
| Tanabe 2026 [3] | 独立对称噪声下的多比特记忆。他的结果已经包含有限时间、随时间变化的修复、辅助变量和任意关联，并给出精确的密度—耗散边界。本文的不同在于：噪声可以是任意可逆过程，修复可以知道所存的信息。只存一个比特时，若它存在单个单元里，他的界更强；若分散在很多单元里，常数之比为 $2g:2\ln2\,g$，本文至多强 1.44 倍 |
| Chiuchiú 等 2018 [4] | 认为刷新足够频繁时，保存一个比特的代价可任意小。这依赖简谐单阱公式，它略去了非简谐和越过能垒的贡献。空闲时间占主要部分时代价有非零下限，见第 6 节 |
| Ehrich、Still、Sivak 2023 [23] | 给出按指定规则作反馈控制所需的最低功。定理 3 不指定规则，只要求比特可读 |
| Gopalakrishnan 2026 [27] | 与第 7 节最接近，已读全文，逐条比较见表后 |
| Hayes 2006 [24]；Alicki 等 2008 [25]；[26] | 弱相互作用或二维 Kitaev 模型中弛豫速率有与尺寸无关的下界，因此不能作被动记忆。第 7 节把它换成主动记忆的最低代价 |
| Goldfeld、Bresler、Polyanskiy 2018 [28]；Caputo、Menz、Tetali 2014 [29] | 前者研究无修复的 Ising 动力学能把信息保存多久；后者证明弱相关条件下熵的近似张量化，可能是把推论 7 推广到多个比特的途径 |
| Mislan 2026 [5] | 给出在指定对比度下维持组成型记忆的代价，对比度趋于零时代价趋于零。本文要求比特可读，所以下限不为零 |
| Müller-Hermes 等 2015 [14]；Aharonov 等 1996 [17] | 前者证明独立重置噪声下熵的收敛不等式，它在零时刻的导数就是定理 4 不含 $R$、$A$ 的版本；后者更早给出去极化噪声下信息按比例衰减。定理 4 增加的是对 $RA$ 取条件以及热力学解释 |
| Gao、Rouzé 2021 [13] | 带辅助系统的对数 Sobolev 不等式的一般理论 |
| Bao 等 2023 [15]；Bobkov、Tetali 2006 [16] | 用对数 Sobolev 常数约束熵产生率，以及该常数的标准定义。第 5 节 (b) 由此直接得到 |
| Czartowski、Binder 2026 [18] | 由综合征的熵给出重置日志所需功的下限，依赖具体的码。定理 4 不依赖码，但通常弱得多 |
| Landi 等 2019 [19]；Danageozian 等 2022 [20]；Bilokur 等 2024 [21] | 把量子纠错看作热机，或讨论容错计算的热力学限制，问题相近，没有见到只依赖 $K$ 和 $\gamma$ 的下限 |
| arXiv:2608.23764 [22] | 用同类工具约束**计算**的准确度 |
| Santolin 等 2025 [6]；Falasco、Esposito 2025 [7]；Owen 等 2023 [8]；Liang 等 [9] | 用熵产生或驱动力约束亚稳态寿命、开关灵敏度和对称破缺 |

**与 [27] 的逐条比较。** 它问的是：用局域过程维持一个有长程条件关联的**稳态**要耗散多少。它假设稳态唯一，并声明不讨论多稳态和暂态；全文没有存储的比特、读数错误率或遗忘速率。

| 本文 | [27] 中的对应内容 | 判断 |
|---|---|---|
| 定理 1、定理 3、定理 6、推论 7 | 没有 | 不重叠 |
| 定理 5，耗散为零时 | 第 4 节：若每一块在外部冻结时都能弛豫到唯一稳态，则细致平衡推出 $I(A{:}C\mid B)=0$ | **论证相同，它更早**。“不耗散就不能靠单个部分保存信息”的思路不能算本文首创 |
| 定理 5，耗散不为零时 | 没有用谱隙或错误率写出的不等式 | 定量形式未见于 [27] |
| 第 5 节 (b) | 引言说，在冻结块的熵一致弛豫的假设下可以给出定量版本，但正文和附录没有写出公式或证明 | 按其思路推导，很可能得到与 (b) 同类的式子。(b) 本来就是已知不等式的直接推论，不作为新结果 |
| 没有 | 高斯场的下限：固定作用范围时，熵产生随关联长度的平方增长；量子例子中随其对数增长 | 它独有 |

**新在哪里。** 所用工具都是标准的。在 2027-01-02 的检索中，没有见到定理 1（及其对每个 $\varepsilon$ 的可达性）到定理 6 的这种形式，特别是“功率正比于拿掉一个部分后错误率的增加”这一关系。这不等于没有人做过：上一版就漏掉了 [10, 14, 15]，是模拟评审找出来的。[27] 与定理 5 在零耗散时的论证相同，见上表；定量的不等式没有重叠。这是作者的判断，仍需专家确认。题目接近的博士论文 HAL tel-05663148 仍未取得全文。

**读到什么程度。** [3, 4, 5, 10] 读了正文的相关部分；[11–15, 17] 核对了所引的定理或公式；[27] 读了全文；[24–26, 28, 29] 只读了摘要或检索摘录；其余只读了摘要或检索摘录。

## 11. 它离诺奖级别有多远

**仍然很远，现在不能这样称呼它。** 前后七份模拟评审都没有推翻主要不等式，但找出了一条漏写的假设、一处错误解释和几处说得过头的地方，绝大多数要求大修。定理 6 的思路来自其中一份，之后又有一份专门审它，发现“长期平均”一句漏了条件，已改正，其中一份认为它更适合专业的统计物理期刊。另有两份评审分别审实验方案和第 6 节与兰道尔原理的比较，见评审记录。模拟评审也不算独立检验。还缺：

1. **真实的独立审查**：随机热力学和量子信息方向的专家，对新颖性和假设是否合适作判断。
2. **实验**：可用光镊中的胶体粒子检验图 1 左的曲线。修复通道须独立于热噪声，并计入控制器的代价。若驱动力作用在同一个热浴上，应改用定理 3，并说明控制器何时知道比特。间歇刷新的版本最容易做，方案的可行性已用 `experiment_sim.py` 模拟。但它只能检验假设是否适用于真实装置，不能检验新规律：间歇刷新时，只要测出完整状态，兰道尔原理的预测就不弱于本文，冗余装置也一样，见第 6 节。本文的下限有用的场合，是内部状态测不全、只知道遗忘速率和读数错误率的装置。
3. **重要性**：目前没有证据表明这个下限限制了任何真实装置。

**什么结果会推翻它**：一个满足 A1 和 A2 的系统，读数错误率为 $\varepsilon$，平均耗散却低于定理 1；一个每次热跃迁只改变一个部分、耗散却低于定理 5 的装置；一个运行规则与比特无关、长期平均功率却低于定理 6 的装置；或一个间歇刷新的装置，总耗散低于第 6 节的下限。

**开放问题**：共用热源时定理 3 能否达到；没有细致平衡时定理 6 是否成立；存很多个比特时定理 6 的对应形式；定理 4 的最优系数和振幅阻尼的系数。

## 附录：多数表决型分子记忆

这是一个理想化模型，不是对真实染色质或磷酸化标记的描述：$N$ 个（奇数）相同的两态单元，两个方向的自发翻转速率都是 $\ell$，$g=2\ell$；速率只依赖“1”的个数 $n$；比特由多数决定。真实标记的自发丢失几乎是单向的，下面的常数不能直接套用。

![图 3](figure_molecular.png)

*图 3。多数表决型记忆的每状态功率。实线是定理 2，虚线是命题 A1，蓝线是驱动力可随状态变化时的数值最优代价，橙点是固定驱动力的具体机器（$f=2,5,20$）。数据由 `verify.py` 计算。*

**命题 A1。** 设两种酶的驱动力为 $+f$ 和 $-f$（以 $k_BT$ 计），**每次燃料反应只改变一个单元**。若 $\kappa\le\ell$，则每个状态

$$\frac{P}{k_BT}\ge2\ell\ln\frac\ell\kappa+f(\ell-\kappa).$$

**证明。** 取多数为 1 的状态，$m=(N+1)/2\le n\le N$，条件分布为 $\mu_n$。稳态下每条边的净流为零，驱动净流等于被动净流 $J_n=\ell[(n+1)\mu_{n+1}-(N-n)\mu_n]$。相邻概率比不低于 $e^{-f}(N-n)/(n+1)$，所以 $-f$ 酶的净流总是向下，$P/k_BT\ge f\sum_nJ_n=f\{\ell\,\mathbb E[2n-N]-\kappa\}$，$\kappa=\ell m\mu_m$。另一方面，相邻概率之比不超过 $e^f(N-n)/(n+1)\le e^f$，故 $\ln(1/\mu_m)\le f(n-m)+\ln(1/\mu_n)$。取平均，并用 $H(\mu)\le\ln m$，得 $f\,\mathbb E[n-m]\ge\ln(\ell/\kappa)$。再用 $2n-N=2(n-m)+1$ 即得。∎

所以在这个模型里，代价随 $1/\kappa$ 对数增长。这来自“一次一个单元”的动力学，不是固定驱动力的普遍结果：一位模拟评审者用线性规划找到了一次改变多个单元、代价低于此式的机器，本文没有复核该计算。始终全力修复的机器在 $N\to\infty$ 时，代价与 $k_BTg\ln(g/2\kappa)$ 之比为 $f\tanh(f/2)/[2\ln\cosh(f/2)]$，$f=1,2,20$ 时为 1.92、1.76、1.07。数值检查了 43 组满足条件的 $(N,f)$，代价至少是下限的 1.06 倍；独立的随机轨迹模拟得到功率 4.53，精确值为 4.57。

**命题 A2。** 同一模型，只要求每个标记的丢失速率至少为 $k$，上行与下行速率之比不超过 $e^f$（乘以组合因子）。从全满状态出发，失去多数的平均时间满足 $k\tau\le(N+1)\cosh^{N-1}(f/2)$。

**证明。** 生灭过程给出 $\tau=\sum_{j=m}^N\frac1{b_j\pi_j}\sum_{i\ge j}\pi_i$，$b_j\ge kj$。由速率比的限制，$\pi_i/\pi_j\le p_i/p_j$，$p$ 是参数为 $q=e^f/(1+e^f)$ 的二项分布。$p$ 对数凹，故 $\sum_{i\ge j}p_i/p_j\le1/p_m$，从而 $k\tau\le\frac{N-m+1}m\cdot\frac1{p_m}=\frac1{p_m}$。又 $p_m=\binom Nmq\,[2\cosh(f/2)]^{-(N-1)}$，$q\ge\frac12$，$\binom Nm\ge2^N/(N+1)$，代入即得。∎

这限制的是每增加一个单元能换来多少寿命，$N$ 增大时寿命仍可无限增长。若允许单元有分工，$N=5$、$f=2$ 时数值搜索找到寿命 9.00 的机器，高于可交换机器的最优值 4.20（单位 $1/k$），但仍低于上式的 34。分工能否突破这个上限或指数，尚不清楚。

## 复现

```
pip install numpy scipy matplotlib
python verify.py           # 约 30 秒，第 4 节和附录，写出 results.json
python verify_general.py   # 约 15 秒，其余各节，写出 results_general.json
python verify_shared.py    # 约 5 秒，第 6 节，写出 results_shared.json
python verify_redundant.py # 约 45 秒，第 6 节的重新分组例子和第 7 节，写出 results_redundant.json
python experiment_sim.py   # 约 80 秒，间歇刷新实验的模拟，写出 results_experiment.json
python distinguish.py      # 约 2 秒，第 6 节与兰道尔原理的比较，写出 results_distinguish.json
python figure.py           # 写出三张图
```

Lean 证明在 Lean 4.27.0 和 Mathlib v4.27.0 下检查：在 Mathlib 目录中运行 `lake env lean <路径>/lean/MemoryCost.lean`。

## 参考文献

1. J. M. Horowitz, K. Zhou, J. L. England, *Minimum energetic cost to maintain a target nonequilibrium state*, Phys. Rev. E 95, 042102 (2017). https://pubmed.ncbi.nlm.nih.gov/28505816
2. J. M. Horowitz, J. L. England, *Information-Theoretic Bound on the Entropy Production to Maintain a Classical Nonequilibrium Distribution Using Ancillary Control*, Entropy 19, 333 (2017). https://www.mdpi.com/1099-4300/19/7/333
3. K. Tanabe, *Thermodynamic limits of information storage under persistent noise*, arXiv:2611.35518 (2026). https://arxiv.org/abs/2611.35518
4. D. Chiuchiú, M. López-Suárez, I. Neri, M. C. Diamantini, L. Gammaitoni, *Cost of remembering a bit of information*, Phys. Rev. A 97, 052108 (2018), arXiv:1703.05544. https://arxiv.org/abs/1703.05544
5. M. Mislan, *The Thermodynamic Cost of Heredity*, Hexagon 2612.00858 (2026). https://hexagonmath.org/2612.00858
6. Santolin、Freitas、Esposito、Falasco, Phys. Rev. E 111, 024106 (2025). https://orbilu.uni.lu/bitstream/10993/66889/1/176_25_SantolinFreitasEspositoFalascoPRE.pdf
7. *Macroscopic stochastic thermodynamics*, Rev. Mod. Phys. 97, 015002 (2025). https://arxiv.org/abs/2307.12406
8. J. A. Owen, P. Talla, J. W. Biddle, J. Gunawardena, *Thermodynamic bounds on ultrasensitivity in covalent switching* (2023). https://arxiv.org/abs/2211.10472
9. S. Liang, P. De Los Rios, D. M. Busiello, *Universal thermodynamic bounds on symmetry breaking in biochemical systems*. https://arxiv.org/abs/2212.12074
10. J. M. Horowitz, K. Jacobs, *Energy Cost of Controlling Mesoscopic Quantum Systems*, Phys. Rev. Lett. 115, 130501 (2015). https://arxiv.org/abs/1509.00914
11. S. Beigi, N. Datta, C. Rouzé, *Quantum reverse hypercontractivity: its tensorization and application to strong converses*, arXiv:1804.10100. https://arxiv.org/abs/1804.10100
12. *Hypercontractivity and entropy decay for infinite-dimensional quantum Gibbs samplers*, arXiv:2610.06764 (2026). https://arxiv.org/abs/2610.06764
13. L. Gao, C. Rouzé, *Complete entropic inequalities for quantum Markov chains*, arXiv:2102.04146 (2021). https://arxiv.org/abs/2102.04146
14. A. Müller-Hermes, D. Stilck França, M. M. Wolf, *Relative Entropy Convergence for Depolarizing Channels*, arXiv:1508.07021，定理 6.1 (2015). https://arxiv.org/abs/1508.07021
15. R. Bao, C. Du, Z. Cao, Z. Hou, *Universal trade-off between irreversibility and intrinsic timescale in thermal relaxation with applications to thermodynamic inference*, arXiv:2303.06428 (2023). https://arxiv.org/abs/2303.06428
16. S. G. Bobkov, P. Tetali, *Modified Logarithmic Sobolev Inequalities in Discrete Settings*, J. Theor. Probab. (2006). https://www-users.cse.umn.edu/~bobko001/papers/2006_JTP_BT_Modified.pdf
17. D. Aharonov, M. Ben-Or, R. Impagliazzo, N. Nisan, *Limitations of Noisy Reversible Computation*, arXiv:quant-ph/9611028，引理 8 (1996). https://arxiv.org/abs/quant-ph/9611028
18. J. Czartowski, F. C. Binder, *Energetic Costs of Subspace Quantum Error Correction*, arXiv:2609.03825 (2026). https://arxiv.org/abs/2609.03825
19. G. T. Landi 等, *Thermodynamic analysis of quantum error correcting engines*, arXiv:1911.06354 (2019). https://arxiv.org/abs/1911.06354
20. A. Danageozian 等, *Thermodynamic Constraints on Quantum Information Gain and Error Correction: A Triple Trade-Off*, PRX Quantum 3, 020318 (2022). https://link.aps.org/doi/10.1103/PRXQuantum.3.020318
21. M. Bilokur 等, *Thermodynamic limitations on fault-tolerant quantum computing*, arXiv:2411.12805 (2024). https://arxiv.org/abs/2411.12805
22. *Entropy Production Bounds the Accuracy of Computation in Markov Networks*, arXiv:2608.23764 (2026). https://arxiv.org/abs/2608.23764
23. J. Ehrich, S. Still, D. A. Sivak, *Energetic cost of feedback control*, Phys. Rev. Research 5, 023080 (2023). https://arxiv.org/abs/2206.10793
24. T. P. Hayes, *A simple condition implying rapid mixing of single-site dynamics on spin systems*, FOCS (2006). https://www.cs.unm.edu/~hayes/papers/EigenvalueDobrushin/EigenvalueDobrushin-FOCS06.pdf
25. *On thermalization in Kitaev's 2D model*, arXiv:0810.4584 (2008). https://arxiv.org/abs/0810.4584
26. *Thermalization in Kitaev's quantum double models via tensor network techniques*, Forum of Mathematics, Sigma 11, e107 (2023). https://arxiv.org/abs/2107.01628
27. S. Gopalakrishnan, *Thermodynamic cost of locally maintaining a steady state*, arXiv:2610.38925 (2026). https://arxiv.org/abs/2610.38925
28. Z. Goldfeld, G. Bresler, Y. Polyanskiy, *Information Storage in the Stochastic Ising Model*, arXiv:1805.03027 (2018). https://arxiv.org/abs/1805.03027
29. P. Caputo, G. Menz, P. Tetali, *Approximate tensorization of entropy at high temperature*, arXiv:1405.0608 (2014). https://arxiv.org/abs/1405.0608
