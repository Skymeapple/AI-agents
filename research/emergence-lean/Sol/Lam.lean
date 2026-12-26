import Sol.Enum

namespace Emergence

open Finset

/-- Sample values of `r`, including the range `[0, 1]` used in the source. -/
def lamSamples : List ℚ := [0, 1 / 2, 1, 3 / 10, -1, 2, -3]

/-- The identity at the sample points, for one size `n`. -/
def LamSamplesAt (n : ℕ) [NeZero n] : Prop :=
  ∀ i ∈ range (n ^ n), ∀ r ∈ lamSamples, lam (dec n i) r = cycleProd (dec n i) r

instance (n : ℕ) [NeZero n] : Decidable (LamSamplesAt n) := by
  unfold LamSamplesAt; infer_instance

theorem lam_samples (n : ℕ) [NeZero n] (h : LamSamplesAt n) (f : Fin n → Fin n) :
    ∀ r ∈ lamSamples, lam f r = cycleProd f r := by
  obtain ⟨i, hi, rfl⟩ := (exists_map_iff n (fun g => g = f)).mp ⟨f, rfl⟩
  exact h i hi

theorem lamSamples_1 : LamSamplesAt 1 := by decide +kernel
theorem lamSamples_2 : LamSamplesAt 2 := by decide +kernel
theorem lamSamples_3 : LamSamplesAt 3 := by decide +kernel

end Emergence
