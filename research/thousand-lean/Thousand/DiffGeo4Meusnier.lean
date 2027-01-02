import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.FDeriv.Bilinear
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Geometry.Euclidean.Angle.Unoriented.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

/-! # Meusnier's theorem -/

open Set Filter Topology
open scoped InnerProductSpace

namespace Thousand.Meusnier

/-- Euclidean space `ℝ³`. -/
abbrev Space := EuclideanSpace ℝ (Fin 3)

/-- The unit tangent vector of a curve. -/
noncomputable def tangent (γ : ℝ → Space) (t : ℝ) : Space := ‖deriv γ t‖⁻¹ • deriv γ t

/-- The curvature vector of a curve in any regular parametrization: the component of `γ''` orthogonal to the tangent, divided by `|γ'|²`.
For a parametrization by arc length this is `γ''`. -/
noncomputable def curvatureVector (γ : ℝ → Space) (t : ℝ) : Space :=
  (‖deriv γ t‖ ^ 2)⁻¹ • (deriv (deriv γ) t - ⟪deriv (deriv γ) t, tangent γ t⟫_ℝ • tangent γ t)

/-- The curvature of a curve. -/
noncomputable def curvature (γ : ℝ → Space) (t : ℝ) : ℝ := ‖curvatureVector γ t‖

/-- The osculating circle of a curve at a point with nonzero curvature `k`: the circle in the plane spanned by the tangent and the principal
normal `n` with radius `1 / k` and center `γ(t) + n / k`. -/
def osculatingCircle (γ : ℝ → Space) (t : ℝ) : Set Space :=
  {z | ∃ φ : ℝ, z = γ t + (curvature γ t)⁻¹ • ((curvature γ t)⁻¹ • curvatureVector γ t) +
    (curvature γ t)⁻¹ • (Real.cos φ • tangent γ t + Real.sin φ • ((curvature γ t)⁻¹ • curvatureVector γ t))}

/-- The normal curvature of a curve on a surface with the unit normal `N` at the point of the curve. -/
noncomputable def normalCurvature (γ : ℝ → Space) (t : ℝ) (N : Space) : ℝ := ⟪curvatureVector γ t, N⟫_ℝ

/-- The curve `X ∘ c` on the surface patch `X : U → ℝ³` passes through the point `p = X(u)` at the time `0`: the curve `c` in the parameter domain is of class `C²`
near `0`, runs in `U`, starts at `u` and has a nonzero velocity. -/
structure IsSurfaceCurve (X : ℝ × ℝ → Space) (U : Set (ℝ × ℝ)) (u : ℝ × ℝ) (c : ℝ → ℝ × ℝ) : Prop where
  smooth : ContDiffAt ℝ 2 c 0
  mem : ∀ᶠ t in 𝓝 0, c t ∈ U
  start : c 0 = u
  regular : deriv c 0 ≠ 0

lemma derivs {X : ℝ × ℝ → Space} {U : Set (ℝ × ℝ)} (hU : IsOpen U) (hX : ContDiffOn ℝ 2 X U) {u : ℝ × ℝ} {c : ℝ → ℝ × ℝ}
    (hc : IsSurfaceCurve X U u c) : deriv (X ∘ c) 0 = fderiv ℝ X u (deriv c 0) ∧
      deriv (deriv (X ∘ c)) 0 = fderiv ℝ (fderiv ℝ X) u (deriv c 0) (deriv c 0) + fderiv ℝ X u (deriv (deriv c) 0) := by
  have hu : u ∈ U := hc.start ▸ hc.mem.self_of_nhds
  have hcd : ∀ᶠ t in 𝓝 (0 : ℝ), DifferentiableAt ℝ c t :=
    (hc.smooth.eventually (by simp)).mono fun t ht => ht.differentiableAt (by norm_num)
  have h1 : ∀ᶠ t in 𝓝 (0 : ℝ), deriv (X ∘ c) t = fderiv ℝ X (c t) (deriv c t) := by
    filter_upwards [hc.mem, hcd] with t ht hd
    exact (((hX.differentiableOn (by norm_num)).differentiableAt (hU.mem_nhds ht)).hasFDerivAt.comp_hasDerivAt t hd.hasDerivAt).deriv
  refine ⟨by rw [h1.self_of_nhds, hc.start], ?_⟩
  rw [(show deriv (X ∘ c) =ᶠ[𝓝 0] fun t => fderiv ℝ X (c t) (deriv c t) from h1).deriv_eq]
  have h2 : HasDerivAt (fun t => fderiv ℝ X (c t)) (fderiv ℝ (fderiv ℝ X) u (deriv c 0)) 0 := by
    have h3 : DifferentiableAt ℝ (fderiv ℝ X) (c 0) := by
      rw [hc.start]
      exact ((hX.fderiv_of_isOpen (m := 1) hU (by norm_num)).differentiableOn one_ne_zero).differentiableAt (hU.mem_nhds hu)
    have := h3.hasFDerivAt.comp_hasDerivAt (0 : ℝ) hcd.self_of_nhds.hasDerivAt
    rwa [hc.start] at this
  have h4 : DifferentiableAt ℝ (deriv c) 0 := by
    have h5 : ContDiffAt ℝ 1 (fun t => fderiv ℝ c t 1) 0 := (hc.smooth.fderiv_right (m := 1) (by norm_num)).clm_apply contDiffAt_const
    exact h5.differentiableAt one_ne_zero
  have h6 := (h2.clm_apply h4.hasDerivAt).deriv
  rw [hc.start] at h6
  exact h6

