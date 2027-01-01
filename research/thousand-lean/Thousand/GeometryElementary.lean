import Mathlib.Geometry.Euclidean.Sphere.Ptolemy
import Mathlib.Geometry.Euclidean.Triangle
import Mathlib.Analysis.Convex.Side
import Mathlib.Analysis.Convex.Join
import Mathlib.Analysis.Convex.StrictConvexBetween
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Tactic

/-! # Elementary theorems on triangles

Hinge theorem, angle bisector theorem, Viviani's theorem, Menelaus's theorem, intercept theorem,
Van Schooten's theorem. -/

namespace Thousand.GeometryElementary

open EuclideanGeometry Affine
open scoped RealInnerProductSpace

section Affine

variable {k V P : Type*} [Field k] [AddCommGroup V] [Module k V] [AddTorsor V P]

theorem affineIndependent_triple_iff {A B C : P} :
    AffineIndependent k ![A, B, C] ↔ LinearIndependent k ![B -ᵥ A, C -ᵥ A] := by
  rw [affineIndependent_iff_linearIndependent_vsub k _ (0 : Fin 3),
    ← linearIndependent_equiv (finSuccAboveEquiv (0 : Fin 3))]
  congr! 1
  ext i; fin_cases i <;> rfl

/-- Three points with coordinates `p, q, r` with respect to an affine frame are collinear iff a determinant is 0. -/
theorem collinear_iff_det {u v : V} (huv : LinearIndependent k ![u, v]) {O D E F : P} {d₁ d₂ e₁ e₂ f₁ f₂ : k}
    (hD : D -ᵥ O = d₁ • u + d₂ • v) (hE : E -ᵥ O = e₁ • u + e₂ • v) (hF : F -ᵥ O = f₁ • u + f₂ • v) :
    Collinear k {D, E, F} ↔ (e₁ - d₁) * (f₂ - d₂) - (e₂ - d₂) * (f₁ - d₁) = 0 := by
  rw [collinear_iff_not_affineIndependent_set, affineIndependent_triple_iff]
  have h1 : E -ᵥ D = (e₁ - d₁) • u + (e₂ - d₂) • v := by
    rw [← vsub_sub_vsub_cancel_right E D O, hD, hE]; module
  have h2 : F -ᵥ D = (f₁ - d₁) • u + (f₂ - d₂) • v := by
    rw [← vsub_sub_vsub_cancel_right F D O, hD, hF]; module
  rw [h1, h2]
  generalize e₁ - d₁ = a
  generalize e₂ - d₂ = b
  generalize f₁ - d₁ = c
  generalize f₂ - d₂ = d
  rw [LinearIndependent.pair_iff] at huv
  rw [not_iff_comm]
  constructor
  · intro h
    rw [LinearIndependent.pair_iff]
    intro s t hst
    obtain ⟨g1, g2⟩ := huv (s * a + t * c) (s * b + t * d) (by rw [← hst]; module)
    constructor
    · refine (mul_eq_zero.1 (?_ : (a * d - b * c) * s = 0)).resolve_left h
      linear_combination d * g1 - c * g2
    · refine (mul_eq_zero.1 (?_ : (a * d - b * c) * t = 0)).resolve_left h
      linear_combination a * g2 - b * g1
  · intro h h0
    rw [LinearIndependent.pair_iff] at h
    obtain ⟨g1, g2⟩ := h d (-b) (by
      have : d • (a • u + b • v) + -b • (c • u + d • v) = (a * d - b * c) • u := by module
      rw [this, h0, zero_smul])
    obtain ⟨g3, g4⟩ := h c (-a) (by
      have : c • (a • u + b • v) + -a • (c • u + d • v) = -(a * d - b * c) • v := by module
      rw [this, h0, neg_zero, zero_smul])
    have := h 1 0 (by rw [neg_eq_zero.1 g4, neg_eq_zero.1 g2]; simp)
    exact one_ne_zero this.1

/-- Q193882, **Menelaus's theorem**, with signed ratios, over any field: let `A, B, C` be a triangle and let `D, E, F`
divide the sides `BC, CA, AB` in the signed ratios `r, s, t`, i.e. `BD = r • DC`, `CE = s • EA`, `AF = t • FB` as
vectors (so `D, E, F` are any points of the side lines with `D ≠ C`, `E ≠ A`, `F ≠ B`). Then `D, E, F` are collinear
iff `r * s * t = -1`. -/
theorem menelaus {A B C D E F : P} {r s t : k} (hABC : AffineIndependent k ![A, B, C])
    (hD : D -ᵥ B = r • (C -ᵥ D)) (hE : E -ᵥ C = s • (A -ᵥ E)) (hF : F -ᵥ A = t • (B -ᵥ F)) :
    Collinear k {D, E, F} ↔ r * s * t = -1 := by
  have hli := affineIndependent_triple_iff.1 hABC
  have hu : B -ᵥ A ≠ 0 := by simpa using hli.ne_zero 0
  have hv : C -ᵥ A ≠ 0 := by simpa using hli.ne_zero 1
  have huv : B -ᵥ A ≠ C -ᵥ A := by
    have := hli.injective.ne (show (0 : Fin 2) ≠ 1 by decide); simpa using this
  have e1 : (1 + r) • (D -ᵥ A) = (B -ᵥ A) + r • (C -ᵥ A) := by
    rw [← vsub_sub_vsub_cancel_right D B A, ← vsub_sub_vsub_cancel_right C D A] at hD
    linear_combination (norm := module) hD
  have e2 : (1 + s) • (E -ᵥ A) = C -ᵥ A := by
    rw [← vsub_sub_vsub_cancel_right E C A, ← neg_vsub_eq_vsub_rev E A] at hE
    linear_combination (norm := module) hE
  have e3 : (1 + t) • (F -ᵥ A) = t • (B -ᵥ A) := by
    rw [← vsub_sub_vsub_cancel_right B F A] at hF
    linear_combination (norm := module) hF
  have hr : 1 + r ≠ 0 := by
    intro h
    rw [h, zero_smul, show r = -1 by linear_combination h] at e1
    exact huv (by linear_combination (norm := module) (-1 : k) • e1)
  have hs : 1 + s ≠ 0 := by
    intro h; rw [h, zero_smul] at e2; exact hv e2.symm
  have ht : 1 + t ≠ 0 := by
    intro h
    rw [h, zero_smul, show t = -1 by linear_combination h] at e3
    exact hu (by linear_combination (norm := module) e3)
  have d1 : D -ᵥ A = (1 + r)⁻¹ • (B -ᵥ A) + ((1 + r)⁻¹ * r) • (C -ᵥ A) := by
    rw [mul_smul, ← smul_add, ← e1, inv_smul_smul₀ hr]
  have d2 : E -ᵥ A = (0 : k) • (B -ᵥ A) + (1 + s)⁻¹ • (C -ᵥ A) := by
    rw [zero_smul, zero_add, ← e2, inv_smul_smul₀ hs]
  have d3 : F -ᵥ A = ((1 + t)⁻¹ * t) • (B -ᵥ A) + (0 : k) • (C -ᵥ A) := by
    rw [zero_smul, add_zero, mul_smul, ← e3, inv_smul_smul₀ ht]
  rw [collinear_iff_det hli d1 d2 d3]
  have key : (0 - (1 + r)⁻¹) * (0 - (1 + r)⁻¹ * r) - ((1 + s)⁻¹ - (1 + r)⁻¹ * r) * ((1 + t)⁻¹ * t - (1 + r)⁻¹)
      = (1 + r * s * t) / ((1 + r) * (1 + s) * (1 + t)) := by
    field_simp; ring
  rw [key, div_eq_zero_iff, or_iff_left (by positivity)]
  constructor <;> intro h <;> linear_combination h

