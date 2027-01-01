import Mathlib.GroupTheory.Perm.Cycle.Basic
import Mathlib.Data.Fintype.Perm
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic

/-! # The BEST theorem

A finite directed multigraph is given by the set `E` of edges and the maps `s, t : E → V` to the start and the end of an
edge. -/

namespace Thousand.BEST

open Finset

variable {V E : Type*} [Fintype V] [DecidableEq V] [Fintype E] [DecidableEq E]

/-- The number of edges that leave `v`. -/
def deg (s : E → V) (v : V) : ℕ := #{e | s e = v}

/-- An Eulerian circuit, up to the choice of the first edge: the cyclic permutation `π` of all the edges that sends each
edge to the next one. -/
def IsCircuit (s t : E → V) (π : Equiv.Perm E) : Prop := π.IsCycleOn Set.univ ∧ ∀ e, t e = s (π e)

/-- An arborescence (spanning tree directed towards `w`): no edge of `T` leaves `w`, exactly one edge of `T` leaves every
other vertex, and from every vertex one comes to `w` along edges of `T`. -/
def IsArborescence (s t : E → V) (w : V) (T : Finset E) : Prop :=
  (∀ e ∈ T, s e ≠ w) ∧ (∀ v ≠ w, ∃! e, e ∈ T ∧ s e = v) ∧
    ∀ v, Relation.ReflTransGen (fun a b => ∃ e ∈ T, s e = a ∧ t e = b) v w

/-! ### Orders of the edges at every vertex -/