/-- Q4454989, **Meusnier's theorem**: let `X` be a surface patch of class `C²` in `ℝ³`, regular at the parameter `u`, and let `N` be a unit vector normal to the surface at
the point `p = X(u)`. Let `c` and `c'` be `C²` curves in the parameter domain that pass through `u` at the time `0` with nonzero velocity. If the curves `X ∘ c`,
`X ∘ c'` on the surface have the same tangent line at `p`, then they have the same normal curvature `κ`. If `κ ≠ 0`, then the curvature `k` of each of them satisfies
`k cos θ = κ` for the angle `θ` between its principal normal and `N`, and its osculating circle at `p` lies on the sphere with center `p + N / κ` and radius
`1 / |κ|`, which depends only on the tangent line. -/
theorem meusnier {X : ℝ × ℝ → Space} {U : Set (ℝ × ℝ)} (hU : IsOpen U) (hX : ContDiffOn ℝ 2 X U) {u : ℝ × ℝ}
    (hreg : Function.Injective (fderiv ℝ X u)) {N : Space} (hN : ‖N‖ = 1) (hNX : ∀ w, ⟪fderiv ℝ X u w, N⟫_ℝ = 0)
    {c c' : ℝ → ℝ × ℝ} (hc : IsSurfaceCurve X U u c) (hc' : IsSurfaceCurve X U u c')
    (htan : Submodule.span ℝ {deriv (X ∘ c) 0} = Submodule.span ℝ {deriv (X ∘ c') 0}) :
    normalCurvature (X ∘ c) 0 N = normalCurvature (X ∘ c') 0 N ∧
    (normalCurvature (X ∘ c) 0 N ≠ 0 → ∀ d ∈ ({c, c'} : Set (ℝ → ℝ × ℝ)),
      curvature (X ∘ d) 0 * Real.cos (InnerProductGeometry.angle (curvatureVector (X ∘ d) 0) N) = normalCurvature (X ∘ c) 0 N ∧
      osculatingCircle (X ∘ d) 0 ⊆ Metric.sphere (X u + (normalCurvature (X ∘ c) 0 N)⁻¹ • N) |(normalCurvature (X ∘ c) 0 N)⁻¹|) := by
  have hne : ∀ {d}, IsSurfaceCurve X U u d → deriv (X ∘ d) 0 ≠ 0 := fun {d} hd h => by
    rw [(derivs hU hX hd).1, ← map_zero (fderiv ℝ X u)] at h
    exact hd.regular (hreg h)
  have hTN : ∀ {d}, IsSurfaceCurve X U u d → ⟪tangent (X ∘ d) 0, N⟫_ℝ = 0 := fun {d} hd => by
    rw [tangent, real_inner_smul_left, (derivs hU hX hd).1, hNX, mul_zero]
  -- the normal curvature is the quotient of the fundamental forms
  have hnc : ∀ {d}, IsSurfaceCurve X U u d → normalCurvature (X ∘ d) 0 N =
      (‖fderiv ℝ X u (deriv d 0)‖ ^ 2)⁻¹ * ⟪fderiv ℝ (fderiv ℝ X) u (deriv d 0) (deriv d 0), N⟫_ℝ := fun {d} hd => by
    rw [normalCurvature, curvatureVector, real_inner_smul_left, inner_sub_left, real_inner_smul_left, hTN hd, mul_zero, sub_zero,
      (derivs hU hX hd).1, (derivs hU hX hd).2, inner_add_left, hNX, add_zero]
  have heq : normalCurvature (X ∘ c) 0 N = normalCurvature (X ∘ c') 0 N := by
    have h1 : deriv (X ∘ c') 0 ∈ Submodule.span ℝ {deriv (X ∘ c) 0} := htan ▸ Submodule.mem_span_singleton_self _
    obtain ⟨r, hr⟩ := Submodule.mem_span_singleton.1 h1
    rw [(derivs hU hX hc).1, (derivs hU hX hc').1, ← map_smul] at hr
    have hr' : r • deriv c 0 = deriv c' 0 := hreg hr
    have hr0 : r ≠ 0 := fun h => hc'.regular (by rw [← hr', h, zero_smul])
    rw [hnc hc, hnc hc', ← hr']
    simp only [map_smul, norm_smul, _root_.smul_apply, real_inner_smul_left, mul_pow, Real.norm_eq_abs, sq_abs, mul_inv]
    field_simp
  refine ⟨heq, fun h0 d hd => ?_⟩
  have hd' : IsSurfaceCurve X U u d ∧ normalCurvature (X ∘ c) 0 N = normalCurvature (X ∘ d) 0 N := by
    rcases hd with rfl | hd
    · exact ⟨hc, rfl⟩
    · rw [mem_singleton_iff] at hd; subst hd; exact ⟨hc', heq⟩
  obtain ⟨hd, hdeq⟩ := hd'
  rw [hdeq] at h0 ⊢
  have hp : (X ∘ d) 0 = X u := by rw [Function.comp_apply, hd.start]
  set K := curvatureVector (X ∘ d) 0 with hK
  set T := tangent (X ∘ d) 0 with hT
  have hT1 : ‖T‖ = 1 := by
    rw [hT, tangent, norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.2 (hne hd))]
  have hTK : ⟪T, K⟫_ℝ = 0 := by
    rw [hK, curvatureVector, real_inner_smul_right, inner_sub_right, real_inner_smul_right, ← hT, real_inner_self_eq_norm_sq, hT1,
      real_inner_comm]; ring
  have hκ : normalCurvature (X ∘ d) 0 N = ⟪K, N⟫_ℝ := rfl
  have hk0 : ‖K‖ ≠ 0 := fun h => h0 (by rw [hκ, norm_eq_zero.1 h, inner_zero_left])
  refine ⟨?_, ?_⟩
  · have := InnerProductGeometry.cos_angle_mul_norm_mul_norm K N
    rw [hN, mul_one] at this
    rw [hκ, ← this, mul_comm]; rfl
  · rintro z ⟨φ, hz⟩
    have hk : curvature (X ∘ d) 0 = ‖K‖ := rfl
    rw [hk, hp] at hz
    rw [mem_sphere_iff_norm, hκ]
    set κ := ⟪K, N⟫_ℝ with hκ'
    have hκ0 : κ ≠ 0 := by rwa [hκ] at h0
    have e1 : z - (X u + κ⁻¹ • N) = (‖K‖⁻¹ * Real.cos φ) • T + (‖K‖⁻¹ ^ 2 * (1 + Real.sin φ)) • K - κ⁻¹ • N := by
      rw [hz]; module
    have e2 : ‖z - (X u + κ⁻¹ • N)‖ ^ 2 = κ⁻¹ ^ 2 := by
      rw [e1, ← real_inner_self_eq_norm_sq]
      simp only [inner_sub_left, inner_sub_right, inner_add_left, inner_add_right, real_inner_smul_left, real_inner_smul_right,
        real_inner_self_eq_norm_sq, hT1, hTK, hTN hd, ← hT, hN, real_inner_comm K T, real_inner_comm N T, real_inner_comm N K, ← hκ']
      have h4 := Real.sin_sq_add_cos_sq φ
      have h5 : Real.cos φ ^ 2 = 1 - Real.sin φ ^ 2 := by linarith
      have h6 : ⟪N, K⟫_ℝ = κ := real_inner_comm _ _
      have h7 : ⟪K, T⟫_ℝ = 0 := by rw [real_inner_comm]; exact hTK
      have h8 : ⟪N, T⟫_ℝ = 0 := by rw [real_inner_comm]; exact hTN hd
      simp only [h6, h7, h8, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs, hT1, hN]
      field_simp
      ring_nf
      rw [h5]; ring
    rw [← abs_norm, ← sq_eq_sq_iff_abs_eq_abs]
    exact e2

end Thousand.Meusnier
