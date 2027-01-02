import Mathlib

/-!
# Change of variables to spherical coordinates in `ℝ³`

Entry 96 of the undergraduate list.
-/

open MeasureTheory Set Real
open scoped ENNReal

namespace Undergrad.Spherical

/-- Spherical coordinates: `(r, φ, θ) ↦ (r sin φ cos θ, r sin φ sin θ, r cos φ)`, where `φ` is the
angle with the third axis and `θ` the longitude. -/
noncomputable def sph (p : ℝ × ℝ × ℝ) : ℝ × ℝ × ℝ :=
  (p.1 * sin p.2.1 * cos p.2.2, p.1 * sin p.2.1 * sin p.2.2, p.1 * cos p.2.1)

/-- The domain `r > 0`, `0 < φ < π`, `-π < θ < π` of spherical coordinates. -/
noncomputable def box : Set (ℝ × ℝ × ℝ) := Ioi 0 ×ˢ Ioo 0 π ×ˢ Ioo (-π) π

lemma measurableSet_box : MeasurableSet box :=
  measurableSet_Ioi.prod (measurableSet_Ioo.prod measurableSet_Ioo)

@[fun_prop] lemma continuous_sph : Continuous sph := by unfold sph; fun_prop

lemma lintegral_polar (g : ℝ × ℝ → ℝ≥0∞) (hg : Measurable g) :
    ∫⁻ p, g p = ∫⁻ r in Ioi (0 : ℝ), ∫⁻ θ in Ioo (-π) π,
      ENNReal.ofReal r * g (r * cos θ, r * sin θ) := by
  rw [← lintegral_comp_polarCoord_symm, polarCoord_target, Measure.volume_eq_prod,
    ← Measure.prod_restrict, lintegral_prod]
  · rfl
  · have : Measurable fun p : ℝ × ℝ => ENNReal.ofReal p.1 • g (p.1 * cos p.2, p.1 * sin p.2) := by
      simp only [smul_eq_mul]; fun_prop
    exact this.aemeasurable

lemma measurable_cyl {f : ℝ × ℝ × ℝ → ℝ≥0∞} (hf : Measurable f) :
    Measurable fun p : ℝ × ℝ => (Ioi (0 : ℝ)).indicator (fun ρ => ∫⁻ θ in Ioo (-π) π,
      ENNReal.ofReal ρ * f (ρ * cos θ, ρ * sin θ, p.1)) p.2 := by
  have h0 : Measurable fun q : (ℝ × ℝ) × ℝ => ENNReal.ofReal q.1.2 *
        f (q.1.2 * cos q.2, q.1.2 * sin q.2, q.1.1) := by fun_prop
  have h : Measurable fun p : ℝ × ℝ => ∫⁻ θ in Ioo (-π) π,
      ENNReal.ofReal p.2 * f (p.2 * cos θ, p.2 * sin θ, p.1) :=
    h0.lintegral_prod_right' (ν := volume.restrict (Ioo (-π) π))
  exact h.indicator (s := {p : ℝ × ℝ | p.2 ∈ Ioi (0 : ℝ)}) (measurable_snd measurableSet_Ioi)

