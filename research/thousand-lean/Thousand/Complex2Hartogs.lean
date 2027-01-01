import Mathlib.Analysis.Complex.Liouville
import Mathlib.Analysis.Calculus.ContDiff.FiniteDimension
import Mathlib.Analysis.Calculus.FDeriv.Measurable
import Mathlib.Analysis.Calculus.ParametricIntervalIntegral
import Mathlib.Analysis.Analytic.Uniqueness

/-!
# Holomorphic functions of several variables

Tools for Hartogs's extension theorem: functions that are complex differentiable on an open subset of a finite
dimensional complex space are infinitely differentiable, and the identity theorem holds for them. Both facts are reduced
to functions of one variable by restriction to complex lines.
-/

set_option autoImplicit false

open Filter Topology Set Metric Complex MeasureTheory
open scoped Real

namespace Thousand.SeveralVariables

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E]

theorem hasDerivAt_line (p v : E) (t : ℂ) : HasDerivAt (fun t : ℂ => p + t • v) v t := by
  simpa using ((hasDerivAt_id t).smul_const v).const_add p

theorem differentiableOn_line {D : E → ℂ} {W : Set E} (hW : IsOpen W) (hD : DifferentiableOn ℂ D W) (p v : E) :
    DifferentiableOn ℂ (fun t : ℂ => D (p + t • v)) {t | p + t • v ∈ W} := fun t ht =>
  ((hD.differentiableAt (hW.mem_nhds ht)).comp t (hasDerivAt_line p v t).differentiableAt).differentiableWithinAt

theorem hasDerivAt_comp_line {f : E → ℂ} {L : E →L[ℂ] ℂ} {z : E} (h : HasFDerivAt f L z) (v : E) :
    HasDerivAt (fun t : ℂ => f (z + t • v)) (L v) 0 := by
  have h2 : HasFDerivAt f L ((fun t : ℂ => z + t • v) 0) := by simpa only [zero_smul, add_zero] using h
  have h3 := HasFDerivAt.comp_hasDerivAt (𝕜 := ℂ) (x := (0 : ℂ)) (f := fun t : ℂ => z + t • v) (l := f) h2
    (hasDerivAt_line z v 0)
  exact h3

/-- The identity theorem. -/
theorem eqOn_zero {D : E → ℂ} {W : Set E} (hW : IsOpen W) (hWc : IsPreconnected W) (hD : DifferentiableOn ℂ D W) {p : E}
    (hp : p ∈ W) (h : D =ᶠ[𝓝 p] 0) : EqOn D 0 W := by
  set A : Set E := {q | D =ᶠ[𝓝 q] 0} with hA
  have hAo : IsOpen A := isOpen_iff_mem_nhds.2 fun q hq => hq.eventuallyEq_nhds
  have hsub : W ⊆ A := by
    refine hWc.subset_of_closure_inter_subset hAo ⟨p, hp, h⟩ ?_
    rintro x ⟨hxA, hxW⟩
    obtain ⟨r, hr, hball⟩ := Metric.isOpen_iff.1 hW x hxW
    obtain ⟨q, hqA, hqx⟩ := Metric.mem_closure_iff.1 hxA r hr
    rw [dist_comm] at hqx
    have hzero : EqOn D 0 (ball x r) := by
      intro y hy
      set T : Set ℂ := {t | q + t • (y - q) ∈ ball x r} with hT
      have hlc : Continuous fun t : ℂ => q + t • (y - q) := by fun_prop
      have hTo : IsOpen T := isOpen_ball.preimage hlc
      have hTc : Convex ℝ T := by
        intro s hs t ht a b ha hb hab
        have h1 := (convex_ball x r) hs ht ha hb hab
        have h2 : q + (a • s + b • t) • (y - q) = a • (q + s • (y - q)) + b • (q + t • (y - q)) := by
          have h3 : a • q + b • q = q := by rw [← add_smul, hab, one_smul]
          rw [smul_add, smul_add, add_smul, smul_assoc, smul_assoc]
          calc _ = (a • q + b • q) + (a • s • (y - q) + b • t • (y - q)) := by rw [h3]
            _ = _ := by abel
        rw [← h2] at h1; exact h1
      have hdiff : DifferentiableOn ℂ (fun t : ℂ => D (q + t • (y - q))) T :=
        differentiableOn_line isOpen_ball (hD.mono hball) q (y - q)
      have h0 : (fun t : ℂ => D (q + t • (y - q))) =ᶠ[𝓝 0] 0 := by
        have h1 : Tendsto (fun t : ℂ => q + t • (y - q)) (𝓝 0) (𝓝 q) := by
          have := hlc.tendsto 0; simpa using this
        exact h1.eventually hqA
      have h1 := (hdiff.analyticOnNhd hTo).eqOn_zero_of_preconnected_of_eventuallyEq_zero hTc.isPreconnected
        (z₀ := 0) (by simpa [hT] using hqx) h0
      have h2 := h1 (x := 1) (by simpa [hT] using hy)
      simpa using h2
    exact hzero.eventuallyEq_of_mem (ball_mem_nhds x hr)
  exact fun x hx => (hsub hx).eq_of_nhds

