import Mathlib

/-!
# The wave equation in one space dimension

Entry 133 of the undergraduate list.
-/

open Set Function
open scoped ContDiff

namespace Undergrad.Wave

/-- `u(x, t)` is a **classical solution of the wave equation** `∂²u/∂t² = c² ∂²u/∂x²` on `ℝ × ℝ`:
it is of class `C²` in `(x, t)` and satisfies the equation at every point. -/
def IsSolution (c : ℝ) (u : ℝ → ℝ → ℝ) : Prop :=
  ContDiff ℝ 2 (fun p : ℝ × ℝ => u p.1 p.2) ∧
    ∀ x t, deriv (fun s => deriv (fun r => u x r) s) t =
      c ^ 2 * deriv (fun y => deriv (fun z => u z t) y) x

/-- **d'Alembert's formula**
`u(x, t) = (f(x + ct) + f(x - ct)) / 2 + (2c)⁻¹ ∫_{x - ct}^{x + ct} g`. -/
noncomputable def dAlembert (c : ℝ) (f g : ℝ → ℝ) (x t : ℝ) : ℝ :=
  (f (x + c * t) + f (x - c * t)) / 2 + (2 * c)⁻¹ * ∫ y in (x - c * t)..(x + c * t), g y

section Travelling

variable {A B : ℝ → ℝ} {c : ℝ}

lemma deriv_t_shift (hA : Differentiable ℝ A) (a x t : ℝ) :
    HasDerivAt (fun r => A (x + a * r)) (a * deriv A (x + a * t)) t := by
  have h1 : HasDerivAt (fun r => x + a * r) a t := by
    simpa using ((hasDerivAt_id t).const_mul a).const_add x
  have h2 : HasDerivAt (fun r => A (x + a * r)) (deriv A (x + a * t) * a) t :=
    (hA (x + a * t)).hasDerivAt.comp t h1
  rwa [mul_comm] at h2

lemma deriv_x_shift (hA : Differentiable ℝ A) (b x : ℝ) :
    HasDerivAt (fun z => A (z + b)) (deriv A (x + b)) x := by
  simpa using (hA (x + b)).hasDerivAt.comp_add_const x b

/-- Entry 133: a superposition of two travelling waves of class `C²` solves the wave equation. -/
theorem isSolution_travelling (c : ℝ) (hA : ContDiff ℝ 2 A) (hB : ContDiff ℝ 2 B) :
    IsSolution c fun x t => A (x + c * t) + B (x - c * t) := by
  have dA := hA.differentiable (by simp)
  have dB := hB.differentiable (by simp)
  have d2 : ∀ {C : ℝ → ℝ}, ContDiff ℝ 2 C → Differentiable ℝ (deriv C) := fun {C} hC =>
    ((contDiff_succ_iff_deriv (n := 1)).1 hC).2.2.differentiable (by simp)
  refine ⟨by fun_prop, fun x t => ?_⟩
  have e1 : ∀ s, deriv (fun r => A (x + c * r) + B (x - c * r)) s =
      c * deriv A (x + c * s) + -c * deriv B (x + -c * s) := fun s => by
    have := (deriv_t_shift dA c x s).add (deriv_t_shift dB (-c) x s)
    have h := this.deriv
    simp only [← sub_eq_add_neg, neg_mul] at h ⊢
    exact h
  have e2 : ∀ y, deriv (fun z => A (z + c * t) + B (z - c * t)) y =
      deriv A (y + c * t) + deriv B (y + -(c * t)) := fun y => by
    have := (deriv_x_shift dA (c * t) y).add (deriv_x_shift dB (-(c * t)) y)
    have h := this.deriv
    simp only [← sub_eq_add_neg] at h ⊢
    exact h
  simp only [e1, e2]
  have h1 := ((deriv_t_shift (d2 hA) c x t).const_mul c).add
    ((deriv_t_shift (d2 hB) (-c) x t).const_mul (-c))
  have h2 := (deriv_x_shift (d2 hA) (c * t) x).add (deriv_x_shift (d2 hB) (-(c * t)) x)
  rw [show (fun s => c * deriv A (x + c * s) + -c * deriv B (x + -c * s)) =
    (fun s => c * deriv A (x + c * s)) + fun s => -c * deriv B (x + -c * s) from rfl, h1.deriv]
  rw [show (fun y => deriv A (y + c * t) + deriv B (y + -(c * t))) =
    (fun y => deriv A (y + c * t)) + fun y => deriv B (y + -(c * t)) from rfl, h2.deriv, neg_mul]
  ring

