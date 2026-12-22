# Features Are Relative to the Data, Mechanisms to the Weights: A Swap-and-Closure Test for the Units of Interpretation

**Target venue:** ICLR (main track, interpretability)

## Abstract

Mechanistic interpretability describes networks in terms of *features* (directions in activation space, now usually the latents of a sparse autoencoder) and *circuits* (weighted connections between features). Whether these are the right units is usually argued by inspection of what the units look like. We instead ask what a unit is a function *of*. We work in a small setting where the answer can be computed: sparse non-negative factors linearly embedded at a site and read by downstream ReLU units. We separate two things a unit has, a write direction and a read direction, and prove three elementary statements. (1) Data that never show two factors apart fix the write direction of a merged latent but leave its read direction free along one parameter. (2) Any unit-finder that sees the model only through activations or input-output pairs on the data support returns the same units for readers that differ off the support. (3) A merged latent is faithful on the full input cone for a reader only at one value of the free parameter, and that value differs between readers; a pair must therefore be split whenever two readers weight it differently, however rarely the factors occur apart. We turn these into two measurements, a *swap test* (change the data with the model fixed, or the model with the data fixed, and see which change moves the units) and a *closure test* (compare splice-in faithfulness on the fitting distribution with faithfulness on isolating inputs). In CPU-scale experiments with ground truth, SAE latents fitted on independent versus perfectly co-occurring factors share no near-identical unit (matched fraction 0.000 against 1.000 across seeds on independent data), while swapping the reader leaves them at the seed floor (0.594 against 0.584). A dictionary with exactly as many latents as factors merges pairs once they co-occur 90–95% of the time. On-distribution splice error then stays at or below 0.005 while error on isolated factors reaches 0.083–0.373. A network trained on the same data still separates the pair at 99% co-occurrence (distinction index 0.979) when no SAE of any tested width does; this is a *mismatch window*. Transcoders close most of the window (0.031 versus 0.216–0.643) but fail at 100% co-occurrence, as statement (2) requires. We conclude that "feature" is a three-place relation between a model, a data distribution and a consumer, and that features are adequate units exactly when the co-occurrence structure of the data matches the read structure of the weights, a condition that can be tested. We give a protocol for running the tests on language models; we did not run it.

## 中文摘要

机制可解释性用“特征”（激活空间中的方向，如今通常是稀疏自编码器的隐变量）和“回路”（特征之间的加权连接）来描述神经网络。这些是否是正确的分析单位，通常靠观察单位“看起来像什么”来论证。本文改问：一个单位究竟是什么的函数？我们在一个可以算出答案的小型设定中工作：稀疏非负因子线性嵌入某一层，下游由 ReLU 单元读取。我们区分单位的两个组成部分——写方向与读方向——并证明三个初等命题：（1）如果数据中两个因子从不单独出现，数据只能确定合并隐变量的写方向，其读方向留有一个自由参数；（2）任何只通过数据支撑集上的激活或输入输出来观察模型的单位发现方法，对在支撑集之外不同的下游读取器会给出相同的单位；（3）合并隐变量只在自由参数取某一个值时才对某个读取器在整个输入锥上忠实，而不同读取器要求的值不同，因此只要有两个读取器对这对因子的权重不同，这对因子就必须被拆开，无论它们单独出现多么罕见。我们把这些命题变成两个测量：“交换测试”（固定模型换数据，或固定数据换模型，看哪种改变会移动单位）与“闭合测试”（比较在拟合分布上与在孤立因子输入上的拼接忠实度）。在带有真值的 CPU 规模实验中，在独立因子与完全共现因子上拟合的 SAE 隐变量之间没有近似相同的单位（匹配比例 0.000，而独立数据上不同随机种子之间为 1.000），而更换读取器则使其停留在种子基线（0.594 对 0.584）。隐变量数恰好等于因子数的字典在共现率达到 90–95% 时就把因子对合并；此时分布内拼接误差不超过 0.005，而孤立因子上的误差达到 0.083–0.373。在同样数据上训练的网络在 99% 共现时仍能区分这对因子（区分指数 0.979），而所有测试宽度的 SAE 都不能，我们称之为“失配窗口”。Transcoder 能弥合窗口的大部分（0.031 对 0.216–0.643），但在 100% 共现时失败，正如命题（2）所要求。结论是：“特征”是模型、数据分布与下游使用者之间的三元关系；当且仅当数据的共现结构与权重的读取结构一致时，特征才是合适的单位，而这一条件是可以检验的。我们给出了在语言模型上运行该测试的方案，但没有实际运行。

## 1 Introduction

The working vocabulary of mechanistic interpretability has two nouns. A *feature* is a direction in activation space that stands for something; a *circuit* is a set of features joined by weights that computes something (Olah et al., 2020). Because individual neurons are polysemantic, and superposition gives a reason to expect that (Elhage et al., 2022), the field moved its features off the neuron basis and onto the latents of sparse autoencoders (SAEs) trained to reconstruct activations (Cunningham et al., 2023; Bricken et al., 2023). Circuits are now built from those latents (Marks et al., 2024) or from the latents of transcoders, which reconstruct a layer's output from its input (Dunefsky et al., 2024; Ameisen et al., 2025).

