# Explain Where the User Knows Better: A Substitution Model of How Lay Users Use Feature Explanations, and When Explanations Hurt

**Target venue:** ACM FAccT (Conference on Fairness, Accountability, and Transparency), full paper

## Abstract

Feature-attribution explanations are the default way of explaining an AI decision to the person it affects, yet controlled studies repeatedly find that they raise acceptance of the AI's advice whether or not the advice is right, and seldom improve the joint decision. We give a formal account of when and why this happens, and use it to derive what a lay-facing explanation should show. In our model a user reads the contributions an explanation reveals and, on the features where they hold a belief of their own, replaces a fraction α of the model's contribution by their own estimate. This *substitution* rule is a feature-level version of the weight-of-advice behaviour documented in the advice-taking literature. If the model's coefficient error on feature *j* has variance a_j² and the user's has variance b_j², showing feature *j* to the user reduces the error variance of the final decision by α x_j²[(2−α)a_j² − αb_j²]. Three consequences follow. (i) Showing a feature improves expected accuracy if and only if b_j²/a_j² < (2−α)/α; at the average advice weight reported in a meta-analysis of the judge–advisor literature (α ≈ 0.63), the user's error on that feature must be below about 1.47 times the model's. (ii) When the model's errors are aleatoric relative to what the user knows (a_j → 0), no explanation can raise accuracy and every explanation the user acts on lowers it. (iii) The accuracy-maximising set of k features is the top-k by this gain, which depends on model uncertainty, user knowledge and the case, but not on the unknown true weights; the conventional choice, the k largest attributions, is optimal only by coincidence. A user who weights their own belief by the precision ratio α_j = a_j²/(a_j²+b_j²) is never harmed. Monte Carlo simulation (200,000 cases per condition) matches the analytic accuracy to within 0.0034 and reproduces the predicted sign of the gain in all 91 cells of an (α, b/a) grid away from the boundary. In a semi-synthetic test on the Statlog German Credit data, with real applicants, real labels and small-sample models but simulated lay users, the conventional top-3-attribution explanation lowered decision accuracy in all 12 conditions (by 0.3 to 3.9 points). Gain-based selection beat it in 11 of 12 conditions, mostly by declining to show features when users were poorly informed, but did not reliably raise accuracy above the no-explanation baseline. Part of the shortfall comes from correlated coefficient errors, which the independent-error theory ignores; a covariance-aware extension removes the loss, although its gains stay within noise. On the question of how AI decisions should be explained to ordinary users, the results point to a specific answer: show the reasons the user is in a position to check, where the model is least certain, and tell the user how certain the model is about each one. When the model's errors lie outside what the user knows, explanations should not be expected to improve decisions. We ran no study with people; we state four falsifiable predictions and a protocol for testing them.

## 中文摘要

面向普通用户解释AI决策时，最常见的形式是特征归因（列出推高或拉低评分最多的几个因素）。然而大量对照实验发现，这类解释往往只是提高了用户对AI建议的接受度，不论建议对错，很少改善最终决策。本文给出一个形式模型来说明这一现象何时发生、为何发生，并据此推导解释应当展示什么。模型中的用户在阅读解释时，对自己有看法的特征，把模型给出的贡献按比例α替换为自己的估计；这一“替代”规则是建议采纳研究中“部分采纳建议”行为在特征层面的推广。若模型在特征j上的系数误差方差为a_j²、用户的为b_j²，则展示特征j使最终决策误差方差减少 α x_j²[(2−α)a_j² − αb_j²]。由此得到三点结论：（1）展示某特征能提高期望准确率，当且仅当 b_j²/a_j² < (2−α)/α；按建议采纳元分析给出的平均权重（α≈0.63），用户在该特征上的误差须小于模型误差的约1.47倍。（2）若模型的错误相对于用户所知是偶然性（不可约）的，任何解释都无法提高准确率，用户据之调整只会降低准确率。（3）在只能展示k个特征时，最优集合是按上述增益排序的前k个，它取决于模型不确定性、用户知识和具体个案，而不依赖未知的真实权重；常规做法（归因绝对值最大的k个）只是偶然才最优。按精度加权（α_j = a_j²/(a_j²+b_j²)）的用户永远不会受损。蒙特卡洛模拟（每个条件20万个案例）与解析准确率相差不超过0.0034，并在(α, b/a)网格中远离边界的全部91个格点上复现了理论预测的增益符号。在基于德国信用数据（Statlog German Credit）的半合成实验中（真实申请人、真实标签、小样本模型，用户为模拟），常规的“前3个最大归因”解释在全部12个条件下都降低了决策准确率（降幅0.3至3.9个百分点）；按增益选择在12个条件中的11个优于常规做法，主要是因为在用户知识不足时不展示特征，但并未稳定地高于“不解释”的基线。部分原因是特征相关导致的系数误差相关，独立误差理论忽略了这一点，考虑协方差的扩展可以消除这部分损失，但其增益仍在噪声范围内。因此，对“如何向普通用户解释AI决策”的回答是具体的：展示用户有能力判断的理由，优先展示模型最不确定的理由，并告诉用户模型对每条理由有多确定；当模型的错误超出用户所知范围时，不应期待解释能改善决策。本文没有进行真人实验，我们提出了四条可证伪的预测和相应的检验方案。

## 1 Introduction

People affected by automated decisions are increasingly entitled to an explanation. The EU AI Act gives a person subject to a decision based on a high-risk system the right to "clear and meaningful explanations of the role of the AI system in the decision-making procedure and the main elements of the decision taken" (Regulation (EU) 2024/1689, Art. 86). In practice the "main elements" are almost always communicated as a feature attribution: the few input features that pushed the score up or down the most, computed by SHAP or LIME (Lundberg and Lee, 2017; Ribeiro et al., 2016) and displayed as a short list or bar chart.

The empirical record on whether such explanations help the people who receive them is discouraging. In studies where the AI and the human were of similar accuracy, explanations increased the probability that people accepted the AI's recommendation regardless of whether it was correct, and did not improve team accuracy beyond showing the model's confidence (Bansal et al., 2021). Making a model more transparent made participants less able to detect its large mistakes (Poursabzi-Sangdeh et al., 2021). Feature-based explanations increased over-reliance in a think-aloud study, whereas example-based explanations did not (Chen et al., 2023). Explanations reduced over-reliance when the task was hard and the explanation easy to check (Vasconcelos et al., 2023), and Fok and Weld (2024) argue from a review of such studies that explanations help only when they let the person *verify* the AI's answer. These findings are usually reported as a set of conditions under which explanations did or did not work. What is missing is a model that predicts, for a given user, model and case, whether a particular explanation will help, and that therefore says what to show.

