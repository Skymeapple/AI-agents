import Mathlib

/-!
# Comparator challenge for this project's own theorems

The trusted side of a Comparator check: the definitions and the statements, with `sorry`
proofs. `comparator.json` asks Comparator to confirm that module `GAOStudy` proves these exact
statements (same names, same types, the same definitions) using only the three standard
axioms, checked by both the Lean kernel and nanoda. The definitions repeat those in
`GAOStudy/DigitSumDensity.lean` and `GAOStudy/Ramsey183Explicit.lean` word for word. A reader
who trusts this file needs to read nothing else.
-/

open Filter
open scoped Pointwise Topology

namespace GAOStudy.DigitSums

/-- Naturals all of whose base-`p` digits lie in `D`. -/
def digitSet (p : ℕ) (D : Finset ℕ) : Set ℕ := {x | (Nat.digits p x).toFinset ⊆ D}

open Classical in
/-- `Set.partialDensity` of formal-conjectures, specialised to `ℕ` and `A = univ`. -/
noncomputable def partialDensity (S : Set ℕ) (b : ℕ) : ℝ :=
  ((S ∩ Set.univ) ∩ Set.Iio b).ncard / (Set.univ ∩ Set.Iio b).ncard

/-- `Set.lowerDensity` of formal-conjectures, specialised to `ℕ` and `A = univ`. -/
noncomputable def lowerDensity (S : Set ℕ) : ℝ := atTop.liminf (partialDensity S)

theorem lowerDensity_digitSet_add_eq_zero {p q : ℕ} {D E : Finset ℕ} {d e : ℕ} (hp : 2 ≤ p)
    (hq : 2 ≤ q) (hd : ∀ x ∈ D, x ≤ d) (he : ∀ x ∈ E, x ≤ e)
    (hθ : (d : ℝ) / ((p : ℝ) - 1) + (e : ℝ) / ((q : ℝ) - 1) < 1) :
    lowerDensity (digitSet p D + digitSet q E) = 0 := sorry

theorem erdos_125_lowerDensity :
    lowerDensity (digitSet 3 {0, 1} + digitSet 4 {0, 1}) = 0 := sorry

theorem base3_base7_lowerDensity :
    lowerDensity (digitSet 3 {0, 1} + digitSet 7 {0, 1, 2}) = 0 := sorry

theorem lowerDensity_sum_digitSet_eq_zero {n : ℕ} {p : Fin n → ℕ} {D : Fin n → Finset ℕ}
    {d : Fin n → ℕ} (hp : ∀ i, 2 ≤ p i) (hd : ∀ i, ∀ x ∈ D i, x ≤ d i)
    (hθ : ∑ i, (d i : ℝ) / ((p i : ℝ) - 1) < 1) :
    lowerDensity (∑ i, digitSet (p i) (D i)) = 0 := sorry

theorem base4567_lowerDensity :
    lowerDensity (digitSet 4 {0, 1} + digitSet 5 {0, 1} + digitSet 6 {0, 1} +
      digitSet 7 {0, 1}) = 0 := sorry

end GAOStudy.DigitSums

namespace GAOStudy.Ramsey183

/-- The base of the explicit lower bound in `erdos_problem_183_explicit`. -/
noncomputable def explicitBase (k : ℕ) : ℝ :=
  (1 / (6 * Real.exp 38)) * (k : ℝ) ^ ((1 : ℝ) / 3) / Real.log (k : ℝ)

theorem explicitBound_lt_one {k : ℕ} (hk2 : 2 ≤ k) (hk : k ≤ 10 ^ 51) :
    explicitBase k ^ k < 1 := sorry

end GAOStudy.Ramsey183

namespace GAOStudy.ISPBridge

/-! ## Anthropic's statement, verbatim -/

namespace Statement

/-- The Hilbert space of square-summable complex sequences. -/
abbrev L2 : Type := ↥(lp (fun _ : ℕ => ℂ) 2)

/-- Theorem 1.1 of the paper: on `ℓ²(ℕ, ℂ)` there is a bounded operator whose only closed
invariant subspaces are `⊥` and `⊤`. -/
def OnL2 : Prop := ∃ T : L2 →L[ℂ] L2, ∀ M : Submodule ℂ L2,
    IsClosed (M : Set L2) → (∀ x ∈ M, T x ∈ M) → M = ⊥ ∨ M = ⊤

