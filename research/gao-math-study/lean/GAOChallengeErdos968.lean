import Mathlib

/-! Comparator challenge for `GAOStudy.Erdos968Bridge`: statements verbatim, main theorems with `sorry`. -/

/-!
# Erdős #968 (ratios `pₙ/n`): OpenAI's statement implies the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/PrimeGaps.lean` (family 026), second conjunct of
`large_gaps_and_ratio_density`: the indices `n ≥ 1` with `p_n/n < p_{n+1}/(n+1)` have positive
lower asymptotic density. Here density is a `sSup` of eventual lower bounds on counts in
`[1, N]`, and primes are 1-indexed.

formal-conjectures, `ErdosProblems/968.lean`, `erdos_968` (commit `017f9f7`, marked solved citing
OpenAI): `{n | u n < u (n+1)}` has positive lower density, where `u n = nth Prime n / (n+1)`
(0-indexed) and density is the `liminf` of `|S ∩ [0, N)| / N`.

Both are copied word for word, with the registry's density definitions taken from
`FormalConjecturesForMathlib/Data/Set/Density.lean`. OpenAI's index set is the registry's set
shifted by one, so the counts agree exactly (`count_eq`). `fc_erdos_968_of_oai` follows.
-/

open Filter

namespace GAOStudy.Erdos968Bridge

/- OpenAI, verbatim. -/
namespace OAI

namespace LargePrimeGaps

noncomputable def prime (n : ℕ) : ℕ := Nat.nth Nat.Prime (n - 1)

noncomputable def largeGapIndices (C : ℝ) (N : ℕ) : Finset ℕ := by
  classical
  exact (Finset.Icc 1 N).filter fun n =>
    C * Real.log (prime n : ℝ) < (prime (n + 1) : ℝ) - (prime n : ℝ)

end LargePrimeGaps

noncomputable section

namespace Problem344

def primeAt (n : ℕ) : ℕ :=
  Nat.nth Nat.Prime (n - 1)

def initialCount (A : Set ℕ) (N : ℕ) : ℕ := by
  classical
  exact ((Finset.Icc 1 N).filter (fun n => n ∈ A)).card

def lowerAsymptoticDensity (A : Set ℕ) : ℝ :=
  sSup {d : ℝ | ∃ N0 : ℕ, ∀ N : ℕ, N0 ≤ N →
    d ≤ (initialCount A N : ℝ) / (N : ℝ)}

def ratioIncreaseIndices : Set ℕ :=
  {n | 1 ≤ n ∧
    (primeAt n : ℝ) / (n : ℝ) <
      (primeAt (n + 1) : ℝ) / ((n + 1 : ℕ) : ℝ)}

/-- The statement of `large_gaps_and_ratio_density`, as a `Prop`. -/
def LargeGapsAndRatioDensity : Prop :=
    (∀ C : ℝ, 0 < C →
      ∃ c : ℝ, 0 < c ∧ ∃ N₀ : ℕ, ∀ N : ℕ, N₀ ≤ N →
        c * (N : ℝ) ≤ ((LargePrimeGaps.largeGapIndices C N).card : ℝ)) ∧
    0 < lowerAsymptoticDensity ratioIncreaseIndices

end Problem344

end

end OAI

/- formal-conjectures, verbatim (density definitions specialised to `A = univ`, as `erdos_968`
uses them). -/
namespace FC

noncomputable abbrev partialDensity {β : Type*} [Preorder β] [LocallyFiniteOrderBot β]
    (S : Set β) (A : Set β := Set.univ) (b : β) : ℝ :=
  ((S ∩ A) ∩ Set.Iio b).ncard / (A ∩ Set.Iio b).ncard

noncomputable def lowerDensity {β : Type*} [Preorder β] [LocallyFiniteOrderBot β]
    (S : Set β) (A : Set β := Set.univ) : ℝ :=
  atTop.liminf fun (b : β) ↦ partialDensity S A b

noncomputable def u (n : ℕ) : ℝ :=
  (n.nth Nat.Prime : ℝ) / (n + 1)

def erdos_968 : Prop := 0 < lowerDensity {n : ℕ | u n < u (n + 1)}

end FC

open OAI.Problem344

/-- OpenAI's prime-gap statement implies the registry's `erdos_968`. -/
theorem fc_erdos_968_of_oai (h : LargeGapsAndRatioDensity) : FC.erdos_968 := sorry

end GAOStudy.Erdos968Bridge
