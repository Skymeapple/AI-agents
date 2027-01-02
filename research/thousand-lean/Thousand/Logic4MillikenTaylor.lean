import Mathlib.Combinatorics.Hindman
import Mathlib.Data.PNat.Interval
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic

/-! # The Milliken–Taylor theorem -/

open Filter

namespace Thousand.Logic4MillikenTaylor

attribute [local instance] Ultrafilter.add Ultrafilter.addSemigroup

theorem exists_idempotent : ∃ U : Ultrafilter ℕ+, U + U = U ∧ ∀ N : ℕ+, ∀ᶠ x in (U : Filter ℕ+), N < x := by
  obtain ⟨U, hU, -⟩ := Hindman.exists_idempotent_ultrafilter_le_FS (fun _ => 1 : Stream' ℕ+)
  refine ⟨U, hU, fun N => ?_⟩
  by_contra h
  rw [Filter.not_eventually] at h
  have h1 : ∀ᶠ x in U, x ∈ Set.Iic N := by
    refine (Ultrafilter.frequently_iff_eventually.1 h).mono fun x hx => not_lt.1 hx
  obtain ⟨x, hx, hp⟩ := Ultrafilter.eq_pure_of_finite_mem ((Set.finite_Icc 1 N).subset fun x hx => ⟨show (1 : ℕ) ≤ x from x.pos, hx⟩) h1
  have h2 : ∀ᶠ m in (U + U : Ultrafilter ℕ+), m = x := by rw [hU, hp]; exact Filter.mem_pure.2 rfl
  rw [Ultrafilter.eventually_add, hp] at h2
  have h3 : x + x = x := h2
  have := congrArg PNat.val h3
  rw [PNat.add_coe] at this
  have := x.pos
  omega

variable {κ : Type*} [Finite κ] (U : Ultrafilter ℕ+)

theorem exists_lim (f : ℕ+ → κ) : ∃ i, ∀ᶠ x in U, f x = i := by
  obtain ⟨i, -, hi⟩ := Ultrafilter.eq_pure_of_finite_mem (f := U.map f) (Set.toFinite Set.univ) Filter.univ_mem
  refine ⟨i, ?_⟩
  have : {i} ∈ U.map f := by rw [hi]; exact Filter.mem_pure.2 rfl
  exact this

/-- The colour of a list to which `m` more elements are added, in the limit along `U`. -/
noncomputable def col (c : List ℕ+ → κ) : ℕ → List ℕ+ → κ
  | 0, l => c l
  | m + 1, l => (exists_lim U fun x => col c m (l ++ [x])).choose

theorem col_succ (c : List ℕ+ → κ) (m : ℕ) (l : List ℕ+) : ∀ᶠ x in U, col U c m (l ++ [x]) = col U c (m + 1) l :=
  (exists_lim U fun x => col U c m (l ++ [x])).choose_spec

/-- The state of the construction: a list of finished sums and perhaps a sum that can still grow. -/
abbrev State := List ℕ+ × Option ℕ+

/-- The next element `x` keeps the colour. -/
def Good (c : List ℕ+ → κ) (k : ℕ) (i : κ) (l : List ℕ+) (x : ℕ+) : Prop := col U c (k - l.length - 1) (l ++ [x]) = i

/-- The condition on the states. -/
def Inv (c : List ℕ+ → κ) (k : ℕ) (i : κ) : State → Prop
  | (l, none) => l.Pairwise (· < ·) ∧ l.length ≤ k ∧ col U c (k - l.length) l = i
  | (l, some s) => l.Pairwise (· < ·) ∧ l.length < k ∧ (∀ x ∈ l, x < s) ∧ Good U c k i l s ∧ ∀ᶠ y in U, Good U c k i l (s + y)

/-- The states that arise from a state by the new number `a`. -/
def next (k : ℕ) (a : ℕ+) : State → List State
  | (l, none) => if l.length < k then [(l, none), (l, some a), (l ++ [a], none)] else [(l, none)]
  | (l, some s) => [(l, some s), (l, some (s + a)), (l ++ [s + a], none)]

variable {U}

theorem inv_close {c : List ℕ+ → κ} {k : ℕ} {i : κ} {l : List ℕ+} {s : ℕ+} (h : Inv U c k i (l, some s)) : Inv U c k i (l ++ [s], none) := by
  obtain ⟨h1, h2, h3, h4, -⟩ := h
  refine ⟨List.pairwise_append.2 ⟨h1, List.pairwise_singleton _ _, fun x hx y hy => ?_⟩, by simpa using h2, ?_⟩
  · rw [List.mem_singleton.1 hy]; exact h3 x hx
  · rw [List.length_append, List.length_singleton, ← Nat.sub_sub]; exact h4

theorem inv_next (hU : U + U = U) (hU' : ∀ N : ℕ+, ∀ᶠ x in (U : Filter ℕ+), N < x) {c : List ℕ+ → κ} {k : ℕ} {i : κ} (q : State) (hq : Inv U c k i q) :
    ∀ᶠ a in U, ∀ q' ∈ next k a q, Inv U c k i q' := by
  have idem {P : ℕ+ → Prop} (h : ∀ᶠ x in U, P x) : ∀ᶠ x in U, ∀ᶠ y in U, P (x + y) := by
    rw [← Ultrafilter.eventually_add, hU]; exact h
  obtain ⟨l, _ | s⟩ := q
  · by_cases hl : l.length < k
    · obtain ⟨h1, h2, h3⟩ := hq
      have h4 : ∀ᶠ x in U, Good U c k i l x := by
        have := col_succ U c (k - l.length - 1) l
        rw [show k - l.length - 1 + 1 = k - l.length by omega, h3] at this
        exact this
      have h5 : ∀ᶠ x in U, ∀ y ∈ l, y < x := by
        have := (Filter.eventually_all_finite l.finite_toSet).2 fun y _ => hU' y
        exact this
      filter_upwards [h4, idem h4, h5] with a ha1 ha2 ha3
      have h6 : Inv U c k i (l, some a) := ⟨h1, hl, ha3, ha1, ha2⟩
      intro q' hq'
      rw [next, if_pos hl] at hq'
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hq'
      rcases hq' with rfl | rfl | rfl
      · exact ⟨h1, h2, h3⟩
      · exact h6
      · exact inv_close h6
    · refine .of_forall fun a q' hq' => ?_
      rw [next, if_neg hl, List.mem_singleton] at hq'
      rw [hq']; exact hq
  · obtain ⟨h1, h2, h3, h4, h5⟩ := hq
    have h6 := idem h5
    filter_upwards [h5, h6] with a ha1 ha2
    have h7 : Inv U c k i (l, some (s + a)) := ⟨h1, h2, fun x hx => (h3 x hx).trans (PNat.lt_add_right _ _), ha1,
      ha2.mono fun y hy => by rw [add_assoc]; exact hy⟩
    intro q' hq'
    simp only [next, List.mem_cons, List.not_mem_nil, or_false] at hq'
    rcases hq' with rfl | rfl | rfl
    · exact ⟨h1, h2, h3, h4, h5⟩
    · exact h7
    · exact inv_close h7

/-- The construction of the sequence. -/
theorem exists_sequence (hU : U + U = U) (hU' : ∀ N : ℕ+, ∀ᶠ x in (U : Filter ℕ+), N < x) (c : List ℕ+ → κ) (k : ℕ) :
    ∃ (a : ℕ → ℕ+) (F : ℕ → List State), StrictMono a ∧ ([], none) ∈ F 0 ∧ (∀ n, ∀ q ∈ F n, ∀ q' ∈ next k (a n) q, q' ∈ F (n + 1)) ∧
      ∀ n, ∀ q ∈ F n, Inv U c k (col U c k []) q := by
  have hstep (S : {F : List State // ∀ q ∈ F, Inv U c k (col U c k []) q}) (N : ℕ+) :
      ∃ a : ℕ+, N < a ∧ ∀ q ∈ S.1, ∀ q' ∈ next k a q, Inv U c k (col U c k []) q' := by
    have h1 := (Filter.eventually_all_finite (l := (U : Filter ℕ+)) S.1.finite_toSet).2 fun q hq => inv_next hU hU' q (S.2 q hq)
    obtain ⟨a, ha, ha'⟩ := (h1.and (hU' N)).exists
    exact ⟨a, ha', ha⟩
  choose f hf1 hf2 using hstep
  let T := {F : List State // ∀ q ∈ F, Inv U c k (col U c k []) q} × ℕ+
  let st : ℕ → T := fun n => Nat.rec (⟨[([], none)], fun q hq => by
      rw [List.mem_singleton] at hq; subst hq; exact ⟨List.Pairwise.nil, Nat.zero_le _, rfl⟩⟩, 1)
    (fun _ S => (⟨S.1.1.flatMap (next k (f S.1 S.2)), fun q' hq' => by
      obtain ⟨q, hq, h⟩ := List.mem_flatMap.1 hq'
      exact hf2 _ _ q hq q' h⟩, f S.1 S.2)) n
  refine ⟨fun n => f (st n).1 (st n).2, fun n => (st n).1.1, ?_, List.mem_singleton.2 rfl, ?_, fun n => (st n).1.2⟩
  · exact strictMono_nat_of_lt_succ fun n => hf1 (st (n + 1)).1 (st (n + 1)).2
  · intro n q hq q' hq'
    exact List.mem_flatMap.2 ⟨q, hq, hq'⟩

theorem mono_state {a : ℕ → ℕ+} {F : ℕ → List State} {k : ℕ} (hF : ∀ n, ∀ q ∈ F n, ∀ q' ∈ next k (a n) q, q' ∈ F (n + 1))
    {m n : ℕ} (hmn : m ≤ n) {q : State} (hq : q ∈ F m) : q ∈ F n := by
  induction n, hmn using Nat.le_induction with
  | base => exact hq
  | succ n _ ih =>
    refine hF n q ih q ?_
    obtain ⟨l, _ | s⟩ := q
    · rw [next]; split_ifs <;> simp
    · simp [next]

theorem block {a : ℕ → ℕ+} {F : ℕ → List State} {k : ℕ} (hF : ∀ n, ∀ q ∈ F n, ∀ q' ∈ next k (a n) q, q' ∈ F (n + 1))
    {m : ℕ} {l : List ℕ+} (hl : l.length < k) (hq : (l, none) ∈ F m) (β : Finset ℕ) :
    β.Nonempty → (∀ x ∈ β, m ≤ x) → ∃ s : ℕ+, (s : ℕ) = ∑ t ∈ β, (a t : ℕ) ∧
      ∀ n, (∀ x ∈ β, x < n) → (l, some s) ∈ F n ∧ (l ++ [s], none) ∈ F n := by
  induction β using Finset.induction_on_max with
  | empty => intro h; exact absurd h (by simp)
  | insert x γ hx ih =>
    intro _ hm
    have hxγ : x ∉ γ := fun h => lt_irrefl _ (hx x h)
    rcases γ.eq_empty_or_nonempty with rfl | hγ
    · refine ⟨a x, by simp, fun n hn => ?_⟩
      have h1 := hF x _ (mono_state hF (hm x (by simp)) hq)
      have hxn : x + 1 ≤ n := hn x (by simp)
      rw [next, if_pos hl] at h1
      exact ⟨mono_state hF hxn (h1 _ (by simp)), mono_state hF hxn (h1 _ (by simp))⟩
    · obtain ⟨s, hs, h⟩ := ih hγ fun y hy => hm y (Finset.mem_insert_of_mem hy)
      refine ⟨s + a x, by rw [Finset.sum_insert hxγ, PNat.add_coe, hs, add_comm], fun n hn => ?_⟩
      have h1 := hF x _ (h x hx).1
      have hxn : x + 1 ≤ n := hn x (by simp)
      exact ⟨mono_state hF hxn (h1 _ (by simp [next])), mono_state hF hxn (h1 _ (by simp [next]))⟩

theorem blocks {a : ℕ → ℕ+} {F : ℕ → List State} {k : ℕ} (hF : ∀ n, ∀ q ∈ F n, ∀ q' ∈ next k (a n) q, q' ∈ F (n + 1))
    (h0 : ([], none) ∈ F 0) (α : ℕ → Finset ℕ) (hα : ∀ i < k, (α i).Nonempty) (hα' : ∀ i j, i < j → j < k → ∀ x ∈ α i, ∀ y ∈ α j, x < y)
    (j : ℕ) (hj : j ≤ k) : ∃ l : List ℕ+, l.map (↑) = (List.range j).map (fun i => ∑ t ∈ α i, (a t : ℕ)) ∧
      ∀ n, (∀ i < j, ∀ x ∈ α i, x < n) → (l, none) ∈ F n := by
  induction j with
  | zero => exact ⟨[], rfl, fun n _ => mono_state hF (Nat.zero_le n) h0⟩
  | succ j ih =>
    obtain ⟨l, hl, h⟩ := ih (by omega)
    have hlen : l.length = j := by simpa using congrArg List.length hl
    have h1 := h ((α j).min' (hα j (by omega))) fun i hi x hx => hα' i j hi (by omega) x hx _ (Finset.min'_mem _ _)
    obtain ⟨s, hs, h2⟩ := block hF (by omega) h1 (α j) (hα j (by omega)) fun x hx => Finset.min'_le _ _ hx
    refine ⟨l ++ [s], by rw [List.map_append, hl, List.range_succ, List.map_append, List.map_singleton, List.map_singleton, hs],
      fun n hn => (h2 n (hn j (by omega))).2⟩

/-- Q6859648, **Milliken–Taylor theorem**: for every colouring of the `k`-element sets of natural numbers with finitely many
colours there are a colour `i` and an increasing sequence of positive integers `a 0 < a 1 < ...` such that for all finite
non-empty sets `α 0 < α 1 < ... < α (k-1)` of indices (every element of a set is smaller than every element of the next
set) the sums of the `a t` over `t ∈ α j` are `k` different numbers and the set of these sums has the colour `i`. -/
theorem milliken_taylor (k : ℕ) (c : Finset ℕ → κ) : ∃ (i : κ) (a : ℕ → ℕ), StrictMono a ∧ (∀ n, 0 < a n) ∧
    ∀ α : Fin k → Finset ℕ, (∀ j, (α j).Nonempty) → (∀ j j', j < j' → ∀ x ∈ α j, ∀ y ∈ α j', x < y) →
      (Finset.univ.image fun j => ∑ t ∈ α j, a t).card = k ∧ c (Finset.univ.image fun j => ∑ t ∈ α j, a t) = i := by
  classical
  obtain ⟨U, hU, hU'⟩ := exists_idempotent
  let c' : List ℕ+ → κ := fun l => c (l.map (↑) : List ℕ).toFinset
  obtain ⟨a, F, ha, h0, hF, hI⟩ := exists_sequence hU hU' c' k
  refine ⟨col U c' k [], fun n => a n, fun m n h => ha h, fun n => (a n).pos, fun α h1 h2 => ?_⟩
  let α' : ℕ → Finset ℕ := fun i => if h : i < k then α ⟨i, h⟩ else ∅
  have hα (i : ℕ) (h : i < k) : α' i = α ⟨i, h⟩ := dif_pos h
  obtain ⟨l, hl, h3⟩ := blocks hF h0 α' (fun i hi => by rw [hα i hi]; exact h1 _)
    (fun i j hij hj x hx y hy => by
      rw [hα i (hij.trans hj)] at hx; rw [hα j hj] at hy
      exact h2 _ _ hij x hx y hy) k le_rfl
  have hlen : l.length = k := by simpa using congrArg List.length hl
  obtain ⟨N, hN⟩ : ∃ N, ∀ i < k, ∀ x ∈ α' i, x < N := by
    refine ⟨((Finset.range k).biUnion α').sup id + 1, fun i hi x hx => Nat.lt_succ_of_le ?_⟩
    exact Finset.le_sup (f := id) (Finset.mem_biUnion.2 ⟨i, Finset.mem_range.2 hi, hx⟩)
  obtain ⟨h4, -, h5⟩ := hI N _ (h3 N hN)
  rw [hlen, Nat.sub_self] at h5
  have h6 : (l.map (↑) : List ℕ).toFinset = Finset.univ.image fun j => ∑ t ∈ α j, (a t : ℕ) := by
    rw [hl]
    ext x
    simp only [List.mem_toFinset, List.mem_map, List.mem_range, Finset.mem_image, Finset.mem_univ, true_and]
    constructor
    · rintro ⟨i, hi, rfl⟩; exact ⟨⟨i, hi⟩, by rw [hα i hi]⟩
    · rintro ⟨i, rfl⟩; exact ⟨i, i.2, by rw [hα i i.2]⟩
  rw [← h6]
  refine ⟨?_, h5⟩
  rw [List.toFinset_card_of_nodup, List.length_map, hlen]
  exact (h4.imp fun h => ne_of_lt h).map _ fun x y h h' => h (PNat.coe_injective h')

end Thousand.Logic4MillikenTaylor
