import Mathlib

/-!
# Mutually unbiased bases in dimension 6: OpenAI's bound implies the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/MUBSix.lean`, `fourier_and_family_bound`, second
conjunct: at most `5` mutually unbiased orthonormal bases of `ℂ⁶` exist (`Attainable n → n ≤ 5`).

formal-conjectures, `OpenQuantumProblems/13.lean` (commit `017f9f7`, marked solved citing OpenAI):
`mutuallyUnbiasedBases_dim6_bounds.variants.upper_five`, which says
`∀ m, HasMUBs 6 m → m ≤ 5`. The registry represents bases as unitary matrices, through their
columns.

The columns of a unitary matrix form an orthonormal basis of `ℂ⁶`. Their inner products are
the entries of the registry's `relativeUnitary`.
-/

open scoped BigOperators ComplexConjugate

namespace GAOStudy.MUBBridge

/- OpenAI, verbatim (the definitions used by the second conjunct). -/
namespace OAI

noncomputable section

abbrev Coord := Fin 6

abbrev Space := EuclideanSpace ℂ Coord

abbrev Basis := OrthonormalBasis Coord ℂ Space

def IsMUBFamily {n : ℕ} (B : Fin n → Basis) : Prop :=
  ∀ r s, r ≠ s → ∀ i j,
    Complex.normSq (inner ℂ (B r i) (B s j)) = (1 : ℝ) / 6

def Attainable (n : ℕ) : Prop := ∃ B : Fin n → Basis, IsMUBFamily B

def FamilyBound : Prop := ∀ n : ℕ, Attainable n → n ≤ 5

end

end OAI

/- formal-conjectures, verbatim. -/
namespace FC

abbrev UMat (d : ℕ) := ↥(Matrix.unitaryGroup (Fin d) ℂ)

def relativeUnitary {d : ℕ} (U V : UMat d) : Matrix (Fin d) (Fin d) ℂ :=
  star (U : Matrix (Fin d) (Fin d) ℂ) * (V : Matrix (Fin d) (Fin d) ℂ)

def IsUnbiased {d : ℕ} (U V : UMat d) : Prop :=
  ∀ i j : Fin d, ‖relativeUnitary U V i j‖ ^ (2 : ℕ) = (d : ℝ)⁻¹

def IsMUBFamily {d k : ℕ} (B : Fin k → UMat d) : Prop :=
  Pairwise fun m n => IsUnbiased (B m) (B n)

def HasMUBs (d k : ℕ) : Prop :=
  ∃ B : Fin k → UMat d, IsMUBFamily B

end FC

/-- The columns of a matrix, as vectors of `ℂ⁶`. -/
noncomputable def col (U : Matrix (Fin 6) (Fin 6) ℂ) (j : Fin 6) : OAI.Space :=
  WithLp.toLp 2 (fun i => U i j)

theorem inner_col (U V : Matrix (Fin 6) (Fin 6) ℂ) (i j : Fin 6) :
    inner ℂ (col U i) (col V j) = (star U * V) i j := by
  simp only [col, EuclideanSpace.inner_toLp_toLp, Matrix.mul_apply, Matrix.star_apply,
    dotProduct, Pi.star_apply, RCLike.star_def]
  exact Finset.sum_congr rfl fun k _ => mul_comm _ _

theorem orthonormal_col (U : FC.UMat 6) : Orthonormal ℂ (col (U : Matrix (Fin 6) (Fin 6) ℂ)) := by
  rw [orthonormal_iff_ite]
  intro i j
  rw [inner_col, Matrix.UnitaryGroup.star_mul_self, Matrix.one_apply]

/-- The orthonormal basis given by the columns of a unitary matrix. -/
noncomputable def toBasis (U : FC.UMat 6) : OAI.Basis :=
  (basisOfOrthonormalOfCardEqFinrank (orthonormal_col U)
    (by simp)).toOrthonormalBasis (by
      rw [coe_basisOfOrthonormalOfCardEqFinrank]; exact orthonormal_col U)

theorem toBasis_apply (U : FC.UMat 6) (j : Fin 6) : toBasis U j = col U j := by
  simp [toBasis]

/-- OpenAI's bound implies the registry's `upper_five` (statement word for word). -/
theorem fc_mub_upper_five_of_oai (h : OAI.FamilyBound) :
    ∀ m : ℕ, FC.HasMUBs 6 m → m ≤ 5 := by
  rintro m ⟨B, hB⟩
  refine h m ⟨fun r => toBasis (B r), fun r s hrs i j => ?_⟩
  rw [toBasis_apply, toBasis_apply, inner_col, Complex.normSq_eq_norm_sq]
  have := hB hrs i j
  simp only [FC.relativeUnitary] at this
  rw [this]
  norm_num

end GAOStudy.MUBBridge
