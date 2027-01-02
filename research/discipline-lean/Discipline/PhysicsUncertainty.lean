import Mathlib

/-! # Uncertainty relations of Robertson and Heisenberg -/

namespace Discipline.Uncertainty

open MeasureTheory SchwartzMap
open scoped InnerProductSpace ComplexConjugate

section Robertson

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

/-- Expectation of the (possibly unbounded) operator `A` in the state `ψ` of its domain. -/
noncomputable def expect (A : H →ₗ.[ℂ] H) (ψ : A.domain) : ℂ := ⟪(ψ : H), A ψ⟫_ℂ

/-- Standard deviation `‖A ψ - ⟨A⟩ ψ‖` of the operator `A` in the unit state `ψ`. -/
noncomputable def sd (A : H →ₗ.[ℂ] H) (ψ : A.domain) : ℝ := ‖A ψ - expect A ψ • (ψ : H)‖

/-- Entry 10, **Robertson's inequality**: let `A`, `B` be symmetric operators, possibly unbounded, and
let `ψ` be a unit vector such that `A B ψ` and `B A ψ` are defined. Then
`σ_A σ_B ≥ ½ |⟨ψ, (A B - B A) ψ⟩|`. -/
theorem robertson {A B : H →ₗ.[ℂ] H} (hA : A.IsFormalAdjoint A) (hB : B.IsFormalAdjoint B) {ψ : H}
    (h1 : ‖ψ‖ = 1) (hψA : ψ ∈ A.domain) (hψB : ψ ∈ B.domain) (hAB : B ⟨ψ, hψB⟩ ∈ A.domain)
    (hBA : A ⟨ψ, hψA⟩ ∈ B.domain) :
    1 / 2 * ‖⟪ψ, A ⟨B ⟨ψ, hψB⟩, hAB⟩ - B ⟨A ⟨ψ, hψA⟩, hBA⟩⟫_ℂ‖ ≤ sd A ⟨ψ, hψA⟩ * sd B ⟨ψ, hψB⟩ := by
  set a := A ⟨ψ, hψA⟩ with ha
  set b := B ⟨ψ, hψB⟩ with hb
  have e1 : ⟪ψ, A ⟨b, hAB⟩⟫_ℂ = ⟪a, b⟫_ℂ := (hA ⟨ψ, hψA⟩ ⟨b, hAB⟩).symm
  have e2 : ⟪ψ, B ⟨a, hBA⟩⟫_ℂ = ⟪b, a⟫_ℂ := (hB ⟨ψ, hψB⟩ ⟨a, hBA⟩).symm
  have hα : ⟪a, ψ⟫_ℂ = ⟪ψ, a⟫_ℂ := hA ⟨ψ, hψA⟩ ⟨ψ, hψA⟩
  have hβ : ⟪b, ψ⟫_ℂ = ⟪ψ, b⟫_ℂ := hB ⟨ψ, hψB⟩ ⟨ψ, hψB⟩
  have hαc : conj ⟪ψ, a⟫_ℂ = ⟪ψ, a⟫_ℂ := by rw [inner_conj_symm, hα]
  have hβc : conj ⟪ψ, b⟫_ℂ = ⟪ψ, b⟫_ℂ := by rw [inner_conj_symm, hβ]
  have hψψ : ⟪ψ, ψ⟫_ℂ = 1 := by rw [inner_self_eq_norm_sq_to_K, h1]; simp
  set a' := a - ⟪ψ, a⟫_ℂ • ψ with ha'
  set b' := b - ⟪ψ, b⟫_ℂ • ψ with hb'
  have key : ⟪ψ, A ⟨b, hAB⟩ - B ⟨a, hBA⟩⟫_ℂ = ⟪a', b'⟫_ℂ - ⟪b', a'⟫_ℂ := by
    rw [inner_sub_right, e1, e2, ha', hb']
    simp only [inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, hα, hβ, hαc, hβc, hψψ]
    ring
  rw [key]
  have h2 := norm_inner_le_norm (𝕜 := ℂ) a' b'
  have h3 := norm_inner_le_norm (𝕜 := ℂ) b' a'
  have h4 := norm_sub_le ⟪a', b'⟫_ℂ ⟪b', a'⟫_ℂ
  change _ ≤ ‖a'‖ * ‖b'‖
  linarith

