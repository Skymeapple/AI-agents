import Mathlib
import Undergrad.DistributionsExtraWave3

/-!
# The wave equation in two space dimensions

Entry 133 of the undergraduate list: Hadamard's method of descent. A solution in the plane is a
solution in space that does not depend on the third coordinate; Kirchhoff's formula becomes
Poisson's formula.
-/

open MeasureTheory Filter Topology Set Metric Module
open scoped ContDiff
open InnerProductSpace Laplacian

set_option linter.unusedSectionVars false

namespace Undergrad.Wave2

open Undergrad.Wave3

section Polar

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- Integration in polar coordinates. -/
lemma integral_polar [Nontrivial E] {G : E → ℝ} (hG : Integrable G) :
    ∫ x, G x = ∫ r in Ioi (0 : ℝ), r ^ (finrank ℝ E - 1) *
      ∫ ξ : sphere (0 : E) 1, G (r • (ξ : E)) ∂(surf E) := by
  have hmp := (volume : Measure E).measurePreserving_homeomorphUnitSphereProd
  have hemb := (homeomorphUnitSphereProd E).measurableEmbedding
  set g : sphere (0 : E) 1 × Ioi (0 : ℝ) → ℝ := fun p => G ((p.2 : ℝ) • (p.1 : E)) with hg
  have hcomp : ∀ x : ({0}ᶜ : Set E), g (homeomorphUnitSphereProd E x) = G x := fun x => by
    have := homeomorphUnitSphereProd_symm_apply_coe E (homeomorphUnitSphereProd E x)
    rw [Homeomorph.symm_apply_apply] at this
    rw [hg, this]
  have hgi : Integrable g ((surf E).prod (Measure.volumeIoiPow (finrank ℝ E - 1))) := by
    rw [← hmp.integrable_comp_emb hemb]
    have h1 : IntegrableOn G ({0}ᶜ : Set E) := hG.integrableOn
    rw [integrableOn_iff_comap_subtypeVal (measurableSet_singleton _).compl] at h1
    refine h1.congr (Eventually.of_forall fun x : ({0}ᶜ : Set E) => ?_)
    exact (hcomp x).symm
  calc ∫ x, G x = ∫ x : ({0}ᶜ : Set E), G x ∂((volume : Measure E).comap Subtype.val) := by
        rw [integral_subtype_comap (measurableSet_singleton _).compl G, restrict_compl_singleton]
    _ = ∫ p, g p ∂(surf E).prod (Measure.volumeIoiPow (finrank ℝ E - 1)) := by
        rw [← hmp.integral_comp hemb]
        exact integral_congr_ae (Eventually.of_forall fun x => (hcomp x).symm)
    _ = ∫ r : Ioi (0 : ℝ), (∫ ξ : sphere (0 : E) 1, G ((r : ℝ) • (ξ : E)) ∂(surf E))
          ∂(Measure.volumeIoiPow (finrank ℝ E - 1)) := integral_prod_symm _ hgi
    _ = _ := by
        simp only [Measure.volumeIoiPow, ENNReal.ofReal]
        rw [integral_withDensity_eq_integral_smul (by fun_prop),
          integral_subtype_comap measurableSet_Ioi fun r : ℝ =>
            Real.toNNReal (r ^ (finrank ℝ E - 1)) • ∫ ξ : sphere (0 : E) 1, G (r • (ξ : E)) ∂(surf E)]
        refine setIntegral_congr_fun measurableSet_Ioi fun r hr => ?_
        rw [NNReal.smul_def, Real.coe_toNNReal _ (pow_nonneg (le_of_lt hr) _), smul_eq_mul]

