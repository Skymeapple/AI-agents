# JEPA model family: progress timeline, 2023 to December 2026

Research date: 2026-12-14. Verification legend:
- **[V]**: checked this session against the primary page (arXiv abstract page or the GitHub repo).
- **[S]**: secondary or press source only, not checked against a primary.
- **[U]**: not re-checked this session. These are the researcher's background knowledge of foundational papers, with arXiv IDs given so the report writer can verify them. Treat them as unverified.

Access limits this session: en.wikipedia.org, techcrunch.com and startuphub.ai were blocked by the sandbox network policy, and so was the GitHub API (`gh api`). The arXiv listing API returned HTTP 429 (rate-limited). GitHub stars therefore come only from one rendered repo page, and no systematic arXiv sweep of 2026 "JEPA" titles was done.

## Q1. Vision and video JEPAs (I-JEPA to V-JEPA 2.1) and successors after mid-2025

### Takeaway
Meta FAIR's vision line went from images (I-JEPA, 2023) to video (V-JEPA, 2024) to a web-scale video world model with action-conditioned robot planning (V-JEPA 2 and 2-AC, June 2025). It then went to dense features with up to 2B-parameter encoders (V-JEPA 2.1, March 2026) and an 8B-parameter multi-embodiment robot predictor with scaling laws (RoboJEPA, October 2026). The newest verified items are RoboJEPA (7 Oct 2026) and H-JEPA (5 Oct 2026, revised 1 Nov 2026).