This paper supplies such a model for the most common explanation format, additive feature contributions, and for the most common situation of an ordinary user: someone with no knowledge of the model's internals, who does have beliefs about a few of the inputs (their own income, the length of the loan they want, whether their job is stable) and none about the rest. We model the user as doing something simple with the explanation. Where a shown feature is one they have a view about, they adjust the model's contribution for it towards their own estimate, by a fraction α. Where they have no view, they take the contribution at face value. This is the feature-level analogue of the judge–advisor result that people move a fraction of the way from their own estimate toward advice (Yaniv and Kleinberger, 2000; Bonaccio and Dalal, 2006); a meta-analysis of 129 judge–advisor datasets puts the average weight placed on advice from a neutrally described advisor at about 0.37 (Bailey et al., 2023), i.e. α ≈ 0.63 on one's own view.

**Contributions.**

1. **A substitution model of explanation use** in which the effect of any feature-attribution explanation on the accuracy of the user's final decision is available in closed form (Section 3). The model needs three per-feature quantities: the model's coefficient uncertainty a_j, the user's belief error b_j and the user's weight on their own belief α.
2. **A harm condition and an impossibility result** (Corollaries 1 and 2). Showing a feature helps if and only if b_j²/a_j² < (2−α)/α. When the model's errors do not come from the features the user can assess (a_j → 0), explanations cannot improve accuracy and any explanation the user acts on reduces it. This gives a precise version of the verifiability thesis of Fok and Weld (2024) and of the acceptance-without-improvement finding of Bansal et al. (2021).
3. **The optimal explanation under an attention budget** (Theorem 1). For any budget k, the accuracy-maximising set is the top-k features by a gain that does not depend on the unknown true model. The standard top-|attribution| rule is a different criterion and coincides with the optimum only by coincidence. For a user who weights their belief by precision, every shown feature helps (Proposition 2), so communicating per-feature model uncertainty is a second design lever.
4. **Evidence from simulation and from real data** (Sections 5–6): a Monte Carlo check of the theory, and a semi-synthetic test on the Statlog German Credit data (Hofmann, 1994) in which the explainer must estimate model uncertainty by bootstrap and the user model is a noisy copy of a model fitted on disjoint applicants. We also report where the model's assumptions fail on real data: correlated coefficient errors make the independent-error rule harmful with scarce data, which a covariance-aware extension (Proposition 3) removes.
5. **Four falsifiable predictions and a protocol** for testing them with human participants (Section 7). We ran no human-subjects study; all user behaviour in this paper is simulated.

## 2 Related Work

**What lay users need from explanations.** Miller (2019) reviews work in philosophy and psychology showing that human explanations are contrastive, selected and social: people do not want every cause, they want the few that matter to them. Doshi-Velez and Kim (2017) distinguish application-grounded, human-grounded and functionally grounded evaluation of interpretability and argue that the first two are needed when explanations are meant for people. Liao et al. (2020) interviewed designers of AI products and found that explanation needs vary with the user and that algorithmic explanations often do not match the questions users ask. Kulesza et al. (2013) found that the soundness and completeness of explanations shape the mental models that end users form. Ehsan et al. (2024) found that people with and without an AI background both place unwarranted faith in numerical explanations, for different reasons. Counterfactual explanations (Wachter et al., 2018) address the recipient's question "what would I have to change?" and are an alternative format we do not model.

**Do explanations improve decisions?** Studies of AI-assisted decision making measure whether explanations change the accuracy of the human's final decision and the appropriateness of their reliance. Bansal et al. (2021) found that explanations raised acceptance of AI advice regardless of its correctness. Zhang et al. (2020) found that confidence scores calibrated trust but local explanations did not, and that calibrated trust alone did not improve accuracy unless the human had complementary knowledge. Poursabzi-Sangdeh et al. (2021) found that more transparent models impaired detection of model errors. Buçinca et al. (2021) reduced over-reliance with cognitive forcing designs. Schemmer et al. (2023) defined appropriateness of reliance as a two-dimensional measure and examined the effect of explanations on it. Chen et al. (2023) identified intuitions about the outcome, the features and the AI's limits as determinants of reliance. Vasconcelos et al. (2023) proposed a cost–benefit account in which people engage with an explanation only when the benefit exceeds the cost. Fok and Weld (2024) argue that explanations help only when they enable verification. Hase and Bansal (2020) evaluate explanations by simulatability, the user's ability to predict the model. Our model concerns accuracy and reliance, not simulatability, and gives a mechanism for when verification is possible: the user must hold a belief about a shown feature that is more accurate than the model's, by a margin that depends on how strongly they act on it.

**Complementarity and decision-theoretic evaluation.** Steyvers et al. (2022) model human–AI complementarity as Bayesian combination of two classifiers with correlated errors. Hemmer et al. (2025) identify information asymmetry and capability asymmetry as the sources of complementarity. Guo et al. (2026a) define the value of information in human–AI decisions and propose ILIV-SHAP, which highlights features carrying information the human has not used; Guo et al. (2026b) define the value of an explanation as its effect on decision performance and separate an upper bound, a human-complementary value and a behavioural value. Our work is closest to these. The difference is the source of complementarity and the behavioural model. In the work of Guo and colleagues, complementarity is about *information*: signals one agent observes and the other does not. In ours both parties see the same case; complementarity is about *knowledge of how a feature bears on the outcome*, and the explanation is the channel through which that knowledge is applied. Making the user's response explicit (partial substitution with weight α) is what yields a harm condition and a selection rule in closed form.

**Selecting what to explain.** Lai et al. (2023) generate selective explanations that match a recipient's stated preferences and report reduced over-reliance. Fukuchi and Yamada (2024) choose, per trial, the explanation predicted to move a user toward a desired decision. Our selection rule is derived rather than learned and depends on per-feature uncertainty of the model and the user, which makes it usable without per-user training data, at the price of the model's assumptions.

**Advice taking.** In judge–advisor experiments people move only part of the way toward advice (egocentric discounting; Yaniv and Kleinberger, 2000), and the weight depends on cues about advisor quality (Bonaccio and Dalal, 2006; Bailey et al., 2023). We borrow this partial-adjustment form and apply it per feature.

## 3 Model

### 3.1 Setting

A case is a feature vector x ∈ ℝ^d. The outcome is y = 1[μ(x) + ε > 0], where μ(x) = w*·x is the true score and ε ~ N(0, σ_ε²) is outcome noise independent of everything else. Features are centred, so w*_j x_j is feature *j*'s contribution relative to an average case.

