import ABCChain.Statement

/-!
# Elementary facts about `radical`
-/

namespace ABCChain

theorem radical_eq_prod (n : ℕ) : radical n = ∏ p ∈ n.primeFactors, p := rfl

theorem radical_pos (n : ℕ) : 0 < radical n :=
  Finset.prod_pos fun _ hp => (Nat.prime_of_mem_primeFactors hp).pos

theorem one_le_radical (n : ℕ) : 1 ≤ radical n := radical_pos n

theorem radical_dvd_self (n : ℕ) : radical n ∣ n := Nat.prod_primeFactors_dvd n

theorem radical_le_self {n : ℕ} (hn : n ≠ 0) : radical n ≤ n :=
  Nat.le_of_dvd (Nat.pos_of_ne_zero hn) (radical_dvd_self n)

theorem radical_pow (n : ℕ) {k : ℕ} (hk : k ≠ 0) : radical (n ^ k) = radical n := by
  simp [radical, Nat.primeFactors_pow _ hk]

theorem radical_mul_le {a b : ℕ} (ha : a ≠ 0) (hb : b ≠ 0) :
    radical (a * b) ≤ radical a * radical b := by
  rw [radical, Nat.primeFactors_mul ha hb, radical, radical]
  have h := Finset.prod_union_inter (s₁ := a.primeFactors) (s₂ := b.primeFactors) (f := id)
  have h1 : 1 ≤ ∏ p ∈ a.primeFactors ∩ b.primeFactors, id p :=
    Finset.prod_pos fun p hp =>
      (Nat.prime_of_mem_primeFactors (Finset.mem_inter.mp hp).1).pos
  calc (a.primeFactors ∪ b.primeFactors).prod id
      ≤ (a.primeFactors ∪ b.primeFactors).prod id *
          ∏ p ∈ a.primeFactors ∩ b.primeFactors, id p := Nat.le_mul_of_pos_right _ h1
    _ = _ := h

theorem radical_prime_pow {p k : ℕ} (hp : p.Prime) (hk : k ≠ 0) : radical (p ^ k) = p := by
  rw [radical_pow _ hk, radical, hp.primeFactors, Finset.prod_singleton, id]

end ABCChain
