# Applications of JEPA (Joint-Embedding Predictive Architecture) Across Domains

Current as of 2026-12-14. Method notes: the arXiv API (export.arxiv.org) timed out from this environment. Abstracts were pulled from arxiv.org/abs pages, and full-text tables from arxiv.org/html. The papers were found through the curated list [awesome-jepa](https://github.com/AbdelStark/awesome-jepa) and web search. Almost every figure below is self-reported by the authors, and I found no independent replications unless one is noted. "Maturity" uses three levels: research demo, open-weights release, and deployed/commercial.

## Robotics and planning (V-JEPA 2-AC, JEPA world models for control and RL, comparison with DINO-WM)

### Takeaway
V-JEPA 2-AC (Meta FAIR, June 2025) is the main JEPA robotics result. It does zero-shot pick-and-place on Franka arms in two labs, with 65–80% success on pick-and-place and about 16 s of planning per action on one RTX 4090. That is far faster than a Cosmos video-diffusion world model at about 4 min per action. Later JEPA world-model work (JEPA-WMs, HWM, LeWM, C-JEPA, VLA-JEPA) adds modest gains over DINO-WM and V-JEPA 2-AC, plus large planning-speed gains. Absolute success rates are still low on realistic benchmarks (25–48% on Robocasa and DROID). All of this is research-demo maturity.

### Cited Findings
**V-JEPA 2-AC (Assran et al., arXiv 2506.09985, June 2025)**
- **Training:** a ~300M-parameter action-conditioned predictor on top of a frozen ViT-g V-JEPA 2 encoder, post-trained on about 62 hours of unlabeled DROID robot video. Footnote context cites 23k DROID trajectories, while the Octo baseline used Open-X data with over 1M trajectories — [arXiv HTML](https://arxiv.org/html/2506.09985v1)
- **Deployment and planning:** deployed zero-shot on Franka arms in two labs, with no data collected in those environments. Planning is model-predictive control with the cross-entropy method (CEM) against goal-image embeddings. Each action is limited to an L1 ball of radius 0.075 (about 13 cm of end-effector motion) — [arXiv HTML](https://arxiv.org/html/2506.09985v1); [arXiv abs](https://arxiv.org/abs/2506.09985)
- **Success rates (10 trials per task, average of Lab 1 and Lab 2):**

  | Task | V-JEPA 2-AC | Octo (behaviour-cloned VLA) |
  |---|---|---|
  | Reach | 100% | 100% |
  | Grasp, cup | 65% | 15% |
  | Grasp, box | 25% | 0% |
  | Reach with object, cup | 75% | 15% |
  | Reach with object, box | 75% | 70% |
  | Pick-and-place, cup | 80% | 15% |
  | Pick-and-place, box | 65% | 10% |

  — [arXiv HTML Table 2](https://arxiv.org/html/2506.09985v1)
- **Comparison with Cosmos (Lab 2):** Cosmos is a 7B latent video-diffusion world model fine-tuned on DROID.

  | Task | Cosmos | V-JEPA 2-AC |
  |---|---|---|
  | Reach | 80% | 100% |
  | Grasp, cup | 0% | 60% |
  | Grasp, box | 20% | 20% |
  | Pick-and-place, cup | 0% | 80% |
  | Pick-and-place, box | 0% | 50% |

  — [arXiv HTML Table 3](https://arxiv.org/html/2506.09985v1)
- **Compute per plan:** V-JEPA 2-AC takes about 16 s per action (CEM with 800 samples, 10 iterations, horizon 1). Cosmos takes about 4 min per action (80 samples, 10 iterations). Both were measured on a single NVIDIA RTX 4090 — [arXiv HTML](https://arxiv.org/html/2506.09985v1)
- **Meta's framing:** Meta's blog gives the pick-and-place headline as "65%–80% for pick-and-placing new objects in new and unseen environments", which relies on visual subgoals — [Meta AI blog](https://ai.meta.com/blog/v-jepa-2-world-model-benchmarks/)
- **Limitations the authors state:**
  - Results are sensitive to camera position, because action axes are inferred from an uncalibrated monocular camera.
  - Errors accumulate over long-horizon rollouts.
  - Tasks must be given as goal images. Pick-and-place uses image sub-goals, and language goals are left to future work.

  — [arXiv HTML](https://arxiv.org/html/2506.09985v1)

**JEPA world models vs DINO-WM**
- **DINO-WM (Zhou et al., arXiv 2411.04983, Nov 2024):** predicts future frozen DINOv2 patch features and plans by optimising action sequences toward goal features. It is not trained with a JEPA objective, but it is JEPA-like and is the standard baseline for this line of work — [arXiv](https://arxiv.org/abs/2411.04983)
- **"What Drives Success in Physical Planning with JEPA-WMs?" (Terver et al., Meta, arXiv 2512.24497, Dec 2025):** a systematic study of JEPA-style world models. The best recipe beats DINO-WM and V-JEPA 2-AC. Success rates (%):

  | Environment | DINO-WM | V-JEPA 2-AC | JEPA-WM (best recipe) |
  |---|---|---|---|
  | Maze | 81.6 | — | 83.9 |
  | Wall | 64.1 | — | 78.8 |
  | Push-T | 66.0 | — | 70.2 |
  | Metaworld Reach | 44.8 | — | 58.2 |
  | Metaworld Reach-Wall | 35.1 | — | 41.6 |
  | Robocasa Reach | 19.1 | 16.2 | 25.4 |
  | Robocasa Place | 21.7 | 33.1 (best) | 30.7 |
  | DROID | 39.4 | 42.9 | 48.2 |

  — [arXiv HTML](https://arxiv.org/html/2512.24497); [abs](https://arxiv.org/abs/2512.24497)
- **Other findings from the same study:**
  - DINO encoders "clearly outperform" V-JEPA encoders as the frozen backbone for planning, which the authors attribute to DINO's finer object segmentation.
  - CEM with an L2 cost is the best planner overall. Gradient-based planners fail on 2D navigation and on DROID because they get stuck in local minima.
  - Larger encoders and predictors did not help in simulation.

  — [arXiv HTML](https://arxiv.org/html/2512.24497)
- **HWM, Hierarchical Planning with Latent World Models (arXiv 2604.03208, CoRL 2026):**
  - Multi-timescale latent world models trained only on next-latent prediction.
  - On a real Franka arm, it achieves 70% pick-and-place success from a single goal image, versus 0% for single-level planning.
  - Needs up to 3x less planning compute.

  — [arXiv](https://arxiv.org/abs/2604.03208)
- **LeWorldModel / LeWM (Maes et al., arXiv 2603.19312, Mar 2026):**
  - An end-to-end JEPA trained from pixels with two loss terms, ~15M parameters, trainable on one GPU in a few hours.
  - Plans "up to 48x faster than foundation-model-based world models" while remaining competitive on 2D and 3D control.
  - Its surprise signal detects physically implausible events.

  — [arXiv](https://arxiv.org/abs/2603.19312)
- **C-JEPA, Causal-JEPA (arXiv 2602.11389, ICML 2026):**
  - Masks object-level latents.
  - Improves counterfactual VQA by about 20 points absolute.
  - Matches patch-based world models on control while using 1% of their latent input features.

  — [arXiv](https://arxiv.org/abs/2602.11389)
- **JEPA-Bisim (arXiv 2602.18639, Feb 2026):**
  - Finds that DINO-WM-style JEPAs lose robustness under background changes and distractors ("slow features").
  - Adding a bisimulation encoder improves robustness on PointMaze and PushT with a latent up to 10x smaller than DINO-WM's.

  — [arXiv](https://arxiv.org/abs/2602.18639)
- **Value-guided JEPA planning (Destrade et al., arXiv 2601.00844, Dec 2025):** notes that the ability of standard JEPA world models to support effective planning "remains limited". Shaping embeddings so that distance approximates the goal-conditioned value function significantly improves planning on simple control tasks — [arXiv](https://arxiv.org/abs/2601.00844)
- **ACT-JEPA (arXiv 2501.14622, Jan 2025):** combines imitation learning with JEPA latent-observation prediction. Reports up to 40% better world-model understanding and up to 10% higher task success than the strongest baseline — [arXiv](https://arxiv.org/abs/2501.14622)
- **VLA-JEPA (arXiv 2602.10098, Feb 2026):** JEPA pretraining for vision-language-action policies with leakage-free state prediction. Reports consistent generalisation and robustness gains on LIBERO, LIBERO-Plus, SimplerEnv and real manipulation. The abstract gives no headline numbers — [arXiv](https://arxiv.org/abs/2602.10098)

### Inferences
- The defensible V-JEPA 2-AC claim is "65–80% pick-and-place with image sub-goals, at about 16 s per action, against weak baselines". Octo was not fine-tuned for these labs, and Cosmos was planned with only 80 samples. It is not yet competitive with well-tuned VLA policies on throughput, since 16 s per action is far from real-time.
- Planning-speed claims improve steeply in 2026 work: 48x for LeWM, 3x for HWM, and 1% of features for C-JEPA. These come from smaller, task-specific models, not from the foundation-scale V-JEPA 2.
- Meta's own follow-up study finds DINO features beat V-JEPA features as planning backbones. "JEPA world model" therefore increasingly means a JEPA-style predictor on any frozen self-supervised encoder, not necessarily a JEPA-pretrained encoder.

### Gaps
- No independent, non-Meta replication of the V-JEPA 2-AC Franka numbers was found.
- No head-to-head comparison against fine-tuned modern VLAs (e.g. π0) on identical tasks was found.
- Planning wall-clock times for JEPA-WMs, HWM and LeWM were not extracted in absolute seconds.
- JEPA used inside online model-based RL (Dreamer-style), as opposed to MPC planning, has little coverage. I found no strong benchmark results.

## Video understanding, action anticipation and intuitive physics

### Takeaway
V-JEPA 2 sets strong frozen-backbone results on motion-centric video, including a 44% relative gain on EPIC-Kitchens-100 anticipation. Garrido et al. (2025) show violation-of-expectation physics understanding emerging from V-JEPA, at 98% on IntPhys. That result is benchmark-dependent: V-JEPA reaches only 62–66% on GRASP and InfLevel, and V-JEPA 2 is about 57% (near chance) on the harder IntPhys 2.

### Cited Findings
- **V-JEPA 2 (June 2025), frozen-backbone results:**
  - EPIC-Kitchens-100 action anticipation (recall@5): 39.7 for action, 63.6 for verb and 57.1 for noun. The prior best action score was 27.6 (PlausiVL), described as a 44% relative improvement.
  - Something-Something v2: 77.3 top-1.
  - Diving-48: 90.2.

  — [arXiv HTML](https://arxiv.org/html/2506.09985v1)
- **V-JEPA 2 with an 8B language model (video QA):** PerceptionTest 84.0, TempCompass 76.9, MVP 44.5, TemporalBench 36.7, TOMATO 40.3 — [arXiv HTML](https://arxiv.org/html/2506.09985v1); [arXiv abs](https://arxiv.org/abs/2506.09985)
- **Garrido et al., "Intuitive physics understanding emerges from self-supervised pretraining on natural videos" (Meta FAIR / EHESS, arXiv 2502.11831, Feb 2025):**
  - Zero-shot pairwise surprise accuracy for V-JEPA: 98% on IntPhys (95% CI 95–99%), 66% on GRASP and 62% on InfLevel-lab.
  - Pixel-prediction models (VideoMAEv2) and multimodal LLMs (Qwen2-VL, Gemini 1.5 Pro) were only marginally above randomly initialised networks.

  — [arXiv HTML](https://arxiv.org/html/2502.11831v1); [abs](https://arxiv.org/abs/2502.11831)
- **Garrido et al., ablations and per-property results:**
  - About 128 hours of unique video still gives over 70% on all properties, and a 115M-parameter encoder still exceeds 85%.
  - Training only on SSv2 gives near-chance performance.
  - Results stay near chance for solidity and collision on IntPhys, for color constancy, solidity and collision on GRASP, and for gravity and solidity on InfLevel.
  - Stated limits: clips of 3–4 seconds, no action conditioning, and limited memory.

  — [arXiv HTML](https://arxiv.org/html/2502.11831v1)
- **IntPhys 2 (Meta FAIR, arXiv 2506.09849, June 2025):**

  | Model | Main set | Held-out set |
  |---|---|---|
  | V-JEPA 2-h | 57.5 | 56.4 |
  | V-JEPA-h + RoPE | 53.8 | 54.7 |
  | VideoMAEv2-g | 53.8 | not extracted |
  | Cosmos-4B | 49.4 | not extracted |
  | Gemini 2.5 Flash | 55.6 | not extracted |
  | Humans | 96.4 | 92.4 |

  The authors describe most models as at chance. V-JEPA-h + RoPE reaches about 98.3 on the original IntPhys, which they call saturated. Column mapping was inferred by the fetch tool from the paper text — [arXiv HTML](https://arxiv.org/html/2506.09849v1)
- **LeWM surprise detection:** LeWM's surprise signal also detects physically implausible events — [arXiv](https://arxiv.org/abs/2603.19312)
- **SALT / "Rethinking JEPA" (arXiv 2509.24317, Sep 2025):** a frozen-teacher variant whose students "outperform recently proposed V-JEPA 2 encoders under frozen backbone evaluation" at matched FLOPs. It is a cheaper training recipe, and it was later adopted by US-JEPA for ultrasound — [arXiv](https://arxiv.org/abs/2509.24317)

### Inferences
- "JEPA learns intuitive physics" holds for object permanence, continuity and shape constancy on IntPhys-style stimuli. It does not hold for object interactions (solidity, collision, gravity) or for the harder IntPhys 2. Both Meta papers say so themselves.

### Gaps
- A secondary source reported V-JEPA 2 ViT-L at 96.9 on IntPhys and variant scores of 48–84% on IntPhys 2. I could not verify the primary paper, so those figures are excluded.
- V-JEPA 2.1 (reportedly March 2026) appears only in a low-quality aggregator ([startuphub.ai](https://startuphub.ai/ai-news/ai-figures/2026/figure-yann-lecun-jepa-release-cadence-2026-08-20)). Its results are unverified.

## Domain adaptations: medical, remote sensing, audio, 3D, graphs/molecules, time series, driving, brain signals, language, vision-language

### Takeaway
By late 2026, JEPA has been ported to nearly every modality. The typical result is "matches or beats MAE/contrastive baselines, often with less data or compute". The strongest claims come from:
- echocardiography (EchoJEPA)
- ECG
- fMRI (Brain-JEPA, NeurIPS 2024 spotlight)
- remote-sensing retrieval
- NAVSIM end-to-end driving (Drive-JEPA, ActWorld-JEPA)
- vision-language (VL-JEPA)

Nearly all of these are academic research demos.

### Cited Findings
**Medical imaging and biosignals**
- **EchoJEPA (arXiv 2602.02603, Feb 2026):** trained on 18M echocardiograms from 300K patients. Results with frozen backbones:
  - About 20% better than baselines on LVEF estimation and 17% better on RVSP estimation.
  - 79% view-classification accuracy with 1% of labels, versus 42% for the best baseline trained on 100%.
  - 2% degradation under acoustic perturbations versus 17% for competitors.
  - Zero-shot pediatric performance beats fully fine-tuned baselines.

  — [arXiv](https://arxiv.org/abs/2602.02603)
- **RadJEPA (arXiv 2601.15891; accepted at EMNLP 2026):** I-JEPA adapted to chest X-ray, pretrained on about 840K radiographs without text. It matches or exceeds image-only and image-text baselines for report generation on MIMIC-CXR and IU-Xray — [arXiv](https://arxiv.org/abs/2601.15891)
- **US-JEPA (arXiv 2602.19322, Feb 2026):** ultrasound pretraining with the SALT frozen-teacher objective. Competitive with or better than domain and universal foundation models on UltraBench linear probing — [arXiv](https://arxiv.org/abs/2602.19322)
- **ECG JEPA (Weimann et al., arXiv 2410.13867, Oct 2024):** pretrained on more than 1M ECG records from 10 public databases. Reaches AUC 0.945 on PTB-XL "all statements", beating invariance-based and generative self-supervised methods — [arXiv](https://arxiv.org/abs/2410.13867)
- **Multimodal JEPA for pulmonary nodules (CT + EHR, arXiv 2509.15470, Sep 2025):**
  - Internal cohort AUC: 0.91, versus 0.88 for a multimodal model and 0.73 for imaging-only.
  - External cohort AUC: 0.72, which underperforms imaging-only at 0.75.

  — [arXiv](https://arxiv.org/abs/2509.15470)
- **JEPA-DNA (arXiv 2602.17162, Feb 2026):** continual JEPA training for genomic foundation models. Reports gains on 17 genomic benchmarks and a new state of the art under linear probing — [arXiv](https://arxiv.org/abs/2602.17162)

**Brain signals (fMRI and EEG)**
- **Brain-JEPA (arXiv 2409.19407, NeurIPS 2024 Spotlight):** an fMRI foundation model with Brain Gradient Positioning and spatiotemporal masking. Claims state of the art in demographic prediction, disease diagnosis and prognosis, and trait prediction, and better cross-ethnicity generalisation — [arXiv](https://arxiv.org/abs/2409.19407)
- **EEG-VJEPA (arXiv 2507.03633, Jul 2025):** treats EEG as video. Outperforms the prior state of the art on TUH Abnormal EEG classification. The abstract gives no number — [arXiv](https://arxiv.org/abs/2507.03633)
- **S-JEPA (arXiv 2403.11772, Mar 2024):** an exploratory EEG study on 54 subjects covering motor imagery, ERP and SSVEP. The authors describe the evidence as "preliminary" — [arXiv](https://arxiv.org/abs/2403.11772)

**Remote sensing and Earth observation**
- **AnySat (arXiv 2412.14123, Dec 2024):** a JEPA-based multimodal Earth-observation model. Trained on GeoPlex (5 datasets, 11 sensors). Reports state of the art on GeoPlex and 6 external datasets, covering land cover, tree species, crop type, change detection, and flood, burn-scar and deforestation segmentation — [arXiv](https://arxiv.org/abs/2412.14123)
- **REJEPA (arXiv 2504.03169, Apr 2025):** retrieval accuracy gains over SatMAE, ScaleMAE and similar baselines of +5.1% on BEN-14K S1, +7.4% on BEN-14K S2, +6.0% on FMoW-RGB and +10.1% on FMoW-Sentinel. Uses 40–60% less compute than MAE — [arXiv](https://arxiv.org/abs/2504.03169)
- **CR-JEPA (arXiv 2606.00706, May 2026):** improves BEN-14K S1→S2 retrieval from 61.23% to 75.82% over X-JEPA (WACV 2026) — [arXiv](https://arxiv.org/abs/2606.00706)
- **RS-JEPA (arXiv 2611.14496, Nov 2026):** a Vision Mamba encoder. F1@5 of 72.92, 80.35 and 94.43 on BEN-14K, CBRSIR-VS and DSRSID with a 3.88M-parameter retrieval network — [arXiv](https://arxiv.org/abs/2611.14496)
- **SAR-JEPA (arXiv 2311.15153, Nov 2023):** predicts SAR gradient features. Beats other self-supervised methods on vehicle, ship and aircraft target recognition — [arXiv](https://arxiv.org/abs/2311.15153)

**Audio and speech**
- **A-JEPA (arXiv 2311.15830, Nov 2023):** claims state of the art on several audio and speech classification tasks — [arXiv](https://arxiv.org/abs/2311.15830)
- **Audio-JEPA (arXiv 2507.02915, Jun 2025):** performance comparable to wav2vec 2.0 and data2vec on X-ARES with less than one-fifth of their training data — [arXiv](https://arxiv.org/abs/2507.02915)
- **WavJEPA (arXiv 2509.23238, Sep 2025):** works on raw waveforms. "Substantially outperforms" time-domain audio foundation models. The WavJEPA-Nat variant is robust to noise and reverberation — [arXiv](https://arxiv.org/abs/2509.23238)
- **Riou et al. (ICASSP 2024 workshop, arXiv 2405.08679):** "some effective design choices in the image domain lead to poor performance on audio" — [arXiv](https://arxiv.org/abs/2405.08679)

**Point clouds and 3D**
- **Point-JEPA (arXiv 2404.16432; WACV 2025):** competitive with the state of the art without input-space reconstruction — [arXiv](https://arxiv.org/abs/2404.16432)
- **3D-JEPA (arXiv 2409.15803):** 88.65% on PB_T50_RS with 150 pretraining epochs — [arXiv](https://arxiv.org/abs/2409.15803)
- **CrossJEPA (arXiv 2511.18424, Nov 2025):** linear-probing state of the art at 94.2% on ModelNet40 and 88.3% on ScanObjectNN — [arXiv](https://arxiv.org/abs/2511.18424)

**Graphs and molecules**
- **Graph-JEPA (TMLR; arXiv 2309.16014):** graph classification, regression and distinguishing non-isomorphic graphs — [arXiv](https://arxiv.org/abs/2309.16014)
- **Polymer-graph JEPA (arXiv 2506.18194, Jun 2025):** gains across all tested datasets, especially when labels are very scarce — [arXiv](https://arxiv.org/abs/2506.18194)

**Time series**
- **TS-JEPA (NeurIPS 2024 workshop; arXiv 2509.25449):** "match or surpass" the state of the art on classification and forecasting — [arXiv](https://arxiv.org/abs/2509.25449)
- **LaT-PFN (arXiv 2405.10093):** zero-shot forecasting that beats established baselines — [arXiv](https://arxiv.org/abs/2405.10093)
- **SC-JEPA (SDM 2026; arXiv 2602.04643):** listed elsewhere as MTS-JEPA. Notes that naive JEPA self-distillation on time series is "often unstable and can lead to representation collapse" and adds a soft codebook to fix it — [arXiv](https://arxiv.org/abs/2602.04643)

**Trajectories and autonomous driving**
- **AD-L-JEPA (arXiv 2501.04969, Jan 2025):** LiDAR BEV-embedding pretraining.
  - Uses 1.9–2.7x fewer GPU hours and 2.8–4x less memory than Occupancy-MAE.
  - On ONCE: +1.61 mAP from 100K pretraining frames and +2.98 mAP from 500K frames, better than other methods using 2x more data.

  — [arXiv](https://arxiv.org/abs/2501.04969)
- **Drive-JEPA (arXiv 2601.22032, Jan 2026):** V-JEPA pretrained on driving video plus multimodal trajectory distillation. Reaches 93.3 PDMS on NAVSIM v1 and 87.8 EPDMS on v2 (state of the art at the time) — [arXiv](https://arxiv.org/abs/2601.22032)
- **Auto-JEPA (arXiv 2607.29031, Jul 2026):** reaches 91.3 PDMS on NAVSIM v1 and 89.1 EPDMS on v2 with a frozen visual encoder — [arXiv](https://arxiv.org/abs/2607.29031)
- **ActWorld-JEPA (arXiv 2611.16579, Nov 2026):**
  - 94.1 PDMS on NAVSIM v1. The final selector was calibrated using aggregate navtest feedback, so this may be test-set-informed.
  - 91.6 and 42.7 EPDMS on NAVSIM v2 navtest and navhard.
  - On nuScenes: L2 error of 1.20 m and a collision rate of 0.76%.

  — [arXiv](https://arxiv.org/abs/2611.16579)
- **AD-LiST-JEPA (arXiv 2602.12540):** LiDAR occupancy forecasting. The authors call it "proof of concept" — [arXiv](https://arxiv.org/abs/2602.12540)
- **HanoiWorld (arXiv 2601.01577):** results are on the Highway-Env simulator only — [arXiv](https://arxiv.org/abs/2601.01577)
- **T-JEPA (arXiv 2406.12913):** trajectory similarity on urban and Foursquare datasets — [arXiv](https://arxiv.org/abs/2406.12913)

**Language**
- **LLM-JEPA (Huang, LeCun, Balestriero; arXiv 2509.14252; ICLR 2026):** fine-tuning Llama-3.2-1B, mean of 5 seeds:

  | Dataset | Standard fine-tuning | LLM-JEPA |
  |---|---|---|
  | NL-RX-SYNTH | 57.29 | 71.46 |
  | GSM8K | 32.36 | 36.36 |
  | Spider | 47.52 | 50.55 |

  — [arXiv HTML v2](https://arxiv.org/html/2509.14252v2); [ICLR 2026](https://proceedings.iclr.cc/paper_files/paper/2026/hash/ac818ec2da1c976b267de32f59709c69-Abstract-Conference.html)
- **Semantic Tube Prediction (arXiv 2602.22617, Feb 2026):** a JEPA-style regulariser that matches baseline accuracy with 16x less data on NL-RX-SYNTH — [arXiv](https://arxiv.org/abs/2602.22617)
- **JEPA4Rec (arXiv 2504.10512):** sequential recommendation. Beats the state of the art on 6 datasets — [arXiv](https://arxiv.org/abs/2504.10512)

**Vision-language**
- **VL-JEPA (Meta FAIR et al., arXiv 2512.10942; ICLR 2026):** predicts text embeddings instead of tokens.
  - Beats a token-generating VLM trained on the same encoder and data while using 50% fewer trainable parameters.
  - Beats CLIP, SigLIP2 and Perception Encoder on average zero-shot classification and retrieval over 8 image and 8 video datasets.
  - At 1.6B parameters, it is on par with InstructBLIP and Qwen-VL on GQA, TallyQA, POPE and POPEv2.
  - Selective decoding cuts decoding operations by about 2.85x.

  — [arXiv](https://arxiv.org/abs/2512.10942); [ICLR](https://iclr.cc/virtual/2026/poster/10006956)

### Inferences
- The most practical niche so far is noisy-signal modalities: ultrasound speckle, SAR speckle, reverberant audio, and EEG. In these, skipping pixel or sample reconstruction is a plausible, recurring advantage, and the robustness numbers (EchoJEPA's 2% vs 17% degradation) support it.
- Driving results on NAVSIM are competitive with the state of the art, but they come from closed-loop-free, open-loop-style benchmarks. That is not evidence of road deployment.

### Gaps
- Exact numbers for Brain-JEPA, EEG-VJEPA, WavJEPA, Point-JEPA and VL-JEPA per-dataset tables were not extracted. Only abstract-level claims are given above.
- No MICCAI- or IGARSS-specific JEPA papers were checked directly, because domain-venue searches were not run within the call budget.
- Molecule results beyond polymers (e.g. small-molecule property prediction benchmarks) were not found.

## Industrial or commercial use

### Takeaway
I found no named production deployment of a JEPA model. The main commercial signal is AMI Labs (Yann LeCun's startup, built on JEPA). It raised $1.03B in March 2026 but has no public product. Meta released V-JEPA 2 weights under terms allowing commercial use.

### Cited Findings
- **AMI Labs funding:** raised $1.03B at a $3.5B pre-money valuation, announced 9–10 March 2026, about four months after founding. Backers include Bezos's investment firm, Nvidia, Samsung and Toyota — [TechCrunch](https://techcrunch.com/2026/03/09/yann-lecuns-ami-labs-raises-1-03-billion-to-build-world-models/); [SiliconANGLE](https://siliconangle.com/2026/03/10/yann-lecuns-new-startup-ami-labs-raises-1-03b-train-world-models/)
- **AMI Labs focus and timing:** plans to work with partners in manufacturing, biomedicine and robotics. LeCun frames world models as a long-term scientific project, not a quick product — [heise](https://heise.de/-11206350); [The Next Web](https://thenextweb.com/news/yann-lecun-ami-labs-world-models-billion)
- **No public product:** a job-board profile says AMI Labs has no public product (weak source) — [Simplify](https://simplify.jobs/c/AMI-Labs)
- **V-JEPA 2 licensing:** code and checkpoints were released for research and commercial use — [Meta AI](https://ai.meta.com/vjepa/); [The Robot Report](https://www.therobotreport.com/meta-v-jepa-2-world-model-uses-raw-video-to-train-robots/)
- **Industry authorship of research:** some application papers have industry authors (e.g. LLM-JEPA's first author is at Atlassian), but they are research outputs, not deployments — [arXiv](https://arxiv.org/abs/2509.14252)
- **Vendor marketing:** a vendor blog promotes warehouse robotics and surgical assistance as V-JEPA 2 use cases. That is marketing, not evidence of deployment — [Turing blog](https://www.turing.com/blog/exploring-v-jepa-2)

### Inferences
- Every application found has research-demo maturity (at most open-weights). Pretrained JEPA encoders could plausibly serve as feature extractors inside proprietary products, but no such deployment is documented.

### Gaps
- Reports of a Hugging Face LeRobot VLA-JEPA integration (June 2026) came only from a social-media-sourced search summary and were not verified.
- I found no customer case studies, revenue figures, or medical regulatory clearances (e.g. FDA) for JEPA-based models.

## Where JEPA underperforms in application settings

### Takeaway
JEPA's documented weak spots fall into eight areas:
- object-interaction physics (solidity, collision, gravity) and the hard IntPhys 2 benchmark
- out-of-distribution clinical transfer
- planning-backbone quality relative to DINO features
- long-horizon and gradient-based planning
- training instability and collapse outside vision
- hyperparameter fragility when porting from images
- extra training compute (LLM-JEPA)
- deterministic predictors that average multimodal futures

### Cited Findings
- **Physics:** V-JEPA is near chance on solidity and collision (IntPhys) and on gravity and solidity (InfLevel). V-JEPA 2-h scores 57.5% on IntPhys 2 versus 96.4% for humans — [Garrido et al.](https://arxiv.org/html/2502.11831v1); [IntPhys 2](https://arxiv.org/html/2506.09849v1)
- **Clinical out-of-distribution:** the multimodal JEPA for pulmonary nodules drops to AUC 0.72 externally, below the imaging-only model at 0.75. The authors build a synthetic environment to explain when JEPA underperforms — [arXiv 2509.15470](https://arxiv.org/abs/2509.15470)
- **Planning backbones:** DINO encoders "clearly outperform" V-JEPA encoders inside JEPA world models. V-JEPA 2-AC scores 16.2% on Robocasa Reach, the lowest of the three methods — [arXiv 2512.24497](https://arxiv.org/html/2512.24497)
- **Planning horizon and planners:**
  - V-JEPA 2-AC needs image sub-goals for pick-and-place, because errors compound over long horizons.
  - Single-level planning reaches 0% on single-goal pick-and-place in the HWM study.
  - Gradient-based planners get stuck in local minima.

  — [V-JEPA 2](https://arxiv.org/html/2506.09985v1); [HWM](https://arxiv.org/abs/2604.03208); [JEPA-WMs](https://arxiv.org/html/2512.24497)
- **Robustness to distractors:** DINO-WM-style JEPAs degrade under background changes and distractors — [JEPA-Bisim](https://arxiv.org/abs/2602.18639)
- **Stability:**
  - Time-series JEPA self-distillation is often unstable and prone to collapse — [SC-JEPA](https://arxiv.org/abs/2602.04643)
  - LeWM describes existing JEPA world models as "fragile", relying on six-term losses, EMA or pretrained encoders — [LeWM](https://arxiv.org/abs/2603.19312)
  - US-JEPA calls EMA teachers "hyperparameter-brittle" — [US-JEPA](https://arxiv.org/abs/2602.19322)
- **Porting from images:** image-domain design choices transfer poorly to audio — [Riou et al.](https://arxiv.org/abs/2405.08679)
- **Language (LLM-JEPA):**
  - Removing the next-token loss produces empty outputs.
  - An ℓ2 loss collapses accuracy to 2.22%.
  - Gains are small on OLMo-2-1B (87.09 → 87.52) and Qwen3-1.7B (44.32 → 45.00).
  - Llama-3.1-8B results are very noisy (63.57 ± 16.81).
  - The method needs two-view data and adds λ and k hyperparameters.
  - Training costs about 2x the compute per step.

  — [arXiv HTML v2](https://arxiv.org/html/2509.14252v2). A secondary summary instead states about 3x — [arXiviq Substack](https://arxiviq.substack.com/p/llm-jepa-large-language-models-meet). The primary paper's 2x is preferred.
- **Stochastic futures:** deterministic JEPA predictors trained with MSE learn the conditional mean of multimodal futures, which limits them in stochastic environments — [arXiv 2512.24497](https://arxiv.org/html/2512.24497)
- **Efficiency vs V-JEPA:** SALT frozen-teacher students beat V-JEPA 2 at matched FLOPs, so the original EMA-based V-JEPA recipe is not compute-optimal — [arXiv 2509.24317](https://arxiv.org/abs/2509.24317)

### Inferences
- JEPA's application advantages are clearest for representation learning under noise and label scarcity. Its weaknesses concentrate where explicit long-horizon, stochastic or interaction-heavy prediction is needed, which is the world-model and planning use case it is promoted for.

### Gaps
- There is no systematic cross-domain negative-results study. Underperformance evidence is scattered across individual papers' limitations sections.
- No head-to-head comparison of JEPA versus MAE versus DINOv2/v3 under identical compute across many application domains was found.
