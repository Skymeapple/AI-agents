import Mathlib

/-! # Undergraduate linear algebra: systems, kernels lemma, bilinear forms, algebras

Entries 1, 7, 10, 18, 21. -/

open Module Polynomial

namespace Undergrad.LinearSystems

variable {K m n : Type*} [Field K] [Fintype n] [Finite m]

/-- The augmented matrix `(A | b)` of the linear system `A x = b`. -/
def augmented (A : Matrix m n K) (b : m → K) : Matrix m (n ⊕ Unit) K :=
  Matrix.fromCols A (Matrix.replicateCol Unit b)

/-- **Entry 1, Rouché–Capelli.** A linear system `A x = b` over a field has a solution if and only
if the rank of the augmented matrix `(A | b)` equals the rank of `A`. -/
theorem exists_solution_iff_rank (A : Matrix m n K) (b : m → K) :
    (∃ x, A.mulVec x = b) ↔ (augmented A b).rank = A.rank := by
  have hcol : Set.range (augmented A b).col = insert b (Set.range A.col) := by
    ext v
    constructor
    · rintro ⟨i | i, rfl⟩
      · exact Or.inr ⟨i, rfl⟩
      · exact Or.inl rfl
    · rintro (rfl | ⟨i, rfl⟩)
      · exact ⟨Sum.inr (), rfl⟩
      · exact ⟨Sum.inl i, rfl⟩
  have := Fintype.ofFinite m
  rw [← Matrix.finrank_span_range_col, ← Matrix.finrank_span_range_col, hcol]
  have h1 : (∃ x, A.mulVec x = b) ↔ b ∈ Submodule.span K (Set.range A.col) := by
    rw [← Matrix.range_mulVecLin]; rfl
  rw [h1]
  constructor
  · intro h
    rw [Submodule.span_insert_eq_span h]
  · intro h
    have := Submodule.eq_of_le_of_finrank_eq
      (Submodule.span_mono (Set.subset_insert b (Set.range A.col))) h.symm
    rw [this]
    exact Submodule.subset_span (Set.mem_insert _ _)

omit [Finite m] in
/-- **Entry 1.** The solutions of the homogeneous system `A x = 0` in `n` unknowns form a subspace
of dimension `n - rank A`. -/
theorem finrank_solutions_add_rank (A : Matrix m n K) :
    finrank K (LinearMap.ker A.mulVecLin) + A.rank = Fintype.card n := by
  have := LinearMap.finrank_range_add_finrank_ker A.mulVecLin
  rw [Module.finrank_fintype_fun_eq_card] at this
  rw [Matrix.finrank_range_mulVecLin] at this
  omega

omit [Finite m] in
/-- **Entry 1.** The solution set of a solvable system is a translate of the space of solutions of
the homogeneous system. -/
theorem solutions_eq_translate (A : Matrix m n K) {b : m → K} {x₀ : n → K}
    (h : A.mulVec x₀ = b) :
    {x | A.mulVec x = b} = {x | ∃ y ∈ LinearMap.ker A.mulVecLin, x = x₀ + y} := by
  ext x
  constructor
  · intro hx
    refine ⟨x - x₀, ?_, by abel⟩
    simp only [Set.mem_ofPred_eq] at hx
    simp [Matrix.mulVec_sub, hx, h]
  · rintro ⟨y, hy, rfl⟩
    simp only [LinearMap.mem_ker, Matrix.mulVecLin_apply] at hy
    simp [Matrix.mulVec_add, hy, h]

end Undergrad.LinearSystems

namespace Undergrad.KernelsLemma

variable {R M ι : Type*} [CommRing R] [AddCommGroup M] [Module R M]

/-- Sum part of the kernels lemma. -/
theorem iSup_ker_aeval_eq (f : End R M) (s : Finset ι) (p : ι → R[X])
    (hp : (s : Set ι).Pairwise fun i j => IsCoprime (p i) (p j)) :
    ⨆ i ∈ s, LinearMap.ker (aeval f (p i)) = LinearMap.ker (aeval f (∏ i ∈ s, p i)) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [Module.End.one_eq_id]
  | insert a s ha ih =>
    rw [Finset.iSup_insert, Finset.prod_insert ha, ih (hp.mono (by simp)),
      sup_ker_aeval_eq_ker_aeval_mul_of_coprime]
    exact IsCoprime.prod_right fun i hi =>
      hp (by simp) (by simp [hi]) (by rintro rfl; exact ha hi)

