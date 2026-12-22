import Lean
import EULaw
/-! Reads encoded acts and adds, for each, a definition and a kernel-checked verdict theorem. -/
open Lean Elab Command
namespace EULaw.Load

def nums (s : String) : Array Nat := (s.splitOn " ").toArray.filterMap String.toNat?
def list (ty : Expr) (xs : Array Expr) : Expr :=
  xs.foldr (fun x t => mkApp3 (mkConst ``List.cons [0]) ty x t) (mkApp (mkConst ``List.nil [0]) ty)
def nat : Expr := mkConst ``Nat
def listNat : Expr := mkApp (mkConst ``List [0]) nat
def natList (s : String) : Expr := list nat ((nums s).map mkRawNatLit)
def groups (s : String) : Expr :=
  if s.isEmpty then list listNat #[] else list listNat ((s.splitOn ";").toArray.map natList)
def pairs (s : String) : Expr := Id.run do
  let v := nums s
  let mut out := #[]
  for i in [0:v.size/2] do
    out := out.push (mkApp4 (mkConst ``Prod.mk [0,0]) nat nat (mkRawNatLit v[2*i]!) (mkRawNatLit v[2*i+1]!))
  return list (mkApp2 (mkConst ``Prod [0,0]) nat nat) out
def verdictE : Nat → Expr
  | 0 => mkConst ``Verdict.notApplicable
  | 1 => mkConst ``Verdict.pass
  | _ => mkConst ``Verdict.fail

def addDef (n : Name) (ty v : Expr) : CommandElabM Unit :=
  liftCoreM <| addDecl <| .defnDecl
    { name := n, levelParams := [], type := ty, value := v, hints := .abbrev, safety := .safe }

partial def tree (a : Array (Nat × Nat)) (lo hi : Nat) : Expr :=
  if lo ≥ hi then mkConst ``Registry.nil else
    let m := (lo + hi) / 2
    mkApp4 (mkConst ``Registry.node) (tree a lo m) (mkRawNatLit a[m]!.1) (mkRawNatLit a[m]!.2) (tree a (m+1) hi)

elab "load_registry " f:str : command => do
  let ls ← IO.FS.lines f.getString
  let a := ls.filterMap fun l => match nums l with | #[k, d] => some (k, d) | _ => none
  addDef `EU.registry (mkConst ``Registry) (tree a 0 a.size)
  logInfo m!"registry: {a.size} acts"

elab "load_acts " f:str : command => do
  let ls ← IO.FS.lines f.getString
  let vty := mkConst ``Verdict
  let mut tally : Array (Array Nat) := Array.replicate 10 #[0,0,0]
  let mut proved := 0
  let mut rejected : Array String := #[]
  for l in ls do
    let [c, h, arts, paras, units, refs, cites, terms, claim] := l.splitOn "|" | throwError "bad line {l}"
    let hd := (nums h).map mkRawNatLit
    let n := Name.mkStr `EU c
    addDef n (mkConst ``Act) <| mkAppN (mkConst ``Act.mk)
      (hd ++ #[natList arts, groups paras, groups units, pairs refs, natList cites, groups terms])
    let cl := nums claim
    let rhs := list vty (cl.map verdictE)
    let lty := mkApp (mkConst ``List [0]) vty
    let lhs := mkApp2 (mkConst ``report) (mkConst `EU.registry) (mkConst n)
    let thm := Declaration.thmDecl
      { name := n ++ `verdicts, levelParams := [], type := mkApp3 (mkConst ``Eq [1]) lty lhs rhs,
        value := mkApp2 (mkConst ``Eq.refl [1]) lty rhs }
    -- `addDeclCore` runs the kernel synchronously and returns its error
    match (← getEnv).addDeclCore 0 thm none with
    | .ok env =>
      setEnv env; proved := proved + 1
      for i in [0:10] do tally := tally.modify i (·.modify cl[i]! (· + 1))
    | .error _ => rejected := rejected.push c
  let ax : Nat := (← getEnv).constants.fold (init := 0) fun k n i =>
    if n.getRoot == `EU then (match i with | .axiomInfo _ => k+1 | _ => k) else k
  logInfo m!"RESULT proved={proved} rejected={rejected.size} axioms={ax} tally={tally}"
  unless rejected.isEmpty do logError m!"REJECTED {rejected.toList.take 20}"
end EULaw.Load
