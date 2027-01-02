import Mathlib

/-! # Counting rooted binary phylogenies (34)

Rooted binary trees with labelled leaves are represented by ordered trees up to exchanging the two
subtrees at any inner node. -/

namespace Discipline.Phylogenies

open Finset

variable {α : Type*}

/-- Ordered binary trees with labels at the leaves. -/
inductive LTree (α : Type*)
  | leaf (a : α)
  | node (l r : LTree α)
  deriving DecidableEq

namespace LTree

/-- Leaf labels from left to right. -/
def leaves : LTree α → List α
  | leaf a => [a]
  | node l r => l.leaves ++ r.leaves

/-- Equality up to exchanging left and right subtrees: the same rooted tree, drawn differently. -/
def Iso : LTree α → LTree α → Prop
  | leaf a, leaf b => a = b
  | node l r, node l' r' => (Iso l l' ∧ Iso r r') ∨ (Iso l r' ∧ Iso r l')
  | _, _ => False

theorem Iso.refl : ∀ t : LTree α, Iso t t
  | leaf _ => rfl
  | node l r => Or.inl ⟨Iso.refl l, Iso.refl r⟩

theorem Iso.symm : ∀ {s t : LTree α}, Iso s t → Iso t s
  | leaf _, leaf _, h => Eq.symm h
  | node _ _, node _ _, Or.inl ⟨h1, h2⟩ => Or.inl ⟨h1.symm, h2.symm⟩
  | node _ _, node _ _, Or.inr ⟨h1, h2⟩ => Or.inr ⟨h2.symm, h1.symm⟩

theorem Iso.trans : ∀ {s t u : LTree α}, Iso s t → Iso t u → Iso s u
  | leaf _, leaf _, leaf _, h, h' => Eq.trans h h'
  | node _ _, node _ _, node _ _, Or.inl ⟨a, b⟩, Or.inl ⟨c, d⟩ => Or.inl ⟨a.trans c, b.trans d⟩
  | node _ _, node _ _, node _ _, Or.inl ⟨a, b⟩, Or.inr ⟨c, d⟩ => Or.inr ⟨a.trans c, b.trans d⟩
  | node _ _, node _ _, node _ _, Or.inr ⟨a, b⟩, Or.inl ⟨c, d⟩ => Or.inr ⟨a.trans d, b.trans c⟩
  | node _ _, node _ _, node _ _, Or.inr ⟨a, b⟩, Or.inr ⟨c, d⟩ => Or.inl ⟨a.trans d, b.trans c⟩

theorem Iso.leaves_perm : ∀ {s t : LTree α}, Iso s t → s.leaves.Perm t.leaves
  | leaf _, leaf _, h => by rw [show _ = _ from h]
  | node _ _, node _ _, Or.inl ⟨a, b⟩ => a.leaves_perm.append b.leaves_perm
  | node _ _, node _ _, Or.inr ⟨a, b⟩ =>
    (a.leaves_perm.append b.leaves_perm).trans List.perm_append_comm

theorem leaves_length_pos : ∀ t : LTree α, 0 < t.leaves.length
  | leaf _ => by simp [leaves]
  | node l r => by simp only [leaves, List.length_append]; have := leaves_length_pos l; omega

/-- The underlying unlabelled shape. -/
def shape : LTree α → BinaryTree Unit
  | leaf _ => .nil
  | node l r => .node () l.shape r.shape

theorem numNodes_shape : ∀ t : LTree α, t.shape.numNodes + 1 = t.leaves.length
  | leaf _ => by simp [shape, leaves, BinaryTree.numNodes]
  | node l r => by
    have := numNodes_shape l
    have := numNodes_shape r
    simp only [shape, leaves, BinaryTree.numNodes, List.length_append]
    omega

