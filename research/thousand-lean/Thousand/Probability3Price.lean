import Mathlib.Probability.Distributions.Gaussian.Basic
import Mathlib.Probability.Moments.Covariance
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Calculus.ContDiff.Basic
import Mathlib.Tactic

/-!
# Price's theorem

The derivative of `E g(X, Y)` for jointly normal `X, Y` with respect to the correlation.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Filter Topology Real

namespace Thousand.Price

/-- The standard normal distribution. -/
local notation "γ" => gaussianReal 0 1

/-! ### Integrability of functions of polynomial growth -/

theorem integrable_pow (k : ℕ) : Integrable (fun x : ℝ => (1 + |x|) ^ k) γ := by
  have h1 : MemLp (fun x : ℝ => 1 + |x|) (k : ENNReal) γ := by
    have h2 : MemLp (fun x : ℝ => x) (k : ENNReal) γ := memLp_id_gaussianReal' _ (ENNReal.natCast_ne_top k)
    exact (memLp_const 1).add h2.norm
  have h3 := h1.integrable_norm_pow'
  refine h3.congr (.of_forall fun x => ?_)
  simp only [Real.norm_eq_abs]; rw [abs_of_nonneg (by positivity)]

theorem integrable_of_le {f : ℝ → ℝ} (hf : Continuous f) {C : ℝ} {k : ℕ} (h : ∀ x, |f x| ≤ C * (1 + |x|) ^ k) :
    Integrable f γ :=
  ((integrable_pow k).const_mul C).mono' hf.aestronglyMeasurable (.of_forall h)

theorem integrable_prod_pow (C : ℝ) (k : ℕ) :
    Integrable (fun q : ℝ × ℝ => C * ((1 + |q.1|) * (1 + |q.2|)) ^ k) ((γ).prod γ) := by
  simp only [mul_pow]
  exact ((integrable_pow k).mul_prod (integrable_pow k)).const_mul C

theorem integrable_of_le₂ {f : ℝ × ℝ → ℝ} (hf : Continuous f) {C : ℝ} {k : ℕ}
    (h : ∀ q, |f q| ≤ C * ((1 + |q.1|) * (1 + |q.2|)) ^ k) : Integrable f ((γ).prod γ) :=
  (integrable_prod_pow C k).mono' hf.aestronglyMeasurable (.of_forall h)

/-! ### Integration by parts -/

theorem hasDerivAt_pdf (x : ℝ) : HasDerivAt (gaussianPDFReal 0 1) (-(x * gaussianPDFReal 0 1 x)) x := by
  have h1 : HasDerivAt (fun x : ℝ => -(x - 0) ^ 2 / (2 * ((1 : NNReal) : ℝ))) (-x) x := by
    have h3 : HasDerivAt (fun x : ℝ => -(x ^ 2) / 2) (-(2 * x) / 2) x := by
      simpa using ((hasDerivAt_pow 2 x).neg).div_const 2
    convert h3 using 1
    · ext y; simp
    · ring
  have h2 := h1.exp.const_mul (√(2 * π * ((1 : NNReal) : ℝ)))⁻¹
  rw [gaussianPDFReal_def]
  convert h2 using 1; ring

