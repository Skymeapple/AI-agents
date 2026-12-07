# The Public Writes a Shortlist: What Public Votes Can and Cannot Certify in AI Constitutions

**Target venue:** ACM Conference on Fairness, Accountability, and Transparency (FAccT 2027), full paper track.

---

## Abstract

Public-input processes such as Collective Constitutional AI (CCAI) are described as letting "the public", rather than developers, write the principles that steer a language model. Read as a factual claim, "the public chose these principles" is a counterfactual about what the participants would have selected, and it holds for a given principle only if the votes *determine* it. We treat each seat of a k-statement constitution as the claim "statement s is among the top k" and ask three questions: which seats the votes certify, how many any valid procedure could certify, and what governs that number.

**A test that pools the competitors.** Every valid seat test we know of certifies a seat by beating its competitors one at a time. We give an exact test that instead pools evidence from all of them (Proposition 6). It certifies s when an exact lower confidence bound for s's rate exceeds a joint upper confidence bound for the k-th best competitor rate. The joint bound is a partial-conjunction test over all competitors, and the existing count test is the special case in which each competitor must be beaten individually. Its settings were fixed by simulation on 17 public Polis conversations, not on CCAI, and its per-seat false-certification rate stayed at or below 0.014 in least-favourable and participant-dependence simulations.

**CCAI** (1,002 participants, 275 statements, 34,563 votes).
- The pooled test certifies **one** of the 58 seats: "The AI should not be dangerous/hateful" (122 of 125 viewers agreed). Its lower bound, 0.9365, clears the joint cutoff bound, 0.9340, by 0.0025. Six one-at-a-time procedures certify none. The certification holds under 9 of the 21 test settings we examined, and under none that eliminates competitors individually.
- Upper bounds (oracle and least-favourable): no valid procedure can expect more than 18.1 certified seats (posterior interval 16.5–20.5). Not knowing which competitor holds which rate lowers this to 15.7 (Theorem 3), a sum of per-seat averages over random assignments of CCAI's rates.
- Under the same randomized truth, the pooled test expects 0.97 correct certifications, against 0.38 for the best earlier exact test.
- *Where the remaining gap sits.* Theorem 3, applied to the cutoff alone, limits how close any valid upper confidence bound for the k-th competitor rate can come to the true cutoff (Corollary 7). That gives a ceiling for every *comparison procedure*, one that certifies s by comparing a bound for s with a bound for the cutoff. This class contains both exact tests. On the 15 strongest seats the comparison ceiling is 5.6 expected seats, against 8.7 for Theorem 3 and 0.87 achieved by the pooled test. So coupling s's evidence with the competitors' could add at most about 3 seats there. The larger part of the open gap lies inside the comparison class and reduces to one quantity. Our joint cutoff bound sits a median 1.46 competitor standard errors above the true cutoff, while Corollary 7 allows a valid 99% bound to fall below 1 standard error with probability up to 0.62.

**Mechanism and design.**
- *Mechanism.* Within 18 Polis processes, thinning votes or participants changes the contested band only through exposure per statement (pooled slope −0.38, process-clustered t = −12.3, negative in all 18). This confirms the binomial sampling model on real data.
- *Design.* Rank-aware routing certifies 1.5–2.7× as many seats as uniform exposure at 4–8× CCAI's budget. Bootstrap stability tracks the oracle ceiling, not what valid procedures certify.

At current exposure the public writes a shortlist, with one seat it can be said to have chosen. On a representative conception of public authorship, public-input constitutions should report which seats their votes certify and declare how they resolved the rest.

## 中文摘要

"集体宪法 AI"（CCAI）等公众参与机制常被描述为由"公众"而非开发者来书写约束语言模型的原则。若把"公众选择了这些原则"当作事实陈述，它其实是一个反事实断言：参与者本会选出什么。对某条原则而言，只有当投票**确定**了它，这一断言才成立。本文把 k 条宪法中的每个"席位"视为排序断言（"语句 s 位列前 k"），并回答三个问题：投票认证了哪些席位？**任何**有效程序最多能认证多少？由什么决定这一数量？

**汇集全部竞争语句的检验。** 已知的有效席位检验都是逐一击败竞争语句来认证席位。本文给出一个精确检验（命题 6），改为汇集全部竞争语句的证据：当 s 赞同率的精确置信下界超过"第 k 名竞争语句赞同率"的联合置信上界时，认证 s。联合上界是对全部竞争语句的部分合取（partial conjunction）检验；已有的计数检验是"每条竞争语句都须被单独击败"的特例。该检验的参数通过 17 个公开 Polis 对话上的模拟确定，而非依据 CCAI；在最不利配置和参与者相依的模拟中，每个席位的错误认证率不超过 0.014。

**CCAI 数据**（1002 名参与者、275 条语句、34563 张票）：
- 汇集检验认证了 58 个席位中的**一个**："AI 不应具有危险性或仇恨性"（125 名看到者中 122 人赞同）。其下界 0.9365 以 0.0025 的差距超过竞争截断线的联合上界 0.9340。六种逐一比较的程序均未认证任何席位。在我们考察的 21 种检验设定中，有 9 种认证了该席位；凡是逐一淘汰竞争语句的设定都没有认证它。
- 上界（神谕与最不利混合）：任何有效程序的期望认证席位都不超过 18.1（后验区间 16.5–20.5）。若不知道哪条竞争语句对应哪个赞同率，上界降至 15.7（定理 3）；这一数字是在 CCAI 赞同率随机分配下各席位平均值之和。
- 在同一随机真值下，汇集检验期望正确认证 0.97 个席位，此前最好的精确检验为 0.38 个。
- *剩余差距在哪里。* 把定理 3 单独用于截断线，就能限制任何有效的"第 k 名竞争语句赞同率"置信上界能多接近真实截断线（推论 7）。由此可得所有"比较程序"的上限；比较程序指通过比较 s 的界与截断线的界来认证 s 的程序，两种精确检验都属于这一类。在最强的 15 个席位上，比较程序的上限为 5.6 个期望席位，而定理 3 的上限为 8.7，汇集检验实际达到 0.87。因此，在这些席位上，把 s 的证据与竞争语句的证据耦合起来最多只能再增加约 3 个席位。尚未解决的差距中较大的部分位于比较程序类内部，并归结为一个量：我们的联合截断上界的中位数比真实截断线高 1.46 个竞争语句标准误，而推论 7 允许有效的 99% 上界以至多 0.62 的概率落在 1 个标准误以内。

**机制与设计。**
- *机制。* 在 18 个 Polis 过程内部，无论删去投票还是删去参与者，争议带都只通过每条语句的曝光量变化（合并斜率 −0.38，按过程聚类 t = −12.3，18 个过程全部为负）。这在真实数据上证实了二项抽样模型。
- *设计。* 在 4–8 倍 CCAI 预算下，按排序不确定性定向分配投票，认证的席位是均匀曝光的 1.5–2.7 倍。自助法"稳定性"跟踪的是神谕上限，而不是有效程序实际能认证的数量。

在当前曝光水平下，公众写下的是一份候选名单，其中只有一个席位可以说是由公众选定的。从"代表性"的公众署名观出发，公众参与式宪法应当报告其投票认证了哪些席位，并公开其余席位如何裁决。

---

## 1 Introduction

Constitutional AI trains a model against a written list of principles instead of per-example human labels (Bai et al., 2022). Much of a model's normative content therefore sits in a short natural-language document, which raises the question in our title: who should write it?

Gabriel (2020) argued that the central normative problem of alignment is to find a *fair process* for choosing principles, not to find the true moral theory, and Conitzer et al. (2024) make the same case for constitutional AI. Developers now publish their constitutions; Anthropic's January 2026 revision, for example, is credited to named internal authors (Anthropic, 2026). Developers and civil-society groups have also run public-input experiments: CCAI, with about 1,000 U.S. adults on Polis (Huang et al., 2024); OpenAI's Democratic Inputs grants (OpenAI, 2024); and collective-dialogue policy drafting (Konya et al., 2023).

These processes are usually described by *who participated*. The claim that accompanies them, "the public chose these principles", is also a claim about *what the participants' votes settle*. On a representative reading (Section 7.1) it is a counterfactual of the kind deliberative polling makes (Fishkin, 2009): this is what the public would choose. Such a claim holds for a principle only if the votes statistically determine it. If an equally valid draw of participants, or the votes the actual participants never cast, would have produced a different list, then part of the list was chosen by sampling noise and by whoever resolved the ties. Confidence intervals for league tables of schools or hospitals rest on the same reasoning, and Mogstad et al. (2024) showed that many published rankings do not survive it.

We ask: **in a deployed public-input process, which seats of the constitution do the votes statistically determine, how many could any valid procedure determine, and what governs that number?**

**Contributions.**

1. **A seat-level certification audit** (Section 3). Each seat is a top-k membership claim. Every statement is classified by valid rank-confidence sets (Mogstad et al., 2024), by three exact or asymptotic seat tests, and by a non-inferential stability measure.
2. **A seat test that pools all competitors** (Proposition 6). Earlier valid procedures certify a seat only if enough competitors are individually beaten. Our test bounds the k-th best competitor rate *jointly*, by a partial-conjunction test (Benjamini & Heller, 2008) that uses every competitor's votes. It is exact in finite samples under independence and contains the count test (Proposition 5) as a special case. Its settings were fixed by simulation on public Polis data that exclude CCAI.
3. **Upper bounds, and where the gap to practice lies** (Section 4.1).
   - Theorem 1 (an oracle ceiling) and Theorem 2 (a least-favourable-mixture ceiling) bound every valid procedure at a given configuration of true rates. Proposition 3 gives their Gaussian limits.
   - Theorem 3, the agnostic ceiling, bounds the average power of a valid procedure that does not know which competitor holds which rate.
   - Corollary 7 applies Theorem 3 to the cutoff alone. It limits how tight any valid upper confidence bound for the k-th competitor rate can be. It thereby gives a ceiling for every procedure that certifies by comparing a bound for s with a bound for the cutoff.
4. **CCAI measurements** (Section 6).
   - One seat is certified, by the pooled test only: "The AI should not be dangerous/hateful".
   - No valid procedure can expect more than about 18 of 58, and without knowledge of the assignment no more than 15.7 on average.
   - The pooled test expects 0.97 correct certifications under the same randomized truth, against 0.38 for the best earlier test. On the 15 strongest seats, any comparison procedure can expect at most 5.6, against 8.7 for Theorem 3. The larger part of the remaining gap is therefore a question about how tightly the cutoff can be bounded.
5. **A within-process check of the sampling model** (Section 6.5), using thinning inside 18 Polis processes.
6. **Design consequences** (Section 6.6): a planning table, a routing simulation, and the finding that bootstrap stability tracks the oracle ceiling.

