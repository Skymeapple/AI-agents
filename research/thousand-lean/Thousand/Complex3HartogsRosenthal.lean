import Thousand.ComplexRunge
import Thousand.Complex2HartogsMain
import Mathlib.Topology.ContinuousMap.StoneWeierstrass

/-!
# The Hartogs–Rosenthal theorem

Rational approximation of continuous functions on compact sets of measure zero.
-/

set_option autoImplicit false

open MeasureTheory Set Filter Topology Polynomial Complex ComplexConjugate Thousand.Pompeiu

namespace Thousand.HartogsRosenthal

theorem integrableOn_inv (ρ : ℝ) : IntegrableOn (fun ζ : ℂ => ‖ζ‖⁻¹) (Metric.ball 0 ρ) := by
  have h1 : IntegrableOn (fun ζ : ℂ => ‖ζ⁻¹‖) (Metric.closedBall 0 ρ) :=
    (Thousand.Hartogs.locallyIntegrable_inv.integrableOn_isCompact (isCompact_closedBall (0 : ℂ) ρ)).norm
  refine (h1.mono_set Metric.ball_subset_closedBall).congr (.of_forall fun ζ => norm_inv ζ)

/-- The integral of `1 / |ζ|` over small discs is small. -/
theorem exists_small {ε : ℝ} (hε : 0 < ε) : ∃ ρ > 0, ∫ ζ in Metric.ball (0 : ℂ) ρ, ‖ζ‖⁻¹ < ε := by
  have h1 : Tendsto (fun n : ℕ => volume (Metric.ball (0 : ℂ) (1 / ((n : ℝ) + 1)))) atTop (𝓝 0) := by
    have h3 := tendsto_measure_iInter_atTop (μ := (volume : Measure ℂ))
      (s := fun n : ℕ => Metric.ball (0 : ℂ) (1 / ((n : ℝ) + 1))) (fun n => measurableSet_ball.nullMeasurableSet)
      (fun m n hmn => Metric.ball_subset_ball (one_div_le_one_div_of_le (by positivity) (by exact_mod_cast Nat.succ_le_succ hmn)))
      ⟨0, measure_ball_lt_top.ne⟩
    have h4 : ⋂ n : ℕ, Metric.ball (0 : ℂ) (1 / ((n : ℝ) + 1)) = {0} := by
      ext z; simp only [mem_iInter, mem_ball_zero_iff, mem_singleton_iff]
      constructor
      · intro h
        by_contra hz
        obtain ⟨n, hn⟩ := exists_nat_one_div_lt (norm_pos_iff.2 hz)
        exact (h n).not_gt hn
      · rintro rfl n; rw [norm_zero]; positivity
    rwa [h4, measure_singleton] at h3
  have hint := integrableOn_inv 1
  have h2 := hint.tendsto_setIntegral_nhds_zero (l := atTop)
    (s := fun n : ℕ => Metric.ball (0 : ℂ) (1 / ((n : ℝ) + 1))) (by
      refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds h1 (fun _ => zero_le) fun n => ?_
      exact Measure.restrict_apply_le _ _)
  obtain ⟨n, hn⟩ := (h2.eventually (gt_mem_nhds hε)).exists
  refine ⟨1 / ((n : ℝ) + 1), by positivity, ?_⟩
  rwa [Measure.restrict_restrict_of_subset] at hn
  refine Metric.ball_subset_ball ?_
  rw [div_le_one (by positivity)]
  have : (0 : ℝ) ≤ n := n.cast_nonneg
  linarith

