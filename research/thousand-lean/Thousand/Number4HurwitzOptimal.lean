import Mathlib.NumberTheory.DiophantineApproximation.Hurwitz
import Mathlib.NumberTheory.Real.GoldenRatio

/-!
# The constant in Hurwitz's theorem on rational approximation

Hurwitz's theorem is in Mathlib. Here it is shown that the constant `√5` cannot be replaced by a larger one: for the golden ratio and every `c > √5` there
are only finitely many rational numbers `q` with `|φ - q| < 1 / (c (den q)²)`.
-/

set_option autoImplicit false

open Real Set

namespace Thousand.HurwitzOptimal

/-- The values of the form `p² - p n - n²` are at least `1` in absolute value. -/
theorem one_le_form (q : ℚ) : 1 / (q.den : ℝ) ^ 2 ≤ |(q : ℝ) - goldenRatio| * |(q : ℝ) - goldenConj| := by
  have hn : (0 : ℝ) < q.den := by exact_mod_cast q.pos
  have e1 : ((q : ℝ) - goldenRatio) * (q - goldenConj) = q ^ 2 - q - 1 := by
    have h1 := goldenRatio_add_goldenConj
    have h2 := goldenRatio_mul_goldenConj
    linear_combination (-(q : ℝ)) * h1 + h2
  have hq : (q : ℝ) = q.num / q.den := by exact_mod_cast (Rat.num_div_den q).symm
  have e2 : (q : ℝ) ^ 2 - q - 1 = ((q.num ^ 2 - q.num * q.den - (q.den : ℤ) ^ 2 : ℤ) : ℝ) / (q.den : ℝ) ^ 2 := by
    rw [hq]; push_cast; field_simp
  have h3 : (q.num ^ 2 - q.num * q.den - (q.den : ℤ) ^ 2 : ℤ) ≠ 0 := by
    intro h
    have h4 : ((q : ℝ) - goldenRatio) * (q - goldenConj) = 0 := by rw [e1, e2, h]; simp
    rcases mul_eq_zero.1 h4 with h5 | h5
    · exact goldenRatio_irrational ⟨q, by linarith⟩
    · exact goldenConj_irrational ⟨q, by linarith⟩
  rw [← abs_mul, e1, e2, abs_div, abs_of_pos (by positivity : (0 : ℝ) < (q.den : ℝ) ^ 2)]
  gcongr
  exact_mod_cast Int.one_le_abs h3

