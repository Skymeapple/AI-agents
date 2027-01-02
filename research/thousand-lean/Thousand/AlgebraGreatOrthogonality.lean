import Mathlib.RepresentationTheory.Irreducible
import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Tactic

/-! # The great orthogonality theorem (Schur orthogonality for matrix elements) -/

open Matrix Representation
open scoped ComplexConjugate

namespace Thousand.AlgebraGreatOrthogonality

variable {G : Type*} [Group G] {ι κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ] [DecidableEq κ]

/-- The representation on `ℂ ^ ι` given by a unitary matrix representation `D` of `G`. -/
noncomputable def matrixRep (D : G →* unitaryGroup ι ℂ) : Representation ℂ G (ι → ℂ) where
  toFun g := toLin' (D g : Matrix ι ι ℂ)
  map_one' := by simp; rfl
  map_mul' g h := by simp [toLin'_mul]; rfl

theorem matrixRep_apply (D : G →* unitaryGroup ι ℂ) (g : G) :
    matrixRep D g = toLin' (D g : Matrix ι ι ℂ) := rfl

/-- The average (without the factor `1 / |G|`) of `D' g * X * (D g)⁻¹` over the group. -/
noncomputable def avg [Fintype G] (D : G →* unitaryGroup ι ℂ) (D' : G →* unitaryGroup κ ℂ)
    (X : Matrix κ ι ℂ) : Matrix κ ι ℂ :=
  ∑ g, (D' g : Matrix κ κ ℂ) * X * (D g : Matrix ι ι ℂ)ᴴ

theorem conjTranspose_mul_self (D : G →* unitaryGroup ι ℂ) (g : G) :
    (D g : Matrix ι ι ℂ)ᴴ * (D g : Matrix ι ι ℂ) = 1 := (mem_unitaryGroup_iff').1 (D g).2

theorem avg_mul [Fintype G] (D : G →* unitaryGroup ι ℂ) (D' : G →* unitaryGroup κ ℂ)
    (X : Matrix κ ι ℂ) (h : G) :
    avg D D' X * (D h : Matrix ι ι ℂ) = (D' h : Matrix κ κ ℂ) * avg D D' X := by
  rw [avg, Matrix.sum_mul, Matrix.mul_sum, ← Equiv.sum_comp (Equiv.mulLeft h)]
  refine Finset.sum_congr rfl fun g _ => ?_
  simp only [Equiv.coe_mulLeft, map_mul, Submonoid.coe_mul, conjTranspose_mul]
  rw [Matrix.mul_assoc, Matrix.mul_assoc (D g : Matrix ι ι ℂ)ᴴ, conjTranspose_mul_self]
  simp only [Matrix.mul_assoc, Matrix.mul_one]

/-- The averaged matrix as an intertwining map. -/
noncomputable def avgMap [Fintype G] (D : G →* unitaryGroup ι ℂ) (D' : G →* unitaryGroup κ ℂ)
    (X : Matrix κ ι ℂ) : IntertwiningMap (matrixRep D) (matrixRep D') where
  toLinearMap := toLin' (avg D D' X)
  isIntertwining' g := by
    rw [matrixRep_apply, matrixRep_apply, ← toLin'_mul, ← toLin'_mul, avg_mul]

theorem avg_single_apply [Fintype G] (D : G →* unitaryGroup ι ℂ) (D' : G →* unitaryGroup κ ℂ)
    (n m : ι) (n' m' : κ) :
    avg D D' (Matrix.single m' m 1) n' n =
      ∑ g, conj ((D g : Matrix ι ι ℂ) n m) * (D' g : Matrix κ κ ℂ) n' m' := by
  rw [avg, Matrix.sum_apply]
  refine Finset.sum_congr rfl fun g _ => ?_
  rw [Matrix.mul_assoc, Matrix.mul_apply, Finset.sum_eq_single m']
  · rw [Matrix.single_mul_apply_same, conjTranspose_apply, one_mul, mul_comm]; rfl
  · intro b _ hb
    have : (Matrix.single m' m (1 : ℂ) * (D g : Matrix ι ι ℂ)ᴴ) b n = 0 := by
      simp [Matrix.mul_apply, Matrix.single_apply, hb.symm]
    rw [this, mul_zero]
  · simp

/-- Q7433034, **Great orthogonality theorem**, inequivalent case: the matrix elements of two
inequivalent irreducible unitary representations of a finite group are orthogonal. -/
theorem orthogonality_ne [Fintype G] (D : G →* unitaryGroup ι ℂ) (D' : G →* unitaryGroup κ ℂ)
    (hD : (matrixRep D).IsIrreducible) (hD' : (matrixRep D').IsIrreducible)
    (hne : IsEmpty ((matrixRep D).Equiv (matrixRep D'))) (n m : ι) (n' m' : κ) :
    ∑ g, conj ((D g : Matrix ι ι ℂ) n m) * (D' g : Matrix κ κ ℂ) n' m' = 0 := by
  have h : avgMap D D' (Matrix.single m' m 1) = 0 := Subsingleton.elim _ _
  have h1 : toLin' (avg D D' (Matrix.single m' m 1)) = 0 :=
    congrArg IntertwiningMap.toLinearMap h
  rw [← avg_single_apply, (LinearEquiv.map_eq_zero_iff toLin').1 h1, Matrix.zero_apply]

/-- Q7433034, **Great orthogonality theorem**, case of one irreducible unitary representation `D` of
dimension `l`: `∑ g, conj (D g n m) * D g n' m' = |G| / l` if `n = n'` and `m = m'`, and `0` otherwise. -/
theorem orthogonality_self [Fintype G] (D : G →* unitaryGroup ι ℂ)
    (hD : (matrixRep D).IsIrreducible) (n m n' m' : ι) :
    ∑ g, conj ((D g : Matrix ι ι ℂ) n m) * (D g : Matrix ι ι ℂ) n' m' =
      if n = n' ∧ m = m' then (Fintype.card G : ℂ) / Fintype.card ι else 0 := by
  obtain ⟨c, hc⟩ := (IsIrreducible.algebraMap_intertwiningMap_bijective_of_isAlgClosed
    (ρ := matrixRep D)).2 (avgMap D D (Matrix.single m' m 1))
  have h1 : toLin' (avg D D (Matrix.single m' m 1)) = toLin' (c • (1 : Matrix ι ι ℂ)) := by
    rw [map_smul, toLin'_one]
    exact (congrArg IntertwiningMap.toLinearMap hc).symm
  have h2 : avg D D (Matrix.single m' m 1) = c • (1 : Matrix ι ι ℂ) := toLin'.injective h1
  have h3 : (avg D D (Matrix.single m' m 1)).trace = Fintype.card G * if m = m' then 1 else 0 := by
    rw [avg, trace_sum]
    have : ∀ g ∈ Finset.univ, ((D g : Matrix ι ι ℂ) * Matrix.single m' m 1 *
        (D g : Matrix ι ι ℂ)ᴴ).trace = if m = m' then 1 else 0 := by
      intro g _
      rw [trace_mul_comm, ← Matrix.mul_assoc, conjTranspose_mul_self, Matrix.one_mul]
      split_ifs with h
      · subst h; simp
      · exact trace_single_eq_of_ne _ _ _ (Ne.symm h)
    rw [Finset.sum_congr rfl this]; simp
  rw [h2, trace_smul, trace_one, smul_eq_mul] at h3
  have hl : (Fintype.card ι : ℂ) ≠ 0 := by
    have : Nonempty ι := ⟨n⟩
    exact_mod_cast Fintype.card_ne_zero
  rw [← avg_single_apply, h2]
  change c * (1 : Matrix ι ι ℂ) n' n = _
  rw [Matrix.one_apply]
  have h4 : c = Fintype.card G * (if m = m' then 1 else 0) / Fintype.card ι := by
    rw [← h3]; field_simp
  rw [h4]
  by_cases h : n = n' <;> by_cases h' : m = m' <;> simp [h, h', eq_comm]

/-- Q7433034, **Great orthogonality theorem**: let `D i` be pairwise inequivalent irreducible unitary
matrix representations of a finite group `G`, of dimensions `l i`. Then
`∑ g, conj (D i g n m) * D j g n' m'` is `|G| / l i` if `i = j`, `n = n'`, `m = m'`, and `0` otherwise. -/
theorem great_orthogonality [Fintype G] {I : Type*} [DecidableEq I] (l : I → ℕ)
    (D : ∀ i, G →* unitaryGroup (Fin (l i)) ℂ) (hD : ∀ i, (matrixRep (D i)).IsIrreducible)
    (hne : ∀ i j, i ≠ j → IsEmpty ((matrixRep (D i)).Equiv (matrixRep (D j))))
    (i j : I) (n m : Fin (l i)) (n' m' : Fin (l j)) :
    ∑ g, conj ((D i g : Matrix _ _ ℂ) n m) * (D j g : Matrix _ _ ℂ) n' m' =
      if (⟨i, n, m⟩ : Σ i, Fin (l i) × Fin (l i)) = ⟨j, n', m'⟩ then (Fintype.card G : ℂ) / l i
      else 0 := by
  by_cases h : i = j
  · subst h
    rw [orthogonality_self (D i) (hD i)]
    simp
  · rw [orthogonality_ne _ _ (hD i) (hD j) (hne i j h), if_neg]
    intro h'
    exact h (congrArg Sigma.fst h')

end Thousand.AlgebraGreatOrthogonality
