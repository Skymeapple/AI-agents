import Cor312.Skeleton

/-!
# The multiradial step in the container model

What is proved about the model of `Cor312.Statement`, section "multiradial container":

1. Structure (Step (xi) of the proof of Corollary 3.12):
   * (Ind1)/(Ind2) map every box onto itself (`unitAct_image_box`);
   * the holomorphic hull of the possible images is the box with log-radii
     `ρΘ + c + s` (`hull_mem`, `subset_hull`, `hull_least`);
   * its log-volume is `−|log(Θ)|` (formula (1.5)) plus the average enlargement
     plus the average shift; the `q`-pilot region has log-volume `−|log(q)|`.
2. Mochizuki's route: a log-volume-preserving transport under which the
   `q`-pilot lies in the hull gives `MultiradialComparison`, hence Corollary 3.12
   and the height bound (`multiradialComparison_of_hull`, `heightBound_of_hull`).
3. What that route needs (`exists_transport_iff`): a log-volume-preserving
   transport with the `q`-pilot in the hull **exists if and only if** Corollary 3.12
   (`j²` version) already holds. Volume bookkeeping therefore adds nothing; the
   containment must come from the construction of the transport.
4. For fixed enlargement `c`, transport `s` and `d`, the `q`-pilot leaves the hull
   once `deg(q_E)` is large (`not_qPilotInHull_of_large`), in particular for the
   consistent identification `s = 0`: containment at fixed data is itself a
   height bound. This is not evidence against IUT; for real curves, fixed `d(P)`
   with unbounded height would already contradict abc.
5. Dropping volume preservation makes containment free and the comparison
   tautological (`qPilotInHull_literal`, `logVol_literal`): this is the transport
   that applies the Θ-link literally (Θ-pilot region ↦ `q`-pilot region).
-/

namespace Cor312

open Finset

/-! ## Boxes -/

