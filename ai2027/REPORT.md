# 2026 年 AI 在各学科、行业、领域的发展速度与 2027 年影响预测

数据截至 2027 年 1 月 1 日。范围是全球，重点对照中国和美国。

**利益关系说明**：本报告由 Anthropic 开发的 Claude 模型撰写。Anthropic 是文中被分析的公司之一，报告所用能力指数在 2026 年底的公开最高分也来自该公司的一款模型。涉及 Anthropic 的判断，请对照原始来源阅读。

## 一页摘要

**结论：2026 年跑得最快的是模型能力和资本投入，企业采用也在提速但基数仍低，可测量的成效明显落后。2027 年最可能的情形是前三项继续上升、成效缓慢显现，最大的风险在融资和电力，不在技术停滞。**

| 维度 | 2026 年的变化 | 2027 年预测 | 依据强度 |
|---|---|---|---|
| 能力 | 公开可用的美国最强模型，Epoch 能力指数从 157.24 升到 176.46，增 19.2 点，前一年增 16.2 点 | 年底 196（186–206） | 实测序列，区间为假定 |
| 学科 | 核心期刊中 AI 论文占比从 8.39% 升到 9.66%，增幅由 1.78 收窄到 1.27 个百分点 | 11.4%（10.2%–13.3%） | 实测，方法经回测 |
| 采用 | 美国企业使用率从 17.3% 升到 24.7%，下半年比上半年快；欧盟从 20.0% 升到 32.5% | 美国年底 32.9%（28.8%–36.9%） | 官方统计，区间为假定 |
| 投入 | 四大云厂商资本开支指引约 7,200–7,400 亿美元，2025 年约 4,100 亿 | 合计达到 1 万亿美元的概率 68%（初版 72%） | 公司指引加判断 |
| 成效 | 认为 AI 对利润有任何影响的受访企业比例为 37%，上年 39%；美国劳动生产率同比 2.4% | AI 对美国生产率增速贡献 0.39 个百分点（0.22–0.62） | 输入全部为假定，把握低 |

括号内为 10%–90% 区间。

**六个最重要的判断**

1. **学科之间在换挡。** 计算机科学的 AI 论文占比接近平台期（43.1% → 43.6%），增长转到人文艺术、社会科学、地球与环境、化学与材料。26 个学科中有 16 个的增幅比上年大，其中 13 个换一套检索词仍然成立。
2. **能核对答案的领域最先被改变。** 数学出现了可由机器检查的重大证明，天气预报的误差已经下降。需要实物实验、临床结局或主观判断的领域，进展慢得多。
3. **采用在扩散，成效仍浅。** 大企业规模化使用智能体的比例从 27% 升到 40%，小企业停在 22%。调查里的利润影响没有上升。
4. **中美差距没有明显缩小。** 按能力指数，中国最强模型落后美国约 8.3 个月，与一年前的 8.5 个月相近。中国的优势在开源模型的使用量、论文数量和机器人部署。
5. **就业冲击集中在入口。** 总体就业看不出明显影响，高暴露职业的年轻人就业缺口则从 15% 扩大到 19%。
6. **2027 年的关键约束是钱、电和监管。** 我们给“受阻”情景 28% 的概率（初版 25%），高于“加速”情景的 14%。

