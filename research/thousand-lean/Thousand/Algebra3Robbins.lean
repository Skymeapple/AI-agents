import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Order.Zorn
import Mathlib.SetTheory.Cardinal.Order
import Mathlib.Tactic

/-! # Robbins' theorem on strong orientations -/

open Relation

namespace Thousand.Algebra3Robbins

variable {V : Type*} {G : SimpleGraph V}

/-- `A` is an orientation of `G`: each edge of `G` has exactly one of the two directions in `A`. -/
def IsOrientation (G : SimpleGraph V) (A : V → V → Prop) : Prop :=
  (∀ u v, A u v → G.Adj u v) ∧ ∀ u v, G.Adj u v → (A u v ∧ ¬ A v u) ∨ (A v u ∧ ¬ A u v)

/-- `A` is strongly connected: every vertex can be reached from every vertex along directed edges. -/
def IsStrong (A : V → V → Prop) : Prop := ∀ u v, ReflTransGen A u v

theorem rmono {r p : V → V → Prop} {a b : V} (h : ReflTransGen r a b) (hp : ∀ x y, r x y → p x y) :
    ReflTransGen p a b := by
  induction h with
  | refl => exact .refl
  | tail _ hbc ih => exact ih.tail (hp _ _ hbc)

theorem forward {A : V → V → Prop} (hA : IsOrientation G A) (hs : IsStrong A) :
    G.Preconnected ∧ ∀ e ∈ G.edgeSet, ¬ G.IsBridge e := by
  have key : ∀ u v, A u v → (G.deleteEdges {s(u, v)}).Reachable v u := by
    intro u v huv
    have h1 : ∀ w, ReflTransGen A v w → (G.deleteEdges {s(u, v)}).Reachable v w ∨
        (G.deleteEdges {s(u, v)}).Reachable v u := by
      intro w hw
      induction hw with
      | refl => exact .inl (SimpleGraph.Reachable.refl v)
      | @tail b c _ hbc ih =>
        rcases ih with h | h
        · by_cases he : s(b, c) = s(u, v)
          · rcases Sym2.eq_iff.1 he with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
            · exact .inr h
            · rcases hA.2 _ _ (hA.1 _ _ huv) with h2 | h2
              · exact absurd hbc h2.2
              · exact absurd huv h2.2
          · refine .inl (h.trans (SimpleGraph.Adj.reachable ?_))
            rw [SimpleGraph.deleteEdges_adj]
            exact ⟨hA.1 _ _ hbc, fun h3 => he h3⟩
        · exact .inr h
    exact (h1 u (hs v u)).elim id id
  constructor
  · intro u v
    have := hs u v
    induction this with
    | refl => exact SimpleGraph.Reachable.refl _
    | tail _ h ih => exact ih.trans (hA.1 _ _ h).reachable
  · intro e he
    induction e using Sym2.ind with
    | _ u v =>
    rw [SimpleGraph.isBridge_iff]
    rw [SimpleGraph.mem_edgeSet] at he
    rw [not_not]
    rcases hA.2 u v he with h | h
    · exact (key u v h.1).symm
    · have := key v u h.1
      rwa [Sym2.eq_swap] at this

/-- A strongly connected oriented subgraph with vertex set `p.1`. -/
def Good (G : SimpleGraph V) (r : V) (p : Set V × (V → V → Prop)) : Prop :=
  r ∈ p.1 ∧ (∀ u v, p.2 u v → G.Adj u v ∧ u ∈ p.1 ∧ v ∈ p.1) ∧ (∀ u v, p.2 u v → ¬ p.2 v u) ∧
    ∀ u ∈ p.1, ∀ v ∈ p.1, ReflTransGen p.2 u v

