import Mathlib

/-!
# Erdős #138 (van der Waerden numbers): OpenAI's statement implies the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/QuantitativeVanDerWaerden.lean` (family 160),
`uniform_lower_bound`: for all large `k` and all `r ≥ 2`, `W(r, k) > k^{k·log₂ r / 100000}`. Here
`W(r, k)` is OpenAI's van der Waerden number, defined through colourings of `ℕ` and progressions
inside `[0, N)`.

formal-conjectures, `ErdosProblems/138.lean`, `erdos_138` (commit `017f9f7`, marked solved citing
OpenAI): `W(k)^{1/k} → ∞`, where `W(k)` is the registry's own 2-colour van der Waerden number,
defined through colourings of `{1, …, N}` and its `IsAPOfLength` predicate.

Both sides are copied word for word. The bridge has three steps:
* `guarantee_nonempty`: the registry's `W(k)` is an `sInf`, which is `0` for an empty set, so we
  first prove the finite van der Waerden theorem in the registry's form. It is derived from
  Mathlib's Hales–Jewett theorem, keeping track of where the progression lies.
* `oai_W_le`: every registry witness `N` is an OpenAI witness, so OpenAI's `W(2, k)` is at most the
  registry's `W(k)` for `k ≥ 2`.
* `fc_erdos_138_of_oai`: then `W(k)^{1/k} ≥ k^{1/100000} → ∞`.
-/

open Filter

namespace GAOStudy.Erdos138Bridge

/- OpenAI, verbatim. -/
namespace OAI

universe u

def MonoAP {α : Type u} (c : ℕ → α) (k a d : ℕ) : Prop :=
  ∀ j < k, c (a + j * d) = c a

def HasMonoAP {α : Type u} (c : ℕ → α) (k N : ℕ) : Prop :=
  ∃ a d, 0 < d ∧ a + (k - 1) * d < N ∧ MonoAP c k a d

def IsRamsey (α : Type u) (k N : ℕ) : Prop :=
  ∀ c : ℕ → α, HasMonoAP c k N

/-- The least positive Ramsey interval size. Statements about its Ramsey
property require a finiteness proof; no such proof is built into this definition. -/
noncomputable def W (r k : ℕ) : ℕ :=
  sInf {N : ℕ | 0 < N ∧ IsRamsey (Fin r) k N}

/-- An absolute quantitative lower bound, uniform over all color counts. -/
def UniformLowerBound : Prop :=
    ∃ K : ℕ, ∀ k ≥ K, ∀ r ≥ 2,
      (k : ℝ) ^ ((1 / 100000 : ℝ) * k * (Nat.log 2 r : ℝ)) < (W r k : ℝ)

end OAI

/- formal-conjectures, `FormalConjecturesForMathlib/Combinatorics/AP/Basic.lean` and
`ErdosProblems/138.lean`, verbatim up to dot notation. -/
namespace FC

section

variable {α : Type*} [AddCommMonoid α]

def IsAPOfLengthWith (s : Set α) (l : ℕ∞) (a d : α) : Prop :=
  ENat.card s = l ∧ s = {a + n • d | (n : ℕ) (_ : n < l)}

def IsAPOfLength (s : Set α) (l : ℕ∞) : Prop :=
  ∃ a d : α, IsAPOfLengthWith s l a d

def ContainsMonoAPofLength {κ : Type} [Finite κ] {M : Set α}
    (coloring : M → κ) (k : ℕ) : Prop :=
  ∃ c : κ, ∃ ap : Set M, IsAPOfLength ((·.1) '' ap) k ∧
    ∀ m ∈ ap, coloring m = c

end

def monoAP_guarantee_set (r k : ℕ) : Set ℕ :=
  { N | ∀ coloring : Finset.Icc 1 N → Fin r, ContainsMonoAPofLength coloring k}

noncomputable def monoAPNumber (r k : ℕ) : ℕ := sInf (monoAP_guarantee_set r k)

