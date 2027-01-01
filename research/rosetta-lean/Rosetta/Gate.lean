import Rosetta.Translate
import Rosetta.Logic
/-!
# Where a language model fits, and what no translator can do

A model is treated as an arbitrary function: nothing is assumed about it. The
guarantees come from checking its output.
-/
namespace Rosetta

/-- Accept a proposed translation only if both texts parse to the same formula. -/
def acceptTranslation (A B : Lang) (s t : String) : Bool :=
  match A.read s, B.read t with
  | some p, some q => p = q
  | _, _ => false

/-- An accepted translation means the same, whoever proposed it. -/
theorem acceptTranslation_sound (A B : Lang) (propose : String → String) {s : String}
    (h : acceptTranslation A B s (propose s) = true) (M : Model) (ρ : Nat → M.D) :
    (A.read s).isSome ∧ B.meaning M ρ (propose s) = A.meaning M ρ s := by
  simp only [acceptTranslation] at h
  split at h <;> simp at h
  rename_i hp hq; subst h
  simp [Lang.meaning, hp, hq]

/-- Ask for proofs up to `n` times and return the first that checks. -/
def solve (A : Lang) (Γ : List Form) (goal : String) (propose : Nat → Pf) (n : Nat) :
    Option Pf :=
  (List.range n).findSome? fun i =>
    if (A.read goal).isSome ∧ check Γ (propose i) = A.read goal then some (propose i) else none

/-- **No false acceptance**: for any proposer whatever, an accepted goal is
well formed and follows from the hypotheses in every model. -/
theorem solve_sound (A : Lang) (Γ : List Form) (goal : String) (propose : Nat → Pf)
    {n : Nat} {p : Pf} (h : solve A Γ goal propose n = some p) :
    ∃ φ, A.read goal = some φ ∧ Entails Γ φ := by
  obtain ⟨i, _, h⟩ := List.exists_of_findSome?_eq_some h
  split at h <;> simp at h
  rename_i hc
  obtain ⟨φ, hφ⟩ := Option.isSome_iff_exists.mp hc.1
  exact ⟨φ, hφ, check_sound _ (hc.2.trans hφ)⟩

/-- **No false rejection**: if any of the `n` proposals checks, one is returned. -/
theorem solve_complete (A : Lang) (Γ : List Form) (goal : String) (propose : Nat → Pf)
    {n i : Nat} (hi : i < n) {φ : Form} (hg : A.read goal = some φ)
    (hc : check Γ (propose i) = some φ) : (solve A Γ goal propose n).isSome := by
  simp only [solve, List.findSome?_isSome_iff]
  exact ⟨i, by simpa using hi, by simp [hg, hc]⟩

/-! ## Limits -/

/-- If a sentence can mean two things, every reader gets one of them wrong. -/
theorem ambiguity (intended : String → Form → Prop) {s : String} {p q : Form}
    (hp : intended s p) (hq : intended s q) (hne : p ≠ q) (reader : String → Option Form) :
    ∃ r, intended s r ∧ reader s ≠ some r := by
  by_cases h : reader s = some p
  · exact ⟨q, hq, fun h' => hne (Option.some.inj (h.symm.trans h'))⟩
  · exact ⟨p, hp, h⟩

/-- No language can express every property of its own sentences: however
sentences are read as properties of sentences, some property is left out. -/
theorem no_universal_language (says : String → String → Prop) :
    ∃ property : String → Prop, ∀ s, says s ≠ property :=
  ⟨fun s => ¬ says s s, fun s h => by
    have := congrFun h s
    by_cases hs : says s s
    · exact (this ▸ hs) hs
    · exact hs (this ▸ hs)⟩

end Rosetta
