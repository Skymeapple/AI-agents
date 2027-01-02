import Thousand.Geometry2Thebault
import Mathlib.Geometry.Euclidean.Incenter.Touchpoint
import Mathlib.Geometry.Euclidean.Volume.Triangle
import Mathlib.Tactic

/-! # Conway's circle, de Gua's theorem and the Finsler–Hadwiger theorem -/

namespace Thousand.ShortGeometry

open Affine EuclideanGeometry Affine.Simplex RealInnerProductSpace

section Conway

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P] [NormedAddTorsor V P]

/-- For a triangle with the vertices `i, j, k`: the point on the line through the vertices `j` and `i`, beyond `i`, whose distance
from the vertex `i` is the length of the side opposite to `i`. -/
noncomputable def conwayPoint (t : Triangle ℝ P) (i j k : Fin 3) : P :=
  (dist (t.points j) (t.points k) / dist (t.points i) (t.points j)) • (t.points i -ᵥ t.points j) +ᵥ t.points i

/-- The point `conwayPoint t i j k` is where the description says: beyond `i` on the line, at the right distance. -/
theorem conwayPoint_spec (t : Triangle ℝ P) {i j k : Fin 3} (hij : i ≠ j) (hjk : j ≠ k) :
    Sbtw ℝ (t.points j) (t.points i) (conwayPoint t i j k) ∧
      dist (t.points i) (conwayPoint t i j k) = dist (t.points j) (t.points k) := by
  have h1 : t.points i ≠ t.points j := t.independent.injective.ne hij
  have h2 : t.points j ≠ t.points k := t.independent.injective.ne hjk
  have h3 := dist_pos.2 h1
  have h4 := dist_pos.2 h2
  have hd : dist (t.points i) (conwayPoint t i j k) = dist (t.points j) (t.points k) := by
    rw [conwayPoint, dist_comm, dist_vadd_left, norm_smul, ← dist_eq_norm_vsub, Real.norm_of_nonneg (by positivity)]
    field_simp
  refine ⟨⟨?_, h1, ?_⟩, hd⟩
  · rw [wbtw_iff_sameRay_vsub, conwayPoint, vadd_vsub]
    exact SameRay.sameRay_nonneg_smul_right _ (by positivity)
  · intro h; rw [← h, dist_self] at hd; exact h4.ne hd

/-- Q96375449, **Conway circle theorem**: extend the two sides of a triangle at each vertex beyond the vertex by the length of the
side opposite to that vertex. The six end points lie on one circle; its centre is the incentre and its radius is
`√(r ^ 2 + s ^ 2)` with the inradius `r` and half the perimeter `s`. -/
theorem conway (t : Triangle ℝ P) {i j k : Fin 3} (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) :
    conwayPoint t i j k ∈ (⟨t.incenter, √(t.inradius ^ 2 +
      ((dist (t.points 0) (t.points 1) + dist (t.points 1) (t.points 2) + dist (t.points 2) (t.points 0)) / 2) ^ 2)⟩ : Sphere P) := by
  obtain ⟨h1, h2⟩ := conwayPoint_spec t hij hjk
  have mem : ∀ {a b c : Fin 3}, a ≠ b → a ≠ c → b ≠ c → t.points a ∈ affineSpan ℝ (Set.range (t.faceOpposite c).points) :=
    fun _ hac _ => (t.points_mem_affineSpan_faceOpposite).2 hac
  have tl : ∀ {a b c : Fin 3}, a ≠ b → a ≠ c → b ≠ c → dist (t.points a) (t.touchpoint ∅ b) = dist (t.points a) (t.touchpoint ∅ c) :=
    fun hab hac hbc => (t.isTangentAt_insphere_touchpoint _).dist_eq_of_mem_of_mem (t.isTangentAt_insphere_touchpoint _)
      (mem hac hab hbc.symm) (mem hab hac hbc)
  have add : ∀ {a b c : Fin 3}, a ≠ b → a ≠ c → b ≠ c →
      dist (t.points a) (t.touchpoint ∅ b) + dist (t.touchpoint ∅ b) (t.points c) = dist (t.points a) (t.points c) :=
    fun hab hac hbc => (t.sbtw_touchpoint_empty hab hac hbc).wbtw.dist_add_dist
  have e1 := add hik hij hjk.symm
  have e2 := add hij hik hjk
  have e3 := add hij.symm hjk hik
  have f1 := tl hij hik hjk
  have f2 := tl hij.symm hjk hik
  have f3 := tl hik.symm hjk.symm hij
  rw [dist_comm (t.touchpoint ∅ k)] at e1
  rw [dist_comm (t.touchpoint ∅ j)] at e2
  rw [dist_comm (t.touchpoint ∅ i)] at e3
  have hF := t.sbtw_touchpoint_empty hjk hij.symm hik.symm
  have h3 : Wbtw ℝ (t.touchpoint ∅ k) (t.points i) (conwayPoint t i j k) := h1.wbtw.trans_left_right hF.wbtw
  have h4 := h3.dist_add_dist
  have hl : conwayPoint t i j k ∈ affineSpan ℝ (Set.range (t.faceOpposite k).points) := by
    rw [conwayPoint]
    exact AffineSubspace.vadd_mem_of_mem_direction (Submodule.smul_mem _ _
      (AffineSubspace.vsub_mem_direction (mem hij hik hjk) (mem hij.symm hjk hik))) (mem hij hik hjk)
  have h5 := (t.isTangentAt_insphere_touchpoint k).dist_sq_eq_of_mem hl
  have hs : dist (conwayPoint t i j k) (t.touchpoint ∅ k) =
      (dist (t.points 0) (t.points 1) + dist (t.points 1) (t.points 2) + dist (t.points 2) (t.points 0)) / 2 := by
    have : dist (t.points 0) (t.points 1) + dist (t.points 1) (t.points 2) + dist (t.points 2) (t.points 0) =
        dist (t.points i) (t.points j) + dist (t.points j) (t.points k) + dist (t.points i) (t.points k) := by
      have c := fun a b => dist_comm (t.points a) (t.points b)
      fin_cases i <;> fin_cases j <;> simp at hij <;> fin_cases k <;> simp at hik hjk <;>
        simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, c 1 0, c 2 0, c 2 1] <;> ring
    rw [this, dist_comm, ← h4, h2, dist_comm]
    linarith
  rw [hs] at h5
  rw [mem_sphere, ← Real.sqrt_sq (dist_nonneg (x := conwayPoint t i j k))]
  exact congrArg Real.sqrt h5

