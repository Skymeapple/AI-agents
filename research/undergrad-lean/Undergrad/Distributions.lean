import Mathlib

/-!
# Test functions and distributions on `ℝᵈ`

Entries 111, 112, 116, 117 and 118 of the undergraduate list.
`𝓓(Ω, ℝ)` and `𝓓'(Ω, ℝ)` are Mathlib's spaces of test functions and distributions.
-/

open MeasureTheory Filter Topology Set TopologicalSpace
open scoped Distributions ENNReal NNReal ContDiff
open LineDeriv

namespace Undergrad.Distributions

section PartitionOfUnity

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

/-- Entry 111, **partition of unity in `𝓓`**: if a compact `K ⊆ ℝᵈ` is covered by finitely many
open sets `Ω i`, there are test functions `φ i ∈ 𝓓(Ω i)` with values in `[0, 1]`, of sum at most `1`
everywhere and equal to `1` on `K`. -/
theorem exists_partitionOfUnity {ι : Type*} [Fintype ι] {K : Set E} (hK : IsCompact K)
    (Ω : ι → Opens E) (hcover : K ⊆ ⋃ i, (Ω i : Set E)) :
    ∃ φ : (i : ι) → 𝓓(Ω i, ℝ), (∀ i x, φ i x ∈ Icc (0 : ℝ) 1) ∧ (∀ x, ∑ i, φ i x ≤ 1) ∧
      ∀ x ∈ K, ∑ i, φ i x = 1 := by
  obtain ⟨R, hR⟩ := hK.isBounded.subset_ball (0 : E)
  obtain ⟨f, hf⟩ := SmoothPartitionOfUnity.exists_isSubordinate (modelWithCornersSelf ℝ E)
    hK.isClosed (fun i => (Ω i : Set E) ∩ Metric.ball 0 R)
    (fun i => (Ω i).isOpen.inter Metric.isOpen_ball)
    (fun x hx => by
      obtain ⟨i, hi⟩ := mem_iUnion.1 (hcover hx)
      exact mem_iUnion.2 ⟨i, hi, hR hx⟩)
  refine ⟨fun i => ⟨f i, (f i).contMDiff.contDiff,
    (isCompact_closedBall (0 : E) R).of_isClosed_subset (isClosed_tsupport _)
      (((hf i).trans inter_subset_right).trans Metric.ball_subset_closedBall),
    (hf i).trans inter_subset_left⟩, fun i x => ⟨f.nonneg i x, f.le_one i x⟩, fun x => ?_,
    fun x hx => ?_⟩
  · have := f.sum_le_one x
    rwa [finsum_eq_sum_of_fintype] at this
  · have := f.sum_eq_one hx
    rwa [finsum_eq_sum_of_fintype] at this

end PartitionOfUnity

section Density

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] (μ : Measure E) [μ.IsAddHaarMeasure]

