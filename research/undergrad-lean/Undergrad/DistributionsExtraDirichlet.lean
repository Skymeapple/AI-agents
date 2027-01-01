import Mathlib
import Undergrad.DistributionsPoisson

/-!
# The Dirichlet problem for the Laplace and Poisson equations

Entry 131 of the undergraduate list: maximum principle and uniqueness on a bounded open set, and
solution on a disc by the Poisson integral.
-/

open MeasureTheory Filter Topology Set Module Metric
open InnerProductSpace Laplacian

set_option linter.unusedSectionVars false

namespace Undergrad.DirichletProblem

section Uniqueness

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

/-- At a local maximum the second derivative in every direction is `≤ 0`. -/
lemma second_deriv_nonpos_at {v : E → ℝ} {z : E} (hv : ContDiffAt ℝ 2 v z) (hz : IsLocalMax v z)
    (e : E) : fderiv ℝ (fun y => fderiv ℝ v y e) z e ≤ 0 := by
  by_contra hcon
  push Not at hcon
  have hl : ∀ s : ℝ, HasDerivAt (fun s : ℝ => z + s • e) e s := fun s => by
    simpa using ((hasDerivAt_id s).smul_const e).const_add z
  have hc : Tendsto (fun s : ℝ => z + s • e) (𝓝 0) (𝓝 z) := by
    simpa using (hl 0).continuousAt.tendsto
  have h1 : ∀ᶠ s in 𝓝 (0 : ℝ),
      HasDerivAt (fun s : ℝ => v (z + s • e)) (fderiv ℝ v (z + s • e) e) s := by
    filter_upwards [hc.eventually (hv.eventually (by simp))] with s hs
    exact ((hs.differentiableAt (by simp)).hasFDerivAt).comp_hasDerivAt s (hl s)
  have hp : DifferentiableAt ℝ (fun y => fderiv ℝ v y e) z :=
    ((hv.fderiv_right (m := 1) (by norm_num)).clm_apply contDiffAt_const).differentiableAt
      (by simp)
  have h2 : HasDerivAt (fun s : ℝ => fderiv ℝ v (z + s • e) e)
      (fderiv ℝ (fun y => fderiv ℝ v y e) z e) 0 := by
    have h3 : HasFDerivAt (fun y => fderiv ℝ v y e) (fderiv ℝ (fun y => fderiv ℝ v y e) z)
        (z + (0 : ℝ) • e) := by
      rw [zero_smul, add_zero]; exact hp.hasFDerivAt
    exact h3.comp_hasDerivAt (0 : ℝ) (hl 0)
  have hd : deriv (fun s : ℝ => v (z + s • e)) =ᶠ[𝓝 0] fun s : ℝ => fderiv ℝ v (z + s • e) e :=
    h1.mono fun s hs => hs.deriv
  have hmax : IsLocalMax (fun s : ℝ => v (z + s • e)) 0 := by
    have := hc.eventually hz
    simpa [IsLocalMax, IsMaxFilter] using this
  have hmin : IsLocalMin (fun s : ℝ => v (z + s • e)) 0 := by
    refine isLocalMin_of_deriv_deriv_pos ?_ hmax.deriv_eq_zero h1.self_of_nhds.continuousAt
    rw [hd.deriv_eq, h2.deriv]; exact hcon
  have hconst : (fun s : ℝ => v (z + s • e)) =ᶠ[𝓝 0] fun _ => v (z + (0 : ℝ) • e) := by
    filter_upwards [hmax, hmin] with s h3 h4 using le_antisymm h3 h4
  have h5 := hconst.deriv.deriv_eq
  rw [hd.deriv_eq, h2.deriv] at h5
  simp at h5
  exact hcon.ne' h5

lemma laplacian_eq_sum_at {φ : E → ℝ} {x : E} (hφ : ContDiffAt ℝ 2 φ x) :
    (Δ φ) x = ∑ i, fderiv ℝ (fun y => fderiv ℝ φ y (stdOrthonormalBasis ℝ E i)) x
      (stdOrthonormalBasis ℝ E i) := by
  rw [laplacian_eq_iteratedFDeriv_stdOrthonormalBasis]
  refine Finset.sum_congr rfl fun i _ => ?_
  have h2 : DifferentiableAt ℝ (fderiv ℝ φ) x :=
    (hφ.fderiv_right (m := 1) (by norm_num)).differentiableAt (by simp)
  rw [iteratedFDeriv_two_apply, fderiv_clm_apply h2 (differentiableAt_const _)]
  simp

