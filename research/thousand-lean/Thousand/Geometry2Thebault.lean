import Thousand.GeometryErected
import Thousand.Geometry2Triangle
import Mathlib.Analysis.Convex.Side

/-! # Thébault's second and third problems

Continuation of `Thousand.GeometryErected.thebault` (the first problem). -/

namespace Thousand.Thebault

open Complex Affine EuclideanGeometry Affine.Simplex Thousand.GeometryErected

/-! ### Second problem -/

theorem apex_re_im {a b e : ℂ} (h1 : dist e a = dist a b) (h2 : dist e b = dist a b) (h3 : orient a b e < 0) :
    e.re = (a.re + b.re) / 2 + √3 / 2 * (b.im - a.im) ∧ e.im = (a.im + b.im) / 2 - √3 / 2 * (b.re - a.re) := by
  obtain ⟨h4, h5⟩ := IsTriangleCenter.re_im ⟨e, h1, h2, h3, rfl⟩
  have h3' : ∀ z : ℂ, (z / 3).re = z.re / 3 ∧ (z / 3).im = z.im / 3 := fun z => by constructor <;> simp
  simp only [(h3' _).1, (h3' _).2, add_re, add_im] at h4 h5
  constructor <;> linarith

theorem apex_re_im' {a b e : ℂ} (h1 : dist e a = dist a b) (h2 : dist e b = dist a b) (h3 : 0 < orient a b e) :
    e.re = (a.re + b.re) / 2 - √3 / 2 * (b.im - a.im) ∧ e.im = (a.im + b.im) / 2 + √3 / 2 * (b.re - a.re) := by
  obtain ⟨h4, h5⟩ := apex_re_im (a := b) (b := a) (e := e) (by rw [h2, dist_comm]) (by rw [h1, dist_comm])
    (by simp only [orient, sub_re, sub_im] at h3 ⊢; linarith)
  constructor <;> linarith

