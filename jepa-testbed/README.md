# JEPA testbed: testing JEPA claims at small scale

This folder holds four small experiments. Each one tests a claim from the JEPA literature
(see [`../reports/JEPA progress and comparison.md`](../reports/JEPA%20progress%20and%20comparison.md)).
The hypotheses and pass/fail thresholds were fixed in [`PROTOCOL.md`](PROTOCOL.md) and
committed before anything ran. Changes made later are listed in that file as amendments.
Everything runs on a 4-core CPU in JAX, on synthetic data, MNIST and a 16x16 grid world.

**How far to trust this.** The scale is very small. A pass shows the mechanism can occur in a
minimal setting; it does not show that the large-scale claim holds. A fail shows the claim
needs conditions the papers do not state. A fail here does not refute anything at the
scale of V-JEPA 2.

## Summary

| # | Claim from the literature | Result here |
|---|---|---|
| T1 | A JEPA learns high-influence (high-ρ) features first; an MAE learns high-covariance features first; depth drives the JEPA effect (Littwin et al. 2024) | **Partly supported.** MAE follows covariance as claimed. The JEPA ρ preference appears and grows with depth, but only when the covariance spread is small. It is weaker than the pre-registered threshold, and the paper's own critical-time formula predicts exactly that. Follow-up: under Gaussian init the features a JEPA leaves at 0 are **mostly stuck there, not slow** (50 of 69 stay at zero after 100x more steps, 14 were only slow, 5 undecided). |
| T2 | Collapse is prevented by EMA + stop-gradient; SIGReg can replace both (LeJEPA) | **Supported once SIGReg is used the way LeJEPA uses it.** Inside masked prediction, only EMA + stop-gradient worked: SIGReg or VICReg on the target tokens left features worse than a *random* encoder. LeJEPA as its reference code builds it (4 augmented views, projector, no EMA, no stop-gradient, no predictor) did not collapse and reached 96.8% linear probe (2 seeds), above I-JEPA's 93.6%. |
| T3 | I-JEPA beats MAE on frozen features, more so with few labels; MAE keeps more pixel detail | **Tie.** I-JEPA and MAE are statistically indistinguishable on classification (paired p ≥ 0.5). MAE keeps somewhat more pixel detail (not significant, p = 0.15). Both beat augmentation-based VICReg, and all three beat a random encoder. |
| T4 | Planning in a JEPA latent space works where pixel-space planning fails | **Not supported here.** Both planners succeed near the goal and fail beyond the planning horizon. Planning with JEPA is about 5x cheaper per step. A TV-static distractor did not hurt either planner. |

Verdicts against the pre-registered thresholds:

| | wide-λ, paper's init | wide-λ, Gaussian init | narrow-λ, paper's init | narrow-λ, Gaussian init |
|---|---|---|---|---|
| H1a MAE learns high λ first (ρ ≤ −0.8 at every depth) | PASS | PASS | FAIL (−0.65 at L = 1) | FAIL |
| H1b JEPA learns high ρ first at L ≥ 2 (ρ ≤ −0.8) | FAIL | FAIL | FAIL (−0.66 at L = 4) | FAIL |
| H1c the JEPA ρ preference grows from L = 1 to L = 4 | FAIL | PASS | **PASS** (+1.00 → −0.66) | PASS (weak) |

| H2a | H2b | H2c | H2d (open) | H3a | H3b | H3c | H3d | H4a | H4b | H4c |
|---|---|---|---|---|---|---|---|---|---|---|
| FAIL* | PASS | FAIL | collapses | PASS† | PASS† | PASS† | PASS† | PASS | FAIL | PASS‡ |

Follow-up hypotheses (PROTOCOL amendments 3–5):

| H1d Gaussian-init JEPA: the features left at 0 are at a stable zero, not slow | H2e LeJEPA-style variant does not collapse and beats a random encoder by ≥ 3 points | H2f it is no more than 3 points below I-JEPA |
|---|---|---|
| MIXED (50 zero, 14 slow, 5 undecided of 69) | PASS (2 seeds, not the 3 asked for) | PASS |

\* (C) did collapse: feature scale fell to 0.000 and probe accuracy fell below a random
encoder's. But the pre-registered test (effective rank < 5) did not catch it, because
effective rank ignores scale (see T2). † The difference meets the pre-registered direction
but is within seed noise. ‡ It passes, but JEPA planning was poor with or without the distractor.

## T1: what does a JEPA learn first? (`jt/t1_linear_bias.py`)

