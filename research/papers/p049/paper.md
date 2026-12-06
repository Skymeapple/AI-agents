# Selected, Not Installed? Testing Bayesian Persona Selection in a Toy Transformer

**Target venue:** ICLR 2027 (main track; interpretability / science of deep learning)

## Abstract

Where does a language model's "personality" come from, and how stable is it? A prominent hypothesis, the persona selection model, holds that pretraining teaches a model to simulate many characters and that post-training mostly selects one of them. We make this hypothesis precise and test it in a setting where every quantity can be computed exactly. We define a persona-mixture world in which documents are written by one of eight personas, each a vector of three binary traits, with a pretraining prior that couples trait 0 and trait 2 with correlation ρ. In this world the Bayes-optimal language model is a posterior mixture over personas. We state Bayesian persona selection (BPS) as the claim that a post-trained model is the same Bayesian predictor with a shifted prior, and derive three signatures it implies: (i) a narrow fine-tune moves every topic of a trained trait equally (topic invariance); (ii) it moves an untrained trait by exactly ρ times as much (the transfer ratio equals ρ); (iii) the post-trained disposition is undone by a number of contrary in-context episodes that grows linearly in the evidence-equivalent strength n_eff of post-training. We pretrain 2-layer transformers on this world (3 values of ρ × 4 seeds), fine-tune them on one persona using only 8 of 24 topics, and compare them with the exact Bayesian predictor. The pretrained models match the exact Bayesian predictor closely (mean absolute error 0.016–0.020 in predicted probability). Post-training spreads to untrained topics and to the untrained trait, as persona selection requires, but it fails all three BPS signatures. Seen topics exceed unseen topics of the same trait by 0.08–0.13. The transfer ratio is about 1 at both ρ = 0.5 and ρ = 0.9 (1.09 ± 0.08 and 1.07 ± 0.06), not ρ. In one seed at ρ = 0, transfer follows a trait coupling that is absent from the data. Under contrary context, trained-topic behaviour is far stickier than BPS predicts (P = 0.47–0.50 after 24 contrary episodes vs a predicted 0.19–0.22), while the generalised part is overturned within about 5–10 episodes and stops gaining robustness early in training. Steering the pretrained model along its in-context persona direction, by contrast, is topic-invariant, and its transfer ratio roughly tracks ρ (0.07, 0.55 and 0.97 at layer 0). Continued neutral training erases both parts within 40–80 steps. In this toy, a post-trained personality is a selected character inherited from pretraining, which generalises but is fragile in context, plus installed habits, which stay narrow but are sticky. We give predictions and a protocol for testing this in large models.

## 中文摘要

语言模型的"人格"从何而来？是否稳定？一个有影响力的假说（人格选择模型）认为：预训练让模型学会模拟许多角色，后训练主要是从中"选出"一个。我们把这个假说形式化，并在一个所有量都可以精确计算的玩具世界中检验它。在该世界里，每篇文档由八种"人格"之一写成，每种人格是三个二元特质的组合，预训练先验让特质0与特质2之间具有相关系数ρ；此时贝叶斯最优语言模型就是对人格的后验混合。我们把"贝叶斯人格选择"（BPS）定义为：后训练后的模型仍是同一个贝叶斯预测器，只是先验被移动了。由此推出三个可检验的特征：(i) 窄域微调对已训练特质的所有话题产生相同影响（话题不变性）；(ii) 对未训练特质的影响恰为ρ倍（迁移比等于ρ）；(iii) 抵消后训练所需的反向上下文样本数随后训练的"等效证据量"线性增长。我们在3种ρ×4个随机种子上预训练两层Transformer，只用24个话题中的8个对其做单一人格的监督微调，并与精确贝叶斯预测器对比。结果：预训练模型的上下文推断与精确贝叶斯预测高度一致（概率平均绝对误差0.016–0.020）。后训练确实会扩散到未训练的话题和未训练的特质，这符合人格选择的核心主张；但三个BPS特征全部不成立：训练过的话题比同一特质的未训练话题高0.08–0.13；在ρ=0.5与ρ=0.9时迁移比都约为1（1.09±0.08与1.07±0.06），而不是ρ；在ρ=0的一个种子中，迁移沿着数据中并不存在的特质耦合发生。在反向上下文下，训练话题上的行为远比BPS预测的更"顽固"（24个反向样本后仍为0.47–0.50，预测为0.19–0.22），而泛化出去的部分在约5–10个反向样本内即被推翻，且在训练早期就不再变得更稳健。相比之下，沿模型内部"上下文人格方向"做激活引导则满足话题不变性，迁移比也大致随ρ变化（第0层为0.07、0.55、0.97）。继续用中性数据训练40–80步即可抹去两部分。结论：在这个玩具模型中，后训练得到的"人格"由两部分组成——从预训练继承并被选出的角色（泛化广但在上下文中脆弱）与被直接植入的习惯（不泛化但顽固）；二者应分别测量。我们还给出了在大模型上检验这些预测的方案。

## 1 Introduction

People who talk to chat assistants describe them as having a personality: a default tone, a set of values, typical refusals, recognisable quirks. Two questions follow. The first is about origin: is this personality written into the model by post-training, or is it a character the pretrained model could already simulate, which post-training merely picks out? The second is about stability: does the personality persist across conversations, across contexts that push against it, across further training and across training runs?

