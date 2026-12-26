# Code for p044: swap-and-closure test for units of interpretation

Requirements: Python 3, numpy, torch (CPU), matplotlib. Everything is seeded and runs on one core.

Run from this directory:

```
export OMP_NUM_THREADS=1
python3 exp_a_swap.py        # ~3 min  -> ../results/exp_a_swap.json
python3 exp_b_closure.py     # ~9 min  -> ../results/exp_b_closure.json
python3 exp_b2_completion.py # ~1.5 min -> ../results/exp_b2_completion.json
python3 exp_c_trained.py     # ~6 min  -> ../results/exp_c_trained.json
python3 analyze.py           # tables -> ../results/summary.txt, figures -> ../results/fig*.png
```

Files:

- `common.py` – ground-truth factor model (24 factors in 12 pairs, embedded in 32 dimensions),
  the two hand-built readers (`sum`, `single`), the ReLU SAE / transcoder and its trainer, metrics.
- `exp_a_swap.py` – Experiment A: swap the data with the model fixed, or the model with the data
  fixed, and compare the resulting units as functions on a common probe set.
- `exp_b_closure.py` – Experiment B: splice SAE reconstructions into the readers; compare
  faithfulness on the fitting distribution with faithfulness on isolated-factor and co-firing probes.
- `exp_b2_completion.py` – Proposition 3 check (analytic merged dictionary) and the off-support
  completion that trained SAE encoders actually pick.
- `exp_c_trained.py` – Experiment C: an MLP trained on the correlated data; when does the model
  tell a pair apart while the units fitted on the same data do not.

Every number in `paper.md` is taken from `../results/summary.txt`.
