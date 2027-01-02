import Mathlib.Data.ZMod.Basic
import Mathlib.Data.List.NodupEquivFin
import Mathlib.Data.Finset.Sort
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic

/-! # Rédei's theorem on tournaments -/

open Finset

namespace Thousand.Algebra4Redei

variable {V : Type*} [DecidableEq V]

/-- A tournament: a directed graph without loops with exactly one arc between any two different vertices. -/
structure IsTournament (R : V → V → Prop) : Prop where
  irrefl : ∀ a, ¬ R a a
  total : ∀ a b, a ≠ b → R a b ∨ R b a
  asymm : ∀ a b, R a b → ¬ R b a

/-- The sum over all paths that start at `a` and then run through the `n` elements of `S`, of the product of the weights. -/
def g (D : V → V → ZMod 2) : ℕ → V → Finset V → ZMod 2
  | 0, _, _ => 1
  | n + 1, a, S => ∑ b ∈ S, D a b * g D n b (S.erase b)

/-- The sum over all paths through the elements of `S`. -/
def p (D : V → V → ZMod 2) (S : Finset V) : ZMod 2 := if S = ∅ then 1 else ∑ a ∈ S, g D (#S - 1) a (S.erase a)

theorem g_congr {D D' : V → V → ZMod 2} {n : ℕ} {a : V} {S : Finset V} (ha : a ∉ S) (hn : #S = n)
    (h : ∀ x ∈ insert a S, ∀ y ∈ insert a S, x ≠ y → D x y = D' x y) : g D n a S = g D' n a S := by
  induction n generalizing a S with
  | zero => rfl
  | succ n ih =>
    refine sum_congr rfl fun b hb => ?_
    have hab : a ≠ b := fun h => ha (h ▸ hb)
    rw [h a (mem_insert_self _ _) b (mem_insert_of_mem hb) hab, ih (notMem_erase _ _) (by rw [card_erase_of_mem hb, hn]; rfl)]
    intro x hx y hy
    rw [insert_erase hb] at hx hy
    exact h x (mem_insert_of_mem hx) y (mem_insert_of_mem hy)

theorem p_congr {D D' : V → V → ZMod 2} {S : Finset V} (h : ∀ x ∈ S, ∀ y ∈ S, x ≠ y → D x y = D' x y) : p D S = p D' S := by
  rw [p, p]
  split_ifs with hS
  · rfl
  · exact sum_congr rfl fun a ha => g_congr (notMem_erase _ _) (card_erase_of_mem ha) (by rw [insert_erase ha]; exact h)

theorem g_succ (D : V → V → ZMod 2) {n : ℕ} {S : Finset V} (hn : #S = n + 1) :
    ∑ b ∈ S, g D n b (S.erase b) = p D S := by
  rw [p, if_neg (by rintro rfl; simp at hn), hn]; rfl

/-- Cut the paths at the first place where the constant `1` is taken from the weight `1 + D`. -/
theorem g_compl (D : V → V → ZMod 2) (n : ℕ) (a : V) (S : Finset V) (hn : #S = n) :
    g (fun x y => 1 + D x y) n a S = ∑ T ∈ S.powerset, g D #T a T * p (fun x y => 1 + D x y) (S \ T) := by
  induction n generalizing a S with
  | zero => rw [card_eq_zero] at hn; subst hn; simp [g, p]
  | succ n ih =>
    have h1 : ∑ T ∈ S.powerset, g D #T a T * p (fun x y => 1 + D x y) (S \ T) =
        p (fun x y => 1 + D x y) S + ∑ T ∈ S.powerset.erase ∅, g D #T a T * p (fun x y => 1 + D x y) (S \ T) := by
      rw [← add_sum_erase _ _ (empty_mem_powerset S)]; simp [g]
    rw [h1, ← g_succ _ hn]
    simp only [g, add_mul, one_mul, sum_add_distrib]
    congr 1
    have h2 : ∑ b ∈ S, D a b * g (fun x y => 1 + D x y) n b (S.erase b) =
        ∑ b ∈ S, ∑ T ∈ (S.erase b).powerset, D a b * (g D #T b T * p (fun x y => 1 + D x y) (S.erase b \ T)) :=
      sum_congr rfl fun b hb => by rw [ih b (S.erase b) (by rw [card_erase_of_mem hb, hn]; rfl), mul_sum]
    have h3 : ∑ T ∈ S.powerset.erase ∅, g D #T a T * p (fun x y => 1 + D x y) (S \ T) =
        ∑ T ∈ S.powerset.erase ∅, ∑ b ∈ T, D a b * g D #(T.erase b) b (T.erase b) * p (fun x y => 1 + D x y) (S \ T) := by
      refine sum_congr rfl fun T hT => ?_
      obtain ⟨m, hm⟩ : ∃ m, #T = m + 1 := Nat.exists_eq_succ_of_ne_zero (card_ne_zero.2 (nonempty_iff_ne_empty.2 (ne_of_mem_erase hT)))
      rw [hm, g, sum_mul]
      exact sum_congr rfl fun b hb => by rw [card_erase_of_mem hb, hm]; rfl
    rw [h2, h3, sum_sigma', sum_sigma']
    refine sum_bij' (fun x _ => ⟨insert x.1 x.2, x.1⟩) (fun x _ => ⟨x.2, x.1.erase x.2⟩) ?_ ?_ ?_ ?_ ?_
    · rintro ⟨b, T⟩ h
      simp only [mem_sigma, mem_powerset, mem_erase] at h ⊢
      exact ⟨⟨insert_ne_empty _ _, insert_subset h.1 (h.2.trans (erase_subset _ _))⟩, mem_insert_self _ _⟩
    · rintro ⟨T, b⟩ h
      simp only [mem_sigma, mem_powerset, mem_erase] at h ⊢
      exact ⟨h.1.2 h.2, erase_subset_erase _ h.1.2⟩
    · rintro ⟨b, T⟩ h
      simp only [mem_sigma, mem_powerset] at h
      have : b ∉ T := fun h' => notMem_erase _ _ (h.2 h')
      simp [erase_insert this]
    · rintro ⟨T, b⟩ h
      simp only [mem_sigma] at h
      simp [insert_erase h.2]
    · rintro ⟨b, T⟩ h
      simp only [mem_sigma, mem_powerset] at h
      have hb : b ∉ T := fun h' => notMem_erase _ _ (h.2 h')
      simp only [erase_insert hb]
      rw [mul_assoc]
      congr 3
      ext x; simp only [mem_sdiff, mem_erase, mem_insert]; tauto

/-- The number of paths through all vertices has the same parity for a directed graph and its complement. -/
theorem p_compl (D : V → V → ZMod 2) (S : Finset V) : p (fun x y => 1 + D x y) S = p D S := by
  induction S using Finset.strongInduction with
  | _ S ih =>
  rcases S.eq_empty_or_nonempty with rfl | hS
  · simp [p]
  obtain ⟨n, hn⟩ : ∃ m, #S = m + 1 := Nat.exists_eq_succ_of_ne_zero (card_ne_zero.2 hS)
  have h1 : p (fun x y => 1 + D x y) S = ∑ T ∈ S.powerset.erase ∅, p D T * p (fun x y => 1 + D x y) (S \ T) := by
    rw [← g_succ _ hn, sum_congr rfl fun a ha => g_compl D n a (S.erase a) (by rw [card_erase_of_mem ha, hn]; rfl)]
    have h3 : ∑ T ∈ S.powerset.erase ∅, p D T * p (fun x y => 1 + D x y) (S \ T) =
        ∑ T ∈ S.powerset.erase ∅, ∑ b ∈ T, g D #(T.erase b) b (T.erase b) * p (fun x y => 1 + D x y) (S \ T) := by
      refine sum_congr rfl fun T hT => ?_
      obtain ⟨m, hm⟩ : ∃ m, #T = m + 1 := Nat.exists_eq_succ_of_ne_zero (card_ne_zero.2 (nonempty_iff_ne_empty.2 (ne_of_mem_erase hT)))
      rw [← g_succ _ hm, sum_mul]
      exact sum_congr rfl fun b hb => by rw [card_erase_of_mem hb, hm]; rfl
    rw [h3, sum_sigma', sum_sigma']
    refine sum_bij' (fun x _ => ⟨insert x.1 x.2, x.1⟩) (fun x _ => ⟨x.2, x.1.erase x.2⟩) ?_ ?_ ?_ ?_ ?_
    · rintro ⟨b, T⟩ h
      simp only [mem_sigma, mem_powerset, mem_erase] at h ⊢
      exact ⟨⟨insert_ne_empty _ _, insert_subset h.1 (h.2.trans (erase_subset _ _))⟩, mem_insert_self _ _⟩
    · rintro ⟨T, b⟩ h
      simp only [mem_sigma, mem_powerset, mem_erase] at h ⊢
      exact ⟨h.1.2 h.2, erase_subset_erase _ h.1.2⟩
    · rintro ⟨b, T⟩ h
      simp only [mem_sigma, mem_powerset] at h
      have : b ∉ T := fun h' => notMem_erase _ _ (h.2 h')
      simp [erase_insert this]
    · rintro ⟨T, b⟩ h
      simp only [mem_sigma] at h
      simp [insert_erase h.2]
    · rintro ⟨b, T⟩ h
      simp only [mem_sigma, mem_powerset] at h
      have hb : b ∉ T := fun h' => notMem_erase _ _ (h.2 h')
      simp only [erase_insert hb]
      congr 2
      ext x; simp only [mem_sdiff, mem_erase, mem_insert]; tauto
  rw [h1, ← add_sum_erase _ _ (show S ∈ S.powerset.erase ∅ from mem_erase.2 ⟨hS.ne_empty, mem_powerset_self _⟩)]
  have h2 : ∑ T ∈ (S.powerset.erase ∅).erase S, p D T * p (fun x y => 1 + D x y) (S \ T) = 0 := by
    have hmem (T) (hT : T ∈ (S.powerset.erase ∅).erase S) : T ⊆ S ∧ T ≠ ∅ ∧ T ≠ S := by
      simp only [mem_erase, mem_powerset] at hT; tauto
    have hsd (T) (hT : T ⊆ S ∧ T ≠ ∅ ∧ T ≠ S) : S \ T ⊆ S ∧ S \ T ≠ ∅ ∧ S \ T ≠ S := by
      refine ⟨sdiff_subset, fun h => hT.2.2 (subset_antisymm hT.1 (sdiff_eq_empty_iff_subset.1 h)), fun h => ?_⟩
      obtain ⟨x, hx⟩ := nonempty_iff_ne_empty.2 hT.2.1
      exact (mem_sdiff.1 (h.symm ▸ hT.1 hx)).2 hx
    refine sum_involution (fun T _ => S \ T) ?_ ?_ ?_ ?_
    · intro T hT
      have h := hmem T hT
      have h' := hsd T h
      rw [Finset.sdiff_sdiff_eq_self h.1, ih T (Finset.ssubset_iff_subset_ne.2 ⟨h.1, h.2.2⟩), ih (S \ T) (Finset.ssubset_iff_subset_ne.2 ⟨h'.1, h'.2.2⟩),
        mul_comm (p D (S \ T))]
      exact CharTwo.add_self_eq_zero _
    · intro T hT _ h'
      obtain ⟨x, hx⟩ := nonempty_iff_ne_empty.2 (hmem T hT).2.1
      have := h'.symm ▸ hx
      exact (mem_sdiff.1 this).2 hx
    · intro T hT
      have := hsd T (hmem T hT)
      simp only [mem_erase, mem_powerset]; tauto
    · intro T hT
      exact Finset.sdiff_sdiff_eq_self (hmem T hT).1
  rw [h2, add_zero, Finset.sdiff_self]; simp [p]

/-! ### Changing the direction of an arc -/

/-- `D` with the value `s` at `(x, y)` and `t` at `(y, x)`. -/
def upd (D : V → V → ZMod 2) (x y : V) (s t : ZMod 2) (a b : V) : ZMod 2 :=
  if a = x ∧ b = y then s else if a = y ∧ b = x then t else D a b

theorem g_upd (D : V → V → ZMod 2) {x y : V} (hxy : x ≠ y) (n : ℕ) (a : V) (S : Finset V) (ha : a ∉ S) (hn : #S = n) :
    g (upd D x y 1 0) n a S + g (upd D x y 0 1) n a S = g (upd D x y 0 0) n a S + g (upd D x y 1 1) n a S := by
  induction n generalizing a S with
  | zero => rfl
  | succ n ih =>
    simp only [g, ← sum_add_distrib]
    refine sum_congr rfl fun b hb => ?_
    have hab : a ≠ b := fun h => ha (h ▸ hb)
    have hc (s t s' t' : ZMod 2) (h : a = x ∨ a = y) : g (upd D x y s t) n b (S.erase b) = g (upd D x y s' t') n b (S.erase b) := by
      refine g_congr (notMem_erase _ _) (by rw [card_erase_of_mem hb, hn]; rfl) ?_
      rw [insert_erase hb]
      intro u hu v hv _
      have h1 : u ≠ a := fun h => ha (h ▸ hu)
      have h2 : v ≠ a := fun h => ha (h ▸ hv)
      rcases h with rfl | rfl <;> simp [upd, h1, h2]
    by_cases h1 : a = x ∧ b = y
    · rw [hc 1 0 0 0 (.inl h1.1), hc 0 1 0 0 (.inl h1.1), hc 1 1 0 0 (.inl h1.1)]
      simp [upd, h1]
    · by_cases h2 : a = y ∧ b = x
      · rw [hc 1 0 0 0 (.inr h2.1), hc 0 1 0 0 (.inr h2.1), hc 1 1 0 0 (.inr h2.1)]
        simp [upd, h2, hxy, hxy.symm]
      · simp only [upd, if_neg h1, if_neg h2]
        rw [← mul_add, ← mul_add]
        congr 1
        exact ih b (S.erase b) (notMem_erase _ _) (by rw [card_erase_of_mem hb, hn]; rfl)

theorem p_upd (D : V → V → ZMod 2) {x y : V} (hxy : x ≠ y) (S : Finset V) :
    p (upd D x y 1 0) S + p (upd D x y 0 1) S = p (upd D x y 0 0) S + p (upd D x y 1 1) S := by
  simp only [p]
  split_ifs with hS
  · rfl
  · rw [← sum_add_distrib, ← sum_add_distrib]
    exact sum_congr rfl fun a ha => g_upd D hxy _ a _ (notMem_erase _ _) (card_erase_of_mem ha)

/-! ### Counting lists -/

open Classical in
/-- The paths that start at `a` and then run through the `n` elements of `S`. -/
noncomputable def L (R : V → V → Prop) : ℕ → V → Finset V → Finset (List V)
  | 0, _, _ => {[]}
  | n + 1, a, S => (S.filter (R a)).biUnion fun b => (L R n b (S.erase b)).image (List.cons b)

theorem mem_L (R : V → V → Prop) (n : ℕ) (a : V) (S : Finset V) (hn : #S = n) (l : List V) :
    l ∈ L R n a S ↔ (a :: l).IsChain R ∧ l.Nodup ∧ l.toFinset = S := by
  classical
  induction n generalizing a S l with
  | zero =>
    rw [card_eq_zero] at hn; subst hn
    rw [L, mem_singleton, List.toFinset_eq_empty_iff]
    constructor
    · rintro rfl; simp
    · exact fun h => h.2.2
  | succ n ih =>
    rw [L, mem_biUnion]
    constructor
    · rintro ⟨b, hb, h⟩
      obtain ⟨l, hl, rfl⟩ := mem_image.1 h
      obtain ⟨hb, hR⟩ := mem_filter.1 hb
      obtain ⟨h1, h2, h3⟩ := (ih b (S.erase b) (by rw [card_erase_of_mem hb, hn]; rfl) l).1 hl
      refine ⟨List.isChain_cons_cons.2 ⟨hR, h1⟩, List.nodup_cons.2 ⟨fun h => ?_, h2⟩, ?_⟩
      · exact notMem_erase b S (h3 ▸ List.mem_toFinset.2 h)
      · rw [List.toFinset_cons, h3, insert_erase hb]
    · rintro ⟨h1, h2, h3⟩
      cases l with
      | nil => rw [← h3] at hn; simp at hn
      | cons b l =>
        rw [List.isChain_cons_cons] at h1
        rw [List.nodup_cons] at h2
        have hb : b ∈ S := by rw [← h3]; simp
        refine ⟨b, mem_filter.2 ⟨hb, h1.1⟩, mem_image.2 ⟨l, ?_, rfl⟩⟩
        refine (ih b (S.erase b) (by rw [card_erase_of_mem hb, hn]; rfl) l).2 ⟨h1.2, h2.2, ?_⟩
        rw [← h3, List.toFinset_cons, erase_insert (by simpa using h2.1)]

open Classical in
/-- The weight `1` on the arcs. -/
noncomputable def ind (R : V → V → Prop) (a b : V) : ZMod 2 := if R a b then 1 else 0

theorem card_image_cons (R : V → V → Prop) (F : V → Finset (List V)) (S : Finset V) :
    #(S.biUnion fun b => (F b).image (List.cons b)) = ∑ b ∈ S, #(F b) := by
  rw [card_biUnion]
  · exact sum_congr rfl fun b _ => card_image_of_injective _ (List.cons_injective)
  · intro a _ b _ hab
    refine disjoint_left.2 fun l h1 h2 => hab ?_
    obtain ⟨l1, _, rfl⟩ := mem_image.1 h1
    obtain ⟨l2, _, h⟩ := mem_image.1 h2
    exact (List.cons.inj h).1.symm

theorem card_L (R : V → V → Prop) (n : ℕ) (a : V) (S : Finset V) : (#(L R n a S) : ZMod 2) = g (ind R) n a S := by
  classical
  induction n generalizing a S with
  | zero => simp [L, g]
  | succ n ih =>
    rw [L, card_image_cons R, g, Nat.cast_sum, sum_filter]
    refine sum_congr rfl fun b _ => ?_
    rw [ih, ind]; split_ifs <;> simp

/-- The Hamiltonian paths of a directed graph: the lists that contain every vertex exactly once, with an arc from each
element to the next. -/
def HamPath (R : V → V → Prop) : Set (List V) := {l | l.Nodup ∧ (∀ v, v ∈ l) ∧ l.IsChain R}

variable [Fintype V]

open Classical in
/-- The Hamiltonian paths as a finite set. -/
noncomputable def H (R : V → V → Prop) : Finset (List V) :=
  if Fintype.card V = 0 then {[]} else univ.biUnion fun b => (L R (Fintype.card V - 1) b (univ.erase b)).image (List.cons b)

theorem mem_H (R : V → V → Prop) (l : List V) : l ∈ H R ↔ l ∈ HamPath R := by
  classical
  rw [H]
  split_ifs with h
  · have := Fintype.card_eq_zero_iff.1 h
    have hl : l = [] := List.eq_nil_iff_forall_not_mem.2 fun a => isEmptyElim a
    subst hl
    simp [HamPath]
  · rw [mem_biUnion]
    constructor
    · rintro ⟨b, -, hl⟩
      obtain ⟨l, hl', rfl⟩ := mem_image.1 hl
      obtain ⟨h1, h2, h3⟩ := (mem_L R _ b (univ.erase b) (by rw [card_erase_of_mem (mem_univ _), card_univ]) l).1 hl'
      refine ⟨List.nodup_cons.2 ⟨fun h => ?_, h2⟩, fun v => ?_, h1⟩
      · exact notMem_erase b univ (h3 ▸ List.mem_toFinset.2 h)
      · by_cases hv : v = b
        · simp [hv]
        · have : v ∈ l.toFinset := by rw [h3]; simp [hv]
          exact List.mem_cons_of_mem _ (List.mem_toFinset.1 this)
    · rintro ⟨h1, h2, h3⟩
      cases l with
      | nil => exact absurd (Fintype.card_eq_zero_iff.2 ⟨fun a => by simpa using h2 a⟩) h
      | cons b l =>
        rw [List.nodup_cons] at h1
        refine ⟨b, mem_univ _, mem_image.2 ⟨l, ?_, rfl⟩⟩
        refine (mem_L R _ b _ (by rw [card_erase_of_mem (mem_univ _), card_univ]) l).2 ⟨h3, h1.2, ?_⟩
        ext v
        have := h2 v
        rw [List.mem_cons] at this
        simp only [List.mem_toFinset, mem_erase, mem_univ, and_true]
        exact ⟨fun hv h => h1.1 (h ▸ hv), fun hv => this.resolve_left hv⟩

theorem card_H (R : V → V → Prop) : (#(H R) : ZMod 2) = p (ind R) univ := by
  classical
  rw [H, p]
  by_cases h : Fintype.card V = 0
  · rw [if_pos h, if_pos (by rwa [← card_eq_zero, card_univ])]; simp
  · rw [if_neg h, if_neg (by rwa [← card_eq_zero, card_univ]), card_image_cons R, Nat.cast_sum, card_univ]
    exact sum_congr rfl fun b _ => card_L _ _ _ _

theorem p_swap (R : V → V → Prop) : p (ind fun a b => R b a) univ = p (ind R) univ := by
  rw [← card_H, ← card_H]
  congr 1
  refine card_bij' (fun l _ => l.reverse) (fun l _ => l.reverse) ?_ ?_ (fun _ _ => List.reverse_reverse _) (fun _ _ => List.reverse_reverse _)
  all_goals
    intro l hl
    rw [mem_H] at hl ⊢
    exact ⟨List.nodup_reverse.2 hl.1, fun v => List.mem_reverse.2 (hl.2.1 v), by rw [List.isChain_reverse]; exact hl.2.2⟩

/-- The change of the direction of one arc does not change the parity. -/
theorem parity_flip {R R' : V → V → Prop} (hR : IsTournament R) {x y : V} (hxy : R x y)
    (h1 : R' y x) (h2 : ¬ R' x y) (h3 : ∀ a b, ¬ (a = x ∧ b = y) → ¬ (a = y ∧ b = x) → (R' a b ↔ R a b)) :
    p (ind R') univ = p (ind R) univ := by
  have hne : x ≠ y := fun h => hR.irrefl x (by rw [← h] at hxy; exact hxy)
  have hyx := hR.asymm _ _ hxy
  have e1 : ind R = upd (ind R) x y 1 0 := by
    funext a b; simp only [upd]
    split_ifs with h h'
    · rw [h.1, h.2, ind, if_pos hxy]
    · rw [h'.1, h'.2, ind, if_neg hyx]
    · rfl
  have e2 : ind R' = upd (ind R) x y 0 1 := by
    funext a b; simp only [upd]
    split_ifs with h h'
    · rw [h.1, h.2, ind, if_neg h2]
    · rw [h'.1, h'.2, ind, if_pos h1]
    · have := h3 a b h h'; by_cases h5 : R a b
      · rw [ind, ind, if_pos h5, if_pos (this.2 h5)]
      · rw [ind, ind, if_neg h5, if_neg fun h6 => h5 (this.1 h6)]
  let E : V → V → Prop := fun a b => R a b ∧ ¬ (a = x ∧ b = y)
  have e3 : upd (ind R) x y 0 0 = ind E := by
    funext a b; simp only [upd]
    split_ifs with h h'
    · rw [ind, if_neg fun h1 => h1.2 h]
    · rw [ind, if_neg fun h1 => hyx (by rw [← h'.1, ← h'.2]; exact h1.1)]
    · by_cases h5 : R a b
      · rw [ind, ind, if_pos h5, if_pos ⟨h5, h⟩]
      · rw [ind, ind, if_neg h5, if_neg fun h1 => h5 h1.1]
  have e4 : p (upd (ind R) x y 1 1) univ = p (ind E) univ := by
    rw [← p_swap E, ← p_compl (ind fun a b => E b a)]
    refine p_congr fun a _ b _ hab => ?_
    simp only [upd]
    split_ifs with h h'
    · simp [ind, E, h, hyx]
    · simp [ind, E, h']
    · have h5 : ¬ (b = x ∧ a = y) := fun h => h' ⟨h.2, h.1⟩
      rcases hR.total a b hab with h6 | h6
      · simp [ind, E, h6, hR.asymm _ _ h6]
      · rw [ind, ind, if_neg (hR.asymm _ _ h6), if_pos ⟨h6, h5⟩]; rfl
  have h4 := p_upd (ind R) hne (univ : Finset V)
  rw [← e1, ← e2, e3, e4, CharTwo.add_self_eq_zero] at h4
  exact (CharTwo.add_eq_zero.1 h4).symm

theorem parity [LinearOrder V] (n : ℕ) (R : V → V → Prop) (hR : IsTournament R) (hn : Nat.card {q : V × V // q.1 < q.2 ∧ R q.2 q.1} = n) :
    p (ind R) univ = 1 := by
  classical
  induction n generalizing R with
  | zero =>
    have h0 : IsEmpty {q : V × V // q.1 < q.2 ∧ R q.2 q.1} := (Nat.card_eq_zero.1 hn).resolve_right (fun h => h.not_finite inferInstance)
    have hR' : R = (· < ·) := by
      funext a b
      refine propext ⟨fun h => ?_, fun h => ?_⟩
      · rcases lt_trichotomy a b with h' | rfl | h'
        · exact h'
        · exact absurd h (hR.irrefl _)
        · exact (h0.false ⟨(b, a), h', h⟩).elim
      · exact (hR.total a b h.ne).resolve_right fun h' => h0.false ⟨(a, b), h, h'⟩
    subst hR'
    rw [← card_H]
    have : H (V := V) (· < ·) = {univ.sort (· ≤ ·)} := by
      ext l
      rw [mem_H, mem_singleton]
      constructor
      · rintro ⟨h1, h2, h3⟩
        have h4 : l.Pairwise (· < ·) := List.isChain_iff_pairwise.1 h3
        refine List.Perm.eq_of_pairwise (le := (· ≤ ·)) (fun a b _ _ => le_antisymm) (h4.imp le_of_lt) (pairwise_sort _ _) ?_
        refine (List.perm_ext_iff_of_nodup h1 (sort_nodup _ _)).2 fun a => ?_
        simp [h2 a]
      · rintro rfl
        exact ⟨sort_nodup _ _, fun v => by simp, (sortedLT_sort _).pairwise.isChain⟩
    rw [this]; simp
  | succ n ih =>
    obtain ⟨⟨⟨x, y⟩, hxy, hyx⟩⟩ : Nonempty {q : V × V // q.1 < q.2 ∧ R q.2 q.1} := by
      by_contra h
      rw [not_nonempty_iff] at h
      rw [Nat.card_of_isEmpty] at hn; omega
    simp only at hxy hyx
    let R' : V → V → Prop := fun a b => (a = x ∧ b = y) ∨ (R a b ∧ ¬ (a = y ∧ b = x))
    have h3 (a b) (h1 : ¬ (a = y ∧ b = x)) (h2 : ¬ (a = x ∧ b = y)) : R' a b ↔ R a b :=
      ⟨fun h => (h.resolve_left h2).1, fun h => .inr ⟨h, h1⟩⟩
    have hR' : IsTournament R' := by
      refine ⟨fun a h => ?_, fun a b hab => ?_, fun a b h h' => ?_⟩
      · rcases h with h | h
        · exact hxy.ne (h.1.symm.trans h.2)
        · exact hR.irrefl _ h.1
      · by_cases h1 : a = y ∧ b = x
        · exact .inr (.inl ⟨h1.2, h1.1⟩)
        · by_cases h2 : a = x ∧ b = y
          · exact .inl (.inl h2)
          · exact (hR.total a b hab).imp (fun h => .inr ⟨h, h1⟩) fun h => .inr ⟨h, fun h => h2 ⟨h.2, h.1⟩⟩
      · rcases h with h | h <;> rcases h' with h' | h'
        · exact hxy.ne (h.1.symm.trans h'.2)
        · exact h'.2 ⟨h.2, h.1⟩
        · exact h.2 ⟨h'.2, h'.1⟩
        · exact hR.asymm _ _ h.1 h'.1
    rw [← parity_flip (R' := R') hR hyx (.inl ⟨rfl, rfl⟩) ?_ h3]
    · refine ih R' hR' ?_
      have e : {q : V × V | q.1 < q.2 ∧ R q.2 q.1} = insert (x, y) {q : V × V | q.1 < q.2 ∧ R' q.2 q.1} := by
        ext ⟨a, b⟩
        simp only [Set.mem_ofPred_eq, Set.mem_insert_iff, Prod.mk.injEq]
        by_cases h1 : a = x ∧ b = y
        · simp [h1, hxy, hyx]
        · by_cases h2 : a = y ∧ b = x
          · simp [h2, hxy.not_gt, hxy.ne, hxy.ne']
          · rw [h3 b a (fun h => h1 ⟨h.2, h.1⟩) (fun h => h2 ⟨h.2, h.1⟩)]; simp [h1]
      have h5 : (x, y) ∉ {q : V × V | q.1 < q.2 ∧ R' q.2 q.1} := by
        rintro ⟨-, h⟩
        rcases h with h | h
        · exact hxy.ne h.2
        · exact h.2 ⟨rfl, rfl⟩
      have h6 : Set.ncard {q : V × V | q.1 < q.2 ∧ R q.2 q.1} = n + 1 := hn
      rw [e, Set.ncard_insert_of_notMem h5] at h6
      exact Nat.succ_injective h6
    · rintro (h | h)
      · exact hxy.ne h.2
      · exact h.2 ⟨rfl, rfl⟩

omit [DecidableEq V] in
/-- Q1177508, **Rédei's theorem** on tournaments: every finite tournament has an odd number of Hamiltonian paths. -/
theorem redei (R : V → V → Prop) (hR : IsTournament R) : Odd (HamPath R).ncard := by
  classical
  letI : LinearOrder V := LinearOrder.lift' (Fintype.equivFin V) (Fintype.equivFin V).injective
  have h1 : HamPath R = (H R : Set (List V)) := by ext l; exact (mem_H R l).symm
  rw [h1, Set.ncard_coe_finset, ← ZMod.natCast_eq_one_iff_odd, card_H]
  exact parity _ R hR rfl

omit [DecidableEq V] in
/-- Q1177508, **Rédei's theorem**, weak form: every finite tournament has a Hamiltonian path. -/
theorem redei_exists (R : V → V → Prop) (hR : IsTournament R) : ∃ l : List V, l.Nodup ∧ (∀ v, v ∈ l) ∧ l.IsChain R := by
  have h := (redei R hR).pos
  exact Set.nonempty_of_ncard_ne_zero h.ne'

end Thousand.Algebra4Redei