Whether these are the right units has become an open question in the field's own review of itself (Sharkey et al., 2025). The evidence against is by now varied. Larger SAEs do not refine a fixed set of latents but re-carve it, so there is no canonical dictionary size (Leask et al., 2025). Latents absorb each other when the underlying features form a hierarchy (Chanin et al., 2024) and blend when correlated features outnumber latents (Chanin et al., 2025). Two SAEs that differ only in their seed share a minority of their latents at scale (Paulo & Belrose, 2025). SAEs trained on different corpora carve the same model differently (Kissane et al., 2024), and SAEs score about as well on random transformers as on trained ones under standard metrics (Heap et al., 2025). A second line of work responds by moving the unit out of activation space altogether, into the parameters (Braun et al., 2025; Bushnaq et al., 2025).

These results share a pattern that is rarely stated directly. Each shows SAE latents changing when something *other than the model's computation* changes: the width, the seed, the corpus. This paper asks the question in that form. A unit is the output of a procedure; what are the procedure's inputs, and which of them does the output actually depend on? An SAE trained at a site sees the distribution of activations there. That distribution is the push-forward of the data distribution through the upstream weights. It contains nothing about the downstream weights. A circuit, on the other hand, is a statement about weights. So "feature" and "circuit" are fitted to different objects, and the question "are features the right units?" becomes the question of when a decomposition fitted to the data's co-occurrence statistics agrees with a decomposition determined by what the weights read.

We make this precise in the smallest setting that has the structure, and then measure it.

**Contributions.**

1. *A formal account of what a unit depends on* (Section 3). We treat a unit as a pair of a read direction and a write direction. We prove that on-support data determine the write direction of a merged latent and leave the read direction with one free parameter (Proposition 1); that activation-only and input-output-only unit-finders cannot distinguish readers that agree on the support (Proposition 2); and that the free parameter has exactly one faithful value per reader, so that a pair of factors can be merged without loss if and only if all readers weight it in the same ratio (Proposition 3). This gives a definition of the mechanism's own partition of the factors, independent of the data distribution.
2. *Two tests* (Section 4). The swap test attributes variation in a unit set to the data or to the model. The closure test measures the gap between splice-in faithfulness on the fitting distribution and on inputs that isolate factors. Both are defined on units as functions of the input, so they apply to any unit-finder.
3. *Experiments with ground truth* (Section 5) on SAEs, transcoders and the neuron basis, covering hand-built readers and trained networks. We measure the co-occurrence level at which a full-width dictionary stops resolving a pair, show that on-distribution faithfulness does not reveal this, and identify a mismatch window in which a trained network has learned a distinction that the dictionary fitted to the same data has not.
4. *A protocol with falsifiable predictions* for running both tests on language models (Section 6.2). We did not run it.

The contribution is a clarification with a measurement attached, in a toy setting. It does not show that the mismatch occurs in any language model.

## 2 Related Work

**Features and circuits as units.** Olah et al. (2020) proposed features and circuits as the objects of study. Elhage et al. (2022) showed that small ReLU networks store more sparse features than they have dimensions, which made the neuron basis an unlikely home for features. Cunningham et al. (2023) and Bricken et al. (2023) used sparse dictionary learning to recover an overcomplete feature basis. Marks et al. (2024) built causal graphs over SAE latents. Dunefsky et al. (2024) introduced transcoders so that connections between latents pass through a layer's weights and not through its activations on a particular input, and Ameisen et al. (2025) built attribution graphs on a replacement model made of transcoders. Engels et al. (2024) showed that some representations are irreducibly multi-dimensional, which questions the one-direction-per-feature form of the unit; we do not address that form of the question here.

**Evidence that SAE latents are not canonical.** Leask et al. (2025) show with meta-SAEs and stitching that latents of a larger SAE decompose into latents of a smaller one and that smaller SAEs are incomplete. Chanin et al. (2024) identify feature absorption and Chanin et al. (2025) identify feature hedging, in which a narrow SAE blends correlated features. Hedging is the closest prior phenomenon to ours: it shows that correlation in the data changes what a narrow dictionary learns. We differ in three ways. Our main dictionary is not narrow (it has exactly as many latents as there are factors and still merges). We relate the merge to the downstream weights and give the condition under which it is harmless. We compare against a model trained on the same data. Paulo & Belrose (2025) measure seed dependence; Kissane et al. (2024) show corpus dependence on a refusal direction; Heap et al. (2025) show that standard SAE metrics do not separate trained from random transformers. Nanda et al. (2025) report negative results for SAEs on out-of-distribution probing.

**Units fitted to computation.** Braun et al. (2024) train SAEs end-to-end on the model's output distribution so that latents are selected for functional importance. Farnik et al. (2025) add a penalty that sparsifies the Jacobian between input and output latents of a layer. Paulo et al. (2025) argue that transcoder latents are more interpretable than SAE latents. Braun et al. (2025) and Bushnaq et al. (2025) decompose parameters directly. All of these let the downstream computation influence the unit. Proposition 2(b) marks what the data-driven members of this family still cannot see, and Experiment C measures it.

**Identifiability and abstraction.** Méloux et al. (2025) show by enumeration on small MLPs that circuits and their interpretations are not unique under current criteria. Geiger et al. (2025) give the causal-abstraction framework in which a high-level model is faithful if interventions commute with the abstraction map. Our closure test is an instance of that requirement restricted to one site and to interventions that isolate factors; what we add is the explicit dependence of the answer on the distribution the units were fitted on.

## 3 Model and Theory

### 3.1 Setting

A *site* carries activations a ∈ ℝ^d. Inputs are described by K non-negative *factors* z ∈ ℝ^K, embedded linearly: a = Az, with A ∈ ℝ^{d×K} of full column rank. Downstream, the network depends on a only through *readers*: rows of W ∈ ℝ^{m×d} followed by a nonlinearity, y = σ(Wa − b). Write C = WA ∈ ℝ^{m×K} for the readers expressed in factor coordinates. A data distribution P over z has support S; the *full domain* is the cone Q = ℝ^K_{≥0}.

