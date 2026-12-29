import Mathlib

/-! Comparator challenge for `GAOStudy.MUBBridge`: statements verbatim, main theorems with `sorry`. -/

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

/-- OpenAI's bound implies the registry's `upper_five` (statement word for word). -/
theorem fc_mub_upper_five_of_oai (h : OAI.FamilyBound) :
    ∀ m : ℕ, FC.HasMUBs 6 m → m ≤ 5 := sorry

end GAOStudy.MUBBridge

