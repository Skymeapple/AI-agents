import Mathlib.LinearAlgebra.Dimension.DivisionRing
import Mathlib.LinearAlgebra.FiniteDimensional.Basic
import Mathlib.Tactic

/-! # The Steinitz exchange theorem -/

open Module Submodule

namespace Thousand.AlgebraExchange

/-- Q2338929, **Steinitz exchange theorem**: if `U` is a finite linearly independent subset and `W` a
finite spanning subset of a vector space `V`, then `|U| ≤ |W|`, and there is a subset `W' ⊆ W` with
`|W| - |U|` elements such that `U ∪ W'` spans `V`; that is, `|U|` elements of `W` can be exchanged for
those of `U`. -/
theorem steinitz_exchange {K V : Type*} [DivisionRing K] [AddCommGroup V] [Module K V] [DecidableEq V]
    (U W : Finset V) (hU : LinearIndepOn K id (U : Set V)) (hW : span K (W : Set V) = ⊤) :
    U.card ≤ W.card ∧
      ∃ W' ⊆ W, W'.card = W.card - U.card ∧ span K ((U ∪ W' : Finset V) : Set V) = ⊤ := by
  obtain ⟨b, hbt, hUb, hspan, hli⟩ := exists_linearIndepOn_id_extension hU
    (Set.subset_union_left : (U : Set V) ⊆ U ∪ W)
  have hbfin : b.Finite := (U.finite_toSet.union W.finite_toSet).subset hbt
  obtain ⟨B, rfl⟩ := hbfin.exists_finset_coe
  have hBtop : span K (B : Set V) = ⊤ := by
    rw [eq_top_iff, ← hW]
    exact span_le.2 (Set.subset_union_right.trans hspan)
  have hBW : B.card ≤ W.card := by
    have h1 : finrank K V = B.card := by
      have := finrank_span_set_eq_card (R := K) (s := (B : Set V)) hli
      rw [hBtop, finrank_top] at this
      simpa using this
    have h2 := finrank_span_finset_le_card (R := K) W
    rw [Set.finrank, hW, finrank_top] at h2
    omega
  have hUB : U ⊆ B := by exact_mod_cast hUb
  have hUBc := Finset.card_le_card hUB
  refine ⟨hUBc.trans hBW, ?_⟩
  have h3 : B \ U ⊆ W := by
    intro x hx
    rw [Finset.mem_sdiff] at hx
    have := hbt (show x ∈ (B : Set V) from hx.1)
    simpa [hx.2] using this
  obtain ⟨W', hW1, hW2, hW3⟩ := Finset.exists_subsuperset_card_eq h3
    (show (B \ U).card ≤ W.card - U.card by rw [Finset.card_sdiff_of_subset hUB]; omega)
    (Nat.sub_le _ _)
  refine ⟨W', hW2, hW3, ?_⟩
  rw [eq_top_iff, ← hBtop]
  refine span_mono ?_
  intro x hx
  by_cases h : x ∈ U
  · simp [h]
  · have := hW1 (Finset.mem_sdiff.2 ⟨hx, h⟩)
    simp [this]

end Thousand.AlgebraExchange
