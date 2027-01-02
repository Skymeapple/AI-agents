import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Algebra.Polynomial.Derivative
import Mathlib.Analysis.Complex.Norm
import Mathlib.Tactic

/-!
# Marden's theorem

The ellipse with foci `g₁, g₂` and major axis `2 s` is the set where `|z - g₁| + |z - g₂| = 2 s`. With
`o = (g₁ + g₂)/2` and `h = (g₁ - g₂)/2` it is the zero set of the quadratic polynomial `q` below, which is
negative outside the ellipse.
-/

set_option autoImplicit false

open Polynomial

namespace Thousand.Marden

/-- The ellipse with foci `g₁, g₂` and major axis `2 s` touches the line through `x ≠ y` at the midpoint of
`x` and `y`: the midpoint is on the ellipse, all other points of the line are outside. -/
def TouchesAtMidpoint (g₁ g₂ : ℂ) (s : ℝ) (x y : ℂ) : Prop :=
  ‖(x + y) / 2 - g₁‖ + ‖(x + y) / 2 - g₂‖ = 2 * s ∧
    ∀ t : ℝ, t ≠ 1 / 2 → 2 * s < ‖x + t * (y - x) - g₁‖ + ‖x + t * (y - x) - g₂‖

/-- The ellipse with foci `g₁, g₂` and major axis `2 s` (`|g₁ - g₂| < 2 s`, so that it is not degenerate) is
inscribed in the triangle `a b c` and touches its sides at their midpoints. -/
structure IsSteinerInellipse (a b c g₁ g₂ : ℂ) (s : ℝ) : Prop where
  nondeg : ‖g₁ - g₂‖ < 2 * s
  ab : TouchesAtMidpoint g₁ g₂ s a b
  bc : TouchesAtMidpoint g₁ g₂ s b c
  ca : TouchesAtMidpoint g₁ g₂ s c a

/-- The quadratic polynomial of the ellipse with centre `o`, foci `o ± h` and `S = s²`. -/
def q (o h : ℂ) (S : ℝ) (z : ℂ) : ℝ :=
  S ^ 2 - S * ((z.re - o.re) ^ 2 + (z.im - o.im) ^ 2 + h.re ^ 2 + h.im ^ 2) +
    ((z.re - o.re) * h.re + (z.im - o.im) * h.im) ^ 2

theorem q_factor (o h z : ℂ) (s : ℝ) :
    16 * q o h (s ^ 2) z = (4 * s ^ 2 - (‖z - (o + h)‖ + ‖z - (o - h)‖) ^ 2) *
      (4 * s ^ 2 - (‖z - (o + h)‖ - ‖z - (o - h)‖) ^ 2) := by
  have h1 : ‖z - (o + h)‖ ^ 2 = (z.re - o.re - h.re) ^ 2 + (z.im - o.im - h.im) ^ 2 := by
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; simp; ring
  have h2 : ‖z - (o - h)‖ ^ 2 = (z.re - o.re + h.re) ^ 2 + (z.im - o.im + h.im) ^ 2 := by
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; simp; ring
  have h3 : (4 * s ^ 2 - (‖z - (o + h)‖ + ‖z - (o - h)‖) ^ 2) *
      (4 * s ^ 2 - (‖z - (o + h)‖ - ‖z - (o - h)‖) ^ 2) =
      16 * s ^ 4 - 8 * s ^ 2 * (‖z - (o + h)‖ ^ 2 + ‖z - (o - h)‖ ^ 2) +
        (‖z - (o + h)‖ ^ 2 - ‖z - (o - h)‖ ^ 2) ^ 2 := by ring
  rw [h3, h1, h2, q]; ring

variable {o h : ℂ} {s : ℝ}

theorem second_factor (hs : ‖h‖ < s) (z : ℂ) :
    0 < 4 * s ^ 2 - (‖z - (o + h)‖ - ‖z - (o - h)‖) ^ 2 := by
  have h1 := abs_norm_sub_norm_le (z - (o + h)) (z - (o - h))
  have h2 : ‖z - (o + h) - (z - (o - h))‖ = 2 * ‖h‖ := by
    rw [show z - (o + h) - (z - (o - h)) = -(2 * h) by ring, norm_neg, norm_mul]; simp
  rw [h2] at h1
  have h3 := norm_nonneg h
  have h4 := sq_abs (‖z - (o + h)‖ - ‖z - (o - h)‖)
  have h5 := abs_nonneg (‖z - (o + h)‖ - ‖z - (o - h)‖)
  nlinarith

