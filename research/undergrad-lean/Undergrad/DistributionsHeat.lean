import Mathlib
import Undergrad.DistributionsLaplace

/-!
# The heat equation on a Euclidean space

Entry 132 of the undergraduate list.
-/

open MeasureTheory Filter Topology Set Module Metric
open scoped ContDiff
open InnerProductSpace Laplacian

set_option linter.unusedSectionVars false

namespace Undergrad.Heat

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-! ### Convolution of a Gaussian-bounded kernel with a bounded function -/

/-- The convolution `x ↦ ∫ k(x - y) f(y) dy`. -/
noncomputable def conv (k f : E → ℝ) (x : E) : ℝ := ∫ y, k (x - y) * f y

lemma integrable_gauss {b : ℝ} (hb : 0 < b) : Integrable fun z : E => Real.exp (-b * ‖z‖ ^ 2) := by
  have h := GaussianFourier.integrable_cexp_neg_mul_sq_norm_add (V := E) (b := (b : ℂ))
    (by simpa using hb) 0 0
  refine h.norm.congr (ae_of_all _ fun z => ?_)
  simp only [Complex.norm_exp]
  congr 1
  simp [← Complex.ofReal_pow]

lemma gauss_shift {b : ℝ} (hb : 0 < b) {x x' y : E} (h : ‖x' - x‖ ≤ 1) :
    Real.exp (-b * ‖x' - y‖ ^ 2) ≤ Real.exp b * Real.exp (-(b / 2) * ‖x - y‖ ^ 2) := by
  rw [← Real.exp_add, Real.exp_le_exp]
  have h1 : ‖x - y‖ ≤ ‖x' - x‖ + ‖x' - y‖ := by
    have := norm_sub_le (x' - y) (x' - x)
    rw [show x' - y - (x' - x) = x - y by abel] at this
    linarith
  have h2 : ‖x - y‖ ^ 2 ≤ 2 * ‖x' - y‖ ^ 2 + 2 := by
    nlinarith [norm_nonneg (x - y), norm_nonneg (x' - y), norm_nonneg (x' - x),
      sq_nonneg (‖x' - y‖ - ‖x' - x‖)]
  nlinarith

variable {f : E → ℝ} {M C b : ℝ} {k : E → ℝ}

lemma integrable_bound (hb : 0 < b) (D : ℝ) (x : E) :
    Integrable fun y : E => D * (Real.exp b * Real.exp (-(b / 2) * ‖x - y‖ ^ 2)) :=
  (((integrable_gauss (E := E) (half_pos hb)).comp_sub_left x).const_mul _).const_mul _

