import Thousand.Complex3L2
import Mathlib.Analysis.Complex.PhragmenLindelof
import Mathlib.Analysis.Complex.HasPrimitives
import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-!
# The Paley-Wiener theorem

A function `f : ℂ → ℂ` is of the form `f(z) = ∫_{-a}^{a} F(t) e^{2πitz} dt` with `F ∈ L²(-a, a)` if and only if it is entire, satisfies
`|f(z)| ≤ C e^{2πa|z|}`, and its restriction to the real line is in `L²`.

For the difficult direction let `u(z) = ∫₀¹ f(z + s) ds`. This function is bounded on the real line, hence by the
Phragmen-Lindelöf principle `|u(x + iy)| ≤ M e^{2πa|y|}`. Moving the line of integration one finds that the Fourier transform of
`u(x) (1 - iεx)^{-2}` vanishes at `ξ < -a`; let `ε → 0`.
-/

set_option autoImplicit false

open MeasureTheory Set Filter Topology FourierTransform
open scoped ENNReal Real InnerProductSpace

namespace Thousand.PaleyWiener

open Thousand.L2Line

/-! ### Complex analysis -/

/-- A function of exponential type that is bounded on the real line. -/
theorem bound_upper {u : ℂ → ℂ} (hu : Differentiable ℂ u) {C M b : ℝ} (hC : ∀ z, ‖u z‖ ≤ C * Real.exp (b * ‖z‖))
    (hM : ∀ x : ℝ, ‖u x‖ ≤ M) {z : ℂ} (hz : 0 ≤ z.im) : ‖u z‖ ≤ M * Real.exp (b * z.im) := by
  have hC0 : 0 ≤ C := by have := (norm_nonneg _).trans (hC 0); simpa using this
  set v : ℂ → ℂ := fun w => u (Complex.I * w) * Complex.exp (-(b * w)) with hv
  have hvd : Differentiable ℂ v := (hu.comp (by fun_prop)).mul (by fun_prop)
  have hnorm (w : ℂ) : ‖v w‖ = ‖u (Complex.I * w)‖ * Real.exp (-(b * w.re)) := by
    rw [hv]; simp [Complex.norm_exp]
  have hup (w : ℂ) : ‖u (Complex.I * w)‖ ≤ C * Real.exp (b * ‖w‖) := by
    have := hC (Complex.I * w); rwa [norm_mul, Complex.norm_I, one_mul] at this
  have h1 : ‖v (-(Complex.I * z))‖ ≤ M := by
    refine PhragmenLindelof.right_half_plane_of_bounded_on_real hvd.diffContOnCl ⟨1, by norm_num, 2 * |b|, ?_⟩ ?_ (fun x => ?_) (by simpa using hz)
    · refine Asymptotics.IsBigO.of_bound C (.of_forall fun w => ?_)
      rw [hnorm, Real.norm_of_nonneg (Real.exp_pos _).le, Real.rpow_one]
      calc _ ≤ C * Real.exp (b * ‖w‖) * Real.exp (-(b * w.re)) := by gcongr; exact hup w
        _ = C * Real.exp (b * ‖w‖ + -(b * w.re)) := by rw [mul_assoc, ← Real.exp_add]
        _ ≤ C * Real.exp (2 * |b| * ‖w‖) := by
            gcongr
            have h2 : b * ‖w‖ ≤ |b| * ‖w‖ := mul_le_mul_of_nonneg_right (le_abs_self b) (norm_nonneg _)
            have h3 : -(b * w.re) ≤ |b| * ‖w‖ :=
              (neg_le_abs _).trans ((abs_mul _ _).trans_le (mul_le_mul_of_nonneg_left (Complex.abs_re_le_norm w) (abs_nonneg b)))
            linarith
    · refine isBoundedUnder_of_eventually_le (a := C) ?_
      filter_upwards [eventually_ge_atTop 0] with x hx
      have h2 := hup x
      rw [Complex.norm_real, Real.norm_of_nonneg hx] at h2
      rw [hnorm, Complex.ofReal_re]
      calc _ ≤ C * Real.exp (b * x) * Real.exp (-(b * x)) := by gcongr
        _ = C := by rw [mul_assoc, ← Real.exp_add, add_neg_cancel, Real.exp_zero, mul_one]
    · rw [hnorm]
      have h2 : Complex.I * (x * Complex.I) = ((-x : ℝ) : ℂ) := by push_cast; linear_combination (x : ℂ) * Complex.I_mul_I
      rw [h2]
      simpa using hM (-x)
  rw [hnorm] at h1
  have h2 : Complex.I * -(Complex.I * z) = z := by linear_combination (-z) * Complex.I_mul_I
  have h3 : (-(Complex.I * z)).re = z.im := by simp
  rw [h2, h3, Real.exp_neg, ← div_eq_mul_inv, div_le_iff₀ (Real.exp_pos _)] at h1
  exact h1

