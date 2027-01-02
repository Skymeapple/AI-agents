import Mathlib

/-! Comparator challenge for `GAOStudy.SensitivityBridge`: statements verbatim, main theorems with `sorry`. -/

/-!
# The strong sensitivity conjecture: OpenAI's separation refutes the registry's statement

OpenAI, `openai/math/lean/ComparatorChallenges/SensitivitySeparation.lean` (family 132):
`quantitative_separation`. For every `d ≥ 1` there is a non-constant Boolean function with
`bs(f)/s(f)² ≥ 2^d / (4(d+2)²)`.

formal-conjectures, `Paper/StrongSensitivityConjecture.lean` (commit `017f9f7`, marked solved
citing OpenAI): `strong_sensitivity_conjecture`, which says `bs(f) ≤ s(f)²` fails for some `f`.

The two sides define sensitivity and block sensitivity separately. OpenAI requires sensitive blocks
to be nonempty, and the registry does not. Flipping an empty block changes nothing, though, so the
definitions agree (`sensitivity_eq`, `blockSensitivity_eq`). With `d = 20`, OpenAI's ratio exceeds
`1`, which refutes the bound.
-/

namespace GAOStudy.SensitivityBridge

/- OpenAI, verbatim. -/
namespace OAI

noncomputable section

open scoped Classical

def flip {I : Type} (x : I → Bool) (B : Finset I) : I → Bool :=
  fun i => if i ∈ B then !(x i) else x i

def sensitivityAt {I : Type} [Fintype I]
    (f : (I → Bool) → Bool) (x : I → Bool) : ℕ :=
  (Finset.univ.filter fun i => f (flip x {i}) ≠ f x).card

def sensitivity {I : Type} [Fintype I] (f : (I → Bool) → Bool) : ℕ :=
  Finset.univ.sup (sensitivityAt f)

def blockSensitivityAt {I : Type} [Fintype I]
    (f : (I → Bool) → Bool) (x : I → Bool) : ℕ :=
  Finset.univ.sup fun blocks : Finset (Finset I) =>
    if (∀ A ∈ blocks, ∀ B ∈ blocks, A ≠ B → Disjoint A B) ∧
        (∀ B ∈ blocks, B.Nonempty ∧ f (flip x B) ≠ f x)
    then blocks.card else 0

def blockSensitivity {I : Type} [Fintype I] (f : (I → Bool) → Bool) : ℕ :=
  Finset.univ.sup (blockSensitivityAt f)

def QuantitativeSeparation : Prop := ∀ (d : ℕ) (_hd : 1 ≤ d),
    ∃ (n : ℕ) (f : (Fin n → Bool) → Bool),
      0 < n ∧ f (fun _ => false) = false ∧
      (∃ x y : Fin n → Bool, f x ≠ f y) ∧
      (2 : ℝ) ^ d / (4 * ((d : ℝ) + 2) ^ 2) ≤
        (blockSensitivity f : ℝ) / (sensitivity f : ℝ) ^ 2

end

end OAI

/- formal-conjectures, verbatim. -/
namespace FC

open Finset Function

section Sensitivity

variable {n : ℕ}

def flip (x : Fin n → Bool) (B : Finset (Fin n)) : Fin n → Bool :=
  fun i => if i ∈ B then !(x i) else x i

def sensitivityAt (f : (Fin n → Bool) → Bool) (x : Fin n → Bool) : ℕ :=
  #{i | f (flip x {i}) ≠ f x}

def sensitivity (f : (Fin n → Bool) → Bool) : ℕ :=
  univ.sup (sensitivityAt f)

def IsValidBlockConfig (f : (Fin n → Bool) → Bool) (x : Fin n → Bool)
    (cB : Finset (Finset (Fin n))) : Prop :=
  (cB : Set (Finset (Fin n))).PairwiseDisjoint id ∧
  ∀ B ∈ cB, f (flip x B) ≠ f x

noncomputable def blockSensitivityAt (f : (Fin n → Bool) → Bool) (x : Fin n → Bool) : ℕ :=
  open scoped Classical in
  Finset.sup {cB | IsValidBlockConfig f x cB} card

noncomputable def blockSensitivity (f : (Fin n → Bool) → Bool) : ℕ :=
  univ.sup (blockSensitivityAt f)

def strong_sensitivity_conjecture : Prop :=
    ¬ ∀ (n : ℕ) (f : (Fin n → Bool) → Bool), blockSensitivity f ≤ sensitivity f ^ 2

end Sensitivity

end FC

variable {n : ℕ}

/-- OpenAI's quantitative separation refutes the strong sensitivity conjecture, in the
registry's formulation. -/
theorem fc_strong_sensitivity_of_oai (h : OAI.QuantitativeSeparation) :
    FC.strong_sensitivity_conjecture := sorry

end GAOStudy.SensitivityBridge

