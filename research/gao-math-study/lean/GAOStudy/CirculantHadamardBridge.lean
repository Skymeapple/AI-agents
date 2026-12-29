import Mathlib

/-!
# Circulant Hadamard conjecture: OpenAI's classification implies the registry's statement

OpenAI, `openai/math/lean/ComparatorChallenges/CirculantHadamard.lean`,
`exists_iff_order_one_or_four`: for `n > 0`, a real `±1` circulant matrix with `HHᵀ = n·I`
exists iff `n = 1` or `n = 4`. OpenAI's circulant convention is `H i j = h (j - i)`.

formal-conjectures, `Arxiv/2402.13202/CirculantHadamard.lean` (commit `017f9f7`, marked solved
citing OpenAI): `circulant_hadamard_conjecture`. If `Matrix.circulant v` is Hadamard in the sense
`Hadamard.IsHadamard'` (`±1` entries and `MᵀM = n`), then `n ≤ 4`. Mathlib's convention is
`circulant v i j = v (i - j)`.

The two conventions differ by a transpose: `H := Mᵀ` is circulant in OpenAI's sense with the same
generator, and `HHᵀ = MᵀM`.
-/

namespace GAOStudy.CirculantHadamardBridge

/- OpenAI, verbatim. -/
namespace OAI

universe u

def IsSign {R : Type u} [One R] [Neg R] (x : R) : Prop :=
  x = 1 ∨ x = -1

abbrev RealMatrix (n : ℕ) := Matrix (Fin n) (Fin n) ℝ

def IsCirculant {n : ℕ} (H : RealMatrix n) : Prop :=
  ∃ h : Fin n → ℝ, ∀ i j, H i j = h (j - i)

def IsSignHadamard {n : ℕ} (H : RealMatrix n) : Prop :=
  (∀ i j, IsSign (H i j)) ∧
    H * H.transpose = (n : ℝ) • (1 : RealMatrix n)

def ExistsRealCirculantHadamard (n : ℕ) : Prop :=
  ∃ H : RealMatrix n, IsCirculant H ∧ IsSignHadamard H

def MainStatement : Prop := ∀ (n : ℕ) (_hn : 0 < n),
    ExistsRealCirculantHadamard n ↔ n = 1 ∨ n = 4

end OAI

/- formal-conjectures, `FormalConjectures/Wikipedia/Hadamard.lean`, verbatim. -/
namespace FC.Hadamard

def IsHadamard' {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) : Prop :=
    (∀ (i j : Fin n), M i j ∈ ({1, -1} : Finset ℝ)) ∧
    M.transpose * M = ↑n

end FC.Hadamard

/-- OpenAI's classification implies the registry's circulant Hadamard conjecture (statement word
for word). -/
theorem fc_circulant_hadamard_of_oai (h : OAI.MainStatement) {n : ℕ} (v : Fin n → ℝ)
    (hv : FC.Hadamard.IsHadamard' (Matrix.circulant v)) : n ≤ 4 := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · omega
  have hex : OAI.ExistsRealCirculantHadamard n := by
    refine ⟨(Matrix.circulant v).transpose, ⟨v, fun i j => ?_⟩, fun i j => ?_, ?_⟩
    · simp [Matrix.circulant_apply]
    · have := hv.1 j i
      simp only [Finset.mem_insert, Finset.mem_singleton] at this
      simpa [OAI.IsSign, Matrix.circulant_apply] using this
    · rw [Matrix.transpose_transpose, hv.2, Nat.cast_smul_eq_nsmul ℝ, nsmul_one]
  rcases (h n hn).1 hex with rfl | rfl <;> norm_num

end GAOStudy.CirculantHadamardBridge
