import Mathlib.Geometry.Euclidean.NinePointCircle
import Mathlib.Geometry.Euclidean.Incenter.Basic
import Mathlib.Geometry.Euclidean.Volume.Triangle
import Mathlib.Geometry.Euclidean.Sphere.Tangent
import Mathlib.Tactic

/-! # Distances from the centres of a triangle: Euler's theorem and Feuerbach's theorem -/

namespace Thousand.TriangleCentres

open Affine EuclideanGeometry Affine.Simplex

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P] [NormedAddTorsor V P]

/-- `4 S R = a b c`. -/
theorem volume_mul_circumradius (t : Triangle ℝ P) :
    4 * t.volume * t.circumradius =
      dist (t.points 0) (t.points 1) * dist (t.points 0) (t.points 2) * dist (t.points 1) (t.points 2) := by
  have h1 := t.volume_eq_mul_sin (i₁ := 0) (i₂ := 1) (i₃ := 2) (by decide) (by decide) (by decide)
  have h2 := Triangle.dist_div_sin_angle_eq_two_mul_circumradius t (i₁ := 0) (i₂ := 1) (i₃ := 2)
    (by decide) (by decide) (by decide)
  have h3 : Real.sin (∠ (t.points 0) (t.points 1) (t.points 2)) ≠ 0 := by
    intro h; rw [h, mul_zero] at h1; exact t.volume_pos.ne' h1
  rw [div_eq_iff h3] at h2
  rw [h1]; linear_combination
    (-(dist (t.points 0) (t.points 1) * dist (t.points 1) (t.points 2))) * h2

/-- The side opposite to the vertex `i`. -/
noncomputable def side (t : Triangle ℝ P) : Fin 3 → ℝ :=
  ![dist (t.points 1) (t.points 2), dist (t.points 0) (t.points 2), dist (t.points 0) (t.points 1)]

theorem height_mul_side (t : Triangle ℝ P) (i : Fin 3) : t.height i * side t i = 2 * t.volume := by
  fin_cases i
  · rw [t.volume_eq_height_mul (i₁ := 0) (i₂ := 1) (i₃ := 2) (by decide) (by decide) (by decide)]
    simp [side]; ring
  · rw [t.volume_eq_height_mul (i₁ := 1) (i₂ := 0) (i₃ := 2) (by decide) (by decide) (by decide)]
    simp [side]; ring
  · rw [t.volume_eq_height_mul (i₁ := 2) (i₂ := 0) (i₃ := 1) (by decide) (by decide) (by decide)]
    simp [side]; ring

/-- The signed sides for a choice of signs. -/
noncomputable def sgnSide (t : Triangle ℝ P) (σ : Finset (Fin 3)) (i : Fin 3) : ℝ :=
  (if i ∈ σ then -1 else 1) * side t i

theorem weightsUnnorm_eq (t : Triangle ℝ P) (σ : Finset (Fin 3)) (i : Fin 3) :
    t.excenterWeightsUnnorm σ i = sgnSide t σ i / (2 * t.volume) := by
  rw [← height_mul_side t i, excenterWeightsUnnorm, sgnSide]
  have h1 := (t.height_pos i).ne'
  have h2 : side t i ≠ 0 := by
    intro h; have := height_mul_side t i; rw [h, mul_zero] at this; linarith [t.volume_pos]
  field_simp

theorem sum_sgnSide_ne (t : Triangle ℝ P) (σ : Finset (Fin 3)) : ∑ i, sgnSide t σ i ≠ 0 := by
  have h := Triangle.excenterExists t σ
  rw [ExcenterExists] at h
  simp only [weightsUnnorm_eq, ← Finset.sum_div] at h
  exact fun h0 => h (by rw [h0, zero_div])

theorem weights_eq (t : Triangle ℝ P) (σ : Finset (Fin 3)) (i : Fin 3) :
    t.excenterWeights σ i = sgnSide t σ i / ∑ j, sgnSide t σ j := by
  have h1 := t.volume_pos.ne'
  have h2 := sum_sgnSide_ne t σ
  rw [excenterWeights, Pi.smul_apply, smul_eq_mul]
  simp only [weightsUnnorm_eq, ← Finset.sum_div]
  field_simp

theorem exradius_eq (t : Triangle ℝ P) (σ : Finset (Fin 3)) :
    t.exradius σ = 2 * t.volume / |∑ j, sgnSide t σ j| := by
  rw [exradius_eq_abs_inv_sum]
  simp only [weightsUnnorm_eq, ← Finset.sum_div]
  rw [inv_div, abs_div, abs_of_pos (by linarith [t.volume_pos])]

