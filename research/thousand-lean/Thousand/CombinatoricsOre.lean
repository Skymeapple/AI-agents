import Mathlib.Combinatorics.SimpleGraph.Hamiltonian
import Mathlib.Tactic

/-! # Ore's theorem on Hamiltonian cycles -/

namespace Thousand.Ore

open SimpleGraph Finset

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- A Hamiltonian path between two vertices of degree sum at least `n` can be closed up to a Hamiltonian cycle. -/
theorem isHamiltonian_of_path {G : SimpleGraph V} [DecidableRel G.Adj] (h3 : 3 ≤ Fintype.card V) {u v : V}
    {p : G.Walk u v} (hp : p.IsHamiltonian) (huv : u ≠ v) (hdeg : Fintype.card V ≤ G.degree u + G.degree v) :
    G.IsHamiltonian := by
  have hlen := hp.length_eq
  have hget : ∀ w, ∃ j ≤ p.length, p.getVert j = w := fun w => by
    obtain ⟨j, h1, h2⟩ := Walk.mem_support_iff_exists_getVert.1 (hp.mem_support w)
    exact ⟨j, h2, h1⟩
  set S := (range p.length).filter fun i => G.Adj u (p.getVert (i + 1)) with hS
  set T := (range p.length).filter fun i => G.Adj v (p.getVert i) with hT
  have cS : G.degree u ≤ #S := by
    rw [← card_neighborFinset_eq_degree]
    refine (card_le_card (t := S.image fun i => p.getVert (i + 1)) fun w hw => ?_).trans card_image_le
    rw [mem_neighborFinset] at hw
    obtain ⟨j, hj, rfl⟩ := hget w
    rcases j with _ | j
    · simp at hw
    · exact mem_image.2 ⟨j, by simp [hS, hw]; omega, rfl⟩
  have cT : G.degree v ≤ #T := by
    rw [← card_neighborFinset_eq_degree]
    refine (card_le_card (t := T.image fun i => p.getVert i) fun w hw => ?_).trans card_image_le
    rw [mem_neighborFinset] at hw
    obtain ⟨j, hj, rfl⟩ := hget w
    rcases hj.eq_or_lt with rfl | hj
    · simp at hw
    · exact mem_image.2 ⟨j, by simp [hT, hw, hj], rfl⟩
  have hne : (S ∩ T).Nonempty := by
    rw [← card_pos]
    have h1 := card_union_add_card_inter S T
    have h2 : #(S ∪ T) ≤ p.length := by
      simpa using card_le_card (union_subset (filter_subset _ _) (filter_subset _ _) : S ∪ T ⊆ range p.length)
    omega
  obtain ⟨i, hi⟩ := hne
  simp only [hS, hT, mem_inter, mem_filter, mem_range] at hi
  obtain ⟨⟨hi, hu⟩, -, hv⟩ := hi
  have hq : ((p.take i).reverse.append (Walk.cons hu (p.drop (i + 1)))).IsHamiltonian := by
    intro w
    rw [Walk.support_append, Walk.support_cons, List.tail_cons, Walk.support_reverse, List.count_append,
      List.count_reverse, Walk.support_take, Walk.drop_support_eq_support_drop_min, min_eq_left (by omega),
      ← List.count_append, List.take_append_drop]
    exact hp w
  refine hq.isHamiltonian_of_adj hv.symm ?_
  rw [hq.length_eq]; omega

