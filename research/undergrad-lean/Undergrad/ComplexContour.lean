import Mathlib
import Undergrad.AnalysisPiecewise
import Undergrad.ComplexBasic

/-!
# Contour integrals and winding numbers (entries 59, 63)
-/

open Filter Topology Set MeasureTheory Metric intervalIntegral
open Undergrad.Piecewise

namespace Undergrad.Contour

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E]
variable {f F : ℂ → E} {γ : ℝ → ℂ} {a b c : ℝ}

/-- Entry 59. A curve (path) in `ℂ`, parametrized by `[a, b]`: a continuous, piecewise `C^1` function. -/
structure IsCurve (γ : ℝ → ℂ) (a b : ℝ) : Prop where
  continuousOn : ContinuousOn γ (Icc a b)
  piecewise : PiecewiseContDiffOn 1 γ a b

/-- Entry 59. The contour integral `∫_γ f(z) dz = ∫_a^b f(γ t) γ'(t) dt`. -/
noncomputable def contourIntegral (f : ℂ → E) (γ : ℝ → ℂ) (a b : ℝ) : E :=
  ∫ t in a..b, deriv γ t • f (γ t)

theorem IsCurve.le (h : IsCurve γ a b) : a ≤ b := h.piecewise.le

theorem IsCurve.intervalIntegrable_deriv (h : IsCurve γ a b) :
    IntervalIntegrable (deriv γ) volume a b :=
  PiecewiseContinuousOn.intervalIntegrable
    (PiecewiseContDiffOn.deriv (k := 0) (by simpa using h.piecewise))

/-- The image of a curve is compact. -/
theorem IsCurve.isCompact_image (h : IsCurve γ a b) : IsCompact (γ '' Icc a b) :=
  isCompact_Icc.image_of_continuousOn h.continuousOn

theorem IsCurve.intervalIntegrable_smul (h : IsCurve γ a b) {g : ℝ → E}
    (hg : ContinuousOn g (Icc a b)) : IntervalIntegrable (fun t ↦ deriv γ t • g t) volume a b :=
  h.intervalIntegrable_deriv.smul_continuousOn (by rwa [uIcc_of_le h.le])

/-- Entry 59. The integrand of a contour integral of a continuous function is integrable. -/
theorem IsCurve.intervalIntegrable (h : IsCurve γ a b) (hf : ContinuousOn f (γ '' Icc a b)) :
    IntervalIntegrable (fun t ↦ deriv γ t • f (γ t)) volume a b :=
  h.intervalIntegrable_smul (hf.comp h.continuousOn (mapsTo_image _ _))

/-- Entry 59. Additivity under concatenation of curves. -/
theorem contourIntegral_add_adjacent (h₁ : IsCurve γ a b) (h₂ : IsCurve γ b c)
    (hf : ContinuousOn f (γ '' Icc a c)) :
    contourIntegral f γ a b + contourIntegral f γ b c = contourIntegral f γ a c := by
  refine integral_add_adjacent_intervals (h₁.intervalIntegrable (hf.mono (image_mono ?_)))
    (h₂.intervalIntegrable (hf.mono (image_mono ?_)))
  · exact Icc_subset_Icc_right h₂.le
  · exact Icc_subset_Icc_left h₁.le

/-- Entry 59. Linearity. -/
theorem contourIntegral_add {g : ℂ → E} (h : IsCurve γ a b) (hf : ContinuousOn f (γ '' Icc a b))
    (hg : ContinuousOn g (γ '' Icc a b)) :
    contourIntegral (fun z ↦ f z + g z) γ a b = contourIntegral f γ a b + contourIntegral g γ a b := by
  simp only [contourIntegral, smul_add]
  exact integral_add (h.intervalIntegrable hf) (h.intervalIntegrable hg)

theorem contourIntegral_sub {g : ℂ → E} (h : IsCurve γ a b) (hf : ContinuousOn f (γ '' Icc a b))
    (hg : ContinuousOn g (γ '' Icc a b)) :
    contourIntegral (fun z ↦ f z - g z) γ a b = contourIntegral f γ a b - contourIntegral g γ a b := by
  simp only [contourIntegral, smul_sub]
  exact integral_sub (h.intervalIntegrable hf) (h.intervalIntegrable hg)