/-- Moving the line of integration to infinity. -/
theorem integral_eq_zero {j : ℂ → ℂ} {K c ε : ℝ} (hc : 0 < c) (hε : 0 < ε) (hj : ∀ z : ℂ, 0 ≤ z.im → DifferentiableAt ℂ j z)
    (hK : ∀ z : ℂ, 0 ≤ z.im → ‖j z‖ ≤ K * Real.exp (-(c * z.im)) * (1 + (ε * z.re) ^ 2)⁻¹) : ∫ x : ℝ, j x = 0 := by
  have hK0 : 0 ≤ K := by have := (norm_nonneg _).trans (hK 0 le_rfl); simpa using this
  have hsq : Integrable fun x : ℝ => (1 + (ε * x) ^ 2)⁻¹ := integrable_inv_one_add_sq.comp_mul_left' hε.ne'
  have hline (Y : ℝ) (hY : 0 ≤ Y) : Continuous fun x : ℝ => j (x + Y * Complex.I) := by
    refine continuous_iff_continuousAt.2 fun x => ?_
    have h1 : ContinuousAt j (x + Y * Complex.I) := (hj _ (by simpa using hY)).continuousAt
    exact ContinuousAt.comp (f := fun x : ℝ => (x + Y * Complex.I : ℂ)) h1 (by fun_prop)
  have hline_le (Y : ℝ) (hY : 0 ≤ Y) (x : ℝ) : ‖j (x + Y * Complex.I)‖ ≤ K * Real.exp (-(c * Y)) * (1 + (ε * x) ^ 2)⁻¹ := by
    simpa using hK (x + Y * Complex.I) (by simpa using hY)
  have hint (Y : ℝ) (hY : 0 ≤ Y) : Integrable fun x : ℝ => j (x + Y * Complex.I) :=
    (hsq.const_mul (K * Real.exp (-(c * Y)))).mono' (hline Y hY).aestronglyMeasurable (.of_forall (hline_le Y hY))
  -- the integral does not depend on the line
  have hmove (Y : ℝ) (hY : 0 ≤ Y) : ∫ x : ℝ, j x = ∫ x : ℝ, j (x + Y * Complex.I) := by
    have i0 : Integrable fun x : ℝ => j x := by simpa using hint 0 le_rfl
    have t1 := intervalIntegral_tendsto_integral i0 tendsto_neg_atTop_atBot tendsto_id
    have t2 := intervalIntegral_tendsto_integral (hint Y hY) tendsto_neg_atTop_atBot tendsto_id
    have hside (σ : ℝ) (hσ : σ ^ 2 = 1) : Tendsto (fun R : ℝ => ∫ y in (0 : ℝ)..Y, j ((σ * R : ℝ) + y * Complex.I)) atTop (𝓝 0) := by
      have h1 : Tendsto (fun R : ℝ => K * (1 + (ε * R) ^ 2)⁻¹ * |Y - 0|) atTop (𝓝 (K * 0 * |Y - 0|)) := by
        refine ((Tendsto.const_mul K (tendsto_inv_atTop_zero.comp ?_)).mul_const _)
        exact tendsto_atTop_add_const_left _ _ ((tendsto_pow_atTop two_ne_zero).comp (tendsto_id.const_mul_atTop hε))
      rw [mul_zero, zero_mul] at h1
      refine squeeze_zero_norm (fun R => ?_) h1
      refine intervalIntegral.norm_integral_le_of_norm_le_const fun y hy => ?_
      rw [uIoc_of_le hY] at hy
      have h2 := hline_le y hy.1.le (σ * R)
      refine h2.trans ?_
      have h3 : (ε * (σ * R)) ^ 2 = (ε * R) ^ 2 := by rw [mul_pow, mul_pow, hσ]; ring
      rw [h3]
      have h4 : Real.exp (-(c * y)) ≤ 1 := Real.exp_le_one_iff.2 (by have := mul_pos hc hy.1; linarith)
      have h5 : 0 ≤ (1 + (ε * R) ^ 2)⁻¹ := by positivity
      exact mul_le_mul_of_nonneg_right (mul_le_of_le_one_right hK0 h4) h5
    have hrect (R : ℝ) : (∫ x in (-R)..R, j x) - ∫ x in (-R)..R, j (x + Y * Complex.I) =
        Complex.I * (∫ y in (0 : ℝ)..Y, j ((-1 * R : ℝ) + y * Complex.I)) -
          Complex.I * ∫ y in (0 : ℝ)..Y, j ((1 * R : ℝ) + y * Complex.I) := by
      have h1 := Complex.integral_boundary_rect_eq_zero_of_differentiableOn j ((-R : ℝ) : ℂ) ((R : ℂ) + Y * Complex.I) (by
        intro z hz
        have h2 : z.im ∈ uIcc (0 : ℝ) Y := by simpa using hz.2
        rw [uIcc_of_le hY] at h2
        exact (hj z h2.1).differentiableWithinAt)
      simp only [Complex.ofReal_re, Complex.ofReal_im, Complex.add_re, Complex.add_im, Complex.mul_re, Complex.mul_im, Complex.I_re,
        Complex.I_im, mul_zero, mul_one, zero_mul, sub_zero, add_zero, zero_add, Complex.ofReal_zero, smul_eq_mul] at h1
      rw [one_mul, neg_one_mul]
      linear_combination h1
    have t3 := (t1.sub t2)
    have t4 : Tendsto (fun R : ℝ => Complex.I * (∫ y in (0 : ℝ)..Y, j ((-1 * R : ℝ) + y * Complex.I)) -
          Complex.I * ∫ y in (0 : ℝ)..Y, j ((1 * R : ℝ) + y * Complex.I)) atTop (𝓝 (Complex.I * 0 - Complex.I * 0)) :=
      ((hside (-1) (by norm_num)).const_mul _).sub ((hside 1 (by norm_num)).const_mul _)
    rw [sub_self] at t4
    exact sub_eq_zero.1 (tendsto_nhds_unique (t3.congr hrect) t4)
  have hlim : Tendsto (fun Y : ℝ => K * Real.exp (-(c * Y)) * ∫ x : ℝ, (1 + (ε * x) ^ 2)⁻¹) atTop (𝓝 0) := by
    have h1 : Tendsto (fun Y : ℝ => Real.exp (-(c * Y))) atTop (𝓝 0) :=
      Real.tendsto_exp_neg_atTop_nhds_zero.comp (tendsto_id.const_mul_atTop hc)
    have h2 := (h1.const_mul K).mul_const (∫ x : ℝ, (1 + (ε * x) ^ 2)⁻¹)
    rwa [mul_zero, zero_mul] at h2
  rw [← norm_eq_zero]
  refine le_antisymm (ge_of_tendsto hlim ?_) (norm_nonneg _)
  filter_upwards [eventually_ge_atTop 0] with Y hY
  rw [hmove Y hY, ← integral_const_mul]
  exact norm_integral_le_of_norm_le (hsq.const_mul _) (.of_forall (hline_le Y hY))