end Travelling

lemma dAlembert_eq {c : ℝ} {f g : ℝ → ℝ} (hg : Continuous g) (x t : ℝ) :
    dAlembert c f g x t =
      (f (x + c * t) / 2 + (2 * c)⁻¹ * ∫ y in (0 : ℝ)..(x + c * t), g y) +
      (f (x - c * t) / 2 - (2 * c)⁻¹ * ∫ y in (0 : ℝ)..(x - c * t), g y) := by
  rw [dAlembert, ← intervalIntegral.integral_interval_sub_left (a := 0)
    (hg.intervalIntegrable _ _) (hg.intervalIntegrable _ _)]
  ring

/-- Entry 133, **existence**: for `c ≠ 0`, `f` of class `C²` and `g` of class `C¹`, d'Alembert's
formula gives a classical solution of `u_tt = c² u_xx` with `u(x, 0) = f(x)` and
`u_t(x, 0) = g(x)`. -/
theorem dAlembert_solves {c : ℝ} (hc : c ≠ 0) {f g : ℝ → ℝ} (hf : ContDiff ℝ 2 f)
    (hg : ContDiff ℝ 1 g) :
    IsSolution c (dAlembert c f g) ∧ (∀ x, dAlembert c f g x 0 = f x) ∧
      ∀ x, deriv (fun t => dAlembert c f g x t) 0 = g x := by
  have hgc := hg.continuous
  have hG : ∀ s, HasDerivAt (fun s => ∫ y in (0 : ℝ)..s, g y) (g s) s := fun s =>
    intervalIntegral.integral_hasDerivAt_right (hgc.intervalIntegrable _ _)
      (hgc.stronglyMeasurableAtFilter _ _) hgc.continuousAt
  have hG2 : ContDiff ℝ 2 fun s => ∫ y in (0 : ℝ)..s, g y := by
    refine (contDiff_succ_iff_deriv (n := 1)).2
      ⟨fun s => (hG s).differentiableAt, by simp, ?_⟩
    rw [show deriv (fun s => ∫ y in (0 : ℝ)..s, g y) = g from funext fun s => (hG s).deriv]
    exact hg
  have hE : dAlembert c f g = fun x t =>
      (fun s => f s / 2 + (2 * c)⁻¹ * ∫ y in (0 : ℝ)..s, g y) (x + c * t) +
      (fun s => f s / 2 - (2 * c)⁻¹ * ∫ y in (0 : ℝ)..s, g y) (x - c * t) := by
    funext x t; exact dAlembert_eq hgc x t
  refine ⟨?_, fun x => by simp [dAlembert], fun x => ?_⟩
  · rw [hE]
    exact isSolution_travelling c ((hf.div_const 2).add (contDiff_const.mul hG2))
      ((hf.div_const 2).sub (contDiff_const.mul hG2))
  · have df := hf.differentiable (by simp)
    have hA : ∀ s, HasDerivAt (fun s => f s / 2 + (2 * c)⁻¹ * ∫ y in (0 : ℝ)..s, g y)
        (deriv f s / 2 + (2 * c)⁻¹ * g s) s := fun s =>
      ((df s).hasDerivAt.div_const 2).add ((hG s).const_mul _)
    have hB : ∀ s, HasDerivAt (fun s => f s / 2 - (2 * c)⁻¹ * ∫ y in (0 : ℝ)..s, g y)
        (deriv f s / 2 - (2 * c)⁻¹ * g s) s := fun s =>
      ((df s).hasDerivAt.div_const 2).sub ((hG s).const_mul _)
    have h := (deriv_t_shift (fun s => (hA s).differentiableAt) c x 0).add
      (deriv_t_shift (fun s => (hB s).differentiableAt) (-c) x 0)
    rw [(hA _).deriv, (hB _).deriv] at h
    simp only [mul_zero, add_zero] at h
    have h2 := h.deriv
    rw [hE]
    simp only [sub_eq_add_neg, neg_mul] at h2 ⊢
    refine h2.trans ?_
    field_simp
    ring

