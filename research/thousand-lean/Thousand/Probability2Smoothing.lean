import Mathlib.Probability.CDF
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.TaylorExpansion
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds

/-!
# Esseen's smoothing inequality

The distance of two distribution functions is estimated by the characteristic functions on `[-1, 1]`. The proof
convolves with the kernel `q(y) = 2 (1 - cos y) / y²`, which is the Fourier transform of the function `1 - |t|` on
`[-1, 1]`.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Filter Topology Set Real
open scoped ComplexConjugate

namespace Thousand.Smoothing

/-! ### The kernel -/

/-- The kernel. -/
noncomputable def q (y : ℝ) : ℝ := ∫ t in (-1 : ℝ)..1, (1 - |t|) * cos (t * y)

theorem q_eq {y : ℝ} (hy : y ≠ 0) : q y = 2 * (1 - cos y) / y ^ 2 := by
  have hc : Continuous fun t : ℝ => (1 - |t|) * cos (t * y) := by fun_prop
  have hs (t : ℝ) : HasDerivAt (fun t : ℝ => sin (t * y)) (cos (t * y) * y) t := by
    simpa using ((hasDerivAt_id t).mul_const y).sin
  have hco (t : ℝ) : HasDerivAt (fun t : ℝ => cos (t * y)) (-sin (t * y) * y) t := by
    simpa using ((hasDerivAt_id t).mul_const y).cos
  have h1 : ∫ t in (0 : ℝ)..1, (1 - |t|) * cos (t * y) = (1 - cos y) / y ^ 2 := by
    rw [intervalIntegral.integral_congr (g := fun t => (1 - t) * cos (t * y)) fun t ht => by
      rw [uIcc_of_le zero_le_one] at ht; simp only [abs_of_nonneg ht.1]]
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun t => (1 - t) * sin (t * y) / y - cos (t * y) / y ^ 2) (fun t _ => ?_)
      (Continuous.intervalIntegrable (by fun_prop) _ _)]
    · simp; ring
    · refine ((((hasDerivAt_id t).const_sub 1).mul (hs t)).div_const y |>.sub ((hco t).div_const (y ^ 2))).congr_deriv ?_
      simp only [id]; field_simp; ring
  have h2 : ∫ t in (-1 : ℝ)..0, (1 - |t|) * cos (t * y) = (1 - cos y) / y ^ 2 := by
    rw [intervalIntegral.integral_congr (g := fun t => (1 + t) * cos (t * y)) fun t ht => by
      rw [uIcc_of_le (by norm_num)] at ht; simp only [abs_of_nonpos ht.2, sub_neg_eq_add]]
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun t => (1 + t) * sin (t * y) / y + cos (t * y) / y ^ 2) (fun t _ => ?_)
      (Continuous.intervalIntegrable (by fun_prop) _ _)]
    · simp; ring
    · refine ((((hasDerivAt_id t).const_add 1).mul (hs t)).div_const y |>.add ((hco t).div_const (y ^ 2))).congr_deriv ?_
      simp only [id]; field_simp; ring
  rw [q, ← intervalIntegral.integral_add_adjacent_intervals (b := 0) (hc.intervalIntegrable _ _)
    (hc.intervalIntegrable _ _), h1, h2]
  ring

theorem q_zero : 0 ≤ q 0 := by
  refine intervalIntegral.integral_nonneg (by norm_num) fun t ht => ?_
  rw [mul_zero, cos_zero, mul_one, sub_nonneg, abs_le]; exact ht

theorem q_nonneg (y : ℝ) : 0 ≤ q y := by
  rcases eq_or_ne y 0 with rfl | hy
  · exact q_zero
  · rw [q_eq hy]; have := cos_le_one y; exact div_nonneg (by linarith) (sq_nonneg _)

theorem q_le (y : ℝ) (hy : y ≠ 0) : q y ≤ 4 / y ^ 2 := by
  rw [q_eq hy]; have := neg_one_le_cos y; gcongr; linarith

theorem q_le_two (y : ℝ) : q y ≤ 2 := by
  have h := intervalIntegral.norm_integral_le_of_norm_le_const (a := (-1 : ℝ)) (b := 1) (C := 1)
    (f := fun t => (1 - |t|) * cos (t * y)) fun t ht => by
      rw [uIoc_of_le (by norm_num)] at ht
      have h1 : |t| ≤ 1 := abs_le.2 ⟨ht.1.le, ht.2⟩
      rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonneg (by linarith)]
      have h2 := abs_cos_le_one (t * y)
      have h3 := abs_nonneg t
      calc _ ≤ (1 : ℝ) * 1 := mul_le_mul (by linarith) h2 (abs_nonneg _) zero_le_one
        _ = 1 := one_mul 1
  have h1 := le_abs_self (q y)
  rw [Real.norm_eq_abs] at h
  norm_num at h
  exact h1.trans h