/-- The regularising factor. -/
noncomputable def reg (ε : ℝ) (z : ℂ) : ℂ := ((1 - ε * Complex.I * z) ^ 2)⁻¹

theorem tendsto_reg (z : ℂ) : Tendsto (fun n : ℕ => reg (1 / ((n : ℝ) + 1)) z) atTop (𝓝 1) := by
  have h1 : Continuous fun ε : ℝ => (1 - ε * Complex.I * z) ^ 2 := by fun_prop
  have h2 : Tendsto (fun ε : ℝ => (1 - ε * Complex.I * z) ^ 2) (𝓝 0) (𝓝 1) := by
    have := h1.tendsto 0
    rwa [Complex.ofReal_zero, zero_mul, zero_mul, sub_zero, one_pow] at this
  have h3 := (h2.inv₀ one_ne_zero).comp (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ))
  rw [inv_one] at h3
  exact h3

theorem norm_reg (ε : ℝ) (z : ℂ) : ‖reg ε z‖ = ((1 + ε * z.im) ^ 2 + (ε * z.re) ^ 2)⁻¹ := by
  rw [reg, norm_inv, norm_pow, ← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
  congr 1
  simp
  ring

theorem norm_reg_le {ε : ℝ} (hε : 0 ≤ ε) {z : ℂ} (hz : 0 ≤ z.im) : ‖reg ε z‖ ≤ (1 + (ε * z.re) ^ 2)⁻¹ := by
  rw [norm_reg]
  gcongr
  nlinarith [mul_nonneg hε hz]

/-- For a function `u` of exponential type `2πa` that is bounded on the line, the Fourier transform of `u(x) (1 - iεx)^{-2}` vanishes on
`(-∞, -a)`. -/
theorem fourier_reg_zero {u : ℂ → ℂ} (hu : Differentiable ℂ u) {C M a : ℝ} (hC : ∀ z, ‖u z‖ ≤ C * Real.exp (2 * π * a * ‖z‖))
    (hM : ∀ x : ℝ, ‖u x‖ ≤ M) {ε : ℝ} (hε : 0 < ε) {ξ : ℝ} (hξ : ξ < -a) : 𝓕 (fun x : ℝ => reg ε x * u x) ξ = 0 := by
  rw [Real.fourier_real_eq_integral_exp_smul]
  have h1 := integral_eq_zero (j := fun z => Complex.exp (-2 * π * ξ * z * Complex.I) * (reg ε z * u z)) (K := M) (c := 2 * π * (-a - ξ))
    (mul_pos Real.two_pi_pos (by linarith)) hε (fun z hz => ?_) fun z hz => ?_
  · rw [← h1]
    refine integral_congr_ae (.of_forall fun x => ?_)
    have h2 : (((-2 * π * x * ξ : ℝ) : ℂ) * Complex.I) = -2 * π * ξ * x * Complex.I := by push_cast; ring
    simp only [h2, smul_eq_mul]
  · have h2 : (1 - ε * Complex.I * z) ^ 2 ≠ 0 := by
      intro h3
      have h4 : ‖reg ε z‖ = 0 := by rw [reg, h3, inv_zero, norm_zero]
      rw [norm_reg] at h4
      have : 0 < (1 + ε * z.im) ^ 2 + (ε * z.re) ^ 2 := by have := mul_nonneg hε.le hz; positivity
      exact (inv_pos.2 this).ne' h4
    have h3 : DifferentiableAt ℂ (reg ε) z := DifferentiableAt.inv (by fun_prop) h2
    exact (by fun_prop : DifferentiableAt ℂ (fun z => Complex.exp (-2 * π * ξ * z * Complex.I)) z).mul (h3.mul (hu z))
  · have h2 := bound_upper hu hC hM hz
    have h3 := norm_reg_le hε.le hz
    have h4 : ‖Complex.exp (-2 * π * ξ * z * Complex.I)‖ = Real.exp (2 * π * ξ * z.im) := by
      rw [Complex.norm_exp]; congr 1
      have : (-2 * π * ξ * z * Complex.I : ℂ) = ((-2 * π * ξ : ℝ) : ℂ) * (z * Complex.I) := by push_cast; ring
      rw [this, Complex.re_ofReal_mul]; simp
    have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM 0)
    rw [norm_mul, norm_mul, h4]
    calc _ ≤ Real.exp (2 * π * ξ * z.im) * ((1 + (ε * z.re) ^ 2)⁻¹ * (M * Real.exp (2 * π * a * z.im))) := by gcongr
      _ = M * (Real.exp (2 * π * ξ * z.im) * Real.exp (2 * π * a * z.im)) * (1 + (ε * z.re) ^ 2)⁻¹ := by ring
      _ = _ := by rw [← Real.exp_add]; congr 3; ring

/-! ### The argument in `L²` -/

