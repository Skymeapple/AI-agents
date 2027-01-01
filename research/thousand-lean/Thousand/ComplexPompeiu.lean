import Mathlib.Analysis.SpecialFunctions.PolarCoord
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Tactic

/-!
# The Cauchy–Pompeiu formula for functions of compact support
-/

open MeasureTheory Set Filter Topology Complex

namespace Thousand.Pompeiu

/-- Twice the Wirtinger derivative `∂φ/∂z̄`, i.e. `∂φ/∂x + i ∂φ/∂y`. -/
noncomputable def dbar (φ : ℂ → ℂ) (z : ℂ) : ℂ := fderiv ℝ φ z 1 + I * fderiv ℝ φ z I

variable {φ : ℂ → ℂ}

theorem continuous_dbar (hφ : ContDiff ℝ 1 φ) : Continuous (dbar φ) := by
  have := hφ.continuous_fderiv one_ne_zero
  unfold dbar; fun_prop

theorem dbar_eq_zero_of_differentiableAt {z : ℂ} (h : DifferentiableAt ℂ φ z) : dbar φ z = 0 := by
  have h1 : fderiv ℝ φ z = (fderiv ℂ φ z).restrictScalars ℝ :=
    (h.hasFDerivAt.restrictScalars ℝ).fderiv
  have h2 : fderiv ℂ φ z I = I * fderiv ℂ φ z 1 := by
    have := (fderiv ℂ φ z).map_smul I 1
    simpa using this
  rw [dbar, h1, ContinuousLinearMap.coe_restrictScalars', h2, ← mul_assoc, I_mul_I]; ring

/-- The unit vector `e^{iθ}`. -/
noncomputable def u (θ : ℝ) : ℂ := exp (θ * I)

theorem u_ne (θ : ℝ) : u θ ≠ 0 := exp_ne_zero _

theorem norm_u (θ : ℝ) : ‖u θ‖ = 1 := norm_exp_ofReal_mul_I θ

theorem continuous_u : Continuous u := by unfold u; fun_prop

theorem hasDerivAt_u (θ : ℝ) : HasDerivAt u (I * u θ) θ := by
  have h := ((ofRealCLM.hasDerivAt (x := θ)).mul_const I).cexp
  refine h.congr_deriv ?_
  simp [u]; ring

variable (hφ : ContDiff ℝ 1 φ) (hc : HasCompactSupport φ)

theorem integrable_part (w : ℂ) (G : ℝ × ℝ → ℂ) (hG : Continuous G) (hc : HasCompactSupport φ)
    (h0 : ∀ r θ : ℝ, w + r * u θ ∉ tsupport φ → G (r, θ) = 0) :
    IntegrableOn G (Ioi (0 : ℝ) ×ˢ Ioo (-Real.pi) Real.pi) := by
  obtain ⟨R, hR⟩ := hc.isBounded.exists_norm_le
  set R' := R + ‖w‖
  have h1 : IntegrableOn G (Icc (0 : ℝ) R' ×ˢ Icc (-Real.pi) Real.pi) :=
    hG.continuousOn.integrableOn_compact (isCompact_Icc.prod isCompact_Icc)
  refine h1.of_forall_diff_eq_zero (measurableSet_Ioi.prod measurableSet_Ioo) ?_
  rintro ⟨r, θ⟩ ⟨⟨hr, hθ⟩, hn⟩
  refine h0 r θ fun hmem => hn ⟨⟨le_of_lt hr, ?_⟩, Ioo_subset_Icc_self hθ⟩
  have h2 := hR _ hmem
  have h3 : ‖(r : ℂ) * u θ‖ = r := by rw [norm_mul, norm_u, norm_real, mul_one]; exact abs_of_pos hr
  have h4 := norm_sub_le (w + r * u θ) w
  rw [add_sub_cancel_left, h3] at h4
  show r ≤ R + ‖w‖
  linarith

include hφ hc

/-- **Cauchy–Pompeiu formula**: `∫ (∂φ/∂x + i ∂φ/∂y)(ζ) / (ζ - w) dA(ζ) = - 2 π φ(w)` for `φ` of class `C¹`
with compact support. -/
theorem integral_dbar (w : ℂ) : ∫ ζ, dbar φ ζ / (ζ - w) = -(2 * Real.pi) * φ w := by
  have hd := hφ.differentiable one_ne_zero
  have hfc := hφ.continuous_fderiv one_ne_zero
  have hcu := continuous_u
  rw [← integral_add_right_eq_self _ w, ← Complex.integral_comp_polarCoord_symm]
  set G₁ : ℝ × ℝ → ℂ := fun p => fderiv ℝ φ (w + p.1 * u p.2) (u p.2)
  set G₂ : ℝ × ℝ → ℂ := fun p => fderiv ℝ φ (w + p.1 * u p.2) (I * u p.2)
  have hG₁c : Continuous G₁ := by fun_prop
  have hG₂c : Continuous G₂ := by fun_prop
  have hz {z : ℂ} (h : z ∉ tsupport φ) : fderiv ℝ φ z = 0 :=
    image_eq_zero_of_notMem_tsupport fun h' => h (tsupport_fderiv_subset ℝ h')
  have hG₁ : IntegrableOn G₁ (Ioi (0 : ℝ) ×ˢ Ioo (-Real.pi) Real.pi) :=
    integrable_part w G₁ hG₁c hc fun r θ h => by simp [G₁, hz h]
  have hG₂ : IntegrableOn G₂ (Ioi (0 : ℝ) ×ˢ Ioo (-Real.pi) Real.pi) :=
    integrable_part w G₂ hG₂c hc fun r θ h => by simp [G₂, hz h]
  have e : ∀ p ∈ Ioi (0 : ℝ) ×ˢ Ioo (-Real.pi) Real.pi,
      p.1 • (dbar φ (Complex.polarCoord.symm p + w) / (Complex.polarCoord.symm p + w - w)) =
        G₁ p + I * G₂ p := by
    rintro ⟨r, θ⟩ ⟨hr, -⟩
    have hr0 : (r : ℂ) ≠ 0 := ofReal_ne_zero.2 (ne_of_gt hr)
    have hu : (Real.cos θ + Real.sin θ * I : ℂ) = u θ := by
      rw [u, exp_mul_I, ofReal_cos, ofReal_sin]
    have hp : Complex.polarCoord.symm (r, θ) = r * u θ := by
      rw [Complex.polarCoord_symm_apply, hu]
    rw [hp, add_sub_cancel_right, add_comm _ w]
    simp only [G₁, G₂, dbar]
    set T := fderiv ℝ φ (w + r * u θ)
    have h1 : T (u θ) = Real.cos θ * T 1 + Real.sin θ * T I := by
      have : u θ = Real.cos θ • (1 : ℂ) + Real.sin θ • I := by rw [← hu]; simp
      rw [this, map_add, map_smul, map_smul]; simp
    have h2 : T (I * u θ) = -Real.sin θ * T 1 + Real.cos θ * T I := by
      have : I * u θ = (-Real.sin θ) • (1 : ℂ) + Real.cos θ • I := by
        rw [← hu, mul_add, mul_left_comm, I_mul_I]; simp; ring
      rw [this, map_add, map_smul, map_smul]; simp
    rw [h1, h2, real_smul, mul_div_assoc', mul_div_mul_left _ _ hr0, div_eq_iff (u_ne θ), ← hu]
    have h3 : (Real.sin θ : ℂ) ^ 2 + (Real.cos θ : ℂ) ^ 2 = 1 := by
      exact_mod_cast Real.sin_sq_add_cos_sq θ
    linear_combination (-(T 1 + I * T I)) * h3 + (Real.sin θ * (Real.sin θ) * T 1
      - Real.sin θ * Real.cos θ * T I) * I_sq
  rw [polarCoord_target, setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) e, integral_add hG₁ (hG₂.const_mul I),
    integral_const_mul]
  have i2 : ∫ p in Ioi (0 : ℝ) ×ˢ Ioo (-Real.pi) Real.pi, G₂ p = 0 := by
    rw [Measure.volume_eq_prod, setIntegral_prod _ hG₂]
    refine setIntegral_eq_zero_of_forall_eq_zero fun r hr => ?_
    have hr0 : (r : ℂ) ≠ 0 := ofReal_ne_zero.2 (ne_of_gt hr)
    have hder (θ : ℝ) : HasDerivAt (fun θ : ℝ => (r : ℂ)⁻¹ * φ (w + r * u θ)) (G₂ (r, θ)) θ := by
      have h1 := ((hasDerivAt_u θ).const_mul (r : ℂ)).const_add w
      have h2 := ((hd _).hasFDerivAt.comp_hasDerivAt θ h1).const_mul (r : ℂ)⁻¹
      refine h2.congr_deriv ?_
      have h3 : (r : ℂ) * (I * u θ) = r • (I * u θ) := by simp
      rw [h3, map_smul, real_smul, inv_mul_cancel_left₀ hr0]
    rw [← integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le (by linarith [Real.pi_pos]),
      intervalIntegral.integral_eq_sub_of_hasDerivAt (fun θ _ => hder θ)
        ((by fun_prop : Continuous fun θ => G₂ (r, θ)).intervalIntegrable _ _)]
    have h4 : u Real.pi = u (-Real.pi) := by simp [u, exp_neg]
    rw [h4, sub_self]
  have i1 : ∫ p in Ioi (0 : ℝ) ×ˢ Ioo (-Real.pi) Real.pi, G₁ p = -(2 * Real.pi) * φ w := by
    have hsw : IntegrableOn (fun p : ℝ × ℝ => G₁ p.swap) (Ioo (-Real.pi) Real.pi ×ˢ Ioi (0 : ℝ))
        (volume.prod volume) := by
      have := hG₁
      rw [Measure.volume_eq_prod, IntegrableOn, ← Measure.prod_restrict] at this
      rw [IntegrableOn, ← Measure.prod_restrict]
      exact this.swap
    rw [Measure.volume_eq_prod, ← setIntegral_prod_swap, setIntegral_prod _ hsw]
    have hin (θ : ℝ) : ∫ r in Ioi (0 : ℝ), G₁ (Prod.swap (θ, r)) = -φ w := by
      have h1 (r : ℝ) : HasDerivAt (fun r : ℝ => φ (w + r * u θ)) (G₁ (r, θ)) r := by
        have h2 : HasDerivAt (fun r : ℝ => w + r * u θ) (u θ) r := by
          simpa using ((ofRealCLM.hasDerivAt (x := r)).mul_const (u θ)).const_add w
        exact (hd _).hasFDerivAt.comp_hasDerivAt r h2
      have h3 : ContDiff ℝ 1 fun r : ℝ => φ (w + r * u θ) :=
        hφ.comp (contDiff_const.add (ofRealCLM.contDiff.mul contDiff_const))
      have h4 : HasCompactSupport fun r : ℝ => φ (w + r * u θ) := by
        refine hc.comp_isClosedEmbedding (g := fun r : ℝ => w + r * u θ) ?_
        refine Isometry.isClosedEmbedding (Isometry.of_dist_eq fun r s => ?_)
        rw [dist_add_left, dist_eq_norm, ← sub_mul, norm_mul, norm_u, mul_one, ← ofReal_sub, norm_real]
        rfl
      have h5 := HasCompactSupport.integral_Ioi_deriv_eq h3 h4 0
      simp only [(h1 _).deriv, ofReal_zero, zero_mul, add_zero] at h5
      exact h5
    simp only [hin]
    rw [setIntegral_const]
    simp [Real.pi_pos.le]; left; ring
  rw [i1, i2, mul_zero, add_zero]

end Thousand.Pompeiu
