import Thousand.Geometry4Steiner
import Mathlib.Geometry.Euclidean.Sphere.Basic

/-! # Lester's theorem -/

namespace Thousand.Lester

open Complex Thousand.Constructible

local notation "cj" => starRingEnd ℂ

/-- The third corner of the equilateral triangle on the side from `b` to `c`, on the side of the line that belongs to the sixth root of unity `z` (`om` or its conjugate). -/
def apex (z b c : ℂ) : ℂ := b + z * (c - b)

/-- `F` is a Fermat point (isogonic centre) of the triangle `a b c`: equilateral triangles are erected on the sides, all to the outside or all to the inside, and `F` lies on the three lines that join their third corners
with the opposite corners of the triangle. For the two values `z = om` and `z = conj om` one gets the two Fermat points. -/
def IsFermat (z a b c F : ℂ) : Prop :=
  F ∈ line[ℝ, a, apex z b c] ∧ F ∈ line[ℝ, b, apex z c a] ∧ F ∈ line[ℝ, c, apex z a b]

/-- `o` has the same distance from the three points. -/
def IsCircumcentre (a b c o : ℂ) : Prop := dist o a = dist o b ∧ dist o a = dist o c

/-- The nine-point centre is the centre of the circle through the midpoints of the sides. -/
def IsNinePointCentre (a b c n : ℂ) : Prop := IsCircumcentre ((b + c) / 2) ((c + a) / 2) ((a + b) / 2) n

theorem om_ne_conj : om ≠ cj om := by
  intro h
  have h2 := congrArg im h
  have : 0 < √3 := Real.sqrt_pos.2 (by norm_num)
  simp [om] at h2; linarith

theorem conj_om_sq : cj om ^ 2 = cj om - 1 := by rw [← map_pow, om_sq]; simp

theorem om_add : om + cj om = 1 := by rw [← one_sub_om]; ring
theorem om_mul : om * cj om = 1 := by rw [← one_sub_om]; linear_combination -om_sq

theorem dist_sq_eq {x y u v : ℂ} (h : dist x y = dist u v) : (x - y) * cj (x - y) = (u - v) * cj (u - v) := by
  rw [mul_conj, mul_conj, normSq_eq_norm_sq, normSq_eq_norm_sq, ← dist_eq_norm, ← dist_eq_norm, h]

theorem eq_dist {x y u v : ℂ} (h : (x - y) * cj (x - y) = (u - v) * cj (u - v)) : dist x y = dist u v := by
  rw [mul_conj, mul_conj, ofReal_inj, normSq_eq_norm_sq, normSq_eq_norm_sq, ← dist_eq_norm, ← dist_eq_norm] at h
  exact (sq_eq_sq₀ dist_nonneg dist_nonneg).1 h

/-- The coordinates used in the proof: `g` is the centroid, and `z` a primitive sixth root of unity. -/
structure Frame (z a b c g s t : ℂ) : Prop where
  hz : z = om ∨ z = cj om
  ha : a = g + s + t
  hb : b = g - z * s - cj z * t
  hc : c = g - cj z * s - z * t

theorem exists_frame {z : ℂ} (hz : z = om ∨ z = cj om) (a b c : ℂ) : ∃ g s t, Frame z a b c g s t := by
  have h1 : z + cj z = 1 := by rcases hz with rfl | rfl <;> [exact om_add; (rw [conj_conj, add_comm]; exact om_add)]
  have h2 : z * cj z = 1 := by rcases hz with rfl | rfl <;> [exact om_mul; (rw [conj_conj, mul_comm]; exact om_mul)]
  have hz1 : cj z = 1 - z := by linear_combination h1
  have hq : z ^ 2 = z - 1 := by rw [hz1] at h2; linear_combination -h2
  refine ⟨(a + b + c) / 3, (a - cj z * b - z * c) / 3, (a - z * b - cj z * c) / 3, hz, by linear_combination (b + c) / 3 * h1, ?_, ?_⟩
  · rw [hz1]; linear_combination (2 * b / 3 - 2 * c / 3) * hq
  · rw [hz1]; linear_combination (2 * c / 3 - 2 * b / 3) * hq

