/-!
# A structural model of EU legal acts

Each act is reduced to the parts a kernel can check: article numbers, paragraph
numbers, cross-references, citations, defined terms and dates. The *meaning* of
the provisions is not modelled.

For every property there is a proposition, a Boolean checker, and a proof that
the two agree, so a kernel-checked verdict of `fail` is a refutation of the
proposition and not just a script's opinion.
-/
namespace EULaw

/-- Known acts: a search tree from act key to adoption date (`yyyymmdd`). -/
inductive Registry where
  | nil
  | node (l : Registry) (key adopted : Nat) (r : Registry)

/-- Lookup, written with the recursor so the kernel only unfolds one path. -/
noncomputable def Registry.find (t : Registry) (x : Nat) : Option Nat :=
  Registry.rec (motive := fun _ => Option Nat) none
    (fun _ k d _ fl fr => cond (Nat.blt x k) fl (cond (Nat.blt k x) fr (some d))) t

/-- Structure of one act. Dates are `yyyymmdd`; `0` means not recorded. -/
structure Act where
  key : Nat
  adopted : Nat
  signed : Nat
  /-- earliest and latest entry-into-force dates recorded for the act -/
  forceFirst : Nat
  forceLast : Nat
  validUntil : Nat
  /-- number of each article in order; an inserted `5a` is `5 * 100 + 1` -/
  articles : List Nat
  /-- numbered paragraphs of each article, aligned with `articles` -/
  paragraphs : List (List Nat)
  /-- numbered paragraphs *or points* of each article: what `Article n(m)` can name -/
  units : List (List Nat)
  /-- internal cross-references `(article, paragraph)`; paragraph `0` = whole article -/
  refs : List (Nat × Nat)
  cites : List Nat
  /-- defined terms of each defining article, as interned identifiers -/
  terms : List (List Nat)

/-! ## Propositions -/

/-- `l` is `n, n+1, n+2, …`, in units of 100. -/
def Consecutive : Nat → List Nat → Prop
  | _, [] => True
  | n, x :: xs => x = n * 100 ∧ Consecutive (n + 1) xs

/-- Outline numbering. The stack holds the open levels: each number starts a new
level at 1, or continues an open level by one (closing the levels inside it). -/
def pop (x : Nat) : List Nat → Option (List Nat)
  | [] => none
  | t :: ts => if x = t + 1 then some (x :: ts) else pop x ts

def Outline : List Nat → List Nat → Prop
  | _, [] => True
  | st, x :: xs =>
    match pop x st with
    | some st' => Outline st' xs
    | none => x = 1 ∧ Outline (1 :: st) xs

def unitsOf (a : Act) (n : Nat) : List Nat :=
  go a.articles a.units
where
  go : List Nat → List (List Nat) → List Nat
    | x :: xs, p :: ps => if x = n * 100 then p else go xs ps
    | _, _ => []

def ArticlesConsecutive (a : Act) : Prop := Consecutive 1 a.articles
def ParagraphsOrdered (a : Act) : Prop := ∀ p ∈ a.paragraphs, Outline [] p
def ArticleRefsResolve (a : Act) : Prop := ∀ r ∈ a.refs, r.1 * 100 ∈ a.articles
/-- Judged only for references whose article exists, so one slip is not counted twice. -/
def ParagraphRefsResolve (a : Act) : Prop :=
  ∀ r ∈ a.refs, r.2 = 0 ∨ r.1 * 100 ∉ a.articles ∨ r.2 ∈ unitsOf a r.1
def CitationsResolve (R : Registry) (a : Act) : Prop := ∀ c ∈ a.cites, R.find c ≠ none
def CitationsNotFuture (R : Registry) (a : Act) : Prop :=
  ∀ c ∈ a.cites, ∀ d, R.find c = some d → d ≤ a.adopted
def TermsUnique (a : Act) : Prop := ∀ t ∈ a.terms, t.Nodup
def SignatureMatches (a : Act) : Prop := a.signed = a.adopted
def ForceBeforeExpiry (a : Act) : Prop := a.forceFirst ≤ a.validUntil
def NotRetroactive (a : Act) : Prop := a.adopted ≤ a.forceFirst

/-! ## Checkers -/

def consecutive : Nat → List Nat → Bool
  | _, [] => true
  | n, x :: xs => Nat.beq x (n * 100) && consecutive (n + 1) xs

theorem consecutive_iff : ∀ l n, consecutive n l = true ↔ Consecutive n l
  | [], _ => by simp [consecutive, Consecutive]
  | x :: xs, n => by simp [consecutive, Consecutive, consecutive_iff xs]

def outline : List Nat → List Nat → Bool
  | _, [] => true
  | st, x :: xs =>
    match pop x st with
    | some st' => outline st' xs
    | none => Nat.beq x 1 && outline (1 :: st) xs

theorem outline_iff : ∀ l st, outline st l = true ↔ Outline st l
  | [], _ => by simp [outline, Outline]
  | x :: xs, st => by
    unfold outline Outline
    cases pop x st <;> simp [outline_iff xs]

def mem (x : Nat) (l : List Nat) : Bool := l.any (Nat.beq x)
theorem mem_iff (x l) : mem x l = true ↔ x ∈ l := by
  simp [mem, List.any_eq_true]

def nodup : List Nat → Bool
  | [] => true
  | x :: xs => !mem x xs && nodup xs
theorem nodup_iff : ∀ l, nodup l = true ↔ l.Nodup
  | [] => by simp [nodup]
  | x :: xs => by
    have h := mem_iff x xs
    simp [nodup, nodup_iff xs, ← h]

