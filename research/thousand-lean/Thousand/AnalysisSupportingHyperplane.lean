import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Analysis.LocallyConvex.SeparatingDual
import Mathlib.Analysis.Convex.Intrinsic

/-! # The supporting hyperplane theorem -/

open Set

namespace Thousand.SupportingHyperplane

/-- Q1134296, **Supporting hyperplane theorem**: let `S` be a convex set with nonempty interior in a real
topological vector space and `x₀` a boundary point of `S`. Then there is a nonzero continuous linear
functional `f` with `f x ≤ f x₀` for all `x ∈ S`: the closed hyperplane `f = f x₀` passes through `x₀`
and `S` lies on one side of it. -/
theorem exists_supporting_hyperplane {E : Type*} [TopologicalSpace E] [AddCommGroup E] [Module ℝ E]
    [IsTopologicalAddGroup E] [ContinuousSMul ℝ E] {S : Set E} (hS : Convex ℝ S)
    (hne : (interior S).Nonempty) {x₀ : E} (hx : x₀ ∈ frontier S) :
    ∃ f : StrongDual ℝ E, f ≠ 0 ∧ ∀ x ∈ S, f x ≤ f x₀ := by
  exact geometric_hahn_banach_of_nonempty_interior_point hS hx.2 hne

/-- The supporting hyperplane theorem in finite dimension, without a condition on the interior: every
boundary point `x₀` of a convex set `S` has a supporting hyperplane. -/
theorem exists_supporting_hyperplane_finiteDimensional {E : Type*} [NormedAddCommGroup E]
    [NormedSpace ℝ E] [FiniteDimensional ℝ E] {S : Set E} (hS : Convex ℝ S) {x₀ : E}
    (hx : x₀ ∈ frontier S) : ∃ f : StrongDual ℝ E, f ≠ 0 ∧ ∀ x ∈ S, f x ≤ f x₀ := by
  by_cases hne : (interior S).Nonempty
  · exact exists_supporting_hyperplane hS hne hx
  -- `S` lies in a proper affine subspace, and so does `x₀`
  have hspan : affineSpan ℝ S ≠ ⊤ := fun h => hne (hS.interior_nonempty_iff_affineSpan_eq_top.2 h)
  have hx' : x₀ ∈ affineSpan ℝ S := by
    have hc : IsClosed (affineSpan ℝ S : Set E) := AffineSubspace.closed_of_finiteDimensional _
    exact closure_minimal (subset_affineSpan ℝ S) hc hx.1
  have hdir : (affineSpan ℝ S).direction < ⊤ := by
    rw [lt_top_iff_ne_top]
    exact fun h => hspan ((AffineSubspace.direction_eq_top_iff_of_nonempty ⟨x₀, hx'⟩).1 h)
  obtain ⟨f, hf0, hf⟩ := Submodule.exists_le_ker_of_lt_top _ hdir
  refine ⟨LinearMap.toContinuousLinearMap f, by simpa using hf0, fun x hxS => ?_⟩
  have h1 : x - x₀ ∈ (affineSpan ℝ S).direction := by
    simpa using AffineSubspace.vsub_mem_direction (subset_affineSpan ℝ S hxS) hx'
  have h2 : f (x - x₀) = 0 := hf h1
  rw [map_sub, sub_eq_zero] at h2
  simpa using h2.le

end Thousand.SupportingHyperplane
