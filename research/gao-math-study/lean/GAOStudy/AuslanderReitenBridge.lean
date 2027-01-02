import Mathlib

/-!
# Auslander–Reiten conjecture: OpenAI's module refutes the registry's statement

OpenAI, `openai/math/lean/ComparatorChallenges/AuslanderReiten.lean`, `main`. Over
`K = Frac(𝔽₂[x,y,z])` there is a finite-dimensional algebra `R` and a finite-dimensional
`R`-module `Z`. `Z` is not projective, yet `Extⁱ(Z, Z) = Extⁱ(Z, R) = 0` for all `i > 0`. The
claim also covers every field extension.

formal-conjectures, `Paper/AuslanderReiten.lean` (commit `017f9f7`, marked solved citing OpenAI):
`auslander_reiten`. It is false that every finitely generated module `M` over an Artin algebra
`Λ` (finite over a commutative Artinian `A`) with `Extⁱ(M, Λ) = Extⁱ(M, M) = 0` for `i > 0` is
projective.

The bridge takes `A = K`, `Λ = R` and `M = Z`. Finiteness of `Z` over `R` follows from finiteness
over `K`.
-/

namespace GAOStudy.AuslanderReitenBridge

/- OpenAI, verbatim. -/
namespace OAI

noncomputable section
open CategoryTheory
open scoped TensorProduct
namespace ArExplicit.Statement
universe u v

abbrev K := FractionRing (MvPolynomial (Fin 3) (ZMod 2))

def parameters (i : Fin 3) : K :=
  algebraMap (MvPolynomial (Fin 3) (ZMod 2)) K (MvPolynomial.X i)

def TotallyAcyclicWitness (R : Type u) [Ring R]
    (Z : Type u) [AddCommGroup Z] [Module R Z] : Prop :=
  ∃ P : ChainComplex (ModuleCat.{u} R) ℤ,
    (∀ i : ℤ, Module.Finite R (P.X i) ∧ Module.Projective R (P.X i)) ∧
    (∀ i : ℤ, LinearMap.range (P.d (i+1) i).hom = LinearMap.ker (P.d i (i-1)).hom) ∧
    (∀ (Q : Type u) [AddCommGroup Q] [Module R Q] [Module.Projective R Q]
      (i : ℤ) (f : P.X i →ₗ[R] Q), f.comp (P.d (i+1) i).hom = 0 →
        ∃ g : P.X (i-1) →ₗ[R] Q, f = g.comp (P.d i (i-1)).hom) ∧
    Nonempty (Z ≃ₗ[R] (P.X 0 ⧸ LinearMap.range (P.d 1 0).hom))

def Conclusions (F R Z : Type u) [Field F] [Ring R] [Algebra F R]
    [AddCommGroup Z] [Module R Z] [Module F Z] [IsScalarTower F R Z] : Prop :=
  FiniteDimensional F R ∧
  FiniteDimensional F Z ∧
  ¬ Module.Projective R Z ∧
  TotallyAcyclicWitness R Z ∧
  (∀ i : ℕ, 0 < i →
    Subsingleton (Abelian.Ext (ModuleCat.of R Z) (ModuleCat.of R Z) i)) ∧
  (∀ i : ℕ, 0 < i →
    Subsingleton (Abelian.Ext (ModuleCat.of R Z) (ModuleCat.of R R) i)) ∧
  Nonempty ((R ⧸ Ring.jacobson R) ≃ₐ[F] (Fin 8 → F)) ∧
  (Ring.jacobson R)^4 ≠ ⊥

structure System where
  algebraCarrier : Type
  [ring : Ring algebraCarrier]
  [scalarAlgebra : Algebra K algebraCarrier]
  moduleCarrier : Type
  [additiveGroup : AddCommGroup moduleCarrier]
  [action : Module algebraCarrier moduleCarrier]
  [scalarAction : Module K moduleCarrier]
  [actionTower : IsScalarTower K algebraCarrier moduleCarrier]

attribute [instance] System.ring System.scalarAlgebra System.additiveGroup
  System.action System.scalarAction System.actionTower

def FullStatement : Prop :=
  AlgebraicIndependent (ZMod 2) parameters ∧
  ∃ s : System,
    Conclusions K s.algebraCarrier s.moduleCarrier ∧
    ∀ (E : Type v) [Field E] [Algebra K E],
      ∃ action : Module (E ⊗[K] s.algebraCarrier) (E ⊗[K] s.moduleCarrier),
      letI := action
      ∃ tower : IsScalarTower E (E ⊗[K] s.algebraCarrier) (E ⊗[K] s.moduleCarrier),
      letI := tower
      (∀ (a b : E) (r : s.algebraCarrier) (z : s.moduleCarrier),
        (a ⊗ₜ[K] r) • (b ⊗ₜ[K] z) = (a*b) ⊗ₜ[K] (r • z)) ∧
      Conclusions E (E ⊗[K] s.algebraCarrier) (E ⊗[K] s.moduleCarrier)

end ArExplicit.Statement

end

end OAI

open OAI.ArExplicit.Statement CategoryTheory

/-- OpenAI's example refutes the Auslander–Reiten conjecture. The statement is the registry's
`auslander_reiten`, word for word. -/
theorem fc_auslander_reiten_of_oai (h : FullStatement.{0}) :
    ¬ ∀ (Λ : Type) [Ring Λ] (M : Type) [AddCommGroup M] [Module Λ M] [Module.Finite Λ M]
      (A : Type) [CommRing A] [IsArtinianRing A] [Algebra A Λ] [Module.Finite A Λ],
      (∀ i > 0, Subsingleton (Abelian.Ext (ModuleCat.of Λ M) (ModuleCat.of Λ Λ) i)) →
      (∀ i > 0, Subsingleton (Abelian.Ext (ModuleCat.of Λ M) (ModuleCat.of Λ M) i)) →
      Module.Projective Λ M := by
  intro hall
  obtain ⟨-, s, ⟨hR, hZ, hnp, -, hZZ, hZR, -, -⟩, -⟩ := h
  haveI : Module.Finite s.algebraCarrier s.moduleCarrier :=
    Module.Finite.of_restrictScalars_finite K s.algebraCarrier s.moduleCarrier
  exact hnp (hall s.algebraCarrier s.moduleCarrier K hZR hZZ)

end GAOStudy.AuslanderReitenBridge
