import Mathlib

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

/-- A residue witness bounds the number of roots modulo `q`. -/
theorem rho_lt {f : ℤ[X]} {q : ℕ} (hq : 0 < q) {n : ℕ} (hn : ¬ (q : ℤ) ∣ f.eval (n : ℤ)) :
    OAI.rho f q < q := by
  unfold OAI.rho
  calc ((Finset.range q).filter fun a : ℕ => (q : ℤ) ∣ f.eval (a : ℤ)).card
      < (Finset.range q).card := by
        apply Finset.card_lt_card
        refine Finset.filter_ssubset.2 ⟨n % q, Finset.mem_range.2 (Nat.mod_lt _ hq), ?_⟩
        intro hd
        apply hn
        have h1 : ((n % q : ℕ) : ℤ) - (n : ℤ) ∣ f.eval ((n % q : ℕ) : ℤ) - f.eval (n : ℤ) :=
          sub_dvd_eval_sub _ _ _
        have h2 : (q : ℤ) ∣ ((n % q : ℕ) : ℤ) - (n : ℤ) := by
          rw [Int.natCast_mod]
          exact (Int.mod_modEq (n : ℤ) q).symm.dvd
        have := (dvd_sub hd (h2.trans h1))
        simpa using this
    _ = q := Finset.card_range q

/-- Prime-power-free in OpenAI's sense implies the registry's `Powerfree`, for `k ≥ 1`. -/
theorem powerfree_of {k : ℕ} (hk : 1 ≤ k) {a : ℤ} (h : OAI.PowerFree k a) : FC.Powerfree k a := by
  intro x hx
  by_contra hu
  have ha : a ≠ 0 := by
    rintro rfl
    exact h 2 Nat.prime_two (dvd_zero _)
  have hx0 : x ≠ 0 := by
    rintro rfl
    rw [zero_pow (by omega), zero_dvd_iff] at hx
    exact ha hx
  have hne : x.natAbs ≠ 1 := by
    intro h1
    exact hu (Int.isUnit_iff_natAbs_eq.2 h1)
  set p := x.natAbs.minFac
  have hp : p.Prime := Nat.minFac_prime hne
  have hpx : (p : ℤ) ∣ x := Int.natCast_dvd.2 (Nat.minFac_dvd _)
  exact h p hp ((pow_dvd_pow_of_dvd hpx k).trans hx)

/-- Positive density gives infinitely many power-free values. -/
theorem infinite_of_density {f : ℤ[X]} {k : ℕ} (h : OAI.DensityStatement f k) :
    {n : ℕ | OAI.PowerFree k (f.eval (n : ℤ))}.Infinite := by
  classical
  intro hfin
  obtain ⟨-, hc, hlo⟩ := h
  set c := OAI.densityConstant f k
  set N := hfin.toFinset.card
  have hbound : ∀ X : ℝ, (OAI.count f k X : ℝ) ≤ N := by
    intro X
    unfold OAI.count
    exact_mod_cast Finset.card_le_card fun n hn => by
      simp only [Finset.mem_filter] at hn
      simpa using hn.2
  have h1 : Tendsto (fun X : ℝ => ((OAI.count f k X : ℝ) - c * X) / X) atTop (nhds 0) :=
    hlo.tendsto_div_nhds_zero
  have h2 : Tendsto (fun X : ℝ => (OAI.count f k X : ℝ) / X) atTop (nhds 0) := by
    have hN : Tendsto (fun X : ℝ => (N : ℝ) / X) atTop (nhds 0) :=
      tendsto_const_nhds.div_atTop tendsto_id
    refine squeeze_zero' ?_ ?_ hN
    · filter_upwards [eventually_gt_atTop 0] with X hX
      positivity
    · filter_upwards [eventually_gt_atTop 0] with X hX
      exact div_le_div_of_nonneg_right (hbound X) hX.le
  have h3 : Tendsto (fun X : ℝ => ((OAI.count f k X : ℝ) - c * X) / X) atTop (nhds (0 - c)) := by
    refine (h2.sub (tendsto_const_nhds (x := c))).congr' ?_
    filter_upwards [eventually_gt_atTop 0] with X hX
    field_simp
  have := tendsto_nhds_unique h1 h3
  linarith

