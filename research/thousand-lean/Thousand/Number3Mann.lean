import Mathlib.Combinatorics.Schnirelmann
import Mathlib.Algebra.Group.Pointwise.Set.Basic
import Mathlib.Tactic

/-! # Mann's theorem on the Schnirelmann density of a sum -/

open Finset
open scoped Pointwise

namespace Thousand.Number3Mann

open scoped Classical in
/-- The number of elements `a` of `A` with `1 ≤ a ≤ n`. -/
noncomputable def cnt (A : Set ℕ) (n : ℕ) : ℕ := ((Ioc 0 n).filter (· ∈ A)).card

open scoped Classical in
/-- Counting in an interval. -/
theorem cnt_add (A : Set ℕ) (m k : ℕ) : cnt A (m + k) = cnt A m + ((Ioc m (m + k)).filter (· ∈ A)).card := by
  rw [cnt, cnt, ← card_union_of_disjoint, ← filter_union, Ioc_union_Ioc_eq_Ioc (Nat.zero_le _) (by omega)]
  exact disjoint_filter_filter (Ioc_disjoint_Ioc_of_le le_rfl)

theorem cnt_mono {A B : Set ℕ} {n : ℕ} (h : ∀ x ≤ n, x ∈ A → x ∈ B) : cnt A n ≤ cnt B n := by
  classical
  exact card_le_card fun x hx => by
    rw [mem_filter, mem_Ioc] at hx ⊢
    exact ⟨hx.1, h x hx.1.2 hx.2⟩

/-- If `b ∈ A` and `b + a ∈ A` for the `a ∈ A` up to `r`, then there are at least `A(r)` elements after `b`. -/
theorem cnt_shift {A : Set ℕ} {b r : ℕ} (h : ∀ a ∈ A, a ≤ r → a + b ∈ A) : cnt A b + cnt A r ≤ cnt A (b + r) := by
  classical
  rw [cnt_add]
  refine Nat.add_le_add_left ?_ _
  rw [cnt, ← card_image_of_injective _ (add_left_injective b)]
  refine card_le_card fun x hx => ?_
  obtain ⟨a, ha, rfl⟩ := mem_image.1 hx
  rw [mem_filter, mem_Ioc] at ha ⊢
  exact ⟨by constructor <;> omega, h a ha.2 ha.1.2⟩

theorem cnt_pred {A : Set ℕ} {b : ℕ} (hb : 0 < b) (hA : b ∈ A) : cnt A b = cnt A (b - 1) + 1 := by
  classical
  obtain ⟨c, rfl⟩ : ∃ c, b = c + 1 := ⟨b - 1, by omega⟩
  rw [cnt_add, Nat.add_sub_cancel]
  congr 1
  rw [card_eq_one]
  refine ⟨c + 1, ?_⟩
  ext x
  rw [mem_filter, mem_Ioc, mem_singleton]
  constructor
  · rintro ⟨h, -⟩; omega
  · rintro rfl; exact ⟨by omega, hA⟩

