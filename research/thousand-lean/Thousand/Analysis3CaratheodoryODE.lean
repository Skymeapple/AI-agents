import Thousand.AnalysisSchauder
import Mathlib.Topology.ContinuousMap.Bounded.ArzelaAscoli
import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.MeasureTheory.Function.AbsolutelyContinuous
import Mathlib.MeasureTheory.Function.SimpleFuncDense
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Integral.IntervalIntegral.LebesgueDifferentiationThm

/-! # Carathéodory's existence theorem

The integral operator `y ↦ x₀ + ∫ f (s, y s) ds` has a fixed point by Schauder's theorem; compactness comes from the
Arzelà-Ascoli theorem, with the primitive of the integrable bound as modulus of continuity. -/

open Set Metric Filter Topology MeasureTheory

namespace Thousand.CaratheodoryODE

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

/-- Superposition: if `f` is measurable in `t` and continuous in `x`, then `s ↦ f s (u s)` is measurable for continuous `u`. -/
lemma superposition [ProperSpace E] {f : ℝ → E → E} {J : Set ℝ} (hJ : MeasurableSet J) {B : Set E}
    (hcont : ∀ t ∈ J, ContinuousOn (f t) B)
    (hmeas : ∀ x ∈ B, AEStronglyMeasurable (fun t => f t x) (volume.restrict J))
    {u : ℝ → E} (hu : Continuous u) (huB : ∀ s, u s ∈ B) :
    AEStronglyMeasurable (fun s => f s (u s)) (volume.restrict J) := by
  borelize E
  have h0 : u 0 ∈ B := huB 0
  let φ : ℕ → SimpleFunc ℝ E := SimpleFunc.approxOn u hu.measurable B (u 0) h0
  have hφB : ∀ n s, φ n s ∈ B := fun n s => SimpleFunc.approxOn_mem hu.measurable h0 n s
  refine aestronglyMeasurable_of_tendsto_ae atTop (f := fun n s => f s (φ n s)) (fun n => ?_) ?_
  · have e : (fun s => f s (φ n s)) = ∑ x ∈ (φ n).range, (φ n ⁻¹' {x}).indicator fun s => f s x := by
      funext s
      rw [Finset.sum_apply, Finset.sum_eq_single_of_mem (φ n s) ((φ n).mem_range_self s)]
      · rw [indicator_of_mem]; rfl
      · intro x _ hx
        exact indicator_of_notMem (fun h : φ n s = x => hx h.symm) _
    rw [e]
    refine Finset.aestronglyMeasurable_sum _ fun x hx => ?_
    obtain ⟨s, rfl⟩ := SimpleFunc.mem_range.1 hx
    exact (hmeas _ (hφB n s)).indicator ((φ n).measurableSet_preimage _)
  · filter_upwards [ae_restrict_mem hJ] with s hs
    have h1 : Tendsto (fun n => φ n s) atTop (𝓝 (u s)) :=
      SimpleFunc.tendsto_approxOn hu.measurable h0 (subset_closure (huB s))
    exact (hcont s hs _ (huB s)).tendsto.comp (tendsto_nhdsWithin_iff.2 ⟨h1, Eventually.of_forall fun n => hφB n s⟩)

/-- Existence on `[t₀ - ε, t₀ + ε]` when the bound has integral at most `b` there. -/
lemma exists_solution {f : ℝ → E → E} {t₀ : ℝ} {x₀ : E} {b ε : ℝ} (hb : 0 ≤ b) (hε : 0 < ε)
    (hcont : ∀ t ∈ Icc (t₀ - ε) (t₀ + ε), ContinuousOn (f t) (closedBall x₀ b))
    (hmeas : ∀ x ∈ closedBall x₀ b, AEStronglyMeasurable (fun t => f t x) (volume.restrict (Icc (t₀ - ε) (t₀ + ε))))
    {m : ℝ → ℝ} (hm : Integrable m) (hm0 : ∀ t, 0 ≤ m t) (hmb : ∫ t in (t₀ - ε)..(t₀ + ε), m t ≤ b)
    (hbound : ∀ t ∈ Icc (t₀ - ε) (t₀ + ε), ∀ x ∈ closedBall x₀ b, ‖f t x‖ ≤ m t) :
    ∃ y : ℝ → E, (∀ t ∈ Icc (t₀ - ε) (t₀ + ε), y t ∈ closedBall x₀ b) ∧
      AbsolutelyContinuousOnInterval y (t₀ - ε) (t₀ + ε) ∧
      (∀ᵐ t, t ∈ Icc (t₀ - ε) (t₀ + ε) → HasDerivAt y (f t (y t)) t) ∧
      ∀ t ∈ Icc (t₀ - ε) (t₀ + ε), y t = x₀ + ∫ s in t₀..t, f s (y s) := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  have hle : t₀ - ε ≤ t₀ + ε := by linarith
  let I := Icc (t₀ - ε) (t₀ + ε)
  let π : ℝ → I := projIcc (t₀ - ε) (t₀ + ε) hle
  have hπ : Continuous π := continuous_projIcc
  have ht₀ : t₀ ∈ I := ⟨by linarith, by linarith⟩
  -- the primitive of the bound
  let P : ℝ → ℝ := fun t => ∫ s in t₀..t, m s
  have hmi : ∀ a b, IntervalIntegrable m volume a b := fun a b => hm.intervalIntegrable
  have hPc : Continuous P := intervalIntegral.continuous_primitive hmi t₀
  have hPd : ∀ s t, P s - P t = ∫ r in t..s, m r := fun s t => intervalIntegral.integral_interval_sub_left (hmi _ _) (hmi _ _)
  have hPmono : Monotone P := fun s t hst => by
    rw [← sub_nonneg, hPd]; exact intervalIntegral.integral_nonneg hst fun r _ => hm0 r
  have hP0 : P t₀ = 0 := intervalIntegral.integral_same
  have hPb : ∀ t : I, |P t| ≤ b := fun t => by
    have h1 : P (t₀ + ε) - P (t₀ - ε) ≤ b := by rw [hPd]; exact hmb
    have h2 := hPmono t.2.1
    have h3 := hPmono t.2.2
    have h4 := hPmono ht₀.1
    have h5 := hPmono ht₀.2
    rw [abs_le]; constructor <;> linarith
  -- the integral operator, on maps with values in the ball
  let K : Set C(I, E) := {u | (∀ t, u t ∈ closedBall x₀ b) ∧ ∀ s t, ‖u s - u t‖ ≤ |P s - P t|}
  let h : C(I, E) → ℝ → E := fun u => I.indicator fun s => f s (u (π s))
  have hhI : ∀ u (s : I), h u s = f s (u s) := fun u s => by
    simp only [h, indicator_of_mem s.2, π, projIcc_val]
  have hhb : ∀ u ∈ K, ∀ s, ‖h u s‖ ≤ m s := fun u hu s => by
    by_cases hs : s ∈ I
    · rw [hhI u ⟨s, hs⟩]; exact hbound s hs _ (hu.1 _)
    · simp only [h, indicator_of_notMem hs, norm_zero]; exact hm0 s
  have hhi : ∀ u ∈ K, Integrable (h u) := fun u hu => by
    refine hm.mono' ?_ (Eventually.of_forall (hhb u hu))
    rw [aestronglyMeasurable_indicator_iff measurableSet_Icc]
    exact superposition measurableSet_Icc hcont hmeas (u := fun s => u (π s)) (u.continuous.comp hπ) fun s => hu.1 _
  have hint : ∀ u ∈ K, ∀ s t, ‖∫ r in t..s, h u r‖ ≤ |P s - P t| := fun u hu s t => by
    rw [hPd]
    exact intervalIntegral.norm_integral_le_abs_of_norm_le (Eventually.of_forall fun r => hhb u hu r) (hmi _ _)
  have hsub : ∀ u ∈ K, ∀ s t, (∫ r in t₀..s, h u r) - ∫ r in t₀..t, h u r = ∫ r in t..s, h u r := fun u hu s t =>
    intervalIntegral.integral_interval_sub_left (hhi u hu).intervalIntegrable (hhi u hu).intervalIntegrable
  classical
  let F : C(I, E) → C(I, E) := fun u => if hu : u ∈ K then ⟨fun t => x₀ + ∫ s in t₀..t, h u s,
    continuous_const.add ((intervalIntegral.continuous_primitive (fun _ _ => (hhi u hu).intervalIntegrable) t₀).comp
      continuous_subtype_val)⟩ else u
  have hFa : ∀ u ∈ K, ∀ t : I, F u t = x₀ + ∫ s in t₀..t, h u s := fun u hu t => by
    simp only [F, dif_pos hu]; rfl
  have hKcl : IsClosed K := by
    have e : K = (⋂ t, {u : C(I, E) | u t ∈ closedBall x₀ b}) ∩ ⋂ s, ⋂ t, {u : C(I, E) | ‖u s - u t‖ ≤ |P s - P t|} := by
      ext u; simp [K]
    rw [e]
    refine (isClosed_iInter fun t => isClosed_closedBall.preimage (ContinuousEvalConst.continuous_eval_const t)).inter
      (isClosed_iInter fun s => isClosed_iInter fun t => isClosed_le ?_ continuous_const)
    exact ((ContinuousEvalConst.continuous_eval_const s).sub (ContinuousEvalConst.continuous_eval_const t)).norm
  have hKconv : Convex ℝ K := by
    intro u hu v hv a c ha hc hac
    refine ⟨fun t => convex_closedBall x₀ b (hu.1 t) (hv.1 t) ha hc hac, fun s t => ?_⟩
    have h1 : (a • u + c • v) s - (a • u + c • v) t = a • (u s - u t) + c • (v s - v t) := by
      simp only [ContinuousMap.add_apply, ContinuousMap.smul_apply, smul_sub]; abel
    rw [h1]
    refine (norm_add_le _ _).trans ?_
    rw [norm_smul, norm_smul, Real.norm_of_nonneg ha, Real.norm_of_nonneg hc]
    calc _ ≤ a * |P s - P t| + c * |P s - P t| :=
          add_le_add (mul_le_mul_of_nonneg_left (hu.2 s t) ha) (mul_le_mul_of_nonneg_left (hv.2 s t) hc)
      _ = _ := by rw [← add_mul, hac, one_mul]
  have hKne : K.Nonempty := ⟨ContinuousMap.const _ x₀, fun t => by simpa using hb,
    fun s t => by simp⟩
  have hKc : IsCompact K := by
    have h1 := BoundedContinuousFunction.arzela_ascoli₂ (closedBall x₀ b) (isCompact_closedBall x₀ b)
      (ContinuousMap.equivBoundedOfCompact I E '' K)
      ((ContinuousMap.isometryEquivBoundedOfCompact I E).toHomeomorph.isClosed_image.2 hKcl)
      (by rintro _ t ⟨u, hu, rfl⟩; exact hu.1 t) (by
        intro t
        rw [Metric.equicontinuousAt_iff]
        intro η hη
        obtain ⟨δ, hδ, hδ'⟩ := Metric.continuousAt_iff.1 (hPc.comp (continuous_subtype_val (p := (· ∈ I)))).continuousAt η hη
        refine ⟨δ, hδ, fun s hs => ?_⟩
        rintro ⟨_, u, hu, rfl⟩
        rw [dist_eq_norm]
        have h2 := hδ' hs
        rw [dist_comm] at h2
        exact (hu.2 t s).trans_lt h2)
    have h2 := h1.image (ContinuousMap.isometryEquivBoundedOfCompact I E).symm.continuous
    have h3 : (ContinuousMap.isometryEquivBoundedOfCompact I E).symm ''
        (ContinuousMap.equivBoundedOfCompact I E '' K) = K := by
      rw [image_image]
      refine (image_congr fun u _ => ?_).trans (image_id K)
      exact (ContinuousMap.isometryEquivBoundedOfCompact I E).symm_apply_apply u
    rwa [h3] at h2
  have hmaps : MapsTo F K K := by
    intro u hu
    refine ⟨fun t => ?_, fun s t => ?_⟩
    · rw [mem_closedBall_iff_norm, hFa u hu, add_sub_cancel_left]
      refine (hint u hu t t₀).trans ?_
      rw [hP0, sub_zero]; exact hPb t
    · rw [hFa u hu, hFa u hu, add_sub_add_left_eq_sub, hsub u hu]
      exact hint u hu s t
  have hFc : ContinuousOn F K := by
    intro u hu
    refine tendsto_iff_seq_tendsto.2 fun v hv => ?_
    obtain ⟨hv1, hv2⟩ := tendsto_nhdsWithin_iff.1 hv
    have h1 : Tendsto (fun n => ∫ s, ‖h (v n) s - h u s‖) atTop (𝓝 (∫ _ : ℝ, (0 : ℝ))) := by
      refine tendsto_integral_filter_of_dominated_convergence (fun s => 2 * m s) ?_ ?_ (hm.const_mul 2) ?_
      · filter_upwards [hv2] with n hn using ((hhi _ hn).sub (hhi u hu)).norm.aestronglyMeasurable
      · filter_upwards [hv2] with n hn
        refine Eventually.of_forall fun s => ?_
        rw [norm_norm]
        exact (norm_sub_le _ _).trans (by linarith [hhb _ hn s, hhb u hu s])
      · refine Eventually.of_forall fun s => ?_
        rw [← tendsto_iff_norm_sub_tendsto_zero]
        by_cases hs : s ∈ I
        · simp only [fun w => hhI w ⟨s, hs⟩]
          refine (hcont s hs _ (hu.1 ⟨s, hs⟩)).tendsto.comp (tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩)
          · exact ((ContinuousEvalConst.continuous_eval_const (F := C(I, E)) (⟨s, hs⟩ : I)).tendsto u).comp hv1
          · filter_upwards [hv2] with n hn using hn.1 _
        · simp only [h, indicator_of_notMem hs]; exact tendsto_const_nhds
    rw [integral_zero] at h1
    rw [tendsto_iff_dist_tendsto_zero]
    refine squeeze_zero' (Eventually.of_forall fun _ => dist_nonneg) ?_ h1
    filter_upwards [hv2] with n hn
    refine (ContinuousMap.dist_le (integral_nonneg fun _ => norm_nonneg _)).2 fun t => ?_
    change dist (F (v n) t) (F u t) ≤ _
    rw [hFa _ hn, hFa u hu, dist_add_left, dist_eq_norm,
      ← intervalIntegral.integral_sub (hhi _ hn).intervalIntegrable (hhi u hu).intervalIntegrable]
    refine intervalIntegral.norm_integral_le_integral_norm_uIoc.trans ?_
    exact setIntegral_le_integral ((hhi _ hn).sub (hhi u hu)).norm (Eventually.of_forall fun _ => norm_nonneg _)
  obtain ⟨u, hu, hfix⟩ := Schauder.tikhonov hKc hKconv hKne hFc hmaps
  let y : ℝ → E := fun t => x₀ + ∫ s in t₀..t, h u s
  have hyu : ∀ t : I, y t = u t := fun t => by
    conv_rhs => rw [← hfix]
    exact (hFa u hu t).symm
  have hhy : ∀ t ∈ I, h u t = f t (y t) := fun t ht => by rw [hhI u ⟨t, ht⟩, hyu ⟨t, ht⟩]
  refine ⟨y, fun t ht => by rw [hyu ⟨t, ht⟩]; exact hu.1 _, ?_, ?_, fun t ht => ?_⟩
  · have hPac : AbsolutelyContinuousOnInterval P (t₀ - ε) (t₀ + ε) :=
      (hmi _ _).absolutelyContinuousOnInterval_intervalIntegral (by rw [uIcc_of_le hle]; exact ht₀)
    rw [absolutelyContinuousOnInterval_iff] at hPac ⊢
    intro η hη
    obtain ⟨δ, hδ, hδ'⟩ := hPac η hη
    refine ⟨δ, hδ, fun D hD hs => (Finset.sum_le_sum fun i _ => ?_).trans_lt (hδ' D hD hs)⟩
    rw [dist_add_left, dist_eq_norm, hsub u hu]
    exact hint u hu _ _
  · have h1 : IntervalIntegrable (h u) volume (t₀ - ε) (t₀ + ε) := (hhi u hu).intervalIntegrable
    filter_upwards [h1.ae_hasDerivAt_integral] with t ht htI
    have h2 := (ht (by rwa [uIcc_of_le hle]) t₀ (by rw [uIcc_of_le hle]; exact ht₀)).const_add x₀
    rw [hhy t htI] at h2; exact h2
  · change x₀ + _ = x₀ + _
    congr 1
    refine intervalIntegral.integral_congr fun s hs => hhy s ?_
    exact (ordConnected_Icc.uIcc_subset ht₀ ht) hs

/-- Q5037752, **Carathéodory's existence theorem**: on `R = {(t, x) : |t - t₀| ≤ a, |x - x₀| ≤ b}` (`x` in a
finite-dimensional real normed space) let `f t x` be continuous in `x` for each fixed `t` and measurable in `t` for each fixed
`x`, and let `|f t x| ≤ m t` on `R` with `m` Lebesgue integrable on `[t₀ - a, t₀ + a]`. Then for some `δ > 0` there is an
absolutely continuous `y` on `[t₀ - δ, t₀ + δ]` with graph in `R`, `y t₀ = x₀` and `y' t = f t (y t)` for almost every
`t`; moreover `y` satisfies the integral equation. -/
theorem caratheodory {f : ℝ → E → E} {t₀ : ℝ} {x₀ : E} {a b : ℝ} (ha : 0 < a) (hb : 0 < b)
    (hcont : ∀ t ∈ Icc (t₀ - a) (t₀ + a), ContinuousOn (f t) (closedBall x₀ b))
    (hmeas : ∀ x ∈ closedBall x₀ b, AEStronglyMeasurable (fun t => f t x) (volume.restrict (Icc (t₀ - a) (t₀ + a))))
    {m : ℝ → ℝ} (hm : IntegrableOn m (Icc (t₀ - a) (t₀ + a)))
    (hbound : ∀ t ∈ Icc (t₀ - a) (t₀ + a), ∀ x ∈ closedBall x₀ b, ‖f t x‖ ≤ m t) :
    ∃ δ > 0, δ ≤ a ∧ ∃ y : ℝ → E, y t₀ = x₀ ∧ (∀ t ∈ Icc (t₀ - δ) (t₀ + δ), y t ∈ closedBall x₀ b) ∧
      AbsolutelyContinuousOnInterval y (t₀ - δ) (t₀ + δ) ∧
      (∀ᵐ t, t ∈ Icc (t₀ - δ) (t₀ + δ) → HasDerivAt y (f t (y t)) t) ∧
      ∀ t ∈ Icc (t₀ - δ) (t₀ + δ), y t = x₀ + ∫ s in t₀..t, f s (y s) := by
  let m' : ℝ → ℝ := (Icc (t₀ - a) (t₀ + a)).indicator m
  have hm' : Integrable m' := (integrable_indicator_iff measurableSet_Icc).2 hm
  have hm0 : ∀ t, 0 ≤ m' t := fun t => indicator_nonneg (fun t ht =>
    (norm_nonneg _).trans (hbound t ht x₀ (mem_closedBall_self hb.le))) t
  have hP : Continuous fun t => ∫ s in t₀..t, m' s := intervalIntegral.continuous_primitive (fun _ _ => hm'.intervalIntegrable) t₀
  have hc : Continuous fun δ : ℝ => (∫ s in t₀..(t₀ + δ), m' s) - ∫ s in t₀..(t₀ - δ), m' s :=
    (hP.comp (by fun_prop : Continuous fun δ : ℝ => t₀ + δ)).sub (hP.comp (by fun_prop : Continuous fun δ : ℝ => t₀ - δ))
  have h1 : ∀ᶠ δ in 𝓝[>] (0 : ℝ), (∫ s in t₀..(t₀ + δ), m' s) - ∫ s in t₀..(t₀ - δ), m' s < b := by
    refine ((hc.tendsto 0).eventually (gt_mem_nhds ?_)).filter_mono nhdsWithin_le_nhds
    simpa using hb
  obtain ⟨δ, h2, h3, h4⟩ := (h1.and ((eventually_mem_nhdsWithin).and (nhdsWithin_le_nhds (Iic_mem_nhds ha)))).exists
  have hδ : 0 < δ := h3
  have hsub : Icc (t₀ - δ) (t₀ + δ) ⊆ Icc (t₀ - a) (t₀ + a) := Icc_subset_Icc (by linarith [show δ ≤ a from h4])
    (by linarith [show δ ≤ a from h4])
  rw [intervalIntegral.integral_interval_sub_left hm'.intervalIntegrable hm'.intervalIntegrable] at h2
  obtain ⟨y, hy1, hy2, hy3, hy4⟩ := exists_solution hb.le hδ (fun t ht => hcont t (hsub ht))
    (fun x hx => (hmeas x hx).mono_measure (Measure.restrict_mono hsub le_rfl)) hm' hm0 h2.le
    (fun t ht x hx => (hbound t (hsub ht) x hx).trans_eq (indicator_of_mem (hsub ht) m).symm)
  refine ⟨δ, hδ, h4, y, ?_, hy1, hy2, hy3, hy4⟩
  rw [hy4 t₀ ⟨by linarith, by linarith⟩, intervalIntegral.integral_same, add_zero]

end Thousand.CaratheodoryODE