theorem bound_integral {D : ℂ → ℂ} {M ρ δ : ℝ} (hM : ∀ ζ, ‖D ζ‖ ≤ M) (hρ : 0 < ρ) {V : Set ℂ} (hV : MeasurableSet V)
    (hVδ : volume V ≤ ENNReal.ofReal δ) (hδ : 0 ≤ δ) (w : ℂ) :
    ‖∫ ζ in V, D ζ / (ζ - w)‖ ≤ M * (∫ ζ in Metric.ball (0 : ℂ) ρ, ‖ζ‖⁻¹) + M * (δ / ρ) := by
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM 0)
  have hVfin : volume V < ⊤ := hVδ.trans_lt ENNReal.ofReal_lt_top
  have hball : IntegrableOn (fun ζ : ℂ => ‖ζ - w‖⁻¹) (Metric.ball w ρ) := by
    have h1 := (measurePreserving_sub_right (volume : Measure ℂ) w).integrableOn_comp_preimage
      (MeasurableEquiv.subRight w).measurableEmbedding (f := fun ζ : ℂ => ‖ζ‖⁻¹) (s := Metric.ball 0 ρ)
    have h2 : (fun x => x - w) ⁻¹' Metric.ball (0 : ℂ) ρ = Metric.ball w ρ := by
      ext z; simp [dist_eq_norm]
    rw [h2] at h1
    exact h1.2 (integrableOn_inv ρ)
  have hballeq : ∫ ζ in Metric.ball w ρ, ‖ζ - w‖⁻¹ = ∫ ζ in Metric.ball (0 : ℂ) ρ, ‖ζ‖⁻¹ := by
    have h1 := (measurePreserving_sub_right (volume : Measure ℂ) w).setIntegral_preimage_emb
      (MeasurableEquiv.subRight w).measurableEmbedding (fun ζ : ℂ => ‖ζ‖⁻¹) (Metric.ball 0 ρ)
    have h2 : (fun x => x - w) ⁻¹' Metric.ball (0 : ℂ) ρ = Metric.ball w ρ := by
      ext z; simp [dist_eq_norm]
    rwa [h2] at h1
  set b : ℂ → ℝ := fun ζ => M * (Metric.ball w ρ).indicator (fun ζ => ‖ζ - w‖⁻¹) ζ + M * ρ⁻¹ with hb
  have hi1 : IntegrableOn ((Metric.ball w ρ).indicator fun ζ => ‖ζ - w‖⁻¹) V :=
    ((integrable_indicator_iff measurableSet_ball).2 hball).integrableOn
  have hi2 : IntegrableOn (fun _ : ℂ => M * ρ⁻¹) V := integrableOn_const hVfin.ne
  have h1 : ∀ ζ, ‖D ζ / (ζ - w)‖ ≤ b ζ := by
    intro ζ
    rw [norm_div, div_eq_mul_inv]
    change _ ≤ M * (Metric.ball w ρ).indicator (fun ζ => ‖ζ - w‖⁻¹) ζ + M * ρ⁻¹
    by_cases h : ζ ∈ Metric.ball w ρ
    · rw [indicator_of_mem h]
      have : ‖D ζ‖ * ‖ζ - w‖⁻¹ ≤ M * ‖ζ - w‖⁻¹ := by gcongr; exact hM ζ
      have : 0 ≤ M * ρ⁻¹ := by positivity
      linarith
    · rw [indicator_of_notMem h, mul_zero, zero_add]
      have h3 : ρ ≤ ‖ζ - w‖ := by rw [mem_ball_iff_norm, not_lt] at h; exact h
      gcongr; exact hM ζ
  refine (norm_integral_le_of_norm_le ((hi1.const_mul M).add hi2) (.of_forall h1)).trans ?_
  have h0 : ∫ ζ in V, ((fun ζ : ℂ => M * (Metric.ball w ρ).indicator (fun ζ => ‖ζ - w‖⁻¹) ζ) + (fun _ : ℂ => M * ρ⁻¹) : ℂ → ℝ) ζ =
      (∫ ζ in V, M * (Metric.ball w ρ).indicator (fun ζ => ‖ζ - w‖⁻¹) ζ) + ∫ ζ in V, M * ρ⁻¹ :=
    integral_add (hi1.const_mul M) hi2
  rw [h0, integral_const_mul, setIntegral_const, smul_eq_mul]
  have h4 : ∫ ζ in V, (Metric.ball w ρ).indicator (fun ζ => ‖ζ - w‖⁻¹) ζ ≤ ∫ ζ in Metric.ball (0 : ℂ) ρ, ‖ζ‖⁻¹ := by
    rw [← hballeq, ← integral_indicator measurableSet_ball]
    exact setIntegral_le_integral ((integrable_indicator_iff measurableSet_ball).2 hball)
      (.of_forall fun ζ => indicator_nonneg (fun _ _ => by positivity) ζ)
  have h5 : volume.real V ≤ δ := ENNReal.toReal_le_of_le_ofReal hδ hVδ
  have h6 : volume.real V * (M * ρ⁻¹) ≤ M * (δ / ρ) := by
    calc _ ≤ δ * (M * ρ⁻¹) := by gcongr
      _ = _ := by ring
  have h7 := mul_le_mul_of_nonneg_left h4 hM0
  linarith

