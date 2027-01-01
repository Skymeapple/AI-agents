import Mathlib.Order.WellFoundedSet
import Mathlib.Order.Atoms.Finite
import Mathlib.Data.List.Forall2
import Mathlib.Tactic

/-! # Kruskal's tree theorem -/

universe u v

namespace Thousand.Logic3Kruskal

/-- A finite rooted tree with labels in `X`, as an order: `x ≤ y` means that `x` is on the path from the root
`⊥` to `y`. So the elements below any `y` form a chain, and `x ⊓ y` is the last common vertex of the paths to `x`
and `y`. -/
structure Tree (X : Type u) where
  /-- the vertices -/
  V : Type v
  [fin : Finite V]
  [inf : SemilatticeInf V]
  [bot : OrderBot V]
  chain : ∀ x y z : V, x ≤ z → y ≤ z → x ≤ y ∨ y ≤ x
  /-- the label of a vertex -/
  label : V → X

attribute [instance] Tree.fin Tree.inf Tree.bot

variable {X : Type u} (r : X → X → Prop)

/-- Homeomorphic embeddability: an injective map of the vertices that preserves last common vertices (so it
preserves the order, and different branches at a vertex go into different branches at its image) and that
increases labels. -/
def Embeds (S T : Tree.{u, v} X) : Prop :=
  ∃ F : S.V → T.V, Function.Injective F ∧ (∀ x y, F (x ⊓ y) = F x ⊓ F y) ∧ ∀ x, r (S.label x) (T.label (F x))

instance [IsPreorder X r] : IsPreorder (Tree.{u, v} X) (Embeds r) where
  refl T := ⟨id, Function.injective_id, fun _ _ => rfl, fun _ => refl _⟩
  trans := by
    rintro S T U ⟨F, hF, hF1, hF2⟩ ⟨G, hG, hG1, hG2⟩
    exact ⟨G ∘ F, hG.comp hF, fun x y => by simp only [Function.comp, hF1, hG1], fun x => _root_.trans (hF2 x) (hG2 _)⟩

