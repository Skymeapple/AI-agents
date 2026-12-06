# Code for p049: persona selection in a toy transformer

Requirements: Python 3, numpy, scipy, matplotlib, torch (CPU). No network, no GPU.

Reproduce everything (14 runs, two at a time, about 50 minutes on 2 cores):

```
OMP_NUM_THREADS=1 bash run_all.sh
```

One configuration (about 6-7 minutes on one thread):

```
OMP_NUM_THREADS=1 python run_experiment.py --rho 0.5 --seed 0            # post-train persona (+,+,+)
OMP_NUM_THREADS=1 python run_experiment.py --rho 0.9 --seed 0 --pstar 2  # control persona (+,-,+)
python analyze.py                                                         # summary + figures
```

Files

- `persona.py`: the persona-mixture world, the exact Bayesian predictor, the
  evidence-equivalent prior used to test Bayesian persona selection, and a 2-layer GPT.
- `run_experiment.py`: one run = pretrain on the mixture (4000 steps), measure
  calibration against exact Bayes, post-train (SFT) on persona p* restricted to
  8 of 24 topics, track the zero-context profile and fit n_eff, measure
  in-context drift under contrary context, continued neutral training, and the
  persona direction / steering. Writes `results/run_<tag>.json` and `results/log_<tag>.txt`.
- `analyze.py`: aggregates runs into `results/summary.json`, `results/summary.txt`
  and `results/fig1..fig4*.png`.

Every number in the paper is read from `results/summary.txt` / `results/summary.json`.
