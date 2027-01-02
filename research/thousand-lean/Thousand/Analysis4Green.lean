import Thousand.ComplexPompeiu
import Thousand.Complex3HartogsRosenthal
import Undergrad.ComplexContour
import Mathlib.Geometry.Manifold.PartitionOfUnity
import Mathlib.MeasureTheory.Function.Jacobian

/-! # Green's theorem

The closed curve is arbitrary, and the plane is the complex plane. The Cauchy-Pompeiu formula writes a compactly supported
function as an area integral of Cauchy kernels; integrating this along the curve and exchanging the integrals, the winding number of
the curve appears as a weight. For the boundary of a region this weight is the indicator function of the region. -/

set_option autoImplicit false

open MeasureTheory Set Filter Topology Metric
open scoped ContDiff
open Undergrad.Contour Thousand.Pompeiu

namespace Thousand.Green

variable {γ : ℝ → ℂ} {a b : ℝ}

theorem volume_image (h : IsCurve γ a b) : volume (γ '' Icc a b) = 0 := by
  obtain ⟨s, -, -, hs⟩ := h.piecewise.exists_finset
  have h1 : volume (γ '' (s : Set ℝ)) = 0 := (s.finite_toSet.image γ).measure_zero _
  have h2 : volume (γ '' (Icc a b \ s)) = 0 := by
    have e : γ '' (Icc a b \ s) = (fun z : ℂ => γ z.re) '' {z : ℂ | z.re ∈ Icc a b \ s ∧ z.im = 0} := by
      ext w; constructor
      · rintro ⟨t, ht, rfl⟩; exact ⟨(t : ℂ), ⟨by simpa using ht, by simp⟩, by simp⟩
      · rintro ⟨z, hz, rfl⟩; exact ⟨z.re, hz.1, rfl⟩
    rw [e]
    refine addHaar_image_eq_zero_of_differentiableOn_of_addHaar_eq_zero volume ?_ ?_
    · intro z hz
      have := (hs z.re hz.1.1 hz.1.2).differentiableAt (by simp)
      exact (this.comp z Complex.reCLM.differentiableAt).differentiableWithinAt
    · refine measure_mono_null (t := (LinearMap.ker Complex.imLm : Set ℂ)) (fun z hz => hz.2) ?_
      refine Measure.addHaar_submodule volume _ fun h => ?_
      have : Complex.I ∈ LinearMap.ker Complex.imLm := h ▸ Submodule.mem_top
      simp at this
  refine measure_mono_null (fun w hw => ?_) (measure_union_null h1 h2)
  obtain ⟨t, ht, rfl⟩ := hw
  by_cases hts : t ∈ s
  · exact Or.inl ⟨t, hts, rfl⟩
  · exact Or.inr ⟨t, ⟨ht, hts⟩, rfl⟩

/-- A uniform bound for the integrals of Cauchy kernels. -/
theorem exists_kernel_bound {g : ℂ → ℂ} (hg : Continuous g) (hgc : HasCompactSupport g) (R : ℝ) :
    ∃ C, ∀ w : ℂ, ‖w‖ ≤ R → Integrable (fun ζ => g ζ / (ζ - w)) ∧ ∫ ζ, ‖g ζ / (ζ - w)‖ ≤ C := by
  obtain ⟨M, hM⟩ := hg.bounded_above_of_compact_support hgc
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM 0)
  obtain ⟨S, hS⟩ := hgc.isCompact.isBounded.exists_norm_le
  set B := ball (0 : ℂ) (S + R + 1)
  have hB : Integrable (B.indicator fun ζ : ℂ => M * ‖ζ‖⁻¹) volume :=
    (show IntegrableOn (fun ζ : ℂ => M * ‖ζ‖⁻¹) B volume from
      Integrable.const_mul (HartogsRosenthal.integrableOn_inv _) M).integrable_indicator measurableSet_ball
  refine ⟨∫ ζ, B.indicator (fun ζ : ℂ => M * ‖ζ‖⁻¹) ζ, fun w hw => ?_⟩
  have hle : ∀ ζ, ‖g ζ / (ζ - w)‖ ≤ B.indicator (fun ζ : ℂ => M * ‖ζ‖⁻¹) (ζ - w) := by
    intro ζ
    by_cases h : ζ ∈ tsupport g
    · have hm : ζ - w ∈ B := by
        rw [mem_ball_zero_iff]; linarith [norm_sub_le ζ w, hS ζ h]
      rw [indicator_of_mem hm, norm_div, div_eq_mul_inv]
      gcongr; exact hM ζ
    · rw [image_eq_zero_of_notMem_tsupport h]
      simpa using indicator_nonneg (fun _ _ => by positivity) _
  have hi := hB.comp_sub_right w
  have hint : Integrable (fun ζ => g ζ / (ζ - w)) :=
    hi.mono' (by have := hg.measurable; exact (by fun_prop : Measurable fun ζ => g ζ / (ζ - w)).aestronglyMeasurable) (ae_of_all _ hle)
  refine ⟨hint, (integral_mono hint.norm hi hle).trans_eq ?_⟩
  exact integral_sub_right_eq_self (μ := volume) (B.indicator fun ζ : ℂ => M * ‖ζ‖⁻¹) w

