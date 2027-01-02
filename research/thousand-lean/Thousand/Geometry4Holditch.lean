import Mathlib.Analysis.Complex.RealDeriv
import Mathlib.Analysis.SpecialFunctions.Complex.Circle
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.IntegrationByParts
import Mathlib.Tactic

/-! # Holditch's theorem -/

namespace Thousand.Holditch

open Complex

/-- The cross product. -/
def cr (z w : ℂ) : ℝ := z.re * w.im - z.im * w.re

/-- The area enclosed by the closed curve `γ`, `0 ≤ t ≤ T`, with the sign of the orientation (the formula of Leibniz and Green). -/
noncomputable def area (T : ℝ) (γ : ℝ → ℂ) : ℝ := (∫ t in (0 : ℝ)..T, cr (γ t) (deriv γ t)) / 2

theorem continuous_cr {f h : ℝ → ℂ} (hf : Continuous f) (hh : Continuous h) : Continuous fun t => cr (f t) (h t) := by
  unfold cr; fun_prop

/-- The area for a chord that is divided in a fixed ratio. -/
theorem area_combination {T : ℝ} {A B : ℝ → ℂ} (hA : ContDiff ℝ 1 A) (hB : ContDiff ℝ 1 B) {x y : ℝ} (hxy : x + y = 1) :
    area T (fun t => x * A t + y * B t) = x * area T A + y * area T B - x * y * area T (fun t => B t - A t) := by
  have dA := fun t => (hA.differentiable one_ne_zero t).hasDerivAt
  have dB := fun t => (hB.differentiable one_ne_zero t).hasDerivAt
  have cA := hA.continuous_deriv le_rfl
  have cB := hB.continuous_deriv le_rfl
  have e1 : ∀ t, deriv (fun t => x * A t + y * B t) t = x * deriv A t + y * deriv B t := fun t => (((dA t).const_mul (x : ℂ)).add ((dB t).const_mul (y : ℂ))).deriv
  have e2 : ∀ t, deriv (fun t => B t - A t) t = deriv B t - deriv A t := fun t => ((dB t).sub (dA t)).deriv
  have i1 := (continuous_cr hA.continuous cA).intervalIntegrable (μ := MeasureTheory.volume) 0 T
  have i2 := (continuous_cr hB.continuous cB).intervalIntegrable (μ := MeasureTheory.volume) 0 T
  have i3 : IntervalIntegrable (fun t => cr (B t - A t) (deriv B t - deriv A t)) MeasureTheory.volume 0 T :=
    (continuous_cr (hB.continuous.sub hA.continuous) (cB.sub cA)).intervalIntegrable 0 T
  simp only [area, e1, e2]
  have key : ∀ t, cr (x * A t + y * B t) (x * deriv A t + y * deriv B t) =
      x * cr (A t) (deriv A t) + y * cr (B t) (deriv B t) - x * y * cr (B t - A t) (deriv B t - deriv A t) := by
    intro t
    obtain rfl : y = 1 - x := by linarith
    simp only [cr, add_re, add_im, sub_re, sub_im, re_ofReal_mul, im_ofReal_mul]; ring
  simp_rw [key]
  rw [intervalIntegral.integral_sub ((i1.const_mul x).add (i2.const_mul y)) (i3.const_mul (x * y)), intervalIntegral.integral_add (i1.const_mul x) (i2.const_mul y),
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul]
  ring

