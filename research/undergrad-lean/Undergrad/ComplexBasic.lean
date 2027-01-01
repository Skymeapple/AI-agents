import Mathlib

/-!
# Power series primitives, logarithm branches, parameter integrals (entries 57, 61, 62)
-/

open Filter Topology Set MeasureTheory Metric

namespace Undergrad.ComplexBasic

/-- Entry 57. If the power series `∑ a n (z - c)^n` converges on the open disc `D(c, R)` (with
`0 < R ≤ ∞`), then so does the series `∑ a n / (n + 1) (z - c)^(n + 1)` obtained by integrating
term by term, and its sum is a primitive of the sum of the first series on that disc. -/
theorem hasDerivAt_tsum_antiderivative {a : ℕ → ℂ} {c : ℂ} {R : ENNReal}
    (ha : ∀ z ∈ eball c R, Summable fun n ↦ a n * (z - c) ^ n) :
    ∀ z ∈ eball c R, (Summable fun n : ℕ ↦ a n / (n + 1) * (z - c) ^ (n + 1)) ∧
      HasDerivAt (fun w ↦ ∑' n : ℕ, a n / (n + 1) * (w - c) ^ (n + 1))
        (∑' n, a n * (z - c) ^ n) z := by
  intro z hz
  -- choose a real radius `s` with `|z - c| < s < R` and a point at distance `t` in between
  have hz' : ENNReal.ofReal ‖z - c‖ < R := by
    rwa [mem_eball, edist_dist, dist_eq_norm] at hz
  obtain ⟨t, ht1, ht2⟩ := ENNReal.lt_iff_exists_nnreal_btwn.1 hz'
  have ht1 : ‖z - c‖ < t := by
    have := (ENNReal.ofReal_lt_iff_lt_toReal (norm_nonneg _) ENNReal.coe_ne_top).1 ht1
    simpa using this
  obtain ⟨s, hs1, hs2⟩ := exists_between ht1
  have hs0 : 0 ≤ s := (norm_nonneg _).trans hs1.le
  have ht0 : (0 : ℝ) < t := hs0.trans_lt hs2
  have hsum : Summable fun n ↦ a n * ((t : ℝ) : ℂ) ^ n := by
    have := ha (c + ((t : ℝ) : ℂ)) (by
      rw [mem_eball, edist_dist, dist_eq_norm, add_sub_cancel_left, Complex.norm_real,
        Real.norm_of_nonneg ht0.le, ENNReal.ofReal_coe_nnreal]
      exact ht2)
    simpa using this
  obtain ⟨M, hM⟩ : ∃ M, ∀ n, ‖a n‖ * (t : ℝ) ^ n ≤ M := by
    obtain ⟨M, hM⟩ := hsum.tendsto_atTop_zero.norm.bddAbove_range
    refine ⟨M, fun n ↦ ?_⟩
    have := hM ⟨n, rfl⟩
    simpa [abs_of_pos ht0] using this
  have hu : Summable fun n ↦ M * (s / t) ^ n :=
    (summable_geometric_of_lt_one (by positivity) ((div_lt_one ht0).2 hs2)).mul_left M
  have hbound : ∀ n, ∀ w ∈ ball c s, ‖a n * (w - c) ^ n‖ ≤ M * (s / t) ^ n := by
    intro n w hw
    rw [mem_ball, dist_eq_norm] at hw
    rw [norm_mul, norm_pow, div_pow]
    calc ‖a n‖ * ‖w - c‖ ^ n ≤ ‖a n‖ * s ^ n := by gcongr
      _ = ‖a n‖ * (t : ℝ) ^ n * (s ^ n / (t : ℝ) ^ n) := by field_simp
      _ ≤ M * (s ^ n / (t : ℝ) ^ n) := by gcongr; exact hM n
  have hd : ∀ n : ℕ, ∀ w ∈ ball c s,
      HasDerivAt (fun w ↦ a n / (n + 1) * (w - c) ^ (n + 1)) (a n * (w - c) ^ n) w := by
    intro n w _
    have := (((hasDerivAt_id w).sub_const c).pow (n + 1)).const_mul (a n / (n + 1))
    convert! this using 1
    have : (n + 1 : ℂ) ≠ 0 := Nat.cast_add_one_ne_zero n
    simp
    field_simp
  have hzs : z ∈ ball c s := by rwa [mem_ball, dist_eq_norm]
  have hcs : c ∈ ball c s := mem_ball_self ((norm_nonneg _).trans_lt hs1)
  have h0 : Summable fun n : ℕ ↦ a n / (n + 1) * (c - c) ^ (n + 1) := by simp [summable_zero]
  have hprec := (convex_ball c s).isPreconnected
  have e1 := summable_of_summable_hasDerivAt_of_isPreconnected
    (g := fun (n : ℕ) (w : ℂ) ↦ a n / (n + 1) * (w - c) ^ (n + 1))
    (g' := fun (n : ℕ) (w : ℂ) ↦ a n * (w - c) ^ n) hu isOpen_ball hprec hd hbound hcs h0 hzs
  have e2 := hasDerivAt_tsum_of_isPreconnected
    (g := fun (n : ℕ) (w : ℂ) ↦ a n / (n + 1) * (w - c) ^ (n + 1))
    (g' := fun (n : ℕ) (w : ℂ) ↦ a n * (w - c) ^ n) hu isOpen_ball hprec hd hbound hcs h0 hzs
  exact ⟨e1, e2⟩

/-- Entry 61. A branch (determination) of the logarithm on `U`: a continuous right inverse of `exp`
on `U`. -/
def IsLogBranch (L : ℂ → ℂ) (U : Set ℂ) : Prop :=
  ContinuousOn L U ∧ ∀ z ∈ U, Complex.exp (L z) = z

/-- Entry 61. The principal logarithm is a branch of the logarithm on `ℂ` minus the nonpositive real
half-line. -/
theorem isLogBranch_log : IsLogBranch Complex.log Complex.slitPlane :=
  ⟨continuousOn_id.clog fun _ h ↦ h,
    fun _ hz ↦ Complex.exp_log (Complex.slitPlane_ne_zero hz)⟩

/-- Entry 61. A branch of the logarithm on an open set is holomorphic with derivative `1 / z`. -/
theorem IsLogBranch.hasDerivAt {L : ℂ → ℂ} {U : Set ℂ} (hU : IsOpen U) (h : IsLogBranch L U) {z : ℂ}
    (hz : z ∈ U) : HasDerivAt L z⁻¹ z := by
  have h1 := Complex.hasDerivAt_exp (L z)
  rw [h.2 z hz] at h1
  refine h1.of_local_left_inverse (h.1.continuousAt (hU.mem_nhds hz)) ?_
    (eventually_of_mem (hU.mem_nhds hz) h.2)
  rw [← h.2 z hz]
  exact Complex.exp_ne_zero _

/-- Entry 61. On a simply connected open set not containing `0` there is a branch of the logarithm. -/
theorem exists_isLogBranch {U : Set ℂ} (hU : IsOpen U) (hs : IsSimplyConnected U)
    (h0 : (0 : ℂ) ∉ U) : ∃ L, IsLogBranch L U := by
  obtain ⟨L, hL, h⟩ := Complex.exists_continuousOn_eqOn_exp_comp hs hU (g := id) continuousOn_id
    (by simpa using h0)
  exact ⟨L, hL, h⟩

/-- Entry 61. Two branches of the logarithm on a connected set differ by a constant `2πik`. -/
theorem IsLogBranch.exists_int {L₁ L₂ : ℂ → ℂ} {U : Set ℂ} (hU : IsPreconnected U)
    (h₁ : IsLogBranch L₁ U) (h₂ : IsLogBranch L₂ U) :
    ∃ k : ℤ, ∀ z ∈ U, L₁ z = L₂ z + k * (2 * Real.pi * Complex.I) := by
  have hpi : (2 * Real.pi * Complex.I : ℂ) ≠ 0 := Complex.two_pi_I_ne_zero
  have key : ∀ z ∈ U, ∃ n : ℤ, L₁ z = L₂ z + n * (2 * Real.pi * Complex.I) := fun z hz ↦
    Complex.exp_eq_exp_iff_exists_int.1 ((h₁.2 z hz).trans (h₂.2 z hz).symm)
  rcases U.eq_empty_or_nonempty with rfl | ⟨z₀, hz₀⟩
  · exact ⟨0, by simp⟩
  have hcont : ContinuousOn (fun z ↦ ((L₁ z - L₂ z) / (2 * Real.pi * Complex.I)).re) U :=
    Complex.continuous_re.comp_continuousOn ((h₁.1.sub h₂.1).div_const _)
  have hval : ∀ z ∈ U, ∀ n : ℤ, L₁ z = L₂ z + n * (2 * Real.pi * Complex.I) →
      ((L₁ z - L₂ z) / (2 * Real.pi * Complex.I)).re = n := fun z _ n hn ↦ by
    rw [hn, add_sub_cancel_left, mul_div_cancel_right₀ _ hpi]
    simp
  obtain ⟨k, hk⟩ := key z₀ hz₀
  refine ⟨k, fun z hz ↦ ?_⟩
  obtain ⟨n, hn⟩ := key z hz
  have hdisc : ((L₁ z - L₂ z) / (2 * Real.pi * Complex.I)).re =
      ((L₁ z₀ - L₂ z₀) / (2 * Real.pi * Complex.I)).re := by
    refine hU.constant_of_mapsTo (T := range ((↑) : ℤ → ℝ))
      Int.isClosedEmbedding_coe_real.isInducing.isDiscrete_range hcont
      (fun w hw ↦ ?_) hz hz₀
    obtain ⟨m, hm⟩ := key w hw
    exact ⟨m, (hval w hw m hm).symm⟩
  rw [hval z hz n hn, hval z₀ hz₀ k hk] at hdisc
  rw [hn, show n = k by exact_mod_cast hdisc]

/-- Entry 62. Holomorphy of an integral depending on a parameter. Let `U ⊆ ℂ` be open and let
`f : U × X → E` be measurable in `x` for each `z`, holomorphic in `z ∈ U` for almost every `x`, and
dominated near each point of `U`, i.e. `‖f z x‖ ≤ g x` with `g` integrable. Then
`F z = ∫ f z x dμ(x)` is holomorphic on `U`, and its derivative is obtained by differentiating under the
integral sign. No hypothesis on `∂f/∂z` is needed. -/
theorem hasDerivAt_integral_of_dominated {X E : Type*} [MeasurableSpace X] {μ : Measure X}
    [NormedAddCommGroup E] [NormedSpace ℂ E] [CompleteSpace E] {f : ℂ → X → E} {U : Set ℂ}
    (hU : IsOpen U) (hm : ∀ z ∈ U, AEStronglyMeasurable (f z) μ)
    (hd : ∀ᵐ x ∂μ, DifferentiableOn ℂ (fun z ↦ f z x) U)
    (hb : ∀ z₀ ∈ U, ∃ V ∈ 𝓝 z₀, ∃ g : X → ℝ, Integrable g μ ∧
      ∀ᵐ x ∂μ, ∀ z ∈ V, ‖f z x‖ ≤ g x) {z₀ : ℂ} (hz₀ : z₀ ∈ U) :
    HasDerivAt (fun z ↦ ∫ x, f z x ∂μ) (∫ x, deriv (fun z ↦ f z x) z₀ ∂μ) z₀ := by
  obtain ⟨V, hV, g, hg, hbg⟩ := hb z₀ hz₀
  obtain ⟨r, hr, hrUV⟩ := Metric.mem_nhds_iff.1 (inter_mem (hU.mem_nhds hz₀) hV)
  have hsub : ∀ z ∈ ball z₀ (r / 2), closedBall z (r / 4) ⊆ ball z₀ r := fun z hz w hw ↦ by
    rw [mem_ball] at hz ⊢
    rw [mem_closedBall] at hw
    linarith [dist_triangle w z z₀]
  have hmem : ∀ᶠ z in 𝓝 z₀, z ∈ U := hU.mem_nhds hz₀
  -- the derivative is a limit of difference quotients, hence measurable
  have hmeas : AEStronglyMeasurable (fun x ↦ deriv (fun z ↦ f z x) z₀) μ := by
    have hseq : Tendsto (fun n : ℕ ↦ z₀ + ((r / 2 / (n + 1) : ℝ) : ℂ)) atTop (𝓝[≠] z₀) := by
      rw [tendsto_nhdsWithin_iff]
      constructor
      · have h1 : Tendsto (fun n : ℕ ↦ r / 2 / ((n : ℝ) + 1)) atTop (𝓝 0) :=
          tendsto_const_div_atTop_nhds_zero_nat (r / 2) |>.comp (tendsto_add_atTop_nat 1) |>.congr
            fun n ↦ by simp
        have h2 := (Complex.continuous_ofReal.tendsto 0).comp h1
        simpa using h2.const_add z₀
      · refine Eventually.of_forall fun n ↦ ?_
        simp only [mem_compl_iff, mem_singleton_iff, add_eq_left, Complex.ofReal_eq_zero]
        positivity
    refine aestronglyMeasurable_of_tendsto_ae atTop (f := fun (n : ℕ) x ↦
      slope (fun z ↦ f z x) z₀ (z₀ + ((r / 2 / (n + 1) : ℝ) : ℂ))) (fun n ↦ ?_) ?_
    · simp only [slope, vsub_eq_sub]
      refine ((hm _ ?_).sub (hm _ hz₀)).const_smul _
      refine (hrUV ?_).1
      rw [mem_ball, dist_eq_norm, add_sub_cancel_left, Complex.norm_real,
        Real.norm_of_nonneg (by positivity)]
      calc r / 2 / ((n : ℝ) + 1) ≤ r / 2 := div_le_self (by positivity) (by simp)
        _ < r := by linarith
    · filter_upwards [hd] with x hx
      exact (hasDerivAt_iff_tendsto_slope.1
        ((hx.differentiableAt (hU.mem_nhds hz₀)).hasDerivAt)).comp hseq
  have key := hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := μ) (𝕜 := ℂ) (F := f)
    (F' := fun z x ↦ deriv (fun z ↦ f z x) z) (x₀ := z₀) (s := ball z₀ (r / 2))
    (bound := fun x ↦ g x / (r / 4)) (ball_mem_nhds z₀ (by positivity))
    (hmem.mono hm) ?_ hmeas ?_ (hg.div_const _) ?_
  · exact key.2
  · refine hg.mono' (hm z₀ hz₀) ?_
    filter_upwards [hbg] with x hx
    exact hx z₀ (mem_of_mem_nhds hV)
  · filter_upwards [hd, hbg] with x hx hbx z hz
    refine Complex.norm_deriv_le_of_forall_mem_sphere_norm_le (by positivity) ?_ fun w hw ↦ ?_
    · refine DifferentiableOn.diffContOnCl ?_
      refine hx.mono ((closure_ball_subset_closedBall.trans (hsub z hz)).trans fun w hw ↦
        (hrUV hw).1)
    · exact hbx w (hrUV (hsub z hz (sphere_subset_closedBall hw))).2
  · filter_upwards [hd] with x hx z hz
    exact (hx.differentiableAt (hU.mem_nhds (hrUV (ball_subset_ball (by linarith) hz)).1)).hasDerivAt

/-- Entry 62. Under the same hypotheses, `F z = ∫ f z x dμ(x)` is holomorphic on `U`. -/
theorem differentiableOn_integral_of_dominated {X E : Type*} [MeasurableSpace X] {μ : Measure X}
    [NormedAddCommGroup E] [NormedSpace ℂ E] [CompleteSpace E] {f : ℂ → X → E} {U : Set ℂ}
    (hU : IsOpen U) (hm : ∀ z ∈ U, AEStronglyMeasurable (f z) μ)
    (hd : ∀ᵐ x ∂μ, DifferentiableOn ℂ (fun z ↦ f z x) U)
    (hb : ∀ z₀ ∈ U, ∃ V ∈ 𝓝 z₀, ∃ g : X → ℝ, Integrable g μ ∧
      ∀ᵐ x ∂μ, ∀ z ∈ V, ‖f z x‖ ≤ g x) :
    DifferentiableOn ℂ (fun z ↦ ∫ x, f z x ∂μ) U := fun _ hz ↦
  (hasDerivAt_integral_of_dominated hU hm hd hb hz).differentiableAt.differentiableWithinAt

end Undergrad.ComplexBasic
