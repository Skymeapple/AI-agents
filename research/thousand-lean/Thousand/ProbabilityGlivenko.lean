import Mathlib.Probability.StrongLaw
import Mathlib.Probability.CDF
import Mathlib.Tactic

/-!
# The Glivenko–Cantelli theorem
-/

open MeasureTheory ProbabilityTheory Filter Set Topology

namespace Thousand.Glivenko

variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P] {X : ℕ → Ω → ℝ}

open Classical in
/-- The empirical distribution function of the sample `X 0 ω, …, X (n - 1) ω`: the fraction of sample
points which are `≤ x`. -/
noncomputable def empiricalCDF (X : ℕ → Ω → ℝ) (n : ℕ) (ω : Ω) (x : ℝ) : ℝ :=
  ((Finset.range n).filter fun i => X i ω ≤ x).card / n

/-- The fraction of sample points in a set. -/
noncomputable def freq (X : ℕ → Ω → ℝ) (n : ℕ) (ω : Ω) (s : Set ℝ) : ℝ :=
  (∑ i ∈ Finset.range n, s.indicator (fun _ => (1 : ℝ)) (X i ω)) / n

theorem empiricalCDF_eq (n : ℕ) (ω : Ω) (x : ℝ) :
    empiricalCDF X n ω x = freq X n ω (Iic x) := by
  classical
  simp [empiricalCDF, freq, indicator_apply, Finset.sum_boole]

theorem freq_mono (n : ℕ) (ω : Ω) {s t : Set ℝ} (h : s ⊆ t) : freq X n ω s ≤ freq X n ω t := by
  unfold freq
  exact div_le_div_of_nonneg_right (Finset.sum_le_sum fun i _ =>
    indicator_le_indicator_of_subset h (fun _ => zero_le_one) _) n.cast_nonneg

theorem freq_nonneg (n : ℕ) (ω : Ω) (s : Set ℝ) : 0 ≤ freq X n ω s :=
  div_nonneg (Finset.sum_nonneg fun _ _ => indicator_nonneg (fun _ _ => zero_le_one) _) n.cast_nonneg

theorem freq_le_one (n : ℕ) (ω : Ω) (s : Set ℝ) : freq X n ω s ≤ 1 := by
  refine div_le_one_of_le₀ ?_ n.cast_nonneg
  calc _ ≤ ∑ i ∈ Finset.range n, (1 : ℝ) :=
        Finset.sum_le_sum fun i _ => indicator_le' (fun _ _ => le_rfl) (fun _ _ => zero_le_one) _
    _ = n := by simp

/-- Strong law of large numbers for the frequency of a set. -/
theorem ae_tendsto_freq (hX : AEMeasurable (X 0) P)
    (hi : Pairwise (Function.onFun (fun f g => IndepFun f g P) X))
    (hd : ∀ n, IdentDistrib (X n) (X 0) P P) {s : Set ℝ} (hs : MeasurableSet s) :
    ∀ᵐ ω ∂P, Tendsto (fun n => freq X n ω s) atTop (𝓝 ((P.map (X 0)).real s)) := by
  have hm : Measurable (s.indicator fun _ => (1 : ℝ)) := measurable_const.indicator hs
  have h := strong_law_ae_real (μ := P) (fun n ω => s.indicator (fun _ => (1 : ℝ)) (X n ω)) ?_
    (fun i j hij => (hi hij).comp hm hm) (fun n => (hd n).comp hm)
  · have e : ∫ ω, s.indicator (fun _ => (1 : ℝ)) (X 0 ω) ∂P = (P.map (X 0)).real s := by
      rw [← integral_map hX hm.aestronglyMeasurable, integral_indicator hs]; simp
    rw [e] at h
    exact h
  · refine Integrable.of_bound (C := 1) (hm.comp_aemeasurable hX).aestronglyMeasurable
      (ae_of_all _ fun ω => ?_)
    by_cases h : X 0 ω ∈ s <;> simp [h]

/-- Lower quantile of the distribution `μ` at the level `c`. -/
noncomputable def quantile (μ : Measure ℝ) (c : ℝ) : ℝ := sInf {x | c ≤ cdf μ x}

variable {μ : Measure ℝ} [IsProbabilityMeasure μ]

theorem bddBelow_level {c : ℝ} (hc : 0 < c) : BddBelow {x | c ≤ cdf μ x} := by
  obtain ⟨b, hb⟩ := eventually_atBot.1 ((tendsto_cdf_atBot μ).eventually_lt_const hc)
  exact ⟨b, fun x hx => le_of_not_gt fun h => absurd (hb x h.le) (not_lt.2 hx)⟩

theorem quantile_le {c x : ℝ} (hc : 0 < c) (h : c ≤ cdf μ x) : quantile μ c ≤ x :=
  csInf_le (bddBelow_level hc) h

