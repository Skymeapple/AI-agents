import Mathlib.Probability.Moments.Variance
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Tactic

/-!
# Second order estimates for characteristic functions

Auxiliary results for Lyapunov's central limit theorem and for Kolmogorov's three-series theorem.
-/

open MeasureTheory ProbabilityTheory Complex

namespace Thousand.CharFunTools

theorem norm_exp_sub_le (x : ℝ) :
    ‖exp (x * I) - (1 + x * I - x ^ 2 / 2)‖ ≤ 4 * min (x ^ 2) (|x| ^ 3) := by
  have hn : ‖(x * I : ℂ)‖ = |x| := by simp
  rcases le_total |x| 1 with h | h
  · have h1 := Complex.norm_exp_sub_sum_le_norm_mul_exp (x * I) 3
    have e : ∑ m ∈ Finset.range 3, (x * I : ℂ) ^ m / m.factorial = 1 + x * I - x ^ 2 / 2 := by
      simp [Finset.sum_range_succ, mul_pow, Nat.factorial]; ring
    rw [e, hn] at h1
    have h2 : Real.exp |x| ≤ 4 :=
      (Real.exp_le_exp.2 h).trans (Real.exp_one_lt_d9.le.trans (by norm_num))
    have h3 : |x| ^ 3 ≤ x ^ 2 := by
      rw [← sq_abs]; exact pow_le_pow_of_le_one (abs_nonneg _) h (by norm_num)
    rw [min_eq_right h3]
    nlinarith [pow_nonneg (abs_nonneg x) 3]
  · have h3 : x ^ 2 ≤ |x| ^ 3 := by rw [← sq_abs]; exact pow_le_pow_right₀ h (by norm_num)
    rw [min_eq_left h3]
    have h4 : ‖exp (x * I)‖ = 1 := Complex.norm_exp_ofReal_mul_I x
    have h5 : ‖(x ^ 2 / 2 : ℂ)‖ = x ^ 2 / 2 := by
      rw [norm_div, norm_pow, Complex.norm_real, Real.norm_eq_abs, sq_abs]; simp
    have h6 : (1 : ℝ) ≤ x ^ 2 := by rw [← sq_abs]; exact one_le_pow₀ h
    have h7 : |x| ≤ x ^ 2 := by rw [← sq_abs]; nlinarith
    calc _ ≤ ‖exp (x * I)‖ + (‖(1 : ℂ)‖ + ‖(x * I : ℂ)‖ + ‖(x ^ 2 / 2 : ℂ)‖) :=
          (norm_sub_le _ _).trans (by gcongr; exact (norm_sub_le _ _).trans (by gcongr; exact norm_add_le _ _))
      _ = 1 + (1 + |x| + x ^ 2 / 2) := by rw [h4, hn, h5, norm_one]
      _ ≤ _ := by linarith

variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P] {Y : Ω → ℝ}

