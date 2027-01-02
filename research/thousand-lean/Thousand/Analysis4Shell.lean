import Thousand.Analysis4Earnshaw
import Undergrad.DistributionsExtra2Ball

/-! # Newton's shell theorem -/

set_option autoImplicit false

open MeasureTheory Set Filter Topology Metric Module InnerProductSpace
open scoped InnerProductSpace
open Undergrad.BallDirichlet Undergrad.Wave3 Thousand.Earnshaw

namespace Thousand.Shell

/-- The gravitational field at `x` of a unit mass at `y` (the gravitational constant is `1`): it points from `x` to `y` and its size
is the inverse square of the distance. -/
noncomputable def pointField (x y : Space) : Space := (‖y - x‖ ^ 3)⁻¹ • (y - x)

/-- The field at `x` of a homogeneous thin shell of total mass `1`, with centre `0` and radius `R`: the mean of the fields of the points of
the sphere. -/
noncomputable def shellField (R : ℝ) (x : Space) : Space :=
  ((surf Space).real univ)⁻¹ • ∫ ξ : sphere (0 : Space) 1, pointField x (R • (ξ : Space)) ∂(surf Space)

/-- The potential of the shell. -/
noncomputable def pot (R : ℝ) (x : Space) : ℝ := ∫ ξ : sphere (0 : Space) 1, ‖x - R • (ξ : Space)‖⁻¹ ∂(surf Space)

theorem surf_ne : (surf Space).real univ ≠ 0 := by
  haveI : Nontrivial Space := inferInstance
  exact surf_pos'.ne'

theorem dist_sphere {R : ℝ} (hR : 0 ≤ R) (x : Space) (ξ : sphere (0 : Space) 1) : |‖x‖ - R| ≤ ‖x - R • (ξ : Space)‖ := by
  have := abs_norm_sub_norm_le x (R • (ξ : Space))
  rwa [norm_smul, Real.norm_of_nonneg hR, mem_sphere_zero_iff_norm.1 ξ.2, mul_one] at this

/-- The mean value property gives the potential outside the shell. -/
theorem pot_outside {R : ℝ} (hR : 0 < R) {x : Space} (hx : R < ‖x‖) : pot R x = (surf Space).real univ * ‖x‖⁻¹ := by
  have hne : ∀ y ∈ closedBall (0 : Space) R, y ≠ x := fun y hy h => by
    rw [mem_closedBall_zero_iff, h] at hy; linarith
  have hh : ∀ y ∈ closedBall (0 : Space) R, HarmonicAt (fun y => ‖y - x‖⁻¹) y := fun y hy => harmonicAt_coulomb x (hne y hy)
  have hc : ContinuousOn (fun y : Space => ‖y - x‖⁻¹) (closedBall 0 R) := fun y hy => (hh y hy).1.continuousAt.continuousWithinAt
  have h := (dirichlet_ball (E := Space) (c := 0) (g := fun y => ‖y - x‖⁻¹) (by simp) hR (hc.mono sphere_subset_closedBall)).2 _ hc
    (fun y hy => hh y (ball_subset_closedBall hy)) (fun _ _ => rfl) 0 (mem_closedBall_self hR.le)
  rw [poissonIntegral, ite_eq_left (mem_ball_self hR), avg] at h
  have e : ∀ ξ : sphere (0 : Space) 1, kernel (0 : Space) R 0 (0 + R • (ξ : Space)) * ‖0 + R • (ξ : Space) - x‖⁻¹ = ‖x - R • (ξ : Space)‖⁻¹ := by
    intro ξ
    have h1 : ‖R • (ξ : Space)‖ = R := by rw [norm_smul, Real.norm_of_nonneg hR.le, mem_sphere_zero_iff_norm.1 ξ.2, mul_one]
    rw [kernel, zero_add, sub_zero, zero_sub, norm_neg, h1, norm_sub_rev, norm_zero]
    simp; field_simp
  simp only [e, zero_sub, norm_neg] at h
  rw [pot, h, mul_inv_cancel_left₀ surf_ne]

