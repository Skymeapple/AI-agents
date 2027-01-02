import Rosetta.Translate
import Lean
/-!
# Does Lean read our Lean text the way we say it does?

The round-trip theorem cannot answer this: swapping the words for "and" and
"or" would keep every round trip intact. So for a batch of formulas, the text
written by `lean.write` is given to Lean's real parser and elaborator, and the
result is proved equal in meaning to `Form.eval`. This is a test on samples,
each one kernel-checked. It is not a theorem about all formulas.
-/
namespace Rosetta.Bridge
open Rosetta Lean Elab Command

def next (s : Nat) : Nat := (s * 1103515245 + 12345) % 2147483648
def pick (s n : Nat) : Nat := s / 65536 % n

def genTerm : Nat → Nat → Term × Nat
  | 0, s => let t := next s; (if pick s 2 = 0 then .var (pick t 3) else .lit (pick t 4), next t)
  | d + 1, s =>
    let (a, s1) := genTerm d (next s)
    let (b, s2) := genTerm d s1
    match pick s 3 with
    | 0 => (.add a b, s2)
    | 1 => (.mul a b, s2)
    | _ => (a, s1)

def genForm : Nat → Nat → Form × Nat
  | 0, s =>
    let (a, s1) := genTerm 1 (next s)
    let (b, s2) := genTerm 1 s1
    match pick s 5 with
    | 0 => (.eq a b, s2)
    | 1 => (.le a b, s2)
    | 2 => (.pred (pick s2 2) a, s2)
    | 3 => (.tt, s2)
    | _ => (.ff, s2)
  | d + 1, s =>
    let (p, s1) := genForm d (next s)
    let (q, s2) := genForm d s1
    match pick s 7 with
    | 0 => (.neg p, s1)
    | 1 => (.and p q, s2)
    | 2 => (.or p q, s2)
    | 3 => (.imp p q, s2)
    | 4 => (.iff p q, s2)
    | 5 => (.all (pick s1 3) p, s1)
    | _ => (.ex (pick s1 3) p, s1)

/-- The `i`-th sample; depth cycles through 0 to 3. -/
def sample (i : Nat) : Form := (genForm (i % 4) (next (7919 * i + 1))).1

/-- Constructors used, to report what the samples cover. -/
def heads : Form → List String
  | .tt => ["tt"] | .ff => ["ff"] | .eq .. => ["eq"] | .le .. => ["le"] | .pred .. => ["pred"]
  | .neg p => "neg" :: heads p
  | .and p q => "and" :: (heads p ++ heads q)
  | .or p q => "or" :: (heads p ++ heads q)
  | .imp p q => "imp" :: (heads p ++ heads q)
  | .iff p q => "iff" :: (heads p ++ heads q)
  | .all _ p => "all" :: heads p
  | .ex _ p => "ex" :: heads p

/-- `#bridge n` adds a theorem for each of the first `n` samples. -/
elab "#bridge " n:num : command => do
  let mut seen : List String := []
  for i in [0:n.getNat] do
    let p := sample i
    seen := (heads p ++ seen).eraseDups
    let src := s!"theorem bridge_{i} (P : Nat → Nat → Prop) (ρ : Nat → Nat) : " ++
      "(fun (P0 P1 : Nat → Prop) (x0 x1 x2 : Nat) => (" ++ lean.write p ++ " : Prop)) " ++
      s!"(P 0) (P 1) (ρ 0) (ρ 1) (ρ 2) ↔ Form.eval (natModel P) ρ (sample {i}) := Iff.rfl"
    match Parser.runParserCategory (← getEnv) `command src with
    | .error e => throwError "Lean cannot parse sample {i}: {e}\n{src}"
    | .ok stx =>
      elabCommand stx
      if (← get).messages.hasErrors then throwError "sample {i} disagrees:\n{src}"
  logInfo m!"{n.getNat} samples agree with Lean; constructors covered: {seen.length} of 12"

set_option linter.unusedVariables false
set_option maxRecDepth 10000
-- check each proof before moving on, so the closing message cannot be premature
set_option Elab.async false
#bridge 400

end Rosetta.Bridge
