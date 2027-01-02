import GAOStudy.ISPBridge

/-!
# Closing OpenAI family 293 from the Mathur–Gupta `ℓ²` statement

Mathur and Gupta (arXiv:2612.12033, repository `DaidipyaMathur/ISP-LP`, a modification of
Anthropic's `isp-hilbert-spaces`) state `Statement.OnL2`: on `ℓ²(ℕ, ℂ)` there is an operator of norm
at most `1` that is quasinilpotent and has no nontrivial closed invariant subspace. Their
definitions are copied below word for word (namespace adjusted; their `module`/`public` headers
dropped, since this project's Lean has no module system).

`openai293_of_ispLp` proves that their statement implies OpenAI family 293's `FullClaim` on
`ℓ²` (the statement copied in `GAOStudy.ISPBridge`). The two quasinilpotence definitions differ
only in writing `(k : ℝ)⁻¹` for `1 / (k : ℝ)`.

This is a bridge between *statements*. Their proof of `OnL2` (commit `ac770d0`) was rebuilt
separately at their toolchain, Lean 4.35.0 with Mathlib v4.35.0. Comparator v4.35.0 accepted it
under both kernels, against a challenge whose `L2`, `IsQuasinilpotent` and `OnL2` are the text
copied below.
-/

open Filter
open scoped Topology

namespace GAOStudy.ISPLpBridge

namespace Statement

/-- The Hilbert space of square-summable complex sequences. -/
abbrev L2 : Type := ↥(lp (fun _ : ℕ => ℂ) 2)

/-- An operator `T` is quasinilpotent if its spectral radius is zero: `‖T^k‖^(1/k) → 0`. -/
def IsQuasinilpotent {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E] (T : E →L[ℂ] E) : Prop :=
  Filter.Tendsto (fun k : ℕ => ‖T ^ k‖ ^ ((k : ℝ)⁻¹)) Filter.atTop (nhds 0)

/-- On `ℓ²(ℕ, ℂ)` there is a bounded operator whose only closed invariant subspaces
are `⊥` and `⊤`. -/
def OnL2 : Prop :=
  ∃ T : L2 →L[ℂ] L2, ‖T‖ ≤ 1 ∧ IsQuasinilpotent T ∧
    ∀ M : Submodule ℂ L2,
      IsClosed (M : Set L2) → (∀ x ∈ M, T x ∈ M) → M = ⊥ ∨ M = ⊤

end Statement

open Statement

/-- Mathur–Gupta's `ℓ²` statement implies OpenAI family 293's `FullClaim` on `ℓ²`. -/
theorem openai293_of_ispLp (h : OnL2) :
    GAOStudy.ISPBridge.Hyperinvariant.FullClaim (H := L2) := by
  obtain ⟨T, -, hq, hT⟩ := h
  refine GAOStudy.ISPBridge.fullClaim_of_quasinilpotent ⟨T, hT, ?_⟩
  unfold IsQuasinilpotent at hq
  simp_rw [one_div]
  exact hq

/-- Their statement implies Anthropic's `OnL2` (which asserts neither the norm bound nor
quasinilpotence). -/
theorem anthropic_of_ispLp (h : OnL2) : GAOStudy.ISPBridge.Statement.OnL2 := by
  obtain ⟨T, -, -, hT⟩ := h
  exact ⟨T, hT⟩

end GAOStudy.ISPLpBridge