The AI uses weights w_A = w* + δ and recommends ŷ_A = 1[m_A > 0] with m_A = w_A·x. Its explanation for case x on a shown set S ⊆ {1, …, d} reveals the contributions c_j = w_{A,j} x_j for j ∈ S together with the recommendation. For a linear model with centred features these are exactly the SHAP values (Lundberg and Lee, 2017); for a non-linear model they are a local linearisation, which our analysis treats as exact.

The user holds beliefs u_j = w*_j + η_j about the effect of the features in a set K (the features they "have a view about"), and none about the rest. We treat δ_j and η_j as independent, zero-mean, with variances a_j² and b_j², independent of x and ε. Gaussianity is assumed for the accuracy formula; the variance results need only the second moments. For j ∉ K set b_j = ∞.

These variances are taken from the point of view of the explainer, who knows how uncertain the model is about each coefficient (for instance from a bootstrap or a posterior) and has population-level knowledge of how accurate users' beliefs are about each feature (for instance from a calibration study), but does not know the realised errors δ and η.

### 3.2 How the user uses an explanation

**Substitution rule.** On reading an explanation that shows S, the user forms the score

  m = m_A + Σ_{j ∈ S∩K} α_j (u_j − w_{A,j}) x_j,      (1)

and decides ŷ = 1[m > 0]. For each shown feature on which they hold a view, the user moves the model's contribution c_j a fraction α_j ∈ [0, 1] of the way toward their own estimate u_j x_j. α_j = 0 is complete deference, α_j = 1 complete replacement. Features they have no view on are accepted as given. With no explanation (S = ∅) the user follows the AI.

The rule is deliberately simple. It omits the user's independent judgement of the whole case (which is present without any explanation and would act through a different channel) and any strategic decision to ignore the explanation (Vasconcelos et al., 2023). It isolates the channel we are interested in: the explanation as the means by which a user's feature-level knowledge enters the decision. Section 9 discusses what this omission leaves out.

### 3.3 Final-decision error

Substituting w_A = w* + δ and u = w* + η into (1), the error of the user's score is

  e = m − μ = Σ_{j ∉ S∩K} δ_j x_j + Σ_{j ∈ S∩K} [(1 − α_j) δ_j + α_j η_j] x_j.

Conditional on x it has mean zero and variance

  v_S(x) = Σ_{j ∉ S∩K} a_j² x_j² + Σ_{j ∈ S∩K} [(1 − α_j)² a_j² + α_j² b_j²] x_j² = v_∅(x) − Σ_{j ∈ S∩K} g_j(x),     (2)

where the *gain* of showing feature j is

  g_j(x) = α_j x_j² [(2 − α_j) a_j² − α_j b_j²].      (3)

## 4 Theory

**Lemma 1 (accuracy is decreasing in error variance).** Fix x with μ = μ(x) ≠ 0 and let e | x ~ N(0, v). The probability that the user's decision matches the outcome is

  A(μ, v) = Φ(μ/σ_ε) Φ(μ/√v) + (1 − Φ(μ/σ_ε))(1 − Φ(μ/√v)) = ½ + 2 (Φ(μ/σ_ε) − ½)(Φ(μ/√v) − ½),

which is strictly decreasing in v.

*Proof.* The decision is correct if sign(μ + e) = sign(μ + ε); e and ε are independent given x, which gives the first expression; the second is algebra. Both bracketed factors have the sign of μ, and |Φ(μ/√v) − ½| strictly decreases in v. ∎

**Theorem 1 (optimal explanation under an attention budget).** For a user following (1) and any case x, among all sets S with |S| ≤ k, expected decision accuracy is maximised by showing the (at most k) features in K with the largest strictly positive gains g_j(x). Features with g_j(x) ≤ 0 should not be shown.

*Proof.* By (2), v_S(x) = v_∅(x) − Σ_{j∈S∩K} g_j(x), a modular function of S. By Lemma 1, accuracy at x is maximised by minimising v_S(x), i.e. by maximising the sum of gains over S ∩ K subject to |S| ≤ k. Choosing the largest positive terms achieves it. Showing a feature outside K leaves v unchanged and wastes a slot. ∎

Two properties of Theorem 1 matter for practice. First, the optimal set does not depend on μ or w*: the explainer needs a_j, b_j and α_j, not the truth. Second, it depends on the case through x_j²: a feature on which the user knows better than the model is worth showing only when the case's value of that feature is far from average, because only then does an error in its coefficient move the score much.

**Corollary 1 (when showing a feature hurts).** Showing feature j to a user who holds a view on it lowers expected accuracy, for every case with x_j ≠ 0, if and only if

  b_j² / a_j² > (2 − α_j) / α_j.

For a user who fully replaces (α = 1) the threshold is b_j > a_j. For α = 0.63, the average weight on one's own view in judge–advisor tasks (Bailey et al., 2023), the threshold is b_j/a_j > 1.47. As α → 0 the threshold diverges: a user who barely acts on their beliefs is barely harmed by poor ones, and barely helped by good ones.

**Corollary 2 (aleatoric errors cannot be explained away).** If a_j = 0 for all j ∈ K, so that the model's errors relative to the truth arise only from outcome noise ε or from features the user knows nothing about, then for every explanation g_j(x) = −α_j² b_j² x_j² ≤ 0. No explanation increases expected accuracy, and any explanation on which the user acts with α_j > 0 and b_j > 0 strictly reduces it.

Corollary 2 states in this model the pattern reported by Bansal et al. (2021) and the argument of Fok and Weld (2024). When an AI is wrong because the case is intrinsically uncertain, an explanation of its reasoning reveals nothing the user can correct; the reasons look sensible because they are the right reasons. The user's adjustments can then only add their own error. Explanations can help only when the model is wrong *about how a feature the user understands bears on the outcome*.

**Proposition 1 (top-|attribution| is a different criterion).** The conventional rule shows the k features with the largest |c_j| = |w_{A,j}| |x_j|. It selects the same set as Theorem 1 for every x if and only if, for some constant κ > 0, α_j[(2 − α_j)a_j² − α_j b_j²] = κ w_{A,j}² for all j ∈ K and all features outside K have no larger attribution than those inside it.

*Proof.* Both rules rank by a per-feature weight times x_j² (|c_j| ranks as c_j² = w_{A,j}² x_j²). Equal rankings for all x require the weights to be proportional. ∎

The condition ties the model's uncertainty and the user's knowledge to the size of the model's weights, which nothing in general enforces. Large weights are often well determined; a feature can have a large attribution precisely because the model is sure about it, in which case showing it offers the user nothing to correct. Top-|attribution| also spends slots on features the user cannot evaluate.

