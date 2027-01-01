import Undergrad.ComplexResidue
import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.SpecialFunctions.Complex.LogDeriv
import Mathlib.Tactic

/-!
# The argument principle and Rouché's theorem
-/

open Set Filter Topology Metric Undergrad.Contour Undergrad.Residue

namespace Thousand.Rouche

variable {γ : ℝ → ℂ} {a b : ℝ} {U : Set ℂ} {f g : ℂ → ℂ}

/-- The zeros of `f`, each counted with its multiplicity (`analyticOrderNatAt f z`) and with the winding
number of the closed curve `γ` around it. For a simple closed curve with positive orientation the
winding number is `1` inside and `0` outside, so that this is the number of zeros of `f` inside `γ`. -/
noncomputable def zeroCount (f : ℂ → ℂ) (γ : ℝ → ℂ) (a b : ℝ) : ℂ :=
  ∑ᶠ z, windingNumber γ a b z * (analyticOrderNatAt f z : ℂ)

theorem eq_zero_of_norm_lt_one (hγ : IsCurve γ a b) (hcl : γ a = γ b) {z : ℂ}
    (hz : z ∉ γ '' Icc a b) (h : ‖windingNumber γ a b z‖ < 1) : windingNumber γ a b z = 0 := by
  obtain ⟨n, hn⟩ := exists_int_windingNumber hγ hcl hz
  rw [hn] at h ⊢
  have : |n| < 1 := by
    have h1 : ‖(n : ℂ)‖ = ((|n| : ℤ) : ℝ) := by simp
    rw [h1] at h; exact_mod_cast h
  rw [Int.abs_lt_one_iff.1 this, Int.cast_zero]

/-- The curve together with the points around which it winds is compact. -/
theorem isCompact_hull (hγ : IsCurve γ a b) (hcl : γ a = γ b) :
    IsCompact (γ '' Icc a b ∪ {z | windingNumber γ a b z ≠ 0}) := by
  have hlim : Tendsto (windingNumber γ a b) (cocompact ℂ) (𝓝 0) := by
    have := (tendsto_cauchyTransform (f := fun _ ↦ 1) hγ
      continuousOn_const).const_mul ((2 * Real.pi * Complex.I : ℂ)⁻¹)
    rw [mul_zero] at this
    exact this
  obtain ⟨T, hT, hTn⟩ := mem_cocompact.1 (hlim (Metric.ball_mem_nhds 0 one_pos))
  have hopen : IsOpen (γ '' Icc a b)ᶜ := hγ.isCompact_image.isClosed.isOpen_compl
  refine (hγ.isCompact_image.union hT).of_isClosed_subset ?_ ?_
  · rw [← isOpen_compl_iff]
    have e : (γ '' Icc a b ∪ {z | windingNumber γ a b z ≠ 0})ᶜ =
        (γ '' Icc a b)ᶜ ∩ windingNumber γ a b ⁻¹' ball 0 1 := by
      ext z
      simp only [compl_union, mem_inter_iff, mem_compl_iff, mem_ofPred_eq, not_not, mem_preimage,
        mem_ball_zero_iff]
      exact and_congr_right fun h => ⟨fun h0 => by simp [h0], eq_zero_of_norm_lt_one hγ hcl h⟩
    rw [e]
    exact (differentiableOn_windingNumber hγ).continuousOn.isOpen_inter_preimage hopen isOpen_ball
  · rintro z (hz | hz)
    · exact Or.inl hz
    · by_contra hcon
      simp only [mem_union, not_or] at hcon
      exact hz (eq_zero_of_norm_lt_one hγ hcl hcon.1 (by simpa using hTn hcon.2))

/-- A holomorphic function has only finitely many zeros of finite order in a compact set. -/
theorem finite_zeros (hU : IsOpen U) (hf : DifferentiableOn ℂ f U) {K : Set ℂ} (hK : IsCompact K)
    (hKU : K ⊆ U) : {z ∈ K | analyticOrderNatAt f z ≠ 0}.Finite := by
  by_contra hinf
  obtain ⟨p, hpK, hp⟩ := Set.Infinite.exists_accPt_of_subset_isCompact hinf hK (sep_subset _ _)
  have hpa := hf.analyticAt (hU.mem_nhds (hKU hpK))
  rw [accPt_iff_frequently_nhdsNE] at hp
  have h1 := hpa.frequently_zero_iff_eventually_zero.1
    (hp.mono fun z hz => apply_eq_zero_of_analyticOrderNatAt_ne_zero hz.2)
  obtain ⟨z, hz, hz0⟩ :=
    (hp.and_eventually (h1.eventually_nhds.filter_mono nhdsWithin_le_nhds)).exists
  exact hz.2 (by rw [analyticOrderNatAt, analyticOrderAt_eq_top.2 hz0]; rfl)

