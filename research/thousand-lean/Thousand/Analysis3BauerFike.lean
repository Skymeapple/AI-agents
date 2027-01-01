import Mathlib.Analysis.Normed.Lp.Matrix
import Mathlib.Analysis.Normed.Lp.PiLp
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.Complex.Basic
import Mathlib.LinearAlgebra.Matrix.ToLin

/-! # The Bauer–Fike theorem -/

open Matrix

namespace Thousand.BauerFike

variable {n : Type*} [Fintype n] [DecidableEq n] (p : ENNReal) [Fact (1 ≤ p)]

/-- The operator of a matrix on `ℂⁿ` with the `p`-norm. -/
noncomputable def op (A : Matrix n n ℂ) : WithLp p (n → ℂ) →L[ℂ] WithLp p (n → ℂ) :=
  LinearMap.toContinuousLinearMap (Matrix.toLpLin p p A)

/-- The matrix norm induced by the `p`-norm. -/
noncomputable def pnorm (A : Matrix n n ℂ) : ℝ := ‖op p A‖

/-- The condition number of an invertible matrix in the `p`-norm. -/
noncomputable def cond (V : Matrix n n ℂ) : ℝ := pnorm p V * pnorm p V⁻¹

lemma op_mul (A B : Matrix n n ℂ) : op p (A * B) = op p A ∘L op p B := by
  ext x; simp [op]

lemma op_ofLp (A : Matrix n n ℂ) (x : WithLp p (n → ℂ)) : op p A x = WithLp.toLp p (A *ᵥ x.ofLp) := rfl

/-- A diagonal matrix has norm at most the largest modulus of its entries; here as an estimate for the inverse. -/
lemma diagonal_lower {d : n → ℂ} {c : ℝ} (hc : 0 ≤ c) (hd : ∀ i, c ≤ ‖d i‖) (x : WithLp p (n → ℂ)) :
    c * ‖x‖ ≤ ‖op p (diagonal d) x‖ := by
  have h1 : c * ‖x‖ = ‖((c : ℂ)) • x‖ := by rw [norm_smul]; simp [abs_of_nonneg hc]
  rw [h1]
  have h2 : ∀ i, ‖((c : ℂ) • x) i‖ ≤ ‖(op p (diagonal d) x) i‖ := by
    intro i
    have e1 : (op p (diagonal d) x) i = d i * x i := by rw [op_ofLp]; simp [mulVec_diagonal]
    have e2 : ((c : ℂ) • x) i = c * x i := by simp
    rw [e1, e2, norm_mul, norm_mul, Complex.norm_real, Real.norm_of_nonneg hc]
    exact mul_le_mul_of_nonneg_right (hd i) (norm_nonneg _)
  rcases eq_or_ne p ⊤ with rfl | hp
  · rw [PiLp.norm_eq_ciSup, PiLp.norm_eq_ciSup]
    exact Real.iSup_le (fun i => (h2 i).trans (le_ciSup (f := fun i => ‖(op ⊤ (diagonal d) x) i‖) (Set.finite_range _).bddAbove i))
      (Real.iSup_nonneg fun i => norm_nonneg _)
  · have hp0 : 0 < p.toReal := ENNReal.toReal_pos (ne_of_gt (zero_lt_one.trans_le Fact.out)) hp
    rw [PiLp.norm_eq_sum hp0, PiLp.norm_eq_sum hp0]
    exact Real.rpow_le_rpow (Finset.sum_nonneg fun i _ => by positivity) (Finset.sum_le_sum fun i _ =>
      Real.rpow_le_rpow (norm_nonneg _) (h2 i) hp0.le) (by positivity)

lemma mem_spectrum_iff {A : Matrix n n ℂ} {μ : ℂ} : μ ∈ spectrum ℂ A ↔ ∃ x ≠ 0, A *ᵥ x = μ • x := by
  rw [spectrum.mem_iff, Matrix.isUnit_iff_isUnit_det, isUnit_iff_ne_zero, not_not, ← exists_mulVec_eq_zero_iff]
  refine exists_congr fun x => and_congr_right fun _ => ?_
  rw [sub_mulVec, sub_eq_zero, algebraMap_eq_diagonal, eq_comm]
  have : diagonal (algebraMap ℂ (n → ℂ) μ) *ᵥ x = μ • x := by
    ext i; simp [mulVec_diagonal]
  rw [this]

