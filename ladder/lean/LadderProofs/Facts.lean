import Mathlib

/-! Arithmetic functions as ladder names them, and the known facts the general
prover may use. Every fact is proved here; nothing is assumed. -/

namespace Ladder
open Finset

def mtau (n : ℕ) : ℕ := n.divisors.card
def msigma (n : ℕ) : ℕ := ∑ d ∈ n.divisors, d
def mphi (n : ℕ) : ℕ := Nat.totient n
def momega (n : ℕ) : ℕ := n.primeFactors.card
def mrad (n : ℕ) : ℕ := ∏ p ∈ n.primeFactors, p

theorem tau_pos (n : ℕ) (h : 1 ≤ n) : 1 ≤ mtau n := by
  unfold mtau; exact Finset.card_pos.mpr ⟨1, Nat.one_mem_divisors.mpr (by omega)⟩

theorem tau_le (n : ℕ) : mtau n ≤ n := Nat.card_divisors_le_self n

theorem tau_two (n : ℕ) (h : 2 ≤ n) : 2 ≤ mtau n := by
  unfold mtau
  have : ({1, n} : Finset ℕ) ⊆ n.divisors := by
    intro d hd; simp at hd; rcases hd with rfl | rfl <;> simp <;> omega
  calc 2 = ({1, n} : Finset ℕ).card := by rw [Finset.card_pair]; omega
    _ ≤ _ := Finset.card_le_card this

theorem sigma_ge (n : ℕ) (h : 1 ≤ n) : n + mtau n ≤ msigma n + 1 := by
  unfold msigma mtau
  rw [Nat.sum_divisors_eq_sum_properDivisors_add_self]
  have hc : n.divisors.card = n.properDivisors.card + 1 := by
    rw [← Nat.cons_self_properDivisors (by omega), Finset.card_cons]
  have : n.properDivisors.card ≤ ∑ i ∈ n.properDivisors, i := by
    rw [Finset.card_eq_sum_ones]; apply Finset.sum_le_sum; intro i hi
    exact Nat.pos_of_mem_properDivisors hi
  omega

theorem sigma_le (n : ℕ) : msigma n ≤ n * mtau n := by
  unfold msigma mtau
  calc ∑ d ∈ n.divisors, d ≤ ∑ _d ∈ n.divisors, n := Finset.sum_le_sum (fun d hd => Nat.divisor_le hd)
    _ = n * n.divisors.card := by rw [Finset.sum_const, smul_eq_mul, mul_comm]

theorem phi_pos (n : ℕ) (h : 1 ≤ n) : 1 ≤ mphi n := Nat.totient_pos.mpr (by omega)

theorem phi_lt (n : ℕ) (h : 2 ≤ n) : mphi n + 1 ≤ n := Nat.totient_lt n (by omega)

theorem phi_le (n : ℕ) : mphi n ≤ n := Nat.totient_le n

theorem omega_pos (n : ℕ) (h : 2 ≤ n) : 1 ≤ momega n := by
  unfold momega; exact Finset.card_pos.mpr (Nat.nonempty_primeFactors.mpr (by omega))

theorem omega_lt_pow (n : ℕ) : momega n + 1 ≤ 2 ^ momega n := Nat.lt_two_pow_self

theorem pow_omega_le_rad (n : ℕ) : 2 ^ momega n ≤ mrad n := by
  unfold momega mrad
  calc 2 ^ n.primeFactors.card = ∏ _p ∈ n.primeFactors, 2 := by rw [Finset.prod_const]
    _ ≤ ∏ p ∈ n.primeFactors, p :=
      Finset.prod_le_prod' (fun p hp => (Nat.prime_of_mem_primeFactors hp).two_le)

theorem rad_le (n : ℕ) (h : 1 ≤ n) : mrad n ≤ n :=
  Nat.le_of_dvd (by omega) (Nat.prod_primeFactors_dvd n)

theorem pow_omega_le_tau (n : ℕ) (h : 1 ≤ n) : 2 ^ momega n ≤ mtau n := by
  unfold momega mtau
  rw [Nat.card_divisors (by omega)]
  calc 2 ^ n.primeFactors.card = ∏ _p ∈ n.primeFactors, 2 := by rw [Finset.prod_const]
    _ ≤ ∏ p ∈ n.primeFactors, (n.factorization p + 1) := by
      apply Finset.prod_le_prod' ; intro p hp
      have := (Nat.mem_primeFactors.mp hp)
      have : 0 < n.factorization p := Nat.Prime.factorization_pos_of_dvd this.1 (by omega) this.2.1
      omega

theorem phi_pow_omega (n : ℕ) (h : 1 ≤ n) : n ≤ mphi n * 2 ^ momega n := by
  unfold mphi momega
  have key := Nat.totient_mul_prod_primeFactors n
  have hpos : 0 < ∏ p ∈ n.primeFactors, (p - 1) := by
    apply Finset.prod_pos; intro p hp; have := (Nat.prime_of_mem_primeFactors hp).two_le; omega
  have hle : ∏ p ∈ n.primeFactors, p ≤ 2 ^ n.primeFactors.card * ∏ p ∈ n.primeFactors, (p - 1) := by
    rw [← Finset.prod_const, ← Finset.prod_mul_distrib]
    apply Finset.prod_le_prod' ; intro p hp; have := (Nat.prime_of_mem_primeFactors hp).two_le; omega
  have : n * ∏ p ∈ n.primeFactors, (p - 1) ≤ (Nat.totient n * 2 ^ n.primeFactors.card) * ∏ p ∈ n.primeFactors, (p - 1) := by
    calc n * ∏ p ∈ n.primeFactors, (p - 1) = Nat.totient n * ∏ p ∈ n.primeFactors, p := key.symm
      _ ≤ Nat.totient n * (2 ^ n.primeFactors.card * ∏ p ∈ n.primeFactors, (p - 1)) := Nat.mul_le_mul_left _ hle
      _ = _ := by ring
  exact Nat.le_of_mul_le_mul_right this hpos

end Ladder
