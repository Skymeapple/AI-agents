import Mathlib.Combinatorics.SimpleGraph.Matching
import Mathlib.Combinatorics.SimpleGraph.Paths
import Mathlib.Tactic

/-! # Berge's theorem on maximum matchings

The proof works with finite sets of edges and with lists of vertices. -/

namespace Thousand.Berge

open Finset

variable {V : Type*}

/-- A set of edges without loops in which different edges have no common end. -/
def Mat (M : Finset (Sym2 V)) : Prop := (∀ e ∈ M, ¬ e.IsDiag) ∧ ∀ e ∈ M, ∀ f ∈ M, ∀ v, v ∈ e → v ∈ f → e = f

/-- `v` is not an end of an edge of `M`. -/
def Free (M : Finset (Sym2 V)) (v : V) : Prop := ∀ e ∈ M, v ∉ e

/-- The list runs along edges, alternately in `E` but not in `M`, and in `M`; the first and the last edge are not in `M`. -/
inductive Alt (M : Finset (Sym2 V)) (E : Set (Sym2 V)) : List V → Prop
  | base {a b : V} : s(a, b) ∈ E → s(a, b) ∉ M → Alt M E [a, b]
  | step {a b c : V} {l : List V} : s(a, b) ∈ E → s(a, b) ∉ M → s(b, c) ∈ M → Alt M E (c :: l) → Alt M E (a :: b :: c :: l)

theorem Alt.congr {M M' : Finset (Sym2 V)} {E E' : Set (Sym2 V)} {l : List V} (h : Alt M E l)
    (hM : ∀ a ∈ l, ∀ b ∈ l, s(a, b) ∈ M ↔ s(a, b) ∈ M') (hE : E ⊆ E') : Alt M' E' l := by
  induction h with
  | base h1 h2 => exact .base (hE h1) (by rwa [← hM _ (by simp) _ (by simp)])
  | step h1 h2 h3 _ ih =>
    refine .step (hE h1) (by rwa [← hM _ (by simp) _ (by simp)]) ((hM _ (by simp) _ (by simp)).1 h3) (ih fun a ha b hb => ?_)
    exact hM a (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ ha)) b (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ hb))

/-- Every vertex of an alternating list is an end of an edge in `E` or in `M`; those that are not at the ends are ends of edges
of `M`. -/
theorem Alt.covered {M : Finset (Sym2 V)} {E : Set (Sym2 V)} {l : List V} (h : Alt M E l) :
    ∀ v ∈ l, ∃ e, v ∈ e ∧ (e ∈ E ∨ e ∈ M) := by
  induction h with
  | @base a b h1 _ =>
    intro v hv
    exact ⟨_, by simpa using hv, .inl h1⟩
  | @step a b c l h1 _ h3 _ ih =>
    intro v hv
    rcases List.mem_cons.1 hv with rfl | hv
    · exact ⟨s(v, b), by simp, .inl h1⟩
    rcases List.mem_cons.1 hv with rfl | hv
    · exact ⟨s(v, c), by simp, .inr h3⟩
    · exact ih v hv

theorem Alt.inner {M : Finset (Sym2 V)} {E : Set (Sym2 V)} {l : List V} (h : Alt M E l) :
    ∀ v ∈ l, Free M v → l.head? = some v ∨ l.getLast? = some v := by
  induction h with
  | @base a b h1 _ =>
    intro v hv _
    rcases List.mem_cons.1 hv with rfl | hv
    · exact .inl rfl
    · rw [List.mem_singleton.1 hv]; exact .inr rfl
  | @step a b c l h1 _ h3 _ ih =>
    intro v hv hf
    rcases List.mem_cons.1 hv with rfl | hv
    · exact .inl rfl
    rcases List.mem_cons.1 hv with rfl | hv
    · exact absurd (Sym2.mem_mk_left v c) (hf _ h3)
    · rcases ih v hv hf with h | h
      · obtain rfl : c = v := by simpa using h
        exact absurd (Sym2.mem_mk_right b c) (hf _ h3)
      · right; simpa using h