/-- The incentre is `(a A + b B + c C) / (a + b + c)`; the other centres have one or more signs changed. -/
theorem excenter_vsub (t : Triangle ℝ P) (σ : Finset (Fin 3)) (q : P) :
    t.excenter σ -ᵥ q = ∑ i, (sgnSide t σ i / ∑ j, sgnSide t σ j) • (t.points i -ᵥ q) := by
  rw [excenter_eq_affineCombination, ← Finset.sum_smul_vsub_const_eq_affineCombination_vsub _ _ _ _
    (Triangle.excenterExists t σ).sum_excenterWeights_eq_one]
  simp only [weights_eq]

/-- The squared distance from a centre to a point. -/
theorem dist_excenter_sq (t : Triangle ℝ P) (σ : Finset (Fin 3)) (q : P) (s a b c : ℝ)
    (ha : sgnSide t σ 0 = a) (hb : sgnSide t σ 1 = b) (hc : sgnSide t σ 2 = c) (hs : a + b + c = s) :
    s * dist (t.excenter σ) q ^ 2 = a * dist (t.points 0) q ^ 2 + b * dist (t.points 1) q ^ 2 +
      c * dist (t.points 2) q ^ 2 - a * b * c := by
  have h1 : ∑ j, sgnSide t σ j = s := by rw [Fin.sum_univ_three, ha, hb, hc, hs]
  have h0 : s ≠ 0 := h1 ▸ sum_sgnSide_ne t σ
  have hsq : ∀ i, sgnSide t σ i ^ 2 = side t i ^ 2 := by
    intro i; rw [sgnSide]; split_ifs <;> ring
  have e0 : a ^ 2 = dist (t.points 1) (t.points 2) ^ 2 := by rw [← ha, hsq]; simp [side]
  have e1 : b ^ 2 = dist (t.points 0) (t.points 2) ^ 2 := by rw [← hb, hsq]; simp [side]
  have e2 : c ^ 2 = dist (t.points 0) (t.points 1) ^ 2 := by rw [← hc, hsq]; simp [side]
  rw [excenter_eq_affineCombination, dist_affineCombination_const_sq _ _
    (Triangle.excenterExists t σ).sum_excenterWeights_eq_one]
  simp only [weights_eq, h1]
  have hF : ∀ f : Fin (2 + 1) → ℝ, ∑ i, f i = f 0 + f 1 + f 2 := Fin.sum_univ_three
  simp only [hF, ha, hb, hc, dist_self, dist_comm (t.points 1) (t.points 0),
    dist_comm (t.points 2) (t.points 0), dist_comm (t.points 2) (t.points 1), ← e0, ← e1, ← e2]
  field_simp
  rw [← hs]; ring

