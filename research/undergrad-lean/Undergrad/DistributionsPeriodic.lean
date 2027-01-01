import Mathlib

/-!
# Periodic functions and the Dirac comb as tempered distributions

Entries 124 and 125 of the undergraduate list.
-/

open MeasureTheory Filter Topology Set SchwartzMap FourierTransform
open scoped ENNReal NNReal ContDiff

namespace Undergrad.Distributions

/-- The character `x ↦ exp (2 π i t x)`. -/
noncomputable def char (t x : ℝ) : ℂ := Complex.exp (2 * Real.pi * Complex.I * t * x)

lemma continuous_char (t : ℝ) : Continuous (char t) := by unfold char; fun_prop

lemma norm_char (t x : ℝ) : ‖char t x‖ = 1 := by
  rw [char, show 2 * (Real.pi : ℂ) * Complex.I * t * x =
    ((2 * Real.pi * t * x : ℝ) : ℂ) * Complex.I by push_cast; ring]
  exact Complex.norm_exp_ofReal_mul_I _

/-! ### Summability over an arithmetic progression -/

lemma summable_weight {T : ℝ} (hT : 0 < T) :
    Summable fun n : ℤ => (1 + (n * T) ^ 2)⁻¹ := by
  refine Summable.of_norm_bounded_eventually
    (g := fun n : ℤ => (T ^ 2)⁻¹ * (1 / (n : ℝ) ^ 2))
    ((Real.summable_one_div_int_pow.2 one_lt_two).mul_left _) ?_
  filter_upwards [(Set.finite_singleton (0 : ℤ)).compl_mem_cofinite] with n hn
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn
  rw [Real.norm_of_nonneg (by positivity), one_div, ← mul_inv, mul_pow]
  gcongr
  nlinarith

lemma schwartz_le_weight (φ : 𝓢(ℝ, ℂ)) : ∃ C, ∀ x : ℝ, ‖φ x‖ ≤ C * (1 + x ^ 2)⁻¹ := by
  refine ⟨SchwartzMap.seminorm ℝ 0 0 φ + SchwartzMap.seminorm ℝ 2 0 φ, fun x => ?_⟩
  have h0 := SchwartzMap.norm_le_seminorm ℝ φ x
  have h2 := SchwartzMap.norm_pow_mul_le_seminorm ℝ φ 2 x
  rw [Real.norm_eq_abs, sq_abs] at h2
  rw [← div_eq_mul_inv, le_div_iff₀ (by positivity)]
  linarith

lemma summable_schwartz_progression (φ : 𝓢(ℝ, ℂ)) {T : ℝ} (hT : 0 < T) :
    Summable fun n : ℤ => φ (n * T) := by
  obtain ⟨C, hC⟩ := schwartz_le_weight φ
  exact Summable.of_norm_bounded ((summable_weight hT).mul_left C) fun n => hC _

/-! ### Poisson's formula with an arbitrary period -/

lemma fourier_eq_integral_char (φ : 𝓢(ℝ, ℂ)) (t : ℝ) :
    𝓕 φ t = ∫ x, char (-t) x * φ x := by
  rw [SchwartzMap.fourier_coe, Real.fourier_real_eq_integral_exp_smul]
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  simp only [char, smul_eq_mul]
  congr 2
  push_cast; ring

