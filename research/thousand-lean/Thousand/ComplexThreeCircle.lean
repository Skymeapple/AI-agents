import Mathlib.Analysis.Complex.Hadamard
import Mathlib.Analysis.Complex.AbsMax
import Mathlib.Tactic

/-!
# The Hadamard three-circle theorem
-/

open Complex Set Filter Topology

namespace Thousand.ThreeCircle

/-- `M f r`, the maximum of `|f z|` on the circle `|z| = r`. -/
noncomputable def M (f : ℂ → ℂ) (r : ℝ) : ℝ := sSup ((fun z => ‖f z‖) '' Metric.sphere 0 r)

/-- The open annulus `r₁ < |z| < r₃`. -/
def annulus (r₁ r₃ : ℝ) : Set ℂ := {z | r₁ < ‖z‖ ∧ ‖z‖ < r₃}

variable {f : ℂ → ℂ} {r₁ r₃ : ℝ}

theorem sphere_subset {r : ℝ} (h1 : r₁ < r) (h3 : r < r₃) : Metric.sphere 0 r ⊆ annulus r₁ r₃ := by
  intro z hz
  rw [mem_sphere_zero_iff_norm] at hz
  exact ⟨hz ▸ h1, hz ▸ h3⟩

theorem isGreatest_M (hf : ContinuousOn f (annulus r₁ r₃)) {r : ℝ} (h0 : 0 < r) (h1 : r₁ < r)
    (h3 : r < r₃) : IsGreatest ((fun z => ‖f z‖) '' Metric.sphere 0 r) (M f r) :=
  ((isCompact_sphere (0 : ℂ) r).image_of_continuousOn
    (hf.norm.mono (sphere_subset h1 h3))).isGreatest_sSup
    ((NormedSpace.sphere_nonempty.2 h0.le).image _)

theorem norm_le_M (hf : ContinuousOn f (annulus r₁ r₃)) {z : ℂ} (h0 : z ≠ 0) (hz : z ∈ annulus r₁ r₃) :
    ‖f z‖ ≤ M f ‖z‖ :=
  (isGreatest_M hf (norm_pos_iff.2 h0) hz.1 hz.2).2 ⟨z, by simp, rfl⟩