/-- Any point `D ≠ C` of the line `BC` divides `BC` in exactly one signed ratio, as used in `menelaus`. -/
theorem existsUnique_ratio {B C D : P} (hD : D ∈ line[k, B, C]) (hDC : D ≠ C) :
    ∃! r : k, D -ᵥ B = r • (C -ᵥ D) := by
  obtain ⟨x, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hD
  have hBC : C -ᵥ B ≠ 0 := by
    intro h; rw [vsub_eq_zero_iff_eq] at h; subst h; simp at hDC
  have hx : 1 - x ≠ 0 := by
    intro h; rw [show x = 1 by linear_combination -h] at hDC; simp at hDC
  have h1 : (AffineMap.lineMap B C x : P) -ᵥ B = x • (C -ᵥ B) := by simp [AffineMap.lineMap_apply]
  have h2 : C -ᵥ (AffineMap.lineMap B C x : P) = (1 - x) • (C -ᵥ B) := by
    rw [← vsub_sub_vsub_cancel_right C _ B, h1]; module
  refine ⟨x / (1 - x), ?_, ?_⟩
  · dsimp only; rw [h1, h2, smul_smul, div_mul_cancel₀ _ hx]
  · intro r hr
    rw [h1, h2, smul_smul] at hr
    rw [eq_div_iff hx]
    exact (smul_left_injective k hBC hr).symm

