import Mathlib

/-!
# Green's problem 94 (dyadic patterns in sets of positive measure)

OpenAI, `openai/math/lean/ComparatorChallenges/DyadicAvoidance.lean`,
`dyadic_affine_avoidance`. For every `η ∈ (0, 1)` there is a compact `E ⊆ [0, 1]` of measure
`> 1 - η` that contains no full affine copy `{x + s 2⁻ⁿ : n ≥ 1}` with `s ≠ 0`.

formal-conjectures, `GreensOpenProblems/94.lean` (commit `017f9f7`, marked solved citing OpenAI):
`green_94`, and its variant `green_94_outer_measure` without measurability. Both deny that every
(measurable) set of positive measure contains some `{a 2⁻ⁿ + b : n ≥ 0}` with `a ≠ 0`.

The bridge takes `η = 1/2`, `x = b` and `s = a`.
-/

open Set MeasureTheory

namespace GAOStudy.Green94Bridge

/- OpenAI, verbatim. -/
namespace OAI

noncomputable section

def dyadicPoint (n : ℕ) : ℝ :=
  (2 : ℝ)⁻¹ ^ n

def DyadicAffineAvoidance : Prop :=
    ∀ η : ℝ, 0 < η → η < 1 → ∃ E : Set ℝ,
      E ⊆ Set.Icc (0 : ℝ) 1 ∧ IsCompact E ∧
      MeasureTheory.volume E > ENNReal.ofReal (1 - η) ∧
      ∀ x s : ℝ, s ≠ 0 → ∃ n : ℕ, 1 ≤ n ∧
        x + s * dyadicPoint n ∉ E

end

end OAI

/-- The core: OpenAI's compact set refutes the outer-measure form. -/
theorem fc_green_94_outer_measure_of_oai (h : OAI.DyadicAffineAvoidance) :
    ¬ ∀ A : Set ℝ,
    volume A > 0 →
    ∃ a b : ℝ, a ≠ 0 ∧ ∀ n : ℕ, a * (1 / 2^n) + b ∈ A := by
  intro hall
  obtain ⟨E, -, -, hvol, havoid⟩ := h (1 / 2) (by norm_num) (by norm_num)
  obtain ⟨a, b, ha, hmem⟩ := hall E (lt_of_le_of_lt (zero_le) hvol)
  obtain ⟨n, -, hn⟩ := havoid b a ha
  apply hn
  have := hmem n
  convert this using 1
  simp [OAI.dyadicPoint, inv_pow]
  ring

/-- OpenAI's compact set refutes `green_94` (registry statement word for word). -/
theorem fc_green_94_of_oai (h : OAI.DyadicAffineAvoidance) :
    ¬ ∀ A : Set ℝ,
    MeasurableSet A ∧ volume A > 0 →
    ∃ a b : ℝ, a ≠ 0 ∧ ∀ n : ℕ, a * (1 / 2^n) + b ∈ A := by
  intro hall
  obtain ⟨E, -, hcpt, hvol, havoid⟩ := h (1 / 2) (by norm_num) (by norm_num)
  obtain ⟨a, b, ha, hmem⟩ :=
    hall E ⟨hcpt.isClosed.measurableSet, lt_of_le_of_lt (zero_le) hvol⟩
  obtain ⟨n, -, hn⟩ := havoid b a ha
  apply hn
  have := hmem n
  convert this using 1
  simp [OAI.dyadicPoint, inv_pow]
  ring

end GAOStudy.Green94Bridge
