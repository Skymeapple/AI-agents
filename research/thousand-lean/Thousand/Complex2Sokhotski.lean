import Undergrad.ComplexResidue
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Tactic

/-!
# The Sokhotski–Plemelj theorem

The basic result is `tendsto_kernel`: for a path `g` through `0` with nonzero velocity there, the integrals
`∫ G / (g ∓ i ε τ)` (`τ` the unit tangent at `0`) differ from the truncated integrals
`∫_{|g| > ε} G / g` by `± i π G(0) / g'(0)` in the limit `ε → 0+`. The version on the real line and the
version for closed curves follow.
-/

set_option autoImplicit false

open Filter Topology Set MeasureTheory

namespace Thousand.Sokhotski

/-- The kernel `1 / (y - i σ) - 1_{|y| > 1} / y`. -/
noncomputable def h (σ : ℝ) (y : ℝ) : ℂ :=
  1 / ((y : ℂ) - σ * Complex.I) - if 1 < |y| then 1 / (y : ℂ) else 0

theorem sub_ne {σ : ℝ} (hσ : |σ| = 1) (y : ℝ) : (y : ℂ) - σ * Complex.I ≠ 0 := fun h0 => by
  have := congrArg Complex.im h0
  simp at this
  simp [this] at hσ

theorem h_eq {σ : ℝ} (hσ : |σ| = 1) (y : ℝ) :
    h σ y = ((y / (1 + y ^ 2) - if 1 < |y| then 1 / y else 0 : ℝ) : ℂ) +
      (σ * (1 + y ^ 2)⁻¹ : ℝ) * Complex.I := by
  have h1 : σ ^ 2 = 1 := by rw [← sq_abs, hσ, one_pow]
  have h1' : (σ : ℂ) ^ 2 = 1 := by exact_mod_cast h1
  have h2 : (1 + (y : ℂ) ^ 2) ≠ 0 := by
    have : (1 + y ^ 2 : ℝ) ≠ 0 := by positivity
    exact_mod_cast this
  have h3 : 1 / ((y : ℂ) - σ * Complex.I) = (y + σ * Complex.I) / (1 + (y : ℂ) ^ 2) := by
    rw [div_eq_div_iff (sub_ne hσ y) h2]
    linear_combination (σ : ℂ) ^ 2 * Complex.I_sq - h1'
  rw [h, h3]
  split_ifs <;> push_cast <;> simp only [div_eq_mul_inv, one_mul, mul_inv_rev] <;> ring

theorem norm_h_le {σ : ℝ} (hσ : |σ| = 1) (y : ℝ) : ‖h σ y‖ ≤ 4 * (1 + y ^ 2)⁻¹ := by
  have hp : 0 < 1 + y ^ 2 := by positivity
  have h1 : |y / (1 + y ^ 2) - if 1 < |y| then 1 / y else 0| ≤ 2 * (1 + y ^ 2)⁻¹ := by
    split_ifs with hy
    · have hy0 : y ≠ 0 := by rintro rfl; simp at hy; linarith
      have : y / (1 + y ^ 2) - 1 / y = -(1 / (y * (1 + y ^ 2))) := by field_simp; ring
      rw [this, abs_neg, abs_div, abs_one, abs_mul, abs_of_pos hp, one_div, mul_inv]
      have : |y|⁻¹ ≤ 1 := inv_le_one_of_one_le₀ hy.le
      gcongr; linarith
    · rw [sub_zero, abs_div, abs_of_pos hp, div_eq_mul_inv]
      have := not_lt.1 hy
      gcongr; linarith
  rw [h_eq hσ]
  refine (norm_add_le _ _).trans ?_
  rw [Complex.norm_real, norm_mul, Complex.norm_real, Complex.norm_I, mul_one, Real.norm_eq_abs,
    Real.norm_eq_abs, abs_mul, hσ, abs_of_pos (inv_pos.2 hp)]
  have := inv_pos.2 hp
  linarith

theorem measurable_h (σ : ℝ) : Measurable (h σ) := by
  unfold h
  refine Measurable.sub (by fun_prop) (Measurable.ite ?_ (by fun_prop) measurable_const)
  exact measurableSet_lt measurable_const (by fun_prop)

theorem integrable_h {σ : ℝ} (hσ : |σ| = 1) : Integrable (h σ) :=
  (integrable_inv_one_add_sq.const_mul 4).mono' (measurable_h σ).aestronglyMeasurable
    (ae_of_all _ (norm_h_le hσ))

theorem integral_h {σ : ℝ} (hσ : |σ| = 1) : ∫ y, h σ y = Real.pi * σ * Complex.I := by
  have h1 : ∫ y, (h σ y + h σ (-y)) = ∫ y : ℝ, ((1 + y ^ 2)⁻¹ : ℝ) * (2 * σ * Complex.I) := by
    refine integral_congr_ae (ae_of_all _ fun y => ?_)
    simp only [h_eq hσ, abs_neg]
    split_ifs <;> push_cast <;> ring
  rw [integral_add (integrable_h hσ) ((integrable_h hσ).comp_neg), integral_neg_eq_self,
    integral_mul_const, integral_complex_ofReal, integral_univ_inv_one_add_sq] at h1
  linear_combination h1 / 2

