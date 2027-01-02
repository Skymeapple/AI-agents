import Mathlib

/-! Comparator challenge for `GAOStudy.ErdosRegistryBridges`: definitions verbatim, main
theorems with `sorry`. -/

open Filter

namespace GAOStudy.ErdosRegistryBridges

/-! ## Erdős #3 -/

/- OpenAI, `ComparatorChallenges/ErdosReciprocal.lean`, verbatim. -/
namespace OAI.Erdos3

def HasAP (A : Set ℕ) (k : ℕ) : Prop :=
  ∃ a d : ℕ, 0 < d ∧ ∀ i < k, a + i * d ∈ A

noncomputable def reciprocalTerm (A : Set ℕ) (n : ℕ) : ℝ := by
  classical
  exact if n ∈ A then (n : ℝ)⁻¹ else 0

def ReciprocalProgressionTheorem : Prop :=
  ∀ A : Set ℕ, ¬ Summable (reciprocalTerm A) → ∀ k : ℕ, HasAP A k

end OAI.Erdos3

/- formal-conjectures, `FormalConjecturesForMathlib/Combinatorics/AP/Basic.lean` and
`ErdosProblems/3.lean`, verbatim up to dot notation. -/
namespace FC

variable {α : Type*} [AddCommMonoid α]

def IsAPOfLengthWith (s : Set α) (l : ℕ∞) (a d : α) : Prop :=
  ENat.card s = l ∧ s = {a + n • d | (n : ℕ) (_ : n < l)}

def IsAPOfLength (s : Set α) (l : ℕ∞) : Prop :=
  ∃ a d : α, IsAPOfLengthWith s l a d

def erdos_3 : Prop := ∀ A : Set ℕ,
    (¬ Summable fun a : A ↦ 1 / (a : ℝ)) →
    ∃ᶠ (k : ℕ) in Filter.atTop, ∃ S ⊆ A, IsAPOfLength S k

end FC

/-- OpenAI's Erdős #3 statement implies the registry's `erdos_3`. -/
theorem fc_erdos_3_of_oai (h : OAI.Erdos3.ReciprocalProgressionTheorem) : FC.erdos_3 := sorry

/-! ## Erdős #20, the sunflower conjecture -/

/- OpenAI, `ComparatorChallenges/Sunflower.lean`, statement verbatim (as a `Prop`). -/
namespace OAI.Sunflower

open scoped Classical

universe u

/-- A family of more than `C ^ k` distinct `k`-sets contains an `r`-sunflower.
The natural base is chosen before the uniformity and ground type. -/
def ErdosRadoSunflower : Prop := ∀ (r : ℕ) (_hr : 3 ≤ r),
    ∃ C : ℕ, 1 ≤ C ∧ ∀ (k : ℕ) (α : Type u) (F : Finset (Finset α)),
      (∀ A ∈ F, A.card = k) → C ^ k < F.card →
      ∃ G ⊆ F, G.card = r ∧ ∃ K : Finset α,
        ∀ A ∈ G, ∀ B ∈ G, A ≠ B → A ∩ B = K

end OAI.Sunflower

/- formal-conjectures, `FormalConjecturesForMathlib/Combinatorics/SetFamily/Sunflower.lean` and
`ErdosProblems/20.lean`, verbatim up to dot notation. -/
namespace FC

variable {α : Type*}

def IsSunflowerWithKernel (F : Set (Set α)) (S : Set α) : Prop :=
  F.Pairwise (fun A B => A ∩ B = S)

def IsSunflower (F : Set (Set α)) : Prop := ∃ S, IsSunflowerWithKernel F S

noncomputable def f (n k : ℕ) : ℕ :=
  sInf {m | ∀ {α : Type}, ∀ (F : Set (Set α)),
    ((∀ f ∈ F, f.ncard = n) ∧ m ≤ F.ncard) → ∃ S ⊆ F, S.ncard = k ∧ IsSunflower S}

def erdos_20 : Prop := ∃ (c : ℕ → ℕ), ∀ n k, n > 0 → f n k < (c k) ^ n

end FC

/-- OpenAI's sunflower statement implies the registry's `erdos_20`, which the registry lists as
open. -/
theorem fc_erdos_20_of_oai (h : OAI.Sunflower.ErdosRadoSunflower.{0}) : FC.erdos_20 := sorry

end GAOStudy.ErdosRegistryBridges
