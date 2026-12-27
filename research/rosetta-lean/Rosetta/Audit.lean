import Rosetta.Examples
import Rosetta.Bridge
/-!
# Axiom audit

Fails the build if any declaration here depends on an axiom other than Lean's
three standard ones. `sorry` and `native_decide` would both show up as axioms.
-/
open Lean Elab Command

run_cmd do
  let env ← getEnv
  let allowed := [``propext, ``Quot.sound, ``Classical.choice]
  let mut thms := 0
  let mut bridge := 0
  let mut decls := 0
  -- shared across declarations, so each dependency is visited once
  let mut st : CollectAxioms.State := {}
  for (name, info) in env.constants.map₁.toList do
    let some idx := env.getModuleIdxFor? name | continue
    unless (`Rosetta).isPrefixOf env.header.moduleNames[idx.toNat]! do continue
    decls := decls + 1
    st := ((CollectAxioms.collect name).run env |>.run st).2
    for ax in st.axioms do
      unless allowed.contains ax do throwError "{name} depends on {ax}"
    if info matches .thmInfo _ then
      if name.isInternalDetail then continue
      if (`Rosetta.Bridge).isPrefixOf name then bridge := bridge + 1 else thms := thms + 1
  logInfo m!"{decls} declarations, standard axioms only; {bridge} bridge theorems, \
    {thms} other theorems (including ones Lean generates)"