/-- **Poisson's formula**: `∑ₙ ψ(x + nT) = T⁻¹ ∑ₙ 𝓕ψ(n/T) exp (2πi n x / T)`. -/
theorem poisson_period (ψ : 𝓢(ℝ, ℂ)) {T : ℝ} (hT : 0 < T) (x : ℝ) :
    ∑' n : ℤ, ψ (x + n * T) = (T : ℂ)⁻¹ * ∑' n : ℤ, 𝓕 ψ (n * T⁻¹) * char (n * T⁻¹) x := by
  let e : ℝ ≃L[ℝ] ℝ := ContinuousLinearEquiv.smulLeft (Units.mk0 T hT.ne')
  let ψT : 𝓢(ℝ, ℂ) := SchwartzMap.compCLMOfContinuousLinearEquiv ℂ e ψ
  have h1 : ∀ y, ψT y = ψ (T * y) := fun y => rfl
  have h2 : ∀ t : ℝ, 𝓕 ψT t = (T : ℂ)⁻¹ * 𝓕 ψ (t * T⁻¹) := by
    intro t
    rw [fourier_eq_integral_char, fourier_eq_integral_char]
    have := Measure.integral_comp_mul_left (fun y => char (-(t * T⁻¹)) y * ψ y) T
    rw [abs_of_pos (inv_pos.2 hT)] at this
    rw [show (T : ℂ)⁻¹ = ((T⁻¹ : ℝ) : ℂ) by push_cast; rfl, ← Complex.real_smul, ← this]
    refine integral_congr_ae (ae_of_all _ fun y => ?_)
    simp only [h1, char]
    congr 2
    have : (T : ℂ) ≠ 0 := by exact_mod_cast hT.ne'
    push_cast; field_simp
  have h := SchwartzMap.tsum_eq_tsum_fourier ψT (T⁻¹ * x)
  simp_rw [h1, h2] at h
  rw [← tsum_mul_left]
  convert h using 3 with n n
  · congr 1; field_simp
  · rw [mul_assoc]
    congr 2
    rw [AddCircle.fourier_coe_apply, char]
    congr 1
    push_cast; ring

lemma fourier_fourier_apply (φ : 𝓢(ℝ, ℂ)) (x : ℝ) : 𝓕 (𝓕 φ) x = φ (-x) := by
  have h : 𝓕⁻ (𝓕 φ) (-x) = φ (-x) := by rw [fourierInv_fourier_eq]
  rw [← h, SchwartzMap.fourierInv_coe, Real.fourierInv_eq_fourier_neg, neg_neg,
    SchwartzMap.fourier_coe]

/-- Convergence of a series of tempered distributions can be checked on each test function. -/
lemma hasSum_tempered_of_apply {ι : Type*} {S : ι → 𝓢'(ℝ, ℂ)} {S₀ : 𝓢'(ℝ, ℂ)}
    (h : ∀ φ : 𝓢(ℝ, ℂ), HasSum (fun i => S i φ) (S₀ φ)) : HasSum S S₀ := by
  rw [HasSum, PointwiseConvergenceCLM.tendsto_iff_forall_tendsto]
  intro φ
  refine (h φ).congr fun s => ?_
  induction s using Finset.cons_induction with
  | empty => simp
  | cons i s hi ih => rw [Finset.sum_cons, Finset.sum_cons, ih]; rfl

/-! ### The Dirac comb -/

/-- The measure `∑_{n ∈ ℤ} δ_{nT}`. -/
noncomputable def combMeasure (T : ℝ) : Measure ℝ :=
  Measure.sum fun n : ℤ => (1 : ℝ≥0∞) • Measure.dirac ((n : ℝ) * T)

lemma hasTemperateGrowth_combMeasure {T : ℝ} (hT : 0 < T) :
    (combMeasure T).HasTemperateGrowth := by
  refine ⟨⟨2, ?_⟩⟩
  refine integrable_sum_dirac (by simp) ?_
  refine Summable.of_nonneg_of_le (fun n => by positivity) (fun n => ?_) (summable_weight hT)
  have h : (0 : ℝ) ≤ |(n : ℝ) * T| := abs_nonneg _
  rw [ENNReal.toReal_one, one_mul, Real.norm_of_nonneg (by positivity), Real.rpow_neg (by positivity),
    Real.norm_eq_abs, Nat.cast_ofNat, Real.rpow_two]
  gcongr
  nlinarith [sq_abs ((n : ℝ) * T)]

/-- Entry 125: the **Dirac comb** `Ш_T = ∑_{n ∈ ℤ} δ_{nT}`, as a tempered distribution. -/
noncomputable def diracComb (T : ℝ) (hT : 0 < T) : 𝓢'(ℝ, ℂ) :=
  have := hasTemperateGrowth_combMeasure hT
  (combMeasure T).toTemperedDistribution

/-- Entry 125: `⟨Ш_T, φ⟩ = ∑_{n ∈ ℤ} φ(nT)`. -/
theorem diracComb_apply {T : ℝ} (hT : 0 < T) (φ : 𝓢(ℝ, ℂ)) :
    diracComb T hT φ = ∑' n : ℤ, φ (n * T) := by
  have := hasTemperateGrowth_combMeasure hT
  change ∫ x, φ x ∂(combMeasure T) = _
  rw [combMeasure, integral_sum_dirac_eq_tsum (by simp)]
  · simp
  · simpa using (summable_schwartz_progression φ hT).norm

/-- Entry 125: the series `∑_{n ∈ ℤ} δ_{nT}` converges to the Dirac comb in `𝓢'(ℝ)`. -/
theorem hasSum_diracComb {T : ℝ} (hT : 0 < T) :
    HasSum (fun n : ℤ => TemperedDistribution.delta ((n : ℝ) * T)) (diracComb T hT) := by
  refine hasSum_tempered_of_apply fun φ => ?_
  rw [diracComb_apply]
  exact (summable_schwartz_progression φ hT).hasSum

/-- Entry 125: **the Fourier transform of a Dirac comb is a Dirac comb**,
`𝓕 Ш_T = T⁻¹ Ш_{1/T}`. This is Poisson's formula. -/
theorem fourier_diracComb {T : ℝ} (hT : 0 < T) :
    𝓕 (diracComb T hT) = (T : ℂ)⁻¹ • diracComb T⁻¹ (inv_pos.2 hT) := by
  ext φ
  rw [TemperedDistribution.fourier_apply, diracComb_apply]
  change _ = (T : ℂ)⁻¹ • (diracComb T⁻¹ (inv_pos.2 hT) φ)
  rw [diracComb_apply, smul_eq_mul]
  have h := poisson_period (𝓕 φ) hT 0
  simp only [zero_add] at h
  rw [h]
  congr 1
  rw [← (Equiv.neg ℤ).tsum_eq]
  refine tsum_congr fun n => ?_
  rw [fourier_fourier_apply]
  simp [char]

/-! ### Periodic functions -/

section Periodic

variable {T : ℝ} {f : ℝ → ℂ}

lemma weight_le {T : ℝ} (hT : 0 < T) (n : ℤ) {x : ℝ} (hx : x ∈ Ioc ((n : ℝ) * T) ((n + 1) * T)) :
    (1 + x ^ 2)⁻¹ ≤ (1 + (n * T) ^ 2)⁻¹ + (1 + (((n + 1 : ℤ) : ℝ) * T) ^ 2)⁻¹ := by
  have h1 : 0 ≤ (1 + ((n : ℝ) * T) ^ 2)⁻¹ := by positivity
  have h2 : 0 ≤ (1 + (((n + 1 : ℤ) : ℝ) * T) ^ 2)⁻¹ := by positivity
  rcases le_or_gt 0 n with hn | hn
  · have h0 : (0 : ℝ) ≤ n * T := by positivity
    have : (1 + x ^ 2)⁻¹ ≤ (1 + ((n : ℝ) * T) ^ 2)⁻¹ := by
      gcongr; exact hx.1.le
    linarith
  · have hn' : ((n : ℝ) + 1) ≤ 0 := by exact_mod_cast hn
    have h0 : ((n : ℝ) + 1) * T ≤ 0 := mul_nonpos_of_nonpos_of_nonneg hn' hT.le
    have : (1 + x ^ 2)⁻¹ ≤ (1 + (((n + 1 : ℤ) : ℝ) * T) ^ 2)⁻¹ := by
      push_cast
      gcongr 1
      nlinarith [hx.2]
    linarith

lemma iUnion_periods (hT : 0 < T) : ⋃ n : ℤ, Ioc ((n : ℝ) * T) ((n + 1) * T) = univ := by
  simpa using iUnion_Ioc_zsmul hT

lemma disjoint_periods (T : ℝ) :
    Pairwise (Function.onFun Disjoint fun n : ℤ => Ioc ((n : ℝ) * T) ((n + 1) * T)) := by
  simpa using pairwise_disjoint_Ioc_zsmul T

lemma setIntegral_period {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] (hT : 0 < T)
    (g : ℝ → E) (n : ℤ) :
    ∫ x in Ioc ((n : ℝ) * T) ((n + 1) * T), g x = ∫ x in Ioc 0 T, g (x + n * T) := by
  rw [← intervalIntegral.integral_of_le (by nlinarith), ← intervalIntegral.integral_of_le hT.le,
    intervalIntegral.integral_comp_add_right]
  congr 1 <;> ring

/-- A periodic function that is integrable over a period is integrable against `1 / (1 + x²)`. -/
lemma integrable_periodic_weight (hT : 0 < T) (hf : Function.Periodic f T)
    (hi : IntegrableOn f (Ioc 0 T)) :
    Integrable fun x => (((1 + x ^ 2)⁻¹ : ℝ) : ℂ) * f x := by
  have hn : ∀ n : ℤ, IntegrableOn f (Ioc ((n : ℝ) * T) ((n + 1) * T)) := by
    intro n
    have h1 : IntervalIntegrable f volume 0 T :=
      (intervalIntegrable_iff_integrableOn_Ioc_of_le hT.le).2 hi
    have := h1.comp_add_right (-(n * T))
    rw [← intervalIntegrable_iff_integrableOn_Ioc_of_le (by nlinarith)]
    convert this using 1
    · ext x
      have := hf.sub_int_mul_eq (x := x) n
      rw [← sub_eq_add_neg, this]
    · ring
    · ring
  have hw : Continuous fun x : ℝ => (((1 + x ^ 2)⁻¹ : ℝ) : ℂ) :=
    Complex.continuous_ofReal.comp ((by fun_prop : Continuous fun x : ℝ => 1 + x ^ 2).inv₀
      fun x => by positivity)
  have hwn : ∀ x : ℝ, ‖(((1 + x ^ 2)⁻¹ : ℝ) : ℂ)‖ = (1 + x ^ 2)⁻¹ := fun x => by
    rw [Complex.norm_real, Real.norm_of_nonneg (by positivity)]
  have hw1 : ∀ x : ℝ, ‖(((1 + x ^ 2)⁻¹ : ℝ) : ℂ)‖ ≤ 1 := fun x => by
    rw [hwn]; exact inv_le_one_of_one_le₀ (by nlinarith [sq_nonneg x])
  have hin : ∀ n : ℤ, IntegrableOn (fun x => (((1 + x ^ 2)⁻¹ : ℝ) : ℂ) * f x)
      (Ioc ((n : ℝ) * T) ((n + 1) * T)) := fun n =>
    (hn n).bdd_mul hw.aestronglyMeasurable (ae_of_all _ hw1)
  rw [← integrableOn_univ, ← iUnion_periods hT]
  refine integrableOn_iUnion_of_summable_integral_norm hin ?_
  have hsum : Summable fun n : ℤ => ((1 + (n * T) ^ 2)⁻¹ + (1 + (((n + 1 : ℤ) : ℝ) * T) ^ 2)⁻¹) *
      ∫ x in Ioc 0 T, ‖f x‖ :=
    ((summable_weight hT).add ((Equiv.addRight (1 : ℤ)).summable_iff.2
      (summable_weight hT))).mul_right _
  refine Summable.of_nonneg_of_le (fun n => by positivity) (fun n => ?_) hsum
  calc ∫ x in Ioc ((n : ℝ) * T) ((n + 1) * T), ‖(((1 + x ^ 2)⁻¹ : ℝ) : ℂ) * f x‖
      ≤ ∫ x in Ioc ((n : ℝ) * T) ((n + 1) * T),
          ((1 + (n * T) ^ 2)⁻¹ + (1 + (((n + 1 : ℤ) : ℝ) * T) ^ 2)⁻¹) * ‖f x‖ := by
        refine setIntegral_mono_on (hin n).norm ((hn n).norm.const_mul _) measurableSet_Ioc ?_
        intro x hx
        rw [norm_mul, hwn]
        gcongr
        exact weight_le hT n hx
    _ = _ := by
        rw [integral_const_mul, setIntegral_period hT]
        congr 1
        refine setIntegral_congr_fun measurableSet_Ioc fun x _ => ?_
        simp only [hf.int_mul n x]

lemma hasTemperateGrowth_sq : (fun x : ℝ => ((1 + x ^ 2 : ℝ) : ℂ)).HasTemperateGrowth := by
  have h : (fun x : ℝ => 1 + x ^ 2).HasTemperateGrowth := by fun_prop
  exact Complex.hasTemperateGrowth_ofReal.comp h

/-- Entry 124: the tempered distribution `φ ↦ ∫ φ f` of a **periodic function** `f` that is
integrable over one period. -/
noncomputable def periodicTempered (hT : 0 < T) (hf : Function.Periodic f T)
    (hi : IntegrableOn f (Ioc 0 T)) : 𝓢'(ℝ, ℂ) :=
  TemperedDistribution.smulLeftCLM ℂ (fun x : ℝ => ((1 + x ^ 2 : ℝ) : ℂ))
    (Lp.toTemperedDistribution
      ((memLp_one_iff_integrable.2 (integrable_periodic_weight hT hf hi)).toLp))

/-- Entry 124: the action of the distribution of a periodic function. -/
theorem periodicTempered_apply (hT : 0 < T) (hf : Function.Periodic f T)
    (hi : IntegrableOn f (Ioc 0 T)) (φ : 𝓢(ℝ, ℂ)) :
    periodicTempered hT hf hi φ = ∫ x, φ x * f x := by
  rw [periodicTempered, TemperedDistribution.smulLeftCLM_apply_apply,
    Lp.toTemperedDistribution_apply]
  refine integral_congr_ae ?_
  filter_upwards [(memLp_one_iff_integrable.2 (integrable_periodic_weight hT hf hi)).coeFn_toLp]
    with x hx
  rw [hx, SchwartzMap.smulLeftCLM_apply_apply hasTemperateGrowth_sq, smul_eq_mul, smul_eq_mul]
  have : ((1 + x ^ 2 : ℝ) : ℂ) ≠ 0 := by
    have : (0 : ℝ) < 1 + x ^ 2 := by positivity
    exact_mod_cast this.ne'
  rw [Complex.ofReal_inv]
  field_simp

lemma integrable_schwartz_mul_periodic (hT : 0 < T) (hf : Function.Periodic f T)
    (hi : IntegrableOn f (Ioc 0 T)) (φ : 𝓢(ℝ, ℂ)) : Integrable fun x => φ x * f x := by
  have h1 := integrable_periodic_weight hT hf hi
  obtain ⟨C, hC⟩ := schwartz_le_weight φ
  have hne : ∀ x : ℝ, ((1 + x ^ 2 : ℝ) : ℂ) ≠ 0 := fun x => by
    have : (0 : ℝ) < 1 + x ^ 2 := by positivity
    exact_mod_cast this.ne'
  have h2 : (fun x => φ x * f x) = fun x => (φ x * ((1 + x ^ 2 : ℝ) : ℂ)) *
      ((((1 + x ^ 2)⁻¹ : ℝ) : ℂ) * f x) := by
    ext x
    have := hne x
    rw [Complex.ofReal_inv]
    field_simp
  rw [h2]
  refine h1.bdd_mul (c := C) (by fun_prop) (ae_of_all _ fun x => ?_)
  have h0 : (0 : ℝ) < 1 + x ^ 2 := by positivity
  rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg h0.le]
  have := hC x
  rwa [← div_eq_mul_inv, le_div_iff₀ h0] at this

