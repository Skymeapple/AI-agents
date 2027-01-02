import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.DegreeSum
import Mathlib.Tactic

/-! # The Erdős–Pósa theorem

The proof follows Simonovits. Cycles are replaced by *cores*: nonempty vertex sets in which every vertex has at least two
neighbours. Every core contains a cycle, and the vertices of a cycle form a core. -/

namespace Thousand.ErdosPosa

open Finset Classical

variable {V : Type*}

/-- The neighbours of `v` in `S`. -/
noncomputable def nb (G : SimpleGraph V) (S : Finset V) (v : V) : Finset V := S.filter (G.Adj v)

theorem mem_nb {G : SimpleGraph V} {S : Finset V} {v x : V} : x ∈ nb G S v ↔ x ∈ S ∧ G.Adj v x := by simp [nb]

/-- A core: every vertex has at least two neighbours in the set. -/
def Core (G : SimpleGraph V) (T : Finset V) : Prop := T.Nonempty ∧ ∀ v ∈ T, 2 ≤ #(nb G T v)

theorem nb_mono {G H : SimpleGraph V} (h : G ≤ H) {S T : Finset V} (hS : S ⊆ T) (v : V) : nb G S v ⊆ nb H T v := fun x hx => by
  rw [mem_nb] at hx ⊢; exact ⟨hS hx.1, h hx.2⟩

theorem Core.mono {G H : SimpleGraph V} (h : G ≤ H) {T : Finset V} (hT : Core G T) : Core H T :=
  ⟨hT.1, fun v hv => (hT.2 v hv).trans (card_le_card (nb_mono h Subset.rfl v))⟩

/-- There are `k` disjoint cores in `S`. -/
def Pack (G : SimpleGraph V) (S : Finset V) (k : ℕ) : Prop :=
  ∃ F : Finset (Finset V), #F = k ∧ (∀ T ∈ F, Core G T ∧ T ⊆ S) ∧ ∀ T ∈ F, ∀ T' ∈ F, T ≠ T' → Disjoint T T'

