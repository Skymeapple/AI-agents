import Mathlib

/-!
# Differentiability of convex functions and equivalent norms (entries 56, 69)
-/

open Filter Topology Set

namespace Undergrad.Convex

variable {S : Set ℝ} {f : ℝ → ℝ} {x : ℝ}

/-- Entry 56. At every interior point of its domain a convex function has a left and a right
derivative, and the left derivative is at most the right derivative. -/
theorem hasDerivWithinAt_left_right (hf : ConvexOn ℝ S f) (hx : x ∈ interior S) :
    ∃ l r : ℝ, l ≤ r ∧ HasDerivWithinAt f l (Iio x) x ∧ HasDerivWithinAt f r (Ioi x) x :=
  ⟨_, _, hf.leftDeriv_le_rightDeriv_of_mem_interior hx, hf.hasDerivWithinAt_leftDeriv_of_mem_interior hx,
    hf.hasDerivWithinAt_rightDeriv_of_mem_interior hx⟩

/-- A convex function is differentiable at the interior points where its right derivative is
continuous. -/
theorem differentiableAt_of_continuousAt_rightDeriv (hf : ConvexOn ℝ S f) (hx : x ∈ interior S)
    (hc : ContinuousWithinAt (fun y ↦ derivWithin f (Ioi y) y) (interior S) x) :
    DifferentiableAt ℝ f x := by
  have hr := hf.hasDerivWithinAt_rightDeriv_of_mem_interior hx
  have hl := hf.hasDerivWithinAt_leftDeriv_of_mem_interior hx
  have hle := hf.leftDeriv_le_rightDeriv_of_mem_interior hx
  have hge : derivWithin f (Ioi x) x ≤ derivWithin f (Iio x) x := by
    have hmem : interior S ∈ 𝓝 x := isOpen_interior.mem_nhds hx
    have hc' : Tendsto (fun y ↦ derivWithin f (Ioi y) y) (𝓝[<] x)
        (𝓝 (derivWithin f (Ioi x) x)) :=
      (hc.continuousAt hmem).tendsto.mono_left nhdsWithin_le_nhds
    refine le_of_tendsto hc' ?_
    filter_upwards [self_mem_nhdsWithin, nhdsWithin_le_nhds hmem] with y hy hyS
    exact (hf.rightDeriv_le_slope_of_mem_interior hyS (interior_subset hx) hy).trans
      (hf.slope_le_leftDeriv_of_mem_interior (interior_subset hyS) hx hy)
  have heq := le_antisymm hle hge
  rw [heq] at hl
  have this := (hasDerivWithinAt_Iio_iff_Iic.1 hl).union (hasDerivWithinAt_Ioi_iff_Ici.1 hr)
  rw [Iic_union_Ici] at this
  exact (hasDerivWithinAt_univ.1 this).differentiableAt

/-- Entry 56. A convex function of a real variable is differentiable at all but at most countably many
interior points of its domain. -/
theorem countable_not_differentiableAt (hf : ConvexOn ℝ S f) :
    {x ∈ interior S | ¬ DifferentiableAt ℝ f x}.Countable := by
  refine hf.monotoneOn_rightDeriv.countable_not_continuousWithinAt.mono ?_
  rintro x ⟨hx, hd⟩
  exact ⟨hx, fun hc ↦ hd (differentiableAt_of_continuousAt_rightDeriv hf hx hc)⟩

/-- Entry 56. On the set of interior points where a convex function is differentiable, its derivative
is nondecreasing. -/
theorem monotoneOn_deriv (hf : ConvexOn ℝ S f) :
    MonotoneOn (deriv f) {x ∈ interior S | DifferentiableAt ℝ f x} := by
  intro x hx y hy hxy
  have h := hf.monotoneOn_rightDeriv hx.1 hy.1 hxy
  simp only at h
  rwa [hx.2.derivWithin (uniqueDiffWithinAt_Ioi x), hy.2.derivWithin (uniqueDiffWithinAt_Ioi y)] at h

end Undergrad.Convex

namespace Undergrad.EquivalentNorms

variable {𝕜 E : Type*} [RCLike 𝕜] [AddCommGroup E] [Module 𝕜 E]

/-- Entry 69. Two norms `N₁, N₂` on a real or complex vector space are equivalent if
`c N₁ ≤ N₂ ≤ C N₁` for some positive constants `c, C`. A norm is represented by a seminorm vanishing
only at `0`; the definition does not need this condition. -/
def Equivalent (N₁ N₂ : Seminorm 𝕜 E) : Prop :=
  ∃ c > 0, ∃ C > 0, ∀ x, c * N₁ x ≤ N₂ x ∧ N₂ x ≤ C * N₁ x

