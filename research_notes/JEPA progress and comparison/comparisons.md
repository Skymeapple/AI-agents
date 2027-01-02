# JEPA vs competing approaches to self-supervised representation learning and world modeling (as of Dec 2026)

Notes compiled 2026-12-14. Numbers marked "paper-reported" come from the authors' own tables, fetched from arXiv HTML during this session. Most head-to-head numbers are from Meta FAIR papers (the JEPA authors' group), so they are not independent. Independent evidence is collected separately in the last section.

A note on dates: several arXiv HTML pages carry a metadata date of "August 24, 2026", which looks like a rendering artifact. The dates below are the arXiv v1 submission stamps.

Mechanism descriptions for the non-JEPA baselines (SimCLR, MoCo, BYOL, etc.) are standard summaries, linked to the canonical arXiv abstract pages. I did not re-fetch those pages in this session, so the writer should treat them as background, not as verified quotes.

---

## Q1. JEPA vs reconstruction/generative SSL (MAE, VideoMAE/v2, BEiT, data2vec, iGPT)

### Takeaway
I-JEPA predicts in representation space instead of reconstructing pixels. On ImageNet-1K linear probe it beat MAE at equal or larger size (ViT-H/14: 79.3 vs 77.2 top-1) while using fewer epochs (300 vs 1600) and, by the authors' account, over 10x less pretraining compute. MAE still matched or won on low-level tasks (Clevr counting). V-JEPA shows the same pattern on video: in frozen evaluation it clearly beats VideoMAE, VideoMAEv2, OmniMAE and Hiera (especially on SSv2 and in low-label regimes), while under full fine-tuning the gap is small and Hiera-L is best on K400.

### Cited Findings

