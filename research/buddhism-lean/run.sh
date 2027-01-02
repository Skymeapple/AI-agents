#!/usr/bin/env bash
# 编译全部 Lean 文件并审计公理。需要 PATH 中有 Lean 4.24.0，不需要 Mathlib。
set -euo pipefail
cd "$(dirname "$0")/lean"
out=$(mktemp -d); trap 'rm -rf "$out"' EXIT
mkdir "$out/Buddhism"
export LEAN_PATH="$out"
for m in Causation Marks NobleTruths Emptiness TwoTruths Karma Path Abhidharma Hetuvidya Mahayana System \
  Precepts Compassion PureLand BuddhaBodies; do
  lean -DwarningAsError=true -o "$out/Buddhism/$m.olean" "Buddhism/$m.lean"
  echo "ok $m"
done
lean -o "$out/Buddhism.olean" Buddhism.lean
lean Audit.lean
