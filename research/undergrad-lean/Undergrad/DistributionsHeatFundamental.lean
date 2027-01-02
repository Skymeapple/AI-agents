import Mathlib
import Undergrad.DistributionsHeat

/-!
# The fundamental solution of the heat operator

Entry 132 of the undergraduate list. Points of `E × ℝ` are `(x, t)`.
-/

open MeasureTheory Filter Topology Set Module TopologicalSpace
open scoped Distributions ContDiff
open LineDeriv InnerProductSpace Laplacian

set_option linter.unusedSectionVars false

namespace Undergrad.Heat

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- `F(x, t) = G_t(x)` for `t > 0`, and `0` for `t ≤ 0`. -/
noncomputable def heatFund (p : E × ℝ) : ℝ := if 0 < p.2 then heatKernel p.2 p.1 else 0

/-- The half-space `t > δ`. -/
def above (E : Type*) (δ : ℝ) : Set (E × ℝ) := univ ×ˢ Ioi δ

lemma restrict_above (δ : ℝ) : (volume : Measure (E × ℝ)).restrict (above E δ) =
    (volume : Measure E).prod ((volume : Measure ℝ).restrict (Ioi δ)) := by
  rw [above, Measure.volume_eq_prod, ← Measure.prod_restrict, Measure.restrict_univ]

lemma measurableSet_above (δ : ℝ) : MeasurableSet (above E δ) :=
  MeasurableSet.univ.prod measurableSet_Ioi

lemma measurable_heatFund : Measurable (heatFund (E := E)) := by
  refine Measurable.ite (measurableSet_lt measurable_const measurable_snd) ?_ measurable_const
  unfold heatKernel
  fun_prop

