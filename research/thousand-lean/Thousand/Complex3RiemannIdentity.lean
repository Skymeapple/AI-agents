import Mathlib.Geometry.Manifold.MFDeriv.Atlas
import Mathlib.Geometry.Manifold.MFDeriv.Basic
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.Analytic.IsolatedZeros
import Mathlib.Tactic

/-!
# The identity theorem for Riemann surfaces

Riemann surfaces are complex manifolds of dimension 1 (`ChartedSpace ℂ X`), and holomorphic maps are the complex
differentiable maps between them.
-/

set_option autoImplicit false

open Filter Topology Set
open scoped Manifold

namespace Thousand.RiemannIdentity

variable {X Y : Type*} [TopologicalSpace X] [ChartedSpace ℂ X] [IsManifold 𝓘(ℂ) 1 X]
  [TopologicalSpace Y] [ChartedSpace ℂ Y] [IsManifold 𝓘(ℂ) 1 Y]

/-- A holomorphic map in the charts at `x` and `f x`. -/
theorem analyticAt_chart {f : X → Y} (hf : MDifferentiable 𝓘(ℂ) 𝓘(ℂ) f) (x : X) :
    AnalyticAt ℂ (fun z => chartAt ℂ (f x) (f ((chartAt ℂ x).symm z))) (chartAt ℂ x x) := by
  rw [Complex.analyticAt_iff_eventually_differentiableAt]
  have hx := mem_chart_source ℂ x
  have h1 : ContinuousAt (fun z => f ((chartAt ℂ x).symm z)) (chartAt ℂ x x) :=
    ContinuousAt.comp (by exact (hf _).continuousAt) ((chartAt ℂ x).continuousAt_symm (mem_chart_target ℂ x))
  have h2 : ∀ᶠ z in 𝓝 (chartAt ℂ x x), f ((chartAt ℂ x).symm z) ∈ (chartAt ℂ (f x)).source := by
    refine h1.eventually ?_
    change _ ∈ 𝓝 (f ((chartAt ℂ x).symm (chartAt ℂ x x)))
    rw [(chartAt ℂ x).left_inv hx]
    exact chart_source_mem_nhds ℂ (f x)
  filter_upwards [h2, chart_target_mem_nhds ℂ x] with z hz hzt
  have a1 : MDifferentiableAt 𝓘(ℂ) 𝓘(ℂ) (chartAt ℂ x).symm z :=
    mdifferentiableAt_atlas_symm (chart_mem_atlas ℂ x) hzt
  have a2 : MDifferentiableAt 𝓘(ℂ) 𝓘(ℂ) (chartAt ℂ (f x)) (f ((chartAt ℂ x).symm z)) :=
    mdifferentiableAt_atlas (chart_mem_atlas ℂ (f x)) hz
  exact mdifferentiableAt_iff_differentiableAt.1 (a2.comp z ((hf _).comp z a1))

/-- Two holomorphic maps that agree at points arbitrarily close to `x`, and different from `x`, agree near `x`. -/
theorem eventuallyEq_of_frequently [T2Space Y] {f g : X → Y} (hf : MDifferentiable 𝓘(ℂ) 𝓘(ℂ) f)
    (hg : MDifferentiable 𝓘(ℂ) 𝓘(ℂ) g) {x : X} (h : ∃ᶠ z in 𝓝[≠] x, f z = g z) : f =ᶠ[𝓝 x] g := by
  have hfg : f x = g x := by
    by_contra hne
    have h1 : ∀ᶠ z in 𝓝 x, f z ≠ g z := 
      ((hf x).continuousAt.prodMk (hg x).continuousAt).eventually (isClosed_diagonal.isOpen_compl.mem_nhds hne)
    exact h ((h1.filter_mono nhdsWithin_le_nhds))
  have hxs := mem_chart_source ℂ x
  have hF := analyticAt_chart hf x
  have hG := analyticAt_chart hg x
  rw [← hfg] at hG
  set c := chartAt ℂ x with hc
  set d := chartAt ℂ (f x) with hd
  have h2 : ∃ᶠ w in 𝓝[≠] (c x), d (f (c.symm w)) = d (g (c.symm w)) := by
    have h3 : Tendsto c (𝓝[≠] x) (𝓝[≠] (c x)) := by
      refine tendsto_nhdsWithin_iff.2 ⟨(c.continuousAt hxs).tendsto.mono_left nhdsWithin_le_nhds, ?_⟩
      filter_upwards [self_mem_nhdsWithin, nhdsWithin_le_nhds (c.open_source.mem_nhds hxs)] with z hz hzs hcz
      exact hz (c.injOn hzs hxs hcz)
    refine h3.frequently ?_
    refine (h.and_eventually (nhdsWithin_le_nhds (c.open_source.mem_nhds hxs))).mono fun z hz => ?_
    rw [c.left_inv hz.2, hz.1]
  have h3 := (hF.frequently_eq_iff_eventually_eq hG).1 h2
  have h4 : ∀ᶠ z in 𝓝 x, d (f (c.symm (c z))) = d (g (c.symm (c z))) := (c.continuousAt hxs).eventually h3
  have h5 : ∀ᶠ z in 𝓝 x, f z ∈ d.source := (hf x).continuousAt (chart_source_mem_nhds ℂ (f x))
  have h6 : ∀ᶠ z in 𝓝 x, g z ∈ d.source := by
    refine (hg x).continuousAt ?_
    rw [← hfg]; exact chart_source_mem_nhds ℂ (f x)
  filter_upwards [h4, h5, h6, c.open_source.mem_nhds hxs] with z h4 h5 h6 h7
  rw [c.left_inv h7] at h4
  exact d.injOn h5 h6 h4