/-- A Hamiltonian cycle of `G + uv` contains a Hamiltonian path of `G` from `u` to `v`, or `G` is Hamiltonian. -/
theorem path_of_cycle {H H' : SimpleGraph V} (h3 : 3 ≤ Fintype.card V) {u v : V}
    (hadj : ∀ x y, H'.Adj x y → H.Adj x y ∨ s(x, y) = s(u, v)) (hH' : H'.IsHamiltonian) (hH : ¬ H.IsHamiltonian) :
    ∃ p : H.Walk u v, p.IsHamiltonian := by
  have : Nontrivial V := Fintype.one_lt_card_iff_nontrivial.1 (by omega)
  have key : ∀ {x y : V} (c : H'.Walk x x), c.IsHamiltonianCycle → s(x, y) = s(u, v) → c.snd = y →
      ∃ p : H.Walk y x, p.IsHamiltonian := by
    rintro x y c hc hxy rfl
    have hE : ∀ e ∈ c.tail.edges, e ∈ H.edgeSet := by
      intro e he
      have h1 : e ∈ H'.edgeSet := Walk.edges_subset_edgeSet _ he
      induction e using Sym2.ind with | mk a b =>
      rcases hadj a b h1 with h | h
      · exact h
      · exfalso
        have h2 := hc.isCycle.edges_nodup
        rw [← Walk.cons_tail_eq c hc.isCycle.not_nil, Walk.edges_cons, List.nodup_cons] at h2
        rw [h, ← hxy] at he
        exact h2.1 he
    exact ⟨c.tail.transfer H hE, (Walk.isHamiltonian_transfer hE).2 hc.isHamiltonian_tail⟩
  obtain ⟨c, hc⟩ := hH'.exists_isHamiltonianCycle u
  by_cases hmem : s(u, v) ∈ c.edges
  · rcases Walk.IsPath.eq_snd_or_eq_penultimate_of_end_mem_edges (hc.isHamiltonian_tail.isPath) hmem with h | h
    · obtain ⟨p, hp⟩ := key c hc rfl h.symm
      exact ⟨p.reverse, Walk.isHamiltonian_reverse.2 hp⟩
    · obtain ⟨p, hp⟩ := key c.reverse hc.reverse rfl (by rw [Walk.snd_reverse]; exact h.symm)
      exact ⟨p.reverse, Walk.isHamiltonian_reverse.2 hp⟩
  · exfalso
    have hE : ∀ e ∈ c.edges, e ∈ H.edgeSet := by
      intro e he
      have h1 : e ∈ H'.edgeSet := Walk.edges_subset_edgeSet _ he
      induction e using Sym2.ind with | mk a b =>
      rcases hadj a b h1 with h | h
      · exact h
      · rw [h] at he; exact absurd he hmem
    exact hH ((Walk.isHamiltonianCycle_transfer hE).2 hc).isHamiltonian

/-- Q225973, **Ore's theorem**: let `G` be a finite simple graph with `n ≥ 3` vertices such that
`deg u + deg v ≥ n` for every pair of different nonadjacent vertices `u, v`. Then `G` has a Hamiltonian cycle. -/
theorem ore (G : SimpleGraph V) [DecidableRel G.Adj] (h3 : 3 ≤ Fintype.card V)
    (h : ∀ u v, u ≠ v → ¬ G.Adj u v → Fintype.card V ≤ G.degree u + G.degree v) : G.IsHamiltonian := by
  classical
  by_contra hG
  obtain ⟨H, hGH, hH⟩ := (Set.toFinite {H : SimpleGraph V | ¬ H.IsHamiltonian}).exists_le_maximal hG
  have hne : H ≠ ⊤ := by rintro rfl; exact hH.prop (isHamiltonian_top h3)
  obtain ⟨u, v, huv, hadj⟩ : ∃ u v, u ≠ v ∧ ¬ H.Adj u v := by
    by_contra hcon
    push Not at hcon
    exact hne (eq_top_iff.2 fun u v huv => hcon u v huv)
  have hlt : H < H ⊔ edge u v := by
    refine lt_of_le_of_ne le_sup_left fun h0 => hadj ?_
    rw [h0]; simp [edge_adj, huv]
  have hH' : (H ⊔ edge u v).IsHamiltonian := by
    by_contra hcon
    exact hlt.not_ge (hH.le_of_ge hcon hlt.le)
  obtain ⟨p, hp⟩ := path_of_cycle h3 (u := u) (v := v) (fun x y hxy => by
    rw [sup_adj, edge_adj] at hxy
    rcases hxy with hxy | ⟨hxy, -⟩
    · exact .inl hxy
    · right; rw [Sym2.eq_iff]; tauto) hH' hH.prop
  refine hH.prop (isHamiltonian_of_path h3 hp huv ?_)
  exact (h u v huv fun h' => hadj (hGH h')).trans
    (add_le_add (degree_le_of_le hGH) (degree_le_of_le hGH))

end Thousand.Ore
