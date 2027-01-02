import Thousand.Probability2Cochran
import Mathlib.Probability.Distributions.Gaussian.HasGaussianLaw.Basic
import Mathlib.Probability.Moments.Covariance
import Mathlib.Tactic

/-!
# Fieller's theorem

Confidence sets for the ratio of two means of normal variables.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Real
open Thousand.Cochran (chiSq)

namespace Thousand.Fieller

/-- **Student's t-distribution** with `r` degrees of freedom: the distribution of `Z / √(W / r)` for independent `Z`, `W`
with the standard normal distribution and the chi-squared distribution with `r` degrees of freedom. -/
noncomputable def studentT (r : ℕ) : Measure ℝ :=
  ((gaussianReal 0 1).prod (chiSq r)).map fun q => q.1 / √(q.2 / r)

/-- The confidence set of Fieller for the ratio of the means: all `θ` with
`(a - θ b)² ≤ t² s² (ν₁₁ - 2 θ ν₁₂ + θ² ν₂₂)`. -/
def fiellerSet (ν₁₁ ν₁₂ ν₂₂ t a b s2 : ℝ) : Set ℝ :=
  {θ | (a - θ * b) ^ 2 ≤ t ^ 2 * s2 * (ν₁₁ - 2 * θ * ν₁₂ + θ ^ 2 * ν₂₂)}

/-- The number `g = t² s² ν₂₂ / b²`. -/
noncomputable def g (ν₂₂ t b s2 : ℝ) : ℝ := t ^ 2 * s2 * ν₂₂ / b ^ 2

/-- The center of the confidence interval. -/
noncomputable def center (ν₁₂ ν₂₂ t a b s2 : ℝ) : ℝ := (a / b - g ν₂₂ t b s2 * ν₁₂ / ν₂₂) / (1 - g ν₂₂ t b s2)

/-- Half of the length of the confidence interval. -/
noncomputable def halfWidth (ν₁₁ ν₁₂ ν₂₂ t a b s2 : ℝ) : ℝ :=
  t * √s2 / |b| * √(ν₁₁ - 2 * (a / b) * ν₁₂ + (a / b) ^ 2 * ν₂₂ - g ν₂₂ t b s2 * (ν₁₁ - ν₁₂ ^ 2 / ν₂₂)) /
    (1 - g ν₂₂ t b s2)

/-- If `g < 1`, then the confidence set is an interval with Fieller's end points. -/
theorem fiellerSet_eq {ν₁₁ ν₁₂ ν₂₂ t a b s2 : ℝ} (hν : 0 < ν₂₂) (hdet : 0 < ν₁₁ * ν₂₂ - ν₁₂ ^ 2) (ht : 0 ≤ t)
    (hs : 0 ≤ s2) (hb : b ≠ 0) (hg : g ν₂₂ t b s2 < 1) :
    fiellerSet ν₁₁ ν₁₂ ν₂₂ t a b s2 = Set.Icc (center ν₁₂ ν₂₂ t a b s2 - halfWidth ν₁₁ ν₁₂ ν₂₂ t a b s2)
      (center ν₁₂ ν₂₂ t a b s2 + halfWidth ν₁₁ ν₁₂ ν₂₂ t a b s2) := by
  set G := g ν₂₂ t b s2 with hG
  have h1 : 0 < 1 - G := sub_pos.2 hg
  have hb2 : 0 < b ^ 2 := by positivity
  have hGe : t ^ 2 * s2 * ν₂₂ = G * b ^ 2 := by rw [hG, g]; field_simp
  set R := ν₁₁ - 2 * (a / b) * ν₁₂ + (a / b) ^ 2 * ν₂₂ - G * (ν₁₁ - ν₁₂ ^ 2 / ν₂₂) with hR
  have hR0 : 0 ≤ R := by
    have e : R = ν₂₂ * (a / b - ν₁₂ / ν₂₂) ^ 2 + (1 - G) * ((ν₁₁ * ν₂₂ - ν₁₂ ^ 2) / ν₂₂) := by
      rw [hR]; field_simp; ring
    rw [e]; positivity
  have hH0 : 0 ≤ halfWidth ν₁₁ ν₁₂ ν₂₂ t a b s2 := by rw [halfWidth]; positivity
  have hH2 : halfWidth ν₁₁ ν₁₂ ν₂₂ t a b s2 ^ 2 = t ^ 2 * s2 / b ^ 2 * R / (1 - G) ^ 2 := by
    rw [halfWidth, div_pow, mul_pow, div_pow, mul_pow, sq_sqrt hs, sq_sqrt hR0, sq_abs]
  ext θ
  have h2 : θ ∈ Set.Icc (center ν₁₂ ν₂₂ t a b s2 - halfWidth ν₁₁ ν₁₂ ν₂₂ t a b s2)
      (center ν₁₂ ν₂₂ t a b s2 + halfWidth ν₁₁ ν₁₂ ν₂₂ t a b s2) ↔
      (θ - center ν₁₂ ν₂₂ t a b s2) ^ 2 ≤ halfWidth ν₁₁ ν₁₂ ν₂₂ t a b s2 ^ 2 := by
    rw [sq_le_sq, abs_of_nonneg hH0, Set.mem_Icc, abs_le]
    constructor <;> rintro ⟨h3, h4⟩ <;> constructor <;> linarith
  rw [h2, hH2, center, ← hG]
  change (a - θ * b) ^ 2 ≤ t ^ 2 * s2 * (ν₁₁ - 2 * θ * ν₁₂ + θ ^ 2 * ν₂₂) ↔ _
  have h3 : (θ - (a / b - G * ν₁₂ / ν₂₂) / (1 - G)) ^ 2 - t ^ 2 * s2 / b ^ 2 * R / (1 - G) ^ 2 =
      ((a - θ * b) ^ 2 - t ^ 2 * s2 * (ν₁₁ - 2 * θ * ν₁₂ + θ ^ 2 * ν₂₂)) / (b ^ 2 * (1 - G)) := by
    have h4 : t ^ 2 * s2 = G * b ^ 2 / ν₂₂ := by rw [← hGe]; field_simp
    rw [h4, hR]
    field_simp; ring
  rw [← sub_nonpos (b := _ / _), h3, div_le_iff₀ (by positivity), zero_mul, sub_nonpos]

