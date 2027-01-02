import Mathlib

/-! # Euler buckling of a pinned column (54) -/

namespace Discipline.Buckling

open Set Real

/-- `w` is an equilibrium deflection of a column of length `L` with bending stiffness `EI` under the axial
load `P`, pinned at both ends: `EI w'' + P w = 0` on `[0, L]`, `w(0) = w(L) = 0`. Here `w'` and `w''` are
the derivatives of `w` on the closed interval. -/
def IsDeflection (EI L P : ℝ) (w : ℝ → ℝ) : Prop :=
  ∃ w' w'' : ℝ → ℝ, (∀ x ∈ Icc 0 L, HasDerivWithinAt w (w' x) (Icc 0 L) x) ∧
    (∀ x ∈ Icc 0 L, HasDerivWithinAt w' (w'' x) (Icc 0 L) x) ∧
    (∀ x ∈ Icc 0 L, EI * w'' x + P * w x = 0) ∧ w 0 = 0 ∧ w L = 0

/-- The column can buckle under `P`: there is an equilibrium besides the straight one. -/
def Buckles (EI L P : ℝ) : Prop := ∃ w, IsDeflection EI L P w ∧ ∃ x ∈ Icc 0 L, w x ≠ 0

variable {EI L P : ℝ}

theorem const_of_zero (hL : 0 < L) {g : ℝ → ℝ}
    (h : ∀ x ∈ Icc 0 L, HasDerivWithinAt g 0 (Icc 0 L) x) : ∀ x ∈ Icc 0 L, g x = g 0 :=
  constant_of_derivWithin_zero (fun y hy => (h y hy).differentiableWithinAt) fun y hy =>
    (h y (Ico_subset_Icc_self hy)).derivWithin (uniqueDiffOn_Icc hL y (Ico_subset_Icc_self hy))

/-- For `P ≤ 0` (tension or no load) the column stays straight. -/
theorem straight (hEI : 0 < EI) (hL : 0 < L) (hP : P ≤ 0) {w : ℝ → ℝ} (h : IsDeflection EI L P w) :
    ∀ x ∈ Icc 0 L, w x = 0 := by
  obtain ⟨w', w'', h1, h2, h3, h0, hL0⟩ := h
  have hd : ∀ x ∈ Icc 0 L, HasDerivWithinAt (fun x => w x * w' x) (w' x * w' x + w x * w'' x)
      (Icc 0 L) x := fun x hx => (h1 x hx).mul (h2 x hx)
  have hnn : ∀ x ∈ Icc 0 L, 0 ≤ w x * w'' x := fun x hx => by
    have e : EI * (w x * w'' x) = -P * w x ^ 2 := by linear_combination w x * h3 x hx
    have : 0 ≤ EI * (w x * w'' x) := by rw [e]; exact mul_nonneg (by linarith) (sq_nonneg _)
    exact nonneg_of_mul_nonneg_right this hEI
  have hmono : MonotoneOn (fun x => w x * w' x) (Icc 0 L) :=
    monotoneOn_of_hasDerivWithinAt_nonneg (convex_Icc 0 L)
      (fun x hx => (hd x hx).continuousWithinAt)
      (fun x hx => (hd x (interior_subset hx)).mono interior_subset)
      fun x hx => add_nonneg (mul_self_nonneg _) (hnn x (interior_subset hx))
  have hz : ∀ x ∈ Icc 0 L, w x * w' x = 0 := fun x hx => by
    have a := hmono (left_mem_Icc.2 hL.le) hx hx.1
    have b := hmono hx (right_mem_Icc.2 hL.le) hx.2
    simp only [h0, hL0, zero_mul] at a b
    exact le_antisymm b a
  have hw' : ∀ x ∈ Icc 0 L, w' x = 0 := fun x hx => by
    have e : HasDerivWithinAt (fun x => w x * w' x) 0 (Icc 0 L) x :=
      (hasDerivWithinAt_const x _ (0 : ℝ)).congr hz (hz x hx)
    have := (uniqueDiffOn_Icc hL x hx).eq_deriv _ (hd x hx) e
    have h5 := hnn x hx
    have h6 := mul_self_nonneg (w' x)
    exact mul_self_eq_zero.1 (by linarith)
  intro x hx
  rw [const_of_zero hL (g := w) (fun y hy => by have := h1 y hy; rwa [hw' y hy] at this) x hx, h0]

/-- Entry 54, the loads at which a pinned column can buckle are exactly `n² π² EI / L²`, `n = 1, 2, …`. -/
theorem buckles_iff (hEI : 0 < EI) (hL : 0 < L) :
    Buckles EI L P ↔ ∃ n : ℕ, 1 ≤ n ∧ P = n ^ 2 * (π ^ 2 * EI / L ^ 2) := by
  constructor
  · rintro ⟨w, hw, x₀, hx₀, hne⟩
    have hP : 0 < P := by
      by_contra hc
      exact hne (straight hEI hL (not_lt.1 hc) hw x₀ hx₀)
    obtain ⟨w', w'', h1, h2, h3, h0, hL0⟩ := hw
    set ω := √(P / EI) with hω
    have hω0 : 0 < ω := Real.sqrt_pos.2 (div_pos hP hEI)
    have hω2 : ω ^ 2 * EI = P := by rw [hω, Real.sq_sqrt (div_pos hP hEI).le]; field_simp
    have hw'' : ∀ x ∈ Icc 0 L, w'' x = -ω ^ 2 * w x := fun x hx => by
      have := h3 x hx
      rw [← hω2] at this
      have : EI * (w'' x + ω ^ 2 * w x) = 0 := by linarith
      have := (mul_eq_zero.1 this).resolve_left hEI.ne'
      linarith
    have hs : ∀ x, HasDerivWithinAt (fun x => sin (ω * x)) (cos (ω * x) * ω) (Icc 0 L) x := fun x =>
      (((hasDerivAt_id x).const_mul ω).sin.congr_deriv (by simp)).hasDerivWithinAt
    have hc : ∀ x, HasDerivWithinAt (fun x => cos (ω * x)) (-sin (ω * x) * ω) (Icc 0 L) x := fun x =>
      (((hasDerivAt_id x).const_mul ω).cos.congr_deriv (by simp)).hasDerivWithinAt
    have ha := const_of_zero hL (g := fun x => ω * w x * cos (ω * x) - w' x * sin (ω * x))
      fun x hx => by
        refine ((((h1 x hx).const_mul ω).mul (hc x)).sub ((h2 x hx).mul (hs x))).congr_deriv ?_
        rw [hw'' x hx]; ring
    have hb := const_of_zero hL (g := fun x => ω * w x * sin (ω * x) + w' x * cos (ω * x))
      fun x hx => by
        refine ((((h1 x hx).const_mul ω).mul (hs x)).add ((h2 x hx).mul (hc x))).congr_deriv ?_
        rw [hw'' x hx]; ring
    have hsol : ∀ x ∈ Icc 0 L, ω * w x = w' 0 * sin (ω * x) := fun x hx => by
      have a := ha x hx
      have b := hb x hx
      simp only [h0, mul_zero, zero_mul, sin_zero, cos_zero, sub_zero, zero_add, mul_one] at a b
      linear_combination cos (ω * x) * a + sin (ω * x) * b - ω * w x * sin_sq_add_cos_sq (ω * x)
    have hc0 : w' 0 ≠ 0 := fun h => by
      have := hsol x₀ hx₀
      rw [h, zero_mul] at this
      exact hne ((mul_eq_zero.1 this).resolve_left hω0.ne')
    have hsin : sin (ω * L) = 0 := by
      have := hsol L (right_mem_Icc.2 hL.le)
      rw [hL0, mul_zero] at this
      exact (mul_eq_zero.1 this.symm).resolve_left hc0
    obtain ⟨n, hn⟩ := Real.sin_eq_zero_iff.1 hsin
    have hnpos : 0 < n := by
      have : (0 : ℝ) < n * π := hn ▸ mul_pos hω0 hL
      exact_mod_cast pos_of_mul_pos_left this pi_pos.le
    obtain ⟨m, rfl⟩ := Int.eq_ofNat_of_zero_le hnpos.le
    refine ⟨m, by exact_mod_cast hnpos, ?_⟩
    have : ω = m * π / L := by rw [eq_div_iff hL.ne', ← hn]; simp
    rw [← hω2, this]; field_simp
  · rintro ⟨n, hn, rfl⟩
    have hn0 : (0 : ℝ) < n := by exact_mod_cast hn
    set ω := n * π / L with hω
    have hω0 : 0 < ω := by positivity
    refine ⟨fun x => sin (ω * x), ⟨fun x => cos (ω * x) * ω, fun x => -sin (ω * x) * ω * ω,
      fun x _ => (((hasDerivAt_id x).const_mul ω).sin.congr_deriv (by simp)).hasDerivWithinAt,
      fun x _ => ((((hasDerivAt_id x).const_mul ω).cos.mul_const ω).congr_deriv
        (by simp)).hasDerivWithinAt, fun x _ => ?_, by simp, ?_⟩, L / (2 * n), ⟨by positivity, ?_⟩, ?_⟩
    · rw [hω]; field_simp; ring
    · change sin (ω * L) = 0
      rw [hω, div_mul_cancel₀ _ hL.ne']; exact sin_nat_mul_pi n
    · rw [div_le_iff₀ (by positivity)]
      have : (1 : ℝ) ≤ n := by exact_mod_cast hn
      nlinarith
    · have : ω * (L / (2 * n)) = π / 2 := by rw [hω]; field_simp
      simp only [this, sin_pi_div_two]; exact one_ne_zero

/-- Entry 54, **Euler's critical load**: the smallest load under which a column of length `L` with pinned
ends and bending stiffness `EI` has an equilibrium other than the straight one is `π² EI / L²`. -/
theorem euler_critical_load (hEI : 0 < EI) (hL : 0 < L) :
    IsLeast {P | Buckles EI L P} (π ^ 2 * EI / L ^ 2) := by
  constructor
  · exact (buckles_iff hEI hL).2 ⟨1, le_rfl, by simp⟩
  · intro P hP
    obtain ⟨n, hn, rfl⟩ := (buckles_iff hEI hL).1 hP
    have : (1 : ℝ) ≤ n := by exact_mod_cast hn
    exact le_mul_of_one_le_left (by positivity) (one_le_pow₀ this)

end Discipline.Buckling