lemma integral_ball [Nontrivial E] {H : E → ℝ} (hH : Continuous H) {s : ℝ} (hs : 0 ≤ s) :
    ∫ x in ball (0 : E) s, H x = ∫ r in (0 : ℝ)..s, r ^ (finrank ℝ E - 1) *
      ∫ ξ : sphere (0 : E) 1, H (r • (ξ : E)) ∂(surf E) := by
  have hi : IntegrableOn H (ball (0 : E) s) :=
    (hH.continuousOn.integrableOn_compact (isCompact_closedBall (0 : E) s)).mono_set
      ball_subset_closedBall
  rw [← integral_indicator measurableSet_ball, integral_polar (hi.integrable_indicator
    measurableSet_ball), intervalIntegral.integral_of_le hs, integral_Ioc_eq_integral_Ioo,
    ← integral_indicator measurableSet_Ioi, ← integral_indicator measurableSet_Ioo]
  refine integral_congr_ae (Eventually.of_forall fun r => ?_)
  by_cases h0 : 0 < r
  · by_cases h1 : r < s
    · rw [indicator_of_mem (show r ∈ Ioi (0 : ℝ) from h0), indicator_of_mem (show r ∈ Ioo 0 s from
        ⟨h0, h1⟩)]
      congr 1
      refine integral_congr_ae (Eventually.of_forall fun ξ => indicator_of_mem ?_ _)
      simpa [norm_smul, abs_of_pos h0] using h1
    · rw [indicator_of_mem (show r ∈ Ioi (0 : ℝ) from h0),
        indicator_of_notMem (fun h : r ∈ Ioo 0 s => h1 h.2)]
      have : ∀ ξ : sphere (0 : E) 1, (ball (0 : E) s).indicator H (r • (ξ : E)) = 0 := fun ξ =>
        indicator_of_notMem (by simpa [norm_smul, abs_of_pos h0] using h1) _
      simp [this]
  · rw [indicator_of_notMem (fun h : r ∈ Ioi (0 : ℝ) => h0 h),
      indicator_of_notMem (fun h : r ∈ Ioo 0 s => h0 h.1)]

end Polar

variable {F : Type*} [NormedAddCommGroup F] [InnerProductSpace ℝ F] [FiniteDimensional ℝ F]
  [MeasurableSpace F] [BorelSpace F]

/-- The product of `F` with a line, with its Euclidean structure. -/
abbrev Cyl (F : Type*) := WithLp 2 (F × ℝ)

/-- The projection `F × ℝ → F`. -/
noncomputable abbrev pr (F : Type*) [NormedAddCommGroup F] [InnerProductSpace ℝ F] : Cyl F →L[ℝ] F :=
  WithLp.fstL 2 ℝ F ℝ

/-- The inclusion `x ↦ (x, 0)`. -/
noncomputable def inc (F : Type*) [NormedAddCommGroup F] [InnerProductSpace ℝ F] : F →L[ℝ] Cyl F :=
  (WithLp.prodContinuousLinearEquiv 2 ℝ F ℝ).symm.toContinuousLinearMap.comp
    (ContinuousLinearMap.inl ℝ F ℝ)

lemma pr_inc (x : F) : pr F (inc F x) = x := rfl

lemma finrank_cyl : finrank ℝ (Cyl F) = finrank ℝ F + 1 := by
  rw [(WithLp.linearEquiv 2 ℝ (F × ℝ)).finrank_eq, finrank_prod, finrank_self]

/-! ### The projection of the sphere to the disc -/

