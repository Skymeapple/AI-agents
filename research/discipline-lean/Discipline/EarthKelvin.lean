import Discipline.PhysicsFields

/-! # Kelvin's circulation theorem -/

namespace Discipline.Kelvin

open Set MeasureTheory
open scoped InnerProductSpace Gradient

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [CompleteSpace E]

/-- A flow `u(t, x)` of an ideal barotropic fluid in `E` (the space or the plane): the density is a
function `R` of the pressure `p`, continuous and positive on the pressures that occur, the body force is
`-∇Φ`, and Euler's equation `Du/Dt = -∇p / ρ - ∇Φ` holds, where `Du/Dt = ∂u/∂t + (u · ∇) u` is the
derivative of `u` in the direction `(1, u)` of space-time. The equation of continuity is not needed. -/
structure Flow (u : ℝ × E → E) (p Φ : ℝ × E → ℝ) (R : ℝ → ℝ) : Prop where
  contDiff : ContDiff ℝ 1 u
  diff_p : Differentiable ℝ p
  diff_Φ : Differentiable ℝ Φ
  cont_R : ContinuousOn R (range p)
  pos_R : ∀ q, 0 < R (p q)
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

/-- Along a curve at the time `t`, the specific volume `1 / R(p)` is a function of the pressure that is
continuous on the whole line: only the pressures met by the curve matter. -/
theorem exists_inv_density {u : ℝ × E → E} {p Φ : ℝ × E → ℝ} {R : ℝ → ℝ} (h : Flow u p Φ R) {γ : ℝ → E}
    (hγ : Continuous γ) (t : ℝ) : ∃ g : ℝ → ℝ, Continuous g ∧
      ∀ s ∈ Icc (0 : ℝ) 1, g (p (t, γ s)) = 1 / R (p (t, γ s)) := by
  have hP : Continuous fun s => p (t, γ s) := h.diff_p.continuous.comp (by fun_prop)
  obtain ⟨m, hm, hmin⟩ := isCompact_Icc.exists_isMinOn (nonempty_Icc.2 zero_le_one) hP.continuousOn
  obtain ⟨M, hM, hmax⟩ := isCompact_Icc.exists_isMaxOn (nonempty_Icc.2 zero_le_one) hP.continuousOn
  have hmM : p (t, γ m) ≤ p (t, γ M) := hmin hM
  have hsub : Icc (p (t, γ m)) (p (t, γ M)) ⊆ range p :=
    (isPreconnected_range h.diff_p.continuous).ordConnected.out (mem_range_self _) (mem_range_self _)
  have hc : ContinuousOn (fun y => 1 / R y) (Icc (p (t, γ m)) (p (t, γ M))) :=
    continuousOn_const.div (h.cont_R.mono hsub) fun y hy => by
      obtain ⟨q, rfl⟩ := hsub hy; exact (h.pos_R q).ne'
  exact ⟨IccExtend hmM (restrict _ fun y => 1 / R y), hc.restrict.Icc_extend', fun s hs =>
    IccExtend_of_mem hmM _ ⟨hmin hs, hmax hs⟩⟩

/-- Entry 45, **Kelvin's circulation theorem**: in the flow of an ideal barotropic fluid under
conservative body forces, the circulation around a `C²` loop that moves with the fluid is constant in time.
The density need be a positive continuous function of the pressure only on the pressures that occur, so
ideal gases are included. -/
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
    obtain ⟨g, hg, hgR⟩ := exists_inv_density h
      (γ := fun s => c (t, s)) (hcc.comp (Continuous.prodMk_right t)) t
    have henth : ∀ y, HasDerivAt (fun y => ∫ z in (0 : ℝ)..y, g z) (g y) y := fun y =>
      intervalIntegral.integral_hasDerivAt_right (hg.intervalIntegrable _ _)
        (hg.stronglyMeasurableAtFilter _ _) hg.continuousAt
    have hG : ∀ s ∈ uIcc (0 : ℝ) 1, HasDerivAt (fun s => 1 / 2 * ‖u (t, c (t, s))‖ ^ 2 -
        (∫ z in (0 : ℝ)..p (t, c (t, s)), g z) - Φ (t, c (t, s))) (F' t s) s := fun s hs => by
      have h1 : HasDerivAt (fun s => ‖u (t, c (t, s))‖ ^ 2) _ s := (hmix t s).norm_sq
      have h2 := (henth (p (t, c (t, s)))).comp s (hasDerivAt_space h.diff_p t (hcs t s))
      rw [hgR s (by rwa [uIcc_of_le zero_le_one] at hs)] at h2
      have h3 := hasDerivAt_space h.diff_Φ t (hcs t s)
      refine (((h1.const_mul (1 / 2)).fun_sub h2).fun_sub h3).congr_deriv ?_
      simp only [hF', h.euler, inner_sub_left, inner_smul_left, conj_trivial]; ring
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hG
      ((hF'c.comp (Continuous.prodMk_right t)).intervalIntegrable _ _), hc.closed t, sub_self]
  rw [hcirc]
  have hd : ∀ t, HasDerivAt (fun t => ∫ s in (0 : ℝ)..1, F t s) 0 t := fun t =>
    (Fields.hasDerivAt_intervalIntegral hFc hF'c (fun t s => (hut t s).inner ℝ (hcst t s)) 0 1
      t).congr_deriv (hzero t)
  exact is_const_of_deriv_eq_zero (fun t => (hd t).differentiableAt) (fun t => (hd t).deriv) t t'

/-- The assumptions allow ideal gases: the isothermal atmosphere at rest, with the gas law `ρ = p`, the
pressure `p = exp (-z)` and the gravitational potential `Φ = z`. -/
example : Flow (E := EuclideanSpace ℝ (Fin 3)) (fun _ => 0) (fun q => Real.exp (-q.2 2)) (fun q => q.2 2)
    fun y => y := by
  have hz : ∀ x : EuclideanSpace ℝ (Fin 3),
      HasGradientAt (fun y : EuclideanSpace ℝ (Fin 3) => y 2) (EuclideanSpace.single 2 1) x := fun x => by
    rw [hasGradientAt_iff_hasFDerivAt]
    refine (EuclideanSpace.proj (𝕜 := ℝ) (2 : Fin 3)).hasFDerivAt.congr_fderiv ?_
    ext y
    rw [InnerProductSpace.toDual_apply_apply, EuclideanSpace.inner_single_left]; simp
  refine ⟨contDiff_const, by fun_prop, by fun_prop, continuousOn_id, fun q => Real.exp_pos _,
    fun t x => ?_⟩
  have hp : HasGradientAt (fun y : EuclideanSpace ℝ (Fin 3) => Real.exp (-y 2))
      (-Real.exp (-x 2) • EuclideanSpace.single 2 1) x := by
    rw [hasGradientAt_iff_hasFDerivAt]
    refine ((hz x).hasFDerivAt.neg.exp).congr_fderiv ?_
    ext y; simp
  rw [hp.gradient, (hz x).gradient, smul_smul]
  have : -(1 / Real.exp (-x 2)) * -Real.exp (-x 2) = 1 := by field_simp
  simp [this]

end Discipline.Kelvin
