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

## Amendment 3 (T1 and T2 follow-ups), written before either follow-up was run

Written on 2026-12-27 after the results above were reported, and before any run described
here. Only timing checks had been made: step speed of the new T1 code on Assumption-4.1
(diagonal) initialisations, whose outcome was already known, and 12 optimisation steps of
the new T2 variant with nothing evaluated. Nothing above this line is changed.
Library versions for everything below: Python 3.13.18, jax 0.12.2, optax 0.2.9,
numpy 2.5.3, scipy 1.18.1 (the earlier runs did not record theirs). At most 2 CPU threads.

### T1: are the low-ρ features under Gaussian init stuck at 0, or only slow?

Open point from the README: with Gaussian init, JEPA left some features at amplitude ≈ 0
after 400k steps and the runs had not converged.

- **H1d.** Those features are at a stable zero-amplitude fixed point of the JEPA dynamics;
  they do not reach ρ^L however long the run. (Reason for expecting this: in the scalar
  L = 1 case the JEPA flow is dv/dt = w²(λ − vσ²), dw/dt = vw(λ − vσ²). Every point with
  w = 0 is stationary, and it attracts when v < 0. The MAE flow has no such attracting set.)
  The alternative is slow dynamics: the features leave 0 and settle at a non-zero value.
- **Runs.** JEPA, Gaussian init, seeds 0, 1, 2, depths L = 1–4, both distributions (24
  runs). Same update rule and step size (plain gradient descent, lr 0.02) as before,
  continued to **40,000,000 steps** (100x the original), in float64 so that decay towards
  0 is not hidden by rounding. Entry point: `python -m jt.t1_linear_bias --converge`.
- **Control.** The same 24 runs with the MAE objective. MAE has no zero-amplitude
  attractor, so any MAE feature still at ≈ 0 after 400k steps should end in class F. This
  shows the procedure can detect slow dynamics when they are there.
- **Per-feature classification at T = 40M**, from the amplitude a = |W e_i| at T/2 and T:
  - **F** (settled, non-zero): a(T) > 0.04 (the existing "learned" threshold, 4ε) and
    |a(T) − a(T/2)| ≤ 10⁻⁴ · a(T).
  - **Z** (zero): a(T) < 10⁻³ (10x below the initial amplitude ε = 0.01) and a(T) ≤ a(T/2).
  - **U** (undecided): anything else. Reported as "not converged within budget".
- **Kick test** for every feature in class Z: add a random vector to that feature's column
  of the first layer, sized so that the feature's amplitude returns to ε = 0.01, and run
  2,000,000 more steps. The zero is *stable* if the amplitude ends below 10⁻³ and
  *unstable* if it ends above 0.04.
- **Decision rule**, over the JEPA features that were below 0.04 at 400k steps:
  - H1d **supported** if every one is in class Z and every kicked one is stable.
  - H1d **refuted** (slow dynamics) if every one is in class F.
  - Otherwise **mixed**, reported with the counts per class, per depth.
- Also reported, with no threshold: whether each class-F amplitude equals the paper's
  ρ^L within 3% (the tolerance of the existing fixed-point test); the largest gradient
  entry at the end of each run; the float64 amplitudes at 400k steps beside the saved
  float32 ones.

### T2: a LeJEPA-style variant, as the reference builds it

Variant (D) was "neither + SIGReg on I-JEPA's target tokens" and ended below a random
encoder. Sources compared before writing this: the paper's code listings (arXiv
2511.08544, the SIGReg and LeJEPA listings in Sections 4–5) and the official repository
(github.com/rbalestr-lab/lejepa: `MINIMAL.md`, `lejepa/univariate/epps_pulley.py`,
`lejepa/multivariate/slicing.py`, `README.md`, fetched 2026-12-26).

Differences between (D) and the reference:

1. **What is regularised.** (D): 512 patch-token embeddings drawn at random from the
   128 × 49 tokens of the unaugmented batch, all positions and images pooled into one
   sample. Reference: image-level projector outputs, with the statistic computed per view
   over the N images of the batch, then averaged over views.
2. **Projector.** (D): none; SIGReg acts on the 64-d encoder output straight after its
   final LayerNorm. Reference: a 3-layer MLP projector with BatchNorm (hidden 2048,
   output 16 in the minimal example), and the probe reads the backbone output.
3. **Prediction term.** (D): masked-token prediction through a predictor network, one
   unaugmented view. Reference: squared distance of each view's embedding to the mean
   embedding of the (global) views of the same image; no predictor.
4. **Views.** (D): one. Reference: V = 4 augmented views (minimal example) or 2 global +
   6 local crops (paper).
5. **Sample size of the test.** (D): 512 tokens. Reference: the batch size, per view.
6. **Integration range.** Testbed `sigreg` default: [0, 4], 17 knots. Official code:
   [0, 3], 17 knots. Paper listing: [−5, 5], 17 knots.
7. **Optimiser.** Testbed: gradient-norm clipping at 1.0, lr 1e-3, weight decay 0.04,
   final lr 5% of peak. Reference: no clipping, lr 5e-4 (2e-3 in the minimal example),
   weight decay 0.05, final lr 1/1000 of peak.

The same in both: Epps–Pulley statistic against N(0, 1) with Gaussian window, trapezoid
rule on the half line doubled, scaling by N, 256 unit-norm Gaussian slices redrawn every
step, loss (1 − λ)·prediction + λ·SIGReg, λ = 0.05 (the paper's recommended default; the
minimal example uses 0.02).

