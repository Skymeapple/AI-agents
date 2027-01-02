import Rosetta.Lexicon
/-!
# Seven surface languages and the translator between them
-/
namespace Rosetta

structure Lang where
  name : String
  layout : Layout
  lexicon : Lexicon

def Lang.write (L : Lang) (p : Form) : String :=
  ⟨L.lexicon.unlex (p.toExp.show L.layout)⟩

def Lang.read (L : Lang) (s : String) : Option Form :=
  (L.lexicon.lex s.data).bind fun ts => (parseAll ts).bind Exp.toForm

/-- Read in one language, write in another. -/
def translate (A B : Lang) (s : String) : Option String := (A.read s).map B.write

/-- What a text says, in a given model: `none` if it is not well formed. -/
def Lang.meaning (L : Lang) (M : Model) (ρ : Nat → M.D) (s : String) : Option Prop :=
  (L.read s).map (Form.eval M ρ)

/-- **Round trip**, at the level of character strings. -/
theorem read_write (L : Lang) (p : Form) : L.read (L.write p) = some p := by
  simp [Lang.read, Lang.write, Lexicon.lex_unlex, parseAll_show]

/-- Unambiguity: different formulas never share a sentence. -/
theorem write_injective (L : Lang) {p q : Form} (h : L.write p = L.write q) : p = q := by
  have := read_write L p
  rw [h, read_write] at this
  exact (Option.some.inj this).symm

/-- Translation is defined on every sentence a language can write. -/
theorem translate_write (A B : Lang) (p : Form) :
    translate A B (A.write p) = some (B.write p) := by
  simp [translate, read_write]

/-- Translation succeeds exactly on the well-formed texts. -/
theorem translate_isSome (A B : Lang) (s : String) :
    (translate A B s).isSome = (A.read s).isSome := by
  simp [translate]

/-- **Meaning is preserved**, for *every* accepted input, however it was
spaced or bracketed, in every model and assignment. -/
theorem translate_meaning (A B : Lang) {s t : String} (h : translate A B s = some t)
    (M : Model) (ρ : Nat → M.D) : B.meaning M ρ t = A.meaning M ρ s := by
  simp only [translate, Option.map_eq_some_iff] at h
  obtain ⟨p, hp, rfl⟩ := h
  simp [Lang.meaning, read_write, hp]

/-- Going through a third language changes nothing. -/
theorem translate_comp (A B C : Lang) (s : String) :
    (translate A B s).bind (translate B C) = translate A C s := by
  cases h : A.read s <;> simp [translate, h, read_write]

/-- There and back gives the canonical form of the original text. -/
theorem translate_back (A B : Lang) (p : Form) :
    (translate A B (A.write p)).bind (translate B A) = some (A.write p) := by
  rw [translate_comp, translate_write]

/-! ## The languages -/

def infixAll : BinOp → Fix := fun _ => .between

/-- Arithmetic between its operands, connectives around theirs. -/
def spoken : BinOp → Fix
  | .add | .mul | .eq | .le => .between
  | _ => .around

private def kw (f : Tok → String) (t : Tok) : List Char := (f t).data

/-- Unused "then"-words still need distinct names, so that the table is injective. -/
private def midName : BinOp → String
  | .add => "_add" | .mul => "_mul" | .eq => "_eq" | .le => "_le"
  | .and => "_and" | .or => "_or" | .imp => "_imp" | .iff => "_iff"

def zhWord : Tok → String
  | .lp => "(" | .rp => ")" | .comma => "，" | .tt => "真" | .ff => "假"
  | .has => "满足" | .neg => "并非" | .all => "对任意" | .ex => "存在某个"
  | .op .add => "加" | .op .mul => "乘" | .op .eq => "等于" | .op .le => "不大于"
  | .op .and => "既有" | .op .or => "或者" | .op .imp => "如果" | .op .iff => "命题"
  | .mid .and => "又有" | .mid .or => "或" | .mid .imp => "那么" | .mid .iff => "等价于"
  | .mid o => midName o
  | _ => ""

