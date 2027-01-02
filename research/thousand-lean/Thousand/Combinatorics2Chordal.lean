import Thousand.CombinatoricsMenger
import Mathlib.Combinatorics.SimpleGraph.Clique

/-! # Dirac's theorem on chordal graphs -/

namespace Thousand.Chordal

open SimpleGraph Thousand.Menger

variable {V : Type*} {G : SimpleGraph V}

/-- A graph is chordal if every cycle of length at least 4 has a chord: an edge of the graph between two vertices of the
cycle that is not an edge of the cycle. -/
def IsChordal (G : SimpleGraph V) : Prop :=
  ∀ (u : V) (c : G.Walk u u), c.IsCycle → 4 ≤ c.length →
    ∃ a ∈ c.support, ∃ b ∈ c.support, G.Adj a b ∧ s(a, b) ∉ c.edges

/-- `S` is a minimal separator of `a` and `b`: it contains neither of them, every walk from `a` to `b` meets `S`, and no
proper subset has this property. -/
def IsMinSeparator (G : SimpleGraph V) (a b : V) (S : Set V) : Prop :=
  a ∉ S ∧ b ∉ S ∧ (∀ p : G.Walk a b, ∃ v ∈ p.support, v ∈ S) ∧
    ∀ T, T ⊂ S → ∃ p : G.Walk a b, ∀ v ∈ p.support, v ∉ T

/-- A shortest walk in a set `Z` is a path without chords. -/
theorem exists_chordless {Z : Set V} {x y : V} (h : ∃ p : G.Walk x y, ∀ v ∈ p.support, v ∈ Z) :
    ∃ p : G.Walk x y, (∀ v ∈ p.support, v ∈ Z) ∧ p.IsPath ∧
      ∀ a ∈ p.support, ∀ b ∈ p.support, G.Adj a b → s(a, b) ∈ p.edges := by
  classical
  have hex : ∃ n, ∃ p : G.Walk x y, (∀ v ∈ p.support, v ∈ Z) ∧ p.length = n := by
    obtain ⟨p, hp⟩ := h; exact ⟨_, p, hp, rfl⟩
  obtain ⟨p, hp, hn⟩ := Nat.find_spec hex
  have hmin : ∀ q : G.Walk x y, (∀ v ∈ q.support, v ∈ Z) → p.length ≤ q.length := by
    intro q hq; rw [hn]; exact Nat.find_min' hex ⟨q, hq, rfl⟩
  have hpath : p.IsPath := by
    have := hmin p.bypass fun v hv => hp v (p.support_bypass_sublist_support.subset hv)
    rw [← (Walk.length_le_bypass_length_iff p).1 this]; exact p.bypass_isPath
  refine ⟨p, hp, hpath, ?_⟩
  have key : ∀ i j, i < j → j ≤ p.length → G.Adj (p.getVert i) (p.getVert j) → j = i + 1 := by
    intro i j hij hj hadj
    have := hmin ((p.take i).append (.cons hadj (p.drop j))) (by
      intro v hv
      rw [Walk.mem_support_append_iff, Walk.support_cons, List.mem_cons] at hv
      rcases hv with hv | rfl | hv
      · exact hp v ((p.isSubwalk_take i).support_subset hv)
      · exact hp _ (p.getVert_mem_support i)
      · exact hp v ((p.isSubwalk_drop j).support_subset hv))
    simp only [Walk.length_append, Walk.length_cons, Walk.take_length, Walk.drop_length] at this
    omega
  intro a ha b hb hab
  obtain ⟨i, rfl, hi⟩ := Walk.mem_support_iff_exists_getVert.1 ha
  obtain ⟨j, rfl, hj⟩ := Walk.mem_support_iff_exists_getVert.1 hb
  rw [Walk.mk_mem_edges_iff_exists]
  rcases lt_trichotomy i j with h | h | h
  · obtain rfl := key i j h hj hab
    exact ⟨i, by omega, rfl⟩
  · subst h; exact absurd hab (G.irrefl)
  · obtain rfl := key j i h hi hab.symm
    exact ⟨j, by omega, Sym2.eq_swap⟩

