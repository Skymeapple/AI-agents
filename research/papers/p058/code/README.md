# Code for "Honest Selectivity: Delivery Tact as a Complement to Disclosure"

Requirements: Python 3, numpy, scipy, matplotlib (no network, no GPU).

Run everything (about 40 s on one CPU core), from the paper directory:

    python3 code/run_all.py

Files
- `model.py`  — the model: binary closed form (Prop. 2), LP concavification on a
  posterior grid for finite-state problems, policy statistics.
- `run_all.py` — experiments E1–E6; writes to `results/`:
  - `summary.json` — every headline number quoted in the paper
  - `E2_scenarios.csv` — illustrative scenarios (Table 2)
  - `E3_sycophancy_curves.json`, `E3b_sycophancy_robustness.json` — proxy-reward results
  - `E4_heterogeneity_curves.json` — value of asking the user
  - `E5_triage.json` — three-state optimal policies for each (eta, tau)
  - `fig_main.png` — Figure 1
  - `run_log.txt` — console output of the last run

The random seed is fixed (20261206). All parameters other than the loss-aversion
coefficient lambda = 2.25 (Tversky & Kahneman 1992) are assumed illustrations.