A *unit* is a pair (e, d) of a read vector e ∈ ℝ^d and a write vector, with activation s = max(e·a + β, 0). For an SAE the write vector d lies in the site's space and the unit set replaces a by â = Σ_i s_i d_i. For a transcoder the write vector lies in the output space and the unit set replaces y directly. *Splicing* a unit set into a reader means computing σ(Wâ − b).

Two factors i, i′ form a *pair*. We call a latent *merged* for the pair if its write vector is A_i + A_{i′}. Its read vector is then summarised by two numbers, α = e·A_i and α′ = e·A_{i′}: its activation on an input with only this pair active is αz_i + α′z_{i′} (taking β = 0 and ignoring the other factors).

### 3.2 What the data determine

**Proposition 1 (the data fix the write direction, not the read direction).** Suppose that on S the two factors of a pair always take the same value, z_i = z_{i′}. Then: (a) a dictionary with one merged latent for the pair reconstructs every a ∈ AS exactly with one active latent for the pair, where a dictionary with separate atoms A_i and A_{i′} needs two; with unit-norm atoms its L1 cost is ‖A_i + A_{i′}‖ z_i, which is strictly less than 2z_i unless A_i = A_{i′}. (b) A merged latent reconstructs the pair's contribution exactly on AS if and only if α + α′ = 1. The data place no constraint on α itself.

*Proof.* (a) On S the pair contributes z_i(A_i + A_{i′}), which is the merged write vector times z_i. Normalising the atom gives activation ‖A_i + A_{i′}‖z_i, and the triangle inequality is strict for non-parallel columns. (b) The latent's activation on S is (α + α′)z_i and the required coefficient on A_i + A_{i′} is z_i. ∎

Part (a) says any sparsity-penalised objective prefers the merged latent on such data. Part (b) is the part that matters later: the unit has a degree of freedom, α, that is invisible on the fitting distribution and is therefore set by initialisation and the optimiser.

**Proposition 2 (blindness).** (a) A unit-finder whose output is a function of the law of a under P returns the same units for any two reader matrices W and W′. (b) A unit-finder whose output is a function of the joint law under P of a and any quantities computed from a by the model returns the same units for W and W′ whenever (W − W′)Az = 0 for all z ∈ span(S).

*Proof.* (a) The law of a does not involve W. (b) Under the condition, Wa = W′a with probability one, so the joint laws coincide. ∎

Part (a) covers SAEs trained on activations. Part (b) covers transcoders, end-to-end SAEs and any other method that sees the model only by running it on data. In the perfectly co-occurring case, a reader with (C_{ji}, C_{ji′}) = (1, 0) and one with (½, ½) agree on S and differ on Q. Only a method that inspects weights, or data outside S, can tell them apart.

### 3.3 What the mechanism requires

**Proposition 3 (the faithful completion is reader-specific).** Let a merged latent with read parameters (α, α′) replace a pair, and let a reader have coefficients (c, c′) on the pair with c + c′ ≠ 0. The reader's pre-activation after splicing equals its true pre-activation for all z_i, z_{i′} ≥ 0 if and only if α = c/(c + c′) and α′ = c′/(c + c′). Consequently one merged latent is faithful on Q for a set of readers if and only if there is a single α with c_r = α(c_r + c′_r) for every reader r, that is, if and only if the two columns C_{·i} and C_{·i′} are parallel with ratio other than −1.

*Proof.* The spliced contribution to the reader is (c + c′)(αz_i + α′z_{i′}); the true one is cz_i + c′z_{i′}. Equality for all non-negative z_i, z_{i′} requires equality of coefficients. The second statement applies the first to every reader row. ∎

A reader that sums the pair needs α = ½. A reader that uses only the first factor needs α = 1. No merged latent serves both. This yields a definition that does not mention the data distribution.

**Definition (mechanism partition).** For a site with readers C on domain Q, the mechanism partition π_M is the coarsest partition of the factors such that within each block all columns of C are parallel. A dictionary is *adequate* if its partition refines π_M, *minimal* if it equals π_M, and *too coarse* if it merges factors that π_M separates.

By Proposition 3 an adequate dictionary can be spliced without error on all of Q; a minimal one does so with the fewest latents and the fewest feature-to-reader edges; a too-coarse one is faithful at most on the part of Q where the merged factors co-occur. By Proposition 1 the partition that a sparse dictionary learns is determined by co-occurrence under P. Nothing forces the two partitions to agree. They can disagree in the harmless direction (the dictionary is finer than the mechanism, and circuits have redundant edges) or the harmful one (the dictionary is coarser, and the circuit is wrong on inputs that separate the factors).

The definition is relative to Q and to a factor description of Q. We return to this in Section 7.

## 4 Tests

Both tests treat a unit as a function of the input, evaluated on a common probe set. This allows units from different methods, seeds, data and models to be compared without aligning weight spaces.

**Swap test.** For a unit-finder F, obtain unit sets F(M, D, seed) over a grid of models M and fitting distributions D. For two unit sets, evaluate all unit activations on the same probe inputs and compute (i) the symmetric mean over units of the maximum absolute Pearson correlation with any unit in the other set, and (ii) the *matched fraction*: the symmetric fraction of units that have a counterpart with |r| > 0.95. Compare three kinds of pairs: same M and D with different seeds (the floor), same M with different D (data swap), and same D with different M (model swap). A unit-finder that describes the model should move under the model swap and stay near its floor under the data swap.

