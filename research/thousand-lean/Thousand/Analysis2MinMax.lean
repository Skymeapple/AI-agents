import Mathlib.Analysis.InnerProductSpace.Spectrum
import Mathlib.Analysis.Normed.Operator.Compact.Basic

/-! # The min-max theorem of Courant, Fischer and Weyl -/

open scoped InnerProductSpace
open Module End Submodule

namespace Thousand.MinMax

variable {𝕜 H : Type*} [RCLike 𝕜] [NormedAddCommGroup H] [InnerProductSpace 𝕜 H]

/-- The quadratic form `⟨T x, x⟩` is at most `c ‖x‖²` when the eigenspaces span a dense subspace and all
eigenvalues are at most `c`. -/
lemma form_le {T : H →L[𝕜] H} (hT : (T : H →ₗ[𝕜] H).IsSymmetric)
    (hd : (⨆ μ, eigenspace (T : H →ₗ[𝕜] H) μ)ᗮ = ⊥) [CompleteSpace H] {c : ℝ}
    (hc : ∀ (μ : ℝ) (v : H), v ≠ 0 → T v = (μ : 𝕜) • v → μ ≤ c) (x : H) :
    RCLike.re ⟪T x, x⟫_𝕜 ≤ c * ‖x‖ ^ 2 := by
  have hclosed : IsClosed {x : H | RCLike.re ⟪T x, x⟫_𝕜 ≤ c * ‖x‖ ^ 2} :=
    isClosed_le (RCLike.continuous_re.comp (T.continuous.inner continuous_id)) (by fun_prop)
  have hdense : Dense ((⨆ μ, eigenspace (T : H →ₗ[𝕜] H) μ : Submodule 𝕜 H) : Set H) := by
    rw [Submodule.dense_iff_topologicalClosure_eq_top, Submodule.topologicalClosure_eq_top_iff]; exact hd
  refine hclosed.closure_subset_iff.2 (fun x hx => ?_) (hdense x)
  have horth := hT.orthogonalFamily_eigenspaces
  obtain ⟨f, hf, rfl⟩ := (Submodule.mem_iSup_iff_exists_finsupp _ _).1 hx
  have hTf : ∀ μ, T (f μ) = μ • f μ := fun μ => mem_eigenspace_iff.1 (hf μ)
  have hin : ∀ μ ν, μ ≠ ν → ⟪f μ, f ν⟫_𝕜 = 0 := fun μ ν h => horth h ⟨f μ, hf μ⟩ ⟨f ν, hf ν⟩
  have h1 : ∀ μ, RCLike.re ⟪μ • f μ, f μ⟫_𝕜 ≤ c * RCLike.re ⟪f μ, f μ⟫_𝕜 := fun μ => by
    by_cases h0 : f μ = 0
    · simp [h0]
    have h2 : starRingEnd 𝕜 μ = μ := hT.conj_eigenvalue_eq_self (hasEigenvalue_of_hasEigenvector ⟨hf μ, h0⟩)
    obtain ⟨r, hr⟩ := RCLike.conj_eq_iff_real.1 h2
    have h3 := hc r (f μ) h0 (by rw [hTf, hr])
    rw [inner_smul_left, h2, hr, RCLike.re_ofReal_mul]
    exact mul_le_mul_of_nonneg_right h3 inner_self_nonneg
  have h2 : ∀ g : 𝕜 → 𝕜, ⟪∑ μ ∈ f.support, g μ • f μ, ∑ μ ∈ f.support, f μ⟫_𝕜 =
      ∑ μ ∈ f.support, ⟪g μ • f μ, f μ⟫_𝕜 := fun g => by
    rw [sum_inner]
    refine Finset.sum_congr rfl fun μ hμ => ?_
    rw [inner_sum, Finset.sum_eq_single μ (fun ν _ h => by rw [inner_smul_left, hin μ ν h.symm, mul_zero])
      (fun h => absurd hμ h)]
  change RCLike.re ⟪T (f.sum fun _ x => x), f.sum fun _ x => x⟫_𝕜 ≤ c * ‖f.sum fun _ x => x‖ ^ 2
  have h3 := h2 (fun _ => 1)
  simp only [one_smul] at h3
  rw [← inner_self_eq_norm_sq (𝕜 := 𝕜)]
  simp only [Finsupp.sum]
  rw [h3, map_sum, Finset.sum_congr rfl fun μ _ => hTf μ, h2 (fun μ => μ), map_sum, map_sum, Finset.mul_sum]
  exact Finset.sum_le_sum fun μ _ => h1 μ

