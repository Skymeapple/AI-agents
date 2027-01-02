# 经济、法律、语言学、哲学与社会科学：离“100% 形式化验证”还有多远

检索日期 2027-01-01。“100%”只对定理、推导、算法和“是否符合某份规约”有意义。模型假设是否成立、法条应当怎么读、规范是否正当，都不是证明能回答的问题。

## 结论

1. **经济理论的经典结果大体已有机器证明，缺的是教材级连贯覆盖。** Arrow、Gibbard–Satterthwaite、VCG、Myerson、Nash 存在性、minimax 都已在证明助手里完成；一般均衡的*存在性*未找到。
2. **瓶颈已经从“写证明”转到“核对命题”。** 一个经济学论文形式化库列出 [40 篇，其中 37 篇标为已形式化](https://raw.githubusercontent.com/nikhgarg/AppliedModelingLib/main/docs/PAPER_STATUS.md)，但同一张表里人工审阅过的命题合计只有 3/647（本文按表加总）。
3. **智能合约最接近工程化。** 智能体已为 [35 份真实生产合约](https://arxiv.org/pdf/2607.26306)的字节码写出 Lean 精化证明；最复杂的 9 份，每份证明用时 6 至 35 小时。
4. **法律只有“算得出来的部分”能验证。** 税表、福利金、计票规则可以做到“程序符合选定的解读”，不能做到“解读正确”。
5. **语言学和哲学的 L3“全部成果”没有意义。** 大部分成果不是定理。能做的是把理论写清楚，检查其推论是否一致。

## 三类内容的边界

| | (a) 可证明 | (b) 可形式化，不可证明 | (c) 原则上不可证明 |
|---|---|---|---|
| 经济、金融 | 不可能性定理、均衡存在、定价公式、渐近分布 | 理性、独立性、无套利、扩散过程等假设 | 弹性和参数的真实值、识别假设在数据中是否成立 |
| 法律 | 计算结果、条文结构一致、程序符合选定解读 | 规则、例外和优先级的编码 | “合理”“必要”的含义、解读孰对、规则是否公正 |
| 语言学 | 语法形式系统的性质、解析器正确性、理论间蕴涵 | 某语言的语法片段、语义公设 | 母语者判断、某理论是否描述了真实语言 |
| 哲学 | 结论是否由公理推出、公理是否一致 | 公理与定义本身 | 公理是否为真、规范性主张是否成立 |
| 社会科学 | 投票和席位分配规则的性质、计票程序 | 空间投票等模型 | 因果事实、制度优劣、选票是否真实反映意愿 |

## 1 社会选择、博弈论、拍卖与机制设计

**已完成**

- Isabelle：[Arrow 与 Gibbard–Satterthwaite](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/master/metadata/entries/ArrowImpossibilityGS.toml)（2008）、[Sen 悖论与 May 定理](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/master/metadata/entries/SenSocialChoice.toml)、[组合 VCG 拍卖并导出 Scala 代码](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/master/metadata/entries/Vickrey_Clarke_Groves.toml)（证明的是良定义、分配合法、价格非负）、[混合策略 Nash 均衡存在](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/master/metadata/entries/Nash_Equilibrium.toml)（2026-05）、[第一福利定理](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/master/metadata/entries/First_Welfare_Theorem.toml)。AFP 的“博弈与经济”主题下有 23 个条目（本文统计，含并发理论等交叉条目）。
- HOARe2：[VCG 激励相容性的首个形式化验证](https://arxiv.org/pdf/1502.04052)，以及贝叶斯激励相容的通用归约。
- Lean：[Scarf → Brouwer → Nash，4,768 行](https://arxiv.org/pdf/2607.05987)；[vNM 效用定理](https://arxiv.org/pdf/2506.07066)。
- Lean 库一，[EconCSLib（Bei 等）](https://arxiv.org/pdf/2606.16144)：超过 40,000 行、1,300 条定理，含 Arrow、Gibbard–Satterthwaite、VCG、Myerson 最优拍卖、minimax、稳定匹配，不加公理。
- Lean 库二，[Garg 的同名库](https://arxiv.org/pdf/2606.13306)（现名 AppliedModelingLib）：逐篇形式化论文，2026 年 7 月为 20 篇完整、4 篇部分，共 986,391 行。两个库互不相同，不要混为一谈。
- Axiom 与合作者用 Lean 完成 [Aumann 一致性定理](https://raw.githubusercontent.com/AxiomMath/AgreeToDisagree/main/README.md)，证明由 AxiomProver 生成、人工清理。

**差距**

| 级别 | 状况 |
|---|---|
| L1 | 博弈论、社会选择、拍卖的核心定理大体齐全。消费者理论、比较静态、动态规划、宏观模型没有找到成体系的库 |
| L2 | 分散。没有找到对标准研究生微观教材（如 Mas-Colell）的逐章覆盖；Arrow–Debreu 均衡存在性未找到 |
| L3 | 已做的是几十篇论文，相对整个文献可忽略；总量没有可靠分母，不给百分比 |
| L4 | 有作者形式化自己的论文，但不是期刊要求 |

**瓶颈**：命题忠实度；两个同名库定义不统一；用到的凸分析、对应的不动点、测度论要先补。

**最快路径**：(1) 统一偏好、策略、机制的定义；(2) 从 Brouwer 推 Kakutani，再做均衡存在性；(3) 按教材目录补齐 L1、L2；(4) 让作者审阅自己论文的命题，投稿时附 Lean 文件。

纯 AI 审稿还不能替代这条路：[Toda 用四篇有错的论文测试](https://arxiv.org/pdf/2606.05383)，没有模型能在缺少大量人工引导时找出真正的错误。

## 2 计量经济学与统计

**已完成**

- [实值独立同分布的中心极限定理已并入 Mathlib](https://raw.githubusercontent.com/RemyDegenne/CLT/master/README.md)。网上仍有旧页面说它依赖未证的 Prokhorov 定理，已过时。
- [统计学习理论与经验过程](https://arxiv.org/pdf/2602.02285)：约 30,000 行，约 500 小时有人监督的开发。
- [渐近统计理论](https://arxiv.org/pdf/2606.20642)：约 80,700 行，覆盖参数与半参数模型的渐近分布和效率。这是最靠近计量经济学核心的成果。
- [Causalean](https://arxiv.org/pdf/2607.22511)：8,179 条机器检查的定义和定理；[仓库列出](https://raw.githubusercontent.com/Jiyuan-Tan/CausalSmith/main/README.md)后门、前门、工具变量、双重差分和 LATE 的识别。
- [KAPPA](https://arxiv.org/pdf/2610.35596) 逐步核查统计论文证明。三篇已发表论文的已知错误全部定位到正确步骤。

**边界**：能证明“若排他性约束成立，则该估计量识别 LATE”。排他性约束在数据里是否成立，不能证明。

**差距**：L1 的概率与大样本基础接近可用。L2 还缺时间序列、GMM、面板和自助法的统一覆盖（未找到完整库）。L3、L4 只有试点。数值软件是否符合公式是另一项工作，未找到验证过的主流计量软件包。

**最快路径**：(1) 在渐近理论库上实例化 OLS、IV、GMM；(2) 接上 Causalean 的识别结果，形成“识别 + 推断”的完整链条；(3) 用 KAPPA 类工具做投稿前检查；(4) 最后验证软件实现。

## 3 数理金融与智能合约

**数理金融**

- [MathFin（Lean）](https://arxiv.org/pdf/2606.01356)：论文 2026-11 版记录 804 条结果，766 条完整证明，约 158,000 行，无 `sorry`，含 Itô 公式、Girsanov 和 Black–Scholes。[仓库现已记 1,691 条、1,654 条完整](https://raw.githubusercontent.com/formal-applied-math/formal-mathfin/main/README.md)（作者自报，本文未重新编译）。
- 资产定价基本定理：[论文 11 月版](https://arxiv.org/pdf/2606.28990)写明多期 Dalang–Morton–Willinger 定理依赖一个未证步骤；仓库当前说明称多期和连续时间均已覆盖。以最新提交为准，但需独立复核。
- 更早的工作：[Cox–Ross–Rubinstein 定价（Isabelle）](https://arxiv.org/pdf/1807.09873)；[双边拍卖撮合（Coq）](https://arxiv.org/pdf/2104.08437)导出可执行程序，并用真实交易所数据检查违规；[后续版本](https://arxiv.org/pdf/2412.08624)处理一千万笔订单只需几分钟。

**智能合约**

| 路线 | 保证什么 | 仍需信任 |
|---|---|---|
| [EquiVM（Lean）](https://arxiv.org/pdf/2607.26306) | 字节码精化高层规约，含 Safe、Morpho、Compound、Uniswap 核心合约 | EVM 语义、规约；部分计算用 `native_decide`，因此还要信任 Lean 编译器 |
| [Verity（Lean）](https://raw.githubusercontent.com/lfglabs-dev/verity/main/README.md) | 编译器从 DSL 到 Yul 的证明，0 公理 | Yul 到字节码由 `solc` 完成，不在证明内 |
| [K / KEVM](https://raw.githubusercontent.com/runtimeverification/verified-smart-contracts/master/README.md) | 逐合约验证，含以太坊 2.0 存款合约 | EVM 语义、K、Z3 |
| [Certora Prover](https://raw.githubusercontent.com/Certora/CertoraProver/master/README.md) | 用 SMT 检查性质 | 据 [EquiVM 论文](https://arxiv.org/pdf/2607.26306)：循环只展开到上界，反编译器、条件生成器和求解器均需信任 |

**差距**：L1 完成。L2（头部协议）已证明可行，没有证据表明已是行业常态。L3 未找到“已验证占全部部署或锁仓额”的可靠比例。L4 未达到。规约写漏，证明就不起作用：据搜索摘要，Balancer V2 在 2025 年 11 月被盗，其验证过的性质没有约束舍入方向；原始报告页面在本环境无法打开，此条标为未核实。价格预言机、治理和市场行为属于假设，不在证明之内。

**最快路径**：(1) 为代币、借贷、兑换写公开的标准规约，把舍入方向和守恒写进去；(2) 由智能体补字节码证明；(3) 升级时重跑证明，[修复一次不到两小时，原证明要十八小时](https://arxiv.org/pdf/2607.26306)；(4) 证明成为上线门槛。

## 4 法律

**已完成**

- 1986 年的《英国国籍法》逻辑程序是起点，只找到搜索摘要，原文未能打开。
- [Catala](https://arxiv.org/pdf/2103.03198)：把法条写成可执行规约，核心编译步骤在 F★ 中证明，并查出法国家庭补助官方实现的一处错误。注意，证明的是编译步骤，不是整部法律。
- 法国住房补助是[当时最大的真实 Catala 代码库，19,655 行（含法条文本）](https://arxiv.org/pdf/2410.18212)。CUTECat 在 7 小时 CPU 内生成 186,390 个测试，查出一处规则冲突，主管部门没有给出解释，冲突因此无法在技术上消除。
- 法国所得税：[Mlang](https://arxiv.org/pdf/2011.07966) 反推 9 万余行 M 代码的语义，在 Coq 中证明类型安全，并 100% 通过旧系统测试集。这是与旧程序一致，不是与税法一致。
- 美国个人税表：[Law and Order](https://arxiv.org/pdf/2610.02792) 生成超过 10,000 行 Lean，在 51 份留出申报表上 100% 正确。这是**测试**，程序用浮点数，不是“符合税法”的证明。
- 本仓库的[欧盟法案结构编码](../../research/eu-law-lean/README.md)：117,328 部法案，每部一条内核检查的定理；4,443 部共有 4,714 项检查不通过。它只检查编号、引用和日期，义务、条件、例外一概没有编码，抽取器也未验证。
- 规范推理：[LogiKEy](https://arxiv.org/pdf/1903.10187) 把道义逻辑嵌入高阶逻辑，便于更换逻辑做比较。

**边界**：[九个大模型各自形式化十条欧盟条款](https://arxiv.org/pdf/2605.25186)，即便结构大体对齐，结论仍在许多个案上不一致。分歧来自解读，再强的证明器也不能裁决。实际做法是列出分歧案例，交给有权解释的机关。

**差距**

| 级别 | 状况 |
|---|---|
| L1 | 单条规则和玩具法典：已可做 |
| L2 | 计算型法律（税、福利、期限）：有大型样本，仍是逐个项目；端到端“法条 → 代码”证明不存在，也不可能完全存在 |
| L3 | 结构层可覆盖全部法案，本仓库已示范；语义层远未开始，其中开放性条款不可能完成 |
| L4 | 需要立法时同步发布机器可读规则。搜索摘要称法国家庭补助局 2026 年 6 月选定 Catala 用于后续项目；官方页面未能打开，未核实，也未见已投产的证据 |

**最快路径**：(1) 先做税表、补助金和期限；(2) 用精确小数和日期，不用浮点数；(3) 每处解读写成有署名的显式假设；(4) 用 SAT 枚举不同解读的分歧案例；(5) 立法机关把规则、测试和条文一起公布。

## 5 语言学

**已完成**

- [Linglib](https://raw.githubusercontent.com/hawkrobe/linglib/main/README.md)（Lean）覆盖语义、句法、语用、形态、音系。2027-01-01 的快照约 645,700 行、23,600 条 theorem/lemma，文本检索没有发现用作证明占位的 `sorry` 或 `axiom` 声明（本文统计，未编译）。项目自己说明多数代码由 AI 协助写成，仍需讨论。
- [Formal Atlas](https://arxiv.org/pdf/2611.19509)（Rocq）形式化 Montague PTQ 和 Gallin 系统，并与动态语义、类型论语义比较。作者承认最初编码错了两条原文规则，这正是忠实度问题的例子。
- 语法与解析：[Earley 解析器（Isabelle）](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/master/metadata/entries/Earley_Parser.toml)已验证正确；[上下文无关语言基础库](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/master/metadata/entries/Context_Free_Grammar.toml)于 2025 年加入。
- [GF](https://raw.githubusercontent.com/GrammaticalFramework/gf-core/master/README.md) 是基于类型论的多语言语法工程，本身不是经过证明的系统。

**差距**：形式语言理论的 L1 基本可得。形式语义学的 L2 正在快速铺开，但缺领域专家审阅。“整门自然语言”的语法没有完成标准，L3、L4 不适用。神经网络解析器的准确率是经验指标。

**最快路径**：(1) 专家审阅 Linglib 的核心定义；(2) 从 PTQ、广义量词等有明确原文的片段做起；(3) 把语料判断当数据输入，不写成公理；(4) 用同一组例句比较竞争理论。

## 6 哲学

**已完成**

- Gödel 本体论论证：[Scott 版（Isabelle，2013）](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/master/metadata/entries/GoedelGod.toml)、[Benzmüller 与 Scott 的 2025 年数据集](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/master/metadata/entries/Notes_On_Goedels_Ontological_Argument.toml)。2026 年[移植到 Lean 4](https://arxiv.org/pdf/2609.26806)：30 个理论、548 条语句对应一致，并确认 Scott 版只需对称框架（KB）。早先的自动证明还发现 Gödel 1970 年原始公理不一致。
- 计算形而上学：[PLM](https://arxiv.org/pdf/1711.06542) 的机械化发现一个已知悖论会在抽象对象理论中重现；后续 [AOT](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/master/metadata/entries/AOT.toml) 验证了 Frege 定理的重建。
- 伦理学：[Gewirth 的一般一致性原则（Isabelle）](https://raw.githubusercontent.com/isabelle-prover/mirror-afp-devel/master/metadata/entries/GewirthPGCProof.toml)。
- AFP 的“哲学方面”主题下有 16 个条目（本文统计）。

**边界**：证明的是“这些公理推出必然存在”，不是“上帝存在”。同一结论换一套公理就会改变，例如是否出现模态坍塌。道义逻辑能检查规范是否冲突，不能证明规范应当被遵守。

**差距**：L1 的逻辑系统元理论大体可得；L2 只有少数名篇；L3 无意义。**最快路径**：(1) 选论证结构清楚的文本；(2) 公理逐条标注出处；(3) 自动检查一致性、反例和多余前提；(4) 由哲学家评价公理。

## 7 社会学与政治学：投票、席位分配、选举软件

**已完成**

- [阿拉斯加排序复选制（Lean，2026-10）](https://arxiv.org/pdf/2610.36494)：验证计票程序，处理 115 场竞选；发现 10 场共 75 条选票记录的计法与作者对法规的解读不同，胜者不变。
- [Dafny 计票库](https://arxiv.org/pdf/2512.21084)：计分、即时复选、Borda、STV，已提取代码搭建网络投票服务。
- [Lean 投票理论](https://arxiv.org/pdf/2110.08453)：具体投票方法的性质，支持增减候选人和选民。
- 席位分配：[Apportionmentlib](https://raw.githubusercontent.com/mdbrnowski/apportionmentlib/main/README.md) 已证 Balinski–Young 不可能定理；D'Hondt 法仍在进行，最大余额法尚未开始。

**差距**：投票理论的 L1 大体可得。L2（在用的计票规则）只有个别辖区。L3 没有证据表明现役选举系统普遍经过验证。风险限制审计的机器证明未找到。扫描、身份核验、保管链和选民意图在证明之外。社会学的经验理论未找到形式化库，中位选民定理也未找到。

**最快路径**：(1) 从公开逐票记录的辖区做起；(2) 把法规歧义列成选项，请选举机关书面确认；(3) 用已验证程序平行复算；(4) 补风险限制审计与席位分配；(5) 写入采购要求。

## 8 已测得的成本

| 工作 | 实测 | 换算与限制 |
|---|---|---|
| [经济学论文形式化](https://arxiv.org/pdf/2606.13306) | 前 13 篇加约 5 篇进行中，按牌价约 16,000 美元 | 每篇约 900 至 1,200 美元（本文换算）；每篇约耗一个最高档账号一周额度 |
| [KAPPA 核查统计论文](https://arxiv.org/pdf/2610.35596) | 每次首轮 71 至 171 分钟，9.85 至 65.24 美元 | 长论文只核查选定结果 |
| [EquiVM 合约证明](https://arxiv.org/pdf/2607.26306) | 9 份合约共 8,229 行编译源码，每份 6 至 35 小时 | 全部评估在一个计费月内用两个每月 200 美元的账号完成；属补贴价 |
| [统计学习理论](https://arxiv.org/pdf/2602.02285) | 约 30,000 行，约 500 小时 | 人工监督时间 |
| [美国 IRS Direct File](https://arxiv.org/pdf/2610.02792) | 1,600 万美元、两年以上 | 该论文引用的官方数据；是普通软件开发，仅作对照 |

这些成本只含写证明，不含领域专家审阅命题。**时间判断（本文推断，无直接来源）**：经济理论、统计和头部合约的可证明核心，受限于审阅人手而非算力，可以年计；法律语义层受限于机构解释和立法流程，没有依据给出完成日期。

## 9 未找到与不确定

- 未找到：一般均衡存在性、中位选民定理、风险限制审计的机器证明；标准微观教材的逐章形式化；已验证的主流计量软件；经验证合约占比。检索方式：网络搜索加 arXiv、GitHub、AFP 元数据；未找到不等于不存在。
- 页面被网络策略阻挡，仅见搜索摘要：澳大利亚国立大学的 Coq STV 与 Schulze 计票、Belenios（EasyCrypt）、瑞士邮政协议（Tamarin）、LeVer（ACL 2026）、Balancer 事后报告、Catala 在法国家庭补助局的采用。CSV 中标为 `unverified`。
- 所有行数、定理数和“无 `sorry`”均为作者自报，或本文对仓库文本的统计；没有重新编译任何项目。
- AI 生成的大库行数膨胀明显，行数不宜用来比较覆盖度。
