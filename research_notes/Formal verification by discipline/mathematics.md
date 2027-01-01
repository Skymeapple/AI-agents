# 数学：离 100% 形式化验证还有多远

检索日 2027-01-01。层级：L1 本科核心；L2 研究生教材与标准参考书；L3 全部已发表结果；L4 新结果随出随验。

标注“实测”的数字，是我浅克隆公开仓库后自己数的，口径是文件数和含注释的物理行数。我**没有**重新编译任何一个大型证明，所以“完成”指仓库或论文的声明，加上文中写明的核查。

## 一、结论

1. **费马大定理和黎曼猜想都已有通过 Lean 内核检查的证明。** 有限单群分类也已放出完整的 Lean 证明，但没有查到外部独立重建的一手记录。“著名大定理太难、验证不了”已不是主要障碍。
2. **L1 在 Mathlib 里约完成 70%。** [本科清单](https://raw.githubusercontent.com/leanprover-community/mathlib4/master/docs/undergrad.yaml) 566 条中，399 条指向 Lean 声明，37 条只是外部网页链接，130 条空白。“436 条非空”的说法把这 37 条网页链接也算成了完成。清单更新滞后，真实覆盖高于 70%。
3. **L2 可以成书地推进，难点是“忠实”而不是“证明”。** Meta 处理 26 本教材，[完成 2,855/4,007 条（71.3%）](https://arxiv.org/pdf/2605.29955)。Stacks Project 声称[覆盖所有可形式化的标签](https://raw.githubusercontent.com/AxiomMath/stacks/main/README.md)，但实测经人工审阅的部分只有约 3.7 万行，占 1,843 万行的 0.2%。
4. **L3 约完成 0.5%。** DeepMind 的 [Formal Papers](https://github.com/google-deepmind/formal-papers) 实测收录 24,835 篇作品，分母取 [zbMATH 约 490 万篇](https://arxiv.org/pdf/2410.06948)。两边的学科范围不完全相同，这只是数量级。
5. **瓶颈已经转移**：从“写证明”变成“确认定义和命题说的就是原意”，以及把上亿行各自为政的代码合并成可复用的库。

## 二、边界：100% 指什么

- **可证明**：相对公理和定义的全部定理、算法正确性、误差界。数学几乎整体属于这一类，是各学科里边界最宽的。
- **可形式化但不可证**：公理的选择、开放猜想（只能写出命题）、以未证定理为前提的条件结果。由哥德尔不完备定理，不存在能判定一切命题的完备系统。因此“100%”只能指**已有证明的结果**，不能指所有真命题。
- **不可证**：定义是否抓住了直觉概念、结果是否重要、统计模型是否符合现实。

## 三、已有的库

| 库 | 系统 | 规模（实测，除非注明） |
|---|---|---|
| [Mathlib](https://github.com/leanprover-community/mathlib4) | Lean 4 | 240 万行，8,811 个文件 |
| [Archive of Formal Proofs](https://github.com/isabelle-prover/mirror-afp-devel) | Isabelle | 654 万行，1,079 个条目目录（含计算机科学） |
| [set.mm](https://github.com/metamath/set.mm) | Metamath | 48,734 条证明语句 |
| [HOL Light](https://github.com/jrh13/hol-light) | HOL Light | 205 万行（含非数学内容） |
| [MathComp](https://github.com/math-comp/math-comp) | Rocq | 15 万行 |
| Mizar MML | Mizar | [57,897 条定理](https://arxiv.org/pdf/2303.06686)（版本 1147，2023 年论文，较旧） |
| [Tau Ceti](https://github.com/TauCetiProject/TauCeti) | Lean，由 AI 编写 | 2,605 万行 |
| [PaperLib](https://github.com/google-deepmind/formal-papers) | Lean，由 AI 编写 | 3,913 万行 |

横向基准：

- Wiedijk 的“100 定理”在 Mathlib 的[跟踪文件](https://raw.githubusercontent.com/leanprover-community/mathlib4/master/docs/100.yaml)里已 100 条全有 Lean 证明或链接，最后的费马大定理链接到 Anthropic 的仓库。
- [1000+ 定理清单](https://raw.githubusercontent.com/leanprover-community/mathlib4/master/docs/1000.yaml) 1,199 条中，252 条有 Lean 证明（223 条为声明，29 条为外部链接），1 条仅有命题，946 条空白。这份清单同样滞后：四色定理早在 Rocq 中完成，在这里仍是空白。

## 四、地标证明

| 结果 | 状态 | 规模与投入 |
|---|---|---|
| [四色定理](https://github.com/coq-community/fourcolor)（Rocq） | 完成 | — |
| [Feit–Thompson](https://github.com/math-comp/odd-order)（Rocq） | 完成；2026-07 另有 [Lean 版](https://github.com/yawara/odd-order) | [约 15 万行，6 年](https://arxiv.org/pdf/2608.10894) |
| [Kepler 猜想](https://github.com/flyspeck/flyspeck)（HOL Light 为主） | 2014 完成 | [约 50 万行，约 20 人年](https://arxiv.org/pdf/2608.10894) |
| [液体张量实验](https://github.com/leanprover-community/lean-liquid) | 2022 完成 | [约 9 万行，约 18 个月](https://arxiv.org/pdf/2608.10894) |
| [球面外翻](https://github.com/leanprover-community/sphere-eversion) | 2022 完成 | — |
| [PFR 猜想](https://github.com/teorth/pfr) | 主定理及推广均已证 | — |
| [素数定理](https://github.com/AlexKontorovich/PrimeNumberTheoremAnd) | 完成，内容已并入 Mathlib 与 Tau Ceti | [强形式约 2.5 万行，三周](https://github.com/math-inc/strongpnt) |
| [Carleson 定理](https://github.com/fpvandoorn/carleson) | 连续函数情形完成；该仓库的 L^p 版仍含 `sorry` | — |
| [8 维与 24 维球堆积](https://github.com/math-inc/Sphere-Packing-Lean) | 完成 | 约 18 万行；AI 收尾 8 维用 5 天，24 维约 2 周 |
| [费马大定理（Anthropic）](https://github.com/anthropics/fermats-last-theorem) | 完成；只用三条标准公理，两个内核通过 | [1,300 万行，11 天，约 60 亿输出 token](https://www.anthropic.com/research/formalizing-fermats-last-theorem) |
| [费马大定理（帝国理工）](https://github.com/ImperialCollegeLondon/FLT) | 进行中，资助到 2029-09 | — |
| [庞加莱猜想](https://arxiv.org/pdf/2610.08329) | 完成 | 约 320 万行；主阶段两周多，约 2.5 万美元，另有数月准备 |
| [几何化猜想](https://arxiv.org/pdf/2610.13897) | 论文称完成，无额外公理 | — |
| [三维 Kakeya](https://github.com/project-numina/kakeya-3d) | 完成；主库以一个假设为前提，由另一团队的证明消去 | [约 65 万行](https://arxiv.org/pdf/2610.33860) |
| [有限单群分类（Axiom）](https://github.com/AxiomMath/cfsg) | 仓库声明完成；未找到外部重建的一手记录 | 实测 4,266 万行 |
| [黎曼猜想（Alpöge 与 Claude）](https://arxiv.org/pdf/2612.08225) | 内核通过；Lean FRO 与 Mathlib Initiative 已联合确认形式正确 | 1,737 万行；可读版约 30 万行，人工审计只完成 3/803 个单元 |
| [Beal 猜想（OpenAI）](https://github.com/openai/math/blob/main/lean/docs/385.md) | 有 Lean 证明，但走的路线与论文不同 | — |
| [纳维–斯托克斯爆破、广义黎曼假设（OpenAI）](https://github.com/openai/math) | 2026-12-31 刚发布，仓库称有 Lean 证明；其目录自标审查状态为 `unchecked` | **先当作待核查** |

## 五、分领域

### 1. 代数、数论、代数几何（最成熟）

- **已完成**：Mathlib 投入最多的方向之一；费马大定理、有限单群分类、Stacks Project 见上文。
- **差距**：L1 缺口小，线性代数、群论、环论三组共 160 条，缺 20 条，多为例子与标准形。L2 在 Meta 的教材里参差不齐：数论一 79.9%，代数几何一 60.2%，李群 40.0%（[表 1](https://arxiv.org/pdf/2605.29955)）。
- **瓶颈**：定义层级深，一处定义出错会波及上层全部结果；自动生成的代码冗长。
- **最快路径**：人工审定 Stacks 的核心定义 → 把 StacksFrontier 分批移入 StacksCore → 再接论文。

### 2. 分析、偏微分方程、概率（L1 的主要缺口）

- **已完成**：测度论、强大数定律在 Mathlib；Carleson、Kakeya 见上文；AFP 有遍历论、拉普拉斯变换、常微分方程矩阵方法等条目。
- **差距**：本科清单的空白集中在这里：多元微积分 41 条中空 24 条，分布理论 39 条中空 25 条，单复变 28 条中空 12 条。部分已经过时，例如 Mathlib 已有[拉格朗日乘子](https://github.com/leanprover-community/mathlib4/blob/master/Mathlib/Analysis/Calculus/LagrangeMultipliers.lean)与[分布的定义](https://github.com/leanprover-community/mathlib4/blob/master/Mathlib/Analysis/Distribution/Distribution.lean)，后者自称命题还很少。L2：PDE 导论 81.9%，概率论 84.0%。
- **瓶颈**：函数空间、正则性和各类估计的通用接口不足。
- **最快路径**：常微分方程与多元微积分 → 分布与 Sobolev 空间 → PDE 教材 → 论文。

### 3. 几何与拓扑（2026 年进步最快）

- **已完成**：球面外翻、庞加莱、几何化。[量子拓扑“黄金库”](https://www.anthropic.com/research/tools-for-a-golden-library)自称含 385 个地标定理、24,957 个定义、约 7,700 万行。
- **差距**：L1 的仿射与欧氏几何 29 条，只有 14 条有声明，是老式初等几何没人做，不是做不到。L2：代数拓扑 64.3%，流形几何 55.6%。
- **瓶颈**：当代概念大多不在 Mathlib 中。仅为写出配边假设的命题，就先写了 15,661 行。
- **最快路径**：先定义、后定理；按子领域各建一个审定过的定义库，再批量证明。

### 4. 组合、逻辑、范畴论（最适合 L4）

- **已完成**：四色、PFR；一本[500 余页的代数组合教材](https://arxiv.org/pdf/2604.03071)的 340 个目标定理与定义全部完成；哥德尔两条不完备定理有 [Lean 证明](https://github.com/FormalizedFormalLogic/Foundation)。
- **差距**：L1 无单独统计。L2 仍不均匀：布尔函数分析 40.7%，概率方法 51.9%。
- **瓶颈**：大规模计算型证明的检查成本；集合论的强公理需要单独约定。
- **最快路径**：命题短、依赖浅，可以最先要求“投稿附形式证明”。

### 5. 数值分析、优化、统计（L1 最薄弱，L2 与 L3 有样板）

- **已完成**：[20 篇优化论文](https://arxiv.org/pdf/2611.26272)全部编译通过，共 110,910 行；[Bandit Algorithms 教材](https://arxiv.org/pdf/2608.28433) 15.1 万行，用 13 天；高维统计 89.0%。
- **差距**：本科清单的数值分析 36 条里，34 条空白。其中[Gershgorin 定理](https://github.com/leanprover-community/mathlib4/blob/master/Mathlib/LinearAlgebra/Matrix/Gershgorin.lean)其实已有。一本[常微分方程数值教材](https://arxiv.org/pdf/2606.14000)175 条中只完整证明 84 条（48.0%），Runge–Kutta 一章最差。
- **边界**：能证的是收敛阶、误差界、估计量性质；模型是否符合数据不可证。
- **瓶颈**：浮点语义、矩阵算法与实分析之间缺少统一接口。
- **最快路径**：矩阵分解与迭代法 → 常微分方程离散 → 优化 → 统计渐近理论。

## 六、成本与错误率

| 项目 | 实测成本 |
|---|---|
| [代数组合教材](https://arxiv.org/pdf/2604.03071) | 约 10 万美元，即每页约 200 美元；一周，13 万行 |
| [Hochster 定理](https://arxiv.org/pdf/2612.40714) | AI 967 美元、30.2 小时；人工约 840 小时，约 1 万美元 |
| [庞加莱猜想](https://arxiv.org/pdf/2610.08329) | 约 2.5 万美元 |
| [MIP\*=RE 的核心定理](https://arxiv.org/pdf/2609.19814) | 63 天，126,367 行，301 亿 token；仅部分计费，已报 10,181.77 美元 |
| [20 篇优化论文](https://arxiv.org/pdf/2611.26272) | 平均约 1.1 亿 token 一篇（由表 1 自算） |

编译通过不等于忠实：

- 上述 20 篇论文首轮有 [21/494 条不忠实](https://arxiv.org/pdf/2611.26272)，全部发生在零 `sorry` 的代码里。
- 对六个外部 AI 库抽查 13,605 条，[约 1% 有严重错误](https://www.anthropic.com/research/tools-for-a-golden-library)。这是工具判定，作者说明未经人工确认；评测方自己也在做同类的库。
- 更早的一次审计更悲观：三个系统中有 [18% 至 42% 的命题与原文不同](https://arxiv.org/pdf/2606.14000)。口径是模型打分，不能与上一条直接相比。
- 内核本身也出过漏洞：2026 年一份[假的考拉兹猜想反证](https://arxiv.org/pdf/2612.15466)曾利用它通过检查。所以需要多个独立内核。

## 七、L1 到 L4：差距与时间

时间均为**我的推断**（assumed），不是来源给出的数字。

| 层 | 现状 | 最快时间 | 依据与前提 |
|---|---|---|---|
| L1 | 399/566（其中 3 条只指向文件）；缺的 167 条已在 [`undergrad-lean`](../../research/undergrad-lean/README.md) 机检补齐，未经人审 | 证明数周，人工审定并合并 3 至 12 个月 | 教材级证明已能按周完成，限制在审阅 |
| L2 | 26 本样本 71.3%；Stacks 声称全覆盖 | 机器证明 1 至 2 年；人工审定 3 至 5 年以上 | Stacks 的人工审阅部分只有 0.2% |
| L3 | 约 0.5% | 乐观 2 至 5 年得到机器检查版；全部人工确认没有可信时间表 | 见下方估算 |
| L4 | 2026 年作品已收 4,855 篇；zbMATH 年增约 12 万条，约合 4%（分子含计算机科学等，偏高） | 1 至 3 年可成为部分方向的惯例 | 需要期刊与 arXiv 采用，是制度问题 |

**L3 粗算**（假设每篇 20 页，成本不随领域变化）：按每页 200 美元，490 万篇约 200 亿美元；按每篇 1,000 美元，约 50 亿美元。一年做完需要每天约 1.3 万篇。旧文献的扫描、版权和证明缺口没有计入。

Anthropic 一位合作数学家[希望一年内](https://www.anthropic.com/research/tools-for-a-golden-library)自动形式化全部已知数学。这是愿望，不是有排期的计划。

**Formal Papers 的附加条件**：实测 24,835 篇中只有 214 篇（0.9%）依赖额外公理，也就是以未证的大定理为前提。但 24,830 篇的审查状态是“仅由 AI 审阅”，仓库自己写明“预计会有错误”。来源也偏新：约 91% 是 2021 年及以后的作品，并受开放许可证限制。

## 八、建议顺序

1. 清理本科清单，补齐数值分析、多元微积分、分布理论。
2. 把人力集中到**定义和命题**的审定，每个子领域一份签字的定义库；证明交给机器。
3. 合并 Mathlib、Tau Ceti、PaperLib、ATLAS、Stacks 之间的重复定义。
4. 每个重要结果要求：标准公理、comparator 比对命题、至少两个独立内核。
5. 让新论文随附形式证明，先堵住增量，再按引用量回补旧文献。

## 九、未找到与不确定

- **未找到**：形式化全部数学文献的正式成本估算。查过 arXiv 与网页检索；[Mayeux 的文章](https://arxiv.org/pdf/2606.03835)提出该基准并引用 MathSciNet 450 万条，但没有给成本。
- **未找到**：费马大定理、有限单群分类的美元成本。
- **未核实**：有限单群分类“24 天完成”“尚无外部独立重建”，只见于检索摘要，原网站无法访问。
- **未核实**：Hironaka 奇点消解的 450 万行 Lean 证明，只见于博客摘要。
- **不确定**：OpenAI 2026 年 12 月的成果。其仓库含 821 篇手稿，[约 42% 的主要结果有形式化](https://github.com/openai/math)；2026-10-07 曾因符号错误[撤回 3 篇](https://github.com/openai/math/blob/main/history.md)。未形式化的部分不应计入“已验证”。
- **行数不能当进度**：AI 生成的代码冗长，黎曼猜想的证明从 1,737 万行改写后约为 30 万行。
- Mizar 与 AFP 官网在本环境无法访问，AFP 数据来自其 GitHub 镜像。
