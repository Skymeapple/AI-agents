import Thousand.Probability3Cox
import Mathlib.Order.BooleanSubalgebra
import Mathlib.Data.Nat.Count

/-!
# A model of Cox's conditions

The periodic sets of natural numbers form a Boolean algebra, and the relative density `Bel A X` of `A ∩ X` in `X` satisfies all conditions of
`Thousand.Cox.IsPlausibility`, with `F (x, y) = x y` and `S x = 1 - x`. Hence the hypotheses of Cox's theorem can be satisfied.
-/

set_option autoImplicit false

open unitInterval

namespace Thousand.CoxModel

/-- `n` is a positive period of `A`. -/
def IsPeriod (n : ℕ) (A : Set ℕ) : Prop := 0 < n ∧ ∀ x, n + x ∈ A ↔ x ∈ A

theorem IsPeriod.mul {n : ℕ} {A : Set ℕ} (h : IsPeriod n A) {k : ℕ} (hk : 0 < k) : IsPeriod (n * k) A := by
  refine ⟨Nat.mul_pos h.1 hk, fun x => ?_⟩
  clear hk
  induction k with
  | zero => simp
  | succ k ih => rw [show n * (k + 1) + x = n + (n * k + x) by ring, h.2, ih]

theorem IsPeriod.mul' {n : ℕ} {A : Set ℕ} (h : IsPeriod n A) {k : ℕ} (hk : 0 < k) : IsPeriod (k * n) A := mul_comm n k ▸ h.mul hk

