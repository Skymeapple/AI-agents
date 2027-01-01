import Mathlib

/-! # Routh-Hurwitz conditions for degrees 2, 3 and 4 (52) -/

namespace Discipline.RouthHurwitz

open Polynomial Complex

/-- A real polynomial is stable (Hurwitz) if all its complex roots have negative real part. -/
def Stable (p : ℝ[X]) : Prop := ∀ z : ℂ, aeval z p = 0 → z.re < 0

theorem stable_mul {p q : ℝ[X]} : Stable (p * q) ↔ Stable p ∧ Stable q := by
  simp only [Stable, map_mul, mul_eq_zero, or_imp, forall_and]

theorem stable_linear (r : ℝ) : Stable (X + C r) ↔ 0 < r := by
  constructor
  · intro h
    have := h (-r : ℝ) (by simp)
    rw [ofReal_re] at this; linarith
  · intro h z hz
    have h1 := congrArg Complex.re hz
    simp at h1; linarith

/-- Entry 52, **Routh-Hurwitz criterion, degree 2**: `z² + a z + b` is stable iff `a, b > 0`. -/
theorem quadratic (a b : ℝ) : Stable (X ^ 2 + C a * X + C b) ↔ 0 < a ∧ 0 < b := by
  have hev : ∀ z : ℂ, aeval z (X ^ 2 + C a * X + C b) = 0 ↔
      z.re ^ 2 - z.im ^ 2 + a * z.re + b = 0 ∧ 2 * z.re * z.im + a * z.im = 0 := by
    intro z
    simp only [map_add, map_mul, map_pow, aeval_X, aeval_C, Complex.ext_iff]
    simp only [pow_two, add_re, mul_re, add_im, mul_im, zero_re, zero_im, coe_algebraMap, ofReal_re,
      ofReal_im]
    constructor <;> rintro ⟨h1, h2⟩ <;> constructor <;> linarith
  constructor
  · intro h
    rcases le_or_gt 0 (a ^ 2 - 4 * b) with hd | hd
    · -- two real roots
      have hs := Real.sq_sqrt hd
      have h0 := Real.sqrt_nonneg (a ^ 2 - 4 * b)
      set s := √(a ^ 2 - 4 * b)
      have h1 := h ((-a + s) / 2 : ℝ) ((hev _).2 (by
        rw [ofReal_re, ofReal_im]; constructor <;> nlinarith))
      rw [ofReal_re] at h1
      have ha : s < a := by linarith
      exact ⟨by linarith, by nlinarith⟩
    · have hs := Real.sq_sqrt (show 0 ≤ 4 * b - a ^ 2 by linarith)
      set s := √(4 * b - a ^ 2)
      have h1 := h ⟨-a / 2, s / 2⟩ ((hev _).2 (by constructor <;> dsimp only <;> nlinarith))
      dsimp only at h1
      exact ⟨by linarith, by nlinarith [sq_nonneg a]⟩
  · rintro ⟨ha, hb⟩ z hz
    obtain ⟨h1, h2⟩ := (hev z).1 hz
    by_contra hc
    rw [not_lt] at hc
    have h3 : z.im = 0 := by
      have : (2 * z.re + a) * z.im = 0 := by linarith
      exact (mul_eq_zero.1 this).resolve_left (by positivity)
    rw [h3] at h1
    nlinarith [mul_nonneg ha.le hc, sq_nonneg z.re]