theorem box_subset_iff (ls : ℕ) (ρ ρ' : ℕ → ℝ) :
    box ls ρ ⊆ box ls ρ' ↔ ∀ j ∈ labels ls, ρ j ≤ ρ' j := by
  constructor
  · intro h j hj
    have hx : (fun i => Real.exp (ρ i)) ∈ box ls ρ := fun i _ => by
      rw [abs_of_pos (Real.exp_pos _)]
    have := h hx j hj
    rw [abs_of_pos (Real.exp_pos _)] at this
    exact Real.exp_le_exp.mp this
  · intro h x hx j hj
    exact (hx j hj).trans (Real.exp_le_exp.mpr (h j hj))

/-- (Ind1)/(Ind2) map each box onto itself. -/
theorem unitAct_image_box {u : ℕ → ℝ} (hu : ∀ j, |u j| = 1) (ls : ℕ) (ρ : ℕ → ℝ) :
    unitAct u '' box ls ρ = box ls ρ := by
  have hu0 : ∀ j, u j ≠ 0 := fun j h => by simpa [h] using hu j
  ext x
  constructor
  · rintro ⟨y, hy, rfl⟩ j hj
    simpa [unitAct, abs_mul, hu j] using hy j hj
  · intro hx
    refine ⟨fun j => x j / u j, fun j hj => ?_, funext fun j => ?_⟩
    · simpa [abs_div, hu j] using hx j hj
    · simp [unitAct, mul_div_cancel₀ _ (hu0 j)]

theorem logVol_add (ls : ℕ) (ρ σ : ℕ → ℝ) :
    logVol ls (fun j => ρ j + σ j) = logVol ls ρ + logVol ls σ := by
  simp [logVol, Finset.sum_add_distrib, mul_add]

theorem logVol_rhoTheta (ls : ℕ) (d D : ℝ) : logVol ls (rhoTheta ls d D) = logTheta sq ls d D := rfl

theorem logVol_rhoQ {ls : ℕ} (hls : 1 ≤ ls) (D : ℝ) : logVol ls (rhoQ ls D) = logQ ls D := by
  have hl : (0 : ℝ) < ls := by exact_mod_cast hls
  simp [logVol, rhoQ, logQ, labels]
  field_simp

theorem logVol_le {ls : ℕ} {ρ ρ' : ℕ → ℝ} (h : ∀ j ∈ labels ls, ρ j ≤ ρ' j) :
    logVol ls ρ ≤ logVol ls ρ' :=
  mul_le_mul_of_nonneg_left (Finset.sum_le_sum h) (by positivity)

/-! ## The holomorphic hull -/

/-- The hull: the box with log-radii `ρΘ + c + s`. -/
noncomputable def hullRadii (ls : ℕ) (c s : ℕ → ℝ) (d D : ℝ) : ℕ → ℝ :=
  fun j => rhoTheta ls d D j + c j + s j

theorem hull_mem (ls : ℕ) (c s : ℕ → ℝ) (d D : ℝ) :
    box ls (hullRadii ls c s d D) ∈ possibleImages ls c s d D :=
  ⟨_, rfl, fun _ _ => le_rfl⟩

theorem subset_hull {ls : ℕ} {c s : ℕ → ℝ} {d D : ℝ} {R : Set (ℕ → ℝ)}
    (hR : R ∈ possibleImages ls c s d D) : R ⊆ box ls (hullRadii ls c s d D) := by
  obtain ⟨ρ, rfl, hρ⟩ := hR
  exact (box_subset_iff ls _ _).mpr hρ

/-- The hull is the least box containing every possible image. -/
theorem hull_least {ls : ℕ} {c s : ℕ → ℝ} {d D : ℝ} {ρ' : ℕ → ℝ}
    (h : ∀ R ∈ possibleImages ls c s d D, R ⊆ box ls ρ') :
    box ls (hullRadii ls c s d D) ⊆ box ls ρ' :=
  h _ (hull_mem ls c s d D)

theorem logVol_hull (ls : ℕ) (c s : ℕ → ℝ) (d D : ℝ) :
    logVol ls (hullRadii ls c s d D) = logTheta sq ls d D + logVol ls c + logVol ls s := by
  unfold hullRadii
  rw [logVol_add, logVol_add, logVol_rhoTheta]

theorem qPilotInHull_iff (ls : ℕ) (c s : ℕ → ℝ) (d D : ℝ) :
    QPilotInHull ls c s d D ↔ ∀ j ∈ labels ls, -qDeg ls D ≤ rhoTheta ls d D j + c j + s j :=
  box_subset_iff ls _ _

/-! ## Mochizuki's route -/

/-- A log-volume-preserving transport with the `q`-pilot in the hull gives the
multiradial comparison, with `S` the log-volumes of the possible images. -/
theorem multiradialComparison_of_hull {ls : ℕ} (hls : 1 ≤ ls) {c s : ℕ → ℝ} {d D : ℝ}
    (hs : VolPreserving ls s) (h : QPilotInHull ls c s d D) :
    MultiradialComparison ls (logVol ls c) d D := by
  have hvs : logVol ls s = 0 := by
    unfold logVol; rw [show ∑ j ∈ labels ls, s j = 0 from hs, mul_zero]
  have hq : ∀ j ∈ labels ls, rhoQ ls D j ≤ hullRadii ls c s d D j :=
    (box_subset_iff ls (rhoQ ls D) (hullRadii ls c s d D)).mp h
  refine ⟨{x | ∃ ρ : ℕ → ℝ, (∀ j ∈ labels ls, ρ j ≤ hullRadii ls c s d D j) ∧ x = logVol ls ρ},
    ⟨rhoQ ls D, hq, (logVol_rhoQ hls D).symm⟩, ?_⟩
  rintro x ⟨ρ, hρ, rfl⟩
  have := logVol_le hρ
  rw [logVol_hull, hvs] at this
  linarith

theorem heightBound_of_hull {ls : ℕ} (hls : 1 ≤ ls) {c s : ℕ → ℝ} {d D : ℝ}
    (hs : VolPreserving ls s) (h : QPilotInHull ls c s d D) :
    HeightBound ls (logVol ls c) d D :=
  heightBound_of_multiradial hls (multiradialComparison_of_hull hls hs h)

/-! ## What the route needs -/

/-- **The multiradial step is equivalent to Corollary 3.12 in this model.** A
log-volume-preserving transport putting the `q`-pilot into the hull exists iff
`−|log(q)| ≤ −|log(Θ)| + avg c` already holds. -/
theorem exists_transport_iff {ls : ℕ} (hls : 1 ≤ ls) (c : ℕ → ℝ) (d D : ℝ) :
    (∃ s, VolPreserving ls s ∧ QPilotInHull ls c s d D) ↔ Ineq sq ls (logVol ls c) d D := by
  have hl : (0 : ℝ) < ls := by exact_mod_cast hls
  constructor
  · rintro ⟨s, hs, h⟩
    obtain ⟨S, hq, hS⟩ := multiradialComparison_of_hull hls hs h
    exact hS _ hq
  · intro h
    set t : ℕ → ℝ := fun j => rhoTheta ls d D j + c j with ht
    set m : ℝ := logVol ls t with hm
    refine ⟨fun j => m - t j, ?_, ?_⟩
    · unfold VolPreserving
      rw [Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul, hm, logVol]
      simp [labels]
      field_simp
      ring
    · rw [qPilotInHull_iff]
      intro j _
      have hm' : m = logTheta sq ls d D + logVol ls c := by
        rw [hm, ht, logVol_add, logVol_rhoTheta]
      have : -qDeg ls D ≤ m := by rw [hm']; exact h
      simp only [ht] at *
      linarith

/-- **Containment at fixed data bounds the height.** For fixed `c`, `s` and `d`, with
`ℓ⋆ ≥ 2`, the `q`-pilot leaves the hull for large `deg(q_E)` (at label `2`,
the Θ-radius falls by `4·|log q|`, the `q`-radius only by `|log q|`). -/
theorem not_qPilotInHull_of_large {ls : ℕ} (hls : 2 ≤ ls) (c s : ℕ → ℝ) (d : ℝ) :
    ∃ D > 0, ¬ QPilotInHull ls c s d D := by
  have he := ell_pos ls
  set M : ℝ := |2 * d + c 2 + s 2| + 1
  refine ⟨2 * ell ls * M, by positivity, fun h => ?_⟩
  have h2 := (qPilotInHull_iff ls c s d _).mp h 2 (Finset.mem_Icc.mpr ⟨by norm_num, hls⟩)
  have hq : qDeg ls (2 * ell ls * M) = M := by unfold qDeg; field_simp
  simp only [rhoTheta, hq] at h2
  have := le_abs_self (2 * d + c 2 + s 2)
  have := abs_nonneg (2 * d + c 2 + s 2)
  norm_num at h2
  linarith

/-- In particular the consistent identification (`s = 0`) fails for large height. -/
theorem not_qPilotInHull_consistent {ls : ℕ} (hls : 2 ≤ ls) (c : ℕ → ℝ) (d : ℝ) :
    ∃ D > 0, ¬ QPilotInHull ls c (fun _ => 0) d D :=
  not_qPilotInHull_of_large hls c _ d

/-! ## Without volume preservation -/

/-- The transport that applies the Θ-link literally: it moves the Θ-pilot's hull
onto the `q`-pilot region. -/
noncomputable def literalShift (ls : ℕ) (c : ℕ → ℝ) (d D : ℝ) : ℕ → ℝ :=
  fun j => rhoQ ls D j - rhoTheta ls d D j - c j

theorem qPilotInHull_literal (ls : ℕ) (c : ℕ → ℝ) (d D : ℝ) :
    QPilotInHull ls c (literalShift ls c d D) d D := by
  rw [qPilotInHull_iff]; intro j _; simp [literalShift, rhoQ]

/-- Its log-volume shift is `−|log q| − (−|log Θ|) − avg c`, so after it the
comparison of log-volumes reads `−|log q| ≤ −|log q|`. -/
theorem logVol_literal {ls : ℕ} (hls : 1 ≤ ls) (c : ℕ → ℝ) (d D : ℝ) :
    logVol ls (literalShift ls c d D) = logQ ls D - logTheta sq ls d D - logVol ls c := by
  have : literalShift ls c d D = fun j => rhoQ ls D j + (-(rhoTheta ls d D j) + -(c j)) := by
    funext j; simp [literalShift]; ring
  rw [this, logVol_add, logVol_add, logVol_rhoQ hls]
  simp [logVol, Finset.sum_neg_distrib]
  rw [← logVol_rhoTheta]; simp [logVol]; ring

/-- The literal transport is not log-volume preserving when Corollary 3.12 is
strict, so it cannot be used in `multiradialComparison_of_hull`. -/
theorem literal_not_volPreserving {ls : ℕ} (hls : 1 ≤ ls) {c : ℕ → ℝ} {d D : ℝ}
    (h : logQ ls D < logTheta sq ls d D + logVol ls c) :
    ¬ VolPreserving ls (literalShift ls c d D) := by
  intro hs
  have h0 : logVol ls (literalShift ls c d D) = 0 := by
    unfold logVol; rw [show ∑ j ∈ labels ls, literalShift ls c d D j = 0 from hs, mul_zero]
  rw [logVol_literal hls] at h0
  linarith

end Cor312
