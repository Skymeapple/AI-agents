# 参考文献

检索日期一律为 2027-01-01（本研究的会话日期）。标注“仅摘要”的条目表示本会话
只读到了 arXiv 摘要页或官方代码仓库，没有读到正文；这些条目在报告里只用于支撑
摘要或仓库里明文写着的陈述。

## 路线 1：大模型写算法

- **Romera-Paredes, B. 等（2024）.** Mathematical discoveries from program search with
  large language models. *Nature*. doi:10.1038/s41586-023-06924-6.
  官方代码仓库：https://github.com/google-deepmind/funsearch
  （**本会话未能访问 Nature 正文**；报告中关于 FunSearch 的陈述全部依据官方仓库：
  `bin_packing/` 目录说明它包含“heuristics discovered by FunSearch for online 1D bin
  packing problems”，其骨架的初始 `priority` 函数对应 best fit，并对 OR3 与
  Weibull 5k 两个数据集各提供一份不同的启发式。）
- **Novikov, A. 等（2025）.** AlphaEvolve: A coding agent for scientific and algorithmic
  discovery. arXiv:2506.13131（仅摘要）。摘要明文包含：用 48 次标量乘法完成两个
  4×4 复矩阵相乘，“offering the first improvement, after 56 years, over Strassen's
  algorithm in this setting”；以及“developed a more efficient scheduling algorithm for
  data centers”——**摘要未给出资源回收的百分比**，故本报告不引用该数字。
- **Liu, F. 等（2024）.** Evolution of Heuristics: Towards Efficient Automatic Algorithm
  Design Using Large Language Model. arXiv:2401.02051（仅摘要）。以自然语言的
  “thoughts”与代码共同进化来做启发式自动设计。
- **（2026）** Code Evolution for Control: Synthesizing Policies via LLM-Driven
  Evolutionary Search. arXiv:2601.06845（仅摘要）。把控制策略综合当作代码生成，
  摘要指出强化学习“produces opaque neural network policies that are hard to interpret
  or verify”。
- **（2026）** Coding LLMs Can Be Harnessed to Learn Interpretable Models from Data.
  arXiv:2610.14006（仅摘要）。反复提示编码模型逐条产出规则，在表格与文本数据上
  与专门的规则学习方法竞争，小样本时尤其占优。
- **（2026）** Code-Space Response Oracles: Generating Interpretable Multi-Agent Policies
  with Large Language Models. arXiv:2603.10098（仅摘要）。把多智能体学习里的
  最优响应计算换成让模型写代码。

## 路线 2：从权重里提取算法

- **Michaud, E. J. 等（2024）.** Opening the AI black box: program synthesis via
  mechanistic interpretability. arXiv:2402.05110（仅摘要）。MIPS：用整数自编码器把
  循环网络转成有限状态机，再做布尔/整数符号回归。摘要明文：62 个算法任务中解出
  32 个，其中 13 个是 GPT-4 未解出的（GPT-4 解出 30 个）。本研究的
  `minialgo/extract.py` 是这条流水线的最小可跑版本。
- **（2026）** Weights to Code: Extracting Interpretable Algorithms from the Discrete
  Transformer. arXiv:2601.05770（仅摘要）。摘要把 transformer 上的主要障碍归因于
  “representation entanglement (e.g., superposition)”，并提出用温度退火采样在架构层
  注入离散性。
- **Lindner, D. 等（2023）.** Tracr: Compiled Transformers as a Laboratory for
  Interpretability. arXiv:2301.05062（仅摘要）。反方向：把人写的程序编译成
  transformer 权重，用作可解释性方法的真值。
- **Friedman, D., Wettig, A., Chen, D.（2023）.** Learning Transformer Programs.
  arXiv:2306.01128（仅摘要）。训练一种可被自动转写成程序的 transformer。