/-- A real cubic has a real root, hence a linear factor. -/
theorem cubic_factor (a b c : ℝ) : ∃ r p q : ℝ, a = p + r ∧ b = q + p * r ∧ c = q * r := by
  have hc : Continuous fun x : ℝ => x ^ 3 + a * x ^ 2 + b * x + c := by fun_prop
  set M := 1 + |a| + |b| + |c| with hM
  have ha := abs_nonneg a; have hb := abs_nonneg b; have hc' := abs_nonneg c
  have hM1 : 1 ≤ M := by linarith
  have hM2 : M ≤ M ^ 2 := by nlinarith
  have e1 : |a| * M ^ 2 + |b| * M + |c| ≤ (M - 1) * M ^ 2 := by
    have : M - 1 = |a| + |b| + |c| := by rw [hM]; ring
    rw [this]
    nlinarith [mul_le_mul_of_nonneg_left hM2 hb, mul_le_mul_of_nonneg_left (hM1.trans hM2) hc']
  have hpos : 0 ≤ M ^ 3 + a * M ^ 2 + b * M + c := by
    have h1 := mul_le_mul_of_nonneg_right (neg_abs_le a) (sq_nonneg M)
    have h2 := mul_le_mul_of_nonneg_right (neg_abs_le b) (zero_le_one.trans hM1)
    have h3 := neg_abs_le c
    nlinarith
  have hneg : (-M) ^ 3 + a * (-M) ^ 2 + b * (-M) + c ≤ 0 := by
    have h1 := mul_le_mul_of_nonneg_right (le_abs_self a) (sq_nonneg M)
    have h2 := mul_le_mul_of_nonneg_right (neg_abs_le b) (zero_le_one.trans hM1)
    have h3 := le_abs_self c
    nlinarith
  obtain ⟨x, -, hx⟩ := intermediate_value_Icc (show -M ≤ M by linarith) hc.continuousOn
    (show (0 : ℝ) ∈ Set.Icc _ _ from ⟨hneg, hpos⟩)
  simp only at hx
  exact ⟨-x, a + x, b + x * (a + x), by ring, by ring, by linear_combination hx⟩

/-- Entry 52, **Routh-Hurwitz criterion, degree 3**: `z³ + a z² + b z + c` is stable iff `a, c > 0` and
`a b > c`. -/
theorem cubic (a b c : ℝ) :
    Stable (X ^ 3 + C a * X ^ 2 + C b * X + C c) ↔ 0 < a ∧ 0 < c ∧ c < a * b := by
  obtain ⟨r, p, q, rfl, rfl, rfl⟩ := cubic_factor a b c
  have hfac : (X ^ 3 + C (p + r) * X ^ 2 + C (q + p * r) * X + C (q * r) : ℝ[X]) =
      (X + C r) * (X ^ 2 + C p * X + C q) := by
    simp only [C_add, C_mul]; ring
  rw [hfac, stable_mul, stable_linear, quadratic]
  constructor
  · rintro ⟨hr, hp, hq⟩
    refine ⟨by positivity, by positivity, ?_⟩
    nlinarith [mul_pos hp hq, mul_pos hp hr, mul_pos (mul_pos hp hr) hp, mul_pos (mul_pos hp hr) hr]
  · rintro ⟨h1, h2, h3⟩
    have h4 : 0 < p * (q + p * r + r ^ 2) := by nlinarith
    rcases lt_trichotomy r 0 with hr | hr | hr
    · exfalso
      have hq : q < 0 := by nlinarith
      have hp : 0 < p := by linarith
      have := mul_pos hp (neg_pos.2 hr)
      nlinarith [pos_of_mul_pos_right h4 hp.le]
    · rw [hr] at h2; simp at h2
    · have hq : 0 < q := pos_of_mul_pos_left h2 hr.le
      refine ⟨hr, ?_, hq⟩
      by_contra hp
      rw [not_lt] at hp
      have : 0 < q + p * r + r ^ 2 := by nlinarith
      nlinarith

/-- A real quartic is a product of two real quadratics. -/
theorem quartic_factor (a b c d : ℝ) : ∃ p q r s : ℝ,
    a = p + r ∧ b = q + s + p * r ∧ c = p * s + q * r ∧ d = q * s := by
  set P : ℝ[X] := X ^ 4 + C a * X ^ 3 + C b * X ^ 2 + C c * X + C d with hP
  have hdeg : P.natDegree = 4 := by rw [hP]; compute_degree!
  have hmon : P.Monic := by rw [hP]; monicity!
  -- a monic quadratic divisor
  have hquad : ∃ Q : ℝ[X], Q.Monic ∧ Q.natDegree = 2 ∧ Q ∣ P := by
    have hnu : ∀ R : ℝ[X], 0 < R.natDegree → ∃ g, g.Monic ∧ Irreducible g ∧ g ∣ R := fun R hR => by
      refine Polynomial.exists_monic_irreducible_factor R fun hu => ?_
      rw [natDegree_eq_zero_of_isUnit hu] at hR; exact lt_irrefl _ hR
    obtain ⟨g, hg, hgi, R, hR⟩ := hnu P (by omega)
    have hRm : R.Monic := hg.of_mul_monic_left (hR ▸ hmon)
    have hd1 : g.natDegree + R.natDegree = 4 := by rw [← hg.natDegree_mul hRm, ← hR, hdeg]
    have hg2 := hgi.natDegree_le_two
    have hg0 := hgi.natDegree_pos
    rcases (show g.natDegree = 2 ∨ g.natDegree = 1 by omega) with h | h
    · exact ⟨g, hg, h, R, hR⟩
    · obtain ⟨g', hg', hgi', R', hR'⟩ := hnu R (by omega)
      have hg2' := hgi'.natDegree_le_two
      have hg0' := hgi'.natDegree_pos
      rcases (show g'.natDegree = 2 ∨ g'.natDegree = 1 by omega) with h' | h'
      · exact ⟨g', hg', h', g * R', by rw [hR, hR']; ring⟩
      · exact ⟨g * g', hg.mul hg', by rw [hg.natDegree_mul hg']; omega, R', by rw [hR, hR']; ring⟩
  obtain ⟨Q, hQ, hQ2, R, hR⟩ := hquad
  have hRm : R.Monic := hQ.of_mul_monic_left (hR ▸ hmon)
  have hR2 : R.natDegree = 2 := by
    have : Q.natDegree + R.natDegree = 4 := by rw [← hQ.natDegree_mul hRm, ← hR, hdeg]
    omega
  have form : ∀ Q : ℝ[X], Q.Monic → Q.natDegree = 2 →
      Q = X ^ 2 + C (Q.coeff 1) * X + C (Q.coeff 0) := fun Q hm h => by
    conv_lhs => rw [Q.as_sum_range_C_mul_X_pow, h]
    have : Q.coeff 2 = 1 := by rw [← h]; exact hm
    simp [Finset.sum_range_succ, this]; ring
  have hmul : P = X ^ 4 + C (Q.coeff 1 + R.coeff 1) * X ^ 3 +
      C (Q.coeff 0 + R.coeff 0 + Q.coeff 1 * R.coeff 1) * X ^ 2 +
      C (Q.coeff 1 * R.coeff 0 + Q.coeff 0 * R.coeff 1) * X + C (Q.coeff 0 * R.coeff 0) := by
    conv_lhs => rw [hR, form Q hQ hQ2, form R hRm hR2]
    simp only [C_add, C_mul]; ring
  have hco : ∀ α β γ δ : ℝ, let T : ℝ[X] := X ^ 4 + C α * X ^ 3 + C β * X ^ 2 + C γ * X + C δ
      T.coeff 3 = α ∧ T.coeff 2 = β ∧ T.coeff 1 = γ ∧ T.coeff 0 = δ := fun α β γ δ => by
    refine ⟨?_, ?_, ?_, ?_⟩ <;> simp [coeff_X, coeff_C]
  have h1 := hco a b c d
  have h2 := hco (Q.coeff 1 + R.coeff 1) (Q.coeff 0 + R.coeff 0 + Q.coeff 1 * R.coeff 1)
    (Q.coeff 1 * R.coeff 0 + Q.coeff 0 * R.coeff 1) (Q.coeff 0 * R.coeff 0)
  simp only [← hmul] at h2
  simp only [← hP] at h1
  exact ⟨Q.coeff 1, Q.coeff 0, R.coeff 1, R.coeff 0, h1.1.symm.trans h2.1,
    h1.2.1.symm.trans h2.2.1, h1.2.2.1.symm.trans h2.2.2.1, h1.2.2.2.symm.trans h2.2.2.2⟩

/-- Entry 52, **Routh-Hurwitz criterion, degree 4**: `z⁴ + a z³ + b z² + c z + d` is stable iff
`a, c, d > 0` and `a b c > c² + a² d`. -/
theorem quartic (a b c d : ℝ) : Stable (X ^ 4 + C a * X ^ 3 + C b * X ^ 2 + C c * X + C d) ↔
    0 < a ∧ 0 < c ∧ 0 < d ∧ c ^ 2 + a ^ 2 * d < a * b * c := by
  obtain ⟨p, q, r, s, rfl, rfl, rfl, rfl⟩ := quartic_factor a b c d
  have hfac : (X ^ 4 + C (p + r) * X ^ 3 + C (q + s + p * r) * X ^ 2 + C (p * s + q * r) * X +
      C (q * s) : ℝ[X]) = (X ^ 2 + C p * X + C q) * (X ^ 2 + C r * X + C s) := by
    simp only [C_add, C_mul]; ring
  have key : (p + r) * (q + s + p * r) * (p * s + q * r) -
      ((p * s + q * r) ^ 2 + (p + r) ^ 2 * (q * s)) =
      p * r * ((q - s) ^ 2 + (p + r) * (p * s + q * r)) := by ring
  rw [hfac, stable_mul, quadratic, quadratic]
  constructor
  · rintro ⟨⟨hp, hq⟩, hr, hs⟩
    refine ⟨by positivity, by positivity, by positivity, ?_⟩
    rw [← sub_pos, key]; positivity
  · rintro ⟨h1, h2, h3, h4⟩
    rw [← sub_pos, key] at h4
    have h5 : 0 < p * r := pos_of_mul_pos_left h4 (by positivity)
    have h6 : 0 < p ∧ 0 < r := by
      rcases pos_and_pos_or_neg_and_neg_of_mul_pos h5 with h | h
      · exact h
      · linarith [h.1, h.2]
    have h7 : 0 < q ∧ 0 < s := by
      rcases pos_and_pos_or_neg_and_neg_of_mul_pos h3 with h | h
      · exact h
      · nlinarith [mul_pos h6.1 (neg_pos.2 h.2), mul_pos h6.2 (neg_pos.2 h.1)]
    exact ⟨⟨h6.1, h7.1⟩, h6.2, h7.2⟩

end Discipline.RouthHurwitz