/-- For each vertex an order of the edges that leave it. -/
abbrev Orders (s : E → V) : Type _ := ∀ v, {e // s e = v} ≃ Fin (deg s v)

variable {s t : E → V}

/-- The place of an edge in the order. -/
def rank (k : Orders s) (e : E) : ℕ := k (s e) ⟨e, rfl⟩

theorem rank_eq (k : Orders s) {v : V} (e : {e // s e = v}) : rank k e = k v e := by
  obtain ⟨e, rfl⟩ := e; rfl

theorem rank_lt (k : Orders s) (e : E) : rank k e < deg s (s e) := (k (s e) ⟨e, rfl⟩).2

theorem rank_inj (k : Orders s) {e f : E} (h : s e = s f) (hr : rank k e = rank k f) : e = f := by
  have h1 := rank_eq k (⟨e, h⟩ : {e // s e = s f})
  have h2 := rank_eq k (⟨f, rfl⟩ : {e // s e = s f})
  exact congrArg Subtype.val ((k (s f)).injective (Fin.ext (h1.symm.trans (hr.trans h2))))

theorem exists_rank (k : Orders s) {v : V} {i : ℕ} (hi : i < deg s v) : ∃ e, s e = v ∧ rank k e = i := by
  refine ⟨(k v).symm ⟨i, hi⟩, ((k v).symm ⟨i, hi⟩).2, ?_⟩
  rw [rank_eq, Equiv.apply_symm_apply]

theorem orders_ext {k k' : Orders s} (h : ∀ e, rank k e = rank k' e) : k = k' := by
  funext v; ext e
  rw [← rank_eq, ← rank_eq, h]

theorem exists_orders (r : E → ℕ) (h1 : ∀ e, r e < deg s (s e)) (h2 : ∀ e f, s e = s f → r e = r f → e = f) :
    ∃ k : Orders s, ∀ e, rank k e = r e := by
  have hb : ∀ v, Function.Bijective fun e : {e // s e = v} => (⟨r e, by have := h1 e; rwa [e.2] at this⟩ : Fin (deg s v)) := by
    intro v
    rw [Fintype.bijective_iff_injective_and_card]
    refine ⟨fun e f h => Subtype.ext (h2 e f (e.2.trans f.2.symm) (congrArg Fin.val h)), ?_⟩
    rw [Fintype.card_subtype, Fintype.card_fin]; rfl
  exact ⟨fun v => Equiv.ofBijective _ (hb v), fun e => rfl⟩

/-! ### Trails that follow the orders -/

/-- `x 0, …, x (n-1)` is a trail from `w` that leaves each vertex along the first edge that has not been used. -/
structure Follows (t : E → V) (w : V) (k : Orders s) (n : ℕ) (x : ℕ → E) : Prop where
  start : 0 < n → s (x 0) = w
  next : ∀ i, i + 1 < n → t (x i) = s (x (i + 1))
  rank : ∀ i < n, rank k (x i) = #{j ∈ range i | s (x j) = s (x i)}

variable {w : V} {k : Orders s} {n : ℕ} {x y : ℕ → E}

theorem count_lt {i j : ℕ} (hij : i < j) (h : s (x i) = s (x j)) :
    #{l ∈ range i | s (x l) = s (x i)} < #{l ∈ range j | s (x l) = s (x j)} := by
  refine card_lt_card ⟨fun l hl => ?_, fun hsub => ?_⟩
  · rw [mem_filter, mem_range] at hl ⊢; exact ⟨hl.1.trans hij, hl.2.trans h⟩
  · have := hsub (mem_filter.2 ⟨mem_range.2 hij, h⟩)
    rw [mem_filter, mem_range] at this; exact lt_irrefl _ this.1

theorem Follows.inj (h : Follows t w k n x) {i j : ℕ} (hi : i < n) (hj : j < n) (e : x i = x j) : i = j := by
  rcases lt_trichotomy i j with hij | hij | hij
  · have := count_lt (s := s) (x := x) hij (by rw [e]); rw [← h.rank i hi, ← h.rank j hj, e] at this; exact absurd this (lt_irrefl _)
  · exact hij
  · have := count_lt (s := s) (x := x) hij (by rw [e]); rw [← h.rank i hi, ← h.rank j hj, e] at this; exact absurd this (lt_irrefl _)

theorem Follows.unique (h : Follows t w k n x) (h' : Follows t w k n y) : ∀ i < n, x i = y i := by
  intro i
  induction i using Nat.strong_induction_on with
  | _ i ih =>
    intro hi
    have hs : s (x i) = s (y i) := by
      rcases i with _ | i
      · rw [h.start hi, h'.start hi]
      · rw [← h.next i hi, ← h'.next i hi, ih i (by omega) (by omega)]
    refine rank_inj k hs ?_
    rw [h.rank i hi, h'.rank i hi, hs]
    congr 1
    refine filter_congr fun j hj => ?_
    rw [mem_range] at hj
    rw [ih j hj (by omega)]

/-- The vertex that is reached. -/
def cur (t : E → V) (w : V) (n : ℕ) (x : ℕ → E) : V := if n = 0 then w else t (x (n - 1))

theorem Follows.balance (h : Follows t w k n x) (u : V) :
    #{j ∈ range n | s (x j) = u} + (if cur t w n x = u then 1 else 0) =
      #{j ∈ range n | t (x j) = u} + if w = u then 1 else 0 := by
  have key : ∀ m ≤ n, #{j ∈ range m | s (x j) = u} + (if cur t w m x = u then 1 else 0) =
      #{j ∈ range m | t (x j) = u} + if w = u then 1 else 0 := by
    intro m
    induction m with
    | zero => intro _; simp [cur]
    | succ m ih =>
      intro hm
      have ih := ih (by omega)
      have hc : cur t w m x = s (x m) := by
        unfold cur
        rcases m with _ | m
        · rw [if_pos rfl]; exact (h.start (by omega)).symm
        · rw [if_neg (by omega)]; exact h.next m (by omega)
      have hc' : cur t w (m + 1) x = t (x m) := by simp [cur]
      have hcount : ∀ q : E → V, #{j ∈ range (m + 1) | q (x j) = u} =
          #{j ∈ range m | q (x j) = u} + if q (x m) = u then 1 else 0 := by
        intro q; rw [range_add_one, filter_insert]
        split_ifs with hq
        · rw [card_insert_of_notMem (by simp)]
        · rfl
      rw [hcount, hcount, hc']; rw [hc] at ih; omega
  exact key n le_rfl

theorem Follows.image_card (h : Follows t w k n x) (q : E → V) (u : V) :
    #{j ∈ range n | q (x j) = u} = #(({j ∈ range n | q (x j) = u} : Finset ℕ).image x) := by
  rw [card_image_of_injOn]
  intro i hi j hj e
  exact h.inj (mem_range.1 (mem_filter.1 hi).1) (mem_range.1 (mem_filter.1 hj).1) e

theorem Follows.count_le (h : Follows t w k n x) (q : E → V) (u : V) : #{j ∈ range n | q (x j) = u} ≤ #{e | q e = u} := by
  rw [h.image_card]
  refine card_le_card fun e he => ?_
  obtain ⟨j, hj, rfl⟩ := mem_image.1 he
  exact mem_filter.2 ⟨mem_univ _, (mem_filter.1 hj).2⟩

theorem Follows.used (h : Follows t w k n x) (q : E → V) {e : E} (hc : #{j ∈ range n | q (x j) = q e} = #{f | q f = q e}) :
    ∃ j < n, x j = e := by
  have := eq_of_subset_of_card_le (s := ({j ∈ range n | q (x j) = q e} : Finset ℕ).image x) (t := {f | q f = q e})
    (fun f hf => by
      obtain ⟨j, hj, rfl⟩ := mem_image.1 hf
      exact mem_filter.2 ⟨mem_univ _, (mem_filter.1 hj).2⟩) (by rw [← h.image_card, hc])
  have he : e ∈ ({j ∈ range n | q (x j) = q e} : Finset ℕ).image x := by rw [this]; simp
  obtain ⟨j, hj, rfl⟩ := mem_image.1 he
  exact ⟨j, mem_range.1 (mem_filter.1 hj).1, rfl⟩

theorem Follows.le_card (h : Follows t w k n x) : n ≤ Fintype.card E := by
  have := card_le_card_of_injOn (s := range n) (t := (univ : Finset E)) x (fun _ _ => mem_univ _) fun i hi j hj e =>
    h.inj (by simpa using hi) (by simpa using hj) e
  simpa using this

/-- The last edges of the orders at the vertices other than `w`. -/
def last (w : V) (k : Orders s) : Finset E := {e | s e ≠ w ∧ rank k e + 1 = deg s (s e)}

/-- If the last edges form an arborescence then there is a closed trail through all edges that follows the orders. -/
theorem exists_follows (e₁ : E) (hdeg : ∀ v, #{e | t e = v} = deg s v) (hT : IsArborescence s t w (last w k)) :
    ∃ x, Follows t w k (Fintype.card E) x ∧ cur t w (Fintype.card E) x = w := by
  classical
  let P : ℕ → Prop := fun n => ∃ x, Follows t w k n x
  have hP0 : P 0 := ⟨fun _ => e₁, ⟨fun h => absurd h (lt_irrefl _), fun i hi => absurd hi (by omega), fun i hi => absurd hi (by omega)⟩⟩
  obtain ⟨n, ⟨x, hx⟩, hmax⟩ : ∃ n, P n ∧ ∀ m, P m → m ≤ n :=
    ⟨_, Nat.findGreatest_spec (P := P) (Nat.zero_le (Fintype.card E)) hP0, fun m hm => Nat.le_findGreatest hm.choose_spec.le_card hm⟩
  -- the trail cannot be continued
  have hstuck : #{j ∈ range n | s (x j) = cur t w n x} = deg s (cur t w n x) := by
    refine le_antisymm (hx.count_le s _) ?_
    by_contra hlt
    obtain ⟨e, he, hr⟩ := exists_rank k (not_le.1 hlt)
    have hy : ∀ j < n, Function.update x n e j = x j := fun j hj => Function.update_of_ne hj.ne _ _
    have hyn : Function.update x n e n = e := Function.update_self _ _ _
    have : P (n + 1) := by
      refine ⟨Function.update x n e, ⟨fun _ => ?_, fun i hi => ?_, fun i hi => ?_⟩⟩
      · rcases Nat.eq_zero_or_pos n with rfl | h0
        · rw [hyn, he]; simp [cur]
        · rw [hy 0 h0, hx.start h0]
      · rw [hy i (by omega)]
        rcases (show i + 1 < n ∨ i + 1 = n by omega) with h | h
        · rw [hy _ h]; exact hx.next i h
        · subst h; rw [hyn, he]; simp [cur]
      · rcases (show i < n ∨ i = n by omega) with h | rfl
        · rw [hy i h, hx.rank i h]
          congr 1; refine filter_congr fun j hj => ?_
          rw [hy j ((mem_range.1 hj).trans h)]
        · rw [hyn, hr, he]
          congr 1; refine filter_congr fun j hj => ?_
          rw [hy j (mem_range.1 hj)]
    have := hmax _ this; omega
  have hbal := hx.balance
  have hcw : cur t w n x = w := by
    by_contra hne
    have h1 := hbal (cur t w n x)
    have h2 := hx.count_le t (cur t w n x)
    rw [if_pos rfl, if_neg (Ne.symm hne), hstuck] at h1
    rw [hdeg] at h2; omega
  have hin : ∀ u, #{j ∈ range n | t (x j) = u} = deg s u := by
    intro u
    have := hT.2.2 u
    induction this using Relation.ReflTransGen.head_induction_on with
    | refl =>
      have h1 := hbal w
      rw [hcw] at h1 hstuck; rw [hstuck] at h1; omega
    | head h _ ih =>
      obtain ⟨e, he, rfl, rfl⟩ := h
      obtain ⟨j, hj, hje⟩ := hx.used t (e := e) (by rw [ih, hdeg])
      obtain ⟨h1, h2⟩ := (mem_filter.1 he).2
      have h3 := hx.rank j hj
      rw [hje] at h3
      have h4 : #{l ∈ range j | s (x l) = s e} < #{l ∈ range n | s (x l) = s e} := by
        refine card_lt_card ⟨fun l hl => ?_, fun hsub => ?_⟩
        · rw [mem_filter, mem_range] at hl ⊢; exact ⟨hl.1.trans hj, hl.2⟩
        · have := hsub (mem_filter.2 ⟨mem_range.2 hj, by rw [hje]⟩)
          rw [mem_filter, mem_range] at this; exact lt_irrefl _ this.1
      have h5 := hx.count_le s (s e)
      change _ ≤ deg s (s e) at h5
      have h6 := hbal (s e)
      rw [hcw, if_neg h1.symm] at h6
      omega
  have hn : n = Fintype.card E := by
    refine le_antisymm hx.le_card ?_
    have h1 : ∀ e, ∃ j < n, x j = e := fun e => hx.used t (by rw [hin, hdeg])
    have : (univ : Finset E) ⊆ (range n).image x := fun e _ => by
      obtain ⟨j, hj, rfl⟩ := h1 e; exact mem_image_of_mem _ (mem_range.2 hj)
    simpa using (card_le_card this).trans card_image_le
  subst hn
  exact ⟨x, hx, hcw⟩

/-- The last edges of a closed trail through all edges form an arborescence. -/
theorem isArborescence_last (hpos : ∀ v, 0 < deg s v) (hx : Follows t w k (Fintype.card E) x)
    (hc : cur t w (Fintype.card E) x = w) : IsArborescence s t w (last w k) := by
  have hsurj : ∀ e, ∃ j < Fintype.card E, x j = e := by
    intro e
    have h1 : (range (Fintype.card E)).image x = univ := by
      refine eq_univ_of_card _ ?_
      rw [card_image_of_injOn, card_range]
      exact fun i hi j hj e => hx.inj (by simpa using hi) (by simpa using hj) e
    obtain ⟨j, hj, h⟩ := mem_image.1 (h1 ▸ mem_univ e)
    exact ⟨j, mem_range.1 hj, h⟩
  refine ⟨fun e he => (mem_filter.1 he).2.1, fun v hv => ?_, ?_⟩
  · obtain ⟨e, he, hr⟩ := exists_rank k (show deg s v - 1 < deg s v from Nat.sub_lt (hpos v) one_pos)
    have hp := hpos v
    refine ⟨e, ⟨mem_filter.2 ⟨mem_univ _, by rw [he]; exact hv, by rw [hr, he]; omega⟩, he⟩, ?_⟩
    rintro f ⟨hf, hfv⟩
    have := (mem_filter.1 hf).2.2
    rw [hfv] at this
    exact rank_inj k (hfv.trans he.symm) (by omega)
  · have key : ∀ m i, i < Fintype.card E → Fintype.card E - i ≤ m →
        Relation.ReflTransGen (fun a b => ∃ e ∈ last w k, s e = a ∧ t e = b) (s (x i)) w := by
      intro m
      induction m with
      | zero => intro i hi h; omega
      | succ m ih =>
        intro i hi hm
        by_cases hw : s (x i) = w
        · rw [hw]
        have hp := hpos (s (x i))
        obtain ⟨e, he, hr⟩ := exists_rank k (show deg s (s (x i)) - 1 < deg s (s (x i)) from Nat.sub_lt hp one_pos)
        obtain ⟨j, hj, rfl⟩ := hsurj e
        have hij : i ≤ j := by
          by_contra hji
          have h1 := count_lt (s := s) (not_le.1 hji) he
          rw [← hx.rank i hi, ← hx.rank j hj] at h1
          have := rank_lt k (x i); omega
        refine .head ⟨x j, mem_filter.2 ⟨mem_univ _, by rw [he]; exact hw, by rw [hr, he]; omega⟩, he, rfl⟩ ?_
        rcases (show j + 1 < Fintype.card E ∨ j + 1 = Fintype.card E by omega) with h | h
        · rw [hx.next j h]; exact ih _ h (by omega)
        · have : t (x j) = w := by
            rw [cur, if_neg (by omega), ← h, Nat.add_sub_cancel] at hc; exact hc
          rw [this]
    intro v
    obtain ⟨e, he⟩ := card_pos.1 (hpos v)
    obtain ⟨j, hj, rfl⟩ := hsurj e
    rw [← (mem_filter.1 he).2]
    exact key _ j hj le_rfl

/-! ### Circuits and orders -/

theorem circuit_follows {π : Equiv.Perm E} (hπ : IsCircuit s t π) (e₀ : E) :
    ∃ k : Orders s, Follows t (s e₀) k (Fintype.card E) (fun i => (π ^ i) e₀) ∧
      cur t (s e₀) (Fintype.card E) (fun i => (π ^ i) e₀) = s e₀ ∧ rank k e₀ = 0 := by
  classical
  have hcyc : π.IsCycleOn ((univ : Finset E) : Set E) := by rw [coe_univ]; exact hπ.1
  have hex : ∀ e, ∃ i, i < Fintype.card E ∧ (π ^ i) e₀ = e := fun e => by
    obtain ⟨i, hi, h⟩ := hcyc.exists_pow_eq (mem_univ e₀) (mem_univ e); exact ⟨i, by simpa using hi, h⟩
  have hinj : ∀ i < Fintype.card E, ∀ j < Fintype.card E, (π ^ i) e₀ = (π ^ j) e₀ → i = j := by
    have : Set.InjOn (fun i => (π ^ i) e₀) (range (Fintype.card E)) := by
      refine injOn_of_card_image_eq ?_
      rw [card_range, ← card_univ]; congr 1
      ext e; simp only [mem_image, mem_range, mem_univ, iff_true]; exact hex e
    exact fun i hi j hj h => this (by simpa using hi) (by simpa using hj) h
  choose p hp1 hp2 using hex
  have hp : ∀ i < Fintype.card E, p ((π ^ i) e₀) = i := fun i hi => hinj _ (hp1 _) _ hi (hp2 _)
  have hlt : ∀ e f, s e = s f → p e < p f →
      #{j ∈ range (p e) | s ((π ^ j) e₀) = s e} < #{j ∈ range (p f) | s ((π ^ j) e₀) = s f} := by
    intro e f h h'
    have := count_lt (s := s) (x := fun i => (π ^ i) e₀) h' (by simpa only [hp2] using h)
    simpa only [hp2] using this
  obtain ⟨k, hk⟩ := exists_orders (s := s) (fun e => #{j ∈ range (p e) | s ((π ^ j) e₀) = s e}) (fun e => by
      refine lt_of_lt_of_le ?_ (?_ : #({j ∈ range (Fintype.card E) | s ((π ^ j) e₀) = s e}) ≤ _)
      · refine card_lt_card ⟨fun l hl => ?_, fun hsub => ?_⟩
        · rw [mem_filter, mem_range] at hl ⊢; exact ⟨hl.1.trans (hp1 e), hl.2⟩
        · have := hsub (mem_filter.2 ⟨mem_range.2 (hp1 e), by rw [hp2]⟩)
          rw [mem_filter, mem_range] at this; exact lt_irrefl _ this.1
      · refine card_le_card_of_injOn (fun j => (π ^ j) e₀) (fun j hj => ?_) fun i hi j hj h => ?_
        · simpa using (mem_filter.1 hj).2
        · exact hinj i (mem_range.1 (mem_filter.1 hi).1) j (mem_range.1 (mem_filter.1 hj).1) h) (fun e f h hr => by
      rcases lt_trichotomy (p e) (p f) with h' | h' | h'
      · exact absurd hr (hlt e f h h').ne
      · rw [← hp2 e, h', hp2]
      · exact absurd hr (hlt f e h.symm h').ne')
  have hpos : 0 < Fintype.card E := Fintype.card_pos_iff.2 ⟨e₀⟩
  have hstep : ∀ i, t ((π ^ i) e₀) = s ((π ^ (i + 1)) e₀) := fun i => by rw [hπ.2, pow_succ', Equiv.Perm.mul_apply]
  refine ⟨k, ⟨fun _ => rfl, fun i _ => hstep i, fun i hi => by rw [hk, hp i hi]⟩, ?_, ?_⟩
  · have h1 : (π ^ Fintype.card E) e₀ = e₀ := by
      have := (hcyc.pow_apply_eq (mem_univ e₀) (n := Fintype.card E)).2 (by rw [card_univ]); exact this
    rw [cur, if_neg hpos.ne']
    rw [hstep, Nat.sub_add_cancel hpos, h1]
  · rw [hk]
    have := hp 0 hpos
    rw [pow_zero, Equiv.Perm.one_apply] at this
    rw [this]; simp

theorem exists_circuit {e₀ : E} (hx : Follows t (s e₀) k (Fintype.card E) x)
    (hc : cur t (s e₀) (Fintype.card E) x = s e₀) (h0 : rank k e₀ = 0) :
    ∃ π, IsCircuit s t π ∧ ∀ i < Fintype.card E, (π ^ i) e₀ = x i := by
  obtain ⟨m, hm⟩ : ∃ m, Fintype.card E = m + 1 := ⟨Fintype.card E - 1, by
    have : 0 < Fintype.card E := Fintype.card_pos_iff.2 ⟨e₀⟩; omega⟩
  rw [hm] at hx hc ⊢
  have hb : Function.Bijective fun i : Fin (m + 1) => x i := by
    rw [Fintype.bijective_iff_injective_and_card]
    exact ⟨fun i j h => Fin.ext (hx.inj i.2 j.2 h), by simp [hm]⟩
  let g := Equiv.ofBijective _ hb
  let π : Equiv.Perm E := (g.symm.trans (finRotate (m + 1))).trans g
  have hπ : ∀ i : Fin (m + 1), π (g i) = g (i + 1) := fun i => by simp [π]
  have hx0 : x 0 = e₀ := rank_inj k (hx.start (by omega)) (by rw [hx.rank 0 (by omega), h0]; simp)
  have hpow : ∀ i < m + 1, (π ^ i) e₀ = x i := by
    intro i
    induction i with
    | zero => intro _; rw [hx0]; rfl
    | succ i ih =>
      intro hi
      rw [pow_succ', Equiv.Perm.mul_apply, ih (by omega)]
      have := hπ ⟨i, by omega⟩
      have e : (⟨i, by omega⟩ + 1 : Fin (m + 1)) = ⟨i + 1, hi⟩ := by ext; simp [Fin.add_def, Nat.mod_eq_of_lt hi]
      rw [e] at this; exact this
  refine ⟨π, ⟨⟨by simpa using π.bijective, fun a _ b _ => ?_⟩, fun e => ?_⟩, hpow⟩
  · have : ∀ e, Equiv.Perm.SameCycle π e₀ e := fun e => by
      obtain ⟨i, rfl⟩ := g.surjective e
      exact ⟨i.val, by rw [zpow_natCast]; exact hpow i i.2⟩
    exact (this a).symm.trans (this b)
  · obtain ⟨i, rfl⟩ := g.surjective e
    rw [hπ]
    rcases (show i.val + 1 < m + 1 ∨ i.val = m by omega) with h | h
    · have e : (i + 1 : Fin (m + 1)) = ⟨i.val + 1, h⟩ := by ext; simp [Fin.add_def, Nat.mod_eq_of_lt h]
      rw [e]; exact hx.next i h
    · have e : (i + 1 : Fin (m + 1)) = 0 := by ext; simp [Fin.add_def, h]
      rw [e]
      change t (x i) = s (x 0)
      rw [hx0, h]; simpa [cur] using hc

/-! ### Counting -/

theorem card_equiv_fixed {α β : Type*} [Fintype α] [Fintype β] [DecidableEq α] [DecidableEq β]
    (h : Fintype.card α = Fintype.card β) (a : α) (b : β) : #{f : α ≃ β | f a = b} = (Fintype.card β - 1).factorial := by
  have h1 : ∀ c, #{f : α ≃ β | f a = c} = #{f : α ≃ β | f a = b} := by
    intro c
    refine card_bij' (fun f _ => f.trans (Equiv.swap c b)) (fun f _ => f.trans (Equiv.swap c b)) ?_ ?_ ?_ ?_
    · intro f hf; simp only [mem_filter, mem_univ, true_and] at hf ⊢; simp [hf]
    · intro f hf; simp only [mem_filter, mem_univ, true_and] at hf ⊢; simp [hf]
    · intro f _; ext; simp
    · intro f _; ext; simp
  have h2 : Fintype.card (α ≃ β) = Fintype.card β * #{f : α ≃ β | f a = b} := by
    rw [← card_univ (α := α ≃ β), card_eq_sum_card_fiberwise (f := fun f : α ≃ β => f a) (t := univ) fun _ _ => mem_univ _,
      sum_congr rfl fun c _ => h1 c, sum_const, card_univ, smul_eq_mul]
  have h3 : 0 < Fintype.card β := Fintype.card_pos_iff.2 ⟨b⟩
  rw [Fintype.card_equiv (Fintype.equivOfCardEq h), h, ← Nat.mul_factorial_pred h3.ne'] at h2
  exact (Nat.eq_of_mul_eq_mul_left h3 h2).symm

open Classical in
theorem card_orders (hpos : ∀ v, 0 < deg s v) (e₀ : E) {T : Finset E} (hT : IsArborescence s t (s e₀) T) :
    #{k : Orders s | rank k e₀ = 0 ∧ last (s e₀) k = T} = ∏ v, (deg s v - 1).factorial := by
  have : Nonempty E := ⟨e₀⟩
  choose! τ hτ hτ' using hT.2.1
  have hs : ∀ v, ∃ p : {e // s e = v} × Fin (deg s v), (v = s e₀ → p.1.1 = e₀ ∧ p.2.1 = 0) ∧
      (v ≠ s e₀ → p.1.1 = τ v ∧ p.2.1 + 1 = deg s v) := by
    intro v
    have hv := hpos v
    by_cases h : v = s e₀
    · subst h; exact ⟨(⟨e₀, rfl⟩, ⟨0, hv⟩), fun _ => ⟨rfl, rfl⟩, fun h => absurd rfl h⟩
    · exact ⟨(⟨τ v, (hτ v h).2⟩, ⟨deg s v - 1, by omega⟩), fun h' => absurd h' h, fun _ => ⟨rfl, by simp only; omega⟩⟩
  choose p hp1 hp2 using hs
  have : ({k : Orders s | rank k e₀ = 0 ∧ last (s e₀) k = T} : Finset (Orders s)) =
      Fintype.piFinset fun v => {f | f (p v).1 = (p v).2} := by
    ext k
    simp only [mem_filter, mem_univ, true_and, Fintype.mem_piFinset]
    have hr : ∀ v, k v (p v).1 = (p v).2 ↔ rank k (p v).1 = (p v).2.1 := fun v => by rw [rank_eq, Fin.ext_iff]
    simp only [hr]
    constructor
    · rintro ⟨h1, h2⟩ v
      by_cases h : v = s e₀
      · rw [(hp1 v h).1, (hp1 v h).2, h1]
      · have h3 := (hτ v h)
        rw [← h2] at h3
        have h4 := (mem_filter.1 h3.1).2.2
        have h5 := (hp2 v h).2
        rw [(hp2 v h).1]; rw [h3.2] at h4; omega
    · intro H
      have h1 : rank k e₀ = 0 := by have := H (s e₀); rwa [(hp1 _ rfl).1, (hp1 _ rfl).2] at this
      have h2 : ∀ v ≠ s e₀, rank k (τ v) + 1 = deg s v := fun v h => by
        have := H v; rw [(hp2 v h).1] at this; rw [this]; exact (hp2 v h).2
      refine ⟨h1, ?_⟩
      ext e
      simp only [last, mem_filter, mem_univ, true_and]
      constructor
      · rintro ⟨h3, h4⟩
        have := h2 _ h3
        rw [rank_inj k (hτ _ h3).2.symm (show rank k e = rank k (τ (s e)) by omega)]
        exact (hτ _ h3).1
      · intro he
        have h3 := hT.1 e he
        refine ⟨h3, ?_⟩
        have := hτ' _ h3 e ⟨he, rfl⟩
        conv_lhs => rw [this]
        exact h2 _ h3
  rw [this, Fintype.card_piFinset]
  refine prod_congr rfl fun v _ => ?_
  rw [card_equiv_fixed (by rw [Fintype.card_subtype, Fintype.card_fin]; rfl), Fintype.card_fin]

open Classical in
/-- Q3527004, **BEST theorem** (de Bruijn, van Aardenne-Ehrenfest, Smith, Tutte): let a finite directed multigraph have
the same number `deg v ≥ 1` of incoming and of outgoing edges at each vertex `v`. Then for every vertex `w` the number of
Eulerian circuits (up to the choice of the first edge) is the number of spanning trees directed towards `w` times the
product of all `(deg v - 1)!`. (If the graph is not connected, both numbers are 0.) -/
theorem best (s t : E → V) (hdeg : ∀ v, #{e | t e = v} = deg s v) (hpos : ∀ v, 0 < deg s v) (w : V) :
    #{π | IsCircuit s t π} = #{T | IsArborescence s t w T} * ∏ v, (deg s v - 1).factorial := by
  obtain ⟨e₀, he₀⟩ := card_pos.1 (hpos w)
  obtain rfl : s e₀ = w := (mem_filter.1 he₀).2
  have h1 : #{k : Orders s | rank k e₀ = 0 ∧ IsArborescence s t (s e₀) (last (s e₀) k)} =
      #{T | IsArborescence s t (s e₀) T} * ∏ v, (deg s v - 1).factorial := by
    rw [card_eq_sum_card_fiberwise (f := fun k => last (s e₀) k) (t := {T | IsArborescence s t (s e₀) T})
      (fun k hk => by simpa using (mem_filter.1 hk).2.2), ← smul_eq_mul, ← sum_const]
    refine sum_congr rfl fun T hT => ?_
    have hT := (mem_filter.1 hT).2
    rw [← card_orders hpos e₀ hT, filter_filter]
    congr 1; refine filter_congr fun k _ => ?_
    constructor
    · rintro ⟨⟨h1, -⟩, h2⟩; exact ⟨h1, h2⟩
    · rintro ⟨h1, h2⟩; exact ⟨⟨h1, h2 ▸ hT⟩, h2⟩
  rw [← h1]
  have hk := fun (π : Equiv.Perm E) (hπ : IsCircuit s t π) => circuit_follows hπ e₀
  choose k k1 k2 k3 using hk
  have hN : 0 < Fintype.card E := Fintype.card_pos_iff.2 ⟨e₀⟩
  refine card_bij (fun π hπ => k π (mem_filter.1 hπ).2) (fun π hπ => ?_) (fun π hπ π' hπ' h => ?_) fun κ hκ => ?_
  · exact mem_filter.2 ⟨mem_univ _, k3 _ _, isArborescence_last hpos (k1 π (mem_filter.1 hπ).2) (k2 π (mem_filter.1 hπ).2)⟩
  · have hπ := (mem_filter.1 hπ).2
    have hπ' := (mem_filter.1 hπ').2
    have h2 := k1 π hπ
    rw [show k π hπ = k π' hπ' from h] at h2
    have h3 := h2.unique (k1 π' hπ')
    have hcyc : ∀ ρ, IsCircuit s t ρ → ρ.IsCycleOn ((univ : Finset E) : Set E) := fun ρ h => by rw [coe_univ]; exact h.1
    have h4 : ∀ ρ, IsCircuit s t ρ → (ρ ^ Fintype.card E) e₀ = e₀ := fun ρ h =>
      ((hcyc ρ h).pow_apply_eq (mem_univ e₀)).2 (by rw [card_univ])
    ext e
    obtain ⟨i, hi, rfl⟩ := (hcyc π hπ).exists_pow_eq (mem_univ e₀) (mem_univ e)
    rw [card_univ] at hi
    have h5 := h3 i hi
    rw [← Equiv.Perm.mul_apply, ← pow_succ', h5, ← Equiv.Perm.mul_apply, ← pow_succ']
    rcases (show i + 1 < Fintype.card E ∨ i + 1 = Fintype.card E by omega) with h6 | h6
    · exact h3 _ h6
    · rw [h6, h4 _ hπ, h4 _ hπ']
  · obtain ⟨-, h2, h3⟩ := mem_filter.1 hκ
    obtain ⟨x, hx, hc⟩ := exists_follows e₀ hdeg h3
    obtain ⟨π, hπ, hπx⟩ := exists_circuit hx hc h2
    refine ⟨π, mem_filter.2 ⟨mem_univ _, hπ⟩, orders_ext fun e => ?_⟩
    obtain ⟨i, hi, rfl⟩ := (show π.IsCycleOn ((univ : Finset E) : Set E) by rw [coe_univ]; exact hπ.1).exists_pow_eq
      (mem_univ e₀) (mem_univ e)
    rw [card_univ] at hi
    have h4 := (k1 π hπ).rank i hi
    rw [h4, hπx i hi, hx.rank i hi]
    congr 1; refine filter_congr fun j hj => ?_
    rw [hπx j ((mem_range.1 hj).trans hi)]

end Thousand.BEST
