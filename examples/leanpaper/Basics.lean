/-!
# Three small results about natural numbers and logic

Core Lean 4 only; no Mathlib.
-/

/-- The sum of the first `n` natural numbers. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

/-- Gauss's formula, stated without division. -/
theorem sumTo_formula (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    unfold sumTo
    rw [Nat.mul_add, ih]
    rw [← Nat.add_mul, Nat.mul_comm]

/-- Conjunction is commutative. -/
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  obtain ⟨hp, hq⟩ := h
  constructor
  · exact hq
  · exact hp

/-- Every natural number is below some even number. -/
theorem exists_even_above (n : Nat) : ∃ m, n ≤ m ∧ m % 2 = 0 := by
  exists 2 * n
  constructor
  · omega
  · omega
