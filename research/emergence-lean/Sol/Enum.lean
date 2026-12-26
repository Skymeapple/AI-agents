import Defs

/-! Enumerating maps `Fin n → Fin n` as base-`n` digits of `i < nⁿ`, so that
`decide +kernel` can run over a plain range of naturals. -/

namespace Emergence

open Finset

/-- The map whose value at `x` is the `x`-th base-`n` digit of `i`. -/
def dec (n : ℕ) [NeZero n] (i : ℕ) : Fin n → Fin n :=
  fun x => Fin.ofNat n (i / n ^ (x : ℕ))

theorem dec_eq (n : ℕ) [NeZero n] (i : Fin (n ^ n)) :
    dec n i = finFunctionFinEquiv.symm i := by
  funext x
  apply Fin.ext
  simp [dec, Fin.ofNat, finFunctionFinEquiv]

theorem exists_map_iff (n : ℕ) [NeZero n] (P : (Fin n → Fin n) → Prop) :
    (∃ p, P p) ↔ ∃ i ∈ range (n ^ n), P (dec n i) := by
  constructor
  · rintro ⟨p, hp⟩
    refine ⟨finFunctionFinEquiv p, Finset.mem_range.mpr (finFunctionFinEquiv p).isLt, ?_⟩
    rw [dec_eq]; simpa using hp
  · rintro ⟨i, _, hi⟩
    exact ⟨_, hi⟩

theorem card_filter_map (n : ℕ) [NeZero n] (P : (Fin n → Fin n) → Prop) [DecidablePred P] :
    #(univ.filter P) = ∑ i ∈ range (n ^ n), if P (dec n i) then 1 else 0 := by
  rw [Finset.card_filter, ← Fin.sum_univ_eq_sum_range (fun i => if P (dec n i) then 1 else 0)]
  rw [← Equiv.sum_comp (finFunctionFinEquiv (m := n) (n := n)).symm]
  apply Finset.sum_congr rfl
  intro i _
  rw [dec_eq]

end Emergence