- **Udrescu, S.-M., Tegmark, M.（2020）.** AI Feynman: a Physics-Inspired Method for
  Symbolic Regression. *Science Advances*, 6:eaay2631. arXiv:1905.11481（仅摘要）。
  摘要明文：在《费曼物理学讲义》的 100 条方程上全部复原，而当时公开软件只解出 71 条。

## 理论

- **Li, M., Vitányi, P.** An Introduction to Kolmogorov Complexity and Its Applications.
  Springer. Kolmogorov 复杂度不可计算性与 MDL 的标准参考。
- **Blumer, A., Ehrenfeucht, A., Haussler, D., Warmuth, M. K.（1987）.** Occam's razor.
  *Information Processing Letters*, 24(6), 377–380. doi:10.1016/0020-0190(87)90114-1.
- **Shalev-Shwartz, S., Ben-David, S.（2014）.** Understanding Machine Learning: From
  Theory to Algorithms. Cambridge University Press. 第 7 章给出本报告第 3.2 节所用的
  可数假设类（描述长度）泛化界的教科书形式。

## 各场景的真值与常量来源

- **物理常数**：标准重力加速度 g = 9.80665 m/s²（国际计量大会第三届会议定义值）；
  摩尔气体常数 R = 8.314462618 J/(mol·K) 与 Stefan–Boltzmann 常数
  σ = 5.670374419×10⁻⁸ W/(m²·K⁴)（CODATA 2018，均为 SI 定义值推导量）。
- **太阳常数** S₀ = 1361 W/m²：Kopp, G., Lean, J. L.（2011）. A new, lower value of
  total solar irradiance. *Geophysical Research Letters*, 38, L01706.
  doi:10.1029/2010GL045777。
- **气候反馈量级**：IPCC AR6 WG1 第七章给出的净反馈参数评估值（约
  −1.16 W/(m²·K)）被用来校准零维模型的反馈强度量级；本研究的模型是玩具模型，
  不宣称复现该评估值。
- **ATC 派工规则**：Vepsalainen, A. P. J., Morton, T. E.（1987）. Priority rules for job
  shops with weighted tardiness costs. *Management Science*, 33(8), 1035–1047.
  doi:10.1287/mnsc.33.8.1035。
- **cart-pole 动力学**：Barto, A. G., Sutton, R. S., Anderson, C. W.（1983）. Neuronlike
  adaptive elements that can solve difficult learning control problems. *IEEE
  Transactions on Systems, Man, and Cybernetics*, SMC-13(5), 834–846.
  doi:10.1109/TSMC.1983.6313077。
- **期权定价**：Black, F., Scholes, M.（1973）. The pricing of options and corporate
  liabilities. *Journal of Political Economy*, 81(3), 637–654. doi:10.1086/260062。
  极简算法里用的 logistic 近似 Φ(x) ≈ 1/(1+exp(−1.702x)) 是心理测量学中常用的
  logistic–正态匹配形式，最大绝对误差约 0.01。
- **Pribnow 盒共识序列 TATAAT**：大肠杆菌 σ⁷⁰ 启动子 −10 区的经典共识序列；本研究
  只用它当合成数据的模板，不对真实启动子作任何断言。

## 本仓库内的相关材料

- `research/hfm-projects/PROBLEM-CLASSES.md`：已把 FunSearch / AlphaEvolve 归为
  “在程序空间里进化启发式”一类问题方法。其中引用了 AlphaEvolve 在数据中心回收约
  0.7% 计算资源的说法；本研究未能从该论文摘要核实这个数字，故本报告不使用它。
- `aisci-verifiers/aisci/verifiers.py`：已有一个针对双线性矩阵乘法算法的验证器，
  与本报告第 10 节讲的“评估器优先”是同一个思路。
- `world-understanding/`：同一仓库里关于“学习机器如何建立世界模型”的研究，其 E4
  （叠加）与 E5（grokking 时出现稀疏傅里叶码）两个实验，与本报告第 3.5、7 节讲的
  可提取性前提直接相关。