theorem chiSq_zero {r : ℕ} (hr : 0 < r) : chiSq r {0} = 0 := by
  have hm : Measurable fun x : Fin r → ℝ => ∑ j, x j ^ 2 := by fun_prop
  rw [chiSq, Measure.map_apply hm (measurableSet_singleton _)]
  have h1 : (fun x : Fin r → ℝ => ∑ j, x j ^ 2) ⁻¹' {0} ⊆ (fun x => x ⟨0, hr⟩) ⁻¹' {0} := fun x hx => by
    have h2 := (Finset.sum_eq_zero_iff_of_nonneg fun j _ => sq_nonneg (x j)).1 hx ⟨0, hr⟩ (Finset.mem_univ _)
    exact pow_eq_zero_iff two_ne_zero |>.1 h2
  refine measure_mono_null h1 ?_
  rw [(measurePreserving_eval (fun _ : Fin r => gaussianReal 0 1) ⟨0, hr⟩).measure_preimage
    (measurableSet_singleton _).nullMeasurableSet]
  have := noAtoms_gaussianReal (μ := 0) (v := 1) one_ne_zero
  exact measure_singleton 0

theorem chiSq_nonneg (r : ℕ) : ∀ᵐ x ∂(chiSq r), 0 ≤ x := by
  have hm : Measurable fun x : Fin r → ℝ => ∑ j, x j ^ 2 := by fun_prop
  rw [chiSq, ae_map_iff hm.aemeasurable measurableSet_Ici]
  exact .of_forall fun x => Finset.sum_nonneg fun j _ => sq_nonneg _

variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P]