/-- Green's theorem with winding numbers, for a compactly supported function. -/
theorem contourIntegral_eq_aux (h : IsCurve γ a b) {f : ℂ → ℂ} (hf : ContDiff ℝ 1 f) (hc : HasCompactSupport f) :
    Integrable (fun ζ => dbar f ζ * windingNumber γ a b ζ) ∧
      contourIntegral f γ a b = Complex.I * ∫ ζ, dbar f ζ * windingNumber γ a b ζ := by
  have hg := continuous_dbar hf
  have hgc : HasCompactSupport (dbar f) := by
    refine HasCompactSupport.intro hc fun x hx => ?_
    have : fderiv ℝ f x = 0 := by
      by_contra h0
      exact hx (support_fderiv_subset ℝ (Function.mem_support.2 h0))
    simp [dbar, this]
  obtain ⟨R, hR⟩ := h.isCompact_image.isBounded.exists_norm_le
  obtain ⟨C, hC⟩ := exists_kernel_bound hg hgc R
  have hI := h.intervalIntegrable_deriv
  rw [intervalIntegrable_iff_integrableOn_Ioc_of_le h.le] at hI
  have hγ : AEStronglyMeasurable γ (volume.restrict (Ioc a b)) :=
    (h.continuousOn.mono Ioc_subset_Icc_self).aestronglyMeasurable measurableSet_Ioc
  have hmem : ∀ t ∈ Ioc a b, ‖γ t‖ ≤ R := fun t ht => hR _ (mem_image_of_mem _ (Ioc_subset_Icc_self ht))
  have hFm : AEStronglyMeasurable (fun p : ℝ × ℂ => deriv γ p.1 * (dbar f p.2 / (p.2 - γ p.1)))
      ((volume.restrict (Ioc a b)).prod volume) := by
    have m1 : AEMeasurable (fun p : ℝ × ℂ => deriv γ p.1) ((volume.restrict (Ioc a b)).prod volume) :=
      hI.aestronglyMeasurable.aemeasurable.comp_fst
    have m2 : AEMeasurable (fun p : ℝ × ℂ => γ p.1) ((volume.restrict (Ioc a b)).prod volume) := hγ.aemeasurable.comp_fst
    have m3 : Measurable (fun p : ℝ × ℂ => dbar f p.2) := hg.measurable.comp measurable_snd
    exact (m1.mul (m3.aemeasurable.div (measurable_snd.aemeasurable.sub m2))).aestronglyMeasurable
  have hF : Integrable (fun p : ℝ × ℂ => deriv γ p.1 * (dbar f p.2 / (p.2 - γ p.1)))
      ((volume.restrict (Ioc a b)).prod volume) := by
    rw [integrable_prod_iff]
    · refine ⟨?_, ?_⟩
      · filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht
        exact (hC _ (hmem t ht)).1.const_mul _
      · refine (hI.norm.mul_const C).mono' ?_ ?_
        · refine AEStronglyMeasurable.integral_prod_right' (f := fun p : ℝ × ℂ => ‖deriv γ p.1 * (dbar f p.2 / (p.2 - γ p.1))‖) ?_
          exact hFm.norm
        · filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht
          rw [Real.norm_of_nonneg (integral_nonneg fun _ => norm_nonneg _)]
          simp only [norm_mul]
          rw [integral_const_mul]
          exact mul_le_mul_of_nonneg_left (hC _ (hmem t ht)).2 (norm_nonneg _)
    · exact hFm
  have hpi : (2 * Real.pi : ℂ) ≠ 0 := by simp [Real.pi_ne_zero]
  have e1 : ∀ t, deriv γ t • f (γ t) = -(2 * Real.pi : ℂ)⁻¹ * ∫ ζ, deriv γ t * (dbar f ζ / (ζ - γ t)) := by
    intro t
    rw [integral_const_mul, integral_dbar hf hc, smul_eq_mul]; field_simp
  have e2 : ∀ ζ, ∫ t in Ioc a b, deriv γ t * (dbar f ζ / (ζ - γ t)) = -(2 * Real.pi * Complex.I) * (dbar f ζ * windingNumber γ a b ζ) := by
    intro ζ
    rw [windingNumber, contourIntegral, intervalIntegral.integral_of_le h.le]
    have : ∀ t, deriv γ t * (dbar f ζ / (ζ - γ t)) = -dbar f ζ * (deriv γ t • (1 / (γ t - ζ))) := by
      intro t; rw [← neg_sub (γ t) ζ, div_neg, smul_eq_mul]; ring
    simp only [this]
    rw [integral_const_mul]
    have := Complex.two_pi_I_ne_zero
    field_simp
  have hI2 : Integrable (fun ζ => dbar f ζ * windingNumber γ a b ζ) := by
    have := (hF.integral_prod_right.const_mul (-(2 * Real.pi * Complex.I))⁻¹)
    refine this.congr (ae_of_all _ fun ζ => ?_)
    simp only [e2]
    rw [inv_mul_cancel_left₀ (neg_ne_zero.2 Complex.two_pi_I_ne_zero)]
  refine ⟨hI2, ?_⟩
  rw [contourIntegral, intervalIntegral.integral_of_le h.le]
  simp only [e1]
  rw [integral_const_mul, integral_integral_swap hF]
  simp only [e2]
  rw [integral_const_mul]; field_simp

