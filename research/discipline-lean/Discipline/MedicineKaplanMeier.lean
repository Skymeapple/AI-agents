import Mathlib

/-! # The Kaplan-Meier estimator (39)

Subject `i` is observed until time `T i`; `δ i` says whether this is a death, otherwise the
observation is censored. A lifetime distribution is a measure `ν` on `ℝ` of total mass at most `1`, the
missing mass being the probability of surviving forever. This is needed because the estimator does
not reach `0` if the last observation is censored. -/

namespace Discipline.KaplanMeier

open MeasureTheory Finset

variable {ι : Type*} [Fintype ι] (T : ι → ℝ) (δ : ι → Prop) [DecidablePred δ]

/-- Times at which deaths are observed. -/
noncomputable def deathTimes : Finset ℝ := ({i | δ i} : Finset ι).image T

/-- Number of deaths at time `t`. -/
noncomputable def deaths (t : ℝ) : ℕ := #{i | δ i ∧ T i = t}

/-- Number at risk at time `t`: subjects observed up to `t` or longer (those censored at `t`
included). -/
noncomputable def atRisk (t : ℝ) : ℕ := #{i | t ≤ T i}

/-- Survival function `S(t) = P(lifetime > t)`. -/
noncomputable def survival (ν : Measure ℝ) (t : ℝ) : ℝ := 1 - ν.real (Set.Iic t)

/-- Nonparametric likelihood of the data: a death at `T i` contributes the probability of dying
exactly then, a censored observation the probability of surviving beyond `T i`. -/
noncomputable def likelihood (ν : Measure ℝ) : ℝ :=
  ∏ i, if δ i then ν.real {T i} else survival ν (T i)

/-- The Kaplan-Meier (product-limit) estimator of the survival function. -/
noncomputable def productLimit (t : ℝ) : ℝ :=
  ∏ τ ∈ deathTimes T δ with τ ≤ t, (1 - (deaths T δ τ : ℝ) / atRisk T τ)

/-- Survival curve with hazards `h` at the death times `D`. -/
noncomputable def curve (D : Finset ℝ) (h : ℝ → ℝ) (t : ℝ) : ℝ := ∏ τ ∈ D with τ ≤ t, (1 - h τ)

/-- Left limit of `curve`. -/
noncomputable def curveLeft (D : Finset ℝ) (h : ℝ → ℝ) (t : ℝ) : ℝ := ∏ τ ∈ D with τ < t, (1 - h τ)

/-- Likelihood in terms of hazards. -/
noncomputable def hazardLikelihood (h : ℝ → ℝ) : ℝ :=
  ∏ i, if δ i then h (T i) * curveLeft (deathTimes T δ) h (T i)
    else curve (deathTimes T δ) h (T i)

/-- The discrete distribution belonging to the product-limit estimator. -/
noncomputable def kaplanMeier : Measure ℝ :=
  ∑ τ ∈ deathTimes T δ, ENNReal.ofReal ((deaths T δ τ : ℝ) / atRisk T τ *
    curveLeft (deathTimes T δ) (fun τ => (deaths T δ τ : ℝ) / atRisk T τ) τ) • Measure.dirac τ

variable {T δ}

theorem deaths_le (t : ℝ) : deaths T δ t ≤ atRisk T t :=
  card_le_card fun i hi => by
    rw [mem_filter] at hi ⊢; exact ⟨hi.1, hi.2.2.ge⟩

theorem deaths_pos {t : ℝ} (ht : t ∈ deathTimes T δ) : 0 < deaths T δ t := by
  obtain ⟨i, hi, rfl⟩ := mem_image.1 ht
  exact card_pos.2 ⟨i, by simpa using hi⟩

theorem hazard_mem (t : ℝ) : (deaths T δ t : ℝ) / atRisk T t ∈ Set.Icc (0 : ℝ) 1 :=
  ⟨by positivity, div_le_one_of_le₀ (by exact_mod_cast deaths_le t) (Nat.cast_nonneg _)⟩