/-- **Mann's theorem**, local form (proof with Dyson's transformation): if `0 ∈ A`, `0 ∈ B` and
`A(m) + B(m) ≥ γ m` for `m = 1, …, n`, where `γ ≤ 1`, then `(A + B)(n) ≥ γ n`. -/
theorem mann_local {γ : ℝ} (hγ : γ ≤ 1) (n : ℕ) : ∀ A B : Set ℕ, 0 ∈ A → 0 ∈ B →
    (∀ m ≤ n, γ * m ≤ cnt A m + cnt B m) → γ * n ≤ cnt (A + B) n := by
  classical
  induction n using Nat.strong_induction_on with
  | _ n ihn =>
  suffices H : ∀ k, ∀ A B : Set ℕ, cnt B n = k → 0 ∈ A → 0 ∈ B → (∀ m ≤ n, γ * m ≤ cnt A m + cnt B m) →
      γ * n ≤ cnt (A + B) n from fun A B => H _ A B rfl
  intro k
  induction k using Nat.strong_induction_on with
  | _ k ihk =>
  intro A B hk hA0 hB0 hAB
  have hsub : ∀ x, x ∈ A → x ∈ A + B := fun x hx => ⟨x, hx, 0, hB0, add_zero x⟩
  by_cases hex : ∃ e, e ∈ A ∧ ∃ b ∈ B, e + b ≤ n ∧ e + b ∉ A
  · -- Dyson's transformation with the least such `e`
    obtain ⟨heA, b₁, hb₁, hb₁n, hb₁A⟩ := Nat.find_spec hex
    set e := Nat.find hex with he
    have hmin : ∀ a < e, a ∈ A → ∀ b ∈ B, a + b ≤ n → a + b ∈ A := fun a ha haA b hb hab => by
      by_contra h
      exact Nat.find_min hex ha ⟨haA, b, hb, hab, h⟩
    obtain ⟨B', hB'⟩ : ∃ B' : Set ℕ, ∀ b, b ∈ B' ↔ b ∈ B ∧ e + b ≤ n ∧ e + b ∉ A := ⟨{b | _}, fun _ => Iff.rfl⟩
    obtain ⟨A₁, hA₁'⟩ : ∃ A₁ : Set ℕ, ∀ x, x ∈ A₁ ↔ x ∈ A ∨ ∃ b ∈ B', e + b = x := ⟨{x | _}, fun _ => Iff.rfl⟩
    obtain ⟨B₁, hB₁'⟩ : ∃ B₁ : Set ℕ, ∀ x, x ∈ B₁ ↔ x ∈ B ∧ x ∉ B' := ⟨{x | _}, fun _ => Iff.rfl⟩
    have hB'0 : 0 ∉ B' := fun h => ((hB' _).1 h).2.2 (by rwa [add_zero])
    have hBsplit (m) : cnt B m = cnt B₁ m + cnt B' m := by
      rw [cnt, cnt, cnt, ← card_union_of_disjoint]
      · congr 1
        ext x
        simp only [mem_filter, mem_union, hB₁']
        have : x ∈ B' → x ∈ B := fun h => ((hB' x).1 h).1
        tauto
      · rw [disjoint_left]
        intro x hx hx'
        exact ((hB₁' x).1 (mem_filter.1 hx).2).2 (mem_filter.1 hx').2
    have hlt : cnt B₁ n < cnt B n := by
      rw [hBsplit]
      have : 0 < cnt B' n := by
        refine card_pos.2 ⟨b₁, mem_filter.2 ⟨mem_Ioc.2 ⟨?_, by omega⟩, (hB' _).2 ⟨hb₁, hb₁n, hb₁A⟩⟩⟩
        rcases Nat.eq_zero_or_pos b₁ with h | h
        · subst h; exact absurd heA (by simpa using hb₁A)
        · exact h
      omega
    have hsum : cnt (A₁ + B₁) n ≤ cnt (A + B) n := by
      refine cnt_mono ?_
      rintro x hx ⟨a, ha, b, hb, rfl⟩
      simp only at hx ⊢
      rw [hB₁'] at hb
      rcases (hA₁' a).1 ha with ha | ⟨b', hb', rfl⟩
      · exact ⟨a, ha, b, hb.1, rfl⟩
      · have h1 : e + b ∈ A := by
          by_contra h
          exact hb.2 ((hB' b).2 ⟨hb.1, by omega, h⟩)
        exact ⟨e + b, h1, b', ((hB' b').1 hb').1, by simp only; omega⟩
    refine (ihk _ (hk ▸ hlt) A₁ B₁ rfl ((hA₁' 0).2 (.inl hA0)) ((hB₁' 0).2 ⟨hB0, hB'0⟩) fun m hm => ?_).trans (by exact_mod_cast hsum)
    -- the new elements of `A₁`
    have hA₁ : cnt A m + ((Ioc 0 (m - e)).filter (· ∈ B')).card ≤ cnt A₁ m := by
      rw [← card_image_of_injective _ (add_right_injective e), cnt, cnt, ← card_union_of_disjoint]
      · refine card_le_card fun x hx => ?_
        rcases mem_union.1 hx with hx | hx
        · exact mem_filter.2 ⟨(mem_filter.1 hx).1, (hA₁' x).2 (.inl (mem_filter.1 hx).2)⟩
        · obtain ⟨b, hb, rfl⟩ := mem_image.1 hx
          rw [mem_filter, mem_Ioc] at hb ⊢
          exact ⟨by constructor <;> omega, (hA₁' _).2 (.inr ⟨b, hb.2, rfl⟩)⟩
      · rw [disjoint_left]
        intro x hx hx'
        obtain ⟨b, hb, rfl⟩ := mem_image.1 hx'
        exact ((hB' b).1 (mem_filter.1 hb).2).2.2 (mem_filter.1 hx).2
    by_cases hb : ∃ b, b ∈ B' ∧ m - e < b ∧ b ≤ m
    · obtain ⟨hb1, hb2, hb3⟩ := Nat.find_spec hb
      set b₀ := Nat.find hb with hb₀
      rw [hB'] at hb1
      have hbmin : ∀ b ∈ B', m - e < b → b ≤ m → b₀ ≤ b := fun b h1 h2 h3 => Nat.find_min' hb ⟨h1, h2, h3⟩
      have hpos : 0 < b₀ := by omega
      have he0 : 0 < e := by omega
      obtain ⟨r, hr⟩ : ∃ r, m = b₀ + r := ⟨m - b₀, by omega⟩
      have hre : r < e := by omega
      have hb₀A : b₀ ∈ A := by simpa using hmin 0 he0 hA0 b₀ hb1.1 (by omega)
      have h1 : γ * r ≤ cnt A r := by
        refine (ihn r (by omega) A B hA0 hB0 fun j hj => hAB j (by omega)).trans ?_
        have : cnt (A + B) r ≤ cnt A r := by
          refine cnt_mono ?_
          rintro x hx ⟨a, ha, b, hb, rfl⟩
          simp only at hx ⊢
          exact hmin a (by omega) ha b hb (by omega)
        exact_mod_cast this
      have h2 : cnt A b₀ + cnt A r ≤ cnt A m := by
        rw [hr]
        exact cnt_shift fun a ha har => hmin a (by omega) ha b₀ hb1.1 (by omega)
      have h3 := cnt_pred hpos hb₀A
      have h4 := hAB (b₀ - 1) (by omega)
      -- the elements of `B'` in `(m - e, m]` are at least `b₀`
      have h5 : cnt B (b₀ - 1) + cnt B' m ≤ cnt B m + ((Ioc 0 (m - e)).filter (· ∈ B')).card := by
        have h6 : cnt B' m ≤ ((Ioc 0 (m - e)).filter (· ∈ B')).card + ((Ioc (b₀ - 1) m).filter (· ∈ B)).card := by
          refine (card_le_card (t := (Ioc 0 (m - e)).filter (· ∈ B') ∪ (Ioc (b₀ - 1) m).filter (· ∈ B)) ?_).trans
            (card_union_le _ _)
          intro x hx
          rw [mem_filter, mem_Ioc] at hx
          rw [mem_union, mem_filter, mem_filter, mem_Ioc, mem_Ioc]
          by_cases h7 : x ≤ m - e
          · exact .inl ⟨⟨hx.1.1, h7⟩, hx.2⟩
          · have := hbmin x hx.2 (by omega) hx.1.2
            exact .inr ⟨by omega, ((hB' x).1 hx.2).1⟩
        have h8 := cnt_add B (b₀ - 1) (m - (b₀ - 1))
        rw [show b₀ - 1 + (m - (b₀ - 1)) = m by omega] at h8
        omega
      have h6 := hBsplit m
      have h7 : cnt A (b₀ - 1) + cnt B (b₀ - 1) + 1 + cnt A r ≤ cnt A₁ m + cnt B₁ m := by omega
      have h8 : ((cnt A (b₀ - 1) + cnt B (b₀ - 1) + 1 + cnt A r : ℕ) : ℝ) ≤ ((cnt A₁ m + cnt B₁ m : ℕ) : ℝ) := by
        exact_mod_cast h7
      obtain ⟨c, hc⟩ : ∃ c, c = b₀ - 1 := ⟨_, rfl⟩
      have h9 : (m : ℝ) = c + 1 + r := by exact_mod_cast (by omega : m = c + 1 + r)
      rw [← hc] at h8 h4
      push_cast at h8
      rw [h9]
      linarith
    · have h1 : cnt B' m ≤ ((Ioc 0 (m - e)).filter (· ∈ B')).card := by
        refine card_le_card fun x hx => ?_
        rw [mem_filter, mem_Ioc] at hx ⊢
        refine ⟨⟨hx.1.1, ?_⟩, hx.2⟩
        by_contra h
        exact hb ⟨x, hx.2, by omega, hx.1.2⟩
      have h2 := hBsplit m
      refine (hAB m hm).trans ?_
      have : cnt A m + cnt B m ≤ cnt A₁ m + cnt B₁ m := by omega
      exact_mod_cast this
  · push Not at hex
    have hA : cnt A n ≤ cnt (A + B) n := cnt_mono fun x _ => hsub x
    refine le_trans ?_ (Nat.cast_le.2 hA)
    by_cases hb : ∃ b, b ∈ B ∧ 0 < b ∧ b ≤ n
    · obtain ⟨hb1, hb2, hb3⟩ := Nat.find_spec hb
      set b₀ := Nat.find hb with hb₀
      obtain ⟨r, hr⟩ : ∃ r, n = b₀ + r := ⟨n - b₀, by omega⟩
      have hb₀A : b₀ ∈ A := by simpa using hex 0 hA0 b₀ hb1 (by omega)
      have h1 : γ * r ≤ cnt A r := by
        refine (ihn r (by omega) A B hA0 hB0 fun j hj => hAB j (by omega)).trans ?_
        have : cnt (A + B) r ≤ cnt A r := by
          refine cnt_mono ?_
          rintro x hx ⟨a, ha, b, hb, rfl⟩
          simp only at hx ⊢
          exact hex a ha b hb (by omega)
        exact_mod_cast this
      have h2 : cnt A b₀ + cnt A r ≤ cnt A n := by
        conv_rhs => rw [hr]
        exact cnt_shift fun a ha har => hex a ha b₀ hb1 (by omega)
      have h3 := cnt_pred hb2 hb₀A
      have h4 := hAB (b₀ - 1) (by omega)
      have h5 : cnt B (b₀ - 1) = 0 := by
        rw [cnt, card_eq_zero, filter_eq_empty_iff]
        intro x hx hxB
        rw [mem_Ioc] at hx
        exact Nat.find_min hb (show x < b₀ by omega) ⟨hxB, hx.1, by omega⟩
      have h7 : cnt A (b₀ - 1) + 1 + cnt A r ≤ cnt A n := by omega
      have h8 : ((cnt A (b₀ - 1) + 1 + cnt A r : ℕ) : ℝ) ≤ (cnt A n : ℝ) := by exact_mod_cast h7
      rw [h5] at h4
      obtain ⟨c, hc⟩ : ∃ c, c = b₀ - 1 := ⟨_, rfl⟩
      have h9 : (n : ℝ) = c + 1 + r := by exact_mod_cast (by omega : n = c + 1 + r)
      rw [← hc] at h8 h4
      push_cast at h8 h4
      rw [h9]
      linarith
    · have h1 : cnt B n = 0 := by
        rw [cnt, card_eq_zero, filter_eq_empty_iff]
        intro x hx hxB
        rw [mem_Ioc] at hx
        exact hb ⟨x, hxB, hx⟩
      have := hAB n le_rfl
      rw [h1] at this
      simpa using this

open scoped Classical in
/-- Q2482753, **Mann's theorem**: let `A` and `B` be sets of natural numbers that contain `0`. The
Schnirelmann density of `A + B` is at least `min 1 (σ A + σ B)`, where `σ A` is the infimum of `A(n) / n` over
`n ≥ 1` and `A(n)` is the number of elements of `A` between `1` and `n`. -/
theorem mann (A B : Set ℕ) (hA : 0 ∈ A) (hB : 0 ∈ B) :
    min 1 (schnirelmannDensity A + schnirelmannDensity B) ≤ schnirelmannDensity (A + B) := by
  refine le_schnirelmannDensity_iff.2 fun n hn => ?_
  rw [le_div_iff₀ (by exact_mod_cast hn)]
  refine mann_local (min_le_left _ _) n A B hA hB fun m _ => ?_
  refine (mul_le_mul_of_nonneg_right (min_le_right _ _) (Nat.cast_nonneg m)).trans ?_
  rw [add_mul]
  exact add_le_add (schnirelmannDensity_mul_le_card_filter (A := A)) (schnirelmannDensity_mul_le_card_filter (A := B))

open scoped Classical in
/-- The same for arbitrary sets `A` and `B` and the set `A ∪ B ∪ (A + B)` of the sums with at most one term
from each of them. -/
theorem mann' (A B : Set ℕ) :
    min 1 (schnirelmannDensity A + schnirelmannDensity B) ≤ schnirelmannDensity (A ∪ B ∪ (A + B)) := by
  have h (A : Set ℕ) [DecidablePred (· ∈ insert 0 A)] : schnirelmannDensity (insert 0 A) = schnirelmannDensity A :=
    schnirelmannDensity_congr' fun n hn => by rw [Set.mem_insert_iff]; simp [hn.ne']
  have h1 := mann (insert 0 A) (insert 0 B) (Set.mem_insert _ _) (Set.mem_insert _ _)
  rw [h, h] at h1
  refine h1.trans (le_of_eq (schnirelmannDensity_congr' fun n hn => ?_))
  constructor
  · rintro ⟨a, rfl | ha, b, rfl | hb, rfl⟩
    · exact absurd hn (lt_irrefl _)
    · exact .inl (.inr (by simpa using hb))
    · exact .inl (.inl (by simpa using ha))
    · exact .inr ⟨a, ha, b, hb, rfl⟩
  · rintro ((ha | hb) | ⟨a, ha, b, hb, rfl⟩)
    · exact ⟨n, .inr ha, 0, .inl rfl, add_zero n⟩
    · exact ⟨0, .inl rfl, n, .inr hb, zero_add n⟩
    · exact ⟨a, .inr ha, b, .inr hb, rfl⟩

end Thousand.Number3Mann
