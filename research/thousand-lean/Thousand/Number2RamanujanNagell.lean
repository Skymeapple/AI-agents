import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Data.Int.ModEq
import Mathlib.Tactic

/-! # The equation of Ramanujan and Nagell

With `α = (1 + √-7) / 2` write `α ^ m = (b m + a m * √-7) / 2`. By descent every odd solution of
`x ^ 2 + 7 y ^ 2 = 2 ^ (m + 2)` is `(± b m, ± a m)`; so the equation `x ^ 2 + 7 = 2 ^ n` leads to
`a m = ± 1`, which is solved with congruences modulo `8` and modulo the powers of `7`. -/

namespace Thousand.Number2RamanujanNagell

/-- The pair `(b m, a m)` with `α ^ m = (b m + a m * √-7) / 2`. -/
def ba : ℕ → ℤ × ℤ
  | 0 => (2, 0)
  | 1 => (1, 1)
  | m + 2 => ((ba (m + 1)).1 - 2 * (ba m).1, (ba (m + 1)).2 - 2 * (ba m).2)

/-- The rational part of `2 α ^ m`. -/
def b (m : ℕ) : ℤ := (ba m).1
/-- The coefficient of `√-7` in `2 α ^ m`. -/
def a (m : ℕ) : ℤ := (ba m).2

theorem step (m : ℕ) : 2 * b (m + 1) = b m - 7 * a m ∧ 2 * a (m + 1) = b m + a m := by
  induction m with
  | zero => decide
  | succ m ih =>
    have h1 : b (m + 2) = b (m + 1) - 2 * b m := rfl
    have h2 : a (m + 2) = a (m + 1) - 2 * a m := rfl
    change 2 * b (m + 2) = _ ∧ 2 * a (m + 2) = _
    omega

theorem sub_eq (m : ℕ) : b (m + 1) - a (m + 1) = -4 * a m := by have := step m; omega

theorem norm (m : ℕ) : b m ^ 2 + 7 * a m ^ 2 = 2 ^ (m + 2) := by
  induction m with
  | zero => decide
  | succ m ih =>
    obtain ⟨h1, h2⟩ := step m
    have : 4 * (b (m + 1) ^ 2 + 7 * a (m + 1) ^ 2) = 4 * 2 ^ (m + 1 + 2) := by
      calc _ = (2 * b (m + 1)) ^ 2 + 7 * (2 * a (m + 1)) ^ 2 := by ring
        _ = 8 * (b m ^ 2 + 7 * a m ^ 2) := by rw [h1, h2]; ring
        _ = _ := by rw [ih]; ring
    linarith

