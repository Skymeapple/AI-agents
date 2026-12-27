import Rosetta.Syntax
/-!
# One grammar, many word orders

`show` writes an expression as tokens in a chosen word order (`Layout`).
`parse` reads every layout. `parse_show` proves reading undoes writing.
-/
namespace Rosetta

inductive BinOp where
  | add | mul | eq | le | and | or | imp | iff
deriving DecidableEq, Repr

/-- One-sorted syntax tree: what a parser sees before sorts are checked. -/
inductive Exp where
  | var (n : Nat)
  | lit (n : Nat)
  | tt
  | ff
  | neg (a : Exp)
  | pred (k : Nat) (a : Exp)
  | bin (o : BinOp) (a b : Exp)
  | all (x : Nat) (a : Exp)
  | ex (x : Nat) (a : Exp)
deriving DecidableEq, Repr

inductive Tok where
  | lp | rp | comma | tt | ff | has | neg | all | ex
  | op (o : BinOp)
  | mid (o : BinOp)
  | var (n : Nat)
  | num (n : Nat)
  | pred (n : Nat)
deriving DecidableEq, Repr

/-- Where a binary operator goes. -/
inductive Fix where
  /-- `( a op b )` -/
  | between
  /-- `op a mid b`, as in "if a then b" -/
  | around
  /-- `op a b` -/
  | front
deriving DecidableEq, Repr

structure Layout where
  bin : BinOp → Fix
  /-- bracket prefix forms -/
  wrap : Bool
  /-- `( a has P )` instead of `P a` -/
  predLast : Bool

def par (w : Bool) (ts : List Tok) : List Tok :=
  if w then .lp :: (ts ++ [.rp]) else ts

def Exp.show (ly : Layout) : Exp → List Tok
  | .var n => [.var n]
  | .lit n => [.num n]
  | .tt => [.tt]
  | .ff => [.ff]
  | .neg a => par ly.wrap (.neg :: a.show ly)
  | .pred k a =>
      if ly.predLast then .lp :: (a.show ly ++ [.has, .pred k, .rp])
      else par ly.wrap (.pred k :: a.show ly)
  | .bin o a b =>
      match ly.bin o with
      | .between => .lp :: (a.show ly ++ .op o :: (b.show ly ++ [.rp]))
      | .around => par ly.wrap (.op o :: (a.show ly ++ .mid o :: b.show ly))
      | .front => par ly.wrap (.op o :: (a.show ly ++ b.show ly))
  | .all x a => par ly.wrap (.all :: .var x :: .comma :: a.show ly)
  | .ex x a => par ly.wrap (.ex :: .var x :: .comma :: a.show ly)

/-- Drop an optional "then"-like word. -/
def skipMid (o : BinOp) : List Tok → List Tok
  | .mid o' :: ts => if o' = o then ts else .mid o' :: ts
  | ts => ts

/-- Recursive descent with fuel; every call consumes a token. -/
def parse : Nat → List Tok → Option (Exp × List Tok)
  | 0, _ => none
  | _ + 1, [] => none
  | f + 1, t :: ts =>
    match t with
    | .var n => some (.var n, ts)
    | .num n => some (.lit n, ts)
    | .tt => some (.tt, ts)
    | .ff => some (.ff, ts)
    | .neg => (parse f ts).map fun r => (.neg r.1, r.2)
    | .pred k => (parse f ts).map fun r => (.pred k r.1, r.2)
    | .op o =>
        (parse f ts).bind fun r =>
          (parse f (skipMid o r.2)).map fun s => (.bin o r.1 s.1, s.2)
    | .all =>
        match ts with
        | .var x :: .comma :: ts => (parse f ts).map fun r => (.all x r.1, r.2)
        | _ => none
    | .ex =>
        match ts with
        | .var x :: .comma :: ts => (parse f ts).map fun r => (.ex x r.1, r.2)
        | _ => none
    | .lp =>
        (parse f ts).bind fun r =>
          match r.2 with
          | .rp :: rest => some (r.1, rest)
          | .has :: .pred k :: .rp :: rest => some (.pred k r.1, rest)
          | .op o :: rest =>
              (parse f rest).bind fun s =>
                match s.2 with
                | .rp :: rest => some (.bin o r.1 s.1, rest)
                | _ => none
          | _ => none
    | _ => none

/-- No expression begins with a "then"-like word, so `skipMid` is harmless. -/
theorem skipMid_show (ly : Layout) (o : BinOp) (e : Exp) (r : List Tok) :
    skipMid o (e.show ly ++ r) = e.show ly ++ r := by
  cases e with
  | bin p a b => simp only [Exp.show]; cases ly.bin p <;> cases h : ly.wrap <;> simp [par, skipMid]
  | pred k a => simp only [Exp.show]; cases ly.predLast <;> cases h : ly.wrap <;> simp [par, skipMid]
  | _ => simp only [Exp.show]; cases h : ly.wrap <;> simp [par, skipMid]

/-- Bracketing: if a prefix form parses, so does its bracketed version. -/
theorem parse_par {w : Bool} {ts r : List Tok} {e : Exp} {f : Nat}
    (hf : (par w ts).length ≤ f)
    (h : ∀ g r, ts.length ≤ g → parse g (ts ++ r) = some (e, r)) :
    parse f (par w ts ++ r) = some (e, r) := by
  cases w with
  | false => exact h f r (by simpa [par] using hf)
  | true =>
    simp [par] at hf
    obtain ⟨g, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
    simp [par, parse, h g (.rp :: r) (by omega)]

