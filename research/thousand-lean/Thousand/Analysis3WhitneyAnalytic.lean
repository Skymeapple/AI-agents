import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Calculus.SmoothSeries
import Mathlib.Analysis.Complex.TaylorSeries
import Mathlib.Analysis.SpecialFunctions.Gaussian.FourierTransform
import Mathlib.Geometry.Manifold.PartitionOfUnity
import Thousand.Analysis3Whitney
import Thousand.Complex2Hartogs

/-! # The Whitney extension theorem: analyticity off the closed set -/

open Set Filter Topology Metric MeasureTheory
open scoped ContDiff NNReal

namespace Thousand.Whitney

/-! ## Holomorphic functions of several variables are analytic -/

section Osgood

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E] [FiniteDimensional ℂ E] {f : E → ℂ} {W : Set E}

lemma differentiableAt_iter (hW : IsOpen W) (hf : DifferentiableOn ℂ f W) {z : E} (hz : z ∈ W) (k : ℕ) :
    DifferentiableAt ℂ (iteratedFDeriv ℂ k f) z :=
  (((SeveralVariables.contDiffOn hW hf (k + 1)).contDiffAt (hW.mem_nhds hz)).of_le (by exact_mod_cast le_rfl)).differentiableAt_iteratedFDeriv
    (m := k) (by exact_mod_cast Nat.lt_succ_self k)