/-- The pivot has Student's distribution. -/
theorem law_pivot {A B S2 : Ω → ℝ} {μa μb σ ν₁₁ ν₁₂ ν₂₂ θ : ℝ} {r : ℕ} (hσ : 0 < σ)
    (hAB : HasGaussianLaw (fun ω => (A ω, B ω)) P) (ha : ∫ ω, A ω ∂P = μa) (hb : ∫ ω, B ω ∂P = μb)
    (hvA : Var[A; P] = ν₁₁ * σ ^ 2) (hcov : cov[A, B; P] = ν₁₂ * σ ^ 2) (hvB : Var[B; P] = ν₂₂ * σ ^ 2)
    (hS : HasLaw (fun ω => r * S2 ω / σ ^ 2) (chiSq r) P) (hind : IndepFun (fun ω => (A ω, B ω)) S2 P)
    (hθ : μa = θ * μb) (hV : 0 < ν₁₁ - 2 * θ * ν₁₂ + θ ^ 2 * ν₂₂) :
    P.map (fun ω => (A ω - θ * B ω) / (σ * √(ν₁₁ - 2 * θ * ν₁₂ + θ ^ 2 * ν₂₂)) / √((r * S2 ω / σ ^ 2) / r)) =
      studentT r := by
  set V := ν₁₁ - 2 * θ * ν₁₂ + θ ^ 2 * ν₂₂ with hVdef
  have hA := hAB.fst
  have hB := hAB.snd
  have h2A : MemLp A 2 P := hA.memLp_two
  have h2B : MemLp B 2 P := hB.memLp_two
  set c := (σ * √V)⁻¹ with hc
  have hc0 : 0 < c := by positivity
  let L : ℝ × ℝ →L[ℝ] ℝ := c • (ContinuousLinearMap.fst ℝ ℝ ℝ - θ • ContinuousLinearMap.snd ℝ ℝ ℝ)
  set Z : Ω → ℝ := fun ω => c * (A ω - θ * B ω) with hZ
  have hZg : HasGaussianLaw Z P := hAB.map L
  have hZm : ∫ ω, Z ω ∂P = 0 := by
    rw [hZ, integral_const_mul, integral_sub (h2A.integrable one_le_two) ((h2B.integrable one_le_two).const_mul θ),
      integral_const_mul, ha, hb, hθ]; ring
  have hZv : Var[Z; P] = 1 := by
    have h0 : AEMeasurable (fun ω => A ω - θ * B ω) P := (h2A.sub (h2B.const_mul θ)).aestronglyMeasurable.aemeasurable
    rw [hZ, variance_const_mul, ← covariance_self h0]
    have h3 := covariance_sub_sub h2A (h2B.const_mul θ) h2A (h2B.const_mul θ)
    have h4 : cov[fun ω => A ω - θ * B ω, fun ω => A ω - θ * B ω; P] = V * σ ^ 2 := by
      refine h3.trans ?_
      rw [covariance_self h2A.aestronglyMeasurable.aemeasurable, covariance_const_mul_right, covariance_const_mul_left,
        covariance_const_mul_left, covariance_const_mul_right, covariance_self h2B.aestronglyMeasurable.aemeasurable,
        covariance_comm B A, hvA, hcov, hvB, hVdef]
      ring
    have h5 : c ^ 2 * (V * σ ^ 2) = 1 := by
      rw [hc, inv_pow, mul_pow, sq_sqrt hV.le]; field_simp
    rw [h4, h5]
  have hZlaw : P.map Z = gaussianReal 0 1 := by
    rw [hZg.map_eq_gaussianReal, hZm, hZv]; simp
  have hind' : IndepFun Z (fun ω => r * S2 ω / σ ^ 2) P :=
    hind.comp (φ := fun p : ℝ × ℝ => c * (p.1 - θ * p.2)) (ψ := fun s : ℝ => r * s / σ ^ 2) (by fun_prop) (by fun_prop)
  have hprod := (indepFun_iff_map_prod_eq_prod_map_map hZg.aemeasurable hS.aemeasurable).1 hind'
  rw [hZlaw, hS.map_eq] at hprod
  rw [studentT, ← hprod, AEMeasurable.map_map_of_aemeasurable (by fun_prop) (hZg.aemeasurable.prodMk hS.aemeasurable)]
  congr 1; ext ω
  simp only [Function.comp_apply, hZ, hc]
  rw [div_eq_inv_mul (A ω - θ * B ω)]