/-- Q2226602, **Bauer–Fike theorem**: let `A = V diag(d) V⁻¹` be a diagonalizable complex matrix and let `μ` be an
eigenvalue of `A + E`. Then there is an eigenvalue `ν` of `A` with `|ν - μ| ≤ κ_p(V) ‖E‖_p`, where `‖·‖_p` is the matrix
norm induced by the `p`-norm, `1 ≤ p ≤ ∞`, and `κ_p(V) = ‖V‖_p ‖V⁻¹‖_p`. -/
theorem bauer_fike {A E V : Matrix n n ℂ} {d : n → ℂ} (hV : IsUnit V) (hA : A = V * diagonal d * V⁻¹) {μ : ℂ}
    (hμ : μ ∈ spectrum ℂ (A + E)) : ∃ ν ∈ spectrum ℂ A, ‖ν - μ‖ ≤ cond p V * pnorm p E := by
  have hdet : IsUnit V.det := (isUnit_iff_isUnit_det V).1 hV
  obtain ⟨x, hx, hxμ⟩ := mem_spectrum_iff.1 hμ
  have hsp : ∀ i, d i ∈ spectrum ℂ A := by
    intro i
    refine mem_spectrum_iff.2 ⟨V *ᵥ Pi.single i 1, fun h => ?_, ?_⟩
    · have h1 : V⁻¹ *ᵥ (V *ᵥ Pi.single i 1) = 0 := by rw [h, mulVec_zero]
      rw [mulVec_mulVec, nonsing_inv_mul _ hdet, one_mulVec] at h1
      simpa using congrFun h1 i
    · rw [hA, mulVec_mulVec, Matrix.mul_assoc, nonsing_inv_mul _ hdet, Matrix.mul_one, ← mulVec_mulVec,
        ← mulVec_smul]
      congr 1
      ext j; rcases eq_or_ne j i with rfl | h <;> simp [*]
  by_contra hcon
  push Not at hcon
  set c := cond p V * pnorm p E with hc
  have hc0 : 0 ≤ c := by unfold c cond pnorm; positivity
  -- `y = V⁻¹ x` satisfies `(D - μ) y = - V⁻¹ E V y`
  set y : n → ℂ := V⁻¹ *ᵥ x with hy
  have hVy : V *ᵥ y = x := by rw [hy, mulVec_mulVec, mul_nonsing_inv _ hdet, one_mulVec]
  have hy0 : y ≠ 0 := fun h => hx (by rw [← hVy, h, mulVec_zero])
  have hne : Nonempty n := by
    by_contra h; rw [not_nonempty_iff] at h; exact hy0 (Subsingleton.elim _ _)
  have h1 : diagonal (fun i => d i - μ) *ᵥ y = -((V⁻¹ * E * V) *ᵥ y) := by
    have h2 : V⁻¹ *ᵥ ((A + E) *ᵥ x) = μ • y := by rw [hxμ, mulVec_smul]
    rw [add_mulVec, mulVec_add, hA, mulVec_mulVec, ← Matrix.mul_assoc, ← Matrix.mul_assoc, nonsing_inv_mul _ hdet,
      Matrix.one_mul, ← mulVec_mulVec] at h2
    have h3 : diagonal (fun i => d i - μ) *ᵥ y = diagonal d *ᵥ y - μ • y := by
      ext i; simp [mulVec_diagonal, sub_mul]
    rw [h3, ← mulVec_mulVec, hVy, ← mulVec_mulVec, ← h2]; abel
  let Y : WithLp p (n → ℂ) := WithLp.toLp p y
  have hY : 0 < ‖Y‖ := by
    rw [norm_pos_iff]; intro h; exact hy0 (by simpa [Y] using h)
  obtain ⟨i₀, hi₀⟩ := Finite.exists_min fun i => ‖d i - μ‖
  have h4 := diagonal_lower p (norm_nonneg (d i₀ - μ)) hi₀ Y
  have h5 : op p (diagonal fun i => d i - μ) Y = -(op p (V⁻¹ * E * V) Y) := by
    rw [op_ofLp, op_ofLp]; change WithLp.toLp p (_ *ᵥ y) = _; rw [h1]; rfl
  have h6 : ‖op p (V⁻¹ * E * V)‖ ≤ c := by
    rw [op_mul, op_mul]
    calc _ ≤ ‖op p V⁻¹‖ * ‖op p E‖ * ‖op p V‖ := (ContinuousLinearMap.opNorm_comp_le _ _).trans
          (mul_le_mul_of_nonneg_right (ContinuousLinearMap.opNorm_comp_le _ _) (norm_nonneg _))
      _ = c := by rw [hc, cond, pnorm, pnorm, pnorm]; ring
  rw [h5, norm_neg] at h4
  have h7 := h4.trans (((op p (V⁻¹ * E * V)).le_opNorm Y).trans (mul_le_mul_of_nonneg_right h6 hY.le))
  exact absurd (le_of_mul_le_mul_right h7 hY) (not_le.2 (hcon _ (hsp i₀)))

end Thousand.BauerFike
