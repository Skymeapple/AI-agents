import Mathlib

/-! # Hoare logic for a while language: soundness and relative completeness (75) -/

namespace Discipline.Hoare

variable {V : Type*} [DecidableEq V]

/-- Arithmetic expressions over the program variables `V`. -/
inductive AExp (V : Type*)
  | const (n : ℤ)
  | var (x : V)
  | add (a b : AExp V)
  | sub (a b : AExp V)
  | mul (a b : AExp V)

/-- Boolean expressions. -/
inductive BExp (V : Type*)
  | tt
  | eq (a b : AExp V)
  | le (a b : AExp V)
  | not (b : BExp V)
  | and (b c : BExp V)

/-- Programs. -/
inductive Com (V : Type*)
  | skip
  | assign (x : V) (a : AExp V)
  | seq (c d : Com V)
  | ite (b : BExp V) (c d : Com V)
  | loop (b : BExp V) (c : Com V)

/-- A state assigns an integer to each variable. -/
abbrev State (V : Type*) := V → ℤ

omit [DecidableEq V] in
/-- The value of an arithmetic expression. -/
def AExp.eval (s : State V) : AExp V → ℤ
  | const n => n
  | var x => s x
  | add a b => a.eval s + b.eval s
  | sub a b => a.eval s - b.eval s
  | mul a b => a.eval s * b.eval s

/-- The truth of a boolean expression. -/
def BExp.holds (s : State V) : BExp V → Prop
  | tt => True
  | eq a b => a.eval s = b.eval s
  | le a b => a.eval s ≤ b.eval s
  | not b => ¬ b.holds s
  | and b c => b.holds s ∧ c.holds s

/-- `Exec c s t`: the program `c`, started in the state `s`, ends in the state `t`. -/
inductive Exec : Com V → State V → State V → Prop
  | skip {s} : Exec .skip s s
  | assign {x a s} : Exec (.assign x a) s (Function.update s x (a.eval s))
  | seq {c d s t u} : Exec c s t → Exec d t u → Exec (.seq c d) s u
  | iteT {b c d s t} : b.holds s → Exec c s t → Exec (.ite b c d) s t
  | iteF {b c d s t} : ¬ b.holds s → Exec d s t → Exec (.ite b c d) s t
  | loopT {b c s t u} : b.holds s → Exec c s t → Exec (.loop b c) t u → Exec (.loop b c) s u
  | loopF {b c s} : ¬ b.holds s → Exec (.loop b c) s s

/-- Assertions are identified with the sets of states that they describe. -/
abbrev Assertion (V : Type*) := State V → Prop

/-- Validity of `{P} c {Q}` for partial correctness: if `c` is started in a state with `P` and ends, then
`Q` holds at the end. -/
def Valid (P : Assertion V) (c : Com V) (Q : Assertion V) : Prop := ∀ s t, P s → Exec c s t → Q t

/-- Derivability in **Hoare logic** with assertions from the language `L`. The rule of consequence may use
every true implication between assertions of `L`; this is what "relative" refers to. -/
inductive Triple (L : Set (Assertion V)) : Assertion V → Com V → Assertion V → Prop
  | skip {P} : P ∈ L → Triple L P .skip P
  | assign {x a Q} : (fun s => Q (Function.update s x (a.eval s))) ∈ L → Q ∈ L →
      Triple L (fun s => Q (Function.update s x (a.eval s))) (.assign x a) Q
  | seq {P Q R c d} : Triple L P c Q → Triple L Q d R → Triple L P (.seq c d) R
  | ite {P Q b c d} : P ∈ L → Triple L (fun s => P s ∧ b.holds s) c Q →
      Triple L (fun s => P s ∧ ¬ b.holds s) d Q → Triple L P (.ite b c d) Q
  | loop {P b c} : P ∈ L → (fun s => P s ∧ ¬ b.holds s) ∈ L →
      Triple L (fun s => P s ∧ b.holds s) c P → Triple L P (.loop b c) fun s => P s ∧ ¬ b.holds s
  | conseq {P P' Q Q' c} : P' ∈ L → Q' ∈ L → (∀ s, P' s → P s) → Triple L P c Q → (∀ s, Q s → Q' s) →
      Triple L P' c Q'

