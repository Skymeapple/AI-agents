import Mathlib.Geometry.Euclidean.Triangle
import Mathlib.Analysis.Convex.Combination
import Mathlib.Tactic

/-! # Morley's trisector theorem

With `3a, 3b, 3c` the angles of the triangle and `D` the diameter of its circumcircle, every side of the Morley triangle
is `4 D sin a sin b sin c`. -/

namespace Thousand.Morley

open EuclideanGeometry Real
open scoped RealInnerProductSpace

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- The unoriented angle between two vectors. -/
local notation "vangle" => InnerProductGeometry.angle

theorem inner_eq (x y : V) : ⟪x, y⟫ = ‖x‖ * ‖y‖ * cos (vangle x y) := by
  rw [← InnerProductGeometry.cos_angle_mul_norm_mul_norm x y]; ring

/-! ### Trigonometry -/

theorem sin_sq_identity {x y a : ℝ} (h : x + y + a = π) :
    sin x ^ 2 + sin y ^ 2 - 2 * sin x * sin y * cos a = sin a ^ 2 := by
  have ha : a = π - (x + y) := by linarith
  rw [ha, cos_pi_sub, sin_pi_sub, cos_add, sin_add]
  have h1 := sin_sq_add_cos_sq x
  have h2 := sin_sq_add_cos_sq y
  have e1 : cos x ^ 2 = 1 - sin x ^ 2 := by linarith
  have e2 : cos y ^ 2 = 1 - sin y ^ 2 := by linarith
  ring_nf
  rw [e1, e2]
  ring

/-- `sin 3c = 4 sin c sin (π/3 - c) sin (π/3 + c)`. -/
theorem sin_three {c : ℝ} : sin (3 * c) = 4 * sin c * sin (π / 3 - c) * sin (π / 3 + c) := by
  rw [sin_three_mul, sin_sub, sin_add, sin_pi_div_three, cos_pi_div_three]
  have h1 := sin_sq_add_cos_sq c
  have e1 : cos c ^ 2 = 1 - sin c ^ 2 := by linarith
  have h3 : √3 ^ 2 = 3 := sq_sqrt (by norm_num)
  ring_nf
  rw [e1, h3]
  ring

/-! ### The angle between the two trisectors -/

/-- A vector between `p` and `q` in terms of its angle with `p`. -/
theorem coords {p q : V} {s t a : ℝ} (ht : 0 ≤ t) (ha0 : 0 < a) (ha : 3 * a < π)
    (hpq : vangle p q = 3 * a) (hw : vangle (s • p + t • q) p = a) (hp : p ≠ 0) :
    t * ‖q‖ * sin (3 * a) = ‖s • p + t • q‖ * sin a ∧
      s * ‖p‖ + t * ‖q‖ * cos (3 * a) = ‖s • p + t • q‖ * cos a := by
  have hm : 0 < ‖p‖ := norm_pos_iff.2 hp
  have h1 := inner_eq p q
  have h2 := inner_eq (s • p + t • q) p
  rw [hpq] at h1
  rw [hw, inner_add_left, real_inner_smul_left, real_inner_smul_left, real_inner_self_eq_norm_sq, real_inner_comm p q,
    h1] at h2
  have h3 : s * ‖p‖ + t * ‖q‖ * cos (3 * a) = ‖s • p + t • q‖ * cos a := by
    have : ‖p‖ * (s * ‖p‖ + t * ‖q‖ * cos (3 * a)) = ‖p‖ * (‖s • p + t • q‖ * cos a) := by linarith
    exact mul_left_cancel₀ hm.ne' this
  refine ⟨?_, h3⟩
  have h4 : ‖s • p + t • q‖ ^ 2 = (s * ‖p‖) ^ 2 + (t * ‖q‖) ^ 2 + 2 * (s * ‖p‖) * (t * ‖q‖) * cos (3 * a) := by
    rw [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right, inner_add_right]
    simp only [real_inner_smul_left, real_inner_smul_right, real_inner_comm p q, real_inner_self_eq_norm_sq, h1, norm_smul, mul_pow,
      Real.norm_eq_abs, sq_abs]
    ring
  have hs1 : 0 < sin (3 * a) := sin_pos_of_pos_of_lt_pi (by linarith) ha
  have hs2 : 0 < sin a := sin_pos_of_pos_of_lt_pi ha0 (by linarith)
  refine (sq_eq_sq₀ (by positivity) (by positivity)).1 ?_
  have h5 : (s * ‖p‖ + t * ‖q‖ * cos (3 * a)) ^ 2 = (‖s • p + t • q‖ * cos a) ^ 2 := by rw [h3]
  linear_combination (-1) * h4 - h5 + (t * ‖q‖) ^ 2 * sin_sq_add_cos_sq (3 * a) -
    ‖s • p + t • q‖ ^ 2 * sin_sq_add_cos_sq a