/-- A tree is determined by its shape and its list of leaves. -/
theorem ext_shape : ∀ {s t : LTree α}, s.shape = t.shape → s.leaves = t.leaves → s = t
  | leaf _, leaf _, _, h => by simpa [leaves] using h
  | leaf _, node _ _, h, _ => by simp [shape] at h
  | node _ _, leaf _, h, _ => by simp [shape] at h
  | node l r, node l' r', h, h' => by
    simp only [shape, BinaryTree.node.injEq, true_and] at h
    have hlen : l.leaves.length = l'.leaves.length := by
      rw [← numNodes_shape, ← numNodes_shape, h.1]
    obtain ⟨h1, h2⟩ := List.append_inj h' hlen
    rw [ext_shape h.1 h1, ext_shape h.2 h2]

/-- Every shape can be labelled by every list of the right length. -/
theorem exists_fill : ∀ (s : BinaryTree Unit) (L : List α), s.numNodes + 1 = L.length →
    ∃ t : LTree α, t.shape = s ∧ t.leaves = L
  | .nil, L, h => by
    obtain ⟨a, rfl⟩ := List.length_eq_one_iff.1 (by simpa [BinaryTree.numNodes] using h.symm)
    exact ⟨leaf a, rfl, rfl⟩
  | .node () a b, L, h => by
    simp only [BinaryTree.numNodes] at h
    obtain ⟨t, ht, ht'⟩ := exists_fill a (L.take (a.numNodes + 1)) (by
      rw [List.length_take]; omega)
    obtain ⟨u, hu, hu'⟩ := exists_fill b (L.drop (a.numNodes + 1)) (by
      rw [List.length_drop]; omega)
    exact ⟨node t u, by rw [shape, ht, hu], by rw [leaves, ht', hu', List.take_append_drop]⟩

section classes

variable [DecidableEq α]

/-- All drawings of a tree. -/
def cls : LTree α → Finset (LTree α)
  | leaf a => {leaf a}
  | node l r => (cls l ×ˢ cls r).image (fun p => node p.1 p.2) ∪
      (cls r ×ˢ cls l).image (fun p => node p.1 p.2)

theorem mem_cls : ∀ {s t : LTree α}, t ∈ cls s ↔ Iso s t
  | leaf a, leaf b => by simp [cls, Iso, eq_comm]
  | leaf a, node _ _ => by simp [cls, Iso]
  | node _ _, leaf _ => by simp [cls, Iso]
  | node l r, node l' r' => by
    simp only [cls, mem_union, mem_image, mem_product, Prod.exists, node.injEq, Iso]
    constructor
    · rintro (⟨a, b, ⟨h1, h2⟩, rfl, rfl⟩ | ⟨a, b, ⟨h1, h2⟩, rfl, rfl⟩)
      · exact Or.inl ⟨mem_cls.1 h1, mem_cls.1 h2⟩
      · exact Or.inr ⟨mem_cls.1 h2, mem_cls.1 h1⟩
    · rintro (⟨h1, h2⟩ | ⟨h1, h2⟩)
      · exact Or.inl ⟨_, _, ⟨mem_cls.2 h1, mem_cls.2 h2⟩, rfl, rfl⟩
      · exact Or.inr ⟨_, _, ⟨mem_cls.2 h2, mem_cls.2 h1⟩, rfl, rfl⟩

