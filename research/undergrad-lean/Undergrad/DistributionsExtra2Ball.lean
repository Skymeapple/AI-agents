import Mathlib
import Undergrad.DistributionsExtraWave3
import Undergrad.DistributionsExtraDirichlet

/-!
# The Dirichlet problem on a ball in any dimension

Entry 131 of the undergraduate list: in a Euclidean space of dimension at least two, the Poisson
integral solves the Dirichlet problem for the Laplace equation on a ball.
-/

open MeasureTheory Filter Topology Set Metric Module
open scoped ContDiff
open InnerProductSpace Laplacian

set_option linter.unusedSectionVars false

namespace Undergrad.BallDirichlet

open Undergrad.Wave3 Undergrad.DirichletProblem

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-! ### Weighted integrals over the sphere with a parameter -/

section Param

variable {g : sphere (0 : E) 1 → ℝ}

lemma continuous_wInt {G : E × E → ℝ} (hG : Continuous G) (hg : Continuous g) :
    Continuous fun p : E => ∫ ξ : sphere (0 : E) 1, g ξ * G (p, ξ) ∂(surf E) := by
  have h : Continuous (Function.uncurry fun (p : E) (ξ : sphere (0 : E) 1) => g ξ * G (p, ξ)) := by
    change Continuous fun q : E × sphere (0 : E) 1 => g q.2 * G (q.1, (q.2 : E))
    fun_prop
  have := continuous_parametric_integral_of_continuous (μ := surf E) h
    (s := (univ : Set (sphere (0 : E) 1))) isCompact_univ
  simpa using this

lemma hasFDerivAt_wInt {G : E × E → ℝ} (hG : ContDiff ℝ 1 G) (hg : Continuous g) (p : E) :
    HasFDerivAt (fun p : E => ∫ ξ : sphere (0 : E) 1, g ξ * G (p, ξ) ∂(surf E))
      (∫ ξ : sphere (0 : E) 1, g ξ • (fderiv ℝ G (p, ξ)).comp (ContinuousLinearMap.inl ℝ E E)
        ∂(surf E)) p := by
  have hc : Continuous fun q : E × sphere (0 : E) 1 =>
      g q.2 • (fderiv ℝ G (q.1, (q.2 : E))).comp (ContinuousLinearMap.inl ℝ E E) := by
    have h1 : Continuous fun q : E × sphere (0 : E) 1 => fderiv ℝ G (q.1, (q.2 : E)) :=
      (hG.continuous_fderiv (by simp)).comp (by fun_prop)
    exact (hg.comp continuous_snd).smul (h1.clm_comp continuous_const)
  obtain ⟨M, hM⟩ := ((isCompact_closedBall p 1).prod
    (isCompact_univ : IsCompact (univ : Set (sphere (0 : E) 1)))).exists_bound_of_continuousOn
      hc.continuousOn
  have hs : ∀ q : E, Continuous fun ξ : sphere (0 : E) 1 => g ξ * G (q, (ξ : E)) := fun q =>
    hg.mul (hG.continuous.comp (by fun_prop))
  refine hasFDerivAt_integral_of_dominated_of_fderiv_le (bound := fun _ => M) (𝕜 := ℝ)
    (F' := fun p (ξ : sphere (0 : E) 1) =>
      g ξ • (fderiv ℝ G (p, ξ)).comp (ContinuousLinearMap.inl ℝ E E)) (s := closedBall p 1)
    (closedBall_mem_nhds p one_pos) ?_ ?_ ?_ ?_ ?_ ?_
  · exact .of_forall fun q => (hs q).aestronglyMeasurable
  · exact integrable_sphere (hs p)
  · exact (hc.comp (by fun_prop : Continuous fun ξ : sphere (0 : E) 1 => (p, ξ))).aestronglyMeasurable
  · exact ae_of_all _ fun ξ q hq => hM (q, ξ) ⟨hq, mem_univ _⟩
  · exact integrable_const _
  · refine ae_of_all _ fun ξ q _ => ?_
    exact (((hG.differentiable (by simp) (q, (ξ : E))).hasFDerivAt).comp q
      (hasFDerivAt_prodMk_left q _)).const_mul (g ξ)

lemma fderiv_wInt {G : E × E → ℝ} (hG : ContDiff ℝ 1 G) (hg : Continuous g) (p v : E) :
    fderiv ℝ (fun p : E => ∫ ξ : sphere (0 : E) 1, g ξ * G (p, ξ) ∂(surf E)) p v =
      ∫ ξ : sphere (0 : E) 1, g ξ * fderiv ℝ G (p, ξ) (v, 0) ∂(surf E) := by
  rw [(hasFDerivAt_wInt hG hg p).fderiv, ContinuousLinearMap.integral_apply]
  · rfl
  · have h1 : Continuous fun ξ : sphere (0 : E) 1 => fderiv ℝ G (p, (ξ : E)) :=
      (hG.continuous_fderiv (by simp)).comp (by fun_prop)
    exact (hg.smul (h1.clm_comp continuous_const)).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)

