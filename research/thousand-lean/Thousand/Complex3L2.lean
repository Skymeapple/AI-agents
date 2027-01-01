import Mathlib.Analysis.Fourier.LpSpace
import Mathlib.Analysis.Distribution.AEEqOfIntegralContDiff
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.Tactic

/-!
# The Hilbert space `L²(ℝ)`: translations, modulations and the Fourier transform

Auxiliary facts: the Fourier transform on `L²(ℝ)` turns translations into modulations, and it agrees with the integral formula for
functions in `L¹ ∩ L²`.
-/

set_option autoImplicit false

open MeasureTheory Set Filter Topology FourierTransform
open scoped ENNReal Real InnerProductSpace SchwartzMap

namespace Thousand.L2Line

/-- The Hilbert space `L²(ℝ)`. -/
noncomputable abbrev H := Lp ℂ 2 (volume : Measure ℝ)

theorem inner_eq (f g : H) : ⟪f, g⟫_ℂ = ∫ x, starRingEnd ℂ (f x) * g x := by
  rw [L2.inner_def]; congr 1; ext x; rw [RCLike.inner_apply, mul_comm]

/-! ### Modulations -/

/-- The character `e^{2πibx}`. -/
noncomputable def ch (b x : ℝ) : ℂ := Complex.exp (2 * π * b * x * Complex.I)

theorem norm_ch (b x : ℝ) : ‖ch b x‖ = 1 := by
  rw [ch, show (2 * π * b * x * Complex.I : ℂ) = ((2 * π * b * x : ℝ) : ℂ) * Complex.I by push_cast; ring, Complex.norm_exp_ofReal_mul_I]

@[fun_prop] theorem continuous_ch (b : ℝ) : Continuous (ch b) := by unfold ch; fun_prop

theorem memLp_mod (b : ℝ) (f : H) : MemLp (fun x => ch b x * f x) 2 volume :=
  (Lp.memLp f).of_le ((continuous_ch b).aestronglyMeasurable.mul (Lp.aestronglyMeasurable f))
    (.of_forall fun x => by rw [norm_mul, norm_ch, one_mul])

/-- The modulation `f ↦ e^{2πibx} f(x)`. -/
noncomputable def mo (b : ℝ) : H →ₗᵢ[ℂ] H where
  toFun f := (memLp_mod b f).toLp
  map_add' f g := by
    rw [← MemLp.toLp_add]
    refine MemLp.toLp_congr _ _ ?_
    filter_upwards [Lp.coeFn_add f g] with x hx
    rw [hx, Pi.add_apply, Pi.add_apply, mul_add]
  map_smul' c f := by
    rw [RingHom.id_apply, ← MemLp.toLp_const_smul]
    refine MemLp.toLp_congr _ _ ?_
    filter_upwards [Lp.coeFn_smul c f] with x hx
    rw [hx, Pi.smul_apply, Pi.smul_apply, smul_eq_mul, smul_eq_mul]; ring
  norm_map' f := by
    change ‖(memLp_mod b f).toLp‖ = ‖f‖
    rw [Lp.norm_toLp, Lp.norm_def]
    congr 1
    refine eLpNorm_congr_norm_ae ((continuous_ch b).aestronglyMeasurable.mul (Lp.aestronglyMeasurable f))
      (Lp.aestronglyMeasurable f) (.of_forall fun x => ?_)
    rw [norm_mul, norm_ch, one_mul]

theorem mo_ae (b : ℝ) (f : H) : mo b f =ᵐ[volume] fun x => ch b x * f x := MemLp.coeFn_toLp (memLp_mod b f)

/-! ### Translations -/

/-- The translation `f ↦ f(· + h)`. -/
noncomputable def tr (h : ℝ) : H →ₗᵢ[ℂ] H :=
  Lp.compMeasurePreservingₗᵢ ℂ (fun x : ℝ => x + h) (measurePreserving_add_right volume h)

theorem tr_ae (h : ℝ) (f : H) : tr h f =ᵐ[volume] fun x => f (x + h) :=
  Lp.coeFn_compMeasurePreserving f (measurePreserving_add_right volume h)

