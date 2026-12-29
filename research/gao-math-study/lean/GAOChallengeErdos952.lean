import Mathlib

/-! Comparator challenge for `GAOStudy.Erdos952Bridge`: statements verbatim, main theorems with `sorry`. -/

/-!
# Erdős #952 (Gaussian moat): OpenAI's statement implies the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/GaussianMoat.lean` (family 028), `MainEndpoint`: no
injective sequence of Gaussian primes (irreducibles) has bounded steps, measured by distance in
`ℂ`.

formal-conjectures, `ErdosProblems/952.lean`, `erdos_952` (commit `017f9f7`, marked solved citing
OpenAI): no injective sequence of primes in `ℤ[i]` has `(x (n+1) - x n).norm < C`, where the step is
bounded through the algebraic norm.

Both are copied word for word (OpenAI's `MainEndpoint` only, which is the conjunct the registry
needs). `fc_erdos_952_of_oai` proves OpenAI ⇒ registry. A prime is irreducible, and
`|z|² = norm z`, so a norm bound `C` gives a distance bound `√C`.
-/

namespace GAOStudy.Erdos952Bridge

/- OpenAI, verbatim (the `MainEndpoint` conjunct of `fullMain`). -/
namespace OAI

def MainEndpoint : Prop :=
  ∀ (D : ℝ) (z : ℕ → GaussianInt),
    (∀ t, Irreducible (z t)) → Function.Injective z →
    (∀ t, dist (z (t + 1) : ℂ) (z t : ℂ) ≤ D) → False

end OAI

/- formal-conjectures, verbatim. -/
namespace FC

def erdos_952 : Prop :=
  ¬ ∃ (x : ℕ → GaussianInt) (C : ℤ),
    Function.Injective x ∧
      ∀ n, Prime (x n) ∧ (x (n + 1) - x n).norm < C

end FC

/-- OpenAI's Gaussian-moat statement implies the registry's `erdos_952`. -/
theorem fc_erdos_952_of_oai (h : OAI.MainEndpoint) : FC.erdos_952 := sorry

end GAOStudy.Erdos952Bridge