/-- A tree whose `n` leaves carry distinct labels has `2 ^ (n - 1)` drawings. -/
theorem card_cls : ∀ t : LTree α, t.leaves.Nodup → #(cls t) = 2 ^ (t.leaves.length - 1)
  | leaf a, _ => by simp [cls, leaves]
  | node l r, h => by
    simp only [leaves, List.nodup_append'] at h
    obtain ⟨hl, hr, hd⟩ := h
    have hinj : Function.Injective fun p : LTree α × LTree α => node p.1 p.2 := by
      rintro ⟨a, b⟩ ⟨c, d⟩ h; simpa using h
    have hdisj : Disjoint ((cls l ×ˢ cls r).image fun p => node p.1 p.2)
        ((cls r ×ˢ cls l).image fun p => node p.1 p.2) := by
      rw [disjoint_image hinj, disjoint_product]
      refine Or.inl (disjoint_left.2 fun t h1 h2 => ?_)
      have p1 := (mem_cls.1 h1).leaves_perm
      have p2 := (mem_cls.1 h2).leaves_perm
      obtain ⟨a, ha⟩ := List.length_pos_iff_exists_mem.1 (leaves_length_pos l)
      exact hd ha ((p1.trans p2.symm).mem_iff.1 ha)
    rw [cls, card_union_of_disjoint hdisj, card_image_of_injective _ hinj,
      card_image_of_injective _ hinj, card_product, card_product, card_cls l hl, card_cls r hr,
      leaves, List.length_append]
    have h1 := leaves_length_pos l
    have h2 := leaves_length_pos r
    rw [mul_comm (2 ^ (r.leaves.length - 1)), ← two_mul, ← pow_add, ← pow_succ']
    congr 1; omega

end classes

end LTree

open LTree

/-- Ordered trees whose leaves carry exactly the labels in `S`, each once. -/
abbrev Drawing (S : Finset α) := {t : LTree α // (t.leaves : Multiset α) = S.val}

/-- Two drawings of the same tree. -/
instance drawingSetoid (S : Finset α) : Setoid (Drawing S) where
  r s t := Iso s.1 t.1
  iseqv := ⟨fun t => Iso.refl t.1, Iso.symm, Iso.trans⟩

/-- Rooted binary trees with leaves labelled by `S`, each label used once, without an order on the
children of a node. -/
def Phylogeny (S : Finset α) := Quotient (drawingSetoid S)

/-- The phylogeny shown by a drawing. -/
def toPhylogeny {S : Finset α} (t : Drawing S) : Phylogeny S := Quotient.mk (drawingSetoid S) t

theorem card_drawing [DecidableEq α] (S : Finset α) (hS : S.Nonempty) :
    Finite (Drawing S) ∧ Nat.card (Drawing S) = (#S).factorial * catalan (#S - 1) := by
  let L : Finset (List α) := S.toList.permutations.toFinset
  have hL : ∀ l, l ∈ L ↔ (l : Multiset α) = S.val := fun l => by
    rw [List.mem_toFinset, List.mem_permutations, ← Multiset.coe_eq_coe, Finset.coe_toList]
  have hcard : #L = (#S).factorial := by
    rw [List.toFinset_card_of_nodup (List.nodup_permutations _ S.nodup_toList),
      List.length_permutations, Finset.length_toList]
  have hlen : ∀ l ∈ L, l.length = #S := fun l hl => by
    have := congrArg Multiset.card ((hL l).1 hl); simpa using this
  have hpos := hS.card_pos
  let f : Drawing S → ↥(L ×ˢ BinaryTree.treesOfNumNodesEq (#S - 1)) := fun t =>
    ⟨(t.1.leaves, t.1.shape), mem_product.2 ⟨(hL _).2 t.2, BinaryTree.mem_treesOfNumNodesEq.2 (by
      have := numNodes_shape t.1
      rw [hlen _ ((hL _).2 t.2)] at this
      change t.1.shape.numNodes = _
      omega)⟩⟩
  have hf : Function.Bijective f := by
    constructor
    · intro s t h
      have h := congrArg Subtype.val h
      exact Subtype.ext (ext_shape (congrArg Prod.snd h) (congrArg Prod.fst h))
    · rintro ⟨⟨l, s⟩, h⟩
      obtain ⟨h1, h2⟩ := mem_product.1 h
      have h2 := BinaryTree.mem_treesOfNumNodesEq.1 h2
      obtain ⟨t, rfl, rfl⟩ := exists_fill s l (by rw [hlen l h1]; simp only at h2; omega)
      exact ⟨⟨t, (hL _).1 h1⟩, rfl⟩
  let e := Equiv.ofBijective f hf
  refine ⟨Finite.of_equiv _ e.symm, ?_⟩
  rw [Nat.card_congr e, Nat.card_eq_fintype_card, Fintype.card_coe, card_product, hcard,
    BinaryTree.treesOfNumNodesEq_card_eq_catalan]

/-- Entry 34, **counting phylogenies**: the number of rooted binary trees with `n ≥ 1` labelled leaves
is `(2 n - 3)!!` (for `n = 1` this reads `1`, the empty product). -/
theorem card_phylogeny (S : Finset α) (hS : S.Nonempty) :
    Nat.card (Phylogeny S) = Nat.doubleFactorial (2 * #S - 3) := by
  classical
  obtain ⟨hfin, hcard⟩ := card_drawing S hS
  have : Finite (Phylogeny S) := inferInstanceAs (Finite (Quotient _))
  have : Fintype (Phylogeny S) := Fintype.ofFinite _
  -- every class has `2 ^ (n - 1)` drawings
  have hfib : ∀ q : Phylogeny S,
      Nat.card {t : Drawing S // toPhylogeny t = q} = 2 ^ (#S - 1) := by
    intro q
    induction q using Quotient.inductionOn with | _ t => ?_
    have hn : t.1.leaves.Nodup := by rw [← Multiset.coe_nodup, t.2]; exact S.nodup
    have hl : t.1.leaves.length = #S := by
      have := congrArg Multiset.card t.2; simpa using this
    let e : {s : Drawing S // toPhylogeny s = toPhylogeny t} ≃ ↥(cls t.1) :=
      { toFun := fun s => ⟨s.1.1, mem_cls.2 (Iso.symm (Quotient.exact s.2))⟩
        invFun := fun s => ⟨⟨s.1, by
          exact (Multiset.coe_eq_coe.2 (mem_cls.1 s.2).leaves_perm.symm).trans t.2⟩,
          Quotient.sound (Iso.symm (mem_cls.1 s.2))⟩
        left_inv := fun s => rfl
        right_inv := fun s => rfl }
    refine (Nat.card_congr e).trans ?_
    rw [Nat.card_eq_fintype_card, Fintype.card_coe, card_cls _ hn, hl]
  have h1 : Nat.card (Drawing S) = Nat.card (Phylogeny S) * 2 ^ (#S - 1) := by
    rw [← Nat.card_congr (Equiv.sigmaFiberEquiv (toPhylogeny (S := S))), Nat.card_sigma,
      sum_congr rfl fun q _ => hfib q, sum_const, smul_eq_mul, card_univ, Nat.card_eq_fintype_card]
  -- arithmetic
  obtain ⟨m, hm⟩ : ∃ m, #S = m + 1 := ⟨#S - 1, by have := hS.card_pos; omega⟩
  rw [hcard, hm, Nat.add_sub_cancel, Nat.factorial_succ] at h1
  rw [hm, show 2 * (m + 1) - 3 = 2 * m - 1 by omega]
  have h2 := succ_mul_catalan_eq_centralBinom m
  have h3 : m.factorial * m.factorial * Nat.centralBinom m = (2 * m).factorial := by
    have := Nat.choose_mul_factorial_mul_factorial (show m ≤ 2 * m by omega)
    rw [show 2 * m - m = m by omega] at this
    rw [Nat.centralBinom, ← this]; ring
  have h4 : (2 * m).factorial = 2 ^ m * m.factorial * Nat.doubleFactorial (2 * m - 1) := by
    rcases m with _ | m
    · simp
    · rw [← Nat.doubleFactorial_two_mul, show 2 * (m + 1) = (2 * m + 1) + 1 by ring,
        Nat.factorial_eq_mul_doubleFactorial]
      rfl
  have hf := Nat.factorial_pos m
  refine Nat.eq_of_mul_eq_mul_right (pow_pos (two_pos) m) (Nat.eq_of_mul_eq_mul_left hf ?_)
  rw [← h1]
  calc m.factorial * ((m + 1) * m.factorial * catalan m)
      = m.factorial * m.factorial * ((m + 1) * catalan m) := by ring
    _ = (2 * m).factorial := by rw [h2, h3]
    _ = _ := by rw [h4]; ring

/-- In particular for the labels `1, …, n`. -/
theorem card_phylogeny_fin (n : ℕ) (hn : 1 ≤ n) :
    Nat.card (Phylogeny (univ : Finset (Fin n))) = Nat.doubleFactorial (2 * n - 3) := by
  have : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
  rw [card_phylogeny _ univ_nonempty, card_univ, Fintype.card_fin]

end Discipline.Phylogenies
