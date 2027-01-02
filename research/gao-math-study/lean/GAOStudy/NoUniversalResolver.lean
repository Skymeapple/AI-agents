import Mathlib

/-!
# No effective theory resolves every conjecture

A recurring request in this study was for a "grand unified theory of mathematics capable of
resolving all existing conjectures". This file records, as a Lean theorem, why no such theory can
exist if it is *effective*, that is, if there is a mechanical way to read off its verdicts.

Take the simplest family of conjectures: for each program `c` (a `Nat.Partrec.Code`), the statement
"`c` halts on input 0". Many famous problems have this form. For example, "Goldbach's conjecture is
false" is "the program that searches for a counterexample halts".

A *resolver* assigns to every such conjecture a verdict, true or false, that is correct. It is
*effective* if the verdicts are computable from `c`. `no_effective_resolver` says that no effective
resolver exists. This is Turing's halting theorem, `ComputablePred.halting_problem`, restated.
Gödel's incompleteness theorem is the same phenomenon seen through proofs: a consistent,
recursively axiomatised theory proving all true statements of this form would give such a
resolver.

The theorem does not limit the work of resolving individual conjectures. It limits only the claim
that one effective theory resolves them all.
-/

namespace GAOStudy.NoUniversalResolver

open Nat.Partrec

/-- The conjecture "program `c` halts on input `0`". -/
def Halts (c : Code) : Prop := (c.eval 0).Dom

/-- No computable function correctly decides every conjecture of the form `Halts c`. -/
theorem no_effective_resolver :
    ¬ ∃ verdict : Code → Bool, Computable verdict ∧ ∀ c, (verdict c = true ↔ Halts c) := by
  rintro ⟨v, hv, hcorrect⟩
  apply ComputablePred.halting_problem 0
  refine ⟨fun c => decidable_of_iff (v c = true) (hcorrect c), ?_⟩
  convert hv using 1
  funext c
  cases h : v c
  · exact @decide_eq_false _ (decidable_of_iff _ (hcorrect c))
      fun hc => by have := (hcorrect c).2 hc; simp_all
  · exact @decide_eq_true _ (decidable_of_iff _ (hcorrect c)) ((hcorrect c).1 h)

end GAOStudy.NoUniversalResolver
