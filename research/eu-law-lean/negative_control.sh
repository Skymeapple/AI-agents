#!/bin/sh
# Falsify one verdict in each of 200 acts (every property is hit). The kernel must reject all 200.
# Run after run.sh, with the same EULAW_WORK.
set -e
cd "${EULAW_WORK:-$(dirname "$0")/work}/lean"; export LEAN_PATH=$PWD
python3 - <<'P'
o = []
for i, l in zip(range(200), open('acts03.txt')):
    h, c = l.rstrip('\n').rsplit('|', 1); c = c.split(); j = i % 10
    c[j] = str((int(c[j]) + 1 + i // 10 % 2) % 3); o.append(h + '|' + ' '.join(c))
open('neg.txt', 'w').write('\n'.join(o))
P
printf 'import Registry\nload_acts "neg.txt"\n' > Neg.lean
lean Neg.lean | grep -o 'proved=[0-9]* rejected=[0-9]*'
