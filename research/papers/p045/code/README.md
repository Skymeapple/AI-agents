# p045 code

Requirements: Python 3, numpy, scipy, torch (CPU). All runs are single-threaded.

```
cd code
OMP_NUM_THREADS=1 python exp1_linear.py        # ~8 min  -> results/exp1_linear.json
python summarize1.py                           #         -> results/exp1_summary.txt
OMP_NUM_THREADS=1 python exp1b_gain.py         # ~10 s   -> results/exp1b_gain.json, exp1b_summary.txt
for s in 0 1 2; do OMP_NUM_THREADS=1 python exp2_trained.py $s; done   # ~7 min each -> results/exp2_trained_seed{s}.json
python summarize2.py                           #         -> results/exp2_summary.txt
```

- `exp1_linear.py`: exact linear-readout model; analytic vs Monte Carlo edit error for seven read/write edits.
- `exp1b_gain.py`: gain sweep between the fidelity-optimal (LMMSE) and erasure-complete (LEACE) linear edits.
- `exp2_trained.py`: trained ReLU network with a superposed bottleneck; activation edits, a rank-one weight
  edit, SAE-latent ablation and gradient fine-tuning, scored against the network's own counterfactual output.
- Every number in `paper.md` is taken from the `*_summary.txt` files.