**Closure test.** Fit units on D. Splice them into the model and compute the normalised mean squared error (NMSE) of the reader outputs against the unmodified model, once on D and once on a probe distribution that isolates combinations D rarely or never contains. The difference is the *closure gap*. For a transcoder the comparison is between its prediction and the model's output. In addition, count the dictionary latents with non-negligible linear attribution |W d_i| to each reader (we use a threshold of 0.2), the size of the feature-level circuit.

## 5 Experiments

All numbers in this section were produced by the code in `code/` and are tabulated in `results/summary.txt`. NMSE is the squared error divided by the variance of the target. Values are means over three seeds unless stated.

### 5.1 Setup

There are K = 24 factors in 12 pairs, embedded in d = 32 dimensions by a fixed random matrix with unit-norm columns. Under the distribution D_ρ, each pair is active with probability 0.15; an active pair fires both factors at a common magnitude drawn uniformly from [0.5, 1.5] with probability ρ, and otherwise fires exactly one of the two. So ρ = 0 means the two factors of a pair never co-occur and ρ = 1 means they are never seen apart.

There are two hand-built readers with 12 outputs each. The *sum* reader computes y_j = ReLU(z_i + z_{i′} − 0.25) for pair j; its mechanism partition merges each pair. The *single* reader computes y_j = ReLU(z_i − 0.25); its mechanism partition separates the first factor of each pair from the second. Both are implemented exactly through the pseudo-inverse of A.

Unit-finders: (i) a ReLU SAE with N latents, unit-norm decoder, L1 penalty 0.03, Adam, 3,000 steps of batch 512; (ii) a transcoder of the same form with 24 latents and L1 penalty 0.01, trained to predict the reader's output; (iii) the reader's own neurons, which involve no fitting. At ρ = 0 the SAE with N = 24 recovers all 24 factor directions (cosine above 0.9) in every seed, so the baseline dictionary is correct when the data are uncorrelated. Two probe distributions are used: *isolated* (D_0, one factor per active pair) and *co-firing* (D_1).

### 5.2 Experiment A: the swap test

We fit each unit-finder for both readers, for ρ ∈ {0, 0.9, 1} and three seeds, and evaluate units on 20,000 probe inputs from D_0.5, which contains both isolated and co-firing events.

| Unit-finder | Seeds only | Data swap ρ=0 ↔ 1 | Data swap ρ=0 ↔ 0.9 | Model swap |
|---|---|---|---|---|
| SAE (N=24), matched fraction | 0.584 | 0.000 | 0.275 | 0.594 |
| SAE (N=24), mean-max \|r\| | 0.864 | 0.758 | 0.815 | 0.866 |
| Transcoder (N=24), matched fraction | 0.638 | 0.222 | 0.695 | 0.190 |
| Transcoder (N=24), mean-max \|r\| | 0.883 | 0.785 | 0.902 | 0.807 |
| Neurons, matched fraction | 1.000 | 1.000 | 1.000 | 0.000 |
| Neurons, mean-max \|r\| | 1.000 | 1.000 | 1.000 | 0.899 |

*Table 1. Swap test. "Seeds only" pools the three fitting distributions.*

The SAE's units follow the data and ignore the model. Between ρ = 0 and ρ = 1 no SAE latent has a near-identical counterpart (matched fraction 0.000), while swapping the reader leaves the SAE at its seed floor (0.594 against 0.584). The second fact is Proposition 2(a) and holds by construction; it is in the table because it is the comparison that gives the first fact its meaning. The neuron basis is the mirror image: unchanged by data and seed, and fully changed by the model.

The transcoder moves under both swaps. Its model-swap matched fraction is 0.190, well below its floor of 0.638, so it does track the reader. Its data-swap figure between ρ = 0 and ρ = 1 is 0.222, and broken down by reader it is 0.412 for the sum reader and 0.033 for the single reader. This is Proposition 2(b): at ρ = 1 the single reader cannot be distinguished from a reader that weights the pair equally, and the transcoder learns something different from what it learns at ρ = 0. At ρ = 0.9 the transcoder is at its floor (0.695 against 0.638).

Two caveats come from the same table. First, the seed floors are far from 1 except in one cell. Broken down by fitting distribution, the SAE's seed-only matched fraction is 1.000 at ρ = 0, 0.375 at ρ = 0.9 and 0.378 at ρ = 1. The dictionary is exactly reproducible when the data are uncorrelated and largely not when they are correlated, where 12 of the 24 latents suffice for reconstruction and the rest settle differently in each seed. Second, the mean-max correlation is a weak statistic here: a merged latent correlates substantially with each of its two factors on a mixed probe, so the data-swap value of 0.758 is close to the within-ρ=1 seed floor of 0.782. The matched fraction separates the conditions; the mean correlation does not. We report both for that reason.

### 5.3 Experiment B: the closure test

We fit SAEs with N ∈ {12, 24, 36} for eight values of ρ and splice them into both readers.

**Where the dictionary merges.** Table 2 gives the fraction of pairs for which the dictionary has an atom for each of the two factors.

| ρ | 0 | 0.25 | 0.5 | 0.75 | 0.9 | 0.95 | 0.99 | 1 |
|---|---|---|---|---|---|---|---|---|
| N = 12 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| N = 24 | 1.000 | 1.000 | 0.917 | 0.861 | 0.333 | 0.111 | 0.000 | 0.000 |
| N = 36 | 1.000 | 1.000 | 0.972 | 0.611 | 0.056 | 0.000 | 0.000 | 0.000 |