/-- A walk that leaves the component of `a` in `G - T` through the single vertex `x` of `T`. -/
theorem exists_neighbour {T : Set V} {a x : V} : ∀ {u b : V} (p : G.Walk u b), Av G T a u → ¬ Av G T a b →
    (∀ v ∈ p.support, v ∈ T → v = x) → ∃ v, Av G T a v ∧ G.Adj v x
  | _, _, .nil, h1, h2, _ => absurd h1 h2
  | u, b, .cons (v := w) hadj p, h1, h2, h3 => by
    by_cases hw : w ∈ T
    · have : w = x := h3 w (by simp) hw
      exact ⟨u, h1, this ▸ hadj⟩
    · exact exists_neighbour p (h1.trans (Av.cons h1.symm.left hadj (.refl hw))) h2
        fun v hv => h3 v (by simp [hv])

/-- The main step: in a chordal graph, two vertices of a separator `T` that are both needed are adjacent. -/
theorem adj_of_needed (hG : IsChordal G) {T : Set V} {a b x y : V} (hx : x ∈ T) (hy : y ∈ T) (hxy : x ≠ y)
    (hsep : ¬ Av G T a b) (ha : a ∉ T) (hb : b ∉ T) (h1 : Av G (T \ {x}) a b) (h2 : Av G (T \ {y}) a b) :
    G.Adj x y := by
  by_contra hna
  have nb : ∀ {a b z : V}, a ∉ T → ¬ Av G T a b → Av G (T \ {z}) a b → ∃ v, Av G T a v ∧ G.Adj v z := by
    rintro a b z ha hs ⟨p, hp⟩
    exact exists_neighbour p (.refl ha) hs fun v hv hvT => by
      by_contra hne; exact hp v hv ⟨hvT, hne⟩
  -- a chordless path between `x` and `y` through the component of `a`
  have side : ∀ {a b x y : V}, a ∉ T → ¬ Av G T a b → Av G (T \ {x}) a b → Av G (T \ {y}) a b →
      ∃ p : G.Walk x y, ∀ v ∈ p.support, v ∈ {v | Av G T a v} ∪ {x, y} := by
    intro a b x y ha hs h1 h2
    obtain ⟨v, hv, hvx⟩ := nb ha hs h1
    obtain ⟨w, hw, hwy⟩ := nb ha hs h2
    obtain ⟨p, hp⟩ := hv.symm.trans hw
    refine ⟨.cons hvx.symm (p.append (.cons hwy .nil)), fun z hz => ?_⟩
    simp only [Walk.support_cons, List.mem_cons, Walk.mem_support_append_iff, Walk.support_nil, List.not_mem_nil,
      or_false] at hz
    rcases hz with rfl | hz | rfl | rfl
    · simp
    · left
      classical
      exact hv.trans ⟨p.takeUntil z hz, fun t ht => hp t (p.support_takeUntil_subset_support hz ht)⟩
    · left; exact hw
    · simp
  obtain ⟨P, hP, hPp, hPc⟩ := exists_chordless (side ha hsep h1 h2)
  obtain ⟨Q, hQ, hQp, hQc⟩ := exists_chordless (side (x := y) (y := x) hb (fun h => hsep h.symm) h2.symm h1.symm)
  have disj : ∀ v, Av G T a v → Av G T b v → False := fun v h h' => hsep (h.trans h'.symm)
  have hT : ∀ {a v}, Av G T a v → v ∉ T := fun h => h.symm.left
  have common : ∀ z, z ∈ P.support → z ∈ Q.support → z = x ∨ z = y := by
    intro z hz hz'
    rcases hP z hz with h | h
    · rcases hQ z hz' with h' | h'
      · exact (disj z h h').elim
      · rcases h' with rfl | rfl <;> simp
    · rcases h with rfl | rfl <;> simp
  have hlen : ∀ {x y : V} (p : G.Walk x y), x ≠ y → ¬ G.Adj x y → 2 ≤ p.length := by
    intro x y p h h'
    rcases p with _ | ⟨h1, _ | ⟨h2, p⟩⟩
    · exact absurd rfl h
    · exact absurd h1 h'
    · simp
  have hPl := hlen P hxy hna
  have hQl := hlen Q hxy.symm fun h => hna h.symm
  have hc : (P.append Q).IsCycle := by
    rw [Walk.isCycle_def]
    have hst : (P.append Q).support.tail = P.support.tail ++ Q.support.tail := by
      rw [Walk.support_append, ← P.cons_tail_support]; rfl
    refine ⟨⟨?_⟩, ?_, ?_⟩
    · rw [Walk.edges_append]
      refine List.Nodup.append hPp.isTrail.edges_nodup hQp.isTrail.edges_nodup ?_
      intro e he he'
      induction e using Sym2.ind with | mk u v =>
      have huv := P.adj_of_mem_edges he
      have hu := common u (P.fst_mem_support_of_mem_edges he) (Q.fst_mem_support_of_mem_edges he')
      have hv := common v (P.snd_mem_support_of_mem_edges he) (Q.snd_mem_support_of_mem_edges he')
      rcases hu with rfl | rfl <;> rcases hv with rfl | rfl
      · exact G.irrefl huv
      · exact hna huv
      · exact hna huv.symm
      · exact G.irrefl huv
    · intro h
      have := congrArg Walk.length h
      rw [Walk.length_append, Walk.length_nil] at this; omega
    · rw [hst]
      have n1 := hPp.support_nodup
      have n2 := hQp.support_nodup
      rw [← Walk.cons_tail_support, List.nodup_cons] at n1 n2
      refine List.Nodup.append n1.2 n2.2 fun z hz hz' => ?_
      rcases common z (List.mem_of_mem_tail hz) (List.mem_of_mem_tail hz') with rfl | rfl
      · exact n1.1 hz
      · exact n2.1 hz'
  obtain ⟨u, hu, v, hv, huv, hne⟩ := hG x _ hc (by rw [Walk.length_append]; omega)
  apply hne
  rw [Walk.edges_append, List.mem_append]
  have cross : ∀ u v, u ∈ P.support → v ∈ Q.support → G.Adj u v → s(u, v) ∈ P.edges ∨ s(u, v) ∈ Q.edges := by
    intro u v hu hv huv
    have ends : ∀ z, z = x ∨ z = y → z ∈ P.support ∧ z ∈ Q.support := by rintro z (rfl | rfl) <;> simp
    rcases hP u hu with h | h
    · rcases hQ v hv with h' | h'
      · exact (disj v (h.trans (Av.cons (hT h) huv (.refl (hT h')))) h').elim
      · exact .inl (hPc u hu v (ends v (by rcases h' with rfl | rfl <;> simp)).1 huv)
    · exact .inr (hQc u (ends u h).2 v hv huv)
  rw [Walk.mem_support_append_iff] at hu hv
  rcases hu with hu | hu <;> rcases hv with hv | hv
  · exact .inl (hPc u hu v hv huv)
  · exact cross u v hu hv huv
  · rw [Sym2.eq_swap]; exact cross v u hv hu huv.symm
  · exact .inr (hQc u hu v hv huv)

/-- A vertex is simplicial in the set `W` if its neighbours in `W` are pairwise adjacent. -/
def SimplicialIn (G : SimpleGraph V) (W : Set V) (v : V) : Prop := v ∈ W ∧ G.IsClique (G.neighborSet v ∩ W)

/-- Every nonempty set `W` of vertices of a chordal graph is a clique or contains two nonadjacent vertices that are
simplicial in `W`. -/
theorem simplicial_step [Finite V] (hG : IsChordal G) (n : ℕ) : ∀ W : Set V, W.ncard = n →
    G.IsClique W ∨ ∃ u v, u ≠ v ∧ ¬ G.Adj u v ∧ SimplicialIn G W u ∧ SimplicialIn G W v := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro W hW
  by_cases hcl : G.IsClique W
  · exact .inl hcl
  right
  obtain ⟨a, ha, b, hb, hab, hna⟩ : ∃ a ∈ W, ∃ b ∈ W, a ≠ b ∧ ¬ G.Adj a b := by
    by_contra h; push Not at h
    exact hcl fun a ha b hb hab => h a ha b hb hab
  -- a minimal set `S ⊆ W` that separates `a` and `b` in `W`
  let P : Set V → Prop := fun S => S ⊆ W \ {a, b} ∧ ¬ Av G (S ∪ Wᶜ) a b
  have hP0 : P (W \ {a, b}) := by
    refine ⟨subset_rfl, ?_⟩
    rintro ⟨p, hp⟩
    have hmem : ∀ v ∈ p.support, v = a ∨ v = b := by
      intro v hv
      have := hp v hv
      by_contra hcon; push Not at hcon
      apply this
      by_cases hvW : v ∈ W
      · exact .inl ⟨hvW, by simp [hcon.1, hcon.2]⟩
      · exact .inr hvW
    rcases p with _ | ⟨h1, p⟩
    · exact hab rfl
    · rename_i w
      have hw : w = a ∨ w = b := hmem w (by simp)
      rcases hw with rfl | rfl
      · exact G.irrefl h1
      · exact hna h1
  obtain ⟨S, -, hSP, hSmin⟩ : ∃ S ⊆ W \ {a, b}, P S ∧ ∀ T, P T → T ⊆ S → S ⊆ T := by
    obtain ⟨S, h1, h2⟩ := (Set.toFinite {S | P S}).exists_le_minimal hP0
    exact ⟨S, h1, h2.1, fun T hT hTS => h2.2 hT hTS⟩
  obtain ⟨hSW, hsep⟩ := hSP
  have haT : a ∉ S ∪ Wᶜ := by rintro (h | h); exacts [(hSW h).2 (by simp), h ha]
  have hbT : b ∉ S ∪ Wᶜ := by rintro (h | h); exacts [(hSW h).2 (by simp), h hb]
  have hless : ∀ x ∈ S, Av G ((S ∪ Wᶜ) \ {x}) a b := by
    intro x hx
    by_contra hcon
    have : P (S \ {x}) := by
      refine ⟨Set.diff_subset.trans hSW, ?_⟩
      have e : S \ {x} ∪ Wᶜ = (S ∪ Wᶜ) \ {x} := by
        ext v
        simp only [Set.mem_union, Set.mem_sdiff, Set.mem_singleton_iff, Set.mem_compl_iff]
        constructor
        · rintro (h | h)
          · exact ⟨.inl h.1, h.2⟩
          · exact ⟨.inr h, by rintro rfl; exact h (hSW hx).1⟩
        · rintro ⟨h | h, h'⟩
          · exact .inl ⟨h, h'⟩
          · exact .inr h
      rwa [e]
    exact (hSmin _ this Set.diff_subset hx).2 rfl
  have hScl : G.IsClique S := fun x hx y hy hxy =>
    adj_of_needed hG (Or.inl hx : x ∈ S ∪ Wᶜ) (Or.inl hy : y ∈ S ∪ Wᶜ) hxy hsep haT hbT (hless x hx) (hless y hy)
  -- one side
  have side : ∀ a b, a ∈ W → b ∈ W → a ∉ S ∪ Wᶜ → b ∉ S ∪ Wᶜ → ¬ Av G (S ∪ Wᶜ) a b →
      ∃ u, Av G (S ∪ Wᶜ) a u ∧ SimplicialIn G W u := by
    intro a b ha hb haT hbT hsep
    let A : Set V := {v | Av G (S ∪ Wᶜ) a v}
    have hAW : A ∪ S ⊆ W := by
      rintro v (h | h)
      · by_contra hv; exact Av.left (Av.symm h) (.inr hv)
      · exact (hSW h).1
    have hlt : (A ∪ S).ncard < n := by
      rw [← hW]
      refine Set.ncard_lt_ncard ⟨hAW, fun h => ?_⟩ (Set.toFinite _)
      rcases h hb with h | h
      · exact hsep h
      · exact hbT (.inl h)
    have fin : ∀ u ∈ A, SimplicialIn G (A ∪ S) u → SimplicialIn G W u := by
      rintro u hu ⟨-, h⟩
      suffices hsub : G.neighborSet u ∩ W ⊆ G.neighborSet u ∩ (A ∪ S) by
        exact ⟨hAW (.inl hu), IsClique.subset hsub h⟩
      intro v hv
      refine ⟨hv.1, ?_⟩
      by_cases hvS : v ∈ S
      · exact .inr hvS
      · have hvT : v ∉ S ∪ Wᶜ := by rintro (h | h); exacts [hvS h, h hv.2]
        exact .inl (Av.trans hu (Av.cons (Av.symm hu).left hv.1 (.refl hvT)))
    have haA : a ∈ A := Av.refl haT
    rcases ih _ hlt (A ∪ S) rfl with h | ⟨u, v, huv, hna, hu, hv⟩
    · exact ⟨a, haA, fin a haA ⟨.inl haA, IsClique.subset Set.inter_subset_right h⟩⟩
    · rcases hu.1 with h | h
      · exact ⟨u, h, fin u h hu⟩
      · rcases hv.1 with h' | h'
        · exact ⟨v, h', fin v h' hv⟩
        · exact absurd (hScl h h' huv) hna
  obtain ⟨u, hu, hu'⟩ := side a b ha hb haT hbT hsep
  obtain ⟨v, hv, hv'⟩ := side b a hb ha hbT haT fun h => hsep h.symm
  refine ⟨u, v, ?_, fun h => ?_, hu', hv'⟩
  · rintro rfl; exact hsep (hu.trans hv.symm)
  · exact hsep (hu.trans ((Av.cons hu.symm.left h (.refl hv.symm.left)).trans hv.symm))

/-- Q1322892, **Dirac's theorem on chordal graphs**, first part: a finite graph is chordal iff every minimal separator
(of two vertices) is a clique. -/
theorem chordal_iff [Finite V] : IsChordal G ↔ ∀ a b S, IsMinSeparator G a b S → G.IsClique S := by
  constructor
  · rintro hG a b S ⟨ha, hb, hsep, hmin⟩ x hx y hy hxy
    have hl : ∀ x ∈ S, Av G (S \ {x}) a b := fun x hx =>
      hmin _ ⟨Set.diff_subset, fun h => (h hx).2 rfl⟩
    refine adj_of_needed hG hx hy hxy ?_ ha hb (hl x hx) (hl y hy)
    rintro ⟨p, hp⟩
    obtain ⟨v, hv, hv'⟩ := hsep p
    exact hp v hv hv'
  · intro h u c hc hlen
    have inj := hc.getVert_injOn
    have h0 : c.getVert 0 = c.getVert c.length := by simp
    have hne : ∀ i j, 0 < i → i ≤ c.length → 0 < j → j ≤ c.length → c.getVert i = c.getVert j → i = j :=
      fun i j h1 h2 h3 h4 h5 => inj ⟨h1, h2⟩ ⟨h3, h4⟩ h5
    -- an edge between `p 1`, `p j` or between `p 2`, `p n` is a chord
    have notedge : ∀ i j, 0 < i → i + 1 < j → j ≤ c.length → ¬ (i = 1 ∧ j = c.length) →
        s(c.getVert i, c.getVert j) ∉ c.edges := by
      intro i j hi hij hj hn he
      rw [Walk.mk_mem_edges_iff_exists] at he
      obtain ⟨k, hk, he⟩ := he
      have hk' : ∃ k', 0 < k' ∧ k' ≤ c.length ∧ c.getVert k = c.getVert k' ∧ (k' = k ∨ k = 0 ∧ k' = c.length) := by
        rcases Nat.eq_zero_or_pos k with rfl | h
        · exact ⟨c.length, by omega, le_rfl, h0, .inr ⟨rfl, rfl⟩⟩
        · exact ⟨k, h, hk.le, rfl, .inl rfl⟩
      obtain ⟨k', k1, k2, k3, k4⟩ := hk'
      rw [k3, Sym2.eq_iff] at he
      rcases he with ⟨e1, e2⟩ | ⟨e1, e2⟩
      · have := hne _ _ k1 k2 hi (by omega) e1
        have := hne _ _ (by omega) hk (by omega) hj e2
        omega
      · have := hne _ _ k1 k2 (by omega) hj e1
        have := hne _ _ (by omega) hk hi (by omega) e2
        omega
    by_cases hadj : G.Adj (c.getVert 2) (c.getVert c.length)
    · exact ⟨_, c.getVert_mem_support _, _, c.getVert_mem_support _, hadj,
        notedge 2 c.length (by omega) (by omega) le_rfl (by omega)⟩
    set a := c.getVert 2 with ha
    set b := c.getVert c.length with hb
    have hab : a ≠ b := fun h => by have := hne 2 c.length (by omega) (by omega) (by omega) le_rfl h; omega
    -- a minimal separator of the two vertices
    let P : Set V → Prop := fun S => a ∉ S ∧ b ∉ S ∧ ∀ p : G.Walk a b, ∃ v ∈ p.support, v ∈ S
    have hP0 : P {a, b}ᶜ := by
      refine ⟨by simp, by simp, fun p => ?_⟩
      by_contra hcon
      push Not at hcon
      have hmem : ∀ v ∈ p.support, v = a ∨ v = b := fun v hv => by
        have := hcon v hv; rw [Set.mem_compl_iff, not_not] at this; exact this
      clear_value a b
      rcases p with _ | ⟨h1, p⟩
      · exact hab rfl
      · rename_i w
        have hw : w = a ∨ w = b := hmem w (by simp)
        rcases hw with rfl | rfl
        · exact G.irrefl h1
        · exact hadj h1
    obtain ⟨S, -, hS⟩ := (Set.toFinite {S | P S}).exists_le_minimal hP0
    obtain ⟨haS, hbS, hsep⟩ := hS.1
    have hcl := h a b S ⟨haS, hbS, hsep, fun T hT => by
      by_contra hcon
      push Not at hcon
      exact hT.2 (hS.2 ⟨fun h => haS (hT.1 h), fun h => hbS (hT.1 h), hcon⟩ hT.1)⟩
    -- it meets both arcs
    obtain ⟨v, hv, hvS⟩ := hsep ((c.take 2).reverse.append ((Walk.nil : G.Walk u u).copy rfl (by simp [hb])))
    obtain ⟨w, hw, hwS⟩ := hsep ((c.drop 2).copy rfl (by simp [hb]))
    have hv1 : v = c.getVert 1 := by
      have : v ∈ (c.take 2).support := by
        simp only [Walk.mem_support_append_iff, Walk.support_reverse, List.mem_reverse, Walk.support_copy, Walk.support_nil,
          List.mem_singleton] at hv
        rcases hv with hv | rfl
        · exact hv
        · exact Walk.start_mem_support _
      rw [Walk.mem_support_iff_exists_getVert] at this
      obtain ⟨i, rfl, hi⟩ := this
      rw [Walk.take_length] at hi
      rw [Walk.take_getVert] at hvS ⊢
      rcases (show i = 0 ∨ i = 1 ∨ i = 2 by omega) with rfl | rfl | rfl
      · exact absurd hvS (by simpa [hb] using hbS)
      · rfl
      · exact absurd hvS haS
    obtain ⟨j, hj, hj', rfl⟩ : ∃ j, 2 < j ∧ j < c.length ∧ w = c.getVert j := by
      rw [Walk.support_copy, Walk.mem_support_iff_exists_getVert] at hw
      obtain ⟨i, rfl, hi⟩ := hw
      rw [Walk.drop_length] at hi
      rw [Walk.drop_getVert] at hwS ⊢
      refine ⟨2 + i, ?_, ?_, rfl⟩
      · rcases Nat.eq_zero_or_pos i with rfl | h
        · exact absurd hwS haS
        · omega
      · rcases (show 2 + i ≤ c.length by omega).lt_or_eq with h | h
        · exact h
        · rw [h] at hwS; exact absurd hwS hbS
    subst hv1
    refine ⟨_, c.getVert_mem_support 1, _, c.getVert_mem_support j, hcl hvS hwS fun h => ?_,
      notedge 1 j (by omega) (by omega) hj'.le (by omega)⟩
    have := hne 1 j (by omega) (by omega) (by omega) hj'.le h
    omega

/-- Q1322892, **Dirac's theorem on chordal graphs**, second part: a finite chordal graph that is not complete has two
nonadjacent simplicial vertices (vertices whose neighbours are pairwise adjacent). -/
theorem exists_simplicial [Finite V] (hG : IsChordal G) (hc : G ≠ ⊤) :
    ∃ u v, u ≠ v ∧ ¬ G.Adj u v ∧ G.IsClique (G.neighborSet u) ∧ G.IsClique (G.neighborSet v) := by
  rcases simplicial_step hG _ Set.univ rfl with h | ⟨u, v, h1, h2, h3, h4⟩
  · exact absurd (isClique_univ.1 h) hc
  · exact ⟨u, v, h1, h2, by simpa using h3.2, by simpa using h4.2⟩

end Thousand.Chordal