section

variable {z a b c g s t : ℂ} (f : Frame z a b c g s t)
include f

theorem Frame.add : z + cj z = 1 := by rcases f.hz with rfl | rfl <;> [exact om_add; (rw [conj_conj, add_comm]; exact om_add)]
theorem Frame.mul : z * cj z = 1 := by rcases f.hz with rfl | rfl <;> [exact om_mul; (rw [conj_conj, mul_comm]; exact om_mul)]
theorem Frame.sq : z ^ 2 = z - 1 := by rcases f.hz with rfl | rfl <;> [exact om_sq; exact conj_om_sq]
theorem Frame.conj : cj z = 1 - z := by linear_combination f.add
theorem Frame.ne : 1 - 2 * z ≠ 0 := by
  intro h
  have h1 := f.sq
  have h2 : z = 1 / 2 := by linear_combination -h / 2
  rw [h2] at h1; norm_num at h1

theorem Frame.fermat {F : ℂ} (h : IsFermat z a b c F) : (F - g) * cj s = -(cj t * s) := by
  obtain ⟨h1, h2, -⟩ := h
  obtain ⟨x, hx⟩ := mem_line.1 h1
  obtain ⟨y, hy⟩ := mem_line.1 h2
  have hz := f.conj
  have hq := f.sq
  have h0 := f.ne
  have e1 : F - g - t = (1 - 3 * x) * s := by
    rw [hx, apex, f.ha, f.hb, f.hc, hz]; linear_combination (x * (2 * s - 2 * t)) * hq
  have e2 : F - g + cj z * t = -((1 - 3 * y) * z * s) := by
    rw [hy, apex, f.ha, f.hb, f.hc, hz]; linear_combination (y * (t - s)) * hq
  have e1' := congrArg cj e1
  have e2' := congrArg cj e2
  simp only [map_sub, map_add, map_mul, map_neg, conj_ofReal, map_one, map_ofNat, conj_conj] at e1' e2'
  rw [hz] at e2 e2'
  have i1 : (F - g - t) * cj s = (cj F - cj g - cj t) * s := by linear_combination cj s * e1 - s * e1'
  have i2 : (F - g + (1 - z) * t) * ((1 - z) * cj s) = (cj F - cj g + z * cj t) * (z * s) := by linear_combination (1 - z) * cj s * e2 - z * s * e2'
  refine mul_left_cancel₀ h0 ?_
  linear_combination i2 - z * i1 - (t * cj s - cj t * s) * hq

theorem Frame.swap : Frame (cj z) a b c g t s :=
  ⟨by rcases f.hz with h | h <;> rw [h] <;> simp, by rw [f.ha]; ring, by rw [f.hb, conj_conj]; ring, by rw [f.hc, conj_conj]; ring⟩

theorem Frame.centre {o : ℂ} (h : IsCircumcentre a b c o) :
    (o - g) * cj s + cj (o - g) * t = s * cj t ∧ (o - g) * cj t + cj (o - g) * s = t * cj s := by
  have e1 := dist_sq_eq h.1
  have e2 := dist_sq_eq h.2
  have hz := f.conj
  have hq := f.sq
  have h0 := f.ne
  rw [show o - a = (o - g) - (s + t) by rw [f.ha]; ring] at e1 e2
  rw [show o - b = (o - g) + (z * s + cj z * t) by rw [f.hb]; ring] at e1
  rw [show o - c = (o - g) + (cj z * s + z * t) by rw [f.hc]; ring] at e2
  obtain ⟨O, hO⟩ : ∃ O, O = o - g := ⟨_, rfl⟩
  rw [← hO] at e1 e2 ⊢
  simp only [map_sub, map_add, map_mul, conj_conj] at e1 e2
  rw [hz] at e1 e2
  have u1 : (2 - z) * (O * cj s + cj O * t - s * cj t) + (1 + z) * (O * cj t + cj O * s - t * cj s) = 0 := by
    linear_combination -e1 - (s * cj t + t * cj s - s * cj s - t * cj t) * hq
  have u2 : (1 + z) * (O * cj s + cj O * t - s * cj t) + (2 - z) * (O * cj t + cj O * s - t * cj s) = 0 := by
    linear_combination -e2 - (s * cj t + t * cj s - s * cj s - t * cj t) * hq
  have h3 : 3 * (1 - 2 * z) ≠ 0 := mul_ne_zero three_ne_zero h0
  constructor
  · refine mul_left_cancel₀ h3 ?_; linear_combination (2 - z) * u1 - (1 + z) * u2
  · refine mul_left_cancel₀ h3 ?_; linear_combination (2 - z) * u2 - (1 + z) * u1

