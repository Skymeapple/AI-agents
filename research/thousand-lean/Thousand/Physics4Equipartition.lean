import Mathlib.Analysis.Calculus.LineDeriv.IntegrationByParts
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.MeasureTheory.Integral.Pi
import Mathlib.MeasureTheory.Measure.Haar.OfBasis

/-!
# The equipartition theorem of classical statistical mechanics

The phase space is `ℝ^ι` (positions and momenta), the Hamiltonian is `H`, and the system is in thermal equilibrium at the temperature `T`: averages are
taken with the weight `exp (-H / (k T))`.
-/

set_option autoImplicit false

open MeasureTheory Real Finset

namespace Thousand.Equipartition

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The partition function; `θ = k T` is the temperature in units of energy. -/
noncomputable def partition (H : (ι → ℝ) → ℝ) (θ : ℝ) : ℝ := ∫ x, exp (-H x / θ)

/-- The canonical average of the observable `f`. -/
noncomputable def average (H : (ι → ℝ) → ℝ) (θ : ℝ) (f : (ι → ℝ) → ℝ) : ℝ := (∫ x, f x * exp (-H x / θ)) / partition H θ

/-- The partial derivative `∂H/∂x_n`. -/
noncomputable def partialDeriv (H : (ι → ℝ) → ℝ) (n : ι) (x : ι → ℝ) : ℝ := lineDeriv ℝ H x (Pi.single n 1)

theorem partition_pos {H : (ι → ℝ) → ℝ} {θ : ℝ} (h0 : Integrable fun x => exp (-H x / θ)) : 0 < partition H θ :=
  integral_exp_pos h0

