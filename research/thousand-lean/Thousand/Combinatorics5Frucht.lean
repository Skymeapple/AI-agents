import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Data.Set.Card
import Mathlib.Algebra.Order.Group.End
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic

/-! # Frucht's theorem -/

namespace Thousand.Frucht

universe u

open Finset

variable {G : Type*} [Group G] [Fintype G] [DecidableEq G]

/-- The layers of the graph: two special ones and one for every group element. -/
abbrev Layer (G : Type*) := Bool ⊕ G

/-- The adjacency of the graph, where `k` is a numbering of the group. The special layers are `inl false` and `inl true`. -/
def Adj (k : G ≃ Fin (Fintype.card G)) : G × Layer G → G × Layer G → Prop
  | (_, .inl false), (_, .inl false) => False
  | (_, .inl false), (_, .inl true) => True
  | (_, .inl true), (_, .inl false) => True
  | (g, .inl true), (h, .inl true) => g ≠ h
  | (g, .inl false), (h, .inr s) => h = g * s
  | (g, .inr s), (h, .inl false) => g = h * s
  | (g, .inl true), (h, .inr _) => g = h
  | (g, .inr _), (h, .inl true) => g = h
  | (g, .inr s), (h, .inr t) => ¬ (g = h ∧ s = t) ∧ Fintype.card G ≤ (k s).val + (k t).val

/-- A graph with the automorphism group `G` (if `G` has at least two elements). -/
def graph (k : G ≃ Fin (Fintype.card G)) : SimpleGraph (G × Layer G) where
  Adj := Adj k
  symm := ⟨by
    rintro ⟨g, (_ | _) | s⟩ ⟨h, (_ | _) | t⟩ h
    · exact h
    · exact h
    · exact h
    · exact h
    · exact Ne.symm h
    · exact Eq.symm h
    · exact h
    · exact Eq.symm h
    · exact ⟨fun h' => h.1 ⟨h'.1.symm, h'.2.symm⟩, by rw [add_comm]; exact h.2⟩⟩
  loopless := ⟨by rintro ⟨g, (_ | _) | s⟩ <;> simp [Adj]⟩

/-- The degree of the vertices of a layer. -/
def deg (k : G ≃ Fin (Fintype.card G)) : Layer G → ℕ
  | .inl false => 2 * Fintype.card G
  | .inl true => 3 * Fintype.card G - 1
  | .inr s => Fintype.card G * (k s).val + 2 - if Fintype.card G ≤ 2 * (k s).val then 1 else 0

theorem count_ge {n a : ℕ} (h : a < n) : (univ.filter fun i : Fin n => n ≤ a + i.val).card = a := by
  have h1 : (univ.filter fun i : Fin n => n ≤ a + i.val).card = (Ico (n - a) n).card := by
    refine card_bij (fun i _ => i.val) (fun i hi => ?_) (fun i _ j _ h => Fin.ext h) fun b hb => ?_
    · have := (mem_filter.1 hi).2; rw [mem_Ico]; omega
    · rw [mem_Ico] at hb; exact ⟨⟨b, hb.2⟩, mem_filter.2 ⟨mem_univ _, by simp only []; omega⟩, rfl⟩
  rw [h1, Nat.card_Ico]; omega

