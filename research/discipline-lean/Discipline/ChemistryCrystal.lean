import Mathlib

/-! # The crystallographic restriction (22) -/

namespace Discipline.Crystal

open Matrix

section matrices

variable {n : Type*} [Fintype n] [DecidableEq n]

theorem sum_sq_sub_one {M : Matrix n n ℝ} (hM : Mᵀ * M = 1) :
    ∑ i, ∑ j, (M i j - (1 : Matrix n n ℝ) i j) ^ 2 = 2 * (Fintype.card n - M.trace) := by
  have h : ∑ i, ∑ j, (M i j - (1 : Matrix n n ℝ) i j) ^ 2 = ((M - 1)ᵀ * (M - 1)).trace := by
    simp only [trace, diag, Matrix.mul_apply, Matrix.transpose_apply, Matrix.sub_apply]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
  have h2 : (M - 1)ᵀ * (M - 1) = (1 + 1) - (Mᵀ + M) := by
    rw [transpose_sub, transpose_one, sub_mul, mul_sub, mul_sub, hM]; simp; abel
  rw [h, h2, trace_sub, trace_add, trace_add, trace_transpose, trace_one]
  ring

/-- The trace of an orthogonal matrix is at most the dimension. -/
theorem trace_le {M : Matrix n n ℝ} (hM : Mᵀ * M = 1) : M.trace ≤ Fintype.card n := by
  have h := sum_sq_sub_one hM
  have : 0 ≤ ∑ i, ∑ j, (M i j - (1 : Matrix n n ℝ) i j) ^ 2 :=
    Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => sq_nonneg _
  linarith

/-- Only the identity reaches the bound. -/
theorem eq_one_of_trace {M : Matrix n n ℝ} (hM : Mᵀ * M = 1) (h : M.trace = Fintype.card n) :
    M = 1 := by
  have h1 := sum_sq_sub_one hM
  rw [h, sub_self, mul_zero, Finset.sum_eq_zero_iff_of_nonneg fun i _ =>
    Finset.sum_nonneg fun j _ => sq_nonneg _] at h1
  ext i j
  have h2 := (Finset.sum_eq_zero_iff_of_nonneg fun j _ => sq_nonneg _).1 (h1 i (Finset.mem_univ _)) j
    (Finset.mem_univ _)
  exact sub_eq_zero.1 (pow_eq_zero_iff two_ne_zero |>.1 h2)

theorem orth_sq {M : Matrix n n ℝ} (hM : Mᵀ * M = 1) : (M ^ 2)ᵀ * M ^ 2 = 1 := by
  rw [transpose_pow, pow_two, pow_two, mul_assoc, ← mul_assoc Mᵀ M M, hM, one_mul, hM]

/-- A plane rotation matrix with integer trace has order 1, 2, 3, 4 or 6. -/
theorem order_two {M : Matrix (Fin 2) (Fin 2) ℝ} (hM : Mᵀ * M = 1) (hd : M.det = 1) {m : ℤ}
    (ht : M.trace = m) : ∃ k ∈ ({1, 2, 3, 4, 6} : Finset ℕ), M ^ k = 1 := by
  have ch : M ^ 2 = (m : ℝ) • M - 1 := by
    rw [← ht]
    have hd' := hd
    rw [det_fin_two] at hd'
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [pow_two, Matrix.mul_apply, Fin.sum_univ_two, trace_fin_two] <;>
      first | linear_combination -hd' | linear_combination (0 : ℝ) * hd'
  have t2 : (M ^ 2).trace = (m : ℝ) ^ 2 - 2 := by
    rw [ch, trace_sub, trace_smul, ht, trace_one]; simp; ring
  have b := trace_le (orth_sq hM)
  rw [t2] at b
  simp only [Fintype.card_fin] at b
  have b' : m ^ 2 ≤ 4 := by exact_mod_cast (by push_cast at b; linarith : (m : ℝ) ^ 2 ≤ 4)
  have l : -2 ≤ m := by nlinarith
  have u : m ≤ 2 := by nlinarith
  interval_cases m
  · exact ⟨2, by simp, eq_one_of_trace (orth_sq hM) (by rw [t2]; norm_num)⟩
  · refine ⟨3, by simp, ?_⟩
    rw [pow_succ, ch, sub_mul, smul_mul_assoc, ← pow_two, ch]; push_cast; simp
  · refine ⟨4, by simp, ?_⟩
    rw [show 4 = 2 * 2 from rfl, pow_mul, ch]; simp
  · refine ⟨6, by simp, ?_⟩
    have h3 : M ^ 3 = -1 := by
      rw [pow_succ, ch, sub_mul, smul_mul_assoc, ← pow_two, ch]; push_cast; simp
    rw [show 6 = 3 * 2 from rfl, pow_mul, h3]; simp
  · exact ⟨1, by simp, by rw [pow_one]; exact eq_one_of_trace hM (by rw [ht]; norm_num)⟩

