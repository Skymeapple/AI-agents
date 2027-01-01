import Discipline.PhysicsFields

/-! # Lagrangian mechanics: the Euler-Lagrange equation and Noether's theorem -/

namespace Discipline.Lagrange

open Set MeasureTheory Topology
open scoped ContDiff

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- The derivative `∂L/∂q` of a Lagrangian `L(t, q, v)`, a linear form on the configuration space. -/
noncomputable def dq (L : ℝ × E × E → ℝ) (p : ℝ × E × E) : E →L[ℝ] ℝ :=
  (fderiv ℝ L p).comp ((ContinuousLinearMap.inr ℝ ℝ (E × E)).comp (ContinuousLinearMap.inl ℝ E E))

/-- The derivative `∂L/∂v` (the momentum). -/
noncomputable def dv (L : ℝ × E × E → ℝ) (p : ℝ × E × E) : E →L[ℝ] ℝ :=
  (fderiv ℝ L p).comp ((ContinuousLinearMap.inr ℝ ℝ (E × E)).comp (ContinuousLinearMap.inr ℝ E E))

theorem dq_apply (L : ℝ × E × E → ℝ) (p : ℝ × E × E) (w : E) : dq L p w = fderiv ℝ L p (0, w, 0) := by
  simp [dq]

theorem dv_apply (L : ℝ × E × E → ℝ) (p : ℝ × E × E) (w : E) : dv L p w = fderiv ℝ L p (0, 0, w) := by
  simp [dv]

/-- The Euler-Lagrange equation `d/dt (∂L/∂v (t, q, q')) = ∂L/∂q (t, q, q')` at the time `t`. -/
def EulerLagrange (L : ℝ × E × E → ℝ) (q : ℝ → E) (t : ℝ) : Prop :=
  HasDerivAt (fun t => dv L (t, q t, deriv q t)) (dq L (t, q t, deriv q t)) t

/-- The action `∫_a^b L(t, q, q') dt`. -/
noncomputable def action (L : ℝ × E × E → ℝ) (a b : ℝ) (q : ℝ → E) : ℝ :=
  ∫ t in a..b, L (t, q t, deriv q t)