theorem contourIntegral_const_mul (k : ℂ) (f : ℂ → ℂ) :
    contourIntegral (fun z ↦ k * f z) γ a b = k * contourIntegral f γ a b := by
  simp only [contourIntegral, smul_eq_mul, mul_left_comm _ k]
  exact integral_const_mul _ _

theorem contourIntegral_congr {g : ℂ → E} (hab : a ≤ b) (h : EqOn f g (γ '' Icc a b)) :
    contourIntegral f γ a b = contourIntegral g γ a b := by
  refine integral_congr fun t ht ↦ ?_
  simp only [h (mem_image_of_mem γ (uIcc_of_le hab ▸ ht))]

/-- Entry 59. Standard estimate: `‖∫_γ f‖ ≤ M * length γ` if `‖f‖ ≤ M` on `γ`. -/
theorem norm_contourIntegral_le (h : IsCurve γ a b) {M : ℝ}
    (hM : ∀ z ∈ γ '' Icc a b, ‖f z‖ ≤ M) :
    ‖contourIntegral f γ a b‖ ≤ M * ∫ t in a..b, ‖deriv γ t‖ := by
  rw [← intervalIntegral.integral_const_mul]
  refine norm_integral_le_of_norm_le h.le (ae_of_all _ fun t ht ↦ ?_)
    (h.intervalIntegrable_deriv.norm.const_mul M)
  rw [norm_smul, mul_comm]
  gcongr
  exact hM _ (mem_image_of_mem γ (Ioc_subset_Icc_self ht))

/-- Entry 59. The integral over the circle `t ↦ c + R e^{it}`, `t ∈ [0, 2π]`, is Mathlib's circle
integral. -/
theorem contourIntegral_circleMap (f : ℂ → E) (c : ℂ) (R : ℝ) :
    contourIntegral f (circleMap c R) 0 (2 * Real.pi) = ∮ z in C(c, R), f z := rfl

