import Mathlib.Combinatorics.SimpleGraph.Paths
import Mathlib.Combinatorics.SimpleGraph.LineGraph
import Mathlib.Combinatorics.SimpleGraph.DeleteEdges
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Tactic

/-! # Menger's theorem

First the version for two sets of vertices (induction on the number of edges, after F. Göring), then the vertex version
for two vertices, and the edge version through the line graph. -/

namespace Thousand.Menger

open SimpleGraph Finset

variable {V : Type*}

/-- The set `S` separates `A` from `B`: every walk from `A` to `B` meets `S`. -/
def Hits (G : SimpleGraph V) (A B : Set V) (S : Finset V) : Prop :=
  ∀ a ∈ A, ∀ b ∈ B, ∀ p : G.Walk a b, ∃ v ∈ p.support, v ∈ S

theorem Hits.symm {G : SimpleGraph V} {A B : Set V} {S : Finset V} (h : Hits G A B S) : Hits G B A S := by
  intro b hb a ha p
  obtain ⟨v, hv, hv'⟩ := h a ha b hb p.reverse
  exact ⟨v, by simpa using hv, hv'⟩

/-- There are `k` pairwise disjoint paths from `A` to `B`. -/
def Linked (G : SimpleGraph V) (A B : Set V) (k : ℕ) : Prop :=
  ∃ (a b : Fin k → V) (P : ∀ i, G.Walk (a i) (b i)), (∀ i, a i ∈ A) ∧ (∀ i, b i ∈ B) ∧ (∀ i, (P i).IsPath) ∧
    ∀ i j, i ≠ j → ∀ v ∈ (P i).support, v ∉ (P j).support

/-- `v` can be reached from `u` outside `S`. -/
def Av (G : SimpleGraph V) (S : Set V) (u v : V) : Prop := ∃ p : G.Walk u v, ∀ w ∈ p.support, w ∉ S

theorem Av.trans {G : SimpleGraph V} {S : Set V} {u v w : V} (h1 : Av G S u v) (h2 : Av G S v w) : Av G S u w := by
  obtain ⟨p, hp⟩ := h1
  obtain ⟨q, hq⟩ := h2
  refine ⟨p.append q, fun x hx => ?_⟩
  rcases (Walk.mem_support_append_iff _ _).1 hx with h | h
  · exact hp x h
  · exact hq x h

theorem Av.symm {G : SimpleGraph V} {S : Set V} {u v : V} (h : Av G S u v) : Av G S v u := by
  obtain ⟨p, hp⟩ := h
  exact ⟨p.reverse, fun x hx => hp x (by simpa using hx)⟩

theorem Av.refl {G : SimpleGraph V} {S : Set V} {u : V} (h : u ∉ S) : Av G S u u := ⟨.nil, by simpa using h⟩

theorem Av.left {G : SimpleGraph V} {S : Set V} {u v : V} (h : Av G S u v) : u ∉ S := by
  obtain ⟨p, hp⟩ := h; exact hp u p.start_mem_support

theorem Av.cons {G : SimpleGraph V} {S : Set V} {u v w : V} (hu : u ∉ S) (h : G.Adj u v) (h2 : Av G S v w) :
    Av G S u w := by
  obtain ⟨q, hq⟩ := h2
  refine ⟨.cons h q, fun x hx => ?_⟩
  rw [Walk.support_cons, List.mem_cons] at hx
  rcases hx with rfl | hx
  · exact hu
  · exact hq x hx

/-- A walk of `G` outside `S` stays in `G - xy`, or the edge `xy` splits it. -/
theorem split {G : SimpleGraph V} {x y : V} {S : Set V} {a b : V} (p : G.Walk a b) (hp : ∀ v ∈ p.support, v ∉ S) :
    Av (G.deleteEdges {s(x, y)}) S a b ∨ ∃ x' y', s(x', y') = s(x, y) ∧ Av (G.deleteEdges {s(x, y)}) S a x' ∧
      Av (G.deleteEdges {s(x, y)}) S y' b := by
  induction p with
  | nil => exact .inl (.refl (hp _ (by simp)))
  | @cons a c b h q ih =>
    have ha : a ∉ S := hp a (by simp)
    have ih := ih fun v hv => hp v (by simp [hv])
    by_cases he : s(a, c) = s(x, y)
    · rcases ih with ih | ⟨x', y', hxy, h1, h2⟩
      · exact .inr ⟨a, c, he, .refl ha, ih⟩
      · rcases Sym2.eq_iff.1 (hxy.trans he.symm) with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
        · exact .inr ⟨x', y', he, .refl ha, h2⟩
        · exact .inl h2
    · have hadj : (G.deleteEdges {s(x, y)}).Adj a c := by rw [deleteEdges_adj]; exact ⟨h, by simpa using he⟩
      rcases ih with ih | ⟨x', y', hxy, h1, h2⟩
      · exact .inl (ih.cons ha hadj)
      · exact .inr ⟨x', y', hxy, h1.cons ha hadj, h2⟩

