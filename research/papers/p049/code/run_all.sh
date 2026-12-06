#!/bin/bash
# Runs all six configurations (3 pretraining correlations x 2 seeds), two at a time,
# then the analysis. About 6 minutes per run on one CPU thread.
cd "$(dirname "$0")"
export OMP_NUM_THREADS=1
printf "%s\n" "0.0 0" "0.5 0" "0.9 0" "0.0 1" "0.5 1" "0.9 1" | \
  xargs -P 2 -L 1 sh -c 'python run_experiment.py --rho $0 --seed $1 > /dev/null'
python analyze.py
