import Mathlib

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

/-- OpenAI's index set is the registry's set shifted by one. -/
theorem mem_ratio_iff (m : ℕ) : m + 1 ∈ ratioIncreaseIndices ↔ m ∈ {n : ℕ | FC.u n < FC.u (n + 1)} := by
  simp only [ratioIncreaseIndices, primeAt, Set.mem_setOf_eq, FC.u, Nat.add_sub_cancel,
    le_add_iff_nonneg_left, zero_le, true_and]
  push_cast
  ring_nf

/-- OpenAI's count up to `N` is the registry's count below `N`. -/
theorem count_eq (N : ℕ) :
    (initialCount ratioIncreaseIndices N : ℝ) =
      (({n : ℕ | FC.u n < FC.u (n + 1)} ∩ Set.univ) ∩ Set.Iio N).ncard := by
  classical
  set S := {n : ℕ | FC.u n < FC.u (n + 1)}
  have hS : (S ∩ Set.univ) ∩ Set.Iio N = ↑((Finset.range N).filter (· ∈ S)) := by
    ext m; simp [and_comm]
  have hmap : (Finset.Icc 1 N).filter (fun n => n ∈ ratioIncreaseIndices) =
      ((Finset.range N).filter (· ∈ S)).map ⟨Nat.succ, Nat.succ_injective⟩ := by
    ext n
    simp only [Finset.mem_filter, Finset.mem_Icc, Finset.mem_map, Finset.mem_range,
      Function.Embedding.coeFn_mk]
    constructor
    · rintro ⟨⟨h1, h2⟩, h3⟩
      obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
      exact ⟨m, ⟨by omega, (mem_ratio_iff m).1 h3⟩, rfl⟩
    · rintro ⟨m, ⟨h1, h2⟩, rfl⟩
      exact ⟨⟨by omega, by omega⟩, (mem_ratio_iff m).2 h2⟩
  rw [hS, Set.ncard_coe_finset, initialCount]
  congr 1
  convert congrArg Finset.card hmap using 1
  rw [Finset.card_map]

/-- OpenAI's prime-gap statement implies the registry's `erdos_968`. -/
theorem fc_erdos_968_of_oai (h : LargeGapsAndRatioDensity) : FC.erdos_968 := by
  classical
  have hpos := h.2
  set X := {d : ℝ | ∃ N0 : ℕ, ∀ N : ℕ, N0 ≤ N →
    d ≤ (initialCount ratioIncreaseIndices N : ℝ) / (N : ℝ)}
  have hXne : X.Nonempty := by
    by_contra hX
    rw [Set.not_nonempty_iff_eq_empty] at hX
    simp [lowerAsymptoticDensity, X, hX] at hpos
  have hXbdd : BddAbove X := by
    by_contra hX
    have : lowerAsymptoticDensity ratioIncreaseIndices = 0 := Real.sSup_of_not_bddAbove hX
    linarith
  obtain ⟨d, ⟨N0, hN0⟩, hd⟩ := exists_lt_of_lt_csSup hXne hpos
  have hpd : ∀ N : ℕ, FC.partialDensity {n : ℕ | FC.u n < FC.u (n + 1)} Set.univ N =
      (initialCount ratioIncreaseIndices N : ℝ) / (N : ℝ) := by
    intro N
    rw [FC.partialDensity, ← count_eq]
    simp
  unfold FC.erdos_968 FC.lowerDensity
  refine lt_of_lt_of_le hd (Filter.le_liminf_of_le ?_ ?_)
  · exact Filter.isCoboundedUnder_ge_of_le atTop (x := 1) fun N => by
      rw [hpd]
      exact div_le_one_of_le₀ (by
        unfold initialCount
        exact_mod_cast (Finset.card_filter_le _ _).trans (by simp)) (Nat.cast_nonneg _)
  · filter_upwards [Filter.eventually_ge_atTop N0] with N hN
    rw [hpd]
    exact hN0 N hN

end GAOStudy.Erdos968Bridge
