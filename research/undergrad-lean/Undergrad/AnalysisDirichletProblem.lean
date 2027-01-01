import Mathlib
import Undergrad.AnalysisDirichlet

/-!
# The Dirichlet problem `-u'' + c u = f`, `u(0) = u(1) = 0` (entry 71)
-/

open MeasureTheory Filter Topology Set InnerProductSpace
open scoped ENNReal ContDiff

namespace Undergrad.Dirichlet

variable {c f : ℝ → ℝ} {C : ℝ}

/-- Entry 71. Weak solutions of `-u'' + c u = f` on `(0, 1)`, `u(0) = u(1) = 0`: elements `U = (u, u')` of
`H^1_0(0, 1)` such that `∫ u' φ' + ∫ c u φ = ∫ f φ` for every test function `φ`. -/
def IsWeakSolution (c f : ℝ → ℝ) (U : Y) : Prop :=
  U ∈ H01 ∧ ∀ φ, IsTest φ →
    (∫ x, U.snd x * deriv φ x ∂μ01) + ∫ x, c x * U.fst x * φ x ∂μ01 = ∫ x, f x * φ x ∂μ01

/-- Entry 71. Classical solutions of the Dirichlet problem: `u` is `C^2` on `[0, 1]`,
`-u'' + c u = f` on `(0, 1)` and `u(0) = u(1) = 0`. -/
def IsClassicalSolution (c f u : ℝ → ℝ) : Prop :=
  ContDiffOn ℝ 2 u (Icc 0 1) ∧ u 0 = 0 ∧ u 1 = 0 ∧
    ∀ x ∈ Ioo (0 : ℝ) 1, -deriv (deriv u) x + c x * u x = f x

theorem memLp_mul (hc : AEStronglyMeasurable c μ01) (hC : ∀ᵐ x ∂μ01, |c x| ≤ C) (u : L2) :
    MemLp (fun x ↦ c x * u x) 2 μ01 := by
  refine (Lp.memLp u).of_le_mul (c := C) (hc.mul (Lp.aestronglyMeasurable u)) ?_
  filter_upwards [hC] with x hx
  rw [norm_mul]
  exact mul_le_mul_of_nonneg_right hx (norm_nonneg _)

/-- Multiplication by a bounded function on `L²(0, 1)`. -/
noncomputable def mulL (hc : AEStronglyMeasurable c μ01) (hC : ∀ᵐ x ∂μ01, |c x| ≤ C) : L2 →L[ℝ] L2 :=
  LinearMap.mkContinuous
    { toFun := fun u ↦ (memLp_mul hc hC u).toLp _
      map_add' := fun u v ↦ by
        rw [← MemLp.toLp_add]
        refine MemLp.toLp_congr _ _ ?_
        filter_upwards [Lp.coeFn_add u v] with x hx
        change c x * (u + v : L2) x = c x * u x + c x * v x
        rw [hx, Pi.add_apply, mul_add]
      map_smul' := fun a u ↦ by
        rw [← MemLp.toLp_const_smul]
        refine MemLp.toLp_congr _ _ ?_
        filter_upwards [Lp.coeFn_smul a u] with x hx
        change c x * (a • u : L2) x = a * (c x * u x)
        rw [hx, Pi.smul_apply, smul_eq_mul]; ring }
    C fun u ↦ by
      refine Lp.norm_le_mul_norm_of_ae_le_mul ?_
      filter_upwards [(memLp_mul hc hC u).coeFn_toLp, hC] with x h1 h2
      change ‖(memLp_mul hc hC u).toLp _ x‖ ≤ _
      rw [h1, norm_mul]
      exact mul_le_mul_of_nonneg_right h2 (norm_nonneg _)

theorem mulL_ae (hc : AEStronglyMeasurable c μ01) (hC : ∀ᵐ x ∂μ01, |c x| ≤ C) (u : L2) :
    mulL hc hC u =ᵐ[μ01] fun x ↦ c x * u x := (memLp_mul hc hC u).coeFn_toLp

