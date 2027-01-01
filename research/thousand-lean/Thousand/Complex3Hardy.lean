import Mathlib.Analysis.Complex.Hadamard
import Mathlib.Analysis.Complex.AbsMax
import Mathlib.Analysis.Complex.OpenMapping
import Mathlib.Analysis.Complex.MeanValue
import Mathlib.MeasureTheory.Integral.CircleAverage
import Mathlib.Analysis.Calculus.ParametricIntervalIntegral
import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import Mathlib.Tactic

/-!
# Hardy's theorem on the means of a holomorphic function
-/

set_option autoImplicit false

open MeasureTheory Set Filter Topology Metric Real
open Complex (I exp)

namespace Thousand.Hardy

/-- The mean value `1/(2π) ∫ |f(r e^{iθ})| dθ`. -/
noncomputable def mean (f : ℂ → ℂ) (r : ℝ) : ℝ := circleAverage (fun z => ‖f z‖) 0 r

variable {f : ℂ → ℂ} {R : ℝ}

theorem cmap (r θ : ℝ) : circleMap 0 r θ = r * exp (θ * I) := by simp [circleMap]

theorem norm_rot (z : ℂ) (θ : ℝ) : ‖z * exp (θ * I)‖ = ‖z‖ := by
  rw [norm_mul, Complex.norm_exp_ofReal_mul_I, mul_one]

theorem mem_rot {z : ℂ} (hz : z ∈ ball (0 : ℂ) R) (θ : ℝ) : z * exp (θ * I) ∈ ball (0 : ℂ) R := by
  rw [mem_ball_zero_iff, norm_rot]; exact mem_ball_zero_iff.1 hz

theorem continuous_rot (hf : DifferentiableOn ℂ f (ball 0 R)) {z : ℂ} (hz : z ∈ ball (0 : ℂ) R) :
    Continuous fun θ : ℝ => f (z * exp (θ * I)) :=
  hf.continuousOn.comp_continuous (by fun_prop) fun θ => mem_rot hz θ

/-- The mean value depends only on the absolute value of the center of rotation. -/
theorem mean_norm (f : ℂ → ℂ) (z : ℂ) : mean f ‖z‖ = (2 * π)⁻¹ * ∫ θ in (0 : ℝ)..2 * π, ‖f (z * exp (θ * I))‖ := by
  rw [mean, circleAverage_eq_integral_add (Complex.arg z), smul_eq_mul]
  congr 2
  ext θ
  congr 2
  rw [cmap]
  push_cast
  rw [add_mul, Complex.exp_add]
  conv_rhs => rw [← Complex.norm_mul_exp_arg_mul_I z]
  ring

