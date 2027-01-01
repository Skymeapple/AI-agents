import Mathlib.Geometry.Euclidean.Projection
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Integral.Average
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Tactic

/-! # Moments of inertia: the parallel axis theorem and the perpendicular axis theorem

The distribution of the mass of a body is a finite measure on a Euclidean space; point masses and densities are special cases. -/

namespace Thousand.Inertia

open MeasureTheory RealInnerProductSpace EuclideanGeometry

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [MeasurableSpace E] [BorelSpace E]

/-- The axis through the point `p` with the direction `u`. -/
def axis (p u : E) : AffineSubspace ℝ E := AffineSubspace.mk' p (ℝ ∙ u)

/-- The moment of inertia of the mass distribution `μ` about the axis through `p` in the direction `u`: the integral of the square
of the distance to the axis. -/
noncomputable def moment (μ : Measure E) (p u : E) : ℝ := ∫ x, Metric.infDist x (axis p u) ^ 2 ∂μ

/-- The component orthogonal to `u`. -/
noncomputable def perp (u : E) : E →L[ℝ] E := ContinuousLinearMap.id ℝ E - (ℝ ∙ u).starProjection

theorem infDist_axis (x p u : E) : Metric.infDist x (axis p u) = ‖perp u x - perp u p‖ := by
  have : Nonempty (axis p u) := ⟨⟨p, AffineSubspace.self_mem_mk' p _⟩⟩
  have hd : (axis p u).direction = ℝ ∙ u := AffineSubspace.direction_mk' _ _
  have : (axis p u).direction.HasOrthogonalProjection := by rw [hd]; infer_instance
  have hq : ((ℝ ∙ u).starProjection (x - p) + p) ∈ axis p u := by
    rw [axis, AffineSubspace.mem_mk', vsub_eq_sub, add_sub_cancel_right]
    exact Submodule.starProjection_apply_mem _ _
  have hp : (orthogonalProjection (axis p u) x : E) = (ℝ ∙ u).starProjection (x - p) + p := by
    refine (coe_orthogonalProjection_eq_iff_mem).2 ⟨hq, ?_⟩
    rw [hd, vsub_eq_sub]
    have := Submodule.sub_starProjection_mem_orthogonal (K := ℝ ∙ u) (x - p)
    convert this using 1; abel
  rw [← dist_orthogonalProjection_eq_infDist, hp, dist_eq_norm, ← map_sub]
  congr 1; simp [perp]; abel

/-- Q828284, **Parallel axis theorem** (Huygens–Steiner theorem): the moment of inertia of a body about any axis is the moment about
the parallel axis through the centre of mass plus the total mass times the square of the distance of the two axes (the distance of
a point of one axis from the other axis). -/
theorem parallel_axis [CompleteSpace E] (μ : Measure E) [IsFiniteMeasure μ] (h2 : MemLp id 2 μ) (p u : E) :
    moment μ p u = moment μ (⨍ x, x ∂μ) u + μ.real Set.univ * Metric.infDist p (axis (⨍ x, x ∂μ) u) ^ 2 := by
  set c := ⨍ x, x ∂μ
  simp only [moment, infDist_axis]
  have hQ : MemLp (fun x => perp u x - perp u c) 2 μ := ((perp u).comp_memLp' h2).sub (memLp_const _)
  have i1 : Integrable (fun x => ‖perp u x - perp u c‖ ^ 2) μ := hQ.integrable_norm_pow (by norm_num)
  have i0 : Integrable (fun x : E => x) μ := h2.integrable (by norm_num)
  have i2 : Integrable (fun x => perp u x - perp u c) μ := hQ.integrable (by norm_num)
  have hz : ∫ x, (perp u x - perp u c) ∂μ = 0 := by
    rw [integral_sub ((perp u).integrable_comp i0) (integrable_const _), (perp u).integral_comp_comm i0, integral_const,
      ← map_smul, ← map_sub, measureReal_def, ← measureReal_def, measure_smul_average, sub_self, map_zero]
  have e : ∀ x, ‖perp u x - perp u p‖ ^ 2 =
      ‖perp u x - perp u c‖ ^ 2 - 2 * ⟪perp u p - perp u c, perp u x - perp u c⟫ + ‖perp u p - perp u c‖ ^ 2 := by
    intro x
    rw [← sub_sub_sub_cancel_right (perp u x) (perp u p) (perp u c), @norm_sub_sq ℝ, real_inner_comm]; rfl
  simp_rw [e]
  have i3 : Integrable (fun x => 2 * ⟪perp u p - perp u c, perp u x - perp u c⟫) μ := (i2.const_inner _).const_mul 2
  have i4 : Integrable (fun x => ‖perp u x - perp u c‖ ^ 2 - 2 * ⟪perp u p - perp u c, perp u x - perp u c⟫) μ := i1.sub i3
  rw [integral_add i4 (integrable_const _), integral_sub i1 i3, integral_const_mul, integral_inner i2, hz, inner_zero_right, integral_const, smul_eq_mul]
  ring

/-- Q995926, **Perpendicular axis theorem**: for a plane lamina (the mass lies in the plane through `p` orthogonal to the third vector of an
orthonormal basis of the space), the moment of inertia about the axis through `p` orthogonal to the plane is the sum of the moments
about the two perpendicular axes through `p` in the plane. -/
theorem perpendicular_axis (μ : Measure E) [IsFiniteMeasure μ] (h2 : MemLp id 2 μ) (b : OrthonormalBasis (Fin 3) ℝ E) (p : E)
    (hμ : ∀ᵐ x ∂μ, ⟪b 2, x - p⟫ = 0) : moment μ p (b 2) = moment μ p (b 0) + moment μ p (b 1) := by
  have hi : ∀ u, Integrable (fun x => Metric.infDist x (axis p u) ^ 2) μ := by
    intro u
    simp only [infDist_axis]
    exact (((perp u).comp_memLp' h2).sub (memLp_const _)).integrable_norm_pow (by norm_num)
  rw [moment, moment, moment, ← integral_add (hi _) (hi _)]
  refine integral_congr_ae ?_
  filter_upwards [hμ] with x hx
  have e : ∀ i, Metric.infDist x (axis p (b i)) ^ 2 = ‖x - p‖ ^ 2 - ⟪b i, x - p⟫ ^ 2 := by
    intro i
    have hn : ‖b i‖ = 1 := b.orthonormal.1 i
    have hq : perp (b i) x - perp (b i) p = (x - p) - ⟪b i, x - p⟫ • b i := by
      rw [← map_sub]; change (x - p) - (ℝ ∙ b i).starProjection (x - p) = _
      rw [Submodule.starProjection_unit_singleton ℝ hn]
    rw [infDist_axis, hq, @norm_sub_sq ℝ, real_inner_smul_right, norm_smul, hn, real_inner_comm, Real.norm_eq_abs, mul_one, sq_abs]
    simp only [RCLike.re_to_real]; ring
  have hs : ‖x - p‖ ^ 2 = ∑ i, ⟪b i, x - p⟫ ^ 2 := by
    rw [← b.sum_sq_norm_inner_right (x - p)]; simp
  rw [Fin.sum_univ_three, hx] at hs
  simp only [e, hx, hs]; ring

end Thousand.Inertia
