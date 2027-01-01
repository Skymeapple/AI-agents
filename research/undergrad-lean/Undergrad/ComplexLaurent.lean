import Mathlib

/-!
# Isolated singularities and Laurent series (entries 64, 65)
-/

open Filter Topology Set MeasureTheory Metric

namespace Undergrad.Singularity

variable {f : ℂ → ℂ} {c : ℂ}

/-- Entry 64. `c` is an isolated singularity of `f`: `f` is holomorphic on a punctured neighbourhood of
`c`. The value of `f` at `c` is irrelevant. -/
def IsIsolatedSingularity (f : ℂ → ℂ) (c : ℂ) : Prop :=
  ∀ᶠ z in 𝓝[≠] c, DifferentiableAt ℂ f z

/-- Entry 64. Removable singularity: `f` extends holomorphically across `c`. -/
def IsRemovable (f : ℂ → ℂ) (c : ℂ) : Prop :=
  ∃ g : ℂ → ℂ, AnalyticAt ℂ g c ∧ f =ᶠ[𝓝[≠] c] g

/-- Entry 64. Pole of order `n ≥ 1`: near `c`, `f z = g z / (z - c)^n` with `g` holomorphic and
`g c ≠ 0`. -/
def IsPoleOfOrder (f : ℂ → ℂ) (c : ℂ) (n : ℕ) : Prop :=
  0 < n ∧ ∃ g : ℂ → ℂ, AnalyticAt ℂ g c ∧ g c ≠ 0 ∧ ∀ᶠ z in 𝓝[≠] c, f z = g z / (z - c) ^ n

/-- Entry 64. Essential singularity: an isolated singularity which is neither removable nor a pole. -/
def IsEssential (f : ℂ → ℂ) (c : ℂ) : Prop :=
  IsIsolatedSingularity f c ∧ ¬ IsRemovable f c ∧ ¬ ∃ n, IsPoleOfOrder f c n

/-- Entry 64. Riemann's theorem: an isolated singularity is removable if and only if `f` is bounded near
it. -/
theorem isRemovable_iff_bounded (h : IsIsolatedSingularity f c) :
    IsRemovable f c ↔ ∃ M, ∀ᶠ z in 𝓝[≠] c, ‖f z‖ ≤ M := by
  constructor
  · rintro ⟨g, hg, hfg⟩
    refine ⟨‖g c‖ + 1, ?_⟩
    have : ∀ᶠ z in 𝓝 c, ‖g z‖ < ‖g c‖ + 1 :=
      hg.continuousAt.norm.eventually (gt_mem_nhds (lt_add_one _))
    filter_upwards [hfg, nhdsWithin_le_nhds this] with z h1 h2
    rw [h1]
    exact h2.le
  · rintro ⟨M, hM⟩
    have hlim := Complex.tendsto_limUnder_of_differentiable_on_punctured_nhds_of_bounded_under h
      ⟨M + ‖f c‖, by
        rw [eventually_map]
        filter_upwards [hM] with z hz
        exact (norm_sub_le _ _).trans (by gcongr)⟩
    refine ⟨Function.update f c (limUnder (𝓝[≠] c) f), ?_, ?_⟩
    · refine Complex.analyticAt_of_differentiable_on_punctured_nhds_of_continuousAt ?_
        (continuousAt_update_same.2 hlim)
      filter_upwards [h, self_mem_nhdsWithin] with z hz hzc
      refine hz.congr_of_eventuallyEq ?_
      filter_upwards [isOpen_ne.mem_nhds hzc] with w hw
      exact Function.update_of_ne hw _ _
    · filter_upwards [self_mem_nhdsWithin] with z hz
      exact (Function.update_of_ne hz _ _).symm