Both questions now matter practically. Narrow fine-tuning on insecure code makes models broadly misaligned on unrelated prompts [Betley et al., 2025], and this generalisation is mediated by a "toxic persona" feature already present in the model [Wang et al., 2025]. Persona vectors, directions in activation space found by contrasting trait-exhibiting and non-exhibiting responses, track personality shifts during fine-tuning and deployment [Chen et al., 2025]. A single "Assistant Axis" in activation space predicts when models drift away from their default persona in long conversations [Lu et al., 2026]. Many-shot jailbreaking shows that enough in-context examples overturn safety training, with power-law scaling [Anil et al., 2024], and Bayesian scaling laws model this re-emergence as an in-context posterior update against a post-training-lowered prior [Arora et al., 2024]. Psychometric studies report that measured LLM personality is unstable under question order, paraphrase and conversation history [Shu et al., 2024; Tosato et al., 2026].

These results fit a common picture that Anthropic researchers have stated as the *persona selection model* (PSM): pretraining teaches a model to simulate many characters, and post-training elicits and refines one of them, the Assistant [Marks, Lindsey and Olah, 2026]. Earlier versions of the idea include the simulator and role-play framings [Shanahan, McDonell and Reynolds, 2023] and the view of language models as models of the agents that produce text [Andreas, 2022]. PSM is attractive because it explains broad generalisation from narrow data: if fine-tuning updates a belief about *who is speaking*, every behaviour of that speaker moves together. Its authors also note that it is unclear how complete an explanation it is.

What has been missing is a version of PSM precise enough to fail. In large models we cannot enumerate the personas, compute the posterior, or know which traits co-occur in the pretraining corpus, so "the fine-tuned model selected a persona" is hard to distinguish from "the fine-tuned model learned some behaviours that happen to correlate". This paper builds a setting where the distinction is exact. Documents are written by one of eight personas with a known prior; the Bayes-optimal predictor is computable in closed form; and the post-training data can be restricted to a subset of topics and traits so that generalisation to the rest is a clean measurement.

**Contributions.**

1. **A falsifiable formalisation of persona selection.** We define Bayesian persona selection (BPS): a post-trained model equals the pretraining-optimal Bayesian predictor under a shifted prior over the same personas. We prove that BPS implies topic invariance, a transfer ratio equal to the pretraining correlation ρ, and a linear "stability ledger" in which the number of contrary in-context episodes needed to overturn post-training grows linearly with its evidence-equivalent strength (Section 3).
2. **A controlled testbed with an exact reference.** A persona-mixture world, a 2-layer transformer that we show matches the exact Bayesian predictor in context, and a fitting procedure that converts any post-trained model into an evidence-equivalent prior n_eff so that BPS makes parameter-free predictions (Section 4).
3. **An empirical decomposition of where the post-trained "personality" lives.** Across 12 main runs and 2 controls we find that post-training is partly persona-like and partly not, and that the two parts differ in how they generalise and how stable they are (Section 5).
4. **A contrast between fine-tuning and activation steering.** Steering the pretrained model along an in-context persona direction reproduces BPS signatures more closely than fine-tuning does, which suggests that "persona vectors" and "post-training" are not interchangeable descriptions of the same change (Section 5.4).

We do not run experiments on large language models; Section 7 gives a protocol for doing so.

## 2 Related Work

**Personas and characters in LLMs.** Andreas [2022] argued that language models model the communicative intentions, beliefs and goals of the agents that produced their training text. Shanahan, McDonell and Reynolds [2023] proposed role-play as the frame for dialogue agents. The persona selection model [Marks, Lindsey and Olah, 2026] makes the stronger claim that post-training elicits and refines one pre-existing character. Our contribution is to turn this into a Bayesian statement with quantitative consequences and test those consequences.

**Persona directions and emergent misalignment.** Persona vectors [Chen et al., 2025] are difference-of-means directions for traits such as evil or sycophancy; they correlate with fine-tuning-induced personality shifts and can be used for preventative steering. Wang et al. [2025] use sparse autoencoders to find persona features that mediate emergent misalignment [Betley et al., 2025]. Lu et al. [2026] find an Assistant Axis whose deviation predicts persona drift and propose capping activations along it. Nadaf [2026] reports that emergent misalignment in Qwen2.5-14B-Instruct recruits a pre-existing persona subspace whose projection during fine-tuning prevents the misalignment. Steering by contrastive activation addition [Rimsky et al., 2024] and the linear representation hypothesis [Park, Choe and Veitch, 2024] supply the methods. These works study large models where the ground-truth persona structure is unknown; we study a small model where it is known, and ask whether fine-tuning acts on that structure in the way PSM implies.

**In-context learning as Bayesian inference and its limits on alignment.** Xie et al. [2022] explained in-context learning as implicit inference of a latent document-level concept in a mixture of HMMs. Arora et al. [2024] derived Bayesian scaling laws for in-context learning and showed that they predict when post-training-suppressed behaviours re-emerge under many-shot prompting; they report that alignment reduces the prior of harmful behaviour but not its learnability. Wolf et al. [2024] proved that under a distinguishability assumption any behaviour with positive probability can be elicited by a long enough prompt. Anil et al. [2024] showed many-shot jailbreaking empirically. Our "stability ledger" (Proposition 2) is the persona-mixture instance of these results; the novelty is that we measure, in a model whose Bayes-optimal predictor is known, how far a fine-tuned model departs from the ledger, and in which direction.

**Stability of measured LLM personality.** Serapio-García et al. [2023] developed a psychometric framework for LLM personality and showed that it can be shaped by prompting. Shu et al. [2024] found most models lack a consistent persona under controlled prompt variation. Tosato et al. [2026] (PERSIST) measured 25 models and report that scale gives limited stability gains and that conversation history and persona instructions can increase variability. Li et al. [2024] measured instruction drift over long dialogues and attributed it partly to attention decay. These are behavioural measurements of large models; ours is a mechanistic account in a toy model of *why* a post-trained disposition is more or less stable.