/-- Entry 112: every probability density `f` on `ℝᵈ` is a limit in `L¹` of probability densities
that are test functions. -/
theorem exists_testFunction_density_approx {f : E → ℝ} (hf0 : 0 ≤ᵐ[μ] f) (hfi : Integrable f μ)
    (hf1 : ∫ x, f x ∂μ = 1) {ε : ℝ} (hε : 0 < ε) :
    ∃ g : 𝓓((⊤ : Opens E), ℝ), (∀ x, 0 ≤ g x) ∧ ∫ x, g x ∂μ = 1 ∧ ∫ x, |f x - g x| ∂μ < ε := by
  have hsq : ∀ᵐ x ∂μ, √(f x) ^ 2 = f x := by
    filter_upwards [hf0] with x hx using Real.sq_sqrt hx
  have hmem : MemLp (fun x => √(f x)) 2 μ := by
    rw [memLp_two_iff_integrable_sq
      (Real.continuous_sqrt.comp_aestronglyMeasurable hfi.aestronglyMeasurable)]
    exact hfi.congr (hsq.mono fun x hx => hx.symm)
  set u : Lp ℝ 2 μ := hmem.toLp
  have hnorm : ∀ v : Lp ℝ 2 μ, ‖v‖ ^ 2 = ∫ x, v x ^ 2 ∂μ := fun v => by
    rw [← real_inner_self_eq_norm_sq, L2.inner_def]
    exact integral_congr_ae (ae_of_all _ fun x => by simp [sq])
  have hu : ‖u‖ = 1 := by
    have : ‖u‖ ^ 2 = 1 := by
      rw [hnorm, ← hf1]
      refine integral_congr_ae ?_
      filter_upwards [hmem.coeFn_toLp, hsq] with x h1 h2
      rw [h1, h2]
    nlinarith [norm_nonneg u]
  -- a smooth, compactly supported, normalised approximation of `√f` in `L²`
  have hcont : ContinuousAt (fun v : Lp ℝ 2 μ => ‖v‖⁻¹ • v) u :=
    (continuousAt_id.norm.inv₀ (by simp [hu])).smul continuousAt_id
  have hnhds : ∀ᶠ v in 𝓝 u, dist (‖v‖⁻¹ • v) u < ε / 2 ∧ v ≠ 0 := by
    have h1 : ∀ᶠ v in 𝓝 u, dist (‖v‖⁻¹ • v) (‖u‖⁻¹ • u) < ε / 2 :=
      hcont (Metric.ball_mem_nhds _ (half_pos hε))
    have h2 : ∀ᶠ v in 𝓝 u, v ≠ 0 := isOpen_ne.mem_nhds (by rintro h; simp [h] at hu)
    filter_upwards [h1, h2] with v hv hv'
    exact ⟨by simpa [hu] using hv, hv'⟩
  have hdense : Dense {f : Lp ℝ 2 μ | ∃ g : E → ℝ, f =ᵐ[μ] g ∧ HasCompactSupport g ∧
      ContDiff ℝ ∞ g} := Lp.dense_hasCompactSupport_contDiff (by simp)
  obtain ⟨v, ⟨g, hvg, hgc, hgs⟩, ⟨hv, hv0⟩⟩ := hdense.inter_nhds_nonempty hnhds
  set w : Lp ℝ 2 μ := ‖v‖⁻¹ • v with hw
  have hw1 : ‖w‖ = 1 := by
    rw [hw, norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.2 hv0)]
  have hwg : ∀ᵐ x ∂μ, w x = ‖v‖⁻¹ * g x := by
    filter_upwards [Lp.coeFn_smul ‖v‖⁻¹ v, hvg] with x h1 h2
    rw [hw, h1, Pi.smul_apply, h2, smul_eq_mul]
  refine ⟨⟨fun x => (‖v‖⁻¹ * g x) ^ 2, by fun_prop, ?_, by simp⟩, fun x => ?_, ?_, ?_⟩
  · refine hgc.mono fun x hx hx' => hx ?_
    simp [hx']
  · exact sq_nonneg _
  · calc ∫ x, (‖v‖⁻¹ * g x) ^ 2 ∂μ = ∫ x, w x ^ 2 ∂μ :=
          integral_congr_ae (hwg.mono fun x hx => by simp only [hx])
      _ = 1 := by rw [← hnorm, hw1]; norm_num
  · calc ∫ x, |f x - (‖v‖⁻¹ * g x) ^ 2| ∂μ = ∫ x, inner ℝ (|u - w| x) (|u + w| x) ∂μ := by
          refine integral_congr_ae ?_
          filter_upwards [hwg, hsq, hmem.coeFn_toLp, Lp.coeFn_abs (u - w), Lp.coeFn_abs (u + w),
            Lp.coeFn_sub u w, Lp.coeFn_add u w] with x h1 h2 h3 h4 h5 h6 h7
          have h3' : u x = √(f x) := h3
          rw [h4, h5, h6, h7, Pi.sub_apply, Pi.add_apply, h3', h1]
          simp only [RCLike.inner_apply, conj_trivial, ← abs_mul]
          congr 1
          linear_combination -h2
      _ = inner ℝ |u - w| |u + w| := (L2.inner_def _ _).symm
      _ ≤ ‖|u - w|‖ * ‖|u + w|‖ := real_inner_le_norm _ _
      _ = ‖u - w‖ * ‖u + w‖ := by rw [norm_abs_eq_norm, norm_abs_eq_norm]
      _ ≤ ‖u - w‖ * 2 := by
          gcongr
          exact (norm_add_le _ _).trans (by rw [hu, hw1]; norm_num)
      _ < ε := by
          rw [dist_eq_norm, norm_sub_rev] at hv
          linarith

end Density

section Dirac

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {Ω : Opens E}

lemma lineDeriv_testFunction_apply (v x : E) (φ : 𝓓(Ω, ℝ)) : (∂_{v} φ) x = fderiv ℝ φ x v := by
  rw [TestFunction.lineDerivOp_eq_lineDerivCLM ℝ, TestFunction.lineDerivCLM_apply_of_le (by simp)]
  exact ((φ.contDiff.differentiable (by simp)) x).lineDeriv_eq_fderiv

/-- Entry 116, **derivative of the Dirac mass**: `⟨∂ᵥ δₓ, φ⟩ = -∂ᵥφ(x)`. -/
theorem lineDeriv_delta_apply (x v : E) (φ : 𝓓(Ω, ℝ)) :
    (∂_{v} (Distribution.delta x : 𝓓'(Ω, ℝ))) φ = - fderiv ℝ φ x v := by
  rw [Distribution.lineDerivOp_apply_apply, map_neg, Distribution.delta_apply,
    lineDeriv_testFunction_apply]

lemma lineDeriv_comm (v w : E) (φ : 𝓓(Ω, ℝ)) : ∂_{v} (∂_{w} φ) = ∂_{w} (∂_{v} φ) := by
  have key : ∀ (v w x : E), (∂_{v} (∂_{w} φ)) x = fderiv ℝ (fderiv ℝ φ) x v w := by
    intro v w x
    have h1 : ((∂_{w} φ : 𝓓(Ω, ℝ)) : E → ℝ) = fun y => fderiv ℝ φ y w :=
      funext fun y => lineDeriv_testFunction_apply w y φ
    have h2 : DifferentiableAt ℝ (fderiv ℝ φ) x :=
      ((φ.contDiff.fderiv_right (m := 1) (by simp)).differentiable (by simp)) x
    rw [lineDeriv_testFunction_apply, h1, fderiv_clm_apply h2 (by fun_prop)]
    simp
  ext x
  rw [key, key]
  exact (φ.contDiff.contDiffAt.isSymmSndFDerivAt (by simp)) v w

lemma iteratedLineDeriv_lineDeriv_comm {n : ℕ} (m : Fin n → E) (v : E) (φ : 𝓓(Ω, ℝ)) :
    ∂^{m} (∂_{v} φ) = ∂_{v} (∂^{m} φ) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [iteratedLineDerivOp_succ_left, iteratedLineDerivOp_succ_left, ih, lineDeriv_comm]

/-- Transposition of iterated derivatives: `⟨∂ᵐT, φ⟩ = (-1)ⁿ ⟨T, ∂ᵐφ⟩`. -/
theorem iteratedLineDeriv_apply {n : ℕ} (m : Fin n → E) (T : 𝓓'(Ω, ℝ)) (φ : 𝓓(Ω, ℝ)) :
    (∂^{m} T) φ = (-1) ^ n * T (∂^{m} φ) := by
  induction n generalizing φ with
  | zero => simp
  | succ n ih =>
    rw [iteratedLineDerivOp_succ_left, Distribution.lineDerivOp_apply_apply, ih,
      iteratedLineDerivOp_neg, iteratedLineDeriv_lineDeriv_comm, map_neg,
      ← iteratedLineDerivOp_succ_left]
    ring

lemma iteratedLineDeriv_testFunction_apply {n : ℕ} (m : Fin n → E) (φ : 𝓓(Ω, ℝ)) (x : E) :
    (∂^{m} φ) x = iteratedFDeriv ℝ n φ x m := by
  induction n generalizing x with
  | zero => simp
  | succ n ih =>
    rw [iteratedLineDerivOp_succ_left, iteratedFDeriv_succ_apply_left,
      ← fderiv_continuousMultilinear_apply_const_apply, lineDeriv_testFunction_apply]
    · simp only [← ih]
    · exact φ.contDiff.differentiable_iteratedFDeriv (mod_cast ENat.natCast_lt_top n) x

/-- Entry 116, **higher derivatives of the Dirac mass**:
`⟨∂_{v₁} ⋯ ∂_{vₙ} δₓ, φ⟩ = (-1)ⁿ Dⁿφ(x)(v₁, …, vₙ)`. -/
theorem iteratedLineDeriv_delta_apply (x : E) {n : ℕ} (v : Fin n → E) (φ : 𝓓(Ω, ℝ)) :
    (∂^{v} (Distribution.delta x : 𝓓'(Ω, ℝ))) φ = (-1) ^ n * iteratedFDeriv ℝ n φ x v := by
  rw [iteratedLineDeriv_apply, Distribution.delta_apply, iteratedLineDeriv_testFunction_apply]

end Dirac

/-- The Heaviside function, the indicator of `(0, ∞)`. -/
noncomputable def heaviside : ℝ → ℝ := indicator (Ioi 0) 1

lemma locallyIntegrable_heaviside : LocallyIntegrable heaviside volume :=
  (locallyIntegrable_const (1 : ℝ)).indicator measurableSet_Ioi

lemma deriv_testFunction_apply {Ω : Opens ℝ} (φ : 𝓓(Ω, ℝ)) (x : ℝ) :
    (∂_{(1 : ℝ)} φ) x = deriv φ x := by
  rw [lineDeriv_testFunction_apply, fderiv_eq_smul_deriv]; simp

/-- Entry 117: **the derivative of the Heaviside function is the Dirac mass at `0`**, in
`𝓓'(ℝ)`. -/
theorem deriv_heaviside :
    ∂_{(1 : ℝ)} (Distribution.ofFun (⊤ : Opens ℝ) heaviside volume ⊤) = Distribution.delta 0 := by
  ext φ
  rw [Distribution.lineDerivOp_apply_apply, map_neg,
    Distribution.ofFun_apply (locallyIntegrable_heaviside.locallyIntegrableOn _),
    Distribution.delta_apply]
  have h : ∀ x, (∂_{(1 : ℝ)} φ) x • heaviside x = indicator (Ioi 0) (deriv φ) x := by
    intro x
    rw [deriv_testFunction_apply]
    by_cases hx : x ∈ Ioi (0 : ℝ) <;> simp [heaviside, hx]
  simp_rw [h]
  rw [integral_indicator measurableSet_Ioi,
    φ.hasCompactSupport.integral_Ioi_deriv_eq (φ.contDiff.of_le (by simp)), neg_neg]

section PrincipalValue

lemma locallyIntegrable_log : LocallyIntegrable Real.log volume := by
  intro x
  refine ⟨Icc (x - 1) (x + 1), Icc_mem_nhds (by linarith) (by linarith), ?_⟩
  have h : IntervalIntegrable Real.log volume (x - 1) (x + 1) := intervalIntegral.intervalIntegrable_log'
  rwa [intervalIntegrable_iff_integrableOn_Icc_of_le (by linarith)] at h

/-- Removing a shrinking symmetric neighbourhood of `0` does not change an integral in the limit. -/
lemma tendsto_setIntegral_abs_gt {f : ℝ → ℝ} (hf : Integrable f) :
    Tendsto (fun ε : ℝ => ∫ x in {x : ℝ | ε < |x|}, f x) (𝓝[>] 0) (𝓝 (∫ x, f x)) := by
  have hm : ∀ ε : ℝ, MeasurableSet {x : ℝ | ε < |x|} := fun ε =>
    measurableSet_lt measurable_const measurable_norm
  simp_rw [← integral_indicator (hm _)]
  refine tendsto_integral_filter_of_dominated_convergence (fun x => ‖f x‖) ?_ ?_ hf.norm ?_
  · exact Eventually.of_forall fun ε => hf.aestronglyMeasurable.indicator (hm ε)
  · exact Eventually.of_forall fun ε => ae_of_all _ fun x => norm_indicator_le_norm_self _ _
  · filter_upwards [compl_mem_ae_iff.2 (measure_singleton (0 : ℝ))] with x hx
    refine tendsto_const_nhds.congr' ?_
    have : (0 : ℝ) < |x| := abs_pos.2 hx
    filter_upwards [nhdsWithin_le_nhds (gt_mem_nhds this)] with ε hε
    exact (indicator_of_mem (s := {x : ℝ | ε < |x|}) hε _).symm

/-- Entry 118: the distribution **`pv (1/x)`** on `ℝ`, here constructed as the derivative of the
locally integrable function `log |x|` (`Real.log x = log |x|`). That it is the Cauchy principal
value of `1/x` is `tendsto_cauchyPV`. -/
noncomputable def cauchyPV : 𝓓'((⊤ : Opens ℝ), ℝ) :=
  ∂_{(1 : ℝ)} (Distribution.ofFun ⊤ Real.log volume ⊤)

lemma integrable_deriv_mul_log (φ : 𝓓((⊤ : Opens ℝ), ℝ)) :
    Integrable (fun x => deriv φ x * Real.log x) := by
  have := (∂_{(1 : ℝ)} φ).integrable_smul (locallyIntegrable_log.locallyIntegrableOn _)
  simpa only [deriv_testFunction_apply, smul_eq_mul] using this

lemma cauchyPV_apply (φ : 𝓓((⊤ : Opens ℝ), ℝ)) :
    cauchyPV φ = -∫ x, deriv φ x * Real.log x := by
  rw [cauchyPV, Distribution.lineDerivOp_apply_apply, map_neg,
    Distribution.ofFun_apply (locallyIntegrable_log.locallyIntegrableOn _)]
  simp only [deriv_testFunction_apply, smul_eq_mul]

lemma setIntegral_div_eq (φ : 𝓓((⊤ : Opens ℝ), ℝ)) {ε : ℝ} (hε : 0 < ε) :
    ∫ x in {x : ℝ | ε < |x|}, φ x / x =
      (φ (-ε) - φ ε) * Real.log ε - ∫ x in {x : ℝ | ε < |x|}, deriv φ x * Real.log x := by
  have hset : {x : ℝ | ε < |x|} = Iio (-ε) ∪ Ioi ε := by
    ext x; simp only [mem_ofPred_eq, lt_abs, mem_union, mem_Iio, mem_Ioi]
    constructor <;> rintro (h | h)
    · exact Or.inr h
    · left; linarith
    · right; linarith
    · exact Or.inl h
  have hd : Disjoint (Iio (-ε)) (Ioi ε) :=
    disjoint_left.2 fun x hx hx' => by simp only [mem_Iio, mem_Ioi] at hx hx'; linarith
  have hφd : ∀ x, HasDerivAt φ (deriv φ x) x := fun x =>
    ((φ.contDiff.differentiable (by simp)) x).hasDerivAt
  have hint : IntegrableOn (fun x => φ x / x) {x : ℝ | ε < |x|} := by
    have h1 : Integrable φ := φ.contDiff.continuous.integrable_of_hasCompactSupport
      φ.hasCompactSupport
    refine (h1.norm.const_mul ε⁻¹).integrableOn.mono'
      (h1.aestronglyMeasurable.restrict.div₀ aestronglyMeasurable_id) ?_
    have hm : MeasurableSet {x : ℝ | ε < |x|} := measurableSet_lt measurable_const measurable_norm
    refine (ae_restrict_iff' hm).2 (ae_of_all _ fun x hx => ?_)
    have hx' : ε < |x| := hx
    rw [norm_div, div_eq_inv_mul, Real.norm_eq_abs x]
    gcongr
  have hint' := (integrable_deriv_mul_log φ).integrableOn (s := {x : ℝ | ε < |x|})
  have hφ0 : ∀ l : Filter ℝ, l ≤ cocompact ℝ → Tendsto ((φ : ℝ → ℝ) * Real.log) l (𝓝 0) := by
    intro l hl
    have h2 := φ.hasCompactSupport
    rw [hasCompactSupport_iff_eventuallyEq, coclosedCompact_eq_cocompact] at h2
    refine (tendsto_congr' ?_).2 tendsto_const_nhds
    filter_upwards [h2.filter_mono hl] with x hx
    simp [hx]
  rw [hset] at hint hint' ⊢
  rw [setIntegral_union hd measurableSet_Ioi hint.left_of_union hint.right_of_union,
    setIntegral_union hd measurableSet_Ioi hint'.left_of_union hint'.right_of_union,
    ← integral_Iic_eq_integral_Iio, ← integral_Iic_eq_integral_Iio]
  have hc : ∀ a : ℝ, a ≠ 0 → Tendsto ((φ : ℝ → ℝ) * Real.log) (𝓝 a) (𝓝 (φ a * Real.log a)) :=
    fun a ha => (φ.contDiff.continuous.tendsto a).mul (Real.continuousAt_log ha)
  have hR := integral_Ioi_mul_deriv_eq_deriv_mul (a := ε) (u := φ) (v := Real.log) (u' := deriv φ)
    (v' := fun x => x⁻¹) (fun x _ => hφd x)
    (fun x hx => Real.hasDerivAt_log (hε.trans hx).ne') hint.right_of_union
    hint'.right_of_union ((hc ε hε.ne').mono_left nhdsWithin_le_nhds) (hφ0 _ atTop_le_cocompact)
  have hL := integral_Iic_mul_deriv_eq_deriv_mul (a := -ε) (u := φ) (v := Real.log)
    (u' := deriv φ) (v' := fun x => x⁻¹) (fun x _ => hφd x)
    (fun x hx => Real.hasDerivAt_log (by simp only [mem_Iio] at hx; linarith))
    ((integrableOn_Iic_iff_integrableOn_Iio (by exact eNorm_ne_top)).2 hint.left_of_union)
    ((integrableOn_Iic_iff_integrableOn_Iio (by exact eNorm_ne_top)).2 hint'.left_of_union)
    ((hc (-ε) (by linarith)).mono_left nhdsWithin_le_nhds) (hφ0 _ atBot_le_cocompact)
  simp only [← div_eq_mul_inv, Real.log_neg_eq_log] at hR hL
  rw [hR, hL]
  ring

/-- Entry 118, **Cauchy principal value**: for every test function `φ`, the limit
`lim_{ε → 0⁺} ∫_{|x| > ε} φ(x)/x dx` exists and is the value at `φ` of the distribution
`cauchyPV`. In particular the limit defines a distribution. -/
theorem tendsto_cauchyPV (φ : 𝓓((⊤ : Opens ℝ), ℝ)) :
    Tendsto (fun ε : ℝ => ∫ x in {x : ℝ | ε < |x|}, φ x / x) (𝓝[>] 0) (𝓝 (cauchyPV φ)) := by
  have h1 := tendsto_setIntegral_abs_gt (integrable_deriv_mul_log φ)
  have h2 : Tendsto (fun ε : ℝ => (φ (-ε) - φ ε) * Real.log ε) (𝓝[>] 0) (𝓝 0) := by
    obtain ⟨C, hC⟩ := ContDiff.lipschitzWith_of_hasCompactSupport φ.hasCompactSupport φ.contDiff
      (by simp)
    have h0 : Tendsto (fun ε : ℝ => 2 * C * |Real.log ε * ε|) (𝓝[>] 0) (𝓝 0) := by
      have := (tendsto_log_mul_rpow_nhdsGT_zero one_pos).abs.const_mul (2 * (C : ℝ))
      simpa using this
    refine squeeze_zero_norm' ?_ h0
    filter_upwards [self_mem_nhdsWithin] with ε hε
    have hε' : (0 : ℝ) < ε := hε
    have := hC.dist_le_mul (-ε) ε
    rw [Real.dist_eq, Real.dist_eq, show -ε - ε = -(2 * ε) by ring, abs_neg,
      abs_of_pos (by positivity : 0 < 2 * ε)] at this
    rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs, abs_mul, abs_of_pos hε']
    calc _ ≤ (C * (2 * ε)) * |Real.log ε| := by gcongr
      _ = _ := by ring
  have h3 := h2.sub h1
  rw [zero_sub, ← cauchyPV_apply] at h3
  refine h3.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with ε hε
  exact (setIntegral_div_eq φ hε).symm

/-- Entry 118: `x · pv (1/x) = 1` in `𝓓'(ℝ)`. -/
theorem id_mul_cauchyPV :
    Distribution.smulLeftCLM ⊤ ℝ ⊤ (fun x : ℝ => x) cauchyPV =
      Distribution.ofFun ⊤ (fun _ : ℝ => (1 : ℝ)) volume ⊤ := by
  ext φ
  have hlim := tendsto_cauchyPV (TestFunction.smulLeftCLM ⊤ ℝ ⊤ (fun x : ℝ => x) φ)
  rw [Distribution.smulLeftCLM_apply_apply,
    Distribution.ofFun_apply ((locallyIntegrable_const (1 : ℝ)).locallyIntegrableOn _)]
  have hφ : Integrable φ := φ.contDiff.continuous.integrable_of_hasCompactSupport
    φ.hasCompactSupport
  refine tendsto_nhds_unique hlim ?_
  simp only [smul_eq_mul, mul_one]
  refine (tendsto_setIntegral_abs_gt hφ).congr' ?_
  filter_upwards [self_mem_nhdsWithin] with ε hε
  refine setIntegral_congr_fun (measurableSet_lt measurable_const measurable_norm) fun x hx => ?_
  have hx0 : x ≠ 0 := abs_pos.1 ((show (0 : ℝ) < ε from hε).trans hx)
  simp only [TestFunction.smulLeftCLM_apply_apply (g := fun x : ℝ => x) contDiff_id, smul_eq_mul]
  field_simp

end PrincipalValue

end Undergrad.Distributions
