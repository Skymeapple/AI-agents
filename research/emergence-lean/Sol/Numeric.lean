import Defs

namespace Emergence

theorem numeric_proof : NumericStatement := by
  unfold NumericStatement
  have h2 := Real.log_two_gt_d9
  have h2' := Real.log_two_lt_d9
  have h3 := Real.log_three_gt_d9
  have hpos : (0 : ℝ) < Real.log 2 := by linarith
  have key : 3 * Real.logb 2 3 - 2 - (Real.logb 2 (Real.exp 1) + 0.827) =
      (3 * Real.log 3 - 2 * Real.log 2 - 1 - 0.827 * Real.log 2) / Real.log 2 := by
    simp only [Real.logb, Real.log_exp]
    field_simp
    ring
  have : 0 < (3 * Real.log 3 - 2 * Real.log 2 - 1 - 0.827 * Real.log 2) / Real.log 2 :=
    div_pos (by linarith) hpos
  linarith

end Emergence