**Proposition 2 (a precision-weighting user is never harmed).** For fixed a_j, b_j, the per-feature error variance (1 − α)²a_j² + α²b_j² is minimised at α_j* = a_j²/(a_j² + b_j²), where the gain is

  g_j*(x) = x_j² a_j⁴ / (a_j² + b_j²) ≥ 0.

For such a user every shown feature (weakly) helps, and the optimal budget-k set is the top-k by a_j⁴ x_j² / (a_j² + b_j²).

*Proof.* Differentiate in α; substitute. ∎

Proposition 2 points to a second lever. Selecting the right features protects a user whose α is fixed. Alternatively, showing the user *how uncertain the model is about each shown contribution* gives them what they need to set α_j near α_j*. A user who sees that the model is confident about a contribution should defer on it; one who sees that it is uncertain should lean on their own knowledge if they have any.

**Corollary 3 (more is not better).** The total benefit available from explanations at case x is bounded by Σ_{j∈K} max(g_j(x), 0), reached at k = |{j ∈ K : g_j(x) > 0}|. Extra features add nothing if the explainer selects by gain, and reduce accuracy if they are chosen by another rule and land on features with negative gain. This is a mechanism, separate from cognitive overload, by which fuller explanations can make decisions worse (cf. Poursabzi-Sangdeh et al., 2021).

**Proposition 3 (correlated model errors).** Drop the assumption that the δ_j are independent and let Σ_δ be their covariance (η still independent of δ, with diagonal covariance). For a single shown feature j ∈ K the gain becomes

  g_j(x) = 2α x_j (Σ_δ x)_j − α² x_j² (Σ_δ,jj + b_j²),

and v_S(x) = zᵀ Σ_δ z + α² Σ_{j∈S∩K} b_j² x_j² with z_j = x_j (1 − α 1[j ∈ S∩K]). With diagonal Σ_δ this reduces to (3).

*Proof.* e = Σ_j δ_j z_j + α Σ_{S∩K} η_j x_j; take the variance. For S = {j}, expand zᵀΣ_δ z with z = x − α x_j e_j. ∎

The first term, 2α x_j (Σ_δ x)_j, is proportional to the covariance between the error in feature j's contribution and the error of the whole score. When features are correlated, as one-hot indicators of the same attribute or income and loan amount are, a fitted model's coefficient errors are correlated too, often negatively, so that errors in partner coefficients partly cancel. Correcting one of them then removes the error on that coefficient but also removes the cancellation. A user who is more accurate than the model about a feature *taken alone* can still make the decision worse by correcting it. The set function v_S is no longer modular, so Theorem 1's top-k rule is replaced by a greedy or exhaustive search; we use greedy selection in Section 6.3.

**Reliance.** Over-reliance (following the AI when it is wrong) and harmful overrides (abandoning it when it is right) are both produced by (1): an override happens when the adjustment term flips the sign of m_A. An explanation raises expected accuracy exactly when the AI errors it leads the user to correct outnumber the correct AI decisions it leads the user to overturn; by Lemma 1 and Theorem 1 this is the case when the total gain is positive. Because the no-explanation user in our model always follows the AI, any explanation lowers over-reliance; the question is at what price in harmful overrides, which is what accuracy summarises.

## 5 Experiment 1: Simulation of the Model

**Purpose and design.** Experiment 1 checks the theory where its assumptions hold and shows the size of the effects. Code: `code/synth.py`; outputs: `results/synth_regimes.csv`, `results/synth_phase.csv`, `results/synth_summary.json`. There are d = 12 independent standard-normal features, true weights w* ~ N(0, 1) (one draw, seed 11) and outcome noise σ_ε = 0.5. Each condition uses 400 blocks of 500 cases. Each block has a fresh draw of the model error δ and the user error η, so each cell averages over 400 model–user pairs and 200,000 cases. All selection rules in a cell see the same cases, models and users, so differences between rules are paired. We compare five rules with a budget of k features. *None:* no explanation, so the user follows the AI. *Top-|attribution|:* the k largest |c_j|. *Random:* k features at random. *Known-features top-|attribution|:* the k largest |c_j| among features the user has a view on, a "personalised" baseline. *Complementarity:* the top-k positive gains (3), computed from the true a_j, b_j and α. Shown features the user has no view on are accepted unchanged. Three user types are simulated: α = 0.63 (the advice weight from Bailey et al., 2023, used as an assumed feature-level value), α = 1 (full replacement) and the precision-weighting α_j* of Proposition 2.

Three regimes vary where the model is wrong and where the user knows something:

- **R1, aleatoric:** the model is nearly exact (a_j = 0.05 for all j); the user has views on 4 features with b = 0.5.
- **R2, complementary:** the model is uncertain on 4 features (a = 0.8, else 0.15), and the user knows those 4 well (b = 0.3). The user also holds poor views on 2 features the model knows well (b = 0.6).
- **R3, anti-complementary:** the same model, but the user's views (b = 0.4) are only on 4 features the model knows well.

These parameter values are chosen for illustration and are not estimated from data.

**Theory check.** For every cell we also computed the analytic accuracy A(μ, v_S(x)) of Lemma 1, averaged over the same cases. The largest absolute difference between simulated and analytic accuracy over all 189 cells is 0.0034 (`synth_summary.json`), consistent with Monte Carlo error given that errors are shared within blocks. In a separate one-feature experiment over a 10 × 10 grid of α ∈ {0.1, …, 1.0} and b/a ∈ {0.25, …, 4} (200,000 cases per cell), the sign of the simulated accuracy change from showing the feature agrees with Corollary 1 in all 91 cells whose b/a lies more than 10% from the predicted boundary √((2−α)/α) (Figure 2; `synth_phase.csv`).

**Results.** Table 1 gives accuracy at k = 3 (full grid in `synth_regimes.csv`; Figure 1).

*Table 1. Experiment 1: decision accuracy at k = 3. The no-explanation accuracy equals the AI's accuracy.*

| Regime | User | None | Top-\|attr.\| | Random | Known top-\|attr.\| | Complementarity |
|---|---|---|---|---|---|---|
| R1 aleatoric | α = 0.63 | 0.9490 | 0.9364 | 0.9422 | 0.9302 | 0.9490 |
| R1 aleatoric | α = 1 | 0.9490 | 0.9225 | 0.9347 | 0.9103 | 0.9490 |
| R1 aleatoric | α* (calibrated) | 0.9490 | 0.9490 | 0.9490 | 0.9490 | 0.9490 |
| R2 complementary | α = 0.63 | 0.8568 | 0.8866 | 0.8673 | 0.8951 | 0.9102 |
| R2 complementary | α = 1 | 0.8568 | 0.8858 | 0.8653 | 0.8904 | 0.9160 |
| R2 complementary | α* (calibrated) | 0.8568 | 0.8923 | 0.8699 | 0.9076 | 0.9178 |
| R3 anti-compl. | α = 0.63 | 0.8568 | 0.8552 | 0.8554 | 0.8525 | 0.8568 |
| R3 anti-compl. | α = 1 | 0.8568 | 0.8530 | 0.8529 | 0.8452 | 0.8568 |

