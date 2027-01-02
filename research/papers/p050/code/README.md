# p050 code: how training data shapes a model's beliefs (toy, CPU)

Requirements: Python 3, numpy, scipy, torch (CPU), matplotlib.

Run everything from this directory (total ~10 minutes CPU on one core):

```bash
export OMP_NUM_THREADS=1
python e1_shrinkage.py      # E1: belief = pseudo-count shrinkage of data counts      (~1.5 min)
python e2_recency.py        # E2: recency multiplier rho under late training         (~1 min)
python e2b_replay_limit.py  # E2b: rho -> 1/r as late training converges             (~1 min)
python e3_attribution.py    # E3: attribution methods vs leave-group-out retraining  (~6 min)
python check_prop3.py       # Prop. 3 check on the trained MLP (needs e3 output)     (~10 s)
python make_figs.py         # figures + results/summary.json (no training)
```

Files
- `common.py`   synthetic world (400 entities, 20 clusters, 10 answer values), the
                BeliefNet MLP, the SGD training loop (linear LR decay).
- outputs go to `../results/` (JSON per experiment, `summary.json`, `fig1-3*.png`).

All seeds are fixed in the scripts; reruns reproduce the saved numbers up to
floating-point nondeterminism of torch on CPU.
