import Discipline.PhysicsFields

/-! # The Taylor-Proudman theorem -/

namespace Discipline.TaylorProudman

open Discipline.Fields Matrix

/-- Space `ℝ³`. -/
abbrev R3 := Fin 3 → ℝ

/-- The space derivative `∂f/∂x_i`. -/
noncomputable abbrev dx (i : Fin 3) (f : R3 → ℝ) : R3 → ℝ := D (Pi.single i 1) f

/-- A steady geostrophic flow of constant density `ρ` in the open set `U`, in a frame that rotates
with angular velocity `Ω`: the Coriolis acceleration `2 Ω × u` balances the pressure gradient force
`-∇p / ρ` and a conservative body force `-∇Φ` (gravity with the centrifugal force), and mass
conservation at constant density says `div u = 0`. -/
structure Geostrophic (U : Set R3) (Ω : R3) (ρ : ℝ) (p Φ : R3 → ℝ) (u : R3 → R3) : Prop where
  balance : ∀ x ∈ U, ∀ i, (2 • (Ω ⨯₃ u x)) i = -(1 / ρ) * dx i p x - dx i Φ x
  divFree : ∀ x ∈ U, dx 0 (fun y => u y 0) x + dx 1 (fun y => u y 1) x + dx 2 (fun y => u y 2) x = 0

theorem dx_congr {U : Set R3} (hU : IsOpen U) {f g : R3 → ℝ} (h : ∀ x ∈ U, f x = g x) {x : R3}
    (hx : x ∈ U) (i : Fin 3) : dx i f x = dx i g x := by
  have : f =ᶠ[nhds x] g := Filter.eventually_of_mem (hU.mem_nhds hx) h
  simp only [dx, D, this.fderiv_eq]

/-- Entry 43, **Taylor-Proudman theorem**, local form: in a steady geostrophic flow of constant density
the derivative of the velocity along the rotation axis vanishes, `(Ω · ∇) u = 0`. -/
theorem taylor_proudman {U : Set R3} (hU : IsOpen U) {Ω : R3} {ρ : ℝ} {p Φ : R3 → ℝ} {u : R3 → R3}
    (hp : ContDiff ℝ 2 p) (hΦ : ContDiff ℝ 2 Φ) (hu : Differentiable ℝ u)
    (h : Geostrophic U Ω ρ p Φ u) {x : R3} (hx : x ∈ U) : fderiv ℝ u x Ω = 0 := by
  have hui : ∀ i, Differentiable ℝ fun y => u y i := fun i => differentiable_pi.1 hu i
  set q : R3 → ℝ := fun y => -(1 / ρ) * p y - Φ y with hqd
  have hq : ContDiff ℝ 2 q := by fun_prop
  have hdq : ∀ i, dx i q = fun y => -(1 / ρ) * dx i p y - dx i Φ y := fun i => by
    rw [hqd, dx, D_sub (by exact (hp.differentiable (by norm_num)).const_mul _)
      (hΦ.differentiable (by norm_num)), D_const_mul (hp.differentiable (by norm_num))]
  have b0 : ∀ y ∈ U, dx 0 q y = 2 * Ω 1 * u y 2 - 2 * Ω 2 * u y 1 := fun y hy => by
    have := h.balance y hy 0
    rw [hdq]; rw [cross_apply] at this; simp at this; simp; linarith
  have b1 : ∀ y ∈ U, dx 1 q y = 2 * Ω 2 * u y 0 - 2 * Ω 0 * u y 2 := fun y hy => by
    have := h.balance y hy 1
    rw [hdq]; rw [cross_apply] at this; simp at this; simp; linarith
  have b2 : ∀ y ∈ U, dx 2 q y = 2 * Ω 0 * u y 1 - 2 * Ω 1 * u y 0 := fun y hy => by
    have := h.balance y hy 2
    rw [hdq]; rw [cross_apply] at this; simp at this; simp; linarith
  have hD : ∀ (a b : ℝ) (i j k : Fin 3), dx i (fun y => 2 * a * u y j - 2 * b * u y k) x =
      2 * a * dx i (fun y => u y j) x - 2 * b * dx i (fun y => u y k) x := fun a b i j k => by
    rw [dx, D_sub ((hui j).const_mul _) ((hui k).const_mul _), D_const_mul (hui j), D_const_mul (hui k)]
  have hs : ∀ i j, dx i (dx j q) x = dx j (dx i q) x := fun i j => congrFun (D_comm hq _ _) x
  have c01 := hs 0 1
  have c02 := hs 0 2
  have c12 := hs 1 2
  rw [dx_congr hU b0 hx, dx_congr hU b1 hx, hD, hD] at c01
  rw [dx_congr hU b0 hx, dx_congr hU b2 hx, hD, hD] at c02
  rw [dx_congr hU b1 hx, dx_congr hU b2 hx, hD, hD] at c12
  have hdiv := h.divFree x hx
  have hΩ : Ω = Ω 0 • Pi.single 0 1 + Ω 1 • Pi.single 1 1 + Ω 2 • Pi.single 2 1 := by
    funext i; fin_cases i <;> simp
  funext i
  have hi : fderiv ℝ u x Ω i = fderiv ℝ (fun y => u y i) x Ω := by
    rw [fderiv_apply (hu x) i]; rfl
  have he : fderiv ℝ u x Ω i = Ω 0 * dx 0 (fun y => u y i) x + Ω 1 * dx 1 (fun y => u y i) x +
      Ω 2 * dx 2 (fun y => u y i) x := by
    rw [hi]; conv_lhs => rw [hΩ]
    simp [dx, D]
  rw [he, Pi.zero_apply]
  fin_cases i
  · simp only [Fin.zero_eta]; linear_combination Ω 0 * hdiv - c12 / 2
  · simp only [Fin.mk_one]; linear_combination Ω 1 * hdiv + c02 / 2
  · simp only [Fin.reduceFinMk]; linear_combination Ω 2 * hdiv - c01 / 2