### Cited Findings
**Timeline**
- **2023-01-19, I-JEPA [U]:** "Self-Supervised Learning from Images with a Joint-Embedding Predictive Architecture" by Assran et al. (Meta), CVPR 2023. It predicts target-block representations from a context block, with no hand-crafted augmentations. The reported headline was a ViT-H/14 trained on ImageNet-1k in under 72 h on 16 A100s. — [arXiv:2301.08243](https://arxiv.org/abs/2301.08243)
- **2023-07, MC-JEPA [U]:** Bardes, Ponce and LeCun. A joint-embedding predictive model that learns motion (optical flow) and content features together. — [arXiv:2307.12698](https://arxiv.org/abs/2307.12698)
- **2024-02-15, V-JEPA [U]:** "Revisiting Feature Prediction for Learning Visual Representations from Video" by Bardes et al. Trained on about 2M videos with feature prediction as the only objective. Frozen-backbone results were roughly K400 81.9, SSv2 72.2 and IN-1K 77.9 (ViT-H/16). Meta released it on 15 Feb 2024; the arXiv version is dated April 2024. — [arXiv:2404.08471](https://arxiv.org/abs/2404.08471)
- **2025-06-11, V-JEPA 2 and V-JEPA 2-AC [V]:** arXiv 2506.09985, 30 authors (Assran, Bardes, Fan, Garrido, Howes, ...).
  - Action-free JEPA pretrained on more than 1 million hours of internet video and images.
  - 77.3% top-1 on Something-Something v2.
  - State of the art on Epic-Kitchens-100 action anticipation: 39.7 recall@5.
  - After alignment with an LLM, state of the art for video QA at the 8B scale: PerceptionTest 84.0, TempCompass 76.9.
  - V-JEPA 2-AC was post-trained on less than 62 hours of unlabeled DROID robot video. It was deployed zero-shot on Franka arms in two labs for pick-and-place by planning toward image goals, with no environment-specific data, task training or reward.
  - Source: [arXiv:2506.09985](https://arxiv.org/abs/2506.09985)
- **V-JEPA 2 checkpoints [V]:** ViT-L/16 (300M), ViT-H/16 (600M), ViT-g/16 (1B) at 256 px, and ViT-g/16 (1B) at 384 px. The repo changelog dates the release to 2025-06-25. One ViT-g/16 V-JEPA 2-AC checkpoint is published, plus attentive-probe checkpoints for SSv2, Diving48 and EK100. — [GitHub facebookresearch/vjepa2](https://github.com/facebookresearch/vjepa2)
- **Physical-reasoning benchmarks released with V-JEPA 2 (IntPhys 2, MVPBench, CausalVQA):** I did not verify the dates or numbers for these this session. See Gaps.
- **2025-12 (arXiv 2512.24497), "What Drives Success in Physical Planning with Joint-Embedding Predictive World Models?" [S]:** A Meta FAIR study of how architecture, objective and planner affect planning. It proposes a model that outperforms DINO-WM and V-JEPA-2-AC on navigation and manipulation. — [arXiv:2512.24497](https://arxiv.org/pdf/2512.24497)
- **2026-03-15, V-JEPA 2.1 [V]:** "Unlocking Dense Features in Video Self-Supervised Learning" by Mur-Labadia, Muckley, Bar, Assran, Sinha, Rabbat, LeCun, Ballas and Bardes. Versions: v1 15 Mar 2026, v2 17 Mar, v3 11 Jun 2026.
  - Method changes:
    - A dense predictive loss, in which both visible and masked tokens contribute.
    - Deep self-supervision at intermediate encoder layers.
    - Multimodal tokenizers for joint image and video training.
    - Scaling of model capacity and training data.
  - Results:
    - Ego4D short-term object-interaction anticipation: 7.71 mAP.
    - EPIC-KITCHENS action anticipation: 40.8 R@5, above V-JEPA 2's 39.7.
    - Real-robot grasping: about +20 points of success rate over V-JEPA 2-AC.
    - TartanDrive navigation: 5.687 ATE.
    - NYUv2 depth (linear probe): 0.307 RMSE.
    - SSv2: 77.7, above V-JEPA 2's 77.3.
  - Source: [arXiv:2603.14482](https://arxiv.org/abs/2603.14482)
- **V-JEPA 2.1 checkpoints [V]:** ViT-B/16 (80M), ViT-L/16 (300M), ViT-g/16 (1B) and ViT-G/16 (2B), all at 384 px. The repo logs the release on 2026-03-16. — [GitHub facebookresearch/vjepa2](https://github.com/facebookresearch/vjepa2)
- **V-JEPA 2.1 date conflict [S]:** One secondary summary noted conflicting dates for the paper (an "11 Jun 2026" listing and an Aug 2026 PDF date). The arXiv page shows these are later revisions (v3 = 11 Jun 2026), and the first release was March 2026. — [arXiv:2603.14482](https://arxiv.org/abs/2603.14482); [TechTalks coverage](https://bdtechtalks.com/2026/03/23/v-jepa-2-1/)
- **2026-10-05, H-JEPA [V]:** "End-to-End Learning of Hierarchical World Models for Visual Planning" by Zhang, Terver, Rabbat, LeCun and Balestriero. v1 5 Oct 2026, v2 1 Nov 2026.
  - It trains a hierarchy of action-conditioned JEPA world models and plans top-down through subgoals.
  - On Visual AntMaze, a 3-level hierarchy raises success from 18% to 73% with less planner compute.
  - With inverse-dynamics supervision it extends to DROID real-robot video.
  - The arXiv page shows no affiliations or code link.
  - Source: [arXiv:2610.06805](https://arxiv.org/abs/2610.06805)
- **H-JEPA attribution and checkpoints [S]:** Secondary coverage calls H-JEPA AMI Labs' first public research release, with 93 checkpoints (about 12.4 GB) on Hugging Face. This is unverified, because the arXiv page shows neither affiliation nor checkpoint links. — [AICoder](https://aicoder.com/news/news-20261012-ami-labs-h-jepa-hierarchical-world-model-open-weights)
- **2026-10-07, RoboJEPA [V]:** "Scaling Robotic Latent World Models" by Zholus, Beltran-Velez, Yuan, Chandar, Nagarajan, Severo, Sinha, Drozdal, Romero Soriano, Bohg, Ballas and Assran.
  - A JEPA latent world model trained on 12 robot embodiments.
  - Its "imagination error" follows a second-order power law in compute, and downstream planning improves predictably with compute.
  - It is deployed zero-shot on real hardware for goal-image, long-horizon tasks.
  - At 8B parameters it is "the largest JEPA predictor model trained to date". The authors claim the first scaling laws for multi-embodiment robot world models trained on real robot data.
  - Checkpoints, training code and deployment code are said to be released.
  - Source: [arXiv:2610.10515](https://arxiv.org/abs/2610.10515)
- **RoboJEPA details from secondary sources [S]:**
  - About 2.87M trajectories, 15,022 h of video and 6,692 h with action data.
  - The encoder is frozen and only the predictor is scaled.
  - Scaling-law fits on 22M–2B models extrapolate to 4B and 8B.
  - Capability thresholds: reaching around 1e20 FLOPs, obstacle avoidance around 1e21, pushing around 1e22.
  - Press attributes it to Meta FAIR.
  - Sources: [AI Weekly](https://aiweekly.co/alerts/meta-fair-ships-8b-robojepa-with-multi-embodiment-scaling-laws); [EmergentMind](https://www.emergentmind.com/papers/2610.10515)
  - Note: author Artem Zholus's X post says "We scaled JEPA predictors up to 8B params … We release all checkpoints and the code." — [X post](https://x.com/artemZholus/status/2108983104178213096)

### Inferences
- Each step forward:
  - V-JEPA over I-JEPA: the time dimension.
  - V-JEPA 2 over V-JEPA: data grew about 500x (2M clips to more than 1M hours), the encoder grew to 1B, and action-conditioned planning was added.
  - V-JEPA 2.1 over V-JEPA 2: dense and local features, a 2B encoder, image and video in one model, and better robot grasping.
  - RoboJEPA over V-JEPA 2.1: the predictor (not the encoder) scaled to 8B, with multi-embodiment data and predictable scaling.
- The centre of gravity in late 2026 has moved from representation learning to latent world models for planning (H-JEPA, RoboJEPA, the 2512.24497 study).
- Benchmark gains from V-JEPA 2 to 2.1 on global tasks are modest (SSv2 +0.4, EK-100 R@5 +1.1). The large gains are in dense and robotic tasks.

### Gaps
- IntPhys 2, MVPBench and CausalVQA are the physical-reasoning benchmarks Meta released alongside V-JEPA 2 in June 2025. I did not fetch their papers or V-JEPA 2's scores on them this session. Meta's blog reported that V-JEPA 2 remained well below human performance on them.
- I could not confirm whether any "V-JEPA 3" or V-JEPA 2.x release came after V-JEPA 2.1 through December 2026. None was found in searches.
- RoboJEPA's institutional affiliation is not shown on arXiv. It rests on press reports and the author list (Assran, Ballas, Sinha, Drozdal and Romero Soriano are associated with Meta FAIR).

## Q2. Language, multimodal and other-modality JEPAs

### Takeaway
JEPA moved into language in 2025 and into vision-language by December 2025:
- LLM-JEPA (Sep 2025, ICLR 2026) adds a JEPA embedding-prediction loss to LLM training.
- VL-JEPA (Dec 2025, ICLR 2026) predicts text embeddings instead of tokens. It matches a token-space baseline with 50% fewer trainable parameters.
- Earlier modality ports (audio, point cloud, graph, time series) date from 2023–2024.

### Cited Findings
- **2025-09-11, LLM-JEPA [S/V via search snippet of arXiv]:** Hai Huang, Yann LeCun and Randall Balestriero (Atlassian, NYU, Brown). v2 7 Oct 2025.
  - It combines next-token loss with a JEPA term that predicts the embedding of one view from another, for example NL from code.
  - Reported gains over standard training across Llama3, OpenELM, Gemma2 and OLMo, on NL-RX, GSM8K, Spider and RottenTomatoes.
  - It keeps improving during LoRA fine-tuning while the baseline degrades.
  - Accepted at ICLR 2026. Code: rbalestr-lab/llm-jepa.
  - Sources: [arXiv:2509.14252](https://www.arxiv.org/abs/2509.14252); [ICLR 2026 proceedings](https://proceedings.iclr.cc/paper_files/paper/2026/hash/ac818ec2da1c976b267de32f59709c69-Abstract-Conference.html)
- **2026-02, "Semantic Tube Prediction: Beating LLM Data Efficiency with JEPA" [S]:** a follow-up from the same group. — [arXiv:2602.22617](https://arxiv.org/html/2602.22617)
- **2025-12-11, VL-JEPA [S]:** Delong Chen, Mustafa Shukor et al. (Meta FAIR, HKUST, Sorbonne, NYU; LeCun co-author). Revised 2 Feb 2026 and accepted to ICLR 2026.
  - It predicts continuous embeddings of target text rather than generating tokens autoregressively.
  - It beats a matched token-space VLM with 50% fewer trainable parameters.
  - Selective decoding cuts decoding operations by about 2.85x at similar quality.
  - It supports open-vocabulary classification, text-to-video retrieval and discriminative VQA without architectural changes.
  - Sources: [arXiv:2512.10942](https://arxiv.org/abs/2512.10942); [ICLR 2026 poster](https://iclr.cc/virtual/2026/poster/10006956)
- **Other-modality JEPAs [U]:**
  - A-JEPA (audio, Nov 2023): [arXiv:2311.15830](https://arxiv.org/abs/2311.15830)
  - Graph-JEPA (Sep 2023): [arXiv:2309.16014](https://arxiv.org/abs/2309.16014)
  - Point-JEPA (point clouds, Apr 2024): [arXiv:2404.16432](https://arxiv.org/abs/2404.16432)
  - Time-series and tabular "T-JEPA" variants exist (2024). I did not confirm the exact IDs this session.

### Inferences
- The language JEPAs are hybrids. LLM-JEPA keeps the token loss, and VL-JEPA still needs a decoder for text output. Neither replaces autoregressive generation.

### Gaps
- I found no verified evidence of a large-scale (10B+) pure-JEPA language model through December 2026.
- I did not do a systematic 2026 sweep of modality JEPAs (audio, EEG, medical, time series), because the arXiv API was rate-limited (HTTP 429).

## Q3. LeJEPA and other 2025–2026 training-recipe and scaling advances

### Takeaway
LeJEPA (Nov 2025) put JEPA training on theoretical footing. It proves an isotropic Gaussian embedding is optimal and enforces it with SIGReg, removing stop-gradient, EMA teacher and scheduler heuristics. The 2026 scaling evidence comes from V-JEPA 2.1 (a 2B encoder) and RoboJEPA (an 8B predictor with a power-law fit).

### Cited Findings
- **2025-11-11, LeJEPA [V]:** "Provable and Scalable Self-Supervised Learning Without the Heuristics" by Balestriero and LeCun. v2 12 Nov, v3 14 Nov 2025.
  - The isotropic Gaussian is the optimal embedding distribution for minimizing downstream risk. SIGReg (Sketched Isotropic Gaussian Regularization) enforces it.
  - One trade-off hyperparameter, linear time and memory, and about 50 lines of code.
  - No stop-gradient, teacher-student or schedulers.
  - Tested on more than 10 datasets and more than 60 architectures (ResNets, ViTs, ConvNets).
  - 79% IN-1K linear probe with a ViT-H/14 pretrained on IN-1K.
  - Code: rbalestr-lab/lejepa (installable with pip).
  - Sources: [arXiv:2511.08544](https://arxiv.org/abs/2511.08544); [GitHub rbalestr-lab/lejepa](https://github.com/rbalestr-lab/lejepa)
- **2026-03 [V]:** V-JEPA 2.1 lists "scaling in model capacity and training data" as one of its four ingredients. The largest encoder is ViT-G at 2B. — [arXiv:2603.14482](https://arxiv.org/abs/2603.14482); [GitHub](https://github.com/facebookresearch/vjepa2)
- **2026-10-07 [V]:** RoboJEPA reports the first multi-embodiment robot world-model scaling law: imagination error follows a second-order power law in compute, up to an 8B predictor. — [arXiv:2610.10515](https://arxiv.org/abs/2610.10515)
- **2026-10 [V]:** H-JEPA adds hierarchy (multiple timescales) as a recipe-level advance for planning. — [arXiv:2610.06805](https://arxiv.org/abs/2610.06805)
- **2026-08 [S, unverified]:** A press item (startuphub.ai, Aug 2026) refers to a "JEPA formal proof" tied to AMI Labs. I could not open it (domain blocked), so its content is unknown. — [startuphub.ai](https://www.startuphub.ai/ai-news/ai-figures/2026/figure-yann-lecun-jepa-formal-proof-world-models-2026-08-04)

### Inferences
- LeJEPA's 79% on IN-1K is below the best heuristic SSL results (for example the DINOv2 and DINOv3 families). Its contribution is simplicity and stability, not a state-of-the-art number. That comparison is my inference; I did not verify a side-by-side.

### Gaps
- I found no verified compute (GPU-hour) figures for V-JEPA 2 or 2.1 pretraining. RoboJEPA's FLOP thresholds come only from secondary sources.
- I could not confirm whether LeJEPA/SIGReg was adopted inside V-JEPA 2.1 or RoboJEPA.

## Q4. Organisational news: LeCun leaves Meta, AMI Labs, and other adopters

### Takeaway
LeCun left Meta in November 2025 and co-founded AMI (Advanced Machine Intelligence) Labs in Paris, with Alex LeBrun as CEO and LeCun as Executive Chairman. AMI raised a $1.03B seed round, announced around 10 March 2026, at a reported $3.5B pre-money valuation, to build JEPA-based world models. As of mid-November 2026 it had no public product or API. Its public output is research preprints and checkpoints, and the attribution of these to AMI is partly unverified.

### Cited Findings
- **2025-11 [S]:** LeCun left Meta in November 2025 after more than a decade leading FAIR. — [AI Business](https://aibusiness.com/generative-ai/french-ai-startup-building-world-models-raises-1-03-billion); [Built In](https://builtin.com/articles/ami-labs-yann-lecun)
- **2025-12-19 [S]:** TechCrunch reported that LeCun confirmed the new world-model startup, which reportedly sought a valuation of up to about $5B. The headline is from the URL; I could not open the page. — [TechCrunch](https://techcrunch.com/2025/12/19/yann-lecun-confirms-his-new-world-model-startup-reportedly-seeks-5b-valuation)
- **2025-12-23 [S]:** Alex (Alexandre) LeBrun was named CEO. He was previously CEO of Nabla and founder of Wit.ai, which Meta acquired. Nabla is the first disclosed partner and gets "privileged access" to AMI world models for healthcare. — [The AI Insider](https://theaiinsider.tech/2025/12/23/yann-lecun-launches-advanced-machine-intelligence-with-alex-lebrun-as-ceo/); [exchange4media](https://www.exchange4media.com/digital-news/metas-yann-lecun-launches-ami-labs-partners-with-nabla-reports-150412.html)
- **2026-03-10/11, $1.03B seed [S]:**
  - Valuation: $3.5B pre-money is the reported figure. Other reports give about $4.53B post-money or €3B.
  - Leads: Cathay Innovation, Greycroft, Hiro Capital, HV Capital and Bezos Expeditions.
  - Strategic investors reportedly include Nvidia, Samsung, Toyota Ventures, Temasek and Bpifrance.
  - Described as Europe's largest seed round.
  - Sources: [Euronews, 2026-03-10](https://www.euronews.com/next/2026/03/10/french-ai-godfather-yann-lecun-raises-nearly-1-billion-for-startup-to-build-safer-ai); [HPCwire/AIwire, 2026-03-11](https://www.hpcwire.com/aiwire/2026/03/11/yann-lecuns-ami-secures-1b-seed-to-develop-ai-world-models/); [Futurum](https://futurumgroup.com/insights/yann-lecuns-ami-raises-1bn-seed-round-is-the-world-model-era-finally-here/)
  - Conflict: one outlet's headline says "$30M". This looks like an error, since nearly all coverage gives $1.03B. — [tech-insider.org](https://tech-insider.org/yann-lecun-ami-labs-1-billion-world-models-2026/)
- **Stated goal [S]:** Build world models on JEPA that learn abstract representations of sensor data, rather than token-by-token LLMs. LeCun told Wired that AMI would release first models "quickly". A commercial product is reportedly about 5 years out. — [Futurum](https://futurumgroup.com/insights/yann-lecuns-ami-raises-1bn-seed-round-is-the-world-model-era-finally-here/); [FutureSearch forecast](https://futuresearch.ai/ami-labs-forecast/)
- **Product status, mid-November 2026 [S]:** No public product, hosted model or API. FutureSearch treats the H-JEPA checkpoints as research artifacts, not a product. — [FutureSearch](https://futuresearch.ai/app/p/a/ami-labs-first-product-date)
- **2026-10 [S]:** H-JEPA (Balestriero and LeCun among the authors) is described by press as AMI's first public research release, with open weights. This is not confirmed on arXiv. — [AICoder](https://aicoder.com/news/news-20261012-ami-labs-h-jepa-hierarchical-world-model-open-weights); [arXiv:2610.06805](https://arxiv.org/abs/2610.06805)
- **Other adopters:**
  - Meta FAIR continued the JEPA line after LeCun left: V-JEPA 2.1 in March 2026 and RoboJEPA in October 2026. — [arXiv:2603.14482](https://arxiv.org/abs/2603.14482); [arXiv:2610.10515](https://arxiv.org/abs/2610.10515)
  - Academic adopters include Brown (Balestriero), Atlassian (LLM-JEPA co-author), HKUST and Sorbonne (VL-JEPA), Stanford (Bohg on RoboJEPA) and Mila (Chandar on RoboJEPA). These are inferred from author lists; affiliations are partly from search snippets.

### Inferences
- The JEPA research programme has split. Meta FAIR keeps the V-JEPA and robotics line (Assran, Ballas, Bardes). LeCun and Balestriero's work (LeJEPA, LLM-JEPA, H-JEPA) appears to be tied to NYU, Brown and AMI.

### Gaps
- I could not verify the exact date of LeCun's departure announcement. The press says "November 2025"; Wikipedia and TechCrunch were blocked.
- AMI headcount, offices beyond Paris, and any compute deals are unverified.
- I found no verified evidence of another major commercial lab shipping a JEPA product in 2026.

## Q5. Open-source releases and adoption metrics

### Takeaway
All the major Meta JEPA models are open-weight on GitHub. The V-JEPA 2 and 2.1 repo had about 5.0k stars and 607 forks at the time of this research. I could not collect stars for the other repos or citation counts.

### Cited Findings
- **facebookresearch/vjepa2 [V]:** about 5.0k stars, 607 forks, 56 watchers as of 2026-12-14. It hosts the V-JEPA 2 checkpoints (300M–1B), the V-JEPA 2.1 checkpoints (80M–2B), the V-JEPA 2-AC checkpoint and probes. — [GitHub](https://github.com/facebookresearch/vjepa2)
- **Other open code:** LeJEPA (rbalestr-lab/lejepa, pip-installable) and LLM-JEPA (rbalestr-lab/llm-jepa). RoboJEPA says it releases checkpoints and code. — [GitHub lejepa](https://github.com/rbalestr-lab/lejepa); [arXiv:2509.14252](https://www.arxiv.org/abs/2509.14252); [arXiv:2610.10515](https://arxiv.org/abs/2610.10515)
- **Release counts conflict [S]:** H-JEPA is reported with 93 Hugging Face checkpoints, and one summary says RoboJEPA released 72 checkpoints. Neither is verified on a primary page. — [AICoder](https://aicoder.com/news/news-20261012-ami-labs-h-jepa-hierarchical-world-model-open-weights)

### Gaps
- Star counts for facebookresearch/ijepa, facebookresearch/jepa (V-JEPA 1), lejepa and llm-jepa are missing because the GitHub API was not enabled for this session.
- Citation counts (Semantic Scholar, OpenAlex, Google Scholar) were not collected in this session.