/-- The odd solutions of `x ^ 2 + 7 y ^ 2 = 2 ^ (m + 3)` are `(± b (m + 1), ± a (m + 1))`. -/
theorem descent (m : ℕ) : ∀ x y : ℤ, Odd x → Odd y → x ^ 2 + 7 * y ^ 2 = 2 ^ (m + 3) →
    (x = b (m + 1) ∨ x = -b (m + 1)) ∧ (y = a (m + 1) ∨ y = -a (m + 1)) := by
  induction m with
  | zero =>
    intro x y hx hy h
    have hy0 : 0 < y ^ 2 := by
      obtain ⟨k, rfl⟩ := hy; exact sq_pos_of_ne_zero (by omega)
    norm_num at h
    have h1 : y ^ 2 = 1 := by nlinarith [sq_nonneg x]
    have h2 : x ^ 2 = 1 := by rw [h1] at h; linarith
    exact ⟨sq_eq_sq_iff_eq_or_eq_neg.1 (h2.trans (one_pow 2).symm),
      sq_eq_sq_iff_eq_or_eq_neg.1 (h1.trans (one_pow 2).symm)⟩
  | succ m ih =>
    -- it suffices to treat the case `x ≡ y` modulo `4`
    suffices key : ∀ x y : ℤ, Odd x → Odd y → x ^ 2 + 7 * y ^ 2 = 2 ^ (m + 1 + 3) → 4 ∣ x - y →
        (x = b (m + 2) ∨ x = -b (m + 2)) ∧ (y = a (m + 2) ∨ y = -a (m + 2)) by
      intro x y hx hy h
      have h4 : 4 ∣ x - y ∨ 4 ∣ x - -y := by
        obtain ⟨k, rfl⟩ := hx; obtain ⟨l, rfl⟩ := hy; omega
      rcases h4 with h4 | h4
      · exact key x y hx hy h h4
      · have := key x (-y) hx hy.neg (by rw [← h]; ring) h4
        exact ⟨this.1, this.2.symm.imp (fun h => by linarith) fun h => by linarith⟩
    intro x y hx hy h ⟨t, ht⟩
    -- divide by `α`
    have hX : x = y + 4 * t := by linarith
    set X : ℤ := 2 * y + t with hXdef
    set Y : ℤ := -t with hYdef
    have hnorm : X ^ 2 + 7 * Y ^ 2 = 2 ^ (m + 3) := by
      have : 2 * (X ^ 2 + 7 * Y ^ 2) = x ^ 2 + 7 * y ^ 2 := by rw [hX, hXdef, hYdef]; ring
      have e : (2 : ℤ) ^ (m + 1 + 3) = 2 * 2 ^ (m + 3) := by ring
      rw [h, e] at this
      linarith
    have hto : Odd t := by
      by_contra hte
      obtain ⟨s, hs⟩ := Int.not_odd_iff_even.1 hte
      have h1 : (y + s) ^ 2 + 7 * s ^ 2 = 2 * 2 ^ m := by
        have : 4 * ((y + s) ^ 2 + 7 * s ^ 2) = 4 * (2 * 2 ^ m) := by
          calc _ = X ^ 2 + 7 * Y ^ 2 := by rw [hXdef, hYdef, hs]; ring
            _ = _ := by rw [hnorm]; ring
        linarith
      have h2 : Odd ((y + s) ^ 2 + 7 * s ^ 2) := by
        have : (y + s) ^ 2 + 7 * s ^ 2 = y ^ 2 + 2 * (y * s + 4 * s ^ 2) := by ring
        rw [this]
        exact hy.pow.add_even (even_two_mul _)
      rw [h1] at h2
      exact (Int.not_odd_iff_even.2 (even_two_mul _)) h2
    have hXo : Odd X := (even_two_mul y).add_odd hto
    obtain ⟨h1, h2⟩ := ih X Y hXo hto.neg hnorm
    have hs1 := step (m + 1)
    have hs2 := sub_eq m
    change 2 * b (m + 2) = _ ∧ 2 * a (m + 2) = _ at hs1
    obtain ⟨k, hk⟩ := hy
    rcases h1 with h1 | h1 <;> rcases h2 with h2 | h2 <;> omega

theorem a_mod_eight (m : ℕ) : a (2 * m + 3) % 8 = 7 ∧ a (2 * m + 4) % 8 = 5 := by
  induction m with
  | zero => decide
  | succ m ih =>
    have h1 : a (2 * (m + 1) + 3) = a (2 * m + 4) - 2 * a (2 * m + 3) := rfl
    have h2 : a (2 * (m + 1) + 4) = a (2 * (m + 1) + 3) - 2 * a (2 * m + 4) := rfl
    omega

/-- The pair `(P, Q)` with `(1 + √-7) ^ n = P + Q * √-7`. -/
def pq (u : ℤ × ℤ) : ℕ → ℤ × ℤ
  | 0 => (1, 0)
  | n + 1 => ((pq u n).1 * u.1 - 7 * (pq u n).2 * u.2, (pq u n).1 * u.2 + (pq u n).2 * u.1)

theorem pq_add (u : ℤ × ℤ) (k n : ℕ) : pq u (k + n) =
    ((pq u k).1 * (pq u n).1 - 7 * (pq u k).2 * (pq u n).2,
      (pq u k).1 * (pq u n).2 + (pq u k).2 * (pq u n).1) := by
  induction n with
  | zero => simp [pq]
  | succ n ih => rw [← add_assoc, pq, ih, pq]; ext <;> simp <;> ring

theorem pq_mul (u : ℤ × ℤ) (k n : ℕ) : pq u (k * n) = pq (pq u k) n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [mul_add_one, pq_add, ih, pq]

