import Mathlib.NumberTheory.LegendreSymbol.JacobiSymbol
import Mathlib.NumberTheory.LegendreSymbol.QuadraticReciprocity
import Mathlib.NumberTheory.SumTwoSquares
import Mathlib.Tactic

/-! # Kaplansky's theorem on the forms `x ^ 2 + 32 y ^ 2` and `x ^ 2 + 64 y ^ 2` -/

open NumberTheorySymbols ZMod

namespace Thousand.Number3KaplanskyForms

/-- Primes `p = 1 mod 8` have the form `c ^ 2 + 2 d ^ 2` (Thue's argument). -/
theorem exists_sq_add_two_sq {p : ℕ} (hp : p.Prime) (h8 : p % 8 = 1) : ∃ c d : ℕ, p = c ^ 2 + 2 * d ^ 2 := by
  haveI : Fact p.Prime := ⟨hp⟩
  obtain ⟨s, hs⟩ := (ZMod.exists_sq_eq_neg_two_iff (p := p) (by rintro rfl; omega)).2 (.inl h8)
  set r := Nat.sqrt p
  have hr1 : r * r ≤ p := Nat.sqrt_le p
  have hr2 : p < (r + 1) * (r + 1) := Nat.lt_succ_sqrt p
  have hrne : r * r ≠ p := fun h => by
    rcases (Nat.prime_mul_iff.1 (h ▸ hp)) with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> rw [h2] at h1 <;> exact Nat.not_prime_one h1
  let f : Fin (r + 1) × Fin (r + 1) → ZMod p := fun q => (q.1 : ℕ) - s * ((q.2 : ℕ) : ZMod p)
  obtain ⟨q, q', hne, hqq⟩ := Fintype.exists_ne_map_eq_of_card_lt f (by simpa [ZMod.card] using hr2)
  obtain ⟨x, hx⟩ : ∃ x : ℤ, x = (q.1 : ℕ) - (q'.1 : ℕ) := ⟨_, rfl⟩
  obtain ⟨y, hy⟩ : ∃ y : ℤ, y = (q.2 : ℕ) - (q'.2 : ℕ) := ⟨_, rfl⟩
  have hxy : (x : ZMod p) = s * y := by
    change ((q.1 : ℕ) : ZMod p) - s * ((q.2 : ℕ) : ZMod p) = ((q'.1 : ℕ) : ZMod p) - s * ((q'.2 : ℕ) : ZMod p) at hqq
    rw [hx, hy]; push_cast; linear_combination hqq
  have hdvd : (p : ℤ) ∣ x ^ 2 + 2 * y ^ 2 := by
    rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
    push_cast
    rw [hxy]; linear_combination (-(y : ZMod p) ^ 2) * hs
  have h1 := q.1.2; have h2 := q.2.2; have h3 := q'.1.2; have h4 := q'.2.2
  have hxr : x ^ 2 ≤ r * r := by
    have : |x| ≤ r := abs_le.2 (by omega)
    nlinarith [sq_abs x, abs_nonneg x]
  have hyr : y ^ 2 ≤ r * r := by
    have : |y| ≤ r := abs_le.2 (by omega)
    nlinarith [sq_abs y, abs_nonneg y]
  have hlt : (r : ℤ) * r < p := by exact_mod_cast lt_of_le_of_ne hr1 hrne
  have hpos : 0 < x ^ 2 + 2 * y ^ 2 := by
    by_contra h
    have hx0 : x ^ 2 = 0 := by nlinarith [sq_nonneg x, sq_nonneg y]
    have hy0 : y ^ 2 = 0 := by nlinarith [sq_nonneg x, sq_nonneg y]
    have hx0 := pow_eq_zero_iff two_ne_zero |>.1 hx0
    have hy0 := pow_eq_zero_iff two_ne_zero |>.1 hy0
    exact hne (Prod.ext (Fin.ext (by omega)) (Fin.ext (by omega)))
  obtain ⟨k, hk⟩ := hdvd
  have hp0 : (0 : ℤ) < p := by exact_mod_cast hp.pos
  have hk1 : 0 < k := by by_contra h; nlinarith
  have hk3 : k < 3 := by by_contra h; nlinarith
  obtain rfl | rfl : k = 1 ∨ k = 2 := by omega
  · refine ⟨x.natAbs, y.natAbs, ?_⟩
    zify; rw [sq_abs, sq_abs]; linarith
  · obtain ⟨z, rfl⟩ : (2 : ℤ) ∣ x := by
      have : (2 : ℤ) ∣ x ^ 2 := ⟨p - y ^ 2, by linarith⟩
      exact Int.prime_two.dvd_of_dvd_pow this
    refine ⟨y.natAbs, z.natAbs, ?_⟩
    zify; rw [sq_abs, sq_abs]; linarith

/-- `(2 / s)` in terms of `s ^ 2` modulo `16`. -/
theorem two_symbol {s : ℕ} (hs : s % 2 = 1) {t : ℕ} (ht : s ^ 2 % 16 = (1 + 8 * t) % 16) : J(2 | s) = (-1) ^ t := by
  rw [jacobiSym.at_two (Nat.odd_iff.2 hs), ZMod.χ₈_nat_eq_if_mod_eight]
  have h1 : s ^ 2 % 16 = (s % 16) ^ 2 % 16 := Nat.pow_mod _ _ _
  have h2 : s % 16 < 16 := Nat.mod_lt _ (by norm_num)
  have h3 : s % 8 = s % 16 % 8 := by omega
  have h4 : s % 16 % 2 = 1 := by omega
  rcases Nat.even_or_odd t with h | h
  · rw [h.neg_one_pow]
    have h5 : (1 + 8 * t) % 16 = 1 := by obtain ⟨j, rfl⟩ := h; omega
    rw [h5, h1] at ht
    rw [h3, hs]
    generalize s % 16 = u at *
    interval_cases u <;> simp_all
  · rw [h.neg_one_pow]
    have h5 : (1 + 8 * t) % 16 = 9 := by obtain ⟨j, rfl⟩ := h; omega
    rw [h5, h1] at ht
    rw [h3, hs]
    generalize s % 16 = u at *
    interval_cases u <;> simp_all

variable {p m : ℕ}

theorem euler (hp : p.Prime) (hm : p = 8 * m + 1) (x : ℕ) : (x : ZMod p) ^ (4 * m) = (J(x | p) : ℤ) := by
  haveI : Fact p.Prime := ⟨hp⟩
  rw [← jacobiSym.legendreSym.to_jacobiSym, legendreSym.eq_pow]
  have : p / 2 = 4 * m := by omega
  rw [this]; push_cast; rfl

/-- `(N / x) = 1` if `N` is a square modulo `x` and prime to `x`. -/
theorem symbol_sq {N z : ℤ} {x : ℕ} (hN : N.gcd x = 1) (h : N ≡ z ^ 2 [ZMOD x]) : J(N | x) = 1 := by
  rw [jacobiSym.mod_left' h]
  refine jacobiSym.sq_one' ?_
  rw [← Int.isCoprime_iff_gcd_eq_one] at hN ⊢
  obtain ⟨k, hk⟩ := h.dvd
  have h1 : IsCoprime (z ^ 2) (x : ℤ) := by
    rw [show z ^ 2 = N + x * k by linarith]; exact hN.add_mul_left_left k
  exact (IsCoprime.pow_left_iff two_pos).1 h1

theorem gcd_eq {x : ℕ} (hp : p.Prime) (h0 : 0 < x) (h1 : x < p) : (p : ℤ).gcd x = 1 := by
  rw [Int.gcd_natCast_natCast]
  exact (hp.coprime_iff_not_dvd).2 fun h => absurd (Nat.le_of_dvd h0 h) (by omega)

/-- If `x < p` is odd and `p` is a square modulo `x`, then `(x / p) = 1`. -/
theorem symbol_dvd (hp : p.Prime) (hm : p = 8 * m + 1) {x : ℕ} {z : ℤ} (hx : x % 2 = 1) (hxp : x < p)
    (h : (p : ℤ) ≡ z ^ 2 [ZMOD x]) : J(x | p) = 1 := by
  rw [jacobiSym.quadratic_reciprocity_one_mod_four' (Nat.odd_iff.2 hx) (by omega)]
  exact symbol_sq (gcd_eq hp (by omega) hxp) h

theorem symbol_two (hm : p = 8 * m + 1) : J((2 : ℕ) | p) = 1 := by
  rw [Nat.cast_ofNat, jacobiSym.at_two (Nat.odd_iff.2 (by omega)), ZMod.χ₈_nat_eq_if_mod_eight]
  have h1 : p % 2 = 1 := by omega
  have h2 : p % 8 = 1 := by omega
  simp [h1, h2]

/-- Gauss: if `p = a ^ 2 + 16 k ^ 2`, then `2 ^ ((p - 1) / 4) = (-1) ^ k` modulo `p`. -/
theorem quartic_gauss (hp : p.Prime) (hm : p = 8 * m + 1) {a k : ℕ} (h : p = a ^ 2 + (4 * k) ^ 2) :
    (2 : ZMod p) ^ (2 * m) = (-1) ^ k := by
  haveI : Fact p.Prime := ⟨hp⟩
  have ha : a % 2 = 1 := by
    rcases Nat.mod_two_eq_zero_or_one a with h1 | h1
    · obtain ⟨c, rfl⟩ : 2 ∣ a := Nat.dvd_of_mod_eq_zero h1
      have : p = 2 * (2 * c ^ 2 + 8 * k ^ 2) := by rw [h]; ring
      omega
    · exact h1
  have hp1 := hp.one_lt
  have hk0 : 0 < k := by
    rcases Nat.eq_zero_or_pos k with rfl | h0
    · exact absurd hp (by rw [h, mul_zero, zero_pow two_ne_zero, add_zero]; exact Nat.Prime.not_prime_pow le_rfl)
    · exact h0
  have hap : a < p := by nlinarith
  have hsp : a + 4 * k < p := by nlinarith [sq_nonneg ((a : ℤ) - 4 * k), mul_pos hk0 hk0, mul_pos (show 0 < a by omega) hk0]
  have h1 : (a : ZMod p) ^ (4 * m) = 1 := by
    rw [euler hp hm, symbol_dvd hp hm (z := 4 * k) ha hap]
    · simp
    · refine (Int.modEq_iff_dvd.2 ⟨-a, ?_⟩)
      rw [h]; push_cast; ring
  have h2 : J((a + 4 * k : ℕ) | p) = (-1) ^ (m + k) := by
    rw [jacobiSym.quadratic_reciprocity_one_mod_four' (Nat.odd_iff.2 (by omega)) (by omega)]
    have h3 : J(2 | (a + 4 * k)) = (-1) ^ (m + k) := by
      refine two_symbol (by omega) ?_
      obtain ⟨c, rfl⟩ : ∃ c, a = 2 * c + 1 := ⟨a / 2, by omega⟩
      have h4 : (2 * c + 1 + 4 * k) ^ 2 = p + 8 * k + 16 * (c * k) := by rw [h]; ring
      rw [h4]; omega
    have h4 : J(2 * (p : ℤ) | (a + 4 * k)) = 1 := by
      refine symbol_sq (z := 2 * a) ?_ (Int.modEq_iff_dvd.2 ⟨2 * a - 8 * k, ?_⟩)
      · rw [← Int.isCoprime_iff_gcd_eq_one]
        refine IsCoprime.mul_left ?_ (Int.isCoprime_iff_gcd_eq_one.2 (gcd_eq hp (by omega) hsp))
        rw [Int.isCoprime_iff_gcd_eq_one]
        have : (2 : ℤ).gcd ((a + 4 * k : ℕ) : ℤ) = Nat.gcd 2 (a + 4 * k) := Int.gcd_natCast_natCast 2 _
        rw [this]
        exact (Nat.prime_two.coprime_iff_not_dvd).2 (by omega)
      · rw [h]; push_cast; ring
    rw [jacobiSym.mul_left, h3] at h4
    have h5 : ((-1 : ℤ) ^ (m + k)) * (-1) ^ (m + k) = 1 := by rw [← mul_pow]; norm_num
    linear_combination (-1) ^ (m + k) * h4 - J((p : ℤ) | (a + 4 * k)) * h5
  have h3 := euler hp hm (a + 4 * k)
  rw [h2] at h3
  have h4 : (a : ZMod p) ^ 2 + 16 * (k : ZMod p) ^ 2 = 0 := by
    have : ((a ^ 2 + (4 * k) ^ 2 : ℕ) : ZMod p) = 0 := by rw [← h]; exact ZMod.natCast_self p
    push_cast at this; linear_combination this
  have h5 : ((a + 4 * k : ℕ) : ZMod p) ^ (4 * m) = 2 ^ (2 * m) * (-1) ^ m := by
    have e1 : ((a + 4 * k : ℕ) : ZMod p) ^ 2 = 2 * (4 * a * k) := by push_cast; linear_combination h4
    have e2 : ((4 : ZMod p) * a * k) ^ 2 = -1 * a ^ 4 := by linear_combination (a : ZMod p) ^ 2 * h4
    calc ((a + 4 * k : ℕ) : ZMod p) ^ (4 * m) = (((a + 4 * k : ℕ) : ZMod p) ^ 2) ^ (2 * m) := by rw [← pow_mul]; congr 1; ring
      _ = 2 ^ (2 * m) * ((4 * a * k) ^ 2) ^ m := by rw [e1, mul_pow, ← pow_mul (4 * (a : ZMod p) * k)]
      _ = 2 ^ (2 * m) * (-1) ^ m := by rw [e2, mul_pow, ← pow_mul, h1, mul_one]
  rw [h5] at h3
  push_cast at h3
  rw [pow_add] at h3
  have h6 : ((-1 : ZMod p) ^ m) * (-1) ^ m = 1 := by rw [← mul_pow]; norm_num
  linear_combination (-1) ^ m * h3 - ((2 : ZMod p) ^ (2 * m) - (-1) ^ k) * h6

/-- If `p = c ^ 2 + 8 e ^ 2`, then `2 ^ ((p - 1) / 4) = (2 / c)` modulo `p`, and this is `(-1) ^ (m + e)`. -/
theorem quartic_two (hp : p.Prime) (hm : p = 8 * m + 1) {c e : ℕ} (h : p = c ^ 2 + 8 * e ^ 2) :
    (2 : ZMod p) ^ (2 * m) = (-1) ^ (m + e) := by
  haveI : Fact p.Prime := ⟨hp⟩
  have hc : c % 2 = 1 := by
    rcases Nat.mod_two_eq_zero_or_one c with h1 | h1
    · obtain ⟨b, rfl⟩ : 2 ∣ c := Nat.dvd_of_mod_eq_zero h1
      have : p = 2 * (2 * b ^ 2 + 4 * e ^ 2) := by rw [h]; ring
      omega
    · exact h1
  have hp1 := hp.one_lt
  have he0 : 0 < e := by
    rcases Nat.eq_zero_or_pos e with rfl | h0
    · exact absurd hp (by rw [h, zero_pow two_ne_zero, mul_zero, add_zero]; exact Nat.Prime.not_prime_pow le_rfl)
    · exact h0
  have hcp : c < p := by nlinarith
  have hep : e < p := by nlinarith
  -- `(e / p) = 1`
  have h1 : J(e | p) = 1 := by
    obtain ⟨j, e', he', hee⟩ := Nat.exists_eq_two_pow_mul_odd he0.ne'
    have h2 : J(e' | p) = 1 := by
      refine symbol_dvd hp hm (z := c) (Nat.odd_iff.1 he') ?_ (Int.modEq_iff_dvd.2 ⟨-(8 * 2 ^ j * e), ?_⟩)
      · refine lt_of_le_of_lt ?_ hep
        rw [hee]; exact Nat.le_mul_of_pos_left _ (by positivity)
      · have : (e : ℤ) = 2 ^ j * e' := by exact_mod_cast hee
        rw [h]; push_cast
        linear_combination (-8 * (e : ℤ)) * this
    have h3 : J(((2 : ℕ) ^ j : ℤ) | p) = 1 := by rw [jacobiSym.pow_left, symbol_two hm, one_pow]
    rw [hee]
    push_cast at h3 ⊢
    rw [jacobiSym.mul_left, h2, h3, one_mul]
  have h2 : J(c | p) = (-1) ^ (m + e) := by
    rw [jacobiSym.quadratic_reciprocity_one_mod_four' (Nat.odd_iff.2 hc) (by omega)]
    have h3 : J(2 | c) = (-1) ^ (m + e) := by
      refine two_symbol hc ?_
      have h4 : e ^ 2 % 2 = e % 2 := by rw [Nat.pow_mod]; rcases Nat.mod_two_eq_zero_or_one e with h | h <;> simp [h]
      omega
    have h4 : J(2 * (p : ℤ) | c) = 1 := by
      refine symbol_sq (z := 4 * e) ?_ (Int.modEq_iff_dvd.2 ⟨-(2 * c), ?_⟩)
      · rw [← Int.isCoprime_iff_gcd_eq_one]
        refine IsCoprime.mul_left ?_ (Int.isCoprime_iff_gcd_eq_one.2 (gcd_eq hp (by omega) hcp))
        rw [Int.isCoprime_iff_gcd_eq_one]
        have : (2 : ℤ).gcd (c : ℤ) = Nat.gcd 2 c := Int.gcd_natCast_natCast 2 _
        rw [this]
        exact (Nat.prime_two.coprime_iff_not_dvd).2 (by omega)
      · rw [h]; push_cast; ring
    rw [jacobiSym.mul_left, h3] at h4
    have h5 : ((-1 : ℤ) ^ (m + e)) * (-1) ^ (m + e) = 1 := by rw [← mul_pow]; norm_num
    linear_combination (-1) ^ (m + e) * h4 - J((p : ℤ) | c) * h5
  have h3 := euler hp hm c
  have h4 := euler hp hm e
  have h5 := euler hp hm 2
  rw [h2] at h3
  rw [h1] at h4
  rw [symbol_two hm] at h5
  push_cast at h3 h4 h5
  have h6 : (c : ZMod p) ^ 2 = -1 * (2 * (2 * e) ^ 2) := by
    have : ((c ^ 2 + 8 * e ^ 2 : ℕ) : ZMod p) = 0 := by rw [← h]; exact ZMod.natCast_self p
    push_cast at this; linear_combination this
  have h7 : (c : ZMod p) ^ (4 * m) = 2 ^ (2 * m) := by
    calc (c : ZMod p) ^ (4 * m) = ((c : ZMod p) ^ 2) ^ (2 * m) := by rw [← pow_mul]; congr 1; ring
      _ = ((-1) ^ 2) ^ m * (2 ^ (2 * m) * (2 ^ (4 * m) * (e : ZMod p) ^ (4 * m))) := by
        rw [h6, mul_pow, mul_pow, pow_mul (-1 : ZMod p), ← pow_mul (2 * (e : ZMod p)), mul_pow]
        congr 3 <;> ring
      _ = 2 ^ (2 * m) := by rw [h4, h5]; norm_num
  rw [← h7, h3]

/-- Q17098379, **Kaplansky's theorem on quadratic forms**: a prime `p = 1 mod 16` is represented by both or
none of the forms `x ^ 2 + 32 y ^ 2` and `x ^ 2 + 64 y ^ 2`, and a prime `p = 9 mod 16` is represented by exactly
one of them. -/
theorem kaplansky {p : ℕ} (hp : p.Prime) :
    (p % 16 = 1 → ((∃ x y : ℤ, (p : ℤ) = x ^ 2 + 32 * y ^ 2) ↔ ∃ x y : ℤ, (p : ℤ) = x ^ 2 + 64 * y ^ 2)) ∧
    (p % 16 = 9 → Xor (∃ x y : ℤ, (p : ℤ) = x ^ 2 + 32 * y ^ 2) (∃ x y : ℤ, (p : ℤ) = x ^ 2 + 64 * y ^ 2)) := by
  haveI : Fact p.Prime := ⟨hp⟩
  suffices H : p % 8 = 1 → (((∃ x y : ℤ, (p : ℤ) = x ^ 2 + 32 * y ^ 2) ↔ (2 : ZMod p) ^ (2 * (p / 8)) = (-1) ^ (p / 8)) ∧
      ((∃ x y : ℤ, (p : ℤ) = x ^ 2 + 64 * y ^ 2) ↔ (2 : ZMod p) ^ (2 * (p / 8)) = 1)) by
    constructor
    · intro h
      obtain ⟨h1, h2⟩ := H (by omega)
      rw [h1, h2, (Nat.even_iff.2 (by omega) : Even (p / 8)).neg_one_pow]
    · intro h
      obtain ⟨h1, h2⟩ := H (by omega)
      rw [h1, h2, (Nat.odd_iff.2 (by omega) : Odd (p / 8)).neg_one_pow]
      haveI : Fact (2 < p) := ⟨by omega⟩
      have hne : (-1 : ZMod p) ≠ 1 := ZMod.neg_one_ne_one
      have h3 : (2 : ZMod p) ^ (2 * (p / 8)) = 1 ∨ (2 : ZMod p) ^ (2 * (p / 8)) = -1 := by
        obtain ⟨c, d, hcd⟩ := exists_sq_add_two_sq hp (by omega)
        have hd : d % 2 = 0 := by
          by_contra hd
          have e1 : d ^ 2 % 8 = 1 := by
            rw [Nat.pow_mod]; have : d % 8 < 8 := Nat.mod_lt _ (by norm_num); have : d % 8 % 2 = 1 := by omega
            generalize d % 8 = u at *; interval_cases u <;> simp_all
          have e2 : c ^ 2 % 8 = 0 ∨ c ^ 2 % 8 = 1 ∨ c ^ 2 % 8 = 4 := by
            rw [Nat.pow_mod]; have : c % 8 < 8 := Nat.mod_lt _ (by norm_num)
            generalize c % 8 = u at *; interval_cases u <;> simp
          omega
        obtain ⟨e, rfl⟩ : 2 ∣ d := Nat.dvd_of_mod_eq_zero hd
        rw [quartic_two hp (by omega : p = 8 * (p / 8) + 1) (c := c) (e := e) (by rw [hcd]; ring)]
        exact neg_one_pow_eq_or _ _
      rcases h3 with h3 | h3
      · exact .inr ⟨h3, fun h => hne (h.symm.trans h3)⟩
      · exact .inl ⟨h3, fun h => hne (h3.symm.trans h)⟩
  intro h8
  have hm : p = 8 * (p / 8) + 1 := by omega
  haveI : Fact (2 < p) := ⟨by have := hp.two_le; omega⟩
  have hne : (-1 : ZMod p) ≠ 1 := ZMod.neg_one_ne_one
  have hsq8 (u : ℕ) : u ^ 2 % 8 = 0 ∧ u % 4 = 0 ∨ u ^ 2 % 8 = 1 ∧ u % 2 = 1 ∨ u ^ 2 % 8 = 4 ∧ u % 4 = 2 := by
    rw [Nat.pow_mod]; have h1 : u % 8 < 8 := Nat.mod_lt _ (by norm_num)
    have h2 : u % 4 = u % 8 % 4 := by omega
    have h3 : u % 2 = u % 8 % 2 := by omega
    rw [h2, h3]
    generalize u % 8 = v at *; interval_cases v <;> simp
  constructor
  · constructor
    · rintro ⟨x, y, h⟩
      have h1 : p = x.natAbs ^ 2 + 8 * (2 * y.natAbs) ^ 2 := by
        zify; rw [mul_pow, sq_abs, sq_abs]; linarith
      rw [quartic_two hp hm h1, pow_add, pow_mul]; simp
    · intro h
      obtain ⟨c, d, hcd⟩ := exists_sq_add_two_sq hp h8
      have hd : d % 2 = 0 := by
        have h1 := hsq8 c; have h2 := hsq8 d; omega
      obtain ⟨e, rfl⟩ : 2 ∣ d := Nat.dvd_of_mod_eq_zero hd
      have h1 := quartic_two hp hm (c := c) (e := e) (by conv_lhs => rw [hcd]
                                                         ring)
      rw [h, pow_add] at h1
      rcases Nat.even_or_odd e with h2 | h2
      · obtain ⟨y, rfl⟩ := h2
        refine ⟨c, y, ?_⟩
        rw [hcd]; push_cast; ring
      · exfalso
        rw [h2.neg_one_pow] at h1
        rcases neg_one_pow_eq_or (ZMod p) (p / 8) with h3 | h3 <;> rw [h3] at h1
        · exact hne (by linear_combination -h1)
        · exact hne (by linear_combination h1)
  · constructor
    · rintro ⟨x, y, h⟩
      have h1 : p = x.natAbs ^ 2 + (4 * (2 * y.natAbs)) ^ 2 := by
        zify; rw [mul_pow, mul_pow, sq_abs, sq_abs]; linarith
      rw [quartic_gauss hp hm h1, pow_mul]; simp
    · intro h
      obtain ⟨a, b, hab⟩ := Nat.Prime.sq_add_sq (p := p) (by omega)
      have key : ∀ a b : ℕ, a ^ 2 + b ^ 2 = p → b % 4 = 0 → ∃ x y : ℤ, (p : ℤ) = x ^ 2 + 64 * y ^ 2 := by
        intro a b hab hb
        obtain ⟨k, rfl⟩ := Nat.dvd_of_mod_eq_zero hb
        have h1 := quartic_gauss hp hm hab.symm
        rw [h] at h1
        rcases Nat.even_or_odd k with h2 | h2
        · obtain ⟨y, rfl⟩ := h2
          refine ⟨a, y, ?_⟩
          rw [← hab]; push_cast; ring
        · rw [h2.neg_one_pow] at h1; exact absurd h1.symm hne
      have h1 := hsq8 a
      have h2 := hsq8 b
      by_cases h3 : b % 4 = 0
      · exact key a b hab h3
      · exact key b a (by rw [add_comm]; exact hab) (by omega)

end Thousand.Number3KaplanskyForms