/-- Q3757563, **Intercept theorem** (Thales), affine form with converse: two lines meet in `S`; `A, B` are points of the
first line, `C, D` of the second, all different from `S`. Then `BD` is parallel to `AC` iff `SB = t • SA` and
`SD = t • SC` with the same ratio `t`; in this case also `BD = t • AC`. Valid over any field. -/
theorem intercept_affine {S A B C D : P} (hS : AffineIndependent k ![S, A, C]) (hB : B ∈ line[k, S, A])
    (hD : D ∈ line[k, S, C]) (hBS : B ≠ S) :
    line[k, B, D] ∥ line[k, A, C] ↔
      ∃ t : k, B -ᵥ S = t • (A -ᵥ S) ∧ D -ᵥ S = t • (C -ᵥ S) ∧ D -ᵥ B = t • (C -ᵥ A) := by
  have hli := LinearIndependent.pair_iff.1 (affineIndependent_triple_iff.1 hS)
  obtain ⟨b, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hB
  obtain ⟨d, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hD
  have h1 : (AffineMap.lineMap S A b : P) -ᵥ S = b • (A -ᵥ S) := by simp [AffineMap.lineMap_apply]
  have h2 : (AffineMap.lineMap S C d : P) -ᵥ S = d • (C -ᵥ S) := by simp [AffineMap.lineMap_apply]
  have hb : b ≠ 0 := by rintro rfl; simp at hBS
  have h3 : (AffineMap.lineMap S C d : P) -ᵥ (AffineMap.lineMap S A b : P) = d • (C -ᵥ S) - b • (A -ᵥ S) := by
    rw [← vsub_sub_vsub_cancel_right _ _ S, h1, h2]
  have h4 : C -ᵥ A = (C -ᵥ S) - (A -ᵥ S) := (vsub_sub_vsub_cancel_right _ _ _).symm
  rw [AffineSubspace.affineSpan_pair_parallel_iff_exists_unit_smul, h1, h2, h3, h4]
  constructor
  · rintro ⟨z, hz⟩
    have hz' : (z : k) • ((C -ᵥ S) - (A -ᵥ S)) = d • (C -ᵥ S) - b • (A -ᵥ S) := hz
    obtain ⟨g1, g2⟩ := hli (b - z) (z - d) (by linear_combination (norm := module) hz')
    have : d = b := by linear_combination -g1 - g2
    subst this
    exact ⟨d, rfl, rfl, by module⟩
  · rintro ⟨t, g1, g2, g3⟩
    have e1 := (hli (b - t) 0 (by linear_combination (norm := module) g1)).1
    have e2 := (hli 0 (d - t) (by linear_combination (norm := module) g2)).2
    have e1 : b = t := by linear_combination e1
    have e2 : d = t := by linear_combination e2
    subst e1 e2
    exact ⟨Units.mk0 _ hb, g3.symm⟩

end Affine

section Normed

variable {V P : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [MetricSpace P] [NormedAddTorsor V P]

/-- Q3757563, **Intercept theorem** (Thales), lengths: if the parallels `AC` and `BD` cut two lines through `S` in
`A, B` and `C, D`, then `SB : SA = SD : SC = BD : AC`, and the segments between the parallels are proportional too:
`AB : SA = CD : SC`. -/
theorem intercept {S A B C D : P} (hS : AffineIndependent ℝ ![S, A, C]) (hB : B ∈ line[ℝ, S, A])
    (hD : D ∈ line[ℝ, S, C]) (hBS : B ≠ S) (hpar : line[ℝ, B, D] ∥ line[ℝ, A, C]) :
    dist S B / dist S A = dist S D / dist S C ∧ dist S B / dist S A = dist B D / dist A C ∧
      dist A B / dist S A = dist C D / dist S C := by
  have hAS : A ≠ S := by have := hS.injective.ne (show (1 : Fin 3) ≠ 0 by decide); simpa using this
  have hCS : C ≠ S := by have := hS.injective.ne (show (2 : Fin 3) ≠ 0 by decide); simpa using this
  have hAC : A ≠ C := by have := hS.injective.ne (show (1 : Fin 3) ≠ 2 by decide); simpa using this
  obtain ⟨t, h1, h2, h3⟩ := (intercept_affine hS hB hD hBS).1 hpar
  have n1 : dist S B = |t| * dist S A := by
    rw [dist_comm S B, dist_comm S A, dist_eq_norm_vsub V, h1, norm_smul, dist_eq_norm_vsub V, Real.norm_eq_abs]
  have n2 : dist S D = |t| * dist S C := by
    rw [dist_comm S D, dist_comm S C, dist_eq_norm_vsub V, h2, norm_smul, dist_eq_norm_vsub V, Real.norm_eq_abs]
  have n3 : dist B D = |t| * dist A C := by
    rw [dist_comm B D, dist_comm A C, dist_eq_norm_vsub V, h3, norm_smul, dist_eq_norm_vsub V, Real.norm_eq_abs]
  have n4 : dist A B = |t - 1| * dist S A := by
    rw [dist_comm A B, dist_comm S A, dist_eq_norm_vsub V, ← vsub_sub_vsub_cancel_right B A S, h1,
      show t • (A -ᵥ S) - (A -ᵥ S) = (t - 1) • (A -ᵥ S) by module, norm_smul, dist_eq_norm_vsub V,
      Real.norm_eq_abs]
  have n5 : dist C D = |t - 1| * dist S C := by
    rw [dist_comm C D, dist_comm S C, dist_eq_norm_vsub V, ← vsub_sub_vsub_cancel_right D C S, h2,
      show t • (C -ᵥ S) - (C -ᵥ S) = (t - 1) • (C -ᵥ S) by module, norm_smul, dist_eq_norm_vsub V,
      Real.norm_eq_abs]
  have p1 := (dist_pos.2 hAS.symm).ne'
  have p2 := (dist_pos.2 hCS.symm).ne'
  have p3 := (dist_pos.2 hAC).ne'
  rw [n1, n2, n3, n4, n5]
  simp [p1, p2, p3]

/-- Converse of the **intercept theorem**: if `B` is on the ray `SA`, `D` on the ray `SC`, and
`SB : SA = SD : SC`, then `BD` is parallel to `AC`. -/
theorem intercept_converse {S A B C D : P} (hS : AffineIndependent ℝ ![S, A, C]) {b d : ℝ} (hb : 0 < b) (hd : 0 < d)
    (hB : B -ᵥ S = b • (A -ᵥ S)) (hD : D -ᵥ S = d • (C -ᵥ S))
    (h : dist S B / dist S A = dist S D / dist S C) : line[ℝ, B, D] ∥ line[ℝ, A, C] := by
  have hAS : A ≠ S := by have := hS.injective.ne (show (1 : Fin 3) ≠ 0 by decide); simpa using this
  have hCS : C ≠ S := by have := hS.injective.ne (show (2 : Fin 3) ≠ 0 by decide); simpa using this
  have n1 : dist S B = b * dist S A := by
    rw [dist_comm S B, dist_comm S A, dist_eq_norm_vsub V, hB, norm_smul, dist_eq_norm_vsub V, Real.norm_eq_abs,
      abs_of_pos hb]
  have n2 : dist S D = d * dist S C := by
    rw [dist_comm S D, dist_comm S C, dist_eq_norm_vsub V, hD, norm_smul, dist_eq_norm_vsub V, Real.norm_eq_abs,
      abs_of_pos hd]
  rw [n1, n2, mul_div_cancel_right₀ _ (dist_pos.2 hAS.symm).ne', mul_div_cancel_right₀ _ (dist_pos.2 hCS.symm).ne'] at h
  subst h
  have e1 : B = AffineMap.lineMap S A b := by rw [AffineMap.lineMap_apply, ← hB, vsub_vadd]
  have e2 : D = AffineMap.lineMap S C b := by rw [AffineMap.lineMap_apply, ← hD, vsub_vadd]
  refine (intercept_affine hS (e1 ▸ AffineMap.lineMap_mem_affineSpan_pair _ _ _)
    (e2 ▸ AffineMap.lineMap_mem_affineSpan_pair _ _ _) ?_).2 ⟨b, hB, hD, ?_⟩
  · rintro rfl
    rw [vsub_self, eq_comm, smul_eq_zero, vsub_eq_zero_iff_eq] at hB
    exact hB.elim hb.ne' hAS
  · rw [← vsub_sub_vsub_cancel_right D B S, ← vsub_sub_vsub_cancel_right C A S, hB, hD]; module

/-- Q193882, **Menelaus's theorem**, lengths: if a line meets the side lines `BC, CA, AB` of a triangle in `D, E, F`,
none of them a vertex, then `(BD / DC) (CE / EA) (AF / FB) = 1`. -/
theorem menelaus_dist {A B C D E F : P} (hABC : AffineIndependent ℝ ![A, B, C])
    (hD : D ∈ line[ℝ, B, C]) (hE : E ∈ line[ℝ, C, A]) (hF : F ∈ line[ℝ, A, B])
    (hDC : D ≠ C) (hEA : E ≠ A) (hFB : F ≠ B) (h : Collinear ℝ {D, E, F}) :
    (dist B D / dist D C) * (dist C E / dist E A) * (dist A F / dist F B) = 1 := by
  obtain ⟨r, hr, -⟩ := existsUnique_ratio hD hDC
  obtain ⟨s, hs, -⟩ := existsUnique_ratio hE hEA
  obtain ⟨t, ht, -⟩ := existsUnique_ratio hF hFB
  have key : ∀ {X Y Z : P} {x : ℝ}, Z ≠ Y → Z -ᵥ X = x • (Y -ᵥ Z) → dist X Z / dist Z Y = |x| := by
    intro X Y Z x hZ hx
    rw [dist_comm X Z, dist_comm Z Y, dist_eq_norm_vsub V, hx, norm_smul, ← dist_eq_norm_vsub V, Real.norm_eq_abs,
      mul_div_cancel_right₀ _ (dist_pos.2 hZ.symm).ne']
  rw [key hDC hr, key hEA hs, key hFB ht, ← abs_mul, ← abs_mul, (menelaus hABC hr hs ht).1 h]
  simp

end Normed

section Euclidean

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P] [NormedAddTorsor V P]

/-- Q2607007, **Hinge theorem**: if two triangles `ABC` and `DEF` have `AB = DE` and `AC = DF`, then the angle at `A`
is less than the angle at `D` iff the third side `BC` is less than `EF`. The left to right implication is the hinge
theorem, the other one its converse. -/
theorem hinge {A B C D E F : P} (hAB : A ≠ B) (hAC : A ≠ C) (h1 : dist A B = dist D E) (h2 : dist A C = dist D F) :
    ∠ B A C < ∠ E D F ↔ dist B C < dist E F := by
  have e1 := law_cos B A C
  have e2 := law_cos E D F
  rw [dist_comm E D, dist_comm F D, ← h1, ← h2] at e2
  rw [dist_comm B A, dist_comm C A] at e1
  have p1 := dist_pos.2 hAB
  have p2 := dist_pos.2 hAC
  have hp := mul_pos p1 p2
  rw [← Real.strictAntiOn_cos.lt_iff_gt ⟨angle_nonneg _ _ _, angle_le_pi _ _ _⟩
    ⟨angle_nonneg _ _ _, angle_le_pi _ _ _⟩, ← sq_lt_sq₀ dist_nonneg dist_nonneg]
  constructor <;> intro h <;> nlinarith

/-- Auxiliary computation for the angle bisector theorem: `u = AB`, `v = AC`, `w = AD`. -/
theorem bisector_aux {u v : V} {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1) (huv : LinearIndependent ℝ ![u, v]) :
    InnerProductGeometry.angle u ((1 - t) • u + t • v) = InnerProductGeometry.angle ((1 - t) • u + t • v) v ↔
      t * ‖v‖ = (1 - t) * ‖u‖ := by
  have hu : 0 < ‖u‖ := norm_pos_iff.2 (by simpa using huv.ne_zero 0)
  have hv : 0 < ‖v‖ := norm_pos_iff.2 (by simpa using huv.ne_zero 1)
  have hw : 0 < ‖(1 - t) • u + t • v‖ := by
    refine norm_pos_iff.2 fun h => ?_
    obtain ⟨h1, h2⟩ := LinearIndependent.pair_iff.1 huv _ _ h
    linarith
  have hlt : ⟪u, v⟫ < ‖u‖ * ‖v‖ := by
    refine lt_of_le_of_ne (real_inner_le_norm u v) fun h => ?_
    rw [inner_eq_norm_mul_iff_real] at h
    have := LinearIndependent.pair_iff.1 huv ‖v‖ (-‖u‖) (by rw [h]; module)
    exact hv.ne' this.1
  rw [← (Real.injOn_cos.eq_iff ⟨InnerProductGeometry.angle_nonneg _ _, InnerProductGeometry.angle_le_pi _ _⟩
    ⟨InnerProductGeometry.angle_nonneg _ _, InnerProductGeometry.angle_le_pi _ _⟩),
    InnerProductGeometry.cos_angle, InnerProductGeometry.cos_angle, div_eq_div_iff (by positivity) (by positivity)]
  set w := (1 - t) • u + t • v with hwd
  have i1 : ⟪u, w⟫ = (1 - t) * ‖u‖ ^ 2 + t * ⟪u, v⟫ := by
    rw [hwd, inner_add_right, inner_smul_right, inner_smul_right, real_inner_self_eq_norm_sq]
  have i2 : ⟪w, v⟫ = (1 - t) * ⟪u, v⟫ + t * ‖v‖ ^ 2 := by
    rw [hwd, inner_add_left, real_inner_smul_left, real_inner_smul_left, real_inner_self_eq_norm_sq]
  rw [i1, i2]
  have key : ((1 - t) * ‖u‖ ^ 2 + t * ⟪u, v⟫) * (‖w‖ * ‖v‖) - ((1 - t) * ⟪u, v⟫ + t * ‖v‖ ^ 2) * (‖u‖ * ‖w‖)
      = ‖w‖ * (‖u‖ * ‖v‖ - ⟪u, v⟫) * ((1 - t) * ‖u‖ - t * ‖v‖) := by ring
  rw [← sub_eq_zero, key, mul_eq_zero, or_iff_right (mul_pos hw (sub_pos.2 hlt)).ne', sub_eq_zero, eq_comm]

/-- Q925854, **Angle bisector theorem** with converse: in a triangle `ABC` let `D` be a point of the side `BC`. Then
`AD` bisects the angle at `A` iff `BD : DC = AB : AC`. -/
theorem angle_bisector {A B C D : P} (hABC : AffineIndependent ℝ ![A, B, C]) (hD : Wbtw ℝ B D C) :
    ∠ B A D = ∠ D A C ↔ dist B D / dist D C = dist A B / dist A C := by
  have hli := affineIndependent_triple_iff.1 hABC
  have hAB : A ≠ B := by have := hABC.injective.ne (show (0 : Fin 3) ≠ 1 by decide); simpa using this
  have hAC : A ≠ C := by have := hABC.injective.ne (show (0 : Fin 3) ≠ 2 by decide); simpa using this
  have hBC : B ≠ C := by have := hABC.injective.ne (show (1 : Fin 3) ≠ 2 by decide); simpa using this
  obtain ⟨t, ⟨ht0, ht1⟩, rfl⟩ := hD
  have hw : (AffineMap.lineMap B C t : P) -ᵥ A = (1 - t) • (B -ᵥ A) + t • (C -ᵥ A) := by
    rw [AffineMap.lineMap_apply, vadd_vsub_assoc, ← vsub_sub_vsub_cancel_right C B A]; module
  have p1 := dist_pos.2 hAB
  have p2 := dist_pos.2 hAC
  have p3 := dist_pos.2 hBC
  rw [EuclideanGeometry.angle, EuclideanGeometry.angle, hw, bisector_aux ht0 ht1 hli, ← dist_eq_norm_vsub V,
    ← dist_eq_norm_vsub V, dist_left_lineMap, dist_lineMap_right, Real.norm_of_nonneg ht0,
    Real.norm_of_nonneg (sub_nonneg.2 ht1), mul_div_mul_right _ _ p3.ne', dist_comm C A, dist_comm B A]
  rcases eq_or_lt_of_le ht1 with rfl | ht1
  · simp only [sub_self, div_zero, zero_mul, one_mul]
    constructor <;> intro h
    · exact absurd h p2.ne'
    · exact absurd h (div_pos p1 p2).ne
  · rw [div_eq_div_iff (by linarith) p2.ne', mul_comm (dist A B)]

/-- Q925854, the **exterior** angle bisector theorem with converse: for a point `D ≠ C` of the line `BC` outside the
open side, `AD` bisects the exterior angle at `A` (the angles `BAD` and `CAD` are supplementary) iff
`BD : DC = AB : AC`. -/
theorem exterior_angle_bisector {A B C D : P} (hABC : AffineIndependent ℝ ![A, B, C]) (hD : D ∈ line[ℝ, B, C])
    (hDC : D ≠ C) (hout : ¬ Sbtw ℝ B D C) :
    ∠ B A D + ∠ C A D = Real.pi ↔ dist B D / dist D C = dist A B / dist A C := by
  have hli := affineIndependent_triple_iff.1 hABC
  have hAB : A ≠ B := by have := hABC.injective.ne (show (0 : Fin 3) ≠ 1 by decide); simpa using this
  have hAC : A ≠ C := by have := hABC.injective.ne (show (0 : Fin 3) ≠ 2 by decide); simpa using this
  have hBC : B ≠ C := by have := hABC.injective.ne (show (1 : Fin 3) ≠ 2 by decide); simpa using this
  obtain ⟨t, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hD
  have hw : (AffineMap.lineMap B C t : P) -ᵥ A = (1 - t) • (B -ᵥ A) + t • (C -ᵥ A) := by
    rw [AffineMap.lineMap_apply, vadd_vsub_assoc, ← vsub_sub_vsub_cancel_right C B A]; module
  have p1 := dist_pos.2 hAB
  have p2 := dist_pos.2 hAC
  have p3 := dist_pos.2 hBC
  have ht1 : 1 - t ≠ 0 := by
    intro h; rw [show t = 1 by linarith] at hDC; simp at hDC
  have hts : 0 ≤ t * (t - 1) := by
    by_contra hc
    push Not at hc
    have h0 : 0 < t := by by_contra h; push Not at h; nlinarith
    have h1 : t < 1 := by by_contra h; push Not at h; nlinarith
    exact hout (sbtw_lineMap_iff.2 ⟨hBC, h0, h1⟩)
  have hR : dist B (AffineMap.lineMap B C t : P) / dist (AffineMap.lineMap B C t : P) C = dist A B / dist A C ↔
      |t| * dist A C = |1 - t| * dist A B := by
    rw [dist_left_lineMap, dist_lineMap_right, Real.norm_eq_abs, Real.norm_eq_abs, mul_div_mul_right _ _ p3.ne',
      div_eq_div_iff (abs_pos.2 ht1).ne' p2.ne', mul_comm (dist A B)]
  rw [hR, EuclideanGeometry.angle, EuclideanGeometry.angle, hw, dist_comm A B, dist_comm A C, dist_eq_norm_vsub V,
    dist_eq_norm_vsub V]
  generalize B -ᵥ A = u at *
  generalize C -ᵥ A = v at *
  have hu : 0 < ‖u‖ := norm_pos_iff.2 (by simpa using hli.ne_zero 0)
  have hv : 0 < ‖v‖ := norm_pos_iff.2 (by simpa using hli.ne_zero 1)
  have hw0 : 0 < ‖(1 - t) • u + t • v‖ := by
    refine norm_pos_iff.2 fun h => ?_
    obtain ⟨h1, h2⟩ := LinearIndependent.pair_iff.1 hli _ _ h
    exact ht1 h1
  have hlt : 0 < ‖u‖ * ‖v‖ + ⟪u, v⟫ := by
    have h1 := real_inner_le_norm u (-v)
    rw [inner_neg_right, norm_neg] at h1
    refine lt_of_le_of_ne (by linarith) fun h => ?_
    have h2 : ⟪u, -v⟫ = ‖u‖ * ‖-v‖ := by rw [inner_neg_right, norm_neg]; linarith
    rw [inner_eq_norm_mul_iff_real, norm_neg] at h2
    have := LinearIndependent.pair_iff.1 hli ‖v‖ ‖u‖ (by rw [h2]; module)
    exact hv.ne' this.1
  set w := (1 - t) • u + t • v with hwd
  rw [← eq_sub_iff_add_eq, ← InnerProductGeometry.angle_neg_left,
    ← (Real.injOn_cos.eq_iff ⟨InnerProductGeometry.angle_nonneg _ _, InnerProductGeometry.angle_le_pi _ _⟩
    ⟨InnerProductGeometry.angle_nonneg _ _, InnerProductGeometry.angle_le_pi _ _⟩),
    InnerProductGeometry.cos_angle, InnerProductGeometry.cos_angle, norm_neg, inner_neg_left,
    div_eq_div_iff (by positivity) (by positivity)]
  have i1 : ⟪u, w⟫ = (1 - t) * ‖u‖ ^ 2 + t * ⟪u, v⟫ := by
    rw [hwd, inner_add_right, inner_smul_right, inner_smul_right, real_inner_self_eq_norm_sq]
  have i2 : ⟪v, w⟫ = (1 - t) * ⟪u, v⟫ + t * ‖v‖ ^ 2 := by
    rw [hwd, inner_add_right, inner_smul_right, inner_smul_right, real_inner_self_eq_norm_sq, real_inner_comm]
  rw [i1, i2]
  have key : ((1 - t) * ‖u‖ ^ 2 + t * ⟪u, v⟫) * (‖v‖ * ‖w‖) - (-((1 - t) * ⟪u, v⟫ + t * ‖v‖ ^ 2)) * (‖u‖ * ‖w‖)
      = ‖w‖ * (‖u‖ * ‖v‖ + ⟪u, v⟫) * ((1 - t) * ‖u‖ + t * ‖v‖) := by ring
  rw [← sub_eq_zero, key, mul_eq_zero, or_iff_right (mul_pos hw0 hlt).ne']
  rcases le_total t 0 with h | h
  · rw [abs_of_nonpos h, abs_of_nonneg (by linarith)]
    constructor <;> intro h <;> linarith
  · rcases eq_or_lt_of_le h with rfl | h
    · simp only [abs_zero, sub_zero, abs_one, zero_mul, one_mul, add_zero]; exact eq_comm
    · have : 1 ≤ t := by nlinarith
      rw [abs_of_pos h, abs_of_nonpos (by linarith)]
      constructor <;> intro h <;> linarith

/-- The distance from a point to a line is the distance to the foot of the perpendicular. -/
theorem infDist_line_eq {X F B C : V} (hF : F ∈ line[ℝ, B, C]) (hperp : ⟪X - F, C - B⟫ = 0) :
    Metric.infDist X line[ℝ, B, C] = dist X F := by
  refine le_antisymm (Metric.infDist_le_dist_of_mem hF) ?_
  rw [Metric.le_infDist ⟨F, hF⟩]
  intro y hy
  obtain ⟨f, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hF
  obtain ⟨t, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hy
  set F := (AffineMap.lineMap B C f : V) with hFd
  have h1 : X - AffineMap.lineMap B C t = (X - F) + (f - t) • (C - B) := by
    simp only [hFd, AffineMap.lineMap_apply, vsub_eq_sub, vadd_eq_add]; module
  have h2 : ‖X - AffineMap.lineMap B C t‖ ^ 2 = ‖X - F‖ ^ 2 + ((f - t) * ‖C - B‖) ^ 2 := by
    rw [h1, norm_add_sq_real, inner_smul_right, hperp, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]; ring
  rw [dist_eq_norm, dist_eq_norm]
  exact le_of_sq_le_sq (by rw [h2]; nlinarith [sq_nonneg ((f - t) * ‖C - B‖)]) (norm_nonneg _)

/-- In an equilateral triangle with side `s` the point `αA + βB + γC` has distance `α s √3 / 2` from the line `BC`. -/
theorem infDist_equilateral {A B C : V} (h1 : dist A B = dist B C) (h2 : dist B C = dist C A) {α β γ : ℝ}
    (hα : 0 ≤ α) (hs : α + β + γ = 1) :
    Metric.infDist (α • A + β • B + γ • C) line[ℝ, B, C] = α * (√3 / 2 * dist B C) := by
  rw [infDist_line_eq (F := (α / 2 + β) • B + (α / 2 + γ) • C)]
  · have e1 : ‖A - C‖ = ‖A - B‖ := by rw [← dist_eq_norm, ← dist_eq_norm, dist_comm A C, ← h2, h1]
    have e2 : ‖C - B‖ = ‖A - B‖ := by rw [← dist_eq_norm, ← dist_eq_norm, dist_comm C B, h1]
    have e3 : ⟪A - B, C - B⟫ = ‖A - B‖ ^ 2 / 2 := by
      have := norm_sub_sq_real (A - B) (C - B)
      rw [sub_sub_sub_cancel_right, e1, e2] at this; linarith
    have h3 : α • A + β • B + γ • C - ((α / 2 + β) • B + (α / 2 + γ) • C)
        = α • ((A - B) - (1 / 2 : ℝ) • (C - B)) := by module
    rw [dist_eq_norm, h3, norm_smul, Real.norm_of_nonneg hα, ← h1, dist_eq_norm]
    congr 1
    rw [← sq_eq_sq₀ (norm_nonneg _) (by positivity), norm_sub_sq_real, inner_smul_right, e3, norm_smul, e2, mul_pow,
      mul_pow, div_pow, Real.sq_sqrt (by norm_num)]
    norm_num; ring
  · rw [show (α / 2 + β) • B + (α / 2 + γ) • C = AffineMap.lineMap B C (α / 2 + γ) by
      rw [AffineMap.lineMap_apply, vsub_eq_sub, vadd_eq_add, show α / 2 + β = 1 - (α / 2 + γ) by linarith]; module]
    exact AffineMap.lineMap_mem_affineSpan_pair _ _ _
  · have e1 : ‖A - C‖ = ‖A - B‖ := by rw [← dist_eq_norm, ← dist_eq_norm, dist_comm A C, ← h2, h1]
    have e2 : ‖C - B‖ = ‖A - B‖ := by rw [← dist_eq_norm, ← dist_eq_norm, dist_comm C B, h1]
    have e3 : ⟪A - B, C - B⟫ = ‖A - B‖ ^ 2 / 2 := by
      have := norm_sub_sq_real (A - B) (C - B)
      rw [sub_sub_sub_cancel_right, e1, e2] at this; linarith
    have h3 : α • A + β • B + γ • C - ((α / 2 + β) • B + (α / 2 + γ) • C)
        = α • ((A - B) - (1 / 2 : ℝ) • (C - B)) := by module
    rw [h3, real_inner_smul_left, inner_sub_left, real_inner_smul_left, real_inner_self_eq_norm_sq, e3, e2]; ring

/-- Q852183, **Viviani's theorem**: for every point `X` of an equilateral triangle `ABC` (interior or on a side), the
sum of the distances from `X` to the three side lines is the altitude of the triangle, which is `√3 / 2` times the
side. -/
theorem viviani {A B C X : V} (h1 : dist A B = dist B C) (h2 : dist B C = dist C A)
    (hX : X ∈ convexHull ℝ {A, B, C}) :
    Metric.infDist X line[ℝ, B, C] + Metric.infDist X line[ℝ, C, A] + Metric.infDist X line[ℝ, A, B]
      = Metric.infDist A line[ℝ, B, C] ∧ Metric.infDist A line[ℝ, B, C] = √3 / 2 * dist A B := by
  have hA : Metric.infDist A line[ℝ, B, C] = √3 / 2 * dist A B := by
    have := infDist_equilateral h1 h2 (α := 1) (β := 0) (γ := 0) zero_le_one (by norm_num)
    simpa [h1] using this
  refine ⟨?_, hA⟩
  rw [convexHull_insert ⟨B, by simp⟩, mem_convexJoin] at hX
  obtain ⟨a, ha, y, hy, hX⟩ := hX
  rw [Set.mem_singleton_iff.1 ha] at hX
  rw [convexHull_pair] at hy
  obtain ⟨b, c, hb, hc, hbc, rfl⟩ := hy
  obtain ⟨p, q, hp, hq, hpq, rfl⟩ := hX
  have e0 : p • A + q • (b • B + c • C) = p • A + (q * b) • B + (q * c) • C := by module
  have hs : p + q * b + q * c = 1 := by rw [add_assoc, ← mul_add, hbc]; linarith
  have g1 := infDist_equilateral h1 h2 hp hs
  have g2 := infDist_equilateral (A := B) (B := C) (C := A) h2 (h1.trans h2).symm (mul_nonneg hq hb)
    (β := q * c) (γ := p) (by linarith)
  have g3 := infDist_equilateral (A := C) (B := A) (C := B) (h1.trans h2).symm h1 (mul_nonneg hq hc)
    (β := p) (γ := q * b) (by linarith)
  rw [e0, g1, show p • A + (q * b) • B + (q * c) • C = (q * b) • B + (q * c) • C + p • A by abel, g2,
    show (q * b) • B + (q * c) • C + p • A = (q * c) • C + p • A + (q * b) • B by abel, g3, hA, ← h2, h1]
  linear_combination (√3 / 2 * dist B C) * hs

/-- Q15844093, **Van Schooten's theorem**: let `ABC` be equilateral and let `X` be a point of its circumcircle on the
arc `BC` that does not contain `A` (so `A` and `X` are on opposite sides of the line `BC`). Then `XA = XB + XC`. -/
theorem van_schooten {A B C X : P} (hne : B ≠ C) (h1 : dist A B = dist B C) (h2 : dist B C = dist C A)
    (hc : Cospherical ({A, B, C, X} : Set P)) (hX : line[ℝ, B, C].SOppSide A X) :
    dist X A = dist X B + dist X C := by
  obtain ⟨O, R, hO⟩ := hc
  obtain ⟨M, hM, hbt⟩ := hX.exists_sbtw
  have hA := hO A (by simp)
  have hB := hO B (by simp)
  have hC := hO C (by simp)
  have hX' := hO X (by simp)
  have hMR : dist M O < R := by simpa [hA, hX'] using hbt.dist_lt_max_dist O
  have hcol : Collinear ℝ ({B, M, C} : Set P) := by
    rw [Set.insert_comm]; exact (collinear_insert_iff_of_mem_affineSpan hM).2 (collinear_pair ℝ B C)
  have hbt2 : Sbtw ℝ B M C := hcol.sbtw_of_dist_eq_of_dist_lt hB hMR hC hne
  have hP := mul_dist_add_mul_dist_eq_mul_dist_of_cospherical (a := A) (b := B) (c := X) (d := C) (p := M)
    ⟨O, R, fun x hx => hO x (by simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hx ⊢; tauto)⟩
    hbt.angle₁₂₃_eq_pi hbt2.angle₁₂₃_eq_pi
  rw [← h2, h1, dist_comm B X, dist_comm A X] at hP
  have hpos := dist_pos.2 hne
  apply mul_right_cancel₀ hpos.ne'
  linarith

/-- Q15844093, **Van Schooten's theorem** without choosing the arc: for every point `X` of the circumcircle (centre `O`)
of an equilateral triangle `ABC` in the plane, the largest of the distances `XA, XB, XC` is the sum of the two
others. -/
theorem van_schooten_max {A B C X O : EuclideanSpace ℝ (Fin 2)} (hne : A ≠ B) (h1 : dist A B = dist B C)
    (h2 : dist B C = dist C A) (hA : dist A O = dist X O) (hB : dist B O = dist X O) (hC : dist C O = dist X O) :
    2 * max (max (dist X A) (dist X B)) (dist X C) = dist X A + dist X B + dist X C := by
  have hd : ∀ Y Z : EuclideanSpace ℝ (Fin 2), dist Y Z ^ 2 = (Y 0 - Z 0) ^ 2 + (Y 1 - Z 1) ^ 2 := by
    intro Y Z
    rw [EuclideanSpace.dist_eq, Real.sq_sqrt (by positivity)]; simp [Fin.sum_univ_two, Real.dist_eq, sq_abs]
  have q1 := congrArg (· ^ 2) h1
  have q2 := congrArg (· ^ 2) h2
  have q3 := congrArg (· ^ 2) hA
  have q4 := congrArg (· ^ 2) hB
  have q5 := congrArg (· ^ 2) hC
  have q6 : 0 < dist A B ^ 2 := by have := dist_pos.2 hne; positivity
  have ha := hd X A
  have hb := hd X B
  have hc := hd X C
  simp only [hd] at q1 q2 q3 q4 q5 q6
  -- coordinates relative to the centre
  obtain ⟨a, ha0⟩ : ∃ a, A 0 = a + O 0 := ⟨A 0 - O 0, by ring⟩
  obtain ⟨a', ha1⟩ : ∃ a, A 1 = a + O 1 := ⟨A 1 - O 1, by ring⟩
  obtain ⟨b, hb0⟩ : ∃ a, B 0 = a + O 0 := ⟨B 0 - O 0, by ring⟩
  obtain ⟨b', hb1⟩ : ∃ a, B 1 = a + O 1 := ⟨B 1 - O 1, by ring⟩
  obtain ⟨c, hc0⟩ : ∃ a, C 0 = a + O 0 := ⟨C 0 - O 0, by ring⟩
  obtain ⟨c', hc1⟩ : ∃ a, C 1 = a + O 1 := ⟨C 1 - O 1, by ring⟩
  obtain ⟨p, hp0⟩ : ∃ a, X 0 = a + O 0 := ⟨X 0 - O 0, by ring⟩
  obtain ⟨p', hp1⟩ : ∃ a, X 1 = a + O 1 := ⟨X 1 - O 1, by ring⟩
  simp only [ha0, ha1, hb0, hb1, hc0, hc1, hp0, hp1, add_sub_cancel_right, add_sub_add_right_eq_sub]
    at ha hb hc q1 q2 q3 q4 q5 q6
  clear ha0 ha1 hb0 hb1 hc0 hc1 hp0 hp1 h1 h2 hA hB hC hd hne
  obtain ⟨R, hR⟩ : ∃ R, R = p ^ 2 + p' ^ 2 := ⟨_, rfl⟩
  rw [← hR] at q3 q4 q5
  have k1 : b * c + b' * c' = a * b + a' * b' := by linarith
  have k2 : c * a + c' * a' = a * b + a' * b' := by linarith
  obtain ⟨m, hm⟩ : ∃ m, m = a * b + a' * b' := ⟨_, rfl⟩
  rw [← hm] at k1 k2
  have hRm : 0 < R - m := by rw [hm]; linarith
  -- the vectors a, b, c are in a plane
  have gram : (R - m) ^ 2 * (R + 2 * m) = 0 := by
    have : (a ^ 2 + a' ^ 2) * (b ^ 2 + b' ^ 2) * (c ^ 2 + c' ^ 2)
        + 2 * (a * b + a' * b') * (b * c + b' * c') * (c * a + c' * a')
        - (a ^ 2 + a' ^ 2) * (b * c + b' * c') ^ 2 - (b ^ 2 + b' ^ 2) * (c * a + c' * a') ^ 2
        - (c ^ 2 + c' ^ 2) * (a * b + a' * b') ^ 2 = 0 := by ring
    rw [q3, q4, q5, k1, k2, ← hm] at this
    linear_combination this
  have hm2 : R + 2 * m = 0 := (mul_eq_zero.1 gram).resolve_left (by positivity)
  have hsum : (a + b + c) ^ 2 + (a' + b' + c') ^ 2 = 0 := by
    linear_combination q3 + q4 + q5 + 2 * k1 + 2 * k2 - 2 * hm + 3 * hm2
  rw [add_eq_zero_iff_of_nonneg (sq_nonneg _) (sq_nonneg _), pow_eq_zero_iff two_ne_zero,
    pow_eq_zero_iff two_ne_zero] at hsum
  obtain ⟨hs1, hs2⟩ := hsum
  obtain ⟨u, hu⟩ : ∃ u, u = p * a + p' * a' := ⟨_, rfl⟩
  obtain ⟨v, hv⟩ : ∃ u, u = p * b + p' * b' := ⟨_, rfl⟩
  have hw : p * c + p' * c' = -u - v := by rw [hu, hv]; linear_combination p * hs1 + p' * hs2
  have gram2 : R * (R ^ 2 * 3 / 4 - (u ^ 2 + v ^ 2 + u * v)) = 0 := by
    have : (p ^ 2 + p' ^ 2) * (a ^ 2 + a' ^ 2) * (b ^ 2 + b' ^ 2)
        + 2 * (p * a + p' * a') * (p * b + p' * b') * (a * b + a' * b')
        - (p ^ 2 + p' ^ 2) * (a * b + a' * b') ^ 2 - (a ^ 2 + a' ^ 2) * (p * b + p' * b') ^ 2
        - (b ^ 2 + b' ^ 2) * (p * a + p' * a') ^ 2 = 0 := by ring
    rw [← hR, q3, q4, ← hm, ← hu, ← hv] at this
    rw [show m = -R / 2 by linarith] at this
    linear_combination this
  have hRpos : 0 < R := by linarith
  have g := (mul_eq_zero.1 gram2).resolve_left hRpos.ne'
  have sa : dist X A ^ 2 = 2 * R - 2 * u := by rw [ha, hu]; linear_combination q3 - hR
  have sb : dist X B ^ 2 = 2 * R - 2 * v := by rw [hb, hv]; linear_combination q4 - hR
  have sc : dist X C ^ 2 = 2 * R + 2 * u + 2 * v := by rw [hc]; linear_combination q5 - hR - 2 * hw
  have x0 : 0 ≤ dist X A := dist_nonneg
  have y0 : 0 ≤ dist X B := dist_nonneg
  have z0 : 0 ≤ dist X C := dist_nonneg
  generalize dist X A = x at *
  generalize dist X B = y at *
  generalize dist X C = z at *
  have heron : (x + y + z) * ((x + y - z) * ((x - y + z) * (-x + y + z))) = 0 := by
    have : (x + y + z) * ((x + y - z) * ((x - y + z) * (-x + y + z)))
        = (x ^ 2 + y ^ 2 + z ^ 2) ^ 2 - 2 * ((x ^ 2) ^ 2 + (y ^ 2) ^ 2 + (z ^ 2) ^ 2) := by ring
    rw [this, sa, sb, sc]
    linear_combination 16 * g
  rcases mul_eq_zero.1 heron with h | h
  · have : x = 0 := by linarith
    have : y = 0 := by linarith
    have : z = 0 := by linarith
    subst_vars; simp
  rcases mul_eq_zero.1 h with h | h
  · rw [max_eq_right (max_le (by linarith) (by linarith))]; linarith
  rcases mul_eq_zero.1 h with h | h
  · rw [max_eq_left (le_trans (by linarith) (le_max_right x y)), max_eq_right (by linarith)]; linarith
  · rw [max_eq_left (le_trans (by linarith) (le_max_left x y)), max_eq_left (by linarith)]; linarith

end Euclidean

end Thousand.GeometryElementary