theorem vanish {U : H} {u : ℝ → ℂ} (hU : U =ᵐ[volume] u) {r : ℕ → ℝ → ℂ} (hrc : ∀ n, Continuous (r n)) (hr1 : ∀ n x, ‖r n x‖ ≤ 1)
    (hrl : ∀ x, Tendsto (fun n => r n x) atTop (𝓝 1)) (hri : ∀ n, Integrable fun x => r n x * u x) {B : Set ℝ} (hB : MeasurableSet B)
    (h : ∀ n, ∀ ξ ∈ B, 𝓕 (fun x => r n x * u x) ξ = 0) : ∀ᵐ ξ : ℝ, ξ ∈ B → (𝓕 U : H) ξ = 0 := by
  have hPm : MemLp (B.indicator (𝓕 U : H)) 2 volume := (Lp.memLp _).indicator hB.nullMeasurableSet
  let P : H := hPm.toLp
  have hP : P =ᵐ[volume] B.indicator (𝓕 U : H) := MemLp.coeFn_toLp hPm
  set k : H := 𝓕⁻ P with hk
  have hkP : 𝓕 k = P := FourierTransform.fourier_fourierInv_eq _
  have hum : AEStronglyMeasurable u volume := (Lp.aestronglyMeasurable U).congr hU
  have huL : MemLp u 2 volume := (memLp_congr_ae hU).1 (Lp.memLp U)
  have hRm (n : ℕ) : MemLp (fun x => r n x * u x) 2 volume :=
    huL.of_le ((hrc n).aestronglyMeasurable.mul hum) (.of_forall fun x => by
      rw [norm_mul]; exact mul_le_of_le_one_left (norm_nonneg _) (hr1 n x))
  have h1 (n : ℕ) : ∫ x, starRingEnd ℂ (k x) * (r n x * u x) = 0 := by
    have hR : ((hRm n).toLp : H) =ᵐ[volume] fun x => r n x * u x := MemLp.coeFn_toLp (hRm n)
    rw [← inner_ae (EventuallyEq.refl _ _) hR, ← Lp.inner_fourier_eq, hkP, inner_ae hP (fourier_ae hR (hri n))]
    refine integral_eq_zero_of_ae (.of_forall fun x => ?_)
    by_cases hx : x ∈ B
    · simp [h n x hx]
    · simp [hx]
  have hi : Integrable fun x => ‖k x‖ * ‖u x‖ := by
    have := (L2.integrable_inner (𝕜 := ℂ) k U).norm
    refine this.congr ?_
    filter_upwards [hU] with x hx
    rw [RCLike.inner_apply, norm_mul, RCLike.norm_conj, hx, mul_comm]
  have h2 : Tendsto (fun n => ∫ x, starRingEnd ℂ (k x) * (r n x * u x)) atTop (𝓝 (∫ x, starRingEnd ℂ (k x) * (1 * u x))) := by
    refine tendsto_integral_of_dominated_convergence _ (fun n => ?_) hi (fun n => .of_forall fun x => ?_) (.of_forall fun x => ?_)
    · exact (Complex.continuous_conj.comp_aestronglyMeasurable (Lp.aestronglyMeasurable k)).mul
        ((hrc n).aestronglyMeasurable.mul hum)
    · rw [norm_mul, norm_mul, RCLike.norm_conj]
      exact mul_le_mul_of_nonneg_left (mul_le_of_le_one_left (norm_nonneg _) (hr1 n x)) (norm_nonneg _)
    · exact ((hrl x).mul_const _).const_mul _
  simp only [h1, one_mul] at h2
  have h3 := tendsto_nhds_unique h2 tendsto_const_nhds
  rw [← inner_ae (EventuallyEq.refl _ _) hU, ← Lp.inner_fourier_eq, hkP] at h3
  have h4 : ⟪P, 𝓕 U⟫_ℂ = ⟪P, P⟫_ℂ := by
    rw [inner_ae hP (EventuallyEq.refl _ _), inner_ae hP hP]
    refine integral_congr_ae (.of_forall fun x => ?_)
    by_cases hx : x ∈ B
    · simp [hx]
    · simp [hx]
  rw [h4, inner_self_eq_zero] at h3
  rw [h3] at hP
  filter_upwards [hP, Lp.coeFn_zero ℂ 2 (volume : Measure ℝ)] with x a b hx
  rw [b, indicator_of_mem hx] at a
  exact a.symm

/-- The indicator function of `[0, 1]`. -/
noncomputable def w : ℝ → ℂ := (Ioc (0 : ℝ) 1).indicator fun _ => 1

theorem memLp_w (p : ℝ≥0∞) : MemLp w p volume := memLp_indicator_const p measurableSet_Ioc.nullMeasurableSet 1 (.inr (by simp))

theorem integral_w_mul (g : ℝ → ℂ) : ∫ x, w x * g x = ∫ x in (0 : ℝ)..1, g x := by
  rw [intervalIntegral.integral_of_le zero_le_one, ← integral_indicator measurableSet_Ioc]
  refine integral_congr_ae (.of_forall fun x => ?_)
  by_cases hx : x ∈ Ioc (0 : ℝ) 1
  · simp only [w, indicator_of_mem hx, one_mul]
  · simp only [w, indicator_of_notMem hx, zero_mul]

theorem conj_w (x : ℝ) : starRingEnd ℂ (w x) = w x := by
  by_cases hx : x ∈ Ioc (0 : ℝ) 1
  · simp only [w, indicator_of_mem hx, map_one]
  · simp only [w, indicator_of_notMem hx, map_zero]