theorem Frame.medial : Frame z ((b + c) / 2) ((c + a) / 2) ((a + b) / 2) g (-s / 2) (-t / 2) := by
  have hz := f.conj
  refine ⟨f.hz, ?_, ?_, ?_⟩
  · rw [f.hb, f.hc, hz]; ring
  · rw [f.ha, f.hc, hz]; ring
  · rw [f.ha, f.hb, hz]; ring

/-- The triangle is degenerate if `|s| = |t|`. -/
theorem Frame.collinear (h : s * cj s = t * cj t) : Collinear ℝ {a, b, c} := by
  have hz := f.conj
  have hq := f.sq
  by_cases hab : a = b
  · rw [hab, Set.insert_eq_of_mem (Set.mem_insert _ _)]; exact collinear_pair ℝ _ _
  have h1 : c ∈ line[ℝ, a, b] := by
    refine mem_line_of_crs hab ?_
    have h2 : (b - a) * cj (c - a) - cj (b - a) * (c - a) = 0 := by
      rw [f.ha, f.hb, f.hc]
      simp only [map_sub, map_add, map_mul, conj_conj]
      rw [hz]; linear_combination (6 * z - 3) * h
    have h3 : (b - a) * cj (c - a) - cj (b - a) * (c - a) = ((-2 * crs (b - a) (c - a) : ℝ) : ℂ) * I := by
      apply Complex.ext <;> simp [crs] <;> ring
    rw [h3, mul_eq_zero, or_iff_left I_ne_zero, ofReal_eq_zero] at h2
    linarith
  have := (collinear_insert_of_mem_affineSpan_pair h1)
  rwa [Set.insert_comm c a, Set.pair_comm c b] at this

/-- The triangle is isosceles if `(s * conj t) ^ 3` is real. -/
theorem Frame.isosceles (h : (s * cj t) ^ 3 = (t * cj s) ^ 3) : dist a b = dist a c ∨ dist b a = dist b c ∨ dist c a = dist c b := by
  have hz := f.conj
  have hq := f.sq
  have h1 : (t * cj s - s * cj t) * ((t * cj s + z * (s * cj t)) * (t * cj s + (1 - z) * (s * cj t))) = 0 := by
    linear_combination -h - (t * cj s - s * cj t) * (s * cj t) ^ 2 * hq
  rcases mul_eq_zero.1 h1 with h1 | h1
  · left; refine eq_dist ?_
    rw [f.ha, f.hb, f.hc]; simp only [map_sub, map_add, map_mul, conj_conj]; rw [hz]
    linear_combination (3 * (1 - 2 * z)) * h1
  rcases mul_eq_zero.1 h1 with h1 | h1
  · right; left; refine eq_dist ?_
    rw [f.ha, f.hb, f.hc]; simp only [map_sub, map_add, map_mul, conj_conj]; rw [hz]
    linear_combination 3 * (2 - z) * h1 + 3 * (s * cj s + t * cj t - t * cj s) * hq
  · right; right; refine eq_dist ?_
    rw [f.ha, f.hb, f.hc]; simp only [map_sub, map_add, map_mul, conj_conj]; rw [hz]
    linear_combination 3 * (1 + z) * h1 + 3 * (s * cj s + t * cj t - t * cj s) * hq

