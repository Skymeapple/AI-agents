import GAOStudy.ErdosRegistryBridges
import GAOStudy.NoUniversalResolver
import GAOStudy.ISPLpBridge
import GAOStudy.DigitSumDensity
import GAOStudy.DigitSumDensityMulti
import GAOStudy.Ramsey183Explicit
import GAOStudy.ISPBridge
import GAOStudy.Erdos183Bridge
import GAOStudy.QuasinilpotentLimit

/-! The build fails unless each main theorem rests on exactly Lean's three standard axioms
(no `sorry`, no added `axiom`, no `native_decide`). -/

/-- info: 'GAOStudy.DigitSums.lowerDensity_digitSet_add_eq_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms GAOStudy.DigitSums.lowerDensity_digitSet_add_eq_zero

/-- info: 'GAOStudy.DigitSums.erdos_125_lowerDensity' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms GAOStudy.DigitSums.erdos_125_lowerDensity

/-- info: 'GAOStudy.DigitSums.base3_base7_lowerDensity' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms GAOStudy.DigitSums.base3_base7_lowerDensity

/-- info: 'GAOStudy.Ramsey183.explicitBound_lt_one' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms GAOStudy.Ramsey183.explicitBound_lt_one

/-- info: 'GAOStudy.DigitSums.lowerDensity_sum_digitSet_eq_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms GAOStudy.DigitSums.lowerDensity_sum_digitSet_eq_zero

/-- info: 'GAOStudy.DigitSums.base4567_lowerDensity' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms GAOStudy.DigitSums.base4567_lowerDensity

/-- info: 'GAOStudy.ISPBridge.onL2_bridge' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms GAOStudy.ISPBridge.onL2_bridge

/-- info: 'GAOStudy.ISPBridge.fullClaim_of_quasinilpotent' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms GAOStudy.ISPBridge.fullClaim_of_quasinilpotent

/-- info: 'GAOStudy.ISPBridge.commutant_isClosed_sot' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms GAOStudy.ISPBridge.commutant_isClosed_sot

/-- info: 'GAOStudy.Erdos183Bridge.erdos_183_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms GAOStudy.Erdos183Bridge.erdos_183_iff

/-- info: 'GAOStudy.Erdos183Bridge.fc_of_oai_explicit' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms GAOStudy.Erdos183Bridge.fc_of_oai_explicit

/-- info: 'GAOStudy.Quasinilpotent.tendsto_norm_pow_root_zero_of_nilpotent_approx' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Quasinilpotent.tendsto_norm_pow_root_zero_of_nilpotent_approx

/-- info: 'GAOStudy.Quasinilpotent.fullClaim_of_noInvariant_of_nilpotent_approx' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Quasinilpotent.fullClaim_of_noInvariant_of_nilpotent_approx

/-- info: 'GAOStudy.ISPLpBridge.openai293_of_ispLp' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.ISPLpBridge.openai293_of_ispLp

/-- info: 'GAOStudy.NoUniversalResolver.no_effective_resolver' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.NoUniversalResolver.no_effective_resolver

/-- info: 'GAOStudy.ErdosRegistryBridges.fc_erdos_3_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.ErdosRegistryBridges.fc_erdos_3_of_oai

/-- info: 'GAOStudy.ErdosRegistryBridges.fc_erdos_20_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.ErdosRegistryBridges.fc_erdos_20_of_oai
