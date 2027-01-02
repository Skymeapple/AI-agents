/-!
# The shared meaning: terms, formulas, models

Every surface language in this project is a way of writing a `Form`. What a
`Form` *means* is fixed once, by `Form.eval`, relative to a model.
-/
namespace Rosetta

/-- Terms: variables `x0, x1, …`, numerals, sums, products. -/
inductive Term where
  | var (n : Nat)
  | lit (n : Nat)
  | add (a b : Term)
  | mul (a b : Term)
deriving DecidableEq, Repr

/-- First-order formulas with unary predicates `P0, P1, …`. -/
inductive Form where
  | tt
  | ff
  | eq (a b : Term)
  | le (a b : Term)
  | pred (k : Nat) (a : Term)
  | neg (p : Form)
  | and (p q : Form)
  | or (p q : Form)
  | imp (p q : Form)
  | iff (p q : Form)
  | all (x : Nat) (p : Form)
  | ex (x : Nat) (p : Form)
deriving DecidableEq, Repr

/-- An interpretation of the vocabulary. -/
structure Model where
  D : Type
  lit : Nat → D
  add : D → D → D
  mul : D → D → D
  le : D → D → Prop
  pred : Nat → D → Prop

/-- Assignment update. -/
def upd {D : Type} (ρ : Nat → D) (x : Nat) (d : D) : Nat → D :=
  fun y => if y = x then d else ρ y

@[simp] def Term.eval (M : Model) (ρ : Nat → M.D) : Term → M.D
  | .var n => ρ n
  | .lit n => M.lit n
  | .add a b => M.add (a.eval M ρ) (b.eval M ρ)
  | .mul a b => M.mul (a.eval M ρ) (b.eval M ρ)

/-- Tarski's truth definition. -/
@[simp] def Form.eval (M : Model) (ρ : Nat → M.D) : Form → Prop
  | .tt => True
  | .ff => False
  | .eq a b => a.eval M ρ = b.eval M ρ
  | .le a b => M.le (a.eval M ρ) (b.eval M ρ)
  | .pred k a => M.pred k (a.eval M ρ)
  | .neg p => ¬ p.eval M ρ
  | .and p q => p.eval M ρ ∧ q.eval M ρ
  | .or p q => p.eval M ρ ∨ q.eval M ρ
  | .imp p q => p.eval M ρ → q.eval M ρ
  | .iff p q => p.eval M ρ ↔ q.eval M ρ
  | .all x p => ∀ d, p.eval M (upd ρ x d)
  | .ex x p => ∃ d, p.eval M (upd ρ x d)

/-- The natural numbers, with any choice of predicates. -/
@[reducible] def natModel (P : Nat → Nat → Prop) : Model :=
  ⟨Nat, id, (· + ·), (· * ·), (· ≤ ·), P⟩

end Rosetta
