import Mathlib.Geometry.Euclidean.Incenter.Touchpoint
import Mathlib.Geometry.Euclidean.Triangle
import Mathlib.Tactic

/-! # Bang's theorem on tetrahedra -/

open Real EuclideanGeometry Affine Affine.Simplex
open scoped RealInnerProductSpace

namespace Thousand.Algebra4Bang

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P] [NormedAddTorsor V P]

/-- The three angles around a point inside of a triangle have the sum `2 π`. -/
theorem angle_sum {a b c : V} (hb : b ≠ 0) {α β γ : ℝ} (hα : 0 < α) (hβ : 0 < β) (hγ : 0 < γ)
    (h : α • a + β • b + γ • c = 0) : InnerProductGeometry.angle a b + InnerProductGeometry.angle b c + InnerProductGeometry.angle a c = 2 * π := by
  have h1 : γ • c = -(α • a + β • b) := (neg_eq_of_add_eq_zero_right h).symm
  rw [← InnerProductGeometry.angle_smul_right_of_pos b c hγ, ← InnerProductGeometry.angle_smul_right_of_pos a c hγ, h1,
    InnerProductGeometry.angle_neg_right, InnerProductGeometry.angle_neg_right]
  have h2 := InnerProductGeometry.angle_eq_angle_add_add_angle_add (α • a) (y := β • b) (smul_ne_zero hβ.ne' hb)
  rw [InnerProductGeometry.angle_smul_left_of_pos _ _ hα, InnerProductGeometry.angle_smul_left_of_pos _ _ hα, InnerProductGeometry.angle_smul_left_of_pos _ _ hβ,
    InnerProductGeometry.angle_smul_right_of_pos _ _ hβ] at h2
  rw [h2]; ring

/-- Two triangles with a common side and with other sides of equal lengths have the same angle opposite to this side. -/
theorem angle_congr {p q s t : P} (h1 : dist p s = dist p t) (h2 : dist q s = dist q t) : ∠ p s q = ∠ p t q := by
  have h (s : P) : ⟪p -ᵥ s, q -ᵥ s⟫ = (dist p s * dist p s + dist q s * dist q s - dist p q * dist p q) / 2 := by
    rw [real_inner_eq_norm_mul_self_add_norm_mul_self_sub_norm_sub_mul_self_div_two, vsub_sub_vsub_cancel_right, dist_eq_norm_vsub V p s, dist_eq_norm_vsub V q s,
      dist_eq_norm_vsub V p q]
  rw [EuclideanGeometry.angle, EuclideanGeometry.angle, InnerProductGeometry.angle, InnerProductGeometry.angle, h, h,
    ← dist_eq_norm_vsub V p s, ← dist_eq_norm_vsub V q s, ← dist_eq_norm_vsub V p t, ← dist_eq_norm_vsub V q t, h1, h2]

variable (s : Affine.Simplex ℝ P 3)

/-- The tangents from a vertex to the inscribed sphere have equal lengths. -/
theorem dist_touchpoint {i j k : Fin 4} (hi : k ≠ i) (hj : k ≠ j) : dist (s.points k) (s.touchpoint ∅ i) = dist (s.points k) (s.touchpoint ∅ j) := by
  have h (i : Fin 4) (hi : k ≠ i) : dist (s.points k) (s.touchpoint ∅ i) ^ 2 = dist (s.points k) s.incenter ^ 2 - s.inradius ^ 2 := by
    have h1 := (s.isTangentAt_insphere_touchpoint i).inner_left_eq_zero_of_mem (x := s.points k)
      (subset_affineSpan ℝ _ (by rw [range_faceOpposite_points]; exact ⟨k, hi, rfl⟩))
    have h2 := s.dist_incenter i
    have h3 : s.points k -ᵥ s.incenter = (s.points k -ᵥ s.touchpoint ∅ i) + (s.touchpoint ∅ i -ᵥ s.incenter) := (vsub_add_vsub_cancel _ _ _).symm
    have h1' : ⟪s.points k -ᵥ s.touchpoint ∅ i, s.touchpoint ∅ i -ᵥ s.incenter⟫ = 0 := h1
    rw [← h2, dist_comm s.incenter, dist_eq_norm_vsub V _ s.incenter, dist_eq_norm_vsub V _ s.incenter, dist_eq_norm_vsub V, h3, norm_add_sq_real, h1']
    ring
  have h1 := (h i hi).trans (h j hj).symm
  exact (sq_eq_sq₀ dist_nonneg dist_nonneg).1 h1

/-- The triangles on both sides of an edge `j k` of the tetrahedron have the same angle at the points of contact. -/
theorem angle_edge {i j k l : Fin 4} (hij : i ≠ j) (hik : i ≠ k) (hlj : l ≠ j) (hlk : l ≠ k) :
    ∠ (s.points j) (s.touchpoint ∅ i) (s.points k) = ∠ (s.points j) (s.touchpoint ∅ l) (s.points k) :=
  angle_congr (dist_touchpoint s hij.symm hlj.symm) (dist_touchpoint s hik.symm hlk.symm)

theorem univ_eq {i j k l : Fin 4} (hij : i ≠ j) (hik : i ≠ k) (hil : i ≠ l) (hjk : j ≠ k) (hjl : j ≠ l) (hkl : k ≠ l) :
    (Finset.univ : Finset (Fin 4)) = {i, j, k, l} := by
  revert i j k l; decide

theorem angle_face {i j k l : Fin 4} (hij : i ≠ j) (hik : i ≠ k) (hil : i ≠ l) (hjk : j ≠ k) (hjl : j ≠ l) (hkl : k ≠ l) :
    ∠ (s.points j) (s.touchpoint ∅ i) (s.points k) + ∠ (s.points k) (s.touchpoint ∅ i) (s.points l) + ∠ (s.points j) (s.touchpoint ∅ i) (s.points l) = 2 * π := by
  have hT (j) : s.points j -ᵥ s.touchpoint ∅ i ≠ 0 := vsub_ne_zero.2 (s.excenterExists_empty.touchpoint_ne_point i j).symm
  refine angle_sum (hT k) (s.touchpointWeights_empty_pos hij) (s.touchpointWeights_empty_pos hik) (s.touchpointWeights_empty_pos hil) ?_
  have h1 := Finset.univ.affineCombination_eq_weightedVSubOfPoint_vadd_of_sum_eq_one (s.touchpointWeights ∅ i) s.points (s.sum_touchpointWeights ∅ i) (s.touchpoint ∅ i)
  rw [affineCombination_touchpointWeights] at h1
  replace h1 := congrArg (· -ᵥ s.touchpoint ∅ i) h1
  simp only [vsub_self, vadd_vsub] at h1
  rw [eq_comm, Finset.weightedVSubOfPoint_apply] at h1
  rw [univ_eq hij hik hil hjk hjl hkl, Finset.sum_insert (by simp [hij, hik, hil]), Finset.sum_insert (by simp [hjk, hjl]), Finset.sum_insert (by simp [hkl]), Finset.sum_singleton,
    touchpointWeights_eq_zero, zero_smul, zero_add] at h1
  rw [← h1]; abel

/-- Q7686760, **Bang's theorem** on tetrahedra: let the inscribed sphere of a tetrahedron touch the face opposite to the vertex `v i` at the point
`T i`. Then all four points of contact have the same three angles between the segments to the vertices of their faces: for different `i, j, k, l` the angle
`v j, T i, v k` is equal to the angles `v j, T l, v k` (on the other face at the edge), `v i, T j, v l` and `v i, T k, v l` (at the opposite edge). In
particular the twelve triangles between the points of contact and the edges are congruent in pairs: the two triangles at an edge have the same sides. -/
theorem bang (s : Affine.Simplex ℝ P 3) {i j k l : Fin 4} (hij : i ≠ j) (hik : i ≠ k) (hil : i ≠ l) (hjk : j ≠ k) (hjl : j ≠ l) (hkl : k ≠ l) :
    ∠ (s.points j) (s.touchpoint ∅ i) (s.points k) = ∠ (s.points j) (s.touchpoint ∅ l) (s.points k) ∧
    ∠ (s.points j) (s.touchpoint ∅ i) (s.points k) = ∠ (s.points i) (s.touchpoint ∅ j) (s.points l) ∧
    ∠ (s.points j) (s.touchpoint ∅ i) (s.points k) = ∠ (s.points i) (s.touchpoint ∅ k) (s.points l) ∧
    dist (s.points j) (s.touchpoint ∅ i) = dist (s.points j) (s.touchpoint ∅ l) ∧ dist (s.points k) (s.touchpoint ∅ i) = dist (s.points k) (s.touchpoint ∅ l) := by
  have e1 := angle_face s hij hik hil hjk hjl hkl
  have e2 := angle_face s hij.symm hjk hjl hik hil hkl
  have e3 := angle_face s hik.symm hjk.symm hkl hij hil hjl
  have e4 := angle_face s hil.symm hjl.symm hkl.symm hij hik hjk
  have f1 := angle_edge s (i := i) (l := l) hij hik hjl.symm hkl.symm
  have f2 := angle_edge s (i := i) (l := j) (j := k) (k := l) hik hil hjk hjl
  have f3 := angle_edge s (i := i) (l := k) (j := j) (k := l) hij hil hjk.symm hkl
  have f4 := angle_edge s (i := j) (l := l) (j := i) (k := k) hij.symm hjk hil.symm hkl.symm
  have f5 := angle_edge s (i := j) (l := k) (j := i) (k := l) hij.symm hjl hik.symm hkl
  have f6 := angle_edge s (i := k) (l := l) (j := i) (k := j) hik.symm hjk.symm hil.symm hjl.symm
  exact ⟨f1, by linarith, by linarith, dist_touchpoint s hij.symm hjl, dist_touchpoint s hik.symm hkl⟩

end Thousand.Algebra4Bang
