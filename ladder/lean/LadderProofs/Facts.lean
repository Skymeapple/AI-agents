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

/-! Added to settle the 11 survivors of the example run (examples/ladder-run): what the
omega >= 2 case needed. Bounds over the set of prime factors, then the facts they give. -/

/-- distinct numbers >= 2: the product is at most (card + 1) times the product of the (p - 1). -/
theorem prod_le_card_succ_mul (s : Finset ℕ) :
    (∀ x ∈ s, 2 ≤ x) → ∏ x ∈ s, x ≤ (s.card + 1) * ∏ x ∈ s, (x - 1) := by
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
    rw [Finset.card_insert_of_notMem ha, Finset.prod_insert ha, Finset.prod_insert ha]
    obtain ⟨b, rfl⟩ : ∃ b, a = b + 1 := ⟨a - 1, by omega⟩
    have hb : b + 1 - 1 = b := by omega
    rw [hb]
    have ih' := ih hs2
    generalize ∏ x ∈ s, x = R at *
    generalize ∏ x ∈ s, (x - 1) = Q at *
    generalize s.card = c at *
    have h1 : (b + 1) * (c + 1) ≤ (c + 2) * b := by nlinarith
    calc (b + 1) * R ≤ (b + 1) * ((c + 1) * Q) := Nat.mul_le_mul_left _ ih'
      _ = ((b + 1) * (c + 1)) * Q := by ring
      _ ≤ ((c + 2) * b) * Q := Nat.mul_le_mul_right _ h1
      _ = (c + 1 + 1) * (b * Q) := by ring

theorem phi_omega_succ (n : ℕ) : n ≤ (momega n + 1) * mphi n := by
  unfold mphi momega
  have key := Nat.totient_mul_prod_primeFactors n
  have hpos : 0 < ∏ p ∈ n.primeFactors, (p - 1) := by
    apply Finset.prod_pos; intro p hp; have := (Nat.prime_of_mem_primeFactors hp).two_le; omega
  have hle := prod_le_card_succ_mul n.primeFactors (fun p hp => (Nat.prime_of_mem_primeFactors hp).two_le)
  have : n * ∏ p ∈ n.primeFactors, (p - 1) ≤ ((n.primeFactors.card + 1) * Nat.totient n) * ∏ p ∈ n.primeFactors, (p - 1) := by
    calc n * ∏ p ∈ n.primeFactors, (p - 1) = Nat.totient n * ∏ p ∈ n.primeFactors, p := key.symm
      _ ≤ Nat.totient n * ((n.primeFactors.card + 1) * ∏ p ∈ n.primeFactors, (p - 1)) := Nat.mul_le_mul_left _ hle
      _ = _ := by ring
  exact Nat.le_of_mul_le_mul_right this hpos

theorem two_mul_mul_two_pow_le_factorial (k : ℕ) (hk : 5 ≤ k) : 2 * k * 2 ^ k ≤ (k + 1).factorial := by
  induction k, hk using Nat.le_induction with
  | base => decide
  | succ k hk ih =>
    rw [pow_succ, Nat.factorial_succ]
    have : 2 * (k + 1) * (2 ^ k * 2) ≤ 4 * (2 * k * 2 ^ k) := by nlinarith [Nat.zero_le (2 ^ k)]
    nlinarith

theorem mul_two_pow_le_factorial_add (k : ℕ) : k * 2 ^ k ≤ (k + 1).factorial + 2 := by
  rcases Nat.lt_or_ge k 5 with h | h
  · interval_cases k <;> decide
  · have := two_mul_mul_two_pow_le_factorial k h
    nlinarith [Nat.zero_le (k * 2 ^ k)]

theorem rad_mul_omega_pow (n : ℕ) : 2 ^ momega n * momega n ≤ mrad n + 2 := by
  unfold mrad momega
  have := factorial_le_prod n.primeFactors (fun p hp => (Nat.prime_of_mem_primeFactors hp).two_le)
  have := mul_two_pow_le_factorial_add n.primeFactors.card
  rw [mul_comm]; omega