/-- A Riemann surface has no isolated points. -/
theorem neBot_nhdsNE (x : X) : (𝓝[≠] x).NeBot := by
  have hxs := mem_chart_source ℂ x
  set c := chartAt ℂ x with hc
  have h1 : Tendsto c.symm (𝓝[≠] (c x)) (𝓝[≠] x) := by
    have hct : c x ∈ c.target := mem_chart_target ℂ x
    refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
    · have := (c.continuousAt_symm hct).tendsto.mono_left (nhdsWithin_le_nhds (s := {c x}ᶜ))
      rwa [c.left_inv hxs] at this
    · filter_upwards [self_mem_nhdsWithin, nhdsWithin_le_nhds (c.open_target.mem_nhds hct)] with z hz hzs hcz
      refine hz ?_
      rw [mem_singleton_iff, ← c.right_inv hzs, hcz]
  exact h1.neBot

/-- Q5988409, **Identity theorem for Riemann surfaces**: let `X` and `Y` be Riemann surfaces, `X` connected and `Y`
Hausdorff, and let `f, g : X → Y` be holomorphic. If `f` and `g` agree on a set `A ⊆ X` that has an accumulation point
in `X`, then `f = g`. -/
theorem identity_theorem [ConnectedSpace X] [T2Space Y] {f g : X → Y} (hf : MDifferentiable 𝓘(ℂ) 𝓘(ℂ) f)
    (hg : MDifferentiable 𝓘(ℂ) 𝓘(ℂ) g) {A : Set X} (hA : EqOn f g A) {a : X} (ha : AccPt a (𝓟 A)) : f = g := by
  set U : Set X := {x | f =ᶠ[𝓝 x] g} with hU
  have h1 : IsOpen U := isOpen_iff_mem_nhds.2 fun x hx => eventually_eventually_nhds.2 hx
  have h2 : IsClosed U := by
    refine isClosed_iff_clusterPt.2 fun x hx => ?_
    by_cases hxU : x ∈ U
    · exact hxU
    refine eventuallyEq_of_frequently hf hg ?_
    have h3 : ∃ᶠ z in 𝓝 x, z ∈ U := clusterPt_principal_iff_frequently.1 hx
    rw [frequently_nhdsWithin_iff]
    exact h3.mono fun z hz => ⟨(show ∀ᶠ y in 𝓝 z, f y = g y from hz).self_of_nhds, fun h => hxU (h ▸ hz)⟩
  have h3 : a ∈ U := by
    refine eventuallyEq_of_frequently hf hg ?_
    exact (accPt_iff_frequently_nhdsNE.1 ha).mono fun z hz => hA hz
  have h4 := IsClopen.eq_univ ⟨h2, h1⟩ ⟨a, h3⟩
  ext x
  have : x ∈ U := h4 ▸ mem_univ x
  exact (show ∀ᶠ y in 𝓝 x, f y = g y from this).self_of_nhds

end Thousand.RiemannIdentity
