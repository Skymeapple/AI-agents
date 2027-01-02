import Thousand.Probability2Smoothing
import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Probability.Independence.CharacteristicFunction
import Mathlib.Probability.IdentDistrib
import Mathlib.Analysis.Complex.ExponentialBounds

/-!
# The Berry–Esséen theorem

The proof is the classical one: Esseen's smoothing inequality (`Thousand.Smoothing.smoothing`) and the Taylor
expansion of the characteristic function. The constant is `12`.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Filter Topology Set Real
open scoped NNReal

namespace Thousand.BerryEsseen

/-! ### The Taylor expansion of the characteristic function -/

theorem norm_le_of_deriv {f f' : ℝ → ℂ} {B B' : ℝ → ℝ} (h0 : f 0 = 0) (hB0 : B 0 = 0)
    (hf : ∀ x, HasDerivAt f (f' x) x) (hB : ∀ x, HasDerivAt B (B' x) x) (h : ∀ x, 0 ≤ x → ‖f' x‖ ≤ B' x) {x : ℝ}
    (hx : 0 ≤ x) : ‖f x‖ ≤ B x :=
  image_norm_le_of_norm_deriv_right_le_deriv_boundary (a := 0) (b := x)
    (fun y _ => (hf y).continuousAt.continuousWithinAt) (fun y _ => (hf y).hasDerivWithinAt)
    (by rw [h0, hB0, norm_zero]) hB (fun y hy => h y hy.1) ⟨hx, le_rfl⟩