theorem tau_rad (n : ℕ) (h : 1 ≤ n) : mrad n * mtau n ≤ 2 ^ momega n * n := by
  unfold mrad mtau momega
  have hn : n ≠ 0 := by omega
  rw [Nat.card_divisors hn]
  have hprod : ∏ p ∈ n.primeFactors, p ^ n.factorization p = n := Nat.factorization_prod_pow_eq_self hn
  suffices hs : (∏ p ∈ n.primeFactors, p) * ∏ p ∈ n.primeFactors, (n.factorization p + 1)
      ≤ 2 ^ n.primeFactors.card * ∏ p ∈ n.primeFactors, p ^ n.factorization p by rwa [hprod] at hs
  rw [← Finset.prod_const, ← Finset.prod_mul_distrib, ← Finset.prod_mul_distrib]
  apply Finset.prod_le_prod' ; intro p hp
  have hp' := Nat.mem_primeFactors.mp hp
  have he : 0 < n.factorization p := Nat.Prime.factorization_pos_of_dvd hp'.1 hn hp'.2.1
  obtain ⟨j, hj⟩ : ∃ j, n.factorization p = j + 1 := ⟨n.factorization p - 1, by omega⟩
  rw [hj, pow_succ]
  have h2 : 2 ^ j ≤ p ^ j := Nat.pow_le_pow_left hp'.1.two_le j
  have h3 : j + 1 ≤ 2 ^ j := Nat.lt_two_pow_self
  nlinarith [Nat.zero_le p]

theorem squarefree_or_tau (n : ℕ) (h : 1 ≤ n) : mrad n = n ∨ 3 * 2 ^ momega n ≤ 2 * mtau n := by
  have hn : n ≠ 0 := by omega
  by_cases hall : ∀ p ∈ n.primeFactors, n.factorization p = 1
  · left
    unfold mrad
    have hprod : ∏ p ∈ n.primeFactors, p ^ n.factorization p = n := Nat.factorization_prod_pow_eq_self hn
    calc ∏ p ∈ n.primeFactors, p = ∏ p ∈ n.primeFactors, p ^ n.factorization p :=
          Finset.prod_congr rfl (fun p hp => by rw [hall p hp, pow_one])
      _ = n := hprod
  · right
    push_neg at hall
    obtain ⟨q, hq, hne⟩ := hall
    unfold momega mtau
    rw [Nat.card_divisors hn, ← Finset.mul_prod_erase _ _ hq]
    have hq' := Nat.mem_primeFactors.mp hq
    have he : 0 < n.factorization q := Nat.Prime.factorization_pos_of_dvd hq'.1 hn hq'.2.1
    have hrest : 2 ^ (n.primeFactors.erase q).card ≤ ∏ p ∈ n.primeFactors.erase q, (n.factorization p + 1) := by
      rw [← Finset.prod_const]
      apply Finset.prod_le_prod' ; intro p hp
      have hp' := Nat.mem_primeFactors.mp (Finset.mem_of_mem_erase hp)
      have : 0 < n.factorization p := Nat.Prime.factorization_pos_of_dvd hp'.1 hn hp'.2.1
      omega
    have hc : n.primeFactors.card = (n.primeFactors.erase q).card + 1 := by
      rw [Finset.card_erase_of_mem hq]; have := Finset.card_pos.mpr ⟨q, hq⟩; omega
    rw [hc, pow_succ]
    have h3 : 3 ≤ n.factorization q + 1 := by omega
    nlinarith [Nat.mul_le_mul h3 hrest]