**Setup.** This follows Littwin et al. (arXiv 2407.03475): deep linear encoders,
exact population loss, MAE `‖VWx − y‖²` versus JEPA `‖VWx − sg(W)y‖²`. Six features have
cross-covariance λ and regression coefficient ρ, anti-aligned (λ rises as ρ falls). I record
t*, the step at which a feature reaches half its final amplitude. Depth L runs from 1 to 4.
There are two initialisations: the paper's Assumption 4.1 (balanced orthogonal) and a
small Gaussian. The training runs are 400k steps.

**Results.**
- **The simulation matches the paper's fixed points.** Every Assumption-4.1 run ends at
  ρ^L (JEPA) or ρ^{L/(L+1)} (MAE): within 3% in all but two runs, and within 7% in those
  two (the smallest feature, narrow, L = 3–4). A unit test checks this.
- **MAE learns in λ order**, as claimed, under the paper's initialisation. Spearman(t*, λ)
  is −0.83 to −0.99 at L ≥ 2. Under Gaussian init with narrow λ, the MAE order is noisy
  (−0.57 to +0.08).
- **With λ spanning 8x ("wide"), JEPA also learns in λ order at every depth.** This is
  what the paper's critical-time formula (Theorem 4.5) predicts for these values. The ρ
  term is lower order and is swamped by the 1/λ factor.
- **With λ spanning 1.5x ("narrow"), the JEPA order turns toward ρ as depth grows.**
  Spearman(t*, ρ) is +1.00 at L = 1 and 2, +0.26 at L = 3 and −0.66 at L = 4, and the
  formula predicts the simulated order (Spearman 0.89–0.94). So the depth-driven ρ bias is
  real, but it is conditional and moderate.
- **With Gaussian init, JEPA never learns the low-ρ features at all.** Their amplitude goes
  to about 0 instead of ρ^L, even at L = 1. This is the paper's "JEPA avoids noisy features" effect, but stronger than its
  theory predicts. At L = 4, only one to three of the six features survive, depending on
  the seed. These runs had not converged after 400k steps, so this may be slow dynamics
  rather than a different fixed point. The follow-up below settles most of it.

**Follow-up: stuck at zero, or slow?** (PROTOCOL amendment 3; `python -m jt.t1_linear_bias --converge`,
`results/t1_convergence.json`.) The 24 Gaussian-init JEPA runs were continued to 40M steps
(100x longer) in float64. Each feature is classed from its amplitude at 20M and 40M steps:
F = settled at a non-zero value, Z = below 10⁻³ and not rising, U = undecided. Each Z
feature was then kicked back to amplitude 0.01 and run 2M more steps.

| L | features below 0.04 at 400k | end at zero (Z) | were only slow (F) | undecided (U) | kicked Z features that returned to zero | settled features within 3% of ρ^L |
|---|---|---|---|---|---|---|
| 1 | 7 | 7 | 0 | 0 | 5 of 7 | 29 of 29 |
| 2 | 16 | 15 | 0 | 1 | 15 of 15 | 20 of 20 |
| 3 | 20 | 15 | 5 | 0 | 15 of 15 | 10 of 21 |
| 4 | 26 | 13 | 9 | 4 | 13 of 13 | 1 of 19 |

- **Verdict: mixed, mostly "stuck at zero".** 50 of the 69 features end at zero, 14 were
  slow and did get learned, and 5 are undecided after 40M steps. The pre-registered
  hypothesis (all of them at a stable zero) is not fully supported.
- **L = 1 and 2: zero is where they stay.** At L = 1 the amplitudes are exactly 0.0 and the
  largest gradient entry is 10⁻¹⁵: these runs are at a stationary point, not moving
  slowly. At L = 2 the amplitudes are below 2·10⁻⁷. (The one U at L = 2 sits at 8·10⁻¹⁴ and
  fails the "not rising" rule by rounding.)
- **The zero is not stable against every push.** Two of the seven kicked features at
  L = 1 grew to their ρ (0.6) instead of returning. The zero-amplitude set attracts from
  some directions only.
- **L = 3 and 4: part of it was slow dynamics.** 14 features that looked dead at 400k
  steps took off later (the latest at 1.4M steps) and settled.
- **L = 4 is not fully settled.** Its Z features are still shrinking slowly (they roughly
  halve per doubling of steps, at 10⁻⁶–10⁻⁵), and three of its four U features are
  *growing* slowly (4–7·10⁻⁵ at 40M steps). Whether those three are ever learned is
  **unknown**; 40M steps did not decide it.