*Table 2. Fraction of pairs with both factors resolved (cosine above 0.9 to each).*

With N = 24, exactly one latent per factor, the dictionary resolves most pairs up to ρ = 0.75 and merges most of them from ρ = 0.9. A wider dictionary merges *earlier*: at ρ = 0.75 the N = 36 dictionary resolves 0.611 of the pairs against 0.861 for N = 24, and at ρ = 0.9 it resolves 0.056 against 0.333. Extra capacity is spent on a merged atom for the common case, after which the L1 penalty no longer favours keeping the two separate atoms. This is not hedging in a narrow dictionary; the dictionary has room and declines to use it.

**On-distribution faithfulness does not show the merge.** Table 3 gives splice NMSE for the single reader, whose mechanism separates the pair.

| ρ | 0 | 0.25 | 0.5 | 0.75 | 0.9 | 0.95 | 0.99 | 1 |
|---|---|---|---|---|---|---|---|---|
| SAE N=24, fitting distribution | 0.000 | 0.001 | 0.001 | 0.005 | 0.005 | 0.004 | 0.003 | 0.000 |
| SAE N=24, isolated probe | 0.000 | 0.001 | 0.001 | 0.023 | 0.083 | 0.131 | 0.373 | 0.729 |
| SAE N=36, isolated probe | 0.000 | 0.000 | 0.001 | 0.002 | 0.019 | 0.046 | 0.203 | 0.709 |
| SAE N=12, fitting distribution | 0.449 | 0.399 | 0.257 | 0.100 | 0.039 | 0.019 | 0.004 | 0.000 |
| SAE N=12, isolated probe | 0.446 | 0.501 | 0.561 | 0.618 | 0.633 | 0.640 | 0.649 | 0.758 |
| Transcoder N=24, isolated probe | 0.000 | 0.000 | 0.000 | 0.000 | 0.002 | 0.005 | 0.037 | 0.775 |

*Table 3. Splice NMSE into the single reader. The transcoder's NMSE on its fitting distribution is 0.000 at every ρ.*

For N = 24 the on-distribution error never exceeds 0.005. The error on isolated factors rises from 0.083 at ρ = 0.9 to 0.373 at ρ = 0.99 and 0.729 at ρ = 1. For N = 12 the two curves cross: as ρ grows the narrow dictionary looks better and better on its own data (0.449 down to 0.000) and worse on isolated factors (0.446 up to 0.758). A practitioner who evaluates on the fitting distribution sees a dictionary that improves monotonically. Figure 1 (`results/fig1_closure.png`) plots these curves.

The gap also runs the other way. An SAE with N = 24 fitted at ρ = 0, where pairs never co-fire, has splice NMSE 0.039 for the single reader and 0.024 for the sum reader on the co-firing probe, and the transcoder for the single reader fitted at ρ = 0 has 0.108. Units are faithful on what they were fitted on, in either direction.

**The sum reader is not spared.** Proposition 3 says a merged latent with α = ½ is exactly faithful for the sum reader. The trained SAEs are not: on the isolated probe the sum reader's splice NMSE with N = 24 is 0.054 at ρ = 0.9, 0.175 at ρ = 0.99 and 0.795 at ρ = 1. Experiment B2 explains why.

**Circuit size.** The single reader's true mechanism has one factor per output. The number of dictionary latents with attribution above threshold to each output is 1.000 at ρ = 0 and ρ = 0.25 for N = 24, rises to 3.250 at ρ = 0.9 and stays between 3.194 and 3.639 up to ρ = 1. For N = 36 it is 1.611 at ρ = 0 and peaks at 8.583 at ρ = 0.95. So in the regime where the dictionary has merged the pair, the feature-level circuit for a one-factor mechanism has several times as many edges as the mechanism has. For the narrow dictionary the count is 1.000 from ρ = 0.75 upward, a clean one-edge circuit that is wrong on isolated factors (Table 3).

### 5.4 Experiment B2: the completion the optimiser picks

*Analytic check of Proposition 3.* We construct a merged dictionary by hand with encoder weights (α, 1 − α) on each pair and splice it into both readers. On the co-firing probe the error is 0.000 for every α and both readers, as Proposition 1(b) requires. On the isolated probe the results are:

| α | 0 | 0.25 | 0.5 | 0.75 | 1 |
|---|---|---|---|---|---|
| sum reader | 1.541 | 0.482 | 0.000 | 0.482 | 1.538 |
| single reader | 2.152 | 1.460 | 0.589 | 0.117 | 0.000 |

*Table 4. Splice NMSE on isolated factors for a hand-built merged dictionary with completion α.*

Each reader is exactly served at its own α (½ and 1) and at no other value.

*Trained SAEs.* For SAEs fitted at ρ ∈ {0.95, 0.99, 1} we locate each pair's merged latent and measure its response to each factor alone. The mean α is between 0.501 and 0.527 in all six conditions, and the responses to the two isolated factors add up to between 0.985 and 1.000 of the response to the pair. So the optimiser picks the symmetric completion on average, which is the one the sum reader needs. The standard deviation of α across pairs is 0.042 at ρ = 0.95 with N = 12 and reaches 0.280 at ρ = 0.95 with N = 24, so individual latents are not reliably symmetric. More importantly, an isolated unit-magnitude factor also activates on average 5.0–5.2 *other* latents with N = 12 and 10.0–10.3 with N = 24. We attribute the sum reader's off-support error to these spurious activations: the direction A_i − A_{i′} is absent or rare in the fitting data, so the encoder weights along it are unconstrained in the sense of Proposition 1(b), now applied to every latent and not only the pair's own. We did not run an ablation that removes those activations, so this attribution is an inference from the measurements and not a tested claim.