variable {g G : ℝ → ℂ} {d : ℂ} {a b : ℝ}

/-- Lower bounds for the denominators. -/
theorem exists_lower (ha : a < 0) (hb : 0 < b) (hg : Continuous g) (h0 : g 0 = 0)
    (hd : HasDerivAt g d 0) (hd0 : d ≠ 0) (hne : ∀ t ∈ Icc a b, t ≠ 0 → g t ≠ 0) {σ : ℝ}
    (hσ : |σ| = 1) :
    ∃ c : ℝ, 0 < c ∧ ∃ s₀ : ℝ, 0 < s₀ ∧ ∀ t ∈ Icc a b, c * |t| ≤ ‖g t‖ ∧
      ∀ s : ℝ, 0 < s → s < s₀ → c * (|t| + s) ≤ ‖g t - σ * s * d * Complex.I‖ := by
  have hdp : 0 < ‖d‖ := norm_pos_iff.2 hd0
  have h1 := hd.isLittleO.def (show 0 < ‖d‖ / 4 by positivity)
  obtain ⟨δ, hδ, hδ'⟩ := Metric.eventually_nhds_iff.1 h1
  simp only [h0, sub_zero, dist_zero_right, Real.norm_eq_abs, Complex.real_smul] at hδ'
  have hKc : IsCompact (Icc a b \ Metric.ball 0 δ) := isCompact_Icc.diff Metric.isOpen_ball
  obtain ⟨m, hm, hm'⟩ : ∃ m > 0, ∀ t ∈ Icc a b \ Metric.ball 0 δ, m ≤ ‖g t‖ := by
    rcases (Icc a b \ Metric.ball (0 : ℝ) δ).eq_empty_or_nonempty with he | hn
    · exact ⟨1, one_pos, by simp [he]⟩
    · obtain ⟨t, ht, hmin⟩ := hKc.exists_isMinOn hn hg.norm.continuousOn
      refine ⟨‖g t‖, norm_pos_iff.2 (hne t ht.1 ?_), fun u hu => hmin hu⟩
      rintro rfl; exact ht.2 (Metric.mem_ball_self hδ)
  set B := b - a with hB
  have hBp : 0 < B := by linarith
  refine ⟨min (‖d‖ / 4) (m / (2 * (B + 1))), by positivity, min 1 (m / (2 * ‖d‖)), by positivity,
    fun t ht => ?_⟩
  have htB : |t| ≤ B := abs_le.2 ⟨by linarith [ht.1], by linarith [ht.2]⟩
  have hsn (s : ℝ) (hs : 0 < s) : ‖(σ : ℂ) * s * d * Complex.I‖ = s * ‖d‖ := by
    simp [hσ, abs_of_pos hs]
  by_cases htδ : |t| < δ
  · have h2 := hδ' htδ
    have key (s : ℝ) (hs : 0 ≤ s) : ‖d‖ / 4 * (|t| + s) ≤ ‖g t - σ * s * d * Complex.I‖ := by
      have h3 : ‖(t : ℂ) * d - σ * s * d * Complex.I‖ = ‖d‖ * ‖(t : ℂ) - σ * s * Complex.I‖ := by
        rw [← norm_mul]; congr 1; ring
      have h4 : |t| ≤ ‖(t : ℂ) - σ * s * Complex.I‖ := by
        simpa using Complex.abs_re_le_norm ((t : ℂ) - σ * s * Complex.I)
      have h5 : s ≤ ‖(t : ℂ) - σ * s * Complex.I‖ := by
        have := Complex.abs_im_le_norm ((t : ℂ) - σ * s * Complex.I)
        simpa [abs_mul, hσ, abs_of_nonneg hs] using this
      have h6 : ‖(t : ℂ) * d - σ * s * d * Complex.I‖ ≤
          ‖g t - σ * s * d * Complex.I‖ + ‖g t - t * d‖ := by
        rw [← norm_neg (g t - t * d)]
        refine le_trans (le_of_eq ?_) (norm_add_le _ _)
        congr 1; ring
      rw [h3] at h6
      nlinarith [mul_le_mul_of_nonneg_left h4 hdp.le, mul_le_mul_of_nonneg_left h5 hdp.le]
    refine ⟨?_, fun s hs _ => ?_⟩
    · have := key 0 le_rfl
      simp only [add_zero, Complex.ofReal_zero, mul_zero, zero_mul, sub_zero] at this
      exact (mul_le_mul_of_nonneg_right (min_le_left _ _) (abs_nonneg t)).trans this
    · exact (mul_le_mul_of_nonneg_right (min_le_left _ _) (by positivity)).trans (key s hs.le)
  · have h2 := hm' t ⟨ht, by simpa [Real.dist_eq] using htδ⟩
    have h3 (r : ℝ) (hr : r ≤ B + 1) : m / (2 * (B + 1)) * r ≤ m / 2 := by
      rw [div_mul_eq_mul_div, div_le_div_iff₀ (by positivity) two_pos]; nlinarith
    refine ⟨?_, fun s hs hs0 => ?_⟩
    · refine (mul_le_mul_of_nonneg_right (min_le_right _ _) (abs_nonneg t)).trans ?_
      linarith [h3 |t| (by linarith)]
    · refine (mul_le_mul_of_nonneg_right (min_le_right _ _) (by positivity)).trans ?_
      refine (h3 (|t| + s) (by linarith [hs0.trans_le (min_le_left _ _)])).trans ?_
      have h4 := norm_sub_norm_le (g t) (σ * s * d * Complex.I)
      rw [hsn s hs] at h4
      have h5 : s * ‖d‖ ≤ m / 2 := by
        have := (hs0.trans_le (min_le_right _ _)).le
        rw [le_div_iff₀ (by positivity)] at this; linarith
      linarith

