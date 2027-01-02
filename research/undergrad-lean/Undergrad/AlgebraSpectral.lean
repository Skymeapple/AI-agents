import Mathlib

/-! # Normal endomorphisms, pairs of quadratic forms, polar decomposition (entries 22-25) -/

open Module Module.End
open scoped InnerProductSpace ComplexConjugate

namespace Undergrad.NormalEndomorphisms

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

theorem adjoint_apply_of_eigen {T : E →ₗ[ℂ] E} (hT : IsStarNormal T) {μ : ℂ} {x : E}
    (hx : T x = μ • x) : LinearMap.adjoint T x = conj μ • x := by
  have hc : ∀ y, LinearMap.adjoint T (T y) = T (LinearMap.adjoint T y) := fun y =>
    congrArg (fun S : E →ₗ[ℂ] E => S y) hT.star_comm_self
  have h1 : ⟪LinearMap.adjoint T x - conj μ • x, LinearMap.adjoint T x - conj μ • x⟫_ℂ = 0 := by
    have h2 : ⟪LinearMap.adjoint T x, LinearMap.adjoint T x⟫_ℂ = conj μ * μ * ⟪x, x⟫_ℂ := by
      rw [LinearMap.adjoint_inner_right, ← hc, LinearMap.adjoint_inner_left, hx, inner_smul_left,
        inner_smul_right, mul_assoc]
    have h3 : ⟪LinearMap.adjoint T x, x⟫_ℂ = μ * ⟪x, x⟫_ℂ := by
      rw [LinearMap.adjoint_inner_left, hx, inner_smul_right]
    have h4 : ⟪x, LinearMap.adjoint T x⟫_ℂ = conj μ * ⟪x, x⟫_ℂ := by
      rw [LinearMap.adjoint_inner_right, hx, inner_smul_left]
    simp only [inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, h2, h3, h4,
      Complex.conj_conj]
    ring
  exact sub_eq_zero.1 (inner_self_eq_zero.1 h1)

theorem orthogonalFamily_eigenspaces {T : E →ₗ[ℂ] E} (hT : IsStarNormal T) :
    OrthogonalFamily ℂ (fun μ => eigenspace T μ) fun μ => (eigenspace T μ).subtypeₗᵢ := by
  rintro μ ν hμν ⟨v, hv⟩ ⟨w, hw⟩
  rw [mem_eigenspace_iff] at hv hw
  have h1 : ⟪v, T w⟫_ℂ = ν * ⟪v, w⟫_ℂ := by rw [hw, inner_smul_right]
  have h2 : ⟪v, T w⟫_ℂ = μ * ⟪v, w⟫_ℂ := by
    rw [← LinearMap.adjoint_inner_left, adjoint_apply_of_eigen hT hv, inner_smul_left,
      Complex.conj_conj]
  have h3 : (μ - ν) * ⟪v, w⟫_ℂ = 0 := by rw [sub_mul, ← h1, ← h2, sub_self]
  exact (mul_eq_zero.1 h3).resolve_left (sub_ne_zero.2 hμν)

theorem iSup_eigenspace_orthogonal {T : E →ₗ[ℂ] E} (hT : IsStarNormal T) :
    (⨆ μ, eigenspace T μ)ᗮ = ⊥ := by
  have hinv : ∀ w ∈ (⨆ μ, eigenspace T μ)ᗮ, T w ∈ (⨆ μ, eigenspace T μ)ᗮ := by
    intro w hw
    rw [← Submodule.iInf_orthogonal, Submodule.mem_iInf] at hw ⊢
    intro μ v hv
    have h1 := hw μ v hv
    rw [mem_eigenspace_iff] at hv
    rw [← LinearMap.adjoint_inner_left, adjoint_apply_of_eigen hT hv, inner_smul_left, h1, mul_zero]
  by_contra hne
  have : Nontrivial ↥(⨆ μ, eigenspace T μ)ᗮ := Submodule.nontrivial_iff_ne_bot.2 hne
  obtain ⟨μ, hμ⟩ := Module.End.exists_eigenvalue (T.restrict hinv)
  obtain ⟨⟨x, hx⟩, hx1, hx0⟩ := hμ.exists_hasEigenvector
  rw [mem_eigenspace_iff] at hx1
  have h1 : T x = μ • x := congrArg Subtype.val hx1
  have h2 : x ∈ ⨆ μ, eigenspace T μ := Submodule.mem_iSup_of_mem μ (mem_eigenspace_iff.2 h1)
  exact hx0 (Subtype.ext (inner_self_eq_zero.1 (hx x h2)))

