import Mathlib

/-!
# OpenAI's Erdős statements against the formal-conjectures registry: #3 and #20

`openai/math` has Comparator challenges claiming two famous Erdős problems.
* `ComparatorChallenges/ErdosReciprocal.lean`, family 159: Erdős #3 (Erdős–Turán). If `Σ_{n∈A} 1/n`
  diverges, `A` contains arbitrarily long arithmetic progressions.
* `ComparatorChallenges/Sunflower.lean`, family 379, from OpenAI's paper "An exponential bound for
  sunflowers": the Erdős–Rado sunflower conjecture, Erdős #20.

The registry `google-deepmind/formal-conjectures` (commit `017f9f7`, 2026-12-28) states both
independently:
* `ErdosProblems/3.lean`, `erdos_3`, is marked solved and cites OpenAI;
* `ErdosProblems/20.lean`, `erdos_20`, is still marked **open**.

This file copies the statements from both sides word for word (namespaces adjusted; registry
helper definitions taken from `FormalConjecturesForMathlib`, with dot notation written out). It
proves that each OpenAI statement implies the registry's:
* `fc_erdos_3_of_oai`;
* `fc_erdos_20_of_oai`.

So if OpenAI's Lean proofs are sound, the registry's `erdos_20` is a theorem.
These are bridges between statements. OpenAI's proofs (proof closures of about 1.1M and 0.9M lines)
were not rebuilt here.
-/

open Filter

namespace GAOStudy.ErdosRegistryBridges

/-! ## Erdős #3 -/

/- OpenAI, `ComparatorChallenges/ErdosReciprocal.lean`, verbatim. -/
namespace OAI.Erdos3

def HasAP (A : Set ℕ) (k : ℕ) : Prop :=
  ∃ a d : ℕ, 0 < d ∧ ∀ i < k, a + i * d ∈ A

noncomputable def reciprocalTerm (A : Set ℕ) (n : ℕ) : ℝ := by
  classical
  exact if n ∈ A then (n : ℝ)⁻¹ else 0

def ReciprocalProgressionTheorem : Prop :=
  ∀ A : Set ℕ, ¬ Summable (reciprocalTerm A) → ∀ k : ℕ, HasAP A k

end OAI.Erdos3

/- formal-conjectures, `FormalConjecturesForMathlib/Combinatorics/AP/Basic.lean` and
`ErdosProblems/3.lean`, verbatim up to dot notation. -/
namespace FC

variable {α : Type*} [AddCommMonoid α]

def IsAPOfLengthWith (s : Set α) (l : ℕ∞) (a d : α) : Prop :=
  ENat.card s = l ∧ s = {a + n • d | (n : ℕ) (_ : n < l)}

def IsAPOfLength (s : Set α) (l : ℕ∞) : Prop :=
  ∃ a d : α, IsAPOfLengthWith s l a d

def erdos_3 : Prop := ∀ A : Set ℕ,
    (¬ Summable fun a : A ↦ 1 / (a : ℝ)) →
    ∃ᶠ (k : ℕ) in Filter.atTop, ∃ S ⊆ A, IsAPOfLength S k

end FC