/-- Cayley-Hamilton for 3 × 3 matrices. -/
theorem cayley_three (M : Matrix (Fin 3) (Fin 3) ℝ) :
    M ^ 3 = M.trace • M ^ 2 - M.adjugate.trace • M + M.det • (1 : Matrix (Fin 3) (Fin 3) ℝ) := by
  rw [adjugate_fin_three, det_fin_three]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [pow_succ, Matrix.mul_apply, Fin.sum_univ_three, trace_fin_three] <;> ring

/-- A space rotation matrix with integer trace has order 1, 2, 3, 4 or 6. -/
theorem order_three {M : Matrix (Fin 3) (Fin 3) ℝ} (hM : Mᵀ * M = 1) (hd : M.det = 1) {m : ℤ}
    (ht : M.trace = m) : ∃ k ∈ ({1, 2, 3, 4, 6} : Finset ℕ), M ^ k = 1 := by
  have hadj : M.adjugate = Mᵀ := by
    have h1 : M.adjugate * M = 1 := by rw [adjugate_mul, hd, one_smul]
    have h2 : M * Mᵀ = 1 := mul_eq_one_comm.1 hM
    calc M.adjugate = M.adjugate * (M * Mᵀ) := by rw [h2, mul_one]
      _ = Mᵀ := by rw [← mul_assoc, h1, one_mul]
  have ch : M ^ 3 = (m : ℝ) • M ^ 2 - (m : ℝ) • M + 1 := by
    have := cayley_three M
    rwa [hadj, trace_transpose, ht, hd, one_smul] at this
  have t2 : (M ^ 2).trace = (m : ℝ) ^ 2 - 2 * m := by
    have h : (M ^ 2).trace = M.trace ^ 2 - 2 * M.adjugate.trace := by
      rw [adjugate_fin_three]
      simp [pow_two, Matrix.mul_apply, Fin.sum_univ_three, trace_fin_three]; ring
    rw [h, hadj, trace_transpose, ht]
  have b := trace_le (orth_sq hM)
  rw [t2] at b
  simp only [Fintype.card_fin] at b
  have b' : m ^ 2 - 2 * m ≤ 3 := by exact_mod_cast (by push_cast at b; linarith : (m : ℝ) ^ 2 - 2 * m ≤ 3)
  have l : -1 ≤ m := by nlinarith
  have u : m ≤ 3 := by nlinarith
  interval_cases m
  · exact ⟨2, by simp, eq_one_of_trace (orth_sq hM) (by rw [t2]; norm_num)⟩
  · refine ⟨3, by simp, ?_⟩
    rw [ch]; simp
  · refine ⟨4, by simp, ?_⟩
    have h3 : M ^ 3 = M ^ 2 - M + 1 := by rw [ch]; simp
    rw [pow_succ, h3, add_mul, sub_mul, ← pow_succ, h3, one_mul, ← pow_two]; abel
  · refine ⟨6, by simp, ?_⟩
    have h3 : M ^ 3 = (2 : ℝ) • M ^ 2 - (2 : ℝ) • M + 1 := by rw [ch]; simp
    have h4 : M ^ 4 = (2 : ℝ) • M ^ 2 - (3 : ℝ) • M + (2 : ℝ) • 1 := by
      rw [pow_succ, h3, add_mul, sub_mul, smul_mul_assoc, smul_mul_assoc, ← pow_succ, h3, one_mul,
        ← pow_two]
      module
    have h5 : M ^ 5 = M ^ 2 - (2 : ℝ) • M + (2 : ℝ) • 1 := by
      rw [pow_succ, h4, add_mul, sub_mul, smul_mul_assoc, smul_mul_assoc, smul_mul_assoc, ← pow_succ,
        h3, one_mul, ← pow_two]
      module
    rw [pow_succ, h5, add_mul, sub_mul, smul_mul_assoc, smul_mul_assoc, ← pow_succ,
        h3, one_mul, ← pow_two]
    module
  · exact ⟨1, by simp, by rw [pow_one]; exact eq_one_of_trace hM (by rw [ht]; norm_num)⟩

end matrices

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

