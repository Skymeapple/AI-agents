#!/bin/sh
# Build and check everything. Needs Lean 4.24.0 (lake) on PATH; no Mathlib, no network.
# The bridge and the audit report their counts as build messages.
set -e
cd "$(dirname "$0")"
lake build
rosetta=.lake/build/bin/rosetta
# every language into every other, through the compiled program
text='对任意 x0 ， 如果 ( x0 满足 P0 ) 那么 存在某个 x1 ， ( ( x0 加 1 ) 不大于 x1 )'
n=0
for a in zh en math latex logic lean tokens; do
  s=$($rosetta zh $a "$text")
  for b in zh en math latex logic lean tokens; do
    [ "$($rosetta $a $b "$s")" = "$($rosetta zh $b "$text")" ] || { echo "FAIL $a -> $b"; exit 1; }
    n=$((n + 1))
  done
done
echo "$n language pairs agree"
if $rosetta zh en '如果 真 那么' 2>/dev/null; then echo "FAIL accepted bad input"; exit 1; fi