def enWord : Tok → String
  | .lp => "(" | .rp => ")" | .comma => "," | .tt => "truth" | .ff => "falsity"
  | .has => "satisfies" | .neg => "not" | .all => "for-all" | .ex => "for-some"
  | .op .add => "plus" | .op .mul => "times" | .op .eq => "equals" | .op .le => "is-at-most"
  | .op .and => "both" | .op .or => "either" | .op .imp => "if" | .op .iff => "equivalently"
  | .mid .and => "and" | .mid .or => "or" | .mid .imp => "then" | .mid .iff => "as"
  | .mid o => midName o
  | _ => ""

def mathWord : Tok → String
  | .lp => "(" | .rp => ")" | .comma => "," | .tt => "⊤" | .ff => "⊥"
  | .has => "∈" | .neg => "¬" | .all => "∀" | .ex => "∃"
  | .op .add => "+" | .op .mul => "·" | .op .eq => "=" | .op .le => "≤"
  | .op .and => "∧" | .op .or => "∨" | .op .imp => "⇒" | .op .iff => "⇔"
  | .mid o => midName o
  | _ => ""

def latexWord : Tok → String
  | .lp => "(" | .rp => ")" | .comma => "," | .tt => "\\top" | .ff => "\\bot"
  | .has => "\\in" | .neg => "\\neg" | .all => "\\forall" | .ex => "\\exists"
  | .op .add => "+" | .op .mul => "\\cdot" | .op .eq => "=" | .op .le => "\\leq"
  | .op .and => "\\wedge" | .op .or => "\\vee" | .op .imp => "\\Rightarrow"
  | .op .iff => "\\Leftrightarrow"
  | .mid o => midName o
  | _ => ""

def logicWord : Tok → String
  | .lp => "(" | .rp => ")" | .comma => "." | .tt => "true" | .ff => "false"
  | .has => "in" | .neg => "not" | .all => "forall" | .ex => "exists"
  | .op .add => "+" | .op .mul => "*" | .op .eq => "=" | .op .le => "<="
  | .op .and => "and" | .op .or => "or" | .op .imp => "=>" | .op .iff => "iff"
  | .mid o => midName o
  | _ => ""

/-- Words that Lean's own parser accepts; `:Nat,` fixes the domain. -/
def leanWord : Tok → String
  | .lp => "(" | .rp => ")" | .comma => ":Nat," | .tt => "True" | .ff => "False"
  | .has => "|>" | .neg => "¬" | .all => "∀" | .ex => "∃"
  | .op .add => "+" | .op .mul => "*" | .op .eq => "=" | .op .le => "≤"
  | .op .and => "∧" | .op .or => "∨" | .op .imp => "→" | .op .iff => "↔"
  | .mid o => midName o
  | _ => ""

set_option maxRecDepth 20000

def zh : Lang := ⟨"zh", ⟨spoken, false, true⟩, table (kw zhWord) (by decide +kernel)⟩
def en : Lang := ⟨"en", ⟨spoken, false, true⟩, table (kw enWord) (by decide +kernel)⟩
def math : Lang := ⟨"math", ⟨infixAll, true, true⟩, table (kw mathWord) (by decide +kernel)⟩
def latex : Lang := ⟨"latex", ⟨infixAll, true, true⟩, table (kw latexWord) (by decide +kernel)⟩
/-- Prefix notation in the style of Lisp and SMT-LIB. -/
def logic : Lang :=
  ⟨"logic", ⟨fun _ => .front, true, false⟩, table (kw logicWord) (by decide +kernel)⟩
def lean : Lang := ⟨"lean", ⟨infixAll, true, false⟩, table (kw leanWord) (by decide +kernel)⟩
/-- Bracket-free prefix order, written as integer token ids. -/
def tokens : Lang := ⟨"tokens", ⟨fun _ => .front, false, false⟩, idLexicon⟩

def langs : List Lang := [zh, en, math, latex, logic, lean, tokens]

end Rosetta
