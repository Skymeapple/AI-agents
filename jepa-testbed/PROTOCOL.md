# JEPA testbed: pre-registered protocol

Written and committed **before any experiment was run**. Each hypothesis is a
claim from the JEPA literature (see `../reports/JEPA progress and comparison.md`)
with a falsifier fixed in advance. Results that contradict a hypothesis are
reported as such; thresholds are not moved after seeing data.

Scale: 4-core CPU, JAX. Everything is toy-scale (synthetic data, MNIST, a 16x16
grid world). A pass here is evidence the *mechanism* exists in a minimal setting,
not that a large-scale claim holds; a fail is evidence the claim needs conditions
the literature does not state. Three seeds per configuration unless noted.

## T1 — What does a JEPA learn first? (deep linear networks)

Claim tested: Littwin et al. 2024 (arXiv 2407.03475). In deep linear self-distillation,
a masked-autoencoder (MAE) objective learns features in order of their input
covariance λ, while a JEPA learns them in order of their regression coefficient ρ
("influence"), and the JEPA effect requires depth.

Setup: 6 independent features, x_i ~ N(0, λ_i), y_i = ρ_i x_i + noise, with λ
decreasing and ρ increasing (anti-aligned), so the two orderings are opposite.
Encoder = product of L square linear layers (L = 1..4), small balanced diagonal
init, plus a random-init check. MAE: min ||V W x − y||². JEPA: min ||V W x − sg(W) y||².
Measure t*_i = first step at which feature i's encoder amplitude reaches half its
final value.

- **H1a** MAE learns high-λ features first at every depth: Spearman(t*, λ) ≤ −0.8.
- **H1b** JEPA with L ≥ 2 learns high-ρ features first: Spearman(t*, ρ) ≤ −0.8.
- **H1c** The JEPA ρ-preference grows with depth: Spearman(t*, ρ) is more negative at L = 4 than at L = 1.

## T2 — What prevents collapse? (tiny I-JEPA on MNIST)

Claim tested: I-JEPA/V-JEPA rely on EMA + stop-gradient; LeJEPA (arXiv 2511.08544)
says a single SIGReg regulariser replaces both.

Setup: ViT encoder (49 patches of 4x4, width 64, 3 layers) + narrow ViT predictor,
I-JEPA multi-block masking. Variants: (A) EMA + stop-grad, (B) stop-grad, no EMA,
(C) neither (gradients flow into the target), (D) neither + SIGReg, (E) neither + VICReg.
Metrics on frozen mean-pooled test embeddings: effective rank, linear-probe accuracy.

- **H2a** (C) collapses: effective rank < 5 and probe accuracy ≥ 20 points below (A).
- **H2b** (A) does not collapse: effective rank > 10 and probe accuracy > 90%.
- **H2c** (D) does not collapse and is within 3 points of (A) on probe accuracy.
- **H2d** (open, no prediction) does (B) collapse? SimSiam says stop-grad + predictor suffice; I-JEPA uses EMA.

## T3 — JEPA vs the alternatives at equal compute (MNIST)

Same encoder, batch and step count for: I-JEPA, MAE (75% masking, pixel targets),
VICReg on two augmented views (stands in for the contrastive / self-distillation
family), LeJEPA (multi-view invariance + SIGReg), and a random-init encoder.

- **H3a** I-JEPA frozen linear-probe accuracy > MAE's (I-JEPA paper's central comparison).
- **H3b** MAE features retain more pixel detail: linear pixel-reconstruction R² of MAE > I-JEPA.
- **H3c** The I-JEPA − MAE gap is larger with 1% of labels than with all labels (V-JEPA's low-label claim).
- **H3d** The I-JEPA − MAE gap shrinks under a nonlinear (MLP) probe (proxy for "gap vanishes after fine-tuning").
- Reported without prediction: augmentation-based VICReg vs I-JEPA; wall-clock per step.

## T4 — Planning in latent vs pixel space (grid world)

Claim tested: V-JEPA 2-AC / LeWM — planning with a latent (JEPA) world model works
where pixel-space prediction is a poor planning signal, and ignores unpredictable detail.

Setup: a point agent in [0,1]² rendered as a small blob on a 16x16 image; actions are
bounded moves. World models trained on random-walk data: (J) JEPA — encoder +
action-conditioned latent predictor, SIGReg against collapse; (P) pixel — predicts the
next image. Both plan by CEM-MPC towards a goal image (latent L2 for J, pixel MSE for P).
Bounds: oracle (true dynamics and distance) and random actions. Success = final true
distance < 0.05 within 30 steps. Optional distractor: i.i.d. "TV static" in one corner.

- **H4a** Pixel-MSE planning fails for distant goals: success for start–goal distance > 0.5 is ≥ 30 points below success for distance < 0.2.
- **H4b** JEPA planning beats pixel planning on distant goals (distance > 0.5) by ≥ 20 points.
- **H4c** With the TV-static distractor, JEPA success drops by < 10 points.

## Amendment 1 (T1), committed before the "narrow" run

Two corrections found while running T1's first configuration; thresholds are unchanged.

1. **Notation.** In Littwin et al., λ is the *cross-covariance* E[y_i x_i], not the input
   variance, and ρ = λ / E[x_i²]. The code uses the paper's notation. In both distributions
   below input variance rises with λ, so H1a reads the same either way.
2. **Feature values were not fixed above, and the paper's own theory says they matter.**
   Its critical time for JEPA (Theorem 4.5) is
   t* = (1/λ) Σ_{n=1}^{2L−1} L / (n ρ^{2L−n−1} ε^{n/L}): the ρ effect is a lower-order term
   that can be swamped by 1/λ. With the first values (λ spanning 8x, "wide") the formula
   itself predicts λ-order for JEPA at every depth, so H1b cannot pass there even if the
   theory is right. The first run is kept and reported as is. A second distribution
   ("narrow", λ = 1.0…1.5, same ρ) is added, where the formula predicts ρ-order for deep JEPA
   and λ-order for MAE. H1a–H1c are evaluated on both and reported separately.
3. **Added check, not a hypothesis:** the Spearman correlation between simulated and
   formula-predicted critical times, which shows whether the theory predicts the simulation.

## Amendment 2: deviations during execution (written after the runs)

- **Run time limits.** Background jobs here are stopped after at most 2 hours, and the
  rule is not to restart a job that hit that maximum. As a result:
  - T2 variants (B)–(E) have **2 seeds (0 and 2)**, not 3. Seed 1 was never run.
  - **LeJEPA (multi-view + SIGReg) was not run in T3.** The first run was stopped at step
    1750 of 4000. T3 compares I-JEPA, MAE, VICReg and the random encoder only.
  - T4 was stopped once by the 30-minute default limit and rerun from scratch, with each
    run saved separately. The stopped run's log is in `results/t4_log_killed_run.txt`.
- **T2 variant (D) is not LeJEPA's recipe.** It puts SIGReg on I-JEPA's per-token target
  embeddings. LeJEPA applies it to pooled per-view embeddings. H2c therefore tests "can
  SIGReg replace EMA/stop-grad inside I-JEPA as built here", not LeJEPA itself.