/-- The area does not depend on the parametrization. -/
theorem area_reparam {T : ℝ} {A : ℝ → ℂ} (hA : ContDiff ℝ 1 A) (hper : Function.Periodic A T) {φ : ℝ → ℝ} (hφ : ContDiff ℝ 1 φ) (hT : φ T = φ 0 + T) :
    area T (A ∘ φ) = area T A := by
  have dA := fun t => (hA.differentiable one_ne_zero t).hasDerivAt
  have dφ := fun t => (hφ.differentiable one_ne_zero t).hasDerivAt
  have cA := hA.continuous_deriv le_rfl
  have e : ∀ t, cr ((A ∘ φ) t) (deriv (A ∘ φ) t) = cr (A (φ t)) (deriv A (φ t)) * deriv φ t := by
    intro t
    rw [((dA (φ t)).scomp t (dφ t)).deriv]
    simp [cr]; ring
  have hp : Function.Periodic (fun t => cr (A t) (deriv A t)) T := fun t => by
    have : deriv A (t + T) = deriv A t := by rw [← deriv_comp_add_const]; congr 1; funext s; exact hper s
    simp only [hper t, this]
  simp only [area, e]
  congr 1
  have h := intervalIntegral.integral_comp_mul_deriv (a := 0) (b := T) (f := φ) (f' := deriv φ) (g := fun t => cr (A t) (deriv A t)) (fun t _ => dφ t)
    (hφ.continuous_deriv le_rfl).continuousOn (continuous_cr hA.continuous cA)
  simp only [Function.comp_apply] at h
  rw [h, hT, hp.intervalIntegral_add_eq (φ 0) 0, zero_add]

/-- Q1888583, **Holditch's theorem**: `A` is a closed curve with the period `T`. A chord of the constant length `p + q` slides along the curve: its ends are `A t` and `B t = A (φ t)`, where `φ` passes the curve once,
and its direction `θ` makes one full turn. Then the point that divides the chord into the parts `p` and `q` describes a closed curve whose area is smaller than the area of the given curve by `π p q`; the difference does not depend on the curve. -/
theorem holditch {T p q : ℝ} (hp : 0 < p) (hq : 0 < q) {A : ℝ → ℂ} (hA : ContDiff ℝ 1 A) (hper : Function.Periodic A T) {φ θ : ℝ → ℝ} (hφ : ContDiff ℝ 1 φ) (hφT : φ T = φ 0 + T)
    (hθ : ContDiff ℝ 1 θ) (hθT : θ T = θ 0 + 2 * Real.pi) (hchord : ∀ t, A (φ t) - A t = (p + q : ℝ) * exp (θ t * I)) :
    area T A - area T (fun t => A t + p * exp (θ t * I)) = Real.pi * p * q := by
  have hpq : p + q ≠ 0 := by positivity
  have hpq' : ((p : ℂ) + q) ≠ 0 := by exact_mod_cast hpq
  have hP : (fun t => A t + p * exp (θ t * I)) = fun t => ((q / (p + q) : ℝ) : ℂ) * A t + ((p / (p + q) : ℝ) : ℂ) * (A ∘ φ) t := by
    funext t
    have h1 : (A ∘ φ) t = A t + (p + q : ℝ) * exp (θ t * I) := by rw [← hchord]; simp
    rw [h1]; push_cast; field_simp; ring
  have hD : area T (fun t => (A ∘ φ) t - A t) = Real.pi * (p + q) ^ 2 := by
    have h1 : (fun t => (A ∘ φ) t - A t) = fun t => ((p + q : ℝ) : ℂ) * exp (θ t * I) := funext hchord
    have dθ := fun t => (hθ.differentiable one_ne_zero t).hasDerivAt
    have h2 : ∀ t, cr (((p + q : ℝ) : ℂ) * exp (θ t * I)) (deriv (fun t => ((p + q : ℝ) : ℂ) * exp (θ t * I)) t) = (p + q) ^ 2 * deriv θ t := by
      intro t
      have d1 : HasDerivAt (fun t => ((p + q : ℝ) : ℂ) * exp (θ t * I)) (((p + q : ℝ) : ℂ) * (exp (θ t * I) * ((deriv θ t : ℝ) * I))) t :=
        (((dθ t).ofReal_comp.mul_const I).cexp).const_mul _
      rw [d1.deriv, exp_mul_I, ← ofReal_cos, ← ofReal_sin]
      simp only [cr, re_ofReal_mul, im_ofReal_mul, mul_re, mul_im, add_re, add_im, ofReal_re, ofReal_im, I_re, I_im]
      linear_combination (p + q) ^ 2 * deriv θ t * Real.sin_sq_add_cos_sq (θ t)
    rw [h1, area]
    simp_rw [h2]
    rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_deriv_eq_sub (fun t _ => (dθ t).differentiableAt) ((hθ.continuous_deriv le_rfl).intervalIntegrable _ _), hθT]
    ring
  rw [hP, area_combination hA (hA.comp hφ) (by field_simp; ring), hD, area_reparam hA hper hφ hφT]
  field_simp; ring

/-- The hypotheses can be satisfied: the unit circle with the chords of the length `1`. -/
example : ∃ (A : ℝ → ℂ) (φ θ : ℝ → ℝ), ContDiff ℝ 1 A ∧ Function.Periodic A (2 * Real.pi) ∧ ContDiff ℝ 1 φ ∧ φ (2 * Real.pi) = φ 0 + 2 * Real.pi ∧ ContDiff ℝ 1 θ ∧
    θ (2 * Real.pi) = θ 0 + 2 * Real.pi ∧ ∀ t, A (φ t) - A t = ((1 / 3 + 2 / 3 : ℝ) : ℂ) * exp (θ t * I) := by
  refine ⟨fun t => exp (t * I), fun t => t + Real.pi / 3, fun t => t + 2 * (Real.pi / 3), ?_, fun t => ?_, by fun_prop, by ring, by fun_prop, by ring, fun t => ?_⟩
  · exact (((ofRealCLM.contDiff).mul contDiff_const).cexp)
  · push_cast; rw [add_mul, exp_periodic]
  · push_cast
    simp only [add_mul (t : ℂ), exp_add]
    have h1 : exp (Real.pi / 3 * I) = 1 / 2 + √3 / 2 * I := by
      rw [show (Real.pi : ℂ) / 3 = ((Real.pi / 3 : ℝ) : ℂ) by push_cast; rfl, exp_mul_I, ← ofReal_cos, ← ofReal_sin, Real.cos_pi_div_three, Real.sin_pi_div_three]; push_cast; rfl
    have h2 : exp (2 * (Real.pi / 3) * I) = exp (Real.pi / 3 * I) ^ 2 := by rw [← exp_nat_mul]; congr 1; push_cast; ring
    have h3 : (√3 : ℂ) ^ 2 = 3 := by exact_mod_cast Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3)
    rw [h2, h1]
    linear_combination -exp (t * I) * (√3 ^ 2 / 4) * I_sq + exp (t * I) / 4 * h3

end Thousand.Holditch
