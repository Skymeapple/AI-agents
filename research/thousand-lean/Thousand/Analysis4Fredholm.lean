import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Function.AEEqOfIntegral
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Thousand.Analysis2AnalyticFredholm

/-! # Fredholm's theorem -/

open MeasureTheory Filter Topology Set
open scoped InnerProductSpace ComplexConjugate

namespace Thousand.FredholmTheorem

variable {𝕜 : Type*} [RCLike 𝕜]

section Abstract

variable {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace 𝕜 E] [CompleteSpace E]
  [NormedAddCommGroup F] [InnerProductSpace 𝕜 F] [CompleteSpace F]

/-- An operator with closed range: `A x = b` is solvable if and only if `b` is orthogonal to the kernel of the adjoint. -/
theorem solvable_iff_of_isClosed (A : E →L[𝕜] F) (hA : IsClosed (A.range : Set F)) (b : F) :
    (∃ x, A x = b) ↔ ∀ y, A.adjoint y = 0 → ⟪y, b⟫_𝕜 = 0 := by
  haveI : CompleteSpace A.range := hA.completeSpace_coe
  have h1 : (∃ x, A x = b) ↔ b ∈ A.rangeᗮᗮ := by
    rw [Submodule.orthogonal_orthogonal]; rfl
  rw [h1, A.orthogonal_range, Submodule.mem_orthogonal]
  rfl

/-- Q3984069, **Fredholm's theorem**, for matrices: the system `M x = b` is solvable if and only if `b` is orthogonal to
every solution `y` of the homogeneous adjoint system `M* y = 0`. -/
theorem fredholm_matrix {m n : Type*} [Fintype m] [Fintype n] (M : Matrix m n 𝕜) (b : m → 𝕜) :
    (∃ x, M.mulVec x = b) ↔ ∀ y, M.conjTranspose.mulVec y = 0 → ∑ i, conj (y i) * b i = 0 := by
  classical
  let A := (Matrix.toEuclideanLin M).toContinuousLinearMap
  have hA : A.adjoint = (Matrix.toEuclideanLin M.conjTranspose).toContinuousLinearMap := by
    rw [Matrix.toEuclideanLin_conjTranspose_eq_adjoint, LinearMap.adjoint_toContinuousLinearMap]
  have h := solvable_iff_of_isClosed A (Submodule.closed_of_finiteDimensional _) (WithLp.toLp 2 b)
  have h1 : (∃ x, M.mulVec x = b) ↔ ∃ x, A x = WithLp.toLp 2 b :=
    ⟨fun ⟨x, hx⟩ => ⟨WithLp.toLp 2 x, by rw [← hx]; rfl⟩, fun ⟨x, hx⟩ => ⟨x.ofLp, congrArg WithLp.ofLp hx⟩⟩
  rw [h1, h]
  refine ⟨fun H y hy => ?_, fun H y hy => ?_⟩
  · have := H (WithLp.toLp 2 y) (by rw [hA]; exact congrArg (WithLp.toLp 2) hy)
    simpa [PiLp.inner_apply, mul_comm] using this
  · have := H y.ofLp (by rw [hA] at hy; exact congrArg WithLp.ofLp hy)
    simpa [PiLp.inner_apply, mul_comm] using this

/-- Q3984069, **Fredholm's theorem**, for compact operators: let `K` be a compact operator on a real or complex Hilbert space and
`c ≠ 0`. Then `(c - K) x = f` is solvable if and only if `f` is orthogonal to every solution `y` of the homogeneous adjoint
equation `(conj c - K*) y = 0`; these solutions form a finite-dimensional space. -/
theorem fredholm_compact {K : E →L[𝕜] E} (hK : IsCompactOperator K) {c : 𝕜} (hc : c ≠ 0) (f : E) :
    ((∃ x, c • x - K x = f) ↔ ∀ y, conj c • y - K.adjoint y = 0 → ⟪y, f⟫_𝕜 = 0) ∧
    FiniteDimensional 𝕜 (conj c • (1 : E →L[𝕜] E) - K.adjoint).ker := by
  have hK' : IsCompactOperator (c⁻¹ • K) := hK.smul c⁻¹
  have hF := Thousand.Atkinson.isFredholm_one_sub hK'
  have hcK : c • (1 - c⁻¹ • K) = c • (1 : E →L[𝕜] E) - K := by rw [smul_sub, smul_inv_smul₀ hc]
  have hr : (c • (1 : E →L[𝕜] E) - K).range = (1 - c⁻¹ • K).range := by
    rw [← hcK]; exact LinearMap.range_smul _ _ hc
  have hadj : (c • (1 : E →L[𝕜] E) - K).adjoint = conj c • (1 : E →L[𝕜] E) - K.adjoint := by
    rw [map_sub, map_smulₛₗ]; congr 2; exact ContinuousLinearMap.adjoint_id
  have hcl : IsClosed ((c • (1 : E →L[𝕜] E) - K).range : Set E) := by rw [hr]; exact hF.isClosed_range
  refine ⟨?_, ?_⟩
  · have h := solvable_iff_of_isClosed (c • (1 : E →L[𝕜] E) - K) hcl f
    rw [hadj] at h
    exact h
  · rw [← hadj, ← ContinuousLinearMap.orthogonal_range, hr]
    haveI := hF.finite_coker
    haveI : CompleteSpace (1 - c⁻¹ • K).range := hF.isClosed_range.completeSpace_coe
    exact (Submodule.quotientEquivOfIsCompl _ _ (Submodule.isCompl_orthogonal _)).finiteDimensional