### 5.5 Experiment C: a model trained on the same data

The hand-built readers are defined on all of Q regardless of the data. A trained network is not: if the data never separate a pair, the network has no reason to. So the question for trained networks is whether the model's partition and the dictionary's partition, both learned from D_ρ, coincide.

We train a one-hidden-layer MLP (32 → 64 → 12, Adam, 3,000 steps) on D_ρ to compute the single reader's target, with two seeds per ρ. We read the model's mechanism off its behaviour on isolated factors: the *distinction index* is the mean response of output j to its own factor alone, minus its response to the partner factor alone, divided by the target response. It is 1 if the model has learned that only the first factor matters and 0 if it treats the pair symmetrically. We then fit SAEs and a transcoder on the same D_ρ and splice them into the trained model.

| ρ | 0 | 0.25 | 0.5 | 0.75 | 0.9 | 0.95 | 0.99 | 1 |
|---|---|---|---|---|---|---|---|---|
| Model distinction index | 0.999 | 1.000 | 1.000 | 1.002 | 0.998 | 0.997 | 0.979 | 0.052 |
| SAE N=24: pairs resolved | 1.000 | 1.000 | 1.000 | 0.875 | 0.333 | 0.083 | 0.000 | 0.000 |
| SAE N=36: pairs resolved | 1.000 | 1.000 | 0.958 | 0.583 | 0.042 | 0.000 | 0.000 | 0.000 |
| SAE N=12, isolated-probe NMSE | 0.457 | 0.516 | 0.575 | 0.615 | 0.624 | 0.631 | 0.643 | 0.304 |
| SAE N=24, isolated-probe NMSE | 0.000 | 0.000 | 0.001 | 0.025 | 0.124 | 0.169 | 0.378 | 0.338 |
| SAE N=36, isolated-probe NMSE | 0.000 | 0.000 | 0.001 | 0.004 | 0.032 | 0.071 | 0.216 | 0.493 |
| Transcoder N=24, isolated-probe NMSE | 0.000 | 0.000 | 0.000 | 0.001 | 0.002 | 0.005 | 0.031 | 0.424 |

*Table 5. Trained model and units fitted on the same D_ρ (means over two seeds). NMSE is against the trained model's own output. On the fitting distribution the SAE N=24 NMSE is at most 0.007 and the transcoder's is 0.000 at every ρ.*

The model learns the distinction from very little evidence. At ρ = 0.99, where an active pair appears separated one time in a hundred, the distinction index is 0.979. At ρ = 1 it collapses to 0.052: the model responds 0.295 to its own factor and 0.256 to the partner, close to symmetric, and its error against the intended function on isolated factors is 0.759. So the model's mechanism partition separates the pair for every ρ < 1 that we tested and merges it at ρ = 1.

The dictionary's partition changes much earlier. With N = 24 the SAE resolves 0.333 of the pairs at ρ = 0.9, 0.083 at ρ = 0.95 and none at ρ = 0.99. For ρ between 0.9 and 0.99 the model separates what the dictionary merges. We call this interval the *mismatch window*. Inside it the SAE's on-distribution splice error is at most 0.007 while its isolated-probe error is 0.124–0.378 (N = 24), 0.032–0.216 (N = 36) and 0.624–0.643 (N = 12). Figure 2 (`results/fig2_mismatch_window.png`) shows the window.

The mechanism is a difference in what the two objectives reward. The supervised loss penalises every error on a separated pair in full, so rare separated examples are enough. The SAE's objective trades reconstruction against sparsity averaged over the data, so a rare configuration is worth a latent only if it is common enough to pay for the L1 cost that latent adds elsewhere.

The transcoder, which is fitted to the model's output, stays close to the model through the window: 0.002, 0.005 and 0.031 at ρ = 0.9, 0.95 and 0.99. At ρ = 1 it fails (0.424), and so do the SAEs (0.304–0.493). At that point the model's behaviour on isolated factors is fixed by its initialisation and optimiser and is not expressed anywhere on the data, so no data-driven unit-finder can recover it (Proposition 2(b)). Only the weights contain it.

## 6 Discussion

### 6.1 Are features and circuits the right units?

The results support a conditional answer that is more specific than "partly".

A feature, as produced by a sparse dictionary, is a property of a model *and a data distribution*. The swap test shows this directly, and Proposition 1 says which half of the unit the data determine: the write direction. The read direction is determined only on the data's span. A circuit, as a statement about which weights connect which units, is a property of the model and of whichever units are plugged into it. Feature-level circuits therefore inherit the data-relativity of their nodes. This does not make them wrong. It makes them claims about the model's behaviour on the fitting distribution, which is also what on-distribution faithfulness metrics confirm.

Features are the right units for the mechanism when the dictionary's partition refines the mechanism partition π_M. In our experiments that held whenever factors that the readers weight differently occurred apart often enough (ρ ≤ 0.5 at N = 24 and N = 36). It failed in two regimes that behave differently. In the mismatch window the model has a distinction the dictionary lacks, and the failure is detectable: the closure gap opens and a transcoder does not share it. At ρ = 1 neither the dictionary nor the model separates the pair on the data, the feature-level description is the correct description of on-distribution behaviour, and what is missing is knowledge of what the model would do off-distribution, which lives in the weights. The second regime is the case for parameter-space methods (Braun et al., 2025; Bushnaq et al., 2025): they are the only family for which Proposition 2 does not apply.