theorem four_mul_prod_succ (s : Finset ℕ) (hs : ∀ p ∈ s, p.Prime) :
    3 * 4 ^ s.card ≤ 4 * ∏ p ∈ s, (p + 1) := by
  have big : ∀ t : Finset ℕ, (∀ p ∈ t, 3 ≤ p) → 4 ^ t.card ≤ ∏ p ∈ t, (p + 1) := by
    intro t ht
    rw [← Finset.prod_const]
    apply Finset.prod_le_prod' ; intro p hp; have := ht p hp; omega
  by_cases h2 : 2 ∈ s
  · rw [← Finset.mul_prod_erase _ _ h2]
    have hc : s.card = (s.erase 2).card + 1 := by
      rw [Finset.card_erase_of_mem h2]; have := Finset.card_pos.mpr ⟨2, h2⟩; omega
    have := big (s.erase 2) (fun p hp => by
      have hne := Finset.ne_of_mem_erase hp
      have := (hs p (Finset.mem_of_mem_erase hp)).two_le
      omega)
    rw [hc, pow_succ]; omega
  · have := big s (fun p hp => by
      have := (hs p hp).two_le
      have : p ≠ 2 := fun e => h2 (e ▸ hp)
      omega)
    omega

theorem sigma_rad (n : ℕ) (h : 1 ≤ n) : 3 * n * (2 ^ momega n) ^ 2 ≤ 4 * (mrad n * msigma n) := by
  have hn : n ≠ 0 := by omega
  have key : n * ∏ p ∈ n.primeFactors, (p + 1) ≤ mrad n * msigma n := by
    unfold mrad msigma
    rw [Nat.sum_divisors hn]
    have hprod : ∏ p ∈ n.primeFactors, p ^ n.factorization p = n := Nat.factorization_prod_pow_eq_self hn
    suffices hs : (∏ p ∈ n.primeFactors, p ^ n.factorization p) * ∏ p ∈ n.primeFactors, (p + 1)
        ≤ (∏ p ∈ n.primeFactors, p) * ∏ p ∈ n.primeFactors, ∑ k ∈ Finset.range (n.factorization p + 1), p ^ k by
      rwa [hprod] at hs
    rw [← Finset.prod_mul_distrib, ← Finset.prod_mul_distrib]
    apply Finset.prod_le_prod' ; intro p hp
    have hp' := Nat.mem_primeFactors.mp hp
    have he : 0 < n.factorization p := Nat.Prime.factorization_pos_of_dvd hp'.1 hn hp'.2.1
    obtain ⟨j, hj⟩ : ∃ j, n.factorization p = j + 1 := ⟨n.factorization p - 1, by omega⟩
    rw [hj, Finset.sum_range_succ, Finset.sum_range_succ]
    have : 0 ≤ ∑ x ∈ Finset.range j, p ^ x := Nat.zero_le _
    calc p ^ (j + 1) * (p + 1) = p * (p ^ j + p ^ (j + 1)) := by ring
      _ ≤ p * (∑ x ∈ Finset.range j, p ^ x + p ^ j + p ^ (j + 1)) := Nat.mul_le_mul_left _ (by omega)
  have h4 := four_mul_prod_succ n.primeFactors (fun p hp => Nat.prime_of_mem_primeFactors hp)
  have e : (2 ^ momega n) ^ 2 = 4 ^ n.primeFactors.card := by
    unfold momega; rw [← pow_mul, mul_comm, pow_mul]; norm_num
  rw [e]
  calc 3 * n * 4 ^ n.primeFactors.card = n * (3 * 4 ^ n.primeFactors.card) := by ring
    _ ≤ n * (4 * ∏ p ∈ n.primeFactors, (p + 1)) := Nat.mul_le_mul_left _ h4
    _ = 4 * (n * ∏ p ∈ n.primeFactors, (p + 1)) := by ring
    _ ≤ _ := Nat.mul_le_mul_left _ key