theorem heron (t : Triangle ℝ P) : 16 * t.volume ^ 2 =
    (side t 0 + side t 1 + side t 2) * (side t 1 + side t 2 - side t 0) * (side t 0 + side t 2 - side t 1) *
      (side t 0 + side t 1 - side t 2) := by
  rw [t.volume_sq_eq_mul_sub_mul_sub_mul_sub (i₁ := 0) (i₂ := 1) (i₃ := 2) (by decide) (by decide) (by decide)]
  simp only [side, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
  ring

theorem side_pos (t : Triangle ℝ P) (i : Fin 3) : 0 < side t i := by
  have h1 := height_mul_side t i
  have h2 := t.height_pos i
  have h3 := t.volume_pos
  by_contra h
  nlinarith

theorem side_lt (t : Triangle ℝ P) : side t 0 < side t 1 + side t 2 ∧ side t 1 < side t 0 + side t 2 ∧
    side t 2 < side t 0 + side t 1 := by
  have key : ∀ x y z : ℝ, 0 < x + y → 0 < x + z → 0 < x * y * z → 0 < x := by
    intro x y z h1 h2 h3
    by_contra h
    have hy : 0 < y := by linarith
    have hz : 0 < z := by linarith
    nlinarith [mul_pos hy hz]
  have h0 := side_pos t 0
  have h1 := side_pos t 1
  have h2 := side_pos t 2
  have hh := heron t
  have hp : 0 < (side t 1 + side t 2 - side t 0) * (side t 0 + side t 2 - side t 1) *
      (side t 0 + side t 1 - side t 2) := by
    have : 0 < 16 * t.volume ^ 2 := by have := t.volume_pos; positivity
    rw [hh, mul_assoc, mul_assoc, ← mul_assoc (side t 1 + side t 2 - side t 0)] at this
    exact (pos_iff_pos_of_mul_pos this).1 (by positivity)
  refine ⟨?_, ?_, ?_⟩
  · have := key _ _ _ (by linarith) (by linarith) hp; linarith
  · have := key (side t 0 + side t 2 - side t 1) (side t 1 + side t 2 - side t 0) (side t 0 + side t 1 - side t 2)
      (by linarith) (by linarith) (by linarith); linarith
  · have := key (side t 0 + side t 1 - side t 2) (side t 1 + side t 2 - side t 0) (side t 0 + side t 2 - side t 1)
      (by linarith) (by linarith) (by linarith); linarith

/-- Q1423818, **Euler's theorem in geometry**: for a triangle with circumcentre `O`, circumradius `R`, incentre `I`
and inradius `r`, `OI² = R (R - 2 r)`. -/
theorem euler (t : Triangle ℝ P) :
    dist t.circumcenter t.incenter ^ 2 = t.circumradius * (t.circumradius - 2 * t.inradius) := by
  have h1 := dist_excenter_sq t ∅ t.circumcenter _ _ _ _ rfl rfl rfl rfl
  have h2 := exradius_eq t ∅
  have hp : 0 < side t 0 + side t 1 + side t 2 := by linarith [side_pos t 0, side_pos t 1, side_pos t 2]
  have h3 := volume_mul_circumradius t
  simp only [sgnSide, Finset.notMem_empty, if_false, one_mul, Fin.sum_univ_three, excenter_empty, exradius_empty,
    dist_circumcenter_eq_circumradius, abs_of_pos hp] at h1 h2
  rw [dist_comm, h2]
  have h4 : 4 * t.volume * t.circumradius = side t 0 * side t 1 * side t 2 := by
    rw [h3]; simp [side]; ring
  have h5 : (side t 0 + side t 1 + side t 2) ≠ 0 := hp.ne'
  field_simp
  linear_combination h1 + h4

/-- **Euler's inequality** `2 r ≤ R`. -/
theorem euler_inequality (t : Triangle ℝ P) : 2 * t.inradius ≤ t.circumradius := by
  have h1 := euler t
  have h2 := t.circumradius_pos
  by_contra h
  nlinarith [sq_nonneg (dist t.circumcenter t.incenter), mul_pos h2 (sub_pos.2 (not_le.1 h))]

/-- The distance from the centre of the nine-point circle to the centre of the circle with signs `σ`. -/
theorem dist_ninePoint_sq (t : Triangle ℝ P) (σ : Finset (Fin 3)) (ε : ℝ) (hε : ε ^ 2 = 1)
    (hσ : sgnSide t σ 0 * sgnSide t σ 1 * sgnSide t σ 2 = ε * (side t 0 * side t 1 * side t 2)) :
    dist t.ninePointCircle.center (t.excenter σ) ^ 2 =
      (t.circumradius / 2 - ε * (2 * t.volume / ∑ j, sgnSide t σ j)) ^ 2 := by
  have hs := sum_sgnSide_ne t σ
  have h1 := dist_excenter_sq t σ t.ninePointCircle.center _ _ _ _ rfl rfl rfl rfl
  have h3 := volume_mul_circumradius t
  have h4 : 4 * t.volume * t.circumradius = side t 0 * side t 1 * side t 2 := by
    rw [h3]; simp [side]; ring
  have hsq : ∀ i, sgnSide t σ i ^ 2 = side t i ^ 2 := by
    intro i; rw [sgnSide]; split_ifs <;> ring
  have e0 := Triangle.dist_ninePointCircle_center_sq t (i₁ := 0) (i₂ := 1) (i₃ := 2) (by decide) (by decide) (by decide)
  have e1 := Triangle.dist_ninePointCircle_center_sq t (i₁ := 1) (i₂ := 0) (i₃ := 2) (by decide) (by decide) (by decide)
  have e2 := Triangle.dist_ninePointCircle_center_sq t (i₁ := 2) (i₂ := 0) (i₃ := 1) (by decide) (by decide) (by decide)
  have f0 := hsq 0
  have f1 := hsq 1
  have f2 := hsq 2
  have hh := heron t
  simp only [side, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons]
    at f0 f1 f2
  rw [dist_comm (t.points 1) (t.points 0), ← f0, ← f1, ← f2] at e1
  rw [dist_comm (t.points 2) (t.points 0), dist_comm (t.points 2) (t.points 1), ← f0, ← f1, ← f2] at e2
  rw [← f0, ← f1, ← f2] at e0
  rw [e0, e1, e2, dist_comm] at h1
  rw [Fin.sum_univ_three] at hs ⊢
  have g0 := hsq 0
  have g1 := hsq 1
  have g2 := hsq 2
  have hh' : 16 * t.volume ^ 2 =
      (sgnSide t σ 0 + sgnSide t σ 1 + sgnSide t σ 2) * (sgnSide t σ 1 + sgnSide t σ 2 - sgnSide t σ 0) *
      (sgnSide t σ 0 + sgnSide t σ 2 - sgnSide t σ 1) * (sgnSide t σ 0 + sgnSide t σ 1 - sgnSide t σ 2) := by
    have q1 : (side t 0 + side t 1 + side t 2) * (side t 1 + side t 2 - side t 0) * (side t 0 + side t 2 - side t 1) *
      (side t 0 + side t 1 - side t 2) = 2 * (side t 0 ^ 2 * side t 1 ^ 2 + side t 1 ^ 2 * side t 2 ^ 2 +
        side t 0 ^ 2 * side t 2 ^ 2) - ((side t 0 ^ 2) ^ 2 + (side t 1 ^ 2) ^ 2 + (side t 2 ^ 2) ^ 2) := by ring
    rw [hh, q1, ← g0, ← g1, ← g2]; ring
  set a := sgnSide t σ 0
  set b := sgnSide t σ 1
  set c := sgnSide t σ 2
  rw [← h4] at hσ
  set ρ := 2 * t.volume / (a + b + c) with hρ
  have h5 : ρ * (a + b + c) = 2 * t.volume := by rw [hρ]; field_simp
  apply mul_left_cancel₀ (mul_ne_zero hs hs)
  have h6 : (a + b + c) * (a + b + c) * (t.circumradius / 2 - ε * ρ) ^ 2 =
      ((a + b + c) * t.circumradius / 2 - ε * (2 * t.volume)) ^ 2 := by rw [← h5]; ring
  rw [h6]
  linear_combination (a + b + c) * h1 - (a + b + c) / 2 * hσ - 4 * t.volume ^ 2 * hε - hh' / 4

/-- Q2190744, **Feuerbach's theorem**: the nine-point circle of a triangle is tangent to the incircle (which lies
inside it) and externally tangent to the three excircles. The circles are spheres of Mathlib; for a triangle in a space
of larger dimension the statement is for the corresponding spheres with centres in the plane of the triangle. -/
theorem feuerbach (t : Triangle ℝ P) :
    t.insphere.IsIntTangent t.ninePointCircle ∧ ∀ i, t.ninePointCircle.IsExtTangent (t.exsphere {i}) := by
  have hpos := t.volume_pos
  have s0 := side_pos t 0
  have s1 := side_pos t 1
  have s2 := side_pos t 2
  have hR := t.circumradius_pos
  have hnR : t.ninePointCircle.radius = t.circumradius / 2 := by rw [ninePointCircle_radius]; norm_num
  have : Nontrivial V := by
    refine ⟨⟨t.points 0 -ᵥ t.points 1, 0, ?_⟩⟩
    rw [vsub_ne_zero]
    exact fun h => absurd (t.independent.injective h) (by decide)
  constructor
  · have h1 := dist_ninePoint_sq t ∅ 1 (by norm_num) (by simp [sgnSide])
    have h2 := exradius_eq t ∅
    have hsum : 0 < ∑ j, sgnSide t ∅ j := by simp [sgnSide, Fin.sum_univ_three]; positivity
    rw [abs_of_pos hsum, exradius_empty] at h2
    rw [← h2, one_mul, excenter_empty] at h1
    have h3 := euler_inequality t
    rw [Sphere.isIntTangent_iff_dist_center, hnR, insphere_center, insphere_radius, dist_comm]
    exact ⟨(sq_eq_sq₀ dist_nonneg (by linarith)).1 h1, t.inradius_pos.le, by positivity⟩
  · intro i
    obtain ⟨t0, t1, t2⟩ := side_lt t
    have h1 := dist_ninePoint_sq t {i} (-1) (by norm_num) (by fin_cases i <;> simp [sgnSide])
    have h2 := exradius_eq t {i}
    have hsum : 0 < ∑ j, sgnSide t {i} j := by
      clear h1 h2
      fin_cases i <;> simp [sgnSide, Fin.sum_univ_three] <;> linarith
    rw [abs_of_pos hsum] at h2
    rw [← h2] at h1
    have h3 := t.exradius_nonneg {i}
    rw [Sphere.isExtTangent_iff_dist_center, hnR, exsphere_center, exsphere_radius]
    refine ⟨(sq_eq_sq₀ dist_nonneg (by linarith)).1 (h1.trans (by ring)), by positivity, h3⟩

end Thousand.TriangleCentres
