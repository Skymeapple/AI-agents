import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.MeasureTheory.Function.L2Space

/-! # Lauricella's theorem on closed orthonormal systems -/

open Filter Topology
open scoped InnerProductSpace ComplexConjugate

namespace Thousand.Lauricella

variable {𝕜 E : Type*} [RCLike 𝕜] [NormedAddCommGroup E] [InnerProductSpace 𝕜 E]

/-- A system of vectors is **closed** if its finite linear combinations approximate every vector. In `L²` this is approximation in the mean. -/
def IsClosedSystem {ι : Type*} (u : ι → E) : Prop := (Submodule.span 𝕜 (Set.range u)).topologicalClosure = ⊤

/-- Bessel's identity for finite sums. -/
lemma norm_sub_sum_sq {ι : Type*} {v : ι → E} (hv : Orthonormal 𝕜 v) (x : E) (s : Finset ι) :
    ‖x - ∑ i ∈ s, ⟪v i, x⟫_𝕜 • v i‖ ^ 2 = ‖x‖ ^ 2 - ∑ i ∈ s, ‖⟪v i, x⟫_𝕜‖ ^ 2 := by
  classical
  have h₂ : (∑ i ∈ s, ∑ j ∈ s, ⟪v i, x⟫_𝕜 * ⟪x, v j⟫_𝕜 * ⟪v j, v i⟫_𝕜) = (∑ k ∈ s, ⟪v k, x⟫_𝕜 * ⟪x, v k⟫_𝕜 : 𝕜) :=
    hv.inner_left_right_finset
  have h₃ : ∀ z : 𝕜, RCLike.re (z * conj z) = ‖z‖ ^ 2 := by
    intro z
    simp only [RCLike.mul_conj]
    norm_cast
  rw [@norm_sub_sq 𝕜, sub_add]
  simp only [@InnerProductSpace.norm_sq_eq_re_inner 𝕜 E, inner_sum, sum_inner]
  simp only [inner_smul_right, two_mul, inner_smul_left, inner_conj_symm, ← mul_assoc, h₂, add_sub_cancel_right, sub_right_inj]
  simp only [map_sum, ← inner_conj_symm x, ← h₃]

/-- Q6501470, **Lauricella's theorem**, in a Hilbert space: let `v` be a closed orthonormal system. An orthonormal system `u` is closed if and only if the
Fourier series `∑ ⟪u i, v k⟫ u i` of every member `v k` of the known system converges to `v k`, and also if and only if Parseval's equation
`∑ |⟪u i, v k⟫|² = 1` holds for every `v k`. (A system is closed if and only if Parseval's equation holds for every vector `x`; the
theorem says that it is enough to check the members of one known closed system.) The classical case is the space `L²(a, b)`, where convergence is convergence in
the mean. -/
theorem lauricella [CompleteSpace E] {ι κ : Type*} {u : ι → E} (hu : Orthonormal 𝕜 u) {v : κ → E} (hv : Orthonormal 𝕜 v)
    (hvc : IsClosedSystem (𝕜 := 𝕜) v) :
    (IsClosedSystem (𝕜 := 𝕜) u ↔ ∀ k, HasSum (fun i => ⟪u i, v k⟫_𝕜 • u i) (v k)) ∧
    (IsClosedSystem (𝕜 := 𝕜) u ↔ ∀ k, HasSum (fun i => ‖⟪u i, v k⟫_𝕜‖ ^ 2) 1) ∧
    (IsClosedSystem (𝕜 := 𝕜) u ↔ ∀ x, HasSum (fun i => ‖⟪u i, x⟫_𝕜‖ ^ 2) (‖x‖ ^ 2)) := by
  have h1 : IsClosedSystem (𝕜 := 𝕜) u → ∀ x, HasSum (fun i => ⟪u i, x⟫_𝕜 • u i) x := fun h x => by
    have h2 := (HilbertBasis.mk hu h.ge).hasSum_repr x
    simpa [HilbertBasis.repr_apply_apply] using h2
  have h2 : (∀ k, HasSum (fun i => ⟪u i, v k⟫_𝕜 • u i) (v k)) → IsClosedSystem (𝕜 := 𝕜) u := fun h => by
    have h3 : Set.range v ⊆ (Submodule.span 𝕜 (Set.range u)).topologicalClosure := by
      rintro _ ⟨k, rfl⟩
      refine (Submodule.isClosed_topologicalClosure _).mem_of_tendsto (h k) (Filter.Eventually.of_forall fun s => ?_)
      exact Submodule.le_topologicalClosure _ (Submodule.sum_mem _ fun i _ => Submodule.smul_mem _ _ (Submodule.subset_span ⟨i, rfl⟩))
    refine top_le_iff.1 ?_
    rw [← show _ = ⊤ from hvc]
    exact Submodule.topologicalClosure_minimal _ (Submodule.span_le.2 h3) (Submodule.isClosed_topologicalClosure _)
  have h3 : ∀ x, HasSum (fun i => ⟪u i, x⟫_𝕜 • u i) x ↔ HasSum (fun i => ‖⟪u i, x⟫_𝕜‖ ^ 2) (‖x‖ ^ 2) := fun x => by
    simp only [HasSum, SummationFilter.unconditional_filter]
    have h4 : (fun s : Finset ι => ‖x‖ ^ 2 - ∑ i ∈ s, ‖⟪u i, x⟫_𝕜‖ ^ 2) = fun s => ‖x - ∑ i ∈ s, ⟪u i, x⟫_𝕜 • u i‖ ^ 2 :=
      funext fun s => (norm_sub_sum_sq hu x s).symm
    constructor
    · intro h
      have h5 : Tendsto (fun s : Finset ι => ‖x - ∑ i ∈ s, ⟪u i, x⟫_𝕜 • u i‖ ^ 2) atTop (𝓝 0) := by
        simpa using ((tendsto_const_nhds (x := x)).sub h).norm.pow 2
      rw [← h4] at h5
      have h6 := (tendsto_const_nhds (x := ‖x‖ ^ 2)).sub h5
      rw [sub_zero] at h6
      exact h6.congr fun s => by ring
    · intro h
      have h5 := (tendsto_const_nhds (x := ‖x‖ ^ 2)).sub h
      rw [h4, sub_self] at h5
      have h6 := h5.sqrt
      simp only [Real.sqrt_sq (norm_nonneg _), Real.sqrt_zero] at h6
      have h7 := (tendsto_const_nhds (x := x)).sub (tendsto_zero_iff_norm_tendsto_zero.2 h6)
      simpa using h7
  have h4 : IsClosedSystem (𝕜 := 𝕜) u ↔ ∀ k, HasSum (fun i => ⟪u i, v k⟫_𝕜 • u i) (v k) := ⟨fun h k => h1 h _, h2⟩
  refine ⟨h4, h4.trans (forall_congr' fun k => ?_), fun h x => (h3 x).1 (h1 h x), fun h => h2 fun k => (h3 _).2 (h _)⟩
  rw [h3, hv.1, one_pow]

end Thousand.Lauricella