/-- An OpenAI-style progression of length `k` gives a registry-style one. -/
theorem isAPOfLength_of_hasAP {A : Set ℕ} {k : ℕ} (h : OAI.Erdos3.HasAP A k) :
    ∃ S ⊆ A, FC.IsAPOfLength S k := by
  obtain ⟨a, d, hd, hA⟩ := h
  refine ⟨{x | ∃ n : ℕ, ∃ _ : (n : ℕ∞) < k, a + n • d = x}, ?_, a, d, ?_, rfl⟩
  · rintro x ⟨n, hn, rfl⟩
    rw [smul_eq_mul]
    exact hA n (by exact_mod_cast hn)
  · have hS : {x | ∃ n : ℕ, ∃ _ : (n : ℕ∞) < k, a + n • d = x} =
        (fun n : ℕ => a + n * d) '' (Finset.range k : Set ℕ) := by
      ext x
      simp only [Set.mem_setOf_eq, Set.mem_image, Finset.coe_range, Set.mem_Iio, smul_eq_mul,
        Nat.cast_lt, exists_prop]
    have hinj : Set.InjOn (fun n : ℕ => a + n * d) (Finset.range k : Set ℕ) := by
      intro m _ n _ hmn
      simpa [hd.ne'] using hmn
    change Set.encard _ = _
    rw [hS, hinj.encard_image, Set.encard_coe_eq_coe_finsetCard, Finset.card_range]

/-- OpenAI's Erdős #3 statement implies the registry's `erdos_3`. -/
theorem fc_erdos_3_of_oai (h : OAI.Erdos3.ReciprocalProgressionTheorem) : FC.erdos_3 := by
  intro A hA
  have hdiv : ¬ Summable (OAI.Erdos3.reciprocalTerm A) := by
    intro hs
    apply hA
    have hind : OAI.Erdos3.reciprocalTerm A = A.indicator (fun n : ℕ => 1 / (n : ℝ)) := by
      funext n
      simp [OAI.Erdos3.reciprocalTerm, Set.indicator, one_div]
    rw [hind] at hs
    exact (summable_subtype_iff_indicator (f := fun n : ℕ => 1 / (n : ℝ))).2 hs
  exact Filter.Eventually.frequently
    (Filter.Eventually.of_forall fun k => isAPOfLength_of_hasAP (h A hdiv k))

/-! ## Erdős #20, the sunflower conjecture -/

/- OpenAI, `ComparatorChallenges/Sunflower.lean`, statement verbatim (as a `Prop`). -/
namespace OAI.Sunflower

open scoped Classical

universe u

/-- A family of more than `C ^ k` distinct `k`-sets contains an `r`-sunflower.
The natural base is chosen before the uniformity and ground type. -/
def ErdosRadoSunflower : Prop := ∀ (r : ℕ) (_hr : 3 ≤ r),
    ∃ C : ℕ, 1 ≤ C ∧ ∀ (k : ℕ) (α : Type u) (F : Finset (Finset α)),
      (∀ A ∈ F, A.card = k) → C ^ k < F.card →
      ∃ G ⊆ F, G.card = r ∧ ∃ K : Finset α,
        ∀ A ∈ G, ∀ B ∈ G, A ≠ B → A ∩ B = K

end OAI.Sunflower

/- formal-conjectures, `FormalConjecturesForMathlib/Combinatorics/SetFamily/Sunflower.lean` and
`ErdosProblems/20.lean`, verbatim up to dot notation. -/
namespace FC

variable {α : Type*}

def IsSunflowerWithKernel (F : Set (Set α)) (S : Set α) : Prop :=
  F.Pairwise (fun A B => A ∩ B = S)

def IsSunflower (F : Set (Set α)) : Prop := ∃ S, IsSunflowerWithKernel F S

noncomputable def f (n k : ℕ) : ℕ :=
  sInf {m | ∀ {α : Type}, ∀ (F : Set (Set α)),
    ((∀ f ∈ F, f.ncard = n) ∧ m ≤ F.ncard) → ∃ S ⊆ F, S.ncard = k ∧ IsSunflower S}

def erdos_20 : Prop := ∃ (c : ℕ → ℕ), ∀ n k, n > 0 → f n k < (c k) ^ n

end FC

open scoped Classical in
/-- The key step: with OpenAI's base `C` for `r`-sunflowers, `C ^ n + 1` sets of size `n > 0`
force a `k`-sunflower for every `k ≤ r`. -/
theorem mem_threshold {r k n C : ℕ} (hkr : k ≤ r) (hn : 0 < n)
    (hC : ∀ (α : Type) (F : Finset (Finset α)),
      (∀ A ∈ F, A.card = n) → C ^ n < F.card →
      ∃ G ⊆ F, G.card = r ∧ ∃ K : Finset α, ∀ A ∈ G, ∀ B ∈ G, A ≠ B → A ∩ B = K)
    {α : Type} (F : Set (Set α)) (hF : (∀ f ∈ F, f.ncard = n) ∧ C ^ n + 1 ≤ F.ncard) :
    ∃ S ⊆ F, S.ncard = k ∧ FC.IsSunflower S := by
  classical
  obtain ⟨hcard, hbig⟩ := hF
  have hFfin : F.Finite := Set.finite_of_ncard_pos (by omega)
  have hAfin : ∀ A ∈ F, A.Finite := fun A hA =>
    Set.finite_of_ncard_pos (by rw [hcard A hA]; exact hn)
  -- Turn `F` into a `Finset (Finset α)`.
  let g : Set α → Finset α := fun A => if h : A.Finite then h.toFinset else ∅
  have hg : ∀ A ∈ F, (g A : Set α) = A := by
    intro A hA
    simp [g, hAfin A hA]
  have hginj : Set.InjOn g F := by
    intro A hA B hB hAB
    rw [← hg A hA, ← hg B hB, hAB]
  let FF : Finset (Finset α) := hFfin.toFinset.image g
  have hFFcard : FF.card = F.ncard := by
    rw [Finset.card_image_of_injOn (by simpa using hginj), Set.ncard_eq_toFinset_card _ hFfin]
  have hFFmem : ∀ B ∈ FF, ∃ A ∈ F, g A = B := by
    intro B hB
    simpa [FF] using hB
  have hFFk : ∀ B ∈ FF, B.card = n := by
    intro B hB
    obtain ⟨A, hA, rfl⟩ := hFFmem B hB
    have := hcard A hA
    rw [← hg A hA, Set.ncard_coe_finset] at this
    exact this
  obtain ⟨G, hGF, hGr, K, hK⟩ := hC α FF hFFk (by omega)
  obtain ⟨G', hG'G, hG'k⟩ := Finset.exists_subset_card_eq (show k ≤ G.card by omega)
  refine ⟨(fun B : Finset α => (B : Set α)) '' (G' : Set (Finset α)), ?_, ?_, (K : Set α), ?_⟩
  · rintro _ ⟨B, hB, rfl⟩
    obtain ⟨A, hA, rfl⟩ := hFFmem B (hGF (hG'G hB))
    show (g A : Set α) ∈ F
    rw [hg A hA]
    exact hA
  · rw [Set.ncard_image_of_injective _ Finset.coe_injective, Set.ncard_coe_finset, hG'k]
  · rintro _ ⟨A, hA, rfl⟩ _ ⟨B, hB, rfl⟩ hAB
    have hne : A ≠ B := fun h => hAB (by rw [h])
    rw [← Finset.coe_inter, hK A (hG'G hA) B (hG'G hB) hne]

/-- OpenAI's sunflower statement implies the registry's `erdos_20`, which the registry lists as
open. -/
theorem fc_erdos_20_of_oai (h : OAI.Sunflower.ErdosRadoSunflower.{0}) : FC.erdos_20 := by
  classical
  choose C hC1 hC using fun k : ℕ => h (max k 3) (le_max_right _ _)
  refine ⟨fun k => C k + 2, fun n k hn => ?_⟩
  have hle : FC.f n k ≤ C k ^ n + 1 := by
    apply Nat.sInf_le
    intro α F hF
    exact mem_threshold (le_max_left k 3) hn (fun β F' => hC k n β F') F hF
  have h1 : C k ^ n < (C k + 1) ^ n := Nat.pow_lt_pow_left (by omega) hn.ne'
  have h2 : (C k + 1) ^ n < (C k + 2) ^ n := Nat.pow_lt_pow_left (by omega) hn.ne'
  show FC.f n k < (C k + 2) ^ n
  omega

end GAOStudy.ErdosRegistryBridges
