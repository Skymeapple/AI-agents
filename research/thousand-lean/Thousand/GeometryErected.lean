import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.Complex.Norm
import Mathlib.Tactic

/-! # Squares and equilateral triangles erected on the sides of a polygon

The plane is `ℂ`. For a side from `a` to `b`, figures are erected on the right-hand side. For a polygon labelled
counterclockwise this is the outer side; for a polygon labelled clockwise it is the inner side. -/

namespace Thousand.GeometryErected

open Complex

/-- Scalar product of the plane. -/
def dot (z w : ℂ) : ℝ := z.re * w.re + z.im * w.im

/-- Twice the signed area of the triangle `a b c`: positive iff `a, b, c` is counterclockwise, i.e. iff `c` is to the
left of the directed line `a b`; negative iff `c` is to the right. -/
def orient (a b c : ℂ) : ℝ := (b - a).re * (c - a).im - (b - a).im * (c - a).re

/-- `dot` is the real inner product of `ℂ`. -/
theorem dot_eq_inner (z w : ℂ) : dot z w = inner ℝ z w := by
  rw [Complex.inner]; simp [dot]; ring

/-- `m` is the centre of the square erected on the side `a b`, to the right of the directed line `a b`: the radii to
`a` and `b` have the same length and are perpendicular. -/
structure IsSquareCenter (a b m : ℂ) : Prop where
  dist_eq : dist m a = dist m b
  perp : dot (a - m) (b - m) = 0
  side : orient a b m < 0

/-- `m` is the centre of the equilateral triangle erected on the side `a b`, to the right of the line `a b`: the
third vertex is `e`, and `m` is the centroid. -/
def IsTriangleCenter (a b m : ℂ) : Prop :=
  ∃ e, dist e a = dist a b ∧ dist e b = dist a b ∧ orient a b e < 0 ∧ m = (a + b + e) / 3

/-- `p q r s` is a (nondegenerate) square. -/
structure IsSquare (p q r s : ℂ) : Prop where
  /-- opposite sides are equal as vectors (a parallelogram; excludes folded figures with `q = s`) -/
  parallel : r - s = q - p
  pq_qr : dist p q = dist q r
  qr_rs : dist q r = dist r s
  rs_sp : dist r s = dist s p
  angle : dot (p - q) (r - q) = 0
  ne : p ≠ q

theorem dist_sq (z w : ℂ) : dist z w ^ 2 = (z.re - w.re) ^ 2 + (z.im - w.im) ^ 2 := by
  rw [Complex.dist_eq, ← normSq_eq_norm_sq, normSq_apply]; simp; ring

theorem dist_eq_iff (z w x y : ℂ) : dist z w = dist x y ↔
    (z.re - w.re) ^ 2 + (z.im - w.im) ^ 2 = (x.re - y.re) ^ 2 + (x.im - y.im) ^ 2 := by
  rw [← dist_sq, ← dist_sq, sq_eq_sq₀ dist_nonneg dist_nonneg]

