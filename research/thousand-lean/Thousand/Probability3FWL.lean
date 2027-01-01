import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Data.Matrix.ColumnRowPartitioned
import Mathlib.LinearAlgebra.Matrix.DotProduct
import Mathlib.Tactic

/-!
# The Frisch–Waugh–Lovell theorem

Ordinary least squares with a matrix `X` of full column rank, `ols X y = (Xᵀ X)⁻¹ Xᵀ y`.
-/

set_option autoImplicit false

open Matrix

namespace Thousand.FWL

variable {n k l : Type*} [Fintype n] [Fintype k] [Fintype l] [DecidableEq n] [DecidableEq k] [DecidableEq l]

/-- The ordinary least squares estimate of the coefficients in the regression of `y` on the columns of `X`. -/
noncomputable def ols (X : Matrix n k ℝ) (y : n → ℝ) : k → ℝ := (Xᵀ * X)⁻¹ *ᵥ (Xᵀ *ᵥ y)

/-- The residual maker `M = 1 - X (Xᵀ X)⁻¹ Xᵀ`: `M y` is the vector of residuals of the regression of `y` on `X`. -/
noncomputable def resid (X : Matrix n k ℝ) : Matrix n n ℝ := 1 - X * (Xᵀ * X)⁻¹ * Xᵀ

/-- Full column rank. -/
def FullRank (X : Matrix n k ℝ) : Prop := ∀ v, X *ᵥ v = 0 → v = 0

theorem isUnit_det {X : Matrix n k ℝ} (hX : FullRank X) : IsUnit (Xᵀ * X).det := by
  rw [isUnit_iff_ne_zero, Ne, ← Matrix.exists_mulVec_eq_zero_iff]
  rintro ⟨v, hv0, hv⟩
  refine hv0 (hX v ?_)
  rw [← dotProduct_self_eq_zero]
  calc X *ᵥ v ⬝ᵥ X *ᵥ v = v ⬝ᵥ ((Xᵀ * X) *ᵥ v) := by
        rw [← mulVec_mulVec, dotProduct_mulVec v, vecMul_transpose]
    _ = 0 := by rw [hv, dotProduct_zero]

/-- The normal equations characterize the estimate. -/
theorem normal_iff {X : Matrix n k ℝ} (hX : FullRank X) (y : n → ℝ) (b : k → ℝ) :
    Xᵀ *ᵥ (y - X *ᵥ b) = 0 ↔ b = ols X y := by
  have hu := isUnit_det hX
  rw [mulVec_sub, sub_eq_zero, mulVec_mulVec, ols]
  constructor
  · intro h; rw [h, mulVec_mulVec, nonsing_inv_mul _ hu, one_mulVec]
  · rintro rfl; rw [mulVec_mulVec, mul_nonsing_inv _ hu, one_mulVec]

/-- The estimate is the unique minimizer of the sum of the squared residuals. -/
theorem ols_minimizes {X : Matrix n k ℝ} (hX : FullRank X) (y : n → ℝ) (b : k → ℝ) (hb : b ≠ ols X y) :
    ∑ i, (y i - (X *ᵥ ols X y) i) ^ 2 < ∑ i, (y i - (X *ᵥ b) i) ^ 2 := by
  have h0 := (normal_iff hX y _).2 rfl
  set r := y - X *ᵥ ols X y with hr
  set d := ols X y - b with hd
  have hd0 : d ≠ 0 := sub_ne_zero.2 hb.symm
  have h1 : y - X *ᵥ b = r + X *ᵥ d := by rw [hr, hd, mulVec_sub]; abel
  have h2 : r ⬝ᵥ X *ᵥ d = 0 := by rw [dotProduct_mulVec, ← mulVec_transpose, h0, zero_dotProduct]
  have h3 : 0 < X *ᵥ d ⬝ᵥ X *ᵥ d := by
    refine lt_of_le_of_ne (Finset.sum_nonneg fun i _ => mul_self_nonneg _) fun h => ?_
    exact hd0 (hX d (dotProduct_self_eq_zero.1 h.symm))
  have e (v : n → ℝ) : ∑ i, v i ^ 2 = v ⬝ᵥ v := Finset.sum_congr rfl fun i _ => sq _
  have e1 := e r
  have e2 := e (y - X *ᵥ b)
  simp only [hr, Pi.sub_apply] at e1 e2
  rw [e1, e2, h1, ← hr, add_dotProduct, dotProduct_add, h2, dotProduct_add, dotProduct_comm (X *ᵥ d) r, h2]
  linarith

