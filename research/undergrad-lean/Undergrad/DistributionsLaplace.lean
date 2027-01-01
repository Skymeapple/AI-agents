import Mathlib
import Undergrad.Distributions

/-!
# Fundamental solution of the Laplacian, and the Poisson equation

Entries 130 and 131 of the undergraduate list.
-/

open MeasureTheory Filter Topology Set Module Metric TopologicalSpace
open scoped ENNReal NNReal ContDiff Distributions
open InnerProductSpace LineDeriv Laplacian

set_option linter.unusedSectionVars false

namespace Undergrad.Laplace

/-- A primitive of `s ↦ s ^ (-d/2) / 2` on `(0, ∞)`. -/
noncomputable def prim (d : ℕ) (s : ℝ) : ℝ :=
  if d = 2 then Real.log s / 2 else s ^ ((2 - d : ℝ) / 2) / (2 - d)

lemma hasDerivAt_prim (d : ℕ) {s : ℝ} (hs : 0 < s) :
    HasDerivAt (prim d) (s ^ (-(d : ℝ) / 2) / 2) s := by
  unfold prim
  by_cases hd : d = 2
  · simp only [hd, ite_true]
    convert (Real.hasDerivAt_log hs.ne').div_const 2 using 1
    rw [show (-((2 : ℕ) : ℝ) / 2) = -1 by norm_num, Real.rpow_neg_one]
  · simp only [hd, ite_false]
    have h2 : (2 - d : ℝ) ≠ 0 := fun h => hd (by exact_mod_cast (sub_eq_zero.1 h).symm)
    convert (Real.hasDerivAt_rpow_const (p := (2 - d : ℝ) / 2) (Or.inl hs.ne')).div_const
      (2 - d : ℝ) using 1
    rw [show (2 - d : ℝ) / 2 - 1 = -(d : ℝ) / 2 by ring]
    field_simp

lemma prim_mono (d : ℕ) {s t : ℝ} (hs : 0 < s) (hst : s ≤ t) : prim d s ≤ prim d t := by
  have h : MonotoneOn (prim d) (Ioi 0) := by
    refine monotoneOn_of_deriv_nonneg (convex_Ioi 0)
      (fun x hx => (hasDerivAt_prim d hx).continuousAt.continuousWithinAt)
      (fun x hx => (hasDerivAt_prim d (interior_subset hx)).differentiableAt.differentiableWithinAt)
      fun x hx => ?_
    rw [(hasDerivAt_prim d (interior_subset hx)).deriv]
    have : (0 : ℝ) < x := interior_subset hx
    positivity
  exact h hs (hs.trans_le hst) hst

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- The area `d ω_d` of the unit sphere of `E`, where `ω_d` is the volume of the unit ball. -/
noncomputable def sphereArea (E : Type*) [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] : ℝ :=
  finrank ℝ E * (volume : Measure E).real (ball 0 1)

/-- Entry 130: the **fundamental solution of the Laplacian** on a Euclidean space `E` of dimension
`d ≥ 1`, with `A` the area of the unit sphere: `log |x| / A` if `d = 2`, and
`-1 / ((d - 2) A |x| ^ (d - 2))` otherwise. -/
noncomputable def newton (x : E) : ℝ :=
  if finrank ℝ E = 2 then (sphereArea E)⁻¹ * Real.log ‖x‖
  else -((finrank ℝ E - 2) * sphereArea E)⁻¹ * ‖x‖ ^ (2 - finrank ℝ E : ℝ)

lemma newton_eq (x : E) : newton x = (sphereArea E)⁻¹ * prim (finrank ℝ E) (‖x‖ ^ 2) := by
  unfold newton prim
  split_ifs with h
  · rw [Real.log_pow]; push_cast; ring
  · rw [← Real.rpow_natCast, ← Real.rpow_mul (norm_nonneg _)]
    have h2 : (2 - finrank ℝ E : ℝ) ≠ 0 := fun h' => h (by exact_mod_cast (sub_eq_zero.1 h').symm)
    have h3 : (finrank ℝ E - 2 : ℝ) ≠ 0 := fun h' => h2 (by linarith)
    rw [show ((2 : ℕ) : ℝ) * ((2 - finrank ℝ E : ℝ) / 2) = 2 - finrank ℝ E by push_cast; ring,
      mul_inv, show (finrank ℝ E - 2 : ℝ) = -(2 - finrank ℝ E) by ring, inv_neg]
    field_simp

/-- Entry 130, in the plane: `newton x = log |x| / (2π)`. -/
theorem newton_two (x : EuclideanSpace ℝ (Fin 2)) :
    newton x = (2 * Real.pi)⁻¹ * Real.log ‖x‖ := by
  have h : (volume : Measure (EuclideanSpace ℝ (Fin 2))).real (ball 0 1) = Real.pi := by
    rw [Measure.real, EuclideanSpace.volume_ball_fin_two]; simp [Real.pi_pos.le]
  simp [newton, sphereArea, h]

/-- Entry 130, in space: `newton x = -1 / (4π |x|)`. -/
theorem newton_three (x : EuclideanSpace ℝ (Fin 3)) :
    newton x = -(4 * Real.pi * ‖x‖)⁻¹ := by
  have h : (volume : Measure (EuclideanSpace ℝ (Fin 3))).real (ball 0 1) = Real.pi * 4 / 3 := by
    rw [Measure.real, EuclideanSpace.volume_ball_fin_three]
    simp; positivity
  simp only [newton, sphereArea, h, finrank_euclideanSpace_fin]
  rw [show (2 - ((3 : ℕ) : ℝ)) = -1 by norm_num, Real.rpow_neg_one]
  norm_num
  field_simp

lemma continuousAt_newton {x : E} (hx : x ≠ 0) : ContinuousAt (newton (E := E)) x := by
  have h : (newton : E → ℝ) = fun x => (sphereArea E)⁻¹ * prim (finrank ℝ E) (‖x‖ ^ 2) :=
    funext newton_eq
  rw [h]
  have h1 : 0 < ‖x‖ ^ 2 := by positivity
  exact continuousAt_const.mul (ContinuousAt.comp (f := fun x : E => ‖x‖ ^ 2)
    (hasDerivAt_prim _ h1).continuousAt (by fun_prop))

lemma measurable_newton : Measurable (newton (E := E)) := by
  unfold newton
  split_ifs <;> fun_prop

/-- Entry 130: the fundamental solution is locally integrable. -/
theorem locallyIntegrable_newton (hd : 1 ≤ finrank ℝ E) :
    LocallyIntegrable (newton (E := E)) := by
  by_cases h2 : finrank ℝ E = 2
  · intro x
    by_cases hx : x = 0
    · refine ⟨ball 0 1, hx ▸ ball_mem_nhds _ one_pos, ?_⟩
      refine integrableOn_ball_of_norm_le_rpow hd (C := |(sphereArea E)⁻¹|) (α := 1)
        (by rw [h2]; norm_num) ?_ measurable_newton.aestronglyMeasurable
      filter_upwards [ae_restrict_mem measurableSet_ball] with y hy
      rw [mem_ball_zero_iff] at hy
      rw [newton, ite_eq_left h2, norm_mul, Real.norm_eq_abs, Real.rpow_neg_one]
      gcongr
      rcases eq_or_ne y 0 with rfl | hy0
      · simp
      have hy0' : 0 < ‖y‖ := norm_pos_iff.2 hy0
      rw [Real.norm_eq_abs, abs_of_nonpos (Real.log_nonpos hy0'.le hy.le), ← Real.log_inv]
      linarith [Real.log_le_sub_one_of_pos (inv_pos.2 hy0')]
    · have hc : ContinuousOn (newton (E := E)) {0}ᶜ := fun y hy =>
        (continuousAt_newton hy).continuousWithinAt
      have := hc.integrableAt_nhdsWithin (μ := volume) (measurableSet_singleton 0).compl
        (show x ∈ ({0}ᶜ : Set E) from hx)
      rwa [isOpen_compl_singleton.nhdsWithin_eq (show x ∈ ({0}ᶜ : Set E) from hx)] at this
  · refine locallyIntegrable_of_norm_le_rpow hd
      (C := |-((finrank ℝ E - 2) * sphereArea E)⁻¹|) (α := finrank ℝ E - 2) (by linarith)
      (ae_of_all _ fun x => ?_) measurable_newton.aestronglyMeasurable
    rw [newton, ite_eq_right h2, norm_mul, Real.norm_eq_abs, Real.norm_of_nonneg (by positivity), neg_sub]

/-! ### Regularisation -/

/-- `x ↦ (|x|² + ε²) ^ (-d/2)`. -/
noncomputable def dens (ε : ℝ) (x : E) : ℝ := (‖x‖ ^ 2 + ε ^ 2) ^ (-(finrank ℝ E : ℝ) / 2)

/-- The regularised fundamental solution, without its constant. -/
noncomputable def reg (ε : ℝ) (x : E) : ℝ := prim (finrank ℝ E) (‖x‖ ^ 2 + ε ^ 2)

lemma hasFDerivAt_reg {ε : ℝ} (hε : 0 < ε) (x : E) :
    HasFDerivAt (reg ε) (dens ε x • innerSL ℝ x) x := by
  have h1 : 0 < ‖x‖ ^ 2 + ε ^ 2 := by positivity
  have h2 : HasFDerivAt (fun y : E => ‖y‖ ^ 2 + ε ^ 2) (2 • innerSL ℝ x) x :=
    (hasStrictFDerivAt_norm_sq x).hasFDerivAt.add_const _
  refine ((hasDerivAt_prim (finrank ℝ E) h1).comp_hasFDerivAt x h2).congr_fderiv ?_
  ext v
  simp [dens]; ring

/-- `dε² (|x|² + ε²) ^ (-d/2 - 1)`, the Laplacian of `reg ε`. -/
noncomputable def kern (ε : ℝ) (x : E) : ℝ :=
  finrank ℝ E * ε ^ 2 * (‖x‖ ^ 2 + ε ^ 2) ^ (-(finrank ℝ E : ℝ) / 2 - 1)

lemma hasFDerivAt_dens {ε : ℝ} (hε : 0 < ε) (x : E) :
    HasFDerivAt (dens ε) ((-(finrank ℝ E : ℝ) *
      (‖x‖ ^ 2 + ε ^ 2) ^ (-(finrank ℝ E : ℝ) / 2 - 1)) • innerSL ℝ x) x := by
  have h1 : 0 < ‖x‖ ^ 2 + ε ^ 2 := by positivity
  have h2 : HasFDerivAt (fun y : E => ‖y‖ ^ 2 + ε ^ 2) (2 • innerSL ℝ x) x :=
    (hasStrictFDerivAt_norm_sq x).hasFDerivAt.add_const _
  refine ((Real.hasDerivAt_rpow_const (p := -(finrank ℝ E : ℝ) / 2)
    (Or.inl h1.ne')).comp_hasFDerivAt x h2).congr_fderiv ?_
  ext v
  simp; ring

lemma continuous_dens {ε : ℝ} (hε : 0 < ε) : Continuous (dens (E := E) ε) :=
  continuous_iff_continuousAt.2 fun x => (hasFDerivAt_dens hε x).continuousAt

lemma continuous_reg {ε : ℝ} (hε : 0 < ε) : Continuous (reg (E := E) ε) :=
  continuous_iff_continuousAt.2 fun x => (hasFDerivAt_reg hε x).continuousAt

lemma continuous_pow {ε : ℝ} (hε : 0 < ε) (p : ℝ) :
    Continuous fun x : E => (‖x‖ ^ 2 + ε ^ 2) ^ p :=
  (by fun_prop : Continuous fun x : E => ‖x‖ ^ 2 + ε ^ 2).rpow_const
    fun x => Or.inl (by positivity)

lemma integrable_mul_compact {f g : E → ℝ} (hf : Continuous f) (hg : Continuous g)
    (hc : HasCompactSupport g) : Integrable fun x => f x * g x :=
  (hf.mul hg).integrable_of_hasCompactSupport hc.mul_left

/-- The Laplacian as a sum of second partial derivatives. -/
lemma laplacian_eq_sum {φ : E → ℝ} (hφ : ContDiff ℝ 2 φ) (x : E) :
    (Δ φ) x = ∑ i, fderiv ℝ (fun y => fderiv ℝ φ y (stdOrthonormalBasis ℝ E i)) x
      (stdOrthonormalBasis ℝ E i) := by
  rw [laplacian_eq_iteratedFDeriv_stdOrthonormalBasis]
  refine Finset.sum_congr rfl fun i _ => ?_
  have h2 : DifferentiableAt ℝ (fderiv ℝ φ) x :=
    ((hφ.fderiv_right (m := 1) (by norm_num)).differentiable (by simp)) x
  rw [iteratedFDeriv_two_apply, fderiv_clm_apply h2 (by fun_prop)]
  simp

lemma contDiff_partial {φ : E → ℝ} (hφ : ContDiff ℝ 2 φ) (v : E) :
    ContDiff ℝ 1 fun y => fderiv ℝ φ y v :=
  (hφ.fderiv_right (m := 1) (by norm_num)).clm_apply contDiff_const

lemma continuous_laplacian {φ : E → ℝ} (hφ : ContDiff ℝ 2 φ) : Continuous (Δ φ) := by
  rw [funext (laplacian_eq_sum hφ)]
  refine continuous_finsetSum _ fun i _ => ?_
  exact ((contDiff_partial hφ _).continuous_fderiv (by simp)).clm_apply continuous_const

lemma hasCompactSupport_laplacian {φ : E → ℝ} (hc : HasCompactSupport φ) :
    HasCompactSupport (Δ φ) := by
  refine hc.mono' fun x hx => ?_
  by_contra h
  apply hx
  have h1 : φ =ᶠ[𝓝 x] fun _ => 0 := notMem_tsupport_iff_eventuallyEq.1 h
  rw [(laplacian_congr_nhds h1).eq_of_nhds]
  simp

/-- Two integrations by parts against the regularised solution. -/
lemma integral_reg_mul_laplacian {ε : ℝ} (hε : 0 < ε) {φ : E → ℝ} (hφ : ContDiff ℝ 2 φ)
    (hc : HasCompactSupport φ) :
    ∫ x, reg ε x * (Δ φ) x = ∫ x, kern ε x * φ x := by
  set b := stdOrthonormalBasis ℝ E
  have hreg : ∀ x v : E, fderiv ℝ (reg ε) x v = dens ε x * inner ℝ x v := fun x v => by
    rw [(hasFDerivAt_reg hε x).fderiv]; simp
  have hDf : ∀ v x : E, HasFDerivAt (fun y : E => dens ε y * inner ℝ y v)
      (dens ε x • (innerSL ℝ v) + inner ℝ x v • ((-(finrank ℝ E : ℝ) *
      (‖x‖ ^ 2 + ε ^ 2) ^ (-(finrank ℝ E : ℝ) / 2 - 1)) • innerSL ℝ x)) x := fun v x => by
    have h1 : HasFDerivAt (fun y : E => (inner ℝ y v : ℝ)) (innerSL ℝ v) x := by
      have := (innerSL ℝ v).hasFDerivAt (x := x)
      refine this.congr_of_eventuallyEq (Eventually.of_forall fun y => ?_)
      simp [real_inner_comm]
    exact (hasFDerivAt_dens hε x).mul h1
  have hcd : ∀ v : E, HasCompactSupport fun y => fderiv ℝ φ y v := fun v => by
    refine hc.mono' fun x hx => ?_
    by_contra h
    apply hx
    have h1 : φ =ᶠ[𝓝 x] fun _ => 0 := notMem_tsupport_iff_eventuallyEq.1 h
    simp [h1.fderiv_eq]
  have cφ := hφ.continuous
  have cd : ∀ v : E, Continuous fun y => fderiv ℝ φ y v := fun v => (contDiff_partial hφ v).continuous
  have cdd : ∀ v : E, Continuous fun y => fderiv ℝ (fun z => fderiv ℝ φ z v) y v := fun v =>
    ((contDiff_partial hφ v).continuous_fderiv (by simp)).clm_apply continuous_const
  have hcdd : ∀ v : E, HasCompactSupport fun y => fderiv ℝ (fun z => fderiv ℝ φ z v) y v := fun v =>
    ((hcd v).fderiv ℝ).comp_left (g := fun L : E →L[ℝ] ℝ => L v) (by simp)
  have cdens := continuous_dens (E := E) hε
  have creg := continuous_reg (E := E) hε
  have cpow := continuous_pow (E := E) hε (-(finrank ℝ E : ℝ) / 2 - 1)
  have step : ∀ v : E, ∫ x, reg ε x * fderiv ℝ (fun y => fderiv ℝ φ y v) x v =
      ∫ x, (dens ε x * inner ℝ v v + inner ℝ x v * ((-(finrank ℝ E : ℝ) *
      (‖x‖ ^ 2 + ε ^ 2) ^ (-(finrank ℝ E : ℝ) / 2 - 1)) * inner ℝ x v)) * φ x := by
    intro v
    rw [integral_mul_fderiv_eq_neg_fderiv_mul_of_integrable]
    · simp only [hreg]
      rw [integral_mul_fderiv_eq_neg_fderiv_mul_of_integrable, neg_neg]
      · refine integral_congr_ae (ae_of_all _ fun x => ?_)
        simp only [(hDf v x).fderiv]
        simp
      · simp only [fun x => (hDf v x).fderiv]
        refine integrable_mul_compact ?_ cφ hc
        simp only [add_apply, smul_apply, innerSL_apply_apply,
          smul_eq_mul]
        fun_prop
      · exact integrable_mul_compact (by fun_prop) (cd v) (hcd v)
      · exact integrable_mul_compact (by fun_prop) cφ hc
      · exact fun x _ => (hDf v x).differentiableAt
      · exact fun x _ => (hφ.differentiable (by simp)) x
    · simp only [hreg]
      exact integrable_mul_compact (by fun_prop) (cd v) (hcd v)
    · exact integrable_mul_compact creg (cdd v) (hcdd v)
    · exact integrable_mul_compact creg (cd v) (hcd v)
    · exact fun x _ => (hasFDerivAt_reg hε x).differentiableAt
    · exact fun x _ => ((contDiff_partial hφ v).differentiable (by simp)) x
  simp only [laplacian_eq_sum hφ, Finset.mul_sum]
  rw [integral_finsetSum _ fun i _ => integrable_mul_compact creg (cdd _) (hcdd _)]
  simp only [step]
  rw [← integral_finsetSum _ fun i _ => integrable_mul_compact (by fun_prop) cφ hc]
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  have hp : ∑ i, inner ℝ x (b i) * inner ℝ x (b i) = ‖x‖ ^ 2 := by
    rw [← b.sum_sq_norm_inner_left x]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Real.norm_eq_abs, sq_abs, sq]
  have h1 : 0 < ‖x‖ ^ 2 + ε ^ 2 := by positivity
  have hq : dens ε x = (‖x‖ ^ 2 + ε ^ 2) ^ (-(finrank ℝ E : ℝ) / 2 - 1) * (‖x‖ ^ 2 + ε ^ 2) := by
    rw [dens, ← Real.rpow_add_one h1.ne']; congr 1; ring
  have hn : ∀ i, inner ℝ (b i) (b i) = (1 : ℝ) := fun i => by simp
  simp only
  rw [← Finset.sum_mul]
  congr 1
  calc _ = ∑ i, (dens ε x + (-(finrank ℝ E : ℝ) *
      (‖x‖ ^ 2 + ε ^ 2) ^ (-(finrank ℝ E : ℝ) / 2 - 1)) * (inner ℝ x (b i) * inner ℝ x (b i))) := by
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [hn]; ring
    _ = _ := by
        rw [Finset.sum_add_distrib, ← Finset.mul_sum, hp, Finset.sum_const, Finset.card_univ,
          Fintype.card_fin, nsmul_eq_mul, hq, kern]
        ring

lemma kern_nonneg {ε : ℝ} (x : E) : 0 ≤ kern ε x := by unfold kern; positivity

/-- The total mass of the kernel `d (1 + |x|²) ^ (-d/2 - 1)` is the area of the sphere. -/
lemma integral_kern_one (hd : 1 ≤ finrank ℝ E) :
    Integrable (kern (E := E) 1) ∧ ∫ x : E, kern 1 x = sphereArea E := by
  have : Nontrivial E := Module.nontrivial_of_finrank_pos (R := ℝ) (by omega)
  constructor
  · have := (integrable_rpow_neg_one_add_norm_sq (E := E) (μ := volume)
      (r := finrank ℝ E + 2) (by linarith)).const_mul (finrank ℝ E : ℝ)
    refine this.congr (ae_of_all _ fun x => ?_)
    simp only [kern]
    rw [show -((finrank ℝ E : ℝ) + 2) / 2 = -(finrank ℝ E : ℝ) / 2 - 1 by ring, one_pow, mul_one,
      add_comm (1 : ℝ)]
  set d := finrank ℝ E with hdd
  have hder : ∀ r ∈ Ici (0 : ℝ), HasDerivAt (fun r : ℝ => r ^ d * (r ^ 2 + 1) ^ (-(d : ℝ) / 2))
      (r ^ (d - 1) * (d * (r ^ 2 + 1) ^ (-(d : ℝ) / 2 - 1))) r := by
    intro r _
    have h1 : 0 < r ^ 2 + 1 := by positivity
    have h2 : HasDerivAt (fun r : ℝ => r ^ 2 + 1) (2 * r) r := by
      simpa using (hasDerivAt_pow 2 r).add_const 1
    have h3 := (hasDerivAt_pow d r).mul (h2.rpow_const (p := -(d : ℝ) / 2) (Or.inl h1.ne'))
    refine h3.congr_deriv ?_
    have h4 : (r ^ 2 + 1) ^ (-(d : ℝ) / 2) = (r ^ 2 + 1) ^ (-(d : ℝ) / 2 - 1) * (r ^ 2 + 1) := by
      rw [← Real.rpow_add_one h1.ne']; congr 1; ring
    obtain ⟨n, hn⟩ : ∃ n, d = n + 1 := ⟨d - 1, by omega⟩
    rw [h4, hn]
    simp only [Nat.add_sub_cancel]
    ring
  have hlim : Tendsto (fun r : ℝ => r ^ d * (r ^ 2 + 1) ^ (-(d : ℝ) / 2)) atTop (𝓝 1) := by
    have h1 : Tendsto (fun r : ℝ => 1 - (r ^ 2 + 1)⁻¹) atTop (𝓝 1) := by
      have : Tendsto (fun r : ℝ => r ^ 2 + 1) atTop atTop :=
        tendsto_atTop_add_const_right _ _ (tendsto_pow_atTop two_ne_zero)
      simpa using this.inv_tendsto_atTop.const_sub 1
    have h2 := h1.rpow_const (p := (d : ℝ) / 2) (Or.inl one_ne_zero)
    rw [Real.one_rpow] at h2
    refine h2.congr' ?_
    filter_upwards [eventually_gt_atTop 0] with r hr
    have h3 : 0 < r ^ 2 + 1 := by positivity
    rw [show 1 - (r ^ 2 + 1)⁻¹ = r ^ 2 / (r ^ 2 + 1) by field_simp; ring,
      Real.div_rpow (by positivity) h3.le, neg_div, Real.rpow_neg h3.le, ← Real.rpow_natCast r 2,
      ← Real.rpow_mul hr.le, ← Real.rpow_natCast r d, div_eq_mul_inv]
    congr 2
    push_cast; ring
  have hI := integral_Ioi_of_hasDerivAt_of_nonneg' hder (fun r hr => by
    have : (0 : ℝ) < r := hr
    positivity) hlim
  have h := integral_fun_norm_addHaar (volume : Measure E)
    (fun r : ℝ => d * (r ^ 2 + 1) ^ (-(d : ℝ) / 2 - 1))
  have hk : ∀ x : E, kern 1 x = d * (‖x‖ ^ 2 + 1) ^ (-(d : ℝ) / 2 - 1) := fun x => by
    simp [kern, hdd]
  simp only [hk]
  rw [h, ← hdd]
  simp only [smul_eq_mul, nsmul_eq_mul]
  rw [hI, zero_pow (by omega), zero_mul, sub_zero, mul_one]
  rfl

lemma sphereArea_pos (hd : 1 ≤ finrank ℝ E) : 0 < sphereArea E := by
  have h1 : (0 : ℝ) < finrank ℝ E := by exact_mod_cast hd
  refine mul_pos h1 ?_
  rw [Measure.real, ENNReal.toReal_pos_iff]
  exact ⟨measure_ball_pos _ _ one_pos, measure_ball_lt_top⟩

lemma kern_smul {ε : ℝ} (hε : 0 < ε) (y : E) :
    ε ^ finrank ℝ E * kern ε (ε • y) = kern 1 y := by
  have h1 : 0 < ‖y‖ ^ 2 + 1 := by positivity
  have h2 : (ε ^ 2) ^ (-(finrank ℝ E : ℝ) / 2 - 1) = (ε ^ finrank ℝ E * ε ^ 2)⁻¹ := by
    rw [← Real.rpow_natCast ε 2, ← Real.rpow_mul hε.le, ← Real.rpow_natCast ε (finrank ℝ E),
      ← Real.rpow_add hε, ← Real.rpow_neg hε.le]
    congr 1; push_cast; ring
  rw [kern, kern, norm_smul, Real.norm_of_nonneg hε.le,
    show (ε * ‖y‖) ^ 2 + ε ^ 2 = ε ^ 2 * (‖y‖ ^ 2 + 1) by ring,
    Real.mul_rpow (by positivity) h1.le, h2, one_pow]
  have : ε ^ finrank ℝ E ≠ 0 := by positivity
  field_simp

lemma tendsto_integral_kern (hd : 1 ≤ finrank ℝ E) {φ : E → ℝ} (hφ : Continuous φ)
    (hc : HasCompactSupport φ) :
    Tendsto (fun ε : ℝ => ∫ x, kern ε x * φ x) (𝓝[>] 0) (𝓝 (sphereArea E * φ 0)) := by
  obtain ⟨hi, hm⟩ := integral_kern_one hd
  obtain ⟨C, hC⟩ := hφ.bounded_above_of_compact_support hc
  have h1 : Tendsto (fun ε : ℝ => ∫ y : E, kern 1 y * φ (ε • y)) (𝓝[>] 0)
      (𝓝 (∫ y : E, kern 1 y * φ 0)) := by
    refine tendsto_integral_filter_of_dominated_convergence (fun y => kern 1 y * C) ?_ ?_
      (hi.mul_const C) ?_
    · exact Eventually.of_forall fun ε => hi.1.mul (by fun_prop)
    · refine Eventually.of_forall fun ε => ae_of_all _ fun y => ?_
      rw [norm_mul, Real.norm_of_nonneg (kern_nonneg y)]
      exact mul_le_mul_of_nonneg_left (hC _) (kern_nonneg y)
    · refine ae_of_all _ fun y => Tendsto.const_mul _ ?_
      have : Tendsto (fun ε : ℝ => φ (ε • y)) (𝓝 0) (𝓝 (φ ((0 : ℝ) • y))) :=
        (by fun_prop : Continuous fun ε : ℝ => φ (ε • y)).tendsto 0
      rw [zero_smul] at this
      exact this.mono_left nhdsWithin_le_nhds
  rw [integral_mul_const, hm] at h1
  refine h1.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with ε hε
  have hε : 0 < ε := hε
  have h2 := Measure.integral_comp_smul_of_nonneg (volume : Measure E)
    (fun x => kern ε x * φ x) ε (hR := hε.le)
  have h3 : ε ^ finrank ℝ E ≠ 0 := by positivity
  rw [smul_eq_mul, eq_inv_mul_iff_mul_eq₀ h3, ← integral_const_mul] at h2
  rw [← h2]
  refine integral_congr_ae (ae_of_all _ fun y => ?_)
  simp only [← mul_assoc, kern_smul hε]

lemma prim_eq (hd : 1 ≤ finrank ℝ E) (x : E) :
    prim (finrank ℝ E) (‖x‖ ^ 2) = sphereArea E * newton x := by
  rw [newton_eq, mul_inv_cancel_left₀ (sphereArea_pos hd).ne']

lemma integrable_newton_mul (hd : 1 ≤ finrank ℝ E) {ψ : E → ℝ} (hψ : Continuous ψ)
    (hc : HasCompactSupport ψ) : Integrable fun x => newton x * ψ x :=
  (locallyIntegrable_newton hd).integrable_smul_right_of_hasCompactSupport hψ hc

lemma tendsto_integral_reg (hd : 1 ≤ finrank ℝ E) {ψ : E → ℝ} (hψ : Continuous ψ)
    (hc : HasCompactSupport ψ) :
    Tendsto (fun ε : ℝ => ∫ x, reg ε x * ψ x) (𝓝[>] 0)
      (𝓝 (∫ x, prim (finrank ℝ E) (‖x‖ ^ 2) * ψ x)) := by
  have : Nontrivial E := Module.nontrivial_of_finrank_pos (R := ℝ) (by omega)
  have h0 : ∀ᵐ x : E, x ≠ 0 := compl_mem_ae_iff.2 (measure_singleton 0)
  have hε1 : ∀ᶠ ε : ℝ in 𝓝[>] 0, ε ∈ Ioo (0 : ℝ) 1 := Ioo_mem_nhdsGT one_pos
  refine tendsto_integral_filter_of_dominated_convergence
    (fun x => |prim (finrank ℝ E) (‖x‖ ^ 2) * ψ x| + |reg 1 x * ψ x|) ?_ ?_ ?_ ?_
  · filter_upwards [hε1] with ε hε
    exact ((continuous_reg hε.1).mul hψ).aestronglyMeasurable
  · filter_upwards [hε1] with ε hε
    filter_upwards [h0] with x hx
    have hx2 : 0 < ‖x‖ ^ 2 := by positivity
    have a1 : prim (finrank ℝ E) (‖x‖ ^ 2) ≤ reg ε x :=
      prim_mono _ hx2 (by nlinarith [sq_nonneg ε])
    have a2 : reg ε x ≤ reg 1 x :=
      prim_mono _ (by positivity) (by nlinarith [hε.1, hε.2])
    rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_mul, ← add_mul]
    gcongr
    rw [abs_le]
    constructor
    · linarith [neg_abs_le (prim (finrank ℝ E) (‖x‖ ^ 2)), abs_nonneg (reg 1 x)]
    · linarith [le_abs_self (reg 1 x), abs_nonneg (prim (finrank ℝ E) (‖x‖ ^ 2))]
  · have i1 : Integrable fun x : E => prim (finrank ℝ E) (‖x‖ ^ 2) * ψ x := by
      refine ((integrable_newton_mul hd hψ hc).const_mul (sphereArea E)).congr
        (ae_of_all _ fun x => ?_)
      simp only [prim_eq hd, mul_assoc]
    exact i1.abs.add (integrable_mul_compact (continuous_reg one_pos) hψ hc).abs
  · filter_upwards [h0] with x hx
    have hx2 : 0 < ‖x‖ ^ 2 := by positivity
    refine Tendsto.mul_const _ ?_
    have h1 : Tendsto (fun ε : ℝ => ‖x‖ ^ 2 + ε ^ 2) (𝓝 0) (𝓝 (‖x‖ ^ 2)) := by
      have := (by fun_prop : Continuous fun ε : ℝ => ‖x‖ ^ 2 + ε ^ 2).tendsto 0
      simpa using this
    exact ((hasDerivAt_prim _ hx2).continuousAt.tendsto.comp h1).mono_left nhdsWithin_le_nhds

/-- Entry 130, **the fundamental solution of the Laplacian**, tested against functions: for every
`C²` function `φ` with compact support on a Euclidean space of dimension `d ≥ 1`,
`∫ newton(x) Δφ(x) dx = φ(0)`. -/
theorem integral_newton_mul_laplacian (hd : 1 ≤ finrank ℝ E) {φ : E → ℝ} (hφ : ContDiff ℝ 2 φ)
    (hc : HasCompactSupport φ) : ∫ x, newton x * (Δ φ) x = φ 0 := by
  have h1 := tendsto_integral_reg hd (continuous_laplacian hφ) (hasCompactSupport_laplacian hc)
  have h2 := (tendsto_integral_kern hd hφ.continuous hc).congr' (f₂ := fun ε : ℝ =>
    ∫ x, reg ε x * (Δ φ) x) (by
      filter_upwards [self_mem_nhdsWithin] with ε hε
      exact (integral_reg_mul_laplacian hε hφ hc).symm)
  have h3 := tendsto_nhds_unique h1 h2
  simp only [prim_eq hd, mul_assoc] at h3
  rw [integral_const_mul] at h3
  exact mul_left_cancel₀ (sphereArea_pos hd).ne' h3

/-- The **Laplacian of a distribution** `T` on `E`: `ΔT = ∑ᵢ ∂ᵢ ∂ᵢ T` in an orthonormal basis. -/
noncomputable def distLaplacian (T : 𝓓'((⊤ : Opens E), ℝ)) : 𝓓'((⊤ : Opens E), ℝ) :=
  ∑ i, ∂_{stdOrthonormalBasis ℝ E i} (∂_{stdOrthonormalBasis ℝ E i} T)

/-- `⟨ΔT, φ⟩ = ⟨T, Δφ⟩`, where `Δφ` is a test function that is pointwise the usual Laplacian. -/
lemma distLaplacian_apply (T : 𝓓'((⊤ : Opens E), ℝ)) (φ : 𝓓((⊤ : Opens E), ℝ)) :
    distLaplacian T φ =
      T (∑ i, ∂_{stdOrthonormalBasis ℝ E i} (∂_{stdOrthonormalBasis ℝ E i} φ)) := by
  rw [distLaplacian, map_sum, sum_apply]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Distribution.lineDerivOp_apply_apply, Distribution.lineDerivOp_apply_apply, map_neg,
    lineDerivOp_neg, map_neg, neg_neg]

/-- Entry 130, **the fundamental solution of the Laplacian**: on a Euclidean space `E` of dimension
`d ≥ 1`, `Δ newton = δ₀` in `𝓓'(E)`, where `newton x = log |x| / (2π)` for `d = 2` and
`newton x = -1 / ((d - 2) A_d |x| ^ (d - 2))` otherwise, `A_d` being the area of the unit
sphere. -/
theorem laplacian_newton (hd : 1 ≤ finrank ℝ E) :
    distLaplacian (Distribution.ofFun (⊤ : Opens E) newton volume ⊤) = Distribution.delta 0 := by
  ext φ
  have hφ : ContDiff ℝ 2 φ := φ.contDiff.of_le (by simp)
  rw [distLaplacian_apply, Distribution.ofFun_apply
    ((locallyIntegrable_newton hd).locallyIntegrableOn _), Distribution.delta_apply,
    ← integral_newton_mul_laplacian hd hφ φ.hasCompactSupport]
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  simp only [smul_eq_mul]
  rw [mul_comm, laplacian_eq_sum hφ, sum_apply]
  congr 1

/-! ### The Poisson equation -/

open scoped Convolution

/-- The **Newtonian potential** of `f`: `u(x) = ∫ newton(y) f(x - y) dy`, the convolution of `f`
with the fundamental solution. -/
noncomputable def potential (f : E → ℝ) (x : E) : ℝ := ∫ y, newton y * f (x - y)

lemma potential_eq (f : E → ℝ) :
    potential f = (newton ⋆[ContinuousLinearMap.mul ℝ ℝ, volume] f) := rfl

lemma fderiv_potential (hd : 1 ≤ finrank ℝ E) {f : E → ℝ} (hf : ContDiff ℝ 1 f)
    (hc : HasCompactSupport f) (v : E) :
    (fun x => fderiv ℝ (potential f) x v) = potential fun x => fderiv ℝ f x v := by
  ext x
  rw [potential_eq, (hc.hasFDerivAt_convolution_right (ContinuousLinearMap.mul ℝ ℝ)
    (locallyIntegrable_newton hd) hf x).fderiv, convolution_precompR_apply _
    (locallyIntegrable_newton hd) (hc.fderiv ℝ) (hf.continuous_fderiv (by simp))]
  rfl

/-- Entry 131, **solving the Poisson equation** `Δu = f` on a Euclidean space of dimension `d ≥ 1`:
for every `C²` function `f` with compact support, the Newtonian potential `u = newton * f` is a
`C²` function and `Δu = f`. -/
theorem laplacian_potential (hd : 1 ≤ finrank ℝ E) {f : E → ℝ} (hf : ContDiff ℝ 2 f)
    (hc : HasCompactSupport f) : ContDiff ℝ 2 (potential f) ∧ Δ (potential f) = f := by
  have h2 : ContDiff ℝ 2 (potential f) :=
    hc.contDiff_convolution_right (n := 2) (ContinuousLinearMap.mul ℝ ℝ)
      (locallyIntegrable_newton hd) hf
  refine ⟨h2, ?_⟩
  ext x
  have hcd : ∀ v : E, HasCompactSupport fun y => fderiv ℝ f y v := fun v =>
    (hc.fderiv ℝ).comp_left (g := fun L : E →L[ℝ] ℝ => L v) (by simp)
  have cdd : ∀ v : E, Continuous fun y => fderiv ℝ (fun z => fderiv ℝ f z v) y v := fun v =>
    ((contDiff_partial hf v).continuous_fderiv (by simp)).clm_apply continuous_const
  have hcdd : ∀ v : E, HasCompactSupport fun y => fderiv ℝ (fun z => fderiv ℝ f z v) y v :=
    fun v => ((hcd v).fderiv ℝ).comp_left (g := fun L : E →L[ℝ] ℝ => L v) (by simp)
  have hsub : ContDiff ℝ 2 fun y : E => f (x - y) := hf.comp (by fun_prop)
  have hsubc : HasCompactSupport fun y : E => f (x - y) :=
    hc.comp_homeomorph (Homeomorph.subLeft x)
  have hder : ∀ {g : E → ℝ}, ContDiff ℝ 1 g → ∀ y v : E,
      fderiv ℝ (fun y => g (x - y)) y v = -fderiv ℝ g (x - y) v := fun {g} hg y v => by
    have h1 : HasFDerivAt (fun y : E => x - y) (-ContinuousLinearMap.id ℝ E) y :=
      (hasFDerivAt_id y).const_sub x
    have := (((hg.differentiable (by simp)) (x - y)).hasFDerivAt).comp y h1
    change fderiv ℝ (g ∘ fun y => x - y) y v = _
    rw [this.fderiv]; simp
  have key := integral_newton_mul_laplacian hd hsub hsubc
  rw [sub_zero] at key
  rw [laplacian_eq_sum h2, ← key]
  have e1 : ∀ v : E, fderiv ℝ (fun y => fderiv ℝ (potential f) y v) x v =
      potential (fun y => fderiv ℝ (fun z => fderiv ℝ f z v) y v) x := fun v => by
    rw [fderiv_potential hd (hf.of_le (by norm_num)) hc]
    exact congrFun (fderiv_potential hd (contDiff_partial hf v) (hcd v) v) x
  simp only [e1]
  have hi : ∀ v : E, Integrable fun y : E =>
      newton y * fderiv ℝ (fun z => fderiv ℝ f z v) (x - y) v := fun v =>
    integrable_newton_mul hd ((cdd v).comp (by fun_prop))
      ((hcdd v).comp_homeomorph (Homeomorph.subLeft x))
  simp only [potential]
  rw [← integral_finsetSum _ fun i _ => hi _]
  refine integral_congr_ae (ae_of_all _ fun y => ?_)
  simp only
  rw [laplacian_eq_sum hsub, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  congr 1
  simp only [hder (hf.of_le (by norm_num))]
  rw [fderiv_fun_neg, neg_apply, hder (contDiff_partial hf _), neg_neg]

end Undergrad.Laplace
