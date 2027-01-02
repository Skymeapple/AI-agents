import Mathlib.Analysis.Calculus.IteratedDeriv.Lemmas
import Mathlib.Analysis.Complex.RealDeriv
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Algebra.Polynomial.Taylor

/-! # The exponential shift theorem for differential operators -/

open Polynomial

namespace Thousand.ExponentialShift

/-- The function `P(D) y = ∑ c_k y^(k)` for a polynomial `P = ∑ c_k X^k` and a function `y` of a real variable. -/
noncomputable def applyD (P : ℂ[X]) (y : ℝ → ℂ) (x : ℝ) : ℂ := P.sum fun k c => c * iteratedDeriv k y x

/-- Derivatives of `e^{ax} y`, one step at a time. -/
lemma hasDerivAt_exp_mul (a : ℂ) {z : ℝ → ℂ} {x : ℝ} (hz : DifferentiableAt ℝ z x) :
    HasDerivAt (fun x : ℝ => Complex.exp (a * x) * z x) (Complex.exp (a * x) * (deriv z x + a * z x)) x := by
  have h1 : HasDerivAt (fun x : ℝ => Complex.exp (a * x)) (Complex.exp (a * x) * a) x := by
    have h2 : HasDerivAt (fun x : ℝ => a * (x : ℂ)) a x := by
      simpa using (Complex.ofRealCLM.hasDerivAt (x := x)).const_mul a
    exact (Complex.hasDerivAt_exp _).comp x h2
  exact (h1.mul hz.hasDerivAt).congr_deriv (by ring)

/-- The operator `D^k` moved past `e^{ax}` is `(D + a)^k`. -/
lemma iteratedDeriv_exp_mul (a : ℂ) {n : ℕ} {y : ℝ → ℂ} (hy : ContDiff ℝ n y) :
    ∀ k ≤ n, iteratedDeriv k (fun x : ℝ => Complex.exp (a * x) * y x) =
      fun x : ℝ => Complex.exp (a * x) * ∑ j ∈ Finset.range (k + 1), ((X + C a) ^ k).coeff j * iteratedDeriv j y x := by
  intro k
  induction k with
  | zero => intro _; funext x; simp
  | succ k ih =>
    intro hk
    have hd : ∀ j ≤ k, Differentiable ℝ (iteratedDeriv j y) := fun j hj =>
      hy.differentiable_iteratedDeriv j (by exact_mod_cast (show j < n by omega))
    rw [iteratedDeriv_succ, ih (by omega)]
    funext x
    have hs : HasDerivAt (fun x => ∑ j ∈ Finset.range (k + 1), ((X + C a) ^ k).coeff j * iteratedDeriv j y x)
        (∑ j ∈ Finset.range (k + 1), ((X + C a) ^ k).coeff j * iteratedDeriv (j + 1) y x) x :=
      HasDerivAt.fun_sum fun j hj => by
        rw [iteratedDeriv_succ]
        exact ((hd j (by simpa [Nat.lt_succ_iff] using hj)) x).hasDerivAt.const_mul _
    rw [(hasDerivAt_exp_mul a hs.differentiableAt).deriv, hs.deriv]
    congr 1
    have hdeg : ((X + C a) ^ k).coeff (k + 1) = 0 := by
      refine coeff_eq_zero_of_natDegree_lt ?_
      rw [natDegree_pow, natDegree_X_add_C]; omega
    rw [Finset.sum_range_succ' _ (k + 1), Finset.mul_sum,
      Finset.sum_range_succ' (fun j => a * (((X + C a : ℂ[X]) ^ k).coeff j * iteratedDeriv j y x)) k]
    rw [show ∑ j ∈ Finset.range (k + 1), ((X + C a : ℂ[X]) ^ (k + 1)).coeff (j + 1) * iteratedDeriv (j + 1) y x =
        ∑ j ∈ Finset.range (k + 1), (((X + C a : ℂ[X]) ^ k).coeff j * iteratedDeriv (j + 1) y x +
          a * (((X + C a : ℂ[X]) ^ k).coeff (j + 1) * iteratedDeriv (j + 1) y x)) from Finset.sum_congr rfl fun j _ => by
      rw [pow_succ, mul_add, coeff_add, coeff_mul_X, coeff_mul_C]; ring]
    rw [Finset.sum_add_distrib, Finset.sum_range_succ (fun j => a * (((X + C a : ℂ[X]) ^ k).coeff (j + 1) * iteratedDeriv (j + 1) y x)), hdeg]
    rw [pow_succ (X + C a) k, mul_add, coeff_add, mul_coeff_zero, coeff_X_zero, coeff_mul_C]
    ring

/-- Q7496252, **Shift theorem** (exponential shift theorem): let `P` be a polynomial and `D` the differentiation operator. For every
function `y` that is as often differentiable as the degree of `P`, `P(D) (e^{ax} y) = e^{ax} P(D + a) y`. -/
theorem shift (P : ℂ[X]) (a : ℂ) {y : ℝ → ℂ} (hy : ContDiff ℝ P.natDegree y) (x : ℝ) :
    applyD P (fun x : ℝ => Complex.exp (a * x) * y x) x = Complex.exp (a * x) * applyD (P.comp (X + C a)) y x := by
  have hc : P.comp (X + C a) = ∑ k ∈ Finset.range (P.natDegree + 1), C (P.coeff k) * (X + C a) ^ k := by
    rw [comp, eval₂_eq_sum_range]
  have hdeg : (P.comp (X + C a)).natDegree = P.natDegree := by rw [natDegree_comp, natDegree_X_add_C, mul_one]
  unfold applyD
  rw [sum_over_range _ (by simp), sum_over_range _ (by simp), hdeg, Finset.mul_sum]
  have h1 : ∀ k ∈ Finset.range (P.natDegree + 1), P.coeff k * iteratedDeriv k (fun x : ℝ => Complex.exp (a * x) * y x) x =
      ∑ j ∈ Finset.range (P.natDegree + 1), Complex.exp (a * x) * (P.coeff k * ((X + C a) ^ k).coeff j * iteratedDeriv j y x) :=
    fun k hk => by
      have hk' : k ≤ P.natDegree := by simpa [Nat.lt_succ_iff] using hk
      rw [iteratedDeriv_exp_mul a hy k hk', ← Finset.mul_sum, mul_left_comm, Finset.mul_sum]
      congr 1
      rw [← Finset.sum_subset (Finset.range_mono (show k + 1 ≤ P.natDegree + 1 by omega)) fun j _ hj => by
        have h0 : ((X + C a) ^ k).coeff j = 0 :=
          coeff_eq_zero_of_natDegree_lt (by rw [natDegree_pow, natDegree_X_add_C]; simpa using hj)
        rw [h0]; ring]
      exact Finset.sum_congr rfl fun j _ => by ring
  rw [Finset.sum_congr rfl h1, Finset.sum_comm]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [hc, finsetSum_coeff, Finset.sum_mul, Finset.mul_sum]
  simp only [coeff_C_mul]

end Thousand.ExponentialShift