theorem exists_maximal (G : SimpleGraph V) (r : V) : ∃ p, Maximal (Good G r) p := by
  obtain ⟨m, -, hm⟩ := zorn_le_nonempty₀ {p | Good G r p} (fun c hc hchain y hy => by
    refine ⟨(⋃ p ∈ c, p.1, fun u v => ∃ p ∈ c, p.2 u v), ⟨?_, ?_, ?_, ?_⟩, fun p hp => ⟨?_, ?_⟩⟩
    · exact Set.mem_biUnion hy (hc hy).1
    · rintro u v ⟨p, hp, h⟩
      obtain ⟨h1, h2, h3⟩ := (hc hp).2.1 u v h
      exact ⟨h1, Set.mem_biUnion hp h2, Set.mem_biUnion hp h3⟩
    · rintro u v ⟨p, hp, h⟩ ⟨q, hq, h'⟩
      rcases hchain.total hp hq with hpq | hpq
      · exact (hc hq).2.2.1 u v (hpq.2 u v h) h'
      · exact (hc hp).2.2.1 u v h (hpq.2 v u h')
    · intro u hu v hv
      simp only [Set.mem_iUnion] at hu hv
      obtain ⟨p, hp, hu⟩ := hu
      obtain ⟨q, hq, hv⟩ := hv
      have mono (p) (hp : p ∈ c) {u v} (h : ReflTransGen p.2 u v) : ReflTransGen (fun u v => ∃ p ∈ c, p.2 u v) u v :=
        rmono h fun a b hab => ⟨p, hp, hab⟩
      rcases hchain.total hp hq with hpq | hpq
      · exact mono q hq ((hc hq).2.2.2 u (hpq.1 hu) v hv)
      · exact mono p hp ((hc hp).2.2.2 u hu v (hpq.1 hv))
    · exact fun x hx => Set.mem_biUnion hp hx
    · exact fun u v h => ⟨p, hp, h⟩) ({r}, fun _ _ => False) ⟨rfl, by simp, by simp, by
      rintro u rfl v rfl; exact .refl⟩
  exact ⟨m, hm⟩

/-- The part of a walk up to the first vertex in `S`. -/
theorem first_hit (S : Set V) {G : SimpleGraph V} {v u : V} (p : G.Walk v u) (hu : u ∈ S) :
    ∃ s ∈ S, ∃ q : G.Walk v s, q.edges.Sublist p.edges ∧ ∀ d ∈ q.darts, d.fst ∉ S := by
  induction p with
  | nil => exact ⟨_, hu, .nil, List.Sublist.refl _, by simp⟩
  | @cons a b c h p ih =>
    by_cases ha : a ∈ S
    · exact ⟨a, ha, .nil, by simp, by simp⟩
    · obtain ⟨s, hs, q, h1, h2⟩ := ih hu
      refine ⟨s, hs, .cons h q, ?_, ?_⟩
      · rw [SimpleGraph.Walk.edges_cons, SimpleGraph.Walk.edges_cons]
        exact h1.cons_cons _
      · intro d hd
        rw [SimpleGraph.Walk.darts_cons, List.mem_cons] at hd
        rcases hd with rfl | hd
        · exact ha
        · exact h2 d hd

theorem walk_reach {G : SimpleGraph V} {v s : V} (q : G.Walk v s) :
    ∀ w ∈ q.support, ReflTransGen (fun a b => ∃ d ∈ q.darts, d.fst = a ∧ d.snd = b) v w ∧
      ReflTransGen (fun a b => ∃ d ∈ q.darts, d.fst = a ∧ d.snd = b) w s := by
  induction q with
  | nil => intro w hw; rw [SimpleGraph.Walk.support_nil, List.mem_singleton] at hw; subst hw; exact ⟨.refl, .refl⟩
  | @cons a b c h q ih =>
    have mono {x y} (h' : ReflTransGen (fun a b => ∃ d ∈ q.darts, d.fst = a ∧ d.snd = b) x y) :
        ReflTransGen (fun a b => ∃ d ∈ (SimpleGraph.Walk.cons h q).darts, d.fst = a ∧ d.snd = b) x y :=
      rmono h' fun x y ⟨d, hd, hxy⟩ => ⟨d, by rw [SimpleGraph.Walk.darts_cons]; exact List.mem_cons_of_mem _ hd, hxy⟩
    have h0 : ReflTransGen (fun a b => ∃ d ∈ (SimpleGraph.Walk.cons h q).darts, d.fst = a ∧ d.snd = b) a b :=
      .single ⟨⟨(a, b), h⟩, by rw [SimpleGraph.Walk.darts_cons]; exact List.mem_cons_self, rfl, rfl⟩
    intro w hw
    rw [SimpleGraph.Walk.support_cons, List.mem_cons] at hw
    rcases hw with rfl | hw
    · exact ⟨.refl, h0.trans (mono (ih b q.start_mem_support).2)⟩
    · exact ⟨h0.trans (mono (ih w hw).1), mono (ih w hw).2⟩

theorem boundary (hG : G.Preconnected) {S : Set V} {r w : V} (hr : r ∈ S) (hw : w ∉ S) :
    ∃ u v, u ∈ S ∧ v ∉ S ∧ G.Adj u v := by
  obtain ⟨p⟩ := hG r w
  induction p with
  | nil => exact absurd hr hw
  | @cons a b c h p ih =>
    by_cases hb : b ∈ S
    · exact ih hb hw
    · exact ⟨a, b, hr, hb, h⟩

theorem backward (hG : G.Preconnected) (hb : ∀ e ∈ G.edgeSet, ¬ G.IsBridge e) :
    ∃ A, IsOrientation G A ∧ IsStrong A := by
  rcases isEmpty_or_nonempty V with hV | ⟨⟨r⟩⟩
  · exact ⟨fun _ _ => False, ⟨fun u => hV.elim u, fun u => hV.elim u⟩, fun u => hV.elim u⟩
  obtain ⟨⟨S, A⟩, ⟨hr, hA, hanti, hstr⟩, hmax⟩ := exists_maximal G r
  simp only at hr hA hanti hstr
  have hS : ∀ w, w ∈ S := by
    by_contra! ⟨w, hw⟩
    obtain ⟨u, v, hu, hv, huv⟩ := boundary hG hr hw
    have h1 : (G.deleteEdges {s(u, v)}).Reachable v u := by
      have := hb s(u, v) huv
      rw [SimpleGraph.isBridge_iff, not_not] at this
      exact this.symm
    obtain ⟨p, hp⟩ := h1.exists_isPath
    obtain ⟨s, hs, q, hq, hqS⟩ := first_hit S p hu
    have hnodup : q.edges.Nodup := hp.isTrail.edges_nodup.sublist hq
    let D : V → V → Prop := fun a b => ∃ d ∈ q.darts, d.fst = a ∧ d.snd = b
    let A' : V → V → Prop := fun a b => A a b ∨ (a = u ∧ b = v) ∨ D a b
    have hDadj {a b} (h : D a b) : (G.deleteEdges {s(u, v)}).Adj a b := by
      obtain ⟨d, -, rfl, rfl⟩ := h; exact d.adj
    have hDS {a b} (h : D a b) : a ∉ S := by
      obtain ⟨d, hd, rfl, rfl⟩ := h; exact hqS d hd
    have hDD {a b} (h : D a b) (h' : D b a) : False := by
      obtain ⟨d, hd, rfl, rfl⟩ := h
      obtain ⟨d', hd', h1, h2⟩ := h'
      have h3 : d'.edge = d.edge := by
        rw [SimpleGraph.Dart.edge, SimpleGraph.Dart.edge]
        exact Sym2.eq_iff.2 (.inr ⟨h1, h2⟩)
      have h4 : d' = d := List.inj_on_of_nodup_map hnodup hd' hd h3
      rw [h4] at h1
      exact d.adj.ne h1
    have hgood : Good G r (S ∪ {w | w ∈ q.support}, A') := by
      have monoA {x y} (h : ReflTransGen A x y) : ReflTransGen A' x y := rmono h fun _ _ => .inl
      have monoD {x y} (h : ReflTransGen D x y) : ReflTransGen A' x y := rmono h fun _ _ h => .inr (.inr h)
      have hreach : ∀ w ∈ S ∪ {w | w ∈ q.support}, ReflTransGen A' u w ∧ ReflTransGen A' w u := by
        rintro w (hw | hw)
        · exact ⟨monoA (hstr u hu w hw), monoA (hstr w hw u hu)⟩
        · obtain ⟨h1, h2⟩ := walk_reach q w hw
          exact ⟨(ReflTransGen.single (show A' u v from .inr (.inl ⟨rfl, rfl⟩))).trans (monoD h1),
            (monoD h2).trans (monoA (hstr s hs u hu))⟩
      refine ⟨.inl hr, ?_, ?_, fun a ha b hb => (hreach a ha).2.trans (hreach b hb).1⟩
      · rintro a b (h | ⟨rfl, rfl⟩ | h)
        · obtain ⟨h1, h2, h3⟩ := hA a b h
          exact ⟨h1, .inl h2, .inl h3⟩
        · exact ⟨huv, .inl hu, .inr q.start_mem_support⟩
        · refine ⟨(SimpleGraph.deleteEdges_le _) (hDadj h), ?_, ?_⟩
          · obtain ⟨d, hd, rfl, rfl⟩ := h
            exact .inr (q.dart_fst_mem_support_of_mem_darts hd)
          · obtain ⟨d, hd, rfl, rfl⟩ := h
            exact .inr (q.dart_snd_mem_support_of_mem_darts hd)
      · rintro a b (h | ⟨rfl, rfl⟩ | h) (h' | ⟨h1, h2⟩ | h')
        · exact hanti a b h h'
        · subst h1 h2; exact hv (hA _ _ h).2.1
        · exact hDS h' (hA a b h).2.2
        · exact hv (hA _ _ h').2.1
        · exact huv.ne h2
        · have := hDadj h'
          rw [SimpleGraph.deleteEdges_adj] at this
          exact this.2 (by rw [Set.mem_singleton_iff, Sym2.eq_swap])
        · exact hDS h (hA _ _ h').2.2
        · subst h1 h2
          have := hDadj h
          rw [SimpleGraph.deleteEdges_adj] at this
          exact this.2 (by rw [Set.mem_singleton_iff, Sym2.eq_swap])
        · exact hDD h h'
    exact hv ((hmax hgood ⟨Set.subset_union_left, fun _ _ => .inl⟩).1 (.inr q.start_mem_support))
  letI : LinearOrder V := WellOrderingRel.isWellOrder.linearOrder
  refine ⟨fun a b => A a b ∨ (G.Adj a b ∧ ¬ A b a ∧ a < b), ⟨?_, ?_⟩, fun a b => rmono (hstr a (hS a) b (hS b)) fun _ _ => .inl⟩
  · rintro a b (h | h)
    · exact (hA a b h).1
    · exact h.1
  · intro a b hab
    have h1 := hanti a b
    have h2 := hanti b a
    have h3 := hab.symm
    have h4 := lt_asymm (a := a) (b := b)
    have h5 := lt_or_gt_of_ne hab.ne
    have h6 : b > a ↔ a < b := Iff.rfl
    tauto

/-- Q7341043, **Robbins' theorem**: a graph has a strong orientation (each edge gets one direction so that every
vertex can be reached from every vertex along directed edges) if and only if it is connected and has no bridge.
The graph may be infinite. (The empty graph is strongly connected and connected here; `Preconnected` is
connectedness without the condition that there is a vertex.) -/
theorem robbins (G : SimpleGraph V) :
    (∃ A, IsOrientation G A ∧ IsStrong A) ↔ G.Preconnected ∧ ∀ e ∈ G.edgeSet, ¬ G.IsBridge e :=
  ⟨fun ⟨_, hA, hs⟩ => forward hA hs, fun ⟨h, h'⟩ => backward h h'⟩

end Thousand.Algebra3Robbins
