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
| T1 | A JEPA learns high-influence (high-ρ) features first; an MAE learns high-covariance features first; depth drives the JEPA effect (Littwin et al. 2024) | **Partly supported.** MAE follows covariance as claimed. The JEPA ρ preference appears and grows with depth, but only when the covariance spread is small. It is weaker than the pre-registered threshold, and the paper's own critical-time formula predicts exactly that. |
| T2 | Collapse is prevented by EMA + stop-gradient; SIGReg can replace both (LeJEPA) | **Only EMA + stop-gradient worked.** Without the EMA, without stop-gradient, or with SIGReg or VICReg on the target tokens in their place, the features were worse than a *random* encoder. |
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
  rather than a different fixed point.

**Reading.** "JEPA prefers influential features" holds in the paper's model only when
feature covariances are similar or the encoder is deep. Under generic initialisation the
effect looks stronger than the theory says.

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
| random encoder (control) | 3 | 34.0 ± 0.7 | — | 78.7% ± 0.3 | 65.6% | 86.9% |

**Results.**
- **Only the full I-JEPA recipe learned anything useful.** Every other variant ended
  *below an untrained encoder*: pretraining destroyed information rather than adding it.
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
- **LeJEPA was not run** because of the time limit (PROTOCOL amendment 2).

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
MNIST is downloaded from the PyTorch S3 mirror on first use and its SHA-256 is checked.

```bash
cd jepa-testbed
python -m pytest -q tests            # 7 fast checks (~15 s)
python -m jt.t1_linear_bias          # T1 wide (~7 min); add --narrow for the narrow distribution
python -m jt.t2_collapse             # T2 (~15 min per run on 4 cores; cached in results/ssl_*.json)
python -m jt.t3_headtohead           # T3 (reuses T2's I-JEPA runs)
python -m jt.t4_planning             # T4 (~1 h; each run cached in results/t4/)
python -m jt.summary                 # every verdict and table above -> results/summary.md
```

## What this adds to the literature review

1. **The theory's own conditions matter.** The depth-driven "JEPA learns influential features"
   result holds only when feature covariances are similar. The paper's formula predicts
   when it fails, but the paper's summary does not say so.
2. **EMA is the load-bearing part of I-JEPA at small scale.** Swapping in SIGReg or VICReg
   at the token level failed, and removing the EMA alone failed too. Claims that a
   regulariser "replaces the heuristics" should be checked in the specific architecture.
3. **The I-JEPA-over-MAE advantage was absent on MNIST.** The published gaps come from
   large models and data, with no independent replication at small scale.
4. **For latent planning, the planning cost is the bottleneck.** A JEPA latent space is
   cheaper to plan in, but it is not automatically a better distance for planning.
