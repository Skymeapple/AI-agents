import Mathlib.Algebra.Order.Floor.Semifield
import Mathlib.Analysis.Real.OfDigits
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic

/-! # Midy's theorem on the period of a fraction with prime denominator

The digits are those of `Real.digits`: the `i`-th digit of `x` in base `b` is `⌊x b ^ (i + 1)⌋ mod b`. -/

open Finset

namespace Thousand.NumberMidy

variable {a b p : ℕ} [NeZero b]

/-- Long division: the next digit is the quotient of `b` times the remainder by `p`. -/
theorem digits_eq (hp : 0 < p) (i : ℕ) :
    ((Real.digits (a / p) b i : Fin b) : ℕ) = b * (a * b ^ i % p) / p := by
  have hb : 0 < b := NeZero.pos b
  have h1 : ((a : ℝ) / p) * b ^ (i + 1) = ((a * b ^ (i + 1) : ℕ) : ℝ) / (p : ℕ) := by
    push_cast; ring
  rw [Real.digits, h1, Nat.floor_div_eq_div, Fin.val_ofNat]
  have h2 : a * b ^ (i + 1) = p * (b * (a * b ^ i / p)) + b * (a * b ^ i % p) := by
    have := Nat.div_add_mod (a * b ^ i) p
    calc a * b ^ (i + 1) = b * (a * b ^ i) := by ring
      _ = b * (p * (a * b ^ i / p) + a * b ^ i % p) := by rw [this]
      _ = _ := by ring
  rw [h2, Nat.mul_add_div hp, Nat.mul_add_mod, Nat.mod_eq_of_lt]
  rw [Nat.div_lt_iff_lt_mul hp]
  exact Nat.mul_lt_mul_of_pos_left (Nat.mod_lt _ hp) hb

theorem digit_mul_add (hp : 0 < p) (i : ℕ) :
    ((Real.digits (a / p) b i : Fin b) : ℕ) * p + a * b ^ (i + 1) % p = b * (a * b ^ i % p) := by
  rw [digits_eq hp]
  have h : a * b ^ (i + 1) % p = b * (a * b ^ i % p) % p := by
    rw [Nat.mul_mod b, Nat.mod_mod, ← Nat.mul_mod]; congr 1; ring
  rw [h, mul_comm _ p, Nat.div_add_mod]

theorem digits_shift (hp : 0 < p) (i j : ℕ) :
    Real.digits (((a * b ^ i % p : ℕ) : ℝ) / p) b j = Real.digits (a / p) b (j + i) := by
  apply Fin.ext
  rw [digits_eq hp, digits_eq hp]
  congr 2
  rw [Nat.mod_mul_mod, mul_assoc, ← pow_add, add_comm i]

/-- `m` is a period of the digits of `a / p` iff `b ^ m ≡ 1 (mod p)`. -/
theorem periodic_iff (hp : p.Prime) (hb : 1 < b) (ha : 0 < a) (hap : a < p) (m : ℕ) :
    (∀ i, Real.digits (a / p) b (i + m) = Real.digits (a / p) b i) ↔ (b : ZMod p) ^ m = 1 := by
  have : Fact p.Prime := ⟨hp⟩
  have hp0 := hp.pos
  have ha0 : (a : ZMod p) ≠ 0 := by
    rw [Ne, ZMod.natCast_eq_zero_iff]; exact Nat.not_dvd_of_pos_of_lt ha hap
  constructor
  · intro h
    have hx (r : ℕ) (hr : r < p) : ((r : ℝ) / p) ∈ Set.Ico (0 : ℝ) 1 :=
      ⟨by positivity, by rw [div_lt_one (by positivity)]; exact_mod_cast hr⟩
    have h1 : ((a * b ^ m % p : ℕ) : ℝ) / p = a / p := by
      rw [← Real.ofDigits_digits hb (hx _ (Nat.mod_lt _ hp0)), ← Real.ofDigits_digits hb (hx a hap)]
      congr 1
      funext j
      rw [digits_shift hp0, h]
    have h2 : a * b ^ m % p = a := by
      have : (p : ℝ) ≠ 0 := by positivity
      field_simp at h1
      exact_mod_cast h1
    have h3 : (a : ZMod p) * b ^ m = a * 1 := by
      have := congrArg (Nat.cast : ℕ → ZMod p) h2
      rw [ZMod.natCast_mod] at this
      push_cast at this
      rw [this, mul_one]
    exact mul_left_cancel₀ ha0 h3
  · intro h i
    apply Fin.ext
    rw [digits_eq hp0, digits_eq hp0]
    congr 2
    rw [← Nat.ModEq, ← ZMod.natCast_eq_natCast_iff]
    push_cast
    rw [pow_add, h, mul_one]

