# The Public Writes a Shortlist: Sharp Limits on What Public Votes Can Certify in AI Constitutions

**Target venue:** ACM Conference on Fairness, Accountability, and Transparency (FAccT 2027), full paper track.

---

## Abstract

Public-input processes such as Collective Constitutional AI (CCAI) are described as letting "the public" rather than developers write the principles that steer a language model. That description has a statistical precondition: a seat of the constitution can be attributed to the public only if the public's votes *determine* it. We treat each seat of a k-statement constitution as the claim "statement s is among the top k" and ask three questions. Which seats do the votes certify? How many could *any* valid procedure certify? What governs that number?

**Theory.**
- **Theorem 1** gives an exact, per-seat ceiling. No procedure that is valid statement by statement can certify a seat with higher power than a Neyman–Pearson test that knows every competitor's true approval rate. Summing over seats bounds the expected number of certifiable seats from the seat's exposure alone.
- **Proposition 2** gives a valid intersection–union *seat test*. It pays a multiplicity price of k for "in" claims rather than M − 1 pairwise comparisons, and it is more powerful than rank-confidence intervals (Mogstad et al., 2024).
- Together these bracket the votes per statement that certification needs to within a factor of about 5 (asymptotically, for k = 58).

**CCAI** (1,002 participants, 275 statements, 34,563 votes).
- None of the 58 seats is certified by any of four valid procedures: marginal and simultaneous rank intervals, and the seat test with Bonferroni or bootstrap calibration.
- The oracle ceiling is about 20 expected certifiable seats (90% posterior interval 17–24). Only 8 seats have even 80% oracle power.
- Non-determination is not an artefact of sampling participants from a superpopulation. For the *realized* electorate, the target "what these 1,002 people would have chosen had each seen every statement," only 15–17 statements are determined, because each statement was seen by a median 8% of participants.

**What governs it.**
- In a within-process experiment that thins each of 18 public deliberations either by participants or by votes, contested statements per seat fall with per-statement exposure m: pooled slope −0.39, process-clustered t = −8.3, negative in 18 of 18 processes.
- At fixed exposure, more participants do not help (coefficient +0.06).
- The cross-process association reported earlier is consistent with this, but on its own it rests on two extreme processes.

**Design.**
- In a CCAI-calibrated simulation, routing votes to rank-uncertified statements certifies about 1.7–2.7× as many seats as uniform exposure at 4–8× CCAI's budget.
- Bootstrap stability turns out to track the oracle ceiling, not what valid procedures can certify.

We also report where designer discretion acts, now against matched noise baselines, an integrity problem in the released opinion-group labels, and how count-based proportional rules convert organizer-controlled exposure into seats.

At current exposure levels, the public writes a shortlist. Public-input constitutions should report which seats their votes certify.

## 中文摘要

"集体宪法 AI"（CCAI）等公众参与机制常被描述为由"公众"而非开发者来书写约束语言模型的原则。但这一说法有一个统计前提：只有当公众的投票**确定**了某个"席位"时，该席位才能归属于公众。本文把 k 条宪法中的每个席位视为一个排序断言（"语句 s 位列前 k"），并回答三个问题：投票认证了哪些席位？**任何**有效程序最多能认证多少？由什么决定这一数量？

**理论。**
- **定理 1** 给出逐席位的精确上限：任何逐条有效的程序，其认证某一席位的检验力都不超过一个已知所有竞争语句真实赞同率的 Neyman–Pearson 检验；对席位求和，仅凭曝光量即可界定可认证席位数的期望。
- **命题 2** 给出一个有效的"交–并"席位检验：入选断言的多重比较代价是 k，而不是 M − 1 次两两比较，比 Mogstad 等（2024）的排序置信区间更有检验力。
- 两者合起来，把认证所需的每条语句票数界定在约 5 倍的范围之内（渐近地，k = 58）。

**CCAI 数据**（1002 名参与者、275 条语句、34563 张票）：
- 四种有效程序（逐条与同时排序区间、Bonferroni 与自助法校准的席位检验）均未认证 58 个席位中的任何一个；
- 理论上限约为 20 个期望可认证席位（90% 后验区间 17–24），只有 8 个席位的"神谕"检验力能达到 80%；
- 不确定性并非来自"从总体中抽样"：即使以**实际**的 1002 名参与者为对象（"若每人都看过每条语句，他们会选什么"），也只有 15–17 条语句是确定的，因为每条语句的中位曝光仅为 8% 的参与者。

**决定因素。** 我们在 18 个公开审议过程中做了过程内稀释实验（分别按参与者或按投票稀释）：
- 每席位的争议语句数随每条语句的曝光量 m 下降（合并斜率 −0.39，按过程聚类 t = −8.3，18 个过程中 18 个为负）；
- 在曝光量固定时，增加参与人数并无帮助（系数 +0.06）；
- 此前报告的跨过程关联与此一致，但若单独看，它依赖于两个极端过程。

**设计。**
- 在以 CCAI 校准的模拟中，在 4–8 倍预算下，把投票定向分配给排序尚未认证的语句，可认证的席位是均匀曝光的约 1.7–2.7 倍；
- 自助法"稳定性"跟踪的是神谕上限，而非有效程序实际能认证的数量。

我们还在匹配的噪声基线下报告设计者裁量发挥作用的位置，指出公开的意见群体标签存在完整性问题，并说明按计数的比例代表规则如何把组织者掌控的曝光转化为席位。

在当前曝光水平下，公众写下的是一份候选名单。公众参与式宪法应当报告其投票认证了哪些席位。

---

## 1 Introduction

Constitutional AI trains a model against a written list of principles instead of per-example human labels (Bai et al., 2022). Much of a model's normative content therefore sits in a short natural-language document, which raises the question in our title: who should write it?

Gabriel (2020) argued that the central normative problem of alignment is finding a *fair process* for choosing principles, not finding the true moral theory. Conitzer et al. (2024) make the same case for constitutional AI. Developers now publish their constitutions; Anthropic's January 2026 revision, for example, is credited to named internal authors (Anthropic, 2026). Developers and civil-society groups have also run public-input experiments:
- CCAI, with about 1,000 U.S. adults on Polis (Huang et al., 2024);
- OpenAI's Democratic Inputs grants (OpenAI, 2024);
- collective-dialogue policy drafting (Konya et al., 2023).

These processes are usually described by *who participated*. Their legitimacy claim, "the public chose these principles," also has a statistical precondition: the votes must actually *determine* which principles were chosen. If an equally valid draw of participants, or the votes the actual participants never cast, would have produced a substantially different list, then part of the list was chosen by noise and by whoever designed the pipeline. The same reasoning motivates confidence intervals for league tables of schools, hospitals or neighbourhoods, and Mogstad et al. (2024) showed that many published rankings do not survive it.

We ask: **in a deployed public-input process, which seats of the constitution do the votes statistically determine, how many could any valid procedure determine, and what governs that number?**

**Contributions.**

