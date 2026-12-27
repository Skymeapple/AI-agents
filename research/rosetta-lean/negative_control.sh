#!/bin/sh
# Break the system in five ways, each in a scratch copy, and check that Lean objects
# in the module that should notice. Run after run.sh.
cd "$(dirname "$0")"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
try() { # name, file to break, sed expression, module whose build must fail
  d="$work/$1"; mkdir "$d"
  cp -r Rosetta Rosetta.lean Main.lean lakefile.toml lean-toolchain .lake "$d"
  sed -i "$3" "$d/Rosetta/$2.lean"
  if cmp -s "Rosetta/$2.lean" "$d/Rosetta/$2.lean"; then echo "FAIL $1: nothing was changed"; return; fi
  out=$(cd "$d" && lake build "Rosetta.$4" 2>&1) && { echo "FAIL $1: not caught"; return; }
  if echo "$out" | grep -q "^error: Rosetta/$4.lean"; then echo "ok   $1: caught in $4"
  else echo "FAIL $1: failed elsewhere"; echo "$out" | grep '^error' | head -3; fi
}
# two Chinese words made equal: sentences become ambiguous
try duplicate-word Translate 's/"不大于"/"等于"/' Translate &
# Lean's words for "and" and "or" swapped: round trips survive, meaning does not
try swapped-words Translate '/^def leanWord/,/^set_option/{s/"∧"/"@"/;s/"∨"/"∧"/;s/"@"/"∨"/}' Bridge &
wait
# substitution allowed to capture variables
try variable-capture Logic 's/else if s.has y then none else/else/' Logic &
# adding unlike quantities allowed
try mixed-units Science 's/if d = e then some d else none/some d/' Science &
wait
# an unproved statement slipped in
try sorry Gate '$s/^end Rosetta/theorem gap : 1 = 2 := sorry\nend Rosetta/' Audit