lemma continuous_conv (hf : Continuous f) (hM : ∀ x, |f x| ≤ M) (hk : Continuous k) (hb : 0 < b)
    (hkb : ∀ z, |k z| ≤ C * Real.exp (-b * ‖z‖ ^ 2)) : Continuous (conv k f) := by
  have hC : 0 ≤ C := by
    have := (abs_nonneg _).trans (hkb 0); simpa using this
  have hM0 : 0 ≤ M := (abs_nonneg _).trans (hM 0)
  refine continuous_iff_continuousAt.2 fun x => ?_
  refine continuousAt_of_dominated (bound := fun y =>
    C * M * (Real.exp b * Real.exp (-(b / 2) * ‖x - y‖ ^ 2))) ?_ ?_ (integrable_bound hb _ x) ?_
  · exact Eventually.of_forall fun x' => (by fun_prop : Continuous fun y =>
      k (x' - y) * f y).aestronglyMeasurable
  · filter_upwards [closedBall_mem_nhds x one_pos] with x' hx'
    refine ae_of_all _ fun y => ?_
    rw [mem_closedBall, dist_eq_norm] at hx'
    rw [Real.norm_eq_abs, abs_mul]
    calc |k (x' - y)| * |f y| ≤ (C * Real.exp (-b * ‖x' - y‖ ^ 2)) * M :=
          mul_le_mul (hkb _) (hM _) (abs_nonneg _) (by positivity)
      _ ≤ (C * (Real.exp b * Real.exp (-(b / 2) * ‖x - y‖ ^ 2))) * M := by
          gcongr; exact gauss_shift hb hx'
      _ = _ := by ring
  · exact ae_of_all _ fun y => (by fun_prop : Continuous fun x' =>
      k (x' - y) * f y).continuousAt

lemma integrable_conv (hf : Continuous f) (hM : ∀ x, |f x| ≤ M) (hk : Continuous k) (hb : 0 < b)
    (hkb : ∀ z, |k z| ≤ C * Real.exp (-b * ‖z‖ ^ 2)) (x : E) :
    Integrable fun y => k (x - y) * f y := by
  have hC : 0 ≤ C := by
    have := (abs_nonneg _).trans (hkb 0); simpa using this
  refine ((((integrable_gauss (E := E) hb).comp_sub_left x).const_mul C).mul_const M).mono'
    (by fun_prop : Continuous fun y => k (x - y) * f y).aestronglyMeasurable
    (ae_of_all _ fun y => ?_)
  rw [Real.norm_eq_abs, abs_mul]
  exact mul_le_mul (hkb _) (hM _) (abs_nonneg _) (by positivity)

lemma hasFDerivAt_conv (hf : Continuous f) (hM : ∀ x, |f x| ≤ M) (hk : ContDiff ℝ 1 k)
    (hb : 0 < b) (hkb : ∀ z, |k z| ≤ C * Real.exp (-b * ‖z‖ ^ 2))
    (hkb' : ∀ z, ‖fderiv ℝ k z‖ ≤ C * Real.exp (-b * ‖z‖ ^ 2)) :
    Differentiable ℝ (conv k f) ∧
      ∀ x v, fderiv ℝ (conv k f) x v = conv (fun z => fderiv ℝ k z v) f x := by
  have hC : 0 ≤ C := by
    have := (abs_nonneg _).trans (hkb 0); simpa using this
  have hk' := hk.continuous_fderiv (by simp)
  have hkc := hk.continuous
  have key : ∀ x : E, HasFDerivAt (conv k f) (∫ y, f y • fderiv ℝ k (x - y)) x := by
    intro x
    refine hasFDerivAt_integral_of_dominated_of_fderiv_le (bound := fun y =>
      C * M * (Real.exp b * Real.exp (-(b / 2) * ‖x - y‖ ^ 2)))
      (F' := fun x y => f y • fderiv ℝ k (x - y)) (s := ball x 1) (ball_mem_nhds x one_pos)
      ?_ (integrable_conv hf hM hkc hb hkb x) ?_ ?_ (integrable_bound hb _ x) ?_
    · exact Eventually.of_forall fun x' => (by fun_prop : Continuous fun y =>
        k (x' - y) * f y).aestronglyMeasurable
    · exact (by fun_prop : Continuous fun y => f y • fderiv ℝ k (x - y)).aestronglyMeasurable
    · refine ae_of_all _ fun y x' hx' => ?_
      rw [mem_ball, dist_eq_norm] at hx'
      rw [norm_smul, Real.norm_eq_abs]
      calc |f y| * ‖fderiv ℝ k (x' - y)‖ ≤ M * (C * Real.exp (-b * ‖x' - y‖ ^ 2)) :=
            mul_le_mul (hM _) (hkb' _) (norm_nonneg _) ((abs_nonneg _).trans (hM y))
        _ ≤ M * (C * (Real.exp b * Real.exp (-(b / 2) * ‖x - y‖ ^ 2))) := by
            have := (abs_nonneg _).trans (hM y)
            gcongr; exact gauss_shift hb hx'.le
        _ = _ := by ring
    · refine ae_of_all _ fun y x' _ => ?_
      have h1 : HasFDerivAt (fun x' : E => x' - y) (ContinuousLinearMap.id ℝ E) x' :=
        (hasFDerivAt_id x').sub_const y
      have := ((hk.differentiable (by simp) (x' - y)).hasFDerivAt.comp x' h1).mul_const (f y)
      simpa using this
  refine ⟨fun x => (key x).differentiableAt, fun x v => ?_⟩
  have hi : Integrable fun y => f y • fderiv ℝ k (x - y) := by
    refine ((((integrable_gauss (E := E) hb).comp_sub_left x).const_mul C).mul_const M).mono'
      (by fun_prop : Continuous fun y => f y • fderiv ℝ k (x - y)).aestronglyMeasurable
      (ae_of_all _ fun y => ?_)
    rw [norm_smul, Real.norm_eq_abs, mul_comm]
    exact mul_le_mul (hkb' _) (hM _) (abs_nonneg _) (by positivity)
  rw [(key x).fderiv, ContinuousLinearMap.integral_apply hi]
  refine integral_congr_ae (ae_of_all _ fun y => ?_)
  simp [mul_comm]

/-! ### The heat kernel -/

/-- Entry 132: the **heat kernel** `G_t(z) = (4πt) ^ (-d/2) exp (-|z|² / 4t)`. -/
noncomputable def heatKernel (t : ℝ) (z : E) : ℝ :=
  (4 * Real.pi * t) ^ (-(finrank ℝ E : ℝ) / 2) * Real.exp (-(4 * t)⁻¹ * ‖z‖ ^ 2)

lemma heatKernel_pos {t : ℝ} (ht : 0 < t) (z : E) : 0 < heatKernel t z := by
  unfold heatKernel; positivity

lemma hasFDerivAt_heatKernel (t : ℝ) (z : E) :
    HasFDerivAt (heatKernel t) ((-(2 * t)⁻¹ * heatKernel t z) • innerSL ℝ z) z := by
  have h := ((((hasStrictFDerivAt_norm_sq z).hasFDerivAt.const_mul (-(4 * t)⁻¹)).exp).const_mul
    ((4 * Real.pi * t) ^ (-(finrank ℝ E : ℝ) / 2)))
  refine h.congr_fderiv ?_
  ext v
  simp [heatKernel]; ring

lemma contDiff_heatKernel (t : ℝ) : ContDiff ℝ ∞ (heatKernel (E := E) t) := by
  unfold heatKernel
  have := contDiff_norm_sq ℝ (E := E) (n := ∞)
  fun_prop

/-- The time derivative of the heat kernel: `∂ₜ G = (-d/2t + |z|²/4t²) G`. -/
lemma hasDerivAt_heatKernel {t : ℝ} (ht : 0 < t) (z : E) :
    HasDerivAt (fun s => heatKernel s z)
      ((-(finrank ℝ E : ℝ) / (2 * t) + ‖z‖ ^ 2 / (4 * t ^ 2)) * heatKernel t z) t := by
  have h1 : 0 < 4 * Real.pi * t := by positivity
  have h2 : HasDerivAt (fun s : ℝ => 4 * Real.pi * s) (4 * Real.pi) t := by
    simpa using (hasDerivAt_id t).const_mul (4 * Real.pi)
  have h3 : HasDerivAt (fun s : ℝ => -(4 * s)⁻¹ * ‖z‖ ^ 2) (‖z‖ ^ 2 / (4 * t ^ 2)) t := by
    have h4 : HasDerivAt (fun s : ℝ => 4 * s) 4 t := by
      simpa using (hasDerivAt_id t).const_mul 4
    refine ((h4.inv (by positivity)).neg.mul_const (‖z‖ ^ 2)).congr_deriv ?_
    field_simp
  have h := (h2.rpow_const (p := -(finrank ℝ E : ℝ) / 2) (Or.inl h1.ne')).mul h3.exp
  refine h.congr_deriv ?_
  rw [Real.rpow_sub_one h1.ne', heatKernel]
  field_simp

/-- Second derivatives of the heat kernel. -/
lemma hasFDerivAt_partial (t : ℝ) (v z : E) :
    HasFDerivAt (fun z => fderiv ℝ (heatKernel t) z v)
      ((-(2 * t)⁻¹ * heatKernel t z) • innerSL ℝ v +
        (inner ℝ z v * (-(2 * t)⁻¹) * (-(2 * t)⁻¹ * heatKernel t z)) • innerSL ℝ z) z := by
  have e : (fun z => fderiv ℝ (heatKernel t) z v) =
      fun z => (-(2 * t)⁻¹ * heatKernel t z) * inner ℝ v z := by
    ext z; rw [(hasFDerivAt_heatKernel t z).fderiv]; simp [real_inner_comm]
  rw [e]
  have h := ((hasFDerivAt_heatKernel t z).const_mul (-(2 * t)⁻¹)).mul
    (innerSL ℝ v).hasFDerivAt
  refine h.congr_fderiv ?_
  ext w
  simp [real_inner_comm]; ring

/-- Entry 132: **the heat kernel satisfies the heat equation** `∂ₜ G = Δ G` for `t > 0`. -/
theorem heatKernel_solves {t : ℝ} (ht : 0 < t) (z : E) :
    HasDerivAt (fun s => heatKernel s z) ((Δ (heatKernel (E := E) t)) z) t := by
  convert hasDerivAt_heatKernel ht z using 1
  rw [Laplace.laplacian_eq_sum ((contDiff_heatKernel t).of_le (by simp))]
  set b := stdOrthonormalBasis ℝ E
  have hp : ∑ i, inner ℝ z (b i) * inner ℝ z (b i) = ‖z‖ ^ 2 := by
    rw [← b.sum_sq_norm_inner_left z]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Real.norm_eq_abs, sq_abs, sq]
  calc _ = ∑ i, (-(2 * t)⁻¹ * heatKernel t z + ((2 * t)⁻¹ ^ 2 * heatKernel t z) *
        (inner ℝ z (b i) * inner ℝ z (b i))) := by
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [(hasFDerivAt_partial t (b i) z).fderiv]
        simp
        ring
    _ = _ := by
        rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
          nsmul_eq_mul, ← Finset.mul_sum, hp]
        field_simp
        ring

/-! ### Gaussian bounds -/

lemma poly_gauss {a : ℝ} (ha : 0 < a) (r : ℝ) :
    (1 + r ^ 2) * Real.exp (-a * r ^ 2) ≤ (1 + 2 / a) * Real.exp (-(a / 2) * r ^ 2) := by
  have h1 : Real.exp (-a * r ^ 2) = Real.exp (-(a / 2) * r ^ 2) * Real.exp (-(a / 2 * r ^ 2)) := by
    rw [← Real.exp_add]; congr 1; ring
  have h2 : (1 + r ^ 2) * Real.exp (-(a / 2 * r ^ 2)) ≤ 1 + 2 / a := by
    rw [Real.exp_neg, ← div_eq_mul_inv, div_le_iff₀ (Real.exp_pos _)]
    have h3 := Real.add_one_le_exp (a / 2 * r ^ 2)
    have h4 : 0 ≤ a / 2 * r ^ 2 := by positivity
    have h5 : (1 + 2 / a) * (a / 2 * r ^ 2 + 1) = 1 + r ^ 2 + (a / 2 * r ^ 2 + 2 / a) := by
      field_simp; ring
    have h6 : 0 < 2 / a := by positivity
    have := mul_le_mul_of_nonneg_left h3 (show 0 ≤ 1 + 2 / a by positivity)
    linarith
  rw [h1]
  calc _ = (1 + r ^ 2) * Real.exp (-(a / 2 * r ^ 2)) * Real.exp (-(a / 2) * r ^ 2) := by ring
    _ ≤ _ := by gcongr

/-- A function bounded by `D (1 + |z|²) G_t(z)` is bounded by a Gaussian. -/
lemma gauss_of_poly {t : ℝ} (ht : 0 < t) {D : ℝ} (hD : 0 ≤ D) :
    ∃ C b : ℝ, 0 < b ∧ ∀ z : E, D * ((1 + ‖z‖ ^ 2) * heatKernel t z) ≤
      C * Real.exp (-b * ‖z‖ ^ 2) := by
  have ha : 0 < (4 * t)⁻¹ := by positivity
  refine ⟨D * ((4 * Real.pi * t) ^ (-(finrank ℝ E : ℝ) / 2) * (1 + 2 / (4 * t)⁻¹)), (4 * t)⁻¹ / 2,
    by positivity, fun z => ?_⟩
  have h := poly_gauss ha ‖z‖
  rw [heatKernel]
  calc _ = D * ((4 * Real.pi * t) ^ (-(finrank ℝ E : ℝ) / 2) *
        ((1 + ‖z‖ ^ 2) * Real.exp (-(4 * t)⁻¹ * ‖z‖ ^ 2))) := by ring
    _ ≤ D * ((4 * Real.pi * t) ^ (-(finrank ℝ E : ℝ) / 2) *
        ((1 + 2 / (4 * t)⁻¹) * Real.exp (-((4 * t)⁻¹ / 2) * ‖z‖ ^ 2))) := by gcongr
    _ = _ := by ring

lemma bound_heatKernel {t : ℝ} (ht : 0 < t) (v : E) : ∃ C b : ℝ, 0 < b ∧ ∀ z : E,
    |heatKernel t z| ≤ C * Real.exp (-b * ‖z‖ ^ 2) ∧
    ‖fderiv ℝ (heatKernel t) z‖ ≤ C * Real.exp (-b * ‖z‖ ^ 2) ∧
    |fderiv ℝ (heatKernel t) z v| ≤ C * Real.exp (-b * ‖z‖ ^ 2) ∧
    ‖fderiv ℝ (fun z => fderiv ℝ (heatKernel t) z v) z‖ ≤ C * Real.exp (-b * ‖z‖ ^ 2) := by
  set q := (2 * t)⁻¹ with hq
  have hq0 : 0 < q := by positivity
  obtain ⟨C, b, hb, h⟩ := gauss_of_poly (E := E) ht
    (D := 1 + q + q * ‖v‖ + (q + q ^ 2) * ‖v‖) (by positivity)
  refine ⟨C, b, hb, fun z => ?_⟩
  have hG := heatKernel_pos ht z
  have hr := norm_nonneg z
  have hv := norm_nonneg v
  have hr2 : ‖z‖ ≤ 1 + ‖z‖ ^ 2 := by nlinarith [sq_nonneg (‖z‖ - 1)]
  have h1 : 1 ≤ 1 + ‖z‖ ^ 2 := by nlinarith
  have hD1 : ‖fderiv ℝ (heatKernel t) z‖ ≤ q * ((1 + ‖z‖ ^ 2) * heatKernel t z) := by
    rw [(hasFDerivAt_heatKernel t z).fderiv, norm_smul, innerSL_apply_norm, norm_mul, norm_neg,
      Real.norm_of_nonneg hq0.le, Real.norm_of_nonneg hG.le]
    calc q * heatKernel t z * ‖z‖ ≤ q * heatKernel t z * (1 + ‖z‖ ^ 2) := by gcongr
      _ = _ := by ring
  have hP : 0 ≤ (1 + ‖z‖ ^ 2) * heatKernel t z := by positivity
  refine ⟨le_trans ?_ (h z), hD1.trans (le_trans ?_ (h z)), le_trans ?_ (h z), le_trans ?_ (h z)⟩
  · rw [abs_of_pos hG]
    calc heatKernel t z ≤ 1 * ((1 + ‖z‖ ^ 2) * heatKernel t z) := by nlinarith
      _ ≤ _ := by gcongr; nlinarith [mul_nonneg hq0.le hv, mul_nonneg (sq_nonneg q) hv]
  · gcongr; nlinarith [mul_nonneg hq0.le hv, mul_nonneg (sq_nonneg q) hv]
  · calc |fderiv ℝ (heatKernel t) z v| ≤ ‖fderiv ℝ (heatKernel t) z‖ * ‖v‖ :=
          ContinuousLinearMap.le_opNorm _ v
      _ ≤ q * ((1 + ‖z‖ ^ 2) * heatKernel t z) * ‖v‖ := by gcongr
      _ = (q * ‖v‖) * ((1 + ‖z‖ ^ 2) * heatKernel t z) := by ring
      _ ≤ _ := by gcongr; nlinarith [mul_nonneg hq0.le hv, mul_nonneg (sq_nonneg q) hv]
  · rw [(hasFDerivAt_partial t v z).fderiv]
    refine (norm_add_le _ _).trans ?_
    rw [norm_smul, norm_smul, innerSL_apply_norm, innerSL_apply_norm, norm_mul, norm_mul, norm_mul,
      norm_mul, norm_neg, Real.norm_of_nonneg hq0.le, Real.norm_of_nonneg hG.le]
    have hi : ‖(inner ℝ z v : ℝ)‖ ≤ ‖z‖ * ‖v‖ := norm_inner_le_norm z v
    calc q * heatKernel t z * ‖v‖ + ‖(inner ℝ z v : ℝ)‖ * q * (q * heatKernel t z) * ‖z‖
        ≤ q * heatKernel t z * ‖v‖ + (‖z‖ * ‖v‖) * q * (q * heatKernel t z) * ‖z‖ := by gcongr
      _ = (q + q ^ 2 * ‖z‖ ^ 2) * ‖v‖ * heatKernel t z := by ring
      _ ≤ ((q + q ^ 2) * (1 + ‖z‖ ^ 2)) * ‖v‖ * heatKernel t z := by
          gcongr; nlinarith [mul_nonneg hq0.le (sq_nonneg ‖z‖), sq_nonneg q]
      _ = ((q + q ^ 2) * ‖v‖) * ((1 + ‖z‖ ^ 2) * heatKernel t z) := by ring
      _ ≤ _ := by gcongr; nlinarith [mul_nonneg hq0.le hv]

/-- Entry 132: the solution `u(x, t) = ∫ G_t(x - y) f(y) dy` of the heat equation with initial
value `f`. -/
noncomputable def heatSolution (f : E → ℝ) (x : E) (t : ℝ) : ℝ := conv (heatKernel t) f x

/-- The solution is `C²` in space and its Laplacian falls on the kernel. -/
lemma contDiff_heatSolution (hf : Continuous f) (hM : ∀ x, |f x| ≤ M) {t : ℝ} (ht : 0 < t) :
    ContDiff ℝ 2 (fun x => heatSolution f x t) ∧
      ∀ x, (Δ (fun x => heatSolution f x t)) x = conv (Δ (heatKernel (E := E) t)) f x := by
  have hG : ∀ n : ℕ, ContDiff ℝ n (heatKernel (E := E) t) := fun n =>
    (contDiff_heatKernel t).of_le (by exact_mod_cast le_top)
  have hG2 : ContDiff ℝ 2 (heatKernel (E := E) t) := hG 2
  have hG1 : ContDiff ℝ 1 (heatKernel (E := E) t) := hG 1
  have hP : ∀ v : E, ContDiff ℝ 1 fun z => fderiv ℝ (heatKernel t) z v := fun v =>
    Laplace.contDiff_partial hG2 v
  have hPP : ∀ v w : E, Continuous fun z => fderiv ℝ (fun z => fderiv ℝ (heatKernel t) z v) z w :=
    fun v w => ((hP v).continuous_fderiv (by simp)).clm_apply continuous_const
  have step1 : Differentiable ℝ (conv (heatKernel t) f) ∧ ∀ x v,
      fderiv ℝ (conv (heatKernel t) f) x v =
        conv (fun z => fderiv ℝ (heatKernel t) z v) f x := by
    obtain ⟨C, b, hb, h⟩ := bound_heatKernel (E := E) ht 0
    exact hasFDerivAt_conv hf hM hG1 hb (fun z => (h z).1) (fun z => (h z).2.1)
  have step2 : ∀ v : E, Differentiable ℝ (conv (fun z => fderiv ℝ (heatKernel t) z v) f) ∧ ∀ x w,
      fderiv ℝ (conv (fun z => fderiv ℝ (heatKernel t) z v) f) x w =
        conv (fun z => fderiv ℝ (fun z => fderiv ℝ (heatKernel t) z v) z w) f x := fun v => by
    obtain ⟨C, b, hb, h⟩ := bound_heatKernel (E := E) ht v
    exact hasFDerivAt_conv hf hM (hP v) hb (fun z => (h z).2.2.1) (fun z => (h z).2.2.2)
  have hbd : ∀ v w : E, ∃ C b : ℝ, 0 < b ∧ ∀ z,
      |fderiv ℝ (fun z => fderiv ℝ (heatKernel t) z v) z w| ≤ C * Real.exp (-b * ‖z‖ ^ 2) :=
    fun v w => by
    obtain ⟨C, b, hb, h⟩ := bound_heatKernel (E := E) ht v
    refine ⟨C * ‖w‖, b, hb, fun z => ?_⟩
    rw [← Real.norm_eq_abs]
    refine (ContinuousLinearMap.le_opNorm _ w).trans ?_
    have := mul_le_mul_of_nonneg_right (h z).2.2.2 (norm_nonneg w)
    linarith
  have hC2 : ContDiff ℝ 2 (fun x => heatSolution f x t) := by
    refine (contDiff_succ_iff_fderiv_apply (n := 1)).2 ⟨step1.1, by simp, fun v => ?_⟩
    rw [show (fun x => fderiv ℝ (fun x => heatSolution f x t) x v) =
      conv (fun z => fderiv ℝ (heatKernel t) z v) f from funext fun x => step1.2 x v]
    refine (contDiff_succ_iff_fderiv_apply (n := 0)).2 ⟨(step2 v).1, by simp, fun w => ?_⟩
    rw [show (fun x => fderiv ℝ (conv (fun z => fderiv ℝ (heatKernel t) z v) f) x w) = _ from
      funext fun x => (step2 v).2 x w]
    obtain ⟨C, b, hb, h⟩ := hbd v w
    exact contDiff_zero.2 (continuous_conv hf hM (hPP v w) hb h)
  refine ⟨hC2, fun x => ?_⟩
  rw [Laplace.laplacian_eq_sum hC2]
  have e : ∀ v : E, fderiv ℝ (fun y => fderiv ℝ (fun x => heatSolution f x t) y v) x v =
      conv (fun z => fderiv ℝ (fun z => fderiv ℝ (heatKernel t) z v) z v) f x := fun v => by
    rw [show (fun x => fderiv ℝ (fun x => heatSolution f x t) x v) =
      conv (fun z => fderiv ℝ (heatKernel t) z v) f from funext fun x => step1.2 x v]
    exact (step2 v).2 x v
  simp only [e, conv]
  rw [← integral_finsetSum]
  · refine integral_congr_ae (ae_of_all _ fun y => ?_)
    simp only
    rw [Laplace.laplacian_eq_sum hG2, Finset.sum_mul]
  · intro i _
    obtain ⟨C, b, hb, h⟩ := hbd (stdOrthonormalBasis ℝ E i) (stdOrthonormalBasis ℝ E i)
    exact integrable_conv hf hM (hPP _ _) hb h x

/-- Entry 132: for `f` continuous and bounded, `u(x, t) = ∫ G_t(x - y) f(y) dy` satisfies the heat
equation `∂u/∂t = Δu` at every `t > 0` and `x`. -/
theorem hasDerivAt_heatSolution (hf : Continuous f) (hM : ∀ x, |f x| ≤ M) {t : ℝ} (ht : 0 < t)
    (x : E) : HasDerivAt (fun s => heatSolution f x s)
      ((Δ (fun y => heatSolution f y t)) x) t := by
  have hM0 : 0 ≤ M := (abs_nonneg _).trans (hM 0)
  rw [(contDiff_heatSolution hf hM ht).2 x]
  set d := finrank ℝ E with hd
  set A := (4 * Real.pi * (t / 2)) ^ (-(d : ℝ) / 2) with hA
  have hA0 : 0 < A := by positivity
  set F' : ℝ → E → ℝ := fun s y => ((-(d : ℝ) / (2 * s) + ‖x - y‖ ^ 2 / (4 * s ^ 2)) *
    heatKernel s (x - y)) * f y with hF'
  have hker : ∀ s : ℝ, Continuous (heatKernel (E := E) s) := fun s =>
    (contDiff_heatKernel s).continuous
  have hint : Integrable fun y => heatKernel t (x - y) * f y := by
    obtain ⟨C, b, hb, h⟩ := bound_heatKernel (E := E) ht 0
    exact integrable_conv hf hM (hker t) hb (fun z => (h z).1) x
  have ha : 0 < (8 * t)⁻¹ := by positivity
  have main := hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := (volume : Measure E))
    (F := fun s y => heatKernel s (x - y) * f y) (F' := F') (x₀ := t) (s := Ioo (t / 2) (2 * t))
    (bound := fun y => (d / t + 1 / t ^ 2) * A * M * ((1 + 2 / (8 * t)⁻¹) *
      Real.exp (-((8 * t)⁻¹ / 2) * ‖x - y‖ ^ 2)))
    (Ioo_mem_nhds (by linarith) (by linarith))
    (Eventually.of_forall fun s => (by have := hker s; fun_prop : Continuous fun y =>
        heatKernel s (x - y) * f y).aestronglyMeasurable) hint
    ((by have := hker t; fun_prop : Continuous (F' t)).aestronglyMeasurable)
    (ae_of_all _ fun y s hs => ?_)
    ((((integrable_gauss (E := E) (half_pos ha)).comp_sub_left x).const_mul _).const_mul _)
    (ae_of_all _ fun y s hs => ?_)
  · refine main.2.congr_deriv ?_
    refine integral_congr_ae (ae_of_all _ fun y => ?_)
    simp only [hF']
    rw [(heatKernel_solves ht (x - y)).unique (hasDerivAt_heatKernel ht (x - y))]
  · have hs0 : 0 < s := (half_pos ht).trans hs.1
    have hs1 : t / 2 ≤ s := hs.1.le
    have hs2 : s ≤ 2 * t := hs.2.le
    have hG : heatKernel s (x - y) ≤ A * Real.exp (-(8 * t)⁻¹ * ‖x - y‖ ^ 2) := by
      rw [heatKernel]
      refine mul_le_mul ?_ ?_ (Real.exp_pos _).le hA0.le
      · refine Real.rpow_le_rpow_of_nonpos (by positivity) (by gcongr) ?_
        have : (0 : ℝ) ≤ finrank ℝ E := by positivity
        linarith
      · rw [Real.exp_le_exp, neg_mul, neg_mul, neg_le_neg_iff]
        exact mul_le_mul_of_nonneg_right (inv_anti₀ (by positivity) (by linarith)) (by positivity)
    have hP : |-(d : ℝ) / (2 * s) + ‖x - y‖ ^ 2 / (4 * s ^ 2)| ≤
        (d / t + 1 / t ^ 2) * (1 + ‖x - y‖ ^ 2) := by
      have a1 : (d : ℝ) / (2 * s) ≤ d / t := by gcongr; linarith
      have a2 : ‖x - y‖ ^ 2 / (4 * s ^ 2) ≤ ‖x - y‖ ^ 2 / t ^ 2 := by
        gcongr; nlinarith
      have a3 : 0 ≤ (d : ℝ) / (2 * s) := by positivity
      have a4 : 0 ≤ ‖x - y‖ ^ 2 / (4 * s ^ 2) := by positivity
      have a5 : (d / t + 1 / t ^ 2) * (1 + ‖x - y‖ ^ 2) =
          (d : ℝ) / t + ‖x - y‖ ^ 2 / t ^ 2 + (1 / t ^ 2 + d / t * ‖x - y‖ ^ 2) := by ring
      have a6 : 0 ≤ 1 / t ^ 2 + d / t * ‖x - y‖ ^ 2 := by positivity
      rw [a5, neg_div, abs_le]
      constructor <;> linarith
    have hGp := heatKernel_pos hs0 (x - y)
    simp only [hF']
    rw [norm_mul, norm_mul, Real.norm_eq_abs, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos hGp]
    calc _ ≤ (d / t + 1 / t ^ 2) * (1 + ‖x - y‖ ^ 2) *
          (A * Real.exp (-(8 * t)⁻¹ * ‖x - y‖ ^ 2)) * M := by
          gcongr
          exact hM y
      _ = (d / t + 1 / t ^ 2) * A * M *
          ((1 + ‖x - y‖ ^ 2) * Real.exp (-(8 * t)⁻¹ * ‖x - y‖ ^ 2)) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left (poly_gauss ha _) (by positivity)
  · exact (hasDerivAt_heatKernel ((half_pos ht).trans hs.1) (x - y)).mul_const (f y)

/-- The heat kernel has total mass `1`. -/
lemma integral_heatKernel {t : ℝ} (ht : 0 < t) : ∫ z : E, heatKernel t z = 1 := by
  simp only [heatKernel]
  rw [integral_const_mul, GaussianFourier.integral_rexp_neg_mul_sq_norm (by positivity),
    show Real.pi / (4 * t)⁻¹ = 4 * Real.pi * t by field_simp,
    ← Real.rpow_add (by positivity)]
  rw [show -(finrank ℝ E : ℝ) / 2 + finrank ℝ E / 2 = 0 by ring, Real.rpow_zero]

lemma heatSolution_eq (f : E → ℝ) (x : E) {t : ℝ} (ht : 0 < t) :
    heatSolution f x t = ∫ w, heatKernel 1 w * f (x - √t • w) := by
  have hs : 0 < √t := Real.sqrt_pos.2 ht
  have h1 : heatSolution f x t = ∫ z, heatKernel t z * f (x - z) := by
    rw [heatSolution, conv, ← integral_sub_left_eq_self _ volume x]
    simp
  have h2 := Measure.integral_comp_smul_of_nonneg (volume : Measure E)
    (fun z => heatKernel t z * f (x - z)) (√t) (hR := hs.le)
  have h3 : √t ^ finrank ℝ E ≠ 0 := by positivity
  rw [smul_eq_mul, eq_inv_mul_iff_mul_eq₀ h3, ← integral_const_mul] at h2
  rw [h1, ← h2]
  refine integral_congr_ae (ae_of_all _ fun w => ?_)
  have h4 : (4 * Real.pi * t) ^ (-(finrank ℝ E : ℝ) / 2) =
      (√t ^ finrank ℝ E)⁻¹ * (4 * Real.pi * 1) ^ (-(finrank ℝ E : ℝ) / 2) := by
    rw [Real.mul_rpow (by positivity) ht.le, mul_one, mul_comm, Real.sqrt_eq_rpow,
      ← Real.rpow_natCast, ← Real.rpow_mul ht.le, ← Real.rpow_neg ht.le]
    congr 2; ring
  have h5 : -(4 * t)⁻¹ * ‖√t • w‖ ^ 2 = -(4 * 1)⁻¹ * ‖w‖ ^ 2 := by
    rw [norm_smul, mul_pow, Real.norm_of_nonneg hs.le, Real.sq_sqrt ht.le]
    field_simp
  simp only [heatKernel]
  rw [h4, h5]
  field_simp

/-- Entry 132: the solution takes the **initial value** `f`: `u(x, t) → f(x₀)` as `x → x₀` and
`t → 0⁺`. -/
theorem tendsto_heatSolution (hf : Continuous f) (hM : ∀ x, |f x| ≤ M) (x₀ : E) :
    Tendsto (fun p : E × ℝ => heatSolution f p.1 p.2) (𝓝 x₀ ×ˢ 𝓝[>] 0) (𝓝 (f x₀)) := by
  have hi : Integrable (heatKernel (E := E) 1) :=
    (integrable_gauss (E := E) (b := (4 * 1)⁻¹) (by norm_num)).const_mul _
  have h1 : Tendsto (fun p : E × ℝ => ∫ w : E, heatKernel 1 w * f (p.1 - √p.2 • w))
      (𝓝 x₀ ×ˢ 𝓝[>] 0) (𝓝 (∫ w : E, heatKernel 1 w * f x₀)) := by
    refine tendsto_integral_filter_of_dominated_convergence (fun w => heatKernel 1 w * M) ?_ ?_
      (hi.mul_const M) ?_
    · exact Eventually.of_forall fun p => hi.1.mul (by fun_prop)
    · refine Eventually.of_forall fun p => ae_of_all _ fun w => ?_
      rw [norm_mul, Real.norm_of_nonneg (heatKernel_pos one_pos w).le]
      exact mul_le_mul_of_nonneg_left (hM _) (heatKernel_pos one_pos w).le
    · refine ae_of_all _ fun w => Tendsto.const_mul _ ?_
      have h2 : Tendsto (fun p : E × ℝ => f (p.1 - √p.2 • w)) (𝓝 (x₀, 0))
          (𝓝 (f (x₀ - √0 • w))) :=
        (by fun_prop : Continuous fun p : E × ℝ => f (p.1 - √p.2 • w)).tendsto (x₀, 0)
      rw [Real.sqrt_zero, zero_smul, sub_zero, nhds_prod_eq] at h2
      exact h2.mono_left (Filter.prod_mono le_rfl nhdsWithin_le_nhds)
  rw [integral_mul_const, integral_heatKernel one_pos, one_mul] at h1
  refine h1.congr' ?_
  filter_upwards [prod_mem_prod univ_mem self_mem_nhdsWithin] with p hp
  exact (heatSolution_eq f p.1 hp.2).symm

/-- Entry 132, **the Cauchy problem for the heat equation** on a Euclidean space: for `f`
continuous and bounded, `u(x, t) = ∫ G_t(x - y) f(y) dy` is `C²` in `x`, satisfies
`∂u/∂t = Δu` for `t > 0`, and tends to `f(x₀)` as `(x, t) → (x₀, 0⁺)`. -/
theorem heat_cauchy (hf : Continuous f) (hM : ∀ x, |f x| ≤ M) :
    (∀ t > 0, ContDiff ℝ 2 fun x => heatSolution f x t) ∧
    (∀ t > 0, ∀ x, HasDerivAt (fun s => heatSolution f x s)
      ((Δ (fun y => heatSolution f y t)) x) t) ∧
    ∀ x₀, Tendsto (fun p : E × ℝ => heatSolution f p.1 p.2) (𝓝 x₀ ×ˢ 𝓝[>] 0) (𝓝 (f x₀)) :=
  ⟨fun _ ht => (contDiff_heatSolution hf hM ht).1,
    fun _ ht x => hasDerivAt_heatSolution hf hM ht x, tendsto_heatSolution hf hM⟩

end Undergrad.Heat