**Mechanism and objective**
- I-JEPA (Assran et al., arXiv 2301.08243, v1 19 Jan 2023). From a single context block, the model predicts the *representations* of several target blocks in the same image. The loss is computed in representation space and is non-generative. It uses no hand-crafted view augmentations. — [I-JEPA, arXiv HTML](https://arxiv.org/html/2301.08243)
- MAE reconstructs masked patches in pixel space. I-JEPA instead predicts abstract targets, the encoder's embeddings of the target block. — [I-JEPA](https://arxiv.org/html/2301.08243); [MAE, arXiv 2111.06377](https://arxiv.org/abs/2111.06377)
- **data2vec vs I-JEPA.** The I-JEPA paper calls data2vec "closest to this work". data2vec also predicts the representations of masked/missing patches, using a target encoder that is an EMA (exponential moving average) of the student. According to the I-JEPA authors, the main differences are:
  - I-JEPA's **multi-block masking**: large, semantic target blocks and a single, spatially distributed context block.
  - I-JEPA's markedly better compute efficiency.

  Other differences, from the data2vec design (background, not re-fetched): data2vec regresses averaged top-K layer outputs of the teacher; it feeds mask tokens into the student encoder, whereas I-JEPA uses a separate narrow predictor; and it was designed modality-agnostic (speech, vision, text). — [I-JEPA](https://arxiv.org/html/2301.08243); [data2vec, arXiv 2202.03555](https://arxiv.org/abs/2202.03555)
- BEiT predicts discrete visual tokens from a dVAE tokenizer for masked patches. iGPT autoregressively predicts pixels. Both are generative or reconstruction-style targets in input or token space (background). — [BEiT, arXiv 2106.08254](https://arxiv.org/abs/2106.08254); [iGPT, OpenAI/ICML 2020](https://proceedings.mlr.press/v119/chen20s.html)

**Collapse handling**
- I-JEPA prevents collapse with an asymmetric context/target encoder design. The target encoder is an EMA of the context encoder, which the paper calls essential for training joint-embedding ViTs. MAE and pixel-reconstruction methods have no collapse problem, because the target is the fixed input. — [I-JEPA](https://arxiv.org/html/2301.08243)
- LeJEPA (Balestriero & LeCun, arXiv 2511.08544, Nov 2025) replaces the EMA/stop-gradient heuristics with SIGReg, a regularizer that pushes embeddings toward an isotropic Gaussian. The paper reports one trade-off hyperparameter, about 50 lines of code, and 79% ImageNet-1K linear accuracy with a frozen ViT-H/14 pretrained on IN-1K. It claims stability across more than 60 architectures and more than 10 datasets. — [LeJEPA](https://arxiv.org/abs/2511.08544)

**Compute (I-JEPA vs MAE/iBOT)**
- I-JEPA ViT-H/14 pretraining took "less than 1200 GPU hours", using 16 A100s for under 72 hours. The authors report this as over 2.5x faster than a ViT-S/16 trained with iBOT and over 10x more efficient than a ViT-H/14 trained with MAE (paper-reported, Jan 2023). — [I-JEPA](https://arxiv.org/html/2301.08243)

**ImageNet-1K linear probe (I-JEPA paper, Table 1, Jan 2023)**

| Method | Architecture | Epochs | Top-1 (%) |
|---|---|---|---|
| MAE | ViT-B/16 | 1600 | 68.0 |
| MAE | ViT-L/16 | 1600 | 76.0 |
| MAE | ViT-H/14 | 1600 | 77.2 |
| data2vec | ViT-L/16 | 1600 | 77.3 |
| CAE | ViT-L/16 | 1600 | 78.1 |
| I-JEPA | ViT-B/16 | 600 | 72.9 |
| I-JEPA | ViT-L/16 | 600 | 77.5 |
| I-JEPA | ViT-H/14 | 300 | 79.3 |
| I-JEPA | ViT-H/16 at 448px | 300 | 81.1 |
| With augmentations: iBOT | ViT-L/16 | — | 81.0 |
| With augmentations: DINO | ViT-B/8 | — | 80.1 |

Source: [I-JEPA](https://arxiv.org/html/2301.08243)

**Other I-JEPA paper results (Jan 2023)**
- ImageNet 1% labels:
  - I-JEPA ViT-H/14: 73.3. MAE ViT-H/14: 71.5. data2vec ViT-L: 73.3. I-JEPA ViT-H/16 at 448px: 77.3.
  - MSN ViT-B/4, which uses augmentations: 75.7.

  — [I-JEPA](https://arxiv.org/html/2301.08243)
- Linear transfer, CIFAR100 / Places205 / iNat18:
  - I-JEPA ViT-H: 87.5 / 58.4 / 47.6
  - MAE ViT-H: 77.3 / 55.0 / 32.9
  - data2vec ViT-L: 81.6 / 54.6 / 28.1
  - DINO ViT-B/8: 84.9 / 57.9 / 55.9
  - iBOT ViT-L: 88.3 / 60.4 / 57.3
  - The augmentation-based methods (DINO, iBOT) remain clearly better on iNat18.

  — [I-JEPA](https://arxiv.org/html/2301.08243)
- Low-level tasks, Clevr Count / Dist: MAE ViT-H 90.5 / 72.4, I-JEPA ViT-H 86.7 / 72.4. MAE wins on counting and ties on distance. — [I-JEPA](https://arxiv.org/html/2301.08243)

**V-JEPA vs VideoMAE / VideoMAEv2 / OmniMAE / Hiera (V-JEPA paper, arXiv 2404.08471, 15 Feb 2024)**

Frozen attentive probe, Table 6:

| Model | Architecture | K400 | SSv2 | AVA | IN1K | Places205 | iNat21 |
|---|---|---|---|---|---|---|---|
| V-JEPA | ViT-L/16 | 80.8 | 69.5 | 25.6 | 74.8 | 60.3 | 67.8 |
| V-JEPA | ViT-H/16 | 82.0 | 71.4 | 25.8 | 75.9 | 61.7 | 67.9 |
| V-JEPA | ViT-H/16 at 384px | 81.9 | 72.2 | 25.0 | 77.4 | 62.8 | 72.6 |
| VideoMAE | ViT-H/16 | 79.8 | 66.2 | 20.7 | 72.3 | 59.1 | 65.5 |
| VideoMAEv2 | ViT-g/14 | 71.2 | 61.2 | 12.9 | 71.4 | 60.6 | 68.3 |
| OmniMAE | ViT-H/16 | 71.4 | 65.4 | 16.0 | 76.3 | 60.6 | 72.4 |
| Hiera | Hiera-H | 77.0 | 64.7 | 17.5 | 71.4 | 59.5 | 61.7 |
| MVD | ViT-L/16 | 79.4 | 66.5 | 19.7 | 73.3 | 59.4 | 65.7 |

Source: [V-JEPA](https://arxiv.org/html/2404.08471)

Note that OmniMAE ViT-H beats V-JEPA ViT-H on IN1K (76.3 vs 75.9).

- **Pixel vs feature target, same recipe** (ViT-L/16, 90K iterations), K400 / SSv2 / IN1K / K400 fine-tuned:
  - Pixel target: 68.6 / 66.0 / 73.3 / 85.4
  - Feature target: 73.7 / 66.2 / 74.8 / 85.6

  Feature prediction helps most under frozen evaluation (+5.1 on K400) and barely matters after fine-tuning. — [V-JEPA](https://arxiv.org/html/2404.08471)
- **Label efficiency:** going from 287 to 29 labelled examples per class on K400, V-JEPA ViT-H/16 at 384px drops about 12 points (to 68.2). VideoMAE drops about 15.9 and VideoMAEv2 about 30. On SSv2 with 5% of labels: V-JEPA 54.0 vs VideoMAE 41.4. — [V-JEPA](https://arxiv.org/html/2404.08471)
- **Efficiency:**
  - Samples seen: V-JEPA ViT-L used 270M samples (90K iterations), VideoMAE 410M, Hiera-L 770M, OmniMAE 2400M.
  - Wall-clock: the authors report roughly a 2x speed-up over pixel-prediction models of similar size.

  — [V-JEPA](https://arxiv.org/html/2404.08471)
- **Fine-tuning, where the gap closes:**
  - K400-ft / SSv2-ft: V-JEPA ViT-L 85.6 / 75.1 vs VideoMAE ViT-L 85.4 / 74.3.
  - Hiera-L is the best on K400-ft (87.3).

  — [V-JEPA](https://arxiv.org/html/2404.08471)

### Inferences
- Latent-target prediction gives better *frozen, off-the-shelf* features than pixel reconstruction, at much lower compute. Once full fine-tuning is allowed, the advantage largely disappears (V-JEPA's own ablation shows a +0.2 gap on K400-ft). "JEPA beats MAE" is therefore a claim about frozen evaluation and efficiency, not about the ceiling after fine-tuning.
- Pixel and reconstruction methods keep an edge on low-level, pixel-precise attributes (Clevr counting). This is consistent with the JEPA design goal of discarding unpredictable detail.
- data2vec and I-JEPA are close cousins: both predict EMA-teacher latents of masked regions. The practical difference is the masking strategy, the predictor design and the efficiency, not the core principle.

### Gaps
- I did not fetch iGPT or BEiT numbers directly. No recent paper I found runs a controlled head-to-head of iGPT or BEiT against JEPA. Autoregressive pixel models are now mostly of historical interest in this comparison.
- data2vec 2.0 (Dec 2022, efficiency-focused) was not compared in my sources against I-JEPA's GPU-hour figures. The two efficiency claims cannot be reconciled without a common hardware budget.
- MAE's GPU-hour figure is not stated in the I-JEPA text, only the ">10x" ratio.

---

## Q2. JEPA vs contrastive / self-distillation joint-embedding methods and language-supervised CLIP/SigLIP

### Takeaway
On image benchmarks, augmentation-based self-distillation (DINOv2/DINOv3) and language-supervised encoders (SigLIP2, PE) beat JEPA models by a clear margin:
- IN1K attentive probe: DINOv2 86.1 vs V-JEPA 2 ViT-g 84.6 vs V-JEPA ViT-H 80.0.
- Dense tasks: DINOv3 7B ADE20K 55.9 mIoU vs V-JEPA 2 ViT-g 24.4.

JEPAs win decisively on motion-centric video understanding: SSv2 77.3 for V-JEPA 2 vs 50.7 for DINOv2 and 49.9 for SigLIP2. V-JEPA 2.1 (Mar 2026) closes much of the dense-feature gap but still trails DINOv3 on segmentation and tracking.

### Cited Findings

**Mechanism and collapse handling (background; canonical papers)**
- **Contrastive methods** (SimCLR, MoCo) pull augmented views of one image together and push other images apart. Collapse is prevented by the negatives. MoCo uses a momentum encoder plus a queue of negatives. — [SimCLR, arXiv 2002.05709](https://arxiv.org/abs/2002.05709); [MoCo, arXiv 1911.05722](https://arxiv.org/abs/1911.05722)
- **Non-contrastive distillation** (BYOL, SimSiam) uses a predictor head plus stop-gradient, with an EMA teacher in BYOL, and needs no negatives. — [BYOL, arXiv 2006.07733](https://arxiv.org/abs/2006.07733); [SimSiam, arXiv 2011.10566](https://arxiv.org/abs/2011.10566)
- **Information-maximization methods** (Barlow Twins, VICReg) prevent collapse with explicit variance and covariance (redundancy-reduction) regularizers. — [Barlow Twins, arXiv 2103.03230](https://arxiv.org/abs/2103.03230); [VICReg, arXiv 2105.04906](https://arxiv.org/abs/2105.04906)
- **DINO, iBOT and DINOv2** use self-distillation with an EMA teacher and centering/sharpening. iBOT and DINOv2 add a masked-token (MIM) objective in latent space, which is conceptually close to a JEPA loss. — [DINO, arXiv 2104.14294](https://arxiv.org/abs/2104.14294); [iBOT, arXiv 2111.07832](https://arxiv.org/abs/2111.07832); [DINOv2, arXiv 2304.07193](https://arxiv.org/abs/2304.07193)
- **CLIP and SigLIP** align images with captions using contrastive (softmax) or sigmoid losses. — [CLIP, arXiv 2103.00020](https://arxiv.org/abs/2103.00020); [SigLIP, arXiv 2303.15343](https://arxiv.org/abs/2303.15343)
- **The main difference in JEPA:** I-JEPA uses **no hand-crafted view augmentations**. It uses a predictor from context to target in latent space, with an EMA target encoder against collapse. The I-JEPA paper groups DINO, iBOT, SimCLRv2 and MSN under "with view augmentations". — [I-JEPA](https://arxiv.org/html/2301.08243)

**I-JEPA vs augmentation-based methods (Jan 2023)**
- IN-1K linear probe: I-JEPA ViT-H/14 at 448px 81.1 vs iBOT ViT-L 81.0, DINO ViT-B/8 80.1, SimCLRv2 RN152(2x) 79.1. At standard resolution I-JEPA ViT-H/14 scores 79.3. — [I-JEPA](https://arxiv.org/html/2301.08243)
- iNat18 linear transfer: iBOT ViT-L 57.3 and DINO ViT-B/8 55.9 vs I-JEPA ViT-H 47.6. Augmentation-based methods remain clearly better for fine-grained semantics. — [I-JEPA](https://arxiv.org/html/2301.08243)

**V-JEPA (Feb 2024) vs image models under frozen attentive probe**

| Model | K400 | SSv2 | IN1K | iNat21 |
|---|---|---|---|---|
| V-JEPA ViT-H/16 at 384px | 81.9 | 72.2 | 77.4 | 72.6 |
| DINOv2 ViT-g/14 | 83.4 | 50.6 | 86.2 | 88.8 |
| OpenCLIP ViT-G/14 | 81.8 | 34.8 | 85.3 | 83.6 |
| I-JEPA ViT-H/16 at 512px | 79.7 | 50.0 | 84.4 | 85.7 |

Source: [V-JEPA](https://arxiv.org/html/2404.08471)

**V-JEPA 2 (arXiv 2506.09985, 11 Jun 2025), frozen attentive probe, Table 4**

| Model | Avg | SSv2 | Diving-48 | Jester | K400 | COIN | IN1K |
|---|---|---|---|---|---|---|---|
| DINOv2 (1.1B) | 81.1 | 50.7 | 82.5 | 93.4 | 83.6 | 90.7 | 86.1 |
| SigLIP2 (1.2B) | 81.1 | 49.9 | 75.3 | 91.0 | 87.3 | 95.1 | 88.0 |
| PE-core G (1.9B) | 82.3 | 55.4 | 76.9 | 90.0 | 88.5 | 95.3 | 87.6 |
| InternVideo2s2-1B | 87.0 | 69.7 | 86.4 | 97.0 | 89.4 | 93.8 | 85.8 |
| V-JEPA ViT-H | 85.2 | 74.3 | 87.9 | 97.7 | 84.5 | 87.1 | 80.0 |
| V-JEPA 2 ViT-g | 87.5 | 75.3 | 90.1 | 97.7 | 86.6 | 90.7 | 84.6 |
| V-JEPA 2 ViT-g at 384px | 88.2 | 77.3 | 90.2 | 97.8 | 87.3 | 91.1 | 85.1 |

Source: [V-JEPA 2](https://arxiv.org/html/2506.09985)

InternVideo2, PE and SigLIP2 beat V-JEPA 2 on the appearance-heavy K400, COIN and IN1K. V-JEPA 2 leads on the motion-heavy SSv2, Diving-48 and Jester. Literature-cited VideoMAEv2 (1B) scores are SSv2 56.1, K400 82.8 and IN1K 71.4, but these use different probes.

- **V-JEPA 2 as a video-LLM encoder** (controlled, Qwen2-7B, frozen encoder; Table 6), average over 7 video-QA benchmarks:
  - V-JEPA 2 ViT-g/512: 52.3
  - PE ViT-G: 49.1
  - SigLIP2 ViT-g: 48.1
  - DINOv2 ViT-g: 45.7
  - PerceptionTest is the exception: SigLIP2 72.4 vs V-JEPA 2 72.0.

  — [V-JEPA 2](https://arxiv.org/html/2506.09985)
- **8B-scale MLLM** (V-JEPA 2 + Llama 3.1 8B):
  - Average 59.5 vs PLM 8B 56.7, InternVL-2.5 52.1 and Qwen2.5VL 49.7.
  - PLM 8B still wins on TVBench (63.5 vs 60.6) and MVBench (77.1 vs 73.5).

  — [V-JEPA 2](https://arxiv.org/html/2506.09985)

**DINOv3 vs V-JEPA 2 (DINOv3 paper, arXiv 2508.10104, 13 Aug 2025; DINOv3 authors' evaluation)**
- Video classification, Single / TTA:

  | Model | SSv2 | K400 | UCF101 |
  |---|---|---|---|
  | V-JEPA 2 g/16 | 73.8 / 75.4 | 83.3 / 84.3 | 94.0 / 93.8 |
  | DINOv3 7B | 70.1 / 70.8 | 87.8 / 88.2 | 93.5 / 93.5 |
  | PE-core G | 69.0 / 70.4 | 87.9 / 88.8 | — |
  | SigLIP2 | 68.8 / 70.2 | 86.9 / 87.7 | — |

  Note that DINOv3's own SSv2 probe gives DINOv2 67.4, much higher than the 50.7 in the V-JEPA 2 paper. That suggests the evaluation protocol strongly affects SSv2 numbers for image models. — [DINOv3](https://arxiv.org/html/2508.10104v1); compare [V-JEPA 2](https://arxiv.org/html/2506.09985)
- ImageNet linear (DINOv3 Table 7): PE-core G 89.3, SigLIP 2 89.1, DINOv3 7B 88.4, AM-RADIOv2.5 88.0, DINOv2 87.3. No V-JEPA 2 entry. — [DINOv3](https://arxiv.org/html/2508.10104v1)

**V-JEPA 2.1 (arXiv 2603.14482, v1 15 Mar 2026, v3 11 Jun 2026), which addresses dense features**
- **Motivation, as stated by the authors:** V-JEPA 2 feature maps "are noisy and show only fragmented local spatial structure". A ViT-L ablation gave ADE20K 22.2 mIoU and NYUv2 RMSE 0.682. — [V-JEPA 2.1](https://arxiv.org/html/2603.14482)
- **Fixes:**
  - a dense predictive loss on both visible and masked tokens
  - deep supervision across intermediate layers
  - multi-modal image and video tokenizers
  - scaling to ViT-G (2B parameters)

  — [V-JEPA 2.1](https://arxiv.org/abs/2603.14482)
- **Dense frozen probes, Table 8:**

  | Model | NYUv2 RMSE (lower is better) | ADE20K mIoU | Cityscapes mIoU | DAVIS J&F | YT-VOS J&F |
  |---|---|---|---|---|---|
  | DINOv3 7B | 0.309 | 55.9 | 81.1 | 71.1 | 74.1 |
  | DINOv2 1B | 0.372 | 49.5 | 75.6 | 63.9 | 65.6 |
  | SigLIP 2 | 0.494 | 42.7 | — | — | — |
  | V-JEPA 2 ViT-g | 0.642 | 24.4 | 45.9 | 52.5 | 53.7 |
  | V-JEPA 2.1 ViT-G | 0.307 (best) | 47.9 | 73.5 | 69.0 | 72.7 |

  On ADE20K, Cityscapes and VOS, DINOv3, DINOv2 and AM-RADIO all still beat V-JEPA 2.1. — [V-JEPA 2.1](https://arxiv.org/html/2603.14482)
- **Global tasks, Table 9:**
  - V-JEPA 2.1 ViT-G: SSv2 77.7 (best), K400 87.7, IN1K 85.5.
  - K400 is beaten by InternVideo2s2-1B (89.4) and PE-core G (88.5).
  - IN1K is beaten by DINOv3 7B (88.4) and SigLIP2 (88.0).

  — [V-JEPA 2.1](https://arxiv.org/html/2603.14482)

### Inferences
- The split is consistent across papers from both camps:
  - **Augmentation-invariance and language supervision** win on semantic, appearance and dense image tasks.
  - **Latent masked prediction on video** wins on temporal and motion understanding.
- JEPA's "no augmentations" property is a real design advantage for domains where augmentations are not well defined. It costs semantic invariance, which shows up in iNat and IN1K.
- SSv2 comparisons with image models depend heavily on the probe protocol. DINOv2 scores 50.7 under V-JEPA 2's protocol and 67.4 under DINOv3's. The writer should not compare numbers across papers.

### Gaps
- I found no single independent benchmark that runs I-JEPA or V-JEPA 2 alongside SimCLR, MoCo, BYOL, SimSiam, VICReg and Barlow Twins under one protocol. Those classic methods mostly appear only as older baselines in the I-JEPA paper (SimCLRv2 79.1, BYOL in the 1% table).
- DINOv3 vs V-JEPA 2 on robot planning or world modeling was not found.
- VL-JEPA and other 2026 JEPA variants (language-conditioned) were not researched in this pass.

---

## Q3. JEPA (latent) world models vs generative world models (video diffusion, Genie, DreamerV3, TD-MPC2, DINO-WM, LLMs)

### Takeaway
The only quantitative head-to-head in this area is the V-JEPA 2 paper's comparison with NVIDIA Cosmos and Octo for zero-shot Franka pick-and-place. In that comparison:
- V-JEPA 2-AC reached 65-80% pick-and-place success, against 0% for Cosmos and 10-15% for Octo.
- It planned at about 16 s per action, against about 4 min for Cosmos.

DINO-WM, a latent world model on frozen DINOv2 patches, beats DreamerV3, TD-MPC2 and IRIS on harder manipulation tasks but not on simple navigation. The "pixels vs latents" debate is otherwise argued mostly qualitatively.

### Cited Findings

**V-JEPA 2-AC vs Cosmos and Octo**
- **Setup:** V-JEPA 2-AC is a frozen V-JEPA 2 encoder (pretrained on more than 1M hours of video, ViT-g, about 1B parameters) plus a roughly 300M-parameter action-conditioned predictor. The predictor is trained on about 62 hours of unlabelled DROID robot video and plans with image goals by MPC/CEM in latent space. — [V-JEPA 2](https://arxiv.org/html/2506.09985)
- **Zero-shot success rates** (10 trials; V-JEPA 2-AC and Octo averaged over 2 labs, Cosmos in Lab 2 only):

  | Method | Reach | Grasp cup | Grasp box | Pick-and-place cup | Pick-and-place box |
  |---|---|---|---|---|---|
  | V-JEPA 2-AC | 100% | 65% | 25% | 80% | 65% |
  | Octo | 100% | 15% | 0% | 15% | 10% |
  | Cosmos | 80% | 0% | 20% | 0% | 0% |

  — [V-JEPA 2](https://arxiv.org/html/2506.09985)
- **Planning time per action:** Cosmos about 4 minutes (80 samples, 10 iterations); V-JEPA 2-AC about 16 seconds (800 samples, 10 iterations). — [V-JEPA 2](https://arxiv.org/html/2506.09985)
- **Stated limitations of V-JEPA 2-AC:**
  - sensitivity to camera position (rotation error roughly linear across a 35-85 degree range; no calibration used)
  - horizon limited to about 16 s, so long tasks need sub-goals
  - image goals only, with no language goals

  — [V-JEPA 2](https://arxiv.org/html/2506.09985)
- **V-JEPA 2.1** reports a 20-point improvement in real-robot grasping success over V-JEPA 2-AC, and TartanDrive navigation ATE of 5.687. — [V-JEPA 2.1](https://arxiv.org/abs/2603.14482)

**Epic-Kitchens-100 action anticipation (prediction of the future in latent space)**
- Recall@5 for action:
  - V-JEPA 2 ViT-g/384: 39.7
  - previous best PlausiVL (8B): 27.6, a 44% relative improvement
  - V-JEPA 2.1 ViT-G: 40.8

  — [V-JEPA 2](https://arxiv.org/html/2506.09985); [V-JEPA 2.1](https://arxiv.org/html/2603.14482)

**DINO-WM (Zhou, Pan, LeCun, Pinto; arXiv 2411.04983, v1 7 Nov 2024)**
- **Mechanism:** predicts future frozen DINOv2 *patch* features. It is trained offline and plans at test time toward goal features, with no reward and no pixel reconstruction. — [DINO-WM](https://arxiv.org/abs/2411.04983)
- **Planning results, Table 1** (success rate, higher is better; Chamfer distance, lower is better):

  | Model | Maze SR | Wall SR | Reach SR | PushT SR | Rope CD | Granular CD |
  |---|---|---|---|---|---|---|
  | DINO-WM | 0.98 | 0.96 | 0.92 | 0.90 | 0.41 | 0.26 |
  | DreamerV3 | 1.00 | 1.00 | 0.64 | 0.30 | 2.49 | 1.05 |
  | IRIS | 0.74 | 0.04 | 0.18 | 0.32 | 1.11 | 0.37 |
  | TD-MPC2 | 0.00 | 0.00 | 0.00 | 0.00 | 2.52 | 1.21 |

  DreamerV3 wins on Maze and Wall. Note that DreamerV3 and TD-MPC2 are reward-driven RL methods being evaluated in an offline, reward-free, goal-reaching setting, which disadvantages them. — [DINO-WM](https://arxiv.org/html/2411.04983v2)
- **Encoder ablation, PushT success rate:** DINO patch 0.90, DINO CLS 0.44, R3M 0.42, ResNet 0.20. Adding a pixel-decoder loss *reduced* PushT success from 0.92 to 0.80. — [DINO-WM](https://arxiv.org/html/2411.04983v2)
- **Compute and video quality:**
  - CEM planning took 53 s on an A6000 (100 samples x 10 iterations).
  - The authors describe diffusion video models (AVDC) as computationally expensive.
  - DINO-WM decoded rollouts have lower LPIPS than AVDC (PushT 0.007 vs 0.046).

  — [DINO-WM](https://arxiv.org/html/2411.04983v2)

**The pixels vs latent debate**
- **LeCun's position:** generative pixel prediction struggles with high-dimensional, uncertain sensory input and is a poor basis for recognition or planning. He made this critique of OpenAI's Sora in February 2024. Coverage is secondary. — [The Decoder](https://the-decoder.com/metas-chief-ai-researcher-says-openais-world-simulator-sora-is-a-dead-end/); [Futurism](https://futurism.com/the-byte/openai-video-ai-doomed-meta-scientist)
- **The counter-view in commentary:** pixel-space generators (Genie 3: real-time, action-conditioned, about 24 fps, with reported object permanence) create practical value, for example simulation tooling, even without explicit planning-oriented latents. These claims come from secondary sources, not verified primary data. — [VentureBeat](https://venturebeat.com/technology/three-ways-ai-is-learning-to-understand-the-physical-world); [Medium (secondary)](https://medium.com/@mjgmario/latent-space-models-in-ai-jepa-latent-world-models-1ac07f2f95c3)

### Inferences
- The Cosmos comparison is favourable to JEPA but narrow:
  - It covers a single lab for Cosmos, 10 trials per task, and setups chosen by the authors.
  - Cosmos was used as a pixel-space world model for planning, which it was not primarily optimized for.
  - It shows a **planning-cost** advantage of about 15x (16 s vs 4 min per action) more convincingly than a general capability advantage.
- Both DINO-WM's decoder-loss ablation and V-JEPA's pixel-vs-feature ablation point the same way: pixel-level objectives add little, or hurt, for downstream control and frozen understanding. Generative models remain the only option when the output must be pixels, as in simulation, content or data generation.
- Latent world models are complements to, not substitutes for, generative simulators such as Genie 3, Cosmos and Veo. They target planning efficiency, not rendering fidelity.

### Gaps
- I found no primary, quantitative head-to-head of JEPA against Sora, Veo or Genie 2/3. Those systems have no published planning benchmarks against V-JEPA 2-AC.
- No paper I found compares a JEPA world model against autoregressive LLMs used as world models on the same task, other than the LLM-JEPA training-objective work in Q4.
- I did not fetch TD-MPC2's or DreamerV3's own benchmark tables. Their standard online-RL results (Atari, DMC, Minecraft) do not overlap with JEPA evaluations.

---

## Q4. LLM-JEPA vs standard LLM fine-tuning and pretraining

### Takeaway
LLM-JEPA (Huang, LeCun, Balestriero; arXiv 2509.14252, v1 11 Sep 2025, v2 7 Oct 2025) adds a JEPA loss between two "views" (for example, a natural-language description and its code or regex) on top of next-token prediction. It reports statistically significant gains over standard fine-tuning across Llama, Gemma, OpenELM and OLMo. The gains are large on NL-RX, modest on GSM8K and Spider, and marginal on strong models such as OLMo. The cost is about 2x training compute and a need for naturally paired data.

### Cited Findings
- **NL-RX-SYNTH fine-tuning** (baseline → LLM-JEPA, 5 seeds):

  | Model | Baseline | LLM-JEPA |
  |---|---|---|
  | Llama-3.2-1B | 57.29 ± 5.32 | 71.46 ± 1.34 |
  | Gemma-2-2B | 33.65 | 43.12 |
  | OpenELM-1.1B | 12.07 | 25.40 |
  | OLMo-2-1B | 87.09 | 87.52 |
  | Llama-3.1-8B | 35.77 ± 6.60 | 63.57 ± 16.81 (high variance) |

  — [LLM-JEPA](https://arxiv.org/html/2509.14252)
- **Llama-3.2-1B on other tasks** (baseline → LLM-JEPA):

  | Task | Baseline | LLM-JEPA |
  |---|---|---|
  | NL-RX-TURK | 22.49 | 30.94 |
  | GSM8K | 32.36 | 36.36 |
  | Spider | 47.52 | 50.55 |
  | NQ-Open | 20.12 | 21.59 |
  | HellaSwag | 69.40 | 70.51 |

  — [LLM-JEPA](https://arxiv.org/html/2509.14252)
- **Reasoning models on GSM8K:** Qwen3-1.7B 44.32 → 45.00; DeepSeek-R1-Distill-1.5B 13.87 → 15.04. — [LLM-JEPA](https://arxiv.org/html/2509.14252)
- **Pretraining (preliminary):**
  - Llama-3.2-1B from scratch on NL-RX-SYNTH: 54.38 → 60.59.
  - Paraphrase pretraining, then standard fine-tuning: Rotten Tomatoes 56.57 → 57.76; Yelp 26.46 → 27.15.

  — [LLM-JEPA](https://arxiv.org/html/2509.14252)
- **Costs and limitations, as stated by the authors:**
  - training compute is about 2x, reduced to (2 − α)x with loss dropout (for example, 1.5x at α = 0.5); inference cost is unchanged
  - two extra hyperparameters (λ, k) with no efficient way to tune them
  - it requires two-view data
  - with the next-token loss removed (γ = 0) the model produces only empty outputs, so JEPA is an auxiliary loss, not a replacement

  — [LLM-JEPA](https://arxiv.org/html/2509.14252)

### Inferences
- LLM-JEPA is a regularizer on top of autoregressive training, not an alternative to it. The evidence comes from small models (1B-8B) on narrow paired-view tasks. Whether it holds at frontier scale or for general pretraining is untested in the sources found.

### Gaps
- I found no independent replication of LLM-JEPA, and no compute-matched comparison (for example, the baseline given 2x the training steps). That control matters, because LLM-JEPA doubles training compute.

---

## Q5. Independent evaluations, critiques and scaling evidence

### Takeaway
Independent and adversarial evidence is thinner than the JEPA authors' own results, and it is mixed:
- Meta's own IntPhys 2 benchmark puts V-JEPA and V-JEPA 2 near chance on intuitive physics, even though V-JEPA reached 98% on the original IntPhys.
- DINOv3's authors find V-JEPA 2 worse than DINOv3 on K400 but better on SSv2.
- V-JEPA 2.1's authors concede that V-JEPA 2 dense features were poor.
- Domain studies (medical imaging, action analysis) find JEPA better for globally structured signals and DINO-style methods better for fine-grained local detail.

Scaling evidence (V-JEPA → V-JEPA 2 → 2.1, 300M → 1B → 2B parameters, plus data scaling to more than 1M hours) is positive on video tasks, but all of it comes from Meta.

### Cited Findings
- **IntPhys 2** (Bordes et al., Meta FAIR, arXiv 2506.09849, June 2025):
  - V-JEPA (+RoPE) and V-JEPA 2 perform "close to chance (50%)" on most subsets.
  - Some permanence and continuity subsets exceed 65%, but the authors caution that the subsets are small.
  - Humans are near-perfect.
  - The original IntPhys is saturated: V-JEPA reported 98% zero-shot accuracy on it.

  — [IntPhys 2](https://arxiv.org/abs/2506.09849); [Intuitive physics from V-JEPA, arXiv 2502.11831](https://arxiv.org/html/2502.11831v1)
- **DINOv3 paper** (Meta, Aug 2025): V-JEPA 2 g/16 loses on K400 (83.3 vs DINOv3 87.8) and wins on SSv2 (73.8 vs 70.1). — [DINOv3](https://arxiv.org/html/2508.10104v1)
- **V-JEPA 2.1 authors:** V-JEPA 2 features "are noisy and show only fragmented local spatial structure", with ADE20K 24.4 mIoU vs DINOv3 55.9. — [V-JEPA 2.1](https://arxiv.org/html/2603.14482)
- **Medical imaging** ("Pretext Matters", arXiv 2603.22649, 23 Mar 2026, UCLA authors): joint-embedding architectures (DINO-style) are better when the signal is spatially localized (histopathology). JEPAs are better when the diagnostic information is globally structured (liver ultrasound). Radiologists and pathologists validated the findings. I could not extract the per-model numbers from the abstract page. — [Pretext Matters](https://arxiv.org/abs/2603.22649)
- **Action analysis** (arXiv 2509.21595, 2025): DINOv3 scores higher on clustering and static pose, but degrades on motion-dependent actions compared with V-JEPA 2. This comes from a search snippet; the full text was not fetched. — [arXiv 2509.21595](https://arxiv.org/abs/2509.21595)
- **I-JEPA's own results** show MAE beating it on Clevr counting (90.5 vs 86.7), and DINO and iBOT beating it on iNat18 (55.9 and 57.3 vs 47.6). — [I-JEPA](https://arxiv.org/html/2301.08243)
- **Scaling, all within Meta:**
  - V-JEPA ViT-H to V-JEPA 2 ViT-g/384: SSv2 74.3 → 77.3, six-task average 85.2 → 88.2.
  - V-JEPA 2.1 ViT-G (2B): SSv2 77.7, EK100 action 40.8.
  - At 1B scale, V-JEPA 2.1 is slightly *below* V-JEPA 2 on EK100 action (38.4 vs 39.7).

  — [V-JEPA 2](https://arxiv.org/html/2506.09985); [V-JEPA 2.1](https://arxiv.org/html/2603.14482)
- **Domain transfer** (JEPADepth, arXiv 2607.26600, 2026): adding a JEPA objective to a DINOv3-based self-supervised depth pipeline improved KITTI results over the same baseline. This is evidence of complementarity rather than replacement. It comes from a search snippet and was not fetched. — [JEPADepth](https://www.alphaxiv.org/abs/2607.26600)

### Inferences
- The strongest critique of JEPA is not the benchmark tables but the physics result. Latent prediction alone has not produced robust intuitive physics: near chance on IntPhys 2, from JEPA's own lab. The benchmarks used to argue for physical understanding (IntPhys v1) were saturated.
- The trend in 2025-2026 is convergence, not winner-take-all:
  - JEPAs adopt dense and deep supervision (V-JEPA 2.1).
  - DINO-style and JEPA objectives get combined (JEPADepth).
  - World models use frozen DINO features (DINO-WM).
- Scaling evidence for JEPA exists, but it is single-lab and modest, with roughly +3 points on SSv2 per generation. There is no published scaling law comparable to those for LLMs or DINOv3's 7B data curation.

### Gaps
- I found no third-party leaderboard, such as a standardized frozen-probe suite, that includes V-JEPA 2 or 2.1 alongside DINOv3, SigLIP2 and PE under one protocol.
- I did not find a published compute (GPU-hour) comparison for V-JEPA 2 vs DINOv3 or vs InternVideo2.
- Developments after mid-2026 (for example, any V-JEPA 3 or independent robot-planning replications of V-JEPA 2-AC) were not found in this search pass. The writer should treat "as of Dec 2026" coverage as possibly incomplete for H2 2026.