/-- Independence part of the kernels lemma. -/
theorem iSupIndep_ker_aeval (f : End R M) (p : ι → R[X])
    (hp : Pairwise fun i j => IsCoprime (p i) (p j)) :
    iSupIndep fun i => LinearMap.ker (aeval f (p i)) := by
  classical
  rw [iSupIndep_iff_finsetSum_eq_zero_imp_eq_zero]
  intro s v hv hs i hi
  have h1 : aeval f (∏ j ∈ s.erase i, p j) (v i) = 0 := by
    have h2 := congrArg (aeval f (∏ j ∈ s.erase i, p j)) hs
    rw [map_sum, map_zero, Finset.sum_eq_single_of_mem i hi] at h2
    · exact h2
    · intro j hj hji
      rw [← Finset.prod_erase_mul _ _ (Finset.mem_erase.2 ⟨hji, hj⟩), map_mul, mul_apply_eq_comp,
        LinearMap.mem_ker.1 (hv j hj), map_zero]
  have h3 : IsCoprime (p i) (∏ j ∈ s.erase i, p j) :=
    IsCoprime.prod_right fun j hj => hp (Finset.ne_of_mem_erase hj).symm
  exact Submodule.disjoint_def.1 (disjoint_ker_aeval_of_isCoprime f h3) _ (hv i hi) h1

/-- **Entry 7, kernels lemma (lemme des noyaux).** Let `f` be an endomorphism of a module and let
`p i` be finitely many pairwise coprime polynomials. Then the kernel of `(∏ i, p i)(f)` is the
direct sum of the kernels of the `p i (f)`. -/
theorem kernels_lemma [Fintype ι] (f : End R M) (p : ι → R[X])
    (hp : Pairwise fun i j => IsCoprime (p i) (p j)) :
    (iSupIndep fun i => LinearMap.ker (aeval f (p i))) ∧
      ⨆ i, LinearMap.ker (aeval f (p i)) = LinearMap.ker (aeval f (∏ i, p i)) :=
  ⟨iSupIndep_ker_aeval f p hp, by
    simpa using iSup_ker_aeval_eq f Finset.univ p (hp.set_pairwise _)⟩

/-- **Entry 7, kernels lemma for an annihilating polynomial.** If moreover `(∏ i, p i)(f) = 0`, the
whole space is the internal direct sum of the kernels of the `p i (f)`. -/
theorem isInternal_ker_aeval [Fintype ι] [DecidableEq ι] (f : End R M) (p : ι → R[X])
    (hp : Pairwise fun i j => IsCoprime (p i) (p j)) (h0 : aeval f (∏ i, p i) = 0) :
    DirectSum.IsInternal fun i => LinearMap.ker (aeval f (p i)) := by
  rw [DirectSum.isInternal_submodule_iff_iSupIndep_and_iSup_eq_top]
  refine ⟨iSupIndep_ker_aeval f p hp, ?_⟩
  rw [(kernels_lemma f p hp).2, h0, LinearMap.ker_zero]

end Undergrad.KernelsLemma

namespace Undergrad.BilinearRank

variable {K V ι : Type*} [Field K] [AddCommGroup V] [Module K V] 

/-- **Entry 21.** The rank of a bilinear form `B` on a vector space `V`: the dimension of the image
of the map `V → V*`, `x ↦ B x ·`. -/
noncomputable def rank (B : LinearMap.BilinForm K V) : ℕ := finrank K (LinearMap.range B)

/-- **Entry 21.** In any basis, the rank of a bilinear form is the rank of its Gram matrix. -/
theorem rank_eq_rank_toMatrix [Fintype ι] [DecidableEq ι] (b : Basis ι K V)
    (B : LinearMap.BilinForm K V) : rank B = (LinearMap.BilinForm.toMatrix b B).rank := by
  have h : LinearMap.toMatrix b b.dualBasis B = (LinearMap.BilinForm.toMatrix b B).transpose := by
    ext i j
    simp [LinearMap.toMatrix_apply, LinearMap.BilinForm.toMatrix_apply]
  rw [← Matrix.rank_transpose, ← h, rank,
    Matrix.rank_eq_finrank_range_toLin _ b.dualBasis b, Matrix.toLin_toMatrix]