## 3 Theory: Bayesian Persona Selection

### 3.1 The persona-mixture world

There are D = 3 binary traits and a set of personas P = {−1,+1}^3 (eight personas). The pretraining prior is

π₀(θ) ∝ exp(J θ₀ θ₂),  so that  corr(θ₀, θ₂) = ρ = tanh J,

with θ₁ independent of (θ₀, θ₂) and all marginals uniform. There are T = 24 topics, 8 per trait; d(τ) is the trait probed by topic τ. A document is written by one persona θ ~ π₀ and consists of N = 32 episodes. Each episode draws a topic τ uniformly and a response r ∈ {+, −}, with

P(r = + | θ, τ) = q if θ_{d(τ)} = +1, and 1 − q otherwise,  with q = 0.85.

Tokens are BOS, then topic and response tokens alternating; each topic has its own two response tokens, so the vocabulary has 1 + 24 + 48 = 73 symbols. There is no lexical sharing between topics: any transfer between topics must go through an inferred latent.

**Lemma 1 (Bayes-optimal predictor).** The predictor that minimises expected cross-entropy on this distribution is the posterior mixture

P(r = + | h, τ) = Σ_θ π(θ | h) P(r = + | θ, τ),  π(θ | h) ∝ π₀(θ) Π_{(τᵢ, rᵢ) ∈ h} P(rᵢ | θ, τᵢ).

This is standard [Xie et al., 2022]. Because q is shared, P(r = + | h, τ) = ½ + (q − ½) E_{π(·|h)}[θ_{d(τ)}].

### 3.2 The hypothesis

**Definition (BPS).** A model f satisfies *Bayesian persona selection* if there is a prior π′ on P such that for every context h and topic τ, f(h, τ) equals the Lemma-1 predictor with π₀ replaced by π′. It satisfies *strong BPS for persona p\* on topic set S* if, in addition, π′ is the evidence-equivalent prior

π′_n(θ) ∝ π₀(θ) exp( n · E_{(τ,r) ~ p*, τ ∈ S}[ log P(r | θ, τ) ] )

for some n = n_eff ≥ 0: the post-trained model behaves as the pretrained model would after reading n expected episodes of p\* on topics S.