/-- The operator `(u, v) ↦ (c u, v)` of `L² × L²`. -/
noncomputable def opT (hc : AEStronglyMeasurable c μ01) (hC : ∀ᵐ x ∂μ01, |c x| ≤ C) : Y →L[ℝ] Y :=
  ((WithLp.prodContinuousLinearEquiv 2 ℝ L2 L2).symm : (L2 × L2) →L[ℝ] Y).comp
    (((mulL hc hC).comp (WithLp.fstL 2 ℝ L2 L2)).prod (WithLp.sndL 2 ℝ L2 L2))

theorem inner_opT (hc : AEStronglyMeasurable c μ01) (hC : ∀ᵐ x ∂μ01, |c x| ≤ C) (U W : Y) :
    ⟪opT hc hC U, W⟫_ℝ = (∫ x, c x * U.fst x * W.fst x ∂μ01) + ∫ x, U.snd x * W.snd x ∂μ01 := by
  change ⟪mulL hc hC U.fst, W.fst⟫_ℝ + ⟪U.snd, W.snd⟫_ℝ = _
  rw [inner_L2, inner_L2]
  congr 1
  refine integral_congr_ae ?_
  filter_upwards [mulL_ae hc hC U.fst] with x hx
  rw [hx]

/-- The vector `(f, 0)` of `L² × L²`. -/
noncomputable def rhs (hf : MemLp f 2 μ01) : Y := WithLp.toLp 2 (hf.toLp f, 0)

theorem inner_rhs (hf : MemLp f 2 μ01) (W : Y) :
    ⟪rhs hf, W⟫_ℝ = ∫ x, f x * W.fst x ∂μ01 := by
  change ⟪hf.toLp f, W.fst⟫_ℝ + ⟪(0 : L2), W.snd⟫_ℝ = _
  rw [inner_zero_left, add_zero, inner_L2]
  refine integral_congr_ae ?_
  filter_upwards [hf.coeFn_toLp] with x hx
  rw [hx]

/-- The weak formulation with test functions extends to test functions in `H^1_0`:
`∫ u' w' + ∫ c u w = ∫ f w` for all `w ∈ H^1_0(0, 1)`. -/
theorem isWeakSolution_iff (hc : AEStronglyMeasurable c μ01) (hC : ∀ᵐ x ∂μ01, |c x| ≤ C)
    (hf : MemLp f 2 μ01) (U : Y) :
    IsWeakSolution c f U ↔ U ∈ H01 ∧ ∀ W ∈ H01, ⟪opT hc hC U, W⟫_ℝ = ⟪rhs hf, W⟫_ℝ := by
  have key : ∀ W φ, W.fst =ᵐ[μ01] φ → W.snd =ᵐ[μ01] deriv φ →
      (⟪opT hc hC U, W⟫_ℝ = ⟪rhs hf, W⟫_ℝ ↔
        (∫ x, U.snd x * deriv φ x ∂μ01) + ∫ x, c x * U.fst x * φ x ∂μ01 = ∫ x, f x * φ x ∂μ01) := by
    intro W φ h1 h2
    rw [inner_opT, inner_rhs, add_comm]
    have e1 : ∫ x, c x * U.fst x * W.fst x ∂μ01 = ∫ x, c x * U.fst x * φ x ∂μ01 :=
      integral_congr_ae (by filter_upwards [h1] with x hx; rw [hx])
    have e2 : ∫ x, U.snd x * W.snd x ∂μ01 = ∫ x, U.snd x * deriv φ x ∂μ01 :=
      integral_congr_ae (by filter_upwards [h2] with x hx; rw [hx])
    have e3 : ∫ x, f x * W.fst x ∂μ01 = ∫ x, f x * φ x ∂μ01 :=
      integral_congr_ae (by filter_upwards [h1] with x hx; rw [hx])
    rw [e1, e2, e3]
  refine and_congr_right fun _ ↦ ⟨fun h ↦ ?_, fun h φ hφ ↦ ?_⟩
  · let K : Submodule ℝ Y := LinearMap.ker (innerSL ℝ (opT hc hC U - rhs hf) : Y →ₗ[ℝ] ℝ)
    have hmem : ∀ W, W ∈ K ↔ ⟪opT hc hC U, W⟫_ℝ = ⟪rhs hf, W⟫_ℝ := fun W ↦ by
      change ⟪opT hc hC U - rhs hf, W⟫_ℝ = 0 ↔ _
      rw [inner_sub_left, sub_eq_zero]
    have hle : H01 ≤ K := Submodule.topologicalClosure_minimal _ (Submodule.span_le.2 (by
      rintro W ⟨φ, hφ, h1, h2⟩
      exact (hmem W).2 ((key W φ h1 h2).2 (h φ hφ)))) (innerSL ℝ (opT hc hC U - rhs hf)).isClosed_ker
    exact fun W hW ↦ (hmem W).1 (hle hW)
  · have h1 : ofDeriv (hφ.deriv.memLp.toLp _) ∈ H01 :=
      (mem_H01_iff_ofDeriv _).2 (eq_ofDeriv_of_mem_testPairs (testPair_eq hφ).1)
    refine (key (ofDeriv (hφ.deriv.memLp.toLp _)) φ ?_ hφ.deriv.memLp.coeFn_toLp).1 (h _ h1)
    filter_upwards [J_ae (hφ.deriv.memLp.toLp _), ae_μ01 fun x hx ↦ hx] with x h2 hx
    rw [ofDeriv_fst, h2, primitive_congr hφ.deriv.memLp.coeFn_toLp (Ioo_subset_Icc_self hx),
      hφ.primitive_deriv]

