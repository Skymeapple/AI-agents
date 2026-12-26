# JEPA (Joint-Embedding Predictive Architecture): Principles and Theoretical Foundations

Current to 14 Dec 2026. Every work is dated: arXiv v1 date unless stated. I checked the arXiv abstracts and, where noted, the full PDF text of each paper. Where the paper itself is the source, a finding is marked **[paper]**. **[commentary]** marks my synthesis or a secondary source. Limitation: openreview.net was blocked from this session, so I could not open LeCun's original 2022 position paper. I describe its content through the Dawid & LeCun lecture notes (arXiv:2306.02572, 5 Jun 2023), which summarise it, and through the I-JEPA and V-JEPA papers.

## 1. LeCun's original proposal: "A Path Towards Autonomous Machine Intelligence" (2022)

### Takeaway
LeCun's 2022 position paper (OpenReview id BZ5a1r-kVsf) proposes a modular agent: perception, a world model, cost (intrinsic cost plus a trainable critic), actor, short-term memory and a configurator. Planning works like model-predictive control with a learned world model. The core building block is the JEPA, framed as a latent-variable energy-based model (EBM), and it is stacked into a hierarchical H-JEPA for multi-timescale prediction and planning. The paper prefers non-contrastive, regularized EBM training to probabilistic or generative models because normalization is intractable in high-dimensional continuous spaces.

