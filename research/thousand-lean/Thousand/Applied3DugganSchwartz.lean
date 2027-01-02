import Mathlib.Order.Defs.LinearOrder
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Fintype.Card
import Mathlib.SetTheory.Cardinal.Order
import Mathlib.Tactic

/-! # The Duggan–Schwartz theorem -/

namespace Thousand.DugganSchwartz

variable {I A : Type*}

/-- A profile gives every voter a linear order of the alternatives; larger means better. -/
abbrev Profile (I A : Type*) := I → LinearOrder A

/-- In the order `L`, `a` is worse than `b`. -/
def Worse (L : LinearOrder A) (a b : A) : Prop := L.lt a b

/-- In the order `L`, `a` is worse than `b` or equal to `b`. -/
def AtMost (L : LinearOrder A) (a b : A) : Prop := L.le a b

/-- An optimistic voter `i` with the true preference `P i` can manipulate the rule `V` at `P`: with another ballot `L` the best winner is better
than the best winner for the true ballot. -/
def OptimistManipulable [DecidableEq I] (V : Profile I A → Set A) (P : Profile I A) (i : I) : Prop :=
  ∃ L : LinearOrder A, ∃ y ∈ V (Function.update P i L), ∀ x ∈ V P, Worse (P i) x y

/-- A pessimistic voter `i` with the true preference `P i` can manipulate the rule `V` at `P`: with another ballot `L` the worst winner is better
than the worst winner for the true ballot. -/
def PessimistManipulable [DecidableEq I] (V : Profile I A → Set A) (P : Profile I A) (i : I) : Prop :=
  ∃ L : LinearOrder A, ∃ x ∈ V P, ∀ y ∈ V (Function.update P i L), Worse (P i) x y

open Classical in
/-- A linear order in which alternatives with a larger value of `f` are better. -/
noncomputable def ord (f : A → ℕ) : LinearOrder A :=
  letI : LinearOrder A := linearOrderOfSTO WellOrderingRel
  LinearOrder.lift' (fun a => toLex (f a, a)) fun a b h => (Prod.ext_iff.1 (toLex.injective h)).2

open Classical in
theorem ord_lt {f : A → ℕ} {a b : A} (h : f a < f b) : Worse (ord f) a b := by
  letI : LinearOrder A := linearOrderOfSTO WellOrderingRel
  change toLex (f a, a) < toLex (f b, b)
  exact Prod.Lex.toLex_lt_toLex.2 (.inl h)

theorem not_lt_of_le {L : LinearOrder A} {a b : A} (h : AtMost L a b) : ¬ Worse L b a := fun h' => by
  letI := L; exact not_lt_of_ge (show a ≤ b from h) (show b < a from h')

theorem le_of_not_lt {L : LinearOrder A} {a b : A} (h : ¬ Worse L b a) : AtMost L a b := by
  letI := L; exact not_lt.1 (show ¬ b < a from h)

theorem eq_or_lt {L : LinearOrder A} {a b : A} (h : AtMost L a b) : a = b ∨ Worse L a b := by
  letI := L; exact (show a ≤ b from h).eq_or_lt

theorem asymm {L : LinearOrder A} {a b : A} (h : Worse L a b) : ¬ Worse L b a := by
  letI := L; exact lt_asymm (show a < b from h)

section

variable [DecidableEq I] {V : Profile I A → Set A}

/-- The rule is never manipulable. -/
def Proof (V : Profile I A → Set A) : Prop := ∀ P i, ¬ OptimistManipulable V P i ∧ ¬ PessimistManipulable V P i

theorem Proof.opt (h : Proof V) (P : Profile I A) (i : I) (L : LinearOrder A) {y : A} (hy : y ∈ V (Function.update P i L)) :
    ∃ x ∈ V P, AtMost (P i) y x := by
  by_contra hc
  push Not at hc
  exact (h P i).1 ⟨L, y, hy, fun x hx => by by_contra h'; exact hc x hx (le_of_not_lt h')⟩

