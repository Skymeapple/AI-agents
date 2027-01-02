import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.FiniteDimensional.Basic
import Mathlib.Tactic

/-! # The perfect graph theorem -/

namespace Thousand.PerfectGraph

open Finset

variable {V : Type*}

/-- A finite graph is perfect if in every induced subgraph the chromatic number is equal to the size of the largest clique. -/
def IsPerfect (G : SimpleGraph V) : Prop := ∀ W : Set V, (G.induce W).chromaticNumber = (G.induce W).cliqueNum

/-- `W` can be properly coloured with the colours `0, …, k - 1`. -/
def Col (G : SimpleGraph V) (W : Finset V) (k : ℕ) : Prop := ∃ c : V → ℕ, (∀ v ∈ W, c v < k) ∧ ∀ u ∈ W, ∀ v ∈ W, G.Adj u v → c u ≠ c v

/-- The induced subgraph on `W` can be coloured with as many colours as a clique in `W` has vertices. -/
def Good (G : SimpleGraph V) (W : Finset V) : Prop := ∃ k, Col G W k ∧ ∃ C ⊆ W, G.IsClique (C : Set V) ∧ C.card = k

/-- Lovász' condition: every `W` has at most as many vertices as the product of the sizes of a clique and of an independent set in `W`. -/
def Cond (G : SimpleGraph V) : Prop := ∀ W : Finset V, ∃ C ⊆ W, ∃ S ⊆ W, G.IsClique (C : Set V) ∧ G.IsIndepSet (S : Set V) ∧ W.card ≤ C.card * S.card

theorem Cond.compl {G : SimpleGraph V} (h : Cond G) : Cond Gᶜ := by
  intro W
  obtain ⟨C, hC, S, hS, h1, h2, h3⟩ := h W
  exact ⟨S, hS, C, hC, (G.isClique_compl).2 h2, (G.isIndepSet_compl).2 h1, by rw [mul_comm]; exact h3⟩