The mechanism partition is also relative, to the consumer. Proposition 3 gives each reader its own required completion, and two readers at the same site can require different partitions. If one downstream component sums a pair and another uses one member, no single merged unit serves both, and a single split dictionary is non-minimal for the first. A site does not have one right set of units; a site and a consumer do. Transcoders and attribution graphs already act on this by tying units to a layer's computation (Dunefsky et al., 2024; Ameisen et al., 2025). Our analysis gives the reason and the limit.

This framing also organises the earlier negative findings. Dependence on the corpus (Kissane et al., 2024) is the data swap. The absence of a canonical width (Leask et al., 2025) is expected if the dictionary's partition is set by co-occurrence statistics and the L1 trade-off, neither of which singles out π_M; Table 2 shows width moving the merge point. Good metrics on random networks (Heap et al., 2025) are expected of a method that Proposition 2(a) makes independent of downstream computation.

### 6.2 A protocol for language models (not run)

We did not run experiments on language models. The following protocol transfers the two tests and states what would count against our account.

*Swap test.* For a fixed model and site, train SAEs and transcoders with matched width and sparsity on two corpora that differ in co-occurrence structure (for example general web text and a chat corpus), with at least three seeds each. Evaluate all latents on a common mixed probe set and compute the matched fraction for seed pairs and corpus pairs. For the model swap, compare latents fitted on the same corpus for two models that share the upstream stack and differ downstream, such as a base model and a fine-tune with the layers below the site frozen.

*Closure test.* For pairs of latents or concepts with high co-occurrence in the fitting corpus, construct contrast inputs that present one without the other. Compare splice-in loss on corpus text with splice-in loss on the contrast set, for the SAE and for a transcoder at the same layer.

*Predictions.* (P1) For SAEs the corpus-swap matched fraction is below the seed floor by more than the model-swap matched fraction is, in the frozen-upstream setting. (P2) The closure gap on a contrast set increases with the corpus co-occurrence rate of the contrasted concepts. (P3) Increasing SAE width at fixed sparsity penalty does not reduce the closure gap on high-co-occurrence contrasts in proportion to the increase in attribution edges per downstream unit. (P4) Transcoders show a smaller closure gap than SAEs wherever the contrast occurs in the corpus at all, and no advantage on contrasts that never occur. Each prediction can fail. If SAEs trained on different corpora match at the seed floor, or if closure gaps do not track co-occurrence, the toy does not transfer.

## 7 Limitations

*The setting is a toy.* Factors are linear, non-negative and given; the site has more dimensions than factors, so there is no superposition at the site; readers are single ReLU units of linear functionals. Real representations violate all of these. We chose the setting so that the mechanism partition is computable, and the price is that nothing here measures how often real dictionaries are too coarse for real mechanisms.

*The correlation structure is the simplest possible.* Within-pair co-occurrence uses identical magnitudes, which makes the merged atom exactly sufficient on co-firing inputs. With independently varying magnitudes, merging would cost reconstruction error and the transition would probably move to higher ρ. We did not test this.

*One SAE family and one setting of its penalty.* All dictionaries are ReLU SAEs with an L1 penalty of 0.03, chosen because it recovers the ground truth at ρ = 0, and 3,000 training steps. The merge point (Table 2) depends on this penalty. TopK, JumpReLU and Matryoshka variants trade sparsity against reconstruction differently, and we did not run them. The qualitative statements in Propositions 1–3 do not depend on the SAE variant; the numbers in Tables 2, 3 and 5 do.

*Small samples.* Three seeds per cell in Experiments A, B and B2 and two per cell in Experiment C. We report means; the summary file gives standard deviations for Experiment A. Differences of a few hundredths between neighbouring cells should not be read as established.

*Weak seed floors.* The seed-only matched fraction is 0.375–0.378 for SAEs on correlated data and 0.476–0.731 for transcoders. The transcoder has 24 latents for 12 outputs and its redundant latents differ by seed. The swap-test contrasts we rely on are large relative to these floors (0.000 against 1.000 at ρ = 0; 0.190 against 0.638), but the transcoder's ρ=0 ↔ 1 figure for the sum reader (0.412) lies within the range of its own seed floors and we draw no conclusion from it.

*An untested attribution.* We explain the sum reader's off-support error by spurious activations of other latents (Section 5.4) on the basis of how many are active, without an ablation.

*The neuron basis is right here by construction.* The readers were built with one neuron per function, so "neurons" in Table 1 is a reference point for a weight-defined unit and says nothing about neurons in trained networks. We did not run a parameter-decomposition method, so the claim that such methods escape Proposition 2 is a statement about what they take as input and not an empirical result.

*The definition moves the relativity; it does not remove it.* The mechanism partition is defined relative to a domain Q and a factor description of it. In the toy we know both. In a real model, choosing Q means choosing which interventions count, and that choice does the work that the data distribution did for the SAE. We regard an explicit choice of intervention domain as better than an implicit dependence on a training corpus, but it is still a choice.

*No language-model results.* Section 6.2 is a protocol. The claim that the mismatch window exists in language models is a prediction.

## 8 Conclusion