theorem Proof.pes (h : Proof V) (P : Profile I A) (i : I) (L : LinearOrder A) {x : A} (hx : x ∈ V P) :
    ∃ y ∈ V (Function.update P i L), AtMost (P i) y x := by
  by_contra hc
  push Not at hc
  exact (h P i).2 ⟨L, x, hx, fun y hy => by by_contra h'; exact hc y hy (le_of_not_lt h')⟩

/-- The same with the new ballot as the true one. -/
theorem Proof.opt' (h : Proof V) (P : Profile I A) (i : I) (L : LinearOrder A) {y : A} (hy : y ∈ V P) :
    ∃ x ∈ V (Function.update P i L), AtMost L y x := by
  have := h.opt (Function.update P i L) i (P i) (y := y) (by simpa using hy)
  simpa using this

theorem Proof.pes' (h : Proof V) (P : Profile I A) (i : I) (L : LinearOrder A) {x : A} (hx : x ∈ V (Function.update P i L)) :
    ∃ y ∈ V P, AtMost L y x := by
  have := h.pes (Function.update P i L) i (P i) hx
  simpa using this

/-- Change the ballots one after the other. -/
theorem walk [Fintype I] (Inv : Profile I A → Prop) {P Q : Profile I A} (hP : Inv P)
    (step : ∀ R i, Inv R → R i = P i → (∀ j, R j = P j ∨ R j = Q j) → Inv (Function.update R i (Q i))) : Inv Q := by
  have key : ∀ s : Finset I, Inv fun j => if j ∈ s then Q j else P j := by
    intro s
    induction s using Finset.induction_on with
    | empty => simpa using hP
    | @insert i s hi ih =>
      have := step _ i ih (by simp [hi]) fun j => by by_cases h : j ∈ s <;> simp [h]
      convert this using 1
      funext j
      by_cases h : j = i
      · subst h; simp
      · simp [h]
  simpa using key Finset.univ

variable [Fintype I]

theorem mono (h : Proof V) (hne : ∀ P, (V P).Nonempty) {P Q : Profile I A} {x : A} (hP : V P = {x})
    (hPQ : ∀ i z, Worse (P i) z x → Worse (Q i) z x) : V Q = {x} := by
  refine walk (fun R => V R = {x}) hP fun R i hR hi _ => ?_
  refine (hne _).subset_singleton_iff.1 fun y hy => ?_
  obtain ⟨x', hx', h1⟩ := h.opt R i _ hy
  rw [hR] at hx'; rw [Set.mem_singleton_iff.1 hx', hi] at h1
  obtain ⟨y', hy', h2⟩ := h.pes' R i _ hy
  rw [hR] at hy'; rw [Set.mem_singleton_iff.1 hy'] at h2
  rcases eq_or_lt h1 with h1 | h1
  · exact h1
  · exact absurd (hPQ i y h1) (not_lt_of_le h2)

/-- `x` is the best alternative of the order `L`. -/
def Top (L : LinearOrder A) (x : A) : Prop := ∀ z, z ≠ x → Worse L z x

/-- The alternatives in `S` are better than all others. -/
def SetTop (L : LinearOrder A) (S : Set A) : Prop := ∀ s ∈ S, ∀ z, z ∉ S → Worse L z s

theorem ne_of_lt' {L : LinearOrder A} {a b : A} (h : Worse L a b) : a ≠ b := by rintro rfl; exact asymm h h

variable (h : Proof V) (hne : ∀ P, (V P).Nonempty) (hs : ∀ x, ∃ P, V P = {x})

include h hne hs

theorem top {Q : Profile I A} {x : A} (hQ : ∀ i, Top (Q i) x) : V Q = {x} := by
  obtain ⟨P, hP⟩ := hs x
  exact mono h hne hP fun i z hz => hQ i z (ne_of_lt' hz)

open Classical in
theorem setTop {Q : Profile I A} {S : Set A} {x : A} (hx : x ∈ S) (hQ : ∀ i, SetTop (Q i) S) : V Q ⊆ S := by
  refine walk (P := fun _ => ord fun z => if z = x then 1 else 0) (fun R => V R ⊆ S) ?_ fun R i hR _ _ y hy => ?_
  · rw [top h hne hs (x := x) fun i z hz => ord_lt (by simp [hz])]; simpa using hx
  · obtain ⟨y', hy', h1⟩ := h.pes' R i _ hy
    by_contra hyS
    exact not_lt_of_le h1 (hQ i y' (hR hy') y hyS)

