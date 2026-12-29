import Mathlib

/-!
# Erdős #304 (short Egyptian fractions): OpenAI's upper bound implies the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/ShortEgyptianFractions.lean`, `main`:
* every `a/b` with `1 ≤ a < b` is a sum of distinct unit fractions `1/n`, `n ≥ 2`;
* `max_{a<b} N(a,b) ≍ log log b`.

Expansions are strictly increasing lists.

formal-conjectures, `ErdosProblems/304.lean` (commit `017f9f7`, marked solved citing OpenAI):
`upper_bound`, `N(b) = O(log log b)`. Here `N(b) = sSup_{1≤a<b} N(a,b)` and expansions are
finsets of integers `> 1`.

Each OpenAI expansion, as a finset, is a registry expansion of the same length. So the registry's
`N(a,b)` is at most OpenAI's `minLength a b`, and the registry's `N(b)` is at most OpenAI's
`maxMinLength b`.
-/

open Filter Asymptotics

namespace GAOStudy.Erdos304Bridge

/- OpenAI, verbatim. -/
namespace OAI

def IsExpansion (a b : ℕ) (ns : List ℕ) : Prop :=
  ns.Pairwise (· < ·) ∧ (∀ n ∈ ns, 2 ≤ n) ∧
    (ns.map (fun n => (1 : ℚ) / (n : ℚ))).sum = (a : ℚ) / (b : ℚ)

noncomputable def minLength (a b : ℕ) : ℕ :=
  sInf {k : ℕ | ∃ ns : List ℕ, IsExpansion a b ns ∧ ns.length = k}

noncomputable def maxMinLength (b : ℕ) : ℕ :=
  (Finset.Ico 1 b).sup (fun a => minLength a b)

def Main : Prop :=
    (∀ a b : ℕ, 1 ≤ a → a < b → ∃ ns : List ℕ, IsExpansion a b ns) ∧
    ∃ c₁ c₂ : ℝ, 0 < c₁ ∧ 0 < c₂ ∧ ∃ b₀ : ℕ, 2 ≤ b₀ ∧
      ∀ b : ℕ, b₀ ≤ b →
        c₁ * Real.log (Real.log (b : ℝ)) ≤ (maxMinLength b : ℝ) ∧
        (maxMinLength b : ℝ) ≤ c₂ * Real.log (Real.log (b : ℝ))

end OAI

/- formal-conjectures, verbatim. -/
namespace FC

def unitFractionExpressible (a b : ℕ) : Set ℕ :=
  {k | ∃ s : Finset ℕ, s.card = k ∧ (∀ n ∈ s, n > 1) ∧ (a / b : ℚ) = ∑ n ∈ s, (n : ℚ)⁻¹}

noncomputable def smallestCollection (a b : ℕ) : ℕ := sInf (unitFractionExpressible a b)

noncomputable def smallestCollectionTo (b : ℕ) : ℕ :=
  sSup {smallestCollection a b | a ∈ Finset.Ico 1 b}

end FC

theorem mem_of_expansion {a b : ℕ} {ns : List ℕ} (h : OAI.IsExpansion a b ns) :
    ns.length ∈ FC.unitFractionExpressible a b := by
  obtain ⟨hsort, hge, hsum⟩ := h
  have hnd : ns.Nodup := hsort.imp (fun h => ne_of_lt h)
  refine ⟨ns.toFinset, List.toFinset_card_of_nodup hnd, fun n hn => ?_, ?_⟩
  · have := hge n (List.mem_toFinset.1 hn); omega
  · -- Both sides elaborate their sums over the image of the list or finset in `ℚ`.
    rw [List.sum_toFinset _ hnd, ← hsum]
    simp only [one_div]
    clear hsum hsort hge hnd
    induction ns with
    | nil => rfl
    | cons x xs ih => simp_all [List.flatMap_cons]

theorem smallestCollection_le {a b : ℕ} (hex : ∃ ns : List ℕ, OAI.IsExpansion a b ns) :
    FC.smallestCollection a b ≤ OAI.minLength a b := by
  obtain ⟨ns, hns⟩ := hex
  have hne : {k : ℕ | ∃ ns : List ℕ, OAI.IsExpansion a b ns ∧ ns.length = k}.Nonempty :=
    ⟨ns.length, ns, hns, rfl⟩
  obtain ⟨ms, hms, hlen⟩ := Nat.sInf_mem hne
  unfold OAI.minLength
  rw [← hlen]
  exact Nat.sInf_le (mem_of_expansion hms)

/-- OpenAI's theorem implies the registry's `upper_bound` (word for word). -/
theorem fc_erdos_304_upper_bound_of_oai (h : OAI.Main) :
    (fun b : ℕ => (FC.smallestCollectionTo b : ℝ)) =O[atTop]
      (fun b : ℕ => Real.log (Real.log b)) := by
  obtain ⟨hex, _c₁, c₂, -, hc₂, b₀, -, hb⟩ := h
  refine IsBigO.of_bound c₂ ?_
  filter_upwards [eventually_ge_atTop b₀] with b hb₀
  have hle : FC.smallestCollectionTo b ≤ OAI.maxMinLength b := by
    apply csSup_le'
    rintro _ ⟨a, ha, rfl⟩
    obtain ⟨ha1, hab⟩ := Finset.mem_Ico.1 ha
    exact (smallestCollection_le (hex a b ha1 hab)).trans
      (Finset.le_sup (f := fun a => OAI.minLength a b) ha)
  rw [Real.norm_natCast, Real.norm_eq_abs]
  calc (FC.smallestCollectionTo b : ℝ) ≤ OAI.maxMinLength b := by exact_mod_cast hle
    _ ≤ c₂ * Real.log (Real.log b) := (hb b hb₀).2
    _ ≤ c₂ * |Real.log (Real.log b)| := by gcongr; exact le_abs_self _

end GAOStudy.Erdos304Bridge