We asked what the units of interpretation are functions of. In a setting with ground truth, sparse-dictionary features are functions of the data distribution and are blind to downstream weights; the mechanism's own partition of the inputs is a function of the weights and of a chosen intervention domain, and does not depend on the data. The two agree when factors that the weights treat differently are seen apart often enough for the dictionary's objective to pay for separating them. A trained network needs far less evidence than that, which leaves an interval of co-occurrence rates in which the network has a distinction that the dictionary fitted to the same data lacks, with nothing in on-distribution metrics to show it. Features and circuits are therefore adequate units under a condition, and the swap and closure tests check that condition. The claim we would drop is that a dictionary fitted to activations yields *the* features of a model. It yields features of a model on a distribution, and whether they suit a given consumer is a separate question that has to be measured.

## References

Ameisen, E., Lindsey, J., et al. (2025). Circuit Tracing: Revealing Computational Graphs in Language Models. *Transformer Circuits Thread*, 27 March 2025. https://transformer-circuits.pub/2025/attribution-graphs/methods.html

Braun, D., Bushnaq, L., Heimersheim, S., Mendel, J., & Sharkey, L. (2025). Interpretability in Parameter Space: Minimizing Mechanistic Description Length with Attribution-based Parameter Decomposition. arXiv:2501.14926.

Braun, D., Taylor, J., Goldowsky-Dill, N., & Sharkey, L. (2024). Identifying Functionally Important Features with End-to-End Sparse Dictionary Learning. *NeurIPS 2024*. arXiv:2405.12241.

Bricken, T., et al. (2023). Towards Monosemanticity: Decomposing Language Models With Dictionary Learning. *Transformer Circuits Thread*, 4 October 2023. https://transformer-circuits.pub/2023/monosemantic-features/

Bushnaq, L., Braun, D., & Sharkey, L. (2025). Stochastic Parameter Decomposition. arXiv:2506.20790.

Chanin, D., Dulka, T., & Garriga-Alonso, A. (2025). Feature Hedging: Correlated Features Break Narrow Sparse Autoencoders. arXiv:2505.11756.

Chanin, D., Wilken-Smith, J., Dulka, T., Bhatnagar, H., & Bloom, J. (2024). A is for Absorption: Studying Feature Splitting and Absorption in Sparse Autoencoders. arXiv:2409.14507 (NeurIPS 2025).

Cunningham, H., Ewart, A., Riggs, L., Huben, R., & Sharkey, L. (2023). Sparse Autoencoders Find Highly Interpretable Features in Language Models. arXiv:2309.08600 (ICLR 2024).

Dunefsky, J., Chlenski, P., & Nanda, N. (2024). Transcoders Find Interpretable LLM Feature Circuits. *NeurIPS 2024*. arXiv:2406.11944.

Elhage, N., et al. (2022). Toy Models of Superposition. arXiv:2209.10652.

Engels, J., Michaud, E. J., Liao, I., Gurnee, W., & Tegmark, M. (2024). Not All Language Model Features Are Linear. arXiv:2405.14860 (ICLR 2025, as "Not All Language Model Features Are One-Dimensionally Linear").

Farnik, L., Lawson, T., Houghton, C., & Aitchison, L. (2025). Jacobian Sparse Autoencoders: Sparsify Computations, Not Just Activations. *ICML 2025*, PMLR 267:16178–16236. arXiv:2502.18147.

Geiger, A., Ibeling, D., Zur, A., et al. (2025). Causal Abstraction: A Theoretical Foundation for Mechanistic Interpretability. *Journal of Machine Learning Research*, 26(83), 1–64. arXiv:2301.04709.

Heap, T., Lawson, T., Farnik, L., & Aitchison, L. (2025). Sparse Autoencoders Can Interpret Randomly Initialized Transformers. arXiv:2501.17727 (v2 retitled "Automated Interpretability Metrics Do Not Distinguish Trained and Random Transformers").

Kissane, C., et al. (2024). SAEs are highly dataset dependent: a case study on the refusal direction. *AI Alignment Forum*. https://www.alignmentforum.org/posts/rtp6n7Z23uJpEH7od/

Leask, P., Bussmann, B., et al. (2025). Sparse Autoencoders Do Not Find Canonical Units of Analysis. *ICLR 2025*. arXiv:2502.04878.

Marks, S., Rager, C., Michaud, E. J., Belinkov, Y., Bau, D., & Mueller, A. (2024). Sparse Feature Circuits: Discovering and Editing Interpretable Causal Graphs in Language Models. arXiv:2403.19647 (ICLR 2025).

Méloux, M., Portet, F., Maniu, S., & Peyrard, M. (2025). Everything, Everywhere, All at Once: Is Mechanistic Interpretability Identifiable? *ICLR 2025*. arXiv:2502.20914.

Nanda, N., Smith, L., Rajamanoharan, S., Conmy, A., McDougall, C., Lieberum, T., Kramár, J., & Shah, R. (2025). Negative Results for SAEs On Downstream Tasks and Deprioritising SAE Research (GDM Mech Interp Team Progress Update #2). *LessWrong / AI Alignment Forum*, April 2025.

Olah, C., Cammarata, N., Schubert, L., Goh, G., Petrov, M., & Carter, S. (2020). Zoom In: An Introduction to Circuits. *Distill*. doi:10.23915/distill.00024.001.

Paulo, G., & Belrose, N. (2025). Sparse Autoencoders Trained on the Same Data Learn Different Features. arXiv:2501.16615.

Paulo, G., Shabalin, S., & Belrose, N. (2025). Transcoders Beat Sparse Autoencoders for Interpretability. arXiv:2501.18823.

Sharkey, L., et al. (2025). Open Problems in Mechanistic Interpretability. arXiv:2501.16496.
