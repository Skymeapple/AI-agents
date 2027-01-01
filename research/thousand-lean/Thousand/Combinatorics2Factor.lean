import Mathlib.Combinatorics.Hall.Basic
import Mathlib.Combinatorics.SimpleGraph.DegreeSum
import Mathlib.Combinatorics.Enumerative.DoubleCounting
import Mathlib.Tactic

/-! # Petersen's 2-factor theorem -/

namespace Thousand.TwoFactor

open Finset

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- A relation in which every element has exactly `k` successors and `k` predecessors is the disjoint union of the graphs
of `k` permutations. -/
theorem decompose (k : ℕ) : ∀ (D : V → V → Prop) [DecidableRel D], (∀ v, #{w | D v w} = k) → (∀ w, #{v | D v w} = k) →
    ∃ σ : Fin k → Equiv.Perm V, (∀ i v, D v (σ i v)) ∧ (∀ i j v, σ i v = σ j v → i = j) ∧
      ∀ v w, D v w → ∃ i, σ i v = w := by
  classical
  induction k with
  | zero =>
    intro D _ h1 _
    refine ⟨Fin.elim0, fun i => i.elim0, fun i => i.elim0, fun v w h => ?_⟩
    have := h1 v
    rw [card_eq_zero, filter_eq_empty_iff] at this
    exact absurd h (this (mem_univ w))
  | succ k ih =>
    intro D _ h1 h2
    obtain ⟨f, hf, hf'⟩ := (all_card_le_biUnion_card_iff_exists_injective fun v => ({w | D v w} : Finset V)).1 (by
      intro s
      refine Nat.le_of_mul_le_mul_right (c := k + 1) ?_ (Nat.succ_pos k)
      refine card_mul_le_card_mul (r := D) (fun v hv => ?_) fun w hw => ?_
      · rw [← h1 v]
        refine card_le_card fun w hw => ?_
        have hw := (mem_filter.1 hw).2
        rw [mem_bipartiteAbove]
        exact ⟨mem_biUnion.2 ⟨v, hv, by simpa using hw⟩, hw⟩
      · rw [← h2 w]
        exact card_le_card fun v hv => by simpa using ((mem_bipartiteBelow _).1 hv).2)
    have hD : ∀ v, D v (f v) := fun v => by simpa using hf' v
    let τ : Equiv.Perm V := Equiv.ofBijective f (Finite.injective_iff_bijective.1 hf)
    obtain ⟨σ, hσ1, hσ2, hσ3⟩ := ih (fun v w => D v w ∧ w ≠ f v) (fun v => by
        have : ({w | D v w ∧ w ≠ f v} : Finset V) = ({w | D v w} : Finset V).erase (f v) := by ext w; simp [and_comm]
        rw [this, card_erase_of_mem (by simpa using hD v), h1]; rfl) (fun w => by
        have : ({v | D v w ∧ w ≠ f v} : Finset V) = ({v | D v w} : Finset V).erase (τ.symm w) := by
          ext v
          have e : w ≠ f v ↔ v ≠ τ.symm w := by
            rw [ne_eq, ne_eq, Equiv.eq_symm_apply, eq_comm]; rfl
          simp only [mem_filter, mem_univ, true_and, mem_erase, e, and_comm]
        rw [this, card_erase_of_mem, h2]
        · rfl
        · have := hD (τ.symm w)
          simp only [mem_filter, mem_univ, true_and]
          rwa [show f (τ.symm w) = w from τ.apply_symm_apply w] at this)
    refine ⟨Fin.cons τ σ, fun i => ?_, fun i j v => ?_, fun v w h => ?_⟩
    · refine Fin.cases ?_ (fun i => ?_) i
      · exact hD
      · exact fun v => (hσ1 i v).1
    · refine Fin.cases ?_ (fun i => ?_) i <;> refine Fin.cases ?_ (fun j => ?_) j
      · exact fun _ => rfl
      · exact fun h => absurd h.symm (hσ1 j v).2
      · exact fun h => absurd h (hσ1 i v).2
      · exact fun h => congrArg Fin.succ (hσ2 i j v h)
    · by_cases hw : w = f v
      · exact ⟨0, hw.symm⟩
      · obtain ⟨i, hi⟩ := hσ3 v w ⟨h, hw⟩
        exact ⟨i.succ, hi⟩

