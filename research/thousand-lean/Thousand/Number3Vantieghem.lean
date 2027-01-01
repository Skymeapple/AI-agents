import Mathlib.NumberTheory.Cyclotomic.PrimitiveRoots
import Mathlib.RingTheory.Polynomial.Cyclotomic.Eval
import Mathlib.NumberTheory.ArithmeticFunction.Misc
import Mathlib.RingTheory.RootsOfUnity.Lemmas
import Mathlib.Tactic

/-! # Vantieghem's theorem and the theorem of Thabit ibn Qurra -/

open Polynomial

namespace Thousand.Number3Vantieghem

/-- In a ring with an element `g` that is a root of the `p`-th cyclotomic polynomial. -/
theorem prod_pow_sub_one {R : Type*} [CommRing R] {p : ℕ} (hp : p.Prime) (hp2 : p ≠ 2) (g : R)
    (hg : (cyclotomic p ℤ).eval₂ (Int.castRingHom R) g = 0) :
    ∏ k ∈ Finset.Ico 1 p, (g ^ k - 1) = p := by
  have hirr := cyclotomic.irreducible hp.pos
  haveI : Fact (Irreducible (cyclotomic p ℤ)) := ⟨hirr⟩
  haveI : IsDomain (AdjoinRoot (cyclotomic p ℤ)) := AdjoinRoot.isDomain_of_prime hirr.prime
  have hroot : (cyclotomic p (AdjoinRoot (cyclotomic p ℤ))).IsRoot (AdjoinRoot.root (cyclotomic p ℤ)) := by
    have := AdjoinRoot.eval₂_root (cyclotomic p ℤ)
    rw [IsRoot, ← map_cyclotomic p (AdjoinRoot.of (cyclotomic p ℤ)), eval_map]
    exact this
  have hchar : CharZero (AdjoinRoot (cyclotomic p ℤ)) :=
    charZero_of_injective_ringHom (f := AdjoinRoot.of (cyclotomic p ℤ))
      (AdjoinRoot.of.injective_of_degree_ne_zero (by
        rw [degree_cyclotomic]; exact_mod_cast (Nat.totient_pos.2 hp.pos).ne'))
  haveI : NeZero (p : AdjoinRoot (cyclotomic p ℤ)) := ⟨by exact_mod_cast hp.ne_zero⟩
  have hprim := isRoot_cyclotomic_iff.1 hroot
  obtain ⟨m, rfl⟩ : ∃ m, p = m + 1 := ⟨p - 1, by have := hp.pos; omega⟩
  have h1 := hprim.prod_one_sub_pow_eq_order
  let f := AdjoinRoot.lift (Int.castRingHom R) g hg
  have h2 := congrArg f h1
  rw [map_prod] at h2
  have hm : Even m := by
    rcases hp.eq_two_or_odd' with h | h
    · exact absurd h hp2
    · exact (Nat.odd_add_one.1 h) |> Nat.not_odd_iff_even.1
  rw [Finset.prod_Ico_eq_prod_range]
  have h3 : ∏ k ∈ Finset.range (m + 1 - 1), (g ^ (1 + k) - 1) = ∏ k ∈ Finset.range m, (1 - g ^ (k + 1)) := by
    rw [Nat.add_sub_cancel]
    have : ∀ k ∈ Finset.range m, g ^ (1 + k) - 1 = (-1) * (1 - g ^ (k + 1)) := fun k _ => by
      rw [add_comm]; ring
    rw [Finset.prod_congr rfl this, Finset.prod_mul_distrib, Finset.prod_const, Finset.card_range, hm.neg_one_pow,
      one_mul]
  rw [h3]
  have h4 : ∀ k ∈ Finset.range m, f (1 - AdjoinRoot.root (cyclotomic (m + 1) ℤ) ^ (k + 1)) = 1 - g ^ (k + 1) :=
    fun k _ => by rw [map_sub, map_one, map_pow, AdjoinRoot.lift_root]
  rw [Finset.prod_congr rfl h4] at h2
  rw [h2]; simp

/-- Q2226807, **Vantieghem's theorem**: a natural number `n ≥ 3` is prime if and only if
`∏_{k = 1}^{n - 1} (2 ^ k - 1)` is congruent to `n` modulo `2 ^ n - 1`. (For the prime `2` the congruence
fails, and for `n = 1` it holds.) -/
theorem vantieghem {n : ℕ} (hn : 3 ≤ n) :
    n.Prime ↔ ∏ k ∈ Finset.Ico 1 n, (2 ^ k - 1) ≡ n [MOD 2 ^ n - 1] := by
  constructor
  · intro hp
    rw [← ZMod.natCast_eq_natCast_iff]
    have hcast (k : ℕ) : ((2 ^ k - 1 : ℕ) : ZMod (2 ^ n - 1)) = 2 ^ k - 1 := by
      rw [Nat.cast_sub Nat.one_le_two_pow]; push_cast; rfl
    rw [Nat.cast_prod, Finset.prod_congr rfl fun k _ => hcast k]
    refine prod_pow_sub_one hp (by omega) 2 ?_
    have h1 : (cyclotomic n ℤ).eval 2 = 2 ^ n - 1 := by
      haveI := Fact.mk hp
      have := congrArg (eval (2 : ℤ)) (cyclotomic_prime_mul_X_sub_one ℤ n)
      simpa using this
    have h2 := Polynomial.hom_eval₂ (cyclotomic n ℤ) (RingHom.id ℤ) (Int.castRingHom (ZMod (2 ^ n - 1))) 2
    rw [RingHom.comp_id] at h2
    have h3 : (Int.castRingHom (ZMod (2 ^ n - 1))) 2 = 2 := by simp
    rw [h3] at h2
    rw [← h2]
    change Int.castRingHom _ ((cyclotomic n ℤ).eval 2) = 0
    rw [h1]
    have := hcast n
    rw [ZMod.natCast_self] at this
    simpa using this.symm
  · intro h
    by_contra hnp
    set d := n / n.minFac with hd
    have hpr : n.minFac.Prime := Nat.minFac_prime (by omega)
    have hnd : n.minFac * d = n := Nat.mul_div_cancel' n.minFac_dvd
    have hle : n.minFac ≤ d := Nat.minFac_le_div (by omega) hnp
    have h2 := hpr.two_le
    have hdn : d < n := by nlinarith
    have hdvd : 2 ^ d - 1 ∣ 2 ^ n - 1 := by
      have := Nat.sub_dvd_pow_sub_pow (2 ^ d) 1 n.minFac
      rwa [one_pow, ← pow_mul, mul_comm, hnd] at this
    have h3 : 2 ^ d - 1 ∣ ∏ k ∈ Finset.Ico 1 n, (2 ^ k - 1) :=
      Finset.dvd_prod_of_mem (fun k => 2 ^ k - 1) (Finset.mem_Ico.2 ⟨by omega, hdn⟩)
    have h4 : 2 ^ d - 1 ∣ n := ((h.of_dvd hdvd).dvd_iff dvd_rfl).1 h3
    have h5 := Nat.le_of_dvd (by omega) h4
    have h6 : n ≤ d * d := by rw [← hnd]; exact Nat.mul_le_mul_right d hle
    have h7 : d ≤ 4 := by
      by_contra! h7
      have : ∀ m, 5 ≤ m → m * m + 1 < 2 ^ m := by
        intro m hm
        induction m, hm using Nat.le_induction with
        | base => norm_num
        | succ m hm ih => rw [pow_succ]; nlinarith
      have := this d h7
      omega
    have h8 : n.minFac ≤ 4 := hle.trans h7
    clear_value d
    generalize n.minFac = m at hnd hle h2 h8
    clear h h3 h6 hdvd h5 hpr hnp
    subst hnd
    interval_cases d <;> interval_cases m <;> first | omega | (norm_num at h4)

/-- Two numbers are amicable if they are different and each one is the sum of the proper divisors of the
other one. -/
def Amicable (a b : ℕ) : Prop := a ≠ b ∧ ∑ d ∈ a.properDivisors, d = b ∧ ∑ d ∈ b.properDivisors, d = a

/-- Q965294, **Thabit ibn Qurra's theorem**: if `n > 1` and the three numbers `p = 3 * 2 ^ (n - 1) - 1`,
`q = 3 * 2 ^ n - 1` and `r = 9 * 2 ^ (2 * n - 1) - 1` are prime, then `2 ^ n * p * q` and `2 ^ n * r` are
amicable. -/
theorem thabit {n : ℕ} (hn : 1 < n) (hp : (3 * 2 ^ (n - 1) - 1).Prime) (hq : (3 * 2 ^ n - 1).Prime)
    (hr : (9 * 2 ^ (2 * n - 1) - 1).Prime) :
    Amicable (2 ^ n * (3 * 2 ^ (n - 1) - 1) * (3 * 2 ^ n - 1)) (2 ^ n * (9 * 2 ^ (2 * n - 1) - 1)) := by
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  have hm : 1 ≤ m := by omega
  rw [Nat.add_sub_cancel] at hp ⊢
  have e1 : 2 * (m + 1) - 1 = 2 * m + 1 := by omega
  rw [e1] at hr ⊢
  obtain ⟨t, ht⟩ : ∃ t, 2 ^ m = 2 * t := ⟨2 ^ (m - 1), by rw [← pow_succ']; congr 1; omega⟩
  have ht0 : 0 < t := by have : 0 < 2 ^ m := by positivity
                         omega
  have e2 : 2 ^ (m + 1) = 4 * t := by rw [pow_succ, ht]; ring
  have e3 : 2 ^ (2 * m + 1) = 8 * t * t := by rw [pow_succ, two_mul, pow_add, ht]; ring
  rw [ht] at hp
  rw [e2] at hq
  rw [e3] at hr
  have cop {s : ℕ} (hs : s.Prime) (h2 : s ≠ 2) : Nat.Coprime (2 ^ (m + 1)) s :=
    Nat.Coprime.pow_left _ ((Nat.coprime_primes Nat.prime_two hs).2 (Ne.symm h2))
  have sig2 : ArithmeticFunction.sigma 1 (2 ^ (m + 1)) = 8 * t - 1 := by
    rw [ArithmeticFunction.sigma_one_apply, Nat.divisors_prime_pow Nat.prime_two, Finset.sum_map]
    have := Nat.geomSum_eq (le_refl 2) (m + 1 + 1)
    simp only [Function.Embedding.coeFn_mk]
    rw [this, pow_succ, e2]; omega
  have sigp {s : ℕ} (hs : s.Prime) : ArithmeticFunction.sigma 1 s = s + 1 := by
    rw [ArithmeticFunction.sigma_one_apply, hs.sum_divisors]
  have mult := ArithmeticFunction.isMultiplicative_sigma (k := 1)
  have hpq : 3 * (2 * t) - 1 ≠ 3 * (4 * t) - 1 := by omega
  have s1 : ArithmeticFunction.sigma 1 (2 ^ (m + 1) * (3 * (2 * t) - 1) * (3 * (4 * t) - 1)) =
      (8 * t - 1) * (6 * t) * (12 * t) := by
    rw [mult.map_mul_of_coprime (Nat.Coprime.mul_left (cop hq (by omega)) ((Nat.coprime_primes hp hq).2 hpq)),
      mult.map_mul_of_coprime (cop hp (by omega)), sig2, sigp hp, sigp hq]
    rw [show 3 * (2 * t) - 1 + 1 = 6 * t by omega, show 3 * (4 * t) - 1 + 1 = 12 * t by omega]
  have s2 : ArithmeticFunction.sigma 1 (2 ^ (m + 1) * (9 * (8 * t * t) - 1)) = (8 * t - 1) * (72 * t * t) := by
    have : 0 < t * t := by positivity
    have hT : 9 * (8 * t * t) = 72 * (t * t) := by ring
    rw [mult.map_mul_of_coprime (cop hr (by rw [hT]; omega)), sig2, sigp hr, hT,
      Nat.sub_add_cancel (by omega)]
    ring
  rw [ArithmeticFunction.sigma_one_apply, Nat.sum_divisors_eq_sum_properDivisors_add_self] at s1 s2
  rw [ht, e3]
  rw [e2] at s1 s2 ⊢
  obtain ⟨a, ha⟩ : ∃ a, 3 * (2 * t) = a + 1 := ⟨3 * (2 * t) - 1, by omega⟩
  obtain ⟨b, hb⟩ : ∃ b, 3 * (4 * t) = b + 1 := ⟨3 * (4 * t) - 1, by omega⟩
  obtain ⟨c, hc⟩ : ∃ c, 9 * (8 * t * t) = c + 1 := ⟨9 * (8 * t * t) - 1, by
    have : 0 < 9 * (8 * t * t) := by positivity
    omega⟩
  obtain ⟨d, hd⟩ : ∃ d, 8 * t = d + 1 := ⟨8 * t - 1, by omega⟩
  rw [ha, hb, Nat.add_sub_cancel, Nat.add_sub_cancel, hd, Nat.add_sub_cancel] at s1
  rw [hc, hd, Nat.add_sub_cancel, Nat.add_sub_cancel] at s2
  rw [ha, hb, hc, Nat.add_sub_cancel, Nat.add_sub_cancel, Nat.add_sub_cancel]
  refine ⟨fun h => ?_, ?_, ?_⟩
  · have h1 : a * b = c := Nat.eq_of_mul_eq_mul_left (show 0 < 4 * t by omega) (by rw [← mul_assoc]; exact h)
    zify at *; nlinarith
  · zify at *
    have h1 : (a : ℤ) = 6 * t - 1 := by linarith
    have h2 : (b : ℤ) = 12 * t - 1 := by linarith
    have h3 : (c : ℤ) = 72 * t * t - 1 := by linarith
    have h4 : (d : ℤ) = 8 * t - 1 := by linarith
    rw [h1, h2, h4] at s1; rw [h3]
    linear_combination s1
  · zify at *
    have h1 : (a : ℤ) = 6 * t - 1 := by linarith
    have h2 : (b : ℤ) = 12 * t - 1 := by linarith
    have h3 : (c : ℤ) = 72 * t * t - 1 := by linarith
    have h4 : (d : ℤ) = 8 * t - 1 := by linarith
    rw [h3, h4] at s2; rw [h1, h2]
    linear_combination s2

/-- The smallest example, `220` and `284`. -/
example : Amicable 220 284 := by
  have h := thabit (n := 2) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  norm_num at h; exact h

end Thousand.Number3Vantieghem
