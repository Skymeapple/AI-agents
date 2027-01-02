import Mathlib

/-!
# Erdős Problem 183: OpenAI's statement and the formal-conjectures statement agree

`google-deepmind/formal-conjectures` (`FormalConjectures/ErdosProblems/183.lean`, commit
017f9f77ee75) marks Erdős 183 as solved and cites OpenAI's proof in `openai/ten-proofs`
(`ComparatorChallenges/I_MulticolorTriangleRamsey.lean`, commit 94bc0feb6a9f). The two
repositories define the multicolour triangle Ramsey number separately. This file copies both
definitions word for word (the formal-conjectures helper `TopEdgeLabeling.CliqueFree` is copied
from `FormalConjecturesForMathlib/Combinatorics/SimpleGraph/EdgeColouring.lean`) and proves that
they are the same function, so OpenAI's machine-checked theorems give the registry's statements.
This is the kind of cross-repository bridge SYSTEM.md asks for. It is short because the two
definitions happen to agree definitionally; in general such a bridge takes real work.
-/

open Filter
open scoped Topology

namespace GAOStudy.Erdos183Bridge

/-! ## formal-conjectures, verbatim -/

namespace FC

/-- A labelling of the edges of the complete graph on `V` by `ι` is `n`-clique-free when no
colour class contains an `n`-clique, that is, when it admits no monochromatic `n`-clique. -/
def TopEdgeLabeling.CliqueFree {V ι : Type*} (C : SimpleGraph.TopEdgeLabeling V ι) (n : ℕ) :
    Prop :=
  ∀ i : ι, (C.labelGraph i).CliqueFree n

def ForcesMonochromaticTriangle (n k : ℕ) : Prop :=
  ∀ C : SimpleGraph.TopEdgeLabeling (Fin n) (Fin k), ¬ TopEdgeLabeling.CliqueFree C 3

noncomputable def multicolourTriangleRamsey (k : ℕ) : ℕ :=
  sInf {n : ℕ | ForcesMonochromaticTriangle n k}

/-- The statement of `Erdos183.erdos_183`. -/
def erdos_183 : Prop :=
  Tendsto (fun k : ℕ => (multicolourTriangleRamsey k : ℝ) ^ ((1 : ℝ) / (k : ℝ))) atTop atTop

/-- The statement of `Erdos183.erdos_183.variants.explicit_lower_bound`. -/
def explicit_lower_bound : Prop :=
  ∀ k : ℕ, 2 ≤ k →
    (((1 : ℝ) / (6 * Real.exp 38)) * (k : ℝ) ^ ((1 : ℝ) / 3) / Real.log (k : ℝ)) ^ k ≤
      (multicolourTriangleRamsey k : ℝ)

end FC

/-! ## openai/ten-proofs, verbatim -/

namespace OAI

def TriangleFree {n k : ℕ}
    (C : SimpleGraph.TopEdgeLabeling (Fin n) (Fin k)) : Prop :=
  ∀ colour : Fin k, (C.labelGraph colour).CliqueFree 3

def ForcesMonochromaticTriangle (n k : ℕ) : Prop :=
  ∀ C : SimpleGraph.TopEdgeLabeling (Fin n) (Fin k), ¬ TriangleFree C

noncomputable def triangleRamseyNumber (k : ℕ) : ℕ :=
  sInf {n : ℕ | ForcesMonochromaticTriangle n k}

/-- The statement of `erdos_183`. -/
def erdos_183 : Prop :=
  Filter.Tendsto
    (fun k : ℕ => (triangleRamseyNumber k : ℝ) ^ ((1 : ℝ) / (k : ℝ))) atTop atTop

/-- The statement of `erdos_problem_183_explicit`. -/
def erdos_problem_183_explicit : Prop :=
  (∀ k : ℕ, 2 ≤ k →
    (((1 : ℝ) / (6 * Real.exp 38)) *
      (k : ℝ) ^ ((1 : ℝ) / 3) / Real.log (k : ℝ)) ^ k ≤
        (triangleRamseyNumber k : ℝ)) ∧
    Filter.Tendsto
      (fun k : ℕ => (triangleRamseyNumber k : ℝ) ^ ((1 : ℝ) / (k : ℝ))) atTop atTop

end OAI

/-! ## The bridge -/

/-- The two Ramsey-number definitions are the same function. -/
theorem multicolourTriangleRamsey_eq : FC.multicolourTriangleRamsey = OAI.triangleRamseyNumber :=
  rfl

/-- The registry's `erdos_183` is exactly OpenAI's `erdos_183`. -/
theorem erdos_183_iff : FC.erdos_183 ↔ OAI.erdos_183 := Iff.rfl

/-- OpenAI's explicit theorem gives both registry statements. -/
theorem fc_of_oai_explicit (h : OAI.erdos_problem_183_explicit) :
    FC.explicit_lower_bound ∧ FC.erdos_183 :=
  ⟨h.1, h.2⟩

end GAOStudy.Erdos183Bridge
