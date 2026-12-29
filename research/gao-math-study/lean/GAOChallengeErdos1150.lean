import Mathlib

/-! Comparator challenge for `GAOStudy.Erdos1150Bridge`: statements verbatim, main theorems with `sorry`. -/

/-!
# Erdős #1150 (Littlewood polynomials): OpenAI's statement implies the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/AsymptoticallyMinimalLittlewood.lean` (family 076),
`MainStatement`: for every `η > 0` and all large `N` there are signs `ε₀, …, ε_{N-1} ∈ {±1}` with
`|Σ εₖ zᵏ| ≤ (1 + η)√N` on the unit circle.

formal-conjectures, `ErdosProblems/1150.lean`, `erdos_1150` (commit `017f9f7`, marked solved
citing OpenAI): there is no `c > 0` such that, for all large `n`, every `±1` polynomial of degree
`n` has `max_{|z|=1} |P(z)| > (1 + c)√n`.

Both are copied word for word. `fc_erdos_1150_of_oai` proves OpenAI ⇒ registry. Take `η = c/2`
and `N = n + 1`, turn the signs into a polynomial of degree `n`, and use
`(1 + c/2)√(n+1) ≤ (1 + c)√n` for large `n`.
-/

open Polynomial

namespace GAOStudy.Erdos1150Bridge

/- OpenAI, verbatim. -/
namespace OAI

def littlewoodValue {N : ℕ} (ε : Fin N → ℝ) (z : ℂ) : ℂ :=
  ∑ k : Fin N, (ε k : ℂ) * z ^ (k : ℕ)

def IsRealSigning {N : ℕ} (ε : Fin N → ℝ) : Prop :=
  ∀ k, ε k = -1 ∨ ε k = 1

def MainStatement : Prop :=
  ∀ η : ℝ, 0 < η → ∃ N₀ : ℕ, 1 ≤ N₀ ∧ ∀ N : ℕ, N₀ ≤ N →
    ∃ ε : Fin N → ℝ, IsRealSigning ε ∧
      ∀ z : ℂ, ‖z‖ = 1 → ‖littlewoodValue ε z‖ ≤ (1 + η) * Real.sqrt N

end OAI

/- formal-conjectures, verbatim. -/
namespace FC

def erdos_1150 : Prop :=
    ¬ ∃ c > 0, ∀ᶠ n in Filter.atTop,
      ∀ P : ℂ[X],  (∀ i ≤ P.natDegree, P.coeff i = - 1 ∨ P.coeff i = 1) → P.natDegree = n →
        ⨆ z : Metric.sphere (0 : ℂ) 1, ‖P.eval (z : ℂ)‖ > (1 + c) * Real.sqrt n

end FC

/-- The polynomial with coefficients `ε`. -/
noncomputable def poly {N : ℕ} (ε : Fin N → ℝ) : ℂ[X] := ∑ k : Fin N, C (ε k : ℂ) * X ^ (k : ℕ)

/-- OpenAI's Littlewood statement implies the registry's `erdos_1150`. -/
theorem fc_erdos_1150_of_oai (h : OAI.MainStatement) : FC.erdos_1150 := sorry

end GAOStudy.Erdos1150Bridge