open Classical in
theorem card_adj (k : G ≃ Fin (Fintype.card G)) (v : G × Layer G) : (univ.filter fun w => Adj k v w).card = deg k v.2 := by
  have split : (univ.filter fun w => Adj k v w).card = ∑ j : Layer G, {h | Adj k v (h, j)}.ncard := by
    simp_rw [card_filter]; rw [Fintype.sum_prod_type_right]
    refine sum_congr rfl fun j _ => ?_
    rw [← card_filter, ← Set.ncard_coe_finset]; congr 1; ext; simp
  have hn : 1 ≤ Fintype.card G := Fintype.card_pos
  have hu : {_h : G | True}.ncard = Fintype.card G := by rw [Set.setOf_true, Set.ncard_univ, Nat.card_eq_fintype_card]
  have hs : ∀ g : G, {h : G | g = h}.ncard = 1 := fun g => by rw [show {h : G | g = h} = {g} by ext; simp [eq_comm], Set.ncard_singleton]
  have hs' : ∀ g : G, {h : G | h = g}.ncard = 1 := fun g => by rw [show {h : G | h = g} = {g} by ext; simp, Set.ncard_singleton]
  have hm : ∀ g s : G, {h : G | g = h * s}.ncard = 1 := fun g s => by rw [show {h : G | g = h * s} = {g * s⁻¹} by ext h; simp [eq_mul_inv_iff_mul_eq, eq_comm], Set.ncard_singleton]
  have hd : ∀ g : G, {h : G | g ≠ h}.ncard + 1 = Fintype.card G := fun g => by
    rw [show {h : G | g ≠ h} = Set.univ \ {g} by ext; simp [eq_comm], Set.ncard_diff_singleton_add_one (Set.mem_univ _), Set.ncard_univ, Nat.card_eq_fintype_card]
  rw [split, Fintype.sum_sum_type, Fintype.sum_bool]
  obtain ⟨g, (_ | _) | s⟩ := v
  · change {h : G | True}.ncard + {h : G | False}.ncard + ∑ s : G, {h : G | h = g * s}.ncard = 2 * Fintype.card G
    simp_rw [hs', hu]
    rw [show {h : G | False} = ∅ by ext; simp]; simp; ring
  · change {h : G | g ≠ h}.ncard + {h : G | True}.ncard + ∑ s : G, {h : G | g = h}.ncard = 3 * Fintype.card G - 1
    simp_rw [hs, hu]
    have := hd g
    rw [sum_const, card_univ, smul_eq_mul, mul_one]; omega
  · change {h : G | g = h}.ncard + {h : G | g = h * s}.ncard + ∑ t : G, {h : G | ¬ (g = h ∧ s = t) ∧ Fintype.card G ≤ (k s).val + (k t).val}.ncard =
      Fintype.card G * (k s).val + 2 - if Fintype.card G ≤ 2 * (k s).val then 1 else 0
    have h3 : ∀ t : G, {h : G | ¬ (g = h ∧ s = t) ∧ Fintype.card G ≤ (k s).val + (k t).val}.ncard + (if t = s then (if Fintype.card G ≤ 2 * (k s).val then 1 else 0) else 0) =
        if Fintype.card G ≤ (k s).val + (k t).val then Fintype.card G else 0 := by
      intro t
      by_cases ht : Fintype.card G ≤ (k s).val + (k t).val
      · by_cases hst : t = s
        · subst hst
          have : {h : G | ¬ (g = h ∧ t = t) ∧ Fintype.card G ≤ (k t).val + (k t).val} = {h | g ≠ h} := by ext; simp [ht]
          rw [this, if_pos rfl, if_pos (by omega), if_pos ht, hd]
        · have : {h : G | ¬ (g = h ∧ s = t) ∧ Fintype.card G ≤ (k s).val + (k t).val} = {h | True} := by ext; simp [ht, Ne.symm hst]
          rw [this, if_neg hst, if_pos ht, hu]; rfl
      · have : {h : G | ¬ (g = h ∧ s = t) ∧ Fintype.card G ≤ (k s).val + (k t).val} = ∅ := by ext; simp [ht]
        rw [this, if_neg ht, Set.ncard_empty]
        by_cases hst : t = s
        · subst hst; rw [if_pos rfl, if_neg (by omega)]
        · rw [if_neg hst]
    have h4 := sum_congr rfl fun (t : G) (_ : t ∈ univ) => h3 t
    rw [sum_add_distrib, sum_ite_eq' univ s, if_pos (mem_univ _), ← sum_filter, sum_const, smul_eq_mul] at h4
    have h5 : (univ.filter fun t => Fintype.card G ≤ (k s).val + (k t).val).card = (k s).val := by
      have : (univ.filter fun t => Fintype.card G ≤ (k s).val + (k t).val).card = (univ.filter fun i : Fin (Fintype.card G) => Fintype.card G ≤ (k s).val + i.val).card :=
        card_equiv k fun t => by simp
      rw [this, count_ge (k s).isLt]
    rw [h5] at h4
    rw [hs, hm, mul_comm (Fintype.card G) (k s).val, ← h4]; omega

/-- The degree of the layer with the number `a`. -/
def degN (n a : ℕ) : ℕ := n * a + 2 - if n ≤ 2 * a then 1 else 0

theorem degN_lt {n a b : ℕ} (hn : 2 ≤ n) (h : a < b) : degN n a < degN n b := by
  have h2 := Nat.mul_le_mul_left n h
  rw [Nat.mul_succ] at h2
  unfold degN; split_ifs <;> omega

theorem degN_ne {n a : ℕ} (hn : 2 ≤ n) (h : a < n) : degN n a ≠ 2 * n ∧ degN n a ≠ 3 * n - 1 := by
  unfold degN
  rcases Nat.lt_or_ge a 4 with h1 | h1
  · interval_cases a <;> constructor <;> split_ifs <;> omega
  · have := Nat.mul_le_mul_left n h1
    constructor <;> split_ifs <;> omega

theorem deg_injective (k : G ≃ Fin (Fintype.card G)) (hn : 2 ≤ Fintype.card G) : Function.Injective (deg k) := by
  have a1 : ∀ s, deg k (.inr s) ≠ deg k (.inl false) := fun s => (degN_ne hn (k s).isLt).1
  have a2 : ∀ s, deg k (.inr s) ≠ deg k (.inl true) := fun s => (degN_ne hn (k s).isLt).2
  have a3 : deg k (.inl false) ≠ deg k (.inl true) := by simp only [deg]; omega
  rintro ((_ | _) | s) ((_ | _) | t) h
  · rfl
  · exact absurd h a3
  · exact absurd h.symm (a1 t)
  · exact absurd h.symm a3
  · rfl
  · exact absurd h.symm (a2 t)
  · exact absurd h (a1 s)
  · exact absurd h (a2 s)
  · rcases lt_trichotomy (k s).val (k t).val with h1 | h1 | h1
    · exact absurd h (degN_lt hn h1).ne
    · rw [k.injective (Fin.ext h1)]
    · exact absurd h (degN_lt hn h1).ne'

/-- The automorphism of the graph that belongs to the group element `a`: the multiplication by `a` from the left. -/
def act (k : G ≃ Fin (Fintype.card G)) (a : G) : graph k ≃g graph k where
  toEquiv := Equiv.prodCongr (Equiv.mulLeft a) (Equiv.refl _)
  map_rel_iff' := by
    rintro ⟨g, (_ | _) | s⟩ ⟨h, (_ | _) | t⟩ <;> simp [graph, Adj, mul_assoc]

theorem act_surjective (k : G ≃ Fin (Fintype.card G)) (hn : 2 ≤ Fintype.card G) : Function.Surjective (act k) := by
  classical
  intro φ
  have hlayer : ∀ v, (φ v).2 = v.2 := by
    intro v
    refine deg_injective k hn ?_
    rw [← card_adj, ← card_adj]
    refine (card_equiv φ.toEquiv fun w => ?_).symm
    simp only [mem_filter, mem_univ, true_and]
    exact (φ.map_rel_iff (a := v) (b := w)).symm
  let π : Layer G → G → G := fun i g => (φ (g, i)).1
  have hφ : ∀ g i, φ (g, i) = (π i g, i) := fun g i => Prod.ext rfl (hlayer _)
  have edge : ∀ g i h j, Adj k (g, i) (h, j) → Adj k (π i g, i) (π j h, j) := by
    intro g i h j hh
    have := (φ.map_rel_iff (a := (g, i)) (b := (h, j))).2 hh
    rw [hφ, hφ] at this; exact this
  have e1 : ∀ s g, π (.inl true) g = π (.inr s) g := fun s g => edge g (.inl true) g (.inr s) rfl
  have e2 : ∀ s g, π (.inr s) (g * s) = π (.inl false) g * s := fun s g => edge g (.inl false) (g * s) (.inr s) rfl
  have e3 : ∀ g, π (.inl false) g = π (.inl true) g := fun g => by have := e2 1 g; rw [mul_one, mul_one, ← e1] at this; exact this.symm
  have e4 : ∀ i g, π i g = π (.inl true) g := by rintro ((_ | _) | s) g; exacts [e3 g, rfl, (e1 s g).symm]
  refine ⟨π (.inl true) 1, ?_⟩
  ext ⟨g, i⟩ : 1
  have := e2 g 1
  rw [one_mul, e4 (.inr g), e4 (.inl false)] at this
  rw [hφ, e4 i g, this]; rfl

/-- Q1424481, **Frucht's theorem**: every finite group is the automorphism group of a finite (undirected, simple) graph. -/
theorem frucht (G : Type u) [Group G] [Finite G] : ∃ (V : Type u) (_ : Fintype V) (Γ : SimpleGraph V), Nonempty (G ≃* (Γ ≃g Γ)) := by
  classical
  haveI := Fintype.ofFinite G
  by_cases hn : 2 ≤ Fintype.card G
  · let k := Fintype.equivFin G
    let f : G →* (graph k ≃g graph k) :=
      { toFun := act k
        map_one' := by ext ⟨g, i⟩ : 1; exact Prod.ext (one_mul g) rfl
        map_mul' := fun a b => by ext ⟨g, i⟩ : 1; exact Prod.ext (mul_assoc a b g) rfl }
    refine ⟨G × Layer G, inferInstance, graph k, ⟨MulEquiv.ofBijective f ⟨fun a b h => ?_, act_surjective k hn⟩⟩⟩
    have := congrArg (fun φ : graph k ≃g graph k => (φ (1, .inl true)).1) h
    change a * 1 = b * 1 at this
    simpa using this
  · haveI : Subsingleton G := Fintype.card_le_one_iff_subsingleton.1 (by omega)
    refine ⟨G, inferInstance, ⊥, ⟨{ toFun := fun _ => 1, invFun := fun _ => 1, left_inv := fun _ => Subsingleton.elim _ _, right_inv := fun φ => ?_, map_mul' := fun _ _ => rfl }⟩⟩
    ext g : 1; exact Subsingleton.elim _ _

end Thousand.Frucht