section Smooth
variable [FiniteDimensional ℂ E]

theorem norm_fderiv_le {f : E → ℂ} {W : Set E} (hW : IsOpen W) (hf : DifferentiableOn ℂ f W) {z : E} {ρ M : ℝ}
    (hρ : 0 < ρ) (hz : closedBall z ρ ⊆ W) (hM : ∀ w ∈ closedBall z ρ, ‖f w‖ ≤ M) : ‖fderiv ℂ f z‖ ≤ M / ρ := by
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM z (mem_closedBall_self hρ.le))
  refine ContinuousLinearMap.opNorm_le_bound _ (by positivity) fun v => ?_
  rcases eq_or_ne v 0 with rfl | hv
  · simp
  have hv0 : 0 < ‖v‖ := norm_pos_iff.2 hv
  have hmem (t : ℂ) (ht : t ∈ closedBall (0 : ℂ) (ρ / ‖v‖)) : z + t • v ∈ closedBall z ρ := by
    rw [mem_closedBall_zero_iff, le_div_iff₀ hv0] at ht
    rwa [mem_closedBall, dist_eq_norm, add_sub_cancel_left, norm_smul]
  have hzW : z ∈ W := hz (mem_closedBall_self hρ.le)
  have h1 : HasDerivAt (fun t : ℂ => f (z + t • v)) (fderiv ℂ f z v) 0 :=
    hasDerivAt_comp_line (hf.differentiableAt (hW.mem_nhds hzW)).hasFDerivAt v
  have h3 : DiffContOnCl ℂ (fun t : ℂ => f (z + t • v)) (ball 0 (ρ / ‖v‖)) := by
    refine DifferentiableOn.diffContOnCl ?_
    rw [closure_ball _ (by positivity)]
    exact (differentiableOn_line hW hf z v).mono fun t ht => hz (hmem t ht)
  have h4 := norm_deriv_le_of_forall_mem_sphere_norm_le (by positivity) h3 fun t ht =>
    hM _ (hmem t (sphere_subset_closedBall ht))
  rw [h1.deriv] at h4
  refine h4.trans (le_of_eq ?_)
  field_simp

