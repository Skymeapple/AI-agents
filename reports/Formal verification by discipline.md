# 各学科实现 100% 形式化验证：已完成什么、还差多少、最快怎么做

截至 2027-01-01。分组笔记、项目清单（210 个）和估算脚本在 [`research_notes/Formal verification by discipline/`](../research_notes/Formal%20verification%20by%20discipline/)。

## 一页结论

1. **“100%”只对可证明的部分有意义。** 定理、推导、算法，以及系统是否符合规约，可以证明。自然定律是否为真、药是否有效、法条该怎么解释，不能证明，只能写成假设。
2. **写证明已不是主要障碍。** 2026 年，费马大定理、庞加莱猜想、黎曼猜想都有了通过 Lean 内核检查的证明，软件验证也做到了编译后的机器码。
3. **主要障碍是确认“写下来的命题就是原来的意思”。** 20 篇优化论文全部编译通过，专家仍在 494 条陈述里查出 [21 条不忠实](https://arxiv.org/abs/2611.26272)。libsignal 项目也明确说瓶颈已[从证明转到规约](https://arxiv.org/abs/2612.26424)。
4. **数学离目标最近，但全部文献只做了约 0.5%。** 本科清单在 Mathlib 中至少完成 70%，缺的 167 条已在[本仓库补齐证明](../research/undergrad-lean/README.md)，命题尚未经人审；论文级约 2.5 万篇，对约 490 万篇。更大的 [“1000+ 定理”清单](../research/thousand-lean/README.md)（1199 条）里，Mathlib 有 949 条没有记录证明；本仓库已补完整 200 条、部分 10 条，余下的约 370 条据 AI 初步判断要先建立大型理论，短期做不完。
5. **数学的最快时间取决于谁来审：**

| “完成”的定义（全部已发表数学） | 中位情形 | 每次只变一个输入时的范围 |
|---|---|---|
| 机器检查，命题只由 AI 审 | 约 3 年 | 2.5–5.5 年 |
| 再由人审每篇的主定理和关键定义 | 约 10 年 | 3–37 年 |
| 人审每一条陈述 | 约 76 年 | 11–303 年 |

   第一行与 Lean 社区七位专家“[三年内，可能更快](https://xenaproject.wordpress.com/2026/10/16/how-to-formalize-all-of-mathematics/)，大部分数学可以形式化”的判断相符。想在 3 年内做到第二行，中位假设下约需 6,100 名半职审查者；Mathlib 目前有 65 名。
6. **其他学科还缺“完成清单”。** 物理、化学、生物、工程、经济都没有找到公认的应证定理列表，算不出完成率。本仓库自拟了一份 84 条的核心定理清单并[全部机检](../research/discipline-lean/README.md)（83 条在这里证明，1 条 Mathlib 已有）。清单由我选定，不代表这些学科的 L1 已经完成；命题也未经人审。

这些年数是条件推算，不是预测。20 个输入中有 14 个是我的假设，见[第四节](#四时间是怎么算的)。

## 一、口径

| 层 | 学科知识 | 软硬件系统 |
|---|---|---|
| L1 | 本科核心 | 教科书算法 |
| L2 | 研究生教材、标准参考书 | 实际在用的关键部件（内核、编译器、TLS） |
| L3 | 全部已发表成果 | 全部已部署系统 |
| L4 | 新成果发表时就附证明 | 默认带证明交付 |

有三条界限，再多算力也越不过去：

- **不完备与不可判定。** 没有一个系统能判定所有命题，所以目标只能是“已有证明的成果全部机检”，不是“所有真命题”。
- **命题是否忠实。** 内核只检查证明是否推出写下的命题，不检查命题是否写对。
- **信任根。** 内核、硬件模型和公理总要信任。2026 年有一份[假的考拉兹猜想反证](https://arxiv.org/pdf/2612.15466)曾利用内核漏洞通过检查，所以重要结果需要多个独立检查器。

## 二、逐学科差距

“高、中、低”是根据笔记中证据作出的定性判断，只有写出数字的格子有计量依据。时间均为我的判断，前提是 AI 能力不低于 2026 年底，并且有专人审查。

| 学科 | L1 | L2 | L3 | 最大缺口 | 可证明部分的最快时间 |
|---|---|---|---|---|---|
| [数学](../research_notes/Formal%20verification%20by%20discipline/mathematics.md) | Mathlib ≥70%（399/566）；缺口已在本仓库机检补齐，待人审 | 中到高；26 本教材样本为 71% | 约 0.5% | 人工审查；把补齐的部分并入 Mathlib | L1 3–12 个月；L2 约 2 年；L3 见上表 |
| [计算机](../research_notes/Formal%20verification%20by%20discipline/computer_science.md) | 高，但未补齐；自拟核心清单 10 条已机检（[清单](../research/discipline-lean/README.md)），待人审 | 密码学最接近；其他只有单个样板 | 极低 | 规约、设备与并发模型 | L2 约 2.5 年；L3 无可信日期 |
| [物理](../research_notes/Formal%20verification%20by%20discipline/physics_chemistry.md) | 中；量子信息最好；自拟核心清单 15 条已机检（[清单](../research/discipline-lean/README.md)），待人审 | 低 | 个别前沿点 | 无清单；无界算符等公共底座 | L1 1–2 年；主要 L2 3–7 年 |
| [化学与材料](../research_notes/Formal%20verification%20by%20discipline/physics_chemistry.md) | 低；自拟核心清单 8 条已机检（[清单](../research/discipline-lean/README.md)），待人审 | 极低 | 极低 | 未找到端到端验证的量子化学程序 | L1 2–3 年 |
| [生物](../research_notes/Formal%20verification%20by%20discipline/life_earth.md) | 低；自拟核心清单 12 条已机检（[清单](../research/discipline-lean/README.md)），待人审 | 极低 | 极低 | 无公认清单；已有成果中未找到群体遗传等基础定理，本仓库补了一部分 | L1 1–2 年；L2 3–7 年 |
| [医学](../research_notes/Formal%20verification%20by%20discipline/life_earth.md) | 中（器械逻辑、试验统计）；自拟核心清单 5 条已机检（[清单](../research/discipline-lean/README.md)），待人审 | 低 | 未见公开证据 | 在售器械固件无公开的完整证明 | 单个开源控制内核数月至 1 年 |
| [地球与气候](../research_notes/Formal%20verification%20by%20discipline/life_earth.md) | 低；自拟核心清单 7 条已机检（[清单](../research/discipline-lean/README.md)），待人审 | 个别参数化方案 | 极低 | 未找到经验证的动力框架 | 浅水方程求解器 1–3 年；完整模式无日期 |
| [工程与控制](../research_notes/Formal%20verification%20by%20discipline/engineering.md) | 中；自拟核心清单 9 条已机检（[清单](../research/discipline-lean/README.md)），待人审 | 轨道、航空已部署，多为演绎验证或抽象解释 | 低 | 建筑规范、CAD 内核未找到先例 | 关键部件可逐个做；整体无日期 |
| [经济与金融](../research_notes/Formal%20verification%20by%20discipline/social_humanities.md) | 高（博弈、社会选择、拍卖）；自拟核心清单 14 条已机检（[清单](../research/discipline-lean/README.md)），待人审 | 低；智能合约例外 | 几十篇论文 | 计量方法库；均衡存在性此前未找到，本仓库证了纯交换经济的情形 | 理论核心以年计 |
| [法律](../research_notes/Formal%20verification%20by%20discipline/social_humanities.md) | 中；法律与语言合计 4 条已机检（[清单](../research/discipline-lean/README.md)），待人审 | 税务等计算型条款有样本 | 只有结构层可覆盖 | “法条到代码”的忠实性不可证明 | 无日期 |
| [语言学、哲学、社会科学](../research_notes/Formal%20verification%20by%20discipline/social_humanities.md) | 形式语言、逻辑、投票理论较好 | 少数名篇、个别辖区 | 不适用 | 多数成果不是定理 | 不适用 |

## 三、已完成的关键工作

### 数学

| 成果 | 状态 | 投入 |
|---|---|---|
| [费马大定理](https://www.anthropic.com/research/formalizing-fermats-last-theorem) | 完成，只用标准公理（项目方自述，Buzzard 已查看并认可） | 1,300 万行，11 天 |
| [庞加莱猜想](https://arxiv.org/abs/2610.08329) | 完成 | 主阶段两周多，约 2.5 万美元，此前另有准备期 |
| [黎曼猜想](https://arxiv.org/abs/2612.08225) | 内核通过，Lean FRO 与 Mathlib Initiative 确认形式正确；**结构化人工审计只完成 3/803 个单元**；有人质疑中间定义空洞，独立审计认为这不影响最终定理成立 | 原稿 1,737 万行 |
| [有限单群分类](https://github.com/AxiomMath/cfsg) | 仓库声明完成；未找到外部重建记录 | 约 4,266 万行（自计） |
| [Stacks Project](https://github.com/AxiomMath/stacks) | 声称覆盖全部可形式化的条目；经人审阅的部分只占行数的 0.2%（自计） | 1,843 万行 |
| [Formal Papers](https://github.com/google-deepmind/formal-papers) | 24,835 篇（自计，独立复数一致），几乎全部只由 AI 审过；仓库写明“预计会有错误” | 未公布 |

2014 年以前的四色定理、Feit–Thompson 和 Kepler 猜想，以及 Mathlib、AFP、Mizar、Metamath 等库的规模，见[数学笔记](../research_notes/Formal%20verification%20by%20discipline/mathematics.md)。

**行数不是进度。** Lean 社区专家认为费马大定理那份代码“[可能没有多少持续价值](https://xenaproject.wordpress.com/2026/10/16/how-to-formalize-all-of-mathematics/)”，因为别人难以在它上面继续做。黎曼猜想的证明重写后，从 1,737 万行降到约 30 万行。

### 软件与硬件

| 成果 | 证明了什么 | 投入 |
|---|---|---|
| seL4、CompCert（人工时代） | 内核、C 编译器的功能正确性 | [11 人年、6 人年](https://arxiv.org/abs/2612.26424)（seL4 另有 20 人年的说法） |
| [libsignal 机器码](https://arxiv.org/abs/2612.26424) | 关键安全性质 | 约 20 人周，400 万行 |
| [xv6 内核](https://arxiv.org/abs/2609.04043) | 6,657 行代码的安全性，不含活性 | 102 天，订阅费不到 3,000 美元，另加云主机 |
| [123 个开源库](https://www.anthropic.com/research/formal-verification) | 239 个入口在输入小于 64 MB 时不崩溃，带若干假设 | 几周，约 1.8 亿行 |

### 其他学科

- **物理：** OpenAI 的四维 Yang–Mills 构造，专家组认为它证明了满足 Wightman 公理的理论可以构造，但[没有证明质量间隙](https://arxiv.org/abs/2612.06189)。
- **化学：** ChemLean 收录 [125 个理论](https://arxiv.org/abs/2612.24774)，共 3.7 万行。审查中位时间只有 4 分钟，仍有两个已通过认证的关系包指错了主声明。
- **生物：** Ripple 无 `sorry`、无额外公理，[勘误](https://raw.githubusercontent.com/zinan-huang/Ripple/main/paper/ERRATA.md)却承认关键谓词对每个实数都成立，等于没有约束。
- **轨道：** 巴黎地铁 14 号线有 [11 万多行 B 模型](https://arxiv.org/pdf/2005.07190)，厂商称证明完成后未再发现缺陷。
- **法律：** 本仓库的 [eu-law-lean](../research/eu-law-lean/README.md) 检查了 117,328 部欧盟法案的结构，不涉及法条含义。

## 四、时间是怎么算的

时间 = 启动期 + max（生成证明，人工审查，必须先后完成的基础库）。三者并行，最慢的决定工期。输入和来源在 [`inputs.csv`](../research_notes/Formal%20verification%20by%20discipline/inputs.csv)，运行 `python estimate.py` 可重现。

| 目标 | 生成 | 人工审查 | 基础库 | 中位总时间 | 决定因素 |
|---|---|---|---|---|---|
| 数学 L2（约 1,000 本） | 0.1 年 | 0.1 年 | 1.5 年 | 2.0 年 | 基础库的先后依赖 |
| 数学 L3，不经人审 | 2.3 年 | — | 2.0 年 | 2.8 年 | 生成费用 |
| 数学 L3，审主定理 | 2.3 年 | 9.2 年 | 2.0 年 | 9.7 年 | 人工审查 |
| 数学 L3，逐条审 | 2.3 年 | 75.6 年 | 2.0 年 | 76.1 年 | 人工审查 |
| 系统 L2（约 200 个部件） | 未计 | 2.0 年 | 1.0 年 | 2.5 年 | 写规约的人 |

**费用**（按当前价，中位）：数学 L2 约 3,000 万美元，L3 约 47 亿美元。后者按每篇 967 美元算，这是[一个定理的实测](https://arxiv.org/abs/2612.40714)；另有一组经济学论文折合[每篇约 900–1,200 美元](https://arxiv.org/pdf/2606.13306)。

**用的时候请注意：**

- 影响最大的是审查者人数和每条审查时间，两者都没有可靠的实测数据。
- 乐观或悲观地同时改变所有输入，数学 L3 审主定理的结果会从 1 年变到 400 多年，没有参考意义，所以上文只列单输入范围。
- 生成费用假设每 8 个月减半。若完全停止下降，中位预算下光是生成 L3 证明就要约 9.5 年。
- 没有计入旧文献的扫描、版权，以及原文本身有错的情况。

**外部预测**

- 软件方面，Theorem 估计每年投入 1 亿美元，到 [2027 年底可验证 nixpkgs 95% 的机器码](https://theorem.dev/blog/verified-software-stack/)。这是厂商推算，假设速度每两个月翻倍，只覆盖内存安全、不崩溃、不挂起等通用性质。
- 一位数学家[希望一年内](https://www.anthropic.com/research/tools-for-a-golden-library)自动形式化全部已知数学。这是愿望，没有排期。

## 五、最快路径

核心思路：让机器写全部证明，把人的时间只花在定义、主定理和规约上。

**0–3 个月：定标准**

1. 每个学科列出 L1、L2 定理清单，逐条标明可证明、作为假设、不可证明。数学部分已先做：Mathlib 本科清单缺的 167 条，146 条在[本仓库](../research/undergrad-lean/README.md)证明，21 条发现 Mathlib 已有。其他学科先做了一份 [84 条的自拟清单](../research/discipline-lean/README.md)，还需要各学科的专家增删认可。
2. 统一验收门槛：无 `sorry`；只用标准公理，或列出全部假设；用 comparator 比对命题；两个独立内核复核。
3. 实测每条陈述的人工审查时间和漏检率。这是上面估算里最关键、也最缺的数据。

**3–12 个月：补底座**

4. 按依赖顺序建审定过的定义库：常微分方程、分布与 Sobolev 空间、数值分析、无界算符。物理、工程、气候都要用。
5. 系统方面先固定公共语义（Arm、x86、RISC-V、Linux），再验证被大量软件依赖的共享库。
6. 合并 Mathlib、Tau Ceti、PaperLib、Stacks 的重复定义。

**12–36 个月：铺量**

7. 批量形式化教材，再按引用量处理论文。
8. AI 交叉审全部陈述，人审主定理和定义，其余抽查。
9. 新论文投稿附形式证明，先堵住增量。组合、优化、理论计算机和量子算法最适合先试。

**三年后仍然剩下的：** 人工确认旧文献、全部已部署软件，以及所有经验性和解释性内容。最后一类永远不会被“证明”。

### 里程碑与改变判断的信号

| 里程碑 | 建议的达标标准（阈值是我的提议） |
|---|---|
| L1 数学完成 | 本科清单 566 条全部指向声明（已做到，见 [`undergrad-lean`](../research/undergrad-lean/README.md)），并经人审（未做） |
| 审查可扩展 | 双人独立审查的漏检率低于 1%，每条中位不超过 15 分钟 |
| L2 可信 | 随机抽 1,000 条教材陈述，严重错误不超过 0.5% |
| L4 启动 | 至少一家主流期刊把附带形式证明列为常规流程 |

- **会更快：** AI 审查在盲测中达到专家水平，或审查者增加到数千人。目前最好的模型判断命题是否对应，准确率为 [82.7%](https://arxiv.org/abs/2611.30361)，还不够。
- **会更慢：** 黎曼猜想这类大证明在人工审计中查出命题有误；证明成本不再下降；Mathlib 的待审队列继续变长。Mathlib Initiative 第一年的[审查提速目标没有达到](https://mathlib-initiative.org/roadmap/)。

## 六、这份报告没有做到的

- **本科清单的补齐只经过内核检查和 AI 审查。** 没有数学家确认命题忠实于原条目；部分条目只覆盖常见情形，限制写在登记表的备注里。
- **84 条跨学科定理证明的是“模型成立则结论成立”。** 模型是否符合现实不在证明范围内；清单是自拟的，命题只经过 AI 审查，没有各学科专家看过。
- **没有重新编译任何大型证明。** “完成”指论文或仓库的声明，加上文中写明的第三方核查。标“自计”的是数文件或行数得到的。
- 本报告正文的主要数字核对过原文或原仓库；部分规模数字由分组检索从仓库计得。项目清单中有 7 条标为 `unverified`、6 条标为 `secondary`，不支撑主结论。
- MAP 项目（据称目标是 3 万本书、400 万篇论文）的网站当天停用，没有采用它的数字。AFP 官网未能打开，改用 GitHub 镜像。
- “未找到”只表示按笔记所述方法没有检索到。英文资料为主，企业内部工作基本看不到。
- OpenAI 2026-12-31 发布的纳维–斯托克斯和广义黎曼假设成果，其目录自标为 `unchecked`，按待核查处理。
