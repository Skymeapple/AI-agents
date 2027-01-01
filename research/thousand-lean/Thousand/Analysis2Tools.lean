import Mathlib.Analysis.Normed.Module.HahnBanach
import Mathlib.Analysis.Normed.Group.Quotient

/-! # A separation lemma used in several files -/

namespace Thousand.Analysis2Tools

/-- A point outside a closed subspace is separated from it by a functional vanishing on the subspace. -/
lemma exists_separating {𝕜 E : Type*} [RCLike 𝕜] [NormedAddCommGroup E] [NormedSpace 𝕜 E] {S : Submodule 𝕜 E}
    (hS : IsClosed (S : Set E)) {x : E} (hx : x ∉ S) :
    ∃ F : E →L[𝕜] 𝕜, F x ≠ 0 ∧ ∀ y ∈ S, F y = 0 := by
  haveI : IsClosed (S : Set E) := hS
  have h0 : ‖S.mkQ x‖ ≠ 0 := by
    rw [norm_ne_zero_iff]; simpa using hx
  obtain ⟨g, -, hg⟩ := exists_dual_vector 𝕜 (S.mkQ x) h0
  refine ⟨g.comp S.mkQL, ?_, fun y hy => ?_⟩
  · change g (S.mkQ x) ≠ 0
    rw [hg]; simpa using h0
  · change g (S.mkQ y) = 0
    rw [(Submodule.Quotient.mk_eq_zero S).2 hy |> fun h => (h : S.mkQ y = 0), map_zero]

end Thousand.Analysis2Tools