/-- Differentiation under the integral over a bounded interval, for a derivative that is continuous near
the parameter `s₀`. -/
theorem hasDerivAt_intervalIntegral_near {F F' : ℝ → ℝ → ℝ} {a b s₀ δ : ℝ} (hδ : 0 < δ)
    (hF : ContinuousOn (Function.uncurry F) (Metric.closedBall s₀ δ ×ˢ uIcc a b))
    (hF' : ContinuousOn (Function.uncurry F') (Metric.closedBall s₀ δ ×ˢ uIcc a b))
    (hd : ∀ s ∈ Metric.ball s₀ δ, ∀ t ∈ uIcc a b, HasDerivAt (fun s => F s t) (F' s t) s) :
    HasDerivAt (fun s => ∫ t in a..b, F s t) (∫ t in a..b, F' s₀ t) s₀ := by
  obtain ⟨C, hC⟩ := ((isCompact_closedBall s₀ δ).prod (isCompact_uIcc (a := a) (b := b))
    ).exists_bound_of_continuousOn hF'
  have hs₀ : s₀ ∈ Metric.closedBall s₀ δ := Metric.mem_closedBall_self hδ.le
  have h1 : ∀ {G : ℝ → ℝ → ℝ}, ContinuousOn (Function.uncurry G)
      (Metric.closedBall s₀ δ ×ˢ uIcc a b) → ∀ s ∈ Metric.closedBall s₀ δ, ContinuousOn (G s) (uIcc a b) :=
    fun hG s hs => hG.comp (Continuous.prodMk_right s).continuousOn fun t ht => ⟨hs, ht⟩
  have hm : ∀ {g : ℝ → ℝ}, ContinuousOn g (uIcc a b) →
      AEStronglyMeasurable g (volume.restrict (uIoc a b)) := fun hg =>
    (hg.mono uIoc_subset_uIcc).aestronglyMeasurable measurableSet_uIoc
  refine (intervalIntegral.hasDerivAt_integral_of_dominated_loc_of_deriv_le (bound := fun _ => C)
    (Metric.ball_mem_nhds s₀ hδ) ?_ (h1 hF s₀ hs₀).intervalIntegrable (hm (h1 hF' s₀ hs₀))
    (.of_forall fun t ht s hs => hC (s, t) ⟨Metric.ball_subset_closedBall hs, uIoc_subset_uIcc ht⟩)
    intervalIntegrable_const (.of_forall fun t ht s hs => hd s hs t (uIoc_subset_uIcc ht))).2
  filter_upwards [Metric.ball_mem_nhds s₀ hδ] with s hs
  exact hm (h1 hF s (Metric.ball_subset_closedBall hs))

/-- Small variations of a curve that runs in the open set `U` during `[a, b]` run in `U` as well. -/
theorem exists_variation_mem {U : Set E} (hU : IsOpen U) {q η : ℝ → E} (hq : Continuous q)
    (hη : Continuous η) {a b : ℝ} (hqU : ∀ t ∈ Icc a b, q t ∈ U) :
    ∃ δ > 0, ∀ ε ∈ Metric.closedBall (0 : ℝ) δ, ∀ t ∈ Icc a b, q t + ε • η t ∈ U := by
  have ho : IsOpen ((fun p : ℝ × ℝ => q p.2 + p.1 • η p.2) ⁻¹' U) := hU.preimage (by fun_prop)
  obtain ⟨u, w, hu, -, h0, hw, huw⟩ := generalized_tube_lemma (isCompact_singleton (x := (0 : ℝ)))
    (isCompact_Icc (a := a) (b := b)) ho (by
      rintro ⟨ε, t⟩ ⟨hε, ht⟩
      rw [mem_singleton_iff] at hε
      change q t + ε • η t ∈ U
      simpa [show ε = 0 from hε] using hqU t ht)
  obtain ⟨δ, hδ, hsub⟩ := Metric.nhds_basis_closedBall.mem_iff.1 (hu.mem_nhds (h0 (mem_singleton _)))
  exact ⟨δ, hδ, fun ε hε t ht => huw (show (ε, t) ∈ u ×ˢ w from ⟨hsub hε, hw ht⟩)⟩

/-- First variation of the action, for a Lagrangian on the open set `U` of configurations. -/
theorem hasDerivAt_action {U : Set E} (hU : IsOpen U) {L : ℝ × E × E → ℝ}
    (hL : ContDiffOn ℝ 1 L (univ ×ˢ U ×ˢ univ)) {q η : ℝ → E} (hq : ContDiff ℝ 1 q)
    (hη : ContDiff ℝ 1 η) {a b : ℝ} (hab : a ≤ b) (hqU : ∀ t ∈ Icc a b, q t ∈ U) :
    HasDerivAt (fun ε : ℝ => action L a b fun t => q t + ε • η t)
      (∫ t in a..b, (dq L (t, q t, deriv q t) (η t) + dv L (t, q t, deriv q t) (deriv η t))) 0 := by
  have hqd := hq.differentiable one_ne_zero
  have hηd := hη.differentiable one_ne_zero
  have hq' := hq.continuous_deriv le_rfl
  have hη' := hη.continuous_deriv le_rfl
  have hqc := hq.continuous
  have hηc := hη.continuous
  have hO : IsOpen (univ ×ˢ U ×ˢ univ : Set (ℝ × E × E)) := isOpen_univ.prod (hU.prod isOpen_univ)
  have hder : ∀ (ε t : ℝ), deriv (fun t => q t + ε • η t) t = deriv q t + ε • deriv η t := fun ε t =>
    ((hqd t).hasDerivAt.fun_add ((hηd t).hasDerivAt.fun_const_smul ε)).deriv
  obtain ⟨δ, hδ, hmem⟩ := exists_variation_mem hU hqc hηc hqU
  have hjet : Continuous fun p : ℝ × ℝ => (p.2, q p.2 + p.1 • η p.2, deriv q p.2 + p.1 • deriv η p.2) := by
    fun_prop
  have hmaps : MapsTo (fun p : ℝ × ℝ => (p.2, q p.2 + p.1 • η p.2, deriv q p.2 + p.1 • deriv η p.2))
      (Metric.closedBall 0 δ ×ˢ uIcc a b) (univ ×ˢ U ×ˢ univ) := fun p hp =>
    ⟨mem_univ _, hmem p.1 hp.1 p.2 (by rw [← uIcc_of_le hab]; exact hp.2), mem_univ _⟩
  have hmain := hasDerivAt_intervalIntegral_near (a := a) (b := b) hδ
    (F := fun ε t => L (t, q t + ε • η t, deriv q t + ε • deriv η t))
    (F' := fun ε t => fderiv ℝ L (t, q t + ε • η t, deriv q t + ε • deriv η t) (0, η t, deriv η t))
    (hL.continuousOn.comp hjet.continuousOn hmaps)
    (((hL.continuousOn_fderiv_of_isOpen hO le_rfl).comp hjet.continuousOn hmaps).clm_apply
      (by fun_prop : Continuous fun p : ℝ × ℝ => ((0 : ℝ), η p.2, deriv η p.2)).continuousOn)
    (fun ε hε t ht => by
      have h1 : HasDerivAt (fun ε : ℝ => (t, q t + ε • η t, deriv q t + ε • deriv η t))
          ((0 : ℝ), η t, deriv η t) ε := by
        have h2 : ∀ x y : E, HasDerivAt (fun ε : ℝ => x + ε • y) y ε := fun x y => by
          simpa using ((hasDerivAt_id ε).smul_const y).const_add x
        exact (hasDerivAt_const ε t).prodMk ((h2 _ _).prodMk (h2 _ _))
      have h3 := hmaps (x := (ε, t)) ⟨Metric.ball_subset_closedBall hε, ht⟩
      exact ((hL.differentiableOn one_ne_zero).differentiableAt
        (hO.mem_nhds h3)).hasFDerivAt.comp_hasDerivAt ε h1)
  have e : (fun ε : ℝ => action L a b fun t => q t + ε • η t) =
      fun ε => ∫ t in a..b, L (t, q t + ε • η t, deriv q t + ε • deriv η t) := by
    funext ε; simp only [action, hder]
  rw [e]
  refine hmain.congr_deriv (intervalIntegral.integral_congr fun t _ => ?_)
  simp only [zero_smul, add_zero, dq_apply, dv_apply, ← map_add]
  simp

/-- Entry 4, the Euler-Lagrange equation for **stationary** curves: it is enough that the derivative at
`ε = 0` of the action of `q + ε η` vanishes for each smooth `η` that vanishes at the end points. The
Lagrangian is `C²` for configurations in an open set `U` in which `q` runs during `[a, b]`. -/
theorem euler_lagrange_of_stationary {U : Set E} (hU : IsOpen U) {L : ℝ × E × E → ℝ}
    (hL : ContDiffOn ℝ 2 L (univ ×ˢ U ×ˢ univ)) {q : ℝ → E} (hq : ContDiff ℝ 2 q) {a b : ℝ} (hab : a < b)
    (hqU : ∀ t ∈ Icc a b, q t ∈ U)
    (hstat : ∀ η : ℝ → E, ContDiff ℝ ∞ η → η a = 0 → η b = 0 →
      deriv (fun ε : ℝ => action L a b fun t => q t + ε • η t) 0 = 0) :
    ∀ t ∈ Icc a b, EulerLagrange L q t := by
  have hq' : ContDiff ℝ 1 (deriv q) := ((contDiff_succ_iff_deriv (n := 1)).1 hq).2.2
  have hO : IsOpen (univ ×ˢ U ×ˢ univ : Set (ℝ × E × E)) := isOpen_univ.prod (hU.prod isOpen_univ)
  -- the open set of times at which `q` is in `U`
  obtain ⟨V, hVd⟩ : ∃ V, V = q ⁻¹' U := ⟨_, rfl⟩
  have hV : IsOpen V := by rw [hVd]; exact hU.preimage hq.continuous
  have hIV : Icc a b ⊆ V := fun t ht => by rw [hVd]; exact hqU t ht
  have huV : uIcc a b ⊆ V := by rwa [uIcc_of_le hab.le]
  have hjet : ContDiff ℝ 1 fun t => (t, q t, deriv q t) :=
    contDiff_id.prodMk ((hq.of_le (by norm_num)).prodMk hq')
  have hmaps : MapsTo (fun t => (t, q t, deriv q t)) V (univ ×ˢ U ×ˢ univ) := fun t ht =>
    ⟨mem_univ _, by rw [hVd] at ht; exact ht, mem_univ _⟩
  have hdL : ContDiffOn ℝ 1 (fderiv ℝ L) (univ ×ˢ U ×ˢ univ) := hL.fderiv_of_isOpen hO (by norm_num)
  have hdLj : ContDiffOn ℝ 1 (fun t => fderiv ℝ L (t, q t, deriv q t)) V :=
    hdL.comp hjet.contDiffOn hmaps
  have hP : ContDiffOn ℝ 1 (fun t => dv L (t, q t, deriv q t)) V := hdLj.clm_comp contDiffOn_const
  have hQ : ContinuousOn (fun t => dq L (t, q t, deriv q t)) V :=
    hdLj.continuousOn.clm_comp continuousOn_const
  set P := fun t => dv L (t, q t, deriv q t) with hPd
  set Q := fun t => dq L (t, q t, deriv q t) with hQd
  have hPder : ∀ t ∈ V, HasDerivAt P (deriv P t) t := fun t ht =>
    ((hP.differentiableOn one_ne_zero).differentiableAt (hV.mem_nhds ht)).hasDerivAt
  have hP' : ContinuousOn (deriv P) V := hP.continuousOn_deriv_of_isOpen hV le_rfl
  -- the scalar equation in the direction `w`, inside the interval
  have hin : ∀ w : E, ∀ t ∈ Ioo a b, (Q t - deriv P t) w = 0 := by
    intro w
    have hcont : ContinuousOn (fun t => (Q t - deriv P t) w) (Ioo a b) :=
      ((hQ.sub hP').clm_apply continuousOn_const).mono (Ioo_subset_Icc_self.trans hIV)
    have hzero : ∀ g : ℝ → ℝ, ContDiff ℝ ∞ g → HasCompactSupport g → tsupport g ⊆ Ioo a b →
        ∫ t, g t • (Q t - deriv P t) w = 0 := by
      intro g hg _ hsupp
      have hsub : Function.support (fun t => g t • (Q t - deriv P t) w) ⊆ Ioc a b := fun t ht =>
        Ioo_subset_Ioc_self (hsupp (subset_tsupport g fun h => ht (by simp [h])))
      have hga : g a = 0 := by
        by_contra h; exact lt_irrefl a (hsupp (subset_tsupport g h)).1
      have hgb : g b = 0 := by
        by_contra h; exact lt_irrefl b (hsupp (subset_tsupport g h)).2
      have hg1 : ContDiff ℝ 1 g := hg.of_le (by norm_cast)
      have hgd : ∀ t, HasDerivAt g (deriv g t) t := fun t =>
        ((hg1.differentiable one_ne_zero) t).hasDerivAt
      have hg' := hg1.continuous_deriv le_rfl
      have hη : ∀ t, deriv (fun t => g t • w) t = deriv g t • w := fun t =>
        ((hgd t).smul_const w).deriv
      have hvar := hasDerivAt_action (η := fun t => g t • w) hU (hL.of_le (by norm_num))
        (hq.of_le (by norm_num)) (hg1.smul contDiff_const : ContDiff ℝ 1 fun t => g t • w) hab.le hqU
      have h0 := hvar.deriv.symm.trans
        (hstat (fun t => g t • w) (hg.smul contDiff_const) (by simp [hga]) (by simp [hgb]))
      have hPw : ∀ t ∈ V, HasDerivAt (fun t => P t w) (deriv P t w) t := fun t ht => by
        simpa using (hPder t ht).clm_apply (hasDerivAt_const t w)
      have hPw' : ContinuousOn (fun t => deriv P t w) (uIcc a b) :=
        (hP'.clm_apply continuousOn_const).mono huV
      have hparts := intervalIntegral.integral_mul_deriv_eq_deriv_mul (a := a) (b := b)
        (u := fun t => P t w) (v := g) (fun t ht => hPw t (huV ht)) (fun t _ => hgd t)
        hPw'.intervalIntegrable (hg'.intervalIntegrable a b)
      simp only [hga, hgb, mul_zero, sub_zero, zero_sub] at hparts
      rw [← intervalIntegral.integral_eq_integral_of_support_subset hsub]
      have hQw : ContinuousOn (fun t => Q t w) (uIcc a b) := (hQ.clm_apply continuousOn_const).mono huV
      have hPwc : ContinuousOn (fun t => P t w) (uIcc a b) :=
        (hP.continuousOn.clm_apply continuousOn_const).mono huV
      have hgc := hg1.continuous
      have i1 : IntervalIntegrable (fun t => g t * Q t w) volume a b :=
        (hgc.continuousOn.mul hQw).intervalIntegrable
      have i2 : IntervalIntegrable (fun t => P t w * deriv g t) volume a b :=
        (hPwc.mul hg'.continuousOn).intervalIntegrable
      have i3 : IntervalIntegrable (fun t => deriv P t w * g t) volume a b :=
        (hPw'.mul hgc.continuousOn).intervalIntegrable
      have e1 : ∫ t in a..b, (g t * Q t w + P t w * deriv g t) = 0 := by
        rw [← h0]
        refine intervalIntegral.integral_congr fun t _ => ?_
        simp only [hη, map_smul, smul_eq_mul, hPd, hQd]; ring
      rw [intervalIntegral.integral_add i1 i2, hparts] at e1
      have e2 : ∀ t, g t • (Q t - deriv P t) w = g t * Q t w - deriv P t w * g t := fun t => by
        simp; ring
      simp only [e2]
      rw [intervalIntegral.integral_sub i1 i3]; linarith
    have hae := isOpen_Ioo.ae_eq_zero_of_integral_contDiff_smul_eq_zero
      (hcont.locallyIntegrableOn measurableSet_Ioo) hzero
    have h1 : (fun t => (Q t - deriv P t) w) =ᵐ[volume.restrict (Ioo a b)] fun _ => 0 :=
      (ae_restrict_iff' measurableSet_Ioo).2 hae
    exact fun t ht => Measure.eqOn_open_of_ae_eq h1 isOpen_Ioo hcont continuousOn_const ht
  have hcl : EqOn (fun t => Q t - deriv P t) (fun _ => 0) (Icc a b) := by
    have h1 : EqOn (fun t => Q t - deriv P t) (fun _ => 0) (Ioo a b) := fun t ht =>
      ContinuousLinearMap.ext fun w => hin w t ht
    exact h1.of_subset_closure ((hQ.sub hP').mono hIV) continuousOn_const Ioo_subset_Icc_self
      (closure_Ioo hab.ne).ge
  intro t ht
  have h1 := hPder t (hIV ht)
  rw [← sub_eq_zero.1 (hcl ht)] at h1
  exact h1

/-- Entry 4, **the Euler-Lagrange equation**: let `L(t, q, v)` be a `C²` Lagrangian for configurations in
an open set `U`, and let the `C²` curve `q` be an extremum (minimum or maximum) of the action on `[a, b]`
among the `C²` curves in `U` with the same end points. Then `d/dt (∂L/∂v) = ∂L/∂q` along `q`, for all
times in `[a, b]`. -/
theorem euler_lagrange {U : Set E} (hU : IsOpen U) {L : ℝ × E × E → ℝ}
    (hL : ContDiffOn ℝ 2 L (univ ×ˢ U ×ˢ univ)) {q : ℝ → E} (hq : ContDiff ℝ 2 q) {a b : ℝ} (hab : a < b)
    (hqU : ∀ t ∈ Icc a b, q t ∈ U)
    (hext : IsExtrOn (action L a b)
      {r | ContDiff ℝ 2 r ∧ r a = q a ∧ r b = q b ∧ ∀ t ∈ Icc a b, r t ∈ U} q) :
    ∀ t ∈ Icc a b, EulerLagrange L q t := by
  refine euler_lagrange_of_stationary hU hL hq hab hqU fun η hη ha hb => ?_
  obtain ⟨δ, hδ, hδU⟩ := exists_variation_mem hU hq.continuous hη.continuous hqU
  have hmem : ∀ᶠ ε : ℝ in 𝓝 0, (fun t => q t + ε • η t) ∈
      {r | ContDiff ℝ 2 r ∧ r a = q a ∧ r b = q b ∧ ∀ t ∈ Icc a b, r t ∈ U} := by
    filter_upwards [Metric.closedBall_mem_nhds (0 : ℝ) hδ] with ε hε
    exact ⟨hq.add (contDiff_const.smul (hη.of_le (by norm_cast))), by simp [ha], by simp [hb], hδU ε hε⟩
  have h0 : (fun t => q t + (0 : ℝ) • η t) = q := by simp
  have hloc : IsLocalExtr (fun ε : ℝ => action L a b fun t => q t + ε • η t) 0 := by
    rcases hext with h | h
    · left
      filter_upwards [hmem] with ε hε
      simpa [h0] using h hε
    · right
      filter_upwards [hmem] with ε hε
      simpa [h0] using h hε
  exact hloc.deriv_eq_zero

/-- A function with zero derivative on an open interval is constant there. -/
theorem const_on {J : Set ℝ} (hJ : IsOpen J) (hc : J.OrdConnected) {f : ℝ → ℝ}
    (h : ∀ t ∈ J, HasDerivAt f 0 t) {t t' : ℝ} (ht : t ∈ J) (ht' : t' ∈ J) : f t = f t' :=
  hJ.is_const_of_deriv_eq_zero hc.isPreconnected
    (fun t ht => (h t ht).differentiableAt.differentiableWithinAt) (fun t ht => (h t ht).deriv) ht ht'

/-- A one-parameter symmetry of the Lagrangian `L` on the open set `U` of configurations: a `C²` family of
maps `φ_s = φ(s, ·)` of `U` into itself with `φ_0 = id` such that `L(t, φ_s(q), Dφ_s(q) v) = L(t, q, v)`
for `q ∈ U`. -/
structure Symmetry (U : Set E) (L : ℝ × E × E → ℝ) (φ : ℝ × E → E) : Prop where
  contDiff : ContDiffOn ℝ 2 φ (univ ×ˢ U)
  maps : ∀ s, ∀ x ∈ U, φ (s, x) ∈ U
  zero : ∀ x ∈ U, φ (0, x) = x
  invariant : ∀ s t, ∀ x ∈ U, ∀ v, L (t, φ (s, x), fderiv ℝ (fun y => φ (s, y)) x v) = L (t, x, v)

/-- The infinitesimal generator `ξ(x) = ∂/∂s φ_s(x)` at `s = 0`. -/
noncomputable def generator (φ : ℝ × E → E) (x : E) : E := deriv (fun s => φ (s, x)) 0

/-- Entry 5, **Noether's theorem** (mechanics): let the Lagrangian `L` be differentiable for configurations
in the open set `U`, and let `φ` be a one-parameter symmetry of `L` on `U` with generator `ξ`. Then along
every solution `q` in `U` of the Euler-Lagrange equations, of class `C²` on an open interval `J`, the
quantity `∂L/∂v (t, q, q') · ξ(q)` is constant. -/
theorem noether {U : Set E} (hU : IsOpen U) {L : ℝ × E × E → ℝ}
    (hL : DifferentiableOn ℝ L (univ ×ˢ U ×ˢ univ)) {φ : ℝ × E → E} (hφ : Symmetry U L φ) {J : Set ℝ}
    (hJ : IsOpen J) (hJc : J.OrdConnected) {q : ℝ → E} (hq : ContDiffOn ℝ 2 q J) (hqU : ∀ t ∈ J, q t ∈ U)
    (hEL : ∀ t ∈ J, EulerLagrange L q t) {t t' : ℝ} (ht : t ∈ J) (ht' : t' ∈ J) :
    dv L (t, q t, deriv q t) (generator φ (q t)) =
      dv L (t', q t', deriv q t') (generator φ (q t')) := by
  refine const_on hJ hJc (f := fun t => dv L (t, q t, deriv q t) (generator φ (q t)))
    (fun t ht => ?_) ht ht'
  have hO : IsOpen (univ ×ˢ U : Set (ℝ × E)) := isOpen_univ.prod hU
  have hO' : IsOpen (univ ×ˢ U ×ˢ univ : Set (ℝ × E × E)) := isOpen_univ.prod (hU.prod isOpen_univ)
  have hφd : ∀ s, ∀ x ∈ U, DifferentiableAt ℝ φ (s, x) := fun s x hx =>
    (hφ.contDiff.differentiableOn (by norm_num)).differentiableAt (hO.mem_nhds ⟨mem_univ s, hx⟩)
  have hφ' : ∀ s, ∀ x ∈ U, DifferentiableAt ℝ (fderiv ℝ φ) (s, x) := fun s x hx =>
    ((hφ.contDiff.fderiv_of_isOpen (m := 1) hO (by norm_num)).differentiableOn
      one_ne_zero).differentiableAt (hO.mem_nhds ⟨mem_univ s, hx⟩)
  have hs : ∀ s, ∀ x ∈ U, HasDerivAt (fun s : ℝ => φ (s, x)) (fderiv ℝ φ (s, x) (1, 0)) s := fun s x hx =>
    (hφd s x hx).hasFDerivAt.comp_hasDerivAt s ((hasDerivAt_id s).prodMk (hasDerivAt_const s x))
  have hgen : ∀ x ∈ U, generator φ x = fderiv ℝ φ (0, x) (1, 0) := fun x hx => (hs 0 x hx).deriv
  have hspace : ∀ s, ∀ x ∈ U, ∀ v, fderiv ℝ (fun y => φ (s, y)) x v = fderiv ℝ φ (s, x) (0, v) :=
    fun s x hx v => by
      have h1 : HasFDerivAt (fun y : E => ((s, y) : ℝ × E)) (ContinuousLinearMap.inr ℝ ℝ E) x :=
        hasFDerivAt_prodMk_right s x
      have h2 := (hφd s x hx).hasFDerivAt.comp x h1
      change fderiv ℝ (φ ∘ fun y => (s, y)) x v = _
      rw [h2.fderiv]; simp
  have hqt : HasDerivAt q (deriv q t) t :=
    ((hq.differentiableOn (by norm_num)).differentiableAt (hJ.mem_nhds ht)).hasDerivAt
  have hx : q t ∈ U := hqU t ht
  have hqU' : ∀ᶠ t' in 𝓝 t, q t' ∈ U := hqt.continuousAt (hU.mem_nhds hx)
  have hEt := hEL t ht
  rw [EulerLagrange] at hEt
  set x := q t
  set v := deriv q t
  -- derivative of the invariance at `s = 0`
  have h1 : HasDerivAt (fun s : ℝ => fderiv ℝ φ (s, x) (0, v))
      (fderiv ℝ (fderiv ℝ φ) (0, x) (1, 0) (0, v)) 0 := by
    have h2 : HasDerivAt (fun s : ℝ => fderiv ℝ φ (s, x)) (fderiv ℝ (fderiv ℝ φ) (0, x) (1, 0)) 0 :=
      (hφ' 0 x hx).hasFDerivAt.comp_hasDerivAt (0 : ℝ)
        ((hasDerivAt_id (0 : ℝ)).prodMk (hasDerivAt_const (0 : ℝ) x))
    simpa using h2.clm_apply (hasDerivAt_const (0 : ℝ) ((0, v) : ℝ × E))
  have hv0 : fderiv ℝ φ (0, x) (0, v) = v := by
    have h2 : (fun y => φ (0, y)) =ᶠ[𝓝 x] id := by
      filter_upwards [hU.mem_nhds hx] with y hy using hφ.zero y hy
    rw [← hspace 0 x hx, h2.fderiv_eq, fderiv_id]; rfl
  have hinv : dq L (t, x, v) (generator φ x) +
      dv L (t, x, v) (fderiv ℝ (fderiv ℝ φ) (0, x) (1, 0) (0, v)) = 0 := by
    have hcurve : HasDerivAt (fun s : ℝ => (t, φ (s, x), fderiv ℝ φ (s, x) (0, v)))
        ((0 : ℝ), fderiv ℝ φ (0, x) (1, 0), fderiv ℝ (fderiv ℝ φ) (0, x) (1, 0) (0, v)) 0 :=
      (hasDerivAt_const _ _).prodMk ((hs 0 x hx).prodMk h1)
    have h3 := (hL.differentiableAt (hO'.mem_nhds (x := (t, φ (0, x), fderiv ℝ φ (0, x) (0, v)))
      ⟨mem_univ _, hφ.maps 0 x hx, mem_univ _⟩)).hasFDerivAt.comp_hasDerivAt (0 : ℝ) hcurve
    have h4 : (L ∘ fun s : ℝ => (t, φ (s, x), fderiv ℝ φ (s, x) (0, v))) = fun _ => L (t, x, v) :=
      funext fun s => by simp only [Function.comp, ← hspace s x hx]; exact hφ.invariant s t x hx v
    rw [h4, hφ.zero x hx, hv0] at h3
    have h5 := h3.unique (hasDerivAt_const _ _)
    rw [hgen x hx, dq_apply, dv_apply, ← map_add]
    simpa using h5
  -- derivative of the generator along the curve, and symmetry of the second derivative
  have h6 : HasDerivAt (fun t => generator φ (q t))
      (fderiv ℝ (fderiv ℝ φ) (0, x) (0, v) (1, 0)) t := by
    have h8 : (fun t => generator φ (q t)) =ᶠ[𝓝 t] fun t => fderiv ℝ φ (0, q t) (1, 0) := by
      filter_upwards [hqU'] with t' ht' using hgen _ ht'
    refine HasDerivAt.congr_of_eventuallyEq ?_ h8
    have h7 : HasDerivAt (fun t => fderiv ℝ φ (0, q t)) (fderiv ℝ (fderiv ℝ φ) (0, x) (0, v)) t :=
      (hφ' 0 x hx).hasFDerivAt.comp_hasDerivAt t ((hasDerivAt_const t (0 : ℝ)).prodMk hqt)
    simpa using h7.clm_apply (hasDerivAt_const t ((1, 0) : ℝ × E))
  have hsymm : fderiv ℝ (fderiv ℝ φ) (0, x) (0, v) (1, 0) = fderiv ℝ (fderiv ℝ φ) (0, x) (1, 0) (0, v) :=
    ((hφ.contDiff.contDiffAt (hO.mem_nhds ⟨mem_univ 0, hx⟩)).isSymmSndFDerivAt (by simp)) _ _
  refine (hEt.clm_apply h6).congr_deriv ?_
  rw [hsymm]; exact hinv

/-- Entry 5, the case of time translations: if the Lagrangian does not depend on time, the energy
`∂L/∂v (q, q') · q' - L(q, q')` is constant along the solutions of the Euler-Lagrange equations. -/
theorem energy_conserved {U : Set E} (hU : IsOpen U) {L : ℝ × E × E → ℝ}
    (hL : DifferentiableOn ℝ L (univ ×ˢ U ×ˢ univ))
    (htime : ∀ t t', ∀ x ∈ U, ∀ v, L (t, x, v) = L (t', x, v)) {J : Set ℝ} (hJ : IsOpen J)
    (hJc : J.OrdConnected) {q : ℝ → E} (hq : ContDiffOn ℝ 2 q J) (hqU : ∀ t ∈ J, q t ∈ U) (hEL : ∀ t ∈ J, EulerLagrange L q t) {t t' : ℝ} (ht : t ∈ J)
    (ht' : t' ∈ J) :
    dv L (t, q t, deriv q t) (deriv q t) - L (t, q t, deriv q t) =
      dv L (t', q t', deriv q t') (deriv q t') - L (t', q t', deriv q t') := by
  refine const_on hJ hJc (f := fun t => dv L (t, q t, deriv q t) (deriv q t) - L (t, q t, deriv q t))
    (fun t ht => ?_) ht ht'
  have hqt : HasDerivAt q (deriv q t) t :=
    ((hq.differentiableOn (by norm_num)).differentiableAt (hJ.mem_nhds ht)).hasDerivAt
  have hqt' : HasDerivAt (deriv q) (deriv (deriv q) t) t :=
    (((contDiffOn_succ_iff_deriv_of_isOpen (n := 1) hJ).1 hq).2.2.differentiableOn
      one_ne_zero |>.differentiableAt (hJ.mem_nhds ht)).hasDerivAt
  have hLt : DifferentiableAt ℝ L (t, q t, deriv q t) := hL.differentiableAt
    ((isOpen_univ.prod (hU.prod isOpen_univ)).mem_nhds ⟨mem_univ _, hqU t ht, mem_univ _⟩)
  have h0 : fderiv ℝ L (t, q t, deriv q t) (1, 0, 0) = 0 := by
    have h1 := hLt.hasFDerivAt.comp_hasDerivAt t
      ((hasDerivAt_id t).prodMk ((hasDerivAt_const t (q t)).prodMk (hasDerivAt_const t (deriv q t))))
    have h2 : (L ∘ fun s => (id s, q t, deriv q t)) = fun _ => L (t, q t, deriv q t) :=
      funext fun s => htime _ _ _ (hqU t ht) _
    rw [h2] at h1
    exact h1.unique (hasDerivAt_const _ _)
  have h1 := hLt.hasFDerivAt.comp_hasDerivAt t
    ((hasDerivAt_id t).prodMk (hqt.prodMk hqt'))
  refine (((hEL t ht).clm_apply hqt').fun_sub h1).congr_deriv ?_
  have h2 : ((1 : ℝ), deriv q t, deriv (deriv q) t) =
      (1, 0, 0) + ((0, deriv q t, 0) + (0, 0, deriv (deriv q) t)) := by simp
  rw [h2, map_add, map_add, h0, dq_apply, dv_apply]; ring

section Central

/-! ### Central potentials: rotations give the conservation of angular momentum -/

open scoped InnerProductSpace

variable {F : Type*} [NormedAddCommGroup F] [InnerProductSpace ℝ F]

/-- The Lagrangian `|v|² / 2 - V(|q|)` of a particle of unit mass in a central potential, for instance
`V(ρ) = -k / ρ`. -/
noncomputable def centralL (V : ℝ → ℝ) (p : ℝ × F × F) : ℝ := ‖p.2.2‖ ^ 2 / 2 - V ‖p.2.1‖

theorem differentiableOn_centralL {V : ℝ → ℝ} (hV : DifferentiableOn ℝ V (Ioi 0)) :
    DifferentiableOn ℝ (centralL (F := F) V) (univ ×ˢ {0}ᶜ ×ˢ univ) := fun p hp => by
  have h0 : p.2.1 ≠ 0 := hp.2.1
  have h1 : DifferentiableAt ℝ (fun p : ℝ × F × F => ‖p.2.1‖) p :=
    DifferentiableAt.norm ℝ (by fun_prop) h0
  have h2 : DifferentiableAt ℝ V ‖p.2.1‖ := hV.differentiableAt (Ioi_mem_nhds (norm_pos_iff.2 h0))
  have h4 : DifferentiableAt ℝ (fun p : ℝ × F × F => p.2.2) p := by fun_prop
  have h3 : DifferentiableAt ℝ (fun p : ℝ × F × F => ‖p.2.2‖ ^ 2 / 2) p := by
    simp only [div_eq_inv_mul]; exact (h4.norm_sq ℝ).const_mul _
  exact (h3.sub (h2.comp p h1)).differentiableWithinAt

theorem dv_centralL {V : ℝ → ℝ} (hV : DifferentiableOn ℝ V (Ioi 0)) {t : ℝ} {x : F} (hx : x ≠ 0)
    (v w : F) : dv (centralL V) (t, x, v) w = ⟪v, w⟫_ℝ := by
  have h1 : DifferentiableAt ℝ (centralL V) (t, x, v) := (differentiableOn_centralL hV).differentiableAt
    ((isOpen_univ.prod (isOpen_compl_singleton.prod isOpen_univ)).mem_nhds
      ⟨mem_univ _, hx, mem_univ _⟩)
  have h2 : HasDerivAt (fun s : ℝ => v + s • w) w 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).smul_const w).const_add v
  have h3 : HasDerivAt (fun s : ℝ => ((t, x, v + s • w) : ℝ × F × F)) (0, 0, w) 0 :=
    (hasDerivAt_const _ _).prodMk ((hasDerivAt_const _ _).prodMk h2)
  have h4 : HasDerivAt (centralL V ∘ fun s : ℝ => ((t, x, v + s • w) : ℝ × F × F))
      (fderiv ℝ (centralL V) (t, x, v) (0, 0, w)) 0 := by
    refine HasFDerivAt.comp_hasDerivAt (0 : ℝ) ?_ h3
    simpa using h1.hasFDerivAt
  have h5 : HasDerivAt (fun s : ℝ => ‖v + s • w‖ ^ 2 / 2 - V ‖x‖) (⟪v, w⟫_ℝ) 0 := by
    refine ((h2.norm_sq.div_const 2).sub_const _).congr_deriv ?_
    simp
  rw [dv_apply]; exact h4.unique h5

/-- The Euler-Lagrange equation of `centralL` is Newton's equation: a curve with
`q'' = -V'(|q|) q / |q|` at the time `t`, away from the centre, satisfies it. -/
theorem eulerLagrange_of_newton {V : ℝ → ℝ} (hV : DifferentiableOn ℝ V (Ioi 0)) {q : ℝ → F} {t : ℝ}
    (hq : DifferentiableAt ℝ q t) (hq0 : q t ≠ 0)
    (h : HasDerivAt (deriv q) (-(deriv V ‖q t‖ / ‖q t‖) • q t) t) : EulerLagrange (centralL V) q t := by
  have hdq : dq (centralL V) (t, q t, deriv q t) = innerSL ℝ (-(deriv V ‖q t‖ / ‖q t‖) • q t) := by
    ext w
    have h1 : DifferentiableAt ℝ (centralL V) (t, q t, deriv q t) :=
      (differentiableOn_centralL hV).differentiableAt
        ((isOpen_univ.prod (isOpen_compl_singleton.prod isOpen_univ)).mem_nhds
          ⟨mem_univ _, hq0, mem_univ _⟩)
    have h2 : HasDerivAt (fun s : ℝ => q t + s • w) w 0 := by
      simpa using ((hasDerivAt_id (0 : ℝ)).smul_const w).const_add (q t)
    have h3 : HasDerivAt (fun s : ℝ => ((t, q t + s • w, deriv q t) : ℝ × F × F)) (0, w, 0) 0 :=
      (hasDerivAt_const _ _).prodMk (h2.prodMk (hasDerivAt_const _ _))
    have h4 : HasDerivAt (centralL V ∘ fun s : ℝ => ((t, q t + s • w, deriv q t) : ℝ × F × F))
        (fderiv ℝ (centralL V) (t, q t, deriv q t) (0, w, 0)) 0 := by
      refine HasFDerivAt.comp_hasDerivAt (0 : ℝ) ?_ h3
      simpa using h1.hasFDerivAt
    have hn : 0 < ‖q t‖ := norm_pos_iff.2 hq0
    have h5 : HasDerivAt (fun s : ℝ => ‖q t + s • w‖) (⟪q t, w⟫_ℝ / ‖q t‖) 0 := by
      have e : (fun s : ℝ => ‖q t + s • w‖) = fun s => √(‖q t + s • w‖ ^ 2) := by
        funext s; rw [Real.sqrt_sq (norm_nonneg _)]
      rw [e]
      refine (h2.norm_sq.sqrt (by simpa using hq0)).congr_deriv ?_
      simp only [zero_smul, add_zero, Real.sqrt_sq hn.le]; field_simp
    have hVd : HasDerivAt V (deriv V ‖q t‖) ‖q t + (0 : ℝ) • w‖ := by
      simpa using (hV.differentiableAt (Ioi_mem_nhds hn)).hasDerivAt
    have h6 := (hVd.comp (0 : ℝ) h5).const_sub (‖deriv q t‖ ^ 2 / 2)
    rw [dq_apply, h4.unique h6]
    simp [inner_smul_left]; ring
  have hev : ∀ᶠ s in 𝓝 t, q s ≠ 0 := hq.continuousAt (isOpen_compl_singleton.mem_nhds hq0)
  rw [EulerLagrange, hdq]
  refine ((innerSL ℝ).hasFDerivAt.comp_hasDerivAt t h).congr_of_eventuallyEq ?_
  filter_upwards [hev] with s hs
  ext w; rw [dv_centralL hV hs]; rfl

/-- The rotation by the angle `s` with the infinitesimal generator `A` (Rodrigues' formula). -/
noncomputable def rot (A : F →L[ℝ] F) (s : ℝ) : F →L[ℝ] F :=
  ContinuousLinearMap.id ℝ F + Real.sin s • A + (1 - Real.cos s) • A.comp A

theorem norm_rot {A : F →L[ℝ] F} (hA : ∀ x y, ⟪A x, y⟫_ℝ = -⟪x, A y⟫_ℝ) (hA3 : ∀ x, A (A (A x)) = -A x)
    (s : ℝ) (x : F) : ‖rot A s x‖ = ‖x‖ := by
  rw [← sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _), ← real_inner_self_eq_norm_sq,
    ← real_inner_self_eq_norm_sq]
  have h0 : ∀ y, ⟪y, A y⟫_ℝ = 0 := fun y => by
    have := hA y y; rw [real_inner_comm] at this; linarith
  have h1 : ⟪x, A (A x)⟫_ℝ = -⟪A x, A x⟫_ℝ := by rw [hA x (A x)]; ring
  have h2 : ⟪A (A x), A (A x)⟫_ℝ = ⟪A x, A x⟫_ℝ := by
    rw [hA (A x) (A (A x)), hA3, inner_neg_right, neg_neg]
  have e : rot A s x = x + Real.sin s • A x + (1 - Real.cos s) • A (A x) := by simp [rot]
  rw [e]
  simp only [inner_add_left, inner_add_right, inner_smul_left, inner_smul_right, conj_trivial]
  rw [real_inner_comm x (A x), real_inner_comm x (A (A x)), real_inner_comm (A x) (A (A x)), h0, h0, h1,
    h2]
  linear_combination ⟪A x, A x⟫_ℝ * Real.sin_sq_add_cos_sq s

/-- Rotations are symmetries of the Lagrangian of a central potential, away from the centre. -/
theorem symmetry_rot (V : ℝ → ℝ) {A : F →L[ℝ] F} (hA : ∀ x y, ⟪A x, y⟫_ℝ = -⟪x, A y⟫_ℝ)
    (hA3 : ∀ x, A (A (A x)) = -A x) : Symmetry {0}ᶜ (centralL V) fun p : ℝ × F => rot A p.1 p.2 where
  contDiff := by
    have h1 : ContDiff ℝ 2 fun p : ℝ × F => Real.sin p.1 := Real.contDiff_sin.comp contDiff_fst
    have h2 : ContDiff ℝ 2 fun p : ℝ × F => 1 - Real.cos p.1 :=
      contDiff_const.sub (Real.contDiff_cos.comp contDiff_fst)
    exact ((contDiff_snd.add (h1.smul (A.contDiff.comp contDiff_snd))).add
      (h2.smul ((A.comp A).contDiff.comp contDiff_snd))).contDiffOn
  maps s x hx := by
    have hx : x ≠ 0 := hx
    change rot A s x ≠ 0
    rwa [← norm_ne_zero_iff, norm_rot hA hA3, norm_ne_zero_iff]
  zero x _ := by simp [rot]
  invariant s t x _ v := by
    have h1 : fderiv ℝ (fun y => rot A s y) x = rot A s := (rot A s).fderiv
    simp only [centralL, h1, norm_rot hA hA3]

theorem generator_rot (A : F →L[ℝ] F) (x : F) : generator (fun p : ℝ × F => rot A p.1 p.2) x = A x := by
  have h1 : HasDerivAt (fun s : ℝ => x + Real.sin s • A x + (1 - Real.cos s) • A (A x))
      (Real.cos 0 • A x + Real.sin 0 • A (A x)) 0 :=
    (((Real.hasDerivAt_sin 0).smul_const (A x)).const_add x).fun_add
      ((((Real.hasDerivAt_cos 0).const_sub 1).smul_const (A (A x))).congr_deriv (by simp))
  have h2 : (fun s : ℝ => rot A s x) = fun s => x + Real.sin s • A x + (1 - Real.cos s) • A (A x) := by
    funext s; simp [rot]
  rw [generator]; simp only [h2]; rw [h1.deriv]; simp

open Matrix in
/-- The map `x ↦ n × x` of space. -/
noncomputable def crossL (n : Fin 3 → ℝ) : EuclideanSpace ℝ (Fin 3) →L[ℝ] EuclideanSpace ℝ (Fin 3) :=
  LinearMap.toContinuousLinearMap ((WithLp.linearEquiv 2 ℝ (Fin 3 → ℝ)).symm.toLinearMap ∘ₗ
    crossProduct n ∘ₗ (WithLp.linearEquiv 2 ℝ (Fin 3 → ℝ)).toLinearMap)

open Matrix in
theorem crossL_apply (n : Fin 3 → ℝ) (x : EuclideanSpace ℝ (Fin 3)) :
    (crossL n x).ofLp = n ⨯₃ x.ofLp := rfl

open Matrix in
/-- Entry 5, **conservation of angular momentum from Noether's theorem**: for a particle in space in a
central potential `V(|q|)`, differentiable for `|q| > 0` (for instance Kepler's `V(ρ) = -k / ρ`, see
`angular_momentum_kepler`), the invariance under the rotations about all axes gives that `q × q'` is
constant along the solutions of the Euler-Lagrange equations that do not meet the centre. -/
theorem angular_momentum_central {V : ℝ → ℝ} (hV : DifferentiableOn ℝ V (Ioi 0)) {J : Set ℝ}
    (hJ : IsOpen J) (hJc : J.OrdConnected) {q : ℝ → EuclideanSpace ℝ (Fin 3)} (hq : ContDiffOn ℝ 2 q J)
    (hq0 : ∀ t ∈ J, q t ≠ 0) (hEL : ∀ t ∈ J, EulerLagrange (centralL V) q t) {t t' : ℝ} (ht : t ∈ J)
    (ht' : t' ∈ J) :
    (q t).ofLp ⨯₃ (deriv q t).ofLp = (q t').ofLp ⨯₃ (deriv q t').ofLp := by
  -- the component along a unit vector `n`
  have key : ∀ n : Fin 3 → ℝ, n 0 ^ 2 + n 1 ^ 2 + n 2 ^ 2 = 1 →
      n ⬝ᵥ ((q t).ofLp ⨯₃ (deriv q t).ofLp) = n ⬝ᵥ ((q t').ofLp ⨯₃ (deriv q t').ofLp) := fun n hn => by
    have hA : ∀ x y, ⟪crossL n x, y⟫_ℝ = -⟪x, crossL n y⟫_ℝ := fun x y => by
      simp only [PiLp.inner_apply, crossL_apply, cross_apply, Fin.sum_univ_three]
      simp; ring
    have hA3 : ∀ x, crossL n (crossL n (crossL n x)) = -crossL n x := fun x => by
      refine WithLp.ofLp_injective 2 ?_
      simp only [WithLp.ofLp_neg, crossL_apply, cross_apply]
      ext i
      fin_cases i <;> simp
      · linear_combination -(n 1 * x 2 - n 2 * x 1) * hn
      · linear_combination -(n 2 * x 0 - n 0 * x 2) * hn
      · linear_combination -(n 0 * x 1 - n 1 * x 0) * hn
    have h1 := noether isOpen_compl_singleton (differentiableOn_centralL hV) (symmetry_rot V hA hA3) hJ hJc
      hq hq0 hEL ht ht'
    have h2 : ∀ x v : EuclideanSpace ℝ (Fin 3), ⟪v, crossL n x⟫_ℝ = n ⬝ᵥ (x.ofLp ⨯₃ v.ofLp) :=
      fun x v => by
        simp only [PiLp.inner_apply, crossL_apply, cross_apply, Fin.sum_univ_three, vec3_dotProduct]
        simp; ring
    rw [generator_rot, generator_rot, dv_centralL hV (hq0 t ht), dv_centralL hV (hq0 t' ht'), h2, h2] at h1
    exact h1
  ext i
  have h1 := key (Pi.single i 1) (by fin_cases i <;> simp)
  simpa using h1

open Matrix in
/-- Entry 5, Kepler's problem: angular momentum is constant for the Lagrangian `|v|² / 2 + k / |q|`, which
is not defined at the centre. -/
theorem angular_momentum_kepler {k : ℝ} {J : Set ℝ} (hJ : IsOpen J) (hJc : J.OrdConnected)
    {q : ℝ → EuclideanSpace ℝ (Fin 3)} (hq : ContDiffOn ℝ 2 q J) (hq0 : ∀ t ∈ J, q t ≠ 0)
    (hEL : ∀ t ∈ J, EulerLagrange (fun p => ‖p.2.2‖ ^ 2 / 2 + k / ‖p.2.1‖) q t) {t t' : ℝ} (ht : t ∈ J)
    (ht' : t' ∈ J) :
    (q t).ofLp ⨯₃ (deriv q t).ofLp = (q t').ofLp ⨯₃ (deriv q t').ofLp := by
  have h1 : (fun p : ℝ × EuclideanSpace ℝ (Fin 3) × EuclideanSpace ℝ (Fin 3) =>
      ‖p.2.2‖ ^ 2 / 2 + k / ‖p.2.1‖) = centralL fun ρ => -(k / ρ) := by
    funext p; simp [centralL]
  rw [h1] at hEL
  refine angular_momentum_central (V := fun ρ => -(k / ρ)) (fun ρ hρ => ?_) hJ hJc hq hq0 hEL ht ht'
  exact ((differentiableAt_const k).div differentiableAt_id
    (ne_of_gt hρ)).neg.differentiableWithinAt

end Central

end Discipline.Lagrange