/-- The topology on `E` whose open sets are the unions of balls of `N`. -/
abbrev topology (N : Seminorm 𝕜 E) : TopologicalSpace E :=
  N.toSeminormedAddCommGroup.toUniformSpace.toTopologicalSpace

theorem mem_nhds_iff (N : Seminorm 𝕜 E) (x : E) (s : Set E) :
    s ∈ @nhds E (topology N) x ↔ ∃ ε > 0, ∀ y, N (y - x) < ε → y ∈ s := by
  let := N.toSeminormedAddCommGroup
  rw [Metric.mem_nhds_iff]
  simp only [Metric.ball, dist_eq_norm, subset_def, mem_ofPred_eq]
  rfl

theorem mem_nhds_zero_iff (N : Seminorm 𝕜 E) (s : Set E) :
    s ∈ @nhds E (topology N) 0 ↔ ∃ ε > 0, ∀ x, N x < ε → x ∈ s := by
  simp [mem_nhds_iff N]

theorem bound_of_topology_le {N₁ N₂ : Seminorm 𝕜 E} (h : topology N₁ ≤ topology N₂) :
    ∃ C > 0, ∀ x, N₂ x ≤ C * N₁ x := by
  have h1 : {x | N₂ x < 1} ∈ @nhds E (topology N₁) 0 :=
    nhds_mono h ((mem_nhds_zero_iff N₂ _).2 ⟨1, one_pos, fun _ hx ↦ hx⟩)
  obtain ⟨ε, hε, h⟩ := (mem_nhds_zero_iff N₁ _).1 h1
  refine ⟨2 / ε, by positivity, fun x ↦ ?_⟩
  -- homogeneity
  have hscale : ∀ r : ℝ, 0 < r → r * N₁ x < ε → r * N₂ x < 1 := fun r hr hx ↦ by
    have := h ((r : 𝕜) • x) (by rwa [map_smul_eq_mul, RCLike.norm_ofReal, abs_of_pos hr])
    rwa [mem_ofPred_eq, map_smul_eq_mul, RCLike.norm_ofReal, abs_of_pos hr] at this
  rcases (apply_nonneg N₁ x).eq_or_lt with h0 | h0
  · rw [← h0, mul_zero]
    by_contra hneg
    push Not at hneg
    have := hscale (N₂ x)⁻¹ (inv_pos.2 hneg) (by rw [← h0, mul_zero]; exact hε)
    rw [inv_mul_cancel₀ hneg.ne'] at this
    exact lt_irrefl _ this
  · have := hscale (ε / (2 * N₁ x)) (by positivity) (by field_simp; norm_num)
    rw [div_mul_eq_mul_div, div_lt_one (by positivity)] at this
    rw [div_mul_eq_mul_div, le_div_iff₀ hε]
    linarith

theorem topology_le_of_bound {N₁ N₂ : Seminorm 𝕜 E} {C : ℝ} (hC : 0 < C)
    (h : ∀ x, N₂ x ≤ C * N₁ x) : topology N₁ ≤ topology N₂ := by
  refine @le_of_nhds_le_nhds E (topology N₁) (topology N₂) fun x s hs ↦ ?_
  obtain ⟨ε, hε, hs⟩ := (mem_nhds_iff N₂ x s).1 hs
  refine (mem_nhds_iff N₁ x s).2 ⟨ε / C, by positivity, fun y hy ↦ hs y ?_⟩
  exact (h _).trans_lt (by rwa [lt_div_iff₀' hC] at hy)

/-- Entry 69. Two norms are equivalent if and only if they define the same topology. -/
theorem equivalent_iff_topology_eq (N₁ N₂ : Seminorm 𝕜 E) :
    Equivalent N₁ N₂ ↔ topology N₁ = topology N₂ := by
  constructor
  · rintro ⟨c, hc, C, hC, h⟩
    refine le_antisymm (topology_le_of_bound hC fun x ↦ (h x).2)
      (topology_le_of_bound (inv_pos.2 hc) fun x ↦ ?_)
    rw [inv_mul_eq_div, le_div_iff₀' hc]
    exact (h x).1
  · intro h
    obtain ⟨C, hC, h1⟩ := bound_of_topology_le h.le
    obtain ⟨c, hc, h2⟩ := bound_of_topology_le h.ge
    refine ⟨c⁻¹, inv_pos.2 hc, C, hC, fun x ↦ ⟨?_, h1 x⟩⟩
    rw [inv_mul_eq_div, div_le_iff₀' hc]
    exact h2 x

end Undergrad.EquivalentNorms
