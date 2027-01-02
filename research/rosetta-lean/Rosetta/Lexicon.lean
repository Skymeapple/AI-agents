import Rosetta.Grammar
/-!
# From tokens to characters

A `Lexicon` gives each token a word and must prove that the word can be read
back. Text is words separated by spaces.
-/
namespace Rosetta

structure Lexicon where
  word : Tok → List Char
  read : List Char → Option Tok
  read_word : ∀ t, read (word t) = some t
  word_ne : ∀ t, word t ≠ []
  no_space : ∀ t, ' ' ∉ word t

/-! ## Splitting on spaces -/

def join : List (List Char) → List Char
  | [] => []
  | [w] => w
  | w :: ws => w ++ ' ' :: join ws

def split : List Char → List (List Char)
  | [] => [[]]
  | c :: cs =>
    if c = ' ' then [] :: split cs
    else match split cs with
      | [] => [[c]]
      | w :: ws => (c :: w) :: ws

theorem split_word {w : List Char} (h : ' ' ∉ w) : split w = [w] := by
  induction w with
  | nil => rfl
  | cons c cs ih =>
    simp at h
    have : c ≠ ' ' := fun e => h.1 e.symm
    simp [split, this, ih h.2]

theorem split_cons {w r : List Char} (h : ' ' ∉ w) :
    split (w ++ ' ' :: r) = w :: split r := by
  induction w with
  | nil => simp [split]
  | cons c cs ih =>
    simp at h
    have : c ≠ ' ' := fun e => h.1 e.symm
    simp [split, this, ih h.2]

/-- Words of a text; repeated spaces are ignored. -/
def words (s : List Char) : List (List Char) := (split s).filter (· ≠ [])

theorem words_join {ws : List (List Char)} (h : ∀ w ∈ ws, w ≠ [] ∧ ' ' ∉ w) :
    words (join ws) = ws := by
  induction ws with
  | nil => rfl
  | cons w ws ih =>
    have hw := h w (by simp)
    have ih := ih fun v hv => h v (by simp [hv])
    cases ws with
    | nil => simp [join, words, split_word hw.2, hw.1]
    | cons v vs =>
      simp only [words, join, split_cons hw.2] at ih ⊢
      simp only [List.filter_cons, hw.1, ne_eq, not_false_eq_true, decide_true, if_true]
      exact congrArg _ ih

def readAll (L : Lexicon) : List (List Char) → Option (List Tok)
  | [] => some []
  | w :: ws => map2 List.cons (L.read w) (readAll L ws)

def Lexicon.lex (L : Lexicon) (s : List Char) : Option (List Tok) := readAll L (words s)
def Lexicon.unlex (L : Lexicon) (ts : List Tok) : List Char := join (ts.map L.word)