theorem le_cdf_quantile {c x : ℝ} (hc : 0 < c) (h : c ≤ cdf μ x) : c ≤ cdf μ (quantile μ c) := by
  have hr : Tendsto (cdf μ) (𝓝[>] (quantile μ c)) (𝓝 (cdf μ (quantile μ c))) :=
    ((cdf μ).right_continuous _).mono_left (nhdsWithin_mono _ Ioi_subset_Ici_self)
  refine ge_of_tendsto hr ?_
  filter_upwards [self_mem_nhdsWithin] with y hy
  obtain ⟨z, hz, hzy⟩ := exists_lt_of_csInf_lt ⟨x, h⟩ hy
  exact le_trans hz (monotone_cdf μ hzy.le)

theorem measure_Iio_quantile_le {c : ℝ} (hc : 0 < c) : μ.real (Iio (quantile μ c)) ≤ c := by
  have h1 : μ (Iio (quantile μ c)) = ENNReal.ofReal (Function.leftLim (cdf μ) (quantile μ c)) := by
    have h := (cdf μ).measure_Iio (tendsto_cdf_atBot μ) (quantile μ c)
    rwa [measure_cdf, sub_zero] at h
  rw [measureReal_def, h1]
  refine ENNReal.toReal_le_of_le_ofReal hc.le (ENNReal.ofReal_le_ofReal ?_)
  refine le_of_tendsto ((monotone_cdf μ).tendsto_leftLim _) ?_
  filter_upwards [self_mem_nhdsWithin] with y hy
  by_contra h
  exact absurd (quantile_le hc (not_le.1 h).le) (not_le.2 hy)

