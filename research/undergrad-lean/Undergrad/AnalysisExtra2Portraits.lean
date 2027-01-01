import Mathlib
import Undergrad.ODEPlane
import Undergrad.ODEInstability

/-!
# Types of phase portraits of planar linear systems and of hyperbolic equilibria (entry 80)

The types (node, focus, saddle, centre) are defined by the behaviour of the orbits of `x' = A x`, and then
characterized by the determinant and the trace of `A`. An equilibrium of a nonlinear field has the type of its
linearization.
-/

open Set Filter Topology Module

namespace Undergrad.ODE

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {A : E →L[ℝ] E}

/-- `γ` is a solution of `x' = A x` on the whole line. -/
def IsLinSol (A : E →L[ℝ] E) (γ : ℝ → E) : Prop := ∀ t, HasDerivAt γ (A (γ t)) t

/-- All orbits other than `0` go from infinity (along `l'`) to `0` (along `l`). -/
def Attracts (A : E →L[ℝ] E) (l l' : Filter ℝ) : Prop :=
  ∀ γ, IsLinSol A γ → γ 0 ≠ 0 → Tendsto γ l (𝓝 0) ∧ Tendsto (fun t => ‖γ t‖) l' atTop

/-- `γ` reaches `0` with a limit direction: `γ / ‖γ‖` has a limit. -/
def HasLimitDirection (γ : ℝ → E) (l : Filter ℝ) : Prop := ∃ v, Tendsto (fun t => ‖γ t‖⁻¹ • γ t) l (𝓝 v)

/-- `γ` goes again and again to both sides of every line through `0` (this is how "it turns around `0` infinitely
many times" is expressed here). -/
def Spirals (γ : ℝ → E) (l : Filter ℝ) : Prop :=
  ∀ ℓ : E →L[ℝ] ℝ, ℓ ≠ 0 → (∃ᶠ t in l, 0 < ℓ (γ t)) ∧ ∃ᶠ t in l, ℓ (γ t) < 0

/-- Entry 80. **Stable node**: every orbit other than `0` tends to `0` as `t → +∞`, tangentially to a line, and to
infinity as `t → -∞`. -/
def IsStableNode (A : E →L[ℝ] E) : Prop :=
  Attracts A atTop atBot ∧ ∀ γ, IsLinSol A γ → γ 0 ≠ 0 → HasLimitDirection γ atTop

/-- Entry 80. **Unstable node**: every orbit other than `0` tends to `0` as `t → -∞`, tangentially to a line, and
to infinity as `t → +∞`. -/
def IsUnstableNode (A : E →L[ℝ] E) : Prop :=
  Attracts A atBot atTop ∧ ∀ γ, IsLinSol A γ → γ 0 ≠ 0 → HasLimitDirection γ atBot

/-- Entry 80. **Stable focus**: every orbit other than `0` spirals towards `0` as `t → +∞`, and tends to infinity
as `t → -∞`. -/
def IsStableFocus (A : E →L[ℝ] E) : Prop :=
  Attracts A atTop atBot ∧ ∀ γ, IsLinSol A γ → γ 0 ≠ 0 → Spirals γ atTop

/-- Entry 80. **Unstable focus**: every orbit other than `0` spirals towards `0` as `t → -∞`, and tends to infinity
as `t → +∞`. -/
def IsUnstableFocus (A : E →L[ℝ] E) : Prop :=
  Attracts A atBot atTop ∧ ∀ γ, IsLinSol A γ → γ 0 ≠ 0 → Spirals γ atBot

/-- Entry 80. **Saddle**: there are two lines through `0`, a stable one, whose orbits other than `0` go from
infinity to `0`, and an unstable one, whose orbits other than `0` go from `0` to infinity; all the other orbits
come from infinity and go back to infinity. -/
def IsSaddle (A : E →L[ℝ] E) : Prop := ∃ e₁ e₂ : E, LinearIndependent ℝ ![e₁, e₂] ∧ ∀ γ, IsLinSol A γ →
  (γ 0 ≠ 0 → γ 0 ∈ Submodule.span ℝ {e₁} → Tendsto γ atTop (𝓝 0) ∧ Tendsto (fun t => ‖γ t‖) atBot atTop) ∧
  (γ 0 ≠ 0 → γ 0 ∈ Submodule.span ℝ {e₂} → Tendsto γ atBot (𝓝 0) ∧ Tendsto (fun t => ‖γ t‖) atTop atTop) ∧
  (γ 0 ∉ Submodule.span ℝ {e₁} → γ 0 ∉ Submodule.span ℝ {e₂} →
    Tendsto (fun t => ‖γ t‖) atBot atTop ∧ Tendsto (fun t => ‖γ t‖) atTop atTop)

/-- Entry 80. **Centre**: every orbit other than `0` is a closed curve run periodically. -/
def IsCentre (A : E →L[ℝ] E) : Prop := ∀ γ, IsLinSol A γ → γ 0 ≠ 0 →
  ∃ T > 0, Function.Periodic γ T ∧ InjOn γ (Ico 0 T)

/-! ### The types exclude each other -/

theorem exists_linSol [FiniteDimensional ℝ E] (A : E →L[ℝ] E) (x : E) : ∃ γ, IsLinSol A γ ∧ γ 0 = x := by
  obtain ⟨γ, h0, h⟩ := linear_exists (A := fun _ => A) (b := fun _ => 0) (I := univ) (t₀ := 0) isOpen_univ
    ordConnected_univ continuousOn_const continuousOn_const (mem_univ _) x
  exact ⟨γ, fun t => by simpa using h t (mem_univ t), h0⟩

omit [NormedSpace ℝ E] in
theorem not_zero_of_atTop {γ : ℝ → E} {l : Filter ℝ} [l.NeBot] (h : Tendsto γ l (𝓝 0))
    (h' : Tendsto (fun t => ‖γ t‖) l atTop) : False :=
  not_tendsto_nhds_of_tendsto_atTop h' 0 (by simpa using h.norm)

omit [NormedSpace ℝ E] in
theorem not_periodic_of_atTop {γ : ℝ → E} (hγ : Continuous γ) {T : ℝ} (hT : 0 < T)
    (hp : Function.Periodic γ T) {l : Filter ℝ} [l.NeBot] (h' : Tendsto (fun t => ‖γ t‖) l atTop) : False := by
  obtain ⟨C, hC⟩ := isCompact_Icc.exists_bound_of_continuousOn (hγ.continuousOn (s := Icc 0 (0 + T)))
  obtain ⟨t, ht⟩ := (h'.eventually (eventually_gt_atTop C)).exists
  obtain ⟨s, hs, hst⟩ := hp.exists_mem_Ico₀ hT t
  have := hC s ⟨hs.1, by linarith [hs.2]⟩
  rw [← hst] at this
  linarith

theorem IsLinSol.continuous {γ : ℝ → E} (h : IsLinSol A γ) : Continuous γ :=
  continuous_iff_continuousAt.2 fun t => (h t).continuousAt

theorem not_spirals_of_limit {γ : ℝ → E} {l : Filter ℝ} (h0 : ∃ᶠ t in l, γ t ≠ 0)
    (h : HasLimitDirection γ l) (h' : Spirals γ l) : False := by
  obtain ⟨v, hv⟩ := h
  have hv1 : ‖v‖ = 1 := by
    by_contra hne
    have h1 := hv.norm.eventually (isOpen_ne.mem_nhds hne)
    obtain ⟨t, ht, ht'⟩ := (h0.and_eventually h1).exists
    exact ht' (by rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.2 ht)])
  obtain ⟨ℓ, -, hℓ⟩ := exists_dual_vector ℝ v (by rw [hv1]; exact one_ne_zero)
  have hpos : 0 < ℓ v := by rw [hℓ, hv1]; simp
  have hne : ℓ ≠ 0 := by rintro rfl; simp at hpos
  have h1 := ((ℓ.continuous.tendsto v).comp hv).eventually (lt_mem_nhds hpos)
  obtain ⟨t, ht, ht'⟩ := ((h' ℓ hne).2.and_eventually h1).exists
  simp only [Function.comp, map_smul, smul_eq_mul] at ht'
  have := inv_nonneg.2 (norm_nonneg (γ t))
  nlinarith

/-- The list of types. -/
inductive Portrait
  | stableNode | unstableNode | stableFocus | unstableFocus | saddle | centre

/-- `A` has the given type. -/
def Portrait.Holds : Portrait → (E →L[ℝ] E) → Prop
  | .stableNode, A => IsStableNode A
  | .unstableNode, A => IsUnstableNode A
  | .stableFocus, A => IsStableFocus A
  | .unstableFocus, A => IsUnstableFocus A
  | .saddle, A => IsSaddle A
  | .centre, A => IsCentre A

theorem portrait_unique [FiniteDimensional ℝ E] [Nontrivial E] {P P' : Portrait} (h : P.Holds A)
    (h' : P'.Holds A) : P = P' := by
  obtain ⟨x, hx⟩ := exists_ne (0 : E)
  obtain ⟨γ, hγ, hγ0⟩ := exists_linSol A x
  have h0 : γ 0 ≠ 0 := hγ0 ▸ hx
  have a1 : Attracts A atTop atBot → Attracts A atBot atTop → False := fun h h' =>
    not_zero_of_atTop (h γ hγ h0).1 (h' γ hγ h0).2
  have a2 : ∀ {l l' : Filter ℝ}, l'.NeBot → Attracts A l l' → IsCentre A → False := fun hl h h' => by
    obtain ⟨T, hT, hp, -⟩ := h' γ hγ h0
    exact not_periodic_of_atTop hγ.continuous hT hp (h γ hγ h0).2
  have a3 : IsSaddle A → ∃ δ, IsLinSol A δ ∧ δ 0 ≠ 0 ∧ Tendsto (fun t => ‖δ t‖) atBot atTop ∧
      Tendsto (fun t => ‖δ t‖) atTop atTop := fun ⟨e₁, e₂, hi, h⟩ => by
    obtain ⟨δ, hδ, hδ0⟩ := exists_linSol A (e₁ + e₂)
    rw [LinearIndependent.pair_iff] at hi
    have k1 : δ 0 ∉ Submodule.span ℝ {e₁} := fun hm => by
      obtain ⟨c, hc⟩ := Submodule.mem_span_singleton.1 hm
      have := hi (c - 1) (-1) (by rw [sub_smul, hc, hδ0]; module)
      linarith [this.2]
    have k2 : δ 0 ∉ Submodule.span ℝ {e₂} := fun hm => by
      obtain ⟨c, hc⟩ := Submodule.mem_span_singleton.1 hm
      have := hi (-1) (c - 1) (by rw [sub_smul, hc, hδ0]; module)
      linarith [this.1]
    exact ⟨δ, hδ, fun h => k1 (h ▸ Submodule.zero_mem _), (h δ hδ).2.2 k1 k2⟩
  have a4 : Attracts A atTop atBot → IsSaddle A → False := fun h h' => by
    obtain ⟨δ, h1, h2, -, h4⟩ := a3 h'
    exact not_zero_of_atTop (h δ h1 h2).1 h4
  have a5 : Attracts A atBot atTop → IsSaddle A → False := fun h h' => by
    obtain ⟨δ, h1, h2, h3, -⟩ := a3 h'
    exact not_zero_of_atTop (h δ h1 h2).1 h3
  have a6 : IsSaddle A → IsCentre A → False := fun h h' => by
    obtain ⟨δ, h1, h2, h3, -⟩ := a3 h
    obtain ⟨T, hT, hp, -⟩ := h' δ h1 h2
    exact not_periodic_of_atTop h1.continuous hT hp h3
  have hne : ∀ t, γ t ≠ 0 := fun t ht => h0 (by
    have := linear_unique (A := fun _ => A) (b := fun _ => 0) (γ := γ) (γ' := fun _ => 0) (t₀ := t)
      isOpen_univ ordConnected_univ continuousOn_const continuousOn_const (mem_univ _)
      (fun t _ => by simpa using hγ t) (fun t _ => by simpa using hasDerivAt_const t (0 : E)) ht
    exact this (mem_univ 0))
  have a7 : ∀ {l : Filter ℝ}, l.NeBot → (∀ γ, IsLinSol A γ → γ 0 ≠ 0 → HasLimitDirection γ l) →
      (∀ γ, IsLinSol A γ → γ 0 ≠ 0 → Spirals γ l) → False := fun hl h h' =>
    not_spirals_of_limit (Eventually.of_forall hne).frequently (h γ hγ h0) (h' γ hγ h0)
  cases P <;> cases P' <;> first
    | rfl
    | exact (a1 h.1 h'.1).elim
    | exact (a1 h'.1 h.1).elim
    | exact (a2 inferInstance h.1 h').elim
    | exact (a2 inferInstance h'.1 h).elim
    | exact (a4 h.1 h').elim
    | exact (a4 h'.1 h).elim
    | exact (a5 h.1 h').elim
    | exact (a5 h'.1 h).elim
    | exact (a6 h h').elim
    | exact (a6 h' h).elim
    | exact (a7 inferInstance h.2 h'.2).elim
    | exact (a7 inferInstance h'.2 h.2).elim

/-- No type is possible if `A` is not injective. -/
theorem not_holds_of_ker {P : Portrait} (h : P.Holds A) {x : E} (hx : x ≠ 0) (hA : A x = 0) : False := by
  have hγ : IsLinSol A (fun _ => x) := fun t => by rw [hA]; exact hasDerivAt_const t x
  have k : ∀ l : Filter ℝ, l.NeBot → ¬ Tendsto (fun _ : ℝ => ‖x‖) l atTop := fun l hl h =>
    not_tendsto_nhds_of_tendsto_atTop h _ tendsto_const_nhds
  cases P
  · exact k _ inferInstance (h.1 _ hγ hx).2
  · exact k _ inferInstance (h.1 _ hγ hx).2
  · exact k _ inferInstance (h.1 _ hγ hx).2
  · exact k _ inferInstance (h.1 _ hγ hx).2
  · obtain ⟨e₁, e₂, -, h⟩ := h
    obtain ⟨h1, h2, h3⟩ := h _ hγ
    by_cases k1 : x ∈ Submodule.span ℝ {e₁}
    · exact k _ inferInstance (h1 hx k1).2
    by_cases k2 : x ∈ Submodule.span ℝ {e₂}
    · exact k _ inferInstance (h2 hx k2).2
    · exact k _ inferInstance (h3 k1 k2).1
  · obtain ⟨T, hT, -, hi⟩ := h _ hγ hx
    have := hi (show (0 : ℝ) ∈ Ico 0 T from ⟨le_rfl, hT⟩) (show T / 2 ∈ Ico 0 T from ⟨by linarith, by linarith⟩) rfl
    linarith

/-! ### Time reversal -/

theorem IsLinSol.rev {γ : ℝ → E} (h : IsLinSol (-A) γ) : IsLinSol A (fun t => γ (-t)) := fun t => by
  have := (h (-t)).scomp t (hasDerivAt_neg t)
  simpa [Function.comp_def] using this

theorem IsLinSol.rev' {γ : ℝ → E} (h : IsLinSol A γ) : IsLinSol (-A) (fun t => γ (-t)) :=
  IsLinSol.rev (A := -A) (by rwa [neg_neg])

theorem attracts_rev (h : Attracts (-A) atTop atBot) : Attracts A atBot atTop := fun γ hγ h0 => by
  obtain ⟨h1, h2⟩ := h _ hγ.rev' (by simpa using h0)
  have e1 := h1.comp tendsto_neg_atBot_atTop
  have e2 := h2.comp tendsto_neg_atTop_atBot
  simp only [Function.comp_def, neg_neg] at e1 e2
  exact ⟨e1, e2⟩

theorem isUnstableNode_of_neg (h : IsStableNode (-A)) : IsUnstableNode A := by
  refine ⟨attracts_rev h.1, fun γ hγ h0 => ?_⟩
  obtain ⟨v, hv⟩ := h.2 _ hγ.rev' (by simpa using h0)
  have e1 := hv.comp tendsto_neg_atBot_atTop
  simp only [Function.comp_def, neg_neg] at e1
  exact ⟨v, e1⟩

theorem isUnstableFocus_of_neg (h : IsStableFocus (-A)) : IsUnstableFocus A := by
  refine ⟨attracts_rev h.1, fun γ hγ h0 ℓ hℓ => ?_⟩
  obtain ⟨h1, h2⟩ := h.2 _ hγ.rev' (by simpa using h0) ℓ hℓ
  have e1 := tendsto_neg_atTop_atBot.frequently (p := fun t => 0 < ℓ (γ t)) h1
  have e2 := tendsto_neg_atTop_atBot.frequently (p := fun t => ℓ (γ t) < 0) h2
  exact ⟨e1, e2⟩

/-! ### Solutions in a normal form -/

section Forms

variable {e₁ e₂ : E}

/-- Coordinate forms of a basis of the plane. -/
theorem exists_coord (h2 : finrank ℝ E = 2) (hi : LinearIndependent ℝ ![e₁, e₂]) :
    ∃ ℓ₁ ℓ₂ : E →L[ℝ] ℝ, (∀ v, v = ℓ₁ v • e₁ + ℓ₂ v • e₂) ∧
      ∀ x y : ℝ, ℓ₁ (x • e₁ + y • e₂) = x ∧ ℓ₂ (x • e₁ + y • e₂) = y := by
  have : FiniteDimensional ℝ E := FiniteDimensional.of_finrank_pos (by omega)
  let b := basisOfLinearIndependentOfCardEqFinrank hi (by simp [h2])
  have hb : ⇑b = ![e₁, e₂] := coe_basisOfLinearIndependentOfCardEqFinrank hi _
  have hb0 : b 0 = e₁ := by rw [hb]; rfl
  have hb1 : b 1 = e₂ := by rw [hb]; rfl
  refine ⟨LinearMap.toContinuousLinearMap (b.coord 0), LinearMap.toContinuousLinearMap (b.coord 1),
    fun v => ?_, fun x y => ?_⟩
  · have := b.sum_repr v
    rw [Fin.sum_univ_two, hb0, hb1] at this
    exact this.symm
  · rw [← hb0, ← hb1]
    constructor <;> simp

/-- Determinant and trace in a basis, and the characteristic polynomial. -/
theorem det_trace_of_basis (h2 : finrank ℝ E = 2) (hi : LinearIndependent ℝ ![e₁, e₂]) {a b c d : ℝ}
    (h1 : A e₁ = a • e₁ + c • e₂) (h3 : A e₂ = b • e₁ + d • e₂) :
    LinearMap.det (A : E →ₗ[ℝ] E) = a * d - b * c ∧ LinearMap.trace ℝ E (A : E →ₗ[ℝ] E) = a + d := by
  have : FiniteDimensional ℝ E := FiniteDimensional.of_finrank_pos (by omega)
  let B := basisOfLinearIndependentOfCardEqFinrank hi (by simp [h2])
  have hb : ⇑B = ![e₁, e₂] := coe_basisOfLinearIndependentOfCardEqFinrank hi _
  have hb0 : B 0 = e₁ := by rw [hb]; rfl
  have hb1 : B 1 = e₂ := by rw [hb]; rfl
  have hM : LinearMap.toMatrix B B (A : E →ₗ[ℝ] E) = !![a, b; c, d] := by
    ext i j
    rw [LinearMap.toMatrix_apply]
    fin_cases j
    · change B.repr (A (B 0)) i = _
      rw [hb0, h1, ← hb0, ← hb1]
      fin_cases i <;> simp
    · change B.repr (A (B 1)) i = _
      rw [hb1, h3, ← hb0, ← hb1]
      fin_cases i <;> simp
  rw [← LinearMap.det_toMatrix B, LinearMap.trace_eq_matrix_trace ℝ B, hM]
  simp [Matrix.det_fin_two, Matrix.trace_fin_two]

theorem charpoly_root_iff [FiniteDimensional ℝ E] (h2 : finrank ℝ E = 2) (A : E →L[ℝ] E) (μ : ℂ) :
    Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0 ↔
      μ ^ 2 - ((LinearMap.trace ℝ E (A : E →ₗ[ℝ] E) : ℝ) : ℂ) * μ + ((LinearMap.det (A : E →ₗ[ℝ] E) : ℝ) : ℂ) = 0 := by
  let B := Module.finBasisOfFinrankEq ℝ E h2
  rw [← LinearMap.charpoly_toMatrix _ B, Matrix.charpoly_fin_two, ← LinearMap.det_toMatrix B,
    LinearMap.trace_eq_matrix_trace ℝ B]
  simp

/-- A solution goes to infinity as soon as a linear form does in absolute value. -/
theorem norm_atTop_of_form (ℓ : E →L[ℝ] ℝ) {γ : ℝ → E} {l : Filter ℝ}
    (h : Tendsto (fun t => |ℓ (γ t)|) l atTop) : Tendsto (fun t => ‖γ t‖) l atTop := by
  have hC : 0 < ‖ℓ‖ + 1 := by positivity
  refine tendsto_atTop_mono (fun t => ?_) (h.atTop_div_const hC)
  rw [div_le_iff₀ hC]
  have := ℓ.le_opNorm (γ t)
  rw [Real.norm_eq_abs] at this
  nlinarith [norm_nonneg (γ t)]

/-- If a positive multiple of `γ` tends to `v ≠ 0`, then `γ / ‖γ‖` has a limit. -/
theorem limitDirection_of {γ : ℝ → E} {l : Filter ℝ} {r : ℝ → ℝ} {v : E} (hv : v ≠ 0)
    (hr : ∀ᶠ t in l, 0 < r t) (h : Tendsto (fun t => r t • γ t) l (𝓝 v)) : HasLimitDirection γ l := by
  refine ⟨‖v‖⁻¹ • v, ((h.norm.inv₀ (norm_ne_zero_iff.2 hv)).smul h).congr' ?_⟩
  filter_upwards [hr] with t ht
  rw [norm_smul, Real.norm_of_nonneg ht.le, smul_smul, mul_inv, mul_right_comm,
    inv_mul_cancel₀ ht.ne', one_mul]

theorem exp_neg_atTop {a : ℝ} (ha : a < 0) : Tendsto (fun t => Real.exp (a * t)) atTop (𝓝 0) :=
  Real.tendsto_exp_atBot.comp (tendsto_id.const_mul_atTop_of_neg ha)

theorem exp_neg_atBot {a : ℝ} (ha : a < 0) : Tendsto (fun t => Real.exp (a * t)) atBot atTop :=
  Real.tendsto_exp_atTop.comp (tendsto_id.const_mul_atBot_of_neg ha)

theorem exp_pos_atBot {a : ℝ} (ha : 0 < a) : Tendsto (fun t => Real.exp (a * t)) atBot (𝓝 0) :=
  Real.tendsto_exp_atBot.comp (tendsto_id.const_mul_atBot ha)

theorem exp_pos_atTop {a : ℝ} (ha : 0 < a) : Tendsto (fun t => Real.exp (a * t)) atTop atTop :=
  Real.tendsto_exp_atTop.comp (tendsto_id.const_mul_atTop ha)

theorem abs_mul_atTop {f : ℝ → ℝ} {x : ℝ} {l : Filter ℝ} (hx : x ≠ 0) (h : Tendsto f l atTop) :
    Tendsto (fun t => |x * f t|) l atTop := by
  simp only [abs_mul]
  exact (tendsto_abs_atTop_atTop.comp h).const_mul_atTop (abs_pos.2 hx)

theorem span_left_iff (hi : LinearIndependent ℝ ![e₁, e₂]) {x y : ℝ} :
    x • e₁ + y • e₂ ∈ Submodule.span ℝ {e₁} ↔ y = 0 := by
  rw [Submodule.mem_span_singleton]
  constructor
  · rintro ⟨c, hc⟩
    exact ((LinearIndependent.pair_iff.1 hi) (x - c) y (by rw [sub_smul, hc]; module)).2
  · rintro rfl; exact ⟨x, by simp⟩

theorem span_right_iff (hi : LinearIndependent ℝ ![e₁, e₂]) {x y : ℝ} :
    x • e₁ + y • e₂ ∈ Submodule.span ℝ {e₂} ↔ x = 0 := by
  rw [Submodule.mem_span_singleton]
  constructor
  · rintro ⟨c, hc⟩
    exact ((LinearIndependent.pair_iff.1 hi) x (y - c) (by rw [sub_smul, hc]; module)).1
  · rintro rfl; exact ⟨y, by simp⟩

theorem ne_zero_coord {γ : ℝ → E} {x y : ℝ} (h : γ 0 = x • e₁ + y • e₂) (h0 : γ 0 ≠ 0) : x ≠ 0 ∨ y ≠ 0 := by
  by_contra hc
  push Not at hc
  exact h0 (by rw [h, hc.1, hc.2]; simp)

/-- Solutions in the diagonal form. -/
def DiagSols (A : E →L[ℝ] E) (a b : ℝ) (e₁ e₂ : E) : Prop := ∀ γ, IsLinSol A γ → ∃ x y : ℝ, ∀ t,
  γ t = (x * Real.exp (a * t)) • e₁ + (y * Real.exp (b * t)) • e₂

theorem DiagSols.symm {a b : ℝ} (h : DiagSols A a b e₁ e₂) : DiagSols A b a e₂ e₁ := fun γ hγ => by
  obtain ⟨x, y, h⟩ := h γ hγ
  exact ⟨y, x, fun t => by rw [h, add_comm]⟩

theorem saddle_of_diag (h2 : finrank ℝ E = 2) (hi : LinearIndependent ℝ ![e₁, e₂]) {a b : ℝ}
    (h : DiagSols A a b e₁ e₂) (ha : a < 0) (hb : 0 < b) : IsSaddle A := by
  obtain ⟨ℓ₁, ℓ₂, -, hℓ⟩ := exists_coord h2 hi
  refine ⟨e₁, e₂, hi, fun γ hγ => ?_⟩
  obtain ⟨x, y, hxy⟩ := h γ hγ
  have hγ0 : γ 0 = x • e₁ + y • e₂ := by rw [hxy]; simp
  have k1 : x ≠ 0 → Tendsto (fun t => ‖γ t‖) atBot atTop := fun hx => norm_atTop_of_form ℓ₁ (by
    simp only [hxy, (hℓ _ _).1]; exact abs_mul_atTop hx (exp_neg_atBot ha))
  have k2 : y ≠ 0 → Tendsto (fun t => ‖γ t‖) atTop atTop := fun hy => norm_atTop_of_form ℓ₂ (by
    simp only [hxy, (hℓ _ _).2]; exact abs_mul_atTop hy (exp_pos_atTop hb))
  rw [hγ0, span_left_iff hi, span_right_iff hi, ← hγ0]
  refine ⟨fun h0 hy => ?_, fun h0 hx => ?_, fun hy hx => ⟨k1 hx, k2 hy⟩⟩
  · refine ⟨?_, k1 ((ne_zero_coord hγ0 h0).resolve_right (by simpa using hy))⟩
    have : γ = fun t => (x * Real.exp (a * t)) • e₁ := funext fun t => by rw [hxy, hy]; simp
    rw [this]
    simpa using ((exp_neg_atTop ha).const_mul x).smul_const e₁
  · refine ⟨?_, k2 ((ne_zero_coord hγ0 h0).resolve_left (by simpa using hx))⟩
    have : γ = fun t => (y * Real.exp (b * t)) • e₂ := funext fun t => by rw [hxy, hx]; simp
    rw [this]
    simpa using ((exp_pos_atBot hb).const_mul y).smul_const e₂

theorem ne_zero_of_indep (hi : LinearIndependent ℝ ![e₁, e₂]) : e₁ ≠ 0 ∧ e₂ ≠ 0 :=
  ⟨by simpa using hi.ne_zero 0, by simpa using hi.ne_zero 1⟩

theorem node_of_diag (h2 : finrank ℝ E = 2) (hi : LinearIndependent ℝ ![e₁, e₂]) {a b : ℝ}
    (h : DiagSols A a b e₁ e₂) (ha : a < 0) (hb : b < 0) : IsStableNode A := by
  obtain ⟨ℓ₁, ℓ₂, -, hℓ⟩ := exists_coord h2 hi
  constructor
  · intro γ hγ h0
    obtain ⟨x, y, hxy⟩ := h γ hγ
    have hγ0 : γ 0 = x • e₁ + y • e₂ := by rw [hxy]; simp
    constructor
    · rw [show γ = _ from funext hxy]
      simpa using (((exp_neg_atTop ha).const_mul x).smul_const e₁).add
        (((exp_neg_atTop hb).const_mul y).smul_const e₂)
    · rcases ne_zero_coord hγ0 h0 with hx | hy
      · exact norm_atTop_of_form ℓ₁ (by
          simp only [hxy, (hℓ _ _).1]; exact abs_mul_atTop hx (exp_neg_atBot ha))
      · exact norm_atTop_of_form ℓ₂ (by
          simp only [hxy, (hℓ _ _).2]; exact abs_mul_atTop hy (exp_neg_atBot hb))
  · clear hℓ ℓ₁ ℓ₂
    -- the exponent closest to `0` gives the direction
    have key : ∀ {e₁ e₂ : E} {a b : ℝ}, LinearIndependent ℝ ![e₁, e₂] → DiagSols A a b e₁ e₂ → b ≤ a →
        ∀ γ, IsLinSol A γ → γ 0 ≠ 0 → HasLimitDirection γ atTop := by
      intro e₁ e₂ a b hi h hba γ hγ h0
      obtain ⟨x, y, hxy⟩ := h γ hγ
      have hγ0 : γ 0 = x • e₁ + y • e₂ := by rw [hxy]; simp
      have hee : ∀ c d t : ℝ, Real.exp (-c * t) * Real.exp (d * t) = Real.exp ((d - c) * t) := fun c d t => by
        rw [← Real.exp_add]; congr 1; ring
      rcases hba.eq_or_lt with rfl | hlt
      · refine limitDirection_of (r := fun t => Real.exp (-b * t)) h0
          (Eventually.of_forall fun t => Real.exp_pos _) (tendsto_const_nhds.congr fun t => ?_)
        have e : Real.exp (-b * t) * Real.exp (b * t) = 1 := by rw [hee]; simp
        rw [hγ0, hxy, smul_add, smul_smul, smul_smul, mul_left_comm, e, mul_left_comm, e, mul_one, mul_one]
      · by_cases hx : x = 0
        · refine limitDirection_of (r := fun t => Real.exp (-b * t)) h0
            (Eventually.of_forall fun t => Real.exp_pos _) (tendsto_const_nhds.congr fun t => ?_)
          have e : Real.exp (-b * t) * Real.exp (b * t) = 1 := by rw [hee]; simp
          rw [hγ0, hxy, hx, zero_mul, zero_smul, zero_add, zero_add, smul_smul, mul_left_comm, e, mul_one]
        · refine limitDirection_of (r := fun t => Real.exp (-a * t))
            (smul_ne_zero hx (ne_zero_of_indep hi).1) (Eventually.of_forall fun t => Real.exp_pos _) ?_
          have e : Real.exp = Real.exp := rfl
          have h3 := (((exp_neg_atTop (sub_neg.2 hlt)).const_mul y).smul_const e₂).const_add (x • e₁)
          rw [mul_zero, zero_smul, add_zero] at h3
          refine h3.congr fun t => ?_
          have e : Real.exp (-a * t) * Real.exp (a * t) = 1 := by rw [hee]; simp
          rw [hxy, smul_add, smul_smul, smul_smul, mul_left_comm, e, mul_left_comm, hee, mul_one]
    rcases le_total b a with hba | hab
    · exact key hi h hba
    · refine key ?_ h.symm hab
      have := hi
      rw [LinearIndependent.pair_iff] at this ⊢
      exact fun s t hst => (this t s (by rw [add_comm]; exact hst)).symm

theorem node_of_jordan (h2 : finrank ℝ E = 2) (hi : LinearIndependent ℝ ![e₁, e₂]) {a : ℝ}
    (h : ∀ γ, IsLinSol A γ → ∃ x y : ℝ, ∀ t,
      γ t = (Real.exp (a * t) * (x + t * y)) • e₁ + (Real.exp (a * t) * y) • e₂) (ha : a < 0) :
    IsStableNode A := by
  obtain ⟨ℓ₁, ℓ₂, -, hℓ⟩ := exists_coord h2 hi
  have hee : ∀ t : ℝ, Real.exp (-a * t) * Real.exp (a * t) = 1 := fun t => by
    rw [← Real.exp_add]; simp
  refine ⟨fun γ hγ h0 => ?_, fun γ hγ h0 => ?_⟩
  · obtain ⟨x, y, hxy⟩ := h γ hγ
    have hγ0 : γ 0 = x • e₁ + y • e₂ := by rw [hxy]; simp
    constructor
    · have h3 : Tendsto (fun t : ℝ => t * Real.exp (a * t)) atTop (𝓝 0) := by
        have := (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero 1).comp
          (tendsto_id.const_mul_atTop (neg_pos.2 ha))
        have h4 := this.const_mul (-a)⁻¹
        rw [mul_zero] at h4
        refine h4.congr fun t => ?_
        have : a ≠ 0 := ha.ne
        simp only [Function.comp, id, pow_one, neg_mul, neg_neg]
        field_simp
      have h4 := ((((exp_neg_atTop ha).const_mul x).add (h3.const_mul y)).smul_const e₁).add
        (((exp_neg_atTop ha).const_mul y).smul_const e₂)
      simp only [mul_zero, add_zero, zero_smul] at h4
      refine h4.congr fun t => ?_
      rw [hxy]; congr 2 <;> ring
    · by_cases hy : y = 0
      · have hx := (ne_zero_coord hγ0 h0).resolve_right (by simpa using hy)
        refine norm_atTop_of_form ℓ₁ ?_
        simp only [hxy, (hℓ _ _).1, hy, mul_zero, add_zero, mul_comm _ x]
        exact abs_mul_atTop hx (exp_neg_atBot ha)
      · refine norm_atTop_of_form ℓ₂ ?_
        simp only [hxy, (hℓ _ _).2, mul_comm _ y]
        exact abs_mul_atTop hy (exp_neg_atBot ha)
  · obtain ⟨x, y, hxy⟩ := h γ hγ
    have hγ0 : γ 0 = x • e₁ + y • e₂ := by rw [hxy]; simp
    by_cases hy : y = 0
    · refine limitDirection_of (r := fun t => Real.exp (-a * t)) h0
        (Eventually.of_forall fun t => Real.exp_pos _) (tendsto_const_nhds.congr fun t => ?_)
      rw [hγ0, hxy, hy]
      simp only [mul_zero, add_zero, zero_smul]
      rw [smul_smul, ← mul_assoc, hee, one_mul]
    · refine limitDirection_of (r := fun t => Real.exp (-a * t) * t⁻¹)
        (smul_ne_zero hy (ne_zero_of_indep hi).1) ?_ ?_
      · filter_upwards [eventually_gt_atTop 0] with t ht
        have := Real.exp_pos (-a * t); positivity
      · have h3 := (((tendsto_inv_atTop_zero (𝕜 := ℝ)).mul_const x).add_const y).smul_const e₁ |>.add
          (((tendsto_inv_atTop_zero (𝕜 := ℝ)).mul_const y).smul_const e₂)
        simp only [zero_mul, zero_add, zero_smul, add_zero] at h3
        refine h3.congr' ?_
        filter_upwards [eventually_gt_atTop 0] with t ht
        have e1 : Real.exp (-a * t) * t⁻¹ * (Real.exp (a * t) * (x + t * y)) = t⁻¹ * x + y := by
          rw [mul_mul_mul_comm, hee]; field_simp
        have e2 : Real.exp (-a * t) * t⁻¹ * (Real.exp (a * t) * y) = t⁻¹ * y := by
          rw [mul_mul_mul_comm, hee, one_mul]
        rw [hxy, smul_add, smul_smul, smul_smul, e1, e2]

/-- Solutions in the rotation form. -/
def RotSols (A : E →L[ℝ] E) (a b : ℝ) (e₁ e₂ : E) : Prop := ∀ γ, IsLinSol A γ → ∃ x y : ℝ, ∀ t,
  γ t = (Real.exp (a * t) * (x * Real.cos (b * t) - y * Real.sin (b * t))) • e₁ +
    (Real.exp (a * t) * (x * Real.sin (b * t) + y * Real.cos (b * t))) • e₂

theorem sq_add_sq_pos {x y : ℝ} (h : x ≠ 0 ∨ y ≠ 0) : 0 < x ^ 2 + y ^ 2 := by
  rcases h with h | h
  · have := sq_nonneg y; positivity
  · have := sq_nonneg x; positivity

theorem focus_of_rot (h2 : finrank ℝ E = 2) (hi : LinearIndependent ℝ ![e₁, e₂]) {a b : ℝ} (hb : 0 < b)
    (h : RotSols A a b e₁ e₂) (ha : a < 0) : IsStableFocus A := by
  obtain ⟨ℓ₁, ℓ₂, hdec, hℓ⟩ := exists_coord h2 hi
  refine ⟨fun γ hγ h0 => ?_, fun γ hγ h0 ℓ hne => ?_⟩
  · obtain ⟨x, y, hxy⟩ := h γ hγ
    have hγ0 : γ 0 = x • e₁ + y • e₂ := by rw [hxy]; simp
    constructor
    · have hbd : ∀ u v t : ℝ, |u * Real.cos (b * t) + v * Real.sin (b * t)| ≤ |u| + |v| := fun u v t => by
        refine (abs_add_le _ _).trans (add_le_add ?_ ?_) <;> rw [abs_mul]
        · exact mul_le_of_le_one_right (abs_nonneg _) (Real.abs_cos_le_one _)
        · exact mul_le_of_le_one_right (abs_nonneg _) (Real.abs_sin_le_one _)
      have hz : ∀ u v : ℝ, Tendsto (fun t => Real.exp (a * t) *
          (u * Real.cos (b * t) + v * Real.sin (b * t))) atTop (𝓝 0) := fun u v => by
        refine squeeze_zero_norm (a := fun t => Real.exp (a * t) * (|u| + |v|)) (fun t => ?_)
          (by simpa using (exp_neg_atTop ha).mul_const (|u| + |v|))
        rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
        exact mul_le_mul_of_nonneg_left (hbd _ _ _) (Real.exp_pos _).le
      have h3 := ((hz x (-y)).smul_const e₁).add ((hz y x).smul_const e₂)
      simp only [zero_smul, add_zero] at h3
      refine h3.congr fun t => ?_
      rw [hxy]; congr 2 <;> ring
    · have hρ := sq_add_sq_pos (ne_zero_coord hγ0 h0)
      set ρ := x ^ 2 + y ^ 2
      have hsq : ∀ t, ℓ₁ (γ t) ^ 2 + ℓ₂ (γ t) ^ 2 = Real.exp (a * t) ^ 2 * ρ := fun t => by
        rw [hxy, (hℓ _ _).1, (hℓ _ _).2]
        linear_combination Real.exp (a * t) ^ 2 * ρ * Real.sin_sq_add_cos_sq (b * t)
      have hC : 0 < ‖ℓ₁‖ + ‖ℓ₂‖ + 1 := by positivity
      refine tendsto_atTop_mono (fun t => ?_)
        (((exp_neg_atBot ha).atTop_mul_const (Real.sqrt_pos.2 hρ)).atTop_div_const hC)
      rw [div_le_iff₀ hC]
      have e1 := ℓ₁.le_opNorm (γ t)
      have e2 := ℓ₂.le_opNorm (γ t)
      rw [Real.norm_eq_abs] at e1 e2
      refine le_trans ?_ (show |ℓ₁ (γ t)| + |ℓ₂ (γ t)| ≤ _ by nlinarith [norm_nonneg (γ t)])
      refine le_of_sq_le_sq ?_ (by positivity)
      rw [mul_pow, Real.sq_sqrt hρ.le, ← hsq, add_sq, sq_abs, sq_abs]
      have := mul_nonneg (abs_nonneg (ℓ₁ (γ t))) (abs_nonneg (ℓ₂ (γ t)))
      nlinarith
  · obtain ⟨x, y, hxy⟩ := h γ hγ
    have hγ0 : γ 0 = x • e₁ + y • e₂ := by rw [hxy]; simp
    have hρ := sq_add_sq_pos (ne_zero_coord hγ0 h0)
    have hc : ℓ e₁ ≠ 0 ∨ ℓ e₂ ≠ 0 := by
      by_contra hc
      push Not at hc
      refine hne (ContinuousLinearMap.ext fun v => ?_)
      rw [hdec v, map_add, map_smul, map_smul, hc.1, hc.2]; simp
    have hσ := sq_add_sq_pos hc
    set p := ℓ e₁ * x + ℓ e₂ * y with hp
    set q := ℓ e₂ * x - ℓ e₁ * y with hq
    let g : ℝ → ℝ := fun t => p * Real.cos (b * t) + q * Real.sin (b * t)
    have hg : ∀ t, ℓ (γ t) = Real.exp (a * t) * g t := fun t => by
      rw [hxy, map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]
      simp only [g, hp, hq]; ring
    have hg1 : ∀ t, g (t + Real.pi / b) = -g t := fun t => by
      simp only [g]
      rw [mul_add, mul_div_cancel₀ _ hb.ne', Real.cos_add_pi, Real.sin_add_pi]; ring
    have hg2 : ∀ (n : ℕ) t, g (t + n * (2 * Real.pi / b)) = g t := fun n t => by
      simp only [g]
      rw [show b * (t + n * (2 * Real.pi / b)) = b * t + n * (2 * Real.pi) by field_simp,
        Real.cos_add_nat_mul_two_pi, Real.sin_add_nat_mul_two_pi]
    obtain ⟨t₀, ht₀⟩ : ∃ t, g t ≠ 0 := by
      by_contra hc
      push Not at hc
      have h1 := hc 0
      have h3 := hc (Real.pi / 2 / b)
      simp only [g, mul_div_cancel₀ _ hb.ne', Real.cos_pi_div_two, Real.sin_pi_div_two, mul_zero,
        Real.cos_zero, Real.sin_zero, mul_one, add_zero, zero_add] at h1 h3
      have : p ^ 2 + q ^ 2 = (ℓ e₁ ^ 2 + ℓ e₂ ^ 2) * (x ^ 2 + y ^ 2) := by rw [hp, hq]; ring
      rw [h1, h3] at this
      have := mul_pos hσ hρ
      linarith
    have hfreq : ∀ t₁, ∀ {Q : ℝ → Prop}, (∀ n : ℕ, Q (t₁ + n * (2 * Real.pi / b))) → ∃ᶠ t in atTop, Q t :=
      fun t₁ Q hQ => by
        have ht : Tendsto (fun n : ℕ => t₁ + n * (2 * Real.pi / b)) atTop atTop :=
          tendsto_atTop_add_const_left _ _ (tendsto_natCast_atTop_atTop.atTop_mul_const
            (by have := Real.pi_pos; positivity))
        exact ht.frequently (Eventually.of_forall hQ).frequently
    have hpos : ∃ t, 0 < g t := by
      rcases ht₀.lt_or_gt with h | h
      · exact ⟨t₀ + Real.pi / b, by rw [hg1]; linarith⟩
      · exact ⟨t₀, h⟩
    obtain ⟨t₁, ht₁⟩ := hpos
    refine ⟨hfreq t₁ fun n => ?_, hfreq (t₁ + Real.pi / b) fun n => ?_⟩
    · rw [hg, hg2]; exact mul_pos (Real.exp_pos _) ht₁
    · rw [hg, hg2, hg1]; exact mul_neg_of_pos_of_neg (Real.exp_pos _) (by linarith)

theorem centre_of_rot (h2 : finrank ℝ E = 2) (hi : LinearIndependent ℝ ![e₁, e₂]) {b : ℝ} (hb : 0 < b)
    (h : RotSols A 0 b e₁ e₂) : IsCentre A := by
  obtain ⟨ℓ₁, ℓ₂, -, hℓ⟩ := exists_coord h2 hi
  intro γ hγ h0
  obtain ⟨x, y, hxy⟩ := h γ hγ
  have hγ0 : γ 0 = x • e₁ + y • e₂ := by rw [hxy]; simp
  have hρ := sq_add_sq_pos (ne_zero_coord hγ0 h0)
  have hπ := Real.pi_pos
  simp only [zero_mul, Real.exp_zero, one_mul] at hxy
  refine ⟨2 * Real.pi / b, by positivity, fun t => ?_, fun s hs t ht hst => ?_⟩
  · rw [hxy, hxy, mul_add, mul_div_cancel₀ _ hb.ne', Real.cos_add_two_pi, Real.sin_add_two_pi]
  · have k1 := congrArg ℓ₁ hst
    have k2 := congrArg ℓ₂ hst
    simp only [hxy, (hℓ _ _).1, (hℓ _ _).2] at k1 k2
    have hc : Real.cos (b * s) = Real.cos (b * t) := by
      have : (x ^ 2 + y ^ 2) * (Real.cos (b * s) - Real.cos (b * t)) = 0 := by
        linear_combination x * k1 + y * k2
      linarith [(mul_eq_zero.1 this).resolve_left hρ.ne']
    have hsn : Real.sin (b * s) = Real.sin (b * t) := by
      have : (x ^ 2 + y ^ 2) * (Real.sin (b * s) - Real.sin (b * t)) = 0 := by
        linear_combination x * k2 - y * k1
      linarith [(mul_eq_zero.1 this).resolve_left hρ.ne']
    have hone : Real.cos (b * s - b * t) = 1 := by
      rw [Real.cos_sub, hc, hsn]; nlinarith [Real.sin_sq_add_cos_sq (b * t)]
    have hlt : ∀ {u : ℝ}, u ∈ Ico 0 (2 * Real.pi / b) → 0 ≤ b * u ∧ b * u < 2 * Real.pi := fun {u} hu =>
      ⟨mul_nonneg hb.le hu.1, by have := (lt_div_iff₀ hb).1 hu.2; linarith⟩
    have := (Real.cos_eq_one_iff_of_lt_of_lt (by linarith [(hlt hs).1, (hlt ht).2])
      (by linarith [(hlt hs).2, (hlt ht).1])).1 hone
    exact mul_left_cancel₀ hb.ne' (by linarith)

end Forms

/-! ### Classification -/

/-- The determinant of `A`. -/
noncomputable abbrev detOf (A : E →L[ℝ] E) : ℝ := LinearMap.det (A : E →ₗ[ℝ] E)

/-- The trace of `A`. -/
noncomputable abbrev trOf (A : E →L[ℝ] E) : ℝ := LinearMap.trace ℝ E (A : E →ₗ[ℝ] E)

theorem detOf_neg (h2 : finrank ℝ E = 2) (A : E →L[ℝ] E) : detOf (-A) = detOf A := by
  have : ((-A : E →L[ℝ] E) : E →ₗ[ℝ] E) = (-1 : ℝ) • (A : E →ₗ[ℝ] E) := by ext; simp
  rw [detOf, this, LinearMap.det_smul, h2]; simp

theorem trOf_neg (A : E →L[ℝ] E) : trOf (-A) = -trOf A := by
  have : ((-A : E →L[ℝ] E) : E →ₗ[ℝ] E) = -(A : E →ₗ[ℝ] E) := rfl
  rw [trOf, this, map_neg]

/-- From the determinant and the trace to the portrait. -/
theorem portrait_of_det_trace (h2 : finrank ℝ E = 2) (A : E →L[ℝ] E) :
    (detOf A < 0 → IsSaddle A) ∧
    (0 < detOf A → 4 * detOf A ≤ trOf A ^ 2 → trOf A < 0 → IsStableNode A) ∧
    (trOf A ^ 2 < 4 * detOf A → trOf A < 0 → IsStableFocus A) ∧
    (trOf A = 0 → 0 < detOf A → IsCentre A) := by
  obtain ⟨e₁, e₂, hi, h⟩ := planar_phase_portraits h2 A
  rcases h with ⟨a, b, hA, h⟩ | ⟨a, hA, h⟩ | ⟨a, b, hb, hA, h⟩
  · obtain ⟨hd, ht⟩ := det_trace_of_basis (A := A) h2 hi (a := a) (b := 0) (c := 0) (d := b)
      (by rw [hA.1]; simp) (by rw [hA.2]; simp)
    have hS : DiagSols A a b e₁ e₂ := fun γ hγ => (h γ).1 hγ
    have hi' : LinearIndependent ℝ ![e₂, e₁] := by
      rw [LinearIndependent.pair_iff] at hi ⊢
      exact fun s t hst => (hi t s (by rw [add_comm]; exact hst)).symm
    simp only [detOf, trOf, hd, ht]
    refine ⟨fun h1 => ?_, fun h1 _ h3 => ?_, fun h1 _ => ?_, fun h1 h3 => ?_⟩
    · rcases lt_trichotomy a 0 with ha | ha | ha
      · exact saddle_of_diag h2 hi hS ha (by nlinarith)
      · simp [ha] at h1
      · exact saddle_of_diag h2 hi' hS.symm (by nlinarith) ha
    · have ha : a < 0 := by nlinarith [sq_nonneg a, sq_nonneg b]
      exact node_of_diag h2 hi hS ha (by nlinarith)
    · nlinarith [sq_nonneg (a - b)]
    · nlinarith [sq_nonneg (a - b), sq_nonneg (a + b)]
  · obtain ⟨hd, ht⟩ := det_trace_of_basis (A := A) h2 hi (a := a) (b := 1) (c := 0) (d := a)
      (by rw [hA.1]; simp) (by rw [hA.2]; module)
    simp only [detOf, trOf, hd, ht]
    refine ⟨fun h1 => ?_, fun _ _ h3 => node_of_jordan h2 hi (fun γ hγ => (h γ).1 hγ) (by linarith),
      fun h1 _ => ?_, fun h1 h3 => ?_⟩
    · nlinarith [sq_nonneg a]
    · nlinarith
    · have : a = 0 := by linarith
      simp [this] at h3
  · obtain ⟨hd, ht⟩ := det_trace_of_basis (A := A) h2 hi (a := a) (b := -b) (c := b) (d := a)
      hA.1 (by rw [hA.2]; module)
    have hS : RotSols A a b e₁ e₂ := fun γ hγ => (h γ).1 hγ
    have hb2 := sq_pos_of_pos hb
    simp only [detOf, trOf, hd, ht]
    refine ⟨fun h1 => ?_, fun _ h1 _ => ?_, fun _ h1 => focus_of_rot h2 hi hb hS (by linarith),
      fun h1 _ => ?_⟩
    · nlinarith [sq_nonneg a]
    · nlinarith
    · have : a = 0 := by linarith
      subst this
      exact centre_of_rot h2 hi hb hS

/-- Entry 80. **Classification of the portraits by the determinant and the trace.** For a planar linear system
`x' = A x`:
* saddle iff `det A < 0`;
* stable (unstable) node iff `0 < 4 det A ≤ (tr A)²` and `tr A < 0` (`tr A > 0`);
* stable (unstable) focus iff `(tr A)² < 4 det A` and `tr A < 0` (`tr A > 0`);
* centre iff `tr A = 0` and `det A > 0`. -/
theorem portrait_iff (h2 : finrank ℝ E = 2) (A : E →L[ℝ] E) :
    (IsSaddle A ↔ detOf A < 0) ∧
    (IsStableNode A ↔ 0 < detOf A ∧ 4 * detOf A ≤ trOf A ^ 2 ∧ trOf A < 0) ∧
    (IsUnstableNode A ↔ 0 < detOf A ∧ 4 * detOf A ≤ trOf A ^ 2 ∧ 0 < trOf A) ∧
    (IsStableFocus A ↔ trOf A ^ 2 < 4 * detOf A ∧ trOf A < 0) ∧
    (IsUnstableFocus A ↔ trOf A ^ 2 < 4 * detOf A ∧ 0 < trOf A) ∧
    (IsCentre A ↔ trOf A = 0 ∧ 0 < detOf A) := by
  have : FiniteDimensional ℝ E := FiniteDimensional.of_finrank_pos (by omega)
  have : Nontrivial E := Module.nontrivial_of_finrank_pos (R := ℝ) (by omega)
  obtain ⟨p1, p2, p3, p4⟩ := portrait_of_det_trace h2 A
  obtain ⟨-, q2, q3, -⟩ := portrait_of_det_trace h2 (-A)
  rw [detOf_neg h2, trOf_neg, neg_sq] at q2 q3
  have r2 : 0 < detOf A → 4 * detOf A ≤ trOf A ^ 2 → 0 < trOf A → IsUnstableNode A := fun h1 h3 h4 =>
    isUnstableNode_of_neg (q2 h1 h3 (by linarith))
  have r3 : trOf A ^ 2 < 4 * detOf A → 0 < trOf A → IsUnstableFocus A := fun h1 h3 =>
    isUnstableFocus_of_neg (q3 h1 (by linarith))
  -- the conditions cover all invertible `A`
  have hd : ∀ {P : Portrait}, P.Holds A → detOf A ≠ 0 := fun {P} hP h0 => by
    have hk := LinearMap.bot_lt_ker_of_det_eq_zero h0
    obtain ⟨x, hx, hx0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hk.ne'
    exact not_holds_of_ker hP hx0 hx
  have hcov : detOf A ≠ 0 → (detOf A < 0 ∨ (0 < detOf A ∧ 4 * detOf A ≤ trOf A ^ 2 ∧ trOf A < 0) ∨
      (0 < detOf A ∧ 4 * detOf A ≤ trOf A ^ 2 ∧ 0 < trOf A) ∨ (trOf A ^ 2 < 4 * detOf A ∧ trOf A < 0) ∨
      (trOf A ^ 2 < 4 * detOf A ∧ 0 < trOf A) ∨ (trOf A = 0 ∧ 0 < detOf A)) := fun h0 => by
    rcases h0.lt_or_gt with h | h
    · exact Or.inl h
    rcases lt_trichotomy (trOf A) 0 with h' | h' | h' <;> rcases le_or_gt (4 * detOf A) (trOf A ^ 2) with k | k <;>
      simp [h, h', k]
  have key : ∀ {P : Portrait}, P.Holds A → (detOf A < 0 ∧ P = .saddle) ∨
      ((0 < detOf A ∧ 4 * detOf A ≤ trOf A ^ 2 ∧ trOf A < 0) ∧ P = .stableNode) ∨
      ((0 < detOf A ∧ 4 * detOf A ≤ trOf A ^ 2 ∧ 0 < trOf A) ∧ P = .unstableNode) ∨
      ((trOf A ^ 2 < 4 * detOf A ∧ trOf A < 0) ∧ P = .stableFocus) ∨
      ((trOf A ^ 2 < 4 * detOf A ∧ 0 < trOf A) ∧ P = .unstableFocus) ∨
      ((trOf A = 0 ∧ 0 < detOf A) ∧ P = .centre) := fun {P} hP => by
    rcases hcov (hd hP) with h | h | h | h | h | h
    · exact Or.inl ⟨h, portrait_unique hP (P' := .saddle) (p1 h)⟩
    · exact Or.inr (Or.inl ⟨h, portrait_unique hP (P' := .stableNode) (p2 h.1 h.2.1 h.2.2)⟩)
    · exact Or.inr (Or.inr (Or.inl ⟨h, portrait_unique hP (P' := .unstableNode) (r2 h.1 h.2.1 h.2.2)⟩))
    · exact Or.inr (Or.inr (Or.inr (Or.inl ⟨h, portrait_unique hP (P' := .stableFocus) (p3 h.1 h.2)⟩)))
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl
        ⟨h, portrait_unique hP (P' := .unstableFocus) (r3 h.1 h.2)⟩))))
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr
        ⟨h, portrait_unique hP (P' := .centre) (p4 h.1 h.2)⟩))))
  refine ⟨⟨fun h => ?_, p1⟩, ⟨fun h => ?_, fun h => p2 h.1 h.2.1 h.2.2⟩,
    ⟨fun h => ?_, fun h => r2 h.1 h.2.1 h.2.2⟩, ⟨fun h => ?_, fun h => p3 h.1 h.2⟩,
    ⟨fun h => ?_, fun h => r3 h.1 h.2⟩, ⟨fun h => ?_, fun h => p4 h.1 h.2⟩⟩
  · simpa using key (P := .saddle) h
  · simpa using key (P := .stableNode) h
  · simpa using key (P := .unstableNode) h
  · simpa using key (P := .stableFocus) h
  · simpa using key (P := .unstableFocus) h
  · simpa using key (P := .centre) h

/-! ### Hyperbolic equilibria -/

/-- Entry 80. `p` is a **hyperbolic equilibrium** of `x' = f x`: `f p = 0` and no complex eigenvalue of the
differential of `f` at `p` is on the imaginary axis. -/
structure IsHyperbolicEquilibrium [FiniteDimensional ℝ E] (f : E → E) (p : E) : Prop where
  differentiableAt : DifferentiableAt ℝ f p
  zero : f p = 0
  hyperbolic : ∀ μ : ℂ, Polynomial.aeval μ (fderiv ℝ f p : E →ₗ[ℝ] E).charpoly = 0 → μ.re ≠ 0

/-- Entry 80. `p` is an equilibrium of `f` and the linearized system at `p` has the portrait `P`. For a centre this
says nothing about the nonlinear system. -/
def HasPortraitAt (f : E → E) (p : E) (P : Portrait) : Prop := f p = 0 ∧ P.Holds (fderiv ℝ f p)

theorem re_neg_of_stable [FiniteDimensional ℝ E] (h2 : finrank ℝ E = 2) (hd : 0 < detOf A) (ht : trOf A < 0) {μ : ℂ}
    (hμ : Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0) : μ.re < 0 := by
  rw [charpoly_root_iff h2] at hμ
  have h1 := congrArg Complex.re hμ
  have h3 := congrArg Complex.im hμ
  simp [pow_two] at h1 h3
  have h4 : μ.im * (2 * μ.re - trOf A) = 0 := by linear_combination h3
  rcases mul_eq_zero.1 h4 with h | h
  · rw [h] at h1
    by_contra hc
    push Not at hc
    nlinarith [mul_nonneg hc (neg_pos.2 ht).le, mul_self_nonneg μ.re]
  · linarith

theorem exists_root_pos [FiniteDimensional ℝ E] (h2 : finrank ℝ E = 2) (h : detOf A < 0 ∨ 0 < trOf A) :
    ∃ μ : ℂ, Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0 ∧ 0 < μ.re := by
  simp only [charpoly_root_iff h2]
  rcases le_total 0 (trOf A ^ 2 - 4 * detOf A) with hΔ | hΔ
  · refine ⟨((trOf A + √(trOf A ^ 2 - 4 * detOf A)) / 2 : ℝ), ?_, ?_⟩
    · have h3 := Real.sq_sqrt hΔ
      have : ((trOf A + √(trOf A ^ 2 - 4 * detOf A)) / 2) ^ 2 - trOf A *
        ((trOf A + √(trOf A ^ 2 - 4 * detOf A)) / 2) + detOf A = 0 := by linear_combination h3 / 4
      exact_mod_cast this
    · rw [Complex.ofReal_re]
      rcases h with h | h
      · have : |trOf A| < √(trOf A ^ 2 - 4 * detOf A) := by
          rw [← Real.sqrt_sq_eq_abs]; exact Real.sqrt_lt_sqrt (sq_nonneg _) (by linarith)
        linarith [neg_abs_le (trOf A)]
      · have := Real.sqrt_nonneg (trOf A ^ 2 - 4 * detOf A); linarith
  · have ht : 0 < trOf A := h.resolve_left fun h => by nlinarith [sq_nonneg (trOf A)]
    refine ⟨⟨trOf A / 2, √(4 * detOf A - trOf A ^ 2) / 2⟩, ?_, by simpa using ht⟩
    have h3 := Real.sq_sqrt (show 0 ≤ 4 * detOf A - trOf A ^ 2 by linarith)
    apply Complex.ext
    · rw [pow_two] at h3 ⊢
      simp only [pow_two] at h3 ⊢
      simp; linear_combination -h3 / 4
    · simp [pow_two]; ring

/-- Entry 80. **Portraits of hyperbolic equilibria in the plane.** The linearization of a field at a hyperbolic
equilibrium has exactly one type, among stable or unstable node, stable or unstable focus, and saddle. -/
theorem hyperbolic_portrait [FiniteDimensional ℝ E] (h2 : finrank ℝ E = 2) {f : E → E} {p : E} (h : IsHyperbolicEquilibrium f p) :
    ∃ P : Portrait, HasPortraitAt f p P ∧ P ≠ .centre ∧ ∀ P', HasPortraitAt f p P' → P' = P := by
  have : Nontrivial E := Module.nontrivial_of_finrank_pos (R := ℝ) (by omega)
  set A := fderiv ℝ f p with hA
  have hu : ∀ {P : Portrait}, P.Holds A → ∀ P', HasPortraitAt f p P' → P' = P := fun hP P' hP' =>
    portrait_unique hP'.2 hP
  obtain ⟨i1, i2, i3, i4, i5, -⟩ := portrait_iff h2 A
  have hyp := h.hyperbolic
  simp only [charpoly_root_iff h2] at hyp
  have hd : detOf A ≠ 0 := fun h0 => hyp 0 (by change (0 : ℂ) ^ 2 - _ * 0 + (detOf A : ℂ) = 0; simp [h0]) rfl
  rcases hd.lt_or_gt with hd | hd
  · exact ⟨.saddle, ⟨h.zero, i1.2 hd⟩, by simp, hu (i1.2 hd)⟩
  have ht : trOf A ≠ 0 := fun h0 => hyp ⟨0, √(detOf A)⟩ (by
    have h3 := Real.sq_sqrt hd.le
    change _ - (trOf A : ℂ) * _ + (detOf A : ℂ) = 0
    rw [h0]
    apply Complex.ext
    · simp [pow_two]; linear_combination -h3
    · simp [pow_two]) rfl
  rcases le_or_gt (4 * detOf A) (trOf A ^ 2) with k | k <;> rcases ht.lt_or_gt with ht | ht
  · have := i2.2 ⟨hd, k, ht⟩; exact ⟨.stableNode, ⟨h.zero, this⟩, by simp, hu this⟩
  · have := i3.2 ⟨hd, k, ht⟩; exact ⟨.unstableNode, ⟨h.zero, this⟩, by simp, hu this⟩
  · have := i4.2 ⟨k, ht⟩; exact ⟨.stableFocus, ⟨h.zero, this⟩, by simp, hu this⟩
  · have := i5.2 ⟨k, ht⟩; exact ⟨.unstableFocus, ⟨h.zero, this⟩, by simp, hu this⟩

/-- Entry 80. **The nonlinear system near an equilibrium of a given type.** At a stable node or a stable focus of
the linearization, the solutions of `x' = f x` which start close to `p` exist for all `t ≥ 0` and tend to `p`
exponentially. At an unstable node, an unstable focus or a saddle, `p` is unstable: some solutions which start
arbitrarily close to `p` leave a fixed ball or do not exist for all `t ≥ 0`. -/
theorem portrait_stability (h2 : finrank ℝ E = 2) {f : E → E} {Ω : Set E}
    (hf : Field (fun _ => f) (univ ×ˢ Ω)) (hΩ : IsOpen Ω) {p : E} (hp : p ∈ Ω)
    (hd : DifferentiableAt ℝ f p) :
    (HasPortraitAt f p .stableNode ∨ HasPortraitAt f p .stableFocus →
      ∃ δ > 0, ∃ C > 0, ∃ a > 0, ∀ t₀ x₀ J γ, ‖x₀ - p‖ < δ → AMax f Ω t₀ x₀ J γ →
        Ici t₀ ⊆ J ∧ ∀ t, t₀ ≤ t → ‖γ t - p‖ ≤ C * Real.exp (-a * (t - t₀)) * ‖x₀ - p‖) ∧
    (HasPortraitAt f p .unstableNode ∨ HasPortraitAt f p .unstableFocus ∨ HasPortraitAt f p .saddle →
      ∃ ε > 0, ∀ δ > 0, ∃ x₀ ∈ Ω, ‖x₀ - p‖ < δ ∧ ∃ J γ, AMax f Ω 0 x₀ J γ ∧
        ¬ (Ici 0 ⊆ J ∧ ∀ t, 0 ≤ t → ‖γ t - p‖ ≤ ε)) := by
  have : FiniteDimensional ℝ E := FiniteDimensional.of_finrank_pos (by omega)
  obtain ⟨i1, i2, i3, i4, i5, -⟩ := portrait_iff h2 (fderiv ℝ f p)
  constructor
  · intro h
    have h0 : f p = 0 := h.elim (fun h => h.1) fun h => h.1
    have hdt : 0 < detOf (fderiv ℝ f p) ∧ trOf (fderiv ℝ f p) < 0 := by
      rcases h with h | h
      · have := i2.1 h.2; exact ⟨this.1, this.2.2⟩
      · have := i4.1 h.2; exact ⟨by nlinarith [sq_nonneg (trOf (fderiv ℝ f p))], this.2⟩
    exact linearisation_stable hf hΩ hp h0 hd.hasFDerivAt fun μ hμ => re_neg_of_stable h2 hdt.1 hdt.2 hμ
  · intro h
    have h0 : f p = 0 := by rcases h with h | h | h <;> exact h.1
    have hdt : detOf (fderiv ℝ f p) < 0 ∨ 0 < trOf (fderiv ℝ f p) := by
      rcases h with h | h | h
      · exact Or.inr (i3.1 h.2).2.2
      · exact Or.inr (i5.1 h.2).2
      · exact Or.inl (i1.1 h.2)
    obtain ⟨μ, hμ, hre⟩ := exists_root_pos h2 hdt
    exact linearisation_unstable hf hΩ hp h0 hd.hasFDerivAt hμ hre

end Undergrad.ODE