theorem Lexicon.lex_unlex (L : Lexicon) (ts : List Tok) : L.lex (L.unlex ts) = some ts := by
  have h : words (join (ts.map L.word)) = ts.map L.word :=
    words_join (by simp only [List.mem_map]; rintro _ ⟨t, _, rfl⟩; exact ⟨L.word_ne t, L.no_space t⟩)
  rw [lex, unlex, h]
  induction ts with
  | nil => rfl
  | cons t ts ih =>
    have h' : words (join (ts.map L.word)) = ts.map L.word :=
      words_join (by simp only [List.mem_map]; rintro _ ⟨t, _, rfl⟩; exact ⟨L.word_ne t, L.no_space t⟩)
    simp [readAll, L.read_word, ih h', map2]

/-! ## Decimal numerals -/

def dig (d : Nat) : Char := Char.ofNat (48 + d)
def undig (c : Char) : Option Nat :=
  if 48 ≤ c.toNat ∧ c.toNat ≤ 57 then some (c.toNat - 48) else none

theorem undig_dig {d : Nat} (h : d < 10) : undig (dig d) = some d :=
  (by decide : ∀ d : Fin 10, undig (dig d) = some d.val) ⟨d, h⟩

def digitsF : Nat → Nat → List Char
  | 0, _ => []
  | f + 1, n => if n < 10 then [dig n] else digitsF f (n / 10) ++ [dig (n % 10)]

def digits (n : Nat) : List Char := digitsF (n + 1) n

def readAcc : List Char → Nat → Option Nat
  | [], a => some a
  | c :: cs, a => (undig c).bind fun d => readAcc cs (10 * a + d)

def readNat : List Char → Option Nat
  | [] => none
  | cs => readAcc cs 0

theorem readAcc_snoc (l : List Char) {d : Nat} (h : d < 10) (a : Nat) :
    readAcc (l ++ [dig d]) a = (readAcc l a).map fun n => 10 * n + d := by
  induction l generalizing a with
  | nil => simp [readAcc, undig_dig h]
  | cons c cs ih => simp only [List.cons_append, readAcc]; cases undig c <;> simp [ih]

theorem readAcc_digitsF : ∀ f n, n < f → readAcc (digitsF f n) 0 = some n
  | 0, _, h => by omega
  | f + 1, n, h => by
    simp only [digitsF]; split
    · rename_i hn; simp [readAcc, undig_dig hn]
    · rw [readAcc_snoc _ (by omega), readAcc_digitsF f (n / 10) (by omega)]
      simp; omega

/-- Digits are nonempty and each one is a digit. -/
theorem digitsF_cons : ∀ f n, n < f →
    ∃ c cs, digitsF f n = c :: cs ∧ ∀ e ∈ c :: cs, (undig e).isSome
  | 0, _, h => by omega
  | f + 1, n, h => by
    simp only [digitsF]; split
    · rename_i hn; exact ⟨_, _, rfl, by simp [undig_dig hn]⟩
    · obtain ⟨c, cs, e, hc⟩ := digitsF_cons f (n / 10) (by omega)
      refine ⟨c, cs ++ [dig (n % 10)], by simp [e], ?_⟩
      intro x hx
      simp only [← List.cons_append, List.mem_append, List.mem_singleton] at hx
      rcases hx with hx | rfl
      · exact hc x hx
      · simp [undig_dig (Nat.mod_lt n (by decide : 10 > 0))]

theorem digits_cons (n : Nat) :
    ∃ c cs, digits n = c :: cs ∧ ∀ e ∈ c :: cs, (undig e).isSome :=
  digitsF_cons _ n (by omega)

theorem readNat_digits (n : Nat) : readNat (digits n) = some n := by
  have h := readAcc_digitsF (n + 1) n (by omega)
  obtain ⟨c, cs, e, _⟩ := digits_cons n
  rw [digits] at e ⊢; rw [e] at h ⊢; exact h

theorem digits_ne (n : Nat) : digits n ≠ [] := by
  obtain ⟨c, cs, e, _⟩ := digits_cons n; simp [e]

theorem digits_no_space (n : Nat) : ' ' ∉ digits n := by
  obtain ⟨c, cs, e, h⟩ := digits_cons n
  rw [e]; intro hs; exact absurd (h _ hs) (by decide)

/-! ## Lexicons made from a keyword table -/

def binOps : List BinOp := [.add, .mul, .eq, .le, .and, .or, .imp, .iff]

/-- The tokens that are not numbered. -/
def keywords : List Tok :=
  [.lp, .rp, .comma, .tt, .ff, .has, .neg, .all, .ex] ++ binOps.map .op ++ binOps.map .mid

/-- Every token is a keyword or belongs to one of three numbered families. -/
theorem Tok.kinds (t : Tok) :
    t ∈ keywords ∨ (∃ n, t = .var n) ∨ (∃ n, t = .num n) ∨ (∃ n, t = .pred n) := by
  cases t with
  | op o | mid o => left; cases o <;> decide
  | var n | num n | pred n => simp
  | _ => left; decide

def tableWord (kw : Tok → List Char) : Tok → List Char
  | .var n => 'x' :: digits n
  | .num n => digits n
  | .pred n => 'P' :: digits n
  | t => kw t

def tableRead (kw : Tok → List Char) : List Char → Option Tok
  | [] => none
  | c :: cs =>
    if c = 'x' then (readNat cs).map .var
    else if c = 'P' then (readNat cs).map .pred
    else if (undig c).isSome then (readNat (c :: cs)).map .num
    else keywords.find? fun t => kw t == c :: cs

/-- What a keyword table must satisfy; checked by evaluation for each language. -/
def tableOk (kw : Tok → List Char) : Bool :=
  keywords.all fun t =>
    tableRead kw (kw t) == some t && !(kw t).isEmpty && !(kw t).contains ' '

theorem tableWord_kw (kw : Tok → List Char) {t : Tok} (h : t ∈ keywords) :
    tableWord kw t = kw t := by
  cases t <;> first | rfl | (simp [keywords, binOps] at h)

def table (kw : Tok → List Char) (ok : tableOk kw = true) : Lexicon where
  word := tableWord kw
  read := tableRead kw
  read_word t := by
    rcases t.kinds with h | ⟨n, rfl⟩ | ⟨n, rfl⟩ | ⟨n, rfl⟩
    · have := List.all_eq_true.mp ok t h
      simp at this; rw [tableWord_kw kw h]; exact this.1.1
    · simp [tableWord, tableRead, readNat_digits]
    · obtain ⟨c, cs, e, hc⟩ := digits_cons n
      have hc := hc c (by simp)
      have h1 : c ≠ 'x' := by rintro rfl; exact absurd hc (by decide)
      have h2 : c ≠ 'P' := by rintro rfl; exact absurd hc (by decide)
      have hr := readNat_digits n
      simp only [tableWord]
      rw [e] at hr ⊢
      simp [tableRead, h1, h2, hc, hr]
    · simp [tableWord, tableRead, readNat_digits]
  word_ne t := by
    rcases t.kinds with h | ⟨n, rfl⟩ | ⟨n, rfl⟩ | ⟨n, rfl⟩
    · have := List.all_eq_true.mp ok t h
      simp at this; rw [tableWord_kw kw h]; exact this.1.2
    · simp [tableWord]
    · exact digits_ne n
    · simp [tableWord]
  no_space t := by
    rcases t.kinds with h | ⟨n, rfl⟩ | ⟨n, rfl⟩ | ⟨n, rfl⟩
    · have := List.all_eq_true.mp ok t h
      simp at this; rw [tableWord_kw kw h]; exact this.2
    · simp [tableWord, digits_no_space]
    · exact digits_no_space n
    · simp [tableWord, digits_no_space]

/-! ## A lexicon of token ids, the form in which a language model sees text -/

def idOf : Tok → Nat
  | .var n => 25 + 3 * n
  | .num n => 26 + 3 * n
  | .pred n => 27 + 3 * n
  | t => keywords.idxOf t

def ofId (i : Nat) : Option Tok :=
  if i < 25 then keywords[i]?
  else some <| match (i - 25) % 3 with
    | 0 => .var ((i - 25) / 3)
    | 1 => .num ((i - 25) / 3)
    | _ => .pred ((i - 25) / 3)

theorem ofId_idOf (t : Tok) : ofId (idOf t) = some t := by
  cases t with
  | var n =>
    have h : (25 + 3 * n - 25) % 3 = 0 := by omega
    have h' : (25 + 3 * n - 25) / 3 = n := by omega
    simp only [idOf, ofId, h, h', if_neg (by omega : ¬ 25 + 3 * n < 25)]
  | num n =>
    have h : (26 + 3 * n - 25) % 3 = 1 := by omega
    have h' : (26 + 3 * n - 25) / 3 = n := by omega
    simp only [idOf, ofId, h, h', if_neg (by omega : ¬ 26 + 3 * n < 25)]
  | pred n =>
    have h : (27 + 3 * n - 25) % 3 = 2 := by omega
    have h' : (27 + 3 * n - 25) / 3 = n := by omega
    simp only [idOf, ofId, h, h', if_neg (by omega : ¬ 27 + 3 * n < 25)]
  | op o | mid o => cases o <;> decide
  | _ => decide

def idLexicon : Lexicon where
  word t := digits (idOf t)
  read w := (readNat w).bind ofId
  read_word t := by simp [readNat_digits, ofId_idOf]
  word_ne t := digits_ne _
  no_space t := digits_no_space _

end Rosetta