/-- Entry 43, **Taylor-Proudman theorem**, as columns: two points of the fluid on a common parallel to
the rotation axis, joined by a segment inside the fluid, have the same velocity. -/
theorem taylor_proudman_column {U : Set R3} (hU : IsOpen U) {Ω : R3} {ρ : ℝ} {p Φ : R3 → ℝ}
    {u : R3 → R3} (hp : ContDiff ℝ 2 p) (hΦ : ContDiff ℝ 2 Φ) (hu : Differentiable ℝ u)
    (h : Geostrophic U Ω ρ p Φ u) {x : R3} {s : ℝ} (hseg : segment ℝ x (x + s • Ω) ⊆ U) :
    u (x + s • Ω) = u x := by
  have hd : ∀ r : ℝ, HasDerivAt (fun r : ℝ => u (x + r • s • Ω)) (fderiv ℝ u (x + r • s • Ω) (s • Ω)) r :=
    fun r => by
      have h1 : HasDerivAt (fun r : ℝ => x + r • s • Ω) (s • Ω) r := by
        simpa using ((hasDerivAt_id r).smul_const (s • Ω)).const_add x
      exact (hu _).hasFDerivAt.comp_hasDerivAt r h1
  have h2 := constant_of_has_deriv_right_zero (a := (0 : ℝ)) (b := 1)
    (f := fun r : ℝ => u (x + r • s • Ω)) (fun r _ => (hd r).continuousAt.continuousWithinAt)
    (fun r hr => by
      have hm : x + r • s • Ω ∈ U := hseg (by
        rw [segment_eq_image']; exact ⟨r, ⟨hr.1, hr.2.le⟩, by simp⟩)
      have := (hd r).hasDerivWithinAt (s := Set.Ici r)
      rwa [map_smul, taylor_proudman hU hp hΦ hu h hm, smul_zero] at this) 1 (by simp)
  simpa using h2

/-- The assumptions can be met by a flow that is not zero: a uniform flow along the first axis, with
rotation about the third axis and pressure `-2 ρ y`. -/
example : Geostrophic Set.univ ![0, 0, 1] 1 (fun x => -2 * x 1) (fun _ => 0) (fun _ => ![1, 0, 0]) := by
  have hp : ∀ i x, dx i (fun x : R3 => -2 * x 1) x = -2 * (Pi.single i 1 : R3) 1 := fun i x => by
    have : HasFDerivAt (fun x : R3 => -2 * x 1)
      ((-2 : ℝ) • (ContinuousLinearMap.proj 1 : R3 →L[ℝ] ℝ)) x :=
      ((ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Fin 3 => ℝ) 1).hasFDerivAt).const_mul _
    change fderiv ℝ (fun x : R3 => -2 * x 1) x _ = _
    rw [this.fderiv]; simp
  refine ⟨fun x _ i => ?_, fun x _ => by simp [dx, D]⟩
  rw [hp, cross_apply]
  fin_cases i <;> simp

end Discipline.TaylorProudman