/-- Q1059151, **Frisch–Waugh–Lovell theorem**: let the matrix `[X₁ X₂]` have full column rank and let `M₁` be the
residual maker of `X₁`. The coefficients of `X₂` in the regression of `y` on `X₁` and `X₂` are equal to the coefficients
in the regression of the residuals `M₁ y` on the residuals `M₁ X₂`, and the two regressions have the same residuals. -/
theorem fwl (X₁ : Matrix n k ℝ) (X₂ : Matrix n l ℝ) (y : n → ℝ) (hX : FullRank (fromCols X₁ X₂)) :
    (fun j => ols (fromCols X₁ X₂) y (Sum.inr j)) = ols (resid X₁ * X₂) (resid X₁ *ᵥ y) ∧
      y - fromCols X₁ X₂ *ᵥ ols (fromCols X₁ X₂) y =
        resid X₁ *ᵥ y - (resid X₁ * X₂) *ᵥ ols (resid X₁ * X₂) (resid X₁ *ᵥ y) := by
  set b := ols (fromCols X₁ X₂) y with hb
  set b₁ : k → ℝ := fun j => b (Sum.inl j) with hb₁
  set b₂ : l → ℝ := fun j => b (Sum.inr j) with hb₂
  have hsplit (c : k ⊕ l → ℝ) : fromCols X₁ X₂ *ᵥ c = X₁ *ᵥ (c ∘ Sum.inl) + X₂ *ᵥ (c ∘ Sum.inr) := by
    conv_lhs => rw [← Sum.elim_comp_inl_inr c]
    exact fromCols_mulVec_sumElim _ _ _ _
  have hX₁ : FullRank X₁ := fun v hv => by
    have h := hX (Sum.elim v 0) (by rw [hsplit]; simpa using hv)
    ext i; exact congrFun h (Sum.inl i)
  have hu := isUnit_det hX₁
  have hM1 : resid X₁ * X₁ = 0 := by
    rw [resid, Matrix.sub_mul, Matrix.one_mul, Matrix.mul_assoc, Matrix.mul_assoc, nonsing_inv_mul _ hu,
      Matrix.mul_one, sub_self]
  have hMT : (resid X₁)ᵀ = resid X₁ := by
    rw [resid, transpose_sub, transpose_one, transpose_mul, transpose_mul, transpose_transpose, transpose_nonsing_inv,
      transpose_mul, transpose_transpose, Matrix.mul_assoc]
  have hX₂ : FullRank (resid X₁ * X₂) := fun v hv => by
    have h1 : X₂ *ᵥ v = X₁ *ᵥ (((X₁ᵀ * X₁)⁻¹ * X₁ᵀ) *ᵥ (X₂ *ᵥ v)) := by
      rw [← mulVec_mulVec, resid, sub_mulVec, one_mulVec, sub_eq_zero] at hv
      rw [mulVec_mulVec (M := X₁), ← Matrix.mul_assoc]; exact hv
    have h2 := hX (Sum.elim (-(((X₁ᵀ * X₁)⁻¹ * X₁ᵀ) *ᵥ (X₂ *ᵥ v))) v) (by
      rw [hsplit, Sum.elim_comp_inl, Sum.elim_comp_inr, mulVec_neg, ← h1, neg_add_cancel])
    ext i; exact congrFun h2 (Sum.inr i)
  set r := y - fromCols X₁ X₂ *ᵥ b with hr
  have h0 : (fromCols X₁ X₂)ᵀ *ᵥ r = 0 := (normal_iff hX y _).2 rfl
  have hr1 : X₁ᵀ *ᵥ r = 0 := by ext i; exact congrFun h0 (Sum.inl i)
  have hr2 : X₂ᵀ *ᵥ r = 0 := by ext i; exact congrFun h0 (Sum.inr i)
  have hMr : resid X₁ *ᵥ r = r := by
    rw [resid, sub_mulVec, one_mulVec, ← mulVec_mulVec, hr1, mulVec_zero, sub_zero]
  have hres : resid X₁ *ᵥ y - (resid X₁ * X₂) *ᵥ b₂ = r := by
    have h1 : y = r + (X₁ *ᵥ b₁ + X₂ *ᵥ b₂) := by
      have := hsplit b
      change _ = X₁ *ᵥ b₁ + X₂ *ᵥ b₂ at this
      rw [hr, this]; abel
    conv_lhs => rw [h1]
    rw [mulVec_add, mulVec_add, hMr, mulVec_mulVec, hM1, zero_mulVec, zero_add, mulVec_mulVec, add_sub_cancel_right]
  have hb2 : b₂ = ols (resid X₁ * X₂) (resid X₁ *ᵥ y) := by
    rw [← normal_iff hX₂, hres, transpose_mul, hMT, ← mulVec_mulVec, hMr, hr2]
  exact ⟨hb2, by rw [← hb2, hres]⟩

end Thousand.FWL
