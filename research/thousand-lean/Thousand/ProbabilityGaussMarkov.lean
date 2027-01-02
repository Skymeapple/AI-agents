import Mathlib.Probability.Moments.Variance
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Tactic

/-!
# The Gauss–Markov theorem
-/

open MeasureTheory ProbabilityTheory Matrix

namespace Thousand.GaussMarkov

variable {Ω n p : Type*} [MeasurableSpace Ω] [Fintype n] [DecidableEq n] [Fintype p] [DecidableEq p]

/-- The observations `y = X β + ε` of the linear model with design matrix `X`, parameter `β` and
errors `ε`. -/
def obs (X : Matrix n p ℝ) (ε : Ω → n → ℝ) (β : p → ℝ) (ω : Ω) : n → ℝ := X *ᵥ β + ε ω

/-- The matrix of the ordinary least squares estimator, `(Xᵀ X)⁻¹ Xᵀ`. -/
noncomputable def ols (X : Matrix n p ℝ) : Matrix p n ℝ := (Xᵀ * X)⁻¹ * Xᵀ

/-- The covariance matrix of a random vector. -/
noncomputable def covMatrix {q : Type*} (Y : Ω → q → ℝ) (P : Measure Ω) : Matrix q q ℝ :=
  Matrix.of fun i j => cov[fun ω => Y ω i, fun ω => Y ω j; P]

/-- Gauss–Markov conditions on the errors: square integrable, mean zero, uncorrelated and of equal
variance `s` (homoscedastic). Independence and normality are not required. -/
structure Errors (ε : Ω → n → ℝ) (s : ℝ) (P : Measure Ω) : Prop where
  memLp : ∀ i, MemLp (fun ω => ε ω i) 2 P
  mean : ∀ i, ∫ ω, ε ω i ∂P = 0
  cov : ∀ i j, cov[fun ω => ε ω i, fun ω => ε ω j; P] = if i = j then s else 0

/-- The linear estimator `C y` is unbiased: its expectation is `β` whatever `β` is. -/
def IsUnbiased (X : Matrix n p ℝ) (ε : Ω → n → ℝ) (P : Measure Ω) (C : Matrix p n ℝ) : Prop :=
  ∀ β i, ∫ ω, (C *ᵥ obs X ε β ω) i ∂P = β i

variable {P : Measure Ω} [IsProbabilityMeasure P] {X : Matrix n p ℝ} {ε : Ω → n → ℝ} {s : ℝ}

theorem ols_mul (hX : IsUnit (Xᵀ * X)) : ols X * X = 1 := by
  rw [ols, Matrix.mul_assoc, Matrix.nonsing_inv_mul _ ((Matrix.isUnit_iff_isUnit_det _).1 hX)]

theorem estimator_apply (C : Matrix p n ℝ) (β : p → ℝ) (ω : Ω) (i : p) :
    (C *ᵥ obs X ε β ω) i = ((C * X) *ᵥ β) i + ∑ k, C i k * ε ω k := by
  rw [obs, Matrix.mulVec_add, Matrix.mulVec_mulVec]; rfl

theorem integral_estimator (hε : Errors ε s P) (C : Matrix p n ℝ) (β : p → ℝ) (i : p) :
    ∫ ω, (C *ᵥ obs X ε β ω) i ∂P = ((C * X) *ᵥ β) i := by
  have hi (k : n) : Integrable (fun ω => C i k * ε ω k) P :=
    ((hε.memLp k).integrable one_le_two).const_mul _
  simp_rw [estimator_apply]
  rw [integral_add (integrable_const _) (integrable_finsetSum _ fun k _ => hi k),
    integral_finsetSum _ fun k _ => hi k]
  simp [integral_const_mul, hε.mean]

theorem isUnbiased_iff (hε : Errors ε s P) (C : Matrix p n ℝ) :
    IsUnbiased X ε P C ↔ C * X = 1 := by
  simp only [IsUnbiased, integral_estimator hε]
  refine ⟨fun h => ?_, fun h => by simp [h]⟩
  refine Matrix.ext_of_mulVec_single fun j => ?_
  rw [Matrix.one_mulVec]
  exact funext fun i => h _ i

theorem covMatrix_estimator (hε : Errors ε s P) (C : Matrix p n ℝ) (β : p → ℝ) :
    covMatrix (fun ω => C *ᵥ obs X ε β ω) P = s • (C * Cᵀ) := by
  have hL (i : p) (k : n) : MemLp (fun ω => C i k * ε ω k) 2 P := (hε.memLp k).const_mul _
  have hI (i : p) : Integrable (fun ω => ∑ k, C i k * ε ω k) P :=
    integrable_finsetSum _ fun k _ => (hL i k).integrable one_le_two
  ext i j
  simp only [covMatrix, Matrix.of_apply, estimator_apply]
  rw [covariance_const_add_left (hI i), covariance_const_add_right (hI j),
    covariance_fun_sum_fun_sum (hL i) (hL j)]
  simp only [covariance_const_mul_left, covariance_const_mul_right, hε.cov]
  simp [Matrix.mul_apply, Finset.mul_sum, mul_comm, mul_left_comm]