/-- Entry 132: the fundamental solution is locally integrable on `E × ℝ`. -/
theorem locallyIntegrable_heatFund : LocallyIntegrable (heatFund (E := E)) := by
  intro p
  refine ⟨univ ×ˢ Ioo (p.2 - 1) (p.2 + 1), prod_mem_nhds univ_mem
    (Ioo_mem_nhds (by linarith) (by linarith)), ?_⟩
  have h : IntegrableOn (heatFund (E := E)) (univ ×ˢ Ioc 0 (|p.2| + 1)) := by
    rw [IntegrableOn, Measure.volume_eq_prod, ← Measure.prod_restrict, Measure.restrict_univ,
      integrable_prod_iff' measurable_heatFund.aestronglyMeasurable]
    have hone : ∀ t ∈ Ioc (0 : ℝ) (|p.2| + 1),
        (fun x : E => heatFund (x, t)) = heatKernel t := fun t ht => funext fun x => by
      simp [heatFund, ht.1]
    constructor
    · filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht
      have ht0 : 0 < t := ht.1
      rw [hone t ht]
      exact (integrable_gauss (E := E) (b := (4 * t)⁻¹) (by positivity)).const_mul _
    · refine (integrable_const (1 : ℝ)).congr ?_
      filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht
      rw [← integral_heatKernel (E := E) ht.1]
      refine integral_congr_ae (ae_of_all _ fun x => ?_)
      have := congrFun (hone t ht) x
      simp only at this ⊢
      rw [this, Real.norm_of_nonneg (heatKernel_pos ht.1 x).le]
  refine h.of_forall_sdiff_eq_zero (MeasurableSet.univ.prod measurableSet_Ioo) fun q hq => ?_
  have h2 : ¬ 0 < q.2 := fun h3 => hq.2 ⟨trivial, h3, by
    have := hq.1.2.2
    have := le_abs_self p.2
    linarith⟩
  exact ite_eq_right h2

/-- The time derivative of the heat kernel, written as a function on `E × ℝ`. -/
noncomputable def heatDt (p : E × ℝ) : ℝ :=
  (-(finrank ℝ E : ℝ) / (2 * p.2) + ‖p.1‖ ^ 2 / (4 * p.2 ^ 2)) * heatKernel p.2 p.1

lemma continuousOn_kernel : ContinuousOn (fun p : E × ℝ => heatKernel p.2 p.1) {p | 0 < p.2} := by
  have h1 : ContinuousOn (fun p : E × ℝ => (4 * Real.pi * p.2) ^ (-(finrank ℝ E : ℝ) / 2))
      {p | 0 < p.2} := by
    have h : Continuous fun p : E × ℝ => 4 * Real.pi * p.2 := by fun_prop
    exact h.continuousOn.rpow_const fun p hp => Or.inl (mul_pos (by positivity) hp).ne'
  have h2 : ContinuousOn (fun p : E × ℝ => (4 * p.2)⁻¹) {p | 0 < p.2} := by
    have h : Continuous fun p : E × ℝ => 4 * p.2 := by fun_prop
    exact h.continuousOn.inv₀ fun p hp => (mul_pos four_pos hp).ne'
  have h3 : Continuous fun p : E × ℝ => ‖p.1‖ ^ 2 := by fun_prop
  exact h1.mul (h2.neg.mul h3.continuousOn).rexp

lemma continuousOn_heatDt : ContinuousOn (heatDt (E := E)) {p | 0 < p.2} := by
  have h1 : Continuous fun p : E × ℝ => 2 * p.2 := by fun_prop
  have h2 : Continuous fun p : E × ℝ => 4 * p.2 ^ 2 := by fun_prop
  have h3 : Continuous fun p : E × ℝ => ‖p.1‖ ^ 2 := by fun_prop
  have h4 : ContinuousOn (fun p : E × ℝ => -(finrank ℝ E : ℝ) / (2 * p.2)) {p | 0 < p.2} :=
    continuousOn_const.div h1.continuousOn fun p hp => (mul_pos two_pos hp).ne'
  have h5 : ContinuousOn (fun p : E × ℝ => ‖p.1‖ ^ 2 / (4 * p.2 ^ 2)) {p | 0 < p.2} :=
    h3.continuousOn.div h2.continuousOn fun p hp => (mul_pos four_pos (pow_pos hp 2)).ne'
  exact (h4.add h5).mul continuousOn_kernel

lemma integrableOn_above {h ψ : E × ℝ → ℝ} (hh : ContinuousOn h {p | 0 < p.2})
    (hψ : Continuous ψ) (hc : HasCompactSupport ψ) {δ : ℝ} (hδ : 0 < δ) :
    IntegrableOn (fun p => h p * ψ p) (above E δ) := by
  have hK : IsCompact (tsupport ψ ∩ {p | δ ≤ p.2}) :=
    hc.isCompact.inter_right (isClosed_le continuous_const continuous_snd)
  have hsub : tsupport ψ ∩ {p | δ ≤ p.2} ⊆ {p : E × ℝ | 0 < p.2} := fun p hp =>
    lt_of_lt_of_le hδ hp.2
  have h1 : IntegrableOn (fun p => h p * ψ p) (tsupport ψ ∩ {p | δ ≤ p.2}) :=
    ((hh.mono hsub).mul hψ.continuousOn).integrableOn_compact hK
  refine h1.of_forall_sdiff_eq_zero (measurableSet_above δ) fun p hp => ?_
  have h2 : p ∉ tsupport ψ := fun h3 => hp.2 ⟨h3, le_of_lt (show δ < p.2 from hp.1.2)⟩
  simp [image_eq_zero_of_notMem_tsupport h2]

/-- Green's formula `∫ a Δb = ∫ (Δa) b` for `b` with compact support. -/
lemma integral_mul_laplacian {a b : E → ℝ} (ha : ContDiff ℝ 2 a) (hb : ContDiff ℝ 2 b)
    (hc : HasCompactSupport b) : ∫ x, a x * (Δ b) x = ∫ x, (Δ a) x * b x := by
  set e := stdOrthonormalBasis ℝ E
  have cD : ∀ {g : E → ℝ}, ContDiff ℝ 1 g → ∀ v : E, Continuous fun x => fderiv ℝ g x v :=
    fun {g} hg v => (hg.continuous_fderiv (by simp)).clm_apply continuous_const
  have sD : ∀ {g : E → ℝ}, HasCompactSupport g → ∀ v : E,
      HasCompactSupport fun x => fderiv ℝ g x v := fun {g} hg v =>
    (hg.fderiv ℝ).comp_left (g := fun L : E →L[ℝ] ℝ => L v) (by simp)
  have ibp : ∀ {g k : E → ℝ}, ContDiff ℝ 1 g → ContDiff ℝ 1 k → HasCompactSupport k → ∀ v : E,
      ∫ x, g x * fderiv ℝ k x v = -∫ x, fderiv ℝ g x v * k x := fun {g k} hg hk hkc v =>
    integral_mul_fderiv_eq_neg_fderiv_mul_of_integrable
      (Laplace.integrable_mul_compact (cD hg v) hk.continuous hkc)
      (Laplace.integrable_mul_compact hg.continuous (cD hk v) (sD hkc v))
      (Laplace.integrable_mul_compact hg.continuous hk.continuous hkc)
      (fun x _ => hg.differentiable (by simp) x) (fun x _ => hk.differentiable (by simp) x)
  have hb1 : ContDiff ℝ 1 b := hb.of_le (by norm_num)
  have ha1 : ContDiff ℝ 1 a := ha.of_le (by norm_num)
  have pa := fun v => Laplace.contDiff_partial ha v
  have pb := fun v => Laplace.contDiff_partial hb v
  have key : ∀ v : E, ∫ x, a x * fderiv ℝ (fun y => fderiv ℝ b y v) x v =
      ∫ x, fderiv ℝ (fun y => fderiv ℝ a y v) x v * b x := fun v => by
    rw [ibp ha1 (pb v) (sD hc v) v, ibp (pa v) hb1 hc v, neg_neg]
  simp only [Laplace.laplacian_eq_sum ha, Laplace.laplacian_eq_sum hb, Finset.mul_sum,
    Finset.sum_mul]
  rw [integral_finsetSum _ fun i _ => Laplace.integrable_mul_compact ha1.continuous
      (cD (pb _) _) (sD (sD hc _) _),
    integral_finsetSum _ fun i _ => Laplace.integrable_mul_compact (cD (pa _) _) hb1.continuous hc]
  exact Finset.sum_congr rfl fun i _ => key _

variable (φ : 𝓓((⊤ : Opens (E × ℝ)), ℝ))

/-- The Laplacian in the variable `x` of a test function on `E × ℝ`. -/
noncomputable def lapx : 𝓓((⊤ : Opens (E × ℝ)), ℝ) :=
  ∑ i, ∂_{((stdOrthonormalBasis ℝ E i, 0) : E × ℝ)} (∂_{((stdOrthonormalBasis ℝ E i, 0) : E × ℝ)} φ)

lemma contDiff_slice (t : ℝ) : ContDiff ℝ 2 fun x : E => φ (x, t) :=
  (φ.contDiff.of_le (by simp)).comp (by fun_prop)

lemma hasCompactSupport_slice (t : ℝ) : HasCompactSupport fun x : E => φ (x, t) := by
  obtain ⟨R, hR⟩ := φ.hasCompactSupport.isCompact.isBounded.subset_closedBall (0 : E × ℝ)
  refine HasCompactSupport.of_support_subset_isCompact (isCompact_closedBall (0 : E) R)
    fun x hx => ?_
  have := hR (subset_tsupport _ hx)
  rw [mem_closedBall_zero_iff, Prod.norm_def] at this
  exact mem_closedBall_zero_iff.2 ((le_max_left _ _).trans this)

lemma fderiv_slice (t : ℝ) (v x : E) : fderiv ℝ (fun x : E => φ (x, t)) x v =
    (∂_{((v, 0) : E × ℝ)} φ : 𝓓((⊤ : Opens (E × ℝ)), ℝ)) (x, t) := by
  have h1 : HasFDerivAt (fun x : E => ((x, t) : E × ℝ)) (ContinuousLinearMap.inl ℝ E ℝ) x :=
    hasFDerivAt_prodMk_left x t
  have h2 := ((φ.contDiff.differentiable (by simp) (x, t)).hasFDerivAt).comp x h1
  rw [Distributions.lineDeriv_testFunction_apply]
  exact congrArg (fun L : E →L[ℝ] ℝ => L v) h2.fderiv

lemma lapx_apply (x : E) (t : ℝ) : lapx φ (x, t) = (Δ fun x : E => φ (x, t)) x := by
  rw [Laplace.laplacian_eq_sum (contDiff_slice φ t), lapx, sum_apply]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp only [fderiv_slice]

lemma hasDerivAt_time (x : E) (t : ℝ) : HasDerivAt (fun t => φ (x, t))
    ((∂_{((0, 1) : E × ℝ)} φ : 𝓓((⊤ : Opens (E × ℝ)), ℝ)) (x, t)) t := by
  rw [Distributions.lineDeriv_testFunction_apply]
  exact ((φ.contDiff.differentiable (by simp) (x, t)).hasFDerivAt).comp_hasDerivAt t
    ((hasDerivAt_const t x).prodMk (hasDerivAt_id t))

/-- For `δ > 0`: `∫∫_{t > δ} G (∂ₜφ + Δφ) = -∫ G_δ(x) φ(x, δ) dx`. -/
lemma integral_above {δ : ℝ} (hδ : 0 < δ) :
    ∫ p in above E δ, heatKernel p.2 p.1 *
      ((∂_{((0, 1) : E × ℝ)} φ : 𝓓((⊤ : Opens (E × ℝ)), ℝ)) p + lapx φ p) =
      -∫ x : E, heatKernel δ x * φ (x, δ) := by
  set T : 𝓓((⊤ : Opens (E × ℝ)), ℝ) := ∂_{((0, 1) : E × ℝ)} φ
  have i1 := integrableOn_above (continuousOn_kernel (E := E)) T.contDiff.continuous
    T.hasCompactSupport hδ
  have i2 := integrableOn_above (continuousOn_kernel (E := E)) (lapx φ).contDiff.continuous
    (lapx φ).hasCompactSupport hδ
  have i3 := integrableOn_above (continuousOn_heatDt (E := E)) φ.contDiff.continuous
    φ.hasCompactSupport hδ
  have h1 : ∫ p in above E δ, heatKernel p.2 p.1 * lapx φ p =
      ∫ p in above E δ, heatDt p * φ p := by
    rw [IntegrableOn, restrict_above] at i2 i3
    rw [restrict_above, integral_prod_symm _ i2, integral_prod_symm _ i3]
    refine setIntegral_congr_fun measurableSet_Ioi fun t ht => ?_
    have ht0 : 0 < t := hδ.trans ht
    simp only [lapx_apply]
    rw [integral_mul_laplacian ((contDiff_heatKernel t).of_le (by simp)) (contDiff_slice φ t)
      (hasCompactSupport_slice φ t)]
    refine integral_congr_ae (ae_of_all _ fun x => ?_)
    simp only [heatDt]
    rw [(heatKernel_solves ht0 x).unique (hasDerivAt_heatKernel ht0 x)]
  simp only [mul_add]
  rw [integral_add i1 i2, h1, ← integral_add i1 i3]
  have i4 : Integrable (fun p : E × ℝ => heatKernel p.2 p.1 * T p + heatDt p * φ p)
      ((volume : Measure E).prod ((volume : Measure ℝ).restrict (Ioi δ))) := by
    rw [← restrict_above]; exact i1.add i3
  rw [restrict_above]
  rw [integral_prod _ i4, ← integral_neg]
  refine integral_congr_ae ?_
  filter_upwards [i4.prod_right_ae] with x hx
  have hlim : Tendsto (fun t => heatKernel t x * φ (x, t)) atTop (𝓝 0) := by
    obtain ⟨R, hR⟩ := φ.hasCompactSupport.isCompact.isBounded.subset_closedBall (0 : E × ℝ)
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [eventually_gt_atTop R] with t ht
    have : φ (x, t) = 0 := by
      by_contra h0
      have := hR (subset_tsupport _ h0)
      rw [mem_closedBall_zero_iff, Prod.norm_def] at this
      exact absurd ((le_abs_self t).trans ((le_max_right _ _).trans this)) (not_le.2 ht)
    rw [this, mul_zero]
  have h := integral_Ioi_of_hasDerivAt_of_tendsto' (a := δ)
    (f := fun t => heatKernel t x * φ (x, t))
    (f' := fun t => heatKernel t x * T (x, t) + heatDt (x, t) * φ (x, t)) (fun t ht => ?_) hx hlim
  · rw [zero_sub] at h; exact h
  · have ht0 : 0 < t := lt_of_lt_of_le hδ ht
    refine ((hasDerivAt_heatKernel ht0 x).mul (hasDerivAt_time φ x t)).congr_deriv ?_
    simp only [heatDt, T]; ring

/-- `∫ G_δ(x) φ(x, δ) dx → φ(0, 0)` as `δ → 0⁺`. -/
lemma tendsto_slice : Tendsto (fun δ : ℝ => ∫ x : E, heatKernel δ x * φ (x, δ)) (𝓝[>] 0)
    (𝓝 (φ 0)) := by
  have hφ := φ.contDiff.continuous
  obtain ⟨M, hM⟩ := hφ.bounded_above_of_compact_support φ.hasCompactSupport
  have hi : Integrable (heatKernel (E := E) 1) :=
    (integrable_gauss (E := E) (b := (4 * 1)⁻¹) (by norm_num)).const_mul _
  have h1 : Tendsto (fun δ : ℝ => ∫ w : E, heatKernel 1 w * φ (0 - √δ • w, δ)) (𝓝[>] 0)
      (𝓝 (∫ w : E, heatKernel 1 w * φ 0)) := by
    refine tendsto_integral_filter_of_dominated_convergence (fun w => heatKernel 1 w * M) ?_ ?_
      (hi.mul_const M) ?_
    · exact Eventually.of_forall fun δ => hi.1.mul
        (by fun_prop : Continuous fun w : E => φ (0 - √δ • w, δ)).aestronglyMeasurable
    · refine Eventually.of_forall fun δ => ae_of_all _ fun w => ?_
      rw [norm_mul, Real.norm_of_nonneg (heatKernel_pos one_pos w).le]
      exact mul_le_mul_of_nonneg_left (hM _) (heatKernel_pos one_pos w).le
    · refine ae_of_all _ fun w => Tendsto.const_mul _ ?_
      have h2 := (by fun_prop : Continuous fun δ : ℝ => φ ((0 - √δ • w, δ) : E × ℝ)).tendsto 0
      rw [Real.sqrt_zero, zero_smul, sub_zero] at h2
      exact h2.mono_left nhdsWithin_le_nhds
  rw [integral_mul_const, integral_heatKernel one_pos, one_mul] at h1
  refine h1.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with δ hδ
  rw [← heatSolution_eq (fun x : E => φ (x, δ)) 0 hδ, heatSolution, conv]
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  simp [heatKernel]

/-- `⟨(∂ₜ - Δₓ) S, φ⟩ = -⟨S, ∂ₜφ + Δₓφ⟩`. -/
lemma heatOp_apply (S : 𝓓'((⊤ : Opens (E × ℝ)), ℝ)) :
    (∂_{((0, 1) : E × ℝ)} S - ∑ i, ∂_{((stdOrthonormalBasis ℝ E i, 0) : E × ℝ)}
      (∂_{((stdOrthonormalBasis ℝ E i, 0) : E × ℝ)} S)) φ =
      -S (∂_{((0, 1) : E × ℝ)} φ + lapx φ) := by
  have h2 : ∀ v : E × ℝ, (∂_{v} (∂_{v} S)) φ = S (∂_{v} (∂_{v} φ)) := fun v => by
    rw [Distribution.lineDerivOp_apply_apply, Distribution.lineDerivOp_apply_apply, map_neg,
      lineDerivOp_neg, map_neg, neg_neg]
  rw [sub_apply, sum_apply, Distribution.lineDerivOp_apply_apply, map_neg, map_add, lapx, map_sum]
  simp only [h2]
  exact (neg_add' _ _).symm

lemma tendsto_integral_above {F : E × ℝ → ℝ} (hi : Integrable F)
    (h0 : ∀ p, ¬ 0 < p.2 → F p = 0) :
    Tendsto (fun δ : ℝ => ∫ p in above E δ, F p) (𝓝[>] 0) (𝓝 (∫ p, F p)) := by
  simp only [← integral_indicator (measurableSet_above _)]
  refine tendsto_integral_filter_of_dominated_convergence (fun p => ‖F p‖) ?_ ?_ hi.norm ?_
  · exact Eventually.of_forall fun δ => hi.1.indicator (measurableSet_above δ)
  · exact Eventually.of_forall fun δ => ae_of_all _ fun p => norm_indicator_le_norm_self _ _
  · refine ae_of_all _ fun p => tendsto_const_nhds.congr' ?_
    by_cases hp : 0 < p.2
    · filter_upwards [Ioo_mem_nhdsGT hp] with δ hδ
      exact (indicator_of_mem (show p ∈ above E δ from ⟨trivial, hδ.2⟩) _).symm
    · refine Eventually.of_forall fun δ => ?_
      by_cases h : p ∈ above E δ <;> simp [h, h0 p hp]

/-- Entry 132: `∫∫ F (∂ₜφ + Δₓφ) dx dt = -φ(0, 0)` for every test function `φ`. -/
lemma integral_heatFund :
    ∫ p : E × ℝ, heatFund p *
      (∂_{((0, 1) : E × ℝ)} φ + lapx φ : 𝓓((⊤ : Opens (E × ℝ)), ℝ)) p = -φ 0 := by
  set ψ : 𝓓((⊤ : Opens (E × ℝ)), ℝ) := ∂_{((0, 1) : E × ℝ)} φ + lapx φ with hψ
  have hi : Integrable fun p => heatFund p * ψ p :=
    locallyIntegrable_heatFund.integrable_smul_right_of_hasCompactSupport ψ.contDiff.continuous
      ψ.hasCompactSupport
  refine tendsto_nhds_unique (tendsto_integral_above hi fun p hp => ?_)
    ((tendsto_slice φ).neg.congr' ?_)
  · have : heatFund p = 0 := ite_eq_right hp
    rw [this, zero_mul]
  · filter_upwards [self_mem_nhdsWithin] with δ hδ
    rw [← integral_above φ hδ]
    refine setIntegral_congr_fun (measurableSet_above δ) fun p hp => ?_
    have hp0 : 0 < p.2 := lt_trans hδ hp.2
    have h1 : heatFund p = heatKernel p.2 p.1 := ite_eq_left hp0
    simp only [h1, hψ, add_apply]

/-- Entry 132, the **fundamental solution of the heat operator**: on a Euclidean space `E` of any
dimension, the function equal to the heat kernel `G_t(x)` for `t > 0` and to `0` for `t ≤ 0`
satisfies `(∂ₜ - Δₓ) F = δ₀` in `𝓓'(E × ℝ)`. Here `Δₓ = ∑ᵢ ∂ᵢ²` over an orthonormal basis of
`E`. -/
theorem heat_fundamental :
    ∂_{((0, 1) : E × ℝ)} (Distribution.ofFun (⊤ : Opens (E × ℝ)) heatFund volume ⊤) -
      ∑ i, ∂_{((stdOrthonormalBasis ℝ E i, 0) : E × ℝ)}
        (∂_{((stdOrthonormalBasis ℝ E i, 0) : E × ℝ)}
          (Distribution.ofFun (⊤ : Opens (E × ℝ)) heatFund volume ⊤)) =
      Distribution.delta 0 := by
  have hloc : LocallyIntegrableOn (heatFund (E := E)) ((⊤ : Opens (E × ℝ)) : Set (E × ℝ)) :=
    locallyIntegrable_heatFund.locallyIntegrableOn _
  ext φ
  have h1 := heatOp_apply φ (Distribution.ofFun (⊤ : Opens (E × ℝ)) heatFund volume ⊤)
  have h2 := Distribution.ofFun_apply (n := ⊤) (φ := ∂_{((0, 1) : E × ℝ)} φ + lapx φ) hloc
  have h3 : ∫ p : E × ℝ, (∂_{((0, 1) : E × ℝ)} φ + lapx φ : 𝓓((⊤ : Opens (E × ℝ)), ℝ)) p •
      heatFund p = -φ 0 := by
    rw [← integral_heatFund φ]
    exact integral_congr_ae (ae_of_all _ fun p => mul_comm _ _)
  refine h1.trans ?_
  rw [h2, h3, neg_neg, Distribution.delta_apply]

end Undergrad.Heat