/-- The `n`-th **Fourier coefficient** of a `T`-periodic function,
`cₙ = T⁻¹ ∫₀ᵀ f(x) exp (-2πi n x / T) dx`. -/
noncomputable def coeffPeriodic (T : ℝ) (f : ℝ → ℂ) (n : ℤ) : ℂ :=
  (T : ℂ)⁻¹ * ∫ x in Ioc 0 T, char (-(n * T⁻¹)) x * f x

/-- Unfolding: `∫_ℝ ψ f = ∫₀ᵀ (∑ₙ ψ(x + nT)) f(x) dx`. -/
lemma integral_eq_integral_period (hT : 0 < T) (hf : Function.Periodic f T)
    (hi : IntegrableOn f (Ioc 0 T)) (ψ : 𝓢(ℝ, ℂ)) :
    ∫ x, ψ x * f x = ∫ x in Ioc 0 T, (∑' n : ℤ, ψ (x + n * T)) * f x := by
  have hg := integrable_schwartz_mul_periodic hT hf hi ψ
  have hU : ∀ {E : Type} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E] (g : ℝ → E),
      Integrable g → HasSum (fun n : ℤ => ∫ x in Ioc 0 T, g (x + n * T)) (∫ x, g x) := by
    intro E _ _ _ g hg
    have := hasSum_integral_iUnion (μ := volume) (f := g)
      (s := fun n : ℤ => Ioc ((n : ℝ) * T) ((n + 1) * T)) (fun n => measurableSet_Ioc)
      (disjoint_periods T) hg.integrableOn
    simpa only [iUnion_periods hT, setIntegral_univ, setIntegral_period hT] using this
  have h1 := hU _ hg
  have h2 := (hU _ hg.norm).summable
  simp only [hf.int_mul _ _] at h1 h2
  have hint : ∀ n : ℤ, IntegrableOn (fun x => ψ (x + n * T) * f x) (Ioc 0 T) := by
    intro n
    have := (hg.comp_add_right ((n : ℝ) * T)).integrableOn (s := Ioc 0 T)
    simpa only [hf.int_mul _ _] using this
  have h3 := hasSum_integral_of_summable_integral_norm hint h2
  rw [h1.unique h3]
  exact integral_congr_ae (ae_of_all _ fun x => tsum_mul_right)