/-- The integrand of the basic limit. -/
noncomputable def D (g G : ℝ → ℂ) (d : ℂ) (σ s t : ℝ) : ℂ :=
  G t / (g t - σ * s * d * Complex.I) - if s * ‖d‖ < ‖g t‖ then G t / g t else 0

theorem norm_D_le {c M : ℝ} (hc : 0 < c) {σ s y : ℝ} (hσ : |σ| = 1) (hs : 0 < s)
    (hG : ‖G (s * y)‖ ≤ M) (h1 : c * |s * y| ≤ ‖g (s * y)‖)
    (h2 : c * (|s * y| + s) ≤ ‖g (s * y) - σ * s * d * Complex.I‖) :
    ‖(s : ℂ) * D g G d σ s (s * y)‖ ≤ M / c * (2 + 2 * (‖d‖ / c) + (‖d‖ / c) ^ 2) * (1 + y ^ 2)⁻¹ := by
  set R := ‖d‖ / c with hR
  have hR0 : 0 ≤ R := by positivity
  have hdR : ‖d‖ = R * c := by rw [hR]; field_simp
  have hM : 0 ≤ M := (norm_nonneg _).trans hG
  have hp : 0 < 1 + y ^ 2 := by positivity
  have hsy : |s * y| = s * |y| := by rw [abs_mul, abs_of_pos hs]
  rw [hsy] at h1 h2
  set q := g (s * y) - σ * s * d * Complex.I with hq
  have hq0 : 0 < ‖q‖ := lt_of_lt_of_le (by positivity) h2
  have hq2 : c * s * (|y| + 1) ≤ ‖q‖ := by linarith
  have hy2 : y ^ 2 = |y| ^ 2 := (sq_abs y).symm
  have hsd : ‖(σ : ℂ) * s * d * Complex.I‖ = s * ‖d‖ := by simp [hσ, abs_of_pos hs]
  have hy := abs_nonneg y
  rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg hs.le, D, ← hq]
  split_ifs with hlt
  · have hg0 : 0 < ‖g (s * y)‖ := lt_of_le_of_lt (by positivity) hlt
    have e : G (s * y) / q - G (s * y) / g (s * y) =
        G (s * y) * (σ * s * d * Complex.I) / (q * g (s * y)) := by
      have h3 := norm_pos_iff.1 hg0
      have h4 := norm_pos_iff.1 hq0
      rw [div_sub_div _ _ h4 h3]; congr 1; rw [hq]; ring
    rw [e, norm_div, norm_mul (G _), hsd, norm_mul]
    by_cases hy1 : |y| ≤ 1
    · have h3 : s * (‖G (s * y)‖ * (s * ‖d‖) / (‖q‖ * ‖g (s * y)‖)) ≤ M / c := by
        rw [← mul_div_assoc, div_le_div_iff₀ (by positivity) hc]
        calc s * (‖G (s * y)‖ * (s * ‖d‖)) * c ≤ s * (M * ‖g (s * y)‖) * c := by gcongr
          _ = M * ((c * s) * ‖g (s * y)‖) := by ring
          _ ≤ M * (‖q‖ * ‖g (s * y)‖) := by
            have : c * s ≤ ‖q‖ := le_trans (by nlinarith [mul_pos hc hs]) hq2
            gcongr
      refine h3.trans ?_
      rw [mul_assoc]
      refine le_mul_of_one_le_right (by positivity) ?_
      rw [← div_eq_mul_inv, le_div_iff₀ hp, hy2]
      nlinarith
    · push Not at hy1
      have h3 : s * (‖G (s * y)‖ * (s * ‖d‖) / (‖q‖ * ‖g (s * y)‖)) ≤
          M / c * (R * (|y| * (|y| + 1))⁻¹) := by
        calc s * (‖G (s * y)‖ * (s * ‖d‖) / (‖q‖ * ‖g (s * y)‖))
            ≤ s * (M * (s * ‖d‖) / ((c * s * (|y| + 1)) * (c * (s * |y|)))) := by
              have : 0 < |y| := by linarith
              gcongr
          _ = M / c * (R * (|y| * (|y| + 1))⁻¹) := by
              have : |y| ≠ 0 := by linarith
              rw [hdR]; field_simp
      refine h3.trans ?_
      rw [mul_assoc]
      refine mul_le_mul_of_nonneg_left ?_ (by positivity)
      rw [← div_eq_mul_inv, ← div_eq_mul_inv, div_le_div_iff₀ (by positivity) hp, hy2]
      have h4 : 1 + |y| ^ 2 ≤ 2 * (|y| * (|y| + 1)) := by nlinarith
      have h5 : 0 ≤ |y| * (|y| + 1) := by positivity
      nlinarith [mul_le_mul_of_nonneg_left h4 hR0, mul_nonneg (sq_nonneg R) h5]
  · have hyR : |y| ≤ R := by
      have h3 := h1.trans (not_lt.1 hlt)
      rw [hdR] at h3
      have h4 : (c * s) * |y| ≤ (c * s) * R := by linarith
      exact le_of_mul_le_mul_left h4 (by positivity)
    rw [sub_zero, norm_div]
    have h3 : s * (‖G (s * y)‖ / ‖q‖) ≤ M / c := by
      rw [← mul_div_assoc, div_le_div_iff₀ hq0 hc]
      calc s * ‖G (s * y)‖ * c ≤ s * M * c := by gcongr
        _ = M * (c * s) := by ring
        _ ≤ M * ‖q‖ := by
          have : c * s ≤ ‖q‖ := le_trans (by nlinarith [mul_pos hc hs]) hq2
          gcongr
    refine h3.trans ?_
    rw [mul_assoc]
    refine le_mul_of_one_le_right (by positivity) ?_
    rw [← div_eq_mul_inv, le_div_iff₀ hp, hy2]
    nlinarith