/-- Gasparian's proof: a smallest set of vertices that is not good would give too many linearly independent vectors. -/
theorem Cond.good {G : SimpleGraph V} (h : Cond G) (W : Finset V) : Good G W := by
  classical
  induction W using Finset.strongInduction with
  | H W ih =>
    by_contra hW
    have hWne : W.Nonempty := by
      rw [nonempty_iff_ne_empty]; rintro rfl
      exact hW ⟨0, ⟨fun _ => 0, by simp, by simp⟩, ∅, by simp, by simp, rfl⟩
    -- a largest clique and a largest independent set
    obtain ⟨C0, hC0, hmaxC⟩ := exists_max_image (W.powerset.filter fun C : Finset V => G.IsClique (C : Set V)) card ⟨∅, by simp⟩
    obtain ⟨S0, hS0, hmaxS⟩ := exists_max_image (W.powerset.filter fun S : Finset V => G.IsIndepSet (S : Set V)) card ⟨∅, by simp⟩
    simp only [mem_filter, mem_powerset] at hC0 hS0 hmaxC hmaxS
    set ω := C0.card with hω
    have hle : W.card ≤ ω * S0.card := by
      obtain ⟨C, hC, S, hS, h1, h2, h3⟩ := h W
      exact h3.trans (Nat.mul_le_mul (hmaxC C ⟨hC, h1⟩) (hmaxS S ⟨hS, h2⟩))
    have hpos : 0 < ω * S0.card := lt_of_lt_of_le hWne.card_pos hle
    -- no independent set meets all the largest cliques
    have claim : ∀ S ⊆ W, G.IsIndepSet (S : Set V) → ∃ C ⊆ W, G.IsClique (C : Set V) ∧ C.card = ω ∧ Disjoint S C := by
      intro S hS hSi
      rcases S.eq_empty_or_nonempty with rfl | hne
      · exact ⟨C0, hC0.1, hC0.2, rfl, disjoint_empty_left _⟩
      obtain ⟨k, ⟨c, hc1, hc2⟩, C, hC, hCc, hCk⟩ := ih (W \ S) (sdiff_ssubset hS hne)
      have hCW := hC.trans sdiff_subset
      have hk : k ≤ ω := hCk ▸ hmaxC C ⟨hCW, hCc⟩
      rcases hk.lt_or_eq with hlt | heq
      · exfalso
        refine hW ⟨ω, ⟨fun v => if v ∈ S then k else c v, fun v hv => ?_, fun u hu v hv huv => ?_⟩, C0, hC0.1, hC0.2, rfl⟩
        · simp only []
          split_ifs with hvS
          · exact hlt
          · exact (hc1 v (mem_sdiff.2 ⟨hv, hvS⟩)).trans hlt
        · simp only []
          by_cases h1 : u ∈ S <;> by_cases h2 : v ∈ S
          · exact absurd huv (hSi h1 h2 huv.ne)
          · rw [if_pos h1, if_neg h2]; exact (hc1 v (mem_sdiff.2 ⟨hv, h2⟩)).ne'
          · rw [if_neg h1, if_pos h2]; exact (hc1 u (mem_sdiff.2 ⟨hu, h1⟩)).ne
          · rw [if_neg h1, if_neg h2]; exact hc2 u (mem_sdiff.2 ⟨hu, h1⟩) v (mem_sdiff.2 ⟨hv, h2⟩) huv
      · exact ⟨C, hCW, hCc, hCk.trans heq, disjoint_of_subset_right hC disjoint_sdiff⟩
    -- the colourings of the sets without one vertex
    have col : ∀ s : S0, ∃ c : V → ℕ, (∀ v ∈ W.erase s, c v < ω) ∧ ∀ u ∈ W.erase s, ∀ v ∈ W.erase s, G.Adj u v → c u ≠ c v := by
      intro s
      obtain ⟨k, ⟨c, hc1, hc2⟩, C, hC, hCc, hCk⟩ := ih (W.erase s) (erase_ssubset (hS0.1 s.2))
      have hk : k ≤ ω := hCk ▸ hmaxC C ⟨hC.trans (erase_subset _ _), hCc⟩
      exact ⟨c, fun v hv => (hc1 v hv).trans_le hk, hc2⟩
    choose c hc1 hc2 using col
    let A : Option (S0 × Fin ω) → Finset V := fun i => match i with
      | none => S0
      | some (s, j) => (W.erase s).filter fun v => c s v = j
    have hAW : ∀ i, A i ⊆ W := by
      rintro (_ | ⟨s, j⟩)
      · exact hS0.1
      · exact (filter_subset _ _).trans (erase_subset _ _)
    have hAi : ∀ i, G.IsIndepSet (A i : Set V) := by
      rintro (_ | ⟨s, j⟩)
      · exact hS0.2
      · intro u hu v hv _ huv
        have hu' := mem_filter.1 (mem_coe.1 hu); have hv' := mem_filter.1 (mem_coe.1 hv)
        exact hc2 s u hu'.1 v hv'.1 huv (hu'.2.trans hv'.2.symm)
    have one : ∀ i, ∀ C : Finset V, G.IsClique (C : Set V) → (A i ∩ C).card ≤ 1 := by
      intro i C hC
      refine card_le_one.2 fun u hu v hv => ?_
      rw [mem_inter] at hu hv
      by_contra huv
      exact hAi i (mem_coe.2 hu.1) (mem_coe.2 hv.1) huv (hC (mem_coe.2 hu.2) (mem_coe.2 hv.2) huv)
    have total : ∀ C ⊆ W, C.card = ω → ∑ i, (A i ∩ C).card = ω * S0.card := by
      intro C hC hCω
      rw [Fintype.sum_option, Fintype.sum_prod_type]
      have h1 : ∀ s : S0, ∑ j : Fin ω, (A (some (s, j)) ∩ C).card + (if (s : V) ∈ C then 1 else 0) = ω := by
        intro s
        have h2 : ∑ j : Fin ω, (A (some (s, j)) ∩ C).card = (C.erase s).card := by
          have h3 : ∀ v ∈ C.erase s, c s v ∈ range ω := fun v hv => mem_range.2 (hc1 s v (erase_subset_erase _ hC hv))
          rw [card_eq_sum_card_fiberwise h3, sum_range]
          refine sum_congr rfl fun j _ => congrArg card ?_
          ext v
          simp only [A, mem_inter, mem_filter, mem_erase]
          exact ⟨fun h => ⟨⟨h.1.1.1, h.2⟩, h.1.2⟩, fun h => ⟨⟨⟨h.1.1, hC h.1.2⟩, h.2⟩, h.1.2⟩⟩
        rw [h2]
        split_ifs with hs
        · rw [card_erase_add_one hs, hCω]
        · rw [erase_eq_of_notMem hs, hCω, add_zero]
      have h2 : ∑ s : S0, (if (s : V) ∈ C then 1 else 0) = (A none ∩ C).card := by
        rw [sum_coe_sort S0 fun s => if s ∈ C then 1 else 0, ← card_filter, filter_mem_eq_inter]
      have h3 := sum_congr rfl fun (s : S0) (_ : s ∈ univ) => h1 s
      rw [sum_add_distrib, h2, sum_const, card_univ, Fintype.card_coe, smul_eq_mul] at h3
      rw [add_comm, h3, mul_comm]
    have hcard : Fintype.card (Option (S0 × Fin ω)) = ω * S0.card + 1 := by simp [mul_comm]
    choose C hCW hCc hCω hCd using fun i => claim (A i) (hAW i) (hAi i)
    have mat : ∀ i j, (A i ∩ C j).card = if i = j then 0 else 1 := by
      intro i j
      split_ifs with hij
      · rw [hij, card_eq_zero]; exact disjoint_iff_inter_eq_empty.1 (hCd j)
      · refine le_antisymm (one i _ (hCc j)) ?_
        by_contra h0
        have h1 := total (C j) (hCW j) (hCω j)
        have h2 : ∑ k, (A k ∩ C j).card < ∑ k : Option (S0 × Fin ω), if k = j then 0 else 1 := by
          refine sum_lt_sum (fun k _ => ?_) ⟨i, mem_univ _, by rw [if_neg hij]; omega⟩
          split_ifs with hk
          · rw [hk, (card_eq_zero.2 (disjoint_iff_inter_eq_empty.1 (hCd j)))]
          · exact one k _ (hCc j)
        have h3 : ∑ k : Option (S0 × Fin ω), (if k = j then 0 else 1) + 1 = Fintype.card (Option (S0 × Fin ω)) := by
          have : ∀ k : Option (S0 × Fin ω), (if k = j then 0 else 1) + (if k = j then 1 else 0) = 1 := fun k => by split_ifs <;> rfl
          have := sum_congr rfl fun (k : Option (S0 × Fin ω)) (_ : k ∈ univ) => this k
          rw [sum_add_distrib, sum_ite_eq' univ j, if_pos (mem_univ _), sum_const, card_univ, smul_eq_mul, mul_one] at this
          exact this
        omega
    -- the indicator functions are linearly independent
    have hli : LinearIndependent ℚ fun i (v : W) => if (v : V) ∈ A i then (1 : ℚ) else 0 := by
      rw [Fintype.linearIndependent_iff]
      intro x hx
      have h1 : ∀ j, ∑ i, x i = x j := by
        intro j
        have h2 : ∑ v : W, (if (v : V) ∈ C j then (1 : ℚ) else 0) * (∑ i, x i • fun v : W => if (v : V) ∈ A i then (1 : ℚ) else 0) v = 0 := by
          rw [hx]; simp
        simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Finset.mul_sum] at h2
        rw [sum_comm] at h2
        have h3 : ∀ i, ∑ v : W, (if (v : V) ∈ C j then (1 : ℚ) else 0) * (x i * if (v : V) ∈ A i then (1 : ℚ) else 0) = x i - if i = j then x i else 0 := by
          intro i
          have h4 : ∀ v : W, (if (v : V) ∈ C j then (1 : ℚ) else 0) * (x i * if (v : V) ∈ A i then (1 : ℚ) else 0) = x i * if (v : V) ∈ A i ∩ C j then 1 else 0 := by
            intro v; simp only [mem_inter]; by_cases h1 : (v : V) ∈ C j <;> by_cases h2 : (v : V) ∈ A i <;> simp [h1, h2]
          simp_rw [h4]
          rw [← mul_sum, sum_coe_sort W fun v => if v ∈ A i ∩ C j then (1 : ℚ) else 0, sum_boole, filter_mem_eq_inter,
            inter_eq_right.2 (inter_subset_left.trans (hAW i)), mat]
          split_ifs <;> simp
        simp_rw [h3] at h2
        rw [sum_sub_distrib, sum_ite_eq' univ j, if_pos (mem_univ _)] at h2
        linarith
      have h2 : ∑ i, x i = (Fintype.card (Option (S0 × Fin ω)) : ℚ) * ∑ i, x i := by
        conv_lhs => rw [sum_congr rfl fun i _ => (h1 i).symm]
        rw [sum_const, card_univ, nsmul_eq_mul]
      rw [hcard] at h2
      push_cast at h2
      have h3 : ((ω : ℚ) * S0.card) * ∑ i, x i = 0 := by linarith
      have h4 : ((ω : ℚ) * S0.card) ≠ 0 := by exact_mod_cast hpos.ne'
      intro i; rw [← h1 i]; exact (mul_eq_zero.1 h3).resolve_left h4
    have := hli.fintype_card_le_finrank
    rw [hcard, Module.finrank_fintype_fun_eq_card, Fintype.card_coe] at this
    omega

theorem isPerfect_of_good {G : SimpleGraph V} [Finite V] (h : ∀ W, Good G W) : IsPerfect G := by
  classical
  intro W
  obtain ⟨k, ⟨c, hc1, hc2⟩, C, hC, hCc, hCk⟩ := h W.toFinite.toFinset
  have h1 : (G.induce W).Colorable k := ⟨SimpleGraph.Coloring.mk (fun v => ⟨c v, hc1 v (by simp)⟩) fun {u v} huv h => hc2 u (by simp) v (by simp) huv (Fin.ext_iff.1 h)⟩
  have h2 : k ≤ (G.induce W).cliqueNum := by
    have hCW : ∀ v ∈ C, v ∈ W := fun v hv => by simpa using hC hv
    have h3 : (G.induce W).IsClique ((C.subtype (· ∈ W) : Finset W) : Set W) := by
      intro u hu v hv huv
      exact hCc (by simpa using hu) (by simpa using hv) fun h => huv (Subtype.ext h)
    have := h3.card_le_cliqueNum
    rwa [card_subtype, filter_true_of_mem hCW, hCk] at this
  exact le_antisymm (h1.chromaticNumber_le.trans (by exact_mod_cast h2)) SimpleGraph.cliqueNum_le_chromaticNumber

theorem cond_of_isPerfect {G : SimpleGraph V} [Finite V] (h : IsPerfect G) : Cond G := by
  classical
  intro W
  obtain ⟨C, hC⟩ := (G.induce (W : Set V)).exists_isNClique_cliqueNum
  set k := (G.induce (W : Set V)).cliqueNum with hk
  obtain ⟨c⟩ : (G.induce (W : Set V)).Colorable k := SimpleGraph.chromaticNumber_le_iff_colorable.1 (h W).le
  have e : ∀ T : Finset (W : Set V), T.map (Function.Embedding.subtype _) ⊆ W := fun T v hv => by
    obtain ⟨x, -, rfl⟩ := mem_map.1 hv; exact x.2
  have hCc : G.IsClique ((C.map (Function.Embedding.subtype _) : Finset V) : Set V) := by
    intro u hu v hv huv
    obtain ⟨x, hx, rfl⟩ := mem_map.1 (mem_coe.1 hu); obtain ⟨y, hy, rfl⟩ := mem_map.1 (mem_coe.1 hv)
    exact hC.isClique hx hy fun h => huv (congrArg _ h)
  rcases W.eq_empty_or_nonempty with rfl | ⟨w, hw⟩
  · exact ⟨∅, by simp, ∅, by simp, by simp, by simp [SimpleGraph.isIndepSet_iff], by simp⟩
  haveI : Nonempty (Fin k) := ⟨c ⟨w, hw⟩⟩
  obtain ⟨j, hj⟩ := Finite.exists_max fun j : Fin k => (univ.filter fun v : (W : Set V) => c v = j).card
  refine ⟨_, e C, _, e (univ.filter fun v => c v = j), hCc, ?_, ?_⟩
  · intro u hu v hv _ huv
    obtain ⟨x, hx, rfl⟩ := mem_map.1 (mem_coe.1 hu); obtain ⟨y, hy, rfl⟩ := mem_map.1 (mem_coe.1 hv)
    exact c.valid (show (G.induce (W : Set V)).Adj x y from huv) ((mem_filter.1 hx).2.trans (mem_filter.1 hy).2.symm)
  · rw [card_map, card_map, hC.card_eq]
    have h1 : W.card = ∑ j : Fin k, (univ.filter fun v : (W : Set V) => c v = j).card := by
      rw [← card_eq_sum_card_fiberwise (fun _ _ => mem_univ _), card_univ]; simp
    rw [h1]
    refine (sum_le_card_nsmul _ _ _ fun i _ => hj i).trans ?_
    simp

/-- Q2800071, **Perfect graph theorem** (Lovász): a finite graph is perfect if and only if its complement is perfect. -/
theorem perfect_graph_theorem [Finite V] (G : SimpleGraph V) : IsPerfect G ↔ IsPerfect Gᶜ := by
  have key : ∀ G : SimpleGraph V, IsPerfect G → IsPerfect Gᶜ := fun G h => isPerfect_of_good (cond_of_isPerfect h).compl.good
  exact ⟨key G, fun h => by have := key _ h; rwa [compl_compl] at this⟩

end Thousand.PerfectGraph