/-! ### The Fourier transform -/

theorem schwartz_ae (φ : 𝓢(ℝ, ℂ)) : (φ.toLp 2 : H) =ᵐ[volume] φ := SchwartzMap.coeFn_toLp φ (by simp) volume

theorem tr_eq_of_ae {h : ℝ} {F G : H} {u v : ℝ → ℂ} (hF : F =ᵐ[volume] u) (hG : G =ᵐ[volume] v) (huv : ∀ x, u (x + h) = v x) :
    tr h F = G := by
  have h1 : (fun x => F (x + h)) =ᵐ[volume] fun x => u (x + h) :=
    (measurePreserving_add_right volume h).quasiMeasurePreserving.ae_eq_comp hF
  refine Lp.ext ?_
  filter_upwards [tr_ae h F, h1, hG] with x a b c
  rw [a, b, c, huv]

theorem tr_schwartz (h : ℝ) (φ : 𝓢(ℝ, ℂ)) : tr h (φ.toLp 2) = (φ.compSubConstCLM ℂ (-h)).toLp 2 :=
  tr_eq_of_ae (schwartz_ae φ) (schwartz_ae _) fun x => by rw [SchwartzMap.compSubConstCLM_apply, sub_neg_eq_add]

theorem fourier_schwartz_tr (h : ℝ) (φ : 𝓢(ℝ, ℂ)) (w : ℝ) : 𝓕 (φ.compSubConstCLM ℂ (-h)) w = ch h w * 𝓕 φ w := by
  rw [SchwartzMap.fourier_coe, SchwartzMap.fourier_coe]
  have := congrFun (VectorFourier.fourierIntegral_comp_add_right Real.fourierChar volume (innerₗ ℝ) φ h) w
  have e1 : (φ.compSubConstCLM ℂ (-h) : ℝ → ℂ) = φ ∘ fun v => v + h := by ext x; simp
  rw [e1]
  refine this.trans ?_
  rw [Circle.smul_def, Real.fourierChar_apply, smul_eq_mul, ch]
  congr 2; simp; ring

/-- The Fourier transform of a translate. -/
theorem fourier_tr (h : ℝ) (f : H) : 𝓕 (tr h f) = mo h (𝓕 f) := by
  refine DenseRange.induction_on (p := fun f : H => 𝓕 (tr h f) = mo h (𝓕 f))
    (SchwartzMap.denseRange_toLpCLM (F := ℂ) (E := ℝ) (p := 2) (μ := volume) ENNReal.ofNat_ne_top) f ?_ fun φ => ?_
  · exact isClosed_eq ((Lp.fourierTransformₗᵢ ℝ ℂ).continuous.comp (tr h).continuous)
      ((mo h).continuous.comp (Lp.fourierTransformₗᵢ ℝ ℂ).continuous)
  · change 𝓕 (tr h (φ.toLp 2)) = mo h (𝓕 (φ.toLp 2 : H))
    rw [tr_schwartz, SchwartzMap.toLp_fourier_eq, SchwartzMap.toLp_fourier_eq]
    refine Lp.ext ?_
    filter_upwards [schwartz_ae (𝓕 (φ.compSubConstCLM ℂ (-h))), mo_ae h ((𝓕 φ).toLp 2), schwartz_ae (𝓕 φ)] with x a b c
    rw [a, b, c, fourier_schwartz_tr]

theorem inner_ae {F G : H} {u v : ℝ → ℂ} (hF : F =ᵐ[volume] u) (hG : G =ᵐ[volume] v) :
    ⟪F, G⟫_ℂ = ∫ x, starRingEnd ℂ (u x) * v x := by
  rw [inner_eq]
  refine integral_congr_ae ?_
  filter_upwards [hF, hG] with x a b
  rw [a, b]

theorem conj_fourierInv {ψ : ℝ → ℂ} (hψ : ∀ x, starRingEnd ℂ (ψ x) = ψ x) (x : ℝ) : starRingEnd ℂ (𝓕⁻ ψ x) = 𝓕 ψ x := by
  rw [Real.fourierInv_eq', Real.fourier_eq', ← integral_conj]
  refine integral_congr_ae (.of_forall fun y => ?_)
  simp only [smul_eq_mul]
  rw [map_mul, hψ, ← Complex.exp_conj]
  congr 2
  simp [Complex.conj_ofNat]