theorem measurable_D (hg : Continuous g) (hG : Continuous G) (σ s : ℝ) : Measurable (D g G d σ s) := by
  have := hg.measurable; have := hG.measurable
  unfold D
  refine Measurable.sub (by fun_prop) (Measurable.ite ?_ (by fun_prop) measurable_const)
  exact measurableSet_lt measurable_const (by fun_prop)

/-- The basic limit. -/
theorem tendsto_kernel (ha : a < 0) (hb : 0 < b) (hg : Continuous g) (hG : Continuous G) (h0 : g 0 = 0)
    (hd : HasDerivAt g d 0) (hd0 : d ≠ 0) (hne : ∀ t ∈ Icc a b, t ≠ 0 → g t ≠ 0) {σ : ℝ}
    (hσ : |σ| = 1) :
    Tendsto (fun s => ∫ t in a..b, D g G d σ s t) (𝓝[>] 0)
      (𝓝 (Real.pi * σ * Complex.I * (G 0 / d))) := by
  obtain ⟨c, hc, s₀, hs₀, hlow⟩ := exists_lower ha hb hg h0 hd hd0 hne hσ
  obtain ⟨M, hM⟩ := (isCompact_Icc (a := a) (b := b)).exists_bound_of_continuousOn hG.continuousOn
  have hsmall : ∀ᶠ s in 𝓝[>] (0 : ℝ), 0 < s ∧ s < s₀ :=
    Ioo_mem_nhdsGT hs₀
  have hlim : Tendsto (fun s : ℝ => ∫ y, (s : ℂ) * (Ioc a b).indicator (D g G d σ s) (s * y)) (𝓝[>] 0)
      (𝓝 (∫ y, h σ y * (G 0 / d))) := by
    refine tendsto_integral_filter_of_dominated_convergence
      (fun y => M / c * (2 + 2 * (‖d‖ / c) + (‖d‖ / c) ^ 2) * (1 + y ^ 2)⁻¹) ?_ ?_
      (integrable_inv_one_add_sq.const_mul _) ?_
    · refine Eventually.of_forall fun s => Measurable.aestronglyMeasurable ?_
      have := ((measurable_D (d := d) hg hG σ s).indicator (measurableSet_Ioc (a := a) (b := b)))
      fun_prop
    · filter_upwards [hsmall] with s hs
      refine ae_of_all _ fun y => ?_
      by_cases hy : s * y ∈ Ioc a b
      · rw [indicator_of_mem hy]
        have hy' := Ioc_subset_Icc_self hy
        exact norm_D_le hc hσ hs.1 (hM _ hy') (hlow _ hy').1 ((hlow _ hy').2 s hs.1 hs.2)
      · have : 0 ≤ M := (norm_nonneg _).trans (hM a ⟨le_rfl, by linarith⟩)
        rw [indicator_of_notMem hy]; simp only [mul_zero, norm_zero]; positivity
    · have hnull : ∀ᵐ y : ℝ, |y| ≠ 1 := by
        refine (((Set.toFinite {1, -1}).countable.ae_notMem volume).mono fun y hy h1 => hy ?_)
        rcases abs_eq (zero_le_one' ℝ) |>.1 h1 with h | h <;> simp [h]
      filter_upwards [hnull] with y hy
      have hsy : Tendsto (fun s : ℝ => s * y) (𝓝[>] 0) (𝓝 0) := by
        have : Tendsto (fun s : ℝ => s * y) (𝓝 0) (𝓝 (0 * y)) :=
          (continuous_mul_const y).tendsto 0
        rw [zero_mul] at this; exact this.mono_left nhdsWithin_le_nhds
      have hgs : Tendsto (fun s : ℝ => g (s * y) / s) (𝓝[>] 0) (𝓝 (d * y)) := by
        have h1 : HasDerivAt (fun s : ℝ => g (s * y)) (d * y) 0 := by
          have h2 : HasDerivAt (fun s : ℝ => s * y) y 0 := by simpa using (hasDerivAt_id (0 : ℝ)).mul_const y
          have h3 : HasDerivAt g d (0 * y) := by simpa using hd
          have := h3.scomp (0 : ℝ) h2
          simpa [Function.comp_def, mul_comm] using this
        have h4 := (hasDerivAt_iff_tendsto_slope.1 h1).mono_left
          (nhdsWithin_mono (0 : ℝ) (show Ioi (0 : ℝ) ⊆ {0}ᶜ from fun x hx => ne_of_gt hx))
        refine h4.congr fun s => ?_
        simp [slope_def_field, h0, slope, div_eq_inv_mul]
      have hGs : Tendsto (fun s : ℝ => G (s * y)) (𝓝[>] 0) (𝓝 (G 0)) := (hG.tendsto 0).comp hsy
      have hmem : ∀ᶠ s in 𝓝[>] (0 : ℝ), s * y ∈ Ioc a b :=
        hsy (Ioc_mem_nhds ha hb)
      have hden : d * y - σ * d * Complex.I ≠ 0 := by
        have : d * y - σ * d * Complex.I = d * (y - σ * Complex.I) := by ring
        rw [this]; exact mul_ne_zero hd0 (sub_ne hσ y)
      have hA : Tendsto (fun s : ℝ => G (s * y) / (g (s * y) / s - σ * d * Complex.I)) (𝓝[>] 0)
          (𝓝 (G 0 / (d * y - σ * d * Complex.I))) := hGs.div (hgs.sub_const _) hden
      have hB : Tendsto (fun s : ℝ => if ‖d‖ < ‖g (s * y) / s‖ then G (s * y) / (g (s * y) / s) else 0)
          (𝓝[>] 0) (𝓝 (if 1 < |y| then G 0 / (d * y) else 0)) := by
        have hn : ‖d * y‖ = ‖d‖ * |y| := by simp
        have hdp : 0 < ‖d‖ := norm_pos_iff.2 hd0
        split_ifs with hy1
        · have h1 : ∀ᶠ s in 𝓝[>] (0 : ℝ), ‖d‖ < ‖g (s * y) / s‖ :=
            hgs.norm.eventually_const_lt (by rw [hn]; nlinarith)
          have hy0 : (y : ℂ) ≠ 0 := by
            intro h; have : y = 0 := by exact_mod_cast h
            rw [this] at hy1; simp at hy1; linarith
          refine (hGs.div hgs (mul_ne_zero hd0 hy0)).congr' ?_
          filter_upwards [h1] with s hs
          rw [if_pos hs]; rfl
        · have hy2 : |y| < 1 := lt_of_le_of_ne (not_lt.1 hy1) hy
          have h1 : ∀ᶠ s in 𝓝[>] (0 : ℝ), ‖g (s * y) / s‖ < ‖d‖ :=
            hgs.norm.eventually_lt_const (by rw [hn]; nlinarith)
          refine tendsto_const_nhds.congr' ?_
          filter_upwards [h1] with s hs
          rw [if_neg hs.not_gt]
      have hval : h σ y * (G 0 / d) =
          G 0 / (d * y - σ * d * Complex.I) - if 1 < |y| then G 0 / (d * y) else 0 := by
        have e : d * y - σ * d * Complex.I = d * (y - σ * Complex.I) := by ring
        rw [h, e, sub_mul]
        congr 1
        · rw [div_mul_div_comm, one_mul, mul_comm d]
        · split_ifs
          · rw [div_mul_div_comm, one_mul, mul_comm d]
          · simp
      rw [hval]
      refine (hA.sub hB).congr' ?_
      filter_upwards [hmem, hsmall] with s hs hs'
      have hs0 : (s : ℂ) ≠ 0 := by exact_mod_cast hs'.1.ne'
      rw [indicator_of_mem hs, D, mul_sub]
      congr 1
      · have : g (s * y) - σ * s * d * Complex.I = s * (g (s * y) / s - σ * d * Complex.I) := by
          field_simp
        rw [this, ← mul_div_assoc, mul_div_mul_left _ _ hs0]
      · have h1 : ‖d‖ < ‖g (s * y) / s‖ ↔ s * ‖d‖ < ‖g (s * y)‖ := by
          rw [norm_div, Complex.norm_real, Real.norm_of_nonneg hs'.1.le, lt_div_iff₀ hs'.1, mul_comm]
        simp only [h1]
        split_ifs
        · rw [div_div_eq_mul_div, mul_comm, mul_div_assoc]
        · simp
  rw [integral_mul_const, integral_h hσ] at hlim
  refine hlim.congr' ?_
  filter_upwards [hsmall] with s hs
  rw [integral_const_mul, Measure.integral_comp_mul_left (fun t => (Ioc a b).indicator (D g G d σ s) t),
    abs_of_pos (inv_pos.2 hs.1), integral_indicator measurableSet_Ioc,
    intervalIntegral.integral_of_le (by linarith), Complex.real_smul, ← mul_assoc]
  have hs0 : (s : ℂ) ≠ 0 := by exact_mod_cast hs.1.ne'
  rw [Complex.ofReal_inv, mul_inv_cancel₀ hs0, one_mul]

/-- `|x - i σ ε| ≥ |x|`. -/
theorem abs_le_norm_sub (x σ ε : ℝ) : |x| ≤ ‖(x : ℂ) - σ * ε * Complex.I‖ := by
  simpa using Complex.abs_re_le_norm ((x : ℂ) - σ * ε * Complex.I)

/-- The truncated integral `∫_{a ≤ x ≤ b, |x| > ε} f x / x dx`, whose limit as `ε → 0+` is the Cauchy
principal value. -/
noncomputable def truncated (f : ℝ → ℂ) (a b ε : ℝ) : ℂ :=
  ∫ x in a..b, if ε < |x| then f x / x else 0

theorem real_line_aux {f : ℝ → ℂ} (ha : a < 0) (hb : 0 < b) (hf : ContinuousOn f (Icc a b)) {σ : ℝ}
    (hσ : |σ| = 1) :
    Tendsto (fun ε : ℝ => (∫ x in a..b, f x / (x - σ * ε * Complex.I)) - truncated f a b ε) (𝓝[>] 0)
      (𝓝 (Real.pi * σ * Complex.I * f 0)) := by
  have hab : a ≤ b := by linarith
  have hE : Continuous (IccExtend hab ((Icc a b).domRestrict f)) :=
    hf.domRestrict.Icc_extend'
  have hEq : ∀ x ∈ Icc a b, IccExtend hab ((Icc a b).domRestrict f) x = f x := fun x hx => by
    rw [IccExtend_of_mem _ _ hx]; rfl
  have h := tendsto_kernel (g := fun t : ℝ => (t : ℂ)) (d := 1) ha hb Complex.continuous_ofReal hE (by simp)
    (Complex.ofRealCLM.hasDerivAt (x := (0 : ℝ))) one_ne_zero (fun t _ ht => by exact_mod_cast ht) hσ
  rw [hEq 0 ⟨ha.le, hb.le⟩, div_one] at h
  refine h.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with ε hε
  have hε : 0 < ε := hε
  have hne (x : ℝ) : (x : ℂ) - σ * ε * Complex.I ≠ 0 := fun h0 => by
    have := congrArg Complex.im h0
    simp at this
    rcases this with h | h
    · simp [h] at hσ
    · exact hε.ne' h
  have i1 : IntervalIntegrable (fun x : ℝ => f x / (x - σ * ε * Complex.I)) volume a b := by
    refine ContinuousOn.intervalIntegrable ?_
    rw [uIcc_of_le hab]
    exact hf.div (by fun_prop) fun x _ => hne x
  have i2 : IntervalIntegrable (fun x : ℝ => if ε < |x| then f x / x else 0) volume a b := by
    obtain ⟨M, hM⟩ := (isCompact_Icc (a := a) (b := b)).exists_bound_of_continuousOn hf
    rw [intervalIntegrable_iff_integrableOn_Ioc_of_le hab]
    refine (integrable_const (μ := volume.restrict (Ioc a b)) (M / ε)).mono' ?_ ?_
    · refine AEStronglyMeasurable.congr (f := (fun x : ℝ => if ε < |x| then
        IccExtend hab ((Icc a b).domRestrict f) x / x else 0)) ?_ ?_
      · have := hE.measurable
        exact (Measurable.ite (measurableSet_lt measurable_const (by fun_prop)) (by fun_prop)
          measurable_const).aestronglyMeasurable
      · filter_upwards [ae_restrict_mem measurableSet_Ioc] with x hx
        rw [hEq x (Ioc_subset_Icc_self hx)]
    · filter_upwards [ae_restrict_mem measurableSet_Ioc] with x hx
      have h1 := hM x (Ioc_subset_Icc_self hx)
      have h2 : 0 ≤ M := (norm_nonneg _).trans h1
      split_ifs with h3
      · rw [norm_div, Complex.norm_real, Real.norm_eq_abs]; gcongr
      · simp; positivity
  rw [truncated, ← intervalIntegral.integral_sub i1 i2]
  refine intervalIntegral.integral_congr fun x hx => ?_
  rw [uIcc_of_le hab] at hx
  simp only [D, hEq x hx, mul_one, norm_one, Complex.norm_real, Real.norm_eq_abs]

/-- Q1543149, **Sokhotski–Plemelj theorem** on the real line, for functions that are only continuous: let
`a < 0 < b` and let `f` be a complex function continuous on `[a, b]`. Then, as `ε → 0+`,
`∫_a^b f x / (x ± i ε) dx - ∫_{a ≤ x ≤ b, |x| > ε} f x / x dx → ∓ i π f 0`. -/
theorem sokhotski_plemelj_real_line_of_continuous {f : ℝ → ℂ} (ha : a < 0) (hb : 0 < b)
    (hf : ContinuousOn f (Icc a b)) :
    Tendsto (fun ε : ℝ => (∫ x in a..b, f x / (x + ε * Complex.I)) - truncated f a b ε) (𝓝[>] 0)
      (𝓝 (-(Complex.I * Real.pi * f 0))) ∧
    Tendsto (fun ε : ℝ => (∫ x in a..b, f x / (x - ε * Complex.I)) - truncated f a b ε) (𝓝[>] 0)
      (𝓝 (Complex.I * Real.pi * f 0)) := by
  constructor
  · convert real_line_aux ha hb hf (σ := -1) (by simp) using 2
    · simp [sub_eq_add_neg]
    · push_cast; ring
  · convert real_line_aux ha hb hf (σ := 1) (by simp) using 2
    · simp
    · push_cast; ring

theorem sub_eps_ne {ε : ℝ} (hε : 0 < ε) (x : ℝ) : (x : ℂ) - ε * Complex.I ≠ 0 := fun h0 => by
  have := congrArg Complex.im h0
  simp at this; exact hε.ne' this

theorem tendsto_integral_one_div (ha : a < 0) (hb : 0 < b) :
    Tendsto (fun ε : ℝ => ∫ x in a..b, 1 / ((x : ℂ) - ε * Complex.I)) (𝓝[>] 0)
      (𝓝 (Complex.log b - (Real.log ‖(a : ℂ)‖ - Real.pi * Complex.I))) := by
  have hF : ∀ ε : ℝ, 0 < ε → ∫ x in a..b, 1 / ((x : ℂ) - ε * Complex.I) =
      Complex.log (b - ε * Complex.I) - Complex.log (a - ε * Complex.I) := fun ε hε => by
    refine intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun x : ℝ => Complex.log (x - ε * Complex.I)) (fun x _ => ?_) ?_
    · have hd : HasDerivAt (fun x : ℝ => (x : ℂ) - ε * Complex.I) 1 x :=
        HasDerivAt.sub_const _ (hasDerivAt_id x).ofReal_comp
      have hm : (x : ℂ) - ε * Complex.I ∈ Complex.slitPlane := by
        rw [Complex.mem_slitPlane_iff]; right; simp [hε.ne']
      have h1 := HasDerivAt.clog_real hd hm
      exact h1
    · refine ContinuousOn.intervalIntegrable ?_
      have hc : Continuous fun x : ℝ => (x : ℂ) - ε * Complex.I := by fun_prop
      have h2 := continuous_const (y := (1 : ℂ)) |>.div hc fun x => sub_eps_ne hε x
      exact h2.continuousOn
  have t1 (c : ℝ) : Tendsto (fun ε : ℝ => (c : ℂ) - ε * Complex.I) (𝓝[>] 0) (𝓝 c) := by
    have : Continuous fun ε : ℝ => (c : ℂ) - ε * Complex.I := by fun_prop
    have := this.tendsto 0
    simp only [Complex.ofReal_zero, zero_mul, sub_zero] at this
    exact this.mono_left nhdsWithin_le_nhds
  have t2 : Tendsto (fun ε : ℝ => Complex.log (b - ε * Complex.I)) (𝓝[>] 0) (𝓝 (Complex.log b)) :=
    (t1 b).clog (Complex.ofReal_mem_slitPlane.2 hb)
  have t3 : Tendsto (fun ε : ℝ => Complex.log (a - ε * Complex.I)) (𝓝[>] 0)
      (𝓝 (Real.log ‖(a : ℂ)‖ - Real.pi * Complex.I)) := by
    refine (Complex.tendsto_log_nhdsWithin_im_neg_of_re_neg_of_im_zero (z := (a : ℂ)) (by simpa)
      (by simp)).comp (tendsto_nhdsWithin_iff.2 ⟨t1 a, ?_⟩)
    filter_upwards [self_mem_nhdsWithin] with ε hε
    simpa using hε
  refine (t2.sub t3).congr' ?_
  filter_upwards [self_mem_nhdsWithin] with ε hε
  exact (hF ε hε).symm
/-- Q1543149, **Sokhotski–Plemelj theorem** on the real line: let `a < 0 < b`, let `f` be continuous on
`[a, b]` and differentiable at `0`. Then the principal value `P` of `∫_a^b f x / x dx` exists and
`lim_{ε → 0+} ∫_a^b f x / (x ± i ε) dx = ∓ i π f 0 + P`. -/
theorem sokhotski_plemelj_real_line {f : ℝ → ℂ} (ha : a < 0) (hb : 0 < b)
    (hf : ContinuousOn f (Icc a b)) (hf0 : DifferentiableAt ℝ f 0) :
    ∃ P : ℂ, Tendsto (truncated f a b) (𝓝[>] 0) (𝓝 P) ∧
      Tendsto (fun ε : ℝ => ∫ x in a..b, f x / (x + ε * Complex.I)) (𝓝[>] 0)
        (𝓝 (-(Complex.I * Real.pi * f 0) + P)) ∧
      Tendsto (fun ε : ℝ => ∫ x in a..b, f x / (x - ε * Complex.I)) (𝓝[>] 0)
        (𝓝 (Complex.I * Real.pi * f 0 + P)) := by
  have hab : a ≤ b := by linarith
  have hds : ContinuousOn (dslope f 0) (Icc a b) := (continuousOn_dslope (Icc_mem_nhds ha hb)).2 ⟨hf, hf0⟩
  obtain ⟨M, hM⟩ := (isCompact_Icc (a := a) (b := b)).exists_bound_of_continuousOn hds
  have hne {ε : ℝ} (hε : 0 < ε) (x : ℝ) : (x : ℂ) - ε * Complex.I ≠ 0 := fun h0 => by
    have := congrArg Complex.im h0
    simp at this; exact hε.ne' this
  -- the part without singularity
  have h1 : Tendsto (fun ε : ℝ => ∫ x in a..b, (f x - f 0) / (x - ε * Complex.I)) (𝓝[>] 0)
      (𝓝 (∫ x in a..b, dslope f 0 x)) := by
    refine intervalIntegral.tendsto_integral_filter_of_dominated_convergence (fun _ => M) ?_ ?_
      intervalIntegrable_const ?_
    · filter_upwards [self_mem_nhdsWithin] with ε hε
      rw [uIoc_of_le hab]
      have hc : ContinuousOn (fun x : ℝ => (f x - f 0) / (x - ε * Complex.I)) (Ioc a b) :=
        ((hf.mono Ioc_subset_Icc_self).sub continuousOn_const).div (by fun_prop) fun x _ => hne hε x
      exact hc.aestronglyMeasurable measurableSet_Ioc
    · filter_upwards [self_mem_nhdsWithin] with ε hε
      refine ae_of_all _ fun x hx => ?_
      rw [uIoc_of_le hab] at hx
      have h2 := hM x (Ioc_subset_Icc_self hx)
      have h3 : f x - f 0 = x * dslope f 0 x := by
        have := sub_smul_dslope f 0 x
        rw [sub_zero, Complex.real_smul] at this; exact this.symm
      have h4 := abs_le_norm_sub x 1 ε
      rw [Complex.ofReal_one, one_mul] at h4
      rw [h3, norm_div, norm_mul, Complex.norm_real, Real.norm_eq_abs, div_le_iff₀
        (norm_pos_iff.2 (hne hε x)), mul_comm]
      gcongr
      exact (norm_nonneg _).trans h2
    · have : ∀ᵐ x : ℝ, x ≠ 0 := by simp [ae_iff]
      filter_upwards [this] with x hx _
      have hx' : (x : ℂ) ≠ 0 := by exact_mod_cast hx
      have h4 : f x - f 0 = x * dslope f 0 x := by
        have := sub_smul_dslope f 0 x
        rw [sub_zero, Complex.real_smul] at this; exact this.symm
      have hc : Continuous fun ε : ℝ => (x : ℂ) - ε * Complex.I := by fun_prop
      have h2 := (tendsto_const_nhds (x := f x - f 0)).div (hc.tendsto 0) (by simpa using hx')
      have h3 : (f x - f 0) / ((x : ℂ) - (0 : ℝ) * Complex.I) = dslope f 0 x := by
        rw [h4, Complex.ofReal_zero, zero_mul, sub_zero, mul_div_cancel_left₀ _ hx']
      rw [h3] at h2; exact h2.mono_left nhdsWithin_le_nhds
  have h2 := tendsto_integral_one_div ha hb
  have h3 : ∃ L : ℂ, Tendsto (fun ε : ℝ => ∫ x in a..b, f x / (x - ε * Complex.I)) (𝓝[>] 0) (𝓝 L) := by
    refine ⟨_, (h1.add (h2.const_mul (f 0))).congr' ?_⟩
    filter_upwards [self_mem_nhdsWithin] with ε hε
    have hi (u : ℝ → ℂ) (hu : ContinuousOn u (Icc a b)) :
        IntervalIntegrable (fun x : ℝ => u x / (x - ε * Complex.I)) volume a b := by
      refine ContinuousOn.intervalIntegrable ?_
      rw [uIcc_of_le hab]
      exact hu.div (by fun_prop) fun x _ => hne hε x
    rw [← intervalIntegral.integral_const_mul, ← intervalIntegral.integral_add
      (hi (fun x => f x - f 0) (hf.sub continuousOn_const)) ((hi (fun _ => 1) continuousOn_const).const_mul _)]
    refine intervalIntegral.integral_congr fun x _ => ?_
    have := hne hε x
    field_simp; ring
  obtain ⟨L, hL⟩ := h3
  obtain ⟨hp, hm⟩ := sokhotski_plemelj_real_line_of_continuous ha hb hf
  have hP := hL.sub hm
  simp only [sub_sub_cancel] at hP
  refine ⟨_, hP, ?_, ?_⟩
  · refine (hp.add hP).congr fun ε => ?_
    ring
  · refine (hm.add hP).congr fun ε => ?_
    ring

end Thousand.Sokhotski
