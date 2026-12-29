import Mathlib

/-!
# Erdős #1150 (Littlewood polynomials): OpenAI's statement implies the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/AsymptoticallyMinimalLittlewood.lean` (family 076),
`MainStatement`: for every `η > 0` and all large `N` there are signs `ε₀, …, ε_{N-1} ∈ {±1}` with
`|Σ εₖ zᵏ| ≤ (1 + η)√N` on the unit circle.

formal-conjectures, `ErdosProblems/1150.lean`, `erdos_1150` (commit `017f9f7`, marked solved
citing OpenAI): there is no `c > 0` such that, for all large `n`, every `±1` polynomial of degree
`n` has `max_{|z|=1} |P(z)| > (1 + c)√n`.

Both are copied word for word. `fc_erdos_1150_of_oai` proves OpenAI ⇒ registry. Take `η = c/2`
and `N = n + 1`, turn the signs into a polynomial of degree `n`, and use
`(1 + c/2)√(n+1) ≤ (1 + c)√n` for large `n`.
-/

open Polynomial

namespace GAOStudy.Erdos1150Bridge

/- OpenAI, verbatim. -/
namespace OAI

def littlewoodValue {N : ℕ} (ε : Fin N → ℝ) (z : ℂ) : ℂ :=
  ∑ k : Fin N, (ε k : ℂ) * z ^ (k : ℕ)

def IsRealSigning {N : ℕ} (ε : Fin N → ℝ) : Prop :=
  ∀ k, ε k = -1 ∨ ε k = 1

def MainStatement : Prop :=
  ∀ η : ℝ, 0 < η → ∃ N₀ : ℕ, 1 ≤ N₀ ∧ ∀ N : ℕ, N₀ ≤ N →
    ∃ ε : Fin N → ℝ, IsRealSigning ε ∧
      ∀ z : ℂ, ‖z‖ = 1 → ‖littlewoodValue ε z‖ ≤ (1 + η) * Real.sqrt N

end OAI

/- formal-conjectures, verbatim. -/
namespace FC

def erdos_1150 : Prop :=
    ¬ ∃ c > 0, ∀ᶠ n in Filter.atTop,
      ∀ P : ℂ[X],  (∀ i ≤ P.natDegree, P.coeff i = - 1 ∨ P.coeff i = 1) → P.natDegree = n →
        ⨆ z : Metric.sphere (0 : ℂ) 1, ‖P.eval (z : ℂ)‖ > (1 + c) * Real.sqrt n

end FC

/-- The polynomial with coefficients `ε`. -/
noncomputable def poly {N : ℕ} (ε : Fin N → ℝ) : ℂ[X] := ∑ k : Fin N, C (ε k : ℂ) * X ^ (k : ℕ)

theorem coeff_poly {N : ℕ} (ε : Fin N → ℝ) (i : ℕ) :
    (poly ε).coeff i = if h : i < N then (ε ⟨i, h⟩ : ℂ) else 0 := by
  classical
  simp only [poly, finsetSum_coeff, coeff_C_mul_X_pow]
  split_ifs with h
  · rw [Finset.sum_eq_single ⟨i, h⟩]
    · simp
    · intro b _ hb
      rw [if_neg]
      intro hi
      exact hb (Fin.ext hi.symm)
    · simp
  · refine Finset.sum_eq_zero fun b _ => ?_
    rw [if_neg]
    intro hi
    exact h (hi ▸ b.2)

theorem eval_poly {N : ℕ} (ε : Fin N → ℝ) (z : ℂ) :
    (poly ε).eval z = OAI.littlewoodValue ε z := by
  simp [poly, OAI.littlewoodValue, eval_finsetSum]

/-- For `c > 0` and all large `n`, `(1 + c/2)√(n+1) ≤ (1 + c)√n`. -/
theorem eventually_sqrt_le {c : ℝ} (hc : 0 < c) :
    ∀ᶠ n : ℕ in Filter.atTop, (1 + c / 2) * Real.sqrt (n + 1) ≤ (1 + c) * Real.sqrt n := by
  have hδ : 0 < (1 + c) ^ 2 - (1 + c / 2) ^ 2 := by nlinarith
  obtain ⟨M, hM⟩ := exists_nat_gt ((1 + c / 2) ^ 2 / ((1 + c) ^ 2 - (1 + c / 2) ^ 2))
  filter_upwards [Filter.eventually_ge_atTop M] with n hn
  have hn' : (1 + c / 2) ^ 2 ≤ n * ((1 + c) ^ 2 - (1 + c / 2) ^ 2) := by
    have : (1 + c / 2) ^ 2 / ((1 + c) ^ 2 - (1 + c / 2) ^ 2) ≤ n :=
      hM.le.trans (by exact_mod_cast hn)
    rwa [div_le_iff₀ hδ] at this
  have h0 : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  apply (pow_le_pow_iff_left₀ (by positivity) (by positivity) two_ne_zero).1
  rw [mul_pow, mul_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt h0]
  nlinarith

/-- OpenAI's Littlewood statement implies the registry's `erdos_1150`. -/
theorem fc_erdos_1150_of_oai (h : OAI.MainStatement) : FC.erdos_1150 := by
  rintro ⟨c, hc, hev⟩
  obtain ⟨N₀, -, hN₀⟩ := h (c / 2) (by positivity)
  obtain ⟨n, ⟨hbig, hsq⟩, hn⟩ :=
    ((hev.and (eventually_sqrt_le hc)).and (Filter.eventually_ge_atTop N₀)).exists
  obtain ⟨ε, hε, hbound⟩ := hN₀ (n + 1) (by omega)
  -- The polynomial and its degree.
  have hcoeff_le : ∀ i, n < i → (poly ε).coeff i = 0 := by
    intro i hi
    rw [coeff_poly, dif_neg (by omega)]
  have hlead : (poly ε).coeff n ≠ 0 := by
    rw [coeff_poly, dif_pos (by omega)]
    rcases hε ⟨n, by omega⟩ with h1 | h1 <;> simp [h1]
  have hdeg : (poly ε).natDegree = n := by
    apply le_antisymm
    · exact natDegree_le_iff_coeff_eq_zero.2 fun i hi => hcoeff_le i (by exact_mod_cast hi)
    · exact le_natDegree_of_ne_zero hlead
  have hcoeffs : ∀ i ≤ (poly ε).natDegree, (poly ε).coeff i = -1 ∨ (poly ε).coeff i = 1 := by
    intro i hi
    rw [hdeg] at hi
    rw [coeff_poly, dif_pos (by omega)]
    rcases hε ⟨i, by omega⟩ with h1 | h1 <;> simp [h1]
  have hgt := hbig (poly ε) hcoeffs hdeg
  haveI : Nonempty (Metric.sphere (0 : ℂ) 1) := ⟨⟨1, by simp⟩⟩
  have hle : ⨆ z : Metric.sphere (0 : ℂ) 1, ‖(poly ε).eval (z : ℂ)‖ ≤
      (1 + c / 2) * Real.sqrt ((n + 1 : ℕ) : ℝ) := by
    refine ciSup_le fun z => ?_
    rw [eval_poly]
    exact hbound z (by simp)
  push_cast at hle
  linarith

end GAOStudy.Erdos1150Bridge
