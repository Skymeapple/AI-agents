import Mathlib

/-!
# Gottschalk's surjunctivity conjecture: filling the gap the registry records

OpenAI, `openai/math/lean/ComparatorChallenges/OddKaplansky.lean`, `MainClaim`. Over a finite
field `K` there is a finitely generated group `G` with torsion, and `b ∈ K[G]`, such that the
convolution map `cellular b : K^G → K^G`, `x ↦ (g ↦ Σᵤ b(u) x(gu))`, is injective but not
surjective.

formal-conjectures, `Wikipedia/SurjunctiveGroup.lean` (commit `017f9f7`, both marked solved citing
OpenAI): `gottschalk_surjunctivity_conjecture` and `counter_gottschalk_surjunctivity`.
`IsSurjunctive G` asks that every injective, continuous, shift-equivariant self-map of `A^G` be
surjective. The registry's docstring notes: "That the map is continuous and shift-equivariant,
as `IsSurjunctive` requires, is not part of the linked proof."

This file proves exactly that missing part. With the discrete topology on `K`:
* `cellular b` is continuous (`continuous_cellular`): each output coordinate depends on finitely
  many inputs;
* it commutes with the left shift (`equivariant_cellular`), by associativity.

With OpenAI's claim this gives both registry statements.
-/

namespace GAOStudy.SurjunctivityBridge

/- OpenAI, verbatim. -/
namespace OAI

@[irreducible] def sourceM : ℕ := Nat.choose 1200 600

@[irreducible] def sourcePrime : ℕ := Nat.minFac ((Nat.factorial sourceM)^2 + 1)

noncomputable section

def cellular {K G : Type} [Field K] [Group G]
    (d : MonoidAlgebra K G) (x : G → K) (g : G) : K :=
  d.coeff.sum fun u c => c * x (g * u)

def MainClaim : Prop :=
  sourcePrime.Prime ∧ Odd sourcePrime ∧
  ∃ (K : Type) (_ : Field K) (_ : Fintype K) (_ : CharP K sourcePrime),
    Fintype.card K = sourcePrime^4 ∧
    ∃ (G : Type) (_ : Group G) (_ : Group.FG G),
      (∃ g : G, g ≠ 1 ∧ IsOfFinOrder g) ∧
      ∃ a b : MonoidAlgebra K G,
        a * b = 1 ∧ b * a ≠ 1 ∧
        Function.Injective (cellular b) ∧ ¬ Function.Surjective (cellular b)

end

end OAI

/- formal-conjectures, verbatim. -/
namespace FC

variable (G : Type*) [Group G]

def shift {A : Type*} (g : G) (x : G → A) : G → A :=
  fun h => x (g⁻¹ * h)

def IsShiftEquivariant {A : Type*} (τ : (G → A) → (G → A)) : Prop :=
  ∀ (g : G) (x : G → A), τ (shift G g x) = shift G g (τ x)

def IsSurjunctive : Prop :=
  ∀ (A : Type) [Fintype A] [Nonempty A] [TopologicalSpace A] [DiscreteTopology A]
    (τ : (G → A) → (G → A)),
    Continuous τ →
    IsShiftEquivariant G τ →
    Function.Injective τ →
    Function.Surjective τ

end FC

variable {K G : Type} [Field K] [Group G]

/-- Convolution commutes with the left shift. -/
theorem equivariant_cellular (b : MonoidAlgebra K G) :
    FC.IsShiftEquivariant G (OAI.cellular b) := by
  intro g x
  funext h
  simp only [OAI.cellular, FC.shift, mul_assoc]

/-- Convolution is continuous for the product of discrete topologies. -/
theorem continuous_cellular [TopologicalSpace K] [DiscreteTopology K] (b : MonoidAlgebra K G) :
    Continuous (OAI.cellular b) := by
  haveI : ContinuousAdd K := ⟨continuous_of_discreteTopology⟩
  apply continuous_pi
  intro g
  unfold OAI.cellular Finsupp.sum
  exact continuous_finsetSum _ fun u _ =>
    (continuous_of_discreteTopology (f := fun y : K => b.coeff u * y)).comp
      (continuous_apply (g * u))

/-- OpenAI's group is not surjunctive (registry's `counter_gottschalk_surjunctivity`, word for
word). -/
theorem fc_counter_gottschalk_of_oai (h : OAI.MainClaim) :
    ∃ (G : Type) (_ : Group G), ¬ FC.IsSurjunctive G := by
  obtain ⟨-, -, K, instK, instF, -, -, G, instG, -, -, a, b, -, -, hinj, hsurj⟩ := h
  letI : Field K := instK
  letI : Fintype K := instF
  letI : Group G := instG
  refine ⟨G, instG, fun hs => hsurj ?_⟩
  letI : TopologicalSpace K := ⊥
  haveI : DiscreteTopology K := ⟨rfl⟩
  exact hs K (OAI.cellular b) (continuous_cellular b) (equivariant_cellular b) hinj

/-- Gottschalk's conjecture fails (registry's `gottschalk_surjunctivity_conjecture`, word for
word). -/
theorem fc_gottschalk_of_oai (h : OAI.MainClaim) :
    ¬ ∀ (G : Type) [Group G], FC.IsSurjunctive G := by
  intro hall
  obtain ⟨G, instG, hG⟩ := fc_counter_gottschalk_of_oai h
  exact hG (@hall G instG)

end GAOStudy.SurjunctivityBridge
