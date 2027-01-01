import Thousand.GeometryErected
import Mathlib.Geometry.Euclidean.Sphere.Tangent
import Mathlib.Analysis.Complex.Isometry
import Mathlib.Tactic

/-! # Tangential quadrilaterals: Pitot's theorem and Newton's theorem

The plane is `ℂ`; `orient a b c` is twice the signed area of the triangle `a b c`. -/

namespace Thousand.Tangential

open Complex EuclideanGeometry Thousand.GeometryErected

/-- `A B C D` is a (strictly) convex quadrilateral with the vertices in this cyclic order: at every vertex the boundary turns to
the same side. -/
def IsConvexQuad (A B C D : ℂ) : Prop :=
  (0 < orient A B C ∧ 0 < orient B C D ∧ 0 < orient C D A ∧ 0 < orient D A B) ∨
  (orient A B C < 0 ∧ orient B C D < 0 ∧ orient C D A < 0 ∧ orient D A B < 0)

/-- The circle `s` touches the side `A B`: the line is tangent at a point of the segment. -/
def Touches (s : Sphere ℂ) (A B : ℂ) : Prop := ∃ T ∈ segment ℝ A B, s.IsTangentAt T line[ℝ, A, B]

/-- `s` is an incircle of the quadrilateral: a circle of positive radius that touches the four sides. -/
structure IsIncircle (s : Sphere ℂ) (A B C D : ℂ) : Prop where
  pos : 0 < s.radius
  ab : Touches s A B
  bc : Touches s B C
  cd : Touches s C D
  da : Touches s D A

theorem Touches.symm {s : Sphere ℂ} {A B : ℂ} (h : Touches s A B) : Touches s B A := by
  obtain ⟨T, hT, h⟩ := h
  exact ⟨T, by rwa [segment_symm], by rwa [Set.pair_comm]⟩

theorem exists_unit {A B : ℂ} (h : A ≠ B) : ∃ u : ℂ, u.re ^ 2 + u.im ^ 2 = 1 ∧
    B.re = A.re + dist A B * u.re ∧ B.im = A.im + dist A B * u.im := by
  have hd : dist A B ≠ 0 := dist_ne_zero.2 h
  have h1 := dist_sq A B
  refine ⟨⟨(B.re - A.re) / dist A B, (B.im - A.im) / dist A B⟩, ?_, by simp only; field_simp; ring, by
    simp only; field_simp; ring⟩
  simp only [div_pow]; rw [← add_div, h1, div_eq_one_iff_eq (by rw [← h1]; positivity)]; ring

theorem touches_of {A B u I : ℂ} {r t : ℝ} (hu : u.re ^ 2 + u.im ^ 2 = 1) (hB1 : B.re = A.re + dist A B * u.re)
    (hB2 : B.im = A.im + dist A B * u.im) (hr : 0 ≤ r) (ht : 0 ≤ t) (htl : t ≤ dist A B) (hAB : A ≠ B)
    (h1 : I.re = A.re + t * u.re - r * u.im) (h2 : I.im = A.im + t * u.im + r * u.re) : Touches ⟨I, r⟩ A B := by
  have hl : 0 < dist A B := dist_pos.2 hAB
  set l := dist A B
  have hT : (⟨A.re + t * u.re, A.im + t * u.im⟩ : ℂ) = (1 - t / l) • A + (t / l) • B := by
    apply Complex.ext
    · simp only [Complex.add_re, Complex.smul_re, smul_eq_mul, hB1]; field_simp; ring
    · simp only [Complex.add_im, Complex.smul_im, smul_eq_mul, hB2]; field_simp; ring
  have hseg : (⟨A.re + t * u.re, A.im + t * u.im⟩ : ℂ) ∈ segment ℝ A B :=
    ⟨1 - t / l, t / l, by rw [sub_nonneg, div_le_one hl]; exact htl, by positivity, by ring, hT.symm⟩
  refine ⟨_, hseg, ?_, ?_, ?_⟩
  · rw [mem_sphere, ← sq_eq_sq₀ dist_nonneg hr, dist_sq]
    simp only [h1, h2]; linear_combination r ^ 2 * hu
  · rw [← SetLike.mem_coe]; exact convexHull_subset_affineSpan _ (by rw [convexHull_pair]; exact hseg)
  · refine affineSpan_le.2 ?_
    rintro x (rfl | rfl)
    · rw [SetLike.mem_coe, Sphere.mem_orthRadius_iff_inner_left, vsub_eq_sub, vsub_eq_sub, ← dot_eq_inner]
      simp only [dot, sub_re, sub_im, h1, h2]; ring
    · rw [SetLike.mem_coe, Sphere.mem_orthRadius_iff_inner_left, vsub_eq_sub, vsub_eq_sub, ← dot_eq_inner]
      simp only [dot, sub_re, sub_im, h1, h2, hB1, hB2]; ring

