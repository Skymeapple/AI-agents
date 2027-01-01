import Mathlib.Analysis.InnerProductSpace.Harmonic.Constructions
import Mathlib.Analysis.Calculus.DerivativeTest
import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.Analysis.Calculus.FDeriv.Symmetric
import Mathlib.Analysis.Calculus.FDeriv.CompCLM
import Mathlib.Geometry.Manifold.MFDeriv.Atlas
import Mathlib.Geometry.Manifold.MFDeriv.SpecificFunctions
import Mathlib.Geometry.Manifold.Instances.Real
import Mathlib.MeasureTheory.Integral.Lebesgue.Basic
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic

/-!
# The Schwarz–Ahlfors–Pick theorem

A holomorphic map from the unit disc with the Poincaré metric (curvature `-1`) to a Riemann surface with a conformal
metric of curvature at most `-1` does not increase lengths and distances.
-/

set_option autoImplicit false

open Filter Topology Set Metric Complex InnerProductSpace Laplacian

namespace Thousand.Ahlfors

/-! ### The Laplacian -/

theorem laplacian_eq (F : ℂ → ℝ) (z : ℂ) :
    (Δ F) z = fderiv ℝ (fderiv ℝ F) z 1 1 + fderiv ℝ (fderiv ℝ F) z I I := by
  rw [laplacian_eq_iteratedFDeriv_complexPlane]
  simp [iteratedFDeriv_two_apply]

theorem eventually_differentiableAt {F : ℂ → ℝ} {z : ℂ} (hF : ContDiffAt ℝ 2 F z) :
    ∀ᶠ w in 𝓝 z, DifferentiableAt ℝ F w :=
  (hF.eventually (by simp)).mono fun w hw => hw.differentiableAt (by simp)

theorem differentiableAt_fderiv {F : ℂ → ℝ} {z : ℂ} (hF : ContDiffAt ℝ 2 F z) : DifferentiableAt ℝ (fderiv ℝ F) z :=
  (hF.fderiv_right (m := 1) (by norm_num)).differentiableAt (by simp)

theorem deriv_line {F : ℂ → ℝ} {z : ℂ} (hF : ContDiffAt ℝ 2 F z) (d : ℂ) :
    deriv (fun t : ℝ => F (z + t • d)) =ᶠ[𝓝 0] fun t => fderiv ℝ F (z + t • d) d := by
  have hc : Tendsto (fun t : ℝ => z + t • d) (𝓝 0) (𝓝 z) := by
    have : Continuous fun t : ℝ => z + t • d := by fun_prop
    simpa using this.tendsto 0
  filter_upwards [hc.eventually (eventually_differentiableAt hF)] with t ht
  have h1 : HasDerivAt (fun t : ℝ => z + t • d) d t := by
    simpa using ((hasDerivAt_id t).smul_const d).const_add z
  exact (ht.hasFDerivAt.comp_hasDerivAt t h1).deriv

theorem deriv_deriv_line {F : ℂ → ℝ} {z : ℂ} (hF : ContDiffAt ℝ 2 F z) (d : ℂ) :
    deriv (deriv fun t : ℝ => F (z + t • d)) 0 = fderiv ℝ (fderiv ℝ F) z d d := by
  rw [(deriv_line hF d).deriv_eq]
  have h1 : HasDerivAt (fun t : ℝ => z + t • d) d 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).smul_const d).const_add z
  have h2 : HasFDerivAt (fderiv ℝ F) (fderiv ℝ (fderiv ℝ F) z) (z + (0 : ℝ) • d) := by
    rw [zero_smul, add_zero]; exact (differentiableAt_fderiv hF).hasFDerivAt
  have h3 : HasDerivAt (fun t : ℝ => fderiv ℝ F (z + t • d)) (fderiv ℝ (fderiv ℝ F) z d) 0 := h2.comp_hasDerivAt 0 h1
  have h4 := h3.clm_apply (hasDerivAt_const (0 : ℝ) d)
  simpa using h4.deriv