theorem on_iff (hs : ‖h‖ < s) (z : ℂ) : ‖z - (o + h)‖ + ‖z - (o - h)‖ = 2 * s ↔ q o h (s ^ 2) z = 0 := by
  have h1 := q_factor o h z s
  have h2 := second_factor (o := o) hs z
  have h3 := norm_nonneg (z - (o + h)); have h4 := norm_nonneg (z - (o - h))
  have h5 := norm_nonneg h
  constructor
  · intro hz; rw [hz] at h1; nlinarith
  · intro hz
    rw [hz, mul_zero] at h1
    have h6 := (mul_eq_zero.1 h1.symm).resolve_right h2.ne'
    have h7 : (‖z - (o + h)‖ + ‖z - (o - h)‖ - 2 * s) * (‖z - (o + h)‖ + ‖z - (o - h)‖ + 2 * s) = 0 := by
      linarith
    rcases mul_eq_zero.1 h7 with h8 | h8 <;> linarith

theorem outside_iff (hs : ‖h‖ < s) (z : ℂ) : 2 * s < ‖z - (o + h)‖ + ‖z - (o - h)‖ ↔ q o h (s ^ 2) z < 0 := by
  have h1 := q_factor o h z s
  have h2 := second_factor (o := o) hs z
  have h3 := norm_nonneg (z - (o + h)); have h4 := norm_nonneg (z - (o - h))
  have h5 := norm_nonneg h
  constructor
  · intro hz
    have : 4 * s ^ 2 - (‖z - (o + h)‖ + ‖z - (o - h)‖) ^ 2 < 0 := by nlinarith
    have := mul_neg_of_neg_of_pos this h2
    linarith
  · intro hz
    have h6 : (4 * s ^ 2 - (‖z - (o + h)‖ + ‖z - (o - h)‖) ^ 2) < 0 := by
      by_contra hcon
      have := mul_nonneg (not_lt.1 hcon) h2.le
      linarith
    by_contra hcon
    nlinarith

/-- The quadratic part of `q`. -/
def Q (h : ℂ) (S : ℝ) (x y : ℝ) : ℝ := (h.re ^ 2 - S) * x ^ 2 + 2 * (h.re * h.im) * x * y + (h.im ^ 2 - S) * y ^ 2

/-- Tangency at the midpoint in terms of `q`: the values at the two vertices are equal and negative. -/
theorem touches_iff (hs : ‖h‖ < s) (x y : ℂ) :
    TouchesAtMidpoint (o + h) (o - h) s x y ↔
      q o h (s ^ 2) ((x + y) / 2) = 0 ∧ q o h (s ^ 2) x = q o h (s ^ 2) y ∧ q o h (s ^ 2) x < 0 := by
  have hexp (t : ℝ) : q o h (s ^ 2) (x + t * (y - x)) =
      q o h (s ^ 2) ((x + y) / 2) + (2 * t - 1) * ((q o h (s ^ 2) y - q o h (s ^ 2) x) / 2) +
        (2 * t - 1) ^ 2 * ((q o h (s ^ 2) x + q o h (s ^ 2) y) / 2 - q o h (s ^ 2) ((x + y) / 2)) := by
    simp only [q, Complex.add_re, Complex.add_im, Complex.mul_re, Complex.mul_im, Complex.sub_re,
      Complex.sub_im, Complex.ofReal_re, Complex.ofReal_im, Complex.div_ofNat_re, Complex.div_ofNat_im]
    ring
  simp only [TouchesAtMidpoint, on_iff hs, outside_iff hs]
  constructor
  · rintro ⟨h0, h1⟩
    simp only [hexp, h0] at h1
    set α := (q o h (s ^ 2) x + q o h (s ^ 2) y) / 2 with hα
    set β := (q o h (s ^ 2) y - q o h (s ^ 2) x) / 2 with hβ
    have h2 : β = 0 := by
      by_contra hne
      have hpos : 0 < β ^ 2 := by positivity
      have hα0 := abs_nonneg α
      have h3 := h1 (1 / 2 + β / (4 * (|α| + 1))) (by
        intro h
        have : β / (4 * (|α| + 1)) = 0 := by linarith
        rw [div_eq_zero_iff] at this
        rcases this with h | h
        · exact hne h
        · linarith)
      have e : 2 * (1 / 2 + β / (4 * (|α| + 1))) - 1 = β / (2 * (|α| + 1)) := by field_simp; ring
      rw [e] at h3
      have h4 : (0 + β / (2 * (|α| + 1)) * β + (β / (2 * (|α| + 1))) ^ 2 * (α - 0)) * (4 * (|α| + 1) ^ 2) =
          β ^ 2 * (2 * (|α| + 1) + α) := by field_simp; ring
      have h5 := mul_neg_of_neg_of_pos h3 (show 0 < 4 * (|α| + 1) ^ 2 by positivity)
      rw [h4] at h5
      have h6 := neg_abs_le α
      nlinarith
    have h3 := h1 0 (by norm_num)
    rw [h2] at h3
    refine ⟨h0, by linarith, ?_⟩
    have : α < 0 := by linarith
    linarith
  · rintro ⟨h0, h1, h2⟩
    refine ⟨h0, fun t ht => ?_⟩
    rw [hexp, h0, h1]
    have h3 : 2 * t - 1 ≠ 0 := fun h => ht (by linarith)
    have : 0 < (2 * t - 1) ^ 2 := by positivity
    rw [h1] at h2
    nlinarith