/-- The branch of the tree above the vertex `c`. -/
def branch (T : Tree.{u, v} X) (c : T.V) : Tree.{u, v} X :=
  letI : SemilatticeInf {x : T.V // c ≤ x} := Subtype.semilatticeInf fun _ _ h h' => le_inf h h'
  letI : OrderBot {x : T.V // c ≤ x} := { bot := ⟨c, le_rfl⟩, bot_le := fun x => x.2 }
  { V := {x : T.V // c ≤ x}
    chain := fun x y z h h' => T.chain x.1 y.1 z.1 h h'
    label := fun x => T.label x.1 }

theorem branch_embeds [IsPreorder X r] (T : Tree.{u, v} X) (c : T.V) : Embeds r (branch T c) T :=
  ⟨fun x : {x : T.V // c ≤ x} => x.1, Subtype.val_injective, fun _ _ => rfl,
    fun x : {x : T.V // c ≤ x} => refl (T.label x.1)⟩

/-- The number of vertices. -/
noncomputable def size (T : Tree.{u, v} X) : ℕ := Nat.card T.V

theorem size_branch (T : Tree.{u, v} X) {c : T.V} (hc : c ≠ ⊥) : size (branch T c) < size T := by
  change Nat.card {x // c ≤ x} < Nat.card T.V
  refine Finite.card_subtype_lt (p := fun x => c ≤ x) (x := ⊥) ?_
  rwa [le_bot_iff]

/-- The children of the root. -/
noncomputable def children (T : Tree.{u, v} X) : List T.V := (Set.toFinite {c : T.V | IsAtom c}).toFinset.toList

theorem mem_children {T : Tree.{u, v} X} {c : T.V} : c ∈ children T ↔ IsAtom c := by simp [children]

theorem exists_matching {α β : Type*} [Nonempty β] {R : α → β → Prop} {l : List α} {l' : List β}
    (h : List.SublistForall₂ R l l') : l.Nodup → l'.Nodup →
      ∃ φ : α → β, (∀ a ∈ l, φ a ∈ l' ∧ R a (φ a)) ∧ ∀ a ∈ l, ∀ b ∈ l, φ a = φ b → a = b := by
  classical
  induction h with
  | nil => exact fun _ _ => ⟨fun _ => Classical.arbitrary β, by simp, by simp⟩
  | @cons a b l l' hab _ ih =>
    intro h1 h2
    rw [List.nodup_cons] at h1 h2
    obtain ⟨φ, h3, h4⟩ := ih h1.2 h2.2
    have hne : ∀ x ∈ l, x ≠ a := fun x hx h => h1.1 (h ▸ hx)
    refine ⟨Function.update φ a b, ?_, ?_⟩
    · intro x hx
      rcases List.mem_cons.1 hx with rfl | hx
      · rw [Function.update_self]; exact ⟨List.mem_cons_self, hab⟩
      · rw [Function.update_of_ne (hne x hx)]
        exact ⟨List.mem_cons_of_mem _ (h3 x hx).1, (h3 x hx).2⟩
    · intro x hx y hy hxy
      have hx' := List.mem_cons.1 hx
      have hy' := List.mem_cons.1 hy
      clear hx hy
      rcases hx' with rfl | hx <;> rcases hy' with rfl | hy
      · rfl
      · rw [Function.update_self, Function.update_of_ne (hne y hy)] at hxy
        exact absurd (hxy ▸ (h3 y hy).1) h2.1
      · rw [Function.update_self, Function.update_of_ne (hne x hx)] at hxy
        exact absurd (hxy ▸ (h3 x hx).1) h2.1
      · rw [Function.update_of_ne (hne x hx), Function.update_of_ne (hne y hy)] at hxy
        exact h4 x hx y hy hxy
  | cons_right _ ih =>
    intro h1 h2
    obtain ⟨φ, h3, h4⟩ := ih h1 (List.nodup_cons.1 h2).2
    exact ⟨φ, fun a ha => ⟨List.mem_cons_of_mem _ (h3 a ha).1, (h3 a ha).2⟩, h4⟩

theorem atom_unique (T : Tree.{u, v} X) {c c' x : T.V} (hc : IsAtom c) (hc' : IsAtom c') (h : c ≤ x) (h' : c' ≤ x) :
    c = c' := by
  rcases T.chain c c' x h h' with h1 | h1
  · exact (hc'.le_iff.1 h1).resolve_left hc.1
  · exact ((hc.le_iff.1 h1).resolve_left hc'.1).symm

/-- Gluing embeddings of the branches. -/
theorem glue {S T : Tree.{u, v} X} (hroot : r (S.label ⊥) (T.label ⊥))
    (h : List.SublistForall₂ (fun c d => Embeds r (branch S c) (branch T d)) (children S) (children T)) :
    Embeds r S T := by
  classical
  obtain ⟨φ, h1, h2⟩ := exists_matching h (Finset.nodup_toList _) (Finset.nodup_toList _)
  have hφ (c) (hc : IsAtom c) : IsAtom (φ c) := mem_children.1 (h1 c (mem_children.2 hc)).1
  have hinj (c c') (hc : IsAtom c) (hc' : IsAtom c') (h : φ c = φ c') : c = c' :=
    h2 c (mem_children.2 hc) c' (mem_children.2 hc') h
  have h3 (c : S.V) (hc : IsAtom c) : ∃ F : S.V → T.V, (∀ x, c ≤ x → φ c ≤ F x ∧ r (S.label x) (T.label (F x))) ∧
      (∀ x y, c ≤ x → c ≤ y → F (x ⊓ y) = F x ⊓ F y ∧ (F x = F y → x = y)) := by
    obtain ⟨F, hF, hF1, hF2⟩ := (h1 c (mem_children.2 hc)).2
    change {x : S.V // c ≤ x} → {x : T.V // φ c ≤ x} at F
    obtain ⟨E, hE⟩ : ∃ E : S.V → T.V, ∀ x (h : c ≤ x), E x = (F ⟨x, h⟩).1 :=
      ⟨fun x => if h : c ≤ x then (F ⟨x, h⟩).1 else ⊥, fun x h => dif_pos h⟩
    refine ⟨E, fun x hx => ?_, fun x y hx hy => ?_⟩
    · rw [hE x hx]; exact ⟨(F ⟨x, hx⟩).2, hF2 ⟨x, hx⟩⟩
    · rw [hE x hx, hE y hy, hE _ (le_inf hx hy)]
      exact ⟨congrArg Subtype.val (hF1 ⟨x, hx⟩ ⟨y, hy⟩),
        fun h => congrArg Subtype.val (hF (Subtype.ext h))⟩
  choose! F hF hF' using h3
  have h4 (x : S.V) (hx : x ≠ ⊥) : ∃ c, IsAtom c ∧ c ≤ x := (eq_bot_or_exists_atom_le x).resolve_left hx
  choose! at' ha hax using h4
  let H : S.V → T.V := fun x => if x = ⊥ then ⊥ else F (at' x) x
  have hH0 : H ⊥ = ⊥ := if_pos rfl
  have hH1 (x) (hx : x ≠ ⊥) : H x = F (at' x) x := if_neg hx
  have hH2 (x) (hx : x ≠ ⊥) : φ (at' x) ≤ H x := by rw [hH1 x hx]; exact (hF _ (ha x hx) x (hax x hx)).1
  have hH3 (x) (hx : x ≠ ⊥) : H x ≠ ⊥ := fun h => (hφ _ (ha x hx)).1 (le_bot_iff.1 (h ▸ hH2 x hx))
  refine ⟨H, fun x y hxy => ?_, fun x y => ?_, fun x => ?_⟩
  · by_cases hx : x = ⊥
    · by_contra hy
      rw [hx, hH0] at hxy
      exact hH3 y (fun h => hy (hx.trans h.symm)) hxy.symm
    by_cases hy : y = ⊥
    · rw [hy, hH0] at hxy; exact absurd hxy (hH3 x hx)
    have h5 : at' x = at' y :=
      hinj _ _ (ha x hx) (ha y hy) (atom_unique T (hφ _ (ha x hx)) (hφ _ (ha y hy)) (hH2 x hx) (hxy ▸ hH2 y hy))
    rw [hH1 x hx, hH1 y hy, ← h5] at hxy
    exact (hF' _ (ha x hx) x y (hax x hx) (h5 ▸ hax y hy)).2 hxy
  · by_cases hx : x = ⊥
    · rw [hx, bot_inf_eq, hH0, bot_inf_eq]
    by_cases hy : y = ⊥
    · rw [hy, inf_bot_eq, hH0, inf_bot_eq]
    by_cases h5 : at' x = at' y
    · have h6 : at' x ≤ x ⊓ y := le_inf (hax x hx) (h5 ▸ hax y hy)
      have h7 : x ⊓ y ≠ ⊥ := fun h => (ha x hx).1 (le_bot_iff.1 (h ▸ h6))
      have h8 : at' (x ⊓ y) = at' x := atom_unique S (ha _ h7) (ha x hx) (hax _ h7) h6
      rw [hH1 _ h7, hH1 x hx, hH1 y hy, ← h5, h8]
      exact (hF' _ (ha x hx) x y (hax x hx) (h5 ▸ hax y hy)).1
    · have h6 : x ⊓ y = ⊥ := by
        by_contra h7
        have h8 := hax _ h7
        exact h5 ((atom_unique S (ha _ h7) (ha x hx) (h8.trans inf_le_left) (hax x hx)).symm.trans
          (atom_unique S (ha _ h7) (ha y hy) (h8.trans inf_le_right) (hax y hy)))
      rw [h6, hH0]
      by_contra h7
      obtain ⟨d, hd, hdx⟩ := (eq_bot_or_exists_atom_le (H x ⊓ H y)).resolve_left (Ne.symm h7)
      have e1 := atom_unique T hd (hφ _ (ha x hx)) (hdx.trans inf_le_left) (hH2 x hx)
      have e2 := atom_unique T hd (hφ _ (ha y hy)) (hdx.trans inf_le_right) (hH2 y hy)
      exact h5 (hinj _ _ (ha x hx) (ha y hy) (e1.symm.trans e2))
  · by_cases hx : x = ⊥
    · rw [hx, hH0]; exact hroot
    · rw [hH1 x hx]; exact (hF _ (ha x hx) x (hax x hx)).2

/-- Q3527100, **Kruskal's tree theorem**: if the set `X` of labels is well-quasi-ordered by `r`, then the finite
rooted trees with labels in `X` are well-quasi-ordered by homeomorphic embeddability: in every infinite sequence
`T 0, T 1, …` of trees there are `i < j` such that `T i` embeds in `T j`. -/
theorem kruskal [IsPreorder X r] (hr : WellQuasiOrdered r) (T : ℕ → Tree.{u, v} X) :
    ∃ i j, i < j ∧ Embeds r (T i) (T j) := by
  suffices H : (Set.univ : Set (Tree.{u, v} X)).PartiallyWellOrderedOn (Embeds r) by
    obtain ⟨i, j, hij, h⟩ := H.exists_lt (f := T) fun _ => Set.mem_univ _
    exact ⟨i, j, hij, h⟩
  rw [Set.PartiallyWellOrderedOn.iff_not_exists_isMinBadSeq size]
  rintro ⟨f, hf, hmin⟩
  -- the branches of the trees in a minimal bad sequence
  let B : Set (Tree.{u, v} X) := {S | ∃ n, ∃ c ∈ children (f n), S = branch (f n) c}
  have hB : B.PartiallyWellOrderedOn (Embeds r) := by
    rw [Set.PartiallyWellOrderedOn.iff_forall_not_isBadSeq]
    rintro g ⟨hg, hbad⟩
    choose n c hc hgc using hg
    obtain ⟨i₀, hi₀⟩ : ∃ i, ∀ j, n i ≤ n j := by
      obtain ⟨i, hi⟩ := Nat.sInf_mem (Set.range_nonempty n)
      exact ⟨i, fun j => le_of_eq_of_le hi (Nat.sInf_le ⟨j, rfl⟩)⟩
    refine hmin (n i₀) (fun m => if m < n i₀ then f m else g (i₀ + (m - n i₀))) (fun m hm => (if_pos hm).symm) ?_
      ⟨fun _ => Set.mem_univ _, fun p q hpq h => ?_⟩
    · simp only [lt_irrefl, if_false, Nat.sub_self, Nat.add_zero]
      rw [hgc]; exact size_branch _ (mem_children.1 (hc i₀)).1
    · simp only at h
      by_cases hq : q < n i₀
      · rw [if_pos hq, if_pos (hpq.trans hq)] at h
        exact hf.2 p q hpq h
      · rw [if_neg hq] at h
        by_cases hp : p < n i₀
        · rw [if_pos hp, hgc] at h
          exact hf.2 p _ (hp.trans_le (hi₀ _)) (_root_.trans h (branch_embeds r _ _))
        · rw [if_neg hp] at h
          exact hbad _ _ (by omega) h
  have h1 := Set.PartiallyWellOrderedOn.partiallyWellOrderedOn_sublistForall₂ (Embeds r) hB
  obtain ⟨s, hs⟩ := hr.exists_monotone_subseq fun n => (f n).label ⊥
  obtain ⟨i, j, hij, h⟩ := h1.exists_lt (f := fun i => (children (f (s i))).map (branch (f (s i)))) fun i S hS => by
    obtain ⟨c, hc, rfl⟩ := List.mem_map.1 hS
    exact ⟨_, c, hc, rfl⟩
  rw [List.sublistForall₂_map_left_iff, List.sublistForall₂_map_right_iff] at h
  exact hf.2 _ _ (s.strictMono hij) (glue r (hs i j hij.le) h)

/-- The case of trees without labels. -/
theorem kruskal_unlabelled (T : ℕ → Tree.{0, v} Unit) :
    ∃ i j, i < j ∧ ∃ F : (T i).V → (T j).V, Function.Injective F ∧ ∀ x y, F (x ⊓ y) = F x ⊓ F y := by
  haveI : IsPreorder Unit fun _ _ => True := { refl := fun _ => trivial, trans := fun _ _ _ _ _ => trivial }
  obtain ⟨i, j, hij, F, h1, h2, -⟩ := kruskal (fun _ _ : Unit => True) (fun _ => ⟨0, 1, one_pos, trivial⟩) T
  exact ⟨i, j, hij, F, h1, h2⟩

end Thousand.Logic3Kruskal
