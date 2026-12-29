import Mathlib

/-!
# Erdős #431 (Ostmann's inverse Goldbach problem): OpenAI's statement implies the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/OstmannPrimes.lean` (family 013), `Ostmann.main`:
if `A` and `B` each have at least two elements, then `A + B` differs from the primes in infinitely
many places.

formal-conjectures, `ErdosProblems/431.lean` (commit `017f9f7`, both marked solved citing OpenAI):
* `erdos_431.variants.ostmann` is the same statement, word for word;
* `erdos_431`: no two infinite sets `A`, `B` have `A + B` equal to the primes up to finitely many
  exceptions (`=ᶠ[cofinite]`).

`fc_erdos_431_of_oai` proves both from OpenAI's statement.
-/

open scoped Pointwise symmDiff

namespace GAOStudy.Erdos431Bridge

/- OpenAI, verbatim. -/
def OAI_main : Prop := ∀ A B : Set ℕ, A.Nontrivial → B.Nontrivial →
    Set.Infinite ((A + B) ∆ {n : ℕ | Nat.Prime n})

/- formal-conjectures, verbatim. -/
namespace FC

def erdos_431 : Prop :=
    ¬ ∃ A B : Set ℕ, A.Infinite ∧ B.Infinite ∧
      (A + B : Set ℕ) =ᶠ[Filter.cofinite] {n | n.Prime}

def erdos_431_variants_ostmann : Prop :=
    ∀ A B : Set ℕ, A.Nontrivial → B.Nontrivial → ((A + B) ∆ {n | n.Prime}).Infinite

end FC

/-- OpenAI's Ostmann statement implies both of the registry's #431 statements. -/
theorem fc_erdos_431_of_oai (h : OAI_main) : FC.erdos_431 ∧ FC.erdos_431_variants_ostmann := by
  refine ⟨?_, h⟩
  rintro ⟨A, B, hA, hB, hAB⟩
  apply h A B hA.nontrivial hB.nontrivial
  rw [Filter.eventuallyEq_set, Filter.eventually_cofinite] at hAB
  refine hAB.subset fun n hn => ?_
  simp only [Set.mem_symmDiff, Set.mem_setOf_eq] at hn ⊢
  tauto

end GAOStudy.Erdos431Bridge
