import Mathlib.GroupTheory.QuotientGroup.Basic
import Mathlib.Tactic

/-! # Zassenhaus's lemma and the Schreier refinement theorem -/

open Subgroup

namespace Thousand.AlgebraSchreier

variable {G : Type*} [Group G]

/-- `H` is a normal subgroup of `K`, both being subgroups of `G`. -/
def NormalIn (H K : Subgroup G) : Prop := H ≤ K ∧ (H.subgroupOf K).Normal

theorem normalIn_iff {H K : Subgroup G} : NormalIn H K ↔ H ≤ K ∧ K ≤ normalizer (H : Set G) :=
  and_congr_right fun h => normal_subgroupOf_iff_le_normalizer h

/-- The factor groups `K / H` and `K' / H'` are defined and isomorphic. -/
def FactorIso (H K H' K' : Subgroup G) : Prop :=
  ∃ (_ : (H.subgroupOf K).Normal) (_ : (H'.subgroupOf K').Normal),
    Nonempty (K ⧸ H.subgroupOf K ≃* K' ⧸ H'.subgroupOf K')

theorem FactorIso.symm {H K H' K' : Subgroup G} : FactorIso H K H' K' → FactorIso H' K' H K :=
  fun ⟨n, n', ⟨e⟩⟩ => ⟨n', n, ⟨e.symm⟩⟩

theorem FactorIso.trans {H K H' K' H'' K'' : Subgroup G} :
    FactorIso H K H' K' → FactorIso H' K' H'' K'' → FactorIso H K H'' K'' :=
  fun ⟨n, _, ⟨e⟩⟩ ⟨_, n'', ⟨e'⟩⟩ => ⟨n, n'', ⟨e.trans e'⟩⟩

/-- The second isomorphism theorem in terms of `FactorIso`. -/
theorem factorIso_sup {X N : Subgroup G} (h : X ≤ normalizer (N : Set G)) :
    FactorIso (N ⊓ X) X N (X ⊔ N) := by
  rw [FactorIso, inf_subgroupOf_right]
  exact ⟨normal_subgroupOf_of_le_normalizer h, normal_subgroupOf_sup_of_le_normalizer h,
    ⟨QuotientGroup.quotientInfEquivProdNormalizerQuotient _ _ h⟩⟩

theorem le_normalizer_inf {X A B : Subgroup G} (hA : X ≤ normalizer (A : Set G))
    (hB : X ≤ normalizer (B : Set G)) : X ≤ normalizer ((A ⊓ B : Subgroup G) : Set G) := by
  intro x hx
  have h1 := mem_normalizer_iff.1 (hA hx)
  have h2 := mem_normalizer_iff.1 (hB hx)
  exact mem_normalizer_iff.2 fun h => by simpa using and_congr (h1 h) (h2 h)

/-- `A (A' ∩ B') = (A' ∩ B') · A (A' ∩ B)`, and `A' ∩ B'` normalizes `A (A' ∩ B)`. -/
theorem zassenhaus_aux {A A' B B' : Subgroup G} (hA : NormalIn A A') (hB : NormalIn B B') :
    A' ⊓ B' ≤ normalizer ((A ⊔ (A' ⊓ B) : Subgroup G) : Set G) ∧
      (A' ⊓ B') ⊔ (A ⊔ (A' ⊓ B)) = A ⊔ (A' ⊓ B') ∧
      (A ⊔ (A' ⊓ B)) ⊓ (A' ⊓ B') = (A ⊓ B') ⊔ (A' ⊓ B) := by
  rw [normalIn_iff] at hA hB
  refine ⟨?_, ?_, ?_⟩
  · refine le_trans (le_inf (inf_le_left.trans hA.2) ?_) (inf_normalizer_le_normalizer_sup _ _)
    exact le_normalizer_inf (inf_le_left.trans le_normalizer) (inf_le_right.trans hB.2)
  · refine le_antisymm (sup_le le_sup_right (sup_le le_sup_left ?_)) (sup_le ?_ le_sup_left)
    · exact (inf_le_inf_left _ hB.1).trans le_sup_right
    · exact le_sup_left.trans le_sup_right
  · refine le_antisymm ?_ (sup_le (le_inf ?_ ?_) (le_inf le_sup_right (inf_le_inf_left _ hB.1)))
    · rintro x ⟨hx, hx'⟩
      have hx1 : x ∈ ((A ⊔ (A' ⊓ B) : Subgroup G) : Set G) := hx
      rw [coe_mul_of_right_le_normalizer_left A (A' ⊓ B) (inf_le_left.trans hA.2)] at hx1
      obtain ⟨a, ha, c, hc, rfl⟩ := Set.mem_mul.1 hx1
      refine mul_mem (mem_sup_left ⟨ha, ?_⟩) (mem_sup_right hc)
      have h1 : a * c * c⁻¹ ∈ B' := mul_mem hx'.2 (inv_mem (hB.1 hc.2))
      simpa using h1
    · exact inf_le_left.trans le_sup_left
    · exact inf_le_inf_right _ hA.1

theorem normalIn_mix {A A' B B' : Subgroup G} (hA : NormalIn A A') (hB : NormalIn B B') :
    NormalIn (A ⊔ (A' ⊓ B)) (A ⊔ (A' ⊓ B')) := by
  obtain ⟨h1, h2, -⟩ := zassenhaus_aux hA hB
  rw [normalIn_iff]
  rw [← h2]
  exact ⟨le_sup_right, sup_le h1 le_normalizer⟩

/-- **Zassenhaus's butterfly lemma**: for `A ⊴ A'` and `B ⊴ B'` the factor groups
`A (A' ∩ B') / A (A' ∩ B)` and `B (B' ∩ A') / B (B' ∩ A)` are isomorphic. -/
theorem zassenhaus {A A' B B' : Subgroup G} (hA : NormalIn A A') (hB : NormalIn B B') :
    FactorIso (A ⊔ (A' ⊓ B)) (A ⊔ (A' ⊓ B')) (B ⊔ (B' ⊓ A)) (B ⊔ (B' ⊓ A')) := by
  obtain ⟨h1, h2, h3⟩ := zassenhaus_aux hA hB
  obtain ⟨h1', h2', h3'⟩ := zassenhaus_aux hB hA
  have e := factorIso_sup h1
  have e' := factorIso_sup h1'
  rw [h2, h3] at e
  rw [h2', h3', inf_comm B' A', inf_comm B A', inf_comm B' A, sup_comm (A' ⊓ B)] at e'
  rw [inf_comm B' A', inf_comm B' A]
  exact e.symm.trans e'

/-- A subnormal series `1 = H₀ ⊴ H₁ ⊴ ⋯ ⊴ Hₙ = G`; repetitions are allowed. -/
structure SubnormalSeries (G : Type*) [Group G] where
  length : ℕ
  term : Fin (length + 1) → Subgroup G
  term_zero : term 0 = ⊥
  term_last : term (Fin.last length) = ⊤
  normalIn (i : Fin length) : NormalIn (term i.castSucc) (term i.succ)

namespace SubnormalSeries

/-- `S` is a refinement of `T`: the terms of `T` occur among those of `S`, in order. -/
def Refines (S T : SubnormalSeries G) : Prop :=
  ∃ f : Fin (T.length + 1) → Fin (S.length + 1), StrictMono f ∧ ∀ i, S.term (f i) = T.term i

/-- Two subnormal series are equivalent if there is a bijection between their steps such that
corresponding factor groups are isomorphic. -/
def Equivalent (S T : SubnormalSeries G) : Prop :=
  ∃ e : Fin S.length ≃ Fin T.length, ∀ i,
    FactorIso (S.term i.castSucc) (S.term i.succ) (T.term (e i).castSucc) (T.term (e i).succ)

/-- The terms of a series, continued by `G`. -/
def ext (S : SubnormalSeries G) (i : ℕ) : Subgroup G :=
  if h : i < S.length + 1 then S.term ⟨i, h⟩ else ⊤

theorem ext_zero (S : SubnormalSeries G) : S.ext 0 = ⊥ := by
  rw [ext, dif_pos (by omega)]; exact S.term_zero

theorem ext_top (S : SubnormalSeries G) {i : ℕ} (h : S.length ≤ i) : S.ext i = ⊤ := by
  rw [ext]
  split_ifs with h1
  · obtain rfl : i = S.length := by omega
    exact S.term_last
  · rfl

theorem ext_normalIn (S : SubnormalSeries G) (i : ℕ) : NormalIn (S.ext i) (S.ext (i + 1)) := by
  by_cases h : i < S.length
  · have := S.normalIn ⟨i, h⟩
    rw [ext, ext, dif_pos (by omega), dif_pos (by omega)]
    exact this
  · rw [S.ext_top (by omega : S.length ≤ i + 1)]
    rw [S.ext_top (by omega : S.length ≤ i)]
    exact normalIn_iff.2 ⟨le_rfl, le_normalizer⟩

/-- `Sᵢ (Sᵢ₊₁ ∩ Tⱼ)`. -/
def mix (S T : SubnormalSeries G) (i j : ℕ) : Subgroup G := S.ext i ⊔ (S.ext (i + 1) ⊓ T.ext j)

theorem mix_last (S T : SubnormalSeries G) (i : ℕ) {j : ℕ} (h : T.length ≤ j) :
    S.mix T i j = S.ext (i + 1) := by
  rw [mix, T.ext_top h, inf_top_eq, sup_eq_right]; exact (S.ext_normalIn i).1

theorem mix_zero (S T : SubnormalSeries G) (i : ℕ) : S.mix T i 0 = S.ext i := by
  rw [mix, T.ext_zero, inf_bot_eq, sup_bot_eq]

theorem mix_succ (S T : SubnormalSeries G) (q : ℕ) :
    S.mix T ((q + 1) / (T.length + 1)) ((q + 1) % (T.length + 1)) =
      S.mix T (q / (T.length + 1)) (q % (T.length + 1) + 1) := by
  have hn : 0 < T.length + 1 := by omega
  by_cases h : q % (T.length + 1) + 1 = T.length + 1
  · have h1 : q + 1 = (T.length + 1) * (q / (T.length + 1) + 1) := by
      have := Nat.div_add_mod q (T.length + 1)
      rw [mul_add]; omega
    rw [h1, Nat.mul_div_cancel_left _ hn, Nat.mul_mod_right, mix_zero, mix_last _ _ _ (by omega)]
  · have h0 := Nat.mod_lt q hn
    have h1 : q + 1 = (T.length + 1) * (q / (T.length + 1)) + (q % (T.length + 1) + 1) := by
      have := Nat.div_add_mod q (T.length + 1)
      omega
    have h2 : (q + 1) / (T.length + 1) = q / (T.length + 1) := by
      conv_lhs => rw [h1]
      rw [Nat.mul_add_div hn, Nat.div_eq_of_lt (a := q % (T.length + 1) + 1) (by omega), add_zero]
    have h3 : (q + 1) % (T.length + 1) = q % (T.length + 1) + 1 := by
      conv_lhs => rw [h1]
      rw [Nat.mul_add_mod, Nat.mod_eq_of_lt (by omega)]
    rw [h2, h3]

/-- The Schreier refinement of `S` by `T`, with terms `Sᵢ (Sᵢ₊₁ ∩ Tⱼ)` in lexicographic order. -/
def refinement (S T : SubnormalSeries G) : SubnormalSeries G where
  length := (S.length + 1) * (T.length + 1)
  term q := S.mix T (q / (T.length + 1)) (q % (T.length + 1))
  term_zero := by simp [mix_zero, ext_zero]
  term_last := by
    rw [Fin.val_last, Nat.mul_div_cancel _ (by omega), Nat.mul_mod_left, mix_zero, ext_top _ (by omega)]
  normalIn q := by
    rw [Fin.val_succ, mix_succ]
    exact normalIn_mix (S.ext_normalIn _) (T.ext_normalIn _)

theorem refinement_refines (S T : SubnormalSeries G) : (S.refinement T).Refines S := by
  have hlt (i : Fin (S.length + 1)) :
      (i : ℕ) * (T.length + 1) < (S.length + 1) * (T.length + 1) + 1 :=
    Nat.lt_succ_of_le (Nat.mul_le_mul_right _ i.2.le)
  refine ⟨fun i => ⟨i * (T.length + 1), hlt i⟩, ?_, ?_⟩
  · intro i j hij
    exact Nat.mul_lt_mul_of_pos_right (Fin.lt_def.1 hij) (by omega)
  · intro i
    change S.mix T (i * (T.length + 1) / (T.length + 1)) (i * (T.length + 1) % (T.length + 1)) = _
    rw [Nat.mul_div_cancel _ (by omega), Nat.mul_mod_left, mix_zero, ext, dif_pos i.2]

theorem refinement_equivalent (S T : SubnormalSeries G) :
    (S.refinement T).Equivalent (T.refinement S) := by
  let e : Fin ((S.length + 1) * (T.length + 1)) ≃ Fin ((T.length + 1) * (S.length + 1)) :=
    finProdFinEquiv.symm.trans ((Equiv.prodComm _ _).trans finProdFinEquiv)
  refine ⟨e, fun q => ?_⟩
  have he : ((e q : Fin _) : ℕ) = q / (T.length + 1) + (S.length + 1) * (q % (T.length + 1)) := rfl
  have hlt : (q : ℕ) / (T.length + 1) < S.length + 1 :=
    Nat.div_lt_of_lt_mul (by rw [mul_comm]; exact q.2)
  have h1 : ((e q : Fin _) : ℕ) / (S.length + 1) = q % (T.length + 1) := by
    rw [he, Nat.add_mul_div_left _ _ (by omega), Nat.div_eq_of_lt hlt, zero_add]
  have h2 : ((e q : Fin _) : ℕ) % (S.length + 1) = q / (T.length + 1) := by
    rw [he, Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt hlt]
  change FactorIso (S.mix T (q / (T.length + 1)) (q % (T.length + 1)))
    (S.mix T ((q + 1) / (T.length + 1)) ((q + 1) % (T.length + 1)))
    (T.mix S ((e q : ℕ) / (S.length + 1)) ((e q : ℕ) % (S.length + 1)))
    (T.mix S (((e q : ℕ) + 1) / (S.length + 1)) (((e q : ℕ) + 1) % (S.length + 1)))
  rw [mix_succ, mix_succ, h1, h2]
  exact zassenhaus (S.ext_normalIn _) (T.ext_normalIn _)

end SubnormalSeries

open SubnormalSeries

/-- Q7432872, **Schreier refinement theorem**: any two subnormal series of a group have equivalent
refinements, that is refinements of the same length whose factor groups are isomorphic up to a
permutation. -/
theorem schreier_refinement (S T : SubnormalSeries G) :
    ∃ S' T' : SubnormalSeries G, S'.Refines S ∧ T'.Refines T ∧ S'.Equivalent T' :=
  ⟨S.refinement T, T.refinement S, S.refinement_refines T, T.refinement_refines S,
    S.refinement_equivalent T⟩

end Thousand.AlgebraSchreier