/-- A `C²` solution with zero Cauchy data vanishes. -/
lemma eq_zero_of_zero_data {c : ℝ} {w : ℝ → ℝ → ℝ} (hw : IsSolution c w)
    (h0 : ∀ x, w x 0 = 0) (h1 : ∀ x, deriv (fun t => w x t) 0 = 0) (x t : ℝ) : w x t = 0 := by
  obtain ⟨hC, hE⟩ := hw
  set W : ℝ × ℝ → ℝ := fun p => w p.1 p.2 with hW
  have dW := hC.differentiable (by simp)
  have hC1 : ContDiff ℝ 1 (fderiv ℝ W) := hC.fderiv_right (by norm_num)
  have dW2 := hC1.differentiable (by simp)
  -- derivatives along lines
  have line : ∀ (p v : ℝ × ℝ) (s : ℝ), HasDerivAt (fun s : ℝ => p + s • v) v s := fun p v s => by
    simpa using ((hasDerivAt_id s).smul_const v).const_add p
  have d1 : ∀ (p v : ℝ × ℝ) (s : ℝ),
      HasDerivAt (fun s : ℝ => W (p + s • v)) (fderiv ℝ W (p + s • v) v) s := fun p v s =>
    (dW _).hasFDerivAt.comp_hasDerivAt s (line p v s)
  have d2 : ∀ (p v u : ℝ × ℝ) (s : ℝ), HasDerivAt (fun s : ℝ => fderiv ℝ W (p + s • v) u)
      (fderiv ℝ (fderiv ℝ W) (p + s • v) v u) s := fun p v u s => by
    have := ((dW2 _).hasFDerivAt.comp_hasDerivAt s (line p v s)).clm_apply (hasDerivAt_const s u)
    simpa using this
  have pt : ∀ x s, deriv (fun r => w x r) s = fderiv ℝ W (x, s) (0, 1) := fun x s => by
    have := d1 (x, 0) (0, 1) s
    simpa [hW] using this.deriv
  have px : ∀ y t, deriv (fun z => w z t) y = fderiv ℝ W (y, t) (1, 0) := fun y t => by
    have := d1 (0, t) (1, 0) y
    simpa [hW] using this.deriv
  have ptt : ∀ x s, deriv (fun s => deriv (fun r => w x r) s) s =
      fderiv ℝ (fderiv ℝ W) (x, s) (0, 1) (0, 1) := fun x s => by
    simp only [pt]
    have := d2 (x, 0) (0, 1) (0, 1) s
    simpa using this.deriv
  have pxx : ∀ y t, deriv (fun y => deriv (fun z => w z t) y) y =
      fderiv ℝ (fderiv ℝ W) (y, t) (1, 0) (1, 0) := fun y t => by
    simp only [px]
    have := d2 (0, t) (1, 0) (1, 0) y
    simpa using this.deriv
  have hsymm : ∀ p u v, fderiv ℝ (fderiv ℝ W) p u v = fderiv ℝ (fderiv ℝ W) p v u := fun p u v =>
    (hC.contDiffAt.isSymmSndFDerivAt (by simp)) u v
  have hwave : ∀ p : ℝ × ℝ, fderiv ℝ (fderiv ℝ W) p (-c, 1) (c, 1) = 0 := fun p => by
    have e := hE p.1 p.2
    rw [ptt, pxx] at e
    have a1 : ((-c, 1) : ℝ × ℝ) = (-c) • (1, 0) + (0, 1) := by ext <;> simp
    have a2 : ((c, 1) : ℝ × ℝ) = c • (1, 0) + (0, 1) := by ext <;> simp
    rw [a1, a2]
    simp only [map_add, map_smul, add_apply, smul_apply, smul_eq_mul]
    rw [hsymm p (0, 1) (1, 0)]
    linear_combination e
  -- the characteristic derivative vanishes
  have hp : ∀ p : ℝ × ℝ, fderiv ℝ W p (c, 1) = 0 := by
    intro p
    have hconst := is_const_of_deriv_eq_zero
      (fun s => (d2 (p.1 + c * p.2, 0) (-c, 1) (c, 1) s).differentiableAt)
      (fun s => by rw [(d2 (p.1 + c * p.2, 0) (-c, 1) (c, 1) s).deriv, hwave]) p.2 0
    have e1 : ((p.1 + c * p.2, 0) : ℝ × ℝ) + p.2 • (-c, 1) = p := by
      ext <;> simp; ring
    rw [e1, zero_smul, add_zero] at hconst
    rw [hconst]
    have a2 : ((c, 1) : ℝ × ℝ) = c • (1, 0) + (0, 1) := by ext <;> simp
    rw [a2, map_add, map_smul, ← px, ← pt, h1]
    simp [h0]
  have hconst := is_const_of_deriv_eq_zero
    (fun s => (d1 (x - c * t, 0) (c, 1) s).differentiableAt)
    (fun s => by rw [(d1 (x - c * t, 0) (c, 1) s).deriv, hp]) t 0
  have e1 : ((x - c * t, 0) : ℝ × ℝ) + t • (c, 1) = (x, t) := by
    ext <;> simp; ring
  rw [e1, zero_smul, add_zero] at hconst
  exact hconst.trans (h0 _)