end Robertson

section Heisenberg

/-- Mean position of the wave function `ψ` (for `∫ |ψ|² = 1`). -/
noncomputable def meanX (ψ : 𝓢(ℝ, ℂ)) : ℝ := ∫ x, x * ‖ψ x‖ ^ 2

/-- The momentum operator `-i ħ d/dx`. -/
noncomputable def momentum (ħ : ℝ) (ψ : 𝓢(ℝ, ℂ)) (x : ℝ) : ℂ := -Complex.I * ħ * deriv ψ x

/-- Mean momentum of the wave function `ψ` (the real part of `∫ ψ̄ P ψ`, which is a real number
by `meanP_eq`). -/
noncomputable def meanP (ħ : ℝ) (ψ : 𝓢(ℝ, ℂ)) : ℝ := (∫ x, conj (ψ x) * momentum ħ ψ x).re

/-- Spread of the position about `x₀`. -/
noncomputable def spreadX (ψ : 𝓢(ℝ, ℂ)) (x₀ : ℝ) : ℝ := √(∫ x, (x - x₀) ^ 2 * ‖ψ x‖ ^ 2)

/-- Spread of the momentum about `p₀`. -/
noncomputable def spreadP (ħ : ℝ) (ψ : 𝓢(ℝ, ℂ)) (p₀ : ℝ) : ℝ :=
  √(∫ x, ‖momentum ħ ψ x - p₀ * ψ x‖ ^ 2)

/-- Cauchy-Schwarz inequality for the norms of square integrable functions. -/
theorem integral_norm_mul_le {f g : ℝ → ℂ} (hf : MemLp f 2) (hg : MemLp g 2) :
    ∫ x, ‖f x‖ * ‖g x‖ ≤ √(∫ x, ‖f x‖ ^ 2) * √(∫ x, ‖g x‖ ^ 2) := by
  have h := integral_mul_norm_le_Lp_mul_Lq (μ := (volume : Measure ℝ)) (f := f) (g := g)
    Real.HolderConjugate.two_two (by simpa using hf) (by simpa using hg)
  simpa [Real.sqrt_eq_rpow] using h

theorem coe_deriv (ψ : 𝓢(ℝ, ℂ)) : ⇑(derivCLM ℝ ℂ ψ) = fun x => deriv ψ x := funext fun _ => rfl

