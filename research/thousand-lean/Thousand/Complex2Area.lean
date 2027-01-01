import Mathlib.Analysis.Complex.OpenMapping
import Mathlib.Analysis.Calculus.SmoothSeries
import Mathlib.Analysis.Fourier.AddCircle
import Mathlib.Analysis.SpecialFunctions.PolarCoord
import Mathlib.MeasureTheory.Function.Jacobian
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls
import Thousand.ComplexMittagLeffler

/-!
# The area theorem

Let `g(z) = 1/z + a₀ + a₁ z + …` be injective on the punctured unit disc. The image of the annulus `r < |z| < ρ` has
the area `∫ |g'|²`, which Parseval's identity expresses by the coefficients. For small `r` the image of the circle
`|z| = r` is very close to the ellipse `a₀ + 1/z + a₁ z`, and the image of the annulus lies inside a slightly larger
ellipse, whose area is at most `π (1/r + C r²)²`. The theorem follows with `r → 0` and `ρ → 1`.
-/

set_option autoImplicit false

open MeasureTheory Filter Topology Set Metric Complex
open scoped ComplexConjugate ENNReal

namespace Thousand.Area

/-! ### Linear maps of the plane -/

theorem det_lin (c b : ℂ) (T : ℂ →L[ℝ] ℂ) (hT : ∀ u, T u = c * u + b * conj u) :
    T.det = ‖c‖ ^ 2 - ‖b‖ ^ 2 := by
  rw [ContinuousLinearMap.det, ← LinearMap.det_toMatrix Complex.basisOneI, Matrix.det_fin_two]
  simp only [LinearMap.toMatrix_apply, Complex.coe_basisOneI, Complex.coe_basisOneI_repr, ContinuousLinearMap.coe_coe,
    Matrix.cons_val_zero, Matrix.cons_val_one, hT, ← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
  simp
  ring

/-- The map `u ↦ u + b * conj u`, whose image of a disc is an ellipse. -/
noncomputable def ell (b : ℂ) : ℂ →L[ℝ] ℂ :=
  ContinuousLinearMap.id ℝ ℂ + (ContinuousLinearMap.mul ℝ ℂ b).comp (Complex.conjCLE : ℂ →L[ℝ] ℂ)

theorem ell_apply (b u : ℂ) : ell b u = u + b * conj u := by simp [ell]

theorem ell_surjective {b : ℂ} (hb : ‖b‖ ≤ 1 / 2) : Function.Surjective (ell b) := by
  intro x
  have h1 : (1 - b * conj b : ℂ) ≠ 0 := by
    intro h
    have h2 : b * conj b = 1 := (sub_eq_zero.1 h).symm
    have h3 := congrArg norm h2
    rw [norm_mul, Complex.norm_conj, norm_one] at h3
    nlinarith [norm_nonneg b]
  have h2 : conj (1 - b * conj b : ℂ) = 1 - b * conj b := by simp [mul_comm]
  refine ⟨(x - b * conj x) / (1 - b * conj b), ?_⟩
  rw [ell_apply, map_div₀, h2]
  simp only [map_sub, map_mul, Complex.conj_conj]
  field_simp
  ring

theorem norm_ell_ge {b : ℂ} (hb : ‖b‖ ≤ 1 / 2) (u : ℂ) : ‖u‖ / 2 ≤ ‖ell b u‖ := by
  rw [ell_apply]
  have h1 := norm_sub_norm_le u (-(b * conj u))
  rw [sub_neg_eq_add, norm_neg, norm_mul, Complex.norm_conj] at h1
  nlinarith [norm_nonneg u]

/-- The area of an ellipse. -/
theorem volume_ellipse_le {b : ℂ} (hb : ‖b‖ ≤ 1 / 2) (w : ℂ) {R : ℝ} (hR : 0 ≤ R) :
    volume ((fun u => w + ell b u) '' closedBall 0 R) ≤ ENNReal.ofReal (Real.pi * R ^ 2) := by
  have h1 : (fun u => w + ell b u) '' closedBall 0 R = (fun x => w + x) '' (ell b '' closedBall 0 R) := by
    rw [image_image]
  rw [h1, image_add_left, measure_preimage_add, Measure.addHaar_image_continuousLinearMap,
    Complex.volume_closedBall, show LinearMap.det (ell b : ℂ →ₗ[ℝ] ℂ) = (ell b).det from rfl,
    det_lin 1 b (ell b) fun u => by rw [ell_apply, one_mul]]
  have h2 : |‖(1 : ℂ)‖ ^ 2 - ‖b‖ ^ 2| ≤ 1 := by
    rw [norm_one, abs_le]; constructor <;> nlinarith [norm_nonneg b]
  calc _ ≤ 1 * (ENNReal.ofReal R ^ 2 * NNReal.pi) := by
        gcongr; exact ENNReal.ofReal_le_one.2 h2
    _ = _ := by
        rw [one_mul, mul_comm, ENNReal.ofReal_mul Real.pi_pos.le, ENNReal.ofReal_pow hR]
        congr 1
        rw [← NNReal.coe_real_pi, ENNReal.ofReal_coe_nnreal]

/-! ### Power series -/

section Series
variable {a : ℕ → ℂ} (ha : ∀ z : ℂ, 0 < ‖z‖ → ‖z‖ < 1 → Summable fun n => a n * z ^ n)
include ha

theorem summable_norm_coeff {ρ : ℝ} (h0 : 0 ≤ ρ) (h1 : ρ < 1) : Summable fun n => ‖a n‖ * ρ ^ n := by
  have h2 := (ha (((ρ + 1) / 2 : ℝ) : ℂ) (by rw [Complex.norm_real, Real.norm_of_nonneg (by linarith)]; linarith)
    (by rw [Complex.norm_real, Real.norm_of_nonneg (by linarith)]; linarith)).norm
  refine h2.of_nonneg_of_le (fun n => by positivity) fun n => ?_
  rw [norm_mul, norm_pow, Complex.norm_real, Real.norm_of_nonneg (by linarith : (0 : ℝ) ≤ (ρ + 1) / 2)]
  gcongr
  linarith

theorem summable_norm_deriv {ρ : ℝ} (h0 : 0 ≤ ρ) (h1 : ρ < 1) :
    Summable fun n : ℕ => n * ‖a n‖ * ρ ^ (n - 1) := by
  have h2 : ∀ m : ℕ, ((m : ℝ) + 1) * ρ ^ m * ((ρ + 1) / 2 - ρ) ≤ ((ρ + 1) / 2) ^ (m + 1) := by
    intro m
    induction m with
    | zero => simp; linarith
    | succ m ih =>
      have h3 : ρ ^ (m + 1) ≤ ((ρ + 1) / 2) ^ (m + 1) := by gcongr; linarith
      have h4 := mul_le_mul_of_nonneg_left ih h0
      have h5 := mul_le_mul_of_nonneg_right h3 (by linarith : 0 ≤ (ρ + 1) / 2 - ρ)
      push_cast
      calc _ = ρ * (((m : ℝ) + 1) * ρ ^ m * ((ρ + 1) / 2 - ρ)) + ρ ^ (m + 1) * ((ρ + 1) / 2 - ρ) := by ring
        _ ≤ ρ * ((ρ + 1) / 2) ^ (m + 1) + ((ρ + 1) / 2) ^ (m + 1) * ((ρ + 1) / 2 - ρ) := add_le_add h4 h5
        _ = _ := by ring
  have h3 := (summable_norm_coeff ha (by linarith : 0 ≤ (ρ + 1) / 2) (by linarith)).mul_right ((ρ + 1) / 2 - ρ)⁻¹
  refine h3.of_nonneg_of_le (fun n => by positivity) fun n => ?_
  rcases n with _ | m
  · simp; exact mul_nonneg (norm_nonneg _) (inv_nonneg.2 (by linarith))
  · rw [← div_eq_mul_inv, le_div_iff₀ (by linarith)]
    have := mul_le_mul_of_nonneg_left (h2 m) (norm_nonneg (a (m + 1)))
    push_cast
    linarith

theorem hasDerivAt_series {z : ℂ} (hz : ‖z‖ < 1) :
    HasDerivAt (fun z => ∑' n, a n * z ^ n) (∑' n : ℕ, a n * (n * z ^ (n - 1))) z := by
  have h0 := norm_nonneg z
  set σ := (‖z‖ + 1) / 2 with hσ
  have hσ0 : 0 < σ := by linarith
  have hσ1 : σ < 1 := by linarith
  have hzσ : z ∈ ball (0 : ℂ) σ := by rw [mem_ball_zero_iff]; linarith
  have hsum0 : Summable fun n => a n * (0 : ℂ) ^ n :=
    summable_of_ne_finset_zero (s := {0}) fun n hn => by simp at hn; simp [hn]
  have hbd (n : ℕ) (y : ℂ) (hy : y ∈ ball (0 : ℂ) σ) : ‖a n * (n * y ^ (n - 1))‖ ≤ n * ‖a n‖ * σ ^ (n - 1) := by
    rw [norm_mul, norm_mul, norm_pow, Complex.norm_natCast]
    have : ‖y‖ ≤ σ := (mem_ball_zero_iff.1 hy).le
    calc _ ≤ ‖a n‖ * (n * σ ^ (n - 1)) := by gcongr
      _ = _ := by ring
  have hder (n : ℕ) (y : ℂ) (_ : y ∈ ball (0 : ℂ) σ) :
      HasDerivAt (fun z : ℂ => a n * z ^ n) (a n * (n * y ^ (n - 1))) y :=
    (hasDerivAt_pow n y).const_mul (a n)
  have h1 := hasDerivAt_tsum_of_isPreconnected (g := fun n (z : ℂ) => a n * z ^ n)
    (summable_norm_deriv ha hσ0.le hσ1) isOpen_ball
    (convex_ball (0 : ℂ) σ).isPreconnected hder hbd (mem_ball_self hσ0) hsum0 hzσ
  convert h1 using 1

/-- The remainder of the series after the linear term. -/
theorem exists_remainder : ∃ C, 0 ≤ C ∧ ∀ z : ℂ, ‖z‖ ≤ 1 / 2 →
    ‖(∑' n, a n * z ^ n) - (a 0 + a 1 * z)‖ ≤ C * ‖z‖ ^ 2 := by
  have h1 := summable_norm_coeff ha (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num)
  have h2 : Summable fun n => ‖a (n + 2)‖ * (1 / 2) ^ n := by
    have := ((summable_nat_add_iff 2).2 h1).mul_right 4
    refine this.congr fun n => ?_
    rw [pow_add]; ring
  refine ⟨∑' n, ‖a (n + 2)‖ * (1 / 2) ^ n, tsum_nonneg fun n => by positivity, fun z hz => ?_⟩
  have h3 : Summable fun n => a n * z ^ n :=
    .of_norm_bounded h1 fun n => by rw [norm_mul, norm_pow]; gcongr
  rw [← h3.sum_add_tsum_nat_add 2]
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, pow_zero, mul_one, pow_one, zero_add, add_sub_cancel_left]
  have h4 : ∀ n, ‖a (n + 2) * z ^ (n + 2)‖ ≤ ‖a (n + 2)‖ * (1 / 2) ^ n * ‖z‖ ^ 2 := fun n => by
    rw [norm_mul, norm_pow, pow_add, ← mul_assoc]; gcongr
  rw [← tsum_mul_right]
  exact tsum_of_norm_bounded (h2.mul_right _).hasSum h4

end Series

/-- **Bessel's inequality** for a power series on a circle. -/
theorem bessel {d : ℕ → ℂ} {s : ℝ} (hs : 0 ≤ s) (hd : Summable fun n => ‖d n‖ * s ^ n) (N : ℕ) :
    2 * Real.pi * ∑ n ∈ Finset.range N, ‖d n‖ ^ 2 * s ^ (2 * n) ≤
      ∫ θ in -Real.pi..Real.pi, ‖∑' n, d n * (s * exp (θ * I)) ^ n‖ ^ 2 := by
  have hpi := Real.pi_pos
  have hab : -Real.pi < Real.pi := by linarith
  set F : ℝ → ℂ := fun θ => ∑' n, d n * (s * exp (θ * I)) ^ n with hF
  have hbd (n : ℕ) (θ : ℝ) : ‖d n * (s * exp (θ * I)) ^ n‖ ≤ ‖d n‖ * s ^ n := by
    rw [norm_mul, norm_pow, norm_mul, Complex.norm_exp_ofReal_mul_I, Complex.norm_real, Real.norm_of_nonneg hs, mul_one]
  have hFc : Continuous F := continuous_tsum (fun n => by fun_prop) hd hbd
  have hL2 : MemLp F 2 (volume.restrict (Ioc (-Real.pi) Real.pi)) := by
    refine (memLp_two_iff_integrable_sq_norm hFc.aestronglyMeasurable).2 ?_
    exact ((hFc.norm.pow 2).integrableOn_Icc).mono_set Ioc_subset_Icc_self
  have hP := hasSum_sq_fourierCoeffOn hab hL2
  have hco (k : ℕ) : AddCircle.fourierCoeffOn hab F k = d k * s ^ k := by
    rw [AddCircle.fourierCoeffOn_eq_integral]
    have h1 (x : ℝ) : AddCircle.fourier (-(k : ℤ)) (x : AddCircle (Real.pi - -Real.pi)) • F x =
        ∑' n, d n * s ^ n * exp (((n : ℂ) - k) * I * x) := by
      rw [smul_eq_mul, hF, ← tsum_mul_left]
      congr 1; ext n
      rw [AddCircle.fourier_coe_apply, mul_pow, ← Complex.exp_nat_mul, ← mul_assoc (d n), mul_comm, mul_assoc,
        ← Complex.exp_add]
      congr 2
      have : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast hpi.ne'
      push_cast
      field_simp
      ring
    have h2 (n : ℕ) : ∫ x in -Real.pi..Real.pi, d n * s ^ n * exp (((n : ℂ) - k) * I * x) =
        if n = k then d k * s ^ k * (2 * Real.pi) else 0 := by
      rw [intervalIntegral.integral_const_mul]
      split_ifs with h
      · subst h; simp [two_mul]
      · have h3 : ((n : ℂ) - k) ≠ 0 := sub_ne_zero.2 (by exact_mod_cast h)
        rw [integral_exp_mul_complex (mul_ne_zero h3 I_ne_zero)]
        have h4 : exp (((n : ℂ) - k) * I * (Real.pi : ℝ)) = exp (((n : ℂ) - k) * I * ((-Real.pi : ℝ) : ℂ)) := by
          rw [Complex.exp_eq_exp_iff_exists_int]
          refine ⟨(n : ℤ) - k, ?_⟩
          push_cast; ring
        rw [h4, sub_self, zero_div, mul_zero]
    have h5 : HasSum (fun n => ∫ x in -Real.pi..Real.pi, d n * s ^ n * exp (((n : ℂ) - k) * I * x))
        (∫ x in -Real.pi..Real.pi, ∑' n, d n * s ^ n * exp (((n : ℂ) - k) * I * x)) := by
      refine intervalIntegral.hasSum_integral_of_dominated_convergence (fun n _ => ‖d n‖ * s ^ n)
        (fun n => by fun_prop) (fun n => .of_forall fun x _ => ?_) (.of_forall fun x _ => hd) (by simp)
        (.of_forall fun x _ => ?_)
      all_goals
        have hn : ∀ n : ℕ, ‖d n * (s : ℂ) ^ n * exp (((n : ℂ) - k) * I * x)‖ ≤ ‖d n‖ * s ^ n := fun n => by
          rw [norm_mul, norm_mul, norm_pow, Complex.norm_real, Real.norm_of_nonneg hs,
            show ((n : ℂ) - k) * I * x = ((((n : ℝ) - k) * x : ℝ) : ℂ) * I by push_cast; ring,
            Complex.norm_exp_ofReal_mul_I, mul_one]
      · exact hn n
      · exact (Summable.of_norm_bounded hd hn).hasSum
    simp_rw [h1]
    rw [← h5.tsum_eq]
    simp_rw [h2]
    rw [tsum_ite_eq, Complex.real_smul]
    have : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast hpi.ne'
    push_cast
    field_simp
    ring
  have h6 : ∑ n ∈ Finset.range N, ‖d n‖ ^ 2 * s ^ (2 * n) ≤
      (Real.pi - -Real.pi)⁻¹ • ∫ x in -Real.pi..Real.pi, ‖F x‖ ^ 2 := by
    have := sum_le_hasSum ((Finset.range N).map Nat.castEmbedding) (fun i _ => by positivity) hP
    rw [Finset.sum_map] at this
    refine le_trans (Finset.sum_le_sum fun n _ => ?_) this
    change _ ≤ ‖AddCircle.fourierCoeffOn hab F (n : ℤ)‖ ^ 2
    rw [hco, norm_mul, norm_pow, Complex.norm_real, Real.norm_of_nonneg hs, mul_pow, ← pow_mul, mul_comm n]
  rw [smul_eq_mul, sub_neg_eq_add, ← two_mul, inv_mul_eq_div, le_div_iff₀ (by positivity)] at h6
  linarith

/-! ### Integration in polar coordinates -/

/-- The lower bound for the integral over a circle, as a function of the radius. -/
noncomputable def phi (a : ℕ → ℂ) (N : ℕ) (s : ℝ) : ℝ := 2 * Real.pi * (s⁻¹ ^ 3 +
    ∑ n ∈ Finset.range N, (n : ℝ) ^ 2 * ‖a n‖ ^ 2 * s ^ (2 * n - 1))

theorem phi_nonneg (a : ℕ → ℂ) {s : ℝ} (hs : 0 < s) (N : ℕ) : 0 ≤ phi a N s := by
  have := Real.pi_pos
  exact mul_nonneg (by positivity) (add_nonneg (by positivity) (Finset.sum_nonneg fun n _ => by positivity))

theorem continuousOn_phi (a : ℕ → ℂ) {r ρ : ℝ} (hr : 0 < r) (N : ℕ) : ContinuousOn (phi a N) (Icc r ρ) := by
  have h1 : ContinuousOn (fun s : ℝ => s⁻¹ ^ 3) (Icc r ρ) :=
    (continuousOn_inv₀.mono fun s (hs : s ∈ Icc r ρ) => (hr.trans_le hs.1).ne').pow 3
  have h2 : Continuous fun s : ℝ => ∑ n ∈ Finset.range N, (n : ℝ) ^ 2 * ‖a n‖ ^ 2 * s ^ (2 * n - 1) :=
    continuous_finsetSum _ fun n _ => continuous_const.mul (continuous_pow _)
  exact continuousOn_const.mul (h1.add h2.continuousOn)

theorem integral_phi (a : ℕ → ℂ) {r ρ : ℝ} (hr : 0 < r) (hrρ : r < ρ) (N : ℕ) :
    ∫ s in r..ρ, phi a N s = Real.pi * ((r⁻¹ ^ 2 - ρ⁻¹ ^ 2) +
      ∑ n ∈ Finset.range N, (n : ℝ) * ‖a n‖ ^ 2 * (ρ ^ (2 * n) - r ^ (2 * n))) := by
  have hd (s : ℝ) (hs : s ∈ uIcc r ρ) : HasDerivAt (fun s : ℝ => Real.pi * (-s⁻¹ ^ 2 +
      ∑ n ∈ Finset.range N, (n : ℝ) * ‖a n‖ ^ 2 * s ^ (2 * n))) (phi a N s) s := by
    rw [uIcc_of_le hrρ.le] at hs
    have hs0 : s ≠ 0 := (hr.trans_le hs.1).ne'
    have h1 := ((hasDerivAt_inv hs0).fun_pow 2).fun_neg
    have h2 := HasDerivAt.fun_sum (u := Finset.range N) fun n _ =>
      (hasDerivAt_pow (2 * n) s).const_mul ((n : ℝ) * ‖a n‖ ^ 2)
    refine ((h1.fun_add h2).const_mul Real.pi).congr_deriv ?_
    rw [phi, mul_comm 2 Real.pi, mul_assoc Real.pi 2]
    refine congrArg (Real.pi * ·) ?_
    rw [mul_add, Finset.mul_sum]
    congr 1
    · push_cast; field_simp
    · refine Finset.sum_congr rfl fun n _ => ?_
      push_cast; ring
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hd
    (((continuousOn_phi a hr N).mono (by rw [uIcc_of_le hrρ.le])).intervalIntegrable), ← mul_sub]
  congr 1
  simp_rw [mul_sub, Finset.sum_sub_distrib]
  ring

theorem polar_ge {Φ : ℝ → ℝ} {G : ℂ → ℝ≥0∞} {r ρ : ℝ} (hr : 0 < r) (hrρ : r < ρ) (hΦc : ContinuousOn Φ (Icc r ρ))
    (hΦ0 : ∀ s ∈ Ioo r ρ, 0 ≤ Φ s) (hG : Measurable G)
    (h : ∀ s ∈ Ioo r ρ, ENNReal.ofReal (Φ s) ≤
      ∫⁻ θ in Ioo (-Real.pi) Real.pi, ENNReal.ofReal s * G (s * exp (θ * I))) :
    ENNReal.ofReal (∫ s in r..ρ, Φ s) ≤ ∫⁻ z, G z := by
  rw [← Complex.lintegral_comp_polarCoord_symm]
  have hp (p : ℝ × ℝ) : ENNReal.ofReal p.1 • G (Complex.polarCoord.symm p) =
      ENNReal.ofReal p.1 * G (p.1 * exp (p.2 * I)) := by
    rw [Complex.polarCoord_symm_apply, Complex.exp_mul_I, smul_eq_mul]; simp
  simp_rw [hp]
  have hpm : Measurable fun p : ℝ × ℝ => ENNReal.ofReal p.1 * G (p.1 * exp (p.2 * I)) := by
    have h1 : Measurable fun p : ℝ × ℝ => (p.1 * exp (p.2 * I) : ℂ) := by fun_prop
    exact (measurable_fst.ennreal_ofReal).mul (hG.comp h1)
  rw [polarCoord_target, Measure.volume_eq_prod, ← Measure.prod_restrict, lintegral_prod _ hpm.aemeasurable]
  rw [intervalIntegral.integral_of_le hrρ.le, integral_Ioc_eq_integral_Ioo,
    ofReal_integral_eq_lintegral_ofReal ((hΦc.integrableOn_Icc).mono_set Ioo_subset_Icc_self)
      ((ae_restrict_iff' measurableSet_Ioo).2 (.of_forall hΦ0))]
  refine (setLIntegral_mono' measurableSet_Ioo h).trans ?_
  exact lintegral_mono_set fun s hs => hr.trans hs.1

/-! ### The function -/

section Main
variable {a : ℕ → ℂ} {g : ℂ → ℂ}
  (hg : ∀ z : ℂ, 0 < ‖z‖ → ‖z‖ < 1 → HasSum (fun n => a n * z ^ n) (g z - 1 / z))
include hg

theorem summ (z : ℂ) (h0 : 0 < ‖z‖) (h1 : ‖z‖ < 1) : Summable fun n => a n * z ^ n := (hg z h0 h1).summable

theorem g_eq {z : ℂ} (h0 : 0 < ‖z‖) (h1 : ‖z‖ < 1) : g z = z⁻¹ + ∑' n, a n * z ^ n := by
  rw [(hg z h0 h1).tsum_eq]; ring

theorem hasDerivAt_g {z : ℂ} (h0 : 0 < ‖z‖) (h1 : ‖z‖ < 1) :
    HasDerivAt g (-(z ^ 2)⁻¹ + ∑' n : ℕ, a n * (n * z ^ (n - 1))) z := by
  refine ((hasDerivAt_inv (norm_pos_iff.1 h0)).add (hasDerivAt_series (summ hg) h1)).congr_of_eventuallyEq ?_
  have h2 : {z : ℂ | 0 < ‖z‖ ∧ ‖z‖ < 1} ∈ 𝓝 z :=
    ((isOpen_lt continuous_const continuous_norm).and (isOpen_lt continuous_norm continuous_const)).mem_nhds ⟨h0, h1⟩
  filter_upwards [h2] with w hw
  exact g_eq hg hw.1 hw.2

/-- The lower bound for the integral of `|g'|²` on a circle. -/
theorem circle_ge {s : ℝ} (h0 : 0 < s) (h1 : s < 1) (N : ℕ) :
    2 * Real.pi * (s⁻¹ ^ 3 + ∑ n ∈ Finset.range N, (n : ℝ) ^ 2 * ‖a n‖ ^ 2 * s ^ (2 * n - 1)) ≤
      s * ∫ θ in -Real.pi..Real.pi, ‖deriv g (s * exp (θ * I))‖ ^ 2 := by
  let d : ℕ → ℂ := fun m => if m = 0 then -1 else ((m - 1 : ℕ) : ℂ) * a (m - 1)
  have hds (m : ℕ) : d (m + 1) = m * a m := by simp [d]
  have hd : Summable fun n => ‖d n‖ * s ^ n := by
    rw [← summable_nat_add_iff 1]
    refine ((summable_norm_deriv (summ hg) h0.le h1).mul_right (s ^ 2)).congr fun n => ?_
    rw [hds, norm_mul, Complex.norm_natCast]
    rcases n with _ | n
    · simp
    · rw [Nat.add_sub_cancel]; ring
  have h2 (θ : ℝ) : ‖deriv g (s * exp (θ * I))‖ ^ 2 =
      s⁻¹ ^ 4 * ‖∑' n, d n * (s * exp (θ * I)) ^ n‖ ^ 2 := by
    set z : ℂ := s * exp (θ * I) with hz
    have hzn : ‖z‖ = s := by
      rw [hz, norm_mul, Complex.norm_exp_ofReal_mul_I, Complex.norm_real, Real.norm_of_nonneg h0.le, mul_one]
    have hz0 : z ≠ 0 := norm_pos_iff.1 (hzn ▸ h0)
    have hsz : Summable fun n => d n * z ^ n := .of_norm_bounded hd fun n => by rw [norm_mul, norm_pow, hzn]
    have h3 : ∑' n, d n * z ^ n = z ^ 2 * deriv g z := by
      rw [(hasDerivAt_g hg (hzn ▸ h0) (hzn ▸ h1)).deriv, hsz.tsum_eq_zero_add, mul_add, ← tsum_mul_left]
      congr 1
      · simp [d]; field_simp
      · congr 1; ext n
        rw [hds]
        rcases n with _ | n
        · simp
        · rw [Nat.add_sub_cancel]; push_cast; ring
    rw [h3, norm_mul, norm_pow, hzn]
    field_simp
  simp_rw [h2]
  rw [intervalIntegral.integral_const_mul]
  have h4 := bessel h0.le hd (N + 1)
  rw [Finset.sum_range_succ'] at h4
  have h5 : s⁻¹ ^ 3 * (∑ k ∈ Finset.range N, ‖d (k + 1)‖ ^ 2 * s ^ (2 * (k + 1)) + ‖d 0‖ ^ 2 * s ^ (2 * 0)) =
      s⁻¹ ^ 3 + ∑ n ∈ Finset.range N, (n : ℝ) ^ 2 * ‖a n‖ ^ 2 * s ^ (2 * n - 1) := by
    rw [mul_add, Finset.mul_sum, add_comm]
    congr 1
    · simp [d]
    · refine Finset.sum_congr rfl fun n _ => ?_
      rw [hds, norm_mul, Complex.norm_natCast]
      rcases n with _ | n
      · simp
      · rw [show 2 * (n + 1) - 1 = 2 * n + 1 by omega]
        field_simp
        ring
  rw [← h5]
  calc _ = s⁻¹ ^ 3 * (2 * Real.pi * (∑ k ∈ Finset.range N, ‖d (k + 1)‖ ^ 2 * s ^ (2 * (k + 1)) +
        ‖d 0‖ ^ 2 * s ^ (2 * 0))) := by ring
    _ ≤ s⁻¹ ^ 3 * _ := mul_le_mul_of_nonneg_left h4 (by positivity)
    _ = _ := by rw [← mul_assoc]; congr 1; field_simp

/-- The area of the image of an annulus, from below. -/
theorem area_ge (hinj : InjOn g {z | 0 < ‖z‖ ∧ ‖z‖ < 1}) {r ρ : ℝ} (hr : 0 < r) (hrρ : r < ρ) (hρ : ρ < 1) (N : ℕ) :
    ENNReal.ofReal (Real.pi * ((r⁻¹ ^ 2 - ρ⁻¹ ^ 2) +
      ∑ n ∈ Finset.range N, (n : ℝ) * ‖a n‖ ^ 2 * (ρ ^ (2 * n) - r ^ (2 * n)))) ≤
      volume (g '' {z | r < ‖z‖ ∧ ‖z‖ < ρ}) := by
  set A : Set ℂ := {z | r < ‖z‖ ∧ ‖z‖ < ρ} with hA
  have hAo : IsOpen A := (isOpen_lt continuous_const continuous_norm).and (isOpen_lt continuous_norm continuous_const)
  have hAs : A ⊆ {z | 0 < ‖z‖ ∧ ‖z‖ < 1} := fun z hz => ⟨hr.trans hz.1, hz.2.trans hρ⟩
  have hder (z : ℂ) (hz : z ∈ A) : HasDerivAt g (deriv g z) z :=
    (hasDerivAt_g hg (hAs hz).1 (hAs hz).2).differentiableAt.hasDerivAt
  rw [← lintegral_abs_det_fderiv_eq_addHaar_image volume hAo.measurableSet
    (fun z hz => ((hder z hz).hasFDerivAt.restrictScalars ℝ).hasFDerivWithinAt) (hinj.mono hAs)]
  have hdet (z : ℂ) : |((ContinuousLinearMap.toSpanSingleton ℂ (deriv g z)).restrictScalars ℝ).det| =
      ‖deriv g z‖ ^ 2 := by
    rw [det_lin (deriv g z) 0 _ fun u => by simp [mul_comm]]
    simp
  simp_rw [hdet]
  have hdc : ContinuousOn (deriv g) A := by
    have : DifferentiableOn ℂ g A := fun z hz => (hder z hz).differentiableAt.differentiableWithinAt
    exact (this.deriv hAo).continuousOn
  rw [← lintegral_indicator hAo.measurableSet, ← integral_phi a hr hrρ N]
  refine polar_ge hr hrρ (continuousOn_phi a hr N) (fun s hs => phi_nonneg a (hr.trans hs.1) N) ?_ fun s hs => ?_
  · exact (((measurable_deriv g).norm.pow_const 2).ennreal_ofReal).indicator hAo.measurableSet
  · have hs0 : 0 < s := hr.trans hs.1
    have hmem (θ : ℝ) : (s * exp (θ * I) : ℂ) ∈ A := by
      have : ‖(s * exp (θ * I) : ℂ)‖ = s := by
        rw [norm_mul, Complex.norm_exp_ofReal_mul_I, Complex.norm_real, Real.norm_of_nonneg hs0.le, mul_one]
      rw [hA, mem_ofPred_eq, this]; exact hs
    have hG (θ : ℝ) : ENNReal.ofReal s *
        A.indicator (fun z => ENNReal.ofReal (‖deriv g z‖ ^ 2)) (s * exp (θ * I)) =
        ENNReal.ofReal (s * ‖deriv g (s * exp (θ * I))‖ ^ 2) := by
      rw [indicator_of_mem (hmem θ), ENNReal.ofReal_mul hs0.le]
    simp_rw [hG]
    have hc : Continuous fun θ : ℝ => s * ‖deriv g (s * exp (θ * I))‖ ^ 2 :=
      continuous_const.mul ((hdc.comp_continuous (by fun_prop) hmem).norm.pow 2)
    rw [← ofReal_integral_eq_lintegral_ofReal
      ((hc.integrableOn_Icc).mono_set Ioo_subset_Icc_self) (.of_forall fun θ => by positivity)]
    refine ENNReal.ofReal_le_ofReal ?_
    have h1 := circle_ge hg hs0 (hs.2.trans hρ) N
    rw [← intervalIntegral.integral_const_mul, intervalIntegral.integral_of_le (by linarith [Real.pi_pos]),
      integral_Ioc_eq_integral_Ioo] at h1
    exact h1

/-- The image of the annulus lies inside an ellipse. -/
theorem image_subset (hinj : InjOn g {z | 0 < ‖z‖ ∧ ‖z‖ < 1}) {C : ℝ} (hC0 : 0 ≤ C)
    (hC : ∀ z : ℂ, ‖z‖ ≤ 1 / 2 → ‖(∑' n, a n * z ^ n) - (a 0 + a 1 * z)‖ ≤ C * ‖z‖ ^ 2) {r : ℝ} (hr : 0 < r)
    (hr2 : r < 1 / 2) (hr1 : ‖a 1‖ * r ^ 2 ≤ 1 / 2) :
    g '' {z | r < ‖z‖ ∧ ‖z‖ < 1} ⊆
      (fun u => a 0 + ell (a 1 * r ^ 2) u) '' closedBall 0 (r⁻¹ + 2 * C * r ^ 2) := by
  set b : ℂ := a 1 * r ^ 2 with hb'
  have hb : ‖b‖ ≤ 1 / 2 := by
    rw [hb', norm_mul, norm_pow, Complex.norm_real, Real.norm_of_nonneg hr.le]; exact hr1
  set R : ℝ := r⁻¹ + 2 * C * r ^ 2
  set P : Set ℂ := {z | 0 < ‖z‖ ∧ ‖z‖ < r} with hP
  set S : Set ℂ := (fun u => a 0 + ell b u) '' (closedBall 0 R)ᶜ with hS
  have hR0 : 0 ≤ R := by positivity
  have hPo : IsOpen P := (isOpen_lt continuous_const continuous_norm).and (isOpen_lt continuous_norm continuous_const)
  have hPs : P ⊆ {z | 0 < ‖z‖ ∧ ‖z‖ < 1} := fun z hz => ⟨hz.1, by linarith [hz.2]⟩
  have hUo : IsOpen {z : ℂ | 0 < ‖z‖ ∧ ‖z‖ < 1} :=
    (isOpen_lt continuous_const continuous_norm).and (isOpen_lt continuous_norm continuous_const)
  have hgd : DifferentiableOn ℂ g {z | 0 < ‖z‖ ∧ ‖z‖ < 1} := fun z hz =>
    (hasDerivAt_g hg hz.1 hz.2).differentiableAt.differentiableWithinAt
  have hSc : IsPreconnected S :=
    (MittagLeffler.isPreconnected_compl_closedBall hR0).image _ (by fun_prop)
  -- the image of the small punctured disc is open
  have hgP : IsOpen (g '' P) := by
    rw [isOpen_iff_mem_nhds]
    rintro _ ⟨z, hz, rfl⟩
    have han : AnalyticAt ℂ g z := hgd.analyticAt (hUo.mem_nhds (hPs hz))
    rcases han.eventually_constant_or_nhds_le_map_nhds with h | h
    · exfalso
      obtain ⟨ε, hε, hb⟩ := Metric.eventually_nhds_iff_ball.1 (h.and (hPo.mem_nhds hz))
      have h1 : z + (ε / 2 : ℝ) ∈ ball z ε := by
        rw [mem_ball, dist_eq_norm, add_sub_cancel_left, Complex.norm_real, Real.norm_of_nonneg (by positivity)]; linarith
      have h2 := hinj (hPs (hb _ h1).2) (hPs hz) (hb _ h1).1
      have h3 : ((ε / 2 : ℝ) : ℂ) = 0 := by simpa using h2
      have : ε / 2 = 0 := by exact_mod_cast h3
      linarith
    · exact h (image_mem_map (hPo.mem_nhds hz))
  have hsm (z : ℂ) (h0 : 0 < ‖z‖) (h1 : ‖z‖ ≤ 1 / 2) : ‖g z - (a 0 + (z⁻¹ + a 1 * z))‖ ≤ C * ‖z‖ ^ 2 := by
    rw [g_eq hg h0 (by linarith)]
    convert hC z h1 using 2; ring
  -- `g` is large near `0`
  have hlarge (M : ℝ) : ∃ δ, 0 < δ ∧ δ ≤ r ∧ ∀ z, 0 < ‖z‖ → ‖z‖ < δ → M < ‖g z‖ := by
    set K := |M| + ‖a 0‖ + ‖a 1‖ + C + 1
    have hK : 0 < K := by positivity
    refine ⟨min r K⁻¹, lt_min hr (by positivity), min_le_left _ _, fun z h0 h1 => ?_⟩
    have hzr : ‖z‖ < r := h1.trans_le (min_le_left _ _)
    have hzK : K < ‖z‖⁻¹ := (lt_inv_comm₀ h0 hK).1 (h1.trans_le (min_le_right _ _))
    have h2 := hsm z h0 (by linarith)
    have h3 : ‖z⁻¹‖ ≤ ‖g z‖ + ‖g z - (a 0 + (z⁻¹ + a 1 * z))‖ + ‖a 0‖ + ‖a 1 * z‖ := by
      have : z⁻¹ = g z - (g z - (a 0 + (z⁻¹ + a 1 * z))) - a 0 - a 1 * z := by ring
      calc _ = ‖g z - (g z - (a 0 + (z⁻¹ + a 1 * z))) - a 0 - a 1 * z‖ := by rw [← this]
        _ ≤ _ := (norm_sub_le _ _).trans (add_le_add_left ((norm_sub_le _ _).trans
            (add_le_add_left (norm_sub_le _ _) _)) _)
    rw [norm_inv, norm_mul] at h3
    have h4 : ‖a 1‖ * ‖z‖ ≤ ‖a 1‖ := mul_le_of_le_one_right (norm_nonneg _) (by linarith)
    have h5 : C * ‖z‖ ^ 2 ≤ C := mul_le_of_le_one_right hC0 (by nlinarith)
    have := le_abs_self M
    linarith
  -- a point of `S` is not on the image of the circle
  have hcirc (z : ℂ) (hz : ‖z‖ = r) : g z ∉ S := by
    rintro ⟨u, hu, hgu⟩
    have hz0 : z ≠ 0 := norm_pos_iff.1 (hz ▸ hr)
    have h1 : ell b z⁻¹ = z⁻¹ + a 1 * z := by
      rw [ell_apply, hb', map_inv₀]
      have h2 : (r : ℂ) ^ 2 = z * conj z := by rw [Complex.mul_conj, Complex.normSq_eq_norm_sq, hz]; push_cast; rfl
      have h3 : conj z ≠ 0 := (map_ne_zero _).2 hz0
      rw [h2]; field_simp
    have h2 := hsm z (hz ▸ hr) (by linarith)
    rw [← h1, ← show a 0 + ell b u = g z from hgu, add_sub_add_left_eq_sub, ← map_sub, hz] at h2
    have h3 := (norm_ell_ge hb (u - z⁻¹)).trans h2
    have h4 := norm_sub_norm_le u z⁻¹
    rw [norm_inv, hz] at h4
    have h5 : R < ‖u‖ := by simpa using hu
    simp only [R] at h5
    linarith
  have hne : (S ∩ g '' P).Nonempty := by
    obtain ⟨M, hM⟩ := (isBounded_closedBall (x := (0 : ℂ)) (r := R)).isCompact_closure.image
      (f := fun u => a 0 + ell b u) (by fun_prop) |>.isBounded.exists_norm_le
    obtain ⟨δ, hδ, hδr, h⟩ := hlarge M
    have hz : ‖((δ / 2 : ℝ) : ℂ)‖ = δ / 2 := by rw [Complex.norm_real, Real.norm_of_nonneg (by positivity)]
    have hz0 : 0 < ‖((δ / 2 : ℝ) : ℂ)‖ := by rw [hz]; positivity
    have h1 := h _ hz0 (by rw [hz]; linarith)
    refine ⟨g ((δ / 2 : ℝ) : ℂ), ?_, mem_image_of_mem _ ⟨hz0, by rw [hz]; linarith⟩⟩
    obtain ⟨u, hu⟩ := ell_surjective hb (g ((δ / 2 : ℝ) : ℂ) - a 0)
    refine ⟨u, fun hu' => ?_, by simp only [hu]; ring⟩
    have h2 := hM _ (mem_image_of_mem _ (subset_closure hu'))
    simp only [hu, add_sub_cancel] at h2
    linarith
  have hcl : closure (g '' P) ∩ S ⊆ g '' P := by
    rintro w ⟨hw, hwS⟩
    obtain ⟨y, hy, hyw⟩ := mem_closure_iff_seq_limit.1 hw
    choose z hzP hzy using hy
    obtain ⟨z₀, hz₀, φ, hφ, hlim⟩ := (isCompact_closedBall (0 : ℂ) r).tendsto_subseq
      (fun n => mem_closedBall_zero_iff.2 (hzP n).2.le)
    have hyφ : Tendsto (fun n => g (z (φ n))) atTop (𝓝 w) := by
      simp_rw [hzy]; exact hyw.comp hφ.tendsto_atTop
    have hz₀0 : 0 < ‖z₀‖ := by
      rw [norm_pos_iff]
      rintro rfl
      obtain ⟨δ, hδ, -, h⟩ := hlarge (‖w‖ + 1)
      have h1 : ∀ᶠ n in atTop, ‖z (φ n)‖ < δ := by
        have := hlim.norm
        rw [norm_zero] at this
        exact this.eventually_lt_const hδ
      have h2 : ∀ᶠ n in atTop, ‖g (z (φ n))‖ < ‖w‖ + 1 := hyφ.norm.eventually_lt_const (by linarith)
      obtain ⟨n, h1, h2⟩ := (h1.and h2).exists
      exact (h _ (hzP _).1 h1).not_gt h2
    have hz₀r : ‖z₀‖ ≤ r := mem_closedBall_zero_iff.1 hz₀
    have hgw : g z₀ = w := tendsto_nhds_unique
      (((hasDerivAt_g hg hz₀0 (by linarith)).continuousAt.tendsto).comp hlim) hyφ
    rcases hz₀r.lt_or_eq with h | h
    · exact ⟨z₀, ⟨hz₀0, h⟩, hgw⟩
    · exact absurd (hgw ▸ hwS) (hcirc z₀ h)
  have hSP : S ⊆ g '' P := hSc.subset_of_closure_inter_subset hgP hne hcl
  rintro _ ⟨z, hz, rfl⟩
  obtain ⟨u, hu⟩ := ell_surjective hb (g z - a 0)
  refine ⟨u, by_contra fun hu' => ?_, by simp only [hu]; ring⟩
  obtain ⟨z', hz', h⟩ := hSP ⟨u, hu', show a 0 + ell b u = g z by rw [hu]; ring⟩
  have := hinj (hPs hz') ⟨hr.trans hz.1, hz.2⟩ h
  subst this
  exact (hz'.2.trans hz.1).false

theorem partial_sum_le (hinj : InjOn g {z | 0 < ‖z‖ ∧ ‖z‖ < 1}) (N : ℕ) :
    ∑ n ∈ Finset.range N, (n : ℝ) * ‖a n‖ ^ 2 ≤ 1 := by
  obtain ⟨C, hC0, hC⟩ := exists_remainder (summ hg)
  have key (ρ : ℝ) (h0 : 0 < ρ) (h1 : ρ < 1) :
      ∑ n ∈ Finset.range N, (n : ℝ) * ‖a n‖ ^ 2 * ρ ^ (2 * n) ≤ ρ⁻¹ ^ 2 := by
    have hlim : Tendsto (fun r : ℝ => ρ⁻¹ ^ 2 + (4 * C * r + 4 * C ^ 2 * r ^ 4) +
        ∑ n ∈ Finset.range N, (n : ℝ) * ‖a n‖ ^ 2 * r ^ (2 * n)) (𝓝[>] 0) (𝓝 (ρ⁻¹ ^ 2)) := by
      have hc : Continuous fun r : ℝ => ρ⁻¹ ^ 2 + (4 * C * r + 4 * C ^ 2 * r ^ 4) +
        ∑ n ∈ Finset.range N, (n : ℝ) * ‖a n‖ ^ 2 * r ^ (2 * n) := by fun_prop
      have h2 := hc.tendsto 0
      have h3 : ∑ n ∈ Finset.range N, (n : ℝ) * ‖a n‖ ^ 2 * (0 : ℝ) ^ (2 * n) = 0 :=
        Finset.sum_eq_zero fun n _ => by rcases n with _ | n <;> simp
      rw [h3] at h2
      simpa using h2.mono_left nhdsWithin_le_nhds
    refine ge_of_tendsto hlim ?_
    have h4 : ∀ᶠ r : ℝ in 𝓝[>] 0, ‖a 1‖ * r ^ 2 < 1 / 2 := by
      have hc : Continuous fun r : ℝ => ‖a 1‖ * r ^ 2 := by fun_prop
      have := hc.tendsto 0
      rw [show ‖a 1‖ * (0 : ℝ) ^ 2 = 0 by simp] at this
      exact (this.mono_left nhdsWithin_le_nhds).eventually_lt_const (by norm_num)
    filter_upwards [h4, Ioo_mem_nhdsGT (lt_min h0 (by norm_num : (0 : ℝ) < 1 / 2))] with r hr1 hr
    have hrρ := hr.2.trans_le (min_le_left _ _)
    have h5 := area_ge hg hinj hr.1 hrρ h1 N
    have h6 := image_subset hg hinj hC0 hC hr.1 (hr.2.trans_le (min_le_right _ _)) hr1.le
    have hb : ‖a 1 * (r : ℂ) ^ 2‖ ≤ 1 / 2 := by
      rw [norm_mul, norm_pow, Complex.norm_real, Real.norm_of_nonneg hr.1.le]; exact hr1.le
    have hr0 := hr.1
    have hsub : {z : ℂ | r < ‖z‖ ∧ ‖z‖ < ρ} ⊆ {z | r < ‖z‖ ∧ ‖z‖ < 1} := fun z hz => ⟨hz.1, hz.2.trans h1⟩
    have h7 := h5.trans ((measure_mono ((image_mono hsub).trans h6)).trans
      (volume_ellipse_le hb (a 0) (by positivity)))
    have hpi := Real.pi_pos
    rw [ENNReal.ofReal_le_ofReal_iff (by positivity), mul_le_mul_iff_right₀ hpi] at h7
    have h8 : (r⁻¹ + 2 * C * r ^ 2) ^ 2 = r⁻¹ ^ 2 + (4 * C * r + 4 * C ^ 2 * r ^ 4) := by field_simp; ring
    rw [h8] at h7
    simp_rw [mul_sub, Finset.sum_sub_distrib] at h7
    linarith
  have hlim : Tendsto (fun ρ : ℝ => ρ⁻¹ ^ 2 - ∑ n ∈ Finset.range N, (n : ℝ) * ‖a n‖ ^ 2 * ρ ^ (2 * n)) (𝓝[<] 1)
      (𝓝 (1 - ∑ n ∈ Finset.range N, (n : ℝ) * ‖a n‖ ^ 2)) := by
    have hc0 : Continuous fun ρ : ℝ => ∑ n ∈ Finset.range N, (n : ℝ) * ‖a n‖ ^ 2 * ρ ^ (2 * n) := by fun_prop
    have hc : ContinuousAt (fun ρ : ℝ => ρ⁻¹ ^ 2 - ∑ n ∈ Finset.range N, (n : ℝ) * ‖a n‖ ^ 2 * ρ ^ (2 * n)) 1 :=
      ((continuousAt_inv₀ one_ne_zero).pow 2).sub hc0.continuousAt
    have := hc.tendsto
    simp only [inv_one, one_pow, mul_one] at this
    exact this.mono_left nhdsWithin_le_nhds
  refine sub_nonneg.1 (ge_of_tendsto hlim ?_)
  filter_upwards [Ioo_mem_nhdsLT (zero_lt_one' ℝ)] with ρ hρ
  exact sub_nonneg.2 (key ρ hρ.1 hρ.2)

/-- Q4788680, **Area theorem**: if `g` is injective on the punctured unit disc `0 < |z| < 1` and has there the
expansion `g(z) = 1/z + ∑_{n ≥ 0} a_n z^n`, then `∑ n |a_n|² ≤ 1`. -/
theorem area_theorem (hinj : InjOn g {z | 0 < ‖z‖ ∧ ‖z‖ < 1}) :
    Summable (fun n : ℕ => (n : ℝ) * ‖a n‖ ^ 2) ∧ ∑' n : ℕ, (n : ℝ) * ‖a n‖ ^ 2 ≤ 1 := by
  have h0 (n : ℕ) : 0 ≤ (n : ℝ) * ‖a n‖ ^ 2 := by positivity
  exact ⟨summable_of_sum_range_le h0 (partial_sum_le hg hinj), Real.tsum_le_of_sum_range_le h0 (partial_sum_le hg hinj)⟩

end Main

/-- The area theorem for the exterior of the disc: if `f(z) = z + ∑_{n ≥ 0} b_n / z^n` is injective on `|z| > 1`,
then `∑ n |b_n|² ≤ 1`. -/
theorem area_theorem_exterior {b : ℕ → ℂ} {f : ℂ → ℂ}
    (hf : ∀ z : ℂ, 1 < ‖z‖ → HasSum (fun n => b n / z ^ n) (f z - z)) (hinj : InjOn f {z | 1 < ‖z‖}) :
    Summable (fun n : ℕ => (n : ℝ) * ‖b n‖ ^ 2) ∧ ∑' n : ℕ, (n : ℝ) * ‖b n‖ ^ 2 ≤ 1 := by
  have h1 (z : ℂ) (h0 : 0 < ‖z‖) (h1 : ‖z‖ < 1) : 1 < ‖z⁻¹‖ := by rw [norm_inv]; exact (one_lt_inv₀ h0).2 h1
  refine area_theorem (g := fun z => f z⁻¹) (fun z h0 h2 => ?_) fun z hz w hw h => ?_
  · have := hf z⁻¹ (h1 z h0 h2)
    simpa [div_eq_mul_inv] using this
  · exact inv_injective (hinj (h1 z hz.1 hz.2) (h1 w hw.1 hw.2) h)

end Thousand.Area
