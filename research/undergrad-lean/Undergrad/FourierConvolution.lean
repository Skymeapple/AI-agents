import Mathlib

/-!
# Convolution of periodic functions

Entry 97 of the undergraduate list.
-/

open MeasureTheory Set
open AddCircle (haarAddCircle toCircle_add integral_haarAddCircle)
open scoped Convolution ComplexConjugate

namespace Undergrad.Fourier

variable {T : ℝ} [hT : Fact (0 < T)]

/-- Entry 97: the **convolution of two periodic functions**, seen as functions on the circle
`ℝ / Tℤ`: `(f * g)(x) = ∫ f(t) g(x - t) dt` for the normalised Haar measure, that is,
`(f * g)(x) = T⁻¹ ∫₀ᵀ f(t) g(x - t) dt`. It is Mathlib's convolution of functions on a group. -/
noncomputable def circleConv (f g : AddCircle T → ℂ) : AddCircle T → ℂ :=
  f ⋆[ContinuousLinearMap.mul ℂ ℂ, haarAddCircle] g

lemma circleConv_apply (f g : AddCircle T → ℂ) (x : AddCircle T) :
    circleConv f g x = ∫ t, f t * g (x - t) ∂haarAddCircle := rfl

/-- Entry 97: `(f * g)(x) = T⁻¹ ∫_a^{a+T} f(t) g(x - t) dt`, for every `a`. -/
theorem circleConv_eq_intervalIntegral (f g : AddCircle T → ℂ) (a x : ℝ) :
    circleConv f g x = (T : ℂ)⁻¹ * ∫ t in a..a + T, f t * g ((x - t : ℝ) : AddCircle T) := by
  rw [circleConv_apply, integral_haarAddCircle,
    ← AddCircle.intervalIntegral_preimage T a (fun t => f t * g (x - t))]
  rw [Complex.real_smul, Complex.ofReal_inv]
  rfl

/-- Entry 97: convolution of periodic functions is commutative. -/
theorem circleConv_comm (f g : AddCircle T → ℂ) : circleConv f g = circleConv g f := by
  refine (convolution_symm _ ?_).symm
  ext; simp

/-- Entry 97: the convolution of two integrable periodic functions exists at almost every point and
is integrable. -/
theorem integrable_circleConv {f g : AddCircle T → ℂ} (hf : Integrable f haarAddCircle)
    (hg : Integrable g haarAddCircle) :
    (∀ᵐ x ∂haarAddCircle, Integrable (fun t => f t * g (x - t)) haarAddCircle) ∧
      Integrable (circleConv f g) haarAddCircle :=
  ⟨hf.ae_convolution_exists (ContinuousLinearMap.mul ℂ ℂ) hg, hf.integrable_convolution _ hg⟩

/-- Entry 97: the convolution of an integrable function with a continuous function is continuous. -/
theorem continuous_circleConv {f g : AddCircle T → ℂ} (hf : Integrable f haarAddCircle)
    (hg : Continuous g) : Continuous (circleConv f g) := by
  refine BddAbove.continuous_convolution_right_of_integrable _ ?_ hf hg
  exact (isCompact_range (by fun_prop : Continuous fun x => ‖g x‖)).bddAbove

/-- Entry 97, **convolution theorem for periodic functions**: for integrable `f, g`, the Fourier
coefficients satisfy `cₙ(f * g) = cₙ(f) cₙ(g)`. -/
theorem fourierCoeff_circleConv {f g : AddCircle T → ℂ} (hf : Integrable f haarAddCircle)
    (hg : Integrable g haarAddCircle) (n : ℤ) :
    AddCircle.fourierCoeff (circleConv f g) n = AddCircle.fourierCoeff f n * AddCircle.fourierCoeff g n := by
  have h1 := integral_convolution (ContinuousLinearMap.mul ℂ ℂ) (hf.fourier_smul (-n))
    (hg.fourier_smul (-n))
  rw [ContinuousLinearMap.mul_apply'] at h1
  rw [AddCircle.fourierCoeff, AddCircle.fourierCoeff, AddCircle.fourierCoeff, ← h1]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  simp only [convolution_def, circleConv_apply, smul_eq_mul, ContinuousLinearMap.mul_apply']
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun t => ?_)
  have : AddCircle.fourier (-n) x = AddCircle.fourier (-n) t * AddCircle.fourier (-n) (x - t) := by
    rw [AddCircle.fourier_apply, AddCircle.fourier_apply, AddCircle.fourier_apply, ← Circle.coe_mul,
      ← toCircle_add, ← zsmul_add, add_sub_cancel]
  simp only [this]
  ring

/-- Entry 97: convolution with a character gives the corresponding term of the Fourier series. -/
theorem circleConv_fourier (f : AddCircle T → ℂ) (n : ℤ) (x : AddCircle T) :
    circleConv f (AddCircle.fourier n) x = AddCircle.fourierCoeff f n * AddCircle.fourier n x := by
  rw [circleConv_apply, AddCircle.fourierCoeff, ← integral_mul_const]
  refine integral_congr_ae (Filter.Eventually.of_forall fun t => ?_)
  have : AddCircle.fourier n (x - t) = AddCircle.fourier (-n) t * AddCircle.fourier n x := by
    rw [AddCircle.fourier_apply, AddCircle.fourier_apply, AddCircle.fourier_apply, ← Circle.coe_mul, ← toCircle_add,
      neg_zsmul, zsmul_sub, neg_add_eq_sub]
  simp only [this, smul_eq_mul]
  ring

end Undergrad.Fourier
