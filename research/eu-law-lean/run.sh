#!/bin/sh
# Whole pipeline. Needs Lean 4.24.0 on PATH; no Mathlib. EULAW_WORK sets the work directory.
set -e
cd "$(dirname "$0")"
export EULAW_WORK="${EULAW_WORK:-$PWD/work}"
python3 fetch.py
python3 run_extract.py
python3 encode.py 16
cp lean/*.lean "$EULAW_WORK/lean/"
here=$PWD
cd "$EULAW_WORK/lean"; export LEAN_PATH=$PWD
rm -f S??.*
lean -o EULaw.olean EULaw.lean
lean -o Load.olean Load.lean
printf 'import Load\nload_registry "registry.txt"\n' > Registry.lean
lean -o Registry.olean Registry.lean
seq -w 0 15 | xargs -P4 -I{} sh -c 'printf "import Registry\nload_acts \"acts{}.txt\"\n" > S{}.lean; lean -o S{}.olean S{}.lean > S{}.res 2>&1 || echo EXIT >> S{}.res'
cd "$here"
python3 merge.py
python3 classify.py
