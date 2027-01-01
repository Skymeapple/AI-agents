import Mathlib
import Undergrad.ComplexContour
import Undergrad.ComplexLaurent

/-!
# Global Cauchy theorem and residue theorem (entry 67)
-/

open Filter Topology Set MeasureTheory Metric
open Undergrad.Contour Undergrad.Laurent

namespace Undergrad.Residue

open scoped Real

variable {f : ℂ → ℂ} {γ : ℝ → ℂ} {a b : ℝ} {U : Set ℂ}

/-- The function `z ↦ ∫_γ (f w - f z) / (w - z) dw` is holomorphic on `U`, also at the points of `γ`. -/
theorem differentiableOn_dslope_integral (hU : IsOpen U) (hf : DifferentiableOn ℂ f U)
    (hγ : IsCurve γ a b) (hγU : γ '' Icc a b ⊆ U) :
    DifferentiableOn ℂ (fun z ↦ contourIntegral (dslope f z) γ a b) U := by
  simp only [contourIntegral, intervalIntegral.integral_of_le hγ.le]
  have hds : ∀ z ∈ U, DifferentiableOn ℂ (dslope f z) U := fun z hz ↦
    (Complex.differentiableOn_dslope (hU.mem_nhds hz)).2 hf
  refine ComplexBasic.differentiableOn_integral_of_dominated hU (fun z hz ↦ ?_) ?_ fun z₀ hz₀ ↦ ?_
  · exact (hγ.intervalIntegrable ((hds z hz).continuousOn.mono hγU)).1.aestronglyMeasurable
  · refine (ae_restrict_iff' measurableSet_Ioc).2 (ae_of_all _ fun t ht ↦ ?_)
    have hw := hγU (mem_image_of_mem γ (Ioc_subset_Icc_self ht))
    simp only [dslope_symm f _ (γ t)]
    exact (hds _ hw).fun_const_smul (deriv γ t)
  · obtain ⟨R, hR, hRU⟩ := Metric.isOpen_iff.1 hU z₀ hz₀
    obtain ⟨r, hr, hrR⟩ : ∃ r > 0, 3 * r < R := ⟨R / 4, by positivity, by linarith⟩
    have hBU : closedBall z₀ (3 * r) ⊆ U := (closedBall_subset_ball hrR).trans hRU
    have hfd : ∀ z ∈ U, DifferentiableAt ℂ f z := fun z hz ↦ hf.differentiableAt (hU.mem_nhds hz)
    obtain ⟨M₁, hM₁⟩ := (hγ.isCompact_image.union (isCompact_closedBall z₀ (3 * r)))
      |>.exists_bound_of_continuousOn (hf.continuousOn.mono (union_subset hγU hBU))
    obtain ⟨M₂, hM₂⟩ := (isCompact_closedBall z₀ (3 * r)).exists_bound_of_continuousOn
      ((hf.deriv hU).continuousOn.mono hBU)
    have hz₀B : z₀ ∈ closedBall z₀ (3 * r) := mem_closedBall_self (by positivity)
    have hM₁0 : 0 ≤ M₁ := (norm_nonneg _).trans (hM₁ z₀ (Or.inr hz₀B))
    have hM₂0 : 0 ≤ M₂ := (norm_nonneg _).trans (hM₂ z₀ hz₀B)
    refine ⟨ball z₀ r, ball_mem_nhds _ hr, fun t ↦ ‖deriv γ t‖ * (M₂ + 2 * M₁ / r),
      (hγ.intervalIntegrable_deriv.norm.mul_const _).1,
      (ae_restrict_iff' measurableSet_Ioc).2 (ae_of_all _ fun t ht z hz ↦ ?_)⟩
    have hw := mem_image_of_mem γ (Ioc_subset_Icc_self ht)
    rw [norm_smul]
    refine mul_le_mul_of_nonneg_left ?_ (norm_nonneg _)
    have hzB : z ∈ closedBall z₀ (3 * r) := by
      rw [mem_ball] at hz; rw [mem_closedBall]; linarith
    by_cases hwB : γ t ∈ closedBall z₀ (3 * r)
    · refine le_add_of_le_of_nonneg ?_ (by positivity)
      rcases eq_or_ne (γ t) z with h | h
      · rw [h, dslope_same]; exact hM₂ z hzB
      · rw [dslope_of_ne _ h, slope_def_field, norm_div, div_le_iff₀ (norm_pos_iff.2
          (sub_ne_zero.2 h))]
        exact (convex_closedBall z₀ (3 * r)).norm_image_sub_le_of_norm_deriv_le
          (fun x hx ↦ hfd x (hBU hx)) hM₂ hzB hwB
    · refine le_add_of_nonneg_of_le hM₂0 ?_
      rw [mem_closedBall, not_le] at hwB
      rw [mem_ball] at hz
      have hd : r ≤ ‖γ t - z‖ := by
        rw [← dist_eq_norm]; linarith [dist_triangle (γ t) z z₀]
      have h : γ t ≠ z := fun h ↦ by rw [h, sub_self, norm_zero] at hd; linarith
      rw [dslope_of_ne _ h, slope_def_field, norm_div]
      have h2 : ‖f (γ t) - f z‖ ≤ 2 * M₁ := by
        linarith [norm_sub_le (f (γ t)) (f z), hM₁ _ (Or.inl hw), hM₁ _ (Or.inr hzB)]
      gcongr

theorem contourIntegral_one_div (γ : ℝ → ℂ) (a b : ℝ) (z : ℂ) :
    contourIntegral (fun w ↦ 1 / (w - z)) γ a b = 2 * π * Complex.I * windingNumber γ a b z := by
  rw [windingNumber, ← mul_assoc, mul_inv_cancel₀ Complex.two_pi_I_ne_zero, one_mul]

theorem contourIntegral_dslope (hf : ContinuousOn f U) (hγ : IsCurve γ a b)
    (hγU : γ '' Icc a b ⊆ U) {z : ℂ} (hz : z ∉ γ '' Icc a b) :
    contourIntegral (dslope f z) γ a b =
      contourIntegral (fun w ↦ f w / (w - z)) γ a b -
        2 * π * Complex.I * windingNumber γ a b z * f z := by
  have hne : ∀ w ∈ γ '' Icc a b, w - z ≠ 0 := fun w hw h0 ↦ hz (sub_eq_zero.1 h0 ▸ hw)
  have h1 : ContinuousOn (fun w ↦ f w / (w - z)) (γ '' Icc a b) :=
    (hf.mono hγU).div (by fun_prop) hne
  have h2 : ContinuousOn (fun w ↦ f z * (1 / (w - z))) (γ '' Icc a b) :=
    continuousOn_const.mul (continuousOn_const.div (by fun_prop) hne)
  rw [← contourIntegral_one_div, mul_comm _ (f z), ← contourIntegral_const_mul,
    ← contourIntegral_sub hγ h1 h2]
  refine contourIntegral_congr hγ.le fun w hw ↦ ?_
  rw [dslope_of_ne _ (sub_ne_zero.1 (hne w hw)), slope_def_field]
  ring

/-- Global Cauchy integral formula (Dixon). Let `f` be holomorphic on the open set `U`, and let `γ` be a
closed curve in `U` whose winding number with respect to every point outside `U` is `0`. Then for `z ∈ U`
not on `γ`, `∫_γ f(w) / (w - z) dw = 2πi n(γ, z) f(z)`. -/
theorem cauchy_formula (hU : IsOpen U) (hf : DifferentiableOn ℂ f U) (hγ : IsCurve γ a b)
    (hcl : γ a = γ b) (hγU : γ '' Icc a b ⊆ U) (h0 : ∀ z ∉ U, windingNumber γ a b z = 0) {z : ℂ}
    (hz : z ∈ U) (hzγ : z ∉ γ '' Icc a b) :
    contourIntegral (fun w ↦ f w / (w - z)) γ a b =
      2 * π * Complex.I * windingNumber γ a b z * f z := by
  classical
  have hcont := hf.continuousOn.mono hγU
  have hopen : IsOpen (γ '' Icc a b)ᶜ := hγ.isCompact_image.isClosed.isOpen_compl
  have hint : ∀ y, y ∉ γ '' Icc a b → ‖windingNumber γ a b y‖ < 1 → windingNumber γ a b y = 0 := by
    intro y hy hy1
    obtain ⟨n, hn⟩ := exists_int_windingNumber hγ hcl hy
    rw [hn, Complex.norm_intCast] at hy1
    have : n = 0 := Int.abs_lt_one_iff.1 (by exact_mod_cast hy1)
    simp [hn, this]
  set C : ℂ → ℂ := fun z ↦ contourIntegral (fun w ↦ f w / (w - z)) γ a b with hC
  let H : ℂ → ℂ := fun z ↦ if z ∈ U then contourIntegral (dslope f z) γ a b else C z
  have hHC : ∀ y, y ∉ γ '' Icc a b → ‖windingNumber γ a b y‖ < 1 → H y = C y := by
    intro y hy hy1
    by_cases hyU : y ∈ U
    · simp only [H, hyU, ite_true]
      rw [contourIntegral_dslope hf.continuousOn hγ hγU hy, hint y hy hy1]
      simp [hC]
    · simp [H, hyU]
  have hHd : Differentiable ℂ H := by
    intro y
    by_cases hyU : y ∈ U
    · refine ((differentiableOn_dslope_integral hU hf hγ hγU).differentiableAt
        (hU.mem_nhds hyU)).congr_of_eventuallyEq ?_
      filter_upwards [hU.mem_nhds hyU] with x hx
      simp [H, hx]
    · have hyγ : y ∉ γ '' Icc a b := fun h ↦ hyU (hγU h)
      refine ((differentiableOn_cauchyTransform hγ hcont).differentiableAt
        (hopen.mem_nhds hyγ)).congr_of_eventuallyEq ?_
      have h1 : ContinuousAt (fun y ↦ ‖windingNumber γ a b y‖) y :=
        ((differentiableOn_windingNumber hγ).continuousOn.continuousAt (hopen.mem_nhds hyγ)).norm
      have h2 : ∀ᶠ x in 𝓝 y, ‖windingNumber γ a b x‖ < 1 :=
        h1.eventually (gt_mem_nhds (by simp [h0 y hyU]))
      filter_upwards [hopen.mem_nhds hyγ, h2] with x h3 h4 using hHC x h3 h4
  have hlim : Tendsto H (cocompact ℂ) (𝓝 0) := by
    refine (tendsto_cauchyTransform hγ hcont).congr' ?_
    have h1 : Tendsto (windingNumber γ a b) (cocompact ℂ) (𝓝 0) := by
      have := (tendsto_cauchyTransform (f := fun _ ↦ 1) hγ
        continuousOn_const).const_mul ((2 * Real.pi * Complex.I : ℂ)⁻¹)
      rw [mul_zero] at this
      exact this
    have h2 : ∀ᶠ u in cocompact ℂ, ‖windingNumber γ a b u‖ < 1 := by
      have := h1.norm
      rw [norm_zero] at this
      exact this.eventually (gt_mem_nhds one_pos)
    filter_upwards [hγ.isCompact_image.compl_mem_cocompact, h2] with x h3 h4
      using (hHC x h3 h4).symm
  have hz0 : H z = 0 := hHd.apply_eq_of_tendsto_cocompact z hlim
  simp only [H, hz, ite_true] at hz0
  rw [contourIntegral_dslope hf.continuousOn hγ hγU hzγ] at hz0
  exact sub_eq_zero.1 hz0

/-- Global Cauchy theorem. If `f` is holomorphic on the open set `U` and `γ` is a closed curve in `U`
with winding number `0` with respect to every point outside `U`, then `∫_γ f = 0`. -/
theorem cauchy_theorem (hU : IsOpen U) (hf : DifferentiableOn ℂ f U) (hγ : IsCurve γ a b)
    (hcl : γ a = γ b) (hγU : γ '' Icc a b ⊆ U) (h0 : ∀ z ∉ U, windingNumber γ a b z = 0) :
    contourIntegral f γ a b = 0 := by
  obtain ⟨z, hz, hzγ⟩ : ∃ z ∈ U, z ∉ γ '' Icc a b := by
    by_contra! hall
    have heq : U = γ '' Icc a b := Subset.antisymm hall hγU
    have hK : IsCompact U := heq ▸ hγ.isCompact_image
    have hne : U.Nonempty := ⟨_, hγU (mem_image_of_mem γ (left_mem_Icc.2 hγ.le))⟩
    have huniv : U = univ := IsClopen.eq_univ ⟨hK.isClosed, hU⟩ hne
    exact noncompact_univ ℂ (huniv ▸ hK)
  have h := cauchy_formula (f := fun w ↦ (w - z) * f w) hU
    ((differentiableOn_id.sub_const z).fun_mul hf) hγ hcl hγU h0 hz hzγ
  simp only [sub_self, zero_mul, mul_zero] at h
  rw [← h]
  refine contourIntegral_congr hγ.le fun w hw ↦ ?_
  have : w - z ≠ 0 := fun h0 ↦ hzγ (sub_eq_zero.1 h0 ▸ hw)
  field_simp

/-- Entry 67. The residue of `f` at the isolated singularity `c`: the value of
`(2πi)⁻¹ ∮_{|z - c| = ρ} f(z) dz` for small `ρ > 0` (see `residue_eq`). -/
noncomputable def residue (f : ℂ → ℂ) (c : ℂ) : ℂ :=
  limUnder (𝓝[>] (0 : ℝ)) fun ρ ↦ (2 * π * Complex.I)⁻¹ * ∮ w in C(c, ρ), f w

theorem coeff_neg_one (f : ℂ → ℂ) (c : ℂ) (ρ : ℝ) :
    coeff f c ρ (-1) = (2 * π * Complex.I)⁻¹ * ∮ w in C(c, ρ), f w := by
  simp [coeff]

/-- Entry 67. If `f` is holomorphic for `0 < |z - c| < R`, its residue at `c` is the coefficient `a (-1)`
of its Laurent series, i.e. `(2πi)⁻¹ ∮_{|z - c| = ρ} f` for any `0 < ρ < R`. -/
theorem residue_eq {c : ℂ} {ρ R : ℝ} (hf : DifferentiableOn ℂ f (annulus c 0 R)) (h0 : 0 < ρ)
    (hR : ρ < R) : residue f c = coeff f c ρ (-1) := by
  refine Tendsto.limUnder_eq ?_
  refine tendsto_const_nhds.congr' ?_
  filter_upwards [Ioo_mem_nhdsGT (h0.trans hR)] with ρ' hρ'
  rw [← coeff_neg_one]
  exact coeff_eq le_rfl hf h0 (by exact_mod_cast hR) hρ'.1 (by exact_mod_cast hρ'.2) _

/-- Entry 67. Residue at a simple pole (or regular point): if `f z = g z / (z - c)` near `c` with `g`
holomorphic near `c`, then the residue of `f` at `c` is `g c`. -/
theorem residue_of_simple_pole {g : ℂ → ℂ} {c : ℂ} (hg : ∀ᶠ z in 𝓝 c, DifferentiableAt ℂ g z)
    (hfg : ∀ᶠ z in 𝓝[≠] c, f z = g z / (z - c)) : residue f c = g c := by
  refine Tendsto.limUnder_eq (tendsto_const_nhds.congr' ?_)
  obtain ⟨R, hR, hball⟩ := Metric.eventually_nhds_iff_ball.1
    (hg.and (eventually_nhdsWithin_iff.1 hfg))
  filter_upwards [Ioo_mem_nhdsGT hR] with ρ hρ
  have h1 : ∮ w in C(c, ρ), f w = ∮ w in C(c, ρ), (w - c)⁻¹ • g w := by
    refine circleIntegral.integral_congr hρ.1.le fun w hw ↦ ?_
    have hwc : w ≠ c := ne_of_mem_sphere hw hρ.1.ne'
    rw [(hball w (sphere_subset_ball hρ.2 hw)).2 hwc, smul_eq_mul, div_eq_inv_mul]
  have h2 := Complex.circleIntegral_sub_inv_smul_of_differentiable_on_off_countable
    (f := g) (c := c) (w := c) (R := ρ) countable_empty (mem_ball_self hρ.1)
    (fun w hw ↦ (hball w (closedBall_subset_ball hρ.2 hw)).1.continuousAt.continuousWithinAt)
    fun w hw ↦ (hball w (ball_subset_ball hρ.2.le hw.1)).1
  rw [h1, h2, smul_eq_mul, ← mul_assoc, inv_mul_cancel₀ Complex.two_pi_I_ne_zero, one_mul]

/-- Principal part of `f` at an isolated singularity `c`: there are `P, P'` with `P' = dP/dz` on
`ℂ \ {c}` such that `f z - residue f c / (z - c) - P' z` extends holomorphically across `c`. -/
theorem exists_principal_part {c : ℂ} (h : ∀ᶠ z in 𝓝[≠] c, DifferentiableAt ℂ f z) :
    ∃ P P' : ℂ → ℂ, (∀ z ≠ c, HasDerivAt P (P' z) z) ∧ ∃ g : ℂ → ℂ, AnalyticAt ℂ g c ∧
      ∀ᶠ z in 𝓝[≠] c, f z - (residue f c * (1 / (z - c)) + P' z) = g z := by
  obtain ⟨R, hR, hball⟩ := Metric.eventually_nhds_iff_ball.1 (eventually_nhdsWithin_iff.1 h)
  have hf : DifferentiableOn ℂ f (annulus c 0 R) := fun z hz ↦
    (hball z (by rw [mem_ball, dist_eq_norm]; exact_mod_cast hz.2)
      (sub_ne_zero.1 (norm_pos_iff.1 hz.1))).differentiableWithinAt
  set ρ := R / 2
  have hρ0 : 0 < ρ := by positivity
  have hρR : ρ < R := by simp only [ρ]; linarith
  set A := coeff f c ρ
  have hL : ∀ z ∈ annulus c 0 R, HasSum (fun n : ℤ ↦ A n * (z - c) ^ n) (f z) := fun z hz ↦
    hasSum_laurent le_rfl hf hρ0 (by exact_mod_cast hρR) hz
  have hmem : ∀ z, z ≠ c → ‖z - c‖ < R → z ∈ annulus c 0 R := fun z h1 h2 ↦
    ⟨norm_pos_iff.2 (sub_ne_zero.2 h1), by exact_mod_cast h2⟩
  -- the series of negative powers, as a power series in `u = 1 / (z - c)`
  have hq : ∀ u : ℂ, Summable fun n : ℕ ↦ A (-(n + 2 : ℤ)) * u ^ n := by
    intro u
    obtain ⟨t, ht0, htR, htu⟩ : ∃ t : ℝ, 0 < t ∧ t < R ∧ ‖u‖ * t ≤ 1 := by
      refine ⟨min ρ (‖u‖ + 1)⁻¹, by positivity, (min_le_left _ _).trans_lt hρR, ?_⟩
      calc ‖u‖ * min ρ (‖u‖ + 1)⁻¹ ≤ (‖u‖ + 1) * (‖u‖ + 1)⁻¹ := by
            gcongr
            · linarith
            · exact min_le_right _ _
        _ = 1 := mul_inv_cancel₀ (by positivity)
    have hz : c + (t : ℂ) ∈ annulus c 0 R := hmem _ (by simpa using ht0.ne') (by
      simpa [abs_of_pos ht0] using htR)
    have h1 := (hL _ hz).summable.norm.comp_injective
      (i := fun n : ℕ ↦ (-(n + 2 : ℤ))) (fun m n hmn ↦ by simpa using hmn)
    refine Summable.of_norm_bounded (h1.mul_right (t ^ 2)) fun n ↦ ?_
    simp only [Function.comp, add_sub_cancel_left, norm_mul, norm_pow, norm_zpow, Complex.norm_real,
      Real.norm_of_nonneg ht0.le]
    rw [mul_assoc]
    gcongr
    rw [show (-(n + 2 : ℤ)) = -((n + 2 : ℕ) : ℤ) by push_cast; ring, zpow_neg, zpow_natCast,
      pow_add, mul_inv, mul_assoc, inv_mul_cancel₀ (by positivity), mul_one, ← inv_pow]
    have hu : ‖u‖ ≤ t⁻¹ := by
      rw [← one_div]; exact (le_div_iff₀ ht0).2 htu
    exact pow_le_pow_left₀ (norm_nonneg _) hu n
  set q : ℂ → ℂ := fun u ↦ ∑' n : ℕ, A (-(n + 2 : ℤ)) * u ^ n
  have hQ : ∀ u : ℂ, HasDerivAt
      (fun w ↦ ∑' n : ℕ, A (-(n + 2 : ℤ)) / (n + 1) * (w - 0) ^ (n + 1)) (q u) u := fun u ↦ by
    have := (ComplexBasic.hasDerivAt_tsum_antiderivative (c := 0) (R := ⊤)
      (a := fun n : ℕ ↦ A (-(n + 2 : ℤ))) (fun z _ ↦ by simpa using hq z) u (by simp)).2
    simpa only [q, sub_zero] using this
  set Q : ℂ → ℂ := fun w ↦ ∑' n : ℕ, A (-(n + 2 : ℤ)) / (n + 1) * (w - 0) ^ (n + 1)
  -- the nonnegative powers
  have hps : ∀ z ∈ eball c (ENNReal.ofReal R), Summable fun n : ℕ ↦ A n * (z - c) ^ n := by
    intro z hz
    rw [eball_ofReal, mem_ball, dist_eq_norm] at hz
    rcases eq_or_ne z c with rfl | hzc
    · refine summable_of_ne_finset_zero (s := {0}) fun n hn ↦ ?_
      have : n ≠ 0 := by simpa using hn
      simp [this]
    · have := (hL z (hmem z hzc hz)).summable.comp_injective
        (i := fun n : ℕ ↦ (n : ℤ)) Nat.cast_injective
      simpa [Function.comp_def] using this
  have hG := ComplexBasic.hasDerivAt_tsum_antiderivative hps
  set G : ℂ → ℂ := fun w ↦ ∑' n : ℕ, A n / (n + 1) * (w - c) ^ (n + 1)
  refine ⟨fun z ↦ -Q ((z - c)⁻¹), fun z ↦ q ((z - c)⁻¹) * ((z - c) ^ 2)⁻¹, fun z hz ↦ ?_,
    deriv G, ?_, ?_⟩
  · have hzc := sub_ne_zero.2 hz
    have h1 : HasDerivAt (fun z ↦ (z - c)⁻¹) (-1 / (z - c) ^ 2) z :=
      ((hasDerivAt_id z).sub_const c).fun_inv hzc
    have h2 := ((hQ _).comp z h1).neg
    convert! h2 using 1
    field_simp
  · refine (DifferentiableOn.analyticAt (s := ball c R) (fun z hz ↦ ?_)
      (ball_mem_nhds c hR)).deriv
    exact (hG z (by rwa [eball_ofReal])).2.differentiableAt.differentiableWithinAt
  · filter_upwards [self_mem_nhdsWithin, nhdsWithin_le_nhds (ball_mem_nhds c hR)] with z hzc hz
    have hz' : ‖z - c‖ < R := by rwa [mem_ball, dist_eq_norm] at hz
    have hzc' : z - c ≠ 0 := sub_ne_zero.2 hzc
    have hS := hL z (hmem z hzc hz')
    have hs1 := hps z (by rwa [eball_ofReal])
    have hs2 : Summable fun n : ℕ ↦ A (-(n + 1 : ℤ)) * (z - c) ^ (-(n + 1 : ℤ)) :=
      hS.summable.comp_injective (i := fun n : ℕ ↦ (-(n + 1 : ℤ)))
        fun m n hmn ↦ by simpa using hmn
    have h1 := HasSum.of_nat_of_neg_add_one (f := fun n : ℤ ↦ A n * (z - c) ^ n)
      (by simpa using hs1.hasSum) hs2.hasSum
    have h2 := hS.unique h1
    rw [(hG z (by rwa [eball_ofReal])).2.deriv, residue_eq hf hρ0 hρR, h2, hs2.tsum_eq_zero_add]
    have h3 : ∑' n : ℕ, A (-(((n + 1 : ℕ) : ℤ) + 1)) * (z - c) ^ (-(((n + 1 : ℕ) : ℤ) + 1)) =
        q ((z - c)⁻¹) * ((z - c) ^ 2)⁻¹ := by
      simp only [q]
      rw [← tsum_mul_right]
      refine tsum_congr fun n ↦ ?_
      rw [show (-(((n + 1 : ℕ) : ℤ) + 1)) = -(n + 2 : ℤ) by push_cast; ring, mul_assoc]
      congr 1
      rw [show (-(n + 2 : ℤ)) = -((n + 2 : ℕ) : ℤ) by push_cast; ring, zpow_neg, zpow_natCast,
        pow_add, mul_inv, inv_pow]
    rw [h3]
    simp only [Nat.cast_zero, zero_add, zpow_neg, zpow_one, one_div, A]
    ring

/-- A function holomorphic on `U` minus a finite set, with removable singularities, extends. -/
theorem exists_extension {k : ℂ → ℂ} {S : Finset ℂ} (hU : IsOpen U)
    (hk : DifferentiableOn ℂ k (U \ S))
    (hS : ∀ s ∈ S, ∃ g : ℂ → ℂ, AnalyticAt ℂ g s ∧ ∀ᶠ z in 𝓝[≠] s, k z = g z) :
    ∃ K : ℂ → ℂ, DifferentiableOn ℂ K U ∧ ∀ z ∉ S, K z = k z := by
  classical
  choose! g hg hkg using hS
  refine ⟨fun z ↦ if z ∈ S then g z z else k z, fun z hz ↦ ?_, fun z hz ↦ by simp [hz]⟩
  have hoth : ∀ᶠ w in 𝓝[≠] z, w ∉ S := by
    have h1 : ((S.erase z : Finset ℂ) : Set ℂ)ᶜ ∈ 𝓝 z :=
      (S.erase z).finite_toSet.isClosed.isOpen_compl.mem_nhds (by simp)
    filter_upwards [nhdsWithin_le_nhds h1, self_mem_nhdsWithin] with w hw hwz hwS
    exact hw (by simpa using ⟨hwS, hwz⟩)
  refine DifferentiableAt.differentiableWithinAt ?_
  by_cases hzS : z ∈ S
  · refine (hg z hzS).differentiableAt.congr_of_eventuallyEq ?_
    have : ∀ᶠ w in 𝓝[≠] z, (if w ∈ S then g w w else k w) = g z w := by
      filter_upwards [hoth, hkg z hzS] with w h1 h2
      simp [h1, h2]
    filter_upwards [eventually_nhdsWithin_iff.1 this] with w hw
    rcases eq_or_ne w z with rfl | hwz
    · simp [hzS]
    · exact hw hwz
  · have hopen : IsOpen (U \ (S : Set ℂ)) := hU.sdiff S.finite_toSet.isClosed
    have hmem : U \ (S : Set ℂ) ∈ 𝓝 z := hopen.mem_nhds ⟨hz, hzS⟩
    refine (hk.differentiableAt hmem).congr_of_eventuallyEq ?_
    filter_upwards [hmem] with w hw
    have : w ∉ S := hw.2
    simp [this]

/-- Entry 67. **Residue theorem**. Let `U ⊆ ℂ` be open, let `S ⊆ U` be a finite set and let `f` be
holomorphic on `U \ S` (the singularities at the points of `S` may be of any kind, including essential
ones). Let `γ` be a closed piecewise `C^1` curve in `U \ S` which is homologous to zero in `U`, i.e. its
winding number with respect to every point outside `U` is `0`. Then
`∫_γ f(z) dz = 2πi ∑_{s ∈ S} n(γ, s) Res(f, s)`. -/
theorem residue_theorem {S : Finset ℂ} (hU : IsOpen U) (hSU : (S : Set ℂ) ⊆ U)
    (hf : DifferentiableOn ℂ f (U \ S)) (hγ : IsCurve γ a b) (hcl : γ a = γ b)
    (hγU : γ '' Icc a b ⊆ U \ S) (h0 : ∀ z ∉ U, windingNumber γ a b z = 0) :
    contourIntegral f γ a b =
      2 * π * Complex.I * ∑ s ∈ S, windingNumber γ a b s * residue f s := by
  classical
  have hopen : ∀ T : Finset ℂ, IsOpen (U \ (T : Set ℂ)) := fun T ↦
    hU.sdiff T.finite_toSet.isClosed
  have hsing : ∀ s ∈ S, ∀ᶠ z in 𝓝[≠] s, DifferentiableAt ℂ f z := by
    intro s hs
    have h1 : U \ ((S.erase s : Finset ℂ) : Set ℂ) ∈ 𝓝 s :=
      (hopen _).mem_nhds ⟨hSU hs, by simp⟩
    filter_upwards [nhdsWithin_le_nhds h1, self_mem_nhdsWithin] with z hz hzs
    refine hf.differentiableAt ((hopen S).mem_nhds ⟨hz.1, fun hzS ↦ hz.2 ?_⟩)
    simpa using ⟨hzS, hzs⟩
  have hpp := fun s (hs : s ∈ S) ↦ exists_principal_part (hsing s hs)
  choose! P P' hP hg using hpp
  have hP'd : ∀ s ∈ S, DifferentiableOn ℂ (P' s) {s}ᶜ := by
    intro s hs
    have h1 : DifferentiableOn ℂ (P s) {s}ᶜ := fun z hz ↦
      (hP s hs z hz).differentiableAt.differentiableWithinAt
    refine (h1.deriv isOpen_compl_singleton).congr fun z hz ↦ (hP s hs z hz).deriv.symm
  let p : ℂ → ℂ → ℂ := fun s z ↦ residue f s * (1 / (z - s)) + P' s z
  have hpd : ∀ s ∈ S, DifferentiableOn ℂ (p s) {s}ᶜ := fun s hs ↦ by
    refine DifferentiableOn.fun_add (fun z hz ↦ ?_) (hP'd s hs)
    have : z - s ≠ 0 := sub_ne_zero.2 hz
    have h2 : DifferentiableAt ℂ (fun z ↦ residue f s * (1 / (z - s))) z := by
      fun_prop (disch := assumption)
    exact h2.differentiableWithinAt
  obtain ⟨K, hKd, hK⟩ := exists_extension (k := fun z ↦ f z - ∑ s ∈ S, p s z) (S := S) hU
    (hf.fun_sub (DifferentiableOn.fun_sum fun s hs ↦ (hpd s hs).mono fun z hz h ↦
      hz.2 (by rw [mem_singleton_iff.1 h]; exact hs))) fun s hs ↦ by
      obtain ⟨g, hga, hgf⟩ := hg s hs
      have hrest : AnalyticAt ℂ (fun z ↦ ∑ t ∈ S.erase s, p t z) s := by
        refine Finset.analyticAt_fun_sum _ fun t ht ↦ ?_
        rw [Finset.mem_erase] at ht
        exact (hpd t ht.2).analyticAt (isOpen_compl_singleton.mem_nhds ht.1.symm)
      refine ⟨fun z ↦ g z - ∑ t ∈ S.erase s, p t z, hga.sub hrest, ?_⟩
      filter_upwards [hgf] with z hz
      rw [← Finset.add_sum_erase _ _ hs, ← hz]
      ring
  have hγU' : γ '' Icc a b ⊆ U := hγU.trans sdiff_subset
  have hγs : ∀ s ∈ S, γ '' Icc a b ⊆ {s}ᶜ := fun s hs w hw h ↦
    (hγU hw).2 (by rw [mem_singleton_iff.1 h]; exact hs)
  -- integrals of the principal parts
  have hpi : ∀ s ∈ S, contourIntegral (p s) γ a b =
      2 * π * Complex.I * (windingNumber γ a b s * residue f s) := by
    intro s hs
    have hne : ∀ w ∈ γ '' Icc a b, w - s ≠ 0 := fun w hw ↦ sub_ne_zero.2 (hγs s hs hw)
    have hc1 : ContinuousOn (fun z ↦ residue f s * (1 / (z - s))) (γ '' Icc a b) :=
      continuousOn_const.mul (continuousOn_const.div (by fun_prop) hne)
    have hc2 : ContinuousOn (P' s) (γ '' Icc a b) := (hP'd s hs).continuousOn.mono (hγs s hs)
    rw [contourIntegral_add hγ hc1 hc2, contourIntegral_const_mul, contourIntegral_one_div,
      contourIntegral_eq_sub_of_hasDerivAt hγ hc2 (F := P s) fun z hz ↦ hP s hs z (hγs s hs hz),
      hcl, sub_self]
    ring
  have hpc : ∀ s ∈ S, ContinuousOn (p s) (γ '' Icc a b) := fun s hs ↦
    (hpd s hs).continuousOn.mono (hγs s hs)
  have hKi := cauchy_theorem hU hKd hγ hcl hγU' h0
  have hsumi : contourIntegral (fun z ↦ ∑ s ∈ S, p s z) γ a b =
      ∑ s ∈ S, contourIntegral (p s) γ a b := by
    simp only [contourIntegral, Finset.smul_sum]
    exact intervalIntegral.integral_finsetSum fun s hs ↦ hγ.intervalIntegrable (hpc s hs)
  rw [contourIntegral_congr (g := fun z ↦ f z - ∑ s ∈ S, p s z) hγ.le
      (fun w hw ↦ hK w (hγU hw).2),
    contourIntegral_sub hγ (hf.continuousOn.mono hγU) (continuousOn_finsetSum _ hpc), hsumi,
    Finset.sum_congr rfl hpi, ← Finset.mul_sum] at hKi
  exact sub_eq_zero.1 hKi

/-- A closed curve in a simply connected open set has winding number `0` with respect to every point
outside the set. -/
theorem windingNumber_eq_zero_of_isSimplyConnected (hU : IsOpen U) (hs : IsSimplyConnected U)
    (hγ : IsCurve γ a b) (hcl : γ a = γ b) (hγU : γ '' Icc a b ⊆ U) {z : ℂ} (hz : z ∉ U) :
    windingNumber γ a b z = 0 := by
  have hne : ∀ w ∈ U, w - z ≠ 0 := fun w hw h ↦ hz (sub_eq_zero.1 h ▸ hw)
  obtain ⟨L, hL, hLe⟩ := Complex.exists_continuousOn_eqOn_exp_comp hs hU (g := fun w ↦ w - z)
    (by fun_prop) (by rintro ⟨w, hw, h⟩; exact hne w hw h)
  have hLe' : ∀ w ∈ U, Complex.exp (L w) = w - z := fun w hw ↦ hLe hw
  have hadd : Continuous fun u : ℂ ↦ u + z := by fun_prop
  have hbr : ComplexBasic.IsLogBranch (fun u ↦ L (u + z)) ((fun u ↦ u + z) ⁻¹' U) :=
    ⟨hL.comp hadd.continuousOn fun _ hu ↦ hu, fun u hu ↦ by rw [hLe' _ hu]; ring⟩
  have hd : ∀ w ∈ U, HasDerivAt L (1 / (w - z)) w := by
    intro w hw
    have h1 := hbr.hasDerivAt (hU.preimage hadd) (z := w - z) (by simpa using hw)
    have h2 := h1.comp_sub_const w z
    simpa using h2
  have hc : ContinuousOn (fun w ↦ 1 / (w - z)) (γ '' Icc a b) :=
    continuousOn_const.div (by fun_prop) fun w hw ↦ hne w (hγU hw)
  rw [windingNumber, contourIntegral_eq_sub_of_hasDerivAt hγ hc fun w hw ↦ hd w (hγU hw), hcl,
    sub_self, mul_zero]

/-- Entry 67. Residue theorem in a simply connected open set. -/
theorem residue_theorem_of_isSimplyConnected {S : Finset ℂ} (hU : IsOpen U)
    (hs : IsSimplyConnected U) (hSU : (S : Set ℂ) ⊆ U) (hf : DifferentiableOn ℂ f (U \ S))
    (hγ : IsCurve γ a b) (hcl : γ a = γ b) (hγU : γ '' Icc a b ⊆ U \ S) :
    contourIntegral f γ a b =
      2 * π * Complex.I * ∑ s ∈ S, windingNumber γ a b s * residue f s :=
  residue_theorem hU hSU hf hγ hcl hγU fun _ hz ↦
    windingNumber_eq_zero_of_isSimplyConnected hU hs hγ hcl (hγU.trans sdiff_subset) hz

end Undergrad.Residue