/-- The bilinear form `a(u, w) = ∫ u' w' + ∫ c u w` on `H^1_0(0, 1)`. -/
noncomputable def bilin (hc : AEStronglyMeasurable c μ01) (hC : ∀ᵐ x ∂μ01, |c x| ≤ C) :
    H01 →L[ℝ] H01 →L[ℝ] ℝ :=
  LinearMap.mkContinuous₂
    (LinearMap.mk₂ ℝ (fun U W : H01 ↦ ⟪opT hc hC (U : Y), (W : Y)⟫_ℝ)
      (fun U V W ↦ by simp only [Submodule.coe_add, map_add, inner_add_left])
      (fun a U W ↦ by simp only [Submodule.coe_smul, map_smul, real_inner_smul_left, smul_eq_mul])
      (fun U V W ↦ by simp only [Submodule.coe_add, inner_add_right])
      (fun a U W ↦ by simp only [Submodule.coe_smul, real_inner_smul_right, smul_eq_mul]))
    ‖opT hc hC‖ fun U W ↦ (norm_inner_le_norm _ _).trans
      (mul_le_mul_of_nonneg_right ((opT hc hC).le_opNorm _) (norm_nonneg _))

theorem bilin_apply (hc : AEStronglyMeasurable c μ01) (hC : ∀ᵐ x ∂μ01, |c x| ≤ C) (U W : H01) :
    bilin hc hC U W = ⟪opT hc hC (U : Y), (W : Y)⟫_ℝ := rfl

/-- By Poincaré's inequality the bilinear form `a` is coercive on `H^1_0(0, 1)` when `c ≥ 0`. -/
theorem isCoercive_bilin (hc : AEStronglyMeasurable c μ01) (hC : ∀ᵐ x ∂μ01, |c x| ≤ C)
    (h0 : ∀ᵐ x ∂μ01, 0 ≤ c x) : IsCoercive (bilin hc hC) := by
  refine ⟨1 / 2, by norm_num, fun U ↦ ?_⟩
  rw [bilin_apply, inner_opT, mul_assoc, ← pow_two]
  have h1 : 0 ≤ ∫ x, c x * (U : Y).fst x * (U : Y).fst x ∂μ01 := by
    refine integral_nonneg_of_ae ?_
    filter_upwards [h0] with x hx
    rw [mul_assoc]; exact mul_nonneg hx (mul_self_nonneg _)
  have h2 : ∫ x, (U : Y).snd x * (U : Y).snd x ∂μ01 = ‖(U : Y).snd‖ ^ 2 := by
    rw [← inner_L2, real_inner_self_eq_norm_sq]
  have h3 : ‖U‖ ^ 2 = ‖(U : Y).fst‖ ^ 2 + ‖(U : Y).snd‖ ^ 2 := WithLp.prod_norm_sq_eq_of_L2 (U : Y)
  have h4 := pow_le_pow_left₀ (norm_nonneg _) (poincare U.2) 2
  rw [h2, h3]
  linarith