theorem exists_cutoff {K U : Set ℂ} (hK : IsCompact K) (hU : IsOpen U) (hKU : K ⊆ U) :
    ∃ χ : ℂ → ℝ, ContDiff ℝ ∞ χ ∧ HasCompactSupport χ ∧ tsupport χ ⊆ U ∧ ∀ z ∈ K, χ =ᶠ[𝓝 z] 1 := by
  obtain ⟨V, hV, hKV, hVU, hVc⟩ := exists_open_between_and_isCompact_closure hK hU hKU
  obtain ⟨W, hW, hKW, hWV, hWc⟩ := exists_open_between_and_isCompact_closure hK hV hKV
  obtain ⟨χ, h1, -, h3, h4⟩ := exists_contDiff_support_eq_eq_one_iff hV isClosed_closure hWV
  refine ⟨χ, h1, ?_, ?_, fun z hz => ?_⟩
  · rw [HasCompactSupport, tsupport, h3]; exact hVc
  · rw [tsupport, h3]; exact hVU
  · filter_upwards [hW.mem_nhds (hKW hz)] with w hw using (h4 w).1 (subset_closure hw)

/-- The region where the winding number is `1` is relatively closed and bounded. -/
theorem isCompact_region (h : IsCurve γ a b) (hcl : γ a = γ b) {D : Set ℂ}
    (hin : ∀ z ∉ γ '' Icc a b, z ∈ D → windingNumber γ a b z = 1)
    (hout : ∀ z ∉ γ '' Icc a b, z ∉ D → windingNumber γ a b z = 0) : IsCompact (D ∪ γ '' Icc a b) := by
  have hW := h.isCompact_image
  have hco : (D ∪ γ '' Icc a b)ᶜ = (γ '' Icc a b)ᶜ ∩ windingNumber γ a b ⁻¹' {1}ᶜ := by
    ext z
    simp only [mem_compl_iff, mem_union, mem_inter_iff, mem_preimage, mem_singleton_iff, not_or]
    refine ⟨fun hz => ⟨hz.2, ?_⟩, fun hz => ⟨fun hD => hz.2 (hin z hz.1 hD), hz.1⟩⟩
    rw [hout z hz.2 hz.1]; exact zero_ne_one
  refine Metric.isCompact_of_isClosed_isBounded ?_ ?_
  · rw [← isOpen_compl_iff, hco]
    exact (differentiableOn_windingNumber h).continuousOn.isOpen_inter_preimage hW.isClosed.isOpen_compl isOpen_compl_singleton
  · have hlim : Tendsto (windingNumber γ a b) (cocompact ℂ) (𝓝 0) := by
      have := (tendsto_cauchyTransform (f := fun _ ↦ 1) h continuousOn_const).const_mul ((2 * Real.pi * Complex.I : ℂ)⁻¹)
      rw [mul_zero] at this
      exact this
    have h1 := hlim.eventually (isOpen_compl_singleton.mem_nhds (show (0 : ℂ) ∈ ({1}ᶜ : Set ℂ) from zero_ne_one))
    have h2 : ∀ᶠ z in cocompact ℂ, z ∉ γ '' Icc a b := hW.compl_mem_cocompact
    obtain ⟨S, hS, hS'⟩ := mem_cocompact.1 (h1.and h2)
    refine hS.isBounded.subset fun z hz => ?_
    by_contra hzS
    have h3 := hS' hzS
    exact h3.1 (hin z h3.2 (hz.resolve_right h3.2))

