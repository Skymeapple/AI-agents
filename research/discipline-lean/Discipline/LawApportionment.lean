import Mathlib

/-! # Apportionment of seats: divisor methods and the theorem of Balinski and Young (84) -/

namespace Discipline.Apportionment

open Finset

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- An apportionment method assigns to the populations of the states `ι` and to a number of seats a set of
apportionments; there can be several, because of ties. -/
abbrev Method (ι : Type*) := (ι → ℕ) → ℕ → Set (ι → ℕ)

/-- The exact share of state `i` in `h` seats. -/
noncomputable def quota (p : ι → ℕ) (h : ℕ) (i : ι) : ℝ := h * p i / ∑ j, (p j : ℝ)

/-- The apportionment `a` satisfies quota: each state receives its exact share, rounded down or up. -/
def SatisfiesQuota (p : ι → ℕ) (h : ℕ) (a : ι → ℕ) : Prop :=
  ∀ i, ⌊quota p h i⌋₊ ≤ a i ∧ a i ≤ ⌈quota p h i⌉₊

/-- **Population monotonicity**, modelled after Balinski and Young (the book was not checked). Let `a` and `a'` be apportionments for the positive
populations `p` and `p'`. If state `i` has not lost ground relative to state `j`, that is
`p' i / p' j ≥ p i / p j`, then it does not happen that `i` loses seats while `j` gains seats, except for a
tie: the ratios are equal, and with `a' i` and `a' j` in place of `a i` and `a j`, `a` is an apportionment
for `p` too. -/
def PopulationMonotone (M : Method ι) : Prop :=
  ∀ (p p' : ι → ℕ) (h h' : ℕ) (a a' : ι → ℕ) (i j : ι), (∀ k, 0 < p k) → (∀ k, 0 < p' k) →
    a ∈ M p h → a' ∈ M p' h' → (p i : ℝ) / p j ≤ (p' i : ℝ) / p' j → a' i < a i → a j < a' j →
    (p i : ℝ) / p j = (p' i : ℝ) / p' j ∧
      Function.update (Function.update a i (a' i)) j (a' j) ∈ M p h

/-! ### Divisor methods -/

/-- A divisor criterion: `d a` is the point between `a` and `a + 1` at which rounding changes from `a` to
`a + 1`. Examples: `d a = a + 1` (Jefferson, D'Hondt), `d a = a + 1 / 2` (Webster, Sainte-Laguë), `d a = a`
(Adams), `d a = √(a (a + 1))` (Huntington-Hill). -/
structure Criterion where
  /-- the rounding points -/
  d : ℕ → ℝ
  strictMono : StrictMono d
  le_d : ∀ a : ℕ, (a : ℝ) ≤ d a
  d_le : ∀ a : ℕ, d a ≤ a + 1

/-- The divisor method of a criterion: choose a divisor `x > 0` such that the quotients `p i / x`, rounded
according to `d`, add up to `h`. At a rounding point both neighbours are allowed. -/
def divisorMethod (D : Criterion) : Method ι := fun p h =>
  {a | ∑ i, a i = h ∧ ∃ x : ℝ, 0 < x ∧
    ∀ i, (p i : ℝ) / x ≤ D.d (a i) ∧ ∀ b, a i = b + 1 → D.d b ≤ (p i : ℝ) / x}

/-- Entry 84, **divisor methods are population monotone**, also between different numbers of seats. -/
theorem divisorMethod_populationMonotone (D : Criterion) :
    PopulationMonotone (divisorMethod D : Method ι) := by
  rintro p p' h h' a a' i j hp hp' ⟨hsum, x, hx, ha⟩ ⟨-, x', hx', ha'⟩ hr hi hj
  have hij : i ≠ j := by rintro rfl; omega
  have hpi : (0 : ℝ) < p i := by exact_mod_cast hp i
  have hpj : (0 : ℝ) < p j := by exact_mod_cast hp j
  have hpi' : (0 : ℝ) < p' i := by exact_mod_cast hp' i
  have hpj' : (0 : ℝ) < p' j := by exact_mod_cast hp' j
  obtain ⟨b, hb⟩ : ∃ b, a i = b + 1 := ⟨a i - 1, by omega⟩
  obtain ⟨b', hb'⟩ : ∃ b', a' j = b' + 1 := ⟨a' j - 1, by omega⟩
  have h1 : (p' i : ℝ) / x' ≤ D.d (a' i) := (ha' i).1
  have h2 : D.d (a' i) ≤ D.d b := D.strictMono.monotone (by omega)
  have h3 : D.d b ≤ (p i : ℝ) / x := (ha i).2 b hb
  have h4 : (p j : ℝ) / x ≤ D.d (a j) := (ha j).1
  have h5 : D.d (a j) ≤ D.d b' := D.strictMono.monotone (by omega)
  have h6 : D.d b' ≤ (p' j : ℝ) / x' := (ha' j).2 b' hb'
  have h7 : (p' i : ℝ) * x ≤ p i * x' := by
    have := h1.trans (h2.trans h3)
    rwa [div_le_div_iff₀ hx' hx] at this
  have h8 : (p j : ℝ) * x' ≤ p' j * x := by
    have := h4.trans (h5.trans h6)
    rwa [div_le_div_iff₀ hx hx'] at this
  have h9 : (p i : ℝ) * p' j ≤ p' i * p j := by rwa [div_le_div_iff₀ hpj hpj'] at hr
  -- all these inequalities are equalities
  have e1 : (p' i : ℝ) * x = p i * x' := by
    refine le_antisymm h7 ?_
    have h10 : (p i : ℝ) * x' * p j ≤ p' i * x * p j := by
      calc (p i : ℝ) * x' * p j = p i * (p j * x') := by ring
        _ ≤ p i * (p' j * x) := by gcongr
        _ = (p i * p' j) * x := by ring
        _ ≤ (p' i * p j) * x := by gcongr
        _ = p' i * x * p j := by ring
    exact le_of_mul_le_mul_right h10 hpj
  have e2 : (p j : ℝ) * x' = p' j * x := by
    refine le_antisymm h8 ?_
    have h10 : (p' j : ℝ) * x * p i ≤ p j * x' * p i := by
      calc (p' j : ℝ) * x * p i = (p i * p' j) * x := by ring
        _ ≤ (p' i * p j) * x := by gcongr
        _ = p j * (p' i * x) := by ring
        _ = p j * x' * p i := by rw [e1]; ring
    exact le_of_mul_le_mul_right h10 hpi
  have e1' : (p' i : ℝ) / x' = p i / x := by rw [div_eq_div_iff hx'.ne' hx.ne', e1]
  have e2' : (p j : ℝ) / x = p' j / x' := by rw [div_eq_div_iff hx.ne' hx'.ne', e2]
  have hbi : a' i = b := D.strictMono.injective (le_antisymm h2 (h3.trans (e1' ▸ h1)))
  have hbj : a j = b' := D.strictMono.injective (le_antisymm h5 (h6.trans (e2' ▸ h4)))
  refine ⟨?_, ?_, x, hx, fun k => ?_⟩
  · rw [div_eq_div_iff hpj.ne' hpj'.ne']
    have h10 : (p i * p' j : ℝ) * x = p' i * p j * x := by
      calc (p i * p' j : ℝ) * x = p i * (p' j * x) := by ring
        _ = p j * (p i * x') := by rw [← e2]; ring
        _ = p' i * p j * x := by rw [← e1]; ring
    exact mul_right_cancel₀ hx.ne' h10
  · have hji : j ∈ (univ : Finset ι).erase i := mem_erase.2 ⟨hij.symm, mem_univ _⟩
    rw [← add_sum_erase _ _ (mem_univ i), ← add_sum_erase _ _ hji] at hsum ⊢
    rw [sum_congr rfl fun k hk => ?_]
    · simp only [Function.update_of_ne hij, Function.update_self]
      have : ∀ S : ℕ, a i + (a j + S) = h → a' i + (a' j + S) = h := by omega
      exact this _ hsum
    · have hk1 := (mem_erase.1 hk).1
      have hk2 := (mem_erase.1 (mem_erase.1 hk).2).1
      rw [Function.update_of_ne hk1, Function.update_of_ne hk2]
  · by_cases hkj : k = j
    · subst hkj
      simp only [Function.update_self]
      refine ⟨h4.trans (D.strictMono.monotone hj.le), fun c hc => ?_⟩
      obtain rfl : c = b' := by omega
      exact e2' ▸ h6
    by_cases hki : k = i
    · subst hki
      simp only [Function.update_of_ne hkj, Function.update_self]
      refine ⟨e1' ▸ h1, fun c hc => ?_⟩
      exact (D.strictMono.monotone (by omega)).trans h3
    · simp only [Function.update_of_ne hkj, Function.update_of_ne hki]
      exact ha k

/-- One more seat can always be assigned: it goes to a state with the largest `p i / d (a i)`. -/
theorem divisorMethod_succ [Nonempty ι] (D : Criterion) {p : ι → ℕ} (hp : ∀ i, 0 < p i) {h : ℕ}
    {a : ι → ℕ} (ha : a ∈ divisorMethod D p h) : (divisorMethod D p (h + 1)).Nonempty := by
  obtain ⟨hsum, x, hx, ha⟩ := ha
  have hp' : ∀ i, (0 : ℝ) < p i := fun i => by exact_mod_cast hp i
  have hd : ∀ i, 0 < D.d (a i) := fun i => (div_pos (hp' i) hx).trans_le (ha i).1
  obtain ⟨i, -, hi⟩ := exists_max_image univ (fun i => (p i : ℝ) / D.d (a i)) univ_nonempty
  have hy : 0 < (p i : ℝ) / D.d (a i) := div_pos (hp' i) (hd i)
  have hyx : (p i : ℝ) / D.d (a i) ≤ x := by
    have := (ha i).1
    rwa [div_le_iff₀ hx, mul_comm, ← div_le_iff₀ (hd i)] at this
  have e : (p i : ℝ) / (p i / D.d (a i)) = D.d (a i) := div_div_cancel₀ (hp' i).ne'
  refine ⟨Function.update a i (a i + 1), ?_, _, hy, fun k => ?_⟩
  · rw [sum_update_of_mem (mem_univ i), ← hsum, ← add_sum_erase _ _ (mem_univ i), sdiff_singleton_eq_erase]
    ring
  · by_cases hk : k = i
    · subst hk
      rw [Function.update_self, e]
      refine ⟨D.strictMono.monotone (Nat.le_succ _), fun b hb => ?_⟩
      obtain rfl : a k = b := by omega
      exact le_rfl
    · rw [Function.update_of_ne hk]
      refine ⟨?_, fun b hb => ((ha k).2 b hb).trans (div_le_div_of_nonneg_left (hp' k).le hy hyx)⟩
      rw [div_le_iff₀ hy, mul_comm, ← div_le_iff₀ (hd k)]
      exact hi k (mem_univ k)

/-- Divisor methods are defined: with at least as many seats as states there is an apportionment; if
`d 0 > 0`, any number of seats will do. -/
theorem divisorMethod_nonempty [Nonempty ι] (D : Criterion) {p : ι → ℕ} (hp : ∀ i, 0 < p i) {h : ℕ}
    (hh : Fintype.card ι ≤ h ∨ 0 < D.d 0) : (divisorMethod D p h).Nonempty := by
  have hp' : ∀ i, (0 : ℝ) < p i := fun i => by exact_mod_cast hp i
  have base : ∀ m : ℕ, 0 < D.d m → (∀ b, m = b + 1 → D.d b ≤ 0) →
      (divisorMethod D p (Fintype.card ι * m)).Nonempty := by
    intro m hm hb
    have hS : 0 < ∑ i, (p i : ℝ) := sum_pos (fun i _ => hp' i) univ_nonempty
    refine ⟨fun _ => m, by simp, (∑ i, (p i : ℝ)) / D.d m, div_pos hS hm, fun i =>
      ⟨?_, fun b e => (hb b e).trans (div_pos (hp' i) (div_pos hS hm)).le⟩⟩
    rw [div_le_iff₀ (div_pos hS hm), mul_div_cancel₀ _ hm.ne']
    exact single_le_sum (f := fun i => (p i : ℝ)) (fun j _ => (hp' j).le) (mem_univ i)
  have up : ∀ m k, (divisorMethod D p m).Nonempty → (divisorMethod D p (m + k)).Nonempty := by
    intro m k h0
    induction k with
    | zero => exact h0
    | succ k ih => obtain ⟨a, ha⟩ := ih; exact divisorMethod_succ D hp ha
  by_cases h0 : 0 < D.d 0
  · have := up _ h (base 0 h0 fun b e => by omega)
    simpa using this
  · obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le (hh.resolve_right h0)
    have h1 : (0 : ℝ) < D.d 1 := lt_of_lt_of_le (by norm_num) (D.le_d 1)
    have := up _ k (base 1 h1 fun b e => by obtain rfl : b = 0 := by omega
                                            exact not_lt.1 h0)
    simpa using this

/-! ### The impossibility theorem

One state `o` is large. For each other state `j` there is a critical ratio `τ j` of its population to that
of `o`: above it `j` has a seat when `o` has at least `h - 2` seats, and below it `j` has no seat when `o`
has at most `h - 3`. Quota forces the sum of the critical ratios to be at least `2 / (h - 2)`, and the sum
without any one of them to be at most `1 / (h - 3)`, which is impossible. The states need not be treated
alike. -/

/-- Rational numbers above given real numbers, with a prescribed larger sum. -/
theorem exists_rat_above (S : Finset ι) (t : ι → ℝ) (ht : ∀ i ∈ S, 0 ≤ t i) {R : ℚ} (hS : S.Nonempty)
    (hR : ∑ i ∈ S, t i < R) : ∃ q : ι → ℚ, (∀ i ∈ S, t i < q i) ∧ ∑ i ∈ S, q i = R := by
  have hc : (0 : ℝ) < S.card := by exact_mod_cast hS.card_pos
  set η : ℝ := (R - ∑ i ∈ S, t i) / S.card
  have hη : 0 < η := div_pos (by linarith) hc
  choose s hs using fun i => exists_rat_btwn (lt_add_of_pos_right (t i) hη)
  have hs0 : ∀ i ∈ S, 0 < s i := fun i hi => by exact_mod_cast (ht i hi).trans_lt (hs i).1
  have hpos : 0 < ∑ i ∈ S, s i := sum_pos hs0 hS
  have hlt : ∑ i ∈ S, s i < R := by
    have h1 : (∑ i ∈ S, (s i : ℝ)) < ∑ i ∈ S, (t i + η) := sum_lt_sum_of_nonempty hS fun i _ => (hs i).2
    rw [sum_add_distrib, sum_const, nsmul_eq_mul, mul_div_cancel₀ _ hc.ne'] at h1
    have h2 : (∑ i ∈ S, (s i : ℝ)) < R := by linarith
    exact_mod_cast h2
  refine ⟨fun i => s i * (R / ∑ i ∈ S, s i), fun i hi => (hs i).1.trans ?_, ?_⟩
  · have h1 : 1 < R / ∑ i ∈ S, s i := (one_lt_div hpos).2 hlt
    exact_mod_cast lt_mul_of_one_lt_right (hs0 i hi) h1
  · rw [← sum_mul, mul_div_cancel₀ _ hpos.ne']

/-- Positive rational numbers below given positive real numbers, with a prescribed smaller sum. -/
theorem exists_rat_below (S : Finset ι) (t : ι → ℝ) (ht : ∀ i ∈ S, 0 < t i) {R : ℚ} (hR0 : 0 < R)
    (hR : (R : ℝ) < ∑ i ∈ S, t i) :
    ∃ q : ι → ℚ, (∀ i ∈ S, 0 < q i ∧ (q i : ℝ) < t i) ∧ ∑ i ∈ S, q i = R := by
  have hS : S.Nonempty := by
    by_contra h
    rw [not_nonempty_iff_eq_empty.1 h, sum_empty] at hR
    have : (0 : ℝ) < R := by exact_mod_cast hR0
    linarith
  have hc : (0 : ℝ) < S.card := by exact_mod_cast hS.card_pos
  set η : ℝ := (∑ i ∈ S, t i - R) / S.card
  have hη : 0 < η := div_pos (by linarith) hc
  have hex : ∀ i, ∃ s : ℚ, i ∈ S → (max 0 (t i - η) < s ∧ (s : ℝ) < t i) := fun i => by
    by_cases hi : i ∈ S
    · obtain ⟨s, hs⟩ := exists_rat_btwn (max_lt (ht i hi) (sub_lt_self (t i) hη))
      exact ⟨s, fun _ => hs⟩
    · exact ⟨0, fun h => absurd h hi⟩
  choose s hs using hex
  have hs0 : ∀ i ∈ S, 0 < s i := fun i hi => by exact_mod_cast (le_max_left _ _).trans_lt (hs i hi).1
  have hpos : 0 < ∑ i ∈ S, s i := sum_pos hs0 hS
  have hlt : R < ∑ i ∈ S, s i := by
    have h1 : ∑ i ∈ S, (t i - η) < ∑ i ∈ S, (s i : ℝ) := sum_lt_sum_of_nonempty hS fun i hi =>
      (le_max_right _ _).trans_lt (hs i hi).1
    rw [sum_sub_distrib, sum_const, nsmul_eq_mul, mul_div_cancel₀ _ hc.ne'] at h1
    have h2 : (R : ℝ) < ∑ i ∈ S, (s i : ℝ) := by linarith
    exact_mod_cast h2
  refine ⟨fun i => s i * (R / ∑ i ∈ S, s i), fun i hi =>
    ⟨mul_pos (hs0 i hi) (div_pos hR0 hpos), lt_trans ?_ (hs i hi).2⟩, ?_⟩
  · have h1 : R / ∑ i ∈ S, s i < 1 := (div_lt_one hpos).2 hlt
    exact_mod_cast mul_lt_of_lt_one_right (hs0 i hi) h1
  · rw [← sum_mul, mul_div_cancel₀ _ hpos.ne']

/-- Shares: positive rational numbers with sum `h`. -/
def Shares (h : ℕ) (q : ι → ℚ) : Prop := (∀ i, 0 < q i) ∧ ∑ i, q i = h

/-- The core of the theorem, for a function `G` that turns shares into seats. -/
theorem no_quota_monotone (hι : 4 ≤ Fintype.card ι) {h : ℕ} (hh : 7 ≤ h) (G : (ι → ℚ) → ι → ℕ)
    (hsum : ∀ q, Shares h q → ∑ i, G q i = h)
    (hlo : ∀ q, Shares h q → ∀ i, ∀ n : ℕ, (n : ℚ) ≤ q i → n ≤ G q i)
    (hhi : ∀ q, Shares h q → ∀ i, ∀ n : ℕ, q i ≤ n → G q i ≤ n)
    (hmono : ∀ q q', Shares h q → Shares h q' → ∀ i j, G q' i < G q i → G q j < G q' j →
      ¬ q i / q j < q' i / q' j) : False := by
  obtain ⟨g, rfl⟩ : ∃ g, h = g + 3 := ⟨h - 3, by omega⟩
  have hg : 4 ≤ g := by omega
  obtain ⟨o⟩ : Nonempty ι := Fintype.card_pos_iff.1 (by omega)
  set S : Finset ι := univ.erase o
  have hcard : S.card + 1 = Fintype.card ι := by rw [card_erase_add_one (mem_univ o), card_univ]
  have hS3 : 3 ≤ S.card := by omega
  have hSne : S.Nonempty := card_pos.1 (by omega)
  have hnoto : ∀ j ∈ S, j ≠ o := fun j hj => (mem_erase.1 hj).1
  -- shares with a given share of `o`
  have mk : ∀ (c : ℚ) (q : ι → ℚ), 0 < c → (∀ i ∈ S, 0 < q i) → c + ∑ i ∈ S, q i = (g + 3 : ℕ) →
      Shares (g + 3) (Function.update q o c) := by
    intro c q hc hq hs
    refine ⟨fun i => ?_, ?_⟩
    · by_cases hi : i = o
      · subst hi; simpa using hc
      · simpa [hi] using hq i (mem_erase.2 ⟨hi, mem_univ _⟩)
    · rw [← add_sum_erase _ _ (mem_univ o), Function.update_self, ← hs]
      congr 1
      exact sum_congr rfl fun i hi => Function.update_of_ne (hnoto i hi) _ _
  -- the critical ratios
  let L : ι → Set ℝ := fun j => {x | x = 0 ∨ ∃ q, Shares (g + 3) q ∧ ((g + 1 : ℕ) : ℚ) ≤ q o ∧
    G q j = 0 ∧ x = ((q j / q o : ℚ) : ℝ)}
  have hL0 : ∀ j, (0 : ℝ) ∈ L j := fun j => .inl rfl
  have hLb : ∀ j, BddAbove (L j) := by
    refine fun j => ⟨(g + 3 : ℕ), ?_⟩
    rintro x (rfl | ⟨q, hq, hqo, -, rfl⟩)
    · positivity
    · have h1 : q j ≤ (g + 3 : ℕ) := hq.2 ▸ single_le_sum (fun i _ => (hq.1 i).le) (mem_univ j)
      have h2 : (1 : ℚ) ≤ q o := le_trans (by push_cast; linarith [(Nat.cast_nonneg g : (0 : ℚ) ≤ g)]) hqo
      have h3 : q j / q o ≤ (g + 3 : ℕ) := (div_le_self (hq.1 j).le h2).trans h1
      exact_mod_cast h3
  let τ : ι → ℝ := fun j => sSup (L j)
  have hτ0 : ∀ j, 0 ≤ τ j := fun j => le_csSup (hLb j) (hL0 j)
  have above : ∀ q, Shares (g + 3) q → ((g + 1 : ℕ) : ℚ) ≤ q o → ∀ j, G q j = 0 →
      (q j : ℝ) ≤ τ j * q o := by
    intro q hq hqo j hj
    have h1 : ((q j / q o : ℚ) : ℝ) ≤ τ j := le_csSup (hLb j) (.inr ⟨q, hq, hqo, hj, rfl⟩)
    have h2 : (0 : ℝ) < q o := by exact_mod_cast hq.1 o
    push_cast at h1
    rwa [div_le_iff₀ h2] at h1
  have below : ∀ q', Shares (g + 3) q' → q' o ≤ (g : ℕ) → ∀ j, 0 < G q' j →
      τ j * q' o ≤ (q' j : ℝ) := by
    intro q' hq' hqo' j hj
    have h2 : (0 : ℝ) < q' o := by exact_mod_cast hq'.1 o
    rw [← le_div_iff₀ h2]
    refine csSup_le ⟨0, hL0 j⟩ ?_
    have h3 : (0 : ℝ) < q' j := by exact_mod_cast hq'.1 j
    rintro x (rfl | ⟨q, hq, hqo, hj0, rfl⟩)
    · positivity
    · by_contra hcon
      push Not at hcon
      have h4 : q' j / q' o < q j / q o := by exact_mod_cast hcon
      refine hmono q q' hq hq' o j ?_ (by omega) ?_
      · have h5 := hlo q hq o _ hqo
        have h6 := hhi q' hq' o _ hqo'
        omega
      · rw [div_lt_div_iff₀ (hq'.1 o) (hq.1 o)] at h4
        rw [div_lt_div_iff₀ (hq.1 j) (hq'.1 j)]
        linarith
  have hgR : (4 : ℝ) ≤ g := by exact_mod_cast hg
  -- (1) the critical ratios are not small
  have hA : 2 ≤ (∑ j ∈ S, τ j) * (g + 1 : ℕ) := by
    by_contra hcon
    push Not at hcon
    rw [sum_mul] at hcon
    obtain ⟨q, hq, hqs⟩ := exists_rat_above S (fun j => τ j * (g + 1 : ℕ))
      (fun j _ => mul_nonneg (hτ0 j) (Nat.cast_nonneg _)) (R := 2) hSne (by exact_mod_cast hcon)
    have hsh := mk (g + 1 : ℕ) q (by positivity) (fun i hi => by
      have : (0 : ℝ) < q i := (mul_nonneg (hτ0 i) (Nat.cast_nonneg _)).trans_lt (hq i hi)
      exact_mod_cast this) (by rw [hqs]; push_cast; ring)
    set Q := Function.update q o ((g + 1 : ℕ) : ℚ)
    have hQo : Q o = (g + 1 : ℕ) := Function.update_self _ _ _
    obtain ⟨j, hj, hj0⟩ : ∃ j ∈ S, G Q j = 0 := by
      by_contra hno
      push Not at hno
      have h1 : S.card • 1 ≤ ∑ i ∈ S, G Q i :=
        card_nsmul_le_sum _ _ _ fun i hi => Nat.one_le_iff_ne_zero.2 (hno i hi)
      have h2 := hsum Q hsh
      rw [← add_sum_erase _ _ (mem_univ o)] at h2
      have h3 := hlo Q hsh o _ hQo.ge
      rw [smul_eq_mul] at h1
      change G Q o + ∑ i ∈ S, G Q i = _ at h2
      omega
    have h1 := above Q hsh hQo.ge j hj0
    have hQj : Q j = q j := Function.update_of_ne (hnoto j hj) _ _
    rw [hQo, hQj] at h1
    have h2 := hq j hj
    push_cast at h1 h2
    linarith
  -- (2) at most one critical ratio is zero
  have hZ : ∀ i ∈ S, ∀ j ∈ S, i ≠ j → τ i = 0 → 0 < τ j := by
    intro i hi j hj hij hi0
    by_contra hcon
    have hj0 : τ j = 0 := le_antisymm (not_lt.1 hcon) (hτ0 j)
    have hc : (0 : ℚ) < S.card := by exact_mod_cast hSne.card_pos
    have hsh := mk (g + 2 : ℕ) (fun _ => 1 / S.card) (by positivity) (fun _ _ => by positivity) (by
      rw [sum_const, nsmul_eq_mul, mul_one_div_cancel hc.ne']; push_cast; ring)
    set Q := Function.update (fun _ : ι => (1 / S.card : ℚ)) o ((g + 2 : ℕ) : ℚ)
    have hQo : Q o = (g + 2 : ℕ) := Function.update_self _ _ _
    have hseat : ∀ k ∈ S, τ k = 0 → 0 < G Q k := by
      intro k hk hk0
      by_contra h0
      have h1 := above Q hsh (by rw [hQo]; push_cast; linarith) k (by omega)
      rw [hk0, zero_mul] at h1
      have h2 : (0 : ℝ) < Q k := by exact_mod_cast hsh.1 k
      linarith
    have h1 := hseat i hi hi0
    have h2 := hseat j hj hj0
    have h3 := hlo Q hsh o _ hQo.ge
    have h4 := hsum Q hsh
    have hji : j ∈ S.erase i := mem_erase.2 ⟨hij.symm, hj⟩
    rw [← add_sum_erase _ _ (mem_univ o), ← add_sum_erase _ _ hi, ← add_sum_erase _ _ hji] at h4
    omega
  -- (3) without the smallest critical ratio, the others are small
  obtain ⟨k, hk, hkmin⟩ := S.exists_min_image τ hSne
  have hposτ : ∀ j ∈ S.erase k, 0 < τ j := by
    intro j hj
    obtain ⟨hjk, hjS⟩ := mem_erase.1 hj
    by_contra hcon
    have hj0 : τ j = 0 := le_antisymm (not_lt.1 hcon) (hτ0 j)
    have hk0 : τ k = 0 := le_antisymm (hj0 ▸ hkmin j hjS) (hτ0 k)
    exact hcon (hZ k hk j hjS hjk.symm hk0)
  have hB : (∑ j ∈ S.erase k, τ j) * (g : ℕ) ≤ 1 := by
    by_contra hcon
    push Not at hcon
    rw [sum_mul] at hcon
    obtain ⟨q, hq, hqs⟩ := exists_rat_below (S.erase k) (fun j => τ j * (g : ℕ))
      (fun j hj => mul_pos (hposτ j hj) (by linarith)) (R := 1) one_pos (by exact_mod_cast hcon)
    have hk2 : ∀ i ∈ S.erase k, Function.update q k 2 i = q i := fun i hi =>
      Function.update_of_ne (mem_erase.1 hi).1 _ _
    have hsh := mk (g : ℕ) (Function.update q k 2) (by exact_mod_cast (by omega : 0 < g))
      (fun i hi => by
        by_cases hik : i = k
        · subst hik; simp
        · rw [Function.update_of_ne hik]; exact (hq i (mem_erase.2 ⟨hik, hi⟩)).1)
      (by rw [← add_sum_erase _ _ hk, sum_congr rfl hk2, hqs, Function.update_self]; push_cast; ring)
    set Q := Function.update (Function.update q k 2) o ((g : ℕ) : ℚ)
    have hQo : Q o = (g : ℕ) := Function.update_self _ _ _
    have hQk : Q k = (2 : ℕ) := by
      simp only [Q]; rw [Function.update_of_ne (hnoto k hk), Function.update_self]; norm_num
    obtain ⟨j, hj, hj0⟩ : ∃ j ∈ S.erase k, 0 < G Q j := by
      by_contra hno
      push Not at hno
      have h2 := hsum Q hsh
      rw [← add_sum_erase _ _ (mem_univ o), ← add_sum_erase _ _ hk,
        sum_eq_zero fun i hi => Nat.le_zero.1 (hno i hi)] at h2
      have h3 := hhi Q hsh o _ hQo.le
      have h4 := hhi Q hsh k _ hQk.le
      omega
    have h1 := below Q hsh hQo.le j hj0
    have hQj : Q j = q j := by
      simp only [Q]; rw [Function.update_of_ne (hnoto j (mem_erase.1 hj).2), hk2 j hj]
    rw [hQo, hQj] at h1
    have h2 := (hq j hj).2
    push_cast at h1 h2
    linarith
  -- the two bounds contradict each other
  have hsplit : ∑ j ∈ S, τ j = τ k + ∑ j ∈ S.erase k, τ j := (add_sum_erase _ _ hk).symm
  have hkle : τ k * 2 ≤ ∑ j ∈ S.erase k, τ j := by
    have h1 : (S.erase k).card • τ k ≤ ∑ j ∈ S.erase k, τ j :=
      card_nsmul_le_sum _ _ _ fun i hi => hkmin i (mem_erase.1 hi).2
    have h2 : 2 ≤ (S.erase k).card := by have := card_erase_add_one hk; omega
    have h3 : (2 : ℝ) ≤ (S.erase k).card := by exact_mod_cast h2
    rw [nsmul_eq_mul] at h1
    nlinarith [hτ0 k]
  rw [hsplit] at hA
  push_cast at hA hB
  generalize ∑ j ∈ S.erase k, τ j = B at *
  have hB4 : B * 4 ≤ 1 := by
    have h0 : 0 ≤ B := by linarith [hτ0 k]
    nlinarith
  nlinarith

/-- Rational shares are realised by integer populations. -/
theorem exists_populations (q : ι → ℚ) (hq : ∀ i, 0 < q i) :
    ∃ p : ι → ℕ, (∀ i, 0 < p i) ∧ ∃ D : ℚ, 0 < D ∧ ∀ i, (p i : ℚ) = D * q i := by
  have hD : 0 < ∏ i, (q i).den := prod_pos fun i _ => (q i).den_pos
  have hD' : (0 : ℚ) < (∏ i, (q i).den : ℕ) := by exact_mod_cast hD
  have hex : ∀ i, ∃ n : ℕ, (n : ℚ) = (∏ i, (q i).den : ℕ) * q i := by
    intro i
    obtain ⟨m, hm⟩ : (q i).den ∣ ∏ i, (q i).den := dvd_prod_of_mem _ (mem_univ i)
    refine ⟨m * (q i).num.toNat, ?_⟩
    have h1 : (((q i).num.toNat : ℤ) : ℚ) = (q i).num := by
      rw [Int.toNat_of_nonneg (Rat.num_pos.2 (hq i)).le]
    have h2 : (q i).den * q i = (q i).num := Rat.den_mul_eq_num (q i)
    rw [hm]
    push_cast at h1 ⊢
    rw [h1, ← h2]
    ring
  choose p hp using hex
  refine ⟨p, fun i => ?_, _, hD', hp⟩
  have : (0 : ℚ) < p i := hp i ▸ mul_pos hD' (hq i)
  exact_mod_cast this

/-- Entry 84, **theorem of Balinski and Young**: for at least four states and at least seven seats, no
apportionment method satisfies quota and is population monotone. Nothing is assumed about equal treatment
of the states. Quota and the existence of an apportionment are only used for the given number `h` of
seats. -/
theorem balinski_young (hι : 4 ≤ Fintype.card ι) {h : ℕ} (hh : 7 ≤ h) (M : Method ι)
    (hne : ∀ p, (∀ i, 0 < p i) → (M p h).Nonempty)
    (hsum : ∀ p, (∀ i, 0 < p i) → ∀ a ∈ M p h, ∑ i, a i = h)
    (hquota : ∀ p, (∀ i, 0 < p i) → ∀ a ∈ M p h, SatisfiesQuota p h a) : ¬ PopulationMonotone M := by
  classical
  intro hmono
  have hex : ∀ q : ι → ℚ, ∃ (p : ι → ℕ) (D : ℚ) (a : ι → ℕ), Shares h q →
      (∀ i, 0 < p i) ∧ 0 < D ∧ (∀ i, (p i : ℚ) = D * q i) ∧ a ∈ M p h := by
    intro q
    by_cases hq : Shares h q
    · obtain ⟨p, hp, D, hD, e⟩ := exists_populations q hq.1
      obtain ⟨a, ha⟩ := hne p hp
      exact ⟨p, D, a, fun _ => ⟨hp, hD, e, ha⟩⟩
    · exact ⟨0, 0, 0, fun h => absurd h hq⟩
  choose p D G hG using hex
  have hquot : ∀ q, Shares h q → ∀ i, quota (p q) h i = (q i : ℝ) := by
    intro q hq i
    obtain ⟨-, hD, e, -⟩ := hG q hq
    have e' : ∀ i, (p q i : ℝ) = D q * q i := fun i => by exact_mod_cast e i
    have hD' : (D q : ℝ) ≠ 0 := by exact_mod_cast hD.ne'
    have hh0 : (h : ℝ) ≠ 0 := by exact_mod_cast (by omega : h ≠ 0)
    have hs : ∑ i, (q i : ℝ) = h := by exact_mod_cast hq.2
    rw [quota, sum_congr rfl fun i _ => e' i, ← mul_sum, hs, e']
    field_simp
  refine no_quota_monotone hι hh G (fun q hq => hsum _ (hG q hq).1 _ (hG q hq).2.2.2)
    (fun q hq i n hn => ?_) (fun q hq i n hn => ?_) fun q q' hq hq' i j hi hj hlt => ?_
  · refine le_trans (Nat.le_floor ?_) (hquota _ (hG q hq).1 _ (hG q hq).2.2.2 i).1
    rw [hquot q hq]; exact_mod_cast hn
  · refine (hquota _ (hG q hq).1 _ (hG q hq).2.2.2 i).2.trans (Nat.ceil_le.2 ?_)
    rw [hquot q hq]; exact_mod_cast hn
  · obtain ⟨hp, hD, e, ha⟩ := hG q hq
    obtain ⟨hp', hD', e', ha'⟩ := hG q' hq'
    have r : (p q i : ℚ) / p q j = q i / q j := by rw [e, e, mul_div_mul_left _ _ hD.ne']
    have r' : (p q' i : ℚ) / p q' j = q' i / q' j := by rw [e', e', mul_div_mul_left _ _ hD'.ne']
    rw [← r, ← r'] at hlt
    have hlt' : (p q i : ℝ) / p q j < (p q' i : ℝ) / p q' j := by
      have := (Rat.cast_lt (K := ℝ)).2 hlt
      push_cast at this
      exact this
    exact hlt'.ne (hmono _ _ _ _ _ _ i j hp hp' ha ha' hlt'.le hi hj).1

/-- Entry 84, a stronger form: monotonicity at the single house size `h` is already impossible. -/
theorem balinski_young_one_house (hι : 4 ≤ Fintype.card ι) {h : ℕ} (hh : 7 ≤ h) (M : Method ι)
    (hne : ∀ p, (∀ i, 0 < p i) → (M p h).Nonempty)
    (hsum : ∀ p, (∀ i, 0 < p i) → ∀ a ∈ M p h, ∑ i, a i = h)
    (hquota : ∀ p, (∀ i, 0 < p i) → ∀ a ∈ M p h, SatisfiesQuota p h a) :
    ¬ ∀ (p p' : ι → ℕ) (a a' : ι → ℕ) (i j : ι), (∀ k, 0 < p k) → (∀ k, 0 < p' k) →
    a ∈ M p h → a' ∈ M p' h → (p i : ℝ) / p j ≤ (p' i : ℝ) / p' j → a' i < a i → a j < a' j →
    (p i : ℝ) / p j = (p' i : ℝ) / p' j ∧
      Function.update (Function.update a i (a' i)) j (a' j) ∈ M p h := by
  intro H
  refine balinski_young hι hh (fun p k => {a | k = h ∧ a ∈ M p h}) (fun p hp => ?_)
    (fun p hp a ha => hsum p hp a ha.2) (fun p hp a ha => hquota p hp a ha.2) ?_
  · obtain ⟨a, ha⟩ := hne p hp; exact ⟨a, rfl, ha⟩
  · rintro p p' k k' a a' i j hp hp' ⟨e, ha⟩ ⟨-, ha'⟩ hr hi hj
    obtain ⟨x, y⟩ := H p p' a a' i j hp hp' ha ha' hr hi hj
    exact ⟨x, e, y⟩

end Discipline.Apportionment
