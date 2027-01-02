import Mathlib.Analysis.InnerProductSpace.Reproducing
import Mathlib.Analysis.InnerProductSpace.Spectrum
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.Topology.UniformSpace.Dini
import Mathlib.Topology.ContinuousMap.Bounded.ArzelaAscoli

/-! # Mercer's theorem

The proof writes the kernel as `K x y = ⟪φ x, φ y⟫` in a Hilbert space `H`, factors the integral operator as
`S ∘ S†` with `S h = ⟪φ ·, h⟫`, and reads the expansion off a Hilbert basis of `H`. -/

open MeasureTheory Filter Topology Module.End
open scoped ComplexConjugate InnerProductSpace

namespace Thousand.Mercer

universe u v

variable {𝕜 : Type u} [RCLike 𝕜]

/-- `K` is a symmetric (Hermitian) positive semidefinite kernel: `K y x = conj (K x y)` and
`∑ᵢⱼ conj(cᵢ) cⱼ K(xᵢ, xⱼ) ≥ 0` for all finite families of points and scalars. -/
structure IsPosSemidefKernel {X : Type*} (K : X → X → 𝕜) : Prop where
  symm : ∀ x y, conj (K x y) = K y x
  nonneg : ∀ (n : ℕ) (x : Fin n → X) (c : Fin n → 𝕜),
    0 ≤ RCLike.re (∑ i, ∑ j, conj (c i) * c j * K (x i) (x j))