lemma contDiff_wInt (n : ℕ) {G : E × E → ℝ} (hG : ContDiff ℝ n G) (hg : Continuous g) :
    ContDiff ℝ n fun p : E => ∫ ξ : sphere (0 : E) 1, g ξ * G (p, ξ) ∂(surf E) := by
  induction n generalizing G with
  | zero => exact contDiff_zero.2 (continuous_wInt hG.continuous hg)
  | succ n ih =>
    push_cast at hG ⊢
    have h1 : ContDiff ℝ 1 G := hG.of_le (by simp)
    refine contDiff_succ_iff_fderiv_apply.2
      ⟨fun p => (hasFDerivAt_wInt h1 hg p).differentiableAt, by simp, fun v => ?_⟩
    simp only [fderiv_wInt h1 hg]
    exact ih ((hG.fderiv_right le_rfl).clm_apply contDiff_const)

/-- The Laplacian can be taken under the integral. -/
lemma laplacian_wInt {G : E × E → ℝ} (hG : ContDiff ℝ 2 G) (hg : Continuous g) (p : E) :
    (Δ (fun p : E => ∫ ξ : sphere (0 : E) 1, g ξ * G (p, ξ) ∂(surf E))) p =
      ∫ ξ : sphere (0 : E) 1, g ξ * (Δ (fun p : E => G (p, ξ))) p ∂(surf E) := by
  have h1 : ContDiff ℝ 1 G := hG.of_le (by norm_num)
  have h2 : ∀ v : E, ContDiff ℝ 1 fun q : E × E => fderiv ℝ G q (v, 0) := fun v =>
    (hG.fderiv_right (by norm_num)).clm_apply contDiff_const
  have hsl : ∀ {H : E × E → ℝ}, ContDiff ℝ 1 H → ∀ (ξ x v : E),
      fderiv ℝ (fun p => H (p, ξ)) x v = fderiv ℝ H (x, ξ) (v, 0) := fun hH ξ x v => by
    have h := ((hH.differentiable (by simp)) (x, ξ)).hasFDerivAt.comp x
      (hasFDerivAt_prodMk_left x ξ)
    exact congrArg (fun L : E →L[ℝ] ℝ => L v) h.fderiv
  have h3 : ContDiff ℝ 2 fun p : E => ∫ ξ : sphere (0 : E) 1, g ξ * G (p, ξ) ∂(surf E) := by
    exact_mod_cast contDiff_wInt 2 (by exact_mod_cast hG) hg
  rw [laplacian_eq_sum_at h3.contDiffAt]
  have h4 : ∀ ξ : E, (Δ (fun p : E => G (p, ξ))) p = ∑ i, fderiv ℝ
      (fun q : E × E => fderiv ℝ G q (stdOrthonormalBasis ℝ E i, 0)) (p, ξ)
      (stdOrthonormalBasis ℝ E i, 0) := fun ξ => by
    have hs : ContDiff ℝ 2 fun p : E => G (p, ξ) :=
      hG.comp (f := fun p : E => (p, ξ)) (by fun_prop)
    rw [laplacian_eq_sum_at hs.contDiffAt]
    refine Finset.sum_congr rfl fun i _ => ?_
    simp only [hsl h1]
    exact hsl (h2 _) ξ p _
  simp only [h4, Finset.mul_sum, fderiv_wInt h1 hg]
  have h5 : ∀ i, Integrable (fun ξ : sphere (0 : E) 1 => g ξ * fderiv ℝ
      (fun q : E × E => fderiv ℝ G q (stdOrthonormalBasis ℝ E i, 0)) (p, ξ)
      (stdOrthonormalBasis ℝ E i, 0)) (surf E) := fun i =>
    integrable_sphere (hg.mul ((((h2 (stdOrthonormalBasis ℝ E i)).continuous_fderiv
      (by simp)).clm_apply continuous_const).comp
        (f := fun ξ : sphere (0 : E) 1 => (p, (ξ : E))) (by fun_prop)))
  rw [integral_finsetSum _ fun i _ => h5 i]
  exact Finset.sum_congr rfl fun i _ => fderiv_wInt (h2 _) hg p _

end Param

/-! ### The Poisson kernel is harmonic -/

lemma two_le_infty : (2 : WithTop ℕ∞) ≤ ∞ := WithTop.coe_le_coe.2 (le_top : (2 : ℕ∞) ≤ ⊤)

lemma fderiv_of_line {f : E → ℝ} {y e : E} {a : ℝ} (hf : DifferentiableAt ℝ f y)
    (h : HasDerivAt (fun t : ℝ => f (y + t • e)) a 0) : fderiv ℝ f y e = a := by
  have h1 : HasDerivAt (fun t : ℝ => y + t • e) e 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).smul_const e).const_add y
  have h2 : HasFDerivAt f (fderiv ℝ f y) (y + (0 : ℝ) • e) := by simpa using hf.hasFDerivAt
  exact (h2.comp_hasDerivAt (0 : ℝ) h1).unique h

lemma hasDerivAt_line_sq (b y e : E) : HasDerivAt (fun t : ℝ => ‖y + t • e - b‖ ^ 2)
    (2 * inner ℝ (y - b) e) 0 := by
  have h1 : HasDerivAt (fun t : ℝ => y + t • e - b) e 0 := by
    simpa using (((hasDerivAt_id (0 : ℝ)).smul_const e).const_add y).sub_const b
  simpa using h1.norm_sq

