import Mathlib
import Undergrad.AnalysisExtraTaylor

/-!
# Position with respect to the tangent space, for submanifolds given by a parametrization or by an
equation (entry 91)

Let `M` be a submanifold of class `C^2` and `x ∈ M`. A linear form `ℓ` which vanishes on `T_x M` defines a
hyperplane `x + ker ℓ` containing the tangent space; for a hypersurface this is the tangent plane. The side on
which a point `y` of `M` lies is given by the sign of `ℓ (y - x)`.
-/

open Filter Topology Set Module

namespace Undergrad.TangentPlane

open Undergrad.Submanifold

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {p q : ℕ} {M : Set E} {x : E}
  {φ : (Fin p → ℝ) → E} {a : Fin p → ℝ} {ℓ : E →L[ℝ] ℝ}

/-- Near `x`, other than `x`, the points of `M` are the points `φ w` with `w` near `a`, `w ≠ a`. -/
theorem IsLocalParametrization.eventually_iff {k : WithTop ℕ∞}
    (h : IsLocalParametrization k φ a M x) {P : E → Prop} :
    (∀ᶠ y in 𝓝[M \ {x}] x, P y) ↔ ∀ᶠ w in 𝓝[≠] a, P (φ w) := by
  obtain ⟨W, hW, haW, hax, hφ, -, U, hU, hxU, hWU, ψ, hψ, hψφ⟩ := h
  have hcφ : ContinuousAt φ a := (hφ.continuousOn).continuousAt (hW.mem_nhds haW)
  have hψx : ψ x = a := by rw [← hax, hψφ a haW]
  have hxM : x ∈ M ∩ U := hWU ▸ hax ▸ mem_image_of_mem φ haW
  constructor
  · intro H
    refine Tendsto.eventually (f := φ) ?_ H
    refine tendsto_nhdsWithin_iff.2 ⟨hax ▸ hcφ.tendsto.mono_left nhdsWithin_le_nhds, ?_⟩
    filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (hW.mem_nhds haW)] with w hw hwW
    refine ⟨((hWU ▸ mem_image_of_mem φ hwW : φ w ∈ M ∩ U)).1, fun he ↦ hw ?_⟩
    have he : φ w = x := he
    have := hψφ w hwW
    rw [he, hψx] at this
    exact this.symm
  · intro H
    have hU' : M ∩ U ∈ 𝓝[M \ {x}] x :=
      inter_mem (mem_of_superset self_mem_nhdsWithin fun _ hy ↦ hy.1)
        (mem_nhdsWithin_of_mem_nhds (hU.mem_nhds hxU))
    have key : ∀ y ∈ M ∩ U, φ (ψ y) = y := by
      rw [← hWU]
      rintro _ ⟨w, hw, rfl⟩
      rw [hψφ w hw]
    have ht : Tendsto ψ (𝓝[M \ {x}] x) (𝓝[≠] a) := by
      refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
      · have h1 := hψ x hxM
        rw [ContinuousWithinAt, hψx] at h1
        exact h1.mono_left (nhdsWithin_le_iff.2 hU')
      · filter_upwards [hU', self_mem_nhdsWithin] with y hy hyx he
        have he : ψ y = a := he
        have := key y hy
        rw [he, hax] at this
        exact hyx.2 this.symm
    filter_upwards [ht.eventually H, hU'] with y hy hyU
    rwa [key y hyU] at hy

theorem comp_second (h : ContDiffAt ℝ 2 φ a) (ℓ : E →L[ℝ] ℝ) :
    ContDiffAt ℝ 2 (fun w ↦ ℓ (φ w)) a ∧ fderiv ℝ (fun w ↦ ℓ (φ w)) a = ℓ.comp (fderiv ℝ φ a) ∧
      ∀ u v, fderiv ℝ (fderiv ℝ fun w ↦ ℓ (φ w)) a u v = ℓ (fderiv ℝ (fderiv ℝ φ) a u v) := by
  have h1 : ∀ᶠ w in 𝓝 a, fderiv ℝ (fun w ↦ ℓ (φ w)) w = ℓ.comp (fderiv ℝ φ w) := by
    filter_upwards [h.eventually (by simp)] with w hw
    exact (ℓ.hasFDerivAt.comp w (hw.differentiableAt (by simp)).hasFDerivAt).fderiv
  refine ⟨ℓ.contDiff.contDiffAt.comp a h, h1.self_of_nhds, fun u v ↦ ?_⟩
  have h2 : DifferentiableAt ℝ (fderiv ℝ φ) a :=
    (h.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero
  have h3 := (ContinuousLinearMap.compL ℝ (Fin p → ℝ) E ℝ ℓ).hasFDerivAt.comp a h2.hasFDerivAt
  rw [EventuallyEq.fderiv_eq h1]
  exact congrArg (fun L ↦ L u v) h3.fderiv

/-- Entry 91. **Position of a parametrized submanifold.** Let `φ` be a local parametrization of class `C^2` of
`M` at `x = φ a`, and let `ℓ` be a linear form which vanishes on the tangent space (the range of `dφ_a`). Let
`B (w) = ℓ (D²φ_a (w, w))`.
* If `B` is positive definite, then `M` is strictly on the side `ℓ > 0` of `x + ker ℓ` near `x`, except at `x`.
* If `B` is negative definite, then it is strictly on the side `ℓ < 0`.
* If `B` takes both signs, `M` crosses the hyperplane: there are points of `M` arbitrarily close to `x` strictly
  on each side. -/
theorem position_of_parametrization (h : IsLocalParametrization 2 φ a M x)
    (hℓ : ∀ w, ℓ (fderiv ℝ φ a w) = 0) :
    ((∀ w ≠ 0, 0 < ℓ (fderiv ℝ (fderiv ℝ φ) a w w)) → ∀ᶠ y in 𝓝[M \ {x}] x, 0 < ℓ (y - x)) ∧
    ((∀ w ≠ 0, ℓ (fderiv ℝ (fderiv ℝ φ) a w w) < 0) → ∀ᶠ y in 𝓝[M \ {x}] x, ℓ (y - x) < 0) ∧
    ((∃ w, 0 < ℓ (fderiv ℝ (fderiv ℝ φ) a w w)) → (∃ w, ℓ (fderiv ℝ (fderiv ℝ φ) a w w) < 0) →
      (∃ᶠ y in 𝓝[M \ {x}] x, 0 < ℓ (y - x)) ∧ ∃ᶠ y in 𝓝[M \ {x}] x, ℓ (y - x) < 0) := by
  have hax : φ a = x := h.choose_spec.2.2.1
  have hφ : ContDiffAt ℝ 2 φ a :=
    h.choose_spec.2.2.2.1.contDiffAt (h.choose_spec.1.mem_nhds h.choose_spec.2.1)
  obtain ⟨h1, h2, h3⟩ := comp_second hφ ℓ
  have h4 : fderiv ℝ (fun w ↦ ℓ (φ w)) a = 0 := by
    rw [h2]; ext w; exact hℓ w
  refine ⟨fun hp ↦ ?_, fun hn ↦ ?_, fun ⟨v, hv⟩ ⟨w, hw⟩ ↦ ⟨?_, ?_⟩⟩
  · rw [IsLocalParametrization.eventually_iff h]
    filter_upwards [above_tangentPlane h1 fun v hv ↦ by rw [h3]; exact hp v hv] with w hw
    rw [h4, hax] at hw
    rw [map_sub]; simpa using hw
  · rw [IsLocalParametrization.eventually_iff h]
    filter_upwards [below_tangentPlane h1 fun v hv ↦ by rw [h3]; exact hn v hv] with w hw
    rw [h4, hax] at hw
    rw [map_sub]; simpa using hw
  · rw [Filter.Frequently, IsLocalParametrization.eventually_iff h]
    refine (frequently_above (v := v) h1 (by rw [h3]; exact hv)).mono fun w hw ↦ ?_
    rw [h4, hax] at hw
    rw [map_sub]; simpa using hw
  · rw [Filter.Frequently, IsLocalParametrization.eventually_iff h]
    refine (frequently_below (v := w) h1 (by rw [h3]; exact hw)).mono fun w hw ↦ ?_
    rw [h4, hax] at hw
    rw [map_sub]; simpa using hw

/-- If `g ∘ φ = 0` near `a`, then `dg_x (D²φ_a (w, w)) = - D²g_x (dφ_a w, dφ_a w)`. -/
theorem second_of_comp_eq_zero {G : Type*} [NormedAddCommGroup G] [NormedSpace ℝ G] {g : E → G}
    (hg : ContDiffAt ℝ 2 g (φ a)) (hφ : ContDiffAt ℝ 2 φ a) (h0 : ∀ᶠ w in 𝓝 a, g (φ w) = 0)
    (w : Fin p → ℝ) : fderiv ℝ g (φ a) (fderiv ℝ (fderiv ℝ φ) a w w) =
      -fderiv ℝ (fderiv ℝ g) (φ a) (fderiv ℝ φ a w) (fderiv ℝ φ a w) := by
  have hφ1 : DifferentiableAt ℝ (fderiv ℝ φ) a :=
    (hφ.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero
  have hg1 : DifferentiableAt ℝ (fderiv ℝ g) (φ a) :=
    (hg.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero
  have h1 : (fun u ↦ fderiv ℝ g (φ u) (fderiv ℝ φ u w)) =ᶠ[𝓝 a] fun _ ↦ 0 := by
    filter_upwards [h0.eventually_nhds, hφ.eventually (by simp),
      hφ.continuousAt.eventually (hg.eventually (by simp))] with u hu h2 h3
    have h4 := ((h3.differentiableAt (by simp)).hasFDerivAt.comp u
      (h2.differentiableAt (by simp)).hasFDerivAt).fderiv
    have h5 : fderiv ℝ (g ∘ φ) u = 0 := by
      rw [EventuallyEq.fderiv_eq (show g ∘ φ =ᶠ[𝓝 u] fun _ ↦ 0 from hu)]; simp
    rw [h5] at h4
    exact (congrArg (fun L ↦ L w) h4).symm
  have h2 := (hg1.hasFDerivAt.comp a (hφ.differentiableAt (by simp)).hasFDerivAt).clm_apply
    (hφ1.hasFDerivAt.clm_apply (hasFDerivAt_const w a))
  have h3 := h2.fderiv.symm.trans (EventuallyEq.fderiv_eq h1)
  have h4 := congrArg (fun L ↦ L w) h3
  simp at h4
  exact eq_neg_of_add_eq_zero_left h4

/-- Entry 91. **Position of a submanifold given by an equation.** Let `g = 0` be a local equation of class `C^2`
of `M` at `x`, `g : E → ℝ^q`, and let `λ` be a linear form on `ℝ^q`; then `ℓ = λ ∘ dg_x` vanishes on
`T_x M = ker dg_x` (for a hypersurface, `q = 1`, `ℓ = 0` is the tangent plane). Let
`B (v) = λ (D²g_x (v, v))` for `v ∈ T_x M`.
* If `B` is positive definite on `T_x M`, then `ℓ (y - x) < 0` for the points `y ≠ x` of `M` near `x`.
* If `B` is negative definite on `T_x M`, then `ℓ (y - x) > 0`.
* If `B` takes both signs on `T_x M`, then `M` crosses the hyperplane. -/
theorem position_of_equation [FiniteDimensional ℝ E] (hE : finrank ℝ E = p + q) {g : E → Fin q → ℝ}
    (hg : IsLocalEquation 2 g M x) (hxM : x ∈ M) (l : (Fin q → ℝ) →L[ℝ] ℝ) :
    ((∀ v ≠ 0, fderiv ℝ g x v = 0 → 0 < l (fderiv ℝ (fderiv ℝ g) x v v)) →
      ∀ᶠ y in 𝓝[M \ {x}] x, l (fderiv ℝ g x (y - x)) < 0) ∧
    ((∀ v ≠ 0, fderiv ℝ g x v = 0 → l (fderiv ℝ (fderiv ℝ g) x v v) < 0) →
      ∀ᶠ y in 𝓝[M \ {x}] x, 0 < l (fderiv ℝ g x (y - x))) ∧
    ((∃ v, fderiv ℝ g x v = 0 ∧ 0 < l (fderiv ℝ (fderiv ℝ g) x v v)) →
      (∃ v, fderiv ℝ g x v = 0 ∧ l (fderiv ℝ (fderiv ℝ g) x v v) < 0) →
      (∃ᶠ y in 𝓝[M \ {x}] x, 0 < l (fderiv ℝ g x (y - x))) ∧
      ∃ᶠ y in 𝓝[M \ {x}] x, l (fderiv ℝ g x (y - x)) < 0) := by
  have h2 : (2 : WithTop ℕ∞) ≠ 0 := two_ne_zero
  obtain ⟨φ, a, h⟩ := (isSubmanifoldAt_iff_parametrization h2 hE hxM).1
    ((isSubmanifoldAt_iff_equation h2 hE hxM).2 ⟨g, hg⟩)
  have hker := range_eq_ker h2 hE hg h
  have hker' : ∀ v, fderiv ℝ g x v = 0 ↔ ∃ w, fderiv ℝ φ a w = v := fun v ↦ by
    have := SetLike.ext_iff.1 hker v
    exact this.symm
  have hp := position_of_parametrization (ℓ := l.comp (fderiv ℝ g x)) h fun w ↦ by
    change l (fderiv ℝ g x (fderiv ℝ φ a w)) = 0
    rw [(hker' _).2 ⟨w, rfl⟩, map_zero]
  obtain ⟨W, hW, haW, hax, hφ, hinj, U, hU, hxU, hWU, -⟩ := h
  obtain ⟨V, hV, hxV, hgV, -, hM⟩ := hg
  have hφa := hφ.contDiffAt (hW.mem_nhds haW)
  have h0 : ∀ᶠ w in 𝓝 a, g (φ w) = 0 := by
    filter_upwards [hW.mem_nhds haW, hφa.continuousAt.eventually
      (show ∀ᶠ y in 𝓝 (φ a), y ∈ V from hax ▸ hV.mem_nhds hxV)] with w hw hwV
    exact (hM _ hwV).1 (hWU ▸ mem_image_of_mem φ hw : φ w ∈ M ∩ U).1
  have key : ∀ w, l.comp (fderiv ℝ g x) (fderiv ℝ (fderiv ℝ φ) a w w) =
      -l (fderiv ℝ (fderiv ℝ g) x (fderiv ℝ φ a w) (fderiv ℝ φ a w)) := fun w ↦ by
    have := second_of_comp_eq_zero (hax ▸ hgV.contDiffAt (hV.mem_nhds hxV)) hφa h0 w
    rw [hax] at this
    change l (fderiv ℝ g x _) = _
    rw [this, map_neg]
  have hne : ∀ w ≠ 0, fderiv ℝ φ a w ≠ 0 := fun w hw h ↦ hw (hinj (by rw [h, map_zero]))
  simp only [key] at hp
  refine ⟨fun H ↦ hp.2.1 fun w hw ↦ ?_, fun H ↦ hp.1 fun w hw ↦ ?_, fun ⟨v, hv, hv'⟩ ⟨u, hu, hu'⟩ ↦ ?_⟩
  · exact neg_lt_zero.2 (H _ (hne w hw) ((hker' _).2 ⟨w, rfl⟩))
  · exact neg_pos.2 (H _ (hne w hw) ((hker' _).2 ⟨w, rfl⟩))
  · obtain ⟨w, rfl⟩ := (hker' v).1 hv
    obtain ⟨w', rfl⟩ := (hker' u).1 hu
    exact hp.2.2 ⟨w', neg_pos.2 hu'⟩ ⟨w, neg_lt_zero.2 hv'⟩

end Undergrad.TangentPlane
