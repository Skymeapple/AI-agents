import GAOChallengeISPDefs

/-! Comparator challenge for `GAOStudy.ISPLpBridge` (own file: see SYSTEM.md §5 on auxiliary proofs). -/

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
    GAOStudy.ISPBridge.Hyperinvariant.FullClaim (H := L2) := sorry

/-- Their statement implies Anthropic's `OnL2` (which asserts neither the norm bound nor
quasinilpotence). -/
theorem anthropic_of_ispLp (h : OnL2) : GAOStudy.ISPBridge.Statement.OnL2 := sorry

end GAOStudy.ISPLpBridge