/-- Q856158, **Midy's theorem**: let `a / p` be a proper fraction with prime denominator, whose digits
`d 0, d 1, …` in base `b` are periodic with least period `2 n`. Then the digits in the two halves of the
period add up to `b - 1`, and the numbers `d 0 … d (n - 1)` and `d n … d (2 n - 1)` formed by the two
halves add up to `b ^ n - 1`. -/
theorem midy (hp : p.Prime) (hb : 1 < b) (ha : 0 < a) (hap : a < p) {n : ℕ} (hn : 0 < n)
    (d : ℕ → ℕ) (hd : ∀ i, d i = (Real.digits (a / p) b i : Fin b))
    (hper : ∀ i, d (i + 2 * n) = d i)
    (hmin : ∀ m, 0 < m → (∀ i, d (i + m) = d i) → 2 * n ≤ m) :
    (∀ i, d i + d (i + n) = b - 1) ∧
      ∑ i ∈ range n, d i * b ^ (n - 1 - i) + ∑ i ∈ range n, d (n + i) * b ^ (n - 1 - i) =
        b ^ n - 1 := by
  have : Fact p.Prime := ⟨hp⟩
  have hp0 := hp.pos
  have hd' (m : ℕ) : (∀ i, d (i + m) = d i) ↔ (b : ZMod p) ^ m = 1 := by
    rw [← periodic_iff hp hb ha hap]
    simp only [hd, Fin.val_inj]
  have h1 := (hd' _).1 hper
  have h2 : (b : ZMod p) ^ n ≠ 1 := fun h => by
    have := hmin n hn ((hd' n).2 h); omega
  have h3 : (b : ZMod p) ^ n = -1 := by
    rw [mul_comm, pow_mul] at h1
    rw [pow_two] at h1
    exact (mul_self_eq_one_iff.1 h1).resolve_left h2
  have hr (i : ℕ) : a * b ^ i % p + a * b ^ (i + n) % p = p := by
    have h4 : p ∣ a * b ^ i % p + a * b ^ (i + n) % p := by
      rw [← ZMod.natCast_eq_zero_iff]
      push_cast [ZMod.natCast_mod]
      rw [pow_add, h3]; ring
    have h5 : 0 < a * b ^ i % p := by
      rw [Nat.pos_iff_ne_zero, Ne, ← Nat.dvd_iff_mod_eq_zero, ← ZMod.natCast_eq_zero_iff]
      push_cast
      refine mul_ne_zero ?_ (pow_ne_zero _ ?_)
      · rw [Ne, ZMod.natCast_eq_zero_iff]; exact Nat.not_dvd_of_pos_of_lt ha hap
      · intro h; rw [h, zero_pow hn.ne'] at h3
        exact one_ne_zero (neg_eq_zero.1 h3.symm)
    have h6 := Nat.mod_lt (a * b ^ i) hp0
    have h7 := Nat.mod_lt (a * b ^ (i + n)) hp0
    obtain ⟨c, hc⟩ := h4
    have : 0 < c := by by_contra h; have : c = 0 := by omega
                       subst this; omega
    have : c < 2 := by by_contra h
                       have := Nat.mul_le_mul_left p (show 2 ≤ c by omega); omega
    have : c = 1 := by omega
    rw [hc, this, mul_one]
  have hdig (i : ℕ) : d i + d (i + n) + 1 = b := by
    have e1 := digit_mul_add (a := a) (b := b) hp0 i
    have e2 := digit_mul_add (a := a) (b := b) hp0 (i + n)
    rw [← hd] at e1 e2
    have e3 := hr i
    have e4 := hr (i + 1)
    rw [show i + 1 + n = i + n + 1 by ring] at e4
    refine Nat.eq_of_mul_eq_mul_right hp0 ?_
    calc (d i + d (i + n) + 1) * p = d i * p + d (i + n) * p + p := by ring
      _ = b * (a * b ^ i % p + a * b ^ (i + n) % p) := by rw [mul_add]; omega
      _ = b * p := by rw [e3]
  refine ⟨fun i => by have := hdig i; omega, ?_⟩
  rw [← sum_add_distrib]
  have h8 : ∀ m : ℕ, ∑ i ∈ range m, (b - 1) * b ^ (m - 1 - i) = b ^ m - 1 := by
    intro m
    rw [← mul_sum, sum_range_reflect (fun i => b ^ i) m]
    exact Nat.geomSum_eq hb m ▸ Nat.mul_div_cancel' (Nat.sub_one_dvd_pow_sub_one b m)
  rw [← h8 n]
  refine sum_congr rfl fun i _ => ?_
  rw [← add_mul, add_comm n i]
  have := hdig i
  congr 1
  omega

end Thousand.NumberMidy