theorem fourier_w_ne : ∀ᵐ ξ : ℝ, 𝓕 w ξ ≠ 0 := by
  have h0 : volume (range fun n : ℤ => (n : ℝ)) = 0 := (countable_range _).measure_zero _
  filter_upwards [measure_eq_zero_iff_ae_notMem.1 h0] with ξ hξ h1
  have hξ0 : ξ ≠ 0 := fun h => hξ ⟨0, by simp [h]⟩
  rw [Real.fourier_real_eq_integral_exp_smul] at h1
  have h2 : ∫ x, w x * Complex.exp ((-2 * π * ξ * Complex.I) * x) = 0 := by
    rw [← h1]
    refine integral_congr_ae (.of_forall fun x => ?_)
    have h3 : (((-2 * π * x * ξ : ℝ) : ℂ) * Complex.I) = (-2 * π * ξ * Complex.I) * x := by push_cast; ring
    simp only [smul_eq_mul]
    rw [h3, mul_comm]
  have hc : (-2 * π * ξ * Complex.I : ℂ) ≠ 0 := by
    have : (ξ : ℂ) ≠ 0 := by exact_mod_cast hξ0
    have : (π : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
    simp [*]
  rw [integral_w_mul, integral_exp_mul_complex hc, div_eq_zero_iff, or_iff_left hc, Complex.ofReal_zero, mul_zero, Complex.exp_zero,
    sub_eq_zero, Complex.ofReal_one, mul_one, Complex.exp_eq_one_iff] at h2
  obtain ⟨n, hn⟩ := h2
  refine hξ ⟨-n, ?_⟩
  have h3 : (2 * π * Complex.I) * (ξ + n : ℂ) = 0 := by linear_combination -hn
  have h4 := (mul_eq_zero.1 h3).resolve_left Complex.two_pi_I_ne_zero
  have h5 : (ξ : ℂ) = ((-n : ℤ) : ℝ) := by push_cast; linear_combination h4
  exact (Complex.ofReal_injective h5).symm

/-- The function `u(z) = ∫₀¹ f(z + s) ds`. -/
noncomputable def av (f : ℂ → ℂ) (z : ℂ) : ℂ := ∫ s in (0 : ℝ)..1, f (z + s)

theorem differentiable_av {f : ℂ → ℂ} (hf : Differentiable ℂ f) : Differentiable ℂ (av f) := by
  obtain ⟨P, hP⟩ := hf.isExactOn_univ
  have hP' (z : ℂ) : HasDerivAt P (f z) z := hP z (mem_univ z)
  have h1 : av f = fun z => P (z + 1) - P z := by
    ext z
    have h2 (s : ℝ) : HasDerivAt (fun s : ℝ => P (z + s)) (f (z + s)) s := by
      have h3 : HasDerivAt (fun s : ℝ => (z + s : ℂ)) 1 s := by
        simpa using ((hasDerivAt_id s).ofReal_comp).const_add z
      have := (hP' (z + s)).comp s h3
      rwa [mul_one] at this
    have h4 := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := 1) (fun s _ => h2 s)
      ((by have := hf.continuous; fun_prop : Continuous fun s : ℝ => f (z + s)).intervalIntegrable _ _)
    rw [av, h4]; simp
  rw [h1]
  have hPd : Differentiable ℂ P := fun z => (hP' z).differentiableAt
  fun_prop

theorem norm_av_le {f : ℂ → ℂ} {C b : ℝ} (hb : 0 ≤ b) (hC : ∀ z, ‖f z‖ ≤ C * Real.exp (b * ‖z‖)) (z : ℂ) :
    ‖av f z‖ ≤ C * Real.exp b * Real.exp (b * ‖z‖) := by
  have hC0 : 0 ≤ C := by have := (norm_nonneg _).trans (hC 0); simpa using this
  have h1 : ‖av f z‖ ≤ C * Real.exp b * Real.exp (b * ‖z‖) * |1 - 0| := by
    refine intervalIntegral.norm_integral_le_of_norm_le_const fun s hs => ?_
    rw [uIoc_of_le zero_le_one] at hs
    refine (hC _).trans ?_
    rw [mul_assoc, ← Real.exp_add]
    have h2 : ‖z + s‖ ≤ ‖z‖ + 1 := by
      refine (norm_add_le _ _).trans (by gcongr; rw [Complex.norm_real, Real.norm_of_nonneg hs.1.le]; exact hs.2)
    gcongr
    nlinarith
  simpa using h1

theorem inner_w (F W : H) {f : ℝ → ℂ} (hF : F =ᵐ[volume] f) (hW : W =ᵐ[volume] w) (x : ℝ) :
    ⟪W, tr x F⟫_ℂ = ∫ s in (0 : ℝ)..1, f (x + s) := by
  have h1 : tr x F =ᵐ[volume] fun s => f (x + s) := by
    have h2 : (fun s => F (s + x)) =ᵐ[volume] fun s => f (s + x) :=
      (measurePreserving_add_right volume x).quasiMeasurePreserving.ae_eq_comp hF
    filter_upwards [tr_ae x F, h2] with s a b
    rw [a, b, add_comm]
  rw [inner_ae hW h1, ← integral_w_mul]
  simp only [conj_w]

/-- The vanishing of the Fourier transform on one side: `σ = 1` or `σ = -1`. -/
theorem vanish_side {u : ℂ → ℂ} (hu : Differentiable ℂ u) {C M a : ℝ} (huC : ∀ z, ‖u z‖ ≤ C * Real.exp (2 * π * a * ‖z‖))
    (huM : ∀ x : ℝ, ‖u x‖ ≤ M) {U : H} (hU : U =ᵐ[volume] fun x : ℝ => u x) {σ : ℝ} (hσ : σ = 1 ∨ σ = -1) :
    ∀ᵐ ξ : ℝ, ξ ∈ {ξ : ℝ | σ * ξ < -a} → (𝓕 U : H) ξ = 0 := by
  have hσ2 : σ * σ = 1 := by rcases hσ with h | h <;> rw [h] <;> norm_num
  have hreg (ε : ℝ) (x : ℝ) : reg ε ((σ * x : ℝ) : ℂ) = ((1 - ε * Complex.I * (σ * x : ℝ)) ^ 2)⁻¹ := rfl
  have hrle (ε : ℝ) (hε : 0 ≤ ε) (x : ℝ) : ‖reg ε ((σ * x : ℝ) : ℂ)‖ ≤ (1 + (ε * x) ^ 2)⁻¹ := by
    have h1 := norm_reg_le hε (z := ((σ * x : ℝ) : ℂ)) (by simp)
    have h2 : (ε * ((σ * x : ℝ) : ℂ).re) ^ 2 = (ε * x) ^ 2 := by
      rw [Complex.ofReal_re]; linear_combination (ε * x) ^ 2 * hσ2
    rwa [h2] at h1
  have hrc (ε : ℝ) (hε : 0 ≤ ε) : Continuous fun x : ℝ => reg ε ((σ * x : ℝ) : ℂ) := by
    refine Continuous.inv₀ (by fun_prop) fun x h => ?_
    have h1 := norm_reg ε ((σ * x : ℝ) : ℂ)
    rw [hreg, h, inv_zero, norm_zero, Complex.ofReal_im, mul_zero, add_zero] at h1
    have : 0 < (1 : ℝ) ^ 2 + (ε * ((σ * x : ℝ) : ℂ).re) ^ 2 := by positivity
    exact (inv_pos.2 this).ne h1
  have hε0 (n : ℕ) : 0 < 1 / ((n : ℝ) + 1) := by positivity
  refine vanish hU (r := fun n x => reg (1 / ((n : ℝ) + 1)) ((σ * x : ℝ) : ℂ)) (fun n => hrc _ (hε0 n).le) (fun n x => ?_) (fun x => ?_)
    (fun n => ?_) (measurableSet_lt (by fun_prop) measurable_const) fun n ξ hξ => ?_
  · refine (hrle _ (hε0 n).le x).trans (inv_le_one_of_one_le₀ (by nlinarith [sq_nonneg (1 / ((n : ℝ) + 1) * x)]))
  · exact tendsto_reg _
  · have hm : Integrable fun x : ℝ => (1 + (1 / ((n : ℝ) + 1) * x) ^ 2)⁻¹ * M :=
      (integrable_inv_one_add_sq.comp_mul_left' (hε0 n).ne').mul_const M
    have hcu : Continuous fun x : ℝ => u x := hu.continuous.comp Complex.continuous_ofReal
    refine hm.mono' ((hrc _ (hε0 n).le).mul hcu).aestronglyMeasurable (.of_forall fun x => ?_)
    rw [norm_mul]
    exact mul_le_mul (hrle _ (hε0 n).le x) (huM x) (norm_nonneg _) (by positivity)
  · -- apply the result to `u(σ z)`
    have h1 := fourier_reg_zero (u := fun z => u (σ * z)) (hu.comp (by fun_prop)) (C := C) (M := M) (a := a) (ξ := σ * ξ)
      (fun z => by
        have h2 := huC (σ * z)
        have h3 : ‖(σ : ℂ)‖ = 1 := by rcases hσ with h | h <;> rw [h] <;> simp
        rwa [norm_mul, h3, one_mul] at h2)
      (fun x => by have h2 := huM (σ * x); push_cast at h2; exact h2) (hε0 n) hξ
    rw [Real.fourier_real_eq_integral_exp_smul] at h1 ⊢
    rcases hσ with h | h
    · rw [← h1]
      refine integral_congr_ae (.of_forall fun x => ?_)
      simp [h]
    · rw [← h1, ← integral_neg_eq_self]
      refine integral_congr_ae (.of_forall fun x => ?_)
      simp [h]

set_option maxHeartbeats 1000000 in
/-- The Fourier transform of a function of exponential type `2πa` vanishes outside of `[-a, a]`. -/
theorem fourier_zero {f : ℂ → ℂ} (hf : Differentiable ℂ f) {C a : ℝ} (ha : 0 ≤ a) (hC : ∀ z, ‖f z‖ ≤ C * Real.exp (2 * π * a * ‖z‖))
    {F : H} (hF : F =ᵐ[volume] fun x : ℝ => f x) : ∀ᵐ ξ : ℝ, ξ ∉ Icc (-a) a → (𝓕 F : H) ξ = 0 := by
  let W : H := (memLp_w 2).toLp
  have hW : W =ᵐ[volume] w := MemLp.coeFn_toLp (memLp_w 2)
  have hwi : Integrable w := memLp_one_iff_integrable.1 (memLp_w 1)
  have hWf := fourier_ae hW hwi
  -- `u` is bounded on the real line
  have hu := differentiable_av hf
  have huC := norm_av_le (by positivity) hC
  have huW (x : ℝ) : av f x = ⟪W, tr x F⟫_ℂ := by rw [inner_w F W hF hW]; simp [av]
  have huM (x : ℝ) : ‖av f x‖ ≤ ‖W‖ * ‖F‖ := by
    rw [huW]; refine (norm_inner_le_norm _ _).trans ?_
    rw [(tr x).norm_map]
  -- its Fourier transform
  set Q : ℝ → ℂ := fun ξ => starRingEnd ℂ (𝓕 w ξ) * (𝓕 F : H) ξ with hQ
  have hwc : Continuous (𝓕 w) := continuous_fourier hwi
  have hwb (ξ : ℝ) : ‖𝓕 w ξ‖ ≤ 1 := by
    rw [Real.fourier_real_eq_integral_exp_smul]
    refine (norm_integral_le_integral_norm _).trans ?_
    have h1 (x : ℝ) : ‖Complex.exp (((-2 * π * x * ξ : ℝ) : ℂ) * Complex.I) • w x‖ = (Ioc (0 : ℝ) 1).indicator (fun _ => 1) x := by
      rw [norm_smul, Complex.norm_exp_ofReal_mul_I, one_mul, w, norm_indicator_eq_indicator_norm]; simp
    simp only [h1]
    rw [integral_indicator measurableSet_Ioc]; simp
  have hQi : Integrable Q := by
    have := L2.integrable_inner (𝕜 := ℂ) (𝓕 W : H) (𝓕 F : H)
    refine this.congr ?_
    filter_upwards [hWf] with x hx
    rw [RCLike.inner_apply, hx, mul_comm]
  have hQL : MemLp Q 2 volume := (Lp.memLp (𝓕 F : H)).of_le
    ((Complex.continuous_conj.comp hwc).aestronglyMeasurable.mul (Lp.aestronglyMeasurable _)) (.of_forall fun x => by
      rw [hQ, norm_mul, RCLike.norm_conj]; exact mul_le_of_le_one_left (norm_nonneg _) (hwb x))
  have hQe : (hQL.toLp : H) =ᵐ[volume] Q := MemLp.coeFn_toLp hQL
  let U : H := 𝓕⁻ (hQL.toLp : H)
  have hUQ : 𝓕 U = hQL.toLp := FourierTransform.fourier_fourierInv_eq _
  have hU : U =ᵐ[volume] fun x : ℝ => av f x := by
    refine (fourierInv_ae hQe hQi).trans (.of_forall fun x => ?_)
    change _ = av f x
    rw [huW, ← Lp.inner_fourier_eq, fourier_tr, inner_ae hWf (mo_ae x _), Real.fourierInv_eq']
    refine integral_congr_ae (.of_forall fun ξ => ?_)
    have h1 : Complex.exp (((2 * π * inner ℝ ξ x : ℝ) : ℂ) * Complex.I) = ch x ξ := by
      rw [ch]; congr 1; simp; ring
    simp only [h1, smul_eq_mul, hQ]; ring
  have key (σ : ℝ) (hσ : σ = 1 ∨ σ = -1) : ∀ᵐ ξ : ℝ, ξ ∈ {ξ : ℝ | σ * ξ < -a} → (𝓕 U : H) ξ = 0 :=
    vanish_side hu huC huM hU hσ
  filter_upwards [key 1 (.inl rfl), key (-1) (.inr rfl), hQe, fourier_w_ne] with ξ h1 h2 h3 h4 hξ
  rw [hUQ, h3] at h1 h2
  have h5 : Q ξ = 0 := by
    rw [mem_Icc, not_and_or, not_le, not_le] at hξ
    rcases hξ with h | h
    · exact h1 (by simpa using h)
    · exact h2 (by simpa using h)
  rcases mul_eq_zero.1 h5 with h | h
  · exact absurd ((map_eq_zero _).1 h) h4
  · exact h

/-! ### The theorem -/

/-- The function `∫_{-a}^{a} F(t) e^{2πitz} dt` is entire. -/
theorem differentiable_int {a : ℝ} {F : ℝ → ℂ} (hF : IntegrableOn F (Icc (-a) a)) :
    Differentiable ℂ fun z : ℂ => ∫ t in Icc (-a) a, F t * Complex.exp (2 * π * t * z * Complex.I) := by
  intro z₀
  have hm (z : ℂ) : Integrable (fun t : ℝ => F t * Complex.exp (2 * π * t * z * Complex.I)) (volume.restrict (Icc (-a) a)) := by
    have h1 : ContinuousOn (fun t : ℝ => Complex.exp (2 * π * t * z * Complex.I)) (Icc (-a) a) := by fun_prop
    exact hF.mul_continuousOn h1 isCompact_Icc
  set K := 2 * π * |a| * Real.exp (2 * π * |a| * (‖z₀‖ + 1)) with hK
  have h := hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := volume.restrict (Icc (-a) a)) (x₀ := z₀) (s := Metric.ball z₀ 1)
    (F := fun (z : ℂ) (t : ℝ) => F t * Complex.exp (2 * π * t * z * Complex.I))
    (F' := fun (z : ℂ) (t : ℝ) => F t * (2 * π * t * Complex.I * Complex.exp (2 * π * t * z * Complex.I)))
    (bound := fun t => ‖F t‖ * K) (Metric.ball_mem_nhds _ one_pos) (.of_forall fun z => (hm z).aestronglyMeasurable) (hm z₀)
    (hF.aestronglyMeasurable.mul (by fun_prop : Continuous fun t : ℝ =>
      2 * π * t * Complex.I * Complex.exp (2 * π * t * z₀ * Complex.I)).aestronglyMeasurable) ?_ (hF.norm.mul_const K) ?_
  · exact h.2.differentiableAt
  · refine (ae_restrict_iff' measurableSet_Icc).2 (.of_forall fun t ht z hz => ?_)
    have ht' : |t| ≤ |a| := (abs_le.2 ht).trans (le_abs_self a)
    have hz' : ‖z‖ ≤ ‖z₀‖ + 1 := by
      have h1 := norm_add_le (z - z₀) z₀
      rw [sub_add_cancel] at h1
      have h2 : ‖z - z₀‖ < 1 := by rwa [Metric.mem_ball, dist_eq_norm] at hz
      linarith
    rw [norm_mul, norm_mul]
    refine mul_le_mul_of_nonneg_left ?_ (norm_nonneg _)
    have h1 : ‖(2 * π * t * Complex.I : ℂ)‖ = 2 * π * |t| := by simp [abs_of_pos Real.pi_pos]
    rw [h1]
    refine mul_le_mul (by gcongr) ((Complex.norm_exp_le_exp_norm _).trans (Real.exp_le_exp.2 ?_)) (norm_nonneg _) (by positivity)
    have h2 : ‖(2 * π * t * z * Complex.I : ℂ)‖ = 2 * π * |t| * ‖z‖ := by simp [abs_of_pos Real.pi_pos]
    rw [h2]; gcongr
  · refine .of_forall fun t z _ => ?_
    have h1 : HasDerivAt (fun z : ℂ => (2 * π * t * z * Complex.I : ℂ)) (2 * π * t * Complex.I) z := by
      simpa using ((hasDerivAt_id z).const_mul (2 * π * t : ℂ)).mul_const Complex.I
    exact (h1.cexp.const_mul (F t)).congr_deriv (by ring)

theorem fourierInv_indicator (a : ℝ) (F : ℝ → ℂ) (x : ℝ) :
    𝓕⁻ ((Icc (-a) a).indicator F) x = ∫ t in Icc (-a) a, F t * Complex.exp (2 * π * t * (x : ℂ) * Complex.I) := by
  rw [Real.fourierInv_eq', ← integral_indicator measurableSet_Icc]
  refine integral_congr_ae (.of_forall fun t => ?_)
  have h1 : Complex.exp (((2 * π * inner ℝ t x : ℝ) : ℂ) * Complex.I) = Complex.exp (2 * π * t * (x : ℂ) * Complex.I) := by
    congr 1; simp; ring
  by_cases ht : t ∈ Icc (-a) a
  · simp only [h1, indicator_of_mem ht, smul_eq_mul]; ring
  · simp only [indicator_of_notMem ht, smul_zero]

set_option maxHeartbeats 1000000 in
/-- Q1119094, **Paley-Wiener theorem**: let `a ≥ 0`. A function `f : ℂ → ℂ` is entire, satisfies `|f(z)| ≤ C e^{2πa|z|}` for some constant
`C`, and is square integrable on the real line, if and only if there is `F ∈ L²(-a, a)` with `f(z) = ∫_{-a}^{a} F(t) e^{2πitz} dt` for all
`z`. -/
theorem paley_wiener {a : ℝ} (ha : 0 ≤ a) (f : ℂ → ℂ) :
    (Differentiable ℂ f ∧ (∃ C : ℝ, ∀ z, ‖f z‖ ≤ C * Real.exp (2 * π * a * ‖z‖)) ∧ MemLp (fun x : ℝ => f x) 2 volume) ↔
      ∃ F : ℝ → ℂ, MemLp F 2 (volume.restrict (Icc (-a) a)) ∧
        ∀ z : ℂ, f z = ∫ t in Icc (-a) a, F t * Complex.exp (2 * π * t * z * Complex.I) := by
  constructor
  · rintro ⟨hf, ⟨C, hC⟩, h2⟩
    have hF₀ : (h2.toLp : H) =ᵐ[volume] fun x : ℝ => f x := MemLp.coeFn_toLp h2
    have h0 := fourier_zero hf ha hC hF₀
    set F : H := 𝓕 (h2.toLp : H) with hF
    have hFm : MemLp F 2 (volume.restrict (Icc (-a) a)) := (Lp.memLp F).restrict _
    have hFi : IntegrableOn F (Icc (-a) a) := hFm.integrable one_le_two
    refine ⟨F, hFm, ?_⟩
    have hind : F =ᵐ[volume] (Icc (-a) a).indicator F := by
      filter_upwards [h0] with x hx
      by_cases hxa : x ∈ Icc (-a) a
      · rw [indicator_of_mem hxa]
      · rw [indicator_of_notMem hxa, hx hxa]
    have hGi : Integrable ((Icc (-a) a).indicator F) := hFi.integrable_indicator measurableSet_Icc
    have h1 := fourierInv_ae hind hGi
    have h3 : 𝓕⁻ F = h2.toLp := FourierTransform.fourierInv_fourier_eq _
    rw [h3] at h1
    have h4 : (fun x : ℝ => f x) = 𝓕⁻ ((Icc (-a) a).indicator F) :=
      (Continuous.ae_eq_iff_eq volume (hf.continuous.comp Complex.continuous_ofReal) (continuous_fourierInv hGi)).1 (hF₀.symm.trans h1)
    have hE := differentiable_int hFi
    have h5 : f = fun z : ℂ => ∫ t in Icc (-a) a, F t * Complex.exp (2 * π * t * z * Complex.I) := by
      refine AnalyticOnNhd.eq_of_frequently_eq (z₀ := 0) (fun z _ => hf.analyticAt z) (fun z _ => hE.analyticAt z) ?_
      have h6 : Tendsto (fun n : ℕ => ((1 / ((n : ℝ) + 1) : ℝ) : ℂ)) atTop (𝓝[≠] 0) := by
        refine tendsto_nhdsWithin_iff.2 ⟨?_, .of_forall fun n => ?_⟩
        · have := (Complex.continuous_ofReal.tendsto 0).comp (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ))
          rwa [Complex.ofReal_zero] at this
        · have : (0 : ℝ) < 1 / ((n : ℝ) + 1) := by positivity
          exact Complex.ofReal_ne_zero.2 this.ne'
      refine h6.frequently (Eventually.frequently (.of_forall fun n => ?_))
      exact (congrFun h4 _).trans (fourierInv_indicator a F _)
    exact fun z => congrFun h5 z
  · rintro ⟨F, hF, hf⟩
    have hFi : IntegrableOn F (Icc (-a) a) := hF.integrable one_le_two
    have hf' : f = fun z => _ := funext hf
    refine ⟨hf' ▸ differentiable_int hFi, ⟨∫ t in Icc (-a) a, ‖F t‖, fun z => ?_⟩, ?_⟩
    · rw [hf, ← integral_mul_const]
      refine norm_integral_le_of_norm_le (hFi.norm.mul_const _) ((ae_restrict_iff' measurableSet_Icc).2 (.of_forall fun t ht => ?_))
      rw [norm_mul]
      refine mul_le_mul_of_nonneg_left ((Complex.norm_exp_le_exp_norm _).trans (Real.exp_le_exp.2 ?_)) (norm_nonneg _)
      have h2 : ‖(2 * π * t * z * Complex.I : ℂ)‖ = 2 * π * |t| * ‖z‖ := by simp [abs_of_pos Real.pi_pos]
      rw [h2]
      have : |t| ≤ a := abs_le.2 ht
      gcongr
    · have hG : MemLp ((Icc (-a) a).indicator F) 2 volume := (memLp_indicator_iff_restrict measurableSet_Icc.nullMeasurableSet).2 hF
      have hGi : Integrable ((Icc (-a) a).indicator F) := hFi.integrable_indicator measurableSet_Icc
      have h1 := fourierInv_ae (MemLp.coeFn_toLp hG : (hG.toLp : H) =ᵐ[volume] _) hGi
      refine (memLp_congr_ae (h1.trans (.of_forall fun x => ?_))).1 (Lp.memLp _)
      rw [fourierInv_indicator]; exact (hf _).symm

end Thousand.PaleyWiener
