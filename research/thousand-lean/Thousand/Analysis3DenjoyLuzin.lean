import Mathlib.Analysis.Fourier.RiemannLebesgueLemma
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.MeasureTheory.Integral.IntegrableOn
import Mathlib.MeasureTheory.Function.JacobianOneDim

/-! # The Denjoy–Luzin theorem -/

open Filter Topology Set MeasureTheory

namespace Thousand.DenjoyLuzin

/-- Riemann–Lebesgue for the indicator function of a set of finite measure. -/
lemma riemann_lebesgue {F : Set ℝ} (hF : MeasurableSet F) :
    Tendsto (fun n : ℕ => ∫ x in F, Complex.exp (((2 * n * x : ℝ) : ℂ) * Complex.I)) atTop (𝓝 0) := by
  have h1 := Real.tendsto_integral_exp_smul_cocompact (F.indicator fun _ => (1 : ℂ))
  have h2 : Tendsto (fun n : ℕ => -((n : ℝ) / Real.pi)) atTop (cocompact ℝ) := by
    have : Tendsto (fun n : ℕ => -((n : ℝ) / Real.pi)) atTop atBot :=
      tendsto_neg_atTop_atBot.comp (tendsto_natCast_atTop_atTop.atTop_div_const Real.pi_pos)
    exact this.mono_right atBot_le_cocompact
  refine (h1.comp h2).congr fun n => ?_
  rw [Function.comp, ← integral_indicator hF]
  refine integral_congr_ae (Eventually.of_forall fun x => ?_)
  by_cases hx : x ∈ F
  · simp only [indicator_of_mem hx]
    rw [Circle.smul_def, Real.fourierChar_apply, smul_eq_mul, mul_one]
    congr 2
    have := Real.pi_ne_zero
    congr 1
    field_simp
  · simp [hx]

/-- The quadratic lower bound. -/
lemma pointwise (a b x : ℝ) (n : ℕ) :
    (a * Real.cos (n * x) + b * Real.sin (n * x)) ^ 2 = (a ^ 2 + b ^ 2) / 2 +
      ((a ^ 2 - b ^ 2) / 2 * Real.cos (2 * n * x) + a * b * Real.sin (2 * n * x)) := by
  rw [show 2 * (n : ℝ) * x = 2 * (n * x) by ring, Real.cos_two_mul, Real.sin_two_mul]
  nlinarith [Real.sin_sq_add_cos_sq ((n : ℝ) * x)]

lemma abs_le_sqrt (a b t : ℝ) : |a * Real.cos t + b * Real.sin t| ≤ √(a ^ 2 + b ^ 2) := by
  refine Real.abs_le_sqrt ?_
  nlinarith [Real.sin_sq_add_cos_sq t, sq_nonneg (a * Real.sin t - b * Real.cos t)]

lemma cos_sin_le {F : Set ℝ} (hfin : volume F ≠ ⊤) {n : ℕ} :
    |∫ x in F, Real.cos (2 * n * x)| ≤ ‖∫ x in F, Complex.exp (((2 * n * x : ℝ) : ℂ) * Complex.I)‖ ∧
    |∫ x in F, Real.sin (2 * n * x)| ≤ ‖∫ x in F, Complex.exp (((2 * n * x : ℝ) : ℂ) * Complex.I)‖ := by
  haveI : IsFiniteMeasure (volume.restrict F) := ⟨by rw [Measure.restrict_apply_univ]; exact hfin.lt_top⟩
  have hi : Integrable (fun x : ℝ => Complex.exp (((2 * n * x : ℝ) : ℂ) * Complex.I)) (volume.restrict F) :=
    Integrable.of_bound (by fun_prop : Continuous _).aestronglyMeasurable 1
      (Eventually.of_forall fun x => (Complex.norm_exp_ofReal_mul_I _).le)
  have h1 := Complex.reCLM.integral_comp_comm hi
  have h2 := Complex.imCLM.integral_comp_comm hi
  simp only [Complex.reCLM_apply, Complex.imCLM_apply, Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im] at h1 h2
  rw [h1, h2]
  exact ⟨Complex.abs_re_le_norm _, Complex.abs_im_le_norm _⟩

