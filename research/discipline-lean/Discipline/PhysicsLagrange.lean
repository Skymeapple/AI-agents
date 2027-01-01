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

/-- First variation of the action. -/
theorem hasDerivAt_action {L : ℝ × E × E → ℝ} (hL : ContDiff ℝ 1 L) {q η : ℝ → E}
    (hq : ContDiff ℝ 1 q) (hη : ContDiff ℝ 1 η) (a b : ℝ) :
    HasDerivAt (fun ε : ℝ => action L a b fun t => q t + ε • η t)
      (∫ t in a..b, (dq L (t, q t, deriv q t) (η t) + dv L (t, q t, deriv q t) (deriv η t))) 0 := by
  have hqd := hq.differentiable one_ne_zero
  have hηd := hη.differentiable one_ne_zero
  have hq' := hq.continuous_deriv le_rfl
  have hη' := hη.continuous_deriv le_rfl
  have hqc := hq.continuous
  have hηc := hη.continuous
  have hder : ∀ (ε t : ℝ), deriv (fun t => q t + ε • η t) t = deriv q t + ε • deriv η t := fun ε t =>
    ((hqd t).hasDerivAt.fun_add ((hηd t).hasDerivAt.fun_const_smul ε)).deriv
  have hmain := Fields.hasDerivAt_intervalIntegral
    (F := fun ε t => L (t, q t + ε • η t, deriv q t + ε • deriv η t))
    (F' := fun ε t => fderiv ℝ L (t, q t + ε • η t, deriv q t + ε • deriv η t) (0, η t, deriv η t))
    (hL.continuous.comp (by fun_prop))
    (((hL.continuous_fderiv one_ne_zero).comp (by fun_prop)).clm_apply (by fun_prop))
    (fun ε t => by
      have h1 : HasDerivAt (fun ε : ℝ => (t, q t + ε • η t, deriv q t + ε • deriv η t))
          ((0 : ℝ), η t, deriv η t) ε := by
        have h2 : ∀ x y : E, HasDerivAt (fun ε : ℝ => x + ε • y) y ε := fun x y => by
          simpa using ((hasDerivAt_id ε).smul_const y).const_add x
        exact (hasDerivAt_const ε t).prodMk ((h2 _ _).prodMk (h2 _ _))
      exact ((hL.differentiable one_ne_zero) _).hasFDerivAt.comp_hasDerivAt ε h1) a b 0
  have e : (fun ε : ℝ => action L a b fun t => q t + ε • η t) =
      fun ε => ∫ t in a..b, L (t, q t + ε • η t, deriv q t + ε • deriv η t) := by
    funext ε; simp only [action, hder]
  rw [e]
  refine hmain.congr_deriv (intervalIntegral.integral_congr fun t _ => ?_)
  simp only [zero_smul, add_zero, dq_apply, dv_apply, ← map_add]
  simp

/-- Entry 4, the Euler-Lagrange equation from the weakest form of extremality: it is enough that the
action has a local extremum at `ε = 0` along each variation `q + ε η`, with `η` smooth and vanishing at
the end points. -/
theorem euler_lagrange_of_variations {L : ℝ × E × E → ℝ} (hL : ContDiff ℝ 2 L) {q : ℝ → E}
    (hq : ContDiff ℝ 2 q) {a b : ℝ} (hab : a < b)
    (hext : ∀ η : ℝ → E, ContDiff ℝ ∞ η → η a = 0 → η b = 0 →
      IsLocalExtr (fun ε : ℝ => action L a b fun t => q t + ε • η t) 0) :
    ∀ t ∈ Icc a b, EulerLagrange L q t := by
  have hq' : ContDiff ℝ 1 (deriv q) := ((contDiff_succ_iff_deriv (n := 1)).1 hq).2.2
  have hjet : ContDiff ℝ 1 fun t => (t, q t, deriv q t) :=
    contDiff_id.prodMk ((hq.of_le (by norm_num)).prodMk hq')
  have hdL : ContDiff ℝ 1 (fderiv ℝ L) := hL.fderiv_right (by norm_num)
  have hP : ContDiff ℝ 1 fun t => dv L (t, q t, deriv q t) :=
    (hdL.comp hjet).clm_comp contDiff_const
  have hQ : Continuous fun t => dq L (t, q t, deriv q t) :=
    ((hdL.comp hjet).continuous).clm_comp continuous_const
  set P := fun t => dv L (t, q t, deriv q t) with hPd
  set Q := fun t => dq L (t, q t, deriv q t) with hQd
  have hPder : ∀ t, HasDerivAt P (deriv P t) t := fun t =>
    ((hP.differentiable one_ne_zero) t).hasDerivAt
  have hP' : Continuous (deriv P) := hP.continuous_deriv le_rfl
  -- the scalar equation in the direction `w`, inside the interval
  have hin : ∀ w : E, ∀ t ∈ Ioo a b, (Q t - deriv P t) w = 0 := by
    intro w
    have hcont : Continuous fun t => (Q t - deriv P t) w := (hQ.sub hP').clm_apply continuous_const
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
      have hvar := hasDerivAt_action (η := fun t => g t • w) (hL.of_le (by norm_num)) (hq.of_le (by norm_num))
        (hg1.smul contDiff_const : ContDiff ℝ 1 fun t => g t • w) a b
      have h0 := (hext (fun t => g t • w) (hg.smul contDiff_const) (by simp [hga])
        (by simp [hgb])).hasDerivAt_eq_zero hvar
      have hPw : ∀ t, HasDerivAt (fun t => P t w) (deriv P t w) t := fun t => by
        simpa using (hPder t).clm_apply (hasDerivAt_const t w)
      have hPw' : Continuous fun t => deriv P t w := hP'.clm_apply continuous_const
      have hparts := intervalIntegral.integral_mul_deriv_eq_deriv_mul (a := a) (b := b)
        (u := fun t => P t w) (v := g) (fun t _ => hPw t) (fun t _ => hgd t)
        (hPw'.intervalIntegrable a b) (hg'.intervalIntegrable a b)
      simp only [hga, hgb, mul_zero, sub_zero, zero_sub] at hparts
      rw [← intervalIntegral.integral_eq_integral_of_support_subset hsub]
      have hQw : Continuous fun t => Q t w := hQ.clm_apply continuous_const
      have hPwc : Continuous fun t => P t w := hP.continuous.clm_apply continuous_const
      have hgc := hg1.continuous
      have i1 : IntervalIntegrable (fun t => g t * Q t w) volume a b :=
        (hgc.mul hQw).intervalIntegrable a b
      have i2 : IntervalIntegrable (fun t => P t w * deriv g t) volume a b :=
        (hPwc.mul hg').intervalIntegrable a b
      have i3 : IntervalIntegrable (fun t => deriv P t w * g t) volume a b :=
        (hPw'.mul hgc).intervalIntegrable a b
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
      (hcont.locallyIntegrable.locallyIntegrableOn _) hzero
    have h1 : (fun t => (Q t - deriv P t) w) =ᵐ[volume.restrict (Ioo a b)] fun _ => 0 :=
      (ae_restrict_iff' measurableSet_Ioo).2 hae
    exact fun t ht => Measure.eqOn_open_of_ae_eq h1 isOpen_Ioo hcont.continuousOn continuousOn_const ht
  have hcl : ∀ t ∈ Icc a b, Q t - deriv P t = 0 := by
    have h1 : Ioo a b ⊆ {t | Q t - deriv P t = 0} := fun t ht =>
      ContinuousLinearMap.ext fun w => hin w t ht
    have h2 := closure_minimal h1 (isClosed_eq (hQ.sub hP') continuous_const)
    rwa [closure_Ioo hab.ne] at h2
  intro t ht
  have h1 := hPder t
  rw [← sub_eq_zero.1 (hcl t ht)] at h1
  exact h1

/-- Entry 4, **the Euler-Lagrange equation**: let `L(t, q, v)` be a `C²` Lagrangian and let the `C²` curve
`q` be an extremum (minimum or maximum) of the action on `[a, b]` among the `C²` curves with the same end
points. Then `d/dt (∂L/∂v) = ∂L/∂q` along `q`, for all times in `[a, b]`. -/
theorem euler_lagrange {L : ℝ × E × E → ℝ} (hL : ContDiff ℝ 2 L) {q : ℝ → E} (hq : ContDiff ℝ 2 q)
    {a b : ℝ} (hab : a < b)
    (hext : IsExtrOn (action L a b) {r | ContDiff ℝ 2 r ∧ r a = q a ∧ r b = q b} q) :
    ∀ t ∈ Icc a b, EulerLagrange L q t := by
  refine euler_lagrange_of_variations hL hq hab fun η hη ha hb => ?_
  have hmem : ∀ ε : ℝ, (fun t => q t + ε • η t) ∈ {r | ContDiff ℝ 2 r ∧ r a = q a ∧ r b = q b} :=
    fun ε => ⟨hq.add (contDiff_const.smul (hη.of_le (by norm_cast))), by simp [ha],
      by simp [hb]⟩
  have h0 : (fun t => q t + (0 : ℝ) • η t) = q := by simp
  rcases hext with h | h
  · left
    refine Filter.Eventually.of_forall fun ε => ?_
    have := h (hmem ε)
    simpa [h0] using this
  · right
    refine Filter.Eventually.of_forall fun ε => ?_
    have := h (hmem ε)
    simpa [h0] using this

/-- A function with zero derivative on an open interval is constant there. -/
theorem const_on {J : Set ℝ} (hJ : IsOpen J) (hc : J.OrdConnected) {f : ℝ → ℝ}
    (h : ∀ t ∈ J, HasDerivAt f 0 t) {t t' : ℝ} (ht : t ∈ J) (ht' : t' ∈ J) : f t = f t' :=
  hJ.is_const_of_deriv_eq_zero hc.isPreconnected
    (fun t ht => (h t ht).differentiableAt.differentiableWithinAt) (fun t ht => (h t ht).deriv) ht ht'

/-- A one-parameter symmetry of the Lagrangian `L`: a `C²` family of maps `φ_s = φ(s, ·)` of the
configuration space with `φ_0 = id` such that `L(t, φ_s(q), Dφ_s(q) v) = L(t, q, v)`. -/
structure Symmetry (L : ℝ × E × E → ℝ) (φ : ℝ × E → E) : Prop where
  contDiff : ContDiff ℝ 2 φ
  zero : ∀ x, φ (0, x) = x
  invariant : ∀ s t x v, L (t, φ (s, x), fderiv ℝ (fun y => φ (s, y)) x v) = L (t, x, v)

/-- The infinitesimal generator `ξ(x) = ∂/∂s φ_s(x)` at `s = 0`. -/
noncomputable def generator (φ : ℝ × E → E) (x : E) : E := deriv (fun s => φ (s, x)) 0

/-- Entry 5, **Noether's theorem** (mechanics): if `φ` is a one-parameter symmetry of the Lagrangian `L`
with generator `ξ`, then along every `C²` solution `q` of the Euler-Lagrange equations on an open
interval `J` the quantity `∂L/∂v (t, q, q') · ξ(q)` is constant. -/
theorem noether {L : ℝ × E × E → ℝ} (hL : Differentiable ℝ L) {φ : ℝ × E → E} (hφ : Symmetry L φ)
    {J : Set ℝ} (hJ : IsOpen J) (hJc : J.OrdConnected) {q : ℝ → E} (hq : ContDiff ℝ 2 q)
    (hEL : ∀ t ∈ J, EulerLagrange L q t) {t t' : ℝ} (ht : t ∈ J) (ht' : t' ∈ J) :
    dv L (t, q t, deriv q t) (generator φ (q t)) =
      dv L (t', q t', deriv q t') (generator φ (q t')) := by
  refine const_on hJ hJc (f := fun t => dv L (t, q t, deriv q t) (generator φ (q t)))
    (fun t ht => ?_) ht ht'
  have hφd : Differentiable ℝ φ := hφ.contDiff.differentiable (by norm_num)
  have hφ' : Differentiable ℝ (fderiv ℝ φ) :=
    (hφ.contDiff.fderiv_right (m := 1) (by norm_num)).differentiable one_ne_zero
  have hs : ∀ s x, HasDerivAt (fun s : ℝ => φ (s, x)) (fderiv ℝ φ (s, x) (1, 0)) s := fun s x =>
    (hφd (s, x)).hasFDerivAt.comp_hasDerivAt s ((hasDerivAt_id s).prodMk (hasDerivAt_const s x))
  have hgen : generator φ = fun x => fderiv ℝ φ (0, x) (1, 0) := funext fun x => (hs 0 x).deriv
  have hspace : ∀ s x v, fderiv ℝ (fun y => φ (s, y)) x v = fderiv ℝ φ (s, x) (0, v) := fun s x v => by
    have h1 : HasFDerivAt (fun y : E => ((s, y) : ℝ × E)) (ContinuousLinearMap.inr ℝ ℝ E) x :=
      hasFDerivAt_prodMk_right s x
    have h2 := (hφd (s, x)).hasFDerivAt.comp x h1
    change fderiv ℝ (φ ∘ fun y => (s, y)) x v = _
    rw [h2.fderiv]; simp
  set x := q t
  set v := deriv q t
  have hqt : HasDerivAt q v t := ((hq.differentiable (by norm_num)) t).hasDerivAt
  -- derivative of the invariance at `s = 0`
  have h1 : HasDerivAt (fun s : ℝ => fderiv ℝ φ (s, x) (0, v))
      (fderiv ℝ (fderiv ℝ φ) (0, x) (1, 0) (0, v)) 0 := by
    have h2 : HasDerivAt (fun s : ℝ => fderiv ℝ φ (s, x)) (fderiv ℝ (fderiv ℝ φ) (0, x) (1, 0)) 0 :=
      (hφ' (0, x)).hasFDerivAt.comp_hasDerivAt (0 : ℝ)
        ((hasDerivAt_id (0 : ℝ)).prodMk (hasDerivAt_const (0 : ℝ) x))
    simpa using h2.clm_apply (hasDerivAt_const (0 : ℝ) ((0, v) : ℝ × E))
  have hv0 : fderiv ℝ φ (0, x) (0, v) = v := by
    rw [← hspace, show (fun y => φ (0, y)) = id from funext hφ.zero, fderiv_id]; rfl
  have hinv : dq L (t, x, v) (generator φ x) +
      dv L (t, x, v) (fderiv ℝ (fderiv ℝ φ) (0, x) (1, 0) (0, v)) = 0 := by
    have hcurve : HasDerivAt (fun s : ℝ => (t, φ (s, x), fderiv ℝ φ (s, x) (0, v)))
        ((0 : ℝ), fderiv ℝ φ (0, x) (1, 0), fderiv ℝ (fderiv ℝ φ) (0, x) (1, 0) (0, v)) 0 :=
      (hasDerivAt_const _ _).prodMk ((hs 0 x).prodMk h1)
    have h3 := (hL (t, φ (0, x), fderiv ℝ φ (0, x) (0, v))).hasFDerivAt.comp_hasDerivAt (0 : ℝ) hcurve
    have h4 : (L ∘ fun s : ℝ => (t, φ (s, x), fderiv ℝ φ (s, x) (0, v))) = fun _ => L (t, x, v) :=
      funext fun s => by simp only [Function.comp, ← hspace]; exact hφ.invariant s t x v
    rw [h4, hφ.zero, hv0] at h3
    have h5 := h3.unique (hasDerivAt_const _ _)
    rw [hgen, dq_apply, dv_apply, ← map_add]
    simpa using h5
  -- derivative of the generator along the curve, and symmetry of the second derivative
  have h6 : HasDerivAt (fun t => generator φ (q t))
      (fderiv ℝ (fderiv ℝ φ) (0, x) (0, v) (1, 0)) t := by
    rw [hgen]
    have h7 : HasDerivAt (fun t => fderiv ℝ φ (0, q t)) (fderiv ℝ (fderiv ℝ φ) (0, x) (0, v)) t :=
      (hφ' (0, x)).hasFDerivAt.comp_hasDerivAt t ((hasDerivAt_const t (0 : ℝ)).prodMk hqt)
    simpa using h7.clm_apply (hasDerivAt_const t ((1, 0) : ℝ × E))
  have hsymm : fderiv ℝ (fderiv ℝ φ) (0, x) (0, v) (1, 0) = fderiv ℝ (fderiv ℝ φ) (0, x) (1, 0) (0, v) :=
    (hφ.contDiff.contDiffAt.isSymmSndFDerivAt (by simp)) _ _
  refine ((hEL t ht).clm_apply h6).congr_deriv ?_
  rw [hsymm]; exact hinv

/-- Entry 5, the case of time translations: if the Lagrangian does not depend on time, the energy
`∂L/∂v (q, q') · q' - L(q, q')` is constant along the solutions of the Euler-Lagrange equations. -/
theorem energy_conserved {L : ℝ × E × E → ℝ} (hL : Differentiable ℝ L)
    (htime : ∀ t t' x v, L (t, x, v) = L (t', x, v)) {J : Set ℝ} (hJ : IsOpen J) (hJc : J.OrdConnected)
    {q : ℝ → E} (hq : ContDiff ℝ 2 q) (hEL : ∀ t ∈ J, EulerLagrange L q t) {t t' : ℝ} (ht : t ∈ J)
    (ht' : t' ∈ J) :
    dv L (t, q t, deriv q t) (deriv q t) - L (t, q t, deriv q t) =
      dv L (t', q t', deriv q t') (deriv q t') - L (t', q t', deriv q t') := by
  refine const_on hJ hJc (f := fun t => dv L (t, q t, deriv q t) (deriv q t) - L (t, q t, deriv q t))
    (fun t ht => ?_) ht ht'
  have hqt : HasDerivAt q (deriv q t) t := ((hq.differentiable (by norm_num)) t).hasDerivAt
  have hqt' : HasDerivAt (deriv q) (deriv (deriv q) t) t :=
    (((contDiff_succ_iff_deriv (n := 1)).1 hq).2.2.differentiable one_ne_zero t).hasDerivAt
  have h0 : fderiv ℝ L (t, q t, deriv q t) (1, 0, 0) = 0 := by
    have h1 := (hL (t, q t, deriv q t)).hasFDerivAt.comp_hasDerivAt t
      ((hasDerivAt_id t).prodMk ((hasDerivAt_const t (q t)).prodMk (hasDerivAt_const t (deriv q t))))
    have h2 : (L ∘ fun s => (id s, q t, deriv q t)) = fun _ => L (t, q t, deriv q t) :=
      funext fun s => htime _ _ _ _
    rw [h2] at h1
    exact h1.unique (hasDerivAt_const _ _)
  have h1 := (hL (t, q t, deriv q t)).hasFDerivAt.comp_hasDerivAt t
    ((hasDerivAt_id t).prodMk (hqt.prodMk hqt'))
  refine (((hEL t ht).clm_apply hqt').fun_sub h1).congr_deriv ?_
  have h2 : ((1 : ℝ), deriv q t, deriv (deriv q) t) =
      (1, 0, 0) + ((0, deriv q t, 0) + (0, 0, deriv (deriv q) t)) := by simp
  rw [h2, map_add, map_add, h0, dq_apply, dv_apply]; ring

end Discipline.Lagrange