Four observations follow, each predicted by Section 4.

1. *Aleatoric regime (Corollary 2).* Every rule other than complementarity lowers accuracy. For α = 0.63, top-|attribution| costs 1.26 points and the "personalised" known-features rule costs 1.88 points. Complementarity shows nothing, because no feature has positive gain, and so does no harm. Over-reliance does fall: with top-|attribution| the user follows the AI on 78.7% of the cases where it is wrong, against 100% without explanation. Harmful overrides rise from 0 to 2.47% of the cases where the AI is right, and since the AI is right far more often, accuracy falls. Read alone, an over-reliance metric would have counted this explanation as a success.
2. *Complementary regime (Theorem 1).* All explanation rules help, and the gain-based rule helps most. At α = 0.63 it gains 5.34 points against 2.98 for top-|attribution|. It also gives the lowest over-reliance (53.0% against 66.1%) and the fewest harmful overrides (1.62% against 2.19%). Accuracy under gain-based selection stops rising at k = 4 (0.9125 at both k = 4 and k = 6), the number of features with positive gain (Corollary 3).
3. *Anti-complementary regime.* The user's knowledge is real (b = 0.4 is a modest error) but sits where the model is already better, so acting on it can only hurt. Every rule but complementarity lowers accuracy, by up to 1.16 points for the known-features rule at α = 1.
4. *Calibrated users (Proposition 2).* With α_j*, no rule lowers accuracy by more than 0.0001 in any regime. Selection still matters for how much is gained: in R2 at k = 3, complementarity reaches 0.9178 against 0.8923 for top-|attribution|.

![Figure 1](results/fig1_synth_regimes.png)

*Figure 1. Experiment 1: decision accuracy against the number of features shown, α = 0.63. The dashed line is the AI alone (no explanation).*

![Figure 2](results/fig2_phase.png)

*Figure 2. Accuracy change from showing a single feature, over the user's weight α and the ratio of user to model error b/a. The line is the boundary predicted by Corollary 1.*

## 6 Experiment 2: Real Applicants, Real Labels, Simulated Lay Users

### 6.1 Design

Experiment 2 asks whether the conclusions survive when the explainer has to estimate model uncertainty, features are correlated, the model is misspecified and the labels are real. Code: `code/credit.py`; outputs: `results/credit_summary_table.csv`, `results/credit_summary.json`.

*Data.* The Statlog German Credit data (Hofmann, 1994): 1,000 loan applicants, 20 attributes, label "good" (70%) or "bad" credit risk. We one-hot encode the categorical attributes, dropping the first level, which gives d = 48 standardised features. 16 of them are designated *lay-knowable*: loan duration, amount, instalment rate, age, number of existing credits, and the indicators for checking-account status, savings and length of employment. These are things an applicant knows about and could plausibly hold views about. The designation is our assumption.

*Population, model and test split.* In each of 200 random splits, 500 applicants form a "population" sample on which an L2-regularised logistic regression gives w_pop. Users' beliefs are centred on w_pop, which stands in for the knowledge a person accumulates from experience. The AI is a logistic regression trained on n ∈ {100, 300} of the remaining applicants, a small-data deployment, and is evaluated on the rest (400 or 200 applicants). The explainer estimates â_j as the standard deviation of the AI's coefficient over 30 bootstrap resamples of the AI's own training set; it does not know w_pop or the true labels of test cases. Regularisation strength is C = 500/n (constant per-sample penalty); Section 6.4 reports C = 1.

*Users.* For each split we draw 20 users with beliefs u_j = w_pop,j + N(0, b²) on the lay-knowable features, where b = ρ · median_j(â_j) and ρ ∈ {0.5, 1, 2}. They have no views on the other 32 features. Users follow (1) with α ∈ {0.63, 1}. The complementarity rule uses â_j, the true b and α. A *misspecified* variant assumes ρ = 1 whatever the true value. Accuracy is measured against real labels and averaged over users. We report the paired mean change relative to no explanation, with 95% intervals over splits.

### 6.2 Results

The AI's test accuracy is 0.671 with n = 100 and 0.729 with n = 300, against a base rate of 0.70 for "good". Table 2 gives the change in accuracy at k = 3 and α = 0.63 (Figure 3).

*Table 2. Experiment 2 (German Credit): accuracy change versus no explanation at k = 3, α = 0.63; mean ± 95% interval over 200 splits, in accuracy units.*

| n_train | b / med(â) | Top-\|attr.\| | Random | Known top-\|attr.\| | Complementarity | Compl., misspecified b |
|---|---|---|---|---|---|---|
| 100 | 0.5 | −0.0085 ± 0.0027 | −0.0001 ± 0.0005 | −0.0074 ± 0.0029 | −0.0048 ± 0.0030 | −0.0043 ± 0.0028 |
| 100 | 1.0 | −0.0105 ± 0.0027 | −0.0005 ± 0.0005 | −0.0098 ± 0.0029 | −0.0074 ± 0.0029 | −0.0074 ± 0.0029 |
| 100 | 2.0 | −0.0166 ± 0.0028 | −0.0014 ± 0.0006 | −0.0183 ± 0.0030 | −0.0009 ± 0.0010 | −0.0172 ± 0.0032 |
| 300 | 0.5 | −0.0031 ± 0.0020 | +0.0001 ± 0.0006 | −0.0025 ± 0.0024 | +0.0009 ± 0.0026 | +0.0005 ± 0.0025 |
| 300 | 1.0 | −0.0065 ± 0.0019 | −0.0004 ± 0.0006 | −0.0074 ± 0.0024 | −0.0054 ± 0.0025 | −0.0054 ± 0.0025 |
| 300 | 2.0 | −0.0171 ± 0.0023 | −0.0027 ± 0.0008 | −0.0225 ± 0.0027 | −0.0021 ± 0.0011 | −0.0235 ± 0.0028 |

![Figure 3](results/fig3_credit.png)

*Figure 3. Experiment 2: accuracy change against no explanation, k = 3, α = 0.63, with 95% intervals over 200 splits.*

