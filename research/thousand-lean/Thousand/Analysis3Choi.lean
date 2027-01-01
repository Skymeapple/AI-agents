import Mathlib.Analysis.Matrix.PosDef
import Mathlib.Analysis.Matrix.Order
import Mathlib.Analysis.Complex.Basic
import Mathlib.LinearAlgebra.Matrix.PosDef

/-! # Choi's theorem on completely positive maps -/

open Matrix
open scoped ComplexOrder MatrixOrder Matrix.Norms.L2Operator

namespace Thousand.Choi

variable {n m : Type*} [Fintype n] [DecidableEq n] [Fintype m] [DecidableEq m]

/-- The map `id ⊗ Φ` on block matrices with blocks indexed by `k`: `Φ` is applied to each block. -/
def amp (k : Type*) (Φ : Matrix n n ℂ →ₗ[ℂ] Matrix m m ℂ) (M : Matrix (k × n) (k × n) ℂ) : Matrix (k × m) (k × m) ℂ :=
  fun p q => Φ (Matrix.of fun i j => M (p.1, i) (q.1, j)) p.2 q.2

/-- `Φ` is `k`-positive: `id ⊗ Φ` on `k × k` block matrices preserves positive semidefiniteness. -/
def IsKPositive (k : ℕ) (Φ : Matrix n n ℂ →ₗ[ℂ] Matrix m m ℂ) : Prop :=
  ∀ M : Matrix (Fin k × n) (Fin k × n) ℂ, M.PosSemidef → (amp (Fin k) Φ M).PosSemidef

/-- `Φ` is completely positive if it is `k`-positive for all `k`. -/
def IsCompletelyPositive (Φ : Matrix n n ℂ →ₗ[ℂ] Matrix m m ℂ) : Prop := ∀ k, IsKPositive k Φ

/-- The Choi matrix `∑ E_ij ⊗ Φ(E_ij)`. -/
def choiMatrix (Φ : Matrix n n ℂ →ₗ[ℂ] Matrix m m ℂ) : Matrix (n × m) (n × m) ℂ :=
  fun p q => Φ (single p.1 q.1 1) p.2 q.2

lemma choiMatrix_eq (Φ : Matrix n n ℂ →ₗ[ℂ] Matrix m m ℂ) :
    choiMatrix Φ = ∑ i, ∑ j, kroneckerMap (· * ·) (single i j (1 : ℂ)) (Φ (single i j 1)) := by
  ext ⟨i, a⟩ ⟨j, b⟩
  simp only [choiMatrix, Matrix.sum_apply, kroneckerMap_apply]
  rw [Finset.sum_eq_single i, Finset.sum_eq_single j]
  · simp
  · intro l _ hl; simp [hl]
  · simp
  · intro l _ hl; simp [hl]
  · simp

/-- A map in Kraus form is completely positive. -/
lemma amp_kraus {ι : Type*} [Fintype ι] {Φ : Matrix n n ℂ →ₗ[ℂ] Matrix m m ℂ} {V : ι → Matrix m n ℂ}
    (h : ∀ A, Φ A = ∑ l, V l * A * (V l)ᴴ) (k : ℕ) : IsKPositive k Φ := by
  intro M hM
  obtain ⟨W, hW⟩ : ∃ W : ι → Matrix (Fin k × m) (Fin k × n) ℂ, ∀ l p q, W l p q =
    if p.1 = q.1 then V l p.2 q.2 else 0 := ⟨fun l p q => if p.1 = q.1 then V l p.2 q.2 else 0, fun _ _ _ => rfl⟩
  have e : amp (Fin k) Φ M = ∑ l, W l * M * (W l)ᴴ := by
    ext ⟨a, i⟩ ⟨b, j⟩
    change Φ (Matrix.of fun i j => M (a, i) (b, j)) i j = _
    rw [h]
    simp [Matrix.sum_apply, Matrix.mul_apply, Matrix.of_apply, hW, Fintype.sum_prod_type, Finset.sum_ite_irrel, apply_ite]
  rw [e]
  exact Matrix.posSemidef_sum _ fun l _ => hM.mul_mul_conjTranspose_same _

/-- Q5103861, **Choi's theorem on completely positive maps**: let `Φ` be a linear map from the complex `n × n` matrices to
the complex `m × m` matrices. Then the following are equivalent: `Φ` is `n`-positive; the Choi matrix
`∑ E_ij ⊗ Φ(E_ij)` is positive semidefinite; `Φ` is completely positive; `Φ` has the Kraus form
`Φ(A) = ∑ V_l A V_l*` with (at most `n m`) matrices `V_l`. -/
theorem choi {N : ℕ} (Φ : Matrix (Fin N) (Fin N) ℂ →ₗ[ℂ] Matrix m m ℂ) :
    [IsKPositive N Φ, (choiMatrix Φ).PosSemidef, IsCompletelyPositive Φ,
      ∃ V : Fin N × m → Matrix m (Fin N) ℂ, ∀ A, Φ A = ∑ l, V l * A * (V l)ᴴ].TFAE := by
  tfae_have 1 → 2 := by
    intro h
    let w : Matrix Unit (Fin N × Fin N) ℂ := fun _ p => if p.1 = p.2 then 1 else 0
    have h1 := h (wᴴ * w) (posSemidef_conjTranspose_mul_self w)
    convert h1 using 1
    ext ⟨i, a⟩ ⟨j, b⟩
    simp only [choiMatrix, amp]
    refine congrArg (fun Z => Φ Z a b) ?_
    ext i' j'
    simp only [Matrix.mul_apply, conjTranspose_apply, Finset.univ_unique, Finset.sum_singleton, single_apply]
    change _ = star (if i = i' then (1 : ℂ) else 0) * (if j = j' then 1 else 0)
    by_cases h1 : i = i' <;> by_cases h2 : j = j' <;> simp [h1, h2]
  tfae_have 2 → 4 := by
    intro h
    obtain ⟨B, hB⟩ := CStarAlgebra.nonneg_iff_eq_star_mul_self.1 h.nonneg
    refine ⟨fun l => Matrix.of fun a i => star (B l (i, a)), fun A => ?_⟩
    have hA : A = ∑ i, ∑ j, A i j • single i j (1 : ℂ) := by
      conv_lhs => rw [matrix_eq_sum_single A]
      simp
    ext a b
    have h1 : Φ A a b = ∑ i, ∑ j, A i j * Φ (single i j 1) a b := by
      conv_lhs => rw [hA]
      simp only [map_sum, map_smul, Matrix.sum_apply, Matrix.smul_apply, smul_eq_mul]
    have h2 : ∀ i j, Φ (single i j 1) a b = ∑ l, star (B l (i, a)) * B l (j, b) := fun i j => by
      have := congrFun (congrFun hB (i, a)) (j, b)
      simpa [choiMatrix, Matrix.mul_apply] using this
    rw [h1]
    simp only [h2, Matrix.sum_apply, Matrix.mul_apply, conjTranspose_apply, Matrix.of_apply, star_star, Finset.mul_sum, Finset.sum_mul]
    have h3 : ∀ i, ∑ j, ∑ l, A i j * (star (B l (i, a)) * B l (j, b)) =
        ∑ l, ∑ j, A i j * (star (B l (i, a)) * B l (j, b)) := fun i => Finset.sum_comm
    simp only [h3]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun l _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun i _ => by ring
  tfae_have 4 → 3 := fun ⟨V, hV⟩ k => amp_kraus hV k
  tfae_have 3 → 1 := fun h => h N
  tfae_finish

end Thousand.Choi
