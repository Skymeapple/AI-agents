import Mathlib.NumberTheory.Multiplicity
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic

/-! # Sophie Germain's theorem on the first case of Fermat's equation -/

open Finset

namespace Thousand.NumberSophieGermain

/-- The cofactor of `x + y` in `x ^ p + y ^ p` for odd `p`. -/
def cof {R : Type*} [CommRing R] (p : ℕ) (x y : R) : R := ∑ i ∈ range p, x ^ i * (-y) ^ (p - 1 - i)

theorem cof_mul {R : Type*} [CommRing R] {p : ℕ} (hodd : Odd p) (x y : R) :
    (x + y) * cof p x y = x ^ p + y ^ p := by
  have h := (Commute.all x (-y)).geom_sum₂_mul p
  rw [hodd.neg_pow, sub_neg_eq_add, sub_neg_eq_add] at h
  rw [cof, mul_comm, h]

theorem cof_of_add_eq_zero {R : Type*} [CommRing R] {p : ℕ} (hodd : Odd p) {x y : R}
    (h : x + y = 0) : cof p x y = p * y ^ (p - 1) := by
  have hx : x = -y := eq_neg_of_add_eq_zero_left h
  have h1 : ∀ i ∈ range p, x ^ i * (-y) ^ (p - 1 - i) = y ^ (p - 1) := by
    intro i hi
    rw [mem_range] at hi
    have : Even (p - 1) := by obtain ⟨k, rfl⟩ := hodd; simp
    rw [hx, ← pow_add, show i + (p - 1 - i) = p - 1 by omega, this.neg_pow]
  rw [cof, sum_congr rfl h1]; simp

theorem cof_map {R S : Type*} [CommRing R] [CommRing S] (f : R →+* S) (p : ℕ) (x y : R) :
    f (cof p x y) = cof p (f x) (f y) := by simp [cof]

theorem cof_dvd {p : ℕ} (hodd : Odd p) (x y : ℤ) : x + y ∣ cof p x y - p * y ^ (p - 1) := by
  rw [← Ideal.mem_span_singleton, ← Ideal.Quotient.eq_zero_iff_mem, map_sub, sub_eq_zero, cof_map,
    cof_of_add_eq_zero hodd]
  · simp
  · rw [← map_add, Ideal.Quotient.eq_zero_iff_mem]; exact Ideal.mem_span_singleton_self _

