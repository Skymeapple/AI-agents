import Mathlib

/-! Comparator challenge for `GAOStudy.PoincareBridge`: statements verbatim, main theorems with `sorry`. -/

/-!
# Smooth Poincaré conjecture in dimension 4: the two statements coincide

OpenAI, `openai/math/lean/OAI/Geometry/SmoothPoincare.lean` (challenge `SmoothPoincare`):
`smooth_dimension_four_false : ¬ SmoothConjectureFor.{u} 4`.

formal-conjectures, `Millennium/Poincare.lean` (commit `017f9f7`, marked solved citing OpenAI):
`poincare_conjecture.variants.smooth_dimension_four : ¬ SmoothConjectureFor 4`.

The two definitions of `SmoothConjectureFor` are the same text, so the bridge is the identity. It
is recorded so that Comparator confirms the two elaborate to the same proposition.
-/

universe u

open scoped Manifold ContDiff ContinuousMap

namespace GAOStudy.PoincareBridge

local notation "ℝ^" n:65 => EuclideanSpace ℝ (Fin n)

local macro:max "𝕊" noWs n:superscript(term) : term =>
  `(Metric.sphere (0 : EuclideanSpace ℝ (Fin ($(⟨n.raw[0]⟩) + 1))) 1)

/- OpenAI, verbatim. -/
def OAI.SmoothConjectureFor (n : ℕ) : Prop :=
  ∀ (M : Type u) [TopologicalSpace M] [T2Space M] [ChartedSpace (ℝ^n) M]
    [IsManifold (𝓡 n) ∞ M], M ≃ₕ 𝕊ⁿ → Nonempty (M ≃ₘ⟮𝓡 n, 𝓡 n⟯ 𝕊ⁿ)

/- formal-conjectures, verbatim. -/
def FC.SmoothConjectureFor (n : ℕ) : Prop :=
  ∀ (M : Type u) [TopologicalSpace M] [T2Space M] [ChartedSpace (ℝ^n) M]
    [IsManifold (𝓡 n) ∞ M], M ≃ₕ 𝕊ⁿ → Nonempty (M ≃ₘ⟮𝓡 n, 𝓡 n⟯ 𝕊ⁿ)

theorem fc_smooth_dimension_four_of_oai (h : ¬ OAI.SmoothConjectureFor.{u} 4) :
    ¬ FC.SmoothConjectureFor.{u} 4 := sorry

end GAOStudy.PoincareBridge