/-- Q544369, **Glivenko–Cantelli theorem**: let `X 0, X 1, …` be identically distributed, pairwise
independent real random variables (in particular i.i.d. ones) with distribution function `F`. Then
almost surely the empirical distribution functions converge to `F` uniformly on `ℝ`. -/
theorem glivenko_cantelli (hX : AEMeasurable (X 0) P)
    (hi : Pairwise (Function.onFun (fun f g => IndepFun f g P) X))
    (hd : ∀ n, IdentDistrib (X n) (X 0) P P) :
    ∀ᵐ ω ∂P, TendstoUniformly (fun n => empiricalCDF X n ω) (cdf (P.map (X 0))) atTop := by
  set μ := P.map (X 0) with hμ
  have h1 : ∀ᵐ ω ∂P, ∀ q : ℚ,
      Tendsto (fun n => freq X n ω (Iic (quantile μ q))) atTop (𝓝 (μ.real (Iic (quantile μ q)))) :=
    ae_all_iff.2 fun q => ae_tendsto_freq hX hi hd measurableSet_Iic
  have h2 : ∀ᵐ ω ∂P, ∀ q : ℚ,
      Tendsto (fun n => freq X n ω (Iio (quantile μ q))) atTop (𝓝 (μ.real (Iio (quantile μ q)))) :=
    ae_all_iff.2 fun q => ae_tendsto_freq hX hi hd measurableSet_Iio
  filter_upwards [h1, h2] with ω h1 h2
  rw [Metric.tendstoUniformly_iff]
  intro ε hε
  obtain ⟨k, hk⟩ := exists_nat_gt (2 / ε)
  have hk0 : (0 : ℝ) < k := (by positivity : 0 < 2 / ε).trans hk
  have hkε : 1 / (k : ℝ) < ε / 2 := by
    rw [div_lt_iff₀ hε] at hk
    rw [div_lt_iff₀ hk0]; linarith
  have e : ∀ᶠ n in atTop, ∀ j ∈ Finset.range (k + 1),
      dist (freq X n ω (Iic (quantile μ ((j / k : ℚ) : ℝ)))) (μ.real (Iic (quantile μ ((j / k : ℚ) : ℝ))))
        < ε / 2 ∧
      dist (freq X n ω (Iio (quantile μ ((j / k : ℚ) : ℝ)))) (μ.real (Iio (quantile μ ((j / k : ℚ) : ℝ))))
        < ε / 2 :=
    (Filter.eventually_all_finset _).2 fun j _ =>
      (Metric.tendsto_nhds.1 (h1 _) _ (half_pos hε)).and (Metric.tendsto_nhds.1 (h2 _) _ (half_pos hε))
  filter_upwards [e] with n hn x
  rw [dist_comm, Real.dist_eq, abs_lt, empiricalCDF_eq]
  have hF0 := cdf_nonneg μ x
  have hF1 := cdf_le_one μ x
  obtain ⟨j, hj1, hj2⟩ : ∃ j : ℕ, (j : ℝ) / k ≤ cdf μ x ∧ cdf μ x < (j + 1 : ℕ) / k := by
    refine ⟨⌊cdf μ x * k⌋₊, ?_, ?_⟩
    · rw [div_le_iff₀ hk0]; exact Nat.floor_le (by positivity)
    · rw [lt_div_iff₀ hk0]; push_cast; exact Nat.lt_floor_add_one _
  have hjk : j ≤ k := by
    have : (j : ℝ) / k ≤ 1 := hj1.trans hF1
    rw [div_le_one hk0] at this; exact_mod_cast this
  constructor
  · -- lower bound
    rcases Nat.eq_zero_or_pos j with h0 | h0
    · subst h0
      have := freq_nonneg (X := X) n ω (Iic x)
      have h3 : ((0 + 1 : ℕ) : ℝ) / k = 1 / k := by norm_num
      linarith
    · have hc : (0 : ℝ) < ((j / k : ℚ) : ℝ) := by push_cast; positivity
      have hc' : ((j / k : ℚ) : ℝ) = (j : ℝ) / k := by push_cast; rfl
      have a1 := (hn j (Finset.mem_range.2 (by omega))).1
      rw [Real.dist_eq, abs_lt, ← cdf_eq_real] at a1
      have a2 := le_cdf_quantile (μ := μ) hc (hc' ▸ hj1)
      have a3 : freq X n ω (Iic (quantile μ ((j / k : ℚ) : ℝ))) ≤ freq X n ω (Iic x) :=
        freq_mono n ω (Iic_subset_Iic.2 (quantile_le hc (hc' ▸ hj1)))
      have a4 : ((j + 1 : ℕ) : ℝ) / k = (j : ℝ) / k + 1 / k := by push_cast; ring
      rw [hc'] at a1 a2 a3
      linarith [a1.1]
  · -- upper bound
    have a4 : ((j + 1 : ℕ) : ℝ) / k = (j : ℝ) / k + 1 / k := by push_cast; ring
    rcases le_or_gt k (j + 1) with h0 | h0
    · have : 1 ≤ ((j + 1 : ℕ) : ℝ) / k := (one_le_div hk0).2 (by exact_mod_cast h0)
      linarith [freq_le_one (X := X) n ω (Iic x)]
    · have hc : (0 : ℝ) < (((j + 1 : ℕ) / k : ℚ) : ℝ) := by push_cast; positivity
      have hc' : (((j + 1 : ℕ) / k : ℚ) : ℝ) = ((j + 1 : ℕ) : ℝ) / k := by push_cast; rfl
      have a1 := (hn (j + 1) (Finset.mem_range.2 (by omega))).2
      rw [Real.dist_eq, abs_lt] at a1
      have a2 := measure_Iio_quantile_le (μ := μ) hc
      have hne : ∃ y, ((j + 1 : ℕ) : ℝ) / k ≤ cdf μ y := by
        have : ((j + 1 : ℕ) : ℝ) / k < 1 := (div_lt_one hk0).2 (by exact_mod_cast h0)
        exact (((tendsto_cdf_atTop μ).eventually_const_lt this).mono fun _ h => h.le).exists
      have a3 : freq X n ω (Iic x) ≤ freq X n ω (Iio (quantile μ (((j + 1 : ℕ) / k : ℚ) : ℝ))) := by
        refine freq_mono n ω (Iic_subset_Iio.2 (lt_of_not_ge fun h => ?_))
        obtain ⟨y, hy⟩ := hne
        exact absurd ((le_cdf_quantile hc (hc' ▸ hy)).trans (monotone_cdf μ h)) (not_le.2 (hc' ▸ hj2))
      rw [hc'] at a1 a2 a3
      linarith [a1.2]

/-- The Glivenko–Cantelli theorem with the supremum: `sup_x |F_n x - F x| → 0` almost surely. -/
theorem ae_tendsto_iSup (hX : AEMeasurable (X 0) P)
    (hi : Pairwise (Function.onFun (fun f g => IndepFun f g P) X))
    (hd : ∀ n, IdentDistrib (X n) (X 0) P P) :
    ∀ᵐ ω ∂P, Tendsto (fun n => ⨆ x, |empiricalCDF X n ω x - cdf (P.map (X 0)) x|) atTop (𝓝 0) := by
  filter_upwards [glivenko_cantelli hX hi hd] with ω h
  rw [Metric.tendstoUniformly_iff] at h
  rw [Metric.tendsto_nhds]
  intro ε hε
  filter_upwards [h _ (half_pos hε)] with n hn
  have h1 : ⨆ x, |empiricalCDF X n ω x - cdf (P.map (X 0)) x| ≤ ε / 2 :=
    ciSup_le fun x => by rw [← Real.dist_eq, dist_comm]; exact (hn x).le
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (Real.iSup_nonneg fun _ => abs_nonneg _)]
  linarith

end Thousand.Glivenko
