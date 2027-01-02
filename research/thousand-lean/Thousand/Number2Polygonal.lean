import Mathlib.NumberTheory.LSeries.PrimesInAP
import Mathlib.NumberTheory.LegendreSymbol.JacobiSymbol
import Mathlib.NumberTheory.SumFourSquares
import Mathlib.Tactic

/-! # Fermat's polygonal number theorem

Cauchy's proof. The numbers `8 k + 3` are sums of three squares; this is proved with Dirichlet's theorem on
primes in arithmetic progressions and the reduction of positive ternary quadratic forms. -/

namespace Thousand.Number2Polygonal

section forms

theorem exists_round (n m : ℤ) (hm : 0 < m) : ∃ k, -m ≤ 2 * (n + k * m) ∧ 2 * (n + k * m) ≤ m := by
  refine ⟨-((2 * n + m) / (2 * m)), ?_⟩
  have h1 := Int.mul_ediv_add_emod (2 * n + m) (2 * m)
  have h2 := Int.emod_nonneg (2 * n + m) (by omega : 2 * m ≠ 0)
  have h3 := Int.emod_lt_of_pos (2 * n + m) (by omega : 0 < 2 * m)
  constructor <;> nlinarith

/-- The values of the form with the coefficients `a, b, c` and `2 d, 2 e, 2 f` are sums of three squares. -/
def Rep (a b c d e f : ℤ) : Prop := ∀ x y z : ℤ, ∃ u v w : ℤ,
  a * x ^ 2 + b * y ^ 2 + c * z ^ 2 + 2 * d * x * y + 2 * e * x * z + 2 * f * y * z = u ^ 2 + v ^ 2 + w ^ 2