/-- At a local maximum the Laplacian is `≤ 0`. -/
lemma laplacian_nonpos_of_isLocalMax {v : E → ℝ} {z : E} (hv : ContDiffAt ℝ 2 v z)
    (hz : IsLocalMax v z) : (Δ v) z ≤ 0 := by
  rw [laplacian_eq_sum_at hv]
  exact Finset.sum_nonpos fun i _ => second_deriv_nonpos_at hv hz _

lemma laplacian_norm_sq (x : E) : (Δ (fun y : E => ‖y‖ ^ 2) : E → ℝ) x = (2 : ℝ) * (finrank ℝ E : ℝ) := by
  have e : ∀ v : E, (fun y : E => fderiv ℝ (fun y : E => ‖y‖ ^ 2) y v) =
      fun y => (2 : ℝ) * innerSL ℝ v y := fun v => funext fun y => by
    rw [(hasStrictFDerivAt_norm_sq y).hasFDerivAt.fderiv]
    simp [real_inner_comm]
  rw [laplacian_eq_sum_at (φ := fun y : E => ‖y‖ ^ 2) (contDiff_norm_sq ℝ).contDiffAt]
  have h : ∀ i, fderiv ℝ (fun y => fderiv ℝ (fun y : E => ‖y‖ ^ 2) y (stdOrthonormalBasis ℝ E i)) x
      (stdOrthonormalBasis ℝ E i) = 2 := fun i => by
    rw [e, (((innerSL ℝ (stdOrthonormalBasis ℝ E i)).hasFDerivAt (x := x)).const_mul
      (2 : ℝ)).fderiv]
    simp [(stdOrthonormalBasis ℝ E).orthonormal.1 i]
  rw [Finset.sum_congr rfl fun i _ => h i]
  simp [mul_comm]

variable {U : Set E}

