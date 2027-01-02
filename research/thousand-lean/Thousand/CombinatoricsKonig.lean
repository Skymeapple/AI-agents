import Mathlib.Combinatorics.SimpleGraph.VertexCover
import Mathlib.Combinatorics.SimpleGraph.Matching
import Mathlib.Combinatorics.SimpleGraph.Finsubgraph
import Mathlib.Combinatorics.SimpleGraph.Coloring.VertexColoring
import Mathlib.Combinatorics.Hall.Basic
import Mathlib.Combinatorics.SimpleGraph.Bipartite
import Mathlib.Tactic

/-! # Kőnig's theorem on bipartite graphs, and the De Bruijn–Erdős theorem on colourings -/

namespace Thousand.Konig

open SimpleGraph Finset

variable {V : Type*}

/-- Weak duality: a matching has at most as many edges as a vertex cover has vertices. -/
theorem matching_le_cover [Finite V] {G : SimpleGraph V} {M : G.Subgraph} (hM : M.IsMatching) {C : Set V}
    (hC : G.IsVertexCover C) : M.edgeSet.ncard ≤ C.ncard := by
  classical
  let φ : V → Sym2 V := fun v => if h : ∃ w, M.Adj v w then s(v, h.choose) else s(v, v)
  have key : ∀ v w, M.Adj v w → φ v = s(v, w) := by
    intro v w h
    have h' : ∃ w, M.Adj v w := ⟨w, h⟩
    simp only [φ, h', dite_true]
    rw [hM.eq_of_adj_left h'.choose_spec h]
  have hsub : M.edgeSet ⊆ φ '' C := by
    intro e he
    induction e using Sym2.ind with | mk a b =>
    have hab : M.Adj a b := he
    rcases hC hab.adj_sub with h | h
    · exact ⟨a, h, key a b hab⟩
    · exact ⟨b, h, by rw [key b a hab.symm, Sym2.eq_swap]⟩
  exact (Set.ncard_le_ncard hsub (Set.toFinite _)).trans (Set.ncard_image_le (Set.toFinite _))

/-- In a smallest cover `C`, the cover vertices of one colour class are matched into the complement of `C`. -/
theorem exists_partner [Fintype V] [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj] {C : Finset V}
    (hC : G.IsVertexCover (C : Set V)) (hmin : ∀ D : Finset V, G.IsVertexCover (D : Set V) → #C ≤ #D)
    (A : Finset V) (hA : A ⊆ C) (hind : ∀ a ∈ A, ∀ b ∈ A, ¬ G.Adj a b) :
    ∃ f : A → V, Function.Injective f ∧ ∀ a : A, G.Adj a (f a) ∧ f a ∉ C := by
  obtain ⟨f, hf, hf'⟩ := (Finset.all_card_le_biUnion_card_iff_exists_injective
    (fun a : A => univ.filter fun w => G.Adj a w ∧ w ∉ C)).1 (by
      intro S
      set N := S.biUnion fun a : A => univ.filter fun w => G.Adj a w ∧ w ∉ C with hN
      set S' : Finset V := S.map (Function.Embedding.subtype _) with hS'
      have hS'C : S' ⊆ C := by
        intro x hx
        obtain ⟨a, -, rfl⟩ := Finset.mem_map.1 hx
        exact hA a.2
      have hcov : G.IsVertexCover ((C \ S' ∪ N : Finset V) : Set V) := by
        have side : ∀ {u v : V}, G.Adj u v → u ∈ S' → v ∈ C \ S' ∪ N := by
          intro u v huv hu
          obtain ⟨a, ha, rfl⟩ := Finset.mem_map.1 hu
          by_cases hv : v ∈ C
          · refine mem_union_left _ (mem_sdiff.2 ⟨hv, fun hv' => ?_⟩)
            obtain ⟨b, hb, rfl⟩ := Finset.mem_map.1 hv'
            exact hind _ a.2 _ b.2 huv
          · exact mem_union_right _ (mem_biUnion.2 ⟨a, ha, by simpa using ⟨huv, hv⟩⟩)
        intro u v huv
        simp only [mem_coe]
        by_cases hu : u ∈ S'
        · exact .inr (side huv hu)
        by_cases hv : v ∈ S'
        · exact .inl (side huv.symm hv)
        rcases hC huv with h | h
        · exact .inl (mem_union_left _ (mem_sdiff.2 ⟨h, hu⟩))
        · exact .inr (mem_union_left _ (mem_sdiff.2 ⟨h, hv⟩))
      have h1 := hmin _ hcov
      have h2 := card_union_le (C \ S') N
      have h3 := card_sdiff_add_card_eq_card hS'C
      have h4 : #S' = #S := card_map _
      omega)
  exact ⟨f, hf, fun a => by simpa using hf' a⟩

/-- Q897769, **Kőnig's theorem**: in a finite bipartite graph the largest number of edges of a matching is equal to the
smallest number of vertices of a vertex cover. -/
theorem konig [Finite V] {G : SimpleGraph V} (hG : G.IsBipartite) :
    ∃ n : ℕ, IsGreatest {m | ∃ M : G.Subgraph, M.IsMatching ∧ M.edgeSet.ncard = m} n ∧
      IsLeast {m | ∃ C : Set V, G.IsVertexCover C ∧ C.ncard = m} n := by
  classical
  have := Fintype.ofFinite V
  obtain ⟨c⟩ := hG
  obtain ⟨C, hC, hmin⟩ := exists_min_image (univ.filter fun C : Finset V => G.IsVertexCover (C : Set V)) card
    ⟨univ, by simp⟩
  replace hC : G.IsVertexCover (C : Set V) := by simpa using hC
  replace hmin : ∀ D : Finset V, G.IsVertexCover (D : Set V) → #C ≤ #D := fun D hD => hmin D (by simpa using hD)
  have hpart := fun i : Fin 2 => exists_partner hC hmin (C.filter fun v => c v = i) (filter_subset _ _) (by
    intro a ha b hb hab
    exact c.valid hab ((mem_filter.1 ha).2.trans (mem_filter.1 hb).2.symm))
  choose f hf hf' using hpart
  let h : C → V := fun v => f (c v) ⟨v, mem_filter.2 ⟨v.2, rfl⟩⟩
  have hadj : ∀ v : C, G.Adj v (h v) := fun v => (hf' (c v) ⟨v, mem_filter.2 ⟨v.2, rfl⟩⟩).1
  have hnot : ∀ v : C, h v ∉ C := fun v => (hf' (c v) ⟨v, mem_filter.2 ⟨v.2, rfl⟩⟩).2
  have hinj : Function.Injective h := by
    intro v w hvw
    have hcol : c v = c w := by
      have h1 := c.valid (hadj v)
      have h2 := c.valid (hadj w)
      rw [← hvw] at h2
      generalize c (h v) = x at *
      generalize c (v : V) = y at *
      generalize c (w : V) = z at *
      omega
    have gen : ∀ (i j : Fin 2) (hi : c v = i) (hj : c w = j), i = j →
        f i ⟨v, mem_filter.2 ⟨v.2, hi⟩⟩ = f j ⟨w, mem_filter.2 ⟨w.2, hj⟩⟩ → (v : V) = w := by
      rintro i j hi hj rfl he
      have h0 := hf i he
      simpa only [Subtype.mk.injEq] using h0
    exact Subtype.ext (gen _ _ rfl rfl hcol hvw)
  let M : G.Subgraph :=
    { verts := {x | x ∈ C ∨ ∃ v : C, h v = x}
      Adj := fun x y => (∃ v : C, (v : V) = x ∧ h v = y) ∨ (∃ v : C, (v : V) = y ∧ h v = x)
      adj_sub := by
        rintro x y (⟨v, rfl, rfl⟩ | ⟨v, rfl, rfl⟩)
        · exact hadj v
        · exact (hadj v).symm
      edge_vert := by
        rintro x y (⟨v, rfl, rfl⟩ | ⟨v, rfl, rfl⟩)
        · exact .inl v.2
        · exact .inr ⟨v, rfl⟩
      symm := ⟨fun x y hxy => hxy.symm⟩ }
  have hM : M.IsMatching := by
    rintro x (hx | ⟨v, rfl⟩)
    · refine ⟨h ⟨x, hx⟩, .inl ⟨⟨x, hx⟩, rfl, rfl⟩, ?_⟩
      rintro y (⟨v, rfl, rfl⟩ | ⟨v, rfl, rfl⟩)
      · rfl
      · exact absurd hx (hnot v)
    · refine ⟨v, .inr ⟨v, rfl, rfl⟩, ?_⟩
      rintro y (⟨w, hw, rfl⟩ | ⟨w, rfl, hw⟩)
      · exact absurd (hw ▸ w.2) (hnot v)
      · rw [hinj hw]
  have hE : M.edgeSet = Set.range fun v : C => s((v : V), h v) := by
    ext e
    induction e using Sym2.ind with | mk a b =>
    constructor
    · rintro (⟨v, rfl, rfl⟩ | ⟨v, rfl, rfl⟩)
      · exact ⟨v, rfl⟩
      · exact ⟨v, Sym2.eq_swap⟩
    · rintro ⟨v, hv⟩
      change M.Adj a b
      rcases Sym2.eq_iff.1 hv with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · exact .inl ⟨v, h1, h2⟩
      · exact .inr ⟨v, h1, h2⟩
  have hcard : M.edgeSet.ncard = #C := by
    rw [hE, Set.ncard_range_of_injective, Nat.card_eq_fintype_card, Fintype.card_coe]
    intro v w hvw
    rcases Sym2.eq_iff.1 hvw with ⟨h1, -⟩ | ⟨h1, -⟩
    · exact Subtype.ext h1
    · exact absurd (h1 ▸ v.2) (hnot w)
  refine ⟨#C, ⟨⟨M, hM, hcard⟩, ?_⟩, ⟨⟨C, hC, Set.ncard_coe_finset C⟩, ?_⟩⟩
  · rintro _ ⟨M', hM', rfl⟩
    rw [← Set.ncard_coe_finset]
    exact matching_le_cover hM' hC
  · rintro _ ⟨D, hD, rfl⟩
    have := hmin D.toFinset (by simpa using hD)
    rwa [Set.ncard_eq_toFinset_card']

/-- Q3527054, **De Bruijn–Erdős theorem** (graph colouring): a graph, finite or infinite, can be coloured with `k`
colours iff every finite set of vertices induces a subgraph that can be coloured with `k` colours. -/
theorem de_bruijn_erdos (G : SimpleGraph V) (k : ℕ) :
    G.Colorable k ↔ ∀ S : Finset V, (G.induce (S : Set V)).Colorable k := by
  constructor
  · rintro ⟨c⟩ S
    exact ⟨c.comp (Embedding.induce _).toHom⟩
  · intro h
    refine nonempty_hom_of_forall_finite_subgraph_hom fun G' hG' => Classical.choice ?_
    obtain ⟨c⟩ := h hG'.toFinset
    exact ⟨Coloring.mk (fun v : G'.verts => c ⟨v, by simp⟩) fun {v w} hvw => c.valid (by
      simpa using hvw.adj_sub)⟩

/-- Q3527054, the chromatic number form: the chromatic number is the supremum of the chromatic numbers of the finite
induced subgraphs. -/
theorem de_bruijn_erdos_chromaticNumber (G : SimpleGraph V) :
    G.chromaticNumber = ⨆ S : Finset V, (G.induce (S : Set V)).chromaticNumber := by
  apply le_antisymm
  · rcases eq_or_ne (⨆ S : Finset V, (G.induce (S : Set V)).chromaticNumber) ⊤ with h | h
    · rw [h]; exact le_top
    · obtain ⟨k, hk⟩ := ENat.ne_top_iff_exists.1 h
      rw [← hk, chromaticNumber_le_iff_colorable, de_bruijn_erdos]
      intro S
      rw [← chromaticNumber_le_iff_colorable, hk]
      exact le_iSup (fun S : Finset V => (G.induce (S : Set V)).chromaticNumber) S
  · refine iSup_le fun S => ?_
    rcases eq_or_ne G.chromaticNumber ⊤ with h | h
    · rw [h]; exact le_top
    · obtain ⟨k, hk⟩ := ENat.ne_top_iff_exists.1 h
      rw [← hk, chromaticNumber_le_iff_colorable]
      exact (de_bruijn_erdos G k).1 (chromaticNumber_le_iff_colorable.1 hk.ge) S

end Thousand.Konig