theorem prime_set_shape (s : Finset ℕ) : (∀ p ∈ s, p.Prime) →
    (s.card = 1 → ∃ x, x + 2 ∈ s ∧ ∏ p ∈ s, p = x + 2 ∧ ∏ p ∈ s, (p - 1) = x + 1) ∧
    (s.card = 2 → ∃ x y, y + 3 ∈ s ∧ ∏ p ∈ s, p = (x + 2) * (y + 3) ∧
      ∏ p ∈ s, (p - 1) = (x + 1) * (y + 2)) ∧
    (s.card = 3 → ∃ x y z, z + 5 ∈ s ∧ ∏ p ∈ s, p = (x + 2) * (y + 3) * (z + 5) ∧
      ∏ p ∈ s, (p - 1) = (x + 1) * (y + 2) * (z + 4)) ∧
    (s.card = 4 → ∃ x y z v, v + 7 ∈ s ∧ ∏ p ∈ s, p = (x + 2) * (y + 3) * (z + 5) * (v + 7) ∧
      ∏ p ∈ s, (p - 1) = (x + 1) * (y + 2) * (z + 4) * (v + 6)) ∧
    (5 ≤ s.card → ∏ p ∈ s, p ≤ s.card * ∏ p ∈ s, (p - 1)) := by
  induction s using Finset.induction_on_max with
  | h0 => intro _; simp
  | step a s hlt ih =>
    intro hp
    have ha : a ∉ s := fun hm => lt_irrefl a (hlt a hm)
    have hps : ∀ p ∈ s, p.Prime := fun p h => hp p (by simp [h])
    have hap : a.Prime := hp a (by simp)
    have ha2 := hap.two_le
    obtain ⟨i1, i2, i3, i4, i5⟩ := ih hps
    rw [Finset.card_insert_of_notMem ha, Finset.prod_insert ha, Finset.prod_insert ha]
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · intro hc
      have hs : s = ∅ := Finset.card_eq_zero.mp (by omega)
      subst hs
      obtain ⟨x, rfl⟩ : ∃ x, a = x + 2 := ⟨a - 2, by omega⟩
      exact ⟨x, by simp, by simp, by simp⟩
    · intro hc
      obtain ⟨x, hx, hR, hQ⟩ := i1 (by omega)
      have h1 := hlt _ hx
      obtain ⟨y, rfl⟩ : ∃ y, a = y + 3 := ⟨a - 3, by omega⟩
      refine ⟨x, y, by simp, ?_, ?_⟩
      · rw [hR]; ring
      · rw [hQ]; have : y + 3 - 1 = y + 2 := by omega
        rw [this]; ring
    · intro hc
      obtain ⟨x, y, hy, hR, hQ⟩ := i2 (by omega)
      have h1 := hlt _ hy
      have h4 : a ≠ 4 := by rintro rfl; norm_num at hap
      obtain ⟨z, rfl⟩ : ∃ z, a = z + 5 := ⟨a - 5, by omega⟩
      refine ⟨x, y, z, by simp, ?_, ?_⟩
      · rw [hR]; ring
      · rw [hQ]; have : z + 5 - 1 = z + 4 := by omega
        rw [this]; ring
    · intro hc
      obtain ⟨x, y, z, hz, hR, hQ⟩ := i3 (by omega)
      have h1 := hlt _ hz
      have h6 : a ≠ 6 := by rintro rfl; norm_num at hap
      obtain ⟨v, rfl⟩ : ∃ v, a = v + 7 := ⟨a - 7, by omega⟩
      refine ⟨x, y, z, v, by simp, ?_, ?_⟩
      · rw [hR]; ring
      · rw [hQ]; have : v + 7 - 1 = v + 6 := by omega
        rw [this]; ring
    · intro hc
      rcases Nat.eq_or_lt_of_le (show 4 ≤ s.card by omega) with h4 | h5
      · obtain ⟨x, y, z, v, hv, hR, hQ⟩ := i4 h4.symm
        have h1 := hlt _ hv
        have h8 : a ≠ 8 := by rintro rfl; norm_num at hap
        obtain ⟨u, rfl⟩ : ∃ u, a = u + 9 := ⟨a - 9, by omega⟩
        have e : u + 9 - 1 = u + 8 := by omega
        rw [hR, hQ, e, ← h4]
        have m := Nat.mul_le_mul (Nat.mul_le_mul (Nat.mul_le_mul (Nat.mul_le_mul
          (show 8 * (u + 9) ≤ 9 * (u + 8) by omega) (show x + 2 ≤ 2 * (x + 1) by omega))
          (show 2 * (y + 3) ≤ 3 * (y + 2) by omega)) (show 4 * (z + 5) ≤ 5 * (z + 4) by omega))
          (show 6 * (v + 7) ≤ 7 * (v + 6) by omega)
        have m' : 384 * ((u + 9) * ((x + 2) * (y + 3) * (z + 5) * (v + 7)))
            ≤ 384 * ((4 + 1) * ((u + 8) * ((x + 1) * (y + 2) * (z + 4) * (v + 6)))) := by
          calc 384 * ((u + 9) * ((x + 2) * (y + 3) * (z + 5) * (v + 7)))
              = 8 * (u + 9) * (x + 2) * (2 * (y + 3)) * (4 * (z + 5)) * (6 * (v + 7)) := by ring
            _ ≤ 9 * (u + 8) * (2 * (x + 1)) * (3 * (y + 2)) * (5 * (z + 4)) * (7 * (v + 6)) := m
            _ = 1890 * ((u + 8) * ((x + 1) * (y + 2) * (z + 4) * (v + 6))) := by ring
            _ ≤ 1920 * ((u + 8) * ((x + 1) * (y + 2) * (z + 4) * (v + 6))) :=
                Nat.mul_le_mul_right _ (by norm_num)
            _ = _ := by ring
        exact Nat.le_of_mul_le_mul_left m' (by norm_num)
      · have ih5 := i5 h5
        have hsub : s ⊆ Finset.Icc 2 (a - 1) := by
          intro x hx; have := hlt x hx; have := (hps x hx).two_le; simp; omega
        have hcard : s.card + 2 ≤ a := by
          have := Finset.card_le_card hsub; simp at this; omega
        obtain ⟨b, rfl⟩ : ∃ b, a = b + 1 := ⟨a - 1, by omega⟩
        have hb : b + 1 - 1 = b := by omega
        rw [hb]
        generalize ∏ x ∈ s, x = R at *
        generalize ∏ x ∈ s, (x - 1) = Q at *
        generalize s.card = c at *
        have h1 : (b + 1) * c ≤ (c + 1) * b := by nlinarith
        calc (b + 1) * R ≤ (b + 1) * (c * Q) := Nat.mul_le_mul_left _ ih5
          _ = ((b + 1) * c) * Q := by ring
          _ ≤ ((c + 1) * b) * Q := Nat.mul_le_mul_right _ h1
          _ = (c + 1) * (b * Q) := by ring