The testbed's earlier, never-completed `lejepa` method (Amendment 2) also differs from the
reference: its invariance term is *summed* over the 256 projector dimensions where the
reference takes the mean (which makes SIGReg's relative weight about 256x smaller), its
projector has no BatchNorm and outputs 256-d, and it uses the [0, 4] range. It is left in
the code unchanged and is not run.

**New variant (F), `lejepa_ref`**, fixed before running:
- No EMA, no stop-gradient, no predictor. Same encoder as every T2 variant.
- V = 4 views per image from the testbed's existing `augment` (the one T3's VICReg uses).
- Projector 64 → 256 → 256 → 16 with BatchNorm and ReLU on the hidden layers, batch
  statistics over all V × B rows; discarded at evaluation.
- Loss (1 − λ)·mean((z̄ − z_v)²) + λ·mean over views of SIGReg(z_v), z̄ the mean over the
  4 views, mean over dimensions. λ = 0.05 (the constant already in the code).
- SIGReg: 256 slices shared by the views of a step, 17 knots on [0, 3].
- Same budget and evaluation as the other variants: 4000 steps, 128 images per step,
  the shared optimiser, frozen mean-pooled encoder features, the same probes.
- **Seeds 0, 1, 2.** Entry point: `python -m jt.t2_collapse --lejepa-ref`.
- **Control:** the random encoder, re-evaluated for seeds 0, 1, 2 under the present
  library versions (saved as `ssl_random_rerun_s*.json`; the earlier files are kept). The
  hypotheses below use the re-evaluated control.

Known deviations of (F) from the reference, accepted in advance: MNIST augmentations in
place of the ImageNet crop/colour pipeline; all four views treated as global views; the
testbed's shared optimiser (item 7) so that the budget matches the other variants; batch
128; a 3-layer width-64 ViT.

- **H2e** (LeJEPA's central claim at this scale: SIGReg prevents collapse with neither
  EMA nor stop-gradient): mean effective rank > 10 (H2b's threshold), **and** mean
  linear-probe accuracy at least 3 points above the random-encoder mean, **and** every
  seed's linear probe above the same seed's random encoder.
- **H2f** (H2c's threshold carried over): mean linear-probe accuracy within 3 points of
  (A)'s 93.6%, i.e. ≥ 90.6%.
- Reported without prediction: feature std, 1%-label and MLP probes, pixel R², the two
  loss terms during training, and the comparison with T3's VICReg (same augmentations).

If (F) fails H2e it is reported as failing. No hyperparameter is changed after seeing a
result unless a further amendment says so and reports both.

## Amendment 4 (T2 scope), written at about 00:22 UTC on 2026-12-27, during the Amendment 3 runs

**What had been seen when this was written:** the T1 JEPA lines for L = 1 (six runs), the
random-encoder re-evaluation for seeds 0, 1, 2, and three training-loss values of
`lejepa_ref` seed 0 (steps 0, 250, 500). No `lejepa_ref` encoder had been evaluated.

**Why.** The timing check behind Amendment 3 was made without pinning the process to one
core. Pinned to one core, `lejepa_ref` takes 1.34 s per step (measured over steps 0–500
of seed 0), i.e. about 89 minutes per seed, because each step encodes 4 × 128 images.
Three seeds would need about 4.5 core-hours. The limit for this work is 2 threads and
about 2 hours in total, shared with the T1 runs.

**Change.** Scope only; no hyperparameter, threshold or step count changes.
- `lejepa_ref` is run for **seeds 0 and 2** (the same two seeds variants (B)–(E) have).
  **Seed 1 is not run.** The requested "at least 3 seeds" is therefore not met.
- H2e and H2f are evaluated on seeds 0 and 2, against the re-evaluated random encoder of
  seeds 0 and 2. The seed-1 random re-evaluation is kept in `results/` and not used.
- The T1 process is paused after its JEPA runs so that the second `lejepa_ref` seed can
  use that core, and resumed for the MAE control afterwards. The T1 runs are unchanged.
- Seed 1 can be added later with `python -m jt.t2_collapse --lejepa-ref 0 1 2`
  (finished seeds are cached).

## Amendment 5: what happened in the Amendment 3–4 runs (written after them)

Execution, in order. Total wall time about 1 h 58 min (00:06–02:04 UTC), never more than
two single-core processes at once.
- T1 JEPA runs (24) completed as registered. Pausing the T1 process (Amendment 4) made
  the job runner kill it instead; this happened after the JEPA groups were saved and
  seconds into the MAE control. `main_converge` was given a resume step (it keeps saved
  objective/depth groups) and the MAE control was then run from its initialisation as a
  separate process, unchanged otherwise. Its log lines are appended to the same log file.
- `lejepa_ref` seeds 0 and 2 completed (4000 steps each). The first process was stopped
  two seconds after it saved seed 0, before seed 1 logged a step.
- **Correction to the analysis code, made after seeing seed 0's result.** `jt/summary.py`
  first tested H2f as |difference from (A)| ≤ 3 points. Amendment 3 defines it as a floor
  ("within 3 points of (A)'s 93.6%, i.e. ≥ 90.6%"). The code was changed to the written
  floor. This matters: (F) is 3.2 points *above* (A), so the two-sided reading says FAIL
  and the registered floor says PASS. Both readings are stated here.
- No hyperparameter of either experiment was changed after any result was seen.

Outcomes against the registered rules (details in README.md and `results/summary.md`):
- **H1d: MIXED.** Of the 69 JEPA features below 0.04 at 400k steps, 50 end in class Z,
  14 in class F (slow dynamics), 5 in class U (not converged within 40M steps). 48 of
  the 50 kicked Z features returned below 10⁻³; 2 (both at L = 1) grew to their ρ.
  MAE control: its 2 features below 0.04 at 400k steps both end in class F.
- **H2e: PASS** on seeds 0 and 2. **H2f: PASS** as registered (floor).
- Not done: `lejepa_ref` seed 1 (Amendment 4).
