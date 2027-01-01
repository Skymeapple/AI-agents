import Undergrad.ComplexPrimitive

/-!
# Bôcher's theorem on positive harmonic functions

A positive harmonic function on a punctured neighbourhood of a point of the plane is a multiple of the logarithm of the
distance to the point plus a function that is harmonic also at the point.
-/

set_option autoImplicit false

open Filter Topology Set Metric InnerProductSpace
open Complex (exp I re im)

namespace Thousand.Bocher

/-- The left half plane `{ζ | Re ζ < L}`. -/
def HP (L : ℝ) : Set ℂ := {ζ | ζ.re < L}

theorem isOpen_HP (L : ℝ) : IsOpen (HP L) := isOpen_lt Complex.continuous_re continuous_const

theorem convex_HP (L : ℝ) : Convex ℝ (HP L) := convex_halfSpace_re_lt L

theorem nonempty_HP (L : ℝ) : (HP L).Nonempty := ⟨((L - 1 : ℝ) : ℂ), by simp [HP]⟩

theorem add_mem {L : ℝ} {ζ : ℂ} (h : ζ ∈ HP L) : ζ + 2 * Real.pi * I ∈ HP L := by
  simpa [HP] using h

theorem primitive_HP (L : ℝ) {f : ℂ → ℂ} (hf : DifferentiableOn ℂ f (HP L)) :
    ∃ F : ℂ → ℂ, ∀ z ∈ HP L, HasDerivAt F (f z) z := by
  refine Undergrad.Primitive.exists_primitive_of_isSimplyConnected (isOpen_HP L) ?_ hf
  haveI : ContractibleSpace (HP L) := (convex_HP L).contractibleSpace (nonempty_HP L)
  exact SimplyConnectedSpace.ofContractible _

theorem const_HP (L : ℝ) {f : ℂ → ℂ} (hf : ∀ z ∈ HP L, HasDerivAt f 0 z) : ∃ c, ∀ z ∈ HP L, f z = c :=
  (isOpen_HP L).exists_is_const_of_deriv_eq_zero (convex_HP L).isPreconnected
    (fun z hz => (hf z hz).differentiableAt.differentiableWithinAt) fun z hz => (hf z hz).deriv

theorem exp_mem {r : ℝ} (hr : 0 < r) {ζ : ℂ} : ζ ∈ HP (Real.log r) ↔ exp ζ ∈ ball (0 : ℂ) r := by
  rw [mem_ball_zero_iff, Complex.norm_exp, HP, mem_ofPred_eq, Real.lt_log_iff_exp_lt hr]