theorem continuous_fourier {f : ℝ → ℂ} (h1 : Integrable f) : Continuous (𝓕 f) :=
  VectorFourier.fourierIntegral_continuous Real.continuous_fourierChar (by simp only [innerₗ_apply_apply]; fun_prop) h1

theorem integral_fourier_mul {f g : ℝ → ℂ} (hf : Integrable f) (hg : Integrable g) :
    ∫ x, 𝓕 f x • g x = ∫ x, f x • 𝓕 g x := by
  simpa using! VectorFourier.integral_bilin_fourierIntegral_eq_flip (ContinuousLinearMap.lsmul ℂ ℂ) (L := innerₗ ℝ)
    Real.continuous_fourierChar continuous_inner hf hg

/-- The symmetry of the Fourier transform, tested against a Schwartz function. -/
theorem inner_fourier_schwartz {f : ℝ → ℂ} {F : H} (hF : F =ᵐ[volume] f) (h1 : Integrable f) (ψ : 𝓢(ℝ, ℂ))
    (hψ : ∀ x, starRingEnd ℂ (ψ x) = ψ x) : ⟪(ψ.toLp 2 : H), 𝓕 F⟫_ℂ = ∫ x, ψ x • 𝓕 f x := by
  have e2 : ⟪(ψ.toLp 2 : H), 𝓕 F⟫_ℂ = ⟪((𝓕⁻ ψ).toLp 2 : H), F⟫_ℂ := by
    rw [← SchwartzMap.toLp_fourierInv_eq]
    conv_rhs => rw [← Lp.inner_fourier_eq, FourierTransform.fourier_fourierInv_eq]
  rw [e2, inner_ae (schwartz_ae _) hF]
  have e4 : ∫ x, 𝓕 (ψ : ℝ → ℂ) x • f x = ∫ x, ψ x • 𝓕 f x :=
    integral_fourier_mul ψ.integrable h1
  have e5 (x : ℝ) : starRingEnd ℂ ((𝓕⁻ ψ : 𝓢(ℝ, ℂ)) x) = 𝓕 (ψ : ℝ → ℂ) x := by
    rw [SchwartzMap.fourierInv_coe]; exact conj_fourierInv hψ x
  rw [← e4]
  exact integral_congr_ae (.of_forall fun x => congrArg (· * f x) (e5 x))

/-- For a function in `L¹ ∩ L²` the Fourier transform of `L²` is given by the integral. -/
theorem fourier_ae {f : ℝ → ℂ} {F : H} (hF : F =ᵐ[volume] f) (h1 : Integrable f) : (𝓕 F : H) =ᵐ[volume] 𝓕 f := by
  have hl : LocallyIntegrable (𝓕 F : H) := (Lp.memLp _).locallyIntegrable (by norm_num)
  refine ae_eq_of_integral_contDiff_smul_eq hl (continuous_fourier h1).locallyIntegrable fun g hg hgc => ?_
  let ψ : 𝓢(ℝ, ℂ) := (hgc.comp_left (g := fun t : ℝ => (t : ℂ)) Complex.ofReal_zero).toSchwartzMap
    (Complex.ofRealCLM.contDiff.comp hg)
  have hψ (x : ℝ) : ψ x = (g x : ℂ) := rfl
  have h3 := inner_fourier_schwartz hF h1 ψ fun x => by rw [hψ, Complex.conj_ofReal]
  rw [inner_ae (schwartz_ae ψ) (Filter.EventuallyEq.refl _ _)] at h3
  simp only [hψ, Complex.conj_ofReal] at h3
  simpa only [Complex.real_smul, smul_eq_mul] using h3