/-- `e 0, …, e k` are orthonormal eigenvectors of `T` for its `k + 1` largest eigenvalues
`lam 0 ≥ … ≥ lam k`, counted with multiplicity: an eigenvalue of `T` with an eigenvector orthogonal to all
`e i` is at most `lam k`. -/
structure IsTop (T : H →L[𝕜] H) (k : ℕ) (e : Fin (k + 1) → H) (lam : Fin (k + 1) → ℝ) : Prop where
  orthonormal : Orthonormal 𝕜 e
  eigen : ∀ i, T (e i) = (lam i : 𝕜) • e i
  antitone : Antitone lam
  top : ∀ (μ : ℝ) (v : H), v ≠ 0 → T v = (μ : 𝕜) • v → (∀ i, ⟪e i, v⟫_𝕜 = 0) → μ ≤ lam (Fin.last k)

variable {T : H →L[𝕜] H} {k : ℕ} {e : Fin (k + 1) → H} {lam : Fin (k + 1) → ℝ}

/-- On the orthogonal complement of the first `k` eigenvectors the form is at most the last eigenvalue. -/
lemma IsTop.form_le [CompleteSpace H] (h : IsTop T k e lam) (hT : (T : H →ₗ[𝕜] H).IsSymmetric)
    (hc : IsCompactOperator T) {x : H} (hx : ∀ i, i ≠ Fin.last k → ⟪e i, x⟫_𝕜 = 0) :
    RCLike.re ⟪T x, x⟫_𝕜 ≤ lam (Fin.last k) * ‖x‖ ^ 2 := by
  let K : Submodule 𝕜 H := (span 𝕜 (e '' {i | i ≠ Fin.last k}))ᗮ
  have hK : ∀ y, y ∈ K ↔ ∀ i, i ≠ Fin.last k → ⟪e i, y⟫_𝕜 = 0 := fun y => by
    rw [Submodule.mem_orthogonal]
    constructor
    · exact fun h i hi => h _ (subset_span ⟨i, hi, rfl⟩)
    · intro h u hu
      induction hu using Submodule.span_induction with
      | mem _ hm => obtain ⟨i, hi, rfl⟩ := hm; exact h i hi
      | zero => simp
      | add _ _ _ _ h1 h2 => rw [inner_add_left, h1, h2, add_zero]
      | smul _ _ _ h1 => rw [inner_smul_left, h1, mul_zero]
  have hinv : ∀ y ∈ K, T y ∈ K := fun y hy => (hK _).2 fun i hi => by
    have h1 : ⟪T (e i), y⟫_𝕜 = ⟪e i, T y⟫_𝕜 := hT (e i) y
    rw [← h1, h.eigen, inner_smul_left, (hK y).1 hy i hi, mul_zero]
  haveI : CompleteSpace K := (Submodule.isClosed_orthogonal _).completeSpace_coe
  let S : K →L[𝕜] K := (T.comp K.subtypeL).codRestrict K fun y => hinv y y.2
  have hS : (S : K →ₗ[𝕜] K).IsSymmetric := fun y z => hT y z
  have hSc : IsCompactOperator S :=
    IsCompactOperator.codRestrict (f := (T.comp K.subtypeL : K →ₗ[𝕜] H)) (hc.comp_clm K.subtypeL)
      (fun y => hinv y y.2) (Submodule.isClosed_orthogonal _)
  have := MinMax.form_le (T := S) hS (ContinuousLinearMap.orthogonalComplement_iSup_eigenspaces_eq_bot hSc hS)
    (c := lam (Fin.last k)) (fun μ v hv hμ => ?_) ⟨x, (hK x).2 hx⟩
  · exact this
  have hv' : (v : H) ≠ 0 := fun h => hv (Subtype.ext h)
  have hμ' : T v = (μ : 𝕜) • (v : H) := congrArg Subtype.val hμ
  by_contra hlt
  push Not at hlt
  refine hlt.not_ge (h.top μ v hv' hμ' fun i => ?_)
  by_cases hi : i = Fin.last k
  · subst hi
    have h1 : ⟪T (e (Fin.last k)), (v : H)⟫_𝕜 = ⟪e (Fin.last k), T v⟫_𝕜 := hT _ _
    rw [h.eigen, hμ', inner_smul_left, inner_smul_right, RCLike.conj_ofReal] at h1
    have h2 : ((lam (Fin.last k) : 𝕜) - μ) * ⟪e (Fin.last k), (v : H)⟫_𝕜 = 0 := by rw [sub_mul, h1, sub_self]
    refine (mul_eq_zero.1 h2).resolve_left ?_
    rw [← RCLike.ofReal_sub]; exact RCLike.ofReal_ne_zero.2 (by linarith)
  · exact (hK v).1 v.2 i hi

/-- On the span of the eigenvectors the form is at least the last eigenvalue. -/
lemma IsTop.le_form (h : IsTop T k e lam) {x : H} (hx : x ∈ span 𝕜 (Set.range e)) :
    lam (Fin.last k) * ‖x‖ ^ 2 ≤ RCLike.re ⟪T x, x⟫_𝕜 := by
  obtain ⟨a, rfl⟩ := (Submodule.mem_span_range_iff_exists_fun 𝕜).1 hx
  have h1 : T (∑ i, a i • e i) = ∑ i, (a i * lam i) • e i := by
    rw [map_sum]; exact Finset.sum_congr rfl fun i _ => by rw [map_smul, h.eigen, smul_smul]
  rw [h1, h.orthonormal.inner_sum, ← inner_self_eq_norm_sq (𝕜 := 𝕜), h.orthonormal.inner_sum, map_sum,
    map_sum, Finset.mul_sum]
  refine Finset.sum_le_sum fun i _ => ?_
  have h2 : RCLike.re (starRingEnd 𝕜 (a i * lam i) * a i) = lam i * RCLike.re (starRingEnd 𝕜 (a i) * a i) := by
    rw [map_mul (starRingEnd 𝕜), RCLike.conj_ofReal, mul_right_comm, mul_comm, RCLike.re_ofReal_mul]
  rw [h2]
  refine mul_le_mul_of_nonneg_right (h.antitone (Fin.le_last i)) ?_
  rw [mul_comm, RCLike.mul_conj, ← RCLike.ofReal_pow, RCLike.ofReal_re]; positivity

lemma finrank_span_range (h : IsTop T k e lam) : finrank 𝕜 (span 𝕜 (Set.range e)) = k + 1 := by
  rw [finrank_span_eq_card h.orthonormal.linearIndependent, Fintype.card_fin]

/-- A subspace of dimension `k + 1` contains a unit vector orthogonal to `k` given vectors. -/
lemma exists_unit {U : Submodule 𝕜 H} (hU : finrank 𝕜 U = k + 1) (L : H →ₗ[𝕜] (Fin k → 𝕜)) :
    ∃ x ∈ U, ‖x‖ = 1 ∧ L x = 0 := by
  haveI : FiniteDimensional 𝕜 U := FiniteDimensional.of_finrank_pos (by omega)
  have h1 : LinearMap.ker (L.comp U.subtype) ≠ ⊥ :=
    LinearMap.ker_ne_bot_of_finrank_lt (by rw [hU, finrank_fin_fun]; omega)
  obtain ⟨x, hx, hx0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot h1
  have hx0' : (x : H) ≠ 0 := fun h => hx0 (Subtype.ext h)
  refine ⟨((‖(x : H)‖ : 𝕜)⁻¹) • (x : H), U.smul_mem _ x.2, norm_smul_inv_norm hx0', ?_⟩
  rw [map_smul, show L x = 0 from hx, smul_zero]

/-- Q4454958, **min-max theorem** (Courant, Fischer, Weyl), for a compact self-adjoint operator `T` on a real
or complex Hilbert space: if `lam 0 ≥ … ≥ lam k` are the `k + 1` largest eigenvalues with multiplicity, then
`lam k` is the maximum over the `(k+1)`-dimensional subspaces `U` of `inf ⟨T x, x⟩` over the unit vectors of
`U`, and the minimum over the `k`-dimensional subspaces `U` of `sup ⟨T x, x⟩` over the unit vectors of the
orthogonal complement of `U`. -/
theorem min_max_compact [CompleteSpace H] (hT : (T : H →ₗ[𝕜] H).IsSymmetric) (hc : IsCompactOperator T)
    (h : IsTop T k e lam) :
    IsGreatest {m : ℝ | ∃ U : Submodule 𝕜 H, finrank 𝕜 U = k + 1 ∧
      IsGLB {r | ∃ x ∈ U, ‖x‖ = 1 ∧ RCLike.re ⟪T x, x⟫_𝕜 = r} m} (lam (Fin.last k)) ∧
    IsLeast {m : ℝ | ∃ U : Submodule 𝕜 H, FiniteDimensional 𝕜 U ∧ finrank 𝕜 U = k ∧
      IsLUB {r | ∃ x ∈ Uᗮ, ‖x‖ = 1 ∧ RCLike.re ⟪T x, x⟫_𝕜 = r} m} (lam (Fin.last k)) := by
  have hlast : RCLike.re ⟪T (e (Fin.last k)), e (Fin.last k)⟫_𝕜 = lam (Fin.last k) := by
    rw [h.eigen, inner_smul_left, RCLike.conj_ofReal, RCLike.re_ofReal_mul, inner_self_eq_norm_sq,
      h.orthonormal.1]; simp
  have hle : ∀ x : H, ‖x‖ = 1 → (∀ i, i ≠ Fin.last k → ⟪e i, x⟫_𝕜 = 0) →
      RCLike.re ⟪T x, x⟫_𝕜 ≤ lam (Fin.last k) := fun x h1 h2 => by
    simpa [h1] using h.form_le hT hc h2
  have hge : ∀ x ∈ span 𝕜 (Set.range e), ‖x‖ = 1 → lam (Fin.last k) ≤ RCLike.re ⟪T x, x⟫_𝕜 :=
    fun x h1 h2 => by simpa [h2] using h.le_form h1
  refine ⟨⟨⟨span 𝕜 (Set.range e), finrank_span_range h, ?_⟩, ?_⟩, ⟨?_, ?_⟩⟩
  · refine IsLeast.isGLB ⟨⟨_, subset_span ⟨Fin.last k, rfl⟩, h.orthonormal.1 _, hlast⟩, ?_⟩
    rintro _ ⟨x, hx, h1, rfl⟩; exact hge x hx h1
  · rintro m ⟨U, hU, hm⟩
    obtain ⟨x, hx, h1, h2⟩ := exists_unit hU
      (LinearMap.pi fun i : Fin k => (innerₛₗ 𝕜 (e i.castSucc) : H →ₗ[𝕜] 𝕜))
    refine (hm.1 ⟨x, hx, h1, rfl⟩).trans (hle x h1 fun i hi => ?_)
    obtain ⟨j, rfl⟩ := Fin.exists_castSucc_eq.2 hi
    exact congrFun h2 j
  · refine ⟨span 𝕜 (Set.range fun i : Fin k => e i.castSucc),
      FiniteDimensional.span_of_finite 𝕜 (Set.finite_range _), ?_, ?_⟩
    · have := finrank_span_eq_card (h.orthonormal.linearIndependent.comp _ (Fin.castSucc_injective k))
      rw [Fintype.card_fin] at this; exact this
    · refine IsGreatest.isLUB ⟨⟨_, ?_, h.orthonormal.1 _, hlast⟩, ?_⟩
      · rw [Submodule.mem_orthogonal]
        intro u hu
        induction hu using Submodule.span_induction with
        | mem _ hm =>
          obtain ⟨i, rfl⟩ := hm; exact h.orthonormal.2 (Fin.castSucc_lt_last i).ne
        | zero => simp
        | add _ _ _ _ h1 h2 => rw [inner_add_left, h1, h2, add_zero]
        | smul _ _ _ h1 => rw [inner_smul_left, h1, mul_zero]
      · rintro _ ⟨x, hx, h1, rfl⟩
        refine hle x h1 fun i hi => ?_
        obtain ⟨j, rfl⟩ := Fin.exists_castSucc_eq.2 hi
        exact hx _ (subset_span ⟨j, rfl⟩)
  · rintro m ⟨U, hfin, hU, hm⟩
    let b := stdOrthonormalBasis 𝕜 U
    obtain ⟨x, hx, h1, h2⟩ := exists_unit (finrank_span_range h)
      (LinearMap.pi fun i : Fin k => (innerₛₗ 𝕜 (b (Fin.cast hU.symm i) : H) : H →ₗ[𝕜] 𝕜))
    refine (hge x hx h1).trans (hm.1 ⟨x, ?_, h1, rfl⟩)
    rw [Submodule.mem_orthogonal]
    intro u hu
    have h3 := b.sum_repr ⟨u, hu⟩
    have h4 : u = ∑ i, b.repr ⟨u, hu⟩ i • (b i : H) := by
      have := congrArg Subtype.val h3; simpa using this.symm
    rw [h4, sum_inner]
    refine Finset.sum_eq_zero fun i _ => ?_
    rw [inner_smul_left, show ⟪(b i : H), x⟫_𝕜 = 0 from congrFun h2 (Fin.cast hU i), mul_zero]

/-- Q4454958, **min-max theorem** in finite dimension: for a symmetric operator `T` on a real or complex inner
product space of dimension `n` with eigenvalues `λ_0 ≥ … ≥ λ_{n-1}` (Mathlib's sorted `eigenvalues`), `λ_k`
is the maximum over the `(k+1)`-dimensional subspaces `U` of `inf ⟨T x, x⟩` over the unit vectors of `U`, and
the minimum over the `(n-k)`-dimensional subspaces `U` of `sup ⟨T x, x⟩` over the unit vectors of `U`. -/
theorem min_max [FiniteDimensional 𝕜 H] {n : ℕ} (hn : finrank 𝕜 H = n) {T : H →ₗ[𝕜] H} (hT : T.IsSymmetric)
    (k : Fin n) :
    IsGreatest {m : ℝ | ∃ U : Submodule 𝕜 H, finrank 𝕜 U = k + 1 ∧
      IsGLB {r | ∃ x ∈ U, ‖x‖ = 1 ∧ RCLike.re ⟪T x, x⟫_𝕜 = r} m} (hT.eigenvalues hn k) ∧
    IsLeast {m : ℝ | ∃ U : Submodule 𝕜 H, finrank 𝕜 U = n - k ∧
      IsLUB {r | ∃ x ∈ U, ‖x‖ = 1 ∧ RCLike.re ⟪T x, x⟫_𝕜 = r} m} (hT.eigenvalues hn k) := by
  haveI : CompleteSpace H := FiniteDimensional.complete 𝕜 H
  haveI : ProperSpace H := FiniteDimensional.proper 𝕜 H
  let ι : Fin (k + 1) → Fin n := fun i => ⟨i, by omega⟩
  have hι : Function.Injective ι := fun i j h => Fin.ext (by simpa [ι] using h)
  have hlast : ι (Fin.last k) = k := Fin.ext rfl
  have htop : IsTop (LinearMap.toContinuousLinearMap T) k (fun i => hT.eigenvectorBasis hn (ι i))
      (fun i => hT.eigenvalues hn (ι i)) :=
    { orthonormal := (hT.eigenvectorBasis hn).orthonormal.comp _ hι
      eigen := fun i => hT.apply_eigenvectorBasis hn _
      antitone := fun i j hij => hT.eigenvalues_antitone hn hij
      top := fun μ v hv hμ ho => by
        have hμ : T v = (μ : 𝕜) • v := hμ
        obtain ⟨j, hj⟩ : ∃ j, (hT.eigenvectorBasis hn).repr v j ≠ 0 := by
          by_contra hcon
          push Not at hcon
          exact hv ((hT.eigenvectorBasis hn).repr.map_eq_zero_iff.1 (by ext j; exact hcon j))
        have h1 := hT.eigenvectorBasis_apply_self_apply hn v j
        rw [hμ, map_smul] at h1
        have h2 : (μ : 𝕜) = hT.eigenvalues hn j := mul_right_cancel₀ hj h1
        rw [RCLike.ofReal_inj.1 h2]
        refine hT.eigenvalues_antitone hn ?_
        rw [hlast]
        by_contra hlt
        push Not at hlt
        refine hj ?_
        rw [OrthonormalBasis.repr_apply_apply]
        exact ho ⟨j, by have : (j : ℕ) < k := hlt; omega⟩ }
  have hcomp : IsCompactOperator (LinearMap.toContinuousLinearMap T) :=
    (isCompactOperator_id (E := H)).clm_comp (LinearMap.toContinuousLinearMap T)
  have key := min_max_compact (T := LinearMap.toContinuousLinearMap T) hT hcomp htop
  simp only [hlast] at key
  refine ⟨key.1, ?_, ?_⟩
  · obtain ⟨U, -, hU, hm⟩ := key.2.1
    exact ⟨Uᗮ, by have := U.finrank_add_finrank_orthogonal; omega, hm⟩
  · rintro m ⟨U, hU, hm⟩
    refine key.2.2 ⟨Uᗮ, inferInstance, by have := U.finrank_add_finrank_orthogonal; omega, ?_⟩
    rw [Submodule.orthogonal_orthogonal]; exact hm

end Thousand.MinMax
