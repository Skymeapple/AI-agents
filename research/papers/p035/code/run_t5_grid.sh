#!/bin/sh
# Revision-2 Flan-T5-small organisms (sequential; ~15 min each on 2 shared cores)
# usage: sh code/run_t5_grid.sh <ckpt_dir>
D=$1; cd "$(dirname "$0")/.."; mkdir -p results/t5
for cfg in "0.0 coupled 101" "0.25 coupled 201" "0.25 decoupled 301" "0.0 coupled 102" "0.25 coupled 202" "0.25 decoupled 302"; do
  set -- $cfg
  f=results/t5/t5_rho$1_$2_s$3.json
  [ -f $f ] || python3 -W ignore code/run_t5.py $D $1 $2 $3 $f
done