/-- **Entry 21.** The rank does not depend on the side: `B` and its flip have the same rank. -/
theorem rank_flip [FiniteDimensional K V] (B : LinearMap.BilinForm K V) :
    rank B.flip = rank B := by
  classical
  let b := finBasis K V
  rw [rank_eq_rank_toMatrix b, rank_eq_rank_toMatrix b, ← Matrix.rank_transpose]
  congr 1

/-- **Entry 21.** Rank plus dimension of the (left) kernel `{x | ∀ y, B x y = 0}` is `dim V`. -/
theorem rank_add_finrank_ker [FiniteDimensional K V] (B : LinearMap.BilinForm K V) :
    rank B + finrank K (LinearMap.ker B) = finrank K V :=
  LinearMap.finrank_range_add_finrank_ker B

/-- **Entry 21.** A bilinear form on a finite-dimensional space is nondegenerate if and only if its
rank is the dimension of the space. -/
theorem nondegenerate_iff_rank_eq [FiniteDimensional K V] (B : LinearMap.BilinForm K V) :
    B.Nondegenerate ↔ rank B = finrank K V := by
  have h := rank_add_finrank_ker B
  rw [LinearMap.BilinForm.nondegenerate_iff_ker_eq_bot, ← Submodule.finrank_eq_zero (R := K)]
  omega

end Undergrad.BilinearRank

namespace Undergrad.Algebras

/-- **Entry 18.** An algebra over a commutative ring `R` (not assumed associative, commutative or
unital): an `R`-module with a distributive multiplication which is compatible with scalars,
`(r • x) * y = r • (x * y) = x * (r • y)`. -/
class NonAssocAlgebra (R A : Type*) [CommRing R] [NonUnitalNonAssocRing A] : Type _
    extends Module R A, IsScalarTower R A A, SMulCommClass R A A

variable {R A : Type*} [CommRing R]

/-- **Entry 18.** Every associative unital algebra is an algebra in this sense. -/
instance ofAlgebra [Ring A] [Algebra R A] : NonAssocAlgebra R A where

/-- **Entry 18.** Every Lie algebra is an algebra in this sense, with the bracket as product: the
bracket is `R`-bilinear. This is the standard example which is not associative. -/
theorem lie_bilinear [LieRing A] [LieAlgebra R A] (r : R) (x y : A) :
    ⁅r • x, y⁆ = r • ⁅x, y⁆ ∧ ⁅x, r • y⁆ = r • ⁅x, y⁆ := ⟨smul_lie r x y, lie_smul r x y⟩

/-- The module `A` equipped with the product given by a bilinear map `μ`. -/
@[nolint unusedArguments]
def OfBilinear [AddCommGroup A] [Module R A] (_μ : A →ₗ[R] A →ₗ[R] A) : Type _ := A

section
variable [AddCommGroup A] [Module R A] (μ : A →ₗ[R] A →ₗ[R] A)

instance : AddCommGroup (OfBilinear μ) := inferInstanceAs (AddCommGroup A)
instance : Module R (OfBilinear μ) := inferInstanceAs (Module R A)
instance : Mul (OfBilinear μ) := ⟨fun x y => (μ : A → A →ₗ[R] A) x y⟩

/-- **Entry 18.** An algebra structure on an `R`-module is the same thing as a bilinear product:
any bilinear map `μ : A × A → A` makes `A` into an algebra, with `x * y = μ x y`. -/
instance : NonUnitalNonAssocRing (OfBilinear μ) where
  left_distrib x y z := map_add ((μ : A → A →ₗ[R] A) x) y z
  right_distrib x y z := congrArg (fun g : A →ₗ[R] A => g z) (map_add μ x y)
  zero_mul x := congrArg (fun g : A →ₗ[R] A => g x) (map_zero μ)
  mul_zero x := map_zero ((μ : A → A →ₗ[R] A) x)

/-- **Entry 18.** The algebra structure given by a bilinear product. -/
instance instOfBilinear : NonAssocAlgebra R (OfBilinear μ) where
  smul_assoc r x y := congrArg (fun g : A →ₗ[R] A => g y) (map_smul μ r x)
  smul_comm r x y := (map_smul ((μ : A → A →ₗ[R] A) x) r y).symm
end

/-- **Entry 18.** Conversely the product of any algebra is a bilinear map, and the algebra is
recovered from it. -/
theorem exists_bilinear [NonUnitalNonAssocRing A] [NonAssocAlgebra R A] :
    ∃! μ : A →ₗ[R] A →ₗ[R] A, ∀ x y, μ x y = x * y :=
  ⟨LinearMap.mul R A, fun _ _ => rfl, fun ν hν => by ext x y; simp [hν]⟩