/-! ### The hazards of the binomial factors -/

/-- `h ^ d (1 - h) ^ e` is largest at `h = d / (d + e)`. -/
theorem binomial_le {d e : ℕ} (hd : 0 < d) {h : ℝ} (h0 : 0 ≤ h) (h1 : h ≤ 1) :
    h ^ d * (1 - h) ^ e ≤ ((d : ℝ) / (d + e : ℕ)) ^ d * (1 - (d : ℝ) / (d + e : ℕ)) ^ e := by
  have hd' : (0 : ℝ) < d := by exact_mod_cast hd
  have hn : (0 : ℝ) < (d + e : ℕ) := by exact_mod_cast Nat.add_pos_left hd e
  have hne : (d : ℝ) + e = (d + e : ℕ) := by push_cast; ring
  set n : ℝ := ((d + e : ℕ) : ℝ)
  rcases Nat.eq_zero_or_pos e with rfl | he
  · have hnd : n = d := by rw [← hne]; simp
    rw [hnd, div_self hd'.ne']
    simpa using pow_le_one₀ h0 h1
  have he' : (0 : ℝ) < e := by exact_mod_cast he
  have hq : 1 - (d : ℝ) / n = e / n := by rw [one_sub_div hn.ne', ← hne]; ring
  rw [hq]
  have a1 : h ≤ d / n * Real.exp (n * h / d - 1) := by
    have := mul_le_mul_of_nonneg_left (Real.add_one_le_exp (n * h / d - 1))
      (div_pos hd' hn).le
    refine le_trans (le_of_eq ?_) this
    field_simp; ring
  have a2 : 1 - h ≤ e / n * Real.exp (n * (1 - h) / e - 1) := by
    have := mul_le_mul_of_nonneg_left (Real.add_one_le_exp (n * (1 - h) / e - 1))
      (div_pos he' hn).le
    refine le_trans (le_of_eq ?_) this
    field_simp; ring
  calc h ^ d * (1 - h) ^ e ≤ (d / n * Real.exp (n * h / d - 1)) ^ d *
        (e / n * Real.exp (n * (1 - h) / e - 1)) ^ e :=
        mul_le_mul (pow_le_pow_left₀ h0 a1 d) (pow_le_pow_left₀ (by linarith) a2 e)
          (pow_nonneg (by linarith) e) (by positivity)
    _ = (d / n) ^ d * (e / n) ^ e * Real.exp (d * (n * h / d - 1) + e * (n * (1 - h) / e - 1)) := by
        rw [mul_pow, mul_pow, ← Real.exp_nat_mul, ← Real.exp_nat_mul, Real.exp_add]; ring
    _ = (d / n) ^ d * (e / n) ^ e := by
        have : (d : ℝ) * (n * h / d - 1) + e * (n * (1 - h) / e - 1) = 0 := by
          field_simp; linarith
        rw [this, Real.exp_zero, mul_one]

/-- The hazard likelihood factorises over the death times. -/
theorem hazardLikelihood_eq (h : ℝ → ℝ) : hazardLikelihood T δ h =
    ∏ τ ∈ deathTimes T δ, h τ ^ deaths T δ τ * (1 - h τ) ^ (atRisk T τ - deaths T δ τ) := by
  classical
  have h1 : ∀ i, (if δ i then h (T i) * curveLeft (deathTimes T δ) h (T i)
      else curve (deathTimes T δ) h (T i)) = ∏ τ ∈ deathTimes T δ,
        (if δ i ∧ T i = τ then h τ else 1) * (if τ ≤ T i ∧ ¬ (δ i ∧ T i = τ) then 1 - h τ else 1) := by
    intro i
    rw [prod_mul_distrib]
    by_cases hi : δ i
    · have hmem : T i ∈ deathTimes T δ := mem_image.2 ⟨i, by simpa using hi, rfl⟩
      simp only [hi, true_and, if_true, prod_ite_eq, hmem]
      congr 1
      rw [curveLeft, prod_filter]
      refine prod_congr rfl fun τ _ => ?_
      have : τ < T i ↔ τ ≤ T i ∧ ¬ T i = τ := by rw [lt_iff_le_and_ne, ne_comm]
      simp only [this]
    · simp only [hi, false_and, if_false, prod_const_one, one_mul, not_false_eq_true, and_true]
      rw [curve, prod_filter]
  rw [hazardLikelihood, prod_congr rfl fun i _ => h1 i, prod_comm]
  refine prod_congr rfl fun τ _ => ?_
  rw [prod_mul_distrib, ← prod_filter, ← prod_filter, prod_const, prod_const]
  congr 2
  have hsplit : #{i | τ ≤ T i ∧ ¬ (δ i ∧ T i = τ)} + deaths T δ τ = atRisk T τ := by
    rw [deaths, atRisk, ← card_union_of_disjoint]
    · congr 1
      ext i
      simp only [mem_union, mem_filter, mem_univ, true_and]
      constructor
      · rintro (h | h)
        · exact h.1
        · exact h.2.ge
      · intro h
        by_cases h' : δ i ∧ T i = τ
        · exact Or.inr h'
        · exact Or.inl ⟨h, h'⟩
    · rw [disjoint_filter]
      exact fun i _ h h' => h.2 h'
  omega

/-- The Kaplan-Meier hazards maximise the hazard likelihood. -/
theorem hazardLikelihood_le {h : ℝ → ℝ} (h01 : ∀ t, h t ∈ Set.Icc (0 : ℝ) 1) :
    hazardLikelihood T δ h ≤ hazardLikelihood T δ fun τ => (deaths T δ τ : ℝ) / atRisk T τ := by
  rw [hazardLikelihood_eq, hazardLikelihood_eq]
  refine prod_le_prod₀ (fun τ _ => mul_nonneg (pow_nonneg (h01 τ).1 _)
    (pow_nonneg (by linarith [(h01 τ).2]) _)) fun τ hτ => ?_
  have := binomial_le (e := atRisk T τ - deaths T δ τ) (deaths_pos hτ) (h01 τ).1 (h01 τ).2
  rwa [Nat.add_sub_cancel' (deaths_le τ)] at this

/-! ### Arbitrary distributions are dominated by their hazards -/

/-- The hazard of `ν` at `t`: probability of dying at `t` given survival until just before. -/
noncomputable def hazard (ν : Measure ℝ) (t : ℝ) : ℝ := ν.real {t} / (1 - ν.real (Set.Iio t))

section

variable {ν : Measure ℝ} (hν : ν Set.univ ≤ 1)

include hν

theorem finite_of_le : IsFiniteMeasure ν := ⟨hν.trans_lt ENNReal.one_lt_top⟩

theorem real_le_one (s : Set ℝ) : ν.real s ≤ 1 := by
  have := finite_of_le hν
  exact ENNReal.toReal_le_of_le_ofReal zero_le_one
    ((measure_mono (Set.subset_univ s)).trans (by simpa using hν))

theorem iic_eq (t : ℝ) : ν.real (Set.Iic t) = ν.real (Set.Iio t) + ν.real {t} := by
  have := finite_of_le hν
  rw [← Set.Iio_union_right, measureReal_union (by simp) (measurableSet_singleton t)]

theorem hazard_mem_Icc (t : ℝ) : hazard ν t ∈ Set.Icc (0 : ℝ) 1 := by
  have h1 := real_le_one hν (Set.Iic t)
  rw [iic_eq hν] at h1
  have h2 := real_le_one hν (Set.Iio t)
  exact ⟨div_nonneg measureReal_nonneg (by linarith), div_le_one_of_le₀ (by linarith) (by linarith)⟩

theorem hazard_mul (t : ℝ) : hazard ν t * (1 - ν.real (Set.Iio t)) = ν.real {t} := by
  have h1 := real_le_one hν (Set.Iic t)
  rw [iic_eq hν] at h1
  by_cases h : 1 - ν.real (Set.Iio t) = 0
  · rw [h, mul_zero]
    exact le_antisymm measureReal_nonneg (by linarith)
  · rw [hazard, div_mul_cancel₀ _ h]

theorem survival_le_prod (D : Finset ℝ) : ∀ A : Set ℝ, (∀ τ ∈ D, Set.Iic τ ⊆ A) →
    1 - ν.real A ≤ ∏ τ ∈ D, (1 - hazard ν τ) := by
  have := finite_of_le hν
  induction D using Finset.induction_on_max with
  | empty => intro A _; simp
  | insert a s hs ih =>
    intro A hA
    rw [prod_insert fun h => lt_irrefl _ (hs a h)]
    have h1 : ν.real (Set.Iic a) ≤ ν.real A := measureReal_mono (hA a (mem_insert_self a s))
    have h2 : 1 - ν.real (Set.Iic a) = (1 - hazard ν a) * (1 - ν.real (Set.Iio a)) := by
      rw [iic_eq hν, sub_mul, hazard_mul hν]; ring
    have h3 := ih (Set.Iio a) fun τ hτ => Set.Iic_subset_Iio.2 (hs τ hτ)
    calc 1 - ν.real A ≤ 1 - ν.real (Set.Iic a) := by linarith
      _ = (1 - hazard ν a) * (1 - ν.real (Set.Iio a)) := h2
      _ ≤ _ := mul_le_mul_of_nonneg_left h3 (by linarith [(hazard_mem_Icc hν a).2])

theorem likelihood_le_hazard : likelihood T δ ν ≤ hazardLikelihood T δ (hazard ν) := by
  refine prod_le_prod₀ (fun i _ => ?_) fun i _ => ?_
  · split_ifs
    · exact measureReal_nonneg
    · exact sub_nonneg.2 (real_le_one hν _)
  · split_ifs
    · rw [← hazard_mul hν]
      refine mul_le_mul_of_nonneg_left (survival_le_prod hν _ _ fun τ hτ => ?_) (hazard_mem_Icc hν _).1
      exact Set.Iic_subset_Iio.2 (mem_filter.1 hτ).2
    · exact survival_le_prod hν _ _ fun τ hτ => Set.Iic_subset_Iic.2 (mem_filter.1 hτ).2

end

/-! ### The Kaplan-Meier distribution -/

theorem curveLeft_nonneg (t : ℝ) :
    0 ≤ curveLeft (deathTimes T δ) (fun τ => (deaths T δ τ : ℝ) / atRisk T τ) t :=
  prod_nonneg fun τ _ => by linarith [(hazard_mem (T := T) (δ := δ) τ).2]

theorem kaplanMeier_apply {s : Set ℝ} (hs : MeasurableSet s) [DecidablePred (· ∈ s)] :
    kaplanMeier T δ s = ENNReal.ofReal (∑ τ ∈ deathTimes T δ with τ ∈ s,
      (deaths T δ τ : ℝ) / atRisk T τ *
        curveLeft (deathTimes T δ) (fun τ => (deaths T δ τ : ℝ) / atRisk T τ) τ) := by
  rw [kaplanMeier, Measure.finsetSum_apply, ENNReal.ofReal_sum_of_nonneg fun τ _ =>
    mul_nonneg (hazard_mem τ).1 (curveLeft_nonneg τ), sum_filter]
  refine sum_congr rfl fun τ _ => ?_
  rw [Measure.smul_apply, Measure.dirac_apply' _ hs, smul_eq_mul]
  by_cases h : τ ∈ s <;> simp [h]

theorem kaplanMeier_real {s : Set ℝ} (hs : MeasurableSet s) [DecidablePred (· ∈ s)] :
    (kaplanMeier T δ).real s = ∑ τ ∈ deathTimes T δ with τ ∈ s,
      (deaths T δ τ : ℝ) / atRisk T τ *
        curveLeft (deathTimes T δ) (fun τ => (deaths T δ τ : ℝ) / atRisk T τ) τ := by
  rw [measureReal_def, kaplanMeier_apply hs, ENNReal.toReal_ofReal]
  exact sum_nonneg fun τ _ => mul_nonneg (hazard_mem τ).1 (curveLeft_nonneg τ)

/-- Telescoping: the masses add up to one minus the product. -/
theorem telescope (D : Finset ℝ) (h : ℝ → ℝ) (p : ℝ → Prop) [DecidablePred p]
    (hp : ∀ x y, x < y → p y → p x) :
    ∑ τ ∈ D with p τ, h τ * curveLeft D h τ = 1 - ∏ τ ∈ D with p τ, (1 - h τ) := by
  rw [prod_one_sub_ordered, sub_sub_cancel]
  refine sum_congr rfl fun τ hτ => ?_
  rw [curveLeft, filter_filter]
  congr 2
  ext x
  simp only [mem_filter]
  exact ⟨fun h => ⟨h.1, hp x τ h.2 (mem_filter.1 hτ).2, h.2⟩, fun h => ⟨h.1, h.2.2⟩⟩

/-- The product-limit estimator is the survival function of the distribution `kaplanMeier`, whose total
mass is at most `1`. -/
theorem survival_kaplanMeier :
    kaplanMeier T δ Set.univ ≤ 1 ∧ ∀ t, survival (kaplanMeier T δ) t = productLimit T δ t := by
  classical
  constructor
  · rw [kaplanMeier_apply MeasurableSet.univ, telescope _ _ _ (fun _ _ _ _ => Set.mem_univ _)]
    refine ENNReal.ofReal_le_one.2 (sub_le_self _ ?_)
    exact prod_nonneg fun τ _ => by linarith [(hazard_mem (T := T) (δ := δ) τ).2]
  · intro t
    rw [survival, kaplanMeier_real measurableSet_Iic,
      telescope _ _ (· ∈ Set.Iic t) (fun x y h (hy : y ≤ t) => (h.le.trans hy : x ≤ t)), sub_sub_cancel]
    rfl

theorem likelihood_kaplanMeier : likelihood T δ (kaplanMeier T δ) =
    hazardLikelihood T δ fun τ => (deaths T δ τ : ℝ) / atRisk T τ := by
  classical
  refine prod_congr rfl fun i _ => ?_
  split_ifs with hi
  · have hmem : T i ∈ deathTimes T δ := mem_image.2 ⟨i, by simpa using hi, rfl⟩
    rw [kaplanMeier_real (measurableSet_singleton _)]
    have : ({τ ∈ deathTimes T δ | τ ∈ ({T i} : Set ℝ)} : Finset ℝ) = {T i} := by
      ext x
      simp only [mem_filter, Set.mem_singleton_iff, mem_singleton]
      exact ⟨fun h => h.2, fun h => ⟨h ▸ hmem, h⟩⟩
    rw [this, sum_singleton]
  · exact survival_kaplanMeier.2 (T i)

/-- Entry 39, **Kaplan-Meier estimator**: for finite censored data, the product-limit estimator
`S(t) = ∏_{τ ≤ t} (1 - d_τ / n_τ)` (product over the observed death times, `d_τ` deaths among `n_τ` at
risk) is the survival function of a distribution that maximises the nonparametric likelihood among
all lifetime distributions, that is all measures on `ℝ` of total mass at most `1`. -/
theorem kaplan_meier :
    kaplanMeier T δ Set.univ ≤ 1 ∧ (∀ t, survival (kaplanMeier T δ) t = productLimit T δ t) ∧
      ∀ ν : Measure ℝ, ν Set.univ ≤ 1 → likelihood T δ ν ≤ likelihood T δ (kaplanMeier T δ) :=
  ⟨survival_kaplanMeier.1, survival_kaplanMeier.2, fun ν hν => by
    rw [likelihood_kaplanMeier]
    exact (likelihood_le_hazard hν).trans (hazardLikelihood_le (hazard_mem_Icc hν))⟩

end Discipline.KaplanMeier