/-- The difference of `C Cᵀ` for an unbiased `C` and for least squares. -/
theorem mul_transpose_sub (hX : IsUnit (Xᵀ * X)) {C : Matrix p n ℝ} (hC : C * X = 1) :
    C * Cᵀ - ols X * (ols X)ᵀ = (C - ols X) * (C - ols X)ᵀ := by
  have h0 : (C - ols X) * (ols X)ᵀ = 0 := by
    rw [ols, Matrix.transpose_mul, Matrix.transpose_transpose, ← Matrix.mul_assoc, ← ols,
      Matrix.sub_mul, hC, ols_mul hX, sub_self, Matrix.zero_mul]
  have h1 : ols X * (C - ols X)ᵀ = 0 := by
    have := congrArg Matrix.transpose h0
    simpa [Matrix.transpose_mul] using this
  have h2 : C = (C - ols X) + ols X := by simp
  calc C * Cᵀ - ols X * (ols X)ᵀ
      = ((C - ols X) + ols X) * ((C - ols X) + ols X)ᵀ - ols X * (ols X)ᵀ := by rw [← h2]
    _ = _ := by
      rw [Matrix.transpose_add, Matrix.add_mul, Matrix.mul_add, Matrix.mul_add, h0, h1]; simp

/-- Q428134, **Gauss–Markov theorem**: in the linear model `y = X β + ε`, where the design matrix `X` has
full column rank (`Xᵀ X` is invertible) and the errors have mean zero, equal variances `s` and are
uncorrelated, the ordinary least squares estimator `(Xᵀ X)⁻¹ Xᵀ y` is the best linear unbiased
estimator of `β`: it is unbiased, and for every linear unbiased estimator `C y` and every `β` the matrix
`Cov (C y) - Cov (OLS)` is positive semidefinite. If `s ≠ 0`, it is the only linear unbiased estimator
with the smallest covariance matrix. -/
theorem gauss_markov (hX : IsUnit (Xᵀ * X)) (hε : Errors ε s P) :
    IsUnbiased X ε P (ols X) ∧ ∀ C : Matrix p n ℝ, IsUnbiased X ε P C → ∀ β,
      (covMatrix (fun ω => C *ᵥ obs X ε β ω) P -
        covMatrix (fun ω => ols X *ᵥ obs X ε β ω) P).PosSemidef ∧
      (s ≠ 0 → covMatrix (fun ω => C *ᵥ obs X ε β ω) P =
        covMatrix (fun ω => ols X *ᵥ obs X ε β ω) P → C = ols X) := by
  refine ⟨(isUnbiased_iff hε _).2 (ols_mul hX), fun C hC β => ?_⟩
  have hC' := (isUnbiased_iff hε _).1 hC
  rw [covMatrix_estimator hε, covMatrix_estimator hε, ← smul_sub, mul_transpose_sub hX hC']
  constructor
  · rcases isEmpty_or_nonempty n with h | ⟨⟨i⟩⟩
    · have : (C - ols X) * (C - ols X)ᵀ = 0 := by ext i j; simp [Matrix.mul_apply]
      rw [this, smul_zero]; exact Matrix.PosSemidef.zero
    · have hs : 0 ≤ s := by
        have h1 := hε.cov i i
        rw [if_pos rfl, covariance_self (hε.memLp i).aestronglyMeasurable.aemeasurable] at h1
        rw [← h1]; exact variance_nonneg _ _
      have := Matrix.posSemidef_self_mul_conjTranspose (C - ols X)
      rw [Matrix.conjTranspose_eq_transpose_of_trivial] at this
      exact this.smul hs
  · intro hs h
    have h1 : C * Cᵀ = ols X * (ols X)ᵀ := smul_right_injective _ hs h
    have h2 := mul_transpose_sub hX hC'
    rw [h1, sub_self, ← Matrix.conjTranspose_eq_transpose_of_trivial (C - ols X)] at h2
    exact sub_eq_zero.1 (Matrix.self_mul_conjTranspose_eq_zero.1 h2.symm)

/-- Consequence of the Gauss–Markov theorem for the single parameters: the least squares estimate of
`β i` has the smallest variance among the linear unbiased ones. -/
theorem variance_le (hX : IsUnit (Xᵀ * X)) (hε : Errors ε s P) {C : Matrix p n ℝ}
    (hC : IsUnbiased X ε P C) (β : p → ℝ) (i : p) :
    Var[fun ω => (ols X *ᵥ obs X ε β ω) i; P] ≤ Var[fun ω => (C *ᵥ obs X ε β ω) i; P] := by
  have h := ((gauss_markov hX hε).2 C hC β).1.diag_nonneg (i := i)
  have hm (C : Matrix p n ℝ) : AEMeasurable (fun ω => (C *ᵥ obs X ε β ω) i) P := by
    simp_rw [estimator_apply]
    exact (Finset.aemeasurable_fun_sum _ fun k _ =>
      (hε.memLp k).aestronglyMeasurable.aemeasurable.const_mul _).const_add _
  rw [Matrix.sub_apply] at h
  simp only [covMatrix, Matrix.of_apply] at h
  rw [covariance_self (hm _), covariance_self (hm _)] at h
  linarith

end Thousand.GaussMarkov