end Undergrad.Algebras

namespace Undergrad.EndExp

open NormedSpace

variable {𝕂 E ι : Type*} [RCLike 𝕂] [NormedAddCommGroup E] [NormedSpace 𝕂 E]
  [FiniteDimensional 𝕂 E] [Fintype ι] [DecidableEq ι]

/-- **Entry 10.** The exponential of an endomorphism `f` of a finite-dimensional real or complex
vector space. -/
noncomputable def endExp (f : End 𝕂 E) : End 𝕂 E := (exp (LinearMap.toContinuousLinearMap f) : E →L[𝕂] E)

/-- **Entry 10.** `exp f = ∑ fⁿ / n!`, the series converging at every vector. -/
theorem hasSum_endExp (f : End 𝕂 E) (x : E) :
    HasSum (fun n : ℕ => (n.factorial⁻¹ : 𝕂) • (f ^ n) x) (endExp f x) := by
  have : CompleteSpace E := FiniteDimensional.completeSpace 𝕂 E
  have h := (exp_series_hasSum_exp' (𝕂 := 𝕂) (LinearMap.toContinuousLinearMap f)).mapL
    (ContinuousLinearMap.apply 𝕂 E x)
  refine h.congr_fun fun n => ?_
  have h1 : ((LinearMap.toContinuousLinearMap f) ^ n : E →L[𝕂] E) x = (f ^ n) x := by
    induction n with
    | zero => simp
    | succ n ih => simp [pow_succ', ih]
  simp [h1]

/-- **Entry 10.** The matrix of `exp f` is the exponential of the matrix of `f`. -/
theorem toMatrix_endExp (b : Basis ι 𝕂 E) (f : End 𝕂 E) :
    LinearMap.toMatrix b b (endExp f) = exp (LinearMap.toMatrix b b f) := by
  have : CompleteSpace E := FiniteDimensional.completeSpace 𝕂 E
  let φ : (E →L[𝕂] E) →+* Matrix ι ι 𝕂 :=
    ((LinearMap.toMatrixAlgEquiv b : End 𝕂 E ≃ₐ[𝕂] _) : End 𝕂 E →+* _).comp
      ContinuousLinearMap.toLinearMapRingHom
  have hφ : Continuous φ :=
    LinearMap.continuous_of_finiteDimensional
      ((LinearMap.toMatrix b b).toLinearMap ∘ₗ ContinuousLinearMap.coeLM 𝕂)
  let _ := NormedAlgebra.restrictScalars ℚ 𝕂 (E →L[𝕂] E)
  open scoped Matrix.Norms.Operator in
  exact map_exp φ hφ (LinearMap.toContinuousLinearMap f)

/-- **Entry 10.** `exp (f + g) = exp f ∘ exp g` when `f` and `g` commute. -/
theorem endExp_add {f g : End 𝕂 E} (h : Commute f g) : endExp (f + g) = endExp f * endExp g := by
  have : CompleteSpace E := FiniteDimensional.completeSpace 𝕂 E
  let _ := NormedAlgebra.restrictScalars ℚ 𝕂 (E →L[𝕂] E)
  have h' : Commute (LinearMap.toContinuousLinearMap f) (LinearMap.toContinuousLinearMap g) := by
    ext x; exact congrArg (fun k : End 𝕂 E => k x) h
  simp only [endExp, map_add, exp_add_of_commute h']
  rfl

/-- **Entry 10.** `t ↦ exp (t f) x₀` is a solution of `x' = f x`, `x 0 = x₀`. -/
theorem hasDerivAt_endExp (f : End 𝕂 E) (x₀ : E) (t : 𝕂) :
    HasDerivAt (fun t : 𝕂 => endExp (t • f) x₀) (f (endExp (t • f) x₀)) t ∧
      endExp ((0 : 𝕂) • f) x₀ = x₀ := by
  have : CompleteSpace E := FiniteDimensional.completeSpace 𝕂 E
  constructor
  · have h := (hasDerivAt_exp_smul_const' (𝕂 := 𝕂) (LinearMap.toContinuousLinearMap f) t).clm_apply
      (hasDerivAt_const t x₀)
    simpa [endExp] using h
  · simp [endExp]

end Undergrad.EndExp