/-- **Green's theorem for an arbitrary closed curve**: for a piecewise `C¹` closed curve `γ` and functions `P`, `Q` of class
`C¹` with compact support in the plane, `∮ P dx + Q dy = ∬ n(z) (∂Q/∂x - ∂P/∂y) dx dy`, where `n(z)` is the winding number of the curve
around `z`. -/
theorem green_winding (h : IsCurve γ a b) (hcl : γ a = γ b) {P Q : ℂ → ℝ} (hP : ContDiff ℝ 1 P) (hQ : ContDiff ℝ 1 Q)
    (hPc : HasCompactSupport P) (hQc : HasCompactSupport Q) :
    ∫ t in a..b, (P (γ t) * (deriv γ t).re + Q (γ t) * (deriv γ t).im) =
      ∫ z, (windingNumber γ a b z).re * (fderiv ℝ Q z 1 - fderiv ℝ P z Complex.I) := by
  set f : ℂ → ℂ := fun z => (P z : ℂ) - Complex.I * Q z with hfdef
  have hf : ContDiff ℝ 1 f := (Complex.ofRealCLM.contDiff.comp hP).sub (contDiff_const.mul (Complex.ofRealCLM.contDiff.comp hQ))
  have hfc : HasCompactSupport f := by
    refine HasCompactSupport.intro (hPc.isCompact.union hQc.isCompact) fun x hx => ?_
    rw [mem_union, not_or] at hx
    simp [hfdef, image_eq_zero_of_notMem_tsupport hx.1, image_eq_zero_of_notMem_tsupport hx.2]
  obtain ⟨hintg, key⟩ := contourIntegral_eq_aux h hf hfc
  have hdb : ∀ z, dbar f z = (fderiv ℝ P z 1 + fderiv ℝ Q z Complex.I : ℝ) +
      Complex.I * (fderiv ℝ P z Complex.I - fderiv ℝ Q z 1 : ℝ) := by
    intro z
    have hd : HasFDerivAt f (Complex.ofRealCLM.comp (fderiv ℝ P z) - Complex.I • Complex.ofRealCLM.comp (fderiv ℝ Q z)) z := by
      have k1 := Complex.ofRealCLM.hasFDerivAt.comp z ((hP.differentiable one_ne_zero) z).hasFDerivAt
      have k2 := Complex.ofRealCLM.hasFDerivAt.comp z ((hQ.differentiable one_ne_zero) z).hasFDerivAt
      exact k1.sub (k2.const_mul Complex.I)
    rw [dbar, hd.fderiv]
    simp only [_root_.sub_apply, _root_.smul_apply, ContinuousLinearMap.comp_apply, Complex.ofRealCLM_apply, smul_eq_mul]
    push_cast
    linear_combination (-(fderiv ℝ Q z Complex.I : ℂ)) * Complex.I_mul_I
  have hre : ∀ᵐ z, (windingNumber γ a b z).im = 0 := by
    have : ∀ᵐ z, z ∉ γ '' Icc a b := measure_eq_zero_iff_ae_notMem.1 (volume_image h)
    filter_upwards [this] with z hz
    obtain ⟨n, hn⟩ := exists_int_windingNumber h hcl hz
    rw [hn]; simp
  have hii : IntervalIntegrable (fun t => deriv γ t • f (γ t)) volume a b := h.intervalIntegrable hf.continuous.continuousOn
  have hL : (contourIntegral f γ a b).re = ∫ t in a..b, (P (γ t) * (deriv γ t).re + Q (γ t) * (deriv γ t).im) := by
    rw [contourIntegral, ← Complex.reCLM_apply, ← Complex.reCLM.intervalIntegral_comp_comm hii]
    refine intervalIntegral.integral_congr fun t _ => ?_
    simp [hfdef]; ring
  rw [← hL, key, Complex.I_mul_re, ← Complex.imCLM_apply, ← Complex.imCLM.integral_comp_comm hintg, ← integral_neg]
  refine integral_congr_ae ?_
  filter_upwards [hre] with z hz
  rw [Complex.imCLM_apply, Complex.mul_im, hz, hdb]
  simp; ring

