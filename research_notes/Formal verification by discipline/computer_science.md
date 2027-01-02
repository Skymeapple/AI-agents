# 计算机科学与系统：离“100% 形式化验证”还有多远

检索日期：2027-01-01。分级：L1 教科书算法；L2 真正在用的关键部件（内核、编译器、TLS 等）；L3 所有已部署系统；L4 默认就带证明。
标注：无标注的数字，我打开过原文或原仓库；【未核实】只见于搜索摘要；【自计】是我对仓库某个提交的统计；【推断】是我的判断。

## 一、结论

1. **写证明不再是主要瓶颈，写对规范才是。** 2026 年 AI 已把证明做到真实软件的机器码。AlphaProof Code 用约 400 万行 Lean 验证了 [libsignal 的机器码](https://arxiv.org/pdf/2612.26424)，人力约 20 人周。作者同时写明，证明便宜了，“规范仍然难”。
2. **L1 多数子领域已有样板、剩下主要是补齐，L2 有多个完整样板但覆盖零散，L3 刚起步，L4 没有实现。** 没有找到任何一个子领域达到 L3。
3. **“已验证”几乎都带条件。** 硬件、操作系统模型、编译器或规范总有一层靠信任。多数证明只覆盖安全性（不崩溃、不越权），不覆盖活性、时序侧信道和性能。
4. **最快路径【推断】**：先固定并公开评审少数公共语义（Arm、x86、RISC-V、Linux 进程、C/Rust），再用现成测试当第一批规范，直接对二进制做证明并按依赖复用，最后才补完整功能规范。

### 三类内容的边界

| 类别 | 例子 | 能否到 100% |
|---|---|---|
| (a) 可证明 | 算法正确性与复杂度、编译器保语义、内核符合规范、电路符合指令集 | 能，但只相对于给定规范 |
| (b) 可形式化但不可证明 | 硬件与设备模型、密码学困难性假设、Dolev-Yao 攻击者、网络模型 | 只能当公理；可以测试，不能证明 |
| (c) 原则上不可证明 | 规范是否符合用户意图、芯片是否按模型工作、AI 系统“是否安全/有用” | 不计入 100% |

另有理论上限：任意程序的非平凡语义性质不可判定（Rice 定理），所以 L3 不可能有通用的自动判定法，只能逐个系统证明，必要时改代码。

## 二、证明成本：人工时代与 AI 时代

| 项目 | 被验证对象 | 证明规模 | 投入 | 来源 |
|---|---|---|---|---|
| seL4（人工） | 约 8,700 行 C | 10 万行以上（统计口径不一，CSLib 文称规范加证明约 48 万行） | 11、20、22 人年三种说法 | [AlphaProof Code 文](https://arxiv.org/pdf/2612.26424)、[Stepwise](https://arxiv.org/pdf/2603.19715)、[OS 综述](https://arxiv.org/pdf/2610.11471)、[CSLib](https://arxiv.org/pdf/2602.04846) |
| CompCert（人工） | C 编译器 | 10 万行 Rocq，约为实现的 8 倍 | 6 人年 | [2511.17330](https://arxiv.org/pdf/2511.17330)、[已部署系统综述](https://arxiv.org/pdf/2301.02206) |
| SeKVM（人工） | 改造 KVM | 改动 1.5K 行 | 改造 1 人年 + Coq 2 人年 | [同上综述](https://arxiv.org/pdf/2301.02206) |
| IronFleet IronRSL（人工） | Paxos 实现 | — | 3.7 人年（二手引用） | [2606.02019](https://arxiv.org/pdf/2606.02019) |
| xv6（AI） | 6,657 行 C/汇编，8,725 条指令 | 约 160 万行 Rocq | 2 人，102 天；4.702 亿输出 token、1761 亿输入 token（多为缓存）；订阅费不到 3,000 美元，另加云主机 | [2609.04043v4](https://arxiv.org/pdf/2609.04043) |
| libsignal（AI） | 约 24.6 万条 AArch64 指令 | 约 400 万行 Lean；受信任部分约 3 万行 | 约 20 人周；算力费用未披露 | [2612.26424](https://arxiv.org/pdf/2612.26424) |
| OSS-Fuzz 库（AI） | 123 个库的 239 个入口 | 约 1.8 亿行 Rocq；典型 60 万行对应中位 1.8 万条指令 | “几周”；单个证明可达数亿 token | [Anthropic 原文](https://www.anthropic.com/research/formal-verification) |
| etcd（AI） | 约 3.2 万行 Go | 约 100 万行 Lean | 约 87 天 | [Holt](https://arxiv.org/pdf/2612.15270) |
| SymCrypt（AI 辅助） | 16.7K 行 Rust | 237K 行 Lean | 难证明任务每个 15.4 至 39.5 美元 | [2609.15648](https://arxiv.org/pdf/2609.15648) |
| Unute Wasm 编译器（AI） | 约 4K 行编译器，约 2.4K 行规范 | 约 5 万行 Rocq | 生成证明约 20 小时 | [2612.42643](https://arxiv.org/pdf/2612.42643) |

按上表自算，证明与代码之比：xv6 约 240:1，etcd 约 30:1，SymCrypt 约 14:1。直接对机器码做证明更长，但不必信任编译器。各项目性质强度不同，不能直接换算成“提速多少倍”。

**关于“1.8 亿行 Rocq 对一个 RISC-V 二进制”的说法：原文找到了，但转述有误。** [Anthropic Frontier Red Team 与 Theorem 的原文](https://www.anthropic.com/research/formal-verification)（2026-10-22）说的是 239 个入口、123 个库合计约 1.8 亿行，不是单个二进制。证明的是：输入小于 64 MB 时不崩溃，且程序为单线程静态 RISC-V。部分程序先由 Claude 打过补丁。原文明说这不等于没有 bug。[公开仓库](https://github.com/theorem-labs/oss-verify-proofs)目前只有 34 个库、105 个入口，并称其 Linux 模型“尽力而为、并不完整”。

## 三、分子领域

### 1. 操作系统与虚拟机监控器

- **已完成**：
  - [seL4](https://github.com/seL4/docs/blob/master/projects/sel4/verified-configurations.md)（Isabelle）在 Arm、RISC-V、x64 的多个配置上有 C 级功能正确性证明。AArch64 已含完整性和保密性；只有 AArch32 列出了二进制级正确性；x64 只有功能正确性。
  - [xv6](https://arxiv.org/pdf/2609.04043)（Rocq/Iris）覆盖多核、中断、DMA、断电崩溃，直接证到 ELF 二进制，发现 11 个内核 bug。
- **进行中**：seL4 的 MCS（混合关键性）证明仍在做，[IOMMU 和启动过程未覆盖](https://github.com/seL4/docs/blob/master/projects/sel4/verified-configurations.md)。[Asterinas vostd](https://github.com/asterinas/vostd)（Verus）自述仍在进行，集中在内存管理和同步。
- **生产部署**：AWS Nitro Isolation Engine（Isabelle）据称有 26 万至 33 万行证明【未核实，官方页面无法打开】。
- **差距**：L1 已有样板；L2 微内核和小型监控器可做；L3 未见完整的 Linux、Windows 级内核验证。xv6 只有 6,657 行，且[不证活性](https://arxiv.org/pdf/2609.04043)。
- **瓶颈**：并发和弱内存、设备驱动模型、代码不断变化后的重证。
- **最快路径**：隔离层（监控器、微内核）→ 内存管理与系统调用入口 → 驱动放进隔离域 → 大内核按模块替换。

### 2. 编译器、语言语义、证明检查器

- **已完成**：CompCert（见上表）；[CakeML](https://github.com/CakeML/cakeml)（HOL4）连同自举后的编译器一起证明；[Unute](https://arxiv.org/pdf/2612.42643) 完整实现 Wasm 1.0，作者称为首个已验证的 Wasm 编译器。
- **AI 写的编译器证明**：CertiCoq 的 ANF 变换约 [7,800 行 Rocq，约 96 小时](https://arxiv.org/pdf/2602.20082)；相近的 CPS 证明此前由专家做了几个月。[Axon](https://arxiv.org/pdf/2605.01660) 由 Claude Code 写出代码和全部证明。
- **规范写错的实例**：Unute 团队最初让 AI 连规范一起写，得到约 10 万行机器检查过的证明，并通过全部 Wasm 规范测试，但[规范有细微错误，保证因此失效](https://arxiv.org/pdf/2612.42643)。
- **信任根本身没有封闭**：
  - [MetaRocq](https://github.com/MetaRocq/metarocq) 的检查器已证正确完备，但一致性依赖“强规范化”这一假设。
  - [Lean4Lean](https://arxiv.org/pdf/2403.14064) 只证了 Lean 内核的一部分，并因此发现过一个可靠性 bug；仓库 Theory 与 Verify 目录中仍有约 22 处 sorry【自计，提交 d0d21c1】。
  - 2026 年底对 Isabelle 的测试[发现了可以证出 False 的缺陷](https://arxiv.org/pdf/2612.26284)。
- **差距**：L2 有完整样板；L3 的 GCC、LLVM、V8 等没有端到端证明。由哥德尔第二不完备定理，证明系统不能无条件证明自身一致，这一层只能靠多个独立检查器互校。
- **最快路径**：稳定语义（SpecTec/WasmCert、CompCert C、Rust 子集）→ 小而完整的已验证后端 → 对大编译器逐次做翻译验证，或绕开编译器直接验二进制。

### 3. 硬件

- **已完成**：
  - Arm 用 [ACL2 加工业等价检查器](https://arxiv.org/pdf/2507.19010)验证算术单元，已有成熟流程。
  - [首个乱序多核对弱内存 RISC-V 指令集的证明](https://arxiv.org/pdf/2607.18727)（Rocq，大量使用 LLM）；不含缓存实现、寄存器重命名和超标量执行，也不支持指令栅栏与混合宽度访问。
  - [TheoremV](https://arxiv.org/pdf/2611.36857) 对照 Sail 证明了 PicoRV32 和修复后的双发射乱序 RIDECORE，共发现 1 个和 10 个 bug。
- **差距的直接证据**：在 MegaBOOM 上，[Dovetail 只证出 25 条设计者断言中的 10 条](https://arxiv.org/pdf/2612.25480)，单体模型检查只有 4 条。这还只是断言，不是整核正确性。
- **AI 直通硅片**：[Salt](https://arxiv.org/pdf/2608.21356) 一人五周从应用做到 RISC-V 流片提交。作者说明部分环节只有 SAT 检查，且尚无实物芯片。
- **不可证明部分**：制造缺陷、模拟电路、时序与功耗只能测量。
- **最快路径**：浮点和整数单元 → 顺序核 → 乱序核加缓存一致性 → 整个 SoC。瓶颈是 Verilog 语义、大状态空间和商业 RTL 不公开。

### 4. 密码学与零知识虚拟机

这是 L2 最接近完成的子领域。

- **原语**：
  - [HACL\*/EverCrypt](https://github.com/hacl-star/hacl-star)（F\*）覆盖 Curve25519、AES-GCM、SHA-2/3 等，已进入维护模式。
  - AWS-LC [明说只有部分算法、部分平台经过验证](https://github.com/awslabs/aws-lc-verification)。
  - [mlkem-native](https://github.com/pq-code-package/mlkem-native) 的 AArch64 和 x86_64 汇编用 HOL Light 证到功能正确与常数时间；C 部分只证内存和类型安全。
- **协议**：libsignal 首次在未改动的编译产物上证明安全性质。[不含群聊、多设备、时序泄漏和后量子自愈](https://arxiv.org/pdf/2612.26424)。
- **AI 生成的整套协议栈**：[Ada/SPARK 实验](https://arxiv.org/pdf/2607.14340)做了 TLS 1.3、IKEv2 等，但协议栈只证“无运行时错误”，没有协议正确性。其中 SSH 的密钥字段写反，所有证明仍然通过。
- **zkVM / EVM**：[OpenVM](https://github.com/openvm-org/openvm-fv) 的 45 条 RV32IM 指令已在 Lean 中证明符合规范（约束提取和参考模型仍需信任，作者说明没有完备性方向）。[Blanc](https://arxiv.org/pdf/2610.19764) 直接对 8 份已部署的 EVM 字节码做证明，AI 用时 15 天。[ArkLib](https://github.com/Verified-zkEVM/ArkLib) 在建 SNARK 通用理论。SP1 的 62 条指令证明【未核实】。
- **不可证明部分**：离散对数、格问题等困难性假设。无条件证明它们会推出 P≠NP 一类未决结论。
- **最快路径**：后量子原语 → TLS/X.509 的规范与机器码 → 侧信道模型 → 证明系统的可靠性理论与电路对接。

### 5. 分布式系统与数据库

- **已完成**：[IronFleet](https://github.com/microsoft/Ironclad/tree/main/ironfleet)（Dafny，含活性）、[Verdi Raft](https://github.com/uwplse/verdi-raft)（Rocq）；[Cedar](https://arxiv.org/pdf/2407.01688) 授权语言用 1,673 行 Lean 模型加 5,714 行证明，再用差分测试对接 Rust，**所以 Rust 产品代码本身并未被证明**。
- **2026 进展**：
  - [Holt](https://arxiv.org/pdf/2612.15270) 证明了 etcd 约 3.2 万行 Go，但最大的定理依赖 138 条受信任规范；其中 Raft 库单独的定理为 0 条。其他原型系统每个 3.4 至 24.5 小时、10 亿至 65 亿 token。
  - [Tagides](https://arxiv.org/pdf/2612.50512) 对 110 篇共识论文各跑一次，建模 93 篇（84.5%），证出安全性 37 篇（33.6%）。这是目前**最接近 L3/L4 的量化指标**，但只涉及协议模型。
- **差距**：协议层 L2 接近；实现层只有个例；未找到完整 SQL 数据库或云服务的端到端证明。TLA+ 多用于有界模型检查，不等于证明。
- **最快路径**：协议模型 → 用现有线性一致性测试当规范证明实现 → 消去受信任库规范 → 活性与性能。

### 6. 算法与复杂度理论

- **官方库还小**：[CSLib](https://arxiv.org/pdf/2602.04846) 计划 2026 年底覆盖典型本科算法课的许多算法和计算理论课的大部分模型，2027 年转向复杂度、并发、随机与量子算法。当前约 6.7 万行 Lean、0 处 sorry【自计，提交 a37aa67】。
- **社区库增长极快**：[cslib-frontier](https://github.com/cslib-community/cslib-frontier) 约 1,190 万行 Lean，主目录未见 sorry 证明【自计，提交 7e1ee85，含测试，未编译复核】。行数不代表覆盖率，它自己的教材审计更有用：

| 教材（项目自审） | 完整覆盖 | 部分覆盖 | 缺失或未找到 |
|---|---|---|---|
| [Open Data Structures](https://github.com/cslib-community/cslib-frontier/blob/main/results/morin-2019.md)（本科） | 50 | 144 | 226 |
| [Arora–Barak 草稿](https://github.com/cslib-community/cslib-frontier/blob/main/results/arora-barak-2007.md)（研究生） | 240 | 93 | 29 |
| [Boneh–Shoup](https://github.com/cslib-community/cslib-frontier/blob/main/results/boneh-shoup-2023.md)（研究生） | 310 | 136 | 466 |

  【自计：按审计表的行统计，含定义和部分习题，快照早于当前提交；“部分”多指计算模型不同】
- **标志性定理**：Cook–Levin 在 Isabelle、Rocq、Lean 都有；[描述复杂性库](https://arxiv.org/pdf/2609.18261)含 Karp 的全部 21 个问题。[complexitylib](https://github.com/elazarg/complexitylib) 声称已证 PCP 定理【项目自述】。[MIP=NEXP、图同构拟多项式时间、CSP 二分定理](https://github.com/cslib-community/cslib-frontier/blob/main/ROADMAP.md)仍在待办清单。
- **差距**：L1 没有公认的难点，但那本本科教材按严格口径只完整覆盖约 12%（50/420），尚未完成；L2 各书差异很大（完整覆盖约三分之一到三分之二）；L3 差距大，[2026 年综述](https://arxiv.org/pdf/2612.18470)仍称成熟的机械化复杂度基础是长期目标。
- **瓶颈**：统一的机器模型与精确运行时间；大量 AI 代码的重复与审阅。
- **最快路径**：统一 Word RAM 与多带图灵机接口 → 补齐本科教材 → 研究生教材 → 会议论文投稿时附证明。

### 7. AI 系统

- **神经网络验证**：[VNN-COMP 2026](https://arxiv.org/pdf/2611.24114) 有 11 支队伍，列出的最大网络为 1.38 亿参数（VGGNet16，扩展赛道）。验证的是局部鲁棒性等窄性质，工具本身多数不产出可由证明助手检查的证明。[TorchLean](https://arxiv.org/pdf/2602.22631) 在 Lean 中统一网络语义与证书检查。
- **AI 写已验证代码**（基准，不是完成率）：

| 基准 | 最好结果 | 说明 |
|---|---|---|
| [Vero](https://arxiv.org/pdf/2608.13522) | 43 个仓库完全解出 24 个 | 每完全解出一个约 116 美元；最难的仓库一条也没证出 |
| [AutoSpec](https://arxiv.org/pdf/2611.37395) | 159 题解出 73.0% | 较难一档为 50.0% |
| [ProofCoder](https://arxiv.org/pdf/2611.14106) | 280 题，成功率从 47% 升到 60% | 成本约为前一系统的一半 |
| [Stepwise](https://arxiv.org/pdf/2603.19715) | seL4 定理最高 77.6% | 长证明明显更差 |

- **基准自身的规范也会错**：审计发现 [CLEVER 的 161 条中 80 条参考规范可能有误](https://arxiv.org/pdf/2605.23772)。
- **不可证明部分**：大模型“诚实、无害、正确”没有公认规范，属于 (c)。可证的是外围：权限、沙箱、推理内核、训练代码的数值语义。
- **最快路径**：不求证明模型本身，改为让模型输出附带证明，由小型可信检查器把关。

## 四、L1–L4 差距汇总

| 子领域 | L1 | L2 | L3 | L4 |
|---|---|---|---|---|
| 操作系统 | 有完整样板 | 微内核有，通用内核无 | 远 | 无 |
| 编译器与语义 | 基本完成 | C、ML、Wasm 1.0 有 | 主流编译器无 | 个例 |
| 硬件 | 顺序小核有 | 算术单元成熟，乱序核起步 | 远；受商业保密限制 | 无 |
| 密码学 | 原语基本完成 | 最接近，缺完整 TLS 与侧信道 | 部分 | 个别库 |
| 分布式 | 经典协议完成 | etcd 为首个大样板 | 远 | 协议论文 33.6% 可自动证出 |
| 算法与复杂度 | 无难点但未完成（50/420 完整覆盖） | 三分之一到三分之二，不均匀 | 差距大 | 无 |
| AI 系统 | 小网络可做 | 只有窄性质 | 大模型无规范 | 无 |

除给出数字的格子外，均为定性判断【推断】。

## 五、跨子领域的瓶颈与建议顺序

1. **规范**：规范没有“证明器”。可用的补救是注入错误测试、双份独立规范、从论文和标准逐条对照、反空真检查。
2. **公共语义**：Arm、x86、RISC-V、Linux、设备模型被所有项目重复使用，投入回报最高。
3. **复用**：Anthropic 实验中，共享证明[让 token 减少 17%](https://www.anthropic.com/research/formal-verification)；libsignal 重写证明库后，证明[从 960 万行压到约 400 万行](https://arxiv.org/pdf/2612.26424)。
4. **维护**：xv6 源码更新 26 次，每次需改的规范与证明[中位数为 2,822 行](https://arxiv.org/pdf/2609.04043)，多为机械改动。
5. **信任根**：多个独立内核互校，并公开公理清单。

**时间判断【推断，不是测量】**：已有的单系统实测是 3 至 4 个月完成一个小内核或数万行服务。因此 L1 和 L2 的“选定关键部件清单”以年计是合理的；L3 取决于成本下降和规范供给，现有数据不足以给出可靠年份。[Theorem 的路线图](https://theorem.dev/blog/verified-software-stack/)（2026-09-29）估计：每年 1 亿美元、合计约 1.34 亿美元，到 2027 年底可验证 nixpkgs 95% 的机器码。前提是验证速度每两个月翻倍，且下游软件复用共享库的证明。它只涉及内存安全、不崩溃、不挂起等通用性质，不含完整功能规范，不应当作 L3 的完成日期。

## 六、未找到与不确定

- Theorem 的路线图原文后来打开核对过：当前价约每 KB 机器码 40 美元；nixpkgs 共约 150 GB 机器码，复用证明时按当前价约 64 亿美元，不复用约 1,900 亿美元。这是厂商自己的模型推算，成本外推自 36 个 0.5–2.5 KB 的小程序。
- Anthropic 原文附录 PDF 同样未能打开；“共写约 10 亿行、其中 1.8 亿行通过”未核实。
- Atmosphere（Verus）的 3.32:1 证明代码比、少于 2.5 人年，只见于搜索摘要；其 README 仍写着要恢复内核 init 的验证。
- Nitro Isolation Engine 行数有 25 万、26 万、33 万三种说法，未能核对。
- CertiKOS 单独核对的只有综述中的投入数字；RustBelt 与 Rust 标准库验证的现状、AWS 使用 TLA+ 的规模、HOL4/Mizar/Agda 在本组的专门进展：未逐一打开原文，不下结论。
- 未找到：libsignal 与 OSS-Fuzz 项目的总费用；主流浏览器、Linux 内核、完整 SQL 数据库、GPU 驱动的端到端证明；大语言模型级别的完整鲁棒性证明。检索方式：网页搜索加 arXiv 与 GitHub 站内限定搜索，每个主题一至两轮，不能当作不存在的证据。
- seL4 人年口径冲突（11、20、22），差异可能来自是否计入框架与探索工作。