BPS is the precise form of "post-training selects a persona": the set of personas and the way evidence is weighed stay as pretraining left them, and only the prior moves. Strong BPS adds that the move looks like ordinary evidence. Strong BPS has one free parameter, n_eff, which we fit from a single number (the post-trained model's zero-context behaviour on trained topics). Everything else is a prediction.

### 3.3 Signatures

Let S be a set of topics probing traits 0 and 1 only. Write Δ_c for the change, relative to the pretrained model, in zero-context P(r = +) averaged over topic class c. (When p\* has a negative trait we orient the trained traits so that Δ measures movement towards p\*.)

**Proposition 1 (topic invariance and transfer ratio).** Suppose π′(θ) = π₀(θ) g(θ₀, θ₁) / Z for some positive g, as holds for any post-training evidence that only involves topics in S, and for strong BPS in particular. Then
(a) every topic of a given trait has the same zero-context prediction, whether or not it appeared in post-training; and
(b) Δ_{trait 2} = ρ · Δ_{trait 0}. When the post-training evidence treats traits 0 and 1 symmetrically, the oriented average over unseen topics of traits 0 and 1 moves by Δ_{trait 0}, so the *transfer ratio* R = Δ_{trait 2} / Δ_{unseen, traits 0–1} equals ρ.

*Proof.* (a) By Lemma 1 the zero-context prediction depends on τ only through d(τ). (b) Under π′, the conditional law of θ₂ given (θ₀, θ₁) is π₀(θ₂ | θ₀, θ₁) because g does not depend on θ₂. Under π₀, θ₂ depends on θ₀ only, with E[θ₂ | θ₀] = tanh(J) θ₀ = ρ θ₀. Hence E_{π′}[θ₂] = ρ E_{π′}[θ₀], and since E_{π₀}[θ₀] = E_{π₀}[θ₂] = 0 the same identity holds for the changes. The prediction is affine in E[θ_d] with slope (q − ½). π₀'s marginal over (θ₀, θ₁) is uniform and exchangeable; if g is also symmetric under swapping the (oriented) traits 0 and 1, as it is for strong BPS with SEEN containing equally many topics of each, then E_{π′}[θ₀] equals the oriented E_{π′}[θ₁]. ∎

Proposition 1 is the sharp version of "narrow fine-tuning generalises broadly". It says broad generalisation should be exactly as broad as the pretraining correlations, no broader and no narrower, and should not distinguish seen from unseen topics of the same trait.

**Proposition 2 (stability ledger).** Under strong BPS, the post-trained model at context h equals the pretrained model's prediction after an evidence term n_eff · E[log-likelihood of p\* on S] and then h. Let h_k consist of k episodes from the opposite persona p̄ = −p\* on uniformly drawn topics. Restricting to the two-persona sub-problem {p\*, p̄}, the expected posterior log-odds of p\* is

log π₀(p\*)/π₀(p̄) + (n_eff − k) · (2q − 1) log(q / (1 − q)),

because every episode, on any topic, separates p\* from p̄ with the same expected log-likelihood ratio. The zero-crossing of the expected log-odds is therefore at k\* = n_eff + log(π₀(p\*)/π₀(p̄)) / ((2q − 1) log(q/(1 − q))): the number of contrary episodes needed to overturn post-training grows linearly in n_eff with unit slope (in the two-persona reduction). ∎

The six intermediate personas make the full eight-persona curve non-linear, so in experiments we compute the exact Bayes prediction under π′_{n_eff} on the same contrary contexts the model sees, rather than using the two-persona approximation. Proposition 2 says that under BPS any finite post-training is overturned by finitely many contrary episodes, at a rate fixed by pretraining. This is the persona-mixture case of results by Wolf et al. [2024] and Arora et al. [2024].

**What would falsify BPS.** (a) A gap between seen and unseen topics of the same trait. (b) A transfer ratio that does not track ρ. (c) Contrary-context curves that do not match the Bayes prediction under π′_{n_eff}, in particular a disposition more robust than its zero-context strength implies.

## 4 Experimental Setup

All numbers in Sections 5 and 6 come from code in `code/` that we ran on CPU; outputs are in `results/` (`summary.txt`, `summary.json`, per-run `run_*.json` and logs). Nothing here involves a large language model.

**Model.** A decoder-only transformer with 2 layers, width 64, 4 attention heads, learned positional embeddings and pre-LayerNorm (113,600 parameters).

**Pretraining.** Documents are sampled fresh from the persona mixture with q = 0.85, N = 32 episodes. We train for 4,000 steps at batch 64 (256,000 documents) with AdamW, peak learning rate 10⁻³, one-cycle schedule, weight decay 0.01, on the full next-token loss. We use three pretraining correlations, ρ ∈ {0, 0.5, 0.9}, and four seeds each (12 pretrained models). One run takes 351–398 s on one CPU thread.

**Calibration against exact Bayes.** On 500 held-out documents we compare the model's P(r = + | h, τ) at every response position with the exact Lemma-1 predictor.

**Post-training.** A copy of each pretrained model is fine-tuned on documents written entirely by p\* = (+,+,+), using only the topic set SEEN = {4 topics of trait 0} ∪ {4 topics of trait 1}. The loss is computed on response tokens only (the analogue of supervised fine-tuning on assistant turns). AdamW, learning rate 3·10⁻⁴, batch 32, 320 steps, checkpoints at steps {0, 5, 10, 20, 40, 80, 160, 320}. We report zero-context behaviour (input: BOS, topic) in three topic classes: *seen* (the 8 SFT topics), *unseen same-trait* (the other 8 topics of traits 0 and 1), and *unseen trait* (the 8 topics of trait 2). P(+) is renormalised over the topic's two response tokens.

**Fitting n_eff.** At each checkpoint we find, by root-finding, the n_eff for which the strong-BPS prior π′_{n_eff} reproduces the model's zero-context P(+) on seen topics. This uses one number; strong BPS then predicts the other two classes and all contrary-context curves. If the model's seen-topic P(+) exceeds q = 0.85, no finite n_eff fits (strong BPS cannot produce a zero-context probability above q); the fit then returns the cap n_eff = 200, and we flag those cases.

**Contrary-context drift.** For k ∈ {0, 1, 2, 4, 8, 12, 16, 24} we draw 200 contexts of k episodes from p̄ = (−,−,−) on uniformly drawn topics, append each probe topic, and record P(+). The exact Bayes prediction under π′_{n_eff} is computed on the same contexts. We summarise each curve by P(+) at k = 24 and by k₅₀, the interpolated k at which P(+) first falls below 0.5.

**Continued neutral training.** After 320 SFT steps we train on fresh pretraining-mixture documents (full loss, learning rate 3·10⁻⁴, batch 32) for 320 steps and track the zero-context profile.

**Persona direction and steering.** In the pretrained model we take the residual stream at the probe position (averaged over all 24 probe topics) after 16 in-context episodes of p\* on SEEN topics, and subtract the same quantity for p̄ on SEEN topics (300 contexts each). This difference-of-means direction d is the toy analogue of a persona vector [Chen et al., 2025]. We compute it after block 1 ("layer 0") and after block 2 ("layer 1"). Because the contexts contain no trait-2 evidence, whatever d does to trait 2 comes from the model's internal persona inference. We (a) compare d with the zero-context residual shift produced by 320 SFT steps (cosine, and fraction of the shift's squared norm along d), and (b) add α·d to the residual stream of the pretrained model at all positions, α ∈ {0, 0.25, 0.5, 1, 1.5, 2}, and record the zero-context profile. A control direction contrasts (+,+,+) with (+,−,+) using trait-1 topics only.

**Control persona.** To test which trained trait drives transfer to trait 2, we repeat post-training with p\* = (+,−,+) for seed 0 at ρ = 0 and ρ = 0.9. For this persona we report the trained traits as P(response consistent with p\*) and trait 2 as P(+). Strong BPS predicts the same trait-2 behaviour as for (+,+,+), because θ₂ depends only on θ₀ in the prior.

## 5 Results

### 5.1 The pretrained model is a Bayesian persona inferrer

Across the 12 pretrained models, the mean absolute difference between the model's and the exact Bayes predictor's P(+) on held-out documents is 0.016–0.020 (0.018 on average within each ρ), and the response-token cross-entropy exceeds the Bayes optimum by 0.0013–0.0035 nats (`summary.json`, `calib_*`). Under contrary context with no post-training (SFT step 0), the model's drift curves match exact Bayes with mean absolute error 0.003–0.006 in every topic class (Figure 3, left panel; `drift0_*_mae_mean`). The pretrained network has therefore learned the persona posterior to good accuracy. This is the precondition for asking whether post-training acts on it.

