import Discipline.FlowTools

/-! # Logistic growth (32) -/

namespace Discipline.Logistic

open Set Filter Topology Discipline.Flow

/-- The closed form of the logistic curve. -/
noncomputable def curve (r K a : ℝ) (t : ℝ) : ℝ := K / (1 + (K - a) / a * Real.exp (-r * t))

theorem denom_pos {r K a t : ℝ} (hr : 0 < r) (hK : 0 < K) (ha : 0 < a) (ht : 0 ≤ t) :
    0 < 1 + (K - a) / a * Real.exp (-r * t) := by
  have h1 : Real.exp (-r * t) ≤ 1 := Real.exp_le_one_iff.2 (by nlinarith)
  have h2 := Real.exp_pos (-r * t)
  have : 1 + (K - a) / a * Real.exp (-r * t) =
      (1 - Real.exp (-r * t)) + K / a * Real.exp (-r * t) := by field_simp; ring
  rw [this]
  have : 0 < K / a * Real.exp (-r * t) := by positivity
  linarith

theorem curve_zero {r K a : ℝ} (hK : 0 < K) (ha : 0 < a) : curve r K a 0 = a := by
  simp only [curve, mul_zero, Real.exp_zero, mul_one]
  rw [show 1 + (K - a) / a = K / a by field_simp; ring]
  have := hK.ne'
  field_simp

theorem curve_isSol {r K a : ℝ} (hr : 0 < r) (hK : 0 < K) (ha : 0 < a) :
    IsSol (fun x => r * x * (1 - x / K)) (curve r K a) := fun t ht => by
  have hp := (denom_pos hr hK ha ht).ne'
  have h1 := ((((((hasDerivAt_id t).const_mul (-r)).exp.const_mul ((K - a) / a)).const_add 1).inv
    hp).const_mul K).hasDerivWithinAt (s := Ici 0)
  refine HasDerivWithinAt.congr_deriv (f' := _) h1 ?_
  simp only [curve, id, mul_one]
  have hK' := hK.ne'
  have ha' := ha.ne'
  generalize Real.exp (-r * t) = E at hp ⊢
  rw [show 1 + (K - a) / a * E = (a + (K - a) * E) / a by field_simp] at hp ⊢
  have hq : a + (K - a) * E ≠ 0 := fun h => hp (by rw [h, zero_div])
  field_simp
  ring

/-- Entry 32, **logistic growth**: for `r, K, a > 0` the equation `x' = r x (1 - x / K)`, `x 0 = a` has
a solution on all of `[0, ∞)`; a function solves it there exactly when it is
`x t = K / (1 + ((K - a) / a) e^{-r t})` for `t ≥ 0`; the solution is positive and converges to the
carrying capacity `K`. -/
theorem logistic {r K a : ℝ} (hr : 0 < r) (hK : 0 < K) (ha : 0 < a) :
    (∃ x, IsSol (fun x => r * x * (1 - x / K)) x ∧ x 0 = a) ∧
    (∀ x : ℝ → ℝ, (IsSol (fun x => r * x * (1 - x / K)) x ∧ x 0 = a) ↔
      ∀ t, 0 ≤ t → x t = K / (1 + (K - a) / a * Real.exp (-r * t))) ∧
    (∀ x : ℝ → ℝ, IsSol (fun x => r * x * (1 - x / K)) x → x 0 = a →
      (∀ t, 0 ≤ t → 0 < x t) ∧ Tendsto x atTop (𝓝 K)) := by
  have hs := curve_isSol hr hK ha
  have h0 : curve r K a 0 = a := curve_zero hK ha
  have uniq : ∀ x : ℝ → ℝ, IsSol (fun x => r * x * (1 - x / K)) x → x 0 = a →
      ∀ t, 0 ≤ t → x t = curve r K a t := fun x hx hx0 =>
    hx.unique (by fun_prop) hs (by rw [hx0, h0])
  refine ⟨⟨_, hs, h0⟩, fun x => ⟨fun h => uniq x h.1 h.2, fun h => ⟨fun t ht => ?_, ?_⟩⟩,
    fun x hx hx0 => ⟨fun t ht => ?_, ?_⟩⟩
  · rw [h t ht]
    exact (hs t ht).congr (fun s hs => h s hs) (h t ht)
  · rw [h 0 le_rfl]; exact h0
  · rw [uniq x hx hx0 t ht]
    exact div_pos hK (denom_pos hr hK ha ht)
  · have h1 : Tendsto (curve r K a) atTop (𝓝 (K / (1 + (K - a) / a * 0))) :=
      tendsto_const_nhds.div (((Real.tendsto_exp_atBot.comp
        (tendsto_id.const_mul_atTop_of_neg (by linarith))).const_mul _).const_add _) (by simp)
    rw [mul_zero, add_zero, div_one] at h1
    refine h1.congr' ?_
    filter_upwards [eventually_ge_atTop 0] with t ht
    exact (uniq x hx hx0 t ht).symm

end Discipline.Logistic
