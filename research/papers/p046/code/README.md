# Code for p046: accuracy vs. causal grounding of self-reports

Requirements: Python 3, numpy, matplotlib, torch (CPU; `pip install torch`).

Run from this directory:

```
export OMP_NUM_THREADS=1
python theory_check.py          # Props. 2-3, a few seconds  -> ../results/theory_check.json
python exp_nn.py 0 3 &          # seeds 0,1,2 (about 5-8 CPU-minutes per seed)
python exp_nn.py 3 6            # seeds 3,4,5                 -> ../results/nn_seed<k>.json
wait
python exp_traj.py             # E4, 3 seeds, about 4 CPU-minutes -> ../results/traj.json
python analyze.py               # -> ../results/summary.json, tables.md, fig1-4 *.png
```

Files

- `theory_check.py`: Monte-Carlo check of the closed-form least-squares weight on the
  internal route (Prop. 2), of the interventional error, and of the gradient-descent
  split between two exact routes (Prop. 3).
- `exp_nn.py`: the small-network experiments E1 (grid over internal noise sigma,
  access noise tau, bypass depth), E2 (degenerate case, route scale and optimiser),
  E3 (self-model trained first), with activation-patching and weight-edit evaluation.
  `STEPS` env var overrides the number of reporter training steps (default 2500).
- `exp_traj.py`: E4, grounding against reporter training time up to 20,000 steps.
- `analyze.py`: aggregation over seeds, tables and figures.

All randomness is seeded; numbers in `paper.md` are read from `results/summary.json`,
`results/tables.md`, `results/traj.json` and `results/theory_check.json`.
