import GAOStudy.MUBBridge
import GAOStudy.Erdos304Bridge
import GAOStudy.Erdos978Bridge
import GAOStudy.PoincareBridge
import GAOStudy.AuslanderReitenBridge
import GAOStudy.BorsukBridge
import GAOStudy.HadwigerNelsonBridge
import GAOStudy.SurjunctivityBridge
import GAOStudy.Green94Bridge
import GAOStudy.KaplanskyBridge
import GAOStudy.SidorenkoBridge
import GAOStudy.CirculantHadamardBridge
import GAOStudy.ZariskiBridge
import GAOStudy.SensitivityBridge
import GAOStudy.Erdos138Bridge
import GAOStudy.Erdos431Bridge
import GAOStudy.Erdos968Bridge
import GAOStudy.Erdos1150Bridge
import GAOStudy.Erdos952Bridge
import GAOStudy.Erdos970Bridge
import GAOStudy.Erdos184Bridge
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

/-- info: 'GAOStudy.Erdos184Bridge.fc_erdos_184_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Erdos184Bridge.fc_erdos_184_of_oai

/-- info: 'GAOStudy.Erdos970Bridge.fc_erdos_970_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Erdos970Bridge.fc_erdos_970_of_oai

/-- info: 'GAOStudy.Erdos970Bridge.fc_erdos_970_iterated_log_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Erdos970Bridge.fc_erdos_970_iterated_log_of_oai

/-- info: 'GAOStudy.Erdos952Bridge.fc_erdos_952_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Erdos952Bridge.fc_erdos_952_of_oai

/-- info: 'GAOStudy.Erdos1150Bridge.fc_erdos_1150_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Erdos1150Bridge.fc_erdos_1150_of_oai

/-- info: 'GAOStudy.Erdos968Bridge.fc_erdos_968_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Erdos968Bridge.fc_erdos_968_of_oai

/-- info: 'GAOStudy.Erdos431Bridge.fc_erdos_431_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Erdos431Bridge.fc_erdos_431_of_oai

/-- info: 'GAOStudy.Erdos138Bridge.fc_monoAP_guarantee_set_nonempty' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Erdos138Bridge.fc_monoAP_guarantee_set_nonempty

/-- info: 'GAOStudy.Erdos138Bridge.fc_erdos_138_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Erdos138Bridge.fc_erdos_138_of_oai

/-- info: 'GAOStudy.SensitivityBridge.fc_strong_sensitivity_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.SensitivityBridge.fc_strong_sensitivity_of_oai

/-- info: 'GAOStudy.ZariskiBridge.fc_false_complex_four_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.ZariskiBridge.fc_false_complex_four_of_oai

/-- info: 'GAOStudy.ZariskiBridge.fc_zariski_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.ZariskiBridge.fc_zariski_of_oai

/-- info: 'GAOStudy.CirculantHadamardBridge.fc_circulant_hadamard_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.CirculantHadamardBridge.fc_circulant_hadamard_of_oai

/-- info: 'GAOStudy.SidorenkoBridge.fc_sidorenko_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.SidorenkoBridge.fc_sidorenko_of_oai

/-- info: 'GAOStudy.KaplanskyBridge.fc_zero_divisor_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.KaplanskyBridge.fc_zero_divisor_of_oai

/-- info: 'GAOStudy.Green94Bridge.fc_green_94_outer_measure_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Green94Bridge.fc_green_94_outer_measure_of_oai

/-- info: 'GAOStudy.Green94Bridge.fc_green_94_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Green94Bridge.fc_green_94_of_oai

/-- info: 'GAOStudy.SurjunctivityBridge.fc_counter_gottschalk_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.SurjunctivityBridge.fc_counter_gottschalk_of_oai

/-- info: 'GAOStudy.SurjunctivityBridge.fc_gottschalk_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.SurjunctivityBridge.fc_gottschalk_of_oai

/-- info: 'GAOStudy.HadwigerNelsonBridge.fc_hadwiger_nelson_at_least_six_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.HadwigerNelsonBridge.fc_hadwiger_nelson_at_least_six_of_oai

/-- info: 'GAOStudy.BorsukBridge.fc_borsuk_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.BorsukBridge.fc_borsuk_of_oai

/-- info: 'GAOStudy.AuslanderReitenBridge.fc_auslander_reiten_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.AuslanderReitenBridge.fc_auslander_reiten_of_oai

/-- info: 'GAOStudy.PoincareBridge.fc_smooth_dimension_four_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.PoincareBridge.fc_smooth_dimension_four_of_oai

/-- info: 'GAOStudy.Erdos978Bridge.fc_erdos_978_ii_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Erdos978Bridge.fc_erdos_978_ii_of_oai

/-- info: 'GAOStudy.Erdos978Bridge.fc_erdos_978_iii_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Erdos978Bridge.fc_erdos_978_iii_of_oai

/-- info: 'GAOStudy.Erdos304Bridge.fc_erdos_304_upper_bound_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.Erdos304Bridge.fc_erdos_304_upper_bound_of_oai

/-- info: 'GAOStudy.MUBBridge.fc_mub_upper_five_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.MUBBridge.fc_mub_upper_five_of_oai

/-- info: 'GAOStudy.BorsukBridge.fc_borsuk_not_nine_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.BorsukBridge.fc_borsuk_not_nine_of_oai

/-- info: 'GAOStudy.KaplanskyBridge.fc_counter_zero_divisor_of_oai' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms GAOStudy.KaplanskyBridge.fc_counter_zero_divisor_of_oai