omit h hne hs in
open Classical in
/-- The voters in `X` have `x` before `y` before all others, the remaining voters `y` before `x` before all others. -/
noncomputable def prof (X : Set I) (x y : A) : Profile I A := fun i =>
  if i ∈ X then ord (fun z => if z = x then 2 else if z = y then 1 else 0) else ord (fun z => if z = y then 2 else if z = x then 1 else 0)

open Classical in
theorem block {X : Set I} {x y : A} (hxy : x ≠ y) (hD : V (prof X x y) = {x}) {P : Profile I A} {S : Set A} (hxS : x ∈ S) (hyS : y ∈ S)
    (hS : ∀ i, SetTop (P i) S) (hX : ∀ i ∈ X, Worse (P i) y x ∧ (Top (P i) x ∨ ∀ s ∈ S, s ≠ y → Worse (P i) y s)) : y ∉ V P := by
  intro hy
  let Q : Profile I A := fun i => if i ∈ X then (if Top (P i) x then P i else
    ord fun z => if z = x then 3 else if z = y then 1 else if z ∈ S then 2 else 0) else
    ord fun z => if z = y then 3 else if z = x then 2 else if z ∈ S then 1 else 0
  have hQS : ∀ i, SetTop (Q i) S := by
    intro i s hs z hz
    have h1 : z ≠ x := fun h => hz (h ▸ hxS)
    have h2 : z ≠ y := fun h => hz (h ▸ hyS)
    simp only [Q]
    split_ifs
    · exact hS i s hs z hz
    · refine ord_lt ?_; simp only [h1, h2, hz, hs, if_true, if_false]; split_ifs <;> norm_num
    · refine ord_lt ?_; simp only [h1, h2, hz, hs, if_true, if_false]; split_ifs <;> norm_num
  have h1 : y ∈ V Q := by
    refine walk (fun R => y ∈ V R) hy fun R i hR hi hj => ?_
    have hS' : V (Function.update R i (Q i)) ⊆ S := by
      refine setTop h hne hs hxS fun j => ?_
      by_cases hji : j = i
      · subst hji; rw [Function.update_self]; exact hQS j
      · rw [Function.update_of_ne hji]
        rcases hj j with h | h <;> rw [h]
        · exact hS j
        · exact hQS j
    by_cases hi' : i ∈ X
    · by_cases ht : Top (P i) x
      · have : Q i = R i := by simp only [Q, if_pos hi', if_pos ht, hi]
        rw [this, Function.update_eq_self]; exact hR
      · obtain ⟨y', hy', h2⟩ := h.pes R i (Q i) hR
        rw [hi] at h2
        by_contra hc
        have h3 : y' ≠ y := by rintro rfl; exact hc hy'
        exact not_lt_of_le h2 (((hX i hi').2.resolve_left ht) y' (hS' hy') h3)
    · obtain ⟨y', hy', h2⟩ := h.opt' R i (Q i) hR
      by_cases h3 : y' = y
      · rwa [h3] at hy'
      · refine absurd (?_ : Worse (Q i) y' y) (not_lt_of_le h2)
        simp only [Q, if_neg hi']
        refine ord_lt ?_; simp only [h3, if_true, if_false]; split_ifs <;> norm_num
  have h2 : V Q = {x} := by
    refine mono h hne hD fun i z hz => ?_
    have hzx := ne_of_lt' hz
    by_cases hi : i ∈ X
    · by_cases ht : Top (P i) x
      · simp only [Q, if_pos hi, if_pos ht]; exact ht z hzx
      · simp only [Q, if_pos hi, if_neg ht]
        refine ord_lt ?_; simp only [hzx, if_true, if_false]; split_ifs <;> norm_num
    · have hzy : z ≠ y := by
        rintro rfl
        simp only [prof, if_neg hi] at hz
        exact asymm hz (ord_lt (by simp [hxy]))
      simp only [Q, if_neg hi]
      refine ord_lt ?_; simp only [hzx, hzy, hxy, if_true, if_false]; split_ifs <;> norm_num
  rw [h2] at h1
  exact hxy (Set.mem_singleton_iff.1 h1).symm

open Classical in
theorem combine {X Y : Set I} {x y z : A} (hxy : x ≠ y) (hyz : y ≠ z) (hxz : x ≠ z) (hX : V (prof X x y) = {x}) (hY : V (prof Y y z) = {y}) :
    V (prof (X ∩ Y) x z) = {x} := by
  let P : Profile I A := fun i =>
    if i ∈ X then (if i ∈ Y then ord fun w => if w = x then 3 else if w = y then 2 else if w = z then 1 else 0
      else ord fun w => if w = z then 3 else if w = x then 2 else if w = y then 1 else 0)
    else (if i ∈ Y then ord fun w => if w = y then 3 else if w = z then 2 else if w = x then 1 else 0
      else ord fun w => if w = z then 3 else if w = y then 2 else if w = x then 1 else 0)
  have hS : ∀ i, SetTop (P i) {x, y, z} := by
    intro i s hs w hw
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff, not_or] at hs hw
    simp only [P]
    rcases hs with rfl | rfl | rfl <;> split_ifs <;> refine ord_lt ?_ <;>
      simp [hw.1, hw.2.1, hw.2.2, hxy, hyz, hxz, hxy.symm, hyz.symm, hxz.symm]
  have h1 : y ∉ V P := block h hne hs hxy hX (S := {x, y, z}) (by simp) (by simp) hS fun i hi => by
    by_cases hi' : i ∈ Y
    · refine ⟨?_, .inl fun w hw => ?_⟩
      · simp only [P, if_pos hi, if_pos hi']; exact ord_lt (by simp [hxy.symm])
      · simp only [P, if_pos hi, if_pos hi']
        refine ord_lt ?_; simp only [hw, if_true, if_false]; split_ifs <;> norm_num
    · refine ⟨?_, .inr fun s hs hsy => ?_⟩
      · simp only [P, if_pos hi, if_neg hi']; exact ord_lt (by simp [hxy.symm, hyz, hxz])
      · simp only [P, if_pos hi, if_neg hi']
        simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hs
        rcases hs with rfl | rfl | rfl
        · exact ord_lt (by simp [hxy.symm, hyz, hxz])
        · exact absurd rfl hsy
        · exact ord_lt (by simp [hxy.symm, hyz])
  have h2 : z ∉ V P := block h hne hs hyz hY (S := {x, y, z}) (by simp) (by simp) hS fun i hi => by
    by_cases hi' : i ∈ X
    · refine ⟨?_, .inr fun s hs hsy => ?_⟩
      · simp only [P, if_pos hi, if_pos hi']; exact ord_lt (by simp [hxy.symm, hyz.symm, hxz.symm])
      · simp only [P, if_pos hi, if_pos hi']
        simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hs
        rcases hs with rfl | rfl | rfl
        · exact ord_lt (by simp [hyz.symm, hxz.symm])
        · exact ord_lt (by simp [hyz.symm, hxz.symm, hxy.symm])
        · exact absurd rfl hsy
    · refine ⟨?_, .inl fun w hw => ?_⟩
      · simp only [P, if_pos hi, if_neg hi']; exact ord_lt (by simp [hyz.symm])
      · simp only [P, if_pos hi, if_neg hi']
        refine ord_lt ?_; simp only [hw, if_true, if_false]; split_ifs <;> norm_num
  have h3 : V P = {x} := by
    refine (hne _).subset_singleton_iff.1 fun w hw => ?_
    rcases setTop h hne hs (S := {x, y, z}) (x := x) (by simp) hS hw with rfl | rfl | rfl
    · rfl
    · exact absurd hw h1
    · exact absurd hw h2
  refine mono h hne h3 fun i w hw => ?_
  have hwx := ne_of_lt' hw
  by_cases hi : i ∈ X ∩ Y
  · simp only [prof, if_pos hi]
    refine ord_lt ?_; simp only [hwx, if_true, if_false]; split_ifs <;> norm_num
  · have hwz : w ≠ z := by
      rintro rfl
      refine asymm hw ?_
      simp only [P]
      split_ifs with h1 h2 h2
      · exact absurd ⟨h1, h2⟩ hi
      all_goals exact ord_lt (by simp [hxy, hyz.symm, hxz])
    simp only [prof, if_neg hi]
    exact ord_lt (by simp [hwx, hwz, hxz])

end

/-- Q3984011, **Duggan–Schwartz theorem**: let there be at least three alternatives and finitely many voters, and let `V` be a voting rule that
chooses a nonempty set of winners for every profile of linear orders. Suppose that every alternative can be the only winner. If no
optimistic voter (who compares sets of winners by their best elements) and no pessimistic voter (who compares them by their worst elements)
can ever manipulate, then some voter is a weak dictator: the top choice of this voter is always among the winners. -/
theorem duggan_schwartz [Fintype I] [DecidableEq I] [Fintype A] (hA : 3 ≤ Fintype.card A) {V : Profile I A → Set A}
    (hne : ∀ P, (V P).Nonempty) (hs : ∀ x, ∃ P, V P = {x}) (hO : ∀ P i, ¬ OptimistManipulable V P i)
    (hP : ∀ P i, ¬ PessimistManipulable V P i) :
    ∃ i, ∀ (P : Profile I A) (x : A), (∀ z, z ≠ x → Worse (P i) z x) → x ∈ V P := by
  classical
  have h : Proof V := fun P i => ⟨hO P i, hP P i⟩
  have third : ∀ a b : A, ∃ c, c ≠ a ∧ c ≠ b := by
    intro a b
    obtain ⟨c, hc⟩ : ∃ c, c ∉ ({a, b} : Finset A) := by
      by_contra hcon
      push Not at hcon
      have h1 : Fintype.card A ≤ ({a, b} : Finset A).card := Finset.card_le_card fun c _ => hcon c
      have := Finset.card_le_two (a := a) (b := b); omega
    exact ⟨c, by simpa using hc⟩
  have all : ∀ {x y : A}, x ≠ y → V (prof Set.univ x y) = {x} := fun {x y} hxy => top h hne hs fun i z hz => by
    simp only [prof, Set.mem_univ, if_true]
    refine ord_lt ?_; simp only [hz, if_true, if_false]; split_ifs <;> norm_num
  have right : ∀ {X : Set I} {x y z : A}, x ≠ y → y ≠ z → x ≠ z → V (prof X x y) = {x} → V (prof X x z) = {x} := by
    intro X x y z h1 h2 h3 h4
    have := combine h hne hs h1 h2 h3 h4 (all h2); rwa [Set.inter_univ] at this
  have left : ∀ {X : Set I} {x y z : A}, x ≠ y → y ≠ z → x ≠ z → V (prof X y z) = {y} → V (prof X x z) = {x} := by
    intro X x y z h1 h2 h3 h4
    have := combine h hne hs h1 h2 h3 (all h1) h4; rwa [Set.univ_inter] at this
  -- a set that is decisive for one pair is decisive for all pairs
  have neutral : ∀ {X : Set I} {x y : A}, x ≠ y → V (prof X x y) = {x} → ∀ {a b : A}, a ≠ b → V (prof X a b) = {a} := by
    intro X x y hxy hX
    have r : ∀ b, x ≠ b → V (prof X x b) = {x} := fun b hb => by
      by_cases hyb : y = b
      · rwa [← hyb]
      · exact right hxy hyb hb hX
    have l : ∀ a b, a ≠ b → x ≠ b → V (prof X a b) = {a} := fun a b hab hb => by
      by_cases hax : a = x
      · rw [hax]; exact r b hb
      · exact left hax hb hab (r b hb)
    intro a b hab
    by_cases hb : x = b
    · subst hb
      obtain ⟨c, hca, hcx⟩ := third a x
      exact right hca.symm hcx hab (l a c hca.symm hcx.symm)
    · exact l a b hab hb
  by_contra hcon
  push Not at hcon
  have hi : ∀ i, ∀ {a b : A}, a ≠ b → V (prof {i}ᶜ a b) = {a} := by
    intro i
    obtain ⟨P, x, hx, hxV⟩ := hcon i
    obtain ⟨y, hyx, -⟩ := third x x
    refine neutral hyx ?_
    let Q : Profile I A := fun j => if j = i then ord fun z => if z = x then 2 else if z = y then 1 else 0 else
      ord fun z => if z = y then 2 else if z = x then 0 else 1
    have h1 : x ∉ V Q := by
      refine walk (fun R => x ∉ V R) hxV fun R j hR hj _ hc => ?_
      by_cases hji : j = i
      · subst hji
        obtain ⟨x', hx', h2⟩ := h.opt R j _ hc
        have h3 : x' ≠ x := by rintro rfl; exact hR hx'
        rw [hj] at h2
        exact not_lt_of_le h2 (hx x' h3)
      · obtain ⟨y', hy', h2⟩ := h.pes' R j _ hc
        have h3 : y' ≠ x := by rintro rfl; exact hR hy'
        refine not_lt_of_le h2 ?_
        simp only [Q, if_neg hji]
        refine ord_lt ?_; simp only [h3, hyx.symm, if_true, if_false]; split_ifs <;> norm_num
    have h2 : V Q = {y} := by
      have h3 : V (Function.update Q i (ord fun z => if z = y then 1 else 0)) = {y} := by
        refine top h hne hs fun j z hz => ?_
        by_cases hji : j = i
        · subst hji; rw [Function.update_self]; exact ord_lt (by simp [hz])
        · rw [Function.update_of_ne hji]; simp only [Q, if_neg hji]
          refine ord_lt ?_; simp only [hz, if_true, if_false]; split_ifs <;> norm_num
      refine (hne _).subset_singleton_iff.1 fun v hv => ?_
      obtain ⟨y', hy', h4⟩ := h.pes Q i (ord fun z => if z = y then 1 else 0) hv
      rw [h3] at hy'; rw [Set.mem_singleton_iff.1 hy'] at h4
      by_contra hvy
      have hvy : v ≠ y := hvy
      have hvx : v ≠ x := by rintro rfl; exact h1 hv
      refine not_lt_of_le h4 ?_
      simp only [Q, if_true]
      exact ord_lt (by simp [hvy, hvx, hyx])
    refine mono h hne h2 fun j z hz => ?_
    have hzy := ne_of_lt' hz
    by_cases hji : j = i
    · subst hji; simpa [Q, prof] using hz
    · simp only [prof, Set.mem_compl_iff, Set.mem_singleton_iff, hji, not_false_eq_true, if_true]
      refine ord_lt ?_; simp only [hzy, if_true, if_false]; split_ifs <;> norm_num
  have hall : ∀ s : Finset I, ∀ {a b : A}, a ≠ b → V (prof {i | i ∉ s} a b) = {a} := by
    intro s
    induction s using Finset.induction_on with
    | empty => intro a b hab; simpa using all hab
    | @insert i s _ ih =>
      intro a b hab
      obtain ⟨c, hca, hcb⟩ := third a b
      have h1 := combine h hne hs hca.symm hcb hab (hi i hca.symm) (ih hcb)
      convert h1 using 3
      ext j; simp
  have hc : 0 < Fintype.card A := by omega
  obtain ⟨a⟩ := Fintype.card_pos_iff.1 hc
  obtain ⟨b, hba, -⟩ := third a a
  have h1 := hall Finset.univ hba.symm
  have h2 : V (prof {i : I | i ∉ Finset.univ} a b) = {b} := top h hne hs fun i z hz => by
    simp only [prof, Finset.mem_univ, not_true_eq_false, Set.setOf_false, Set.mem_empty_iff_false, if_false]
    refine ord_lt ?_; simp only [hz, if_true, if_false]; split_ifs <;> norm_num
  rw [h1] at h2
  exact hba (Set.singleton_eq_singleton_iff.1 h2).symm

end Thousand.DugganSchwartz