/-- OpenAI's theorem implies the registry's `erdos_978.parts.ii` (word for word). -/
theorem fc_erdos_978_ii_of_oai (h : OAI.AllDegrees) :
    ∀ {f : ℤ[X]}, Irreducible f → f.natDegree > 3 →
    (¬ ∃ l : ℕ, f.natDegree = 2 ^ l) → 0 < f.leadingCoeff →
    (∀ (p : ℕ), p.Prime → ∃ n : ℕ, ¬ (p : ℤ) ^ (f.natDegree - 2) ∣ f.eval (n : ℤ)) →
    {n : ℕ | FC.Powerfree (f.natDegree - 2) (f.eval (n : ℤ))}.Infinite := by
  intro f hirr hdeg _ _ hloc
  have hprim : f.IsPrimitive := hirr.isPrimitive (by omega)
  have hirrQ : Irreducible (f.map (Int.castRingHom ℚ)) :=
    (IsPrimitive.Int.irreducible_iff_irreducible_map_cast hprim).1 hirr
  have hadm : OAI.LocallyAdmissible f (f.natDegree - 2) := by
    intro p hp
    obtain ⟨n, hn⟩ := hloc p hp
    exact rho_lt (pow_pos hp.pos _) (by exact_mod_cast hn)
  refine (infinite_of_density (h f hirrQ (by omega) hadm)).mono fun n hn => ?_
  exact powerfree_of (by omega) hn

/-- OpenAI's theorem implies the registry's `erdos_978.parts.iii` (word for word). -/
theorem fc_erdos_978_iii_of_oai (h : OAI.AllDegrees) :
    {n : ℕ | Squarefree (n ^ 4 + 2)}.Infinite := by
  set f : ℤ[X] := X ^ 4 + C 2
  have hdeg : f.natDegree = 4 := by
    simp only [f]; compute_degree!
  have hmonic : f.Monic := by
    simp only [f]; monicity!
  have hcoeff : ∀ n : ℕ, f.coeff n = if n = 4 then 1 else if n = 0 then 2 else 0 := by
    intro n
    simp only [f, coeff_add, coeff_X_pow, coeff_C]
    split_ifs <;> omega
  have hirrZ : Irreducible f := by
    have hP : (Ideal.span {(2 : ℤ)}).IsPrime :=
      (Ideal.span_singleton_prime (by norm_num)).2 Int.prime_two
    have hdeg' : f.degree = 4 := by rw [degree_eq_natDegree hmonic.ne_zero, hdeg]; rfl
    refine irreducible_of_eisenstein_criterion hP ?_ ?_ ?_ ?_ hmonic.isPrimitive
    · rw [hmonic.leadingCoeff, Ideal.mem_span_singleton]
      norm_num
    · intro n hn
      rw [hdeg'] at hn
      have hn4 : n < 4 := by exact_mod_cast hn
      rw [hcoeff, Ideal.mem_span_singleton]
      split_ifs <;> omega
    · rw [hdeg']; norm_num
    · rw [hcoeff, Ideal.span_singleton_pow, Ideal.mem_span_singleton]
      norm_num
  have hirrQ : Irreducible (f.map (Int.castRingHom ℚ)) :=
    (IsPrimitive.Int.irreducible_iff_irreducible_map_cast hmonic.isPrimitive).1 hirrZ
  have hadm : OAI.LocallyAdmissible f (f.natDegree - 2) := by
    intro p hp
    refine rho_lt (pow_pos hp.pos _) (n := 0) ?_
    rw [hdeg]
    intro hd
    have h0 : f.eval ((0 : ℕ) : ℤ) = 2 := by simp [f]
    rw [h0] at hd
    have := Int.le_of_dvd (by norm_num) hd
    push_cast at this
    have hp2 : (2 : ℤ) ≤ p := by exact_mod_cast hp.two_le
    nlinarith
  have hinf := infinite_of_density (h f hirrQ (by omega) hadm)
  rw [hdeg] at hinf
  refine hinf.mono fun n hn => ?_
  simp only [Set.mem_setOf_eq] at hn ⊢
  rw [Nat.squarefree_iff_prime_squarefree]
  intro x hx hdx
  apply hn x hx
  have : ((x * x : ℕ) : ℤ) ∣ ((n ^ 4 + 2 : ℕ) : ℤ) := Int.natCast_dvd_natCast.2 hdx
  simpa [f, sq] using this

end GAOStudy.Erdos978Bridge
