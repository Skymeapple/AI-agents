import Discipline.PhysicsLagrange

/-! # Noether's theorem with transformations of time and gauge terms, and for fields -/

open Set Filter Topology Discipline.Lagrange

namespace Thousand.Noether

variable {E V : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [NormedAddCommGroup V] [NormedSpace ℝ V]

section Mechanics

/-- For a function `G(ε, t, x)`: the total time derivative `∂G/∂t + ∂G/∂x · v` of `G(ε, t, q(t))` along a curve with
`q(t) = x`, `q'(t) = v`. -/
noncomputable def totalDeriv (G : ℝ × ℝ × E → V) (ε t : ℝ) (x v : E) : V := fderiv ℝ G (ε, t, x) (0, 1, v)

/-- The infinitesimal generator `∂G/∂ε (0, t, x)`. -/
noncomputable def gen (G : ℝ × ℝ × E → V) (t : ℝ) (x : E) : V := deriv (fun ε => G (ε, t, x)) 0

/-- Mixed derivatives: along a curve `q` the derivative of `gen G (t, q t)` is the derivative in `ε` of the total derivative. -/
lemma gen_along {W : Set (ℝ × ℝ × E)} (hW : IsOpen W) {G : ℝ × ℝ × E → V} (hG : ContDiffOn ℝ 2 G W) {q : ℝ → E} {t : ℝ} {v : E}
    (hq : HasDerivAt q v t) (hmem : (0, t, q t) ∈ W) :
    HasDerivAt (fun ε => G (ε, t, q t)) (gen G t (q t)) 0 ∧
    ∃ D : V, HasDerivAt (fun ε => totalDeriv G ε t (q t) v) D 0 ∧ HasDerivAt (fun s => gen G s (q s)) D t := by
  have hd : ∀ p ∈ W, DifferentiableAt ℝ G p := fun p hp =>
    (hG.differentiableOn (by norm_num)).differentiableAt (hW.mem_nhds hp)
  have hd' : DifferentiableAt ℝ (fderiv ℝ G) (0, t, q t) :=
    ((hG.fderiv_of_isOpen (m := 1) hW (by norm_num)).differentiableOn one_ne_zero).differentiableAt (hW.mem_nhds hmem)
  have hε : ∀ s x, (0, s, x) ∈ W → HasDerivAt (fun ε : ℝ => G (ε, s, x)) (fderiv ℝ G (0, s, x) (1, 0, 0)) 0 := fun s x h =>
    (hd _ h).hasFDerivAt.comp_hasDerivAt (0 : ℝ) ((hasDerivAt_id (0 : ℝ)).prodMk (hasDerivAt_const (0 : ℝ) (s, x)))
  have hcurve : HasDerivAt (fun s => ((0 : ℝ), s, q s)) ((0 : ℝ), (1 : ℝ), v) t :=
    (hasDerivAt_const t (0 : ℝ)).prodMk ((hasDerivAt_id t).prodMk hq)
  have hev : ∀ᶠ s in 𝓝 t, gen G s (q s) = fderiv ℝ G (0, s, q s) (1, 0, 0) := by
    filter_upwards [hcurve.continuousAt (hW.mem_nhds hmem)] with s hs using (hε s _ hs).deriv
  have hsymm : fderiv ℝ (fderiv ℝ G) (0, t, q t) (0, 1, v) (1, 0, 0) =
      fderiv ℝ (fderiv ℝ G) (0, t, q t) (1, 0, 0) (0, 1, v) :=
    ((hG.contDiffAt (hW.mem_nhds hmem)).isSymmSndFDerivAt (by simp)) _ _
  refine ⟨(hε _ _ hmem).differentiableAt.hasDerivAt, fderiv ℝ (fderiv ℝ G) (0, t, q t) (1, 0, 0) (0, 1, v), ?_, ?_⟩
  · have h2 : HasDerivAt (fun ε : ℝ => fderiv ℝ G (ε, t, q t)) (fderiv ℝ (fderiv ℝ G) (0, t, q t) (1, 0, 0)) 0 :=
      hd'.hasFDerivAt.comp_hasDerivAt (0 : ℝ) ((hasDerivAt_id (0 : ℝ)).prodMk (hasDerivAt_const (0 : ℝ) (t, q t)))
    have h3 := h2.clm_apply (hasDerivAt_const (0 : ℝ) ((0, 1, v) : ℝ × ℝ × E))
    rw [map_zero, add_zero] at h3
    exact h3
  · have h2 : HasDerivAt (fun s => fderiv ℝ G (0, s, q s)) (fderiv ℝ (fderiv ℝ G) (0, t, q t) (0, 1, v)) t :=
      hd'.hasFDerivAt.comp_hasDerivAt t hcurve
    have h3 := h2.clm_apply (hasDerivAt_const t ((1, 0, 0) : ℝ × ℝ × E))
    rw [map_zero, add_zero, hsymm] at h3
    exact h3.congr_of_eventuallyEq hev

/-- The total derivative at `ε = 0` of a family that starts with a linear map. -/
lemma totalDeriv_zero {W : Set (ℝ × ℝ × E)} (hW : IsOpen W) {t : ℝ} {x v : E} (hmem : (0, t, x) ∈ W) {U : Set (ℝ × E)}
    (hU : IsOpen U) (hx : (t, x) ∈ U) {G : ℝ × ℝ × E → V} {g : ℝ × E →L[ℝ] V} (hG : ContDiffOn ℝ 2 G W)
    (h : ∀ s x, (s, x) ∈ U → G (0, s, x) = g (s, x)) : totalDeriv G 0 t x v = g (1, v) := by
  have h1 : HasFDerivAt G (fderiv ℝ G (0, t, x)) (0, t, x) :=
    ((hG.differentiableOn (by norm_num)).differentiableAt (hW.mem_nhds hmem)).hasFDerivAt
  have h2 := h1.comp (t, x) (hasFDerivAt_prodMk_right (𝕜 := ℝ) (0 : ℝ) (t, x))
  have h3 : (G ∘ fun p : ℝ × E => ((0 : ℝ), p)) =ᶠ[𝓝 (t, x)] g := by
    filter_upwards [hU.mem_nhds hx] with p hp using h p.1 p.2 hp
  have h4 := (h2.congr_of_eventuallyEq h3.symm).unique g.hasFDerivAt
  have h5 := congrArg (fun A : ℝ × E →L[ℝ] V => A (1, v)) h4
  simpa [totalDeriv] using h5

/-- A one-parameter family of transformations `(t, x) ↦ (T(ε, t, x), Q(ε, t, x))` of time and configuration on the open set `U` of
the extended configuration space `ℝ × E`, of class `C²` for `ε` near `0` and equal to the identity for `ε = 0`, is a
**symmetry up to the total derivative** of `F(ε, t, x)` of the Lagrangian `L` if the transformed Lagrangian, with the velocity
`dQ/dT = (dQ/dt) / (dT/dt)` and the time element `dT = (dT/dt) dt`, is `L + dF/dt`:
`L(T, Q, (dQ/dt) / (dT/dt)) dT/dt = L(t, x, v) + dF/dt`, for all `(t, x) ∈ U` and all velocities `v`, for `ε` near `0`. -/
structure IsSymmetry (U : Set (ℝ × E)) (L : ℝ × E × E → ℝ) (T : ℝ × ℝ × E → ℝ) (Q : ℝ × ℝ × E → E) (F : ℝ × ℝ × E → ℝ) : Prop where
  smooth : ∃ W : Set (ℝ × ℝ × E), IsOpen W ∧ (∀ p ∈ U, ((0 : ℝ), p) ∈ W) ∧ ContDiffOn ℝ 2 T W ∧ ContDiffOn ℝ 2 Q W ∧
    ContDiffOn ℝ 2 F W
  time_zero : ∀ t x, (t, x) ∈ U → T (0, t, x) = t
  space_zero : ∀ t x, (t, x) ∈ U → Q (0, t, x) = x
  invariant : ∀ t x, (t, x) ∈ U → ∀ v, ∀ᶠ ε in 𝓝 (0 : ℝ),
    L (T (ε, t, x), Q (ε, t, x), (totalDeriv T ε t x v)⁻¹ • totalDeriv Q ε t x v) * totalDeriv T ε t x v =
      L (t, x, v) + totalDeriv F ε t x v

/-- Q578555, **Noether's theorem** (mechanics, general form): let the Lagrangian `L(t, x, v)` be differentiable for `(t, x)` in the open
set `U`, and let the transformations `(t, x) ↦ (T(ε, t, x), Q(ε, t, x))` of time and configuration be a symmetry of `L` up to the
total time derivative of `F(ε, t, x)`. Let `τ`, `ξ`, `f` be the derivatives of `T`, `Q`, `F` with respect to `ε` at `ε = 0`. Then along every
`C²` solution `q` of the Euler-Lagrange equations on an open interval `J` with graph in `U` the quantity
`p · ξ - (p · q' - L) τ - f`, with the momentum `p = ∂L/∂v`, is constant. -/
theorem noether {U : Set (ℝ × E)} (hU : IsOpen U) {L : ℝ × E × E → ℝ}
    (hL : DifferentiableOn ℝ L {p | (p.1, p.2.1) ∈ U}) {T : ℝ × ℝ × E → ℝ} {Q : ℝ × ℝ × E → E} {F : ℝ × ℝ × E → ℝ}
    (hS : IsSymmetry U L T Q F) {J : Set ℝ} (hJ : IsOpen J) (hJc : J.OrdConnected) {q : ℝ → E} (hq : ContDiffOn ℝ 2 q J)
    (hqU : ∀ t ∈ J, (t, q t) ∈ U) (hEL : ∀ t ∈ J, EulerLagrange L q t) {t t' : ℝ} (ht : t ∈ J) (ht' : t' ∈ J) :
    let N := fun t => dv L (t, q t, deriv q t) (gen Q t (q t)) -
      (dv L (t, q t, deriv q t) (deriv q t) - L (t, q t, deriv q t)) * gen T t (q t) - gen F t (q t)
    N t = N t' := by
  intro N
  refine const_on hJ hJc (fun t ht => ?_) ht ht'
  obtain ⟨W, hW, hUW, hT, hQ, hF⟩ := hS.smooth
  have hO : IsOpen {p : ℝ × E × E | (p.1, p.2.1) ∈ U} :=
    hU.preimage (by fun_prop : Continuous fun p : ℝ × E × E => (p.1, p.2.1))
  have hqt : HasDerivAt q (deriv q t) t :=
    ((hq.differentiableOn (by norm_num)).differentiableAt (hJ.mem_nhds ht)).hasDerivAt
  have hqt' : HasDerivAt (deriv q) (deriv (deriv q) t) t :=
    (((contDiffOn_succ_iff_deriv_of_isOpen (n := 1) hJ).1 hq).2.2.differentiableOn
      one_ne_zero).differentiableAt (hJ.mem_nhds ht) |>.hasDerivAt
  have hmem := hUW _ (hqU t ht)
  have hEt := hEL t ht
  rw [EulerLagrange] at hEt
  obtain ⟨hT0, T', hT1, hT2⟩ := gen_along hW hT hqt hmem
  obtain ⟨hQ0, Q', hQ1, hQ2⟩ := gen_along hW hQ hqt hmem
  obtain ⟨-, F', hF1, hF2⟩ := gen_along hW hF hqt hmem
  -- the total derivatives at `ε = 0`
  have hTz : totalDeriv T 0 t (q t) (deriv q t) = 1 :=
    totalDeriv_zero hW hmem hU (hqU t ht) (g := ContinuousLinearMap.fst ℝ ℝ E) hT fun s x h => hS.time_zero s x h
  have hQz : totalDeriv Q 0 t (q t) (deriv q t) = deriv q t :=
    totalDeriv_zero hW hmem hU (hqU t ht) (g := ContinuousLinearMap.snd ℝ ℝ E) hQ fun s x h => hS.space_zero s x h
  have hinv := hS.invariant t (q t) (hqU t ht) (deriv q t)
  have hT00 := hS.time_zero t (q t) (hqU t ht)
  have hQ00 := hS.space_zero t (q t) (hqU t ht)
  set x := q t with hx
  set v := deriv q t with hv
  set τ := gen T t x
  set ξ := gen Q t x
  have hLd : HasFDerivAt L (fderiv ℝ L (t, x, v)) (t, x, v) :=
    (hL.differentiableAt (hO.mem_nhds (hqU t ht))).hasFDerivAt
  -- the derivative of the symmetry relation at `ε = 0`
  have hvel : HasDerivAt (fun ε => (totalDeriv T ε t x v)⁻¹ • totalDeriv Q ε t x v) (Q' - T' • v) 0 := by
    have h1 := (hT1.inv (by rw [hTz]; exact one_ne_zero)).fun_smul hQ1
    refine h1.congr_deriv ?_
    simp only [hTz, hQz, Pi.inv_apply]; simp [sub_eq_add_neg]
  have hpt : HasDerivAt (fun ε => (T (ε, t, x), Q (ε, t, x), (totalDeriv T ε t x v)⁻¹ • totalDeriv Q ε t x v))
      (τ, ξ, Q' - T' • v) 0 := hT0.prodMk (hQ0.prodMk hvel)
  have hp0 : (T (0, t, x), Q (0, t, x), (totalDeriv T 0 t x v)⁻¹ • totalDeriv Q 0 t x v) = (t, x, v) := by
    rw [hT00, hQ00, hTz, hQz, inv_one, one_smul]
  have h1 := (HasFDerivAt.comp_hasDerivAt (f := fun ε : ℝ => (T (ε, t, x), Q (ε, t, x),
    (totalDeriv T ε t x v)⁻¹ • totalDeriv Q ε t x v)) (0 : ℝ) (by rw [hp0]; exact hLd) hpt).mul hT1
  have h2 : HasDerivAt (fun ε => L (t, x, v) + totalDeriv F ε t x v) F' 0 := hF1.const_add _
  have h3 := (h1.congr_of_eventuallyEq (hinv.mono fun ε h => h.symm)).unique h2
  simp only [Function.comp_apply, hT00, hQ00, hTz, hQz, inv_one, one_smul, mul_one] at h3
  -- the derivative of the conserved quantity
  have hcurve : HasDerivAt (fun s => (s, q s, deriv q s)) ((1 : ℝ), v, deriv (deriv q) t) t :=
    (hasDerivAt_id t).prodMk (hqt.prodMk hqt')
  have hLt : HasDerivAt (fun s => L (s, q s, deriv q s)) (fderiv ℝ L (t, x, v) (1, v, deriv (deriv q) t)) t :=
    hLd.comp_hasDerivAt t hcurve
  have h4 := ((hEt.clm_apply hQ2).sub (((hEt.clm_apply hqt').sub hLt).mul hT2)).sub hF2
  refine h4.congr_deriv ?_
  change dq L (t, x, v) ξ + dv L (t, x, v) Q' - ((dq L (t, x, v) v + dv L (t, x, v) (deriv (deriv q) t) -
    fderiv ℝ L (t, x, v) (1, v, deriv (deriv q) t)) * τ + (dv L (t, x, v) v - L (t, x, v)) * T') - F' = 0
  have e : ∀ a (b c : E), fderiv ℝ L (t, x, v) (a, b, c) = a * fderiv ℝ L (t, x, v) (1, 0, 0) + dq L (t, x, v) b + dv L (t, x, v) c :=
    fun a b c => by
      rw [dq_apply, dv_apply, ← smul_eq_mul, ← map_smul, ← map_add, ← map_add]; simp
  rw [e] at h3
  rw [e, ← h3, map_sub, map_smul, smul_eq_mul]
  ring

/-- Conservation of energy is the case `T = t + ε`, `Q = x`, `F = 0` for a Lagrangian independent of time. -/
theorem isSymmetry_time {U : Set E} {L : ℝ × E × E → ℝ} (h : ∀ t t', ∀ x ∈ U, ∀ v, L (t, x, v) = L (t', x, v)) :
    IsSymmetry (univ ×ˢ U) L (fun p => p.2.1 + p.1) (fun p => p.2.2) (fun _ => 0) where
  smooth := ⟨univ, isOpen_univ, fun _ _ => mem_univ _, by fun_prop, by fun_prop, by fun_prop⟩
  time_zero := fun t x _ => by simp
  space_zero := fun t x _ => rfl
  invariant := fun t x hx v => .of_forall fun ε => by
    have h1 : totalDeriv (fun p : ℝ × ℝ × E => p.2.1 + p.1) ε t x v = 1 := by
      have : HasFDerivAt (fun p : ℝ × ℝ × E => p.2.1 + p.1) ((ContinuousLinearMap.fst ℝ ℝ E).comp (ContinuousLinearMap.snd ℝ ℝ (ℝ × E)) +
        ContinuousLinearMap.fst ℝ ℝ (ℝ × E)) (ε, t, x) := (hasFDerivAt_snd.fst).add hasFDerivAt_fst
      rw [totalDeriv, this.fderiv]; simp
    have h2 : totalDeriv (fun p : ℝ × ℝ × E => p.2.2) ε t x v = v := by
      have : HasFDerivAt (fun p : ℝ × ℝ × E => p.2.2) ((ContinuousLinearMap.snd ℝ ℝ E).comp (ContinuousLinearMap.snd ℝ ℝ (ℝ × E)))
        (ε, t, x) := hasFDerivAt_snd.snd
      rw [totalDeriv, this.fderiv]; simp
    have h3 : totalDeriv (fun _ : ℝ × ℝ × E => (0 : ℝ)) ε t x v = 0 := by simp [totalDeriv]
    rw [h1, h2, h3, inv_one, one_smul, mul_one, add_zero]
    exact h _ _ x hx.2 v

/-- A symmetry that needs the gauge term: the Galilei boosts `x ↦ x + ε t` of the free particle `L = m v² / 2` are a symmetry up to
the total derivative of `m (ε x + ε² t / 2)`. The conserved quantity of `noether` is `m v t - m x`. -/
theorem isSymmetry_boost (m : ℝ) :
    IsSymmetry (univ : Set (ℝ × ℝ)) (fun p => m * p.2.2 ^ 2 / 2) (fun p => p.2.1) (fun p => p.2.2 + p.1 * p.2.1)
      (fun p => m * (p.1 * p.2.2 + p.1 ^ 2 * p.2.1 / 2)) where
  smooth := ⟨univ, isOpen_univ, fun _ _ => mem_univ _, by fun_prop, by fun_prop, by fun_prop⟩
  time_zero := fun t x _ => rfl
  space_zero := fun t x _ => by simp
  invariant := fun t x hx v => .of_forall fun ε => by
    have hl : HasDerivAt (fun s : ℝ => ((ε, t + s, x + s * v) : ℝ × ℝ × ℝ)) (0, 1, v) 0 := by
      refine (hasDerivAt_const _ _).prodMk (HasDerivAt.prodMk ?_ ?_)
      · simpa using (hasDerivAt_id (0 : ℝ)).const_add t
      · simpa using ((hasDerivAt_id (0 : ℝ)).mul_const v).const_add x
    have key : ∀ {G : ℝ × ℝ × ℝ → ℝ} {d : ℝ}, Differentiable ℝ G → HasDerivAt (fun s => G (ε, t + s, x + s * v)) d 0 →
        totalDeriv G ε t x v = d := fun {G d} hG h => by
      have h1 : HasFDerivAt G (fderiv ℝ G (ε, t, x)) (ε, t + 0, x + 0 * v) := by simpa using (hG (ε, t, x)).hasFDerivAt
      exact (h1.comp_hasDerivAt (0 : ℝ) hl).unique h
    have a1 : HasDerivAt (fun s : ℝ => t + s) 1 0 := by simpa using (hasDerivAt_id (0 : ℝ)).const_add t
    have a2 : HasDerivAt (fun s : ℝ => x + s * v) v 0 := by simpa using ((hasDerivAt_id (0 : ℝ)).mul_const v).const_add x
    rw [key (d := 1) (by fun_prop) a1, key (d := v + ε * 1) (by fun_prop) (a2.add (a1.const_mul ε)),
      key (d := m * (ε * v + ε ^ 2 * 1 / 2)) (by fun_prop) (((a2.const_mul ε).add ((a1.const_mul (ε ^ 2)).div_const 2)).const_mul m)]
    simp only [inv_one, one_smul]; ring

end Mechanics

section Fields

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The partial derivatives `∂_μ φ (x)` of a field. -/
noncomputable def grad (φ : (ι → ℝ) → V) (x : ι → ℝ) (μ : ι) : V := fderiv ℝ φ x (Pi.single μ 1)

/-- The value `(x, φ x, ∂φ x)` at which the Lagrangian density is evaluated. -/
noncomputable def jet (φ : (ι → ℝ) → E) (x : ι → ℝ) : (ι → ℝ) × E × (ι → E) := (x, φ x, grad φ x)

/-- The derivative `∂L/∂φ` of a Lagrangian density `L(x, φ, ∂φ)`. -/
noncomputable def dfield (L : (ι → ℝ) × E × (ι → E) → ℝ) (z : (ι → ℝ) × E × (ι → E)) : E →L[ℝ] ℝ :=
  (fderiv ℝ L z).comp ((ContinuousLinearMap.inr ℝ (ι → ℝ) (E × (ι → E))).comp (ContinuousLinearMap.inl ℝ E (ι → E)))

/-- The derivative `∂L/∂(∂_μ φ)`. -/
noncomputable def dgrad (L : (ι → ℝ) × E × (ι → E) → ℝ) (μ : ι) (z : (ι → ℝ) × E × (ι → E)) : E →L[ℝ] ℝ :=
  (fderiv ℝ L z).comp ((ContinuousLinearMap.inr ℝ (ι → ℝ) (E × (ι → E))).comp
    ((ContinuousLinearMap.inr ℝ E (ι → E)).comp (ContinuousLinearMap.single ℝ (fun _ : ι => E) μ)))

/-- The Euler-Lagrange equation `∑ ∂_μ (∂L/∂(∂_μ φ)) = ∂L/∂φ` of the field `φ` at `x`. -/
def FieldEquation (L : (ι → ℝ) × E × (ι → E) → ℝ) (φ : (ι → ℝ) → E) (x : ι → ℝ) : Prop :=
  (∀ μ, DifferentiableAt ℝ (fun x => dgrad L μ (jet φ x)) x) ∧
    ∑ μ, grad (fun x => dgrad L μ (jet φ x)) x μ = dfield L (jet φ x)

/-- Q578555, **Noether's theorem** for fields: let `φ` solve the Euler-Lagrange equations of the Lagrangian density `L(x, φ, ∂φ)` on the open
set `Ω` of `ℝ^ι`, and let `Φ(ε, x)` be a `C²` family of fields with `Φ(0, ·) = φ` and with the variation `η = ∂Φ/∂ε` at `ε = 0`, under which the
Lagrangian density changes in first order by a divergence: `d/dε L(x, Φ_ε, ∂Φ_ε) = ∑ ∂_μ f^μ` at `ε = 0`. Then the current
`j^μ = ∂L/∂(∂_μ φ) · η - f^μ` is conserved: `∑ ∂_μ j^μ = 0` in `Ω`. The divergence condition is required for the given `φ` only, which is
weaker than a symmetry of `L`; on a solution it always holds with `f^μ = ∂L/∂(∂_μ φ) · η`, which gives the current `0`. The theorem has
content if `f` is known from a symmetry of `L`, as in `energy_momentum`. -/
theorem noether_field {Ω : Set (ι → ℝ)} (hΩ : IsOpen Ω) {L : (ι → ℝ) × E × (ι → E) → ℝ} (hL : Differentiable ℝ L)
    {φ : (ι → ℝ) → E} (hφ : ∀ x ∈ Ω, FieldEquation L φ x) {W : Set (ℝ × (ι → ℝ))} (hW : IsOpen W) (hΩW : ∀ x ∈ Ω, ((0 : ℝ), x) ∈ W)
    {Φ : ℝ × (ι → ℝ) → E} (hΦ : ContDiffOn ℝ 2 Φ W) (hΦ0 : ∀ x ∈ Ω, Φ (0, x) = φ x) {f : ι → (ι → ℝ) → ℝ}
    (hf : ∀ μ, DifferentiableOn ℝ (f μ) Ω)
    (hsymm : ∀ x ∈ Ω, deriv (fun ε => L (jet (fun y => Φ (ε, y)) x)) 0 = ∑ μ, grad (f μ) x μ) {x : ι → ℝ} (hx : x ∈ Ω) :
    ∑ μ, grad (fun x => dgrad L μ (jet φ x) (deriv (fun ε => Φ (ε, x)) 0) - f μ x) x μ = 0 := by
  have hm := hΩW x hx
  have hd : ∀ p ∈ W, DifferentiableAt ℝ Φ p := fun p hp =>
    (hΦ.differentiableOn (by norm_num)).differentiableAt (hW.mem_nhds hp)
  have hd' : DifferentiableAt ℝ (fderiv ℝ Φ) (0, x) :=
    ((hΦ.fderiv_of_isOpen (m := 1) hW (by norm_num)).differentiableOn one_ne_zero).differentiableAt (hW.mem_nhds hm)
  let η : (ι → ℝ) → E := fun x => deriv (fun ε => Φ (ε, x)) 0
  have hηx : ∀ y, (0, y) ∈ W → HasDerivAt (fun ε : ℝ => Φ (ε, y)) (fderiv ℝ Φ (0, y) (1, 0)) 0 := fun y hy =>
    (hd _ hy).hasFDerivAt.comp_hasDerivAt (0 : ℝ) ((hasDerivAt_id (0 : ℝ)).prodMk (hasDerivAt_const (0 : ℝ) y))
  have hηev : η =ᶠ[𝓝 x] fun y => fderiv ℝ Φ (0, y) (1, 0) := by
    filter_upwards [(Continuous.prodMk_right (0 : ℝ)).continuousAt (hW.mem_nhds hm)] with y hy using (hηx y hy).deriv
  -- the derivative of `η`
  have hηd : HasFDerivAt η ((ContinuousLinearMap.apply ℝ E ((1, 0) : ℝ × (ι → ℝ))).comp
      ((fderiv ℝ (fderiv ℝ Φ) (0, x)).comp (ContinuousLinearMap.inr ℝ ℝ (ι → ℝ)))) x := by
    have h1 := hd'.hasFDerivAt.comp x (hasFDerivAt_prodMk_right (𝕜 := ℝ) (0 : ℝ) x)
    exact ((ContinuousLinearMap.apply ℝ E ((1, 0) : ℝ × (ι → ℝ))).hasFDerivAt.comp x h1).congr_of_eventuallyEq hηev
  have hsym2 : ∀ w, fderiv ℝ (fderiv ℝ Φ) (0, x) (0, w) (1, 0) = fderiv ℝ (fderiv ℝ Φ) (0, x) (1, 0) (0, w) := fun w =>
    ((hΦ.contDiffAt (hW.mem_nhds hm)).isSymmSndFDerivAt (by simp)) _ _
  have hηg : ∀ μ, grad η x μ = fderiv ℝ (fderiv ℝ Φ) (0, x) (1, 0) (0, Pi.single μ 1) := fun μ => by
    rw [grad, hηd.fderiv, ← hsym2]; rfl
  -- the partial derivatives of the varied fields
  have hgr : ∀ᶠ ε in 𝓝 (0 : ℝ), ∀ μ, grad (fun y => Φ (ε, y)) x μ = fderiv ℝ Φ (ε, x) (0, Pi.single μ 1) := by
    filter_upwards [(Continuous.prodMk_left x).continuousAt (hW.mem_nhds hm)] with ε hε μ
    have h1 := (hd _ hε).hasFDerivAt.comp x (hasFDerivAt_prodMk_right (𝕜 := ℝ) ε x)
    have h2 : fderiv ℝ (fun y => Φ (ε, y)) x = _ := h1.fderiv
    rw [grad, h2]; rfl
  have hgr0 : HasDerivAt (fun ε => grad (fun y => Φ (ε, y)) x) (grad η x) 0 := by
    refine hasDerivAt_pi.2 fun μ => ?_
    have h2 : HasDerivAt (fun ε : ℝ => fderiv ℝ Φ (ε, x)) (fderiv ℝ (fderiv ℝ Φ) (0, x) (1, 0)) 0 :=
      hd'.hasFDerivAt.comp_hasDerivAt (0 : ℝ) ((hasDerivAt_id (0 : ℝ)).prodMk (hasDerivAt_const (0 : ℝ) x))
    have h3 := h2.clm_apply (hasDerivAt_const (0 : ℝ) ((0, Pi.single μ 1) : ℝ × (ι → ℝ)))
    rw [map_zero, add_zero, ← hηg] at h3
    exact h3.congr_of_eventuallyEq (hgr.mono fun ε h => h μ)
  have hjet0 : jet (fun y => Φ (0, y)) x = jet φ x := by
    have h1 : (fun y => Φ (0, y)) =ᶠ[𝓝 x] φ := by filter_upwards [hΩ.mem_nhds hx] with y hy using hΦ0 y hy
    have h2 : grad (fun y => Φ (0, y)) x = grad φ x := funext fun μ => by rw [grad, h1.fderiv_eq]; rfl
    rw [jet, jet, h2, hΦ0 x hx]
  have hvar : deriv (fun ε => L (jet (fun y => Φ (ε, y)) x)) 0 = fderiv ℝ L (jet φ x) (0, η x, grad η x) := by
    have h1 : HasDerivAt (fun ε => jet (fun y => Φ (ε, y)) x) ((0 : ι → ℝ), η x, grad η x) 0 :=
      (hasDerivAt_const _ _).prodMk ((hηx x hm).differentiableAt.hasDerivAt.prodMk hgr0)
    have h2 := (hL (jet (fun y => Φ (0, y)) x)).hasFDerivAt.comp_hasDerivAt (0 : ℝ) h1
    rw [hjet0] at h2
    exact h2.deriv
  have hsplit : fderiv ℝ L (jet φ x) (0, η x, grad η x) = dfield L (jet φ x) (η x) + ∑ μ, dgrad L μ (jet φ x) (grad η x μ) := by
    have h1 : ((0 : ι → ℝ), η x, grad η x) = (0, η x, 0) + ∑ μ, ((0 : ι → ℝ), (0 : E), Pi.single μ (grad η x μ)) := by
      refine Prod.ext ?_ (Prod.ext ?_ ?_)
      · simp [Prod.fst_sum]
      · simp [Prod.fst_sum, Prod.snd_sum]
      · simp only [Prod.snd_add, Prod.snd_sum, zero_add]; exact (Finset.univ_sum_single _).symm
    rw [h1, map_add, map_sum]; simp [dfield, dgrad]
  obtain ⟨hp, hel⟩ := hφ x hx
  have hj : ∀ μ, grad (fun x => dgrad L μ (jet φ x) (η x) - f μ x) x μ =
      grad (fun x => dgrad L μ (jet φ x)) x μ (η x) + dgrad L μ (jet φ x) (grad η x μ) - grad (f μ) x μ := fun μ => by
    have h1 := ((hp μ).hasFDerivAt.clm_apply hηd).fun_sub (((hf μ).differentiableAt (hΩ.mem_nhds hx)).hasFDerivAt)
    have h2 : grad η x μ = fderiv ℝ η x (Pi.single μ 1) := rfl
    rw [grad, HasFDerivAt.fderiv h1, h2, hηd.fderiv]
    simp [grad, add_comm]
  change ∑ μ, grad (fun x => dgrad L μ (jet φ x) (η x) - f μ x) x μ = 0
  simp only [hj]
  rw [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← hsymm x hx, hvar, hsplit, ← hel, _root_.sum_apply]
  ring

/-- Q578555, an instance of `noether_field`: if the Lagrangian density does not depend explicitly on `x`, then along `C²` solutions the
canonical energy-momentum tensor `∂L/∂(∂_μ φ) · ∂_ν φ - δ_μν L` is conserved (symmetry under translations of space-time). -/
theorem energy_momentum {ι E : Type*} [Fintype ι] [DecidableEq ι] [NormedAddCommGroup E] [NormedSpace ℝ E]
    {Ω : Set (ι → ℝ)} (hΩ : IsOpen Ω) {L : E × (ι → E) → ℝ} (hL : Differentiable ℝ L)
    {φ : (ι → ℝ) → E} (hφ2 : ContDiffOn ℝ 2 φ Ω) (hφ : ∀ x ∈ Ω, FieldEquation (fun z => L z.2) φ x)
    (ν : ι) {x : ι → ℝ} (hx : x ∈ Ω) :
    ∑ μ, grad (fun x => dgrad (fun z => L z.2) μ (jet φ x) (grad φ x ν) - if μ = ν then L (φ x, grad φ x) else 0) x μ = 0 := by
  have hc : Continuous fun p : ℝ × (ι → ℝ) => p.2 + p.1 • (Pi.single ν 1 : ι → ℝ) := by fun_prop
  have hdφ : ∀ y ∈ Ω, DifferentiableAt ℝ φ y := fun y hy =>
    (hφ2.differentiableOn (by norm_num)).differentiableAt (hΩ.mem_nhds hy)
  have hdL : ∀ y ∈ Ω, DifferentiableAt ℝ (fun x => L (φ x, grad φ x)) y := fun y hy => by
    have h1 : DifferentiableAt ℝ (fderiv ℝ φ) y :=
      ((hφ2.fderiv_of_isOpen (m := 1) hΩ (by norm_num)).differentiableOn one_ne_zero).differentiableAt (hΩ.mem_nhds hy)
    have h2 : DifferentiableAt ℝ (grad φ) y := differentiableAt_pi.2 fun μ => h1.clm_apply (differentiableAt_const _)
    exact (hL _).comp y ((hdφ y hy).prodMk h2)
  have hline : ∀ y : ι → ℝ, HasDerivAt (fun ε : ℝ => y + ε • (Pi.single ν 1 : ι → ℝ)) (Pi.single ν 1) 0 := fun y => by
    simpa using ((hasDerivAt_id (0 : ℝ)).smul_const (Pi.single ν 1 : ι → ℝ)).const_add y
  have hη : ∀ y ∈ Ω, deriv (fun ε : ℝ => φ (y + ε • (Pi.single ν 1 : ι → ℝ))) 0 = grad φ y ν := fun y hy => by
    have h := HasFDerivAt.comp_hasDerivAt (f := fun ε : ℝ => y + ε • (Pi.single ν 1 : ι → ℝ)) (0 : ℝ)
      (by simpa using (hdφ y hy).hasFDerivAt) (hline y)
    exact h.deriv
  have key := noether_field (L := fun z => L z.2) (Φ := fun p => φ (p.2 + p.1 • (Pi.single ν 1 : ι → ℝ)))
    (f := fun μ x => if μ = ν then L (φ x, grad φ x) else 0) hΩ (hL.comp differentiable_snd) hφ (hΩ.preimage hc)
    (fun x hx => by simpa using hx)
    (hφ2.comp (by fun_prop) fun _ h => h) (fun x _ => by simp)
    (fun μ y hy => by
      by_cases h : μ = ν
      · simpa [h] using (hdL y hy).differentiableWithinAt
      · simp only [h, ite_false]; exact differentiableWithinAt_const _)
    (fun y hy => by
      have h1 : (fun ε : ℝ => L (jet (fun z => φ (z + ε • (Pi.single ν 1 : ι → ℝ))) y).2) =
          fun ε : ℝ => (fun x => L (φ x, grad φ x)) (y + ε • (Pi.single ν 1 : ι → ℝ)) := by
        funext ε
        have : grad (fun z => φ (z + ε • (Pi.single ν 1 : ι → ℝ))) y = grad φ (y + ε • (Pi.single ν 1 : ι → ℝ)) := by
          funext μ; rw [grad, fderiv_comp_add_right]; rfl
        simp only [jet, this]
      have h2 := HasFDerivAt.comp_hasDerivAt (f := fun ε : ℝ => y + ε • (Pi.single ν 1 : ι → ℝ)) (0 : ℝ)
        (by simpa using (hdL y hy).hasFDerivAt) (hline y)
      change deriv (fun ε : ℝ => L (jet (fun z => φ (z + ε • (Pi.single ν 1 : ι → ℝ))) y).2) 0 = _
      rw [h1]
      refine h2.deriv.trans ?_
      rw [Finset.sum_eq_single ν]
      · simp [grad]
      · intro μ _ h; simp [grad, h]
      · simp) hx
  refine Eq.trans ?_ key
  refine Finset.sum_congr rfl fun μ _ => ?_
  have : (fun x => dgrad (fun z : (ι → ℝ) × E × (ι → E) => L z.2) μ (jet φ x) (grad φ x ν) - if μ = ν then L (φ x, grad φ x) else 0) =ᶠ[𝓝 x]
      fun x => dgrad (fun z : (ι → ℝ) × E × (ι → E) => L z.2) μ (jet φ x) (deriv (fun ε : ℝ => φ (x + ε • (Pi.single ν 1 : ι → ℝ))) 0) -
        if μ = ν then L (φ x, grad φ x) else 0 := by
    filter_upwards [hΩ.mem_nhds hx] with y hy
    rw [hη y hy]
  exact congrArg (fun A : (ι → ℝ) →L[ℝ] ℝ => A (Pi.single μ 1)) this.fderiv_eq

end Fields

end Thousand.Noether