end Conway

section DeGua

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P] [NormedAddTorsor V P]

/-- Sixteen times the squared area of a triangle in terms of its sides (Heron). -/
noncomputable def heron (a b c : P) : ℝ :=
  2 * dist a b ^ 2 * dist a c ^ 2 + 2 * dist a b ^ 2 * dist b c ^ 2 + 2 * dist a c ^ 2 * dist b c ^ 2 -
    (dist a b ^ 2) ^ 2 - (dist a c ^ 2) ^ 2 - (dist b c ^ 2) ^ 2

theorem volume_sq (t : Triangle ℝ P) : 16 * t.volume ^ 2 = heron (t.points 0) (t.points 1) (t.points 2) := by
  rw [t.volume_sq_eq_mul_sub_mul_sub_mul_sub (i₁ := 0) (i₂ := 1) (i₃ := 2) (by decide) (by decide) (by decide), heron]
  ring

theorem dist_sq_perp {a b o : P} (h : ⟪a -ᵥ o, b -ᵥ o⟫ = 0) : dist a b ^ 2 = dist a o ^ 2 + dist b o ^ 2 := by
  rw [dist_eq_norm_vsub V a b, ← vsub_sub_vsub_cancel_right a b o, @norm_sub_sq ℝ, h, dist_eq_norm_vsub V a o, dist_eq_norm_vsub V b o]
  simp

/-- Q1202608, **De Gua's theorem**: if a tetrahedron has a right-angled corner at the vertex `0` (the three edges from it are
pairwise perpendicular), then the square of the area of the face opposite to this vertex is the sum of the squares of the areas
of the other three faces. -/
theorem de_gua (T : Simplex ℝ P 3)
    (h : ∀ i j : Fin 3, i ≠ j → ⟪T.points i.succ -ᵥ T.points 0, T.points j.succ -ᵥ T.points 0⟫ = 0) :
    (T.faceOpposite 0).volume ^ 2 = ∑ i : Fin 3, (T.faceOpposite i.succ).volume ^ 2 := by
  have h12 := dist_sq_perp (h 0 1 (by decide))
  have h13 := dist_sq_perp (h 0 2 (by decide))
  have h23 := dist_sq_perp (h 1 2 (by decide))
  have v0 : 16 * (T.faceOpposite 0).volume ^ 2 = heron (T.points 1) (T.points 2) (T.points 3) := by
    refine (volume_sq (T.faceOpposite 0)).trans ?_; simp only [faceOpposite_point_eq_point_succAbove]; rfl
  have v1 : 16 * (T.faceOpposite 1).volume ^ 2 = heron (T.points 0) (T.points 2) (T.points 3) := by
    refine (volume_sq (T.faceOpposite 1)).trans ?_; simp only [faceOpposite_point_eq_point_succAbove]; rfl
  have v2 : 16 * (T.faceOpposite 2).volume ^ 2 = heron (T.points 0) (T.points 1) (T.points 3) := by
    refine (volume_sq (T.faceOpposite 2)).trans ?_; simp only [faceOpposite_point_eq_point_succAbove]; rfl
  have v3 : 16 * (T.faceOpposite 3).volume ^ 2 = heron (T.points 0) (T.points 1) (T.points 2) := by
    refine (volume_sq (T.faceOpposite 3)).trans ?_; simp only [faceOpposite_point_eq_point_succAbove]; rfl
  rw [Fin.sum_univ_three]
  unfold heron at v0 v1 v2 v3
  simp only [Fin.succ_zero_eq_one, Fin.succ_one_eq_two, Fin.reduceSucc] at h12 h13 h23 ⊢
  rw [h12, h13, h23] at v0
  rw [h23, dist_comm (T.points 0), dist_comm (T.points 0)] at v1
  rw [h13, dist_comm (T.points 0), dist_comm (T.points 0)] at v2
  rw [h12, dist_comm (T.points 0), dist_comm (T.points 0)] at v3
  linear_combination (v0 - v1 - v2 - v3) / 16