theorem q_neg (y : ℝ) : q (-y) = q y := by simp [q]

theorem continuous_q : Continuous q := by
  unfold q
  exact intervalIntegral.continuous_parametric_intervalIntegral_of_continuous' (by fun_prop) _ _

theorem integrable_q : Integrable q := by
  refine (integrable_inv_one_add_sq.const_mul 8).mono' continuous_q.aestronglyMeasurable (.of_forall fun y => ?_)
  rw [Real.norm_of_nonneg (q_nonneg y), ← div_eq_mul_inv]
  by_cases h : |y| ≤ 1
  · have h1 : y ^ 2 ≤ 1 := by rw [← sq_abs]; exact pow_le_one₀ (abs_nonneg _) h
    refine (q_le_two y).trans ((le_div_iff₀ (by positivity)).2 (by linarith))
  · have h1 : 1 ≤ y ^ 2 := by rw [← sq_abs]; exact one_le_pow₀ (not_le.1 h).le
    refine (q_le y fun h0 => h (by simp [h0])).trans ((div_le_div_iff₀ (by positivity) (by positivity)).2 (by linarith))

theorem integral_q_ge : 8 / π ≤ ∫ y, q y := by
  have hpi := pi_pos
  have h1 : ∫ y in Icc (-π) π, 4 / π ^ 2 ≤ ∫ y in Icc (-π) π, q y := by
    refine setIntegral_mono_on (by simp) integrable_q.integrableOn measurableSet_Icc fun y hy => ?_
    by_cases h0 : y = 0
    · subst h0
      have : q 0 = 1 := by
        have hc : Continuous fun t : ℝ => (1 - |t|) * cos (t * 0) := by fun_prop
        rw [q, ← intervalIntegral.integral_add_adjacent_intervals (b := 0) (hc.intervalIntegrable _ _)
          (hc.intervalIntegrable _ _),
          intervalIntegral.integral_congr (g := fun t => 1 + t) (a := -1) (b := 0) fun t ht => by
            rw [uIcc_of_le (by norm_num)] at ht; simp [abs_of_nonpos ht.2],
          intervalIntegral.integral_congr (g := fun t => 1 - t) (a := 0) (b := 1) fun t ht => by
            rw [uIcc_of_le (by norm_num)] at ht; simp [abs_of_nonneg ht.1]]
        rw [intervalIntegral.integral_add (by simp) (by simp), intervalIntegral.integral_sub (by simp) (by simp)]
        simp; norm_num
      rw [this, div_le_one (by positivity)]
      nlinarith [pi_gt_three]
    · rw [q_eq h0]
      have := cos_le_one_sub_mul_cos_sq (x := y) (abs_le.2 hy)
      rw [div_le_div_iff₀ (by positivity) (by positivity)]
      have h3 : 2 / π ^ 2 * y ^ 2 ≤ 1 - cos y := by linarith
      rw [div_mul_eq_mul_div, div_le_iff₀ (by positivity)] at h3
      linarith
  have h2 : ∫ y in Icc (-π) π, q y ≤ ∫ y, q y :=
    setIntegral_le_integral integrable_q (.of_forall q_nonneg)
  refine le_trans (le_of_eq ?_) (h1.trans h2)
  rw [setIntegral_const, measureReal_def, Real.volume_Icc, ENNReal.toReal_ofReal (by linarith), smul_eq_mul]
  field_simp; ring