/-- Entry 71. **The Dirichlet problem, weak solutions.** Let `c` be a bounded measurable function with
`c ≥ 0` and let `f ∈ L²(0, 1)`. Then the problem `-u'' + c u = f`, `u(0) = u(1) = 0` has one and only one
weak solution in `H^1_0(0, 1)`. -/
theorem existsUnique_isWeakSolution (hc : AEStronglyMeasurable c μ01) (hC : ∀ᵐ x ∂μ01, |c x| ≤ C)
    (h0 : ∀ᵐ x ∂μ01, 0 ≤ c x) (hf : MemLp f 2 μ01) : ∃! U, IsWeakSolution c f U := by
  have hco := isCoercive_bilin hc hC h0
  let g : H01 := (toDual ℝ H01).symm ((innerSL ℝ (rhs hf)).comp H01.subtypeL)
  have hg : ∀ W : H01, ⟪g, W⟫_ℝ = ⟪rhs hf, (W : Y)⟫_ℝ := fun W ↦ by
    rw [toDual_symm_apply]; rfl
  let U : H01 := hco.continuousLinearEquivOfBilin.symm g
  have hU : ∀ W : H01, bilin hc hC U W = ⟪rhs hf, (W : Y)⟫_ℝ := fun W ↦ by
    rw [← hco.continuousLinearEquivOfBilin_apply, ContinuousLinearEquiv.apply_symm_apply, hg]
  refine ⟨U, (isWeakSolution_iff hc hC hf _).2 ⟨U.2, fun W hW ↦ hU ⟨W, hW⟩⟩, fun V hV ↦ ?_⟩
  obtain ⟨hV1, hV2⟩ := (isWeakSolution_iff hc hC hf _).1 hV
  have h1 : hco.continuousLinearEquivOfBilin ⟨V, hV1⟩ = g := by
    refine ext_inner_right ℝ fun W ↦ ?_
    rw [hco.continuousLinearEquivOfBilin_apply, hg]
    exact hV2 W W.2
  have h2 : (⟨V, hV1⟩ : H01) = U := by
    exact (ContinuousLinearEquiv.eq_symm_apply _).2 h1
  exact congrArg Subtype.val h2