/-- If `p ∤ z` then `x + y` and the cofactor are both `p`-th powers. -/
theorem factors {p : ℕ} (hp : p.Prime) (hodd : Odd p) {x y z : ℤ} (hc : IsCoprime x y)
    (h : x ^ p + y ^ p + z ^ p = 0) (hz : ¬ (p : ℤ) ∣ z) :
    (∃ a, x + y = a ^ p) ∧ ∃ t, cof p x y = t ^ p := by
  have hp' : Prime (p : ℤ) := Nat.prime_iff_prime_int.1 hp
  have h1 : (x + y) * cof p x y = (-z) ^ p := by
    rw [cof_mul hodd, hodd.neg_pow]; linear_combination h
  have h2 : ¬ (p : ℤ) ∣ x + y := fun hd => hz <| by
    have := hp'.dvd_of_dvd_pow (h1 ▸ Dvd.dvd.mul_right hd _)
    simpa using this
  have h3 : IsCoprime (x + y) (cof p x y) := by
    obtain ⟨c, hc'⟩ := cof_dvd hodd x y
    have h4 : cof p x y = p * y ^ (p - 1) + (x + y) * c := by linear_combination hc'
    rw [h4]
    refine IsCoprime.add_mul_left_right (IsCoprime.mul_right ?_ (IsCoprime.pow_right ?_)) c
    · exact ((Prime.coprime_iff_not_dvd hp').2 h2).symm
    · simpa using hc.add_mul_right_left 1
  exact ⟨Int.eq_pow_of_mul_eq_pow_odd_left h3 hodd h1, Int.eq_pow_of_mul_eq_pow_odd_right h3 hodd h1⟩

/-- If `p` divides `z` in a coprime solution, then `p ^ 2` does. -/
theorem sq_dvd {p : ℕ} (hp : p.Prime) (hodd : Odd p) {x y z : ℤ} (hxy : IsCoprime x y)
    (hyz : IsCoprime y z) (hzx : IsCoprime z x)
    (h : x ^ p + y ^ p + z ^ p = 0) (hz : (p : ℤ) ∣ z) : (p : ℤ) ^ 2 ∣ z := by
  have : Fact p.Prime := ⟨hp⟩
  have hp' : Prime (p : ℤ) := Nat.prime_iff_prime_int.1 hp
  have hp3 : 3 ≤ p := by have := hp.two_le; obtain ⟨k, rfl⟩ := hodd; omega
  have hx : ¬ (p : ℤ) ∣ x := fun hd => hp'.not_unit (hzx.isUnit_of_dvd' hz hd)
  have hy : ¬ (p : ℤ) ∣ y := fun hd => hp'.not_unit (hyz.isUnit_of_dvd' hd hz)
  have fermat (u : ℤ) : ((u : ZMod p)) ^ p = u := ZMod.pow_card _
  have hxyp : (p : ℤ) ∣ x + y := by
    rw [← ZMod.intCast_zmod_eq_zero_iff_dvd] at hz ⊢
    have := congrArg (Int.cast : ℤ → ZMod p) h
    push_cast at this
    rw [fermat, fermat, fermat, hz, add_zero] at this
    exact_mod_cast this
  have h2 : (p : ℤ) ^ 2 ∣ x + y := by
    have h3 := Int.emultiplicity_pow_add_pow hp hodd hxyp hx hodd
    have h4 : (p : ℤ) ^ 3 ∣ x ^ p + y ^ p := by
      have : x ^ p + y ^ p = -z ^ p := by linear_combination h
      rw [this, dvd_neg]
      exact (pow_dvd_pow _ hp3).trans (pow_dvd_pow_of_dvd hz p)
    rw [pow_dvd_iff_le_emultiplicity] at h4 ⊢
    rw [h3] at h4
    have h5 : emultiplicity (p : ℕ) p = 1 := by
      have := (Nat.finiteMultiplicity_iff.2 ⟨hp.ne_one, hp.pos⟩ : FiniteMultiplicity p p)
      simpa using this.emultiplicity_self
    rw [h5] at h4
    have h6 : ((2 : ℕ) : ℕ∞) + 1 ≤ emultiplicity (p : ℤ) (x + y) + 1 := by exact_mod_cast h4
    exact (ENat.add_le_add_iff_right (by simp)).1 h6
  obtain ⟨⟨a, ha⟩, -⟩ := factors hp hodd hyz (by linear_combination h) hx
  obtain ⟨⟨b, hb⟩, -⟩ := factors hp hodd hzx (by linear_combination h) hy
  have h5 : a ^ p + b ^ p = (x + y) + 2 * z := by rw [← ha, ← hb]; ring
  have h6 : (p : ℤ) ∣ a - (-b) := by
    have h7 : (p : ℤ) ∣ a ^ p + b ^ p := by
      rw [h5]; exact dvd_add hxyp (hz.mul_left 2)
    rw [← ZMod.intCast_zmod_eq_zero_iff_dvd] at h7 ⊢
    push_cast at h7 ⊢
    rw [fermat, fermat] at h7
    rw [sub_neg_eq_add, h7]
  have h8 := dvd_sub_pow_of_dvd_sub (R := ℤ) (p := p) h6 1
  rw [pow_one, hodd.neg_pow, sub_neg_eq_add, h5] at h8
  have h9 : (p : ℤ) ^ 2 ∣ 2 * z := (dvd_add_right h2).1 h8
  refine IsCoprime.dvd_of_dvd_mul_left (IsCoprime.pow_left ?_) h9
  have : Nat.Coprime p 2 := (Nat.coprime_primes hp Nat.prime_two).2 (by omega)
  exact_mod_cast Nat.isCoprime_iff_coprime.2 this

