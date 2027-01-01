import Undergrad.ODEDifferentiable
import Undergrad.ODELiouville

/-! # Liouville's theorem for Hamiltonian flows, and conservation of energy -/

namespace Discipline.Hamilton

open Undergrad.ODE Set Matrix

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Phase space: a point `x` has the positions `x (inl i)` and the momenta `x (inr i)`. -/
abbrev Phase (ι : Type*) := ι ⊕ ι → ℝ

/-- The partial derivative of `H` in the coordinate `j`. -/
noncomputable def partialD (H : Phase ι → ℝ) (j : ι ⊕ ι) (x : Phase ι) : ℝ :=
  fderiv ℝ H x (Pi.single j 1)

/-- The Hamiltonian vector field `q_i' = ∂H/∂p_i`, `p_i' = -∂H/∂q_i`. -/
noncomputable def field (H : Phase ι → ℝ) (x : Phase ι) : Phase ι :=
  Sum.elim (fun i => partialD H (.inr i) x) (fun i => -partialD H (.inl i) x)

omit [DecidableEq ι] in
theorem sum_single [DecidableEq ι] (w : Phase ι) :
    w = ∑ i, w (.inl i) • Pi.single (Sum.inl i) 1 + ∑ i, w (.inr i) • Pi.single (Sum.inr i) 1 := by
  rw [← Fintype.sum_sum_type fun j : ι ⊕ ι => w j • (Pi.single j 1 : Phase ι)]
  exact (pi_eq_sum_univ' w).trans (Finset.sum_congr rfl fun j _ => by
    congr 1)

/-- The derivative of `H` along its own vector field vanishes. -/
theorem fderiv_field (H : Phase ι → ℝ) (x : Phase ι) : fderiv ℝ H x (field H x) = 0 := by
  rw [sum_single (field H x)]
  simp only [map_add, map_sum, map_smul, smul_eq_mul]
  simp only [field, Sum.elim_inl, Sum.elim_inr, partialD, ← Finset.sum_add_distrib]
  exact Finset.sum_eq_zero fun i _ => by ring

theorem contDiffOn_field {H : Phase ι → ℝ} {Ω : Set (Phase ι)} (hΩ : IsOpen Ω)
    (hH : ContDiffOn ℝ 2 H Ω) : ContDiffOn ℝ 1 (field H) Ω := by
  have h1 : ContDiffOn ℝ 1 (fderiv ℝ H) Ω := hH.fderiv_of_isOpen hΩ (by norm_num)
  rw [contDiffOn_pi]
  rintro (i | i)
  · exact h1.clm_apply contDiffOn_const
  · exact (h1.clm_apply contDiffOn_const).neg

