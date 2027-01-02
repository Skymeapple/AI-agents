import Thousand.Complex2Sokhotski

/-!
# The Sokhotski–Plemelj theorem for closed curves
-/

set_option autoImplicit false

open Filter Topology Set MeasureTheory
open Undergrad.Contour Undergrad.Residue

namespace Thousand.Sokhotski

/-- A regular simple closed `C¹` curve, given by a parametrization of period `T`. -/
structure SimpleClosedCurve (γ : ℝ → ℂ) (T : ℝ) : Prop where
  pos : 0 < T
  contDiff : ContDiff ℝ 1 γ
  periodic : Function.Periodic γ T
  regular : ∀ t, deriv γ t ≠ 0
  simple : ∀ s t, γ s = γ t → ∃ n : ℤ, t = s + n * T

/-- The Cauchy type integral `(2πi)⁻¹ ∫_C φ ζ / (ζ - z) dζ`. -/
noncomputable def cauchyIntegral (φ : ℂ → ℂ) (γ : ℝ → ℂ) (T : ℝ) (z : ℂ) : ℂ :=
  (2 * Real.pi * Complex.I)⁻¹ * contourIntegral (fun w => φ w / (w - z)) γ 0 T

/-- The same integral over the part `|ζ - z| > ε` of the curve; its limit as `ε → 0+` is the Cauchy principal
value. -/
noncomputable def truncatedCauchyIntegral (φ : ℂ → ℂ) (γ : ℝ → ℂ) (T : ℝ) (z : ℂ) (ε : ℝ) : ℂ :=
  (2 * Real.pi * Complex.I)⁻¹ *
    contourIntegral (fun w => if ε < ‖w - z‖ then φ w / (w - z) else 0) γ 0 T

variable {γ : ℝ → ℂ} {T : ℝ} {φ : ℂ → ℂ} {U : Set ℂ}

theorem contourIntegral_shift {f : ℂ → ℂ} (hγ : Function.Periodic γ T) (t₀ : ℝ) :
    contourIntegral f (fun t => γ (t + t₀)) (-(T / 2)) (T / 2) = contourIntegral f γ 0 T := by
  have hd : Function.Periodic (deriv γ) T := fun t => by
    have : (fun s => γ (s + T)) = γ := funext hγ
    rw [← deriv_comp_add_const, this]
  have hp : Function.Periodic (fun t => deriv γ t • f (γ t)) T := fun t => by
    simp only [hd t, hγ t]
  simp only [contourIntegral, deriv_comp_add_const]
  rw [intervalIntegral.integral_comp_add_right (fun t => deriv γ t • f (γ t)),
    show T / 2 + t₀ = -(T / 2) + t₀ + T by ring, hp.intervalIntegral_add_eq _ 0, zero_add]

theorem range_eq (hγ : Function.Periodic γ T) (hT : 0 < T) (t₀ : ℝ) :
    range γ = (fun t => γ (t + t₀)) '' Icc (-(T / 2)) (T / 2) := by
  apply subset_antisymm
  · rintro _ ⟨t, rfl⟩
    obtain ⟨y, hy, h⟩ := hγ.exists_mem_Ico hT t (-(T / 2) + t₀)
    exact ⟨y - t₀, ⟨by linarith [hy.1], by linarith [hy.2]⟩, by simp [h]⟩
  · rintro _ ⟨t, -, rfl⟩; exact ⟨_, rfl⟩