def notFuture (o : Option Nat) (d : Nat) : Bool :=
  match o with | none => true | some e => Nat.ble e d

inductive Verdict where
  | notApplicable | pass | fail
deriving DecidableEq, Repr

def judge (applicable ok : Bool) : Verdict :=
  cond applicable (cond ok .pass .fail) .notApplicable

inductive Property where
  | articlesConsecutive | paragraphsOrdered | articleRefsResolve | paragraphRefsResolve
  | citationsResolve | citationsNotFuture | termsUnique | signatureMatches
  | forceBeforeExpiry | notRetroactive
deriving Repr

def Property.all : List Property :=
  [.articlesConsecutive, .paragraphsOrdered, .articleRefsResolve, .paragraphRefsResolve,
   .citationsResolve, .citationsNotFuture, .termsUnique, .signatureMatches,
   .forceBeforeExpiry, .notRetroactive]

/-- What each property says about an act. -/
def Holds (R : Registry) (a : Act) : Property → Prop
  | .articlesConsecutive => ArticlesConsecutive a
  | .paragraphsOrdered => ParagraphsOrdered a
  | .articleRefsResolve => ArticleRefsResolve a
  | .paragraphRefsResolve => ParagraphRefsResolve a
  | .citationsResolve => CitationsResolve R a
  | .citationsNotFuture => CitationsNotFuture R a
  | .termsUnique => TermsUnique a
  | .signatureMatches => SignatureMatches a
  | .forceBeforeExpiry => ForceBeforeExpiry a
  | .notRetroactive => NotRetroactive a

/-- Whether the act has the data the property speaks about. -/
def applicable (a : Act) : Property → Bool
  | .articlesConsecutive => !a.articles.isEmpty
  | .paragraphsOrdered => a.paragraphs.any (!·.isEmpty)
  | .articleRefsResolve => !a.refs.isEmpty
  | .paragraphRefsResolve => a.refs.any (fun r => !Nat.beq r.2 0)
  | .citationsResolve => !a.cites.isEmpty
  | .citationsNotFuture => !a.cites.isEmpty && !Nat.beq a.adopted 0
  | .termsUnique => a.terms.any (!·.isEmpty)
  | .signatureMatches => !Nat.beq a.signed 0 && !Nat.beq a.adopted 0
  | .forceBeforeExpiry => !Nat.beq a.forceFirst 0 && !Nat.beq a.validUntil 0
  | .notRetroactive => !Nat.beq a.forceFirst 0 && !Nat.beq a.adopted 0

noncomputable def holds (R : Registry) (a : Act) : Property → Bool
  | .articlesConsecutive => consecutive 1 a.articles
  | .paragraphsOrdered => a.paragraphs.all (outline [])
  | .articleRefsResolve => a.refs.all (fun r => mem (r.1 * 100) a.articles)
  | .paragraphRefsResolve => a.refs.all (fun r =>
      Nat.beq r.2 0 || !mem (r.1 * 100) a.articles || mem r.2 (unitsOf a r.1))
  | .citationsResolve => a.cites.all (fun c => (R.find c).isSome)
  | .citationsNotFuture => a.cites.all (fun c => notFuture (R.find c) a.adopted)
  | .termsUnique => a.terms.all nodup
  | .signatureMatches => Nat.beq a.signed a.adopted
  | .forceBeforeExpiry => Nat.ble a.forceFirst a.validUntil
  | .notRetroactive => Nat.ble a.adopted a.forceFirst

theorem holds_iff (R : Registry) (a : Act) (p : Property) :
    holds R a p = true ↔ Holds R a p := by
  cases p
  case articlesConsecutive => exact consecutive_iff _ _
  case paragraphsOrdered => simp [holds, Holds, ParagraphsOrdered, outline_iff]
  case articleRefsResolve =>
    simp only [holds, Holds, ArticleRefsResolve, List.all_eq_true, mem_iff]
  case paragraphRefsResolve =>
    simp only [holds, Holds, ParagraphRefsResolve, List.all_eq_true, Bool.or_eq_true, mem_iff,
      Nat.beq_eq, Bool.not_eq_true', ← Bool.not_eq_true, or_assoc]
  case citationsResolve =>
    simp [holds, Holds, CitationsResolve, List.all_eq_true, Option.isSome_iff_ne_none]
  case citationsNotFuture =>
    simp only [holds, Holds, CitationsNotFuture, List.all_eq_true]
    constructor <;> intro h c hc <;> have := h c hc <;> revert this <;>
      cases R.find c <;> simp [notFuture]
  case termsUnique => simp [holds, Holds, TermsUnique, nodup_iff]
  case signatureMatches => simp [holds, Holds, SignatureMatches]
  case forceBeforeExpiry => simp [holds, Holds, ForceBeforeExpiry]
  case notRetroactive => simp [holds, Holds, NotRetroactive]

noncomputable def verdict (R : Registry) (a : Act) (p : Property) : Verdict :=
  judge (applicable a p) (holds R a p)

/-- A `fail` verdict is a disproof of the property. -/
theorem fail_sound {R a p} (h : verdict R a p = .fail) : ¬ Holds R a p := by
  rw [← holds_iff]; revert h
  unfold verdict judge
  cases applicable a p <;> cases holds R a p <;> simp

/-- A `pass` verdict is a proof of the property. -/
theorem pass_sound {R a p} (h : verdict R a p = .pass) : Holds R a p := by
  rw [← holds_iff]; revert h
  unfold verdict judge
  cases applicable a p <;> cases holds R a p <;> simp

noncomputable def report (R : Registry) (a : Act) : List Verdict :=
  Property.all.map (verdict R a)

end EULaw
