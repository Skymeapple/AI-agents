# p047 code

Python 3 with numpy, scipy, pandas, scikit-learn, matplotlib. CPU only.

```sh
cd research/papers/p047
sh code/get_data.sh                                   # German Credit CSV -> data_cache/ (250 kB)
OMP_NUM_THREADS=1 python code/synth.py                # Exp. 1, ~40 s
OMP_NUM_THREADS=1 python code/credit.py               # Exp. 2, main (C = 500/n), ~10 min
OMP_NUM_THREADS=1 N_SPLITS=100 REG=fixed python code/credit.py   # Exp. 2 robustness (C = 1), ~5 min
OMP_NUM_THREADS=1 python code/diag_credit.py          # Exp. 3, ~1 min
python code/paired.py
python code/figures.py                                # figures from saved results
```

| file | what |
|---|---|
| `model.py` | substitution model: gain formula, selection rules, analytic accuracy |
| `synth.py` | Monte Carlo check of Theorem 1 / Corollaries; writes `results/synth_*.{csv,json}` |
| `credit.py` | semi-synthetic test on Statlog German Credit; writes `results/credit_*` |
| `diag_credit.py` | Exp. 3: diagonal vs covariance-aware selection, real vs synthetic labels |
| `paired.py` | paired complementarity minus top-attribution differences (Exp. 2) |
| `figures.py` | `results/fig1_synth_regimes.png`, `fig2_phase.png`, `fig3_credit.png` |

All random seeds are fixed in the scripts. Logs of the runs used in the paper are in
`results/*_log.txt`.