/-- Q1630588, **Hurwitz's theorem**: for every irrational number `ξ` there are infinitely many rational numbers `q = m / n` in lowest terms with
`|ξ - m / n| < 1 / (√5 n²)`, and the constant `√5` is the best possible: for every `c > √5` there is an irrational number (the golden ratio) for
which only finitely many `q` satisfy `|ξ - m / n| < 1 / (c n²)`. -/
theorem hurwitz : (∀ ξ : ℝ, Irrational ξ → {q : ℚ | |ξ - q| < 1 / (√5 * (q.den : ℝ) ^ 2)}.Infinite) ∧
    ∀ c : ℝ, √5 < c → ∃ ξ : ℝ, Irrational ξ ∧ {q : ℚ | |ξ - q| < 1 / (c * (q.den : ℝ) ^ 2)}.Finite := by
  refine ⟨fun ξ hξ => infinite_rat_abs_sub_lt_one_div_sqrt_five_mul_den_sq_of_irrational hξ, fun c hc => ⟨goldenRatio, goldenRatio_irrational, ?_⟩⟩
  have h5 : 0 < √5 := by positivity
  have hc0 : 0 < c := h5.trans hc
  have hc1 : 1 < c := by
    have : 1 < √5 := by rw [Real.lt_sqrt] <;> norm_num
    linarith
  have hd : goldenRatio - goldenConj = √5 := goldenRatio_sub_goldenConj
  obtain ⟨N, hN⟩ := exists_nat_gt (1 / (c * (c - √5)))
  have hcc : 0 < c * (c - √5) := mul_pos hc0 (by linarith)
  -- the denominators are bounded
  have hden : ∀ q : ℚ, |goldenRatio - q| < 1 / (c * (q.den : ℝ) ^ 2) → q.den ≤ N := by
    intro q hq
    have hn : (1 : ℝ) ≤ q.den := by exact_mod_cast q.pos
    have hn2 : (0 : ℝ) < (q.den : ℝ) ^ 2 := by positivity
    have h1 := one_le_form q
    rw [abs_sub_comm] at hq
    have h2 : |(q : ℝ) - goldenConj| ≤ √5 + 1 / (c * (q.den : ℝ) ^ 2) := by
      have : (q : ℝ) - goldenConj = (q - goldenRatio) + √5 := by rw [← hd]; ring
      rw [this]
      refine (abs_add_le _ _).trans ?_
      rw [abs_of_pos h5]; linarith
    have h3 : 1 / (q.den : ℝ) ^ 2 ≤ 1 / (c * (q.den : ℝ) ^ 2) * (√5 + 1 / (c * (q.den : ℝ) ^ 2)) :=
      h1.trans (mul_le_mul hq.le h2 (abs_nonneg _) (by positivity))
    have h4 : c * (c - √5) * (q.den : ℝ) ^ 2 ≤ 1 := by
      have e : 1 / (c * (q.den : ℝ) ^ 2) * (√5 + 1 / (c * (q.den : ℝ) ^ 2)) = (√5 * c * (q.den : ℝ) ^ 2 + 1) / (c ^ 2 * ((q.den : ℝ) ^ 2) ^ 2) := by
        field_simp
      rw [e, div_le_div_iff₀ hn2 (by positivity)] at h3
      have h6 : (q.den : ℝ) ^ 2 * (c * (c - √5) * (q.den : ℝ) ^ 2) ≤ (q.den : ℝ) ^ 2 * 1 := by nlinarith
      exact le_of_mul_le_mul_left h6 hn2
    have h6 : (q.den : ℝ) ^ 2 ≤ 1 / (c * (c - √5)) := by rw [le_div_iff₀ hcc]; linarith
    have h7 : (q.den : ℝ) < N := by nlinarith
    exact_mod_cast h7.le
  -- hence so are the numerators
  let S : Finset ℚ := ((Finset.Icc (-(3 * N : ℤ)) (3 * N)) ×ˢ Finset.range (N + 1)).image fun p => (p.1 : ℚ) / p.2
  refine S.finite_toSet.subset fun q hq => ?_
  have hqd := hden q hq
  have hn : (1 : ℝ) ≤ q.den := by exact_mod_cast q.pos
  have h1 : |goldenRatio - q| < 1 := by
    have hn2 : (1 : ℝ) ≤ (q.den : ℝ) ^ 2 := one_le_pow₀ hn
    have h1 : 1 ≤ c * (q.den : ℝ) ^ 2 := one_le_mul_of_one_le_of_one_le hc1.le hn2
    exact lt_of_lt_of_le hq ((div_le_one (lt_of_lt_of_le one_pos h1)).2 h1)
  have h2 : |(q : ℝ)| ≤ 3 := by
    have := abs_lt.1 h1
    have := goldenRatio_lt_two
    have := goldenRatio_pos
    rw [abs_le]; constructor <;> linarith
  have h3 : |(q.num : ℝ)| ≤ 3 * N := by
    have hq' : (q.num : ℝ) = q * q.den := by exact_mod_cast (Rat.mul_den_eq_num q).symm
    rw [hq', abs_mul, Nat.abs_cast]
    have : (q.den : ℝ) ≤ N := by exact_mod_cast hqd
    exact mul_le_mul h2 this (by positivity) (by norm_num)
  have h4 : |q.num| ≤ 3 * N := by exact_mod_cast h3
  refine Finset.mem_coe.2 (Finset.mem_image.2 ⟨(q.num, q.den), ?_, Rat.num_div_den q⟩)
  exact Finset.mem_product.2 ⟨Finset.mem_Icc.2 (abs_le.1 h4), Finset.mem_range.2 (Nat.lt_succ_of_le hqd)⟩

end Thousand.HurwitzOptimal