/-- Entry 133, **uniqueness** and **d'Alembert's formula**: for `c ≠ 0`, `f` of class `C²` and `g`
of class `C¹`, every classical solution of `u_tt = c² u_xx` on `ℝ × ℝ` with `u(x, 0) = f(x)` and
`u_t(x, 0) = g(x)` is given by d'Alembert's formula. -/
theorem eq_dAlembert {c : ℝ} (hc : c ≠ 0) {f g : ℝ → ℝ} (hf : ContDiff ℝ 2 f)
    (hg : ContDiff ℝ 1 g) {u : ℝ → ℝ → ℝ} (hu : IsSolution c u) (h0 : ∀ x, u x 0 = f x)
    (h1 : ∀ x, deriv (fun t => u x t) 0 = g x) : u = dAlembert c f g := by
  obtain ⟨hv, hv0, hv1⟩ := dAlembert_solves hc hf hg
  set v := dAlembert c f g
  have slice : ∀ {w : ℝ → ℝ → ℝ}, IsSolution c w →
      (∀ x, ContDiff ℝ 2 fun t => w x t) ∧ ∀ t, ContDiff ℝ 2 fun x => w x t := fun {w} hw =>
    ⟨fun x => hw.1.comp (contDiff_const.prodMk contDiff_id),
      fun t => hw.1.comp (contDiff_id.prodMk contDiff_const)⟩
  have d2 : ∀ {C : ℝ → ℝ}, ContDiff ℝ 2 C → Differentiable ℝ (deriv C) := fun {C} hC =>
    ((contDiff_succ_iff_deriv (n := 1)).1 hC).2.2.differentiable (by simp)
  have dsub : ∀ {A B : ℝ → ℝ}, ContDiff ℝ 2 A → ContDiff ℝ 2 B →
      (∀ s, deriv (fun r => A r - B r) s = deriv A s - deriv B s) ∧
      ∀ s, deriv (fun s => deriv (fun r => A r - B r) s) s =
        deriv (fun s => deriv A s) s - deriv (fun s => deriv B s) s := fun {A B} hA hB => by
    have e : ∀ s, deriv (fun r => A r - B r) s = deriv A s - deriv B s := fun s =>
      deriv_fun_sub ((hA.differentiable (by simp)) s) ((hB.differentiable (by simp)) s)
    exact ⟨e, fun s => by simp only [e]; exact deriv_fun_sub (d2 hA s) (d2 hB s)⟩
  have hw : IsSolution c fun x t => u x t - v x t := by
    refine ⟨hu.1.sub hv.1, fun x t => ?_⟩
    rw [(dsub ((slice hu).1 x) ((slice hv).1 x)).2, (dsub ((slice hu).2 t) ((slice hv).2 t)).2]
    linear_combination hu.2 x t - hv.2 x t
  funext x t
  refine sub_eq_zero.1 (eq_zero_of_zero_data hw (fun x => by rw [h0, hv0, sub_self])
    (fun x => ?_) x t)
  rw [(dsub ((slice hu).1 x) ((slice hv).1 x)).1, h1, hv1, sub_self]

end Undergrad.Wave