/-- **Entry 22, diagonalization of normal endomorphisms (spectral theorem).** An endomorphism `T` of
a finite-dimensional Hermitian space commutes with its adjoint if and only if there is an orthonormal
basis of eigenvectors of `T`. -/
theorem isStarNormal_iff_exists_orthonormalBasis (T : E →ₗ[ℂ] E) :
    IsStarNormal T ↔ ∃ (b : OrthonormalBasis (Fin (finrank ℂ E)) ℂ E)
      (μ : Fin (finrank ℂ E) → ℂ), ∀ i, T (b i) = μ i • b i := by
  classical
  constructor
  · intro hT
    have hO : OrthogonalFamily ℂ (fun μ : Eigenvalues T => eigenspace T μ)
        fun μ => (eigenspace T μ).subtypeₗᵢ :=
      (orthogonalFamily_eigenspaces hT).comp Subtype.coe_injective
    have hI : DirectSum.IsInternal fun μ : Eigenvalues T => eigenspace T μ := by
      refine hO.isInternal_iff.2 ?_
      have := iSup_eigenspace_orthogonal hT
      change (⨆ μ : {μ // eigenspace T μ ≠ ⊥}, eigenspace T μ)ᗮ = ⊥
      rwa [iSup_ne_bot_subtype]
    exact ⟨hI.subordinateOrthonormalBasis rfl hO,
      fun i => ((hI.subordinateOrthonormalBasisIndex rfl i hO : Eigenvalues T) : ℂ),
      fun i => mem_eigenspace_iff.1 (hI.subordinateOrthonormalBasis_subordinate rfl i hO)⟩
  · rintro ⟨b, μ, h⟩
    have h1 : ∀ i, LinearMap.adjoint T (b i) = conj (μ i) • b i := by
      intro i
      refine InnerProductSpace.ext_inner_left_basis b.toBasis fun j => ?_
      rw [OrthonormalBasis.coe_toBasis, LinearMap.adjoint_inner_right, h, inner_smul_left,
        inner_smul_right, b.inner_eq_ite]
      split_ifs with hij
      · rw [hij]
      · simp
    refine ⟨b.toBasis.ext fun i => ?_⟩
    change LinearMap.adjoint T (T _) = T (LinearMap.adjoint T _)
    rw [OrthonormalBasis.coe_toBasis, h, h1, map_smul, map_smul, h, h1, smul_comm]

end Undergrad.NormalEndomorphisms

namespace Undergrad.PolarDecomposition

open Matrix
open scoped ComplexOrder MatrixOrder

variable {n : Type*} [Fintype n] [DecidableEq n]

/-- Polar decomposition over `ℝ` and `ℂ` at once. -/
theorem existsUnique_polar {𝕜 : Type*} [RCLike 𝕜] (A : GL n 𝕜) :
    ∃! p : Matrix.unitaryGroup n 𝕜 × Matrix n n 𝕜, p.2.PosDef ∧
      (A : Matrix n n 𝕜) = (p.1 : Matrix n n 𝕜) * p.2 := by
  have hAu : IsUnit (A : Matrix n n 𝕜) := A.isUnit
  have hdet : IsUnit (A : Matrix n n 𝕜).det := (Matrix.isUnit_iff_isUnit_det _).1 hAu
  set H : Matrix n n 𝕜 := (A : Matrix n n 𝕜)ᴴ * A with hH
  have hH0 : 0 ≤ H := (Matrix.posSemidef_conjTranspose_mul_self _).nonneg
  set P := CFC.sqrt H
  have hP0 : 0 ≤ P := CFC.sqrt_nonneg H
  have hPP : P * P = H := CFC.sqrt_mul_sqrt_self H hH0
  have hPdet : IsUnit P.det := by
    have h1 : P.det * P.det = H.det := by rw [← Matrix.det_mul, hPP]
    have h2 : IsUnit H.det := by
      rw [hH, Matrix.det_mul, Matrix.det_conjTranspose]
      exact hdet.star.mul hdet
    exact isUnit_of_mul_isUnit_left (h1 ▸ h2)
  have hPpd : P.PosDef := (Matrix.isStrictlyPositive_iff_posDef).1
    (IsStrictlyPositive.iff_of_unital.2 ⟨hP0, (Matrix.isUnit_iff_isUnit_det _).2 hPdet⟩)
  have hPh : Pᴴ = P := hPpd.1
  have hU : (A : Matrix n n 𝕜) * P⁻¹ ∈ Matrix.unitaryGroup n 𝕜 := by
    rw [Matrix.mem_unitaryGroup_iff', star_eq_conjTranspose, Matrix.conjTranspose_mul,
      Matrix.conjTranspose_nonsing_inv, hPh, Matrix.mul_assoc, ← Matrix.mul_assoc _ _ P⁻¹, ← hH,
      ← hPP, Matrix.mul_assoc P, Matrix.mul_nonsing_inv _ hPdet, Matrix.mul_one,
      Matrix.nonsing_inv_mul _ hPdet]
  refine ⟨(⟨_, hU⟩, P), ⟨hPpd, ?_⟩, ?_⟩
  · simp only
    rw [Matrix.mul_assoc, Matrix.nonsing_inv_mul _ hPdet, Matrix.mul_one]
  · rintro ⟨⟨U, hU'⟩, Q⟩ ⟨hQ, hA⟩
    simp only at hQ hA
    have h1 : Q * Q = H := by
      rw [hH, hA, Matrix.conjTranspose_mul, hQ.1, Matrix.mul_assoc, ← Matrix.mul_assoc Uᴴ,
        ← star_eq_conjTranspose U, Matrix.mem_unitaryGroup_iff'.1 hU', Matrix.one_mul]
    have h2 : P = Q := (CFC.sqrt_eq_iff H Q hH0 hQ.posSemidef.nonneg).2 h1
    refine Prod.ext (Subtype.ext ?_) h2.symm
    simp only
    rw [hA, h2, Matrix.mul_assoc, Matrix.mul_nonsing_inv _ (h2 ▸ hPdet), Matrix.mul_one]

/-- **Entry 24, polar decomposition in `GL(n, ℝ)`.** Every invertible real matrix `A` can be written
in exactly one way as `A = O S` with `O` orthogonal and `S` symmetric positive definite. -/
theorem polar_real (A : GL n ℝ) :
    ∃! p : Matrix.orthogonalGroup n ℝ × Matrix n n ℝ, p.2.PosDef ∧
      (A : Matrix n n ℝ) = (p.1 : Matrix n n ℝ) * p.2 :=
  existsUnique_polar A

/-- **Entry 25, polar decomposition in `GL(n, ℂ)`.** Every invertible complex matrix `A` can be
written in exactly one way as `A = U H` with `U` unitary and `H` Hermitian positive definite. -/
theorem polar_complex (A : GL n ℂ) :
    ∃! p : Matrix.unitaryGroup n ℂ × Matrix n n ℂ, p.2.PosDef ∧
      (A : Matrix n n ℂ) = (p.1 : Matrix n n ℂ) * p.2 :=
  existsUnique_polar A

end Undergrad.PolarDecomposition

namespace Undergrad.SimultaneousReduction

variable {V : Type*} [AddCommGroup V] [Module ℝ V] [FiniteDimensional ℝ V]

/-- **Entry 23, simultaneous diagonalization.** Let `Q₁, Q₂` be quadratic forms on a
finite-dimensional real vector space with `Q₁` positive definite. Then there is a basis in which
`Q₁ x = ∑ xᵢ²` and `Q₂ x = ∑ lᵢ xᵢ²`; that is, `Q₁`-orthonormal and `Q₂`-orthogonal. -/
theorem exists_basis_simultaneous (Q₁ Q₂ : QuadraticForm ℝ V) (h : Q₁.PosDef) :
    ∃ (b : Basis (Fin (finrank ℝ V)) ℝ V) (l : Fin (finrank ℝ V) → ℝ), ∀ x,
      Q₁ x = ∑ i, b.repr x i ^ 2 ∧ Q₂ x = ∑ i, l i * b.repr x i ^ 2 := by
  let B₁ := QuadraticMap.associated (R := ℝ) Q₁
  let B₂ := QuadraticMap.associated (R := ℝ) Q₂
  have hB₁ : ∀ x, B₁ x x = Q₁ x := fun x => QuadraticMap.associated_eq_self_apply ℝ Q₁ x
  have hB₂ : ∀ x, B₂ x x = Q₂ x := fun x => QuadraticMap.associated_eq_self_apply ℝ Q₂ x
  have hs₁ : ∀ x y, B₁ x y = B₁ y x := fun x y => (QuadraticMap.associated_isSymm ℝ Q₁ x y)
  have hs₂ : ∀ x y, B₂ x y = B₂ y x := fun x y => (QuadraticMap.associated_isSymm ℝ Q₂ x y)
  let core : InnerProductSpace.Core ℝ V :=
    { inner := fun x y => B₁ x y
      conj_inner_symm := fun x y => hs₁ y x
      re_inner_nonneg := fun x => by
        change 0 ≤ B₁ x x
        rw [hB₁]; exact h.nonneg x
      add_left := fun x y z => by simp
      smul_left := fun x y r => by simp
      definite := fun x hx => by
        by_contra h0
        exact (h x h0).ne' ((hB₁ x).symm.trans hx) }
  let _ : NormedAddCommGroup V := core.toNormedAddCommGroup
  let _ : InnerProductSpace ℝ V := InnerProductSpace.ofCore core.toCore
  have hin : ∀ x y : V, ⟪x, y⟫_ℝ = B₁ x y := fun x y => rfl
  let T : V →ₗ[ℝ] V := ((InnerProductSpace.toDual ℝ V).symm.toLinearEquiv.toLinearMap ∘ₗ
    LinearMap.toContinuousLinearMap.toLinearMap) ∘ₗ B₂
  have hT : ∀ x y, ⟪T x, y⟫_ℝ = B₂ x y := fun x y =>
    InnerProductSpace.toDual_symm_apply
  have hsym : T.IsSymmetric := fun x y => by
    rw [hT, real_inner_comm, hT, hs₂]
  let b := hsym.eigenvectorBasis rfl
  refine ⟨b.toBasis, hsym.eigenvalues rfl, fun x => ⟨?_, ?_⟩⟩
  · rw [← hB₁, ← hin, ← b.sum_inner_mul_inner x x]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [b.coe_toBasis_repr_apply, b.repr_apply_apply, real_inner_comm x, sq]
  · rw [← hB₂, ← hT, ← b.sum_inner_mul_inner]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [b.coe_toBasis_repr_apply, b.repr_apply_apply, hsym,
      hsym.apply_eigenvectorBasis, inner_smul_right, real_inner_comm x, sq, mul_assoc]
    rfl

end Undergrad.SimultaneousReduction