/-- Entry 124: **Fourier transform of a periodic function**. The Fourier transform, as a tempered
distribution, of a `T`-periodic function `f` integrable over a period is
`∑ₙ cₙ(f) δ_{n/T}`, with convergence in `𝓢'(ℝ)`. -/
theorem hasSum_fourier_periodicTempered (hT : 0 < T) (hf : Function.Periodic f T)
    (hi : IntegrableOn f (Ioc 0 T)) :
    HasSum (fun n : ℤ => coeffPeriodic T f n • TemperedDistribution.delta ((n : ℝ) * T⁻¹))
      (𝓕 (periodicTempered hT hf hi)) := by
  refine hasSum_tempered_of_apply fun φ => ?_
  change HasSum (fun n : ℤ => coeffPeriodic T f n • φ ((n : ℝ) * T⁻¹)) _
  rw [TemperedDistribution.fourier_apply, periodicTempered_apply,
    integral_eq_integral_period hT hf hi]
  have hs := summable_schwartz_progression φ (inv_pos.2 hT)
  have hP : ∀ x, ∑' n : ℤ, 𝓕 φ (x + n * T) =
      ∑' n : ℤ, (T : ℂ)⁻¹ * (φ (n * T⁻¹) * char (-(n * T⁻¹)) x) := by
    intro x
    rw [poisson_period (𝓕 φ) hT x, ← tsum_mul_left, ← (Equiv.neg ℤ).tsum_eq]
    refine tsum_congr fun n => ?_
    rw [fourier_fourier_apply]
    simp
  have hterm : ∀ n : ℤ, ∫ x in Ioc 0 T, (T : ℂ)⁻¹ * (φ (n * T⁻¹) * char (-(n * T⁻¹)) x) * f x =
      coeffPeriodic T f n • φ ((n : ℝ) * T⁻¹) := by
    intro n
    rw [coeffPeriodic, smul_eq_mul, mul_assoc, ← integral_mul_const, ← integral_const_mul]
    refine integral_congr_ae (ae_of_all _ fun x => ?_)
    ring
  have hF : ∀ n : ℤ, IntegrableOn
      (fun x => (T : ℂ)⁻¹ * (φ (n * T⁻¹) * char (-(n * T⁻¹)) x) * f x) (Ioc 0 T) := fun n => by
    refine hi.bdd_mul (c := ‖(T : ℂ)⁻¹‖ * ‖φ (n * T⁻¹)‖)
      (by have := continuous_char (-(n * T⁻¹)); fun_prop) (ae_of_all _ fun x => ?_)
    rw [norm_mul, norm_mul, norm_char, mul_one]
  have h4 := hasSum_integral_of_summable_integral_norm hF (by
    simp only [norm_mul, norm_char, mul_one, integral_const_mul]
    exact ((hs.norm).mul_left _).mul_right _)
  simp only [hterm] at h4
  convert h4 using 1
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  simp only [hP, tsum_mul_right]