The real-data results are less favourable to explanation than the simulation, and less favourable to our rule.

1. *The standard explanation lowered accuracy in every cell.* Top-|attribution| reduced accuracy in all 12 combinations of n, ρ and α (`credit_summary_table.csv`). At α = 0.63 the loss ranges from 0.31 to 1.71 points; at α = 1 it ranges from 1.11 to 3.90. With ρ = 2, n = 300 and α = 0.63 it lowered accuracy in 87% of splits. Showing the largest attributions among features the user knows about ("personalisation") was no better, and was worse when users were poorly informed: −2.25 points at ρ = 2, n = 300, α = 0.63, and −5.14 points at α = 1.
2. *Gain-based selection was safer but rarely helpful.* In a paired comparison on the same splits and users it beat top-|attribution| in 11 of 12 (n, ρ, α) cells, with 95% intervals excluding zero; in the twelfth (n = 300, ρ = 1, α = 0.63) the difference was +0.11 ± 0.17 points (`credit_paired_compl_vs_top.csv`). Most of that advantage came from abstention. When users were poorly informed (ρ = 2), it showed almost nothing and lost 0.09–0.21 points at α = 0.63, against 1.66–1.71 points for top-|attribution|. With a misspecified b it lost this protection (−1.72 and −2.35 points), because it then believed users knew more than they did. It produced a positive point estimate only for the best-informed users with the larger training set (+0.09 ± 0.26 points), and that estimate is not distinguishable from zero.
3. *It was also harmful when users were well informed and data were scarce* (n = 100, ρ = 0.5: −0.48 ± 0.30 points), where Theorem 1 predicts a gain. Section 6.3 examines why.
4. *Random selection was nearly harmless* at k = 3 (at most −0.66 points, at α = 1), because with 16 of 48 features lay-knowable a random set of three often contains none.

### 6.3 Experiment 3 (diagnostic): correlated coefficient errors

Two features of the real setting break the assumptions of Theorem 1: (a) the AI's coefficient errors are correlated, because the features are; (b) the model is misspecified for the real labels, so w_pop, around which the beliefs are centred, is not the truth. To separate these causes (`code/diag_credit.py`; `results/diag_credit_summary.csv`; 200 splits, ρ = 0.5, α = 0.63, k = 3) we crossed two label conditions with two selection rules. The labels were either real or synthetic, drawn from the population logistic model itself, so that the users' beliefs are unbiased with exactly the specified error. The rules were the diagonal gain rule (3) and a *covariance-aware* greedy rule that minimises v_S(x) of Proposition 3 using the full bootstrap covariance of the AI's coefficients.

*Table 3. Experiment 3: accuracy change versus no explanation (ρ = 0.5, α = 0.63, k = 3; mean ± 95% interval, 200 splits).*

| n_train | Labels | Diagonal gain rule | Covariance-aware rule |
|---|---|---|---|
| 100 | real | −0.0048 ± 0.0030 | +0.0007 ± 0.0024 |
| 100 | synthetic (model-generated) | −0.0048 ± 0.0030 | +0.0025 ± 0.0024 |
| 300 | real | +0.0009 ± 0.0026 | +0.0018 ± 0.0023 |
| 300 | synthetic (model-generated) | −0.0002 ± 0.0020 | +0.0019 ± 0.0019 |

With n = 100 the diagonal rule is equally harmful with synthetic labels, where the model is correctly specified and the users' beliefs are exactly as assumed. Label misspecification therefore does not explain the failure. Taking the coefficient covariance into account removes the loss in every condition: the covariance-aware rule has a non-negative point estimate in all four, and with synthetic labels and n = 100 it improves on the diagonal rule by 0.73 points. The mean absolute bootstrap correlation between a lay-knowable coefficient and the other coefficients is 0.175–0.177 across the four conditions. The attainable gains, though, are small: at most a quarter of a point, with intervals that include zero in three of the four conditions.

### 6.4 Robustness to regularisation

With C = 1 for every fit (`results/credit_summary_table_fixed.csv`, 100 splits), the small-sample AI is shrunk more strongly than the population model. Users' beliefs then also correct a systematic shrinkage bias, and the gain-based rule helps when users are well informed and data are scarce: +0.66 ± 0.36 points at n = 100, ρ = 0.5, α = 0.63, against −0.09 ± 0.32 for top-|attribution|. The ordering of the rules is the same as in the main setting: gain-based selection is at least as good as top-|attribution| in all six (n, ρ) cells at α = 0.63, and top-|attribution| has a negative point estimate in all six. Whether the best explanation helps at all depends on such details of how the model was fitted. Whether the standard explanation hurts does not.

## 7 Predictions and a Protocol for Testing Them with People

The model makes predictions about people that our simulations cannot test. We state them so that they can be falsified, together with a design that would test them. We have not run this study.

**P1 (selection).** Holding the number of features shown fixed, showing the features with the largest complementarity gain (3) yields higher decision accuracy than showing the features with the largest attributions, and the difference is larger when the model is trained on less data.

**P2 (harm threshold).** For a feature on which participants hold beliefs of measured accuracy, showing it lowers accuracy when the ratio of participant error to model error exceeds √((2−α)/α), with α the participant's measured adjustment weight on that feature. In particular, in a condition where the model's errors are pure outcome noise (the AI is the true model plus label noise), every feature-attribution condition will be no more accurate than the no-explanation condition (Corollary 2).

**P3 (uncertainty display).** Adding per-feature model uncertainty to an attribution display moves participants' per-feature adjustment weights toward α_j* = a_j²/(a_j²+b_j²) and removes the accuracy loss on features with high b_j/a_j (Proposition 2).

**P4 (more is not better).** Increasing the number of displayed features beyond the number with positive gain does not raise accuracy under gain-based selection and lowers it under top-attribution selection (Corollary 3).

**Protocol.** *Task:* a loan-screening task built on an applicant-level dataset such as German Credit, with participants recruited as lay decision makers and paid a bonus for correct final decisions. *Ground truth for the model:* to make a_j known and controllable, the AI is a logistic model whose coefficients are those of a reference model plus experimenter-controlled perturbations on chosen features (as in the controlled-model designs of Poursabzi-Sangdeh et al., 2021). *Measuring b_j and α_j:* before the main task, a short elicitation asks participants for the direction and rough size of each lay-knowable feature's effect, from which b_j is estimated against the reference model; α_j is estimated per feature from trials in which a single contribution is shown and the participant reports an adjusted score, using the judge–advisor weight-of-advice formula. *Design:* between subjects, explanation rule {none, top-|attribution|, complementarity} × uncertainty display {absent, present}, with k fixed at 3; within subjects, model-error regime {aleatoric only, perturbed on lay-knowable features, perturbed on features participants do not know}. *Outcomes:* final-decision accuracy (primary), over-reliance and harmful-override rates (Schemmer et al., 2023), and estimated α_j. *Pre-specified tests:* P1 as the rule contrast in the perturbed-lay regime; P2 as the interaction between regime and any-explanation versus none, and as a per-feature regression of the accuracy change on log(b_j/a_j) with the predicted zero crossing; P3 as the effect of the uncertainty display on |α_j − α_j*|; P4 as a follow-up varying k ∈ {1, 3, 6}.

