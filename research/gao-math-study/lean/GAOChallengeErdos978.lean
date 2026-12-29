import Mathlib

/-! Comparator challenge for `GAOStudy.Erdos978Bridge`: statements verbatim, main theorems with `sorry`. -/

/-!
# Erdős #978 (power-free values of polynomials): OpenAI's density theorem implies the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/PowerFreeValues.lean`, `allDegrees`. Take
`f ∈ ℤ[X]` irreducible over `ℚ` with `deg f = d ≥ 4` and no fixed prime `(d-2)`-th power
divisor. Then the `n ≤ X` with `f(n)` `(d-2)`-th-power-free have density `c > 0`.

formal-conjectures, `ErdosProblems/978.lean` (commit `017f9f7`, both marked solved citing
OpenAI):
* `erdos_978.parts.ii`: for irreducible `f ∈ ℤ[X]` of degree `> 3` (not a power of 2, positive
  leading coefficient), with no fixed prime `(d-2)`-th power divisor, `f(n)` is `(d-2)`-th-power-free
  infinitely often. This uses the registry's `Powerfree`.
* `erdos_978.parts.iii`: `n⁴ + 2` is squarefree infinitely often.

The bridge needs four facts:
* Gauss's lemma (`ℤ`-irreducible of positive degree ⇒ `ℚ`-irreducible);
* a residue witness, which gives `ρ(pᵏ) < pᵏ`;
* agreement of the registry's `Powerfree` with OpenAI's prime-power-free notion (`k ≥ 1`);
* positive density ⇒ infinitely many.

Part (iii) uses Eisenstein at `2` and the witness `n = 0` (`f(0) = 2`).
-/

open Polynomial Filter Asymptotics

namespace GAOStudy.Erdos978Bridge

/- OpenAI, verbatim. -/
namespace OAI

def PowerFree (k : ℕ) (a : ℤ) : Prop :=
  ∀ p : ℕ, p.Prime → ¬ (p : ℤ) ^ k ∣ a

def rho (f : Polynomial ℤ) (q : ℕ) : ℕ :=
  ((Finset.range q).filter fun a : ℕ => (q : ℤ) ∣ f.eval (a : ℤ)).card

noncomputable def count (f : Polynomial ℤ) (k : ℕ) (X : ℝ) : ℕ := by
  classical
  exact ((Finset.Icc 1 ⌊X⌋₊).filter fun n : ℕ => PowerFree k (f.eval (n : ℤ))).card

def LocallyAdmissible (f : Polynomial ℤ) (k : ℕ) : Prop :=
  ∀ p : ℕ, p.Prime → rho f (p ^ k) < p ^ k

noncomputable def localFactor (f : Polynomial ℤ) (k : ℕ) (p : Nat.Primes) : ℝ :=
  1 - (rho f (p.val ^ k) : ℝ) / (p.val : ℝ) ^ k

noncomputable def densityConstant (f : Polynomial ℤ) (k : ℕ) : ℝ :=
  ∏' p : Nat.Primes, localFactor f k p

def DensityStatement (f : Polynomial ℤ) (k : ℕ) : Prop :=
  Multipliable (localFactor f k) ∧
  0 < densityConstant f k ∧
  (fun X : ℝ => (count f k X : ℝ) - densityConstant f k * X) =o[atTop]
    (fun X : ℝ => X)

def AllDegrees : Prop := ∀ (f : Polynomial ℤ)
    (_hirr : Irreducible (f.map (Int.castRingHom ℚ)))
    (_hdeglo : 4 ≤ f.natDegree)
    (_hlocal : LocallyAdmissible f (f.natDegree - 2)),
    DensityStatement f (f.natDegree - 2)

end OAI

/- formal-conjectures, `FormalConjecturesForMathlib/Algebra/Powerfree.lean`, verbatim. -/
def FC.Powerfree {M : Type*} [Monoid M] (k : ℕ) (m : M) : Prop :=
  ∀ ⦃x : M⦄, x ^ k ∣ m → IsUnit x

/-- OpenAI's theorem implies the registry's `erdos_978.parts.ii` (word for word). -/
theorem fc_erdos_978_ii_of_oai (h : OAI.AllDegrees) :
    ∀ {f : ℤ[X]}, Irreducible f → f.natDegree > 3 →
    (¬ ∃ l : ℕ, f.natDegree = 2 ^ l) → 0 < f.leadingCoeff →
    (∀ (p : ℕ), p.Prime → ∃ n : ℕ, ¬ (p : ℤ) ^ (f.natDegree - 2) ∣ f.eval (n : ℤ)) →
    {n : ℕ | FC.Powerfree (f.natDegree - 2) (f.eval (n : ℤ))}.Infinite := sorry

/-- OpenAI's theorem implies the registry's `erdos_978.parts.iii` (word for word). -/
theorem fc_erdos_978_iii_of_oai (h : OAI.AllDegrees) :
    {n : ℕ | Squarefree (n ^ 4 + 2)}.Infinite := sorry

end GAOStudy.Erdos978Bridge