/-- Entry 131, **maximum principle**: let `U` be a bounded open subset of a Euclidean space of
dimension `≥ 1`, and let `w` be continuous on the closure of `U`, `C²` in `U`, with `Δw ≥ 0` in `U`
(for example `w` harmonic). If `w ≤ M` on the boundary of `U`, then `w ≤ M` on the closure
of `U`. -/
theorem maximum_principle (hd : 1 ≤ finrank ℝ E) (hU : IsOpen U) (hb : Bornology.IsBounded U)
    {w : E → ℝ} (hc : ContinuousOn w (closure U)) (hw : ContDiffOn ℝ 2 w U)
    (hΔ : ∀ x ∈ U, 0 ≤ (Δ w) x) {M : ℝ} (hM : ∀ x ∈ frontier U, w x ≤ M) :
    ∀ x ∈ closure U, w x ≤ M := by
  intro x₀ hx₀
  by_contra hcon
  push Not at hcon
  obtain ⟨R, hR⟩ := hb.closure.exists_norm_le
  have hR0 : 0 ≤ R := (norm_nonneg _).trans (hR x₀ hx₀)
  set ε := (w x₀ - M) / (2 * (R ^ 2 + 1)) with hε
  have hm : 0 < w x₀ - M := sub_pos.2 hcon
  have hεp : 0 < ε := by positivity
  have hεR : ε * R ^ 2 < w x₀ - M := by
    rw [hε, div_mul_eq_mul_div, div_lt_iff₀ (by positivity)]; nlinarith [sq_nonneg R]
  have hqc : Continuous fun x : E => ε * ‖x‖ ^ 2 := by fun_prop
  have hvc : ContinuousOn (fun x => w x + ε * ‖x‖ ^ 2) (closure U) := hc.add hqc.continuousOn
  obtain ⟨z, hz, hmax⟩ := hb.isCompact_closure.exists_isMaxOn ⟨x₀, hx₀⟩ hvc
  have h0 : w x₀ ≤ w z + ε * ‖z‖ ^ 2 :=
    le_trans (by nlinarith [sq_nonneg ‖x₀‖]) (hmax hx₀)
  have hzU : z ∈ U := by
    by_contra hzU
    have h1 := hM z ⟨hz, fun h => hzU (interior_subset h)⟩
    have h2 : ‖z‖ ^ 2 ≤ R ^ 2 := pow_le_pow_left₀ (norm_nonneg _) (hR z hz) 2
    nlinarith
  have hwz : ContDiffAt ℝ 2 w z := hw.contDiffAt (hU.mem_nhds hzU)
  have hq : ContDiffAt ℝ 2 (fun x : E => ‖x‖ ^ 2) z := (contDiff_norm_sq ℝ).contDiffAt
  have hloc : IsLocalMax (w + ε • fun x : E => ‖x‖ ^ 2) z :=
    hmax.isLocalMax (mem_of_superset (hU.mem_nhds hzU) subset_closure)
  have hq' : ContDiffAt ℝ 2 (ε • fun x : E => ‖x‖ ^ 2) z := hq.const_smul ε
  have h1 : (Δ (w + ε • fun x : E => ‖x‖ ^ 2)) z ≤ 0 :=
    laplacian_nonpos_of_isLocalMax (hwz.add hq') hloc
  have e1 : (Δ (w + ε • fun x : E => ‖x‖ ^ 2)) z = (Δ w) z + ε * (2 * finrank ℝ E) := by
    rw [hwz.laplacian_add hq', laplacian_smul _ hq, laplacian_norm_sq, smul_eq_mul]
  rw [e1] at h1
  have h2 := hΔ z hzU
  have h3 : (1 : ℝ) ≤ finrank ℝ E := by exact_mod_cast hd
  nlinarith

/-- Entry 131, **uniqueness for the Dirichlet problem**: on a bounded open subset `U` of a Euclidean
space of dimension `≥ 1`, there is at most one function that is continuous on the closure of `U`,
`C²` in `U`, satisfies the Poisson equation `Δu = f` in `U`, and takes given values on the boundary
of `U`. No regularity of the boundary is needed. -/
theorem dirichlet_unique (hd : 1 ≤ finrank ℝ E) (hU : IsOpen U) (hb : Bornology.IsBounded U)
    {u v f : E → ℝ} (hu : ContinuousOn u (closure U)) (hv : ContinuousOn v (closure U))
    (hu2 : ContDiffOn ℝ 2 u U) (hv2 : ContDiffOn ℝ 2 v U) (hΔu : ∀ x ∈ U, (Δ u) x = f x)
    (hΔv : ∀ x ∈ U, (Δ v) x = f x) (h : ∀ x ∈ frontier U, u x = v x) :
    ∀ x ∈ closure U, u x = v x := by
  have key : ∀ {a b : E → ℝ}, ContinuousOn a (closure U) → ContinuousOn b (closure U) →
      ContDiffOn ℝ 2 a U → ContDiffOn ℝ 2 b U → (∀ x ∈ U, (Δ a) x = f x) →
      (∀ x ∈ U, (Δ b) x = f x) → (∀ x ∈ frontier U, a x = b x) → ∀ x ∈ closure U, a x ≤ b x := by
    intro a b ha hb' ha2 hb2 h1 h2 h3 x hx
    have := maximum_principle hd hU hb (w := a - b) (M := 0) (ha.sub hb') (ha2.sub hb2)
      (fun y hy => by
        rw [(ha2.contDiffAt (hU.mem_nhds hy)).laplacian_sub (hb2.contDiffAt (hU.mem_nhds hy)),
          h1 y hy, h2 y hy, sub_self]) (fun y hy => by simp [h3 y hy]) x hx
    simpa using this
  exact fun x hx => le_antisymm (key hu hv hu2 hv2 hΔu hΔv h x hx)
    (key hv hu hv2 hu2 hΔv hΔu (fun y hy => (h y hy).symm) x hx)

end Uniqueness

/-! ### The Poisson integral on a disc -/

section Disc

open Real

variable {c : ℂ} {R : ℝ} {g : ℂ → ℝ}

/-- Entry 131: the **Poisson integral** of a function `g` on the circle of centre `c` and radius
`R`: inside the disc it is the mean over the circle of `P(w, z) g(z)`, where
`P(w, z) = (|z - c|² - |w - c|²) / |z - w|²`; elsewhere it is `g`. -/
noncomputable def poissonIntegral (c : ℂ) (R : ℝ) (g : ℂ → ℝ) (w : ℂ) : ℝ :=
  open scoped Classical in
  if w ∈ ball c R then circleAverage (poissonKernel c w • g) c R else g w

lemma sub_ne_zero_of_sphere {w z : ℂ} (hw : w ∈ ball c R) (hz : z ∈ sphere c R) : z - w ≠ 0 := by
  rw [sub_ne_zero]; rintro rfl
  rw [mem_ball] at hw; rw [mem_sphere] at hz; linarith

lemma continuousOn_poissonKernel {w : ℂ} (hw : w ∈ ball c R) :
    ContinuousOn (poissonKernel c w) (sphere c R) := by
  unfold poissonKernel
  have h1 : Continuous fun z : ℂ => ‖z - c‖ ^ 2 - ‖w - c‖ ^ 2 := by fun_prop
  have h2 : Continuous fun z : ℂ => ‖z - c - (w - c)‖ ^ 2 := by fun_prop
  refine ContinuousOn.div h1.continuousOn h2.continuousOn fun z hz => ?_
  have := sub_ne_zero_of_sphere hw hz
  rw [sub_sub_sub_cancel_right]
  exact pow_ne_zero 2 (norm_ne_zero_iff.2 this)

lemma kernel_identity {c w z : ℂ} (h1 : z - c ≠ 0) (h2 : z - w ≠ 0) (a : ℂ) :
    (2 : ℂ) • (z - w)⁻¹ • a - (z - c)⁻¹ • a =
      (z - c)⁻¹ • (herglotzRieszKernel c w z * a) := by
  have h3 : z - c - (w - c) = z - w := by ring
  rw [herglotzRieszKernel, h3]
  simp only [smul_eq_mul]
  field_simp
  ring

/-- The Herglotz integral is a combination of Cauchy integrals. -/
lemma circleAverage_herglotz (hR : 0 < R) {k : ℂ → ℂ} (hk : ContinuousOn k (sphere c R)) {w : ℂ}
    (hw : w ∈ ball c R) :
    circleAverage (fun z => herglotzRieszKernel c w z * k z) c R =
      (2 : ℂ) • ((2 * π * Complex.I)⁻¹ • ∮ z in C(c, R), (z - w)⁻¹ • k z) -
        (2 * π * Complex.I)⁻¹ • ∮ z in C(c, R), (z - c)⁻¹ • k z := by
  have hcon : ∀ a ∈ ball c R, ContinuousOn (fun z => (z - a)⁻¹ • k z) (sphere c R) :=
    fun a ha => ContinuousOn.smul
      (ContinuousOn.inv₀ (by fun_prop) fun z hz => sub_ne_zero_of_sphere ha hz) hk
  have hi1 : CircleIntegrable (fun z => (2 : ℂ) • (z - w)⁻¹ • k z) c R :=
    ((hcon w hw).const_smul (2 : ℂ)).circleIntegrable hR.le
  have hi2 : CircleIntegrable (fun z => (z - c)⁻¹ • k z) c R :=
    (hcon c (mem_ball_self hR)).circleIntegrable hR.le
  have h1 : ∮ z in C(c, R), (z - c)⁻¹ • (herglotzRieszKernel c w z * k z) =
      ∮ z in C(c, R), ((2 : ℂ) • (z - w)⁻¹ • k z - (z - c)⁻¹ • k z) :=
    circleIntegral.integral_congr hR.le fun z hz =>
      (kernel_identity (sub_ne_zero_of_sphere (mem_ball_self hR) hz)
        (sub_ne_zero_of_sphere hw hz) (k z)).symm
  rw [circleAverage_eq_circleIntegral hR.ne', h1, circleIntegral.integral_sub hi1 hi2,
    circleIntegral.integral_smul, smul_sub, smul_comm (2 : ℂ)]

lemma analyticAt_herglotz (hR : 0 < R) {k : ℂ → ℂ} (hk : ContinuousOn k (sphere c R)) {w : ℂ}
    (hw : w ∈ ball c R) :
    AnalyticAt ℂ (fun w => circleAverage (fun z => herglotzRieszKernel c w z * k z) c R) w := by
  obtain ⟨r, hr⟩ : ∃ r : NNReal, (r : ℝ) = R := ⟨R.toNNReal, Real.coe_toNNReal _ hR.le⟩
  have h1 := (hasFPowerSeriesOn_cauchy_integral (R := r) (c := c) (f := k)
    (by rw [hr]; exact hk.circleIntegrable hR.le)
    (by exact_mod_cast hr ▸ hR)).analyticAt_of_mem (y := w) (by
      rw [Metric.eball_coe, hr]; exact hw)
  rw [hr] at h1
  have h2 := (analyticAt_const (v := (2 : ℂ))).smul h1
  have h3 := h2.sub (analyticAt_const
    (v := (2 * π * Complex.I)⁻¹ • ∮ z in C(c, R), (z - c)⁻¹ • k z))
  refine h3.congr ?_
  filter_upwards [isOpen_ball.mem_nhds hw] with z hz
  exact (circleAverage_herglotz hR hk hz).symm

lemma circleIntegrable_herglotz (hR : 0 < R) {k : ℂ → ℂ} (hk : ContinuousOn k (sphere c R)) {w : ℂ}
    (hw : w ∈ ball c R) : CircleIntegrable (fun z => herglotzRieszKernel c w z * k z) c R := by
  have h1 : Continuous fun z : ℂ => z - c + (w - c) := by fun_prop
  have h2 : Continuous fun z : ℂ => z - c - (w - c) := by fun_prop
  have h3 : ContinuousOn (herglotzRieszKernel c w) (sphere c R) :=
    h1.continuousOn.div h2.continuousOn fun z hz => by
      rw [sub_sub_sub_cancel_right]; exact sub_ne_zero_of_sphere hw hz
  exact (h3.mul hk).circleIntegrable hR.le

/-- The Poisson integral of a continuous function is harmonic in the disc. -/
theorem harmonicOnNhd_poissonIntegral (hR : 0 < R) (hg : ContinuousOn g (sphere c R)) :
    HarmonicOnNhd (poissonIntegral c R g) (ball c R) := by
  have hgc : ContinuousOn (fun z => (g z : ℂ)) (sphere c R) := by fun_prop
  intro w hw
  refine (harmonicAt_congr_nhds ?_).2 (analyticAt_herglotz hR hgc hw).harmonicAt_re
  filter_upwards [isOpen_ball.mem_nhds hw] with w hw
  have hH := circleIntegrable_herglotz hR hgc hw
  have h4 := Complex.reCLM.circleAverage_comp_comm hH
  rw [poissonIntegral, ite_eq_left hw]
  refine Eq.trans ?_ h4
  congr 1
  funext z
  simp [poissonKernel_eq_re_herglotzRieszKernel]

lemma poissonKernel_nonneg {w z : ℂ} (hw : w ∈ ball c R) (hz : z ∈ sphere c R) :
    0 ≤ poissonKernel c w z := by
  rw [mem_ball, dist_eq_norm] at hw
  rw [mem_sphere, dist_eq_norm] at hz
  refine div_nonneg (sub_nonneg.2 ?_) (sq_nonneg _)
  rw [hz]; exact pow_le_pow_left₀ (norm_nonneg _) hw.le 2

lemma circleAverage_poissonKernel {w : ℂ} (hw : w ∈ ball c R) :
    circleAverage (poissonKernel c w) c R = 1 := by
  have h : HarmonicOnNhd (fun _ : ℂ => (1 : ℝ)) (closedBall c R) := fun x _ => harmonicAt_const 1
  have h1 := h.circleAverage_poissonKernel_smul hw
  have e : poissonKernel c w • (fun _ : ℂ => (1 : ℝ)) = poissonKernel c w := by ext z; simp
  rwa [e] at h1

/-- The Poisson integral takes the boundary values `g` continuously. -/
theorem continuousOn_poissonIntegral (hR : 0 < R) (hg : ContinuousOn g (sphere c R)) :
    ContinuousOn (poissonIntegral c R g) (closedBall c R) := by
  have hharm := harmonicOnNhd_poissonIntegral hR hg
  intro z₀ hz₀
  rcases (mem_closedBall.1 hz₀).lt_or_eq with h | h
  · exact (hharm z₀ h).1.continuousAt.continuousWithinAt
  have hz₀s : z₀ ∈ sphere c R := h
  have hz₀b : z₀ ∉ ball c R := fun hb => absurd (mem_ball.1 hb) (by rw [h]; exact lt_irrefl _)
  obtain ⟨M, hM⟩ := (isCompact_sphere c R).exists_bound_of_continuousOn hg
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM z₀ hz₀s)
  rw [Metric.continuousWithinAt_iff]
  intro ε hε
  obtain ⟨δ, hδ, hgδ⟩ := Metric.continuousWithinAt_iff.1 (hg z₀ hz₀s) (ε / 2) (half_pos hε)
  -- near `z₀`, the numerator of the kernel is small
  have hnum : Tendsto (fun w : ℂ => 2 * M * ((R ^ 2 - ‖w - c‖ ^ 2) / (δ / 2) ^ 2)) (𝓝 z₀) (𝓝 0) := by
    have h1 : Continuous fun w : ℂ => 2 * M * ((R ^ 2 - ‖w - c‖ ^ 2) / (δ / 2) ^ 2) := by fun_prop
    have h2 := h1.tendsto z₀
    rw [← dist_eq_norm, h, sub_self, zero_div, mul_zero] at h2
    exact h2
  obtain ⟨η, hη, hηn⟩ := Metric.eventually_nhds_iff.1
    (hnum.eventually (gt_mem_nhds (half_pos hε)))
  refine ⟨min δ (min η (δ / 2)), by positivity, fun {w} hw hwd => ?_⟩
  have hw1 : dist w z₀ < δ := hwd.trans_le (min_le_left _ _)
  have hw2 : dist w z₀ < η := hwd.trans_le ((min_le_right _ _).trans (min_le_left _ _))
  have hw3 : dist w z₀ < δ / 2 := hwd.trans_le ((min_le_right _ _).trans (min_le_right _ _))
  have hz₀e : poissonIntegral c R g z₀ = g z₀ := ite_eq_right hz₀b
  rw [hz₀e]
  rcases (mem_closedBall.1 hw).lt_or_eq with hwb | hws
  swap
  · have : w ∉ ball c R := fun hb => absurd (mem_ball.1 hb) (by rw [hws]; exact lt_irrefl _)
    rw [show poissonIntegral c R g w = g w from ite_eq_right this]
    exact (hgδ hws hw1).trans (half_lt_self hε)
  have hwb' : w ∈ ball c R := hwb
  rw [show poissonIntegral c R g w = circleAverage (poissonKernel c w • g) c R from
    ite_eq_left hwb']
  have hP := continuousOn_poissonKernel hwb'
  have hPi : CircleIntegrable (poissonKernel c w) c R := hP.circleIntegrable hR.le
  have i1 : CircleIntegrable (poissonKernel c w • g) c R := (hP.smul hg).circleIntegrable hR.le
  have i2 : CircleIntegrable (g z₀ • poissonKernel c w) c R := hPi.const_smul
  set B := 2 * M * ((R ^ 2 - ‖w - c‖ ^ 2) / (δ / 2) ^ 2) with hB
  have hBlt : B < ε / 2 := hηn hw2
  have hnum0 : 0 ≤ R ^ 2 - ‖w - c‖ ^ 2 := by
    rw [← dist_eq_norm]
    exact sub_nonneg.2 (pow_le_pow_left₀ dist_nonneg hwb.le 2)
  have hB0 : 0 ≤ B := by positivity
  have hpt : ∀ z ∈ sphere c |R|, ‖(poissonKernel c w • g - g z₀ • poissonKernel c w) z‖ ≤
      ((ε / 2) • poissonKernel c w + fun _ => B : ℂ → ℝ) z := by
    rw [abs_of_pos hR]
    intro z hz
    have hp := poissonKernel_nonneg hwb' hz
    simp only [Pi.sub_apply, Pi.mul_apply, Pi.smul_apply, Pi.add_apply, smul_eq_mul]
    rw [show poissonKernel c w z * g z - g z₀ * poissonKernel c w z =
      poissonKernel c w z * (g z - g z₀) by ring, norm_mul, Real.norm_of_nonneg hp]
    by_cases hzδ : dist z z₀ < δ
    · have := (hgδ hz hzδ).le
      rw [dist_eq_norm] at this
      nlinarith
    · have h1 : ‖g z - g z₀‖ ≤ 2 * M := (norm_sub_le _ _).trans
        (by linarith [hM z hz, hM z₀ hz₀s])
      have h2 : δ / 2 ≤ ‖z - w‖ := by
        rw [← dist_eq_norm]
        have := dist_triangle z w z₀
        push Not at hzδ
        linarith
      have h3 : poissonKernel c w z ≤ (R ^ 2 - ‖w - c‖ ^ 2) / (δ / 2) ^ 2 := by
        rw [poissonKernel, sub_sub_sub_cancel_right, ← dist_eq_norm z c, mem_sphere.1 hz]
        gcongr
      calc _ ≤ (R ^ 2 - ‖w - c‖ ^ 2) / (δ / 2) ^ 2 * (2 * M) := by gcongr
        _ = B := by rw [hB]; ring
        _ ≤ _ := by nlinarith
  have h1 : circleAverage (poissonKernel c w • g) c R - g z₀ =
      circleAverage (poissonKernel c w • g - g z₀ • poissonKernel c w) c R := by
    rw [circleAverage_sub i1 i2, circleAverage_smul, circleAverage_poissonKernel hwb']
    simp only [smul_eq_mul, mul_one]
  have i3 : CircleIntegrable ((ε / 2) • poissonKernel c w + fun _ => B) c R :=
    (hPi.const_smul).add (circleIntegrable_const _ _ _)
  rw [dist_eq_norm, h1]
  calc _ ≤ circleAverage (fun z => ‖(poissonKernel c w • g - g z₀ • poissonKernel c w) z‖) c R :=
        norm_circleAverage_le_circleAverage_norm
    _ ≤ circleAverage ((ε / 2) • poissonKernel c w + fun _ => B) c R :=
        circleAverage_mono (i1.sub i2).norm i3 hpt
    _ = ε / 2 + B := by
        rw [circleAverage_add hPi.const_smul (circleIntegrable_const _ _ _), circleAverage_smul,
          circleAverage_poissonKernel hwb', circleAverage_const, smul_eq_mul, mul_one]
    _ < ε := by linarith

/-- Entry 131, **the Dirichlet problem on a disc**: for `g` continuous on the circle of centre `c`
and radius `R > 0`, the Poisson integral of `g` is continuous on the closed disc, harmonic in the
open disc and equal to `g` on the circle; and it is the only function with these properties on the
closed disc. -/
theorem dirichlet_disc (hR : 0 < R) (hg : ContinuousOn g (sphere c R)) :
    (ContinuousOn (poissonIntegral c R g) (closedBall c R) ∧
      HarmonicOnNhd (poissonIntegral c R g) (ball c R) ∧
      ∀ z ∈ sphere c R, poissonIntegral c R g z = g z) ∧
    ∀ v : ℂ → ℝ, ContinuousOn v (closedBall c R) → HarmonicOnNhd v (ball c R) →
      (∀ z ∈ sphere c R, v z = g z) → ∀ z ∈ closedBall c R, v z = poissonIntegral c R g z := by
  have h1 := continuousOn_poissonIntegral hR hg
  have h2 := harmonicOnNhd_poissonIntegral hR hg
  have h3 : ∀ z ∈ sphere c R, poissonIntegral c R g z = g z := fun z hz =>
    ite_eq_right fun hb => absurd (mem_ball.1 hb) (by rw [mem_sphere.1 hz]; exact lt_irrefl _)
  refine ⟨⟨h1, h2, h3⟩, fun v hv hvh hvg z hz => ?_⟩
  have hcl : closure (ball c R) = closedBall c R := closure_ball c hR.ne'
  refine dirichlet_unique (f := 0) (by simp) isOpen_ball isBounded_ball (hcl ▸ hv) (hcl ▸ h1)
    hvh.contDiffOn h2.contDiffOn (fun x hx => (hvh x hx).2.self_of_nhds)
    (fun x hx => (h2 x hx).2.self_of_nhds) (fun x hx => ?_) z (hcl ▸ hz)
  rw [frontier_ball c hR.ne'] at hx
  rw [hvg x hx, h3 x hx]

end Disc

end Undergrad.DirichletProblem