end Statement

/-! ## OpenAI's statement, verbatim -/

namespace Hyperinvariant

universe u

section

variable {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

def commutant (T : H →L[ℂ] H) : Subalgebra ℂ (H →L[ℂ] H) :=
  Subalgebra.centralizer ℂ ({T} : Set (H →L[ℂ] H))

def TransitiveCommutant (T : H →L[ℂ] H) : Prop :=
  ∀ K : Submodule ℂ H, IsClosed (K : Set H) →
    (∀ A : H →L[ℂ] H, A * T = T * A → ∀ x ∈ K, A x ∈ K) →
    K = ⊥ ∨ K = ⊤

@[implicit_reducible] def strongOperatorTopology : TopologicalSpace (H →L[ℂ] H) :=
  TopologicalSpace.induced (fun A : H →L[ℂ] H => (fun x : H => A x)) inferInstance

def FullClaim : Prop :=
  ∃ T : H →L[ℂ] H, T ≠ 0 ∧
    Tendsto (fun n : ℕ => ‖T ^ n‖ ^ (1 / (n : ℝ))) atTop (𝓝 0) ∧
    TransitiveCommutant T ∧ commutant T ≠ ⊤ ∧
    @IsClosed (H →L[ℂ] H) strongOperatorTopology (commutant T : Set (H →L[ℂ] H))

end

end Hyperinvariant

open Statement Hyperinvariant

section General

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

theorem commutant_isClosed_sot (T : H →L[ℂ] H) :
    @IsClosed (H →L[ℂ] H) strongOperatorTopology (commutant T : Set (H →L[ℂ] H)) := sorry

end General

theorem onL2_bridge (h : OnL2) :
    ∃ T : L2 →L[ℂ] L2, T ≠ 0 ∧ TransitiveCommutant T ∧ commutant T ≠ ⊤ ∧
      @IsClosed (L2 →L[ℂ] L2) strongOperatorTopology (commutant T : Set (L2 →L[ℂ] L2)) := sorry

theorem fullClaim_of_quasinilpotent
    (h : ∃ T : L2 →L[ℂ] L2,
      (∀ M : Submodule ℂ L2, IsClosed (M : Set L2) → (∀ x ∈ M, T x ∈ M) → M = ⊥ ∨ M = ⊤) ∧
      Tendsto (fun n : ℕ => ‖T ^ n‖ ^ (1 / (n : ℝ))) atTop (𝓝 0)) :
    FullClaim (H := L2) := sorry

end GAOStudy.ISPBridge

namespace GAOStudy.Quasinilpotent

section Ring

variable {A : Type*} [NormedRing A] [NormOneClass A]

theorem tendsto_norm_pow_root_zero_of_nilpotent_approx (T : A)
    (h : ∀ η > 0, ∃ N : A, ∃ d : ℕ, 0 < d ∧ N ^ d = 0 ∧ ‖N‖ ≤ 1 ∧ ‖T - N‖ ≤ 1 ∧
      2 ^ d * ‖T - N‖ ≤ η ^ d) :
    Tendsto (fun n : ℕ => ‖T ^ n‖ ^ (1 / (n : ℝ))) atTop (𝓝 0) := sorry

end Ring

section L2

open GAOStudy.ISPBridge GAOStudy.ISPBridge.Statement GAOStudy.ISPBridge.Hyperinvariant

theorem fullClaim_of_noInvariant_of_nilpotent_approx (T : L2 →L[ℂ] L2)
    (hT : ∀ M : Submodule ℂ L2, IsClosed (M : Set L2) → (∀ x ∈ M, T x ∈ M) → M = ⊥ ∨ M = ⊤)
    (h : ∀ η > 0, ∃ N : L2 →L[ℂ] L2, ∃ d : ℕ, 0 < d ∧ N ^ d = 0 ∧ ‖N‖ ≤ 1 ∧ ‖T - N‖ ≤ 1 ∧
      2 ^ d * ‖T - N‖ ≤ η ^ d) :
    FullClaim (H := L2) := sorry

end L2

end GAOStudy.Quasinilpotent
