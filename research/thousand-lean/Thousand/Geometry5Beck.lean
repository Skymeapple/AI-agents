import Thousand.Combinatorics2SzemerediTrotter

/-! # Beck's theorem -/

namespace Thousand.Beck

open Finset Module

/-- The Euclidean plane. -/
abbrev Plane := EuclideanSpace ℝ (Fin 2)

open Classical in
/-- The lines that are determined by `P`: those that pass through at least two points of `P`. -/
noncomputable def lines (P : Finset Plane) : Finset (AffineSubspace ℝ Plane) := P.offDiag.image fun x => line[ℝ, x.1, x.2]

open Classical in
/-- The points of `P` on the line `l`. -/
noncomputable def on (P : Finset Plane) (l : AffineSubspace ℝ Plane) : Finset Plane := P.filter (· ∈ l)

theorem finrank_line {P : Finset Plane} {l : AffineSubspace ℝ Plane} (hl : l ∈ lines P) : finrank ℝ l.direction = 1 := by
  classical
  obtain ⟨⟨p, q⟩, h, rfl⟩ := mem_image.1 hl
  have hpq : p ≠ q := (mem_offDiag.1 h).2.2
  rw [direction_affineSpan, vectorSpan_pair]
  exact finrank_span_singleton (vsub_ne_zero.2 hpq)

/-- There are few lines with many points (a consequence of the theorem of Szemerédi and Trotter). -/
theorem rich_lines (P : Finset Plane) (L : Finset (AffineSubspace ℝ Plane)) (hL : ∀ l ∈ L, finrank ℝ l.direction = 1) {k : ℝ} (hk : 2 ≤ k) (h : ∀ l ∈ L, k ≤ ((on P l).card : ℝ)) :
    (L.card : ℝ) ≤ 8000 * P.card ^ 2 / k ^ 3 + 24 * P.card / k := by
  classical
  have hk0 : 0 < k := by linarith
  have h1 := SzemerediTrotter.szemeredi_trotter P L hL
  have h2 : k * L.card ≤ (((P ×ˢ L).filter fun x => x.1 ∈ x.2).card : ℝ) := by
    have e : ((P ×ˢ L).filter fun x => x.1 ∈ x.2).card = ∑ l ∈ L, (on P l).card := by
      rw [card_filter, sum_product_right]
      exact sum_congr rfl fun l _ => by rw [on, card_filter]
    rw [e, mul_comm, ← nsmul_eq_mul, ← sum_const]; push_cast
    exact sum_le_sum h
  set n : ℝ := (P.card : ℝ)
  set m : ℝ := (L.card : ℝ)
  have hn : 0 ≤ n := Nat.cast_nonneg _
  have hm : 0 ≤ m := Nat.cast_nonneg _
  have h3 : k * m / 2 ≤ 5 * (n * m) ^ (2 / 3 : ℝ) + 6 * n := by nlinarith
  have p1 : 0 ≤ 8000 * n ^ 2 / k ^ 3 := by positivity
  have p2 : 0 ≤ 24 * n / k := by positivity
  rcases le_total (k * m) (24 * n) with h4 | h4
  · have : m ≤ 24 * n / k := by rw [le_div_iff₀ hk0]; linarith
    linarith
  · have h5 : k * m ≤ 20 * (n * m) ^ (2 / 3 : ℝ) := by linarith
    have h6 : (k * m) ^ 3 ≤ 8000 * (n * m) ^ 2 := by
      have h7 := pow_le_pow_left₀ (by positivity) h5 3
      have h8 : ((n * m) ^ (2 / 3 : ℝ)) ^ 3 = (n * m) ^ 2 := by
        rw [← Real.rpow_natCast ((n * m) ^ (2 / 3 : ℝ)) 3, ← Real.rpow_mul (by positivity)]; norm_num
      rw [mul_pow 20, h8] at h7
      linarith
    have : m ≤ 8000 * n ^ 2 / k ^ 3 := by
      rcases hm.eq_or_lt with h0 | h0
      · rw [← h0]; positivity
      · rw [le_div_iff₀ (by positivity)]
        have h8 : m ^ 2 * (m * k ^ 3) ≤ m ^ 2 * (8000 * n ^ 2) := by nlinarith
        exact le_of_mul_le_mul_left h8 (by positivity)
    linarith

