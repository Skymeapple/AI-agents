# p048 code

CPU only. Python 3 with numpy, scipy, matplotlib and torch (`pip install torch`).

```bash
cd research/papers/p048/code
python sim.py          # synthetic validation + Proposition 1 check  (~10 s)
./run_all.sh           # 15 training runs, two parallel queues        (~30 min wall)
python analyze.py      # diagnostics, tables and figures              (~1 min)
```

Files

- `train.py` – small 2-layer transformers on two tasks (`mem`: Zipf memorisation of
  random 6-token codes; `mqar`: multi-query associative recall, 4 answer tokens).
  Logs teacher-forced log-probabilities of every answer token for every evaluation
  item at geometrically spaced checkpoints (`results/runs/*.npz`).
- `diagnostics.py` – the statistics used in the paper: first crossings, 10–90 % width,
  the forecast error `eps` of the emergence point, and the drop concentration `D`
  (with its normalised form `E`).
- `sim.py` – five synthetic regimes with known ground truth → `results/sim_summary.json`,
  `results/fig_sim.png`.
- `analyze.py` – applies the diagnostics to every run → `results/summary.json`,
  `results/table_runs.csv`, `results/table_cross_size.csv`, `results/fig_mem.png`,
  `results/fig_mqar.png`.

All runs use `OMP_NUM_THREADS=1` and one torch thread; seeds are fixed in the commands
in `run_all.sh`, so reruns reproduce the numbers up to floating-point nondeterminism.
