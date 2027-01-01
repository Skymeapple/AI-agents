import Mathlib
import Undergrad.DistributionsExtraHeatSmooth

/-!
# Duhamel's formula

Entry 132 of the undergraduate list: the Cauchy problem for the heat equation with a source term.
-/

open MeasureTheory Filter Topology Set Module Metric
open InnerProductSpace Laplacian
open scoped ContDiff

set_option linter.unusedSectionVars false

namespace Undergrad.Heat

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-! ### Two lemmas on interval integrals with parameters -/

/-- Differentiation of `∫₀ᵗ F(s, t) ds`. -/
lemma hasDerivAt_diag {F F' : ℝ → ℝ → ℝ} (hF : Continuous fun q : ℝ × ℝ => F q.1 q.2)
    (hF' : Continuous fun q : ℝ × ℝ => F' q.1 q.2)
    (hd : ∀ s b, HasDerivAt (fun b => F s b) (F' s b) b) (t : ℝ) :
    HasDerivAt (fun t => ∫ s in (0 : ℝ)..t, F s t) (F t t + ∫ s in (0 : ℝ)..t, F' s t) t := by
  have h1 : ∀ a b, HasDerivAt (fun a => ∫ s in (0 : ℝ)..a, F s b) (F a b) a := fun a b =>
    intervalIntegral.integral_hasDerivAt_right
      ((by fun_prop : Continuous fun s => F s b).intervalIntegrable _ _)
      ((by fun_prop : Continuous fun s => F s b).stronglyMeasurableAtFilter _ _)
      (by fun_prop : Continuous fun s => F s b).continuousAt
  have h2 : ∀ a b, HasDerivAt (fun b => ∫ s in (0 : ℝ)..a, F s b) (∫ s in (0 : ℝ)..a, F' s b) b := by
    intro a b
    obtain ⟨M, hM⟩ := ((isCompact_uIcc (a := (0 : ℝ)) (b := a)).prod
      (isCompact_closedBall b 1)).exists_bound_of_continuousOn hF'.continuousOn
    exact (intervalIntegral.hasDerivAt_integral_of_dominated_loc_of_deriv_le
      (F := fun b s => F s b) (F' := fun b s => F' s b) (bound := fun _ => M)
      (closedBall_mem_nhds b one_pos)
      (.of_forall fun b => (by fun_prop : Continuous fun s => F s b).aestronglyMeasurable)
      ((by fun_prop : Continuous fun s => F s b).intervalIntegrable _ _)
      (by fun_prop : Continuous fun s => F' s b).aestronglyMeasurable
      (ae_of_all _ fun s hs x hx => hM (s, x) ⟨uIoc_subset_uIcc hs, hx⟩)
      intervalIntegrable_const (ae_of_all _ fun s _ x _ => hd s x)).2
  have c2 : Continuous fun q : ℝ × ℝ => ∫ s in (0 : ℝ)..q.1, F' s q.2 :=
    intervalIntegral.continuous_parametric_intervalIntegral_of_continuous
      (f := fun (q : ℝ × ℝ) s => F' s q.2)
      (by change Continuous fun r : (ℝ × ℝ) × ℝ => F' r.2 r.1.2; fun_prop) continuous_fst
  have h := hasStrictFDerivAt_uncurry_coprod (𝕜 := ℝ) (u := (t, t))
    (f := fun a b => ∫ s in (0 : ℝ)..a, F s b)
    (f₁ := fun a b => ContinuousLinearMap.toSpanSingleton ℝ (F a b))
    (f₂ := fun a b => ContinuousLinearMap.toSpanSingleton ℝ (∫ s in (0 : ℝ)..a, F' s b))
    (.of_forall fun q => (h1 q.1 q.2).hasFDerivAt) (.of_forall fun q => (h2 q.1 q.2).hasFDerivAt)
    (((ContinuousLinearMap.toSpanSingletonCLE (𝕜 := ℝ) (E := ℝ)).continuous.comp hF).continuousAt)
    (((ContinuousLinearMap.toSpanSingletonCLE (𝕜 := ℝ) (E := ℝ)).continuous.comp c2).continuousAt)
  have h3 : HasDerivAt (fun t : ℝ => (t, t)) ((1 : ℝ), (1 : ℝ)) t :=
    (hasDerivAt_id t).prodMk (hasDerivAt_id t)
  have h4 : HasFDerivAt (fun q : ℝ × ℝ => ∫ s in (0 : ℝ)..q.1, F s q.2) _ (t, t) := h.hasFDerivAt
  have h5 := HasFDerivAt.comp_hasDerivAt (f := fun t : ℝ => (t, t)) t h4 h3
  refine h5.congr_deriv ?_
  simp [Function.HasUncurry.uncurry]

lemma hasDerivAt_twoTime {a : ℝ → ℝ} {K : ℝ → ℝ → ℝ} (ha : Continuous a)
    (hKc : Continuous fun q : ℝ × ℝ => K q.1 q.2) (t : ℝ) :
    HasDerivAt (fun t => ∫ s in (0 : ℝ)..t, (a s + ∫ σ in (0 : ℝ)..(t - s), K s σ))
      (a t + ∫ s in (0 : ℝ)..t, K s (t - s)) t := by
  set F : ℝ → ℝ → ℝ := fun s b => a s + ∫ σ in (0 : ℝ)..(b - s), K s σ with hF
  have hFc : Continuous fun q : ℝ × ℝ => F q.1 q.2 :=
    (ha.comp continuous_fst).add
      (intervalIntegral.continuous_parametric_intervalIntegral_of_continuous
        (f := fun (q : ℝ × ℝ) σ => K q.1 σ)
        (by change Continuous fun r : (ℝ × ℝ) × ℝ => K r.1.1 r.2
            exact hKc.comp (by fun_prop : Continuous fun r : (ℝ × ℝ) × ℝ => (r.1.1, r.2)))
        (by fun_prop))
  have hFd : ∀ s b, HasDerivAt (fun b => F s b) (K s (b - s)) b := fun s b => by
    have hKs : Continuous fun σ => K s σ := hKc.comp (by fun_prop : Continuous fun σ : ℝ => (s, σ))
    have h1 : HasDerivAt (fun a => ∫ σ in (0 : ℝ)..a, K s σ) (K s (b - s)) (b - s) :=
      intervalIntegral.integral_hasDerivAt_right (hKs.intervalIntegrable _ _)
        (hKs.stronglyMeasurableAtFilter _ _) hKs.continuousAt
    exact (h1.comp_sub_const b s).const_add _
  have hK' : Continuous fun q : ℝ × ℝ => K q.1 (q.2 - q.1) := by
    have h2 : Continuous fun q : ℝ × ℝ => (q.1, q.2 - q.1) := by fun_prop
    exact hKc.comp h2
  have h1 := hasDerivAt_diag hFc (F' := fun s b => K s (b - s)) hK' hFd t
  simpa [hF] using h1

/-- Differentiation in `x` of `∫₀ᵗ F(x, s) ds`. -/
lemma hasFDerivAt_intParam {F : E → ℝ → ℝ} (hF : Continuous fun q : E × ℝ => F q.1 q.2)
    (hd : ∀ s, Differentiable ℝ fun x => F x s)
    (hF' : ∀ v, Continuous fun q : E × ℝ => fderiv ℝ (fun x => F x q.2) q.1 v) (t : ℝ) (x : E) :
    ∃ L : E →L[ℝ] ℝ, HasFDerivAt (fun x => ∫ s in (0 : ℝ)..t, F x s) L x ∧
      ∀ v, L v = ∫ s in (0 : ℝ)..t, fderiv ℝ (fun x => F x s) x v := by
  have hc : Continuous fun q : E × ℝ => fderiv ℝ (fun x => F x q.2) q.1 :=
    continuous_clm_apply.2 hF'
  have hcs : Continuous fun s => fderiv ℝ (fun x => F x s) x :=
    hc.comp (by fun_prop : Continuous fun s : ℝ => (x, s))
  obtain ⟨M, hM⟩ := ((isCompact_closedBall x 1).prod
    (isCompact_uIcc (a := (0 : ℝ)) (b := t))).exists_bound_of_continuousOn hc.continuousOn
  have h := intervalIntegral.hasFDerivAt_integral_of_dominated_of_fderiv_le (𝕜 := ℝ)
    (μ := volume) (a := 0) (b := t) (F := F) (F' := fun x s => fderiv ℝ (fun x => F x s) x)
    (x₀ := x) (bound := fun _ => M) (closedBall_mem_nhds x one_pos)
    (.of_forall fun x => (by fun_prop : Continuous fun s => F x s).aestronglyMeasurable)
    ((by fun_prop : Continuous fun s => F x s).intervalIntegrable _ _)
    hcs.aestronglyMeasurable
    (ae_of_all _ fun s hs x hx => hM (x, s) ⟨hx, uIoc_subset_uIcc hs⟩)
    intervalIntegrable_const (ae_of_all _ fun s _ x _ => (hd s x).hasFDerivAt)
  exact ⟨_, h, fun v => ContinuousLinearMap.intervalIntegral_apply
    (hcs.intervalIntegrable _ _) v⟩

/-! ### Sources -/

/-- Jointly continuous bounded functions of `(x, s)`. -/
def IsJBC (g : E → ℝ → ℝ) : Prop :=
  (Continuous fun p : E × ℝ => g p.1 p.2) ∧ ∃ M, ∀ x s, |g x s| ≤ M

/-- The class of **source terms**: `g(x, s)` is of class `C²` in `x`, and `g` and its first and second
partial derivatives in `x` are bounded and continuous in `(x, s)`, for all real `s`. See `IsSourceOn` for
a bounded time interval. -/
structure IsSource (g : E → ℝ → ℝ) : Prop where
  contDiff : ∀ s, ContDiff ℝ 2 fun x => g x s
  zero : IsJBC g
  one : ∀ v, IsJBC fun x s => fderiv ℝ (fun y => g y s) x v
  two : ∀ v w, IsJBC fun x s => fderiv ℝ (fun z => fderiv ℝ (fun y => g y s) z v) x w

lemma IsJBC.isBC {g : E → ℝ → ℝ} (h : IsJBC g) (s : ℝ) : IsBC fun x => g x s := by
  obtain ⟨hc, M, hM⟩ := h
  exact ⟨hc.comp (by fun_prop : Continuous fun x : E => (x, s)), M, fun x => hM x s⟩

lemma IsSource.isB2 {g : E → ℝ → ℝ} (h : IsSource g) (s : ℝ) : IsBk 2 fun x => g x s :=
  ⟨h.zero.isBC s, (h.contDiff s).differentiable (by simp), fun v => ⟨(h.one v).isBC s,
    (Laplace.contDiff_partial (h.contDiff s) v).differentiable (by simp),
    fun w => (h.two v w).isBC s⟩⟩

lemma IsSource.isB1 {g : E → ℝ → ℝ} (h : IsSource g) (s : ℝ) : IsBk 1 fun x => g x s :=
  ⟨(h.isB2 s).1, (h.isB2 s).2.1, fun v => ((h.isB2 s).2.2 v).isBC⟩

/-- The heat flow is continuous in all variables, the parameter included. -/
lemma continuous_heatFlow_param {g : E → ℝ → ℝ} (h : IsJBC g) :
    Continuous fun q : E × ℝ × ℝ => heatFlow (fun x => g x q.2.1) q.1 q.2.2 := by
  obtain ⟨hc, M, hM⟩ := h
  simp only [heatFlow_eq]
  have hk := continuous_heatKernel_one (E := E)
  refine continuous_of_dominated (bound := fun w => heatKernel 1 w * M) (fun q => ?_) (fun q => ?_)
    (integrable_heatKernel_one.mul_const M) (ae_of_all _ fun w => ?_)
  · have : Continuous fun w : E => g (q.1 - √q.2.2 • w) q.2.1 :=
      hc.comp (by fun_prop : Continuous fun w : E => (q.1 - √q.2.2 • w, q.2.1))
    exact (hk.mul this).aestronglyMeasurable
  · refine ae_of_all _ fun w => ?_
    rw [norm_mul, Real.norm_of_nonneg (heatKernel_pos one_pos w).le]
    exact mul_le_mul_of_nonneg_left (hM _ _) (heatKernel_pos one_pos w).le
  · have : Continuous fun q : E × ℝ × ℝ => g (q.1 - √q.2.2 • w) q.2.1 :=
      hc.comp (by fun_prop : Continuous fun q : E × ℝ × ℝ => (q.1 - √q.2.2 • w, q.2.1))
    exact continuous_const.mul this

/-- Entry 132, the **Duhamel integral** `U(x, t) = ∫₀ᵗ (e^{(t-s)Δ} g(·, s))(x) ds`. -/
noncomputable def duhamel (g : E → ℝ → ℝ) (x : E) (t : ℝ) : ℝ :=
  ∫ s in (0 : ℝ)..t, heatFlow (fun y => g y s) x (t - s)

lemma continuous_duhamel {g : E → ℝ → ℝ} (h : IsJBC g) :
    Continuous fun p : E × ℝ => duhamel g p.1 p.2 :=
  intervalIntegral.continuous_parametric_intervalIntegral_of_continuous
    (f := fun (p : E × ℝ) s => heatFlow (fun y => g y s) p.1 (p.2 - s))
    ((continuous_heatFlow_param h).comp
      (by fun_prop : Continuous fun r : (E × ℝ) × ℝ => (r.1.1, r.2, r.1.2 - r.2))) continuous_snd

lemma continuous_duhamel_slice {g : E → ℝ → ℝ} (h : IsJBC g) (t : ℝ) :
    Continuous fun x : E => duhamel g x t := by
  have h1 := continuous_duhamel h
  have h2 : Continuous fun x : E => (x, t) := by fun_prop
  have h3 := h1.comp h2
  exact h3

lemma continuous_sum_heatFlow {ι : Type*} [Fintype ι] {k : ι → E → ℝ → ℝ} (h : ∀ i, IsJBC (k i))
    (x : E) : Continuous fun q : ℝ × ℝ => ∑ i, heatFlow (fun y => k i y q.1) x q.2 := by
  refine continuous_finsetSum _ fun i _ => ?_
  have h1 := continuous_heatFlow_param (h i)
  have h2 : Continuous fun q : ℝ × ℝ => (x, q.1, q.2) := by fun_prop
  have h3 := h1.comp h2
  exact h3

lemma hasFDerivAt_duhamel {g : E → ℝ → ℝ} (h0 : IsJBC g) (hB : ∀ s, IsBk 1 fun x => g x s)
    (h1 : ∀ v, IsJBC fun x s => fderiv ℝ (fun y => g y s) x v) (x : E) (t : ℝ) :
    ∃ L : E →L[ℝ] ℝ, HasFDerivAt (fun x => duhamel g x t) L x ∧
      ∀ v, L v = duhamel (fun x s => fderiv ℝ (fun y => g y s) x v) x t := by
  obtain ⟨L, hL, h⟩ := hasFDerivAt_intParam
    (F := fun x s => heatFlow (fun y => g y s) x (t - s))
    ((continuous_heatFlow_param h0).comp
      (by fun_prop : Continuous fun r : E × ℝ => (r.1, r.2, t - r.2)))
    (fun s x => (hasFDerivAt_heatFlow (hB s).1 (hB s).2.1 (hB s).2.2 x
      (t - s)).choose_spec.1.differentiableAt)
    (fun v => by
      simp only [fderiv_heatFlow (hB _)]
      exact (continuous_heatFlow_param (h1 v)).comp
        (by fun_prop : Continuous fun r : E × ℝ => (r.1, r.2, t - r.2))) t x
  refine ⟨L, hL, fun v => ?_⟩
  rw [h]
  simp only [fderiv_heatFlow (hB _)]
  rfl

lemma fderiv_duhamel {g : E → ℝ → ℝ} (h0 : IsJBC g) (hB : ∀ s, IsBk 1 fun x => g x s)
    (h1 : ∀ v, IsJBC fun x s => fderiv ℝ (fun y => g y s) x v) (x v : E) (t : ℝ) :
    fderiv ℝ (fun x => duhamel g x t) x v =
      duhamel (fun x s => fderiv ℝ (fun y => g y s) x v) x t := by
  obtain ⟨L, hL, h⟩ := hasFDerivAt_duhamel h0 hB h1 x t
  rw [hL.fderiv, h]

/-- The second partial derivatives of a source along the standard basis. -/
noncomputable def lapTerm (g : E → ℝ → ℝ) (i : Fin (finrank ℝ E)) (x : E) (s : ℝ) : ℝ :=
  fderiv ℝ (fun z => fderiv ℝ (fun y => g y s) z (stdOrthonormalBasis ℝ E i)) x
    (stdOrthonormalBasis ℝ E i)

variable {g : E → ℝ → ℝ}

lemma isJBC_lapTerm (h : IsSource g) (i : Fin (finrank ℝ E)) : IsJBC (lapTerm g i) := h.two _ _

lemma duhamel_space (h : IsSource g) (t : ℝ) :
    ContDiff ℝ 2 (fun x => duhamel g x t) ∧
      ∀ x, (Δ (fun x => duhamel g x t)) x = ∑ i, duhamel (lapTerm g i) x t := by
  have hB' : ∀ v s, IsBk 1 fun x => fderiv ℝ (fun y => g y s) x v := fun v s => (h.isB2 s).2.2 v
  have hC : ContDiff ℝ 2 fun y => duhamel g y t := by
    refine contDiff_succ_iff_fderiv_apply (n := 1).2 ⟨fun x =>
      (hasFDerivAt_duhamel h.zero h.isB1 h.one x t).choose_spec.1.differentiableAt, by simp,
      fun v => ?_⟩
    simp only [fderiv_duhamel h.zero h.isB1 h.one]
    refine contDiff_succ_iff_fderiv_apply (n := 0).2 ⟨fun x =>
      (hasFDerivAt_duhamel (h.one v) (hB' v) (h.two v) x t).choose_spec.1.differentiableAt, by simp,
      fun w => ?_⟩
    simp only [fderiv_duhamel (h.one v) (hB' v) (h.two v)]
    exact contDiff_zero.2 (continuous_duhamel_slice (h.two v w) t)
  refine ⟨hC, fun x => ?_⟩
  rw [Laplace.laplacian_eq_sum hC]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp only [fderiv_duhamel h.zero h.isB1 h.one]
  rw [fderiv_duhamel (h.one _) (hB' _) (h.two _)]
  rfl

/-- The heat flow of a slice of the source, written through its time derivative. -/
lemma heatFlow_eq_integral (h : IsSource g) (x : E) (s : ℝ) {r : ℝ} (hr : 0 ≤ r) :
    heatFlow (fun y => g y s) x r =
      g x s + ∫ σ in (0 : ℝ)..r, ∑ i, heatFlow (fun y => lapTerm g i y s) x σ := by
  have hc1 : Continuous fun σ => heatFlow (fun y => g y s) x σ :=
    (continuous_heatFlow_param h.zero).comp (by fun_prop : Continuous fun σ : ℝ => (x, s, σ))
  have hc2 : Continuous fun σ => ∑ i, heatFlow (fun y => lapTerm g i y s) x σ :=
    by
      have h1 := continuous_sum_heatFlow (isJBC_lapTerm h) x
      have h2 : Continuous fun σ : ℝ => (s, σ) := by fun_prop
      have h3 := h1.comp h2
      exact h3
  have := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le hr hc1.continuousOn
    (fun σ hσ => by
      have h1 := hasDerivAt_heatFlow (h.zero.isBC s) hσ.1 x
      rw [laplacian_heatFlow (h.isB2 s)] at h1
      exact h1) (hc2.intervalIntegrable _ _)
  have h0 : heatFlow (fun y => g y s) x 0 = g x s := by simp [heatFlow]
  rw [h0] at this
  have h2 : ∫ σ in (0 : ℝ)..r, ∑ i, heatFlow (fun y => lapTerm g i y s) x σ =
      heatFlow (fun y => g y s) x r - g x s := this
  rw [h2]; ring

/-- The Duhamel integral solves `∂ₜU = ΔU + g` for `t > 0`. -/
lemma hasDerivAt_duhamel (h : IsSource g) {t : ℝ} (ht : 0 < t) (x : E) :
    HasDerivAt (fun t => duhamel g x t) ((Δ (fun x => duhamel g x t)) x + g x t) t := by
  set K : ℝ → ℝ → ℝ := fun s σ => ∑ i, heatFlow (fun y => lapTerm g i y s) x σ with hK
  have hKc : Continuous fun q : ℝ × ℝ => K q.1 q.2 :=
    continuous_sum_heatFlow (isJBC_lapTerm h) x
  have hgc : Continuous fun s => g x s :=
    h.zero.1.comp (by fun_prop : Continuous fun s : ℝ => (x, s))
  have h1 := hasDerivAt_twoTime hgc hKc t
  have e : ∀ r, 0 ≤ r → duhamel g x r = ∫ s in (0 : ℝ)..r, (g x s + ∫ σ in (0 : ℝ)..(r - s), K s σ) := fun r hr => by
    refine intervalIntegral.integral_congr fun s hs => ?_
    rw [uIcc_of_le hr] at hs
    exact heatFlow_eq_integral h x s (sub_nonneg.2 hs.2)
  refine (h1.congr_of_eventuallyEq ?_).congr_deriv ?_
  · filter_upwards [Ioi_mem_nhds ht] with r hr
    exact e r (le_of_lt hr)
  · rw [(duhamel_space h t).2]
    simp only [hK, duhamel]
    rw [add_comm, intervalIntegral.integral_finsetSum]
    intro i _
    have h2 := continuous_heatFlow_param (isJBC_lapTerm h i)
    have h3 : Continuous fun s : ℝ => (x, s, t - s) := by fun_prop
    have h4 := h2.comp h3
    exact h4.intervalIntegrable _ _

/-- `u(x, t)` is a **bounded classical solution of `∂u/∂t = Δu + g` on `E × [0, T]`**: it is bounded
and continuous on `E × [0, T]`, and for `0 < t ≤ T` it is `C²` in `x` and differentiable in `t`, and
satisfies the equation (with the derivative from the left at `t = T`). -/
structure IsBoundedSolutionWith (T : ℝ) (g u : E → ℝ → ℝ) : Prop where
  bounded : ∃ M, ∀ x, ∀ t ∈ Icc 0 T, |u x t| ≤ M
  continuousOn : ContinuousOn (fun p : E × ℝ => u p.1 p.2) (univ ×ˢ Icc 0 T)
  contDiff : ∀ t ∈ Ioc 0 T, ContDiff ℝ 2 fun x => u x t
  heat : ∀ x, ∀ t ∈ Ioc 0 T,
    HasDerivWithinAt (fun s => u x s) ((Δ (fun y => u y t)) x + g x t) (Icc 0 T) t

/-- Entry 132, **Duhamel's formula**. Let `f` be bounded and continuous, and let the source `g(x, t)`
be of class `C²` in `x`, with `g` and its first and second `x`-derivatives bounded and continuous in
`(x, t)`. Then
`u(x, t) = (e^{tΔ} f)(x) + ∫₀ᵗ (e^{(t-s)Δ} g(·, s))(x) ds`
is the unique bounded classical solution on `E × [0, T]` of `∂u/∂t = Δu + g`, `u(x, 0) = f(x)`. Here `g` is
defined for all real times; see `duhamel_existsUnique_on` for a source on `[0, T]`. -/
theorem duhamel_existsUnique {f : E → ℝ} {M : ℝ} (hf : Continuous f) (hM : ∀ x, |f x| ≤ M)
    (h : IsSource g) (T : ℝ) :
    (IsBoundedSolutionWith T g (fun x t => heatFlow f x t + duhamel g x t) ∧
      ∀ x, heatFlow f x 0 + duhamel g x 0 = f x) ∧
    ∀ u : E → ℝ → ℝ, IsBoundedSolutionWith T g u → (∀ x, u x 0 = f x) →
      ∀ x, ∀ t ∈ Icc 0 T, u x t = heatFlow f x t + duhamel g x t := by
  have hv := (heat_existsUnique hf hM T).1
  have h0 : ∀ x, heatFlow f x 0 + duhamel g x 0 = f x := fun x => by
    rw [hv.2, duhamel, intervalIntegral.integral_same, add_zero]
  have hS : IsBoundedSolutionWith T g (fun x t => heatFlow f x t + duhamel g x t) := by
    obtain ⟨N, hN⟩ := h.zero.2
    have hN0 : 0 ≤ N := (abs_nonneg _).trans (hN 0 0)
    refine ⟨⟨M + N * T, fun x t ht => ?_⟩, hv.1.continuousOn.add
      (continuous_duhamel h.zero).continuousOn,
      fun t ht => (hv.1.contDiff t ht).add (duhamel_space h t).1, fun x t ht => ?_⟩
    · refine (abs_add_le _ _).trans (add_le_add (abs_heatFlow_le hM x t) ?_)
      have h1 := intervalIntegral.norm_integral_le_of_norm_le_const (a := 0) (b := t) (C := N)
        (f := fun s => heatFlow (fun y => g y s) x (t - s))
        fun s _ => abs_heatFlow_le (fun y => hN y s) x _
      rw [sub_zero, abs_of_nonneg ht.1] at h1
      exact h1.trans (mul_le_mul_of_nonneg_left ht.2 hN0)
    · have h1 := (hv.1.heat x t ht).add (hasDerivAt_duhamel h ht.1 x).hasDerivWithinAt
      refine h1.congr_deriv ?_
      have h2 := (hv.1.contDiff t ht).contDiffAt (x := x) |>.laplacian_add
        (duhamel_space h t).1.contDiffAt
      rw [← add_assoc]
      exact congrArg (· + g x t) h2.symm
  refine ⟨⟨hS, h0⟩, fun u hu hu0 x t ht => ?_⟩
  set v : E → ℝ → ℝ := fun x t => heatFlow f x t + duhamel g x t with hvdef
  have hsub : IsBoundedSolution T fun x t => u x t - v x t := by
    obtain ⟨A, hA⟩ := hu.bounded
    obtain ⟨B, hB⟩ := hS.bounded
    refine ⟨⟨A + B, fun x t ht => (abs_sub _ _).trans (add_le_add (hA x t ht) (hB x t ht))⟩,
      hu.continuousOn.sub hS.continuousOn, fun t ht => (hu.contDiff t ht).sub (hS.contDiff t ht),
      fun x t ht => ((hu.heat x t ht).sub (hS.heat x t ht)).congr_deriv ?_⟩
    have h2 := (hu.contDiff t ht).contDiffAt (x := x) |>.laplacian_sub
      (hS.contDiff t ht).contDiffAt
    rw [add_sub_add_right_eq_sub]
    exact h2.symm
  have hz : IsBoundedSolution T fun (_ : E) (_ : ℝ) => (0 : ℝ) := by
    have := hsub.sub hsub
    simpa using this
  have := heat_unique hsub hz (fun x => by rw [hu0, hvdef]; simp only [h0, sub_self]) x t ht
  exact sub_eq_zero.1 this

/-- The source terms on a bounded time interval: for `0 ≤ s ≤ T`, `g(x, s)` is of class `C²` in `x`, and
`g` and its first and second partial derivatives in `x` are bounded and continuous on `E × [0, T]`. -/
structure IsSourceOn (T : ℝ) (g : E → ℝ → ℝ) : Prop where
  contDiff : ∀ s ∈ Icc 0 T, ContDiff ℝ 2 fun x => g x s
  zero : ContinuousOn (fun p : E × ℝ => g p.1 p.2) (univ ×ˢ Icc 0 T) ∧
    ∃ M, ∀ x, ∀ s ∈ Icc 0 T, |g x s| ≤ M
  one : ∀ v, ContinuousOn (fun p : E × ℝ => fderiv ℝ (fun y => g y p.2) p.1 v) (univ ×ˢ Icc 0 T) ∧
    ∃ M, ∀ x, ∀ s ∈ Icc 0 T, |fderiv ℝ (fun y => g y s) x v| ≤ M
  two : ∀ v w, ContinuousOn
    (fun p : E × ℝ => fderiv ℝ (fun z => fderiv ℝ (fun y => g y p.2) z v) p.1 w) (univ ×ˢ Icc 0 T) ∧
    ∃ M, ∀ x, ∀ s ∈ Icc 0 T, |fderiv ℝ (fun z => fderiv ℝ (fun y => g y s) z v) x w| ≤ M

/-- Time cut off to `[0, T]`. -/
def clampT (T s : ℝ) : ℝ := max 0 (min T s)

lemma clampT_mem {T : ℝ} (hT : 0 ≤ T) (s : ℝ) : clampT T s ∈ Icc 0 T :=
  ⟨le_max_left _ _, max_le hT (min_le_left _ _)⟩

lemma clampT_eq {T s : ℝ} (hs : s ∈ Icc 0 T) : clampT T s = s := by
  rw [clampT, min_eq_right hs.2, max_eq_right hs.1]

lemma isJBC_clamp {T : ℝ} (hT : 0 ≤ T) {k : E → ℝ → ℝ}
    (h : ContinuousOn (fun p : E × ℝ => k p.1 p.2) (univ ×ˢ Icc 0 T) ∧
      ∃ M, ∀ x, ∀ s ∈ Icc 0 T, |k x s| ≤ M) : IsJBC fun x s => k x (clampT T s) := by
  obtain ⟨hc, M, hM⟩ := h
  have hcl : Continuous (clampT T) := by unfold clampT; fun_prop
  exact ⟨hc.comp_continuous (f := fun p : E × ℝ => (p.1, clampT T p.2)) (by fun_prop)
    fun p => ⟨trivial, clampT_mem hT _⟩, M, fun x s => hM x _ (clampT_mem hT s)⟩

lemma IsSourceOn.clamp {T : ℝ} (hT : 0 ≤ T) (h : IsSourceOn T g) :
    IsSource fun x s => g x (clampT T s) where
  contDiff s := h.contDiff _ (clampT_mem hT s)
  zero := isJBC_clamp hT h.zero
  one v := isJBC_clamp hT (k := fun x s => fderiv ℝ (fun y => g y s) x v) (h.one v)
  two v w := isJBC_clamp hT
    (k := fun x s => fderiv ℝ (fun z => fderiv ℝ (fun y => g y s) z v) x w) (h.two v w)

lemma IsBoundedSolutionWith.congr {T : ℝ} {g g' u u' : E → ℝ → ℝ} (h : IsBoundedSolutionWith T g u)
    (hg : ∀ x, ∀ t ∈ Icc 0 T, g' x t = g x t) (hu : ∀ x, ∀ t ∈ Icc 0 T, u' x t = u x t) :
    IsBoundedSolutionWith T g' u' where
  bounded := by
    obtain ⟨M, hM⟩ := h.bounded
    exact ⟨M, fun x t ht => by rw [hu x t ht]; exact hM x t ht⟩
  continuousOn := h.continuousOn.congr fun p hp => hu p.1 p.2 hp.2
  contDiff t ht := by
    have e : (fun x => u' x t) = fun x => u x t := funext fun x => hu x t (Ioc_subset_Icc_self ht)
    rw [e]; exact h.contDiff t ht
  heat x t ht := by
    have ht' := Ioc_subset_Icc_self ht
    have e : (fun x => u' x t) = fun x => u x t := funext fun x => hu x t ht'
    rw [e, hg x t ht']
    exact (h.heat x t ht).congr (fun s hs => hu x s hs) (hu x t ht')

/-- Entry 132, **Duhamel's formula for a source on `[0, T]`**: as `duhamel_existsUnique`, with conditions
on `g` only for the times `0 ≤ s ≤ T`. -/
theorem duhamel_existsUnique_on {f : E → ℝ} {M T : ℝ} (hT : 0 ≤ T) (hf : Continuous f)
    (hM : ∀ x, |f x| ≤ M) (h : IsSourceOn T g) :
    (IsBoundedSolutionWith T g (fun x t => heatFlow f x t + duhamel g x t) ∧
      ∀ x, heatFlow f x 0 + duhamel g x 0 = f x) ∧
    ∀ u : E → ℝ → ℝ, IsBoundedSolutionWith T g u → (∀ x, u x 0 = f x) →
      ∀ x, ∀ t ∈ Icc 0 T, u x t = heatFlow f x t + duhamel g x t := by
  have hd : ∀ x, ∀ t ∈ Icc 0 T, duhamel (fun x s => g x (clampT T s)) x t = duhamel g x t := by
    intro x t ht
    refine intervalIntegral.integral_congr fun s hs => ?_
    rw [uIcc_of_le ht.1] at hs
    simp only [clampT_eq ⟨hs.1, hs.2.trans ht.2⟩]
  obtain ⟨⟨h1, h2⟩, h3⟩ := duhamel_existsUnique hf hM (h.clamp hT) T
  refine ⟨⟨h1.congr (fun x t ht => by rw [clampT_eq ht]) fun x t ht => by rw [hd x t ht],
    fun x => by rw [← hd x 0 ⟨le_rfl, hT⟩]; exact h2 x⟩, fun u hu hu0 x t ht => ?_⟩
  rw [h3 u (hu.congr (fun x t ht => by rw [clampT_eq ht]) fun _ _ _ => rfl) hu0 x t ht, hd x t ht]

end Undergrad.Heat
