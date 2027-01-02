import Mathlib

/-! # Majority rule: the median voter theorem and May's theorem (63, 64) -/

namespace Discipline.Voting

open Finset

variable {N : Type*} [Fintype N]

/-! ## The median voter -/

/-- `r` (`r x y`: `x` is at least as good as `y`) is single-peaked on the line with peak `p`: on either
side of `p`, the alternative closer to `p` is strictly better. -/
def SinglePeaked {X : Type*} [LinearOrder X] (r : X → X → Prop) (p : X) : Prop :=
  (∀ x y, x < y → y ≤ p → r y x ∧ ¬ r x y) ∧ (∀ x y, p ≤ y → y < x → r y x ∧ ¬ r x y)

/-- `m` is a median of the peaks: at most half of them lie strictly on either side. -/
def IsMedian {X : Type*} [LinearOrder X] (p : N → X) (m : X) : Prop :=
  2 * #{i | p i < m} ≤ Fintype.card N ∧ 2 * #{i | m < p i} ≤ Fintype.card N

/-- `m` is a Condorcet winner: in every pairwise vote against another `x`, more voters strictly prefer
`m` to `x` than `x` to `m`. -/
def IsCondorcetWinner {X : Type*} (r : N → X → X → Prop) (m : X) : Prop :=
  ∀ x, x ≠ m → {i | r i x m ∧ ¬ r i m x}.ncard < {i | r i m x ∧ ¬ r i x m}.ncard

