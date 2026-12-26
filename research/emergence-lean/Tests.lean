import Sol.Norm
import Sol.Noisy
import Sol.Lam

/-!
# Tests for the definitions in `Challenge.lean`

Positive and negative instances, boundary cases for each hypothesis, and consistency
checks between definitions. Nothing here uses `sorry`.
-/

namespace Emergence

open Finset

/-! ## Definitions agree with the textbook forms -/

/-- `indeg f id` is the ordinary in-degree. -/
theorem indeg_id {n : ℕ} (f : Fin n → Fin n) (y : Fin n) :
    indeg f id y = #(univ.filter fun x => f x = y) := by
  simp [indeg]

/-- `EI f id` is the formula in the source: `log₂ n − (1/n) Σ_y d_y log₂ d_y`. -/
theorem EI_id {n : ℕ} (f : Fin n → Fin n) :
    EI f id = Real.logb 2 n -
      (∑ y, (#(univ.filter fun x => f x = y) : ℝ) *
        Real.logb 2 #(univ.filter fun x => f x = y)) / n := by
  simp [EI, blocks, indeg]

/-- The deterministic EI is the kernel EI of the 0/1 transition matrix. -/
theorem EIs_indicator {n : ℕ} (f : Fin n → Fin n) (hn : 0 < n) :
    EIs (fun x y : Fin n => if f x = y then (1 : ℝ) else 0) = EI f id := by
  classical
  have hnR : (n : ℝ) ≠ 0 := by positivity
  have hcol : ∀ y : Fin n, (∑ z, if f z = y then (1 : ℝ) else 0) = indeg f id y := by
    intro y; rw [indeg_id]; simp
  have hpos : ∀ x : Fin n, 0 < indeg f id (f x) := by
    intro x; rw [indeg_id]; exact Finset.card_pos.mpr ⟨x, by simp⟩
  have hrow : ∀ x : Fin n,
      (∑ y, (if f x = y then (1 : ℝ) else 0) *
        Real.logb 2 ((if f x = y then (1 : ℝ) else 0) / ((indeg f id y : ℝ) / n))) =
      Real.logb 2 n - Real.logb 2 (indeg f id (f x)) := by
    intro x
    have hd : (indeg f id (f x) : ℝ) ≠ 0 := by exact_mod_cast (hpos x).ne'
    rw [Finset.sum_eq_single (f x)]
    · simp only [ite_true, one_mul]
      rw [one_div_div, Real.logb_div hnR hd]
    · intro b _ hb; simp [Ne.symm hb]
    · simp
  have hfib : (∑ x, Real.logb 2 (indeg f id (f x))) =
      ∑ y, (indeg f id y : ℝ) * Real.logb 2 (indeg f id y) := by
    rw [← Finset.sum_fiberwise_of_maps_to (g := f) (t := univ) (fun _ _ => Finset.mem_univ _)]
    apply Finset.sum_congr rfl
    intro y _
    rw [Finset.sum_congr rfl (g := fun _ => Real.logb 2 (indeg f id y))]
    · simp [indeg_id]
    · intro x hx
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hx
      rw [hx]
  unfold EIs
  simp only [hcol, hrow, Fintype.card_fin, Finset.sum_sub_distrib, Finset.sum_const,
    Finset.card_univ, nsmul_eq_mul, hfib]
  unfold EI
  rw [blocks_id]
  field_simp

/-- A cycle representative is a periodic point in Mathlib's sense. -/
theorem IsCycleRep.periodic {n : ℕ} {f : Fin n → Fin n} {x : Fin n} (h : IsCycleRep f x) :
    x ∈ Function.periodicPts f := by
  obtain ⟨⟨k, hk, hx⟩, -⟩ := h
  exact ⟨k, by simp at hk; omega, hx⟩

/-- The factor in `lam` is the likelihood ratio of one arrow in the source's model:
`ε + 2r` across colours, `ε` within, with `ε = 1 − r`. -/
theorem lam_factor (r : ℚ) (a b : Bool) :
    1 - r * sgn a * sgn b = (1 - r) + if a ≠ b then 2 * r else 0 := by
  cases a <;> cases b <;> simp [sgn] <;> ring

/-- `macroK` is the lumping of `microK`: summing a row over a block gives the macro entry. -/
theorem microK_lumps (m : ℕ) (ε : ℝ) (hm : 1 ≤ m) (a b : Bool) (i : Fin m) :
    ∑ j, microK m ε (a, i) (b, j) = macroK ε a b := by
  have : (m : ℝ) ≠ 0 := by positivity
  cases a <;> cases b <;> simp [microK, macroK] <;> field_simp

/-- Rows of `macroK` sum to 1. -/
theorem macroK_row (ε : ℝ) (a : Bool) : ∑ b, macroK ε a b = 1 := by
  cases a <;> simp [macroK] <;> ring

/-! ## Positive and negative instances -/

/-- `0 ↔ 1`, with `2` and `3` feeding `0`: merging `{1,2,3}` gives a swap. EI emergent. -/
example : EIEmergent (![1, 0, 0, 0] : Fin 4 → Fin 4) :=
  ⟨![0, 1, 1, 1], by decide, (EI_lt_iff _ _ (by norm_num)).mpr (by decide)⟩

/-- A constant map has no EI emergence. -/
example : ¬ EIEmergent (![0, 0, 0] : Fin 3 → Fin 3) := by
  rw [eiEmergent_iff]; decide +kernel

/-- A permutation has no EI emergence: it already has the maximal EI. -/
example : ¬ EIEmergent (![1, 2, 0] : Fin 3 → Fin 3) := by
  rw [eiEmergent_iff]; decide +kernel

/-- Normalised emergence: a 2-cycle with a tail. -/
example : NormEmergent (![1, 0, 0] : Fin 3 → Fin 3) := by
  rw [normEmergent_iff_nat _ (by norm_num)]; decide +kernel

/-- A tree on one fixed point: the exceptional class, no normalised emergence. -/
example : ¬ NormEmergent (![0, 0, 1] : Fin 3 → Fin 3) := by
  rw [normEmergent_iff_nat _ (by norm_num)]; decide +kernel

/-- A permutation: the micro level already scores 1. -/
example : ¬ NormEmergent (![1, 2, 0] : Fin 3 → Fin 3) := by
  rw [normEmergent_iff_nat _ (by norm_num)]; decide +kernel

example : ClearEmergent (![0, 0, 1] : Fin 3 → Fin 3) := by
  rw [clearEmergent_iff]; decide

example : ¬ ClearEmergent (![1, 2, 0] : Fin 3 → Fin 3) := by
  rw [clearEmergent_iff]; decide

/-- The three measures differ: this map is "clear" and normalised emergent, another is
"clear" only. -/
example : ClearEmergent (![0, 0, 1] : Fin 3 → Fin 3) ∧ ¬ NormEmergent (![0, 0, 1] : Fin 3 → Fin 3) := by
  rw [clearEmergent_iff, normEmergent_iff_nat _ (by norm_num)]; decide +kernel

/-! ## Boundary cases: each hypothesis is needed -/

/-- `NormCountStatement` needs `2 ≤ n`: the equation is false at `n = 1`. -/
example : ¬ (count 1 NormEmergent + 1 ^ (1 - 1) + Nat.factorial 1 = 1 ^ 1) := by
  simp

/-- `E2PosStatement` needs `2 ≤ m`: with two states the gain is zero. -/
example (ε : ℝ) (h0 : 0 ≤ ε) (h1 : ε ≤ 1) : effS (macroK ε) - effS (microK 1 ε) = 0 := by
  rw [e2_proof 1 ε le_rfl h0 h1]; simp

/-- `E2PosStatement` needs `ε < 1`: at `ε = 1` the gain is zero. -/
example (m : ℕ) (hm : 1 ≤ m) : effS (macroK 1) - effS (microK m 1) = 0 := by
  rw [effS_macroK, effS_microK m 1 hm]; norm_num [gEI]

/-- Not vacuous: at `ε = 0` both levels carry exactly one bit. -/
example (m : ℕ) (hm : 1 ≤ m) : EIs (microK m 0) = 1 ∧ EIs (macroK 0) = 1 := by
  rw [EIs_microK m 0 hm, EIs_macroK]; simp [gEI]

/-! ## The likelihood-ratio identity at sample points -/

/-- Two fixed points at `r = 1/2`: `Λ = (1 − r)² = 1/4`. -/
example : lam (![0, 1] : Fin 2 → Fin 2) (1 / 2) = 1 / 4 ∧
    cycleProd (![0, 1] : Fin 2 → Fin 2) (1 / 2) = 1 / 4 := by decide +kernel

/-- No noise (`r = 1`): an even cycle is twice as likely under the planted model. -/
example : lam (![1, 0] : Fin 2 → Fin 2) 1 = 2 := by decide +kernel

/-- No noise (`r = 1`): an odd cycle cannot occur under the planted model. -/
example : lam (![1, 2, 0] : Fin 3 → Fin 3) 1 = 0 := by decide +kernel

/-- A tail contributes nothing: `0 ↔ 1` with `2 → 0` has the same `Λ` as the bare swap. -/
example : lam (![1, 0, 0] : Fin 3 → Fin 3) (3 / 10) = lam (![1, 0] : Fin 2 → Fin 2) (3 / 10) := by
  decide +kernel

/-- The representative of the 3-cycle is its least point, and its length is 3. -/
example : IsCycleRep (![1, 2, 0] : Fin 3 → Fin 3) 0 ∧ ¬ IsCycleRep (![1, 2, 0] : Fin 3 → Fin 3) 1 ∧
    orbitLen (![1, 2, 0] : Fin 3 → Fin 3) 0 = 3 := by decide +kernel

/-- A point on a tail is not a cycle representative. -/
example : ¬ IsCycleRep (![1, 0, 0] : Fin 3 → Fin 3) 2 := by decide +kernel

end Emergence
