import Mathlib

/-! # Kingman's coalescent (28)

Time is measured in units of `N` generations of a haploid population of size `N`. While there are `k`
lineages, each of the `k (k - 1) / 2` pairs coalesces at rate `1`, so the waiting time `T k` until the
next coalescence is exponential with that rate. -/

namespace Discipline.Coalescent

open MeasureTheory ProbabilityTheory Finset

/-- Coalescence rate of `k` lineages. -/
noncomputable def rate (k : ℕ) : ℝ := k.choose 2

theorem rate_eq (k : ℕ) : rate k = k * (k - 1) / 2 := Nat.cast_choose_two ℝ k

theorem rate_pos {k : ℕ} (hk : 2 ≤ k) : 0 < rate k := by
  have := Nat.choose_pos hk
  rw [rate]; exact_mod_cast this

/-- The waiting times of the coalescent of `n` lineages: independent, `T k` exponential with rate
`k (k - 1) / 2` for `k = 2, …, n`. -/
structure WaitingTimes {Ω : Type*} [MeasurableSpace Ω] (P : Measure Ω) (n : ℕ) (T : ℕ → Ω → ℝ) :
    Prop where
  law : ∀ k ∈ Icc 2 n, HasLaw (T k) (expMeasure (rate k)) P
  indep : iIndepFun (fun (k : Icc 2 n) => T k) P

/-- The mean of an exponential distribution. -/
theorem integral_expMeasure {r : ℝ} (hr : 0 < r) :
    Integrable id (expMeasure r) ∧ ∫ x, x ∂(expMeasure r) = 1 / r := by
  have hpdf : ∀ᵐ x : ℝ, (gammaPDF 1 r x).toReal • x =
      (Set.Ioi (0 : ℝ)).indicator (fun x => r * (x ^ ((2 : ℝ) - 1) * Real.exp (-(r * x)))) x := by
    refine ae_of_all _ fun x => ?_
    by_cases hx : 0 < x
    · rw [gammaPDF_of_nonneg hx.le, Set.indicator_of_mem (Set.mem_Ioi.2 hx),
        ENNReal.toReal_ofReal (by positivity), smul_eq_mul]
      norm_num [Real.Gamma_one]
      ring
    · rw [Set.indicator_of_notMem (by simpa using hx)]
      rcases lt_or_eq_of_le (not_lt.1 hx) with h | h
      · rw [gammaPDF_of_neg h]; simp
      · rw [h, smul_zero]
  have hint : IntegrableOn (fun x : ℝ => r * (x ^ ((2 : ℝ) - 1) * Real.exp (-(r * x)))) (Set.Ioi 0) := by
    have := (Real.GammaIntegral_convergent (s := 2) (by norm_num))
    have h2 := (integrableOn_Ioi_comp_mul_left_iff
      (fun x : ℝ => Real.exp (-x) * x ^ ((2 : ℝ) - 1)) 0 hr).2 (by simpa using this)
    refine h2.congr_fun (fun x hx => ?_) measurableSet_Ioi
    have hx : 0 < x := hx
    simp only [show (2 : ℝ) - 1 = 1 by norm_num, Real.rpow_one]
    ring
  have hm : Measurable (gammaPDF 1 r) := (measurable_gammaPDFReal 1 r).ennreal_ofReal
  have hlt : ∀ᵐ x : ℝ, gammaPDF 1 r x < ⊤ := ae_of_all _ fun x => ENNReal.ofReal_lt_top
  constructor
  · rw [expMeasure, gammaMeasure, integrable_withDensity_iff_integrable_smul' hm hlt]
    exact (integrable_congr hpdf).2 ((integrable_indicator_iff measurableSet_Ioi).2 hint)
  · rw [expMeasure, gammaMeasure, integral_withDensity_eq_integral_toReal_smul hm hlt,
      integral_congr_ae hpdf, integral_indicator measurableSet_Ioi, integral_const_mul,
      Real.integral_rpow_mul_exp_neg_mul_Ioi (by norm_num) hr]
    rw [Real.Gamma_two]
    norm_num
    field_simp

/-- The model is realised on a probability space, for every `n`. -/
theorem exists_waitingTimes (n : ℕ) : ∃ (Ω : Type) (_ : MeasurableSpace Ω) (P : Measure Ω)
    (T : ℕ → Ω → ℝ), IsProbabilityMeasure P ∧ WaitingTimes P n T := by
  have : ∀ k : Icc 2 n, IsProbabilityMeasure (expMeasure (rate k)) := fun k =>
    isProbabilityMeasure_expMeasure (rate_pos (mem_Icc.1 k.2).1)
  obtain ⟨Ω, hΩ, P, X, hX, hlaw, hind, hP⟩ := exists_hasLaw_indepFun (fun _ : Icc 2 n => ℝ)
    (fun k => expMeasure (rate k))
  refine ⟨Ω, hΩ, P, fun k ω => if hk : k ∈ Icc 2 n then X ⟨k, hk⟩ ω else 0, hP, fun k hk => ?_, ?_⟩
  · simp only [hk, dif_pos]; exact hlaw ⟨k, hk⟩
  · convert hind using 1
    funext k ω
    simp [k.2]

variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} {n : ℕ} {T : ℕ → Ω → ℝ}