theorem of_touches {A B u : ℂ} {s : Sphere ℂ} (h : Touches s A B) (hu : u.re ^ 2 + u.im ^ 2 = 1)
    (hB1 : B.re = A.re + dist A B * u.re) (hB2 : B.im = A.im + dist A B * u.im) (hAB : A ≠ B) :
    ∃ t q : ℝ, 0 ≤ t ∧ t ≤ dist A B ∧ q ^ 2 = s.radius ^ 2 ∧
      s.center.re = A.re + t * u.re - q * u.im ∧ s.center.im = A.im + t * u.im + q * u.re := by
  have hl : 0 < dist A B := dist_pos.2 hAB
  obtain ⟨T, ⟨a, b, ha, hb, hab, rfl⟩, hT⟩ := h
  have e1 := hT.inner_left_eq_zero_of_mem (right_mem_affineSpan_pair ℝ A B)
  have e2 := hT.inner_left_eq_zero_of_mem (left_mem_affineSpan_pair ℝ A B)
  have e3 := hT.mem_sphere
  have hr := s.radius_nonneg_of_mem e3
  rw [mem_sphere, ← sq_eq_sq₀ dist_nonneg hr, dist_sq] at e3
  rw [vsub_eq_sub, vsub_eq_sub, ← dot_eq_inner] at e1 e2
  obtain rfl : a = 1 - b := by linarith
  set l := dist A B
  set c := s.center
  simp only [dot, sub_re, sub_im, add_re, add_im, smul_re, smul_im, smul_eq_mul, hB1, hB2] at e1 e2 e3
  have e4 : ((A.re + b * l * u.re) - c.re) * u.re + ((A.im + b * l * u.im) - c.im) * u.im = 0 := by
    refine (mul_eq_zero.1 (?_ : l * _ = 0)).resolve_left hl.ne'
    linear_combination e1 - e2
  refine ⟨b * l, (c.im - A.im) * u.re - (c.re - A.re) * u.im, by positivity, by nlinarith, ?_, ?_, ?_⟩
  · rw [← e3]
    linear_combination (((A.re + b * l * u.re) - c.re) ^ 2 + ((A.im + b * l * u.im) - c.im) ^ 2) * hu
      - (((A.re + b * l * u.re) - c.re) * u.re + ((A.im + b * l * u.im) - c.im) * u.im) * e4
  · linear_combination (-u.re) * e4 - (c.re - A.re - b * l * u.re) * hu
  · linear_combination (-u.im) * e4 - (c.im - A.im - b * l * u.im) * hu