/-- Multiplicative form: if `a < b` lie in the annulus and `|z| = a ^ (1 - θ) b ^ θ`, then
`M |z| ≤ M(a) ^ (1 - θ) M(b) ^ θ`. -/
theorem M_le (h0 : 0 ≤ r₁) (hf : DifferentiableOn ℂ f (annulus r₁ r₃)) {u v w : ℝ}
    (hu : r₁ < Real.exp u) (huw : u ≤ w) (hwv : w ≤ v) (huv : u < v) (hv : Real.exp v < r₃) :
    M f (Real.exp w) ≤ M f (Real.exp u) ^ (1 - (w - u) / (v - u)) *
      M f (Real.exp v) ^ ((w - u) / (v - u)) := by
  have hc := hf.continuousOn
  have hopen : IsOpen (annulus r₁ r₃) :=
    (isOpen_lt continuous_const continuous_norm).inter (isOpen_lt continuous_norm continuous_const)
  have hmaps {ζ : ℂ} (h : ζ.re ∈ Icc u v) : exp ζ ∈ annulus r₁ r₃ := by
    rw [annulus, mem_ofPred_eq, norm_exp]
    exact ⟨hu.trans_le (Real.exp_le_exp.2 h.1), (Real.exp_le_exp.2 h.2).trans_lt hv⟩
  have hdiff : DifferentiableOn ℂ (fun ζ => f (exp ζ)) (HadamardThreeLines.verticalClosedStrip u v) :=
    hf.comp differentiable_exp.differentiableOn fun ζ hζ => hmaps hζ
  have hd : DiffContOnCl ℂ (fun ζ => f (exp ζ)) (HadamardThreeLines.verticalStrip u v) := by
    refine ⟨hdiff.mono (preimage_mono Ioo_subset_Icc_self), hdiff.continuousOn.mono ?_⟩
    exact closure_minimal (preimage_mono Ioo_subset_Icc_self) (isClosed_Icc.preimage continuous_re)
  have hB : BddAbove ((norm ∘ fun ζ => f (exp ζ)) '' HadamardThreeLines.verticalClosedStrip u v) := by
    have hK : IsCompact (Metric.closedBall (0 : ℂ) (Real.exp v) \ Metric.ball 0 (Real.exp u)) :=
      (isCompact_closedBall _ _).diff Metric.isOpen_ball
    have hKs : Metric.closedBall (0 : ℂ) (Real.exp v) \ Metric.ball 0 (Real.exp u) ⊆ annulus r₁ r₃ := by
      intro z hz
      simp only [Set.mem_sdiff, mem_closedBall_zero_iff, mem_ball_zero_iff, not_lt] at hz
      exact ⟨hu.trans_le hz.2, hz.1.trans_lt hv⟩
    refine (hK.image_of_continuousOn (hc.norm.mono hKs)).bddAbove.mono ?_
    rintro _ ⟨ζ, hζ, rfl⟩
    refine ⟨exp ζ, ?_, rfl⟩
    simp only [Set.mem_sdiff, mem_closedBall_zero_iff, mem_ball_zero_iff, not_lt, norm_exp]
    exact ⟨Real.exp_le_exp.2 hζ.2, Real.exp_le_exp.2 hζ.1⟩
  have hmem : Real.exp w ∈ Ioo r₁ r₃ :=
    ⟨hu.trans_le (Real.exp_le_exp.2 huw), (Real.exp_le_exp.2 hwv).trans_lt hv⟩
  obtain ⟨z, hz, hzM⟩ := (isGreatest_M hc (Real.exp_pos w) hmem.1 hmem.2).1
  rw [mem_sphere_zero_iff_norm] at hz
  have hz0 : z ≠ 0 := norm_pos_iff.1 (hz ▸ Real.exp_pos w)
  have hre : (log z).re = w := by rw [log_re, hz, Real.log_exp]
  have hline (t : ℝ) (ht : t ∈ Icc u v) (ζ : ℂ) (hζ : ζ ∈ re ⁻¹' {t}) :
      ‖f (exp ζ)‖ ≤ M f (Real.exp t) := by
    have h : ζ.re = t := hζ
    have := norm_le_M hc (exp_ne_zero ζ) (hmaps (ζ := ζ) (h ▸ ht))
    rwa [norm_exp, h] at this
  have h := HadamardThreeLines.norm_le_interp_of_mem_verticalClosedStrip' (f := fun ζ => f (exp ζ))
    (z := log z) huv (show (log z).re ∈ Icc u v from hre ▸ ⟨huw, hwv⟩) hd hB
    (hline u ⟨le_rfl, huv.le⟩) (hline v ⟨huv.le, le_rfl⟩)
  simp only [hre, exp_log hz0] at h
  rw [← hzM]; exact h

theorem M_nonneg (f : ℂ → ℂ) (r : ℝ) : 0 ≤ M f r :=
  Real.sSup_nonneg (by rintro _ ⟨z, _, rfl⟩; exact norm_nonneg _)

/-- On a circle inside the annulus the maximum of a holomorphic function that is not identically zero
is positive. -/
theorem M_pos (h0 : 0 ≤ r₁) (hf : DifferentiableOn ℂ f (annulus r₁ r₃))
    (hne : ∃ z ∈ annulus r₁ r₃, f z ≠ 0) {r : ℝ} (h1 : r₁ < r) (h3 : r < r₃) : 0 < M f r := by
  refine (M_nonneg f r).lt_of_ne fun h => ?_
  obtain ⟨z, hz, hfz⟩ := hne
  have hr : 0 < r := h0.trans_lt h1
  have hz0 : 0 < ‖z‖ := h0.trans_lt hz.1
  have hMz : 0 < M f ‖z‖ :=
    (norm_pos_iff.2 hfz).trans_le (norm_le_M hf.continuousOn (norm_pos_iff.1 hz0) hz)
  rcases lt_trichotomy ‖z‖ r with hlt | heq | hlt
  · obtain ⟨a, ha1, ha2⟩ := exists_between hz.1
    have ha : 0 < a := h0.trans_lt ha1
    have l1 := Real.log_lt_log ha ha2
    have l2 := Real.log_lt_log hz0 hlt
    have h2 := M_le h0 hf (u := Real.log a) (v := Real.log r) (w := Real.log ‖z‖)
      (by rwa [Real.exp_log ha]) l1.le l2.le (l1.trans l2) (by rwa [Real.exp_log hr])
    rw [Real.exp_log hz0, Real.exp_log hr, ← h,
      Real.zero_rpow (div_pos (by linarith) (by linarith)).ne', mul_zero] at h2
    linarith
  · rw [heq, ← h] at hMz; exact lt_irrefl _ hMz
  · obtain ⟨b, hb1, hb2⟩ := exists_between hz.2
    have l1 := Real.log_lt_log hr hlt
    have l2 := Real.log_lt_log hz0 hb1
    have h2 := M_le h0 hf (u := Real.log r) (v := Real.log b) (w := Real.log ‖z‖)
      (by rwa [Real.exp_log hr]) l1.le l2.le (l1.trans l2) (by rwa [Real.exp_log (hz0.trans hb1)])
    have h3 : 1 - (Real.log ‖z‖ - Real.log r) / (Real.log b - Real.log r) ≠ 0 := by
      have : (Real.log ‖z‖ - Real.log r) / (Real.log b - Real.log r) < 1 := by
        rw [div_lt_one (by linarith)]; linarith
      linarith
    rw [Real.exp_log hz0, Real.exp_log hr, ← h, Real.zero_rpow h3, zero_mul] at h2
    linarith

/-- Q729359, **Hadamard three-circle theorem**: let `f` be holomorphic on the annulus
`r₁ < |z| < r₃` (`0 ≤ r₁`), not identically zero, and let `M r` be the maximum of `|f z|` on the circle
`|z| = r`. Then `log (M r)` is a convex function of `log r` for `r₁ < r < r₃`. Moreover, for
`r₁ < a < r < b < r₃` the inequality of the three circles holds:
`log (b / a) log (M r) ≤ log (b / r) log (M a) + log (r / a) log (M b)`. -/
theorem three_circle (h0 : 0 ≤ r₁) (hf : DifferentiableOn ℂ f (annulus r₁ r₃))
    (hne : ∃ z ∈ annulus r₁ r₃, f z ≠ 0) :
    ConvexOn ℝ {t : ℝ | r₁ < Real.exp t ∧ Real.exp t < r₃} (fun t => Real.log (M f (Real.exp t))) ∧
    ∀ a r b, r₁ < a → a < r → r < b → b < r₃ →
      Real.log (b / a) * Real.log (M f r) ≤
        Real.log (b / r) * Real.log (M f a) + Real.log (r / a) * Real.log (M f b) := by
  have hpos {r : ℝ} := M_pos (r := r) h0 hf hne
  have key {u v w : ℝ} (hu : r₁ < Real.exp u) (huw : u ≤ w) (hwv : w ≤ v) (huv : u < v)
      (hv : Real.exp v < r₃) : Real.log (M f (Real.exp w)) ≤
        (1 - (w - u) / (v - u)) * Real.log (M f (Real.exp u)) +
          (w - u) / (v - u) * Real.log (M f (Real.exp v)) := by
    have h1 := hpos hu ((Real.exp_le_exp.2 huv.le).trans_lt hv)
    have h2 := hpos (hu.trans (Real.exp_lt_exp.2 huv)) hv
    have h3 := hpos (hu.trans_le (Real.exp_le_exp.2 huw)) ((Real.exp_le_exp.2 hwv).trans_lt hv)
    have h := Real.log_le_log h3 (M_le h0 hf hu huw hwv huv hv)
    rwa [Real.log_mul (Real.rpow_pos_of_pos h1 _).ne' (Real.rpow_pos_of_pos h2 _).ne',
      Real.log_rpow h1, Real.log_rpow h2] at h
  constructor
  · refine LinearOrder.convexOn_of_lt ?_ ?_
    · have : OrdConnected {t : ℝ | r₁ < Real.exp t ∧ Real.exp t < r₃} :=
        ⟨fun a ha b hb c hc => ⟨ha.1.trans_le (Real.exp_le_exp.2 hc.1),
          (Real.exp_le_exp.2 hc.2).trans_lt hb.2⟩⟩
      exact this.convex
    · intro u hu v hv huv a b ha hb hab
      have h1 : u < v := huv
      have ha' : a = 1 - b := by linarith
      have h2 := key (w := a * u + b * v) hu.1 (by subst ha'; nlinarith) (by subst ha'; nlinarith) h1 hv.2
      have h3 : (a * u + b * v - u) / (v - u) = b := by
        rw [div_eq_iff (by linarith)]; subst ha'; ring
      rw [h3, ← ha'] at h2
      simpa only [smul_eq_mul] using h2
  · intro a r b h1 har hrb hb
    have ha : 0 < a := h0.trans_lt h1
    have hr := ha.trans har
    have hb' := hr.trans hrb
    have h := key (u := Real.log a) (v := Real.log b) (w := Real.log r) (by rwa [Real.exp_log ha])
      (Real.log_le_log ha har.le) (Real.log_le_log hr hrb.le) (Real.log_lt_log ha (har.trans hrb))
      (by rwa [Real.exp_log hb'])
    rw [Real.exp_log ha, Real.exp_log hr, Real.exp_log hb'] at h
    have hl : 0 < Real.log b - Real.log a := sub_pos.2 (Real.log_lt_log ha (har.trans hrb))
    rw [Real.log_div hb'.ne' ha.ne', Real.log_div hb'.ne' hr.ne', Real.log_div hr.ne' ha.ne']
    have h2 := mul_le_mul_of_nonneg_left h hl.le
    refine h2.trans (le_of_eq ?_)
    field_simp; ring

theorem isPreconnected_annulus (h0 : 0 ≤ r₁) : IsPreconnected (annulus r₁ r₃) := by
  have himg : annulus r₁ r₃ = exp '' (re ⁻¹' {t : ℝ | r₁ < Real.exp t ∧ Real.exp t < r₃}) := by
    ext z
    constructor
    · intro hz
      have hz0 : 0 < ‖z‖ := h0.trans_lt hz.1
      refine ⟨log z, ?_, exp_log (norm_pos_iff.1 hz0)⟩
      show r₁ < Real.exp (log z).re ∧ Real.exp (log z).re < r₃
      rw [log_re, Real.exp_log hz0]; exact hz
    · rintro ⟨ζ, hζ, rfl⟩
      simpa [annulus, mem_ofPred_eq, norm_exp] using hζ
  have hord : OrdConnected {t : ℝ | r₁ < Real.exp t ∧ Real.exp t < r₃} :=
    ⟨fun a ha b hb c hc => ⟨ha.1.trans_le (Real.exp_le_exp.2 hc.1),
      (Real.exp_le_exp.2 hc.2).trans_lt hb.2⟩⟩
  rw [himg]
  exact ((hord.convex.linear_preimage reLm).isPreconnected).image _ continuous_exp.continuousOn

/-- The case of equality: if `log M` touches one of its chords at an interior point, then `f` is a constant
multiple of an integer power of `z`. -/
theorem eq_zpow_of_touch (h0 : 0 ≤ r₁) (hf : DifferentiableOn ℂ f (annulus r₁ r₃))
    (hpos : ∀ r, r₁ < r → r < r₃ → 0 < M f r) {u v w A α : ℝ} (hu : r₁ < Real.exp u)
    (hv : Real.exp v < r₃) (huw : u < w) (hwv : w < v)
    (hle : ∀ t ∈ Ioo u v, Real.log (M f (Real.exp t)) ≤ A + α * t)
    (heq : Real.log (M f (Real.exp w)) = A + α * w) :
    ∃ (c : ℂ) (k : ℤ), ∀ z ∈ annulus r₁ r₃, f z = c * z ^ k := by
  have hc := hf.continuousOn
  have hopen : IsOpen (annulus r₁ r₃) :=
    (isOpen_lt continuous_const continuous_norm).inter (isOpen_lt continuous_norm continuous_const)
  have hin {t : ℝ} (ht : t ∈ Ioo u v) : r₁ < Real.exp t ∧ Real.exp t < r₃ :=
    ⟨hu.trans (Real.exp_lt_exp.2 ht.1), (Real.exp_lt_exp.2 ht.2).trans hv⟩
  set S : Set ℂ := re ⁻¹' Ioo u v
  have hSo : IsOpen S := isOpen_Ioo.preimage continuous_re
  have hSc : IsPreconnected S := ((convex_Ioo u v).linear_preimage reLm).isPreconnected
  have hmaps {ζ : ℂ} (h : ζ ∈ S) : exp ζ ∈ annulus r₁ r₃ := by
    rw [annulus, mem_ofPred_eq, norm_exp]; exact hin h
  let g : ℂ → ℂ := fun ζ => f (exp ζ) * exp (-(A + α * ζ))
  have hnorm (ζ : ℂ) : ‖exp (-(A + α * ζ))‖ = Real.exp (-(A + α * ζ.re)) := by
    rw [norm_exp]; simp
  have hgd : DifferentiableOn ℂ g S :=
    (hf.comp differentiable_exp.differentiableOn fun ζ hζ => hmaps hζ).mul (by fun_prop)
  have hg1 : ∀ ζ ∈ S, ‖g ζ‖ ≤ 1 := fun ζ hζ => by
    have h1 : ‖f (exp ζ)‖ ≤ Real.exp (A + α * ζ.re) := by
      have h2 := norm_le_M hc (exp_ne_zero ζ) (hmaps hζ)
      rw [norm_exp] at h2
      exact h2.trans ((Real.log_le_iff_le_exp (hpos _ (hin hζ).1 (hin hζ).2)).1 (hle _ hζ))
    calc ‖g ζ‖ = ‖f (exp ζ)‖ * Real.exp (-(A + α * ζ.re)) := by rw [norm_mul, hnorm]
      _ ≤ Real.exp (A + α * ζ.re) * Real.exp (-(A + α * ζ.re)) := by gcongr
      _ = 1 := by rw [← Real.exp_add]; simp
  have hw := hin ⟨huw, hwv⟩
  obtain ⟨z₀, hz₀, hzM⟩ := (isGreatest_M hc (Real.exp_pos w) hw.1 hw.2).1
  rw [mem_sphere_zero_iff_norm] at hz₀
  have hz0 : z₀ ≠ 0 := norm_pos_iff.1 (hz₀ ▸ Real.exp_pos w)
  have hre : (log z₀).re = w := by rw [log_re, hz₀, Real.log_exp]
  have hS₀ : log z₀ ∈ S := by show (log z₀).re ∈ Ioo u v; rw [hre]; exact ⟨huw, hwv⟩
  have hg₀ : ‖g (log z₀)‖ = 1 := by
    have h1 : ‖f z₀‖ = Real.exp (A + α * w) := by
      rw [← heq, Real.exp_log (hpos _ hw.1 hw.2)]; exact hzM
    show ‖f (exp (log z₀)) * _‖ = 1
    rw [norm_mul, hnorm, exp_log hz0, h1, hre, ← Real.exp_add]; simp
  have hconst := Complex.eqOn_of_isPreconnected_of_isMaxOn_norm hSc hSo hgd hS₀
    (fun ζ hζ => by simpa [hg₀] using hg1 ζ hζ)
  obtain ⟨C, hCg⟩ : ∃ C, C = g (log z₀) := ⟨_, rfl⟩
  rw [← hCg] at hconst hg₀
  have hC : C ≠ 0 := norm_pos_iff.1 (by rw [hg₀]; exact one_pos)
  have hfS : ∀ ζ ∈ S, f (exp ζ) = C * exp (A + α * ζ) := fun ζ hζ => by
    have h1 : f (exp ζ) * exp (-(A + α * ζ)) = C := hconst hζ
    rw [← h1, mul_assoc, ← exp_add]; simp
  have hS₁ : log z₀ + 2 * Real.pi * I ∈ S := by
    show (log z₀ + 2 * Real.pi * I).re ∈ Ioo u v
    have : (log z₀ + 2 * Real.pi * I).re = (log z₀).re := by simp
    rw [this]; exact hS₀
  have hper : exp (α * (2 * Real.pi * I)) = 1 := by
    have h1 := hfS _ hS₁
    rw [exp_periodic (log z₀), hfS _ hS₀] at h1
    have h2 := mul_left_cancel₀ hC h1
    rw [show (A : ℂ) + α * (log z₀ + 2 * Real.pi * I) = (A + α * log z₀) + α * (2 * Real.pi * I) by ring,
      exp_add (A + α * log z₀)] at h2
    exact (mul_eq_left₀ (exp_ne_zero _)).1 h2.symm
  obtain ⟨n, hn⟩ := exp_eq_one_iff.1 hper
  have hαn : (α : ℂ) = n := mul_right_cancel₀ two_pi_I_ne_zero hn
  refine ⟨C * exp A, n, ?_⟩
  have han : AnalyticOnNhd ℂ f (annulus r₁ r₃) := fun z hz => hf.analyticAt (hopen.mem_nhds hz)
  have hpow : AnalyticOnNhd ℂ (fun z => C * exp A * z ^ n) (annulus r₁ r₃) := fun z hz =>
    analyticAt_const.mul (analyticAt_id.zpow (norm_pos_iff.1 (h0.trans_lt hz.1)))
  refine han.eqOn_of_preconnected_of_eventuallyEq hpow (isPreconnected_annulus h0)
    (z₀ := z₀) (by rw [annulus, mem_ofPred_eq, hz₀]; exact hw) ?_
  have hnear : ∀ᶠ z in 𝓝 z₀, ‖z‖ ∈ Ioo (Real.exp u) (Real.exp v) :=
    continuous_norm.continuousAt.eventually_mem (Ioo_mem_nhds
      (hz₀ ▸ Real.exp_lt_exp.2 huw) (hz₀ ▸ Real.exp_lt_exp.2 hwv))
  filter_upwards [hnear] with z hz
  have hz' : 0 < ‖z‖ := (Real.exp_pos u).trans hz.1
  have h1 := hfS (log z) (by
    show (log z).re ∈ Ioo u v
    rw [log_re]
    exact ⟨(Real.lt_log_iff_exp_lt hz').2 hz.1, (Real.log_lt_iff_lt_exp hz').2 hz.2⟩)
  rw [exp_log (norm_pos_iff.1 hz')] at h1
  rw [h1, exp_add, hαn, exp_int_mul, exp_log (norm_pos_iff.1 hz'), mul_assoc]

/-- Q729359, **Hadamard three-circle theorem**, strict form: if `f` is holomorphic on the annulus
`r₁ < |z| < r₃` and is not of the form `c z ^ k` there with a constant `c` and an integer `k`, then
`log (M r)` is a strictly convex function of `log r`. -/
theorem three_circle_strict (h0 : 0 ≤ r₁) (hf : DifferentiableOn ℂ f (annulus r₁ r₃))
    (hne : ¬ ∃ (c : ℂ) (k : ℤ), ∀ z ∈ annulus r₁ r₃, f z = c * z ^ k) :
    StrictConvexOn ℝ {t : ℝ | r₁ < Real.exp t ∧ Real.exp t < r₃}
      (fun t => Real.log (M f (Real.exp t))) := by
  have hne' : ∃ z ∈ annulus r₁ r₃, f z ≠ 0 := by
    by_contra! h
    exact hne ⟨0, 0, fun z hz => by simp [h z hz]⟩
  have hconv := (three_circle h0 hf hne').1
  refine LinearOrder.strictConvexOn_of_lt hconv.1 fun u hu v hv huv a b ha hb hab => ?_
  have hlt : u < v := huv
  refine (hconv.2 hu hv ha.le hb.le hab).lt_of_ne fun heq => hne ?_
  simp only [smul_eq_mul] at heq
  set φ : ℝ → ℝ := fun t => Real.log (M f (Real.exp t))
  have hd : v - u ≠ 0 := (sub_pos.2 hlt).ne'
  have ha' : a = 1 - b := by linarith
  refine eq_zpow_of_touch h0 hf (fun r => M_pos h0 hf hne') (w := a * u + b * v)
    (A := φ u - (φ v - φ u) / (v - u) * u) (α := (φ v - φ u) / (v - u)) hu.1 hv.2
    (by subst ha'; nlinarith) (by subst ha'; nlinarith) (fun t ht => ?_) ?_
  · have h1 := hconv.2 hu hv 
      (show 0 ≤ (v - t) / (v - u) from div_nonneg (by linarith [ht.2]) (by linarith))
      (show 0 ≤ (t - u) / (v - u) from div_nonneg (by linarith [ht.1]) (by linarith))
      (by field_simp; ring)
    simp only [smul_eq_mul] at h1
    rw [show (v - t) / (v - u) * u + (t - u) / (v - u) * v = t by field_simp; ring] at h1
    refine h1.trans (le_of_eq ?_)
    change (v - t) / (v - u) * φ u + (t - u) / (v - u) * φ v = _
    field_simp; ring
  · refine heq.trans ?_
    change a * φ u + b * φ v = _
    subst ha'; field_simp; ring

end Thousand.ThreeCircle