theorem isSquareCenter_iff {a b m : ℂ} (hab : a ≠ b) :
    IsSquareCenter a b m ↔ m = (a + b) / 2 - I * (b - a) / 2 := by
  have h2 : ∀ z : ℂ, (z / 2).re = z.re / 2 ∧ (z / 2).im = z.im / 2 := fun z => by
    constructor <;> simp
  have hc : m = (a + b) / 2 - I * (b - a) / 2 ↔
      2 * m.re = a.re + b.re + (b.im - a.im) ∧ 2 * m.im = a.im + b.im - (b.re - a.re) := by
    rw [Complex.ext_iff]
    simp only [sub_re, sub_im, add_re, add_im, (h2 _).1, (h2 _).2, mul_re, mul_im, I_re, I_im]
    constructor <;> rintro ⟨h1, h3⟩ <;> constructor <;> linarith
  rw [hc]
  constructor
  · rintro ⟨h1, h3, h4⟩
    rw [dist_eq_iff] at h1
    simp only [dot, orient, sub_re, sub_im] at h3 h4
    set x := a.re - m.re with hx
    set y := a.im - m.im with hy
    set z := b.re - m.re with hz
    set w := b.im - m.im with hw
    have h1' : x ^ 2 + y ^ 2 = z ^ 2 + w ^ 2 := by rw [hx, hy, hz, hw]; linarith
    have h4' : x * w - y * z < 0 := by rw [hx, hy, hz, hw]; linarith
    have h5 : (x * w - y * z - (x ^ 2 + y ^ 2)) * (x * w - y * z + (x ^ 2 + y ^ 2)) = 0 := by
      have : (x * w - y * z) ^ 2 + (x * z + y * w) ^ 2 = (x ^ 2 + y ^ 2) * (z ^ 2 + w ^ 2) := by ring
      rw [h3, ← h1'] at this
      linarith
    have h6 : x * w - y * z + (x ^ 2 + y ^ 2) = 0 :=
      (mul_eq_zero.1 h5).resolve_left (by nlinarith [sq_nonneg x, sq_nonneg y])
    have h7 : (z - y) ^ 2 + (w + x) ^ 2 = 0 := by linarith
    have h8 : z - y = 0 := by nlinarith [sq_nonneg (z - y), sq_nonneg (w + x)]
    have h9 : w + x = 0 := by nlinarith [sq_nonneg (z - y), sq_nonneg (w + x)]
    constructor <;> linarith
  · rintro ⟨h1, h3⟩
    have e1 : m.re = (a.re + b.re + (b.im - a.im)) / 2 := by linarith
    have e2 : m.im = (a.im + b.im - (b.re - a.re)) / 2 := by linarith
    refine ⟨?_, ?_, ?_⟩
    · rw [dist_eq_iff, e1, e2]; ring
    · simp only [dot, sub_re, sub_im, e1, e2]; ring
    · have : 0 < (b.re - a.re) ^ 2 + (b.im - a.im) ^ 2 := by
        rw [← dist_sq]; have := dist_pos.2 hab.symm; positivity
      simp only [orient, sub_re, sub_im, e1, e2]; linarith

/-- On every side there is exactly one such square. -/
theorem existsUnique_squareCenter {a b : ℂ} (hab : a ≠ b) : ∃! m, IsSquareCenter a b m :=
  ⟨_, (isSquareCenter_iff hab).2 rfl, fun _ h => (isSquareCenter_iff hab).1 h⟩

theorem IsSquareCenter.ne {a b m : ℂ} (h : IsSquareCenter a b m) : a ≠ b := by
  rintro rfl; have := h.side; simp [orient] at this

theorem IsSquareCenter.re_im {a b m : ℂ} (h : IsSquareCenter a b m) :
    m.re = (a.re + b.re + (b.im - a.im)) / 2 ∧ m.im = (a.im + b.im - (b.re - a.re)) / 2 := by
  have := (isSquareCenter_iff h.ne).1 h
  rw [this]
  have h2 : ∀ z : ℂ, (z / 2).re = z.re / 2 ∧ (z / 2).im = z.im / 2 := fun z => by constructor <;> simp
  simp only [sub_re, sub_im, add_re, add_im, (h2 _).1, (h2 _).2, mul_re, mul_im, I_re, I_im]
  constructor <;> ring

/-- Q594571, **Van Aubel's theorem**: erect squares on the sides of a quadrilateral `a b c d`, all on the right-hand
side of the sides `ab, bc, cd, da` (the outer side if the quadrilateral is labelled counterclockwise), with centres
`p, q, r, s`. Then the segments `p r` and `q s` that join opposite centres have equal length and are perpendicular. -/
theorem van_aubel {a b c d p q r s : ℂ} (hp : IsSquareCenter a b p) (hq : IsSquareCenter b c q)
    (hr : IsSquareCenter c d r) (hs : IsSquareCenter d a s) :
    dist p r = dist q s ∧ dot (r - p) (s - q) = 0 := by
  obtain ⟨p1, p2⟩ := hp.re_im
  obtain ⟨q1, q2⟩ := hq.re_im
  obtain ⟨r1, r2⟩ := hr.re_im
  obtain ⟨s1, s2⟩ := hs.re_im
  constructor
  · rw [dist_eq_iff, p1, p2, q1, q2, r1, r2, s1, s2]; ring
  · simp only [dot, sub_re, sub_im, p1, p2, q1, q2, r1, r2, s1, s2]; ring

/-- Q2500408, **Thébault's theorem** (Thébault's first problem): the centres of the squares erected on the outer sides
of a parallelogram `a b c d` (counterclockwise, nondegenerate) are the vertices of a square. -/
theorem thebault {a b c d p q r s : ℂ} (hpar : b - a = c - d) (hor : 0 < orient a b c)
    (hp : IsSquareCenter a b p) (hq : IsSquareCenter b c q)
    (hr : IsSquareCenter c d r) (hs : IsSquareCenter d a s) : IsSquare p q r s := by
  obtain ⟨p1, p2⟩ := hp.re_im
  obtain ⟨q1, q2⟩ := hq.re_im
  obtain ⟨r1, r2⟩ := hr.re_im
  obtain ⟨s1, s2⟩ := hs.re_im
  have h1 : d.re = c.re - b.re + a.re := by have := congrArg re hpar; simp at this; linarith
  have h2 : d.im = c.im - b.im + a.im := by have := congrArg im hpar; simp at this; linarith
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · apply Complex.ext
    · simp only [sub_re, p1, q1, r1, s1, h1, h2]; ring
    · simp only [sub_im, p2, q2, r2, s2, h1, h2]; ring
  · rw [dist_eq_iff, p1, p2, q1, q2, r1, r2, h1, h2]; ring
  · rw [dist_eq_iff, q1, q2, r1, r2, s1, s2, h1, h2]; ring
  · rw [dist_eq_iff, p1, p2, r1, r2, s1, s2, h1, h2]; ring
  · simp only [dot, sub_re, sub_im, p1, p2, q1, q2, r1, r2, h1, h2]; ring
  · intro h
    have e1 := congrArg re h
    have e2 := congrArg im h
    rw [p1, q1] at e1
    rw [p2, q2] at e2
    simp only [orient, sub_re, sub_im] at hor
    nlinarith [sq_nonneg (b.re - a.re), sq_nonneg (b.im - a.im), sq_nonneg (c.re - b.re), sq_nonneg (c.im - b.im)]