/-- The index of `1 - K` is zero for a compact operator `K`. -/
lemma finrank_ker_eq {K : E →L[𝕜] E} (hK : IsCompactOperator K) :
    Module.finrank 𝕜 (1 - K).ker = Module.finrank 𝕜 (E ⧸ (1 - K).range) := by
  have hF : ∀ t : 𝕜, (1 - t • K).IsFredholm := fun t => Thousand.Atkinson.isFredholm_one_sub (hK.smul t)
  have hc : Continuous fun t : 𝕜 => (1 - t • K).index := by
    refine continuous_iff_continuousAt.2 fun t => ?_
    exact ContinuousAt.comp (f := fun t : 𝕜 => 1 - t • K) (hF t).index_continuousAt
      (continuous_const.sub (continuous_id.smul continuous_const)).continuousAt
  have h1 := (convex_univ (𝕜 := ℝ) (E := 𝕜)).isPreconnected.constant hc.continuousOn (mem_univ (1 : 𝕜)) (mem_univ 0)
  have h2 : (1 - (0 : 𝕜) • K).index = 0 := by
    rw [zero_smul, sub_zero]; exact LinearMap.index_id
  simp only [h2, one_smul] at h1
  exact_mod_cast sub_eq_zero.1 h1

/-- Q3984069, **Fredholm's theorem**, the number of solutions: for a compact operator `K` on a real or complex Hilbert space and `c ≠ 0`
the homogeneous equation `(c - K) x = 0` and the homogeneous adjoint equation `(conj c - K*) y = 0` have the same finite number of
linearly independent solutions. -/
theorem same_dimension {K : E →L[𝕜] E} (hK : IsCompactOperator K) {c : 𝕜} (hc : c ≠ 0) :
    FiniteDimensional 𝕜 (c • (1 : E →L[𝕜] E) - K).ker ∧
    Module.finrank 𝕜 (c • (1 : E →L[𝕜] E) - K).ker = Module.finrank 𝕜 (conj c • (1 : E →L[𝕜] E) - K.adjoint).ker := by
  have hK' : IsCompactOperator (c⁻¹ • K) := hK.smul c⁻¹
  have hF := Thousand.Atkinson.isFredholm_one_sub hK'
  have hcK : c • (1 - c⁻¹ • K) = c • (1 : E →L[𝕜] E) - K := by rw [smul_sub, smul_inv_smul₀ hc]
  have hr : (c • (1 : E →L[𝕜] E) - K).range = (1 - c⁻¹ • K).range := by
    rw [← hcK]; exact LinearMap.range_smul _ _ hc
  have hk : (c • (1 : E →L[𝕜] E) - K).ker = (1 - c⁻¹ • K).ker := by
    rw [← hcK]; exact LinearMap.ker_smul _ _ hc
  have hadj : (c • (1 : E →L[𝕜] E) - K).adjoint = conj c • (1 : E →L[𝕜] E) - K.adjoint := by
    rw [map_sub, map_smulₛₗ]; congr 2; exact ContinuousLinearMap.adjoint_id
  have : CompleteSpace (1 - c⁻¹ • K).range := hF.isClosed_range.completeSpace_coe
  refine ⟨by rw [hk]; exact hF.finite_ker, ?_⟩
  rw [← hadj, ← ContinuousLinearMap.orthogonal_range, hr, hk, finrank_ker_eq hK']
  exact (Submodule.quotientEquivOfIsCompl _ _ (Submodule.isCompl_orthogonal _)).finrank_eq

end Abstract

section Kernel

variable {α : Type*} [MeasurableSpace α] {μ : Measure α}

lemma norm_sq_eq (F : Lp 𝕜 2 μ) : ‖F‖ ^ 2 = ∫ x, ‖F x‖ ^ 2 ∂μ := by
  have h : ((‖F‖ ^ 2 : ℝ) : 𝕜) = ((∫ x, ‖F x‖ ^ 2 ∂μ : ℝ) : 𝕜) := by
    rw [RCLike.ofReal_pow, ← inner_self_eq_norm_sq_to_K (𝕜 := 𝕜), L2.inner_def, ← integral_ofReal]
    refine integral_congr_ae (.of_forall fun x => ?_)
    simp only [inner_self_eq_norm_sq_to_K, RCLike.ofReal_pow]
  exact_mod_cast h

/-- The Cauchy-Schwarz inequality for square integrable functions. -/
lemma cauchy_schwarz {k f : α → 𝕜} (hk : MemLp k 2 μ) (hf : MemLp f 2 μ) :
    ‖∫ x, k x * f x ∂μ‖ ^ 2 ≤ (∫ x, ‖k x‖ ^ 2 ∂μ) * ∫ x, ‖f x‖ ^ 2 ∂μ := by
  have h1 : ⟪hk.star.toLp _, hf.toLp f⟫_𝕜 = ∫ x, k x * f x ∂μ := by
    rw [L2.inner_def]
    refine integral_congr_ae ?_
    filter_upwards [hk.star.coeFn_toLp, hf.coeFn_toLp] with x h1 h2
    rw [h1, h2]; simp [mul_comm]
  have h2 : ‖hk.star.toLp _‖ ^ 2 = ∫ x, ‖k x‖ ^ 2 ∂μ := by
    rw [norm_sq_eq]
    refine integral_congr_ae ?_
    filter_upwards [hk.star.coeFn_toLp] with x h1
    rw [h1]; simp
  have h3 : ‖hf.toLp f‖ ^ 2 = ∫ x, ‖f x‖ ^ 2 ∂μ := by
    rw [norm_sq_eq]
    refine integral_congr_ae ?_
    filter_upwards [hf.coeFn_toLp] with x h1
    rw [h1]
  rw [← h1, ← h2, ← h3, ← mul_pow]
  gcongr
  exact norm_inner_le_norm _ _

variable [SigmaFinite μ] {K : α × α → 𝕜}

lemma integrable_sq (hK : MemLp K 2 (μ.prod μ)) : Integrable (fun p => ‖K p‖ ^ 2) (μ.prod μ) :=
  (memLp_two_iff_integrable_sq_norm hK.aestronglyMeasurable).1 hK

lemma section_memLp (hK : MemLp K 2 (μ.prod μ)) : ∀ᵐ x ∂μ, MemLp (fun y => K (x, y)) 2 μ := by
  filter_upwards [(integrable_sq hK).prod_right_ae, hK.aestronglyMeasurable.prodMk_left] with x h1 h2
  exact (memLp_two_iff_integrable_sq_norm h2).2 h1

/-- The integral operator with a square integrable kernel maps `L²` to `L²`. -/
lemma memLp_apply (hK : MemLp K 2 (μ.prod μ)) {f : α → 𝕜} (hf : MemLp f 2 μ) :
    MemLp (fun x => ∫ y, K (x, y) * f y ∂μ) 2 μ ∧
      ∫ x, ‖∫ y, K (x, y) * f y ∂μ‖ ^ 2 ∂μ ≤ (∫ p, ‖K p‖ ^ 2 ∂μ.prod μ) * ∫ y, ‖f y‖ ^ 2 ∂μ := by
  have hm : AEStronglyMeasurable (fun x => ∫ y, K (x, y) * f y ∂μ) μ :=
    (hK.aestronglyMeasurable.mul hf.aestronglyMeasurable.comp_snd).integral_prod_right'
  have hb : ∀ᵐ x ∂μ, ‖∫ y, K (x, y) * f y ∂μ‖ ^ 2 ≤ (∫ y, ‖K (x, y)‖ ^ 2 ∂μ) * ∫ y, ‖f y‖ ^ 2 ∂μ := by
    filter_upwards [section_memLp hK] with x hx using cauchy_schwarz hx hf
  have hi := (integrable_sq hK).integral_prod_left.mul_const (∫ y, ‖f y‖ ^ 2 ∂μ)
  have hi' : Integrable (fun x => ‖∫ y, K (x, y) * f y ∂μ‖ ^ 2) μ :=
    hi.mono' (hm.norm.pow 2) (hb.mono fun x hx => by rwa [Real.norm_of_nonneg (by positivity)])
  refine ⟨(memLp_two_iff_integrable_sq_norm hm).2 hi', ?_⟩
  refine (integral_mono_ae hi' hi hb).trans_eq ?_
  rw [integral_mul_const, integral_prod _ (integrable_sq hK)]

lemma ae_integrable_mul (hK : MemLp K 2 (μ.prod μ)) {f : α → 𝕜} (hf : MemLp f 2 μ) :
    ∀ᵐ x ∂μ, Integrable (fun y => K (x, y) * f y) μ := by
  filter_upwards [section_memLp hK] with x hx using hx.integrable_mul hf

lemma ae_section {K' : α × α → 𝕜} (h : K =ᵐ[μ.prod μ] K') (f : α → 𝕜) :
    ∀ᵐ x ∂μ, ∫ y, K (x, y) * f y ∂μ = ∫ y, K' (x, y) * f y ∂μ := by
  filter_upwards [Measure.ae_ae_of_ae_prod h] with x hx
  exact integral_congr_ae (hx.mono fun y hy => by simp only [hy])

/-- The operator `f ↦ ∫ K(·, y) f(y) dμ(y)` on `L²(μ)`, depending linearly and continuously on the kernel `K ∈ L²(μ × μ)`. -/
noncomputable def intOp : Lp 𝕜 2 (μ.prod μ) →L[𝕜] Lp 𝕜 2 μ →L[𝕜] Lp 𝕜 2 μ :=
  LinearMap.mkContinuous₂
    (LinearMap.mk₂ 𝕜 (fun K f => (memLp_apply (Lp.memLp K) (Lp.memLp f)).1.toLp _)
      (fun K K' f => by
        rw [← MemLp.toLp_add]
        refine MemLp.toLp_congr _ _ ?_
        filter_upwards [ae_section (Lp.coeFn_add K K') f, ae_integrable_mul (Lp.memLp K) (Lp.memLp f),
          ae_integrable_mul (Lp.memLp K') (Lp.memLp f)] with x h1 h2 h3
        rw [h1, Pi.add_apply, ← integral_add h2 h3]
        simp only [Pi.add_apply, add_mul])
      (fun c K f => by
        rw [← MemLp.toLp_const_smul]
        refine MemLp.toLp_congr _ _ ?_
        filter_upwards [ae_section (Lp.coeFn_smul c K) f] with x h1
        rw [h1, Pi.smul_apply, smul_eq_mul, ← integral_const_mul]
        simp only [Pi.smul_apply, smul_eq_mul, mul_assoc])
      (fun K f f' => by
        rw [← MemLp.toLp_add]
        refine MemLp.toLp_congr _ _ ?_
        filter_upwards [ae_integrable_mul (Lp.memLp K) (Lp.memLp f),
          ae_integrable_mul (Lp.memLp K) (Lp.memLp f')] with x h2 h3
        rw [Pi.add_apply, ← integral_add h2 h3]
        refine integral_congr_ae ((Lp.coeFn_add f f').mono fun y hy => ?_)
        simp only [hy, Pi.add_apply, mul_add])
      (fun c K f => by
        rw [← MemLp.toLp_const_smul]
        refine MemLp.toLp_congr _ _ (.of_forall fun x => ?_)
        rw [Pi.smul_apply, smul_eq_mul, ← integral_const_mul]
        refine integral_congr_ae ((Lp.coeFn_smul c f).mono fun y hy => ?_)
        simp only [hy, Pi.smul_apply, smul_eq_mul]; ring)) 1 fun K f => by
    rw [LinearMap.mk₂_apply, one_mul]
    refine le_of_sq_le_sq ?_ (by positivity)
    rw [mul_pow, norm_sq_eq, norm_sq_eq K, norm_sq_eq f]
    refine (integral_congr_ae ?_).trans_le (memLp_apply (Lp.memLp K) (Lp.memLp f)).2
    filter_upwards [(memLp_apply (Lp.memLp K) (Lp.memLp f)).1.coeFn_toLp] with x hx
    rw [hx]

lemma intOp_apply (K : Lp 𝕜 2 (μ.prod μ)) (f : Lp 𝕜 2 μ) :
    intOp K f =ᵐ[μ] fun x => ∫ y, K (x, y) * f y ∂μ :=
  (memLp_apply (Lp.memLp K) (Lp.memLp f)).1.coeFn_toLp

lemma memLp_tensor {g f : α → 𝕜} (hg : MemLp g 2 μ) (hf : MemLp f 2 μ) :
    MemLp (fun p : α × α => g p.1 * f p.2) 2 (μ.prod μ) := by
  refine (memLp_two_iff_integrable_sq_norm (hg.aestronglyMeasurable.comp_fst.mul hf.aestronglyMeasurable.comp_snd)).2 ?_
  refine (((memLp_two_iff_integrable_sq_norm hg.aestronglyMeasurable).1 hg).mul_prod
    ((memLp_two_iff_integrable_sq_norm hf.aestronglyMeasurable).1 hf)).congr (.of_forall fun p => ?_)
  simp only [Pi.mul_apply, norm_mul, mul_pow]

/-- Fubini's theorem for the sesquilinear form of an integral operator. -/
lemma integrable_form (hK : MemLp K 2 (μ.prod μ)) {g f : α → 𝕜} (hg : MemLp g 2 μ) (hf : MemLp f 2 μ) :
    Integrable (fun p : α × α => conj (g p.1) * (K p * f p.2)) (μ.prod μ) := by
  refine ((memLp_tensor hg.star hf).integrable_mul hK).congr (.of_forall fun p => ?_)
  simp only [Pi.mul_apply, Pi.star_apply, RCLike.star_def]; ring

lemma inner_intOp (K : Lp 𝕜 2 (μ.prod μ)) (g f : Lp 𝕜 2 μ) :
    ⟪g, intOp K f⟫_𝕜 = ∫ p, conj (g p.1) * (K p * f p.2) ∂μ.prod μ := by
  rw [integral_prod _ (integrable_form (Lp.memLp K) (Lp.memLp g) (Lp.memLp f)), L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [intOp_apply K f] with x hx
  rw [hx, RCLike.inner_apply, mul_comm, ← integral_const_mul]

/-- A square integrable function whose integrals over rectangles of finite measure vanish is zero. -/
lemma eq_zero_of_rectangles (K : Lp 𝕜 2 (μ.prod μ))
    (h : ∀ A B, MeasurableSet A → MeasurableSet B → μ A < ⊤ → μ B < ⊤ → ∫ p in A ×ˢ B, K p ∂μ.prod μ = 0) :
    K = 0 := by
  let S := spanningSets μ
  have hS : ∀ n, MeasurableSet (S n) := measurableSet_spanningSets μ
  have hμS : ∀ n, μ (S n) < ⊤ := measure_spanningSets_lt_top μ
  have key : ∀ n, K =ᵐ[(μ.prod μ).restrict (S n ×ˢ S n)] 0 := fun n => by
    have hfin : (μ.prod μ) (S n ×ˢ S n) < ⊤ := by
      rw [Measure.prod_prod]; exact ENNReal.mul_lt_top (hμS n) (hμS n)
    haveI : IsFiniteMeasure ((μ.prod μ).restrict (S n ×ˢ S n)) := ⟨by rwa [Measure.restrict_apply_univ]⟩
    have hint : Integrable K ((μ.prod μ).restrict (S n ×ˢ S n)) :=
      ((Lp.memLp K).restrict _).integrable one_le_two
    refine Integrable.ae_eq_zero_of_forall_setIntegral_eq_zero hint fun s hs _ => ?_
    induction s, hs using MeasurableSpace.induction_on_inter generateFrom_prod.symm isPiSystem_prod with
    | empty => simp
    | basic t ht =>
      obtain ⟨A, hA, B, hB, rfl⟩ := ht
      rw [Measure.restrict_restrict (hA.prod hB), prod_inter_prod]
      exact h _ _ (hA.inter (hS n)) (hB.inter (hS n)) ((measure_mono inter_subset_right).trans_lt (hμS n))
        ((measure_mono inter_subset_right).trans_lt (hμS n))
    | compl t ht ih =>
      have h1 := integral_add_compl ht hint
      have h2 : ∫ p in S n ×ˢ S n, K p ∂μ.prod μ = 0 := h _ _ (hS n) (hS n) (hμS n) (hμS n)
      rw [ih (measure_lt_top _ _), zero_add, h2] at h1
      exact h1
    | iUnion f hd hm ih =>
      rw [integral_iUnion hm hd hint.integrableOn]
      simp [fun i => ih i (measure_lt_top _ _)]
  refine Lp.ext ?_
  have hcov : (⋃ n, S n ×ˢ S n) = univ := by
    refine eq_univ_of_forall fun p => mem_iUnion.2 ?_
    have h1 := iUnion_spanningSets μ
    obtain ⟨m, hm⟩ := mem_iUnion.1 (h1.symm ▸ mem_univ p.1)
    obtain ⟨n, hn⟩ := mem_iUnion.1 (h1.symm ▸ mem_univ p.2)
    exact ⟨max m n, monotone_spanningSets μ (le_max_left m n) hm, monotone_spanningSets μ (le_max_right m n) hn⟩
  have := (ae_restrict_iUnion_iff (μ := μ.prod μ) (fun n => S n ×ˢ S n) fun p => K p = 0).2 key
  rw [hcov, Measure.restrict_univ] at this
  exact EventuallyEq.trans this (Lp.coeFn_zero 𝕜 2 (μ.prod μ)).symm

/-- An integral operator with a square integrable kernel is compact. -/
theorem isCompactOperator_intOp (K : Lp 𝕜 2 (μ.prod μ)) : IsCompactOperator (intOp K) := by
  let C : Submodule 𝕜 (Lp 𝕜 2 (μ.prod μ)) := (compactOperator (RingHom.id 𝕜) (Lp 𝕜 2 μ) (Lp 𝕜 2 μ)).comap intOp.toLinearMap
  have hC : IsClosed (C : Set (Lp 𝕜 2 (μ.prod μ))) :=
    (isClosed_setOfPred_isCompactOperator (σ₁₂ := RingHom.id 𝕜) (M₁ := Lp 𝕜 2 μ) (M₂ := Lp 𝕜 2 μ)).preimage intOp.continuous
  haveI : CompleteSpace C := hC.completeSpace_coe
  suffices h : C = ⊤ by
    have : K ∈ C := h ▸ Submodule.mem_top
    exact this
  rw [← Submodule.orthogonal_eq_bot_iff, eq_bot_iff]
  intro L hL
  rw [Submodule.mem_bot]
  refine eq_zero_of_rectangles L fun A B hA hB hμA hμB => ?_
  have h1 : MemLp (A.indicator fun _ => (1 : 𝕜)) 2 μ := memLp_indicator_const 2 hA.nullMeasurableSet 1 (.inr hμA.ne)
  have h2 : MemLp (B.indicator fun _ => (1 : 𝕜)) 2 μ := memLp_indicator_const 2 hB.nullMeasurableSet 1 (.inr hμB.ne)
  let T := (memLp_tensor h1 h2).toLp _
  have hT : T ∈ C := by
    -- the operator with this kernel has rank at most one
    change IsCompactOperator (intOp T)
    have : intOp T = (ContinuousLinearMap.toSpanSingleton 𝕜 (h1.toLp _)).comp (innerSL 𝕜 (h2.toLp _)) := by
      refine ContinuousLinearMap.ext fun f => Lp.ext ?_
      have h3 : ⟪h2.toLp _, f⟫_𝕜 = ∫ y, B.indicator (fun _ => (1 : 𝕜)) y * f y ∂μ := by
        rw [L2.inner_def]
        refine integral_congr_ae ?_
        filter_upwards [h2.coeFn_toLp] with y hy
        rw [hy, RCLike.inner_apply]
        by_cases hyB : y ∈ B <;> simp [hyB]
      change _ =ᵐ[μ] ⇑(⟪h2.toLp _, f⟫_𝕜 • h1.toLp _)
      filter_upwards [intOp_apply T f, ae_section (memLp_tensor h1 h2).coeFn_toLp f, h1.coeFn_toLp,
        Lp.coeFn_smul ⟪h2.toLp _, f⟫_𝕜 (h1.toLp _)] with x e1 e2 e3 e4
      rw [e1, e2, e4, Pi.smul_apply, e3, h3, smul_eq_mul, mul_comm, ← integral_const_mul]
      simp only [mul_assoc]
    rw [this]
    exact (isCompactOperator_of_locallyCompactSpace_rng (ContinuousLinearMap.toSpanSingleton 𝕜 (h1.toLp _))).comp_clm _
  have h3 := (Submodule.mem_orthogonal _ _).1 hL T hT
  rw [L2.inner_def] at h3
  rw [← integral_indicator (hA.prod hB), ← h3]
  refine integral_congr_ae ?_
  filter_upwards [(memLp_tensor h1 h2).coeFn_toLp] with p hp
  rw [hp, RCLike.inner_apply]
  by_cases h4 : p.1 ∈ A <;> by_cases h5 : p.2 ∈ B <;> simp [h4, h5, indicator]

/-- The adjoint of the integral operator with kernel `K(x, y)` is the integral operator with kernel `conj K(y, x)`. -/
lemma adjoint_apply (K : Lp 𝕜 2 (μ.prod μ)) (g : Lp 𝕜 2 μ) :
    (intOp K).adjoint g =ᵐ[μ] fun x => ∫ y, conj (K (y, x)) * g y ∂μ := by
  have hK' : MemLp (fun p : α × α => conj (K (p.2, p.1))) 2 (μ.prod μ) :=
    ((Lp.memLp K).comp_measurePreserving Measure.measurePreserving_swap).star
  have h : (intOp K).adjoint g = intOp (hK'.toLp _) g := by
    refine ext_inner_right 𝕜 fun f => ?_
    rw [ContinuousLinearMap.adjoint_inner_left, inner_intOp, ← inner_conj_symm, inner_intOp, ← integral_conj,
      ← integral_prod_swap]
    refine integral_congr_ae ?_
    have h1 := hK'.coeFn_toLp
    filter_upwards [h1] with p hp
    rw [hp]; simp [Prod.swap]; ring
  rw [h]
  filter_upwards [intOp_apply (hK'.toLp _) g, ae_section hK'.coeFn_toLp g] with x h1 h2
  rw [h1, h2]

/-- Q3984069, **Fredholm's theorem**, for integral equations: let `K(x, y)` be a real or complex kernel that is square integrable
on `α × α` for a σ-finite measure `μ` (for example on `[a, b] × [a, b]` with Lebesgue measure), `c ≠ 0` and `f ∈ L²`. Then the
inhomogeneous equation `c φ(x) - ∫ K(x, y) φ(y) dy = f(x)` has a solution `φ ∈ L²` if and only if `f` is orthogonal to every
solution `ψ ∈ L²` of the homogeneous adjoint equation `conj c ψ(x) - ∫ conj K(y, x) ψ(y) dy = 0`. -/
theorem fredholm_integral (hK : MemLp K 2 (μ.prod μ)) {c : 𝕜} (hc : c ≠ 0) {f : α → 𝕜} (hf : MemLp f 2 μ) :
    (∃ φ, MemLp φ 2 μ ∧ ∀ᵐ x ∂μ, c * φ x - ∫ y, K (x, y) * φ y ∂μ = f x) ↔
      ∀ ψ, MemLp ψ 2 μ → (∀ᵐ x ∂μ, conj c * ψ x - ∫ y, conj (K (y, x)) * ψ y ∂μ = 0) →
        ∫ x, conj (ψ x) * f x ∂μ = 0 := by
  have hT := (fredholm_compact (isCompactOperator_intOp (hK.toLp K)) hc (hf.toLp f)).1
  have hcongr : ∀ {φ φ' : α → 𝕜} (k : α → 𝕜), φ =ᵐ[μ] φ' → ∫ y, k y * φ y ∂μ = ∫ y, k y * φ' y ∂μ :=
    fun k h => integral_congr_ae (h.mono fun y hy => by simp only [hy])
  have e1 : (∃ φ, MemLp φ 2 μ ∧ ∀ᵐ x ∂μ, c * φ x - ∫ y, K (x, y) * φ y ∂μ = f x) ↔
      ∃ φ : Lp 𝕜 2 μ, c • φ - intOp (hK.toLp K) φ = hf.toLp f := by
    have h1 : ∀ φ : Lp 𝕜 2 μ, c • φ - intOp (hK.toLp K) φ = hf.toLp f ↔
        ∀ᵐ x ∂μ, c * φ x - ∫ y, K (x, y) * φ y ∂μ = f x := fun φ => by
      have h2 : ⇑(c • φ - intOp (hK.toLp K) φ) =ᵐ[μ] fun x => c * φ x - ∫ y, K (x, y) * φ y ∂μ := by
        filter_upwards [Lp.coeFn_sub (c • φ) (intOp (hK.toLp K) φ), Lp.coeFn_smul c φ, intOp_apply (hK.toLp K) φ,
          ae_section hK.coeFn_toLp φ] with x a1 a2 a3 a4
        rw [a1, Pi.sub_apply, a2, a3, a4]; rfl
      rw [Lp.ext_iff]
      exact ⟨fun h => h2.symm.trans (h.trans hf.coeFn_toLp), fun h => h2.trans (EventuallyEq.trans h hf.coeFn_toLp.symm)⟩
    refine ⟨fun ⟨φ, hφ, h⟩ => ⟨hφ.toLp φ, (h1 _).2 ?_⟩, fun ⟨φ, h⟩ => ⟨φ, Lp.memLp φ, (h1 φ).1 h⟩⟩
    filter_upwards [h, hφ.coeFn_toLp] with x a1 a2
    rw [a2, hcongr _ hφ.coeFn_toLp, a1]
  have h1 : ∀ ψ : Lp 𝕜 2 μ, conj c • ψ - (intOp (hK.toLp K)).adjoint ψ = 0 ↔
      ∀ᵐ x ∂μ, conj c * ψ x - ∫ y, conj (K (y, x)) * ψ y ∂μ = 0 := fun ψ => by
    have hsw : ∀ᵐ x ∂μ, ∫ y, conj (hK.toLp K (y, x)) * ψ y ∂μ = ∫ y, conj (K (y, x)) * ψ y ∂μ := by
      have h3 := Measure.measurePreserving_swap.quasiMeasurePreserving.ae_eq_comp (μa := μ.prod μ) hK.coeFn_toLp
      filter_upwards [Measure.ae_ae_of_ae_prod h3] with x hx
      refine integral_congr_ae (hx.mono fun y hy => ?_)
      have hy' : hK.toLp K (y, x) = K (y, x) := hy
      simp only [hy']
    have h2 : ⇑(conj c • ψ - (intOp (hK.toLp K)).adjoint ψ) =ᵐ[μ]
        fun x => conj c * ψ x - ∫ y, conj (K (y, x)) * ψ y ∂μ := by
      filter_upwards [Lp.coeFn_sub (conj c • ψ) ((intOp (hK.toLp K)).adjoint ψ), Lp.coeFn_smul (conj c) ψ,
        adjoint_apply (hK.toLp K) ψ, hsw] with x a1 a2 a3 a4
      rw [a1, Pi.sub_apply, a2, a3, a4]; rfl
    rw [Lp.ext_iff]
    have h0 := Lp.coeFn_zero 𝕜 2 μ
    exact ⟨fun h => h2.symm.trans (h.trans h0), fun h => h2.trans (EventuallyEq.trans h h0.symm)⟩
  have h2 : ∀ ψ : Lp 𝕜 2 μ, ⟪ψ, hf.toLp f⟫_𝕜 = ∫ x, conj (ψ x) * f x ∂μ := fun ψ => by
    rw [L2.inner_def]
    refine integral_congr_ae ?_
    filter_upwards [hf.coeFn_toLp] with x hx
    rw [hx, RCLike.inner_apply, mul_comm]
  rw [e1, hT]
  refine ⟨fun H ψ hψ h => ?_, fun H ψ h => (h2 ψ).trans (H ψ (Lp.memLp ψ) ((h1 ψ).1 h))⟩
  have h3 := H (hψ.toLp ψ) ((h1 _).2 ?_)
  · rw [h2] at h3
    rw [← h3]
    refine integral_congr_ae ?_
    filter_upwards [hψ.coeFn_toLp] with x hx
    rw [hx]
  · filter_upwards [h, hψ.coeFn_toLp] with x a1 a2
    rw [a2, hcongr _ hψ.coeFn_toLp, a1]

/-- Q3984069: the homogeneous integral equation with a square integrable kernel and its adjoint have the same finite number of linearly
independent solutions in `L²`. -/
theorem same_dimension_integral (K : Lp 𝕜 2 (μ.prod μ)) {c : 𝕜} (hc : c ≠ 0) :
    FiniteDimensional 𝕜 (c • (1 : Lp 𝕜 2 μ →L[𝕜] Lp 𝕜 2 μ) - intOp K).ker ∧
    Module.finrank 𝕜 (c • (1 : Lp 𝕜 2 μ →L[𝕜] Lp 𝕜 2 μ) - intOp K).ker =
      Module.finrank 𝕜 (conj c • (1 : Lp 𝕜 2 μ →L[𝕜] Lp 𝕜 2 μ) - (intOp K).adjoint).ker :=
  same_dimension (isCompactOperator_intOp K) hc

end Kernel

end Thousand.FredholmTheorem
