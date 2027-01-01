import Thousand.Complex3FMRiesz
import Thousand.Complex3Poisson
import Mathlib.Analysis.Complex.TaylorSeries
import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Function.AEEqOfIntegral
import Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real

/-!
# Fatou's theorem

Let `f` be holomorphic in the open unit disc, `1 ≤ p < ∞`, and suppose that the means
`∫ |f(r e^{iθ})|^p dθ`, `r < 1`, are bounded. Then the radial limits of `f` exist almost everywhere, they form a
function in `L^p` of the circle, and `f(r ·)` converges to this function in `L^p`.

The functions `f(r ·)` have a weak limit, a functional on the continuous functions that is dominated by a positive measure
`ν` (Riesz-Markov-Kakutani). By the argument of F. and M. Riesz the limit does not charge the null sets, hence it has an
integrable density `h`, and `f` is the Poisson integral of `h`. Poisson integrals converge radially.
-/

set_option autoImplicit false

open MeasureTheory Set Filter Topology
open AddCircle (haarAddCircle)
open scoped ENNReal Real CompactlySupported

namespace Thousand.Fatou

open Thousand.PoissonCircle

theorem integrable_cont {ν : Measure Tor} [IsFiniteMeasure ν] {E : Type*} [NormedAddCommGroup E] {φ : Tor → E}
    (hφ : Continuous φ) : Integrable φ ν :=
  hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

theorem exists_lim {U : Ultrafilter ℕ} {E : Type*} [NormedAddCommGroup E] [ProperSpace E] {u : ℕ → E} {B : ℝ}
    (hu : ∀ n, ‖u n‖ ≤ B) : ∃ l, Tendsto u U (𝓝 l) := by
  have h1 := (isCompact_closedBall (0 : E) B).ultrafilter_le_nhds (U.map u) (by
    rw [le_principal_iff]; exact Filter.mem_map.2 (Filter.Eventually.of_forall (f := (U : Filter ℕ)) (p := fun n => u n ∈ Metric.closedBall (0 : E) B) fun n => by simpa using hu n))
  obtain ⟨l, -, hl⟩ := h1
  exact ⟨l, hl⟩

