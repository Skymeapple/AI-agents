import Mathlib

/-! # Second-price auctions and the VCG mechanism (69) -/

namespace Discipline.Auction

open Finset

variable {N : Type*} [Fintype N] [DecidableEq N]

/-! ## The second-price auction -/

section SecondPrice

variable [Nontrivial N]

theorem erase_ne (i : N) : (univ.erase i).Nonempty := by
  obtain ⟨j, hj⟩ := exists_ne i
  exact ⟨j, by simp [hj]⟩

/-- The highest bid of the others. -/
noncomputable def highestOther (b : N → ℝ) (i : N) : ℝ := (univ.erase i).sup' (erase_ne i) b

/-- A rule `win` that gives the object to one of the highest bidders (ties broken in any way). -/
def IsHighest (win : (N → ℝ) → N) : Prop := ∀ (b : N → ℝ) (j : N), b j ≤ b (win b)

/-- Utility of bidder `i` with value `v`: the winner gets the object and pays the highest bid of the
others, which is the second highest bid; the losers pay nothing. -/
noncomputable def utility (win : (N → ℝ) → N) (v : ℝ) (b : N → ℝ) (i : N) : ℝ :=
  if win b = i then v - highestOther b i else 0

theorem highestOther_update (b : N → ℝ) (i : N) (x : ℝ) :
    highestOther (Function.update b i x) i = highestOther b i :=
  sup'_congr _ rfl fun j hj => Function.update_of_ne (ne_of_mem_erase hj) _ _

/-- The utility from a truthful bid is the larger of `v - (highest other bid)` and `0`. -/
theorem utility_truthful {win : (N → ℝ) → N} (hw : IsHighest win) (v : ℝ) (b : N → ℝ) (i : N) :
    utility win v (Function.update b i v) i = max (v - highestOther b i) 0 := by
  unfold utility
  rw [highestOther_update]
  split_ifs with h
  · have : highestOther b i ≤ v := by
      refine sup'_le _ _ fun j hj => ?_
      have := hw (Function.update b i v) j
      rwa [h, Function.update_self, Function.update_of_ne (ne_of_mem_erase hj)] at this
    rw [max_eq_left]; linarith
  · have h1 := hw (Function.update b i v) i
    rw [Function.update_self, Function.update_of_ne h] at h1
    have h2 : b (win (Function.update b i v)) ≤ highestOther b i :=
      le_sup' b (mem_erase.2 ⟨h, mem_univ _⟩)
    rw [max_eq_right]; linarith

theorem utility_le (win : (N → ℝ) → N) (v : ℝ) (b : N → ℝ) (i : N) :
    utility win v b i ≤ max (v - highestOther b i) 0 := by
  unfold utility; split_ifs <;> simp

/-- Entry 69, **Vickrey auction**: bidding one's value `v` is at least as good as any bid `x`, whatever the
others bid, and for every other bid `x ≠ v` there are bids of the others against which it is strictly
better. So truthful bidding is weakly dominant. -/
theorem truthful_dominant {win : (N → ℝ) → N} (hw : IsHighest win) (v : ℝ) (i : N) :
    (∀ b x, utility win v (Function.update b i x) i ≤ utility win v (Function.update b i v) i) ∧
    ∀ x, x ≠ v → ∃ b, utility win v (Function.update b i x) i <
      utility win v (Function.update b i v) i := by
  constructor
  · intro b x
    rw [utility_truthful hw, ← highestOther_update b i x]
    exact utility_le _ _ _ _
  · intro x hx
    refine ⟨fun _ => (x + v) / 2, ?_⟩
    have h1 : highestOther (fun _ : N => (x + v) / 2) i = (x + v) / 2 := sup'_const _ _
    rw [utility_truthful hw, utility, highestOther_update, h1]
    obtain ⟨j, hj⟩ := exists_ne i
    rcases lt_or_gt_of_ne hx with h | h
    · rw [if_neg, max_eq_left (by linarith)]
      · linarith
      · intro hi
        have := hw (Function.update (fun _ => (x + v) / 2) i x) j
        rw [hi, Function.update_self, Function.update_of_ne hj] at this
        linarith
    · rw [if_pos, max_eq_right (by linarith)]
      · linarith
      · by_contra hi
        have := hw (Function.update (fun _ => (x + v) / 2) i x) i
        rw [Function.update_self, Function.update_of_ne hi] at this
        linarith

