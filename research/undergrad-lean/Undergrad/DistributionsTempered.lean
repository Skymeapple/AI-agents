import Mathlib

/-!
# Tempered distributions: Gaussians, `L²` functions, convolution

Entries 122, 123 and 127 of the undergraduate list.
`𝓢(E, F)` and `𝓢'(E, F)` are Mathlib's Schwartz space and space of tempered distributions.
-/

open MeasureTheory Filter Topology Set SchwartzMap FourierTransform
open scoped ENNReal NNReal ContDiff

namespace Undergrad.Distributions

section Gaussian

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

lemma gaussian_decay {a : ℝ} (ha : 0 < a) (k n : ℕ) :
    ∃ C, ∀ x : V, ‖x‖ ^ k * ‖iteratedFDeriv ℝ n (fun x : V => Real.exp (-a * ‖x‖ ^ 2)) x‖ ≤ C := by
  obtain ⟨m, C, hC, h⟩ :=
    (Function.hasTemperateGrowth_norm_sq (H := V)).norm_iteratedFDeriv_le_uniform n
  set D : V → ℝ := fun x => (C + 1) * (1 + ‖x‖) ^ m with hD
  have hD1 : ∀ x, 1 ≤ D x := fun x => by
    have : 1 ≤ (1 + ‖x‖) ^ m := one_le_pow₀ (by linarith [norm_nonneg x])
    nlinarith
  have key : ∀ x : V, ‖iteratedFDeriv ℝ n (fun x : V => Real.exp (-a * ‖x‖ ^ 2)) x‖ ≤
      n.factorial * ((a + 1) ^ n * Real.exp (-a * ‖x‖ ^ 2)) * D x ^ n := by
    intro x
    refine norm_iteratedFDeriv_comp_le (g := fun t : ℝ => Real.exp (-a * t))
      (f := fun x : V => ‖x‖ ^ 2) (N := (n : ℕ∞ω)) (by fun_prop) (contDiff_norm_sq ℝ) le_rfl x
      (fun i hi => ?_) (fun i hi hin => ?_)
    · rw [norm_iteratedFDeriv_eq_norm_iteratedDeriv, iteratedDeriv_exp_const_mul]
      rw [norm_mul, norm_pow, norm_neg, Real.norm_of_nonneg ha.le,
        Real.norm_of_nonneg (Real.exp_pos _).le]
      gcongr
      exact (pow_le_pow_left₀ ha.le (by linarith) i).trans (pow_le_pow_right₀ (by linarith) hi)
    · refine (h i hin x).trans ?_
      calc C * (1 + ‖x‖) ^ m ≤ D x := by simp only [hD]; gcongr; linarith
        _ ≤ D x ^ i := le_self_pow₀ (hD1 x) (by omega)
  set N := k + m * n
  refine ⟨n.factorial * (a + 1) ^ n * (C + 1) ^ n * (N.factorial * Real.exp (1 + 1 / (4 * a))),
    fun x => ?_⟩
  have h1 : (1 + ‖x‖) ^ N ≤ N.factorial * Real.exp (1 + ‖x‖) := by
    have := Real.pow_div_factorial_le_exp (1 + ‖x‖) (by positivity) N
    rwa [div_le_iff₀' (by positivity)] at this
  have h2 : Real.exp (1 + ‖x‖) * Real.exp (-a * ‖x‖ ^ 2) ≤ Real.exp (1 + 1 / (4 * a)) := by
    rw [← Real.exp_add, Real.exp_le_exp]
    have : 1 / (4 * a) - ‖x‖ + a * ‖x‖ ^ 2 = a * (‖x‖ - 1 / (2 * a)) ^ 2 := by field_simp; ring
    have h3 : 0 ≤ a * (‖x‖ - 1 / (2 * a)) ^ 2 := by positivity
    linarith
  calc ‖x‖ ^ k * ‖iteratedFDeriv ℝ n (fun x : V => Real.exp (-a * ‖x‖ ^ 2)) x‖
      ≤ (1 + ‖x‖) ^ k * (n.factorial * ((a + 1) ^ n * Real.exp (-a * ‖x‖ ^ 2)) * D x ^ n) := by
        gcongr
        · linarith
        · exact key x
    _ = n.factorial * (a + 1) ^ n * (C + 1) ^ n * ((1 + ‖x‖) ^ N * Real.exp (-a * ‖x‖ ^ 2)) := by
        simp only [hD, N, mul_pow, pow_add, pow_mul]; ring
    _ ≤ n.factorial * (a + 1) ^ n * (C + 1) ^ n *
          (N.factorial * Real.exp (1 + ‖x‖) * Real.exp (-a * ‖x‖ ^ 2)) := by gcongr
    _ ≤ _ := by rw [mul_assoc (N.factorial : ℝ)]; gcongr

/-- Entry 122: for `a > 0` the **Gaussian function** `x ↦ exp (-a ‖x‖²)` on a Euclidean space
belongs to the Schwartz space `𝓢(V, ℝ)`. -/
noncomputable def gaussianReal (V : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {a : ℝ} (ha : 0 < a) : 𝓢(V, ℝ) where
  toFun x := Real.exp (-a * ‖x‖ ^ 2)
  smooth' := Real.contDiff_exp.comp (contDiff_const.mul (contDiff_norm_sq ℝ))
  decay' := gaussian_decay ha

@[simp] lemma gaussianReal_apply {a : ℝ} (ha : 0 < a) (x : V) :
    gaussianReal V ha x = Real.exp (-a * ‖x‖ ^ 2) := rfl

/-- Entry 122: the Gaussian as an element of the complex Schwartz space. -/
noncomputable def gaussian (V : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {a : ℝ} (ha : 0 < a) : 𝓢(V, ℂ) :=
  SchwartzMap.postcompCLM (𝕜 := ℝ) Complex.ofRealCLM (gaussianReal V ha)

@[simp] lemma gaussian_apply {a : ℝ} (ha : 0 < a) (x : V) :
    gaussian V ha x = Real.exp (-a * ‖x‖ ^ 2) := rfl

/-- Entry 122: the **Fourier transform of a Gaussian is a Gaussian**,
`𝓕 (exp (-a ‖x‖²)) (ξ) = (π / a) ^ (d / 2) exp (-π² ‖ξ‖² / a)`. -/
theorem fourier_gaussian [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V]
    {a : ℝ} (ha : 0 < a) :
    𝓕 (gaussian V ha) =
      (((Real.pi / a) ^ (Module.finrank ℝ V / 2 : ℝ) : ℝ) : ℂ) •
        gaussian V (a := Real.pi ^ 2 / a) (by positivity) := by
  ext ξ
  have h := fourier_gaussian_innerProductSpace (V := V) (b := (a : ℂ)) (by simpa using ha) ξ
  have h1 : (gaussian V ha : V → ℂ) = fun v => Complex.exp (-(a : ℂ) * ‖v‖ ^ 2) := by
    ext x; simp
  rw [SchwartzMap.fourier_coe, h1, h, smul_apply, gaussian_apply, smul_eq_mul,
    Complex.ofReal_cpow (by positivity)]
  push_cast
  congr 2
  field_simp

end Gaussian

section L2

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] (μ : Measure E) [μ.HasTemperateGrowth]
  [IsLocallyFiniteMeasure μ]

/-- Entry 123, **`L²` functions as tempered distributions, and Riesz representation**: a tempered
distribution `T` is given by integration against a function `f ∈ L²`, with `‖f‖₂ ≤ C`, if and only
if `|⟨T, φ⟩| ≤ C ‖φ‖₂` for all Schwartz functions `φ`. Uniqueness is `l2_unique`. -/
theorem exists_L2_iff_bound (T : 𝓢'(E, ℂ)) {C : ℝ} (hC : 0 ≤ C) :
    (∃ f : Lp ℂ 2 μ, ‖f‖ ≤ C ∧ ∀ φ : 𝓢(E, ℂ), T φ = ∫ x, φ x * f x ∂μ) ↔
      ∀ φ : 𝓢(E, ℂ), ‖T φ‖ ≤ C * ‖φ.toLp 2 μ‖ := by
  have hstar : ∀ f : Lp ℂ 2 μ, ‖star f‖ = ‖f‖ := fun f => by
    rw [Lp.norm_def, Lp.norm_def]
    congr 1
    refine eLpNorm_congr_norm_ae (μ := μ) (f := ⇑(star f)) (g := ⇑f)
      (Lp.memLp (star f)).aestronglyMeasurable (Lp.memLp f).aestronglyMeasurable ?_
    filter_upwards [Lp.coeFn_star f] with x h1
    rw [h1]; simp
  have hint : ∀ (f : Lp ℂ 2 μ) (φ : 𝓢(E, ℂ)),
      ∫ x, φ x * f x ∂μ = inner ℂ (star f) (φ.toLp 2 μ) := by
    intro f φ
    rw [L2.inner_def]
    refine integral_congr_ae ?_
    filter_upwards [Lp.coeFn_star f, φ.coeFn_toLp (p := 2) (by simp) μ] with x h1 h2
    rw [h1, h2]
    simp [RCLike.inner_apply]
  constructor
  · rintro ⟨f, hf, h⟩ φ
    rw [h φ, hint]
    refine (norm_inner_le_norm _ _).trans ?_
    rw [hstar]
    gcongr
  · intro h
    have hdense : DenseRange (SchwartzMap.toLpCLM ℂ ℂ (E := E) 2 μ).toLinearMap :=
      SchwartzMap.denseRange_toLpCLM (by simp)
    set L : Lp ℂ 2 μ →L[ℂ] ℂ := T.toLinearMap.extendOfNorm
      (SchwartzMap.toLpCLM ℂ ℂ (E := E) 2 μ).toLinearMap with hL
    have hL1 : ∀ φ : 𝓢(E, ℂ), L (φ.toLp 2 μ) = T φ := fun φ =>
      LinearMap.extendOfNorm_eq hdense ⟨C, h⟩ φ
    have hL2 : ‖L‖ ≤ C := LinearMap.opNorm_extendOfNorm_le hdense hC h
    refine ⟨star ((InnerProductSpace.toDual ℂ (Lp ℂ 2 μ)).symm L), ?_, fun φ => ?_⟩
    · rw [hstar, LinearIsometryEquiv.norm_map]; exact hL2
    · rw [hint, star_star, InnerProductSpace.toDual_symm_apply, hL1]

/-- Entry 123: an `L²` function is determined by its tempered distribution. -/
theorem l2_unique {f g : Lp ℂ 2 μ}
    (h : ∀ φ : 𝓢(E, ℂ), ∫ x, φ x * f x ∂μ = ∫ x, φ x * g x ∂μ) : f = g := by
  have h0 := Lp.ker_toTemperedDistributionCLM_eq_bot (F := ℂ) (μ := μ) (p := 2)
  refine LinearMap.ker_eq_bot.1 h0 ?_
  ext φ
  simpa using h φ

end L2

section Convolution

set_option linter.unusedSectionVars false

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]
  {F : Type*} [NormedAddCommGroup F] [NormedSpace ℂ F]

/-- The reflection `x ↦ f (-x)` of a Schwartz function. -/
noncomputable def reflect (f : 𝓢(E, ℂ)) : 𝓢(E, ℂ) :=
  SchwartzMap.compCLMOfContinuousLinearEquiv ℂ (ContinuousLinearEquiv.neg ℝ) f

@[simp] lemma reflect_apply (f : 𝓢(E, ℂ)) (x : E) : reflect f x = f (-x) := rfl

lemma fourier_fourier (f : 𝓢(E, ℂ)) : 𝓕 (𝓕 f) = reflect f := by
  ext x
  have h : 𝓕⁻ (𝓕 f) (-x) = f (-x) := by rw [fourierInv_fourier_eq]
  rw [reflect_apply, ← h, SchwartzMap.fourierInv_coe, Real.fourierInv_eq_fourier_neg, neg_neg,
    SchwartzMap.fourier_coe]

/-- Convolution of Schwartz functions, as a Schwartz function. -/
noncomputable abbrev conv (f g : 𝓢(E, ℂ)) : 𝓢(E, ℂ) :=
  SchwartzMap.convolution (ContinuousLinearMap.mul ℂ ℂ) f g

lemma conv_reflect_fourier (f φ : 𝓢(E, ℂ)) :
    conv (reflect f) (𝓕 φ) =
      𝓕 (SchwartzMap.smulLeftCLM ℂ (𝓕 f : 𝓢(E, ℂ)) φ) := by
  have h : ∀ u v : 𝓢(E, ℂ), 𝓕 u = 𝓕 v → u = v := fun u v h => by
    simpa using congrArg (fun w : 𝓢(E, ℂ) => (𝓕⁻ w : 𝓢(E, ℂ))) h
  refine h _ _ ?_
  rw [SchwartzMap.fourier_convolution, fourier_fourier, fourier_fourier, ← fourier_fourier f,
    fourier_fourier (𝓕 f)]
  ext x
  simp [SchwartzMap.smulLeftCLM_apply_apply (𝓕 f : 𝓢(E, ℂ)).hasTemperateGrowth]

/-- Entry 127: the **convolution `f * T`** of a Schwartz function and a tempered distribution,
defined by `⟨f * T, φ⟩ = ⟨T, f(-·) * φ⟩`. -/
noncomputable def convTempered (f : 𝓢(E, ℂ)) (T : 𝓢'(E, F)) : 𝓢'(E, F) :=
  PointwiseConvergenceCLM.precomp F
    (SchwartzMap.convolution (ContinuousLinearMap.mul ℂ ℂ) (reflect f)) T

@[simp] lemma convTempered_apply (f : 𝓢(E, ℂ)) (T : 𝓢'(E, F)) (φ : 𝓢(E, ℂ)) :
    convTempered f T φ = T (conv (reflect f) φ) := rfl

/-- Entry 127, **Fourier transform and convolution**: `𝓕 (f * T) = 𝓕 f · 𝓕 T` for `f` a Schwartz
function and `T` a tempered distribution. -/
theorem fourier_convTempered (f : 𝓢(E, ℂ)) (T : 𝓢'(E, F)) :
    𝓕 (convTempered f T) = TemperedDistribution.smulLeftCLM F (𝓕 f : 𝓢(E, ℂ)) (𝓕 T) := by
  ext φ
  rw [TemperedDistribution.fourier_apply, convTempered_apply, conv_reflect_fourier,
    TemperedDistribution.smulLeftCLM_apply_apply, TemperedDistribution.fourier_apply]

/-- The convolution of distributions extends the convolution of functions: if `T` is the
distribution of a Schwartz function `g`, then `f * T` is the distribution of the function
`f ⋆ g`, `(f ⋆ g) x = ∫ f t * g (x - t) dt`. -/
theorem convTempered_coe (f g : 𝓢(E, ℂ)) :
    convTempered f (g : 𝓢'(E, ℂ)) = (conv f g : 𝓢'(E, ℂ)) := by
  have h : ∀ u v : 𝓢'(E, ℂ), 𝓕 u = 𝓕 v → u = v := fun u v h => by
    simpa using congrArg (fun w : 𝓢'(E, ℂ) => (𝓕⁻ w : 𝓢'(E, ℂ))) h
  refine h _ _ ?_
  rw [fourier_convTempered, TemperedDistribution.fourier_toTemperedDistributionCLM_eq,
    TemperedDistribution.fourier_toTemperedDistributionCLM_eq, SchwartzMap.fourier_convolution]
  ext φ
  simp only [TemperedDistribution.smulLeftCLM_apply_apply,
    SchwartzMap.toTemperedDistributionCLM_apply_apply]
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  simp [SchwartzMap.smulLeftCLM_apply_apply (𝓕 f : 𝓢(E, ℂ)).hasTemperateGrowth]
  ring

/-- The convolution of Schwartz functions used above is the usual one. -/
theorem conv_apply (f g : 𝓢(E, ℂ)) (x : E) : conv f g x = ∫ t, f t * g (x - t) := by
  rw [SchwartzMap.convolution_apply]; rfl

end Convolution

end Undergrad.Distributions