/-- Second order expansion of the characteristic function of a centred square integrable variable. -/
theorem norm_charFun_sub_le (hY : MemLp Y 2 P) (h0 : ∫ ω, Y ω ∂P = 0) (t : ℝ) :
    ‖charFun (P.map Y) t - (1 - t ^ 2 * Var[Y; P] / 2 : ℝ)‖ ≤
      4 * ∫ ω, min ((t * Y ω) ^ 2) (|t * Y ω| ^ 3) ∂P := by
  have hm := hY.aestronglyMeasurable.aemeasurable
  have hi : Integrable Y P := hY.integrable one_le_two
  have hsq : Integrable (fun ω => (t * Y ω) ^ 2) P := by
    simpa [mul_pow] using hY.integrable_sq.const_mul (t ^ 2)
  have hv : Var[Y; P] = ∫ ω, Y ω ^ 2 ∂P := by rw [variance_eq_integral hm, h0]; simp
  have hc : AEStronglyMeasurable (fun ω => exp ((t * Y ω : ℝ) * I)) P := by
    have : Continuous fun y : ℝ => exp ((t * y : ℝ) * I) := by fun_prop
    exact this.comp_aestronglyMeasurable hY.aestronglyMeasurable
  have hE : Integrable (fun ω => exp ((t * Y ω : ℝ) * I)) P :=
    .of_bound hc 1 (ae_of_all _ fun ω => (Complex.norm_exp_ofReal_mul_I _).le)
  have e1 : charFun (P.map Y) t = ∫ ω, exp ((t * Y ω : ℝ) * I) ∂P := by
    rw [charFun_apply_real, integral_map hm (by fun_prop)]; push_cast; rfl
  have hA : Integrable (fun ω => ((t * Y ω : ℝ) : ℂ) * I) P := (hi.const_mul t).ofReal.mul_const I
  have hP1 : Integrable (fun ω => (1 + (t * Y ω : ℝ) * I : ℂ)) P := (integrable_const _).add hA
  have hP2 : Integrable (fun ω => (((t * Y ω) ^ 2 / 2 : ℝ) : ℂ)) P := (hsq.div_const 2).ofReal
  have e2 : ((1 - t ^ 2 * Var[Y; P] / 2 : ℝ) : ℂ) =
      ∫ ω, ((1 + (t * Y ω : ℝ) * I : ℂ) - (((t * Y ω) ^ 2 / 2 : ℝ) : ℂ)) ∂P := by
    rw [integral_sub hP1 hP2, integral_add (integrable_const _) hA,
      integral_mul_const, integral_complex_ofReal, integral_complex_ofReal, integral_const_mul, h0, integral_div, hv]
    simp [mul_pow, integral_const_mul]
  have hP3 : Integrable (fun ω => (1 + (t * Y ω : ℝ) * I : ℂ) - (((t * Y ω) ^ 2 / 2 : ℝ) : ℂ)) P :=
    hP1.sub hP2
  rw [e1, e2, ← integral_sub hE hP3, ← integral_const_mul]
  refine norm_integral_le_of_norm_le ?_ (ae_of_all _ fun ω => ?_)
  · refine (hsq.mono' ?_ (ae_of_all _ fun ω => ?_)).const_mul 4
    · have : Continuous fun y : ℝ => min ((t * y) ^ 2) (|t * y| ^ 3) := by fun_prop
      exact this.comp_aestronglyMeasurable hY.aestronglyMeasurable
    · rw [Real.norm_of_nonneg (by positivity)]; exact min_le_left _ _
  · have := norm_exp_sub_le (t * Y ω)
    push_cast at this ⊢
    exact this

theorem norm_prod_sub_prod_le {ι : Type*} (s : Finset ι) {a b : ι → ℂ} (ha : ∀ i ∈ s, ‖a i‖ ≤ 1)
    (hb : ∀ i ∈ s, ‖b i‖ ≤ 1) : ‖∏ i ∈ s, a i - ∏ i ∈ s, b i‖ ≤ ∑ i ∈ s, ‖a i - b i‖ := by
  classical
  induction s using Finset.induction with
  | empty => simp
  | insert i s hi ih =>
    rw [Finset.prod_insert hi, Finset.prod_insert hi, Finset.sum_insert hi]
    have h1 : ‖∏ i ∈ s, b i‖ ≤ 1 := by
      rw [norm_prod]
      exact Finset.prod_le_one₀ (fun _ _ => norm_nonneg _) fun j hj => hb j (Finset.mem_insert_of_mem hj)
    have h2 := ih (fun j hj => ha j (Finset.mem_insert_of_mem hj))
      fun j hj => hb j (Finset.mem_insert_of_mem hj)
    have h3 := ha i (Finset.mem_insert_self _ _)
    calc _ = ‖a i * (∏ i ∈ s, a i - ∏ i ∈ s, b i) + (a i - b i) * ∏ i ∈ s, b i‖ := by congr 1; ring
      _ ≤ ‖a i‖ * ‖∏ i ∈ s, a i - ∏ i ∈ s, b i‖ + ‖a i - b i‖ * ‖∏ i ∈ s, b i‖ := by
          rw [← norm_mul, ← norm_mul]; exact norm_add_le _ _
      _ ≤ 1 * ∑ i ∈ s, ‖a i - b i‖ + ‖a i - b i‖ * 1 := by gcongr
      _ = _ := by ring

end Thousand.CharFunTools