/-- A bounded family in `L¹` has weak limits that are dominated by a finite measure. -/
theorem exists_dominating {G : ℕ → Tor → ℂ} (hG : ∀ n, Continuous (G n)) {C : ℝ}
    (hC : ∀ n, ∫ x, ‖G n x‖ ∂haarAddCircle ≤ C) (U : Ultrafilter ℕ) :
    ∃ (ν : Measure Tor) (_ : IsFiniteMeasure ν) (L : C(Tor, ℂ) →L[ℂ] ℂ),
      (∀ φ : C(Tor, ℂ), Tendsto (fun n => ∫ x, φ x * G n x ∂haarAddCircle) U (𝓝 (L φ))) ∧
      ∀ φ : C(Tor, ℂ), ‖L φ‖ ≤ ∫ x, ‖φ x‖ ∂ν := by
  have hC0 : 0 ≤ C := (integral_nonneg fun _ => norm_nonneg _).trans (hC 0)
  have hi (n : ℕ) {φ : Tor → ℂ} (hφ : Continuous φ) : Integrable (fun x => φ x * G n x) haarAddCircle :=
    integrable_cont (hφ.mul (hG n))
  have hi' (n : ℕ) {φ : Tor → ℝ} (hφ : Continuous φ) : Integrable (fun x => φ x * ‖G n x‖) haarAddCircle :=
    integrable_cont (hφ.mul (hG n).norm)
  have hb (n : ℕ) (φ : C(Tor, ℂ)) : ‖∫ x, φ x * G n x ∂haarAddCircle‖ ≤ C * ‖φ‖ := by
    refine (norm_integral_le_integral_norm _).trans ?_
    calc _ ≤ ∫ x, ‖φ‖ * ‖G n x‖ ∂haarAddCircle := by
          refine integral_mono (hi n φ.continuous).norm (hi' n continuous_const) fun x => ?_
          simp only [norm_mul]
          exact mul_le_mul_of_nonneg_right (φ.norm_coe_le_norm x) (norm_nonneg _)
      _ ≤ C * ‖φ‖ := by rw [integral_const_mul, mul_comm]; gcongr; exact hC n
  have hb' (n : ℕ) (φ : C_c(Tor, ℝ)) : ‖∫ x, φ x * ‖G n x‖ ∂haarAddCircle‖ ≤ C * ‖φ.toContinuousMap‖ := by
    refine (norm_integral_le_integral_norm _).trans ?_
    calc _ ≤ ∫ x, ‖φ.toContinuousMap‖ * ‖G n x‖ ∂haarAddCircle := by
          refine integral_mono (hi' n φ.continuous).norm (hi' n continuous_const) fun x => ?_
          simp only [norm_mul, norm_norm]
          exact mul_le_mul_of_nonneg_right (φ.toContinuousMap.norm_coe_le_norm x) (norm_nonneg _)
      _ ≤ C * ‖φ.toContinuousMap‖ := by rw [integral_const_mul, mul_comm]; gcongr; exact hC n
  choose l hl using fun φ : C(Tor, ℂ) => exists_lim (U := U) (fun n => hb n φ)
  choose l' hl' using fun φ : C_c(Tor, ℝ) => exists_lim (U := U) (fun n => hb' n φ)
  let L : C(Tor, ℂ) →L[ℂ] ℂ := LinearMap.mkContinuous
    { toFun := l
      map_add' := fun φ ψ => by
        refine tendsto_nhds_unique (hl _) (((hl φ).add (hl ψ)).congr fun n => ?_)
        rw [← integral_add (hi n φ.continuous) (hi n ψ.continuous)]
        congr 1; ext x; rw [ContinuousMap.add_apply, add_mul]
      map_smul' := fun c φ => by
        refine tendsto_nhds_unique (hl _) (((hl φ).const_mul c).congr fun n => ?_)
        rw [← integral_const_mul]
        congr 1; ext x; rw [ContinuousMap.smul_apply, smul_eq_mul, mul_assoc] } C fun φ =>
    le_of_tendsto (hl φ).norm (.of_forall fun n => hb n φ)
  let Λ : C_c(Tor, ℝ) →ₚ[ℝ] ℝ := PositiveLinearMap.mk₀
    { toFun := l'
      map_add' := fun φ ψ => by
        refine tendsto_nhds_unique (hl' _) (((hl' φ).add (hl' ψ)).congr fun n => ?_)
        refine (integral_add (hi' n φ.continuous) (hi' n ψ.continuous)).symm.trans ?_
        congr 1; ext x; rw [CompactlySupportedContinuousMap.add_apply, add_mul]; rfl
      map_smul' := fun c φ => by
        refine tendsto_nhds_unique (hl' _) (((hl' φ).const_mul c).congr fun n => ?_)
        rw [← integral_const_mul]
        congr 1; ext x; rw [CompactlySupportedContinuousMap.smul_apply, smul_eq_mul, mul_assoc] } fun φ hφ =>
    ge_of_tendsto (hl' φ) (.of_forall fun n => integral_nonneg fun x => mul_nonneg (hφ x) (norm_nonneg _))
  refine ⟨RealRMK.rieszMeasure Λ, inferInstance, L, hl, fun φ => ?_⟩
  let ψ : C_c(Tor, ℝ) := ⟨⟨fun x => ‖φ x‖, by fun_prop⟩, HasCompactSupport.of_compactSpace _⟩
  have h1 : ∫ x, ‖φ x‖ ∂(RealRMK.rieszMeasure Λ) = l' ψ := RealRMK.integral_rieszMeasure Λ ψ
  rw [h1]
  refine le_of_tendsto_of_tendsto (hl φ).norm (hl' ψ) (.of_forall fun n => ?_)
  refine (norm_integral_le_integral_norm _).trans (le_of_eq ?_)
  congr 1; ext x; rw [norm_mul]; rfl

/-- A functional that is dominated by a finite measure has a density with respect to it. -/
theorem exists_density {ν : Measure Tor} [IsFiniteMeasure ν] {L : C(Tor, ℂ) →L[ℂ] ℂ}
    (hL : ∀ φ : C(Tor, ℂ), ‖L φ‖ ≤ ∫ x, ‖φ x‖ ∂ν) :
    ∃ g : Tor → ℂ, Integrable g ν ∧ ∀ φ : C(Tor, ℂ), L φ = ∫ x, φ x * g x ∂ν := by
  let T := (ContinuousMap.toLp 2 ν ℂ : C(Tor, ℂ) →L[ℂ] Lp ℂ 2 ν)
  have hT : DenseRange T := ContinuousMap.toLp_denseRange ℂ ν ℂ (by norm_num)
  set K := (ν.real univ) ^ (1 / 2 : ℝ) with hK
  have hbound (φ : C(Tor, ℂ)) : ‖L φ‖ ≤ K * ‖T φ‖ := by
    refine (hL φ).trans ?_
    have h1 : eLpNorm φ 1 ν ≤ eLpNorm φ 2 ν * ν univ ^ (1 / (1 : ℝ≥0∞).toReal - 1 / (2 : ℝ≥0∞).toReal) :=
      eLpNorm_le_eLpNorm_mul_rpow_measure_univ (by norm_num) φ.continuous.aestronglyMeasurable
    have h2 : eLpNorm φ 1 ν = ENNReal.ofReal (∫ x, ‖φ x‖ ∂ν) := by
      rw [eLpNorm_one_eq_lintegral_enorm φ.continuous.aestronglyMeasurable, ofReal_integral_norm_eq_lintegral_enorm (integrable_cont φ.continuous)]
    have h3 : ‖T φ‖ = (eLpNorm φ 2 ν).toReal := by
      rw [Lp.norm_def]; congr 1
      exact eLpNorm_congr_ae (ContinuousMap.coeFn_toLp (𝕜 := ℂ) ν φ)
    have hm : eLpNorm φ 2 ν ≠ ∞ := by
      have := (T φ).2
      rw [Lp.mem_Lp_iff_eLpNorm_lt_top (by norm_num)] at this
      have h5 := eLpNorm_congr_ae (p := 2) (ContinuousMap.coeFn_toLp (𝕜 := ℂ) (p := 2) ν φ)
      rw [← h5]
      exact this.ne
    rw [h2] at h1
    have h4 := ENNReal.toReal_mono (ENNReal.mul_ne_top hm (ENNReal.rpow_ne_top_of_nonneg (by norm_num) (measure_ne_top _ _))) h1
    rw [ENNReal.toReal_ofReal (integral_nonneg fun _ => norm_nonneg _), ENNReal.toReal_mul, ← h3, ← ENNReal.toReal_rpow] at h4
    refine h4.trans (le_of_eq ?_)
    rw [mul_comm, hK]; congr 2; norm_num
  let L' : Lp ℂ 2 ν →L[ℂ] ℂ := L.toLinearMap.extendOfNorm T.toLinearMap
  have hL' (φ : C(Tor, ℂ)) : L' (T φ) = L φ := LinearMap.extendOfNorm_eq hT ⟨K, hbound⟩ φ
  let g₀ := (InnerProductSpace.toDual ℂ (Lp ℂ 2 ν)).symm L'
  refine ⟨fun x => starRingEnd ℂ (g₀ x), ?_, fun φ => ?_⟩
  · have := (Lp.memLp g₀).integrable (by norm_num)
    exact Complex.conjLIE.toContinuousLinearEquiv.toContinuousLinearMap.integrable_comp this
  · rw [← hL', ← InnerProductSpace.toDual_symm_apply, L2.inner_def]
    refine integral_congr_ae ?_
    filter_upwards [ContinuousMap.coeFn_toLp (𝕜 := ℂ) (p := 2) ν φ] with x hx
    rw [hx]; rfl

/-- The argument of F. and M. Riesz for a density with respect to an arbitrary finite measure. -/
theorem exists_haar_density {ν : Measure Tor} [IsFiniteMeasure ν] {g : Tor → ℂ} (hg : Integrable g ν)
    (h : ∀ n : ℕ, 0 < n → ∫ x, AddCircle.fourier (n : ℤ) x * g x ∂ν = 0) :
    ∃ k : Tor → ℂ, Integrable k haarAddCircle ∧
      ∀ φ : C(Tor, ℂ), ∫ x, φ x * g x ∂ν = ∫ x, φ x * k x ∂haarAddCircle := by
  set ρ : Measure Tor := ν.withDensity fun x => ‖g x‖ₑ with hρ
  have hρf : IsFiniteMeasure ρ := isFiniteMeasure_withDensity hg.2.ne
  have hgm : AEMeasurable (fun x => ‖g x‖ₑ) ν := hg.aestronglyMeasurable.enorm
  have hlt : ∀ᵐ x ∂ν, ‖g x‖ₑ < ∞ := .of_forall fun _ => enorm_lt_top
  have hfi {u : Tor → ℂ} (hu : Integrable u ρ) : Integrable (fun x => u x * g x) ν := by
    have h1 := (integrable_withDensity_iff_integrable_smul₀' hgm hlt).1 hu
    have h2 : AEStronglyMeasurable (fun x => ((‖g x‖⁻¹ : ℝ) : ℂ) * g x) ν :=
      (Complex.continuous_ofReal.comp_aestronglyMeasurable
        (hg.aestronglyMeasurable.norm.aemeasurable.inv.aestronglyMeasurable)).mul hg.aestronglyMeasurable
    refine (h1.bdd_mul (c := 1) h2 (.of_forall fun x => ?_)).congr (.of_forall fun x => ?_)
    · rw [norm_mul, Complex.norm_real, norm_inv, norm_norm]
      exact inv_mul_le_one
    · change ((‖g x‖⁻¹ : ℝ) : ℂ) * g x * ((‖g x‖ₑ).toReal • u x) = u x * g x
      rw [toReal_enorm, Complex.real_smul]
      by_cases hx : g x = 0
      · simp [hx]
      · have : (‖g x‖ : ℂ) ≠ 0 := by exact_mod_cast norm_ne_zero_iff.2 hx
        push_cast; field_simp
  have hJ (u v : Tor → ℂ) (hu : Integrable u ρ) (hv : Integrable v ρ) :
      ‖∫ x, u x * g x ∂ν - ∫ x, v x * g x ∂ν‖ ≤ ∫ x, ‖u x - v x‖ ∂ρ := by
    rw [← integral_sub (hfi hu) (hfi hv), hρ, integral_withDensity_eq_integral_toReal_smul₀ hgm hlt]
    refine (norm_integral_le_integral_norm _).trans (le_of_eq ?_)
    congr 1; ext x
    rw [← sub_mul, norm_mul, smul_eq_mul, mul_comm, toReal_enorm]
  let Λ : C(Tor, ℂ) →L[ℂ] ℂ := LinearMap.mkContinuous
    { toFun := fun φ => ∫ x, φ x * g x ∂ν
      map_add' := fun φ ψ => by
        rw [← integral_add (hfi (integrable_cont φ.continuous)) (hfi (integrable_cont ψ.continuous))]
        congr 1; ext x; rw [ContinuousMap.add_apply, add_mul]
      map_smul' := fun c φ => by
        rw [RingHom.id_apply, smul_eq_mul, ← integral_const_mul]
        congr 1; ext x; rw [ContinuousMap.smul_apply, smul_eq_mul, mul_assoc] } (∫ x, ‖g x‖ ∂ν) fun φ => by
    refine (norm_integral_le_of_norm_le (hg.norm.const_mul ‖φ‖) (.of_forall fun x => ?_)).trans (le_of_eq ?_)
    · rw [norm_mul]; exact mul_le_mul_of_nonneg_right (φ.norm_coe_le_norm x) (norm_nonneg _)
    · rw [integral_const_mul, mul_comm]
  have hcomp {E : Set Tor} (hE : IsCompact E) (hE0 : haarAddCircle E = 0) : ∫ x in E, g x ∂ν = 0 := by
    have h1 := FMRiesz.core (ν := ρ) (J := fun u => ∫ x, u x * g x ∂ν) hJ (by simp) (Λ := Λ) (fun _ => rfl) h hE hE0
    rw [← h1, ← integral_indicator hE.measurableSet]
    congr 1; ext x
    by_cases hx : x ∈ E
    · simp [hx]
    · simp [hx]
  have hmeas {E : Set Tor} (hE : MeasurableSet E) (hE0 : haarAddCircle E = 0) : ∫ x in E, g x ∂ν = 0 := by
    rw [← norm_eq_zero]
    refine le_antisymm (le_of_forall_pos_le_add fun ε hε => ?_) (norm_nonneg _)
    obtain ⟨K, hKE, hK, hKε⟩ := hE.exists_isCompact_sdiff_lt (μ := ρ) (measure_ne_top _ _)
      (ε := ENNReal.ofReal ε) (by simpa using hε)
    have h1 : ∫ x in E, g x ∂ν = ∫ x in E \ K, g x ∂ν := by
      rw [setIntegral_sdiff hK.measurableSet hg.integrableOn hKE, hcomp hK (measure_mono_null hKE hE0), sub_zero]
    rw [h1, zero_add]
    have h2 : ‖∫ x in E \ K, g x ∂ν‖ₑ ≤ ENNReal.ofReal ε := by
      refine (enorm_integral_le_lintegral_enorm _).trans ?_
      rw [← withDensity_apply _ (hE.diff hK.measurableSet)]
      exact hKε.le
    rwa [← ofReal_norm, ENNReal.ofReal_le_ofReal_iff hε.le] at h2
  obtain ⟨N, hN, hN1, hN2⟩ := Measure.mutuallySingular_singularPart ν (haarAddCircle : Measure Tor)
  -- `hN1`: the singular part vanishes on `N`; `hN2`: the complement of `N` is a null set
  have hz : ∀ᵐ x ∂ν.restrict Nᶜ, g x = 0 := by
    refine Integrable.ae_eq_zero_of_forall_setIntegral_eq_zero (μ := ν.restrict Nᶜ) hg.integrableOn fun s hs _ => ?_
    rw [Measure.restrict_restrict hs]
    exact hmeas (hs.inter hN.compl) (measure_mono_null inter_subset_right hN2)
  have hres : ν.restrict N = (haarAddCircle.withDensity (ν.rnDeriv haarAddCircle)).restrict N := by
    conv_lhs => rw [Measure.haveLebesgueDecomposition_add ν (haarAddCircle : Measure Tor)]
    rw [Measure.restrict_add, Measure.restrict_eq_zero.2 hN1, zero_add]
  have hrl : ∀ᵐ x ∂(haarAddCircle : Measure Tor), ν.rnDeriv haarAddCircle x < ∞ := Measure.rnDeriv_lt_top _ _
  have hwN : (haarAddCircle.withDensity (ν.rnDeriv haarAddCircle)) Nᶜ = 0 :=
    withDensity_absolutelyContinuous _ _ hN2
  have hw : (haarAddCircle.withDensity (ν.rnDeriv haarAddCircle)).restrict N = haarAddCircle.withDensity (ν.rnDeriv haarAddCircle) :=
    Measure.restrict_eq_self_of_ae_mem (by rw [ae_iff]; exact hwN)
  refine ⟨fun x => (ν.rnDeriv haarAddCircle x).toReal • g x, ?_, fun φ => ?_⟩
  · rw [← integrable_withDensity_iff_integrable_smul' (Measure.measurable_rnDeriv _ _) hrl, ← hw, ← hres]
    exact hg.integrableOn
  · have hi : Integrable (fun x => φ x * g x) ν := hfi (integrable_cont φ.continuous)
    rw [← integral_add_compl hN hi, hres, hw, integral_withDensity_eq_integral_toReal_smul (Measure.measurable_rnDeriv _ _) hrl]
    have h1 : ∫ x in Nᶜ, φ x * g x ∂ν = 0 := by
      refine integral_eq_zero_of_ae ?_
      filter_upwards [hz] with x hx
      rw [hx, mul_zero]; rfl
    rw [h1, add_zero]
    congr 1; ext x
    simp only [Complex.real_smul]; ring

/-! ### Holomorphic functions -/

theorem int_fourier (n : ℤ) : ∫ x : Tor, AddCircle.fourier n x ∂haarAddCircle = if n = 0 then 1 else 0 := by
  rw [← FMRiesz.mean_apply, FMRiesz.mean_fourier]

/-- The Taylor coefficients at `0`. -/
noncomputable def coeff (f : ℂ → ℂ) (n : ℕ) : ℂ := (n.factorial : ℂ)⁻¹ * iteratedDeriv n f 0

theorem hasSum_coeff {f : ℂ → ℂ} (hf : DifferentiableOn ℂ f (Metric.ball 0 1)) {z : ℂ} (hz : z ∈ Metric.ball (0 : ℂ) 1) :
    HasSum (fun n => coeff f n * z ^ n) (f z) := by
  refine (Complex.hasSum_taylorSeries_on_ball (r := 1) (by simpa using hf) (by simpa using hz)).congr_fun fun n => ?_
  rw [coeff, smul_eq_mul, smul_eq_mul, sub_zero]; ring

theorem mem_ball {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (x : Tor) : (r : ℂ) * e x ∈ Metric.ball (0 : ℂ) 1 := by
  rw [mem_ball_zero_iff, norm_mul, norm_e, mul_one, Complex.norm_real, Real.norm_of_nonneg h0]; exact h1

theorem continuous_circle {f : ℂ → ℂ} (hf : DifferentiableOn ℂ f (Metric.ball 0 1)) {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) :
    Continuous fun x : Tor => f (r * e x) :=
  hf.continuousOn.comp_continuous (continuous_const.mul continuous_e) fun x => mem_ball h0 h1 x

theorem hasSum_int {f : ℂ → ℂ} (hf : DifferentiableOn ℂ f (Metric.ball 0 1)) {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (m : ℤ) :
    HasSum (fun n : ℕ => coeff f n * r ^ n * if m + n = 0 then 1 else 0)
      (∫ x : Tor, AddCircle.fourier m x * f (r * e x) ∂haarAddCircle) := by
  have hs : Summable fun n : ℕ => ‖coeff f n‖ * r ^ n := by
    have := (hasSum_coeff hf (z := r) (by simpa [abs_of_nonneg h0] using h1)).summable.norm
    refine this.congr fun n => ?_
    rw [norm_mul, norm_pow, Complex.norm_real, Real.norm_of_nonneg h0]
  have hn (n : ℕ) (x : Tor) : ‖coeff f n * r ^ n * AddCircle.fourier (m + n) x‖ = ‖coeff f n‖ * r ^ n := by
    rw [norm_mul, norm_mul, norm_pow, Complex.norm_real, Real.norm_of_nonneg h0, AddCircle.fourier_apply, Circle.norm_coe, mul_one]
  have h := hasSum_integral_of_summable_integral_norm (μ := (haarAddCircle : Measure Tor))
    (F := fun (n : ℕ) (x : Tor) => coeff f n * r ^ n * AddCircle.fourier (m + n) x)
    (fun n => integrable_cont (by fun_prop)) (by
      simp only [hn]
      refine hs.congr fun n => ?_
      simp)
  have e1 (x : Tor) : ∑' n : ℕ, coeff f n * r ^ n * AddCircle.fourier (m + n) x = AddCircle.fourier m x * f (r * e x) := by
    rw [← (hasSum_coeff hf (mem_ball h0 h1 x)).tsum_eq, ← tsum_mul_left]
    refine tsum_congr fun n => ?_
    rw [AddCircle.fourier_add, mul_pow, fourier_eq (n : ℤ), zpow_natCast]; ring
  simp only [e1] at h
  refine h.congr_fun fun n => ?_
  rw [integral_const_mul, int_fourier]

theorem int_pos {f : ℂ → ℂ} (hf : DifferentiableOn ℂ f (Metric.ball 0 1)) {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) {m : ℕ} (hm : 0 < m) :
    ∫ x : Tor, AddCircle.fourier (m : ℤ) x * f (r * e x) ∂haarAddCircle = 0 := by
  refine (hasSum_int hf h0 h1 m).unique ?_
  have : (fun n : ℕ => coeff f n * r ^ n * if (m : ℤ) + n = 0 then (1 : ℂ) else 0) = fun _ => 0 := by
    ext n; rw [if_neg (by omega), mul_zero]
  rw [this]; exact hasSum_zero

theorem int_neg {f : ℂ → ℂ} (hf : DifferentiableOn ℂ f (Metric.ball 0 1)) {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (m : ℕ) :
    ∫ x : Tor, AddCircle.fourier (-(m : ℤ)) x * f (r * e x) ∂haarAddCircle = coeff f m * r ^ m := by
  refine (hasSum_int hf h0 h1 (-m)).unique ?_
  have h2 := hasSum_single (f := fun n : ℕ => coeff f n * r ^ n * if -(m : ℤ) + n = 0 then (1 : ℂ) else 0) m
    fun n hn => by rw [if_neg (by omega), mul_zero]
  simpa using h2

/-- A holomorphic function whose means over the circles are bounded is a Poisson integral. -/
theorem exists_PI {f : ℂ → ℂ} (hf : DifferentiableOn ℂ f (Metric.ball 0 1)) {C : ℝ}
    (hC : ∀ r : ℝ, 0 ≤ r → r < 1 → ∫ x : Tor, ‖f (r * e x)‖ ∂haarAddCircle ≤ C) :
    ∃ h : Tor → ℂ, Integrable h haarAddCircle ∧ ∀ r : ℝ, 0 ≤ r → r < 1 → ∀ x, f (r * e x) = PI r h x := by
  set ρ : ℕ → ℝ := fun n => 1 - 1 / ((n : ℝ) + 1) with hρ
  have hρ0 (n : ℕ) : 0 ≤ ρ n := by
    have : 1 / ((n : ℝ) + 1) ≤ 1 := by rw [div_le_one (by positivity)]; linarith [(Nat.cast_nonneg n : (0 : ℝ) ≤ n)]
    simp only [hρ]; linarith
  have hρ1 (n : ℕ) : ρ n < 1 := by have : 0 < 1 / ((n : ℝ) + 1) := by positivity
                                   simp only [hρ]; linarith
  have hρl : Tendsto ρ atTop (𝓝 1) := by
    have := tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ) |>.const_sub 1
    simpa [hρ] using this
  let U : Ultrafilter ℕ := Ultrafilter.of atTop
  have hU : (U : Filter ℕ) ≤ atTop := Ultrafilter.of_le _
  obtain ⟨ν, hν, L, hL, hLν⟩ := exists_dominating (G := fun n x => f (ρ n * e x))
    (fun n => continuous_circle hf (hρ0 n) (hρ1 n)) (fun n => hC _ (hρ0 n) (hρ1 n)) U
  obtain ⟨g, hg, hgL⟩ := exists_density hLν
  have hLpos (m : ℕ) (hm : 0 < m) : L (AddCircle.fourier (m : ℤ)) = 0 :=
    tendsto_nhds_unique (hL _) (tendsto_const_nhds.congr fun n => (int_pos hf (hρ0 n) (hρ1 n) hm).symm)
  have hLneg (m : ℕ) : L (AddCircle.fourier (-(m : ℤ))) = coeff f m := by
    refine tendsto_nhds_unique (hL _) (Tendsto.congr (fun n => (int_neg hf (hρ0 n) (hρ1 n) m).symm) ?_)
    have h1 : Tendsto (fun n => coeff f m * ((ρ n : ℝ) : ℂ) ^ m) atTop (𝓝 (coeff f m * ((1 : ℝ) : ℂ) ^ m)) :=
      ((((Complex.continuous_ofReal.tendsto 1).comp hρl).pow m).const_mul _)
    rw [Complex.ofReal_one, one_pow, mul_one] at h1
    exact h1.mono_left hU
  obtain ⟨k, hk, hkL⟩ := exists_haar_density hg fun n hn => by rw [← hgL]; exact hLpos n hn
  refine ⟨k, hk, fun r h0 h1 x => ?_⟩
  refine HasSum.unique ?_ (hasSum_PI h0 h1 hk x)
  have s1 : HasSum (fun n : ℕ => ((r ^ (n : ℤ).natAbs : ℝ) : ℂ) *
      (AddCircle.fourier (n : ℤ) x * ∫ t, AddCircle.fourier (-(n : ℤ)) t * k t ∂haarAddCircle)) (f (r * e x)) := by
    refine (hasSum_coeff hf (mem_ball h0 h1 x)).congr_fun fun n => ?_
    rw [← hkL, ← hgL, hLneg, fourier_eq, Int.natAbs_natCast, zpow_natCast, mul_pow]; push_cast; ring
  have s2 : HasSum (fun n : ℕ => ((r ^ (-((n : ℤ) + 1)).natAbs : ℝ) : ℂ) *
      (AddCircle.fourier (-((n : ℤ) + 1)) x * ∫ t, AddCircle.fourier (-(-((n : ℤ) + 1))) t * k t ∂haarAddCircle)) 0 := by
    have (n : ℕ) : ∫ t : Tor, AddCircle.fourier (-(-((n : ℤ) + 1))) t * k t ∂haarAddCircle = 0 := by
      have h3 := hLpos (n + 1) n.succ_pos
      rw [hgL, hkL] at h3
      rw [neg_neg]; exact_mod_cast h3
    simp only [this, mul_zero]; exact hasSum_zero
  simpa using HasSum.of_nat_of_neg_add_one (f := fun n : ℤ => ((r ^ n.natAbs : ℝ) : ℂ) *
      (AddCircle.fourier n x * ∫ t, AddCircle.fourier (-n) t * k t ∂haarAddCircle)) s1 s2

/-- Q4455033, **Fatou's theorem**: let `f` be holomorphic in the open unit disc, `1 ≤ p < ∞`, and let the `L^p` norms of the
functions `θ ↦ f(r e^{iθ})`, `0 ≤ r < 1`, be bounded. Then there is a function `f₁` in `L^p` of the circle such that
`f(r e^{iθ}) → f₁(θ)` as `r → 1` for almost every `θ`, and `f(r ·) → f₁` in the `L^p` norm. (The circle is `ℝ / 2πℤ` with its
normalised invariant measure, and `e x = e^{ix}`.) -/
theorem fatou {f : ℂ → ℂ} (hf : DifferentiableOn ℂ f (Metric.ball 0 1)) {p : ℝ≥0∞} (hp : 1 ≤ p) (hp' : p ≠ ∞) {C : ℝ≥0∞}
    (hC : C ≠ ∞) (h : ∀ r : ℝ, 0 ≤ r → r < 1 → eLpNorm (fun x : Tor => f (r * e x)) p haarAddCircle ≤ C) :
    ∃ f₁ : Tor → ℂ, MemLp f₁ p haarAddCircle ∧
      (∀ᵐ x ∂(haarAddCircle : Measure Tor), Tendsto (fun r : ℝ => f (r * e x)) (𝓝[<] 1) (𝓝 (f₁ x))) ∧
      Tendsto (fun r : ℝ => eLpNorm (fun x : Tor => f (r * e x) - f₁ x) p haarAddCircle) (𝓝[<] 1) (𝓝 0) := by
  have h1 (r : ℝ) (h0 : 0 ≤ r) (h1 : r < 1) : ∫ x : Tor, ‖f (r * e x)‖ ∂haarAddCircle ≤ C.toReal := by
    have hc := continuous_circle hf h0 h1
    have h2 := (eLpNorm_le_eLpNorm_of_exponent_le (μ := (haarAddCircle : Measure Tor)) (f := fun x => f (r * e x)) hp).trans (h r h0 h1)
    rw [eLpNorm_one_eq_lintegral_enorm hc.aestronglyMeasurable, ← ofReal_integral_norm_eq_lintegral_enorm (integrable_cont hc)] at h2
    exact (ENNReal.ofReal_le_iff_le_toReal hC).1 h2
  obtain ⟨k, hk, hkf⟩ := exists_PI hf h1
  have hlim : ∀ᵐ x ∂(haarAddCircle : Measure Tor), Tendsto (fun r : ℝ => f (r * e x)) (𝓝[<] 1) (𝓝 (k x)) := by
    filter_upwards [tendsto_PI hk] with x hx
    refine hx.congr' ?_
    filter_upwards [Ico_mem_nhdsLT (show (0 : ℝ) < 1 by norm_num)] with r hr
    exact (hkf r hr.1 hr.2 x).symm
  obtain ⟨s, -, hs, hsl⟩ := exists_seq_strictMono_tendsto' (show (0 : ℝ) < 1 by norm_num)
  have hkp : MemLp k p haarAddCircle := by
    have h3 := Lp.eLpNorm_lim_le_liminf_eLpNorm (p := p) (μ := (haarAddCircle : Measure Tor)) (f := fun n x => f (s n * e x))
      (fun n => (continuous_circle hf (hs n).1.le (hs n).2).aestronglyMeasurable) k hk.aestronglyMeasurable (by
        filter_upwards [hlim] with x hx
        exact hx.comp (tendsto_nhdsWithin_iff.2 ⟨hsl, .of_forall fun n => (hs n).2⟩))
    refine (memLp_iff_eLpNorm_of_pos (one_pos.trans_le hp)).2 ((h3.trans ?_).trans_lt (lt_top_iff_ne_top.2 hC))
    exact (liminf_le_liminf (.of_forall fun n => h _ (hs n).1.le (hs n).2)).trans (by simp)
  refine ⟨k, hkp, hlim, (tendsto_eLpNorm_PI hp hp' hkp).congr' ?_⟩
  filter_upwards [Ico_mem_nhdsLT (show (0 : ℝ) < 1 by norm_num)] with r hr
  simp only [hkf r hr.1 hr.2]

/-- The case of bounded functions: a bounded holomorphic function in the unit disc has radial limits almost everywhere. -/
theorem fatou_bounded {f : ℂ → ℂ} (hf : DifferentiableOn ℂ f (Metric.ball 0 1)) {M : ℝ} (hM : ∀ z ∈ Metric.ball (0 : ℂ) 1, ‖f z‖ ≤ M) :
    ∃ f₁ : Tor → ℂ, (∀ᵐ x ∂(haarAddCircle : Measure Tor), ‖f₁ x‖ ≤ M) ∧
      ∀ᵐ x ∂(haarAddCircle : Measure Tor), Tendsto (fun r : ℝ => f (r * e x)) (𝓝[<] 1) (𝓝 (f₁ x)) := by
  obtain ⟨k, -, hk, -⟩ := fatou hf le_rfl ENNReal.one_ne_top (C := ENNReal.ofReal M) ENNReal.ofReal_ne_top fun r h0 h1 => by
    rw [eLpNorm_one_eq_lintegral_enorm (continuous_circle hf h0 h1).aestronglyMeasurable]
    calc _ ≤ ∫⁻ _ : Tor, ENNReal.ofReal M ∂haarAddCircle := lintegral_mono fun x => by
          rw [← ofReal_norm]; exact ENNReal.ofReal_le_ofReal (hM _ (mem_ball h0 h1 x))
      _ = _ := by simp
  refine ⟨k, ?_, hk⟩
  filter_upwards [hk] with x hx
  refine le_of_tendsto hx.norm ?_
  filter_upwards [Ico_mem_nhdsLT (show (0 : ℝ) < 1 by norm_num)] with r hr
  exact hM _ (mem_ball hr.1 hr.2 x)

end Thousand.Fatou