/-- If `S` separates `A` from `B` in `G - xy`, and `y` is connected to `B` outside `S`, then a set that separates `A`
from `S + x` in `G - xy` separates `A` from `B` in `G`. -/
theorem hits_of_hits [DecidableEq V] {G : SimpleGraph V} {x y : V} {S U : Finset V} {A B : Set V} {b₀ : V}
    (hS : Hits (G.deleteEdges {s(x, y)}) A B S) (hb₀ : b₀ ∈ B) (hy : Av (G.deleteEdges {s(x, y)}) S y b₀)
    (hU : Hits (G.deleteEdges {s(x, y)}) A ((insert x S : Finset V) : Set V) U) : Hits G A B U := by
  have hnot : ∀ a ∈ A, ∀ b ∈ B, ¬ Av (G.deleteEdges {s(x, y)}) S a b := by
    rintro a ha b hb ⟨p, hp⟩
    obtain ⟨v, hv, hv'⟩ := hS a ha b hb p
    exact hp v hv hv'
  -- a vertex reached from `A` outside `U` and `S` is not in `S + x`
  have notT : ∀ a ∈ A, ∀ w, Av (G.deleteEdges {s(x, y)}) U a w → w ∉ insert x S := by
    rintro a ha w ⟨p, hp⟩ hw
    obtain ⟨v, hv, hv'⟩ := hU a ha w hw p
    exact hp v hv hv'
  have inv : ∀ {w b : V} (p : G.Walk w b), (∀ v ∈ p.support, v ∉ U) → b ∈ B → ∀ a ∈ A,
      Av (G.deleteEdges {s(x, y)}) U a w → Av (G.deleteEdges {s(x, y)}) S a w → False := by
    intro w b p
    induction p with
    | nil => intro _ hb a ha _ h2; exact hnot a ha _ hb h2
    | @cons w w' b h q ih =>
      intro hp hb a ha h1 h2
      have hw := notT a ha w h1
      have hne : s(w, w') ≠ s(x, y) := by
        intro he
        rcases Sym2.eq_iff.1 he with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
        · exact hw (mem_insert_self _ _)
        · exact hnot a ha b₀ hb₀ (h2.trans hy)
      have hadj : (G.deleteEdges {s(x, y)}).Adj w w' := by rw [deleteEdges_adj]; exact ⟨h, by simpa using hne⟩
      have hw'U : w' ∉ U := hp w' (by simp)
      have h1' : Av (G.deleteEdges {s(x, y)}) U a w' := h1.trans ((Av.refl hw'U).cons h1.symm.left hadj)
      have hw'S : w' ∉ S := fun h' => notT a ha w' h1' (mem_insert_of_mem h')
      exact ih (fun v hv => hp v (by simp [hv])) hb a ha h1' (h2.trans ((Av.refl hw'S).cons h2.symm.left hadj))
  intro a ha b hb p
  by_contra hcon
  push Not at hcon
  have haU : a ∉ U := hcon a p.start_mem_support
  have haS : a ∉ S := fun h' => notT a ha a (.refl haU) (mem_insert_of_mem h')
  exact inv p hcon hb a ha (.refl haU) (.refl haS)

