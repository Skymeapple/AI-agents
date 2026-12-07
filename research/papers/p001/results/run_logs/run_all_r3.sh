#!/bin/bash
# Revision-3 experiments (after run_all_r1.sh, exp1 and run_all_r2.sh). Logs go to ../results/expNN_log.txt
cd "$(dirname "$0")/../../code"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
for s in exp21_gadre_own_law exp22_lecam_bound exp23_ladder_gamma_transfer exp24_revision3_numbers exp25_highs_montecarlo; do
  n=$(echo $s | cut -d_ -f1); t0=$(date +%s); python3 -W ignore $s.py > ../results/${n}_log.txt 2>&1; echo "$s exit=$? $(( $(date +%s)-t0 ))s" >> ../results/run_logs/timing_r3.txt; done
python3 fig11_minimax_and_ladders.py
echo ALLDONE