/-- The local analysis at the point `γ t₀`: for small `s > 0` the points at distance `s` on the left and on the
right of the curve have winding numbers `1` and `0`, and the truncated winding integral tends to `1/2`. -/
theorem local_analysis (hγ : SimpleClosedCurve γ T)
    (hor : ∀ z ∉ range γ, windingNumber γ 0 T z = 0 ∨ windingNumber γ 0 T z = 1) (t₀ : ℝ) :
    Tendsto (truncatedCauchyIntegral 1 γ T (γ t₀)) (𝓝[>] 0) (𝓝 (1 / 2)) ∧
    γ t₀ ∈ closure {z | z ∉ range γ ∧ windingNumber γ 0 T z = 1} ∧
    γ t₀ ∈ closure {z | z ∉ range γ ∧ windingNumber γ 0 T z = 0} := by
  have hT := hγ.pos
  have hpi : (2 * Real.pi * Complex.I) ≠ 0 := Complex.two_pi_I_ne_zero
  set g : ℝ → ℂ := fun t => γ (t + t₀) - γ t₀ with hg
  set d := deriv γ t₀ with hd
  have hd0 : d ≠ 0 := hγ.regular t₀
  have hdp : 0 < ‖d‖ := norm_pos_iff.2 hd0
  have hcont : Continuous γ := hγ.contDiff.continuous
  have hcont' : Continuous (deriv γ) := hγ.contDiff.continuous_deriv le_rfl
  have hgc : Continuous g := by fun_prop
  have hg0 : g 0 = 0 := by simp [hg]
  have hgd : HasDerivAt g d 0 := by
    have h1 : HasDerivAt γ d (0 + t₀) := by
      rw [zero_add]; exact ((hγ.contDiff.differentiable one_ne_zero) t₀).hasDerivAt
    exact (h1.comp_add_const 0 t₀).sub_const _
  have hne : ∀ t ∈ Icc (-(T / 2)) (T / 2), t ≠ 0 → g t ≠ 0 := by
    intro t ht ht0 h
    obtain ⟨n, hn⟩ := hγ.simple t₀ (t + t₀) (sub_eq_zero.1 h).symm
    have hn' : t = n * T := by linarith
    have hn0 : n ≠ 0 := by rintro rfl; simp at hn'; exact ht0 hn'
    have h1 : (1 : ℝ) ≤ |(n : ℝ)| := by exact_mod_cast Int.one_le_abs hn0
    have h2 : |t| ≤ T / 2 := abs_le.2 ht
    rw [hn', abs_mul, abs_of_pos hT] at h2
    nlinarith
  have ha : -(T / 2) < 0 := by linarith
  have hb : 0 < T / 2 := by linarith
  set z : ℝ → ℝ → ℂ := fun σ s => γ t₀ + σ * s * d * Complex.I with hz
  -- points on the normal are not on the curve
  have hoff (σ : ℝ) (hσ : |σ| = 1) : ∀ᶠ s in 𝓝[>] (0 : ℝ), z σ s ∉ range γ := by
    obtain ⟨c, hc, s₀, hs₀, hlow⟩ := exists_lower ha hb hgc hg0 hgd hd0 hne hσ
    filter_upwards [Ioo_mem_nhdsGT hs₀] with s hs
    rw [range_eq hγ.periodic hT t₀]
    rintro ⟨t, ht, h⟩
    have h1 := (hlow t ht).2 s hs.1 hs.2
    have h2 : g t - σ * s * d * Complex.I = 0 := by
      simp only [hz] at h; simp only [hg, h]; ring
    rw [h2, norm_zero] at h1
    have : 0 < c * (|t| + s) := by have := hs.1; positivity
    linarith
  -- the basic limit
  have hmain (σ : ℝ) (hσ : |σ| = 1) : Tendsto (fun s => windingNumber γ 0 T (z σ s) -
      truncatedCauchyIntegral 1 γ T (γ t₀) (s * ‖d‖)) (𝓝[>] 0) (𝓝 (σ / 2)) := by
    have h1 := (tendsto_kernel (G := fun t => deriv γ (t + t₀)) ha hb hgc (by fun_prop) hg0 hgd hd0 hne
      hσ).const_mul (2 * Real.pi * Complex.I)⁻¹
    have e : (2 * Real.pi * Complex.I)⁻¹ * (Real.pi * σ * Complex.I * (deriv γ (0 + t₀) / d)) = σ / 2 := by
      rw [zero_add, div_self hd0]
      have : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
      have := Complex.I_ne_zero
      field_simp
    rw [e] at h1
    refine h1.congr' ?_
    filter_upwards [hoff σ hσ, self_mem_nhdsWithin] with s hs hs0
    have hs0 : 0 < s := hs0
    rw [windingNumber, truncatedCauchyIntegral, ← mul_sub, ← contourIntegral_shift hγ.periodic t₀,
      ← contourIntegral_shift hγ.periodic t₀]
    congr 1
    simp only [contourIntegral, deriv_comp_add_const, smul_eq_mul]
    have hzne (t : ℝ) : γ (t + t₀) - z σ s ≠ 0 := fun h => hs ⟨_, sub_eq_zero.1 h⟩
    rw [← intervalIntegral.integral_sub]
    · refine intervalIntegral.integral_congr fun t _ => ?_
      simp only [D, hg, hz, Pi.one_apply, mul_ite, mul_zero, mul_one_div]
      congr 2; ring
    · refine Continuous.intervalIntegrable ?_ _ _
      have h1 : Continuous fun t => deriv γ (t + t₀) := by fun_prop
      have h2 : Continuous fun t => γ (t + t₀) - z σ s := by fun_prop
      have h3 := (continuous_const (y := (1 : ℂ))).div h2 hzne
      exact h1.mul h3
    · have hsd : 0 < s * ‖d‖ := by positivity
      obtain ⟨M, hM⟩ := (isCompact_Icc (a := -(T / 2)) (b := T / 2)).exists_bound_of_continuousOn
        (f := fun t => deriv γ (t + t₀)) (by fun_prop)
      rw [intervalIntegrable_iff_integrableOn_Ioc_of_le (by linarith)]
      refine (integrable_const (μ := volume.restrict (Ioc (-(T / 2)) (T / 2))) (M * (s * ‖d‖)⁻¹)).mono' ?_ ?_
      · refine Measurable.aestronglyMeasurable ?_
        have h1 := hcont.measurable; have h2 := hcont'.measurable
        refine Measurable.mul (by fun_prop) (Measurable.ite ?_ (by simp only [Pi.one_apply]; fun_prop)
          measurable_const)
        exact measurableSet_lt measurable_const (by fun_prop)
      · filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht
        have h1 := hM t (Ioc_subset_Icc_self ht)
        have h2 : 0 ≤ M := (norm_nonneg _).trans h1
        rw [norm_mul]
        gcongr
        split_ifs with h3
        · rw [Pi.one_apply, one_div, norm_inv]; gcongr
        · simp; positivity
  have hp := hmain 1 (by simp)
  have hm := hmain (-1) (by simp)
  have hev : ∀ᶠ s in 𝓝[>] (0 : ℝ), windingNumber γ 0 T (z 1 s) = 1 ∧ windingNumber γ 0 T (z (-1) s) = 0 := by
    have h1 := hp.sub hm
    have e : ((1 : ℝ) : ℂ) / 2 - ((-1 : ℝ) : ℂ) / 2 = 1 := by push_cast; ring
    rw [e] at h1
    filter_upwards [hoff 1 (by simp), hoff (-1) (by simp), h1.eventually (Metric.ball_mem_nhds _ one_pos)]
      with s h2 h3 h4
    rw [dist_eq_norm] at h4
    rcases hor _ h2 with h5 | h5 <;> rcases hor _ h3 with h6 | h6 <;> rw [h5, h6] at h4
    · ring_nf at h4; norm_num at h4
    · ring_nf at h4; norm_num at h4
    · exact ⟨h5, h6⟩
    · ring_nf at h4; norm_num at h4
  have hscale : Tendsto (fun ε : ℝ => ε / ‖d‖) (𝓝[>] 0) (𝓝[>] 0) := by
    refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
    · have : Tendsto (fun ε : ℝ => ε / ‖d‖) (𝓝 0) (𝓝 (0 / ‖d‖)) := tendsto_id.div_const _
      rw [zero_div] at this; exact this.mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with ε hε
      exact div_pos hε hdp
  have hzlim (σ : ℝ) : Tendsto (z σ) (𝓝[>] 0) (𝓝 (γ t₀)) := by
    have : Continuous (z σ) := by fun_prop
    have h := this.tendsto 0
    simp only [hz, Complex.ofReal_zero, mul_zero, zero_mul, add_zero] at h
    exact h.mono_left nhdsWithin_le_nhds
  refine ⟨?_, ?_, ?_⟩
  · have h1 : Tendsto (fun s => truncatedCauchyIntegral 1 γ T (γ t₀) (s * ‖d‖)) (𝓝[>] 0) (𝓝 (1 / 2)) := by
      have h2 := (tendsto_const_nhds (x := (1 : ℂ))).sub hp
      have e : (1 : ℂ) - ((1 : ℝ) : ℂ) / 2 = 1 / 2 := by push_cast; ring
      rw [e] at h2
      refine h2.congr' ?_
      filter_upwards [hev] with s hs
      rw [hs.1]; ring
    refine (h1.comp hscale).congr fun ε => ?_
    simp [div_mul_cancel₀ _ hdp.ne']
  · refine mem_closure_of_tendsto (hzlim 1) ?_
    filter_upwards [hev, hoff 1 (by simp)] with s h1 h2 using ⟨h2, h1.1⟩
  · refine mem_closure_of_tendsto (hzlim (-1)) ?_
    filter_upwards [hev, hoff (-1) (by simp)] with s h1 h2 using ⟨h2, h1.2⟩

theorem isCurve (hγ : SimpleClosedCurve γ T) : IsCurve γ 0 T :=
  ⟨hγ.contDiff.continuous.continuousOn, hγ.contDiff.contDiffOn.piecewiseContDiffOn hγ.pos.le⟩

theorem image_eq (hγ : SimpleClosedCurve γ T) : γ '' Icc 0 T = range γ := by
  refine subset_antisymm (image_subset_range _ _) ?_
  rintro _ ⟨t, rfl⟩
  obtain ⟨y, hy, h⟩ := hγ.periodic.exists_mem_Ico₀ hγ.pos t
  exact ⟨y, Ico_subset_Icc_self hy, h.symm⟩

/-- Q1543149, **Sokhotski–Plemelj theorem** (Plemelj formulas): let `C` be a regular simple closed `C¹`
curve, positively oriented, that is, with winding number `1` around the points inside and `0` around the
points outside, and let `φ` be analytic on `C` (on an open set `U` containing `C`). Let
`F z = (2πi)⁻¹ ∫_C φ ζ / (ζ - z) dζ` for `z` not on `C`. Then for every `z₀` on `C` the principal value
`P = (2πi)⁻¹ p.v. ∫_C φ ζ / (ζ - z₀) dζ` exists, and
`F z → P + φ z₀ / 2` as `z → z₀` from the inside, `F z → P - φ z₀ / 2` as `z → z₀` from the outside. The point
`z₀` is adherent to both sides, so that both limits are meaningful. -/
theorem sokhotski_plemelj (hγ : SimpleClosedCurve γ T)
    (hor : ∀ z ∉ range γ, windingNumber γ 0 T z = 0 ∨ windingNumber γ 0 T z = 1)
    (hU : IsOpen U) (hγU : range γ ⊆ U) (hφ : DifferentiableOn ℂ φ U) {z₀ : ℂ} (hz₀ : z₀ ∈ range γ) :
    ∃ P : ℂ, Tendsto (truncatedCauchyIntegral φ γ T z₀) (𝓝[>] 0) (𝓝 P) ∧
      Tendsto (cauchyIntegral φ γ T) (𝓝[{z | z ∉ range γ ∧ windingNumber γ 0 T z = 1}] z₀)
        (𝓝 (P + φ z₀ / 2)) ∧
      Tendsto (cauchyIntegral φ γ T) (𝓝[{z | z ∉ range γ ∧ windingNumber γ 0 T z = 0}] z₀)
        (𝓝 (P - φ z₀ / 2)) ∧
      z₀ ∈ closure {z | z ∉ range γ ∧ windingNumber γ 0 T z = 1} ∧
      z₀ ∈ closure {z | z ∉ range γ ∧ windingNumber γ 0 T z = 0} := by
  obtain ⟨t₀, rfl⟩ := hz₀
  obtain ⟨h1, hin, hout⟩ := local_analysis hγ hor t₀
  have hpi : (2 * Real.pi * Complex.I) ≠ 0 := Complex.two_pi_I_ne_zero
  have hcont : Continuous γ := hγ.contDiff.continuous
  have hcont' : Continuous (deriv γ) := hγ.contDiff.continuous_deriv le_rfl
  have hcurve := isCurve hγ
  have him := image_eq hγ
  have hz₀U : γ t₀ ∈ U := hγU ⟨t₀, rfl⟩
  have hds : ContinuousOn (dslope φ (γ t₀)) U :=
    ((Complex.differentiableOn_dslope (hU.mem_nhds hz₀U)).2 hφ).continuousOn
  set J : ℂ → ℂ := fun z => contourIntegral (dslope φ z) γ 0 T with hJ
  have hJc : ContinuousAt J (γ t₀) :=
    ((differentiableOn_dslope_integral hU hφ hcurve (him ▸ hγU)).continuousOn).continuousAt
      (hU.mem_nhds hz₀U)
  have hds' : Continuous fun t => dslope φ (γ t₀) (γ t) :=
    hds.comp_continuous hcont fun t => hγU ⟨t, rfl⟩
  -- the integral of the difference quotient over the truncated curve
  have h2 : Tendsto (fun ε : ℝ => contourIntegral
      (fun w => if ε < ‖w - γ t₀‖ then dslope φ (γ t₀) w else 0) γ 0 T) (𝓝[>] 0) (𝓝 (J (γ t₀))) := by
    simp only [hJ, contourIntegral, smul_eq_mul]
    refine intervalIntegral.tendsto_integral_filter_of_dominated_convergence
      (fun t => ‖deriv γ t * dslope φ (γ t₀) (γ t)‖) ?_ ?_ ?_ ?_
    · refine Eventually.of_forall fun ε => Measurable.aestronglyMeasurable ?_
      have h1 := hcont.measurable; have h2 := hcont'.measurable; have h3 := hds'.measurable
      refine Measurable.mul (by fun_prop) (Measurable.ite ?_ h3 measurable_const)
      exact measurableSet_lt measurable_const (by fun_prop)
    · refine Eventually.of_forall fun ε => ae_of_all _ fun t _ => ?_
      rw [norm_mul, norm_mul]
      gcongr
      split_ifs <;> simp
    · exact (hcont'.mul hds').norm.intervalIntegrable _ _
    · have hae : ∀ᵐ t : ℝ, t ∉ range fun n : ℤ => t₀ + n * T := (countable_range _).ae_notMem volume
      filter_upwards [hae] with t ht _
      have hne : γ t - γ t₀ ≠ 0 := fun h => by
        obtain ⟨n, hn⟩ := hγ.simple t₀ t (sub_eq_zero.1 h).symm
        exact ht ⟨n, hn.symm⟩
      refine tendsto_const_nhds.congr' ?_
      filter_upwards [Ioo_mem_nhdsGT (norm_pos_iff.2 hne)] with ε hε
      rw [if_pos hε.2]
  have hP : Tendsto (truncatedCauchyIntegral φ γ T (γ t₀)) (𝓝[>] 0)
      (𝓝 ((2 * Real.pi * Complex.I)⁻¹ * J (γ t₀) + φ (γ t₀) * (1 / 2))) := by
    refine ((h2.const_mul _).add (h1.const_mul (φ (γ t₀)))).congr' ?_
    filter_upwards [self_mem_nhdsWithin] with ε hε
    have hε : 0 < ε := hε
    rw [truncatedCauchyIntegral, truncatedCauchyIntegral, mul_left_comm, ← mul_add]
    congr 1
    simp only [contourIntegral, smul_eq_mul]
    rw [← intervalIntegral.integral_const_mul, ← intervalIntegral.integral_add]
    · refine intervalIntegral.integral_congr fun t _ => ?_
      simp only [Pi.one_apply]
      split_ifs with h
      · have hne : γ t - γ t₀ ≠ 0 := norm_pos_iff.1 (hε.trans h)
        have h3 := sub_smul_dslope φ (γ t₀) (γ t)
        rw [smul_eq_mul] at h3
        field_simp
        linear_combination (deriv γ t) * h3
      · simp
    all_goals
      obtain ⟨M, hM⟩ := (isCompact_Icc (a := (0 : ℝ)) (b := T)).exists_bound_of_continuousOn
        hcont'.continuousOn
      obtain ⟨M', hM'⟩ := (isCompact_Icc (a := (0 : ℝ)) (b := T)).exists_bound_of_continuousOn
        hds'.continuousOn
      have hT := hγ.pos
      have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM 0 ⟨le_rfl, hT.le⟩)
      have hM0' : 0 ≤ M' := (norm_nonneg _).trans (hM' 0 ⟨le_rfl, hT.le⟩)
      have m1 := hcont.measurable; have m2 := hcont'.measurable; have m3 := hds'.measurable
      rw [intervalIntegrable_iff_integrableOn_Ioc_of_le hT.le]
    · refine (integrable_const (μ := volume.restrict (Ioc 0 T)) (M * M')).mono' ?_ ?_
      · refine Measurable.aestronglyMeasurable (Measurable.mul (by fun_prop)
          (Measurable.ite ?_ m3 measurable_const))
        exact measurableSet_lt measurable_const (by fun_prop)
      · filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht
        rw [norm_mul]
        refine mul_le_mul (hM t (Ioc_subset_Icc_self ht)) ?_ (norm_nonneg _) hM0
        split_ifs
        · exact hM' t (Ioc_subset_Icc_self ht)
        · simpa using hM0'
    · refine Integrable.const_mul (μ := volume.restrict (Ioc 0 T)) ?_ _
      refine (integrable_const (μ := volume.restrict (Ioc 0 T)) (M * ε⁻¹)).mono' ?_ ?_
      · refine Measurable.aestronglyMeasurable (Measurable.mul (by fun_prop)
          (Measurable.ite ?_ (by simp only [Pi.one_apply]; fun_prop) measurable_const))
        exact measurableSet_lt measurable_const (by fun_prop)
      · filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht
        rw [norm_mul]
        refine mul_le_mul (hM t (Ioc_subset_Icc_self ht)) ?_ (norm_nonneg _) hM0
        split_ifs with h3
        · rw [Pi.one_apply, one_div, norm_inv]; gcongr
        · simp; positivity
  have hF (n : ℂ) : Tendsto (cauchyIntegral φ γ T)
      (𝓝[{z | z ∉ range γ ∧ windingNumber γ 0 T z = n}] (γ t₀))
      (𝓝 ((2 * Real.pi * Complex.I)⁻¹ * J (γ t₀) + n * φ (γ t₀))) := by
    have h3 := ((hJc.const_mul (2 * Real.pi * Complex.I)⁻¹).add
      (((hφ.continuousOn).continuousAt (hU.mem_nhds hz₀U)).const_mul n)).mono_left
        (nhdsWithin_le_nhds (s := {z | z ∉ range γ ∧ windingNumber γ 0 T z = n}))
    refine h3.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with z hz
    have h4 := contourIntegral_dslope hφ.continuousOn hcurve (him ▸ hγU) (z := z) (him ▸ hz.1)
    rw [hz.2] at h4
    show (2 * Real.pi * Complex.I)⁻¹ * J z + n * φ z = _
    rw [hJ]; simp only
    rw [h4, cauchyIntegral]
    field_simp
    ring
  refine ⟨_, hP, ?_, ?_, hin, hout⟩
  · convert hF 1 using 2; ring
  · convert hF 0 using 2; ring

/-- The unit circle satisfies the conditions of `sokhotski_plemelj`. -/
theorem circle_example : SimpleClosedCurve (circleMap 0 1) (2 * Real.pi) where
  pos := Real.two_pi_pos
  contDiff := contDiff_circleMap 0 1
  periodic := periodic_circleMap 0 1
  regular := fun t => by simp [deriv_circleMap]
  simple := fun s t h => by
    obtain ⟨n, hn⟩ := (circleMap_eq_circleMap_iff 0 one_ne_zero).1 h.symm
    refine ⟨n, ?_⟩
    have h1 : ((t : ℂ) : ℂ) * Complex.I = ((s + n * (2 * Real.pi) : ℝ) : ℂ) * Complex.I := by
      rw [hn]; push_cast; ring
    exact_mod_cast mul_right_cancel₀ Complex.I_ne_zero h1

theorem circle_example_orientation : ∀ z ∉ range (circleMap 0 1),
    windingNumber (circleMap 0 1) 0 (2 * Real.pi) z = 0 ∨
      windingNumber (circleMap 0 1) 0 (2 * Real.pi) z = 1 := by
  intro z hz
  rw [range_circleMap, abs_one, mem_sphere_zero_iff_norm] at hz
  rcases lt_or_gt_of_ne hz with h | h
  · exact Or.inr (windingNumber_circleMap (by simpa using h))
  · left
    rw [windingNumber, contourIntegral_circleMap]
    have hd : DifferentiableOn ℂ (fun w : ℂ => 1 / (w - z)) (Metric.closedBall 0 1) := by
      intro w hw
      have hne : w - z ≠ 0 := fun h0 => by
        rw [sub_eq_zero.1 h0] at hw
        rw [mem_closedBall_zero_iff] at hw; linarith
      have h1 : DifferentiableAt ℂ (fun w : ℂ => w - z) w := by fun_prop
      exact ((differentiableAt_const (1 : ℂ)).div h1 hne).differentiableWithinAt
    have := (hd.diffContOnCl_ball subset_rfl).circleIntegral_eq_zero zero_le_one
    rw [this, mul_zero]

end Thousand.Sokhotski
