import Mathlib
import Undergrad.DistributionsTempered

/-!
# Linear differential equations with constant coefficients, by Fourier transform and convolution

Entry 128 of the undergraduate list.
-/

open MeasureTheory Filter Topology Set SchwartzMap FourierTransform Polynomial
open LineDeriv
open scoped ENNReal NNReal ContDiff

namespace Undergrad.Distributions

/-- The symbol `ξ ↦ P(2πiξ)` of the differential operator `P(d/dx)`. -/
noncomputable def symbol (P : ℂ[X]) (ξ : ℝ) : ℂ := P.eval (2 * Real.pi * Complex.I * ξ)

/-- The derivative as an endomorphism of `𝓢'(ℝ)`. -/
noncomputable def derivEnd : Module.End ℂ 𝓢'(ℝ, ℂ) :=
  (lineDerivOpCLM ℂ 𝓢'(ℝ, ℂ) (1 : ℝ)).toLinearMap

lemma derivEnd_apply (u : 𝓢'(ℝ, ℂ)) : derivEnd u = ∂_{(1 : ℝ)} u := rfl

/-- The constant coefficient operator `P(d/dx) = ∑ aₖ (d/dx)ᵏ` on tempered distributions. -/
noncomputable def diffOp (P : ℂ[X]) : Module.End ℂ 𝓢'(ℝ, ℂ) := aeval derivEnd P

/-- `P(d/dx) u = ∑ₖ aₖ u⁽ᵏ⁾`, where `u⁽ᵏ⁾` is the `k`-th distributional derivative. -/
lemma diffOp_apply (P : ℂ[X]) (u : 𝓢'(ℝ, ℂ)) :
    diffOp P u = P.sum fun k a => a • (fun v : 𝓢'(ℝ, ℂ) => ∂_{(1 : ℝ)} v)^[k] u := by
  rw [diffOp, aeval_eq_sum_range, LinearMap.sum_apply, Polynomial.sum_over_range]
  · refine Finset.sum_congr rfl fun k _ => ?_
    rw [LinearMap.smul_apply, pow_apply_eq_iterate]; rfl
  · intro n
    ext φ
    exact zero_mul _

lemma hasTemperateGrowth_linear : (fun ξ : ℝ => (2 * Real.pi * Complex.I * ξ : ℂ)).HasTemperateGrowth := by
  fun_prop

lemma hasTemperateGrowth_symbol (P : ℂ[X]) : (symbol P).HasTemperateGrowth := by
  induction P using Polynomial.induction_on' with
  | add p q hp hq =>
    have : symbol (p + q) = symbol p + symbol q := by ext; simp [symbol]
    rw [this]; exact hp.add hq
  | monomial n a =>
    have : symbol (monomial n a) = fun ξ : ℝ => a * (2 * Real.pi * Complex.I * ξ : ℂ) ^ n := by
      ext; simp [symbol]
    rw [this]; fun_prop

lemma hasTemperateGrowth_inv_linear {a : ℂ} (ha : a.re ≠ 0) :
    (fun ξ : ℝ => (2 * Real.pi * Complex.I * ξ - a : ℂ)⁻¹).HasTemperateGrowth := by
  have h1 : (fun ξ : ℝ => (2 * Real.pi * Complex.I * ξ - a : ℂ)⁻¹) = fun ξ : ℝ =>
      (-(2 * Real.pi * Complex.I * ξ : ℂ) - (starRingEnd ℂ) a) *
        (((a.re ^ 2)⁻¹ * (1 + ‖(2 * Real.pi * ξ - a.im) * a.re⁻¹‖ ^ 2) ^ (-1 : ℝ) : ℝ) : ℂ) := by
    ext ξ
    have h2 : (2 * Real.pi * Complex.I * ξ - a : ℂ) ≠ 0 := by
      intro h
      have := congrArg Complex.re h
      simp at this
      exact ha this
    have h3 : (0 : ℝ) < a.re ^ 2 + (2 * Real.pi * ξ - a.im) ^ 2 := by positivity
    rw [Real.rpow_neg_one, Real.norm_eq_abs, sq_abs, ← mul_inv,
      show a.re ^ 2 * (1 + ((2 * Real.pi * ξ - a.im) * a.re⁻¹) ^ 2) =
        a.re ^ 2 + (2 * Real.pi * ξ - a.im) ^ 2 by field_simp, inv_eq_iff_eq_inv, mul_inv,
      eq_comm, Complex.ofReal_inv, inv_inv, inv_mul_eq_iff_eq_mul₀]
    · apply Complex.ext <;> simp [pow_two] <;> ring
    · intro h
      have := congrArg Complex.re h
      simp at this
      exact ha this
  rw [h1]
  have h4 : (fun ξ : ℝ => (1 + ‖(2 * Real.pi * ξ - a.im) * a.re⁻¹‖ ^ 2) ^ (-1 : ℝ)).HasTemperateGrowth :=
    (Function.hasTemperateGrowth_one_add_norm_sq_rpow (H := ℝ) (-1)).comp
      (f := fun ξ : ℝ => (2 * Real.pi * ξ - a.im) * a.re⁻¹) (by fun_prop)
  have h5 : (fun ξ : ℝ => (((a.re ^ 2)⁻¹ * (1 + ‖(2 * Real.pi * ξ - a.im) * a.re⁻¹‖ ^ 2) ^
      (-1 : ℝ) : ℝ) : ℂ)).HasTemperateGrowth :=
    Complex.hasTemperateGrowth_ofReal.comp
      ((Function.HasTemperateGrowth.const ((a.re ^ 2)⁻¹)).mul h4)
  exact Function.HasTemperateGrowth.mul (by fun_prop) h5

/-- If `P` has no root on the imaginary axis, the inverse of its symbol has temperate growth. -/
lemma hasTemperateGrowth_inv_symbol {P : ℂ[X]} (hP : ∀ ξ : ℝ, symbol P ξ ≠ 0) :
    (fun ξ => (symbol P ξ)⁻¹).HasTemperateGrowth := by
  induction hn : P.natDegree using Nat.strong_induction_on generalizing P with
  | _ n ih =>
    by_cases hd : P.degree = 0
    · obtain ⟨c, hc⟩ : ∃ c, P = C c := ⟨_, eq_C_of_degree_eq_zero hd⟩
      have : (fun ξ => (symbol P ξ)⁻¹) = fun _ => c⁻¹ := by ext; simp [symbol, hc]
      rw [this]; exact .const _
    · obtain ⟨a, ha⟩ := IsAlgClosed.exists_root P hd
      obtain ⟨Q, hQ⟩ := dvd_iff_isRoot.2 ha
      have hs : ∀ ξ : ℝ, symbol P ξ = (2 * Real.pi * Complex.I * ξ - a) * symbol Q ξ := fun ξ => by
        simp [symbol, hQ]
      have hQ0 : ∀ ξ : ℝ, symbol Q ξ ≠ 0 := fun ξ h => hP ξ (by rw [hs, h, mul_zero])
      have hre : a.re ≠ 0 := by
        intro h
        refine hP (a.im / (2 * Real.pi)) ?_
        rw [hs]
        have h0 : (2 * Real.pi * Complex.I * ((a.im / (2 * Real.pi) : ℝ) : ℂ) - a : ℂ) = 0 := by
          have hpi : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
          have : a = a.im * Complex.I := by apply Complex.ext <;> simp [h]
          rw [this]; push_cast; simp; field_simp; ring
        rw [h0, zero_mul]
      have hQne : Q ≠ 0 := by rintro rfl; exact hQ0 0 (by simp [symbol])
      have hdeg : Q.natDegree < n := by
        rw [← hn, hQ, natDegree_mul (X_sub_C_ne_zero a) hQne, natDegree_X_sub_C]; omega
      have := (hasTemperateGrowth_inv_linear hre).mul (ih _ hdeg hQ0 rfl)
      convert this using 2 with ξ
      rw [hs, mul_inv]; rfl

lemma fourier_derivEnd (u : 𝓢'(ℝ, ℂ)) :
    𝓕 (derivEnd u) = TemperedDistribution.smulLeftCLM ℂ
      (fun ξ : ℝ => (2 * Real.pi * Complex.I * ξ : ℂ)) (𝓕 u) := by
  rw [derivEnd_apply, TemperedDistribution.fourier_lineDerivOp_eq]
  have h1 : (fun ξ : ℝ => ((inner ℝ ξ (1 : ℝ) : ℝ) : ℂ)).HasTemperateGrowth := by fun_prop
  have h2 : (fun ξ : ℝ => (2 * Real.pi * Complex.I * ξ : ℂ)) =
      (2 * Real.pi * Complex.I : ℂ) • fun ξ : ℝ => ((inner ℝ ξ (1 : ℝ) : ℝ) : ℂ) := by
    ext ξ; simp
  rw [h2, TemperedDistribution.smulLeftCLM_smul h1]
  rfl

/-- The Fourier transform turns `P(d/dx)` into multiplication by `P(2πiξ)`. -/
theorem fourier_diffOp (P : ℂ[X]) (u : 𝓢'(ℝ, ℂ)) :
    𝓕 (diffOp P u) = TemperedDistribution.smulLeftCLM ℂ (symbol P) (𝓕 u) := by
  induction P using Polynomial.induction_on generalizing u with
  | C a =>
    have h1 : diffOp (C a) u = a • u := by simp [diffOp]
    have h2 : symbol (C a) = fun _ => a := by ext; simp [symbol]
    rw [h1, h2, TemperedDistribution.smulLeftCLM_const, FourierTransform.fourier_smul]
  | add p q hp hq =>
    have h1 : diffOp (p + q) u = diffOp p u + diffOp q u := by simp [diffOp]
    have h2 : symbol (p + q) = symbol p + symbol q := by ext; simp [symbol]
    rw [h1, h2, TemperedDistribution.smulLeftCLM_add (hasTemperateGrowth_symbol p)
      (hasTemperateGrowth_symbol q), FourierTransform.fourier_add, hp, hq]
    rfl
  | monomial n a ih =>
    have h1 : diffOp (C a * X ^ (n + 1)) u = diffOp (C a * X ^ n) (derivEnd u) := by
      rw [pow_succ, ← mul_assoc, diffOp, map_mul, aeval_X]; rfl
    have h2 : symbol (C a * X ^ (n + 1)) =
        (fun ξ : ℝ => (2 * Real.pi * Complex.I * ξ : ℂ)) * symbol (C a * X ^ n) := by
      ext ξ; simp [symbol]; ring
    rw [h1, ih, fourier_derivEnd, TemperedDistribution.smulLeftCLM_smulLeftCLM_apply
      hasTemperateGrowth_linear (hasTemperateGrowth_symbol _), h2]

lemma fourier_injective {u v : 𝓢'(ℝ, ℂ)} (h : 𝓕 u = 𝓕 v) : u = v := by
  simpa using congrArg (fun w : 𝓢'(ℝ, ℂ) => (𝓕⁻ w : 𝓢'(ℝ, ℂ))) h

/-- Entry 128: the Fourier transform of a tempered solution of `P(d/dx) u = f` is
`𝓕 f / P(2πiξ)`. -/
theorem fourier_solution {P : ℂ[X]} (hP : ∀ ξ : ℝ, symbol P ξ ≠ 0) {f u : 𝓢'(ℝ, ℂ)}
    (hu : diffOp P u = f) :
    𝓕 u = TemperedDistribution.smulLeftCLM ℂ (fun ξ => (symbol P ξ)⁻¹) (𝓕 f) := by
  have h : symbol P * (fun ξ => (symbol P ξ)⁻¹) = fun _ => 1 := by
    ext ξ; exact mul_inv_cancel₀ (hP ξ)
  rw [← hu, fourier_diffOp, TemperedDistribution.smulLeftCLM_smulLeftCLM_apply
    (hasTemperateGrowth_symbol P) (hasTemperateGrowth_inv_symbol hP), h,
    TemperedDistribution.smulLeftCLM_const, one_smul]

/-- Entry 128, **solving a linear differential equation by Fourier transform**. Let
`P(d/dx) = ∑ aₖ (d/dx)ᵏ` have constant complex coefficients, such that `P` has no root on the
imaginary axis. Then for every tempered distribution `f` the equation `P(d/dx) u = f` has exactly
one tempered solution `u`. By `fourier_solution`, `𝓕 u = 𝓕 f / P(2πiξ)`. -/
theorem existsUnique_diffOp_eq {P : ℂ[X]} (hP : ∀ ξ : ℝ, symbol P ξ ≠ 0) (f : 𝓢'(ℝ, ℂ)) :
    ∃! u : 𝓢'(ℝ, ℂ), diffOp P u = f := by
  have h : (fun ξ => (symbol P ξ)⁻¹) * symbol P = fun _ => 1 := by
    ext ξ; exact inv_mul_cancel₀ (hP ξ)
  refine ⟨𝓕⁻ (TemperedDistribution.smulLeftCLM ℂ (fun ξ => (symbol P ξ)⁻¹) (𝓕 f)), ?_,
    fun v hv => ?_⟩
  · refine fourier_injective ?_
    rw [fourier_diffOp, fourier_fourierInv_eq, TemperedDistribution.smulLeftCLM_smulLeftCLM_apply
      (hasTemperateGrowth_inv_symbol hP) (hasTemperateGrowth_symbol P), h,
      TemperedDistribution.smulLeftCLM_const, one_smul]
  · rw [← fourier_solution hP hv, fourierInv_fourier_eq]

/-- Entry 128, **solution by convolution**: if `G` is a fundamental solution, `P(d/dx) G = δ₀`,
then for every Schwartz function `f` the convolution `u = f * G` solves `P(d/dx) u = f`. When `P`
has no root on the imaginary axis, `G` exists and is unique by `existsUnique_diffOp_eq`. -/
theorem diffOp_conv_fundamental {P : ℂ[X]} {G : 𝓢'(ℝ, ℂ)}
    (hG : diffOp P G = TemperedDistribution.delta 0) (f : 𝓢(ℝ, ℂ)) :
    diffOp P (convTempered f G) = (f : 𝓢'(ℝ, ℂ)) := by
  refine fourier_injective ?_
  rw [fourier_diffOp, fourier_convTempered, TemperedDistribution.smulLeftCLM_smulLeftCLM_apply
    (𝓕 f : 𝓢(ℝ, ℂ)).hasTemperateGrowth (hasTemperateGrowth_symbol P), mul_comm,
    ← TemperedDistribution.smulLeftCLM_smulLeftCLM_apply (hasTemperateGrowth_symbol P)
    (𝓕 f : 𝓢(ℝ, ℂ)).hasTemperateGrowth, ← fourier_diffOp, hG,
    TemperedDistribution.fourier_delta_zero, TemperedDistribution.fourier_toTemperedDistributionCLM_eq]
  ext φ
  simp [SchwartzMap.smulLeftCLM_apply_apply (𝓕 f : 𝓢(ℝ, ℂ)).hasTemperateGrowth, mul_comm]

end Undergrad.Distributions