/-- A holomorphic function on the half plane with the period `2πi` is a function of `exp ζ`. -/
theorem descend {r : ℝ} (hr : 0 < r) {K : ℂ → ℂ} (hK : DifferentiableOn ℂ K (HP (Real.log r)))
    (hp : ∀ ζ ∈ HP (Real.log r), K (ζ + 2 * Real.pi * I) = K ζ) :
    ∃ q : ℂ → ℂ, DifferentiableOn ℂ q (ball 0 r \ {0}) ∧ ∀ ζ ∈ HP (Real.log r), q (exp ζ) = K ζ := by
  classical
  set L := Real.log r with hL
  let K' : ℂ → ℂ := fun ζ => if ζ ∈ HP L then K ζ else 0
  have hper : Function.Periodic K' (2 * Real.pi * I) := by
    intro ζ
    by_cases h : ζ ∈ HP L
    · simp only [K', if_pos h, if_pos (add_mem h), hp ζ h]
    · have h' : ζ + 2 * Real.pi * I ∉ HP L := by simpa [HP] using h
      simp only [K', if_neg h, if_neg h']
  have hq : ∀ ζ ∈ HP L, K' (Complex.log (exp ζ)) = K ζ := by
    intro ζ hζ
    obtain ⟨n, hn⟩ := Complex.exp_eq_exp_iff_exists_int.1 (Complex.exp_log (Complex.exp_ne_zero ζ))
    rw [hn, hper.int_mul n ζ]
    simp only [K', if_pos hζ]
  refine ⟨fun z => K' (Complex.log z), fun z₀ hz₀ => ?_, hq⟩
  have h0 : z₀ ≠ 0 := hz₀.2
  set lam : ℂ → ℂ := fun z => Complex.log (z / z₀) + Complex.log z₀ with hlam
  have hlam0 : lam z₀ = Complex.log z₀ := by simp [hlam, h0]
  have hd : DifferentiableAt ℂ lam z₀ := by
    refine DifferentiableAt.add_const _ (DifferentiableAt.clog (by fun_prop) ?_)
    rw [div_self h0]; simp
  have hexp : ∀ᶠ z in 𝓝 z₀, exp (lam z) = z := by
    filter_upwards [isOpen_ne.mem_nhds h0] with z hz
    have hz' : z ≠ 0 := hz
    rw [hlam, Complex.exp_add, Complex.exp_log (div_ne_zero hz' h0), Complex.exp_log h0, div_mul_cancel₀ _ h0]
  have hmem : Complex.log z₀ ∈ HP L := by
    rw [hL, exp_mem hr, Complex.exp_log h0]; exact hz₀.1
  have hmem' : ∀ᶠ z in 𝓝 z₀, lam z ∈ HP L :=
    hd.continuousAt.eventually_mem ((isOpen_HP L).mem_nhds (by rwa [hlam0]))
  have h1 : DifferentiableAt ℂ (fun z => K (lam z)) z₀ := by
    refine DifferentiableAt.comp z₀ (hK.differentiableAt ((isOpen_HP L).mem_nhds ?_)) hd
    rwa [hlam0]
  refine (h1.congr_of_eventuallyEq ?_).differentiableWithinAt
  filter_upwards [hexp, hmem'] with z h2 h3
  rw [← hq _ h3, h2]

/-- A nonvanishing function with a pole or a removable singularity whose logarithm is single valued extends
analytically. -/
theorem exists_log {r : ℝ} (hr : 0 < r) {H : ℂ → ℂ} (hH : DifferentiableOn ℂ H (HP (Real.log r)))
    (hp : ∀ ζ ∈ HP (Real.log r), H (ζ + 2 * Real.pi * I) = H ζ) {k : ℕ}
    (hb : ∀ ζ ∈ HP (Real.log r), ‖exp (k * ζ - H ζ)‖ ≤ 1) :
    ∃ ρ > 0, ρ ≤ r ∧ ∃ ℓ : ℂ → ℂ, AnalyticAt ℂ ℓ 0 ∧ ∀ ζ ∈ HP (Real.log ρ), H ζ = ℓ (exp ζ) := by
  obtain ⟨q, hq, hqe⟩ := descend hr (K := fun ζ => exp (k * ζ - H ζ)) (by fun_prop) (fun ζ hζ => by
    rw [hp ζ hζ, Complex.exp_eq_exp_iff_exists_int]
    exact ⟨k, by push_cast; ring⟩)
  have hball : ball (0 : ℂ) r ∈ 𝓝 0 := ball_mem_nhds _ hr
  have hqv (z : ℂ) (hz : z ∈ ball (0 : ℂ) r \ {0}) : Complex.log z ∈ HP (Real.log r) ∧
      q z = exp (k * Complex.log z - H (Complex.log z)) := by
    have h1 : exp (Complex.log z) = z := Complex.exp_log hz.2
    have h2 : Complex.log z ∈ HP (Real.log r) := by rw [exp_mem hr, h1]; exact hz.1
    exact ⟨h2, by rw [← hqe _ h2, h1]⟩
  have hext := Complex.differentiableOn_update_limUnder_of_bddAbove hball hq ⟨1, by
    rintro _ ⟨z, hz, rfl⟩
    obtain ⟨h2, h3⟩ := hqv z hz
    simp only [Function.comp_apply]
    rw [h3]; exact hb _ h2⟩
  set p := Function.update q 0 (limUnder (𝓝[≠] 0) q) with hpdef
  have hpan : AnalyticAt ℂ p 0 := hext.analyticAt hball
  have hpq (z : ℂ) (hz : z ≠ 0) : p z = q z := Function.update_of_ne hz _ _
  have hne : ¬ ∀ᶠ z in 𝓝 0, p z = 0 := by
    intro h
    have h1 : ∀ᶠ z in 𝓝[≠] (0 : ℂ), p z = 0 := h.filter_mono nhdsWithin_le_nhds
    have h2 : ∀ᶠ z in 𝓝[≠] (0 : ℂ), z ∈ ball (0 : ℂ) r \ {0} :=
      inter_mem (mem_nhdsWithin_of_mem_nhds hball) self_mem_nhdsWithin
    obtain ⟨z, h3, h4⟩ := (h1.and h2).exists
    rw [hpq z h4.2, (hqv z h4).2] at h3
    exact Complex.exp_ne_zero _ h3
  obtain ⟨n, h, hh, hh0, hph⟩ := hpan.exists_eventuallyEq_pow_smul_ne_zero_iff.2 hne
  -- the logarithm of `h`
  set m : ℂ → ℂ := fun z => Complex.log (h z / h 0) + Complex.log (h 0) with hm
  have hman : AnalyticAt ℂ m 0 := by
    refine (AnalyticAt.clog (hh.div analyticAt_const hh0) ?_).add analyticAt_const
    change h 0 / h 0 ∈ _
    rw [div_self hh0]; simp
  have hmh : ∀ᶠ z in 𝓝 0, exp (m z) = h z := by
    filter_upwards [hh.continuousAt.eventually_ne hh0] with z hz
    rw [hm, Complex.exp_add, Complex.exp_log (div_ne_zero hz hh0), Complex.exp_log hh0, div_mul_cancel₀ _ hh0]
  obtain ⟨ρ', hρ', hρ⟩ := Metric.eventually_nhds_iff_ball.1 ((hph.and hmh).and hman.eventually_analyticAt)
  set ρ := min ρ' r with hρdef
  have hρ0 : 0 < ρ := lt_min hρ' hr
  have hsub : HP (Real.log ρ) ⊆ HP (Real.log r) := fun ζ hζ =>
    lt_of_lt_of_le hζ (Real.log_le_log hρ0 (min_le_right _ _))
  have hV (ζ : ℂ) (hζ : ζ ∈ HP (Real.log ρ)) : exp ζ ∈ ball (0 : ℂ) ρ' :=
    ball_subset_ball (min_le_left _ _) ((exp_mem hρ0).1 hζ)
  set W : ℂ → ℂ := fun ζ => k * ζ - H ζ - n * ζ - m (exp ζ) with hW
  have hWexp (ζ : ℂ) (hζ : ζ ∈ HP (Real.log ρ)) : exp (W ζ) = 1 := by
    obtain ⟨⟨h1, h2⟩, -⟩ := hρ _ (hV ζ hζ)
    rw [hpq _ (Complex.exp_ne_zero ζ), hqe ζ (hsub hζ), sub_zero, smul_eq_mul, ← h2, ← Complex.exp_nat_mul,
      ← Complex.exp_add] at h1
    change exp (k * ζ - H ζ - n * ζ - m (exp ζ)) = 1
    rw [show (k * ζ - H ζ - n * ζ - m (exp ζ) : ℂ) = (k * ζ - H ζ) - (n * ζ + m (exp ζ)) by ring, Complex.exp_sub, h1,
      div_self (Complex.exp_ne_zero _)]
  have hWd (ζ : ℂ) (hζ : ζ ∈ HP (Real.log ρ)) : HasDerivAt W 0 ζ := by
    have h1 : DifferentiableAt ℂ H ζ := hH.differentiableAt ((isOpen_HP _).mem_nhds (hsub hζ))
    have h2 : DifferentiableAt ℂ (fun ζ => m (exp ζ)) ζ :=
      DifferentiableAt.comp ζ (hρ _ (hV ζ hζ)).2.differentiableAt Complex.differentiableAt_exp
    have h3 : DifferentiableAt ℂ W ζ :=
      (((differentiableAt_id.const_mul (k : ℂ)).sub h1).sub (differentiableAt_id.const_mul (n : ℂ))).sub h2
    have h4 := h3.hasDerivAt.cexp
    have h5 : HasDerivAt (fun ζ => exp (W ζ)) 0 ζ := by
      refine (hasDerivAt_const ζ (1 : ℂ)).congr_of_eventuallyEq ?_
      filter_upwards [(isOpen_HP _).mem_nhds hζ] with w hw using hWexp w hw
    have h6 := h4.unique h5
    rw [hWexp ζ hζ, one_mul] at h6
    rw [← h6]; exact h3.hasDerivAt
  obtain ⟨c, hc⟩ := const_HP _ hWd
  have hnk : (k : ℂ) = n := by
    obtain ⟨ζ, hζ⟩ := nonempty_HP (Real.log ρ)
    have h1 := (hc _ (add_mem hζ)).trans (hc _ hζ).symm
    simp only [hW] at h1
    rw [hp ζ (hsub hζ), Complex.exp_add, Complex.exp_two_pi_mul_I, mul_one] at h1
    have h2 : ((k : ℂ) - n) * (2 * Real.pi * I) = 0 := by linear_combination h1
    rcases mul_eq_zero.1 h2 with h3 | h3
    · exact sub_eq_zero.1 h3
    · exact absurd h3 Complex.two_pi_I_ne_zero
  refine ⟨ρ, hρ0, min_le_right _ _, fun z => -m z - c, hman.neg.sub analyticAt_const, fun ζ hζ => ?_⟩
  have := hc ζ hζ
  simp only [hW, hnk] at this
  linear_combination -this

/-- Q5005143, **Bôcher's theorem** (for positive harmonic functions in the plane): let `D` be an open subset of the plane,
`x₀ ∈ D`, and let `u` be a harmonic function on `D ∖ {x₀}` with nonnegative values. Then there are a number `a ≥ 0` and a
harmonic function `h` on all of `D` such that `u z = a log (1 / |z - x₀|) + h z` for all `z ∈ D`, `z ≠ x₀`. -/
theorem bocher {D : Set ℂ} (hD : IsOpen D) {x₀ : ℂ} (hx : x₀ ∈ D) {u : ℂ → ℝ} (hu : HarmonicOnNhd u (D \ {x₀}))
    (hpos : ∀ z ∈ D \ {x₀}, 0 ≤ u z) :
    ∃ a : ℝ, 0 ≤ a ∧ ∃ h : ℂ → ℝ, HarmonicOnNhd h D ∧ ∀ z ∈ D \ {x₀}, u z = a * Real.log (1 / ‖z - x₀‖) + h z := by
  classical
  obtain ⟨r', hr', hrD⟩ := Metric.isOpen_iff.1 hD x₀ hx
  set r := min r' 1 with hrdef
  have hr : 0 < r := lt_min hr' one_pos
  have hL0 : Real.log r ≤ 0 := Real.log_nonpos hr.le (min_le_right _ _)
  set U := HP (Real.log r) with hU
  have hmem (ζ : ℂ) (hζ : ζ ∈ U) : x₀ + exp ζ ∈ D \ {x₀} := by
    refine ⟨hrD ?_, by simp [Complex.exp_ne_zero]⟩
    rw [mem_ball_iff_norm, add_sub_cancel_left]
    exact (mem_ball_zero_iff.1 ((exp_mem hr).1 hζ)).trans_le (min_le_left _ _)
  -- the holomorphic function whose real part is the pull-back of `u`
  set P : ℂ → ℂ := Complex.ofRealCLM ∘ (fderiv ℝ u · 1) - I • Complex.ofRealCLM ∘ (fderiv ℝ u · I) with hP
  have hPd (ζ : ℂ) (hζ : ζ ∈ U) : DifferentiableAt ℂ (fun ζ => P (x₀ + exp ζ) * exp ζ) ζ := by
    refine DifferentiableAt.mul ?_ Complex.differentiableAt_exp
    exact DifferentiableAt.comp ζ (HarmonicAt.differentiableAt_complex_partial (hu _ (hmem ζ hζ)))
      (Complex.differentiableAt_exp.const_add _)
  obtain ⟨G, hG⟩ := primitive_HP (Real.log r) (f := fun ζ => P (x₀ + exp ζ) * exp ζ) fun ζ hζ =>
    (hPd ζ hζ).differentiableWithinAt
  have hPre (z w : ℂ) : (P z * w).re = fderiv ℝ u z w := by
    have h1 : w = w.re • (1 : ℂ) + w.im • I := by simp [Complex.re_add_im]
    conv_rhs => rw [h1, map_add, map_smul, map_smul]
    simp [hP]; ring
  have hdiff (ζ : ℂ) (hζ : ζ ∈ U) : HasFDerivAt (fun ζ => (G ζ).re - u (x₀ + exp ζ)) (0 : ℂ →L[ℝ] ℝ) ζ := by
    have h1 := Complex.reCLM.hasFDerivAt.comp ζ ((hG ζ hζ).hasFDerivAt.restrictScalars ℝ)
    have h2 := ((hu _ (hmem ζ hζ)).1.differentiableAt two_ne_zero).hasFDerivAt.comp ζ
      (((Complex.hasDerivAt_exp ζ).const_add x₀).hasFDerivAt.restrictScalars ℝ)
    refine (h1.sub h2).congr_fderiv ?_
    ext1 a
    have := hPre (x₀ + exp ζ) (a * exp ζ)
    simp only [FunLike.coe_sub, Pi.sub_apply, ContinuousLinearMap.comp_apply, ContinuousLinearMap.coe_restrictScalars',
      ContinuousLinearMap.toSpanSingleton_apply, smul_eq_mul, Complex.reCLM_apply, FunLike.coe_zero, Pi.zero_apply]
    rw [← this, sub_eq_zero]; congr 1; ring
  obtain ⟨c₀, hc₀⟩ := (isOpen_HP (Real.log r)).exists_is_const_of_fderiv_eq_zero (𝕜 := ℝ) (convex_HP _).isPreconnected
    (fun ζ hζ => (hdiff ζ hζ).differentiableAt.differentiableWithinAt) fun ζ hζ => (hdiff ζ hζ).fderiv
  -- the period
  obtain ⟨c, hc⟩ := const_HP (Real.log r) (f := fun ζ => G (ζ + 2 * Real.pi * I) - G ζ) fun ζ hζ => by
    have h1 := (hG _ (add_mem hζ)).comp_add_const ζ (2 * Real.pi * I)
    have h2 := h1.sub (hG ζ hζ)
    simp only [Complex.exp_add, Complex.exp_two_pi_mul_I, mul_one, sub_self] at h2
    exact h2
  have hcre : c.re = 0 := by
    obtain ⟨ζ, hζ⟩ := nonempty_HP (Real.log r)
    have h1 := hc₀ ζ hζ
    have h2 := hc₀ _ (add_mem hζ)
    rw [← hc ζ hζ, Complex.sub_re]
    simp only [Complex.exp_add, Complex.exp_two_pi_mul_I, mul_one] at h1 h2
    linarith
  set b : ℝ := c.im / (2 * Real.pi) with hb
  have hpi : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  have hcb : c = b * (2 * Real.pi * I) := by
    have : c = c.im * I := by
      conv_lhs => rw [← Complex.re_add_im c, hcre]
      simp
    rw [this, hb]; push_cast; field_simp
  set H : ℂ → ℂ := fun ζ => G ζ - b * ζ - c₀ with hH
  obtain ⟨k, hk⟩ := exists_nat_ge (-b)
  obtain ⟨ρ, hρ, hρr, ℓ, hℓ, hHℓ⟩ := exists_log hr (H := H) (k := k)
    (((show DifferentiableOn ℂ G (HP (Real.log r)) from
      fun ζ hζ => (hG ζ hζ).differentiableAt.differentiableWithinAt).sub
      (by fun_prop)).sub_const _)
    (fun ζ hζ => by
      have := hc ζ hζ
      simp only [hH]
      rw [hcb] at this
      linear_combination this)
    (fun ζ hζ => by
      rw [Complex.norm_exp, Real.exp_le_one_iff]
      have h1 := hc₀ ζ hζ
      have h2 := hpos _ (hmem ζ hζ)
      have h3 : ζ.re < Real.log r := hζ
      have h4 : (k * ζ - H ζ : ℂ).re = k * ζ.re - ((G ζ).re - b * ζ.re - c₀) := by simp [hH]
      rw [h4]
      nlinarith)
  -- the formula near `x₀`
  have hnear (z : ℂ) (hz : z ∈ ball x₀ ρ) (hz0 : z ≠ x₀) : u z = b * Real.log ‖z - x₀‖ + (ℓ (z - x₀)).re := by
    have h0 : z - x₀ ≠ 0 := sub_ne_zero.2 hz0
    have h1 : Complex.log (z - x₀) ∈ HP (Real.log ρ) := by
      rw [exp_mem hρ, Complex.exp_log h0, mem_ball_zero_iff]; exact mem_ball_iff_norm.1 hz
    have h1' : Complex.log (z - x₀) ∈ HP (Real.log r) := lt_of_lt_of_le h1 (Real.log_le_log hρ hρr)
    have h2 := hc₀ _ h1'
    have h3 := congrArg re (hHℓ _ h1)
    simp only [hH] at h3
    rw [Complex.exp_log h0] at h2 h3
    rw [add_sub_cancel] at h2
    simp only [Complex.sub_re, Complex.re_ofReal_mul, Complex.ofReal_re, Complex.log_re] at h3
    linarith
  set h : ℂ → ℝ := fun z => if z = x₀ then (ℓ 0).re else u z - b * Real.log ‖z - x₀‖ with hh
  have hhx : h =ᶠ[𝓝 x₀] fun z => (ℓ (z - x₀)).re := by
    filter_upwards [ball_mem_nhds x₀ hρ] with z hz
    by_cases hz0 : z = x₀
    · simp [hh, hz0]
    · simp only [hh, if_neg hz0]; rw [hnear z hz hz0]; ring
  have hb0 : b ≤ 0 := by
    by_contra hb0
    rw [not_le] at hb0
    have h1 : Tendsto (fun z : ℂ => b * Real.log ‖z - x₀‖ + (ℓ (z - x₀)).re) (𝓝[≠] x₀) atBot := by
      have h2 : Tendsto (fun z : ℂ => ‖z - x₀‖) (𝓝[≠] x₀) (𝓝[≠] 0) :=
      (tendsto_norm_sub_self_nhdsNE x₀).mono_right (nhdsWithin_mono _ fun _ h => ne_of_gt h)
      have h3 := (Real.tendsto_log_nhdsNE_zero.comp h2).const_mul_atBot hb0
      refine h3.atBot_add (C := (ℓ 0).re) ?_
      have h4 : ContinuousAt (fun z : ℂ => (ℓ (z - x₀)).re) x₀ := by
        refine Complex.continuous_re.continuousAt.comp ?_
        refine ContinuousAt.comp (f := fun z => z - x₀) (g := ℓ) ?_ (by fun_prop)
        simpa using hℓ.continuousAt
      have h5 := h4.tendsto
      simp only [sub_self] at h5
      exact h5.mono_left nhdsWithin_le_nhds
    have h2 : ∀ᶠ z in 𝓝[≠] x₀, z ∈ ball x₀ (min ρ r') \ {x₀} :=
      inter_mem (mem_nhdsWithin_of_mem_nhds (ball_mem_nhds _ (lt_min hρ hr'))) self_mem_nhdsWithin
    obtain ⟨z, h3, h4⟩ := ((h1.eventually_lt_atBot 0).and h2).exists
    rw [← hnear z (ball_subset_ball (min_le_left _ _) h4.1) h4.2] at h3
    exact h3.not_ge (hpos z ⟨hrD (ball_subset_ball (min_le_right _ _) h4.1), h4.2⟩)
  refine ⟨-b, by linarith, h, fun z hz => ?_, fun z hz => ?_⟩
  · by_cases hz0 : z = x₀
    · rw [hz0, harmonicAt_congr_nhds hhx]
      refine AnalyticAt.harmonicAt_re (f := fun z => ℓ (z - x₀)) ?_
      exact AnalyticAt.comp (g := ℓ) (f := fun z => z - x₀) (by simpa using hℓ) (by fun_prop)
    · have h1 : h =ᶠ[𝓝 z] u - b • fun z => Real.log ‖z - x₀‖ := by
        filter_upwards [isOpen_ne.mem_nhds hz0] with w hw
        have hw' : w ≠ x₀ := hw
        simp [hh, if_neg hw']
      rw [harmonicAt_congr_nhds h1]
      refine (hu z ⟨hz, hz0⟩).sub (HarmonicAt.const_smul ?_)
      exact AnalyticAt.harmonicAt_log_norm (f := fun z => z - x₀) (by fun_prop) (sub_ne_zero.2 hz0)
  · simp only [hh, if_neg (show z ≠ x₀ from hz.2)]
    rw [one_div, Real.log_inv]; ring

end Thousand.Bocher