noncomputable abbrev W : ℕ → ℕ := monoAPNumber 2

def erdos_138 : Prop := atTop.Tendsto (fun k => (W k : ℝ)^(1/(k : ℝ))) atTop

end FC

/-! ## Finite van der Waerden, in the registry's form -/

/-- The set `{b, b + m, …, b + (k-1)m}` with `m > 0` is a registry progression of length `k`. -/
theorem isAPOfLength_range {b m k : ℕ} (hm : 0 < m) :
    FC.IsAPOfLength ((fun x : ℕ => b + x * m) '' (Finset.range k : Set ℕ)) k := by
  refine ⟨b, m, ?_, ?_⟩
  · have hinj : Set.InjOn (fun x : ℕ => b + x * m) (Finset.range k : Set ℕ) := by
      intro x _ y _ hxy
      simpa [hm.ne'] using hxy
    change Set.encard _ = _
    rw [hinj.encard_image, Set.encard_coe_eq_coe_finsetCard, Finset.card_range]
  · ext x
    simp [smul_eq_mul, exists_prop]

/-- **Finite van der Waerden theorem** (registry form), from Mathlib's Hales–Jewett theorem. -/
theorem guarantee_nonempty_pos (r k : ℕ) (hr : 0 < r) (hk : 0 < k) :
    (FC.monoAP_guarantee_set r k).Nonempty := by
  classical
  haveI : NeZero k := ⟨hk.ne'⟩
  obtain ⟨ι, _, hι⟩ := Combinatorics.Line.exists_mono_in_high_dimension (Fin k) (Fin r)
  set N := Fintype.card ι * k with hN
  refine ⟨N, fun col => ?_⟩
  -- Colour `ℕ` by shifting the colouring of `{1, …, N}`.
  let C : ℕ → Fin r := fun m => if h : m + 1 ∈ Finset.Icc 1 N then col ⟨m + 1, h⟩ else ⟨0, hr⟩
  obtain ⟨l, c, hl⟩ := hι fun v => C (∑ i, (v i : ℕ))
  set s : Finset ι := Finset.univ.filter fun i => l.idxFun i = none
  have hs : 0 < s.card := Finset.card_pos.2 ⟨l.proper.choose, by simp [s, l.proper.choose_spec]⟩
  set b : ℕ := ∑ i, ((l.idxFun i).map (fun y : Fin k => (y : ℕ))).getD 0
  -- The sums along the line form a progression with difference `#s`.
  have hsum : ∀ x : Fin k, ∑ i, (l x i : ℕ) = b + x * s.card := by
    intro x
    have : ∀ i, (l x i : ℕ) = ((l.idxFun i).map (fun y : Fin k => (y : ℕ))).getD 0 +
        if l.idxFun i = none then (x : ℕ) else 0 := by
      intro i
      cases h : l.idxFun i <;> simp [h]
    rw [Finset.sum_congr rfl fun i _ => this i, Finset.sum_add_distrib, Finset.sum_ite,
      Finset.sum_const_zero, add_zero, Finset.sum_const, smul_eq_mul, mul_comm]
  have hbound : ∀ x : Fin k, ∑ i, (l x i : ℕ) < N := by
    intro x
    calc ∑ i, (l x i : ℕ) ≤ ∑ _i : ι, (k - 1) :=
          Finset.sum_le_sum fun i _ => Nat.le_sub_one_of_lt (l x i).2
      _ = Fintype.card ι * (k - 1) := by simp
      _ < N := by
          have : 0 < Fintype.card ι := Fintype.card_pos_iff.2 ⟨l.proper.choose⟩
          simp only [N]
          exact Nat.mul_lt_mul_of_pos_left (by omega) this
  have hmem : ∀ x : Fin k, b + x * s.card + 1 ∈ Finset.Icc 1 N := by
    intro x
    have := hbound x
    rw [hsum x] at this
    simp only [Finset.mem_Icc]
    omega
  refine ⟨c, {m | ∃ x : Fin k, (m : ℕ) = b + x * s.card + 1}, ?_, ?_⟩
  · have himg : ((·.1) '' {m : Finset.Icc 1 N | ∃ x : Fin k, (m : ℕ) = b + x * s.card + 1}) =
        (fun x : ℕ => (b + 1) + x * s.card) '' (Finset.range k : Set ℕ) := by
      ext y
      simp only [Set.mem_image, Set.mem_setOf_eq, Subtype.exists, Finset.coe_range, Set.mem_Iio]
      constructor
      · rintro ⟨m, hm, ⟨x, hx⟩, rfl⟩
        exact ⟨x, x.2, by omega⟩
      · rintro ⟨x, hx, rfl⟩
        refine ⟨(b + 1) + x * s.card, ?_, ⟨⟨x, hx⟩, by show (b + 1) + x * s.card = b + x * s.card + 1; omega⟩, rfl⟩
        have := hmem ⟨x, hx⟩
        simpa [add_right_comm] using this
    have := isAPOfLength_range (b := b + 1) (k := k) hs
    rw [← himg] at this
    exact this
  · rintro ⟨m, hm⟩ ⟨x, hx⟩
    simp only at hx
    have hC : C (∑ i, (l x i : ℕ)) = c := hl x
    rw [hsum x] at hC
    simp only [C, dif_pos (hmem x)] at hC
    rw [← hC]
    subst hx
    rfl

/-- The registry's `monoAP_guarantee_set_nonempty` (`ErdosProblems/138.lean`, listed there as
solved but given no proof): for every number of colours `r` and length `k` some `N` works. -/
theorem fc_monoAP_guarantee_set_nonempty (r k : ℕ) : (FC.monoAP_guarantee_set r k).Nonempty := by
  rcases Nat.eq_zero_or_pos r with rfl | hr
  · -- no colouring of `{1}` with zero colours exists
    exact ⟨1, fun col => (Fin.elim0 (col ⟨1, by simp⟩))⟩
  rcases Nat.eq_zero_or_pos k with rfl | hk
  · refine ⟨0, fun col => ⟨⟨0, hr⟩, ∅, ⟨0, 0, ?_, ?_⟩, by simp⟩⟩
    · simp
    · ext x; simp
  · exact guarantee_nonempty_pos r k hr hk