/-- Entry 59. If `F` is a primitive of the continuous function `f` along `γ`, then
`∫_γ f = F (γ b) - F (γ a)`; in particular the integral over a closed curve vanishes. -/
theorem contourIntegral_eq_sub_of_hasDerivAt [CompleteSpace E] (h : IsCurve γ a b)
    (hf : ContinuousOn f (γ '' Icc a b)) (hF : ∀ z ∈ γ '' Icc a b, HasDerivAt F (f z) z) :
    contourIntegral f γ a b = F (γ b) - F (γ a) := by
  obtain ⟨s, -, -, hs⟩ := h.piecewise.exists_finset
  refine integral_eq_of_hasDerivAt_off_countable_of_le (F ∘ γ) _ h.le s.countable_toSet ?_
    (fun t ht ↦ ?_) (h.intervalIntegrable hf)
  · exact ContinuousOn.comp (fun z hz ↦ (hF z hz).continuousAt.continuousWithinAt)
      h.continuousOn (mapsTo_image _ _)
  · have ht' := Ioo_subset_Icc_self ht.1
    exact (hF _ (mem_image_of_mem γ ht')).scomp t
      ((hs t ht' ht.2).differentiableAt (by simp)).hasDerivAt

/-- The Cauchy transform `z ↦ ∫_γ f(w) / (w - z) dw` is holomorphic off `γ`. -/
theorem differentiableOn_cauchyTransform {f : ℂ → ℂ} (h : IsCurve γ a b)
    (hf : ContinuousOn f (γ '' Icc a b)) :
    DifferentiableOn ℂ (fun z ↦ contourIntegral (fun w ↦ f w / (w - z)) γ a b) (γ '' Icc a b)ᶜ := by
  simp only [contourIntegral, integral_of_le h.le]
  have hne : ∀ z ∈ (γ '' Icc a b)ᶜ, ∀ w ∈ γ '' Icc a b, w - z ≠ 0 := fun z hz w hw h0 ↦
    hz (sub_eq_zero.1 h0 ▸ hw)
  obtain ⟨M, hM⟩ := h.isCompact_image.exists_bound_of_continuousOn hf
  refine ComplexBasic.differentiableOn_integral_of_dominated
    h.isCompact_image.isClosed.isOpen_compl (fun z hz ↦ ?_) ?_ fun z₀ hz₀ ↦ ?_
  · refine (h.intervalIntegrable (f := fun w ↦ f w / (w - z)) ?_).1.aestronglyMeasurable
    exact hf.div (by fun_prop) (hne z hz)
  · refine (ae_restrict_iff' measurableSet_Ioc).2 (ae_of_all _ fun t ht z hz ↦ ?_)
    have := hne z hz _ (mem_image_of_mem γ (Ioc_subset_Icc_self ht))
    have h2 : DifferentiableAt ℂ (fun z ↦ deriv γ t • (f (γ t) / (γ t - z))) z := by
      fun_prop (disch := assumption)
    exact h2.differentiableWithinAt
  · obtain ⟨r, hr, hrs⟩ := Metric.isOpen_iff.1 h.isCompact_image.isClosed.isOpen_compl z₀ hz₀
    refine ⟨ball z₀ (r / 2), ball_mem_nhds _ (by positivity),
      fun t ↦ ‖deriv γ t‖ * (M / (r / 2)), (h.intervalIntegrable_deriv.norm.mul_const _).1,
      (ae_restrict_iff' measurableSet_Ioc).2 (ae_of_all _ fun t ht z hz ↦ ?_)⟩
    have hw := mem_image_of_mem γ (Ioc_subset_Icc_self ht)
    have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM _ hw)
    have hd : r / 2 ≤ ‖γ t - z‖ := by
      have h1 : r ≤ dist (γ t) z₀ := by
        by_contra hlt
        push Not at hlt
        exact hrs hlt hw
      rw [mem_ball] at hz
      rw [← dist_eq_norm]
      linarith [dist_triangle (γ t) z z₀]
    have h3 : ‖f (γ t)‖ / ‖γ t - z‖ ≤ M / (r / 2) := by
      gcongr
      exact hM _ hw
    simpa only [norm_smul, norm_div] using mul_le_mul_of_nonneg_left h3 (norm_nonneg (deriv γ t))

/-- The Cauchy transform tends to `0` at infinity. -/
theorem tendsto_cauchyTransform {f : ℂ → ℂ} (h : IsCurve γ a b)
    (hf : ContinuousOn f (γ '' Icc a b)) :
    Tendsto (fun z ↦ contourIntegral (fun w ↦ f w / (w - z)) γ a b) (cocompact ℂ) (𝓝 0) := by
  obtain ⟨M, hM⟩ := h.isCompact_image.exists_bound_of_continuousOn hf
  obtain ⟨R, hR⟩ := h.isCompact_image.isBounded.exists_norm_le
  have hlim : Tendsto (fun z : ℂ ↦ |M| / (‖z‖ - R) * ∫ t in a..b, ‖deriv γ t‖) (cocompact ℂ)
      (𝓝 0) := by
    have h1 : Tendsto (fun z : ℂ ↦ ‖z‖ - R) (cocompact ℂ) atTop :=
      tendsto_atTop_add_const_right _ _ (tendsto_norm_cocompact_atTop (E := ℂ))
    simpa using (h1.const_div_atTop |M|).mul_const _
  refine squeeze_zero_norm' ?_ hlim
  filter_upwards [(tendsto_norm_cocompact_atTop (E := ℂ)).eventually_gt_atTop R] with z hz
  refine norm_contourIntegral_le h fun w hw ↦ ?_
  rw [norm_div]
  have h1 : ‖z‖ - R ≤ ‖w - z‖ := by
    rw [norm_sub_rev]
    linarith [norm_sub_norm_le z w, hR w hw]
  have h2 : 0 < ‖z‖ - R := sub_pos.2 hz
  gcongr
  exact (hM w hw).trans (le_abs_self _)

/-- Entry 63. The winding number (index) of the curve `γ` with respect to `z₀`:
`(2πi)⁻¹ ∫_γ dz / (z - z₀)`. -/
noncomputable def windingNumber (γ : ℝ → ℂ) (a b : ℝ) (z₀ : ℂ) : ℂ :=
  (2 * Real.pi * Complex.I)⁻¹ * contourIntegral (fun z ↦ 1 / (z - z₀)) γ a b

/-- Entry 63. The winding number of a closed curve with respect to a point not on it is an integer. -/
theorem exists_int_windingNumber (h : IsCurve γ a b) (hcl : γ a = γ b) {z₀ : ℂ}
    (hz₀ : z₀ ∉ γ '' Icc a b) : ∃ n : ℤ, windingNumber γ a b z₀ = n := by
  have hne : ∀ t ∈ Icc a b, γ t - z₀ ≠ 0 := fun t ht h0 ↦
    hz₀ (sub_eq_zero.1 h0 ▸ mem_image_of_mem γ ht)
  have hint : IntervalIntegrable (fun t ↦ deriv γ t * (1 / (γ t - z₀))) volume a b := by
    have hc : ContinuousOn (fun t ↦ 1 / (γ t - z₀)) (Icc a b) :=
      continuousOn_const.div (h.continuousOn.sub continuousOn_const) hne
    simpa only [smul_eq_mul] using h.intervalIntegrable_smul hc
  set g : ℝ → ℂ := fun x ↦ ∫ t in a..x, deriv γ t * (1 / (γ t - z₀)) with hg
  obtain ⟨s, -, -, hs⟩ := h.piecewise.exists_finset
  have hgc : ContinuousOn g (Icc a b) := by
    have := continuousOn_primitive_interval' hint (left_mem_uIcc)
    rwa [uIcc_of_le h.le] at this
  have hgd : ∀ t ∈ Ioo a b \ (s : Set ℝ), HasDerivAt g (deriv γ t * (1 / (γ t - z₀))) t := by
    intro t ht
    have ht' := Ioo_subset_Icc_self ht.1
    have hC := hs t ht' ht.2
    refine integral_hasDerivAt_right (f := fun t ↦ deriv γ t * (1 / (γ t - z₀))) (hint.mono_set ?_) ?_ ?_
    · rw [uIcc_of_le h.le, uIcc_of_le ht.1.1.le]
      exact Icc_subset_Icc_right ht.1.2.le
    · exact ⟨Ioc a b, Ioc_mem_nhds ht.1.1 ht.1.2, hint.1.aestronglyMeasurable⟩
    · have h1 : ContinuousAt (deriv γ) t :=
        (hC.fderiv_right (m := 0) (by simp)).continuousAt.clm_apply continuousAt_const
      have h2 : ContinuousAt γ t := hC.continuousAt
      have h3 : ContinuousAt (fun t ↦ 1 / (γ t - z₀)) t := by
        have h5 := hne t ht'
        fun_prop (disch := assumption)
      have h4 : ContinuousAt (fun t ↦ deriv γ t * (1 / (γ t - z₀))) t :=
        ContinuousAt.mul (f := deriv γ) h1 h3
      exact h4
  have key : Complex.exp (-g b) * (γ b - z₀) - Complex.exp (-g a) * (γ a - z₀) = 0 := by
    have := integral_eq_of_hasDerivAt_off_countable_of_le
      (fun t ↦ Complex.exp (-g t) * (γ t - z₀)) (fun _ ↦ 0) h.le s.countable_toSet
      (hgc.neg.cexp.mul (h.continuousOn.sub continuousOn_const)) (fun t ht ↦ ?_)
      (by simp)
    · rw [← this]; simp
    · have ht' := Ioo_subset_Icc_self ht.1
      have h1 := ((hs t ht' ht.2).differentiableAt (by simp)).hasDerivAt.sub_const z₀
      convert! (hgd t ht).neg.cexp.mul h1 using 1
      have := hne t ht'
      field_simp
      ring
  have hga : g a = 0 := by simp [hg]
  have h1 : Complex.exp (g b) = 1 := by
    rw [hga, hcl, ← sub_mul, neg_zero, Complex.exp_zero, mul_eq_zero] at key
    have := key.resolve_right (hne b (right_mem_Icc.2 h.le))
    have := sub_eq_zero.1 this
    rw [Complex.exp_neg, inv_eq_one] at this
    exact this
  obtain ⟨n, hn⟩ := Complex.exp_eq_one_iff.1 h1
  refine ⟨n, ?_⟩
  change (2 * Real.pi * Complex.I)⁻¹ * g b = n
  rw [hn, mul_comm, mul_assoc, mul_inv_cancel₀ Complex.two_pi_I_ne_zero, mul_one]

theorem differentiableOn_windingNumber (h : IsCurve γ a b) :
    DifferentiableOn ℂ (windingNumber γ a b) (γ '' Icc a b)ᶜ :=
  (differentiableOn_cauchyTransform (f := fun _ ↦ 1) h continuousOn_const).const_mul _

/-- Entry 63. The winding number of a closed curve is constant on each connected part of the
complement of the curve. -/
theorem windingNumber_eq_of_isPreconnected (h : IsCurve γ a b) (hcl : γ a = γ b) {C : Set ℂ}
    (hC : IsPreconnected C) (hsub : C ⊆ (γ '' Icc a b)ᶜ) {z w : ℂ} (hz : z ∈ C) (hw : w ∈ C) :
    windingNumber γ a b z = windingNumber γ a b w := by
  have hre : ∀ u ∈ C, ∃ n : ℤ, windingNumber γ a b u = n := fun u hu ↦
    exists_int_windingNumber h hcl (hsub hu)
  have hc : ContinuousOn (fun z ↦ (windingNumber γ a b z).re) C :=
    Complex.continuous_re.comp_continuousOn
      ((differentiableOn_windingNumber h).continuousOn.mono hsub)
  have := hC.constant_of_mapsTo (T := range ((↑) : ℤ → ℝ))
    Int.isClosedEmbedding_coe_real.isInducing.isDiscrete_range hc
    (fun u hu ↦ by obtain ⟨n, hn⟩ := hre u hu; exact ⟨n, by simp [hn]⟩) hz hw
  obtain ⟨n, hn⟩ := hre z hz
  obtain ⟨m, hm⟩ := hre w hw
  rw [hn, hm] at this ⊢
  simpa using this

/-- Entry 63. The winding number vanishes on the unbounded component of the complement of the curve:
it is zero at every point which lies in an unbounded connected set that does not meet the curve. -/
theorem windingNumber_eq_zero_of_unbounded (h : IsCurve γ a b) (hcl : γ a = γ b) {C : Set ℂ}
    (hC : IsPreconnected C) (hsub : C ⊆ (γ '' Icc a b)ᶜ) (hub : ¬ Bornology.IsBounded C) {z : ℂ}
    (hz : z ∈ C) : windingNumber γ a b z = 0 := by
  have hlim : Tendsto (windingNumber γ a b) (cocompact ℂ) (𝓝 0) := by
    have := (tendsto_cauchyTransform (f := fun _ ↦ 1) h
      continuousOn_const).const_mul ((2 * Real.pi * Complex.I : ℂ)⁻¹)
    rw [mul_zero] at this
    exact this
  obtain ⟨n, hn⟩ := exists_int_windingNumber h hcl (hsub hz)
  have hsmall : ∀ᶠ u in cocompact ℂ, ‖windingNumber γ a b u‖ < 1 := by
    have := hlim.norm
    rw [norm_zero] at this
    exact this.eventually (gt_mem_nhds one_pos)
  obtain ⟨u, hu, hu1⟩ : ∃ u ∈ C, ‖windingNumber γ a b u‖ < 1 := by
    by_contra hne
    push Not at hne
    refine hub ?_
    rw [← Metric.cobounded_eq_cocompact] at hsmall
    refine (Bornology.isBounded_def.2 (mem_of_superset hsmall fun u hu huC ↦ ?_))
    exact absurd hu (not_lt.2 (hne u huC))
  rw [windingNumber_eq_of_isPreconnected h hcl hC hsub hu hz, hn, Complex.norm_intCast] at hu1
  have : n = 0 := by
    have : |n| < 1 := by exact_mod_cast hu1
    exact Int.abs_lt_one_iff.1 this
  simp [hn, this]

/-- A circle is a curve. -/
theorem isCurve_circleMap (c : ℂ) (R : ℝ) : IsCurve (circleMap c R) 0 (2 * Real.pi) :=
  ⟨(continuous_circleMap c R).continuousOn,
    (contDiff_circleMap c R).contDiffOn.piecewiseContDiffOn Real.two_pi_pos.le⟩

/-- Entry 63. The circle `t ↦ c + R e^{it}` winds once around each point of the open disc. -/
theorem windingNumber_circleMap {c z : ℂ} {R : ℝ} (hz : z ∈ ball c R) :
    windingNumber (circleMap c R) 0 (2 * Real.pi) z = 1 := by
  rw [windingNumber, contourIntegral_circleMap]
  simp only [one_div]
  rw [circleIntegral.integral_sub_inv_of_mem_ball hz, inv_mul_cancel₀ Complex.two_pi_I_ne_zero]

end Undergrad.Contour
