import Mathlib

/-! Comparator challenge for `GAOStudy.Erdos304Bridge`: statements verbatim, main theorems with `sorry`. -/

/-!
# Erdős #304 (short Egyptian fractions): OpenAI's upper bound implies the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/ShortEgyptianFractions.lean`, `main`:
* every `a/b` with `1 ≤ a < b` is a sum of distinct unit fractions `1/n`, `n ≥ 2`;
* `max_{a<b} N(a,b) ≍ log log b`.

Expansions are strictly increasing lists.

formal-conjectures, `ErdosProblems/304.lean` (commit `017f9f7`, marked solved citing OpenAI):
`upper_bound`, `N(b) = O(log log b)`. Here `N(b) = sSup_{1≤a<b} N(a,b)` and expansions are
finsets of integers `> 1`.

Each OpenAI expansion, as a finset, is a registry expansion of the same length. So the registry's
`N(a,b)` is at most OpenAI's `minLength a b`, and the registry's `N(b)` is at most OpenAI's
`maxMinLength b`.
-/

open Filter Asymptotics

namespace GAOStudy.Erdos304Bridge

/- OpenAI, verbatim. -/
namespace OAI

def IsExpansion (a b : ℕ) (ns : List ℕ) : Prop :=
  ns.Pairwise (· < ·) ∧ (∀ n ∈ ns, 2 ≤ n) ∧
    (ns.map (fun n => (1 : ℚ) / (n : ℚ))).sum = (a : ℚ) / (b : ℚ)

noncomputable def minLength (a b : ℕ) : ℕ :=
  sInf {k : ℕ | ∃ ns : List ℕ, IsExpansion a b ns ∧ ns.length = k}

noncomputable def maxMinLength (b : ℕ) : ℕ :=
  (Finset.Ico 1 b).sup (fun a => minLength a b)

def Main : Prop :=
    (∀ a b : ℕ, 1 ≤ a → a < b → ∃ ns : List ℕ, IsExpansion a b ns) ∧
    ∃ c₁ c₂ : ℝ, 0 < c₁ ∧ 0 < c₂ ∧ ∃ b₀ : ℕ, 2 ≤ b₀ ∧
      ∀ b : ℕ, b₀ ≤ b →
        c₁ * Real.log (Real.log (b : ℝ)) ≤ (maxMinLength b : ℝ) ∧
        (maxMinLength b : ℝ) ≤ c₂ * Real.log (Real.log (b : ℝ))

end OAI

/- formal-conjectures, verbatim. -/
namespace FC

def unitFractionExpressible (a b : ℕ) : Set ℕ :=
  {k | ∃ s : Finset ℕ, s.card = k ∧ (∀ n ∈ s, n > 1) ∧ (a / b : ℚ) = ∑ n ∈ s, (n : ℚ)⁻¹}

noncomputable def smallestCollection (a b : ℕ) : ℕ := sInf (unitFractionExpressible a b)

noncomputable def smallestCollectionTo (b : ℕ) : ℕ :=
  sSup {smallestCollection a b | a ∈ Finset.Ico 1 b}

end FC

/-- OpenAI's theorem implies the registry's `upper_bound` (word for word). -/
theorem fc_erdos_304_upper_bound_of_oai (h : OAI.Main) :
    (fun b : ℕ => (FC.smallestCollectionTo b : ℝ)) =O[atTop]
      (fun b : ℕ => Real.log (Real.log b)) := sorry

end GAOStudy.Erdos304Bridge