set_option maxHeartbeats 1000000 in
/-- On a set of finite positive measure the integral of `|a cos nx + b sin nx|` is, for large `n`, at least a fixed
multiple of the amplitude. -/
lemma integral_lower {F : Set ℝ} (hF : MeasurableSet F) (hfin : volume F ≠ ⊤) (hpos : 0 < volume.real F) :
    ∀ᶠ n : ℕ in atTop, ∀ a b : ℝ, √(a ^ 2 + b ^ 2) * (volume.real F / 4) ≤
      ∫ x in F, |a * Real.cos (n * x) + b * Real.sin (n * x)| := by
  haveI : IsFiniteMeasure (volume.restrict F) := ⟨by rw [Measure.restrict_apply_univ]; exact hfin.lt_top⟩
  have h1 := (riemann_lebesgue hF).norm
  rw [norm_zero] at h1
  filter_upwards [h1.eventually (gt_mem_nhds (show 0 < volume.real F / 4 by positivity))] with n hn a b
  have hint : ∀ g : ℝ → ℝ, Continuous g → (∃ C, ∀ x, |g x| ≤ C) → Integrable g (volume.restrict F) := by
    rintro g hg ⟨C, hC⟩
    exact Integrable.of_bound hg.aestronglyMeasurable C (Eventually.of_forall hC)
  have hcos := hint (fun x => Real.cos (2 * n * x)) (by fun_prop) ⟨1, fun x => Real.abs_cos_le_one _⟩
  have hsin := hint (fun x => Real.sin (2 * n * x)) (by fun_prop) ⟨1, fun x => Real.abs_sin_le_one _⟩
  have hc := (cos_sin_le (n := n) hfin).1.trans hn.le
  have hs := (cos_sin_le (n := n) hfin).2.trans hn.le
  set c := ∫ x in F, Real.cos (2 * n * x)
  set s := ∫ x in F, Real.sin (2 * n * x)
  set ρ := √(a ^ 2 + b ^ 2) with hρ
  have hρ0 : 0 ≤ ρ := Real.sqrt_nonneg _
  have hρ2 : ρ ^ 2 = a ^ 2 + b ^ 2 := Real.sq_sqrt (by positivity)
  rcases hρ0.eq_or_lt with h0 | h0
  · rw [← h0, zero_mul]; exact integral_nonneg fun x => abs_nonneg _
  have hsq : ∫ x in F, (a * Real.cos (n * x) + b * Real.sin (n * x)) ^ 2 =
      ρ ^ 2 / 2 * volume.real F + ((a ^ 2 - b ^ 2) / 2 * c + a * b * s) := by
    simp only [pointwise, hρ2]
    have hi2 : Integrable (fun x => (a ^ 2 - b ^ 2) / 2 * Real.cos (2 * n * x) + a * b * Real.sin (2 * n * x))
        (volume.restrict F) := (hcos.const_mul _).add (hsin.const_mul _)
    rw [integral_add (integrable_const _) hi2,
      integral_add (hcos.const_mul _) (hsin.const_mul _), integral_const_mul, integral_const_mul, setIntegral_const,
      smul_eq_mul, mul_comm (volume.real F)]
  have hle : ∫ x in F, (a * Real.cos (n * x) + b * Real.sin (n * x)) ^ 2 ≤
      ρ * ∫ x in F, |a * Real.cos (n * x) + b * Real.sin (n * x)| := by
    have hb : ∀ x : ℝ, |a * Real.cos (n * x) + b * Real.sin (n * x)| ≤ ρ := fun x => abs_le_sqrt a b _
    have h2 : ∀ x : ℝ, (a * Real.cos (n * x) + b * Real.sin (n * x)) ^ 2 ≤
        ρ * |a * Real.cos (n * x) + b * Real.sin (n * x)| := fun x => by
      rw [← sq_abs, sq]; exact mul_le_mul_of_nonneg_right (hb x) (abs_nonneg _)
    rw [← integral_const_mul]
    refine integral_mono (hint _ (by fun_prop) ⟨ρ * ρ, fun x => ?_⟩) (hint _ (by fun_prop) ⟨ρ * ρ, fun x => ?_⟩) h2
    · rw [abs_of_nonneg (sq_nonneg _)]
      exact (h2 x).trans (mul_le_mul_of_nonneg_left (hb x) hρ0)
    · rw [abs_of_nonneg (by positivity)]
      exact mul_le_mul_of_nonneg_left (hb x) hρ0
  have herr : -(ρ ^ 2 * (volume.real F / 4)) ≤ (a ^ 2 - b ^ 2) / 2 * c + a * b * s := by
    have e1 : |(a ^ 2 - b ^ 2) / 2 * c| ≤ ρ ^ 2 / 2 * (volume.real F / 4) := by
      rw [abs_mul]
      refine mul_le_mul ?_ hc (abs_nonneg _) (by positivity)
      rw [hρ2, abs_le]; constructor <;> nlinarith [sq_nonneg a, sq_nonneg b]
    have e2 : |a * b * s| ≤ ρ ^ 2 / 2 * (volume.real F / 4) := by
      rw [abs_mul]
      refine mul_le_mul ?_ hs (abs_nonneg _) (by positivity)
      rw [hρ2, abs_le]; constructor <;> nlinarith [sq_nonneg (a - b), sq_nonneg (a + b)]
    linarith [neg_abs_le ((a ^ 2 - b ^ 2) / 2 * c), neg_abs_le (a * b * s)]
  rw [hsq] at hle
  have h3 : ρ * (ρ * (volume.real F / 4)) ≤ ρ * ∫ x in F, |a * Real.cos (n * x) + b * Real.sin (n * x)| := by
    nlinarith
  exact le_of_mul_le_mul_left h3 h0

