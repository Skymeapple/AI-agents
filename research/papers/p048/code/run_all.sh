#!/usr/bin/env bash
# Reproduce all training runs (two parallel queues, ~25 min wall on 2 CPU cores).
set -e
export OMP_NUM_THREADS=1
cd "$(dirname "$0")"
OUT=../results/runs
(
  for d in 16 32 64 128; do python train.py --task mem --d $d --steps 6000 --n_ckpt 64 --seed 0 --out $OUT; done
  for s in 1 2; do python train.py --task mem --d 32 --steps 6000 --n_ckpt 64 --seed $s --out $OUT; done
) > ../results/log_mem.txt 2>&1 &
(
  for s in 0 1 2; do for d in 16 32 64; do
    python train.py --task mqar --d $d --steps 2000 --n_ckpt 96 --seed $s --out $OUT; done; done
) > ../results/log_mqar.txt 2>&1 &
wait