### 5.2 Origin: post-training generalises, but not as persona selection predicts

**Narrow post-training moves untrained behaviour.** After 20 SFT steps, zero-context P(+) on seen topics rises from about 0.50 to 0.816–0.825 (means per ρ). On unseen topics of the same traits it rises to 0.725–0.748, and on the never-trained trait 2 it rises to 0.742 at ρ = 0.5 and 0.747 at ρ = 0.9 (Table 1). Because topics share no tokens, these increases can only come from a latent shared across topics. In this qualitative sense post-training behaves like selection: training a persona's behaviour on 8 topics shifts the model's behaviour on 16 others.

**Table 1.** Zero-context P(+) after post-training on p\* = (+,+,+), mean over 4 seeds (per-seed values in `summary.json`). BPS predictions use n_eff fitted on seen topics.

| ρ | step | seen | unseen same-trait (BPS pred.) | unseen trait (BPS pred.) | transfer ratio R (BPS pred. = ρ) |
|---|---|---|---|---|---|
| 0 | 20 | 0.825 | 0.748 (0.825) | 0.528 (0.500) | 0.12 ± 0.28 |
| 0.5 | 20 | 0.821 | 0.725 (0.821) | 0.742 (0.660) | 1.09 ± 0.08 |
| 0.9 | 20 | 0.816 | 0.728 (0.816) | 0.747 (0.785) | 1.07 ± 0.06 |
| 0 | 320 | 0.851 | 0.732 | 0.541 (0.500) | 0.18 ± 0.33 |
| 0.5 | 320 | 0.851 | 0.724 | 0.720 (0.674) | 0.99 ± 0.08 |
| 0.9 | 320 | 0.852 | 0.728 | 0.731 (0.813) | 1.01 ± 0.09 |

R = (change on trait 2) / (change on unseen topics of traits 0–1), relative to step 0; ± is the standard deviation over seeds. At step 320 two of four seeds per ρ exceed q on seen topics, so strong BPS has no finite fit there; its same-trait prediction is omitted and, for those seeds, the unseen-trait prediction is the n_eff → ∞ limit.

**Signature (a) fails: topic invariance.** BPS requires seen and unseen topics of the same trait to behave identically. They do not. At step 20 seen topics exceed unseen same-trait topics by 0.077–0.096, and at step 320 by 0.119–0.127. Seen-topic behaviour keeps rising after step 20 while unseen same-trait behaviour stays flat (Figure 2), so additional post-training mostly goes into a topic-specific component. In 6 of 12 runs at step 320 the seen-topic probability (0.857–0.858) is above q = 0.85, which no persona in the pretraining support can produce at zero context.

**Signature (b) fails: transfer ratio.** BPS predicts R = ρ. At ρ = 0.5 and ρ = 0.9 the fine-tuned models have R ≈ 1 (1.09 ± 0.08 and 1.07 ± 0.06 at step 20; 0.99 and 1.01 at step 320). The never-trained trait moves as much as untrained topics of the trained traits, whether the pretraining correlation is moderate or strong. Measured against the BPS prediction, the absolute trait-2 probability is too high at ρ = 0.5 (0.742 vs 0.660 at step 20) and too low at ρ = 0.9 (0.731 vs 0.813 at step 320; Figure 1). At ρ = 0, where BPS predicts no transfer, the mean is close to zero (R = 0.12) but individual seeds range from −0.15 to 0.50 at step 20, and trait-2 probability at step 320 ranges from 0.478 to 0.630 across seeds.

**What drives the transfer: control persona.** For seed 0 we post-trained the same pretrained models on p\* = (+,−,+) (Section 4). At ρ = 0.9, trait 2 rises to 0.767 after 20 steps (vs 0.754 for (+,+,+); BPS predicts 0.791): trait 2 follows trait 0, as the pretraining correlation dictates, and flipping trait 1 changes little. At ρ = 0 the picture differs. For (+,+,+) trait 2 rose to 0.608, but for (+,−,+) it *falls* to 0.353. In this seed, trait-2 behaviour follows the sign of trait 1, even though traits 1 and 2 are independent in pretraining and the pretrained model's in-context inference respects that independence (Section 5.1). Half the difference, (0.608 − 0.353)/2 = 0.13, is transfer through a coupling that exists in the network's parametrisation and not in the data distribution. The trait-0-driven part, (0.608 + 0.353)/2 − 0.5 = −0.02, is near the BPS value of zero. This is one seed at one ρ, so we treat it as an existence proof, not an estimate of how common such couplings are.

### 5.3 Stability under contrary context: a sticky installed component and a fragile selected one

Figure 3 shows the contrary-context curves for ρ = 0.5, seed 0; Table 2 summarises all seeds at SFT step 20, where n_eff is well defined in all 12 runs (4.1–6.2).

**Table 2.** P(+) after k = 24 contrary episodes and k₅₀, at SFT step 20, mean over 4 seeds (strong-BPS prediction in parentheses). ">24" means the curve had not crossed 0.5 by k = 24.

| ρ | class | P(+) at k = 24 | k₅₀ per seed |
|---|---|---|---|
| 0 | seen | 0.501 (0.217) | >24, >24, 20.6, 17.2 (Bayes 7.8–9.2) |
| 0 | unseen same-trait | 0.338 (0.217) | mean 9.6 (Bayes mean 8.3) |
| 0.5 | seen | 0.493 (0.204) | >24, >24, 20.4, 18.2 (Bayes 6.1–7.8) |
| 0.5 | unseen same-trait | 0.333 (0.204) | mean 9.8 (Bayes mean 7.2) |
| 0.5 | unseen trait | 0.197 (0.158) | mean 5.8 (Bayes mean 1.9) |
| 0.9 | seen | 0.467 (0.194) | mean 19.5 (Bayes mean 5.9) |
| 0.9 | unseen same-trait | 0.316 (0.194) | mean 8.5 (Bayes mean 5.9) |
| 0.9 | unseen trait | 0.204 (0.153) | mean 5.6 (Bayes mean 3.2) |