end

/-- In a triangle that is not isosceles both Fermat points exist. -/
theorem exists_fermat {a b c : ℂ} (h1 : dist a b ≠ dist a c) (h2 : dist b a ≠ dist b c) (h3 : dist c a ≠ dist c b) {z : ℂ} (hz : z = om ∨ z = cj om) :
    ∃ F, IsFermat z a b c F := by
  obtain ⟨g, s, t, f⟩ := exists_frame hz a b c
  have hs : s ≠ 0 := by
    rintro rfl
    rcases f.isosceles (by simp) with h | h | h
    exacts [h1 h, h2 h, h3 h]
  have hS : cj s ≠ 0 := (map_ne_zero _).2 hs
  have hzc := f.conj
  have hq := f.sq
  have real : ∀ w : ℂ, ((2 * w.re : ℝ) : ℂ) = w + cj w := fun w => by rw [add_conj]
  refine ⟨g - cj t * s / cj s, mem_line.2 ⟨(1 + 2 * (t / s).re) / 3, ?_⟩, mem_line.2 ⟨(1 - 2 * (z * t / s).re) / 3, ?_⟩, mem_line.2 ⟨(1 - 2 * (cj z * t / s).re) / 3, ?_⟩⟩
  · rw [ofReal_div, ofReal_add, real, apex, f.ha, f.hb, f.hc]
    simp only [map_div₀, ofReal_one, ofReal_ofNat]; rw [hzc]
    field_simp
    linear_combination -((s * cj s + (cj s * t + cj t * s)) * (2 * s - 2 * t)) * hq
  · rw [ofReal_div, ofReal_sub, real, apex, f.ha, f.hb, f.hc]
    simp only [map_div₀, map_mul, ofReal_one, ofReal_ofNat]; rw [hzc]
    field_simp
    linear_combination (-3 * cj t * s ^ 2 + 3 * s * cj s * t - (s * cj s - (cj s * z * t + cj t * s * (1 - z))) * (t - s)) * hq
  · rw [ofReal_div, ofReal_sub, real, apex, f.ha, f.hb, f.hc]
    simp only [map_div₀, map_mul, conj_conj, ofReal_one, ofReal_ofNat]; rw [hzc]
    field_simp
    linear_combination (-3 * cj t * s ^ 2 + 3 * s * cj s * t - (s * cj s - (cj s * (1 - z) * t + cj t * s * z)) * (t - s)) * hq