/-- Entry 64. An isolated singularity is a pole if and only if `|f z| → ∞` as `z → c`. -/
theorem exists_isPoleOfOrder_iff_tendsto (h : IsIsolatedSingularity f c) :
    (∃ n, IsPoleOfOrder f c n) ↔ Tendsto (fun z ↦ ‖f z‖) (𝓝[≠] c) atTop := by
  have hsub : Tendsto (fun z ↦ z - c) (𝓝[≠] c) (𝓝[≠] 0) := by
    rw [tendsto_nhdsWithin_iff]
    constructor
    · have : Tendsto (fun z ↦ z - c) (𝓝 c) (𝓝 (c - c)) :=
        tendsto_id.sub_const c
      rw [sub_self] at this
      exact this.mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with z hz using sub_ne_zero.2 hz
  constructor
  · rintro ⟨n, hn, g, hg, hgc, hfg⟩
    have h1 : Tendsto (fun z ↦ ‖g z‖) (𝓝[≠] c) (𝓝 ‖g c‖) :=
      hg.continuousAt.norm.tendsto.mono_left nhdsWithin_le_nhds
    have h2 : Tendsto (fun z ↦ ‖((z - c) ^ n)⁻¹‖) (𝓝[≠] c) atTop := by
      have := (tendsto_norm_inv_nhdsNE_zero_atTop (α := ℂ)).comp hsub
      refine ((tendsto_pow_atTop hn.ne').comp this).congr fun z ↦ ?_
      simp
    refine (h1.pos_mul_atTop (norm_pos_iff.2 hgc) h2).congr' ?_
    filter_upwards [hfg] with z hz
    rw [hz, div_eq_mul_inv, norm_mul]
  · intro hlim
    -- the inverse of `f` has a removable singularity, with value `0`
    have hne : ∀ᶠ z in 𝓝[≠] c, f z ≠ 0 := by
      filter_upwards [hlim.eventually_gt_atTop 0] with z hz using norm_pos_iff.1 hz
    have hinv : IsIsolatedSingularity (fun z ↦ (f z)⁻¹) c := by
      filter_upwards [h, hne] with z h1 h2 using h1.fun_inv h2
    obtain ⟨g, hg, hfg⟩ := (isRemovable_iff_bounded hinv).2 ⟨1, by
      filter_upwards [hlim.eventually_ge_atTop 1] with z hz
      rw [norm_inv]
      exact inv_le_one_of_one_le₀ hz⟩
    have hmer : MeromorphicAt f c := by
      refine hg.meromorphicAt.inv.congr ?_
      filter_upwards [hfg] with z hz
      simp [← hz]
    have htop : meromorphicOrderAt f c ≠ ⊤ := by
      rw [Ne, meromorphicOrderAt_eq_top_iff]
      intro h0
      obtain ⟨z, hz1, hz2⟩ := (h0.and hne).exists
      exact hz2 hz1
    have hneg : meromorphicOrderAt f c < 0 := by
      rw [← tendsto_cobounded_iff_meromorphicOrderAt_neg hmer]
      exact tendsto_norm_atTop_iff_cobounded.1 hlim
    obtain ⟨m, hm⟩ := WithTop.ne_top_iff_exists.1 htop
    obtain ⟨u, hu, huc, hfu⟩ := (meromorphicOrderAt_eq_int_iff hmer).1 hm.symm
    have hm0 : m < 0 := by rw [← hm] at hneg; exact_mod_cast hneg
    refine ⟨m.natAbs, by omega, u, hu, huc, ?_⟩
    filter_upwards [hfu] with z hz
    rw [hz, smul_eq_mul, show m = -(m.natAbs : ℤ) by omega, zpow_neg, zpow_natCast,
      Int.natAbs_neg, Int.natAbs_natCast, div_eq_mul_inv, mul_comm]

/-- Entry 64. The three cases exclude each other: a removable singularity is not a pole. Together with
the definition of essential singularities, every isolated singularity is of exactly one of the three
types. -/
theorem trichotomy (h : IsIsolatedSingularity f c) :
    (IsRemovable f c ∧ ¬ (∃ n, IsPoleOfOrder f c n) ∧ ¬ IsEssential f c) ∨
    (¬ IsRemovable f c ∧ (∃ n, IsPoleOfOrder f c n) ∧ ¬ IsEssential f c) ∨
    (¬ IsRemovable f c ∧ ¬ (∃ n, IsPoleOfOrder f c n) ∧ IsEssential f c) := by
  have hex : IsRemovable f c → ¬ ∃ n, IsPoleOfOrder f c n := by
    intro h1 h2
    obtain ⟨M, hM⟩ := (isRemovable_iff_bounded h).1 h1
    have h3 := (exists_isPoleOfOrder_iff_tendsto h).1 h2
    obtain ⟨z, h4, h5⟩ := (hM.and (h3.eventually_gt_atTop M)).exists
    exact absurd h4 (not_le.2 h5)
  by_cases h1 : IsRemovable f c
  · exact Or.inl ⟨h1, hex h1, fun h2 ↦ h2.2.1 h1⟩
  by_cases h2 : ∃ n, IsPoleOfOrder f c n
  · exact Or.inr (Or.inl ⟨h1, h2, fun h3 ↦ h3.2.2 h2⟩)
  · exact Or.inr (Or.inr ⟨h1, h2, h, h1, h2⟩)

/-- Entry 64. Casorati-Weierstrass theorem: an isolated singularity is essential if and only if `f`
maps every punctured neighbourhood of `c` onto a dense subset of `ℂ`. -/
theorem isEssential_iff_dense_image (h : IsIsolatedSingularity f c) :
    IsEssential f c ↔ ∀ U ∈ 𝓝[≠] c, Dense (f '' U) := by
  constructor
  · rintro ⟨-, hr, hp⟩ U hU
    by_contra hd
    -- `f` stays away from some `w`
    obtain ⟨w, hw⟩ : ∃ w, w ∉ closure (f '' U) := by
      by_contra! hall
      exact hd hall
    obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.1 isClosed_closure.isOpen_compl w hw
    have hfar : ∀ z ∈ U, ε ≤ ‖f z - w‖ := fun z hz ↦ by
      by_contra! hlt
      exact hball (by rwa [mem_ball, dist_eq_norm]) (subset_closure (mem_image_of_mem f hz))
    have hinv : IsIsolatedSingularity (fun z ↦ (f z - w)⁻¹) c := by
      filter_upwards [h, hU] with z h1 h2
      exact (h1.sub_const w).fun_inv (norm_pos_iff.1 (hε.trans_le (hfar z h2)))
    obtain ⟨g, hg, hfg⟩ := (isRemovable_iff_bounded hinv).2 ⟨ε⁻¹, by
      filter_upwards [hU] with z hz
      rw [norm_inv]
      exact inv_anti₀ hε (hfar z hz)⟩
    by_cases hgc : g c = 0
    · -- then `f - w`, hence `f`, tends to infinity
      refine hp ((exists_isPoleOfOrder_iff_tendsto h).2 ?_)
      have h1 : Tendsto (fun z ↦ ‖f z - w‖) (𝓝[≠] c) atTop := by
        have hg0 : Tendsto (fun z ↦ (f z - w)⁻¹) (𝓝[≠] c) (𝓝[≠] 0) := by
          rw [tendsto_nhdsWithin_iff]
          constructor
          · rw [← hgc]
            exact (hg.continuousAt.tendsto.mono_left nhdsWithin_le_nhds).congr' hfg.symm
          · filter_upwards [hU] with z hz
            exact inv_ne_zero (norm_pos_iff.1 (hε.trans_le (hfar z hz)))
        refine ((tendsto_norm_inv_nhdsNE_zero_atTop (α := ℂ)).comp hg0).congr fun z ↦ ?_
        simp only [Function.comp, inv_inv]
      refine tendsto_atTop_mono (fun z ↦ ?_) (tendsto_atTop_add_const_right _ (-‖w‖) h1)
      linarith [norm_sub_le (f z) w]
    · refine hr ⟨fun z ↦ w + (g z)⁻¹, analyticAt_const.add (hg.inv hgc), ?_⟩
      filter_upwards [hfg] with z hz
      simp [← hz]
  · intro hd
    refine ⟨h, fun hr ↦ ?_, fun hp ↦ ?_⟩
    · obtain ⟨M, hM⟩ := (isRemovable_iff_bounded h).1 hr
      obtain ⟨_, ⟨z, hz, rfl⟩, hzw⟩ := (hd _ hM).exists_mem_open
        (isOpen_lt (continuous_const (y := M)) continuous_norm) ⟨((|M| + 1 : ℝ) : ℂ), by
          change M < ‖((|M| + 1 : ℝ) : ℂ)‖
          rw [Complex.norm_real, Real.norm_of_nonneg (by positivity)]
          linarith [le_abs_self M]⟩
      exact not_le.2 (show M < ‖f z‖ from hzw) hz
    · have h1 := (exists_isPoleOfOrder_iff_tendsto h).1 hp
      obtain ⟨_, ⟨z, hz, rfl⟩, hzw⟩ := (hd _ (h1.eventually_gt_atTop 1)).exists_mem_open
        (isOpen_lt continuous_norm (continuous_const (y := (1 : ℝ)))) ⟨0, by simp⟩
      exact lt_asymm (show 1 < ‖f z‖ from hz) hzw

end Undergrad.Singularity

namespace Undergrad.Laurent

open scoped Real

variable {f : ℂ → ℂ} {c : ℂ}

/-- The open annulus `{r < |z - c| < R}`, with `0 ≤ r < R ≤ ∞`. For `r = 0` it is a punctured disc. -/
def annulus (c : ℂ) (r : ℝ) (R : EReal) : Set ℂ := {z | r < ‖z - c‖ ∧ (‖z - c‖ : EReal) < R}

theorem isOpen_annulus (c : ℂ) (r : ℝ) (R : EReal) : IsOpen (annulus c r R) :=
  (isOpen_lt (f := fun _ : ℂ ↦ r) (g := fun z ↦ ‖z - c‖) (by fun_prop) (by fun_prop)).inter
    (isOpen_lt (f := fun z : ℂ ↦ ((‖z - c‖ : ℝ) : EReal)) (g := fun _ ↦ R)
      (continuous_coe_real_ereal.comp (by fun_prop)) continuous_const)

/-- Entry 65. The `n`-th Laurent coefficient of `f` at `c`, computed on the circle of radius `ρ`:
`(2πi)⁻¹ ∮ f(w) (w - c)^(-n-1) dw`. -/
noncomputable def coeff (f : ℂ → ℂ) (c : ℂ) (ρ : ℝ) (n : ℤ) : ℂ :=
  (2 * π * Complex.I)⁻¹ * ∮ w in C(c, ρ), (w - c) ^ (-n - 1) * f w

theorem closedAnnulus_subset {r r₁ r₂ : ℝ} {R : EReal} (h1 : r < r₁) (h2 : (r₂ : EReal) < R) :
    closedBall c r₂ \ ball c r₁ ⊆ annulus c r R := by
  rintro z ⟨hz2, hz1⟩
  rw [mem_closedBall, dist_eq_norm] at hz2
  rw [mem_ball, dist_eq_norm, not_lt] at hz1
  exact ⟨h1.trans_le hz1, lt_of_le_of_lt (by exact_mod_cast hz2) h2⟩

/-- Cauchy's theorem on an annulus: circle integrals do not depend on the radius. -/
theorem circleIntegral_eq {g : ℂ → ℂ} {r r₁ r₂ : ℝ} {R : EReal} (hr : 0 ≤ r)
    (hg : DifferentiableOn ℂ g (annulus c r R)) (h1 : r < r₁) (h12 : r₁ ≤ r₂)
    (h2 : (r₂ : EReal) < R) : ∮ z in C(c, r₂), g z = ∮ z in C(c, r₁), g z := by
  have hsub := closedAnnulus_subset (c := c) h1 h2
  refine Complex.circleIntegral_eq_of_differentiable_on_annulus_off_countable
    (hr.trans_lt h1) h12 countable_empty (hg.continuousOn.mono hsub) fun z hz ↦ ?_
  refine hg.differentiableAt ((isOpen_annulus c r R).mem_nhds (hsub ⟨?_, ?_⟩))
  · exact ball_subset_closedBall hz.1.1
  · exact fun h ↦ hz.1.2 (ball_subset_closedBall h)

theorem differentiableOn_zpow_mul {r : ℝ} {R : EReal} (hr : 0 ≤ r)
    (hf : DifferentiableOn ℂ f (annulus c r R)) (n : ℤ) :
    DifferentiableOn ℂ (fun w ↦ (w - c) ^ n * f w) (annulus c r R) := by
  refine DifferentiableOn.fun_mul (fun z hz ↦ ?_) hf
  have hne : z - c ≠ 0 := norm_pos_iff.1 (hr.trans_lt hz.1)
  exact (((differentiableAt_id.sub_const c).zpow (Or.inl hne))).differentiableWithinAt

/-- Entry 65. The Laurent coefficients do not depend on the circle chosen in the annulus. -/
theorem coeff_eq {r ρ ρ' : ℝ} {R : EReal} (hr : 0 ≤ r) (hf : DifferentiableOn ℂ f (annulus c r R))
    (h1 : r < ρ) (h2 : (ρ : EReal) < R) (h1' : r < ρ') (h2' : (ρ' : EReal) < R) (n : ℤ) :
    coeff f c ρ n = coeff f c ρ' n := by
  have hg := differentiableOn_zpow_mul hr hf (-n - 1)
  unfold coeff
  congr 1
  rcases le_total ρ ρ' with h | h
  · exact (circleIntegral_eq hr hg h1 h h2').symm
  · exact circleIntegral_eq hr hg h1' h h2

/-- Termwise integration on a circle of a normally convergent series. -/
theorem hasSum_circleIntegral {ι : Type*} [Countable ι] {F : ι → ℂ → ℂ} {G : ℂ → ℂ} {ρ : ℝ}
    (hρ : 0 ≤ ρ) {u : ι → ℝ} (hu : Summable u) (hF : ∀ i, ContinuousOn (F i) (sphere c ρ))
    (hb : ∀ i, ∀ w ∈ sphere c ρ, ‖F i w‖ ≤ u i)
    (hs : ∀ w ∈ sphere c ρ, HasSum (fun i ↦ F i w) (G w)) :
    HasSum (fun i ↦ ∮ w in C(c, ρ), F i w) (∮ w in C(c, ρ), G w) := by
  have hm : ∀ θ : ℝ, circleMap c ρ θ ∈ sphere c ρ := circleMap_mem_sphere c hρ
  refine intervalIntegral.hasSum_integral_of_dominated_convergence (fun i _ ↦ ρ * u i) (fun i ↦ ?_)
    (fun i ↦ ae_of_all _ fun θ _ ↦ ?_) (ae_of_all _ fun _ _ ↦ hu.mul_left ρ) ?_
    (ae_of_all _ fun θ _ ↦ ?_)
  · refine Continuous.aestronglyMeasurable ?_
    have h1 : Continuous fun θ ↦ F i (circleMap c ρ θ) :=
      (hF i).comp_continuous (continuous_circleMap c ρ) hm
    have h2 : Continuous (deriv (circleMap c ρ)) :=
      (contDiff_circleMap c ρ (n := 1)).continuous_deriv le_rfl
    exact h2.smul h1
  · rw [norm_smul, deriv_circleMap]
    have : ‖circleMap 0 ρ θ * Complex.I‖ = ρ := by simp [abs_of_nonneg hρ]
    rw [this]
    exact mul_le_mul_of_nonneg_left (hb i _ (hm θ)) hρ
  · simp
  · exact (hs _ (hm θ)).const_smul _

theorem dslope_symm (f : ℂ → ℂ) (a b : ℂ) : dslope f a b = dslope f b a := by
  rcases eq_or_ne a b with rfl | h
  · rfl
  · rw [dslope_of_ne _ h.symm, dslope_of_ne _ h, slope_comm]

/-- Cauchy's formula on an annulus. -/
theorem cauchy_annulus {r r₁ r₂ : ℝ} {R : EReal} (hr : 0 ≤ r)
    (hf : DifferentiableOn ℂ f (annulus c r R)) (h1 : r < r₁) (h2 : (r₂ : EReal) < R) {z : ℂ}
    (hz1 : r₁ < ‖z - c‖) (hz2 : ‖z - c‖ < r₂) :
    (∮ w in C(c, r₂), (w - z)⁻¹ * f w) - ∮ w in C(c, r₁), (w - z)⁻¹ * f w =
      2 * π * Complex.I * f z := by
  have hzA : z ∈ annulus c r R := ⟨h1.trans hz1, lt_trans (by exact_mod_cast hz2) h2⟩
  have hr1 : 0 < r₁ := hr.trans_lt h1
  have h12 : r₁ < r₂ := hz1.trans hz2
  have hg : DifferentiableOn ℂ (dslope f z) (annulus c r R) :=
    (Complex.differentiableOn_dslope ((isOpen_annulus c r R).mem_nhds hzA)).2 hf
  have key := circleIntegral_eq hr hg h1 h12.le h2
  have hsub := closedAnnulus_subset (c := c) h1 h2
  have hs1 : sphere c r₁ ⊆ annulus c r R := fun w hw ↦ hsub ⟨by
    rw [mem_closedBall, mem_sphere.1 hw]; exact h12.le, by
    rw [mem_ball, mem_sphere.1 hw]; exact lt_irrefl _⟩
  have hs2 : sphere c r₂ ⊆ annulus c r R := fun w hw ↦ hsub ⟨by
    rw [mem_closedBall, mem_sphere.1 hw], by
    rw [mem_ball, mem_sphere.1 hw]; exact not_lt.2 h12.le⟩
  have split : ∀ ρ : ℝ, 0 < ρ → ρ ≠ ‖z - c‖ → sphere c ρ ⊆ annulus c r R →
      ∮ w in C(c, ρ), dslope f z w =
        (∮ w in C(c, ρ), (w - z)⁻¹ * f w) - (∮ w in C(c, ρ), (w - z)⁻¹) * f z := by
    intro ρ hρ hρz hsρ
    have hne : ∀ w ∈ sphere c ρ, w - z ≠ 0 := fun w hw h0 ↦ hρz (by
      rw [← sub_eq_zero.1 h0, ← dist_eq_norm, mem_sphere.1 hw])
    have hinv : ContinuousOn (fun w ↦ (w - z)⁻¹) (sphere c ρ) :=
      ContinuousOn.inv₀ (by fun_prop) hne
    rw [mul_comm _ (f z), ← circleIntegral.integral_const_mul, ← circleIntegral.integral_sub]
    · refine circleIntegral.integral_congr hρ.le fun w hw ↦ ?_
      rw [dslope_of_ne _ (sub_ne_zero.1 (hne w hw)), slope_def_field, div_eq_inv_mul]
      ring
    · exact ContinuousOn.circleIntegrable hρ.le
        (hinv.mul (hf.continuousOn.mono hsρ))
    · exact ContinuousOn.circleIntegrable hρ.le (continuousOn_const.mul hinv)
  rw [split r₂ (hr1.trans h12) hz2.ne' hs2, split r₁ hr1 hz1.ne hs1,
    circleIntegral.integral_sub_inv_of_mem_ball (by rwa [mem_ball, dist_eq_norm])] at key
  have hzero : ∮ w in C(c, r₁), (w - z)⁻¹ = 0 := by
    have hne : ∀ w ∈ closedBall c r₁, w - z ≠ 0 := fun w hw h0 ↦ by
      rw [sub_eq_zero.1 h0, mem_closedBall, dist_eq_norm] at hw
      exact absurd hw (not_le.2 hz1)
    refine Complex.circleIntegral_eq_zero_of_differentiable_on_off_countable hr1.le
      countable_empty (ContinuousOn.inv₀ (by fun_prop) hne) fun w hw ↦ ?_
    have := hne w (ball_subset_closedBall hw.1)
    fun_prop (disch := assumption)
  rw [hzero] at key
  linear_combination key

/-- Entry 65. Laurent expansion: a holomorphic function `f` on the annulus `r < |z - c| < R`
(`0 ≤ r < R ≤ ∞`) is the sum of its Laurent series `∑_{n ∈ ℤ} a n (z - c)^n`, which converges
absolutely at every point of the annulus. The coefficients can be computed on any circle
`|w - c| = ρ`, `r < ρ < R`. -/
theorem hasSum_laurent {r ρ : ℝ} {R : EReal} (hr : 0 ≤ r)
    (hf : DifferentiableOn ℂ f (annulus c r R)) (hρ : r < ρ) (hρR : (ρ : EReal) < R) {z : ℂ}
    (hz : z ∈ annulus c r R) : HasSum (fun n : ℤ ↦ coeff f c ρ n * (z - c) ^ n) (f z) := by
  obtain ⟨r₁, h1, hz1⟩ := exists_between hz.1
  obtain ⟨r₂, hz2, h2⟩ := EReal.lt_iff_exists_real_btwn.1 hz.2
  have hz2 : ‖z - c‖ < r₂ := by exact_mod_cast hz2
  have hr1 : 0 < r₁ := hr.trans_lt h1
  have hr2 : 0 < r₂ := hr1.trans (hz1.trans hz2)
  have hzc : z - c ≠ 0 := norm_pos_iff.1 (hr1.trans hz1)
  have hsub := closedAnnulus_subset (c := c) h1 h2
  have hc1 : ContinuousOn f (sphere c r₁) := hf.continuousOn.mono fun w hw ↦ hsub ⟨by
    rw [mem_closedBall, mem_sphere.1 hw]; exact (hz1.trans hz2).le, by
    rw [mem_ball, mem_sphere.1 hw]; exact lt_irrefl _⟩
  have hc2 : ContinuousOn f (sphere c r₂) := hf.continuousOn.mono fun w hw ↦ hsub ⟨by
    rw [mem_closedBall, mem_sphere.1 hw], by
    rw [mem_ball, mem_sphere.1 hw]; exact not_lt.2 (hz1.trans hz2).le⟩
  -- nonnegative powers
  have hpos : HasSum (fun n : ℕ ↦ coeff f c ρ n * (z - c) ^ (n : ℤ))
      ((2 * π * Complex.I)⁻¹ * ∮ w in C(c, r₂), (w - z)⁻¹ * f w) := by
    have h := (hasSum_two_pi_I_cauchyPowerSeries_integral (w := z - c)
      (hc2.circleIntegrable hr2.le) hz2).mul_left (2 * π * Complex.I)⁻¹
    simp only [add_sub_cancel, smul_eq_mul] at h
    convert! h using 1
    ext n
    rw [coeff_eq hr hf hρ hρR (h1.trans (hz1.trans hz2)) h2, coeff, mul_assoc,
      mul_comm _ ((z - c) ^ (n : ℤ)), ← circleIntegral.integral_const_mul]
    congr 1
    refine circleIntegral.integral_congr hr2.le fun w hw ↦ ?_
    have hw0 : w - c ≠ 0 := norm_pos_iff.1 (by rwa [← dist_eq_norm, mem_sphere.1 hw])
    rw [show (-(n : ℤ) - 1) = -((n + 1 : ℕ) : ℤ) by push_cast; ring, zpow_neg, zpow_natCast,
      zpow_natCast, div_pow, pow_succ]
    field_simp
  -- negative powers
  have hneg : HasSum (fun n : ℕ ↦ coeff f c ρ (-(n + 1 : ℤ)) * (z - c) ^ (-(n + 1 : ℤ)))
      (-((2 * π * Complex.I)⁻¹ * ∮ w in C(c, r₁), (w - z)⁻¹ * f w)) := by
    obtain ⟨M, hM⟩ := (isCompact_sphere c r₁).exists_bound_of_continuousOn hc1
    have hq : r₁ / ‖z - c‖ < 1 := (div_lt_one (hr1.trans hz1)).2 hz1
    have h := (hasSum_circleIntegral (c := c) (ρ := r₁) hr1.le
      (F := fun (n : ℕ) w ↦ (z - c) ^ (-(n + 1 : ℤ)) * ((w - c) ^ n * f w))
      (G := fun w ↦ -((w - z)⁻¹ * f w)) (u := fun n ↦ (r₁ / ‖z - c‖) ^ n * (‖z - c‖⁻¹ * M))
      ((summable_geometric_of_lt_one (by positivity) hq).mul_right _)
      (fun n ↦ continuousOn_const.mul ((by fun_prop : Continuous fun w ↦ (w - c) ^ n)
        |>.continuousOn.mul hc1)) (fun n w hw ↦ ?_) fun w hw ↦ ?_).mul_left
          (2 * π * Complex.I)⁻¹
    · have e : ∮ w in C(c, r₁), -((w - z)⁻¹ * f w) = -∮ w in C(c, r₁), (w - z)⁻¹ * f w := by
        rw [← neg_one_mul, ← circleIntegral.integral_const_mul]
        simp
      rw [e, mul_neg] at h
      convert! h using 1
      ext n
      rw [coeff_eq hr hf hρ hρR h1 (lt_trans (by exact_mod_cast hz1.trans hz2) h2), coeff,
        circleIntegral.integral_const_mul]
      have : ∀ w : ℂ, (w - c) ^ (-(-(n + 1 : ℤ)) - 1) = (w - c) ^ n := fun w ↦ by
        rw [show (-(-(n + 1 : ℤ)) - 1) = (n : ℤ) by ring, zpow_natCast]
      simp only [this]
      ring
    · have hwn : ‖w - c‖ = r₁ := by rw [← dist_eq_norm, mem_sphere.1 hw]
      rw [norm_mul, norm_mul, norm_pow, hwn, norm_zpow,
        show (-(n + 1 : ℤ)) = -((n + 1 : ℕ) : ℤ) by push_cast; ring, zpow_neg, zpow_natCast]
      have hpos' : 0 < ‖z - c‖ := hr1.trans hz1
      calc (‖z - c‖ ^ (n + 1))⁻¹ * (r₁ ^ n * ‖f w‖)
          ≤ (‖z - c‖ ^ (n + 1))⁻¹ * (r₁ ^ n * M) := by gcongr; exact hM w hw
        _ = _ := by rw [div_pow, pow_succ]; field_simp
    · have hwn : ‖w - c‖ = r₁ := by rw [← dist_eq_norm, mem_sphere.1 hw]
      have hwz : w - z ≠ 0 := fun h0 ↦ by
        rw [sub_eq_zero.1 h0] at hwn; exact hz1.ne' hwn
      have hlt : ‖(w - c) / (z - c)‖ < 1 := by rwa [norm_div, hwn]
      have hs := (hasSum_geometric_of_norm_lt_one hlt).mul_right ((z - c)⁻¹ * f w)
      convert! hs using 1
      · ext n
        rw [show (-(n + 1 : ℤ)) = -((n + 1 : ℕ) : ℤ) by push_cast; ring, zpow_neg, zpow_natCast,
          div_pow, pow_succ]
        field_simp
      · have h3 : 1 - (w - c) / (z - c) = -(w - z) / (z - c) := by
          field_simp; ring
        rw [h3]
        field_simp
  have := HasSum.of_nat_of_neg_add_one (f := fun n : ℤ ↦ coeff f c ρ n * (z - c) ^ n) hpos hneg
  rw [← sub_eq_add_neg, ← mul_sub, cauchy_annulus hr hf h1 h2 hz1 hz2, ← mul_assoc,
    inv_mul_cancel₀ Complex.two_pi_I_ne_zero, one_mul] at this
  exact this

/-- Entry 65. Uniqueness of the Laurent expansion: if `f z = ∑_{n ∈ ℤ} b n (z - c)^n` on the circle
`|z - c| = ρ`, `ρ > 0`, then `b n` is the `n`-th Laurent coefficient computed on this circle. -/
theorem eq_coeff_of_hasSum {ρ : ℝ} (hρ : 0 < ρ) {b : ℤ → ℂ}
    (h : ∀ z ∈ sphere c ρ, HasSum (fun n : ℤ ↦ b n * (z - c) ^ n) (f z)) (m : ℤ) :
    b m = coeff f c ρ m := by
  have hsum : Summable fun n : ℤ ↦ ‖b n‖ * ρ ^ n := by
    have := (h (c + ρ) (by simp [abs_of_pos hρ])).summable.norm
    simpa [abs_of_pos hρ] using this
  have hne : ∀ w ∈ sphere c ρ, w - c ≠ 0 := fun w hw ↦
    norm_pos_iff.1 (by rwa [← dist_eq_norm, mem_sphere.1 hw])
  have hint := hasSum_circleIntegral (c := c) hρ.le
    (F := fun (n : ℤ) w ↦ b n * (w - c) ^ (n - m - 1)) (G := fun w ↦ (w - c) ^ (-m - 1) * f w)
    (u := fun n ↦ ‖b n‖ * ρ ^ n * ρ ^ (-m - 1)) (hsum.mul_right _) (fun n ↦ ?_) (fun n w hw ↦ ?_)
    fun w hw ↦ ?_
  · have hone : HasSum (fun n : ℤ ↦ ∮ w in C(c, ρ), b n * (w - c) ^ (n - m - 1))
        (b m * (2 * π * Complex.I)) := by
      convert! hasSum_single (f := fun n : ℤ ↦ ∮ w in C(c, ρ), b n * (w - c) ^ (n - m - 1)) m
        (fun n hn ↦ ?_) using 1
      · rw [circleIntegral.integral_const_mul]
        congr 1
        rw [← circleIntegral.integral_sub_center_inv c hρ.ne']
        refine circleIntegral.integral_congr hρ.le fun w _ ↦ ?_
        simp
      · rw [circleIntegral.integral_const_mul,
          circleIntegral.integral_sub_zpow_of_ne (by omega), mul_zero]
    have := hint.unique hone
    rw [coeff, this, mul_comm (b m), ← mul_assoc, inv_mul_cancel₀ Complex.two_pi_I_ne_zero, one_mul]
  · exact continuousOn_const.mul (ContinuousOn.zpow₀ (by fun_prop) _ fun w hw ↦ Or.inl (hne w hw))
  · have hwn : ‖w - c‖ = ρ := by rw [← dist_eq_norm, mem_sphere.1 hw]
    rw [norm_mul, norm_zpow, hwn, mul_assoc, ← zpow_add₀ hρ.ne']
    exact le_of_eq (by congr 2; ring)
  · convert! (h w hw).mul_left ((w - c) ^ (-m - 1)) using 1
    ext n
    rw [show n - m - 1 = (-m - 1) + n by ring, zpow_add₀ (hne w hw)]
    ring

end Undergrad.Laurent
