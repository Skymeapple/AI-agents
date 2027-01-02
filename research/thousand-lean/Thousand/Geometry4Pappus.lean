import Mathlib.Analysis.SpecialFunctions.PolarCoord
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.LinearAlgebra.CrossProduct
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Tactic

/-! # Pappus's centroid theorems -/

namespace Thousand.PappusCentroid

open MeasureTheory Set

/-- The solid of revolution: the region `S` of the half-plane with the coordinates `(r, z)` is rotated about the `z`-axis. -/
def solid (S : Set (ℝ × ℝ)) : Set ((ℝ × ℝ) × ℝ) := {p | (√(p.1.1 ^ 2 + p.1.2 ^ 2), p.2) ∈ S}

theorem lintegral_radial {f : ℝ → ENNReal} (hf : Measurable f) :
    ∫⁻ p : ℝ × ℝ, f (√(p.1 ^ 2 + p.2 ^ 2)) = ENNReal.ofReal (2 * Real.pi) * ∫⁻ r in Ioi (0 : ℝ), ENNReal.ofReal r * f r := by
  rw [← lintegral_comp_polarCoord_symm]
  have h : ∀ p ∈ polarCoord.target, ENNReal.ofReal p.1 • f (√((polarCoord.symm p).1 ^ 2 + (polarCoord.symm p).2 ^ 2)) = ENNReal.ofReal p.1 * f p.1 := by
    intro p hp
    have hp1 : 0 < p.1 := hp.1
    have : (polarCoord.symm p).1 ^ 2 + (polarCoord.symm p).2 ^ 2 = p.1 ^ 2 := by
      simp only [polarCoord_symm_apply]; linear_combination p.1 ^ 2 * Real.sin_sq_add_cos_sq p.2
    rw [this, Real.sqrt_sq hp1.le, smul_eq_mul]
  rw [setLIntegral_congr_fun polarCoord.open_target.measurableSet h]
  have hm : Measurable fun r : ℝ => ENNReal.ofReal r * f r := ENNReal.measurable_ofReal.mul hf
  rw [show polarCoord.target = Ioi (0 : ℝ) ×ˢ Ioo (-Real.pi) Real.pi from rfl, Measure.volume_eq_prod, ← Measure.prod_restrict,
    lintegral_prod (fun p : ℝ × ℝ => ENNReal.ofReal p.1 * f p.1) (hm.comp measurable_fst).aemeasurable]
  simp only [lintegral_const, Measure.restrict_apply MeasurableSet.univ, univ_inter, Real.volume_Ioo]
  rw [lintegral_mul_const _ hm, mul_comm, show Real.pi - -Real.pi = 2 * Real.pi by ring]