/-- Entry 71. Regularity: if `c` and `f` are continuous on `[0, 1]`, a weak solution is a classical
solution. -/
theorem IsWeakSolution.exists_isClassicalSolution (hc : ContinuousOn c (Icc 0 1))
    (hf : ContinuousOn f (Icc 0 1)) {U : Y} (h : IsWeakSolution c f U) :
    ∃ u, IsClassicalSolution c f u ∧ U.fst =ᵐ[μ01] u ∧ U.snd =ᵐ[μ01] deriv u := by
  obtain ⟨hU, hw⟩ := h
  obtain ⟨hU1, hU2⟩ := (mem_H01_iff U).1 hU
  let u₀ : ℝ → ℝ := fun x ↦ ∫ t in (0 : ℝ)..x, U.snd t
  have hu₀ : ContinuousOn u₀ (Icc 0 1) := continuousOn_primitive (integrable_L2 _)
  let h₀ : ℝ → ℝ := fun x ↦ f x - c x * u₀ x
  have hh₀ : ContinuousOn h₀ (Icc 0 1) := hf.sub (hc.mul hu₀)
  let h : ℝ → ℝ := IccExtend zero_le_one ((Icc (0 : ℝ) 1).domRestrict h₀)
  have hh : Continuous h := (continuousOn_iff_continuous_domRestrict.1 hh₀).Icc_extend'
  have hhe : ∀ x ∈ Icc (0 : ℝ) 1, h x = h₀ x := fun x hx ↦ IccExtend_of_mem _ _ hx
  let G : ℝ → ℝ := fun x ↦ ∫ t in (0 : ℝ)..x, h t
  have hG : ∀ x, HasDerivAt G (h x) x := fun x ↦ (hh.integral_hasStrictDerivAt 0 x).hasDerivAt
  have hGc : Continuous G := continuous_iff_continuousAt.2 fun x ↦ (hG x).continuousAt
  have hGL : MemLp G 2 μ01 := memLp_of_continuousOn hGc.continuousOn
  obtain ⟨K, hK⟩ := ae_const_of_orthogonal (U.snd + hGL.toLp G) fun φ hφ ↦ by
    have hφ' := hφ.deriv.1.continuous
    have hi1 : Integrable (fun x ↦ U.snd x * deriv φ x) μ01 :=
      (Lp.memLp U.snd).integrable_mul hφ.deriv.memLp
    have hi2 : Integrable (fun x ↦ G x * deriv φ x) μ01 := hGL.integrable_mul hφ.deriv.memLp
    have e1 : ∫ x, (U.snd + hGL.toLp G : L2) x * deriv φ x ∂μ01 =
        (∫ x, U.snd x * deriv φ x ∂μ01) + ∫ x, G x * deriv φ x ∂μ01 := by
      rw [← integral_add hi1 hi2]
      refine integral_congr_ae ?_
      filter_upwards [Lp.coeFn_add U.snd (hGL.toLp G), hGL.coeFn_toLp] with x h1 h2
      rw [h1, Pi.add_apply, h2, add_mul]
    have e2 : (∫ x, f x * φ x ∂μ01) - ∫ x, c x * U.fst x * φ x ∂μ01 = ∫ x, h x * φ x ∂μ01 := by
      have hi3 : Integrable (fun x ↦ f x * φ x) μ01 :=
        (memLp_of_continuousOn hf).integrable_mul hφ.memLp
      have hi4 : Integrable (fun x ↦ c x * u₀ x * φ x) μ01 :=
        (memLp_of_continuousOn (hc.mul hu₀)).integrable_mul hφ.memLp
      have e3 : ∫ x, c x * U.fst x * φ x ∂μ01 = ∫ x, c x * u₀ x * φ x ∂μ01 :=
        integral_congr_ae (by filter_upwards [hU1] with x hx; rw [hx])
      rw [e3, ← integral_sub hi3 hi4]
      refine integral_congr_ae (ae_μ01 fun x hx ↦ ?_)
      change _ = h x * φ x
      rw [hhe x (Ioo_subset_Icc_self hx)]
      simp only [h₀]; ring
    have e4 : ∫ x, h x * φ x ∂μ01 = -∫ x, G x * deriv φ x ∂μ01 := by
      rw [integral_μ01, integral_μ01]
      have := intervalIntegral.integral_mul_deriv_eq_deriv_mul (a := (0 : ℝ)) (b := 1)
        (fun x _ ↦ hG x) (fun x _ ↦ hφ.hasDerivAt x) (hh.intervalIntegrable _ _)
        (hφ'.intervalIntegrable _ _)
      rw [this, hφ.eq_zero (x := 0) (by simp), hφ.eq_zero (x := 1) (by simp)]
      ring
    have e5 := hw φ hφ
    rw [e1]
    linarith
  have hsnd : U.snd =ᵐ[μ01] fun x ↦ K - G x := by
    filter_upwards [hK, Lp.coeFn_add U.snd (hGL.toLp G), hGL.coeFn_toLp] with x h1 h2 h3
    rw [h2, Pi.add_apply, h3] at h1
    linarith
  let u : ℝ → ℝ := fun x ↦ ∫ t in (0 : ℝ)..x, (K - G t)
  have hKG : Continuous fun x ↦ K - G x := continuous_const.sub hGc
  have hu : ∀ x, HasDerivAt u (K - G x) x := fun x ↦ (hKG.integral_hasStrictDerivAt 0 x).hasDerivAt
  have hu' : deriv u = fun x ↦ K - G x := funext fun x ↦ (hu x).deriv
  have hu'' : ∀ x, HasDerivAt (deriv u) (-h x) x := fun x ↦ by
    rw [hu']; exact (hG x).const_sub K
  have hue : ∀ x ∈ Icc (0 : ℝ) 1, u₀ x = u x := fun x hx ↦ primitive_congr hsnd hx
  have hC1 : ContDiff ℝ 1 (deriv u) := contDiff_one_iff_deriv.2
    ⟨fun x ↦ (hu'' x).differentiableAt, by
      rw [show deriv (deriv u) = fun x ↦ -h x from funext fun x ↦ (hu'' x).deriv]; exact hh.neg⟩
  have hC2 : ContDiff ℝ 2 u := by
    rw [show (2 : WithTop ℕ∞) = 1 + 1 by norm_num, contDiff_succ_iff_deriv]
    exact ⟨fun x ↦ (hu x).differentiableAt, by simp, hC1⟩
  refine ⟨u, ⟨hC2.contDiffOn, by simp [u], ?_, fun x hx ↦ ?_⟩, ?_, by rw [hu']; exact hsnd⟩
  · rw [← hue 1 (by simp)]; exact hU2
  · have hx' := Ioo_subset_Icc_self hx
    rw [(hu'' x).deriv, hhe x hx', ← hue x hx']
    simp only [h₀]; ring
  · filter_upwards [hU1, ae_μ01 fun x hx ↦ hx] with x h1 hx
    rw [h1]; exact hue x (Ioo_subset_Icc_self hx)

theorem IsClassicalSolution.eqOn (h0 : ∀ x ∈ Ioo (0 : ℝ) 1, 0 ≤ c x) {u₁ u₂ : ℝ → ℝ}
    (h₁ : IsClassicalSolution c f u₁) (h₂ : IsClassicalSolution c f u₂) : EqOn u₁ u₂ (Icc 0 1) := by
  obtain ⟨hc₁, ha₁, hb₁, he₁⟩ := h₁
  obtain ⟨hc₂, ha₂, hb₂, he₂⟩ := h₂
  let w : ℝ → ℝ := fun x ↦ u₁ x - u₂ x
  have hw : ContDiffOn ℝ 2 w (Icc 0 1) := hc₁.sub hc₂
  have hnh : ∀ x ∈ Ioo (0 : ℝ) 1, Icc (0 : ℝ) 1 ∈ 𝓝 x := fun x hx ↦ Icc_mem_nhds hx.1 hx.2
  have hat : ∀ {u : ℝ → ℝ}, ContDiffOn ℝ 2 u (Icc 0 1) → ∀ x ∈ Ioo (0 : ℝ) 1,
      DifferentiableAt ℝ u x ∧ DifferentiableAt ℝ (deriv u) x := fun {u} hu x hx ↦ by
    have h1 : ContDiffAt ℝ 2 u x := hu.contDiffAt (hnh x hx)
    refine ⟨h1.differentiableAt (by simp), ?_⟩
    have h2 : ContDiffAt ℝ 1 (fderiv ℝ u) x := h1.fderiv_right (by norm_num)
    have h3 : ContDiffAt ℝ 1 (fun y ↦ fderiv ℝ u y 1) x := h2.clm_apply contDiffAt_const
    exact h3.differentiableAt one_ne_zero
  have hdw : ∀ x ∈ Ioo (0 : ℝ) 1, deriv w x = deriv u₁ x - deriv u₂ x := fun x hx ↦
    deriv_fun_sub (hat hc₁ x hx).1 (hat hc₂ x hx).1
  have hw2 : ∀ x ∈ Ioo (0 : ℝ) 1, HasDerivAt (deriv w) (c x * w x) x := fun x hx ↦ by
    have h1 := (hat hc₁ x hx).2.hasDerivAt.fun_sub (hat hc₂ x hx).2.hasDerivAt
    have h2 := h1.congr_of_eventuallyEq (f₁ := deriv w)
      (eventually_of_mem (isOpen_Ioo.mem_nhds hx) fun y hy ↦ hdw y hy)
    convert! h2 using 1
    have := he₁ x hx
    have := he₂ x hx
    simp only [w]
    linarith
  let F : ℝ → ℝ := fun x ↦ w x * derivWithin w (Icc 0 1) x
  have hFc : ContinuousOn F (Icc 0 1) := hw.continuousOn.mul
    (hw.continuousOn_derivWithin (uniqueDiffOn_Icc zero_lt_one) (by norm_num))
  have hFd : ∀ x ∈ Ioo (0 : ℝ) 1, HasDerivAt F (deriv w x ^ 2 + c x * w x ^ 2) x := fun x hx ↦ by
    have h1 := (hat hw x hx).1.hasDerivAt.fun_mul (hw2 x hx)
    have h2 := h1.congr_of_eventuallyEq (f₁ := F)
      (eventually_of_mem (isOpen_Ioo.mem_nhds hx) fun y hy ↦ by
        simp only [F]; rw [derivWithin_of_mem_nhds (hnh y hy)])
    convert! h2 using 1
    ring
  have hw0 : w 0 = 0 := by simp [w, ha₁, ha₂]
  have hw1 : w 1 = 0 := by simp [w, hb₁, hb₂]
  have hmono : MonotoneOn F (Icc 0 1) := by
    refine monotoneOn_of_deriv_nonneg (convex_Icc 0 1) hFc (fun x hx ↦ ?_) fun x hx ↦ ?_
    · rw [interior_Icc] at hx
      exact (hFd x hx).differentiableAt.differentiableWithinAt
    · rw [interior_Icc] at hx
      rw [(hFd x hx).deriv]
      have := mul_nonneg (h0 x hx) (sq_nonneg (w x))
      positivity
  have hF0 : ∀ x ∈ Icc (0 : ℝ) 1, F x = 0 := fun x hx ↦ by
    have h1 := hmono (left_mem_Icc.2 zero_le_one) hx hx.1
    have h2 := hmono hx (right_mem_Icc.2 zero_le_one) hx.2
    simp only [F, hw0, hw1, zero_mul] at h1 h2
    exact le_antisymm h2 h1
  have hw' : ∀ x ∈ Ioo (0 : ℝ) 1, deriv w x = 0 := fun x hx ↦ by
    have h1 : HasDerivAt F 0 x := (hasDerivAt_const x (0 : ℝ)).congr_of_eventuallyEq
      (eventually_of_mem (hnh x hx) hF0)
    have h2 := (hFd x hx).unique h1
    have := mul_nonneg (h0 x hx) (sq_nonneg (w x))
    have h3 : deriv w x ^ 2 = 0 := le_antisymm (by linarith) (sq_nonneg _)
    simpa using h3
  have hwm : MonotoneOn w (Icc 0 1) := by
    refine monotoneOn_of_deriv_nonneg (convex_Icc 0 1) hw.continuousOn (fun x hx ↦ ?_) fun x hx ↦ ?_
    · rw [interior_Icc] at hx
      exact (hat hw x hx).1.differentiableWithinAt
    · rw [interior_Icc] at hx
      rw [hw' x hx]
  intro x hx
  have h1 := hwm (left_mem_Icc.2 zero_le_one) hx hx.1
  have h2 := hwm hx (right_mem_Icc.2 zero_le_one) hx.2
  rw [hw0] at h1
  rw [hw1] at h2
  exact sub_eq_zero.1 (le_antisymm h2 h1)

/-- Entry 71. **The Dirichlet problem, classical solutions.** If `c ≥ 0` and `f` are continuous on
`[0, 1]`, the problem `-u'' + c u = f` on `(0, 1)`, `u(0) = u(1) = 0` has a solution `u` of class `C^2` on
`[0, 1]`, and two solutions coincide on `[0, 1]`. -/
theorem exists_isClassicalSolution (hc : ContinuousOn c (Icc 0 1)) (h0 : ∀ x ∈ Icc (0 : ℝ) 1, 0 ≤ c x)
    (hf : ContinuousOn f (Icc 0 1)) :
    ∃ u, IsClassicalSolution c f u ∧ ∀ v, IsClassicalSolution c f v → EqOn v u (Icc 0 1) := by
  obtain ⟨C, hC⟩ := isCompact_Icc.exists_bound_of_continuousOn hc
  obtain ⟨U, hU, -⟩ := existsUnique_isWeakSolution (c := c) (f := f) (C := C)
    ((hc.mono Ioo_subset_Icc_self).aestronglyMeasurable measurableSet_Ioo)
    (ae_μ01 fun x hx ↦ hC x (Ioo_subset_Icc_self hx))
    (ae_μ01 fun x hx ↦ h0 x (Ioo_subset_Icc_self hx)) (memLp_of_continuousOn hf)
  obtain ⟨u, hu, -⟩ := hU.exists_isClassicalSolution hc hf
  exact ⟨u, hu, fun v hv ↦ hv.eqOn (fun x hx ↦ h0 x (Ioo_subset_Icc_self hx)) hu⟩

end Undergrad.Dirichlet
