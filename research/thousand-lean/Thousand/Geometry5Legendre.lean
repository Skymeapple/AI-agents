import Mathlib.Geometry.Euclidean.Triangle
import Mathlib.Geometry.Euclidean.Congruence
import Mathlib.Analysis.Convex.StrictConvexBetween
import Mathlib.Tactic

/-! # The Saccheri–Legendre theorem in absolute geometry -/

namespace Thousand.Legendre

/-- Absolute (neutral) geometry, in the style of Birkhoff, with the distance of points and the measure of angles (`ang A B C` is the angle with the vertex `B`) as basic notions. There is no statement about parallels. Only those properties are listed that are needed here; they hold in Euclidean geometry (see `euclidean`) and in
hyperbolic geometry, in every dimension. The point `X` is between `A` and `B` if `d A X + d X B = d A B`. -/
structure AbsoluteGeometry (P : Type*) where
  /-- The distance. -/
  d : P → P → ℝ
  /-- The measure of an angle. -/
  ang : P → P → P → ℝ
  d_eq_zero : ∀ A B, d A B = 0 ↔ A = B
  d_comm : ∀ A B, d A B = d B A
  d_triangle : ∀ A B C, d A C ≤ d A B + d B C
  ang_comm : ∀ A B C, ang A B C = ang C B A
  ang_nonneg : ∀ A B C, 0 ≤ ang A B C
  ang_le : ∀ A B C, ang A B C ≤ Real.pi
  ang_self : ∀ A B, A ≠ B → ang A B A = 0
  /-- On every ray there are points at every distance from its origin. -/
  ruler : ∀ A B, A ≠ B → ∀ r, 0 ≤ r → ∃ X, d A X = r ∧ (d A X + d X B = d A B ∨ d A B + d B X = d A X)
  /-- The measure of an angle depends only on the rays. -/
  ray : ∀ A B C C', A ≠ B → C ≠ B → d B C + d C C' = d B C' → ang A B C = ang A B C'
  /-- Adjacent angles on a line are supplementary. -/
  straight : ∀ A B C X, A ≠ B → C ≠ B → X ≠ B → d A B + d B C = d A C → ang A B X + ang X B C = Real.pi
  /-- Angles can be added. -/
  add : ∀ A B C X, A ≠ B → C ≠ B → X ≠ B → d A X + d X C = d A C → ang A B X + ang X B C = ang A B C
  /-- The side-angle-side criterion of congruence. -/
  sas : ∀ A B C A' B' C', A ≠ B → C ≠ B → d B A = d B' A' → d B C = d B' C' → ang A B C = ang A' B' C' → d A C = d A' C' ∧ ang B A C = ang B' A' C' ∧ ang B C A = ang B' C' A'