/-- nonempty set of primes: 3 prod p + 5 <= 3 card prod (p - 1) + 4 * 2^card. -/
theorem prime_set_rad_phi (s : Finset ℕ) (hs : ∀ p ∈ s, p.Prime) (hne : 1 ≤ s.card) :
    3 * ∏ p ∈ s, p + 5 ≤ 3 * s.card * ∏ p ∈ s, (p - 1) + 4 * 2 ^ s.card := by
  obtain ⟨i1, i2, i3, i4, i5⟩ := prime_set_shape s hs
  have hc : s.card = 1 ∨ s.card = 2 ∨ s.card = 3 ∨ s.card = 4 ∨ 5 ≤ s.card := by omega
  rcases hc with hc | hc | hc | hc | hc
  · obtain ⟨x, -, hR, hQ⟩ := i1 hc
    rw [hR, hQ, hc]; omega
  · obtain ⟨x, y, -, hR, hQ⟩ := i2 hc
    rw [hR, hQ, hc]
    have : (0:ℤ) ≤ (3 * 2 * ((x + 1) * (y + 2)) + 4 * 2 ^ 2 : ℤ) - (3 * ((x + 2) * (y + 3)) + 5) := by
      ring_nf; positivity
    zify; linarith
  · obtain ⟨x, y, z, -, hR, hQ⟩ := i3 hc
    rw [hR, hQ, hc]
    have : (0:ℤ) ≤ (3 * 3 * ((x + 1) * (y + 2) * (z + 4)) + 4 * 2 ^ 3 : ℤ)
        - (3 * ((x + 2) * (y + 3) * (z + 5)) + 5) := by
      ring_nf; positivity
    zify; linarith
  · obtain ⟨x, y, z, v, -, hR, hQ⟩ := i4 hc
    rw [hR, hQ, hc]
    have : (0:ℤ) ≤ (3 * 4 * ((x + 1) * (y + 2) * (z + 4) * (v + 6)) + 4 * 2 ^ 4 : ℤ)
        - (3 * ((x + 2) * (y + 3) * (z + 5) * (v + 7)) + 5) := by
      ring_nf; positivity
    zify; linarith
  · have h := i5 hc
    have : 2 ≤ 2 ^ s.card := by
      calc 2 = 2 ^ 1 := by norm_num
        _ ≤ 2 ^ s.card := Nat.pow_le_pow_right (by norm_num) hne
    nlinarith