/-- Three points are the vertices of a triangle. -/
def IsTriangle (a b c : ℂ) : Prop := (a.re - b.re) * (b.im - c.im) - (b.re - c.re) * (a.im - b.im) ≠ 0

/-- `p = (z - a) (z - b) (z - c)` has derivative `3 (z - g₁) (z - g₂)`, in terms of `o` and `h`. -/
theorem derivative_iff (a b c o h : ℂ) :
    derivative ((X - C a) * (X - C b) * (X - C c)) = C 3 * ((X - C (o + h)) * (X - C (o - h))) ↔
      o = (a + b + c) / 3 ∧ h ^ 2 = o ^ 2 - (a * b + b * c + c * a) / 3 := by
  have e1 : derivative ((X - C a) * (X - C b) * (X - C c)) =
      C 3 * X ^ 2 + C (-2 * (a + b + c)) * X + C (a * b + b * c + c * a) := by
    simp only [derivative_mul, derivative_sub, derivative_X, derivative_C, map_add, map_mul, map_neg,
      map_ofNat]; ring
  have e2 : C 3 * ((X - C (o + h)) * (X - C (o - h))) =
      C 3 * X ^ 2 + C (-6 * o) * X + C (3 * (o ^ 2 - h ^ 2)) := by
    simp only [map_add, map_sub, map_mul, map_neg, map_ofNat, map_pow]; ring
  rw [e1, e2]
  constructor
  · intro h1
    have h2 := congrArg (eval 1) h1
    have h3 := congrArg (eval 0) h1
    simp at h2 h3
    have ho : o = (a + b + c) / 3 := by linear_combination (1 / 6) * h2 - (1 / 6) * h3
    exact ⟨ho, by linear_combination (1 / 3) * h3⟩
  · rintro ⟨h1, h2⟩
    have h3 : -2 * (a + b + c) = -6 * o := by rw [h1]; ring
    have h4 : a * b + b * c + c * a = 3 * (o ^ 2 - h ^ 2) := by rw [h2]; ring
    rw [h3, h4]

theorem sq_norm_eq (h : ℂ) : ‖h‖ ^ 2 = h.re ^ 2 + h.im ^ 2 := by
  rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring

/-- If the quadratic form `A x² + 2 B x y + C y²` takes the value `-4 κ` on the sides of a triangle, then it is
determined up to the factor `κ`. -/
theorem form_eq {A B C κ x₁ y₁ x₂ y₂ : ℝ} (h1 : A * x₁ ^ 2 + 2 * B * x₁ * y₁ + C * y₁ ^ 2 = -4 * κ)
    (h2 : A * x₂ ^ 2 + 2 * B * x₂ * y₂ + C * y₂ ^ 2 = -4 * κ)
    (h3 : A * (x₁ + x₂) ^ 2 + 2 * B * (x₁ + x₂) * (y₁ + y₂) + C * (y₁ + y₂) ^ 2 = -4 * κ) :
    (x₁ * y₂ - x₂ * y₁) ^ 2 * A = -4 * κ * (y₁ ^ 2 + y₂ ^ 2 + y₁ * y₂) ∧
    (x₁ * y₂ - x₂ * y₁) ^ 2 * B = 2 * κ * (2 * x₁ * y₁ + 2 * x₂ * y₂ + x₁ * y₂ + x₂ * y₁) ∧
    (x₁ * y₂ - x₂ * y₁) ^ 2 * C = -4 * κ * (x₁ ^ 2 + x₂ ^ 2 + x₁ * x₂) := by
  have h4 : A * x₁ * x₂ + B * (x₁ * y₂ + x₂ * y₁) + C * y₁ * y₂ = 2 * κ := by
    linear_combination (h3 - h1 - h2) / 2
  refine ⟨?_, ?_, ?_⟩
  · linear_combination y₂ ^ 2 * h1 + y₁ ^ 2 * h2 - 2 * y₁ * y₂ * h4
  · linear_combination (-x₂ * y₂) * h1 + (-x₁ * y₁) * h2 + (x₁ * y₂ + x₂ * y₁) * h4
  · linear_combination x₂ ^ 2 * h1 + x₁ ^ 2 * h2 - 2 * x₁ * x₂ * h4