/-- Entry 96, for nonnegative functions: `∫_{ℝ³} f = ∫₀^∞ ∫₀^π ∫_{-π}^π f(sph) r² sin φ dθ dφ dr`
for every measurable `f ≥ 0`. -/
theorem lintegral_spherical {f : ℝ × ℝ × ℝ → ℝ≥0∞} (hf : Measurable f) :
    ∫⁻ x, f x = ∫⁻ r in Ioi (0 : ℝ), ∫⁻ φ in Ioo 0 π, ∫⁻ θ in Ioo (-π) π,
      ENNReal.ofReal (r ^ 2 * sin φ) * f (sph (r, φ, θ)) := by
  -- cylindrical coordinates in the first two variables
  have h1 : ∫⁻ x, f x = ∫⁻ z : ℝ, ∫⁻ ρ in Ioi (0 : ℝ), ∫⁻ θ in Ioo (-π) π,
      ENNReal.ofReal ρ * f (ρ * cos θ, ρ * sin θ, z) := by
    have e := (volume_preserving_prodAssoc (α₁ := ℝ) (β₁ := ℝ) (γ₁ := ℝ))
    rw [← e.lintegral_comp hf, Measure.volume_eq_prod, lintegral_prod_symm' _ (by fun_prop)]
    refine lintegral_congr fun z => ?_
    exact lintegral_polar (fun p => f (p.1, p.2, z)) (by fun_prop)
  -- polar coordinates in the half-plane `(z, ρ)`
  have h2 : ∫⁻ z : ℝ, ∫⁻ ρ in Ioi (0 : ℝ), ∫⁻ θ in Ioo (-π) π,
      ENNReal.ofReal ρ * f (ρ * cos θ, ρ * sin θ, z) =
      ∫⁻ p : ℝ × ℝ, (Ioi (0 : ℝ)).indicator (fun ρ => ∫⁻ θ in Ioo (-π) π,
        ENNReal.ofReal ρ * f (ρ * cos θ, ρ * sin θ, p.1)) p.2 := by
    rw [Measure.volume_eq_prod, lintegral_prod]
    · simp_rw [lintegral_indicator measurableSet_Ioi]
    · exact (measurable_cyl hf).aemeasurable
  rw [h1, h2, lintegral_polar]
  · refine setLIntegral_congr_fun measurableSet_Ioi fun r hr => ?_
    have hr : (0 : ℝ) < r := hr
    -- only `0 < φ < π` contributes
    have hsub : Ioo (0 : ℝ) π ⊆ Ioo (-π) π := Ioo_subset_Ioo_left (by linarith [pi_pos])
    have h3 : ∀ φ ∈ Ioo (-π) π, ENNReal.ofReal r * (Ioi (0 : ℝ)).indicator
        (fun ρ => ∫⁻ θ in Ioo (-π) π,
          ENNReal.ofReal ρ * f (ρ * cos θ, ρ * sin θ, r * cos φ)) (r * sin φ) =
        (Ioo (0 : ℝ) π).indicator (fun φ => ∫⁻ θ in Ioo (-π) π,
          ENNReal.ofReal (r ^ 2 * sin φ) * f (sph (r, φ, θ))) φ := by
      intro φ hφ
      by_cases h : 0 < φ
      · have hs : 0 < sin φ := sin_pos_of_pos_of_lt_pi h hφ.2
        rw [indicator_of_mem (show r * sin φ ∈ Ioi (0 : ℝ) from mul_pos hr hs),
          indicator_of_mem (show φ ∈ Ioo (0 : ℝ) π from ⟨h, hφ.2⟩),
          ← lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
        refine lintegral_congr fun θ => ?_
        rw [← mul_assoc, ← ENNReal.ofReal_mul hr.le]
        congr 2
        ring
      · have hs : sin φ ≤ 0 := sin_nonpos_of_nonpos_of_neg_pi_le (not_lt.1 h) hφ.1.le
        rw [indicator_of_notMem (by simpa using mul_nonpos_of_nonneg_of_nonpos hr.le hs),
          indicator_of_notMem (show φ ∉ Ioo (0 : ℝ) π from fun h' => h h'.1), mul_zero]
    change ∫⁻ φ in Ioo (-π) π, ENNReal.ofReal r * (Ioi (0 : ℝ)).indicator
        (fun ρ => ∫⁻ θ in Ioo (-π) π,
          ENNReal.ofReal ρ * f (ρ * cos θ, ρ * sin θ, r * cos φ)) (r * sin φ) = _
    rw [setLIntegral_congr_fun measurableSet_Ioo h3, lintegral_indicator measurableSet_Ioo,
      Measure.restrict_restrict measurableSet_Ioo, inter_eq_left.2 hsub]
  · exact measurable_cyl hf

/-- The measure `r² sin φ dr dφ dθ` on the domain of spherical coordinates. -/
noncomputable def sphMeasure : Measure (ℝ × ℝ × ℝ) :=
  (volume.restrict box).withDensity fun p => ENNReal.ofReal (p.1 ^ 2 * sin p.2.1)

/-- Entry 96: spherical coordinates send `r² sin φ dr dφ dθ` to Lebesgue measure on `ℝ³`. -/
theorem map_sph : sphMeasure.map sph = volume := by
  refine Measure.ext_of_lintegral _ fun f hf => ?_
  rw [lintegral_map hf continuous_sph.measurable, sphMeasure,
    lintegral_withDensity_eq_lintegral_mul _ (by fun_prop) (by fun_prop), lintegral_spherical hf,
    box, Measure.volume_eq_prod, Measure.volume_eq_prod, ← Measure.prod_restrict,
    ← Measure.prod_restrict, lintegral_prod _ (by fun_prop)]
  refine lintegral_congr fun r => ?_
  rw [lintegral_prod _ (by fun_prop)]
  rfl

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

lemma weight_nonneg {p : ℝ × ℝ × ℝ} (hp : p ∈ box) : 0 ≤ p.1 ^ 2 * sin p.2.1 :=
  mul_nonneg (sq_nonneg _) (sin_pos_of_pos_of_lt_pi hp.2.1.1 hp.2.1.2).le

/-- Entry 96, **change of variables to spherical coordinates**, for functions with values in a
normed space: `∫_{ℝ³} f = ∫_{r > 0, 0 < φ < π, -π < θ < π} r² sin φ f(sph(r, φ, θ))`.
Measurability of `f` is the only hypothesis; both sides are `0` if `f` is not integrable. -/
theorem integral_spherical {f : ℝ × ℝ × ℝ → E} (hf : AEStronglyMeasurable f) :
    ∫ x, f x = ∫ p in box, (p.1 ^ 2 * sin p.2.1) • f (sph p) := by
  have hf' : AEStronglyMeasurable f (sphMeasure.map sph) := by rw [map_sph]; exact hf
  have h1 : ∫ x, f x = ∫ x, f x ∂(sphMeasure.map sph) := by rw [map_sph]
  rw [h1, integral_map continuous_sph.aemeasurable hf', sphMeasure,
    integral_withDensity_eq_integral_toReal_smul (by fun_prop)
      (ae_of_all _ fun _ => ENNReal.ofReal_lt_top)]
  refine setIntegral_congr_fun measurableSet_box fun p hp => ?_
  simp only [ENNReal.toReal_ofReal (weight_nonneg hp)]

/-- Entry 96: `f` is integrable on `ℝ³` iff `r² sin φ f(sph(r, φ, θ))` is integrable on the domain
of spherical coordinates. -/
theorem integrable_spherical_iff {f : ℝ × ℝ × ℝ → E} (hf : AEStronglyMeasurable f) :
    Integrable f ↔ IntegrableOn (fun p => (p.1 ^ 2 * sin p.2.1) • f (sph p)) box := by
  have hf' : AEStronglyMeasurable f (sphMeasure.map sph) := by rw [map_sph]; exact hf
  have h1 : Integrable f ↔ Integrable f (sphMeasure.map sph) := by rw [map_sph]
  rw [h1, integrable_map_measure hf' continuous_sph.aemeasurable, sphMeasure,
    integrable_withDensity_iff_integrable_smul' (by fun_prop)
      (ae_of_all _ fun _ => ENNReal.ofReal_lt_top)]
  refine integrableOn_congr_fun (fun p hp => ?_) measurableSet_box
  simp only [ENNReal.toReal_ofReal (weight_nonneg hp), Function.comp]

/-- Entry 96, as an iterated integral, for an integrable function `f` on `ℝ³`:
`∫_{ℝ³} f = ∫₀^∞ ∫₀^π ∫_{-π}^π f(sph(r, φ, θ)) r² sin φ dθ dφ dr`. -/
theorem integral_spherical_iterated {f : ℝ × ℝ × ℝ → E} (hf : Integrable f) :
    ∫ x, f x = ∫ r in Ioi (0 : ℝ), ∫ φ in Ioo 0 π, ∫ θ in Ioo (-π) π,
      (r ^ 2 * sin φ) • f (sph (r, φ, θ)) := by
  have h := (integrable_spherical_iff hf.1).1 hf
  rw [integral_spherical hf.1]
  rw [IntegrableOn, box, Measure.volume_eq_prod, Measure.volume_eq_prod,
    ← Measure.prod_restrict, ← Measure.prod_restrict] at h
  rw [box, Measure.volume_eq_prod, Measure.volume_eq_prod,
    ← Measure.prod_restrict, ← Measure.prod_restrict, integral_prod _ h]
  refine integral_congr_ae ?_
  filter_upwards [h.prod_right_ae] with r hr
  exact integral_prod _ hr

end Undergrad.Spherical