theorem norm_exp_sub_taylor_nonneg {x : ℝ} (hx : 0 ≤ x) :
    ‖Complex.exp (x * Complex.I) - (1 + x * Complex.I - x ^ 2 / 2)‖ ≤ x ^ 3 / 6 := by
  have he (y : ℝ) : HasDerivAt (fun y : ℝ => Complex.exp (y * Complex.I)) (Complex.exp (y * Complex.I) * Complex.I) y := by
    have h1 : HasDerivAt (fun y : ℝ => (y : ℂ) * Complex.I) Complex.I y := by
      simpa using (hasDerivAt_id y).ofReal_comp.mul_const Complex.I
    exact h1.cexp
  have hid (y : ℝ) : HasDerivAt (fun y : ℝ => (y : ℂ)) 1 y := by simpa using (hasDerivAt_id y).ofReal_comp
  have h1 (y : ℝ) (hy : 0 ≤ y) : ‖Complex.exp (y * Complex.I) - 1‖ ≤ y :=
    norm_le_of_deriv (f := fun y : ℝ => Complex.exp (y * Complex.I) - 1) (B := fun y => y) (by simp) rfl
      (fun y => (he y).sub_const 1) (fun y => hasDerivAt_id y)
      (fun y _ => by rw [norm_mul, Complex.norm_exp_ofReal_mul_I, Complex.norm_I, one_mul]) hy
  have h2 (y : ℝ) (hy : 0 ≤ y) : ‖Complex.exp (y * Complex.I) - 1 - y * Complex.I‖ ≤ y ^ 2 / 2 := by
    refine norm_le_of_deriv (f := fun y : ℝ => Complex.exp (y * Complex.I) - 1 - y * Complex.I)
      (f' := fun y : ℝ => (Complex.exp (y * Complex.I) - 1) * Complex.I) (B := fun y => y ^ 2 / 2)
      (B' := fun y => y) (by simp) (by simp)
      (fun y => ?_) (fun y => ?_) (fun y hy => ?_) hy
    · refine (((he y).sub_const 1).sub ((hid y).mul_const Complex.I)).congr_deriv ?_; ring
    · refine ((hasDerivAt_pow 2 y).div_const 2).congr_deriv (g' := y) ?_; simp
    · rw [norm_mul, Complex.norm_I, mul_one]; exact h1 y hy
  have h3 := norm_le_of_deriv
    (f := fun y : ℝ => Complex.exp (y * Complex.I) - 1 - y * Complex.I + (y : ℂ) ^ 2 / 2)
    (f' := fun y : ℝ => (Complex.exp (y * Complex.I) - 1 - y * Complex.I) * Complex.I) (B := fun y => y ^ 3 / 6)
    (B' := fun y => y ^ 2 / 2) (by simp) (by simp)
    (fun y => by
      refine ((((he y).sub_const 1).sub ((hid y).mul_const Complex.I)).add
        (((hid y).pow 2).div_const 2)).congr_deriv ?_
      have := Complex.I_mul_I
      push_cast
      linear_combination (y : ℂ) * this)
    (fun y => by refine ((hasDerivAt_pow 3 y).div_const 6).congr_deriv ?_; push_cast; ring)
    (fun y hy => by rw [norm_mul, Complex.norm_I, mul_one]; exact h2 y hy) hx
  refine le_trans (le_of_eq ?_) h3
  congr 1; ring

theorem norm_exp_sub_taylor (x : ℝ) :
    ‖Complex.exp (x * Complex.I) - (1 + x * Complex.I - x ^ 2 / 2)‖ ≤ |x| ^ 3 / 6 := by
  rcases le_total 0 x with hx | hx
  · rw [abs_of_nonneg hx]; exact norm_exp_sub_taylor_nonneg hx
  · have h := norm_exp_sub_taylor_nonneg (neg_nonneg.2 hx)
    rw [← Complex.norm_conj] at h
    rw [abs_of_nonpos hx]
    refine le_trans (le_of_eq ?_) h
    congr 1
    simp only [map_sub, map_add, map_mul, map_one, map_div₀, map_pow, ← Complex.exp_conj, Complex.conj_I,
      Complex.conj_ofReal, map_ofNat]
    push_cast
    congr 2 <;> ring

section Law
variable {μ : Measure ℝ} [IsProbabilityMeasure μ] (h1 : ∫ x, x ∂μ = 0) (h2 : ∫ x, x ^ 2 ∂μ = 1)
  (h3 : Integrable (fun x => |x| ^ 3) μ)
include h1 h2 h3

theorem integrable_sq : Integrable (fun x : ℝ => x ^ 2) μ :=
  (h3.add (integrable_const 1)).mono' (by fun_prop) (.of_forall fun x => by
    rw [Real.norm_of_nonneg (sq_nonneg x), Pi.add_apply, ← sq_abs]
    have := abs_nonneg x
    nlinarith [sq_nonneg (|x| - 1), mul_nonneg this (sq_nonneg (|x| - 1))])

theorem one_le_beta : 1 ≤ ∫ x, |x| ^ 3 ∂μ := by
  have h : ∫ x, x ^ 2 ∂μ ≤ ∫ x, (2 * |x| ^ 3 + 1) / 3 ∂μ := by
    refine integral_mono (integrable_sq h1 h2 h3) (((h3.const_mul 2).add (integrable_const 1)).div_const 3) fun x => ?_
    simp only
    rw [← sq_abs]
    have := abs_nonneg x
    nlinarith [mul_nonneg this (sq_nonneg (|x| - 1)), sq_nonneg (|x| - 1)]
  rw [h2, integral_div, integral_add (h3.const_mul 2) (integrable_const 1), integral_const_mul] at h
  simp at h
  linarith

theorem charFun_taylor (u : ℝ) :
    ‖charFun μ u - ((1 - u ^ 2 / 2 : ℝ) : ℂ)‖ ≤ (∫ x, |x| ^ 3 ∂μ) * |u| ^ 3 / 6 := by
  have hx2 := integrable_sq h1 h2 h3
  have hx1 : Integrable (fun x : ℝ => x) μ := (hx2.add (integrable_const 1)).mono' (by fun_prop) (.of_forall fun x => by
    rw [Real.norm_eq_abs, Pi.add_apply, ← sq_abs]; nlinarith [sq_nonneg (|x| - 1), abs_nonneg x])
  have hexp : Integrable (fun x : ℝ => Complex.exp (((u * x : ℝ) : ℂ) * Complex.I)) μ :=
    Integrable.mono' (integrable_const 1) (by fun_prop) (.of_forall fun x => by rw [Complex.norm_exp_ofReal_mul_I])
  have a1 : Integrable (fun x : ℝ => (((u * x : ℝ) : ℂ) * Complex.I)) μ := (hx1.const_mul u).ofReal.mul_const _
  have a2 : Integrable (fun x : ℝ => (((u * x : ℝ) : ℂ) ^ 2 / 2)) μ := by
    have := ((hx2.const_mul (u ^ 2)).ofReal (𝕜 := ℂ)).div_const 2
    refine this.congr (.of_forall fun x => ?_)
    simp only [RCLike.ofReal_eq_complex_ofReal]; push_cast; ring
  have a3 : Integrable (fun x : ℝ => (1 : ℂ) + ((u * x : ℝ) : ℂ) * Complex.I) μ := (integrable_const 1).add a1
  have e1 : ∫ x : ℝ, (1 + ((u * x : ℝ) : ℂ) * Complex.I - ((u * x : ℝ) : ℂ) ^ 2 / 2) ∂μ = ((1 - u ^ 2 / 2 : ℝ) : ℂ) := by
    rw [integral_sub a3 a2, integral_add (integrable_const 1) a1, integral_mul_const, integral_div]
    have b1 : ∫ x : ℝ, ((u * x : ℝ) : ℂ) ∂μ = 0 := by
      rw [integral_complex_ofReal, integral_const_mul, h1]; simp
    have b2 : ∫ x : ℝ, ((u * x : ℝ) : ℂ) ^ 2 ∂μ = (u ^ 2 : ℝ) := by
      have : ∀ x : ℝ, ((u * x : ℝ) : ℂ) ^ 2 = ((u ^ 2 * x ^ 2 : ℝ) : ℂ) := fun x => by push_cast; ring
      simp_rw [this]
      rw [integral_complex_ofReal, integral_const_mul, h2, mul_one]
    rw [b1, b2]; simp
  have e2 : charFun μ u = ∫ x : ℝ, Complex.exp (((u * x : ℝ) : ℂ) * Complex.I) ∂μ := by
    rw [charFun_apply_real]; push_cast; rfl
  have a4 : Integrable (fun x : ℝ => (1 : ℂ) + ((u * x : ℝ) : ℂ) * Complex.I - ((u * x : ℝ) : ℂ) ^ 2 / 2) μ := a3.sub a2
  rw [e2, ← e1, ← integral_sub hexp a4]
  have hb : Integrable (fun x : ℝ => |u * x| ^ 3 / 6) μ := by
    refine ((h3.const_mul (|u| ^ 3)).div_const 6).congr (.of_forall fun x => ?_)
    simp only [abs_mul, mul_pow]
  refine (norm_integral_le_of_norm_le hb (.of_forall fun x => norm_exp_sub_taylor (u * x))).trans (le_of_eq ?_)
  simp_rw [abs_mul, mul_pow]
  rw [integral_div, integral_const_mul]; ring

theorem norm_charFun_le_exp {u : ℝ} (hu : |u| * (∫ x, |x| ^ 3 ∂μ) ≤ 1) :
    ‖charFun μ u‖ ≤ exp (-(u ^ 2 / 3)) := by
  set β := ∫ x, |x| ^ 3 ∂μ
  have hβ : 1 ≤ β := one_le_beta h1 h2 h3
  have hu1 : |u| ≤ 1 := (le_mul_of_one_le_right (abs_nonneg u) hβ).trans hu
  have hu2 : u ^ 2 ≤ 1 := by rw [← sq_abs]; exact pow_le_one₀ (abs_nonneg u) hu1
  have h4 := charFun_taylor h1 h2 h3 u
  have h5 := norm_sub_norm_le (charFun μ u) ((1 - u ^ 2 / 2 : ℝ) : ℂ)
  rw [Complex.norm_real, Real.norm_of_nonneg (by linarith : (0 : ℝ) ≤ 1 - u ^ 2 / 2)] at h5
  have h6 : β * |u| ^ 3 ≤ u ^ 2 := by
    calc β * |u| ^ 3 = |u| * β * |u| ^ 2 := by ring
      _ ≤ 1 * |u| ^ 2 := by gcongr
      _ = u ^ 2 := by rw [one_mul, sq_abs]
  have h7 := add_one_le_exp (-(u ^ 2 / 3))
  linarith

theorem norm_charFun_sub_exp {u : ℝ} (hu : |u| * (∫ x, |x| ^ 3 ∂μ) ≤ 1) :
    ‖charFun μ u - ((exp (-(u ^ 2 / 2)) : ℝ) : ℂ)‖ ≤ 5 / 12 * ((∫ x, |x| ^ 3 ∂μ) * |u| ^ 3) := by
  set β := ∫ x, |x| ^ 3 ∂μ
  have hβ : 1 ≤ β := one_le_beta h1 h2 h3
  have hu1 : |u| ≤ 1 := (le_mul_of_one_le_right (abs_nonneg u) hβ).trans hu
  have hu2 : u ^ 2 ≤ 1 := by rw [← sq_abs]; exact pow_le_one₀ (abs_nonneg u) hu1
  have h4 := charFun_taylor h1 h2 h3 u
  have h5 : |exp (-(u ^ 2 / 2)) - 1 - -(u ^ 2 / 2)| ≤ (-(u ^ 2 / 2)) ^ 2 :=
    abs_exp_sub_one_sub_id_le (by rw [abs_neg, abs_of_nonneg (by positivity)]; linarith)
  have h6 : ‖((1 - u ^ 2 / 2 : ℝ) : ℂ) - ((exp (-(u ^ 2 / 2)) : ℝ) : ℂ)‖ ≤ u ^ 4 / 4 := by
    rw [← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs, abs_sub_comm]
    calc _ = |exp (-(u ^ 2 / 2)) - 1 - -(u ^ 2 / 2)| := by congr 1; ring
      _ ≤ _ := h5
      _ = _ := by ring
  have h7 : u ^ 4 ≤ β * |u| ^ 3 := by
    calc u ^ 4 = |u| ^ 4 := (Even.pow_abs (by decide) u).symm
      _ = |u| * |u| ^ 3 := by ring
      _ ≤ β * |u| ^ 3 := by gcongr; exact hu1.trans hβ
  refine (norm_sub_le_norm_sub_add_norm_sub _ ((1 - u ^ 2 / 2 : ℝ) : ℂ) _).trans ?_
  linarith

omit [IsProbabilityMeasure μ] h1 h2 h3 in
theorem norm_pow_sub_pow_le {a b : ℂ} {r : ℝ} (ha : ‖a‖ ≤ r) (hb : ‖b‖ ≤ r) (n : ℕ) :
    ‖a ^ (n + 1) - b ^ (n + 1)‖ ≤ (n + 1) * ‖a - b‖ * r ^ n := by
  have hr : 0 ≤ r := (norm_nonneg a).trans ha
  induction n with
  | zero => simp
  | succ n ih =>
    have h1 : a ^ (n + 1 + 1) - b ^ (n + 1 + 1) = a * (a ^ (n + 1) - b ^ (n + 1)) + (a - b) * b ^ (n + 1) := by ring
    rw [h1]
    refine (norm_add_le _ _).trans ?_
    rw [norm_mul, norm_mul, norm_pow]
    calc _ ≤ r * ((n + 1) * ‖a - b‖ * r ^ n) + ‖a - b‖ * r ^ (n + 1) := by gcongr
      _ = _ := by push_cast; ring

/-- The estimate for the power of the characteristic function. -/
theorem norm_charFun_pow_sub {u : ℝ} (hu : |u| * (∫ x, |x| ^ 3 ∂μ) ≤ 1) {n : ℕ} (hn : 0 < n) :
    ‖charFun μ u ^ n - ((exp (-(n * u ^ 2 / 2)) : ℝ) : ℂ)‖ ≤
      7 / 12 * (n * ((∫ x, |x| ^ 3 ∂μ) * |u| ^ 3)) * exp (-(n * u ^ 2 / 3)) := by
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  set β := ∫ x, |x| ^ 3 ∂μ
  have hβ : 1 ≤ β := one_le_beta h1 h2 h3
  have hu1 : |u| ≤ 1 := (le_mul_of_one_le_right (abs_nonneg u) hβ).trans hu
  have hu2 : u ^ 2 ≤ 1 := by rw [← sq_abs]; exact pow_le_one₀ (abs_nonneg u) hu1
  have h4 : ((exp (-(((m + 1 : ℕ) : ℝ) * u ^ 2 / 2)) : ℝ) : ℂ) = ((exp (-(u ^ 2 / 2)) : ℝ) : ℂ) ^ (m + 1) := by
    rw [← Complex.ofReal_pow, ← exp_nat_mul]; congr 2; ring
  rw [h4]
  have h5 : ‖((exp (-(u ^ 2 / 2)) : ℝ) : ℂ)‖ ≤ exp (-(u ^ 2 / 3)) := by
    rw [Complex.norm_real, Real.norm_of_nonneg (exp_pos _).le, exp_le_exp]; nlinarith [sq_nonneg u]
  refine (norm_pow_sub_pow_le (norm_charFun_le_exp h1 h2 h3 hu) h5 m).trans ?_
  have h6 : exp (-(u ^ 2 / 3)) ^ m ≤ 7 / 5 * exp (-(((m + 1 : ℕ) : ℝ) * u ^ 2 / 3)) := by
    have h7 : exp (-(u ^ 2 / 3)) ^ m = exp (u ^ 2 / 3) * exp (-(((m + 1 : ℕ) : ℝ) * u ^ 2 / 3)) := by
      rw [← exp_nat_mul, ← exp_add]; congr 1; push_cast; ring
    rw [h7]
    refine mul_le_mul_of_nonneg_right ?_ (exp_pos _).le
    have h8 : exp (u ^ 2 / 3) ≤ exp (1 / 3) := exp_le_exp.2 (by linarith)
    refine h8.trans ?_
    have h9 : exp (1 / 3) ^ 3 ≤ (7 / 5 : ℝ) ^ 3 := by
      rw [← exp_nat_mul]
      have := exp_one_lt_d9
      norm_num at this ⊢
      linarith
    exact le_of_pow_le_pow_left₀ three_ne_zero (by norm_num) h9
  have h7 := norm_charFun_sub_exp h1 h2 h3 hu
  calc _ ≤ ((m : ℝ) + 1) * (5 / 12 * (β * |u| ^ 3)) * (7 / 5 * exp (-(((m + 1 : ℕ) : ℝ) * u ^ 2 / 3))) := by gcongr
    _ = _ := by push_cast; ring

end Law

/-! ### Gaussian integrals -/

theorem gaussian_moment : Integrable (fun s : ℝ => s ^ 2 * exp (-(s ^ 2 / 3))) ∧
    ∫ s : ℝ, s ^ 2 * exp (-(s ^ 2 / 3)) ≤ 4.605 := by
  set v : ℝ≥0 := 3 / 2
  have hv : v ≠ 0 := by positivity
  have hv' : (v : ℝ) = 3 / 2 := by simp [v]
  have hpi := pi_pos
  have h1 : ∫ x, x ^ 2 ∂(gaussianReal 0 v) = 3 / 2 := by
    have := variance_fun_id_gaussianReal (μ := 0) (v := v)
    rw [variance_eq_integral measurable_id'.aemeasurable] at this
    simpa [hv'] using this
  have hc : 0 < √(3 * π) := by positivity
  have hpdf (x : ℝ) : gaussianPDFReal 0 v x • x ^ 2 = (√(3 * π))⁻¹ * (x ^ 2 * exp (-(x ^ 2 / 3))) := by
    rw [gaussianPDFReal_def, hv', smul_eq_mul]
    simp only [sub_zero]
    rw [show 2 * π * (3 / 2) = 3 * π by ring, show -x ^ 2 / (2 * (3 / 2)) = -(x ^ 2 / 3) by ring]; ring
  rw [integral_gaussianReal_eq_integral_smul hv] at h1
  simp_rw [hpdf] at h1
  rw [integral_const_mul] at h1
  have h2 : ∫ s : ℝ, s ^ 2 * exp (-(s ^ 2 / 3)) = 3 / 2 * √(3 * π) := by
    rw [inv_mul_eq_iff_eq_mul₀ hc.ne'] at h1; rw [h1]; ring
  constructor
  · by_contra h
    rw [integral_undef h] at h2
    have : 0 < 3 / 2 * √(3 * π) := by positivity
    linarith
  · rw [h2]
    have h3 : √(3 * π) ≤ 3.07 := by
      rw [Real.sqrt_le_left (by norm_num)]
      have := pi_lt_d4
      norm_num at this ⊢
      linarith
    linarith

/-- The distribution function of the standard normal distribution is Lipschitz continuous. -/
theorem cdf_gaussian_sub_le {a b : ℝ} (hab : a ≤ b) :
    cdf (gaussianReal 0 1) b - cdf (gaussianReal 0 1) a ≤ 0.399 * (b - a) := by
  have h1 : cdf (gaussianReal 0 1) b - cdf (gaussianReal 0 1) a = (gaussianReal 0 1).real (Ioc a b) := by
    rw [cdf_eq_real, cdf_eq_real, ← Iic_sdiff_Iic, measureReal_sdiff (Iic_subset_Iic.2 hab) measurableSet_Iic]
  have hpdf (x : ℝ) : gaussianPDFReal 0 1 x ≤ 0.399 := by
    rw [gaussianPDFReal_def]
    have h2 : rexp (-(x - 0) ^ 2 / (2 * ((1 : ℝ≥0) : ℝ))) ≤ 1 := by
      rw [exp_le_one_iff]
      exact div_nonpos_of_nonpos_of_nonneg (neg_nonpos.2 (sq_nonneg _)) (by positivity)
    have h3 : (√(2 * π * ((1 : ℝ≥0) : ℝ)))⁻¹ ≤ 0.399 := by
      have h4 : (2.5065 : ℝ) ≤ √(2 * π * ((1 : ℝ≥0) : ℝ)) := by
        refine le_sqrt_of_sq_le ?_
        have := pi_gt_d4
        norm_num at this ⊢
        linarith
      refine (inv_anti₀ (by norm_num) h4).trans ?_
      norm_num
    calc _ ≤ (0.399 : ℝ) * 1 := mul_le_mul h3 h2 (exp_pos _).le (by norm_num)
      _ = _ := mul_one _
  rw [h1, measureReal_def, gaussianReal_apply_eq_integral 0 one_ne_zero,
    ENNReal.toReal_ofReal (integral_nonneg fun x => gaussianPDFReal_nonneg _ _ x)]
  calc ∫ x in Ioc a b, gaussianPDFReal 0 1 x ≤ ∫ x in Ioc a b, (0.399 : ℝ) :=
        setIntegral_mono (integrable_gaussianPDFReal _ _).integrableOn (by simp) hpdf
    _ = _ := by
        rw [setIntegral_const, measureReal_def, Real.volume_Ioc, ENNReal.toReal_ofReal (by linarith), smul_eq_mul]; ring

/-! ### The theorem -/

/-- The normalized form: `μ` has the characteristic function `φ(t/β)^n`, where `φ` belongs to a standardized law with
the third absolute moment `β`. -/
theorem aux {ρ μ : Measure ℝ} [IsProbabilityMeasure ρ] [IsProbabilityMeasure μ] (h1 : ∫ x, x ∂ρ = 0)
    (h2 : ∫ x, x ^ 2 ∂ρ = 1) (h3 : Integrable (fun x => |x| ^ 3) ρ) {n : ℕ} (hn : 0 < n)
    (hμ : ∀ t, charFun μ t = charFun ρ (t / ∫ x, |x| ^ 3 ∂ρ) ^ n) (x : ℝ) :
    |cdf μ (√n / (∫ x, |x| ^ 3 ∂ρ) * x) - cdf (gaussianReal 0 1) x| ≤ 12 * ((∫ x, |x| ^ 3 ∂ρ) / √n) := by
  set β := ∫ x, |x| ^ 3 ∂ρ
  have hβ : 1 ≤ β := one_le_beta h1 h2 h3
  have hβ0 : 0 < β := by linarith
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn
  have hsn : 0 < √(n : ℝ) := sqrt_pos.2 hn0
  set c := √(n : ℝ) / β with hc
  have hc0 : 0 < c := by positivity
  have hc2 : c ^ 2 = n / β ^ 2 := by rw [hc, div_pow, sq_sqrt hn0.le]
  set ν := (gaussianReal 0 1).map (c * ·) with hν
  haveI : IsProbabilityMeasure ν := by rw [hν]; infer_instance
  have hνcdf (y : ℝ) : cdf ν (c * y) = cdf (gaussianReal 0 1) y := by
    rw [cdf_eq_real, cdf_eq_real, hν, map_measureReal_apply (by fun_prop) measurableSet_Iic]
    congr 1; ext z; simp [mul_le_mul_iff_right₀ hc0]
  have hL (a b : ℝ) (hab : a ≤ b) : cdf ν b - cdf ν a ≤ 0.399 / c * (b - a) := by
    have h4 (y : ℝ) : cdf ν y = cdf (gaussianReal 0 1) (y / c) := by rw [← hνcdf, mul_div_cancel₀ _ hc0.ne']
    rw [h4, h4]
    refine (cdf_gaussian_sub_le (div_le_div_of_nonneg_right hab hc0.le)).trans_eq ?_
    ring
  have hνc (t : ℝ) : charFun ν t = ((exp (-(n * (t / β) ^ 2 / 2)) : ℝ) : ℂ) := by
    rw [hν, charFun_map_mul, charFun_gaussianReal]
    push_cast
    congr 1
    have h5 : ((c : ℂ)) ^ 2 = n / β ^ 2 := by exact_mod_cast hc2
    simp only [mul_zero, zero_mul, zero_sub, one_mul, mul_pow, h5]
    ring
  obtain ⟨hgi, hgm⟩ := gaussian_moment
  have hgi' : Integrable fun t : ℝ => (c * t) ^ 2 * exp (-((c * t) ^ 2 / 3)) := hgi.comp_mul_left' hc0.ne'
  have hpt (t : ℝ) (ht : t ∈ Ioc (-1 : ℝ) 1) : ‖charFun μ t - charFun ν t‖ / |t| ≤
      7 / 12 * ((c * t) ^ 2 * exp (-((c * t) ^ 2 / 3))) := by
    rcases eq_or_ne t 0 with rfl | ht0
    · simp
    have ht1 : |t| ≤ 1 := abs_le.2 ⟨ht.1.le, ht.2⟩
    have hu : |t / β| * β ≤ 1 := by rw [abs_div, abs_of_pos hβ0, div_mul_cancel₀ _ hβ0.ne']; exact ht1
    have h4 := norm_charFun_pow_sub h1 h2 h3 hu hn
    rw [hμ, hνc, div_le_iff₀ (abs_pos.2 ht0)]
    refine h4.trans (le_of_eq ?_)
    have h5 : (c * t) ^ 2 = n * (t / β) ^ 2 := by rw [mul_pow, hc2]; field_simp
    have h6 : β * |t / β| ^ 3 = (t / β) ^ 2 * |t| := by
      rw [abs_div, abs_of_pos hβ0]
      have : |t| ^ 3 = t ^ 2 * |t| := by rw [← sq_abs t]; ring
      rw [div_pow, this]; field_simp
    rw [h5, h6]
    change _ * exp (-(n * (t / β) ^ 2 / 3)) = _
    ring
  have hmeas : AEStronglyMeasurable (fun t => ‖charFun μ t - charFun ν t‖ / |t|) volume := by
    have a1 : Measurable (charFun μ) := continuous_charFun.measurable
    have a2 : Measurable (charFun ν) := continuous_charFun.measurable
    exact ((a1.sub a2).norm.div measurable_id.norm).aestronglyMeasurable
  have hJ : IntervalIntegrable (fun t => ‖charFun μ t - charFun ν t‖ / |t|) volume (-1) 1 := by
    rw [intervalIntegrable_iff_integrableOn_Ioc_of_le (by norm_num)]
    refine Integrable.mono' (hgi'.const_mul (7 / 12)).integrableOn hmeas.restrict ?_
    filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht
    rw [Real.norm_of_nonneg (by positivity)]
    exact hpt t ht
  have hJle : ∫ t in (-1 : ℝ)..1, ‖charFun μ t - charFun ν t‖ / |t| ≤ 7 / 12 * (4.605 / c) := by
    rw [intervalIntegral.integral_of_le (by norm_num)]
    have hJ' : IntegrableOn (fun t => ‖charFun μ t - charFun ν t‖ / |t|) (Ioc (-1) 1) volume :=
      (intervalIntegrable_iff_integrableOn_Ioc_of_le (by norm_num)).1 hJ
    have hG : Integrable fun t : ℝ => 7 / 12 * ((c * t) ^ 2 * exp (-((c * t) ^ 2 / 3))) := hgi'.const_mul (7 / 12)
    have a1 : ∫ t in Ioc (-1 : ℝ) 1, ‖charFun μ t - charFun ν t‖ / |t| ≤
        ∫ t in Ioc (-1 : ℝ) 1, 7 / 12 * ((c * t) ^ 2 * exp (-((c * t) ^ 2 / 3))) :=
      setIntegral_mono_on hJ' hG.integrableOn measurableSet_Ioc hpt
    have a3 : ∫ t in Ioc (-1 : ℝ) 1, 7 / 12 * ((c * t) ^ 2 * exp (-((c * t) ^ 2 / 3))) ≤
        ∫ t : ℝ, 7 / 12 * ((c * t) ^ 2 * exp (-((c * t) ^ 2 / 3))) :=
      setIntegral_le_integral hG (.of_forall fun t => by positivity)
    refine (a1.trans a3).trans ?_
    rw [integral_const_mul]
    refine mul_le_mul_of_nonneg_left ?_ (by norm_num)
    have a2 := Measure.integral_comp_mul_left (fun s : ℝ => s ^ 2 * exp (-(s ^ 2 / 3))) c
    rw [a2, abs_of_pos (inv_pos.2 hc0), smul_eq_mul, inv_mul_eq_div]
    gcongr
  have hmain := Smoothing.smoothing μ ν (L := 0.399 / c) (by positivity) hL hJ (c * x)
  rw [hνcdf] at hmain
  refine hmain.trans ?_
  have h7 : β / √n = 1 / c := by rw [hc, one_div_div]
  rw [h7]
  calc _ ≤ π * (7 / 12 * (4.605 / c) / 2 + 6 * (0.399 / c)) := by gcongr
    _ = π * (7 / 12 * 4.605 / 2 + 6 * 0.399) * (1 / c) := by ring
    _ ≤ 12 * (1 / c) := by
        refine mul_le_mul_of_nonneg_right ?_ (by positivity)
        have := pi_lt_d2
        norm_num at this ⊢
        linarith

variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P]

/-- Q1785872, **Berry–Esséen theorem**: let `X₀, X₁, …` be independent identically distributed random variables with
mean `0`, variance `σ² > 0` and `E|X₀|³ < ∞`. Then the distribution function of `(X₀ + … + X_{n-1}) / (σ √n)` differs
from the distribution function of the standard normal distribution by at most `12 E|X₀|³ / (σ³ √n)`, uniformly in `x`. -/
theorem berry_esseen {X : ℕ → Ω → ℝ} (hX : ∀ i, AEMeasurable (X i) P) (hind : iIndepFun X P)
    (hid : ∀ i, IdentDistrib (X i) (X 0) P P) (h0 : ∫ ω, X 0 ω ∂P = 0) {σ : ℝ} (hσ : 0 < σ)
    (h2 : ∫ ω, X 0 ω ^ 2 ∂P = σ ^ 2) (h3 : Integrable (fun ω => |X 0 ω| ^ 3) P) {n : ℕ} (hn : 0 < n) (x : ℝ) :
    |P.real {ω | (∑ i ∈ Finset.range n, X i ω) / (σ * √n) ≤ x} - cdf (gaussianReal 0 1) x| ≤
      12 * (∫ ω, |X 0 ω| ^ 3 ∂P) / (σ ^ 3 * √n) := by
  set Y : Ω → ℝ := fun ω => σ⁻¹ * X 0 ω with hY
  have hYm : AEMeasurable Y P := (hX 0).const_mul _
  set ρ := P.map Y with hρ
  haveI : IsProbabilityMeasure ρ := by rw [hρ]; infer_instance
  have a1 : ∫ x, x ∂ρ = 0 := by
    rw [hρ, integral_map hYm (by fun_prop)]; simp only [hY]; rw [integral_const_mul, h0, mul_zero]
  have a2 : ∫ x, x ^ 2 ∂ρ = 1 := by
    rw [hρ, integral_map hYm (by fun_prop)]; simp only [hY, mul_pow]
    rw [integral_const_mul, h2]; field_simp
  have a3' : ∀ ω, |Y ω| ^ 3 = σ⁻¹ ^ 3 * |X 0 ω| ^ 3 := fun ω => by
    rw [hY, abs_mul, abs_of_pos (inv_pos.2 hσ), mul_pow]
  have a3 : Integrable (fun x => |x| ^ 3) ρ := by
    rw [hρ, integrable_map_measure (by fun_prop) hYm]
    exact (h3.const_mul (σ⁻¹ ^ 3)).congr (.of_forall fun ω => (a3' ω).symm)
  have a4 : ∫ x, |x| ^ 3 ∂ρ = (∫ ω, |X 0 ω| ^ 3 ∂P) / σ ^ 3 := by
    rw [hρ, integral_map hYm (by fun_prop)]
    simp_rw [a3']
    rw [integral_const_mul]; field_simp
  set β := ∫ x, |x| ^ 3 ∂ρ with hβ
  have hβ0 : 0 < β := lt_of_lt_of_le one_pos (one_le_beta a1 a2 a3)
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn
  have hsn : 0 < √(n : ℝ) := sqrt_pos.2 hn0
  set S : Ω → ℝ := fun ω => ∑ i ∈ Finset.range n, X i ω with hS
  have hSm : AEMeasurable S P := Finset.aemeasurable_fun_sum _ fun i _ => hX i
  set μ := P.map fun ω => (σ * β)⁻¹ * S ω with hμ
  haveI : IsProbabilityMeasure μ := by rw [hμ]; infer_instance
  have hcf (t : ℝ) : charFun μ t = charFun ρ (t / β) ^ n := by
    rw [hμ, charFun_map_mul_comp hSm]
    have b1 := congrFun ((hind.restrict (Finset.range n)).charFun_map_fun_finsetSum_eq_prod fun i _ => hX i)
      ((σ * β)⁻¹ * t)
    rw [hS, b1, Finset.prod_apply]
    have b2 : ∀ i ∈ Finset.range n, charFun (P.map (X i)) ((σ * β)⁻¹ * t) = charFun ρ (t / β) := fun i _ => by
      rw [(hid i).map_eq, hρ, hY, charFun_map_mul_comp (hX 0)]
      congr 1; field_simp
    rw [Finset.prod_congr rfl b2, Finset.prod_const, Finset.card_range]
  have hmain := aux a1 a2 a3 hn hcf x
  rw [← hβ] at hmain
  have e1 : cdf μ (√n / β * x) = P.real {ω | S ω / (σ * √n) ≤ x} := by
    rw [cdf_eq_real, hμ, map_measureReal_apply_of_aemeasurable (hSm.const_mul _) measurableSet_Iic]
    congr 1; ext ω
    simp only [mem_preimage, mem_Iic, mem_ofPred_eq]
    rw [div_le_iff₀ (by positivity), inv_mul_le_iff₀ (by positivity)]
    have : σ * β * (√n / β * x) = x * (σ * √n) := by field_simp
    rw [this]
  rw [e1] at hmain
  refine hmain.trans_eq ?_
  rw [a4]; field_simp

end Thousand.BerryEsseen
