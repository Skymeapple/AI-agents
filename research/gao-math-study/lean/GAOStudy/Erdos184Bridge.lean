import Mathlib

/-!
# Erdős #184 (Erdős–Gallai cycle decomposition): OpenAI's statement against the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/CycleDecomposition.lean` (family 181): every graph on
`n` vertices splits into at most `C·n` edge-disjoint cycles and single edges. The statement is
phrased on `Fin n`, with a part given as a set of edges.

formal-conjectures, `ErdosProblems/184.lean`, `erdos_184` (marked solved, citing OpenAI): the
same for every finite vertex type, with parts given as subgraphs that are connected and 2-regular
or have exactly one edge, and a bound `f(n)` with `f = O(n)`.

Both statements are copied word for word below (namespaces adjusted, theorems written as `Prop`
definitions). `fc_erdos_184_of_oai` proves that OpenAI's implies the registry's. To do so it moves
the graph to `Fin n`, pulls each cycle back along the isomorphism, and turns the cycles and edges
into subgraphs.
-/

open Filter Asymptotics

namespace GAOStudy.Erdos184Bridge

/- OpenAI, verbatim. -/
namespace OAI.ErdosGallai

def CycleOrSingleEdge {V : Type} (G : SimpleGraph V)
    (s : Set (Sym2 V)) : Prop :=
  (∃ (v : V) (p : G.Walk v v), p.IsCycle ∧ s = p.edgeSet) ∨
  ∃ e ∈ G.edgeSet, s = {e}

def EdgeDecomposition {V : Type} (G : SimpleGraph V) (k : ℕ) : Prop :=
  ∃ parts : Fin k → Set (Sym2 V),
    (∀ i, CycleOrSingleEdge G (parts i)) ∧
    Pairwise (fun i j => Disjoint (parts i) (parts j)) ∧
    (⋃ i, parts i) = G.edgeSet

def MainStatement : Prop :=
  ∃ C : ℝ, 0 < C ∧ ∀ (n : ℕ) (G : SimpleGraph (Fin n)),
    ∃ k : ℕ, EdgeDecomposition G k ∧ (k : ℝ) ≤ C * n

end OAI.ErdosGallai

/- formal-conjectures, `FormalConjecturesForMathlib/Combinatorics/SimpleGraph/Decomposition.lean`
and `ErdosProblems/184.lean`, verbatim. -/
namespace FC

def IsDecomposition {V : Type*} (G : SimpleGraph V) (D : Finset G.Subgraph) : Prop :=
  Set.PairwiseDisjoint (D : Set G.Subgraph) (fun H ↦ H.edgeSet) ∧
  (⋃ H ∈ D, H.edgeSet) = G.edgeSet

def IsCycleOrEdge {U : Type*} [Fintype U] (H : SimpleGraph U) : Prop :=
  open scoped Classical in
  (H.Connected ∧ H.IsRegularOfDegree 2) ∨ H.edgeFinset.card = 1

open scoped Classical in
def erdos_184 : Prop :=
    ∃ f : ℕ → ℝ,
      (f =O[atTop] fun n : ℕ ↦ (n : ℝ)) ∧
      ∀ {V : Type*} [Fintype V] [DecidableEq V] (G : SimpleGraph V),
      ∃ (D : Finset G.Subgraph),
        (∀ H ∈ D, IsCycleOrEdge H.coe) ∧
        IsDecomposition G D ∧
        (D.card : ℝ) ≤ f (Fintype.card V)

end FC

section Pieces

variable {V : Type*} {G : SimpleGraph V}

/-- The subgraph traced by a cycle is connected and 2-regular. -/
theorem isCycleOrEdge_toSubgraph {v : V} {p : G.Walk v v}
    (hp : p.IsCycle) [Fintype p.toSubgraph.verts] : FC.IsCycleOrEdge p.toSubgraph.coe := by
  classical
  refine Or.inl ⟨p.toSubgraph_connected.coe, fun w => ?_⟩
  have hw : (w : V) ∈ p.support := by simpa [SimpleGraph.Walk.verts_toSubgraph] using w.2
  unfold SimpleGraph.degree SimpleGraph.neighborFinset
  rw [Set.toFinset_card, Fintype.card_eq_nat_card,
    Nat.card_congr (SimpleGraph.Subgraph.coeNeighborSetEquiv w), Nat.card_coe_set_eq]
  exact hp.ncard_neighborSet_toSubgraph_eq_two hw

/-- The subgraph made of one edge has exactly one edge. -/
theorem isCycleOrEdge_subgraphOfAdj {v w : V} (h : G.Adj v w)
    [Fintype (G.subgraphOfAdj h).verts] : FC.IsCycleOrEdge (G.subgraphOfAdj h).coe := by
  classical
  refine Or.inr ?_
  rw [← Set.ncard_coe_finset, SimpleGraph.coe_edgeFinset,
    ← Set.ncard_image_of_injective _ (Sym2.map.injective Subtype.val_injective),
    SimpleGraph.Subgraph.image_coe_edgeSet_coe, SimpleGraph.edgeSet_subgraphOfAdj,
    Set.ncard_singleton]

end Pieces