/-- The matrix of the derivative of the Hamiltonian vector field has trace zero. -/
theorem trace_eq_zero {H : Phase ι → ℝ} {Ω : Set (Phase ι)} (hΩ : IsOpen Ω) (hH : ContDiffOn ℝ 2 H Ω)
    {x : Phase ι} (hx : x ∈ Ω) :
    (LinearMap.toMatrix' (fderiv ℝ (field H) x : Phase ι →ₗ[ℝ] Phase ι)).trace = 0 := by
  have hHx : ContDiffAt ℝ 2 H x := hH.contDiffAt (hΩ.mem_nhds hx)
  have h1 : DifferentiableAt ℝ (fderiv ℝ H) x :=
    (hHx.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero
  have hf : DifferentiableAt ℝ (field H) x :=
    ((contDiffOn_field hΩ hH).contDiffAt (hΩ.mem_nhds hx)).differentiableAt one_ne_zero
  have hp : ∀ j k : ι ⊕ ι, fderiv ℝ (partialD H j) x (Pi.single k 1) =
      fderiv ℝ (fderiv ℝ H) x (Pi.single k 1) (Pi.single j 1) := fun j k => by
    have : partialD H j = fun y => fderiv ℝ H y (Pi.single j 1) := rfl
    rw [this, fderiv_clm_apply h1 (differentiableAt_const _)]; simp
  have hcomp : ∀ j k, fderiv ℝ (field H) x (Pi.single k 1) j =
      fderiv ℝ (fun y => field H y j) x (Pi.single k 1) := fun j k => by
    rw [fderiv_apply hf j]; rfl
  have hsymm := hHx.isSymmSndFDerivAt (by simp)
  simp only [trace, diag_apply, LinearMap.toMatrix'_apply, Fintype.sum_sum_type,
    ContinuousLinearMap.coe_coe]
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_eq_zero fun i _ => ?_
  have e1 : (fun y => field H y (.inl i)) = partialD H (.inr i) := rfl
  have e2 : (fun y => field H y (.inr i)) = fun y => -partialD H (.inl i) y := rfl
  have hs : ∀ j : ι ⊕ ι, (fun k => if k = j then (1 : ℝ) else 0) = Pi.single j 1 := fun j => by
    funext k; simp [Pi.single_apply]
  simp only [hs, hcomp, e1, e2]
  rw [fderiv_fun_neg]
  change _ + -(fderiv ℝ (partialD H (.inl i)) x _) = 0
  rw [hp, hp, hsymm]; ring

/-- Entry 6, **conservation of energy**: the Hamiltonian is constant along the solutions of its
equations. -/
theorem energy_conserved {H : Phase ι → ℝ} {Ω : Set (Phase ι)} (hΩ : IsOpen Ω)
    (hH : ContDiffOn ℝ 2 H Ω) {t₀ : ℝ} {x₀ : Phase ι} {J : Set ℝ} {γ : ℝ → Phase ι}
    (h : AMax (field H) Ω t₀ x₀ J γ) {t : ℝ} (ht : t ∈ J) : H (γ t) = H x₀ :=
  first_integral h (fun x hx => ((hH.contDiffAt (hΩ.mem_nhds hx)).differentiableAt
    (by norm_num)).hasFDerivAt) (fun x _ => fderiv_field H x) ht

/-- Entry 6, **Liouville's theorem**: let `H` be a Hamiltonian of class `C²` on an open set `Ω` of phase
space, and let `Φ x` be the maximal solution of Hamilton's equations with initial value `x`, defined on
the interval `I x`. Then for `t ∈ I x₀` the time-`t` map `x ↦ Φ x t` of the flow is differentiable at `x₀`
and its Jacobian determinant is `1`. -/
theorem liouville_theorem {H : Phase ι → ℝ} {Ω : Set (Phase ι)} (hΩ : IsOpen Ω)
    (hH : ContDiffOn ℝ 2 H Ω) {I : Phase ι → Set ℝ} {Φ : Phase ι → ℝ → Phase ι}
    (hΦ : ∀ x ∈ Ω, AMax (field H) Ω 0 x (I x) (Φ x)) {x₀ : Phase ι} (hx₀ : x₀ ∈ Ω) {t : ℝ}
    (ht : t ∈ I x₀) :
    DifferentiableAt ℝ (fun x => Φ x t) x₀ ∧ (fderiv ℝ (fun x => Φ x t) x₀).det = 1 := by
  have hf := contDiffOn_field hΩ hH
  obtain ⟨W, hW0, hW, hd⟩ := flow_hasFDerivAt hΩ hf hΦ hx₀
  refine ⟨(hd t ht).differentiableAt, ?_⟩
  rw [(hd t ht).fderiv]
  have hsol := (hΦ x₀ hx₀).1
  have hmem : ∀ s ∈ I x₀, Φ x₀ s ∈ Ω := fun s hs => (hsol.graph s hs).2
  set A : ℝ → Matrix (ι ⊕ ι) (ι ⊕ ι) ℝ := fun s =>
    LinearMap.toMatrix' (fderiv ℝ (field H) (Φ x₀ s) : Phase ι →ₗ[ℝ] Phase ι) with hA
  set M : ℝ → Matrix (ι ⊕ ι) (ι ⊕ ι) ℝ := fun s =>
    LinearMap.toMatrix' (W s : Phase ι →ₗ[ℝ] Phase ι) with hM
  have hAc : ∀ i j, ContinuousOn (fun s => A s i j) (I x₀) := fun i j => by
    have h1 : ContinuousOn (fun s => fderiv ℝ (field H) (Φ x₀ s)) (I x₀) :=
      (hf.continuousOn_fderiv_of_isOpen hΩ le_rfl).comp
        (fun s hs => (hsol.continuousAt hs).continuousWithinAt) hmem
    simp only [hA, LinearMap.toMatrix'_apply, ContinuousLinearMap.coe_coe]
    exact (continuous_apply i).comp_continuousOn (h1.clm_apply continuousOn_const)
  have hMd : ∀ s ∈ I x₀, ∀ i j, HasDerivAt (fun s => M s i j) ((A s * M s) i j) s := fun s hs i j => by
    have h1 := hasDerivAt_pi.1 ((hW s hs).clm_apply
      (hasDerivAt_const s (Pi.single j (1 : ℝ) : Phase ι))) i
    have h2 : A s * M s = LinearMap.toMatrix'
        (((fderiv ℝ (field H) (Φ x₀ s)).comp (W s) : Phase ι →L[ℝ] Phase ι) : Phase ι →ₗ[ℝ] Phase ι) :=
      (LinearMap.toMatrix'_comp _ _).symm
    rw [h2]
    simpa [hM, LinearMap.toMatrix'_apply] using h1
  have hL := liouville hsol.isOpen hsol.conn hAc hMd hsol.mem ht
  have htr : ∀ s ∈ I x₀, (A s).trace = 0 := fun s hs => trace_eq_zero hΩ hH (hmem s hs)
  have hint : ∫ s in (0 : ℝ)..t, (A s).trace = 0 := by
    rw [intervalIntegral.integral_congr (g := fun _ => 0) fun s hs =>
      htr s (hsol.conn.uIcc_subset hsol.mem ht hs)]
    simp
  have h0 : (M 0).det = 1 := by
    simp only [hM, hW0]
    rw [show ((1 : Phase ι →L[ℝ] Phase ι) : Phase ι →ₗ[ℝ] Phase ι) = LinearMap.id from rfl,
      LinearMap.toMatrix'_id, det_one]
  rw [hint, Real.exp_zero, mul_one, h0] at hL
  rw [← hL]
  exact (LinearMap.det_toMatrix' _).symm

end Discipline.Hamilton