lemma integral_ball_cyl {h : F → ℝ} (hh : Continuous h) (s : ℝ) (hs : 0 ≤ s) :
    ∫ z in ball (0 : Cyl F) s, h (pr F z) = ∫ y : F, h y * (2 * √(s ^ 2 - ‖y‖ ^ 2)) := by
  set A : Set (F × ℝ) := {q | q.2 ^ 2 < s ^ 2 - ‖q.1‖ ^ 2} with hA
  set G : F × ℝ → ℝ := A.indicator fun q => h q.1 with hG
  have hmp := WithLp.volume_preserving_ofLp F ℝ
  have hemb : MeasurableEmbedding (@WithLp.ofLp 2 (F × ℝ)) :=
    (MeasurableEquiv.toLp 2 (F × ℝ)).symm.measurableEmbedding
  have hc : ∀ z : Cyl F, (ball (0 : Cyl F) s).indicator (fun z => h (pr F z)) z = G z.ofLp :=
    fun z => by
    have h1 : z ∈ ball (0 : Cyl F) s ↔ z.ofLp ∈ A := by
      rw [mem_ball_zero_iff, hA, mem_ofPred_eq, ← sq_lt_sq₀ (norm_nonneg _) hs,
        WithLp.prod_norm_sq_eq_of_L2, Real.norm_eq_abs, sq_abs]
      change ‖z.ofLp.1‖ ^ 2 + z.ofLp.2 ^ 2 < s ^ 2 ↔ _
      constructor <;> intro h <;> linarith
    by_cases h2 : z ∈ ball (0 : Cyl F) s
    · rw [indicator_of_mem h2, hG, indicator_of_mem (h1.1 h2)]; rfl
    · rw [indicator_of_notMem h2, hG, indicator_of_notMem fun h => h2 (h1.2 h)]
  have hi : Integrable ((ball (0 : Cyl F) s).indicator fun z => h (pr F z)) :=
    (((hh.comp (pr F).continuous).continuousOn.integrableOn_compact
      (isCompact_closedBall (0 : Cyl F) s)).mono_set ball_subset_closedBall).integrable_indicator
      measurableSet_ball
  have hGi : Integrable G := by
    rw [← hmp.integrable_comp_emb hemb]
    exact hi.congr (Eventually.of_forall hc)
  rw [← integral_indicator measurableSet_ball]
  calc _ = ∫ z : Cyl F, G z.ofLp := integral_congr_ae (Eventually.of_forall hc)
    _ = ∫ q : F × ℝ, G q := hmp.integral_comp hemb G
    _ = ∫ y : F, ∫ τ : ℝ, G (y, τ) := integral_prod _ hGi
    _ = _ := by
      refine integral_congr_ae (Eventually.of_forall fun y => ?_)
      have h1 : ∀ τ, G (y, τ) =
          (Ioo (-√(s ^ 2 - ‖y‖ ^ 2)) √(s ^ 2 - ‖y‖ ^ 2)).indicator (fun _ => h y) τ := fun τ => by
        have h2 : (y, τ) ∈ A ↔ τ ∈ Ioo (-√(s ^ 2 - ‖y‖ ^ 2)) √(s ^ 2 - ‖y‖ ^ 2) := Real.sq_lt
        by_cases h3 : (y, τ) ∈ A
        · rw [hG, indicator_of_mem h3, indicator_of_mem (h2.1 h3)]
        · rw [hG, indicator_of_notMem h3, indicator_of_notMem fun h => h3 (h2.2 h)]
      simp only [h1]
      rw [integral_indicator measurableSet_Ioo, setIntegral_const, smul_eq_mul, mul_comm,
        Real.volume_real_Ioo_of_le (by linarith [Real.sqrt_nonneg (s ^ 2 - ‖y‖ ^ 2)])]
      ring