/-- The residue of `f' / f` at a zero of finite order is the order. -/
theorem residue_logDeriv {c : ℂ} (hf : AnalyticAt ℂ f c) (h : analyticOrderAt f c ≠ ⊤) :
    residue (logDeriv f) c = analyticOrderNatAt f c := by
  obtain ⟨g, hg, hg0, hfg⟩ := hf.analyticOrderAt_ne_top.1 h
  set m := analyticOrderNatAt f c
  have hgne := hg.continuousAt.eventually_ne hg0
  have h1 : residue (logDeriv f) c = (fun z => (m : ℂ) + (z - c) * logDeriv g z) c := by
    refine residue_of_simple_pole (g := fun z => (m : ℂ) + (z - c) * logDeriv g z) ?_ ?_
    · filter_upwards [hg.eventually_analyticAt, hgne] with z hz hz0
      have := hz.deriv.differentiableAt
      have := hz.differentiableAt
      simp only [logDeriv]
      fun_prop (disch := assumption)
    · filter_upwards [hfg.eventually_nhds.filter_mono nhdsWithin_le_nhds,
        hgne.filter_mono nhdsWithin_le_nhds, hg.eventually_analyticAt.filter_mono nhdsWithin_le_nhds,
        self_mem_nhdsWithin] with z hz hz0 hza hzc
      have hzc' : z - c ≠ 0 := sub_ne_zero.2 hzc
      have e : logDeriv f z = logDeriv (fun z => (z - c) ^ m * g z) z := by
        rw [logDeriv_apply, logDeriv_apply, Filter.EventuallyEq.deriv_eq hz,
          Filter.Eventually.self_of_nhds hz]; rfl
      rw [e, logDeriv_fun_mul (f := fun z => (z - c) ^ m) (g := g) z (pow_ne_zero m hzc') hz0
        (by fun_prop) hza.differentiableAt, logDeriv_fun_pow (by fun_prop)]
      have e2 : logDeriv (fun z => z - c) z = 1 / (z - c) := by
        rw [logDeriv_apply]; simp
      rw [e2]; field_simp
  rw [h1]; simp

/-- **The argument principle**: if `f` is holomorphic on the open set `U` and `γ` is a closed curve in `U`
which is null-homologous in `U` and does not meet the zeros of `f`, then
`(2 π i)⁻¹ ∫_γ f' / f` is the number of zeros of `f`, counted with multiplicities and winding numbers. -/
theorem argument_principle (hU : IsOpen U) (hf : DifferentiableOn ℂ f U) (hγ : IsCurve γ a b)
    (hcl : γ a = γ b) (hγU : γ '' Icc a b ⊆ U) (h0 : ∀ z ∉ U, windingNumber γ a b z = 0)
    (hne : ∀ z ∈ γ '' Icc a b, f z ≠ 0) :
    contourIntegral (logDeriv f) γ a b = 2 * Real.pi * Complex.I * zeroCount f γ a b := by
  have han : ∀ z ∈ U, AnalyticAt ℂ f z := fun z hz => hf.analyticAt (hU.mem_nhds hz)
  set K := γ '' Icc a b ∪ {z | windingNumber γ a b z ≠ 0} with hKdef
  have hK : IsCompact K := isCompact_hull hγ hcl
  have hKU : K ⊆ U := union_subset hγU fun z hz => by_contra fun h => hz (h0 z h)
  obtain ⟨V, hV, hKV, hVU, hVc⟩ := exists_open_between_and_isCompact_closure hK hU hKU
  have hVU' : V ⊆ U := subset_closure.trans hVU
  have hfin : {z ∈ V | analyticOrderNatAt f z ≠ 0}.Finite :=
    (finite_zeros hU hf hVc hVU).subset fun z hz => ⟨subset_closure hz.1, hz.2⟩
  have hS {z : ℂ} : z ∈ hfin.toFinset ↔ z ∈ V ∧ analyticOrderNatAt f z ≠ 0 := by simp
  have hdiff : DifferentiableOn ℂ (logDeriv f) (V \ (hfin.toFinset : Set ℂ)) := by
    intro z hz
    have hz2 : analyticOrderNatAt f z = 0 := by
      by_contra h; exact hz.2 (Finset.mem_coe.2 (hS.2 ⟨hz.1, h⟩))
    have hza := han z (hVU' hz.1)
    rcases eq_or_ne (analyticOrderAt f z) ⊤ with ht | ht
    · have h1 := analyticOrderAt_eq_top.1 ht
      have h2 : logDeriv f =ᶠ[𝓝 z] fun _ => 0 := by
        filter_upwards [h1] with w hw
        rw [logDeriv_apply, hw, div_zero]
      exact (h2.differentiableAt_iff.2 (differentiableAt_const _)).differentiableWithinAt
    · have h1 : f z ≠ 0 := by
        rw [← hza.analyticOrderAt_eq_zero, ← Nat.cast_analyticOrderNatAt ht, hz2]; rfl
      exact (hza.deriv.differentiableAt.div hza.differentiableAt h1).differentiableWithinAt
  have hγV : γ '' Icc a b ⊆ V \ (hfin.toFinset : Set ℂ) := fun z hz =>
    ⟨hKV (Or.inl hz), fun h => hne z hz (apply_eq_zero_of_analyticOrderNatAt_ne_zero
      (hS.1 (Finset.mem_coe.1 h)).2)⟩
  rw [residue_theorem hV (fun z hz => (hS.1 (Finset.mem_coe.1 hz)).1) hdiff hγ hcl hγV
    fun z hz => by_contra fun h => hz (hKV (Or.inr h)), zeroCount]
  congr 1
  rw [finsum_eq_sum_of_support_subset (s := hfin.toFinset)]
  · refine Finset.sum_congr rfl fun z hz => ?_
    rw [residue_logDeriv (han z (hVU' (hS.1 hz).1)) fun h => (hS.1 hz).2 (by simp [analyticOrderNatAt, h])]
  · intro z hz
    rw [Function.mem_support] at hz
    exact Finset.mem_coe.2 (hS.2 ⟨hKV (Or.inr (left_ne_zero_of_mul hz)),
      by exact_mod_cast right_ne_zero_of_mul hz⟩)

/-- Only finitely many points contribute to `zeroCount`. -/
theorem finite_support (hU : IsOpen U) (hf : DifferentiableOn ℂ f U) (hγ : IsCurve γ a b)
    (hcl : γ a = γ b) (hγU : γ '' Icc a b ⊆ U) (h0 : ∀ z ∉ U, windingNumber γ a b z = 0) :
    (Function.support fun z => windingNumber γ a b z * (analyticOrderNatAt f z : ℂ)).Finite := by
  refine (finite_zeros hU hf (isCompact_hull hγ hcl)
    (union_subset hγU fun z hz => by_contra fun h => hz (h0 z h))).subset fun z hz => ?_
  rw [Function.mem_support] at hz
  exact ⟨Or.inr (left_ne_zero_of_mul hz), by exact_mod_cast right_ne_zero_of_mul hz⟩

theorem mem_slitPlane {w : ℂ} (h : ‖w - 1‖ < ‖w‖ + 1) : w ∈ Complex.slitPlane := by
  rw [Complex.mem_slitPlane_iff_not_le_zero]
  intro hw
  obtain ⟨h1, h2⟩ := Complex.le_def.1 hw
  have e : w = ((w.re : ℝ) : ℂ) := Complex.ext (by simp) (by simpa using h2)
  simp only [Complex.zero_re] at h1
  rw [e, ← Complex.ofReal_one, ← Complex.ofReal_sub, Complex.norm_real, Complex.norm_real,
    Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonpos h1, abs_of_nonpos (by linarith)] at h
  linarith

/-- Q1191862, **Rouché's theorem** (symmetric form, for closed curves): let `f` and `g` be holomorphic on
the open set `U` and let `γ` be a closed piecewise `C¹` curve in `U`, null-homologous in `U` (it winds
around no point outside `U`). If `|f - g| < |f| + |g|` on `γ`, in particular if `|f - g| < |f|` on `γ`,
then `f` and `g` have the same number of zeros inside `γ`, where each zero is counted with its
multiplicity and with the winding number of `γ` around it. -/
theorem rouche (hU : IsOpen U) (hf : DifferentiableOn ℂ f U) (hg : DifferentiableOn ℂ g U)
    (hγ : IsCurve γ a b) (hcl : γ a = γ b) (hγU : γ '' Icc a b ⊆ U)
    (h0 : ∀ z ∉ U, windingNumber γ a b z = 0)
    (hlt : ∀ z ∈ γ '' Icc a b, ‖f z - g z‖ < ‖f z‖ + ‖g z‖) :
    zeroCount f γ a b = zeroCount g γ a b := by
  have hf0 : ∀ z ∈ γ '' Icc a b, f z ≠ 0 := fun z hz h => by simpa [h] using hlt z hz
  have hg0 : ∀ z ∈ γ '' Icc a b, g z ≠ 0 := fun z hz h => by simpa [h] using hlt z hz
  have hfa : ∀ z ∈ U, AnalyticAt ℂ f z := fun z hz => hf.analyticAt (hU.mem_nhds hz)
  have hga : ∀ z ∈ U, AnalyticAt ℂ g z := fun z hz => hg.analyticAt (hU.mem_nhds hz)
  have hcf : ContinuousOn (logDeriv f) (γ '' Icc a b) := fun z hz =>
    ((hfa z (hγU hz)).deriv.continuousAt.div (hfa z (hγU hz)).continuousAt (hf0 z hz)).continuousWithinAt
  have hcg : ContinuousOn (logDeriv g) (γ '' Icc a b) := fun z hz =>
    ((hga z (hγU hz)).deriv.continuousAt.div (hga z (hγU hz)).continuousAt (hg0 z hz)).continuousWithinAt
  have key : contourIntegral (fun z => logDeriv f z - logDeriv g z) γ a b = 0 := by
    rw [contourIntegral_eq_sub_of_hasDerivAt (F := fun z => Complex.log (f z / g z)) hγ
      (hcf.fun_sub hcg), hcl, sub_self]
    intro z hz
    have hz1 := (hfa z (hγU hz)).differentiableAt
    have hz2 := (hga z (hγU hz)).differentiableAt
    have hslit : f z / g z ∈ Complex.slitPlane := by
      refine mem_slitPlane ?_
      have hpos := norm_pos_iff.2 (hg0 z hz)
      rw [div_sub_one (hg0 z hz), norm_div, norm_div, div_add_one hpos.ne']
      exact div_lt_div_of_pos_right (hlt z hz) hpos
    have h1 := (hz1.hasDerivAt.div hz2.hasDerivAt (hg0 z hz)).clog hslit
    refine h1.congr_deriv ?_
    have := hf0 z hz; have := hg0 z hz
    simp only [logDeriv_apply, Pi.div_apply]
    field_simp
  rw [contourIntegral_sub hγ hcf hcg, argument_principle hU hf hγ hcl hγU h0 hf0,
    argument_principle hU hg hγ hcl hγU h0 hg0, sub_eq_zero] at key
  exact mul_left_cancel₀ Complex.two_pi_I_ne_zero key

/-- The number of zeros of `f` in `D`, counted with multiplicity. -/
noncomputable def zerosIn (f : ℂ → ℂ) (D : Set ℂ) : ℕ := ∑ᶠ z ∈ D, analyticOrderNatAt f z

/-- If `γ` winds once around each point of `D` and around no other point, `zeroCount` is the number of
zeros in `D`. -/
theorem zeroCount_eq {D : Set ℂ} (h1 : ∀ z ∈ D, windingNumber γ a b z = 1)
    (h2 : ∀ z ∉ D, z ∉ γ '' Icc a b → windingNumber γ a b z = 0)
    (hne : ∀ z ∈ γ '' Icc a b, f z ≠ 0)
    (hfin : (Function.support fun z => windingNumber γ a b z * (analyticOrderNatAt f z : ℂ)).Finite) :
    zeroCount f γ a b = zerosIn f D := by
  classical
  have e : (fun z => windingNumber γ a b z * (analyticOrderNatAt f z : ℂ)) =
      fun z => ((∑ᶠ _ : z ∈ D, analyticOrderNatAt f z : ℕ) : ℂ) := by
    ext z
    by_cases hz : z ∈ D
    · simp [h1 z hz, hz]
    · by_cases hz2 : z ∈ γ '' Icc a b
      · have : analyticOrderNatAt f z = 0 := by
          by_contra h; exact hne z hz2 (apply_eq_zero_of_analyticOrderNatAt_ne_zero h)
        simp [this, hz]
      · simp [h2 z hz hz2, hz]
  rw [zeroCount, zerosIn, e]
  rw [e] at hfin
  have hfin' : (Function.support fun z => ∑ᶠ _ : z ∈ D, analyticOrderNatAt f z).Finite :=
    hfin.subset fun z hz => by
      rw [Function.mem_support] at hz ⊢; exact_mod_cast hz
  exact ((Nat.castAddMonoidHom ℂ).map_finsum hfin').symm

/-- Q1191862, **Rouché's theorem** for the inside of a simple contour: if `γ` winds exactly once around each
point of `D` and around no other point off the curve (for a positively oriented simple closed curve, `D` is its inside), and
`|f - g| < |f| + |g|` on `γ`, then `f` and `g` have the same number of zeros in `D`, counted with
multiplicity. -/
theorem rouche_inside {D : Set ℂ} (hU : IsOpen U) (hf : DifferentiableOn ℂ f U)
    (hg : DifferentiableOn ℂ g U) (hγ : IsCurve γ a b) (hcl : γ a = γ b) (hγU : γ '' Icc a b ⊆ U)
    (hDU : D ⊆ U) (h1 : ∀ z ∈ D, windingNumber γ a b z = 1)
    (h2 : ∀ z ∉ D, z ∉ γ '' Icc a b → windingNumber γ a b z = 0)
    (hlt : ∀ z ∈ γ '' Icc a b, ‖f z - g z‖ < ‖f z‖ + ‖g z‖) :
    zerosIn f D = zerosIn g D := by
  have hf0 : ∀ z ∈ γ '' Icc a b, f z ≠ 0 := fun z hz h => by simpa [h] using hlt z hz
  have hg0 : ∀ z ∈ γ '' Icc a b, g z ≠ 0 := fun z hz h => by simpa [h] using hlt z hz
  have h0 : ∀ z ∉ U, windingNumber γ a b z = 0 := fun z hz =>
    h2 z (fun h => hz (hDU h)) fun h => hz (hγU h)
  have h := rouche hU hf hg hγ hcl hγU h0 hlt
  rw [zeroCount_eq h1 h2 hf0 (finite_support hU hf hγ hcl hγU h0),
    zeroCount_eq h1 h2 hg0 (finite_support hU hg hγ hcl hγU h0)] at h
  exact_mod_cast h

theorem windingNumber_circleMap_eq_zero {c z : ℂ} {R : ℝ} (hR : 0 ≤ R) (hz : z ∉ closedBall c R) :
    windingNumber (circleMap c R) 0 (2 * Real.pi) z = 0 := by
  rw [windingNumber, contourIntegral_circleMap, Complex.circleIntegral_eq_zero_of_differentiable_on_off_countable
    hR countable_empty, mul_zero]
  · refine continuousOn_const.div (by fun_prop) fun w hw h => hz (sub_eq_zero.1 h ▸ hw)
  · intro w hw
    have : w - z ≠ 0 := fun h => hz (sub_eq_zero.1 h ▸ ball_subset_closedBall hw.1)
    fun_prop (disch := assumption)

/-- Q1191862, **Rouché's theorem** for a disc: if `f` and `g` are holomorphic on a neighbourhood of the closed
disc `|z - c| ≤ R` and `|f - g| < |f| + |g|` on its boundary circle, then `f` and `g` have the same number
of zeros in the open disc, counted with multiplicity. -/
theorem rouche_ball {c : ℂ} {R : ℝ} (hR : 0 < R) (hU : IsOpen U) (hBU : closedBall c R ⊆ U)
    (hf : DifferentiableOn ℂ f U) (hg : DifferentiableOn ℂ g U)
    (hlt : ∀ z ∈ sphere c R, ‖f z - g z‖ < ‖f z‖ + ‖g z‖) :
    zerosIn f (ball c R) = zerosIn g (ball c R) := by
  have him : circleMap c R '' Icc 0 (2 * Real.pi) = sphere c R := by
    have h := (periodic_circleMap c R).image_Icc Real.two_pi_pos 0
    rw [zero_add] at h
    rw [h, range_circleMap, abs_of_pos hR]
  refine rouche_inside (γ := circleMap c R) (a := 0) (b := 2 * Real.pi) hU hf hg (isCurve_circleMap c R)
    (by simp [circleMap]) (him ▸ sphere_subset_closedBall.trans hBU) (ball_subset_closedBall.trans hBU)
    (fun z hz => windingNumber_circleMap hz) (fun z hz hz2 => ?_) (him ▸ hlt)
  rw [him] at hz2
  exact windingNumber_circleMap_eq_zero hR.le fun h => by
    rw [← ball_union_sphere] at h; exact h.elim hz hz2

end Thousand.Rouche