/-- Q4736422, **Denjoy–Luzin theorem**: if the trigonometric series `∑ (a n cos n x + b n sin n x)` converges absolutely at
every point of a set `E` that does not have measure zero, then `∑ |a n|` and `∑ |b n|` converge (for `n ≥ 1`; the
coefficient `b 0` does not enter the series). -/
theorem denjoy_luzin {a b : ℕ → ℝ} {E : Set ℝ} (hE : volume E ≠ 0)
    (h : ∀ x ∈ E, Summable fun n : ℕ => |a n * Real.cos (n * x) + b n * Real.sin (n * x)|) :
    Summable (fun n => |a n|) ∧ Summable fun n => |b n| := by
  set u : ℕ → ℝ → ℝ := fun n x => |a n * Real.cos (n * x) + b n * Real.sin (n * x)| with hu
  have huc : ∀ n, Continuous (u n) := fun n => by fun_prop
  -- a bounded set of positive measure on which the sums are bounded
  let F : ℕ → Set ℝ := fun k => {x | ∀ N, ∑ n ∈ Finset.range N, u n x ≤ k} ∩ Icc (-k) k
  have hFm : ∀ k, MeasurableSet (F k) := fun k => by
    refine MeasurableSet.inter ?_ measurableSet_Icc
    simp only [setOf_forall]
    exact MeasurableSet.iInter fun N => (isClosed_le (by fun_prop) continuous_const).measurableSet
  have hcov : E ⊆ ⋃ k, F k := by
    intro x hx
    obtain ⟨k, hk⟩ := exists_nat_ge (max (∑' n, u n x) |x|)
    refine mem_iUnion.2 ⟨k, fun N => ?_, abs_le.1 ((le_max_right _ _).trans hk)⟩
    exact ((h x hx).sum_le_tsum _ fun n _ => abs_nonneg _).trans ((le_max_left _ _).trans hk)
  obtain ⟨k, hk⟩ : ∃ k, volume (F k) ≠ 0 := by
    by_contra hcon
    push Not at hcon
    exact hE (measure_mono_null hcov (measure_iUnion_null hcon))
  have hfin : volume (F k) ≠ ⊤ :=
    ((measure_mono inter_subset_right).trans_lt (by rw [Real.volume_Icc]; exact ENNReal.ofReal_lt_top)).ne
  have hpos : 0 < volume.real (F k) := ENNReal.toReal_pos hk hfin
  haveI : IsFiniteMeasure (volume.restrict (F k)) := ⟨by rw [Measure.restrict_apply_univ]; exact hfin.lt_top⟩
  have hui : ∀ n, Integrable (u n) (volume.restrict (F k)) := fun n =>
    Integrable.of_bound (huc n).aestronglyMeasurable (√(a n ^ 2 + b n ^ 2)) (Eventually.of_forall fun x => by
      simp only [hu, norm_abs_eq_norm]; exact abs_le_sqrt _ _ _)
  have hs1 : Summable fun n => ∫ x in F k, u n x := by
    refine summable_of_sum_range_le (c := k * volume.real (F k)) (fun n => integral_nonneg fun x => abs_nonneg _)
      fun N => ?_
    rw [← integral_finsetSum _ fun n _ => hui n]
    have : ∫ x in F k, (k : ℝ) = k * volume.real (F k) := by rw [setIntegral_const, smul_eq_mul, mul_comm]
    rw [← this]
    refine setIntegral_mono_on (integrable_finsetSum _ fun n _ => hui n) (integrable_const _) (hFm k) fun x hx => hx.1 N
  have hs2 : Summable fun n => √(a n ^ 2 + b n ^ 2) := by
    refine Summable.of_norm_bounded_eventually_nat (g := fun n => (∫ x in F k, u n x) * (4 / volume.real (F k)))
      (hs1.mul_right _) ?_
    filter_upwards [integral_lower (hFm k) hfin hpos] with n hn
    rw [Real.norm_of_nonneg (Real.sqrt_nonneg _)]
    have := mul_le_mul_of_nonneg_right (hn (a n) (b n)) (show 0 ≤ 4 / volume.real (F k) by positivity)
    refine le_trans (le_of_eq ?_) this
    field_simp
  exact ⟨hs2.of_nonneg_of_le (fun _ => abs_nonneg _) fun n => Real.abs_le_sqrt (by nlinarith [sq_nonneg (b n)]),
    hs2.of_nonneg_of_le (fun _ => abs_nonneg _) fun n => Real.abs_le_sqrt (by nlinarith [sq_nonneg (a n)])⟩

end Thousand.DenjoyLuzin
