import Rosetta.Translate
/-!
Command line for the verified translator:

    rosetta FROM TO "TEXT"     translate
    rosetta FROM all "TEXT"    translate into every language
-/
open Rosetta

def find (n : String) : Option Lang := langs.find? (·.name == n)

def main (args : List String) : IO UInt32 := do
  let usage := s!"usage: rosetta FROM TO|all TEXT\nlanguages: {" ".intercalate (langs.map (·.name))}"
  let [a, b, s] := args | do IO.eprintln usage; return 2
  let some A := find a | do IO.eprintln usage; return 2
  if (A.read s).isNone then
    IO.eprintln s!"not a well-formed {a} sentence (words must be separated by spaces)"
    return 1
  if b == "all" then
    for B in langs do
      IO.println s!"{B.name}\t{(translate A B s).getD ""}"
    return 0
  let some B := find b | do IO.eprintln usage; return 2
  IO.println ((translate A B s).getD "")
  return 0