/-- Q321237, **Green's theorem**: let `γ` be a piecewise `C¹` closed curve in the plane and `D` a set that `γ` bounds
with positive orientation, which means that `γ` winds once around the points of `D` and zero times around the points outside `D`,
points of the curve excepted. (By the Jordan curve theorem a simple closed curve, suitably oriented, bounds its interior in this
sense.) If `P` and `Q` are `C¹` on an open set that contains `D` and the curve, then
`∮ P dx + Q dy = ∬_D (∂Q/∂x - ∂P/∂y) dx dy`, and the integrand on the right is integrable on `D`. -/
theorem green (h : IsCurve γ a b) (hcl : γ a = γ b) {D U : Set ℂ}
    (hin : ∀ z ∉ γ '' Icc a b, z ∈ D → windingNumber γ a b z = 1)
    (hout : ∀ z ∉ γ '' Icc a b, z ∉ D → windingNumber γ a b z = 0)
    (hU : IsOpen U) (hDU : D ⊆ U) (hγU : γ '' Icc a b ⊆ U) {P Q : ℂ → ℝ} (hP : ContDiffOn ℝ 1 P U) (hQ : ContDiffOn ℝ 1 Q U) :
    IntegrableOn (fun z => fderiv ℝ Q z 1 - fderiv ℝ P z Complex.I) D ∧
    ∫ t in a..b, (P (γ t) * (deriv γ t).re + Q (γ t) * (deriv γ t).im) =
      ∫ z in D, (fderiv ℝ Q z 1 - fderiv ℝ P z Complex.I) := by
  have hK := isCompact_region h hcl hin hout
  have hKU : D ∪ γ '' Icc a b ⊆ U := union_subset hDU hγU
  obtain ⟨χ, hχ, hχc, hχs, hχ1⟩ := exists_cutoff hK hU hKU
  have hglob : ∀ {F : ℂ → ℝ}, ContDiffOn ℝ 1 F U → ContDiff ℝ 1 (fun z => χ z * F z) := by
    intro F hF
    refine contDiff_iff_contDiffAt.2 fun z => ?_
    by_cases hz : z ∈ tsupport χ
    · exact (hχ.of_le (by simp)).contDiffAt.mul (hF.contDiffAt (hU.mem_nhds (hχs hz)))
    · refine contDiffAt_const (c := (0 : ℝ)) |>.congr_of_eventuallyEq ?_
      filter_upwards [(isClosed_tsupport χ).isOpen_compl.mem_nhds hz] with w hw
      rw [image_eq_zero_of_notMem_tsupport hw, zero_mul]
  have hev : ∀ F : ℂ → ℝ, ∀ z ∈ D ∪ γ '' Icc a b, (fun w => χ w * F w) =ᶠ[𝓝 z] F := by
    intro F z hz
    filter_upwards [hχ1 z hz] with w hw
    rw [hw]; simp
  have key := green_winding h hcl (hglob hP) (hglob hQ) hχc.mul_right hχc.mul_right
  have hnull : ∀ᵐ z, z ∉ γ '' Icc a b := measure_eq_zero_iff_ae_notMem.1 (volume_image h)
  have hDae : D =ᵐ[volume] (D ∪ γ '' Icc a b : Set ℂ) := by
    filter_upwards [hnull] with z hz
    exact ⟨Or.inl, fun h => h.resolve_right hz⟩
  constructor
  · rw [integrableOn_congr_set_ae hDae]
    have c1 : ∀ {F : ℂ → ℝ}, ContDiffOn ℝ 1 F U → ∀ v, ContinuousOn (fun z => fderiv ℝ F z v) (D ∪ γ '' Icc a b) := fun hF v =>
      ((hF.continuousOn_fderiv_of_isOpen hU le_rfl).clm_apply continuousOn_const).mono hKU
    exact ((c1 hQ _).sub (c1 hP _)).integrableOn_compact hK
  calc _ = ∫ t in a..b, (χ (γ t) * P (γ t) * (deriv γ t).re + χ (γ t) * Q (γ t) * (deriv γ t).im) := by
        refine intervalIntegral.integral_congr fun t ht => ?_
        rw [uIcc_of_le h.le] at ht
        have hm : γ t ∈ D ∪ γ '' Icc a b := Or.inr (mem_image_of_mem _ ht)
        simp only [(hχ1 _ hm).self_of_nhds, Pi.one_apply, one_mul]
    _ = _ := key
    _ = ∫ z, (D ∪ γ '' Icc a b).indicator (fun z => fderiv ℝ Q z 1 - fderiv ℝ P z Complex.I) z := by
        refine integral_congr_ae ?_
        filter_upwards [hnull] with z hz
        by_cases hD : z ∈ D
        · have hm : z ∈ D ∪ γ '' Icc a b := Or.inl hD
          rw [indicator_of_mem hm, hin z hz hD, (hev P z hm).fderiv_eq, (hev Q z hm).fderiv_eq]; simp
        · rw [indicator_of_notMem (by simp only [mem_union, not_or]; exact ⟨hD, hz⟩), hout z hz hD]; simp
    _ = _ := by rw [integral_indicator hK.measurableSet, setIntegral_congr_set hDae]