/-- Gaussian integration by parts: `E[Z h(Z)] = E[h'(Z)]`. -/
theorem integral_mul_eq {h h' : ℝ → ℝ} (hd : ∀ x, HasDerivAt h (h' x) x) (hc : Continuous h') {C C' : ℝ} {k k' : ℕ}
    (h1 : ∀ x, |h x| ≤ C * (1 + |x|) ^ k) (h2 : ∀ x, |h' x| ≤ C' * (1 + |x|) ^ k') :
    ∫ x, x * h x ∂γ = ∫ x, h' x ∂γ := by
  have hcont : Continuous h := continuous_iff_continuousAt.2 fun x => (hd x).continuousAt
  have hC : 0 ≤ C := by have := (abs_nonneg _).trans (h1 0); simpa using this
  have conv {f : ℝ → ℝ} (hf : Integrable f γ) : Integrable fun x => f x * gaussianPDFReal 0 1 x := by
    rw [gaussianReal_of_var_ne_zero 0 one_ne_zero, integrable_withDensity_iff (measurable_gaussianPDF 0 1)
      (.of_forall fun x => ENNReal.ofReal_lt_top)] at hf
    simpa only [toReal_gaussianPDF] using hf
  have i1 := conv (integrable_of_le hcont h1)
  have i2 := conv (integrable_of_le hc h2)
  have i3 : Integrable (fun x => x * h x) γ := integrable_of_le (C := C) (k := k + 1) (by fun_prop) fun x => by
    rw [abs_mul, pow_succ]
    calc |x| * |h x| ≤ (1 + |x|) * (C * (1 + |x|) ^ k) := by gcongr; exacts [by linarith, h1 x]
      _ = _ := by ring
  have i3 := conv i3
  have key := integral_mul_deriv_eq_deriv_mul_of_integrable (u := h) (v := gaussianPDFReal 0 1)
    (v' := fun x => -(x * gaussianPDFReal 0 1 x)) (fun x _ => hd x) (fun x _ => hasDerivAt_pdf x)
    (by refine (i3.neg).congr (.of_forall fun x => ?_); simp only [Pi.neg_apply, Pi.mul_apply]; ring) i2 i1
  rw [integral_gaussianReal_eq_integral_smul one_ne_zero, integral_gaussianReal_eq_integral_smul one_ne_zero]
  simp only [smul_eq_mul]
  have e1 : ∫ x, gaussianPDFReal 0 1 x * (x * h x) = -∫ x, h x * -(x * gaussianPDFReal 0 1 x) := by
    rw [← integral_neg]; congr 1; ext x; ring
  rw [e1, key, neg_neg]; congr 1; ext x; ring

/-! ### The theorem -/

/-- The bivariate normal distribution with the means `m₁, m₂`, the standard deviations `σ₁, σ₂` and the correlation `ρ`:
the distribution of `(m₁ + σ₁ U, m₂ + σ₂ (ρ U + √(1 - ρ²) V))` for independent standard normal `U, V`. -/
noncomputable def binormal (m₁ m₂ σ₁ σ₂ ρ : ℝ) : Measure (ℝ × ℝ) :=
  ((γ).prod γ).map fun q => (m₁ + σ₁ * q.1, m₂ + σ₂ * (ρ * q.1 + √(1 - ρ ^ 2) * q.2))

/-- A function of polynomial growth. -/
def PolyGrowth {E : Type*} [Norm E] (f : ℝ × ℝ → E) : Prop := ∃ (C : ℝ) (k : ℕ), ∀ p, ‖f p‖ ≤ C * (1 + ‖p‖) ^ k

set_option maxHeartbeats 1000000 in
/-- Q2733672, **Price's theorem**: let `X, Y` be jointly normal with the standard deviations `σ₁, σ₂` and the correlation
`ρ ∈ (-1, 1)`, and let `g` be a twice continuously differentiable function such that `g` and its derivatives up to the
order 2 have polynomial growth. Then `d/dρ E g(X, Y) = σ₁ σ₂ E (∂²g/∂x∂y)(X, Y)`. -/
theorem price {g : ℝ × ℝ → ℝ} (hg : ContDiff ℝ 2 g) (h0 : PolyGrowth g) (h1 : PolyGrowth (fderiv ℝ g))
    (h2 : PolyGrowth (fderiv ℝ (fderiv ℝ g))) (m₁ m₂ σ₁ σ₂ : ℝ) {ρ : ℝ} (hρ : |ρ| < 1) :
    HasDerivAt (fun ρ => ∫ p, g p ∂binormal m₁ m₂ σ₁ σ₂ ρ)
      (σ₁ * σ₂ * ∫ p, fderiv ℝ (fderiv ℝ g) p (1, 0) (0, 1) ∂binormal m₁ m₂ σ₁ σ₂ ρ) ρ := by
  have hg1 : Differentiable ℝ g := hg.differentiable (by norm_num)
  have hg' : ContDiff ℝ 1 (fderiv ℝ g) := hg.fderiv_right (by norm_num)
  have hg2 : Differentiable ℝ (fderiv ℝ g) := hg'.differentiable (by norm_num)
  have hc1 : Continuous (fderiv ℝ g) := hg'.continuous
  have hc2 : Continuous (fderiv ℝ (fderiv ℝ g)) := (hg'.fderiv_right (m := 0) (by norm_num)).continuous
  -- the map `T r (u, v)`
  set T : ℝ → ℝ × ℝ → ℝ × ℝ := fun r q => (m₁ + σ₁ * q.1, m₂ + σ₂ * (r * q.1 + √(1 - r ^ 2) * q.2)) with hT
  have hTc (r : ℝ) : Continuous (T r) := by fun_prop
  have hbin (r : ℝ) (f : ℝ × ℝ → ℝ) (hf : Continuous f) :
      ∫ p, f p ∂binormal m₁ m₂ σ₁ σ₂ r = ∫ q, f (T r q) ∂((γ).prod γ) :=
    integral_map (hTc r).measurable.aemeasurable hf.aestronglyMeasurable
  rw [hbin ρ (fun p => fderiv ℝ (fderiv ℝ g) p (1, 0) (0, 1)) (by fun_prop)]
  simp_rw [hbin _ g hg.continuous]
  -- bounds
  set M := 1 + |m₁| + |m₂| + |σ₁| + 2 * |σ₂| with hM
  have hM0 : 0 ≤ M := by positivity
  have hTb (r : ℝ) (hr : |r| ≤ 1) (q : ℝ × ℝ) : 1 + ‖T r q‖ ≤ M * ((1 + |q.1|) * (1 + |q.2|)) := by
    have hs : |√(1 - r ^ 2)| ≤ 1 := by
      rw [abs_of_nonneg (sqrt_nonneg _), sqrt_le_one]; nlinarith [sq_nonneg r]
    have a1 := abs_nonneg q.1
    have a2 := abs_nonneg q.2
    have b1 : |m₁ + σ₁ * q.1| ≤ |m₁| + |σ₁| * |q.1| := (abs_add_le _ _).trans (by rw [abs_mul])
    have b2 : |m₂ + σ₂ * (r * q.1 + √(1 - r ^ 2) * q.2)| ≤ |m₂| + |σ₂| * (|q.1| + |q.2|) := by
      refine (abs_add_le _ _).trans ?_
      rw [abs_mul]
      gcongr
      refine (abs_add_le _ _).trans ?_
      rw [abs_mul, abs_mul]
      gcongr
      · exact mul_le_of_le_one_left a1 hr
      · exact mul_le_of_le_one_left a2 hs
    have b3 : 1 ≤ (1 + |q.1|) * (1 + |q.2|) := by nlinarith [mul_nonneg a1 a2]
    have b4 : |q.1| ≤ (1 + |q.1|) * (1 + |q.2|) := by nlinarith [mul_nonneg a1 a2]
    have b5 : |q.2| ≤ (1 + |q.1|) * (1 + |q.2|) := by nlinarith [mul_nonneg a1 a2]
    set w := (1 + |q.1|) * (1 + |q.2|)
    have c1 := mul_le_mul_of_nonneg_left b4 (abs_nonneg σ₁)
    have c2 := mul_le_mul_of_nonneg_left b4 (abs_nonneg σ₂)
    have c3 := mul_le_mul_of_nonneg_left b5 (abs_nonneg σ₂)
    have c4 := mul_le_mul_of_nonneg_left b3 (abs_nonneg m₁)
    have c5 := mul_le_mul_of_nonneg_left b3 (abs_nonneg m₂)
    have c6 := mul_nonneg (abs_nonneg σ₁) (zero_le_one.trans b3)
    have c7 := mul_nonneg (abs_nonneg σ₂) (zero_le_one.trans b3)
    rw [hM]
    have hmax : ‖T r q‖ ≤ |m₁| * w + |m₂| * w + |σ₁| * w + 2 * |σ₂| * w := by
      rw [Prod.norm_def]
      refine max_le ?_ ?_
      · change |m₁ + σ₁ * q.1| ≤ _
        have := mul_nonneg (abs_nonneg m₂) (zero_le_one.trans b3)
        linarith
      · change |m₂ + σ₂ * (r * q.1 + √(1 - r ^ 2) * q.2)| ≤ _
        have := mul_nonneg (abs_nonneg m₁) (zero_le_one.trans b3)
        linarith
    linarith
  have hgrow {E : Type} [NormedAddCommGroup E] {f : ℝ × ℝ → E} (hf : PolyGrowth f) :
      ∃ (C : ℝ) (k : ℕ), 0 ≤ C ∧ ∀ r, |r| ≤ 1 → ∀ q, ‖f (T r q)‖ ≤ C * ((1 + |q.1|) * (1 + |q.2|)) ^ k := by
    obtain ⟨C, k, h⟩ := hf
    have hC : 0 ≤ C := by have := (norm_nonneg _).trans (h 0); simpa using this
    refine ⟨C * M ^ k, k, by positivity, fun r hr q => (h _).trans ?_⟩
    rw [mul_assoc, ← mul_pow]
    gcongr
    exact hTb r hr q
  obtain ⟨C₀, k₀, hC₀, b₀⟩ := hgrow h0
  obtain ⟨C₁, k₁, hC₁, b₁⟩ := hgrow h1
  obtain ⟨C₂, k₂, hC₂, b₂⟩ := hgrow (E := ℝ × ℝ →L[ℝ] ℝ × ℝ →L[ℝ] ℝ) h2
  have hρ1 : |ρ| ≤ 1 := hρ.le
  -- the partial derivatives
  set gy : ℝ × ℝ → ℝ := fun p => fderiv ℝ g p (0, 1) with hgy
  set gxy : ℝ × ℝ → ℝ := fun p => fderiv ℝ (fderiv ℝ g) p (1, 0) (0, 1) with hgxy
  set gyy : ℝ × ℝ → ℝ := fun p => fderiv ℝ (fderiv ℝ g) p (0, 1) (0, 1) with hgyy
  have cgy : Continuous gy := by fun_prop
  have cgxy : Continuous gxy := by fun_prop
  have cgyy : Continuous gyy := by fun_prop
  have n1 : ‖((0, 1) : ℝ × ℝ)‖ = 1 := by simp [Prod.norm_def]
  have n2 : ‖((1, 0) : ℝ × ℝ)‖ = 1 := by simp [Prod.norm_def]
  have bgy (r : ℝ) (hr : |r| ≤ 1) (q : ℝ × ℝ) : |gy (T r q)| ≤ C₁ * ((1 + |q.1|) * (1 + |q.2|)) ^ k₁ := by
    have := (fderiv ℝ g (T r q)).le_opNorm (0, 1)
    rw [n1, mul_one] at this
    exact this.trans (b₁ r hr q)
  have b2 (q : ℝ × ℝ) (a b : ℝ × ℝ) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) :
      |fderiv ℝ (fderiv ℝ g) (T ρ q) a b| ≤ C₂ * ((1 + |q.1|) * (1 + |q.2|)) ^ k₂ := by
    have h3 := (fderiv ℝ (fderiv ℝ g) (T ρ q) a).le_opNorm b
    have h4 := (fderiv ℝ (fderiv ℝ g) (T ρ q)).le_opNorm a
    rw [hb, mul_one] at h3; rw [ha, mul_one] at h4
    exact (h3.trans h4).trans (b₂ ρ hρ1 q)
  have dgy (p : ℝ × ℝ) : HasFDerivAt gy ((fderiv ℝ (fderiv ℝ g) p).flip (0, 1)) p :=
    ((hg2 p).hasFDerivAt.clm_apply (hasFDerivAt_const _ _)).congr_fderiv (by ext v <;> simp)
  have hs0 : 0 < 1 - ρ ^ 2 := by nlinarith [abs_lt.1 hρ]
  have hsρ : 0 < √(1 - ρ ^ 2) := sqrt_pos.2 hs0
  -- differentiation under the integral
  set F' : ℝ → ℝ × ℝ → ℝ := fun r q => gy (T r q) * (σ₂ * (q.1 - r / √(1 - r ^ 2) * q.2)) with hF'
  set ρ₁ := (1 + |ρ|) / 2 with hρ₁
  have hρ₁0 : 0 ≤ ρ₁ := by positivity
  have hρ₁1 : ρ₁ < 1 := by linarith
  have hsρ₁ : 0 < √(1 - ρ₁ ^ 2) := sqrt_pos.2 (by nlinarith)
  have hderiv := hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := (γ).prod γ) (x₀ := ρ)
    (s := Metric.ball 0 ρ₁) (F := fun r q => g (T r q)) (F' := F')
    (bound := fun q => C₁ * (|σ₂| * (1 + 1 / √(1 - ρ₁ ^ 2))) * ((1 + |q.1|) * (1 + |q.2|)) ^ (k₁ + 1))
    (Metric.isOpen_ball.mem_nhds (by rw [mem_ball_zero_iff, Real.norm_eq_abs]; linarith))
    (.of_forall fun r => (hg.continuous.comp (hTc r)).aestronglyMeasurable)
    (integrable_of_le₂ (hg.continuous.comp (hTc ρ)) (b₀ ρ hρ1))
    (by
      have : Continuous (F' ρ) := (cgy.comp (hTc ρ)).mul (by fun_prop)
      exact this.aestronglyMeasurable)
    (.of_forall fun q r hr => by
      rw [mem_ball_zero_iff, Real.norm_eq_abs] at hr
      have hr1 : |r| ≤ 1 := by linarith
      have a1 := abs_nonneg q.1
      have a2 := abs_nonneg q.2
      have hsr : √(1 - ρ₁ ^ 2) ≤ √(1 - r ^ 2) := sqrt_le_sqrt (by
        have : |r| ^ 2 ≤ ρ₁ ^ 2 := by gcongr
        rw [sq_abs] at this; linarith)
      have h3 : |r / √(1 - r ^ 2)| ≤ 1 / √(1 - ρ₁ ^ 2) := by
        rw [abs_div, abs_of_nonneg (sqrt_nonneg _)]; gcongr
      have h4 : |q.1 - r / √(1 - r ^ 2) * q.2| ≤ (1 + 1 / √(1 - ρ₁ ^ 2)) * ((1 + |q.1|) * (1 + |q.2|)) := by
        calc |q.1 - r / √(1 - r ^ 2) * q.2| ≤ |q.1| + |r / √(1 - r ^ 2)| * |q.2| := by
              rw [← abs_mul]; exact abs_sub _ _
          _ ≤ |q.1| + 1 / √(1 - ρ₁ ^ 2) * |q.2| := by gcongr
          _ ≤ 1 * ((1 + |q.1|) * (1 + |q.2|)) + 1 / √(1 - ρ₁ ^ 2) * ((1 + |q.1|) * (1 + |q.2|)) := by
              gcongr <;> nlinarith [mul_nonneg a1 a2]
          _ = _ := by ring
      rw [hF', Real.norm_eq_abs, abs_mul, abs_mul, pow_succ]
      calc |gy (T r q)| * (|σ₂| * |q.1 - r / √(1 - r ^ 2) * q.2|)
          ≤ (C₁ * ((1 + |q.1|) * (1 + |q.2|)) ^ k₁) *
            (|σ₂| * ((1 + 1 / √(1 - ρ₁ ^ 2)) * ((1 + |q.1|) * (1 + |q.2|)))) := by
              gcongr; exact bgy r hr1 q
        _ = _ := by ring)
    (integrable_prod_pow _ _)
    (.of_forall fun q r hr => by
      rw [mem_ball_zero_iff, Real.norm_eq_abs] at hr
      have hs : 0 < 1 - r ^ 2 := by nlinarith [abs_lt.1 (hr.trans hρ₁1)]
      have d1 : HasDerivAt (fun r : ℝ => √(1 - r ^ 2)) (-(r / √(1 - r ^ 2))) r := by
        have := ((hasDerivAt_pow 2 r).const_sub 1).sqrt hs.ne'
        convert this using 1
        have := (sqrt_pos.2 hs).ne'
        field_simp; simp [mul_comm]
      have d2 : HasDerivAt (fun r : ℝ => T r q) (0, σ₂ * (1 * q.1 + -(r / √(1 - r ^ 2)) * q.2)) r :=
        (hasDerivAt_const r _).prodMk
          ((((hasDerivAt_id r).mul_const q.1).add (d1.mul_const q.2)).const_mul σ₂ |>.const_add m₂)
      have d3 := (hg1 (T r q)).hasFDerivAt.comp_hasDerivAt r d2
      refine HasDerivAt.congr_deriv (show HasDerivAt _ _ _ from d3) ?_
      have e1 : ((0, σ₂ * (1 * q.1 + -(r / √(1 - r ^ 2)) * q.2)) : ℝ × ℝ) =
          (σ₂ * (q.1 - r / √(1 - r ^ 2) * q.2)) • ((0, 1) : ℝ × ℝ) := by
        ext
        · simp
        · simp only [Prod.smul_mk, smul_eq_mul]; ring
      rw [e1, map_smul, smul_eq_mul, mul_comm])
  refine hderiv.2.congr_deriv ?_
  -- integration by parts in each variable
  have slice (a : ℝ) (k : ℕ) (C : ℝ) (b : ℝ) : C * ((1 + |a|) * (1 + |b|)) ^ k = C * (1 + |b|) ^ k * (1 + |a|) ^ k := by
    rw [mul_pow]; ring
  have slice' (a : ℝ) (k : ℕ) (C : ℝ) (b : ℝ) : C * ((1 + |a|) * (1 + |b|)) ^ k = C * (1 + |a|) ^ k * (1 + |b|) ^ k := by
    rw [mul_pow]; ring
  have i1 : Integrable (fun q : ℝ × ℝ => q.1 * gy (T ρ q)) ((γ).prod γ) :=
    integrable_of_le₂ (C := C₁) (k := k₁ + 1) (continuous_fst.mul (cgy.comp (hTc ρ))) fun q => by
      have a1 := abs_nonneg q.1
      have a2 := abs_nonneg q.2
      rw [abs_mul, pow_succ]
      calc |q.1| * |gy (T ρ q)| ≤ ((1 + |q.1|) * (1 + |q.2|)) * (C₁ * ((1 + |q.1|) * (1 + |q.2|)) ^ k₁) := by
            gcongr
            · nlinarith [mul_nonneg a1 a2]
            · exact bgy ρ hρ1 q
        _ = _ := by ring
  have i2 : Integrable (fun q : ℝ × ℝ => q.2 * gy (T ρ q)) ((γ).prod γ) :=
    integrable_of_le₂ (C := C₁) (k := k₁ + 1) (continuous_snd.mul (cgy.comp (hTc ρ))) fun q => by
      have a1 := abs_nonneg q.1
      have a2 := abs_nonneg q.2
      rw [abs_mul, pow_succ]
      calc |q.2| * |gy (T ρ q)| ≤ ((1 + |q.1|) * (1 + |q.2|)) * (C₁ * ((1 + |q.1|) * (1 + |q.2|)) ^ k₁) := by
            gcongr
            · nlinarith [mul_nonneg a1 a2]
            · exact bgy ρ hρ1 q
        _ = _ := by ring
  have j1 : Integrable (fun q => gxy (T ρ q)) ((γ).prod γ) :=
    integrable_of_le₂ (cgxy.comp (hTc ρ)) fun q => b2 q _ _ n2 n1
  have j2 : Integrable (fun q => gyy (T ρ q)) ((γ).prod γ) :=
    integrable_of_le₂ (cgyy.comp (hTc ρ)) fun q => b2 q _ _ n1 n1
  have e1 : ∫ q, q.1 * gy (T ρ q) ∂((γ).prod γ) =
      ∫ q, (σ₁ * gxy (T ρ q) + σ₂ * ρ * gyy (T ρ q)) ∂((γ).prod γ) := by
    rw [integral_prod_symm _ i1, integral_prod_symm (fun q => σ₁ * gxy (T ρ q) + σ₂ * ρ * gyy (T ρ q))
      ((j1.const_mul σ₁).add (j2.const_mul (σ₂ * ρ)))]
    refine integral_congr_ae (.of_forall fun v => ?_)
    refine integral_mul_eq (h := fun u => gy (T ρ (u, v))) (fun u => ?_)
      (by have := (cgxy.comp (hTc ρ)); have := (cgyy.comp (hTc ρ)); fun_prop) (C := C₁ * (1 + |v|) ^ k₁) (k := k₁)
      (C' := (|σ₁| + |σ₂ * ρ|) * (C₂ * (1 + |v|) ^ k₂)) (k' := k₂) (fun u => ?_) fun u => ?_
    · have d1 : HasDerivAt (fun u : ℝ => T ρ (u, v)) (σ₁, σ₂ * ρ) u := by
        refine HasDerivAt.prodMk ?_ ?_
        · simpa using ((hasDerivAt_id u).const_mul σ₁).const_add m₁
        · simpa using (((((hasDerivAt_id u).const_mul ρ).add_const (√(1 - ρ ^ 2) * v)).const_mul σ₂).const_add m₂)
      have d2 := (dgy (T ρ (u, v))).comp_hasDerivAt u d1
      refine HasDerivAt.congr_deriv (show HasDerivAt _ _ _ from d2) ?_
      have e2 : ((σ₁, σ₂ * ρ) : ℝ × ℝ) = σ₁ • (1, 0) + (σ₂ * ρ) • (0, 1) := by ext <;> simp
      rw [e2, map_add, map_smul, map_smul]; rfl
    · rw [← slice]; exact bgy ρ hρ1 (u, v)
    · rw [mul_assoc (|σ₁| + |σ₂ * ρ|), ← slice, add_mul]
      refine (abs_add_le _ _).trans ?_
      rw [abs_mul, abs_mul (σ₂ * ρ)]
      gcongr
      · exact b2 (u, v) _ _ n2 n1
      · exact b2 (u, v) _ _ n1 n1
  have e2 : ∫ q, q.2 * gy (T ρ q) ∂((γ).prod γ) = ∫ q, σ₂ * √(1 - ρ ^ 2) * gyy (T ρ q) ∂((γ).prod γ) := by
    rw [integral_prod _ i2, integral_prod _ (j2.const_mul _)]
    refine integral_congr_ae (.of_forall fun u => ?_)
    refine integral_mul_eq (h := fun v => gy (T ρ (u, v))) (fun v => ?_)
      (by have := (cgyy.comp (hTc ρ)); fun_prop) (C := C₁ * (1 + |u|) ^ k₁) (k := k₁)
      (C' := |σ₂ * √(1 - ρ ^ 2)| * (C₂ * (1 + |u|) ^ k₂)) (k' := k₂) (fun v => ?_) fun v => ?_
    · have d1 : HasDerivAt (fun v : ℝ => T ρ (u, v)) (0, σ₂ * √(1 - ρ ^ 2)) v := by
        refine HasDerivAt.prodMk (hasDerivAt_const _ _) ?_
        simpa using (((((hasDerivAt_id v).const_mul (√(1 - ρ ^ 2))).const_add (ρ * u)).const_mul σ₂).const_add m₂)
      have d2 := (dgy (T ρ (u, v))).comp_hasDerivAt v d1
      refine HasDerivAt.congr_deriv (show HasDerivAt _ _ _ from d2) ?_
      have e2 : ((0, σ₂ * √(1 - ρ ^ 2)) : ℝ × ℝ) = (σ₂ * √(1 - ρ ^ 2)) • (0, 1) := by ext <;> simp
      rw [e2, map_smul]; rfl
    · rw [← slice']; exact bgy ρ hρ1 (u, v)
    · rw [mul_assoc |σ₂ * √(1 - ρ ^ 2)|, ← slice', abs_mul (σ₂ * √(1 - ρ ^ 2))]
      gcongr
      exact b2 (u, v) _ _ n1 n1
  have e3 : ∫ q, F' ρ q ∂((γ).prod γ) = σ₂ * ∫ q, q.1 * gy (T ρ q) ∂((γ).prod γ) -
      σ₂ * (ρ / √(1 - ρ ^ 2)) * ∫ q, q.2 * gy (T ρ q) ∂((γ).prod γ) := by
    rw [← integral_const_mul, ← integral_const_mul, ← integral_sub (i1.const_mul _) (i2.const_mul _)]
    congr 1; ext q; rw [hF']; ring
  rw [e3, e1, e2, integral_add (j1.const_mul _) (j2.const_mul _), integral_const_mul, integral_const_mul,
    integral_const_mul]
  field_simp; ring

/-- The distribution `binormal` is a normal distribution in the plane. -/
theorem isGaussian_binormal (m₁ m₂ σ₁ σ₂ ρ : ℝ) : IsGaussian (binormal m₁ m₂ σ₁ σ₂ ρ) := by
  let L : ℝ × ℝ →L[ℝ] ℝ × ℝ :=
    (σ₁ • ContinuousLinearMap.fst ℝ ℝ ℝ).prod
      (σ₂ • (ρ • ContinuousLinearMap.fst ℝ ℝ ℝ + √(1 - ρ ^ 2) • ContinuousLinearMap.snd ℝ ℝ ℝ))
  have h : binormal m₁ m₂ σ₁ σ₂ ρ = (((γ).prod γ).map L).map fun p => (m₁, m₂) + p := by
    rw [Measure.map_map (by fun_prop) (by fun_prop)]; rfl
  rw [h]; infer_instance

/-- The correlation: for `ρ ∈ [-1, 1]` the covariance of the two coordinates is `ρ σ₁ σ₂`. -/
theorem covariance_binormal (m₁ m₂ σ₁ σ₂ : ℝ) (ρ : ℝ) :
    ∫ p, (p.1 - m₁) * (p.2 - m₂) ∂binormal m₁ m₂ σ₁ σ₂ ρ = ρ * σ₁ * σ₂ := by
  rw [binormal, integral_map (by fun_prop) (by fun_prop)]
  have h2 : ∫ u : ℝ, u * u ∂γ = 1 := by
    have := integral_mul_eq (h := fun u => u) (h' := fun _ => 1) (fun u => hasDerivAt_id u) continuous_const
      (C := 1) (k := 1) (C' := 1) (k' := 0) (fun x => by rw [pow_one]; linarith) (fun x => by simp)
    rw [this]; simp
  have i1 : Integrable (fun q : ℝ × ℝ => q.1 * q.1) ((γ).prod γ) :=
    integrable_of_le₂ (C := 1) (k := 2) (by fun_prop) fun q => by
      rw [abs_mul, one_mul, sq]
      have a1 := abs_nonneg q.1
      have a2 := abs_nonneg q.2
      gcongr <;> nlinarith [mul_nonneg a1 a2]
  have i2 : Integrable (fun q : ℝ × ℝ => q.1 * q.2) ((γ).prod γ) :=
    integrable_of_le₂ (C := 1) (k := 1) (by fun_prop) fun q => by
      rw [abs_mul, one_mul, pow_one]
      have a1 := abs_nonneg q.1
      have a2 := abs_nonneg q.2
      nlinarith [mul_nonneg a1 a2]
  have e1 : ∫ q : ℝ × ℝ, q.1 * q.1 ∂((γ).prod γ) = 1 := by
    rw [integral_prod _ i1]; simp [h2]
  have e2 : ∫ q : ℝ × ℝ, q.1 * q.2 ∂((γ).prod γ) = 0 := by
    rw [integral_prod_mul (fun u : ℝ => u) fun v : ℝ => v]; simp
  have e3 : ∀ q : ℝ × ℝ, (m₁ + σ₁ * q.1 - m₁) * (m₂ + σ₂ * (ρ * q.1 + √(1 - ρ ^ 2) * q.2) - m₂) =
      ρ * σ₁ * σ₂ * (q.1 * q.1) + σ₁ * σ₂ * √(1 - ρ ^ 2) * (q.1 * q.2) := fun q => by ring
  simp only [e3]
  rw [integral_add (i1.const_mul _) (i2.const_mul _), integral_const_mul, integral_const_mul, e1, e2]; ring

/-! ### Derivatives of higher order -/

section Higher

open scoped ContDiff

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- `g` is smooth and all its derivatives have polynomial growth. -/
def Good (g : ℝ × ℝ → E) : Prop := ContDiff ℝ ∞ g ∧ ∀ k, PolyGrowth (iteratedFDeriv ℝ k g)

theorem Good.fderiv {g : ℝ × ℝ → E} (h : Good g) : Good (fderiv ℝ g) := by
  refine ⟨h.1.fderiv_right (by simp), fun k => ?_⟩
  obtain ⟨C, m, hC⟩ := h.2 (k + 1)
  exact ⟨C, m, fun p => by rw [norm_iteratedFDeriv_fderiv]; exact hC p⟩

theorem Good.growth {g : ℝ × ℝ → E} (h : Good g) : PolyGrowth g := by
  obtain ⟨C, m, hC⟩ := h.2 0
  exact ⟨C, m, fun p => by rw [← norm_iteratedFDeriv_zero (𝕜 := ℝ)]; exact hC p⟩

theorem Good.clm {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] {g : ℝ × ℝ → E} (h : Good g) (L : E →L[ℝ] F) :
    Good (fun p => L (g p)) := by
  refine ⟨L.contDiff.comp h.1, fun k => ?_⟩
  obtain ⟨C, m, hC⟩ := h.2 k
  refine ⟨‖L‖ * C, m, fun p => ?_⟩
  have := L.iteratedFDeriv_comp_left (x := p) (h.1.contDiffAt) (i := k) (by exact_mod_cast le_top)
  change ‖iteratedFDeriv ℝ k (L ∘ g) p‖ ≤ _
  rw [this, mul_assoc]
  exact (L.norm_compContinuousMultilinearMap_le _).trans (by gcongr; exact hC p)

/-- The mixed derivative `∂²g/∂x∂y`. -/
noncomputable def D (g : ℝ × ℝ → ℝ) (p : ℝ × ℝ) : ℝ := _root_.fderiv ℝ (_root_.fderiv ℝ g) p (1, 0) (0, 1)

theorem Good.D {g : ℝ × ℝ → ℝ} (h : Good g) : Good (D g) :=
  (h.fderiv.fderiv.clm (ContinuousLinearMap.apply ℝ _ ((1 : ℝ), (0 : ℝ)))).clm (ContinuousLinearMap.apply ℝ ℝ ((0 : ℝ), (1 : ℝ)))

/-- Q2733672, **Price's theorem** for the derivative of any order: if `g` is smooth and all its derivatives have polynomial growth, then
`dⁿ/dρⁿ E g(X, Y) = (σ₁ σ₂)ⁿ E (∂²ⁿg/∂xⁿ∂yⁿ)(X, Y)` for `|ρ| < 1`. -/
theorem price_n (m₁ m₂ σ₁ σ₂ : ℝ) (n : ℕ) : ∀ {g : ℝ × ℝ → ℝ}, Good g → ∀ {ρ : ℝ}, |ρ| < 1 →
    iteratedDeriv n (fun ρ => ∫ p, g p ∂binormal m₁ m₂ σ₁ σ₂ ρ) ρ =
      (σ₁ * σ₂) ^ n * ∫ p, D^[n] g p ∂binormal m₁ m₂ σ₁ σ₂ ρ := by
  induction n with
  | zero => intro g _ ρ _; simp
  | succ n ih =>
    intro g hg ρ hρ
    have he : deriv (fun ρ => ∫ p, g p ∂binormal m₁ m₂ σ₁ σ₂ ρ) =ᶠ[𝓝 ρ]
        fun ρ => (σ₁ * σ₂) * ∫ p, D g p ∂binormal m₁ m₂ σ₁ σ₂ ρ := by
      filter_upwards [(isOpen_lt continuous_abs continuous_const).mem_nhds hρ] with r hr
      exact (price (hg.1.of_le (WithTop.coe_le_coe.2 le_top)) hg.growth hg.fderiv.growth hg.fderiv.fderiv.growth m₁ m₂ σ₁ σ₂ hr).deriv
    rw [iteratedDeriv_succ', he.iteratedDeriv_eq, iteratedDeriv_const_mul_field, ih hg.D hρ, Function.iterate_succ_apply]
    ring

end Higher

end Thousand.Price