1. **A seat-level certification audit** (Section 3). Each seat is the claim that a statement is in the top k. We classify every statement with three kinds of procedure:
   - participant-bootstrap rank-confidence sets (Mogstad et al., 2024);
   - a new intersection–union seat test;
   - a non-inferential stability measure.

   All comparisons use an Agresti–Coull variance floor, which removes a boundary degeneracy at p̂ ∈ {0, 1}.
2. **Sharp limits** (Section 4).
   - Theorem 1 is an exact oracle ceiling on the power of any per-statement-valid certification. It yields a bound on the expected number of certifiable seats that can be computed from the data.
   - Proposition 2 proves that the seat test is valid. Its multiplicity cost is log k, not log M.
   - Corollary 3 brackets the votes per statement that certification needs to within a factor of about 5 at k = 58. Round 2's Hoeffding procedure was within a factor of about 25.
3. **CCAI measurements** (Section 6).
   - No seat is certified by any valid procedure, while the oracle ceiling is about 20 of 58.
   - The same picture holds for the *realized-electorate* estimand. We obtain it by imputing the roughly 91% of votes that were never cast, under exchangeability or a participant-level model.
4. **A decisive within-process test of exposure versus headcount** (Section 6.4). Thinning by participants and by votes separates n from m inside each of 18 processes, holding topic and agreement level fixed.
5. **Design consequences** (Section 6.5).
   - A planning table that brackets achievable certification between the seat test and the ceiling.
   - A routing simulation, corrected for the boundary artefact identified in review.
   - The observation that bootstrap stability estimates the oracle ceiling, not what can be certified.

We also report three audit findings, all secondary to the above:
- where designer discretion acts, against matched noise baselines;
- a label-misalignment problem in the released CCAI data;
- exposure capture by count-based proportional rules.

We do not claim that public input is illegitimate or that CCAI's final constitution was wrong. That constitution also went through manual merging that is not in the released data. Our claim is narrower: whether the votes determine a seat is measurable, and at current exposure levels most seats are not determined.

## 2 Related Work

**Constitutions and public input for AI.**
- *Constitutional AI and CCAI.* Constitutional AI (Bai et al., 2022) put a principle list at the centre of alignment training. CCAI (Huang et al., 2024) sourced a "public" constitution through Polis. It kept statements that passed a consensus threshold in both Polis opinion groups, then de-duplicated and merged them by hand (Anthropic, 2023).
- *Other public-input processes.* OpenAI's Democratic Inputs program funded ten prototypes (OpenAI, 2024). Konya et al. (2023) combined collective dialogues with LLM-drafted policy.
- *Extracting principles from preferences.* Inverse Constitutional AI (Findeis et al., 2025) compresses preference data into principles.

**Who shapes deliberative outputs.**
- Gelauff (2026) analyses 119 Polis conversations as shaped by the developer, the convener and the participant. Among other findings, organizer *seed* statements draw more disagreement than participant statements.
- De et al. (2026) audit the representativeness of question slates in online deliberations, using justified representation.
- Blair et al. (2026) show that Polis-style bridging scores depend on the chosen partition, and propose partition-robust metrics.

Our contribution is complementary to all three: a statistical criterion for *whether the votes determine* a seat, with limits on what any procedure could achieve.

**Committee selection and incomplete votes.**
- *Committee voting.* Choosing k statements from approvals is approval-based committee voting (Lackner & Skowron, 2023). Justified representation (JR) is defined by Aziz et al. (2017), and the Method of Equal Shares by Peters & Skowron (2020). Revel et al. (2025) impose a JR constraint on comment ranking.
- *Incomplete votes.* Halpern et al. (2023) show that non-adaptive elicitation of incomplete votes needs impractically many votes for representation guarantees. Halpern, Hossain & Tucker-Foltz (2024) characterize which voting rules can be computed at all from queries on subsets of candidates.

Our setting is the statistical analogue: the rule (top-k by approval rate) is computable, but each statement's rate is observed with sampling error that depends on its exposure.

**Inference for ranks and top-k identification.**
- *Rank confidence sets.* Mogstad et al. (2024) construct marginal and simultaneous confidence sets for ranks. We use these, with participants as the resampling unit.
- *Top-k identification in bandits.* LUCB (Kalyanakrishnan et al., 2012), the change-of-measure lower bounds of Kaufmann, Cappé & Garivier (2016), and combinatorial pure exploration (Chen et al., 2014) give sample-complexity bounds for *adaptively* identifying the top-k set as a whole, at a fixed confidence.

Our Theorem 1 differs in three ways:
- it is non-adaptive;
- it is per seat, not for the whole set;
- it is exact at finite m, so it can be evaluated on a deployed process's realized exposure.

The seat test applies the intersection–union principle (Berger, 1982) to the claim "s ∈ top-k."

**Missing data.** The realized-electorate analysis uses proper multiple imputation (Rubin, 1987).

**Researcher degrees of freedom.** Multiverse analysis (Steegen et al., 2016), specification curves (Simonsohn et al., 2020) and the garden of forking paths (Gelman & Loken, 2013) motivate the designer channel.

## 3 The Certification Audit

