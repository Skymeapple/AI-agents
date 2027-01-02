import Mathlib

/-!
# Kaplansky's zero-divisor conjecture: OpenAI's counterexample refutes the registry's statement

OpenAI, `openai/math/lean/ComparatorChallenges/TorsionFreeZeroDivisors.lean`, `main`: a finitely
presented torsion-free group `G` with a finite 2-dimensional `K(G,1)`, and nonzero
`α, β ∈ 𝔽₂[G]` with `αβ = 0`.

formal-conjectures, `Wikipedia/Kaplansky.lean` (commit `017f9f7`, marked solved citing OpenAI):
`zero_divisor_conjecture`. It is false that every group algebra `K[G]` of a torsion-free group
(`Monoid.IsTorsionFree`: only `1` has finite order) over a field has no zero divisors.

The bridge only needs OpenAI's torsion-freeness, which is the registry's (`isTorsionFree_of`), and
the zero divisors. The topological "Moreover" clause is not used.
-/

namespace GAOStudy.KaplanskyBridge

/- OpenAI, verbatim. -/
namespace OAI

def TorsionFree (G : Type) [Group G] : Prop :=
  ∀ (g : G) (n : ℕ), 0 < n → g ^ n = 1 → g = 1

def HasFiniteTwoDimensionalClassifyingSpace (G : Type) [Group G] : Prop :=
  ∃ (X : Type) (topX : TopologicalSpace X),
    letI : TopologicalSpace X := topX
    ∃ (_hausdorff : T2Space X) (_connected : PathConnectedSpace X)
      (cw : Topology.CWComplex (Set.univ : Set X)),
      letI : Topology.CWComplex (Set.univ : Set X) := cw
      Topology.CWComplex.Finite (Set.univ : Set X) ∧
      (∀ n : ℕ, 2 < n → IsEmpty (Topology.CWComplex.cell (Set.univ : Set X) n)) ∧
      Nonempty (Topology.CWComplex.cell (Set.univ : Set X) 2) ∧
      ∃ (x : X), Nonempty (G ≃* FundamentalGroup X x) ∧
        ∃ (E : Type) (topE : TopologicalSpace E),
          letI : TopologicalSpace E := topE
          ContractibleSpace E ∧
          ∃ p : E → X, IsCoveringMap p ∧ Function.Surjective p

def MainTheorem : Prop :=
  ∃ (G : Type) (inst : Group G),
    letI : Group G := inst
    Group.IsFinitelyPresented G ∧ TorsionFree G ∧
    HasFiniteTwoDimensionalClassifyingSpace G ∧
    ∃ α β : MonoidAlgebra (ZMod 2) G, α ≠ 0 ∧ β ≠ 0 ∧ α * β = 0

end OAI

/- formal-conjectures, `FormalConjecturesForMathlib/GroupTheory/Torsion.lean`, verbatim. -/
def FC.Monoid.IsTorsionFree (G : Type*) [Monoid G] : Prop :=
  ∀ g : G, g ≠ 1 → ¬IsOfFinOrder g

theorem isTorsionFree_of {G : Type} [Group G] (h : OAI.TorsionFree G) :
    FC.Monoid.IsTorsionFree G := by
  intro g hg hfin
  obtain ⟨n, hn, hpow⟩ := hfin.exists_pow_eq_one
  exact hg (h g n hn hpow)

/-- OpenAI's group refutes Kaplansky's zero-divisor conjecture. The statement is the registry's
`zero_divisor_conjecture`, word for word (with the registry's `Monoid.IsTorsionFree`). -/
theorem fc_zero_divisor_of_oai (h : OAI.MainTheorem) :
    ¬ ∀ (K : Type) [Field K] (G : Type) [Group G], FC.Monoid.IsTorsionFree G →
      NoZeroDivisors (MonoidAlgebra K G) := by
  intro hall
  obtain ⟨G, inst, -, htf, -, α, β, hα, hβ, hαβ⟩ := h
  letI : Group G := inst
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have := hall (ZMod 2) G (isTorsionFree_of htf)
  rcases this.eq_zero_or_eq_zero_of_mul_eq_zero hαβ with h0 | h0
  · exact hα h0
  · exact hβ h0

/-- The registry's `counter_zero_divisor_conjecture`, word for word. -/
theorem fc_counter_zero_divisor_of_oai (h : OAI.MainTheorem) :
    ∃ (G : Type) (_ : Group G) (_ : FC.Monoid.IsTorsionFree G) (_ : Group.IsFinitelyPresented G)
      (α β : MonoidAlgebra (ZMod 2) G), α ≠ 0 ∧ β ≠ 0 ∧ α * β = 0 := by
  obtain ⟨G, inst, hfp, htf, -, α, β, hα, hβ, hαβ⟩ := h
  exact ⟨G, inst, isTorsionFree_of htf, hfp, α, β, hα, hβ, hαβ⟩

end GAOStudy.KaplanskyBridge