/-- **Reading undoes writing**, for every layout, with any text following. -/
theorem parse_show (ly : Layout) (e : Exp) :
    ∀ f r, (e.show ly).length ≤ f → parse f (e.show ly ++ r) = some (e, r) := by
  induction e with
  | var n | lit n | tt | ff =>
    intro f r hf
    simp [Exp.show] at hf
    obtain ⟨g, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
    simp [Exp.show, parse]
  | neg a ih =>
    intro f r hf
    refine parse_par hf fun g r hg => ?_
    simp at hg
    obtain ⟨g, rfl⟩ : ∃ g', g = g' + 1 := ⟨g - 1, by omega⟩
    simp [parse, ih g r (by omega)]
  | all x a ih | ex x a ih =>
    intro f r hf
    refine parse_par hf fun g r hg => ?_
    simp at hg
    obtain ⟨g, rfl⟩ : ∃ g', g = g' + 1 := ⟨g - 1, by omega⟩
    simp [parse, ih g r (by omega)]
  | pred k a ih =>
    intro f r hf
    simp only [Exp.show] at hf ⊢
    split at hf
    · rename_i hp
      simp at hf
      obtain ⟨g, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
      simp [hp, parse, ih g (.has :: .pred k :: .rp :: r) (by omega)]
    · rename_i hp
      simp only [hp]
      refine parse_par hf fun g r hg => ?_
      simp at hg
      obtain ⟨g, rfl⟩ : ∃ g', g = g' + 1 := ⟨g - 1, by omega⟩
      simp [parse, ih g r (by omega)]
  | bin o a b iha ihb =>
    intro f r hf
    simp only [Exp.show] at hf ⊢
    cases hx : ly.bin o with
    | between =>
      simp [hx] at hf
      obtain ⟨g, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
      simp [parse, iha g (.op o :: (b.show ly ++ .rp :: r)) (by omega),
        ihb g (.rp :: r) (by omega)]
    | around =>
      simp only [hx] at hf
      refine parse_par hf fun g r hg => ?_
      simp at hg
      obtain ⟨g, rfl⟩ : ∃ g', g = g' + 1 := ⟨g - 1, by omega⟩
      simp [parse, iha g (.mid o :: (b.show ly ++ r)) (by omega), skipMid,
        ihb g r (by omega)]
    | front =>
      simp only [hx] at hf
      refine parse_par hf fun g r hg => ?_
      simp at hg
      obtain ⟨g, rfl⟩ : ∃ g', g = g' + 1 := ⟨g - 1, by omega⟩
      simp [parse, iha g (b.show ly ++ r) (by omega), skipMid_show,
        ihb g r (by omega)]

/-- Read a whole token list, leaving nothing over. -/
def parseAll (ts : List Tok) : Option Exp :=
  match parse ts.length ts with
  | some (e, []) => some e
  | _ => none

theorem parseAll_show (ly : Layout) (e : Exp) : parseAll (e.show ly) = some e := by
  have h := parse_show ly e (e.show ly).length [] (Nat.le_refl _)
  simp at h
  simp [parseAll, h]

/-! ## Sort checking -/

def Term.toExp : Term → Exp
  | .var n => .var n
  | .lit n => .lit n
  | .add a b => .bin .add a.toExp b.toExp
  | .mul a b => .bin .mul a.toExp b.toExp

def Form.toExp : Form → Exp
  | .tt => .tt
  | .ff => .ff
  | .eq a b => .bin .eq a.toExp b.toExp
  | .le a b => .bin .le a.toExp b.toExp
  | .pred k a => .pred k a.toExp
  | .neg p => .neg p.toExp
  | .and p q => .bin .and p.toExp q.toExp
  | .or p q => .bin .or p.toExp q.toExp
  | .imp p q => .bin .imp p.toExp q.toExp
  | .iff p q => .bin .iff p.toExp q.toExp
  | .all x p => .all x p.toExp
  | .ex x p => .ex x p.toExp

def map2 {α β γ : Type} (f : α → β → γ) : Option α → Option β → Option γ
  | some a, some b => some (f a b)
  | _, _ => none

def Exp.toTerm : Exp → Option Term
  | .var n => some (.var n)
  | .lit n => some (.lit n)
  | .bin .add a b => map2 .add a.toTerm b.toTerm
  | .bin .mul a b => map2 .mul a.toTerm b.toTerm
  | _ => none

/-- Rejects ill-sorted text such as "(x0 and 1)". -/
def Exp.toForm : Exp → Option Form
  | .tt => some .tt
  | .ff => some .ff
  | .neg a => a.toForm.map .neg
  | .pred k a => a.toTerm.map (.pred k)
  | .bin .eq a b => map2 .eq a.toTerm b.toTerm
  | .bin .le a b => map2 .le a.toTerm b.toTerm
  | .bin .and a b => map2 .and a.toForm b.toForm
  | .bin .or a b => map2 .or a.toForm b.toForm
  | .bin .imp a b => map2 .imp a.toForm b.toForm
  | .bin .iff a b => map2 .iff a.toForm b.toForm
  | .all x a => a.toForm.map (.all x)
  | .ex x a => a.toForm.map (.ex x)
  | _ => none

@[simp] theorem Term.toTerm_toExp (t : Term) : t.toExp.toTerm = some t := by
  induction t <;> simp_all [Term.toExp, Exp.toTerm, map2]

@[simp] theorem Form.toForm_toExp (p : Form) : p.toExp.toForm = some p := by
  induction p <;> simp_all [Form.toExp, Exp.toForm, map2]

end Rosetta
