import Thousand.Complex2Rado
import Thousand.ComplexMittagLeffler
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.ContDiff
import Mathlib.Analysis.Complex.Harmonic.Analytic
import Mathlib.Analysis.InnerProductSpace.Harmonic.Constructions
import Mathlib.Analysis.Calculus.ContDiff.Operations

/-!
# Radó's theorem on harmonic functions

The harmonic extension of a homeomorphism from the unit circle to the boundary of a convex region is a diffeomorphism
of the unit disc onto the region (Radó–Kneser–Choquet). Both the injectivity and the fact that the derivative is
invertible follow from the sign argument `Thousand.Rado.core` and the Poisson formula.
-/

set_option autoImplicit false

open Filter Topology Set Metric Complex InnerProductSpace
open scoped ComplexConjugate Real ContDiff

namespace Thousand.RadoHarmonic

open Thousand.Rado

/-! ### The Poisson integral -/

/-- The Poisson integral of a real function on the unit circle. -/
noncomputable def PR (k : ℂ → ℝ) (w : ℂ) : ℝ :=
  Real.circleAverage (fun ζ => (1 - ‖w‖ ^ 2) / ‖ζ - w‖ ^ 2 * k ζ) 0 1

theorem sub_ne {w ζ : ℂ} (hw : w ∈ ball (0 : ℂ) 1) (hζ : ζ ∈ sphere (0 : ℂ) 1) : ‖ζ - w‖ ≠ 0 := by
  rw [norm_ne_zero_iff, sub_ne_zero]
  rintro rfl
  rw [mem_ball_zero_iff, mem_sphere_zero_iff_norm.1 hζ] at hw
  exact lt_irrefl _ hw

theorem pos_sub {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) : 0 < 1 - ‖w‖ ^ 2 := by
  have := mem_ball_zero_iff.1 hw
  have := norm_nonneg w
  nlinarith

theorem circleIntegrable {E : Type*} [NormedAddCommGroup E] {k : ℂ → E} (hk : ContinuousOn k (sphere 0 1)) :
    CircleIntegrable k 0 1 := hk.circleIntegrable zero_le_one