theorem IsTriangleCenter.re_im {a b m : ℂ} (h : IsTriangleCenter a b m) :
    m.re = (a.re + b.re) / 2 + √3 / 6 * (b.im - a.im) ∧ m.im = (a.im + b.im) / 2 - √3 / 6 * (b.re - a.re) := by
  obtain ⟨e, h1, h2, h3, rfl⟩ := h
  rw [dist_eq_iff] at h1 h2
  have h3' : ∀ z : ℂ, (z / 3).re = z.re / 3 ∧ (z / 3).im = z.im / 3 := fun z => by constructor <;> simp
  simp only [(h3' _).1, (h3' _).2, add_re, add_im]
  simp only [orient, sub_re, sub_im] at h3
  have hs : √3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hs0 : 0 < √3 := by positivity
  set t := √3
  -- `D` is the squared side, `X` the displacement of the apex along the side, `Y` across it
  set x := b.re - a.re
  set y := b.im - a.im
  set u := e.re - (a.re + b.re) / 2 with hu
  set v := e.im - (a.im + b.im) / 2 with hv
  have hX : u * x + v * y = 0 := by simp only [hu, hv, x, y]; nlinarith
  have hY : 4 * (u ^ 2 + v ^ 2) = 3 * (x ^ 2 + y ^ 2) := by simp only [hu, hv, x, y]; nlinarith
  have hZ : x * v - y * u < 0 := by simp only [hu, hv, x, y]; nlinarith
  have h5 : (2 * (x * v - y * u) - t * (x ^ 2 + y ^ 2)) * (2 * (x * v - y * u) + t * (x ^ 2 + y ^ 2)) = 0 := by
    have : (x * v - y * u) ^ 2 + (u * x + v * y) ^ 2 = (x ^ 2 + y ^ 2) * (u ^ 2 + v ^ 2) := by ring
    rw [hX] at this
    linear_combination 4 * this + (x ^ 2 + y ^ 2) * hY - (x ^ 2 + y ^ 2) ^ 2 * hs
  have h6 : 2 * (x * v - y * u) + t * (x ^ 2 + y ^ 2) = 0 :=
    (mul_eq_zero.1 h5).resolve_left (by nlinarith [mul_nonneg hs0.le (add_nonneg (sq_nonneg x) (sq_nonneg y))])
  have h7 : (2 * u - t * y) ^ 2 + (2 * v + t * x) ^ 2 = 0 := by
    linear_combination hY + 2 * t * h6 - (x ^ 2 + y ^ 2) * hs
  have h8 : 2 * u - t * y = 0 := by nlinarith [sq_nonneg (2 * u - t * y), sq_nonneg (2 * v + t * x)]
  have h9 : 2 * v + t * x = 0 := by nlinarith [sq_nonneg (2 * u - t * y), sq_nonneg (2 * v + t * x)]
  constructor <;> linarith

