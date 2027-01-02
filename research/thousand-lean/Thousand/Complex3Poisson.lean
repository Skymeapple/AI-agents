import Mathlib.Analysis.Fourier.AddCircle
import Mathlib.MeasureTheory.Covering.DensityTheorem
import Mathlib.MeasureTheory.Function.ContinuousMapDense
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic

/-!
# Poisson integrals on the circle

The Poisson integral of an integrable function on the circle converges radially almost everywhere, and in the mean.
-/

set_option autoImplicit false

open MeasureTheory Set Filter Topology
open AddCircle (haarAddCircle)
open scoped ENNReal Real

namespace Thousand.PoissonCircle

/-- The circle `ℝ / 2πℤ`. -/
abbrev Tor := AddCircle (2 * π)

instance : Fact ((0 : ℝ) < 2 * π) := ⟨Real.two_pi_pos⟩

/-- The point `e^{ix}`. -/
noncomputable def e (x : Tor) : ℂ := AddCircle.toCircle x

theorem norm_e (x : Tor) : ‖e x‖ = 1 := Circle.norm_coe _

theorem continuous_e : Continuous e := continuous_subtype_val.comp AddCircle.continuous_toCircle

theorem e_coe (θ : ℝ) : e (θ : Tor) = Complex.exp (θ * Complex.I) := by
  rw [e, AddCircle.toCircle_apply_mk, Circle.coe_exp]
  have : (π : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  congr 2; push_cast; field_simp

theorem fourier_eq (n : ℤ) (x : Tor) : AddCircle.fourier n x = e x ^ n := by
  rw [AddCircle.fourier_apply, AddCircle.toCircle_zsmul, Circle.coe_zpow, e]

/-- The Poisson kernel `(1 - r²) / |1 - r e^{ix}|²`. -/
noncomputable def ker (r : ℝ) (x : Tor) : ℝ := (1 - r ^ 2) / ‖1 - r * e x‖ ^ 2

theorem ker_neg (r : ℝ) (x : Tor) : ker r (-x) = ker r x := by
  have h1 : e (-x) = starRingEnd ℂ (e x) := by
    rw [e, e, AddCircle.toCircle_neg, Circle.coe_inv_eq_conj]
  have h2 : 1 - (r : ℂ) * e (-x) = starRingEnd ℂ (1 - r * e x) := by
    rw [h1, map_sub, map_mul, map_one, Complex.conj_ofReal]
  rw [ker, ker, h2, RCLike.norm_conj]

theorem norm_ne {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (x : Tor) : 0 < ‖1 - r * e x‖ := by
  have h2 : ‖(r : ℂ) * e x‖ = r := by rw [norm_mul, norm_e, mul_one, Complex.norm_real, Real.norm_of_nonneg h0]
  have h3 := norm_sub_norm_le (1 : ℂ) (r * e x)
  rw [norm_one, h2] at h3
  linarith

theorem ker_nonneg {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (x : Tor) : 0 ≤ ker r x :=
  div_nonneg (by nlinarith) (by positivity)

theorem continuous_ker {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) : Continuous (ker r) := by
  have := continuous_e
  have h2 : Continuous fun x => ‖1 - (r : ℂ) * e x‖ := (continuous_const.sub (continuous_const.mul this)).norm
  exact continuous_const.div (h2.pow 2) fun x => pow_ne_zero 2 (norm_ne h0 h1 x).ne'

theorem continuous_kerx {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (x : Tor) : Continuous fun t => ker r (x - t) :=
  (continuous_ker h0 h1).comp (continuous_const.sub continuous_id)

theorem continuous_kerc {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (x : Tor) : Continuous fun t => (ker r (x - t) : ℂ) :=
  Complex.continuous_ofReal.comp (continuous_kerx h0 h1 x)

theorem continuous_kerx' {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (t : Tor) : Continuous fun x => ker r (x - t) :=
  (continuous_ker h0 h1).comp (continuous_id.sub continuous_const)

theorem measurable_kerx {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (x : Tor) : Measurable fun t => ENNReal.ofReal (ker r (x - t)) :=
  (continuous_kerx h0 h1 x).measurable.ennreal_ofReal

set_option maxHeartbeats 1000000 in
/-- The Fourier series of the Poisson kernel. -/
theorem hasSum_ker {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (x : Tor) :
    HasSum (fun n : ℤ => ((r ^ n.natAbs : ℝ) : ℂ) * AddCircle.fourier n x) (ker r x : ℂ) := by
  set w := e x with hw
  have hw1 : ‖w‖ = 1 := norm_e x
  have hw0 : w ≠ 0 := norm_pos_iff.1 (by rw [hw1]; exact one_pos)
  have hrw : ‖(r : ℂ) * w‖ < 1 := by rw [norm_mul, hw1, mul_one, Complex.norm_real, Real.norm_of_nonneg h0]; exact h1
  have hrw' : ‖(r : ℂ) * w⁻¹‖ < 1 := by
    rw [norm_mul, norm_inv, hw1, inv_one, mul_one, Complex.norm_real, Real.norm_of_nonneg h0]; exact h1
  have s1 : HasSum (fun n : ℕ => ((r ^ (n : ℤ).natAbs : ℝ) : ℂ) * AddCircle.fourier (n : ℤ) x) (1 - r * w)⁻¹ := by
    refine (hasSum_geometric_of_norm_lt_one hrw).congr_fun fun n => ?_
    rw [fourier_eq, Int.natAbs_natCast, zpow_natCast, mul_pow]; push_cast; rfl
  have s2 : HasSum (fun n : ℕ => ((r ^ (-((n : ℤ) + 1)).natAbs : ℝ) : ℂ) * AddCircle.fourier (-((n : ℤ) + 1)) x)
      (r * w⁻¹ * (1 - r * w⁻¹)⁻¹) := by
    refine ((hasSum_geometric_of_norm_lt_one hrw').mul_left (r * w⁻¹)).congr_fun fun n => ?_
    rw [fourier_eq, show (-((n : ℤ) + 1)).natAbs = n + 1 by omega, zpow_neg, ← hw,
      show ((n : ℤ) + 1) = ((n + 1 : ℕ) : ℤ) by push_cast; rfl, zpow_natCast, ← inv_pow, pow_succ, pow_succ, mul_pow]
    push_cast; ring
  have h3 := HasSum.of_nat_of_neg_add_one (f := fun n : ℤ => ((r ^ n.natAbs : ℝ) : ℂ) * AddCircle.fourier n x) s1 s2
  convert h3 using 1
  have hc : w⁻¹ = starRingEnd ℂ w := by
    rw [Complex.inv_def, Complex.normSq_eq_norm_sq, hw1]; simp
  have a1 : (1 : ℂ) - r * w ≠ 0 := sub_ne_zero.2 fun h => by rw [← h, norm_one] at hrw; exact lt_irrefl _ hrw
  have a2 : (1 : ℂ) - r * w⁻¹ ≠ 0 := sub_ne_zero.2 fun h => by rw [← h, norm_one] at hrw'; exact lt_irrefl _ hrw'
  have h4 : ((‖1 - r * w‖ ^ 2 : ℝ) : ℂ) = (1 - r * w) * (1 - r * w⁻¹) := by
    rw [hc]; push_cast
    rw [← Complex.mul_conj']; simp
  rw [ker, Complex.ofReal_div, h4]
  have hv : w * w⁻¹ = 1 := mul_inv_cancel₀ hw0
  generalize w⁻¹ = v at a2 hv ⊢
  rw [inv_eq_one_div, inv_eq_one_div, ← mul_div_assoc, mul_one, div_add_div _ _ a1 a2]
  congr 1
  push_cast
  linear_combination (r : ℂ) ^ 2 * hv

theorem summable_pow {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) : Summable fun n : ℤ => r ^ n.natAbs := by
  refine Summable.of_nat_of_neg_add_one (by simpa using summable_geometric_of_lt_one h0 h1) ?_
  have := (summable_geometric_of_lt_one h0 h1).mul_left r
  refine this.congr fun n => ?_
  rw [show (-((n : ℤ) + 1)).natAbs = n + 1 by omega, pow_succ]; ring

/-- The Poisson integral. -/
noncomputable def PI (r : ℝ) (g : Tor → ℂ) (x : Tor) : ℂ := ∫ t, (ker r (x - t) : ℂ) * g t ∂haarAddCircle

/-- The Poisson integral in terms of the Fourier coefficients. -/
theorem hasSum_PI {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) {g : Tor → ℂ} (hg : Integrable g haarAddCircle) (x : Tor) :
    HasSum (fun n : ℤ => (r ^ n.natAbs : ℝ) * (AddCircle.fourier n x * ∫ t, AddCircle.fourier (-n) t * g t ∂haarAddCircle))
      (PI r g x) := by
  have hF (n : ℤ) : Integrable (fun t => ((r ^ n.natAbs : ℝ) : ℂ) * (AddCircle.fourier n (x - t) * g t)) haarAddCircle :=
    ((hg.bdd_mul (c := 1) (by fun_prop) (.of_forall fun t => by rw [AddCircle.fourier_apply, Circle.norm_coe]))).const_mul _
  have hn (n : ℤ) (t : Tor) : ‖((r ^ n.natAbs : ℝ) : ℂ) * (AddCircle.fourier n (x - t) * g t)‖ = r ^ n.natAbs * ‖g t‖ := by
    rw [norm_mul, norm_mul, AddCircle.fourier_apply, Circle.norm_coe, one_mul, Complex.norm_real,
      Real.norm_of_nonneg (by positivity)]
  have h := hasSum_integral_of_summable_integral_norm hF (by
    simp only [hn, integral_const_mul]
    exact (summable_pow h0 h1).mul_right _)
  have e1 (t : Tor) : ∑' n : ℤ, ((r ^ n.natAbs : ℝ) : ℂ) * (AddCircle.fourier n (x - t) * g t) = ker r (x - t) * g t := by
    rw [← (hasSum_ker h0 h1 (x - t)).tsum_eq, ← tsum_mul_right]
    exact tsum_congr fun n => by ring
  simp only [e1] at h
  refine h.congr_fun fun n => ?_
  rw [integral_const_mul, ← integral_const_mul (AddCircle.fourier n x)]
  congr 2; ext t
  rw [sub_eq_add_neg, fourier_eq, fourier_eq, fourier_eq, ← mul_assoc]
  congr 1
  rw [e, e, e, AddCircle.toCircle_add, AddCircle.toCircle_neg, Circle.coe_mul, Circle.coe_inv, mul_zpow, inv_zpow', zpow_neg]

theorem integral_ker {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (x : Tor) : ∫ t, ker r (x - t) ∂haarAddCircle = 1 := by
  have h := hasSum_PI h0 h1 (g := fun _ => (1 : ℂ)) (integrable_const 1) x
  have h2 := h.unique (hasSum_single 0 fun n hn => by
    have h3 : ∫ t : Tor, AddCircle.fourier (-n) t * 1 ∂haarAddCircle = 0 := by
      simp only [mul_one]
      exact integral_eq_zero_of_add_right_eq_neg (μ := haarAddCircle)
        (AddCircle.fourier_add_half_inv_index (neg_ne_zero.2 hn) Real.two_pi_pos)
    rw [h3, mul_zero, mul_zero])
  have h4 : PI r (fun _ => 1) x = ((∫ t, ker r (x - t) ∂haarAddCircle : ℝ) : ℂ) := by
    rw [PI, ← integral_complex_ofReal]; simp
  rw [h4] at h2
  simpa using h2

theorem lintegral_ker {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (x : Tor) :
    ∫⁻ t, ENNReal.ofReal (ker r (x - t)) ∂haarAddCircle = 1 := by
  have hc : Continuous fun t => ker r (x - t) := (continuous_ker h0 h1).comp (by fun_prop)
  rw [← ofReal_integral_eq_lintegral_ofReal (hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
    (.of_forall fun t => ker_nonneg h0 h1 _), integral_ker h0 h1, ENNReal.ofReal_one]

/-! ### The estimate of the kernel -/

theorem ker_le {r : ℝ} (h0 : 1 / 2 ≤ r) (h1 : r < 1) (x : Tor) :
    ker r x ≤ 10 * ((1 - r) / ((1 - r) ^ 2 + ‖x‖ ^ 2)) := by
  obtain ⟨θ, hθ, hθx⟩ : ∃ θ : ℝ, |θ| ≤ π ∧ (θ : Tor) = x := by
    obtain ⟨θ, hθ, h⟩ := (AddCircle.coe_image_Ioc_eq (2 * π) (-π)).symm.subset (mem_univ x)
    refine ⟨θ, abs_le.2 ⟨hθ.1.le, by linarith [hθ.2]⟩, h⟩
  have hnx : ‖x‖ = |θ| := by
    rw [← hθx, AddCircle.norm_coe_eq_abs_iff _ Real.two_pi_pos.ne', abs_of_pos Real.two_pi_pos]; linarith
  have h2 : ‖1 - r * e x‖ ^ 2 = (1 - r) ^ 2 + 2 * r * (1 - Real.cos θ) := by
    rw [← hθx, e_coe, ← Complex.normSq_eq_norm_sq, Complex.exp_ofReal_mul_I]
    rw [Complex.normSq_apply]
    simp only [Complex.sub_re, Complex.sub_im, Complex.one_re, Complex.one_im, Complex.mul_re, Complex.mul_im,
      Complex.add_re, Complex.add_im, Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im,
      ← Complex.ofReal_cos, ← Complex.ofReal_sin]
    have := Real.sin_sq_add_cos_sq θ
    linear_combination r ^ 2 * this
  have h3 : 2 / π ^ 2 * θ ^ 2 ≤ 1 - Real.cos θ := by linarith [Real.cos_le_one_sub_mul_cos_sq hθ]
  have h4 : 1 / 5 ≤ 2 / π ^ 2 := by
    have hpi := Real.pi_lt_d2
    have hpi0 := Real.pi_pos
    rw [div_le_div_iff₀ (by norm_num) (by positivity)]; nlinarith
  have h5 : 1 / 5 * ((1 - r) ^ 2 + ‖x‖ ^ 2) ≤ ‖1 - r * e x‖ ^ 2 := by
    rw [h2, hnx, sq_abs]
    have h6 : 1 / 5 * θ ^ 2 ≤ 1 - Real.cos θ := (mul_le_mul_of_nonneg_right h4 (sq_nonneg θ)).trans h3
    have h7 : 0 ≤ 1 - Real.cos θ := by linarith [Real.cos_le_one θ]
    nlinarith [sq_nonneg (1 - r)]
  have h6 : 0 < (1 - r) ^ 2 + ‖x‖ ^ 2 := by
    have : 0 < 1 - r := by linarith
    positivity
  calc ker r x ≤ (1 - r ^ 2) / (1 / 5 * ((1 - r) ^ 2 + ‖x‖ ^ 2)) := by
        rw [ker]; gcongr; nlinarith
    _ ≤ (2 * (1 - r)) / (1 / 5 * ((1 - r) ^ 2 + ‖x‖ ^ 2)) := by gcongr; nlinarith
    _ = _ := by field_simp; ring

/-- A kernel of the size `δ / (δ² + |x - t|²)` is small on functions with small means near `x`. -/
theorem lintegral_kernel_le {u : Tor → ℝ≥0∞} (hu : AEMeasurable u haarAddCircle) {x : Tor} {ε η M δ : ℝ} (hε : 0 ≤ ε)
    (hη : 0 < η) (hM : 0 ≤ M) (hδ : 0 < δ)
    (h1 : ∀ s, 0 < s → s ≤ η → ∫⁻ t in Metric.closedBall x s, u t ∂haarAddCircle ≤ ENNReal.ofReal (ε * s))
    (h2 : ∫⁻ t, u t ∂haarAddCircle ≤ ENNReal.ofReal M) :
    ∫⁻ t, ENNReal.ofReal (δ / (δ ^ 2 + ‖x - t‖ ^ 2)) * u t ∂haarAddCircle ≤
      ENNReal.ofReal (8 * ε) + ENNReal.ofReal (δ / η ^ 2 * M) := by
  set s : ℕ → ℝ := fun k => min (2 ^ k * δ) η with hs
  set c : ℕ → ℝ := fun k => 4 / (4 ^ k * δ) with hc
  have hs0 (k : ℕ) : 0 < s k := lt_min (by positivity) hη
  have hpt (t : Tor) : ENNReal.ofReal (δ / (δ ^ 2 + ‖x - t‖ ^ 2)) * u t ≤
      (∑' k, ENNReal.ofReal (c k) * (Metric.closedBall x (s k)).indicator u t) + ENNReal.ofReal (δ / η ^ 2) * u t := by
    set d := ‖x - t‖ with hd
    have hd0 : 0 ≤ d := norm_nonneg _
    by_cases hdη : d ≤ η
    · refine le_add_right ?_
      have hex : ∃ k : ℕ, d ≤ 2 ^ k * δ := by
        obtain ⟨k, hk⟩ := pow_unbounded_of_one_lt (d / δ) one_lt_two
        exact ⟨k, by rw [div_lt_iff₀ hδ] at hk; exact hk.le⟩
      classical
      set k := Nat.find hex with hk
      have hk1 : d ≤ 2 ^ k * δ := Nat.find_spec hex
      have hmem : t ∈ Metric.closedBall x (s k) := by
        rw [Metric.mem_closedBall, dist_comm, dist_eq_norm]; exact le_min hk1 hdη
      refine le_trans ?_ (ENNReal.le_tsum k)
      rw [indicator_of_mem hmem]
      gcongr
      rcases Nat.eq_zero_or_pos k with h0 | h0
      · rw [hc]; simp only [h0, pow_zero, one_mul]
        rw [div_le_div_iff₀ (by positivity) hδ]; nlinarith [sq_nonneg d]
      · obtain ⟨m, hm⟩ : ∃ m, k = m + 1 := ⟨k - 1, by omega⟩
        have h3 : 2 ^ m * δ < d := not_le.1 (Nat.find_min hex (show m < k by omega))
        have h4 : (4 : ℝ) ^ m * δ ^ 2 ≤ d ^ 2 := by
          calc (4 : ℝ) ^ m * δ ^ 2 = (2 ^ m * δ) ^ 2 := by rw [mul_pow, ← pow_mul, mul_comm m, pow_mul]; norm_num
            _ ≤ d ^ 2 := by gcongr
        rw [hc]; simp only [hm]
        have h5 : (0 : ℝ) < 4 ^ m := by positivity
        rw [div_le_div_iff₀ (by positivity) (by positivity), pow_succ]
        nlinarith [sq_nonneg δ]
    · refine le_add_left ?_
      gcongr
      have : η ≤ d := (not_le.1 hdη).le
      nlinarith [sq_nonneg δ]
  have hind (k : ℕ) : AEMeasurable (fun t => ENNReal.ofReal (c k) * (Metric.closedBall x (s k)).indicator u t) haarAddCircle :=
    (hu.indicator measurableSet_closedBall).const_mul _
  calc _ ≤ ∫⁻ t, ((∑' k, ENNReal.ofReal (c k) * (Metric.closedBall x (s k)).indicator u t) + ENNReal.ofReal (δ / η ^ 2) * u t)
        ∂haarAddCircle := lintegral_mono hpt
    _ = (∑' k, ENNReal.ofReal (c k) * ∫⁻ t in Metric.closedBall x (s k), u t ∂haarAddCircle) +
        ENNReal.ofReal (δ / η ^ 2) * ∫⁻ t, u t ∂haarAddCircle := by
        rw [lintegral_add_right' _ (hu.const_mul _), lintegral_tsum hind, lintegral_const_mul'' _ hu]
        congr 2; ext k
        rw [lintegral_const_mul'' _ (hu.indicator measurableSet_closedBall), lintegral_indicator measurableSet_closedBall]
    _ ≤ (∑' k : ℕ, ENNReal.ofReal (4 * ε * (1 / 2) ^ k)) + ENNReal.ofReal (δ / η ^ 2) * ENNReal.ofReal M := by
        gcongr with k
        refine (mul_le_mul_right (h1 _ (hs0 k) (min_le_right _ _)) _).trans ?_
        rw [← ENNReal.ofReal_mul (by positivity)]
        refine ENNReal.ofReal_le_ofReal ?_
        calc c k * (ε * s k) ≤ c k * (ε * (2 ^ k * δ)) := by gcongr; exact min_le_left _ _
          _ = 4 * ε * (1 / 2) ^ k := by
              simp only [hc]
              rw [show (4 : ℝ) ^ k = 2 ^ k * 2 ^ k by rw [← mul_pow]; norm_num, one_div, inv_pow]; field_simp
    _ = _ := by
        rw [← ENNReal.ofReal_mul (by positivity), ← ENNReal.ofReal_tsum_of_nonneg (fun k => by positivity)
          (summable_geometric_two.mul_left _), tsum_mul_left, tsum_geometric_two]
        congr 2; ring

theorem haar_le_volume : (haarAddCircle : Measure Tor) ≤ volume := by
  rw [AddCircle.volume_eq_smul_haarAddCircle]
  refine Measure.le_iff.2 fun s _ => ?_
  rw [Measure.smul_apply, smul_eq_mul]
  refine le_mul_of_one_le_left' ?_
  rw [ENNReal.one_le_ofReal]; linarith [Real.two_le_pi]

theorem ae_haar {p : Tor → Prop} (h : ∀ᵐ x ∂(volume : Measure Tor), p x) : ∀ᵐ x ∂(haarAddCircle : Measure Tor), p x :=
  (haar_le_volume.absolutelyContinuous).ae_le h

theorem integrable_volume {g : Tor → ℂ} (hg : Integrable g haarAddCircle) : Integrable g volume := by
  rw [AddCircle.volume_eq_smul_haarAddCircle]; exact hg.smul_measure ENNReal.ofReal_ne_top

/-- **Radial limits of Poisson integrals**: the Poisson integral of an integrable function converges to the function at
almost all points. -/
theorem tendsto_PI {g : Tor → ℂ} (hg : Integrable g haarAddCircle) :
    ∀ᵐ x ∂(haarAddCircle : Measure Tor), Tendsto (fun r => PI r g x) (𝓝[<] 1) (𝓝 (g x)) := by
  have hv := integrable_volume hg
  refine ae_haar ?_
  filter_upwards [IsUnifLocDoublingMeasure.ae_tendsto_average_norm_sub (μ := (volume : Measure Tor))
    hv.locallyIntegrable 1] with x hx
  have hx' := hx (l := 𝓝[>] (0 : ℝ)) (fun _ => x) (fun s => s) tendsto_id (by
    filter_upwards [self_mem_nhdsWithin] with s hs
    rw [one_mul]; exact Metric.mem_closedBall_self (le_of_lt hs))
  set u : Tor → ℝ≥0∞ := fun t => ‖g t - g x‖ₑ with hu
  have hgi : Integrable (fun t => g t - g x) haarAddCircle := hg.sub (integrable_const _)
  have hum : AEMeasurable u haarAddCircle := hgi.aestronglyMeasurable.enorm
  set M := ∫ t, ‖g t - g x‖ ∂haarAddCircle with hM
  have hM0 : 0 ≤ M := integral_nonneg fun _ => norm_nonneg _
  have huM : ∫⁻ t, u t ∂haarAddCircle ≤ ENNReal.ofReal M := by
    rw [hM, ofReal_integral_norm_eq_lintegral_enorm hgi]
  rw [Metric.tendsto_nhds]
  intro ε hε
  set ε' := ε / 400 with hε'
  have hε'0 : 0 < ε' := by positivity
  obtain ⟨η, hη, hηs⟩ : ∃ η > 0, ∀ s, 0 < s → s ≤ η →
      ∫⁻ t in Metric.closedBall x s, u t ∂haarAddCircle ≤ ENNReal.ofReal (2 * ε' * s) := by
    have h1 := (hx'.eventually (gt_mem_nhds hε'0))
    obtain ⟨η, hη, h2⟩ := mem_nhdsGT_iff_exists_Ioc_subset.1 h1
    refine ⟨η, hη, fun s hs hsη => ?_⟩
    have h3 : ⨍ y in Metric.closedBall x s, ‖g y - g x‖ < ε' := h2 ⟨hs, hsη⟩
    have hbf : volume (Metric.closedBall x s) ≤ ENNReal.ofReal (2 * s) := by
      rw [AddCircle.volume_closedBall]; exact ENNReal.ofReal_le_ofReal (min_le_right _ _)
    have hb0 : volume (Metric.closedBall x s) ≠ 0 := (Metric.measure_closedBall_pos _ _ hs).ne'
    have h4 : ∫ y in Metric.closedBall x s, ‖g y - g x‖ ≤ 2 * ε' * s := by
      rw [setAverage_eq, smul_eq_mul, inv_mul_eq_div] at h3
      have h5 : 0 < volume.real (Metric.closedBall x s) := ENNReal.toReal_pos hb0 (measure_ne_top _ _)
      rw [div_lt_iff₀ h5] at h3
      have h6 : volume.real (Metric.closedBall x s) ≤ 2 * s := ENNReal.toReal_le_of_le_ofReal (by positivity) hbf
      nlinarith
    calc _ ≤ ∫⁻ t in Metric.closedBall x s, u t := lintegral_mono' (Measure.restrict_mono subset_rfl haar_le_volume) le_rfl
      _ = ENNReal.ofReal (∫ y in Metric.closedBall x s, ‖g y - g x‖) :=
          (ofReal_integral_norm_eq_lintegral_enorm (hv.sub (integrable_const _)).integrableOn).symm
      _ ≤ _ := ENNReal.ofReal_le_ofReal h4
  have hr1 : ∀ᶠ r : ℝ in 𝓝[<] 1, 10 * ((1 - r) / η ^ 2 * M) < ε / 2 := by
    have h1 : Tendsto (fun r : ℝ => 10 * ((1 - r) / η ^ 2 * M)) (𝓝[<] 1) (𝓝 (10 * ((1 - 1) / η ^ 2 * M))) :=
      (Continuous.tendsto (by fun_prop) 1).mono_left nhdsWithin_le_nhds
    rw [sub_self, zero_div, zero_mul, mul_zero] at h1
    exact h1.eventually (gt_mem_nhds (by positivity))
  filter_upwards [hr1, Ico_mem_nhdsLT (show (1 / 2 : ℝ) < 1 by norm_num)] with r hr hr2
  have h0 : 0 ≤ r := by linarith [hr2.1]
  have hc : Continuous fun t => ker r (x - t) := (continuous_ker h0 hr2.2).comp (by fun_prop)
  obtain ⟨B, hB⟩ : ∃ B, ∀ t, ‖(ker r (x - t) : ℂ)‖ ≤ B := by
    obtain ⟨B, hB⟩ := isCompact_univ.exists_bound_of_continuousOn
      (f := fun t => (ker r (x - t) : ℂ)) (continuous_kerc h0 hr2.2 x).continuousOn
    exact ⟨B, fun t => hB t (mem_univ t)⟩
  have hi1 : Integrable (fun t => (ker r (x - t) : ℂ) * g t) haarAddCircle :=
    hg.bdd_mul (continuous_kerc h0 hr2.2 x).aestronglyMeasurable (.of_forall hB)
  have hi2 : Integrable (fun t => (ker r (x - t) : ℂ) * g x) haarAddCircle :=
    (integrable_const (g x)).bdd_mul (continuous_kerc h0 hr2.2 x).aestronglyMeasurable (.of_forall hB)
  have e1 : PI r g x - g x = ∫ t, (ker r (x - t) : ℂ) * (g t - g x) ∂haarAddCircle := by
    simp only [mul_sub]
    rw [integral_sub hi1 hi2, integral_mul_const, integral_complex_ofReal, integral_ker h0 hr2.2, Complex.ofReal_one, one_mul,
      PI]
  have h3 : ‖PI r g x - g x‖ₑ ≤ ENNReal.ofReal (10 * (8 * (2 * ε')) + 10 * ((1 - r) / η ^ 2 * M)) := by
    rw [e1]
    calc _ ≤ ∫⁻ t, ‖(ker r (x - t) : ℂ) * (g t - g x)‖ₑ ∂haarAddCircle := enorm_integral_le_lintegral_enorm _
      _ ≤ ∫⁻ t, ENNReal.ofReal 10 * (ENNReal.ofReal ((1 - r) / ((1 - r) ^ 2 + ‖x - t‖ ^ 2)) * u t) ∂haarAddCircle := by
          refine lintegral_mono fun t => ?_
          rw [enorm_mul, ← mul_assoc, ← ENNReal.ofReal_mul (by norm_num), ← ofReal_norm (ker r (x - t) : ℂ), Complex.norm_real,
            Real.norm_of_nonneg (ker_nonneg h0 hr2.2 _)]
          gcongr; exact ker_le hr2.1 hr2.2 _
      _ = ENNReal.ofReal 10 * ∫⁻ t, ENNReal.ofReal ((1 - r) / ((1 - r) ^ 2 + ‖x - t‖ ^ 2)) * u t ∂haarAddCircle :=
          lintegral_const_mul' _ _ ENNReal.ofReal_ne_top
      _ ≤ ENNReal.ofReal 10 * (ENNReal.ofReal (8 * (2 * ε')) + ENNReal.ofReal ((1 - r) / η ^ 2 * M)) := by
          gcongr
          exact lintegral_kernel_le hum (by positivity) hη hM0 (by linarith [hr2.2]) hηs huM
      _ = _ := by
          have : 0 < 1 - r := by linarith [hr2.2]
          rw [← ENNReal.ofReal_add (by positivity) (by positivity), ← ENNReal.ofReal_mul (by norm_num), mul_add]
  rw [dist_eq_norm]
  have h4 : 0 < 1 - r := by linarith [hr2.2]
  rw [← ofReal_norm, ENNReal.ofReal_le_ofReal_iff (by positivity)] at h3
  have h5 : 10 * (8 * (2 * ε')) < ε / 2 := by rw [hε']; linarith
  linarith

/-! ### Convergence in the mean -/

theorem enorm_PI_le {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (g : Tor → ℂ) (x : Tor) :
    ‖PI r g x‖ₑ ≤ ∫⁻ t, ‖g t‖ₑ ∂(haarAddCircle.withDensity fun t => ENNReal.ofReal (ker r (x - t))) := by
  have hc : Continuous fun t => ker r (x - t) := (continuous_ker h0 h1).comp (by fun_prop)
  rw [lintegral_withDensity_eq_lintegral_mul_non_measurable _ (measurable_kerx h0 h1 x) (.of_forall fun _ => ENNReal.ofReal_lt_top)]
  refine (enorm_integral_le_lintegral_enorm _).trans (le_of_eq ?_)
  congr 1; ext t
  rw [Pi.mul_apply, enorm_mul, ← ofReal_norm (ker r (x - t) : ℂ), Complex.norm_real,
    Real.norm_of_nonneg (ker_nonneg h0 h1 _)]

/-- The Poisson integral is continuous. -/
theorem continuous_PI {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) {h : Tor → ℂ} (hh : Integrable h haarAddCircle) : Continuous (PI r h) := by
  obtain ⟨B, hB⟩ := isCompact_univ.exists_bound_of_continuousOn (continuous_ker h0 h1).continuousOn
  refine continuous_of_dominated (bound := fun t => B * ‖h t‖) (fun x => ?_) (fun x => .of_forall fun t => ?_)
    (hh.norm.const_mul B) (.of_forall fun t => ?_)
  · exact (continuous_kerc h0 h1 x).aestronglyMeasurable.mul hh.aestronglyMeasurable
  · rw [norm_mul, Complex.norm_real]; gcongr; exact hB _ (mem_univ _)
  · have : Continuous fun x => ker r (x - t) := (continuous_ker h0 h1).comp (by fun_prop)
    fun_prop

/-- The Poisson integral is a contraction in `L^p`. -/
theorem eLpNorm_PI_le {p : ℝ≥0∞} (hp : 1 ≤ p) (hp' : p ≠ ∞) {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) {g : Tor → ℂ}
    (hgi : Integrable g haarAddCircle) : eLpNorm (PI r g) p haarAddCircle ≤ eLpNorm g p haarAddCircle := by
  have hg := hgi.aestronglyMeasurable
  have hp0 : p ≠ 0 := (one_pos.trans_le hp).ne'
  have hq0 : 0 < p.toReal := ENNReal.toReal_pos hp0 hp'
  have hcc : Continuous fun q : Tor × Tor => ker r (q.1 - q.2) := (continuous_ker h0 h1).comp (by fun_prop)
  have key (x : Tor) : ‖PI r g x‖ₑ ^ p.toReal ≤ ∫⁻ t, ENNReal.ofReal (ker r (x - t)) * ‖g t‖ₑ ^ p.toReal ∂haarAddCircle := by
    have hc : Continuous fun t => ker r (x - t) := (continuous_ker h0 h1).comp (by fun_prop)
    set ρ : Measure Tor := haarAddCircle.withDensity fun t => ENNReal.ofReal (ker r (x - t)) with hρ
    have : IsProbabilityMeasure ρ := ⟨by rw [hρ, withDensity_apply _ MeasurableSet.univ, Measure.restrict_univ, lintegral_ker h0 h1]⟩
    have hgρ : AEStronglyMeasurable g ρ := hg.mono_ac (withDensity_absolutelyContinuous _ _)
    have h2 : eLpNorm g 1 ρ ≤ eLpNorm g p ρ :=
      eLpNorm_le_eLpNorm_of_exponent_le hp
    have h3 : ‖PI r g x‖ₑ ≤ eLpNorm g p ρ := by
      refine (enorm_PI_le h0 h1 g x).trans ?_
      rwa [eLpNorm_one_eq_lintegral_enorm hgρ] at h2
    calc _ ≤ eLpNorm g p ρ ^ p.toReal := by gcongr
      _ = ∫⁻ t, ‖g t‖ₑ ^ p.toReal ∂ρ := by
          rw [eLpNorm_eq_lintegral_rpow_enorm_toReal hp0 hp' hgρ, ← ENNReal.rpow_mul, one_div, inv_mul_cancel₀ hq0.ne', ENNReal.rpow_one]
      _ = _ := by
          rw [hρ, lintegral_withDensity_eq_lintegral_mul_non_measurable _ (measurable_kerx h0 h1 x)
            (.of_forall fun _ => ENNReal.ofReal_lt_top)]
          rfl
  have hm := (continuous_PI h0 h1 hgi).aestronglyMeasurable (μ := haarAddCircle)
  rw [eLpNorm_eq_lintegral_rpow_enorm_toReal hp0 hp' hm, eLpNorm_eq_lintegral_rpow_enorm_toReal hp0 hp' hg]
  refine ENNReal.rpow_le_rpow ?_ (by positivity)
  calc _ ≤ ∫⁻ x, ∫⁻ t, ENNReal.ofReal (ker r (x - t)) * ‖g t‖ₑ ^ p.toReal ∂haarAddCircle ∂haarAddCircle := lintegral_mono key
    _ = ∫⁻ t, ∫⁻ x, ENNReal.ofReal (ker r (x - t)) * ‖g t‖ₑ ^ p.toReal ∂haarAddCircle ∂haarAddCircle := by
        refine lintegral_lintegral_swap ?_
        refine AEMeasurable.mul hcc.measurable.ennreal_ofReal.aemeasurable ?_
        exact ((_root_.MeasureTheory.AEStronglyMeasurable.comp_snd hg).enorm).pow_const _
    _ = _ := by
        refine lintegral_congr fun t => ?_
        have hc : Continuous fun x => ker r (x - t) := (continuous_ker h0 h1).comp (by fun_prop)
        have hs : (fun x => ENNReal.ofReal (ker r (x - t))) = fun x => ENNReal.ofReal (ker r (t - x)) := by
          ext x; rw [← neg_sub, ker_neg]
        rw [lintegral_mul_const _ hc.measurable.ennreal_ofReal, hs, lintegral_ker h0 h1, one_mul]

/-- The Poisson integral of a function in `L^p`, `1 ≤ p < ∞`, converges in `L^p`. -/
theorem tendsto_eLpNorm_PI {p : ℝ≥0∞} (hp : 1 ≤ p) (hp' : p ≠ ∞) {g : Tor → ℂ} (hg : MemLp g p haarAddCircle) :
    Tendsto (fun r => eLpNorm (fun x => PI r g x - g x) p haarAddCircle) (𝓝[<] 1) (𝓝 0) := by
  have hp0 : p ≠ 0 := (one_pos.trans_le hp).ne'
  have hq0 : 0 < p.toReal := ENNReal.toReal_pos hp0 hp'
  rw [ENNReal.tendsto_nhds_zero]
  intro ε hε
  by_cases hεt : ε = ∞
  · simp [hεt]
  obtain ⟨φ, hφ, hφp⟩ := hg.exists_boundedContinuous_eLpNorm_sub_le hp' (ε := ε / 3)
    (ENNReal.div_pos hε.ne' (by norm_num)).ne'
  have hφi : Integrable φ haarAddCircle := hφp.integrable hp
  have hgi : Integrable g haarAddCircle := hg.integrable hp
  -- the continuous function
  have hlim : Tendsto (fun r => eLpNorm (fun x => PI r φ x - φ x) p haarAddCircle) (𝓝[<] 1) (𝓝 0) := by
    have h1 : Tendsto (fun r => ∫⁻ x, ‖PI r φ x - φ x‖ₑ ^ p.toReal ∂haarAddCircle) (𝓝[<] 1)
        (𝓝 (∫⁻ _, 0 ∂(haarAddCircle : Measure Tor))) := by
      refine tendsto_lintegral_filter_of_dominated_convergence (fun _ => (ENNReal.ofReal (2 * ‖φ‖)) ^ p.toReal) ?_ ?_ ?_ ?_
      · filter_upwards [Ico_mem_nhdsLT (show (0 : ℝ) < 1 by norm_num)] with r hr
        have := continuous_PI hr.1 hr.2 hφi
        exact ((this.sub φ.continuous).enorm.measurable).pow_const _
      · filter_upwards [Ico_mem_nhdsLT (show (0 : ℝ) < 1 by norm_num)] with r hr
        refine .of_forall fun x => ?_
        gcongr
        rw [← ofReal_norm]
        refine ENNReal.ofReal_le_ofReal ?_
        have h2 : ‖PI r φ x‖ ≤ ‖φ‖ := by
          have hc : Continuous fun t => ker r (x - t) := (continuous_ker hr.1 hr.2).comp (by fun_prop)
          refine (norm_integral_le_of_norm_le (g := fun t => ker r (x - t) * ‖φ‖) ?_ (.of_forall fun t => ?_)).trans ?_
          · exact (hc.mul continuous_const).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
          · rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (ker_nonneg hr.1 hr.2 _)]
            exact mul_le_mul_of_nonneg_left (φ.norm_coe_le_norm t) (ker_nonneg hr.1 hr.2 _)
          · rw [integral_mul_const, integral_ker hr.1 hr.2, one_mul]
        exact (norm_sub_le _ _).trans (by linarith [φ.norm_coe_le_norm x])
      · rw [lintegral_const]
        exact ENNReal.mul_ne_top (ENNReal.rpow_ne_top_of_nonneg hq0.le ENNReal.ofReal_ne_top) (measure_ne_top _ _)
      · filter_upwards [tendsto_PI hφi] with x hx
        have h3 : Tendsto (fun r => ‖PI r φ x - φ x‖ₑ) (𝓝[<] 1) (𝓝 0) := by
          have := (hx.sub_const (φ x)).enorm
          simpa using this
        have h4 := (ENNReal.continuous_rpow_const (y := p.toReal)).tendsto 0 |>.comp h3
        rwa [ENNReal.zero_rpow_of_pos hq0] at h4
    rw [lintegral_zero] at h1
    have h2 := (ENNReal.continuous_rpow_const (y := 1 / p.toReal)).tendsto 0 |>.comp h1
    rw [ENNReal.zero_rpow_of_pos (by positivity)] at h2
    refine h2.congr' ?_
    filter_upwards [Ico_mem_nhdsLT (show (0 : ℝ) < 1 by norm_num)] with r hr
    have hmm : AEStronglyMeasurable (fun x => PI r φ x - φ x) haarAddCircle := ((continuous_PI hr.1 hr.2 hφi).sub φ.continuous).aestronglyMeasurable
    rw [eLpNorm_eq_lintegral_rpow_enorm_toReal hp0 hp' hmm]; rfl
  filter_upwards [(ENNReal.tendsto_nhds_zero.1 hlim) (ε / 3) (ENNReal.div_pos hε.ne' (by norm_num)),
    Ico_mem_nhdsLT (show (0 : ℝ) < 1 by norm_num)] with r h1 hr
  have e1 : (fun x => PI r g x - g x) = (PI r (g - φ)) + (fun x => PI r φ x - φ x) + (φ - g) := by
    ext x
    have hc : Continuous fun t => ker r (x - t) := (continuous_ker hr.1 hr.2).comp (by fun_prop)
    obtain ⟨B, hB⟩ : ∃ B, ∀ t, ‖(ker r (x - t) : ℂ)‖ ≤ B := by
      obtain ⟨B, hB⟩ := isCompact_univ.exists_bound_of_continuousOn
        (f := fun t => (ker r (x - t) : ℂ)) (continuous_kerc hr.1 hr.2 x).continuousOn
      exact ⟨B, fun t => hB t (mem_univ t)⟩
    have h2 : PI r (g - φ) x = PI r g x - PI r φ x := by
      simp only [PI, Pi.sub_apply, mul_sub]
      exact integral_sub (hgi.bdd_mul (continuous_kerc hr.1 hr.2 x).aestronglyMeasurable (.of_forall hB)) (hφi.bdd_mul (continuous_kerc hr.1 hr.2 x).aestronglyMeasurable (.of_forall hB))
    simp only [Pi.add_apply, Pi.sub_apply, h2]; ring
  have m1 : AEStronglyMeasurable (PI r (g - φ)) haarAddCircle := (continuous_PI hr.1 hr.2 (hgi.sub hφi)).aestronglyMeasurable
  have m2 : AEStronglyMeasurable (fun x => PI r φ x - φ x) haarAddCircle :=
    ((continuous_PI hr.1 hr.2 hφi).sub φ.continuous).aestronglyMeasurable
  have m3 : AEStronglyMeasurable (φ - g : Tor → ℂ) haarAddCircle := hφi.aestronglyMeasurable.sub hgi.aestronglyMeasurable
  rw [e1]
  calc _ ≤ eLpNorm (PI r (g - φ) + fun x => PI r φ x - φ x) p haarAddCircle + eLpNorm (φ - g : Tor → ℂ) p haarAddCircle :=
        eLpNorm_add_le hp
    _ ≤ (eLpNorm (PI r (g - φ)) p haarAddCircle + eLpNorm (fun x => PI r φ x - φ x) p haarAddCircle) +
        eLpNorm (φ - g : Tor → ℂ) p haarAddCircle := by gcongr; exact eLpNorm_add_le hp
    _ ≤ (ε / 3 + ε / 3) + ε / 3 := by
        gcongr
        · exact (eLpNorm_PI_le hp hp' hr.1 hr.2 (hgi.sub hφi)).trans hφ
        · rw [eLpNorm_sub_comm]; exact hφ
    _ = ε := ENNReal.add_thirds ε

end Thousand.PoissonCircle
