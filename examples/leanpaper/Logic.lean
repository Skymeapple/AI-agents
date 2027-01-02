/-!
# Propositional and predicate logic, step by step

Small results chosen to exercise the common proof moves: introducing
hypotheses, case analysis, intermediate claims, witnesses and term proofs.
-/

/-- Implication is transitive. -/
theorem imp_trans (p q r : Prop) : (p → q) → (q → r) → p → r := by
  intro hpq hqr hp
  apply hqr
  apply hpq
  exact hp

/-- Disjunction is commutative. -/
theorem or_swap (p q : Prop) (h : p ∨ q) : q ∨ p := by
  cases h with
  | inl hp =>
    right
    exact hp
  | inr hq =>
    left
    exact hq

/-- From a contradiction, anything follows. -/
theorem absurd_elim (p q : Prop) (hp : p) (hnp : ¬p) : q := by
  exfalso
  exact hnp hp

/-- Modus ponens under a conjunction, via an intermediate claim. -/
theorem and_imp_elim (p q r : Prop) (h : p ∧ (p → q) ∧ (q → r)) : r := by
  obtain ⟨hp, hpq, hqr⟩ := h
  have hq : q := hpq hp
  have hr : r := by
    apply hqr
    exact hq
  exact hr

/-- A universal statement gives an existential one over the naturals. -/
theorem forall_to_exists (P : Nat → Prop) (h : ∀ n, P n) : ∃ n, P n := by
  exists 0
  exact h 0

/-- The same fact as `and_swap`, written as a proof term. -/
theorem and_swap_term (p q : Prop) (h : p ∧ q) : q ∧ p :=
  ⟨h.2, h.1⟩

/-- Doubling is the same as adding a number to itself. -/
theorem two_mul_eq (n : Nat) : 2 * n = n + n := by
  omega

example (a b : Nat) (h : a ≤ b) : a < b + 1 := by
  omega