全部 38 条可判定的 2027 年预测见[第七部分](#七2027-年可检验预测清单)。

## 12 月刷新：改了什么，为什么

**38 条预测中改了 10 条，5 条上调、5 条下调，其余 28 条不变。** 总的方向是：芯片需求更稳，落地更难。芯片和存储的概率上调；云厂商投资、自动驾驶、人形机器人和对华芯片销售的概率下调；“受阻”情景上调 3 个百分点。

| 预测 | 原概率 | 新概率 | 变化（百分点） | 改动类型 | 原因 |
|---|---|---|---|---|---|
| 英伟达对华收入 ≥10 亿（c38） | 25% | 10% | ↓ 15 | 12 月新信息 | 出口管制法案 12 月 21 日在国会通过，特朗普 27 日表示不签字但会让它生效，预计 1 月 1 日前后成为法律，我们尚未查到生效确认（[CNBC](https://www.cnbc.com/2026/12/27/trump-chip-export-control-bill.html)）。法案收紧对华先进芯片出口。英伟达停售 H200 初版已经计入，它还表示不再为后续型号申请许可（[Yahoo Finance](https://finance.yahoo.com/markets/stocks/articles/nvidia-not-pursuing-licenses-h200-090552645.html)）。H200 仍可申请许可，所以没有降到接近零。 |
| 英伟达季度收入 ≥1,500 亿（c26） | 75% | 86% | ↑ 11 | 12 月新信息，加初版漏掉的证据 | 美光 12 月 17 日说 2027 年 HBM 已全部订出，DRAM 供不应求会延续到 2028 年（[美光电话会摘要](https://finance.yahoo.com/markets/stocks/articles/micron-technology-inc-q1-2027-133000669.html)）。初版还漏掉了英伟达 11 月 18 日把下一财年增长展望从 70% 上调到 75%（[Zacks](https://www.zacks.com/stock/news/3031845/nvidia-q3-earnings-call-details-higher-growth-outlook)），按此推算，平均每季总收入约 1,850 亿美元，离门槛较远。扣分项是新出口限制，杰富瑞估计可能影响 440 亿美元收入（[Yahoo Finance，引杰富瑞](https://finance.yahoo.com/markets/stocks/articles/44-billion-nvidia-data-center-151248458.html)）。 |
| 全球半导体 ≥2.3 万亿（c27） | 58% | 68% | ↑ 10 | 12 月新信息 | 美光的供需判断（[美光电话会摘要](https://finance.yahoo.com/markets/stocks/articles/micron-technology-inc-q1-2027-133000669.html)）支持存储价格在 2027 年维持高位。WSTS 预测约 2.6 万亿美元（[WSTS; history SIA/WSTS](https://www.dqindia.com/semiconductors/global-semiconductor-market-more-than-doubles-to-18t-in-2026-projected-to-reach-26t-in-2027-12859593)），连公开唱反调的一家也给出 2.33 万亿（[24/7 Wall St](https://247wallst.com/technology-3/2026/12/08/semiconductor-growth-in-2027-wont-meet-wsts-forecast-of-44-1/)），仍在门槛之上。 |
| 人形机器人 ≥10 万台（c33） | 38% | 30% | ↓ 8 | 12 月新信息 | 跟踪机构 SAG 在 12 月版报告中把 2027 年出货预测下调 32%，理由是商业化慢、模型能力不足、监管和中国出口管制（[Humanoid MegaHub，引 SAG](https://www.humanoidmegahub.com/news/2027-and-2028-humanoid-robot-forecasts)）。IDC 和 Counterpoint 的计数高于 SAG，因此只下调 8 个百分点。 |
| Waymo ≥150 万单/周（c31） | 52% | 44% | ↓ 8 | 12 月新信息，加初版漏掉的证据 | Waymo 从 11 月起暂停全国高速路段载客，到 12 月下旬仍没有恢复日期，相关召回涉及 4,488 辆车（[Robotaxi Atlas](https://www.robotaxiatlas.com/waymo-freeways/)）。初版只计入了年底未达 100 万单，没有计入高速停运。 |
| 纳指 100 回撤 ≥30%（c29） | 14% | 20% | ↑ 6 | 12 月新信息，加初版漏掉的证据 | 12 月 30 日指数比 10 月 6 日的纪录低约 12%（[History of Market](https://historyofmarket.com/nasdaq/years/2026/)），从这里再跌约 21% 就触及门槛，初版没有算进这段已有跌幅。美联储 12 月加息到 4.00%–4.25%，并预示 2027 年继续加息（[嘉信理财](https://www.schwab.com/learn/story/fomc-meeting)）。判定标准同时写明：高点包括 2026 年 10 月的纪录。 |
| 中国通过人工智能法（c36） | 52% | 57% | ↑ 5 | 12 月新信息 | 草案 12 月 28 日初审后，31 日即公开征求意见（[科技日报](https://www.stdaily.com/web/gdxw/2027-01/01/content_639523.html)），程序没有停顿。截止日期和二审时间尚未查到，所以只小幅上调。 |
| 美国联邦法优先于州法（c35） | 10% | 6% | ↓ 4 | 12 月新信息 | 年底会期没有通过优先条款：国防授权法案陷入停滞（[Townhall](https://townhall.com/news/frank-camp/2026/12/20/after-ndaa-stalls-senate-unanimously-passes-fast-tracked-ai-security-package-n2688399)），12 月的文本中也检索不到暂停或优先于州 AI 法的条文（[Lobbied](https://lobbied.org/provisions/state-ai-moratorium)）。 |
| 至少一家下调指引（c25） | 33% | 37% | ↑ 4 | 12 月新信息 | 彭博行业研究下调了微软、亚马逊和新型算力云的开支预测；对后者给出的理由是融资、审批和施工受限，不是需求不足（[Blockspace，引彭博行业研究](https://blockspace.media/insight/bloomberg-cuts-neocloud-capex-forecast/)）。分析师预计这几家中多数 2027 年自由现金流为负（[24/7 Wall St，引 Visible Alpha](https://247wallst.com/investing/2026/12/31/big-techs-1-2-trillion-spending-bill-for-2027-beats-the-rest-of-the-sp-500-put-together/)），利率又在上升（[嘉信理财](https://www.schwab.com/learn/story/fomc-meeting)）。 |
| 四大云厂商 ≥1 万亿（c24） | 72% | 68% | ↓ 4 | 12 月新信息 | 12 月底的分析师共识拆开看，Alphabet 3,570 亿、亚马逊 3,190 亿、微软 1,890 亿、Meta 1,640 亿美元，合计约 1.03 万亿（[24/7 Wall St，引 Visible Alpha](https://247wallst.com/investing/2026/12/31/big-techs-1-2-trillion-spending-bill-for-2027-beats-the-rest-of-the-sp-500-put-together/)），只略高于门槛。初版参照的 1.2 万亿还包含第五家公司。彭博行业研究 12 月 7 日又下调了微软和亚马逊的预测（[Blockspace，引彭博行业研究](https://blockspace.media/insight/bloomberg-cuts-neocloud-capex-forecast/)）。 |

**情景概率的变化**

| 情景 | 原概率 | 新概率 | 变化（百分点） | 原因 |
|---|---|---|---|---|
| 基准 | 60% | 58% | ↓ 2 | 两端之间的部分相应收窄。 |
| 加速 | 15% | 14% | ↓ 1 | 没有出现支持成效提速的新证据，融资条件变紧。 |
| 受阻 | 25% | 28% | ↑ 3 | 美国最大区域电网 PJM 12 月 16 日警告，2027 年夏季部分地区可能需要受控停电，并希望先削减数据中心用电（[T&D World](https://www.tdworld.com/policy/news/55426460/reliability-crossroads-pjm-warns-load-shedding-risks-from-data-centers-could-emerge-in-2027-13-state-ferc-complaint-seeks-grid-control)）。美联储加息并预示继续加息（[嘉信理财](https://www.schwab.com/learn/story/fomc-meeting)）。霍尔木兹海峡仍只部分通航（[Straits.live](https://straits.live/)）。 |

**看过 12 月的信息、但没有改的**

| 预测 | 12 月的情况 | 为什么不改 |
|---|---|---|
| 美国前沿能力指数（c1、c2） | OpenAI 12 月 21 日发布 GPT-Ada，能力指数 177.67 | 仅限受邀客户使用，不计入“公开可用”；公开最高分 176.46 已是初版的起点 |
| 中美能力差距（c3） | DeepSeek、Qwen 在 12 月发布中小型新模型 | 没有超过中国原有最高分，已反映在 8.3 个月的差距里 |
| METR 时间跨度、Remote Labor Index（c4、c5） | 没有 12 月的新读数 | METR 最近一次更新是 11 月 20 日，Remote Labor Index 最近一次是 11 月 |
| 黎曼猜想证明（c6、c7） | 多篇论文继续拆解黎曼猜想证明 | 形式验证仍成立，人类可读版本的审阅没有完成，两边都不足以移动概率 |
| 美国企业 AI 使用率（c13、c14） | 普查局最新一期仍是 11 月 30 日起的两周 | 今天重新下载核对，没有更新的数据 |
| 就业影响（c21、c22） | 耶鲁 12 月更新仍未看到总体就业影响 | 初版已计入；斯坦福没有新读数 |
| AI 归因裁员（c23） | 挑战者公司尚未发布 12 月数据 | 11 月数据初版已计入 |
| 前沿实验室年化收入 ≥1,500 亿（c28） | 没有新的公司披露数字 | Anthropic 最新披露仍是 10 月底的 810 亿美元；有分析认为假期会压低年底年化值（[Yahoo Finance，引 SemiAnalysis](https://finance.yahoo.com/technology/ai/articles/anthropic-end-run-rate-takes-050041706.html)），不宜当作放缓或加速的证据 |
| 欧盟高风险义务如期适用（c34） | 没有查到再次推迟的正式提议 | 多数配套标准仍未完成，初版已按此打折 |

c10、c11、c16、c18、c19、c30、c32 也做了检索，没有找到足以改变判断的 12 月新信息。其余未列出的预测（如 c12、c20、c37）没有专门检索，只是沿用初版，它们大多要等 2027 年的年度或季度数据才会有新证据。

**怎么读这次修订**

- 初版数据同样截至 2027 年 1 月 1 日，已经用了一部分 12 月数据，例如普查局、欧盟统计局、CNNIC 和年底能力指数。这次只处理初版没有计入的信息，所以改动不大。
- 摘要里的定量区间没有变，因为它们依赖的能力指数和普查局数据没有更新的读数。
- 新旧概率都是我们的判断。这次新增的来源只读到搜索摘要，没有读到原文，在数据文件里都标了 `needs_review`。
- 下一个重要节点是 1 月底到 2 月初的四家云厂商财报，会直接检验 c24 和 c25。

## 一、方法与证据等级

**四个维度分开看。** “AI 发展速度”没有单一数字。能力是模型能做什么，采用是谁在用，投入是花了多少钱，成效是结果有没有变好。四项的走势不同，合成一个总分会掩盖最重要的信息。

**证据分三级**，与本仓库其他部分一致：

- **实测**：我们直接从原始数据计算，包括 [OpenAlex](https://api.openalex.org/works) 论文计数、[arXiv](https://export.arxiv.org/api/query) 论文计数、[美国普查局 BTOS](https://www.census.gov/hfp/btos/downloads/)、[欧盟统计局](https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/isoc_eb_ain2?format=JSON&geo=EU27_2020&unit=PC_ENT&indic_is=E_AI_TANY)和 [Epoch 能力指数](https://epoch.ai/data/eci_scores.csv) 数据文件。
- **有来源**：引用他人公布的数字，每条附链接。
- **假定**：我们的判断，包括全部预测概率、情景概率和生产率模型的输入。

**最重要的局限：多数外部数字只读到搜索结果中的摘要，没有打开原文。** 它们在 [`data/evidence.yaml`](data/evidence.yaml) 中标为 `needs_review`。进入摘要和预测的 32 组关键数字另做了一轮独立复核：25 组确认，4 组更正，3 组来源相互矛盾，矛盾处在正文写明。

**学科占比怎么算。** 标题或摘要中出现 AI 相关词组的论文，除以该学科全部论文。每年只取 1–9 月，只统计核心期刊。这样处理是因为 2026 年 OpenAlex 大量收录了 Zenodo 上的文档，同期从约 2.4 万件增到 43.4 万件，直接计数会失真。检索词兼顾新旧两代说法。只用旧词会把“机器学习”改称“大语言模型”误读成下降。论文数量衡量的是关注度，不等于科学进展。

**预测方法怎么选。** 用五种简单规则回放历史，逐年预测下一年，按 2025 年及以前的误差选出一种，再用没有参与挑选的 2026 年检验。选中的是“重复上一年的增量”，2026 年平均误差约 5%，优于“维持不变”（约 23%）和“同速增长”（约 9%）。它给出的 80% 区间历史上实际覆盖了 78%。

![学科占比](figures/disciplines.svg)

## 二、速度总览

评级含义：**加速**是 2026 年（或最新一年）的增量大于前一年，且有数据或多个来源支持；**上升**是有增长，但没有足够数据判断是否更快；**放缓**是仍在增长而增量变小；**回落**是变差；“—”表示该维度不适用。评级是我们对证据的解读，属于假定级。

| 层 | 单元 | 能力 | 采用 | 投入 | 成效 | 把握 |
|---|---|---|---|---|---|---|
| 技术底座 | 模型能力 | 加速 | — | — | — | 中 |
| 技术底座 | 智能体 | 加速 | 上升 | 上升 | 持平 | 中 |
| 技术底座 | 算力与芯片 | 上升 | — | 加速 | — | 高 |
| 技术底座 | 电力供给 | — | 上升 | — | 回落 | 中 |
| 技术底座 | 开源与中美差距 | 持平 | 上升 | — | — | 中 |
| 技术底座 | 机器人与具身 | 无数据 | 上升 | 无数据 | 无数据 | 低 |
| 学科 | 数学 | 加速 | 上升 | — | 加速 | 中 |
| 学科 | 物理 | 上升 | 上升 | — | 持平 | 中 |
| 学科 | 化学与材料 | 上升 | 加速 | — | 持平 | 中 |
| 学科 | 生命科学 | 上升 | 加速 | — | 持平 | 中 |
| 学科 | 医学与临床 | 上升 | 放缓 | — | 持平 | 中 |
| 学科 | 地球与气候 | 上升 | 加速 | — | 上升 | 中 |
| 学科 | 计算机科学 | 加速 | 放缓 | — | 上升 | 中 |
| 学科 | 工程 | 上升 | 放缓 | — | 无数据 | 低 |
| 学科 | 社会科学与心理 | 上升 | 加速 | — | 持平 | 中 |
| 学科 | 人文艺术 | 无数据 | 加速 | — | 无数据 | 低 |
| 行业 | 软件 | 加速 | 上升 | 上升 | 持平 | 中 |
| 行业 | 金融 | — | 上升 | 上升 | 无数据 | 中 |
| 行业 | 医疗与制药 | — | 上升 | 放缓 | 持平 | 中 |
| 行业 | 制造 | — | 加速 | 无数据 | 无数据 | 中 |
| 行业 | 零售电商 | — | 上升 | 无数据 | 上升 | 中 |
| 行业 | 教育 | — | 放缓 | 无数据 | 持平 | 中 |
| 行业 | 法律与专业服务 | — | 上升 | 无数据 | 无数据 | 中 |
| 行业 | 媒体与创意 | 上升 | 放缓 | 无数据 | 持平 | 中 |
| 行业 | 电信 | — | 加速 | 上升 | 持平 | 低 |
| 行业 | 交通与物流 | 上升 | 上升 | 上升 | 上升 | 中 |
| 行业 | 能源行业 | — | 上升 | 无数据 | 无数据 | 低 |
| 行业 | 农业 | — | 持平 | 无数据 | 上升 | 低 |
| 行业 | 建筑与地产 | — | 加速 | 无数据 | 持平 | 中 |
| 行业 | 政府与公共服务 | — | 上升 | 无数据 | 无数据 | 低 |
| 行业 | 国防 | 上升 | 上升 | 上升 | 无数据 | 低 |
| 横向影响 | 宏观与生产率 | — | 上升 | 加速 | 持平 | 中 |
| 横向影响 | 就业 | — | 上升 | — | 回落 | 中 |
| 横向影响 | 资本市场 | — | — | 加速 | 回落 | 中 |
| 横向影响 | 监管与地缘 | — | 上升 | — | 无数据 | 中 |
| 横向影响 | 安全与攻防 | 加速 | 上升 | — | 回落 | 中 |
| 横向影响 | 社会与信息生态 | — | 加速 | — | 回落 | 中 |
| 横向影响 | 环境 | — | 上升 | — | 回落 | 低 |
| 横向影响 | 科研体系 | — | 上升 | 上升 | 回落 | 中 |

从表中能看出三点：

- 能力一栏的“加速”集中在有标准答案的任务：数学、代码、网络攻防。
- 采用一栏的“加速”多在起点低的领域：制造、建筑、地产、人文、社科。软件、教育、媒体已接近饱和。
- 成效一栏的“加速”只有数学。标“回落”的是电力缺口、入门就业、安全、信息生态、环境、科研诚信和自由现金流。**2026 年 AI 的代价比收益更容易测到。** 这有测量方式的原因：坏结果往往有专门的登记，好结果常常分散在流程里。

## 三、技术底座

### 1. 模型能力

Epoch 能力指数显示，美国公开可用的最强模型 2026 年上升 19.2 点，2025 年为 16.2 点。这个加速并不稳固：年底最高分来自 12 月 21 日发布的模型，若以 11 月底为界，读数是 172.6。Epoch 自己拟合的长期趋势接近直线，每年约 14 点（[Epoch AI](https://epoch.ai/data-insights/eci-frontier-trend)）。

METR 测量模型能独立完成多长的任务。它的最新合并结果显示，任务时长约每 3.6 个月翻一番，95% 区间为 2.1–4.9 个月（[METR](https://metr.org/blog/2026-11-20-q4-2026-capability-update/)）。METR 同时提醒两点：它自己的综合指数没有显示明显加速；在需要判断力、缺少明确反馈的任务上，智能体仍不如专家。可靠性也差得远：在上一版测试集中，4 月得分最高的模型按 50% 成功率能做约 17 小时的任务，要求 80% 成功率时只有约 3 小时（[METR](https://metr.org/time-horizons/)）。

达到同一能力水平的成本，过去三年平均每季度下降 47%（[Epoch AI](https://epoch.ai/publications/the-plunging-price-of-thought)）。但最新一代模型的标价在 2026 年不降反升（[Wing VC](https://www.wing.vc/content/who-makes-money-when-inference-gets-10x-cheaper)，投资机构评论）。便宜的是上一代的能力。

**2027 年**：能力指数年底约 196。长任务的可靠性比最高分更值得看，它决定企业敢不敢放手。受益的是能自动核验结果的工作，受损的是以首稿质量为卖点的服务。**推翻条件**：连续两个季度前沿涨幅低于 2 点，或新一代模型在盲测中不优于上一代。

![中美能力前沿](figures/capability.svg)

### 2. 智能体

远程劳动指数用真实的自由职业项目测试智能体，最高完成率从 2025 年 10 月的 2.5% 升到 2026 年 7 月的 15.8%，11 月达到 41.3%（[CAIS](https://x.com/CAIS/status/2119949247948972441)）。11 月的最高分来自一款 Anthropic 模型，同榜其他厂商模型约 21%，所以这是单点突破，还不是行业水平。

采用出现分化。营收 10 亿美元以上的企业中，40% 在规模化使用智能体，上年为 27%（[麦肯锡](https://www.mckinsey.com/capabilities/quantumblack/our-insights/the-state-of-ai)）；较小企业为 22%，没有变化（[麦肯锡](https://www.mckinsey.com/capabilities/quantumblack/our-insights/the-state-of-ai)）。Gartner 的首席信息官调查显示，已部署智能体的比例从 17% 升到 37%（[Stan Ventures，引 Gartner](https://www.stanventures.com/news/ai-agent-adoption-doubled-in-a-year-says-gartner-report-7843/)）。与此同时，74% 的受访企业曾撤回或关停面向客户的智能体（[Sinch](https://www.uctoday.com/?p=651431)，厂商调查）。

**2027 年**：智能体从写代码扩展到财务、法务、客服的后台流程。瓶颈是权限、责任归属和出错后的回滚。有成熟数据和内控的大企业先受益，小企业的差距会拉大。**推翻条件**：小企业规模化比例一年内超过 30%，或大型事故导致多数大企业暂停部署。

### 3. 算力与芯片

英伟达截至 2026 年 10 月的季度数据中心收入为 1,076 亿美元，同比增长 110%（[Nvidia](https://www.morningstar.com/news/globe-newswire/9879852/nvidia-announces-financial-results-for-third-quarter-fiscal-2027)）。前两个季度同比增长 92% 和 117%，增速仍高，但不再持续抬升。全球半导体市场从 2025 年的 7,956 亿美元增到 2026 年的约 1.8 万亿美元，WSTS 预测 2027 年为 2.6 万亿（[WSTS; history SIA/WSTS](https://www.dqindia.com/semiconductors/global-semiconductor-market-more-than-doubles-to-18t-in-2026-projected-to-reach-26t-in-2027-12859593)）。**这轮增长主要来自存储涨价，不是出货量**。有分析师只给 2.33 万亿（[24/7 Wall St](https://247wallst.com/technology-3/2026/12/08/semiconductor-growth-in-2027-wont-meet-wsts-forecast-of-44-1/)）。

新售 AI 芯片的总算力约每 9 个月翻一番，即每年约 2.5 倍（[Epoch AI](https://epoch.ai/data-insights/ai-computing-capacity-additions-doubling)）。

中美算力差距远大于模型差距。按出货量，华为占中国市场 28%，英伟达占 34%（[Yahoo Finance，引 Reuters/IDC](https://finance.yahoo.com/markets/stocks/articles/market-nvidia-once-owned-slipping-211700421.html)）；按算力，Epoch 估计华为全年产出不到英伟达的 4%（[Epoch AI](https://epoch.ai/publications/huaweis-roadmap-to-2031)）。英伟达上一季度在中国仍有 24 亿美元数据中心收入，随后停售，并预计下一季度为零（[CNBC](https://www.cnbc.com/2026/11/19/nvidia-amd-china-chip-sales-congress.html)）。

**2027 年**：存储供应是最短的一块板。TrendForce 预计一季度合约价涨幅收窄到 3%–8%（[TrendForce](https://www.trendforce.com/presscenter/news/20261229-13376.html)）。受益的是存储和先进封装厂，受损的是手机、电脑等被挤占产能的行业。**推翻条件**：存储合约价在上半年转跌而算力需求不减。

### 4. 电力

国际能源署估计，2025 年全球数据中心用电 485 太瓦时，增长 17%（[国际能源署](https://www.iea.org/reports/key-questions-on-energy-and-ai/executive-summary)）；2026 年 11 月的展望把 2030 年预测上调到约 1,000 太瓦时（[Euronews，引 IEA](https://www.euronews.com/2026/11/19/data-centre-energy-consumption-could-double-by-2030-straining-grids-iea-warns)）。约束出现在局部电网：美国最大的区域电网 PJM 在容量拍卖中缺口达 16.3 吉瓦，上一次为 6.8 吉瓦（[Utility Dive](https://www.utilitydive.com/news/pjm-capacity-auction-price-cap-reserve-shortfall-grows/825282/)）；约四成当年到期的美国数据中心项目可能晚三个月以上（[Stacker](https://stacker.com/stories/technology/tech-companies-need-more-data-centers-so-why-are-nearly-half-all-planned)）。

**2027 年**：电价和并网排队会成为地方政治议题，71% 的美国受访者反对在本地建 AI 数据中心（[Fast Company，引 Gallup](https://www.fastcompany.com/91553925/the-backlash-against-ai-in-4-charts)）。受益的是燃气轮机、变压器、储能和自备电源供应商，受损的是 PJM 等区域的居民用户。**推翻条件**：PJM 下一次拍卖缺口明显缩小，同时在建项目按期率回升。

### 5. 开源与中美差距

关于中美差距，来源互相矛盾，原因是尺子不同：

| 尺子 | 结果 |
|---|---|
| Epoch 能力指数（本研究计算） | 落后 8.3 个月；2023–2025 年底分别为 9.6、3.6、8.5 个月 |
| 美国标准机构 CAISI，2026 年 4 月 | 一款中国旗舰模型落后约 8 个月（[NIST CAISI](https://www.nist.gov/news-events/news/2026/05/caisi-evaluation-deepseek-v4-pro)） |
| 斯坦福 AI 指数，2026 年 3 月 | 用户偏好得分差 2.7%（[Stanford HAI](https://hai.stanford.edu/ai-index/2026-ai-index-report/technical-performance)） |
| 彭博行业研究，2026 年 10 月 | 差 3%，年初为 15%（[China Daily，引 Bloomberg Intelligence](https://www.chinadailyhk.com/hk/article/640782)，中国官媒转述） |

我们采信前两项，因为用户偏好得分会压缩高端差距。但使用量是另一回事：中国开发的模型占 Hugging Face 下载量的 41%（[Hugging Face](https://huggingface.co/blog/huggingface/state-of-os-hf-spring-2026)）；在面向开发者的 OpenRouter 上，中国模型一周处理 62 万亿词元，美国模型为 14 万亿（[China Daily HK](https://www.chinadailyhk.com/article/640290)）。这个渠道小而且看重价格，不能代表整个市场。

**2027 年**：中国以低价和开源占住“够用”的市场，美国占住高价值任务。全球南方和成本敏感的企业受益。**推翻条件**：中国模型在 Epoch 指数上差距缩到 4 个月以内。

### 6. 机器人

人形机器人 2026 年上半年出货在 1.9 万到 2.5 万台之间，取决于统计机构（[TechRepublic](https://techrepublic.com/article/news-humanoid-robot-shipments-chinese-vendors)；[IDC](https://roboticsandautomationnews.com/2026/10/02/idc-data-shows-agibot-led-global-humanoid-robot-shipments-in-h1-2026/105463/)）。用同一家机构的口径，上年同期为 5,100 台。多数用于科研、展示和租赁。工业机器人 2025 年安装 60.3 万台，增长 11%，预计 2026 年 65.5 万台（[IFR](https://ifr.org/img/worldrobotics/Executive_Summary_WR_2026_-_Industrial_Robots.pdf)），其中中国占 59%（[International Federation of Robotics](https://ifr.org/img/worldrobotics/Executive_Summary_WR_2026_-_Industrial_Robots.pdf)）。工业机器人大多不靠 AI 驱动，这里只作自动化的参照。

**2027 年**：出货量继续高增，真正的问题是有没有工厂复购。**推翻条件**：出现独立核实的、单一客户千台以上且持续运行的产线部署。

## 四、学科

### 总体

| 学科 | 2024 | 2025 | 2026 | 上年增量 | 2026 增量 | 变化 | 2027 年预测 |
|---|---|---|---|---|---|---|---|
| 计算机科学 | 38.9 | 43.1 | 43.6 | +4.26 | +0.50 | 放缓 | 45.9（41.4–53.6） |
| 决策科学 | 15.1 | 19.9 | 23.4 | +4.78 | +3.48 | 放缓 | 27.9（25.2–32.7） |
| 药理与毒理 | 9.9 | 12.3 | 14.9 | +2.47 | +2.56 | 加速（仅主检索词） | 18.1（16.4–21.2） |
| 商业与管理 | 6.9 | 10.9 | 13.2 | +4.06 | +2.27 | 放缓 | 16.1（14.5–18.8） |
| 工程 | 9.7 | 11.7 | 13.1 | +2.04 | +1.42 | 放缓 | 15.2（13.7–17.7） |
| 卫生专业 | 9.9 | 11.7 | 11.5 | +1.83 | -0.15 | 回落 | 11.8（10.7–13.8） |
| 社会科学 | 5.0 | 7.4 | 10.0 | +2.47 | +2.60 | 加速 | 13.1（11.8–15.3） |
| 地球与行星科学 | 6.0 | 7.5 | 9.1 | +1.51 | +1.61 | 加速 | 11.1（10.0–13.0） |
| 环境科学 | 5.7 | 7.2 | 8.8 | +1.52 | +1.60 | 加速 | 10.8（9.8–12.7） |
| 人文艺术 | 3.4 | 5.6 | 8.6 | +2.16 | +3.09 | 加速 | 12.2（11.0–14.3） |
| 神经科学 | 6.8 | 8.1 | 8.3 | +1.30 | +0.24 | 放缓 | 8.9（8.0–10.4） |
| 物理与天文 | 5.8 | 6.9 | 8.0 | +1.13 | +1.13 | 加速（仅主检索词） | 9.5（8.6–11.1） |
| 经济与金融 | 3.9 | 5.7 | 7.1 | +1.84 | +1.31 | 放缓 | 8.7（7.8–10.2） |
| 能源 | 4.3 | 5.6 | 6.6 | +1.25 | +1.08 | 放缓 | 8.0（7.2–9.4） |
| 化学工程 | 3.2 | 4.8 | 6.5 | +1.62 | +1.72 | 加速 | 8.6（7.7–10.0） |
| 生化与分子生物 | 3.8 | 4.8 | 6.0 | +1.05 | +1.22 | 加速 | 7.5（6.8–8.8） |
| 牙科 | 2.9 | 4.1 | 6.0 | +1.17 | +1.90 | 加速 | 8.2（7.4–9.6） |
| 医学 | 3.6 | 4.8 | 5.8 | +1.17 | +1.02 | 放缓 | 7.1（6.4–8.3） |
| 材料科学 | 2.9 | 4.1 | 5.5 | +1.22 | +1.40 | 加速 | 7.2（6.5–8.4） |
| 心理学 | 2.6 | 4.0 | 5.4 | +1.38 | +1.39 | 加速 | 7.1（6.4–8.2） |
| 农业与生物 | 3.4 | 4.4 | 5.4 | +1.06 | +0.96 | 放缓 | 6.6（6.0–7.7） |
| 化学 | 2.8 | 3.9 | 5.2 | +1.10 | +1.29 | 加速 | 6.7（6.1–7.9） |
| 数学 | 2.2 | 2.7 | 3.3 | +0.41 | +0.63 | 加速 | 4.1（3.7–4.8） |
| 免疫与微生物 | 1.3 | 1.9 | 2.7 | +0.58 | +0.81 | 加速 | 3.6（3.2–4.2） |
| 护理 | 0.8 | 1.5 | 2.2 | +0.70 | +0.74 | 加速 | 3.1（2.8–3.6） |
| 兽医 | 0.8 | 1.4 | 2.0 | +0.56 | +0.62 | 加速（仅主检索词） | 2.7（2.5–3.2） |

占比为核心期刊 1–9 月口径，单位 %。“增量”是比上年增加的百分点。2027 年列为中位预测和 10%–90% 区间。

按国别，2026 年中国 11.33%，美国 8.44%，欧盟 7.67%。论文篇数中国约 9.4 万，约为美国 3.9 万的 2.4 倍。美国的增量由 1.67 降到 0.65 个百分点，降得最快。数量不代表影响力。

arXiv 提供了旁证，也提示了一个新现象：**论文总量在猛增，提到 AI 的比例却没有普遍上升。** 2026 年 1–11 月，数学论文从 45,283 篇增到 72,048 篇，增长 59%，摘要提到 AI 的比例反而从 5.4% 降到 4.5%。天体物理、统计和定量生物的比例也在下降，物理持平，凝聚态和经济学上升。一个合理的解释是作者用 AI 写作和推导却不在摘要里说明，但我们没有直接证据。

### 1. 数学

2026 年 AI 在国际数学奥林匹克竞赛上首次拿到满分 42 分（[AFP via The Standard](https://www.standardmedia.co.ke/health/sci-tech/article/2001553533/ai-catches-up-with-humans-to-score-100pc-at-top-maths-contest)）。11 月 20 日，数学家 Alpöge 借助 Anthropic 的 Claude 发布了黎曼猜想的 Lean 证明，次日 Lean 社区确认形式命题和证明通过检查（[Lean 社区](https://leanprover-community.github.io/blog/posts/riemann-hypothesis/)）。到年底没有得到确认的漏洞，但它还没有经过期刊评审，克雷数学研究所的规则要求发表后至少等两年。**所以应称为“机器已验证、学界仍在消化”。** OpenAI 9 月宣布的带外力纳维–斯托克斯方程爆破证明争议更大，有论文指出其 Lean 证明与文字证明并不对应（[arXiv 2610.08144](https://arxiv.org/abs/2610.08144)）。

常规问题的成功率低得多。DeepMind 的形式证明智能体尝试 353 个埃尔德什问题，解决 9 个（[arXiv](https://arxiv.org/abs/2605.22763)）。

**瓶颈**从“找到证明”转到“看懂证明”和选题。**2027 年**：形式化会从小圈子变成主流工具，受益的是形式化社区和与之相邻的密码学、程序验证，受压的是靠常规引理积累的论文生产。**推翻条件**：黎曼猜想证明被发现命题陈述或内核层面的致命问题。

### 2. 物理

在 50 道未发表的研究级理论物理题上，最好的智能体答对 98%，每题不到 3 美元（[arXiv](https://arxiv.org/abs/2610.16733)）。同一篇论文也写明，理论物理还没有由智能体主导的突破。实验侧的进展更小：用强化学习控制托卡马克等离子体，精度与现有控制器相当（[arXiv](https://arxiv.org/abs/2608.20901)）。

**瓶颈**是提出好问题和昂贵的实验。**2027 年**：计算、推导和数据分析明显变快，实验周期不变，会积压更多待检验的理论。**推翻条件**：一个由 AI 首先提出的物理预言被实验证实。

### 3. 化学与材料

同类优化任务上，智能体在仿真中成功率 87%，在真实实验设备上只有 7%，而且没有一个模型诊断出仪器故障（[arXiv](https://arxiv.org/abs/2612.09490)）。自主实验室 A-Lab 用 78 次试验找到 18 个有希望的材料组成，但都在已知结构家族内（[arXiv](https://arxiv.org/abs/2609.29344)）。

**瓶颈**是实物操作和负结果数据。**2027 年**：电池、催化等有大量既有数据的方向受益，新材料从发现到量产仍按年计算。**推翻条件**：真实设备上的成功率超过 50%，并由独立团队重复。

### 4. 生命科学

九种“虚拟细胞”模型在新细胞系上没有稳定超过简单的线性基线（[arXiv](https://arxiv.org/abs/2604.27646)）。蛋白设计走得更远，已有 AI 设计的生物药进入人体试验（[Clinical Trials Arena](https://www.clinicaltrialsarena.com/news/first-patient-receives-bhb810-bighat-study/)）。

**瓶颈**是能区分因果的扰动数据。**2027 年**：蛋白和抗体设计受益，“虚拟细胞”大概率仍停在基准之争。**推翻条件**：某个模型在多个独立数据集上稳定超过线性基线。

### 5. 医学

证据质量在提高，结果有好有坏：

- 瑞典十万人随机试验：AI 辅助乳腺筛查的间期癌为每千人 1.55 例，对照组 1.76 例，达到非劣效，未证明更优（[The Lancet 2026;407:505-514](https://www.eurekalert.org/news-releases/1114399)）。
- 肯尼亚基层诊所随机试验：大模型辅助改善了病历和治疗计划，没有显著减少治疗失败（[University of Oxford / Nature Medicine](https://www.tropicalmedicine.ox.ac.uk/publication/2440047)）。
- 公众自用大模型判断病情：不比对照组更准（[Nature Medicine / Oxford](https://pubmed.ncbi.nlm.nih.gov/41663592/)）。
- AI 制药的二期推进率在 19.5% 到 45% 之间，取决于口径。一项核查给出 28%，行业基准为 32%（[MDPI](https://mdpi.com/3042-6723/1/4/23)；[Oliver Wyman](https://www.oliverwyman.com/our-expertise/perspectives/health/2026/oct/biopharma-ai-drug-development-challenges.html)）。**目前没有证据表明 AI 提高了二期成功率。**

**瓶颈**是临床试验的时间和医疗责任。**2027 年**：影像和文书受益最确定。Takeda 的 zasocitinib 预计一季度有审批结果（[武田](https://www.takeda.com/newsroom/newsreleases/2026/fda-priority-review-zasocitinib-psoriasis/)），它常被称为 AI 药物，但我们没找到能支持这一说法的来源。**推翻条件**：大型随机试验显示大模型降低了死亡或并发症。

### 6. 地球与气候

这是收益最清楚的学科。欧洲中期天气预报中心的 AI 系统比传统系统误差低 5%–15%（[ECMWF](https://www.ecmwf.int/en/newsletter/187/news/forecast-performance-2025)，机构自评）。短板是极端事件：在破纪录的高温、严寒和大风上，传统物理模式仍优于第一代 AI 模型（[Carbon Brief](https://carbonbrief.org/traditional-models-still-outperform-ai-for-extreme-weather-forecasts)）。

**2027 年**：AI 与物理模式并行成为各国气象部门的常态，农业、能源交易、航运受益。最大的风险是在罕见灾害前过度信任 AI。**推翻条件**：新一代模型在极端事件上系统性超过物理模式。

### 7. 计算机科学

占比停在 43% 左右，说明“AI 已是这个学科的主体”，扩张空间变小。压力体现在评审：NeurIPS 2026 主会投稿 30,709 篇，上年 21,575 篇（[NeurIPS](https://blog.neurips.cc/2026/12/04/reflections-on-the-neurips-2026-main-track-review-process/)）。六套自动科研系统写出的论文里，获得自动评审通过的，59% 的评审意见含有编造或无依据的内容（[arXiv](https://arxiv.org/abs/2605.16616)）。

**2027 年**：会议会收紧投稿上限并引入更多自动审查。受益的是可复现的系统研究，受损的是靠顶会论文数评价的年轻研究者。**推翻条件**：占比重新以每年 2 个百分点以上增长。

### 8. 工程

69% 的大企业工程负责人说已在用 AI 助手，成熟规模化的不到 10%（[SimScale](https://explore.simscale.com/hubfs/resources/reports/state-of-engineering-ai-2026.pdf)，厂商调查）。在参数化建模基准上，最好成绩约 61 分（[arXiv](https://arxiv.org/abs/2611.02659)）。

**瓶颈**是几何精度、安全认证和责任。**2027 年**：仿真和出图提速，审签环节不变。**推翻条件**：主要认证机构接受 AI 自动判定的设计审查。

### 9. 社会科学、心理学与经济学

智能体复现社会科学研究时，80% 能得到相同的定性结论，只有 24% 能精确还原效应大小（[arXiv](https://arxiv.org/abs/2606.13670)）。用 AI“数字孪生”代替受访者，与真人回答平均相差 12 个百分点（[Pew Research Center](https://www.pewresearch.org/data-labs/2026/09/30/can-ai-stand-in-for-human-survey-takers-not-really.md)）。皮尤明确表示不打算采用。

**2027 年**：数据清洗、编码和复现成本大降，旧论文会被批量复查，受损的是稳健性差的既有结论。**推翻条件**：合成受访者在预先登记的检验中误差降到 3 个百分点以内。

### 10. 人文艺术

学术上，人文艺术的 AI 论文占比从 5.6% 升到 8.6%，是 26 个学科中提速最明显的之一。这里 AI 多半是研究对象，不是工具。牛津大学出版社的调查显示，人文学者中怀疑者更多（[Times Higher Education](https://www.timeshighereducation.com/news/researchers-not-fully-disclosing-ai-use-oup-survey-reveals)）。

**2027 年**：版权、作者身份、数字档案成为热点。**推翻条件**：占比增量回落到 2 个百分点以下。

### 11. 科研体系本身

速度有了，质量在承压：

- PubMed Central 论文中至少含一条虚构参考文献的比例：2023 年 1/2,828，2025 年 1/458，2026 年初 1/277（[Retraction Watch](https://retractionwatch.com/2026/05/07/one-in-277-pubmed-indexed-papers-in-2026-shows-fabricated-references-says-analysis/)）。
- 一项覆盖 4,130 万篇论文的研究发现，使用 AI 的科学家发表量约为 3 倍，但整体研究主题范围收窄 4.6%（[Nature](https://pubmed.ncbi.nlm.nih.gov/41535462)，观察性研究）。
- 7.5 万篇论文中，主动披露使用 AI 的只有 76 篇（[arXiv](https://arxiv.org/abs/2512.06705)）。

**2027 年**：评审能力成为科研系统的瓶颈。受益的是拥有独家数据和实验条件的团队。**推翻条件**：虚构引用比例下降，同时总产出继续增长。

## 五、行业

### 采用率：官方统计

| 行业 | 美国：初期 | 美国：末期 | 变化（百分点） | 欧盟 2024 | 欧盟 2025 | 变化（百分点） |
|---|---|---|---|---|---|---|
| 信息业 | 37.7 | 47.6 | +9.9 | 48.7 | 62.5 | +13.8 |
| 专业服务 | 34.2 | 42.2 | +8.0 | 30.5 | 40.4 | +9.9 |
| 金融保险 | 30.4 | 39.4 | +9.0 | 无数据 | 无数据 | — |
| 教育 | 30.6 | 39.4 | +8.8 | 无数据 | 无数据 | — |
| 房地产 | 23.5 | 31.0 | +7.5 | 15.4 | 24.8 | +9.3 |
| 医疗 | 20.7 | 25.7 | +5.0 | 无数据 | 无数据 | — |
| 制造 | 12.4 | 23.3 | +10.9 | 10.6 | 17.3 | +6.7 |
| 批发 | 13.6 | 22.4 | +8.8 | 14.1 | 23.4 | +9.3 |
| 行政支持 | 16.6 | 22.2 | +5.6 | 14.3 | 19.9 | +5.5 |
| 文体娱乐 | 17.5 | 20.4 | +2.9 | 无数据 | 无数据 | — |
| 零售 | 12.6 | 19.2 | +6.6 | 11.3 | 15.5 | +4.2 |
| 建筑 | 9.2 | 16.4 | +7.2 | 6.1 | 10.8 | +4.7 |
| 住宿餐饮 | 8.0 | 12.2 | +4.2 | 6.1 | 12.0 | +5.9 |
| 运输仓储 | 7.6 | 11.6 | +4.0 | 8.1 | 11.2 | +3.0 |

美国数据来自普查局 BTOS，取头六期（2025 年 11 月起）和末六期（到 2026 年 11 月底）的均值，统计所有有雇员的企业。欧盟数据来自欧盟统计局，统计 10 人以上企业，分行业只到 2025 年。**两边的企业范围和问法不同，不能直接相减。** 欧盟 2026 年总体为 32.5%（[Brussels Times，引 Eurostat](https://www.brusselstimes.com/2451418/eu-businesses-see-surge-in-ai-adoption-doubling-growth-within-a-year)），分行业数据尚未进入公开接口。

![美国企业使用率](figures/adoption.svg)

中国没有口径相近的官方企业调查。可用的数字是：生成式 AI 用户 7.11 亿，占人口 50.6%（[ifeng，引 CNNIC 58th report](https://tech.ifeng.com/c/8z5gVtryNQA)）；规模以上制造业企业应用率“超过 30%”（[Eastmoney，引 MIIT briefing](https://finance.eastmoney.com/a/202607203812370648.html)），这个说法在 2025 年底已经出现，**不能当作 2026 年增长的证据**。日均词元调用量从 3 月的 140 万亿升到 11 月的 1,200 万亿以上（[CGTN，引 NDA](https://news.cgtn.com/news/2026-12-27/China-s-daily-token-usage-tops-1-2-quadrillion-1Tdvzwvkw92/p.html)），但智能体和视频生成会成倍放大词元数，它不代表用户或产值同比例增长。

![行业采用率](figures/sectors.svg)

### 1. 软件

开发者使用编程智能体已接近普及：90% 的受访专业开发者每周使用（[JetBrains Research](https://blog.jetbrains.com/research/2026/08/ai-coding-agent-adoption-2026/)，工具厂商调查）。对十万余名 GitHub 开发者的研究发现，采用自主智能体后提交量累计增加 180%，但增益到评审和发布环节逐级缩水（[NBER](https://www.nber.org/system/files/working_papers/w35275/w35275.pdf)）。METR 的后续实验显示熟练开发者耗时减少 18%，区间从 −38% 到 +9%，包含零（[METR](https://metr.org/blog/2026-02-24-uplift-update/)）。

**2027 年**：瓶颈移到评审、测试和安全。受益的是有良好测试体系的团队和资深工程师，受损的是外包和初级岗位。网络攻防、金融后台会最先吸收溢出。**推翻条件**：发布频率和缺陷率同时明显改善，说明下游瓶颈已解除。

### 2. 金融

美国金融业企业使用率从 30.4% 升到 39.4%。大银行公开的新用例一个季度 93 个，环比增 45%（[Evident Insights](https://evidentinsights.com/insights/banking-use-case-trends-q2-2026/)）。收益披露仍少：摩根大通确认约 6 亿美元效率提升，其中只有一部分来自 AI（[Zacks](https://www.zacks.com/stock/news/3001953/jpmorgan-tops-ai-rankings-again-can-its-spending-boost-returns)）。中国工商银行披露大模型应用场景超过 600 个（[10jqka，引 2026 interim reports](https://stock.10jqka.com.cn/20260908/c679689454.shtml)），场景数由银行自行定义。

**2027 年**：合规、反欺诈、研究和客服受益最大，攻击者也在受益。中后台岗位承压。**推翻条件**：多家大行披露经审计的、占成本 5% 以上的 AI 节省。

### 3. 医疗与制药

欧盟制药企业使用率一年内从 25.8% 升到 41.3%。美国约三分之二使用 Epic 系统的医院已引入自动病历工具（[Becker's，引 Am J Managed Care, Jan 2026](https://www.beckershospitalreview.com/healthcare-information-technology/ai/ambient-ai-scales-across-health-systems-as-burnout-data-emerges/)）。随机试验测得病历书写时间减少 9.5%（[NEJM AI / UCLA](https://pubmed.ncbi.nlm.nih.gov/41497288/)），远小于厂商宣传。费用端出现反作用：一项保险方估计称，更细的 AI 编码增加了 23 亿美元支出（[Healthcare Dive](https://www.healthcaredive.com/news/How-AI-scribes-are-shifting-coding-intensity-reimbursement/883654/)）。AI 制药合作上半年名义金额 459 亿美元，首付款只有 19 亿（[DealForma](https://www.clinicalleader.com/doc/the-pharma-r-d-ai-sourcing-map-partnerships-concentration-inflection-0001)）。

**2027 年**：文书和影像继续扩散，医保方会开始反制编码升级。**推翻条件**：首付款占比明显上升，或二期成功率在统一口径下高出行业基准 10 个百分点。

### 4. 制造

美国制造业使用率从 12.4% 升到 23.3%，欧盟从 10.6% 升到 17.3%（2024–2025 年），都在提速。深度仍浅：受访制造商的 AI 用例只有 20% 实现规模化（[Deloitte](https://www.deloitte.com/ch/en/Industries/industrial-construction/perspectives/ai-in-manufacturing.html)），预测性维护的停机改善没有找到独立实测（[Multiple vendors/trade press](https://www.plantservices.com/roundup/article/55339354/top-5-predictive-maintenance-case-studies-from-plant-services-in-2025)）。中国领航级智能工厂从 15 家增到 49 家（[工信部等](https://finance.sina.cn/2026-11-20/detail-inizkctf5625749.d.html)），这是政府认定数，不是成效。

**2027 年**：质检、排产、工程文档先见效。中国在设备和场景上占优，欧美在软件和高端芯片上占优。**推翻条件**：独立研究测到采用企业的生产率显著高于同类企业。

### 5. 零售与电商

2026 年“网络星期一”，从 AI 服务跳转到美国零售网站的流量同比增长 91%，上年为 670%（[Adobe Analytics](https://news.adobe.com/news/2026/12/us-cyber-monday-hits-record)），这些访客的转化率高出 72%（[Adobe Analytics](https://news.adobe.com/news/2026/12/us-cyber-monday-hits-record)），部分原因是他们本来就更想买。在聊天窗口里直接下单没有走通：沃尔玛的转化率只有跳转官网的三分之一，OpenAI 已停掉该功能（[Search Engine Land，引 Wired](https://searchengineland.com/walmart-chatgpt-checkout-converted-worse-472071)）。阿里千问积累了 2.5 亿次首次购物用户，靠的是大额补贴（[Alibaba](https://insideretail.com.au/business/why-is-alibaba-making-more-profit-from-its-shopping-business-202611)）。

**2027 年**：AI 成为导购入口，成交仍在商家手里。受益的是商品数据规范的商家，受损的是靠搜索广告和比价引流的中间商。**推翻条件**：某平台披露聊天内成交占比超过 5%。

### 6. 教育

学生端已饱和：英国全日制本科生在作业中使用 AI 的比例为 94%（[HEPI](https://www.hepi.ac.uk/reports/student-generative-ai-survey-2026/)）。美国中小学教师约六成，与上年持平（[盖洛普](https://news.gallup.com/poll/715364/teachers-using-say-frees-up-time-for-what-matters-most.aspx)）。学习效果的证据偏弱：Khanmigo 两年随机试验每学年提升 0.06–0.08 个标准差，与同平台不带 AI 的效果相近（[NBER](https://www.nber.org/papers/w35620)）；西非三国的试验没有发现效果（[IZA](https://docs.iza.org/dp19025.pdf)）；中国一个县的观察性研究发现，用 AI 做作业后作业分上升、考试分下降 20%（[SCMP](https://scmp.com/news/china/science/article/3360396/ai-homework-tools-cut-exam-scores-20-study-26000-chinese-students-finds)）。

**2027 年**：评价方式改变最快，口试、课堂写作、过程记录会回归。受益的是有教师引导的使用，受损的是独自依赖 AI 的学生。**推翻条件**：大规模随机试验得到 0.2 个标准差以上的提升。

### 7. 法律与专业服务

全机构使用 AI 的专业服务组织从 22% 升到 40%（[Thomson Reuters Institute](https://www.thomsonreuters.com/en/institute/reports/2026-ai-in-professional-services-report)），只有 18% 跟踪投资回报（[Thomson Reuters Institute](https://www.thomsonreuters.com/en-us/posts/technology/ai-in-professional-services-report-2026)）。美国涉及 AI 虚构判例的案件累计约 1,060 起，八个月前为 342 起（[UNC Law Library](https://library.law.unc.edu/2026/06/handling-hallucinations-a-reflection/)）。埃森哲收入仍增 5%（[Constellation Research](https://www.constellationr.com/insights/news/accentures-q4-results-indicate-enterprise-ai-broadening)），咨询业没有被替代的迹象。

**2027 年**：按小时计费的模式承压，企业法务把更多工作收回内部。**推翻条件**：大型律所整体减少初级律师招聘两成以上，或相反地完全不调整定价。

### 8. 媒体与创意

供给暴涨，需求没有跟上。法国音乐平台 Deezer 每日新增曲目约一半由 AI 生成（[Deezer](https://newsroom-deezer.com/2026/07/ai-music-exceeds-50-percent-daily-uploads-deezer/)），收听占比只有 1%–3%，其中大部分还被判定为刷量（[Deezer](https://newsroom-deezer.com/2026/04/ai-generated-tracks-represent-44-of-new-uploaded-music/)）。英文新网页文章中 AI 生成约占一半，一年多来没有再升（[Axios](https://axios.com/2026/05/15/human-vs-ai-written-articles)）。美国数字视频广告中有三分之一用到生成式 AI，低于买方一年前预期的 40%（[Marketing Brew，引 IAB](https://www.marketingbrew.com/stories/ctv-ad-investment-interactive-capabilities-limitations-IAB-report)）。中国 AI 短剧增长很快，2026 年 1 月已占真人风格漫剧百强榜的 38%（[The Paper，引 DataEye](https://www.thepaper.cn/newsDetail_forward_34769120)）。

**2027 年**：价值从制作转向发行、版权和可信身份。受益的是拥有观众关系的品牌，受损的是素材、配音、插画等可替代供给者。**推翻条件**：AI 生成音乐的真实收听占比超过 10%。

### 9. 电信

欧盟电信业使用率从 27.1% 升到 39.8%（2024–2025 年）。89% 的受访者打算增加 AI 预算（[NVIDIA](https://blogs.nvidia.com/blog/ai-in-telco-survey-2026)，芯片厂商调查）。增收并不明显：中国电信上半年智能业务收入增 7.1%，总收入仍降 3.9%（[C114，引 interim results](https://m.c114.com.cn/w117-1316033.html)）。对美国运营商裁员的分析没有发现 AI 是主因（[Light Reading](https://lightreading.com/ai-machine-learning/at-t-and-verizon-normalize-layoffs-as-8-000-jobs-go-in-a-quarter)）。

**2027 年**：主要价值在降低客服和运维成本，算力出租是中国运营商的新增长点，也带来折旧风险。**推翻条件**：运营商总收入因 AI 业务恢复增长。

### 10. 交通与物流

两国走向相反。Waymo 每周载客从 3 月的 50 万单升到 12 月的 92.5 万单以上，车队超过 7,000 辆（[Waymo](https://waymo.com/blog/2026/12/2026-year-in-review/)；[Waymo](https://waymo.com/blog/2026/12/2026-year-in-review/)），没达到年底 100 万单的目标。百度萝卜快跑全无人单量从一季度的 320 万降到二季度的约 100 万（[Baidu](https://www.webull.com/news/15426688205497344)），起因是 3 月底武汉百余辆车停摆后监管收紧。新牌照是否恢复，来源不一致：一家媒体报道 7 月起逐城恢复（[Automotive World，引 Bloomberg](https://www.automotiveworld.com/news/china-resumes-robotaxi-permits-after-three-month-freeze/)），复核时没有找到官方确认。Waymo 公布的致伤事故比人类基准低 84%（[Waymo Safety Impact Hub](https://waymo.com/safety/impact)），这是公司自己的分析。无人卡车明显落后：Aurora 曾预期年底达到数百辆，三季度时刚过 20 辆（[Aurora Innovation](https://www.morningstar.com/news/business-wire/20261028134683/aurora-announces-third-quarter-2026-results)）。

**2027 年**：美国扩城、中国审慎恢复。受益的是出行平台和保险数据公司，网约车司机在少数城市先受影响。**推翻条件**：一次重大致人死亡事故引发美国多州停运，或中国一次性放开全国牌照。

### 11. 能源行业

采用率口径混乱：Capgemini 说 24% 的公用事业公司在部署（[Capgemini](https://www.capgemini.com/au-en/?p=550428)），思科说 62%（[Cisco](https://www.cisco.com/c/dam/en/us/solutions/networking/industrial-iot/2026-state-of-industrial-ai-report-utilities.pdf)），美国普查局末几期约为 18%。沙特阿美披露的技术实现价值为 53 亿美元，只有部分归因于 AI，且未经审计（[Aramco](https://www.aramco.com/-/media/publications/corporate-reports/reports-and-presentations/2025/fy/sections/ara-2025-results-english.pdf)）。

**2027 年**：负荷预测、巡检、并网排队管理受益。能源行业从 AI 得到的最大影响是需求，不是工具。**推翻条件**：独立研究显示 AI 调度显著提高了电网可用容量。

### 12. 农业

这是采用最慢的部门。美国农业企业使用率全年约 7.5%，没有变化。全球 17% 的受访农户用生成式 AI 处理农务，付费的只有 4%（[麦肯锡](https://www.mckinsey.com/industries/agriculture/our-insights/global-farmer-insights)）。视觉识别喷药是少数有实测效果的应用，除草剂用量约减半（[John Deere](https://www.deere.com/en/news/all-news/see-spray-technology-across-5-million-acres/)，厂商数据）。

**2027 年**：价值来自装进农机的专用视觉，不是聊天工具。小农户受益取决于农机租赁和农技服务。**推翻条件**：普查局农业使用率升到 12% 以上。

### 13. 建筑与地产

起点低，提速明显：美国建筑业从 9.2% 升到 16.4%，欧盟从 6.1% 升到 10.8%。国际上经常使用 AI 的建筑从业机构从 12% 升到 19%（[RICS](https://www.rics.org/news-insights/ai-in-commercial-property-and-construction-report-2026)）。地产企业约九成在试点，只有 5% 达成全部目标（[JLL](https://www.jll.com/en-ca/newsroom/real-estates-ai-reality-check-companies-piloting-only-achieved-all-ai-goals)）。

**2027 年**：投标、图纸审查、文档先见效，现场施工基本不变。数据中心建设是这个行业从 AI 得到的最大订单，也在与住宅争夺电工和设备。**推翻条件**：现场机器人在多个工地持续运行并降低工时。

### 14. 政府与公共服务

美国联邦政府登记的 AI 用例从 2,133 个增到 3,611 个（[CDT](https://cdt.org/?p=11461)）。中国政务大模型中标项目数 2025 年增长 593%，披露金额增长 275%，单个项目在变小（[China News](https://www.chinanews.com.cn/cj/2026/01-16/10553026.shtml)）；中央要求县级原则上不自建模型（[Cyberspace Administration of China](https://www.cac.gov.cn/2025-10/10/c_1761819469929310.htm)）。两国都没有公布服务质量改善的系统数据。

**2027 年**：公文、热线、审批辅助继续铺开。**推翻条件**：审计机构公布办理时长或差错率的前后对比。

### 15. 国防

美国国防部内部平台 GenAI.mil 一年内累计约 200 万用户（[Military Times / Defense News](https://www.militarytimes.com/news/2026/12/21/pentagon-embraces-generative-ai-but-results-remain-unclear/)），但评估认为说不清是否提高了效率（[Military Times](https://www.militarytimes.com/news/2026/12/21/pentagon-embraces-generative-ai-but-results-remain-unclear/)）。自主武器部门在 2027 财年申请 546 亿美元，其中 536 亿依赖一个年底仍搁置的法案（[DefenseScoop](https://defensescoop.com/2026/04/21/dod-plans-largest-ever-investment-drones-anti-drone-weapons/)）。乌克兰战场的 AI 制导成功率有 70%–80% 的说法，来自专家估计，没有公布样本（[Breaking Defense，引 CSIS, K. Bondar](https://breakingdefense.com/2025/03/trained-on-classified-battlefield-data-ai-multiplies-effectiveness-of-ukraines-drones-report/)）。

**2027 年**：低成本无人系统和反无人系统受益，人在回路的规则会受到更大压力。**推翻条件**：美国国会否决大部分申请，并且各国暂停相关采购。

## 六、横向影响

### 1. 宏观经济与生产率

美国非农劳动生产率三季度折年增长 4.9%，同比 2.4%（[BLS](https://www.bls.gov/news.release/archives/prod2_12082026.htm)）。单季数字波动大，同比还看不出加速。七国约九千名高管估计，AI 过去三年每年把生产率增速提高 0.2 个百分点，并预期未来三年为每年 0.6（[NBER](https://nber.org/papers/w34836)）。

我们的模拟把“节省工时的增量 × 转化为产出的比例”与“智能体自动完成的工作”相加，得到 2027 年贡献 **0.39 个百分点（0.22–0.62）**，超过 0.5 个百分点的概率为 26%。起点是圣路易斯联储的跟踪：生成式 AI 节省的工时占比由约 1.6% 升到 2.2%（[圣路易斯联储](https://fredblog.stlouisfed.org/2026/08/does-generative-ai-save-time-at-work/)）。**模型的三个输入全部是假定，所以结果只适合看量级。** 它与高管的回顾和预期大致处在同一范围。

近期增长更多来自投资。摩根士丹利估计 AI 支出为三季度美国经济增速贡献 0.9 个百分点（[Crypto Briefing，引 Morgan Stanley](https://cryptobriefing.com/ai-spending-adds-0-9-points-us-gdp/)）；扣除进口后，美联储经济学家估计只有 0.14 个百分点（[Axios](https://axios.com/2026/07/28/ai-boom-imports-gdp)）。差额主要是进口设备，增长落在了制造这些设备的经济体。

国际货币基金组织预测 2027 年全球增长 3.4%，美国 2.3%，中国 4.0%（[NBC，引 IMF](https://www.nbcnewyork.com/news/national-international/imf-forecast-world-growth-risks-ai-boom-debt/6558681/)；[IBTimes，引 IMF](https://www.ibtimes.com/ai-boom-fueling-global-economy-imf-warns-bumpy-road-ahead-3808534)；[IBTimes，引 IMF](https://www.ibtimes.com/ai-boom-fueling-global-economy-imf-warns-bumpy-road-ahead-3808534)）。该基准假设霍尔木兹海峡 2027 年 3 月恢复通航。

**推翻条件**：同比生产率连续三个季度超过 3.5%，并且集中在 AI 采用率高的行业。

### 2. 就业与工资

三组证据并不矛盾：

- **总体没有可见影响。** 耶鲁预算实验室 12 月 17 日的更新仍未看到明确迹象（[Yale Budget Lab](https://interactives.budgetlab.yale.edu/tools/ai-labor-market-tracker/?tab=current-update)）。
- **入口在收紧。** 高暴露职业中 22–25 岁雇员的就业，比同龄低暴露职业少 19%，一年前为 15%（[Stanford Digital Economy Lab](https://digitaleconomy.stanford.edu/news/canariesaug26/)）。这是描述性结果，不是因果证明。
- **宣布的裁员更多归因于 AI。** 2026 年 1–11 月美国有 142,393 人，上年同期 54,694 人（[CFO Dive，引 Challenger](https://www.cfodive.com/news/ai-related-job-cuts-resurge-november-layoffs/876337/)）。理由由雇主自述，可能拿 AI 当借口。同期裁员总数下降了 41%。

企业的预期一贯超前：2025 年 32% 的企业预计会因 AI 减员，一年后实际减员的只有 14%（[麦肯锡](https://www.mckinsey.com/featured-insights/charts/ai-job-losses-fall-short-of-forecasts)）。中国 11 月 16–24 岁失业率 16.7%，低于上年同期的 16.9%（[NBS via Guangming Online](https://m.gmw.cn/2026-12/17/content_1304596086.htm)），没有证据显示与 AI 有关。

**2027 年**：冲击表现为少招人，不是大裁员。应届生、外包、客服和初级编程受影响最大，能核验 AI 输出的资深人员受益。**推翻条件**：总体失业率上升，并且集中在高暴露职业。

### 3. 资本市场

2025 年全球 AI 创业融资 2,110 亿美元，2024 年为 1,140 亿（[Crunchbase News](https://news.crunchbase.com/ai/big-funding-trends-charts-eoy-2025/)），2026 年仅三季度就有 1,020 亿（[Crunchbase News](https://news.crunchbase.com/venture/q3-2026-global-startup-funding-ai-billion-dollar-rounds-exits-data/)）。四大云厂商的 2026 年资本开支指引合计 7,200–7,400 亿美元，上年约 4,100 亿（[Beta Finch](https://betafinch.com/blog/big-tech-capex-q3-2026-2027-outlook)）。三季度现金资本开支合计 2,019 亿美元，Alphabet、亚马逊和 Meta 当季自由现金流为负（[Financial Modeling Prep](https://financialmodelingprep.com/stable/)）。建设资金越来越依赖借债，年内债券发行约 2,960 亿美元（[456x Research，引 Goldman Sachs](https://456xresearch.substack.com/p/the-ai-buildout-enters-the-debt-era)）。

收入也在猛增。Anthropic 10 月底年化收入约 810 亿美元（[FourWeekMBA，引 filing](https://fourweekmba.com/ai-openai-vs-anthropic-run-rates-in-2026-50b-vs-81b-charted/)），OpenAI 约 500 亿，且 9 月到 11 月基本持平（[TechCrunch，引 WSJ](https://techcrunch.com/2026/12/04/openais-annualized-revenue-reportedly-hovers-at-50b/)）。**两个数字不能直接比较**：前者含云渠道分成，后者不含；按总额口径，OpenAI 约为 700 亿（[Axios](https://axios.com/2026/09/29/scoop-openais-annual-recurring-revenue-nears-70b)）。年化收入是用近期收入推算的全年值，不是已实现收入。

2027 年的开支预测从高盛的 1.2 万亿美元（[PYMNTS，引 Goldman Sachs](https://www.pymnts.com/?p=4233514)）到摩根士丹利的 1.6–1.7 万亿（[TIKR，引摩根士丹利](https://www.tikr.com/blog/1-6-trillion-in-hyperscaler-capex-in-2027-up-from-about-1-trillion-per-morgan-stanleys-mike-gapen)），公司范围和租赁处理各不相同。高盛预计 2028 年增速降到 12%。**2027 年市场要回答的是收入能否赶上折旧，不是 AI 有没有用。**

**推翻条件**：三家以上云厂商的自由现金流在扩张期内转正。

### 4. 监管与地缘

- **欧盟**把高风险系统义务推迟到 2027 年 12 月 2 日，嵌入产品的推迟到 2028 年 8 月 2 日（[White & Case](https://www.whitecase.com/insight-alert/eu-ai-omnibus-enters-force-amending-ai-act)）。
- **美国**联邦统一立法停滞，州法继续增加：宽口径从 227 部增到 280 部（[NCSL](https://www.ncsl.org/press-room/details/new-trends-emerge-as-states-refine-ai-legislation)），只算与私营部门直接相关的从 25 部增到 47 部（[Future of Privacy Forum](https://fpf.org/blog/the-state-of-state-ai-legislative-approaches-to-ai-in-2026/)）。
- **中国**人工智能法草案于 2026 年 12 月 28 日首次提请审议，共 81 条（[新华网](https://www.news.cn/20261228/f895464153e04f6c82c9b9446caace8a/c.html)）。“人工智能+”要求 2027 年新一代智能终端和智能体普及率超过 70%（[State Council](https://www.yicai.com/news/102794683.html)），但没有公布指标定义。
- **出口管制与稀土**仍是筹码。中国对稀土新规的暂停只延长到 2027 年 1 月 10 日（[S&P Global](https://www.spglobal.com/energy/en/news-research/latest-news/metals/110926-china-extends-rare-earth-export-suspension-to-january-2027)），是年初第一个要看的日期。

**2027 年**：跨国企业要同时应付三套规则，合规与审计服务受益，小型开发者负担加重。**推翻条件**：欧盟再次推迟，或美国国会通过联邦优先条款。

### 5. 安全与网络攻防

英国 AI 安全研究所测得，前沿模型能完成的网络任务时长约每 4.7 个月翻一番，此前估计为 8 个月（[UK AI Security Institute](https://aisi.gov.uk/blog/how-fast-is-autonomous-ai-cyber-capability-advancing)）。IBM 的样本中，25% 的恶意泄露事件用到了 AI（[GCN，引 IBM Cost of a Data Breach 2026](https://gcn.com/ai-tools-drove-one-four-malicious/21961/)）。美国联邦调查局首次统计涉 AI 投诉，2025 年损失 8.93 亿美元，约占网络犯罪损失的 4%（[PYMNTS，引 FBI](https://www.pymnts.com/news/security-and-risk/2026/fbi-flags-893-million-in-ai-driven-scams/)）。

**2027 年**：漏洞发现速度超过修补速度，中小机构和公共部门最脆弱。**推翻条件**：大规模漏洞从披露到修补的时间明显缩短。

### 6. 社会与信息生态

六国受访者每日使用生成式 AI 的比例两年内从 7% 升到 16% 再到 28%（[Reuters Institute](https://reutersinstitute.politics.ox.ac.uk/generative-ai-and-news-report-2026-standalone-tools-information-infrastructure)）。美国成年人中，担忧多于兴奋的占 52%，上年 50%（[Pew Research Center](https://www.pewresearch.org/?p=274575)）。用得越多并没有更放心。美国中期选举中统计到约 300 条 AI 生成或加工的广告，事后分析没有发现明显影响（[PolitiFact](https://politifact.com/article/2026/nov/09/artificial-intelligence-ads-2026-midterm-election/)）。12% 的美国青少年曾向聊天机器人寻求情感支持（[Pew Research Center](https://www.pewresearch.org/internet/2026/02/24/how-teens-use-and-view-ai/)）。

**2027 年**：未成年人保护和陪伴类产品会是立法重点。**推翻条件**：公众担忧比例降到 45% 以下。

### 7. 环境

谷歌 2025 年用电增长 37%（[Google](https://blog.google/company-news/outreach-and-initiatives/sustainability/2026-environmental-report/)），用水增长 34%（[Axios](https://axios.com/2026/06/30/google-ai-boom-emissions-power-use)），含供应链的总排放增长 18%（[Trellis](https://trellis.net/article/googles-ai-expansion-weighs-heavily-on-climate-goals/)）。这些是公司总量，不全由 AI 造成，2026 年数据要到年中发布。

**2027 年**：矛盾集中在干旱地区用水和燃气自备电源。**推翻条件**：主要云厂商总排放和用电脱钩，且不依赖购买证书。

## 七、2027 年可检验预测清单

全部概率都是我们的判断（假定级），没有取自预测市场。除注明外，截至 2027 年 12 月 31 日判定；数据晚于该日发布的，以首次发布值为准。机器可读版本在 [`data/forecasts.yaml`](data/forecasts.yaml)。

| 编号 | 领域 | 预测 | 概率 | 判定来源 | 提前看什么 |
|---|---|---|---|---|---|
| c1 | 能力 | Epoch 能力指数的美国公开可用前沿在 2027 年底 ≥190（2026 年底为 176.5） | 75% | Epoch ECI 数据文件 | 年中是否已过 186 |
| c2 | 能力 | 同一指标 ≥205，即 2027 年增幅比 2026 年再快约一半 | 15% | Epoch ECI 数据文件 | 连续两个季度单季增幅超过 7 点 |
| c3 | 能力 | 按本研究算法，中国最强模型落后美国的时间在 2027 年底 ≤6 个月（2026 年底为 8.3 个月） | 30% | ai2027/forecast.py 重跑 | 中国新模型发布时与美国同期前沿的差距 |
| c4 | 能力 | METR 在 2027 年内公布某公开模型的 50% 时间跨度 ≥100 小时（任一任务集） | 50% | METR 官网 | METR 是否推出更长任务集 |
| c5 | 能力 | Remote Labor Index 最高自动化率在 2027 年底 ≥70%（2026 年 11 月为 41.3%） | 45% | CAIS 榜单 | 不同厂商模型是否都越过 40% |
| c6 | 学科 | 2026 年 11 月的黎曼猜想 Lean 证明到 2027 年底仍未发现致命漏洞 | 90% | Lean FRO、Mathlib 社区或同行评审 | 人类可读版本的审阅进度 |
| c7 | 学科 | 该证明的论文在 2027 年内被同行评审的数学期刊正式接收 | 25% | 期刊公告 | 可读版本是否投稿 |
| c8 | 学科 | 核心期刊全学科 AI 论文占比（1–9 月口径）2027 年 ≥10.5%（2026 年为 9.66%） | 80% | ai2027/collect.py 重跑 | 2027 年一季度占比 |
| c9 | 学科 | 计算机科学的同口径占比在 2027 年仍 <50% | 85% | ai2027/collect.py 重跑 | 增幅是否回到 2 个百分点以上 |
| c10 | 学科 | NeurIPS 2027 主会有效投稿多于 2026 年的 30,709 篇 | 72% | NeurIPS 官方 | 是否出台每人投稿上限 |
| c11 | 学科 | FDA 在 2027 年 6 月 30 日前批准 zasocitinib | 85% | FDA 公告 | 一季度审评决定 |
| c12 | 学科 | 2027 年底前，没有一款靶点和分子都由 AI 产生的药物获 FDA 批准 | 97% | FDA 公告 | rentosertib 三期进度 |
| c13 | 采用 | 美国普查局 BTOS 的企业 AI 使用率在 2027 年下半年任一期 ≥30%（2026 年 11 月底为 24.7%） | 78% | 普查局 BTOS | 年中是否到 28%–31% |
| c14 | 采用 | 同一指标在 2027 年底前任一期 ≥37% | 10% | 普查局 BTOS | 两个月内升幅超过 3 个百分点 |
| c15 | 采用 | 欧盟企业 AI 使用率 2027 年 ≥42%（2026 年为 32.5%） | 65% | 欧盟统计局 | 各成员国先行公布值 |
| c16 | 采用 | 盖洛普：美国雇员每日使用 AI 的比例在 2027 年三或四季度 ≥22%（2026 年三季度为 16%） | 48% | 盖洛普 | 二季度是否到 20% |
| c17 | 采用 | 中国生成式 AI 用户在覆盖 2027 年底的 CNNIC 数据中 ≥8.5 亿（2026 年 9 月为 7.11 亿） | 60% | CNNIC | 年中报告是否过 7.8 亿 |
| c18 | 采用 | 中国官方在 2027 年底或 2028 年初宣布“人工智能+”70% 普及目标已达成 | 55% | 国务院、发改委或工信部 | 是否公布指标定义 |
| c19 | 成效 | 麦肯锡 2027 年调查中认为 AI 对利润有任何影响的比例 ≥45%（2025 年 39%，2026 年 37%） | 22% | 麦肯锡 | 盖特纳等同类调查 |
| c20 | 成效 | 美国非农劳动生产率 2027 年三季度同比 ≥3.0%（2026 年三季度为 2.4%） | 22% | 美国劳工统计局 | 上半年同比读数 |
| c21 | 成效 | 耶鲁预算实验室 2027 年最后一次更新仍认为 AI 对总体就业没有明显影响 | 65% | Yale Budget Lab | 职业结构变化速度 |
| c22 | 成效 | 斯坦福 ADP 数据中高暴露职业 22–25 岁就业缺口的新读数 ≥22%（2026 年 6 月为 19%） | 52% | 斯坦福数字经济实验室 | 软件和客服类入门招聘 |
| c23 | 成效 | 挑战者公司统计的美国归因于 AI 的裁员，2027 年多于 2026 年 | 65% | Challenger, Gray & Christmas | 一季度累计值 |
| c24 | 投入 | Alphabet、亚马逊、Meta、微软 2027 年资本开支合计 ≥1 万亿美元（公司口径） | 68% | 四家公司财报 | 1–2 月公布的全年指引 |
| c25 | 投入 | 四家中至少一家在 2027 年内下调当年资本开支指引（纯会计口径调整不算） | 37% | 四家公司财报 | 自由现金流与发债规模 |
| c26 | 投入 | 英伟达截至 2027 年 10 月的季度数据中心收入 ≥1,500 亿美元（上年同期为 1,076 亿） | 86% | 英伟达财报 | 存储供给与二季度指引 |
| c27 | 投入 | WSTS 口径 2027 年全球半导体市场 ≥2.3 万亿美元 | 68% | WSTS / SIA | DRAM 合约价是否转跌 |
| c28 | 投入 | OpenAI 或 Anthropic 任一家在 2027 年内披露或被主流媒体报道年化收入 ≥1,500 亿美元 | 75% | 公司文件或主流媒体 | 二季度年化值是否过 1,100 亿 |
| c29 | 投入 | 纳斯达克 100 指数在 2027 年内出现从高点回撤 ≥30%（高点含 2026 年 10 月 6 日的纪录） | 20% | 交易所数据 | AI 相关债券利差 |
| c30 | 能源 | 国际能源署公布的 2026 年全球数据中心用电量 ≥550 TWh（2025 年为 485） | 62% | IEA | IEA 年中电力报告 |
| c31 | 行业 | Waymo 在 2027 年底前公布每周载客 ≥150 万单（2026 年 12 月超过 92.5 万） | 44% | Waymo / Alphabet | 车队是否过 1.2 万辆 |
| c32 | 行业 | 萝卜快跑 2027 年任一季度全无人单量恢复到 ≥320 万 | 35% | 百度财报 | 国内新牌照是否恢复发放 |
| c33 | 行业 | IDC 或 Counterpoint 统计的 2027 年全球人形机器人出货 ≥10 万台 | 30% | IDC、Counterpoint | 上半年是否过 4 万台 |
| c34 | 监管 | 欧盟高风险（附件三）义务在 2027 年 12 月 2 日如期适用，没有再次推迟 | 62% | 欧盟官方公报 | 协调标准发布进度 |
| c35 | 监管 | 美国在 2027 年内通过联邦法律，全面优先于各州 AI 法 | 6% | 国会记录 | 两院是否有同一文本 |
| c36 | 监管 | 中国全国人大常委会在 2027 年内表决通过人工智能法 | 57% | 全国人大 | 二审时间 |
| c37 | 安全 | FBI 公布的 2026 年涉 AI 诈骗损失高于 2025 年的 8.93 亿美元 | 92% | FBI IC3 年报 | 春季发布的年报 |
| c38 | 地缘 | 英伟达在 2027 年任一财季的中国数据中心计算收入 ≥10 亿美元 | 10% | 英伟达财报 | 出口许可与中方采购限制 |

## 八、三种情景

| 情景 | 概率 | 内容 | 判断依据 |
|---|---|---|---|
| **基准** | 58% | 能力继续按 2026 年的节奏推进，采用率稳步上升，投入仍增长但增速回落，成效缓慢显现。 | 云厂商初始指引合计在 1 万亿美元左右；DRAM 合约价走平；美国企业使用率年中到 28%–31%。 |
| **加速** | 14% | 智能体在长任务上变得可靠，企业从试点转向规模化，利润影响在调查中明显抬头，入门岗位收缩扩散到更多行业。 | Remote Labor Index 年中过 60%；调查中有利润影响的企业比例回升到 45% 以上；生产率同比连续两季超过 3%。 |
| **受阻** | 28% | 融资、电力、监管或能源价格中的一项卡住扩张。能力仍在进步，但投资下修，估值回调，中小客户的采用放慢。 | 任一大型云厂商下调资本开支；AI 相关债券利差急升；并网延误扩大；霍尔木兹海峡在 3 月后仍未恢复通航。 |

**哪些变量会互相传导**

1. 融资 → 算力 → 价格：信用利差上升会先压缩新建项目，再影响模型价格和初创公司。
2. 电力 → 地方政治 → 选址：并网延误会把项目推向自备燃气电源和海外。
3. 可靠性 → 采用深度 → 生产率：智能体出错率是从“很多人在用”到“利润改善”的关键一环。
4. 地缘 → 芯片与稀土 → 中美各自的体系：管制越严，两套生态分得越开，重复投资越多。
5. 入门岗位 → 人才梯队：今天少招的新人，是五年后缺少的资深人员。

**2027 年先看什么**

| 时间 | 事件 | 影响哪些判断 |
|---|---|---|
| 1 月 10 日 | 中国稀土新规暂停到期 | 芯片、国防、机器人 |
| 1–2 月 | 四大云厂商公布全年资本开支指引 | c24、c25 和全部情景 |
| 一季度 | zasocitinib 审批结果 | c11 |
| 3 月 | 霍尔木兹海峡是否恢复通航 | 宏观基准 |
| 春季 | 联邦调查局年度网络犯罪报告 | c37 |
| 年中 | 普查局使用率是否到 28.3%–31.3% | c13、c14 |
| 12 月 2 日 | 欧盟高风险义务适用 | c34 |
| 12 月 | 欧盟统计局、CNNIC 年度数据 | c15、c17 |

## 九、反面证据：哪些说法站不住

- **“企业采用已经见顶。”** 不成立。美国使用率 2026 年上半年读数平缓，下半年明显上升。
- **“采用广，所以回报高。”** 没有证据。有利润影响的企业比例两年来停在 37%–39%，高绩效企业只占 6%（[麦肯锡](https://www.mckinsey.com/capabilities/quantumblack/our-insights/the-state-of-ai)）。
- **“中国已经追平。”** 只在用户偏好和部分榜单上成立，在两套更严格的评测上仍差约八个月。
- **“AI 正在造成大规模失业。”** 总量数据不支持。证据限于部分职业的年轻人。
- **“AI 制药成功率更高。”** 一期可能更高，二期没有证据。
- **“算力投资只是泡沫。”** 收入增长是真实的，但投入增长得更快，能否覆盖折旧还没有答案。
- **“成本每年降十倍，所以会越来越便宜。”** 对同等能力成立，最新能力的标价并没有下降。

## 十、检验我们自己的预测能力

仓库 2026 年 9 月的旧报告有六条预测可以在年底核对。五条已有结果，布里尔分数为 0.191（越低越好，一律猜 50% 得 0.25）。平均给出 45% 的概率，实际只有 20% 发生。

| 旧预测（截至 2026 年底） | 概率 | 结果 |
|---|---|---|
| 某前沿实验室年化收入达到 1,000 亿美元 | 75% | [无法判定](https://dealroom.co/news/171343-anthropic-run-rate-revenue-jumps-10b-in-a-month-to-81b/) |
| 彭博新能源财经调查的锂电池包均价不高于 100 美元/千瓦时 | 55% | [未发生](https://chargedevs.com/newswire/bnef-survey-finds-battery-pack-prices-rose-5-in-2026-to-117-kwh/) |
| Palisades 核电站并网 | 60% | [未发生](https://www.axios.com/pro/climate-deals/2026/12/31/holtec-palisades-restart-mode-4-restart-shutdown) |
| Waymo 每周付费载客达到 100 万单 | 30% | [未发生](https://robotetfs.com/waymo-925000-weekly-rides-15-cities) |
| 星舰完成船对船推进剂转移 | 20% | [未发生](https://en.wikipedia.org/wiki/Starship_Propellant_Transfer_Demonstration) |
| 中国稀土新规在 11 月 10 日仍处于暂停或延期 | 60% | [发生](https://www.spglobal.com/energy/en/news-research/latest-news/metals/110926-china-extends-rare-earth-export-suspension-to-january-2027) |

样本太小，不能证明什么，但方向明确：**我们对“年底前达到某个里程碑”偏乐观。** 本报告对这类预测相应下调了概率。

## 十一、局限

- 多数外部数字只读到搜索摘要，可能漏掉原文的限定条件。Quartr 的公司原始文件没有权限，资本开支历史数据来自第三方标准化数据库。
- 2026 全年的 GDP、生产率、就业、公司年报大多要到 2027 年初才发布。
- 行业调查多由咨询公司和厂商发布，样本自选，倾向于高估采用和收益。我们在文中逐一标出。
- 美国 BTOS 的问卷在 2026 年 10 月改过措辞，我们没看到读数跳变，但不能排除影响。
- 中国的企业采用、成效和投资数据缺口最大，相关判断把握较低。
- 能力指数的年底最高分出自 Anthropic 的模型，撰写者也是 Anthropic 的模型。计算脚本和数据都已公开，可以独立重算。
- 预测区间在能力和采用两处是假定的宽度，不是统计推断。

## 复现

```bash
python ai2027/forecast.py
python ai2027/figures.py
```

两条命令都离线运行，分别生成 [`data/results.json`](data/results.json) 和图。重新抓取数据用 `python ai2027/collect.py openalex`（或 `arxiv`、`official`）。最新能力指数文件会随新模型更新，重抓后数字会变化。
