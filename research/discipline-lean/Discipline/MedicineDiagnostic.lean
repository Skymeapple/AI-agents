import Mathlib

/-! # Diagnostic tests (36) -/

namespace Discipline.Diagnostic

open MeasureTheory ProbabilityTheory Set

/-- Positive predictive value as a function of sensitivity, specificity, prevalence. -/
noncomputable def ppv (se sp p : ℝ) : ℝ := se * p / (se * p + (1 - sp) * (1 - p))

/-- Negative predictive value as a function of sensitivity, specificity, prevalence. -/
noncomputable def npv (se sp p : ℝ) : ℝ := sp * (1 - p) / (sp * (1 - p) + (1 - se) * p)

variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P] {D T : Set Ω}

theorem cond_real (hD : MeasurableSet D) (T : Set Ω) :
    (P[T | D]).toReal = P.real (D ∩ T) / P.real D := by
  rw [cond_apply hD, ENNReal.toReal_mul, ENNReal.toReal_inv, div_eq_inv_mul]; rfl

/-- Entry 36, **predictive values of a diagnostic test**: on any probability space with disease event
`D` and positive test event `T`, the probability of disease given a positive test, and of health
given a negative test, are the stated functions of sensitivity `P(T | D)`, specificity
`P(Tᶜ | Dᶜ)` and prevalence `P(D)`, when the prevalence is strictly between `0` and `1`. -/
theorem predictive_values (hD : MeasurableSet D) (hT : MeasurableSet T) (h0 : 0 < P.real D)
    (h1 : P.real D < 1) :
    (P[D | T]).toReal = ppv (P[T | D]).toReal (P[Tᶜ | Dᶜ]).toReal (P.real D) ∧
    (P[Dᶜ | Tᶜ]).toReal = npv (P[T | D]).toReal (P[Tᶜ | Dᶜ]).toReal (P.real D) := by
  have hDc : P.real Dᶜ = 1 - P.real D := probReal_compl_eq_one_sub hD
  have hq : 0 < 1 - P.real D := by linarith
  have a1 : P.real (D ∩ T) + P.real (D ∩ Tᶜ) = P.real D := by
    rw [← diff_eq]; exact measureReal_inter_add_diff hT
  have a2 : P.real (Dᶜ ∩ T) + P.real (Dᶜ ∩ Tᶜ) = 1 - P.real D := by
    rw [← diff_eq, ← hDc]; exact measureReal_inter_add_diff hT
  have a3 : P.real (T ∩ D) + P.real (T ∩ Dᶜ) = P.real T := by
    rw [← diff_eq]; exact measureReal_inter_add_diff hD
  have a4 : P.real (Tᶜ ∩ D) + P.real (Tᶜ ∩ Dᶜ) = P.real Tᶜ := by
    rw [← diff_eq]; exact measureReal_inter_add_diff hD
  rw [cond_real hT, cond_real hT.compl, cond_real hD, cond_real hD.compl, hDc, ppv, npv, ← a3, ← a4,
    inter_comm T D, inter_comm T Dᶜ, inter_comm Tᶜ D, inter_comm Tᶜ Dᶜ]
  have h0' := h0.ne'
  have hq' := hq.ne'
  constructor
  · have e1 : P.real (D ∩ T) / P.real D * P.real D = P.real (D ∩ T) := by field_simp
    have e2 : (1 - P.real (Dᶜ ∩ Tᶜ) / (1 - P.real D)) * (1 - P.real D) = P.real (Dᶜ ∩ T) := by
      field_simp; linarith
    rw [e1, e2]
  · have e1 : P.real (Dᶜ ∩ Tᶜ) / (1 - P.real D) * (1 - P.real D) = P.real (Dᶜ ∩ Tᶜ) := by field_simp
    have e2 : (1 - P.real (D ∩ T) / P.real D) * P.real D = P.real (D ∩ Tᶜ) := by
      field_simp; linarith
    rw [e1, e2, add_comm]

