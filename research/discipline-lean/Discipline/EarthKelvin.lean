import Discipline.PhysicsFields

/-! # Kelvin's circulation theorem -/

namespace Discipline.Kelvin

open Set MeasureTheory
open scoped InnerProductSpace Gradient

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [CompleteSpace E]

/-- A flow `u(t, x)` of an ideal barotropic fluid in `E` (the space or the plane): the density is a
function `R` of the pressure `p`, continuous and positive, the body force is `-∇Φ`, and Euler's equation
`Du/Dt = -∇p / ρ - ∇Φ` holds, where `Du/Dt = ∂u/∂t + (u · ∇) u` is the derivative of `u` in the direction
`(1, u)` of space-time. -/
structure Flow (u : ℝ × E → E) (p Φ : ℝ × E → ℝ) (R : ℝ → ℝ) : Prop where
  contDiff : ContDiff ℝ 1 u
  diff_p : Differentiable ℝ p
  diff_Φ : Differentiable ℝ Φ
  cont_R : Continuous R
  pos_R : ∀ y, 0 < R y
  euler : ∀ t x, fderiv ℝ u (t, x) (1, u (t, x)) =
    -(1 / R (p (t, x))) • ∇ (fun y => p (t, y)) x - ∇ (fun y => Φ (t, y)) x

/-- A material loop: closed curves `s ↦ c(t, s)`, `0 ≤ s ≤ 1`, whose points move with the fluid. -/
structure MaterialLoop (u : ℝ × E → E) (c : ℝ × ℝ → E) : Prop where
  contDiff : ContDiff ℝ 2 c
  closed : ∀ t, c (t, 0) = c (t, 1)
  material : ∀ t s, HasDerivAt (fun t => c (t, s)) (u (t, c (t, s))) t

/-- The circulation `∮ u · dl` around the loop at the time `t`. -/
noncomputable def circulation (u : ℝ × E → E) (c : ℝ × ℝ → E) (t : ℝ) : ℝ :=
  ∫ s in (0 : ℝ)..1, ⟪u (t, c (t, s)), deriv (fun s => c (t, s)) s⟫_ℝ

