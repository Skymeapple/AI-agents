# 物理与化学（含材料）：离 100% 形式化验证还有多远

调研日期：2027-01-01。"实测"指本次克隆仓库后逐行统计（含注释与空行，定理数按 `theorem/lemma` 开头的行计），没有重新编译。除特别注明，链接都已打开核对。

## 1. 结论

1. **能做到 100% 的只有推导这一层。** 定律可以写成公理或假设，测量、模型是否适用、参数是否正确都无法证明。代码通过编译，[不等于定义忠实表达了物理含义](https://arxiv.org/abs/2610.14059)。
2. **"严格 QFT 要先等数学"这一说法，2026 年底需要改写。** OpenAI 的 Lean 代码构造了四维纯 Yang–Mills 理论。独立小组的判断是它[满足 Wightman 公理，但没有证明无穷体积极限唯一，也没有证明质量间隙](https://arxiv.org/abs/2612.06189)。仍须等数学的是：质量间隙、含夸克的 QCD、完整标准模型。
3. **前沿定理跑得比教科书快。** 单个 AI 项目已达百万行级，而社区审阅的物理核心库 Physlib 约 18.9 万行，其中热力学只有 470 行（实测）。L3 的个别点已被攻下，L1 仍未铺满。
4. **化学、材料明显落后。** 最大的化学语料 ChemLean 有 [125 个理论、36,964 行](https://arxiv.org/abs/2612.24774)，审阅全由作者自己完成。未找到经端到端验证的量子化学程序。
5. **瓶颈已从"写证明"移到"选定义、审语义、合并进公共库"。**

## 2. 三种边界

| 类别 | 内容 |
|---|---|
| (a) 可证明 | 由给定假设出发的推导；方程解的存在、唯一、爆破；算法与编译器正确性；误差界 |
| (b) 可形式化、不可证明 | 牛顿定律、Maxwell 方程、量子力学公设、热力学定律、质量作用定律、力场与交换关联泛函的选择 |
| (c) 原则上不可证明 | 常数测量值、实验符合度、近似对真实材料是否够用、量子力学诠释 |

## 3. 总体进展：Physlib

Physlib 由 [PhysLean 更名，并与 Lean-QuantumInfo 合并](https://arxiv.org/abs/2603.08139)而来，[仓库分三部分](https://github.com/leanprover-community/physlib)：严审的 Physlib、轻审且接收 AI 大批量贡献的 PhyslibAlpha、仍自成体系的 QuantumInfo。

| 日期（实测行数） | 核心库 | Alpha | QuantumInfo |
|---|---:|---:|---:|
| 2026-01-01 | 111,533 | – | – |
| 2026-07-01 | 130,807 | 6,011 | 40,223 |
| 2026-10-01 | 147,300 | 69,784 | 39,937 |
| 2027-01-01 | 188,763 | 293,457 | 40,328 |

核心库一年增长约 69%；Alpha 一个季度内增至约 4.2 倍。这说明产能已不缺，缺的是审阅。

## 4. 逐个子领域

### 4.1 经典力学与电磁学
- **已完成：** Physlib 核心库的力学约 1.57 万行、电磁学约 0.97 万行（实测），含 Euler–Lagrange、Hamilton 方程、谐振子、电磁势。早期有 HOL Light 的[平面波反射定律](https://arxiv.org/abs/1405.4034)、[射线/波动/电磁/量子四层光学框架](https://arxiv.org/abs/1403.3039)和[一维热传导](https://arxiv.org/abs/2208.06642)；Isabelle 有[物理量与单位系统](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/HEAD/metadata/entries/Physical_Quantities.toml)。
- **差距：** L1 基础部分已有，但未找到权威教学清单，无法给出百分比。L2 缺大量习题级计算与连续介质内容。L3 很低。
- **瓶颈：** 坐标、量纲、向量微积分的繁琐计算。大学物理基准 LeanPhysBench（200 题）中，[论文所测最好成绩为 35%](https://arxiv.org/abs/2510.26094)，用的是 2025 年的模型。
- **最快路径：** 先定 L1 清单 → 补向量微积分自动化 → 批量做教材。

### 4.2 相对论
- **已完成：** Physlib 相对论核心约 3.1 万行，Alpha 另有约 5.0 万行，含 Christoffel、Riemann、Einstein 方程（实测）。Isabelle 有 [Schutz 的 Minkowski 公理](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/HEAD/metadata/entries/Schutz_Spacetime.toml)，以及狭义与[广义相对论的"观察者不能超光速"](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/HEAD/metadata/entries/No_FTL_observers_Gen_Rel.toml)。
- **最新（自报，未见独立审查）：** OpenAI 于 2026-12-30 发布[真空中弱、强宇宙监督猜想均不成立](https://github.com/openai/math/blob/main/lean/docs/390.md)的 Lean 证明，该目录约 977 万行（实测）。
- **差距：** 狭义相对论 L1 较好；广义相对论教科书主干仍在 Alpha。未找到 Penrose 奇点定理或正质量定理的完成项目。
- **最快路径：** 把 Alpha 的几何层审入核心库 → Schwarzschild/Kerr → 因果结构与奇点定理。

### 4.3 量子力学与量子信息（本组最成熟）
- **量子信息：** 有限维主干已成形：
  - [广义量子 Stein 引理](https://arxiv.org/abs/2510.08672)，[最后缺的数据处理不等式](https://arxiv.org/abs/2607.05492)已于 2026 年 7 月补上；
  - [Schumacher 编码、HSW、纠缠辅助容量](https://arxiv.org/abs/2607.09632)；
  - Isabelle 的 [CHSH/Tsirelson 界](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/HEAD/metadata/entries/TsirelsonBound.toml)、[Kraus 映射](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/HEAD/metadata/entries/Kraus_Maps.toml)。
- **量子软件：**
  - Coq 的 [QWIRE](https://arxiv.org/abs/1803.00699)；[SQIR/VOQC](https://arxiv.org/abs/1912.02250)（SQIR 约 3,500 行，VOQC 约 7,200 行）；[CoqQ](https://arxiv.org/abs/2207.11350)；[量子模拟编译器 QBlue](https://arxiv.org/abs/2509.18583)。基于 SMT 求解器的 [CertiQ 验证了 30 个 Qiskit 编译 pass 中的 26 个](https://arxiv.org/abs/1908.08963)。
  - Lean 的 [QEDIA](https://arxiv.org/abs/2610.17708)；[Lean-QEC](https://arxiv.org/abs/2605.16523)，其 \[\[90,8,10\]\] 码距在 Lean 内检查，而 144 比特实例只在内核外完成。
  - Google 的智能体在 Lean 规约下[自动发现并证明新量子程序](https://arxiv.org/abs/2611.09822)，反正弦运算的成本改进 290 倍。
  - [RSA-2048 与 P-256 的 Shor 资源定理](https://arxiv.org/abs/2607.14082)属有条件结果：单次失败率不超过 1/2 是假设，单次资源数取自文献。
- **差距：** 有限维 L1–L2 最接近完成。无穷维量子力学（无界算符、多体、散射）明显不足。实际使用的量子编译器远未全部验证。
- **最快路径：** 合并几套重复的态/信道定义 → 补无界自伴算符 → 把"Lean 规约＋证明"设为量子程序的默认交付。

### 4.4 量子场论与高能物理
- **自由场：** 四维自由标量场满足 Glimm–Jaffe 公理，[原先假设的三条结果已被证明或绕开](https://arxiv.org/abs/2603.15770)；现版本覆盖 [d ≥ 2，约 25,500 行，0 sorry、0 公理](https://github.com/mrdouglasny/OSforGFF)。
- **格点：** [U(n) 格点规范理论在强耦合下的质量间隙](https://github.com/mrdouglasny/LGT)自报已完整证明，但不涉及连续极限。
- **四维 Yang–Mills：** [提交的仓库](https://github.com/yang-mills-group/OpenAI-YM-20261028)约 98.8 万行（实测），自报由内核重放 100,168 个项目声明，只用三条标准公理；README 明确把正质量间隙排除在外。独立小组的评估是转引自上述论文，评估原件所在网站本次无法访问。
- **微扰与唯象：** Physlib 有 Wick 定理、反常消除等。形式化还[推翻了 2006 年一篇双 Higgs 模型论文的主定理](https://arxiv.org/abs/2603.08139)。
- **必须等数学的部分：**
  - 四维 Yang–Mills 质量间隙，以及极限的唯一性；
  - 含物质场的完整标准模型的非微扰定义（未找到严格构造）；
  - 四维标量 φ⁴ 理论：[已被严格证明是平凡的](https://arxiv.org/abs/2603.15770)（无相互作用），因此不能指望把它构造成非平凡理论；
  - 路径积分的一般定义，以及微扰级数与真实理论的关系。
- **可以先做的部分：** 把重整化微扰论当作形式幂级数，把格点理论当作有限维积分。两者都不必等连续极限。
- **最快路径：** 微扰 QFT 与格点先行 → 复核并压缩 Yang–Mills 证明 → 抽出可复用的重整化群库。

### 4.5 统计物理与凝聚态
- **已完成：** [Ising 模型库](https://github.com/phasetr/ising-model)覆盖 Glimm–Jaffe 第 17–18 章，无 sorry、无自加公理。OpenAI 的 Lean 结果含[三维连续粒子系统的一级相变](https://github.com/openai/math/blob/main/lean/docs/228.md)与[稀薄硬球气体的基态 Bose–Einstein 凝聚](https://github.com/openai/math/blob/main/lean/docs/267.md)。
- **谨慎对待：** 有论文称[精确求解三维 Ising 模型并用 Lean 验证了主定理](https://arxiv.org/abs/2612.31314)，2026-12-18 才发布，未见独立审查。
- **论文和 Lean 的范围可能不同：** 二维 Anderson 局域化论文声称纯点谱，而 [Lean 只证了谱集合](https://github.com/openai/math/blob/main/lean/docs/261.md)。Bloch 定律一族只形式化了[量子 Heisenberg 铁磁体的自发磁化](https://github.com/openai/math/blob/main/lean/docs/271.md)，Haldane 间隙在[目录](https://github.com/openai/math/blob/main/CONTENTS.md)中没有 Lean 链接。
- **差距：** Physlib 核心的统计力学约 2,900 行、凝聚态约 2,200 行（实测），L1 尚不完整；平均场、重整化群、超导等 L2 内容基本空白。
- **最快路径：** 系综与热力学极限公共库 → 格点模型 → 能带与响应理论。

### 4.6 流体与动理学
- **已完成：** OpenAI 先证明[带外力的三维 Navier–Stokes 爆破和无外力 Euler 爆破](https://github.com/openai/NavierStokesAndEuler)（约 64.1 万行，实测），2026-12-28 又发布[无外力情形](https://github.com/openai/math/blob/main/lean/docs/388.md)。另有[二维 Galerkin 弱解](https://arxiv.org/abs/2609.33033)、[Landau 阻尼](https://arxiv.org/abs/2609.16801)、[Vlasov 平均场极限](https://arxiv.org/abs/2607.08986)。
- **争议：** 有论文指出首版[至少一条引理的 Lean 估计弱于论文原文](https://arxiv.org/abs/2610.08144)（多用一阶导数）。所以 Lean 检查通过，不等于论文的文字证明也正确。
- **差距：** Physlib 核心的流体部分仅 1,361 行（实测）。湍流封闭模型属于 (b)/(c)。未找到完整验证的工业 CFD 求解器。
- **最快路径：** 抽出 Sobolev 空间与抛物方程公共库 → 教科书精确解与稳定性 → 带误差界的数值格式。

### 4.7 物理化学、热力学与动力学
- **已完成：** [Langmuir 与 BET 吸附](https://arxiv.org/abs/2210.12150)（Lean 3）、[量纲分析](https://arxiv.org/abs/2509.13142)、[等温反应器可达性](https://arxiv.org/abs/2509.01130)（KeYmaera X）。反应网络框架 [Ripple 约 76.8 万行](https://arxiv.org/abs/2607.13531)，含 Kurtz 平均场定理，并修复了已发表证明的漏洞；它属于计算理论，不代表一般动力学已覆盖。
- **ChemLean 的警示：** 智能体报告 480 处前提缺口；41 个"已认证"关系中，有 2 个的主声明其实没有表达所称内容；审阅时间中位数仅 4 分钟。
- **差距：** 定律较短，(a) 层 L1 在技术上不难，但没有经独立审阅的统一库。
- **最快路径：** 先统一热力学势、单位和参考态 → 相平衡与反应平衡 → 速率理论；每条须附独立化学家审阅和数值反例测试。

### 4.8 量子化学与计算化学程序
- **已完成：** [LeanLJ](https://arxiv.org/abs/2505.09095) 验证了周期边界下的 Lennard-Jones 能量，并与 NIST 基准一致；但证明针对实数，执行用浮点数。[XCVerifier](https://arxiv.org/abs/2408.05316) 检查 DFT 泛函的精确条件：31 组中 13 组得到验证或反例，7 组部分验证，11 组超时，SCAN 全部超时。它使用求解器，不是证明助手。
- **差距：** 未找到 Hartree–Fock、Kohn–Sham 或耦合簇的端到端验证实现，也未找到 Hohenberg–Kohn 定理的完成项目。L1–L3 都低。
- **瓶颈：** 浮点误差、特殊函数、迭代收敛性、大型遗留代码。
- **最快路径：** 不重写整套软件，而是先做带证书的积分、特征值和能量上下界检查器 → 小型参考实现 → 关键内核替换。

### 4.9 材料
- **已完成：** Physlib 有晶体、Bravais 格、布里渊区、点群与紧束缚模型，多数在 Alpha。
- **差距：** 未找到 230 个空间群分类的完成证明。相图、缺陷、力学性能大多依赖经验模型，只能做"给定模型下的推导"。
- **最快路径：** 空间群分类（有限、判定明确，适合 AI）→ 能带对称性 → 弹性与扩散方程 → 数据带不确定度区间。

## 5. L1–L4 差距汇总（定性判断，为本文估计）

| 子领域 | L1 本科 | L2 研究生教材 | L3 全部成果 | L4 默认验证 |
|---|---|---|---|---|
| 力学/电磁 | 部分 | 低 | 极低 | 无 |
| 相对论 | 狭义较好，广义部分 | 低 | 个别前沿点 | 无 |
| 量子信息 | 较高 | 中 | 低但增长快 | 已有试点 |
| 量子力学（无穷维） | 部分 | 低 | 极低 | 无 |
| QFT | 不适用 | 低 | 个别突破；部分须等数学 | 无 |
| 统计/凝聚态 | 部分 | 低 | 个别前沿点 | 少量试点 |
| 流体/动理学 | 低 | 低 | 个别前沿点 | 少量试点 |
| 物理化学 | 低至部分 | 极低 | 极低 | 无 |
| 量子化学程序 | 极低 | 极低 | 极低 | 无 |
| 材料 | 低 | 极低 | 极低 | 无 |

## 6. 已测得的成本与速度

| 项目 | 规模 | 时间 / 成本 |
|---|---|---|
| [Vlasov–Maxwell–Landau](https://arxiv.org/abs/2603.15929) | 1 万余行 | 1 人监督 10 天，200 美元 |
| [Vlasov 平均场](https://arxiv.org/abs/2607.08986) | 299 个声明 | 约 1 个月，订阅 200 美元/月 |
| [De Giorgi–Nash–Moser](https://github.com/scottnarmstrong/DeGiorgi) | 约 5.6 万行 | 约两周 |
| [FormalPhysics](https://arxiv.org/abs/2604.23002) | 200 题 | 1 位专家、一个月内、约 50 美元 |
| [VOQC](https://arxiv.org/abs/1912.02250)（2020，人工） | 约 7,200 行 | 大部分优化在四个月内实现并验证 |

这些数字不含前期训练、专家时间和独立审阅，且都是选定的成功案例，**不能线性外推到整个学科**。

## 7. 最快总路径与时间判断

1. **先定清单：** 为每个子领域写 L1/L2 定理清单，标明 (a)/(b)/(c)。这是目前最缺的一环，没有它就算不出完成率。
2. **补公共底座：** 无界算符、Sobolev 空间、洛伦兹几何、热力学极限、单位、区间与浮点误差。
3. **AI 批量生成，分级入库：** 先进 Alpha，再审入核心库；顶层陈述与定义由两名领域专家独立核对。
4. **复核并压缩百万行级证明：** 抽出可复用引理，用第二个检查器重放。
5. **推进 L4：** 新理论论文附 Lean 陈述，新计算论文附误差证书。量子算法先行。

时间（**本文假设，不是来源数据**；前提是 AI 产能保持 2026 年水平且审阅有专人投入）：物理 L1 约 1–2 年；化学 L1 约 2–3 年；主要 L2 约 3–7 年，取决于审阅人力。L3 无法给出可信日期：旧文献的假设常常不完整，部分内容还须等数学突破，经验部分永远不在 100% 之内。

## 8. 未找到与不确定

- **未找到**（通过网页搜索、arXiv 与 GitHub 检索）：物理或化学的权威 L1 覆盖率清单；端到端验证的 DFT/Hartree–Fock 程序；230 空间群的完成证明；Penrose 奇点定理；Navier–Stokes 项目的官方成本明细。搜索摘要提到其 Lean 化用了 17 小时，但原页面无法访问，**未核实**。
- **没有重新编译** 任何仓库；"无 sorry、无自加公理"来自源码扫描或项目自报。
- Yang–Mills 评估小组的 Douglas、Jaffe 等人是领域专家，但本次未读到评估原件。其 1,147 页自然语言手稿据报道尚未公开，仅见于搜索摘要，**未核实**。媒体称 OpenAI 认为结果也覆盖 QCD；但公开仓库只陈述纯规范理论，**未核实**。
- OpenAI 2026-12-28 与 12-30 的结果发布仅数日，应视为"机器检查通过（自报），社区审查未完成"。该目录此前[撤回过 3 篇稿件](https://github.com/openai/math/blob/main/history.md)，且仓库自述约 42% 的主要结果已形式化。
- 同名提醒：LeanPhysBench 论文中的 "PhysLib" 与社区库 Physlib 不是同一个项目。