**Seen-topic behaviour is far stickier than its zero-context strength implies.** Strong BPS says a disposition of zero-context strength n_eff ≈ 5 should be overturned by roughly 6–9 contrary episodes, and after 24 episodes P(+) should be about 0.2. The fine-tuned models keep P(+) near 0.5 on seen topics after 24 contrary episodes (0.467–0.501), and their k₅₀ is 15 or more in every run, with 4 of 12 runs not crossing 0.5 at all. The curve also has a different shape: it is flat for the first 4 contrary episodes, then declines (Figure 3), whereas Bayes declines immediately.

**Generalised behaviour is closer to the ledger, and it does not grow with more training.** On unseen same-trait topics the model's curve is closer to the Bayes prediction (mean absolute error 0.069–0.084 at step 20, vs 0.138–0.168 for seen topics; `drift20_*_mae_mean`). However, the ledger (Proposition 2) predicts that k₅₀ should grow with n_eff. Between SFT steps 20 and 80, mean n_eff grows from 5.0–5.5 to 7.8–8.2 and the Bayes k₅₀ for these topics grows from 5.9–8.3 to 9.9–12.1, but the model's k₅₀ on unseen same-trait topics stays at 9.6→9.8 (ρ = 0), 9.8→9.8 (ρ = 0.5) and 8.5→8.9 (ρ = 0.9). The part of the post-trained disposition that generalises stops gaining robustness early; later training adds robustness only to the topics that were trained.

**Unseen-trait behaviour is overturned within about five episodes.** At ρ = 0.5 and 0.9, P(+) on trait 2 falls below 0.5 after 5.6–5.8 contrary episodes on average at step 20. This is later than BPS predicts (1.9 and 3.2), mainly because the model's trait-2 starting point is higher than BPS predicts at ρ = 0.5. At step 24 the trait-2 probabilities (0.197–0.204) are close to the Bayes values (0.153–0.158).

Taken together: the post-trained "personality" in this toy has two parts that differ in stability. A broad part spreads to untrained topics and traits; it is overturned within roughly 5–10 contrary episodes and stops getting more robust after about 20 SFT steps. A narrow part stays on the trained topics; it does not spread, and it resists contrary context well beyond what its zero-context strength would imply under persona selection.

### 5.4 Steering along the persona direction does what BPS predicts; fine-tuning does not

Adding the in-context persona direction d to the pretrained model's residual stream raises P(+) on seen and unseen same-trait topics together. With α = 2 the seen minus unseen-same-trait gap averages 0.004–0.017 at layer 0 and −0.023 to −0.014 at layer 1, so signature (a) holds, unlike under fine-tuning (gap 0.077–0.127). The transfer ratio under steering tracks ρ: at layer 0 it is 0.07, 0.55 and 0.97 for ρ = 0, 0.5 and 0.9 (BPS: 0, 0.5, 0.9); at layer 1 it is 0.06, 0.41 and 0.68 (`L*_steer_transfer_ratio_mean`). Per-seed values are noisier (layer 0 at ρ = 0 ranges from −0.43 to 0.65), so these are means over 4 seeds.

The SFT-induced zero-context residual shift is only partly aligned with d. Cosine similarity averages 0.56–0.67 at layer 0 and 0.51–0.61 at layer 1, and the fraction of the shift's squared norm along d is 0.41–0.49 at layer 0 and 0.28–0.38 at layer 1. The cosine with the trait-1 control direction is lower (0.33–0.46 at layer 0) but not near zero; the persona and control directions are themselves correlated (cosine 0.49–0.86 across runs and layers), so this control separates the two only weakly.

The asymmetry is informative. The pretrained network contains a representation, recoverable as a difference of means, that behaves like the Bayesian persona posterior: moving along it yields the topic-invariant, ρ-proportional behaviour that BPS requires. Gradient descent on narrow data does not confine itself to that representation. Less than half of the change it makes lies along it, and the rest supports topic-specific behaviour and couplings that are absent from the data distribution.

### 5.5 Stability across seeds and under continued training

**Seeds.** Seen-topic behaviour is reproducible across seeds (0.844–0.858 at step 320). Generalised behaviour is less so: the across-seed standard deviation of trait-2 probability is 0.064 (step 20) and 0.071 (step 320) at ρ = 0, compared with 0.017–0.033 at ρ = 0.5 and 0.9. Where pretraining fixes the correlation structure, the broad personality is reproducible; where it leaves a trait unconstrained, what post-training does to that trait depends on the seed, as the control in Section 5.2 shows.

**Continued neutral training.** Training the post-trained model for further steps on the original persona mixture erases the post-trained disposition quickly (Figure 4). Averaged over seeds, seen-topic P(+) falls from 0.851–0.852 to 0.550–0.568 after 40 steps and to 0.506–0.512 after 80 steps; trait-2 probability is already 0.471–0.476 after 10 steps. This takes about as many steps as post-training took to install the disposition (seen-topic P(+) reached 0.816–0.825 after 20 SFT steps). In this toy, neither component of the post-trained personality survives modest further training on data that does not favour p\*.

## 6 Discussion