/-- Cauchy's estimates. -/
lemma cauchy_bound (hW : IsOpen W) (hf : DifferentiableOn ℂ f W) {M σ : ℝ} (hσ : 0 < σ) (k : ℕ) : ∀ (v : Fin k → E) (z : E),
    closedBall z (k * σ) ⊆ W → (∀ w ∈ closedBall z (k * σ), ‖f w‖ ≤ M) → ‖iteratedFDeriv ℂ k f z v‖ ≤ M / σ ^ k * ∏ i, ‖v i‖ := by
  induction k with
  | zero =>
    intro v z _ hM
    have := hM z (mem_closedBall_self (by simp))
    simpa using this
  | succ k ih =>
    intro v z hz hM
    have hzW : z ∈ W := hz (mem_closedBall_self (by positivity))
    have hsub : ∀ y ∈ closedBall z σ, closedBall y (k * σ) ⊆ closedBall z ((k + 1 : ℕ) * σ) := fun y hy =>
      closedBall_subset_closedBall' (by rw [mem_closedBall] at hy; push_cast; linarith)
    have hsz : closedBall z σ ⊆ W := fun y hy => hz (hsub y hy (mem_closedBall_self (by positivity)))
    rw [DifferentiableAt.iteratedFDeriv_succ_apply_left' (differentiableAt_iter hW hf hzW k)]
    have hd : DifferentiableOn ℂ (fun y => iteratedFDeriv ℂ k f y (Fin.tail v)) W := fun y hy =>
      ((differentiableAt_iter hW hf hy k).continuousMultilinear_apply_const (Fin.tail v)).differentiableWithinAt
    have h1 := SeveralVariables.norm_fderiv_le hW hd hσ hsz fun y hy =>
      ih (Fin.tail v) y ((hsub y hy).trans hz) fun w hw => hM w (hsub y hy hw)
    refine (ContinuousLinearMap.le_of_opNorm_le _ h1 (v 0)).trans (le_of_eq ?_)
    rw [Fin.prod_univ_succ, pow_succ]
    simp only [Fin.tail]
    field_simp

/-- Derivatives along a line. -/
lemma iteratedDeriv_line (hW : IsOpen W) (hf : DifferentiableOn ℂ f W) (z y : E) (k : ℕ) : ∀ t : ℂ, z + t • y ∈ W →
    iteratedDeriv k (fun t : ℂ => f (z + t • y)) t = iteratedFDeriv ℂ k f (z + t • y) fun _ => y := by
  induction k with
  | zero => intro t _; simp
  | succ k ih =>
    intro t ht
    have hline : Continuous fun t : ℂ => z + t • y := by fun_prop
    have h1 : iteratedDeriv k (fun t : ℂ => f (z + t • y)) =ᶠ[𝓝 t] fun t => iteratedFDeriv ℂ k f (z + t • y) fun _ => y := by
      filter_upwards [hline.continuousAt.preimage_mem_nhds (hW.mem_nhds ht)] with s hs using ih s hs
    rw [iteratedDeriv_succ, h1.deriv_eq]
    have h2 := ((differentiableAt_iter hW hf ht k).continuousMultilinear_apply_const fun _ => y).hasFDerivAt
    have h3 := h2.comp_hasDerivAt t (SeveralVariables.hasDerivAt_line z y t)
    refine h3.deriv.trans ?_
    rw [DifferentiableAt.iteratedFDeriv_succ_apply_left' (differentiableAt_iter hW hf ht k)]
    rfl

/-- Complex differentiable functions on an open set of a finite-dimensional space are analytic. -/
theorem analyticOnNhd_of_differentiableOn (hW : IsOpen W) (hf : DifferentiableOn ℂ f W) : AnalyticOnNhd ℂ f W := by
  intro z hz
  have : ProperSpace E := FiniteDimensional.proper ℂ E
  obtain ⟨ρ, hρ, hρW⟩ := nhds_basis_closedBall.mem_iff.1 (hW.mem_nhds hz)
  obtain ⟨M, hM⟩ := (isCompact_closedBall z ρ).exists_bound_of_continuousOn (hf.continuousOn.mono hρW)
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM z (mem_closedBall_self hρ.le))
  let p : FormalMultilinearSeries ℂ E ℂ := fun k => ((k.factorial : ℂ)⁻¹) • iteratedFDeriv ℂ k f z
  let r : ℝ≥0 := ⟨ρ / Real.exp 1, by positivity⟩
  have hr : 0 < r := by change 0 < ρ / Real.exp 1; positivity
  have hrρ : (r : ℝ) * Real.exp 1 = ρ := div_mul_cancel₀ _ (Real.exp_pos 1).ne'
  have hp : ∀ k, ‖p k‖ * (r : ℝ) ^ k ≤ M * Real.exp 1 := fun k => by
    have hk : (0 : ℝ) < (k : ℝ) + 1 := by positivity
    have h1 : ‖iteratedFDeriv ℂ k f z‖ ≤ M / (ρ / (k + 1)) ^ k := by
      refine ContinuousMultilinearMap.opNorm_le_bound (by positivity) fun v => ?_
      have h2 : (k : ℝ) * (ρ / (k + 1)) ≤ ρ := by
        rw [mul_div_assoc', div_le_iff₀ hk]; nlinarith
      exact cauchy_bound hW hf (by positivity) k v z ((closedBall_subset_closedBall h2).trans hρW) fun w hw =>
        hM w (closedBall_subset_closedBall h2 hw)
    have h3 : ((k : ℝ) + 1) ^ k ≤ k.factorial * Real.exp 1 ^ (k + 1) := by
      have h4 := Real.pow_div_factorial_le_exp (x := (k : ℝ) + 1) hk.le k
      rw [div_le_iff₀ (by positivity)] at h4
      rw [← Real.exp_nat_mul, mul_one, mul_comm]; push_cast; exact h4
    have hfac : (0 : ℝ) < k.factorial := by positivity
    simp only [p]
    rw [norm_smul, norm_inv, Complex.norm_natCast]
    calc (k.factorial : ℝ)⁻¹ * ‖iteratedFDeriv ℂ k f z‖ * (r : ℝ) ^ k ≤ (k.factorial : ℝ)⁻¹ * (M / (ρ / (k + 1)) ^ k) * (r : ℝ) ^ k := by gcongr
      _ = (k.factorial : ℝ)⁻¹ * M * (((k : ℝ) + 1) ^ k / Real.exp 1 ^ k) := by
          rw [← hrρ, div_pow, mul_pow]
          have : (r : ℝ) ^ k ≠ 0 := by positivity
          field_simp
      _ ≤ (k.factorial : ℝ)⁻¹ * M * ((k.factorial * Real.exp 1 ^ (k + 1)) / Real.exp 1 ^ k) := by gcongr
      _ = M * Real.exp 1 := by rw [pow_succ]; field_simp
  refine ⟨p, r, p.le_radius_of_bound _ hp, by exact_mod_cast hr, fun {y} hy => ?_⟩
  rw [Metric.eball_coe, mem_ball_zero_iff] at hy
  have h2e : (2 : ℝ) < Real.exp 1 := by linarith [Real.add_one_lt_exp one_ne_zero]
  have hline : ∀ t ∈ ball (0 : ℂ) 2, z + t • y ∈ W := fun t ht => hρW (by
    rw [mem_closedBall, dist_eq_norm, add_sub_cancel_left, norm_smul]
    rw [mem_ball_zero_iff] at ht
    calc ‖t‖ * ‖y‖ ≤ 2 * r := by gcongr
      _ ≤ Real.exp 1 * r := by gcongr
      _ = ρ := by rw [mul_comm]; exact hrρ)
  have hd : DifferentiableOn ℂ (fun t : ℂ => f (z + t • y)) (ball 0 2) :=
    (SeveralVariables.differentiableOn_line hW hf z y).mono hline
  have h3 := Complex.hasSum_taylorSeries_on_ball hd (z := 1) (by simp)
  rw [one_smul] at h3
  refine h3.congr_fun fun k => ?_
  rw [iteratedDeriv_line hW hf z y k 0 (by simpa using hz)]
  simp [p]

end Osgood

/-! ## Smoothing by Gaussian averages -/

section Smoothing

variable {n : ℕ}

local notation "E" => EuclideanSpace ℝ (Fin n)
local notation "Eℂ" => EuclideanSpace ℂ (Fin n)

/-- The Gaussian weight `exp (-|w|²)`. -/
noncomputable def gau (w : E) : ℝ := Real.exp (-‖w‖ ^ 2)

lemma gau_pos (w : E) : 0 < gau w := Real.exp_pos _

lemma gau_continuous : Continuous (gau (n := n)) := by unfold gau; fun_prop

lemma integrable_exp {b : ℝ} (hb : 0 < b) : Integrable fun w : E => Real.exp (-b * ‖w‖ ^ 2) := by
  have h1 := (GaussianFourier.integrable_cexp_neg_mul_sq_norm_add (V := E) (b := b) (by simpa using hb) 0 0).re
  refine h1.congr (Eventually.of_forall fun w => ?_)
  simp only [zero_mul, add_zero]
  rw [show (-(b : ℂ) * (‖w‖ : ℂ) ^ 2) = ((-b * ‖w‖ ^ 2 : ℝ) : ℂ) by push_cast; ring, ← Complex.ofReal_exp]
  exact Complex.ofReal_re _

lemma gau_integrable : Integrable (gau (n := n)) := by
  refine (integrable_exp (n := n) one_pos).congr (Eventually.of_forall fun w => ?_)
  simp [gau]

lemma gau_moment : Integrable fun w : E => gau w * ‖w‖ := by
  refine (integrable_exp (n := n) (show (0 : ℝ) < 1 / 2 by norm_num)).mono' (gau_continuous.mul continuous_norm).aestronglyMeasurable
    (Eventually.of_forall fun w => ?_)
  rw [Real.norm_eq_abs, abs_of_nonneg (mul_nonneg (gau_pos w).le (norm_nonneg w))]
  have h1 : ‖w‖ ≤ Real.exp (1 / 2 * ‖w‖ ^ 2) := by
    have := Real.add_one_le_exp (1 / 2 * ‖w‖ ^ 2)
    nlinarith [sq_nonneg (‖w‖ - 1)]
  calc gau w * ‖w‖ ≤ gau w * Real.exp (1 / 2 * ‖w‖ ^ 2) := mul_le_mul_of_nonneg_left h1 (gau_pos w).le
    _ = _ := by rw [gau, ← Real.exp_add]; congr 1; ring

/-- The normalising constant. -/
noncomputable def gc (N : ℕ) : ℝ := (∫ w : EuclideanSpace ℝ (Fin N), gau w)⁻¹

lemma gau_integral_pos : 0 < ∫ w : E, gau w := by
  have h := GaussianFourier.integral_rexp_neg_mul_sq_norm (V := E) one_pos
  have h2 : ∫ w : E, gau w = ∫ v : E, Real.exp (-1 * ‖v‖ ^ 2) := by simp [gau]
  rw [h2, h]; positivity

lemma gc_pos : 0 < gc n := inv_pos.2 gau_integral_pos

variable {G : Type*} [NormedAddCommGroup G] [NormedSpace ℝ G]

/-- The Gaussian average of `v` at scale `t`. -/
noncomputable def sm (t : ℝ) (v : E → G) (x : E) : G := ∫ w, (gc n * gau w) • v (x - t • w)

lemma sm_integrable {v : E → G} (hv : Continuous v) {B : ℝ} (hB : ∀ x, ‖v x‖ ≤ B) (t : ℝ) (x : E) :
    Integrable fun w => (gc n * gau w) • v (x - t • w) := by
  refine ((gau_integrable.const_mul (gc n)).mul_const B).mono' (by
    refine Continuous.aestronglyMeasurable ?_
    have := gau_continuous (n := n)
    fun_prop) (Eventually.of_forall fun w => ?_)
  rw [norm_smul, Real.norm_eq_abs, abs_of_pos (mul_pos gc_pos (gau_pos w))]
  exact mul_le_mul_of_nonneg_left (hB _) (mul_pos gc_pos (gau_pos w)).le

lemma sm_hasFDerivAt [CompleteSpace G] {v : E → G} (hv : ContDiff ℝ 1 v) {B B' : ℝ} (hB : ∀ x, ‖v x‖ ≤ B) (hB' : ∀ x, ‖fderiv ℝ v x‖ ≤ B')
    (t : ℝ) (x : E) : HasFDerivAt (sm t v) (sm t (fderiv ℝ v) x) x := by
  have hc : Continuous (fderiv ℝ v) := hv.continuous_fderiv one_ne_zero
  refine hasFDerivAt_integral_of_dominated_of_fderiv_le (𝕜 := ℝ) (F := fun x w => (gc n * gau w) • v (x - t • w))
    (F' := fun x w => (gc n * gau w) • fderiv ℝ v (x - t • w)) (s := univ) (bound := fun w => gc n * gau w * B') univ_mem
    (Eventually.of_forall fun y => (sm_integrable hv.continuous hB t y).aestronglyMeasurable) (sm_integrable hv.continuous hB t x)
    (sm_integrable hc hB' t x).aestronglyMeasurable (Eventually.of_forall fun w y _ => ?_) ((gau_integrable.const_mul _).mul_const _)
    (Eventually.of_forall fun w y _ => ?_)
  · rw [norm_smul, Real.norm_eq_abs, abs_of_pos (mul_pos gc_pos (gau_pos w))]
    exact mul_le_mul_of_nonneg_left (hB' _) (mul_pos gc_pos (gau_pos w)).le
  · have h1 := ((hv.differentiable one_ne_zero) (y - t • w)).hasFDerivAt.comp y ((hasFDerivAt_id y).sub_const (t • w))
    exact h1.const_smul _

lemma sm_close {v : E → G} (hv : ContDiff ℝ 1 v) {B B' : ℝ} (hB : ∀ x, ‖v x‖ ≤ B) (hB' : ∀ x, ‖fderiv ℝ v x‖ ≤ B')
    {t : ℝ} (ht : 0 ≤ t) (x : E) [CompleteSpace G] : ‖sm t v x - v x‖ ≤ t * (B' * (gc n * ∫ w : E, gau w * ‖w‖)) := by
  have h1 : v x = ∫ w : E, (gc n * gau w) • v x := by
    rw [integral_smul_const, integral_const_mul, gc, inv_mul_cancel₀ gau_integral_pos.ne', one_smul]
  have h2 : sm t v x - v x = ∫ w : E, (gc n * gau w) • (v (x - t • w) - v x) := by
    conv_lhs => rw [h1]
    rw [sm, ← integral_sub (sm_integrable hv.continuous hB t x) ((gau_integrable.const_mul _).smul_const _)]
    simp only [smul_sub]
  rw [h2]
  have h3 : Integrable fun w : E => t * (B' * (gc n * (gau w * ‖w‖))) := ((gau_moment.const_mul _).const_mul _).const_mul _
  refine (norm_integral_le_of_norm_le h3 (Eventually.of_forall fun w => ?_)).trans (le_of_eq ?_)
  · have h4 : ‖v (x - t • w) - v x‖ ≤ B' * ‖x - t • w - x‖ :=
      convex_univ.norm_image_sub_le_of_norm_fderiv_le (fun z _ => hv.differentiable one_ne_zero z) (fun z _ => hB' z) (mem_univ _) (mem_univ _)
    rw [sub_sub_cancel_left, norm_neg, norm_smul, Real.norm_eq_abs, abs_of_nonneg ht] at h4
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos (mul_pos gc_pos (gau_pos w))]
    calc gc n * gau w * ‖v (x - t • w) - v x‖ ≤ gc n * gau w * (B' * (t * ‖w‖)) := mul_le_mul_of_nonneg_left h4 (mul_pos gc_pos (gau_pos w)).le
      _ = _ := by ring
  · rw [integral_const_mul, integral_const_mul, integral_const_mul]

/-- The averages commute with derivatives. -/
lemma sm_iteratedFDeriv {u : E → ℝ} (hu : ContDiff ℝ ∞ u) (hB : ∀ k : ℕ, ∃ B, ∀ x, ‖iteratedFDeriv ℝ k u x‖ ≤ B) (t : ℝ) (k : ℕ) :
    iteratedFDeriv ℝ k (sm t u) = sm t (iteratedFDeriv ℝ k u) := by
  induction k with
  | zero =>
    ext x v
    rw [iteratedFDeriv_zero_apply]
    obtain ⟨B, hB⟩ := hB 0
    have h1 := sm_integrable (hu.continuous_iteratedFDeriv (m := 0) (by simp)) hB t x
    have h2 := (ContinuousMultilinearMap.apply ℝ (fun _ : Fin 0 => E) ℝ v).integral_comp_comm h1
    refine Eq.trans ?_ h2
    simp [sm]
  | succ k ih =>
    obtain ⟨B, hB0⟩ := hB k
    obtain ⟨B', hB1⟩ := hB (k + 1)
    have hc : ContDiff ℝ 1 (iteratedFDeriv ℝ k u) := hu.iteratedFDeriv_right (by exact_mod_cast le_top)
    have hB2 : ∀ x, ‖fderiv ℝ (iteratedFDeriv ℝ k u) x‖ ≤ B' := fun x => by rw [norm_fderiv_iteratedFDeriv]; exact hB1 x
    ext1 x
    rw [iteratedFDeriv_succ_eq_comp_left, iteratedFDeriv_succ_eq_comp_left, ih, Function.comp_apply, (sm_hasFDerivAt hc hB0 hB2 t x).fderiv]
    have h1 := sm_integrable (hc.continuous_fderiv one_ne_zero) hB2 t x
    have h2 := ((continuousMultilinearCurryLeftEquiv ℝ (fun _ : Fin (k + 1) => E) ℝ).symm.toContinuousLinearEquiv.toContinuousLinearMap).integral_comp_comm h1
    refine Eq.trans h2.symm ?_
    simp only [sm, map_smul]
    rfl

lemma sm_contDiff {u : E → ℝ} (hu : ContDiff ℝ ∞ u) (hB : ∀ k : ℕ, ∃ B, ∀ x, ‖iteratedFDeriv ℝ k u x‖ ≤ B) (t : ℝ) :
    ContDiff ℝ ∞ (sm t u) := by
  refine contDiff_of_differentiable_iteratedFDeriv fun k _ => ?_
  obtain ⟨B, hB0⟩ := hB k
  obtain ⟨B', hB1⟩ := hB (k + 1)
  rw [sm_iteratedFDeriv hu hB]
  exact fun x => (sm_hasFDerivAt (hu.iteratedFDeriv_right (by exact_mod_cast le_top)) hB0
    (fun x => by rw [norm_fderiv_iteratedFDeriv]; exact hB1 x) t x).differentiableAt

/-- The embedding of the real space into the complex space. -/
noncomputable def emb : E →L[ℝ] Eℂ :=
  LinearMap.toContinuousLinearMap
    { toFun := fun x => WithLp.toLp 2 fun i => (x i : ℂ)
      map_add' := fun x y => by ext i; simp
      map_smul' := fun c x => by ext i; simp }

@[simp] lemma emb_apply (x : E) (i : Fin n) : emb x i = (x i : ℂ) := rfl

lemma norm_emb (x : E) : ‖emb x‖ = ‖x‖ := by
  rw [EuclideanSpace.norm_eq, EuclideanSpace.norm_eq]; simp

/-- The complex quadratic form. -/
noncomputable def quad (z : Eℂ) : ℂ := ∑ i, z i ^ 2

lemma quad_contDiff : ContDiff ℂ ∞ (quad (n := n)) := by unfold quad; fun_prop

lemma quad_emb (x : E) : quad (emb x) = ((‖x‖ ^ 2 : ℝ) : ℂ) := by
  rw [EuclideanSpace.norm_sq_eq]; simp [quad]

lemma quad_re (v : E) (s : Eℂ) (h : ‖s‖ ≤ ‖v‖ / 4) : ‖v‖ ^ 2 / 4 ≤ (quad (emb v + s)).re := by
  have h1 : quad (emb v + s) = ((‖v‖ ^ 2 : ℝ) : ℂ) + (2 * ∑ i, (v i : ℂ) * s i + quad s) := by
    rw [← quad_emb]
    simp only [quad, Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    simp only [PiLp.add_apply, emb_apply]; ring
  have h2 : ‖∑ i, (v i : ℂ) * s i‖ ≤ ‖v‖ * ‖s‖ := by
    refine (norm_sum_le _ _).trans ?_
    simp only [norm_mul, Complex.norm_real]
    rw [EuclideanSpace.norm_eq, EuclideanSpace.norm_eq]
    exact Real.sum_mul_le_sqrt_mul_sqrt _ _ _
  have h3 : ‖quad s‖ ≤ ‖s‖ ^ 2 := by
    refine (norm_sum_le _ _).trans (le_of_eq ?_)
    rw [EuclideanSpace.norm_sq_eq]; simp
  have h4 : ‖2 * ∑ i, (v i : ℂ) * s i + quad s‖ ≤ 2 * (‖v‖ * ‖s‖) + ‖s‖ ^ 2 := by
    refine (norm_add_le _ _).trans (add_le_add ?_ h3)
    rw [norm_mul, Complex.norm_two]; gcongr
  rw [h1, Complex.add_re, Complex.ofReal_re]
  have h5 := (abs_le.1 ((Complex.abs_re_le_norm _).trans h4)).1
  have h6 := norm_nonneg v
  have h7 := norm_nonneg s
  nlinarith [mul_le_mul_of_nonneg_left h h6, mul_le_mul h h h7 (by positivity)]

/-- The complex extension of the Gaussian average. -/
noncomputable def smc (t : ℝ) (u : E → ℝ) (z : Eℂ) : ℂ :=
  ∫ y, (gc n * (t ^ n)⁻¹ * u y) • Complex.exp (-quad (z - emb y) / t ^ 2)

lemma smc_emb {t : ℝ} (ht : 0 < t) (u : E → ℝ) (x : E) : smc t u (emb x) = ((sm t u x : ℝ) : ℂ) := by
  let g : E → ℝ := fun y => gc n * u y * Real.exp (-‖x - y‖ ^ 2 / t ^ 2)
  have h1 : sm t u x = ∫ w, g (x - t • w) := by
    refine integral_congr_ae (Eventually.of_forall fun w => ?_)
    simp only [g, gau, smul_eq_mul, sub_sub_cancel, norm_smul, Real.norm_eq_abs, abs_of_pos ht]
    rw [show -(t * ‖w‖) ^ 2 / t ^ 2 = -‖w‖ ^ 2 by field_simp]; ring
  have h2 := Measure.integral_comp_smul (volume : Measure E) (fun w => g (x - w)) t
  rw [finrank_euclideanSpace_fin, integral_sub_left_eq_self g volume x, abs_of_pos (by positivity)] at h2
  rw [h1, h2, smul_eq_mul, ← integral_const_mul]
  refine Eq.trans ?_ integral_complex_ofReal
  refine integral_congr_ae (Eventually.of_forall fun y => ?_)
  change _ = ((_ : ℝ) : ℂ)
  simp only [g]
  rw [← map_sub, quad_emb, Complex.real_smul]
  push_cast
  ring_nf

lemma smc_differentiable {t : ℝ} {u : E → ℝ} (hu : Continuous u) (hs : HasCompactSupport u) : Differentiable ℂ (smc t u) := by
  intro z
  let K : Eℂ → ℂ := fun z => Complex.exp (-quad z / t ^ 2)
  have hK : ContDiff ℂ 1 K := by
    have := (quad_contDiff (n := n)).of_le (show (1 : ℕ∞ω) ≤ ∞ by exact_mod_cast le_top)
    exact Complex.contDiff_exp.comp (this.neg.div_const _)
  have hK' : Continuous (fderiv ℂ K) := hK.continuous_fderiv one_ne_zero
  have : ProperSpace Eℂ := FiniteDimensional.proper ℂ _
  let a : E → ℝ := fun y => gc n * (t ^ n)⁻¹ * u y
  have ha : Continuous a := continuous_const.mul hu
  have has : HasCompactSupport a := hs.mul_left
  obtain ⟨B, hB⟩ := ((isCompact_closedBall z 1).prod hs).exists_bound_of_continuousOn
    (f := fun q : Eℂ × E => fderiv ℂ K (q.1 - emb q.2)) (by fun_prop)
  refine (hasFDerivAt_integral_of_dominated_of_fderiv_le (𝕜 := ℂ) (F := fun z y => a y • K (z - emb y))
    (F' := fun z y => a y • fderiv ℂ K (z - emb y)) (bound := fun y => ‖a y‖ * B) (closedBall_mem_nhds z one_pos)
    (Eventually.of_forall fun y => ?_) ?_ ?_ (Eventually.of_forall fun y w hw => ?_) ?_ (Eventually.of_forall fun y w _ => ?_)).differentiableAt
  · have := hK.continuous
    exact Continuous.aestronglyMeasurable (by fun_prop)
  · have := hK.continuous
    exact (Continuous.integrable_of_hasCompactSupport (by fun_prop) (has.smul_right (f' := fun y => K (z - emb y))))
  · exact Continuous.aestronglyMeasurable (by fun_prop)
  · rw [norm_smul]
    by_cases hy : y ∈ tsupport u
    · exact mul_le_mul_of_nonneg_left (hB (w, y) ⟨hw, hy⟩) (norm_nonneg _)
    · have : a y = 0 := by simp only [a, image_eq_zero_of_notMem_tsupport hy, mul_zero]
      rw [this]; simp
  · exact (ha.norm.integrable_of_hasCompactSupport has.norm).mul_const B
  · have h1 := ((hK.differentiable one_ne_zero) (w - emb y)).hasFDerivAt.comp w ((hasFDerivAt_id w).sub_const (emb y))
    exact h1.const_smul (a y)

/-- The size of the complex extension away from the support. -/
lemma smc_bound {t : ℝ} (ht : 0 < t) {u : E → ℝ} (hu : Continuous u) (hs : HasCompactSupport u) {x : E} {ρ : ℝ} (hρ : 0 ≤ ρ)
    (hx : ∀ y ∈ tsupport u, ρ ≤ dist x y) {z : Eℂ} (hz : ‖z - emb x‖ ≤ ρ / 4) :
    ‖smc t u z‖ ≤ gc n * (t ^ n)⁻¹ * Real.exp (-(ρ ^ 2 / 4) / t ^ 2) * ∫ y, |u y| := by
  rw [← integral_const_mul]
  refine norm_integral_le_of_norm_le ((hu.abs.integrable_of_hasCompactSupport hs.abs).const_mul _) (Eventually.of_forall fun y => ?_)
  rw [norm_smul, Real.norm_eq_abs, abs_mul, abs_of_pos (mul_pos gc_pos (by positivity : 0 < (t ^ n)⁻¹))]
  by_cases hy : y ∈ tsupport u
  · have h1 := hx y hy
    rw [dist_eq_norm] at h1
    have h2 := quad_re (x - y) (z - emb x) (hz.trans (by linarith))
    rw [map_sub, show emb x - emb y + (z - emb x) = z - emb y by abel] at h2
    have h3 : ‖Complex.exp (-quad (z - emb y) / t ^ 2)‖ ≤ Real.exp (-(ρ ^ 2 / 4) / t ^ 2) := by
      rw [Complex.norm_exp, ← Complex.ofReal_pow, Complex.div_ofReal_re, Complex.neg_re]
      have h4 : ρ ^ 2 ≤ ‖x - y‖ ^ 2 := by gcongr
      gcongr
      linarith
    calc gc n * (t ^ n)⁻¹ * |u y| * ‖Complex.exp (-quad (z - emb y) / t ^ 2)‖ ≤ gc n * (t ^ n)⁻¹ * |u y| * Real.exp (-(ρ ^ 2 / 4) / t ^ 2) := by
          have := gc_pos (n := n); gcongr
      _ = _ := by ring
  · rw [image_eq_zero_of_notMem_tsupport hy]; simp

/-- A Gaussian at small scale beats every power of the scale. -/
lemma gaussian_small (n : ℕ) {a : ℝ} (ha : 0 < a) : ∃ C : ℝ, 0 ≤ C ∧ ∀ t, 0 < t → t ≤ 1 → (t ^ n)⁻¹ * Real.exp (-a / t ^ 2) ≤ C * t := by
  refine ⟨(n + 1).factorial / a ^ (n + 1), by positivity, fun t ht ht1 => ?_⟩
  have h1 := Real.pow_div_factorial_le_exp (x := a / t ^ 2) (by positivity) (n + 1)
  rw [neg_div, Real.exp_neg]
  have h2 : (Real.exp (a / t ^ 2))⁻¹ ≤ (n + 1).factorial / a ^ (n + 1) * (t ^ 2) ^ (n + 1) := by
    rw [inv_le_comm₀ (Real.exp_pos _) (by positivity)]
    refine le_trans (le_of_eq ?_) h1
    rw [div_pow]; field_simp
  calc (t ^ n)⁻¹ * (Real.exp (a / t ^ 2))⁻¹ ≤ (t ^ n)⁻¹ * ((n + 1).factorial / a ^ (n + 1) * (t ^ 2) ^ (n + 1)) := by gcongr
    _ = (n + 1).factorial / a ^ (n + 1) * t ^ (n + 2) := by
        rw [← pow_mul, show 2 * (n + 1) = n + (n + 2) by ring, pow_add t n (n + 2)]; field_simp
    _ ≤ (n + 1).factorial / a ^ (n + 1) * t := by
        gcongr
        exact pow_le_of_le_one ht.le ht1 (by omega)

/-- Approximation of a smooth function of compact support by the restriction of an entire function that is small away from the support. -/
lemma exists_smoothing {u : E → ℝ} (hu : ContDiff ℝ ∞ u) (hs : HasCompactSupport u) (m : ℕ) {ε σ : ℝ} (hε : 0 < ε) (hσ : 0 < σ) :
    ∃ (h : E → ℝ) (hc : Eℂ → ℂ), ContDiff ℝ ∞ h ∧ Differentiable ℂ hc ∧ (∀ x, hc (emb x) = h x) ∧
      (∀ k ≤ m, ∀ x, ‖iteratedFDeriv ℝ k h x - iteratedFDeriv ℝ k u x‖ ≤ ε) ∧
      ∀ (x : E) (ρ : ℝ), σ ≤ ρ → (∀ y ∈ tsupport u, ρ ≤ dist x y) → ∀ z, ‖z - emb x‖ ≤ ρ / 4 → ‖hc z‖ ≤ ε := by
  have hB : ∀ k : ℕ, ∃ B, ∀ x, ‖iteratedFDeriv ℝ k u x‖ ≤ B := fun k =>
    (hu.continuous_iteratedFDeriv (by exact_mod_cast le_top)).bounded_above_of_compact_support (hs.iteratedFDeriv k)
  choose B hBk using hB
  have hB0 : ∀ k, 0 ≤ B k := fun k => (norm_nonneg _).trans (hBk k 0)
  obtain ⟨C, hC, hCt⟩ := gaussian_small n (show 0 < σ ^ 2 / 4 by positivity)
  set I : ℝ := ∫ y, |u y| with hI
  have hI0 : 0 ≤ I := integral_nonneg fun _ => abs_nonneg _
  set A : ℝ := gc n * ∫ w : E, gau w * ‖w‖ with hA
  have hA0 : 0 ≤ A := mul_nonneg gc_pos.le (integral_nonneg fun w => mul_nonneg (gau_pos w).le (norm_nonneg _))
  set S : ℝ := ∑ k ∈ Finset.range (m + 1), B (k + 1) with hS
  have hS0 : 0 ≤ S := Finset.sum_nonneg fun _ _ => hB0 _
  have hg := gc_pos (n := n)
  set D : ℝ := 1 + S * A + gc n * C * I with hD
  have hD0 : 0 < D := by positivity
  let t : ℝ := min 1 (ε / D)
  have ht : 0 < t := lt_min one_pos (div_pos hε hD0)
  have htD : t * D ≤ ε := by
    calc t * D ≤ ε / D * D := by gcongr; exact min_le_right _ _
      _ = ε := div_mul_cancel₀ _ hD0.ne'
  have hp1 : 0 ≤ S * A := by positivity
  have hp2 : 0 ≤ gc n * C * I := by positivity
  refine ⟨sm t u, smc t u, sm_contDiff hu (fun k => ⟨B k, hBk k⟩) t, smc_differentiable hu.continuous hs, smc_emb ht u, fun k hk x => ?_,
    fun x ρ hσρ hx z hz => ?_⟩
  · rw [sm_iteratedFDeriv hu (fun k => ⟨B k, hBk k⟩)]
    refine (sm_close (hu.iteratedFDeriv_right (by exact_mod_cast le_top)) (hBk k)
      (fun x => by rw [norm_fderiv_iteratedFDeriv]; exact hBk (k + 1) x) ht.le x).trans (le_trans ?_ htD)
    refine mul_le_mul_of_nonneg_left ?_ ht.le
    have h1 : B (k + 1) ≤ S := Finset.single_le_sum (f := fun k => B (k + 1)) (fun _ _ => hB0 _) (Finset.mem_range.2 (Nat.lt_succ_of_le hk))
    have h2 : B (k + 1) * A ≤ S * A := by gcongr
    linarith
  · refine (smc_bound ht hu.continuous hs (hσ.le.trans hσρ) hx hz).trans (le_trans ?_ htD)
    have h1 : (t ^ n)⁻¹ * Real.exp (-(ρ ^ 2 / 4) / t ^ 2) ≤ C * t := by
      refine le_trans ?_ (hCt t ht (min_le_left _ _))
      gcongr
    calc gc n * (t ^ n)⁻¹ * Real.exp (-(ρ ^ 2 / 4) / t ^ 2) * I = gc n * ((t ^ n)⁻¹ * Real.exp (-(ρ ^ 2 / 4) / t ^ 2)) * I := by ring
      _ ≤ gc n * (C * t) * I := by gcongr
      _ = t * (gc n * C * I) := by ring
      _ ≤ t * D := by gcongr; linarith

end Smoothing

/-! ## Approximation of a smooth function on an open set by an analytic one -/

section Approximation

variable {n : ℕ}

local notation "E" => EuclideanSpace ℝ (Fin n)
local notation "Eℂ" => EuclideanSpace ℂ (Fin n)

/-- Smooth cut-off functions. -/
lemma exists_cutoff {C V : Set E} (hC : IsCompact C) (hV : IsOpen V) (hCV : C ⊆ V) :
    ∃ χ : E → ℝ, ContDiff ℝ ∞ χ ∧ HasCompactSupport χ ∧ tsupport χ ⊆ V ∧ ∀ x ∈ C, ∀ᶠ y in 𝓝 x, χ y = 1 := by
  obtain ⟨C', hC', h1, h2⟩ := exists_compact_between hC hV hCV
  obtain ⟨f, hf1, hf0, -⟩ := exists_contMDiffMap_one_nhds_of_subset_interior (modelWithCornersSelf ℝ E) (n := (⊤ : ℕ∞)) hC.isClosed h1
  have hsupp : tsupport f ⊆ C' := closure_minimal (fun x hx => by_contra fun h => hx (hf0 x h)) hC'.isClosed
  exact ⟨f, f.contMDiff.contDiff, hC'.of_isClosed_subset (isClosed_tsupport _) hsupp, hsupp.trans h2, fun x hx =>
    hf1.filter_mono (nhds_le_nhdsSet hx)⟩

/-- Derivatives of a product with a fixed smooth function of compact support. -/
lemma exists_mul_bound {χ : E → ℝ} (hχ : ContDiff ℝ ∞ χ) (hs : HasCompactSupport χ) (m : ℕ) : ∃ L : ℝ, 1 ≤ L ∧ ∀ (v : E → ℝ) (x : E) (η : ℝ),
    ContDiffAt ℝ m v x → (∀ k ≤ m, ‖iteratedFDeriv ℝ k v x‖ ≤ η) → ∀ k ≤ m, ‖iteratedFDeriv ℝ k (fun y => χ y * v y) x‖ ≤ L * η := by
  have hB : ∀ k : ℕ, ∃ B, ∀ x, ‖iteratedFDeriv ℝ k χ x‖ ≤ B := fun k =>
    (hχ.continuous_iteratedFDeriv (by exact_mod_cast le_top)).bounded_above_of_compact_support (hs.iteratedFDeriv k)
  choose B hB using hB
  have hB0 : ∀ k, 0 ≤ B k := fun k => (norm_nonneg _).trans (hB k 0)
  set S := ∑ k ∈ Finset.range (m + 1), B k with hS
  have hS0 : 0 ≤ S := Finset.sum_nonneg fun _ _ => hB0 _
  refine ⟨1 + 2 ^ m * S, by linarith [show 0 ≤ 2 ^ m * S by positivity], fun v x η hv hη k hk => ?_⟩
  have hη0 : 0 ≤ η := (norm_nonneg _).trans (hη 0 (Nat.zero_le _))
  obtain ⟨O, hO, hxO, hvO⟩ : ∃ O, IsOpen O ∧ x ∈ O ∧ ContDiffOn ℝ m v O := by
    obtain ⟨u, hu, hvu⟩ := hv.contDiffOn le_rfl (by simp)
    obtain ⟨O, h1, h2, h3⟩ := _root_.mem_nhds_iff.1 (by simpa using hu)
    exact ⟨O, h2, h3, (by simpa using hvu : ContDiffOn ℝ m v u).mono h1⟩
  have h1 := norm_iteratedFDerivWithin_mul_le (𝕜 := ℝ) (N := m) (hχ.of_le (by exact_mod_cast le_top)).contDiffOn hvO hO.uniqueDiffOn hxO
    (n := k) (by exact_mod_cast hk)
  simp only [iteratedFDerivWithin_of_isOpen _ hO hxO] at h1
  refine h1.trans ?_
  have h2 : ∀ i ∈ Finset.range (k + 1), (k.choose i : ℝ) * ‖iteratedFDeriv ℝ i χ x‖ * ‖iteratedFDeriv ℝ (k - i) v x‖ ≤ k.choose i * (S * η) :=
    fun i hi => by
    have hi : i ≤ k := Nat.lt_succ_iff.1 (Finset.mem_range.1 hi)
    rw [mul_assoc]
    have h3 : B i ≤ S := Finset.single_le_sum (fun _ _ => hB0 _) (Finset.mem_range.2 (Nat.lt_succ_of_le (hi.trans hk)))
    exact mul_le_mul_of_nonneg_left (mul_le_mul ((hB i x).trans h3) (hη _ ((Nat.sub_le _ _).trans hk)) (norm_nonneg _) hS0) (Nat.cast_nonneg _)
  refine (Finset.sum_le_sum h2).trans ?_
  rw [← Finset.sum_mul, show ∑ i ∈ Finset.range (k + 1), (k.choose i : ℝ) = 2 ^ k by exact_mod_cast Nat.sum_range_choose k]
  have h4 : (2 : ℝ) ^ k ≤ 2 ^ m := pow_le_pow_right₀ (by norm_num) hk
  calc (2 : ℝ) ^ k * (S * η) ≤ 2 ^ m * (S * η) := by gcongr
    _ ≤ (1 + 2 ^ m * S) * η := by nlinarith

/-- Termwise differentiation of a series with locally summable derivatives. -/
lemma iteratedFDeriv_tsum_local {h : ℕ → E → ℝ} (hh : ∀ i, ContDiff ℝ ∞ (h i)) {m : ℕ} {b : ℕ → ℝ} (hb : Summable b) {O : Set E} (hO : IsOpen O)
    (hbd : ∀ i, ∀ y ∈ O, ∀ k ≤ m, ‖iteratedFDeriv ℝ k (h i) y‖ ≤ b i) {x : E} (hx : x ∈ O) :
    ContDiffAt ℝ m (fun y => ∑' i, h i y) x ∧
      ∀ k ≤ m, iteratedFDeriv ℝ k (fun y => ∑' i, h i y) x = ∑' i, iteratedFDeriv ℝ k (h i) x := by
  obtain ⟨β, hβ, hβs, hβO, hβ1⟩ := exists_cutoff (isCompact_singleton (x := x)) hO (singleton_subset_iff.2 hx)
  have hβ1 := hβ1 x rfl
  obtain ⟨L, hL, hLb⟩ := exists_mul_bound hβ hβs m
  have hb0 : ∀ i, 0 ≤ b i := fun i => (norm_nonneg _).trans (hbd i x hx 0 (Nat.zero_le _))
  have h1 : ∀ i, ContDiff ℝ m fun y => β y * h i y := fun i => (hβ.mul (hh i)).of_le (by exact_mod_cast le_top)
  have h2 : ∀ (k : ℕ) (i : ℕ) (y : E), (k : ℕ∞) ≤ m → ‖iteratedFDeriv ℝ k (fun y => β y * h i y) y‖ ≤ L * b i := fun k i y hk => by
    by_cases hy : y ∈ tsupport β
    · exact hLb (h i) y (b i) ((hh i).of_le (by exact_mod_cast le_top)).contDiffAt (hbd i y (hβO hy)) k (by exact_mod_cast hk)
    · have h3 : (fun y => β y * h i y) =ᶠ[𝓝 y] fun _ => 0 := by
        filter_upwards [(isClosed_tsupport β).isOpen_compl.mem_nhds hy] with w hw
        rw [image_eq_zero_of_notMem_tsupport hw, zero_mul]
      rw [(h3.iteratedFDeriv ℝ k).eq_of_nhds, show iteratedFDeriv ℝ k (fun _ : E => (0 : ℝ)) _ = 0 from congrFun iteratedFDeriv_fun_zero _]
      simpa using mul_nonneg (by linarith) (hb0 i)
  have hev : ∀ i, (fun y => β y * h i y) =ᶠ[𝓝 x] h i := fun i => by
    filter_upwards [hβ1] with y hy; rw [hy, one_mul]
  have hevs : (fun y => ∑' i, β y * h i y) =ᶠ[𝓝 x] fun y => ∑' i, h i y := by
    filter_upwards [hβ1] with y hy; simp only [hy, one_mul]
  constructor
  · exact (contDiff_tsum (N := (m : ℕ∞)) (fun i => h1 i) (fun _ _ => hb.mul_left L) h2).contDiffAt.congr_of_eventuallyEq hevs.symm
  · intro k hk
    have h3 := iteratedFDeriv_tsum_apply (N := (m : ℕ∞)) (fun i => h1 i) (fun _ _ => hb.mul_left L) h2 (k := k) (by exact_mod_cast hk) x
    rw [← (hevs.iteratedFDeriv ℝ k).eq_of_nhds, h3]
    exact tsum_congr fun i => ((hev i).iteratedFDeriv ℝ k).eq_of_nhds

/-- The compact sets that exhaust the complement of `A`. -/
def shellK (A : Set E) (j : ℕ) : Set E := {x | 1 ≤ j * infDist x A ∧ ‖x‖ ≤ j}

/-- The open versions of the sets `shellK A j`. -/
def shellO (A : Set E) (j : ℕ) : Set E := {x | 1 < j * infDist x A ∧ ‖x‖ < j}

lemma shellO_open (A : Set E) (j : ℕ) : IsOpen (shellO A j) := by
  have h1 : IsOpen {x : E | 1 < (j : ℝ) * infDist x A} := isOpen_lt continuous_const (continuous_const.mul (continuous_infDist_pt A))
  have h2 : IsOpen {x : E | ‖x‖ < (j : ℝ)} := isOpen_lt continuous_norm continuous_const
  exact h1.inter h2

lemma shellK_compact (A : Set E) (j : ℕ) : IsCompact (shellK A j) := by
  refine (isCompact_closedBall (0 : E) j).of_isClosed_subset ?_ fun x hx => mem_closedBall_zero_iff.2 hx.2
  exact (isClosed_le continuous_const (continuous_const.mul (continuous_infDist_pt A))).inter (isClosed_le continuous_norm continuous_const)

lemma shellO_subset (A : Set E) (j : ℕ) : shellO A j ⊆ shellK A j := fun _ hx => ⟨hx.1.le, hx.2.le⟩

lemma shellK_subset (A : Set E) {i j : ℕ} (hij : i < j) : shellK A i ⊆ shellO A j := fun x hx => by
  have h1 : (i : ℝ) < j := by exact_mod_cast hij
  have h2 : 0 < infDist x A := by
    refine lt_of_le_of_ne infDist_nonneg fun h => ?_
    have := hx.1; rw [← h, mul_zero] at this; linarith
  exact ⟨hx.1.trans_lt (by gcongr), hx.2.trans_lt h1⟩

lemma shellK_zero (A : Set E) : shellK A 0 = ∅ := eq_empty_of_forall_notMem fun x hx => by
  have := hx.1; simp at this; linarith

lemma shellK_mono (A : Set E) {i j : ℕ} (hij : i ≤ j) : shellK A i ⊆ shellK A j := by
  rcases hij.eq_or_lt with rfl | h
  exacts [Subset.rfl, (shellK_subset A h).trans (shellO_subset A j)]

lemma shellK_notMem {A : Set E} {j : ℕ} {x : E} (hx : x ∈ shellK A j) : x ∉ A := fun h => by
  have := hx.1; rw [infDist_zero_of_mem h, mul_zero] at this; linarith

lemma exists_shellK {A : Set E} (hA : IsClosed A) (hne : A.Nonempty) {x : E} (hx : x ∉ A) : ∃ j, x ∈ shellK A j := by
  have hd := (hA.notMem_iff_infDist_pos hne).1 hx
  obtain ⟨j, hj⟩ := exists_nat_ge (max (1 / infDist x A) ‖x‖)
  exact ⟨j, (div_le_iff₀ hd).1 ((le_max_left _ _).trans hj), (le_max_right _ _).trans hj⟩

set_option maxHeartbeats 2000000 in
/-- Whitney's approximation theorem: a smooth function off `A` is approximated, with its derivatives up to order `m`, by a
function that is analytic off `A`, with an error that is at most `d ^ (m + 1)` at distance `d` from `A`. -/
lemma exists_analytic {A : Set E} (hA : IsClosed A) (hne : A.Nonempty) (m : ℕ) {g : E → ℝ} (hg : ∀ x ∉ A, ContDiffAt ℝ ∞ g x) :
    ∃ H : E → ℝ, AnalyticOnNhd ℝ H Aᶜ ∧ ∀ x ∉ A, ∀ k ≤ m, ‖iteratedFDeriv ℝ k (fun y => H y - g y) x‖ ≤ infDist x A ^ (m + 1) := by
  -- the cut-off functions
  have hcut : ∀ j, ∃ χ : E → ℝ, ContDiff ℝ ∞ χ ∧ HasCompactSupport χ ∧ tsupport χ ⊆ shellO A (j + 2) \ shellK A (j - 1) ∧
      ∀ x ∈ shellK A (j + 1) \ shellO A j, ∀ᶠ y in 𝓝 x, χ y = 1 := fun j =>
    exists_cutoff ((shellK_compact A _).diff (shellO_open A j)) ((shellO_open A _).sdiff (shellK_compact A _).isClosed) fun x hx =>
      ⟨shellK_subset A (by omega) hx.1, fun h => by
        cases j with
        | zero => rw [shellK_zero] at h; exact h
        | succ j => exact hx.2 (shellK_subset A (by omega) h)⟩
  choose χ hχ hχs hχt hχ1 using hcut
  choose L hL1 hL using fun j => exists_mul_bound (hχ j) (hχs j) m
  let ε : ℕ → ℝ := fun j => 1 / ((j : ℝ) + 1) ^ (m + 1) / 2 ^ (j + 3) / L (j + 1)
  have hL0 : ∀ j, 0 < L j := fun j => by linarith [hL1 j]
  have hε : ∀ j, 0 < ε j := fun j => by have := hL0 (j + 1); positivity
  -- the recursion
  let S := {g : E → ℝ // ∀ x ∉ A, ContDiffAt ℝ ∞ g x}
  have hu : ∀ (j : ℕ) (g : S), ContDiff ℝ ∞ fun y => χ j y * g.1 y := fun j g => contDiff_iff_contDiffAt.2 fun x => by
    by_cases hx : x ∈ tsupport (χ j)
    · exact (hχ j).contDiffAt.mul (g.2 x (shellK_notMem (shellO_subset A _ (hχt j hx).1)))
    · refine contDiffAt_const (c := (0 : ℝ)) |>.congr_of_eventuallyEq ?_
      filter_upwards [(isClosed_tsupport (χ j)).isOpen_compl.mem_nhds hx] with w hw
      rw [image_eq_zero_of_notMem_tsupport hw, zero_mul]
  have hstep := fun (j : ℕ) (g : S) => exists_smoothing (hu j g) (hχs j).mul_right m (hε j) (show (0 : ℝ) < 1 / ((j : ℝ) + 1) by positivity)
  choose h hc h1 h2 h3 h4 h5 using hstep
  let G : ℕ → S := fun j => Nat.rec ⟨g, hg⟩ (fun j g => ⟨fun y => g.1 y - h j g y, fun x hx => (g.2 x hx).sub (h1 j g).contDiffAt⟩) j
  have hGs : ∀ j y, (G (j + 1)).1 y = (G j).1 y - h j (G j) y := fun j y => rfl
  let f : ℕ → E → ℝ := fun j => h j (G j)
  let fc : ℕ → Eℂ → ℂ := fun j => hc j (G j)
  have hf : ∀ j, ContDiff ℝ ∞ (f j) := fun j => h1 j (G j)
  have hle : ∀ {φ : E → ℝ} {x : E} (k : ℕ), ContDiffAt ℝ ∞ φ x → ContDiffAt ℝ k φ x := fun k h => h.of_le (by exact_mod_cast le_top)
  -- the error on the new shell
  have hE1 : ∀ j, ∀ x ∈ shellK A (j + 1) \ shellO A j, ∀ k ≤ m, ‖iteratedFDeriv ℝ k (G (j + 1)).1 x‖ ≤ ε j := fun j x hx k hk => by
    have e1 : (G (j + 1)).1 =ᶠ[𝓝 x] fun y => χ j y * (G j).1 y - f j y := by
      filter_upwards [hχ1 j x hx] with y hy
      rw [hGs, hy, one_mul]
    rw [(e1.iteratedFDeriv ℝ k).eq_of_nhds, fun_iteratedFDeriv_sub_apply (hle k (hu j (G j)).contDiffAt) (hle k (hf j).contDiffAt),
      ← norm_neg, neg_sub]
    exact h4 j (G j) k hk x
  -- the size of the terms on the earlier sets
  have hE2 : ∀ j, ∀ x ∈ shellK A (j + 1), ∀ k ≤ m, ‖iteratedFDeriv ℝ k (f (j + 1)) x‖ ≤ L (j + 1) * ε j + ε (j + 1) := fun j x hx k hk => by
    have e1 : ‖iteratedFDeriv ℝ k (fun y => χ (j + 1) y * (G (j + 1)).1 y) x‖ ≤ L (j + 1) * ε j := by
      by_cases hxj : x ∈ shellO A j
      · have e2 : (fun y => χ (j + 1) y * (G (j + 1)).1 y) =ᶠ[𝓝 x] fun _ => 0 := by
          filter_upwards [(shellO_open A j).mem_nhds hxj] with y hy
          rw [image_eq_zero_of_notMem_tsupport fun h => (hχt (j + 1) h).2 (shellO_subset A j hy), zero_mul]
        rw [(e2.iteratedFDeriv ℝ k).eq_of_nhds, show iteratedFDeriv ℝ k (fun _ : E => (0 : ℝ)) _ = 0 from congrFun iteratedFDeriv_fun_zero _]
        simpa using (mul_pos (hL0 (j + 1)) (hε j)).le
      · exact hL (j + 1) _ x _ (hle m ((G (j + 1)).2 x (shellK_notMem hx))) (hE1 j x ⟨hx, hxj⟩) k hk
    have e3 := h4 (j + 1) (G (j + 1)) k hk x
    have e4 := norm_le_norm_add_norm_sub' (iteratedFDeriv ℝ k (f (j + 1)) x) (iteratedFDeriv ℝ k (fun y => χ (j + 1) y * (G (j + 1)).1 y) x)
    linarith
  -- numerical bounds
  let τ : ℕ → ℝ := fun j => 1 / ((j : ℝ) + 1) ^ (m + 1)
  have hτ0 : ∀ j, 0 < τ j := fun j => by positivity
  have hτ : ∀ i j, j ≤ i → τ i ≤ τ j := fun i j hij => by
    have : (j : ℝ) ≤ i := by exact_mod_cast hij
    exact one_div_le_one_div_of_le (by positivity) (by gcongr)
  have hLε : ∀ j, L (j + 1) * ε j = τ j / 2 ^ (j + 3) := fun j => by
    have := (hL0 (j + 1)).ne'
    simp only [ε, τ]; field_simp
  have hετ : ∀ j, ε j ≤ τ j / 2 ^ (j + 3) := fun j => div_le_self (by positivity) (hL1 _)
  have hterm : ∀ j i, j ≤ i → L (i + 1) * ε i + ε (i + 1) ≤ τ j / 2 ^ (i + 2) := fun j i hij => by
    have e1 : τ i / 2 ^ (i + 3) ≤ τ j / 2 ^ (i + 3) := by gcongr; exact hτ i j hij
    have e2 : ε (i + 1) ≤ τ j / 2 ^ (i + 3) := by
      refine (hετ (i + 1)).trans (div_le_div₀ (hτ0 j).le (hτ _ _ (by omega)) (by positivity) (pow_le_pow_right₀ (by norm_num) (by omega)))
    rw [hLε]
    calc _ ≤ τ j / 2 ^ (i + 3) + τ j / 2 ^ (i + 3) := add_le_add e1 e2
      _ = _ := by rw [pow_succ (2 : ℝ) (i + 2)]; field_simp; ring
  have hgeo : ∀ c : ℝ, HasSum (fun l : ℕ => c / 2 ^ (l + 2)) (c / 2) := fun c => by
    have := (hasSum_geometric_of_lt_one (r := (1 / 2 : ℝ)) (by norm_num) (by norm_num)).mul_left (c / 4)
    convert! this using 1
    · ext l; rw [pow_add, one_div_pow]; field_simp; norm_num
    · ring
  refine ⟨fun x => ∑' j, f j x, fun x₀ hx₀ => ?_, fun x hx k hk => ?_⟩
  · -- analyticity
    obtain ⟨J, hJ⟩ := exists_shellK hA hne hx₀
    obtain ⟨ρ, hρ, hρO⟩ := Metric.isOpen_iff.1 (shellO_open A (J + 1)) x₀ (shellK_subset A (Nat.lt_succ_self J) hJ)
    obtain ⟨N, hN⟩ := exists_nat_one_div_lt hρ
    set M := max (J + 2) N with hM
    have hfar : ∀ j, M ≤ j → ∀ z, ‖z - emb x₀‖ ≤ ρ / 4 → ‖fc j z‖ ≤ ε j := fun j hj z hz => by
      refine h5 j (G j) x₀ ρ ?_ (fun y hy => ?_) z hz
      · refine le_trans (one_div_le_one_div_of_le (by positivity) ?_) hN.le
        have : (N : ℝ) ≤ j := by exact_mod_cast (le_max_right _ _).trans hj
        linarith
      · by_contra hcon
        have e1 : y ∈ shellO A (J + 1) := hρO (by rw [mem_ball, dist_comm]; exact not_le.1 hcon)
        have e2 : y ∈ tsupport (χ j) := (tsupport_mul_subset_left) hy
        exact (hχt j e2).2 (shellK_mono A (by have := (le_max_left (J + 2) N).trans hj; omega) (shellO_subset A _ e1))
    let Hc : Eℂ → ℂ := fun z => ∑' j, fc (j + M) z
    have hεs : Summable ε := by
      refine Summable.of_nonneg_of_le (fun j => (hε j).le) (fun j => (hετ j).trans ?_) (hgeo (1 : ℝ)).summable
      have e1 : τ j ≤ 1 := by
        have := hτ j 0 (Nat.zero_le _)
        simpa [τ] using this
      exact div_le_div₀ zero_le_one e1 (by positivity) (pow_le_pow_right₀ (by norm_num) (by omega))
    have hεM : Summable fun j => ε (j + M) := (summable_nat_add_iff M).2 hεs
    have hHd : DifferentiableOn ℂ Hc (ball (emb x₀) (ρ / 8)) := fun z hz => by
      have hd : ∀ j, Differentiable ℂ (fc j) := fun j => h2 j (G j)
      refine (hasFDerivAt_tsum_of_isPreconnected (𝕜 := ℂ) (f := fun j => fc (j + M)) (f' := fun j z => fderiv ℂ (fc (j + M)) z)
        (hεM.div_const (ρ / 8)) isOpen_ball ((convex_ball (emb x₀) (ρ / 8)).isPreconnected) (fun j z _ => (hd (j + M) z).hasFDerivAt)
        (fun j z hz => ?_) (mem_ball_self (by positivity)) ?_ hz).differentiableAt.differentiableWithinAt
      · refine SeveralVariables.norm_fderiv_le isOpen_univ (hd (j + M)).differentiableOn (by positivity) (subset_univ _) fun w hw => ?_
        refine hfar (j + M) (Nat.le_add_left _ _) w ?_
        rw [← dist_eq_norm]
        have e1 : dist w z ≤ ρ / 8 := hw
        have e2 : dist z (emb x₀) < ρ / 8 := hz
        linarith [dist_triangle w z (emb x₀)]
      · exact Summable.of_norm_bounded hεM fun j => hfar (j + M) (Nat.le_add_left _ _) _ (by rw [sub_self, norm_zero]; positivity)
    have hHa : AnalyticAt ℂ (fun z => ∑ j ∈ Finset.range M, fc j z + Hc z) (emb x₀) := by
      refine AnalyticAt.add ?_ (analyticOnNhd_of_differentiableOn isOpen_ball hHd _ (mem_ball_self (by positivity)))
      exact Finset.analyticAt_fun_sum _ fun j _ =>
        analyticOnNhd_of_differentiableOn isOpen_univ (h2 j (G j)).differentiableOn _ (mem_univ _)
    have hHr : AnalyticAt ℝ (fun x => (∑ j ∈ Finset.range M, fc j (emb x) + Hc (emb x)).re) x₀ := by
      have e1 := hHa.restrictScalars (𝕜 := ℝ)
      have e2 : AnalyticAt ℝ (emb (n := n)) x₀ := (emb (n := n)).analyticAt x₀
      exact (Complex.reCLM.analyticAt _).comp (e1.comp_of_eq e2 rfl)
    refine hHr.congr ?_
    filter_upwards [ball_mem_nhds x₀ (show 0 < ρ / 4 by positivity)] with x hx
    have e1 : ∀ j, fc j (emb x) = (f j x : ℂ) := fun j => h3 j (G j) x
    have e2 : Summable fun j => f j x := by
      refine (summable_nat_add_iff M).1 (Summable.of_norm_bounded hεM fun j => ?_)
      have := hfar (j + M) (Nat.le_add_left _ _) (emb x) (by rw [← map_sub, norm_emb, ← dist_eq_norm]; exact (mem_ball.1 hx).le)
      rw [e1, Complex.norm_real] at this; exact this
    simp only [Hc, e1]
    rw [← Complex.ofReal_tsum, ← Complex.ofReal_sum, ← Complex.ofReal_add, Complex.ofReal_re]
    exact e2.sum_add_tsum_nat_add M
  · -- the error
    classical
    have hex := exists_shellK hA hne hx
    obtain ⟨j, hj1, hj2⟩ : ∃ j, x ∈ shellK A (j + 1) ∧ x ∉ shellK A j := by
      have e1 := Nat.find_spec hex
      have e2 : Nat.find hex ≠ 0 := fun h => by rw [h, shellK_zero] at e1; exact e1
      obtain ⟨j, hj⟩ := Nat.exists_eq_succ_of_ne_zero e2
      exact ⟨j, by rw [hj] at e1; exact e1, Nat.find_min hex (by omega)⟩
    have hxO : x ∈ shellO A (j + 2) := shellK_subset A (by omega) hj1
    have hbd : ∀ l, ∀ y ∈ shellO A (j + 2), ∀ k ≤ m, ‖iteratedFDeriv ℝ k (f (l + (j + 2))) y‖ ≤ L (l + (j + 1) + 1) * ε (l + (j + 1)) + ε (l + (j + 1) + 1) :=
      fun l y hy k hk => hE2 (l + (j + 1)) y (shellK_mono A (by omega) (shellO_subset A _ hy)) k hk
    have hbs : Summable fun l => L (l + (j + 1) + 1) * ε (l + (j + 1)) + ε (l + (j + 1) + 1) := by
      refine Summable.of_nonneg_of_le (fun l => (add_pos (mul_pos (hL0 _) (hε _)) (hε _)).le) (fun l => hterm j (l + (j + 1)) (by omega))
        ((summable_nat_add_iff (j + 1)).2 (hgeo (τ j)).summable)
    obtain ⟨t1, t2⟩ := iteratedFDeriv_tsum_local (fun l => hf (l + (j + 2))) hbs (shellO_open A (j + 2)) hbd hxO
    have hsumm : ∀ y ∈ shellO A (j + 2), Summable fun i => f i y := fun y hy =>
      (summable_nat_add_iff (j + 2)).1 (Summable.of_norm_bounded hbs fun l => by
        have := hbd l y hy 0 (Nat.zero_le _); rwa [norm_iteratedFDeriv_zero] at this)
    have hGsum : ∀ i y, (G i).1 y = g y - ∑ l ∈ Finset.range i, f l y := fun i y => by
      induction i with
      | zero => simp [G]
      | succ i ih => rw [hGs, ih, Finset.sum_range_succ]; ring
    have hdec : (fun y => ∑' i, f i y - g y) =ᶠ[𝓝 x] fun y => (f (j + 1) y - (G (j + 1)).1 y) + ∑' l, f (l + (j + 2)) y := by
      filter_upwards [(shellO_open A (j + 2)).mem_nhds hxO] with y hy
      rw [← (hsumm y hy).sum_add_tsum_nat_add (j + 2), Finset.sum_range_succ]
      have e1 := hGsum (j + 1) y
      linarith
    have c1 : ContDiffAt ℝ k (f (j + 1)) x := hle k (hf (j + 1)).contDiffAt
    have c2 : ContDiffAt ℝ k (G (j + 1)).1 x := hle k ((G (j + 1)).2 x hx)
    rw [(hdec.iteratedFDeriv ℝ k).eq_of_nhds, fun_iteratedFDeriv_add_apply (c1.sub c2) (t1.of_le (by exact_mod_cast hk)),
      fun_iteratedFDeriv_sub_apply c1 c2, t2 k hk]
    have b1 := hE1 j x ⟨hj1, fun h => hj2 (shellO_subset A j h)⟩ k hk
    have b2 := hE2 j x hj1 k hk
    have b3 : ‖∑' l, iteratedFDeriv ℝ k (f (l + (j + 2))) x‖ ≤ ∑' l : ℕ, τ j / 2 ^ (l + (j + 1) + 2) :=
      tsum_of_norm_bounded ((summable_nat_add_iff (j + 1)).2 (hgeo (τ j)).summable).hasSum fun l =>
        (hbd l x hxO k hk).trans (hterm j (l + (j + 1)) (by omega))
    have b4 : (∑' l : ℕ, τ j / 2 ^ (l + (j + 1) + 2)) ≤ τ j / 2 - τ j / 4 := by
      have e1 := (hgeo (τ j)).summable.sum_add_tsum_nat_add (j + 1)
      rw [(hgeo (τ j)).tsum_eq] at e1
      have e2 : τ j / 4 ≤ ∑ i ∈ Finset.range (j + 1), τ j / 2 ^ (i + 2) := by
        have := Finset.single_le_sum (f := fun i : ℕ => τ j / 2 ^ (i + 2)) (fun i _ => by have := hτ0 j; positivity) (Finset.mem_range.2 (Nat.succ_pos j))
        refine le_trans (le_of_eq ?_) this
        norm_num
      linarith
    have b5 := hterm j j le_rfl
    have b6 : τ j / 2 ^ (j + 2) ≤ τ j / 4 := by
      refine div_le_div_of_nonneg_left (hτ0 j).le (by norm_num) ?_
      calc (4 : ℝ) = 2 ^ 2 := by norm_num
        _ ≤ _ := pow_le_pow_right₀ (by norm_num) (by omega)
    have b7 : ε j ≤ τ j / 4 := by
      refine (hετ j).trans (div_le_div_of_nonneg_left (hτ0 j).le (by norm_num) ?_)
      calc (4 : ℝ) = 2 ^ 2 := by norm_num
        _ ≤ _ := pow_le_pow_right₀ (by norm_num) (by omega)
    have b8 : τ j ≤ infDist x A ^ (m + 1) := by
      have e1 : 1 / ((j : ℝ) + 1) ≤ infDist x A := by
        rw [div_le_iff₀ (by positivity), mul_comm]; exact_mod_cast hj1.1
      simp only [τ]; rw [← one_div_pow]; gcongr
    refine (norm_add_le _ _).trans ?_
    have b9 := norm_sub_le (iteratedFDeriv ℝ k (f (j + 1)) x) (iteratedFDeriv ℝ k (G (j + 1)).1 x)
    linarith [hτ0 j]

/-- Q7996766, **the Whitney extension theorem**: let `A` be a closed subset of `ℝⁿ` and let `f_α`, for the multi-indices `α` with
`|α| ≤ m`, be functions on `A` such that for all `|α| ≤ m` and `a ∈ A` the remainders
`R_α(x, y) = f_α(x) - ∑_{|β| ≤ m - |α|} f_{α+β}(y) (x - y)^β / β!` are `o(|x - y|^(m - |α|))` uniformly as `x, y → a` in `A`.
Then there is a function `F` of class `C^m` on `ℝⁿ` with `F = f_0` on `A`, with `D^α F = f_α` on `A` for all `|α| ≤ m`
(every mixed partial derivative `∂_{ι 1} ⋯ ∂_{ι k} F` with `k ≤ m` equals `f_α` on `A`, where `α` counts the coordinates in `ι`),
and real-analytic at each point of the complement of `A`. -/
theorem whitney {A : Set E} (hA : IsClosed A) {m : ℕ} {f : (Fin n → ℕ) → E → ℝ} (h : WhitneyCondition A m f) :
    ∃ F : E → ℝ, ContDiff ℝ m F ∧ (∀ x ∈ A, F x = f 0 x) ∧
      (∀ x ∈ A, ∀ k ≤ m, ∀ ι : Fin k → Fin n, iteratedFDeriv ℝ k F x (fun l => EuclideanSpace.single (ι l) 1) = f (count ι) x) ∧
      ∀ x ∉ A, AnalyticAt ℝ F x := by
  rcases A.eq_empty_or_nonempty with rfl | hne
  · exact ⟨fun _ => 0, contDiff_const, by simp, by simp, fun _ _ => analyticAt_const⟩
  have hc := compatible_taylor h
  obtain ⟨g, h1, h2⟩ := exists_close hA hne (taylor_contDiff f m 0) (iteratedFDeriv_taylor_zero f m) hc
  obtain ⟨H, h3, h4⟩ := exists_analytic hA hne m h1
  have h5 : Close A m (taylor f m 0) H := fun b hb ε hε => by
    obtain ⟨δ, hδ, h6⟩ := h2 b hb (ε / 2) (half_pos hε)
    refine ⟨min δ (min 1 (ε / 2)), lt_min hδ (lt_min one_pos (half_pos hε)), fun x hx hxb k hk => ?_⟩
    have e1 := h6 x hx (hxb.trans_le (min_le_left _ _)) k hk
    have e2 := h4 x hx k hk
    have r1 : dist x b < 1 := hxb.trans_le ((min_le_right _ _).trans (min_le_left _ _))
    have r2 : dist x b < ε / 2 := hxb.trans_le ((min_le_right _ _).trans (min_le_right _ _))
    have cT : ContDiffAt ℝ k (taylor f m 0 b) x := ((taylor_contDiff f m 0 b).of_le (by exact_mod_cast le_top)).contDiffAt
    have cg : ContDiffAt ℝ k g x := (h1 x hx).of_le (by exact_mod_cast le_top)
    have cH : ContDiffAt ℝ k H x := (h3 x hx).contDiffAt
    have e3 : (fun z => H z - taylor f m 0 b z) = fun z => (H z - g z) + (g z - taylor f m 0 b z) := by ext z; ring
    rw [e3, fun_iteratedFDeriv_add_apply (cH.sub cg) (cg.sub cT)]
    have e4 : infDist x A ^ (m + 1) ≤ ε / 2 * dist x b ^ (m - k) := by
      calc infDist x A ^ (m + 1) ≤ dist x b ^ (m + 1) := by gcongr; exacts [infDist_nonneg, infDist_le_dist_of_mem hb]
        _ ≤ dist x b ^ (m - k + 1) := pow_le_pow_of_le_one dist_nonneg r1.le (by omega)
        _ = dist x b * dist x b ^ (m - k) := by rw [pow_succ]; ring
        _ ≤ _ := by gcongr
    refine (norm_add_le _ _).trans ?_
    linarith
  obtain ⟨F, h6, h7, h8⟩ := glue hA (taylor_contDiff f m 0) hc (fun x hx => (h3 x hx).contDiffAt) h5
  have h9 : ∀ x ∈ A, ∀ k ≤ m, ∀ ι : Fin k → Fin n, iteratedFDeriv ℝ k F x (fun l => EuclideanSpace.single (ι l) 1) = f (count ι) x :=
    fun x hx k hk ι => by rw [h8 x hx k hk, iteratedFDeriv_taylor f x hk, taylor_self]
  refine ⟨F, h6, fun x hx => ?_, h9, fun x hx => (h3 x hx).congr ?_⟩
  · have := h9 x hx 0 (Nat.zero_le _) Fin.elim0
    rw [iteratedFDeriv_zero_apply] at this
    rw [this]; congr 1
  · filter_upwards [hA.isOpen_compl.mem_nhds hx] with y hy using (h7 y hy).symm

end Approximation

end Thousand.Whitney