/-- OpenAI's Erdős–Gallai statement implies the registry's `erdos_184`. -/
theorem fc_erdos_184_of_oai (h : OAI.ErdosGallai.MainStatement) : FC.erdos_184.{u} := by
  classical
  obtain ⟨C, hC, hmain⟩ := h
  refine ⟨fun n => C * n, isBigO_const_mul_self C _ _, ?_⟩
  intro V _ _ G
  -- Move `G` to `Fin n`.
  set n := Fintype.card V
  let e : V ≃ Fin n := Fintype.equivFin V
  let G' : SimpleGraph (Fin n) := G.map e.toEmbedding
  obtain ⟨k, ⟨parts, hparts, hdisj, hunion⟩, hk⟩ := hmain n G'
  -- The way back: a graph homomorphism `G' →g G` that is injective.
  let ψ : G' →g G := ⟨e.symm, by
    rintro a b ⟨-, u, v, huv, rfl, rfl⟩
    simpa using huv⟩
  have hψe : (⇑ψ : Fin n → V) = e.symm := rfl
  have hψ : Function.Injective ψ := e.symm.injective
  have hEdge : ∀ s : Set (Sym2 (Fin n)), s ⊆ G'.edgeSet →
      Sym2.map e.symm '' s ⊆ G.edgeSet := by
    rintro s hs _ ⟨x, hx, rfl⟩
    have := SimpleGraph.Hom.map_mem_edgeSet ψ (hs hx)
    rwa [hψe] at this
  -- Each part becomes a subgraph of `G` with the pulled-back edge set.
  have hpiece : ∀ i, ∃ H : G.Subgraph, FC.IsCycleOrEdge H.coe ∧
      H.edgeSet = Sym2.map e.symm '' parts i := by
    intro i
    rcases hparts i with ⟨v, p, hp, hs⟩ | ⟨x, hx, hs⟩
    · refine ⟨(p.map ψ).toSubgraph, isCycleOrEdge_toSubgraph
        ((SimpleGraph.Walk.isCycle_map_iff_of_injective hψ).2 hp), ?_⟩
      rw [SimpleGraph.Walk.edgeSet_toSubgraph, SimpleGraph.Walk.edgeSet_map, hs]
      rfl
    · induction x using Sym2.ind with
      | h a b =>
        have hab : G.Adj (e.symm a) (e.symm b) := by
          have := SimpleGraph.Hom.map_mem_edgeSet ψ hx
          rw [hψe] at this
          simpa using this
        refine ⟨G.subgraphOfAdj hab, isCycleOrEdge_subgraphOfAdj hab, ?_⟩
        rw [SimpleGraph.edgeSet_subgraphOfAdj, hs, Set.image_singleton, Sym2.map_mk]
  choose H hHcyc hHedge using hpiece
  have hne : ∀ i, (parts i).Nonempty := by
    intro i
    rcases hparts i with ⟨v, p, hp, hs⟩ | ⟨x, hx, hs⟩
    · rw [hs]
      obtain ⟨d, hd⟩ := p.edges.exists_mem_of_ne_nil (fun h => hp.ne_nil (by
        cases p with
        | nil => rfl
        | cons _ _ => simp at h))
      exact ⟨d, hd⟩
    · exact ⟨x, by simp [hs]⟩
  have hHinj : Function.Injective H := by
    intro i j hij
    by_contra hne'
    obtain ⟨x, hx⟩ := hne i
    have h1 : Sym2.map e.symm x ∈ (H j).edgeSet := by
      rw [← hij, hHedge i]; exact ⟨x, hx, rfl⟩
    rw [hHedge j] at h1
    obtain ⟨y, hy, hyx⟩ := h1
    have : y = x := Sym2.map.injective e.symm.injective hyx
    subst this
    exact Set.disjoint_left.1 (hdisj hne') hx hy
  refine ⟨Finset.univ.image H, ?_, ⟨?_, ?_⟩, ?_⟩
  · intro K hK
    obtain ⟨i, -, rfl⟩ := Finset.mem_image.1 hK
    exact hHcyc i
  · intro K hK L hL hKL
    obtain ⟨i, -, rfl⟩ := Finset.mem_image.1 (Finset.mem_coe.1 hK)
    obtain ⟨j, -, rfl⟩ := Finset.mem_image.1 (Finset.mem_coe.1 hL)
    have hij : i ≠ j := fun h => hKL (by rw [h])
    change Disjoint (H i).edgeSet (H j).edgeSet
    rw [hHedge i, hHedge j]
    exact (Set.disjoint_image_iff (Sym2.map.injective e.symm.injective)).2 (hdisj hij)
  · ext x
    simp only [Set.mem_iUnion, Finset.mem_image, Finset.mem_univ, true_and, exists_prop]
    constructor
    · rintro ⟨K, ⟨i, rfl⟩, hx⟩
      rw [hHedge i] at hx
      exact hEdge (parts i) (hunion ▸ Set.subset_iUnion parts i) hx
    · intro hx
      have hx' : Sym2.map e x ∈ G'.edgeSet := by
        rw [SimpleGraph.edgeSet_map]
        exact ⟨x, hx, rfl⟩
      rw [← hunion, Set.mem_iUnion] at hx'
      obtain ⟨i, hi⟩ := hx'
      refine ⟨H i, ⟨i, rfl⟩, ?_⟩
      rw [hHedge i]
      exact ⟨Sym2.map e x, hi, by simp [Sym2.map_map]⟩
  · calc ((Finset.univ.image H).card : ℝ) ≤ (Finset.univ : Finset (Fin k)).card := by
          exact_mod_cast Finset.card_image_le
      _ = k := by simp
      _ ≤ C * n := hk

end GAOStudy.Erdos184Bridge