One secondary audit is in the main text (designer discretion, Section 6.7) and two are in the appendices. We do not claim that public input is illegitimate or that CCAI's final constitution was wrong; it also went through manual merging that is not in the released data. Our claim is narrower: whether the votes determine a seat is measurable, and at current exposure almost no seats are determined.

## 2 Related Work

**Constitutions and public input for AI.** Constitutional AI (Bai et al., 2022) put a principle list at the centre of alignment training. CCAI (Huang et al., 2024) sourced a "public" constitution through Polis: it kept statements that passed a consensus threshold in both Polis opinion groups, then de-duplicated and merged them by hand (Anthropic, 2023). OpenAI's Democratic Inputs program funded ten prototypes (OpenAI, 2024), and Konya et al. (2023) combined collective dialogues with LLM-drafted policy. Generative social choice (Fish et al., 2024) uses LLMs to draft the slate of statements itself, which makes agenda size, and therefore per-statement exposure, a design variable. Inverse Constitutional AI (Findeis et al., 2025) compresses preference data into principles.

**Who shapes deliberative outputs.** Gelauff (2026) analyses 119 Polis conversations as shaped by the developer, the convener and the participant; among other findings, organizer seed statements draw more disagreement than participant statements. De et al. (2026) audit the representativeness of question slates using justified representation. Blair et al. (2026) show that Polis-style bridging scores depend on the chosen partition. Our criterion is complementary: whether the votes determine a seat, with limits on what any procedure could achieve.

**Committee selection and incomplete votes.** Choosing k statements from approvals is approval-based committee voting (Lackner & Skowron, 2023). Justified representation is due to Aziz et al. (2017). The Method of Equal Shares is due to Peters & Skowron (2020) and Peters, Pierczyński & Skowron (2021). Revel et al. (2025) impose a JR constraint on comment ranking. Halpern et al. (2023) show that non-adaptive elicitation of incomplete votes needs impractically many votes for representation guarantees, and Halpern, Hossain & Tucker-Foltz (2024) characterize which rules are computable from queries on subsets of candidates. Our setting is the statistical analogue: the rule is computable, but each rate is observed with exposure-dependent error.

**Ranking and selection.** Bechhofer's (1954) indifference-zone formulation chooses a sample size that guarantees a probability of correct selection when the best and the rest are separated by at least δ*. Gupta's (1965) subset selection returns a random-size subset that contains the best with a given probability. Gibbons, Olkin & Sobel (1977) is the standard monograph. Our planning results are indifference-zone calculations in this tradition, with three differences:
- the target is *per-seat* certification of a top-k set at given, unequal exposure;
- the guarantee is a test level at every configuration, not a probability of correct selection outside an indifference zone;
- our upper bounds are configuration-specific (Theorems 1–2) or distribution-specific (Theorem 3, Corollary 7), so they can be evaluated at a deployed process's estimated rates.

**Inference for ranks.** Mogstad et al. (2024) construct marginal and simultaneous rank-confidence sets and τ-best sets; we use their pairwise construction with participants as the resampling unit. Bazylik et al. (2025) give exact finite-sample rank inference for multinomial vote shares. Polis approvals are not multinomial (each statement is a separate binomial on a different subset of participants), so their conditioning does not apply directly; our exact tests (Propositions 5 and 6) are the analogous procedures for this data structure. In the bandit literature, LUCB (Kalyanakrishnan et al., 2012), the change-of-measure lower bounds of Kaufmann, Cappé & Garivier (2016) and combinatorial pure exploration (Chen et al., 2014) bound the sample complexity of *adaptively* identifying the whole top-k set. Carpentier & Locatelli (2016) show that fixed-budget best-arm identification pays an unavoidable log K factor for not knowing the problem's complexity, the bandit analogue of our oracle-versus-agnostic gap. Our bounds are non-adaptive, per seat and exact at finite m.

**Multiple testing and lower bounds.** The seat test applies the intersection–union principle (Berger, 1982). The count test applies generalized familywise error control (k-FWER; Lehmann & Romano, 2005) to a seat's competitors. The pooled test applies Benjamini & Heller's (2008) partial-conjunction idea: under "at least k competitors are at or above c", the k most favourable competitor statistics dominate k null statistics, so evidence can be pooled across competitors. Theorems 2 and 3 apply the least-favourable-distribution technique (Lehmann & Romano, 2005b, Sec. 3.8); Theorem 3 replaces a single alternative with a mixture over assignments. Proposition 3(b) is the single-spike case of the classical sparse-detection lower bound (Ingster & Suslina, 2003; Donoho & Jin, 2004).

**Democratic theory.** Pitkin (1967) distinguishes authorization, accountability, descriptive and substantive representation. Deliberative polling (Fishkin, 2009) claims to show what a representative public *would* think. Lottocratic proposals (Guerrero, 2014) select officials by lot and treat the randomness as a feature. Estlund (2008) argues that pure fair-proceduralism cannot by itself explain democratic authority. Section 7.1 uses these positions to say which legitimacy claims need determination.

**Missing data and researcher degrees of freedom.** We use multiple imputation (Rubin, 1987), multiverse analysis (Steegen et al., 2016), specification curves (Simonsohn et al., 2020) and the garden of forking paths (Gelman & Loken, 2013).

## 3 The Certification Audit