/-- The second derivative test. -/
theorem laplacian_nonpos {F : ℂ → ℝ} {z : ℂ} (hF : ContDiffAt ℝ 2 F z) (hmax : IsLocalMax F z) : (Δ F) z ≤ 0 := by
  have key (d : ℂ) : fderiv ℝ (fderiv ℝ F) z d d ≤ 0 := by
    rw [← deriv_deriv_line hF d]
    set φ : ℝ → ℝ := fun t => F (z + t • d) with hφ
    have hc : Continuous fun t : ℝ => z + t • d := by fun_prop
    have hm : IsLocalMax φ 0 := by
      have h1 : Tendsto (fun t : ℝ => z + t • d) (𝓝 0) (𝓝 z) := by simpa using hc.tendsto 0
      have : ∀ᶠ t in 𝓝 (0 : ℝ), F (z + t • d) ≤ F z := h1.eventually hmax
      filter_upwards [this] with t ht
      simpa [hφ] using ht
    by_contra hpos
    have hcφ : ContinuousAt φ 0 :=
      ContinuousAt.comp (g := F) (by simpa using hF.continuousAt) hc.continuousAt
    have hmin := isLocalMin_of_deriv_deriv_pos (not_le.1 hpos) hm.deriv_eq_zero hcφ
    have heq : φ =ᶠ[𝓝 0] fun _ => φ 0 := by
      filter_upwards [hm, hmin] with t h1 h2
      exact le_antisymm h1 h2
    have h2 : deriv (deriv φ) 0 = 0 := by
      rw [heq.deriv.deriv_eq]; simp
    exact hpos h2.le
  rw [laplacian_eq]
  exact add_nonpos (key 1) (key I)

