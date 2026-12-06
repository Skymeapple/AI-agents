# Selected, Not Installed? Testing Bayesian Persona Selection in a Toy Transformer

**Target venue:** ICLR 2027 (main track; interpretability / science of deep learning)

## Abstract

Where does a language model's "personality" come from, and how stable is it? A prominent hypothesis, the persona selection model, holds that pretraining teaches a model to simulate many characters and that post-training mostly selects one of them. We make this hypothesis precise and test it in a setting where every quantity can be computed exactly. We define a persona-mixture world in which documents are written by one of eight personas, each a vector of three binary traits, with a pretraining prior that couples trait 0 and trait 2 with correlation ρ. In this world the Bayes-optimal language model is a posterior mixture over personas. We state Bayesian persona selection (BPS) as the claim that a post-trained model is the same Bayesian predictor with a shifted prior, and derive three signatures it implies: (i) a narrow fine-tune moves every topic of a trained trait equally (topic invariance); (ii) it moves an untrained trait by exactly ρ times as much (the transfer ratio equals ρ); (iii) the post-trained disposition is undone by a number of contrary in-context episodes that grows linearly in the evidence-equivalent strength n_eff of post-training. We pretrain 2-layer transformers on this world (3 values of ρ × 4 seeds), fine-tune them on one persona using only 8 of 24 topics, and compare them with the exact Bayesian predictor. RESULTS_ABSTRACT

## 中文摘要

语言模型的"人格"从何而来？是否稳定？一个有影响力的假说（人格选择模型）认为：预训练让模型学会模拟许多角色，后训练主要是从中"选出"一个。我们把这个假说形式化，并在一个所有量都可以精确计算的玩具世界中检验它。在该世界里，每篇文档由八种"人格"之一写成，每种人格是三个二元特质的组合，预训练先验让特质0与特质2之间具有相关系数ρ；此时贝叶斯最优语言模型就是对人格的后验混合。我们把"贝叶斯人格选择"（BPS）定义为：后训练后的模型仍是同一个贝叶斯预测器，只是先验被移动了。由此推出三个可检验的特征：(i) 窄域微调对已训练特质的所有话题产生相同影响（话题不变性）；(ii) 对未训练特质的影响恰为ρ倍（迁移比等于ρ）；(iii) 抵消后训练所需的反向上下文样本数随后训练的"等效证据量"线性增长。我们在3种ρ×4个随机种子上预训练两层Transformer，只用24个话题中的8个对其做单一人格的监督微调，并与精确贝叶斯预测器对比。RESULTS_ZH

## 1 Introduction

People who talk to chat assistants describe them as having a personality: a default tone, a set of values, typical refusals, recognisable quirks. Two questions follow. The first is about origin: is this personality written into the model by post-training, or is it a character the pretrained model could already simulate, which post-training merely picks out? The second is about stability: does the personality persist across conversations, across contexts that push against it, across further training and across training runs?

Both questions now matter practically. Narrow fine-tuning on insecure code makes models broadly misaligned on unrelated prompts [Betley et al., 2025], and this generalisation is mediated by a "toxic persona" feature already present in the model [Wang et al., 2025]. Persona vectors, directions in activation space found by contrasting trait-exhibiting and non-exhibiting responses, track personality shifts during fine-tuning and deployment [Chen et al., 2025]. A single "Assistant Axis" in activation space predicts when models drift away from their default persona in long conversations [Lu et al., 2026]. Many-shot jailbreaking shows that enough in-context examples overturn safety training, with power-law scaling [Anil et al., 2024], and Bayesian scaling laws model this re-emergence as an in-context posterior update against a post-training-lowered prior [Arora et al., 2024]. Psychometric studies report that measured LLM personality is unstable under question order, paraphrase and conversation history [Shu et al., 2024; Tosato et al., 2025].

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

**Stability of measured LLM personality.** Serapio-García et al. [2023] developed a psychometric framework for LLM personality and showed that it can be shaped by prompting. Shu et al. [2024] found most models lack a consistent persona under controlled prompt variation. Tosato et al. [2025] (PERSIST) measured 25 models and report that scale gives limited stability gains and that conversation history and persona instructions can increase variability. Li et al. [2024] measured instruction drift over long dialogues and attributed it partly to attention decay. These are behavioural measurements of large models; ours is a mechanistic account in a toy model of *why* a post-trained disposition is more or less stable.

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
(b) Δ_{trait 2} = ρ · Δ_{trait 0}. When p\* treats traits 0 and 1 symmetrically, the oriented average over unseen topics of traits 0 and 1 moves by Δ_{trait 0}, so the *transfer ratio* R = Δ_{trait 2} / Δ_{unseen, traits 0–1} equals ρ.

*Proof.* (a) By Lemma 1 the zero-context prediction depends on τ only through d(τ). (b) Under π′, the conditional law of θ₂ given (θ₀, θ₁) is π₀(θ₂ | θ₀, θ₁) because g does not depend on θ₂. Under π₀, θ₂ depends on θ₀ only, with E[θ₂ | θ₀] = tanh(J) θ₀ = ρ θ₀. Hence E_{π′}[θ₂] = ρ E_{π′}[θ₀], and since E_{π₀}[θ₀] = E_{π₀}[θ₂] = 0 the same identity holds for the changes. The prediction is affine in E[θ_d] with slope (q − ½). For symmetric p\*, π₀'s marginal over (θ₀, θ₁) is uniform and exchangeable, so E_{π′}[θ₀] equals the oriented E_{π′}[θ₁]. ∎

Proposition 1 is the sharp version of "narrow fine-tuning generalises broadly". It says broad generalisation should be exactly as broad as the pretraining correlations, no broader and no narrower, and should not distinguish seen from unseen topics of the same trait.

**Proposition 2 (stability ledger).** Under strong BPS, the post-trained model at context h equals the pretrained model's prediction after an evidence term n_eff · E[log-likelihood of p\* on S] and then h. Let h_k consist of k episodes from the opposite persona p̄ = −p\* on uniformly drawn topics. Restricting to the two-persona sub-problem {p\*, p̄}, the expected posterior log-odds of p\* is

log π₀(p\*)/π₀(p̄) + (n_eff − k) · (2q − 1) log(q / (1 − q)),

because every episode, on any topic, separates p\* from p̄ with the same expected log-likelihood ratio. The zero-crossing of the expected log-odds is therefore at k\* = n_eff + log(π₀(p\*)/π₀(p̄)) / ((2q − 1) log(q/(1 − q))): the number of contrary episodes needed to overturn post-training grows linearly in n_eff with unit slope (in the two-persona reduction). ∎

The six intermediate personas make the full eight-persona curve non-linear, so in experiments we compute the exact Bayes prediction under π′_{n_eff} on the same contrary contexts the model sees, rather than using the two-persona approximation. Proposition 2 says that under BPS any finite post-training is overturned by finitely many contrary episodes, at a rate fixed by pretraining. This is the persona-mixture case of results by Wolf et al. [2024] and Arora et al. [2024].

**What would falsify BPS.** (a) A gap between seen and unseen topics of the same trait. (b) A transfer ratio that does not track ρ. (c) Contrary-context curves that do not match the Bayes prediction under π′_{n_eff}, in particular a disposition more robust than its zero-context strength implies.

## 4 Experimental Setup

METHODS_PLACEHOLDER