theorem Alt.reverse {M : Finset (Sym2 V)} {E : Set (Sym2 V)} {l : List V} (h : Alt M E l) : Alt M E l.reverse := by
  have app : ∀ {l : List V}, Alt M E l → ∀ {a b c : V} {k : List V}, l = k ++ [a] → s(a, b) ∈ M → s(b, c) ∈ E → s(b, c) ∉ M →
      Alt M E (l ++ [b, c]) := by
    intro l h
    induction h with
    | @base x y h1 h2 =>
      intro a b c k hk h3 h4 h5
      have : y = a := by simpa using congrArg List.getLast? hk
      subst this
      exact .step h1 h2 h3 (.base h4 h5)
    | @step x y z l h1 h2 h3 _ ih =>
      intro a b c k hk h4 h5 h6
      refine .step h1 h2 h3 ?_
      have h7 : (z :: l).getLast? = some a := by simpa using congrArg List.getLast? hk
      obtain ⟨k', hk'⟩ := List.getLast?_eq_some_iff.1 h7
      exact ih hk' h4 h5 h6
  induction h with
  | base h1 h2 => exact .base (by rwa [Sym2.eq_swap]) (by rwa [Sym2.eq_swap])
  | @step a b c l h1 h2 h3 _ ih =>
    have := app ih (a := c) (b := b) (c := a) (k := l.reverse) (by simp) (by rwa [Sym2.eq_swap]) (by rwa [Sym2.eq_swap])
      (by rwa [Sym2.eq_swap])
    simpa using this

section

variable [DecidableEq V]

theorem free_erase {M : Finset (Sym2 V)} {e : Sym2 V} {v : V} (h : Free (M.erase e) v) (hv : v ∉ e) : Free M v := by
  intro f hf hvf
  by_cases hfe : f = e
  · exact hv (hfe ▸ hvf)
  · exact h f (mem_erase.2 ⟨hfe, hf⟩) hvf

theorem Mat.erase {M : Finset (Sym2 V)} (h : Mat M) (e : Sym2 V) : Mat (M.erase e) :=
  ⟨fun f hf => h.1 f (mem_of_mem_erase hf), fun f hf g hg => h.2 f (mem_of_mem_erase hf) g (mem_of_mem_erase hg)⟩

theorem Mat.free {M : Finset (Sym2 V)} (h : Mat M) {e : Sym2 V} (he : e ∈ M) {v : V} (hv : v ∈ e) : Free (M.erase e) v :=
  fun f hf hvf => (mem_erase.1 hf).1 (h.2 f (mem_of_mem_erase hf) e he v hvf hv)