/-- A linear map that preserves a lattice has integer trace. -/
theorem trace_int (L : Submodule ℤ E) [DiscreteTopology L] [IsZLattice ℝ L] (f : E →ₗ[ℝ] E)
    (hf : ∀ x ∈ L, f x ∈ L) : ∃ m : ℤ, LinearMap.trace ℝ E f = m := by
  have : Module.Free ℤ L := ZLattice.module_free ℝ L
  have : Module.Finite ℤ L := ZLattice.module_finite ℝ L
  let b := Module.Free.chooseBasis ℤ L
  let B := b.ofZLatticeBasis ℝ L
  refine ⟨∑ i, b.repr ⟨f (b i), hf _ (b i).2⟩ i, ?_⟩
  rw [LinearMap.trace_eq_matrix_trace ℝ B, trace, Int.cast_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [diag_apply, LinearMap.toMatrix_apply, Module.Basis.ofZLatticeBasis_apply]
  exact Module.Basis.ofZLatticeBasis_repr_apply ℝ L b ⟨f (b i), hf _ (b i).2⟩ i

/-- Entry 22, **crystallographic restriction**: let `L` be a lattice in a Euclidean space of dimension
2 or 3 (a discrete subgroup that spans the space) and `g` a rotation (a linear isometry of
determinant 1) that maps `L` into itself. If `g` has finite order `n`, then `n` is 1, 2, 3, 4 or 6.
(Finite order is in fact automatic.) -/
theorem crystallographic_restriction (hdim : Module.finrank ℝ E = 2 ∨ Module.finrank ℝ E = 3) (L : Submodule ℤ E)
    [DiscreteTopology L] [IsZLattice ℝ L] (g : E ≃ₗᵢ[ℝ] E)
    (hdet : LinearMap.det (g.toLinearEquiv : E →ₗ[ℝ] E) = 1) (hL : ∀ x ∈ L, g x ∈ L) :
    orderOf g ∈ ({1, 2, 3, 4, 6} : Finset ℕ) := by
  obtain ⟨m, hm⟩ := trace_int L (g.toLinearEquiv : E →ₗ[ℝ] E) hL
  have key : ∀ d : ℕ, Module.finrank ℝ E = d → (∀ M : Matrix (Fin d) (Fin d) ℝ, Mᵀ * M = 1 → M.det = 1 →
      M.trace = m → ∃ k ∈ ({1, 2, 3, 4, 6} : Finset ℕ), M ^ k = 1) →
      ∃ k ∈ ({1, 2, 3, 4, 6} : Finset ℕ), g ^ k = 1 := by
    intro d hd H
    subst hd
    let b := stdOrthonormalBasis ℝ E
    let Φ := LinearMap.toMatrixAlgEquiv b.toBasis
    have hpow : ∀ k : ℕ, ((g ^ k).toLinearEquiv : E →ₗ[ℝ] E) = (g.toLinearEquiv : E →ₗ[ℝ] E) ^ k := by
      intro k
      ext x
      induction k generalizing x with
      | zero => simp
      | succ k ih =>
        rw [pow_succ, pow_succ]
        exact ih (g x)
    have entry : ∀ i j, Φ (g.toLinearEquiv : E →ₗ[ℝ] E) i j = inner ℝ (b i) (g (b j)) := fun i j => by
      change LinearMap.toMatrixAlgEquiv b.toBasis _ i j = _
      rw [LinearMap.toMatrixAlgEquiv_apply, OrthonormalBasis.coe_toBasis,
        OrthonormalBasis.coe_toBasis_repr_apply, OrthonormalBasis.repr_apply_apply]
      rfl
    obtain ⟨k, hk, hMk⟩ := H (Φ (g.toLinearEquiv : E →ₗ[ℝ] E)) (by
      ext i j
      rw [Matrix.mul_apply]
      simp only [Matrix.transpose_apply, entry]
      have h1 := b.sum_inner_mul_inner (g (b i)) (g (b j))
      rw [g.inner_map_map, orthonormal_iff_ite.1 b.orthonormal i j] at h1
      rw [Matrix.one_apply, ← h1]
      exact Finset.sum_congr rfl fun k _ => by rw [real_inner_comm]) (by
      rw [← hdet]; exact LinearMap.det_toMatrix b.toBasis _) (by
      rw [← hm]; exact (LinearMap.trace_eq_matrix_trace ℝ b.toBasis _).symm)
    refine ⟨k, hk, ?_⟩
    rw [← map_pow, ← hpow, ← map_one Φ] at hMk
    have := Φ.injective hMk
    ext x
    exact LinearMap.congr_fun this x
  obtain ⟨k, hk, h⟩ : ∃ k ∈ ({1, 2, 3, 4, 6} : Finset ℕ), g ^ k = 1 := by
    rcases hdim with h | h
    · exact key 2 h fun M a b c => order_two a b c
    · exact key 3 h fun M a b c => order_three a b c
  have hdvd := orderOf_dvd_of_pow_eq_one h
  have h6 : ∀ k ∈ ({1, 2, 3, 4, 6} : Finset ℕ), ∀ d ∈ k.divisors, d ∈ ({1, 2, 3, 4, 6} : Finset ℕ) := by
    decide
  refine h6 k hk _ (Nat.mem_divisors.2 ⟨hdvd, ?_⟩)
  rintro rfl
  simp at hk

end Discipline.Crystal