/-- Time to the most recent common ancestor: the sum of all waiting times. -/
def timeToAncestor (n : ℕ) (T : ℕ → Ω → ℝ) (ω : Ω) : ℝ := ∑ k ∈ Icc 2 n, T k ω

/-- Total branch length of the genealogy: during `T k` there are `k` branches. -/
def totalLength (n : ℕ) (T : ℕ → Ω → ℝ) (ω : Ω) : ℝ := ∑ k ∈ Icc 2 n, k * T k ω

theorem WaitingTimes.integral (h : WaitingTimes P n T) {k : ℕ} (hk : k ∈ Icc 2 n) :
    Integrable (T k) P ∧ ∫ ω, T k ω ∂P = 2 / (k * (k - 1)) := by
  have hl := h.law k hk
  obtain ⟨i1, i2⟩ := integral_expMeasure (rate_pos (mem_Icc.1 hk).1)
  constructor
  · rw [← hl.map_eq] at i1
    exact i1.comp_aemeasurable hl.aemeasurable
  · rw [hl.integral_eq, i2, rate_eq, one_div_div]

/-- Entry 28, **Kingman coalescent, time to the common ancestor**: for `n ≥ 1` lineages its expectation
is `2 (1 - 1 / n)` (in units of `N` generations). -/
theorem expected_timeToAncestor (h : WaitingTimes P n T) (hn : 1 ≤ n) :
    ∫ ω, timeToAncestor n T ω ∂P = 2 * (1 - 1 / n) := by
  have h1 : ∫ ω, timeToAncestor n T ω ∂P = ∑ k ∈ Icc 2 n, (2 / (k * (k - 1)) : ℝ) := by
    simp only [timeToAncestor]
    rw [integral_finsetSum _ fun k hk => (h.integral hk).1]
    exact sum_congr rfl fun k hk => (h.integral hk).2
  rw [h1]
  clear h1 h
  induction n, hn using Nat.le_induction with
  | base => simp
  | succ n hn ih =>
    rw [sum_Icc_succ_top (by omega), ih]
    have : (0 : ℝ) < n := by exact_mod_cast hn
    push_cast
    rw [add_sub_cancel_right]
    field_simp
    ring

/-- Entry 28, **Kingman coalescent, total branch length**: its expectation is
`2 (1 + 1/2 + … + 1/(n - 1))`. -/
theorem expected_totalLength (h : WaitingTimes P n T) :
    ∫ ω, totalLength n T ω ∂P = 2 * ∑ k ∈ Icc 1 (n - 1), (1 / k : ℝ) := by
  have h1 : ∫ ω, totalLength n T ω ∂P = ∑ k ∈ Icc 2 n, (2 / (k - 1) : ℝ) := by
    simp only [totalLength]
    rw [integral_finsetSum _ fun k hk => (h.integral hk).1.const_mul _]
    refine sum_congr rfl fun k hk => ?_
    rw [integral_const_mul, (h.integral hk).2]
    have h2 : (2 : ℝ) ≤ k := by exact_mod_cast (mem_Icc.1 hk).1
    have h3 : (k : ℝ) - 1 ≠ 0 := by linarith
    have h4 : (k : ℝ) ≠ 0 := by linarith
    field_simp
  rw [h1, mul_sum]
  refine sum_bij' (fun k _ => k - 1) (fun k _ => k + 1) ?_ ?_ ?_ ?_ ?_
  · intro k hk; rw [mem_Icc] at hk ⊢; omega
  · intro k hk; rw [mem_Icc] at hk ⊢; omega
  · intro k hk; rw [mem_Icc] at hk; omega
  · intro k hk; omega
  · intro k hk
    rw [mem_Icc] at hk
    rw [Nat.cast_sub (by omega)]
    push_cast; ring

end Discipline.Coalescent