/-- For each radius there is a holomorphic function that is dominated by the means, with equality for this radius. -/
theorem exists_extremal (hf : DifferentiableOn ℂ f (ball 0 R)) {r : ℝ} (hr0 : 0 ≤ r) (hr : r < R) :
    ∃ F : ℂ → ℂ, DifferentiableOn ℂ F (ball 0 R) ∧ (∀ z ∈ ball (0 : ℂ) R, ‖F z‖ ≤ mean f ‖z‖) ∧ ‖F r‖ = mean f r := by
  have hπ : (0 : ℝ) ≤ 2 * π := by positivity
  have hrb : (r : ℂ) ∈ ball (0 : ℂ) R := by rw [mem_ball_zero_iff, Complex.norm_real, norm_of_nonneg hr0]; exact hr
  set k : ℝ → ℂ := fun θ => starRingEnd ℂ (f (r * exp (θ * I))) / ‖f (r * exp (θ * I))‖ with hk
  have hkm : Measurable k := by
    have := (continuous_rot hf hrb).measurable
    exact (Complex.continuous_conj.measurable.comp this).div (Complex.measurable_ofReal.comp this.norm)
  have hk1 (θ : ℝ) : ‖k θ‖ ≤ 1 := by
    rw [hk, norm_div, RCLike.norm_conj, Complex.norm_real, norm_norm]; exact div_self_le_one _
  have hkf (θ : ℝ) : k θ * f (r * exp (θ * I)) = ‖f (r * exp (θ * I))‖ := by
    rw [hk]
    by_cases h : f (r * exp (θ * I)) = 0
    · simp [h]
    · have : (‖f (r * exp (θ * I))‖ : ℂ) ≠ 0 := by simpa using h
      rw [div_mul_eq_mul_div, mul_comm, Complex.mul_conj']; field_simp
  have hm (z : ℂ) (hz : z ∈ ball (0 : ℂ) R) : Measurable fun θ : ℝ => k θ * f (z * exp (θ * I)) :=
    hkm.mul (continuous_rot hf hz).measurable
  have hii (z : ℂ) (hz : z ∈ ball (0 : ℂ) R) :
      IntervalIntegrable (fun θ : ℝ => k θ * f (z * exp (θ * I))) volume 0 (2 * π) := by
    refine ((continuous_rot hf hz).norm.intervalIntegrable 0 (2 * π)).mono_fun (hm z hz).aestronglyMeasurable
      (.of_forall fun θ => ?_)
    simp only [norm_mul, norm_norm]
    exact mul_le_of_le_one_left (norm_nonneg _) (hk1 θ)
  have hf' : DifferentiableOn ℂ (deriv f) (ball 0 R) := hf.deriv isOpen_ball
  refine ⟨fun z => ((2 * π)⁻¹ : ℝ) • ∫ θ in (0 : ℝ)..2 * π, k θ * f (z * exp (θ * I)), fun z₀ hz₀ => ?_, fun z hz => ?_, ?_⟩
  · obtain ⟨ρ, hρ1, hρ2⟩ := exists_between (mem_ball_zero_iff.1 hz₀)
    obtain ⟨C, hC⟩ := (isCompact_closedBall (0 : ℂ) ρ).exists_bound_of_continuousOn
      (hf'.continuousOn.mono (closedBall_subset_ball hρ2))
    have h := intervalIntegral.hasDerivAt_integral_of_dominated_loc_of_deriv_le (𝕜 := ℂ) (μ := volume) (a := 0) (b := 2 * π)
      (x₀ := z₀) (s := ball 0 ρ) (F := fun z θ => k θ * f (z * exp (θ * I)))
      (F' := fun z θ => k θ * (deriv f (z * exp (θ * I)) * exp (θ * I))) (bound := fun _ => C)
      (isOpen_ball.mem_nhds (mem_ball_zero_iff.2 hρ1))
      (by
        filter_upwards [isOpen_ball.mem_nhds hz₀] with z hz using (hm z hz).aestronglyMeasurable)
      (hii z₀ hz₀)
      (by
        refine (hkm.mul (Measurable.mul ?_ (by fun_prop))).aestronglyMeasurable
        exact (hf'.continuousOn.comp_continuous (by fun_prop) fun θ => mem_rot hz₀ θ).measurable)
      (.of_forall fun θ _ z hz => by
        have h1 : z * exp (θ * I) ∈ closedBall (0 : ℂ) ρ := ball_subset_closedBall (mem_rot hz θ)
        rw [norm_mul, norm_mul, Complex.norm_exp_ofReal_mul_I, mul_one]
        have h2 := mul_le_mul (hk1 θ) (hC _ h1) (norm_nonneg _) zero_le_one
        rwa [one_mul] at h2)
      intervalIntegrable_const
      (.of_forall fun θ _ z hz => by
        have h1 : z * exp (θ * I) ∈ ball (0 : ℂ) R := ball_subset_ball hρ2.le (mem_rot hz θ)
        have h2 := (hf.differentiableAt (isOpen_ball.mem_nhds h1)).hasDerivAt
        have h3 := h2.comp z ((hasDerivAt_id z).mul_const (exp (θ * I)))
        rw [one_mul] at h3
        exact h3.const_mul (k θ))
    exact (h.2.differentiableAt.const_smul ((2 * π)⁻¹ : ℝ)).differentiableWithinAt
  · rw [mean_norm, norm_smul, norm_of_nonneg (by positivity)]
    gcongr
    refine intervalIntegral.norm_integral_le_of_norm_le hπ (.of_forall fun θ _ => ?_)
      ((continuous_rot hf hz).norm.intervalIntegrable 0 (2 * π))
    rw [norm_mul]; exact mul_le_of_le_one_left (norm_nonneg _) (hk1 θ)
  · have h1 := mean_norm f (r : ℂ)
    rw [Complex.norm_real, norm_of_nonneg hr0] at h1
    simp only [hkf]
    rw [intervalIntegral.integral_ofReal, h1, norm_smul, norm_of_nonneg (by positivity), Complex.norm_real,
      norm_of_nonneg (intervalIntegral.integral_nonneg hπ fun θ _ => norm_nonneg _)]

theorem mean_nonneg (f : ℂ → ℂ) (r : ℝ) : 0 ≤ mean f r := circleAverage_nonneg_of_nonneg fun _ _ => norm_nonneg _

theorem mean_mono (hf : DifferentiableOn ℂ f (ball 0 R)) {r₁ r₂ : ℝ} (h1 : 0 ≤ r₁) (h12 : r₁ ≤ r₂) (h2 : r₂ < R) :
    mean f r₁ ≤ mean f r₂ := by
  rcases h12.eq_or_lt with rfl | h12
  · exact le_rfl
  obtain ⟨F, hF, hF1, hF2⟩ := exists_extremal hf h1 (h12.trans h2)
  rw [← hF2]
  have h3 : closedBall (0 : ℂ) r₂ ⊆ ball 0 R := closedBall_subset_ball h2
  have h4 : DiffContOnCl ℂ F (ball 0 r₂) := (hF.mono h3).diffContOnCl_ball subset_rfl
  refine Complex.norm_le_of_forall_mem_frontier_norm_le isBounded_ball h4 (fun z hz => ?_)
    (subset_closure (show (r₁ : ℂ) ∈ ball (0 : ℂ) r₂ by
      rw [mem_ball_zero_iff, Complex.norm_real, norm_of_nonneg h1]; exact h12))
  rw [frontier_ball _ (h1.trans_lt h12).ne'] at hz
  have h5 := hF1 z (h3 (sphere_subset_closedBall hz))
  rwa [mem_sphere_zero_iff_norm.1 hz] at h5

/-- The means are logarithmically convex as a function of `log r`. -/
theorem mean_le_rpow (hf : DifferentiableOn ℂ f (ball 0 R)) {s₁ s₂ s : ℝ} (h12 : s₁ < s₂) (h2 : Real.exp s₂ < R)
    (hs : s ∈ Icc s₁ s₂) : mean f (Real.exp s) ≤
      mean f (Real.exp s₁) ^ (1 - (s - s₁) / (s₂ - s₁)) * mean f (Real.exp s₂) ^ ((s - s₁) / (s₂ - s₁)) := by
  have hsR : Real.exp s < R := (exp_le_exp.2 hs.2).trans_lt h2
  obtain ⟨F, hF, hF1, hF2⟩ := exists_extremal hf (exp_pos s).le hsR
  have hmem (z : ℂ) (hz : z.re ≤ s₂) : exp z ∈ ball (0 : ℂ) R := by
    rw [mem_ball_zero_iff, Complex.norm_exp]; exact (exp_le_exp.2 hz).trans_lt h2
  have hcont : ContinuousOn (fun z : ℂ => F (Complex.exp z)) (setOf fun z : ℂ => z.re ≤ s₂) :=
    hF.continuousOn.comp Complex.continuous_exp.continuousOn hmem
  have h := Complex.HadamardThreeLines.norm_le_interp_of_mem_verticalClosedStrip' (f := fun z => F (exp z)) (z := (s : ℂ))
    (a := mean f (Real.exp s₁)) (b := mean f (Real.exp s₂)) h12 (by simpa [Complex.HadamardThreeLines.verticalClosedStrip] using hs)
    ⟨fun z hz => by
        have h3 : z.re ≤ s₂ := hz.2.le
        exact ((hF.differentiableAt (isOpen_ball.mem_nhds (hmem z h3))).comp z
          Complex.differentiableAt_exp).differentiableWithinAt,
      hcont.mono (closure_minimal (fun z hz => hz.2.le) (isClosed_le Complex.continuous_re continuous_const))⟩
    ⟨mean f (Real.exp s₂), by
      rintro _ ⟨z, hz, rfl⟩
      refine (hF1 _ (hmem z hz.2)).trans ?_
      rw [Complex.norm_exp]
      exact mean_mono hf (exp_pos _).le (exp_le_exp.2 hz.2) h2⟩
    (fun z hz => by
      have hz' : z.re = s₁ := hz
      have := hF1 _ (hmem z (by rw [hz']; exact h12.le))
      rwa [Complex.norm_exp, hz'] at this)
    (fun z hz => by
      have hz' : z.re = s₂ := hz
      have := hF1 _ (hmem z hz'.le)
      rwa [Complex.norm_exp, hz'] at this)
  rw [← Complex.ofReal_exp, hF2, Complex.ofReal_re] at h
  exact h

theorem convexOn_mean (hf : DifferentiableOn ℂ f (ball 0 R)) (hR : 0 < R) :
    ConvexOn ℝ (Iio (Real.log R)) fun s => mean f (Real.exp s) := by
  have hlt (s : ℝ) (hs : s < Real.log R) : Real.exp s < R := (lt_log_iff_exp_lt hR).1 hs
  refine LinearOrder.convexOn_of_lt (convex_Iio _) fun x hx y hy hxy a b ha hb hab => ?_
  have h1 : a • x + b • y ∈ Icc x y := by
    obtain rfl : a = 1 - b := by linarith
    simp only [smul_eq_mul, mem_Icc]
    constructor <;> nlinarith
  have h2 := mean_le_rpow hf hxy (hlt y hy) h1
  have h3 : (a • x + b • y - x) / (y - x) = b := by
    obtain rfl : a = 1 - b := by linarith
    have : y - x ≠ 0 := (sub_pos.2 hxy).ne'
    simp only [smul_eq_mul]; field_simp; ring
  rw [h3, show 1 - b = a by linarith] at h2
  exact h2.trans (geom_mean_le_arith_mean2_weighted ha.le hb.le (mean_nonneg _ _) (mean_nonneg _ _) hab)

theorem norm_le_mean (hf : DifferentiableOn ℂ f (ball 0 R)) {r : ℝ} (h0 : 0 ≤ r) (hr : r < R) : ‖f 0‖ ≤ mean f r := by
  have h := mean_mono hf le_rfl h0 hr
  rwa [mean, circleAverage_zero] at h

/-- If a mean value is `|f 0|` for all small radii, then the function is constant. -/
theorem constant_of_mean (hf : DifferentiableOn ℂ f (ball 0 R)) {r : ℝ} (hr0 : 0 < r) (hr : r < R)
    (h : ∀ ρ ∈ Ioo 0 r, mean f ρ = ‖f 0‖) : ∀ z ∈ ball (0 : ℂ) R, f z = f 0 := by
  have hR : 0 < R := hr0.trans hr
  -- a linear functional that is at most the norm is equal to the norm on small circles
  obtain ⟨c, hc1, hc0⟩ : ∃ c : ℂ, ‖c‖ = 1 ∧ c * f 0 = ‖f 0‖ := by
    by_cases h0 : f 0 = 0
    · exact ⟨1, by simp, by simp [h0]⟩
    · have h0' : (‖f 0‖ : ℂ) ≠ 0 := by simpa using h0
      refine ⟨starRingEnd ℂ (f 0) / ‖f 0‖, ?_, ?_⟩
      · rw [norm_div, RCLike.norm_conj, Complex.norm_real, norm_norm, div_self (by simpa using h0)]
      · rw [div_mul_eq_mul_div, mul_comm, Complex.mul_conj']; field_simp
  have key (z : ℂ) (hz : z ∈ ball (0 : ℂ) r) (hz0 : z ≠ 0) : (c * f z).im = 0 := by
    have hzr : ‖z‖ ∈ Ioo 0 r := ⟨norm_pos_iff.2 hz0, mem_ball_zero_iff.1 hz⟩
    have hzR : z ∈ ball (0 : ℂ) R := ball_subset_ball hr.le hz
    have h1 := (mean_norm f z).symm.trans (h _ hzr)
    have hco := continuous_rot hf hzR
    have h2 : (2 * π)⁻¹ * ∫ θ in (0 : ℝ)..2 * π, (c * f (z * exp (θ * I))).re = ‖f 0‖ := by
      have h3 : circleAverage f 0 ‖z‖ = f 0 := by
        have h4 : DiffContOnCl ℂ f (ball 0 |‖z‖|) := by
          rw [abs_norm]
          exact (hf.mono (closedBall_subset_ball (mem_ball_zero_iff.1 hzR))).diffContOnCl_ball subset_rfl
        exact h4.circleAverage
      rw [circleAverage_eq_integral_add (Complex.arg z)] at h3
      have e (θ : ℝ) : circleMap 0 ‖z‖ (θ + Complex.arg z) = z * exp (θ * I) := by
        rw [cmap]; push_cast; rw [add_mul, Complex.exp_add]
        conv_rhs => rw [← Complex.norm_mul_exp_arg_mul_I z]
        ring
      simp only [e] at h3
      have h5 : ∫ θ in (0 : ℝ)..2 * π, (c * f (z * exp (θ * I))).re =
          (∫ θ in (0 : ℝ)..2 * π, c * f (z * exp (θ * I))).re :=
        Complex.reCLM.intervalIntegral_comp_comm ((continuous_const.mul hco).intervalIntegrable _ _)
      rw [h5, intervalIntegral.integral_const_mul]
      have h6 := congrArg (fun w => (c * w).re) h3
      simp only [hc0, Complex.ofReal_re, Complex.real_smul] at h6
      rw [← h6, mul_left_comm, Complex.re_ofReal_mul]
    have h3 : ∫ θ in (0 : ℝ)..2 * π, (‖f (z * exp (θ * I))‖ - (c * f (z * exp (θ * I))).re) = 0 := by
      have hco' : Continuous fun θ : ℝ => (c * f (z * exp (θ * I))).re := Complex.continuous_re.comp (continuous_const.mul hco)
      rw [intervalIntegral.integral_sub (hco.norm.intervalIntegrable _ _) (hco'.intervalIntegrable _ _)]
      have hπ : (2 * π)⁻¹ ≠ 0 := by positivity
      exact mul_left_cancel₀ hπ (by rw [mul_sub, h1, h2]; ring)
    have hnn (θ : ℝ) : 0 ≤ ‖f (z * exp (θ * I))‖ - (c * f (z * exp (θ * I))).re := by
      have := Complex.re_le_norm (c * f (z * exp (θ * I)))
      rw [norm_mul, hc1, one_mul] at this; linarith
    have hco'' : Continuous fun θ : ℝ => ‖f (z * exp (θ * I))‖ - (c * f (z * exp (θ * I))).re :=
      hco.norm.sub (Complex.continuous_re.comp (continuous_const.mul hco))
    have h4 : ‖f (z * exp ((0 : ℝ) * I))‖ - (c * f (z * exp ((0 : ℝ) * I))).re = 0 := by
      by_contra hne
      have hpos := intervalIntegral.integral_pos (a := 0) (b := 2 * π) (by positivity) hco''.continuousOn
        (fun θ _ => hnn θ) ⟨0, ⟨le_rfl, by positivity⟩, lt_of_le_of_ne (hnn 0) (Ne.symm hne)⟩
      exact hpos.ne' h3
    have h5 : ‖c * f z‖ = (c * f z).re := by
      simp only [Complex.ofReal_zero, zero_mul, Complex.exp_zero, mul_one] at h4
      rw [norm_mul, hc1, one_mul]; linarith
    exact Complex.abs_re_eq_norm.1 (by rw [← h5, abs_norm])
  have him (z : ℂ) (hz : z ∈ ball (0 : ℂ) r) : (c * f z).im = 0 := by
    by_cases hz0 : z = 0
    · rw [hz0, hc0, Complex.ofReal_im]
    · exact key z hz hz0
  have hg : AnalyticOnNhd ℂ (fun z => c * f z) (ball 0 R) :=
    (hf.const_mul c).analyticOnNhd isOpen_ball
  have hsub : ball (0 : ℂ) r ⊆ ball 0 R := ball_subset_ball hr.le
  have hcc : ∃ w, ∀ z ∈ ball (0 : ℂ) r, c * f z = w := by
    refine ((hg.mono hsub).is_constant_or_isOpen (convex_ball _ _).isPreconnected).resolve_right fun ho => ?_
    have h1 := ho (ball 0 r) subset_rfl isOpen_ball
    obtain ⟨ε, hε, h2⟩ := Metric.isOpen_iff.1 h1 (c * f 0) ⟨0, mem_ball_self hr0, rfl⟩
    have h3 : c * f 0 + (ε / 2 : ℝ) * I ∈ ball (c * f 0) ε := by
      rw [mem_ball_iff_norm, add_sub_cancel_left, norm_mul, Complex.norm_I, mul_one, Complex.norm_real,
        norm_of_nonneg (by positivity)]; linarith
    obtain ⟨z, hz, e⟩ := h2 h3
    have h4 := congrArg Complex.im e
    simp only [him z hz, hc0] at h4
    simp at h4
    linarith
  obtain ⟨w, hw⟩ := hcc
  have hc' : c ≠ 0 := fun h => by simp [h] at hc1
  have h1 : EqOn (fun z => c * f z) (fun _ => w) (ball 0 R) :=
    hg.eqOn_of_preconnected_of_eventuallyEq analyticOnNhd_const (convex_ball _ _).isPreconnected (mem_ball_self hR)
      (by filter_upwards [ball_mem_nhds (0 : ℂ) hr0] with z hz using hw z hz)
  intro z hz
  exact mul_left_cancel₀ hc' ((h1 hz).trans (h1 (mem_ball_self hR)).symm)

/-- Q4455037, **Hardy's theorem**: let `f` be a nonconstant holomorphic function on the disc `|z| < R`. Then the mean value
`I(r) = 1/(2π) ∫_0^{2π} |f(r e^{iθ})| dθ` is a strictly increasing function of `r ∈ [0, R)` and a convex function of `log r`;
moreover `log I(r)` is a convex function of `log r`. -/
theorem hardy (hR : 0 < R) (hf : DifferentiableOn ℂ f (ball 0 R)) (hne : ¬ ∃ c, ∀ z ∈ ball (0 : ℂ) R, f z = c) :
    StrictMonoOn (mean f) (Ico 0 R) ∧ ConvexOn ℝ (Iio (Real.log R)) (fun s => mean f (Real.exp s)) ∧
      ConvexOn ℝ (Iio (Real.log R)) fun s => Real.log (mean f (Real.exp s)) := by
  have hconv := convexOn_mean hf hR
  have hlt (s : ℝ) (hs : s < Real.log R) : Real.exp s < R := (lt_log_iff_exp_lt hR).1 hs
  have hstrict : StrictMonoOn (mean f) (Ico 0 R) := by
    intro r₁ h1 r₂ h2 h12
    refine lt_of_le_of_ne (mean_mono hf h1.1 h12.le h2.2) fun heq => hne ⟨f 0, ?_⟩
    -- a radius `r₃` in `(r₁, r₂)` with the same mean
    obtain ⟨r₃, h13, h32⟩ := exists_between h12
    have h3 : 0 < r₃ := h1.1.trans_lt h13
    have h2' : 0 < r₂ := h3.trans h32
    have e32 : mean f r₃ = mean f r₂ :=
      le_antisymm (mean_mono hf h3.le h32.le h2.2) (heq ▸ mean_mono hf h1.1 h13.le (h32.trans h2.2))
    have hall (ρ : ℝ) (hρ : ρ ∈ Ioo 0 r₃) : mean f ρ = mean f r₃ := by
      refine le_antisymm (mean_mono hf hρ.1.le hρ.2.le (h32.trans h2.2)) ?_
      have hx := hconv.slope_mono_adjacent (x := Real.log ρ) (y := Real.log r₃) (z := Real.log r₂)
        (Real.log_lt_log hρ.1 (hρ.2.trans (h32.trans h2.2))) (Real.log_lt_log h2' h2.2) (Real.log_lt_log hρ.1 hρ.2)
        (Real.log_lt_log h3 h32)
      simp only [Real.exp_log hρ.1, Real.exp_log h3, Real.exp_log h2', e32, sub_self, zero_div] at hx
      have h4 : 0 < Real.log r₃ - Real.log ρ := sub_pos.2 (Real.log_lt_log hρ.1 hρ.2)
      rw [div_le_iff₀ h4, zero_mul] at hx
      rw [e32]; linarith
    refine constant_of_mean hf h3 (h32.trans h2.2) fun ρ hρ => ?_
    rw [hall ρ hρ]
    -- the means tend to `|f 0|`
    have hcw : ContinuousWithinAt (mean f) (Ici 0) 0 := by
      have h5 := ContinuousOn.circleAverage (f := fun z => ‖f z‖) (c := 0) (s := Ico 0 R)
        (hf.continuousOn.norm.mono fun z hz => by
          rw [mem_ball_zero_iff]; have := hz.2; simpa using this) fun r hr => hr.1
      exact (h5 0 ⟨le_rfl, hR⟩).mono_of_mem_nhdsWithin (Ico_mem_nhdsGE hR)
    have h6 : Tendsto (mean f) (𝓝[>] 0) (𝓝 (mean f 0)) := hcw.tendsto.mono_left (nhdsWithin_mono _ Ioi_subset_Ici_self)
    have h7 : Tendsto (mean f) (𝓝[>] 0) (𝓝 (mean f r₃)) := by
      refine tendsto_const_nhds.congr' ?_
      filter_upwards [Ioo_mem_nhdsGT h3] with ρ hρ using (hall ρ hρ).symm
    rw [tendsto_nhds_unique h7 h6, mean, circleAverage_zero]
  refine ⟨hstrict, hconv, ?_⟩
  have hpos (s : ℝ) (hs : s < Real.log R) : 0 < mean f (Real.exp s) :=
    (mean_nonneg f 0).trans_lt (hstrict ⟨le_rfl, hR⟩ ⟨(exp_pos s).le, hlt s hs⟩ (exp_pos s))
  refine LinearOrder.convexOn_of_lt (convex_Iio _) fun x hx y hy hxy a b ha hb hab => ?_
  have h1 : a • x + b • y ∈ Icc x y := by
    obtain rfl : a = 1 - b := by linarith
    simp only [smul_eq_mul, mem_Icc]
    constructor <;> nlinarith
  have h2 := mean_le_rpow hf hxy (hlt y hy) h1
  have h3 : (a • x + b • y - x) / (y - x) = b := by
    obtain rfl : a = 1 - b := by linarith
    have : y - x ≠ 0 := (sub_pos.2 hxy).ne'
    simp only [smul_eq_mul]; field_simp; ring
  rw [h3, show 1 - b = a by linarith] at h2
  have h4 := Real.log_le_log (hpos _ (lt_of_le_of_lt h1.2 hy)) h2
  rwa [Real.log_mul (rpow_pos_of_pos (hpos x hx) _).ne' (rpow_pos_of_pos (hpos y hy) _).ne', Real.log_rpow (hpos x hx),
    Real.log_rpow (hpos y hy)] at h4

end Thousand.Hardy