/-- The weight of Poisson's formula is integrable over the unit disc. -/
lemma integrableOn_weight (hd : finrank ℝ F = 2) :
    IntegrableOn (fun y : F => (√(1 - ‖y‖ ^ 2))⁻¹) (ball 0 1) := by
  have : Nontrivial F := Module.nontrivial_of_finrank_pos (R := ℝ) (by omega)
  rw [integrableOn_fun_norm_addHaar volume (f := fun r : ℝ => (√(1 - r ^ 2))⁻¹), hd]
  have h1 : IntegrableOn (fun r : ℝ => r * (√(1 - r ^ 2))⁻¹) (Ioc 0 1) := by
    refine intervalIntegral.integrableOn_deriv_of_nonneg (g := fun r : ℝ => -√(1 - r ^ 2))
      (by fun_prop) (fun r hr => ?_) fun r hr => mul_nonneg hr.1.le (by positivity)
    have h2 : 0 < 1 - r ^ 2 := by nlinarith [hr.1, hr.2]
    have h3 := (((hasDerivAt_pow 2 r).const_sub 1).sqrt h2.ne').neg
    refine h3.congr_deriv ?_
    have := (Real.sqrt_pos.2 h2).ne'
    push_cast; field_simp
  exact (h1.mono_set Ioo_subset_Ioc_self).congr_fun (fun r _ => by simp) measurableSet_Ioo

/-- **Projection of the sphere to the disc**: `∫_{S²} h(Pξ) dσ(ξ) = 2 ∫_{|y|<1} h(y)/√(1-|y|²) dy`. -/
theorem integral_sphere_pr (hd : finrank ℝ F = 2) {h : F → ℝ} (hh : Continuous h) :
    ∫ ξ : sphere (0 : Cyl F) 1, h (pr F ξ) ∂(surf (Cyl F)) =
      2 * ∫ y in ball (0 : F) 1, h y * (√(1 - ‖y‖ ^ 2))⁻¹ := by
  have hd3 : finrank ℝ (Cyl F) = 3 := by rw [finrank_cyl, hd]
  have : Nontrivial (Cyl F) := Module.nontrivial_of_finrank_pos (R := ℝ) (by omega)
  set A : ℝ → ℝ := fun s => ∫ z in ball (0 : Cyl F) s, h (pr F z)
  set S : ℝ → ℝ := fun r => ∫ ξ : sphere (0 : Cyl F) 1, h (pr F (r • (ξ : Cyl F))) ∂(surf (Cyl F))
  have hH : Continuous fun z : Cyl F => h (pr F z) := hh.comp (pr F).continuous
  have hS : Continuous S := continuous_sphInt (P := ℝ) (E := Cyl F)
    (G := fun q : ℝ × Cyl F => h (pr F (q.1 • q.2))) (hH.comp (by fun_prop))
  have hA1 : ∀ s, 0 ≤ s → A s = ∫ r in (0 : ℝ)..s, r ^ 2 * S r := fun s hs => by
    have := integral_ball hH hs
    rwa [hd3] at this
  have hc2 : Continuous fun r : ℝ => r ^ 2 * S r := by fun_prop
  -- the limit of the difference quotients, from polar coordinates
  have l1 : Tendsto (fun s : ℝ => (A 1 - A s) / (1 - s)) (𝓝[<] 1) (𝓝 (S 1)) := by
    have h1 : HasDerivAt (fun s => ∫ r in (0 : ℝ)..s, r ^ 2 * S r) ((1 : ℝ) ^ 2 * S 1) 1 :=
      intervalIntegral.integral_hasDerivAt_right (hc2.intervalIntegrable _ _)
        hc2.stronglyMeasurable.stronglyMeasurableAtFilter hc2.continuousAt
    have h2 := (hasDerivAt_iff_tendsto_slope.1 h1).mono_left
      (nhdsWithin_mono 1 (fun s hs => ne_of_lt hs : Iio (1 : ℝ) ⊆ {1}ᶜ))
    rw [one_pow, one_mul] at h2
    refine h2.congr' ?_
    filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (Ioi_mem_nhds one_pos)]
      with s (hs : s < 1) (hs0 : 0 < s)
    rw [slope_def_field, hA1 1 zero_le_one, hA1 s hs0.le, ← neg_sub (1 : ℝ) s, div_neg,
      ← neg_div, neg_sub]
  -- the same limit from the slices
  obtain ⟨M, hM⟩ := (isCompact_closedBall (0 : F) 1).exists_bound_of_continuousOn hh.continuousOn
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM 0 (by simp))
  have l2 : Tendsto (fun s : ℝ => ∫ y : F, h y * (2 * √(1 ^ 2 - ‖y‖ ^ 2) -
      2 * √(s ^ 2 - ‖y‖ ^ 2)) / (1 - s)) (𝓝[<] 1)
      (𝓝 (∫ y : F, (ball (0 : F) 1).indicator (fun y => 2 * (h y * (√(1 - ‖y‖ ^ 2))⁻¹)) y)) := by
    refine tendsto_integral_filter_of_dominated_convergence
      ((ball (0 : F) 1).indicator fun y => M * 4 * (√(1 - ‖y‖ ^ 2))⁻¹)
      (Eventually.of_forall fun s => (by fun_prop : Continuous _).aestronglyMeasurable) ?_
      ((integrable_indicator_iff measurableSet_ball).2 ((integrableOn_weight hd).const_mul _)) ?_
    · filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (Ioi_mem_nhds one_pos)]
        with s (hs : s < 1) (hs0 : 0 < s)
      refine Eventually.of_forall fun y => ?_
      by_cases hy : y ∈ ball (0 : F) 1
      · rw [indicator_of_mem hy]
        have hy1 : ‖y‖ < 1 := by simpa using hy
        have h1 : 0 < 1 - ‖y‖ ^ 2 := by nlinarith [norm_nonneg y]
        set a := √(1 - ‖y‖ ^ 2) with ha
        have ha0 : 0 < a := Real.sqrt_pos.2 h1
        have ha2 : a ^ 2 = 1 - ‖y‖ ^ 2 := Real.sq_sqrt h1.le
        set b := √(s ^ 2 - ‖y‖ ^ 2) with hb
        have hb0 : 0 ≤ b := Real.sqrt_nonneg _
        have hba : b ≤ a := Real.sqrt_le_sqrt (by nlinarith)
        have hb2 : s ^ 2 - ‖y‖ ^ 2 ≤ b ^ 2 := by
          rcases le_total 0 (s ^ 2 - ‖y‖ ^ 2) with h | h
          · exact (Real.sq_sqrt h).ge
          · exact h.trans (sq_nonneg _)
        rw [one_pow, ← ha, norm_div, norm_mul, Real.norm_of_nonneg (by linarith : 0 ≤ 1 - s),
          Real.norm_of_nonneg (by linarith : 0 ≤ 2 * a - 2 * b), div_le_iff₀ (by linarith)]
        have h2 : 2 * a - 2 * b ≤ 4 * a⁻¹ * (1 - s) := by
          rw [mul_assoc, mul_comm a⁻¹, ← mul_assoc, ← div_eq_mul_inv, le_div_iff₀ ha0]
          nlinarith [mul_nonneg hb0 (sub_nonneg.2 hba), mul_nonneg hb0 ha0.le]
        calc _ ≤ M * (4 * a⁻¹ * (1 - s)) :=
              mul_le_mul (hM y (ball_subset_closedBall hy)) h2 (by linarith) hM0
          _ = _ := by ring
      · rw [indicator_of_notMem hy]
        have hy1 : 1 ≤ ‖y‖ := by simpa using hy
        rw [Real.sqrt_eq_zero_of_nonpos (by nlinarith), Real.sqrt_eq_zero_of_nonpos (by nlinarith)]
        simp
    · refine Eventually.of_forall fun y => ?_
      by_cases hy : y ∈ ball (0 : F) 1
      · rw [indicator_of_mem hy]
        have hy1 : ‖y‖ < 1 := by simpa using hy
        have h1 : 0 < (1 : ℝ) ^ 2 - ‖y‖ ^ 2 := by nlinarith [norm_nonneg y]
        have h2 : HasDerivAt (fun s : ℝ => 2 * √(s ^ 2 - ‖y‖ ^ 2)) (2 * (√(1 - ‖y‖ ^ 2))⁻¹) 1 := by
          have h3 := (((hasDerivAt_pow 2 (1 : ℝ)).sub_const (‖y‖ ^ 2)).sqrt h1.ne').const_mul 2
          refine h3.congr_deriv ?_
          rw [one_pow] at h1 ⊢
          have := (Real.sqrt_pos.2 h1).ne'
          push_cast; field_simp
        have h3 := ((hasDerivAt_iff_tendsto_slope.1 h2).mono_left
          (nhdsWithin_mono 1 (fun s hs => ne_of_lt hs : Iio (1 : ℝ) ⊆ {1}ᶜ))).const_mul (h y)
        rw [show h y * (2 * (√(1 - ‖y‖ ^ 2))⁻¹) = 2 * (h y * (√(1 - ‖y‖ ^ 2))⁻¹) by ring] at h3
        refine h3.congr fun s => ?_
        rw [slope_def_field, ← neg_sub (1 : ℝ) s, div_neg, ← neg_div, neg_sub, mul_div_assoc]
      · rw [indicator_of_notMem hy]
        have hy1 : 1 ≤ ‖y‖ := by simpa using hy
        refine tendsto_const_nhds.congr' ?_
        filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (Ioi_mem_nhds one_pos)]
          with s (hs : s < 1) (hs0 : 0 < s)
        rw [Real.sqrt_eq_zero_of_nonpos (by nlinarith), Real.sqrt_eq_zero_of_nonpos (by nlinarith)]
        simp
  have hint : ∀ s : ℝ, Integrable fun y : F => h y * (2 * √(s ^ 2 - ‖y‖ ^ 2)) := fun s => by
    refine (by fun_prop : Continuous _).integrable_of_hasCompactSupport
      (HasCompactSupport.intro (isCompact_closedBall (0 : F) |s|) fun y hy => ?_)
    have hy1 : |s| < ‖y‖ := by simpa using hy
    rw [Real.sqrt_eq_zero_of_nonpos (by nlinarith [abs_nonneg s, sq_abs s])]; simp
  have hlim : S 1 = ∫ y : F, (ball (0 : F) 1).indicator
      (fun y => 2 * (h y * (√(1 - ‖y‖ ^ 2))⁻¹)) y := by
    refine tendsto_nhds_unique l1 (l2.congr' ?_)
    filter_upwards [mem_nhdsWithin_of_mem_nhds (Ioi_mem_nhds one_pos)] with s (hs0 : 0 < s)
    rw [integral_div]
    congr 1
    simp only [mul_sub]
    rw [integral_sub (hint 1) (hint s)]
    exact congrArg₂ _ (integral_ball_cyl hh 1 zero_le_one).symm (integral_ball_cyl hh s hs0.le).symm
  rw [integral_indicator measurableSet_ball, integral_const_mul] at hlim
  rw [← hlim]
  simp [S]

/-! ### Descent -/

/-- The Laplacian of a function that does not depend on the last coordinate. -/
lemma laplacian_comp_pr {f : F → ℝ} (hf : ContDiff ℝ 2 f) (z : Cyl F) :
    (Δ (fun z => f (pr F z))) z = (Δ f) (pr F z) := by
  rw [laplacian_eq_iteratedFDeriv_orthonormalBasis _
    ((stdOrthonormalBasis ℝ F).prod (OrthonormalBasis.singleton (Fin 1) ℝ)),
    laplacian_eq_iteratedFDeriv_stdOrthonormalBasis]
  have h1 := (pr F).iteratedFDeriv_comp_right hf z (i := 2) le_rfl
  change iteratedFDeriv ℝ 2 (fun z => f (pr F z)) z = _ at h1
  simp only [h1, Fintype.sum_sum_type, ContinuousMultilinearMap.compContinuousLinearMap_apply]
  have e : ∀ a : Cyl F, (fun i => pr F ((![a, a] : Fin 2 → Cyl F) i)) = ![pr F a, pr F a] :=
    fun a => by ext i; fin_cases i <;> rfl
  simp only [e]
  have e0 : ∀ i : Fin 1, pr F (((stdOrthonormalBasis ℝ F).prod
      (OrthonormalBasis.singleton (Fin 1) ℝ)) (Sum.inr i)) = 0 := fun i => by
    simp [OrthonormalBasis.prod_apply]
  have e1 : ∀ i, pr F (((stdOrthonormalBasis ℝ F).prod
      (OrthonormalBasis.singleton (Fin 1) ℝ)) (Sum.inl i)) = stdOrthonormalBasis ℝ F i := fun i => by
    simp [OrthonormalBasis.prod_apply]
  simp only [e0, e1]
  have : iteratedFDeriv ℝ 2 f (pr F z) ![0, 0] = 0 :=
    ContinuousMultilinearMap.map_coord_zero _ (0 : Fin 2) rfl
  rw [Fintype.sum_eq_zero _ fun _ => this, add_zero]

/-- A function on `F` solves the wave equation iff its extension to `F × ℝ` does. -/
lemma isWaveSolution_lift {c : ℝ} {u : F → ℝ → ℝ} :
    IsWaveSolution c (fun z : Cyl F => u (pr F z)) ↔ IsWaveSolution c u := by
  have slice : ∀ {u : F → ℝ → ℝ}, ContDiff ℝ 2 (fun p : F × ℝ => u p.1 p.2) → ∀ t,
      ContDiff ℝ 2 fun y => u y t := fun h t => h.comp (f := fun y : F => (y, t)) (by fun_prop)
  constructor
  · rintro ⟨h1, h2⟩
    have h3 : ContDiff ℝ 2 fun p : F × ℝ => u p.1 p.2 :=
      h1.comp (f := fun p : F × ℝ => (inc F p.1, p.2)) (by fun_prop)
    refine ⟨h3, fun x t => ?_⟩
    have := h2 (inc F x) t
    rwa [laplacian_comp_pr (slice h3 t)] at this
  · rintro ⟨h1, h2⟩
    refine ⟨h1.comp (f := fun p : Cyl F × ℝ => (pr F p.1, p.2)) (by fun_prop), fun z t => ?_⟩
    rw [laplacian_comp_pr (slice h1 t)]
    exact h2 (pr F z) t

/-- Entry 133: **Poisson's formula** in the plane,
`u(x, t) = (2π)⁻¹ ∫_{|y|<1} (f(z) + ct Df(z)y + t g(z)) / √(1 - |y|²) dy`, `z = x + ct y`. -/
noncomputable def poisson (c : ℝ) (f g : F → ℝ) (x : F) (t : ℝ) : ℝ :=
  (2 * Real.pi)⁻¹ * ∫ y in ball (0 : F) 1, (f (x + (c * t) • y) +
    c * t * fderiv ℝ f (x + (c * t) • y) y + t * g (x + (c * t) • y)) * (√(1 - ‖y‖ ^ 2))⁻¹

lemma surf_three (hd : finrank ℝ F = 2) : (surf (Cyl F)).real univ = 4 * Real.pi := by
  have hd3 : finrank ℝ (Cyl F) = 3 := by rw [finrank_cyl, hd]
  rw [Measure.toSphere_real_apply_univ, hd3, measureReal_def,
    InnerProductSpace.volume_ball_of_dim_odd (k := 1) hd3, hd3]
  simp [Nat.doubleFactorial]
  rw [ENNReal.toReal_ofReal (by positivity)]
  ring

/-- Kirchhoff's formula for data independent of the third coordinate is Poisson's formula. -/
theorem kirchhoff_lift (hd : finrank ℝ F = 2) (c : ℝ) {f g : F → ℝ} (hf : ContDiff ℝ 1 f)
    (hg : Continuous g) (z : Cyl F) (t : ℝ) :
    kirchhoff c (fun z => f (pr F z)) (fun z => g (pr F z)) z t = poisson c f g (pr F z) t := by
  have hc0 := hf.continuous
  have hc1 : Continuous (fderiv ℝ f) := hf.continuous_fderiv (by simp)
  have h1 := integral_sphere_pr hd (h := fun y => f (pr F z + (c * t) • y) +
    c * t * fderiv ℝ f (pr F z + (c * t) • y) y + t * g (pr F z + (c * t) • y)) (by fun_prop)
  rw [kirchhoff, poisson, surf_three hd]
  have h2 : ∀ ξ : Cyl F, fderiv ℝ (fun z => f (pr F z)) (z + (c * t) • ξ) ξ =
      fderiv ℝ f (pr F z + (c * t) • pr F ξ) (pr F ξ) := fun ξ => by
    have := ((hf.differentiable (by simp)) (pr F (z + (c * t) • ξ))).hasFDerivAt.comp
      (z + (c * t) • ξ) (pr F).hasFDerivAt
    rw [map_add, map_smul] at this
    exact congrArg (fun L : Cyl F →L[ℝ] ℝ => L ξ) this.fderiv
  simp only [h2, map_add, map_smul]
  rw [h1]
  ring

/-- Entry 133: in two space dimensions, for `f` of class `C³` and `g` of class `C²`, **Poisson's
formula gives the unique classical solution** of `u_tt = c² Δu` on `F × ℝ` with `u(x, 0) = f(x)` and
`u_t(x, 0) = g(x)`. -/
theorem wave_two_existsUnique (hd : finrank ℝ F = 2) (c : ℝ) {f g : F → ℝ} (hf : ContDiff ℝ 3 f)
    (hg : ContDiff ℝ 2 g) (u : F → ℝ → ℝ) :
    (IsWaveSolution c u ∧ (∀ x, u x 0 = f x) ∧ ∀ x, deriv (fun t => u x t) 0 = g x) ↔
      u = poisson c f g := by
  have hd3 : finrank ℝ (Cyl F) = 3 := by rw [finrank_cyl, hd]
  have hf' : ContDiff ℝ 3 fun z : Cyl F => f (pr F z) := hf.comp (pr F).contDiff
  have hg' : ContDiff ℝ 2 fun z : Cyl F => g (pr F z) := hg.comp (pr F).contDiff
  have key := wave_three_existsUnique hd3 c hf' hg' (fun z => u (pr F z))
  have h1 : (IsWaveSolution c u ∧ (∀ x, u x 0 = f x) ∧ ∀ x, deriv (fun t => u x t) 0 = g x) ↔
      (IsWaveSolution c (fun z : Cyl F => u (pr F z)) ∧ (∀ z : Cyl F, u (pr F z) 0 = f (pr F z)) ∧
        ∀ z : Cyl F, deriv (fun t => u (pr F z) t) 0 = g (pr F z)) := by
    rw [isWaveSolution_lift]
    exact and_congr_right fun _ => ⟨fun h => ⟨fun z => h.1 _, fun z => h.2 _⟩,
      fun h => ⟨fun x => h.1 (inc F x), fun x => h.2 (inc F x)⟩⟩
  rw [h1, key]
  have h2 : kirchhoff c (fun z : Cyl F => f (pr F z)) (fun z => g (pr F z)) =
      fun z => poisson c f g (pr F z) :=
    funext fun z => funext fun t => kirchhoff_lift hd c (hf.of_le (by norm_num)) hg.continuous z t
  rw [h2]
  exact ⟨fun h => funext fun x => congrFun h (inc F x), fun h => by rw [h]⟩

end Undergrad.Wave2