/-- The quadratic form `A x² + 2 B x y + C y²`. -/
def F (A B C x y : ℝ) : ℝ := A * x ^ 2 + 2 * B * x * y + C * y ^ 2

theorem q_eq (o h : ℂ) (S : ℝ) (z : ℂ) :
    q o h S z = S ^ 2 - S * (h.re ^ 2 + h.im ^ 2) +
      F (h.re ^ 2 - S) (h.re * h.im) (h.im ^ 2 - S) (z.re - o.re) (z.im - o.im) := by
  simp only [q, F]; ring

/-- The equations between the triangle and an inscribed ellipse in real coordinates. The sides are
`d₁ = (x₁, y₁)`, `d₂ = (x₂, y₂)` and `-d₁ - d₂`, and `(u, v)` is the vector from the centre of the ellipse to the
centroid of the triangle. -/
theorem forward {A B C T κ x₁ y₁ x₂ y₂ u v : ℝ} (hΔ : x₁ * y₂ - x₂ * y₁ ≠ 0) (hκ : 0 < κ)
    (hdet : A * C - B ^ 2 = T) (hT : 0 < T)
    (ha : T + F A B C (u + (2 * x₁ + x₂) / 3) (v + (2 * y₁ + y₂) / 3) = -κ)
    (hb : T + F A B C (u + (x₂ - x₁) / 3) (v + (y₂ - y₁) / 3) = -κ)
    (hc : T + F A B C (u - (x₁ + 2 * x₂) / 3) (v - (y₁ + 2 * y₂) / 3) = -κ)
    (hab : T + F A B C (u + (x₁ + 2 * x₂) / 6) (v + (y₁ + 2 * y₂) / 6) = 0)
    (hbc : T + F A B C (u - (2 * x₁ + x₂) / 6) (v - (2 * y₁ + y₂) / 6) = 0)
    (hca : T + F A B C (u + (x₁ - x₂) / 6) (v + (y₁ - y₂) / 6) = 0) :
    u = 0 ∧ v = 0 ∧ 9 * A = -(y₁ ^ 2 + y₂ ^ 2 + y₁ * y₂) ∧
      18 * B = 2 * x₁ * y₁ + 2 * x₂ * y₂ + x₁ * y₂ + x₂ * y₁ ∧ 9 * C = -(x₁ ^ 2 + x₂ ^ 2 + x₁ * x₂) := by
  simp only [F] at ha hb hc hab hbc hca
  have h1 : A * x₁ ^ 2 + 2 * B * x₁ * y₁ + C * y₁ ^ 2 = -4 * κ := by
    linear_combination 2 * ha + 2 * hb - 4 * hab
  have h2 : A * x₂ ^ 2 + 2 * B * x₂ * y₂ + C * y₂ ^ 2 = -4 * κ := by
    linear_combination 2 * hb + 2 * hc - 4 * hbc
  have h3 : A * (x₁ + x₂) ^ 2 + 2 * B * (x₁ + x₂) * (y₁ + y₂) + C * (y₁ + y₂) ^ 2 = -4 * κ := by
    linear_combination 2 * ha + 2 * hc - 4 * hca
  have h4 : A * x₁ * x₂ + B * (x₁ * y₂ + x₂ * y₁) + C * y₁ * y₂ = 2 * κ := by
    linear_combination (h3 - h1 - h2) / 2
  obtain ⟨eA, eB, eC⟩ := form_eq h1 h2 h3
  -- the centre
  have l1 : x₁ * (A * u + B * v) + y₁ * (B * u + C * v) = 0 := by
    linear_combination (ha - hb) / 2 - (h1 + 2 * h4) / 6
  have l2 : x₂ * (A * u + B * v) + y₂ * (B * u + C * v) = 0 := by
    linear_combination (hb - hc) / 2 + (h2 + 2 * h4) / 6
  have m1 : A * u + B * v = 0 := by
    refine (mul_eq_zero.1 (?_ : (x₁ * y₂ - x₂ * y₁) * (A * u + B * v) = 0)).resolve_left hΔ
    linear_combination y₂ * l1 - y₁ * l2
  have m2 : B * u + C * v = 0 := by
    refine (mul_eq_zero.1 (?_ : (x₁ * y₂ - x₂ * y₁) * (B * u + C * v) = 0)).resolve_left hΔ
    linear_combination x₁ * l2 - x₂ * l1
  have hu : u = 0 := by
    refine (mul_eq_zero.1 (?_ : T * u = 0)).resolve_left hT.ne'
    rw [← hdet]; linear_combination C * m1 - B * m2
  have hv : v = 0 := by
    refine (mul_eq_zero.1 (?_ : T * v = 0)).resolve_left hT.ne'
    rw [← hdet]; linear_combination A * m2 - B * m1
  subst hu hv
  have hTκ : 3 * T = κ := by linear_combination 3 * ha - (4 * h1 + h2 + 4 * h4) / 3
  set Δ := x₁ * y₂ - x₂ * y₁ with hΔdef
  have hΔ2 : Δ ^ 2 ≠ 0 := pow_ne_zero 2 hΔ
  have hprod : Δ ^ 2 * (Δ ^ 2 * (A * C - B ^ 2)) = Δ ^ 2 * (12 * κ ^ 2) := by
    have : Δ ^ 2 * (Δ ^ 2 * (A * C - B ^ 2)) = (Δ ^ 2 * A) * (Δ ^ 2 * C) - (Δ ^ 2 * B) ^ 2 := by ring
    rw [this, eA, eB, eC, hΔdef]; ring
  have h5 := mul_left_cancel₀ hΔ2 hprod
  have h6 : Δ ^ 2 = 36 * κ := by
    refine mul_right_cancel₀ hκ.ne' ?_
    rw [hdet] at h5
    linear_combination 3 * h5 - Δ ^ 2 * hTκ
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩
  · refine mul_left_cancel₀ hΔ2 ?_
    linear_combination 9 * eA + (y₁ ^ 2 + y₂ ^ 2 + y₁ * y₂) * h6
  · refine mul_left_cancel₀ hΔ2 ?_
    linear_combination 18 * eB - (2 * x₁ * y₁ + 2 * x₂ * y₂ + x₁ * y₂ + x₂ * y₁) * h6
  · refine mul_left_cancel₀ hΔ2 ?_
    linear_combination 9 * eC + (x₁ ^ 2 + x₂ ^ 2 + x₁ * x₂) * h6

