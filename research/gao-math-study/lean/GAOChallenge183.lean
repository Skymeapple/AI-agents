import Mathlib

/-!
# Comparator challenge for the Erdős #183 bridge

Kept apart from `GAOChallenge.lean`: Lean reuses identical auxiliary proofs within one file,
so placing these definitions after `explicitBase` there makes their terms differ from the
solution's, and Comparator (rightly) rejects them.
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

theorem multicolourTriangleRamsey_eq : FC.multicolourTriangleRamsey = OAI.triangleRamseyNumber :=
  sorry

theorem erdos_183_iff : FC.erdos_183 ↔ OAI.erdos_183 := sorry

theorem fc_of_oai_explicit (h : OAI.erdos_problem_183_explicit) :
    FC.explicit_lower_bound ∧ FC.erdos_183 := sorry

end GAOStudy.Erdos183Bridge