theorem exists_triangleCenter {a b : ℂ} (hab : a ≠ b) : ∃ m, IsTriangleCenter a b m := by
  have hs : √3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hs0 : 0 < √3 := by positivity
  have hD : 0 < (b.re - a.re) ^ 2 + (b.im - a.im) ^ 2 := by
    rw [← dist_sq]; have := dist_pos.2 hab.symm; positivity
  refine ⟨_, ⟨(a.re + b.re) / 2 + √3 / 2 * (b.im - a.im), (a.im + b.im) / 2 - √3 / 2 * (b.re - a.re)⟩,
    ?_, ?_, ?_, rfl⟩
  · rw [dist_eq_iff]; dsimp only
    linear_combination ((b.re - a.re) ^ 2 + (b.im - a.im) ^ 2) / 4 * hs
  · rw [dist_eq_iff]; dsimp only
    linear_combination ((b.re - a.re) ^ 2 + (b.im - a.im) ^ 2) / 4 * hs
  · simp only [orient, sub_re, sub_im]
    nlinarith [mul_pos hs0 hD]

/-- Q637418, **Napoleon's theorem**: erect equilateral triangles on the sides `ab, bc, ca` of a triangle, all on the
right-hand side (the outer side if `a b c` is counterclockwise, the inner side if it is clockwise). Their centres
`p, q, r` form an equilateral triangle, with the same centroid as `a b c`. -/
theorem napoleon {a b c p q r : ℂ} (hp : IsTriangleCenter a b p) (hq : IsTriangleCenter b c q)
    (hr : IsTriangleCenter c a r) :
    dist p q = dist q r ∧ dist q r = dist r p ∧ p + q + r = a + b + c := by
  obtain ⟨p1, p2⟩ := hp.re_im
  obtain ⟨q1, q2⟩ := hq.re_im
  obtain ⟨r1, r2⟩ := hr.re_im
  have hs : √3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  set t := √3
  refine ⟨?_, ?_, ?_⟩
  · rw [dist_eq_iff, p1, p2, q1, q2, r1, r2]
    ring_nf; simp only [hs]; ring
  · rw [dist_eq_iff, p1, p2, q1, q2, r1, r2]
    ring_nf; simp only [hs]; ring
  · apply Complex.ext
    · simp only [add_re, p1, q1, r1]; ring
    · simp only [add_im, p2, q2, r2]; ring

/-- The outer Napoleon triangle of a nondegenerate triangle is nondegenerate. -/
theorem napoleon_ne {a b c p q : ℂ} (hor : 0 < orient a b c) (hp : IsTriangleCenter a b p)
    (hq : IsTriangleCenter b c q) : p ≠ q := by
  obtain ⟨p1, p2⟩ := hp.re_im
  obtain ⟨q1, q2⟩ := hq.re_im
  have hs : √3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hs0 : 0 < √3 := by positivity
  set t := √3
  have key : 3 * dist p q ^ 2 = (dist a b ^ 2 + dist b c ^ 2 + dist c a ^ 2) / 2 + t * orient a b c := by
    simp only [dist_sq, p1, p2, q1, q2, orient, sub_re, sub_im]
    ring_nf; simp only [hs]; ring
  intro h
  rw [h, dist_self] at key
  nlinarith [mul_pos hs0 hor, sq_nonneg (dist a b), sq_nonneg (dist b c), sq_nonneg (dist c a)]

end Thousand.GeometryErected
