import Mathlib

/-!
# Zariski cancellation: OpenAI's counterexample refutes the registry's statement

OpenAI, `openai/math/lean/ComparatorChallenges/ComplexCancellation.lean` (family 236),
`MainStatement`: an explicit hypersurface ring `A = ℂ[p,s,u,F,J]/(H)` is a finitely generated
domain of Krull dimension `4`, with `A[X] ≅ ℂ[x₁,…,x₅]` but `A ≇ ℂ[x₁,…,x₄]`.

formal-conjectures, `Arxiv/2208.14736/ZariskiCancellation.lean` (commit `017f9f7`, both marked
solved citing OpenAI):
* `zariski_cancellation_problem`: polynomial rings over fields of characteristic `0` are not all
  cancellative;
* `…variants.false_complex_four`: `ℂ[x₁,…,x₄]` is not cancellative.

Both are copied word for word. The registry's statements are the types of the bridge theorems
(universe-polymorphic in `B`, as in the registry; the proof lifts `A` with `ULift`). The proof uses
`finSuccEquiv` for `ℂ[x₁,…,x₄][X] ≅ ℂ[x₁,…,x₅]`.
-/

open Polynomial

namespace GAOStudy.ZariskiBridge

/- OpenAI, verbatim. -/
namespace OAI

noncomputable section

abbrev P := MvPolynomial (Fin 5) ℂ
def p : P := MvPolynomial.X 0
def s : P := MvPolynomial.X 1
def u : P := MvPolynomial.X 2
def F : P := MvPolynomial.X 3
def J : P := MvPolynomial.X 4
def x : P := s ^ 2 + u ^ 3 + p ^ 2 * F
def H : P := x ^ 2 * F - (1 + 2 * s * x) * J - p ^ 2 * J ^ 2 - p * u
abbrev A := P ⧸ Ideal.span {H}

def MainStatement : Prop :=
  Algebra.FiniteType ℂ A ∧ IsDomain A ∧ ringKrullDim A = 4 ∧
  Nonempty (Polynomial A ≃ₐ[ℂ] MvPolynomial (Fin 5) ℂ) ∧
  ¬ Nonempty (A ≃ₐ[ℂ] MvPolynomial (Fin 4) ℂ)

end

end OAI

/- formal-conjectures, verbatim. -/
namespace FC

def IsCancellative (k A : Type*) [Field k]
    [CommRing A] [Algebra k A] [Algebra.FiniteType k A] : Prop := ∀ {B : Type*}
    [CommRing B] [Algebra k B] [Algebra.FiniteType k B], Nonempty (A[X] ≃ₐ[k] B[X]) →
    Nonempty (A ≃ₐ[k] B)

end FC

/-- OpenAI's counterexample shows `ℂ[x₁,…,x₄]` is not cancellative. The statement is the
registry's `zariski_cancellation_problem.variants.false_complex_four`, word for word. -/
theorem fc_false_complex_four_of_oai (h : OAI.MainStatement) :
    ¬ FC.IsCancellative ℂ (MvPolynomial (Fin 4) ℂ) := by
  intro hc
  obtain ⟨hft, -, -, ⟨e5⟩, hnot⟩ := h
  -- `B` lives in an arbitrary universe in the registry's statement, so lift `A`.
  letI : Algebra.FiniteType ℂ (ULift OAI.A) := Algebra.FiniteType.equiv hft ULift.algEquiv.symm
  have iso : (MvPolynomial (Fin 4) ℂ)[X] ≃ₐ[ℂ] (ULift OAI.A)[X] :=
    (MvPolynomial.finSuccEquiv ℂ 4).symm.trans
      (e5.symm.trans (Polynomial.mapAlgEquiv ULift.algEquiv.symm))
  obtain ⟨e⟩ := hc ⟨iso⟩
  exact hnot ⟨ULift.algEquiv.symm.trans e.symm⟩

/-- OpenAI's counterexample answers the Zariski cancellation problem negatively. The statement is
the registry's `zariski_cancellation_problem`, word for word. -/
theorem fc_zariski_of_oai (h : OAI.MainStatement) :
    ¬ ∀ {k : Type} [Field k] [CharZero k] {ι : Type} [Fintype ι],
      FC.IsCancellative k (MvPolynomial ι k) := by
  intro hall
  exact fc_false_complex_four_of_oai h (hall (k := ℂ) (ι := Fin 4))

end GAOStudy.ZariskiBridge