omit [DecidableEq N] [Nontrivial N] in
/-- Entry 69, with truthful bids the object goes to a bidder who values it most, so the allocation is
efficient: no random or deterministic assignment `q` of the object has a larger total value. If the values
are nonnegative, this includes assignments that may leave the object unsold (`∑ q ≤ 1`). -/
theorem vickrey_efficient {win : (N → ℝ) → N} (hw : IsHighest win) (v : N → ℝ) :
    (∀ j, v j ≤ v (win v)) ∧
    (∀ q : N → ℝ, (∀ j, 0 ≤ q j) → ∑ j, q j = 1 → ∑ j, q j * v j ≤ v (win v)) ∧
    ((∀ j, 0 ≤ v j) → ∀ q : N → ℝ, (∀ j, 0 ≤ q j) → ∑ j, q j ≤ 1 → ∑ j, q j * v j ≤ v (win v)) := by
  have key : ∀ q : N → ℝ, (∀ j, 0 ≤ q j) → ∑ j, q j * v j ≤ (∑ j, q j) * v (win v) := fun q h0 => by
    rw [sum_mul]; gcongr with j; exacts [h0 j, hw v j]
  refine ⟨hw v, fun q h0 h1 => ?_, fun hv q h0 h1 => ?_⟩
  · simpa [h1] using key q h0
  · exact (key q h0).trans (mul_le_of_le_one_left (hv _) h1)

end SecondPrice

/-! ## The Vickrey-Clarke-Groves mechanism -/

section VCG

variable {X : Type*}

/-- `choose` picks an outcome that maximises the sum of the reported valuations. -/
def IsEfficientChoice (choose : (N → X → ℝ) → X) : Prop :=
  ∀ (b : N → X → ℝ) (x : X), ∑ i, b i x ≤ ∑ i, b i (choose b)

/-- The payment of `i` in a Groves mechanism: a term `h i b` minus the reported welfare of the others. -/
noncomputable def payment (choose : (N → X → ℝ) → X) (h : N → (N → X → ℝ) → ℝ) (b : N → X → ℝ)
    (i : N) : ℝ := h i b - ∑ j ∈ univ.erase i, b j (choose b)

/-- Entry 69, **truthfulness of the VCG (Groves) mechanism**: if the outcome maximises reported welfare
and the term `h i` in the payment of `i` does not depend on the report of `i`, then reporting the true
valuation `v` is a dominant strategy. -/
theorem vcg_truthful {choose : (N → X → ℝ) → X} (hc : IsEfficientChoice choose)
    {h : N → (N → X → ℝ) → ℝ} (hh : ∀ i b x, h i (Function.update b i x) = h i b)
    (i : N) (v : X → ℝ) (b : N → X → ℝ) (x : X → ℝ) :
    v (choose (Function.update b i x)) - payment choose h (Function.update b i x) i ≤
      v (choose (Function.update b i v)) - payment choose h (Function.update b i v) i := by
  have h1 := hc (Function.update b i v) (choose (Function.update b i x))
  rw [← add_sum_erase _ _ (mem_univ i), ← add_sum_erase _ _ (mem_univ i)] at h1
  have h2 : ∀ (y : X → ℝ) (z : X), ∑ j ∈ univ.erase i, Function.update b i y j z =
      ∑ j ∈ univ.erase i, b j z := fun y z =>
    sum_congr rfl fun j hj => by rw [Function.update_of_ne (ne_of_mem_erase hj)]
  unfold payment
  rw [hh, hh]
  simp only [h2, Function.update_self] at h1 ⊢
  linarith

variable [Fintype X] [Nonempty X]

/-- Clarke's pivot term: the best the others could reach without `i`. -/
noncomputable def pivot (i : N) (b : N → X → ℝ) : ℝ :=
  univ.sup' univ_nonempty fun x => ∑ j ∈ univ.erase i, b j x