/-- Inside the shell the potential is constant, by the symmetry `|r e - R ξ| = |R e - r ξ|` for unit vectors. -/
theorem pot_inside {R : ℝ} (hR : 0 < R) {x : Space} (hx : ‖x‖ < R) : pot R x = (surf Space).real univ * R⁻¹ := by
  rcases eq_or_ne x 0 with rfl | h0
  · have : ∀ ξ : sphere (0 : Space) 1, ‖(0 : Space) - R • (ξ : Space)‖⁻¹ = R⁻¹ := fun ξ => by
      rw [zero_sub, norm_neg, norm_smul, Real.norm_of_nonneg hR.le, mem_sphere_zero_iff_norm.1 ξ.2, mul_one]
    simp only [pot, this, integral_const, smul_eq_mul]
  have hr := norm_pos_iff.2 h0
  set y : Space := (R / ‖x‖) • x with hy
  have hyn : ‖y‖ = R := by rw [hy, norm_smul, Real.norm_of_nonneg (by positivity)]; field_simp
  have h := pot_outside hr (x := y) (by rw [hyn]; exact hx)
  rw [hyn] at h
  rw [← h, pot, pot]
  refine integral_congr_ae (ae_of_all _ fun ξ => ?_)
  have hξ : ‖(ξ : Space)‖ = 1 := mem_sphere_zero_iff_norm.1 ξ.2
  have : ‖x - R • (ξ : Space)‖ ^ 2 = ‖y - ‖x‖ • (ξ : Space)‖ ^ 2 := by
    rw [norm_sub_sq_real, norm_sub_sq_real, hyn, norm_smul, norm_smul, hξ, hy, inner_smul_left, inner_smul_right, inner_smul_right]
    simp; field_simp; ring
  have := (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).1 this
  simp only [this]

theorem hasFDerivAt_inv_norm (a : Space) {x : Space} (hx : x ≠ a) :
    HasFDerivAt (fun x : Space => ‖x - a‖⁻¹) (innerSL ℝ (pointField x a)) x := by
  have h0 := norm_pos_iff.2 (sub_ne_zero.2 hx)
  have hf : (fun y : Space => ‖y - a‖⁻¹) = fun y => (‖y - a‖ ^ 2) ^ (-(1 / 2) : ℝ) := by
    funext y
    rw [← Real.rpow_natCast, ← Real.rpow_mul (norm_nonneg _), ← Real.rpow_neg_one]; norm_num
  rw [hf]
  refine (hasFDerivAt_rpow_norm _ a hx).congr_fderiv ?_
  have : (‖x - a‖ ^ 2) ^ (-(1 / 2) - 1 : ℝ) = (‖x - a‖ ^ 3)⁻¹ := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul h0.le, ← Real.rpow_natCast, ← Real.rpow_neg h0.le]; norm_num
  rw [this, pointField, norm_sub_rev a x, ← neg_sub x a]
  ext v; simp; ring

theorem norm_pointField {x y : Space} (h : 0 < ‖y - x‖) : ‖pointField x y‖ = (‖y - x‖ ^ 2)⁻¹ := by
  rw [pointField, norm_smul, norm_inv, norm_pow, norm_norm]; field_simp

theorem continuous_pointField {R : ℝ} {x : Space} (hne : ∀ ξ : sphere (0 : Space) 1, x ≠ R • (ξ : Space)) :
    Continuous fun ξ : sphere (0 : Space) 1 => pointField x (R • (ξ : Space)) := by
  have h0 : Continuous fun ξ : sphere (0 : Space) 1 => R • (ξ : Space) - x :=
    Continuous.sub ((continuous_const_smul R).comp continuous_subtype_val) continuous_const
  exact Continuous.smul (Continuous.inv₀ (h0.norm.pow 3) fun ξ => pow_ne_zero _ (norm_ne_zero_iff.2 (sub_ne_zero.2 (hne ξ).symm))) h0

theorem continuous_inv_norm {R : ℝ} {z : Space} (hne : ∀ ξ : sphere (0 : Space) 1, z ≠ R • (ξ : Space)) :
    Continuous fun ξ : sphere (0 : Space) 1 => ‖z - R • (ξ : Space)‖⁻¹ := by
  have h0 : Continuous fun ξ : sphere (0 : Space) 1 => z - R • (ξ : Space) :=
    Continuous.sub continuous_const ((continuous_const_smul R).comp continuous_subtype_val)
  exact Continuous.inv₀ h0.norm fun ξ => norm_ne_zero_iff.2 (sub_ne_zero.2 (hne ξ))