/-- Entry 124: **the Fourier series of a periodic function `f` converges to `f` in `𝓢'(ℝ)`**, for
every `T`-periodic `f` integrable over a period: for each Schwartz function `φ`,
`∫ φ f = ∑ₙ cₙ(f) ∫ φ(x) exp (2πi n x / T) dx`. -/
theorem hasSum_fourierSeries_periodicTempered (hT : 0 < T) (hf : Function.Periodic f T)
    (hi : IntegrableOn f (Ioc 0 T)) (φ : 𝓢(ℝ, ℂ)) :
    HasSum (fun n : ℤ => coeffPeriodic T f n * ∫ x, char (n * T⁻¹) x * φ x)
      (∫ x, φ x * f x) := by
  have h := hasSum_fourier_periodicTempered hT hf hi
  have h2 := h.mapL (PointwiseConvergenceCLM.evalCLM (RingHom.id ℂ) ℂ (𝓕⁻ φ : 𝓢(ℝ, ℂ)))
  have h3 : 𝓕 (periodicTempered hT hf hi) (𝓕⁻ φ : 𝓢(ℝ, ℂ)) = ∫ x, φ x * f x := by
    rw [TemperedDistribution.fourier_apply, fourier_fourierInv_eq, periodicTempered_apply]
  have h4 : ∀ t : ℝ, (𝓕⁻ φ : 𝓢(ℝ, ℂ)) t = ∫ x, char t x * φ x := fun t => by
    rw [SchwartzMap.fourierInv_coe, Real.fourierInv_eq_fourier_neg, ← SchwartzMap.fourier_coe,
      fourier_eq_integral_char, neg_neg]
  rw [← h3]
  simp_rw [← h4]
  exact h2