/-- The directional derivatives of a holomorphic function are holomorphic. -/
theorem differentiableOn_fderiv_apply {f : E → ℂ} {W : Set E} (hW : IsOpen W) (hf : DifferentiableOn ℂ f W) (v : E) :
    DifferentiableOn ℂ (fun z => fderiv ℂ f z v) W := by
  haveI : ProperSpace E := FiniteDimensional.proper ℂ E
  borelize E
  intro z₀ hz₀
  refine DifferentiableAt.differentiableWithinAt ?_
  obtain ⟨R, hR, hRW⟩ := Metric.nhds_basis_closedBall.mem_iff.1 (hW.mem_nhds hz₀)
  set ρ := R / 4 with hρ
  have hρ0 : 0 < ρ := by positivity
  set r := ρ / (‖v‖ + 1) with hr
  have hr0 : 0 < r := by positivity
  have hrv : r * ‖v‖ ≤ ρ := by
    rw [hr, div_mul_eq_mul_div, div_le_iff₀ (by positivity)]
    have := norm_nonneg v
    nlinarith
  obtain ⟨M, hM⟩ := (isCompact_closedBall z₀ R).exists_bound_of_continuousOn (hf.continuousOn.mono hRW)
  have hmem {z : E} (hz : z ∈ ball z₀ ρ) {t : ℂ} (ht : ‖t‖ ≤ r) : closedBall (z + t • v) ρ ⊆ closedBall z₀ R := by
    refine closedBall_subset_closedBall' ?_
    have h1 : dist (z + t • v) z₀ ≤ ‖t • v‖ + dist z z₀ := by
      rw [dist_eq_norm, dist_eq_norm, add_comm z, add_sub_assoc]; exact norm_add_le _ _
    have h2 : ‖t • v‖ ≤ ρ := by rw [norm_smul]; exact (mul_le_mul_of_nonneg_right ht (norm_nonneg v)).trans hrv
    have h3 : dist z z₀ < ρ := hz
    have : R = 4 * ρ := by rw [hρ]; ring
    linarith
  have hmem' {z : E} (hz : z ∈ ball z₀ ρ) {t : ℂ} (ht : ‖t‖ ≤ r) : z + t • v ∈ closedBall z₀ R :=
    hmem hz ht (mem_closedBall_self hρ0.le)
  let c : ℝ → ℂ := fun θ => circleMap 0 r θ
  have hc (θ : ℝ) : ‖c θ‖ = r := by simp only [c]; rw [norm_circleMap_zero, abs_of_pos hr0]
  have hcc : Continuous c := continuous_circleMap 0 r
  have hc0 (θ : ℝ) : c θ ≠ 0 := norm_ne_zero_iff.1 (by rw [hc]; exact hr0.ne')
  let h : ℝ → ℂ := fun θ => (2 * π * I)⁻¹ * (c θ * I * (c θ ^ 2)⁻¹)
  have hhc : Continuous h := by
    have : Continuous fun θ => (c θ ^ 2)⁻¹ := (hcc.pow 2).inv₀ fun θ => pow_ne_zero 2 (hc0 θ)
    exact continuous_const.mul ((hcc.mul continuous_const).mul this)
  have hform (z : E) (hz : z ∈ ball z₀ ρ) : fderiv ℂ f z v = ∫ θ in (0 : ℝ)..2 * π, h θ • f (z + c θ • v) := by
    have h1 : HasDerivAt (fun t : ℂ => f (z + t • v)) (fderiv ℂ f z v) 0 := by
      have h3 := hRW (hmem' hz (t := 0) (by simpa using hr0.le))
      rw [zero_smul, add_zero] at h3
      exact hasDerivAt_comp_line (hf.differentiableAt (hW.mem_nhds h3)).hasFDerivAt v
    have h3 : DiffContOnCl ℂ (fun t : ℂ => f (z + t • v)) (ball 0 r) := by
      refine DifferentiableOn.diffContOnCl ?_
      rw [closure_ball _ hr0.ne']
      exact (differentiableOn_line hW hf z v).mono fun t ht => hRW (hmem' hz (mem_closedBall_zero_iff.1 ht))
    have h4 := h3.deriv_eq_smul_circleIntegral hr0
    rw [h1.deriv, circleIntegral] at h4
    have h5 : fderiv ℂ f z v = (2 * π * I)⁻¹ • ((2 * π * I) • fderiv ℂ f z v) := by
      rw [smul_smul, inv_mul_cancel₀ two_pi_I_ne_zero, one_smul]
    rw [h5, ← h4, ← intervalIntegral.integral_smul]
    refine intervalIntegral.integral_congr fun θ _ => ?_
    simp only [h, c, deriv_circleMap, smul_eq_mul, sub_zero, one_div]
    ring
  have hcont (z : E) (hz : z ∈ ball z₀ ρ) : Continuous fun θ => h θ • f (z + c θ • v) := by
    refine hhc.smul ((hf.continuousOn.mono hRW).comp_continuous (by fun_prop) fun θ => hmem' hz (hc θ).le)
  have key := hasFDerivAt_integral_of_dominated_of_fderiv_le (𝕜 := ℂ) (μ := volume.restrict (Ioc 0 (2 * π)))
    (F := fun z θ => h θ • f (z + c θ • v)) (F' := fun z θ => h θ • fderiv ℂ f (z + c θ • v)) (x₀ := z₀)
    (s := ball z₀ ρ) (bound := fun θ => ‖h θ‖ * (M / ρ)) (ball_mem_nhds z₀ hρ0)
    (by filter_upwards [ball_mem_nhds z₀ hρ0] with z hz using (hcont z hz).aestronglyMeasurable)
    ((hcont z₀ (mem_ball_self hρ0)).integrableOn_Ioc)
    (by
      have h1 : Measurable fun θ => fderiv ℂ f (z₀ + c θ • v) :=
        (measurable_fderiv ℂ f).comp (by fun_prop : Continuous fun θ => z₀ + c θ • v).measurable
      exact hhc.aestronglyMeasurable.smul h1.aestronglyMeasurable)
    (.of_forall fun θ z hz => by
      rw [norm_smul]
      refine mul_le_mul_of_nonneg_left ?_ (norm_nonneg _)
      have h1 := hmem hz (hc θ).le
      exact norm_fderiv_le hW hf hρ0 (h1.trans hRW) fun w hw => hM w (h1 hw))
    ((hhc.norm.mul continuous_const).integrableOn_Ioc)
    (.of_forall fun θ z hz => by
      have h1 := hRW (hmem' hz (hc θ).le)
      have h2 := (hf.differentiableAt (hW.mem_nhds h1)).hasFDerivAt
      have h3 := h2.comp z ((hasFDerivAt_id (𝕜 := ℂ) z).add_const (c θ • v))
      exact h3.const_smul (h θ))
  refine key.differentiableAt.congr_of_eventuallyEq ?_
  filter_upwards [ball_mem_nhds z₀ hρ0] with z hz
  rw [hform z hz, intervalIntegral.integral_of_le (by positivity)]

theorem contDiffOn {f : E → ℂ} {W : Set E} (hW : IsOpen W) (hf : DifferentiableOn ℂ f W) (n : ℕ) :
    ContDiffOn ℂ n f W := by
  induction n generalizing f with
  | zero => exact contDiffOn_zero.2 hf.continuousOn
  | succ n ih =>
    have h1 : ContDiffOn ℂ ((n : WithTop ℕ∞) + 1) f W := by
      rw [contDiffOn_succ_iff_fderiv_of_isOpen hW]
      refine ⟨hf, fun h => by simp at h, contDiffOn_clm_apply.2 fun v => ih (differentiableOn_fderiv_apply hW hf v)⟩
    exact_mod_cast h1

end Smooth

end Thousand.SeveralVariables