/-- A set in which all vertices but one have two neighbours contains a core. -/
theorem exists_core (G : SimpleGraph V) (K : Finset V) (a : V) (h : ∀ x ∈ K, x ≠ a → 2 ≤ #(nb G K x))
    (hne : ∃ x ∈ K, x ≠ a) : ∃ T ⊆ K, Core G T := by
  induction hn : #K generalizing K a with
  | zero => obtain ⟨x, hx, -⟩ := hne; rw [card_eq_zero.1 hn] at hx; simp at hx
  | succ n ih =>
    by_cases ha : a ∈ K
    · by_cases h2 : 2 ≤ #(nb G K a)
      · exact ⟨K, Subset.rfl, ⟨a, ha⟩, fun v hv => by
          by_cases hva : v = a
          · rw [hva]; exact h2
          · exact h v hv hva⟩
      · -- remove `a`; only its neighbour can become deficient
        obtain ⟨x, hx, hxa⟩ := hne
        have hcard : #(K.erase a) = n := by rw [card_erase_of_mem ha]; omega
        have key : ∀ y ∈ K, y ≠ a → ¬ G.Adj a y → 2 ≤ #(nb G (K.erase a) y) := fun y hy hya hadj => by
          have : nb G (K.erase a) y = nb G K y := by
            ext z; rw [mem_nb, mem_nb, mem_erase]
            exact ⟨fun h => ⟨h.1.2, h.2⟩, fun h => ⟨⟨fun hz => hadj (hz ▸ h.2.symm), h.1⟩, h.2⟩⟩
          rw [this]; exact h y hy hya
        rcases (nb G K a).eq_empty_or_nonempty with h0 | ⟨b, hb⟩
        · refine (fun ⟨T, h1, h2⟩ => ⟨T, h1.trans (erase_subset a K), h2⟩) (⟨K.erase a, Subset.rfl, ⟨x, mem_erase.2 ⟨hxa, hx⟩⟩, fun y hy => ?_⟩ :
            ∃ T ⊆ K.erase a, Core G T)
          refine key y (mem_of_mem_erase hy) (ne_of_mem_erase hy) fun hadj => ?_
          have : y ∈ nb G K a := mem_nb.2 ⟨mem_of_mem_erase hy, hadj⟩
          rw [h0] at this; simp at this
        · have hb' := mem_nb.1 hb
          have hba : b ≠ a := hb'.2.ne'
          have uniq : ∀ y ∈ K, G.Adj a y → y = b := fun y hy hadj => by
            have h1 : #(nb G K a) ≤ 1 := by omega
            exact card_le_one.1 h1 y (mem_nb.2 ⟨hy, hadj⟩) b hb
          obtain ⟨T, h1, h3⟩ := ih (K.erase a) b (fun y hy hyb => key y (mem_of_mem_erase hy) (ne_of_mem_erase hy)
            fun hadj => hyb (uniq y (mem_of_mem_erase hy) hadj)) (by
              have h4 := h b hb'.1 hba
              obtain ⟨c, hc, hca⟩ := exists_mem_ne (by omega : 1 < #(nb G K b)) a
              obtain ⟨c1, c2⟩ := mem_nb.1 hc
              exact ⟨c, mem_erase.2 ⟨hca, c1⟩, c2.ne'⟩) hcard
          exact ⟨T, h1.trans (erase_subset a K), h3⟩
    · obtain ⟨x, hx, -⟩ := hne
      exact ⟨K, Subset.rfl, ⟨x, hx⟩, fun v hv => h v hv fun hva => ha (hva ▸ hv)⟩

/-! ### Graphs of maximal degree three -/

/-- The vertices of degree three. -/
noncomputable def br (G : SimpleGraph V) (S T : Finset V) : Finset V := T.filter fun v => 3 ≤ #(nb G S v)

theorem exists_nxt (G : SimpleGraph V) (S : Finset V) (h2 : ∀ v ∈ S, 2 ≤ #(nb G S v)) (x y : V) : ∃ f : Bool → V,
    y ∈ S → (∀ b, f b ∈ nb G S y ∧ f b ≠ x) ∧ (3 ≤ #(nb G S y) → f true ≠ f false) := by
  by_cases hy : y ∈ S
  · have h := h2 y hy
    have h1 := pred_card_le_card_erase (s := nb G S y) (a := x)
    by_cases h3 : 3 ≤ #(nb G S y)
    · obtain ⟨p, hp, q, hq, hpq⟩ := one_lt_card.1 (by omega : 1 < #((nb G S y).erase x))
      refine ⟨fun b => if b then p else q, fun _ => ⟨fun b => ?_, fun _ => by simpa using hpq⟩⟩
      cases b
      · exact ⟨mem_of_mem_erase hq, ne_of_mem_erase hq⟩
      · exact ⟨mem_of_mem_erase hp, ne_of_mem_erase hp⟩
    · obtain ⟨p, hp⟩ := card_pos.1 (by omega : 0 < #((nb G S y).erase x))
      exact ⟨fun _ => p, fun _ => ⟨fun _ => ⟨mem_of_mem_erase hp, ne_of_mem_erase hp⟩, fun h => absurd h h3⟩⟩
  · exact ⟨fun _ => x, fun h => absurd h hy⟩

/-- In a graph with the degrees 2 and 3 there is a core with few vertices of degree 3. -/
theorem short_core (G : SimpleGraph V) (S : Finset V) (hS : S.Nonempty) (h2 : ∀ v ∈ S, 2 ≤ #(nb G S v)) (d : ℕ)
    (hN : #(br G S S) < 2 ^ d) : ∃ T ⊆ S, Core G T ∧ #(br G S T) ≤ 2 * d + 2 := by
  by_contra hno
  push Not at hno
  have hno : ∀ K ⊆ S, #(br G S K) ≤ 2 * d + 2 → ∀ a, (∀ x ∈ K, x ≠ a → 2 ≤ #(nb G K x)) → (∃ x ∈ K, x ≠ a) → False := by
    intro K hK hc a h hne
    obtain ⟨T, hT, hT'⟩ := exists_core G K a h hne
    have := hno T (hT.trans hK) hT'
    have h3 : #(br G S T) ≤ #(br G S K) := card_le_card (filter_subset_filter _ hT)
    omega
  choose f hf using exists_nxt G S h2
  obtain ⟨r, hr⟩ := hS
  -- the walk given by the choices `b`: previous vertex, current vertex, number of vertices of degree 3 before the current one
  let st : (ℕ → Bool) → ℕ → V × V × ℕ := fun b i => Nat.rec (r, r, 0)
    (fun _ s => (s.2.1, f s.1 s.2.1 (b s.2.2), if 3 ≤ #(nb G S s.2.1) then s.2.2 + 1 else s.2.2)) i
  let v : (ℕ → Bool) → ℕ → V := fun b i => (st b i).2.1
  let J : (ℕ → Bool) → ℕ → ℕ := fun b i => (st b i).2.2
  have st_succ : ∀ b i, st b (i + 1) = (v b i, f (st b i).1 (v b i) (b (J b i)), if 3 ≤ #(nb G S (v b i)) then J b i + 1 else J b i) :=
    fun b i => rfl
  have hvS : ∀ b i, v b i ∈ S := by
    intro b i
    induction i with
    | zero => exact hr
    | succ i ih => exact (mem_nb.1 ((hf (st b i).1 (v b i) ih).1 (b (J b i))).1).1
  have hadj : ∀ b i, G.Adj (v b i) (v b (i + 1)) := fun b i =>
    (mem_nb.1 ((hf (st b i).1 (v b i) (hvS b i)).1 (b (J b i))).1).2
  have hnb : ∀ b i, v b (i + 2) ≠ v b i := fun b i => ((hf (st b (i + 1)).1 (v b (i + 1)) (hvS b (i + 1))).1 (b (J b (i + 1)))).2
  have hJ : ∀ b i, J b (i + 1) = if 3 ≤ #(nb G S (v b i)) then J b i + 1 else J b i := fun b i => rfl
  have hJ0 : ∀ b, J b 0 = 0 := fun b => rfl
  have hJm : ∀ b, Monotone (J b) := fun b => monotone_nat_of_le_succ fun i => by rw [hJ]; split_ifs <;> omega
  -- the piece of the walk between two times
  let P : (ℕ → Bool) → ℕ → ℕ → Finset V := fun b i j => (Icc i j).image (v b)
  have Pm : ∀ b i j l, i ≤ l → l ≤ j → v b l ∈ P b i j := fun b i j l h1 h3 => mem_image_of_mem _ (mem_Icc.2 ⟨h1, h3⟩)
  have hPS : ∀ b i j, P b i j ⊆ S := fun b i j x hx => by
    obtain ⟨l, -, rfl⟩ := mem_image.1 hx; exact hvS b l
  have hPbr : ∀ b i j, #(br G S (P b i j)) ≤ J b (j + 1) := by
    intro b i j
    have h0 : #(br G S (P b 0 j)) ≤ J b (j + 1) := by
      induction j with
      | zero =>
        rw [hJ, hJ0]
        have : P b 0 0 = {v b 0} := by simp [P]
        rw [this, br, filter_singleton]
        split_ifs <;> simp
      | succ j ih =>
        have : P b 0 (j + 1) = insert (v b (j + 1)) (P b 0 j) := by
          simp only [P]; rw [← image_insert]; congr 1
          ext l; simp only [mem_Icc, mem_insert]; omega
        rw [hJ b (j + 1), this, br, filter_insert]
        split_ifs with h
        · refine (card_insert_le _ _).trans ?_
          exact Nat.add_le_add_right ih 1
        · exact ih
    refine (card_le_card (filter_subset_filter _ (image_subset_image ?_))).trans h0
    exact Icc_subset_Icc_left (Nat.zero_le i)
  have hPtwo : ∀ b i j l, i < l → l < j → ∀ K, P b i j ⊆ K → 2 ≤ #(nb G K (v b l)) := by
    intro b i j l h1 h3 K hK
    obtain ⟨l, rfl⟩ : ∃ l', l = l' + 1 := ⟨l - 1, by omega⟩
    have m1 : v b l ∈ nb G K (v b (l + 1)) := mem_nb.2 ⟨hK (Pm b i j l (by omega) (by omega)), (hadj b l).symm⟩
    have m2 : v b (l + 2) ∈ nb G K (v b (l + 1)) := mem_nb.2 ⟨hK (Pm b i j (l + 2) (by omega) (by omega)), hadj b (l + 1)⟩
    exact one_lt_card.2 ⟨_, m1, _, m2, (hnb b l).symm⟩
  -- the walk meets `d + 1` vertices of degree 3
  have hend : ∀ b, ∃ e, J b e = d ∧ 3 ≤ #(nb G S (v b e)) := by
    intro b
    have h1 : ∃ i, d < J b i := by
      by_contra hc
      push Not at hc
      obtain ⟨i, j, hij, hv⟩ : ∃ i j, i < j ∧ v b i = v b j := by
        obtain ⟨i, j, hne, hv⟩ := Finite.exists_ne_map_eq_of_infinite fun i : ℕ => (⟨v b i, hvS b i⟩ : S)
        have hv := congrArg Subtype.val hv
        rcases lt_or_gt_of_ne hne with h | h
        exacts [⟨i, j, h, hv⟩, ⟨j, i, h, hv.symm⟩]
      refine hno (P b i j) (hPS b i j) ((hPbr b i j).trans ((hc (j + 1)).trans (by omega))) (v b i) ?_
        ⟨v b (i + 1), Pm b i j (i + 1) (by omega) (by omega), (hadj b i).ne'⟩
      intro x hx hxi
      obtain ⟨l, hl, rfl⟩ := mem_image.1 hx
      rw [mem_Icc] at hl
      have l1 : l ≠ i := fun h => hxi (by rw [h])
      have l2 : l ≠ j := fun h => hxi (by rw [h, hv])
      exact hPtwo b i j l (by omega) (by omega) _ Subset.rfl
    have h3 := Nat.find_spec h1
    have h4 : Nat.find h1 ≠ 0 := fun h => by rw [h, hJ0] at h3; omega
    obtain ⟨e, he⟩ := Nat.exists_eq_succ_of_ne_zero h4
    have h5 := Nat.find_min h1 (m := e) (by omega)
    rw [he, Nat.succ_eq_add_one, hJ] at h3
    refine ⟨e, ?_⟩
    split_ifs at h3 with h6
    · exact ⟨by omega, h6⟩
    · omega
  choose e he1 he2 using hend
  -- different choices lead to different ends
  let B : (Fin d → Bool) → ℕ → Bool := fun β i => if h : i < d then β ⟨i, h⟩ else false
  have hinj : Function.Injective fun β => v (B β) (e (B β)) := by
    intro β β' hββ
    by_contra hne
    set b := B β with hb
    set b' := B β' with hb'
    have hv : v b (e b) = v b' (e b') := hββ
    obtain ⟨i, hi⟩ := Function.ne_iff.1 hne
    have hi : b i ≠ b' i := by simpa [hb, hb', B] using hi
    -- the walks separate before the end
    have sep : ∃ m, v b (m + 1) ≠ v b' (m + 1) ∧ m < e b ∧ m < e b' := by
      by_contra hc
      push Not at hc
      have same : ∀ j, j ≤ e b → j ≤ e b' → st b j = st b' j ∨ ∃ l < j, v b (l + 1) ≠ v b' (l + 1) := by
        intro j
        induction j with
        | zero => intro _ _; exact .inl rfl
        | succ j ih =>
          intro h1 h3
          rcases ih (by omega) (by omega) with h4 | ⟨l, hl, h4⟩
          · by_cases h5 : v b (j + 1) = v b' (j + 1)
            · left
              have e1 : v b j = v b' j := congrArg (fun s => s.2.1) h4
              have e2 : J b j = J b' j := congrArg (fun s => s.2.2) h4
              have h5 : f (st b j).1 (v b j) (b (J b j)) = f (st b' j).1 (v b' j) (b' (J b' j)) := h5
              rw [st_succ, st_succ, h5, e1, e2]
            · exact .inr ⟨j, by omega, h5⟩
          · exact .inr ⟨l, by omega, h4⟩
      have same' : ∀ j, j ≤ e b → j ≤ e b' → st b j = st b' j := fun j h1 h3 =>
        (same j h1 h3).resolve_right fun ⟨l, hl, h4⟩ => absurd (hc l h4 (by omega)) (by omega)
      have hee : e b = e b' := by
        by_contra hee
        rcases lt_or_gt_of_ne hee with h | h
        · have h4 := same' (e b) le_rfl h.le
          have e1 : v b (e b) = v b' (e b) := congrArg (fun s => s.2.1) h4
          have e2 : J b (e b) = J b' (e b) := congrArg (fun s => s.2.2) h4
          have h5 := hJ b' (e b)
          rw [← e1, if_pos (he2 b), ← e2, he1] at h5
          have := hJm b' (show e b + 1 ≤ e b' by omega)
          rw [h5, he1] at this; omega
        · have h4 := same' (e b') h.le le_rfl
          have e1 : v b (e b') = v b' (e b') := congrArg (fun s => s.2.1) h4
          have e2 : J b (e b') = J b' (e b') := congrArg (fun s => s.2.2) h4
          have h5 := hJ b (e b')
          rw [e1, if_pos (he2 b'), e2, he1] at h5
          have := hJm b (show e b' + 1 ≤ e b by omega)
          rw [h5, he1] at this; omega
      -- the vertex where the choice `i` is used
      have hex : ∃ l, (i : ℕ) < J b l := ⟨e b + 1, by rw [hJ, if_pos (he2 b), he1]; omega⟩
      have h3 := Nat.find_spec hex
      have h4 : Nat.find hex ≠ 0 := fun h => by rw [h, hJ0] at h3; omega
      obtain ⟨l, hl⟩ := Nat.exists_eq_succ_of_ne_zero h4
      have h5 := Nat.find_min hex (m := l) (by omega)
      rw [hl, Nat.succ_eq_add_one, hJ] at h3
      have h6 : 3 ≤ #(nb G S (v b l)) ∧ J b l = i := by split_ifs at h3 with h6; exacts [⟨h6, by omega⟩, absurd h3 h5]
      have hle : l < e b := by
        by_contra hc'
        have := hJm b (not_lt.1 hc')
        rw [he1, h6.2] at this; have := i.2; omega
      have h7 := same' l hle.le (by omega)
      have e1 : v b l = v b' l := congrArg (fun s => s.2.1) h7
      have e2 : J b l = J b' l := congrArg (fun s => s.2.2) h7
      refine absurd (hc l ?_ hle) (by omega)
      change f (st b l).1 (v b l) (b (J b l)) ≠ f (st b' l).1 (v b' l) (b' (J b' l))
      rw [← h7, ← e1, ← e2, h6.2]
      have h8 := (hf (st b l).1 (v b l) (hvS b l)).2 h6.1
      cases h9 : b i <;> cases h10 : b' i
      · exact absurd (h9.trans h10.symm) hi
      · exact h8.symm
      · exact h8
      · exact absurd (h9.trans h10.symm) hi
    -- take the first time
    obtain ⟨h1, h3, h4⟩ := Nat.find_spec sep
    have hmin := fun l (h : l < Nat.find sep) => Nat.find_min sep h
    set m := Nat.find sep
    have hm : v b m = v b' m := by
      rcases Nat.eq_zero_or_pos m with h0 | h0
      · rw [h0]; rfl
      · have := hmin (m - 1) (by omega)
        by_contra hc
        exact this ⟨by rwa [Nat.sub_add_cancel h0], by omega, by omega⟩
    let K := P b m (e b) ∪ P b' m (e b')
    refine hno K (union_subset (hPS _ _ _) (hPS _ _ _)) ?_ (v b (e b)) ?_ ?_
    · have : br G S K = br G S (P b m (e b)) ∪ br G S (P b' m (e b')) := filter_union _ _ _
      rw [this]
      refine (card_union_le _ _).trans ?_
      have k1 := hPbr b m (e b)
      have k2 := hPbr b' m (e b')
      rw [hJ, if_pos (he2 _), he1] at k1 k2
      omega
    · have start : 2 ≤ #(nb G K (v b m)) := by
        refine one_lt_card.2 ⟨v b (m + 1), mem_nb.2 ⟨mem_union_left _ (Pm b m (e b) (m + 1) (by omega) (by omega)), hadj b m⟩,
          v b' (m + 1), mem_nb.2 ⟨mem_union_right _ (Pm b' m (e b') (m + 1) (by omega) (by omega)), by rw [hm]; exact hadj b' m⟩, h1⟩
      intro x hx hxe
      rcases mem_union.1 hx with hx | hx
      · obtain ⟨l, hl, rfl⟩ := mem_image.1 hx
        rw [mem_Icc] at hl
        have l2 : l ≠ e b := fun h => hxe (by rw [h])
        by_cases l1 : l = m
        · rw [l1]; exact start
        · exact hPtwo b m (e b) l (by omega) (by omega) _ subset_union_left
      · obtain ⟨l, hl, rfl⟩ := mem_image.1 hx
        rw [mem_Icc] at hl
        have l2 : l ≠ e b' := fun h => hxe (by rw [h, hv])
        by_cases l1 : l = m
        · rw [l1, ← hm]; exact start
        · exact hPtwo b' m (e b') l (by omega) (by omega) _ subset_union_right
    · by_cases h5 : v b (m + 1) = v b (e b)
      · exact ⟨v b' (m + 1), mem_union_right _ (Pm b' m (e b') (m + 1) (by omega) (by omega)), fun h => h1 (h5.trans h.symm)⟩
      · exact ⟨v b (m + 1), mem_union_left _ (Pm b m (e b) (m + 1) (by omega) (by omega)), h5⟩
  have hcard : #(univ : Finset (Fin d → Bool)) ≤ #(br G S S) :=
    card_le_card_of_injOn _ (fun β _ => mem_filter.2 ⟨hvS _ _, he2 _⟩) hinj.injOn
  rw [card_univ, Fintype.card_fun, Fintype.card_bool, Fintype.card_fin] at hcard
  omega

/-- The excess of degrees over 2. -/
noncomputable def ex (G : SimpleGraph V) (S : Finset V) : ℤ := ∑ v ∈ S, ((#(nb G S v) : ℤ) - 2)

theorem nb_sdiff (G : SimpleGraph V) {S C : Finset V} (hC : C ⊆ S) (v : V) :
    (#(nb G (S \ C) v) : ℤ) = #(nb G S v) - #(nb G C v) := by
  have : #(nb G (S \ C) v) + #(nb G C v) = #(nb G S v) := by
    rw [← card_union_of_disjoint]
    · congr 1; rw [nb, nb, ← filter_union, sdiff_union_of_subset hC]; rfl
    · exact disjoint_filter_filter sdiff_disjoint
  omega

/-- The effect of the removal of a set on the excess. -/
theorem ex_sdiff (G : SimpleGraph V) {S C : Finset V} (hC : C ⊆ S) :
    ex G (S \ C) = ex G S - ∑ v ∈ C, (2 * (#(nb G S v) : ℤ) - #(nb G C v) - 2) := by
  have h1 : ∑ v ∈ S \ C, (#(nb G C v) : ℤ) = ∑ v ∈ C, ((#(nb G S v) : ℤ) - #(nb G C v)) := by
    have h2 : ∑ v ∈ S \ C, #(nb G C v) = ∑ v ∈ C, #(nb G (S \ C) v) := by
      simp only [nb, card_filter]
      rw [sum_comm]
      simp only [G.adj_comm]
    have h3 : ∑ v ∈ S \ C, (#(nb G C v) : ℤ) = ∑ v ∈ C, (#(nb G (S \ C) v) : ℤ) := by exact_mod_cast h2
    rw [h3]; exact sum_congr rfl fun v _ => nb_sdiff G hC v
  have h4 : ex G (S \ C) = ∑ v ∈ S \ C, ((#(nb G S v) : ℤ) - 2) - ∑ v ∈ S \ C, (#(nb G C v) : ℤ) := by
    rw [ex, ← sum_sub_distrib]; exact sum_congr rfl fun v _ => by rw [nb_sdiff G hC]; ring
  have h5 : ex G S = ∑ v ∈ S \ C, ((#(nb G S v) : ℤ) - 2) + ∑ v ∈ C, ((#(nb G S v) : ℤ) - 2) := by
    rw [ex, sum_sdiff hC]
  have h6 : ∑ v ∈ C, ((#(nb G S v) : ℤ) - #(nb G C v)) =
      ∑ v ∈ C, (2 * (#(nb G S v) : ℤ) - #(nb G C v) - 2) - ∑ v ∈ C, ((#(nb G S v) : ℤ) - 2) := by
    rw [← sum_sub_distrib]; exact sum_congr rfl fun v _ => by ring
  rw [h4, h1, h5, h6]; ring

/-- A graph with maximal degree at most 3 and large excess contains many disjoint cores. -/
theorem many_cores (k : ℕ) : ∃ t : ℕ, ∀ {V : Type*} (G : SimpleGraph V) (S : Finset V), (∀ v ∈ S, #(nb G S v) ≤ 3) →
    (t : ℤ) ≤ ex G S → Pack G S k := by
  induction k with
  | zero => exact ⟨0, fun G S _ _ => ⟨∅, rfl, by simp, by simp⟩⟩
  | succ k ih =>
    obtain ⟨t, ht⟩ := ih
    let d := t + 10
    have hd : t + 4 * d + 8 ≤ 2 ^ d := by
      have h1 : t < 2 ^ t := Nat.lt_two_pow_self
      have h2 : 2 ^ d = 2 ^ t * 1024 := by simp only [d]; rw [pow_add]; norm_num
      rw [h2]; omega
    refine ⟨2 ^ d - 4, fun {V} G S h3 hex => ?_⟩
    have hcast : ((2 ^ d - 4 : ℕ) : ℤ) = 2 ^ d - 4 := by rw [Nat.cast_sub (by omega)]; push_cast; rfl
    rw [hcast] at hex
    have hd' : (t : ℤ) + 4 * d + 8 ≤ 2 ^ d := by exact_mod_cast hd
    -- a minimal set with large excess
    obtain ⟨S', hS', hmin⟩ := exists_min_image (S.powerset.filter fun S' => (2 : ℤ) ^ d - 4 ≤ ex G S') card
      ⟨S, mem_filter.2 ⟨mem_powerset_self S, hex⟩⟩
    obtain ⟨hsub, hex'⟩ := mem_filter.1 hS'
    rw [mem_powerset] at hsub
    have h3' : ∀ v ∈ S', #(nb G S' v) ≤ 3 := fun v hv => (card_le_card (nb_mono le_rfl hsub v)).trans (h3 v (hsub hv))
    have hrem : ∀ v ∈ S', ex G S' - (2 * (#(nb G S' v) : ℤ) - 2) < 2 ^ d - 4 := by
      intro v hv
      by_contra hc
      rw [not_lt] at hc
      have h1 := ex_sdiff G (singleton_subset_iff.2 hv)
      have h0 : #(nb G {v} v) = 0 := by
        rw [card_eq_zero]; ext x; rw [mem_nb, mem_singleton]
        exact ⟨fun h => absurd h.2 (by rw [h.1]; exact G.loopless.irrefl v), fun h => by simp at h⟩
      rw [sum_singleton, h0] at h1
      have h4 := hmin (S' \ {v}) (mem_filter.2 ⟨mem_powerset.2 (sdiff_subset.trans hsub), by rw [h1]; push_cast; linarith⟩)
      have h5 := card_lt_card (sdiff_ssubset (singleton_subset_iff.2 hv) (singleton_nonempty v))
      omega
    have h2 : ∀ v ∈ S', 2 ≤ #(nb G S' v) := fun v hv => by have := hrem v hv; omega
    have hne : S'.Nonempty := by
      rw [nonempty_iff_ne_empty]; rintro rfl
      simp only [ex, sum_empty] at hex'; omega
    have hbr : ∀ T ⊆ S', ∑ v ∈ T, ((#(nb G S' v) : ℤ) - 2) = #(br G S' T) := by
      intro T hT
      rw [br, card_filter]; push_cast
      refine sum_congr rfl fun v hv => ?_
      have a1 := h2 v (hT hv)
      have a2 := h3' v (hT hv)
      split_ifs <;> omega
    have hN : #(br G S' S') < 2 ^ d := by
      obtain ⟨v, hv⟩ := hne
      have a1 := hrem v hv
      have a2 := h3' v hv
      have a3 : ex G S' = #(br G S' S') := hbr S' Subset.rfl
      rw [a3] at a1
      zify; omega
    obtain ⟨C, hC, hCc, hCb⟩ := short_core G S' hne h2 d hN
    have h6 : (t : ℤ) ≤ ex G (S' \ C) := by
      rw [ex_sdiff G hC]
      have h7 : ∑ v ∈ C, (2 * (#(nb G S' v) : ℤ) - #(nb G C v) - 2) ≤ ∑ v ∈ C, 2 * ((#(nb G S' v) : ℤ) - 2) :=
        sum_le_sum fun v hv => by have := hCc.2 v hv; omega
      rw [← mul_sum, hbr C hC] at h7
      have : (#(br G S' C) : ℤ) ≤ 2 * d + 2 := by exact_mod_cast hCb
      linarith
    obtain ⟨F, f1, f2, f3⟩ := ht G (S' \ C) (fun v hv => (card_le_card (nb_mono le_rfl sdiff_subset v)).trans
      (h3' v (mem_sdiff.1 hv).1)) h6
    have hdis : ∀ T ∈ F, Disjoint C T := fun T hT => disjoint_of_subset_right (f2 T hT).2 disjoint_sdiff
    have hCF : C ∉ F := fun h => by
      have := hdis C h
      rw [disjoint_self_iff_empty] at this; exact hCc.1.ne_empty this
    refine ⟨insert C F, by rw [card_insert_of_notMem hCF, f1], ?_, ?_⟩
    · intro T hT
      rcases mem_insert.1 hT with rfl | hT
      · exact ⟨hCc, hC.trans hsub⟩
      · exact ⟨(f2 T hT).1, (f2 T hT).2.trans (sdiff_subset.trans hsub)⟩
    · intro T hT T' hT' hne
      rcases mem_insert.1 hT with h | h <;> rcases mem_insert.1 hT' with h' | h'
      · exact absurd (h.trans h'.symm) hne
      · rw [h]; exact hdis T' h'
      · rw [h']; exact (hdis T h).symm
      · exact f3 T h T' h' hne

/-! ### Cores and cycles -/

open SimpleGraph in
theorem Core.cycle {G : SimpleGraph V} {T : Finset V} (hT : Core G T) :
    ∃ (v : V) (c : G.Walk v v), c.IsCycle ∧ ∀ x ∈ c.support, x ∈ T := by
  have h : ¬ (G.induce (T : Set V)).IsAcyclic := by
    intro hac
    have : Nonempty (T : Set V) := hT.1.to_subtype
    have h1 := hac.ncard_edgeSet_add_one_le_card
    have h2 := (G.induce (T : Set V)).sum_degrees_eq_twice_card_edges
    have h3 : ∀ v : (T : Set V), 2 ≤ (G.induce (T : Set V)).degree v := by
      intro v
      refine (hT.2 v.1 v.2).trans ?_
      rw [← card_neighborFinset_eq_degree]
      refine card_le_card_of_surjOn Subtype.val fun x hx => ?_
      obtain ⟨x1, x2⟩ := mem_nb.1 hx
      exact ⟨⟨x, x1⟩, by simpa using x2, rfl⟩
    have h4 := sum_le_sum fun v (_ : v ∈ (univ : Finset (T : Set V))) => h3 v
    rw [h2, sum_const, card_univ, smul_eq_mul, ← Nat.card_eq_fintype_card] at h4
    rw [← coe_edgeFinset, Set.ncard_coe_finset] at h1
    omega
  rw [isAcyclic_iff_forall_not_isCycle] at h
  push Not at h
  obtain ⟨v, c, hc⟩ := h
  let φ : G.induce (T : Set V) →g G := (Embedding.induce (T : Set V)).toHom
  refine ⟨_, c.map φ, hc.map Subtype.val_injective, fun x hx => ?_⟩
  rw [Walk.support_map, List.mem_map] at hx
  obtain ⟨y, -, rfl⟩ := hx
  exact y.2

section
variable [Fintype V]

/-- The degree. -/
noncomputable def dg (G : SimpleGraph V) (v : V) : ℕ := #(nb G univ v)

theorem dg_eq_ncard (G : SimpleGraph V) (v : V) : dg G v = (G.neighborSet v).ncard := by
  rw [dg, ← Set.ncard_coe_finset]; congr 1; ext x; simp [mem_nb]

open SimpleGraph in
theorem dg_walk {G : SimpleGraph V} {u v : V} (p : G.Walk u v) (x : V) :
    dg p.toSubgraph.spanningCoe x = (p.toSubgraph.neighborSet x).ncard := by
  rw [dg_eq_ncard, Subgraph.neighborSet_spanningCoe]

open SimpleGraph in
theorem dg_walk_zero {G : SimpleGraph V} {u v : V} (p : G.Walk u v) {x : V} (hx : x ∉ p.support) :
    dg p.toSubgraph.spanningCoe x = 0 := by
  rw [dg, card_eq_zero, ← not_nonempty_iff_eq_empty]
  rintro ⟨y, hy⟩
  have h := (mem_nb.1 hy).2
  rw [Subgraph.spanningCoe_adj] at h
  exact hx ((Walk.mem_verts_toSubgraph p).1 h.fst_mem)

open SimpleGraph in
theorem IsCycle.core {G : SimpleGraph V} {v : V} {c : G.Walk v v} (hc : c.IsCycle) : Core G c.support.toFinset := by
  refine ⟨⟨v, by simp⟩, fun x hx => ?_⟩
  rw [List.mem_toFinset] at hx
  have h1 := hc.ncard_neighborSet_toSubgraph_eq_two hx
  rw [← dg_walk, dg] at h1
  rw [← h1]
  refine card_le_card fun y hy => ?_
  have h := (mem_nb.1 hy).2
  rw [Subgraph.spanningCoe_adj] at h
  exact mem_nb.2 ⟨List.mem_toFinset.2 ((Walk.mem_verts_toSubgraph c).1 h.snd_mem), h.adj_sub⟩

/-- The admissible subgraphs: the degrees are 0, 2 or 3. -/
def Adm (H : SimpleGraph V) : Prop := ∀ v, dg H v = 0 ∨ dg H v = 2 ∨ dg H v = 3

theorem dg_sup {H Q : SimpleGraph V} (h : ∀ x y, Q.Adj x y → ¬ H.Adj x y) (v : V) : dg (H ⊔ Q) v = dg H v + dg Q v := by
  rw [dg, dg, dg, ← card_union_of_disjoint]
  · congr 1; ext x; simp [mem_nb]
  · exact disjoint_left.2 fun x h1 h2 => h _ _ (mem_nb.1 h2).2 (mem_nb.1 h1).2

open SimpleGraph in
/-- The structure of a graph around a maximal admissible subgraph. -/
theorem main_step (G : SimpleGraph V) (t k : ℕ) (hk : 0 < k)
    (ht : ∀ (H : SimpleGraph V) (S : Finset V), (∀ v ∈ S, #(nb H S v) ≤ 3) → (t : ℤ) ≤ ex H S → Pack H S k) :
    Pack G univ k ∨ ∃ X : Finset V, #X ≤ t + k ∧ ∀ T, Core G T → ¬ Disjoint T X := by
  by_contra hcon
  rw [not_or] at hcon
  obtain ⟨hnp, hnx⟩ := hcon
  obtain ⟨H, ⟨hHG, hH⟩, hmax⟩ := (Set.toFinite {H : SimpleGraph V | H ≤ G ∧ Adm H}).exists_maximal
    ⟨⊥, bot_le, fun v => .inl (by rw [dg, card_eq_zero]; ext x; simp [mem_nb])⟩
  have noext : ∀ Q : SimpleGraph V, Q ≤ G → (∃ x y, Q.Adj x y) → (∀ x y, Q.Adj x y → ¬ H.Adj x y) →
      (∀ v, dg H v + dg Q v = 0 ∨ dg H v + dg Q v = 2 ∨ dg H v + dg Q v = 3) → False := by
    rintro Q hQ ⟨x, y, hxy⟩ hd h
    have := hmax (y := H ⊔ Q) ⟨sup_le hHG hQ, fun v => by rw [dg_sup hd]; exact h v⟩ le_sup_left
    exact hd x y hxy (this (Or.inr hxy : (H ⊔ Q).Adj x y))
  -- the graph outside `H`, without the vertices of degree 3
  let F : SimpleGraph V :=
    { Adj := fun x y => G.Adj x y ∧ ¬ H.Adj x y ∧ dg H x ≠ 3 ∧ dg H y ≠ 3
      symm := ⟨fun x y h => ⟨h.1.symm, fun h' => h.2.1 h'.symm, h.2.2.2, h.2.2.1⟩⟩
      loopless := ⟨fun x h => G.loopless.irrefl x h.1⟩ }
  have hFG : F ≤ G := fun x y h => h.1
  have hF3 : ∀ {x y}, F.Reachable x y → x ≠ y → dg H x ≠ 3 := by
    rintro x y ⟨p⟩ hne
    cases p with
    | nil => exact absurd rfl hne
    | cons h _ => exact h.2.2.1
  -- a component of `F` has at most one vertex of degree 2
  have one : ∀ a a', dg H a = 2 → dg H a' = 2 → F.Reachable a a' → a = a' := by
    intro a a' ha ha' hr
    by_contra hne
    have hex : ∃ n, ∃ (a a' : V) (p : F.Walk a a'), a ≠ a' ∧ dg H a = 2 ∧ dg H a' = 2 ∧ p.length = n := by
      obtain ⟨p⟩ := hr; exact ⟨_, a, a', p, hne, ha, ha', rfl⟩
    obtain ⟨a, a', p, hne, ha, ha', hp⟩ := Nat.find_spec hex
    have hmin : ∀ (b b' : V) (q : F.Walk b b'), b ≠ b' → dg H b = 2 → dg H b' = 2 → p.length ≤ q.length := fun b b' q h1 h2 h3 => by
      rw [hp]; exact Nat.find_min' hex ⟨b, b', q, h1, h2, h3, rfl⟩
    have hpath : p.IsPath := by
      have h1 := hmin a a' p.bypass hne ha ha'
      rw [← (Walk.length_le_bypass_length_iff p).1 h1]
      exact p.bypass_isPath
    have hnil : ¬ p.Nil := fun h => hne h.eq
    have hinner : ∀ x ∈ p.support, x ≠ a → x ≠ a' → dg H x = 0 := by
      intro x hx h1 h2
      have h3 : dg H x ≠ 3 := hF3 (p.dropUntil x hx).reachable h2
      have h4 : dg H x ≠ 2 := fun h4 => by
        have h5 := hmin a x (p.takeUntil x hx) h1.symm ha h4
        have h6 := Walk.length_takeUntil_lt_length hx h2
        omega
      rcases hH x with h | h | h
      exacts [h, absurd h h4, absurd h h3]
    refine noext p.toSubgraph.spanningCoe ((Subgraph.spanningCoe_le _).trans hFG)
      ⟨a, p.snd, by rw [Subgraph.spanningCoe_adj]; exact p.toSubgraph_adj_snd hnil⟩ (fun x y h => ?_) fun x => ?_
    · rw [Subgraph.spanningCoe_adj] at h; exact h.adj_sub.2.1
    · by_cases hx : x ∈ p.support
      · by_cases h1 : x = a
        · subst h1
          rw [ha, dg_walk, hpath.neighborSet_toSubgraph_startpoint hnil, Set.ncard_singleton]; simp
        · by_cases h2 : x = a'
          · subst h2
            rw [ha', dg_walk, hpath.neighborSet_toSubgraph_endpoint hnil, Set.ncard_singleton]; simp
          · rw [hinner x hx h1 h2, dg_walk]
            obtain ⟨i, rfl, hi⟩ := Walk.mem_support_iff_exists_getVert.1 hx
            rw [hpath.ncard_neighborSet_toSubgraph_internal_eq_two (fun h => h1 (by rw [h, Walk.getVert_zero]))
              (lt_of_le_of_ne hi fun h => h2 (by rw [h, Walk.getVert_length]))]
            simp
      · rw [dg_walk_zero p hx, add_zero]; exact hH x
  -- no core outside `H`
  have out : ∀ T, Core F T → (∀ x ∈ T, dg H x = 0) → False := by
    intro T hT h0
    obtain ⟨v, c, hc, hcT⟩ := hT.cycle
    refine noext c.toSubgraph.spanningCoe ((Subgraph.spanningCoe_le _).trans hFG)
      ⟨v, c.snd, by rw [Subgraph.spanningCoe_adj]; exact c.toSubgraph_adj_snd hc.not_nil⟩ (fun x y h => ?_) fun x => ?_
    · rw [Subgraph.spanningCoe_adj] at h; exact h.adj_sub.2.1
    · by_cases hx : x ∈ c.support
      · rw [h0 x (hcT x hx), dg_walk, hc.ncard_neighborSet_toSubgraph_eq_two hx]; simp
      · rw [dg_walk_zero c hx, add_zero]; exact hH x
  have core3 : ∀ {T}, Core F T → ∀ x ∈ T, dg H x ≠ 3 := fun hT x hx => by
    obtain ⟨y, hy⟩ := card_pos.1 (lt_of_lt_of_le two_pos (hT.2 x hx))
    exact (mem_nb.1 hy).2.2.2.1
  -- the vertices of degree 3
  let U : Finset V := univ.filter fun v => dg H v = 3
  have hU : #U < t := by
    by_contra hc
    rw [not_lt] at hc
    let S : Finset V := univ.filter fun v => dg H v ≠ 0
    have hnb : ∀ v, nb H S v = nb H univ v := fun v => by
      ext x; rw [mem_nb, mem_nb]
      refine ⟨fun h => ⟨mem_univ _, h.2⟩, fun h => ⟨mem_filter.2 ⟨mem_univ _, ?_⟩, h.2⟩⟩
      exact (card_pos.2 ⟨v, mem_nb.2 ⟨mem_univ _, h.2.symm⟩⟩).ne'
    have h1 : ex H S = #U := by
      have : ∀ v ∈ S, ((#(nb H S v) : ℤ) - 2) = if dg H v = 3 then 1 else 0 := fun v hv => by
        rw [hnb]
        have h3 := (mem_filter.1 hv).2
        change (dg H v : ℤ) - 2 = _
        rcases hH v with h | h | h
        · exact absurd h h3
        · rw [h]; norm_num
        · rw [h]; norm_num
      have hSU : S.filter (fun v => dg H v = 3) = U := by
        ext v; simp only [S, U, mem_filter, mem_univ, true_and]
        exact ⟨fun h => h.2, fun h => ⟨by rw [h]; norm_num, h⟩⟩
      rw [ex, sum_congr rfl this, sum_boole, hSU]
    obtain ⟨P, p1, p2, p3⟩ := ht H S (fun v _ => by
      rw [hnb]; change dg H v ≤ 3; rcases hH v with h | h | h <;> omega) (by rw [h1]; exact_mod_cast hc)
    exact hnp ⟨P, p1, fun T hT => ⟨(p2 T hT).1.mono hHG, subset_univ T⟩, p3⟩
  -- the cores of `F` at vertices of degree 2
  let Z : Finset V := univ.filter fun a => dg H a = 2 ∧ ∃ T, Core F T ∧ ∀ x ∈ T, F.Reachable a x
  have hZ : ∀ a ∈ Z, dg H a = 2 ∧ ∃ T, Core F T ∧ ∀ x ∈ T, F.Reachable a x := fun a ha => (mem_filter.1 ha).2
  choose! C hC using fun a ha => (hZ a ha).2
  -- the components of `H` with all degrees 2 and without these vertices
  let D : Finset H.ConnectedComponent := univ.filter fun c => ∀ x, H.connectedComponentMk x = c → dg H x = 2 ∧ x ∉ Z
  have hD : ∀ c ∈ D, ∀ x, H.connectedComponentMk x = c → dg H x = 2 ∧ x ∉ Z := fun c hc => (mem_filter.1 hc).2
  let E : H.ConnectedComponent → Finset V := fun c => univ.filter fun x => H.connectedComponentMk x = c
  have mE : ∀ c x, x ∈ E c ↔ H.connectedComponentMk x = c := fun c x => by simp [E]
  have hE : ∀ c ∈ D, Core H (E c) := by
    intro c hc
    obtain ⟨r, hr⟩ := c.exists_rep
    refine ⟨⟨r, (mE c r).2 hr⟩, fun x hx => ?_⟩
    rw [mE] at hx
    have : nb H (E c) x = nb H univ x := by
      ext y; rw [mem_nb, mem_nb, mE]
      exact ⟨fun h => ⟨mem_univ _, h.2⟩, fun h => ⟨(ConnectedComponent.sound h.2.symm.reachable).trans hx, h.2⟩⟩
    rw [this]; exact (hD c hc x hx).1.ge
  have hCone : ∀ a ∈ Z, ∀ x ∈ C a, dg H x = 2 → x = a := fun a ha x hx h =>
    (one a x (hZ a ha).1 h ((hC a ha).2 x hx)).symm
  have hsmall : #Z + #D < k := by
    by_contra hc
    rw [not_lt] at hc
    have d1 : ∀ a ∈ Z, ∀ a' ∈ Z, a ≠ a' → Disjoint (C a) (C a') := fun a ha a' ha' hne =>
      disjoint_left.2 fun x h h' => hne (one a a' (hZ a ha).1 (hZ a' ha').1
        (((hC a ha).2 x h).trans ((hC a' ha').2 x h').symm))
    have d2 : ∀ c c', c ≠ c' → Disjoint (E c) (E c') := fun c c' hne =>
      disjoint_left.2 fun x h h' => hne (((mE c x).1 h).symm.trans ((mE c' x).1 h'))
    have d3 : ∀ a ∈ Z, ∀ c ∈ D, Disjoint (C a) (E c) := fun a ha c hc => disjoint_left.2 fun x h h' => by
      obtain ⟨h1, h2⟩ := hD c hc x ((mE c x).1 h')
      exact h2 (hCone a ha x h h1 ▸ ha)
    have self : ∀ {T T' : Finset V}, T.Nonempty → Disjoint T T' → T ≠ T' := fun h hd h' => by
      rw [← h', disjoint_self_iff_empty] at hd; exact h.ne_empty hd
    have hcard : #(Z.image C ∪ D.image E) = #Z + #D := by
      rw [card_union_of_disjoint, card_image_of_injOn, card_image_of_injOn]
      · intro c hc c' hc' h
        by_contra hne
        exact self (hE c hc).1 (d2 c c' hne) h
      · intro a ha a' ha' h
        by_contra hne
        exact self (hC a ha).1.1 (d1 a ha a' ha' hne) h
      · refine disjoint_left.2 fun T h h' => ?_
        obtain ⟨a, ha, rfl⟩ := mem_image.1 h
        obtain ⟨c, hc, h⟩ := mem_image.1 h'
        exact self (hC a ha).1.1 (d3 a ha c hc) h.symm
    obtain ⟨P, hP, hPk⟩ := exists_subset_card_eq (hc.trans_eq hcard.symm)
    refine hnp ⟨P, hPk, fun T hT => ⟨?_, subset_univ T⟩, fun T hT T' hT' hne => ?_⟩
    · rcases mem_union.1 (hP hT) with h | h
      · obtain ⟨a, ha, rfl⟩ := mem_image.1 h; exact (hC a ha).1.mono hFG
      · obtain ⟨c, hc, rfl⟩ := mem_image.1 h; exact (hE c hc).mono hHG
    · rcases mem_union.1 (hP hT) with h | h <;> rcases mem_union.1 (hP hT') with h' | h'
      · obtain ⟨a, ha, rfl⟩ := mem_image.1 h; obtain ⟨a', ha', rfl⟩ := mem_image.1 h'
        exact d1 a ha a' ha' fun h => hne (by rw [h])
      · obtain ⟨a, ha, rfl⟩ := mem_image.1 h; obtain ⟨c, hc, rfl⟩ := mem_image.1 h'
        exact d3 a ha c hc
      · obtain ⟨c, hc, rfl⟩ := mem_image.1 h; obtain ⟨a, ha, rfl⟩ := mem_image.1 h'
        exact (d3 a ha c hc).symm
      · obtain ⟨c, hc, rfl⟩ := mem_image.1 h; obtain ⟨c', hc', rfl⟩ := mem_image.1 h'
        exact d2 c c' fun h => hne (by rw [h])
  -- the hitting set
  let X : Finset V := U ∪ Z ∪ D.image Quot.out
  have hX : #X ≤ t + k := by
    have h1 := card_union_le (U ∪ Z) (D.image Quot.out)
    have h2 := card_union_le U Z
    have h3 : #(D.image Quot.out) ≤ #D := card_image_le
    change #(U ∪ Z ∪ D.image Quot.out) ≤ t + k
    omega
  refine hnx ⟨X, hX, fun T hT hdis => ?_⟩
  have nX : ∀ x ∈ T, dg H x ≠ 3 ∧ x ∉ Z ∧ ∀ c ∈ D, x ≠ Quot.out c := fun x hx => by
    have h := disjoint_left.1 hdis hx
    simp only [X, U, mem_union, mem_filter, mem_univ, true_and, not_or] at h
    exact ⟨h.1.1, h.1.2, fun c hc h' => h.2 (mem_image.2 ⟨c, hc, h'.symm⟩)⟩
  by_cases hB : ∃ b ∈ T, dg H b = 0
  · obtain ⟨b, hb, hb0⟩ := hB
    let F' : SimpleGraph V :=
      { Adj := fun x y => F.Adj x y ∧ x ∈ T ∧ y ∈ T
        symm := ⟨fun x y h => ⟨h.1.symm, h.2.2, h.2.1⟩⟩
        loopless := ⟨fun x h => F.loopless.irrefl x h.1⟩ }
    have hF' : F' ≤ F := fun x y h => h.1
    let K : Finset V := T.filter fun x => F'.Reachable b x
    have hKr : ∀ x ∈ K, F.Reachable b x := fun x hx => (mem_filter.1 hx).2.mono hF'
    have two : ∀ x ∈ K, dg H x = 0 → 2 ≤ #(nb F K x) := by
      intro x hx hx0
      obtain ⟨xT, xr⟩ := mem_filter.1 hx
      refine (hT.2 x xT).trans (card_le_card fun y hy => ?_)
      obtain ⟨yT, hxy⟩ := mem_nb.1 hy
      have hF : F.Adj x y := by
        refine ⟨hxy, fun h => ?_, by rw [hx0]; norm_num, (nX y yT).1⟩
        rw [dg, card_eq_zero] at hx0
        have : y ∈ nb H univ x := mem_nb.2 ⟨mem_univ _, h⟩
        rw [hx0] at this; simp at this
      exact mem_nb.2 ⟨mem_filter.2 ⟨yT, xr.trans (SimpleGraph.Adj.reachable (⟨hF, xT, yT⟩ : F'.Adj x y))⟩, hF⟩
    have hbK : b ∈ K := mem_filter.2 ⟨hb, Reachable.refl b⟩
    have val : ∀ x ∈ K, dg H x ≠ 0 → dg H x = 2 := fun x hx h => by
      rcases hH x with h' | h' | h'
      exacts [absurd h' h, h', absurd h' (nX x (mem_filter.1 hx).1).1]
    obtain ⟨T', hT'K, hT'⟩ : ∃ T' ⊆ K, Core F T' := by
      by_cases hA : ∃ a ∈ K, dg H a = 2
      · obtain ⟨a, ha, ha2⟩ := hA
        refine exists_core F K a (fun x hx hxa => two x hx ?_) ⟨b, hbK, fun h => by rw [h, ha2] at hb0; exact absurd hb0 (by norm_num)⟩
        by_contra h0
        exact hxa (one x a (val x hx h0) ha2 ((hKr x hx).symm.trans (hKr a ha)))
      · push Not at hA
        exact ⟨K, Subset.rfl, ⟨b, hbK⟩, fun x hx => two x hx (by by_contra h0; exact hA x hx (val x hx h0))⟩
    by_cases hA : ∃ a ∈ T', dg H a = 2
    · obtain ⟨a, ha, ha2⟩ := hA
      refine (nX a (mem_filter.1 (hT'K ha)).1).2.1 (mem_filter.2 ⟨mem_univ _, ha2, T', hT', fun x hx => ?_⟩)
      exact (hKr a (hT'K ha)).symm.trans (hKr x (hT'K hx))
    · push Not at hA
      exact out T' hT' fun x hx => by by_contra h0; exact hA x hx (val x (hT'K hx) h0)
  · push Not at hB
    have h2 : ∀ x ∈ T, dg H x = 2 := fun x hx => by
      rcases hH x with h | h | h
      exacts [absurd h (hB x hx), h, absurd h (nX x hx).1]
    -- `T` is closed under the edges of `H`
    have hcl : ∀ x ∈ T, ∀ y, H.Adj x y → y ∈ T := by
      intro x hx y hxy
      have h3 : nb G T x ⊆ nb H univ x := fun z hz => by
        obtain ⟨zT, hxz⟩ := mem_nb.1 hz
        refine mem_nb.2 ⟨mem_univ _, ?_⟩
        by_contra h
        have hF : F.Adj x z := ⟨hxz, h, (nX x hx).1, (nX z zT).1⟩
        exact hxz.ne (one x z (h2 x hx) (h2 z zT) hF.reachable)
      have h4 : nb G T x = nb H univ x := eq_of_subset_of_card_le h3 (by
        change dg H x ≤ _; rw [h2 x hx]; exact hT.2 x hx)
      have : y ∈ nb G T x := by rw [h4]; exact mem_nb.2 ⟨mem_univ _, hxy⟩
      exact (mem_nb.1 this).1
    have hclr : ∀ x y, H.Reachable x y → x ∈ T → y ∈ T := by
      rintro x y ⟨p⟩
      induction p with
      | nil => exact id
      | cons h _ ih => exact fun hx => ih (hcl _ hx _ h)
    obtain ⟨a, ha⟩ := hT.1
    have hcD : H.connectedComponentMk a ∈ D := mem_filter.2 ⟨mem_univ _, fun x hx => by
      have hxT := hclr a x (ConnectedComponent.exact hx).symm ha
      exact ⟨h2 x hxT, (nX x hxT).2.1⟩⟩
    have hout : H.connectedComponentMk (Quot.out (H.connectedComponentMk a)) = H.connectedComponentMk a := Quot.out_eq _
    exact (nX _ (hclr a _ (ConnectedComponent.exact hout).symm ha)).2.2 _ hcD rfl

end

open SimpleGraph in
/-- Q5385325, **Erdős–Pósa theorem**: for every `k` there is a number `N` such that every finite graph contains `k` pairwise
vertex-disjoint cycles or a set of at most `N` vertices that meets every cycle (without these vertices the graph is acyclic). -/
theorem erdos_posa (k : ℕ) : ∃ N : ℕ, ∀ {V : Type*} [Fintype V] (G : SimpleGraph V),
    (∃ c : Fin k → Σ v : V, G.Walk v v, (∀ i, (c i).2.IsCycle) ∧
      ∀ i j, i ≠ j → List.Disjoint (c i).2.support (c j).2.support) ∨
    ∃ X : Finset V, #X ≤ N ∧ (G.induce {v | v ∉ X}).IsAcyclic := by
  rcases Nat.eq_zero_or_pos k with rfl | hk
  · exact ⟨0, fun G => .inl ⟨fun i => i.elim0, fun i => i.elim0, fun i => i.elim0⟩⟩
  obtain ⟨t, ht⟩ := many_cores k
  refine ⟨t + k, fun {V} _ G => ?_⟩
  rcases main_step G t k hk fun H S => ht H S with ⟨F, f1, f2, f3⟩ | ⟨X, hX, h⟩
  · left
    let e := F.equivFinOfCardEq f1
    choose v c hc hcs using fun i => (f2 _ (e.symm i).2).1.cycle
    refine ⟨fun i => ⟨v i, c i⟩, hc, fun i j hij x hx hx' => ?_⟩
    have hne : (e.symm i).1 ≠ (e.symm j).1 := fun h => hij (e.symm.injective (Subtype.ext h))
    exact disjoint_left.1 (f3 _ (e.symm i).2 _ (e.symm j).2 hne) (hcs i x hx) (hcs j x hx')
  · refine .inr ⟨X, hX, fun v c hc => ?_⟩
    let φ : G.induce {v | v ∉ X} →g G := (Embedding.induce _).toHom
    have hc' : (c.map φ).IsCycle := hc.map Subtype.val_injective
    refine h _ (IsCycle.core hc') (disjoint_left.2 fun x hx hxX => ?_)
    rw [List.mem_toFinset, Walk.support_map, List.mem_map] at hx
    obtain ⟨y, -, rfl⟩ := hx
    exact y.2 hxX

end Thousand.ErdosPosa
