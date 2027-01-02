/-
leanpaper extractor.

Elaborates a Lean 4 source file and prints one JSON object describing what Lean
itself knows about it: the declarations the file adds, every tactic step with
the goals before and after it, every constant a proof refers to, and all
compiler messages.  The Python side never guesses a goal state; it reads it
from here.

Usage:  lean --run Extract.lean File.lean        (core Lean)
        lake env lean --run Extract.lean File.lean   (inside a Lake project)
-/
import Lean

open Lean Elab Meta

namespace LeanPaper

/-- A syntax node's source range as `(line, column)` pairs.  Written without
naming the position type, which was renamed between Lean releases. -/
def rangeJson (fm : FileMap) (stx : Syntax) : Option Json := do
  let r ← stx.getRange? (canonicalOnly := true)
  let a := fm.toPosition r.start
  let b := fm.toPosition r.stop
  pure <| Json.mkObj [
    ("start", Json.arr #[toJson a.line, toJson a.column]),
    ("stop", Json.arr #[toJson b.line, toJson b.column])]

/-- Print an expression so that it can be read back with the same meaning:
binder types and coercion targets are shown (`∃ n : ℕ, …`, `(↑n : ℂ)`), since a paper rebuilt
from these formulas has nothing else to recover them from. -/
def pp (e : Expr) : MetaM Format :=
  withOptions (fun o => (o.setBool `pp.funBinderTypes true).setBool `pp.coercions.types true) (ppExpr e)

/-- How an argument is passed: `{x}`, `⦃x⦄`, `[inst]` or explicit.  A
statement rebuilt with every argument explicit is a different statement. -/
def binderKind : BinderInfo → String
  | .implicit => "implicit"
  | .strictImplicit => "strictImplicit"
  | .instImplicit => "instImplicit"
  | _ => "default"

/-- One goal as structured data: named hypotheses and a target. -/
def goalJson (g : MVarId) : MetaM Json := do
  let some decl := (← getMCtx).findDecl? g | return Json.null
  withLCtx decl.lctx decl.localInstances do
    let mut hyps : Array Json := #[]
    for ld in decl.lctx do
      if ld.isImplementationDetail then continue
      let ty ← pp (← instantiateMVars ld.type)
      let isP ← try isProp ld.type catch _ => pure false
      let mut fields := [("name", Json.str (toString ld.userName)), ("type", Json.str (toString ty)),
        ("isProp", Json.bool isP), ("binder", Json.str (binderKind ld.binderInfo))]
      if let some v := ld.value? then
        let pv ← pp (← instantiateMVars v)
        fields := fields ++ [("value", Json.str (toString pv))]
      hyps := hyps.push (Json.mkObj fields)
    let tgt ← pp (← instantiateMVars decl.type)
    return Json.mkObj [
      ("tag", Json.str (toString decl.userName)),
      ("hyps", Json.arr hyps),
      ("target", Json.str (toString tgt))]

def goalsJson (ci : ContextInfo) (mctx : MetavarContext) (gs : List MVarId) : IO Json := do
  let ci := { ci with mctx := mctx }
  let js ← ci.runMetaM {} (gs.mapM goalJson)
  return Json.arr js.toArray

structure Acc where
  steps : Array Json := #[]
  refs  : Array Json := #[]

partial def walk (fm : FileMap) (ctx? : Option ContextInfo) (t : InfoTree) (acc : IO.Ref Acc) : IO Unit := do
  match t with
  | .context pc t' => walk fm (pc.mergeIntoOuter? ctx?) t' acc
  | .hole _ => pure ()
  | .node info children =>
    if let some ci := ctx? then
      match info with
      | .ofTacticInfo ti =>
        if let some r := rangeJson fm ti.stx then
          let before ← goalsJson ci ti.mctxBefore ti.goalsBefore
          let after ← goalsJson ci ti.mctxAfter ti.goalsAfter
          acc.modify fun a => { a with steps := a.steps.push (Json.mkObj [
            ("kind", Json.str (toString ti.stx.getKind)),
            ("range", r),
            ("before", before),
            ("after", after)]) }
      | .ofTermInfo ti =>
        if let .const n _ := ti.expr then
          if let some r := rangeJson fm ti.stx then
            let ty ← try
                ci.runMetaM ti.lctx do
                  let some c := (← getEnv).find? n | return ""
                  return toString (← pp c.type)
              catch _ => pure ""
            acc.modify fun a => { a with refs := a.refs.push (Json.mkObj [
              ("name", Json.str (toString n)),
              ("type", Json.str ty),
              ("range", r)]) }
      | _ => pure ()
    for c in children do
      walk fm (info.updateContext? ctx?) c acc

def constKind : ConstantInfo → Option String
  | .thmInfo _ => some "theorem"
  | .defnInfo _ => some "def"
  | .axiomInfo _ => some "axiom"
  | .opaqueInfo _ => some "opaque"
  | .inductInfo _ => some "inductive"
  | _ => none

def declsJson (env : Environment) (fm : FileMap) (fileName : String) : IO Json := do
  let mut out : Array Json := #[]
  let names := env.constants.map₂.foldl (fun acc n _ => acc.push n) (#[] : Array Name)
  for n in names do
    let some c := env.find? n | continue
    let some kind := constKind c | continue
    if n.isInternal then continue
    let ctx : Core.Context := { fileName, fileMap := fm }
    let st : Core.State := { env }
    let work : CoreM (Option Json) := do
      let some rs ← findDeclarationRanges? n | return none
      let ty ← (pp c.type).run'
      let sig ← try
          let f ← (PrettyPrinter.ppSignature n).run'
          pure (toString f.fmt)
        catch _ => pure ""
      let axioms ← try collectAxioms n catch _ => pure #[]
      let doc ← findDocString? (← getEnv) n
      let isProp ← try (Meta.isProp c.type).run' catch _ => pure false
      let (binders, concl) ← try
          (forallTelescope c.type fun (xs : Array Expr) (body : Expr) => do
            let mut bs : Array Json := #[]
            for (x : Expr) in xs do
              let ld : LocalDecl ← (Expr.fvarId! x).getDecl
              let isP ← try Meta.isProp ld.type catch _ => pure false
              bs := bs.push (Json.mkObj [
                ("name", Json.str (toString ld.userName)),
                ("type", Json.str (toString (← pp ld.type))),
                ("isProp", Json.bool isP),
                ("binder", Json.str (binderKind ld.binderInfo))])
            return (bs, toString (← pp body))).run'
        catch _ => pure (#[], toString ty)
      return some <| Json.mkObj [
        ("name", Json.str (toString n)),
        ("kind", Json.str kind),
        ("isProp", Json.bool isProp),
        ("type", Json.str (toString ty)),
        ("signature", Json.str sig),
        ("binders", Json.arr binders),
        ("conclusion", Json.str concl),
        ("doc", match doc with | some d => Json.str d | none => Json.null),
        ("axioms", Json.arr (axioms.map fun a => Json.str (toString a))),
        ("range", Json.mkObj [
          ("start", Json.arr #[toJson rs.range.pos.line, toJson rs.range.pos.column]),
          ("stop", Json.arr #[toJson rs.range.endPos.line, toJson rs.range.endPos.column])])]
    try
      let (j?, _) ← work.toIO ctx st
      if let some j := j? then out := out.push j
    catch _ => pure ()
  return Json.arr out

def run (path : String) : IO UInt32 := do
  let input ← IO.FS.readFile path
  initSearchPath (← findSysroot)
  -- Required before importing with extension state (parsers, notations) since Lean 4.2x.
  unsafe enableInitializersExecution
  let opts : Options := Elab.async.set {} false
  let inputCtx := Parser.mkInputContext input path
  let (header, parserState, messages) ← Parser.parseHeader inputCtx
  let (env, messages) ← processHeader header opts messages inputCtx
  let cmdState := Command.mkState env messages opts
  let cmdState := { cmdState with infoState.enabled := true }
  let s ← IO.processCommands inputCtx parserState cmdState
  let cs := s.commandState
  let fm := inputCtx.fileMap
  let acc ← IO.mkRef ({} : Acc)
  for t in cs.infoState.trees do
    walk fm none t acc
  let a ← acc.get
  let mut msgs : Array Json := #[]
  -- Header (import) errors are not always carried into the command state.
  for m in messages.toList ++ cs.messages.toList do
    let text ← m.data.toString
    let stop := m.endPos.getD m.pos
    msgs := msgs.push (Json.mkObj [
      ("severity", Json.str (match m.severity with
        | .error => "error" | .warning => "warning" | .information => "info")),
      ("start", Json.arr #[toJson m.pos.line, toJson m.pos.column]),
      ("stop", Json.arr #[toJson stop.line, toJson stop.column]),
      ("text", Json.str text)])
  let decls ← declsJson cs.env fm path
  IO.println (Json.compress (Json.mkObj [
    ("version", Json.str Lean.versionString),
    ("decls", decls),
    ("steps", Json.arr a.steps),
    ("refs", Json.arr a.refs),
    ("messages", Json.arr msgs)]))
  return 0

end LeanPaper

def main (args : List String) : IO UInt32 := do
  match args with
  | [path] => LeanPaper.run path
  | _ => IO.eprintln "usage: lean --run Extract.lean File.lean"; return 2