/-- nonempty set of primes: 2 * 2^card <= prod (p - 1) + 3 card. -/
theorem prime_set_pow_phi (s : Finset ℕ) (hs : ∀ p ∈ s, p.Prime) (hne : 1 ≤ s.card) :
    2 * 2 ^ s.card ≤ ∏ p ∈ s, (p - 1) + 3 * s.card := by
  obtain ⟨i1, i2, i3, i4, i5⟩ := prime_set_shape s hs
  have hc : s.card = 1 ∨ s.card = 2 ∨ s.card = 3 ∨ s.card = 4 ∨ 5 ≤ s.card := by omega
  rcases hc with hc | hc | hc | hc | hc
  · obtain ⟨x, -, hR, hQ⟩ := i1 hc
    rw [hQ, hc]; omega
  · obtain ⟨x, y, -, hR, hQ⟩ := i2 hc
    rw [hQ, hc]; nlinarith [Nat.zero_le (x * y)]
  · obtain ⟨x, y, z, -, hR, hQ⟩ := i3 hc
    rw [hQ, hc]
    have : (0:ℤ) ≤ (((x + 1) * (y + 2) * (z + 4)) + 3 * 3 : ℤ) - 2 * 2 ^ 3 := by
      ring_nf; positivity
    zify; linarith
  · obtain ⟨x, y, z, v, -, hR, hQ⟩ := i4 hc
    rw [hQ, hc]
    have : (0:ℤ) ≤ (((x + 1) * (y + 2) * (z + 4) * (v + 6)) + 3 * 4 : ℤ) - 2 * 2 ^ 4 := by
      ring_nf; positivity
    zify; linarith
  · have h := i5 hc
    have hf := factorial_le_prod s (fun p hp => (hs p hp).two_le)
    have hk := two_mul_mul_two_pow_le_factorial s.card hc
    have : s.card * (2 * 2 ^ s.card) ≤ s.card * ∏ p ∈ s, (p - 1) := by
      calc s.card * (2 * 2 ^ s.card) = 2 * s.card * 2 ^ s.card := by ring
        _ ≤ _ := le_trans hk (le_trans hf h)
    have := Nat.le_of_mul_le_mul_left this (by omega)
    omega

