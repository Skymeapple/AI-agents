import Cor312.Reconstruction

/-!
# Tests of the Corollary 3.12 skeleton
-/

namespace Cor312.Tests

open Cor312

/-! ## Formula (1.5) by direct computation at `ℓ = 5` (`ℓ⋆ = 2`) -/

/-- `(1/2)((d − D/10) + (2d − 4D/10)) = (3/2)(d − D/6)`, computed without `logTheta_sq`. -/
example (d D : ℝ) : logTheta sq 2 d D = 3 / 2 * (d - D / 6) := by
  simp [logTheta, sq, qDeg, ell, Finset.sum_Icc_succ_top]
  ring

/-! ## The height bound is a genuine constraint -/

/-- At `ℓ = 5`, `C = 0`, `d(P) = 1` the bound reads `deg(q_E) ≤ 10`. -/
example : Ineq sq 2 0 1 10 := by
  rw [cor312_sq_iff_heightBound (by norm_num)]; unfold HeightBound ell; norm_num
example : ¬ Ineq sq 2 0 1 11 := by
  rw [cor312_sq_iff_heightBound (by norm_num)]; unfold HeightBound ell; norm_num

/-- The `w = 1` inequality at the same data holds for every `D`, e.g. `10⁶`. -/
example : Ineq one 2 0 1 (10 ^ 6) := by
  rw [cor312_one_iff (by norm_num)]; norm_num

/-- Boundary: at `ℓ = 3` (`ℓ⋆ = 1`) the factor `1 − 12/(ℓ(ℓ+1))` is `0`, so the
bound is empty; the argument needs `ℓ ≥ 5`. -/
example (D : ℝ) : HeightBound 1 0 0 D := by unfold HeightBound ell; norm_num

/-! ## Both readings of the identifications are realisable -/

/-- Identifications that read the Θ-degree exist (scale by `j²`). -/
example : ReadsThetaDegree (fun j => ⟨max ((j : ℝ) ^ 2) 1, by positivity⟩) ⟨1, one_pos⟩ 1 5 := by
  intro j hj
  have : (1 : ℝ) ≤ (j : ℝ) ^ 2 := by
    have : (1 : ℝ) ≤ j := by exact_mod_cast (Finset.mem_Icc.mp hj).1
    nlinarith
  change max ((j : ℝ) ^ 2) 1 * 1 = (j : ℝ) ^ 2 * (1 * 1)
  rw [max_eq_left this]; ring

/-- Consistent identifications exist. -/
example : Consistent (fun _ => ⟨1, one_pos⟩) ⟨1, one_pos⟩ 5 := fun _ _ => rfl

/-- At `ℓ⋆ = 1` the two readings coincide (`1² = 1`), so the incompatibility needs `ℓ⋆ ≥ 2`. -/
example : Consistent (fun _ => ⟨1, one_pos⟩) ⟨1, one_pos⟩ 1 ∧
    ReadsThetaDegree (fun _ => ⟨1, one_pos⟩) ⟨1, one_pos⟩ 1 1 := by
  refine ⟨fun _ _ => rfl, fun j hj => ?_⟩
  obtain rfl : j = 1 := by simp at hj; omega
  change (1 : ℝ) * 1 = ((1 : ℕ) : ℝ) ^ 2 * (1 * 1); norm_num

/-- The multiradial hypothesis is satisfiable whenever the bound holds (take `S = {logQ}`),
so it is not self-contradictory; its content is that it holds for every curve. -/
example {ls : ℕ} (hls : 1 ≤ ls) {C d D : ℝ} (h : HeightBound ls C d D) :
    MultiradialComparison ls C d D :=
  ⟨{logQ ls D}, rfl, fun _x hx => hx ▸ (cor312_sq_iff_heightBound hls C d D).mpr h⟩

/-! ## The container model -/

/-- (Ind1)/(Ind2) with `u = −1` maps the Θ-pilot box onto itself. -/
example (ls : ℕ) (d D : ℝ) :
    unitAct (fun _ => -1) '' box ls (rhoTheta ls d D) = box ls (rhoTheta ls d D) :=
  unitAct_image_box (fun _ => by norm_num) _ _

/-- At `ℓ = 5`, `d = 1`, `deg(q_E) = 10` (`|log q| = 1`), Corollary 3.12 holds with
equality, but under the consistent identification the `q`-pilot is *not* in the
hull: at label 2 its log-radius `−1` exceeds `2·1 − 4·1 = −2`. -/
example : ¬ QPilotInHull 2 (fun _ => 0) (fun _ => 0) 1 10 := by
  rw [qPilotInHull_iff]
  intro h
  have := h 2 (by decide)
  simp [rhoTheta, qDeg, ell] at this
  norm_num at this

/-- …yet a log-volume-preserving transport with the `q`-pilot in the hull exists
there, as `exists_transport_iff` predicts. -/
example : ∃ s, VolPreserving 2 s ∧ QPilotInHull 2 (fun _ => 0) s 1 10 := by
  rw [exists_transport_iff (by norm_num)]
  have : logVol 2 (fun _ => (0 : ℝ)) = 0 := by simp [logVol]
  rw [this, cor312_sq_iff_heightBound (by norm_num)]
  unfold HeightBound ell; norm_num

/-- …and at `deg(q_E) = 11` no such transport exists. -/
example : ¬ ∃ s, VolPreserving 2 s ∧ QPilotInHull 2 (fun _ => 0) s 1 11 := by
  rw [exists_transport_iff (by norm_num)]
  have : logVol 2 (fun _ => (0 : ℝ)) = 0 := by simp [logVol]
  rw [this, cor312_sq_iff_heightBound (by norm_num)]
  unfold HeightBound ell; norm_num

/-! ## The reconstruction interface -/

/-- Coric data modelled as pairs, isomorphic when the first coordinates agree
(the second coordinate plays the role of non-coric information). -/
def isoFst : Setoid (ℕ × ℕ) := Setoid.ker Prod.fst

/-- Reading the first coordinate is an algorithm. -/
example : IsAlgorithm isoFst (fun k : ℕ × ℕ => (k.1 : ℝ)) := fun _ _ h => by
  change (_ : ℕ) = _ at h; simp [h]

/-- Two Θ-linked sides with concrete degrees `4 = 2²·1` and `1`. -/
def thetaSide : Side (ℕ × ℕ) := ⟨(1, 0), 4⟩
def qSide : Side (ℕ × ℕ) := ⟨(1, 5), 1⟩

example : ThetaLink isoFst thetaSide qSide := rfl

/-- No algorithm reads off both concrete degrees… -/
example : ¬ ∃ R : ℕ × ℕ → ℝ, IsAlgorithm isoFst R ∧
    R thetaSide.coric = thetaSide.concreteDeg ∧ R qSide.coric = qSide.concreteDeg :=
  thetaDeg_not_reconstructible (j := 2) rfl le_rfl one_ne_zero (by norm_num [thetaSide]) rfl

/-- …but a function that also looks at non-coric information does: the hypothesis
`IsAlgorithm` is what the impossibility rests on. -/
example : ∃ R : ℕ × ℕ → ℝ, ¬ IsAlgorithm isoFst R ∧
    R thetaSide.coric = thetaSide.concreteDeg ∧ R qSide.coric = qSide.concreteDeg := by
  refine ⟨fun k => if k.2 = 0 then 4 else 1, fun h => ?_, by simp [thetaSide], by simp [qSide]⟩
  have := h (1, 0) (1, 5) rfl
  norm_num at this

end Cor312.Tests
