import Mathlib

/-!
# Erdős #970 (Jacobsthal's function): OpenAI's statements imply the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/Jacobsthal.lean` and `JacobsthalImproved.lean`
(family 021), bound the length `m` of a window that always contains an integer coprime to a
given `n` with at most `k` prime factors: `m ≤ C·k²`, and `m ≤ C·k²/(log log 3k)²`.

formal-conjectures, `ErdosProblems/970.lean` (commit `017f9f7`), states the same bounds for
Jacobsthal's function `h(k) = sInf {m | IsJacobsthalBound k m}`. It marks the quadratic bound and
the iterated-log variant solved, citing OpenAI.

Both sides are copied word for word below (namespaces adjusted, theorems as `Prop` definitions).
The two `IsJacobsthalBound` definitions are identical, and the bridges are `Nat.sInf_le`.
-/

namespace GAOStudy.Erdos970Bridge

/- OpenAI, verbatim. -/
namespace OAI

def IsJacobsthalBound (k m : ℕ) : Prop :=
  ∀ n : ℕ, 0 < n → n.primeFactors.card ≤ k →
    ∀ a : ℤ, ∃ i : ℕ, i < m ∧ (a + i).natAbs.Coprime n

def JacobsthalQuadratic : Prop :=
  ∃ C : ℝ, 0 < C ∧ ∀ k : ℕ, 0 < k →
    ∃ m : ℕ, IsJacobsthalBound k m ∧ (m : ℝ) ≤ C * (k : ℝ) ^ 2

def JacobsthalIteratedLog : Prop :=
  ∃ C : ℝ, 0 < C ∧ ∀ k : ℕ, 0 < k →
    ∃ m : ℕ, IsJacobsthalBound k m ∧
      (m : ℝ) ≤ C * (k : ℝ) ^ 2 / (Real.log (Real.log (3 * (k : ℝ)))) ^ 2

end OAI

/- formal-conjectures, verbatim. -/
namespace FC

def IsJacobsthalBound (k m : ℕ) : Prop :=
  ∀ n : ℕ, 0 < n → n.primeFactors.card ≤ k →
    ∀ a : ℤ, ∃ i : ℕ, i < m ∧ (a + i).natAbs.Coprime n

noncomputable def jacobsthalFunction (k : ℕ) : ℕ :=
  sInf {m : ℕ | IsJacobsthalBound k m}

def erdos_970 : Prop :=
    ∃ C > (0 : ℝ), ∀ k : ℕ, 0 < k → (jacobsthalFunction k : ℝ) ≤ C * k ^ 2

def erdos_970_variants_iterated_log : Prop :=
    ∃ C > (0 : ℝ), ∀ k : ℕ, 0 < k →
      (jacobsthalFunction k : ℝ) ≤ C * k ^ 2 / (Real.log (Real.log (3 * k))) ^ 2

end FC

theorem jacobsthalFunction_le {k m : ℕ} (h : OAI.IsJacobsthalBound k m) :
    FC.jacobsthalFunction k ≤ m :=
  Nat.sInf_le h

/-- OpenAI's quadratic Jacobsthal bound implies the registry's `erdos_970`. -/
theorem fc_erdos_970_of_oai (h : OAI.JacobsthalQuadratic) : FC.erdos_970 := by
  obtain ⟨C, hC, hk⟩ := h
  refine ⟨C, hC, fun k hk0 => ?_⟩
  obtain ⟨m, hm, hmC⟩ := hk k hk0
  exact le_trans (by exact_mod_cast jacobsthalFunction_le hm) hmC

/-- OpenAI's iterated-log Jacobsthal bound implies the registry's iterated-log variant. -/
theorem fc_erdos_970_iterated_log_of_oai (h : OAI.JacobsthalIteratedLog) :
    FC.erdos_970_variants_iterated_log := by
  obtain ⟨C, hC, hk⟩ := h
  refine ⟨C, hC, fun k hk0 => ?_⟩
  obtain ⟨m, hm, hmC⟩ := hk k hk0
  exact le_trans (by exact_mod_cast jacobsthalFunction_le hm) hmC

end GAOStudy.Erdos970Bridge