/-- Q255996, **equipartition theorem**: for a classical system with the Hamiltonian `H` in thermal equilibrium at the temperature `T`,
`⟨x_m ∂H/∂x_n⟩ = δ_mn k T` for all coordinates `x_m`, `x_n` of the phase space (positions or momenta). Here `H` has a partial derivative with respect to
`x_n`, and the averages exist: the functions `exp (-H/kT)`, `x_m exp (-H/kT)` and `x_m ∂H/∂x_n exp (-H/kT)` are integrable. -/
theorem equipartition {H : (ι → ℝ) → ℝ} {k T : ℝ} (hθ : 0 < k * T) (m n : ι) (hH : ∀ x, LineDifferentiableAt ℝ H x (Pi.single n 1))
    (h0 : Integrable fun x => exp (-H x / (k * T))) (h1 : Integrable fun x : ι → ℝ => x m * exp (-H x / (k * T)))
    (h2 : Integrable fun x : ι → ℝ => x m * partialDeriv H n x * exp (-H x / (k * T))) :
    average H (k * T) (fun x => x m * partialDeriv H n x) = if m = n then k * T else 0 := by
  set θ := k * T
  let δ : ℝ := if m = n then 1 else 0
  have hd (x : ι → ℝ) : HasLineDerivAt ℝ (fun x : ι → ℝ => x m * exp (-H x / θ))
      (δ * exp (-H x / θ) - θ⁻¹ * (x m * partialDeriv H n x * exp (-H x / θ))) x (Pi.single n 1) := by
    have e1 : HasDerivAt (fun t : ℝ => H (x + t • Pi.single n 1)) (partialDeriv H n x) 0 := (hH x).hasLineDerivAt
    have e2 : HasDerivAt (fun t : ℝ => (x + t • (Pi.single n 1 : ι → ℝ)) m) δ 0 := by
      have : (fun t : ℝ => (x + t • (Pi.single n 1 : ι → ℝ)) m) = fun t => x m + t * δ := by
        funext t; simp [δ, Pi.single_apply]
      rw [this]
      simpa using ((hasDerivAt_id (0 : ℝ)).mul_const δ).const_add (x m)
    have e3 := e2.mul (HasDerivAt.exp ((e1.neg).div_const θ))
    unfold HasLineDerivAt
    convert e3 using 1
    simp only [Pi.neg_apply, zero_smul, add_zero]; ring
  have hint : Integrable fun x : ι → ℝ => δ * exp (-H x / θ) - θ⁻¹ * (x m * partialDeriv H n x * exp (-H x / θ)) :=
    (h0.const_mul δ).sub (h2.const_mul θ⁻¹)
  have key := integral_bilinear_hasLineDerivAt_right_eq_neg_left_of_integrable (μ := (volume : Measure (ι → ℝ)))
    (f := fun x : ι → ℝ => x m * exp (-H x / θ)) (g := fun _ => (1 : ℝ)) (g' := fun _ => 0) (v := Pi.single n 1) (B := ContinuousLinearMap.mul ℝ ℝ)
    (by simpa using hint) (by simp) (by simpa using h1) (fun x _ => hd x) (fun x _ => by
      unfold HasLineDerivAt; exact hasDerivAt_const _ _)
  simp only [ContinuousLinearMap.mul_apply', mul_zero, integral_zero, mul_one] at key
  rw [integral_sub (h0.const_mul δ) (h2.const_mul θ⁻¹), integral_const_mul, integral_const_mul] at key
  have hZ := partition_pos h0
  have h3 : ∫ x : ι → ℝ, x m * partialDeriv H n x * exp (-H x / θ) = θ * (δ * partition H θ) := by
    have : θ⁻¹ * ∫ x : ι → ℝ, x m * partialDeriv H n x * exp (-H x / θ) = δ * partition H θ := by rw [partition]; linarith
    rw [← this, mul_inv_cancel_left₀ hθ.ne']
  rw [average, h3]
  by_cases hmn : m = n
  · simp only [δ, if_pos hmn, one_mul]; exact mul_div_cancel_right₀ _ hZ.ne'
  · simp [δ, if_neg hmn]

/-- A quadratic Hamiltonian, for example a system of harmonic oscillators or the kinetic energy of a gas. -/
noncomputable def quadratic (a : ι → ℝ) (x : ι → ℝ) : ℝ := ∑ i, a i / 2 * x i ^ 2

theorem quadratic_deriv (a : ι → ℝ) (n : ι) (x : ι → ℝ) : HasLineDerivAt ℝ (quadratic a) (a n * x n) x (Pi.single n 1) := by
  have h (i : ι) : HasDerivAt (fun t : ℝ => a i / 2 * (x i + t * (Pi.single n 1 : ι → ℝ) i) ^ 2) (a i * x i * (Pi.single n 1 : ι → ℝ) i) 0 := by
    have h1 := (((hasDerivAt_id (0 : ℝ)).mul_const ((Pi.single n 1 : ι → ℝ) i)).const_add (x i)).pow 2
    have h2 := h1.const_mul (a i / 2)
    refine h2.congr_deriv ?_
    simp only [id, zero_mul, add_zero, one_mul]; push_cast; ring
  have h1 := HasDerivAt.fun_sum (u := univ) fun i _ => h i
  unfold HasLineDerivAt quadratic
  convert h1 using 1
  simp [Pi.single_apply]

/-- A product of a power of two coordinates with a Gaussian function is integrable. -/
theorem integrable_quadratic {a : ι → ℝ} (ha : ∀ i, 0 < a i) {θ : ℝ} (hθ : 0 < θ) (p : ι → ℕ) :
    Integrable fun x : ι → ℝ => (∏ i, x i ^ p i) * exp (-quadratic a x / θ) := by
  have h1 (i : ι) : Integrable fun t : ℝ => t ^ p i * exp (-(a i / (2 * θ)) * t ^ 2) := by
    have := integrable_rpow_mul_exp_neg_mul_sq (b := a i / (2 * θ)) (div_pos (ha i) (by positivity)) (s := p i) (by
      have : (0 : ℝ) ≤ p i := Nat.cast_nonneg _
      linarith)
    simpa only [rpow_natCast] using this
  refine (Integrable.fintype_prod_dep (μ := fun _ => volume) h1).congr (.of_forall fun x => ?_)
  simp only
  rw [prod_mul_distrib, ← exp_sum]
  congr 2
  rw [quadratic, neg_div, sum_div, ← sum_neg_distrib]
  exact sum_congr rfl fun i _ => by field_simp

/-- The energy of a quadratic degree of freedom is `k T / 2`, and the mean energy of a system whose Hamiltonian is a sum of `f` quadratic terms is
`f k T / 2`. All conditions of the theorem are satisfied in this case. -/
theorem quadratic_energy {a : ι → ℝ} (ha : ∀ i, 0 < a i) {k T : ℝ} (hθ : 0 < k * T) :
    (∀ n, average (quadratic a) (k * T) (fun x => a n / 2 * x n ^ 2) = k * T / 2) ∧
      average (quadratic a) (k * T) (quadratic a) = Fintype.card ι * (k * T / 2) := by
  have hp (n : ι) (x : ι → ℝ) : partialDeriv (quadratic a) n x = a n * x n := (quadratic_deriv a n x).lineDeriv
  have i0 : Integrable fun x : ι → ℝ => exp (-quadratic a x / (k * T)) := by simpa using integrable_quadratic ha hθ 0
  have i1 (n : ι) : Integrable fun x : ι → ℝ => x n * exp (-quadratic a x / (k * T)) := by
    refine (integrable_quadratic ha hθ (Pi.single n 1)).congr (.of_forall fun x => ?_)
    simp [Pi.single_apply, prod_ite_eq', pow_ite]
  have i2 (n : ι) : Integrable fun x : ι → ℝ => x n ^ 2 * exp (-quadratic a x / (k * T)) := by
    refine (integrable_quadratic ha hθ (Pi.single n 2)).congr (.of_forall fun x => ?_)
    simp [Pi.single_apply, prod_ite_eq', pow_ite]
  have h1 (n : ι) : average (quadratic a) (k * T) (fun x => a n / 2 * x n ^ 2) = k * T / 2 := by
    have h := equipartition (H := quadratic a) hθ n n (fun x => (quadratic_deriv a n x).lineDifferentiableAt) i0 (i1 n) (by
      refine ((i2 n).const_mul (a n)).congr (.of_forall fun x => ?_)
      simp only [hp]; ring)
    rw [if_pos rfl] at h
    have e : ∫ x : ι → ℝ, a n / 2 * x n ^ 2 * exp (-quadratic a x / (k * T)) =
        1 / 2 * ∫ x : ι → ℝ, x n * partialDeriv (quadratic a) n x * exp (-quadratic a x / (k * T)) := by
      rw [← integral_const_mul]
      refine integral_congr_ae (.of_forall fun x => ?_)
      simp only [hp]; ring
    rw [average, e, mul_div_assoc]
    rw [average] at h
    rw [h]; ring
  refine ⟨h1, ?_⟩
  have h2 : ∫ x : ι → ℝ, quadratic a x * exp (-quadratic a x / (k * T)) =
      ∑ n, ∫ x : ι → ℝ, a n / 2 * x n ^ 2 * exp (-quadratic a x / (k * T)) := by
    rw [← integral_finsetSum _ fun n _ => ?_]
    · refine integral_congr_ae (.of_forall fun x => ?_)
      simp only
      rw [← sum_mul]; rfl
    · refine ((i2 n).const_mul (a n / 2)).congr (.of_forall fun x => ?_)
      simp only; ring
  rw [average, h2, sum_div]
  have h3 (n : ι) : (∫ x : ι → ℝ, a n / 2 * x n ^ 2 * exp (-quadratic a x / (k * T))) / partition (quadratic a) (k * T) = k * T / 2 := h1 n
  simp only [h3, sum_const, card_univ, nsmul_eq_mul]

end Thousand.Equipartition