/-- The field is the gradient of the potential, off the shell. -/
theorem hasFDerivAt_pot {R : ℝ} (hR : 0 < R) {x : Space} (hx : ‖x‖ ≠ R) :
    HasFDerivAt (pot R) (innerSL ℝ (∫ ξ : sphere (0 : Space) 1, pointField x (R • (ξ : Space)) ∂(surf Space))) x := by
  set δ := |‖x‖ - R| / 2 with hδ
  have hδ0 : 0 < δ := by have := abs_pos.2 (sub_ne_zero.2 hx); positivity
  have hfar : ∀ z ∈ ball x δ, ∀ ξ : sphere (0 : Space) 1, δ ≤ ‖z - R • (ξ : Space)‖ := by
    intro z hz ξ
    have h1 := dist_sphere hR.le x ξ
    have h2 : ‖x - R • (ξ : Space)‖ ≤ ‖x - z‖ + ‖z - R • (ξ : Space)‖ := norm_sub_le_norm_sub_add_norm_sub _ _ _
    rw [mem_ball', dist_eq_norm] at hz
    linarith
  have hne : ∀ z ∈ ball x δ, ∀ ξ : sphere (0 : Space) 1, z ≠ R • (ξ : Space) := fun z hz ξ h => by
    have := hfar z hz ξ; rw [h, sub_self, norm_zero] at this; linarith
  have hc1 : ∀ z ∈ ball x δ, Continuous fun ξ : sphere (0 : Space) 1 => ‖z - R • (ξ : Space)‖⁻¹ := fun z hz =>
    continuous_inv_norm (hne z hz)
  have hxb := mem_ball_self (x := x) hδ0
  have hc2 := continuous_pointField (hne x hxb)
  have hi2 : Integrable (fun ξ : sphere (0 : Space) 1 => pointField x (R • (ξ : Space))) (surf Space) :=
    hc2.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have key := hasFDerivAt_integral_of_dominated_of_fderiv_le (μ := surf Space) (𝕜 := ℝ) (s := ball x δ) (x₀ := x)
    (F := fun z (ξ : sphere (0 : Space) 1) => ‖z - R • (ξ : Space)‖⁻¹) (F' := fun z ξ => innerSL ℝ (pointField z (R • (ξ : Space))))
    (bound := fun _ => (δ ^ 2)⁻¹) (ball_mem_nhds x hδ0)
    (by filter_upwards [ball_mem_nhds x hδ0] with z hz using (hc1 z hz).aestronglyMeasurable)
    (integrable_sphere (hc1 x hxb))
    ((innerSL ℝ (E := Space)).continuous.comp hc2).aestronglyMeasurable
    (ae_of_all _ fun ξ z hz => by
      have h1 := hfar z hz ξ
      have h2 : 0 < ‖z - R • (ξ : Space)‖ := hδ0.trans_le h1
      rw [innerSL_apply_norm, norm_pointField (by rwa [norm_sub_rev]), norm_sub_rev]
      gcongr)
    (integrable_const _)
    (ae_of_all _ fun ξ z hz => hasFDerivAt_inv_norm _ (hne z hz ξ))
  refine key.congr_fderiv ?_
  exact (innerSL ℝ (E := Space)).integral_comp_comm hi2

theorem innerSL_inj {a b : Space} (h : innerSL ℝ a = innerSL ℝ b) : a = b :=
  ext_inner_right ℝ fun v => by simpa using congrArg (fun L => L v) h

/-- Q2222575, **shell theorem** (Newton), for a thin shell of unit mass with centre `0` and radius `R`: a point `x` outside the shell is attracted as if the
mass of the shell were concentrated at its centre, and a point inside the shell is not attracted at all. -/
theorem shell {R : ℝ} (hR : 0 < R) (x : Space) :
    (R < ‖x‖ → shellField R x = pointField x 0) ∧ (‖x‖ < R → shellField R x = 0) := by
  constructor
  · intro hx
    have h1 := hasFDerivAt_pot hR hx.ne'
    have hx0 : x ≠ 0 := norm_pos_iff.1 (hR.trans hx)
    have h2 : pot R =ᶠ[𝓝 x] fun z => (surf Space).real univ * ‖z - 0‖⁻¹ := by
      filter_upwards [(isOpen_lt continuous_const continuous_norm).mem_nhds hx] with z hz
      rw [pot_outside hR hz, sub_zero]
    have h3 := (h1.congr_of_eventuallyEq h2.symm).unique ((hasFDerivAt_inv_norm 0 hx0).const_mul _)
    have h4 : ∫ ξ : sphere (0 : Space) 1, pointField x (R • (ξ : Space)) ∂(surf Space) = (surf Space).real univ • pointField x 0 :=
      innerSL_inj (by rw [h3, map_smul])
    rw [shellField, h4, inv_smul_smul₀ surf_ne]
  · intro hx
    have h1 := hasFDerivAt_pot hR hx.ne
    have h2 : pot R =ᶠ[𝓝 x] fun z => (surf Space).real univ * R⁻¹ := by
      filter_upwards [(isOpen_lt continuous_norm continuous_const).mem_nhds hx] with z hz
      rw [pot_inside hR hz]
    have h3 := (h1.congr_of_eventuallyEq h2.symm).unique (hasFDerivAt_const _ _)
    have h4 : ∫ ξ : sphere (0 : Space) 1, pointField x (R • (ξ : Space)) ∂(surf Space) = 0 := innerSL_inj (by rw [h3, map_zero])
    rw [shellField, h4, smul_zero]

/-! ### Solid bodies -/

/-- The radial measure `r² dr` on the half-line. -/
noncomputable abbrev radial : Measure (Ioi (0 : ℝ)) := Measure.volumeIoiPow (finrank ℝ Space - 1)

theorem homeo_mul (y : ({0}ᶜ : Set Space)) :
    ((homeomorphUnitSphereProd Space y).2 : ℝ) • ((homeomorphUnitSphereProd Space y).1 : Space) = y := by
  have h0 : ‖(y : Space)‖ ≠ 0 := norm_ne_zero_iff.2 y.2
  simp [smul_smul, h0]

theorem integral_polar {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] (F : Space → V) :
    ∫ y, F y = ∫ p : sphere (0 : Space) 1 × Ioi (0 : ℝ), F ((p.2 : ℝ) • (p.1 : Space)) ∂((surf Space).prod radial) := by
  have h := (volume : Measure Space).measurePreserving_homeomorphUnitSphereProd.integral_comp (Homeomorph.measurableEmbedding _)
    fun p => F ((p.2 : ℝ) • (p.1 : Space))
  simp only [homeo_mul] at h
  rw [← h, integral_subtype_comap (measurableSet_singleton (0 : Space)).compl (fun y => F y), restrict_compl_singleton]

theorem integrable_polar {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] {F : Space → V} (hF : Integrable F) :
    Integrable (fun p : sphere (0 : Space) 1 × Ioi (0 : ℝ) => F ((p.2 : ℝ) • (p.1 : Space))) ((surf Space).prod radial) := by
  have h := (volume : Measure Space).measurePreserving_homeomorphUnitSphereProd.integrable_comp_emb
    (g := fun p : sphere (0 : Space) 1 × Ioi (0 : ℝ) => F ((p.2 : ℝ) • (p.1 : Space))) (Homeomorph.measurableEmbedding _)
  refine h.1 ?_
  have h2 : ((fun p : sphere (0 : Space) 1 × Ioi (0 : ℝ) => F ((p.2 : ℝ) • (p.1 : Space))) ∘ homeomorphUnitSphereProd Space) =
      F ∘ Subtype.val := by funext y; simp only [Function.comp_apply, homeo_mul]
  rw [h2, ← integrableOn_iff_comap_subtypeVal (measurableSet_singleton (0 : Space)).compl, IntegrableOn, restrict_compl_singleton]
  exact hF

theorem radial_singleton (c : ℝ) : ∀ᵐ r : Ioi (0 : ℝ) ∂radial, (r : ℝ) ≠ c := by
  refine (withDensity_absolutelyContinuous _ _).ae_le ?_
  have : ∀ᵐ r : ℝ, r ≠ c := by simp [ae_iff]
  change ∀ᵐ r : Ioi (0 : ℝ) ∂(Measure.comap Subtype.val volume), (r : ℝ) ≠ c
  rw [ae_iff, (MeasurableEmbedding.subtypeVal measurableSet_Ioi).comap_apply]
  exact measure_mono_null (by rintro _ ⟨r, hr, rfl⟩; simpa using hr) (ae_iff.1 this)

/-- The **shell theorem for a spherically symmetric body** with centre `0` and density `ρ(|y|)`: if the integral of the gravitational
fields of its parts converges absolutely at the point `x ≠ 0`, the field at `x` is the field of a point mass at the centre whose mass is the mass of the part
of the body at distance less than `|x|` from the centre. In particular outside the body the whole mass acts as if it were at the centre, and in a cavity around the centre the field
vanishes. -/
theorem body (ρ : ℝ → ℝ) {x : Space} (h : Integrable fun y : Space => ρ ‖y‖ • pointField x y) :
    ∫ y : Space, ρ ‖y‖ • pointField x y = (∫ y in ball (0 : Space) ‖x‖, ρ ‖y‖) • pointField x 0 := by
  have hn : ∀ (r : Ioi (0 : ℝ)) (ξ : sphere (0 : Space) 1), ‖(r : ℝ) • (ξ : Space)‖ = r := fun r ξ => by
    rw [norm_smul, Real.norm_of_nonneg r.2.out.le, mem_sphere_zero_iff_norm.1 ξ.2, mul_one]
  rw [integral_polar, integral_prod_symm _ (integrable_polar h)]
  have e1 : (fun r : Ioi (0 : ℝ) => ∫ ξ : sphere (0 : Space) 1, ρ ‖(r : ℝ) • (ξ : Space)‖ • pointField x ((r : ℝ) • (ξ : Space)) ∂(surf Space)) =ᵐ[radial]
      fun r => ((Iio ‖x‖).indicator ρ r) • ((surf Space).real univ • pointField x 0) := by
    filter_upwards [radial_singleton ‖x‖] with r hr
    simp only [hn]
    rw [integral_smul]
    have hs : ∫ ξ : sphere (0 : Space) 1, pointField x ((r : ℝ) • (ξ : Space)) ∂(surf Space) = (surf Space).real univ • shellField r x := by
      rw [shellField, smul_inv_smul₀ surf_ne]
    rw [hs]
    rcases lt_or_gt_of_ne hr with h1 | h1
    · rw [(shell r.2.out x).1 h1, indicator_of_mem (show (r : ℝ) ∈ Iio ‖x‖ from h1)]
    · rw [(shell r.2.out x).2 h1, indicator_of_notMem (show (r : ℝ) ∉ Iio ‖x‖ from not_lt.2 h1.le), smul_zero, smul_zero, zero_smul]
  rw [integral_congr_ae e1, integral_smul_const, smul_smul]
  congr 1
  have e2 : ∫ y in ball (0 : Space) ‖x‖, ρ ‖y‖ = ∫ y : Space, (Iio ‖x‖).indicator ρ ‖y‖ := by
    rw [← integral_indicator measurableSet_ball]
    refine integral_congr_ae (ae_of_all _ fun y => ?_)
    simp [indicator]
  rw [e2, integral_polar]
  simp only [hn]
  rw [integral_fun_snd (fun r : Ioi (0 : ℝ) => (Iio ‖x‖).indicator ρ r), smul_eq_mul, mul_comm]

/-- Outside a body of finite mass contained in the ball of radius `R` the integral converges, and the body attracts as its total mass at the centre. -/
theorem body_outside {ρ : ℝ → ℝ} {R : ℝ} (hρ : Integrable fun y : Space => ρ ‖y‖) (hR : ∀ r, R < r → ρ r = 0) {x : Space} (hx : R < ‖x‖) :
    ∫ y : Space, ρ ‖y‖ • pointField x y = (∫ y : Space, ρ ‖y‖) • pointField x 0 := by
  have hm : Measurable fun y : Space => pointField x y := by unfold pointField; fun_prop
  have hi : Integrable fun y : Space => ρ ‖y‖ • pointField x y := by
    refine (hρ.norm.mul_const ((‖x‖ - R) ^ 2)⁻¹).mono' (hρ.aestronglyMeasurable.smul hm.aestronglyMeasurable) (ae_of_all _ fun y => ?_)
    rw [norm_smul]
    by_cases hy : R < ‖y‖
    · simp [hR _ hy]
    · have h1 : ‖x‖ - R ≤ ‖y - x‖ := by have := norm_sub_norm_le x y; rw [norm_sub_rev] at this; linarith
      have h2 : 0 < ‖x‖ - R := by linarith
      have h3 : 0 < ‖y - x‖ := h2.trans_le h1
      rw [norm_pointField h3]
      gcongr
  rw [body ρ hi]
  congr 1
  refine setIntegral_eq_integral_of_forall_compl_eq_zero fun y hy => hR _ (hx.trans_le ?_)
  simpa using hy

end Thousand.Shell
