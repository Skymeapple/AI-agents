# Code for p057: How strongly should an AI state its own opinion?

Requirements: Python 3, numpy, scipy, matplotlib. No network, no GPU.

Run everything (about 20 s on one core) from the paper directory:

    python code/run_all.py

Files:

- `model.py`: closed-form model (losses, natural and optimal weights, thresholds).
- `run_all.py`: Monte Carlo validation of the closed forms with agent-level
  simulation, central cases, Monte Carlo over five question types, robustness
  variants, phase diagrams, optimal-weight curves, global sensitivity (Spearman,
  first-order Sobol by binning) and checks of Propositions 1 and 2.

Outputs (in `results/`):

- `results.json`: every number quoted in the paper.
- `fig1_phase.png`, `fig2_weights.png`, `fig3_sensitivity.png`.

Seed: 20261206 (fixed in `run_all.py`). All parameter ranges are assumptions,
listed in `results.json["ranges"]` and in Section 3.4 of the paper.