/-- If `u = P + Q √-7` with `P ≡ 1` and `Q ≡ q` modulo `7 ^ (l + 1)` and `7 ^ l ∣ q`, then
`u ^ n ≡ 1 + n q √-7`. -/
theorem pq_modEq {l : ℕ} {u : ℤ × ℤ} (h1 : u.1 ≡ 1 [ZMOD 7 ^ (l + 1)])
    (h2 : u.2 ≡ 7 ^ l [ZMOD 7 ^ (l + 1)]) (n : ℕ) :
    (pq u n).1 ≡ 1 [ZMOD 7 ^ (l + 1)] ∧ (pq u n).2 ≡ n * 7 ^ l [ZMOD 7 ^ (l + 1)] := by
  induction n with
  | zero => exact ⟨rfl, by simp [pq]⟩
  | succ n ih =>
    have h0 : 7 * (pq u n).2 * u.2 ≡ 0 [ZMOD 7 ^ (l + 1)] := by
      refine (((Int.ModEq.refl 7).mul ih.2).mul h2).trans ?_
      refine (Int.modEq_zero_iff_dvd.2 ⟨n * 7 ^ l, by ring⟩)
    constructor
    · have := (ih.1.mul h1).sub h0
      simpa [pq] using this
    · have := (ih.1.mul h2).add (ih.2.mul h1)
      refine this.trans ?_
      rw [show (1 * 7 ^ l + n * 7 ^ l * 1 : ℤ) = ((n + 1 : ℕ) : ℤ) * 7 ^ l by push_cast; ring]

