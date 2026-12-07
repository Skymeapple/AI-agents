#!/bin/bash
# Revision-4 experiments (after run_all_r3.sh). Exp. 27 needs data/porian2024/*.csv (see code/prep_porian_data.py).
cd "$(dirname "$0")/../../code"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
for s in exp28_noise_calibrated_bound exp29_floor_exponent_confounding exp27_public_ladders; do
  n=$(echo $s | cut -d_ -f1); t0=$(date +%s); python3 -W ignore $s.py > ../results/${n}_log.txt 2>&1; echo "$s exit=$? $(( $(date +%s)-t0 ))s" >> ../results/run_logs/timing_r4.txt; done
echo ALLDONE