/-- `k` disjoint paths from `A` to a set of `k` elements end in all its elements. -/
theorem ends_surjective [DecidableEq V] {G : SimpleGraph V} {T : Finset V} {k : ℕ} (hT : #T = k) {a b : Fin k → V}
    (P : ∀ i, G.Walk (a i) (b i)) (hb : ∀ i, b i ∈ T)
    (hd : ∀ i j, i ≠ j → ∀ v ∈ (P i).support, v ∉ (P j).support) : ∀ t ∈ T, ∃ i, b i = t := by
  have hinj : Function.Injective b := by
    intro i j hij
    by_contra hne
    exact hd i j hne (b i) (P i).end_mem_support (by rw [hij]; exact (P j).end_mem_support)
  have h1 : univ.image b = T := by
    refine eq_of_subset_of_card_le (fun t ht => ?_) ?_
    · obtain ⟨i, -, rfl⟩ := mem_image.1 ht; exact hb i
    · rw [card_image_of_injective _ hinj, hT]; simp
  intro t ht
  rw [← h1] at ht
  obtain ⟨i, -, hi⟩ := mem_image.1 ht
  exact ⟨i, hi⟩

/-- A vertex outside `S` on one of the disjoint paths from `A` to `T = S + x` is reached from `A` outside `S`. -/
theorem av_of_mem [DecidableEq V] {G : SimpleGraph V} {S T : Finset V} {k : ℕ} (hT : #T = k) (hST : S ⊆ T)
    {a b : Fin k → V} (P : ∀ i, G.Walk (a i) (b i)) (hP : ∀ i, (P i).IsPath) (hb : ∀ i, b i ∈ T)
    (hd : ∀ i j, i ≠ j → ∀ v ∈ (P i).support, v ∉ (P j).support) {i : Fin k} {v : V} (hv : v ∈ (P i).support) :
    (v ∈ T → v = b i) ∧ (v ∉ S → Av G S (a i) v) := by
  have h1 : ∀ w ∈ (P i).support, w ∈ T → w = b i := by
    intro w hw hwT
    obtain ⟨m, rfl⟩ := ends_surjective hT P hb hd w hwT
    by_cases hm : m = i
    · rw [hm]
    · exact absurd hw (hd m i hm _ (P m).end_mem_support)
  refine ⟨h1 v hv, fun hvS => ⟨(P i).takeUntil v hv, fun w hw hwS => ?_⟩⟩
  have hw' := h1 w ((P i).support_takeUntil_subset_support hv hw) (hST hwS)
  by_cases hvb : v = b i
  · exact hvS (by rw [hvb, ← hw']; exact hwS)
  · rw [hw'] at hw
    exact Walk.endpoint_notMem_support_takeUntil (hP i) hv (Ne.symm hvb) hw

/-- **Menger's theorem** for two sets of vertices: if no set of less than `k` vertices separates `A` from `B`, there are
`k` disjoint paths from `A` to `B`. -/
theorem linked_of_hits [Finite V] (n : ℕ) : ∀ (G : SimpleGraph V) (A B : Set V) (k : ℕ), G.edgeSet.ncard = n →
    (∀ S : Finset V, Hits G A B S → k ≤ #S) → Linked G A B k := by
  classical
  have := Fintype.ofFinite V
  induction n with
  | zero =>
    intro G A B k hn h
    have hG : G = ⊥ := by
      rw [← edgeSet_eq_empty, ← Set.ncard_eq_zero (Set.toFinite _)]; exact hn
    subst hG
    have h1 := h (A ∩ B).toFinset (by
      intro a ha b hb p
      cases p with
      | nil => exact ⟨a, by simp, by simp [ha, hb]⟩
      | cons h _ => exact absurd h (by simp))
    let e : Fin k → V := fun i => ((A ∩ B).toFinset.equivFin.symm (Fin.castLE h1 i)).1
    have he : ∀ i, e i ∈ A ∩ B := fun i => by
      have := ((A ∩ B).toFinset.equivFin.symm (Fin.castLE h1 i)).2
      simpa using this
    have hinj : Function.Injective e := by
      intro i j hij
      exact Fin.castLE_injective h1 ((A ∩ B).toFinset.equivFin.symm.injective (Subtype.ext hij))
    refine ⟨e, e, fun i => .nil, fun i => (he i).1, fun i => (he i).2, fun i => .nil, ?_⟩
    intro i j hij v hv hv'
    simp only [Walk.support_nil, List.mem_singleton] at hv hv'
    exact hij (hinj (hv.symm.trans hv'))
  | succ n ih =>
    intro G A B k hn h
    obtain ⟨e, he⟩ : G.edgeSet.Nonempty := by
      rw [Set.nonempty_iff_ne_empty]; intro h0; rw [h0] at hn; simp at hn
    induction e using Sym2.ind with | mk x₀ y₀ =>
    have hcard : (G.deleteEdges {s(x₀, y₀)}).edgeSet.ncard = n := by
      rw [edgeSet_deleteEdges, Set.ncard_sdiff_singleton_of_mem he, hn]; rfl
    have hle : G.deleteEdges {s(x₀, y₀)} ≤ G := deleteEdges_le _
    by_cases hG' : ∀ S : Finset V, Hits (G.deleteEdges {s(x₀, y₀)}) A B S → k ≤ #S
    · obtain ⟨a, b, P, h1, h2, h3, h4⟩ := ih _ A B k hcard hG'
      refine ⟨a, b, fun i => (P i).mapLe hle, h1, h2, fun i => (h3 i).mapLe hle, ?_⟩
      intro i j hij v hv hv'
      simp only [Walk.support_mapLe_eq_support] at hv hv'
      exact h4 i j hij v hv hv'
    push Not at hG'
    obtain ⟨S, hS, hSk⟩ := hG'
    have hnS : ¬ Hits G A B S := fun h' => hSk.not_ge (h S h')
    unfold Hits at hnS
    push Not at hnS
    obtain ⟨a₀, ha₀, b₀, hb₀, p, hp⟩ := hnS
    obtain ⟨x, y, hxy, hx, hy⟩ : ∃ x y, s(x, y) = s(x₀, y₀) ∧ Av (G.deleteEdges {s(x₀, y₀)}) S a₀ x ∧
        Av (G.deleteEdges {s(x₀, y₀)}) S y b₀ := by
      rcases split (x := x₀) (y := y₀) (S := (S : Set V)) p hp with ⟨q, hq⟩ | h'
      · obtain ⟨v, hv, hv'⟩ := hS a₀ ha₀ b₀ hb₀ q
        exact absurd hv' (hq v hv)
      · exact h'
    rw [← hxy] at hcard hle hS hx hy he
    clear hxy
    have hadj : G.Adj x y := he
    set G' := G.deleteEdges {s(x, y)} with hG'
    have hxS : x ∉ S := hx.symm.left
    have hyS : y ∉ S := hy.left
    have hnot : ∀ a ∈ A, ∀ b ∈ B, ¬ Av G' S a b := by
      rintro a ha b hb ⟨p, hp⟩
      obtain ⟨v, hv, hv'⟩ := hS a ha b hb p
      exact hp v hv hv'
    have hswap : G.deleteEdges {s(y, x)} = G' := by rw [hG', Sym2.eq_swap]
    have hk1 : ∀ U : Finset V, Hits G' A ((insert x S : Finset V) : Set V) U → k ≤ #U := fun U hU =>
      h U (hits_of_hits hS hb₀ hy hU)
    have hk2 : ∀ U : Finset V, Hits G' B ((insert y S : Finset V) : Set V) U → k ≤ #U := fun U hU =>
      h U (hits_of_hits (x := y) (y := x) (hswap ▸ hS.symm) ha₀ (hswap ▸ hx.symm) (hswap ▸ hU)).symm
    have hT : ∀ z, z ∉ S → (∀ (C : Set V), Hits G' C ((insert z S : Finset V) : Set V) (insert z S)) := by
      intro z _ C a _ b hb p
      exact ⟨b, p.end_mem_support, hb⟩
    have hT1 : #(insert x S) = k := le_antisymm (by rw [card_insert_of_notMem hxS]; omega) (hk1 _ (hT x hxS A))
    have hT2 : #(insert y S) = k := le_antisymm (by rw [card_insert_of_notMem hyS]; omega) (hk2 _ (hT y hyS B))
    obtain ⟨a, t, P, hPa, hPt, hP, hPd⟩ := ih G' A _ k hcard hk1
    obtain ⟨b, t', Q, hQb, hQt, hQ, hQd⟩ := ih G' B _ k hcard hk2
    have cross : ∀ {i j v}, v ∈ (P i).support → v ∈ (Q j).support → v ∈ S ∧ v = t i ∧ v = t' j := by
      intro i j v h1 h2
      obtain ⟨p1, p2⟩ := av_of_mem hT1 (subset_insert _ _) P hP hPt hPd h1
      obtain ⟨q1, q2⟩ := av_of_mem hT2 (subset_insert _ _) Q hQ hQt hQd h2
      have hvS : v ∈ S := by
        by_contra hvS
        exact hnot _ (hPa i) _ (hQb j) ((p2 hvS).trans (q2 hvS).symm)
      exact ⟨hvS, p1 (mem_insert_of_mem hvS), q1 (mem_insert_of_mem hvS)⟩
    have surj := ends_surjective hT2 Q hQt hQd
    -- the partner of the `i`-th path
    have hpart : ∀ i, ∃ j, (t i = x ∧ t' j = y) ∨ (t i ∈ S ∧ t' j = t i) := by
      intro i
      rcases mem_insert.1 (hPt i) with h' | h'
      · obtain ⟨j, hj⟩ := surj y (mem_insert_self _ _)
        exact ⟨j, .inl ⟨h', hj⟩⟩
      · obtain ⟨j, hj⟩ := surj (t i) (mem_insert_of_mem h')
        exact ⟨j, .inr ⟨h', hj⟩⟩
    choose j hj using hpart
    have hW : ∀ i, ∃ W : G.Walk (a i) (b (j i)), W.IsPath ∧
        ∀ v ∈ W.support, v ∈ (P i).support ∨ v ∈ (Q (j i)).support := by
      intro i
      have hW : ∃ W : G.Walk (a i) (b (j i)), ∀ v ∈ W.support, v ∈ (P i).support ∨ v ∈ (Q (j i)).support := by
        rcases hj i with ⟨h1, h2⟩ | ⟨-, h2⟩
        · have hadj' : G.Adj (t i) (t' (j i)) := by rw [h1, h2]; exact hadj
          refine ⟨((P i).mapLe hle).append (.cons hadj' ((Q (j i)).mapLe hle).reverse), fun v hv => ?_⟩
          rw [Walk.mem_support_append_iff, Walk.support_cons, List.mem_cons, Walk.support_reverse, List.mem_reverse,
            Walk.support_mapLe_eq_support, Walk.support_mapLe_eq_support] at hv
          rcases hv with hv | rfl | hv
          · exact .inl hv
          · exact .inl (P i).end_mem_support
          · exact .inr hv
        · refine ⟨((P i).mapLe hle).append (((Q (j i)).mapLe hle).reverse.copy h2 rfl), fun v hv => ?_⟩
          rw [Walk.mem_support_append_iff, Walk.support_copy, Walk.support_reverse, List.mem_reverse,
            Walk.support_mapLe_eq_support, Walk.support_mapLe_eq_support] at hv
          exact hv
      obtain ⟨W, hW⟩ := hW
      exact ⟨W.bypass, W.bypass_isPath, fun v hv => hW v (W.support_bypass_subset_support hv)⟩
    choose W hWp hWs using hW
    have tinj : ∀ i i', t i = t i' → i = i' := by
      intro i i' h'
      by_contra hne
      exact hPd i i' hne _ (P i).end_mem_support (by rw [h']; exact (P i').end_mem_support)
    have same : ∀ {i i' v}, v ∈ (P i).support → v ∈ (Q (j i')).support → i = i' := by
      intro i i' v h1 h2
      obtain ⟨hvS, e1, e2⟩ := cross h1 h2
      rcases hj i' with ⟨-, h4⟩ | ⟨-, h4⟩
      · rw [h4] at e2; rw [e2] at hvS; exact absurd hvS hyS
      · exact tinj _ _ (by rw [← e1, e2, h4])
    refine ⟨a, fun i => b (j i), W, hPa, fun i => hQb _, hWp, ?_⟩
    intro i i' hii v hv hv'
    rcases hWs i v hv with h1 | h1 <;> rcases hWs i' v hv' with h2 | h2
    · exact hPd i i' hii v h1 h2
    · exact hii (same h1 h2)
    · exact hii (same h2 h1).symm
    · by_cases hjj : j i = j i'
      · rcases hj i with ⟨e1, e2⟩ | ⟨e1, e2⟩ <;> rcases hj i' with ⟨e3, e4⟩ | ⟨e3, e4⟩
        · exact hii (tinj _ _ (e1.trans e3.symm))
        · rw [hjj, e4] at e2; rw [e2] at e3; exact hyS e3
        · rw [← hjj, e2] at e4; rw [e4] at e1; exact hyS e1
        · exact hii (tinj _ _ (by rw [← e2, ← e4, hjj]))
      · exact hQd _ _ hjj v h1 h2

/-! ### Two vertices -/

/-- `S` is a vertex cut between `s` and `t`: a set of other vertices that meets every walk from `s` to `t`. -/
def VertexCut (G : SimpleGraph V) (s t : V) (S : Finset V) : Prop :=
  s ∉ S ∧ t ∉ S ∧ ∀ p : G.Walk s t, ∃ v ∈ p.support, v ∈ S

/-- There are `k` paths from `s` to `t` that pairwise have only the ends `s`, `t` in common. -/
def IndependentPaths (G : SimpleGraph V) (s t : V) (k : ℕ) : Prop :=
  ∃ P : Fin k → G.Walk s t, (∀ i, (P i).IsPath) ∧
    ∀ i j, i ≠ j → ∀ v ∈ (P i).support, v ∈ (P j).support → v = s ∨ v = t

/-- The easy direction. -/
theorem IndependentPaths.le_card {G : SimpleGraph V} {s t : V} {k : ℕ} (h : IndependentPaths G s t k) {S : Finset V}
    (hS : VertexCut G s t S) : k ≤ #S := by
  obtain ⟨P, -, hd⟩ := h
  choose f hf hf' using fun i => hS.2.2 (P i)
  have hinj : Function.Injective f := by
    intro i j hij
    by_contra hne
    rcases hd i j hne (f i) (hf i) (by rw [hij]; exact hf j) with h' | h'
    · exact hS.1 (h' ▸ hf' i)
    · exact hS.2.1 (h' ▸ hf' i)
  simpa using card_le_card_of_injOn (s := univ) f (fun i _ => hf' i) hinj.injOn

/-- `G` without the edges at `s` and `t`. -/
def inner (G : SimpleGraph V) (s t : V) : SimpleGraph V where
  Adj u v := G.Adj u v ∧ u ≠ s ∧ u ≠ t ∧ v ≠ s ∧ v ≠ t
  symm := ⟨fun _ _ h => ⟨h.1.symm, h.2.2.2.1, h.2.2.2.2, h.2.1, h.2.2.1⟩⟩
  loopless := ⟨fun _ h => h.1.ne rfl⟩

theorem inner_le (G : SimpleGraph V) (s t : V) : inner G s t ≤ G := fun _ _ h => h.1

theorem inner_support {G : SimpleGraph V} {s t a b : V} (p : (inner G s t).Walk a b) (h1 : a ≠ s) (h2 : a ≠ t) :
    ∀ v ∈ p.support, v ≠ s ∧ v ≠ t := by
  induction p with
  | nil => intro v hv; rw [Walk.support_nil, List.mem_singleton] at hv; subst hv; exact ⟨h1, h2⟩
  | cons h q ih =>
    intro v hv
    rw [Walk.support_cons, List.mem_cons] at hv
    rcases hv with rfl | hv
    · exact ⟨h1, h2⟩
    · exact ih h.2.2.2.1 h.2.2.2.2 v hv

theorem exists_inner {G : SimpleGraph V} {s t a b : V} (p : G.Walk a b) (h : ∀ v ∈ p.support, v ≠ s ∧ v ≠ t) :
    ∃ q : (inner G s t).Walk a b, q.support = p.support := by
  induction p with
  | nil => exact ⟨.nil, rfl⟩
  | @cons u v w h' q ih =>
    obtain ⟨q', hq'⟩ := ih fun v hv => h v (by simp [hv])
    have h1 := h u (by simp)
    have h2 := h v (by simp)
    have hadj : (inner G s t).Adj u v := ⟨h', h1.1, h1.2, h2.1, h2.2⟩
    exact ⟨.cons hadj q', by rw [Walk.support_cons, Walk.support_cons, hq']⟩

/-- An `s`-`t` path, with `s` and `t` different and not adjacent, contains a walk from a neighbour of `s` to a neighbour
of `t` that avoids `s` and `t`. -/
theorem exists_middle {G : SimpleGraph V} {s t : V} (hst : s ≠ t) (hn : ¬ G.Adj s t) (p : G.Walk s t) (hp : p.IsPath) :
    ∃ a b, G.Adj s a ∧ G.Adj t b ∧ ∃ q : G.Walk a b, ∀ v ∈ q.support, v ∈ p.support ∧ v ≠ s ∧ v ≠ t := by
  cases p with
  | nil => exact absurd rfl hst
  | @cons _ a _ h q =>
    have h1 := (Walk.cons_isPath_iff _ _).1 hp
    have hat : a ≠ t := by rintro rfl; exact hn h
    obtain ⟨r, hr⟩ : ∃ r : G.Walk t a, r = q.reverse := ⟨_, rfl⟩
    have hrs : ∀ v, v ∈ r.support ↔ v ∈ q.support := fun v => by rw [hr]; simp
    have hrp : r.IsPath := by rw [hr]; exact h1.1.reverse
    cases r with
    | nil => exact absurd rfl hat
    | @cons _ b _ h' r' =>
      have h2 := (Walk.cons_isPath_iff _ _).1 hrp
      refine ⟨a, b, h, h', r'.reverse, fun v hv => ?_⟩
      rw [Walk.support_reverse, List.mem_reverse] at hv
      have h3 := (hrs v).1 (by simp [hv])
      refine ⟨by simp [h3], ?_, ?_⟩
      · rintro rfl; exact h1.2 h3
      · rintro rfl; exact h2.2 hv

theorem independentPaths_of_le [Finite V] {G : SimpleGraph V} {s t : V} (hst : s ≠ t) (hn : ¬ G.Adj s t) {k : ℕ}
    (h : ∀ S : Finset V, VertexCut G s t S → k ≤ #S) : IndependentPaths G s t k := by
  classical
  obtain ⟨a, b, P, ha, hb, hP, hd⟩ := linked_of_hits _ (inner G s t) {a | G.Adj s a} {b | G.Adj t b} k rfl (by
    intro S hS
    refine (h (S.filter fun v => v ≠ s ∧ v ≠ t) ⟨by simp, by simp, fun p => ?_⟩).trans (card_filter_le _ _)
    obtain ⟨a, b, ha, hb, q, hq⟩ := exists_middle hst hn p.bypass p.bypass_isPath
    obtain ⟨q', hq'⟩ := exists_inner q fun v hv => (hq v hv).2
    obtain ⟨v, hv, hvS⟩ := hS a ha b hb q'
    rw [hq'] at hv
    exact ⟨v, p.support_bypass_subset_support (hq v hv).1, mem_filter.2 ⟨hvS, (hq v hv).2⟩⟩)
  have hav : ∀ i, ∀ v ∈ (P i).support, v ≠ s ∧ v ≠ t := fun i =>
    inner_support (P i) (G.ne_of_adj (ha i)).symm (by rintro h'; exact hn (h' ▸ ha i))
  let Q : ∀ i, G.Walk s (b i) := fun i => .cons (ha i) ((P i).mapLe (inner_le G s t))
  have hQs : ∀ i v, v ∈ (Q i).support ↔ v = s ∨ v ∈ (P i).support := fun i v => by simp [Q]
  have hQ : ∀ i, (Q i).IsPath := fun i =>
    ((hP i).mapLe (inner_le G s t)).cons (by rw [Walk.support_mapLe_eq_support]; exact fun h' => (hav i s h').1 rfl)
  have hR : ∀ i v, v ∈ ((Q i).concat (G.adj_symm (hb i))).support ↔ v = s ∨ v ∈ (P i).support ∨ v = t := by
    intro i v
    rw [Walk.support_concat]
    simp [hQs, or_assoc]
  refine ⟨fun i => (Q i).concat (G.adj_symm (hb i)), fun i => (hQ i).concat ?_ _, ?_⟩
  · rw [hQs]
    rintro (h' | h')
    · exact hst h'.symm
    · exact (hav i t h').2 rfl
  · intro i j hij v hv hv'
    rw [hR] at hv hv'
    rcases hv with hv | hv | hv
    · exact .inl hv
    · rcases hv' with hv' | hv' | hv'
      · exact .inl hv'
      · exact absurd hv' (hd i j hij v hv)
      · exact .inr hv'
    · exact .inr hv

/-- Q928813, **Menger's theorem** (vertex version): for two different, nonadjacent vertices `s`, `t` of a finite graph,
the smallest size of a set of other vertices that meets every walk from `s` to `t` equals the largest number of paths
from `s` to `t` that pairwise have only `s` and `t` in common. -/
theorem menger [Finite V] {G : SimpleGraph V} {s t : V} (hst : s ≠ t) (hn : ¬ G.Adj s t) :
    ∃ m, IsLeast {k | ∃ S : Finset V, VertexCut G s t S ∧ #S = k} m ∧ IsGreatest {k | IndependentPaths G s t k} m := by
  classical
  have := Fintype.ofFinite V
  have hne : ∃ k, ∃ S : Finset V, VertexCut G s t S ∧ #S = k := by
    refine ⟨_, univ.filter fun v => v ≠ s ∧ v ≠ t, ⟨by simp, by simp, fun p => ?_⟩, rfl⟩
    obtain ⟨a, b, -, -, q, hq⟩ := exists_middle hst hn p.bypass p.bypass_isPath
    exact ⟨a, p.support_bypass_subset_support (hq a q.start_mem_support).1, by
      simpa using (hq a q.start_mem_support).2⟩
  refine ⟨Nat.find hne, ⟨Nat.find_spec hne, fun k hk => Nat.find_min' hne hk⟩, ?_, ?_⟩
  · exact independentPaths_of_le hst hn fun S hS => Nat.find_min' hne ⟨S, hS, rfl⟩
  · intro k hk
    obtain ⟨S, hS, hSk⟩ := Nat.find_spec hne
    rw [← hSk]
    exact hk.le_card hS

/-! ### Edge version -/

/-- `F` is an edge cut between `s` and `t`: a set of edges that meets every walk from `s` to `t`. -/
def EdgeCut (G : SimpleGraph V) (s t : V) (F : Finset (Sym2 V)) : Prop :=
  (F : Set (Sym2 V)) ⊆ G.edgeSet ∧ ∀ p : G.Walk s t, ∃ e ∈ p.edges, e ∈ F

/-- There are `k` paths from `s` to `t` that pairwise have no edge in common. -/
def EdgeDisjointPaths (G : SimpleGraph V) (s t : V) (k : ℕ) : Prop :=
  ∃ P : Fin k → G.Walk s t, (∀ i, (P i).IsPath) ∧ ∀ i j, i ≠ j → ∀ e ∈ (P i).edges, e ∉ (P j).edges

theorem EdgeDisjointPaths.le_card {G : SimpleGraph V} {s t : V} {k : ℕ} (h : EdgeDisjointPaths G s t k)
    {F : Finset (Sym2 V)} (hF : EdgeCut G s t F) : k ≤ #F := by
  obtain ⟨P, -, hd⟩ := h
  choose f hf hf' using fun i => hF.2 (P i)
  have hinj : Function.Injective f := by
    intro i j hij
    by_contra hne
    exact hd i j hne (f i) (hf i) (by rw [hij]; exact hf j)
  simpa using card_le_card_of_injOn (s := univ) f (fun i _ => hf' i) hinj.injOn

/-- Two ends of one edge are joined by a walk that uses no other edge. -/
theorem walk_in_edge {G : SimpleGraph V} (e : G.edgeSet) {u v : V} (hu : u ∈ (e : Sym2 V)) (hv : v ∈ (e : Sym2 V)) :
    ∃ q : G.Walk u v, ∀ x ∈ q.edges, x = e := by
  by_cases huv : u = v
  · subst huv; exact ⟨.nil, by simp⟩
  · have he : (e : Sym2 V) = s(u, v) := (Sym2.mem_and_mem_iff huv).1 ⟨hu, hv⟩
    have hadj : G.Adj u v := by have := e.2; rwa [he] at this
    exact ⟨.cons hadj .nil, by simp [he]⟩

theorem walk_of_lineGraph {G : SimpleGraph V} {e f : G.edgeSet} (W : G.lineGraph.Walk e f) :
    ∀ {u v : V}, u ∈ (e : Sym2 V) → v ∈ (f : Sym2 V) →
      ∃ q : G.Walk u v, ∀ x ∈ q.edges, ∃ x' ∈ W.support, (x' : Sym2 V) = x := by
  induction W with
  | @nil e =>
    intro u v hu hv
    obtain ⟨q, hq⟩ := walk_in_edge e hu hv
    exact ⟨q, fun x hx => ⟨e, by simp, (hq x hx).symm⟩⟩
  | @cons e e' f h W ih =>
    intro u v hu hv
    obtain ⟨-, w, hw, hw'⟩ := lineGraph_adj_iff_exists.1 h
    obtain ⟨q, hq⟩ := walk_in_edge e hu hw
    obtain ⟨r, hr⟩ := ih hw' hv
    refine ⟨q.append r, fun x hx => ?_⟩
    rw [Walk.edges_append, List.mem_append] at hx
    rcases hx with hx | hx
    · exact ⟨e, by simp, (hq x hx).symm⟩
    · obtain ⟨x', h1, h2⟩ := hr x hx
      exact ⟨x', by simp [h1], h2⟩

theorem lineGraph_of_walk {G : SimpleGraph V} {u v : V} (p : G.Walk u v) (hp : ¬ p.Nil) :
    ∃ (e f : G.edgeSet), u ∈ (e : Sym2 V) ∧ v ∈ (f : Sym2 V) ∧
      ∃ W : G.lineGraph.Walk e f, ∀ x ∈ W.support, (x : Sym2 V) ∈ p.edges := by
  induction p with
  | nil => exact absurd .nil hp
  | @cons u w v h q ih =>
    by_cases hq : q.Nil
    · cases hq
      exact ⟨⟨s(u, w), h⟩, ⟨s(u, w), h⟩, by simp, by simp, .nil, by simp⟩
    · obtain ⟨e', f, h1, h2, W, hW⟩ := ih hq
      by_cases he : (⟨s(u, w), h⟩ : G.edgeSet) = e'
      · refine ⟨e', f, by rw [← he]; simp, h2, W, fun x hx => ?_⟩
        rw [Walk.edges_cons]; exact List.mem_cons_of_mem _ (hW x hx)
      · have hadj : G.lineGraph.Adj ⟨s(u, w), h⟩ e' := lineGraph_adj_iff_exists.2 ⟨he, w, by simp, h1⟩
        refine ⟨⟨s(u, w), h⟩, f, by simp, h2, .cons hadj W, fun x hx => ?_⟩
        rw [Walk.support_cons, List.mem_cons] at hx
        rw [Walk.edges_cons]
        rcases hx with rfl | hx
        · exact List.mem_cons_self
        · exact List.mem_cons_of_mem _ (hW x hx)

theorem edgeDisjointPaths_of_le [Finite V] {G : SimpleGraph V} {s t : V} (hst : s ≠ t) {k : ℕ}
    (h : ∀ F : Finset (Sym2 V), EdgeCut G s t F → k ≤ #F) : EdgeDisjointPaths G s t k := by
  classical
  obtain ⟨a, b, P, ha, hb, hP, hd⟩ := linked_of_hits _ G.lineGraph {e | s ∈ (e : Sym2 V)} {e | t ∈ (e : Sym2 V)} k rfl (by
    intro S hS
    refine (h (S.image Subtype.val) ⟨?_, fun p => ?_⟩).trans card_image_le
    · intro x hx
      obtain ⟨y, -, rfl⟩ := mem_image.1 (mem_coe.1 hx)
      exact y.2
    · obtain ⟨e, f, he, hf, W, hW⟩ := lineGraph_of_walk p (Walk.not_nil_of_ne hst)
      obtain ⟨x, hx, hxS⟩ := hS e he f hf W
      exact ⟨x, hW x hx, mem_image_of_mem _ hxS⟩)
  choose Q hQ using fun i => walk_of_lineGraph (P i) (ha i) (hb i)
  refine ⟨fun i => (Q i).bypass, fun i => (Q i).bypass_isPath, ?_⟩
  intro i j hij e he he'
  obtain ⟨x, h1, h2⟩ := hQ i e ((Q i).edges_bypass_subset_edges he)
  obtain ⟨y, h3, h4⟩ := hQ j e ((Q j).edges_bypass_subset_edges he')
  have hxy : x = y := Subtype.ext (h2.trans h4.symm)
  exact hd i j hij x h1 (hxy ▸ h3)

/-- Q928813, **Menger's theorem** (edge version): for two different vertices `s`, `t` of a finite graph, the smallest
size of a set of edges that meets every walk from `s` to `t` equals the largest number of paths from `s` to `t` that
pairwise have no edge in common. -/
theorem menger_edge [Finite V] {G : SimpleGraph V} {s t : V} (hst : s ≠ t) :
    ∃ m, IsLeast {k | ∃ F : Finset (Sym2 V), EdgeCut G s t F ∧ #F = k} m ∧
      IsGreatest {k | EdgeDisjointPaths G s t k} m := by
  classical
  have := Fintype.ofFinite V
  have hne : ∃ k, ∃ F : Finset (Sym2 V), EdgeCut G s t F ∧ #F = k := by
    refine ⟨_, univ.filter fun e => e ∈ G.edgeSet, ⟨fun e he => by simpa using he, fun p => ?_⟩, rfl⟩
    cases p with
    | nil => exact absurd rfl hst
    | @cons _ a _ h q => exact ⟨s(s, a), by simp, by simpa using h⟩
  refine ⟨Nat.find hne, ⟨Nat.find_spec hne, fun k hk => Nat.find_min' hne hk⟩, ?_, ?_⟩
  · exact edgeDisjointPaths_of_le hst fun S hS => Nat.find_min' hne ⟨S, hS, rfl⟩
  · intro k hk
    obtain ⟨S, hS, hSk⟩ := Nat.find_spec hne
    rw [← hSk]
    exact hk.le_card hS

end Thousand.Menger
