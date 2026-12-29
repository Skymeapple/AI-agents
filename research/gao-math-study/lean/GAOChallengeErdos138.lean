import Mathlib

/-! Comparator challenge for `GAOStudy.Erdos138Bridge`: statements verbatim, main theorems with `sorry`. -/

/-!
# Erdős #138 (van der Waerden numbers): OpenAI's statement implies the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/QuantitativeVanDerWaerden.lean` (family 160),
`uniform_lower_bound`: for all large `k` and all `r ≥ 2`, `W(r, k) > k^{k·log₂ r / 100000}`. Here
`W(r, k)` is OpenAI's van der Waerden number, defined through colourings of `ℕ` and progressions
inside `[0, N)`.

formal-conjectures, `ErdosProblems/138.lean`, `erdos_138` (commit `017f9f7`, marked solved citing
OpenAI): `W(k)^{1/k} → ∞`, where `W(k)` is the registry's own 2-colour van der Waerden number,
defined through colourings of `{1, …, N}` and its `IsAPOfLength` predicate.

Both sides are copied word for word. The bridge has three steps:
* `guarantee_nonempty`: the registry's `W(k)` is an `sInf`, which is `0` for an empty set, so we
  first prove the finite van der Waerden theorem in the registry's form. It is derived from
  Mathlib's Hales–Jewett theorem, keeping track of where the progression lies.
* `oai_W_le`: every registry witness `N` is an OpenAI witness, so OpenAI's `W(2, k)` is at most the
  registry's `W(k)` for `k ≥ 2`.
* `fc_erdos_138_of_oai`: then `W(k)^{1/k} ≥ k^{1/100000} → ∞`.
-/

open Filter

namespace GAOStudy.Erdos138Bridge

/- OpenAI, verbatim. -/
namespace OAI

universe u

def MonoAP {α : Type u} (c : ℕ → α) (k a d : ℕ) : Prop :=
  ∀ j < k, c (a + j * d) = c a

def HasMonoAP {α : Type u} (c : ℕ → α) (k N : ℕ) : Prop :=
  ∃ a d, 0 < d ∧ a + (k - 1) * d < N ∧ MonoAP c k a d

def IsRamsey (α : Type u) (k N : ℕ) : Prop :=
  ∀ c : ℕ → α, HasMonoAP c k N

/-- The least positive Ramsey interval size. Statements about its Ramsey
property require a finiteness proof; no such proof is built into this definition. -/
noncomputable def W (r k : ℕ) : ℕ :=
  sInf {N : ℕ | 0 < N ∧ IsRamsey (Fin r) k N}

/-- An absolute quantitative lower bound, uniform over all color counts. -/
def UniformLowerBound : Prop :=
    ∃ K : ℕ, ∀ k ≥ K, ∀ r ≥ 2,
      (k : ℝ) ^ ((1 / 100000 : ℝ) * k * (Nat.log 2 r : ℝ)) < (W r k : ℝ)

end OAI

/- formal-conjectures, `FormalConjecturesForMathlib/Combinatorics/AP/Basic.lean` and
`ErdosProblems/138.lean`, verbatim up to dot notation. -/
namespace FC

section

variable {α : Type*} [AddCommMonoid α]

def IsAPOfLengthWith (s : Set α) (l : ℕ∞) (a d : α) : Prop :=
  ENat.card s = l ∧ s = {a + n • d | (n : ℕ) (_ : n < l)}

def IsAPOfLength (s : Set α) (l : ℕ∞) : Prop :=
  ∃ a d : α, IsAPOfLengthWith s l a d

def ContainsMonoAPofLength {κ : Type} [Finite κ] {M : Set α}
    (coloring : M → κ) (k : ℕ) : Prop :=
  ∃ c : κ, ∃ ap : Set M, IsAPOfLength ((·.1) '' ap) k ∧
    ∀ m ∈ ap, coloring m = c

end

def monoAP_guarantee_set (r k : ℕ) : Set ℕ :=
  { N | ∀ coloring : Finset.Icc 1 N → Fin r, ContainsMonoAPofLength coloring k}

noncomputable def monoAPNumber (r k : ℕ) : ℕ := sInf (monoAP_guarantee_set r k)

noncomputable abbrev W : ℕ → ℕ := monoAPNumber 2

def erdos_138 : Prop := atTop.Tendsto (fun k => (W k : ℝ)^(1/(k : ℝ))) atTop

end FC

/-! ## Finite van der Waerden, in the registry's form -/

/-- The registry's `monoAP_guarantee_set_nonempty` (`ErdosProblems/138.lean`, listed there as
solved but given no proof): for every number of colours `r` and length `k` some `N` works. -/
theorem fc_monoAP_guarantee_set_nonempty (r k : ℕ) : (FC.monoAP_guarantee_set r k).Nonempty := sorry

/-! ## Comparing the two van der Waerden numbers -/

/-- OpenAI's quantitative van der Waerden bound implies the registry's `erdos_138`. -/
theorem fc_erdos_138_of_oai (h : OAI.UniformLowerBound) : FC.erdos_138 := sorry

end GAOStudy.Erdos138Bridge