/-- The Euclidean spaces (real inner product spaces) are a model. -/
noncomputable def euclidean (E : Type*) [NormedAddCommGroup E] [InnerProductSpace ℝ E] : AbsoluteGeometry E where
  d := dist
  ang := fun A B C => EuclideanGeometry.angle A B C
  d_eq_zero := fun _ _ => dist_eq_zero
  d_comm := dist_comm
  d_triangle := dist_triangle
  ang_comm := EuclideanGeometry.angle_comm
  ang_nonneg := EuclideanGeometry.angle_nonneg
  ang_le := EuclideanGeometry.angle_le_pi
  ang_self := fun _ _ h => EuclideanGeometry.angle_self_of_ne h
  ruler := by
    intro A B hAB r hr
    have hd : 0 < dist A B := dist_pos.2 hAB
    have h1 : dist A (A + (r / dist A B) • (B - A)) = r := by
      rw [dist_eq_norm, sub_add_cancel_left, norm_neg, norm_smul, ← dist_eq_norm, dist_comm B A, Real.norm_eq_abs, abs_of_nonneg (by positivity), div_mul_cancel₀ _ hd.ne']
    refine ⟨_, h1, ?_⟩
    have h2 : dist (A + (r / dist A B) • (B - A)) B = |r - dist A B| := by
      rw [dist_eq_norm, show A + (r / dist A B) • (B - A) - B = (r / dist A B - 1) • (B - A) by module, norm_smul, ← dist_eq_norm B A, dist_comm B A, Real.norm_eq_abs]
      nth_rewrite 2 [← abs_of_pos hd]
      rw [← abs_mul, sub_mul, div_mul_cancel₀ _ hd.ne', one_mul]
    rw [h1, dist_comm B, h2]
    rcases le_total r (dist A B) with h | h
    · left; rw [abs_of_nonpos (by linarith)]; ring
    · right; rw [abs_of_nonneg (by linarith)]; ring
  ray := by
    intro A B C C' _ hC h
    obtain ⟨t, ⟨ht0, -⟩, ht⟩ := dist_add_dist_eq_iff.1 h
    have e : C -ᵥ B = t • (C' -ᵥ B) := by rw [← ht, AffineMap.lineMap_apply, vadd_vsub]
    have ht' : 0 < t := lt_of_le_of_ne ht0 fun h0 => hC (by rw [← h0, zero_smul] at e; exact vsub_eq_zero_iff_eq.1 e)
    unfold EuclideanGeometry.angle
    rw [e, InnerProductGeometry.angle_smul_right_of_pos _ _ ht']
  straight := by
    intro A B C X hA hC _ h
    have hs : Sbtw ℝ A B C := ⟨dist_add_dist_eq_iff.1 h, hA.symm, hC.symm⟩
    have := EuclideanGeometry.angle_add_angle_eq_pi_of_angle_eq_pi X hs.angle₁₂₃_eq_pi
    rw [EuclideanGeometry.angle_comm A B X]; linarith
  add := fun A B C X hA hC _ h => EuclideanGeometry.angle_add_of_ne_of_ne hA.symm hC.symm (dist_add_dist_eq_iff.1 h)
  sas := by
    intro A B C A' B' C' _ _ h1 h2 h3
    have h := EuclideanGeometry.side_angle_side h3 (by rw [dist_comm, h1, dist_comm]) h2
    exact ⟨h.dist_eq 0 2, EuclideanGeometry.angle_eq_of_congruent h 1 0 2, EuclideanGeometry.angle_eq_of_congruent h 1 2 0⟩

variable {P : Type*} (G : AbsoluteGeometry P)

theorem AbsoluteGeometry.d_nonneg (A B : P) : 0 ≤ G.d A B := by
  have := G.d_triangle A B A; rw [(G.d_eq_zero A A).2 rfl, G.d_comm B A] at this; linarith

/-- Legendre's construction: if `A` is not the middle of `B C`, then there is a triangle with the same sum of the angles whose angles at two vertices have the sum `α`, and whose third angle is `β + γ`. -/
theorem step {A B C : P} (hAB : A ≠ B) (hAC : A ≠ C) (hBC : B ≠ C) :
    (G.ang B A C + G.ang A B C + G.ang A C B = Real.pi) ∨
      ∃ D, D ≠ A ∧ D ≠ C ∧ G.ang A C D = G.ang A B C + G.ang A C B ∧ G.ang C A D + G.ang A D C = G.ang B A C := by
  have pos : ∀ {X Y : P}, X ≠ Y → 0 < G.d X Y := fun h => lt_of_le_of_ne (G.d_nonneg _ _) fun h0 => h ((G.d_eq_zero _ _).1 h0.symm)
  have ne : ∀ {X Y : P}, 0 < G.d X Y → X ≠ Y := fun h h0 => h.ne' ((G.d_eq_zero _ _).2 h0)
  have hBC' := pos hBC
  obtain ⟨M, hM1, hM2⟩ := G.ruler B C hBC (G.d B C / 2) (by positivity)
  have hM : G.d B M + G.d M C = G.d B C := hM2.resolve_right fun h => by have := G.d_nonneg C M; linarith
  have hBM : B ≠ M := ne (by rw [hM1]; positivity)
  have hMC : M ≠ C := ne (by linarith)
  have hM' : G.d C M + G.d M B = G.d C B := by rw [G.d_comm C M, G.d_comm M B, G.d_comm C B]; linarith
  by_cases hAM : A = M
  · left
    subst hAM
    have e1 : G.ang B A C = Real.pi := by
      have := G.straight B A C C hBM hMC.symm hMC.symm hM; rwa [G.ang_self C A hMC.symm, add_zero] at this
    have e2 : G.ang A B C = 0 := by rw [← G.ray A B A C hAB hAB hM, G.ang_self A B hAB]
    have e3 : G.ang A C B = 0 := by rw [← G.ray A C A B hAC hAC hM', G.ang_self A C hAC]
    rw [e1, e2, e3]; ring
  · right
    have hAM' := pos hAM
    obtain ⟨D, hD1, hD2⟩ := G.ruler A M hAM (2 * G.d A M) (by positivity)
    have hD : G.d A M + G.d M D = G.d A D := hD2.resolve_left fun h => by have := G.d_nonneg D M; linarith
    have hMD : G.d M D = G.d A M := by linarith
    have hDM : D ≠ M := (ne (by rw [hMD]; exact hAM')).symm
    have hDA : D ≠ A := (ne (by rw [hD1]; positivity)).symm
    have hD' : G.d D M + G.d M A = G.d D A := by rw [G.d_comm D M, G.d_comm M A, G.d_comm D A]; linarith
    have vert : G.ang A M B = G.ang D M C := by
      have a := G.straight A M D B hAM hDM hBM hD
      have b := G.straight B M C D hBM hMC.symm hDM hM
      linarith
    obtain ⟨s1, s2, s3⟩ := G.sas A M B D M C hAM hBM (by rw [hMD, G.d_comm]) (by rw [G.d_comm M B]; linarith) vert
    have hDC : D ≠ C := ne (by rw [← s1]; exact pos hAB)
    refine ⟨D, hDA, hDC, ?_, ?_⟩
    · have a := G.add A C D M hAC hDC hMC hD
      have b := G.ray A C M B hAC hMC hM'
      have c := G.ray A B M C hAB hBM.symm hM
      rw [← a, b, ← c, G.ang_comm A B M, s3]
      ring
    · have a := G.add B A C M hAB.symm hAC.symm (Ne.symm hAM) hM
      have b := G.ray C A M D hAC.symm (Ne.symm hAM) hD
      have c := G.ray C D M A hDC.symm hDM.symm hD'
      rw [← a, ← b, G.ang_comm A D C, ← c, G.ang_comm B A M, s2, G.ang_comm C D M, G.ang_comm C A M]
      ring

theorem bound (n : ℕ) : ∀ A B C : P, A ≠ B → A ≠ C → B ≠ C → G.ang B A C + G.ang A B C + G.ang A C B ≤ Real.pi + G.ang B A C / 2 ^ n := by
  induction n with
  | zero =>
    intro A B C hAB hAC hBC
    have h0 := G.ang_nonneg B A C
    rcases step G hAB hAC hBC with h | ⟨D, -, -, h, -⟩
    · rw [h, pow_zero, div_one]; linarith
    · have := G.ang_le A C D; rw [pow_zero, div_one]; linarith
  | succ n ih =>
    intro A B C hAB hAC hBC
    have h0 := G.ang_nonneg B A C
    rcases step G hAB hAC hBC with h | ⟨D, hDA, hDC, h1, h2⟩
    · rw [h]; have : 0 ≤ G.ang B A C / 2 ^ (n + 1) := by positivity
      linarith
    · have hp : G.ang B A C / 2 ^ (n + 1) = (G.ang B A C / 2) / 2 ^ n := by rw [pow_succ]; field_simp
      rw [hp]
      rcases le_total (G.ang C A D) (G.ang A D C) with h | h
      · have a := ih A C D hAC hDA.symm hDC.symm
        have b : G.ang C A D / 2 ^ n ≤ (G.ang B A C / 2) / 2 ^ n := by gcongr; linarith
        linarith
      · have a := ih D A C hDA hDC hAC
        rw [G.ang_comm D A C, G.ang_comm D C A] at a
        have b : G.ang A D C / 2 ^ n ≤ (G.ang B A C / 2) / 2 ^ n := by gcongr; linarith
        linarith

/-- Q7396621, **Saccheri–Legendre theorem**: in absolute geometry, that is, without an assumption about parallels, the sum of the angles of a triangle is at most two right angles. -/
theorem saccheri_legendre {A B C : P} (hAB : A ≠ B) (hAC : A ≠ C) (hBC : B ≠ C) : G.ang B A C + G.ang A B C + G.ang A C B ≤ Real.pi := by
  have h1 : Filter.Tendsto (fun n : ℕ => Real.pi + G.ang B A C * (1 / 2) ^ n) Filter.atTop (nhds (Real.pi + G.ang B A C * 0)) :=
    ((tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)).const_mul _).const_add _
  rw [mul_zero, add_zero] at h1
  refine ge_of_tendsto' h1 fun n => ?_
  have := bound G n A B C hAB hAC hBC
  rwa [one_div, inv_pow, ← div_eq_mul_inv]

end Thousand.Legendre
