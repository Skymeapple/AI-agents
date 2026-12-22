import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.NumberTheory.LSeries.Nonvanishing

/-!
# Around the Riemann Hypothesis

What Lean and Mathlib can currently say about the zeros of the Riemann zeta
function. Everything here is proved except the last theorem, which is the
Riemann Hypothesis itself: it is stated, its proof is started, and it ends in
`sorry`. It is included to check that an unproved claim is reported as unproved.
-/

/-- The zeta function vanishes at every negative even integer (the trivial zeros). -/
theorem zeta_trivial_zero (n : ℕ) : riemannZeta (-2 * (n + 1)) = 0 := by
  exact riemannZeta_neg_two_mul_nat_add_one n

/-- The first trivial zero. -/
theorem zeta_neg_two : riemannZeta (-2) = 0 := by
  have h := riemannZeta_neg_two_mul_nat_add_one 0
  simpa using h

/-- Every zero of the zeta function lies strictly left of the line `Re s = 1`. -/
theorem zero_re_lt_one (s : ℂ) (hz : riemannZeta s = 0) : s.re < 1 := by
  by_contra hge
  have h1 : 1 ≤ s.re := not_lt.mp hge
  exact riemannZeta_ne_zero_of_one_le_re h1 hz

/-- The zeta function does not vanish at `1`. -/
theorem zeta_one_ne_zero : riemannZeta 1 ≠ 0 := by
  apply riemannZeta_ne_zero_of_one_le_re
  simp

/-- The Riemann Hypothesis, spelled out: every zero that is neither a trivial
zero nor at `1` has real part one half. -/
theorem rh_iff : RiemannHypothesis ↔
    ∀ s : ℂ, riemannZeta s = 0 → (¬∃ n : ℕ, s = -2 * (n + 1)) → s ≠ 1 → s.re = 1 / 2 := by
  rfl

/-- Assuming the Riemann Hypothesis, every non-trivial zero is on the critical line. -/
theorem critical_line_of_rh (hRH : RiemannHypothesis) (s : ℂ) (hz : riemannZeta s = 0)
    (hnt : ¬∃ n : ℕ, s = -2 * (n + 1)) : s.re = 1 / 2 := by
  have hne : s ≠ 1 := by
    intro h1
    rw [h1] at hz
    exact zeta_one_ne_zero hz
  exact hRH s hz hnt hne

/-- The Riemann Hypothesis. **Not proved**: the argument stops at `sorry`. -/
theorem riemann_hypothesis_attempt : RiemannHypothesis := by
  intro s hz hnt hne
  have hlt : s.re < 1 := zero_re_lt_one s hz
  sorry