/-- The volume of a solid of revolution, without assumptions on the region except that it is measurable and lies in the half-plane. -/
theorem volume_solid {S : Set (ℝ × ℝ)} (hS : MeasurableSet S) (h0 : ∀ p ∈ S, 0 ≤ p.1) :
    volume (solid S) = ENNReal.ofReal (2 * Real.pi) * ∫⁻ p in S, ENNReal.ofReal p.1 := by
  have hmap : Measurable fun p : (ℝ × ℝ) × ℝ => (√(p.1.1 ^ 2 + p.1.2 ^ 2), p.2) := by fun_prop
  have hsolid : MeasurableSet (solid S) := hmap hS
  have hind : Measurable fun q : ℝ × ℝ => S.indicator (fun _ => (1 : ENNReal)) q := measurable_const.indicator hS
  rw [Measure.volume_eq_prod, Measure.prod_apply_symm hsolid]
  have e : ∀ z : ℝ, volume ((fun x : ℝ × ℝ => (x, z)) ⁻¹' solid S) =
      ENNReal.ofReal (2 * Real.pi) * ∫⁻ r, S.indicator (fun p => ENNReal.ofReal p.1) (r, z) := by
    intro z
    have hz : Measurable fun r : ℝ => S.indicator (fun _ => (1 : ENNReal)) (r, z) := hind.comp (measurable_id.prodMk measurable_const)
    have h1 : MeasurableSet ((fun x : ℝ × ℝ => (x, z)) ⁻¹' solid S) := (measurable_id.prodMk measurable_const) hsolid
    rw [← lintegral_indicator_one h1, show (((fun x : ℝ × ℝ => (x, z)) ⁻¹' solid S).indicator 1 : ℝ × ℝ → ENNReal) =
      fun p => S.indicator (fun _ => (1 : ENNReal)) (√(p.1 ^ 2 + p.2 ^ 2), z) from rfl, lintegral_radial hz]
    congr 1
    rw [← lintegral_indicator measurableSet_Ioi]
    congr 1; funext r
    by_cases hr : 0 < r
    · rw [indicator_of_mem (show r ∈ Ioi (0 : ℝ) from hr)]
      by_cases hm : (r, z) ∈ S <;> simp [hm]
    · rw [indicator_of_notMem (show r ∉ Ioi (0 : ℝ) from hr)]
      by_cases hm : (r, z) ∈ S
      · rw [indicator_of_mem hm, ENNReal.ofReal_of_nonpos (not_lt.1 hr)]
      · rw [indicator_of_notMem hm]
  simp_rw [e]
  have hmeas : Measurable (S.indicator fun p : ℝ × ℝ => ENNReal.ofReal p.1) := (ENNReal.measurable_ofReal.comp measurable_fst).indicator hS
  rw [lintegral_const_mul _ (hmeas.lintegral_prod_left'), ← lintegral_prod_symm' _ hmeas, ← Measure.volume_eq_prod, lintegral_indicator hS]

/-- The first coordinate of the centroid of a region: its distance from the axis. -/
noncomputable def centroidDist (S : Set (ℝ × ℝ)) : ℝ := (∫ p in S, p.1) / (volume S).toReal

/-- **Pappus's centroid theorem** for volumes: the volume of the solid that arises if a plane region `S` is rotated about an axis in its plane that does not cross it is the area of `S`
times the length `2 π R` of the way of its centroid. -/
theorem pappus_volume {S : Set (ℝ × ℝ)} (hS : MeasurableSet S) (h0 : ∀ p ∈ S, 0 ≤ p.1) (hpos : volume S ≠ 0) (hfin : volume S ≠ ⊤) (hint : IntegrableOn (fun p => p.1) S) :
    (volume (solid S)).toReal = (volume S).toReal * (2 * Real.pi * centroidDist S) := by
  have h1 : 0 < (volume S).toReal := ENNReal.toReal_pos hpos hfin
  rw [volume_solid hS h0, ENNReal.toReal_mul, ENNReal.toReal_ofReal (by positivity), ← integral_eq_lintegral_of_nonneg_ae
    ((ae_restrict_iff' hS).2 (Filter.Eventually.of_forall h0)) hint.aestronglyMeasurable, centroidDist]
  field_simp

/-! ### Surfaces -/

/-- The length of a vector in the coordinate space. -/
noncomputable def len (v : Fin 3 → ℝ) : ℝ := √(∑ i, v i ^ 2)

/-- The area of the parametrized surface `X s θ`, `a ≤ s ≤ b`, `c ≤ θ ≤ d`: the integral of the length of the cross product of the partial derivatives. -/
noncomputable def surfaceArea (X : ℝ → ℝ → Fin 3 → ℝ) (a b c d : ℝ) : ℝ :=
  ∫ s in a..b, ∫ θ in c..d, len (crossProduct (deriv (fun s => X s θ) s) (deriv (X s) θ))

/-- The surface that arises if the curve `(r, z)` of the half-plane is rotated about the `z`-axis. -/
noncomputable def revolution (r z : ℝ → ℝ) (s θ : ℝ) : Fin 3 → ℝ := ![r s * Real.cos θ, r s * Real.sin θ, z s]

/-- The length of a curve. -/
noncomputable def arcLength (r z : ℝ → ℝ) (a b : ℝ) : ℝ := ∫ s in a..b, √(deriv r s ^ 2 + deriv z s ^ 2)

/-- The distance of the centroid of a curve from the axis. -/
noncomputable def curveCentroidDist (r z : ℝ → ℝ) (a b : ℝ) : ℝ := (∫ s in a..b, r s * √(deriv r s ^ 2 + deriv z s ^ 2)) / arcLength r z a b

/-- Q845088, **Pappus's centroid theorem** for surfaces: the area of the surface that arises if a plane curve is rotated about an axis in its plane that does not cross it is the length of the curve times the length
`2 π R` of the way of its centroid. -/
theorem pappus_surface {r z : ℝ → ℝ} (hr : Differentiable ℝ r) (hz : Differentiable ℝ z) {a b : ℝ} (hab : a ≤ b) (h0 : ∀ s ∈ Icc a b, 0 ≤ r s) (hL : arcLength r z a b ≠ 0) :
    surfaceArea (revolution r z) a b 0 (2 * Real.pi) = arcLength r z a b * (2 * Real.pi * curveCentroidDist r z a b) := by
  have key : ∀ s ∈ uIcc a b, ∫ θ in (0 : ℝ)..2 * Real.pi, len (crossProduct (deriv (fun s => revolution r z s θ) s) (deriv (revolution r z s) θ)) =
      2 * Real.pi * (r s * √(deriv r s ^ 2 + deriv z s ^ 2)) := by
    intro s hs
    rw [uIcc_of_le hab] at hs
    have h : ∀ θ, len (crossProduct (deriv (fun s => revolution r z s θ) s) (deriv (revolution r z s) θ)) = r s * √(deriv r s ^ 2 + deriv z s ^ 2) := by
      intro θ
      have d1 : HasDerivAt (fun s => revolution r z s θ) ![deriv r s * Real.cos θ, deriv r s * Real.sin θ, deriv z s] s := by
        rw [hasDerivAt_pi]; intro i; fin_cases i
        · exact (hr s).hasDerivAt.mul_const _
        · exact (hr s).hasDerivAt.mul_const _
        · exact (hz s).hasDerivAt
      have d2 : HasDerivAt (revolution r z s) ![r s * -Real.sin θ, r s * Real.cos θ, 0] θ := by
        rw [hasDerivAt_pi]; intro i; fin_cases i
        · exact (Real.hasDerivAt_cos θ).const_mul _
        · exact (Real.hasDerivAt_sin θ).const_mul _
        · exact hasDerivAt_const _ _
      rw [d1.deriv, d2.deriv, len, ← Real.sqrt_sq (h0 s hs), ← Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (h0 s hs)]
      congr 1
      simp [cross_apply, Fin.sum_univ_three]
      linear_combination (r s ^ 2 * deriv z s ^ 2 + (r s * deriv r s) ^ 2 * (Real.sin θ ^ 2 + Real.cos θ ^ 2 + 1)) * Real.sin_sq_add_cos_sq θ
    simp_rw [h]
    rw [intervalIntegral.integral_const, smul_eq_mul, sub_zero]
  rw [surfaceArea, intervalIntegral.integral_congr key, intervalIntegral.integral_const_mul, curveCentroidDist]
  field_simp

end Thousand.PappusCentroid