/-- The unit circle bounds the unit disc in the sense of the theorem. -/
theorem green_disc {U : Set ℂ} (hU : IsOpen U) (hDU : closedBall 0 1 ⊆ U) {P Q : ℂ → ℝ} (hP : ContDiffOn ℝ 1 P U)
    (hQ : ContDiffOn ℝ 1 Q U) :
    ∫ t in (0 : ℝ)..2 * Real.pi, (P (circleMap 0 1 t) * (deriv (circleMap 0 1) t).re + Q (circleMap 0 1 t) * (deriv (circleMap 0 1) t).im) =
      ∫ z in ball 0 1, (fderiv ℝ Q z 1 - fderiv ℝ P z Complex.I) := by
  have hcl : circleMap 0 1 0 = circleMap 0 1 (2 * Real.pi) := by simpa using (periodic_circleMap 0 1 0).symm
  have himg : circleMap 0 1 '' Icc 0 (2 * Real.pi) ⊆ sphere 0 1 := by
    rintro _ ⟨t, -, rfl⟩; exact circleMap_mem_sphere 0 zero_le_one t
  have himg' : sphere (0 : ℂ) 1 ⊆ circleMap 0 1 '' Icc 0 (2 * Real.pi) := by
    intro z hz
    rw [← abs_one (α := ℝ), ← image_circleMap_Ioc 0 1] at hz
    exact image_mono Ioc_subset_Icc_self hz
  refine (green (isCurve_circleMap 0 1) hcl (fun z _ hz => windingNumber_circleMap hz) (fun z hz hz' => ?_) hU
    (ball_subset_closedBall.trans hDU) (himg.trans (sphere_subset_closedBall.trans hDU)) hP hQ).2
  have hz1 : z ∈ (closedBall (0 : ℂ) 1)ᶜ := fun h => by
    rcases (mem_closedBall.1 h).lt_or_eq with h | h
    · exact hz' h
    · exact hz (himg' h)
  refine windingNumber_eq_zero_of_unbounded (isCurve_circleMap 0 1) hcl (C := (closedBall (0 : ℂ) 1)ᶜ) ?_
    (fun w hw h => hw (sphere_subset_closedBall (himg h))) (fun hb => ?_) hz1
  · have e : (closedBall (0 : ℂ) 1)ᶜ = (fun p : ℝ × ℝ => (p.1 : ℂ) * Complex.exp (p.2 * Complex.I)) '' (Ioi 1 ×ˢ univ) := by
      ext w
      simp only [mem_compl_iff, mem_closedBall_zero_iff, not_le, mem_image, mem_prod, mem_Ioi, mem_univ, and_true, Prod.exists]
      constructor
      · intro hw; exact ⟨‖w‖, w.arg, hw, Complex.norm_mul_exp_arg_mul_I w⟩
      · rintro ⟨r, θ, hr, rfl⟩
        rw [norm_mul, Complex.norm_exp_ofReal_mul_I, mul_one, Complex.norm_real, Real.norm_eq_abs]
        exact hr.trans_le (le_abs_self r)
    rw [e]
    exact (isPreconnected_Ioi.prod isPreconnected_univ).image _ (by fun_prop)
  · have := hb.union (isBounded_closedBall (x := (0 : ℂ)) (r := 1))
    rw [compl_union_self] at this
    exact NormedSpace.unbounded_univ ℝ ℂ this

end Thousand.Green