## 8 Discussion

**What the model says about explaining decisions to ordinary users.** An explanation addressed to a lay user is useful only through what the user can do with it. In our model the user can do one thing: bring their own knowledge to bear on the reasons they are shown. This gives a short list of design consequences, each tied to a result above.

1. *Show reasons the user is in a position to judge.* A shown feature the user has no view on cannot change their decision under (1). In richer models it can still change their trust, which is how explanations come to raise acceptance without raising accuracy (Bansal et al., 2021).
2. *Among those, show the ones where the model is least sure.* The gain (3) grows with the model's uncertainty a_j and shrinks with the user's error b_j. The largest attributions are often the features the model is most sure about (Proposition 1).
3. *Say how sure the model is about each reason.* A user who weights by precision is never harmed (Proposition 2). For a user who over-weights their own belief, harm becomes likely once their error on the feature exceeds roughly 1.5 times the model's (Corollary 1, α = 0.63).
4. *Show fewer reasons when there is nothing for the user to correct.* When the model's mistakes come from irreducible uncertainty about the case, explanations cannot help, and acting on them hurts (Corollary 2). An honest statement of uncertainty ("this case is close to the boundary") is then better than a list of reasons.
5. *Account for correlated reasons.* When features are correlated, as income and loan amount are, a user who corrects one of them may undo a compensation the model made between them (Proposition 3, Section 6.3). Correlated features should be explained, and corrected, together.

**Relation to the verifiability thesis.** Fok and Weld (2024) argue that explanations help only when they let the user verify the AI's answer. Our model makes "verify" quantitative at the level of a single feature: verification is possible to the extent that b_j²/a_j² < (2−α)/α, and its value in a given case scales with x_j². It also shows two things the qualitative thesis does not. First, verification can be partial and still worth having: a user who cannot check the whole decision can still correct one contribution. Second, the same user is a good verifier of some features and a harmful one of others, and the explainer controls which features are put in front of them.

**Relation to information complementarity.** Guo et al. (2026a) highlight features that carry information the human does not already use. Our complementarity is about who knows better how a commonly observed feature bears on the outcome. Both kinds exist in real settings (Hemmer et al., 2025), and the two approaches could be combined. A feature is worth showing if it carries information the user lacks, so the model's contribution adds to what they know, or if it is one where the user knows better than the model, so they can correct the model. The quantity to be maximised is the same: the reduction in final-decision error.

**What the real-data results mean.** The German Credit experiment is semi-synthetic, and its most robust finding is negative. Under our user model, the conventional explanation lowered decision accuracy in every condition we ran, and a personalised variant that restricted attention to features the user knows was no better. The gain-based rule reduced this harm, mainly by declining to show anything when users were not well informed. It achieved a reliable gain only under a fitting procedure (Section 6.4) that leaves a systematic bias for users to correct. This fits the human-subjects literature, in which explanations seldom produce complementary performance (Bansal et al., 2021; Fok and Weld, 2024). It also locates the reason in quantities that can be measured: in this dataset, applicants' plausible knowledge does not overlap enough with where a small-sample model is wrong.

## 9 Limitations

- **No human participants.** All user behaviour is simulated. The substitution rule (1) is a modelling assumption motivated by judge–advisor findings, which concern numerical estimates rather than feature contributions. The value α = 0.63 comes from those tasks (Bailey et al., 2023), and we have not shown that it carries over to explanations. Section 7 sets out how to test this.
- **The no-explanation user simply follows the AI.** Real users without explanations still use their own judgement of the whole case, and explanations can also change trust in the model as a whole. These channels are absent here, so the model attributes to explanations only their feature-correction effect.
- **Linear, additive explanations.** We treat contributions as exact. For non-linear models, SHAP or LIME values approximate the model locally, and approximation error would add to a_j in ways we do not model.
- **The explainer needs b_j and α.** Gain-based selection requires population-level estimates of how accurate users' beliefs are and how strongly they act on them. With a misspecified b, the rule lost its protective effect in Experiment 2 (Table 2, last column). How to obtain these estimates cheaply is open; the elicitation in Section 7 is one option.
- **Semi-synthetic ground truth.** In Experiment 2, users' beliefs are noisy copies of a model fitted on 500 other applicants, not of the true data-generating process, and the set of lay-knowable features is our choice. Results depend on these choices and on the regularisation (Section 6.4). The dataset is small (1,000 applicants), so the effects are a fraction of a point to a few points, with intervals of about ±0.3 points.
- **Correlated errors.** Theorem 1 assumes independent coefficient errors. The covariance-aware extension (Proposition 3) removes the harm we observed, but its gains on this dataset are small and mostly not distinguishable from zero.
- **Accuracy only.** We do not model the costs of the two error types (German Credit has an asymmetric cost matrix), the user's time, or non-epistemic purposes of explanation such as contestability, recourse and dignity, which may justify explaining even when it does not improve decisions.

## 10 Conclusion

We modelled a lay user who reads a feature-attribution explanation and partially replaces the model's contribution with their own belief wherever they have one. In this model, the effect of any explanation on decision accuracy is available in closed form. Showing a feature helps exactly when the user's error on it is small enough relative to the model's, with a threshold set by how strongly the user acts on their beliefs. Explanations cannot help when the model's errors are aleatoric. The best set of features to show depends on model uncertainty, user knowledge and the case, and is not the set of largest attributions. On real credit data with simulated users, the conventional explanation lowered accuracy in every condition, and selecting by gain mainly limited the damage. Our answer to the question of how to explain AI decisions to ordinary users follows from this. Explain on the user's ground: show the reasons they can judge, where the model is least sure, together with how sure it is. Do not expect explanations to improve decisions when the model's errors lie outside what the user knows. Whether people behave as the model assumes is an empirical question, and Section 7 sets out the predictions and a protocol for testing it.

## References

Bailey, P. E., Leon, T., Ebner, N. C., Moustafa, A. A., and Weidemann, G. (2023). A meta-analysis of the weight of advice in decision-making. *Current Psychology*, 42(28), 24516–24541. https://doi.org/10.1007/s12144-022-03573-2

