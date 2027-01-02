import ABCChain.FermatCatalan

/-!
# Tests of the statements

These check that the definitions in `ABCChain.Statement` mean what they are
meant to mean: small values, non-vacuity of the hypotheses, the necessity of
`ε > 0`, and agreement with the formal-conjectures statement.
-/

namespace ABCChain.Tests

open ABCChain

/-! ## `radical` on small values -/

example : radical 1 = 1 := by simp [radical]
example : radical 12 = 6 := by
  rw [radical, show 12 = 2 ^ 2 * 3 by rfl, Nat.primeFactors_mul (by norm_num) (by norm_num),
    Nat.primeFactors_pow _ (by norm_num), Nat.prime_two.primeFactors, Nat.prime_three.primeFactors]
  rfl
example : radical 16 = 2 := by
  rw [show 16 = 2 ^ 4 by rfl]; exact radical_prime_pow Nat.prime_two (by norm_num)
example : radical 72 = 6 := by
  rw [radical, show 72 = 2 ^ 3 * 3 ^ 2 by rfl, Nat.primeFactors_mul (by norm_num) (by norm_num),
    Nat.primeFactors_pow _ (by norm_num), Nat.primeFactors_pow _ (by norm_num),
    Nat.prime_two.primeFactors, Nat.prime_three.primeFactors]
  rfl

/-! ## The hypotheses are satisfiable -/

/-- `1 + 8 = 9` satisfies every hypothesis of `ABCConst`. -/
example : 0 < 1 ∧ 0 < 8 ∧ 0 < 9 ∧ ({1, 8, 9} : Set ℕ).Pairwise Nat.Coprime ∧ 1 + 8 = 9 :=
  ⟨by norm_num, by norm_num, by norm_num,
    pairwise_coprime_of_add (Nat.coprime_one_left 8), rfl⟩

/-- `1^7 + 2^3 = 3^2` is a Fermat–Catalan solution (`1/7 + 1/3 + 1/2 < 1`). -/
example : (1, 2, 3, 7, 3, 2) ∈ FermatCatalanSolutions := by
  refine ⟨by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num,
    by norm_num, by norm_num, by norm_num, by norm_num, ?_⟩
  norm_num

/-- Boundary of the exponent condition: `1^6 + 2^3 = 3^2` has
`1/6 + 1/3 + 1/2 = 1`, so it is *not* admitted (the inequality is strict). -/
example : (1, 2, 3, 6, 3, 2) ∉ FermatCatalanSolutions := by
  rintro ⟨-, -, -, -, -, -, -, -, -, -, h⟩
  norm_num at h

/-! ## `ε > 0` is necessary

With `ε = 0` there are infinitely many exceptions: `1 + (9^(2^k) - 1) = 9^(2^k)`
with `2^(k+3) ∣ 9^(2^k) - 1`, so `rad ≤ 6 (9^(2^k) - 1) / 2^(k+3) < c`.
This shows the `0 < ε` hypothesis in `ABC` is not decorative. -/

theorem nine_pow_two_pow (k : ℕ) : ∃ t, 9 ^ (2 ^ k) = 1 + 2 ^ (k + 3) * t := by
  induction k with
  | zero => exact ⟨1, by norm_num⟩
  | succ k ih =>
    obtain ⟨t, ht⟩ := ih
    refine ⟨t + 2 ^ (k + 2) * t ^ 2, ?_⟩
    rw [pow_succ, pow_mul, ht]
    ring

