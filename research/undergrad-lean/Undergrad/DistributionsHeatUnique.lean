import Mathlib
import Undergrad.DistributionsHeat
import Undergrad.DistributionsPoisson

/-!
# Uniqueness of bounded solutions of the Cauchy problem for the heat equation

Entry 132 of the undergraduate list.
-/

open MeasureTheory Filter Topology Set Module Metric
open InnerProductSpace Laplacian

set_option linter.unusedSectionVars false

namespace Undergrad.Heat

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- `u(x, t)` is a **bounded classical solution of the heat equation on `E × [0, T]`**: it is
bounded and continuous on `E × [0, T]`, and for `0 < t ≤ T` it is `C²` in `x`, differentiable in
`t`, with `∂u/∂t = Δu`. At `t = T` the time derivative is the one-sided derivative from the left.
Continuity of the derivatives in `(x, t)` is not required. -/
structure IsBoundedSolution (T : ℝ) (u : E → ℝ → ℝ) : Prop where
  bounded : ∃ M, ∀ x, ∀ t ∈ Icc 0 T, |u x t| ≤ M
  continuousOn : ContinuousOn (fun p : E × ℝ => u p.1 p.2) (univ ×ˢ Icc 0 T)
  contDiff : ∀ t ∈ Ioc 0 T, ContDiff ℝ 2 fun x => u x t
  heat : ∀ x, ∀ t ∈ Ioc 0 T,
    HasDerivWithinAt (fun s => u x s) ((Δ (fun y => u y t)) x) (Icc 0 T) t

/-- If `w(x) + a |x|²` has a local maximum at `z`, then `Δw(z) + 2ad ≤ 0`. -/
lemma laplacian_le_of_isLocalMax {w : E → ℝ} (hw : ContDiff ℝ 2 w) {a : ℝ} {z : E}
    (h : IsLocalMax (fun x => w x + a * ‖x‖ ^ 2) z) :
    (Δ w) z + 2 * a * finrank ℝ E ≤ 0 := by
  have hv : ContDiff ℝ 2 fun x => w x + a * ‖x‖ ^ 2 :=
    hw.add (contDiff_const.mul (contDiff_norm_sq ℝ))
  set b := stdOrthonormalBasis ℝ E
  have hsum : ∑ i, fderiv ℝ (fun y => fderiv ℝ (fun x => w x + a * ‖x‖ ^ 2) y (b i)) z (b i) ≤ 0 :=
    Finset.sum_nonpos fun i _ => Laplace.second_deriv_nonpos hv h _
  have hone : ∀ i, fderiv ℝ (fun y => fderiv ℝ (fun x => w x + a * ‖x‖ ^ 2) y (b i)) z (b i) =
      fderiv ℝ (fun y => fderiv ℝ w y (b i)) z (b i) + 2 * a := fun i => by
    have e1 : (fun y => fderiv ℝ (fun x => w x + a * ‖x‖ ^ 2) y (b i)) =
        fun y => fderiv ℝ w y (b i) + 2 * a * inner ℝ y (b i) := funext fun y => by
      have h1 : HasFDerivAt (fun x => w x + a * ‖x‖ ^ 2)
          (fderiv ℝ w y + a • (2 • innerSL ℝ y)) y :=
        (hw.differentiable (by simp) y).hasFDerivAt.add
          ((hasStrictFDerivAt_norm_sq y).hasFDerivAt.const_mul a)
      rw [h1.fderiv]; simp; ring
    have h2 : HasFDerivAt (fun y : E => 2 * a * inner ℝ y (b i))
        ((2 * a) • innerSL ℝ (b i)) z := by
      have := ((innerSL ℝ (b i)).hasFDerivAt (x := z)).const_mul (2 * a)
      refine this.congr_of_eventuallyEq (Eventually.of_forall fun y => ?_)
      simp [real_inner_comm]
    have h3 := ((Laplace.contDiff_partial hw (b i)).differentiable (by simp) z).hasFDerivAt.add h2
    rw [e1]
    refine (congrArg (fun L : E →L[ℝ] ℝ => L (b i)) h3.fderiv).trans ?_
    simp [b.orthonormal.1 i]
  rw [Finset.sum_congr rfl fun i _ => hone i, Finset.sum_add_distrib,
    ← Laplace.laplacian_eq_sum hw] at hsum
  simp at hsum
  linarith

