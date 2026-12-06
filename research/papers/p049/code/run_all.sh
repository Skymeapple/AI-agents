#!/bin/bash
# Runs all configurations two at a time, then the analysis.
# Main: 3 pretraining correlations x 4 seeds, post-training persona (+,+,+).
# Control: post-training persona (+,-,+), seed 0, rho in {0, 0.9}.
# About 6-7 minutes per run on one CPU thread (~50 minutes total).
cd "$(dirname "$0")"
export OMP_NUM_THREADS=1
{
  for seed in 0 1 2 3; do for rho in 0.0 0.5 0.9; do echo "$rho $seed 0"; done; done
  echo "0.0 0 2"; echo "0.9 0 2"
} | xargs -P 2 -L 1 sh -c 'python run_experiment.py --rho $0 --seed $1 --pstar $2 > /dev/null'
python analyze.py