/-- Two sides with a common end: the centre is on the inner side of both. `c, s` are the directions, `b, b'` the tangent
lengths. -/
theorem corner {c1 s1 c2 s2 b b' p q r : ℝ} (h1 : c1 ^ 2 + s1 ^ 2 = 1) (h2 : c2 ^ 2 + s2 ^ 2 = 1) (hs : 0 < c1 * s2 - s1 * c2)
    (hb : 0 ≤ b) (hb' : 0 ≤ b') (hr : 0 < r) (hp : p ^ 2 = r ^ 2) (hq : q ^ 2 = r ^ 2)
    (e1 : -b * c1 - p * s1 = b' * c2 - q * s2) (e2 : -b * s1 + p * c1 = b' * s2 + q * c2) : b = b' ∧ p = r ∧ q = r := by
  have hbb : b = b' := by
    rw [← sq_eq_sq₀ hb hb']
    have : b ^ 2 + p ^ 2 = b' ^ 2 + q ^ 2 := by
      linear_combination (-b * c1 - p * s1 + (b' * c2 - q * s2)) * e1 + (-b * s1 + p * c1 + (b' * s2 + q * c2)) * e2
        - (b ^ 2 + p ^ 2) * h1 + (b' ^ 2 + q ^ 2) * h2
    linarith
  subst hbb
  have hc : 0 < 1 + (c1 * c2 + s1 * s2) := by
    nlinarith [sq_nonneg (c1 + c2), sq_nonneg (s1 + s2), sq_nonneg (c1 - c2), sq_nonneg (s1 - s2), mul_pos hs hs]
  have f1 : b * (1 + (c1 * c2 + s1 * s2)) = q * (c1 * s2 - s1 * c2) := by
    linear_combination (-c1) * e1 - s1 * e2 - b * h1
  have f2 : b * (1 + (c1 * c2 + s1 * s2)) = p * (c1 * s2 - s1 * c2) := by
    linear_combination (-c2) * e1 - s2 * e2 - b * h2
  have g : ∀ x : ℝ, x ^ 2 = r ^ 2 → b * (1 + (c1 * c2 + s1 * s2)) = x * (c1 * s2 - s1 * c2) → x = r := by
    intro x hx h
    rcases sq_eq_sq_iff_eq_or_eq_neg.1 hx with h' | h'
    · exact h'
    · have := mul_nonneg hb hc.le
      rw [h, h'] at this; nlinarith [mul_pos hr hs]
  exact ⟨rfl, g p hp f2, g q hq f1⟩

theorem cross_pos {l m x : ℝ} (hl : 0 < l) (hm : 0 < m) (h : 0 < l * m * x) : 0 < x :=
  pos_of_mul_pos_right h (mul_pos hl hm).le

/-- The directions and lengths of the sides of a counterclockwise convex quadrilateral. -/
theorem frame {A B C D : ℂ} (h : 0 < orient A B C ∧ 0 < orient B C D ∧ 0 < orient C D A ∧ 0 < orient D A B) :
    (A ≠ B ∧ B ≠ C ∧ C ≠ D ∧ D ≠ A) ∧ ∃ u v w x : ℂ,
      (u.re ^ 2 + u.im ^ 2 = 1 ∧ B.re = A.re + dist A B * u.re ∧ B.im = A.im + dist A B * u.im) ∧
      (v.re ^ 2 + v.im ^ 2 = 1 ∧ C.re = B.re + dist B C * v.re ∧ C.im = B.im + dist B C * v.im) ∧
      (w.re ^ 2 + w.im ^ 2 = 1 ∧ D.re = C.re + dist C D * w.re ∧ D.im = C.im + dist C D * w.im) ∧
      (x.re ^ 2 + x.im ^ 2 = 1 ∧ A.re = D.re + dist D A * x.re ∧ A.im = D.im + dist D A * x.im) ∧
      0 < u.re * v.im - u.im * v.re ∧ 0 < v.re * w.im - v.im * w.re ∧ 0 < w.re * x.im - w.im * x.re ∧
      0 < x.re * u.im - x.im * u.re := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  have n1 : A ≠ B := by rintro rfl; simp [orient] at h1
  have n2 : B ≠ C := by rintro rfl; simp [orient] at h2
  have n3 : C ≠ D := by rintro rfl; simp [orient] at h3
  have n4 : D ≠ A := by rintro rfl; simp [orient] at h4
  obtain ⟨u, u1, u2, u3⟩ := exists_unit n1
  obtain ⟨v, v1, v2, v3⟩ := exists_unit n2
  obtain ⟨w, w1, w2, w3⟩ := exists_unit n3
  obtain ⟨x, x1, x2, x3⟩ := exists_unit n4
  refine ⟨⟨n1, n2, n3, n4⟩, u, v, w, x, ⟨u1, u2, u3⟩, ⟨v1, v2, v3⟩, ⟨w1, w2, w3⟩, ⟨x1, x2, x3⟩, ?_, ?_, ?_, ?_⟩
  · refine cross_pos (dist_pos.2 n1) (dist_pos.2 n2) (lt_of_lt_of_eq h1 ?_)
    simp only [orient, sub_re, sub_im]; rw [v2, v3]
    linear_combination (B.im - A.im + dist B C * v.im) * u2 - (B.re - A.re + dist B C * v.re) * u3
      - dist A B * u.im * (u2) + dist A B * u.re * u3
  · refine cross_pos (dist_pos.2 n2) (dist_pos.2 n3) (lt_of_lt_of_eq h2 ?_)
    simp only [orient, sub_re, sub_im]; rw [w2, w3]
    linear_combination (C.im - B.im + dist C D * w.im) * v2 - (C.re - B.re + dist C D * w.re) * v3
      - dist B C * v.im * (v2) + dist B C * v.re * v3
  · refine cross_pos (dist_pos.2 n3) (dist_pos.2 n4) (lt_of_lt_of_eq h3 ?_)
    simp only [orient, sub_re, sub_im]; rw [x2, x3]
    linear_combination (D.im - C.im + dist D A * x.im) * w2 - (D.re - C.re + dist D A * x.re) * w3
      - dist C D * w.im * (w2) + dist C D * w.re * w3
  · refine cross_pos (dist_pos.2 n4) (dist_pos.2 n1) (lt_of_lt_of_eq h4 ?_)
    simp only [orient, sub_re, sub_im]; rw [u2, u3]
    linear_combination (A.im - D.im + dist A B * u.im) * x2 - (A.re - D.re + dist A B * u.re) * x3
      - dist D A * x.im * (x2) + dist D A * x.re * x3

/-- The easy half of Pitot's theorem: tangent lengths. Convexity is not needed. -/
theorem IsIncircle.sum_eq {s : Sphere ℂ} {A B C D : ℂ} (h : IsIncircle s A B C D) :
    dist A B + dist C D = dist B C + dist D A := by
  obtain ⟨-, ⟨T1, m1, t1⟩, ⟨T2, m2, t2⟩, ⟨T3, m3, t3⟩, ⟨T4, m4, t4⟩⟩ := h
  have l := fun X Y : ℂ => left_mem_affineSpan_pair ℝ X Y
  have r := fun X Y : ℂ => right_mem_affineSpan_pair ℝ X Y
  have e1 := t1.dist_eq_of_mem_of_mem t2 (r A B) (l B C)
  have e2 := t2.dist_eq_of_mem_of_mem t3 (r B C) (l C D)
  have e3 := t3.dist_eq_of_mem_of_mem t4 (r C D) (l D A)
  have e4 := t4.dist_eq_of_mem_of_mem t1 (r D A) (l A B)
  rw [← dist_add_dist_of_mem_segment m1, ← dist_add_dist_of_mem_segment m2, ← dist_add_dist_of_mem_segment m3,
    ← dist_add_dist_of_mem_segment m4, dist_comm T1 B, dist_comm T2 C, dist_comm T3 D, dist_comm T4 A, e1, e2, e3, e4]
  ring

theorem bisect {c1 s1 c2 s2 : ℝ} (h1 : c1 ^ 2 + s1 ^ 2 = 1) (h2 : c2 ^ 2 + s2 ^ 2 = 1) (hs : 0 < c1 * s2 - s1 * c2) :
    ∃ p, 0 < p ∧ p * (c1 + c2) = -s1 + s2 ∧ p * (s1 + s2) = c1 - c2 ∧ 0 < 1 + (c1 * c2 + s1 * s2) := by
  have hc : 0 < 1 + (c1 * c2 + s1 * s2) := by
    nlinarith [sq_nonneg (c1 + c2), sq_nonneg (s1 + s2), sq_nonneg (c1 - c2), sq_nonneg (s1 - s2), mul_pos hs hs]
  refine ⟨(c1 * s2 - s1 * c2) / (1 + (c1 * c2 + s1 * s2)), by positivity, ?_, ?_, hc⟩
  · rw [div_mul_eq_mul_div, div_eq_iff hc.ne']; linear_combination s2 * h1 - s1 * h2
  · rw [div_mul_eq_mul_div, div_eq_iff hc.ne']; linear_combination (-c2) * h1 + c1 * h2

set_option maxHeartbeats 800000 in
theorem pitot_ccw {A B C D : ℂ} (h : 0 < orient A B C ∧ 0 < orient B C D ∧ 0 < orient C D A ∧ 0 < orient D A B)
    (hs : dist A B + dist C D = dist B C + dist D A) : ∃ s, IsIncircle s A B C D := by
  obtain ⟨⟨n1, n2, n3, n4⟩, u, v, w, x, ⟨u1, u2, u3⟩, ⟨v1, v2, v3⟩, ⟨w1, w2, w3⟩, ⟨x1, x2, x3⟩, c1, c2, c3, c4⟩ := frame h
  have l1 := dist_pos.2 n1
  have l2 := dist_pos.2 n2
  have l3 := dist_pos.2 n3
  have l4 := dist_pos.2 n4
  obtain ⟨p, p0, p1, p2, -⟩ := bisect x1 u1 c4
  obtain ⟨q, q0, q1, q2, -⟩ := bisect u1 v1 c1
  obtain ⟨-, -, -, -, d2⟩ := bisect v1 w1 c2
  obtain ⟨-, -, -, -, d3⟩ := bisect w1 x1 c3
  obtain ⟨r, r0, hr⟩ : ∃ r, 0 < r ∧ r * (p + q) = dist A B := ⟨dist A B / (p + q), by positivity, by field_simp⟩
  -- the centre, seen from the four sides
  set I : ℂ := ⟨A.re + r * p * u.re - r * u.im, A.im + r * p * u.im + r * u.re⟩ with hI
  have I1 : I.re = A.re + r * p * u.re - r * u.im := rfl
  have I2 : I.im = A.im + r * p * u.im + r * u.re := rfl
  have J1 : I.re = B.re + r * q * v.re - r * v.im := by
    rw [I1, u2, ← hr]; linear_combination (-r) * q1
  have J2 : I.im = B.im + r * q * v.im + r * v.re := by
    rw [I2, u3, ← hr]; linear_combination (-r) * q2
  have K1 : I.re = D.re + (dist D A - r * p) * x.re - r * x.im := by
    linear_combination I1 + x2 + r * p1
  have K2 : I.im = D.im + (dist D A - r * p) * x.im + r * x.re := by
    linear_combination I2 + x3 + r * p2
  set c := dist B C - r * q with hc
  set d := dist D A - r * p with hd
  have hcd : c + d = dist C D := by rw [hc, hd]; linear_combination -hs - hr
  have M1 : I.re = C.re - c * v.re - r * v.im := by rw [J1, v2]; ring
  have M2 : I.im = C.im - c * v.im + r * v.re := by rw [J2, v3]; ring
  set y := (I.re - C.re) * w.re + (I.im - C.im) * w.im with hy
  set z := (I.im - C.im) * w.re - (I.re - C.re) * w.im with hz
  have N1 : I.re = C.re + y * w.re - z * w.im := by rw [hy, hz]; linear_combination (C.re - I.re) * w1
  have N2 : I.im = C.im + y * w.im + z * w.re := by rw [hy, hz]; linear_combination (C.im - I.im) * w1
  clear_value I y z
  have O1 : c ^ 2 + r ^ 2 = y ^ 2 + z ^ 2 := by
    have e1 : -c * v.re - r * v.im = y * w.re - z * w.im := by linarith
    have e2 : -c * v.im + r * v.re = y * w.im + z * w.re := by linarith
    linear_combination (-c * v.re - r * v.im + (y * w.re - z * w.im)) * e1
      + (-c * v.im + r * v.re + (y * w.im + z * w.re)) * e2 - (c ^ 2 + r ^ 2) * v1 + (y ^ 2 + z ^ 2) * w1
  have O2 : d ^ 2 + r ^ 2 = (c + d - y) ^ 2 + z ^ 2 := by
    have e1 : d * x.re - r * x.im = (y - (c + d)) * w.re - z * w.im := by rw [hcd]; linear_combination N1 - K1 - w2
    have e2 : d * x.im + r * x.re = (y - (c + d)) * w.im + z * w.re := by rw [hcd]; linear_combination N2 - K2 - w3
    linear_combination (d * x.re - r * x.im + ((y - (c + d)) * w.re - z * w.im)) * e1
      + (d * x.im + r * x.re + ((y - (c + d)) * w.im + z * w.re)) * e2 - (d ^ 2 + r ^ 2) * x1 + ((y - (c + d)) ^ 2 + z ^ 2) * w1
  have hyc : y = c := by
    have : dist C D * (y - c) = 0 := by rw [← hcd]; linear_combination (O2 - O1) / 2
    linarith [(mul_eq_zero.1 this).resolve_left l3.ne']
  have hzr : z = r ∨ z = -r := by
    refine sq_eq_sq_iff_eq_or_eq_neg.1 ?_; rw [hyc] at O1; linarith
  rw [hyc] at N1 N2
  have P1 : c * (1 + (v.re * w.re + v.im * w.im)) = z * (v.re * w.im - v.im * w.re) := by
    linear_combination v.re * (M1 - N1) + v.im * (M2 - N2) - c * v1
  have P2 : d * (1 + (w.re * x.re + w.im * x.im)) = z * (w.re * x.im - w.im * x.re) := by
    linear_combination x.re * (N1 - K1 - w2) + x.im * (N2 - K2 - w3) - d * x1 + (w.re * x.re + w.im * x.im) * hcd
  have hz' : z = r := by
    refine hzr.resolve_right fun hz => ?_
    have a1 : c < 0 := by
      refine neg_of_mul_neg_left (b := 1 + (v.re * w.re + v.im * w.im)) ?_ d2.le
      rw [P1, hz]; have := mul_pos r0 c2; linarith
    have a2 : d < 0 := by
      refine neg_of_mul_neg_left (b := 1 + (w.re * x.re + w.im * x.im)) ?_ d3.le
      rw [P2, hz]; have := mul_pos r0 c3; linarith
    linarith
  rw [hz'] at N1 N2 P1 P2
  have c0 : 0 < c := pos_of_mul_pos_left (by rw [P1]; positivity) d2.le
  have d0 : 0 < d := pos_of_mul_pos_left (by rw [P2]; positivity) d3.le
  refine ⟨⟨I, r⟩, r0, ?_, ?_, ?_, ?_⟩
  · exact touches_of u1 u2 u3 r0.le (by positivity) (by have := mul_pos r0 q0; linarith) n1 I1 I2
  · exact touches_of v1 v2 v3 r0.le (by positivity) (by linarith) n2 J1 J2
  · exact touches_of w1 w2 w3 r0.le c0.le (by linarith) n3 N1 N2
  · exact touches_of x1 x2 x3 r0.le d0.le (by have := mul_pos r0 p0; linarith) n4 K1 K2

/-- Reversing the order of the vertices. -/
theorem orient_rev (A B C : ℂ) : orient C B A = -orient A B C := by
  simp only [orient, sub_re, sub_im]; ring

theorem IsIncircle.rev {s : Sphere ℂ} {A B C D : ℂ} (h : IsIncircle s A B C D) : IsIncircle s D C B A :=
  ⟨h.pos, h.cd.symm, h.bc.symm, h.ab.symm, h.da.symm⟩

/-- Q2310718, **Pitot theorem**: a convex quadrilateral has an incircle (a circle that touches its four sides) if and only if the two
sums of the lengths of opposite sides are equal. -/
theorem pitot {A B C D : ℂ} (h : IsConvexQuad A B C D) :
    (∃ s, IsIncircle s A B C D) ↔ dist A B + dist C D = dist B C + dist D A := by
  refine ⟨fun ⟨s, hs⟩ => hs.sum_eq, fun hs => ?_⟩
  rcases h with h | ⟨h1, h2, h3, h4⟩
  · exact pitot_ccw h hs
  · obtain ⟨s, hs⟩ := pitot_ccw (A := D) (B := C) (C := B) (D := A)
      ⟨by rw [orient_rev]; linarith, by rw [orient_rev]; linarith, by rw [orient_rev]; linarith, by rw [orient_rev]; linarith⟩
      (by rw [dist_comm D C, dist_comm B A, dist_comm C B, dist_comm A D]; linarith)
    exact ⟨s, hs.rev⟩

theorem newton_ccw {A B C D : ℂ} (h : 0 < orient A B C ∧ 0 < orient B C D ∧ 0 < orient C D A ∧ 0 < orient D A B)
    {s : Sphere ℂ} (hs : IsIncircle s A B C D) :
    orient ((A + C) / 2) ((B + D) / 2) s.center = 0 := by
  have hsum := hs.sum_eq
  obtain ⟨⟨n1, n2, n3, n4⟩, u, v, w, x, ⟨u1, u2, u3⟩, ⟨v1, v2, v3⟩, ⟨w1, w2, w3⟩, ⟨x1, x2, x3⟩, c1, c2, c3, c4⟩ := frame h
  obtain ⟨t1, q1, a1, b1, r1, e1, f1⟩ := of_touches hs.ab u1 u2 u3 n1
  obtain ⟨t2, q2, a2, b2, r2, e2, f2⟩ := of_touches hs.bc v1 v2 v3 n2
  obtain ⟨t3, q3, a3, b3, r3, e3, f3⟩ := of_touches hs.cd w1 w2 w3 n3
  obtain ⟨t4, q4, a4, b4, r4, e4, f4⟩ := of_touches hs.da x1 x2 x3 n4
  have k1 := (corner u1 v1 c1 (b := dist A B - t1) (b' := t2) (by linarith) a2 hs.pos r1 r2 (by linarith) (by linarith)).2
  have k2 := (corner w1 x1 c3 (b := dist C D - t3) (b' := t4) (by linarith) a4 hs.pos r3 r4 (by linarith) (by linarith)).2
  rw [k1.1] at e1 f1; rw [k1.2] at e2 f2; rw [k2.1] at e3 f3; rw [k2.2] at e4 f4
  have o1 : orient A B s.center = s.radius * dist A B := by
    simp only [orient, sub_re, sub_im]; rw [u2, u3, e1, f1]; linear_combination s.radius * dist A B * u1
  have o2 : orient B C s.center = s.radius * dist B C := by
    simp only [orient, sub_re, sub_im]; rw [v2, v3, e2, f2]; linear_combination s.radius * dist B C * v1
  have o3 : orient C D s.center = s.radius * dist C D := by
    simp only [orient, sub_re, sub_im]; rw [w2, w3, e3, f3]; linear_combination s.radius * dist C D * w1
  have o4 : orient D A s.center = s.radius * dist D A := by
    simp only [orient, sub_re, sub_im]; rw [x2, x3, e4, f4]; linear_combination s.radius * dist D A * x1
  have key : 4 * orient ((A + C) / 2) ((B + D) / 2) s.center =
      orient A B s.center + orient C D s.center - orient B C s.center - orient D A s.center := by
    simp only [orient, sub_re, sub_im, add_re, add_im, Complex.div_ofNat_re, Complex.div_ofNat_im]; ring
  have : 4 * orient ((A + C) / 2) ((B + D) / 2) s.center = 0 := by
    rw [key, o1, o2, o3, o4]; linear_combination s.radius * hsum
  linarith

theorem mem_line_of_orient {P Q X : ℂ} (h : P ≠ Q) (h0 : orient P Q X = 0) : X ∈ line[ℝ, P, Q] := by
  obtain ⟨u, u1, u2, u3⟩ := exists_unit h
  have hd : dist P Q ≠ 0 := dist_ne_zero.2 h
  have h1 : u.re * (X.im - P.im) - u.im * (X.re - P.re) = 0 := by
    refine (mul_eq_zero.1 (?_ : dist P Q * _ = 0)).resolve_left hd
    simp only [orient, sub_re, sub_im] at h0
    linear_combination h0 - (X.im - P.im) * u2 + (X.re - P.re) * u3
  rw [mem_affineSpan_pair_iff_exists_lineMap_eq]
  refine ⟨((X.re - P.re) * u.re + (X.im - P.im) * u.im) / dist P Q, ?_⟩
  rw [AffineMap.lineMap_apply, vsub_eq_sub, vadd_eq_add]
  apply Complex.ext
  · simp only [add_re, smul_re, sub_re, smul_eq_mul]; rw [u2]; field_simp
    linear_combination dist P Q * ((X.re - P.re) * u1 + u.im * h1)
  · simp only [add_im, smul_im, sub_im, smul_eq_mul]; rw [u3]; field_simp
    linear_combination dist P Q * ((X.im - P.im) * u1 - u.re * h1)

/-- Q15872491, **Newton's theorem (quadrilateral)**: if a convex quadrilateral that is not a rhombus has an incircle, then the centre
of the incircle lies on the Newton line, the line through the midpoints of the two diagonals. (The midpoints are different, so
this is a line.) -/
theorem newton {A B C D : ℂ} (h : IsConvexQuad A B C D) (hr : ¬ (dist A B = dist B C ∧ dist B C = dist C D ∧ dist C D = dist D A))
    {s : Sphere ℂ} (hs : IsIncircle s A B C D) :
    midpoint ℝ A C ≠ midpoint ℝ B D ∧ s.center ∈ line[ℝ, midpoint ℝ A C, midpoint ℝ B D] := by
  have m : ∀ X Y : ℂ, midpoint ℝ X Y = (X + Y) / 2 := fun X Y => by
    rw [midpoint_eq_smul_add, Complex.real_smul]; push_cast; simp; ring
  rw [m, m]
  have hne : (A + C) / 2 ≠ (B + D) / 2 := by
    intro h0
    have h1 : A - B = D - C := by linear_combination 2 * h0
    have h2 : dist A B = dist C D := by rw [dist_comm C D, Complex.dist_eq, Complex.dist_eq, h1]
    have h3 : dist B C = dist D A := by
      rw [dist_comm D A, Complex.dist_eq, Complex.dist_eq, show B - C = A - D by linear_combination -h1]
    have := hs.sum_eq
    exact hr ⟨by linarith, by linarith, by linarith⟩
  refine ⟨hne, mem_line_of_orient hne ?_⟩
  rcases h with h | ⟨h1, h2, h3, h4⟩
  · exact newton_ccw h hs
  · have := newton_ccw (A := D) (B := C) (C := B) (D := A)
      ⟨by rw [orient_rev]; linarith, by rw [orient_rev]; linarith, by rw [orient_rev]; linarith, by rw [orient_rev]; linarith⟩
      hs.rev
    rw [add_comm D B, add_comm C A] at this
    have e : orient ((B + D) / 2) ((A + C) / 2) s.center = -orient ((A + C) / 2) ((B + D) / 2) s.center := by
      simp only [orient, sub_re, sub_im]; ring
    linarith

end Thousand.Tangential