/-- Entry 36, **predictive values are monotone in prevalence**: for fixed sensitivity and specificity
in `(0, 1)`, the positive predictive value strictly increases and the negative predictive value
strictly decreases with the prevalence on `[0, 1]`. -/
theorem predictive_monotone {se sp : ℝ} (h1 : 0 < se) (h1' : se < 1) (h2 : 0 < sp) (h2' : sp < 1) :
    StrictMonoOn (ppv se sp) (Icc 0 1) ∧ StrictAntiOn (npv se sp) (Icc 0 1) := by
  have pos : ∀ a b : ℝ, 0 < a → 0 < b → ∀ p ∈ Icc (0 : ℝ) 1, 0 < a * p + b * (1 - p) := by
    intro a b ha hb p hp
    rcases hp.1.eq_or_lt with rfl | h
    · simpa using hb
    · have := mul_pos ha h
      have := mul_nonneg hb.le (sub_nonneg.2 hp.2)
      linarith
  constructor
  · intro p hp q hq h
    have h3 : 0 < 1 - sp := by linarith
    rw [ppv, ppv, div_lt_div_iff₀ (pos _ _ h1 h3 p hp) (pos _ _ h1 h3 q hq)]
    nlinarith [mul_pos (mul_pos h1 h3) (sub_pos.2 h)]
  · intro p hp q hq h
    have h3 : 0 < 1 - se := by linarith
    have a := pos _ _ h3 h2 p hp
    have b := pos _ _ h3 h2 q hq
    rw [npv, npv, div_lt_div_iff₀ (by linarith) (by linarith)]
    nlinarith [mul_pos (mul_pos h2 h3) (sub_pos.2 h)]

theorem npv_eq_ppv (se sp p : ℝ) : npv se sp p = ppv sp se (1 - p) := by
  unfold npv ppv; ring_nf

/-- The weakly monotone part of `predictive_monotone_le`. -/
theorem ppv_monotoneOn {se sp : ℝ} (h1 : 0 ≤ se) (h2' : sp ≤ 1) :
    MonotoneOn (ppv se sp) (Icc 0 1) := by
  rintro p ⟨hp, hp'⟩ r ⟨hr, hr'⟩ hpr
  unfold ppv
  have a1 := mul_nonneg h1 hp
  have a2 := mul_nonneg h1 hr
  have b1 := mul_nonneg (sub_nonneg.2 h2') (sub_nonneg.2 hp')
  have b2 := mul_nonneg (sub_nonneg.2 h2') (sub_nonneg.2 hr')
  have k : 0 ≤ se * (1 - sp) * (r - p) :=
    mul_nonneg (mul_nonneg h1 (sub_nonneg.2 h2')) (sub_nonneg.2 hpr)
  rcases (add_nonneg a1 b1).eq_or_lt with h | h
  · rw [← h, div_zero]; positivity
  rcases (add_nonneg a2 b2).eq_or_lt with h' | h'
  · have e1 : se * r = 0 := by linarith
    have e2 : se * p = 0 := le_antisymm (e1 ▸ mul_le_mul_of_nonneg_left hpr h1) a1
    rw [e2]; simp [e1]
  · rw [div_le_div_iff₀ h h']; nlinarith

/-- Entry 36, **predictive values are monotone in prevalence, all tests**: for sensitivity and
specificity anywhere in `[0, 1]`, the positive predictive value is nondecreasing and the negative
predictive value is nonincreasing in the prevalence on `[0, 1]`. (Where a predictive value is `0 / 0`,
because the test result in question has probability zero, it has the value `0` here.) -/
theorem predictive_monotone_le {se sp : ℝ} (h1 : 0 ≤ se) (h1' : se ≤ 1) (h2 : 0 ≤ sp) (h2' : sp ≤ 1) :
    MonotoneOn (ppv se sp) (Icc 0 1) ∧ AntitoneOn (npv se sp) (Icc 0 1) := by
  refine ⟨ppv_monotoneOn h1 h2', fun p hp q hq h => ?_⟩
  rw [npv_eq_ppv, npv_eq_ppv]
  exact ppv_monotoneOn h2 h1' ⟨by linarith [hq.2], by linarith [hq.1]⟩
    ⟨by linarith [hp.2], by linarith [hp.1]⟩ (by linarith)

end Discipline.Diagnostic