theorem hasDerivAt_space {f : ℝ × E → ℝ} (hf : Differentiable ℝ f) (t : ℝ) {γ : ℝ → E} {γ' : E} {s : ℝ}
    (hγ : HasDerivAt γ γ' s) :
    HasDerivAt (fun s => f (t, γ s)) ⟪∇ (fun y => f (t, y)) (γ s), γ'⟫_ℝ s := by
  have h1 : DifferentiableAt ℝ (fun y => f (t, y)) (γ s) :=
    (hf (t, γ s)).comp (γ s) (by fun_prop : DifferentiableAt ℝ (fun y => (t, y)) (γ s))
  have h2 := h1.hasGradientAt.hasFDerivAt.comp_hasDerivAt s hγ
  exact h2.congr_deriv (by simp)

/-- Entry 45, **Kelvin's circulation theorem**: in the flow of an ideal barotropic fluid under
conservative body forces, the circulation around a loop that moves with the fluid is constant in time. -/
theorem kelvin {u : ℝ × E → E} {p Φ : ℝ × E → ℝ} {R : ℝ → ℝ} {c : ℝ × ℝ → E} (h : Flow u p Φ R)
    (hc : MaterialLoop u c) (t t' : ℝ) : circulation u c t = circulation u c t' := by
  have hcd := hc.contDiff.differentiable (by norm_num)
  have hud := h.contDiff.differentiable one_ne_zero
  have hDc : ContDiff ℝ 1 (fderiv ℝ c) := hc.contDiff.fderiv_right (by norm_num)
  have hDcd := hDc.differentiable one_ne_zero
  have hline1 : ∀ t s : ℝ, HasDerivAt (fun t : ℝ => (t, s)) ((1 : ℝ), (0 : ℝ)) t := fun t s =>
    (hasDerivAt_id t).prodMk (hasDerivAt_const t s)
  have hline2 : ∀ t s : ℝ, HasDerivAt (fun s : ℝ => (t, s)) ((0 : ℝ), (1 : ℝ)) s := fun t s =>
    (hasDerivAt_const s t).prodMk (hasDerivAt_id s)
  have hcs : ∀ t s, HasDerivAt (fun s => c (t, s)) (fderiv ℝ c (t, s) (0, 1)) s := fun t s =>
    (hcd (t, s)).hasFDerivAt.comp_hasDerivAt s (hline2 t s)
  have hct : ∀ t s, fderiv ℝ c (t, s) (1, 0) = u (t, c (t, s)) := fun t s =>
    ((hcd (t, s)).hasFDerivAt.comp_hasDerivAt t (hline1 t s)).unique (hc.material t s)
  -- the mixed derivative of the loop is the derivative of the velocity along the loop
  have hmix : ∀ t s, HasDerivAt (fun s => u (t, c (t, s)))
      (fderiv ℝ (fderiv ℝ c) (t, s) (1, 0) (0, 1)) s := fun t s => by
    have h1 : HasDerivAt (fun s => fderiv ℝ c (t, s)) (fderiv ℝ (fderiv ℝ c) (t, s) (0, 1)) s :=
      (hDcd (t, s)).hasFDerivAt.comp_hasDerivAt s (hline2 t s)
    have h2 := h1.clm_apply (hasDerivAt_const s ((1 : ℝ), (0 : ℝ)))
    simp only [hct] at h2
    have hsymm := (hc.contDiff.contDiffAt (x := (t, s))).isSymmSndFDerivAt (by simp) (1, 0) (0, 1)
    rw [hsymm]; simpa using h2
  have hut : ∀ t s, HasDerivAt (fun t => u (t, c (t, s)))
      (fderiv ℝ u (t, c (t, s)) (1, u (t, c (t, s)))) t := fun t s =>
    (hud (t, c (t, s))).hasFDerivAt.comp_hasDerivAt t ((hasDerivAt_id t).prodMk (hc.material t s))
  have hcst : ∀ t s, HasDerivAt (fun t => fderiv ℝ c (t, s) (0, 1))
      (fderiv ℝ (fderiv ℝ c) (t, s) (1, 0) (0, 1)) t := fun t s => by
    have h1 : HasDerivAt (fun t => fderiv ℝ c (t, s)) (fderiv ℝ (fderiv ℝ c) (t, s) (1, 0)) t :=
      (hDcd (t, s)).hasFDerivAt.comp_hasDerivAt t (hline1 t s)
    simpa using h1.clm_apply (hasDerivAt_const t ((0 : ℝ), (1 : ℝ)))
  set F : ℝ → ℝ → ℝ := fun t s => ⟪u (t, c (t, s)), fderiv ℝ c (t, s) (0, 1)⟫_ℝ with hF
  set F' : ℝ → ℝ → ℝ := fun t s => ⟪u (t, c (t, s)), fderiv ℝ (fderiv ℝ c) (t, s) (1, 0) (0, 1)⟫_ℝ +
    ⟪fderiv ℝ u (t, c (t, s)) (1, u (t, c (t, s))), fderiv ℝ c (t, s) (0, 1)⟫_ℝ with hF'
  have hcc := hc.contDiff.continuous
  have huc := h.contDiff.continuous
  have hgraph : Continuous fun q : ℝ × ℝ => (q.1, c q) := by fun_prop
  have hDcc := hDc.continuous
  have hFc : Continuous (Function.uncurry F) :=
    (huc.comp hgraph).inner (hDcc.clm_apply continuous_const)
  have hF'c : Continuous (Function.uncurry F') :=
    ((huc.comp hgraph).inner (((hDc.continuous_fderiv one_ne_zero).clm_apply
      continuous_const).clm_apply continuous_const)).add
      ((((h.contDiff.continuous_fderiv one_ne_zero).comp hgraph).clm_apply
        (continuous_const.prodMk (huc.comp hgraph))).inner (hDcc.clm_apply continuous_const))
  have hcirc : circulation u c = fun t => ∫ s in (0 : ℝ)..1, F t s := by
    funext t
    exact intervalIntegral.integral_congr fun s _ => by simp only [hF, (hcs t s).deriv]
  -- the integrand is the derivative of `½ |u|² - h(p) - Φ` along the loop, `h' = 1 / R`
  have hzero : ∀ t, ∫ s in (0 : ℝ)..1, F' t s = 0 := fun t => by
    have hRc : Continuous fun y => 1 / R y := continuous_const.div h.cont_R fun y => (h.pos_R y).ne'
    have henth : ∀ y, HasDerivAt (fun y => ∫ z in (0 : ℝ)..y, 1 / R z) (1 / R y) y := fun y =>
      intervalIntegral.integral_hasDerivAt_right (hRc.intervalIntegrable _ _)
        (hRc.stronglyMeasurableAtFilter _ _) hRc.continuousAt
    have hG : ∀ s, HasDerivAt (fun s => 1 / 2 * ‖u (t, c (t, s))‖ ^ 2 -
        (∫ z in (0 : ℝ)..p (t, c (t, s)), 1 / R z) - Φ (t, c (t, s))) (F' t s) s := fun s => by
      have h1 : HasDerivAt (fun s => ‖u (t, c (t, s))‖ ^ 2) _ s := (hmix t s).norm_sq
      have h2 := (henth (p (t, c (t, s)))).comp s (hasDerivAt_space h.diff_p t (hcs t s))
      have h3 := hasDerivAt_space h.diff_Φ t (hcs t s)
      refine (((h1.const_mul (1 / 2)).fun_sub h2).fun_sub h3).congr_deriv ?_
      simp only [hF', h.euler, inner_sub_left, inner_smul_left, conj_trivial]; ring
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun s _ => hG s)
      ((hF'c.comp (Continuous.prodMk_right t)).intervalIntegrable _ _), hc.closed t, sub_self]
  rw [hcirc]
  have hd : ∀ t, HasDerivAt (fun t => ∫ s in (0 : ℝ)..1, F t s) 0 t := fun t =>
    (Fields.hasDerivAt_intervalIntegral hFc hF'c (fun t s => (hut t s).inner ℝ (hcst t s)) 0 1
      t).congr_deriv (hzero t)
  exact is_const_of_deriv_eq_zero (fun t => (hd t).differentiableAt) (fun t => (hd t).deriv) t t'

end Discipline.Kelvin