### Cited Findings
- The original paper is hosted at openreview.net/pdf?id=BZ5a1r-kVsf. A 2023 lecture-note summary by Dawid & LeCun cites it as "Ref. [6]" and describes it as "the architecture of autonomous intelligence of the future proposed by Yann LeCun." I could not open it directly (host blocked). — [Dawid & LeCun, arXiv:2306.02572 (Jun 2023)](https://arxiv.org/abs/2306.02572); [OpenReview PDF](https://openreview.net/pdf?id=BZ5a1r-kVsf)
- **Cognitive architecture [paper, via notes]**:
  - Perception estimates the world state.
  - The actor proposes action sequences.
  - The world model "predicts (or 'imagines') future possible world states given actions of the actor."
  - The cost module has two parts: a hard-wired intrinsic cost ("pain, pleasure, hunger") and a trainable critic that predicts future intrinsic cost.
  - Short-term memory stores state-cost episodes.
  - A configurator switches between tasks by configuring the other modules. All modules are differentiable.
  
  The notes describe the perception-planning-action cycle as "akin to model-predictive control (MPC)", with the key difference that the world model is learned. Unlike RL, "no action needs to be taken in reality to predict the future cost." — [arXiv:2306.02572](https://arxiv.org/abs/2306.02572)
- **System-1/System-2 analogy**: the notes cite Kahneman's "Thinking, Fast and Slow" as the inspiration. This corresponds to what the original paper calls Mode-1 (reactive) and Mode-2 (deliberate planning). I could not verify the "Mode-1/Mode-2" terminology in the original because OpenReview was blocked; I recall it from memory, so treat it as unverified. — [arXiv:2306.02572](https://arxiv.org/abs/2306.02572)
- **EBM rather than probabilistic framing**:
  - The notes argue that "probabilistic models are intractable in continuous domains" and require normalization.
  - EBMs "can represent multimodal dependencies."
  - Pixel-space SSL "produces blurry predictions" because the world is stochastic.
  
  Conclusion section: EBMs "may be a more promising approach… than probabilistic models that stop being tractable in continuous high-dimensional domains." — [arXiv:2306.02572](https://arxiv.org/abs/2306.02572)
- **Contrastive vs regularized training**:
  - Contrastive methods push down the energy of data and pull up the energy of generated "contrastive points." They "tend to become very inefficient in high dimensions."
  - Regularized or architectural methods instead "limit the volume of space" that can take low energy.
  
  LeCun's proposal favours regularized methods. — [arXiv:2306.02572](https://arxiv.org/abs/2306.02572)
- **JEPA training criteria (Fig. 10 of the notes, "Adapted from Ref. [6]")**: the regularized JEPA loss combines four terms:
  1. Minimize prediction error D(s_x→s_y).
  2. Maximize the information content of s_x about x, written −I(s_x).
  3. Maximize the information content of s_y about y, written −I(s_y).
  4. Minimize the information content of the latent variable z, written R(z).
  
  Terms 2 and 3 prevent "informational energy collapse" (for example, constant encoders). Term 4 stops the predictor from "relying solely on information" in z. — [arXiv:2306.02572](https://arxiv.org/abs/2306.02572)
- **Latent variable z**: z is inferred, not observed. It lets the predictor output multiple predictions, and in temporal prediction it "captures what cannot be predicted about the future." The energy is obtained by minimizing over z. — [arXiv:2306.02572](https://arxiv.org/abs/2306.02572)
- **VICReg as the example regularizer**:
  - A covariance term decorrelates embedding dimensions.
  - A hinge on the per-dimension standard deviation, [1−√Var]_+, keeps samples distinct.
  - An "expander" network reduces non-linear dependencies.
  
  BYOL, SimSiam and Barlow Twins are listed as related. — [arXiv:2306.02572](https://arxiv.org/abs/2306.02572); VICReg is [Bardes, Ponce, LeCun, arXiv:2105.04906 (May 2021)](https://arxiv.org/abs/2105.04906)
- **H-JEPA**:
  - Stacked JEPAs: "JEPA-1 performs short-term predictions using low-level representations," and "JEPA-2 performs longer-term predictions using higher-level representations."
  - Pooling between levels coarse-grains the representation.
  - The design enables "hierarchical planning, i.e., a decomposition of a complex task into more detailed subtasks."
  
  Rationale: the right level of detail is scale-dependent, and short-term prediction needs detail that is useless or even hurtful for long-term prediction. — [arXiv:2306.02572](https://arxiv.org/abs/2306.02572)
- **I-JEPA's restatement of the EBM view**: SSL objectives "assign a high energy to incompatible inputs, and… a low energy to compatible inputs." Collapse is when "the energy landscape is flat (i.e., the encoder produces a constant output)." Generative and reconstruction methods are also EBMs, with a decoder conditioned on a possibly latent z (mask/position tokens). — [I-JEPA, arXiv:2301.08243 (Jan 2023)](https://arxiv.org/abs/2301.08243)

### Inferences
- The 2022 paper is a research programme, not an algorithm: it specifies desiderata (the four-term objective, hierarchy, latent z) but no concrete recipe. Later JEPAs (I-JEPA, V-JEPA, V-JEPA 2) mostly dropped the explicit information-maximization terms and the latent-z regularizer. They used EMA plus stop-gradient instead, with z reduced to deterministic mask/position tokens. LeJEPA (2025) is in part a return to the "regularized" branch of the original proposal. **[commentary]**
- I found no full H-JEPA implementation with learned multi-level abstraction among the primary sources reviewed. V-JEPA 2-AC plans at a single level. **[commentary]**

### Gaps
- I could not access the original OpenReview PDF to verify its version and date (widely cited as v0.9.2, 27 Jun 2022), its exact Mode-1/Mode-2 wording, or its explicit list of open problems.

## 2. Architecture specifics: encoders, EMA target, predictor, masking, latent-space loss

### Takeaway
All Meta JEPAs share one template:
- A context encoder sees only the visible tokens.
- A target encoder, an EMA copy behind stop-gradient, encodes the full input.
- A narrow transformer predictor, conditioned on positional mask tokens (the "z"), regresses target-encoder features at masked locations.
- The loss is L2 in I-JEPA and L1 in V-JEPA and V-JEPA 2.

The masking strategy carries most of the inductive bias: large, semantic target blocks; a spatially distributed context; and, for video, tubes spanning time with about 90% masking.

### Cited Findings
- **I-JEPA (Assran et al., 19 Jan 2023; CVPR 2023)**:
  - Overall: "from a single context block, predict the representations of various target blocks in the same image," with no hand-crafted augmentations. The masking must use "sufficiently large scale (semantic)" targets and a "sufficiently informative (spatially distributed) context." **[paper]** — [arXiv:2301.08243](https://arxiv.org/abs/2301.08243)
  - Architecture: ViTs for the context encoder, target encoder and predictor. The context encoder processes only visible patches. The predictor is "a narrow ViT." Its embedding dimension is fixed to 384, and its depth is 12 for most models and 16 for ViT-G/16. Increasing predictor depth "leads to significant improvement" in a ViT-L/16 ablation. **[paper]** — [arXiv:2301.08243](https://arxiv.org/abs/2301.08243)
  - Targets: the full image goes through the target encoder f_θ̄, and the output is then masked: "target blocks are obtained by masking the output of the target-encoder, not the input. This distinction is crucial." **[paper]** — [arXiv:2301.08243](https://arxiv.org/abs/2301.08243)
  - Multi-block masking:
    - M=4 (possibly overlapping) target blocks with scale (0.15, 0.2) and aspect ratio (0.75, 1.5).
    - One context block with scale (0.85, 1.0) and unit aspect ratio.
    - Overlapping regions are removed from the context.
    - The predictor is applied M times, each time with mask tokens (a shared learnable vector plus positional embedding).
    
    **[paper]** — [arXiv:2301.08243](https://arxiv.org/abs/2301.08243)
  - Loss: "simply the average L2 distance" between predicted and target patch representations, (1/M) Σ_i Σ_{j∈B_i} ‖ŝ_yj − s_yj‖²₂. **[paper]** — [arXiv:2301.08243](https://arxiv.org/abs/2301.08243)
  - EMA: target weights start equal to the context-encoder weights. Momentum is 0.996, "linearly increase[d]… to 1.0 throughout pretraining." "The use of an exponential moving average target-encoder has proven essential for training JEAs with Vision Transformers… we find the same to be true for I-JEPA." **[paper]** — [arXiv:2301.08243](https://arxiv.org/abs/2301.08243)
  - Pixel vs latent targets (Table 7, 1% ImageNet linear probe, ViT-L/16): target-encoder output gives 66.9 at 500 epochs; pixels give 40.7 at 800 epochs. **[paper]** — [arXiv:2301.08243](https://arxiv.org/abs/2301.08243)
  - Efficiency claim: ViT-H/14 on ImageNet in "less than 1200 GPU hours," which is ">2.5× faster than a ViT-S/16 pretrained with iBOT and over 10× more efficient than a ViT-H/14 pretrained with MAE." **[paper]** — [arXiv:2301.08243](https://arxiv.org/abs/2301.08243)
- **V-JEPA (Bardes et al., arXiv 15 Feb 2024; listed as 2404.08471)**:
  - Objective: minimize ‖P_φ(E_θ(x), Δ_y) − sg(Ē_θ(y))‖₁ with an EMA target. The authors "modify it to use an ℓ1 regression, which we found to be more stable."
  - Masking: tubes spanning the full temporal dimension, which "limits information leakage due to the spatial and temporal redundancy of videos." Short-range masks are the union of 8 blocks covering 15% of each frame. Long-range masks are the union of 2 blocks covering 70%. Aspect ratio is (0.75, 1.5), giving an average masking ratio of about 90%.
  - Training is "without the use of pretrained image encoders, text, negative examples, reconstruction." ViT-H/16 reaches 81.9% on K400, 72.2% on SSv2 and 77.9% on IN1K with a frozen backbone.
  
  **[paper]** — [arXiv:2404.08471](https://arxiv.org/abs/2404.08471)
- **V-JEPA evaluation and claims**: evaluation uses frozen backbones with an attentive probe. Feature prediction is "superior to pixel prediction approaches under a frozen evaluation protocol (attentive probing) and… competitive with pixel prediction under full fine-tuning," and the gap grows as labels decrease. **[paper]** — [arXiv:2404.08471](https://arxiv.org/abs/2404.08471)
- **V-JEPA 2 (Assran et al., 11 Jun 2025)**:
  - Same L1, EMA and stop-gradient objective ("mask-denoising in representation space").
  - 3D-RoPE "helps stabilize training for the largest models." Tubelets are 2×16×16. Training uses progressive resolution.
  - Data grows from 2M to 22M videos (VM22M, more than 1M hours), and the encoder from 300M to over 1B parameters.
  - Results: 77.3 on SSv2; 39.7 recall@5 on Epic-Kitchens-100 anticipation.
  
  **[paper]** — [arXiv:2506.09985](https://arxiv.org/abs/2506.09985)
- **V-JEPA 2-AC as the world-model instantiation**:
  - The encoder is frozen and an action-conditioned, block-causal predictor is trained on less than 62 hours of DROID robot video, using teacher-forcing plus a 2-step rollout L1 loss.
  - Planning minimizes a "goal-conditioned energy function," the L1 distance between the imagined future representation and the goal-image representation, using the cross-entropy method in receding-horizon (MPC) fashion.
  - It is deployed zero-shot on Franka arms in two labs.
  
  **[paper]** — [arXiv:2506.09985](https://arxiv.org/abs/2506.09985)

### Inferences
- In practice, "z" in I-JEPA and V-JEPA is a deterministic positional/mask conditioning, not a stochastic latent with an information regularizer as in the 2022 proposal. These models therefore predict a single point, the conditional mean (L2) or median (L1), of target features. **[commentary]**
- V-JEPA 2-AC is the clearest realization of the 2022 "world model + cost + MPC" picture: energy equals latent distance to the goal, and planning is energy minimization over actions. **[commentary]**

### Gaps
- I did not extract I-JEPA's headline ImageNet linear-probe numbers for ViT-H/14 from the PDF text.
- Exact V-JEPA 2 EMA schedule values were not extracted.

## 3. Collapse prevention: EMA + stop-gradient, VICReg-style regularization, SIGReg in LeJEPA

### Takeaway
There are two families:
- **Architectural/heuristic**: EMA target, stop-gradient and a predictor (BYOL lineage). Used by I-JEPA, V-JEPA and V-JEPA 2.
- **Explicit regularization**: VICReg (variance/covariance), and now SIGReg in LeJEPA (Balestriero & LeCun, 11 Nov 2025).

LeJEPA argues that embeddings should follow an isotropic Gaussian to minimize downstream risk. It enforces this by matching random 1-D projections to N(0,1) with the Epps–Pulley test, which removes the need for EMA, stop-gradient and the predictor.

### Cited Findings
- **The collapse problem and the taxonomy of fixes in I-JEPA's framing**:
  - Contrastive losses push negatives apart.
  - Non-contrastive losses "minimize the informational redundancy across embeddings" (Barlow Twins, VICReg).
  - Clustering methods maximize the entropy of the average embedding.
  - Heuristics use "an asymmetric architectural design between the x-encoder and y-encoder."
  
  I-JEPA uses the last option. **[paper]** — [arXiv:2301.08243](https://arxiv.org/abs/2301.08243)
- **V-JEPA's theoretical motivation for EMA, adapting BYOL (Grill et al. 2020)**:
  - With an L1 loss, the optimal predictor is P* = median(Y | E_θ(x)).
  - The encoder gradient is then ∇_θ MAD(Y | E_θ(x)), so "the encoder must learn to capture as much information about the video as possible."
  - "The hypothesis is that incorporating an exponential moving average… ensures that the predictor evolves faster than the encoder and remains close to optimal, thereby preventing collapse."
  
  The authors present this as a hypothesis, not a proof. **[paper]** — [arXiv:2404.08471](https://arxiv.org/abs/2404.08471)
- **Earlier theory of non-contrastive dynamics**: Tian, Chen & Ganguli, "Understanding self-supervised learning dynamics without contrastive pairs" (arXiv:2102.06810, Feb 2021). V-JEPA cites it as the theoretical study of the EMA, stop-gradient and predictor mechanism. — cited in [arXiv:2404.08471](https://arxiv.org/abs/2404.08471)
- **VICReg as the regularized route**: it uses a variance hinge and a covariance decorrelation term, presented in the LeCun lecture notes as the way to "maximize the information content" of s_x and s_y. — [arXiv:2306.02572](https://arxiv.org/abs/2306.02572)
- **C-JEPA (Mo & Tong, 25 Oct 2024)**:
  - Claims "the inefficacy of Exponential Moving Average (EMA) from I-JEPA in preventing entire collapse."
  - Claims "the inadequacy of I-JEPA prediction in accurately learning the mean of patch representations."
  - Adds VICReg to I-JEPA and reports faster convergence.
  
  **[paper claims; not independently verified]** — [arXiv:2410.19560](https://arxiv.org/abs/2410.19560)
- **LeJEPA's motivation (Balestriero & LeCun, v1 11 Nov 2025)**:
  - "the design of the 'anti-collapse' criterion is much closer to a game of Whac-A-Mole."
  - Current safeguards are "under-specified": (i) feature whitening, (ii) negative samples, (iii) "asymmetric views and teacher-student networks with stop-gradient."
  
  **[paper]** — [arXiv:2511.08544](https://arxiv.org/abs/2511.08544)
- **LeJEPA theory**:
  - Lemmas 1–2: "Anisotropy amplifies bias" and "Anisotropy amplifies variance" for linear probes.
  - Theorem 1: for k-NN and kernel probes, "among distributions with a scalar-based covariance constraint, the isotropic Gaussian is the unique minimizer of the integrated square bias."
  - Claimed conclusion: the isotropic Gaussian is "the optimal distribution that JEPAs' embeddings should follow to minimize downstream prediction risk."
  
  **[paper; optimality is under the paper's stated assumptions]** — [arXiv:2511.08544](https://arxiv.org/abs/2511.08544)
- **SIGReg (Sketched Isotropic Gaussian Regularization)**:
  - Embeddings are projected onto random unit directions (slices, default num_slices=256 in Algorithm 1). Each 1-D marginal is compared to N(0,1) with the Epps–Pulley characteristic-function statistic, integrated by trapezoidal quadrature with about 17 knots.
  - Justification is a "Hyperspherical Cramér-Wold" lemma and Theorem 2 ("Sufficiency of directional tests").
  - Theorem 3 ("Insufficiency of K Moments") argues that moment matching such as Jarque-Bera admits shortcut solutions.
  - Epps–Pulley "has bounded loss, gradient and curvature" (Thm 4). Minibatch gradient bias vanishes at O(1/N) (Thm 6).
  - Complexity is linear time and memory. The paper claims SIGReg "bypasses the curse of dimensionality, eliminating collapsed shortcut solutions entirely."
  
  **[paper]** — [arXiv:2511.08544](https://arxiv.org/abs/2511.08544)
- **LeJEPA loss**:
  - Uses DINO-style V_g global and V_l local views.
  - The "prediction" loss makes all views predict the global views, which reduces to ‖μ_n − z_{n,v′}‖² with μ_n the mean of the global-view embeddings.
  - Total loss = (1−λ)·L_pred + λ·SIGReg (my reading of the garbled PDF extraction, which shows λ weighting SIGReg averaged over views). Recommended λ = 0.05.
  - The paper says it has a single trade-off hyperparameter and needs about 50 lines of code.
  
  **[paper]** — [arXiv:2511.08544](https://arxiv.org/abs/2511.08544)
- **LeJEPA heuristics removed**:
  - "we can remove both the predictor and teacher-student architecture without suffering from collapse."
  - A teacher-student (SWA) setup "does provide a small performance boost for ViT models… it is not necessary to prevent collapse."
  - Without SIGReg, removing these components "produces collapsed encoders… at chance-level."
  
  **[paper]** — [arXiv:2511.08544](https://arxiv.org/abs/2511.08544)
- **LeJEPA relation to VICReg**: with the degenerate test T = mean² + (std−1)², SIGReg "recovers the VICReg SSL method in the limit of large number of slices," enforcing E[Z]=0 and Cov(Z)=I. The authors "strongly advocate against such a setting as it would lead to shortcut solutions." Exact Epps–Pulley integration per slice recovers kernel MMD. **[paper]** — [arXiv:2511.08544](https://arxiv.org/abs/2511.08544)
- **LeJEPA empirical claims**:
  - 79% ImageNet-1k linear probe with ViT-H/14.
  - Coverage of "10+ datasets, 60+ architectures."
  - Stability across hyperparameters, architectures and domains.
  - In-domain pretraining on Galaxy10 and Food101 "outperforms DINOv2-based transfer learning."
  
  **[paper]** — [arXiv:2511.08544](https://arxiv.org/abs/2511.08544)
- **SALT (Li, Huang, Li, Malach, Susskind, Thilak, Littwin; 29 Sep 2025)** removes EMA differently:
  1. Train a teacher by pixel reconstruction under V-JEPA masking.
  2. Freeze it, then train a student to predict the teacher's latents.
  
  Claims:
  - The method "obviates the need for both the EMA update and the stop-gradient."
  - Students beat V-JEPA 2 encoders under frozen evaluation and dominate the accuracy-FLOPs Pareto frontier.
  - "student quality is remarkably robust to teacher quality."
  
  **[paper]** — [arXiv:2509.24317](https://arxiv.org/abs/2509.24317)

### Inferences
- LeJEPA's default recipe has no separate predictor network and uses multi-crop invariance (views predict the global-view mean). It is therefore closer to a regularized joint-embedding (VICReg/DINO-style) method than to the I-JEPA masked-latent-prediction template, despite the name. Treat "LeJEPA vs I-JEPA" comparisons with this in mind. **[commentary, based on the paper's Eq. 5–7 and Table 4]**
- The Theorem 1 optimality result concerns k-NN/kernel probe bias under a covariance constraint, plus linear-probe bias and variance (Lemmas 1–2). "Isotropic Gaussian is optimal" is therefore a statement about generic downstream probes, not about any particular task. **[commentary]**
- SALT and LeJEPA (both 2025) independently suggest that EMA self-distillation is not essential to JEPA's benefits. Its role is collapse prevention, which other mechanisms can supply. **[commentary]**

### Gaps
- No independent replication of LeJEPA's claims at scale was found in this pass. The authors' 79% ViT-H/14 linear probe is below the best EMA-based methods such as DINOv2, so "heuristics-free" comes with a performance gap at the top end. This is inferred, not directly compared in a source I verified.

## 4. Theory of what JEPAs learn: latent prediction vs reconstruction

### Takeaway
Several independent analyses (2022–2026) converge on one explanation for latent prediction's semantic advantage. Reconstruction spends capacity on high-variance input subspaces that are often uninformative for perception. JEPA-style latent prediction instead prioritizes "influential," predictive, low-noise features, provided the encoder is deep. It also needs a weaker condition on how augmentations or masks align with irrelevant features. Recent 2026 work extends the theory to generalization bounds for world models, to identifiability of causal latents, and to cross-modal representation convergence.

### Cited Findings
- **Balestriero & LeCun, "Learning by Reconstruction Produces Uninformative Features for Perception" (17 Feb 2024)**:
  - Reconstruction "allocates a model's capacity towards a subspace of the data explaining the observed variance — a subspace with uninformative features" for perception.
  - TinyImageNet projected onto the top subspace explaining 90% of pixel variance gives 45% test accuracy. The bottom subspace with only 20% of the variance gives 55%.
  - Perceptual features are "learned last," which explains MAE's long training.
  - Masking can help, but additive Gaussian noise does not.
  
  **[paper]** — [arXiv:2402.11337](https://arxiv.org/abs/2402.11337)
- **Littwin et al., "How JEPA Avoids Noisy Features: The Implicit Bias of Deep Linear Self Distillation Networks" (3 Jul 2024; Apple)**:
  - Setup: deep linear encoders, JEPA with StopGrad vs MAE. Covariances are simultaneously diagonalizable, with λ_i the feature covariance and ρ_i the regression coefficient.
  - Under small initialization, both objectives learn greedily, feature by feature. MAE orders learning by λ (covariance). JEPA orders it by ρ (influence), and "complete inversion of the learning order" is possible.
  - Fixed points (Cor. 4.3): w̄_MAE(∞,L)=ρ^{L/(L+1)} and w̄_JEPA(∞,L)=ρ^L. With depth, "JEPA will suppress the encoding of noisier directions with a lower regression coefficient," and at large depth the encoder becomes nearly low-rank.
  - The bias "takes hold only when the encoder is deep and diminishes substantially when the encoder is shallow." A 1-layer JEPA matches an infinite-depth MAE.
  
  **[paper]** — [arXiv:2407.03475](https://arxiv.org/abs/2407.03475)
- **Littwin et al., self-stated limitations**:
  - Results hold only for deep linear MLPs with restricted initialization and simultaneously diagonalizable Σ_yx and Σ_xx. "We expect data distributions of interest to significantly deviate from this assumption."
  - Generalization "to fully practical scenarios yet remains unexplored."
  - They note the same bias "may shed light on JEPAs vulnerability to spurious or slow features."
  
  **[paper]** — [arXiv:2407.03475](https://arxiv.org/abs/2407.03475)
- **Van Assel, Ibrahim, Biancalani, Regev, Balestriero, "Joint Embedding vs Reconstruction: Provable Benefits of Latent Space Prediction" (18 May 2025, v2 Oct 2025)**:
  - Closed-form solutions for both paradigms.
  - Unlike supervised learning, both SSL paradigms "require a minimal alignment between augmentations and irrelevant features" for asymptotic optimality.
  - When irrelevant features have large magnitude, "joint embedding methods are preferable because they impose a strictly weaker alignment condition."
  
  **[paper]** — [arXiv:2505.12477](https://arxiv.org/abs/2505.12477)
- **V-JEPA's argument via the L1 optimum**: with an optimal predictor, encoder gradients follow ∇MAD(Y | E(x)), meaning the conditional median deviation of targets. This is an information-capture argument for why the latent objective is not trivially collapsible when the predictor stays near-optimal. **[paper]** — [arXiv:2404.08471](https://arxiv.org/abs/2404.08471)
- **Cui, Zhang, Wen, Cheng, Wang, "A Generalization Theory for JEPA-Based World Models" (25 Jun 2026, v2 29 Sep 2026)**:
  - JEPA pretraining is equivalent to "low-rank factorization of an action-conditioned co-occurrence matrix," via conditional spectral graph learning.
  - They derive a finite-sample bound linking pretraining error to planning regret, with an "approximation-sample error trade-off governed by latent dimensionality."
  - Latent-level prediction is "more robust under unpredictable observations."
  
  **[paper abstract]** — [arXiv:2606.27014](https://arxiv.org/abs/2606.27014)
- **Liu, Huang, Shi, "I Act Therefore I Am: When Is JEPA's Action-Conditioning Enough to Learn Causal Mechanisms?" (25 Sep 2026)**:
  - "accurate prediction does not, in general, necessarily imply recovery of underlying causal states."
  - They give identifiability up to component-wise invertible transforms and permutation, under "sufficient action-induced variation."
  - They propose an action-modulated JEPA (A-JEPA).
  
  **[paper abstract]** — [arXiv:2609.31161](https://arxiv.org/abs/2609.31161)
- **Balestriero & LeCun, "Proving and Improving the Platonic Representation Hypothesis with JEPAs" (29 Oct 2026)**:
  - A "Platonic Representation Theorem": JEPAs trained separately on any modalities learn the same representation "up to one rotation" when positive pairs are two observations of one scene ("good views").
  - "next-token prediction is a JEPA with bad views."
  - Good views need 42× fewer samples for the same alignment.
  - A 109M text JEPA aligns with DINOv2 and CLIP image encoders better than LLMs up to 72B.
  
  **[paper abstract; recent, not independently replicated]** — [arXiv:2610.39302](https://arxiv.org/abs/2610.39302)
- **Connection to energy-based models and non-contrastive SSL**: Littwin et al. explicitly classify I-JEPA, V-JEPA, BYOL, data2vec and SimSiam as "non-contrastive self-distillation methods" that use StopGrad. I-JEPA casts both JEPA and generative methods as EBMs. — [arXiv:2407.03475](https://arxiv.org/abs/2407.03475); [arXiv:2301.08243](https://arxiv.org/abs/2301.08243)

### Inferences
- These results form a consistent story:
  - Reconstruction prioritizes high-variance features (Balestriero & LeCun 2024; MAE's ordering by λ in Littwin et al.).
  - Latent prediction with deep encoders prioritizes predictive, low-noise features (ordering by ρ).
  - Joint embedding tolerates large-magnitude nuisance features better (Van Assel et al.).
  
  All of these rest on linear or closed-form toy models. Empirical support comes mainly from ablations such as I-JEPA Table 7 (66.9 vs 40.7) and V-JEPA's feature-vs-pixel tables. **[commentary]**
- The same "prefer predictable/influential features" bias is double-edged. It is also the mechanism behind slow-feature and fixed-noise failures (Section 5). **[commentary]**

### Gaps
- I found no theory covering non-linear transformers with EMA that rigorously explains I-JEPA/V-JEPA collapse avoidance. BYOL-style analyses (Tian et al. 2021) remain the main reference, and V-JEPA calls its own argument a "hypothesis."
- I did not verify a "Klindt et al., 2026" JEPA-identifiability result; it appeared only in search snippets.

## 5. Known limitations and criticisms

### Takeaway
The main critiques fall into five groups:
1. Reliance on EMA/stop-gradient heuristics that are poorly understood, couple teacher and student, and make the training loss uninformative for model selection.
2. A recipe of many interacting hyperparameters: EMA schedule, masks, predictor depth.
3. A bias toward slow or fixed features that can be hijacked by static noise or distractors.
4. Deterministic point prediction that fails when targets are multimodal, notably in text.
5. Evaluation dominated by frozen linear or attentive probes rather than end tasks.

### Cited Findings
- **Heuristics and hyperparameters**: LeJEPA calls anti-collapse design "a game of Whac-A-Mole" built from "under-specified safeguards." It contrasts its "single trade-off hyperparameter" and "no hyper-parameter schedulers" with existing recipes. **[paper; authors' framing]** — [arXiv:2511.08544](https://arxiv.org/abs/2511.08544)
- **EMA complicates model selection**: "While EMA prevents representation collapse, it complicates scalable model selection and couples teacher and student architectures." SALT's student loss instead "correlates strongly with downstream accuracy… in contrast to EMA-based methods that require proxy heuristics for model selection." **[paper]** — [arXiv:2509.24317](https://arxiv.org/abs/2509.24317)
- **EMA alone may not prevent collapse**: C-JEPA (Oct 2024) claims EMA in I-JEPA is ineffective "in preventing entire collapse." **[paper claim]** — [arXiv:2410.19560](https://arxiv.org/abs/2410.19560)
- **The masking design is itself a hand-tuned prior**: I-JEPA reports that target-block scale, context informativeness and predictor depth all materially affect results. Its abstract calls masking "a core design choice." **[paper]** — [arXiv:2301.08243](https://arxiv.org/abs/2301.08243)
- **Slow features and fixed noise (Sobal et al., 20 Nov 2022, with LeCun)**: in a moving-dot environment, JEPAs trained with VICReg or SimCLR "perform on par or better than reconstruction when distractor noise changes every time step, but fail when the noise is fixed." The authors give a theoretical explanation and call this "an important limitation." **[paper]** — [arXiv:2211.10831](https://arxiv.org/abs/2211.10831)
- **Gulati & Nemenman (5 Jun 2026, v2 4 Dec 2026)**:
  - With slowly varying, trajectory-constant noise, "contrastive predictive objectives preferentially encode these features instead of the true latent variables."
  - Performance "does not improve even as the number and duration of training trajectories increase."
  - They attribute this to negatives sampled across trajectories, and fix it with within-trajectory negatives.
  
  **[paper]** — [arXiv:2606.07770](https://arxiv.org/abs/2606.07770)
- **MotionJEPA (Karmann et al., incl. Balestriero; 20 Sep 2026)**: "standard JEPA training exhibits a strong inductive bias towards slow features, causing feature suppression and the collapse of latent representation." They propose the DISReg regularizer and report better planning under static-background distractors. **[paper]** — [arXiv:2609.23881](https://arxiv.org/abs/2609.23881)
- **Point prediction fails on multimodal targets (text)**: Dinh & Vo (26 Jul 2026) formalize "predictability, non-collapse, and low conditional variance." Masked text admits multiple completions whose representations "need not share a coherent center," which causes "centroid degeneracy and collapse pressure." Matched I-JEPA vs T-JEPA experiments show effective-rank degeneration and cosine collapse in text. **[paper abstract]** — [arXiv:2607.23531](https://arxiv.org/abs/2607.23531)
- **Counterpoint on text**: LLM-JEPA (Huang, LeCun, Balestriero; 11 Sep 2025) reports JEPA-style objectives for LLM finetuning and pretraining outperforming standard objectives "by a significant margin" on NL-RX, GSM8K, Spider and RottenTomatoes. It notes "the lack of JEPA-style LLM is a testimony of the challenge in designing such objectives for language." **[paper]** — [arXiv:2509.14252](https://arxiv.org/abs/2509.14252)
- **Probe-centric evaluation**:
  - V-JEPA evaluates "using a frozen backbone with an attentive probe" and claims superiority mainly under frozen evaluation. It is only "competitive with pixel prediction under full fine-tuning."
  - I-JEPA's headline comparisons are linear probes and low-shot evaluations.
  - LeJEPA uses frozen linear probes and its theory targets probe risk.
  
  **[paper]** — [arXiv:2404.08471](https://arxiv.org/abs/2404.08471); [arXiv:2301.08243](https://arxiv.org/abs/2301.08243); [arXiv:2511.08544](https://arxiv.org/abs/2511.08544)
- **Prediction is not causal understanding**: "accurate prediction does not, in general, necessarily imply recovery of underlying causal states." **[paper]** — [arXiv:2609.31161](https://arxiv.org/abs/2609.31161)
- **Theory–practice gap**: Littwin et al. state their assumptions (linear, simultaneously diagonalizable) likely "significantly deviate" from real data. **[paper]** — [arXiv:2407.03475](https://arxiv.org/abs/2407.03475)

### Inferences
- The shared root of several criticisms is that a deterministic latent regression objective, collapse-protected by heuristics, rewards whatever is most predictable. In images this tends to be semantic content. Elsewhere it can be static noise (slow features), or nothing coherent at all (multimodal text targets). LeCun's 2022 proposal anticipated the multimodal case through the latent variable z with information regularization, a component that mainstream JEPAs have not implemented. **[commentary]**
- Because evaluation is mostly frozen probing, and LeJEPA's own optimality theory is about probe risk, the field's evidence that JEPAs learn better "world models" for control rests on a few demonstrations: V-JEPA 2-AC and the 2026 world-model papers. **[commentary]**

### Gaps
- I found no OpenReview reviews (the host was blocked) and no Meta AI blog content in this pass, so reviewer-level criticisms are not captured.
- I found no systematic hyperparameter-sensitivity study of I-JEPA or V-JEPA beyond the papers' own ablations, and LeJEPA's stability claims are relative to its own baselines.
- I found no independent evaluation of LeJEPA, LLM-JEPA or the Platonic-representation claims.