theorem tail_q {δ : ℝ} (hδ : 0 < δ) : ∫ y in {y | δ ≤ |y|}, q y ≤ 8 / δ := by
  have h1 : ∫ y in Ioi δ, q y ≤ 4 / δ := by
    have h2 : ∫ y in Ioi δ, q y ≤ ∫ y in Ioi δ, 4 * y ^ (-2 : ℝ) := by
      refine setIntegral_mono_on integrable_q.integrableOn
        ((integrableOn_Ioi_rpow_of_lt (by norm_num) hδ).const_mul 4) measurableSet_Ioi fun y hy => ?_
      have hy0 : 0 < y := hδ.trans hy
      rw [rpow_neg hy0.le, rpow_two, ← div_eq_mul_inv]
      exact q_le y hy0.ne'
    refine h2.trans (le_of_eq ?_)
    rw [integral_const_mul, integral_Ioi_rpow_of_lt (by norm_num) hδ]
    norm_num
    rw [rpow_neg_one, div_eq_mul_inv]
  have h3 : ∫ y in Iio (-δ), q y = ∫ y in Ioi δ, q y := by
    have h4 := integral_indicator (μ := volume) (f := q) (s := Iio (-δ)) measurableSet_Iio
    have h5 := integral_indicator (μ := volume) (f := q) (s := Ioi δ) measurableSet_Ioi
    rw [← h4, ← h5, ← integral_neg_eq_self]
    congr 1; ext y
    by_cases hy : δ < y
    · rw [indicator_of_mem (show -y ∈ Iio (-δ) by simpa using hy), indicator_of_mem (show y ∈ Ioi δ from hy), q_neg]
    · rw [indicator_of_notMem (show -y ∉ Iio (-δ) by simpa using hy), indicator_of_notMem (show y ∉ Ioi δ from hy)]
  have h6 : {y : ℝ | δ ≤ |y|} = Iic (-δ) ∪ Ici δ := by
    ext y; simp only [mem_ofPred_eq, mem_union, mem_Iic, mem_Ici, le_abs, le_neg]; tauto
  rw [h6]
  have hdisj : Disjoint (Iic (-δ)) (Ici δ) :=
    disjoint_left.2 fun y (h1 : y ≤ -δ) (h2 : δ ≤ y) => by linarith
  have h7 : ∫ y in Iic (-δ) ∪ Ici δ, q y = (∫ y in Iic (-δ), q y) + ∫ y in Ici δ, q y :=
    setIntegral_union hdisj measurableSet_Ici integrable_q.integrableOn integrable_q.integrableOn
  rw [h7, integral_Iic_eq_integral_Iio, integral_Ici_eq_integral_Ioi, h3]
  calc _ ≤ 4 / δ + 4 / δ := add_le_add h1 h1
    _ = _ := by ring

/-! ### Convolution with the kernel -/