lemma hasDerivAt_line_inner (b y e : E) : HasDerivAt (fun t : ℝ => (inner ℝ (y + t • e - b) e : ℝ))
    (inner ℝ e e) 0 := by
  have h1 : HasDerivAt (fun t : ℝ => y + t • e - b) e 0 := by
    simpa using (((hasDerivAt_id (0 : ℝ)).smul_const e).const_add y).sub_const b
  simpa using h1.inner ℝ (hasDerivAt_const (0 : ℝ) e)

/-- The function `(R² - |z - c|²) |z - b|^(-d)`, with `|b - c| = R`, is harmonic away from `b`. -/
lemma laplacian_kernel {R : ℝ} {c b z : E} (hb : ‖b - c‖ = R) (hz : z ≠ b) :
    (Δ (fun z : E => (R ^ 2 - ‖z - c‖ ^ 2) * (‖z - b‖ ^ 2) ^ (-(finrank ℝ E : ℝ) / 2))) z = 0 := by
  set a : ℝ := -(finrank ℝ E : ℝ) / 2 with ha
  have hs : ∀ {y : E}, y ≠ b → 0 < ‖y - b‖ ^ 2 := fun h =>
    pow_pos (norm_pos_iff.2 (sub_ne_zero.2 h)) 2
  have cn : ∀ b : E, ContDiff ℝ ∞ fun y : E => ‖y - b‖ ^ 2 := fun b =>
    (contDiff_id.sub contDiff_const).norm_sq ℝ
  have cr : ∀ (r : ℝ) {y : E}, y ≠ b → ContDiffAt ℝ ∞ (fun y : E => (‖y - b‖ ^ 2) ^ r) y :=
    fun r y hy => (cn b).contDiffAt.rpow_const_of_ne (hs hy).ne'
  have ci : ∀ b e : E, ContDiff ℝ ∞ fun y : E => (inner ℝ (y - b) e : ℝ) := fun b e =>
    (contDiff_id.sub contDiff_const).inner ℝ contDiff_const
  have hk : ∀ {y : E}, y ≠ b → ContDiffAt ℝ ∞
      (fun z : E => (R ^ 2 - ‖z - c‖ ^ 2) * (‖z - b‖ ^ 2) ^ a) y := fun hy =>
    (contDiffAt_const.sub (cn c).contDiffAt).mul (cr a hy)
  have hrp : ∀ (r : ℝ) (e : E) {y : E}, y ≠ b → HasDerivAt (fun t : ℝ => (‖y + t • e - b‖ ^ 2) ^ r)
      (2 * inner ℝ (y - b) e * r * (‖y - b‖ ^ 2) ^ (r - 1)) 0 := fun r e y hy => by
    have := (hasDerivAt_line_sq b y e).rpow_const (p := r) (Or.inl (by simpa using (hs hy).ne'))
    simpa using this
  -- first derivatives
  have d1 : ∀ (e : E) {y : E}, y ≠ b →
      fderiv ℝ (fun z : E => (R ^ 2 - ‖z - c‖ ^ 2) * (‖z - b‖ ^ 2) ^ a) y e =
        -(2 * inner ℝ (y - c) e) * (‖y - b‖ ^ 2) ^ a + (R ^ 2 - ‖y - c‖ ^ 2) *
          (2 * inner ℝ (y - b) e * a * (‖y - b‖ ^ 2) ^ (a - 1)) := fun e y hy => by
    refine fderiv_of_line ((hk hy).differentiableAt (by simp)) ?_
    have := ((hasDerivAt_line_sq c y e).const_sub (R ^ 2)).mul (hrp a e hy)
    refine this.congr_deriv ?_
    simp only [zero_smul, add_zero]
  -- second derivatives
  have d2 : ∀ e : E, fderiv ℝ (fun y => fderiv ℝ
      (fun z : E => (R ^ 2 - ‖z - c‖ ^ 2) * (‖z - b‖ ^ 2) ^ a) y e) z e =
      -2 * (inner ℝ e e) * (‖z - b‖ ^ 2) ^ a -
        8 * a * (‖z - b‖ ^ 2) ^ (a - 1) * (inner ℝ (z - c) e * inner ℝ e (z - b)) +
        (R ^ 2 - ‖z - c‖ ^ 2) * (2 * a) * ((‖z - b‖ ^ 2) ^ (a - 1) * inner ℝ e e +
          2 * (a - 1) * (‖z - b‖ ^ 2) ^ (a - 1 - 1) * (inner ℝ (z - b) e * inner ℝ e (z - b))) :=
    fun e => by
    have h1 : (fun y => fderiv ℝ (fun z : E => (R ^ 2 - ‖z - c‖ ^ 2) * (‖z - b‖ ^ 2) ^ a) y e)
        =ᶠ[𝓝 z] fun y => -(2 * inner ℝ (y - c) e) * (‖y - b‖ ^ 2) ^ a + (R ^ 2 - ‖y - c‖ ^ 2) *
          (2 * inner ℝ (y - b) e * a * (‖y - b‖ ^ 2) ^ (a - 1)) :=
      mem_of_superset (isOpen_ne.mem_nhds hz) fun y hy => d1 e hy
    rw [h1.fderiv_eq]
    refine fderiv_of_line ?_ ?_
    · refine ContDiffAt.differentiableAt (n := ∞) ?_ (by simp)
      exact ((contDiffAt_const.mul (ci c e).contDiffAt).neg.mul (cr a hz)).add
        ((contDiffAt_const.sub (cn c).contDiffAt).mul
          (((contDiffAt_const.mul (ci b e).contDiffAt).mul contDiffAt_const).mul (cr (a - 1) hz)))
    · have h2 := ((((hasDerivAt_line_inner c z e).const_mul 2).neg).mul (hrp a e hz)).add
        (((hasDerivAt_line_sq c z e).const_sub (R ^ 2)).mul
          ((((hasDerivAt_line_inner b z e).const_mul 2).mul_const a).mul (hrp (a - 1) e hz)))
      refine h2.congr_deriv ?_
      simp only [Pi.mul_apply, Pi.neg_apply, zero_smul, add_zero, real_inner_comm e (z - b)]
      ring
  rw [laplacian_eq_sum_at ((hk hz).of_le two_le_infty)]
  simp only [d2]
  set B := stdOrthonormalBasis ℝ E with hB
  have s1 : ∑ i, (inner ℝ (B i) (B i) : ℝ) = finrank ℝ E := by
    simp [B.orthonormal.1]
  have s2 : (inner ℝ (z - b) (z - b) : ℝ) = ‖z - b‖ ^ 2 := real_inner_self_eq_norm_sq _
  simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.sum_mul,
    B.sum_inner_mul_inner, s1, s2]
  have hp := hs hz
  set s := ‖z - b‖ ^ 2 with hsdef
  have e1 : s ^ (a - 1 - 1) * s = s ^ (a - 1) := by
    rw [← Real.rpow_add_one hp.ne']; congr 1; ring
  have e2 : s ^ a = s ^ (a - 1) * s := by
    rw [← Real.rpow_add_one hp.ne']; congr 1; ring
  have e3 : s - 2 * inner ℝ (z - c) (z - b) + ‖z - c‖ ^ 2 = R ^ 2 := by
    have h1 := norm_sub_sq_real (z - c) (z - b)
    rw [show z - c - (z - b) = b - c by abel, hb] at h1
    rw [hsdef]; linarith
  have e4 : (finrank ℝ E : ℝ) = -2 * a := by rw [ha]; ring
  rw [mul_assoc _ (s ^ (a - 1 - 1)) s, e1, e2, e4, ← e3]
  ring

/-! ### The Poisson integral -/

/-- The Poisson kernel of the ball with centre `c` and radius `R` at the boundary point `b`. -/
noncomputable def kernel (c : E) (R : ℝ) (z b : E) : ℝ :=
  R ^ (finrank ℝ E - 2) * (R ^ 2 - ‖z - c‖ ^ 2) / ‖z - b‖ ^ finrank ℝ E

/-- The mean over the unit sphere. -/
noncomputable def avg (f : E → ℝ) : ℝ :=
  ((surf E).real univ)⁻¹ * ∫ ξ : sphere (0 : E) 1, f ξ ∂(surf E)

/-- Entry 131: the **Poisson integral** of `g` on the ball with centre `c` and radius `R` in a
Euclidean space of dimension `d`. For `|z - c| < R` it is the mean of `P(z, b) g(b)` over the points
`b = c + Rξ` of the sphere, where `P(z, b) = R^(d-2) (R² - |z - c|²) / |z - b|^d`; elsewhere it
is `g`. -/
noncomputable def poissonIntegral (c : E) (R : ℝ) (g : E → ℝ) (z : E) : ℝ :=
  open scoped Classical in
  if z ∈ ball c R then avg fun ξ => kernel c R z (c + R • ξ) * g (c + R • ξ) else g z

lemma kernel_eq (c : E) (R : ℝ) (z b : E) : kernel c R z b = R ^ (finrank ℝ E - 2) *
    ((R ^ 2 - ‖z - c‖ ^ 2) * (‖z - b‖ ^ 2) ^ (-(finrank ℝ E : ℝ) / 2)) := by
  have h : (‖z - b‖ ^ 2) ^ (-(finrank ℝ E : ℝ) / 2) = (‖z - b‖ ^ finrank ℝ E)⁻¹ := by
    rw [neg_div, Real.rpow_neg (by positivity), ← Real.rpow_natCast ‖z - b‖ 2,
      ← Real.rpow_mul (norm_nonneg _), Nat.cast_ofNat, mul_div_cancel₀ _ two_ne_zero,
      Real.rpow_natCast]
  rw [h, kernel, div_eq_mul_inv, mul_assoc]

/-- A smooth function on the line that equals `s^r` for `s ≥ δ`. -/
lemma exists_smooth_rpow {δ : ℝ} (hδ : 0 < δ) (r : ℝ) :
    ∃ φ : ℝ → ℝ, ContDiff ℝ ∞ φ ∧ ∀ s, δ ≤ s → φ s = s ^ r := by
  set ψ : ℝ → ℝ := fun s => δ / 2 + Real.smoothTransition ((s - δ / 2) / (δ / 2)) * (s - δ / 2)
  have hψ : ∀ s, 0 < ψ s := fun s => by
    rcases le_total s (δ / 2) with h | h
    · have : Real.smoothTransition ((s - δ / 2) / (δ / 2)) = 0 :=
        Real.smoothTransition.zero_of_nonpos (div_nonpos_of_nonpos_of_nonneg (by linarith)
          (by linarith))
      simp only [ψ, this]; linarith
    · have := mul_nonneg (Real.smoothTransition.nonneg ((s - δ / 2) / (δ / 2))) (sub_nonneg.2 h)
      simp only [ψ]; linarith
  have hc : ContDiff ℝ ∞ ψ := by
    have h1 : ContDiff ℝ ∞ fun s : ℝ => (s - δ / 2) / (δ / 2) := by fun_prop
    exact contDiff_const.add ((Real.smoothTransition.contDiff.comp h1).mul (by fun_prop))
  refine ⟨fun s => ψ s ^ r, hc.rpow_const_of_ne fun s => (hψ s).ne', fun s hs => ?_⟩
  have : Real.smoothTransition ((s - δ / 2) / (δ / 2)) = 1 :=
    Real.smoothTransition.one_of_one_le ((one_le_div (by linarith)).2 (by linarith))
  simp only [ψ, this]
  congr 1; ring

variable {c : E} {R : ℝ} {g : E → ℝ}

lemma continuous_boundary (hR : 0 < R) (hg : ContinuousOn g (sphere c R)) :
    Continuous fun ξ : sphere (0 : E) 1 => g (c + R • (ξ : E)) := by
  refine hg.comp_continuous (by fun_prop) fun ξ => ?_
  simp [norm_smul, abs_of_pos hR]

lemma dist_le_norm_sub (hR : 0 < R) (z : E) (ξ : sphere (0 : E) 1) :
    R - ‖z - c‖ ≤ ‖z - (c + R • (ξ : E))‖ := by
  have h1 : ‖R • (ξ : E)‖ = R := by simp [norm_smul, abs_of_pos hR]
  have h2 := norm_sub_norm_le (R • (ξ : E)) (z - c)
  rw [h1, norm_sub_rev (R • (ξ : E))] at h2
  rwa [← sub_sub]

/-- The Poisson integral of a continuous function is harmonic in the ball. -/
theorem harmonicOnNhd_avg (hR : 0 < R) (hg : ContinuousOn g (sphere c R)) :
    HarmonicOnNhd (fun z => avg fun ξ => kernel c R z (c + R • ξ) * g (c + R • ξ)) (ball c R) := by
  intro z₀ hz₀
  have hz₀' : ‖z₀ - c‖ < R := by rwa [mem_ball, dist_eq_norm] at hz₀
  set r := (R - ‖z₀ - c‖) / 2 with hr
  have hr0 : 0 < r := by rw [hr]; linarith
  obtain ⟨φ, hφ, hφe⟩ := exists_smooth_rpow (pow_pos hr0 2) (-(finrank ℝ E : ℝ) / 2)
  set G : E × E → ℝ := fun q => R ^ (finrank ℝ E - 2) *
    ((R ^ 2 - ‖q.1 - c‖ ^ 2) * φ (‖q.1 - (c + R • q.2)‖ ^ 2)) with hG
  have hGc : ContDiff ℝ 2 G := by
    have h1 : ContDiff ℝ ∞ fun q : E × E => ‖q.1 - c‖ ^ 2 :=
      (contDiff_fst.sub contDiff_const).norm_sq ℝ
    have h2 : ContDiff ℝ ∞ fun q : E × E => ‖q.1 - (c + R • q.2)‖ ^ 2 :=
      (by fun_prop : ContDiff ℝ ∞ fun q : E × E => q.1 - (c + R • q.2)).norm_sq ℝ
    exact (contDiff_const.mul ((contDiff_const.sub h1).mul (hφ.comp h2))).of_le
      two_le_infty
  have hgc := continuous_boundary hR hg
  have hfar : ∀ z ∈ ball z₀ r, ∀ ξ : sphere (0 : E) 1, r ≤ ‖z - (c + R • (ξ : E))‖ :=
    fun z hz ξ => by
    refine le_trans ?_ (dist_le_norm_sub hR z ξ)
    have h1 := norm_add_le (z - z₀) (z₀ - c)
    rw [sub_add_sub_cancel] at h1
    rw [mem_ball, dist_eq_norm] at hz
    rw [hr] at hz ⊢; linarith
  have hGk : ∀ z ∈ ball z₀ r, ∀ ξ : sphere (0 : E) 1, G (z, ξ) = kernel c R z (c + R • (ξ : E)) :=
    fun z hz ξ => by
    rw [kernel_eq, hG]
    simp only
    rw [hφe _ (pow_le_pow_left₀ hr0.le (hfar z hz ξ) 2)]
  have hU := contDiff_wInt 2 (by exact_mod_cast hGc) hgc
  have hev : (fun z => avg fun ξ => kernel c R z (c + R • ξ) * g (c + R • ξ)) =ᶠ[𝓝 z₀]
      ((surf E).real univ)⁻¹ • fun z =>
        ∫ ξ : sphere (0 : E) 1, g (c + R • (ξ : E)) * G (z, ξ) ∂(surf E) := by
    filter_upwards [ball_mem_nhds z₀ hr0] with z hz
    simp only [avg, Pi.smul_apply, smul_eq_mul]
    congr 1
    exact integral_congr_ae (ae_of_all _ fun ξ => by simp only [hGk z hz ξ]; ring)
  refine (harmonicAt_congr_nhds hev).2 (HarmonicAt.const_smul
    ⟨(by exact_mod_cast hU.contDiffAt), ?_⟩)
  filter_upwards [ball_mem_nhds z₀ hr0] with z hz
  rw [laplacian_wInt hGc hgc]
  refine (integral_congr_ae (ae_of_all _ fun ξ => ?_)).trans (integral_zero _ _)
  have h1 : (fun p : E => G (p, ξ)) =ᶠ[𝓝 z] R ^ (finrank ℝ E - 2) • fun z : E =>
      (R ^ 2 - ‖z - c‖ ^ 2) * (‖z - (c + R • (ξ : E))‖ ^ 2) ^ (-(finrank ℝ E : ℝ) / 2) := by
    filter_upwards [isOpen_ball.mem_nhds hz] with p hp
    rw [hGk p hp ξ, kernel_eq]; rfl
  have hne : z ≠ c + R • (ξ : E) := fun h => by
    have := hfar z hz ξ
    rw [← h, sub_self, norm_zero] at this; linarith
  have h2 : ContDiffAt ℝ 2 (fun z : E => (R ^ 2 - ‖z - c‖ ^ 2) *
      (‖z - (c + R • (ξ : E))‖ ^ 2) ^ (-(finrank ℝ E : ℝ) / 2)) z := by
    have cn : ∀ b : E, ContDiff ℝ 2 fun y : E => ‖y - b‖ ^ 2 := fun b =>
      (contDiff_id.sub contDiff_const).norm_sq ℝ
    exact (contDiffAt_const.sub (cn c).contDiffAt).mul ((cn _).contDiffAt.rpow_const_of_ne
      (pow_pos (norm_pos_iff.2 (sub_ne_zero.2 hne)) 2).ne')
  have h3 : (Δ (fun p : E => G (p, ξ))) z = 0 := by
    rw [(laplacian_congr_nhds h1).self_of_nhds, laplacian_smul _ h2,
      laplacian_kernel (by simp [norm_smul, abs_of_pos hR]) hne, smul_zero]
  simp only [h3, mul_zero]

lemma surf_pos' [Nontrivial E] : 0 < (surf E).real univ :=
  ENNReal.toReal_pos (fun h => Measure.toSphere_ne_zero (μ := (volume : Measure E))
    (Measure.measure_univ_eq_zero.1 h)) (measure_ne_top _ _)

/-- The Poisson kernel has mean one: its mean is a radial harmonic function of `z`, so it is
constant by the maximum principle. -/
theorem avg_kernel (hd : 2 ≤ finrank ℝ E) (hR : 0 < R) {z : E} (hz : z ∈ ball c R) :
    avg (fun ξ => kernel c R z (c + R • ξ)) = 1 := by
  have : Nontrivial E := Module.nontrivial_of_finrank_pos (R := ℝ) (by omega)
  set m : E → ℝ := fun z => avg fun ξ => kernel c R z (c + R • ξ) with hm
  have hharm : HarmonicOnNhd m (ball c R) := by
    have := harmonicOnNhd_avg (g := fun _ => 1) hR (continuousOn_const (s := sphere c R))
    simpa using this
  -- the value at the centre
  have hc1 : m c = 1 := by
    have h1 : ∀ ξ : sphere (0 : E) 1, kernel c R c (c + R • (ξ : E)) = 1 := fun ξ => by
      have h2 : ‖c - (c + R • (ξ : E))‖ = R := by
        rw [sub_add_cancel_left, norm_neg, norm_smul]; simp [abs_of_pos hR]
      rw [kernel, h2, sub_self, norm_zero, zero_pow two_ne_zero, sub_zero, ← pow_add,
        Nat.sub_add_cancel hd, div_self (pow_pos hR _).ne']
    simp only [hm, avg, h1, integral_const, smul_eq_mul, mul_one]
    exact inv_mul_cancel₀ surf_pos'.ne'
  -- rotation invariance
  have hrot : ∀ x y : E, ‖x‖ = ‖y‖ → m (c + x) = m (c + y) := fun x y hxy => by
    set T : E ≃ₗᵢ[ℝ] E := (Submodule.span ℝ {x - y})ᗮ.reflection
    have hT : T x = y := Submodule.reflection_sub hxy
    simp only [hm, avg]
    congr 1
    rw [← integral_rotate T fun ξ => kernel c R (c + y) (c + R • ξ)]
    refine integral_congr_ae (ae_of_all _ fun ξ => ?_)
    have h1 : c + y - (c + R • T ξ) = T (x - R • (ξ : E)) := by
      rw [map_sub, map_smul, hT]; abel
    simp only [kernel, h1, LinearIsometryEquiv.norm_map, add_sub_cancel_left, add_sub_add_left_eq_sub,
      hxy]
  rcases eq_or_ne z c with rfl | hne
  · exact hc1
  set ρ := ‖z - c‖ with hρ
  have hρ0 : 0 < ρ := norm_pos_iff.2 (sub_ne_zero.2 hne)
  have hρR : ρ < R := by rwa [mem_ball, dist_eq_norm] at hz
  have hcl : closure (ball c ρ) = closedBall c ρ := closure_ball c hρ0.ne'
  have hsub : closedBall c ρ ⊆ ball c R := closedBall_subset_ball hρR
  have := dirichlet_unique (f := 0) (u := m) (v := fun _ => m z) (by omega) isOpen_ball
    (isBounded_ball (x := c) (r := ρ))
    (hcl ▸ fun x hx => (hharm x (hsub hx)).1.continuousAt.continuousWithinAt) continuousOn_const
    (fun x hx => (hharm x (hsub (ball_subset_closedBall hx))).1.contDiffWithinAt) contDiffOn_const
    (fun x hx => (hharm x (hsub (ball_subset_closedBall hx))).2.self_of_nhds)
    (fun x _ => (harmonicAt_const (x := x) (m z)).2.self_of_nhds) (fun x hx => by
      rw [frontier_ball c hρ0.ne', mem_sphere, dist_eq_norm] at hx
      have := hrot (x - c) (z - c) hx
      rwa [add_sub_cancel, add_sub_cancel] at this) c (subset_closure (mem_ball_self hρ0))
  exact (this.symm.trans hc1 : m z = 1)

lemma kernel_nonneg (hR : 0 < R) {z : E} (hz : z ∈ ball c R) (b : E) : 0 ≤ kernel c R z b := by
  rw [mem_ball, dist_eq_norm] at hz
  have : 0 ≤ R ^ 2 - ‖z - c‖ ^ 2 := sub_nonneg.2 (pow_le_pow_left₀ (norm_nonneg _) hz.le 2)
  unfold kernel
  positivity

lemma continuous_kernel (hR : 0 < R) {z : E} (hz : z ∈ ball c R) :
    Continuous fun ξ : sphere (0 : E) 1 => kernel c R z (c + R • (ξ : E)) := by
  rw [mem_ball, dist_eq_norm] at hz
  unfold kernel
  refine Continuous.div (by fun_prop)
    ((by fun_prop : Continuous fun ξ : sphere (0 : E) 1 => ‖z - (c + R • (ξ : E))‖).pow _) fun ξ => ?_
  have := dist_le_norm_sub (c := c) hR z ξ
  exact pow_ne_zero _ (by linarith : 0 < ‖z - (c + R • (ξ : E))‖).ne'

/-- The Poisson integral takes the boundary values `g` continuously. -/
theorem continuousOn_poissonIntegral (hd : 2 ≤ finrank ℝ E) (hR : 0 < R)
    (hg : ContinuousOn g (sphere c R)) :
    ContinuousOn (poissonIntegral c R g) (closedBall c R) := by
  have : Nontrivial E := Module.nontrivial_of_finrank_pos (R := ℝ) (by omega)
  have hharm := harmonicOnNhd_avg hR hg
  intro z₀ hz₀
  rcases (mem_closedBall.1 hz₀).lt_or_eq with h | h
  · refine ((hharm z₀ h).1.continuousAt.congr ?_).continuousWithinAt
    filter_upwards [isOpen_ball.mem_nhds (mem_ball.2 h)] with z hz using (ite_eq_left hz).symm
  have hz₀s : z₀ ∈ sphere c R := h
  have hz₀b : z₀ ∉ ball c R := fun hb => absurd (mem_ball.1 hb) (by rw [h]; exact lt_irrefl _)
  obtain ⟨M, hM⟩ := (isCompact_sphere c R).exists_bound_of_continuousOn hg
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM z₀ hz₀s)
  rw [Metric.continuousWithinAt_iff]
  intro ε hε
  obtain ⟨δ, hδ, hgδ⟩ := Metric.continuousWithinAt_iff.1 (hg z₀ hz₀s) (ε / 2) (half_pos hε)
  set N : E → ℝ := fun w => R ^ (finrank ℝ E - 2) * (R ^ 2 - ‖w - c‖ ^ 2) / (δ / 2) ^ finrank ℝ E
    with hN
  have hnum : Tendsto (fun w : E => 2 * M * N w) (𝓝 z₀) (𝓝 0) := by
    have h1 : Continuous fun w : E => 2 * M * N w := by simp only [hN]; fun_prop
    have h2 := h1.tendsto z₀
    rwa [show 2 * M * N z₀ = 0 by
      simp only [hN]; rw [← dist_eq_norm, h, sub_self, mul_zero, zero_div, mul_zero]] at h2
  obtain ⟨η, hη, hηn⟩ := Metric.eventually_nhds_iff.1 (hnum.eventually (gt_mem_nhds (half_pos hε)))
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
  rw [show poissonIntegral c R g w = avg fun ξ => kernel c R w (c + R • ξ) * g (c + R • ξ) from
    ite_eq_left hwb']
  set P : sphere (0 : E) 1 → ℝ := fun ξ => kernel c R w (c + R • (ξ : E)) with hP
  have hPc : Continuous P := continuous_kernel hR hwb'
  have hgc := continuous_boundary hR hg
  set σ := (surf E).real univ with hσ
  have hσ0 : 0 < σ := surf_pos'
  have hone : σ⁻¹ * ∫ ξ, P ξ ∂(surf E) = 1 := avg_kernel hd hR hwb'
  have hBlt : 2 * M * N w < ε / 2 := hηn hw2
  have hnum0 : 0 ≤ R ^ 2 - ‖w - c‖ ^ 2 := by
    rw [← dist_eq_norm]; exact sub_nonneg.2 (pow_le_pow_left₀ dist_nonneg hwb.le 2)
  have hN0 : 0 ≤ N w := by simp only [hN]; positivity
  have hpt : ∀ ξ : sphere (0 : E) 1, ‖P ξ * (g (c + R • (ξ : E)) - g z₀)‖ ≤
      ε / 2 * P ξ + 2 * M * N w := fun ξ => by
    have hp : 0 ≤ P ξ := kernel_nonneg hR hwb' _
    have hb : c + R • (ξ : E) ∈ sphere c R := by simp [norm_smul, abs_of_pos hR]
    rw [norm_mul, Real.norm_of_nonneg hp]
    have hB0 : 0 ≤ 2 * M * N w := by positivity
    by_cases hzδ : dist (c + R • (ξ : E)) z₀ < δ
    · have := (hgδ hb hzδ).le
      rw [dist_eq_norm] at this
      nlinarith
    · have h1 : ‖g (c + R • (ξ : E)) - g z₀‖ ≤ 2 * M := (norm_sub_le _ _).trans
        (by linarith [hM _ hb, hM z₀ hz₀s])
      have h2 : δ / 2 ≤ ‖w - (c + R • (ξ : E))‖ := by
        rw [← dist_eq_norm, dist_comm]
        have := dist_triangle (c + R • (ξ : E)) w z₀
        push Not at hzδ
        linarith
      have h3 : P ξ ≤ N w := by
        simp only [hP, hN, kernel]
        gcongr
      calc _ ≤ N w * (2 * M) := by gcongr
        _ ≤ _ := by nlinarith
  have i1 : Integrable (fun ξ => P ξ * g (c + R • (ξ : E))) (surf E) :=
    integrable_sphere (hPc.mul hgc)
  have i2 : Integrable (fun ξ => P ξ * g z₀) (surf E) :=
    integrable_sphere (hPc.mul continuous_const)
  have h1 : (avg fun ξ => kernel c R w (c + R • ξ) * g (c + R • ξ)) - g z₀ =
      σ⁻¹ * ∫ ξ, P ξ * (g (c + R • (ξ : E)) - g z₀) ∂(surf E) := by
    simp only [mul_sub]
    rw [integral_sub i1 i2, integral_mul_const, mul_sub, ← mul_assoc, hone, one_mul]
    rfl
  rw [dist_eq_norm, h1, norm_mul, Real.norm_of_nonneg (by positivity)]
  calc _ ≤ σ⁻¹ * ∫ ξ, (ε / 2 * P ξ + 2 * M * N w) ∂(surf E) := by
        refine mul_le_mul_of_nonneg_left (norm_integral_le_of_norm_le ?_ (ae_of_all _ hpt))
          (by positivity)
        exact integrable_sphere ((continuous_const.mul hPc).add continuous_const)
    _ = ε / 2 * (σ⁻¹ * ∫ ξ, P ξ ∂(surf E)) + σ⁻¹ * σ * (2 * M * N w) := by
        have i3 : Integrable (fun ξ => ε / 2 * P ξ) (surf E) :=
          integrable_sphere (continuous_const.mul hPc)
        rw [integral_add i3 (integrable_const _), integral_const_mul, integral_const, smul_eq_mul]
        ring
    _ < ε := by rw [hone, inv_mul_cancel₀ hσ0.ne']; linarith

/-- Entry 131, **the Dirichlet problem on a ball**: in a Euclidean space of dimension `d ≥ 2`, for
`g` continuous on the sphere of centre `c` and radius `R > 0`, the Poisson integral of `g` is
continuous on the closed ball, harmonic in the open ball and equal to `g` on the sphere; and it is
the only function with these properties on the closed ball. -/
theorem dirichlet_ball (hd : 2 ≤ finrank ℝ E) (hR : 0 < R) (hg : ContinuousOn g (sphere c R)) :
    (ContinuousOn (poissonIntegral c R g) (closedBall c R) ∧
      HarmonicOnNhd (poissonIntegral c R g) (ball c R) ∧
      ∀ z ∈ sphere c R, poissonIntegral c R g z = g z) ∧
    ∀ v : E → ℝ, ContinuousOn v (closedBall c R) → HarmonicOnNhd v (ball c R) →
      (∀ z ∈ sphere c R, v z = g z) → ∀ z ∈ closedBall c R, v z = poissonIntegral c R g z := by
  have h1 := continuousOn_poissonIntegral hd hR hg
  have h2 : HarmonicOnNhd (poissonIntegral c R g) (ball c R) := fun z hz => by
    refine (harmonicAt_congr_nhds ?_).2 (harmonicOnNhd_avg hR hg z hz)
    filter_upwards [isOpen_ball.mem_nhds hz] with w hw using ite_eq_left hw
  have h3 : ∀ z ∈ sphere c R, poissonIntegral c R g z = g z := fun z hz =>
    ite_eq_right fun hb => absurd (mem_ball.1 hb) (by rw [mem_sphere.1 hz]; exact lt_irrefl _)
  refine ⟨⟨h1, h2, h3⟩, fun v hv hvh hvg z hz => ?_⟩
  have hcl : closure (ball c R) = closedBall c R := closure_ball c hR.ne'
  refine dirichlet_unique (f := 0) (by omega) isOpen_ball isBounded_ball (hcl ▸ hv) (hcl ▸ h1)
    hvh.contDiffOn h2.contDiffOn (fun x hx => (hvh x hx).2.self_of_nhds)
    (fun x hx => (h2 x hx).2.self_of_nhds) (fun x hx => ?_) z (hcl ▸ hz)
  rw [frontier_ball c hR.ne'] at hx
  rw [hvg x hx, h3 x hx]

end Undergrad.BallDirichlet
