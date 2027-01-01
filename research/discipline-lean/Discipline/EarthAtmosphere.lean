import Discipline.PhysicsFields

/-! # The barometric formula -/

namespace Discipline.Atmosphere

open Set

/-- A column of ideal gas in hydrostatic balance between the heights `0` and `h`: pressure `p`, density
`ρ`, temperature `T > 0`, gravity `g`, molar mass `M`, gas constant `R`. -/
structure Column (g M R h : ℝ) (p ρ T : ℝ → ℝ) : Prop where
  temp_pos : ∀ z ∈ Icc 0 h, 0 < T z
  hydrostatic : ∀ z ∈ Icc 0 h, HasDerivWithinAt p (-ρ z * g) (Icc 0 h) z
  idealGas : ∀ z ∈ Icc 0 h, p z * M = ρ z * R * T z

theorem Column.deriv {g M R h : ℝ} {p ρ T : ℝ → ℝ} (hR : 0 < R) (c : Column g M R h p ρ T) {z : ℝ}
    (hz : z ∈ Icc 0 h) : HasDerivWithinAt p (-(M * g / (R * T z)) * p z) (Icc 0 h) z := by
  refine (c.hydrostatic z hz).congr_deriv ?_
  have := c.temp_pos z hz
  field_simp
  linear_combination g * c.idealGas z hz

/-- Entry 41, **isothermal barometric formula**: in a hydrostatic column of ideal gas at constant
temperature `T₀` the pressure is `p(0) exp (-M g z / (R T₀))`, and the density follows the same law. -/
theorem barometric_isothermal {g M R h T₀ : ℝ} {p ρ : ℝ → ℝ} (hR : 0 < R)
    (c : Column g M R h p ρ fun _ => T₀) {z : ℝ} (hz : z ∈ Icc 0 h) :
    p z = p 0 * Real.exp (-(M * g * z / (R * T₀))) ∧
      ρ z = ρ 0 * Real.exp (-(M * g * z / (R * T₀))) := by
  have h0 : (0 : ℝ) ∈ Icc 0 h := left_mem_Icc.2 (hz.1.trans hz.2)
  have hT : 0 < T₀ := c.temp_pos z hz
  set k := M * g / (R * T₀) with hk
  have h1 := Fields.const_of_deriv_zero (f := fun z => p z * Real.exp (k * z)) (fun z hz => by
    have h2 : HasDerivWithinAt (fun z => Real.exp (k * z)) (Real.exp (k * z) * (k * 1)) (Icc 0 h) z :=
      (((hasDerivAt_id z).const_mul k).exp).hasDerivWithinAt
    exact ((c.deriv hR hz).fun_mul h2).congr_deriv (by ring)) hz
  have e : M * g * z / (R * T₀) = k * z := by rw [hk]; ring
  have hp : p z = p 0 * Real.exp (-(k * z)) := by
    rw [Real.exp_neg, ← div_eq_mul_inv, eq_div_iff (Real.exp_pos _).ne']; simpa using h1
  rw [e]
  refine ⟨hp, ?_⟩
  have h3 := c.idealGas z hz
  have h4 := c.idealGas 0 h0
  have hne : R * T₀ ≠ 0 := by positivity
  apply mul_right_cancel₀ hne
  rw [hp] at h3
  linear_combination (Real.exp (-(k * z))) * h4 - h3

/-- Entry 41, **barometric formula with a constant lapse rate**: if the temperature is
`T(z) = T₀ - Γ z > 0` with `Γ ≠ 0`, then `p(z) = p(0) (T(z) / T₀) ^ (M g / (R Γ))`, and
`ρ(z) = ρ(0) (T(z) / T₀) ^ (M g / (R Γ) - 1)`. -/
theorem barometric_lapse {g M R h T₀ Γ : ℝ} {p ρ : ℝ → ℝ} (hR : 0 < R) (hΓ : Γ ≠ 0)
    (c : Column g M R h p ρ fun z => T₀ - Γ * z) {z : ℝ} (hz : z ∈ Icc 0 h) :
    p z = p 0 * ((T₀ - Γ * z) / T₀) ^ (M * g / (R * Γ)) ∧
      ρ z = ρ 0 * ((T₀ - Γ * z) / T₀) ^ (M * g / (R * Γ) - 1) := by
  have h0 : (0 : ℝ) ∈ Icc 0 h := left_mem_Icc.2 (hz.1.trans hz.2)
  have hT₀ : 0 < T₀ := by simpa using c.temp_pos 0 h0
  have hT := c.temp_pos z hz
  set k := M * g / (R * Γ) with hk
  have h1 := Fields.const_of_deriv_zero (f := fun z => p z * (T₀ - Γ * z) ^ (-k)) (fun z hz => by
    have hT := c.temp_pos z hz
    have h2 : HasDerivWithinAt (fun z => (T₀ - Γ * z) ^ (-k))
        (-(Γ * 1) * (-k) * (T₀ - Γ * z) ^ (-k - 1)) (Icc 0 h) z :=
      (((hasDerivAt_id z).const_mul Γ).const_sub T₀).hasDerivWithinAt.rpow_const (.inl hT.ne')
    refine ((c.deriv hR hz).fun_mul h2).congr_deriv ?_
    rw [Real.rpow_sub_one hT.ne', hk]
    field_simp; ring) hz
  simp only [mul_zero, sub_zero, Real.rpow_neg hT.le, Real.rpow_neg hT₀.le] at h1
  have hp : p z = p 0 * ((T₀ - Γ * z) / T₀) ^ k := by
    rw [Real.div_rpow hT.le hT₀.le]
    have a := (Real.rpow_pos_of_pos hT k).ne'
    have b := (Real.rpow_pos_of_pos hT₀ k).ne'
    field_simp at h1 ⊢; linarith
  refine ⟨hp, ?_⟩
  have h3 := c.idealGas z hz
  have h4 := c.idealGas 0 h0
  simp only [mul_zero, sub_zero] at h4
  have hne : R * (T₀ - Γ * z) ≠ 0 := by positivity
  apply mul_right_cancel₀ hne
  rw [Real.rpow_sub_one (by positivity)]
  rw [hp] at h3
  have e : ρ 0 * (((T₀ - Γ * z) / T₀) ^ k / ((T₀ - Γ * z) / T₀)) * (R * (T₀ - Γ * z)) =
      ρ 0 * R * T₀ * ((T₀ - Γ * z) / T₀) ^ k := by field_simp
  rw [e]
  linear_combination ((T₀ - Γ * z) / T₀) ^ k * h4 - h3

/-- The assumptions can be met: the isothermal profile is a hydrostatic column. -/
example : Column 1 1 1 1 (fun z => Real.exp (-z)) (fun z => Real.exp (-z)) fun _ => 1 where
  temp_pos := by simp
  hydrostatic z _ := by simpa using ((hasDerivAt_id z).neg.exp).hasDerivWithinAt
  idealGas := by simp

end Discipline.Atmosphere