/-- Integration of a function that is at least `c + ℓ y` near `0`. -/
theorem core {D : ℝ → ℝ} (hDm : Measurable D) {η : ℝ} (hη : ∀ x, |D x| ≤ η) {c ℓ h : ℝ} (hc : 0 ≤ c) (hh : 0 < h)
    (hD : ∀ y, |y| < h → c + ℓ * y ≤ D y) :
    c * (∫ y, q y) - 8 / h * (c + η) ≤ ∫ y, D y * q y := by
  set A : Set ℝ := {y | h ≤ |y|} with hA
  have hAm : MeasurableSet A := measurableSet_le measurable_const measurable_norm
  have hη0 : 0 ≤ η := (abs_nonneg _).trans (hη 0)
  have hi : Integrable fun y => D y * q y :=
    integrable_q.bdd_mul hDm.aestronglyMeasurable (.of_forall fun y => hη y)
  have hodd : Integrable fun y => Aᶜ.indicator (fun y => ℓ * y) y * q y := by
    refine integrable_q.bdd_mul (c := |ℓ| * h) ((by fun_prop : Measurable fun y : ℝ => ℓ * y).indicator
      hAm.compl).aestronglyMeasurable (.of_forall fun y => ?_)
    by_cases hy : y ∈ Aᶜ
    · rw [indicator_of_mem hy, norm_mul, Real.norm_eq_abs, Real.norm_eq_abs]
      have : |y| < h := not_le.1 hy
      gcongr
    · rw [indicator_of_notMem hy, norm_zero]; positivity
  have h0 : ∫ y, Aᶜ.indicator (fun y => ℓ * y) y * q y = 0 := by
    have h1 := integral_neg_eq_self (fun y => Aᶜ.indicator (fun y => ℓ * y) y * q y) volume
    have h2 (y : ℝ) : Aᶜ.indicator (fun y => ℓ * y) (-y) * q (-y) = -(Aᶜ.indicator (fun y => ℓ * y) y * q y) := by
      rw [q_neg]
      by_cases hy : y ∈ Aᶜ
      · have hy' : -y ∈ Aᶜ := by simpa [hA] using hy
        rw [indicator_of_mem hy, indicator_of_mem hy']; ring
      · have hy' : -y ∉ Aᶜ := by simpa [hA] using hy
        rw [indicator_of_notMem hy, indicator_of_notMem hy']; ring
    simp_rw [h2] at h1
    rw [integral_neg] at h1
    linarith
  have hiA : Integrable (A.indicator q) := integrable_q.indicator hAm
  have h3 : ∫ y, (c * q y - (c + η) * A.indicator q y + Aᶜ.indicator (fun y => ℓ * y) y * q y) ≤ ∫ y, D y * q y := by
    refine integral_mono (((integrable_q.const_mul c).sub (hiA.const_mul _)).add hodd) hi fun y => ?_
    have hq := q_nonneg y
    simp only
    by_cases hy : y ∈ A
    · rw [indicator_of_mem hy, indicator_of_notMem (by simpa using hy)]
      have := (abs_le.1 (hη y)).1
      have := mul_le_mul_of_nonneg_right this hq
      linarith
    · rw [indicator_of_notMem hy, indicator_of_mem hy]
      have := mul_le_mul_of_nonneg_right (hD y (not_le.1 hy)) hq
      linarith
  have h4 : ∫ y, (c * q y - (c + η) * A.indicator q y + Aᶜ.indicator (fun y => ℓ * y) y * q y) =
      c * (∫ y, q y) - (c + η) * ∫ y in A, q y := by
    have e1 := integral_add ((integrable_q.const_mul c).sub (hiA.const_mul (c + η))) hodd
    simp only [Pi.sub_apply] at e1
    rw [e1, h0, add_zero,
      integral_sub (integrable_q.const_mul c) (hiA.const_mul _), integral_const_mul, integral_const_mul,
      integral_indicator hAm]
  rw [h4] at h3
  have h5 := mul_le_mul_of_nonneg_left (tail_q hh) (by positivity : 0 ≤ c + η)
  linarith

section Measures
variable (μ : Measure ℝ) [IsProbabilityMeasure μ]

theorem integral_q_sub (s : ℝ) :
    ∫ u, q (s - u) ∂μ = ∫ t in (-1 : ℝ)..1, (1 - |t|) * (Complex.exp (-(t * s) * Complex.I) * charFun μ t).re := by
  have h1 : Integrable (Function.uncurry fun (u t : ℝ) => (1 - |t|) * cos (t * (s - u)))
      (μ.prod (volume.restrict (Ioc (-1) 1))) := by
    refine Integrable.mono' (integrable_const 2) (by fun_prop) ?_
    have h2 : ∀ᵐ p ∂(μ.prod (volume.restrict (Ioc (-1 : ℝ) 1))), p.2 ∈ Ioc (-1 : ℝ) 1 :=
      Measure.quasiMeasurePreserving_snd.ae (ae_restrict_mem measurableSet_Ioc)
    filter_upwards [h2] with p hp
    rw [Function.uncurry, norm_mul, Real.norm_eq_abs, Real.norm_eq_abs]
    have h3 : |p.2| ≤ 1 := abs_le.2 ⟨hp.1.le, hp.2⟩
    rw [abs_of_nonneg (by linarith : (0 : ℝ) ≤ 1 - |p.2|)]
    calc _ ≤ (1 : ℝ) * 1 := mul_le_mul (by linarith [abs_nonneg p.2]) (abs_cos_le_one _) (abs_nonneg _) zero_le_one
      _ ≤ 2 := by norm_num
  unfold q
  simp_rw [intervalIntegral.integral_of_le (show (-1 : ℝ) ≤ 1 by norm_num)]
  rw [integral_integral_swap h1]
  refine integral_congr_ae (.of_forall fun t => ?_)
  simp only
  rw [integral_const_mul]
  congr 1
  rw [charFun_apply_real, ← integral_const_mul, ← RCLike.re_eq_complex_re, ← integral_re]
  · refine integral_congr_ae (.of_forall fun u => ?_)
    simp only [RCLike.re_eq_complex_re]
    rw [← Complex.exp_add, show -(t * s : ℂ) * Complex.I + t * u * Complex.I = ((-(t * (s - u)) : ℝ) : ℂ) * Complex.I by
      push_cast; ring, Complex.exp_ofReal_mul_I_re, cos_neg]
  · refine Integrable.const_mul ?_ _
    refine Integrable.mono' (integrable_const 1) (by fun_prop) (.of_forall fun u => ?_)
    rw [show (t * u : ℂ) * Complex.I = ((t * u : ℝ) : ℂ) * Complex.I by push_cast; ring, Complex.norm_exp_ofReal_mul_I]

theorem measurable_cdf : Measurable (cdf μ) := (monotone_cdf μ).measurable

theorem abs_cdf_le (x : ℝ) : |cdf μ x| ≤ 1 := by
  rw [abs_of_nonneg (cdf_nonneg μ x)]; exact cdf_le_one μ x

/-- The increments of the smoothed distribution function. -/
theorem smoothed_sub {x' x : ℝ} (hx : x' ≤ x) :
    ∫ y, (cdf μ (x - y) - cdf μ (x' - y)) * q y = ∫ s in x'..x, ∫ u, q (s - u) ∂μ := by
  have h1 (y : ℝ) : cdf μ (x - y) - cdf μ (x' - y) = ∫ u, (Ioc x' x).indicator 1 (u + y) ∂μ := by
    have h2 : (fun u => (Ioc x' x).indicator (1 : ℝ → ℝ) (u + y)) = (Ioc (x' - y) (x - y)).indicator 1 := by
      ext u
      simp only [indicator, mem_Ioc, Pi.one_apply]
      congr 1
      exact propext ⟨fun h => ⟨by linarith [h.1], by linarith [h.2]⟩, fun h => ⟨by linarith [h.1], by linarith [h.2]⟩⟩
    rw [h2, integral_indicator_one measurableSet_Ioc, cdf_eq_real, cdf_eq_real,
      ← Iic_sdiff_Iic, measureReal_sdiff (Iic_subset_Iic.2 (by linarith)) measurableSet_Iic]
  have hm : Measurable fun p : ℝ × ℝ => (Ioc x' x).indicator (1 : ℝ → ℝ) (p.2 + p.1) * q p.1 := by
    have a1 : Measurable ((Ioc x' x).indicator (1 : ℝ → ℝ)) := measurable_one.indicator measurableSet_Ioc
    have a2 : Measurable fun p : ℝ × ℝ => p.2 + p.1 := by fun_prop
    exact (a1.comp a2).mul (continuous_q.measurable.comp measurable_fst)
  have hint : Integrable (Function.uncurry fun (y u : ℝ) => (Ioc x' x).indicator (1 : ℝ → ℝ) (u + y) * q y)
      (volume.prod μ) := by
    refine Integrable.mono' (g := fun p : ℝ × ℝ => q p.1) (integrable_q.comp_fst μ) hm.aestronglyMeasurable
      (.of_forall fun p => ?_)
    rw [Function.uncurry, norm_mul, Real.norm_of_nonneg (q_nonneg _)]
    refine mul_le_of_le_one_left (q_nonneg _) ?_
    by_cases h : p.2 + p.1 ∈ Ioc x' x <;> simp [h]
  have hint2 : Integrable (Function.uncurry fun (s u : ℝ) => q (s - u)) ((volume.restrict (Ioc x' x)).prod μ) := by
    refine Integrable.mono' (integrable_const 2) ?_ (.of_forall fun p => ?_)
    · exact (continuous_q.comp (by fun_prop : Continuous fun p : ℝ × ℝ => p.1 - p.2)).aestronglyMeasurable
    · rw [Function.uncurry, Real.norm_of_nonneg (q_nonneg _)]; exact q_le_two _
  simp_rw [h1, ← integral_mul_const]
  rw [integral_integral_swap hint, intervalIntegral.integral_of_le hx, integral_integral_swap hint2]
  refine integral_congr_ae (.of_forall fun u => ?_)
  simp only
  rw [← integral_indicator measurableSet_Ioc, ← integral_sub_right_eq_self _ u]
  refine integral_congr_ae (.of_forall fun s => ?_)
  simp only [add_sub_cancel]
  by_cases h : s ∈ Ioc x' x <;> simp [h]

end Measures

/-- The bound for the smoothed difference of the distribution functions. -/
theorem smoothed_bound (μ ν : Measure ℝ) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    (hJ : IntervalIntegrable (fun t => ‖charFun μ t - charFun ν t‖ / |t|) volume (-1) 1) (x : ℝ) :
    |∫ y, (cdf μ (x - y) - cdf ν (x - y)) * q y| ≤
      2 * ∫ t in (-1 : ℝ)..1, ‖charFun μ t - charFun ν t‖ / |t| := by
  set δ : ℝ → ℂ := fun t => charFun μ t - charFun ν t with hδ
  have hδc : Continuous δ := (continuous_charFun (μ := μ)).sub (continuous_charFun (μ := ν))
  have hδ2 (t : ℝ) : ‖δ t‖ ≤ 2 := (norm_sub_le _ _).trans
    ((add_le_add (norm_charFun_le_one t) (norm_charFun_le_one t)).trans_eq (by norm_num))
  have hm (ρ : Measure ℝ) [IsProbabilityMeasure ρ] (x : ℝ) : Integrable fun y => cdf ρ (x - y) * q y :=
    integrable_q.bdd_mul (c := 1) ((measurable_cdf ρ).comp (measurable_const.sub measurable_id)).aestronglyMeasurable
      (.of_forall fun y => abs_cdf_le ρ _)
  set A : ℝ → ℝ := fun x => ∫ y, (cdf μ (x - y) - cdf ν (x - y)) * q y with hA
  have hinc (x' : ℝ) (hx : x' ≤ x) : |A x - A x'| ≤ 2 * ∫ t in (-1 : ℝ)..1, ‖δ t‖ / |t| := by
    have h1 : A x - A x' = ∫ s in x'..x, ∫ t in (-1 : ℝ)..1, (1 - |t|) * (Complex.exp (-(t * s) * Complex.I) * δ t).re := by
      have h2 : A x - A x' = (∫ y, (cdf μ (x - y) - cdf μ (x' - y)) * q y) - ∫ y, (cdf ν (x - y) - cdf ν (x' - y)) * q y := by
        simp only [hA, sub_mul]
        rw [integral_sub (hm μ x) (hm ν x), integral_sub (hm μ x') (hm ν x'), integral_sub (hm μ x) (hm μ x'),
          integral_sub (hm ν x) (hm ν x')]
        ring
      have hcs (ρ : Measure ℝ) [IsProbabilityMeasure ρ] : Continuous fun s => ∫ u, q (s - u) ∂ρ :=
        continuous_of_dominated (fun s => (continuous_q.comp (by fun_prop)).aestronglyMeasurable)
          (fun s => .of_forall fun u => by rw [Real.norm_of_nonneg (q_nonneg _)]; exact q_le_two _)
          (integrable_const 2) (.of_forall fun u => continuous_q.comp (by fun_prop))
      rw [h2, smoothed_sub μ hx, smoothed_sub ν hx, ← intervalIntegral.integral_sub
        ((hcs μ).intervalIntegrable _ _) ((hcs ν).intervalIntegrable _ _)]
      refine intervalIntegral.integral_congr fun s _ => ?_
      have hc (ρ : Measure ℝ) [IsProbabilityMeasure ρ] :
          Continuous fun t : ℝ => (1 - |t|) * (Complex.exp (-(t * s) * Complex.I) * charFun ρ t).re := by
        have := continuous_charFun (μ := ρ); fun_prop
      rw [integral_q_sub, integral_q_sub, ← intervalIntegral.integral_sub
        ((hc μ).intervalIntegrable _ _) ((hc ν).intervalIntegrable _ _)]
      refine intervalIntegral.integral_congr fun t _ => ?_
      simp only [hδ, mul_sub, Complex.sub_re]
    have h3 : Integrable (Function.uncurry fun (s t : ℝ) => (1 - |t|) * (Complex.exp (-(t * s) * Complex.I) * δ t).re)
        ((volume.restrict (Ioc x' x)).prod (volume.restrict (Ioc (-1) 1))) := by
      refine Integrable.mono' (integrable_const 2) ?_ ?_
      · have : Continuous fun p : ℝ × ℝ => (1 - |p.2|) * (Complex.exp (-(p.2 * p.1) * Complex.I) * δ p.2).re := by
          fun_prop
        exact this.aestronglyMeasurable
      · have h2 : ∀ᵐ p ∂((volume.restrict (Ioc x' x)).prod (volume.restrict (Ioc (-1 : ℝ) 1))), p.2 ∈ Ioc (-1 : ℝ) 1 :=
          Measure.quasiMeasurePreserving_snd.ae (ae_restrict_mem measurableSet_Ioc)
        filter_upwards [h2] with p hp
        rw [Function.uncurry, norm_mul, Real.norm_eq_abs, Real.norm_eq_abs]
        have h3 : |p.2| ≤ 1 := abs_le.2 ⟨hp.1.le, hp.2⟩
        have h4 : ‖Complex.exp (-(p.2 * p.1) * Complex.I) * δ p.2‖ ≤ 2 := by
          rw [norm_mul, show (-(p.2 * p.1) * Complex.I : ℂ) = ((-(p.2 * p.1) : ℝ) : ℂ) * Complex.I by push_cast; ring,
            Complex.norm_exp_ofReal_mul_I, one_mul]
          exact hδ2 _
        rw [abs_of_nonneg (by linarith : (0 : ℝ) ≤ 1 - |p.2|)]
        calc _ ≤ (1 : ℝ) * 2 := mul_le_mul (by linarith [abs_nonneg p.2]) ((Complex.abs_re_le_norm _).trans h4)
              (abs_nonneg _) zero_le_one
          _ = 2 := one_mul 2
    have h4 : A x - A x' = ∫ t in (-1 : ℝ)..1, ∫ s in x'..x, (1 - |t|) * (Complex.exp (-(t * s) * Complex.I) * δ t).re := by
      rw [h1]
      simp_rw [intervalIntegral.integral_of_le hx, intervalIntegral.integral_of_le (show (-1 : ℝ) ≤ 1 by norm_num)]
      exact integral_integral_swap h3
    rw [h4, ← intervalIntegral.integral_const_mul, ← Real.norm_eq_abs]
    refine intervalIntegral.norm_integral_le_of_norm_le (by norm_num) ?_ (hJ.const_mul 2)
    have hne : ∀ᵐ t : ℝ, t ≠ 0 := by simp [ae_iff]
    filter_upwards [hne] with t ht0 ht
    have h5 : ∫ s in x'..x, (1 - |t|) * (Complex.exp (-(t * s) * Complex.I) * δ t).re =
        (1 - |t|) * ((∫ s in x'..x, Complex.exp (-(t * Complex.I) * s)) * δ t).re := by
      rw [intervalIntegral.integral_const_mul, ← intervalIntegral.integral_mul_const]
      congr 1
      have hc : Continuous fun s : ℝ => Complex.exp (-(t * Complex.I) * s) * δ t := by fun_prop
      have := Complex.reCLM.intervalIntegral_comp_comm (hc.intervalIntegrable (μ := volume) x' x)
      simp only [Complex.reCLM_apply] at this
      rw [← this]
      refine intervalIntegral.integral_congr fun s _ => ?_
      congr 3; ring
    have ht1 : |t| ≤ 1 := abs_le.2 ⟨ht.1.le, ht.2⟩
    have htI : (-(t * Complex.I) : ℂ) ≠ 0 := by simp [ht0]
    have h6 : ‖∫ s in x'..x, Complex.exp (-(t * Complex.I) * s)‖ ≤ 2 / |t| := by
      rw [integral_exp_mul_complex htI, norm_div, norm_neg, norm_mul, Complex.norm_I, mul_one, Complex.norm_real,
        Real.norm_eq_abs]
      have hn (s : ℝ) : ‖Complex.exp (-(t * Complex.I) * s)‖ = 1 := by
        rw [show (-(t * Complex.I) * s : ℂ) = ((-(t * s) : ℝ) : ℂ) * Complex.I by push_cast; ring,
          Complex.norm_exp_ofReal_mul_I]
      gcongr
      refine (norm_sub_le _ _).trans ?_
      rw [hn, hn]; norm_num
    rw [h5, norm_mul, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonneg (by linarith : (0 : ℝ) ≤ 1 - |t|)]
    calc _ ≤ 1 * (2 / |t| * ‖δ t‖) := by
          refine mul_le_mul (by linarith [abs_nonneg t]) ?_ (abs_nonneg _) zero_le_one
          refine (Complex.abs_re_le_norm _).trans ?_
          rw [norm_mul]; gcongr
      _ = 2 * (‖δ t‖ / |t|) := by ring
  have hlim : Tendsto A atBot (𝓝 0) := by
    have h1 : Tendsto A atBot (𝓝 (∫ _ : ℝ, (0 : ℝ))) := by
      refine tendsto_integral_filter_of_dominated_convergence (fun y => 2 * q y)
        (.of_forall fun x => ?_) (.of_forall fun x => .of_forall fun y => ?_) (integrable_q.const_mul 2)
        (.of_forall fun y => ?_)
      · simp only [sub_mul]; exact ((hm μ x).sub (hm ν x)).aestronglyMeasurable
      · rw [norm_mul, Real.norm_of_nonneg (q_nonneg y)]
        refine mul_le_mul_of_nonneg_right ?_ (q_nonneg y)
        have h1 := abs_cdf_le μ (x - y)
        have h2 := abs_cdf_le ν (x - y)
        rw [Real.norm_eq_abs]
        exact (abs_sub _ _).trans (by linarith)
      · have h1 : Tendsto (fun x : ℝ => x - y) atBot atBot := tendsto_atBot_add_const_right _ (-y) tendsto_id
        simpa using (((tendsto_cdf_atBot μ).comp h1).sub ((tendsto_cdf_atBot ν).comp h1)).mul_const (q y)
    simpa using h1
  have hlim2 : Tendsto (fun x' => |A x - A x'|) atBot (𝓝 |A x - 0|) := (tendsto_const_nhds.sub hlim).abs
  rw [sub_zero] at hlim2
  exact le_of_tendsto hlim2 (by filter_upwards [eventually_le_atBot x] with x' hx' using hinc x' hx')

/-- **Esseen's smoothing inequality** for the interval `[-1, 1]`. -/
theorem smoothing (μ ν : Measure ℝ) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] {L : ℝ} (hL0 : 0 < L)
    (hL : ∀ a b, a ≤ b → cdf ν b - cdf ν a ≤ L * (b - a))
    (hJ : IntervalIntegrable (fun t => ‖charFun μ t - charFun ν t‖ / |t|) volume (-1) 1) (x : ℝ) :
    |cdf μ x - cdf ν x| ≤ π * ((∫ t in (-1 : ℝ)..1, ‖charFun μ t - charFun ν t‖ / |t|) / 2 + 6 * L) := by
  set J := ∫ t in (-1 : ℝ)..1, ‖charFun μ t - charFun ν t‖ / |t| with hJdef
  have hJ0 : 0 ≤ J := intervalIntegral.integral_nonneg (by norm_num) fun t _ => by positivity
  set D : ℝ → ℝ := fun x => cdf μ x - cdf ν x with hD
  have hDm : Measurable D := (measurable_cdf μ).sub (measurable_cdf ν)
  have hbdd : BddAbove (range fun x => |D x|) := ⟨2, by
    rintro _ ⟨x, rfl⟩
    have h1 := abs_cdf_le μ x
    have h2 := abs_cdf_le ν x
    exact (abs_sub _ _).trans (by linarith)⟩
  set η := ⨆ x, |D x| with hη
  have hDη (x : ℝ) : |D x| ≤ η := le_ciSup hbdd x
  have hη0 : 0 ≤ η := (abs_nonneg _).trans (hDη 0)
  set κ := ∫ y, q y with hκ
  have hκ1 : 8 / π ≤ κ := integral_q_ge
  have hpi := pi_pos
  have hκ0 : 0 < κ := lt_of_lt_of_le (by positivity) hκ1
  set M := π * (J / 2 + 6 * L) with hM
  have hM0 : 0 < M := by positivity
  have key (x₀ : ℝ) : |D x₀| ^ 2 ≤ M * η := by
    rcases (abs_nonneg (D x₀)).eq_or_lt with h0 | hd
    · rw [← h0, zero_pow two_ne_zero]; exact mul_nonneg hM0.le hη0
    set d := |D x₀| with hd'
    have hh : 0 < d / (2 * L) := by positivity
    have hhL : L * (d / (2 * L)) = d / 2 := by field_simp
    have main : ∃ x₁, d / 2 * κ - 8 / (d / (2 * L)) * (d / 2 + η) ≤ |∫ y, D (x₁ - y) * q y| := by
      rcases le_total 0 (D x₀) with hs | hs
      · refine ⟨x₀ + d / (2 * L), le_trans ?_ (le_abs_self _)⟩
        refine core (D := fun y => D (x₀ + d / (2 * L) - y)) (ℓ := L) (hDm.comp (measurable_const.sub measurable_id))
          (fun y => hDη _) (by positivity) hh fun y hy => ?_
        have hy' := abs_lt.1 hy
        have h1 := monotone_cdf μ (show x₀ ≤ x₀ + d / (2 * L) - y by linarith)
        have h2 := hL x₀ (x₀ + d / (2 * L) - y) (by linarith)
        have h3 : d = cdf μ x₀ - cdf ν x₀ := abs_of_nonneg hs
        simp only [hD]
        have h4 : L * (x₀ + d / (2 * L) - y - x₀) = d / 2 - L * y := by rw [← hhL]; ring
        linarith
      · refine ⟨x₀ - d / (2 * L), le_trans ?_ (neg_le_abs _)⟩
        rw [← integral_neg]
        have := core (D := fun y => -D (x₀ - d / (2 * L) - y)) (ℓ := -L)
          (hDm.comp (measurable_const.sub measurable_id)).neg (fun y => by rw [abs_neg]; exact hDη _)
          (by positivity : 0 ≤ d / 2) hh fun y hy => ?_
        · simpa only [neg_mul] using this
        have hy' := abs_lt.1 hy
        have h1 := monotone_cdf μ (show x₀ - d / (2 * L) - y ≤ x₀ by linarith)
        have h2 := hL (x₀ - d / (2 * L) - y) x₀ (by linarith)
        have h3 : d = -(cdf μ x₀ - cdf ν x₀) := abs_of_nonpos hs
        simp only [hD]
        have h4 : L * (x₀ - (x₀ - d / (2 * L) - y)) = d / 2 + L * y := by rw [← hhL]; ring
        linarith
    obtain ⟨x₁, h1⟩ := main
    have h2 := h1.trans (smoothed_bound μ ν hJ x₁)
    rw [← hJdef] at h2
    have h3 : 8 / (d / (2 * L)) * (d / 2 + η) * d = 8 * L * d + 16 * L * η := by field_simp; ring
    have h4 := mul_le_mul_of_nonneg_right h2 hd.le
    have hdη : d ≤ η := hDη x₀
    have h5 : d ^ 2 * κ ≤ (4 * J + 48 * L) * η := by
      have a1 : (d / 2 * κ - 8 / (d / (2 * L)) * (d / 2 + η)) * d = d ^ 2 * κ / 2 - (8 * L * d + 16 * L * η) := by
        rw [sub_mul, h3]; ring
      rw [a1] at h4
      have a2 := mul_le_mul_of_nonneg_left hdη hJ0
      have a3 := mul_le_mul_of_nonneg_left hdη hL0.le
      linarith
    have h6 : d ^ 2 * (8 / π) ≤ (4 * J + 48 * L) * η := (mul_le_mul_of_nonneg_left hκ1 (sq_nonneg d)).trans h5
    rw [mul_div_assoc', div_le_iff₀ hpi] at h6
    rw [hM]; linarith
  have h1 : η ≤ √(M * η) := ciSup_le fun x => le_sqrt_of_sq_le (key x)
  have h2 : η ≤ M := by
    rcases hη0.eq_or_lt with h | h
    · rw [← h]; exact hM0.le
    · have h3 := (Real.le_sqrt hη0 (by positivity)).1 h1
      rw [sq] at h3
      exact le_of_mul_le_mul_right h3 h
  exact (hDη x).trans h2

end Thousand.Smoothing
