import Mathlib
import Undergrad.Distributions
import Undergrad.DistributionsWeak

/-!
# Operations on distributions extend the operations on functions

Entries 114 and 119 of the undergraduate list.
-/

open MeasureTheory Filter Topology Set TopologicalSpace
open scoped Distributions ContDiff
open LineDeriv

namespace Undergrad.Distributions

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] {Ω : Opens E} {μ : Measure E} [μ.IsAddHaarMeasure]

/-- Entry 114: **the derivative of a distribution extends the classical derivative**: if `f` is of
class `C¹` on the open set `Ω`, then `∂ᵥ T_f = T_{∂ᵥ f}` in `𝓓'(Ω)`. -/
theorem lineDeriv_ofFun {f : E → ℝ} (hf : ContDiffOn ℝ 1 f Ω) (v : E) :
    ∂_{v} (Distribution.ofFun Ω f μ ⊤) =
      Distribution.ofFun Ω (fun x => fderiv ℝ f x v) μ ⊤ := by
  have hΩ := Ω.isOpen
  have hf' : ContinuousOn (fun x => fderiv ℝ f x v) Ω :=
    (hf.continuousOn_fderiv_of_isOpen hΩ (by simp)).clm_apply continuousOn_const
  ext φ
  have hφ : ContDiff ℝ 1 φ := φ.contDiff.of_le (by simp)
  have hφ' : Continuous fun x => fderiv ℝ φ x v :=
    (hφ.continuous_fderiv (by simp)).clm_apply continuous_const
  have hc := φ.hasCompactSupport
  have hs : tsupport φ ⊆ (Ω : Set E) := φ.tsupport_subset
  have hs' : tsupport (fun x => fderiv ℝ φ x v) ⊆ tsupport φ := Weak.tsupport_D φ [v]
  have hc' : HasCompactSupport fun x => fderiv ℝ φ x v :=
    hc.of_isClosed_subset (isClosed_tsupport _) hs'
  rw [Distribution.lineDerivOp_apply_apply, map_neg,
    Distribution.ofFun_apply (hf.continuousOn.locallyIntegrableOn hΩ.measurableSet),
    Distribution.ofFun_apply (hf'.locallyIntegrableOn hΩ.measurableSet)]
  have h := integral_mul_fderiv_eq_neg_fderiv_mul_of_integrable (μ := μ) (f := f) (g := φ) (v := v)
    (Weak.integrable_mul hΩ hf' hφ.continuous hc hs)
    (Weak.integrable_mul hΩ hf.continuousOn hφ' hc' (hs'.trans hs))
    (Weak.integrable_mul hΩ hf.continuousOn hφ.continuous hc hs)
    (fun x hx => (hf.differentiableOn (by simp)).differentiableAt (hΩ.mem_nhds (hs hx)))
    (fun x _ => hφ.differentiable (by simp) x)
  simp only [lineDeriv_testFunction_apply, smul_eq_mul, mul_comm (fderiv ℝ φ _ v)]
  rw [h, neg_neg]
  exact integral_congr_ae (ae_of_all _ fun x => mul_comm _ _)

omit [μ.IsAddHaarMeasure] in
/-- Entry 119: **multiplication of a distribution by a smooth function extends the product of
functions**: `g T_f = T_{g f}` for `g` smooth on `E` and `f` locally integrable on `Ω`. -/
theorem smulLeft_ofFun {g f : E → ℝ} (hg : ContDiff ℝ ∞ g) (hf : LocallyIntegrableOn f Ω μ) :
    Distribution.smulLeftCLM Ω ℝ ⊤ g (Distribution.ofFun Ω f μ ⊤) =
      Distribution.ofFun Ω (fun x => g x * f x) μ ⊤ := by
  have hgf : LocallyIntegrableOn (fun x => g x * f x) Ω μ :=
    hf.continuousOn_mul hg.continuous.continuousOn Ω.isOpen.isLocallyClosed
  ext φ
  rw [Distribution.smulLeftCLM_apply_apply, Distribution.ofFun_apply hf,
    Distribution.ofFun_apply hgf]
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  simp only [TestFunction.smulLeftCLM_apply_apply hg, smul_eq_mul]
  ring

omit [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
/-- Entry 119, the **Leibniz rule**: `∂ᵥ(g T) = (∂ᵥ g) T + g ∂ᵥT` for every distribution `T` on `Ω`
and every smooth `g`. -/
theorem lineDeriv_smulLeft {g : E → ℝ} (hg : ContDiff ℝ ∞ g) (T : 𝓓'(Ω, ℝ)) (v : E) :
    ∂_{v} (Distribution.smulLeftCLM Ω ℝ ⊤ g T) =
      Distribution.smulLeftCLM Ω ℝ ⊤ (fun x => fderiv ℝ g x v) T +
        Distribution.smulLeftCLM Ω ℝ ⊤ g (∂_{v} T) := by
  have hg' : ContDiff ℝ ∞ fun x => fderiv ℝ g x v :=
    (hg.fderiv_right (m := ∞) (by simp)).clm_apply contDiff_const
  ext φ
  rw [add_apply, Distribution.lineDerivOp_apply_apply, Distribution.smulLeftCLM_apply_apply,
    Distribution.smulLeftCLM_apply_apply, Distribution.smulLeftCLM_apply_apply,
    Distribution.lineDerivOp_apply_apply, ← map_add]
  congr 1
  ext x
  have e : ((TestFunction.smulLeftCLM Ω ℝ ⊤ g φ : 𝓓(Ω, ℝ)) : E → ℝ) = fun x => g x * φ x := by
    funext x; rw [TestFunction.smulLeftCLM_apply_apply hg, smul_eq_mul]
  have h := fderiv_fun_mul (hg.differentiable (by simp) x) (φ.contDiff.differentiable (by simp) x)
  rw [TestFunction.smulLeftCLM_apply_apply hg, add_apply, neg_apply, neg_apply,
    TestFunction.smulLeftCLM_apply_apply hg', lineDeriv_testFunction_apply,
    lineDeriv_testFunction_apply, e, h]
  simp
  ring

end Undergrad.Distributions