theorem rep_reduced {a b c d e f : ℤ} (ha : 0 < a) (hg : 0 < a * b - d ^ 2)
    (hdet : a * b * c + 2 * d * e * f - a * f ^ 2 - b * e ^ 2 - c * d ^ 2 = 1) (hab : a ≤ b)
    (hd1 : -a ≤ 2 * d) (hd2 : 2 * d ≤ a) (hgg : a * b - d ^ 2 ≤ a * c - e ^ 2)
    (hf1 : -(a * b - d ^ 2) ≤ 2 * (a * f - d * e)) (hf2 : 2 * (a * f - d * e) ≤ a * b - d ^ 2) :
    Rep a b c d e f := by
  have key : (a * b - d ^ 2) * (a * c - e ^ 2) - (a * f - d * e) ^ 2 = a := by linear_combination a * hdet
  obtain ⟨g, hg'⟩ : ∃ g, g = a * b - d ^ 2 := ⟨_, rfl⟩
  obtain ⟨h, hh⟩ : ∃ g, g = a * f - d * e := ⟨_, rfl⟩
  rw [← hg', ← hh] at key
  rw [← hg'] at hg hgg
  rw [← hg', ← hh] at hf1 hf2
  have h1 : 3 * g ^ 2 ≤ 4 * a := by nlinarith [mul_le_mul_of_nonneg_left hgg hg.le]
  have h2 : 3 * a ^ 2 ≤ 4 * g := by nlinarith [mul_le_mul_of_nonneg_left hab ha.le]
  have h3 : a = 1 := by
    by_contra hne
    have h4 : 2 ≤ a := by omega
    have h5 : 3 * a ≤ 2 * g := by nlinarith
    nlinarith
  subst h3
  have h4 : g = 1 := by nlinarith
  have hd0 : d = 0 := by omega
  have hh0 : h = 0 := by omega
  have hb : b = 1 := by rw [hd0, h4] at hg'; linarith
  have hf0 : f = 0 := by rw [hd0, hh0] at hh; linarith
  subst hd0 hb hf0
  intro x y z
  exact ⟨x + e * z, y, z, by linear_combination (z ^ 2) * hdet⟩

/-- Positive ternary forms of determinant one are equivalent to `x² + y² + z²`. -/
theorem rep (A : ℕ) : ∀ (G : ℕ) (a b c d e f : ℤ), a = A → a * b - d ^ 2 = G → 0 < a → 0 < a * b - d ^ 2 →
    a * b * c + 2 * d * e * f - a * f ^ 2 - b * e ^ 2 - c * d ^ 2 = 1 → Rep a b c d e f := by
  induction A using Nat.strong_induction_on with
  | _ A ihA =>
  intro G
  induction G using Nat.strong_induction_on with
  | _ G ihG =>
  intro a b c d e f hA hG ha hg hdet
  -- reduce the coefficient `a f - d e`
  obtain ⟨k, hk1, hk2⟩ := exists_round (a * f - d * e) (a * b - d ^ 2) hg
  suffices h : Rep a b (c + 2 * k * f + k ^ 2 * b) d (e + k * d) (f + k * b) by
    intro x y z
    obtain ⟨u, v, w, h⟩ := h x (y - k * z) z
    exact ⟨u, v, w, by rw [← h]; ring⟩
  have hdet' : a * b * (c + 2 * k * f + k ^ 2 * b) + 2 * d * (e + k * d) * (f + k * b) - a * (f + k * b) ^ 2 -
      b * (e + k * d) ^ 2 - (c + 2 * k * f + k ^ 2 * b) * d ^ 2 = 1 := by linear_combination hdet
  have hk1' : -(a * b - d ^ 2) ≤ 2 * (a * (f + k * b) - d * (e + k * d)) := by linarith
  have hk2' : 2 * (a * (f + k * b) - d * (e + k * d)) ≤ a * b - d ^ 2 := by linarith
  clear hdet hk1 hk2
  revert hdet' hk1' hk2'
  generalize c + 2 * k * f + k ^ 2 * b = c
  generalize e + k * d = e
  generalize f + k * b = f
  intro hdet hk1 hk2
  by_cases hgg : a * b - d ^ 2 ≤ a * c - e ^ 2
  swap
  · have key : (a * b - d ^ 2) * (a * c - e ^ 2) - (a * f - d * e) ^ 2 = a := by linear_combination a * hdet
    have hpos : 0 < a * c - e ^ 2 := by
      by_contra hno
      nlinarith [sq_nonneg (a * f - d * e)]
    have h := ihG (a * c - e ^ 2).toNat (by omega) a c b e d f hA (by omega) ha hpos
      (by linear_combination hdet)
    intro x y z
    obtain ⟨u, v, w, h⟩ := h x z y
    exact ⟨u, v, w, by rw [← h]; ring⟩
  -- reduce the coefficient `d`
  obtain ⟨k, hd1, hd2⟩ := exists_round d a ha
  suffices h : Rep a (b + 2 * k * d + k ^ 2 * a) c (d + k * a) e (f + k * e) by
    intro x y z
    obtain ⟨u, v, w, h⟩ := h (x - k * y) y z
    exact ⟨u, v, w, by rw [← h]; ring⟩
  have e1 : a * (b + 2 * k * d + k ^ 2 * a) - (d + k * a) ^ 2 = a * b - d ^ 2 := by ring
  have e2 : a * (f + k * e) - (d + k * a) * e = a * f - d * e := by ring
  have hdet' : a * (b + 2 * k * d + k ^ 2 * a) * c + 2 * (d + k * a) * e * (f + k * e) - a * (f + k * e) ^ 2 -
      (b + 2 * k * d + k ^ 2 * a) * e ^ 2 - c * (d + k * a) ^ 2 = 1 := by linear_combination hdet
  rw [← e1] at hg hk1 hk2 hgg
  rw [← e2] at hk1 hk2
  suffices main : ∀ b d f : ℤ, 0 < a * b - d ^ 2 → a * b - d ^ 2 ≤ a * c - e ^ 2 → -a ≤ 2 * d → 2 * d ≤ a →
      -(a * b - d ^ 2) ≤ 2 * (a * f - d * e) → 2 * (a * f - d * e) ≤ a * b - d ^ 2 →
      a * b * c + 2 * d * e * f - a * f ^ 2 - b * e ^ 2 - c * d ^ 2 = 1 → Rep a b c d e f from
    main _ _ _ hg hgg hd1 hd2 hk1 hk2 hdet'
  clear hdet hdet' e1 e2 hG hg hgg hd1 hd2 hk1 hk2
  intro b d f hg hgg hd1 hd2 hk1 hk2 hdet
  by_cases hab : a ≤ b
  · exact rep_reduced ha hg hdet hab hd1 hd2 hgg hk1 hk2
  · have hb : 0 < b := by
      by_contra hno
      nlinarith [sq_nonneg d]
    have h := ihA b.toNat (by omega) (b * a - d ^ 2).toNat b a c d f e (by omega)
      (by rw [Int.toNat_of_nonneg (by linarith)]) hb (by linarith) (by linear_combination hdet)
    intro x y z
    obtain ⟨u, v, w, h⟩ := h y x z
    exact ⟨u, v, w, by rw [← h]; ring⟩

end forms

open NumberTheorySymbols in
/-- Numbers of the form `8 k + 3` are sums of three squares. -/
theorem three_squares {n : ℕ} (hn : n % 8 = 3) : ∃ x y z : ℤ, (n : ℤ) = x ^ 2 + y ^ 2 + z ^ 2 := by
  obtain ⟨j, hj⟩ : ∃ j, n = 8 * j + 3 := ⟨n / 8, by omega⟩
  -- a prime number `p = 4 n m + (n - 1) / 2`
  have hcop : Nat.Coprime (4 * j + 1) (4 * n) := by
    refine Nat.Coprime.mul_right ?_ ?_
    · have : Nat.Coprime (4 * j + 1) 2 := (Nat.coprime_two_right).2 ⟨2 * j, by ring⟩
      exact (this.mul_right this : Nat.Coprime _ (2 * 2))
    · rw [hj, show 8 * j + 3 = 1 + (4 * j + 1) * 2 by ring]
      exact (Nat.coprime_add_mul_left_right _ _ _).2 (Nat.coprime_one_right _)
  obtain ⟨p, hp1, hp, hp2⟩ := Nat.forall_exists_prime_gt_and_modEq (4 * n) (by omega) hcop
  obtain ⟨m, hm⟩ : ∃ m, p = 4 * n * m + (4 * j + 1) := by
    have h1 : (4 * j + 1) % (4 * n) = 4 * j + 1 := Nat.mod_eq_of_lt (by omega)
    have h2 : p % (4 * n) = 4 * j + 1 := by rw [← h1]; exact hp2
    exact ⟨p / (4 * n), by rw [← h2]; exact (Nat.div_add_mod _ _).symm⟩
  haveI := Fact.mk hp
  have hp4 : p % 4 = 1 := by
    rw [hm, show 4 * n * m + (4 * j + 1) = 1 + 4 * (n * m + j) by ring, Nat.add_mul_mod_self_left]
  have hpb : 2 * p + 1 = (8 * m + 1) * n := by rw [hm, hj]; ring
  have hbodd : Odd (8 * m + 1) := ⟨4 * m, by ring⟩
  have hpodd : Odd p := Nat.odd_iff.2 (Nat.odd_of_mod_four_eq_one hp4)
  -- `-b` is a square modulo `p`
  have hJ : J((-(8 * m + 1 : ℕ) : ℤ) | p) = 1 := by
    rw [jacobiSym.neg _ hpodd, ZMod.χ₄_nat_one_mod_four hp4, one_mul,
      ← jacobiSym.quadratic_reciprocity_one_mod_four hp4 hbodd]
    have h1 : J((2 : ℤ) * (p : ℤ) | 8 * m + 1) = 1 := by
      have h2 : ((2 : ℤ) * p) % ((8 * m + 1 : ℕ) : ℤ) = (-1) % ((8 * m + 1 : ℕ) : ℤ) := by
        refine (Int.emod_emod_of_dvd _ dvd_rfl).symm.trans ?_
        refine Int.emod_emod_of_dvd _ dvd_rfl |>.trans ?_
        refine Int.ModEq.symm ((Int.modEq_iff_dvd).2 ⟨n, ?_⟩)
        have : (2 * p + 1 : ℤ) = ((8 * m + 1 : ℕ) : ℤ) * n := by exact_mod_cast hpb
        linarith
      rw [jacobiSym.mod_left' h2, jacobiSym.at_neg_one hbodd, ZMod.χ₄_nat_one_mod_four (by omega)]
    rw [jacobiSym.mul_left, jacobiSym.at_two hbodd, ZMod.χ₈_nat_eq_if_mod_eight, if_neg (by omega),
      if_pos (by omega), one_mul] at h1
    exact h1
  obtain ⟨r, hr⟩ := ZMod.isSquare_of_jacobiSym_eq_one hJ
  obtain ⟨x, hx, hx2⟩ : ∃ x : ℤ, (p : ℤ) ∣ x ^ 2 + (8 * m + 1) ∧ x % 2 = 1 := by
    have h1 : (p : ℤ) ∣ (r.val : ℤ) ^ 2 + (8 * m + 1) := by
      rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
      push_cast at hr ⊢
      rw [ZMod.natCast_zmod_val, pow_two, ← hr]; ring
    rcases Int.emod_two_eq_zero_or_one (r.val : ℤ) with h | h
    · refine ⟨r.val + p, ?_, by omega⟩
      rw [show ((r.val : ℤ) + p) ^ 2 + (8 * m + 1) = (r.val : ℤ) ^ 2 + (8 * m + 1) + p * (2 * r.val + p) by ring]
      exact dvd_add h1 (dvd_mul_right _ _)
    · exact ⟨_, h1, h⟩
  obtain ⟨a, ha⟩ : (2 * p : ℤ) ∣ x ^ 2 + (8 * m + 1) := by
    refine IsCoprime.mul_dvd ?_ ?_ hx
    · rw [Int.isCoprime_iff_gcd_eq_one]
      exact (Nat.coprime_two_left).2 hpodd
    · obtain ⟨y, hy⟩ : ∃ y, x = 2 * y + 1 := ⟨x / 2, by omega⟩
      exact ⟨2 * y ^ 2 + 2 * y + 4 * m + 1, by rw [hy]; ring⟩
  have hp0 : (0 : ℤ) < p := by exact_mod_cast hp.pos
  have ha0 : 0 < a := by
    by_contra hno
    nlinarith [sq_nonneg x]
  have hpb' : (2 * p + 1 : ℤ) = (8 * m + 1) * n := by exact_mod_cast hpb
  have hg : a * (2 * p) - x ^ 2 = 8 * m + 1 := by linear_combination -ha
  obtain ⟨u, v, w, h⟩ := rep a.toNat (8 * m + 1) a (2 * p) n x 1 0 (by omega) (by rw [hg]; push_cast; ring) ha0
    (by rw [hg]; positivity) (by linear_combination n * hg - hpb') 0 0 1
  exact ⟨u, v, w, by rw [← h]; ring⟩

/-- Numbers of the form `8 k + 3` are sums of three odd squares. -/
theorem three_odd_squares {n : ℕ} (hn : n % 8 = 3) :
    ∃ x y z : ℕ, n = (2 * x + 1) ^ 2 + (2 * y + 1) ^ 2 + (2 * z + 1) ^ 2 := by
  obtain ⟨x, y, z, h⟩ := three_squares hn
  have hsq (x : ℤ) : (x ^ 2 % 8 = 1 ∧ x % 2 = 1) ∨ x ^ 2 % 8 = 0 ∨ x ^ 2 % 8 = 4 := by
    have h1 : x % 8 = 0 ∨ x % 8 = 1 ∨ x % 8 = 2 ∨ x % 8 = 3 ∨ x % 8 = 4 ∨ x % 8 = 5 ∨ x % 8 = 6 ∨ x % 8 = 7 := by
      omega
    rcases h1 with h | h | h | h | h | h | h | h <;> simp [pow_two, Int.mul_emod, h] <;> omega
  have hodd (x : ℤ) (hx : x % 2 = 1) : ∃ k : ℕ, x ^ 2 = (2 * (k : ℤ) + 1) ^ 2 := by
    refine ⟨x.natAbs / 2, ?_⟩
    rw [← sq_abs x, Int.abs_eq_natAbs]
    congr 1; omega
  have h8 : (x ^ 2 + y ^ 2 + z ^ 2) % 8 = 3 := by rw [← h]; omega
  have hx := hsq x
  have hy := hsq y
  have hz := hsq z
  obtain ⟨a, ha⟩ := hodd x (by omega)
  obtain ⟨b, hb⟩ := hodd y (by omega)
  obtain ⟨c, hc⟩ := hodd z (by omega)
  refine ⟨a, b, c, ?_⟩
  rw [ha, hb, hc] at h
  exact_mod_cast h

/-- The polygonal numbers: `polygonal s k` is the `k`-th `s`-gonal number, see `two_mul_polygonal`. -/
def polygonal (s k : ℕ) : ℕ := (s - 2) * (k * (k - 1) / 2) + k

theorem two_mul_half (k : ℕ) : 2 * (k * (k - 1) / 2) = k * (k - 1) :=
  Nat.mul_div_cancel' (Nat.even_mul_pred_self k).two_dvd

/-- The usual formula `((s - 2) k² - (s - 4) k) / 2`. -/
theorem two_mul_polygonal {s : ℕ} (hs : 2 ≤ s) (k : ℕ) :
    2 * (polygonal s k : ℤ) = ((s : ℤ) - 2) * k ^ 2 - (s - 4) * k := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hs
  have h1 := two_mul_half k
  have h2 : 2 * (((k * (k - 1) / 2 : ℕ)) : ℤ) = k ^ 2 - k := by
    rcases k with _ | k
    · simp
    · rw [Nat.add_sub_cancel] at h1 ⊢
      have : (2 * (((k + 1) * k / 2 : ℕ) : ℤ)) = ((k + 1 : ℕ) : ℤ) * (k : ℤ) := by exact_mod_cast h1
      rw [this]; push_cast; ring
  rw [polygonal, Nat.add_sub_cancel_left, Nat.cast_add, Nat.cast_mul]
  push_cast only [Nat.cast_add, Nat.cast_ofNat]
  linear_combination (m : ℤ) * h2

/-- `b` is the sum and `A` is the sum of the numbers `k (k - 1) / 2` for four numbers `k`. -/
def Four (A b : ℕ) : Prop := ∃ k : Fin 4 → ℕ, ∑ i, k i * (k i - 1) / 2 = A ∧ ∑ i, k i = b

/-- Cauchy's lemma. -/
theorem four_of_odd {A b : ℕ} (hb : Odd b) (h1 : b * b < 4 * b + 8 * A) (h2 : 6 * A + b < b * b + 4) :
    Four A b := by
  obtain ⟨c, rfl⟩ := hb
  have h3 : (8 * A + 4 * (2 * c + 1) - (2 * c + 1) * (2 * c + 1)) % 8 = 3 := by
    have h4 : (2 * c + 1) * (2 * c + 1) = 8 * (c * (c + 1) / 2) + 1 := by
      have := Nat.mul_div_cancel' (Nat.even_mul_succ_self c).two_dvd
      nlinarith
    omega
  obtain ⟨x, y, z, h⟩ := three_odd_squares h3
  have h5 : 8 * (A : ℤ) + 4 * (2 * c + 1) - (2 * c + 1) ^ 2 =
      (2 * x + 1) ^ 2 + (2 * y + 1) ^ 2 + (2 * z + 1) ^ 2 := by
    have : 8 * A + 4 * (2 * c + 1) =
        (2 * x + 1) ^ 2 + (2 * y + 1) ^ 2 + (2 * z + 1) ^ 2 + (2 * c + 1) * (2 * c + 1) := by omega
    have h6 : (8 * A + 4 * (2 * c + 1) : ℤ) =
        (2 * x + 1) ^ 2 + (2 * y + 1) ^ 2 + (2 * z + 1) ^ 2 + (2 * c + 1) * (2 * c + 1) := by exact_mod_cast this
    linarith
  -- the sign of `z` is chosen
  obtain ⟨w, hw, hw4, hwz⟩ : ∃ w : ℤ, w ^ 2 = (2 * z + 1) ^ 2 ∧
      (2 * c + 1 + (2 * x + 1) + (2 * y + 1) + w) % 4 = 0 ∧ (w = 2 * z + 1 ∨ w = -(2 * z + 1)) := by
    by_cases h : ((2 * c + 1 : ℤ) + (2 * x + 1) + (2 * y + 1) + (2 * z + 1)) % 4 = 0
    · exact ⟨2 * z + 1, rfl, h, .inl rfl⟩
    · exact ⟨-(2 * z + 1), by ring, by omega, .inr rfl⟩
  have hbound : (2 * (x : ℤ) + 1) + (2 * y + 1) + (2 * z + 1) < 2 * c + 1 + 4 := by
    have h2' : 6 * (A : ℤ) + (2 * c + 1) < (2 * c + 1) * (2 * c + 1) + 4 := by exact_mod_cast h2
    refine lt_of_pow_lt_pow_left₀ 2 (by positivity) ?_
    nlinarith [sq_nonneg ((x : ℤ) - y), sq_nonneg ((y : ℤ) - z), sq_nonneg ((x : ℤ) - z)]
  obtain ⟨s, hs⟩ : ∃ s : ℕ, 4 * (s : ℤ) = 2 * c + 1 + (2 * x + 1) + (2 * y + 1) + w :=
    ⟨((2 * c + 1 + (2 * x + 1) + (2 * y + 1) + w) / 4).toNat, by omega⟩
  obtain ⟨t, ht⟩ : ∃ s : ℕ, 4 * (s : ℤ) = 2 * c + 1 + (2 * x + 1) - (2 * y + 1) - w :=
    ⟨((2 * c + 1 + (2 * x + 1) - (2 * y + 1) - w) / 4).toNat, by omega⟩
  obtain ⟨u, hu⟩ : ∃ s : ℕ, 4 * (s : ℤ) = 2 * c + 1 - (2 * x + 1) + (2 * y + 1) - w :=
    ⟨((2 * c + 1 - (2 * x + 1) + (2 * y + 1) - w) / 4).toNat, by omega⟩
  obtain ⟨v, hv⟩ : ∃ s : ℕ, 4 * (s : ℤ) = 2 * c + 1 - (2 * x + 1) - (2 * y + 1) + w :=
    ⟨((2 * c + 1 - (2 * x + 1) - (2 * y + 1) + w) / 4).toNat, by omega⟩
  have hsum : s + t + u + v = 2 * c + 1 := by omega
  refine ⟨![s, t, u, v], ?_, by simpa [Fin.sum_univ_four] using hsum⟩
  have hhalf (k : ℕ) : 2 * (((k * (k - 1) / 2 : ℕ)) : ℤ) = k ^ 2 - k := by
    have h1 := two_mul_half k
    rcases k with _ | k
    · simp
    · rw [Nat.add_sub_cancel] at h1 ⊢
      have : (2 * (((k + 1) * k / 2 : ℕ) : ℤ)) = ((k + 1 : ℕ) : ℤ) * (k : ℤ) := by exact_mod_cast h1
      rw [this]; push_cast; ring
  have hsum' : (s : ℤ) + t + u + v = 2 * c + 1 := by exact_mod_cast hsum
  have hsq : (s : ℤ) ^ 2 + t ^ 2 + u ^ 2 + v ^ 2 = 2 * A + (2 * c + 1) := by
    have : 16 * ((s : ℤ) ^ 2 + t ^ 2 + u ^ 2 + v ^ 2) = (4 * s) ^ 2 + (4 * t) ^ 2 + (4 * u) ^ 2 + (4 * v) ^ 2 := by
      ring
    rw [hs, ht, hu, hv] at this
    nlinarith
  have hA : 2 * (((s * (s - 1) / 2 + t * (t - 1) / 2 + u * (u - 1) / 2 + v * (v - 1) / 2 : ℕ)) : ℤ) = 2 * A := by
    push_cast
    have a1 := hhalf s
    have a2 := hhalf t
    have a3 := hhalf u
    have a4 := hhalf v
    push_cast at a1 a2 a3 a4
    linarith
  have : s * (s - 1) / 2 + t * (t - 1) / 2 + u * (u - 1) / 2 + v * (v - 1) / 2 = A := by omega
  simpa [Fin.sum_univ_four] using this

/-- Quadruples for small `A`. -/
def table : List (List (ℕ × ℕ × ℕ × ℕ)) := [
    [(0, 0, 0, 0), (1, 1, 0, 0), (1, 1, 1, 1)],
    [(2, 0, 0, 0), (2, 1, 1, 0), (2, 1, 1, 1)],
    [(2, 2, 0, 0)],
    [(3, 0, 0, 0), (3, 1, 1, 0), (2, 2, 2, 1)],
    [(3, 2, 0, 0), (3, 2, 1, 1), (2, 2, 2, 2)],
    [(3, 2, 2, 0)],
    [(4, 1, 0, 0), (3, 3, 1, 0), (3, 2, 2, 2)],
    [(3, 3, 2, 0), (3, 3, 2, 1)],
    [(4, 2, 2, 0), (3, 3, 2, 2)],
    [(3, 3, 3, 0), (3, 3, 3, 1)],
    [(4, 3, 2, 0), (3, 3, 3, 2)],
    [(5, 2, 1, 1), (4, 3, 2, 2)],
    [(4, 3, 3, 0), (3, 3, 3, 3)],
    [(4, 4, 2, 0), (4, 3, 3, 2)],
    [(5, 3, 2, 1), (4, 4, 2, 2)],
    [(4, 4, 3, 0), (4, 3, 3, 3)],
    [(5, 3, 3, 0), (4, 4, 3, 2)],
    [(5, 4, 2, 1), (5, 3, 3, 2)],
    [(4, 4, 4, 0), (4, 4, 3, 3)],
    [(5, 4, 3, 0), (4, 4, 4, 2)],
    [(5, 5, 1, 1), (5, 4, 3, 2)],
    [(5, 5, 2, 1), (4, 4, 4, 3)],
    [(5, 4, 4, 0), (5, 4, 3, 3)],
    [(5, 5, 3, 0), (5, 4, 4, 2)],
    [(6, 4, 3, 1), (4, 4, 4, 4)],
    [(6, 5, 1, 1), (6, 4, 3, 2)],
    [(5, 5, 4, 0), (5, 5, 3, 3)],
    [(6, 4, 4, 0), (5, 5, 4, 2)],
    [(6, 5, 3, 0), (6, 4, 4, 2)],
    [(7, 4, 2, 2), (5, 5, 4, 3)],
    [(5, 5, 5, 0), (6, 4, 4, 3)],
    [(6, 5, 4, 0), (5, 5, 5, 2)],
    [(7, 5, 2, 1), (6, 5, 4, 2)],
    [(6, 6, 3, 1), (5, 5, 5, 3)],
    [(7, 5, 3, 1), (6, 5, 4, 3)],
    [(6, 5, 5, 0), (6, 5, 5, 1)],
    [(6, 6, 4, 0), (6, 5, 5, 2)],
    [(7, 5, 4, 0), (6, 6, 4, 2)],
    [(7, 6, 2, 2), (6, 5, 5, 3)],
    [(7, 6, 3, 1), (6, 6, 4, 3)],
    [(6, 6, 5, 0), (7, 5, 4, 3)],
    [(7, 5, 5, 0), (6, 6, 5, 2)],
    [(7, 6, 4, 0), (7, 5, 5, 2)],
    [(7, 7, 2, 1), (7, 6, 4, 2)],
    [(7, 7, 2, 2), (7, 5, 5, 3)],
    [(6, 6, 6, 0), (7, 6, 4, 3)],
    [(7, 6, 5, 0), (6, 6, 6, 2)],
    [(9, 5, 2, 1), (8, 6, 3, 2)],
    [(7, 7, 4, 0), (7, 7, 3, 3)],
    [(8, 6, 4, 1), (7, 6, 5, 3)],
    [(9, 5, 3, 2), (8, 5, 4, 4)],
    [(7, 6, 6, 0), (7, 7, 4, 3)],
    [(7, 7, 5, 0), (7, 6, 6, 2)],
    [(8, 6, 5, 0), (7, 7, 5, 2)],
    [(9, 6, 3, 1), (8, 6, 5, 2)],
    [(8, 7, 4, 1), (7, 7, 5, 3)],
    [(9, 5, 5, 1), (8, 6, 5, 3)],
    [(7, 7, 6, 0), (7, 7, 6, 1)],
    [(8, 6, 6, 0), (7, 7, 6, 2)],
    [(8, 7, 5, 0), (8, 6, 6, 2)],
    [(9, 7, 3, 1), (8, 7, 5, 2)],
    [(9, 6, 5, 1), (8, 6, 6, 3)],
    [(8, 8, 4, 1), (8, 7, 5, 3)],
    [(7, 7, 7, 0), (9, 6, 4, 4)],
    [(8, 7, 6, 0), (7, 7, 7, 2)],
    [(10, 5, 5, 1), (8, 7, 6, 2)],
    [(8, 8, 5, 0), (9, 7, 4, 3)],
    [(9, 7, 5, 1), (8, 7, 6, 3)],
    [(9, 8, 3, 2), (8, 8, 4, 4)],
    [(10, 7, 3, 1), (10, 6, 4, 3)],
    [(8, 7, 7, 0), (9, 7, 5, 3)],
    [(8, 8, 6, 0), (8, 7, 7, 2)],
    [(9, 7, 6, 0), (8, 8, 6, 2)],
    [(9, 9, 2, 1), (10, 7, 4, 2), (8, 7, 7, 3)],
    [(9, 8, 5, 1), (8, 8, 6, 3)],
    [(10, 6, 6, 1), (9, 7, 6, 3)],
    [(9, 9, 3, 2), (9, 8, 4, 4)],
    [(8, 8, 7, 0), (9, 8, 5, 3)],
    [(9, 7, 7, 0), (8, 8, 7, 2)],
    [(9, 8, 6, 0), (9, 7, 7, 2)]]

/-- The least value of `b` that is used for `A`. -/
def low (A : ℕ) : ℕ :=
  if A < 7 then [0, 2, 4, 3, 5, 7, 5].getD A 0 else if A < 80 then Nat.sqrt (6 * A) + 2 else Nat.sqrt (6 * A) + 3

theorem table_spec : ∀ A < 80, ∀ i < low (A + 1) + 3 - low A, ∃ q ∈ table.getD A [],
    q.1 * (q.1 - 1) / 2 + q.2.1 * (q.2.1 - 1) / 2 + q.2.2.1 * (q.2.2.1 - 1) / 2 +
      q.2.2.2 * (q.2.2.2 - 1) / 2 = A ∧
      (q.1 + q.2.1 + q.2.2.1 + q.2.2.2 = low A + i ∨ q.1 + q.2.1 + q.2.2.1 + q.2.2.2 + 1 = low A + i) := by
  decide +kernel

theorem exists_four (A x : ℕ) (h1 : low A ≤ x) (h2 : x ≤ low (A + 1) + 2) : ∃ b, Four A b ∧ (b = x ∨ b + 1 = x) := by
  by_cases hA : A < 80
  · obtain ⟨⟨s, t, u, v⟩, -, h3, h4⟩ := table_spec A hA (x - low A) (by omega)
    refine ⟨s + t + u + v, ⟨![s, t, u, v], by simpa [Fin.sum_univ_four] using h3, by simp [Fin.sum_univ_four]⟩, ?_⟩
    simp only at h4
    omega
  · obtain ⟨b, hb, hbx⟩ : ∃ b, Odd b ∧ (b = x ∨ b + 1 = x) := by
      rcases Nat.even_or_odd x with h | h
      · have hx : 1 ≤ x := by rw [low, if_neg (by omega), if_neg hA] at h1; omega
        exact ⟨x - 1, Nat.Even.sub_odd hx h odd_one, by omega⟩
      · exact ⟨x, h, .inl rfl⟩
    refine ⟨b, four_of_odd hb ?_ ?_, hbx⟩
    · rw [low, if_neg (by omega), if_neg (by omega)] at h2
      have h3 := Nat.sqrt_le (6 * (A + 1))
      have h4 : b ≤ Nat.sqrt (6 * (A + 1)) + 5 := by omega
      have h5 : 22 ≤ Nat.sqrt (6 * (A + 1)) := Nat.le_sqrt.2 (by omega)
      nlinarith
    · rw [low, if_neg (by omega), if_neg hA] at h1
      have h3 := Nat.lt_succ_sqrt (6 * A)
      have h4 : Nat.sqrt (6 * A) + 2 ≤ b := by omega
      rw [Nat.succ_eq_add_one] at h3
      nlinarith

/-- **Cauchy's form of the theorem**: for `s ≥ 5` every number is the sum of four `s`-gonal numbers and of at
most `s - 4` ones. -/
theorem cauchy {m : ℕ} (hm : 3 ≤ m) (n : ℕ) :
    ∃ (k : Fin 4 → ℕ) (r : ℕ), r ≤ m - 2 ∧ n = ∑ i, polygonal (m + 2) (k i) + r := by
  classical
  let P : ℕ → Prop := fun A => m * A + low A ≤ n
  have hP0 : P 0 := by simp [P, low]
  obtain ⟨A, hA⟩ : ∃ A, A = Nat.findGreatest P n := ⟨_, rfl⟩
  have h1 : P A := hA ▸ Nat.findGreatest_spec (Nat.zero_le n) hP0
  have h2 : ¬P (A + 1) := by
    intro h
    have h3 : A + 1 ≤ n := by
      have : m * (A + 1) + low (A + 1) ≤ n := h
      nlinarith
    have := Nat.le_findGreatest h3 h
    omega
  simp only [P, not_le] at h1 h2
  rw [mul_add, mul_one] at h2
  obtain ⟨b, ⟨k, hk1, hk2⟩, hb1, hb2⟩ : ∃ b, Four A b ∧ m * A + b ≤ n ∧ n ≤ m * A + b + (m - 2) := by
    by_cases h : n - m * A ≤ low (A + 1) + 2
    · obtain ⟨b, hb, h3⟩ := exists_four A (n - m * A) (by omega) h
      exact ⟨b, hb, by omega, by omega⟩
    · have h3 : low A ≤ low (A + 1) + 2 := by
        by_cases hA : A < 80
        · have : ∀ A < 80, low A ≤ low (A + 1) + 2 := by decide +kernel
          exact this A hA
        · rw [low, low, if_neg (by omega), if_neg hA, if_neg (by omega), if_neg (by omega)]
          have := Nat.sqrt_le_sqrt (by omega : 6 * A ≤ 6 * (A + 1))
          omega
      obtain ⟨b, hb, h3⟩ := exists_four A (low (A + 1) + 2) h3 le_rfl
      exact ⟨b, hb, by omega, by omega⟩
  refine ⟨k, n - (m * A + b), by omega, ?_⟩
  have : ∑ i, polygonal (m + 2) (k i) = m * A + b := by
    simp only [polygonal, Nat.add_sub_cancel]
    rw [Finset.sum_add_distrib, ← Finset.mul_sum, hk1, hk2]
  rw [this]; omega

/-- Q1146791, **Fermat polygonal number theorem**: for `s ≥ 3` every natural number is the sum of `s`
`s`-gonal numbers, where the `k`-th `s`-gonal number is `((s - 2) k² - (s - 4) k) / 2` for `k = 0, 1, 2, …`. -/
theorem fermat_polygonal {s : ℕ} (hs : 3 ≤ s) (n : ℕ) : ∃ k : Fin s → ℕ, n = ∑ i, polygonal s (k i) := by
  obtain rfl | rfl | h5 : s = 3 ∨ s = 4 ∨ 5 ≤ s := by omega
  · obtain ⟨x, y, z, h⟩ := three_odd_squares (n := 8 * n + 3) (by omega)
    have h1 (k : ℕ) : 2 * (polygonal 3 k : ℤ) = k ^ 2 + k := by
      rw [two_mul_polygonal (by norm_num)]; push_cast; ring
    have h2 : (8 * n + 3 : ℤ) = (2 * x + 1) ^ 2 + (2 * y + 1) ^ 2 + (2 * z + 1) ^ 2 := by exact_mod_cast h
    have h3 : (n : ℤ) = polygonal 3 x + polygonal 3 y + polygonal 3 z := by linarith [h1 x, h1 y, h1 z]
    exact ⟨![x, y, z], by simpa [Fin.sum_univ_three] using (by exact_mod_cast h3 :
      n = polygonal 3 x + polygonal 3 y + polygonal 3 z)⟩
  · obtain ⟨a, b, c, d, h⟩ := Nat.sum_four_squares n
    refine ⟨![a, b, c, d], ?_⟩
    have h1 (k : ℕ) : polygonal 4 k = k ^ 2 := by
      have := two_mul_polygonal (s := 4) (by norm_num) k
      have h2 : (polygonal 4 k : ℤ) = k ^ 2 := by push_cast at this; linarith
      exact_mod_cast h2
    simp [Fin.sum_univ_four, h1, h]
  · obtain ⟨m, rfl⟩ : ∃ m, s = m + 2 := ⟨s - 2, by omega⟩
    obtain ⟨k, r, hr, h⟩ := cauchy (m := m) (by omega) n
    obtain ⟨t, rfl⟩ : ∃ t, m = t + 2 := ⟨m - 2, by omega⟩
    have hp0 : polygonal (t + 2 + 2) 0 = 0 := by simp [polygonal]
    have hp1 : polygonal (t + 2 + 2) 1 = 1 := by simp [polygonal]
    let k' : Fin t → ℕ := fun i => if (i : ℕ) < r then 1 else 0
    have hk' : ∑ i, polygonal (t + 2 + 2) (k' i) = r := by
      have h1 (i : Fin t) : polygonal (t + 2 + 2) (k' i) = if (i : ℕ) < r then 1 else 0 := by
        simp only [k']; split_ifs <;> simp [hp0, hp1]
      rw [Finset.sum_congr rfl fun i _ => h1 i, Fin.sum_univ_eq_sum_range (fun i => if i < r then 1 else 0),
        Finset.sum_ite, Finset.sum_const_zero, add_zero, Finset.sum_const, smul_eq_mul, mul_one]
      have : (Finset.range t).filter (· < r) = Finset.range r := by
        ext i; simp only [Finset.mem_filter, Finset.mem_range]; omega
      rw [this, Finset.card_range]
    refine ⟨fun i => Fin.append k' k (Fin.cast (by omega) i), ?_⟩
    have h2 : ∑ i : Fin (t + 4), polygonal (t + 2 + 2) (Fin.append k' k i) = n := by
      rw [Fin.sum_univ_add]
      simp only [Fin.append_left, Fin.append_right]
      rw [hk', h]; ring
    exact h2.symm

end Thousand.Number2Polygonal
