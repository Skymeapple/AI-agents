#!/bin/sh
# Revision-3 Flan-T5-small organisms, two queues in parallel (2 threads each; ~35-45 min per organism on a shared 4-core machine)
# usage: sh code/run_t5_v4_grid.sh <ckpt_dir>
D=$1; cd "$(dirname "$0")/.."; mkdir -p results/t5v4
q() { for cfg in "$@"; do set -- $cfg; f=results/t5v4/t5v4_rho$1_$2_s$3.json
      [ -f $f ] || T5_THREADS=2 python3 -W ignore code/run_t5_v4.py $D $1 $2 $3 $f > $f.log 2>&1; done; }
q "0.25 correlated 401" "0.0 correlated 501" "0.0 decorrelated 601" "0.25 correlated 403" &
q "0.25 correlated 402" "0.0 decorrelated 602" "0.0 correlated 502" &
wait