/-- Two pairs of points that correspond to each other under the inversion in the circle around `0` with the radius `‖o‖` lie on one circle, if they are not on one line through `0`. -/
theorem concyclic {o x y : ℂ} (h : cj o * x - o * cj x ≠ 0) (hxy : x * cj y = o * cj o) :
    ∃ k : ℂ, ∀ p, p = 2 * o ∨ p = o / 2 ∨ p = x ∨ p = y → (p - k) * cj (p - k) = k * cj k - o * cj o := by
  have hx0 : x ≠ 0 := by rintro rfl; simp at h
  have hx1 : cj x ≠ 0 := (map_ne_zero _).2 hx0
  obtain ⟨D, hD⟩ : ∃ D, D = cj o * x - o * cj x := ⟨_, rfl⟩
  have hD' : cj D = -D := by rw [hD]; simp
  rw [← hD] at h
  let k := 2 * ((5 * (o * cj o) / 4) * x - ((x * cj x + o * cj o) / 2) * o) / D
  have hk : k * D = 2 * ((5 * (o * cj o) / 4) * x - ((x * cj x + o * cj o) / 2) * o) := div_mul_cancel₀ _ h
  have hk' : cj k * D = -(2 * ((5 * (o * cj o) / 4) * cj x - ((x * cj x + o * cj o) / 2) * cj o)) := by
    have := congrArg cj hk
    simp only [map_mul, map_sub, map_add, map_div₀, map_ofNat, conj_conj, hD'] at this
    linear_combination -this
  have k1 : o * cj k + cj o * k = 5 / 2 * (o * cj o) := by
    refine mul_right_cancel₀ h ?_; linear_combination o * hk' + cj o * hk - (5 / 2 * (o * cj o)) * hD
  have k2 : x * cj k + cj x * k = x * cj x + o * cj o := by
    refine mul_right_cancel₀ h ?_; linear_combination x * hk' + cj x * hk - (x * cj x + o * cj o) * hD
  have hyx : y * cj x = o * cj o := by
    have := congrArg cj hxy; simp only [map_mul, conj_conj] at this; linear_combination this
  refine ⟨k, fun p hp => ?_⟩
  rcases hp with rfl | rfl | rfl | rfl
  · simp only [map_sub, map_mul, map_ofNat]; linear_combination -2 * k1
  · simp only [map_sub, map_div₀, map_ofNat]; linear_combination -(1 / 2) * k1
  · simp only [map_sub]; linear_combination -k2
  · simp only [map_sub]
    refine mul_left_cancel₀ (mul_ne_zero hx0 hx1) ?_
    linear_combination (p * cj x - cj x * k) * hxy + (o * cj o - x * cj k) * hyx - o * cj o * k2

/-- Q1631749, **Lester's theorem**: in a scalene triangle `a b c`, the two Fermat points `F₁`, `F₂`, the nine-point centre `n` and the circumcentre `o` lie on one circle. -/
theorem lester {a b c F₁ F₂ n o : ℂ} (habc : ¬ Collinear ℝ {a, b, c}) (h1 : dist a b ≠ dist a c) (h2 : dist b a ≠ dist b c) (h3 : dist c a ≠ dist c b)
    (hF₁ : IsFermat om a b c F₁) (hF₂ : IsFermat (cj om) a b c F₂) (hn : IsNinePointCentre a b c n) (ho : IsCircumcentre a b c o) :
    EuclideanGeometry.Cospherical ({F₁, F₂, n, o} : Set ℂ) := by
  obtain ⟨g, s, t, f⟩ := exists_frame (Or.inl rfl) a b c
  have hq : (s * cj t) ^ 3 ≠ (t * cj s) ^ 3 := fun h => by
    rcases f.isosceles h with h | h | h
    exacts [h1 h, h2 h, h3 h]
  have hs : s ≠ 0 := by rintro rfl; simp at hq
  have ht : t ≠ 0 := by rintro rfl; simp at hq
  have hS : cj s ≠ 0 := (map_ne_zero _).2 hs
  have hT : cj t ≠ 0 := (map_ne_zero _).2 ht
  have hD : s * cj s - t * cj t ≠ 0 := fun h => habc (f.collinear (sub_eq_zero.1 h))
  have e1 := f.fermat hF₁
  have e2 := f.swap.fermat hF₂
  obtain ⟨o1, o2⟩ := f.centre ho
  obtain ⟨n1, n2⟩ := f.medial.centre hn
  obtain ⟨S, hSd⟩ : ∃ S, S = cj s := ⟨_, rfl⟩
  obtain ⟨T, hTd⟩ : ∃ T, T = cj t := ⟨_, rfl⟩
  obtain ⟨D, hDd⟩ : ∃ D, D = s * S - t * T := ⟨_, rfl⟩
  have cS : cj S = s := by rw [hSd, conj_conj]
  have cT : cj T = t := by rw [hTd, conj_conj]
  have cD : cj D = D := by rw [hDd]; simp only [map_sub, map_mul, cS, cT, ← hSd, ← hTd]; ring
  simp only [map_neg, map_div₀, map_ofNat, ← hSd, ← hTd] at e1 e2 o1 o2 n1 n2 hq hS hT hD
  rw [← hDd] at hD
  have O : (o - g) * D = s ^ 2 * T - t ^ 2 * S := by rw [hDd]; linear_combination s * o1 - t * o2
  have O' : cj (o - g) * D = S ^ 2 * t - T ^ 2 * s := by
    have := congrArg cj O; simpa only [map_mul, map_sub, map_pow, cS, cT, cD, ← hSd, ← hTd] using this
  have N : n - g = -(o - g) / 2 := by
    refine mul_right_cancel₀ hD ?_
    have : (n - g) * D = -(s ^ 2 * T - t ^ 2 * S) / 2 := by rw [hDd]; linear_combination -2 * s * n1 + 2 * t * n2
    rw [this, ← O]; ring
  obtain ⟨u, hu⟩ : ∃ u, u = o - g := ⟨_, rfl⟩
  rw [← hu] at O O' N
  obtain ⟨x, hx⟩ : ∃ x, x = F₁ - g + u := ⟨_, rfl⟩
  obtain ⟨y, hy⟩ : ∃ y, y = F₂ - g + u := ⟨_, rfl⟩
  have X : x * (S * D) = t * (s * T ^ 2 - t * S ^ 2) := by rw [hx]; rw [hDd] at O ⊢; linear_combination (s * S - t * T) * e1 + S * O
  have Y : y * (T * D) = s * (s * T ^ 2 - t * S ^ 2) := by rw [hy]; rw [hDd] at O ⊢; linear_combination (s * S - t * T) * e2 + T * O
  have X' : cj x * (s * D) = T * (S * t ^ 2 - T * s ^ 2) := by
    have := congrArg cj X; simpa only [map_mul, map_sub, map_pow, cS, cT, cD, ← hSd, ← hTd] using this
  have Y' : cj y * (t * D) = S * (S * t ^ 2 - T * s ^ 2) := by
    have := congrArg cj Y; simpa only [map_mul, map_sub, map_pow, cS, cT, cD, ← hSd, ← hTd] using this
  have hxy : x * cj y = u * cj u := by
    refine mul_right_cancel₀ (mul_ne_zero (mul_ne_zero hS ht) (mul_ne_zero hD hD)) ?_
    calc x * cj y * (S * t * (D * D)) = (x * (S * D)) * (cj y * (t * D)) := by ring
      _ = (u * D) * (cj u * D) * (S * t) := by rw [X, Y', O, O']; ring
      _ = _ := by ring
  have hne : cj u * x - u * cj x ≠ 0 := by
    intro h
    have h4 : (cj u * x - u * cj x) * (S * s * (D * D)) = D * ((s * T) ^ 3 - (t * S) ^ 3) := by
      calc (cj u * x - u * cj x) * (S * s * (D * D)) = (cj u * D) * (x * (S * D)) * s - (u * D) * (cj x * (s * D)) * S := by ring
        _ = _ := by rw [X, X', O, O', hDd]; ring
    rw [h, zero_mul] at h4
    exact hq (sub_eq_zero.1 ((mul_eq_zero.1 h4.symm).resolve_left hD))
  obtain ⟨k, hk⟩ := concyclic hne hxy
  refine ⟨g - u + k, √((k * cj k - u * cj u).re), ?_⟩
  have fin : ∀ p : ℂ, (p + k - k = 2 * u ∨ p + k - k = u / 2 ∨ p + k - k = x ∨ p + k - k = y) → dist (g - u + p) (g - u + k) = √((k * cj k - u * cj u).re) := by
    intro p hp
    rw [add_sub_cancel_right] at hp
    rw [← hk p hp, mul_conj, ofReal_re, normSq_eq_norm_sq, Real.sqrt_sq (norm_nonneg _), dist_eq_norm]
    congr 1; ring
  intro p hp
  have hp' : p = g - u + (p - g + u) := by ring
  rw [hp']
  apply fin
  rw [add_sub_cancel_right]
  rcases hp with rfl | rfl | rfl | rfl
  · exact Or.inr (Or.inr (Or.inl hx.symm))
  · exact Or.inr (Or.inr (Or.inr hy.symm))
  · right; left; rw [N]; ring
  · left; rw [hu]; ring

end Thousand.Lester