/-- Entry 75, **soundness of Hoare logic**: derivable triples are valid. -/
theorem Triple.sound {L : Set (Assertion V)} {P Q : Assertion V} {c : Com V} (h : Triple L P c Q) :
    Valid P c Q := by
  induction h with
  | skip => intro s t hP he; cases he; exact hP
  | assign => intro s t hP he; cases he; exact hP
  | seq _ _ ih1 ih2 => intro s t hP he; cases he with | seq h1 h2 => exact ih2 _ _ (ih1 _ _ hP h1) h2
  | ite _ _ _ ih1 ih2 =>
    intro s t hP he
    cases he with
    | iteT hb h => exact ih1 _ _ ⟨hP, hb⟩ h
    | iteF hb h => exact ih2 _ _ ⟨hP, hb⟩ h
  | @loop P b c _ _ _ ih =>
    intro s t hP he
    generalize hc : Com.loop b c = w at he
    induction he with
    | loopT hb h1 _ _ ih2 => cases hc; exact ih2 (ih _ _ ⟨hP, hb⟩ h1) rfl
    | loopF hb => cases hc; exact ⟨hP, hb⟩
    | _ => cases hc
  | conseq _ _ h1 _ h2 ih => exact fun s t hP he => h2 _ (ih s t (h1 _ hP) he)

/-- The weakest liberal precondition. -/
def wlp (c : Com V) (Q : Assertion V) : Assertion V := fun s => ∀ t, Exec c s t → Q t

/-- The assertion language `L` is **expressive** in the sense of Cook: it contains the weakest liberal
precondition of each program for each of its assertions, and it is closed under conjunction with tests
and their negations. -/
structure Expressive (L : Set (Assertion V)) : Prop where
  wlp_mem : ∀ c, ∀ Q ∈ L, wlp c Q ∈ L
  and_mem : ∀ P ∈ L, ∀ b : BExp V, (fun s => P s ∧ b.holds s) ∈ L

theorem triple_wlp {L : Set (Assertion V)} (hL : Expressive L) (c : Com V) :
    ∀ Q ∈ L, Triple L (wlp c Q) c Q := by
  induction c with
  | skip => exact fun Q hQ => .conseq (hL.wlp_mem _ _ hQ) hQ (fun s h => h s .skip) (.skip hQ) fun _ h => h
  | assign x a =>
    intro Q hQ
    have e : wlp (.assign x a) Q = fun s => Q (Function.update s x (a.eval s)) := by
      funext s
      exact propext ⟨fun h => h _ .assign, fun h t ht => by cases ht; exact h⟩
    have := hL.wlp_mem (.assign x a) Q hQ
    rw [e] at this ⊢
    exact .assign this hQ
  | seq c d ihc ihd =>
    intro Q hQ
    have hd := hL.wlp_mem d Q hQ
    exact .seq (.conseq (hL.wlp_mem _ _ hQ) hd (fun s h t ht u hu => h u (.seq ht hu)) (ihc _ hd)
      fun _ h => h) (ihd Q hQ)
  | ite b c d ihc ihd =>
    intro Q hQ
    have hP := hL.wlp_mem (.ite b c d) Q hQ
    exact .ite hP
      (.conseq (hL.and_mem _ hP b) hQ (fun s h t ht => h.1 t (.iteT h.2 ht)) (ihc Q hQ) fun _ h => h)
      (.conseq (hL.and_mem _ hP (.not b)) hQ (fun s h t ht => h.1 t (.iteF h.2 ht)) (ihd Q hQ)
        fun _ h => h)
  | loop b c ih =>
    intro Q hQ
    have hP := hL.wlp_mem (.loop b c) Q hQ
    refine .conseq hP hQ (fun _ h => h) (.loop hP (hL.and_mem _ hP (.not b)) ?_)
      fun s h => h.1 s (.loopF h.2)
    exact .conseq (hL.and_mem _ hP b) hP (fun s h t ht u hu => h.1 u (.loopT h.2 ht hu)) (ih _ hP)
      fun _ h => h

/-- Entry 75, **relative completeness of Hoare logic** (Cook): over an expressive assertion language, each
valid triple can be derived, given all true implications between assertions. -/
theorem relative_completeness {L : Set (Assertion V)} (hL : Expressive L) {P Q : Assertion V}
    {c : Com V} (hP : P ∈ L) (hQ : Q ∈ L) (h : Valid P c Q) : Triple L P c Q :=
  .conseq hP hQ (fun s hs t ht => h s t hs ht) (triple_wlp hL c Q hQ) fun _ h => h

/-- The language of all assertions is expressive. -/
theorem expressive_univ : Expressive (Set.univ : Set (Assertion V)) :=
  ⟨fun _ _ _ => trivial, fun _ _ _ => trivial⟩

/-- Entry 75, **soundness and completeness** when every set of states is an assertion. -/
theorem triple_iff_valid {P Q : Assertion V} {c : Com V} : Triple Set.univ P c Q ↔ Valid P c Q :=
  ⟨Triple.sound, relative_completeness expressive_univ trivial trivial⟩

end Discipline.Hoare
