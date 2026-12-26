# Code for p056 — displacement–bridging model of human–AI emotional relationships

Requirements: Python 3, numpy, scipy, matplotlib. CPU only, no network.

```
cd code
python3 run_all.py        # E1–E7, ~4 min; writes ../results/results.json and fig1–fig6
python3 e8_robustness.py  # E8, ~2 s; writes ../results/e8_robustness.json
```

- `model.py` — the model (social-capital law of motion, myopic AI-time choice, steady states, simulator).
- `run_all.py` — experiments E1 (bifurcations), E2/E2b (phase diagrams, local harm criterion check),
  E3 (time paths, sign-flip weeks), E4 (heterogeneous population), E5 (platform design: engagement vs
  welfare), E6 (forward-looking vs myopic user, value iteration), E7 (what RCTs, cross-sections,
  cross-lagged panels and randomized-availability designs would estimate).
- `e8_robustness.py` — 20,000 random parameter draws: frequency of long-run harm, distribution of the
  week at which harm first appears, and a check of the Proposition 4 detection-delay lower bound.

All parameters are assumed (not estimated); see Section 3.4 of `../paper.md` for rationale.
Seeds are fixed, so reruns reproduce `results/` exactly.
