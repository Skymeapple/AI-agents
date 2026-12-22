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

/-! Added to explain survivors of the first Mathlib run; see the catalogue. -/

theorem two_mul_le_two_pow (k : ℕ) : 2 * k ≤ 2 ^ k := by
  induction k with
  | zero => simp
  | succ k ih =>
    rcases Nat.eq_zero_or_pos k with rfl | hk
    · simp
    · have : 2 ≤ 2 ^ k := by
        calc 2 = 2 ^ 1 := by norm_num
          _ ≤ 2 ^ k := Nat.pow_le_pow_right (by norm_num) hk
      rw [pow_succ]; omega

theorem omega_two_mul (n : ℕ) : 2 * momega n ≤ 2 ^ momega n := two_mul_le_two_pow _

/-- (a - 1) products: for a nonempty set of numbers >= 2, prod (p - 1) + 1 <= prod p. -/
theorem prod_sub_one_add_one_le (s : Finset ℕ) (hs : s.Nonempty) (h2 : ∀ p ∈ s, 2 ≤ p) :
    ∏ p ∈ s, (p - 1) + 1 ≤ ∏ p ∈ s, p := by
  induction hs using Finset.Nonempty.cons_induction with
  | singleton a => simp; have := h2 a (by simp); omega
  | cons a s ha hs ih =>
    rw [Finset.prod_cons, Finset.prod_cons]
    have ha2 := h2 a (by simp)
    have ih' := ih (fun p hp => h2 p (by simp [hp]))
    obtain ⟨b, rfl⟩ : ∃ b, a = b + 2 := ⟨a - 2, by omega⟩
    have : b + 2 - 1 = b + 1 := by omega
    rw [this]
    have key : ∀ P Q : ℕ, P + 1 ≤ Q → (b + 1) * P + 1 ≤ (b + 2) * Q := by
      intro P Q hPQ; nlinarith
    exact key _ _ ih'

theorem phi_rad (n : ℕ) (h : 2 ≤ n) : mphi n * mrad n + n ≤ n * mrad n := by
  unfold mphi mrad
  have key := Nat.totient_mul_prod_primeFactors n
  have hne : n.primeFactors.Nonempty := Nat.nonempty_primeFactors.mpr (by omega)
  have hp := prod_sub_one_add_one_le n.primeFactors hne (fun p hp => (Nat.prime_of_mem_primeFactors hp).two_le)
  rw [key]; nlinarith

/-- s distinct numbers >= 2 have product at least (card s + 1)!. -/
theorem factorial_le_prod (s : Finset ℕ) : (∀ x ∈ s, 2 ≤ x) → (s.card + 1).factorial ≤ ∏ x ∈ s, x := by
  induction s using Finset.induction_on_max with
  | h0 => intro _; simp
  | step a s hlt ih =>
    intro h2
    have ha : a ∉ s := fun hm => lt_irrefl a (hlt a hm)
    have hs2 : ∀ x ∈ s, 2 ≤ x := fun x hx => h2 x (by simp [hx])
    have ha2 : 2 ≤ a := h2 a (by simp)
    have hsub : s ⊆ Finset.Icc 2 (a - 1) := by
      intro x hx; have := hlt x hx; have := hs2 x hx; simp; omega
    have hcard : s.card + 2 ≤ a := by
      have := Finset.card_le_card hsub; simp at this; omega
    rw [Finset.card_insert_of_notMem ha, Finset.prod_insert ha, Nat.factorial_succ]
    exact Nat.mul_le_mul (by omega) (ih hs2)

theorem two_pow_le_factorial_add (k : ℕ) : 2 ^ (k + 1) ≤ (k + 1).factorial + 2 := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [pow_succ, Nat.factorial_succ]
    have : 1 ≤ (k + 1).factorial := Nat.one_le_iff_ne_zero.mpr (Nat.factorial_ne_zero _)
    rcases Nat.eq_zero_or_pos k with rfl | hk
    · simp [Nat.factorial]
    · have : 2 ≤ (k + 1).factorial := by
        calc 2 = (1 + 1).factorial := by rfl
          _ ≤ (k + 1).factorial := Nat.factorial_le (by omega)
      nlinarith

theorem rad_pow_omega (n : ℕ) : 2 * 2 ^ momega n ≤ mrad n + 2 := by
  unfold mrad momega
  have := factorial_le_prod n.primeFactors (fun p hp => (Nat.prime_of_mem_primeFactors hp).two_le)
  have := two_pow_le_factorial_add n.primeFactors.card
  rw [pow_succ] at this; omega