**Data model.**
- There are N participants and M statements.
- V ∈ {+1, −1, 0, ∅}^{N×M} records agree, disagree, pass and *not seen*.
- m_s is the number of viewers of statement s.
- A design maps V to a set of k statements, usually by taking the top k of a per-statement score θ_s. The score may be the agreement rate among viewers ("av|seen", CCAI's estimator) or the minimum agreement across opinion groups.

**Bootstrap and variance floor.** We draw B = 1,000 participant bootstraps, so the participant is the resampling unit, and estimate the covariance of θ̂.

Round 2's version had a defect, identified by the reviewer. At p̂_s ∈ {0, 1} the bootstrap variance is exactly zero, so the statement appears "significantly" different from everything. We now use Agresti–Coull comparisons:
- each statement's centre is p̃_s = (x_s + 2)/(m_s + 4);
- its variance is floored at p̃_s(1 − p̃_s)/(m_s + 4).

For the minimum-across-groups score, m_s is the smaller group's viewer count.

**Three classifications of each statement.**
1. *Rank-confidence intervals* (Mogstad et al., 2024). Use studentized pairwise differences with a bootstrap max-|t| critical value: over the pairs involving s for the *marginal* version, over all pairs for the *simultaneous* version. s is **certified-in** if its upper rank bound is at most k, and **certified-out** if its lower rank bound exceeds k.
2. *Seat test* (Proposition 2). Let t_sj = (p̃_s − p̃_j)/se_sj. s is certified-in if the k-th smallest of {t_sj : j ≠ s} exceeds c_in, and certified-out symmetrically, with M − k in place of k. There are two calibrations:
   - Bonferroni: c_in = z_{1−α/k}, c_out = z_{1−α/(M−k)};
   - bootstrap: the 1 − α quantile of the maximum centred t* over the k (or M − k) competitors with the largest variance, which by Slepian's inequality is the least-correlated and so least favourable set.
3. *Stability* (non-inferential). π_s is the share of bootstraps in which s is in the top k. **Stable-in** means π_s ≥ 0.95, **stable-out** means π_s ≤ 0.05, and the rest form the **contested band**.

**Designer channel.** The multiverse is unchanged since round 1, so it is not tuned to any later analysis:
- 12 Polis-style opinion groupings (2 PCA conventions × 2 imputations × K ∈ {2, 3, 4});
- 3 agreement estimators;
- 2 consensus rules.

That gives 72 consensus designs consistent with CCAI's published description. Seven other rules bring the total to 79: approval-rate ranking with 3 estimators, sequential PAV, the Method of Equal Shares (MES), greedy Chamberlin–Courant (CC) and a consensus-core hybrid.

## 4 Theory

### 4.1 An exact ceiling on certification

*Model.* Statement s receives m_s votes, each an independent Bernoulli(p_s) "agree" indicator. Let T_k(p) be the set of the k largest rates, and let q_s be the k-th largest of {p_j : j ≠ s}. Then s ∈ T_k(p) if p_s > q_s.

A certification procedure maps the votes to a set C. It has *per-statement level α* if P_p(s ∈ C) ≤ α whenever s ∉ T_k(p). Simultaneous validity implies this, so the bounds below also apply to simultaneous procedures.

**Theorem 1 (oracle ceiling).** For every per-statement level-α procedure, every p and every s ∈ T_k(p):

P_p(s ∈ C) ≤ π*_s := power at p_s of the uniformly most powerful randomized level-α test of H: Bin(m_s, q_s) against p > q_s.

Consequently, E_p[#{s ∈ T_k(p) ∩ C}] ≤ Σ_{s∈T_k(p)} π*_s.

*Proof.*
1. Fix s ∈ T_k(p) and ε > 0, and let p′ equal p except that p′_s = q_s − ε. Under p′ at least k statements lie strictly above s, so s ∉ T_k(p′) and P_{p′}(s ∈ C) ≤ α.
2. Let X_s be the vote vector on s and X_{−s} all other votes. X_{−s} has the same law under p and p′ and is independent of X_s. So φ(X_s) := E[1{s ∈ C} | X_s] is a test of the votes on s alone, with E_{p′_s}φ ≤ α and E_{p_s}φ = P_p(s ∈ C).
3. The one-sided binomial family has a monotone likelihood ratio. By the Neyman–Pearson lemma, the power at p_s of any test with level α at q_s − ε is at most that of the UMP test at q_s − ε. That power is continuous in ε. Let ε → 0.
4. The count bound follows by linearity of expectation. ∎

*Remarks.*
- (1) Theorem 1 replaces round 2's Le Cam bound, which it implies; the normal approximation gives the closed form below. It is exact at finite m and computable, given a truth, from each seat's realized exposure.
- (2) The oracle knows every competitor's rate. No feasible procedure does, so the ceiling is generally not attainable (Corollary 3).
- (3) Dependence across statements does not matter if the alternative changes only s's marginal while keeping the conditional law of the other votes given X_s. Step 2 then still reduces the procedure to a test on X_s. Within-statement independence of votes from distinct participants is the substantive assumption.
- (4) In practice the truth p is unknown. We evaluate the ceiling at posterior draws from an empirical-Bayes beta-binomial model and report intervals.

### 4.2 A valid, more powerful seat test

**Proposition 2 (seat test).** Let t_sj be studentized differences that are asymptotically standard normal under p_j = p_s. Certify s in if the k-th smallest of {t_sj : j ≠ s} exceeds z_{1−α/k}. This has asymptotic per-statement level α. The rule that certifies s out if the (M − k)-th smallest of {t_js : j ≠ s} exceeds z_{1−α/(M−k)} also has asymptotic per-statement level α.

*Proof.*
1. If s ∉ T_k(p), there is a set S* of k others with p_j ≥ p_s.
2. Certification requires that at most k − 1 others have t_sj ≤ c, so some j ∈ S* has t_sj > c.
3. For each such j, t_sj is asymptotically stochastically no larger than N(0, 1). So P(∃ j ∈ S*: t_sj > c) ≤ k(1 − Φ(c)) + o(1) = α + o(1).
4. Equivalently, the null "s ∉ T_k" is the union over k-sets S of {p_j ≥ p_s for all j ∈ S}. The test rejects every member of the union at level α, which is an intersection–union test (Berger, 1982).
5. The out-claim is symmetric. ∎

The rank-interval approach certifies s only if s is significantly above M − k others, at a critical value that controls the maximum over M − 1 two-sided comparisons (about 3.5 on CCAI). The seat test asks for the same count at a one-sided critical value with multiplicity k (z_{1−0.05/58} = 3.13).

The asymmetry has substance. Proving that a statement is *in* a short constitution costs a multiplicity of k. Proving that it is *out* costs M − k.

**Corollary 3 (exposure bracket; asymptotic, normal approximation).** Take equal exposure m, a seat s with margin Δ = p_s − q, and v = q(1 − q).
- *Necessary* (from Theorem 1): power 1 − β for any per-statement level-α procedure requires m ≥ (z_{1−α} + z_{1−β})² v/Δ².
- *Sufficient* (from Proposition 2): the seat test reaches power about 1 − β once m ≥ 2(z_{1−α/k} + z_{1−β})² v/Δ². The factor 2 comes from estimating the nearest competitor's rate.

At α = 0.05, β = 0.2 and k = 58 the two differ by a factor of 2·(3.13 + 0.84)²/(1.645 + 0.84)² ≈ 5.1. The required exposure is therefore pinned down within a factor of about 5. Round 2's Hoeffding procedure was within about 25 at CCAI's scale. Whether the factor 2 is necessary for procedures that do not know q is open.

Both bounds depend on headcount only through m. Under a Polis-style budget (v votes per participant, agenda M ∝ n^γ), m = vn/M ∝ n^(1−γ). Across our 18 processes, M ∝ n^0.68. Median exposure, however, grows as n^0.40 rather than the n^0.32 this budget model implies, because votes per participant also vary across processes.

### 4.3 Partition leverage (unchanged)

**Proposition 4.** Fix statement s with overall agreement p among its viewers, and α ∈ (0, 1].
- (a) Every group containing at least a share α of s's viewers has agreement at least max{0, 1 − (1 − p)/α}.
- (b) Every partition has min_j a_j(s) ≤ p.
- (c) The bound in (a) is attained up to rounding.

*Proof.* (a) holds because the group contains at most (1 − p)N non-agreers. (b) holds because p is a convex combination of the group rates. (c) follows by construction. ∎

With CCAI's minority share of 0.382 and τ = 0.72, a statement is partition-robust only if p > 0.893. This holds for 65 of the 210 statements with p > 0.72. Appendix A gives the consensus-filter-versus-JR construction, which we treat as a known tension (Ovadya & Thorburn, 2023), not a contribution.

## 5 Data and Setup

**CCAI.** We use the anonymized export of Huang et al. (2024), repository `saffronh/ccai`:
- `clean_votes.csv`: 1,002 participants, after the authors' quality filtering;
- `clean_comments.csv`: 275 moderated-in statements.

**Polis openData.** We use every Computational Democracy Project openData conversation that meets four conditions:
- it has a participants-votes export;
- it has at least 100 participants with at least 7 votes each;
- it has at least 40 moderated-in statements;
- those statements were each seen by at least 10 voters.

That gives 17 conversations, with n = 100–5,398. For each, k = clip(round(0.2M), 10, 58), so k/M ranges from 0.06 to 0.23.

**Procedure.**
- *Certification:* B = 1,000 participant bootstraps.
- *Seat-test size check:* 100 replicates per configuration.
- *Thinning:* B = 200 per thinned data set, with 3 replicates per thinning level.
- *Realized electorate:* 1,000 draws (exchangeable model) and 200 proper multiple imputations (model-based).
- *Simulations:* planning uses 10 replicates per cell, routing 10 per cell. Ground truth is the empirical-Bayes-shrunk CCAI rates, from a beta-binomial fit with α̂ = 8.31 and β̂ = 2.19.

All numbers come from the scripts in `code/` (run order in `code/README.md`), and all outputs are in `results/`. Set `OMP_NUM_THREADS=1` for bitwise reproducibility.

## 6 Results

### 6.1 Agenda and exposure (CCAI)

**Votes.** The release has 34,563 observed votes, so the matrix is 12.5% observed. Of these votes, 78.9% are agree, 13.2% disagree and 7.9% pass.

**Who wrote the pool.**
- 61 of the 275 statements come from the organizer account.
- 21 of those were posted before any participant statement. This matches the "21 seed statements" in Anthropic (2023).
- The remaining 214 statements were written by 156 participants.

**Exposure.** Exposure is very unequal and follows submission order.
- Seeds were seen by 386 voters on average, against 104 for the other statements.
- Spearman ρ(submission order, number of viewers) = −0.83.
- The median statement was seen by m = 81 participants, 8.1% of the electorate.

### 6.2 No seat is certified; at most about a third could be

*Table 1. Certification of a 58-seat CCAI constitution at the 95% level (B = 1,000; Agresti–Coull floor). "rank" = Mogstad et al. intervals; "seat" = Proposition 2. Source: `results/certify_ccai.json`.*

| Score | cert-in: rank (marg.) / rank (simult.) / seat (Bonf.) / seat (boot) | cert-out: rank (marg.) / seat (Bonf.) | stable-in | contested | stable-out |
|---|---|---|---|---|---|
| agree/seen (CCAI estimator) | **0 / 0 / 0 / 0** | 57 / 52 | 15 | 111 | 149 |
| agree/decided | 0 / 0 / 0 / 0 | 39 / 32 | 5 | 137 | 133 |
| min-group, re-aligned groups | 0 / 0 / 0 / 0 | 25 / 19 | 14 | 117 | 144 |
| min-group, released groups | 0 / 0 / 0 / 0 | 21 / 15 | 12 | 130 | 133 |

**No seat is certified by any valid procedure, under any score.**
- The statement with the highest estimated agreement (0.976, from 125 viewers) has a marginal rank interval of [1, 157].
- At k = 10, 20, 30 and 100, neither the rank intervals nor the seat test certifies any statement.
- At k = 150 the seat test certifies 1.

**Exclusion is far easier than selection.** Up to 57 statements are certified *out*, and 149 are stable-out.

**The ceiling (Theorem 1).**

| Truth | Expected certifiable seats (of 58) | Seats with oracle power ≥ 0.8 | Seats with oracle power ≥ 0.5 |
|---|---|---|---|
| Empirical-Bayes rates | 19.9 | 8 | 15 |
| Raw rates | 20.2 | 8 | 15 |
| Over 500 posterior draws (5%–50%–95%) | 17.1 – 20.1 – 23.7 | 4 – 7 – 11 | |

Even a procedure that knew every competitor's true rate could expect to certify only about a third of the seats. Two quantities therefore bracket CCAI's certifiable count:
- what any procedure we can run certifies: 0;
- the oracle ceiling: about 20.

The non-inferential stable-in count (15) falls inside this bracket. Section 6.5 shows, in simulation, that stable-in closely tracks the ceiling.

The round-2 Le Cam count, the number of seats beyond 80% power by any procedure, was a plug-in figure. With a posterior interval it is 32.5 (90% interval 26–38). The ceiling above is a sharper version of the same statement.

**Threshold mode.** For "consensus above τ = 0.72":
- 39 of 181 statements are certified above τ with re-aligned groups;
- 43 of 188 with released groups;
- 110 of 210 by overall agreement.

These use simultaneous 95% bounds.

### 6.3 The estimand: would the realized electorate have determined more?

A legitimacy claim of the form "these participants chose this" concerns the realized electorate, not a superpopulation. We therefore define θ^R_s as the share of the 1,002 actual participants who would agree with s had they been shown it. There is no sampling of participants. The only uncertainty is the roughly 91% of participant–statement pairs that were never voted on (`results/estimand_ccai.json`).

| Estimand and uncertainty model | stable-in | contested | stable-out |
|---|---|---|---|
| Superpopulation (Bayesian beta posterior) | 14 | 111 | 150 |
| Realized electorate, exchangeable imputation (finite-population beta-binomial) | 15 | 106 | 154 |
| Realized electorate, model-based proper MI (200 imputations) | 17 | 107 | 151 |

**Why the two estimands agree.** Each statement was seen by a median 8.1% of participants. The finite-population correction to the standard deviation is therefore a median factor of only √(1 − m/N) = 0.96.

**The model-based imputation.** It uses a per-statement logistic model on each participant's overall agreement rate, vote count and six SVD components of their other votes.
- It is informative: cross-validated AUC is 0.85, against 0.71 for statement base rates alone; log-loss is 0.37 against 0.46.
- It still leaves 107 statements contested.
- It also *moves* the realized top 58. Its point estimate shares Jaccard 0.73 with the av|seen top 58. Its correction to each statement's rate is negatively associated with exposure (ρ = −0.35), which is consistent with non-random exposure.

**Normative reading.** Non-determination is not an artefact of treating participants as a sample. Even "what these 1,002 people would have chosen" is undetermined for about 106 statements. The reason is that the people were never asked: each saw about 35 of 275 statements. Under missing-at-random assumptions the realized electorate's constitution is no better determined than the superpopulation's. Without such assumptions it is not identified at all.

### 6.4 Exposure, not headcount: a within-process test

**Cross-process association.** Across CCAI and the 17 openData conversations, log(contested statements per seat) regressed on log n and log m gives a coefficient on log m of −0.41 (t = −4.31; HC3 t = −3.04). The coefficient on log n is 0.08 (t = 1.13). Controlling for k/M leaves the log-m coefficient at t = −3.74.

The round-2 reviewer showed that this association rests on its two extreme points:
- dropping CCAI and `march-on` together gives t = −1.42, with Spearman ρ = −0.39 (p = 0.13);
- leave-one-out t ranges from −5.44 to −2.20;
- `march-on` has leverage 0.65 and Cook's D 0.71.

We agree that the cross-process regression alone does not establish the law.

The theory's zero-parameter index, κ = f̂(q)·√(q(1−q)/m)·M/k, does survive dropping both extreme points: Spearman ρ with contested per seat is 0.73 (p = 7×10⁻⁴) on all 18 and 0.61 (p = 0.012) on the remaining 16. Here f̂ is the estimated density of rates at the cutoff. So the band is predicted by exposure *together with* the crowding of rates at the cutoff, not by exposure alone.

**Within-process thinning** (`results/thinning.csv`, `thinning.json`; Figure 2, right). Within each of the 18 processes we hold the agenda, k, topic and agreement level fixed, and thin the data in two ways:
- *participants:* keep a random fraction f ∈ {0.25, 0.5} of participants, so n and m both scale by f;
- *votes:* keep everyone and drop each cast vote with probability 1 − f, so m scales by f while n is about constant.

There are 234 thinned data sets in total. A fixed-effects regression gives:
- **log m: −0.39** (process-clustered t = −8.3), close to the −0.5 of Corollary 3;
- **log n: +0.06** (t = 2.2).

Per-process slopes under vote thinning are negative in **18 of 18** processes (median −0.43, IQR −0.55 to −0.33). At matched f, participant thinning and vote thinning give nearly the same contested band (median ratio 0.97, IQR 0.91–1.01).

Within a process, exposure alone moves the band. Headcount at fixed exposure does not shrink it; if anything the small positive coefficient points the other way. For the av|seen score this is close to what independent participants imply. The empirical content lies in the size and homogeneity of the slope, measured without the cross-process confounds.

**Certification across processes.**
- The share of seats certified-in by rank intervals has ρ = 0.81 with m (p = 5×10⁻⁵) and ρ = 0.23 with n (p = 0.35).
- 13 of 18 processes certify 0–2 seats. None of the others certifies more than 5. The largest counts are in the two highest-exposure processes, `march-on` (m = 2,336; 16 of 44) and `vtaiwan.uberx` (m = 568; 5 of 20).
- With the variance floor, the 13-viewer boundary certification in `scoop-hivemind.affordable-housing` that the reviewer found disappears. The remaining p̂ = 1 certifications have 67 and 73 viewers.

### 6.5 What it would take: planning and routing

**Uniform exposure.** We simulate CCAI-like data: M = 275, empirical-Bayes truth, every statement given m votes, a parametric bootstrap with B = 400, and 10 replicates (`results/certify_planning.csv`; Figure 3, left). Means are shown, with replicate SDs of 3 or less for the certified counts.

| m | equivalent n at 34.5 votes/participant | cert-in, rank | cert-in, seat (Bonf.) | cert-in, seat (boot) | Thm 1 ceiling (expected) | stable-in |
|---|---|---|---|---|---|---|
| 100 | 800 | 0.0 | 0.0 | 0.0 | 15.5 | 14.9 |
| 200 | 1,600 | 0.0 | 0.5 | 0.9 | 22.7 | 22.2 |
| 400 | 3,200 | 2.0 | 3.2 | 3.7 | 29.8 | 26.5 |
| 800 | 6,400 | 8.9 | 12.0 | 13.0 | 36.0 | 34.7 |
| 1,600 | 12,800 | 18.6 | 22.2 | 23.3 | 41.2 | 41.4 |
| 3,200 | 25,500 | 26.8 | 29.3 | 30.1 | 45.9 | 45.2 |
| 6,400 | 51,000 | 33.0 | 35.7 | 36.6 | 49.4 | 49.2 |

There were no false certifications in any of the 140 runs, by any procedure.

**Three regularities.**
1. *The seat test certifies more than rank intervals at every m*, with gains of up to 4 seats. In votes, it reaches a given count at about 20% less exposure.
2. *The gap to the ceiling is large and roughly constant in log m.* Feasible procedures need about 8–10 times the oracle's exposure for the same count. This exceeds Corollary 3's asymptotic factor of about 5, because the normal approximation is loose at these m and every seat must beat many near-cutoff competitors at once.
3. *Stable-in tracks the oracle ceiling* to within about 3 seats over two decades of m. So bootstrap stability answers "how many seats could an oracle certify?", not "how many can we certify?" This gives a principled reading of CCAI's 15 stable-in statements: an estimate of the ceiling, which Theorem 1 independently puts at about 20.

**Votes needed.** Certifying about half the seats takes about 3,200 votes per statement. At CCAI's rate of 34.5 votes per participant, that is about 25,000 participants. Alternatively, fewer statements could each be shown to more people.

**Routing (corrected).** Every arm starts at 30 votes per statement. Batches of 2,750 votes are then routed by one of three rules:
- *uniform* exposure;
- *rank-aware*: weighted by standard error over statements whose approximate rank interval still straddles k;
- *cutoff-proximity*: over statements whose 2-SE interval contains the estimated cutoff.

All arms are evaluated with the floored procedures, against the known truth, over 10 replicates (`results/routing_sim.csv`). Entries are mean ± SD.

| total votes | arm | cert-in, rank | cert-in, seat | cert-out, rank | stable-in | contested |
|---|---|---|---|---|---|---|
| 34,563 (1×) | uniform | 0.0 | 0.0 | 63.7 | 16.8 | 99.7 |
| | rank-aware | 0.0 | 0.0 | 70.6 | 17.0 | 96.3 |
| | cutoff | 0.0 | 0.0 | 34.8 | 28.8 | 67.4 |
| 138,252 (4×) | uniform | 3.0 ± 1.6 | 5.6 ± 2.0 | 112.4 | 30.8 | 59.5 |
| | rank-aware | 8.0 ± 1.7 | 11.6 ± 3.1 | 129.4 | 34.5 | 46.8 |
| | cutoff | 0.0 | 0.0 | 44.1 | 48.3 | 19.8 |
| 276,504 (8×) | uniform | 11.9 ± 1.7 | 15.2 ± 2.0 | 137.3 | 38.4 | 43.3 |
| | rank-aware | 20.5 ± 3.1 | 23.5 ± 3.1 | 164.2 | 42.3 | 33.3 |
| | cutoff | 0.0 | 0.0 | 43.6 | 52.3 | 10.6 |

**Rank-aware routing.** It certifies about 2.7× (rank intervals) or 2.1× (seat test) as many seats as uniform exposure at 4×, and 1.7× or 1.5× at 8×. At CCAI's own budget it does not help, because the total number of votes is the binding constraint. Over the 80 rank-aware and uniform runs, the floored procedures made one false certification, a seat-test certification in a rank-aware run at 4×.

**The round-2 "false certifications" were an artefact, as the reviewer found.** Without the floor, every cutoff-arm certification was a 30-of-30 "agree" statement with zero bootstrap variance:
- mean 4.5–6.2 per run, of which 0.7–1.5 were false;
- `cert_in_nofloor_boundary` equals `cert_in_nofloor` in every cutoff run.

With the floor, cutoff routing certifies **nothing**, at every budget, while showing the *best* stability (52 stable-in at 8×).

**The correct mechanism.** Certifying a seat requires exposure on the seat itself: s must be shown to beat M − k competitors. Cutoff routing leaves statements far above the cutoff at the 30-vote floor, so they can never be certified, however stable the top-k list looks. The lesson that survives is narrower than round 2's: **stability is not a certification metric for adaptive designs, because it ignores the exposure of the seat being claimed.** We withdraw the round-2 explanation ("adaptive concentration makes the bootstrap overconfident").

### 6.6 Where the designer acts, against noise baselines

On the full data, the 72 description-consistent consensus designs give 58-statement constitutions with mean pairwise Jaccard similarity 0.569. Only 10 statements are in all 72, and 136 are in at least one. Single knobs that a reader cannot infer from the CCAI paper's prose each move about 30% of the constitution (Table 2). Redrawing the sample moves more.

*Table 2. Mean Jaccard distance between 58-statement constitutions (B = 40, n = 1,002). Source: `results/ccai_results.json`.*

| Knob varied | designer-swap | sample-swap |
|---|---|---|
| min vs product consensus | 0.246 | 0.508 |
| PCA centring convention | 0.300 | 0.528 |
| missing-vote imputation | 0.308 | 0.531 |
| agreement estimator (3) | 0.353 | 0.541 |
| number of groups K (2/3/4) | 0.379 | 0.564 |
| rule family (consmin, AV, PAV, MES) | 0.560 | 0.390 |
| all 72 consensus designs | 0.440 | 0.565 |
| all 79 designs | 0.465 | 0.551 |

**Where designers disagree** (`results/certify_robust.json`). Of the statements on which two consensus designs disagree, 89.4% are contested, 4.0% stable-in and 6.6% stable-out. Round 2 presented the 89% as a headline. **It is not informative**, because it is close to what any reshuffling near the cutoff produces:
- *Rank-window baseline:* among statements within ±10 av|seen ranks of each disagreement statement, 87.0% are contested.
- *Noise baseline:* random Gaussian perturbations of the av|seen scores (σ = 0.0225), tuned to the same mean Jaccard distance as the designer-swap (0.43), put 95.5% of their disagreements on contested statements.

**What remains.** Designers disagree on *vote-stable* statements about twice as often as matched noise does: 4.0% of disagreements against 1.8%. 10 of the 15 stable-in statements are excluded by at least one of the 79 designs, and only 7 are kept by all 72 consensus designs. Consensus designs do not "override" the votes; they use them through a different score. But they drop statements that the agreement votes reliably select more often than noise of the same size would.

**Interaction.** In a variance decomposition of inclusion over designs × samples (consensus family), the designer main effect is 12.9%, the sample main effect 35.5% and the interaction 51.6%. The k-means seed alone moves a constitution by a mean Jaccard distance of 0.023.

### 6.7 Representation and exposure capture

**JR.** No design violates justified representation on CCAI's observed approvals, which are sparse. Across the 17 conversations, consensus and approval-rate designs violate JR in the same 6 conversations. PAV, MES, CC and the hybrid never do. We therefore attribute these violations to non-proportional rules in general, not to consensus filtering.

**Exposure capture.** Count-based proportional rules treat "unseen" as "disapproved," so heavily shown statements collect more approvals. On CCAI, seeds are 7.6% of the pool but 31.0–34.5% of the PAV, MES and CC constitutions. Across the 15 processes with seeds, the median ratio of a rule's seed share to the pool's seed share is:
- 3.09 for PAV;
- 3.19 for CC;
- 1.09 for approval-rate ranking.

We tested two exposure normalizations:
- *Imputed utilities* remove the over-representation (0.99×; Wilcoxon p = 6×10⁻⁵ against count-based PAV). However, PAV then collapses onto approval-rate ranking (median Jaccard 0.95) and violates JR in 3 of 18 processes.
- *Inverse-propensity weighting* keeps JR but only halves the over-representation (2.01×).

On data where exposure is neither random nor complete, no post-hoc normalization we tried delivers exposure-neutrality and proportionality together. This connects to Gelauff's (2026) observation that seeds draw more disagreement: seeds both attract more scrutiny and win more seats under count-based rules.

### 6.8 Pipeline integrity: the released opinion groups look random

The CCAI notebook sorts the vote matrix by participant before PCA and k-means, then assigns the resulting labels *positionally* back to the unsorted data frame. We replicated this with a deterministic PCA and 50 k-means seeds:
- positional assignment reproduces the released labels with ARI 0.83–0.96 (median 0.92);
- correct assignment gives ARI between −0.005 and −0.003.

**The released labels carry no opinion structure.**
- The released groups agree at almost identical rates (0.788 and 0.790).
- Their per-statement separation is 0.0704. This lies inside a 200-permutation null (mean 0.0678, SD 0.0035, maximum 0.0792).
- Re-aligned labels give rates of 0.828 and 0.730 and a separation of 0.103–0.109.

**Consequences.** At τ = 0.72 the two label sets select statement sets with Jaccard similarity 0.86–0.92, and their top-58 lists have Jaccard similarity 0.71–0.76.

**Further notebook details.** The notebook selects K by silhouette score, whereas our replica fixes K = 2.

**Limits.** The finding rests on a replica built with a recent library version and has not been confirmed by the original authors. Given Section 6.2, its practical weight is limited: with either labelling, no seat is certified.

## 7 Discussion

### 7.1 Who writes the constitution?

**Authorship requires determination.** A constituency writes a seat only if its votes determine that seat. In CCAI the votes:
- reliably exclude about 150 of 275 statements;
- reliably select about 15;
- certify none.

Even an oracle could expect to certify only about 20 seats. Section 6.3 closes the escape route that this is "only" sampling uncertainty about a superpopulation. The realized electorate did not determine the remaining seats either, because its members did not see the statements.

The remaining seats are filled from a contested band of about 106–111 statements. Two things fill them:
- sampling noise, or, for the realized electorate, the votes that were never cast;
- design choices that the published description does not pin down.

Designers drop vote-stable statements about twice as often as matched noise does.

**More participants is not the fix; more exposure per seat is.** Three levers increase it:
- shorter or curated agendas;
- more votes per participant;
- routing votes to uncertified statements.

The within-process test shows that, holding exposure fixed, more participants do not shrink the contested band.

**The designer's role is to resolve ties the public left open, and that role should be explicit.** Two honest options exist:
- (a) declare the contested seats as curator choices, for example by deliberation or a transparent lottery among statistically tied statements;
- (b) collect more votes on exactly those statements.

Presenting the contested band's resolution as "the public decided" overstates the public's role.

### 7.2 Recommendations: a certification statement

We suggest that public-input constitution efforts publish seven items:
1. exposure statistics: votes per statement, and the seed-to-non-seed exposure ratio;
2. the pre-registered pipeline and its score;
3. each seat's certification class under a valid per-seat test, such as the seat test of Proposition 2, with a variance floor;
4. the oracle ceiling, as an honest statement of what the exposure *could* have supported;
5. the estimand: whether claims concern the realized electorate or a population, and the share of unseen votes;
6. the designer-swap distance over a declared multiverse, compared against a matched-noise baseline;
7. an integrity check of intermediate artefacts against a null.

Before data collection, the planning table (or the released simulation) gives the votes per statement needed for a target number of certified seats.

### 7.3 Falsifiable predictions

- **P1 (exposure).** Within any new Polis-style process, thinning votes raises contested statements per seat with a log-log slope between −0.3 and −0.6. Across at least 20 new processes with pre-registered k, the partial rank correlation of contested statements per seat with m given n is negative.
- **P2 (routing).** In a randomized deployment at equal total votes and budgets of at least about 4 × M × 100, rank-aware routing certifies more seats than uniform exposure. Cutoff-proximity routing certifies fewer seats while showing higher stability.
- **P3 (exposure capture).** With seeds shown to a random 50% of participants, seed over-representation under count-based proportional rules falls toward 1.

## 8 Limitations

- **One AI-constitution process.** CCAI is, to our knowledge, the only AI-constitution public-input process with released vote-level data. The 17 openData conversations are civic deliberations. We use them to study how exposure drives certification, which concerns sampling rather than topic.
- **The cross-process association is fragile.** Without CCAI and `march-on` it is not significant (t = −1.42). The within-process thinning test is our main evidence on exposure versus headcount. It measures how the band responds to *removing* exposure. Extrapolating to *added* exposure relies on the simulation.
- **Statements, not principles.** CCAI's published constitution came from manual merging. Certification of statements does not transfer one-to-one to merged principles. Merging near-duplicates could make some contested seats moot, because two tied statements may express one principle.
- **Validity is per seat, not familywise.** Rank intervals (marginal) and the seat test control the error for each claimed seat. In the least-favourable configuration, with k + 1 statements tied, the seat test's false-certification rate per tied statement is 0.016–0.028 (Bonferroni) and 0.020–0.043 (bootstrap), below α. But at least one tied statement is falsely certified in 31–68% of replicates (16–21% for marginal rank intervals) (`results/seat_test_size.csv`). A familywise claim about the whole certified set needs a simultaneous procedure. The seat test's validity is asymptotic, which matters most at small m, where the floor is the safeguard.
- **Theorem 1's model.** It assumes independent Bernoulli votes on the claimed statement (Remark 3). The ceiling is an oracle bound: no feasible procedure attains it, and we cannot yet say how much of the factor-5 gap is unavoidable.
- **Realized-electorate imputation.** It assumes missingness at random given participants' other votes. Polis exposure is partly endogenous (submission order, routing), so missing-not-at-random selection cannot be ruled out. Without some such assumption, the realized electorate's top-k is not identified.
- **Simulations.** The planning and routing simulations use a parametric, independent-statement truth calibrated to CCAI. Ten replicates per cell support the reported ratios, but not fine comparisons between arms. One false certification occurred in 80 rank-aware or uniform runs. We have not proved validity for any adaptive design.
- **The multiverse is ours.** Designer-swap distances depend on which designs are admitted. The certification results do not.
- **No model training.** We measure the constitution text, not the behaviour of models trained on it.

## 9 Conclusion

"Who should write the constitution?" has an empirical precondition: whether the people named as authors determined it. We made this testable seat by seat. We bounded exactly what any valid procedure could certify, gave a valid test that comes within a constant factor of that bound in required exposure, and showed within 18 processes that exposure per statement, not headcount, governs the answer.

In the one AI-constitution process with public votes, the votes determine a shortlist, not a constitution:
- no seat is certified;
- an oracle could expect at most about a third;
- the same holds for the realized electorate.

Public input can carry the legitimacy claimed for it only if processes are designed for enough exposure per seat, or routing, to certify their seats, and if they report which seats were certified.

## Appendix A: Consensus filters versus JR, and the consensus-core hybrid

**Proposition A1.** Let k ≥ 3 and 1/2 < τ < 1 − 1/k. Fix any partition of N voters into g groups, with N ≥ g/(1 − τ − 1/k). Then there is an approval profile under which every committee of at most k τ-admissible statements violates JR.

*Proof.*
1. From each group G_j, put ⌊(1 − τ)|G_j|⌋ members into a faction F. Then |F| ≥ (1 − τ)N − g ≥ N/k.
2. Members of F approve only a statement c_F. All other voters approve every statement in a set C with |C| ≥ k.
3. Each c ∈ C has agreement at least τ in every group, so it is admissible.
4. c_F has agreement at most 1 − τ < τ in every group, so it is not admissible.
5. Any committee W ⊆ C therefore leaves F, a cohesive group of size at least N/k, unrepresented. ∎

**Proposition A2.** Let W₀ be any k₀ < k statements, and let U be the set of voters who approve nothing in W₀. Complete W₀ to size k by greedy coverage. If |U| < (k − k₀ + 1)N/k, the result satisfies JR.

*Proof.* Suppose a JR violation is witnessed by a set X with |X| ≥ N/k, all of whose members approve some c ∉ W. Then X ⊆ U. Each of the k − k₀ greedy steps covers at least N/k new voters from U \ X. Hence |U| ≥ (k − k₀ + 1)N/k, a contradiction. ∎

On CCAI the condition of Proposition A2 is vacuous (|U| = 15). We therefore report the hybrid only as one design in the multiverse.

---

## Figures

* **Figure 1** (`results/fig_cert1_ccai_rank_ci.png`): Marginal 95% rank-confidence intervals for all 275 CCAI statements, coloured by bootstrap stability. The dashed line is the 58-seat cut.
* **Figure 2** (`results/fig_cert2_exposure_law.png`): Contested statements per seat. Left, against participants n across 18 processes. Centre, against median votes per statement m across 18 processes. Right, within-process thinning curves (solid: vote thinning; dotted: participant thinning; CCAI in orange).
* **Figure 3** (`results/fig_cert3_planning_routing.png`): Left, a CCAI-calibrated simulation showing certified-in by rank intervals and by the seat test, stable-in, and the Theorem 1 oracle ceiling, against uniform votes per statement. Right, rank-aware routing against uniform exposure.
* **Figure 4** (`results/fig1_multiverse_jaccard.png`): Pairwise Jaccard similarity of 58-statement CCAI constitutions under 79 designs.
* **Figure 5** (`results/fig5_group_separation.png`): Group-separation statistic for released labels, re-aligned labels and 200 random relabelings.

## Data and Code Availability

All code is in `code/` (run order and timings in `code/README.md`), and all outputs are in `results/`. Every number in Sections 5–6 is computed by this code from the public CCAI release and the Polis openData repository (CC BY 4.0, The Computational Democracy Project). The exceptions are facts attributed to cited sources, such as the 21 seed statements and the 58-principle target.

## References

Anthropic (2023). *Collective Constitutional AI: Aligning a Language Model with Public Input* (research blog post). https://www.anthropic.com/research/collective-constitutional-ai-aligning-a-language-model-with-public-input

Anthropic (2026). *Claude's new constitution.* January 21, 2026. https://www.anthropic.com/news/claude-new-constitution

Aziz, H., Brill, M., Conitzer, V., Elkind, E., Freeman, R., & Walsh, T. (2017). Justified representation in approval-based committee voting. *Social Choice and Welfare*, 48(2), 461–485. https://doi.org/10.1007/s00355-016-1019-3

Bai, Y., et al. (2022). Constitutional AI: Harmlessness from AI feedback. arXiv:2212.08073.

Berger, R. L. (1982). Multiparameter hypothesis testing and acceptance sampling. *Technometrics*, 24(4), 295–300. https://doi.org/10.2307/1267823

Blair, C., de Raaij, J., Procaccia, A. D., Rubin-Toles, M., Shah, N., Si, M., & Wang, S. (2026). The structure of bridging. *Proceedings of the 27th ACM Conference on Economics and Computation (EC 2026)*. Preprint: https://www.cs.toronto.edu/~nisarg/papers/bridging.pdf

Chen, S., Lin, T., King, I., Lyu, M. R., & Chen, W. (2014). Combinatorial pure exploration of multi-armed bandits. *Advances in Neural Information Processing Systems 27 (NIPS 2014)*, 379–387.

Computational Democracy Project. *openData: Data exports from "open data" Polis conversations.* GitHub repository, https://github.com/compdemocracy/openData (accessed November 2026; CC BY 4.0).

Conitzer, V., Freedman, R., Heitzig, J., Holliday, W. H., Jacobs, B. M., Lambert, N., Mossé, M., Pacuit, E., Russell, S., Schoelkopf, H., Tewolde, E., & Zwicker, W. S. (2024). Position: Social choice should guide AI alignment in dealing with diverse human feedback. *Proceedings of the 41st International Conference on Machine Learning*, PMLR 235, 9346–9360.

De, S., Gelauff, L., Goel, A., Milli, S., Procaccia, A. D., & Siu, A. (2026). Question the questions: Auditing representation in online deliberative processes. *Proceedings of the ACM Web Conference 2026 (WWW '26)*. https://doi.org/10.1145/3774904.3792474. arXiv:2511.04588.

Findeis, A., Kaufmann, T., Hüllermeier, E., Albanie, S., & Mullins, R. (2025). Inverse Constitutional AI: Compressing preferences into principles. *International Conference on Learning Representations (ICLR 2025)*. arXiv:2406.06560.

Fish, S., Gölz, P., Parkes, D. C., Procaccia, A. D., Rusak, G., Shapira, I., & Wüthrich, M. (2024). Generative social choice. *Proceedings of the 25th ACM Conference on Economics and Computation (EC 2024)*. arXiv:2309.01291.

Gabriel, I. (2020). Artificial intelligence, values, and alignment. *Minds and Machines*. https://doi.org/10.1007/s11023-020-09539-2

Gelauff, L. (2026). It takes three to converse: Empirical observations on how the developer, the convener and the participant shaped 119 Polis conversations. arXiv:2608.28368.

Gelman, A., & Loken, E. (2013). The garden of forking paths. Unpublished manuscript, Department of Statistics, Columbia University.

Halpern, D., Hossain, S., & Tucker-Foltz, J. (2024). Computing voting rules with elicited incomplete votes. *Proceedings of the 25th ACM Conference on Economics and Computation (EC 2024)*, 941–963. arXiv:2402.11104.

Halpern, D., Kehne, G., Procaccia, A. D., Tucker-Foltz, J., & Wüthrich, M. (2023). Representation with incomplete votes. *Proceedings of the AAAI Conference on Artificial Intelligence*, 37(5), 5657–5664. arXiv:2211.15608.

Huang, S., Siddarth, D., Lovitt, L., Liao, T. I., Durmus, E., Tamkin, A., & Ganguli, D. (2024). Collective Constitutional AI: Aligning a language model with public input. *Proceedings of the 2024 ACM Conference on Fairness, Accountability, and Transparency (FAccT '24)*. https://doi.org/10.1145/3630106.3658979. Data and notebook: https://github.com/saffronh/ccai

Kalyanakrishnan, S., Tewari, A., Auer, P., & Stone, P. (2012). PAC subset selection in stochastic multi-armed bandits. *Proceedings of the 29th International Conference on Machine Learning (ICML 2012)*, 655–662.

Kaufmann, E., Cappé, O., & Garivier, A. (2016). On the complexity of best-arm identification in multi-armed bandit models. *Journal of Machine Learning Research*, 17(1), 1–42.

Konya, A., Schirch, L., Irwin, C., & Ovadya, A. (2023). Democratic policy development using collective dialogues and AI. arXiv:2311.02242.

Lackner, M., & Skowron, P. (2023). *Multi-Winner Voting with Approval Preferences.* SpringerBriefs in Intelligent Systems. Springer. https://doi.org/10.1007/978-3-031-09016-5

Mogstad, M., Romano, J. P., Shaikh, A. M., & Wilhelm, D. (2024). Inference for ranks with applications to mobility across neighbourhoods and academic achievement across countries. *The Review of Economic Studies*, 91(1), 476–518. https://doi.org/10.1093/restud/rdad006

OpenAI (2024). *Democratic inputs to AI grant program: lessons learned and implementation plans.* January 16, 2024. https://openai.com/index/democratic-inputs-to-ai-grant-program-update

Ovadya, A., & Thorburn, L. (2023). Bridging systems: Open problems for countering destructive divisiveness across ranking, recommenders, and governance. Knight First Amendment Institute; arXiv:2301.09976.

Peters, D., & Skowron, P. (2020). Proportionality and the limits of welfarism. *Proceedings of the 21st ACM Conference on Economics and Computation (EC '20)*, 793–794. Full version arXiv:1911.11747.

Revel, M., Milli, S., Lu, T., Watson-Daniels, J., & Nickel, M. (2025). Representative ranking for deliberation in the public sphere. *Proceedings of the 42nd International Conference on Machine Learning*, PMLR 267, 51583–51613. arXiv:2503.18962.

Rubin, D. B. (1987). *Multiple Imputation for Nonresponse in Surveys.* New York: Wiley. https://doi.org/10.1002/9780470316696

Simonsohn, U., Simmons, J. P., & Nelson, L. D. (2020). Specification curve analysis. *Nature Human Behaviour*, 4, 1208–1214. https://doi.org/10.1038/s41562-020-0912-z

Steegen, S., Tuerlinckx, F., Gelman, A., & Vanpaemel, W. (2016). Increasing transparency through a multiverse analysis. *Perspectives on Psychological Science*, 11(5), 702–712. https://doi.org/10.1177/1745691616658637
