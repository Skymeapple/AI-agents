import Mathlib.MeasureTheory.Function.Jacobian
import Discipline.PhysicsHamilton

/-! # Liouville's theorem: the Hamiltonian flow preserves volume -/

open MeasureTheory Set Discipline.Hamilton Undergrad.ODE

namespace Thousand.LiouvilleVolume

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The flow map for the time `t` is injective where it is defined. -/
lemma flow_injOn {H : Phase ι → ℝ} {Ω : Set (Phase ι)} (hΩ : IsOpen Ω) (hH : ContDiffOn ℝ 2 H Ω)
    {I : Phase ι → Set ℝ} {Φ : Phase ι → ℝ → Phase ι} (hΦ : ∀ x ∈ Ω, AMax (field H) Ω 0 x (I x) (Φ x)) (t : ℝ) :
    InjOn (fun x => Φ x t) {x ∈ Ω | t ∈ I x} := by
  rintro x ⟨hx, htx⟩ y ⟨hy, hty⟩ hxy
  have hF := Field.of_contDiffOn hΩ (contDiffOn_field hΩ hH)
  have h1 := (hΦ x hx).1.restart htx
  have h2 := (hΦ y hy).1.restart hty
  have hxy' : Φ x t = Φ y t := hxy
  rw [← hxy'] at h2
  have h3 := h1.eqOn hF h2 ⟨(hΦ x hx).1.mem, (hΦ y hy).1.mem⟩
  rw [(hΦ x hx).1.init, (hΦ y hy).1.init] at h3
  exact h3

/-- Q766722, **Liouville's theorem** (Hamiltonian mechanics): let `H` be a Hamiltonian of class `C²` on an open set `Ω` of the phase
space `ℝ^ι × ℝ^ι` with coordinates `(q, p)`, and let `Φ x` be the maximal solution of Hamilton's equations `q' = ∂H/∂p`,
`p' = -∂H/∂q` with the initial value `x`, defined on the interval `I x`. Then the flow preserves the volume (the Liouville
measure `dq dp`): for every time `t` and every measurable set `S` of initial values for which the solution exists until the time `t`, the
set `Φ_t(S)` is measurable and has the same volume as `S`. -/
theorem liouville_volume {H : Phase ι → ℝ} {Ω : Set (Phase ι)} (hΩ : IsOpen Ω) (hH : ContDiffOn ℝ 2 H Ω)
    {I : Phase ι → Set ℝ} {Φ : Phase ι → ℝ → Phase ι} (hΦ : ∀ x ∈ Ω, AMax (field H) Ω 0 x (I x) (Φ x))
    {t : ℝ} {S : Set (Phase ι)} (hS : MeasurableSet S) (hSΩ : S ⊆ Ω) (ht : ∀ x ∈ S, t ∈ I x) :
    MeasurableSet ((fun x => Φ x t) '' S) ∧ volume ((fun x => Φ x t) '' S) = volume S := by
  have hinj : InjOn (fun x => Φ x t) S := (flow_injOn hΩ hH hΦ t).mono fun x hx =>
    show x ∈ {x ∈ Ω | t ∈ I x} from ⟨hSΩ hx, ht x hx⟩
  have hd : ∀ x ∈ S, HasFDerivWithinAt (fun x => Φ x t) (fderiv ℝ (fun x => Φ x t) x) S x := fun x hx =>
    (liouville_theorem hΩ hH hΦ (hSΩ hx) (ht x hx)).1.hasFDerivAt.hasFDerivWithinAt
  refine ⟨measurable_image_of_fderivWithin hS hd hinj, ?_⟩
  rw [← lintegral_abs_det_fderiv_eq_addHaar_image volume hS hd hinj]
  rw [setLIntegral_congr_fun hS (g := fun _ => 1) fun x hx => ?_, setLIntegral_one]
  simp only [(liouville_theorem hΩ hH hΦ (hSΩ hx) (ht x hx)).2, abs_one, ENNReal.ofReal_one]

/-- Liouville's theorem for densities: a density `ρ` transported by the flow, `ρ_t (Φ_t x) = ρ x`, has the same integral over `Φ_t(S)`
as the initial density over `S`, hence the density that is constant along the trajectories is the one carried by the flow. -/
theorem liouville_density {H : Phase ι → ℝ} {Ω : Set (Phase ι)} (hΩ : IsOpen Ω) (hH : ContDiffOn ℝ 2 H Ω)
    {I : Phase ι → Set ℝ} {Φ : Phase ι → ℝ → Phase ι} (hΦ : ∀ x ∈ Ω, AMax (field H) Ω 0 x (I x) (Φ x))
    {t : ℝ} {S : Set (Phase ι)} (hS : MeasurableSet S) (hSΩ : S ⊆ Ω) (ht : ∀ x ∈ S, t ∈ I x) (ρt : Phase ι → ℝ) :
    ∫ y in (fun x => Φ x t) '' S, ρt y = ∫ x in S, ρt (Φ x t) := by
  have hinj : InjOn (fun x => Φ x t) S := (flow_injOn hΩ hH hΦ t).mono fun x hx =>
    show x ∈ {x ∈ Ω | t ∈ I x} from ⟨hSΩ hx, ht x hx⟩
  have hd : ∀ x ∈ S, HasFDerivWithinAt (fun x => Φ x t) (fderiv ℝ (fun x => Φ x t) x) S x := fun x hx =>
    (liouville_theorem hΩ hH hΦ (hSΩ hx) (ht x hx)).1.hasFDerivAt.hasFDerivWithinAt
  rw [integral_image_eq_integral_abs_det_fderiv_smul volume hS hd hinj]
  refine setIntegral_congr_fun hS fun x hx => ?_
  simp only [(liouville_theorem hΩ hH hΦ (hSΩ hx) (ht x hx)).2, abs_one, one_smul]

end Thousand.LiouvilleVolume