theorem sigma_le_half (n : ℕ) (h : 1 ≤ n) : 2 * msigma n ≤ n * mtau n + n := by
  unfold msigma mtau
  rw [Nat.sum_divisors_eq_sum_properDivisors_add_self]
  have hc : n.divisors.card = n.properDivisors.card + 1 := by
    rw [← Nat.cons_self_properDivisors (by omega), Finset.card_cons]
  have : 2 * ∑ i ∈ n.properDivisors, i ≤ n.properDivisors.card * n := by
    rw [Finset.mul_sum, ← smul_eq_mul, ← Finset.sum_const]
    apply Finset.sum_le_sum; intro d hd
    obtain ⟨hdvd, hlt⟩ := Nat.mem_properDivisors.mp hd
    obtain ⟨k, rfl⟩ := hdvd
    have : 2 ≤ k := by
      rcases k with _ | _ | k <;> simp_all
    nlinarith
  rw [hc]; nlinarith

/-! Case split on omega: prime powers have explicit values. -/

theorem mul_le_pow_of_two_le (p k : ℕ) (hp : 2 ≤ p) (hk : 1 ≤ k) : p * k ≤ p ^ k := by
  induction k with
  | zero => omega
  | succ k ih =>
    rcases Nat.eq_zero_or_pos k with rfl | hk0
    · simp
    · have := ih hk0
      have hpk : p ≤ p ^ k := Nat.le_self_pow (by omega) p
      rw [pow_succ]; nlinarith

/-- When omega(n) = 1, n = p^k and the five functions are explicit in p. -/
theorem prime_power_facts (n : ℕ) (h2 : 2 ≤ n) (h : momega n = 1) :
    ∃ p : ℕ, 2 ≤ p ∧ p ≤ n ∧ mrad n = p ∧
      ((mphi n : ℤ) * p = (n : ℤ) * (p - 1)) ∧
      ((msigma n : ℤ) * (p - 1) = (p : ℤ) * n - 1) ∧
      p * mtau n ≤ n + p ∧ 2 ≤ mtau n ∧
      ((mtau n = 2 ∧ n = p) ∨ (3 ≤ mtau n ∧ p * p ≤ n)) := by
  unfold momega at h
  obtain ⟨p, hpf⟩ := Finset.card_eq_one.mp h
  have hpmem : p ∈ n.primeFactors := by rw [hpf]; simp
  have hp : p.Prime := Nat.prime_of_mem_primeFactors hpmem
  have hn0 : n ≠ 0 := by omega
  set k := n.primeFactorsList.length with hkdef
  have hn : n = p ^ k := by
    apply Nat.eq_prime_pow_of_unique_prime_dvd hn0
    intro d hd hdn
    have : d ∈ n.primeFactors := Nat.mem_primeFactors.mpr ⟨hd, hdn, hn0⟩
    rw [hpf] at this; simpa using this
  have hk : 1 ≤ k := by
    rcases Nat.eq_zero_or_pos k with h0 | h0
    · rw [h0] at hn; simp at hn; omega
    · exact h0
  clear_value k
  have hp2 := hp.two_le
  refine ⟨p, hp2, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [hn]; calc p = p ^ 1 := by simp
      _ ≤ p ^ k := Nat.pow_le_pow_right (by omega) hk
  · unfold mrad; rw [hpf]; simp
  · unfold mphi; rw [hn, Nat.totient_prime_pow hp (by omega)]
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
    push_cast [Nat.cast_sub (show 1 ≤ p by omega)]; ring
  · unfold msigma; rw [hn, Nat.sum_divisors_prime_pow hp]
    push_cast
    have := geom_sum_mul (p : ℤ) (k + 1)
    rw [this]; ring
  · unfold mtau; rw [hn, Nat.divisors_prime_pow hp, Finset.card_map, Finset.card_range]
    have := mul_le_pow_of_two_le p k hp2 hk; rw [← hn] at this; nlinarith
  · unfold mtau; rw [hn, Nat.divisors_prime_pow hp, Finset.card_map, Finset.card_range]; omega
  · have ht : mtau n = k + 1 := by
      unfold mtau; rw [hn, Nat.divisors_prime_pow hp, Finset.card_map, Finset.card_range]
    rw [ht]
    rcases Nat.lt_or_ge k 2 with hk2 | hk2
    · left; have : k = 1 := by omega
      subst this; simp at hn; exact ⟨rfl, hn⟩
    · right; refine ⟨by omega, ?_⟩
      rw [hn, ← pow_two]; exact Nat.pow_le_pow_right (by omega) hk2

theorem omega_cases (n : ℕ) (h2 : 2 ≤ n) : momega n = 1 ∨ 2 ≤ momega n := by
  have := omega_pos n h2; omega

end Ladder