/-- The Laplacian of a composition with a holomorphic function. -/
theorem laplacian_comp {v : ℂ → ℝ} {h : ℂ → ℂ} {z : ℂ} (hh : AnalyticAt ℂ h z) (hv : ContDiffAt ℝ 2 v (h z)) :
    (Δ fun w => v (h w)) z = ‖deriv h z‖ ^ 2 * (Δ v) (h z) := by
  let M : ℂ →L[ℝ] ℂ →L[ℝ] ℂ := ContinuousLinearMap.mul ℝ ℂ
  have hhR (w : ℂ) (hw : DifferentiableAt ℂ h w) : HasFDerivAt h (M (deriv h w)) w := by
    have := (hw.hasDerivAt.hasFDerivAt).restrictScalars ℝ
    refine this.congr_fderiv ?_
    ext; simp [M, mul_comm]
  have h1 : fderiv ℝ (fun w => v (h w)) =ᶠ[𝓝 z] fun w => (fderiv ℝ v (h w)).comp (M (deriv h w)) := by
    filter_upwards [hh.eventually_analyticAt, hh.continuousAt.eventually (eventually_differentiableAt hv)] with w h1 h2
    exact (h2.hasFDerivAt.comp w (hhR w h1.differentiableAt)).fderiv
  have h2 : HasFDerivAt (fun w => fderiv ℝ v (h w)) ((fderiv ℝ (fderiv ℝ v) (h z)).comp (M (deriv h z))) z :=
    (differentiableAt_fderiv hv).hasFDerivAt.comp z (hhR z hh.differentiableAt)
  have h3 : HasFDerivAt (fun w => M (deriv h w)) (M.comp (M (deriv (deriv h) z))) z := by
    have h4 : HasFDerivAt (deriv h) (M (deriv (deriv h) z)) z := by
      have := (hh.deriv.differentiableAt.hasDerivAt.hasFDerivAt).restrictScalars ℝ
      refine this.congr_fderiv ?_
      ext; simp [M, mul_comm]
    exact M.hasFDerivAt.comp z h4
  have h5 (d : ℂ) : fderiv ℝ (fderiv ℝ fun w => v (h w)) z d d =
      fderiv ℝ v (h z) (deriv (deriv h) z * d * d) +
        fderiv ℝ (fderiv ℝ v) (h z) (deriv h z * d) (deriv h z * d) := by
    rw [h1.fderiv_eq, (h2.clm_comp h3).fderiv]
    simp [M]
  have hsymm : IsSymmSndFDerivAt ℝ v (h z) := hv.isSymmSndFDerivAt (by simp)
  set c := deriv h z
  set B := fderiv ℝ (fderiv ℝ v) (h z)
  have h6 : B I 1 = B 1 I := hsymm I 1
  have h7 (x y : ℝ) (d e : ℂ) : B (x • d + y • e) (x • d + y • e) =
      x ^ 2 * B d d + x * y * (B d e + B e d) + y ^ 2 * B e e := by
    simp only [map_add, map_smul, add_apply, smul_apply, smul_eq_mul]; ring
  have h8 : c * 1 = c.re • (1 : ℂ) + c.im • I := by
    simp only [mul_one, Complex.real_smul]; exact (Complex.re_add_im c).symm
  have h9 : c * I = (-c.im) • (1 : ℂ) + c.re • I := by
    apply Complex.ext <;> simp
  rw [laplacian_eq, laplacian_eq, h5, h5, h8, h9, h7, h7, h6, ← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
  have h10 : deriv (deriv h) z * I * I = -(deriv (deriv h) z * 1 * 1) := by
    rw [mul_assoc, I_mul_I]; ring
  rw [h10, map_neg]
  ring

/-- The Poincaré metric of a disc has the curvature `-1`. -/
theorem laplacian_log_disc {r : ℝ} {z : ℂ} (hz : ‖z‖ < r) :
    ContDiffAt ℝ 2 (fun w : ℂ => Real.log (r ^ 2 - ‖w‖ ^ 2)) z ∧
      (Δ fun w : ℂ => Real.log (r ^ 2 - ‖w‖ ^ 2)) z = -(4 * r ^ 2 / (r ^ 2 - ‖z‖ ^ 2) ^ 2) := by
  have hN : 0 < r ^ 2 - ‖z‖ ^ 2 := by nlinarith [norm_nonneg z]
  have hcd : ContDiffAt ℝ 2 (fun w : ℂ => Real.log (r ^ 2 - ‖w‖ ^ 2)) z :=
    (contDiffAt_const.sub (contDiff_norm_sq ℝ).contDiffAt).log hN.ne'
  refine ⟨hcd, ?_⟩
  have key (d : ℂ) (hd : ‖d‖ = 1) : fderiv ℝ (fderiv ℝ fun w : ℂ => Real.log (r ^ 2 - ‖w‖ ^ 2)) z d d =
      -2 / (r ^ 2 - ‖z‖ ^ 2) - 4 * (inner ℝ z d) ^ 2 / (r ^ 2 - ‖z‖ ^ 2) ^ 2 := by
    rw [← deriv_deriv_line hcd d]
    set p := (inner ℝ z d : ℝ)
    set N := r ^ 2 - ‖z‖ ^ 2
    have h1 (t : ℝ) : r ^ 2 - ‖z + t • d‖ ^ 2 = N - 2 * p * t - t ^ 2 := by
      rw [norm_add_sq_real, inner_smul_right, norm_smul, hd, mul_one, Real.norm_eq_abs, sq_abs]
      simp only [N, p]; ring
    simp_rw [h1]
    have h2 (t : ℝ) : HasDerivAt (fun t : ℝ => N - 2 * p * t - t ^ 2) (-2 * p - 2 * t) t := by
      have := (((hasDerivAt_id t).const_mul (2 * p)).const_sub N).sub (hasDerivAt_pow 2 t)
      refine this.congr_deriv ?_
      simp
    have h3 : ∀ᶠ t in 𝓝 (0 : ℝ), N - 2 * p * t - t ^ 2 ≠ 0 := by
      have hc : Continuous fun t : ℝ => N - 2 * p * t - t ^ 2 := by fun_prop
      have := hc.continuousAt.eventually_ne (x := 0) (y := 0) (by simpa using hN.ne')
      exact this
    have h4 : deriv (fun t : ℝ => Real.log (N - 2 * p * t - t ^ 2)) =ᶠ[𝓝 0]
        fun t => (-2 * p - 2 * t) / (N - 2 * p * t - t ^ 2) := by
      filter_upwards [h3] with t ht
      exact ((h2 t).log ht).deriv
    rw [h4.deriv_eq]
    have h5 : HasDerivAt (fun t : ℝ => -2 * p - 2 * t) (-2) 0 := by
      simpa using ((hasDerivAt_id (0 : ℝ)).const_mul 2).const_sub (-2 * p)
    rw [(h5.fun_div (h2 0) h3.self_of_nhds).deriv]
    have hN0 : N ≠ 0 := hN.ne'
    simp only [mul_zero, sub_zero, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow]
    field_simp
    ring
  rw [laplacian_eq, key 1 (by simp), key I (by simp)]
  have h1 : (inner ℝ z 1 : ℝ) = z.re := by simp [Complex.inner]
  have h2 : (inner ℝ z I : ℝ) = z.im := by simp [Complex.inner]
  have h3 : ‖z‖ ^ 2 = z.re ^ 2 + z.im ^ 2 := by rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
  rw [h1, h2]
  set N := r ^ 2 - ‖z‖ ^ 2 with hN'
  have h4 : r ^ 2 = N + (z.re ^ 2 + z.im ^ 2) := by rw [hN', h3]; ring
  rw [h4]
  field_simp
  ring

/-! ### Ahlfors's lemma -/

/-- The Gaussian curvature of the conformal metric `σ |dz|` on an open set of the plane. -/
noncomputable def curvature (σ : ℂ → ℝ) (z : ℂ) : ℝ := -(Δ fun w => Real.log (σ w)) z / σ z ^ 2

/-- **Ahlfors's lemma**, in the form which is needed: `u` is locally the pullback of a conformal metric with curvature
at most `-1` by a holomorphic map. -/
theorem ahlfors_lemma {u : ℂ → ℝ} (hu : ∀ z ∈ ball (0 : ℂ) 1, ∃ (h : ℂ → ℂ) (v : ℂ → ℝ), AnalyticAt ℂ h z ∧
    ContDiffAt ℝ 2 v (h z) ∧ 0 < v (h z) ∧ curvature v (h z) ≤ -1 ∧ ∀ᶠ w in 𝓝 z, u w = v (h w) * ‖deriv h w‖)
    {z : ℂ} (hz : ‖z‖ < 1) : u z ≤ 2 / (1 - ‖z‖ ^ 2) := by
  have hcont : ContinuousOn u (ball 0 1) := fun w hw => by
    obtain ⟨h, v, h1, h2, -, -, h3⟩ := hu w hw
    have h4 : ContinuousAt (fun w => v (h w) * ‖deriv h w‖) w :=
      (ContinuousAt.comp (g := v) h2.continuousAt h1.continuousAt).mul h1.deriv.continuousAt.norm
    exact (h4.congr (h3.mono fun _ h => h.symm)).continuousWithinAt
  have key (r : ℝ) (hzr : ‖z‖ < r) (hr1 : r < 1) : u z * (r ^ 2 - ‖z‖ ^ 2) ≤ 2 * r := by
    have hr0 : 0 < r := (norm_nonneg z).trans_lt hzr
    have hsub : closedBall (0 : ℂ) r ⊆ ball 0 1 := closedBall_subset_ball hr1
    have hqc : ContinuousOn (fun w => u w * (r ^ 2 - ‖w‖ ^ 2)) (closedBall 0 r) := by
      have : Continuous fun w : ℂ => r ^ 2 - ‖w‖ ^ 2 := by fun_prop
      exact (hcont.mono hsub).mul this.continuousOn
    obtain ⟨ζ, hζ, hmax⟩ := (isCompact_closedBall (0 : ℂ) r).exists_isMaxOn ⟨0, mem_closedBall_self hr0.le⟩ hqc
    refine (hmax (mem_closedBall_zero_iff.2 hzr.le)).trans ?_
    change u ζ * (r ^ 2 - ‖ζ‖ ^ 2) ≤ 2 * r
    rcases (mem_closedBall_zero_iff.1 hζ).lt_or_eq with hlt | heq
    swap
    · rw [heq]; simp; exact hr0.le
    have hN : 0 < r ^ 2 - ‖ζ‖ ^ 2 := by nlinarith [norm_nonneg ζ]
    obtain ⟨h, v, h1, h2, h3, h4, h5⟩ := hu ζ (hsub hζ)
    rcases eq_or_ne (deriv h ζ) 0 with h0 | h0
    · rw [h5.self_of_nhds, h0]; simp; exact hr0.le
    have hv1 : ContDiffAt ℝ 2 (fun w => Real.log (v w)) (h ζ) := h2.log h3.ne'
    have hF1 : ContDiffAt ℝ 2 (fun w => Real.log (v (h w))) ζ :=
      ContDiffAt.comp (g := fun w => Real.log (v w)) ζ hv1 ((h1.contDiffAt (n := 2)).restrict_scalars ℝ)
    have hharm := h1.deriv.harmonicAt_log_norm h0
    obtain ⟨hF3, hL3⟩ := laplacian_log_disc hlt
    have hF12 := hF1.add hharm.1
    have hmax' : IsLocalMax ((fun w => Real.log (v (h w))) + (fun w => Real.log ‖deriv h w‖) +
        fun w : ℂ => Real.log (r ^ 2 - ‖w‖ ^ 2)) ζ := by
      have e1 : ∀ᶠ w in 𝓝 ζ, 0 < v (h w) :=
        (ContinuousAt.comp (g := v) h2.continuousAt h1.continuousAt).eventually (lt_mem_nhds h3)
      have e2 : ∀ᶠ w in 𝓝 ζ, deriv h w ≠ 0 := h1.deriv.continuousAt.eventually_ne h0
      have e3 : ∀ᶠ w in 𝓝 ζ, ‖w‖ < r := continuous_norm.continuousAt.eventually_lt_const hlt
      have e4 : ∀ w, 0 < v (h w) → deriv h w ≠ 0 → ‖w‖ < r → u w = v (h w) * ‖deriv h w‖ →
          0 < u w * (r ^ 2 - ‖w‖ ^ 2) ∧ Real.log (v (h w)) + Real.log ‖deriv h w‖ + Real.log (r ^ 2 - ‖w‖ ^ 2) =
            Real.log (u w * (r ^ 2 - ‖w‖ ^ 2)) := by
        intro w a1 a2 a3 a4
        have a5 : 0 < r ^ 2 - ‖w‖ ^ 2 := by nlinarith [norm_nonneg w]
        have a6 := norm_pos_iff.2 a2
        rw [a4]
        exact ⟨by positivity, by rw [Real.log_mul (by positivity) a5.ne', Real.log_mul a1.ne' a6.ne']⟩
      have b := e4 ζ h3 h0 hlt h5.self_of_nhds
      filter_upwards [e1, e2, e3, h5] with w a1 a2 a3 a4
      have a := e4 w a1 a2 a3 a4
      simp only [Pi.add_apply]
      rw [a.2, b.2]
      exact Real.log_le_log a.1 (hmax (mem_closedBall_zero_iff.2 a3.le))
    have hneg := laplacian_nonpos (hF12.add hF3) hmax'
    have hL1 := hF12.laplacian_add hF3
    have hL2 := hF1.laplacian_add hharm.1
    change (Δ fun x => Real.log (v (h x)) + Real.log ‖deriv h x‖) ζ = _ at hL2
    have hL4 := laplacian_comp h1 hv1
    have hL5 : (Δ fun w => Real.log ‖deriv h w‖) ζ = 0 := hharm.2.self_of_nhds
    replace hneg := hL1.symm.trans_le hneg
    rw [hL2, hL3, hL4, hL5] at hneg
    rw [curvature, div_le_iff₀ (by positivity)] at h4
    have h6 : (v (h ζ) * ‖deriv h ζ‖) ^ 2 ≤ 4 * r ^ 2 / (r ^ 2 - ‖ζ‖ ^ 2) ^ 2 := by
      have := mul_le_mul_of_nonneg_left (show v (h ζ) ^ 2 ≤ (Δ fun w => Real.log (v w)) (h ζ) by linarith)
        (sq_nonneg ‖deriv h ζ‖)
      rw [mul_pow]; linarith
    rw [← h5.self_of_nhds, le_div_iff₀ (by positivity), ← mul_pow] at h6
    refine abs_le_of_sq_le_sq' (h6.trans_eq (by ring)) (by positivity) |>.2
  have hlim : Tendsto (fun r : ℝ => 2 * r - u z * (r ^ 2 - ‖z‖ ^ 2)) (𝓝[<] 1) (𝓝 (2 * 1 - u z * (1 ^ 2 - ‖z‖ ^ 2))) :=
    ((Continuous.tendsto (by fun_prop) 1).mono_left nhdsWithin_le_nhds)
  have h1 : 0 ≤ 2 * 1 - u z * (1 ^ 2 - ‖z‖ ^ 2) := by
    refine ge_of_tendsto hlim ?_
    filter_upwards [Ioo_mem_nhdsLT hz] with r hr
    exact sub_nonneg.2 (key r hr.1 hr.2)
  rw [le_div_iff₀ (by nlinarith [norm_nonneg z])]
  linarith

theorem contDiffAt_disc {w : ℂ} (hw : ‖w‖ < 1) : ContDiffAt ℝ 2 (fun z : ℂ => 2 / (1 - ‖z‖ ^ 2)) w :=
  contDiffAt_const.div (contDiffAt_const.sub (contDiff_norm_sq ℝ).contDiffAt) (by nlinarith [norm_nonneg w])

/-- The Poincaré metric `2 |dz| / (1 - |z|²)` of the unit disc has the curvature `-1`. -/
theorem curvature_disc {w : ℂ} (hw : ‖w‖ < 1) : curvature (fun z => 2 / (1 - ‖z‖ ^ 2)) w = -1 := by
  obtain ⟨h1, h2⟩ := laplacian_log_disc hw
  have hN : 0 < 1 - ‖w‖ ^ 2 := by nlinarith [norm_nonneg w]
  have h3 : (fun z : ℂ => Real.log (2 / (1 - ‖z‖ ^ 2))) =ᶠ[𝓝 w]
      (fun _ => Real.log 2) - fun z : ℂ => Real.log (1 ^ 2 - ‖z‖ ^ 2) := by
    filter_upwards [continuous_norm.continuousAt.eventually_lt_const hw] with z hz
    have : 0 < 1 - ‖z‖ ^ 2 := by nlinarith [norm_nonneg z]
    simp only [Pi.sub_apply, one_pow]
    rw [Real.log_div two_ne_zero this.ne']
  rw [curvature, (laplacian_congr_nhds h3).self_of_nhds, contDiffAt_const.laplacian_sub h1, h2, laplacian_const]
  simp only [one_pow, Pi.zero_apply, mul_one]
  field_simp
  norm_num

/-- The classical **Schwarz–Pick lemma** in infinitesimal form. -/
theorem schwarz_pick {f : ℂ → ℂ} (hf : DifferentiableOn ℂ f (ball 0 1)) (hm : MapsTo f (ball 0 1) (ball 0 1))
    {z : ℂ} (hz : ‖z‖ < 1) : ‖deriv f z‖ / (1 - ‖f z‖ ^ 2) ≤ 1 / (1 - ‖z‖ ^ 2) := by
  have h := ahlfors_lemma (u := fun w => 2 / (1 - ‖f w‖ ^ 2) * ‖deriv f w‖) (fun w hw => ?_) hz
  · have h1 : 2 / (1 - ‖f z‖ ^ 2) * ‖deriv f z‖ = 2 * (‖deriv f z‖ / (1 - ‖f z‖ ^ 2)) := by ring
    have h2 : 2 / (1 - ‖z‖ ^ 2) = 2 * (1 / (1 - ‖z‖ ^ 2)) := by ring
    rw [h1, h2] at h
    linarith
  · have hfw : ‖f w‖ < 1 := mem_ball_zero_iff.1 (hm hw)
    exact ⟨f, fun z => 2 / (1 - ‖z‖ ^ 2), hf.analyticAt (isOpen_ball.mem_nhds hw), contDiffAt_disc hfw,
      div_pos two_pos (by nlinarith [norm_nonneg (f w)]), (curvature_disc hfw).le, .of_forall fun _ => rfl⟩

/-! ### Riemann surfaces -/

open scoped Manifold ENNReal
open MeasureTheory

variable {S : Type*} [TopologicalSpace S] [ChartedSpace ℂ S]

variable (S) in
/-- A conformal (Hermitian) metric of class `C²` on a Riemann surface `S`: in each chart `e` of the atlas it is
`dens e z |dz|` with a positive function `dens e`, and the functions transform correctly under a change of charts. -/
structure ConformalMetric where
  dens : OpenPartialHomeomorph S ℂ → ℂ → ℝ
  pos : ∀ e ∈ atlas ℂ S, ∀ z ∈ e.target, 0 < dens e z
  contDiffOn : ∀ e ∈ atlas ℂ S, ContDiffOn ℝ 2 (dens e) e.target
  compat : ∀ e ∈ atlas ℂ S, ∀ e' ∈ atlas ℂ S, ∀ x ∈ e.source ∩ e'.source,
    dens e (e x) = dens e' (e' x) * ‖deriv (e' ∘ e.symm) (e x)‖

/-- A continuously differentiable curve `γ : [0, 1] → S` from `x` to `y`. -/
structure IsCurve (γ : ℝ → S) (x y : S) : Prop where
  continuousOn : ContinuousOn γ (Icc 0 1)
  contDiff : ∀ t ∈ Icc (0 : ℝ) 1, ContDiffWithinAt ℝ 1 (chartAt ℂ (γ t) ∘ γ) (Icc 0 1) t
  start : γ 0 = x
  finish : γ 1 = y

namespace ConformalMetric

/-- The length of a curve `γ : [0, 1] → S`. -/
noncomputable def length (σ : ConformalMetric S) (γ : ℝ → S) : ℝ≥0∞ :=
  ∫⁻ t in Icc (0 : ℝ) 1, ENNReal.ofReal (σ.dens (chartAt ℂ (γ t)) (chartAt ℂ (γ t) (γ t)) *
    ‖derivWithin (chartAt ℂ (γ t) ∘ γ) (Icc 0 1) t‖)

/-- The distance: the infimum of the lengths of the curves between two points. -/
noncomputable def dist (σ : ConformalMetric S) (x y : S) : ℝ≥0∞ := ⨅ (γ : ℝ → S) (_ : IsCurve γ x y), σ.length γ

end ConformalMetric

/-- The distance of the Poincaré metric `2 |dz| / (1 - |z|²)` of the unit disc: the infimum of the lengths of the
continuously differentiable curves in the disc between two points. -/
noncomputable def poincareDist (z w : ℂ) : ℝ≥0∞ :=
  ⨅ (γ : ℝ → ℂ) (_ : ContDiffOn ℝ 1 γ (Icc 0 1) ∧ MapsTo γ (Icc 0 1) (ball 0 1) ∧ γ 0 = z ∧ γ 1 = w),
    ∫⁻ t in Icc (0 : ℝ) 1, ENNReal.ofReal (2 / (1 - ‖γ t‖ ^ 2) * ‖derivWithin γ (Icc 0 1) t‖)

section
variable [IsManifold 𝓘(ℂ) 1 S]

theorem differentiableAt_chart {f : ℂ → S} {z : ℂ} (hf : MDifferentiableAt 𝓘(ℂ) 𝓘(ℂ) f z)
    {e : OpenPartialHomeomorph S ℂ} (he : e ∈ atlas ℂ S) (hz : f z ∈ e.source) : DifferentiableAt ℂ (e ∘ f) z :=
  ((mdifferentiableAt_atlas (I := 𝓘(ℂ)) he hz).comp z hf).differentiableAt

theorem dens_eq (σ : ConformalMetric S) {f : ℂ → S} {z : ℂ} (hf : MDifferentiableAt 𝓘(ℂ) 𝓘(ℂ) f z)
    {e e' : OpenPartialHomeomorph S ℂ} (he : e ∈ atlas ℂ S) (he' : e' ∈ atlas ℂ S) (hz : f z ∈ e.source)
    (hz' : f z ∈ e'.source) :
    σ.dens e (e (f z)) * ‖deriv (e ∘ f) z‖ = σ.dens e' (e' (f z)) * ‖deriv (e' ∘ f) z‖ := by
  have h1 : DifferentiableAt ℂ (e' ∘ e.symm) (e (f z)) := by
    have a1 := mdifferentiableAt_atlas_symm (I := 𝓘(ℂ)) he (e.map_source hz)
    have a2 : MDifferentiableAt 𝓘(ℂ) 𝓘(ℂ) e' (e.symm (e (f z))) := by
      rw [e.left_inv hz]; exact mdifferentiableAt_atlas (I := 𝓘(ℂ)) he' hz'
    exact (a2.comp _ a1).differentiableAt
  have h2 : e' ∘ f =ᶠ[𝓝 z] (e' ∘ e.symm) ∘ (e ∘ f) := by
    filter_upwards [hf.continuousAt.eventually (e.open_source.mem_nhds hz)] with w hw
    simp only [Function.comp_apply]
    rw [e.left_inv hw]
  have h3 : deriv (e' ∘ f) z = deriv (e' ∘ e.symm) (e (f z)) * deriv (e ∘ f) z := by
    rw [h2.deriv_eq]
    exact (h1.hasDerivAt.comp z (differentiableAt_chart hf he hz).hasDerivAt).deriv
  rw [σ.compat e he e' he' (f z) ⟨hz, hz'⟩, h3, norm_mul]
  ring

/-- Q942046, **Schwarz–Ahlfors–Pick theorem**: let `S` be a Riemann surface with a conformal metric `σ` of class `C²`
whose Gaussian curvature is at most `-1`, and let `f` be a holomorphic map from the unit disc to `S`. Then `f` does not
increase the lengths of tangent vectors, where the disc has the Poincaré metric `2 |dz| / (1 - |z|²)` of curvature
`-1`; and consequently `dist (f z) (f w) ≤ dist z w` for the distances, which are defined as the infimum of the lengths
of curves. -/
theorem schwarz_ahlfors_pick (σ : ConformalMetric S)
    (hσ : ∀ e ∈ atlas ℂ S, ∀ z ∈ e.target, curvature (σ.dens e) z ≤ -1)
    {f : ℂ → S} (hf : MDifferentiableOn 𝓘(ℂ) 𝓘(ℂ) f (ball 0 1)) :
    (∀ z ∈ ball (0 : ℂ) 1, ∀ e ∈ atlas ℂ S, f z ∈ e.source →
      σ.dens e (e (f z)) * ‖deriv (e ∘ f) z‖ ≤ 2 / (1 - ‖z‖ ^ 2)) ∧
    ∀ z ∈ ball (0 : ℂ) 1, ∀ w ∈ ball (0 : ℂ) 1, σ.dist (f z) (f w) ≤ poincareDist z w := by
  have hfa (z : ℂ) (hz : z ∈ ball (0 : ℂ) 1) : MDifferentiableAt 𝓘(ℂ) 𝓘(ℂ) f z :=
    hf.mdifferentiableAt (isOpen_ball.mem_nhds hz)
  have han (z : ℂ) (hz : z ∈ ball (0 : ℂ) 1) : AnalyticAt ℂ (chartAt ℂ (f z) ∘ f) z := by
    rw [analyticAt_iff_eventually_differentiableAt]
    filter_upwards [(hfa z hz).continuousAt.eventually ((chartAt ℂ (f z)).open_source.mem_nhds (mem_chart_source ℂ _)),
      isOpen_ball.mem_nhds hz] with w h1 h2
    exact differentiableAt_chart (hfa w h2) (chart_mem_atlas ℂ _) h1
  have key : ∀ z ∈ ball (0 : ℂ) 1, σ.dens (chartAt ℂ (f z)) (chartAt ℂ (f z) (f z)) * ‖deriv (chartAt ℂ (f z) ∘ f) z‖ ≤
      2 / (1 - ‖z‖ ^ 2) := by
    intro z hz
    refine ahlfors_lemma (u := fun z => σ.dens (chartAt ℂ (f z)) (chartAt ℂ (f z) (f z)) *
      ‖deriv (chartAt ℂ (f z) ∘ f) z‖) (fun z hz => ?_) (mem_ball_zero_iff.1 hz)
    have ht : chartAt ℂ (f z) (f z) ∈ (chartAt ℂ (f z)).target := mem_chart_target ℂ _
    refine ⟨chartAt ℂ (f z) ∘ f, σ.dens (chartAt ℂ (f z)), han z hz,
      (σ.contDiffOn _ (chart_mem_atlas ℂ _)).contDiffAt ((chartAt ℂ (f z)).open_target.mem_nhds ht),
      σ.pos _ (chart_mem_atlas ℂ _) _ ht, hσ _ (chart_mem_atlas ℂ _) _ ht, ?_⟩
    filter_upwards [(hfa z hz).continuousAt.eventually ((chartAt ℂ (f z)).open_source.mem_nhds (mem_chart_source ℂ _)),
      isOpen_ball.mem_nhds hz] with w h1 h2
    exact dens_eq σ (hfa w h2) (chart_mem_atlas ℂ _) (chart_mem_atlas ℂ _) (mem_chart_source ℂ _) h1
  refine ⟨fun z hz e he hze => ?_, fun z _ w _ => ?_⟩
  · rw [dens_eq σ (hfa z hz) he (chart_mem_atlas ℂ (f z)) hze (mem_chart_source ℂ _)]
    exact key z hz
  · refine le_iInf₂ fun γ hγ => ?_
    obtain ⟨hγd, hγm, hγ0, hγ1⟩ := hγ
    have hc : IsCurve (f ∘ γ) (f z) (f w) := by
      refine ⟨hf.continuousOn.comp hγd.continuousOn hγm, fun t ht => ?_, by simp [hγ0], by simp [hγ1]⟩
      exact ((((han _ (hγm ht)).contDiffAt (n := 1)).restrict_scalars ℝ).comp_contDiffWithinAt t (hγd t ht))
    refine (iInf₂_le (f ∘ γ) hc).trans ?_
    refine setLIntegral_mono' measurableSet_Icc fun t ht => ENNReal.ofReal_le_ofReal ?_
    have h1 := ((han _ (hγm ht)).differentiableAt.hasDerivAt).scomp_hasDerivWithinAt t
      ((hγd.differentiableOn one_ne_zero t ht).hasDerivWithinAt)
    have h2 := h1.derivWithin (uniqueDiffOn_Icc zero_lt_one t ht)
    have h3 : derivWithin (chartAt ℂ ((f ∘ γ) t) ∘ f ∘ γ) (Icc 0 1) t =
        derivWithin γ (Icc 0 1) t • deriv (chartAt ℂ (f (γ t)) ∘ f) (γ t) := h2
    rw [h3, norm_smul]
    calc _ = σ.dens (chartAt ℂ (f (γ t))) (chartAt ℂ (f (γ t)) (f (γ t))) * ‖deriv (chartAt ℂ (f (γ t)) ∘ f) (γ t)‖ *
          ‖derivWithin γ (Icc 0 1) t‖ := by simp only [Function.comp_apply]; ring
      _ ≤ _ := mul_le_mul_of_nonneg_right (key _ (hγm ht)) (norm_nonneg _)

end

/-! ### The unit disc as an example -/

/-- The unit disc as a Riemann surface. -/
noncomputable def unitDisc : TopologicalSpace.Opens ℂ := ⟨ball 0 1, isOpen_ball⟩

theorem disc_chart {e : OpenPartialHomeomorph unitDisc ℂ} (he : e ∈ atlas ℂ unitDisc) (x : unitDisc) :
    e x = (x : ℂ) := by
  obtain ⟨_, ⟨y, rfl⟩, hy⟩ := he
  rw [mem_singleton_iff] at hy
  subst hy
  rfl

theorem disc_chart_symm {e : OpenPartialHomeomorph unitDisc ℂ} (he : e ∈ atlas ℂ unitDisc) {z : ℂ}
    (hz : z ∈ e.target) : ((e.symm z : unitDisc) : ℂ) = z := by
  rw [← disc_chart he, e.right_inv hz]

theorem disc_norm_lt {e : OpenPartialHomeomorph unitDisc ℂ} (he : e ∈ atlas ℂ unitDisc) {z : ℂ}
    (hz : z ∈ e.target) : ‖z‖ < 1 := by
  rw [← disc_chart_symm he hz]
  exact mem_ball_zero_iff.1 (e.symm z).2

/-- The Poincaré metric of the disc is a conformal metric in the sense of this file. -/
noncomputable def poincareMetric : ConformalMetric unitDisc where
  dens _ z := 2 / (1 - ‖z‖ ^ 2)
  pos e he z hz := div_pos two_pos (by nlinarith [norm_nonneg z, disc_norm_lt he hz])
  contDiffOn e he z hz := (contDiffAt_disc (disc_norm_lt he hz)).contDiffWithinAt
  compat e he e' he' x hx := by
    have h1 : e' ∘ e.symm =ᶠ[𝓝 (e x)] id := by
      filter_upwards [e.open_target.mem_nhds (e.map_source hx.1)] with z hz
      rw [Function.comp_apply, disc_chart he', disc_chart_symm he hz]; rfl
    rw [h1.deriv_eq, disc_chart he, disc_chart he']
    simp

/-- The Poincaré metric satisfies the condition of the theorem. -/
theorem curvature_poincareMetric : ∀ e ∈ atlas ℂ unitDisc, ∀ z ∈ e.target, curvature (poincareMetric.dens e) z ≤ -1 :=
  fun _ he _ hz => (curvature_disc (disc_norm_lt he hz)).le

end Thousand.Ahlfors