/-- A positive semidefinite kernel has a feature map into a Hilbert space. -/
lemma exists_feature {X : Type v} {K : X → X → 𝕜} (hK : IsPosSemidefKernel K) :
    ∃ (H : Type (max u v)) (_ : NormedAddCommGroup H) (_ : InnerProductSpace 𝕜 H) (_ : CompleteSpace H) (φ : X → H),
      (∀ x y, ⟪φ x, φ y⟫_𝕜 = K x y) ∧ ∀ h, (∀ x, ⟪φ x, h⟫_𝕜 = 0) → h = 0 := by
  let M : Matrix X X (𝕜 →L[𝕜] 𝕜) := fun x y => K x y • ContinuousLinearMap.id 𝕜 𝕜
  have hM : M.PosSemidef := by
    rw [RKHS.posSemidef_iff_re_sum_kernel']
    refine ⟨?_, fun v => ?_⟩
    · ext1 x y
      change star (K y x • (1 : 𝕜 →L[𝕜] 𝕜)) = K x y • (1 : 𝕜 →L[𝕜] 𝕜)
      rw [star_smul, star_one, ← hK.symm y x]; rfl
    · have h := hK.nonneg v.support.card (fun i => (v.support.equivFin.symm i : X))
        (fun i => v (v.support.equivFin.symm i : X))
      have hre : ∀ F : X → 𝕜, ∑ i, F (v.support.equivFin.symm i : X) = ∑ x ∈ v.support, F x := fun F => by
        rw [Equiv.sum_comp v.support.equivFin.symm (fun x => F (x : X)), Finset.sum_coe_sort]
      rw [hre (fun x => ∑ j, conj (v x) * v (v.support.equivFin.symm j : X) *
        K x (v.support.equivFin.symm j : X))] at h
      simp_rw [fun x => hre (fun y => conj (v x) * v y * K x y)] at h
      refine h.trans_eq (congrArg _ ?_)
      refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun y _ => ?_
      simp [M, hK.symm]; ring
  haveI : Fact M.PosSemidef := ⟨hM⟩
  refine ⟨RKHS.OfKernel M, inferInstance, inferInstance, inferInstance,
    fun x => RKHS.kerFun (RKHS.OfKernel M) x 1, fun x y => ?_, fun h hh => ?_⟩
  · rw [← RKHS.kernel_inner, RKHS.OfKernel.kernel_ofKernel]
    simp [M, hK.symm]
  · refine RKHS.ext fun x => ?_
    have := hh x
    rw [RKHS.kerFun_inner] at this
    simpa using this

/-- The spectral theorem for a compact symmetric operator, as a Hilbert basis of eigenvectors. -/
lemma exists_eigenbasis {E : Type v} [NormedAddCommGroup E] [InnerProductSpace 𝕜 E] [CompleteSpace E]
    {T : E →L[𝕜] E} (hT : IsCompactOperator T) (hs : (T : E →ₗ[𝕜] E).IsSymmetric) :
    ∃ (ι : Type (max u v)) (b : HilbertBasis ι 𝕜 E) (ν : ι → 𝕜), ∀ i, T (b i) = ν i • b i := by
  have hclosed : ∀ ν : 𝕜, IsClosed (eigenspace (T : E →ₗ[𝕜] E) ν : Set E) := fun ν => by
    have : (eigenspace (T : E →ₗ[𝕜] E) ν : Set E) = {x | T x = ν • x} := by
      ext x; simp [mem_eigenspace_iff]
    rw [this]; exact isClosed_eq T.continuous (continuous_const_smul ν)
  haveI : ∀ ν : 𝕜, CompleteSpace (eigenspace (T : E →ₗ[𝕜] E) ν) := fun ν =>
    (hclosed ν).completeSpace_coe
  choose w B hB using fun ν : 𝕜 => exists_hilbertBasis 𝕜 (eigenspace (T : E →ₗ[𝕜] E) ν)
  let v : (Σ ν : 𝕜, w ν) → E := fun a => (B a.1 a.2 : E)
  have hv : Orthonormal 𝕜 v :=
    hs.orthogonalFamily_eigenspaces.orthonormal_sigma_orthonormal fun ν => (B ν).orthonormal
  have hbot : (Submodule.span 𝕜 (Set.range v))ᗮ = ⊥ := by
    rw [eq_bot_iff, ← ContinuousLinearMap.orthogonalComplement_iSup_eigenspaces_eq_bot hT hs]
    intro h hh
    rw [Submodule.mem_orthogonal'] at hh ⊢
    intro u hu
    refine Submodule.iSup_induction (motive := fun u => ⟪h, u⟫_𝕜 = 0) _ hu (fun ν u hu => ?_) (by simp)
      fun a b ha hb => by rw [inner_add_right, ha, hb, add_zero]
    have h1 := ((B ν).hasSum_repr ⟨u, hu⟩).mapL
      ((innerSL 𝕜 h).comp (eigenspace (T : E →ₗ[𝕜] E) ν).subtypeL)
    have h2 : ∀ i, ((innerSL 𝕜 h).comp (eigenspace (T : E →ₗ[𝕜] E) ν).subtypeL)
        ((B ν).repr ⟨u, hu⟩ i • B ν i) = 0 := fun i => by
      rw [map_smul]
      have : ⟪h, (B ν i : E)⟫_𝕜 = 0 := hh _ (Submodule.subset_span ⟨⟨ν, i⟩, rfl⟩)
      simp [this]
    simp_rw [h2] at h1
    exact (h1.unique hasSum_zero)
  refine ⟨_, HilbertBasis.mkOfOrthogonalEqBot hv hbot, fun a => a.1, fun a => ?_⟩
  rw [HilbertBasis.coe_mkOfOrthogonalEqBot]
  exact mem_eigenspace_iff.1 (B a.1 a.2).2

section Factor

variable {X : Type*} [TopologicalSpace X] [CompactSpace X]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace 𝕜 H]

/-- The map `h ↦ ⟪φ ·, h⟫` from `H` to `C(X)`. -/
noncomputable def coeff (φ : C(X, H)) : H →L[𝕜] C(X, 𝕜) :=
  LinearMap.mkContinuous
    { toFun := fun h => ⟨fun x => ⟪φ x, h⟫_𝕜, by fun_prop⟩
      map_add' := fun a b => by ext x; simp [inner_add_right]
      map_smul' := fun c a => by ext x; simp [inner_smul_right] } ‖φ‖ fun h => by
    refine (ContinuousMap.norm_le _ (by positivity)).2 fun x => ?_
    exact (norm_inner_le_norm _ _).trans (by gcongr; exact φ.norm_coe_le_norm x)

@[simp] lemma coeff_apply (φ : C(X, H)) (h : H) (x : X) : coeff (𝕜 := 𝕜) φ h x = ⟪φ x, h⟫_𝕜 := rfl

lemma isCompactOperator_coeff (φ : C(X, H)) : IsCompactOperator (coeff (𝕜 := 𝕜) φ) := by
  rw [show (coeff (𝕜 := 𝕜) φ : H → C(X, 𝕜)) = ((coeff (𝕜 := 𝕜) φ : H →ₗ[𝕜] C(X, 𝕜)) : H → C(X, 𝕜)) from rfl,
    isCompactOperator_iff_isCompact_closure_image_closedBall _ one_pos]
  let e : C(X, 𝕜) ≃ₜ BoundedContinuousFunction X 𝕜 :=
    (ContinuousMap.linearIsometryBoundedOfCompact X 𝕜 𝕜).toHomeomorph
  rw [← e.isCompact_image, e.image_closure]
  refine BoundedContinuousFunction.arzela_ascoli (Metric.closedBall 0 ‖φ‖) (isCompact_closedBall _ _) _ ?_ ?_
  · rintro _ x ⟨_, ⟨h, hh, rfl⟩, rfl⟩
    rw [mem_closedBall_zero_iff] at hh ⊢
    calc ‖⟪φ x, h⟫_𝕜‖ ≤ ‖φ x‖ * ‖h‖ := norm_inner_le_norm _ _
      _ ≤ ‖φ‖ * 1 := by gcongr; exact φ.norm_coe_le_norm x
      _ = _ := mul_one _
  · intro x₀
    intro U hU
    obtain ⟨ε, hε, hU⟩ := Metric.mem_uniformity_dist.1 hU
    filter_upwards [φ.continuous.continuousAt.eventually (Metric.ball_mem_nhds (φ x₀) hε)] with x hx
    rintro ⟨_, _, ⟨h, hh, rfl⟩, rfl⟩
    rw [mem_closedBall_zero_iff] at hh
    refine hU ?_
    change dist ⟪φ x₀, h⟫_𝕜 ⟪φ x, h⟫_𝕜 < ε
    rw [dist_eq_norm, ← inner_sub_left]
    calc ‖⟪φ x₀ - φ x, h⟫_𝕜‖ ≤ ‖φ x₀ - φ x‖ * ‖h‖ := norm_inner_le_norm _ _
      _ ≤ ‖φ x₀ - φ x‖ * 1 := by gcongr
      _ < ε := by rw [mul_one, ← dist_eq_norm, dist_comm]; exact hx

end Factor

/-- The uniform part of Mercer's theorem, by Dini's theorem. -/
lemma uniform_of_pointwise {X ι : Type*} [TopologicalSpace X] [CompactSpace X] {K : X → X → 𝕜}
    (hK : Continuous fun p : X × X => K p.1 p.2) (l : ι → ℝ) (hl : ∀ i, 0 ≤ l i) (e : ι → C(X, 𝕜))
    (h : ∀ x y, HasSum (fun i => (l i : 𝕜) * e i x * conj (e i y)) (K x y)) :
    (∀ x y, Summable fun i => ‖(l i : 𝕜) * e i x * conj (e i y)‖) ∧
    TendstoUniformly (fun (s : Finset ι) (p : X × X) => ∑ i ∈ s, (l i : 𝕜) * e i p.1 * conj (e i p.2))
      (fun p => K p.1 p.2) atTop := by
  have hdiag : ∀ x, HasSum (fun i => l i * ‖e i x‖ ^ 2) (RCLike.re (K x x)) := fun x => by
    refine (RCLike.hasSum_re 𝕜 (h x x)).congr_fun fun i => ?_
    rw [mul_assoc, RCLike.mul_conj, ← RCLike.ofReal_pow, ← RCLike.ofReal_mul, RCLike.ofReal_re]
  have hterm : ∀ x y i, ‖(l i : 𝕜) * e i x * conj (e i y)‖ ≤
      (l i * ‖e i x‖ ^ 2 + l i * ‖e i y‖ ^ 2) / 2 := fun x y i => by
    rw [norm_mul, norm_mul, RCLike.norm_conj, RCLike.norm_ofReal, abs_of_nonneg (hl i)]
    nlinarith [mul_nonneg (hl i) (sq_nonneg (‖e i x‖ - ‖e i y‖))]
  refine ⟨fun x y => Summable.of_nonneg_of_le (fun i => norm_nonneg _) (hterm x y)
    (((hdiag x).add (hdiag y)).div_const 2).summable, ?_⟩
  have hdini : TendstoUniformly (fun (s : Finset ι) (x : X) => ∑ i ∈ s, l i * ‖e i x‖ ^ 2)
      (fun x => RCLike.re (K x x)) atTop := by
    refine Monotone.tendstoUniformly_of_forall_tendsto (fun s => by fun_prop) ?_ ?_ hdiag
    · exact fun s t hst x => Finset.sum_le_sum_of_subset_of_nonneg hst fun i _ _ =>
        mul_nonneg (hl i) (sq_nonneg _)
    · exact RCLike.continuous_re.comp (hK.comp (continuous_id.prodMk continuous_id))
  rw [Metric.tendstoUniformly_iff] at hdini ⊢
  intro ε hε
  filter_upwards [hdini ε hε] with s hs p
  have h1 := (s.hasSum_compl_iff (f := fun i => (l i : 𝕜) * e i p.1 * conj (e i p.2))
    (a := K p.1 p.2 - ∑ i ∈ s, (l i : 𝕜) * e i p.1 * conj (e i p.2))).2 (by simpa using h p.1 p.2)
  have h2 : ∀ x, HasSum (fun i : {i // i ∉ s} => l i * ‖e i x‖ ^ 2)
      (RCLike.re (K x x) - ∑ i ∈ s, l i * ‖e i x‖ ^ 2) := fun x =>
    (s.hasSum_compl_iff (f := fun i => l i * ‖e i x‖ ^ 2)).2 (by simpa using hdiag x)
  have h3 := h1.norm_le_of_bounded (((h2 p.1).add (h2 p.2)).div_const 2) fun i => hterm p.1 p.2 i
  have h4 := (le_abs_self _).trans_lt (hs p.1)
  have h5 := (le_abs_self _).trans_lt (hs p.2)
  rw [dist_eq_norm]
  linarith

lemma toLp_ae {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X] [BorelSpace X]
    (μ : Measure X) [IsFiniteMeasure μ] (f : C(X, 𝕜)) : ContinuousMap.toLp 2 μ 𝕜 f =ᵐ[μ] f :=
  ContinuousMap.coeFn_toLp (E := 𝕜) μ f

/-- Q1716166, **Mercer's theorem**: let `X` be a compact space with a finite Borel measure `μ` that is
positive on nonempty open sets (for example `[a, b]` with Lebesgue measure), and let `K : X × X → 𝕜`
(`𝕜 = ℝ` or `ℂ`) be a continuous symmetric positive semidefinite kernel. Then `L²(μ)` has an orthonormal
basis `b i` of eigenfunctions of the integral operator `f ↦ ∫ K(·, y) f(y) dμ(y)` with eigenvalues
`l i ≥ 0`; the eigenfunctions with nonzero eigenvalue have continuous representatives `e i`; and
`K(x, y) = ∑ l i * e i x * conj (e i y)`, where the series converges absolutely for all `x`, `y` and
uniformly on `X × X`. (For `l i = 0` the term of the series vanishes, whatever `e i` is.) -/
theorem mercer {X : Type v} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X] [BorelSpace X]
    (μ : Measure X) [IsFiniteMeasure μ] [μ.IsOpenPosMeasure] {K : X → X → 𝕜}
    (hcont : Continuous fun p : X × X => K p.1 p.2) (hK : IsPosSemidefKernel K) :
    ∃ (ι : Type (max u v)) (b : HilbertBasis ι 𝕜 (Lp 𝕜 2 μ)) (l : ι → ℝ) (e : ι → C(X, 𝕜)),
      (∀ i, 0 ≤ l i) ∧
      (∀ i, ∀ᵐ x ∂μ, ∫ y, K x y * b i y ∂μ = l i * b i x) ∧
      (∀ i, l i ≠ 0 → b i =ᵐ[μ] e i) ∧
      (∀ i, l i ≠ 0 → ∀ x, ∫ y, K x y * e i y ∂μ = l i * e i x) ∧
      (∀ x y, HasSum (fun i => (l i : 𝕜) * e i x * conj (e i y)) (K x y)) ∧
      (∀ x y, Summable fun i => ‖(l i : 𝕜) * e i x * conj (e i y)‖) ∧
      TendstoUniformly (fun (s : Finset ι) (p : X × X) => ∑ i ∈ s, (l i : 𝕜) * e i p.1 * conj (e i p.2))
        (fun p => K p.1 p.2) atTop := by
  obtain ⟨H, _, _, _, φ', hφ, htot⟩ := exists_feature hK
  have hφc : Continuous φ' := by
    rw [continuous_iff_continuousAt]
    intro x₀
    rw [ContinuousAt, tendsto_iff_norm_sub_tendsto_zero]
    have h1 : ∀ x, ‖φ' x - φ' x₀‖ = √(RCLike.re (K x x - K x x₀ - K x₀ x + K x₀ x₀)) := fun x => by
      rw [norm_eq_sqrt_re_inner (𝕜 := 𝕜), inner_sub_left, inner_sub_right, inner_sub_right]
      simp only [hφ]; congr 2; ring
    simp_rw [h1]
    have h2 : Continuous fun x => √(RCLike.re (K x x - K x x₀ - K x₀ x + K x₀ x₀)) := by
      have a1 := hcont.comp (continuous_id.prodMk continuous_id : Continuous fun x : X => (x, x))
      have a2 := hcont.comp (Continuous.prodMk_left x₀ : Continuous fun x : X => (x, x₀))
      have a3 := hcont.comp (Continuous.prodMk_right x₀ : Continuous fun x : X => (x₀, x))
      exact Real.continuous_sqrt.comp (RCLike.continuous_re.comp (((a1.sub a2).sub a3).add continuous_const))
    simpa using h2.tendsto x₀
  let φ : C(X, H) := ⟨φ', hφc⟩
  let S : H →L[𝕜] Lp 𝕜 2 μ := (ContinuousMap.toLp 2 μ 𝕜).comp (coeff φ)
  let R : Lp 𝕜 2 μ →L[𝕜] H := ContinuousLinearMap.adjoint S
  -- the integral operator
  have hR : ∀ (f : Lp 𝕜 2 μ) x, ⟪φ x, R f⟫_𝕜 = ∫ y, K x y * f y ∂μ := fun f x => by
    rw [ContinuousLinearMap.adjoint_inner_right, L2.inner_def]
    refine integral_congr_ae ?_
    filter_upwards [toLp_ae μ (coeff (𝕜 := 𝕜) φ (φ x))] with y hy
    have : (S (φ x) : X → 𝕜) y = ⟪φ y, φ x⟫_𝕜 := hy
    rw [this, RCLike.inner_apply, inner_conj_symm, mul_comm]
    exact congrArg (· * f y) (hφ x y)
  have hT : IsCompactOperator (S.comp R) :=
    ((isCompactOperator_coeff (𝕜 := 𝕜) φ).clm_comp (ContinuousMap.toLp 2 μ 𝕜)).comp_clm R
  have hs : ((S.comp R : Lp 𝕜 2 μ →L[𝕜] Lp 𝕜 2 μ) : Lp 𝕜 2 μ →ₗ[𝕜] Lp 𝕜 2 μ).IsSymmetric := fun f g => by
    change ⟪S (R f), g⟫_𝕜 = ⟪f, S (R g)⟫_𝕜
    rw [← ContinuousLinearMap.adjoint_inner_right S, ← ContinuousLinearMap.adjoint_inner_left S]
  obtain ⟨ι, b, ν, hν⟩ := exists_eigenbasis hT hs
  have hν : ∀ i, S (R (b i)) = ν i • b i := hν
  have hRR : ∀ i j, ⟪R (b i), R (b j)⟫_𝕜 = ν j * ⟪b i, b j⟫_𝕜 := fun i j => by
    rw [ContinuousLinearMap.adjoint_inner_left, hν, inner_smul_right]
  let l : ι → ℝ := fun i => ‖R (b i)‖ ^ 2
  have hl : ∀ i, ν i = l i := fun i => by
    have := hRR i i
    rw [inner_self_eq_norm_sq_to_K, inner_self_eq_norm_sq_to_K, b.orthonormal.1 i] at this
    simpa [l] using this.symm
  have hl0 : ∀ i, l i = 0 → R (b i) = 0 := fun i h => by simpa [l] using h
  let e : ι → C(X, 𝕜) := fun i => ((l i : 𝕜)⁻¹) • coeff φ (R (b i))
  have he : ∀ i, l i ≠ 0 → ContinuousMap.toLp 2 μ 𝕜 (e i) = b i := fun i hi => by
    have hi' : (l i : 𝕜) ≠ 0 := by exact_mod_cast hi
    change ContinuousMap.toLp 2 μ 𝕜 (((l i : 𝕜)⁻¹) • coeff φ (R (b i))) = _
    rw [map_smul]
    change (l i : 𝕜)⁻¹ • S (R (b i)) = _
    rw [hν, hl, smul_smul, inv_mul_cancel₀ hi', one_smul]
  have he' : ∀ i, l i ≠ 0 → b i =ᵐ[μ] e i := fun i hi => by
    have := toLp_ae μ (e i)
    rwa [he i hi] at this
  have hex : ∀ i, l i ≠ 0 → ∀ x, ∫ y, K x y * b i y ∂μ = l i * e i x := fun i hi x => by
    have hi' : (l i : 𝕜) ≠ 0 := by exact_mod_cast hi
    rw [← hR]
    change _ = (l i : 𝕜) * ((l i : 𝕜)⁻¹ * ⟪φ x, R (b i)⟫_𝕜)
    rw [mul_inv_cancel_left₀ hi']
  -- the pointwise expansion
  have hsum : ∀ x y, HasSum (fun i => (l i : 𝕜) * e i x * conj (e i y)) (K x y) := by
    let u : {i // l i ≠ 0} → H := fun i => ((‖R (b i)‖ : 𝕜)⁻¹) • R (b i)
    have hn : ∀ i : {i // l i ≠ 0}, (‖R (b i)‖ : 𝕜) ≠ 0 := fun i h => i.2 (by
      have : ‖R (b i)‖ = 0 := by exact_mod_cast h
      simp [l, this])
    have hu : Orthonormal 𝕜 u := by
      refine ⟨fun i => ?_, fun i j hij => ?_⟩
      · have := hn i
        rw [norm_smul, norm_inv, RCLike.norm_ofReal, abs_norm, inv_mul_cancel₀ (by exact_mod_cast this)]
      · change ⟪(‖R (b i)‖ : 𝕜)⁻¹ • R (b i), (‖R (b j)‖ : 𝕜)⁻¹ • R (b j)⟫_𝕜 = 0
        rw [inner_smul_left, inner_smul_right, hRR, b.orthonormal.2 (fun h => hij (Subtype.ext h))]
        simp
    have hbot : (Submodule.span 𝕜 (Set.range u))ᗮ = ⊥ := by
      rw [eq_bot_iff]
      intro h hh
      rw [Submodule.mem_orthogonal] at hh
      have h1 : ∀ i, ⟪b i, S h⟫_𝕜 = 0 := fun i => by
        rw [← ContinuousLinearMap.adjoint_inner_left S]
        by_cases hi : l i = 0
        · change ⟪R (b i), h⟫_𝕜 = 0
          rw [hl0 i hi, inner_zero_left]
        · have h2 : ⟪(‖R (b i)‖ : 𝕜)⁻¹ • R (b i), h⟫_𝕜 = 0 := hh _ (Submodule.subset_span ⟨⟨i, hi⟩, rfl⟩)
          rw [inner_smul_left, mul_eq_zero] at h2
          exact h2.resolve_left (by simpa using hn ⟨i, hi⟩)
      have h2 : S h = 0 := by
        have h3 := b.hasSum_repr (S h)
        simp_rw [b.repr_apply_apply, h1, zero_smul] at h3
        exact h3.unique hasSum_zero
      have h3 : coeff (𝕜 := 𝕜) φ h = 0 := by
        have h4 : (S h : X → 𝕜) =ᵐ[μ] coeff (𝕜 := 𝕜) φ h := toLp_ae μ (coeff (𝕜 := 𝕜) φ h)
        rw [h2] at h4
        have h5 : (coeff (𝕜 := 𝕜) φ h : X → 𝕜) =ᵐ[μ] fun _ => 0 := h4.symm.trans (Lp.coeFn_zero _ _ _)
        ext x
        exact congrFun ((coeff (𝕜 := 𝕜) φ h).continuous.ae_eq_iff_eq μ continuous_const |>.1 h5) x
      exact htot h fun x => congrArg (fun f : C(X, 𝕜) => f x) h3
    intro x y
    have h1 := (HilbertBasis.mkOfOrthogonalEqBot hu hbot).hasSum_inner_mul_inner (φ x) (φ y)
    rw [HilbertBasis.coe_mkOfOrthogonalEqBot, show ⟪φ x, φ y⟫_𝕜 = K x y from hφ x y] at h1
    rw [← hasSum_subtype_iff_of_support_subset (s := {i | l i ≠ 0})]
    · refine h1.congr_fun fun i => ?_
      have hi : (l i : 𝕜) = (‖R (b i)‖ : 𝕜) ^ 2 := by simp [l]
      have := hn i
      change (l i : 𝕜) * ((l i : 𝕜)⁻¹ * ⟪φ x, R (b i)⟫_𝕜) * conj ((l i : 𝕜)⁻¹ * ⟪φ y, R (b i)⟫_𝕜) =
        ⟪φ x, (‖R (b i)‖ : 𝕜)⁻¹ • R (b i)⟫_𝕜 * ⟪(‖R (b i)‖ : 𝕜)⁻¹ • R (b i), φ y⟫_𝕜
      rw [inner_smul_left, inner_smul_right, map_mul, inner_conj_symm, hi]
      simp only [map_inv₀, map_pow, RCLike.conj_ofReal]
      field_simp
    · intro i hi h0
      exact hi (by simp [h0])
  obtain ⟨habs, hunif⟩ := uniform_of_pointwise hcont l (fun i => sq_nonneg _) e hsum
  refine ⟨ι, b, l, e, fun i => sq_nonneg _, fun i => ?_, he', fun i hi x => ?_, hsum, habs, hunif⟩
  · by_cases hi : l i = 0
    · refine Eventually.of_forall fun x => ?_
      rw [← hR, hl0 i hi, hi]; simp
    · filter_upwards [he' i hi] with x hx
      rw [hex i hi, hx]
  · rw [← hex i hi]
    refine integral_congr_ae ?_
    filter_upwards [he' i hi] with y hy
    rw [hy]

end Thousand.Mercer