/-- The third vertex of a square in terms of the first two. -/
theorem IsSquare.turn {p q r s : ℂ} (h : IsSquare p q r s) :
    (r.re = q.re - (q.im - p.im) ∧ r.im = q.im + (q.re - p.re)) ∨
      (r.re = q.re + (q.im - p.im) ∧ r.im = q.im - (q.re - p.re)) := by
  have h1 := h.pq_qr
  have h2 := h.angle
  rw [dist_eq_iff] at h1
  simp only [dot, sub_re, sub_im] at h2
  set x := q.re - p.re with hx
  set y := q.im - p.im with hy
  set u := r.re - q.re with hu
  set v := r.im - q.im with hv
  have h1' : x ^ 2 + y ^ 2 = u ^ 2 + v ^ 2 := by rw [hx, hy, hu, hv]; linarith
  have h2' : x * u + y * v = 0 := by rw [hx, hy, hu, hv]; linarith
  have h3 : ((u + y) ^ 2 + (v - x) ^ 2) * ((u - y) ^ 2 + (v + x) ^ 2) = 0 := by
    linear_combination (u ^ 2 + v ^ 2 - x ^ 2 - y ^ 2) * (-h1') + 4 * (x * u + y * v) * h2'
  rcases mul_eq_zero.1 h3 with h4 | h4
  · left
    have h5 : u + y = 0 := by nlinarith [sq_nonneg (u + y), sq_nonneg (v - x)]
    have h6 : v - x = 0 := by nlinarith [sq_nonneg (u + y), sq_nonneg (v - x)]
    constructor <;> linarith
  · right
    have h5 : u - y = 0 := by nlinarith [sq_nonneg (u - y), sq_nonneg (v + x)]
    have h6 : v + x = 0 := by nlinarith [sq_nonneg (u - y), sq_nonneg (v + x)]
    constructor <;> linarith

/-- Q2500408, **Thébault's second problem**: on two adjacent sides `p q` and `q r` of a square `p q r s` erect
equilateral triangles with apexes `e` and `f`, both outside or both inside the square (i.e. `e` and `r` are on
different sides of `p q` and `f` and `p` on different sides of `q r`, or both pairs are on equal sides). Then the
opposite vertex `s` of the square and the apexes `e`, `f` are the vertices of a (nondegenerate) equilateral triangle. -/
theorem thebault_second {p q r s e f : ℂ} (h : IsSquare p q r s)
    (he1 : dist e p = dist p q) (he2 : dist e q = dist p q) (hf1 : dist f q = dist q r) (hf2 : dist f r = dist q r)
    (hside : (orient p q e * orient p q r < 0 ∧ orient q r f * orient q r p < 0) ∨
      (0 < orient p q e * orient p q r ∧ 0 < orient q r f * orient q r p)) :
    dist s e = dist e f ∧ dist e f = dist f s ∧ s ≠ e := by
  have h1 : s.re = r.re - q.re + p.re := by have := congrArg re h.parallel; simp at this; linarith
  have h2 : s.im = r.im - q.im + p.im := by have := congrArg im h.parallel; simp at this; linarith
  have hs : √3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hs0 : 0 < √3 := by positivity
  have hD : 0 < (q.re - p.re) ^ 2 + (q.im - p.im) ^ 2 := by
    rw [← dist_sq]; have := dist_pos.2 h.ne.symm; positivity
  have hc : orient q r p = orient p q r := by simp only [orient, sub_re, sub_im]; ring
  rw [hc] at hside
  have fin : ∀ t : ℝ, t ^ 2 = 3 → ∀ x y : ℝ, 0 < x ^ 2 + y ^ 2 → x / 2 + t / 2 * y + y = 0 → y / 2 - t / 2 * x - x = 0 →
      False := by
    intro t ht x y hxy e1 e2
    have h3 : (x ^ 2 + y ^ 2) * (1 + (t + 2) ^ 2) = 0 := by
      linear_combination (x * 2 + 2 * (t + 2) * y) * (e1) + (2 * y - 2 * (t + 2) * x) * e2
    nlinarith [sq_nonneg (t + 2)]
  rcases IsSquare.turn h with ⟨r1, r2⟩ | ⟨r1, r2⟩
  · have ho : 0 < orient p q r := by simp only [orient, sub_re, sub_im, r1, r2]; nlinarith
    rcases hside with ⟨k1, k2⟩ | ⟨k1, k2⟩
    · obtain ⟨e1, e2⟩ := apex_re_im he1 he2 (by nlinarith)
      obtain ⟨f1, f2⟩ := apex_re_im hf1 hf2 (by nlinarith)
      refine ⟨?_, ?_, ?_⟩
      · rw [dist_eq_iff, h1, h2, e1, e2, f1, f2, r1, r2]; ring_nf; simp only [hs]; ring
      · rw [dist_eq_iff, h1, h2, e1, e2, f1, f2, r1, r2]; ring_nf; simp only [hs]; ring
      · intro hh
        have g1 := congrArg re hh
        have g2 := congrArg im hh
        rw [h1, r1, e1] at g1
        rw [h2, r2, e2] at g2
        exact fin (√3) hs _ _ hD (by linarith) (by linarith)
    · obtain ⟨e1, e2⟩ := apex_re_im' he1 he2 (by nlinarith)
      obtain ⟨f1, f2⟩ := apex_re_im' hf1 hf2 (by nlinarith)
      refine ⟨?_, ?_, ?_⟩
      · rw [dist_eq_iff, h1, h2, e1, e2, f1, f2, r1, r2]; ring_nf; simp only [hs]; ring
      · rw [dist_eq_iff, h1, h2, e1, e2, f1, f2, r1, r2]; ring_nf; simp only [hs]; ring
      · intro hh
        have g1 := congrArg re hh
        have g2 := congrArg im hh
        rw [h1, r1, e1] at g1
        rw [h2, r2, e2] at g2
        exact fin (-√3) (by rw [neg_sq, hs]) _ _ hD (by linarith) (by linarith)
  · have ho : orient p q r < 0 := by simp only [orient, sub_re, sub_im, r1, r2]; nlinarith
    have hD' : 0 < (q.re - p.re) ^ 2 + (-(q.im - p.im)) ^ 2 := by rw [neg_sq]; exact hD
    rcases hside with ⟨k1, k2⟩ | ⟨k1, k2⟩
    · obtain ⟨e1, e2⟩ := apex_re_im' he1 he2 (by nlinarith)
      obtain ⟨f1, f2⟩ := apex_re_im' hf1 hf2 (by nlinarith)
      refine ⟨?_, ?_, ?_⟩
      · rw [dist_eq_iff, h1, h2, e1, e2, f1, f2, r1, r2]; ring_nf; simp only [hs]; ring
      · rw [dist_eq_iff, h1, h2, e1, e2, f1, f2, r1, r2]; ring_nf; simp only [hs]; ring
      · intro hh
        have g1 := congrArg re hh
        have g2 := congrArg im hh
        rw [h1, r1, e1] at g1
        rw [h2, r2, e2] at g2
        exact fin (√3) hs _ _ hD' (by linarith) (by linarith)
    · obtain ⟨e1, e2⟩ := apex_re_im he1 he2 (by nlinarith)
      obtain ⟨f1, f2⟩ := apex_re_im hf1 hf2 (by nlinarith)
      refine ⟨?_, ?_, ?_⟩
      · rw [dist_eq_iff, h1, h2, e1, e2, f1, f2, r1, r2]; ring_nf; simp only [hs]; ring
      · rw [dist_eq_iff, h1, h2, e1, e2, f1, f2, r1, r2]; ring_nf; simp only [hs]; ring
      · intro hh
        have g1 := congrArg re hh
        have g2 := congrArg im hh
        rw [h1, r1, e1] at g1
        rw [h2, r2, e2] at g2
        exact fin (-√3) (by rw [neg_sq, hs]) _ _ hD' (by linarith) (by linarith)

/-! ### Third problem: the computation in coordinates -/

/-- A circle with centre `(x, y)` and radius `y` in the angle `A D C`, touching the circumcircle from inside:
the value of `x`. Here `D = (0, 0)`, `B = (be, 0)`, `C = (g, 0)`, `A = (m, h)`, `d = |A D|`, `b = |A C|`, `c = |A B|`. -/
theorem slide {be g m h d b c p q R x y : ℝ} (hbe : be < 0) (hg : 0 < g) (hh : 0 < h) (hd : 0 < d) (hb : 0 < b)
    (hc : 0 < c) (hd2 : d ^ 2 = m ^ 2 + h ^ 2) (hb2 : b ^ 2 = (m - g) ^ 2 + h ^ 2) (hc2 : c ^ 2 = (m - be) ^ 2 + h ^ 2)
    (oA : (m - p) ^ 2 + (h - q) ^ 2 = R ^ 2) (oB : (be - p) ^ 2 + q ^ 2 = R ^ 2) (oC : (g - p) ^ 2 + q ^ 2 = R ^ 2)
    (hR : 0 < R) (hy : 0 < y) (hl : h * x - m * y = d * y) (ht : (x - p) ^ 2 + (y - q) ^ 2 = (R - y) ^ 2) :
    (g - be + b + c) * x = (g - be) * d + b * be + c * g := by
  have hdm : m < d := by nlinarith
  have hdm' : -m < d := by nlinarith
  have hp : 2 * p = be + g := by
    have : (g - be) * (2 * p - (be + g)) = 0 := by linear_combination oB - oC
    linarith [(mul_eq_zero.1 this).resolve_left (by linarith)]
  have hpq : R ^ 2 - p ^ 2 - q ^ 2 = -(be * g) := by linear_combination -oB - be * hp
  have hq : 2 * h * q = d ^ 2 - m * (be + g) + be * g := by
    linear_combination -oA - hpq - hd2 - m * hp
  have hRbc : 2 * h * R = b * c := by
    have h1 : (2 * h * R) ^ 2 = (b * c) ^ 2 := by
      have : (2 * h * R) ^ 2 = h ^ 2 * (2 * p) ^ 2 + (2 * h * q) ^ 2 - 4 * h ^ 2 * (be * g) := by
        linear_combination 4 * h ^ 2 * hpq
      rw [this, hp, hq, mul_pow, hb2, hc2, hd2]; ring
    exact (sq_eq_sq₀ (by positivity) (by positivity)).1 h1
  have hx : 0 < x := by
    have : 0 < h * x := by nlinarith
    exact (pos_iff_pos_of_mul_pos this).1 hh
  -- `y = x (d - m) / h`
  have hy' : h * y = (d - m) * x := by
    have : (d + m) * (h * y - (d - m) * x) = 0 := by linear_combination -h * hl - x * hd2
    linarith [(mul_eq_zero.1 this).resolve_left (by linarith)]
  -- the quadratic equation for `x`
  have quad : h ^ 2 * (x ^ 2 - x * (be + g) + be * g) + (d - m) * x * (b * c - (d ^ 2 - m * (be + g) + be * g)) = 0 := by
    rw [← hRbc, ← hq, ← hp, ← hy']
    linear_combination h ^ 2 * (ht + hpq)
  obtain ⟨N, hN⟩ : ∃ N, N = (g - be) * d + b * be + c * g := ⟨_, rfl⟩
  obtain ⟨S, hS⟩ : ∃ S, S = g - be + b + c := ⟨_, rfl⟩
  rw [← hN, ← hS]
  have hSpos : 0 < S := by rw [hS]; linarith
  have tri1 : b < d + g := by
    by_contra hcon
    have h1 : (d + g) ^ 2 ≤ b ^ 2 := pow_le_pow_left₀ (by positivity) (not_lt.1 hcon) 2
    nlinarith
  have tri2 : -be - d < c := by
    by_contra hcon
    have h1 : c ^ 2 ≤ (-be - d) ^ 2 := pow_le_pow_left₀ hc.le (not_lt.1 hcon) 2
    nlinarith
  have hNpos : 0 < N := by
    rw [hN]; nlinarith [mul_pos (neg_pos.2 hbe) (sub_pos.2 tri1), mul_pos hg (sub_pos.2 tri2)]
  have quad0 : h ^ 2 * (N ^ 2 - N * S * (be + g) + be * g * S ^ 2) +
      (d - m) * (N * S) * (b * c - (d ^ 2 - m * (be + g) + be * g)) = 0 := by
    have E : (d - be + c) * (d - g - b) * (b + c - (g - be)) + 2 * N * (d - m) = 0 := by
      rw [hN]
      linear_combination (b - be + c + g) * hd2 + (-d + be - c) * hb2 + (d - b - g) * hc2
    have e1 : 2 * (b * c - (d ^ 2 - m * (be + g) + be * g)) = (g - be) ^ 2 - (b - c) ^ 2 := by
      linear_combination hb2 + hc2 - 2 * hd2
    have e2 : 4 * h ^ 2 * (g - be) ^ 2 = S * (b + c - (g - be)) * ((g - be) ^ 2 - (b - c) ^ 2) := by
      have : S * (b + c - (g - be)) * ((g - be) ^ 2 - (b - c) ^ 2) =
          4 * (g - be) ^ 2 * b ^ 2 - ((g - be) ^ 2 + b ^ 2 - c ^ 2) ^ 2 := by rw [hS]; ring
      rw [this, hb2, hc2]; ring
    have e3 : N ^ 2 - N * S * (be + g) + be * g * S ^ 2 = (g - be) ^ 2 * ((d - be + c) * (d - g - b)) := by
      rw [hN, hS]; ring
    rw [e3]
    linear_combination (d - be + c) * (d - g - b) / 4 * e2 + (d - m) * (N * S) / 2 * e1 +
      S * ((g - be) ^ 2 - (b - c) ^ 2) / 4 * E
  have h1 : (S * x - N) * (x * N - be * g * S) * h ^ 2 = 0 := by
    linear_combination N * S * quad - x * quad0
  rcases mul_eq_zero.1 h1 with h2 | h2
  · rcases mul_eq_zero.1 h2 with h3 | h3
    · linarith
    · have q1 := mul_pos hx hNpos
      have q2 := mul_pos (mul_pos (neg_pos.2 hbe) hg) hSpos
      linarith
  · exact absurd h2 (by positivity)

theorem slide_combine {S a m h d b c be g x₁ x₂ ρ₁ ρ₂ : ℝ} (hh : 0 < h) (hd : 0 < d) (hS : 0 < S)
    (hd2 : d ^ 2 = m ^ 2 + h ^ 2) (l1 : h * x₁ - m * ρ₁ = d * ρ₁) (l2 : h * -x₂ - -m * ρ₂ = d * ρ₂)
    (f1 : S * x₁ = a * d + b * be + c * g) (f2 : S * -x₂ = a * d + c * -g + b * -be) :
    ∃ s : ℝ, 0 ≤ s ∧ s ≤ 1 ∧ a / S * m + b / S * be + c / S * g = (1 - s) * x₁ + s * x₂ ∧
      a / S * h = (1 - s) * ρ₁ + s * ρ₂ := by
  have hdm : m < d := by nlinarith
  have hdm' : -m < d := by nlinarith
  have q1 : x₁ = (a * d + b * be + c * g) / S := by rw [← f1]; field_simp
  have q2 : x₂ = -(a * d + c * -g + b * -be) / S := by rw [← f2]; field_simp
  refine ⟨(d - m) / (2 * d), div_nonneg (by linarith) (by linarith), (div_le_one (by linarith)).2 (by linarith), ?_, ?_⟩
  · rw [q1, q2]; field_simp; ring
  · have e1 : (1 - (d - m) / (2 * d)) * ρ₁ = h * x₁ / (2 * d) := by field_simp; linear_combination -l1
    have e2 : (d - m) / (2 * d) * ρ₂ = h * -x₂ / (2 * d) := by field_simp; linear_combination -l2
    rw [e1, e2, q1, q2]; field_simp; ring

/-! ### Third problem -/

/-- Coordinates of `z` with respect to the origin `o`, the unit vector `u` and its rotation by `σ 90°`. -/
def cx (o u z : ℂ) : ℝ := (z.re - o.re) * u.re + (z.im - o.im) * u.im
@[inherit_doc cx]
def cy (o u : ℂ) (σ : ℝ) (z : ℂ) : ℝ := σ * ((z.im - o.im) * u.re - (z.re - o.re) * u.im)

section coords

variable {o u : ℂ} {σ : ℝ} (hu : u.re ^ 2 + u.im ^ 2 = 1) (hσ : σ ^ 2 = 1)
include hu hσ

theorem dist_sq_coords (z w : ℂ) : dist z w ^ 2 = (cx o u z - cx o u w) ^ 2 + (cy o u σ z - cy o u σ w) ^ 2 := by
  rw [dist_sq, cx, cx, cy, cy]
  linear_combination (-((z.re - w.re) ^ 2 + (z.im - w.im) ^ 2)) * hu -
    ((z.im - w.im) * u.re - (z.re - w.re) * u.im) ^ 2 * hσ

theorem orient_coords (a b c : ℂ) : σ * orient a b c =
    (cx o u b - cx o u a) * (cy o u σ c - cy o u σ a) - (cy o u σ b - cy o u σ a) * (cx o u c - cx o u a) := by
  simp only [orient, cx, cy, sub_re, sub_im]
  linear_combination (-σ * ((b.re - a.re) * (c.im - a.im) - (b.im - a.im) * (c.re - a.re))) * hu

theorem ext_coords {z w : ℂ} (h1 : cx o u z = cx o u w) (h2 : cy o u σ z = cy o u σ w) : z = w := by
  rw [← dist_eq_zero, ← sq_eq_zero_iff, dist_sq_coords hu hσ (o := o), h1, h2]; ring

end coords

theorem orient_line {a b x y : ℂ} (hy : y ∈ line[ℝ, a, b]) : orient a b (x - y + a) = orient a b x := by
  obtain ⟨t, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hy
  simp [orient, AffineMap.lineMap_apply]; ring

/-- Points on the same side of a line. -/
theorem sSameSide_orient_pos {a b x y : ℂ} (hab : a ≠ b) (h : line[ℝ, a, b].SSameSide x y) : 0 < orient a b x * orient a b y := by
  have key : ∀ z : ℂ, z ∉ line[ℝ, a, b] → orient a b z ≠ 0 := by
    intro z hz h0
    apply hz
    have hD : 0 < (b.re - a.re) ^ 2 + (b.im - a.im) ^ 2 := by
      rw [← dist_sq]; have := dist_pos.2 hab.symm; positivity
    obtain ⟨r, hr⟩ : ∃ r : ℝ, r * ((b.re - a.re) ^ 2 + (b.im - a.im) ^ 2) =
        (z.re - a.re) * (b.re - a.re) + (z.im - a.im) * (b.im - a.im) := ⟨_, div_mul_cancel₀ _ hD.ne'⟩
    refine mem_affineSpan_pair_iff_exists_lineMap_eq.2 ⟨r, ?_⟩
    simp only [orient, sub_re, sub_im] at h0
    apply Complex.ext
    · simp [AffineMap.lineMap_apply]
      apply mul_left_cancel₀ hD.ne'
      linear_combination (b.re - a.re) * hr + (b.im - a.im) * h0
    · simp [AffineMap.lineMap_apply]
      apply mul_left_cancel₀ hD.ne'
      linear_combination (b.im - a.im) * hr - (b.re - a.re) * h0
  obtain ⟨⟨p, hp, q, hq, hr⟩, hx, hy⟩ := h
  refine lt_of_le_of_ne ?_ (mul_ne_zero (key x hx) (key y hy)).symm
  rw [← orient_line hp (x := x), ← orient_line hq (x := y)]
  simp only [vsub_eq_sub] at hr
  generalize x - p = v at hr ⊢
  generalize y - q = w at hr ⊢
  rcases hr with h | h | ⟨r1, r2, h1, h2, h⟩
  · simp [h, orient]
  · simp [h, orient]
  · have e1 := congrArg re h
    have e2 := congrArg im h
    simp at e1 e2
    have : r1 * orient a b (v + a) = r2 * orient a b (w + a) := by
      simp only [orient, sub_re, sub_im, add_re, add_im, add_sub_cancel_right]
      linear_combination (b.re - a.re) * e2 - (b.im - a.im) * e1
    have h3 : 0 ≤ r1 * r2 * (orient a b (v + a) * orient a b (w + a)) := by
      have : r1 * r2 * (orient a b (v + a) * orient a b (w + a)) = (r1 * orient a b (v + a)) * (r2 * orient a b (w + a)) := by
        ring
      rw [this, ‹r1 * _ = _›]; exact mul_self_nonneg _
    exact (mul_nonneg_iff_of_pos_left (mul_pos h1 h2)).1 h3

/-- A circle tangent to a line: the distance from the centre to the line is the radius. -/
theorem tangent_orient {S : Sphere ℂ} {a b : ℂ} (h : S.IsTangent line[ℝ, a, b]) :
    orient a b S.center ^ 2 = S.radius ^ 2 * dist a b ^ 2 ∧ 0 ≤ S.radius := by
  obtain ⟨p, h1, h2, h3⟩ := h
  refine ⟨?_, Sphere.radius_nonneg_of_mem h1⟩
  have hb := Sphere.mem_orthRadius_iff_inner_left.1 (h3 (right_mem_affineSpan_pair ℝ a b))
  have ha := Sphere.mem_orthRadius_iff_inner_left.1 (h3 (left_mem_affineSpan_pair ℝ a b))
  rw [vsub_eq_sub, vsub_eq_sub, ← dot_eq_inner] at ha hb
  have h4 : orient a b p = 0 := by
    obtain ⟨t, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 h2
    simp [orient, AffineMap.lineMap_apply]; ring
  rw [← mem_sphere.1 h1, dist_sq, dist_sq]
  simp only [dot, orient, sub_re, sub_im] at ha hb h4 ⊢
  set X := b.re - a.re with hX
  set Y := b.im - a.im with hY
  set u := S.center.re - p.re with hu
  set v := S.center.im - p.im with hv
  have h5 : u * X + v * Y = 0 := by rw [hX, hY, hu, hv]; linarith
  have h6 : X * (S.center.im - a.im) - Y * (S.center.re - a.re) = X * v - Y * u := by
    rw [hu, hv]; linear_combination h4
  rw [h6, show a.re - b.re = -X by ring, show a.im - b.im = -Y by ring, show p.re - S.center.re = -u by ring,
    show p.im - S.center.im = -v by ring]
  linear_combination (-(u * X + v * Y)) * h5

/-- Q2500408, **Thébault's third problem** (Sawayama–Thébault): let `D` be a point of the side `BC` of a triangle
`A B C`. Let `S₁` be a circle tangent to `BC` and `AD` and internally tangent to the circumcircle, on the same side of
`BC` as `A` and on the same side of `AD` as `C`, and let `S₂` be such a circle on the same side of `AD` as `B`. Then the
incentre of `A B C` lies on the segment that joins the centres of `S₁` and `S₂`. Here `A`, `B`, `C` are the vertices
`0`, `1`, `2` of `t`. -/
theorem thebault_third (t : Triangle ℝ ℂ) {D : ℂ} (hD : Sbtw ℝ (t.points 1) D (t.points 2)) {S₁ S₂ : Sphere ℂ}
    (h₁ : S₁.IsTangent line[ℝ, t.points 1, t.points 2]) (h₁' : S₁.IsTangent line[ℝ, t.points 0, D])
    (h₁c : S₁.IsIntTangent t.circumsphere)
    (h₁s : line[ℝ, t.points 1, t.points 2].SSameSide S₁.center (t.points 0))
    (h₁s' : line[ℝ, t.points 0, D].SSameSide S₁.center (t.points 2))
    (h₂ : S₂.IsTangent line[ℝ, t.points 1, t.points 2]) (h₂' : S₂.IsTangent line[ℝ, t.points 0, D])
    (h₂c : S₂.IsIntTangent t.circumsphere)
    (h₂s : line[ℝ, t.points 1, t.points 2].SSameSide S₂.center (t.points 0))
    (h₂s' : line[ℝ, t.points 0, D].SSameSide S₂.center (t.points 1)) :
    Wbtw ℝ S₁.center t.incenter S₂.center := by
  have hI := TriangleCentres.excenter_vsub t ∅ D
  have sp0 := TriangleCentres.side_pos t 0
  have sp1 := TriangleCentres.side_pos t 1
  have sp2 := TriangleCentres.side_pos t 2
  have sd0 : TriangleCentres.side t 0 = dist (t.points 1) (t.points 2) := rfl
  have sd1 : TriangleCentres.side t 1 = dist (t.points 0) (t.points 2) := rfl
  have sd2 : TriangleCentres.side t 2 = dist (t.points 0) (t.points 1) := rfl
  simp only [Fin.sum_univ_three, excenter_empty, TriangleCentres.sgnSide, Finset.notMem_empty, if_false, one_mul,
    vsub_eq_sub] at hI
  have oA := t.dist_circumcenter_eq_circumradius 0
  have oB := t.dist_circumcenter_eq_circumradius 1
  have oC := t.dist_circumcenter_eq_circumradius 2
  have hR := t.circumradius_pos
  have c1 := h₁c.dist_center
  have c2 := h₂c.dist_center
  rw [circumsphere_center, circumsphere_radius] at c1 c2
  generalize t.incenter = J at hI ⊢
  generalize t.circumcenter = O at *
  generalize t.circumradius = R at *
  have hBC : t.points 1 ≠ t.points 2 := hD.left_ne_right
  have hAD : t.points 0 ≠ D := by
    intro h
    have h1 := hD.wbtw.dist_add_dist
    have h2 := (TriangleCentres.side_lt t).1
    rw [sd0, sd1, sd2, h] at h2
    rw [dist_comm D (t.points 1)] at h2
    linarith
  generalize TriangleCentres.side t 0 = a at *
  generalize TriangleCentres.side t 1 = b at *
  generalize TriangleCentres.side t 2 = c at *
  generalize t.points 0 = A at *
  generalize t.points 1 = B at *
  generalize t.points 2 = C at *
  have k1 := sSameSide_orient_pos hBC h₁s
  have k2 := sSameSide_orient_pos hBC h₂s
  have k1' := sSameSide_orient_pos hAD h₁s'
  have k2' := sSameSide_orient_pos hAD h₂s'
  obtain ⟨t1, r1⟩ := tangent_orient h₁
  obtain ⟨t1', -⟩ := tangent_orient h₁'
  obtain ⟨t2, r2⟩ := tangent_orient h₂
  obtain ⟨t2', -⟩ := tangent_orient h₂'
  clear h₁ h₁' h₁c h₁s h₁s' h₂ h₂' h₂c h₂s h₂s'
  obtain ⟨⟨τ, ⟨τ0, τ1⟩, hτ⟩, hDB, hDC⟩ := hD
  have hτ0 : 0 < τ := lt_of_le_of_ne τ0 (by rintro rfl; exact hDB (by simpa using hτ.symm))
  have hτ1 : τ < 1 := lt_of_le_of_ne τ1 (by rintro rfl; exact hDC (by simpa using hτ.symm))
  have hτ' : (1 - τ) ≠ 0 := by linarith
  have D1 : D.re = B.re + τ * (C.re - B.re) := by rw [← hτ]; simp [AffineMap.lineMap_apply]; ring
  have D2 : D.im = B.im + τ * (C.im - B.im) := by rw [← hτ]; simp [AffineMap.lineMap_apply]; ring
  have hL : 0 < dist C D := dist_pos.2 hDC.symm
  have hL2 := dist_sq C D
  set L := dist C D with hLdef
  -- the frame
  obtain ⟨u, u1, u2⟩ : ∃ u : ℂ, L * u.re = C.re - D.re ∧ L * u.im = C.im - D.im :=
    ⟨⟨(C.re - D.re) / L, (C.im - D.im) / L⟩, by field_simp, by field_simp⟩
  have hu : u.re ^ 2 + u.im ^ 2 = 1 := by
    have : L ^ 2 * (u.re ^ 2 + u.im ^ 2 - 1) = 0 := by
      linear_combination (L * u.re + (C.re - D.re)) * u1 + (L * u.im + (C.im - D.im)) * u2 - hL2
    linarith [(mul_eq_zero.1 this).resolve_left (by positivity)]
  have hA0 : orient B C A ≠ 0 := right_ne_zero_of_mul k1.ne'
  have hcA : L * ((A.im - D.im) * u.re - (A.re - D.re) * u.im) = (1 - τ) * orient B C A := by
    simp only [orient, sub_re, sub_im]
    rw [D1] at u1 ⊢; rw [D2] at u2 ⊢
    linear_combination (A.im - (B.im + τ * (C.im - B.im))) * u1 - (A.re - (B.re + τ * (C.re - B.re))) * u2
  obtain ⟨σ, hσ, hYA⟩ : ∃ σ : ℝ, σ ^ 2 = 1 ∧ 0 < cy D u σ A := by
    have h0 : (A.im - D.im) * u.re - (A.re - D.re) * u.im ≠ 0 := by
      intro h; rw [h, mul_zero] at hcA; exact (mul_ne_zero hτ' hA0) hcA.symm
    rcases lt_or_gt_of_ne h0 with h | h
    · exact ⟨-1, by norm_num, by rw [cy]; linarith⟩
    · exact ⟨1, by norm_num, by rw [cy]; linarith⟩
  have hσ0 : σ ≠ 0 := by rintro rfl; norm_num at hσ
  have XD : cx D u D = 0 := by simp [cx]
  have YD : cy D u σ D = 0 := by simp [cy]
  have XC : cx D u C = L := by rw [cx]; linear_combination (-u.re) * u1 - u.im * u2 + L * hu
  have YC : cy D u σ C = 0 := by rw [cy]; linear_combination (-σ * u.re) * u2 + σ * u.im * u1
  have B1 : (1 - τ) * (B.re - D.re) = -τ * (C.re - D.re) := by rw [D1]; ring
  have B2 : (1 - τ) * (B.im - D.im) = -τ * (C.im - D.im) := by rw [D2]; ring
  have XB' : (1 - τ) * cx D u B = -τ * L := by
    rw [← XC, cx, cx]; linear_combination u.re * B1 + u.im * B2
  have YB : cy D u σ B = 0 := by
    have : (1 - τ) * cy D u σ B = -τ * cy D u σ C := by
      rw [cy, cy]; linear_combination σ * u.re * B2 - σ * u.im * B1
    rw [YC, mul_zero] at this; exact (mul_eq_zero.1 this).resolve_left hτ'
  have XB : cx D u B < 0 := by nlinarith
  have hds := dist_sq_coords hu hσ (o := D)
  have hor := orient_coords hu hσ (o := D)
  have hor2 : ∀ a b x y : ℂ, 0 < orient a b x * orient a b y → 0 < (σ * orient a b x) * (σ * orient a b y) := by
    intro a b x y h
    have : (σ * orient a b x) * (σ * orient a b y) = orient a b x * orient a b y := by
      linear_combination orient a b x * orient a b y * hσ
    rwa [this]
  have hor3 : ∀ (a b x : ℂ) (r : ℝ), orient a b x ^ 2 = r → (σ * orient a b x) ^ 2 = r := by
    intro a b x r h; rw [mul_pow, hσ, h, one_mul]
  have k1 := hor2 _ _ _ _ k1
  have k2 := hor2 _ _ _ _ k2
  have k1' := hor2 _ _ _ _ k1'
  have k2' := hor2 _ _ _ _ k2'
  have t1 := hor3 _ _ _ _ t1
  have t2 := hor3 _ _ _ _ t2
  have t1' := hor3 _ _ _ _ t1'
  have t2' := hor3 _ _ _ _ t2'
  rw [hor, hor] at k1 k2 k1' k2'
  rw [hor] at t1 t2 t1' t2'
  have hd2 := hds A D
  have hdpos := dist_pos.2 hAD
  have ha2 := hds B C
  have hb2 := hds A C
  have hc2 := hds A B
  rw [← sd0] at ha2 t1 t2
  rw [← sd1] at hb2
  rw [← sd2] at hc2
  have oA' := hds A O
  have oB' := hds B O
  have oC' := hds C O
  rw [oA] at oA'
  rw [oB] at oB'
  rw [oC] at oC'
  have c1' := hds S₁.center O
  have c2' := hds S₂.center O
  rw [c1] at c1'
  rw [c2] at c2'
  have J1 := congrArg re hI
  have J2 := congrArg im hI
  simp only [add_re, add_im, sub_re, sub_im, smul_re, smul_im, smul_eq_mul] at J1 J2
  have XJ : cx D u J = a / (a + b + c) * cx D u A + b / (a + b + c) * cx D u B + c / (a + b + c) * cx D u C := by
    simp only [cx]; rw [J1, J2]; ring
  have YJ : cy D u σ J = a / (a + b + c) * cy D u σ A := by
    have : cy D u σ J = a / (a + b + c) * cy D u σ A + b / (a + b + c) * cy D u σ B +
        c / (a + b + c) * cy D u σ C := by
      simp only [cy]; rw [J1, J2]; ring
    rw [this, YB, YC]; ring
  have hlX : ∀ x y : ℂ, ∀ s : ℝ, cx D u (AffineMap.lineMap x y s) = (1 - s) * cx D u x + s * cx D u y := by
    intro x y s; simp [cx, AffineMap.lineMap_apply]; ring
  have hlY : ∀ x y : ℂ, ∀ s : ℝ, cy D u σ (AffineMap.lineMap x y s) = (1 - s) * cy D u σ x + s * cy D u σ y := by
    intro x y s; simp [cy, AffineMap.lineMap_apply]; ring
  have hext : ∀ {z w : ℂ}, cx D u z = cx D u w → cy D u σ z = cy D u σ w → z = w := ext_coords hu hσ
  suffices hs : ∃ s : ℝ, 0 ≤ s ∧ s ≤ 1 ∧ cx D u J = (1 - s) * cx D u S₁.center + s * cx D u S₂.center ∧
      cy D u σ J = (1 - s) * cy D u σ S₁.center + s * cy D u σ S₂.center by
    obtain ⟨s, s0, s1, e1, e2⟩ := hs
    exact ⟨s, ⟨s0, s1⟩, (hext (by rw [hlX, e1]) (by rw [hlY, e2]))⟩
  rw [XD, YD, YC, YB] at *
  clear hext hlX hlY J1 J2 hor hor2 hor3 hds hcA hA0 hI
  generalize cx D u A = m at *
  generalize cy D u σ A = h at *
  generalize cx D u B = be at *
  generalize cx D u C = g at *
  generalize dist A D = d at *
  generalize cx D u O = p at *
  generalize cy D u σ O = q at *
  generalize cx D u S₁.center = x₁ at *
  generalize cy D u σ S₁.center = y₁ at *
  generalize cx D u S₂.center = x₂ at *
  generalize cy D u σ S₂.center = y₂ at *
  generalize S₁.radius = ρ₁ at *
  generalize S₂.radius = ρ₂ at *
  rw [XJ, YJ]
  clear XJ YJ
  subst XC
  rename' L => g
  have hab : a = g - be := (sq_eq_sq₀ sp0.le (by linarith)).1 (by rw [ha2]; ring)
  have y1 : 0 < y₁ := by
    have : 0 < (h * (g - be) ^ 2) * y₁ := by linarith
    exact (pos_iff_pos_of_mul_pos this).1 (by have : 0 < g - be := by linarith
                                              positivity)
  have y2 : 0 < y₂ := by
    have : 0 < (h * (g - be) ^ 2) * y₂ := by linarith
    exact (pos_iff_pos_of_mul_pos this).1 (by have : 0 < g - be := by linarith
                                              positivity)
  have e1 : ρ₁ = y₁ := by
    refine (sq_eq_sq₀ r1 y1.le).1 (mul_right_cancel₀ (pow_ne_zero 2 sp0.ne') ?_)
    rw [← t1, hab]; ring
  have e2 : ρ₂ = y₂ := by
    refine (sq_eq_sq₀ r2 y2.le).1 (mul_right_cancel₀ (pow_ne_zero 2 sp0.ne') ?_)
    rw [← t2, hab]; ring
  subst e1 e2
  have l1 : h * x₁ - m * ρ₁ = d * ρ₁ := by
    have : 0 < (h * g) * (h * x₁ - m * ρ₁) := by linarith
    have h1 := (pos_iff_pos_of_mul_pos this).1 (by positivity)
    exact (sq_eq_sq₀ h1.le (by positivity)).1 (by linear_combination t1')
  have l2 : h * -x₂ - -m * ρ₂ = d * ρ₂ := by
    have : 0 < (h * -be) * (h * -x₂ - -m * ρ₂) := by linarith
    have h1 := (pos_iff_pos_of_mul_pos this).1 (mul_pos hYA (by linarith))
    exact (sq_eq_sq₀ h1.le (by positivity)).1 (by linear_combination t2')
  have f1 := slide (p := p) (q := q) (R := R) XB hL hYA hdpos sp1 sp2 (by linarith) (by linarith) (by linarith)
    (by linarith) (by linarith) (by linarith) hR y1 l1 (by linarith)
  have f2 := slide (p := -p) (q := q) (R := R) (neg_neg_of_pos hL) (neg_pos.2 XB) hYA hdpos sp2 sp1 (by linarith)
    (by linarith) (by linarith) (by linarith) (by linarith) (by linarith) hR y2 l2 (by linarith)
  rw [show g - be + b + c = a + b + c by rw [hab], ← hab] at f1
  rw [show -be - -g + c + b = a + b + c by rw [hab]; ring, show -be - -g = a by rw [hab]; ring] at f2
  exact slide_combine hYA hdpos (by linarith) (by linarith) l1 l2 f1 f2

end Thousand.Thebault
