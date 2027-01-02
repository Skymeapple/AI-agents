import Mathlib

/-!
# How far is OpenAI's explicit Erdős 183 bound from being informative?

openai/ten-proofs (`MulticolorTriangleRamsey.lean`, `erdos_problem_183_explicit`) proves

  `((1 / (6 * exp 38)) * k^(1/3) / log k) ^ k ≤ R(3; k)` for all `k ≥ 2`,

where `R(3; k)` is the `k`-colour triangle Ramsey number. This settles Erdős Problem 183
asymptotically (`R(3;k)^(1/k) → ∞`). The theorem below records that the explicit form says
nothing for a very long initial range: for `2 ≤ k ≤ 10^51` the base is below `1`, so the
right-hand side `R(3; k) ≥ 1` is already stronger. (Classical constructions give
`R(3; k) ≥ c · 3.199^k`; the explicit bound needs `k` far beyond `10^51` to beat even `2^k`.)
This is a statement about the expression only; it does not depend on the ten-proofs library.
-/

namespace GAOStudy.Ramsey183

/-- The base of the explicit lower bound in `erdos_problem_183_explicit`. -/
noncomputable def explicitBase (k : ℕ) : ℝ :=
  (1 / (6 * Real.exp 38)) * (k : ℝ) ^ ((1 : ℝ) / 3) / Real.log (k : ℝ)

theorem explicitBase_lt_one {k : ℕ} (hk2 : 2 ≤ k) (hk : k ≤ 10 ^ 51) : explicitBase k < 1 := by
  have hk2' : (2 : ℝ) ≤ k := by exact_mod_cast hk2
  have hlog2 : 0.6931471803 < Real.log (k : ℝ) :=
    Real.log_two_gt_d9.trans_le (Real.log_le_log (by norm_num) hk2')
  have hlogpos : 0 < Real.log (k : ℝ) := by linarith
  -- `k^(1/3) ≤ 10^17`
  have hroot : (k : ℝ) ^ ((1 : ℝ) / 3) ≤ 10 ^ 17 := by
    have h1 : (k : ℝ) ≤ ((10 : ℝ) ^ (17 : ℕ)) ^ (3 : ℝ) := by
      have e : ((10 : ℝ) ^ (17 : ℕ)) ^ (3 : ℝ) = 10 ^ 51 := by
        rw [show (3 : ℝ) = ((3 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]; norm_num
      rw [e]; exact_mod_cast hk
    calc (k : ℝ) ^ ((1 : ℝ) / 3) ≤ (((10 : ℝ) ^ (17 : ℕ)) ^ (3 : ℝ)) ^ ((1 : ℝ) / 3) :=
          Real.rpow_le_rpow (by positivity) h1 (by norm_num)
      _ = 10 ^ 17 := by
          rw [← Real.rpow_mul (by positivity)]; norm_num
  -- `exp 38 > 2.7182818283^38 > 3.18 · 10^16`
  have he : (2.7182818283 : ℝ) ^ 38 < Real.exp 38 := by
    have := Real.exp_one_gt_d9
    calc (2.7182818283 : ℝ) ^ 38 < Real.exp 1 ^ 38 := by gcongr
      _ = Real.exp 38 := by rw [← Real.exp_nat_mul]; norm_num
  have he' : (3.18e16 : ℝ) < Real.exp 38 := lt_trans (by norm_num) he
  unfold explicitBase
  rw [div_lt_one hlogpos, one_div, inv_mul_lt_iff₀ (by positivity)]
  calc (k : ℝ) ^ ((1 : ℝ) / 3) ≤ 10 ^ 17 := hroot
    _ < 6 * 3.18e16 * 0.6931471803 := by norm_num
    _ < 6 * Real.exp 38 * Real.log k := by gcongr

/-- Consequently the explicit bound is below `1` (hence weaker than `R(3;k) ≥ 1`) for all
`2 ≤ k ≤ 10^51`. -/
theorem explicitBound_lt_one {k : ℕ} (hk2 : 2 ≤ k) (hk : k ≤ 10 ^ 51) :
    explicitBase k ^ k < 1 := by
  have h0 : 0 ≤ explicitBase k := by
    unfold explicitBase
    have : 0 < Real.log (k : ℝ) := Real.log_pos (by exact_mod_cast hk2)
    positivity
  exact pow_lt_one₀ h0 (explicitBase_lt_one hk2 hk) (by omega)

end GAOStudy.Ramsey183
