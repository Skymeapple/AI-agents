# p002 — Early stopping halves the reach of pass@k extrapolation: sharp limits for forecasting test-time compute

Paper: `paper.md`.  All numbers in the paper come from the scripts below; outputs are in `results/`.

## Requirements
Python 3 with numpy, scipy, pandas, matplotlib, plus `python-sat` (exact SAT labels) and `cvxpy`
(lower bounds, uses the bundled CLARABEL solver); gcc for the WalkSAT generator.

    pip install python-sat cvxpy
    gcc -O3 -o code/walksat code/walksat.c

## Run (about 45 CPU-minutes total on 4 cores)
    cd code
    python3 exp_theory.py          # E_n for pass@k / majority / verifier ceiling / best-of-k; duality check; fig_theory.png
    python3 exp_theory_check.py    # Newman-Rivlin sandwich, closed form of Thm 3, horizon table
    python3 exp_design.py          # finite-task upper (certified estimator) and lower (chi^2 Le Cam) bounds; fig_design.png
    python3 run_walksat.py         # 3 configs x 240 random 3-SAT instances x 10,000 WalkSAT runs (+ MiniSat labels)
    python3 exp_walksat.py         # counterfactual fixed-n evaluations; walksat_summary.csv; fig_walksat.png
    python3 exp_synthetic.py       # misspecification/coverage study; synthetic_summary.csv
    # revision r1 (set OMP_NUM_THREADS=1):
    python3 exp_minimax.py         # finite-task minimax bracket (Hellinger modulus, Chernoff upper / Pratt lower); ~40 min on 3 cores
    python3 exp_baselines.py       # ZIBB / Beta mixtures / BIC / dynamic sampling on WalkSAT + synthetic; capped-design cost; ~50 min
    python3 exp_efficiency.py      # coverage split (two-sided vs pass@inf), box vs CLT, bootstrap coverage by M
    python3 exp_llm.py             # Large Language Monkeys (MATH, Pythia) analysis; ~20 min

    # revision r2 (set OMP_NUM_THREADS=1):
    python3 exp_theorem5.py        # checks of Theorem 5 (Markov constant, extremal pair, explicit converse horizon)
    python3 exp_horizon_law.py 8 16 32 64; python3 exp_horizon_law.py 128; python3 exp_horizon_law.py merge
                                   # bracket on k = s*n grid, M up to 1e8 (~1.5 h on a shared 4-core machine)
    python3 exp_block_law.py       # block-estimator (Theorem 5a) achievable horizons, n <= 1024, M <= 1e12
    python3 build_bon.py /path/to/best_of_n_jailbreaking   # BoN table from raw logs (see below)
    python3 exp_realdata.py bon; python3 exp_realdata.py math   # BoN + MATH: box/block intervals, local lower bounds
    python3 exp_bon_boot.py; python3 exp_llm_boot.py           # prompt/problem-level bootstraps
    python3 exp_capped_fair.py     # budget-matched capped-design comparison
    python3 analyze_r2.py          # summaries (r2_summary.json, horizon_law_table.csv, ...) and fig_horizon/fig_bon

    # revision r3 (set OMP_NUM_THREADS=1):
    python3 exp_poisson.py         # Poisson (n -> inf) limit bracket, exponents (Theorem 6, Prop. 7, elbow); ~10 min on 2 cores
    python3 exp_elbow_data.py      # free zone k < 2n on MATH/Pythia and BoN (Prop. 7(ii)); ~5 min
    python3 exp_bon_fp.py          # BoN grader false-positive sensitivity (Hughes et al. Table 11 rates)
    python3 fig_elbow.py           # Figure 4 and poisson_horizon.csv (needs poisson_bounds.csv, poisson_exponents.csv)
    # also rerun in r3: exp_theorem5.py (SV_bound fix), exp_llm_boot.py (bootstrap mean + BC interval),
    # exp_capped_fair.py and exp_block_law.py (block.py now adds a floating-point rounding term to the bias)

    # revision r4 (set OMP_NUM_THREADS=1):
    DDEPTH=32 python3 exp_design_reach.py   # FULL vs first-success designs at depth 32: minimax brackets, M = 1e2..1e8 (~5 min, 4 cores)
    DDEPTH=64 python3 exp_design_reach.py   # same at depth 64 (~10 min)
    python3 exp_design_reach.py tv          # TV-modulus LP check of Theorem 7(a) / Proposition 9 (~10 min)
    python3 fig_reach.py                    # Figure 5 and design_reach_horizon.csv
    python3 exp_design_data.py              # design effect on MATH/Pythia and BoN (~3 min)
    python3 exp_elbow_data.py               # rerun: adds s = 2.5, 3; excludes BoN cells at s = 1 (truth = data)

BoN data: `data/bon_text_first_success.csv` is built by `build_bon.py` from
`data/raw_data/best_of_n_jailbreaking/*_text_t1.0_n10000.jsonl` of the same Schaeffer et al. repository (commit cd078ae),
which redistributes the text-modality runs of Hughes et al. (2024).  `oracle_cheb.py` is an unsuccessful
re-conditioning attempt for the oracle LPs (reported in the paper); `exp_local.py` provides the local lower bound.

LLM data: `results/llm_monkeys_math_pythia_counts.csv` (7 Pythia models x 128 MATH problems, number of correct samples out
of 10,000) was extracted from `data/processed_data/large_language_monkeys_original_pass_at_k.parquet` (rows with
Scaling Parameter == 1) of github.com/RylanSchaeffer/KoyejoLab-Large-How-Do-Language-Monkey-Power-Get-Their-Power
(commit cd078ae), which was built from the Hugging Face dataset ScalingIntelligence/monkey_business (Brown et al. 2024).
`exp_llm.py` needs `pyarrow` only if you re-extract from the parquet file.

`results/instances/` (CNF files) is regenerated by `run_walksat.py` (seeded) and was deleted to save space;
the run matrices themselves are stored in `results/walksat_*.npz`.

## Files
- `code/ttc.py` — library: Bernstein basis, best-approximation LP, sharp identified-set LPs, certified linear
  estimator (`LinearCertificate`), simultaneous Clopper-Pearson box interval (`box_interval`), beta-binomial and
  power-law baselines.  (`split_bounds*` are exploratory sample-splitting variants that were inferior and are not used in the paper.)
- `code/walksat.c` — minimal WalkSAT/SKC generator.
- `code/block.py` — the block estimator of Theorem 5(a) (design, rigorous bias, exact range, intervals).