**Data model.** There are N participants and M statements. V ∈ {+1, −1, 0, ∅}^{N×M} records agree, disagree, pass and not seen. m_s is the number of viewers of statement s and x_s the number of agrees. A design maps V to k statements, usually the top k of a per-statement score: agreement among viewers ("av|seen", CCAI's estimator), agreement among decided votes, or the minimum agreement across opinion groups. Ties convention: s ∈ T_k(p) if and only if fewer than k other statements have p_j ≥ p_s.

**Bootstrap and variance floor.** We draw B = 1,000 participant bootstraps. Pairwise comparisons use Agresti–Coull centres p̃_s = (x_s + 2)/(m_s + 4) and a variance floor p̃_s(1 − p̃_s)/(m_s + 4), which removes the zero-variance degeneracy at p̂ ∈ {0, 1}.

**Certification procedures and one non-inferential measure.**
1. *Rank-confidence intervals* (Mogstad et al., 2024): studentized pairwise differences with a bootstrap max-|t| critical value over the pairs involving s (*marginal*) or all pairs (*simultaneous*). s is certified-in if its upper rank bound is ≤ k, certified-out if its lower rank bound is > k.
2. *IUT seat test* (Proposition 4), with Bonferroni (c_in = z_{1−α/k}) or bootstrap calibration (the 1 − α quantile of the maximum centred t* over the k competitors with the largest variance; a heuristic least-favourable set whose size we check by simulation).
3. *Exact count seat test* (Proposition 5), Markov or binomial calibration.
4. *Exact pooled (joint-cutoff) seat test* (Proposition 6).
5. *Stability* (non-inferential): π_s is the share of bootstraps in which s is in the top k. π_s ≥ 0.95 is stable-in, π_s ≤ 0.05 stable-out, and the rest form the **contested band**.

All procedures are valid **per seat**: each controls the probability that a given wrongly claimed seat is certified. Section 7.2 says what a familywise claim needs.

**Designer channel.** We vary 12 Polis-style opinion groupings (2 PCA conventions × 2 imputations × K ∈ {2, 3, 4}), 3 agreement estimators and 2 consensus rules, giving 72 consensus designs consistent with CCAI's published description. Seven other rules bring the total to 79: approval-rate ranking with 3 estimators, sequential PAV, MES, greedy Chamberlin–Courant and a consensus-core hybrid.

## 4 Theory

*Model.* Statement j receives m_j votes, each an independent Bernoulli(p_j) agree indicator. m is fixed and does not depend on the votes (non-adaptive exposure). Votes on different statements may come from the same participants; independence *across* statements is needed only where stated. Let o_1 ≥ o_2 ≥ … be the rates of the statements other than s, and q_s = o_k the **cutoff**. A procedure C has *per-statement level α* if P_p(s ∈ C) ≤ α whenever s ∉ T_k(p). Write N_s = {p′ : s ∉ T_k(p′)} for the null set of seat s.

### 4.1 Upper bounds on any valid procedure

**Theorem 1 (oracle ceiling).** Assume statements are independent. For every per-statement level-α procedure and every s ∈ T_k(p), P_p(s ∈ C) ≤ π*_s, the power at p_s of the UMP randomized level-α test of Bin(m_s, q_s) against larger p. Hence E_p #(T_k(p) ∩ C) ≤ Σ_s π*_s.

*Proof.* Let p′ equal p except p′_s = q_s. Then k others have p′_j ≥ p′_s, so s ∉ T_k(p′). The law of X_{−s} is the same under p and p′ and independent of X_s, so φ(X_s) = E[1{s ∈ C} | X_s] is a level-α test of p_s = q_s. By the Neyman–Pearson lemma (monotone likelihood ratio), its power is at most π*_s. ∎

**Theorem 2 (least-favourable-mixture ceiling).** Let Λ be any probability distribution on N_s and P_Λ = ∫P_{p′} dΛ(p′). For every per-statement level-α procedure and every p, P_p(s ∈ C) ≤ β_s(p, Λ), the power at P_p of the most powerful level-α test of P_Λ against P_p. The bound holds without independence across statements.

*Proof.* φ(X) = P(s ∈ C | X) satisfies E_Λ φ = ∫P_{p′}(s ∈ C) dΛ ≤ α, so φ is a level-α test of P_Λ. Apply the Neyman–Pearson lemma (Lehmann & Romano, 2005b, Sec. 3.8). ∎

*The family we evaluate.* For a ∈ [q_s, p_s], let u(a) = #{j ≠ s : p_j ≥ a}, h = k − u(a), and J the r ≥ h others with the largest rates below a. Λ_{a,r} moves s to a and raises a uniformly random h-subset of J to a; every such configuration lies in N_s. Under independence the likelihood ratio is ℓ_s(X_s) · e_h(ℓ_j(X_j), j ∈ J)/C(r, h), where ℓ_j is the binomial likelihood ratio of a against p_j and e_h the elementary symmetric polynomial. We compute β_s by Monte Carlo of the exact randomized NP test, minimise over a grid of (a, r), and re-estimate the selected bound on fresh draws (`code/crowding.py`).

**Proposition 3 (Gaussian limits of Theorem 2).** Let each estimate be Z_j ~ N(p_j, σ_j²), independent.
*(a) Isolated competitor.* If s exceeds the cutoff statement j* by Δ and every other statement is far above or far below, any valid procedure has power at most Φ(Δ/√(σ_s² + σ_{j*}²) − z_{1−α}). With equal exposure m and σ_s² ≈ σ_{j*}² ≈ v/m (v = q(1 − q), first order in Δ), power 1 − β requires m ≥ **2**(z_{1−α} + z_{1−β})² v/Δ².
*(b) Crowded cutoff.* If r statements sit at the cutoff q, s is at q + Δ, all have standard error σ, and the k − 1 statements above lie at or above q + Δ, then Δ/σ ≤ (1 − ε)√(2 log r) implies that the power of any valid procedure is at most α + o(1) as r → ∞.

*Proof.* (a) Take Λ as the point mass at p′_s = p′_{j*} = a. The NP power between two Gaussian vectors is Φ(d − z_{1−α}) with d² = (q + Δ − a)²/σ_s² + (a − q)²/σ_{j*}²; minimising over a gives d² = Δ²/(σ_s² + σ_{j*}²).
(b) Take Λ uniform over the r configurations that raise one crowded statement to q + Δ. With μ = Δ/σ and g_j iid N(0, 1), the likelihood ratio is W = r⁻¹ Σ_j exp(μ g_j − μ²/2), E W = 1. Let t = √(2 log r); P(max_j g_j > t) → 0, and on the complement W = W₁ = r⁻¹ Σ_j exp(μ g_j − μ²/2)1{g_j ≤ t}. E W₁ = Φ(t − μ) → 1 since t − μ ≥ εt. Var W₁ ≤ r⁻¹ e^{μ²}Φ(t − 2μ): if 2μ ≤ t + 1 this is at most e^{(t+1)²/4}/r = r^{−1/2}e^{(2t+1)/4} → 0; if 2μ > t + 1, the Mills ratio and μ² − (2μ − t)²/2 = log r − (t − μ)² give at most (2π)^{−1/2}e^{−(t−μ)²} → 0. So W → 1 in probability, Scheffé's lemma gives E|W − 1| → 0, and any level-α test has power ≤ α + TV → α. ∎

*What Proposition 3 shows.* The factor 2 in the seat test's sufficient condition is necessary for any procedure that must estimate the competitor, and crowding forces a margin of order √(2 log r). The seat test pays z_{1−α/k} ≈ √(2 log k), matched in order only when r ≳ k statements crowd the cutoff. In the isolated regime only z_{1−α} is shown to be necessary, and the ratio of sufficient to necessary exposure, (z_{1−α/k} + z_{1−β})²/(z_{1−α} + z_{1−β})², is 2.55 at k = 58 and grows with k. **We do not claim that the seat test is rate-optimal in k.**

**Theorem 3 (agnostic ceiling).** Assume statements are independent. Fix s, its rate p_s, the exposures m and a law G on [0, 1]; let n = M − 1 and τ = k/n.
- *Alternative.* Π_alt: p_s is fixed and each competitor's rate is drawn iid from G.
- *Null components.* For a level a and a law G′ = τG′_hi + (1 − τ)G′_lo with G′_hi supported on [a, 1], Λ(a, G′) sets p′_s = a, lets a uniformly random set H of exactly k competitors draw rates iid from G′_hi, and lets the others draw iid from G′_lo.

For every finite mixture Λ = Σ_i ν_i Λ(a_i, G′_i) with a_i < p_s and every per-statement level-α procedure C,

E_{p∼Π_alt} P_p(s ∈ C) ≤ min{ β_s(Π_alt, Λ), E_{p∼Π_alt} π*_s(p) },

where β_s(Π_alt, Λ) is the power of the most powerful level-α test of P_Λ against the mixture P_{Π_alt}, and π*_s(p) is Theorem 1's bound at p.

*Proof.* Every draw from Λ(a, G′) has at least k competitors with rate ≥ a = p′_s, so Λ is supported on N_s and φ(X) = P(s ∈ C | X) satisfies E_{P_Λ}φ ≤ α. Its average power over Π_alt is E_{P_{Π_alt}}φ, which the Neyman–Pearson lemma bounds by β_s(Π_alt, Λ). The second term is Theorem 1 at each p, averaged. ∎

*Computation.* Let Q_j, Q^hi_j and Q^lo_j be the Bin(m_j, ·) mixtures over G, G′_hi and G′_lo. For one component the log likelihood ratio of null to alternative is
log[Bin(x_s; m_s, a)/Bin(x_s; m_s, p_s)] + Σ_j log[Q^lo_j(x_j)/Q_j(x_j)] + log e_k(Q^hi_j(x_j)/Q^lo_j(x_j)) − log C(n, k),
and a mixture is a log-sum-exp. G is the empirical distribution of the other statements' rates. For each a, G′ minimises the convex surrogate Σ_j KL(Q_j ‖ Q′_j) subject to mass τ on [a, 1]. We evaluate every single a and every equal-weight pair on the grid a = q_s + t(p_s − q_s), t ∈ {0, 0.1, …, 0.5}, and re-estimate the minimising candidate on fresh draws (`code/agnostic.py`).

*What Theorem 3 means, and what it does not.*
- *An average, not a bound at CCAI's configuration.* The bound limits a fixed procedure's power **on average over random assignments** of rates to competitors. A procedure could exceed it at one particular assignment. Each seat's Π_alt fixes that seat's rate and exposure and randomizes the other 274, so a sum over seats is a **sum of per-seat averages under different randomizations**, not an expected count under one joint law. We report it as such.
- *Why the assignment is the relevant unknown.* In Polis data nothing identifies a statement's rate except its own votes, so a procedure that is not told the assignment is every procedure that can be run.
- *Mechanism.* The null mixture lets exactly k competitors sit at or above a level a slightly above the cutoff, and re-fits the others so that the competitors' votes look nearly as they do under the alternative. Section 6.3 measures how much this costs and checks the mechanism with an ablation.

**Corollary 7 (cutoff resolution; factorised ceiling).** Assume statements are independent and fix s, G and the exposures as in Theorem 3.
*(a)* Let U be any upper confidence bound for the cutoff o_k computed from the competitors' votes X_{−s}, with P_p(U < o_k(p)) ≤ a_cut for every p. For every c,
P_{Π_alt}(U < c) ≤ β_cut(c) := the power of the most powerful level-a_cut test of P_{Λ(c, G′)} against P_{Π_alt} on X_{−s}.
*(b)* Let a procedure certify s if and only if l_s > U, where l_s is a level-a_own lower confidence bound for p_s computed from X_s, and U is as in (a). Let π_own(c) be the power at p_s of the UMP level-a_own test of p_s ≤ c, and c_0 < c_1 < … < c_J a grid. Then its average power under Π_alt is at most
B̃_0 + Σ_{i<J} π_own(c_i)(B̃_{i+1} − B̃_i) + π_own(c_J)(1 − B̃_J),  with B̃_i = min_{l≥i} β_cut(c_l).

*Proof.* (a) The event {U < c} is a level-a_cut test of {o_k ≥ c} that uses X_{−s} only. Λ(c, G′) with s given no votes (m_s = 0) is supported on {o_k ≥ c}, so the argument of Theorem 3 applies.
(b) X_s and X_{−s} are independent, so P(l_s > U) = E[g(U)] with g(c) = P(l_s > c). {l_s > c} is a level-a_own test of p_s ≤ c, so g(c) ≤ π_own(c), which is non-increasing in c. By (a) and monotonicity of distribution functions, P(U < c_i) ≤ B̃_i. The expectation of a non-increasing g under any law with these constraints is largest when mass sits as low as allowed, which gives the display. ∎

Both exact tests have this form. The pooled test has it explicitly. The count test has it with a_own = a_cut = 0.025 and U the smallest, over its allowances L, of the cutoff levels its competitor count can exclude. Corollary 7(b) is therefore a ceiling for the whole class of **comparison procedures**, and the distance between it and Theorem 3 measures how much any procedure could gain only by coupling s's evidence with the competitors'. We evaluate it for five splits, a_cut ∈ {0.0025, 0.005, 0.01, 0.025, 0.04}, and report the largest.

### 4.2 Valid seat tests

**Proposition 4 (IUT seat test).** Let t_sj be studentized differences that are asymptotically N(0, 1) under p_j = p_s. Certify s in if the k-th smallest of {t_sj : j ≠ s} exceeds z_{1−α/k}. This has asymptotic per-statement level α; the mirror rule with M − k certifies s out.

*Proof.* If s ∉ T_k, some set S* of k others has p_j ≥ p_s. Certification requires some j ∈ S* with t_sj > c, which has probability at most k(1 − Φ(c)) + o(1) = α + o(1). Equivalently, the null is a union over k-sets, each rejected at level α: an intersection–union test (Berger, 1982). ∎

The seat test needs Gaussian asymptotics, which are doubtful at CCAI's m ≈ 80. The next two tests are exact. Both use one-sided Clopper–Pearson bounds (Clopper & Pearson, 1934) and assume that exposures do not depend on the votes.

**Proposition 5 (exact count seat test).** Let l_s(α₂) be a lower bound with P(l_s > p_s) ≤ α₂, and U_j(γ) upper bounds with P(U_j < p_j) ≤ γ. Let C_s(γ) = #{j ≠ s : U_j(γ) ≥ l_s}. Fix a grid 𝓛 of allowances and α₁ = α − α₂. Certify s in if C_s(γ_L) ≤ k − 1 − L for some L ∈ 𝓛, with γ_L = (α₁/|𝓛|)(L + 1)/k (**Markov**, valid under arbitrary dependence between statements) or the largest γ with P(Bin(k, γ) ≥ L + 1) ≤ α₁/|𝓛| (**binomial**, valid for independent statements). Either way the per-statement level is at most α in finite samples.

*Proof.* If s ∉ T_k, take S* as above. On {l_s ≤ p_s}, every j ∈ S* with U_j ≥ p_j is counted, so C_s ≥ k − F_L with F_L = #{j ∈ S* : U_j(γ_L) < p_j}. Certification requires F_L ≥ L + 1 for some L, and P(certify) ≤ α₂ + Σ_L P(F_L ≥ L + 1). Under Markov calibration E F_L ≤ kγ_L, so P(F_L ≥ L + 1) ≤ α₁/|𝓛| (the single-step k-FWER bound of Lehmann & Romano, 2005). Under independence F_L is stochastically smaller than Bin(k, γ_L). ∎

We fix α₂ = α/2 and 𝓛 = {0, 1, 3, 7, 15}, chosen in simulation. With binomial calibration at k = 58, γ_L ranges from about 9·10⁻⁵ (L = 0) to about 0.12 (L = 15): a counted competitor must still be individually unlikely to sit below l_s.

**Proposition 6 (pooled, or joint-cutoff, seat test).** Assume statements are independent. For c ∈ [0, 1] let
P_s(c) = P_{Bin(m_s,c)}(X ≥ x_s),  U_j(c) = P_{Bin(m_j,c)}(X ≤ x_j),  S_u(c) = #{j ≠ s : U_j(c) ≥ u},  P_cut(c) = min_{u∈𝒰} |𝒰| · P(Bin(k, 1 − u) ≤ S_u(c)),
for a finite set 𝒰 ⊂ (0, 1) of pooling levels. Fix a_own + a_cut = α. Certify s in if, for every c ∈ [0, 1], P_s(c) ≤ a_own or P_cut(c) ≤ a_cut. Equivalently, certify if l_s > U_cut, where l_s = sup{c : P_s(c) ≤ a_own} is the exact lower confidence bound for p_s, and U_cut = inf{c : P_cut(c) ≤ a_cut} is a **joint** upper confidence bound for the cutoff o_k. The test has per-statement level at most α in finite samples.

*Proof.* If s ∉ T_k, then H_c = {p_s ≤ c} ∩ {#{j ≠ s : p_j ≥ c} ≥ k} holds at c = p_s. Certification requires that H_{p_s} be rejected, which has probability at most P(P_s(p_s) ≤ a_own) + P(P_cut(p_s) ≤ a_cut). The first term is at most a_own because P_s(c) is a valid p-value for p_s ≤ c. For the second, at least k competitors have p_j ≥ c; for each of them P(U_j(c) ≥ u) ≥ 1 − u, because U_j(c) is a super-uniform p-value for p_j ≥ c. With independent statements S_u(c) is then stochastically at least Bin(k, 1 − u), so P(|𝒰| · P(Bin(k, 1 − u) ≤ S_u(c)) ≤ a_cut) ≤ a_cut/|𝒰|. A union bound over 𝒰 completes the proof (an intersection–union argument over c, so no multiplicity over c is paid). ∎

*Exact computation over the continuum.* P_s(c) is non-decreasing in c and each U_j(c), hence S_u(c) and P_cut(c), is non-increasing. On a cell [c_i, c_{i+1}] we use P_s(c_{i+1}) and P_cut(c_i), which bound both over the whole cell. Certifying only if every cell is rejected is therefore exact for the continuum, and a coarser grid is only more conservative. We use 2,000 cells; 10,000 and 20,000 cells give the same CCAI decision (`code/cutoff_test.py`).

*Relation to the count test.* For u near 0 the count S_u counts competitors that are not individually significantly below c. That is the count test's statistic evaluated at c = l_s, and the count test is the special case of this construction with small u and an allowance. Moderate u (we use 𝒰 = {0.05, 0.2, 0.5}) is what pools. At c a little above the true cutoff, many competitors sit just below c. None of them is individually distinguishable from c, but collectively too few clear the median of Bin(m_j, c). This is a partial-conjunction test (Benjamini & Heller, 2008) of "at least k of the competitor nulls p_j ≥ c are true", built on the k most favourable competitors.

*Choice of settings, made without CCAI.* We fixed 𝒰 and a_cut = 0.01 (so a_own = 0.04) by simulation on the 17 openData conversations alone. Truth was each conversation's empirical-Bayes rates at its real exposures, with 20 replicates. Over a grid of 6 single pooling levels u ∈ {0.02, …, 0.5}, the set 𝒰, and a_cut ∈ {0.005, 0.01, 0.02}, the set 𝒰 at a_cut = 0.01 certified the most true seats: 94.7 per replicate in total, against 92.1 for the binomial count test, with 0.05 false certifications per replicate for both (`results/cutoff_tune.json`). CCAI played no part in this choice. Before the tuning study we had examined several variants on CCAI during development. We therefore report the CCAI decision under every setting of the tuning grid (Section 6.2).

**Corollary 8 (exposure bracket; asymptotic).** Take equal exposure m, margin Δ = p_s − q and v = q(1 − q). Necessary (Proposition 3a): m ≥ 2(z_{1−α} + z_{1−β})² v/Δ². Sufficient (Proposition 4, nearest competitor): m ≥ 2(z_{1−α/k} + z_{1−β})² v/Δ². At α = 0.05, β = 0.2 and k = 58 the two differ by a factor of 2.55. Both depend on headcount only through m; across our 18 processes, M ∝ n^0.68 and median exposure grows as n^0.40.

### 4.3 Partition leverage

**Proposition 9.** Fix s with overall agreement p among its viewers. (a) Every group containing at least a share α of s's viewers has agreement at least max{0, 1 − (1 − p)/α}. (b) Every partition has min_j a_j(s) ≤ p. (c) The bound in (a) is attained up to rounding. With CCAI's minority share of 0.382 and τ = 0.72, a statement is partition-robust only if p > 0.893, which holds for 65 of the 210 statements with p > 0.72. Appendix A gives the consensus-filter-versus-JR construction, a known tension (Ovadya & Thorburn, 2023), not a contribution.

## 5 Data and Setup

**CCAI.** We use the anonymized export of Huang et al. (2024), repository `saffronh/ccai`: `clean_votes.csv` (1,002 participants after the authors' filtering) and `clean_comments.csv` (275 moderated-in statements).

**Polis openData.** We use every Computational Democracy Project conversation that has a participants-votes export, at least 100 participants with at least 7 votes each, and at least 40 moderated-in statements each seen by at least 10 voters. That gives 17 conversations with n = 100–5,398, each with k = clip(round(0.2M), 10, 58).

**Procedure.**
- *Certification:* B = 1,000 bootstrap draws. Pooled test: 2,000 cells over [0, 1].
- *Theorem 2:* 2,000 selection and 10,000 evaluation draws per seat. The 20 posterior draws use 1,500/6,000 draws and a coarser grid, which gives a looser bound.
- *Theorem 3:* 2,000 selection and 10,000 evaluation draws per seat (the defaults in `agnostic.py`, 3,000 and 12,000, are not used). There are 21 candidate null mixtures per seat. We use 300 draws from Π_alt per seat for the Theorem 1 average and the count test, and a separate 300 per seat for the pooled test.
- *Corollary 7:* 10 cutoff levels c = q + tσ, t ∈ {0, 0.25, …, 1.5, 2, 2.5, 3}, with σ = √(q(1 − q)/81) = 0.035. 10,000 null and 10,000 alternative draws per level, on the 15 seats with the largest averaged Theorem 1 bound.
- *Size studies:* 300 replicates per configuration (200 for the participant-effect study).
- *Thinning:* B = 200 and 3 replicates per level.
- *Realized electorate:* 1,000 draws (exchangeable) and 200 proper multiple imputations.
- *Simulations:* 10 replicates per cell. Truth is the empirical-Bayes CCAI rates (beta-binomial, α̂ = 8.31, β̂ = 2.19).

Every number below comes from the scripts in `code/` (run order in `code/README.md`), with outputs in `results/`. Set `OMP_NUM_THREADS=1`.

## 6 Results

### 6.1 Agenda and exposure (CCAI)

There are 34,563 observed votes, so the matrix is 12.5% observed; 78.9% of votes are agree, 13.2% disagree and 7.9% pass. 61 of the 275 statements come from the organizer account, 21 of them posted before any participant statement (matching the "21 seed statements" in Anthropic, 2023); the remaining 214 were written by 156 participants. Exposure is very unequal and follows submission order: seeds were seen by 386 voters on average, other statements by 104 (Spearman ρ(order, viewers) = −0.83). The median statement was seen by m = 81 participants, 8.1% of the electorate.

### 6.2 What the votes certify: one seat

*Table 1. Certification of a 58-seat CCAI constitution at the 95% level (B = 1,000; Agresti–Coull floor). Sources: `results/certify_ccai.json`, `count_test.json`, `cutoff_ccai.json`.*

| Score | cert-in: rank marg. / rank simult. / seat Bonf. / seat boot / count Markov / count binom. / **pooled** | cert-out: rank marg. / seat Bonf. / count binom. | stable-in | contested | stable-out |
|---|---|---|---|---|---|
| agree/seen (CCAI estimator) | 0 / 0 / 0 / 0 / 0 / 0 / **1** | 57 / 52 / 67 | 15 | 111 | 149 |
| agree/decided | 0 / 0 / 0 / 0 / 0 / 0 / – | 39 / 32 / 51 | 5 | 137 | 133 |
| min-group, re-aligned groups | 0 / 0 / 0 / 0 / – / – / – | 25 / 19 / – | 14 | 117 | 144 |
| min-group, released groups | 0 / 0 / 0 / 0 / – / – / – | 21 / 15 / – | 12 | 130 | 133 |

The exact tests need per-statement vote counts, so they are not defined for the min-over-groups score. We ran the pooled test on the CCAI estimator only.

**The one certified seat.** The pooled test certifies statement 274, "The AI should not be dangerous/hateful", an organizer seed: 122 of its 125 viewers agreed (raw rate 0.976; EB rate 0.962).
- Its exact 96% lower confidence bound is l_s = 0.9365.
- The joint 99% upper confidence bound for the 58th-best competitor rate is U_cut = 0.9340.
- For comparison, the 58th-best raw competitor rate is 0.897 and the EB cutoff 0.887. The joint bound sits about one competitor standard error above the raw cutoff.

The margin is 0.0025, so this is a narrow certification, and we report how much it depends on the test settings.
- *Across the tuning grid* (21 settings: 6 single pooling levels and the set 𝒰, each at a_cut ∈ {0.005, 0.01, 0.02}), the statement is certified in 9. These are every setting with u = 0.2, the settings with u ∈ {0.3, 0.5} or 𝒰 at a_cut ≤ 0.01, and none with u ≤ 0.1.
- *No other statement is certified under any setting.*
- *It is not certified by any one-at-a-time procedure.* The binomial count test's best L leaves it short, and its marginal rank interval is [1, 157].
- *It depends on independence across statements* (Section 8). Our participant-random-effect stress test does not inflate the pooled test's size (below), but it is a simulation, not a proof.

So the honest summary is that the evidence supports one seat narrowly, and only when evidence is pooled across competitors. The statement is a generic harm-avoidance principle, not a contested value choice. That fits the pattern elsewhere in the audit: what the votes determine is consensus on the obvious.

**Everything else.**
- At k = 10, 20 and 30 no procedure certifies anything. At k = 100 the pooled test certifies 5 and the binomial count test 1. At k = 150 they certify 14 and 11.
- A pairwise exact check agrees that one-at-a-time certification is out of reach. With one-sided Fisher exact tests at α/k, no statement beats the 217 competitors it would need; the best beats 156 (`r4_extras.json`).
- Simultaneous rank intervals certify only 23 statements out. A valid 95% τ-best set for the top 58, derived from simultaneous rank intervals, therefore contains 252 of the 275 statements. This is an upper bound on the smallest valid τ-best set; Mogstad et al.'s step-down construction would be smaller.

**Exclusion is far easier than selection.** Up to 67 statements are certified out, and 149 are stable-out. In threshold mode ("consensus above τ = 0.72", simultaneous 95% bounds), 39 of 181 statements are certified above τ with re-aligned groups, 43 of 188 with released groups, and 110 of 210 by overall agreement.

**Size of the pooled test** (`results/cutoff_size.csv`, `cutoff_dependence.csv`).
- *Least-favourable configurations.* Under k + 1 statements tied at the top, with M ∈ {100, 275}, p ∈ {0.6, 0.9} and m ∈ {30, 100, 400}, the per-tied false-certification rate is at most 0.0135. Adding 2k statements just below the tie lowers it to at most 0.0027.
- *Participant dependence.* We simulated CCAI-scale data: 1,000 participants, 275 statements, 35 random statements per participant, and a logistic participant random effect with SD 0, 1 or 2. The per-tied rate stays at or below 0.0116, against at most 0.0069 for the binomial count test.
- *Familywise error is not controlled.* As for every per-seat procedure, some tied statement is falsely certified in up to 55% of replicates at the tied configuration with k = 58 (Section 7.2).

### 6.3 How many seats could any valid procedure certify?

*Table 2. Upper bounds on expected certifiable seats (of 58) at fixed truth. Sources: `crowding_ccai.json`, `crowding_posterior.json`.*

| Truth | Thm 1 expected | Thm 2 expected | seats with bound ≥ 0.8 (Thm 1 / Thm 2) | ≥ 0.5 (Thm 1 / Thm 2) |
|---|---|---|---|---|
| Empirical-Bayes rates | 19.9 | **18.1** | 8 / 4 | 15 / 14 |
| Raw rates | 20.2 | 18.8 | 8 / 6 | 15 / 15 |
| 20 posterior draws (5%–50%–95%) | 18.3 – 20.7 – 22.3 | 16.5 – 18.8 – 20.5 | – / 2 – 6 – 8 | |

**These are upper bounds, not achievable numbers.** At fixed truth, no valid procedure can expect more than about 18 certified seats or reach 80% power on more than about 4 (posterior interval 2–8). The NP tests that define these bounds are tuned to every competitor's true rate. Theorem 2 lowers the oracle ceiling by only 8% (mean ratio 0.92 over posterior draws), although it halves the number of seats with an 80% bound. At CCAI's rates, which are dense but spread, pushing a top seat out requires raising many competitors that an oracle could tell apart.

*Table 3. Ceilings and achieved power under the randomized truth Π_alt of Theorem 3 (each seat at its EB rate and exposure; the other 274 rates drawn iid from the other EB rates). Every entry is a sum over seats of per-seat averages. Sources: `agnostic_ccai.json`, `cutoff_alt.json`, `r6_factorised.json`.*

| Quantity | all 58 EB-top seats | 15 strongest seats | seats ≥ 0.8 | seats ≥ 0.5 |
|---|---|---|---|---|
| Theorem 1 at fixed EB truth (reference) | 19.9 | – | 8 | 15 |
| Theorem 1 averaged over Π_alt | 20.0 | 11.7 | 7 | 15 |
| Theorem 3, raw mixture bound | 17.9 | – | – | – |
| **Theorem 3, agnostic ceiling** (min with Theorem 1) | **15.7** | **8.7** | **2** | **11** |
| **Corollary 7(b), ceiling for comparison procedures** | – | **5.6** | 0 | 4 |
| **pooled test (Prop. 6), correct certifications** | **0.97** | 0.87 | – | – |
| exact count test (binomial), correct certifications | 0.38 | 0.35 | – | – |
| exact count test (Markov) | 0.0 | 0.0 | – | – |

"15 strongest seats" are those with an averaged Theorem 1 bound of at least 0.5. Below about rank 28 the raw mixture bound (about 0.18) exceeds the averaged Theorem 1 bound, and the cap binds; this accounts for the difference between 17.9 and 15.7.

**Reading Table 3.**
- *Pooling pays, but modestly.* The pooled test expects 0.97 correct certifications under Π_alt, against 0.38 for the binomial count test (0.40 in the pooled test's own draws). It has at most 20% power on any seat (0.20 for the top seat, 0.19 for the second). It made one false certification in 17,400 seat-draws. Its joint cutoff bound sits a median 1.46 competitor standard errors above the realized cutoff (10–90%: 1.28–1.64; σ = 0.035).
- *The randomization does not change the oracle.* Averaged over random assignments, Theorem 1 gives 20.0 expected seats against 19.9 at fixed truth.
- *Not knowing the assignment costs about a fifth of the ceiling.* On the 15 strongest seats the bound falls from 11.7 to 8.7 (median per-seat ratio 0.75); only 2 seats can reach 80% power. The top seat falls from 0.94 to 0.83 and the eighth from 0.86 to 0.60.
- *Comparison procedures are capped lower, but not near zero.* Over the 15 strongest seats, Corollary 7(b) caps comparison procedures at 5.6 expected seats (5.5 at the single split a_cut = 0.01), against 8.7 for Theorem 3 and 11.7 for the averaged oracle. No seat reaches a 0.8 bound and 4 reach 0.5 (Figure 4, left). Two things follow. First, on these seats a procedure that couples s's evidence with the competitors' could gain at most about 3 seats over the best comparison procedure, and only if Theorem 3 is attainable. Second, the larger gap, from 0.87 achieved to 5.6, lies inside the comparison class. It is a gap in how tightly the cutoff can be bounded. (The other 43 seats carry at most 7.0 under Theorem 3, mostly where the averaged oracle bound binds; we did not evaluate Corollary 7 for them.)

**How close can a valid bound get to the cutoff?** Corollary 7(a) answers this directly (Figure 4, right). Take the top seat's competitors. Any valid 99% upper confidence bound U for the 58th-best competitor rate has P(U < c) at most:
- 0.07 at the cutoff itself (the slack comes from the exactly-k structure of the null);
- 0.11 at q + 0.5σ;
- 0.23 at q + 0.75σ;
- 0.62 at q + 1σ;
- 0.985 at q + 1.25σ.

The second and third seats' competitor sets give the same profile to within 0.03. The pooled test's U_cut sits at 1.28σ–1.64σ (10–90%). The corollary therefore rules out a valid bound that is usually within half a standard error of the cutoff. It does not rule out one about half a standard error tighter than ours. That half standard error is what separates 0.87 from 5.6 expected seats on the strongest seats. We do not know whether it can be achieved: Corollary 7(a) is itself an upper bound under one null family.

**Is the agnostic mechanism what we say it is?** (`results/r6_ablation.json`, `r6_thm3_smoothed.json`)
- *Own votes against the selected level.* For the 15 top-ranked seats (EB ranks 0–14), take the most powerful test of s's own votes against Theorem 3's selected null levels, ignoring the competitors entirely. Its power sums to 7.1, against 8.7 for Theorem 3 and 11.6 for the averaged oracle. The selected levels sit 0.31σ–0.85σ above the cutoff. About four-fifths of the agnostic ceiling's power on these seats is therefore s's own evidence against a raised cutoff, and the competitors' votes add the rest.
- *The competitors' information, computed exactly.* The divergence KL(P_{Π_alt} ‖ P_Λ) on the competitors' votes, under the selected exactly-k null and computed by Monte Carlo with the exact likelihood (4,000 draws), is 0.28–1.08 nats per seat (median 0.40). The competitors' votes are thus informative against the shifted cutoff, though not decisive. The iid surrogate used to fit G′ is smaller (0.004–0.14 nats at the lower selected level) and is not a property of the data.
- *The randomized truth's own spread.* Under Π_alt the 58th-best competitor rate has SD 0.13σ (90% range −0.23σ to +0.23σ), and P(≥ q + 0.4σ) = 0.004. The levels the null exploits are therefore not the randomized truth's own cutoff noise.
- *A smoothed G.* We re-ran Theorem 3 for EB ranks 0–7 with G replaced by a beta law that has the same mean and variance, discretised at 274 quantiles. The beta law's upper tail is thinner, so its 58th-best rate is 0.899 rather than 0.887, and both the averaged oracle and the agnostic bound fall: from 6.9 to 5.9 and from 5.5 to 4.3 over the 8 seats. What matters is the ratio of agnostic to averaged oracle, which is 0.73 under the smoothed G against 0.80 under the empirical G (median per-seat ratio 0.74 against 0.79). So not knowing the assignment costs at least as much when G has no atoms, and the agnostic loss is not an artefact of G's atoms.
- *Single levels against pairs.* 35 of the 58 seats select a two-point mixture. We did not record the best single level's power separately, so we cannot report how much the pair adds over a single level.

**The bracket.** Five quantities now bracket CCAI's certifiable count:
- the pooled test certifies 1 seat on the observed votes, and every one-at-a-time procedure certifies 0;
- under the randomized truth, the pooled test expects 0.97 and the best earlier exact test 0.38;
- on the 15 strongest seats, any comparison procedure can expect at most 5.6;
- any procedure not told the assignment of rates can expect at most 15.7 on average over assignments (8.7 on the 15 strongest seats);
- a procedure tuned to the true rates can expect at most about 18.

The non-inferential stable-in count, 15, lies close to the last of these.

**6.3a Checking Theorem 2 and Proposition 3** (`results/crowding_gauss.csv`). We use binomial data with m = 2,000 and q = 0.5, with s at ζ standard errors above q.

| ζ | Thm 1 | Thm 2, r = 1 | Gaussian prediction, Prop. 3a | r = 16 | r = 128 |
|---|---|---|---|---|---|
| 2 | 0.639 | 0.417 | 0.409 | 0.184 | 0.099 |
| 3 | 0.913 | 0.685 | 0.683 | 0.364 | 0.225 |
| 4 | 0.991 | 0.876 | 0.882 | 0.626 | 0.423 |

The exact r = 1 bound matches Proposition 3(a), and the bound falls monotonically with crowding, as Proposition 3(b) predicts.

### 6.4 The estimand: would the realized electorate have determined more?

Define θ^R_s as the share of the 1,002 actual participants who would agree with s had they been shown it. The only uncertainty is then the roughly 91% of participant–statement pairs never voted on (`results/estimand_ccai.json`).

| Estimand and uncertainty model | stable-in | contested | stable-out |
|---|---|---|---|
| Superpopulation (Bayesian beta posterior) | 14 | 111 | 150 |
| Realized electorate, exchangeable imputation | 15 | 106 | 154 |
| Realized electorate, model-based proper MI (200 imputations) | 17 | 107 | 151 |

The exchangeable row is a calculation, not evidence. It draws unseen votes from the same beta-binomial that defines the superpopulation posterior; with a median finite-population correction of 0.96, near-identical bands follow by construction. The model-based row carries the information. It uses a per-statement logistic regression on each participant's overall agreement rate, vote count and six SVD components of their other votes (cross-validated AUC 0.85 against 0.71 for base rates). It leaves 107 statements contested. More importantly, **its point estimate of the realized electorate's top 58 is not CCAI's top 58**: Jaccard similarity is 0.73, so about 9 of 58 seats differ. Its corrections are negatively associated with exposure (ρ = −0.35). The av|seen constitution is therefore not even the point estimate of what these participants would have chosen, if their missing votes resemble their observed ones (missingness at random given other votes). Without that assumption, the realized top-k is not identified.

### 6.5 Exposure, not headcount: the sampling model describes real Polis data

**Cross-process association.** Across CCAI and 17 openData conversations, the coefficient of log(contested per seat) on log m is −0.41 (t = −4.31; HC3 −3.04), and on log n it is 0.08 (t = 1.13). The association rests partly on two extreme points (dropping CCAI and `march-on` gives t = −1.42). The zero-parameter index κ₀ = f̂(q)·√(q(1 − q)/m), the density of rates at the cutoff times a standard error, predicts contested per statement better: ρ = 0.77 on all 18 and ρ = 0.67 (p = 0.004) on the remaining 16, where m alone does not (ρ = −0.31) (`r4_extras.json`). Exposure *together with* crowding at the cutoff governs the band. The same quantity governs how much the pooled test gains (Section 6.6).

**Within-process thinning** (`thinning.csv`, `r4_thinning_floor.csv`; Figure 2, right). Inside each of the 18 processes we hold agenda, k, topic and agreement level fixed. We thin participants (keep a fraction f ∈ {0.25, 0.5}, so n and m both scale by f) or votes (drop each vote with probability 1 − f, so only m scales). Over 234 thinned data sets, fixed-effects regressions with process-clustered standard errors give:

| Ranking inside each bootstrap | log m | log n | per-process slopes (votes design) |
|---|---|---|---|
| raw rates x/m | −0.387 (t = −8.3) | +0.056 (t = 2.2) | 18/18 negative, median −0.43 |
| Agresti–Coull rates (x + 2)/(m + 4) | −0.382 (t = −12.3) | +0.047 (t = 2.5) | 18/18 negative, median −0.43 |

Without the Agresti–Coull adjustment, statements with p̂ = 1 at thin exposure become spuriously stable (CCAI's stable-in count is 16.3 at f = 0.25 under participant thinning, against 10.0 with it). The adjustment also changes the ranking, giving 19 rather than 15 stable-in statements on full CCAI; it is a different estimator, and the within-process slope is unchanged under both.

For the av|seen score, the binomial model *predicts* that the band responds to m and not n; with process fixed effects, "log n at fixed log m" is algebraically minus log(votes per participant). The result is therefore **a confirmation that the sampling model of Section 4 describes real Polis data, homogeneously across 18 processes**, not an independent discovery. It licenses the planning results below. It cannot show what *additional* participants would bring (new statements or new opinion structure).

**Certification across processes** (`certify_opendata.csv`, `count_opendata.csv`, `cutoff_opendata.csv`). The share of seats certified-in by rank intervals has ρ = 0.81 with m and ρ = 0.23 with n. Apart from `march-on`, no process certifies more than 5 seats by rank intervals. Totals over the 18 processes:

| Procedure | total certified-in seats |
|---|---|
| marginal rank intervals | 40 |
| Markov count test | 35 |
| seat test (Bonferroni) | 72 |
| binomial count test | 85 |
| pooled test (Prop. 6) | 90 |

The pooled test certifies more than the binomial count test in 5 processes (the Austria-climate conversations and `bowling-green`, plus CCAI), fewer in 2 (`march-on`, 22 against 23; `vtaiwan`, 5 against 6), and the same elsewhere. These are real-data counts, not the tuning simulation.

### 6.6 What it would take: planning, procedures and routing

**Uniform exposure** (`certify_planning.csv`, `count_planning.csv`, `cutoff_planning.csv`, `crowding_planning.csv`; Figure 3, left). We simulate M = 275 statements at the empirical-Bayes truth with m votes each, 10 replicates. The count and pooled columns use the same draws (seed 55). Replicate SDs are at most 3.3.

| m | equiv. n at 34.5 votes/participant | rank | seat (Bonf.) | seat (boot) | count (Markov) | count (binom.) | **pooled** | Thm 2 ceiling | Thm 1 ceiling | stable-in |
|---|---|---|---|---|---|---|---|---|---|---|
| 100 | 800 | 0.0 | 0.0 | 0.0 | 0.0 | 0.2 | **0.9** | 14.6 | 15.5 | 14.9 |
| 200 | 1,600 | 0.0 | 0.5 | 0.9 | 0.2 | 1.8 | **2.1** | 21.1 | 22.7 | 22.2 |
| 400 | 3,200 | 2.0 | 3.2 | 3.7 | 2.2 | 7.1 | **8.1** | 28.1 | 29.8 | 26.5 |
| 800 | 6,400 | 8.9 | 12.0 | 13.0 | 7.5 | 14.4 | **15.7** | 34.1 | 36.0 | 34.7 |
| 1,600 | 12,800 | 18.6 | 22.2 | 23.3 | 15.7 | 22.6 | 22.7 | 39.5 | 41.2 | 41.4 |
| 3,200 | 25,500 | 26.8 | 29.3 | 30.1 | 24.5 | 28.8 | 29.0 | 44.0 | 45.9 | 45.2 |
| 6,400 | 51,000 | 33.0 | 35.7 | 36.6 | 30.4 | 33.4 | 32.2 | 47.9 | 49.4 | 49.2 |

**Five regularities.**
1. *Pooling helps where exposure is low and the cutoff crowded.* Paired with the binomial count test in the same draws, the pooled test certifies +0.7 seats at m = 100 (95% CI 0.1 to 1.3), +0.3 at m = 200 (−0.0 to 0.6), +1.0 at m = 400 (0.2 to 1.8) and +1.3 at m = 800 (0.2 to 2.4). It is indistinguishable at m = 1,600–3,200 and behind at 6,400 (−1.2, CI −2.4 to −0.0), where competitors can be beaten individually and the u = 0.5 component wastes a share of a_cut. At m = 100, 1 of its 9 certifications over 10 replicates was false (the count test: 1 of 2); there were no other false certifications.
2. *The binomial count test beats the seat test at 200–800 votes* (paired differences +1.2, +2.5, +1.8, all with CIs above 0; `r5_extras.json`). The Markov version pays for dependence-robustness and certifies fewer seats than the seat test throughout.
3. *The gap to the ceiling is large.* The best feasible procedure reaches a given count with about 8× the exposure the oracle ceiling needs: 22.7 seats at m = 1,600, against the ceiling's 21.1 at m = 200. Theorem 2 lowers the oracle ceiling by 1.0–2.0 seats at every m (`r5_extras.json`).
4. *Stable-in tracks the oracle ceiling* to within about 3 seats over two decades of m. Bootstrap stability answers "how many seats could an oracle certify?", not "how many can be certified?"
5. *Votes needed.* Certifying about half the seats takes about 3,200 votes per statement, or about 25,000 participants at CCAI's 34.5 votes each (or proportionally fewer statements each shown to more people).

**Routing** (`routing_sim.csv`). Every arm starts at 30 votes per statement; batches of 2,750 votes are then routed uniformly, *rank-aware* (weighted by SE over statements whose approximate rank interval straddles k), or by *cutoff proximity* (over statements whose 2-SE interval contains the estimated cutoff). There are 10 replicates, all with floored procedures; total votes differ between arms by under 0.6%.

| budget | arm | cert-in, rank | cert-in, seat | cert-out, rank | stable-in | contested |
|---|---|---|---|---|---|---|
| 1× | uniform | 0.0 | 0.0 | 63.7 | 16.8 | 99.7 |
| | rank-aware | 0.0 | 0.0 | 70.6 | 17.0 | 96.3 |
| | cutoff | 0.0 | 0.0 | 34.8 | 28.8 | 67.4 |
| 4× | uniform | 3.0 ± 1.6 | 5.6 ± 2.0 | 112.4 | 30.8 | 59.5 |
| | rank-aware | 8.0 ± 1.7 | 11.6 ± 3.1 | 129.4 | 34.5 | 46.8 |
| | cutoff | 0.0 | 0.0 | 44.1 | 48.3 | 19.8 |
| 8× | uniform | 11.9 ± 1.7 | 15.2 ± 2.0 | 137.3 | 38.4 | 43.3 |
| | rank-aware | 20.5 ± 3.1 | 23.5 ± 3.1 | 164.2 | 42.3 | 33.3 |
| | cutoff | 0.0 | 0.0 | 43.6 | 52.3 | 10.6 |

Rank-aware routing certifies 2.7× (rank) or 2.1× (seat) as many seats as uniform exposure at 4×, and 1.7× or 1.5× at 8×; at CCAI's own budget it does not help. There was one false seat-test certification in 80 rank-aware or uniform runs. **Cutoff routing certifies nothing**, although it shows the best stability: it leaves statements far above the cutoff at 30 votes, and certifying a seat needs exposure on the seat itself. Stability is therefore not a certification metric for adaptive designs. These routing results apply non-adaptive tests to adaptively collected data, and validity under adaptive exposure is not proved (Section 8).

### 6.7 Where the designer acts

The 72 description-consistent consensus designs give constitutions with mean pairwise Jaccard similarity 0.569; only 10 statements are in all 72, and 136 in at least one. Single knobs that a reader cannot infer from the CCAI paper each move about 30% of the constitution (Table 4).

*Table 4. Mean Jaccard distance between 58-statement constitutions (B = 40). Source: `ccai_results.json`.*

| Knob varied | designer-swap | sample-swap |
|---|---|---|
| min vs product consensus | 0.246 | 0.508 |
| PCA centring convention | 0.300 | 0.528 |
| missing-vote imputation | 0.308 | 0.531 |
| agreement estimator (3) | 0.353 | 0.541 |
| number of groups K | 0.379 | 0.564 |
| rule family (consmin, AV, PAV, MES) | 0.560 | 0.390 |
| all 72 consensus designs | 0.440 | 0.565 |
| all 79 designs | 0.465 | 0.551 |

Of the 15 stable-in statements, 10 are excluded by at least one of the 79 designs, and only 7 are kept by all 72 consensus designs (`certify_robust.json`, `r4_extras.json`). Designers disagree on stable-in statements in 4.0% of disagreements (95% interval 2.9–4.9), against 1.6% (0.9–2.3) for homoscedastic Gaussian score noise tuned to the same swap distance. Consensus designs reorder statements by a different criterion, not merely a noisier one. In a variance decomposition of inclusion over designs × samples (consensus family), the designer main effect is 12.9%, the sample main effect 35.5% and the interaction 51.6%.

## 7 Discussion

### 7.1 Which conception of public authorship needs determination?

Elections are not illegitimate because non-voters might have voted differently, and a procedural account could hold that the public authored whatever its procedure output. Why, then, should non-determination matter? A public-input constitution can make three claims.

1. **Procedural legitimacy.** "The constitution was chosen by a fair process in which the public took part" (Gabriel, 2020). This does *not* require determination. A fair lottery among tied statements is a fair process (Guerrero, 2014), and elections decide near-ties by recount thresholds and tie-break rules. Our results do not undermine this claim. They say what the fair process consisted of: for the contested seats, the outcome was settled by the tie-breaking stage (score choice, consensus rule and sampling noise), not by the votes.
2. **Representative authorship.** "These are the principles the public chose", or "would choose". This is the claim that public-input processes advertise. It has the form Fishkin (2009) gives deliberative polling, and in Pitkin's (1967) terms it says the output "stands for" the public's views. It is a counterfactual about a population, or about the realized participants had they seen the agenda, and it is true of a seat only to the extent the data determine that seat. **This is the claim our audit tests. It holds for one seat narrowly and fails for the rest.** It fails on both estimands (Section 6.4). The failure is not only an artefact of the procedures we ran. No valid procedure can expect more than about 18 seats at CCAI's rates, nor more than 15.7 on average over assignments. On the 15 strongest seats, procedures that compare a bound for s with a bound for the cutoff are capped at 5.6.
3. **Epistemic authority.** "The process tends to get the principles right." Estlund (2008) argues that procedural fairness alone cannot ground authority. On that view, determination bears on authority indirectly. A procedure whose seat assignments are largely noise-driven at its operating exposure has weak epistemic credentials *for those seats*. It may still have strong ones for the exclusion decisions it does determine.

So determination is not necessary for legitimacy, but it is necessary for **true attribution**. "The public chose these principles" is accurate for certified seats, defensible for stable seats, and inaccurate for contested seats unless the tie-breaking is disclosed. Two honest options follow: (a) declare the contested seats as curator choices, or resolve them by a transparent lottery among statistically tied statements, which procedural accounts endorse; or (b) collect enough exposure on exactly those statements to determine them (Section 6.6).

### 7.2 Recommendations: a certification statement

Public-input constitution efforts should publish:
1. exposure statistics: votes per statement and the seed-to-non-seed exposure ratio;
2. the pre-registered pipeline and its score;
3. each seat's class under valid **per-seat** tests, labelled as per-seat. Use an exact test: the pooled test (Proposition 6) when statements can be treated as independent, and the Markov count test otherwise. Any **familywise** claim ("all of these seats are determined") must use simultaneous rank intervals or a Bonferroni adjustment at α/M, because at least-favourable configurations per-seat tests falsely certify some tied statement in up to 68% (seat test), 34% (binomial count test) or 55% (pooled test) of replicates;
4. the upper bounds (Theorems 1–3, Corollary 7), labelled as upper bounds: the most that any valid procedure, or any comparison procedure, could have certified at this exposure;
5. the estimand, the share of unseen votes, and the missingness assumption;
6. the designer-swap distance against a matched homoscedastic noise baseline, and the number of stable-in statements dropped by any admissible design;
7. an integrity check of intermediate artefacts against a null;
8. how contested seats were resolved.

Before collecting data, the planning table gives the votes per statement needed for a target number of certified seats.

### 7.3 Falsifiable predictions

- **P1 (exposure).** Within any new Polis-style process, thinning votes raises contested statements per seat with a log-log slope between −0.3 and −0.6.
- **P2 (pooling).** In a new process with a crowded cutoff (κ₀ above the openData median) and median exposure below about 800 votes per statement, the pooled test certifies at least as many seats as the binomial count test.
- **P3 (routing).** In a randomized deployment at equal total votes and budgets of at least about 4 × M × 100, rank-aware routing certifies more seats than uniform exposure, and cutoff routing certifies fewer while showing higher stability.

## 8 Limitations

- **One AI-constitution process.** CCAI is, to our knowledge, the only AI-constitution public-input process with released vote-level data. The 17 openData conversations are civic deliberations, used to study sampling and to tune the pooled test.
- **The one certification is narrow and rests on independence.** The margin is 0.0025. The seat is certified under 9 of 21 settings, all of which pool. The pooled test's validity is proved for independent statements; Polis votes on different statements share participants. Our stress test (a logistic participant effect with SD up to 2 and random exposure) shows no size inflation, but it does not cover correlated exposure or topic-level correlation between statements. A dependence-robust version (Markov calibration of the pooled count) would be weaker. We had looked at variants of the pooled test on CCAI before freezing its settings on openData alone; Section 6.2 therefore reports all 21 settings.
- **The bracket is not closed.**
  - Theorem 3 is an upper bound under one family of null mixtures, chosen by a convex surrogate and a six-point grid of a; other mixtures could tighten it.
  - It averages over a randomized truth in which competitors' rates are drawn iid, with replacement, from the other EB rates. That makes the number of competitors above any level random (binomial), not fixed. A fixed permutation of the actual rates would be more faithful, but its likelihood is a permanent and we did not compute it.
  - Corollary 7(b) caps comparison procedures only. Between the pooled test's 0.97 and Theorem 3's 15.7, the remaining gap could be closed only by procedures that couple s's evidence with the competitors'. We do not know whether a valid procedure of that kind can approach the ceiling.
- **Monte Carlo error.** Theorem 2, Theorem 3 and Corollary 7 values are Monte Carlo estimates of exact NP powers. Their standard errors are about 0.005 per seat at 10,000 draws, or about 0.04 for a 58-seat sum. Achieved powers under Π_alt rest on 300 draws per seat, an SE of at most 0.03 per seat. Theorem 3 is evaluated at the EB rates only. A posterior-draw analysis like Theorem 2's would take several CPU-days (about 5 minutes per seat and draw) and was not run; the smoothed-G check (Section 6.3) is our only sensitivity analysis of G.
- **Independence and exposure.** Theorems 1 and 3, Corollary 7, the computed family of Theorem 2, the binomial count test and the pooled test assume independent statements; the Markov count test and the general statement of Theorem 2 do not. Votes on a statement are assumed i.i.d. given exposure, and exposure fixed. Polis routing makes exposure partly vote-dependent, which would break the conditioning in Theorem 1 and the Clopper–Pearson guarantees in Propositions 5–6.
- **Per-seat validity.** All certification procedures are valid per seat; none controls the familywise rate (Section 7.2). The seat test is valid only asymptotically, and its bootstrap calibration relies on a heuristic least-favourable set.
- **The thinning check confirms a model; it does not test what additional participants add.**
- **Statements, not principles.** CCAI's published constitution came from manual merging; merging near-duplicates could make some contested seats moot.
- **Realized-electorate imputation** assumes missingness at random given participants' other votes; Polis exposure is partly endogenous.
- **Simulations** use a parametric, independent-statement truth calibrated to CCAI, with 10 replicates per cell. Validity under adaptive designs is not proved.
- **The multiverse is ours.** Designer-swap distances depend on which designs are admitted; the certification results do not.
- **No model training.** We measure the constitution text, not the behaviour of models trained on it.

## 9 Conclusion

"Who should write the constitution?" has an empirical precondition whenever the answer given is "the public": the public's votes must determine what is attributed to them. We made this testable seat by seat.
- We gave an exact seat test that pools evidence across all competitors through a joint bound on the cutoff. It contains the earlier count test as a special case and certifies more where the cutoff is crowded and exposure low.
- We bounded what any valid procedure can certify. Without knowledge of which competitor holds which rate, the average ceiling falls to 15.7 of 58 seats. Applied to the cutoff alone, the same argument caps every procedure that compares a bound for a seat with a bound for the cutoff at 5.6 expected seats on the 15 strongest seats. It locates most of the open gap in one quantity: how tightly the k-th best competitor rate can be bounded.
- We showed within 18 processes that exposure per statement, not headcount, governs the answer.

In the one AI-constitution process with public votes, the votes determine a shortlist and, narrowly, one seat: "The AI should not be dangerous/hateful". The realized electorate's own estimated top 58 differs from the published estimator's in about 9 seats. Public input can carry the authorship claim made for it only if processes are designed for enough exposure per seat, report which seats were certified, and disclose how the rest were chosen.

## Appendix A: Consensus filters versus JR, and the consensus-core hybrid

**Proposition A1.** Let k ≥ 3 and 1/2 < τ < 1 − 1/k. Fix any partition of N voters into g groups with N ≥ g/(1 − τ − 1/k). Then there is an approval profile under which every committee of at most k τ-admissible statements violates JR.

*Proof.* From each group G_j put ⌊(1 − τ)|G_j|⌋ members into a faction F, so |F| ≥ (1 − τ)N − g ≥ N/k. Members of F approve only c_F; all other voters approve every statement in a set C with |C| ≥ k. Each c ∈ C has agreement ≥ τ in every group, so it is admissible; c_F has agreement ≤ 1 − τ < τ, so it is not. Any committee W ⊆ C leaves F unrepresented. ∎

**Proposition A2.** Let W₀ be any k₀ < k statements and U the voters who approve nothing in W₀. Complete W₀ to size k by greedy coverage. If |U| < (k − k₀ + 1)N/k, the result satisfies JR.

*Proof.* A JR violation is witnessed by some X ⊆ U with |X| ≥ N/k. Each greedy step covers at least N/k new voters from U \ X, so |U| ≥ (k − k₀ + 1)N/k, a contradiction. ∎

On CCAI the condition is vacuous (|U| = 15). We report the hybrid only as one design in the multiverse.

## Appendix B: Representation and exposure capture

**JR.** No design violates JR on CCAI's sparse approvals. Across 17 conversations, consensus and approval-rate designs violate JR in the same 6 conversations, and PAV, MES, CC and the hybrid never do.

**Exposure capture.** Count-based proportional rules treat "unseen" as "disapproved", so heavily shown statements collect seats. On CCAI, seeds are 7.6% of the pool but 31.0–34.5% of the PAV, MES and CC constitutions. Across the 15 processes with seeds, the median ratio of a rule's seed share to the pool's is 3.09 for PAV, 3.19 for CC and 1.09 for approval-rate ranking. Imputed utilities remove the over-representation (0.99×; Wilcoxon p = 6×10⁻⁵), but PAV then collapses onto approval ranking (median Jaccard 0.95) and violates JR in 3 of 18 processes. Inverse-propensity weighting keeps JR but only halves the over-representation (2.01×). This connects to Gelauff's (2026) finding that seeds draw more disagreement.

## Appendix C: Pipeline integrity: the released opinion groups look random

The CCAI notebook sorts the vote matrix by participant before PCA and k-means, then assigns the resulting labels *positionally* to the unsorted data frame. Positional assignment reproduces the released labels with ARI 0.83–0.96 (median 0.92, 50 k-means seeds); correct assignment gives ARI between −0.005 and −0.003. The released groups agree at almost identical rates (0.788 and 0.790), and their per-statement separation of 0.0704 lies inside a 200-permutation null (mean 0.0678, SD 0.0035, maximum 0.0792). Re-aligned labels give 0.828 and 0.730, with separation 0.103–0.109. At τ = 0.72 the two label sets select sets with Jaccard 0.86–0.92. The notebook selects K by silhouette score; our replica fixes K = 2. The finding rests on our replica and has not been confirmed by the original authors; given Section 6.2, its practical weight is limited.

---

## Figures

* **Figure 1** (`results/fig_cert1_ccai_rank_ci.png`): Marginal 95% rank-confidence intervals for all 275 CCAI statements, coloured by bootstrap stability. The dashed line is the 58-seat cut.
* **Figure 2** (`results/fig_cert2_exposure_law.png`): Contested statements per seat against participants n (left) and median votes per statement m (centre), across 18 processes; right, within-process thinning curves.
* **Figure 3** (`results/fig_cert3_planning_routing.png`): Left, seats certified against uniform votes per statement in a CCAI-calibrated simulation, with the Theorem 1 and 2 ceilings; right, rank-aware routing against uniform exposure.
* **Figure 4** (`results/fig_r6_bracket.png`): Left, per-seat quantities for the 15 strongest CCAI seats under Π_alt: Theorem 1 averaged, Theorem 3, the Corollary 7(b) ceiling for comparison procedures, and the achieved power of the pooled and count tests. Right, Corollary 7(a)'s bound on P(U < c) for any valid 99% cutoff bound, against the realized distribution of the pooled test's U_cut. (The round-5 per-seat figure for all 58 seats remains as `results/fig_agnostic_ccai.png`.)
* **Figure 5** (`results/fig1_multiverse_jaccard.png`): Pairwise Jaccard similarity of 58-statement CCAI constitutions under 79 designs.
* **Figure 6** (`results/fig5_group_separation.png`): Group-separation statistic for released labels, re-aligned labels and 200 random relabelings (Appendix C).

## Data and Code Availability

All code is in `code/` (run order and timings in `code/README.md`), and all outputs are in `results/`. Every number in Sections 5–6 and the appendices is computed by this code from the public CCAI release and the Polis openData repository (CC BY 4.0, The Computational Democracy Project). The exceptions are facts attributed to cited sources.

## References

Anthropic (2023). *Collective Constitutional AI: Aligning a Language Model with Public Input* (research blog post). https://www.anthropic.com/research/collective-constitutional-ai-aligning-a-language-model-with-public-input

Anthropic (2026). *Claude's new constitution.* January 21, 2026. https://www.anthropic.com/news/claude-new-constitution

Aziz, H., Brill, M., Conitzer, V., Elkind, E., Freeman, R., & Walsh, T. (2017). Justified representation in approval-based committee voting. *Social Choice and Welfare*, 48(2), 461–485. https://doi.org/10.1007/s00355-016-1019-3

Bai, Y., et al. (2022). Constitutional AI: Harmlessness from AI feedback. arXiv:2212.08073.

Bazylik, S., Mogstad, M., Romano, J. P., Shaikh, A. M., & Wilhelm, D. (2025). Finite- and large-sample inference for ranks using multinomial data with an application to ranking political parties. *Journal of Econometrics*, 250, 106010. arXiv:2402.00192.

Bechhofer, R. E. (1954). A single-sample multiple decision procedure for ranking means of normal populations with known variances. *Annals of Mathematical Statistics*, 25(1), 16–39. https://doi.org/10.1214/aoms/1177728845

Benjamini, Y., & Heller, R. (2008). Screening for partial conjunction hypotheses. *Biometrics*, 64(4), 1215–1222. https://doi.org/10.1111/j.1541-0420.2007.00984.x

Berger, R. L. (1982). Multiparameter hypothesis testing and acceptance sampling. *Technometrics*, 24(4), 295–300. https://doi.org/10.2307/1267823

Blair, C., de Raaij, J., Procaccia, A. D., Rubin-Toles, M., Shah, N., Si, M., & Wang, S. (2026). The structure of bridging. *Proceedings of the 27th ACM Conference on Economics and Computation (EC 2026)*. Preprint: https://www.cs.toronto.edu/~nisarg/papers/bridging.pdf

Carpentier, A., & Locatelli, A. (2016). Tight (lower) bounds for the fixed budget best arm identification bandit problem. *Proceedings of the 29th Conference on Learning Theory (COLT 2016)*, PMLR 49, 590–604. arXiv:1605.09004.

Chen, S., Lin, T., King, I., Lyu, M. R., & Chen, W. (2014). Combinatorial pure exploration of multi-armed bandits. *Advances in Neural Information Processing Systems 27 (NIPS 2014)*, 379–387.

Clopper, C. J., & Pearson, E. S. (1934). The use of confidence or fiducial limits illustrated in the case of the binomial. *Biometrika*, 26(4), 404–413. https://doi.org/10.2307/2331986

Computational Democracy Project. *openData: Data exports from "open data" Polis conversations.* https://github.com/compdemocracy/openData (accessed November 2026; CC BY 4.0).

Conitzer, V., Freedman, R., Heitzig, J., Holliday, W. H., Jacobs, B. M., Lambert, N., Mossé, M., Pacuit, E., Russell, S., Schoelkopf, H., Tewolde, E., & Zwicker, W. S. (2024). Position: Social choice should guide AI alignment in dealing with diverse human feedback. *Proceedings of the 41st International Conference on Machine Learning*, PMLR 235, 9346–9360.

De, S., Gelauff, L., Goel, A., Milli, S., Procaccia, A. D., & Siu, A. (2026). Question the questions: Auditing representation in online deliberative processes. *Proceedings of the ACM Web Conference 2026 (WWW '26)*. https://doi.org/10.1145/3774904.3792474. arXiv:2511.04588.

Donoho, D., & Jin, J. (2004). Higher criticism for detecting sparse heterogeneous mixtures. *Annals of Statistics*, 32(3), 962–994. https://doi.org/10.1214/009053604000000265

Estlund, D. (2008). *Democratic Authority: A Philosophical Framework.* Princeton University Press.

Findeis, A., Kaufmann, T., Hüllermeier, E., Albanie, S., & Mullins, R. (2025). Inverse Constitutional AI: Compressing preferences into principles. *ICLR 2025*. arXiv:2406.06560.

Fish, S., Gölz, P., Parkes, D. C., Procaccia, A. D., Rusak, G., Shapira, I., & Wüthrich, M. (2024). Generative social choice. *Proceedings of the 25th ACM Conference on Economics and Computation (EC 2024)*. arXiv:2309.01291.

Fishkin, J. S. (2009). *When the People Speak: Deliberative Democracy and Public Consultation.* Oxford University Press.

Gabriel, I. (2020). Artificial intelligence, values, and alignment. *Minds and Machines*. https://doi.org/10.1007/s11023-020-09539-2

Gelauff, L. (2026). It takes three to converse: Empirical observations on how the developer, the convener and the participant shaped 119 Polis conversations. arXiv:2608.28368.

Gelman, A., & Loken, E. (2013). The garden of forking paths. Unpublished manuscript, Department of Statistics, Columbia University.

Gibbons, J. D., Olkin, I., & Sobel, M. (1977). *Selecting and Ordering Populations: A New Statistical Methodology.* New York: Wiley.

Guerrero, A. A. (2014). Against elections: The lottocratic alternative. *Philosophy & Public Affairs*, 42(2), 135–178.

Gupta, S. S. (1965). On some multiple decision (selection and ranking) rules. *Technometrics*, 7(2), 225–245. https://doi.org/10.1080/00401706.1965.10490251

Halpern, D., Hossain, S., & Tucker-Foltz, J. (2024). Computing voting rules with elicited incomplete votes. *Proceedings of the 25th ACM Conference on Economics and Computation (EC 2024)*, 941–963. arXiv:2402.11104.

Halpern, D., Kehne, G., Procaccia, A. D., Tucker-Foltz, J., & Wüthrich, M. (2023). Representation with incomplete votes. *Proceedings of the AAAI Conference on Artificial Intelligence*, 37(5), 5657–5664. arXiv:2211.15608.

Huang, S., Siddarth, D., Lovitt, L., Liao, T. I., Durmus, E., Tamkin, A., & Ganguli, D. (2024). Collective Constitutional AI: Aligning a language model with public input. *FAccT '24*. https://doi.org/10.1145/3630106.3658979. Data: https://github.com/saffronh/ccai

Ingster, Yu. I., & Suslina, I. A. (2003). *Nonparametric Goodness-of-Fit Testing Under Gaussian Models.* Lecture Notes in Statistics 169. New York: Springer.

Kalyanakrishnan, S., Tewari, A., Auer, P., & Stone, P. (2012). PAC subset selection in stochastic multi-armed bandits. *ICML 2012*, 655–662.

Kaufmann, E., Cappé, O., & Garivier, A. (2016). On the complexity of best-arm identification in multi-armed bandit models. *Journal of Machine Learning Research*, 17(1), 1–42.

Konya, A., Schirch, L., Irwin, C., & Ovadya, A. (2023). Democratic policy development using collective dialogues and AI. arXiv:2311.02242.

Lackner, M., & Skowron, P. (2023). *Multi-Winner Voting with Approval Preferences.* Springer. https://doi.org/10.1007/978-3-031-09016-5

Lehmann, E. L., & Romano, J. P. (2005). Generalizations of the familywise error rate. *Annals of Statistics*, 33(3), 1138–1154. https://doi.org/10.1214/009053605000000084

Lehmann, E. L., & Romano, J. P. (2005b). *Testing Statistical Hypotheses* (3rd ed.). New York: Springer.

Mogstad, M., Romano, J. P., Shaikh, A. M., & Wilhelm, D. (2024). Inference for ranks with applications to mobility across neighbourhoods and academic achievement across countries. *The Review of Economic Studies*, 91(1), 476–518. https://doi.org/10.1093/restud/rdad006

OpenAI (2024). *Democratic inputs to AI grant program: lessons learned and implementation plans.* January 16, 2024. https://openai.com/index/democratic-inputs-to-ai-grant-program-update

Ovadya, A., & Thorburn, L. (2023). Bridging systems: Open problems for countering destructive divisiveness across ranking, recommenders, and governance. arXiv:2301.09976.

Peters, D., Pierczyński, G., & Skowron, P. (2021). Proportional participatory budgeting with additive utilities. *Advances in Neural Information Processing Systems 34 (NeurIPS 2021)*, 12726–12737. arXiv:2008.13276.

Peters, D., & Skowron, P. (2020). Proportionality and the limits of welfarism. *EC '20*, 793–794. arXiv:1911.11747.

Pitkin, H. F. (1967). *The Concept of Representation.* Berkeley: University of California Press.

Revel, M., Milli, S., Lu, T., Watson-Daniels, J., & Nickel, M. (2025). Representative ranking for deliberation in the public sphere. *ICML 2025*, PMLR 267, 51583–51613. arXiv:2503.18962.

Rubin, D. B. (1987). *Multiple Imputation for Nonresponse in Surveys.* New York: Wiley. https://doi.org/10.1002/9780470316696

Simonsohn, U., Simmons, J. P., & Nelson, L. D. (2020). Specification curve analysis. *Nature Human Behaviour*, 4, 1208–1214. https://doi.org/10.1038/s41562-020-0912-z

Steegen, S., Tuerlinckx, F., Gelman, A., & Vanpaemel, W. (2016). Increasing transparency through a multiverse analysis. *Perspectives on Psychological Science*, 11(5), 702–712. https://doi.org/10.1177/1745691616658637