/-- A median peak exists, and it is the peak of some voter. -/
theorem exists_median {X : Type*} [LinearOrder X] [Nonempty N] (p : N → X) :
    ∃ i, IsMedian p (p i) := by
  classical
  -- the lowest peak such that at most half of the peaks are above it
  let S : Finset N := {i | 2 * #{j | p i < p j} ≤ Fintype.card N}
  have hS : S.Nonempty := by
    obtain ⟨i, -, hi⟩ := exists_max_image univ p univ_nonempty
    refine ⟨i, mem_filter.2 ⟨mem_univ _, ?_⟩⟩
    rw [filter_eq_empty_iff.2 fun j _ => not_lt.2 (hi j (mem_univ _))]; simp
  obtain ⟨i, hi, hmin⟩ := exists_min_image S p hS
  refine ⟨i, ?_, (mem_filter.1 hi).2⟩
  by_cases hE : ({j | p j < p i} : Finset N).Nonempty
  · obtain ⟨k, hk, hmax⟩ := exists_max_image _ p hE
    have hk' := (mem_filter.1 hk).2
    have h1 : k ∉ S := fun h => absurd (hmin k h) (not_le.2 hk')
    have h2 : Fintype.card N < 2 * #{j | p k < p j} := by simpa [S] using h1
    have h3 : #{j | p j < p i} + #{j | p k < p j} ≤ Fintype.card N := by
      rw [← card_union_of_disjoint]
      · exact card_le_univ _
      · refine disjoint_filter.2 fun j _ h h' => ?_
        exact absurd (hmax j (mem_filter.2 ⟨mem_univ _, h⟩)) (not_le.2 h')
    omega
  · rw [not_nonempty_iff_eq_empty.1 hE]; simp

/-- Entry 63, **median voter theorem**: if the number of voters is odd and all preferences on a line are
single-peaked, a median of the peaks beats every other alternative by a strict majority of all voters. -/
theorem median_majority {X : Type*} [LinearOrder X] (hodd : Odd (Fintype.card N))
    {r : N → X → X → Prop} {p : N → X} (h : ∀ i, SinglePeaked (r i) (p i)) {m : X}
    (hm : IsMedian p m) {x : X} (hx : x ≠ m) :
    Fintype.card N < 2 * {i | r i m x ∧ ¬ r i x m}.ncard := by
  classical
  obtain ⟨k, hk⟩ := hodd
  have hle : ∀ q : N → Prop, [DecidablePred q] → (∀ i, ¬ q i → r i m x ∧ ¬ r i x m) →
      Fintype.card N ≤ #{i | q i} + {i | r i m x ∧ ¬ r i x m}.ncard := by
    intro q _ hq
    have h1 : ({i | ¬ q i} : Finset N).card ≤ {i | r i m x ∧ ¬ r i x m}.ncard := by
      rw [← Set.ncard_coe_finset]
      exact Set.ncard_le_ncard (fun i hi => hq i (by simpa using hi)) (Set.toFinite _)
    have h2 : #{i | q i} + ({i | ¬ q i} : Finset N).card = Fintype.card N := by
      rw [← card_univ]; exact card_filter_add_card_filter_not (s := (univ : Finset N)) q
    omega
  rcases lt_or_gt_of_ne hx with hx | hx
  · have := hle (fun i => p i < m) fun i hi => (h i).1 _ _ hx (not_lt.1 hi)
    have := hm.1
    omega
  · have := hle (fun i => m < p i) fun i hi => (h i).2 _ _ (not_lt.1 hi) hx
    have := hm.2
    omega

/-- Entry 63, the median peak is a Condorcet winner, and it exists. -/
theorem median_voter {X : Type*} [LinearOrder X] (hodd : Odd (Fintype.card N))
    {r : N → X → X → Prop} {p : N → X} (h : ∀ i, SinglePeaked (r i) (p i)) :
    (∃ i, IsMedian p (p i)) ∧ ∀ m, IsMedian p m → IsCondorcetWinner r m := by
  haveI : Nonempty N := Fintype.card_pos_iff.1 hodd.pos
  refine ⟨exists_median p, fun m hm x hx => ?_⟩
  have h1 := median_majority hodd h hm hx
  have h2 : {i | r i x m ∧ ¬ r i m x}.ncard + {i | r i m x ∧ ¬ r i x m}.ncard ≤ Fintype.card N := by
    rw [← Set.ncard_union_eq _ (Set.toFinite _) (Set.toFinite _), ← Nat.card_eq_fintype_card]
    · exact Set.ncard_le_card _
    · exact Set.disjoint_left.2 fun i hi hi' => hi.2 hi'.1
  omega

/-! ## May's theorem -/

/-- Majority rule for two alternatives. A vote is `1`, `-1` (for the first or second alternative) or `0`
(abstention); the result is the sign of the sum, `0` being a tie. -/
def majority (v : N → SignType) : SignType := SignType.sign (∑ i, (v i : ℤ))

/-- The result does not depend on who casts which vote. -/
def Anonymous (f : (N → SignType) → SignType) : Prop := ∀ v (σ : Equiv.Perm N), f (v ∘ σ) = f v

/-- Exchanging the two alternatives in all votes exchanges them in the result. -/
def Neutral (f : (N → SignType) → SignType) : Prop := ∀ v, f (fun i => -v i) = -f v

/-- If the first alternative wins or ties, and some votes change in its favour and none against it, then
it wins. -/
def PositivelyResponsive (f : (N → SignType) → SignType) : Prop :=
  ∀ v w, 0 ≤ f v → v ≤ w → v ≠ w → f w = 1

theorem cast_le (a b : SignType) : a ≤ b ↔ (a : ℤ) ≤ b := by decide +revert
theorem cast_inj' (a b : SignType) : (a : ℤ) = b ↔ a = b := by decide +revert

theorem sum_eq (v : N → SignType) : ∑ i, (v i : ℤ) = #{i | v i = 1} - #{i | v i = -1} := by
  classical
  have : ∀ i, (v i : ℤ) = (if v i = 1 then 1 else 0) - (if v i = -1 then 1 else 0) := fun i => by
    generalize v i = a; decide +revert
  simp_rw [this, sum_sub_distrib, sum_boole]

/-- Votes with sum zero give a tie. -/
theorem tie_of_sum_zero {f : (N → SignType) → SignType} (hA : Anonymous f) (hN : Neutral f)
    {v : N → SignType} (hv : ∑ i, (v i : ℤ) = 0) : f v = 0 := by
  classical
  have h1 : #{i | v i = 1} = #{i | v i = -1} := by rw [sum_eq] at hv; omega
  -- a permutation that exchanges the two camps
  have h2 : ∀ a, Fintype.card {i // v i = a} = Fintype.card {i // -v i = a} := by
    intro a
    rw [Fintype.card_subtype, Fintype.card_subtype]
    have h3 : ∀ a b : SignType, -a = b ↔ a = -b := by decide
    simp_rw [h3]
    cases a
    · rfl
    · exact h1.symm
    · exact h1
  let σ : Equiv.Perm N := (Equiv.sigmaFiberEquiv v).symm.trans
    ((Equiv.sigmaCongrRight fun a => (h2 a |> Fintype.card_eq.1).some).trans
      (Equiv.sigmaFiberEquiv fun i => -v i))
  have hσ : (fun i => -v i) ∘ σ = v := by
    funext i
    exact ((h2 (v i) |> Fintype.card_eq.1).some ⟨i, rfl⟩).2
  have h4 : f v = -f v := by
    conv_lhs => rw [← hσ]
    rw [hA, hN]
  generalize f v = a at h4
  decide +revert

/-- Entry 64, **May's theorem**: a rule for two alternatives is anonymous, neutral and positively
responsive if and only if it is majority rule. -/
theorem may (f : (N → SignType) → SignType) :
    (Anonymous f ∧ Neutral f ∧ PositivelyResponsive f) ↔ f = majority := by
  classical
  constructor
  · rintro ⟨hA, hN, hR⟩
    have pos : ∀ v : N → SignType, 0 < ∑ i, (v i : ℤ) → f v = 1 := by
      intro v hv
      have h1 := sum_eq v
      obtain ⟨T, hT, hTc⟩ := exists_subset_card_eq
        (s := ({i | v i = 1} : Finset N)) (n := (∑ i, (v i : ℤ)).toNat) (by omega)
      let w : N → SignType := fun i => if i ∈ T then 0 else v i
      have hvT : ∀ i ∈ T, v i = 1 := fun i hi => (mem_filter.1 (hT hi)).2
      have hw : ∑ i, (w i : ℤ) = 0 := by
        have h2 : ∀ i, (w i : ℤ) = v i - if i ∈ T then 1 else 0 := fun i => by
          by_cases hi : i ∈ T <;> simp [w, hi, hvT]
        simp_rw [h2, sum_sub_distrib, sum_boole]
        simp only [filter_mem_eq_inter, univ_inter, hTc]
        omega
      refine hR w v (tie_of_sum_zero hA hN hw).ge (fun i => ?_) ?_
      · by_cases hi : i ∈ T
        · simp [w, hi, hvT]
        · simp [w, hi]
      · rintro h; rw [h] at hw; omega
    funext v
    unfold majority
    rcases lt_trichotomy (∑ i, (v i : ℤ)) 0 with h | h | h
    · rw [sign_neg h]
      have h1 := pos (fun i => -v i) (by
        have : ∀ a : SignType, ((-a : SignType) : ℤ) = -a := by decide
        simp_rw [this, sum_neg_distrib]; omega)
      rw [hN] at h1
      generalize f v = a at h1
      decide +revert
    · rw [h, sign_zero]; exact tie_of_sum_zero hA hN h
    · rw [sign_pos h]; exact pos v h
  · rintro rfl
    refine ⟨fun v σ => ?_, fun v => ?_, fun v w hv hvw hne => ?_⟩
    · unfold majority
      exact congrArg _ (Equiv.sum_comp σ fun i => (v i : ℤ))
    · have : ∀ a : SignType, ((-a : SignType) : ℤ) = -a := by decide
      unfold majority
      simp_rw [this, sum_neg_distrib]
      exact Left.sign_neg _
    · have h1 : ∑ i, (v i : ℤ) < ∑ i, (w i : ℤ) := by
        obtain ⟨i, hi⟩ := Function.ne_iff.1 hne
        exact sum_lt_sum (fun i _ => (cast_le _ _).1 (hvw i))
          ⟨i, mem_univ _, lt_of_le_of_ne ((cast_le _ _).1 (hvw i)) fun h => hi ((cast_inj' _ _).1 h)⟩
      exact sign_pos (lt_of_le_of_lt (sign_nonneg_iff.1 hv) h1)

end Discipline.Voting
