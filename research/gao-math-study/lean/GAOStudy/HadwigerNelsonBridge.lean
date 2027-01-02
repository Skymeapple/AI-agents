import Mathlib

/-!
# Hadwiger–Nelson lower bound (Erdős #508): OpenAI's theorem implies the registry's

OpenAI, `openai/math/lean/ComparatorChallenges/EuclideanFiveColor.lean`,
`no_proper_five_coloring`: no colouring `ℂ → Fin 5` gives distinct colours to points at
distance `1`.

formal-conjectures, `ErdosProblems/508.lean` (commit `017f9f7`, marked solved citing OpenAI):
`HadwigerNelsonAtLeastSix : 6 ≤ χ(ℝ²)`. Here `χ(ℝ²)` is the chromatic number of the registry's
`UnitDistancePlaneGraph Set.univ` on `EuclideanSpace ℝ (Fin 2)`.

The bridge transports a 5-colouring of `ℝ²` to `ℂ` along the isometry
`Complex.orthonormalBasisOneI.repr`.
-/


namespace GAOStudy.HadwigerNelsonBridge

/- OpenAI, verbatim. -/
namespace OAI

def ProperColoring (colorCount : ℕ) (coloring : ℂ → Fin colorCount) : Prop :=
  ∀ point otherPoint : ℂ, ‖point - otherPoint‖ = 1 → coloring point ≠ coloring otherPoint

def NoProperFiveColoring : Prop := ¬ ∃ coloring : ℂ → Fin 5, ProperColoring 5 coloring

end OAI

/- formal-conjectures, verbatim. -/
namespace FC

def UnitDistancePlaneGraph (V : Set (EuclideanSpace ℝ (Fin 2))) : SimpleGraph V where
  Adj x y := dist x y = 1
  symm.symm x y := by simp [dist_comm]

noncomputable def planeChromaticNumber : ℕ∞ :=
  SimpleGraph.chromaticNumber (UnitDistancePlaneGraph Set.univ)

end FC

/-- OpenAI's theorem gives the registry's `HadwigerNelsonAtLeastSix : 6 ≤ χ(ℝ²)`. -/
theorem fc_hadwiger_nelson_at_least_six_of_oai (h : OAI.NoProperFiveColoring) :
    6 ≤ FC.planeChromaticNumber := by
  by_contra hlt
  push Not at hlt
  have h5 : FC.planeChromaticNumber ≤ 5 := Order.le_of_lt_succ hlt
  obtain ⟨c⟩ := (SimpleGraph.chromaticNumber_le_iff_colorable).1 h5
  let e := Complex.orthonormalBasisOneI.repr
  refine h ⟨fun z => c ⟨e z, Set.mem_univ _⟩, fun p q hpq hc => ?_⟩
  have hadj : (FC.UnitDistancePlaneGraph Set.univ).Adj ⟨e p, Set.mem_univ _⟩
      ⟨e q, Set.mem_univ _⟩ := by
    change dist (e p) (e q) = 1
    rw [LinearIsometryEquiv.dist_map, dist_eq_norm, hpq]
  exact c.valid hadj hc

end GAOStudy.HadwigerNelsonBridge
