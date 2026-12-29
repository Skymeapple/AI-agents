import Mathlib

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

theorem flip_eq (x : Fin n → Bool) (B : Finset (Fin n)) : OAI.flip x B = FC.flip x B := by
  funext i
  by_cases hi : i ∈ B <;> simp [OAI.flip, FC.flip, hi]

/-- Sups over `univ` agree whatever the `Fintype` instances, if the functions agree. -/
theorem sup_univ_eq {α : Type*} (i₁ i₂ : Fintype α) {g h : α → ℕ} (hgh : ∀ x, g x = h x) :
    (@Finset.univ α i₁).sup g = (@Finset.univ α i₂).sup h := by
  apply le_antisymm
  · refine Finset.sup_le fun x _ => ?_
    rw [hgh x]
    exact Finset.le_sup (s := @Finset.univ α i₂) (f := h) (@Finset.mem_univ α i₂ x)
  · refine Finset.sup_le fun x _ => ?_
    rw [← hgh x]
    exact Finset.le_sup (s := @Finset.univ α i₁) (f := g) (@Finset.mem_univ α i₁ x)

theorem sensitivity_eq (f : (Fin n → Bool) → Bool) : OAI.sensitivity f = FC.sensitivity f := by
  unfold OAI.sensitivity FC.sensitivity
  apply sup_univ_eq
  intro x
  unfold OAI.sensitivityAt FC.sensitivityAt
  simp only [flip_eq]

/-- A valid block configuration in the registry's sense has nonempty blocks. -/
theorem nonempty_of_valid {f : (Fin n → Bool) → Bool} {x : Fin n → Bool}
    {cB : Finset (Finset (Fin n))} (h : FC.IsValidBlockConfig f x cB) :
    ∀ B ∈ cB, B.Nonempty := by
  intro B hB
  by_contra hne
  rw [Finset.not_nonempty_iff_eq_empty] at hne
  subst hne
  have hx : FC.flip x ∅ = x := by funext i; simp [FC.flip]
  exact h.2 ∅ hB (by rw [hx])

theorem blockSensitivityAt_eq (f : (Fin n → Bool) → Bool) (x : Fin n → Bool) :
    OAI.blockSensitivityAt f x = FC.blockSensitivityAt f x := by
  classical
  unfold OAI.blockSensitivityAt FC.blockSensitivityAt
  apply le_antisymm
  · refine Finset.sup_le fun cB _ => ?_
    split_ifs with h
    · apply Finset.le_sup (f := Finset.card)
      simp only [Finset.mem_filter, Finset.mem_univ, true_and]
      refine ⟨fun A hA B hB hAB => h.1 A hA B hB hAB, fun B hB => ?_⟩
      rw [← flip_eq]
      exact (h.2 B hB).2
    · exact Nat.zero_le _
  · refine Finset.sup_le fun cB hcB => ?_
    simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hcB
    have hval : (∀ A ∈ cB, ∀ B ∈ cB, A ≠ B → Disjoint A B) ∧
        (∀ B ∈ cB, B.Nonempty ∧ f (OAI.flip x B) ≠ f x) :=
      ⟨fun A hA B hB hAB => hcB.1 hA hB hAB,
        fun B hB => ⟨nonempty_of_valid hcB B hB, by rw [flip_eq]; exact hcB.2 B hB⟩⟩
    exact Finset.le_sup_of_le (Finset.mem_univ cB) (by rw [if_pos hval])

theorem blockSensitivity_eq (f : (Fin n → Bool) → Bool) :
    OAI.blockSensitivity f = FC.blockSensitivity f := by
  unfold OAI.blockSensitivity FC.blockSensitivity
  exact sup_univ_eq _ _ (blockSensitivityAt_eq f)

/-- OpenAI's quantitative separation refutes the strong sensitivity conjecture, in the
registry's formulation. -/
theorem fc_strong_sensitivity_of_oai (h : OAI.QuantitativeSeparation) :
    FC.strong_sensitivity_conjecture := by
  intro hall
  obtain ⟨n, f, -, -, -, hratio⟩ := h 20 (by norm_num)
  have hle := hall n f
  rw [← sensitivity_eq, ← blockSensitivity_eq] at hle
  set s := OAI.sensitivity f
  set b := OAI.blockSensitivity f
  have hc : (1 : ℝ) < (2 : ℝ) ^ 20 / (4 * (((20 : ℕ) : ℝ) + 2) ^ 2) := by norm_num
  rcases Nat.eq_zero_or_pos s with hs | hs
  · rw [hs] at hratio
    simp at hratio
    linarith
  · have hs2 : (0 : ℝ) < (s : ℝ) ^ 2 := by positivity
    have : (1 : ℝ) < (b : ℝ) / (s : ℝ) ^ 2 := lt_of_lt_of_le hc hratio
    rw [lt_div_iff₀ hs2, one_mul] at this
    have : (s ^ 2 : ℕ) < b := by exact_mod_cast this
    omega

end GAOStudy.SensitivityBridge