/-! ## Comparing the two van der Waerden numbers -/

/-- A registry witness is an OpenAI witness. -/
theorem oai_witness {k N : ℕ} (hk : 2 ≤ k) (hN : N ∈ FC.monoAP_guarantee_set 2 k) :
    0 < N ∧ OAI.IsRamsey (Fin 2) k N := by
  -- Any colouring of `ℕ`, read on `{1, …, N}` with a shift.
  have key : ∀ c : ℕ → Fin 2, ∃ a d : ℕ, 1 ≤ a ∧ 0 < d ∧ a + (k - 1) * d ≤ N ∧
      ∀ j < k, c (a + j * d - 1) = c (a - 1) := by
    intro c
    obtain ⟨cc, ap, ⟨a, d, hcard, hset⟩, hcol⟩ := hN (fun m => c (m.1 - 1))
    -- every term of the progression lies in the image of `ap`
    have hterm : ∀ j < k, ∃ m ∈ ap, (m : ℕ) = a + j * d := by
      intro j hj
      have : a + j • d ∈ ((·.1) '' ap) := by
        rw [hset]
        exact ⟨j, by exact_mod_cast hj, rfl⟩
      obtain ⟨m, hm, hmeq⟩ := this
      exact ⟨m, hm, by simpa [smul_eq_mul] using hmeq⟩
    have hd : 0 < d := by
      rcases Nat.eq_zero_or_pos d with rfl | hd
      · exfalso
        have hsing : ((·.1) '' ap) = {a} := by
          rw [hset]
          ext x
          simp only [smul_zero, add_zero, Set.mem_setOf_eq, Set.mem_singleton_iff]
          exact ⟨fun ⟨_, _, h⟩ => h.symm, fun h => ⟨0, by
            have : (0 : ℕ∞) < k := by exact_mod_cast (show 0 < k by omega)
            exact_mod_cast this, h.symm⟩⟩
        have : ENat.card ((·.1) '' ap) = 1 := by
          rw [hsing]; simp
        rw [hcard] at this
        have : (k : ℕ∞) = 1 := this
        norm_cast at this
        omega
      · exact hd
    obtain ⟨m0, hm0, hm0eq⟩ := hterm 0 (by omega)
    obtain ⟨mk, hmk, hmkeq⟩ := hterm (k - 1) (by omega)
    have ha1 : 1 ≤ a := by
      have := (Finset.mem_Icc.1 m0.2).1
      simp at hm0eq; omega
    have haN : a + (k - 1) * d ≤ N := by
      have := (Finset.mem_Icc.1 mk.2).2
      omega
    refine ⟨a, d, ha1, hd, haN, fun j hj => ?_⟩
    obtain ⟨m, hm, hmeq⟩ := hterm j hj
    have h1 := hcol m hm
    have h0 := hcol m0 hm0
    simp only at h1 h0
    rw [hmeq] at h1
    rw [hm0eq] at h0
    simp only [zero_mul, add_zero] at h0
    rw [h1, h0]
  obtain ⟨a, d, ha1, -, haN, -⟩ := key (fun _ => 0)
  refine ⟨by omega, fun c => ?_⟩
  obtain ⟨a, d, ha1, hd, haN, hmono⟩ := key c
  refine ⟨a - 1, d, hd, by omega, fun j hj => ?_⟩
  have := hmono j hj
  rwa [show a - 1 + j * d = a + j * d - 1 by omega]