theorem pq_seven_pow (l : ℕ) : (pq (1, 1) (7 ^ l)).1 ≡ 1 [ZMOD 7 ^ (l + 1)] ∧
    (pq (1, 1) (7 ^ l)).2 ≡ 7 ^ l [ZMOD 7 ^ (l + 1)] := by
  induction l with
  | zero => decide
  | succ l ih =>
    rw [pow_succ 7 l, pq_mul]
    obtain ⟨⟨s, hs⟩, ⟨t, ht⟩⟩ := And.intro ih.1.symm.dvd ih.2.symm.dvd
    generalize pq (1, 1) (7 ^ l) = u at *
    obtain ⟨P, Q⟩ := u
    have hP : P = 1 + 7 * 7 ^ l * s := by rw [pow_succ] at hs; simp only at hs; linarith
    have hQ : Q = 7 ^ l * (1 + 7 * t) := by rw [pow_succ] at ht; simp only at ht; linarith
    have e : pq (P, Q) 7 = (P ^ 7 - 147 * P ^ 5 * Q ^ 2 + 1715 * P ^ 3 * Q ^ 4 - 2401 * P * Q ^ 6,
        7 * P ^ 6 * Q - 245 * P ^ 4 * Q ^ 3 + 1029 * P ^ 2 * Q ^ 5 - 343 * Q ^ 7) := by
      simp only [pq]; ext <;> simp only <;> ring
    have hpow : (7 : ℤ) ^ (l + 1 + 1) = 49 * 7 ^ l := by ring
    have hpow' : (7 : ℤ) ^ (l + 1) = 7 * 7 ^ l := by ring
    rw [e, hpow, hpow']
    generalize (7 : ℤ) ^ l = z at *
    have hP1 : P ≡ 1 [ZMOD 7 * z] := by
      rw [hP]; exact (Int.modEq_iff_dvd.2 ⟨-s, by ring⟩)
    obtain ⟨r, hr⟩ := (hP1.pow 6).symm.dvd
    have hr' : P ^ 6 = 1 + 7 * z * r := by linarith
    constructor
    · refine (Int.modEq_iff_dvd.2 ⟨s * (1 + 3 * (7 * z * s) + 5 * (7 * z * s) ^ 2 + 5 * (7 * z * s) ^ 3
        + 3 * (7 * z * s) ^ 4 + (7 * z * s) ^ 5 + 7 ^ 5 * (z * s) ^ 6)
        - 3 * P ^ 5 * z * (1 + 7 * t) ^ 2 + 35 * P ^ 3 * z ^ 3 * (1 + 7 * t) ^ 4
        - 49 * P * z ^ 5 * (1 + 7 * t) ^ 6, ?_⟩).symm
      have : P ^ 7 = 1 + 49 * z * (s * (1 + 3 * (7 * z * s) + 5 * (7 * z * s) ^ 2
          + 5 * (7 * z * s) ^ 3 + 3 * (7 * z * s) ^ 4 + (7 * z * s) ^ 5 + 7 ^ 5 * (z * s) ^ 6)) := by
        rw [hP]; ring
      simp only [this, hQ]; ring
    · refine (Int.modEq_iff_dvd.2 ⟨z * r + t * P ^ 6 - 5 * P ^ 4 * z ^ 2 * (1 + 7 * t) ^ 3
        + 21 * P ^ 2 * z ^ 4 * (1 + 7 * t) ^ 5 - 7 * z ^ 6 * (1 + 7 * t) ^ 7, ?_⟩).symm
      simp only [hr', hQ]; ring

/-- `(1 + √-7) ^ m = 2 ^ m α ^ m`. -/
theorem pq_eq (m : ℕ) : 2 * (pq (1, 1) m).1 = 2 ^ m * b m ∧ 2 * (pq (1, 1) m).2 = 2 ^ m * a m := by
  induction m with
  | zero => decide
  | succ m ih =>
    obtain ⟨h1, h2⟩ := step m
    constructor
    · calc _ = 2 * (pq (1, 1) m).1 - 7 * (2 * (pq (1, 1) m).2) := by simp only [pq]; ring
        _ = 2 ^ m * (b m - 7 * a m) := by rw [ih.1, ih.2]; ring
        _ = _ := by rw [← h1]; ring
    · calc _ = 2 * (pq (1, 1) m).1 + (2 * (pq (1, 1) m).2) := by simp only [pq]; ring
        _ = 2 ^ m * (b m + a m) := by rw [ih.1, ih.2]; ring
        _ = _ := by rw [← h2]; ring

/-- Two indices that agree modulo `6` and have the same `a` are equal. -/
theorem eq_of_a_eq {k m : ℕ} (h6 : 6 ∣ m - k) (hkm : k ≤ m) (h : a m = a k) : m = k := by
  by_contra hne
  have hD : m - k ≠ 0 := by omega
  obtain ⟨c, hc⟩ := h6
  have hc0 : c ≠ 0 := by rintro rfl; omega
  obtain ⟨l, d, hd, hcd⟩ := Nat.exists_eq_pow_mul_and_not_dvd hc0 7 (by norm_num)
  have hm : m = k + 7 ^ l * (6 * d) := by
    have : m - k = 7 ^ l * (6 * d) := by rw [hc, hcd]; ring
    omega
  obtain ⟨h1, h2⟩ := pq_modEq (pq_seven_pow l).1 (pq_seven_pow l).2 (6 * d)
  rw [← pq_mul] at h1 h2
  have h3 := congrArg Prod.snd (pq_add (1, 1) k (7 ^ l * (6 * d)))
  rw [← hm] at h3
  have h4 : 2 ^ (7 ^ l * (6 * d)) * (2 ^ k * a m) =
      2 ^ k * b k * (pq (1, 1) (7 ^ l * (6 * d))).2 + 2 ^ k * a k * (pq (1, 1) (7 ^ l * (6 * d))).1 := by
    calc _ = 2 ^ m * a m := by rw [hm]; ring
      _ = _ := by rw [← (pq_eq m).2, h3, ← (pq_eq k).1, ← (pq_eq k).2]; ring
  have h5 : a m * 2 ^ (7 ^ l * (6 * d)) =
      b k * (pq (1, 1) (7 ^ l * (6 * d))).2 + a k * (pq (1, 1) (7 ^ l * (6 * d))).1 := by
    have : (2 : ℤ) ^ k ≠ 0 := by positivity
    apply mul_left_cancel₀ this; linarith
  have h6 : (2 : ℤ) ^ (7 ^ l * (6 * d)) ≡ 1 [ZMOD 7 ^ (l + 1)] := by
    have := Nat.ModEq.pow_totient (n := 7 ^ (l + 1)) (x := 2)
      (Nat.Coprime.pow_right _ (by norm_num))
    rw [Nat.totient_prime_pow (by norm_num) (by omega)] at this
    have h7 := (this.pow d)
    rw [← pow_mul, one_pow] at h7
    have h8 := (Int.natCast_modEq_iff.2 h7)
    push_cast at h8
    convert h8 using 2
    ring
  have h7 : a m * 1 ≡ b k * ((6 * d : ℕ) * 7 ^ l) + a k * 1 [ZMOD 7 ^ (l + 1)] := by
    refine (h6.symm.mul_left (a m)).trans ?_
    rw [h5]
    exact (h2.mul_left _).add (h1.mul_left _)
  rw [h] at h7
  have h8 : (7 : ℤ) ^ l * 7 ∣ 7 ^ l * (b k * (6 * d : ℕ)) := by
    have := h7.dvd
    rw [pow_succ] at this
    convert this using 1; ring
  have h9 : (7 : ℤ) ∣ b k * (6 * d : ℕ) := (mul_dvd_mul_iff_left (by positivity)).1 h8
  have hp : Prime (7 : ℤ) := by norm_num
  rcases hp.dvd_or_dvd h9 with h10 | h10
  · have h11 : (7 : ℤ) ∣ 2 ^ (k + 2) := by
      rw [← norm k]; exact (dvd_pow h10 two_ne_zero).add (dvd_mul_right _ _)
    have := hp.dvd_of_dvd_pow h11
    norm_num at this
  · have : 7 ∣ 6 * d := by exact_mod_cast h10
    exact hd ((Nat.Coprime.dvd_mul_left (by norm_num)).1 this)

/-- `a m = ± 1` only for `m = 1, 2, 3, 5, 13`. -/
theorem index {m : ℕ} (h : a m = 1 ∨ a m = -1) : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 5 ∨ m = 13 := by
  by_cases hs : m < 13
  · interval_cases m <;> revert h <;> decide
  · obtain ⟨j, hj | hj⟩ : ∃ j, m = 2 * j + 3 ∨ m = 2 * j + 4 := ⟨(m - 3) / 2, by omega⟩
    · have h8 := (a_mod_eight j).1
      rw [← hj] at h8
      have h1 : a m = -1 := by omega
      have h3 := @eq_of_a_eq 3 m
      have h5 := @eq_of_a_eq 5 m
      have h13 := @eq_of_a_eq 13 m
      rw [show a 3 = -1 by decide] at h3
      rw [show a 5 = -1 by decide] at h5
      rw [show a 13 = -1 by decide] at h13
      have : m % 6 = 1 ∨ m % 6 = 3 ∨ m % 6 = 5 := by omega
      rcases this with h6 | h6 | h6
      · have := h13 (by omega) (by omega) h1; omega
      · have := h3 (by omega) (by omega) h1; omega
      · have := h5 (by omega) (by omega) h1; omega
    · have h8 := (a_mod_eight j).2
      rw [← hj] at h8
      omega

/-- Q1914905, **Ramanujan–Skolem's theorem** (conjectured by Ramanujan, first proved by Nagell): the
equation `2 ^ n - 7 = x ^ 2` has a solution `x` in the natural numbers exactly for `n = 3, 4, 5, 7, 15`; the
solutions are `x = 1, 3, 5, 11, 181`. -/
theorem ramanujan_nagell (n x : ℕ) : x ^ 2 + 7 = 2 ^ n ↔
    (n, x) ∈ ({(3, 1), (4, 3), (5, 5), (7, 11), (15, 181)} : Set (ℕ × ℕ)) := by
  constructor
  · intro h
    have hn : 3 ≤ n := by
      by_contra hn
      have : 2 ^ n ≤ 2 ^ 2 := Nat.pow_le_pow_right (by norm_num) (by omega)
      omega
    obtain ⟨m, rfl⟩ : ∃ m, n = m + 3 := ⟨n - 3, by omega⟩
    have hx : Odd x := by
      by_contra hx
      obtain ⟨k, hk⟩ := Nat.not_odd_iff_even.1 hx
      have e1 : x ^ 2 = 2 * (2 * k ^ 2) := by rw [hk]; ring
      have e2 : 2 ^ (m + 3) = 2 * (4 * 2 ^ m) := by ring
      omega
    have h1 := descent m x 1 (by exact_mod_cast hx) odd_one (by
      rw [one_pow, mul_one]; exact_mod_cast h)
    have h2 : m + 1 = 1 ∨ m + 1 = 2 ∨ m + 1 = 3 ∨ m + 1 = 5 ∨ m + 1 = 13 :=
      index (h1.2.imp (fun h => h.symm) fun h => by omega)
    have fin (c : ℕ) (hc : x ^ 2 = c ^ 2) : x = c := Nat.pow_left_injective two_ne_zero hc
    rcases h2 with h2 | h2 | h2 | h2 | h2
    · obtain rfl : m = 0 := by omega
      simp [fin 1 (by omega)]
    · obtain rfl : m = 1 := by omega
      simp [fin 3 (by omega)]
    · obtain rfl : m = 2 := by omega
      simp [fin 5 (by omega)]
    · obtain rfl : m = 4 := by omega
      simp [fin 11 (by omega)]
    · obtain rfl : m = 12 := by omega
      simp [fin 181 (by omega)]
  · intro h
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq] at h
    rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> norm_num

end Thousand.Number2RamanujanNagell