/-- The expectation of the momentum is a real number. -/
theorem meanP_eq (ħ : ℝ) (ψ : 𝓢(ℝ, ℂ)) :
    ((meanP ħ ψ : ℝ) : ℂ) = ∫ x, conj (ψ x) * momentum ħ ψ x := by
  have hψ : MemLp ψ 2 := ψ.memLp 2 (by norm_num)
  have hψ' : MemLp (fun x => deriv ψ x) 2 := by
    rw [← coe_deriv]; exact (derivCLM ℝ ℂ ψ).memLp 2 (by norm_num)
  have hi : Integrable fun x => conj (ψ x) * momentum ħ ψ x :=
    hψ.star.integrable_mul (hψ'.const_mul (-Complex.I * ħ))
  refine Complex.ext rfl ?_
  rw [Complex.ofReal_im]
  have h1 : ∀ x, HasDerivAt (fun x => ‖ψ x‖ ^ 2) (2 * ⟪ψ x, deriv ψ x⟫_ℝ) x := fun x =>
    (ψ.hasDerivAt x).norm_sq
  have him : ∀ x, (conj (ψ x) * momentum ħ ψ x).im = -ħ / 2 * (2 * ⟪ψ x, deriv ψ x⟫_ℝ) := fun x => by
    simp [momentum, Complex.inner]; ring
  have h2 : ∫ x, (conj (ψ x) * momentum ħ ψ x).im = 0 := by
    have h3 := hi.im
    simp only [him, integral_const_mul]
    rcases eq_or_ne ħ 0 with rfl | hħ
    · simp
    have h4 : Integrable fun x => 2 * ⟪ψ x, deriv ψ x⟫_ℝ := by
      have := h3.const_mul (-2 / ħ)
      refine this.congr (.of_forall fun x => ?_)
      change -2 / ħ * (conj (ψ x) * momentum ħ ψ x).im = _
      rw [him]; field_simp
    rw [← integral_const_mul 2, integral_eq_zero_of_hasDerivAt_of_integrable h1 h4 (hψ.integrable_norm_pow (by norm_num)),
      mul_zero]
  have h5 := integral_im hi
  exact (h2.symm.trans h5)

/-- Entry 10, Heisenberg's inequality with arbitrary centres `x₀` and `p₀` and without normalisation. -/
theorem heisenberg_general {ħ : ℝ} (hħ : 0 < ħ) (ψ : 𝓢(ℝ, ℂ)) (x₀ p₀ : ℝ) :
    ħ / 2 * ∫ x, ‖ψ x‖ ^ 2 ≤ spreadX ψ x₀ * spreadP ħ ψ p₀ := by
  -- `a = (x - x₀) ψ`, `c = ψ' - (i p₀ / ħ) ψ`
  set a : ℝ → ℂ := fun x => ((x - x₀ : ℝ) : ℂ) * ψ x with ha
  set c : ℝ → ℂ := fun x => deriv ψ x - (Complex.I * p₀ / ħ) * ψ x with hc
  have hψ : MemLp ψ 2 := ψ.memLp 2 (by norm_num)
  have hψ' : MemLp (fun x => deriv ψ x) 2 := by
    rw [← coe_deriv]; exact (derivCLM ℝ ℂ ψ).memLp 2 (by norm_num)
  have ham : MemLp a 2 := by
    have hg : (fun x : ℝ => x - x₀).HasTemperateGrowth := by fun_prop
    have := (smulLeftCLM ℂ (fun x : ℝ => x - x₀) ψ).memLp 2 (by norm_num)
    rw [smulLeftCLM_apply hg] at this
    simpa [ha] using this
  have hcm : MemLp c 2 := hψ'.sub (hψ.const_mul _)
  have hreal : ∀ z w : ℂ, ⟪z, w - (Complex.I * p₀ / ħ) * z⟫_ℝ = ⟪z, w⟫_ℝ := fun z w => by
    have : Complex.I * p₀ / ħ = Complex.I * ((p₀ / ħ : ℝ) : ℂ) := by push_cast; ring
    rw [this]; simp [Complex.inner]; ring
  have hder : ∀ x, HasDerivAt (fun x => (x - x₀) * ‖ψ x‖ ^ 2)
      (‖ψ x‖ ^ 2 + 2 * ((x - x₀) * ⟪ψ x, c x⟫_ℝ)) x := fun x => by
    have h1 : HasDerivAt (fun x => ‖ψ x‖ ^ 2) (2 * ⟪ψ x, deriv ψ x⟫_ℝ) x := (ψ.hasDerivAt x).norm_sq
    refine (((hasDerivAt_id x).sub_const x₀).fun_mul h1).congr_deriv ?_
    rw [hc]; simp only [hreal, id]; ring
  have i1 : Integrable fun x => ‖ψ x‖ ^ 2 := hψ.integrable_norm_pow (by norm_num)
  have i2 : Integrable fun x => (x - x₀) * ‖ψ x‖ ^ 2 := by
    have h1 : Integrable fun x => ‖a x‖ * ‖ψ x‖ := ham.norm.integrable_mul hψ.norm
    refine h1.mono' (by fun_prop) (.of_forall fun x => ?_)
    rw [ha]; simp only [norm_mul, norm_pow, norm_norm, Complex.norm_real]; exact le_of_eq (by ring)
  have hmeas : Measurable c := by
    have h1 : Continuous fun x => deriv ψ x := (derivCLM ℝ ℂ ψ).continuous
    have h2 := ψ.continuous
    exact (by fun_prop : Continuous c).measurable
  have hbound : ∀ x, ‖(x - x₀) * ⟪ψ x, c x⟫_ℝ‖ ≤ ‖a x‖ * ‖c x‖ := fun x => by
    rw [ha]; simp only [norm_mul, Complex.norm_real]
    rw [mul_assoc]; gcongr; exact norm_inner_le_norm _ _
  have i4 : Integrable fun x => ‖a x‖ * ‖c x‖ := ham.norm.integrable_mul hcm.norm
  have i3 : Integrable fun x => (x - x₀) * ⟪ψ x, c x⟫_ℝ := by
    refine i4.mono' ?_ (.of_forall hbound)
    have h2 := ψ.continuous.measurable
    exact ((measurable_id.sub_const x₀).mul (h2.inner hmeas)).aestronglyMeasurable
  have h0 := integral_eq_zero_of_hasDerivAt_of_integrable hder (i1.add (i3.const_mul 2)) i2
  rw [integral_add i1 (i3.const_mul 2), integral_const_mul] at h0
  have h1 : |∫ x, (x - x₀) * ⟪ψ x, c x⟫_ℝ| ≤ ∫ x, ‖a x‖ * ‖c x‖ :=
    (norm_integral_le_integral_norm _).trans (integral_mono i3.norm i4 hbound)
  have h2 := integral_norm_mul_le ham hcm
  have h3 : ∫ x, ‖ψ x‖ ^ 2 ≤ 2 * (√(∫ x, ‖a x‖ ^ 2) * √(∫ x, ‖c x‖ ^ 2)) := by
    have := (abs_le.1 h1).1; linarith
  have e1 : spreadX ψ x₀ = √(∫ x, ‖a x‖ ^ 2) := by
    rw [spreadX]; congr 2; funext x
    rw [ha]; simp only [norm_mul, Complex.norm_real, mul_pow, Real.norm_eq_abs, sq_abs]
  have e2 : spreadP ħ ψ p₀ = ħ * √(∫ x, ‖c x‖ ^ 2) := by
    have : ∀ x, ‖momentum ħ ψ x - p₀ * ψ x‖ ^ 2 = ħ ^ 2 * ‖c x‖ ^ 2 := fun x => by
      have hħ' : (ħ : ℂ) ≠ 0 := Complex.ofReal_ne_zero.2 hħ.ne'
      have h : momentum ħ ψ x - p₀ * ψ x = (-Complex.I * ħ) * c x := by
        rw [hc, momentum]; field_simp
        linear_combination (-(p₀ * ψ x)) * Complex.I_sq
      rw [h]; simp [mul_pow]
    rw [spreadP]; simp only [this]
    rw [integral_const_mul, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq hħ.le]
  rw [e1, e2]
  calc ħ / 2 * ∫ x, ‖ψ x‖ ^ 2 ≤ ħ / 2 * (2 * (√(∫ x, ‖a x‖ ^ 2) * √(∫ x, ‖c x‖ ^ 2))) := by gcongr
    _ = _ := by ring

/-- Entry 10, **Heisenberg's inequality** `Δx Δp ≥ ħ / 2` for a normalised Schwartz wave function `ψ`,
where `Δx` and `Δp` are the standard deviations of position and momentum about their means. -/
theorem heisenberg {ħ : ℝ} (hħ : 0 < ħ) (ψ : 𝓢(ℝ, ℂ)) (h1 : ∫ x, ‖ψ x‖ ^ 2 = 1) :
    ħ / 2 ≤ spreadX ψ (meanX ψ) * spreadP ħ ψ (meanP ħ ψ) := by
  simpa [h1] using heisenberg_general hħ ψ (meanX ψ) (meanP ħ ψ)

end Heisenberg

end Discipline.Uncertainty