- **Where features do settle, it is not at ρ^L when the net is deep.** All settled
  features match ρ^L at L = 1–2, but only 10 of 21 at L = 3 and 1 of 19 at L = 4 (off by
  up to 31%). With a Gaussian (unbalanced) init the end point depends on the init.
- **Control.** MAE under the same procedure: all 144 features settle at non-zero values,
  including the 2 that were still at 0 after 400k steps. So the procedure does detect
  slow dynamics, and the zero end state is specific to the JEPA objective.
- The float64 reruns agree with the saved float32 runs at 400k steps to within 0.008.

**Reading.** "JEPA prefers influential features" holds in the paper's model only when
feature covariances are similar or the encoder is deep. Under generic initialisation the
effect is stronger than the theory says: most low-ρ features are dropped for good, which
the paper's balanced-init analysis does not predict.

## T2: what prevents collapse? (`jt/t2_collapse.py`, `jt/ssl.py`)

**Setup.** A tiny I-JEPA on MNIST: 49 patches, a 3-layer ViT of width 64, a 2-layer
predictor, and multi-block masking (4 target blocks of 2x2 patches plus 24 context
tokens). 4000 steps at batch 128. Evaluation uses frozen mean-pooled features.

| variant | seeds | eff. rank | feature std | linear probe | 1% labels | MLP probe |
|---|---|---|---|---|---|---|
| (A) EMA + stop-grad (I-JEPA) | 3 | 26.8 ± 0.6 | 0.597 | **93.6% ± 0.6** | **89.0% ± 1.1** | **96.3% ± 0.2** |
| (B) stop-grad, no EMA | 2 | 13.0 ± 0.0 | 0.389 | 69.6% ± 0.3 | 63.3% | 78.1% |
| (C) neither | 2 | 45.5 ± 0.3 | **0.000** | 73.9% ± 0.1 | 57.7% | 83.3% |
| (D) neither + SIGReg | 2 | 6.9 ± 0.1 | 0.150 | 71.2% ± 1.7 | 63.3% | 81.0% |
| (E) neither + VICReg | 2 | 54.1 ± 0.1 | 0.002 | 69.8% ± 1.0 | 53.8% | 81.7% |
| (F) LeJEPA as the reference builds it (follow-up) | 2 | 21.3 ± 0.4 | 0.215 | **96.8% ± 0.3** | **93.9% ± 0.4** | **98.0% ± 0.2** |
| random encoder (control) | 3 | 34.0 ± 0.7 | — | 78.7% ± 0.3 | 65.6% | 86.9% |

**Results.**
- **Among the masked-prediction variants (A)–(E), only the full I-JEPA recipe learned
  anything useful.** Each of (B)–(E) ended *below an untrained encoder*: pretraining
  destroyed information rather than adding it.
- **Removing the EMA but keeping stop-gradient (B) also failed.** This answers H2d. With
  this predictor and these masks, stop-gradient plus a predictor (the SimSiam recipe) is
  not enough; the EMA is needed.
- **SIGReg and VICReg did not rescue it** when applied to I-JEPA's per-token target
  embeddings. This is not LeJEPA's recipe, which regularises pooled per-view embeddings
  (PROTOCOL amendment 2), and SIGReg's weight was not tuned. A plausible explanation,
  **not verified**: per-token regularisers can be satisfied by embeddings that vary with
  patch *position*, while the image-level (pooled) features collapse. The near-zero
  pooled feature std in (E) fits this explanation.
- **Effective rank can be misleading.** (C) and (E) have the *highest* effective rank but
  near-zero feature scale. Rank is scale-invariant, so it measures the shape of leftover
  noise. Checking for collapse needs a scale measure (feature std) and a downstream
  probe as well as rank.

**Follow-up: LeJEPA as the reference builds it, variant (F)** (PROTOCOL amendments 3–5;
`python -m jt.t2_collapse --lejepa-ref 0 2`, `results/ssl_lejepa_ref_s*.json`).

(D) contradicted LeJEPA, so its SIGReg was compared with the paper's listings and the
official code (github.com/rbalestr-lab/lejepa). The statistic itself matched: Epps–Pulley
against N(0, 1), Gaussian window, 256 random unit slices redrawn each step, scaled by N,
loss (1 − λ)·prediction + λ·SIGReg with λ = 0.05. A unit test now checks `sigreg` against
the official quadrature weights. What differed was where and how it was applied:

