import GAOStudy.DigitSumDensity
import GAOStudy.Ramsey183Explicit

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
