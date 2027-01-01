import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Convex.Between
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
import Mathlib.Geometry.Euclidean.Sphere.Basic
import Mathlib.Tactic

/-!
# Pompeiu's theorem

The plane is the complex plane. The rotation by 60 degrees about `A` that maps `B` to `C` maps `P` to a point `Q`, and
the triangle `P, Q, C` has the side lengths `PA`, `PB`, `PC`.
-/

set_option autoImplicit false

open Complex ComplexConjugate

namespace Thousand.PompeiuTriangle

theorem collinear_iff (x y z : ℂ) : Collinear ℝ {x, y, z} ↔ ((y - x) * conj (z - x)).im = 0 := by
  rw [collinear_iff_of_mem (p₀ := x) (by simp)]
  constructor
  · rintro ⟨v, hv⟩
    obtain ⟨a, ha⟩ := hv y (by simp)
    obtain ⟨b, hb⟩ := hv z (by simp)
    simp only [vadd_eq_add, real_smul] at ha hb
    rw [ha, hb]; simp; ring
  · intro h
    by_cases hy : y = x
    · refine ⟨z - x, ?_⟩
      rintro p (rfl | rfl | rfl)
      · exact ⟨0, by simp⟩
      · exact ⟨0, by simp [hy]⟩
      · exact ⟨1, by simp⟩
    · refine ⟨y - x, ?_⟩
      have hn : normSq (y - x) ≠ 0 := by simpa [sub_eq_zero] using hy
      rintro p (rfl | rfl | rfl)
      · exact ⟨0, by simp⟩
      · exact ⟨1, by simp⟩
      · refine ⟨((y - x) * conj (p - x)).re / normSq (y - x), ?_⟩
        simp only [vadd_eq_add, real_smul]
        rw [← sub_eq_iff_eq_add]
        have hn' := hn
        rw [normSq_apply] at hn'
        simp only [mul_im, conj_re, conj_im, sub_re, sub_im] at h
        apply Complex.ext
        · simp only [ofReal_re, ofReal_im, zero_mul, sub_zero, add_zero, mul_re, mul_im, conj_re, conj_im, sub_re, sub_im, normSq_apply] at hn' ⊢
          rw [div_mul_eq_mul_div, eq_div_iff hn']
          linear_combination (y.im - x.im) * h
        · simp only [ofReal_re, ofReal_im, zero_mul, sub_zero, add_zero, mul_re, mul_im, conj_re, conj_im, sub_re, sub_im, normSq_apply] at hn' ⊢
          rw [div_mul_eq_mul_div, eq_div_iff hn']
          linear_combination (-(y.re - x.re)) * h

/-- An equilateral triangle in the plane: the third vertex arises from the second one by a rotation by 60 degrees. -/
theorem exists_rotation {A B C : ℂ} (hAB : A ≠ B) (h1 : dist A B = dist B C) (h2 : dist B C = dist C A) :
    ∃ w : ℂ, w.re = 1 / 2 ∧ w.im ^ 2 = 3 / 4 ∧ C - A = w * (B - A) := by
  have hb : B - A ≠ 0 := sub_ne_zero.2 hAB.symm
  have hb' : 0 < ‖B - A‖ := norm_pos_iff.2 hb
  set w := (C - A) / (B - A) with hw
  have hC : C - A = w * (B - A) := by rw [hw]; field_simp
  have n1 : normSq w = 1 := by
    have : ‖w‖ = 1 := by
      rw [hw, norm_div, ← dist_eq_norm, ← dist_eq_norm, ← h2, ← h1, dist_comm A B, div_self]
      rw [dist_eq_norm]; exact hb'.ne'
    rw [normSq_eq_norm_sq, this]; norm_num
  have n2 : normSq (w - 1) = 1 := by
    have : ‖w - 1‖ = 1 := by
      have e : w - 1 = (C - B) / (B - A) := by rw [hw]; field_simp; ring
      rw [e, norm_div, ← dist_eq_norm, ← dist_eq_norm, dist_comm C B, ← h1, dist_comm A B, div_self]
      rw [dist_eq_norm]; exact hb'.ne'
    rw [normSq_eq_norm_sq, this]; norm_num
  rw [normSq_apply] at n1 n2
  simp only [sub_re, sub_im, one_re, one_im] at n2
  have h3 : w.re = 1 / 2 := by linarith
  refine ⟨w, h3, ?_, hC⟩
  rw [h3] at n1; linarith

/-- Q3534036, **Pompeiu's theorem**: let `ABC` be an equilateral triangle in the plane and `P` a point of the plane.
Then there is a triangle `XYZ`, possibly degenerate, whose side lengths are `PA`, `PB` and `PC`, and this triangle is
degenerate if and only if `P` lies on the circle through `A`, `B` and `C`. -/
theorem pompeiu {A B C : ℂ} (hAB : A ≠ B) (h1 : dist A B = dist B C) (h2 : dist B C = dist C A) (P : ℂ) :
    ∃ X Y Z : ℂ, dist X Y = dist P A ∧ dist Y Z = dist P B ∧ dist Z X = dist P C ∧
      (Collinear ℝ {X, Y, Z} ↔ EuclideanGeometry.Cospherical ({A, B, C, P} : Set ℂ)) := by
  obtain ⟨w, hwr, hwi, hC⟩ := exists_rotation hAB h1 h2
  have hw2 : w ^ 2 = w - 1 := by
    apply Complex.ext <;> simp only [pow_two, mul_re, mul_im, sub_re, sub_im, one_re, one_im]
    · rw [hwr]; linarith
    · rw [hwr]; ring
  have hw1 : ‖w‖ = 1 := by
    have : normSq w = 1 := by rw [normSq_apply, hwr]; linarith
    rw [normSq_eq_norm_sq] at this
    exact (pow_eq_one_iff_of_nonneg (norm_nonneg w) two_ne_zero).1 this
  have hw1' : ‖w - 1‖ = 1 := by rw [← hw2, norm_pow, hw1]; norm_num
  refine ⟨P, A + w * (P - A), C, ?_, ?_, dist_comm _ _, ?_⟩
  · rw [dist_eq_norm, dist_eq_norm, ← norm_neg, show -(P - (A + w * (P - A))) = (w - 1) * (P - A) by ring, norm_mul,
      hw1', one_mul]
  · rw [dist_eq_norm, dist_eq_norm, show A + w * (P - A) - C = w * (P - B) by linear_combination -hC, norm_mul, hw1,
      one_mul]
  rw [collinear_iff]
  -- coordinates with the origin `A`
  obtain ⟨b, hb⟩ : ∃ b, b = B - A := ⟨_, rfl⟩
  obtain ⟨p, hp⟩ : ∃ p, p = P - A := ⟨_, rfl⟩
  have hb0 : b.re ^ 2 + b.im ^ 2 ≠ 0 := by
    have h3 : normSq b ≠ 0 := by rw [hb]; simpa [sub_eq_zero] using hAB.symm
    rw [normSq_apply] at h3; intro h; exact h3 (by linarith)
  have e1 : (A + w * (P - A) - P) * conj (C - P) = (w * p - p) * conj (w * b - p) := by
    rw [hp, hb, ← hC]; congr 1
    · ring
    · congr 1; ring
  have e2 : ((w * p - p) * conj (w * b - p)).im =
      w.im * (2 / 3 * ((3 / 2 * b.re - w.im * b.im) * p.re + (3 / 2 * b.im + w.im * b.re) * p.im)
        - (p.re ^ 2 + p.im ^ 2)) := by
    simp only [mul_im, mul_re, sub_re, sub_im, conj_re, conj_im, hwr]
    linear_combination (-(1 / 3) * (b.im * p.re - b.re * p.im)) * hwi
  have hwi0 : w.im ≠ 0 := by intro h; rw [h] at hwi; norm_num at hwi
  rw [e1, e2, mul_eq_zero, or_iff_right hwi0]
  constructor
  · intro h
    refine ⟨A + (b + w * b) / 3, ‖(b + w * b) / 3‖, ?_⟩
    have key (x : ℂ) (hx : normSq (x - (b + w * b) / 3) = normSq ((b + w * b) / 3)) :
        dist (A + x) (A + (b + w * b) / 3) = ‖(b + w * b) / 3‖ := by
      rw [dist_eq_norm, add_sub_add_left_eq_sub]
      rw [normSq_eq_norm_sq, normSq_eq_norm_sq] at hx
      exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).1 hx
    have d3 : (b + w * b) / 3 = ((1 / 3 : ℝ) : ℂ) * (b + w * b) := by push_cast; ring
    intro x hx
    rcases hx with hx | hx | hx | hx <;> rw [hx]
    · have := key 0 (by rw [zero_sub, normSq_neg]); simpa using this
    · have := key b (by
        rw [d3]
        simp only [normSq_apply, sub_re, sub_im, ofReal_re, ofReal_im, zero_mul, sub_zero, add_zero, add_re, add_im, mul_re, mul_im, hwr]
        ring)
      rwa [show A + b = B by rw [hb]; ring] at this
    · have := key (w * b) (by
        rw [d3]
        simp only [normSq_apply, sub_re, sub_im, ofReal_re, ofReal_im, zero_mul, sub_zero, add_zero, add_re, add_im, mul_re, mul_im, hwr]
        linear_combination (1 / 3 * (b.re ^ 2 + b.im ^ 2)) * hwi)
      rwa [show A + w * b = C by rw [hb, ← hC]; ring] at this
    · have := key p (by
        rw [d3]
        simp only [normSq_apply, sub_re, sub_im, ofReal_re, ofReal_im, zero_mul, sub_zero, add_zero, add_re, add_im, mul_re, mul_im, hwr]
        linear_combination -h)
      rwa [show A + p = P by rw [hp]; ring] at this
  · rintro ⟨c, r, hc⟩
    obtain ⟨d, hd⟩ : ∃ d, d = c - A := ⟨_, rfl⟩
    have key (x : ℂ) (hx : x ∈ ({A, B, C, P} : Set ℂ)) : normSq (x - A - d) = normSq d := by
      have a1 := hc x hx
      have a2 := hc A (by simp)
      rw [dist_eq_norm] at a1 a2
      rw [normSq_eq_norm_sq, normSq_eq_norm_sq, hd, show x - A - (c - A) = x - c by ring, a1, norm_sub_rev, a2]
    have k1 := key B (by simp)
    have k2 := key C (by simp)
    have k3 := key P (by simp)
    rw [← hb] at k1; rw [hC, ← hb] at k2; rw [← hp] at k3
    simp only [normSq_apply, sub_re, sub_im, mul_re, mul_im, hwr] at k1 k2 k3
    have l1 : 2 * (b.re * d.re + b.im * d.im) = b.re ^ 2 + b.im ^ 2 := by linarith
    have l2 : 2 * ((1 / 2 * b.re - w.im * b.im) * d.re + (1 / 2 * b.im + w.im * b.re) * d.im) =
        b.re ^ 2 + b.im ^ 2 := by linear_combination -k2 + (b.re ^ 2 + b.im ^ 2) * hwi
    have l3 : 2 * w.im * (b.re * d.im - b.im * d.re) = (b.re ^ 2 + b.im ^ 2) / 2 := by linarith
    have l3' : b.re * d.im - b.im * d.re = w.im * (b.re ^ 2 + b.im ^ 2) / 3 := by
      linear_combination (2 / 3 * w.im) * l3 - (4 / 3 * (b.re * d.im - b.im * d.re)) * hwi
    have m1 : d.re = 1 / 2 * b.re - w.im * b.im / 3 := by
      refine mul_left_cancel₀ hb0 ?_
      linear_combination (b.re / 2) * l1 - b.im * l3'
    have m2 : d.im = 1 / 2 * b.im + w.im * b.re / 3 := by
      refine mul_left_cancel₀ hb0 ?_
      linear_combination (b.im / 2) * l1 + b.re * l3'
    rw [m1, m2] at k3
    linear_combination -k3

end Thousand.PompeiuTriangle