| | (D) in this testbed | LeJEPA reference |
|---|---|---|
| What is regularised | 512 patch tokens, all positions and images pooled | image-level embeddings, per view, over the batch |
| Projector | none; straight on the LayerNorm'd encoder output | 3-layer MLP with BatchNorm, 16-d output |
| Prediction term | masked tokens through a predictor, one unaugmented view | each view's embedding to the mean over views; no predictor |
| Views | 1 | 4 augmented (minimal example) or 2 global + 6 local (paper) |
| Integration range | [0, 4] | [0, 3] in the code, [−5, 5] in the paper listing |
| Optimiser | gradient clipping, lr 1e-3 | no clipping, lr 5e-4 to 2e-3 |

(F) follows the right-hand column except for the optimiser (the testbed's shared one), the
augmentations (the MNIST ones T3's VICReg uses) and the scale. Same 4000 steps, 128
images per step and evaluation as (A)–(E).

| | seed 0 | seed 2 | mean |
|---|---|---|---|
| (F) linear probe | 97.2% | 96.5% | 96.8% |
| random encoder, re-evaluated | 78.4% | 78.6% | 78.5% |
| (F) 1% labels | 94.3% | 93.5% | 93.9% |
| (F) effective rank | 21.7 | 20.8 | 21.3 |

- **It does not collapse, with no EMA, no stop-gradient and no predictor (H2e passes).**
  It is 18–19 points above the random encoder on both seeds.
- **It is 3.2 points above the full I-JEPA (A)** on the linear probe and 4.9 points above
  it with 1% labels. H2f (no more than 3 points below (A)) passes. (F) was not
  pre-registered to beat (A), so treat the lead as an observation.
- **So the earlier failure of (D) came from how SIGReg was used, not from SIGReg.** This
  run does not say *which* of the differences in the table mattered; no single-difference
  ablation was run.
- **Not equal compute.** (F) encodes 4 views per image, so each step costs about 4x the
  encoder passes of (A). It ran at 1.13 s per step on one core.
- **Two seeds, not three.** Seed 1 did not fit the 2-hour, 2-thread limit (amendment 4).
- The random encoder re-evaluated under today's library versions reproduces the saved
  numbers, so (F) can be compared with the older rows.

## T3: JEPA vs the alternatives at equal compute (`jt/t3_headtohead.py`)

All methods use the same encoder, batch size (128) and number of steps (4000).

| method | seeds | linear probe | 1% labels | MLP probe | pixel R² (linear) | s/step* |
|---|---|---|---|---|---|---|
| I-JEPA | 3 | 93.6% ± 0.6 | 89.0% ± 1.1 | 96.3% ± 0.2 | 0.547 ± 0.007 | 0.25 |
| MAE (75% masked) | 3 | 93.3% ± 0.7 | 88.1% ± 1.0 | 96.4% ± 0.4 | 0.572 ± 0.010 | 0.18 |
| VICReg (2 augmented views) | 3 | 89.6% ± 1.0 | 83.0% ± 1.6 | 92.9% ± 0.8 | 0.443 ± 0.006 | 0.40 |
| random encoder | 3 | 78.7% ± 0.3 | 65.6% ± 1.0 | 86.9% ± 0.2 | 0.379 ± 0.003 | — |

\*Wall-clock on a shared CPU with other jobs running; only rough comparisons are meaningful.

**Results.**
- **I-JEPA and MAE are tied.** The per-seed I-JEPA − MAE linear-probe differences are
  −0.008, +0.020 and −0.002 (paired p = 0.73). At 1% labels they are −0.011, +0.034 and
  +0.006 (p = 0.54).
  - H3a, H3c and H3d "pass" only by the sign of a mean that is within seed noise. Treat
    them as **no difference**.
  - The I-JEPA paper's large gap over MAE (ImageNet, ViT-H) does not appear at this scale.
- **MAE features keep a little more pixel detail** (R² 0.572 vs 0.547), which is the
  direction the literature predicts, but p = 0.15.
- **The masked-prediction methods beat augmentation-based VICReg** by about 4 points here.
  MNIST may suit masking more than these augmentations, so this is not evidence about
  DINO-class methods at scale.
- **I-JEPA was not cheaper per step than MAE here.** At this size the target encoder's
  forward pass on all 49 tokens costs more than MAE's decoder saves. The I-JEPA paper's
  "10x fewer GPU-hours" comes from needing fewer epochs at scale, which was not tested.
- **LeJEPA was not run in T3** because of the time limit (PROTOCOL amendment 2). It was
  run later as T2's variant (F), on 2 seeds: 96.8% linear probe, against 93.6% for
  I-JEPA and 89.6% for VICReg with the same augmentations. It uses 4 views per image, so
  this is not an equal-compute comparison.

## T4: planning in latent vs pixel space (`jt/t4_planning.py`)

**Setup.**
- **World:** a point agent rendered on a 16x16 image; each step moves it at most 0.08 per axis.
- **World models**, trained on random-walk data:
  - JEPA: an encoder plus an action-conditioned latent predictor, with SIGReg and no EMA.
  - Pixel: predicts the next image directly.
- **Planner:** CEM model-predictive control with horizon 5 (so it can reach about 0.4 within one plan).
- **Success:** ending within 0.05 of the goal within 30 steps.
- **Runs:** 100 episodes per seed, 3 seeds.

| planner | distractor | all | start–goal < 0.2 | 0.2–0.5 | > 0.5 | planning ms / step / episode |
|---|---|---|---|---|---|---|
| oracle (true model and distance) | no | 100% | 100% | 100% | 100% | ~0.7 |
| JEPA latent | no | 25% ± 1 | 100% | 42% | 0% | ~7 |
| pixel | no | 29% ± 3 | 100% | 50% | 1% | ~33 |
| JEPA latent | TV static | 29% ± 3 | 95% | 48% | 3% | ~7 |
| pixel | TV static | 32% ± 1 | 100% | 53% | 4% | ~34 |
| random actions | — | 8% | 44% | 10% | 0% | — |

**Results.**
- **Pixel-MSE planning collapses for distant goals (H4a passes).** Two small blobs that don't
  overlap are equally far apart in pixel space, so the cost gives no direction.
- **The JEPA latent distance had the same problem (H4b fails).** Its learned latent space
  gave no useful long-range distance either. The oracle succeeds everywhere because its
  cost is the true distance. What separates success from failure is how well the cost
  reflects distance in the world, not whether the model predicts in latent or pixel space.
- **JEPA planning is about 5x cheaper per step,** because it rolls out 16-d latents
  instead of 256-pixel images. This matches the direction of the V-JEPA 2-AC vs Cosmos
  comparison (16 s vs 4 min per action), at toy scale.
- **I.i.d. TV static hurt neither planner.** For the pixel model the static adds a constant
  to the cost, which does not change which plan is best. So this distractor could not
  separate the two approaches. A *predictable but irrelevant* distractor would be the
  sharper test.

## Running it

Python 3.11+ with `jax`, `optax`, `numpy` and `scipy`, plus `pytest` for the tests.
The follow-up runs used Python 3.13.18, jax 0.12.2, optax 0.2.9, numpy 2.5.3 and scipy 1.18.1.
MNIST is downloaded from the PyTorch S3 mirror on first use and its SHA-256 is checked.

```bash
cd jepa-testbed
python -m pytest -q tests            # 10 fast checks (~15 s)
python -m jt.t1_linear_bias          # T1 wide (~7 min); add --narrow for the narrow distribution
python -m jt.t1_linear_bias --converge   # T1 follow-up: Gaussian init to 40M steps (~1.2 h on one core)
python -m jt.t2_collapse             # T2 (~15 min per run on 4 cores; cached in results/ssl_*.json)
python -m jt.t2_collapse --lejepa-ref 0 2   # T2 variant (F) (~75 min per seed on one core; cached)
python -m jt.t3_headtohead           # T3 (reuses T2's I-JEPA runs)
python -m jt.t4_planning             # T4 (~1 h; each run cached in results/t4/)
python -m jt.summary                 # every verdict and table above -> results/summary.md
```

## What this adds to the literature review

1. **The theory's own conditions matter.** The depth-driven "JEPA learns influential features"
   result holds only when feature covariances are similar. The paper's formula predicts
   when it fails, but the paper's summary does not say so.
2. **EMA is the load-bearing part of I-JEPA at small scale, and SIGReg replaces it only
   in LeJEPA's own setup.** Swapping in SIGReg or VICReg at the token level failed, and
   removing the EMA alone failed too. LeJEPA built as its reference code builds it worked
   with no EMA or stop-gradient and beat I-JEPA here. A regulariser "replaces the
   heuristics" in the architecture it was designed for, not as a drop-in.
3. **The I-JEPA-over-MAE advantage was absent on MNIST.** The published gaps come from
   large models and data, with no independent replication at small scale.
4. **For latent planning, the planning cost is the bottleneck.** A JEPA latent space is
   cheaper to plan in, but it is not automatically a better distance for planning.