lemma char_periodic (hT : 0 < T) (n : ℤ) : Function.Periodic (char (n * T⁻¹)) T := fun x => by
  have h : 2 * Real.pi * Complex.I * ((n : ℂ) * (T : ℂ)⁻¹) * (x + T) =
      2 * Real.pi * Complex.I * ((n : ℂ) * (T : ℂ)⁻¹) * x + n * (2 * Real.pi * Complex.I) := by
    have : (T : ℂ) ≠ 0 := by exact_mod_cast hT.ne'
    field_simp
  simp only [char]
  push_cast
  convert Complex.exp_periodic.int_mul n
    (2 * Real.pi * Complex.I * ((n : ℂ) * (T : ℂ)⁻¹) * x) using 2

/-- The exponential `x ↦ exp (2πi n x / T)` as a tempered distribution. -/
noncomputable def charTempered (hT : 0 < T) (n : ℤ) : 𝓢'(ℝ, ℂ) :=
  periodicTempered hT (char_periodic hT n)
    ((continuous_char _).integrableOn_Icc.mono_set Ioc_subset_Icc_self)

/-- Entry 124: the Fourier series `∑ₙ cₙ(f) exp (2πi n x / T)` converges to `f`, as a series in the
space `𝓢'(ℝ)`, whose topology in Mathlib is that of pointwise convergence on test functions. -/
theorem hasSum_periodicTempered (hT : 0 < T) (hf : Function.Periodic f T)
    (hi : IntegrableOn f (Ioc 0 T)) :
    HasSum (fun n : ℤ => coeffPeriodic T f n • charTempered hT n) (periodicTempered hT hf hi) := by
  refine hasSum_tempered_of_apply fun φ => ?_
  rw [periodicTempered_apply]
  refine (hasSum_fourierSeries_periodicTempered hT hf hi φ).congr_fun fun n => ?_
  rw [smul_apply, charTempered, periodicTempered_apply, smul_eq_mul]
  congr 1
  exact integral_congr_ae (ae_of_all _ fun x => mul_comm _ _)

end Periodic

end Undergrad.Distributions