theorem phi_rad_omega (n : ℕ) (h : 2 ≤ n) :
    2 * 2 ^ momega n * n ≤ mphi n * mrad n + 3 * momega n * n := by
  have hw := omega_pos n h
  unfold mphi mrad momega at *
  have key := Nat.totient_mul_prod_primeFactors n
  have hs := prime_set_pow_phi n.primeFactors (fun p hp => Nat.prime_of_mem_primeFactors hp) hw
  rw [key]
  calc 2 * 2 ^ n.primeFactors.card * n = n * (2 * 2 ^ n.primeFactors.card) := by ring
    _ ≤ n * (∏ p ∈ n.primeFactors, (p - 1) + 3 * n.primeFactors.card) := Nat.mul_le_mul_left _ hs
    _ = _ := by ring

theorem rad_phi_omega (n : ℕ) (h : 2 ≤ n) :
    3 * mrad n + 5 ≤ 3 * momega n * mphi n + 4 * 2 ^ momega n := by
  have hw := omega_pos n h
  have hr := rad_le n (by omega)
  unfold mphi mrad momega at *
  have key := Nat.totient_mul_prod_primeFactors n
  have hs := prime_set_rad_phi n.primeFactors (fun p hp => Nat.prime_of_mem_primeFactors hp) hw
  have hRpos : 0 < ∏ p ∈ n.primeFactors, p :=
    Finset.prod_pos (fun p hp => (Nat.prime_of_mem_primeFactors hp).pos)
  have hQ : ∏ p ∈ n.primeFactors, (p - 1) ≤ Nat.totient n := by
    have : (∏ p ∈ n.primeFactors, (p - 1)) * ∏ p ∈ n.primeFactors, p ≤ Nat.totient n * ∏ p ∈ n.primeFactors, p := by
      rw [key, mul_comm]; exact Nat.mul_le_mul_right _ hr
    exact Nat.le_of_mul_le_mul_right this hRpos
  calc 3 * ∏ p ∈ n.primeFactors, p + 5 ≤ _ := hs
    _ ≤ _ := by
      have := Nat.mul_le_mul_left (3 * n.primeFactors.card) hQ
      omega

/-! Survivors of the example run that `nlinarith` over the facts does not reach, proved by
hand from the facts above. Stated exactly as the pipeline states a candidate (over the
integers). The other eight survivors follow from the facts by the automatic prover. -/

/-- for all n >= 2: 4 * rad >= rad + 2 * 2**omega * omega + 2 -/
theorem survivor_530dfddc7073 (n : ℕ) (hn : 2 ≤ n) : ((4 : Int) * ((mrad n : Nat) : Int)) ≥ ((((mrad n : Nat) : Int) + (((2 : Int) * ((2 : Int) ^ (momega n))) * ((momega n : Nat) : Int))) + (2 : Int)) := by
  have h2 : 2 ≤ n := by omega
  have f1 := rad_mul_omega_pow n
  have f2 := rad_pow_omega n
  have f3 := pow_omega_le_rad n
  rcases omega_cases n h2 with hw | hw
  · rw [hw] at f3 ⊢
    zify at f3
    push_cast
    nlinarith
  · have f4 : 2 ^ 2 ≤ 2 ^ momega n := Nat.pow_le_pow_right (by norm_num) hw
    zify at f1 f2 f4
    nlinarith

/-- for all n >= 2: 3 * n * tau + 2**omega * rad + 1 >= 4 * phi * 2**omega + 9 -/
theorem survivor_80cb31ec6956 (n : ℕ) (hn : 2 ≤ n) : (((((3 : Int) * (n : Int)) * ((mtau n : Nat) : Int)) + (((2 : Int) ^ (momega n)) * ((mrad n : Nat) : Int))) + (1 : Int)) ≥ ((((4 : Int) * ((mphi n : Nat) : Int)) * ((2 : Int) ^ (momega n))) + (9 : Int)) := by
  have h2 : 2 ≤ n := by omega
  have f1 := pow_omega_le_tau n (by omega)
  have f2 := phi_lt n h2
  have f3 := omega_lt_pow n
  have f4 := omega_pos n h2
  have f5 := pow_omega_le_rad n
  have key : 2 ^ momega n * mrad n + 3 * n * mtau n ≥ 4 * n * 2 ^ momega n := by
    rcases squarefree_or_tau n (by omega) with hs | hs
    · rw [hs]; nlinarith [Nat.mul_le_mul_left n f1]
    · nlinarith [Nat.mul_le_mul_left n hs, Nat.zero_le (2 ^ momega n * mrad n)]
  have g : 2 * (mphi n + 1) ≤ 2 ^ momega n * n := Nat.mul_le_mul (by omega) f2
  have g2 : 2 ^ momega n * (mphi n + 1) ≤ 2 ^ momega n * n := Nat.mul_le_mul_left _ f2
  have g3 : 2 * 1 ≤ 2 ^ momega n * 1 := by omega
  zify at key g2 g3
  nlinarith