/-- A left derivative at a point where the function is maximal from the left is `≥ 0`. -/
lemma deriv_nonneg_of_left_max {g : ℝ → ℝ} {g' s T : ℝ} (hs : s ∈ Ioc 0 T)
    (hg : HasDerivWithinAt g g' (Icc 0 T) s) (hmax : ∀ r ∈ Icc 0 T, g r ≤ g s) : 0 ≤ g' := by
  have h1 : HasDerivWithinAt g g' (Ico 0 s) s :=
    hg.mono fun r hr => ⟨hr.1, hr.2.le.trans hs.2⟩
  rw [hasDerivWithinAt_iff_tendsto_slope' (by simp)] at h1
  have : (𝓝[Ico 0 s] s).NeBot := by
    rw [nhdsWithin_Ico_eq_nhdsLT hs.1]; infer_instance
  refine ge_of_tendsto h1 ?_
  filter_upwards [self_mem_nhdsWithin] with r hr
  rw [slope_def_field]
  exact div_nonneg_of_nonpos (sub_nonpos.2 (hmax r ⟨hr.1, hr.2.le.trans hs.2⟩))
    (sub_nonpos.2 hr.2.le)

/-- **Maximum principle**: a bounded solution that is `≤ 0` at `t = 0` is `≤ 0` on `E × [0, T]`. -/
theorem IsBoundedSolution.nonpos {T : ℝ} {w : E → ℝ → ℝ} (hw : IsBoundedSolution T w)
    (h0 : ∀ x, w x 0 ≤ 0) (x₀ : E) {t₀ : ℝ} (ht₀ : t₀ ∈ Icc 0 T) : w x₀ t₀ ≤ 0 := by
  by_contra hcon
  push Not at hcon
  obtain ⟨M, hM⟩ := hw.bounded
  obtain ⟨d, hd⟩ : ∃ d : ℝ, d = (finrank ℝ E : ℝ) := ⟨_, rfl⟩
  have hd0 : 0 ≤ d := by rw [hd]; positivity
  set B : ℝ := ‖x₀‖ ^ 2 + (2 * d + 1) * t₀ with hB
  have hB0 : 0 ≤ B := by have := ht₀.1; positivity
  set ε := w x₀ t₀ / (2 * (B + 1)) with hε
  have hεp : 0 < ε := by positivity
  have hεB : ε * B < w x₀ t₀ := by
    rw [hε, div_mul_eq_mul_div, div_lt_iff₀ (by positivity)]; nlinarith
  set R := max (‖x₀‖ + 1) (M / ε + 1) with hR
  have hR1 : 1 ≤ R := le_trans (by linarith [norm_nonneg x₀]) (le_max_left _ _)
  have hRM : M < ε * R ^ 2 := by
    have h1 : M / ε < R := lt_of_lt_of_le (by linarith) (le_max_right _ _)
    rw [div_lt_iff₀ hεp] at h1
    nlinarith [mul_nonneg hεp.le (mul_nonneg (by linarith : 0 ≤ R) (by linarith : 0 ≤ R - 1))]
  set φ : E × ℝ → ℝ := fun p => w p.1 p.2 - ε * (‖p.1‖ ^ 2 + (2 * d + 1) * p.2) with hφ
  have hφc : ContinuousOn φ (closedBall 0 R ×ˢ Icc 0 T) :=
    (hw.continuousOn.mono (prod_mono_left (subset_univ _))).sub (by fun_prop)
  have hmem : ((x₀, t₀) : E × ℝ) ∈ closedBall (0 : E) R ×ˢ Icc 0 T :=
    ⟨mem_closedBall_zero_iff.2 (le_trans (by linarith) (le_max_left _ _)), ht₀⟩
  obtain ⟨⟨z, s⟩, ⟨hz, hs⟩, hmax⟩ := ((isCompact_closedBall (0 : E) R).prod
    isCompact_Icc).exists_isMaxOn ⟨_, hmem⟩ hφc
  have hpos : 0 < φ (z, s) := lt_of_lt_of_le (by simp only [hφ]; linarith) (hmax hmem)
  simp only at hz hs
  have hs0 : 0 < s := by
    refine lt_of_le_of_ne hs.1 fun h => ?_
    simp only [hφ, ← h] at hpos
    nlinarith [h0 z, mul_nonneg hεp.le (sq_nonneg ‖z‖)]
  have hzR : ‖z‖ < R := by
    refine lt_of_le_of_ne (mem_closedBall_zero_iff.1 hz) fun h => ?_
    simp only [hφ, h] at hpos
    have h1 := (abs_le.1 (hM z s hs)).2
    have h2 : 0 ≤ ε * ((2 * d + 1) * s) := by positivity
    linarith
  have hs' : s ∈ Ioc 0 T := ⟨hs0, hs.2⟩
  have hloc : IsLocalMax (fun x => w x s + -ε * ‖x‖ ^ 2) z := by
    filter_upwards [isOpen_ball.mem_nhds (mem_ball_zero_iff.2 hzR)] with x hx
    have := hmax (show ((x, s) : E × ℝ) ∈ closedBall (0 : E) R ×ˢ Icc 0 T from
      ⟨ball_subset_closedBall hx, hs⟩)
    simp only [hφ, mem_ofPred_eq] at this
    linarith
  have h1 := laplacian_le_of_isLocalMax (hw.contDiff s hs') hloc
  have h2 := deriv_nonneg_of_left_max (g := fun r => w z r - ε * (2 * d + 1) * r) hs'
    ((hw.heat z s hs').sub (((hasDerivAt_id s).const_mul (ε * (2 * d + 1))).hasDerivWithinAt))
    fun r hr => by
      have := hmax (show ((z, r) : E × ℝ) ∈ closedBall (0 : E) R ×ˢ Icc 0 T from ⟨hz, hr⟩)
      simp only [hφ, mem_ofPred_eq] at this
      linarith
  rw [← hd] at h1
  nlinarith

lemma IsBoundedSolution.sub {T : ℝ} {u v : E → ℝ → ℝ} (hu : IsBoundedSolution T u)
    (hv : IsBoundedSolution T v) : IsBoundedSolution T fun x t => u x t - v x t := by
  obtain ⟨M, hM⟩ := hu.bounded
  obtain ⟨N, hN⟩ := hv.bounded
  refine ⟨⟨M + N, fun x t ht => (abs_sub _ _).trans (add_le_add (hM x t ht) (hN x t ht))⟩,
    hu.continuousOn.sub hv.continuousOn, fun t ht => (hu.contDiff t ht).sub (hv.contDiff t ht),
    fun x t ht => ((hu.heat x t ht).sub (hv.heat x t ht)).congr_deriv ?_⟩
  exact ((hu.contDiff t ht).contDiffAt.laplacian_sub (hv.contDiff t ht).contDiffAt).symm

/-- Entry 132, **uniqueness for the Cauchy problem**: two bounded classical solutions of the heat
equation on `E × [0, T]`, continuous up to `t = 0`, with the same initial value are equal on
`E × [0, T]`. Boundedness matters: without a growth condition uniqueness fails. -/
theorem heat_unique {T : ℝ} {u v : E → ℝ → ℝ} (hu : IsBoundedSolution T u)
    (hv : IsBoundedSolution T v) (h0 : ∀ x, u x 0 = v x 0) :
    ∀ x, ∀ t ∈ Icc 0 T, u x t = v x t := fun x t ht => by
  have h1 := (hu.sub hv).nonpos (fun x => by simp [h0 x]) x ht
  have h2 := (hv.sub hu).nonpos (fun x => by simp [h0 x]) x ht
  linarith

/-- The heat solution extended by its initial value: `f(x)` at `t = 0`, and `∫ G_t(x - y) f(y) dy`
for `t > 0`. -/
noncomputable def heatFlow (f : E → ℝ) (x : E) (t : ℝ) : ℝ :=
  if 0 < t then heatSolution f x t else f x

lemma heatFlow_eq (f : E → ℝ) (x : E) (t : ℝ) :
    heatFlow f x t = ∫ w, heatKernel 1 w * f (x - √t • w) := by
  unfold heatFlow
  split_ifs with h
  · exact heatSolution_eq f x h
  · simp [Real.sqrt_eq_zero_of_nonpos (not_lt.1 h), integral_mul_const, integral_heatKernel]

variable {f : E → ℝ} {M : ℝ}

/-- Entry 132: for `f` continuous and bounded, the heat flow is jointly continuous in `(x, t)`, up
to and including `t = 0`. -/
theorem continuous_heatFlow (hf : Continuous f) (hM : ∀ x, |f x| ≤ M) :
    Continuous fun p : E × ℝ => heatFlow f p.1 p.2 := by
  simp only [heatFlow_eq]
  have hc := (contDiff_heatKernel (E := E) 1).continuous
  have hi : Integrable (heatKernel (E := E) 1) :=
    (integrable_gauss (E := E) (b := (4 * 1)⁻¹) (by norm_num)).const_mul _
  refine continuous_of_dominated (bound := fun w => heatKernel 1 w * M) (fun p => ?_) (fun p => ?_)
    (hi.mul_const M) (ae_of_all _ fun w => by fun_prop)
  · exact (by fun_prop : Continuous fun w => heatKernel 1 w * f (p.1 - √p.2 • w)
      ).aestronglyMeasurable
  · refine ae_of_all _ fun w => ?_
    rw [norm_mul, Real.norm_of_nonneg (heatKernel_pos one_pos w).le]
    exact mul_le_mul_of_nonneg_left (hM _) (heatKernel_pos one_pos w).le

/-- Entry 132, **the Cauchy problem for the heat equation is well posed among bounded solutions**:
for `f` continuous and bounded on a Euclidean space `E` and every `T`, the heat flow of `f` is a
bounded classical solution on `E × [0, T]` with initial value `f`, and it is the only one. -/
theorem heat_existsUnique (hf : Continuous f) (hM : ∀ x, |f x| ≤ M) (T : ℝ) :
    (IsBoundedSolution T (heatFlow f) ∧ ∀ x, heatFlow f x 0 = f x) ∧
    ∀ u : E → ℝ → ℝ, IsBoundedSolution T u → (∀ x, u x 0 = f x) →
      ∀ x, ∀ t ∈ Icc 0 T, u x t = heatFlow f x t := by
  have hi : Integrable (heatKernel (E := E) 1) :=
    (integrable_gauss (E := E) (b := (4 * 1)⁻¹) (by norm_num)).const_mul _
  have hS : IsBoundedSolution T (heatFlow f) := by
    refine ⟨⟨M, fun x t _ => ?_⟩, (continuous_heatFlow hf hM).continuousOn, fun t ht => ?_,
      fun x t ht => ?_⟩
    · rw [heatFlow_eq, ← Real.norm_eq_abs]
      calc _ ≤ ∫ w : E, heatKernel 1 w * M := by
            refine norm_integral_le_of_norm_le (hi.mul_const M) (ae_of_all _ fun w => ?_)
            rw [norm_mul, Real.norm_of_nonneg (heatKernel_pos one_pos w).le]
            exact mul_le_mul_of_nonneg_left (hM _) (heatKernel_pos one_pos w).le
        _ = M := by rw [integral_mul_const, integral_heatKernel one_pos, one_mul]
    · have e : (fun x => heatFlow f x t) = fun x => heatSolution f x t :=
        funext fun x => ite_eq_left ht.1
      rw [e]; exact (contDiff_heatSolution hf hM ht.1).1
    · have e : (fun x => heatFlow f x t) = fun x => heatSolution f x t :=
        funext fun x => ite_eq_left ht.1
      rw [e]
      refine ((hasDerivAt_heatSolution hf hM ht.1 x).congr_of_eventuallyEq ?_).hasDerivWithinAt
      filter_upwards [Ioi_mem_nhds ht.1] with s hs
      exact ite_eq_left hs
  have h0 : ∀ x, heatFlow f x 0 = f x := fun x => by simp [heatFlow]
  exact ⟨⟨hS, h0⟩, fun u hu hu0 => heat_unique hu hS fun x => by rw [hu0, h0]⟩

end Undergrad.Heat
