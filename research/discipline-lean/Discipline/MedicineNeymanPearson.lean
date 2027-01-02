import Mathlib

/-! # The Neyman-Pearson lemma (37) -/

namespace Discipline.NeymanPearson

open MeasureTheory Set

variable {Ω : Type*} [MeasurableSpace Ω]

/-- A (possibly randomised) test: the probability of rejecting the null hypothesis at each
observation. -/
structure IsTest (φ : Ω → ℝ) : Prop where
  measurable : Measurable φ
  mem : ∀ x, φ x ∈ Icc (0 : ℝ) 1

/-- `φ` is a likelihood ratio test of density `f₀` against `f₁` with threshold `k`: it rejects where
`f₁ > k f₀`, and accepts where `f₁ < k f₀`; on the boundary it is arbitrary. -/
structure IsLikelihoodRatio (f₀ f₁ : Ω → ℝ) (k : ℝ) (φ : Ω → ℝ) : Prop extends IsTest φ where
  reject : ∀ x, k * f₀ x < f₁ x → φ x = 1
  accept : ∀ x, f₁ x < k * f₀ x → φ x = 0

/-- Entry 37, **Neyman-Pearson lemma**: let `f₀, f₁` be probability densities with respect to `μ`, and
`φ` a likelihood ratio test with threshold `k ≥ 0`. Then every test `ψ` whose size `∫ ψ f₀` is at most
the size `∫ φ f₀` of `φ` has power `∫ ψ f₁ ≤ ∫ φ f₁`: the likelihood ratio test is most powerful at
its level. -/
theorem neyman_pearson {μ : Measure Ω} {f₀ f₁ : Ω → ℝ} (i₀ : Integrable f₀ μ) (i₁ : Integrable f₁ μ)
    (_ : ∀ x, 0 ≤ f₀ x) (_ : ∀ x, 0 ≤ f₁ x) (_ : ∫ x, f₀ x ∂μ = 1) (_ : ∫ x, f₁ x ∂μ = 1)
    {k : ℝ} (hk : 0 ≤ k) {φ ψ : Ω → ℝ} (hφ : IsLikelihoodRatio f₀ f₁ k φ) (hψ : IsTest ψ)
    (hsize : ∫ x, ψ x * f₀ x ∂μ ≤ ∫ x, φ x * f₀ x ∂μ) :
    ∫ x, ψ x * f₁ x ∂μ ≤ ∫ x, φ x * f₁ x ∂μ := by
  have int : ∀ χ : Ω → ℝ, IsTest χ → ∀ f : Ω → ℝ, Integrable f μ → Integrable (fun x => χ x * f x) μ :=
    fun χ h f hf => hf.bdd_mul (c := 1) h.measurable.aestronglyMeasurable
      (ae_of_all _ fun x => by rw [Real.norm_eq_abs, abs_le]; constructor <;> linarith [(h.mem x).1, (h.mem x).2])
  have a := int φ hφ.toIsTest
  have b := int ψ hψ
  have key : 0 ≤ ∫ x, ((φ x * f₁ x - ψ x * f₁ x) - k * (φ x * f₀ x - ψ x * f₀ x)) ∂μ := by
    refine integral_nonneg fun x => ?_
    have e : (φ x * f₁ x - ψ x * f₁ x) - k * (φ x * f₀ x - ψ x * f₀ x) =
      (φ x - ψ x) * (f₁ x - k * f₀ x) := by ring
    change 0 ≤ _
    rw [e]
    rcases lt_trichotomy (f₁ x) (k * f₀ x) with h | h | h
    · rw [hφ.accept x h]
      exact mul_nonneg_of_nonpos_of_nonpos (by linarith [(hψ.mem x).1]) (by linarith)
    · rw [h]; simp
    · rw [hφ.reject x h]
      exact mul_nonneg (by linarith [(hψ.mem x).2]) (by linarith)
  have e1 := integral_sub ((a _ i₁).sub (b _ i₁)) (((a _ i₀).sub (b _ i₀)).const_mul k)
  simp only [Pi.sub_apply] at e1
  rw [e1, integral_sub (a _ i₁) (b _ i₁), integral_const_mul, integral_sub (a _ i₀) (b _ i₀)] at key
  nlinarith [mul_nonneg hk (sub_nonneg.2 hsize)]

end Discipline.NeymanPearson