theorem continuousOn_inv {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    ContinuousOn (fun ζ : ℂ => (‖ζ - w‖ ^ 2)⁻¹) (sphere 0 1) := by
  have h1 : Continuous fun ζ : ℂ => ‖ζ - w‖ ^ 2 := by fun_prop
  exact h1.continuousOn.inv₀ fun ζ hζ => pow_ne_zero 2 (sub_ne hw hζ)

theorem continuousOn_kernel {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    ContinuousOn (fun ζ => (1 - ‖w‖ ^ 2) / ‖ζ - w‖ ^ 2 * k ζ) (sphere 0 1) := by
  simp only [div_eq_mul_inv]
  exact (continuousOn_const.mul (continuousOn_inv hw)).mul hk

theorem PR_eq_poisson (k : ℂ → ℝ) (w : ℂ) : PR k w = Real.circleAverage (poissonKernel 0 w • k) 0 1 := by
  refine Real.circleAverage_congr_sphere fun ζ hζ => ?_
  rw [abs_one] at hζ
  simp only [Pi.smul_apply', smul_eq_mul, poissonKernel_def, sub_zero, mem_sphere_zero_iff_norm.1 hζ, one_pow]

/-- The Poisson formula. -/
theorem PR_harmonic {k : ℂ → ℝ} (hk : HarmonicContOnCl k (ball 0 1)) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    PR k w = k w := by
  rw [PR_eq_poisson, hk.circleAverage_poissonKernel_smul hw]

theorem PR_congr {k l : ℂ → ℝ} (h : EqOn k l (sphere 0 1)) (w : ℂ) : PR k w = PR l w := by
  refine Real.circleAverage_congr_sphere fun ζ hζ => ?_
  rw [abs_one] at hζ
  simp only [h hζ]

theorem PR_affine (c : ℝ) (b : ℂ) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    PR (fun ζ => c + (b * ζ).re) w = c + (b * w).re := by
  refine PR_harmonic (HarmonicOnNhd.harmonicContOnCl fun z _ => ?_) hw
  have h1 : AnalyticAt ℂ (fun z : ℂ => (c : ℂ) + b * z) z := by fun_prop
  simpa using h1.harmonicAt_re

theorem PR_const (c : ℝ) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) : PR (fun _ => c) w = c := by
  simpa using PR_affine c 0 hw

theorem PR_add {k l : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) (hl : ContinuousOn l (sphere 0 1)) {w : ℂ}
    (hw : w ∈ ball (0 : ℂ) 1) : PR (fun ζ => k ζ + l ζ) w = PR k w + PR l w := by
  simp only [PR]
  rw [← Real.circleAverage_fun_add (circleIntegrable (continuousOn_kernel hk hw))
    (circleIntegrable (continuousOn_kernel hl hw))]
  congr 1; ext ζ; ring

theorem PR_mul (c : ℝ) (k : ℂ → ℝ) (w : ℂ) : PR (fun ζ => c * k ζ) w = c * PR k w := by
  simp only [PR]
  rw [← smul_eq_mul (a := c), ← Real.circleAverage_fun_smul]
  congr 1; ext ζ; simp only [smul_eq_mul]; ring

theorem PR_mono {k l : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) (hl : ContinuousOn l (sphere 0 1)) {w : ℂ}
    (hw : w ∈ ball (0 : ℂ) 1) (h : ∀ ζ ∈ sphere (0 : ℂ) 1, k ζ ≤ l ζ) : PR k w ≤ PR l w := by
  refine Real.circleAverage_mono (circleIntegrable (continuousOn_kernel hk hw))
    (circleIntegrable (continuousOn_kernel hl hw)) fun ζ hζ => ?_
  rw [abs_one] at hζ
  have := pos_sub hw
  exact mul_le_mul_of_nonneg_left (h ζ hζ) (by positivity)

theorem PR_pos {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1)
    (h : ∀ ζ ∈ sphere (0 : ℂ) 1, 0 ≤ k ζ) {x : ℂ} (hx : x ∈ sphere (0 : ℂ) 1) (hxk : 0 < k x) : 0 < PR k w := by
  have h1 := pos_sub hw
  refine average_pos (continuousOn_kernel hk hw) (fun ζ hζ => ?_) hx ?_
  · have := h ζ hζ; positivity
  · have := (norm_nonneg (x - w)).lt_of_ne' (sub_ne hw hx); positivity

/-- The holomorphic function whose real part is the Poisson integral. -/
noncomputable def HR (k : ℂ → ℝ) (w : ℂ) : ℂ :=
  Real.circleAverage (fun ζ => herglotzRieszKernel 0 w ζ • (k ζ : ℂ)) 0 1

theorem notMem_sphere {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) : w ∉ sphere (0 : ℂ) |1| := by
  rw [abs_one]; exact fun h => sub_ne hw h (by simp)

theorem re_HR {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    (HR k w).re = PR k w := by
  rw [HR, re_circleAverage_herglotzRieszKernel_smul (circleIntegrable hk) (notMem_sphere hw), PR_eq_poisson,
    poissonKernel_eq_re_herglotzRieszKernel]

theorem continuousOn_ofReal {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) :
    ContinuousOn (fun ζ => (k ζ : ℂ)) (sphere 0 1) := continuous_ofReal.comp_continuousOn hk

theorem analyticAt_HR {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    AnalyticAt ℂ (HR k) w :=
  analyticOnNhd_circleAverage_herglotzRieszKernel_smul (circleIntegrable (continuousOn_ofReal hk)) w (notMem_sphere hw)

theorem PR_eventuallyEq {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    PR k =ᶠ[𝓝 w] fun z => (HR k z).re := by
  filter_upwards [isOpen_ball.mem_nhds hw] with z hz using (re_HR hk hz).symm

theorem harmonicAt_PR {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    HarmonicAt (PR k) w :=
  (harmonicAt_congr_nhds (PR_eventuallyEq hk hw)).2 (analyticAt_HR hk hw).harmonicAt_re

/-- If the Poisson integral has a critical point at `w`, then a second integral vanishes. -/
theorem average_deriv {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1)
    (h : HasFDerivAt (PR k) (0 : ℂ →L[ℝ] ℝ) w) :
    Real.circleAverage (fun ζ => (2 * ζ / (ζ - w) ^ 2) • (k ζ : ℂ)) 0 1 = 0 := by
  set d := Real.circleAverage (fun ζ => (2 * ζ / (ζ - w) ^ 2) • (k ζ : ℂ)) 0 1 with hd
  have h1 : HasDerivAt (HR k) d w :=
    hasDerivAt_circleAverage_herglotzRieszKernel_smul (circleIntegrable (continuousOn_ofReal hk)) (notMem_sphere hw)
  have h2 := reCLM.hasFDerivAt.comp w (h1.hasFDerivAt.restrictScalars ℝ)
  have h3 := (h.congr_of_eventuallyEq (PR_eventuallyEq hk hw).symm).unique h2
  have h4 := DFunLike.congr_fun h3 1
  have h5 := DFunLike.congr_fun h3 I
  simp at h4 h5
  exact Complex.ext (by simpa using h4.symm) (by simpa using h5)

/-! ### Boundary values -/

theorem exists_bound {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) {x : ℂ} (hx : x ∈ sphere (0 : ℂ) 1) {ε : ℝ}
    (hε : 0 < ε) : ∃ C : ℝ, 0 ≤ C ∧ ∀ ζ ∈ sphere (0 : ℂ) 1, |k ζ - k x| ≤ ε + C * ‖ζ - x‖ ^ 2 := by
  obtain ⟨δ, hδ, h1⟩ := Metric.continuousOn_iff.1 hk x hx ε hε
  obtain ⟨M, hM⟩ := (isCompact_sphere (0 : ℂ) 1).exists_bound_of_continuousOn hk
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM x hx)
  refine ⟨2 * M / δ ^ 2, by positivity, fun ζ hζ => ?_⟩
  rcases lt_or_ge (dist ζ x) δ with h | h
  · have := h1 ζ hζ h
    rw [Real.dist_eq] at this
    have h2 : 0 ≤ 2 * M / δ ^ 2 * ‖ζ - x‖ ^ 2 := by positivity
    linarith
  · rw [dist_eq_norm] at h
    have h2 : |k ζ - k x| ≤ 2 * M := by
      have := hM ζ hζ
      have := hM x hx
      rw [Real.norm_eq_abs] at *
      have := abs_sub (k ζ) (k x)
      linarith
    have h3 : 2 * M ≤ 2 * M / δ ^ 2 * ‖ζ - x‖ ^ 2 := by
      rw [div_mul_eq_mul_div, le_div_iff₀ (by positivity)]
      gcongr
    linarith

theorem norm_sub_sq {ζ x : ℂ} (hζ : ζ ∈ sphere (0 : ℂ) 1) (w : ℂ) :
    ‖ζ - w‖ ^ 2 = 1 + ‖w‖ ^ 2 - 2 * (conj w * ζ).re := by
  have h := mem_sphere_zero_iff_norm.1 hζ
  rw [← normSq_eq_norm_sq, normSq_sub, normSq_eq_norm_sq, normSq_eq_norm_sq, h, mul_comm ζ]; ring

theorem PR_sub_le {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) {x : ℂ} (hx : x ∈ sphere (0 : ℂ) 1) {ε C : ℝ}
    (h : ∀ ζ ∈ sphere (0 : ℂ) 1, |k ζ - k x| ≤ ε + C * ‖ζ - x‖ ^ 2) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    |PR k w - k x| ≤ ε + C * (2 - 2 * (conj x * w).re) := by
  have hx1 := mem_sphere_zero_iff_norm.1 hx
  have e (ζ : ℂ) (hζ : ζ ∈ sphere (0 : ℂ) 1) : ‖ζ - x‖ ^ 2 = 2 - 2 * (conj x * ζ).re := by
    rw [norm_sub_sq (x := x) hζ x, hx1]; ring
  have e1 (c : ℝ) (b : ℂ) : ContinuousOn (fun ζ : ℂ => c + (b * ζ).re) (sphere 0 1) := by fun_prop
  have h1 : PR k w ≤ (k x + ε + 2 * C) + ((-2 * C : ℝ) * conj x * w).re := by
    rw [← PR_affine _ _ hw]
    refine PR_mono hk (e1 _ _) hw fun ζ hζ => ?_
    have := (abs_le.1 (h ζ hζ)).2
    rw [e ζ hζ] at this
    rw [mul_assoc, re_ofReal_mul]; linarith
  have h2 : (k x - ε - 2 * C) + ((2 * C : ℝ) * conj x * w).re ≤ PR k w := by
    rw [← PR_affine _ _ hw]
    refine PR_mono (e1 _ _) hk hw fun ζ hζ => ?_
    have := (abs_le.1 (h ζ hζ)).1
    rw [e ζ hζ] at this
    rw [mul_assoc, re_ofReal_mul]; linarith
  rw [mul_assoc, re_ofReal_mul] at h1 h2
  rw [abs_le]; constructor <;> linarith

/-- The Poisson integral together with the boundary values. -/
noncomputable def UR (k : ℂ → ℝ) (w : ℂ) : ℝ := by
  classical exact if w ∈ sphere (0 : ℂ) 1 then k w else PR k w

theorem UR_sphere (k : ℂ → ℝ) {w : ℂ} (hw : w ∈ sphere (0 : ℂ) 1) : UR k w = k w := by simp only [UR, if_pos hw]

theorem UR_ball (k : ℂ → ℝ) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) : UR k w = PR k w := by
  have := notMem_sphere hw
  rw [abs_one] at this
  simp only [UR, if_neg this]

theorem UR_eventuallyEq (k : ℂ → ℝ) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) : UR k =ᶠ[𝓝 w] PR k := by
  filter_upwards [isOpen_ball.mem_nhds hw] with z hz using UR_ball k hz

theorem harmonicAt_UR {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    HarmonicAt (UR k) w := (harmonicAt_congr_nhds (UR_eventuallyEq k hw)).2 (harmonicAt_PR hk hw)

theorem continuousOn_UR {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) : ContinuousOn (UR k) (closedBall 0 1) := by
  intro x hx
  rw [← ball_union_sphere] at hx
  rcases hx with hx | hx
  · exact (harmonicAt_UR hk hx).1.continuousAt.continuousWithinAt
  rw [ContinuousWithinAt, UR_sphere k hx, Metric.tendsto_nhds]
  intro ε hε
  obtain ⟨C, hC, h⟩ := exists_bound hk hx (half_pos hε)
  have h1 : Tendsto (fun w : ℂ => ε / 2 + C * (2 - 2 * (conj x * w).re)) (𝓝[closedBall 0 1] x) (𝓝 (ε / 2)) := by
    have h2 : Continuous fun w : ℂ => ε / 2 + C * (2 - 2 * (conj x * w).re) := by fun_prop
    have h3 := (h2.tendsto x).mono_left (nhdsWithin_le_nhds (s := closedBall 0 1))
    have h4 : (conj x * x).re = 1 := by rw [conj_mul', mem_sphere_zero_iff_norm.1 hx]; simp
    rw [h4] at h3
    simpa using h3
  filter_upwards [h1.eventually_lt_const (half_lt_self hε), self_mem_nhdsWithin] with w hw hwb
  rw [Real.dist_eq]
  refine lt_of_le_of_lt ?_ hw
  rw [← ball_union_sphere] at hwb
  rcases hwb with hwb | hwb
  · rw [UR_ball k hwb]; exact PR_sub_le hk hx h hwb
  · rw [UR_sphere k hwb]
    refine (h w hwb).trans (le_of_eq ?_)
    rw [norm_sub_sq (x := x) hwb x, mem_sphere_zero_iff_norm.1 hx]; ring

/-! ### The harmonic extension -/

/-- The harmonic extension of a complex function on the circle. -/
noncomputable def U (g : ℂ → ℂ) (w : ℂ) : ℂ := UR (fun ζ => (g ζ).re) w + UR (fun ζ => (g ζ).im) w * I

theorem clm_apply (f : ℂ →L[ℝ] ℝ) (z : ℂ) : f z = f 1 * z.re + f I * z.im := by
  conv_lhs => rw [show z = z.re • (1 : ℂ) + z.im • I by simp [re_add_im]]
  rw [map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]; ring

theorem clm_U {g : ℂ → ℂ} (hg : ContinuousOn g (sphere 0 1)) (f : ℂ →L[ℝ] ℝ) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    f (U g w) = PR (fun ζ => f (g ζ)) w := by
  have hr : ContinuousOn (fun ζ => (g ζ).re) (sphere 0 1) := continuous_re.comp_continuousOn hg
  have hi : ContinuousOn (fun ζ => (g ζ).im) (sphere 0 1) := continuous_im.comp_continuousOn hg
  have h1 : (fun ζ => f (g ζ)) = fun ζ => f 1 * (g ζ).re + f I * (g ζ).im := by ext ζ; exact clm_apply f _
  rw [h1, PR_add (k := fun ζ => f 1 * (g ζ).re) (l := fun ζ => f I * (g ζ).im) (continuousOn_const.mul hr)
    (continuousOn_const.mul hi) hw, PR_mul, PR_mul, clm_apply, U, UR_ball _ hw,
    UR_ball _ hw]
  simp

theorem U_sphere (g : ℂ → ℂ) {w : ℂ} (hw : w ∈ sphere (0 : ℂ) 1) : U g w = g w := by
  rw [U, UR_sphere _ hw, UR_sphere _ hw, re_add_im]

theorem continuousOn_U {g : ℂ → ℂ} (hg : ContinuousOn g (sphere 0 1)) : ContinuousOn (U g) (closedBall 0 1) :=
  (continuous_ofReal.comp_continuousOn (continuousOn_UR (continuous_re.comp_continuousOn hg))).add
    ((continuous_ofReal.comp_continuousOn (continuousOn_UR (continuous_im.comp_continuousOn hg))).mul continuousOn_const)

theorem harmonicAt_U {g : ℂ → ℂ} (hg : ContinuousOn g (sphere 0 1)) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    HarmonicAt (U g) w := by
  have h1 := (harmonicAt_UR (continuous_re.comp_continuousOn hg) hw).comp_CLM (ContinuousLinearMap.toSpanSingleton ℝ (1 : ℂ))
  have h2 := (harmonicAt_UR (continuous_im.comp_continuousOn hg) hw).comp_CLM (ContinuousLinearMap.toSpanSingleton ℝ I)
  have h3 := h1.add h2
  have h4 : U g = (ContinuousLinearMap.toSpanSingleton ℝ (1 : ℂ)) ∘ UR (Complex.re ∘ g) +
      (ContinuousLinearMap.toSpanSingleton ℝ I) ∘ UR (Complex.im ∘ g) := by
    ext1 z
    simp only [Pi.add_apply, Function.comp_apply, ContinuousLinearMap.toSpanSingleton_apply, real_smul, mul_one]
    rfl
  rw [h4]; exact h3

theorem contDiffAt_U {g : ℂ → ℂ} (hg : ContinuousOn g (sphere 0 1)) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    ContDiffAt ℝ ∞ (U g) w := by
  have h (k : ℂ → ℝ) (hk : ContinuousOn k (sphere 0 1)) : ContDiffAt ℝ ∞ (fun z => (UR k z : ℂ)) w :=
    ofRealCLM.contDiff.contDiffAt.comp w (HarmonicAt.analyticAt (harmonicAt_UR hk hw)).contDiffAt
  exact (h _ (continuous_re.comp_continuousOn hg)).add ((h _ (continuous_im.comp_continuousOn hg)).mul contDiffAt_const)

/-! ### Consequences of the sign argument -/

/-- The linear functional `z ↦ Re (n̄ z)`. -/
noncomputable def lin (n : ℂ) : ℂ →L[ℝ] ℝ := reCLM.comp ((ContinuousLinearMap.mul ℝ ℂ) (conj n))

theorem lin_apply (n z : ℂ) : lin n z = (conj n * z).re := rfl

theorem PR_lin {g : ℂ → ℂ} (hg : ContinuousOn g (sphere 0 1)) (n p : ℂ) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    PR (fun ζ => (conj n * (g ζ - p)).re) w = (conj n * (U g w - p)).re := by
  have h1 : (fun ζ => (conj n * (g ζ - p)).re) = fun ζ => lin n (g ζ) + -(conj n * p).re := by
    ext ζ; rw [lin_apply, mul_sub, sub_re]; ring
  rw [h1, PR_add (k := fun ζ => lin n (g ζ)) ((lin n).continuous.comp_continuousOn hg) continuousOn_const hw, PR_const _ hw, ← clm_U hg _ hw,
    lin_apply, mul_sub, sub_re]; ring

theorem continuousOn_lin {g : ℂ → ℂ} (hg : ContinuousOn g (sphere 0 1)) (n p : ℂ) :
    ContinuousOn (fun ζ => (conj n * (g ζ - p)).re) (sphere 0 1) :=
  continuous_re.comp_continuousOn (continuousOn_const.mul (hg.sub continuousOn_const))

theorem average_div {g : ℂ → ℂ} (hg : ContinuousOn g (sphere 0 1)) (n : ℂ) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    Real.circleAverage (fun ζ => (conj n * (g ζ - U g w)).re / ‖ζ - w‖ ^ 2) 0 1 = 0 := by
  have h1 := PR_lin hg n (U g w) hw
  rw [sub_self, mul_zero, zero_re] at h1
  have h2 := pos_sub hw
  have h3 : (1 - ‖w‖ ^ 2) * Real.circleAverage (fun ζ => (conj n * (g ζ - U g w)).re / ‖ζ - w‖ ^ 2) 0 1 = 0 := by
    rw [← h1, PR, ← smul_eq_mul, ← Real.circleAverage_fun_smul]
    congr 1; ext ζ; rw [smul_eq_mul]; ring
  exact (mul_eq_zero.1 h3).resolve_left h2.ne'

theorem continuousOn_div_sq {k : ℂ → ℝ} (hk : ContinuousOn k (sphere 0 1)) {w : ℂ} (hw : w ∈ ball (0 : ℂ) 1) :
    ContinuousOn (fun ζ => k ζ / ‖ζ - w‖ ^ 2) (sphere 0 1) :=
  by simp only [div_eq_mul_inv]; exact hk.mul (continuousOn_inv hw)

/-- The harmonic extension is injective. -/
theorem U_injective {g ψ : ℂ → ℂ} {r : ℂ → ℝ} (hg : ContinuousOn g (sphere 0 1)) {z₁ z₂ : ℂ}
    (h1 : z₁ ∈ ball (0 : ℂ) 1) (h2 : z₂ ∈ ball (0 : ℂ) 1) (h : U g z₁ = U g z₂) (H : Polar g (U g z₁) ψ r) : z₁ = z₂ := by
  by_contra hne
  let R : ℂ → ℝ := fun ζ => ‖ζ - z₂‖ ^ 2 / ‖ζ - z₁‖ ^ 2
  have hR : ContinuousOn R (sphere 0 1) := continuousOn_div_sq (by fun_prop) h1
  let e : ℝ → ℂ := fun φ => exp (φ * I)
  have he (φ : ℝ) : ‖e φ‖ = 1 := norm_exp_ofReal_mul_I φ
  have hec : Continuous e := by simp only [e]; fun_prop
  have hm (φ : ℝ) : I * e φ ∈ sphere (0 : ℂ) 1 := by rw [mem_sphere_zero_iff_norm, norm_mul, norm_I, he, one_mul]
  have hm' (φ : ℝ) : -(I * e φ) ∈ sphere (0 : ℂ) 1 := by
    rw [mem_sphere_zero_iff_norm, norm_neg]; exact mem_sphere_zero_iff_norm.1 (hm φ)
  let S : ℝ → ℝ := fun φ => R (ψ (I * e φ)) - R (ψ (-(I * e φ)))
  have hS : Continuous S := by
    have a1 : Continuous fun φ => R (ψ (I * e φ)) :=
      (hR.comp H.cont H.maps).comp_continuous (continuous_const.mul hec) hm
    have a2 : Continuous fun φ => R (ψ (-(I * e φ))) :=
      (hR.comp H.cont H.maps).comp_continuous (continuous_const.mul hec).neg hm'
    exact a1.sub a2
  have hSπ : S π = -S 0 := by
    have : e π = -e 0 := by simp [e, exp_pi_mul_I]
    simp only [S, this, mul_neg, neg_neg]; ring
  obtain ⟨φ, -, hφ⟩ : (0 : ℝ) ∈ S '' uIcc 0 π := by
    refine intermediate_value_uIcc hS.continuousOn ?_
    rw [hSπ, mem_uIcc]
    rcases le_total 0 (S 0) with h | h
    · right; exact ⟨by linarith, h⟩
    · left; exact ⟨h, by linarith⟩
  set n := e φ with hn
  set a := ψ (I * n) with ha
  set b := ψ (-(I * n)) with hb
  have haS : a ∈ sphere (0 : ℂ) 1 := H.maps _ (hm φ)
  have hbS : b ∈ sphere (0 : ℂ) 1 := H.maps _ (hm' φ)
  set k := R a with hk
  have hkb : R b = k := by have : R a - R b = 0 := hφ
                           linarith
  have hk0 : 0 ≤ k := by simp only [hk, R]; positivity
  set N : ℂ := -2 * (z₂ - k * z₁) with hN
  set m : ℝ := -(1 + ‖z₂‖ ^ 2 - k * (1 + ‖z₁‖ ^ 2)) with hm0
  have hq (ζ : ℂ) (hζ : ζ ∈ sphere (0 : ℂ) 1) : (conj N * ζ).re - m = ‖ζ - z₂‖ ^ 2 - k * ‖ζ - z₁‖ ^ 2 := by
    rw [norm_sub_sq (x := ζ) hζ, norm_sub_sq (x := ζ) hζ]
    have : conj N * ζ = ((-2 : ℝ) : ℂ) * (conj z₂ * ζ) + ((2 * k : ℝ) : ℂ) * (conj z₁ * ζ) := by
      simp only [hN, map_mul, map_neg, map_sub, conj_ofReal, map_ofNat]; push_cast; ring
    rw [this, add_re, re_ofReal_mul, re_ofReal_mul]; ring
  have hq0 (ζ : ℂ) (hζ : ζ ∈ sphere (0 : ℂ) 1) (hRζ : R ζ = k) : (conj N * ζ).re = m := by
    have h3 := hq ζ hζ
    have h4 : ‖ζ - z₂‖ ^ 2 = k * ‖ζ - z₁‖ ^ 2 := by
      rw [← hRζ]; simp only [R]; rw [div_mul_cancel₀ _ (pow_ne_zero 2 (sub_ne h1 hζ))]
    linarith
  have hNm : N ≠ 0 ∨ m ≠ 0 := by
    by_contra hcon
    push Not at hcon
    obtain ⟨c1, c2⟩ := hcon
    have c3 : z₂ = k * z₁ := by
      have : z₂ - k * z₁ = 0 := by
        rw [hN] at c1; simpa using c1
      linear_combination this
    have c4 : ‖z₂‖ = k * ‖z₁‖ := by rw [c3, norm_mul, norm_real, Real.norm_of_nonneg hk0]
    have c5 : (1 - k) * (1 - k * ‖z₁‖ ^ 2) = 0 := by rw [hm0, c4] at c2; linarith
    have s1 := pos_sub h1
    have s2 := pos_sub h2
    rcases mul_eq_zero.1 c5 with c6 | c6
    · have : k = 1 := by linarith
      rw [this] at c3; simp at c3; exact hne c3.symm
    · have c7 : ‖z₂‖ ^ 2 = k := by rw [c4]; linear_combination (-k) * c6
      have : k * ‖z₁‖ ^ 2 ≤ k := mul_le_of_le_one_right hk0 (by linarith)
      linarith
  let W : ℂ → ℝ := fun ζ => (‖ζ - z₁‖ ^ 2)⁻¹ * (‖ζ - z₂‖ ^ 2)⁻¹
  have hW : ContinuousOn W (sphere 0 1) := (continuousOn_inv h1).mul (continuousOn_inv h2)
  have hW0 (ζ : ℂ) (hζ : ζ ∈ sphere (0 : ℂ) 1) : 0 < W ζ := by
    have := (norm_nonneg (ζ - z₁)).lt_of_ne' (sub_ne h1 hζ)
    have := (norm_nonneg (ζ - z₂)).lt_of_ne' (sub_ne h2 hζ)
    simp only [W]; positivity
  refine core hg H (he φ) hNm (hq0 a haS rfl) (hq0 b hbS hkb) hW hW0 ?_
  have i1 := average_div hg n h1
  have i2 := average_div hg n h2
  rw [← h] at i2
  have hc := continuousOn_lin hg n (U g z₁)
  have i3 := Real.circleAverage_fun_sub (circleIntegrable (continuousOn_div_sq hc h1))
    (circleIntegrable (continuousOn_const.mul (continuousOn_div_sq hc h2)) (k := fun ζ =>
      k * ((conj n * (g ζ - U g z₁)).re / ‖ζ - z₂‖ ^ 2)))
  have i4 : Real.circleAverage (fun ζ => k * ((conj n * (g ζ - U g z₁)).re / ‖ζ - z₂‖ ^ 2)) 0 1 = k * 0 := by
    rw [← i2]; exact Real.circleAverage_fun_smul (a := k)
  rw [i1, i4, mul_zero, sub_zero] at i3
  rw [← i3]
  refine Real.circleAverage_congr_sphere fun ζ hζ => ?_
  rw [abs_one] at hζ
  simp only [W]
  rw [hq ζ hζ]
  have := sub_ne h1 hζ
  have := sub_ne h2 hζ
  generalize (conj n * (g ζ - U g z₁)).re = G
  field_simp

/-- The derivative of the harmonic extension is surjective. -/
theorem U_deriv {g ψ : ℂ → ℂ} {r : ℂ → ℝ} (hg : ContinuousOn g (sphere 0 1)) {z : ℂ}
    (hz : z ∈ ball (0 : ℂ) 1) (H : Polar g (U g z) ψ r) : (fderiv ℝ (U g) z).range = ⊤ := by
  by_contra hne
  obtain ⟨f, hf0, hf⟩ := Submodule.exists_le_ker_of_lt_top _ (lt_top_iff_ne_top.2 hne)
  set n₀ : ℂ := f 1 + f I * I with hn₀
  have hfn (v : ℂ) : f v = (conj n₀ * v).re := by
    have := clm_apply (LinearMap.toContinuousLinearMap f) v
    simp only [LinearMap.coe_toContinuousLinearMap'] at this
    rw [this, hn₀]; simp
  have hn₀0 : n₀ ≠ 0 := by
    intro h
    exact hf0 (LinearMap.ext fun v => by rw [hfn, h]; simp)
  set n : ℂ := ((‖n₀‖⁻¹ : ℝ) : ℂ) * n₀ with hn
  have hn1 : ‖n‖ = 1 := by
    rw [hn, norm_mul, norm_real, Real.norm_of_nonneg (by positivity), inv_mul_cancel₀ (norm_ne_zero_iff.2 hn₀0)]
  have hnL (v : ℂ) : (conj n * fderiv ℝ (U g) z v).re = 0 := by
    have h1 : f (fderiv ℝ (U g) z v) = 0 := hf (LinearMap.mem_range_self _ v)
    rw [hfn] at h1
    rw [hn, map_mul, conj_ofReal, mul_assoc, re_ofReal_mul, h1, mul_zero]
  set k : ℂ → ℝ := fun ζ => (conj n * (g ζ - U g z)).re with hk
  have hkc : ContinuousOn k (sphere 0 1) := continuousOn_lin hg n _
  have hd : HasFDerivAt (PR k) (0 : ℂ →L[ℝ] ℝ) z := by
    have h1 : HasFDerivAt (U g) (fderiv ℝ (U g) z) z :=
      ((contDiffAt_U hg hz).differentiableAt (by simp)).hasFDerivAt
    have h2 := (lin n).hasFDerivAt.comp z (h1.sub_const (U g z))
    have h3 : (lin n).comp (fderiv ℝ (U g) z) = 0 := by
      refine ContinuousLinearMap.ext fun v => ?_
      exact hnL v
    rw [h3] at h2
    refine h2.congr_of_eventuallyEq ?_
    filter_upwards [isOpen_ball.mem_nhds hz] with w hw using PR_lin hg n _ hw
  have i1 := average_div hg n hz
  have i2 := average_deriv hkc hz hd
  -- an affine function
  set s := ‖z‖ ^ 2 with hs
  have hs1 : 0 < 1 - s := pos_sub hz
  let N : ℝ × ℂ → ℂ := fun c => conj (-2 * c.1 * conj z + 2 * conj c.2 + 2 * c.2 * conj z ^ 2)
  let m : ℝ × ℂ → ℝ := fun c => -(c.1 * (1 + s) - 4 * (c.2 * conj z).re)
  have hq (c : ℝ × ℂ) (ζ : ℂ) (hζ : ζ ∈ sphere (0 : ℂ) 1) : (conj (N c) * ζ).re - m c =
      c.1 * ‖ζ - z‖ ^ 2 + (c.2 * (2 * ζ) * conj (ζ - z) ^ 2).re := by
    have hζ1 : ζ * conj ζ = 1 := by rw [mul_conj', mem_sphere_zero_iff_norm.1 hζ]; simp
    rw [norm_sub_sq (x := ζ) hζ]
    have e1 : c.2 * (2 * ζ) * conj (ζ - z) ^ 2 =
        2 * (c.2 * conj ζ) + ((-4 : ℝ) : ℂ) * (c.2 * conj z) + 2 * c.2 * conj z ^ 2 * ζ := by
      rw [map_sub]; push_cast
      linear_combination (2 * c.2 * conj ζ - 4 * c.2 * conj z) * hζ1
    have e2 : conj (N c) * ζ =
        ((-2 * c.1 : ℝ) : ℂ) * (conj z * ζ) + 2 * (conj c.2 * ζ) + 2 * c.2 * conj z ^ 2 * ζ := by
      simp only [N, conj_conj]; push_cast; ring
    have e3 : (2 * (c.2 * conj ζ)).re = (2 * (conj c.2 * ζ)).re := by
      rw [← conj_re]; simp only [map_mul, conj_conj, map_ofNat]
    rw [e1, e2]
    simp only [add_re, re_ofReal_mul]
    rw [e3]
    simp only [m, ← hs]; ring
  let T : ℝ × ℂ →ₗ[ℝ] ℝ × ℝ :=
    { toFun := fun c => ((c.1 * ‖ψ (I * n) - z‖ ^ 2 + (c.2 * (2 * ψ (I * n)) * conj (ψ (I * n) - z) ^ 2).re),
        (c.1 * ‖ψ (-(I * n)) - z‖ ^ 2 + (c.2 * (2 * ψ (-(I * n))) * conj (ψ (-(I * n)) - z) ^ 2).re))
      map_add' := fun c d => by
        ext <;> simp only [Prod.fst_add, Prod.snd_add, add_mul, add_re] <;> ring
      map_smul' := fun t c => by
        ext <;> simp only [Prod.smul_fst, Prod.smul_snd, smul_eq_mul, real_smul, RingHom.id_apply, mul_assoc,
          re_ofReal_mul] <;> ring }
  have hT : LinearMap.ker T ≠ ⊥ := LinearMap.ker_ne_bot_of_finrank_lt (by simp)
  obtain ⟨c, hc, hc0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hT
  have hcT := LinearMap.mem_ker.1 hc
  have hc1 := congrArg Prod.fst hcT
  have hc2 := congrArg Prod.snd hcT
  have hin : I * n ∈ sphere (0 : ℂ) 1 := by rw [mem_sphere_zero_iff_norm, norm_mul, norm_I, hn1, one_mul]
  have hin' : -(I * n) ∈ sphere (0 : ℂ) 1 := by
    rw [mem_sphere_zero_iff_norm, norm_neg]; exact mem_sphere_zero_iff_norm.1 hin
  have hNm : N c ≠ 0 ∨ m c ≠ 0 := by
    by_contra hcon
    push Not at hcon
    obtain ⟨d1, d2⟩ := hcon
    have d3 : -2 * c.1 * conj z + 2 * conj c.2 + 2 * c.2 * conj z ^ 2 = 0 := by
      have := congrArg conj d1
      simpa only [N, conj_conj, map_zero] using this
    set w := c.2 * conj z with hw
    have hzz : z * conj z = (s : ℝ) := by rw [mul_conj', hs]; push_cast; rfl
    have d4 : conj w + (s : ℝ) * w - ((c.1 * s : ℝ) : ℂ) = 0 := by
      rw [hw, map_mul, conj_conj]; push_cast
      linear_combination (z / 2) * d3 + (c.1 - c.2 * conj z) * hzz
    have d5 := congrArg im d4
    have d6 := congrArg re d4
    simp only [sub_im, add_im, conj_im, im_ofReal_mul, ofReal_im, zero_im, sub_re, add_re, conj_re, re_ofReal_mul,
      ofReal_re, zero_re] at d5 d6
    have d7 : w.im = 0 := by
      have : (1 - s) * w.im = 0 := by linarith
      exact (mul_eq_zero.1 this).resolve_left hs1.ne'
    have d8 : c.1 * (1 + s) = 4 * w.re := by simp only [m] at d2; linarith
    have d9 : c.1 = 0 := by
      have : c.1 * (1 - s) ^ 2 = 0 := by linear_combination (1 + s) * d8 + 4 * d6
      exact (mul_eq_zero.1 this).resolve_right (pow_ne_zero 2 hs1.ne')
    have d10 : w.re = 0 := by rw [d9] at d8; linarith
    have d11 : w = 0 := Complex.ext d10 d7
    have d11' : c.2 * conj z = 0 := d11
    have d12 : c.2 = 0 := by
      have : conj c.2 = 0 := by
        rw [d9] at d3
        push_cast at d3
        linear_combination d3 / 2 - conj z * d11'
      exact (map_eq_zero _).1 this
    exact hc0 (Prod.ext d9 d12)
  let W : ℂ → ℝ := fun ζ => (‖ζ - z‖ ^ 2)⁻¹ * (‖ζ - z‖ ^ 2)⁻¹
  have hW : ContinuousOn W (sphere 0 1) := (continuousOn_inv hz).mul (continuousOn_inv hz)
  have hW0 (ζ : ℂ) (hζ : ζ ∈ sphere (0 : ℂ) 1) : 0 < W ζ := by
    have := (norm_nonneg (ζ - z)).lt_of_ne' (sub_ne hz hζ)
    simp only [W]; positivity
  refine core hg H hn1 hNm (sub_eq_zero.1 ((hq c _ (H.maps _ hin)).trans hc1))
    (sub_eq_zero.1 ((hq c _ (H.maps _ hin')).trans hc2)) hW hW0 ?_
  have hc' : ContinuousOn (fun ζ => (2 * ζ / (ζ - z) ^ 2) • (k ζ : ℂ)) (sphere 0 1) := by
    have a1 : Continuous fun ζ : ℂ => (ζ - z) ^ 2 := by fun_prop
    have a2 : Continuous fun ζ : ℂ => 2 * ζ := by fun_prop
    exact (a2.continuousOn.div a1.continuousOn fun ζ hζ => pow_ne_zero 2 (norm_ne_zero_iff.1 (sub_ne hz hζ))).smul
      (continuousOn_ofReal hkc)
  have i3 := (lin (conj c.2)).circleAverage_comp_comm (circleIntegrable hc')
  rw [i2, map_zero] at i3
  have i4 : Real.circleAverage (fun ζ => c.1 * (k ζ / ‖ζ - z‖ ^ 2)) 0 1 = c.1 * 0 := by
    rw [← i1]; exact Real.circleAverage_fun_smul (a := c.1)
  have i5 := Real.circleAverage_add
    (circleIntegrable (continuousOn_const.mul (continuousOn_div_sq hkc hz)) (k := fun ζ => c.1 * (k ζ / ‖ζ - z‖ ^ 2)))
    (circleIntegrable ((lin (conj c.2)).continuous.comp_continuousOn hc'))
  rw [i3, i4, mul_zero, add_zero] at i5
  rw [← i5]
  refine Real.circleAverage_congr_sphere fun ζ hζ => ?_
  rw [abs_one] at hζ
  simp only [W, Pi.add_apply, Function.comp_apply, lin_apply, conj_conj]
  rw [hq c ζ hζ]
  have h1 := sub_ne hz hζ
  have h2 : ζ - z ≠ 0 := norm_ne_zero_iff.1 h1
  have h3 : c.2 * ((2 * ζ / (ζ - z) ^ 2) • (k ζ : ℂ)) =
      ((k ζ / (‖ζ - z‖ ^ 2) ^ 2 : ℝ) : ℂ) * (c.2 * (2 * ζ) * conj (ζ - z) ^ 2) := by
    have h4 : ((‖ζ - z‖ ^ 2 : ℝ) : ℂ) = (ζ - z) * conj (ζ - z) := by rw [mul_conj']; push_cast; rfl
    have h5 : conj (ζ - z) ≠ 0 := (map_ne_zero _).2 h2
    rw [ofReal_div, ofReal_pow, h4, smul_eq_mul]
    field_simp
  rw [h3, re_ofReal_mul]
  change k ζ * _ * _ = _
  generalize (c.2 * (2 * ζ) * conj (ζ - z) ^ 2).re = G
  generalize k ζ = K
  field_simp

/-! ### The region -/

/-- A convex open set whose boundary is homeomorphic to the circle is bounded and nonempty. -/
theorem region_bounded {Ω : Set ℂ} (ho : IsOpen Ω) (hc : Convex ℝ Ω) (μ : sphere (0 : ℂ) 1 ≃ₜ frontier Ω) :
    Bornology.IsBounded Ω ∧ Ω.Nonempty := by
  haveI : CompactSpace (sphere (0 : ℂ) 1) := isCompact_iff_compactSpace.1 (isCompact_sphere _ _)
  have hfc : IsCompact (frontier Ω) := by
    have := isCompact_range (continuous_subtype_val.comp μ.continuous)
    rwa [range_comp, μ.surjective.range_eq, image_univ, Subtype.range_coe] at this
  have h1 : (1 : ℂ) ∈ sphere (0 : ℂ) 1 := by simp
  obtain ⟨y, hfn⟩ : ∃ y : ℂ, y ∈ frontier Ω := ⟨_, (μ ⟨1, h1⟩).2⟩
  constructor
  · by_contra hb
    obtain ⟨R, hR⟩ := hfc.isBounded.subset_closedBall 0
    set R' := max R 0 with hR'
    have hdisj (z : ℂ) (hz : z ∈ (closedBall (0 : ℂ) R')ᶜ) : z ∉ frontier Ω := fun h =>
      hz (closedBall_subset_closedBall (le_max_left _ _) (hR h))
    have hsub : (closedBall (0 : ℂ) R')ᶜ ⊆ Ω := by
      refine (MittagLeffler.isPreconnected_compl_closedBall (le_max_right R 0)).subset_of_closure_inter_subset ho
        ?_ fun z hz => ?_
      · by_contra hemp
        rw [not_nonempty_iff_eq_empty] at hemp
        refine hb ((isBounded_closedBall (x := (0 : ℂ)) (r := R')).subset fun z hz => ?_)
        by_contra hzn
        exact (Set.eq_empty_iff_forall_notMem.1 hemp z) ⟨hzn, hz⟩
      · by_contra hzn
        exact hdisj z hz.2 ⟨hz.1, by rwa [ho.interior_eq]⟩
    have huniv : Ω = univ := by
      refine eq_univ_of_forall fun z => ?_
      set T : ℝ := ‖z‖ + R' + 1 with hT
      have hT0 : 0 ≤ T := by have := norm_nonneg z; have := le_max_right R 0; linarith
      have hmem (w : ℂ) (hw : ‖w‖ = T) : z + w ∈ Ω := by
        refine hsub ?_
        rw [mem_compl_iff, mem_closedBall_zero_iff, not_le]
        have := norm_sub_norm_le w (-z)
        rw [norm_neg, sub_neg_eq_add, add_comm w] at this
        linarith
      have hTn : ‖(T : ℂ)‖ = T := by rw [norm_real, Real.norm_of_nonneg hT0]
      have := hc (hmem T hTn) (hmem (-T) (by rw [norm_neg, hTn])) (a := 1 / 2) (b := 1 / 2) (by norm_num) (by norm_num)
        (by norm_num)
      convert this using 1
      simp only [real_smul]; push_cast; ring
    rw [huniv, frontier_univ] at hfn
    exact hfn
  · by_contra hemp
    rw [not_nonempty_iff_eq_empty] at hemp
    rw [hemp, frontier_empty] at hfn
    exact hfn

theorem U_mem {Ω : Set ℂ} (ho : IsOpen Ω) (hc : Convex ℝ Ω) (μ : sphere (0 : ℂ) 1 ≃ₜ frontier Ω) {w : ℂ}
    (hw : w ∈ ball (0 : ℂ) 1) : U (ext μ) w ∈ Ω := by
  by_contra hn
  obtain ⟨hb, x, hx⟩ := region_bounded ho hc μ
  have hg := continuousOn_ext μ
  obtain ⟨f, hf⟩ := geometric_hahn_banach_open_point hc ho hn
  have hfg : ContinuousOn (fun ζ => f (ext μ ζ)) (sphere 0 1) := f.continuous.comp_continuousOn hg
  have hle (ζ : ℂ) (hζ : ζ ∈ sphere (0 : ℂ) 1) : f (ext μ ζ) ≤ f (U (ext μ) w) := by
    have h1 : ext μ ζ ∈ closure Ω := by
      rw [ext_apply μ ⟨ζ, hζ⟩]; exact frontier_subset_closure (μ ⟨ζ, hζ⟩).2
    exact closure_minimal (t := {y | f y ≤ f (U (ext μ) w)}) (fun y hy => (hf y hy).le)
      (isClosed_le f.continuous continuous_const) h1
  have heq (ζ : ℂ) (hζ : ζ ∈ sphere (0 : ℂ) 1) : f (ext μ ζ) = f (U (ext μ) w) := by
    by_contra hne
    have h1 : 0 < PR (fun ζ => f (U (ext μ) w) + -1 * f (ext μ ζ)) w := by
      have hcc : ContinuousOn (fun ζ => f (U (ext μ) w) + -1 * f (ext μ ζ)) (sphere 0 1) :=
        continuousOn_const.add (continuousOn_const.mul hfg)
      refine PR_pos hcc hw (fun ζ hζ => ?_) hζ ?_
      · linarith [hle ζ hζ]
      · linarith [lt_of_le_of_ne (hle ζ hζ) hne]
    rw [PR_add (l := fun ζ => -1 * f (ext μ ζ)) continuousOn_const (continuousOn_const.mul hfg) hw, PR_const _ hw,
      PR_mul, ← clm_U hg f hw] at h1
    linarith
  obtain ⟨ψ, r, H⟩ := exists_polar ho hc hb μ hx
  have hlt := hf x hx
  have key (v : ℂ) (hv : v ∈ sphere (0 : ℂ) 1) : 0 < f v := by
    have h1 := heq _ (H.maps v hv)
    rw [H.eq v hv, map_add, ← real_smul, map_smul, smul_eq_mul] at h1
    have h2 : 0 < r v * f v := by linarith
    exact (mul_pos_iff_of_pos_left (H.pos v hv)).1 h2
  have k1 := key 1 (by simp)
  have k2 := key (-1) (by simp)
  rw [map_neg] at k2
  linarith

/-- Q973359, **Radó's theorem (harmonic functions)**, also called the Radó–Kneser–Choquet theorem: let `Ω` be a convex
open subset of the plane and let `μ` be a homeomorphism from the unit circle to the boundary of `Ω`. Then there is a
function `u` that is continuous on the closed unit disc, harmonic in the open disc `D` and equal to `μ` on the circle,
and `u` maps `D` diffeomorphically onto `Ω`: it is the restriction of a bijection `e : D → Ω` such that `e` and its
inverse are infinitely differentiable. The function `u` is the only continuous function on the closed disc that is
harmonic in `D` and equal to `μ` on the circle. (The smoothness of the boundary of `Ω` is not needed.) -/
theorem rado {Ω : Set ℂ} (ho : IsOpen Ω) (hc : Convex ℝ Ω) (μ : sphere (0 : ℂ) 1 ≃ₜ frontier Ω) :
    ∃ u : ℂ → ℂ, (ContinuousOn u (closedBall 0 1) ∧ HarmonicOnNhd u (ball 0 1) ∧ ∀ ζ : sphere (0 : ℂ) 1, u ζ = μ ζ) ∧
      (∃ e : OpenPartialHomeomorph ℂ ℂ, e.source = ball 0 1 ∧ e.target = Ω ∧ EqOn e u (ball 0 1) ∧
        ContDiffOn ℝ ∞ e (ball 0 1) ∧ ContDiffOn ℝ ∞ e.symm Ω) ∧
      ∀ v : ℂ → ℂ, ContinuousOn v (closedBall 0 1) → HarmonicOnNhd v (ball 0 1) →
        (∀ ζ : sphere (0 : ℂ) 1, v ζ = μ ζ) → EqOn v u (closedBall 0 1) := by
  classical
  obtain ⟨hb, -⟩ := region_bounded ho hc μ
  have hg := continuousOn_ext μ
  set g := ext μ with hgdef
  have hmaps : MapsTo (U g) (ball 0 1) Ω := fun w hw => U_mem ho hc μ hw
  have hinj : InjOn (U g) (ball 0 1) := fun z hz w hw h => by
    obtain ⟨ψ, r, H⟩ := exists_polar ho hc hb μ (hmaps hz)
    exact U_injective hg hz hw h H
  have hopen (z : ℂ) (hz : z ∈ ball (0 : ℂ) 1) : map (U g) (𝓝 z) = 𝓝 (U g z) := by
    obtain ⟨ψ, r, H⟩ := exists_polar ho hc hb μ (hmaps hz)
    have h1 : HasStrictFDerivAt (U g) (fderiv ℝ (U g) z) z := 
      (contDiffAt_U hg hz).hasStrictFDerivAt_fderiv (by simp)
    exact h1.map_nhds_eq_of_surj (U_deriv hg hz H)
  have hopen' (s : Set ℂ) (hs : IsOpen s) (hsb : s ⊆ ball 0 1) : IsOpen (U g '' s) := by
    rw [isOpen_iff_mem_nhds]
    rintro _ ⟨z, hz, rfl⟩
    rw [← hopen z (hsb hz)]
    exact image_mem_map (hs.mem_nhds hz)
  have hsurj : U g '' ball 0 1 = Ω := by
    refine hmaps.image_subset.antisymm ?_
    refine hc.isPreconnected.subset_of_closure_inter_subset (hopen' _ isOpen_ball subset_rfl) ?_ ?_
    · exact ⟨U g 0, hmaps (mem_ball_self one_pos), 0, mem_ball_self one_pos, rfl⟩
    · rintro y ⟨hy, hyΩ⟩
      have h1 : IsClosed (U g '' closedBall 0 1) :=
        ((isCompact_closedBall (0 : ℂ) 1).image_of_continuousOn (continuousOn_U hg)).isClosed
      obtain ⟨z, hz, rfl⟩ := closure_minimal (image_mono ball_subset_closedBall) h1 hy
      rw [← ball_union_sphere] at hz
      rcases hz with hz | hz
      · exact ⟨z, hz, rfl⟩
      · rw [U_sphere g hz, hgdef, ext_apply μ ⟨z, hz⟩] at hyΩ
        have h2 := (μ ⟨z, hz⟩).2.2
        rw [ho.interior_eq] at h2
        exact absurd hyΩ h2
  have hbij : BijOn (U g) (ball 0 1) Ω := ⟨hmaps, hinj, hsurj.ge⟩
  let e₀ : PartialEquiv ℂ ℂ := hbij.toPartialEquiv
  have he₀ : (e₀ : ℂ → ℂ) = U g := rfl
  have hcb : ContinuousOn e₀ e₀.source := (continuousOn_U hg).mono ball_subset_closedBall
  have hom : IsOpenMap (e₀.source.domRestrict e₀) := by
    intro s hs
    obtain ⟨t, ht, rfl⟩ := hs
    have h1 : e₀.source.domRestrict e₀ '' (Subtype.val ⁻¹' t) = U g '' (ball 0 1 ∩ t) := by
      ext y; constructor
      · rintro ⟨x, hx, rfl⟩; exact ⟨x, ⟨x.2, hx⟩, rfl⟩
      · rintro ⟨x, hx, rfl⟩; exact ⟨⟨x, hx.1⟩, hx.2, rfl⟩
    rw [h1]
    exact hopen' _ (isOpen_ball.inter ht) inter_subset_left
  let e : OpenPartialHomeomorph ℂ ℂ := OpenPartialHomeomorph.ofContinuousOpenRestrict e₀ hcb hom isOpen_ball
  have hesrc : e.source = ball 0 1 := rfl
  have hetgt : e.target = Ω := rfl
  have heU : (e : ℂ → ℂ) = U g := rfl
  refine ⟨U g, ⟨continuousOn_U hg, fun w hw => harmonicAt_U hg hw, fun ζ => ?_⟩, ⟨e, hesrc, hetgt, fun z _ => rfl, ?_, ?_⟩,
    ?_⟩
  · rw [U_sphere g ζ.2, hgdef, ext_apply]
  · intro z hz; rw [heU]; exact (contDiffAt_U hg hz).contDiffWithinAt
  · intro y hy
    have hz : e.symm y ∈ ball (0 : ℂ) 1 := e.map_target hy
    obtain ⟨ψ, r, H⟩ := exists_polar ho hc hb μ (hmaps hz)
    have hsj := U_deriv hg hz H
    have hij : LinearMap.ker (fderiv ℝ (U g) (e.symm y) : ℂ →ₗ[ℝ] ℂ) = ⊥ :=
      LinearMap.ker_eq_bot.2 (LinearMap.injective_iff_surjective.2 (LinearMap.range_eq_top.1 hsj))
    have h1 := ((contDiffAt_U hg hz).differentiableAt (by simp)).hasFDerivAt
    refine (e.contDiffAt_symm (f₀' := ContinuousLinearEquiv.ofBijective _ hij hsj) hy ?_
      (contDiffAt_U hg hz)).contDiffWithinAt
    rw [ContinuousLinearEquiv.coe_ofBijective]
    exact h1
  · intro v hvc hvh hvb z hz
    rw [← ball_union_sphere] at hz
    have hvg : EqOn v g (sphere 0 1) := fun ζ hζ => by rw [hgdef, ext_apply μ ⟨ζ, hζ⟩]; exact hvb ⟨ζ, hζ⟩
    rcases hz with hz | hz
    · have key (f : ℂ →L[ℝ] ℝ) : f (v z) = f (U g z) := by
        have h1 : HarmonicContOnCl (f ∘ v) (ball 0 1) :=
          ⟨fun w hw => (hvh w hw).comp_CLM f, by
            rw [closure_ball _ one_ne_zero]; exact f.continuous.comp_continuousOn hvc⟩
        rw [clm_U hg f hz]
        exact (PR_harmonic h1 hz).symm.trans (PR_congr (fun ζ hζ => by simp only [Function.comp_apply, hvg hζ]) z)
      exact Complex.ext (key reCLM) (key imCLM)
    · rw [U_sphere g hz]; exact hvg hz

end Thousand.RadoHarmonic
