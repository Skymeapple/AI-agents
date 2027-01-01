import Mathlib

/-!
# Usual forms of theorems that Mathlib has in another form

The disintegration theorem for a map, and the theorem on alternate interior angles with unoriented angles.
-/

open MeasureTheory ProbabilityTheory Set

namespace Thousand.Matched

section Disintegration

set_option linter.unusedSectionVars false

variable {X Y : Type*} [MeasurableSpace X] [StandardBorelSpace X] [MeasurableSpace Y] [StandardBorelSpace Y]
  {μ : Measure Y} {π : Y → X}

/-- The set of the pairs `(x, y)` with `π y ≠ x` is measurable. -/
theorem measurableSet_offGraph (hπ : Measurable π) : MeasurableSet {p : X × Y | π p.2 ≠ p.1} :=
  (measurableSet_eq_fun (hπ.comp measurable_snd) measurable_fst).compl

/-- A kernel that is concentrated on the fibres of `π` and integrates to `μ` gives the law of `(π y, y)`. -/
theorem compProd_eq [IsFiniteMeasure μ] (hπ : Measurable π) {κ : Kernel X Y} [IsFiniteKernel κ]
    (h1 : ∀ᵐ x ∂μ.map π, κ x (π ⁻¹' {x})ᶜ = 0)
    (h2 : ∀ A, MeasurableSet A → μ A = ∫⁻ x, κ x A ∂μ.map π) :
    μ.map (fun y => (π y, y)) = μ.map π ⊗ₘ κ := by
  have hg : Measurable fun y => (π y, y) := hπ.prodMk measurable_id
  ext s hs
  rw [Measure.map_apply hg hs, Measure.compProd_apply hs, h2 _ (hg hs)]
  refine lintegral_congr_ae ?_
  filter_upwards [h1] with x hx
  refine measure_congr ?_
  have h3 : ∀ᵐ y ∂κ x, π y = x := by
    rw [ae_iff]; exact hx
  filter_upwards [h3] with y hy
  change (π y, y) ∈ s ↔ (x, y) ∈ s
  rw [hy]

/-- Q5282247, **disintegration theorem**: let `X` and `Y` be standard Borel spaces, `μ` a finite measure on `Y`,
`π : Y → X` measurable and `ν = π_* μ`. Then there is a family `κ x`, `x ∈ X`, of probability measures on `Y`,
depending measurably on `x`, such that `κ x` is concentrated on the fibre `π⁻¹ x` for `ν`-almost all `x` and
`∫ f dμ = ∫ (∫ f dκ x) dν(x)` for every measurable `f ≥ 0`. It is unique: every family of finite
measures (a finite kernel) that is concentrated on the fibres and satisfies the formula for indicator functions agrees
with `κ` for `ν`-almost all `x`. -/
theorem disintegration [Nonempty Y] [IsFiniteMeasure μ] (hπ : Measurable π) :
    ∃ κ : Kernel X Y, IsMarkovKernel κ ∧ (∀ᵐ x ∂μ.map π, κ x (π ⁻¹' {x})ᶜ = 0) ∧
      (∀ f : Y → ENNReal, Measurable f → ∫⁻ y, f y ∂μ = ∫⁻ x, ∫⁻ y, f y ∂κ x ∂μ.map π) ∧
      ∀ κ' : Kernel X Y, IsFiniteKernel κ' → (∀ᵐ x ∂μ.map π, κ' x (π ⁻¹' {x})ᶜ = 0) →
        (∀ A, MeasurableSet A → μ A = ∫⁻ x, κ' x A ∂μ.map π) → ∀ᵐ x ∂μ.map π, κ' x = κ x := by
  have hg : Measurable fun y => (π y, y) := hπ.prodMk measurable_id
  have key : μ.map π ⊗ₘ condDistrib id π μ = μ.map (fun y => (π y, y)) := compProd_map_condDistrib (μ := μ) (X := π) (Y := id) hπ.aemeasurable aemeasurable_id
  refine ⟨condDistrib id π μ, inferInstance, ?_, ?_, ?_⟩
  · have h0 : (μ.map π ⊗ₘ condDistrib id π μ) {p : X × Y | π p.2 ≠ p.1} = 0 := by
      rw [key, Measure.map_apply hg (measurableSet_offGraph hπ)]
      simp
    have h1 : ∀ᵐ p ∂(μ.map π ⊗ₘ condDistrib id π μ), π p.2 = p.1 := by
      rw [ae_iff]; exact h0
    filter_upwards [Measure.ae_ae_of_ae_compProd h1] with x hx
    exact ae_iff.1 hx
  · intro f hf
    have h1 : ∫⁻ y, f y ∂μ = ∫⁻ p, f p.2 ∂μ.map (fun y => (π y, y)) := by
      exact (lintegral_map (hf.comp measurable_snd) hg).symm
    rw [h1, ← key]
    exact Measure.lintegral_compProd (f := fun p : X × Y => f p.2) (hf.comp measurable_snd)
  · intro κ' _ h1 h2
    have := condDistrib_ae_eq_of_measure_eq_compProd (μ := μ) (X := π) (Y := id) hπ.aemeasurable
      aemeasurable_id (κ := κ') (compProd_eq hπ h1 h2)
    filter_upwards [this] with x hx
    exact hx.symm

end Disintegration

section Angles

open InnerProductGeometry EuclideanGeometry

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P] [NormedAddTorsor V P]

/-- Adding a multiple of `w` to a vector that is not parallel to `w` changes the angle with `w`. -/
theorem eq_zero_of_angle_eq {v w : V} {c : ℝ} (hw : w ≠ 0) (hv : ∀ r : ℝ, v ≠ r • w)
    (h : InnerProductGeometry.angle (v + c • w) w = InnerProductGeometry.angle v w) : c = 0 := by
  have hv0 : v ≠ 0 := by simpa using hv 0
  have hv' : v + c • w ≠ 0 := fun h0 => hv (-c) (by rw [neg_smul]; exact eq_neg_of_add_eq_zero_left h0)
  have h1 := congrArg Real.cos h
  rw [cos_angle, cos_angle, div_eq_div_iff (by positivity) (by positivity)] at h1
  have hwn : 0 < ‖w‖ := norm_pos_iff.2 hw
  have hvn : 0 < ‖v‖ := norm_pos_iff.2 hv0
  have hvn' : 0 < ‖v + c • w‖ := norm_pos_iff.2 hv'
  set p := inner ℝ v w with hp
  have hq : inner ℝ (v + c • w) w = p + c * ‖w‖ ^ 2 := by
    rw [inner_add_left, real_inner_smul_left, real_inner_self_eq_norm_sq]
  have hn : ‖v + c • w‖ ^ 2 = ‖v‖ ^ 2 + 2 * c * p + c ^ 2 * ‖w‖ ^ 2 := by
    rw [norm_add_sq_real, real_inner_smul_right, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]; ring
  rw [hq] at h1
  have h2 : (p + c * ‖w‖ ^ 2) * ‖v‖ = p * ‖v + c • w‖ := by
    have : ((p + c * ‖w‖ ^ 2) * ‖v‖) * ‖w‖ = (p * ‖v + c • w‖) * ‖w‖ := by linarith
    exact mul_right_cancel₀ hwn.ne' this
  have hcs : p ^ 2 < (‖v‖ * ‖w‖) ^ 2 := by
    have h3 : |p| < ‖v‖ * ‖w‖ := by
      refine lt_of_le_of_ne (abs_real_inner_le_norm v w) fun h0 => ?_
      have h4 := (abs_real_inner_div_norm_mul_norm_eq_one_iff w v).1 (by
        rw [real_inner_comm, abs_div, ← hp, h0, abs_of_pos (by positivity), mul_comm, div_self (by positivity)])
      obtain ⟨-, r, -, hr⟩ := h4
      exact hv r hr
    nlinarith [abs_nonneg p, sq_abs p]
  have h3 : c * (2 * p + c * ‖w‖ ^ 2) * (p ^ 2 - (‖v‖ * ‖w‖) ^ 2) = 0 := by
    have := congrArg (· ^ 2) h2
    simp only [mul_pow, hn] at this
    linear_combination -this
  rcases mul_eq_zero.1 h3 with h4 | h4
  · rcases mul_eq_zero.1 h4 with h5 | h5
    · exact h5
    · have h6 : p * (‖v‖ + ‖v + c • w‖) = 0 := by
        have : p + c * ‖w‖ ^ 2 = -p := by linarith
        rw [this] at h2; linarith
      have h7 : p = 0 := (mul_eq_zero.1 h6).resolve_right (by positivity)
      rw [h7] at h5
      have : c * ‖w‖ ^ 2 = 0 := by linarith
      exact (mul_eq_zero.1 this).resolve_right (by positivity)
  · linarith

/-- Q1347094, **alternate interior angles theorem**, with its converse: let the line through `B ≠ C` be a transversal
of the lines `A B` and `C D`, with `A` and `D` strictly on opposite sides of it. Then the lines `A B` and `C D` are
parallel if and only if the alternate interior angles `A B C` and `B C D` are equal. (Unoriented angles between `0` and
`π`, in a Euclidean space of any dimension.) -/
theorem alternate_interior_angles {A B C D : P} (hBC : B ≠ C) (h : line[ℝ, B, C].SOppSide A D) :
    line[ℝ, A, B].Parallel line[ℝ, C, D] ↔ ∠ A B C = ∠ B C D := by
  have hBl : B ∈ line[ℝ, B, C] := left_mem_affineSpan_pair ℝ B C
  obtain ⟨hA, hD, E, hE, hray⟩ := (AffineSubspace.sOppSide_iff_exists_left hBl).1 h
  have hv0 : A -ᵥ B ≠ 0 := fun h0 => hA (by rw [vsub_eq_zero_iff_eq.1 h0]; exact hBl)
  have hED : E -ᵥ D ≠ 0 := fun h0 => hD (by rw [← vsub_eq_zero_iff_eq.1 h0]; exact hE)
  obtain ⟨r, hr, hrE⟩ := hray.exists_pos_left hv0 hED
  have hw : C -ᵥ B ≠ 0 := vsub_ne_zero.2 hBC.symm
  have hv : ∀ t : ℝ, A -ᵥ B ≠ t • (C -ᵥ B) := fun t ht => hA (by
    rw [← vsub_vadd A B, ht]; exact AffineMap.lineMap_mem_affineSpan_pair t B C)
  obtain ⟨t, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hE
  have hDC : D -ᵥ C = -(r • (A -ᵥ B + ((1 - t) / r) • (C -ᵥ B))) := by
    have h1 : D -ᵥ C = (AffineMap.lineMap B C t -ᵥ B) - (C -ᵥ B) - (AffineMap.lineMap B C t -ᵥ D) := by
      rw [vsub_sub_vsub_cancel_right, vsub_sub_vsub_cancel_left]
    rw [h1, ← hrE, AffineMap.lineMap_vsub_left, smul_add, smul_smul, mul_div_cancel₀ _ hr.ne']
    module
  have hang : ∠ B C D = InnerProductGeometry.angle (A -ᵥ B + ((1 - t) / r) • (C -ᵥ B)) (C -ᵥ B) := by
    rw [EuclideanGeometry.angle, hDC, ← neg_vsub_eq_vsub_rev C B, InnerProductGeometry.angle_neg_neg,
      InnerProductGeometry.angle_smul_right_of_pos _ _ hr, InnerProductGeometry.angle_comm]
  rw [hang, EuclideanGeometry.angle, AffineSubspace.affineSpan_pair_parallel_iff_exists_unit_smul', hDC]
  have hrv : (1 - t) / r = 0 → ∃ z : ℝˣ, z • (B -ᵥ A) =
      -(r • (A -ᵥ B + ((1 - t) / r) • (C -ᵥ B))) := fun h0 => ⟨Units.mk0 r hr.ne', by
    rw [h0, zero_smul, add_zero, Units.smul_mk0, ← neg_vsub_eq_vsub_rev A B, smul_neg]⟩
  constructor
  · rintro ⟨z, hz⟩
    have h1 : ((z : ℝ) - r) • (A -ᵥ B) = (r * ((1 - t) / r)) • (C -ᵥ B) := by
      rw [Units.smul_def, ← neg_vsub_eq_vsub_rev A B, smul_neg, neg_inj, smul_add, smul_smul] at hz
      rw [sub_smul, hz]; abel
    have h2 : (z : ℝ) - r = 0 := by
      by_contra h3
      refine hv (((z : ℝ) - r)⁻¹ * (r * ((1 - t) / r))) ?_
      rw [mul_smul, ← h1, smul_smul, inv_mul_cancel₀ h3, one_smul]
    rw [h2, zero_smul] at h1
    have h3 := (smul_eq_zero.1 h1.symm).resolve_right hw
    rw [(mul_eq_zero.1 h3).resolve_left hr.ne', zero_smul, add_zero]
  · intro h1
    exact hrv (eq_zero_of_angle_eq hw hv h1.symm)

end Angles

end Thousand.Matched