end DeGua

section FinslerHadwiger

open Complex Thousand.GeometryErected

/-- Q15895894, **Finsler–Hadwiger theorem**: let `a b c d` and `a b' c' d'` be two squares in the plane that share the vertex `a` and
have the same orientation, and are not the same square. Then the midpoint of `b' d`, the centre of the first square, the midpoint
of `d' b` and the centre of the second square are the vertices of a square. -/
theorem finsler_hadwiger {a b c d b' c' d' : ℂ} (h : IsSquare a b c d) (h' : IsSquare a b' c' d')
    (ho : 0 < orient a b c * orient a b' c') (hne : b ≠ b') :
    IsSquare (midpoint ℝ b' d) (midpoint ℝ a c) (midpoint ℝ d' b) (midpoint ℝ a c') := by
  have m : ∀ X Y : ℂ, midpoint ℝ X Y = (X + Y) / 2 := fun X Y => by
    rw [midpoint_eq_smul_add, Complex.real_smul]; push_cast; simp; ring
  have p1 := congrArg Complex.re h.parallel
  have p2 := congrArg Complex.im h.parallel
  have p1' := congrArg Complex.re h'.parallel
  have p2' := congrArg Complex.im h'.parallel
  simp only [sub_re, sub_im] at p1 p2 p1' p2'
  have main : ((c.re = b.re - (b.im - a.im) ∧ c.im = b.im + (b.re - a.re)) ∧
      (c'.re = b'.re - (b'.im - a.im) ∧ c'.im = b'.im + (b'.re - a.re))) ∨
      ((c.re = b.re + (b.im - a.im) ∧ c.im = b.im - (b.re - a.re)) ∧
      (c'.re = b'.re + (b'.im - a.im) ∧ c'.im = b'.im - (b'.re - a.re))) := by
    have pos : ∀ x y z w : ℂ, x ≠ y → 0 < (y.re - x.re) ^ 2 + (y.im - x.im) ^ 2 := by
      intro x y _ _ hxy
      have := dist_sq y x; rw [← this]; exact pow_pos (dist_pos.2 hxy.symm) 2
    have q := pos a b 0 0 h.ne
    have q' := pos a b' 0 0 h'.ne
    rcases Thebault.IsSquare.turn h with t | t <;> rcases Thebault.IsSquare.turn h' with t' | t'
    · exact .inl ⟨t, t'⟩
    · exfalso
      have e1 : orient a b c = (b.re - a.re) ^ 2 + (b.im - a.im) ^ 2 := by
        simp only [orient, sub_re, sub_im, t.1, t.2]; ring
      have e2 : orient a b' c' = -((b'.re - a.re) ^ 2 + (b'.im - a.im) ^ 2) := by
        simp only [orient, sub_re, sub_im, t'.1, t'.2]; ring
      rw [e1, e2] at ho; nlinarith [mul_pos q q']
    · exfalso
      have e1 : orient a b c = -((b.re - a.re) ^ 2 + (b.im - a.im) ^ 2) := by
        simp only [orient, sub_re, sub_im, t.1, t.2]; ring
      have e2 : orient a b' c' = ((b'.re - a.re) ^ 2 + (b'.im - a.im) ^ 2) := by
        simp only [orient, sub_re, sub_im, t'.1, t'.2]; ring
      rw [e1, e2] at ho; nlinarith [mul_pos q q']
    · exact .inr ⟨t, t'⟩
  have hpar := h.parallel
  have hpar' := h'.parallel
  obtain ⟨d1, d2, d3, d4⟩ : d.re = c.re - (b.re - a.re) ∧ d.im = c.im - (b.im - a.im) ∧
    d'.re = c'.re - (b'.re - a.re) ∧ d'.im = c'.im - (b'.im - a.im) := ⟨by linarith, by linarith, by linarith, by linarith⟩
  simp only [m]
  rcases main with ⟨⟨t1, t2⟩, t3, t4⟩ | ⟨⟨t1, t2⟩, t3, t4⟩
  all_goals
    refine ⟨by linear_combination (-hpar - hpar') / 2, ?_, ?_, ?_, ?_, ?_⟩
    iterate 3
      rw [dist_eq_iff]
      simp only [add_re, add_im, Complex.div_ofNat_re, Complex.div_ofNat_im, d1, d2, d3, d4, t1, t2, t3, t4]; ring
    · simp only [dot, sub_re, sub_im, add_re, add_im, Complex.div_ofNat_re, Complex.div_ofNat_im, d1, d2, d3, d4, t1, t2, t3, t4]
      ring
    · rw [Ne, Complex.ext_iff]
      simp only [add_re, add_im, Complex.div_ofNat_re, Complex.div_ofNat_im]
      rintro ⟨g1, g2⟩
      exact hne (Complex.ext (by linarith) (by linarith))

end FinslerHadwiger

end Thousand.ShortGeometry
