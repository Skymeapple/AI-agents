# Code for "Correlation Sets the Price of Nested Scalable Oversight"

Requirements: Python 3, numpy, scipy, matplotlib, mpmath (tested with numpy 2.5.3, scipy 1.18.1).

    cd code
    python3 experiments.py      # round-1 experiments E1-E8, ~1 minute on one core
    python3 experiments_r1.py   # revision experiments R0-R7, ~4 minutes on 4 cores
    python3 analyze_r1.py       # summary tables -> ../results/r1_tables.json
    python3 experiments_r2.py   # revision-2 experiments S1-S8, ~42 minutes on 4 cores
    python3 public_data.py      # public-data analysis (needs ../data/openllm_v1_correctness.npz), ~2 min
    python3 public_data.py drop 0.9
    python3 experiments_r3.py     # revision-3 experiments T1-T7 (T1 679 s, T2 422 s, T5 640 s, T7 426 s, T6 40 s on 4 cores)
    python3 public_data_r3.py     # revision-3 public-data inference (~9 min)

Reference hardware: 4-core Intel Xeon @ 2.10 GHz. Measured wall times there: S2 930 s,
S4 968 s, S6 513 s, S8 68 s, S5 36 s, the rest < 2 s; public_data.py 134 s (+117 s for
the drop run). The round-2 reviewer measured about 2.6x the round-1 wall times on their
4-core machine.

The data file is derived from the public tinyBenchmarks release (Polo et al., 2024) of
Open LLM Leaderboard v1 per-item correctness:
    curl -O https://raw.githubusercontent.com/felipemaiapolo/tinyBenchmarks/main/tutorials/data/lb.pickle
    python3 public_data.py extract lb.pickle   # restricted unpickler; writes ../data/openllm_v1_correctness.npz
(the lb.pickle we used has sha256 34f44d6a819512ef74d00a95288d252fa679288a10ca167cd97fdbc3aae66437).

* `nso.py` - the model. Elo detection probabilities; window/anchored/full topologies;
  exact DP (`exact_dp`, round 1) and the extended vectorised DP `dp_fast`
  (same-generation copies r, copy correlation rho_s, threshold t, correction
  probability c); Monte Carlo simulators (`monte_carlo`, `monte_carlo_r`, the latter
  with arbitrary across-generation correlation matrices); false-alarm accounting;
  quasi-stationary transition matrix and R_k for Theorem 3.
* `experiments.py` - E1-E8 (unchanged except that the E3 figure draws the
  leading-order curve only where it is <= 0.5).
* `experiments_r1.py` - R0 validation of the extended DP; R1 design study with games
  calibrated to the published Engels et al. (2025) NSO success rates; R2 sensitivity
  over (m_G, m_H, beta); R3 robustness (c, t, false-alarm cost/constraint);
  R4 distance-dependent correlation; R5 Theorem 3 bounds and 60-digit scaling test;
  R6 audit of round-1 E6 claims; R7 same-generation correlation crossover.
* `analyze_r1.py` - aggregates used in the paper.
* `scaling.py` - revision 2: accurate joint-miss probabilities M_r(q, rho), exact window DP
  for stationary and fitted (non-stationary) linear games, chain-r closed forms, minimal-budget
  searches, Lemma 1 and Theorem 3 bounds.
* `experiments_r2.py` - S1 Lemma 1 check; S2 budget-gap exponents; S3 Theorem 3 bound check;
  S4 the Engels et al. fitted linear curves (from their public notebook) and Theorem 4;
  S5 fitted-game design study with expensive anchor checks; S6 persistent stealth;
  S7 reanalysis of round-1 outputs; S8 Theorem 4 checked on random designs.
* `public_data.py` - error dependence among 395 Open LLM Leaderboard models.

Seeds are fixed; Monte Carlo uses 200,000 runs per configuration.
Game parameters are stylised (E1-E8, R3, R7) or calibrated to one published number per
game (R1); they are not the Engels et al. fitted curves.

Revision 3:
* `experiments_r3.py` - T1 two-factor (persistent + fresh) stealth budgets and slopes; T2 2-of-s
  threshold (seeded windows) and false-alarm accounting; T3 Theorem 1 lower bound; T4 Lemma 1
  upper bound; T5 window search widened to k <= 12 on the fitted games (241-node quadrature,
  checked against 1601 nodes); T6/T7 partial collusion gamma > 0 for chain-r and windows.
* `public_data_r3.py` - lineage permutation and sign tests, near-duplicate removal, item/model
  bootstrap CIs for emp/1F, power-law vs geometric decay fits.
* `experiments_r2.py S5AGG` now treats infeasible families as infeasible (A = 16, B = 16 rows: 0/6).