/-- The two trisectors at a vertex with angle `3a` enclose the angle `a`. -/
theorem inner_trisectors {p q : V} {s t s' t' a : ℝ} (ht : 0 ≤ t) (hs' : 0 ≤ s') (ha0 : 0 < a)
    (ha : 3 * a < π) (hpq : vangle p q = 3 * a) (hp : p ≠ 0) (hq : q ≠ 0) (h1 : vangle (s • p + t • q) p = a)
    (h2 : vangle (s' • p + t' • q) q = a) :
    ⟪s • p + t • q, s' • p + t' • q⟫ = ‖s • p + t • q‖ * ‖s' • p + t' • q‖ * cos a := by
  obtain ⟨e1, e2⟩ := coords ht ha0 ha hpq h1 hp
  obtain ⟨e3, e4⟩ := coords (p := q) (q := p) (s := t') hs' ha0 ha (by rw [InnerProductGeometry.angle_comm, hpq])
    (by rw [add_comm]; exact h2) hq
  rw [add_comm (t' • q)] at e3 e4
  have h3 := inner_eq p q
  rw [hpq] at h3
  have h4 : ⟪s • p + t • q, s' • p + t' • q⟫ = (s * ‖p‖) * (s' * ‖p‖) + (t * ‖q‖) * (t' * ‖q‖) +
      ((s * ‖p‖) * (t' * ‖q‖) + (t * ‖q‖) * (s' * ‖p‖)) * cos (3 * a) := by
    rw [inner_add_left, inner_add_right, inner_add_right]
    simp only [real_inner_smul_left, real_inner_smul_right, real_inner_comm p q, real_inner_self_eq_norm_sq, h3]
    ring
  rw [h4]
  generalize ‖s • p + t • q‖ = W at *
  generalize ‖s' • p + t' • q‖ = W' at *
  generalize s * ‖p‖ = S at *
  generalize t * ‖q‖ = T at *
  generalize s' * ‖p‖ = S' at *
  generalize t' * ‖q‖ = T' at *
  have i1 : sin (3 * a) * sin a + cos (3 * a) * cos a = cos (2 * a) := by
    rw [show 2 * a = 3 * a - a by ring, cos_sub]; ring
  have i2 : cos a - cos (3 * a) * cos (2 * a) = sin (3 * a) * sin (2 * a) := by
    rw [show cos a = cos (3 * a - 2 * a) by ring_nf, cos_sub]; ring
  have i3 : cos a * cos (2 * a) + sin a * sin (2 * a) = cos a := by
    conv_rhs => rw [show a = 2 * a - a by ring, cos_sub]
    ring
  have i4 := sin_sq_add_cos_sq (3 * a)
  have e5 : S' + T' * cos (3 * a) = W' * cos (2 * a) := by
    linear_combination (-S') * i4 + sin (3 * a) * e3 + cos (3 * a) * e4 + W' * i1
  have e6 : S = W * cos a - T * cos (3 * a) := by linarith
  have e7 : S * cos (2 * a) + T * cos a = W * cos a := by
    linear_combination cos (2 * a) * e6 + T * i2 + sin (2 * a) * e1 + W * i3
  linear_combination S * e5 + T * e4 + W' * e7

/-! ### The sides -/

theorem exists_coords {A B C R : V} (h : R ∈ convexHull ℝ {A, B, C}) :
    ∃ s t : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ R - A = s • (B - A) + t • (C - A) := by
  have hc : Convex ℝ {R : V | ∃ s t : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ R - A = s • (B - A) + t • (C - A)} := by
    rintro x ⟨s, t, hs, ht, h1⟩ y ⟨s', t', hs', ht', h2⟩ a b ha hb hab
    refine ⟨a * s + b * s', a * t + b * t', by positivity, by positivity, ?_⟩
    have h3 : a • x + b • y - A = a • (x - A) + b • (y - A) := by
      have : A = (a + b) • A := by rw [hab, one_smul]
      conv_lhs => rw [this]
      module
    rw [h3, h1, h2]; module
  refine convexHull_min ?_ hc h
  rintro x (rfl | rfl | rfl)
  · exact ⟨0, 0, le_rfl, le_rfl, by simp⟩
  · exact ⟨1, 0, zero_le_one, le_rfl, by simp⟩
  · exact ⟨0, 1, le_rfl, zero_le_one, by simp⟩

/-- The distance from a vertex to the intersection of two trisectors. -/
theorem dist_vertex {A B R : V} {a b c D : ℝ} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hsum : a + b + c = π / 3)
    (hAB : A ≠ B) (h1 : ∠ R A B = a) (h2 : ∠ R B A = b) (hD : dist A B = D * sin (3 * c)) :
    dist A R = 4 * D * sin b * sin c * sin (π / 3 + c) := by
  have hpi := pi_pos
  have e1 : ∠ A B R = b := by rw [EuclideanGeometry.angle_comm]; exact h2
  have hR : ∠ B R A = π - (a + b) := by
    have h4 := angle_add_angle_add_angle_eq_pi R hAB
    linarith [EuclideanGeometry.angle_comm A R B, EuclideanGeometry.angle_comm R A B]
  have h6 := law_sin B R A
  rw [dist_comm R A, e1] at h6
  have hab : a + b = π / 3 - c := by linarith
  rw [hR, sin_pi_sub, hab, hD, sin_three] at h6
  have hpos : 0 < sin (π / 3 - c) := sin_pos_of_pos_of_lt_pi (by linarith) (by linarith)
  refine mul_left_cancel₀ hpos.ne' ?_
  linear_combination h6

/-- A side of the Morley triangle. -/
theorem dist_side {A B C Q R : V} {a b c D : ℝ} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hsum : a + b + c = π / 3)
    (hAB : A ≠ B) (hAC : A ≠ C) (hA : ∠ B A C = 3 * a) (hR : R ∈ convexHull ℝ {A, B, C})
    (hQ : Q ∈ convexHull ℝ {A, B, C}) (hR1 : ∠ R A B = a) (hR2 : ∠ R B A = b) (hQ1 : ∠ Q A C = a) (hQ2 : ∠ Q C A = c)
    (hD0 : 0 ≤ D) (hD1 : dist A B = D * sin (3 * c)) (hD2 : dist A C = D * sin (3 * b)) :
    dist R Q = 4 * D * sin a * sin b * sin c := by
  have hpi := pi_pos
  have h1 := dist_vertex ha hb hc hsum hAB hR1 hR2 hD1
  have h2 := dist_vertex ha hc hb (by linarith) hAC hQ1 hQ2 hD2
  obtain ⟨s, t, -, ht, hRc⟩ := exists_coords hR
  obtain ⟨s', t', hs', -, hQc⟩ := exists_coords hQ
  have h3 : ⟪R - A, Q - A⟫ = ‖R - A‖ * ‖Q - A‖ * cos a := by
    rw [hRc, hQc]
    refine inner_trisectors ht hs' ha (by linarith) hA (sub_ne_zero.2 hAB.symm) (sub_ne_zero.2 hAC.symm) ?_ ?_
    · rw [← hRc]; exact hR1
    · rw [← hQc]; exact hQ1
  rw [← dist_eq_norm, ← dist_eq_norm, dist_comm R A, dist_comm Q A, h1, h2] at h3
  have h4 : dist R Q ^ 2 = dist A R ^ 2 + dist A Q ^ 2 - 2 * ⟪R - A, Q - A⟫ := by
    rw [dist_eq_norm, show R - Q = (R - A) - (Q - A) by abel, norm_sub_sq_real, dist_comm A R, dist_comm A Q,
      dist_eq_norm, dist_eq_norm]
    ring
  have h5 := sin_sq_identity (x := π / 3 + c) (y := π / 3 + b) (a := a) (by linarith)
  have hsa := sin_pos_of_pos_of_lt_pi ha (by linarith)
  have hsb := sin_pos_of_pos_of_lt_pi hb (by linarith)
  have hsc := sin_pos_of_pos_of_lt_pi hc (by linarith)
  refine (sq_eq_sq₀ dist_nonneg (by positivity)).1 ?_
  rw [h4, h3, h1, h2]
  linear_combination (4 * D * sin b * sin c) ^ 2 * h5

/-- Q913447, **Morley's trisector theorem**: let `ABC` be a nondegenerate triangle (in a Euclidean space of any
dimension), and let `P`, `Q`, `R` be points of the triangle such that the lines from `B` and `C` to `P` are the angle
trisectors next to the side `BC`, and likewise for `Q` and `CA`, and for `R` and `AB`. Then the triangle `PQR` is
equilateral, and its side is not 0. -/
theorem morley {A B C P Q R : V} (h : ¬ Collinear ℝ {A, B, C})
    (hP : P ∈ convexHull ℝ {A, B, C}) (hPB : ∠ P B C = ∠ A B C / 3) (hPC : ∠ P C B = ∠ A C B / 3)
    (hQ : Q ∈ convexHull ℝ {A, B, C}) (hQC : ∠ Q C A = ∠ A C B / 3) (hQA : ∠ Q A C = ∠ B A C / 3)
    (hR : R ∈ convexHull ℝ {A, B, C}) (hRA : ∠ R A B = ∠ B A C / 3) (hRB : ∠ R B A = ∠ A B C / 3) :
    dist P Q = dist Q R ∧ dist Q R = dist R P ∧ 0 < dist P Q := by
  have hpi := pi_pos
  have hAB : A ≠ B := ne₁₂_of_not_collinear h
  have hAC : A ≠ C := ne₁₃_of_not_collinear h
  have hBC : B ≠ C := ne₂₃_of_not_collinear h
  have hsum := angle_add_angle_add_angle_eq_pi C hAB.symm
  have e1 : ∠ C A B = ∠ B A C := EuclideanGeometry.angle_comm _ _ _
  have e2 : ∠ B C A = ∠ A C B := EuclideanGeometry.angle_comm _ _ _
  have e3 : ∠ C B A = ∠ A B C := EuclideanGeometry.angle_comm _ _ _
  have pos : ∀ {X Y Z : V}, ¬ Collinear ℝ {X, Y, Z} → 0 < ∠ X Y Z := fun hXYZ =>
    (EuclideanGeometry.angle_nonneg _ _ _).lt_of_ne' fun h0 => hXYZ (collinear_of_angle_eq_zero h0)
  have perm1 : ({C, A, B} : Set V) = {A, B, C} := by ext x; simp only [Set.mem_insert_iff, Set.mem_singleton_iff]; tauto
  have perm2 : ({B, A, C} : Set V) = {A, B, C} := by ext x; simp only [Set.mem_insert_iff, Set.mem_singleton_iff]; tauto
  have perm3 : ({A, C, B} : Set V) = {A, B, C} := by ext x; simp only [Set.mem_insert_iff, Set.mem_singleton_iff]; tauto
  have perm4 : ({B, C, A} : Set V) = {A, B, C} := by ext x; simp only [Set.mem_insert_iff, Set.mem_singleton_iff]; tauto
  have hA0 : 0 < ∠ B A C := pos (by rw [perm2]; exact h)
  have hB0 : 0 < ∠ A B C := pos h
  have hC0 : 0 < ∠ A C B := pos (by rw [perm3]; exact h)
  obtain ⟨a, ha⟩ : ∃ a, a = ∠ B A C / 3 := ⟨_, rfl⟩
  obtain ⟨b, hb⟩ : ∃ b, b = ∠ A B C / 3 := ⟨_, rfl⟩
  obtain ⟨c, hc⟩ : ∃ c, c = ∠ A C B / 3 := ⟨_, rfl⟩
  have ha3 : ∠ B A C = 3 * a := by linarith
  have hb3 : ∠ A B C = 3 * b := by linarith
  have hc3 : ∠ A C B = 3 * c := by linarith
  have habc : a + b + c = π / 3 := by linarith
  have hsa : 0 < sin (3 * a) := sin_pos_of_pos_of_lt_pi (by linarith) (by linarith)
  rw [← ha] at hQA hRA
  rw [← hb] at hPB hRB
  rw [← hc] at hPC hQC
  -- the diameter of the circumcircle
  obtain ⟨D, hD⟩ : ∃ D, D = dist B C / sin (3 * a) := ⟨_, rfl⟩
  have hD0 : 0 < D := by rw [hD]; exact div_pos (dist_pos.2 hBC) hsa
  have d1 : dist B C = D * sin (3 * a) := by rw [hD]; field_simp
  have d2 : dist A B = D * sin (3 * c) := by
    have h1 := law_sin C A B
    rw [e1, ha3, e2, hc3, d1] at h1
    exact mul_left_cancel₀ hsa.ne' (by linarith)
  have d3 : dist A C = D * sin (3 * b) := by
    have h1 := law_sin B A C
    rw [e3, ha3, hb3, dist_comm C B, d1] at h1
    exact mul_left_cancel₀ hsa.ne' (by linarith)
  have s1 := dist_side (by linarith) (by linarith) (by linarith) habc hAB hAC ha3 hR hQ hRA hRB hQA hQC hD0.le d2 d3
  have s2 := dist_side (A := B) (B := C) (C := A) (R := P) (Q := R) (a := b) (b := c) (c := a) (by linarith)
    (by linarith) (by linarith) (by linarith) hBC hAB.symm (by rw [e3, hb3]) (by rw [perm4]; exact hP)
    (by rw [perm4]; exact hR) hPB hPC hRB hRA hD0.le d1 (by rw [dist_comm]; exact d2)
  have s3 := dist_side (A := C) (B := A) (C := B) (R := Q) (Q := P) (a := c) (b := a) (c := b) (by linarith)
    (by linarith) (by linarith) (by linarith) hAC.symm hBC.symm hc3 (by rw [perm1]; exact hQ)
    (by rw [perm1]; exact hP) hQC hQA hPC hPB hD0.le (by rw [dist_comm]; exact d3) (by rw [dist_comm]; exact d1)
  have hsa' := sin_pos_of_pos_of_lt_pi (x := a) (by linarith) (by linarith)
  have hsb' := sin_pos_of_pos_of_lt_pi (x := b) (by linarith) (by linarith)
  have hsc' := sin_pos_of_pos_of_lt_pi (x := c) (by linarith) (by linarith)
  refine ⟨?_, ?_, ?_⟩
  · rw [dist_comm P Q, dist_comm Q R, s1, s3]; ring
  · rw [dist_comm Q R, dist_comm R P, s1, s2]; ring
  · rw [dist_comm P Q, s3]; positivity

/-! ### The points exist -/

theorem angle_eq_of_inner {x y : V} {θ : ℝ} (hx : x ≠ 0) (hy : y ≠ 0) (h0 : 0 ≤ θ) (h1 : θ ≤ π)
    (h : ⟪x, y⟫ = ‖x‖ * ‖y‖ * cos θ) : vangle x y = θ := by
  have hx' := norm_pos_iff.2 hx
  have hy' := norm_pos_iff.2 hy
  rw [InnerProductGeometry.angle, h, mul_div_cancel_left₀ _ (by positivity), arccos_cos h0 h1]

/-- The assumptions of `morley` can be satisfied: in every triangle the trisectors next to the side `BC` meet in a point
of the triangle. (Apply it to the three sides.) -/
theorem exists_trisector_point {A B C : V} (h : ¬ Collinear ℝ {A, B, C}) :
    ∃ P ∈ convexHull ℝ {A, B, C}, ∠ P B C = ∠ A B C / 3 ∧ ∠ P C B = ∠ A C B / 3 := by
  have hpi := pi_pos
  have hAB : A ≠ B := ne₁₂_of_not_collinear h
  have hAC : A ≠ C := ne₁₃_of_not_collinear h
  have hBC : B ≠ C := ne₂₃_of_not_collinear h
  have hsum := angle_add_angle_add_angle_eq_pi C hAB.symm
  have e1 : ∠ C A B = ∠ B A C := EuclideanGeometry.angle_comm _ _ _
  have e2 : ∠ B C A = ∠ A C B := EuclideanGeometry.angle_comm _ _ _
  have pos : ∀ {X Y Z : V}, ¬ Collinear ℝ {X, Y, Z} → 0 < ∠ X Y Z := fun hXYZ =>
    (EuclideanGeometry.angle_nonneg _ _ _).lt_of_ne' fun h0 => hXYZ (collinear_of_angle_eq_zero h0)
  have perm2 : ({B, A, C} : Set V) = {A, B, C} := by ext x; simp only [Set.mem_insert_iff, Set.mem_singleton_iff]; tauto
  have perm3 : ({A, C, B} : Set V) = {A, B, C} := by ext x; simp only [Set.mem_insert_iff, Set.mem_singleton_iff]; tauto
  have hA0 : 0 < ∠ B A C := pos (by rw [perm2]; exact h)
  have hB0 : 0 < ∠ A B C := pos h
  have hC0 : 0 < ∠ A C B := pos (by rw [perm3]; exact h)
  obtain ⟨b, hb⟩ : ∃ b, b = ∠ A B C / 3 := ⟨_, rfl⟩
  obtain ⟨c, hc⟩ : ∃ c, c = ∠ A C B / 3 := ⟨_, rfl⟩
  have hb3 : ∠ A B C = 3 * b := by linarith
  have hc3 : ∠ A C B = 3 * c := by linarith
  have ha3 : ∠ C A B = π - (3 * b + 3 * c) := by linarith
  have hb0 : 0 < b := by linarith
  have hc0 : 0 < c := by linarith
  have hbc : 3 * b + 3 * c < π := by linarith
  rw [← hb, ← hc]
  have law := law_sin C A B
  rw [ha3, e2, hc3, sin_pi_sub, dist_comm A B, dist_eq_norm', dist_eq_norm'] at law
  have hL : 0 < ‖C - B‖ := norm_pos_iff.2 (sub_ne_zero.2 hBC.symm)
  have hM : 0 < ‖A - B‖ := norm_pos_iff.2 (sub_ne_zero.2 hAB)
  have hpq : ⟪C - B, A - B⟫ = ‖C - B‖ * ‖A - B‖ * cos (3 * b) := by
    rw [inner_eq, InnerProductGeometry.angle_comm]
    have : vangle (A - B) (C - B) = 3 * b := hb3
    rw [this]
  have hA' : A = B + (A - B) := by abel
  have hC' : C = B + (C - B) := by abel
  generalize hp : C - B = p at *
  generalize hq : A - B = q at *
  have hsb : 0 < sin b := sin_pos_of_pos_of_lt_pi hb0 (by linarith)
  have hsc : 0 < sin c := sin_pos_of_pos_of_lt_pi hc0 (by linarith)
  have hs2b : 0 < sin (2 * b) := sin_pos_of_pos_of_lt_pi (by linarith) (by linarith)
  have hs2c : 0 < sin (2 * c) := sin_pos_of_pos_of_lt_pi (by linarith) (by linarith)
  have hs3b : 0 < sin (3 * b) := sin_pos_of_pos_of_lt_pi (by linarith) (by linarith)
  have hs3c : 0 < sin (3 * c) := sin_pos_of_pos_of_lt_pi (by linarith) (by linarith)
  have hsbc : 0 < sin (b + c) := sin_pos_of_pos_of_lt_pi (by linarith) (by linarith)
  -- distances from `B` and `C`
  obtain ⟨ρ, hρ⟩ : ∃ ρ, ρ = ‖p‖ * sin c / sin (b + c) := ⟨_, rfl⟩
  obtain ⟨σ, hσ⟩ : ∃ σ, σ = ‖p‖ * sin b / sin (b + c) := ⟨_, rfl⟩
  have hρ' : ρ * sin (b + c) = ‖p‖ * sin c := by rw [hρ]; field_simp
  have hσ' : σ * sin (b + c) = ‖p‖ * sin b := by rw [hσ]; field_simp
  have hρ0 : 0 < ρ := by rw [hρ]; positivity
  have hσ0 : 0 < σ := by rw [hσ]; positivity
  obtain ⟨s, hs⟩ : ∃ s, s = ρ * sin (2 * b) / (‖p‖ * sin (3 * b)) := ⟨_, rfl⟩
  obtain ⟨t, ht⟩ : ∃ t, t = ρ * sin b / (‖q‖ * sin (3 * b)) := ⟨_, rfl⟩
  have hs' : s * ‖p‖ * sin (3 * b) = ρ * sin (2 * b) := by 
    have h3 := hs3b.ne'; have h4 := hL.ne'
    rw [hs]; generalize sin (3 * b) = S at h3 ⊢; field_simp
  have ht' : t * ‖q‖ * sin (3 * b) = ρ * sin b := by 
    have h3 := hs3b.ne'; have h4 := hM.ne'
    rw [ht]; generalize sin (3 * b) = S at h3 ⊢; field_simp
  have hs0 : 0 ≤ s := by rw [hs]; positivity
  have ht0 : 0 ≤ t := by rw [ht]; positivity
  obtain ⟨w, hw⟩ : ∃ w, w = s • p + t • q := ⟨_, rfl⟩
  have i1 : sin (2 * b) + sin b * cos (3 * b) = sin (3 * b) * cos b := by
    rw [show sin (2 * b) = sin (3 * b - b) by ring_nf, sin_sub]; ring
  have hwp : ⟪w, p⟫ = ρ * ‖p‖ * cos b := by
    have h1 : ⟪w, p⟫ = ‖p‖ * (s * ‖p‖ + t * ‖q‖ * cos (3 * b)) := by
      rw [hw, inner_add_left, real_inner_smul_left, real_inner_smul_left, real_inner_self_eq_norm_sq,
        real_inner_comm p q, hpq]
      ring
    rw [h1]
    refine mul_left_cancel₀ hs3b.ne' ?_
    linear_combination ‖p‖ * hs' + ‖p‖ * cos (3 * b) * ht' + ‖p‖ * ρ * i1
  have hww : ‖w‖ ^ 2 = ρ ^ 2 := by
    have h1 : ‖w‖ ^ 2 = (s * ‖p‖) ^ 2 + (t * ‖q‖) ^ 2 + 2 * (s * ‖p‖) * (t * ‖q‖) * cos (3 * b) := by
      rw [← real_inner_self_eq_norm_sq, hw, inner_add_left, inner_add_right, inner_add_right]
      simp only [real_inner_smul_left, real_inner_smul_right, real_inner_comm p q, real_inner_self_eq_norm_sq, hpq,
        norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]
      ring
    have h2 := sin_sq_identity (x := 2 * b) (y := b) (a := π - 3 * b) (by ring)
    rw [cos_pi_sub, sin_pi_sub] at h2
    rw [h1]
    refine mul_left_cancel₀ (pow_ne_zero 2 hs3b.ne') ?_
    calc sin (3 * b) ^ 2 * ((s * ‖p‖) ^ 2 + (t * ‖q‖) ^ 2 + 2 * (s * ‖p‖) * (t * ‖q‖) * cos (3 * b))
        = (s * ‖p‖ * sin (3 * b)) ^ 2 + (t * ‖q‖ * sin (3 * b)) ^ 2 +
          2 * (s * ‖p‖ * sin (3 * b)) * (t * ‖q‖ * sin (3 * b)) * cos (3 * b) := by ring
      _ = ρ ^ 2 * (sin (2 * b) ^ 2 + sin b ^ 2 - 2 * sin (2 * b) * sin b * -cos (3 * b)) := by rw [hs', ht']; ring
      _ = sin (3 * b) ^ 2 * ρ ^ 2 := by rw [h2]; ring
  have hwn : ‖w‖ = ρ := (sq_eq_sq₀ (norm_nonneg _) hρ0.le).1 hww
  have hvn : ‖w - p‖ = σ := by
    refine (sq_eq_sq₀ (norm_nonneg _) hσ0.le).1 ?_
    rw [norm_sub_sq_real, hwp, hwn]
    have h2 := sin_sq_identity (x := c) (y := π - (b + c)) (a := b) (by ring)
    rw [sin_pi_sub] at h2
    refine mul_left_cancel₀ (pow_ne_zero 2 hsbc.ne') ?_
    calc sin (b + c) ^ 2 * (ρ ^ 2 - 2 * (ρ * ‖p‖ * cos b) + ‖p‖ ^ 2)
        = (ρ * sin (b + c)) ^ 2 - 2 * (ρ * sin (b + c)) * ‖p‖ * sin (b + c) * cos b + ‖p‖ ^ 2 * sin (b + c) ^ 2 := by
          ring
      _ = ‖p‖ ^ 2 * (sin c ^ 2 + sin (b + c) ^ 2 - 2 * sin c * sin (b + c) * cos b) := by rw [hρ']; ring
      _ = (σ * sin (b + c)) ^ 2 := by rw [h2, hσ']; ring
      _ = sin (b + c) ^ 2 * σ ^ 2 := by ring
  have hp0 : p ≠ 0 := norm_pos_iff.1 hL
  refine ⟨B + w, ?_, ?_, ?_⟩
  · -- inside the triangle
    have hst : s + t ≤ 1 := by
      have j1 : sin (b + c) * sin (3 * b) - sin c * sin (2 * b) = sin b * sin (3 * b + c) := by
        rw [show 3 * b + c = 2 * b + (b + c) by ring, sin_add (2 * b), show 3 * b = 2 * b + b by ring, sin_add (2 * b) b]
        rw [show sin c = sin ((b + c) - b) by ring_nf, sin_sub]
        ring_nf
      have j2 : sin (3 * b + c) * sin (3 * c) - sin c * sin (3 * b + 3 * c) = sin (3 * b) * sin (2 * c) := by
        rw [show 3 * b + 3 * c = (3 * b + c) + 2 * c by ring, sin_add (3 * b + c) (2 * c),
          show 3 * c = c + 2 * c by ring, sin_add c (2 * c)]
        have : sin (3 * b) = sin (3 * b + c) * cos c - cos (3 * b + c) * sin c := by
          rw [← sin_sub]; ring_nf
        rw [this]; ring
      have k1 : s * (sin (b + c) * sin (3 * b)) = sin c * sin (2 * b) := by
        refine mul_left_cancel₀ hL.ne' ?_
        linear_combination sin (b + c) * hs' + sin (2 * b) * hρ'
      have k2 : t * (sin (b + c) * sin (3 * b) * sin (3 * c)) = sin b * sin c * sin (3 * b + 3 * c) := by
        refine mul_left_cancel₀ hM.ne' ?_
        linear_combination sin (b + c) * sin (3 * c) * ht' + sin b * sin (3 * c) * hρ' - sin b * sin c * law
      have k3 : (1 - (s + t)) * (sin (b + c) * sin (3 * b) * sin (3 * c)) = sin b * sin (3 * b) * sin (2 * c) := by
        linear_combination (-sin (3 * c)) * k1 - k2 + sin (3 * c) * j1 + sin b * j2
      have k4 : 0 < (1 - (s + t)) * (sin (b + c) * sin (3 * b) * sin (3 * c)) := by rw [k3]; positivity
      have := pos_of_mul_pos_left k4 (by positivity)
      linarith
    have h1 : B + w = (1 - s - t) • B + s • C + t • A := by rw [hw, hC', hA']; module
    have hconv := convex_convexHull ℝ ({A, B, C} : Set V)
    have mA : A ∈ convexHull ℝ ({A, B, C} : Set V) := subset_convexHull ℝ _ (by simp)
    have mB : B ∈ convexHull ℝ ({A, B, C} : Set V) := subset_convexHull ℝ _ (by simp)
    have mC : C ∈ convexHull ℝ ({A, B, C} : Set V) := subset_convexHull ℝ _ (by simp)
    have h2 := hconv.sum_mem (t := (Finset.univ : Finset (Fin 3))) (w := ![1 - s - t, s, t]) (z := ![B, C, A])
      (by intro i _; fin_cases i <;> simp <;> linarith) (by simp [Fin.sum_univ_three]; try ring)
      (by intro i _; fin_cases i <;> simp [mA, mB, mC])
    rw [h1]
    simpa [Fin.sum_univ_three] using h2
  · have h1 : ∠ (B + w) B C = vangle w p := by
      rw [EuclideanGeometry.angle, vsub_eq_sub, vsub_eq_sub, hp, add_sub_cancel_left]
    rw [h1]
    exact angle_eq_of_inner (norm_pos_iff.1 (by rw [hwn]; exact hρ0)) hp0 hb0.le (by linarith) (by rw [hwp, hwn])
  · have h1 : ∠ (B + w) C B = vangle (w - p) (-p) := by
      rw [EuclideanGeometry.angle, vsub_eq_sub, vsub_eq_sub]
      congr 1
      · rw [hC']; abel
      · rw [hC']; abel
    rw [h1]
    refine angle_eq_of_inner (norm_pos_iff.1 (by rw [hvn]; exact hσ0)) (neg_ne_zero.2 hp0) hc0.le (by linarith) ?_
    rw [inner_neg_right, inner_sub_left, hwp, real_inner_self_eq_norm_sq, norm_neg, hvn]
    have h2 : sin (b + c) = sin b * cos c + cos b * sin c := sin_add b c
    refine mul_left_cancel₀ hsbc.ne' ?_
    linear_combination (-‖p‖ * cos b) * hρ' - ‖p‖ * cos c * hσ' + ‖p‖ ^ 2 * h2

end Thousand.Morley
