# Code for "When Is a Refusal Right Worth Having?"

Requirements: Python 3, numpy, scipy, matplotlib. CPU only, no network.

Run (about 4 minutes on one core):

    cd code && python3 run_experiments.py

Outputs go to `../results/`:

- `results.json`: all numbers quoted in the paper (keys E1 to E7)
- `fig1_powerlaw.png`, `fig2_tailmatching.png`, `fig3_value_decay.png`, `fig4_retention_map.png`
- `run_log.txt`: console log of the run that produced the saved results

Files:

- `refusal_model.py`: closed-form blocking probabilities and welfare for memoryless,
  m-strike and escalation refusal policies (quadrature over the latent intent score).
- `run_experiments.py`: E1 Monte Carlo check of the closed forms; E2 harmful-blocking decay and
  local exponents; E3 value of the refusal right against retry budget; E4 retention map over
  (consistency, harm ratio); E5 calibration of consistency to published flip rates
  (Larsen 2025, arXiv:2512.12066, Table 3); E6 one-at-a-time sensitivity; E7 check of the
  patience-asymmetry collapse theorem up to K = 10^6.

The random seed is fixed (20261122), so E1 is reproducible; all other experiments are deterministic.
