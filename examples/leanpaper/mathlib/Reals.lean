import Mathlib.Tactic

/-!
# Two small facts using Mathlib
-/

/-- A sum of two squares of real numbers is non-negative. -/
theorem sq_add_sq_nonneg (a b : ℝ) : 0 ≤ a ^ 2 + b ^ 2 := by
  have ha : 0 ≤ a ^ 2 := sq_nonneg a
  have hb : 0 ≤ b ^ 2 := sq_nonneg b
  linarith

/-- Twice a natural number is even. -/
theorem even_two_mul' (n : ℕ) : Even (2 * n) := by
  use n
  ring