theorem abc_eps_zero_false :
    ¬ {(a, b, c) : ℕ × ℕ × ℕ | 0 < a ∧ 0 < b ∧ 0 < c ∧ ({a, b, c} : Set ℕ).Pairwise Nat.Coprime ∧
      a + b = c ∧ (radical (a * b * c) : ℝ) ^ ((1 : ℝ) + 0) < c}.Finite := by
  let f : ℕ → ℕ × ℕ × ℕ := fun k => (1, 9 ^ (2 ^ k) - 1, 9 ^ (2 ^ k))
  have hinj : Function.Injective f := by
    intro i j hij
    have h := congrArg (fun t => t.2.2) hij
    simp only [f] at h
    exact Nat.pow_right_injective le_rfl (Nat.pow_right_injective (by norm_num) h)
  refine Set.infinite_of_injective_forall_mem hinj fun k => ?_
  obtain ⟨t, ht⟩ := nine_pow_two_pow k
  have hb : 9 ^ (2 ^ k) - 1 = 2 ^ (k + 3) * t := by omega
  have ht0 : 0 < t := by
    rcases Nat.eq_zero_or_pos t with h0 | h0
    · have : 9 < 9 ^ (2 ^ k) + 1 := by
        have : 9 ^ 1 ≤ 9 ^ (2 ^ k) := Nat.pow_le_pow_right (by norm_num) Nat.one_le_two_pow
        omega
      rw [h0, mul_zero, add_zero] at ht; omega
    · exact h0
  simp only [f, Set.mem_ofPred_eq]
  rw [hb, ht]
  refine ⟨by norm_num, by positivity, by positivity, ?_, by ring, ?_⟩
  · exact pairwise_coprime_of_add (Nat.coprime_one_left _)
  -- `rad ≤ 6t < 1 + 2^(k+3) t`
  have hrad : radical (1 * (2 ^ (k + 3) * t) * (1 + 2 ^ (k + 3) * t)) ≤ 6 * t := by
    rw [one_mul, ← ht]
    calc radical (2 ^ (k + 3) * t * 9 ^ (2 ^ k))
        ≤ radical (2 ^ (k + 3) * t) * radical (9 ^ (2 ^ k)) :=
          radical_mul_le (by positivity) (by positivity)
      _ ≤ radical (2 ^ (k + 3)) * radical t * radical (9 ^ (2 ^ k)) := by
          gcongr; exact radical_mul_le (by positivity) ht0.ne'
      _ = 2 * radical t * 3 := by
          rw [radical_prime_pow Nat.prime_two (by omega),
            show 9 ^ (2 ^ k) = 3 ^ (2 * 2 ^ k) by rw [pow_mul]; norm_num,
            radical_prime_pow Nat.prime_three (by positivity)]
      _ ≤ 2 * t * 3 := by gcongr; exact radical_le_self ht0.ne'
      _ = 6 * t := by ring
  have h8 : 8 * t ≤ 2 ^ (k + 3) * t := by
    gcongr; calc 8 = 2 ^ 3 := by norm_num
      _ ≤ 2 ^ (k + 3) := Nat.pow_le_pow_right (by norm_num) (by omega)
  rw [add_zero, Real.rpow_one]
  exact_mod_cast (show radical (1 * (2 ^ (k + 3) * t) * (1 + 2 ^ (k + 3) * t))
    < 1 + 2 ^ (k + 3) * t by omega)

/-! ## Cross-check with google-deepmind/formal-conjectures

Statements copied verbatim from commit 8f887c20fab71e8d11e27b45393c615fafe8b678:
`ABC.abc` in `FormalConjectures/Wikipedia/ABC.lean` and the conclusion of
`ABC.fermatLastTheoremFor_eventually_of_abc` (which is `sorry` there).
`radical` is the same definition (`n.primeFactors.prod id`). -/

/-- `ABC.abc` from formal-conjectures, as a `Prop`. -/
def FC_abc : Prop :=
  ∀ (ε : ℝ) (hε : 0 < ε),
    {(a, b, c) : ℕ × ℕ × ℕ | 0 < a ∧ 0 < b ∧ 0 < c ∧ ({a, b, c} : Set ℕ).Pairwise Nat.Coprime ∧
    a + b = c ∧ (radical <| a * b * c : ℝ)^(1 + ε) < c}.Finite

theorem abc_iff_FC : ABC ↔ FC_abc := Iff.rfl

/-- The goal left as `sorry` in formal-conjectures, now proved from `FC_abc`. -/
theorem FC_fermatLastTheoremFor_eventually_of_abc (habc : FC_abc) :
    ∀ᶠ n in Filter.atTop, FermatLastTheoremFor n :=
  fltEventually_of_abc habc

end ABCChain.Tests