theorem integral_fourierInv_mul {f g : ℝ → ℂ} (hf : Integrable f) (hg : Integrable g) :
    ∫ x, 𝓕⁻ f x • g x = ∫ x, f x • 𝓕⁻ g x := by
  have h1 (u : ℝ → ℂ) (x : ℝ) : 𝓕⁻ u x = 𝓕 u (-x) := by
    rw [Real.fourierInv_eq', Real.fourier_eq']; simp
  have hf' : Integrable fun x => f (-x) := hf.comp_neg
  have h2 := integral_fourier_mul hf' hg
  have h3 (x : ℝ) : 𝓕 (fun x => f (-x)) x = 𝓕⁻ f x := by
    rw [Real.fourierInv_eq', Real.fourier_eq', ← integral_neg_eq_self]; simp
  simp only [h3] at h2
  rw [h2, ← integral_neg_eq_self]
  simp only [neg_neg, h1]

theorem conj_fourier {ψ : ℝ → ℂ} (hψ : ∀ x, starRingEnd ℂ (ψ x) = ψ x) (x : ℝ) : starRingEnd ℂ (𝓕 ψ x) = 𝓕⁻ ψ x := by
  rw [← conj_fourierInv hψ, Complex.conj_conj]

theorem continuous_fourierInv {f : ℝ → ℂ} (h1 : Integrable f) : Continuous (𝓕⁻ f) := by
  have h : 𝓕⁻ f = fun x => 𝓕 f (-x) := by ext x; rw [Real.fourierInv_eq', Real.fourier_eq']; simp
  rw [h]; exact (continuous_fourier h1).comp continuous_neg

theorem inner_fourierInv_schwartz {f : ℝ → ℂ} {F : H} (hF : F =ᵐ[volume] f) (h1 : Integrable f) (ψ : 𝓢(ℝ, ℂ))
    (hψ : ∀ x, starRingEnd ℂ (ψ x) = ψ x) : ⟪(ψ.toLp 2 : H), 𝓕⁻ F⟫_ℂ = ∫ x, ψ x • 𝓕⁻ f x := by
  have e2 : ⟪(ψ.toLp 2 : H), 𝓕⁻ F⟫_ℂ = ⟪((𝓕 ψ).toLp 2 : H), F⟫_ℂ := by
    rw [← SchwartzMap.toLp_fourier_eq]
    conv_lhs => rw [← Lp.inner_fourier_eq, FourierTransform.fourier_fourierInv_eq]
  rw [e2, inner_ae (schwartz_ae _) hF]
  have e5 (x : ℝ) : starRingEnd ℂ ((𝓕 ψ : 𝓢(ℝ, ℂ)) x) = 𝓕⁻ (ψ : ℝ → ℂ) x := by
    rw [SchwartzMap.fourier_coe]; exact conj_fourier hψ x
  rw [← integral_fourierInv_mul ψ.integrable h1]
  exact integral_congr_ae (.of_forall fun x => congrArg (· * f x) (e5 x))

/-- For a function in `L¹ ∩ L²` the inverse Fourier transform of `L²` is given by the integral. -/
theorem fourierInv_ae {f : ℝ → ℂ} {F : H} (hF : F =ᵐ[volume] f) (h1 : Integrable f) : (𝓕⁻ F : H) =ᵐ[volume] 𝓕⁻ f := by
  have hl : LocallyIntegrable (𝓕⁻ F : H) := (Lp.memLp _).locallyIntegrable (by norm_num)
  refine ae_eq_of_integral_contDiff_smul_eq hl (continuous_fourierInv h1).locallyIntegrable fun g hg hgc => ?_
  let ψ : 𝓢(ℝ, ℂ) := (hgc.comp_left (g := fun t : ℝ => (t : ℂ)) Complex.ofReal_zero).toSchwartzMap
    (Complex.ofRealCLM.contDiff.comp hg)
  have hψ (x : ℝ) : ψ x = (g x : ℂ) := rfl
  have h3 := inner_fourierInv_schwartz hF h1 ψ fun x => by rw [hψ, Complex.conj_ofReal]
  rw [inner_ae (schwartz_ae ψ) (Filter.EventuallyEq.refl _ _)] at h3
  simp only [hψ, Complex.conj_ofReal] at h3
  simpa only [Complex.real_smul, smul_eq_mul] using h3

end Thousand.L2Line