theorem IsPeriod.inter {n : ℕ} {A B : Set ℕ} (h : IsPeriod n A) (h' : IsPeriod n B) : IsPeriod n (A ∩ B) :=
  ⟨h.1, fun x => and_congr (h.2 x) (h'.2 x)⟩

theorem IsPeriod.compl {n : ℕ} {A : Set ℕ} (h : IsPeriod n A) : IsPeriod n Aᶜ := ⟨h.1, fun x => not_congr (h.2 x)⟩

/-- The Boolean algebra of the periodic sets. -/
def Periodic : BooleanSubalgebra (Set ℕ) where
  carrier := {A | ∃ n, IsPeriod n A}
  supClosed' := by
    rintro A ⟨n, hn⟩ B ⟨m, hm⟩
    exact ⟨n * m, Nat.mul_pos hn.1 hm.1, fun x => or_congr ((hn.mul hm.1).2 x) ((hm.mul' hn.1).2 x)⟩
  infClosed' := by
    rintro A ⟨n, hn⟩ B ⟨m, hm⟩
    exact ⟨n * m, (hn.mul hm.1).inter (hm.mul' hn.1)⟩
  compl_mem' := by rintro A ⟨n, hn⟩; exact ⟨n, hn.compl⟩
  bot_mem' := ⟨1, one_pos, fun x => Iff.rfl⟩

open Classical in
/-- The number of elements of `A` below `n`. -/
noncomputable def cnt (A : Set ℕ) (n : ℕ) : ℕ := Nat.count (· ∈ A) n

theorem count_congr {p q : ℕ → Prop} [DecidablePred p] [DecidablePred q] {n : ℕ} (h : ∀ x < n, (p x ↔ q x)) : Nat.count p n = Nat.count q n :=
  le_antisymm (Nat.count_mono_left fun x hx => (h x hx).1) (Nat.count_mono_left fun x hx => (h x hx).2)

theorem cnt_mul {n : ℕ} {A : Set ℕ} (h : IsPeriod n A) (k : ℕ) : cnt A (n * k) = k * cnt A n := by
  classical
  unfold cnt
  induction k with
  | zero => simp
  | succ k ih =>
    rw [show n * (k + 1) = n + n * k by ring, Nat.count_add, add_mul, one_mul, ← ih, add_comm]
    congr 1
    exact count_congr fun x _ => h.2 x

theorem cnt_mono {A B : Set ℕ} (h : A ⊆ B) (n : ℕ) : cnt A n ≤ cnt B n := by
  classical
  exact Nat.count_mono_left fun x _ hx => h hx

theorem cnt_pos {n : ℕ} {A : Set ℕ} (h : IsPeriod n A) (hA : A.Nonempty) : 0 < cnt A n := by
  classical
  obtain ⟨x, hx⟩ := hA
  have h1 : 0 < cnt A (n * (x + 1)) := by
    refine Nat.pos_of_ne_zero (Nat.count_ne_iff_exists.2 ⟨x, ?_, hx⟩)
    have := h.1; nlinarith
  rw [cnt_mul h] at h1
  exact Nat.pos_of_ne_zero fun h0 => by rw [h0] at h1; simp at h1

theorem cnt_compl {A X : Set ℕ} (n : ℕ) : cnt (Aᶜ ∩ X) n + cnt (A ∩ X) n = cnt X n := by
  classical
  unfold cnt
  induction n with
  | zero => simp
  | succ n ih =>
    simp only [Nat.count_succ, Set.mem_inter_iff, Set.mem_compl_iff] at ih ⊢
    by_cases h1 : n ∈ A <;> by_cases h2 : n ∈ X <;> simp [h1, h2] <;> omega

/-- A period of a periodic set. -/
noncomputable def per (A : Periodic) : ℕ := A.2.choose

theorem isPeriod_per (A : Periodic) : IsPeriod (per A) A := A.2.choose_spec

/-- The relative density of `A` in `X`. -/
noncomputable def Bel (A X : Periodic) : I :=
  ⟨(cnt (A ∩ X) (per A * per X) : ℝ) / cnt X (per A * per X), by positivity,
    div_le_one_of_le₀ (by exact_mod_cast cnt_mono Set.inter_subset_right _) (by positivity)⟩

theorem Bel_eq (A X : Periodic) {N : ℕ} (hA : IsPeriod N A) (hX : IsPeriod N X) : (Bel A X : ℝ) = (cnt (A ∩ X) N : ℝ) / cnt X N := by
  set M := per A * per X with hM
  have h1 : IsPeriod M (A : Set ℕ) := (isPeriod_per A).mul (isPeriod_per X).1
  have h2 : IsPeriod M (X : Set ℕ) := (isPeriod_per X).mul' (isPeriod_per A).1
  have hM0 : (M : ℝ) ≠ 0 := by exact_mod_cast h1.1.ne'
  have hN0 : (N : ℝ) ≠ 0 := by exact_mod_cast hA.1.ne'
  have key (C : Set ℕ) (c1 : IsPeriod M C) (c2 : IsPeriod N C) : (cnt C M : ℝ) = M / N * cnt C N := by
    have e1 := cnt_mul c1 N
    have e2 := cnt_mul c2 M
    rw [mul_comm M N, e2] at e1
    have e3 : (M : ℝ) * cnt C N = N * cnt C M := by exact_mod_cast e1
    field_simp; linarith
  change (cnt (A ∩ X) M : ℝ) / cnt X M = _
  rw [key _ (h1.inter h2) (hA.inter hX), key _ h2 hX, mul_div_mul_left _ _ (div_ne_zero hM0 hN0)]

theorem exists_part (X : Periodic) (hX : X ≠ ⊥) (a : I) {ε : ℝ} (hε : 0 < ε) : ∃ B : Periodic, B ≤ X ∧ B ≠ ⊥ ∧ dist (Bel B X) a < ε := by
  classical
  obtain ⟨n, hn⟩ := X.2
  have hXne : (X : Set ℕ).Nonempty := Set.nonempty_iff_ne_empty.2 fun h => hX (Subtype.ext h)
  have hpos := cnt_pos hn hXne
  obtain ⟨k, hk⟩ := exists_nat_one_div_lt hε
  set m := k + 1 with hm
  have hm0 : (0 : ℝ) < m := by positivity
  -- the number of parts
  obtain ⟨j, hj0, hjm, hja⟩ : ∃ j, 0 < j ∧ j ≤ m ∧ |(j : ℝ) / m - a| ≤ 1 / m := by
    rcases (a.2.1).eq_or_lt with h | h
    · exact ⟨1, one_pos, by omega, by rw [← h]; simp⟩
    · refine ⟨⌈(a : ℝ) * m⌉₊, Nat.ceil_pos.2 (by positivity), Nat.ceil_le.2 (by nlinarith [a.2.2]), ?_⟩
      have h1 := Nat.le_ceil ((a : ℝ) * m)
      have h2 := Nat.ceil_lt_add_one (a := (a : ℝ) * m) (by positivity)
      have e : (⌈(a : ℝ) * m⌉₊ : ℝ) / m - a = (⌈(a : ℝ) * m⌉₊ - a * m) / m := by field_simp
      rw [e, abs_div, abs_of_pos hm0, abs_of_nonneg (by linarith)]
      gcongr; linarith
  let Bs : Set ℕ := {x | x ∈ (X : Set ℕ) ∧ x / n % m < j}
  have hB : IsPeriod (n * m) Bs := by
    refine ⟨Nat.mul_pos hn.1 (by omega), fun x => and_congr ((hn.mul (by omega)).2 x) ?_⟩
    rw [Nat.mul_add_div hn.1, Nat.add_mod_left]
  have hc : ∀ k ≤ m, Nat.count (· ∈ Bs) (n * k) = min k j * cnt X n := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      intro hk
      rw [Nat.mul_succ, Nat.count_add, ih (by omega)]
      have h1 : ∀ x < n, (n * k + x ∈ Bs ↔ x ∈ (X : Set ℕ) ∧ k < j) := fun x hx => by
        have h2 : (n * k + x) / n = k := by rw [Nat.mul_add_div hn.1, Nat.div_eq_of_lt hx, add_zero]
        have h3 : n * k + x ∈ (X : Set ℕ) ↔ x ∈ (X : Set ℕ) := by
          rcases Nat.eq_zero_or_pos k with rfl | h
          · simp
          · exact (hn.mul h).2 x
        change _ ∧ _ ↔ _
        rw [h2, h3, Nat.mod_eq_of_lt (by omega)]
      by_cases hkj : k < j
      · rw [count_congr (q := (· ∈ (X : Set ℕ))) fun x hx => (h1 x hx).trans (and_iff_left hkj),
          min_eq_left (by omega), min_eq_left (by omega), add_mul, one_mul]; rfl
      · rw [(Nat.count_iff_forall_not).2 fun x hx h => hkj ((h1 x hx).1 h).2, min_eq_right (by omega), min_eq_right (by omega), add_zero]
  let B : Periodic := ⟨Bs, n * m, hB⟩
  have hBX : Bs ∩ X = Bs := Set.inter_eq_left.2 fun x hx => hx.1
  have hcB : cnt Bs (n * m) = j * cnt X n := by
    have := hc m le_rfl; rw [min_eq_right hjm] at this; rw [← this]; unfold cnt; congr
  refine ⟨B, fun x hx => hx.1, fun h => ?_, ?_⟩
  · have h1 : Bs = ∅ := congrArg Subtype.val h
    rw [h1] at hcB
    have h2 : cnt ∅ (n * m) = 0 := by
      have h3 := cnt_compl (A := Set.univ) (X := ∅) (n * m)
      simp only [Set.inter_empty] at h3; omega
    rw [h2] at hcB
    exact (Nat.mul_pos hj0 hpos).ne hcB
  · have h1 := Bel_eq B X (N := n * m) hB (hn.mul (by omega))
    have hp' : (cnt X n : ℝ) ≠ 0 := by exact_mod_cast hpos.ne'
    change _ = (cnt (Bs ∩ X) (n * m) : ℝ) / _ at h1
    rw [hBX, hcB, cnt_mul hn, Nat.cast_mul, Nat.cast_mul, mul_div_mul_right _ _ hp'] at h1
    rw [Subtype.dist_eq, Real.dist_eq, h1]
    refine hja.trans_lt ?_
    rw [hm]; exact_mod_cast hk

/-- The relative density satisfies Cox's conditions. -/
theorem isPlausibility : Cox.IsPlausibility Bel (fun x y => x * y) σ := by
  have hne {X : Periodic} (hX : X ≠ ⊥) : (X : Set ℕ).Nonempty := Set.nonempty_iff_ne_empty.2 fun h => hX (Subtype.ext h)
  refine ⟨fun A X hX hA => ?_, fun A B X hA => ?_, fun A X hX => ?_, continuous_mul, fun x y z hx hxy hz => ?_, fun x y z hx hxy hz => ?_,
    fun x y h => symm_le_symm.2 h, fun a b c ε hε => ?_⟩
  · refine Subtype.ext ?_
    have h2 : IsPeriod (per A * per X) (X : Set ℕ) := (isPeriod_per X).mul' (isPeriod_per A).1
    rw [Bel_eq A X ((isPeriod_per A).mul (isPeriod_per X).1) h2, Set.inter_eq_right.2 hA]
    exact div_self (by exact_mod_cast (cnt_pos h2 (hne hX)).ne')
  · refine Subtype.ext ?_
    have hN1 : IsPeriod (per A * per B * per X) (A : Set ℕ) := ((isPeriod_per A).mul (isPeriod_per B).1).mul (isPeriod_per X).1
    have hN2 : IsPeriod (per A * per B * per X) (B : Set ℕ) := ((isPeriod_per B).mul' (isPeriod_per A).1).mul (isPeriod_per X).1
    have hN3 : IsPeriod (per A * per B * per X) (X : Set ℕ) :=
      (isPeriod_per X).mul' (Nat.mul_pos (isPeriod_per A).1 (isPeriod_per B).1)
    rw [Set.Icc.coe_mul, Bel_eq (A ⊓ B) X (hN1.inter hN2) hN3, Bel_eq B (A ⊓ X) hN2 (hN1.inter hN3), Bel_eq A X hN1 hN3]
    have h1 := cnt_pos (hN1.inter hN3) (hne hA)
    have h2 : (cnt ((A : Set ℕ) ∩ X) (per A * per B * per X) : ℝ) ≠ 0 := by exact_mod_cast h1.ne'
    change (cnt ((A : Set ℕ) ∩ B ∩ X) _ : ℝ) / _ = (cnt ((B : Set ℕ) ∩ (A ∩ X)) _ : ℝ) / (cnt ((A : Set ℕ) ∩ X) _ : ℝ) * _
    rw [div_mul_div_cancel₀ h2, show (B : Set ℕ) ∩ ((A : Set ℕ) ∩ X) = (A : Set ℕ) ∩ B ∩ X by ext; simp only [Set.mem_inter_iff]; tauto]
  · refine Subtype.ext ?_
    have h1 : IsPeriod (per A * per X) (A : Set ℕ) := (isPeriod_per A).mul (isPeriod_per X).1
    have h2 : IsPeriod (per A * per X) (X : Set ℕ) := (isPeriod_per X).mul' (isPeriod_per A).1
    rw [coe_symm_eq, Bel_eq Aᶜ X h1.compl h2, Bel_eq A X h1 h2]
    have h3 : (cnt (X : Set ℕ) (per A * per X) : ℝ) ≠ 0 := by exact_mod_cast (cnt_pos h2 (hne hX)).ne'
    have h4 : (cnt ((A : Set ℕ)ᶜ ∩ X) (per A * per X) : ℝ) + cnt ((A : Set ℕ) ∩ X) (per A * per X) = cnt (X : Set ℕ) (per A * per X) := by
      exact_mod_cast cnt_compl (A := (A : Set ℕ)) (X := X) (per A * per X)
    rw [eq_sub_iff_add_eq, ← add_div]
    change ((cnt ((A : Set ℕ)ᶜ ∩ X) _ : ℝ) + _) / _ = 1
    rw [h4, div_self h3]
  · exact Subtype.coe_lt_coe.1 (by rw [Set.Icc.coe_mul, Set.Icc.coe_mul]; exact mul_lt_mul_of_pos_right hxy hz)
  · exact Subtype.coe_lt_coe.1 (by rw [Set.Icc.coe_mul, Set.Icc.coe_mul]; exact mul_lt_mul_of_pos_left hxy hz)
  · have ht : (⊤ : Periodic) ≠ ⊥ := fun h => by
      have : (Set.univ : Set ℕ) = ∅ := congrArg Subtype.val h
      exact Set.univ_nonempty.ne_empty this
    obtain ⟨B, h1, h2, h3⟩ := exists_part ⊤ ht a hε
    obtain ⟨C, h4, h5, h6⟩ := exists_part B h2 b hε
    obtain ⟨D, h7, -, h9⟩ := exists_part C h5 c hε
    exact ⟨⊤, B, C, D, h7, h4, h1, h5, h3, h6, h9⟩

end Thousand.CoxModel