/-- Q3527011, **Beck's theorem**: there is a constant `c > 0`, such that for every set of `n ≥ 2` points in the plane, there is a line with at least `c n` of the points, or the points determine at least `c n ^ 2` different lines (lines through at least two of the points). Here `c = 2 ^ (-41)`. -/
theorem beck : ∃ c : ℝ, 0 < c ∧ ∀ P : Finset Plane, 2 ≤ P.card →
    (∃ l : AffineSubspace ℝ Plane, finrank ℝ l.direction = 1 ∧ c * P.card ≤ ((on P l).card : ℝ)) ∨ c * (P.card : ℝ) ^ 2 ≤ ((lines P).card : ℝ) := by
  classical
  refine ⟨1 / 2 ^ 41, by positivity, fun P hP => ?_⟩
  by_contra hcon
  push Not at hcon
  obtain ⟨hA, hB⟩ := hcon
  set n : ℝ := (P.card : ℝ) with hn
  have hn2 : (2 : ℝ) ≤ n := by rw [hn]; exact_mod_cast hP
  have hA' : ∀ l ∈ lines P, ((on P l).card : ℝ) < n / 2 ^ 41 := fun l hl => by have := hA l (finrank_line hl); rw [one_div_mul_eq_div] at this; exact this
  -- the number of ordered pairs
  have pairs : n ^ 2 - n ≤ ∑ l ∈ lines P, ((on P l).card : ℝ) ^ 2 := by
    have h1 : P.offDiag.card = ∑ l ∈ lines P, (P.offDiag.filter fun x => line[ℝ, x.1, x.2] = l).card := card_eq_sum_card_image _ _
    have h2 : ∀ l ∈ lines P, (P.offDiag.filter fun x => line[ℝ, x.1, x.2] = l).card ≤ (on P l).card ^ 2 := by
      intro l _
      rw [pow_two, ← card_product]
      refine card_le_card fun x hx => ?_
      rw [mem_filter, mem_offDiag] at hx
      obtain ⟨⟨a, b, -⟩, rfl⟩ := hx
      exact mem_product.2 ⟨mem_filter.2 ⟨a, left_mem_affineSpan_pair ℝ _ _⟩, mem_filter.2 ⟨b, right_mem_affineSpan_pair ℝ _ _⟩⟩
    have h3 : (P.offDiag.card : ℝ) ≤ ∑ l ∈ lines P, ((on P l).card : ℝ) ^ 2 := by rw [h1]; exact_mod_cast sum_le_sum h2
    have h4 : (P.offDiag.card : ℝ) = n ^ 2 - n := by
      rw [offDiag_card, Nat.cast_sub (Nat.le_mul_self _)]; push_cast; ring
    linarith
  have half : n ^ 2 / 2 ≤ n ^ 2 - n := by nlinarith
  -- the lines with few points
  let s : Finset (AffineSubspace ℝ Plane) := (lines P).filter fun l => (on P l).card < 2 ^ 18
  have small : ∑ l ∈ s, ((on P l).card : ℝ) ^ 2 ≤ n ^ 2 / 32 := by
    have h1 : ∀ l ∈ s, ((on P l).card : ℝ) ^ 2 ≤ (2 ^ 18) ^ 2 := fun l hl => by
      have : ((on P l).card : ℝ) ≤ 2 ^ 18 := by exact_mod_cast (mem_filter.1 hl).2.le
      gcongr
    refine (sum_le_card_nsmul _ _ _ h1).trans ?_
    rw [nsmul_eq_mul]
    have h2 : (s.card : ℝ) ≤ (lines P).card := by exact_mod_cast card_filter_le _ _
    have h3 : (s.card : ℝ) ≤ n ^ 2 / 2 ^ 41 := by rw [one_div_mul_eq_div] at hB; linarith
    calc _ ≤ n ^ 2 / 2 ^ 41 * (2 ^ 18) ^ 2 := by gcongr
      _ = n ^ 2 / 32 := by ring
  -- the other lines, in dyadic groups
  let t : Finset (AffineSubspace ℝ Plane) := (lines P).filter fun l => ¬ (on P l).card < 2 ^ 18
  obtain ⟨J, hJ1, hJ2⟩ : ∃ J : ℕ, (∀ l ∈ t, Nat.log 2 (on P l).card < J) ∧ (2 : ℝ) ^ J ≤ 1 + 2 * (n / 2 ^ 41) := by
    rcases t.eq_empty_or_nonempty with h | h
    · exact ⟨0, by simp [h], by rw [pow_zero]; linarith [show 0 ≤ n / 2 ^ 41 by positivity]⟩
    · obtain ⟨l, hl, hmax⟩ := exists_max_image t (fun l => (on P l).card) h
      have hl' := mem_filter.1 hl
      refine ⟨Nat.log 2 (on P l).card + 1, fun l' hl' => Nat.lt_succ_of_le (Nat.log_mono_right (hmax l' hl')), ?_⟩
      have h1 : 2 ^ Nat.log 2 (on P l).card ≤ (on P l).card := Nat.pow_log_le_self 2 (by have := hl'.2; omega)
      have h2 : (2 : ℝ) ^ Nat.log 2 (on P l).card ≤ (on P l).card := by exact_mod_cast h1
      have h3 := hA' l hl'.1
      rw [pow_succ]; linarith
  have level : ∀ j ∈ Ico 18 J, ∑ l ∈ t.filter (fun l => Nat.log 2 (on P l).card = j), ((on P l).card : ℝ) ^ 2 ≤ 32000 * n ^ 2 * (1 / 2) ^ j + 96 * n * 2 ^ j := by
    intro j hj
    have hj18 := (mem_Ico.1 hj).1
    set L := t.filter (fun l => Nat.log 2 (on P l).card = j)
    have hb : ∀ l ∈ L, (2 : ℝ) ^ j ≤ (on P l).card ∧ ((on P l).card : ℝ) ≤ 2 ^ (j + 1) := by
      intro l hl
      obtain ⟨h1, h2⟩ := mem_filter.1 hl
      have h0 : (on P l).card ≠ 0 := by have := (mem_filter.1 h1).2; omega
      have a := Nat.pow_log_le_self 2 h0
      have b := Nat.lt_pow_succ_log_self (b := 2) (by norm_num) (on P l).card
      rw [h2] at a b
      exact ⟨by exact_mod_cast a, by exact_mod_cast b.le⟩
    have h2j : (2 : ℝ) ≤ 2 ^ j := by
      calc (2 : ℝ) = 2 ^ 1 := by norm_num
        _ ≤ 2 ^ j := pow_le_pow_right₀ (by norm_num) (by omega)
    have h1 := rich_lines P L (fun l hl => finrank_line (mem_filter.1 (mem_filter.1 hl).1).1) h2j fun l hl => (hb l hl).1
    have h2 : ∀ l ∈ L, ((on P l).card : ℝ) ^ 2 ≤ (2 ^ (j + 1)) ^ 2 := fun l hl => by have := (hb l hl).2; gcongr
    refine (sum_le_card_nsmul _ _ _ h2).trans ?_
    rw [nsmul_eq_mul]
    calc _ ≤ (8000 * n ^ 2 / (2 ^ j) ^ 3 + 24 * n / 2 ^ j) * ((2 : ℝ) ^ (j + 1)) ^ 2 := by gcongr
      _ = _ := by rw [one_div, inv_pow, pow_succ]; field_simp; ring
  have large : ∑ l ∈ t, ((on P l).card : ℝ) ^ 2 ≤ n ^ 2 / 4 + n ^ 2 / 8 := by
    have h1 : ∀ l ∈ t, Nat.log 2 (on P l).card ∈ Ico 18 J := fun l hl => by
      rw [mem_Ico]
      refine ⟨?_, hJ1 l hl⟩
      have h := (mem_filter.1 hl).2
      exact (Nat.le_log_iff_pow_le (by norm_num) (by omega)).2 (by omega)
    rw [← sum_fiberwise_of_maps_to h1]
    refine (sum_le_sum level).trans ?_
    rw [sum_add_distrib, ← mul_sum, ← mul_sum]
    have g1 : ∑ j ∈ Ico 18 J, (1 / 2 : ℝ) ^ j ≤ 1 / 2 ^ 17 := by
      rcases le_total J 18 with h | h
      · rw [Ico_eq_empty_of_le h]; simp
      · rw [geom_sum_Ico (by norm_num) h]
        have : 0 ≤ (1 / 2 : ℝ) ^ J := by positivity
        rw [div_le_iff_of_neg (by norm_num)]; norm_num at this ⊢
    have g2 : ∑ j ∈ Ico 18 J, (2 : ℝ) ^ j ≤ 2 * (n / 2 ^ 41) := by
      rcases le_total J 18 with h | h
      · rw [Ico_eq_empty_of_le h, sum_empty]; positivity
      · rw [geom_sum_Ico (by norm_num) h]; norm_num at hJ2 ⊢; linarith
    have hn0 : 0 ≤ n := by linarith
    calc _ ≤ 32000 * n ^ 2 * (1 / 2 ^ 17) + 96 * n * (2 * (n / 2 ^ 41)) := by gcongr
      _ ≤ _ := by nlinarith [sq_nonneg n]
  have total : ∑ l ∈ s, ((on P l).card : ℝ) ^ 2 + ∑ l ∈ t, ((on P l).card : ℝ) ^ 2 = ∑ l ∈ lines P, ((on P l).card : ℝ) ^ 2 := sum_filter_add_sum_filter_not _ _ _
  nlinarith

end Thousand.Beck