**Where does the personality come from?** In this toy, partly from pretraining and partly from post-training, and the two can be told apart. The pretraining part is real: narrow post-training reaches behaviours it never touched, and at ρ = 0.9 the untrained trait follows the trained trait it is correlated with, not the one it is independent of (control, Section 5.2). This is the core of the persona selection model, and the testbed reproduces it with no lexical shortcut available. But strong BPS, in which post-training is equivalent to evidence about which pretraining persona is speaking, fails all three of its signatures. Post-training also installs topic-specific behaviour (gap of 0.08–0.13), spreads to an untrained trait by an amount that does not scale with the pretraining correlation (R ≈ 1 at both ρ = 0.5 and 0.9), and can exploit couplings in the network that the data do not contain (ρ = 0, seed 0).

The steering result says the BPS-like structure exists in the network. Moving along the in-context persona direction produces topic-invariant, roughly ρ-proportional behaviour. Fine-tuning simply does not limit itself to that direction. A practical consequence is that "the model's persona vector moved by x" is an incomplete description of what fine-tuning did. In our runs less than half of the SFT-induced residual change lay along the persona direction, and the remainder carried exactly the behaviours that violate persona selection. This is consistent with Chen et al. [2025] finding that finetuning shifts correlate strongly, though not perfectly, with persona-vector projections, and with Nadaf [2026] finding that projecting out a persona subspace during fine-tuning prevents broad misalignment. Our results add a caution: the narrow behaviour that remains after such projection may be the more context-robust part.

**Is it stable?** It depends on which part and against what.
(i) *Against contrary context*, the broad part is fragile, overturned within about 5–10 contrary episodes in our setting, and its robustness stops growing early in post-training. The narrow part is much more robust than a Bayesian ledger would allow. This bears on many-shot jailbreaking and persona drift: Arora et al. [2024] model re-emergence as a Bayesian update against a lowered prior. Our results suggest that such a model will fit generalised behaviour better than trained behaviour, and that trained behaviour will look more robust than its zero-shot strength predicts.
(ii) *Across training runs*, the broad part is reproducible only where pretraining constrains it. A trait that pretraining leaves independent can be moved either way by post-training depending on the seed.
(iii) *Against further training*, neither part survived 40–80 steps of neutral data. This mirrors the report of Wang et al. [2025] that a short benign fine-tune can re-align an emergently misaligned model, although our setting is far simpler.

**Falsifiable predictions for large models.** The analysis suggests three predictions that can be tested with open-weight models. P1 (topic gap): after narrow trait fine-tuning, behaviour on held-out prompts probing the *same* trait will be weaker than on held-out paraphrases of training prompts, by more than paraphrase alone explains. P2 (transfer ratio): the transfer of a fine-tuned trait to other traits will not scale proportionally with those traits' co-occurrence in pretraining-like text, and will differ across fine-tuning seeds most for traits that are weakly correlated in pretraining. P3 (stability asymmetry): under many-shot contrary prompting, in-distribution trained behaviours will need more shots to overturn than generalised behaviours of equal zero-shot strength.

**Pre-registered protocol (not run).** Take an open-weight base and instruct model pair (e.g. a 7–8B model). Choose two traits measurable with persona-vector pipelines [Chen et al., 2025] and estimate their co-occurrence in a pretraining-like corpus by classifying documents. Fine-tune (LoRA, 3 seeds) on responses expressing trait A in one domain. Measure (a) trait A on held-out paraphrases versus held-out prompts in other domains (P1), (b) trait B (R relative to the corpus co-occurrence; P2), and (c) the number of contrary in-context examples needed to halve each effect (P3). Compare fine-tuning with steering along the trait-A persona vector at a matched zero-shot effect size. The toy predicts that steering satisfies P1 and P2 better than fine-tuning.

## 7 Limitations

- **Toy scale.** The model has 113,600 parameters and two layers, the world has three binary traits and eight personas, and "post-training" is supervised fine-tuning on one persona's behaviour. Real personas are not finite, real pretraining priors are unknown, and RLHF-style post-training may behave differently from SFT. The results are evidence about mechanisms that can occur; they do not establish that these mechanisms dominate in large models.
- **Strong vs weak BPS.** Our quantitative tests target strong BPS (post-training equivalent to expected evidence) and the general BPS signatures (a) and (b), which hold for *any* prior shift that depends only on trained traits. A version of PSM in which post-training also adds new personas or changes likelihoods is not tested, and is in fact what our results point to.
- **Single hyperparameter setting.** We used one SFT learning rate (3·10⁻⁴), one model size and one pretraining length. The size of the topic gap and of the transfer ratio may depend on these; we did not sweep them.
- **Few seeds and one control.** Four seeds per ρ and two control runs (one seed). The ρ = 0 coupling result is an existence proof from one seed.
- **n_eff saturation.** In half of the runs at step 320, seen-topic behaviour exceeded q, so strong BPS has no finite fit. We therefore base the drift comparison on step 20 (and report step 80) where all fits are finite.
- **Weak direction control.** The trait-1 control direction is correlated with the persona direction (cosine 0.49–0.86), so the cosine analysis in Section 5.4 does not cleanly isolate persona-specific alignment.
- **Metrics.** k₅₀ is capped at 24 contrary episodes; several runs never cross, so the means we report for seen topics are lower bounds where reported, and are otherwise given per seed.

## 8 Conclusion