/-- Entry 69, **the VCG mechanism** (Clarke's pivot payments): the outcome under truthful reports is
efficient, truthful reports are dominant, no payment is negative, and with nonnegative valuations nobody
who reports truthfully has negative utility. -/
theorem vcg {choose : (N → X → ℝ) → X} (hc : IsEfficientChoice choose) (v : N → X → ℝ) :
    (∀ x, ∑ i, v i x ≤ ∑ i, v i (choose v)) ∧
    (∀ i (b : N → X → ℝ) (x : X → ℝ),
      v i (choose (Function.update b i x)) - payment choose pivot (Function.update b i x) i ≤
      v i (choose (Function.update b i (v i))) - payment choose pivot (Function.update b i (v i)) i) ∧
    (∀ b i, 0 ≤ payment choose pivot b i) ∧
    ∀ i (b : N → X → ℝ), (∀ x, 0 ≤ v i x) → b i = v i →
      0 ≤ v i (choose b) - payment choose pivot b i := by
  refine ⟨hc v, fun i b x => vcg_truthful hc (fun i b x => ?_) i (v i) b x, fun b i => ?_,
    fun i b hv hb => ?_⟩
  · refine sup'_congr _ rfl fun y _ => sum_congr rfl fun j hj => ?_
    rw [Function.update_of_ne (ne_of_mem_erase hj)]
  · exact sub_nonneg.2 (le_sup' (fun x => ∑ j ∈ univ.erase i, b j x) (mem_univ _))
  · obtain ⟨x, -, hx⟩ := exists_mem_eq_sup' (univ_nonempty (α := X)) fun x => ∑ j ∈ univ.erase i, b j x
    have h1 := hc b x
    rw [← add_sum_erase _ _ (mem_univ i), ← add_sum_erase _ _ (mem_univ i), hb] at h1
    have h2 := hv x
    unfold payment pivot
    rw [hx]
    linarith

/-- For outcomes "`x` gets the object" and nonnegative bids the pivot payment of the winner is the highest other bid, that of the losers is `0`. -/
theorem vcg_single_object [Nontrivial N] {win : (N → ℝ) → N} (hw : IsHighest win) (b : N → ℝ)
    (hb : ∀ i, 0 ≤ b i) (i : N) :
    (pivot i fun j x => if x = j then b j else 0) -
      ∑ j ∈ univ.erase i, (if win b = j then b j else 0) =
      if win b = i then highestOther b i else 0 := by
  have h1 : (pivot i fun j x => if x = j then b j else 0) = highestOther b i := by
    unfold pivot highestOther
    simp only [sum_ite_eq, mem_erase, mem_univ, and_true]
    refine le_antisymm (sup'_le _ _ fun x _ => ?_) (sup'_le _ _ fun x hx => ?_)
    · split_ifs with h
      · exact le_sup' b (mem_erase.2 ⟨h, mem_univ _⟩)
      · obtain ⟨j, hj⟩ := erase_ne i
        exact (hb j).trans (le_sup' b hj)
    · refine le_trans ?_ (le_sup' _ (mem_univ x))
      rw [if_pos (ne_of_mem_erase hx)]
  rw [h1, sum_ite_eq]
  by_cases h : win b = i
  · simp [h]
  · simp only [mem_erase, mem_univ, and_true, ne_eq, h, not_false_eq_true, if_true, if_false]
    rw [sub_eq_zero]
    exact le_antisymm (sup'_le _ _ fun j _ => hw b j) (le_sup' b (mem_erase.2 ⟨h, mem_univ _⟩))

/-- The valuation of the outcomes "`x` gets the object" by a bidder `j` who bids `b j` for it. -/
def report (b : N → ℝ) : N → N → ℝ := fun j x => if x = j then b j else 0

/-- Entry 69, **the Vickrey auction is the VCG mechanism for one object**: if the outcomes are "`x` gets
the object" and the bids are nonnegative, a VCG mechanism gives the object to a highest bidder, who pays
the highest bid of the others, and the losers pay nothing. -/
theorem vcg_is_vickrey [Nontrivial N] {choose : (N → N → ℝ) → N} (hc : IsEfficientChoice choose) :
    IsHighest (fun b => choose (report b)) ∧ ∀ b : N → ℝ, (∀ i, 0 ≤ b i) → ∀ i,
      payment choose pivot (report b) i = if choose (report b) = i then highestOther b i else 0 := by
  have hw : IsHighest (fun b => choose (report b)) := fun b j => by simpa [report] using hc (report b) j
  exact ⟨hw, fun b hb i => vcg_single_object hw b hb i⟩

end VCG

end Discipline.Auction