/-- The ends covered by a matching: twice the number of edges. -/
theorem Mat.card_cover {M : Finset (Sym2 V)} (h : Mat M) : #(M.biUnion Sym2.toFinset) = 2 * #M := by
  rw [card_biUnion]
  · rw [sum_congr rfl fun e he => Sym2.card_toFinset_of_not_isDiag e (h.1 e he), sum_const, smul_eq_mul, mul_comm]
  · intro e he f hf hef
    change Disjoint e.toFinset f.toFinset
    rw [Finset.disjoint_left]
    intro v hv hv'
    exact hef (h.2 e he f hf v (Sym2.mem_toFinset.1 hv) (Sym2.mem_toFinset.1 hv'))

/-- A larger matching gives an augmenting path. -/
theorem exists_alt (n : ℕ) : ∀ {M N : Finset (Sym2 V)}, #M = n → Mat M → Mat N → #M < #N →
    ∃ (a z : V) (l : List V), Alt M N (a :: l) ∧ (a :: l).Nodup ∧ (a :: l).getLast? = some z ∧ Free M a ∧ Free M z := by
  induction n with
  | zero =>
    intro M N hn _ hN hc
    obtain ⟨e, he⟩ := card_pos.1 (lt_of_le_of_lt (Nat.zero_le _) hc)
    have hM : M = ∅ := card_eq_zero.1 hn
    induction e with | _ a b =>
    refine ⟨a, b, [b], .base he (by simp [hM]), ?_, by simp, by simp [Free, hM], by simp [Free, hM]⟩
    have : a ≠ b := fun h => hN.1 _ he (by simpa using h)
    simpa using this
  | succ n ih =>
    intro M N hn hM hN hc
    -- a vertex that only the larger matching covers
    obtain ⟨a, ha, ha'⟩ : ∃ a ∈ N.biUnion Sym2.toFinset, a ∉ M.biUnion Sym2.toFinset := by
      by_contra hcon
      push Not at hcon
      have := card_le_card hcon
      rw [hM.card_cover, hN.card_cover] at this; omega
    have haM : Free M a := fun e he hae => ha' (mem_biUnion.2 ⟨e, he, Sym2.mem_toFinset.2 hae⟩)
    obtain ⟨e, he, hae⟩ := mem_biUnion.1 ha
    obtain ⟨b, rfl⟩ := Sym2.mem_toFinset.1 hae
    have hab : a ≠ b := fun h => hN.1 _ he (by simpa using h)
    have hnot : s(a, b) ∉ M := fun h => haM _ h (Sym2.mem_mk_left _ _)
    by_cases hb : Free M b
    · exact ⟨a, b, [b], .base he hnot, by simpa using hab, by simp, haM, hb⟩
    simp only [Free, not_forall, not_not] at hb
    obtain ⟨f, hf, hbf⟩ := hb
    obtain ⟨c, rfl⟩ := hbf
    have hbc : b ≠ c := fun h => hM.1 _ hf (by simpa using h)
    have hac : a ≠ c := by rintro rfl; exact haM _ hf (Sym2.mem_mk_right _ _)
    obtain ⟨x, z, l, h1, h2, h3, h4, h5⟩ := ih (M := M.erase s(b, c)) (N := N.erase s(a, b)) (by rw [card_erase_of_mem hf]; omega)
      (hM.erase _) (hN.erase _) (by rw [card_erase_of_mem hf, card_erase_of_mem he]; omega)
    have ha0 : a ∉ x :: l := by
      intro h
      obtain ⟨g, hg, hg' | hg'⟩ := h1.covered a h
      · exact hN.free he (Sym2.mem_mk_left _ _) g hg' hg
      · exact haM g (mem_of_mem_erase hg') hg
    have hb0 : b ∉ x :: l := by
      intro h
      obtain ⟨g, hg, hg' | hg'⟩ := h1.covered b h
      · exact hN.free he (Sym2.mem_mk_right _ _) g hg' hg
      · exact hM.free hf (Sym2.mem_mk_left _ _) g hg' hg
    have hcongr : ∀ {k : List V}, (∀ v ∈ k, v ∈ x :: l) → Alt (M.erase s(b, c)) (N.erase s(a, b) : Finset (Sym2 V)) k → Alt M N k := by
      intro k hk h
      refine h.congr (fun u hu v hv => ?_) (by simp)
      rw [mem_erase, and_iff_right]
      intro h
      have : b ∈ s(u, v) := by rw [h]; simp
      rcases Sym2.mem_iff.1 this with rfl | rfl
      · exact hb0 (hk _ hu)
      · exact hb0 (hk _ hv)
    have hzl : z ∈ x :: l := List.mem_of_getLast? h3
    have hx : x ≠ b := fun h => hb0 (by simp [h])
    have hz : z ≠ b := fun h => hb0 (h ▸ hzl)
    have fr : ∀ {v}, Free (M.erase s(b, c)) v → v ≠ b → v ≠ c → Free M v := fun h h1 h2 =>
      free_erase h (by simp [h1, h2])
    by_cases hcl : c ∈ x :: l
    · rcases h1.inner c hcl (hM.free hf (Sym2.mem_mk_right _ _)) with h | h
      · obtain rfl : x = c := by simpa using h
        have hzc : z ≠ x := by
          rintro rfl
          cases h1 with
          | base _ _ => simp at h3 h2; exact h2 h3.symm
          | step _ _ _ _ =>
            rw [List.getLast?_cons_cons] at h3
            exact (List.nodup_cons.1 h2).1 (List.mem_of_getLast? h3)
        refine ⟨a, z, b :: x :: l, .step he hnot hf (hcongr (fun _ h => h) h1), ?_, by simpa using h3, haM, fr h5 hz hzc⟩
        exact List.nodup_cons.2 ⟨by simp only [List.mem_cons, not_or] at ha0 ⊢; exact ⟨hab, ha0⟩, List.nodup_cons.2 ⟨hb0, h2⟩⟩
      · -- the path ends in `c`: reverse it
        have h6 : z = c := by rw [h3] at h; simpa using h
        subst h6
        obtain ⟨k, hk⟩ := List.getLast?_eq_some_iff.1 h3
        have hr : (x :: l).reverse = z :: k.reverse := by rw [hk]; simp
        have hxz : x ≠ z := by
          rintro rfl
          cases h1 with
          | base _ _ => simp at h3 h2; exact h2 h3.symm
          | step _ _ _ _ =>
            rw [List.getLast?_cons_cons] at h3
            exact (List.nodup_cons.1 h2).1 (List.mem_of_getLast? h3)
        have h7 := hcongr (fun v hv => List.mem_reverse.1 hv) h1.reverse
        rw [hr] at h7
        have mr : ∀ v, v ∈ z :: k.reverse ↔ v ∈ x :: l := fun v => by rw [← hr, List.mem_reverse]
        refine ⟨a, x, b :: z :: k.reverse, .step he hnot hf h7, ?_, ?_, haM, fr h4 hx hxz⟩
        · refine List.nodup_cons.2 ⟨?_, List.nodup_cons.2 ⟨by rw [mr]; exact hb0, by rw [← hr]; exact List.nodup_reverse.2 h2⟩⟩
          rw [List.mem_cons, mr, not_or]; exact ⟨hab, ha0⟩
        · rw [List.getLast?_cons_cons, List.getLast?_cons_cons, ← hr, List.getLast?_reverse]; rfl
    · have hxc : x ≠ c := by rintro rfl; exact hcl (by simp)
      have hzc : z ≠ c := by rintro rfl; exact hcl hzl
      exact ⟨x, z, l, hcongr (fun _ h => h) h1, h2, h3, fr h4 hx hxc, fr h5 hz hzc⟩

/-- An augmenting path gives a larger matching. -/
theorem exists_larger {E : Set (Sym2 V)} (hE : ∀ e ∈ E, ¬ e.IsDiag) (n : ℕ) : ∀ {M : Finset (Sym2 V)} {a z : V} {l : List V},
    l.length = n → Mat M → (M : Set (Sym2 V)) ⊆ E → Alt M E (a :: l) → (a :: l).Nodup → (a :: l).getLast? = some z → Free M a →
      Free M z → ∃ M' : Finset (Sym2 V), Mat M' ∧ (M' : Set (Sym2 V)) ⊆ E ∧ #M' = #M + 1 := by
  have ins : ∀ {M : Finset (Sym2 V)} {a b : V}, Mat M → a ≠ b → Free M a → Free M b → Mat (insert s(a, b) M) := by
    intro M a b hM hab ha hb
    refine ⟨fun e he => ?_, fun e he f hf v hv hv' => ?_⟩
    · rcases mem_insert.1 he with rfl | he
      · simpa using hab
      · exact hM.1 e he
    · have key : ∀ f ∈ M, v ∈ s(a, b) → v ∈ f → False := by
        intro g hg h1 h2
        rcases Sym2.mem_iff.1 h1 with h | h
        · exact ha g hg (h ▸ h2)
        · exact hb g hg (h ▸ h2)
      rcases mem_insert.1 he with rfl | he <;> rcases mem_insert.1 hf with rfl | hf
      · rfl
      · exact (key f hf hv hv').elim
      · exact (key e he hv' hv).elim
      · exact hM.2 e he f hf v hv hv'
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    intro M a z l hl hM hME h hnd hz ha hzf
    cases h with
    | @base _ b h1 h2 =>
      obtain rfl : b = z := by simpa using hz
      exact ⟨insert s(a, b) M, ins hM (by simpa using hnd) ha hzf, by rw [coe_insert]; exact Set.insert_subset h1 hME,
        card_insert_of_notMem h2⟩
    | @step _ b c l h1 h2 h3 h4 =>
      have hab : a ≠ b := by rintro rfl; simp at hnd
      have hbc : b ≠ c := by rintro rfl; simp at hnd
      have hac : a ≠ c := by rintro rfl; simp at hnd
      have hz' : (c :: l).getLast? = some z := by simpa using hz
      have hzm : z ∈ c :: l := List.mem_of_getLast? hz'
      have hnd1 := (List.nodup_cons.1 hnd)
      have hnd2 := (List.nodup_cons.1 hnd1.2)
      have haz : a ≠ z := by rintro rfl; exact hnd1.1 (List.mem_cons_of_mem _ hzm)
      have hbz : b ≠ z := by rintro rfl; exact hnd2.1 hzm
      have h2' : s(a, b) ∉ M.erase s(b, c) := fun h => h2 (mem_of_mem_erase h)
      have fr : ∀ v, v ≠ a → v ≠ b → Free (M.erase s(b, c)) v → Free (insert s(a, b) (M.erase s(b, c))) v := by
        intro v hva hvb h e he hve
        rcases mem_insert.1 he with rfl | he
        · rcases Sym2.mem_iff.1 hve with h | h
          · exact hva h
          · exact hvb h
        · exact h e he hve
      obtain ⟨M', g1, g2, g3⟩ := ih l.length (by simp at hl; omega) (M := insert s(a, b) (M.erase s(b, c))) (a := c) (z := z) (l := l) rfl
        (ins (hM.erase _) hab (fun e he => ha e (mem_of_mem_erase he)) (hM.free h3 (Sym2.mem_mk_left _ _)))
        (by
          rw [coe_insert]
          exact Set.insert_subset h1 fun e he => hME (mem_of_mem_erase he))
        (h4.congr (fun u hu v hv => by
          have hua : u ≠ a := by rintro rfl; exact hnd1.1 (List.mem_cons_of_mem _ hu)
          have hub : u ≠ b := by rintro rfl; exact hnd2.1 hu
          have hvb : v ≠ b := by rintro rfl; exact hnd2.1 hv
          have e1 : s(u, v) ≠ s(a, b) := by
            intro h; have : u ∈ s(a, b) := by rw [← h]; simp
            simp [hua, hub] at this
          have e2 : s(u, v) ≠ s(b, c) := by
            intro h; have : b ∈ s(u, v) := by rw [h]; simp
            simp [hub.symm, hvb.symm] at this
          rw [mem_insert, mem_erase, or_iff_right e1, and_iff_right e2]) subset_rfl)
        hnd2.2 hz' (fr c hac.symm hbc.symm (hM.free h3 (Sym2.mem_mk_right _ _)))
        (fr z haz.symm hbz.symm fun e he => hzf e (mem_of_mem_erase he))
      refine ⟨M', g1, g2, ?_⟩
      rw [g3, card_insert_of_notMem h2', card_erase_of_mem h3]
      have := card_pos.2 ⟨_, h3⟩; omega

end

/-! ### The theorem for graphs -/

variable {G : SimpleGraph V}

/-- `p` is an augmenting path for the matching `M`: a path between two different vertices that are not covered by `M`, whose edges are
alternately outside and inside `M`, starting outside (the edge number `i`, counted from `0`, is in `M` iff `i` is odd). -/
structure IsAugmenting (M : G.Subgraph) {u v : V} (p : G.Walk u v) : Prop where
  isPath : p.IsPath
  ne : u ≠ v
  start_free : u ∉ M.verts
  end_free : v ∉ M.verts
  alternating : ∀ i < p.length, (M.Adj (p.getVert i) (p.getVert (i + 1)) ↔ Odd i)

theorem exists_walk {M : Finset (Sym2 V)} (hM : (M : Set (Sym2 V)) ⊆ G.edgeSet) {l : List V} (h : Alt M G.edgeSet l) :
    ∀ {u v : V}, l.head? = some u → l.getLast? = some v →
      ∃ p : G.Walk u v, p.support = l ∧ ∀ i < p.length, (s(p.getVert i, p.getVert (i + 1)) ∈ M ↔ Odd i) := by
  induction h with
  | @base a b h1 h2 =>
    intro u v hu hv
    obtain rfl : a = u := by simpa using hu
    obtain rfl : b = v := by simpa using hv
    have h1 : G.Adj a b := h1
    refine ⟨.cons h1 .nil, by simp, fun i hi => ?_⟩
    obtain rfl : i = 0 := by simpa using hi
    simpa using h2
  | @step a b c l h1 h2 h3 h4 ih =>
    intro u v hu hv
    obtain rfl : a = u := by simpa using hu
    obtain ⟨p, hp, hp'⟩ := ih (u := c) (v := v) rfl (by simpa using hv)
    have hbc : G.Adj b c := hM h3
    have h1 : G.Adj a b := h1
    refine ⟨.cons h1 (.cons hbc p), by simp [hp], fun i hi => ?_⟩
    match i with
    | 0 => simpa using h2
    | 1 => simpa using h3
    | i + 2 =>
      have := hp' i (by simpa using hi)
      simp only [SimpleGraph.Walk.getVert_cons_succ]
      rw [this]; simp [Nat.odd_add]

theorem alt_of_walk {M : Finset (Sym2 V)} (n : ℕ) : ∀ {u v : V} (p : G.Walk u v), p.length = n → Odd n →
    (∀ i < p.length, (s(p.getVert i, p.getVert (i + 1)) ∈ M ↔ Odd i)) → Alt M G.edgeSet p.support := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    intro u v p hn ho hp
    match p with
    | .nil => simp at hn; subst hn; simp at ho
    | .cons h1 .nil =>
      have := hp 0 (by simp)
      exact .base h1 (by simpa using this)
    | .cons h1 (.cons h2 q) =>
      have a0 := hp 0 (by simp)
      have a1 := hp 1 (by simp)
      simp only [SimpleGraph.Walk.length_cons] at hn
      have := ih q.length (by omega) q rfl (by
          rw [← hn] at ho; simpa [Nat.odd_add] using ho) fun i hi => by
        have := hp (i + 2) (by simpa using hi)
        simp only [SimpleGraph.Walk.getVert_cons_succ] at this
        rw [this]; simp [Nat.odd_add]
      rw [SimpleGraph.Walk.support_cons, SimpleGraph.Walk.support_cons]
      rw [← SimpleGraph.Walk.cons_tail_support] at this ⊢
      exact .step h1 (by simpa using a0) (by simpa using a1) this

/-- The subgraph with a given set of edges. -/
def ofEdges (M : Finset (Sym2 V)) (hM : (M : Set (Sym2 V)) ⊆ G.edgeSet) : G.Subgraph where
  verts := {v | ∃ e ∈ M, v ∈ e}
  Adj a b := s(a, b) ∈ M
  adj_sub h := hM h
  edge_vert h := ⟨_, h, Sym2.mem_mk_left _ _⟩
  symm := ⟨fun a b h => by rwa [Sym2.eq_swap]⟩

theorem ofEdges_isMatching {M : Finset (Sym2 V)} (hM : (M : Set (Sym2 V)) ⊆ G.edgeSet) (h : Mat M) : (ofEdges M hM).IsMatching := by
  rintro v ⟨e, he, hv⟩
  obtain ⟨w, rfl⟩ := hv
  refine ⟨w, he, fun x hx => ?_⟩
  have := h.2 _ hx _ he v (Sym2.mem_mk_left _ _) (Sym2.mem_mk_left _ _)
  exact Sym2.congr_right.1 this

theorem ofEdges_edgeSet {M : Finset (Sym2 V)} (hM : (M : Set (Sym2 V)) ⊆ G.edgeSet) : (ofEdges M hM).edgeSet = M := by
  ext e; induction e with | _ a b => rfl

theorem mat_of_isMatching [Finite V] {M : G.Subgraph} (hM : M.IsMatching) : Mat (Set.toFinite M.edgeSet).toFinset := by
  refine ⟨fun e he => G.not_isDiag_of_mem_edgeSet (M.edgeSet_subset ((Set.Finite.mem_toFinset _).1 he)), ?_⟩
  intro e he f hf v hv hv'
  obtain ⟨a, rfl⟩ := hv
  obtain ⟨b, rfl⟩ := hv'
  have h1 : M.Adj v a := by simpa using he
  have h2 : M.Adj v b := by simpa using hf
  rw [hM.eq_of_adj_left h1 h2]

theorem free_iff [Finite V] {M : G.Subgraph} (hM : M.IsMatching) {v : V} : Free (Set.toFinite M.edgeSet).toFinset v ↔ v ∉ M.verts := by
  constructor
  · intro h hv
    obtain ⟨w, hw, -⟩ := hM hv
    exact h s(v, w) (by simpa using hw) (Sym2.mem_mk_left _ _)
  · intro h e he hv
    obtain ⟨a, rfl⟩ := hv
    have h1 : M.Adj v a := by simpa using he
    exact h (M.edge_vert h1)

/-- Q552367, **Berge's theorem**: a matching `M` in a finite graph has the largest possible number of edges if and only if there is no
augmenting path for `M`. -/
theorem berge [Finite V] {M : G.Subgraph} (hM : M.IsMatching) :
    (∀ M' : G.Subgraph, M'.IsMatching → M'.edgeSet.ncard ≤ M.edgeSet.ncard) ↔
      ¬ ∃ (u v : V) (p : G.Walk u v), IsAugmenting M p := by
  classical
  set F := (Set.toFinite M.edgeSet).toFinset with hF
  have mF : ∀ a b, s(a, b) ∈ F ↔ M.Adj a b := fun a b => by simp [hF]
  have hFG : (F : Set (Sym2 V)) ⊆ G.edgeSet := by rw [hF, Set.Finite.coe_toFinset]; exact M.edgeSet_subset
  have cF : ∀ M' : G.Subgraph, M'.edgeSet.ncard = #(Set.toFinite M'.edgeSet).toFinset := fun M' =>
    Set.ncard_eq_toFinset_card _ _
  constructor
  · rintro hmax ⟨u, v, p, hp⟩
    have hpos : 0 < p.length := by
      rw [Nat.pos_iff_ne_zero]; intro h; exact hp.ne (SimpleGraph.Walk.eq_of_length_eq_zero h)
    have hodd : Odd p.length := by
      have h1 := hp.alternating (p.length - 1) (by omega)
      rw [Nat.sub_add_cancel hpos, SimpleGraph.Walk.getVert_length] at h1
      have h2 : ¬ Odd (p.length - 1) := fun h => hp.end_free (M.edge_vert (h1.2 h).symm)
      rw [Nat.not_odd_iff_even] at h2
      have := h2.add_one; rwa [show p.length - 1 + 1 = p.length by omega] at this
    have h1 := alt_of_walk (M := F) p.length p rfl hodd fun i hi => by rw [mF]; exact hp.alternating i hi
    have h2 := hp.isPath.support_nodup
    have h3 : p.support.getLast? = some v := by
      rw [List.getLast?_eq_some_getLast p.support_ne_nil, SimpleGraph.Walk.getLast_support]
    rw [← SimpleGraph.Walk.cons_tail_support] at h1 h2 h3
    obtain ⟨M', g1, g2, g3⟩ := exists_larger (fun e he => G.not_isDiag_of_mem_edgeSet he) _ rfl (mat_of_isMatching hM) hFG h1 h2 h3
      ((free_iff hM).2 hp.start_free) ((free_iff hM).2 hp.end_free)
    have := hmax _ (ofEdges_isMatching g2 g1)
    rw [ofEdges_edgeSet, Set.ncard_coe_finset, cF M] at this
    omega
  · intro hno M' hM'
    by_contra hc
    rw [cF M, cF M', not_le] at hc
    obtain ⟨a, z, l, h1, h2, h3, h4, h5⟩ := exists_alt _ rfl (mat_of_isMatching hM) (mat_of_isMatching hM') hc
    have h1' : Alt F G.edgeSet (a :: l) := h1.congr (fun _ _ _ _ => Iff.rfl) (by
      rw [Set.Finite.coe_toFinset]; exact M'.edgeSet_subset)
    obtain ⟨p, hp, hp'⟩ := exists_walk hFG h1' (u := a) (v := z) rfl h3
    refine hno ⟨a, z, p, ⟨?_, ?_, (free_iff hM).1 h4, (free_iff hM).1 h5, fun i hi => ?_⟩⟩
    · rw [SimpleGraph.Walk.isPath_def, hp]; exact h2
    · rintro rfl
      cases h1 with
      | base _ _ => simp at h3 h2; exact h2 h3.symm
      | step _ _ _ _ =>
        rw [List.getLast?_cons_cons] at h3
        exact (List.nodup_cons.1 h2).1 (List.mem_of_getLast? h3)
    · rw [← mF]; exact hp' i hi

end Thousand.Berge