/-- A `2k`-regular graph can be oriented so that every vertex has `k` outgoing and `k` ingoing edges. -/
theorem exists_orientation {G : SimpleGraph V} [DecidableRel G.Adj] {k : ℕ} (hG : G.IsRegularOfDegree (2 * k)) :
    ∃ D : V → V → Prop, (∀ v w, D v w → G.Adj v w ∧ ¬ D w v) ∧ (∀ v w, G.Adj v w → D v w ∨ D w v) ∧
      ∀ _ : DecidableRel D, (∀ v, #{w | D v w} = k) ∧ ∀ w, #{v | D v w} = k := by
  classical
  -- every edge chooses one of its ends, every vertex is chosen at most `k` times
  obtain ⟨f, hf, hf'⟩ := (all_card_le_biUnion_card_iff_exists_injective
      fun e : G.edgeSet => ({v | v ∈ (e : Sym2 V)} : Finset V) ×ˢ (univ : Finset (Fin k))).1 (by
    intro s
    set W : Finset V := s.biUnion fun e => {v | v ∈ (e : Sym2 V)} with hW
    have e1 : (s.biUnion fun e => ({v | v ∈ (e : Sym2 V)} : Finset V) ×ˢ (univ : Finset (Fin k))) = W ×ˢ univ := by
      ext ⟨v, i⟩; simp [hW]
    rw [e1, card_product, card_univ, Fintype.card_fin]
    have h2 : #s * 2 ≤ #W * (2 * k) := by
      refine card_mul_le_card_mul (r := fun (e : G.edgeSet) v => v ∈ (e : Sym2 V)) (fun e he => ?_) fun v hv => ?_
      · obtain ⟨⟨a, b⟩, he'⟩ := e
        have hab : a ≠ b := G.ne_of_adj he'
        rw [← card_pair hab]
        refine card_le_card fun v hv => (mem_bipartiteAbove _).2 ?_
        have hv' : v ∈ (s(a, b) : Sym2 V) := by simpa using hv
        exact ⟨mem_biUnion.2 ⟨_, he, by simpa using hv'⟩, hv'⟩
      · rw [← hG v, ← G.card_incidenceFinset_eq_degree, ← card_map (Function.Embedding.subtype _)]
        refine card_le_card fun e he => ?_
        obtain ⟨e, he₁, rfl⟩ := mem_map.1 he
        rw [SimpleGraph.mem_incidenceFinset]
        exact ⟨e.2, ((mem_bipartiteBelow _).1 he₁).2⟩
    linarith)
  have hmem : ∀ e : G.edgeSet, (f e).1 ∈ (e : Sym2 V) := fun e => by simpa using hf' e
  let D : V → V → Prop := fun v w => ∃ h : G.Adj v w, (f ⟨s(v, w), h⟩).1 = v
  have swap : ∀ {v w} (h : G.Adj v w), (⟨s(v, w), h⟩ : G.edgeSet) = ⟨s(w, v), h.symm⟩ := fun h =>
    Subtype.ext Sym2.eq_swap
  have hD1 : ∀ v w, D v w → G.Adj v w ∧ ¬ D w v := by
    rintro v w ⟨h, h1⟩
    refine ⟨h, ?_⟩
    rintro ⟨h', h2⟩
    rw [swap h'] at h2
    exact G.ne_of_adj h (h1.symm.trans h2)
  have hD2 : ∀ v w, G.Adj v w → D v w ∨ D w v := by
    intro v w h
    rcases Sym2.mem_iff.1 (hmem ⟨s(v, w), h⟩) with h1 | h1
    · exact .inl ⟨h, h1⟩
    · exact .inr ⟨h.symm, by rw [swap h.symm]; exact h1⟩
  refine ⟨D, hD1, hD2, fun _ => ?_⟩
  have hout : ∀ v, #{w | D v w} ≤ k := by
    intro v
    have := Fintype.card_le_of_injective (fun w : {w // D v w} => (f ⟨s(v, w), w.2.1⟩).2) (by
      intro w w' h
      have h1 : f ⟨s(v, w), w.2.1⟩ = f ⟨s(v, w'), w'.2.1⟩ :=
        Prod.ext ((show _ = v from w.2.2).trans (show _ = v from w'.2.2).symm) h
      have h2 : s(v, (w : V)) = s(v, (w' : V)) := congrArg Subtype.val (hf h1)
      exact Subtype.ext (Sym2.congr_right.1 h2))
    rwa [Fintype.card_subtype, Fintype.card_fin] at this
  have hsum : ∀ v, #{w | D v w} + #{w | D w v} = 2 * k := by
    intro v
    rw [← hG v, ← SimpleGraph.card_neighborFinset_eq_degree, ← card_union_of_disjoint]
    · congr 1; ext w
      simp only [mem_union, mem_filter, mem_univ, true_and, SimpleGraph.mem_neighborFinset]
      exact ⟨fun h => h.elim (fun h => (hD1 _ _ h).1) fun h => (hD1 _ _ h).1.symm, hD2 v w⟩
    · rw [disjoint_filter]; exact fun w _ h => (hD1 _ _ h).2
  have hdc : ∑ v, #{w | D v w} = ∑ v, #{w | D w v} := sum_card_bipartiteAbove_eq_sum_card_bipartiteBelow D
  have hk : ∑ v, #{w | D v w} = ∑ _v : V, k := by
    have h1 : ∑ v, (#{w | D v w} + #{w | D w v}) = ∑ _v : V, 2 * k := sum_congr rfl fun v _ => hsum v
    rw [sum_add_distrib, ← hdc, ← mul_sum] at h1
    omega
  have h1 : ∀ v, #{w | D v w} = k := fun v => (sum_eq_sum_iff_of_le fun v _ => hout v).1 hk v (mem_univ v)
  exact ⟨h1, fun w => by have := hsum w; rw [h1] at this; omega⟩

/-- Q17001601, **2-factor theorem** (Petersen): the edges of a finite `2k`-regular graph `G` can be divided into `k`
2-factors, i.e. `G` is the union of `k` pairwise edge-disjoint 2-regular graphs on the same vertices. -/
theorem two_factor {G : SimpleGraph V} [DecidableRel G.Adj] {k : ℕ} (hG : G.IsRegularOfDegree (2 * k)) :
    ∃ F : Fin k → SimpleGraph V, (∀ i, ∀ _ : DecidableRel (F i).Adj, (F i).IsRegularOfDegree 2) ∧
      (∀ i j, i ≠ j → Disjoint (F i) (F j)) ∧ ⨆ i, F i = G := by
  classical
  obtain ⟨D, hD1, hD2, hD3⟩ := exists_orientation hG
  obtain ⟨σ, h1, h2, h3⟩ := decompose k D (hD3 _).1 (hD3 _).2
  have hne : ∀ i v, σ i v ≠ v := fun i v h => by
    have := hD1 _ _ (h1 i v); rw [h] at this; exact G.irrefl this.1
  let F : Fin k → SimpleGraph V := fun i =>
    { Adj := fun v w => σ i v = w ∨ σ i w = v
      symm := ⟨fun v w h => h.symm⟩
      loopless := ⟨fun v h => h.elim (hne i v) (hne i v)⟩ }
  have hF : ∀ i v w, (F i).Adj v w ↔ σ i v = w ∨ σ i w = v := fun i v w => Iff.rfl
  have toD : ∀ {i v w}, σ i v = w → D v w := by rintro i v w rfl; exact h1 i v
  refine ⟨F, fun i _ v => ?_, fun i j hij => ?_, ?_⟩
  · rw [← SimpleGraph.card_neighborFinset_eq_degree, card_eq_two]
    refine ⟨σ i v, (σ i).symm v, fun h => ?_, ?_⟩
    · exact (hD1 _ _ (h1 i v)).2 (toD (i := i) (by rw [h, Equiv.apply_symm_apply]))
    · ext w
      rw [SimpleGraph.mem_neighborFinset, hF, mem_insert, mem_singleton, Equiv.eq_symm_apply, eq_comm (a := w)]
  · rw [SimpleGraph.disjoint_left]
    intro v w h h'
    rw [hF] at h h'
    rcases h with h | h <;> rcases h' with h' | h'
    · exact hij (h2 i j v (h.trans h'.symm))
    · exact (hD1 _ _ (toD h)).2 (toD h')
    · exact (hD1 _ _ (toD h)).2 (toD h')
    · exact hij (h2 i j w (h.trans h'.symm))
  · ext v w
    rw [SimpleGraph.iSup_adj]
    constructor
    · rintro ⟨i, h | h⟩
      · exact (hD1 _ _ (toD h)).1
      · exact (hD1 _ _ (toD h)).1.symm
    · intro h
      rcases hD2 v w h with h | h
      · obtain ⟨i, hi⟩ := h3 v w h; exact ⟨i, .inl hi⟩
      · obtain ⟨i, hi⟩ := h3 w v h; exact ⟨i, .inr hi⟩

end Thousand.TwoFactor