/-- Q5447238, **Fieller's theorem**: let `A, B` be jointly normal with the means `μa, μb` and the covariance matrix
`σ² (ν₁₁, ν₁₂; ν₁₂, ν₂₂)`, where the matrix `(ν i j)` is positive definite and known. Let `S2` be an estimator of `σ²` that
is independent of `(A, B)` and such that `r S2 / σ²` has the chi-squared distribution with `r ≥ 1` degrees of freedom. Let
`t ≥ 0` be a number with `P(|T| ≤ t) = 1 - α` for Student's distribution with `r` degrees of freedom. Then the set of all
`θ` with `(A - θ B)² ≤ t² S2 (ν₁₁ - 2 θ ν₁₂ + θ² ν₂₂)` contains the ratio `μa / μb` with the probability `1 - α`. If
`B ≠ 0` and `g = t² S2 ν₂₂ / B² < 1`, then this set is the interval with the end points
`(A / B - g ν₁₂ / ν₂₂ ∓ t S / |B| √(ν₁₁ - 2 (A / B) ν₁₂ + (A / B)² ν₂₂ - g (ν₁₁ - ν₁₂² / ν₂₂))) / (1 - g)`. -/
theorem fieller {A B S2 : Ω → ℝ} {μa μb σ ν₁₁ ν₁₂ ν₂₂ t α : ℝ} {r : ℕ} (hr : 0 < r) (hσ : 0 < σ)
    (hν : 0 < ν₂₂) (hdet : 0 < ν₁₁ * ν₂₂ - ν₁₂ ^ 2)
    (hAB : HasGaussianLaw (fun ω => (A ω, B ω)) P) (ha : ∫ ω, A ω ∂P = μa) (hb : ∫ ω, B ω ∂P = μb) (hμb : μb ≠ 0)
    (hvA : Var[A; P] = ν₁₁ * σ ^ 2) (hcov : cov[A, B; P] = ν₁₂ * σ ^ 2) (hvB : Var[B; P] = ν₂₂ * σ ^ 2)
    (hS : HasLaw (fun ω => r * S2 ω / σ ^ 2) (chiSq r) P) (hind : IndepFun (fun ω => (A ω, B ω)) S2 P)
    (ht : 0 ≤ t) (htα : (studentT r).real {x | |x| ≤ t} = 1 - α) :
    P.real {ω | μa / μb ∈ fiellerSet ν₁₁ ν₁₂ ν₂₂ t (A ω) (B ω) (S2 ω)} = 1 - α ∧
      ∀ᵐ ω ∂P, B ω ≠ 0 → g ν₂₂ t (B ω) (S2 ω) < 1 →
        fiellerSet ν₁₁ ν₁₂ ν₂₂ t (A ω) (B ω) (S2 ω) =
          Set.Icc (center ν₁₂ ν₂₂ t (A ω) (B ω) (S2 ω) - halfWidth ν₁₁ ν₁₂ ν₂₂ t (A ω) (B ω) (S2 ω))
            (center ν₁₂ ν₂₂ t (A ω) (B ω) (S2 ω) + halfWidth ν₁₁ ν₁₂ ν₂₂ t (A ω) (B ω) (S2 ω)) := by
  have hr' : (0 : ℝ) < r := by exact_mod_cast hr
  have hpos : ∀ᵐ ω ∂P, 0 < S2 ω := by
    have h1 : ∀ᵐ x ∂(chiSq r), 0 < x := by
      have h2 : ∀ᵐ x ∂(chiSq r), x ≠ 0 := by rw [ae_iff]; simpa using chiSq_zero hr
      filter_upwards [chiSq_nonneg r, h2] with x h3 h4 using lt_of_le_of_ne h3 h4.symm
    rw [← hS.map_eq, ae_map_iff hS.aemeasurable measurableSet_Ioi] at h1
    filter_upwards [h1] with ω hω
    by_contra hneg
    have : r * S2 ω / σ ^ 2 ≤ 0 :=
      div_nonpos_of_nonpos_of_nonneg (mul_nonpos_of_nonneg_of_nonpos hr'.le (not_lt.1 hneg)) (sq_nonneg σ)
    exact this.not_gt hω
  constructor
  · set θ := μa / μb with hθ
    have hV : 0 < ν₁₁ - 2 * θ * ν₁₂ + θ ^ 2 * ν₂₂ := by
      have e : ν₁₁ - 2 * θ * ν₁₂ + θ ^ 2 * ν₂₂ = ν₂₂ * (θ - ν₁₂ / ν₂₂) ^ 2 + (ν₁₁ * ν₂₂ - ν₁₂ ^ 2) / ν₂₂ := by
        field_simp; ring
      rw [e]; positivity
    have hlaw := law_pivot hσ hAB ha hb hvA hcov hvB hS hind (θ := θ) (by rw [hθ]; field_simp) hV
    set V := ν₁₁ - 2 * θ * ν₁₂ + θ ^ 2 * ν₂₂ with hVdef
    have hTm : AEMeasurable (fun ω => (A ω - θ * B ω) / (σ * √V) / √((r * S2 ω / σ ^ 2) / r)) P := by
      have h1 := hAB.fst.aemeasurable
      have h2 := hAB.snd.aemeasurable
      have h3 := hS.aemeasurable
      exact ((h1.sub (h2.const_mul θ)).div_const _).div ((h3.div_const _).sqrt)
    rw [← htα, ← hlaw, map_measureReal_apply_of_aemeasurable hTm (measurableSet_le continuous_abs.measurable measurable_const)]
    refine measureReal_congr ?_
    filter_upwards [hpos] with ω hω
    change (A ω - θ * B ω) ^ 2 ≤ t ^ 2 * S2 ω * V ↔ |(A ω - θ * B ω) / (σ * √V) / √((r * S2 ω / σ ^ 2) / r)| ≤ t
    have h1 : (r * S2 ω / σ ^ 2) / r = S2 ω / σ ^ 2 := by field_simp
    rw [h1, ← sq_le_sq₀ (abs_nonneg _) ht, sq_abs, div_pow, div_pow, mul_pow, sq_sqrt hV.le, sq_sqrt (by positivity),
      div_div, div_le_iff₀ (by positivity)]
    have h2 : t ^ 2 * (σ ^ 2 * V * (S2 ω / σ ^ 2)) = t ^ 2 * S2 ω * V := by field_simp
    rw [h2]
  · filter_upwards [hpos] with ω hω hB hg
    exact fiellerSet_eq hν hdet ht hω.le hB hg

end Thousand.Fieller
