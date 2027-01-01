import Discipline.PhysicsFields

/-! # Radioactive decay and isochron dating -/

namespace Discipline.Isochron

open Set

/-- A closed rock sample between the times `0` and `t`: amount `P` of a radioactive parent with decay
constant `lam`, amount `Q` of its daughter, and constant amount `S > 0` of a stable isotope of the
daughter element. -/
structure Sample (lam t : ℝ) (P Q : ℝ → ℝ) (S : ℝ) : Prop where
  decay : ∀ s ∈ Icc 0 t, HasDerivWithinAt P (-lam * P s) (Icc 0 t) s
  growth : ∀ s ∈ Icc 0 t, HasDerivWithinAt Q (lam * P s) (Icc 0 t) s
  stable_pos : 0 < S

/-- Entry 47, **law of radioactive decay**: `P' = -lam P` gives `P(s) = P(0) exp (-lam s)`. -/
theorem decay_law {lam t : ℝ} {P : ℝ → ℝ}
    (h : ∀ s ∈ Icc 0 t, HasDerivWithinAt P (-lam * P s) (Icc 0 t) s) {s : ℝ} (hs : s ∈ Icc 0 t) :
    P s = P 0 * Real.exp (-lam * s) := by
  have h1 := Fields.const_of_deriv_zero (f := fun z => P z * Real.exp (lam * z)) (fun z hz => by
    have h2 : HasDerivWithinAt (fun z => Real.exp (lam * z)) (Real.exp (lam * z) * (lam * 1))
      (Icc 0 t) z := (((hasDerivAt_id z).const_mul lam).exp).hasDerivWithinAt
    exact ((h z hz).fun_mul h2).congr_deriv (by ring)) hs
  rw [neg_mul, Real.exp_neg, ← div_eq_mul_inv, eq_div_iff (Real.exp_pos _).ne']; simpa using h1

/-- Entry 47, half-life: the amount is halved after the time `log 2 / lam`. -/
theorem half_life {lam : ℝ} (hl : lam ≠ 0) (P₀ s : ℝ) :
    P₀ * Real.exp (-lam * (s + Real.log 2 / lam)) = P₀ * Real.exp (-lam * s) / 2 := by
  have : -lam * (s + Real.log 2 / lam) = -lam * s - Real.log 2 := by field_simp; ring
  rw [this, Real.exp_sub, Real.exp_log two_pos]; ring

/-- Entry 47, **isochron equation**: at the time `t` a closed sample satisfies
`Q / S = (Q / S)₀ + (exp (lam t) - 1) P / S`. -/
theorem isochron_line {lam t : ℝ} (ht : 0 ≤ t) {P Q : ℝ → ℝ} {S : ℝ} (h : Sample lam t P Q S) :
    Q t / S = Q 0 / S + (Real.exp (lam * t) - 1) * (P t / S) := by
  have hm : t ∈ Icc 0 t := right_mem_Icc.2 ht
  have h1 := Fields.const_of_deriv_zero (f := fun z => P z + Q z)
    (fun z hz => ((h.decay z hz).fun_add (h.growth z hz)).congr_deriv (by ring)) hm
  have h2 := decay_law h.decay hm
  have h3 : P 0 = P t * Real.exp (lam * t) := by
    rw [h2, mul_assoc, ← Real.exp_add]; simp
  have := h.stable_pos
  have h4 : Q t = Q 0 + (Real.exp (lam * t) - 1) * P t := by linarith
  rw [h4]; field_simp

/-- Entry 47, **isochron dating**: samples of the same age `t` with a common initial ratio `r₀` of
daughter to stable isotope lie, in the plane `(P / S, Q / S)`, on one line with intercept `r₀` and slope
`m = exp (lam t) - 1`; the age is `log (1 + m) / lam`; and the slope can be read off any two samples with
different `P / S`. -/
theorem isochron_dating {ι : Type*} {lam t r₀ : ℝ} (hl : 0 < lam) (ht : 0 ≤ t) {P Q : ι → ℝ → ℝ}
    {S : ι → ℝ} (h : ∀ i, Sample lam t (P i) (Q i) (S i)) (h0 : ∀ i, Q i 0 / S i = r₀) :
    ∃ m : ℝ, (∀ i, Q i t / S i = r₀ + m * (P i t / S i)) ∧ t = Real.log (1 + m) / lam ∧
      ∀ i j, P i t / S i ≠ P j t / S j →
        (Q i t / S i - Q j t / S j) / (P i t / S i - P j t / S j) = m := by
  have hline : ∀ i, Q i t / S i = r₀ + (Real.exp (lam * t) - 1) * (P i t / S i) := fun i => by
    rw [isochron_line ht (h i), h0]
  refine ⟨Real.exp (lam * t) - 1, hline, ?_, fun i j hij => ?_⟩
  · rw [add_sub_cancel, Real.log_exp]; field_simp
  · rw [hline i, hline j, div_eq_iff (sub_ne_zero.2 hij)]; ring

end Discipline.Isochron