/-- for all n >= 2: rad * sigma + rad >= phi * 2**omega + 3 * n * omega -/
theorem survivor_502f9c8d3c5b (n : ℕ) (hn : 2 ≤ n) : ((((mrad n : Nat) : Int) * ((msigma n : Nat) : Int)) + ((mrad n : Nat) : Int)) ≥ ((((mphi n : Nat) : Int) * ((2 : Int) ^ (momega n))) + (((3 : Int) * (n : Int)) * ((momega n : Nat) : Int))) := by
  have h2 : 2 ≤ n := by omega
  rcases omega_cases n h2 with hw | hw
  · obtain ⟨p, hp2, -, hrad, hphi, hsig, -, -, -⟩ := prime_power_facts n h2 hw
    rw [hw, hrad]
    have hP2 : (2 : ℤ) ≤ (p : ℤ) := by exact_mod_cast hp2
    have hN : (0 : ℤ) ≤ (n : ℤ) := by positivity
    generalize ((mphi n : ℕ) : ℤ) = F at *
    generalize ((msigma n : ℕ) : ℤ) = S at *
    generalize (p : ℤ) = P at *
    generalize (n : ℤ) = N at *
    simp only [pow_one, Nat.cast_one, mul_one]
    rcases eq_or_lt_of_le hP2 with h | h
    · subst h; linarith
    · have h3 : (3 : ℤ) ≤ P := by omega
      have e : P * (P - 1) * (P * S + P - 2 * F - 3 * N)
          = N * (P - 2) * (P ^ 2 - 3 * P + 1) + P ^ 2 * (P - 2) := by
        linear_combination (P ^ 2) * hsig - 2 * (P - 1) * hphi
      have r : 0 ≤ N * (P - 2) * (P ^ 2 - 3 * P + 1) + P ^ 2 * (P - 2) := by
        have h4 : 0 ≤ P ^ 2 - 3 * P + 1 := by nlinarith
        have h5 := mul_nonneg (mul_nonneg hN (by linarith : (0 : ℤ) ≤ P - 2)) h4
        have h6 := mul_nonneg (sq_nonneg P) (by linarith : (0 : ℤ) ≤ P - 2)
        linarith
      have hpos : 0 < P * (P - 1) := by nlinarith
      rw [← e] at r
      have := nonneg_of_mul_nonneg_right r hpos
      linarith
  · have f1 := sigma_rad n (by omega)
    have f2 := omega_two_mul n
    have f3 := phi_le n
    have f4 : 2 ^ 2 ≤ 2 ^ momega n := Nat.pow_le_pow_right (by norm_num) hw
    have h1 : 4 * 2 ^ momega n + 12 * momega n ≤ 3 * (2 ^ momega n) ^ 2 := by nlinarith
    have h3 : n * (4 * 2 ^ momega n + 12 * momega n) ≤ n * (3 * (2 ^ momega n) ^ 2) := Nat.mul_le_mul_left _ h1
    have h4 : mphi n * 2 ^ momega n ≤ n * 2 ^ momega n := Nat.mul_le_mul_right _ f3
    have h5 := Nat.zero_le (mrad n)
    zify at f1 h3 h4 h5
    nlinarith

end Ladder