/-- The coefficients of the form in terms of the vertices. -/
theorem coeff_iff (a b c o h : ℂ) (S : ℝ) (ho : o = (a + b + c) / 3) :
    (9 * (h.re ^ 2 - S) = -((a.im - b.im) ^ 2 + (b.im - c.im) ^ 2 + (a.im - b.im) * (b.im - c.im)) ∧
      18 * (h.re * h.im) = 2 * (a.re - b.re) * (a.im - b.im) + 2 * (b.re - c.re) * (b.im - c.im) +
        (a.re - b.re) * (b.im - c.im) + (b.re - c.re) * (a.im - b.im) ∧
      9 * (h.im ^ 2 - S) = -((a.re - b.re) ^ 2 + (b.re - c.re) ^ 2 + (a.re - b.re) * (b.re - c.re))) ↔
    h ^ 2 = o ^ 2 - (a * b + b * c + c * a) / 3 ∧
      S = ‖h‖ ^ 2 / 2 + (‖a - b‖ ^ 2 + ‖b - c‖ ^ 2 + ‖c - a‖ ^ 2) / 36 := by
  have e : h ^ 2 = o ^ 2 - (a * b + b * c + c * a) / 3 ↔
      18 * h ^ 2 = 2 * ((a - b) ^ 2 + (b - c) ^ 2 + (a - b) * (b - c)) := by
    rw [ho]
    constructor
    · intro h; linear_combination 18 * h
    · intro h; linear_combination h / 18
  rw [e, Complex.ext_iff]
  simp only [sq_norm_eq]
  simp only [pow_two, Complex.add_re, Complex.add_im, Complex.mul_re, Complex.mul_im,
    Complex.sub_re, Complex.sub_im, Complex.re_ofNat, Complex.im_ofNat]
  constructor
  · rintro ⟨h1, h2, h3⟩
    exact ⟨⟨by linear_combination 2 * h1 - 2 * h3, by linear_combination 2 * h2⟩,
      by linear_combination (-1 / 18) * (h1 + h3)⟩
  · rintro ⟨⟨h1, h2⟩, h3⟩
    exact ⟨by linear_combination h1 / 4 - 9 * h3, by linear_combination h2 / 2,
      by linear_combination -h1 / 4 - 9 * h3⟩