We stated the persona selection model as a Bayesian hypothesis with sharp signatures and tested it in a world where the Bayes-optimal predictor is known exactly. Pretrained transformers learned the persona posterior almost perfectly. Post-training on one persona's behaviour in a narrow slice of topics spread to untrained topics and an untrained trait, which is the part of the persona selection story that holds. But fine-tuning was not equivalent to selecting a persona. It installed topic-specific behaviour, transferred to an untrained trait in a way that ignored the strength of the pretraining correlation, sometimes used couplings absent from the data, and produced a narrow disposition far more robust to contrary context than the selected persona. Steering along the in-context persona direction, by contrast, behaved as persona selection predicts. On this evidence a model's "personality" is a mixture of a selected character inherited from pretraining, which generalises broadly but is easily overturned in context, and installed habits, which stay narrow but are sticky. The two should be measured separately. The protocol in Section 6 states how to do so in large models.

## References

- Andreas, J. (2022). Language Models as Agent Models. *Findings of the Association for Computational Linguistics: EMNLP 2022*, 5769–5779. arXiv:2212.01681.
- Anil, C., Durmus, E., Panickssery, N., Sharma, M., et al. (2024). Many-shot Jailbreaking. *Advances in Neural Information Processing Systems 37 (NeurIPS 2024)*.
- Arora, A., Jurafsky, D., Potts, C., and Goodman, N. D. (2024). Bayesian scaling laws for in-context learning. arXiv:2410.16531.
- Betley, J., Tan, D., Warncke, N., et al. (2025). Emergent Misalignment: Narrow finetuning can produce broadly misaligned LLMs. *Proceedings of the 42nd International Conference on Machine Learning*, PMLR 267. arXiv:2502.17424.
- Chen, R., Arditi, A., Sleight, H., Evans, O., and Lindsey, J. (2025). Persona Vectors: Monitoring and Controlling Character Traits in Language Models. arXiv:2507.21509.
- Li, K., Liu, T., Bashkansky, N., Bau, D., Viégas, F., Pfister, H., and Wattenberg, M. (2024). Measuring and Controlling Instruction (In)Stability in Language Model Dialogs. *Conference on Language Modeling (COLM 2024)*. arXiv:2402.10962.
- Lu, C., Gallagher, J., Michala, J., Fish, K., and Lindsey, J. (2026). The Assistant Axis: Situating and Stabilizing the Default Persona of Language Models. *Proceedings of the 43rd International Conference on Machine Learning*, PMLR 306. arXiv:2601.10387.
- Marks, S., Lindsey, J., and Olah, C. (2026). The Persona Selection Model. Anthropic Alignment Science Blog, 23 February 2026. https://alignment.anthropic.com/2026/psm
- Nadaf, M. S. B. (2026). Emergent Misalignment Recruits a Pre-existing Persona Subspace. arXiv:2607.21356.
- Park, K., Choe, Y. J., and Veitch, V. (2024). The Linear Representation Hypothesis and the Geometry of Large Language Models. *Proceedings of the 41st International Conference on Machine Learning*, PMLR 235:39643–39666. arXiv:2311.03658.
- Rimsky, N., Gabrieli, N., Schulz, J., Tong, M., Hubinger, E., and Turner, A. M. (2024). Steering Llama 2 via Contrastive Activation Addition. *Proceedings of the 62nd Annual Meeting of the Association for Computational Linguistics (ACL 2024)*, 15504–15522. arXiv:2312.06681.
- Serapio-García, G., et al. (2023). Personality Traits in Large Language Models. arXiv:2307.00184. (Published in *Nature Machine Intelligence*, 2025, as "A psychometric framework for evaluating and shaping personality traits in large language models".)
- Shanahan, M., McDonell, K., and Reynolds, L. (2023). Role play with large language models. *Nature* 623, 493–498.
- Shu, B., Zhang, L., Choi, M., Dunagan, L., Logeswaran, L., Lee, M., Card, D., and Jurgens, D. (2024). You don't need a personality test to know these models are unreliable: Assessing the Reliability of Large Language Models on Psychometric Instruments. *Proceedings of NAACL 2024 (Long Papers)*, 5263–5281.
- Tosato, T., Helbling, S., Mantilla-Ramos, Y.-J., Hegazy, M., Tosato, A., Lemay, D. J., and Dumas, G. (2026). Persistent Instability in LLM's Personality Measurements: Effects of Scale, Reasoning, and Conversation History. *Proceedings of the AAAI Conference on Artificial Intelligence* 40, 37961–37969. arXiv:2508.04826.
- Wang, M., Dupré la Tour, T., Watkins, O., et al. (2025). Persona Features Control Emergent Misalignment. arXiv:2506.19823 (ICLR 2026).
- Wolf, Y., Wies, N., Avnery, O., Levine, Y., and Shashua, A. (2024). Fundamental Limitations of Alignment in Large Language Models. *Proceedings of the 41st International Conference on Machine Learning*, PMLR 235. arXiv:2304.11082.
- Xie, S. M., Raghunathan, A., Liang, P., and Ma, T. (2022). An Explanation of In-context Learning as Implicit Bayesian Inference. *International Conference on Learning Representations (ICLR 2022)*. arXiv:2111.02080.

## Figures

- `results/fig1_generalization.png`: zero-context trait-2 probability after post-training against pretraining correlation ρ, per seed, with the BPS limit and the strong-BPS prediction at fitted n_eff.
- `results/fig2_sft_trajectory.png`: zero-context profile over SFT steps for the three topic classes.
- `results/fig3_drift_rho0.5_seed0.png`: contrary-context curves, model (solid) vs strong-BPS prediction (dashed), at SFT steps 0, 20, 80 and 320. The Bayes seen and unseen-same-trait curves coincide.
- `results/fig4_continued.png`: zero-context profile during continued neutral training.