/-- The argument at the auxiliary prime: `q ∣ x` is impossible when `p ∤ x y z`. -/
theorem aux {p q : ℕ} (hp : p.Prime) (hodd : Odd p) [Fact q.Prime]
    (h1 : ∀ u v w : ZMod q, u ^ p + v ^ p + w ^ p = 0 → u = 0 ∨ v = 0 ∨ w = 0)
    (h2 : ∀ u : ZMod q, u ^ p ≠ p) {x y z : ℤ} (hxy : IsCoprime x y)
    (hyz : IsCoprime y z) (hzx : IsCoprime z x) (h : x ^ p + y ^ p + z ^ p = 0)
    (hx : ¬ (p : ℤ) ∣ x) (hy : ¬ (p : ℤ) ∣ y) (hz : ¬ (p : ℤ) ∣ z) (hqx : (x : ZMod q) = 0) :
    False := by
  have cop {u v : ℤ} (huv : IsCoprime u v) (hu : (u : ZMod q) = 0) (hv : (v : ZMod q) = 0) :
      False := by
    obtain ⟨s, t, hst⟩ := huv
    have := congrArg (Int.cast : ℤ → ZMod q) hst
    push_cast at this
    rw [hu, hv] at this
    simp at this
  have hp0 : p ≠ 0 := hp.ne_zero
  obtain ⟨⟨a, ha⟩, ⟨α, hα⟩⟩ := factors hp hodd hyz (by linear_combination h) hx
  obtain ⟨⟨b, hb⟩, ⟨γ, hγ⟩⟩ := factors hp hodd hzx (by linear_combination h) hy
  obtain ⟨⟨c, hc⟩, -⟩ := factors hp hodd hxy h hz
  have ha' := congrArg (Int.cast : ℤ → ZMod q) ha
  have hb' := congrArg (Int.cast : ℤ → ZMod q) hb
  have hc' := congrArg (Int.cast : ℤ → ZMod q) hc
  push_cast at ha' hb' hc'
  rw [hqx] at hb' hc'
  have hab : (a : ZMod q) = 0 := by
    rcases h1 (-a) b c (by rw [hodd.neg_pow, ← ha', ← hb', ← hc']; ring) with h3 | h3 | h3
    · simpa using h3
    · rw [h3, zero_pow hp0, add_zero] at hb'; exact (cop hzx hb' hqx).elim
    · rw [h3, zero_pow hp0, zero_add] at hc'; exact (cop hxy hqx hc').elim
  rw [hab, zero_pow hp0] at ha'
  have hα' := congrArg (Int.castRingHom (ZMod q)) hα
  have hγ' := congrArg (Int.castRingHom (ZMod q)) hγ
  rw [cof_map] at hα' hγ'
  simp only [eq_intCast, Int.cast_pow] at hα' hγ'
  rw [cof_of_add_eq_zero hodd ha'] at hα'
  have hz0 : (z : ZMod q) ≠ 0 := fun h => cop hzx h hqx
  have hzz : cof p (z : ZMod q) x = z ^ (p - 1) := by
    have := cof_mul hodd (z : ZMod q) x
    rw [hqx, zero_pow hp0, add_zero, add_zero, ← pow_sub_one_mul hp0, mul_comm] at this
    rw [hqx]
    exact mul_right_cancel₀ hz0 this
  rw [hzz] at hγ'
  rw [hγ'] at hα'
  have hγ0 : (γ : ZMod q) ≠ 0 := by
    rintro h; rw [h, zero_pow hp0] at hγ'
    exact hz0 (eq_zero_of_pow_eq_zero hγ')
  refine h2 (α / γ) ?_
  rw [div_pow, ← hα', mul_div_assoc, div_self (pow_ne_zero _ hγ0), mul_one]

/-- Q3527162, **Sophie Germain's theorem**: let `p` be an odd prime for which there is an auxiliary prime
`q` such that no two nonzero `p`-th powers modulo `q` differ by one, and `p` is not a `p`-th power
modulo `q`. Then in every integer solution of `x ^ p + y ^ p = z ^ p` one of `x`, `y`, `z` is divisible
by `p ^ 2`. -/
theorem sophie_germain {p q : ℕ} (hp : p.Prime) (hp2 : p ≠ 2) (hq : q.Prime)
    (h1 : ∀ u v : ZMod q, u ≠ 0 → v ≠ 0 → u ^ p ≠ v ^ p + 1)
    (h2 : ∀ u : ZMod q, u ^ p ≠ p) {x y z : ℤ} (h : x ^ p + y ^ p = z ^ p) :
    (p : ℤ) ^ 2 ∣ x ∨ (p : ℤ) ^ 2 ∣ y ∨ (p : ℤ) ^ 2 ∣ z := by
  have : Fact q.Prime := ⟨hq⟩
  have hodd : Odd p := hp.odd_of_ne_two hp2
  have h1' : ∀ u v w : ZMod q, u ^ p + v ^ p + w ^ p = 0 → u = 0 ∨ v = 0 ∨ w = 0 := by
    intro u v w huvw
    by_contra hne
    push Not at hne
    obtain ⟨hu, hv, hw⟩ := hne
    refine h1 (-w / v) (u / v) (div_ne_zero (neg_ne_zero.2 hw) hv) (div_ne_zero hu hv) ?_
    have : v ^ p ≠ 0 := pow_ne_zero _ hv
    rw [div_pow, div_pow, hodd.neg_pow]
    field_simp
    linear_combination -huvw
  have core {x y z : ℤ} (hxy : IsCoprime x y) (hyz : IsCoprime y z) (hzx : IsCoprime z x)
      (h : x ^ p + y ^ p + z ^ p = 0) :
      (p : ℤ) ^ 2 ∣ x ∨ (p : ℤ) ^ 2 ∣ y ∨ (p : ℤ) ^ 2 ∣ z := by
    by_cases hx : (p : ℤ) ∣ x
    · exact Or.inl (sq_dvd hp hodd hyz hzx hxy (by linear_combination h) hx)
    by_cases hy : (p : ℤ) ∣ y
    · exact Or.inr (Or.inl (sq_dvd hp hodd hzx hxy hyz (by linear_combination h) hy))
    by_cases hz : (p : ℤ) ∣ z
    · exact Or.inr (Or.inr (sq_dvd hp hodd hxy hyz hzx h hz))
    exfalso
    rcases h1' x y z (by exact_mod_cast congrArg (Int.cast : ℤ → ZMod q) h) with h3 | h3 | h3
    · exact aux hp hodd h1' h2 hxy hyz hzx h hx hy hz h3
    · exact aux hp hodd h1' h2 hyz hzx hxy (by linear_combination h) hy hz hx h3
    · exact aux hp hodd h1' h2 hzx hxy hyz (by linear_combination h) hz hx hy h3
  by_cases hxy0 : x = 0 ∧ y = 0
  · left; rw [hxy0.1]; exact dvd_zero _
  obtain ⟨d, x', y', hd, hc, rfl, rfl⟩ : ∃ d x' y' : ℤ, d ≠ 0 ∧ IsCoprime x' y' ∧
      x = d * x' ∧ y = d * y' := by
    have hg : 0 < Int.gcd x y := Int.gcd_pos_iff.2 (by tauto)
    obtain ⟨x', y', hco, hx, hy⟩ := Int.exists_gcd_one hg
    exact ⟨Int.gcd x y, x', y', by exact_mod_cast hg.ne', Int.isCoprime_iff_gcd_eq_one.2 hco,
      by rw [mul_comm]; exact hx, by rw [mul_comm]; exact hy⟩
  obtain ⟨z', rfl⟩ : d ∣ z := by
    rw [← Int.pow_dvd_pow_iff hp.ne_zero, ← h, mul_pow, mul_pow, ← mul_add]
    exact dvd_mul_right _ _
  have h3 : x' ^ p + y' ^ p = z' ^ p := by
    have : d ^ p * (x' ^ p + y' ^ p) = d ^ p * z' ^ p := by
      rw [← mul_pow, ← h]; ring
    exact mul_left_cancel₀ (pow_ne_zero _ hd) this
  have hyz : IsCoprime y' (-z') := by
    rw [IsCoprime.neg_right_iff, ← IsCoprime.pow_right_iff hp.pos, ← h3]
    have : IsCoprime y' (x' ^ p) := hc.symm.pow_right
    have h4 : x' ^ p + y' ^ p = x' ^ p + y' * y' ^ (p - 1) := by rw [mul_pow_sub_one hp.ne_zero]
    rw [h4]; exact this.add_mul_left_right _
  have hzx : IsCoprime (-z') x' := by
    rw [IsCoprime.neg_left_iff, ← IsCoprime.pow_left_iff hp.pos, ← h3]
    have : IsCoprime (y' ^ p) x' := hc.symm.pow_left
    have h4 : x' ^ p + y' ^ p = y' ^ p + x' * x' ^ (p - 1) := by
      rw [mul_pow_sub_one hp.ne_zero]; ring
    rw [h4]; exact this.add_mul_left_left _
  rcases core hc hyz hzx (by rw [hodd.neg_pow]; linear_combination h3) with h4 | h4 | h4
  · exact Or.inl (h4.mul_left _)
  · exact Or.inr (Or.inl (h4.mul_left _))
  · exact Or.inr (Or.inr ((dvd_neg.1 h4).mul_left _))

/-- Q3527162, **Sophie Germain's theorem**, first case of Fermat's last theorem for Sophie Germain
primes: if `p` is an odd prime and `2 p + 1` is prime, then `x ^ p + y ^ p = z ^ p` implies that one of
`x`, `y`, `z` is divisible by `p`, even by `p ^ 2`. -/
theorem sophie_germain_prime {p : ℕ} (hp : p.Prime) (hp2 : p ≠ 2) (hq : (2 * p + 1).Prime)
    {x y z : ℤ} (h : x ^ p + y ^ p = z ^ p) :
    (p : ℤ) ^ 2 ∣ x ∨ (p : ℤ) ^ 2 ∣ y ∨ (p : ℤ) ^ 2 ∣ z := by
  have : Fact (2 * p + 1).Prime := ⟨hq⟩
  have hp3 : 3 ≤ p := by have := hp.two_le; omega
  have hpow (u : ZMod (2 * p + 1)) (hu : u ≠ 0) : u ^ p = 1 ∨ u ^ p = -1 := by
    have := ZMod.pow_card_sub_one_eq_one hu
    have h2 : u ^ p * u ^ p = 1 := by rw [← pow_add, ← two_mul]; exact this
    exact mul_self_eq_one_iff.1 h2
  have hnz (m : ℕ) (h0 : 0 < m) (hm : m < 2 * p + 1) : (m : ZMod (2 * p + 1)) ≠ 0 := by
    rw [Ne, ZMod.natCast_eq_zero_iff]; exact Nat.not_dvd_of_pos_of_lt h0 hm
  refine sophie_germain hp hp2 hq ?_ ?_ h
  · intro u v hu hv huv
    have n1 := hnz 1 (by omega) (by omega)
    have n3 := hnz 3 (by omega) (by omega)
    push_cast at n1 n3
    rcases hpow u hu with h1 | h1 <;> rcases hpow v hv with h2 | h2 <;> rw [h1, h2] at huv
    · exact n1 (by linear_combination -huv)
    · exact n1 (by linear_combination huv)
    · exact n3 (by linear_combination -huv)
    · exact n1 (by linear_combination -huv)
  · intro u hu
    by_cases hu0 : u = 0
    · rw [hu0, zero_pow hp.ne_zero] at hu
      exact hnz p hp.pos (by omega) hu.symm
    · rcases hpow u hu0 with h1 | h1 <;> rw [h1] at hu
      · refine hnz (p - 1) (by omega) (by omega) ?_
        rw [Nat.cast_sub hp.one_le, ← hu]; simp
      · refine hnz (p + 1) (by omega) (by omega) ?_
        push_cast; rw [← hu]; ring

end Thousand.NumberSophieGermain