/-- An ellipse with centre `o` and foci `o ± h` is the Steiner inellipse if and only if `o` is the centroid and
`h²` and the major axis have the values given here. -/
theorem key {a b c : ℂ} (ht : IsTriangle a b c) (hs : ‖h‖ < s) :
    IsSteinerInellipse a b c (o + h) (o - h) s ↔
      o = (a + b + c) / 3 ∧ h ^ 2 = o ^ 2 - (a * b + b * c + c * a) / 3 ∧
        s ^ 2 = ‖h‖ ^ 2 / 2 + (‖a - b‖ ^ 2 + ‖b - c‖ ^ 2 + ‖c - a‖ ^ 2) / 36 := by
  have hnd : ‖(o + h) - (o - h)‖ < 2 * s := by
    rw [show o + h - (o - h) = 2 * h by ring, norm_mul]; simpa using hs
  have h1 : IsSteinerInellipse a b c (o + h) (o - h) s ↔ TouchesAtMidpoint (o + h) (o - h) s a b ∧
      TouchesAtMidpoint (o + h) (o - h) s b c ∧ TouchesAtMidpoint (o + h) (o - h) s c a :=
    ⟨fun h => ⟨h.ab, h.bc, h.ca⟩, fun h => ⟨hnd, h.1, h.2.1, h.2.2⟩⟩
  rw [h1, touches_iff hs, touches_iff hs, touches_iff hs]
  have hsp : 0 < s := (norm_nonneg h).trans_lt hs
  have hT : 0 < (s ^ 2) ^ 2 - s ^ 2 * (h.re ^ 2 + h.im ^ 2) := by
    rw [← sq_norm_eq]
    have : ‖h‖ ^ 2 < s ^ 2 := by gcongr
    have h2 : 0 < s ^ 2 := by positivity
    nlinarith
  have hdet : (h.re ^ 2 - s ^ 2) * (h.im ^ 2 - s ^ 2) - (h.re * h.im) ^ 2 =
      (s ^ 2) ^ 2 - s ^ 2 * (h.re ^ 2 + h.im ^ 2) := by ring
  simp only [q_eq, Complex.add_re, Complex.add_im, Complex.div_ofNat_re, Complex.div_ofNat_im]
  constructor
  · rintro ⟨⟨h1, h2, h3⟩, ⟨h4, h5, -⟩, h6, h7, -⟩
    obtain ⟨κ, hκ⟩ : ∃ κ, κ = -((s ^ 2) ^ 2 - s ^ 2 * (h.re ^ 2 + h.im ^ 2) +
      F (h.re ^ 2 - s ^ 2) (h.re * h.im) (h.im ^ 2 - s ^ 2) (a.re - o.re) (a.im - o.im)) := ⟨_, rfl⟩
    have := forward (x₁ := a.re - b.re) (y₁ := a.im - b.im) (x₂ := b.re - c.re) (y₂ := b.im - c.im)
      (u := (a.re + b.re + c.re) / 3 - o.re) (v := (a.im + b.im + c.im) / 3 - o.im) (κ := κ)
      ht (by rw [hκ]; linarith) hdet hT
      (by rw [hκ, neg_neg]; congr 2 <;> ring)
      (by rw [hκ, neg_neg, h2]; congr 2 <;> ring)
      (by rw [hκ, neg_neg, h2, h5]; congr 2 <;> ring)
      (by rw [← h1]; congr 2 <;> ring)
      (by rw [← h4]; congr 2 <;> ring)
      (by rw [← h6]; congr 2 <;> ring)
    obtain ⟨hu, hv, h8⟩ := this
    have ho : o = (a + b + c) / 3 := by
      refine Complex.ext ?_ ?_
      · simp; linarith
      · simp; linarith
    exact ⟨ho, (coeff_iff a b c o h (s ^ 2) ho).1 h8⟩
  · rintro ⟨ho, h2⟩
    obtain ⟨eA, eB, eC⟩ := (coeff_iff a b c o h (s ^ 2) ho).2 h2
    have hor : o.re = (a.re + b.re + c.re) / 3 := by rw [ho]; simp
    have hoi : o.im = (a.im + b.im + c.im) / 3 := by rw [ho]; simp
    rw [← hdet]
    have eA' : h.re ^ 2 - s ^ 2 = -((a.im - b.im) ^ 2 + (b.im - c.im) ^ 2 +
      (a.im - b.im) * (b.im - c.im)) / 9 := by linarith
    have eB' : h.re * h.im = (2 * (a.re - b.re) * (a.im - b.im) + 2 * (b.re - c.re) * (b.im - c.im) +
        (a.re - b.re) * (b.im - c.im) + (b.re - c.re) * (a.im - b.im)) / 18 := by linarith
    have eC' : h.im ^ 2 - s ^ 2 = -((a.re - b.re) ^ 2 + (b.re - c.re) ^ 2 +
      (a.re - b.re) * (b.re - c.re)) / 9 := by linarith
    have hΔ : 0 < ((a.re - b.re) * (b.im - c.im) - (b.re - c.re) * (a.im - b.im)) ^ 2 := by
      have := ht; unfold IsTriangle at this; positivity
    have hv (x : ℂ) (hx : x = a ∨ x = b ∨ x = c) : (h.re ^ 2 - s ^ 2) * (h.im ^ 2 - s ^ 2) - (h.re * h.im) ^ 2 +
        F (h.re ^ 2 - s ^ 2) (h.re * h.im) (h.im ^ 2 - s ^ 2) (x.re - o.re) (x.im - o.im) =
        -(((a.re - b.re) * (b.im - c.im) - (b.re - c.re) * (a.im - b.im)) ^ 2) / 36 := by
      rw [eA', eB', eC', hor, hoi, F]
      rcases hx with rfl | rfl | rfl <;> ring
    rw [hv a (by simp), hv b (by simp), hv c (by simp)]
    refine ⟨⟨?_, rfl, by linarith⟩, ⟨?_, rfl, by linarith⟩, ?_, rfl, by linarith⟩
    all_goals rw [eA', eB', eC', hor, hoi, F]; ring

/-- For every triangle there is such an ellipse, the **Steiner inellipse**, and it is unique: any two have the
same foci (up to order) and the same major axis. -/
theorem existsUnique_steinerInellipse {a b c : ℂ} (ht : IsTriangle a b c) :
    (∃ g₁ g₂ s, IsSteinerInellipse a b c g₁ g₂ s) ∧
      ∀ g₁ g₂ s g₁' g₂' s', IsSteinerInellipse a b c g₁ g₂ s → IsSteinerInellipse a b c g₁' g₂' s' →
        s = s' ∧ ((g₁ = g₁' ∧ g₂ = g₂') ∨ (g₁ = g₂' ∧ g₂ = g₁')) := by
  have hform {g₁ g₂ : ℂ} {s : ℝ} (h : IsSteinerInellipse a b c g₁ g₂ s) :
      (g₁ + g₂) / 2 = (a + b + c) / 3 ∧ ((g₁ - g₂) / 2) ^ 2 = ((g₁ + g₂) / 2) ^ 2 - (a * b + b * c + c * a) / 3 ∧
        s ^ 2 = ‖(g₁ - g₂) / 2‖ ^ 2 / 2 + (‖a - b‖ ^ 2 + ‖b - c‖ ^ 2 + ‖c - a‖ ^ 2) / 36 := by
    have h1 : ‖(g₁ - g₂) / 2‖ < s := by have := h.nondeg; rw [norm_div, Complex.norm_ofNat]; linarith
    refine (key ht h1).1 ?_
    convert h using 1 <;> ring
  constructor
  · obtain ⟨w, hw⟩ := IsAlgClosed.exists_pow_nat_eq
      (((a + b + c) / 3) ^ 2 - (a * b + b * c + c * a) / 3) (n := 2) (by norm_num)
    set S := ‖w‖ ^ 2 / 2 + (‖a - b‖ ^ 2 + ‖b - c‖ ^ 2 + ‖c - a‖ ^ 2) / 36 with hS
    obtain ⟨eA, eB, eC⟩ := (coeff_iff a b c _ w S rfl).2 ⟨hw, hS⟩
    have hab : 0 < ‖a - b‖ := by
      refine norm_pos_iff.2 fun h0 => ht ?_
      have h1 := congrArg Complex.re h0; have h2 := congrArg Complex.im h0
      simp only [Complex.sub_re, Complex.sub_im, Complex.zero_re, Complex.zero_im] at h1 h2
      rw [h1, h2]; ring
    have hSp : 0 < S := by positivity
    have hΔ : 0 < ((a.re - b.re) * (b.im - c.im) - (b.re - c.re) * (a.im - b.im)) ^ 2 := by
      have := ht; unfold IsTriangle at this; positivity
    have h1 : S * (S - ‖w‖ ^ 2) =
        ((a.re - b.re) * (b.im - c.im) - (b.re - c.re) * (a.im - b.im)) ^ 2 / 108 := by
      have e1 : S * (S - ‖w‖ ^ 2) = (9 * (w.re ^ 2 - S)) * (9 * (w.im ^ 2 - S)) / 81 -
          (18 * (w.re * w.im)) ^ 2 / 324 := by rw [sq_norm_eq]; ring
      rw [e1, eA, eB, eC]; ring
    have h2 : 0 < S - ‖w‖ ^ 2 := by
      refine (mul_pos_iff_of_pos_left hSp).1 ?_
      rw [h1]; positivity
    have h3 : ‖w‖ < √S := Real.lt_sqrt_of_sq_lt (by linarith)
    exact ⟨_, _, √S, (key ht h3).2 ⟨rfl, hw, by rw [Real.sq_sqrt hSp.le]⟩⟩
  · intro g₁ g₂ s g₁' g₂' s' h h'
    obtain ⟨h1, h2, h3⟩ := hform h
    obtain ⟨h1', h2', h3'⟩ := hform h'
    have h4 : ((g₁ - g₂) / 2) ^ 2 = ((g₁' - g₂') / 2) ^ 2 := by rw [h2, h2', h1, h1']
    have hsp : 0 < s := by have := h.nondeg; linarith [norm_nonneg (g₁ - g₂)]
    have hsp' : 0 < s' := by have := h'.nondeg; linarith [norm_nonneg (g₁' - g₂')]
    have h5 : ‖(g₁ - g₂) / 2‖ ^ 2 = ‖(g₁' - g₂') / 2‖ ^ 2 := by rw [← norm_pow, h4, norm_pow]
    refine ⟨?_, ?_⟩
    · rw [h5, ← h3'] at h3
      exact (pow_left_inj₀ hsp.le hsp'.le two_ne_zero).1 h3
    · have h6 := h1.trans h1'.symm
      rcases sq_eq_sq_iff_eq_or_eq_neg.1 h4 with h7 | h7
      · left; exact ⟨by linear_combination h6 + h7, by linear_combination h6 - h7⟩
      · right; exact ⟨by linear_combination h6 + h7, by linear_combination h6 - h7⟩

/-- Q1568612, **Marden's theorem**: let `a, b, c` be the vertices of a (non-degenerate) triangle in the complex
plane, the zeros of the cubic polynomial `p = (z - a)(z - b)(z - c)`. Then the foci `g₁, g₂` of its Steiner
inellipse, the ellipse inscribed in the triangle which touches the sides at their midpoints, are the zeros of
the derivative: `p' = 3 (z - g₁)(z - g₂)`. (This ellipse exists and is unique by
`existsUnique_steinerInellipse`.) -/
theorem marden {a b c g₁ g₂ : ℂ} {s : ℝ} (ht : IsTriangle a b c) (h : IsSteinerInellipse a b c g₁ g₂ s) :
    derivative ((X - C a) * (X - C b) * (X - C c)) = C 3 * ((X - C g₁) * (X - C g₂)) := by
  have h1 : ‖(g₁ - g₂) / 2‖ < s := by have := h.nondeg; rw [norm_div, Complex.norm_ofNat]; linarith
  have h2 := (key (o := (g₁ + g₂) / 2) (h := (g₁ - g₂) / 2) ht h1).1 (by convert h using 1 <;> ring)
  have h3 := (derivative_iff a b c _ _).2 ⟨h2.1, h2.2.1⟩
  rw [h3]
  congr 3 <;> congr 1 <;> ring

/-- The vertices `0, 3, 3i` form a triangle. -/
example : IsTriangle 0 3 (3 * Complex.I) := by simp [IsTriangle]

end Thousand.Marden