Bansal, G., Wu, T., Zhou, J., Fok, R., Nushi, B., Kamar, E., Ribeiro, M. T., and Weld, D. S. (2021). Does the whole exceed its parts? The effect of AI explanations on complementary team performance. In *Proceedings of CHI 2021*. https://doi.org/10.1145/3411764.3445717

Bonaccio, S., and Dalal, R. S. (2006). Advice taking and decision-making: An integrative literature review, and implications for the organizational sciences. *Organizational Behavior and Human Decision Processes*, 101(2), 127–151.

Buçinca, Z., Malaya, M. B., and Gajos, K. Z. (2021). To trust or to think: Cognitive forcing functions can reduce overreliance on AI in AI-assisted decision-making. *Proceedings of the ACM on Human-Computer Interaction*, 5(CSCW1), Article 188. arXiv:2102.09692.

Chen, V., Liao, Q. V., Wortman Vaughan, J., and Bansal, G. (2023). Understanding the role of human intuition on reliance in human-AI decision-making with explanations. *Proceedings of the ACM on Human-Computer Interaction*, 7(CSCW2), Article 370. https://doi.org/10.1145/3610219

Doshi-Velez, F., and Kim, B. (2017). Towards a rigorous science of interpretable machine learning. arXiv:1702.08608.

Ehsan, U., Passi, S., Liao, Q. V., Chan, L., Lee, I.-H., Muller, M., and Riedl, M. O. (2024). The who in XAI: How AI background shapes perceptions of AI explanations. In *Proceedings of CHI 2024*. https://doi.org/10.1145/3613904.3642474

European Union (2024). Regulation (EU) 2024/1689 laying down harmonised rules on artificial intelligence (Artificial Intelligence Act), Article 86: Right to explanation of individual decision-making. https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-86

Fok, R., and Weld, D. S. (2024). In search of verifiability: Explanations rarely enable complementary performance in AI-advised decision making. arXiv:2305.07722 (v4, February 2024).

Fukuchi, Y., and Yamada, S. (2024). Dynamic explanation selection towards successful user-decision support with explainable AI (later titled "User decision guidance with selective explanation presentation from explainable-AI"). In *Proceedings of IEEE RO-MAN 2024*. arXiv:2402.18016.

Guo, Z., Wu, Y., Hartline, J., and Hullman, J. (2026a). The value of information in human-AI decision-making. In *Proceedings of ICLR 2026*. arXiv:2502.06152.

Guo, Z., Ustun, B., and Hullman, J. (2026b). Explanations are a means to an end: Decision theoretic explanation evaluation. In *Proceedings of ICML 2026*, PMLR 306. arXiv:2506.22740.

Hase, P., and Bansal, M. (2020). Evaluating explainable AI: Which algorithmic explanations help users predict model behavior? In *Proceedings of ACL 2020*, 5540–5552. https://doi.org/10.18653/v1/2020.acl-main.491

Hemmer, P., Schemmer, M., Kühl, N., Vössing, M., and Satzger, G. (2025). Complementarity in human-AI collaboration: Concept, sources, and evidence. *European Journal of Information Systems*, 34(6), 979–1002. https://doi.org/10.1080/0960085X.2025.2475962

Hofmann, H. (1994). Statlog (German Credit Data) [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5NC77

Kulesza, T., Stumpf, S., Burnett, M., Yang, S., Kwan, I., and Wong, W.-K. (2013). Too much, too little, or just right? Ways explanations impact end users' mental models. In *Proceedings of IEEE VL/HCC 2013*, 3–10. https://doi.org/10.1109/VLHCC.2013.6645235

Lai, V., Zhang, Y., Chen, C., Liao, Q. V., and Tan, C. (2023). Selective explanations: Leveraging human input to align explainable AI. *Proceedings of the ACM on Human-Computer Interaction*, 7(CSCW2), Article 357. arXiv:2301.09656.

Liao, Q. V., Gruen, D., and Miller, S. (2020). Questioning the AI: Informing design practices for explainable AI user experiences. In *Proceedings of CHI 2020*. https://doi.org/10.1145/3313831.3376590

Lundberg, S. M., and Lee, S.-I. (2017). A unified approach to interpreting model predictions. In *Advances in Neural Information Processing Systems 30 (NIPS 2017)*. arXiv:1705.07874.

Miller, T. (2019). Explanation in artificial intelligence: Insights from the social sciences. *Artificial Intelligence*, 267, 1–38. arXiv:1706.07269.

Poursabzi-Sangdeh, F., Goldstein, D. G., Hofman, J. M., Wortman Vaughan, J., and Wallach, H. (2021). Manipulating and measuring model interpretability. In *Proceedings of CHI 2021*. https://doi.org/10.1145/3411764.3445315

Ribeiro, M. T., Singh, S., and Guestrin, C. (2016). "Why should I trust you?": Explaining the predictions of any classifier. In *Proceedings of KDD 2016*. https://doi.org/10.1145/2939672.2939778

Schemmer, M., Kühl, N., Benz, C., Bartos, A., and Satzger, G. (2023). Appropriate reliance on AI advice: Conceptualization and the effect of explanations. In *Proceedings of IUI 2023*, 410–422. https://doi.org/10.1145/3581641.3584066

Steyvers, M., Tejeda, H., Kerrigan, G., and Smyth, P. (2022). Bayesian modeling of human–AI complementarity. *Proceedings of the National Academy of Sciences*, e2111547119. https://doi.org/10.1073/pnas.2111547119

Vasconcelos, H., Jörke, M., Grunde-McLaughlin, M., Gerstenberg, T., Bernstein, M. S., and Krishna, R. (2023). Explanations can reduce overreliance on AI systems during decision-making. *Proceedings of the ACM on Human-Computer Interaction*, 7(CSCW1), Article 129. https://doi.org/10.1145/3579605

Wachter, S., Mittelstadt, B., and Russell, C. (2018). Counterfactual explanations without opening the black box: Automated decisions and the GDPR. *Harvard Journal of Law & Technology*, 31(2). arXiv:1711.00399.

Yaniv, I., and Kleinberger, E. (2000). Advice taking in decision making: Egocentric discounting and reputation formation. *Organizational Behavior and Human Decision Processes*, 83(2), 260–281.

Zhang, Y., Liao, Q. V., and Bellamy, R. K. E. (2020). Effect of confidence and explanation on accuracy and trust calibration in AI-assisted decision making. In *Proceedings of FAT* 2020*. https://doi.org/10.1145/3351095.3372852
