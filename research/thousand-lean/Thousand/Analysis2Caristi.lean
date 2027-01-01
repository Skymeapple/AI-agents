import Mathlib.Topology.MetricSpace.Cauchy
import Mathlib.Topology.Semicontinuity.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Analysis.SpecificLimits.Basic

/-! # Caristi's fixed-point theorem and Ekeland's variational principle -/

open Filter Topology Set Metric

namespace Thousand.Caristi

variable {X : Type*} [MetricSpace X] [CompleteSpace X] {φ : X → ℝ}

/-- Ekeland's variational principle (normalised form): below every point `x₀` there is a point `x` that is
minimal for the order `d(x, y) ≤ φ x - φ y`. -/
theorem ekeland (hφ : LowerSemicontinuous φ) (hb : BddBelow (range φ)) (x₀ : X) :
    ∃ x, dist x₀ x ≤ φ x₀ - φ x ∧ ∀ y, dist x y ≤ φ x - φ y → y = x := by
  let S : X → Set X := fun x => {y | dist x y ≤ φ x - φ y}
  have hself : ∀ x, x ∈ S x := fun x => by simp [S]
  have htrans : ∀ {x y z}, y ∈ S x → z ∈ S y → z ∈ S x := fun {x y z} h1 h2 => by
    simp only [S, mem_setOf_eq] at h1 h2 ⊢; linarith [dist_triangle x y z]
  have hclosed : ∀ x, IsClosed (S x) := fun x => by
    have h1 : LowerSemicontinuous fun y => dist x y + φ y :=
      (continuous_const.dist continuous_id).lowerSemicontinuous.add hφ
    have h2 : S x = (fun y => dist x y + φ y) ⁻¹' Iic (φ x) := by
      ext y; simp only [S, mem_setOf_eq, mem_preimage, mem_Iic]; constructor <;> intro h <;> linarith
    rw [h2]; exact h1.isClosed_preimage _
  have hbS : ∀ x, BddBelow (φ '' S x) := fun x => hb.mono (image_subset_range _ _)
  have hstep : ∀ (n : ℕ) x, ∃ y ∈ S x, φ y < sInf (φ '' S x) + (1 / 2 : ℝ) ^ n := fun n x => by
    obtain ⟨_, ⟨y, hy, rfl⟩, h⟩ := exists_lt_of_csInf_lt (Set.Nonempty.image φ ⟨x, hself x⟩)
      (lt_add_of_pos_right (sInf (φ '' S x)) (by positivity : (0 : ℝ) < (1 / 2) ^ n))
    exact ⟨y, hy, h⟩
  choose g hgS hg using hstep
  let u : ℕ → X := fun n => Nat.rec x₀ (fun n x => g n x) n
  have hu : ∀ n, u (n + 1) = g n (u n) := fun n => rfl
  have hmem : ∀ n m, n ≤ m → u m ∈ S (u n) := fun n m h => by
    induction m, h using Nat.le_induction with
    | base => exact hself _
    | succ m _ ih => rw [hu]; exact htrans ih (hgS _ _)
  have hsmall : ∀ n, ∀ y ∈ S (u (n + 1)), dist (u (n + 1)) y ≤ (1 / 2 : ℝ) ^ n := fun n y hy => by
    have h1 : sInf (φ '' S (u n)) ≤ φ y :=
      csInf_le (hbS _) ⟨y, htrans (hmem n (n + 1) n.le_succ) hy, rfl⟩
    have h2 := hg n (u n)
    rw [← hu] at h2
    have h3 : dist (u (n + 1)) y ≤ φ (u (n + 1)) - φ y := hy
    linarith
  have hlim0 : Tendsto (fun n : ℕ => (1 / 2 : ℝ) ^ n) atTop (𝓝 0) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
  have hcau : CauchySeq fun n => u (n + 1) :=
    cauchySeq_of_le_tendsto_0' (fun n : ℕ => (1 / 2 : ℝ) ^ n)
      (fun n m h => hsmall n (u (m + 1)) (hmem (n + 1) (m + 1) (by omega))) hlim0
  obtain ⟨x, hx⟩ := cauchySeq_tendsto_of_complete hcau
  have hxS : ∀ n, x ∈ S (u n) := fun n => (hclosed _).mem_of_tendsto hx
    (eventually_atTop.2 ⟨n, fun m hm => hmem n (m + 1) (by omega)⟩)
  refine ⟨x, hxS 0, fun y hy => ?_⟩
  have h1 : Tendsto (fun n => u (n + 1)) atTop (𝓝 y) := by
    rw [tendsto_iff_dist_tendsto_zero]
    exact squeeze_zero (fun _ => dist_nonneg) (fun n => hsmall n y (htrans (hxS (n + 1)) hy)) hlim0
  exact tendsto_nhds_unique h1 hx

/-- Q2287393, **Caristi fixed-point theorem**: let `X` be a nonempty complete metric space, `T : X → X` any
map and `φ : X → ℝ` a lower semicontinuous function bounded below with `d(x, T x) ≤ φ x - φ (T x)` for all
`x`. Then `T` has a fixed point. -/
theorem caristi [Nonempty X] (hφ : LowerSemicontinuous φ) (hb : BddBelow (range φ)) (T : X → X)
    (hT : ∀ x, dist x (T x) ≤ φ x - φ (T x)) : ∃ x, T x = x := by
  obtain ⟨x, -, hx⟩ := ekeland hφ hb (Classical.arbitrary X)
  exact ⟨x, hx _ (hT x)⟩

end Thousand.Caristi