/-- The Cauchy transform of a function is holomorphic off the support. -/
theorem differentiableOn_cauchy {D : ℂ → ℂ} (hD : Continuous D) (hDs : HasCompactSupport D) {V : Set ℂ} (hV : IsOpen V) :
    DifferentiableOn ℂ (fun w => ∫ ζ in Vᶜ, D ζ / (ζ - w)) V := by
  intro w₀ hw₀
  obtain ⟨r, hr, hrV⟩ := Metric.isOpen_iff.1 hV w₀ hw₀
  have hr2 : 0 < r / 2 := half_pos hr
  have hfar : ∀ ζ ∈ Vᶜ, ∀ w ∈ Metric.ball w₀ (r / 2), r / 2 ≤ ‖ζ - w‖ := by
    intro ζ hζ w hw
    by_contra hlt
    rw [not_le] at hlt
    refine hζ (hrV ?_)
    rw [mem_ball_iff_norm] at hw ⊢
    calc ‖ζ - w₀‖ = ‖(ζ - w) + (w - w₀)‖ := by congr 1; ring
      _ ≤ _ := norm_add_le _ _
      _ < r := by linarith
  have hDi : Integrable D := hD.integrable_of_hasCompactSupport hDs
  have hm (w : ℂ) : AEStronglyMeasurable (fun ζ => D ζ / (ζ - w)) (volume.restrict Vᶜ) :=
    (hD.measurable.div (measurable_id.sub_const w)).aestronglyMeasurable
  have h := hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := volume.restrict Vᶜ) (x₀ := w₀)
    (s := Metric.ball w₀ (r / 2)) (F := fun w ζ => D ζ / (ζ - w)) (F' := fun w ζ => D ζ / (ζ - w) ^ 2)
    (bound := fun ζ => ‖D ζ‖ / (r / 2) ^ 2) (Metric.ball_mem_nhds _ hr2) (.of_forall hm)
    (by
      refine Integrable.mono' (hDi.norm.integrableOn.div_const (r / 2)) (hm w₀) ?_
      filter_upwards [ae_restrict_mem hV.measurableSet.compl] with ζ hζ
      rw [norm_div]; gcongr; exact hfar ζ hζ w₀ (Metric.mem_ball_self hr2))
    (hD.measurable.div ((measurable_id.sub_const w₀).pow_const 2)).aestronglyMeasurable
    (by
      filter_upwards [ae_restrict_mem hV.measurableSet.compl] with ζ hζ w hw
      rw [norm_div, norm_pow]; gcongr; exact hfar ζ hζ w hw)
    (hDi.norm.integrableOn.div_const _)
    (by
      filter_upwards [ae_restrict_mem hV.measurableSet.compl] with ζ hζ w hw
      have h0 : ζ - w ≠ 0 := norm_pos_iff.1 (hr2.trans_le (hfar ζ hζ w hw))
      have h1 := ((hasDerivAt_id w).const_sub ζ).fun_inv h0
      have h2 := h1.const_mul (D ζ)
      simp only [id, div_eq_mul_inv] at h2 ⊢
      convert h2 using 1
      simp)
  exact h.2.differentiableAt.differentiableWithinAt

/-- On a compact set of measure zero, `z ↦ conj z` is a uniform limit of rational functions. -/
theorem conj_mem {K : Set ℂ} [CompactSpace K] [Nonempty K] (hK0 : volume K = 0) :
    star (Runge.X' K) ∈ (Runge.alg K Kᶜ).topologicalClosure := by
  have hK : IsCompact K := isCompact_iff_compactSpace.2 inferInstance
  obtain ⟨χ, hχ, hχs, -, hχ1⟩ := Thousand.Hartogs.exists_cutoff hK isOpen_univ (subset_univ K)
  set φ : ℂ → ℂ := fun z => (χ z : ℂ) * conj z with hφdef
  have hφ : ContDiff ℝ 1 φ :=
    (ofRealCLM.contDiff.comp (hχ.of_le (by exact_mod_cast le_top))).mul conjCLE.contDiff
  have hφs : HasCompactSupport φ := (hχs.comp_left (g := fun x : ℝ => (x : ℂ)) ofReal_zero).mul_right
  have hφK : ∀ z ∈ K, φ z = conj z := fun z hz => by
    have := (hχ1.filter_mono (nhds_le_nhdsSet hz)).self_of_nhds
    rw [hφdef]; simp [this]
  set D := dbar φ with hD
  have hDc : Continuous D := continuous_dbar hφ
  have hDs : HasCompactSupport D := by
    refine HasCompactSupport.intro hφs fun z hz => ?_
    have : fderiv ℝ φ z = 0 := image_eq_zero_of_notMem_tsupport fun h => hz (tsupport_fderiv_subset ℝ h)
    rw [hD, dbar, this]; simp
  obtain ⟨M, hM⟩ := hDc.bounded_above_of_compact_support hDs
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM 0)
  have hpi : (2 * Real.pi : ℂ) ≠ 0 := by exact_mod_cast (by positivity : (2 * Real.pi : ℝ) ≠ 0)
  refine Metric.mem_closure_iff.2 fun ε hε => ?_
  obtain ⟨ρ, hρ, hρε⟩ := exists_small (ε := ε / (4 * (M + 1))) (by positivity)
  set δ := ρ * (ε / (4 * (M + 1))) with hδ
  have hδ0 : 0 < δ := by positivity
  obtain ⟨V, hKV, hVo, hVδ⟩ := K.exists_isOpen_lt_of_lt (ENNReal.ofReal δ) (by rw [hK0]; exact ENNReal.ofReal_pos.2 hδ0)
  obtain ⟨g, hg, hgh⟩ := Runge.mem_closure (A := Kᶜ) (f := fun w => -(2 * Real.pi : ℂ)⁻¹ * ∫ ζ in Vᶜ, D ζ / (ζ - w))
    hK hVo hKV ((differentiableOn_cauchy hDc hDs hVo).const_mul _) fun z hz _ =>
      ⟨z, mem_connectedComponentIn hz, hz⟩
  obtain ⟨g', hg', hgg'⟩ := Metric.mem_closure_iff.1 hg (ε / 2) (half_pos hε)
  refine ⟨g', hg', ?_⟩
  have h1 : dist (star (Runge.X' K)) g ≤ ε / 2 := by
    refine (ContinuousMap.dist_le (half_pos hε).le).2 fun z => ?_
    have h2 : Integrable fun ζ => D ζ / (ζ - z) := by
      have h3 := ((Thousand.Hartogs.integrable_cauchy (E := ℂ) hDc hDs one_ne_zero (z : ℂ)).comp_sub_right (z : ℂ))
      refine h3.congr (.of_forall fun ζ => ?_)
      simp only [smul_eq_mul, mul_one, add_sub_cancel]; rw [div_eq_inv_mul]
    have h3 := integral_dbar hφ hφs (z : ℂ)
    rw [← integral_add_compl hVo.measurableSet h2] at h3
    have h4 : star (Runge.X' K) z - g z = -(2 * Real.pi : ℂ)⁻¹ * ∫ ζ in V, D ζ / (ζ - z) := by
      rw [hgh z]
      change conj (z : ℂ) - _ = _
      rw [← hφK z z.2]
      have h5 : φ z = -(2 * Real.pi : ℂ)⁻¹ * ((∫ ζ in V, D ζ / (ζ - z)) + ∫ ζ in Vᶜ, D ζ / (ζ - z)) := by
        rw [h3]; field_simp
      rw [h5]; ring
    rw [dist_eq_norm, h4, norm_mul, norm_neg, norm_inv]
    have h5 : (1 : ℝ) ≤ ‖(2 * Real.pi : ℂ)‖ := by
      have : (2 * Real.pi : ℂ) = ((2 * Real.pi : ℝ) : ℂ) := by push_cast; ring
      rw [this, norm_real, Real.norm_of_nonneg (by positivity)]; linarith [Real.two_le_pi]
    have h6 := bound_integral hM hρ hVo.measurableSet hVδ.le hδ0.le (z : ℂ)
    have h7 : δ / ρ = ε / (4 * (M + 1)) := by rw [hδ]; field_simp
    have h8 : M * (∫ ζ in Metric.ball (0 : ℂ) ρ, ‖ζ‖⁻¹) + M * (δ / ρ) ≤ ε / 2 := by
      have h9 : M * (∫ ζ in Metric.ball (0 : ℂ) ρ, ‖ζ‖⁻¹) ≤ M * (ε / (4 * (M + 1))) := by gcongr
      have h10 : M * (ε / (4 * (M + 1))) ≤ ε / 4 := by
        rw [mul_div_assoc', div_le_div_iff₀ (by positivity) (by norm_num)]; nlinarith
      rw [h7]; linarith
    calc ‖(2 * Real.pi : ℂ)‖⁻¹ * ‖∫ ζ in V, D ζ / (ζ - z)‖ ≤ 1 * ‖∫ ζ in V, D ζ / (ζ - z)‖ := by
          gcongr; exact inv_le_one_of_one_le₀ h5
      _ ≤ ε / 2 := by rw [one_mul]; exact h6.trans h8
  calc dist (star (Runge.X' K)) g' ≤ _ := dist_triangle _ g _
    _ < ε := by linarith

/-- Q5675112, **Hartogs–Rosenthal theorem**: let `K` be a compact subset of the complex plane with Lebesgue measure zero.
Then every continuous function on `K` is the uniform limit on `K` of rational functions whose poles lie outside `K`. -/
theorem hartogs_rosenthal {K : Set ℂ} (hK : IsCompact K) (hK0 : volume K = 0) {f : ℂ → ℂ} (hf : ContinuousOn f K) :
    ∀ ε > 0, ∃ p q : ℂ[X], (∀ z ∈ K, q.eval z ≠ 0) ∧ ∀ z ∈ K, ‖f z - p.eval z / q.eval z‖ < ε := by
  intro ε hε
  rcases K.eq_empty_or_nonempty with rfl | hne
  · exact ⟨0, 1, by simp, by simp⟩
  have := isCompact_iff_compactSpace.1 hK
  have := hne.to_subtype
  have hX : Runge.X' K ∈ Runge.alg K Kᶜ := Algebra.subset_adjoin (.inl rfl)
  have h1 : (StarAlgebra.adjoin ℂ {Runge.X' K}).toSubalgebra ≤ (Runge.alg K Kᶜ).topologicalClosure := by
    rw [StarAlgebra.adjoin_toSubalgebra]
    refine Algebra.adjoin_le ?_
    rintro _ (rfl | h)
    · exact Subalgebra.le_topologicalClosure _ hX
    · rw [star_singleton, mem_singleton_iff] at h
      rw [h]; exact conj_mem hK0
  have h2 := ContinuousMap.starSubalgebra_topologicalClosure_eq_top_of_separatesPoints
    (StarAlgebra.adjoin ℂ {Runge.X' K}) fun x y hxy =>
      ⟨Runge.X' K, ⟨Runge.X' K, StarAlgebra.self_mem_adjoin_singleton ℂ _, rfl⟩, fun h => hxy (Subtype.ext h)⟩
  let F : C(K, ℂ) := ⟨fun z => f z, continuousOn_iff_continuous_domRestrict.1 hf⟩
  have h3 : F ∈ (Runge.alg K Kᶜ).topologicalClosure := by
    have h4 : F ∈ (StarAlgebra.adjoin ℂ {Runge.X' K}).topologicalClosure := by rw [h2]; trivial
    exact closure_minimal h1 (Subalgebra.isClosed_topologicalClosure _) h4
  obtain ⟨h, hh, hFh⟩ := Metric.mem_closure_iff.1 h3 ε hε
  obtain ⟨p, q, hpq, e⟩ := Runge.exists_quotient hh
  refine ⟨p, q, fun z hz h0 => (hpq.2 z h0).2 hz, fun z hz => ?_⟩
  have h5 := (ContinuousMap.dist_lt_iff hε).1 hFh ⟨z, hz⟩
  rw [e, dist_eq_norm] at h5
  exact h5

end Thousand.HartogsRosenthal