/-- OpenAI's `W(2, k)` is at most the registry's `W(k)`, for `k ≥ 2`. -/
theorem oai_W_le {k : ℕ} (hk : 2 ≤ k) : OAI.W 2 k ≤ FC.W k := by
  apply le_csInf (fc_monoAP_guarantee_set_nonempty 2 k)
  intro N hN
  exact Nat.sInf_le (oai_witness hk hN)

/-- OpenAI's quantitative van der Waerden bound implies the registry's `erdos_138`. -/
theorem fc_erdos_138_of_oai (h : OAI.UniformLowerBound) : FC.erdos_138 := by
  obtain ⟨K, hK⟩ := h
  have hlow : ∀ᶠ k : ℕ in atTop, (k : ℝ) ^ (1 / 100000 : ℝ) ≤ (FC.W k : ℝ) ^ (1 / (k : ℝ)) := by
    filter_upwards [eventually_ge_atTop (max K 2)] with k hk
    have hk2 : 2 ≤ k := le_of_max_le_right hk
    have hkpos : (0 : ℝ) < k := by exact_mod_cast (show 0 < k by omega)
    have hb := hK k (le_of_max_le_left hk) 2 le_rfl
    have hlog : (Nat.log 2 2 : ℝ) = 1 := by rw [Nat.log_eq_one_iff.2 (by norm_num)]; norm_num
    rw [hlog, mul_one] at hb
    have hW : (k : ℝ) ^ ((1 / 100000 : ℝ) * k) ≤ (FC.W k : ℝ) :=
      hb.le.trans (by exact_mod_cast oai_W_le hk2)
    calc (k : ℝ) ^ (1 / 100000 : ℝ)
        = ((k : ℝ) ^ ((1 / 100000 : ℝ) * k)) ^ (1 / (k : ℝ)) := by
          rw [← Real.rpow_mul hkpos.le]
          congr 1
          field_simp
      _ ≤ (FC.W k : ℝ) ^ (1 / (k : ℝ)) :=
          Real.rpow_le_rpow (by positivity) hW (by positivity)
  exact tendsto_atTop_mono' atTop hlow
    ((tendsto_rpow_atTop (by norm_num)).comp tendsto_natCast_atTop_atTop)

end GAOStudy.Erdos138Bridge
