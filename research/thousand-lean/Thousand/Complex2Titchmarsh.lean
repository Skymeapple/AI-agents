import Mathlib.Analysis.Convolution
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.Analysis.Distribution.AEEqOfIntegralContDiff

/-!
# The Titchmarsh convolution theorem

An elementary proof after Mikusiński and Ryll-Nardzewski. The theorem on moments (`moment`) gives the case `f * f = 0`
(`square`). Multiplication by `x` is a derivation for the convolution, and this leads from squares to the general case
(`main_vanish`): if `f * g = 0` on `(-∞, c]`, then `(x^m f) * (x^n g) = 0` there, so that `f(t) g(s) = 0` for
`t + s ≤ c`.
-/

set_option autoImplicit false

open MeasureTheory Filter Topology Set

namespace Thousand.Titchmarsh

/-! ### The theorem on moments -/

/-- The bounded moments theorem. -/
theorem moment {g : ℝ → ℂ} {s C : ℝ} (hs' : 0 < s) (hg : ContinuousOn g (Icc 0 s))
    (h : ∀ n : ℕ, ‖∫ v in (0 : ℝ)..s, (Real.exp (n * v) : ℂ) * g v‖ ≤ C) : ∀ v ∈ Icc 0 s, g v = 0 := by
  have hs := hs'.le
  have hC : 0 ≤ C := (norm_nonneg _).trans (h 0)
  have hgi : IntervalIntegrable g volume 0 s := (hg.mono (by rw [uIcc_of_le hs])).intervalIntegrable
  obtain ⟨B, hB⟩ := isCompact_Icc.exists_bound_of_continuousOn hg
  have hB0 : 0 ≤ B := (norm_nonneg _).trans (hB 0 ⟨le_rfl, hs⟩)
  -- the integrals over `[t, s]` vanish
  have key (t : ℝ) (ht : t ∈ Ioo 0 s) : ∫ v in t..s, g v = 0 := by
    let F : ℕ → ℝ → ℂ := fun n v => ((1 - Real.exp (-Real.exp (n * (v - t))) : ℝ) : ℂ) * g v
    have h1 (n : ℕ) : ‖∫ v in (0 : ℝ)..s, F n v‖ ≤ C * (Real.exp (Real.exp (-(n * t))) - 1) := by
      let a : ℕ → ℝ → ℂ := fun k v =>
        ((-(-1 : ℝ) ^ (k + 1) / (k + 1).factorial * Real.exp (-(((k + 1) * n : ℕ) * t)) : ℝ) : ℂ) *
          ((Real.exp (((k + 1) * n : ℕ) * v) : ℂ) * g v)
      have h2 (v : ℝ) : HasSum (fun k => a k v) (F n v) := by
        have h3 := NormedSpace.expSeries_div_hasSum_exp (𝔸 := ℝ) (-Real.exp (n * (v - t)))
        rw [← Real.exp_eq_exp_ℝ] at h3
        have h4 := (hasSum_nat_add_iff' 1).2 h3
        simp only [Finset.range_one, Finset.sum_singleton, pow_zero, Nat.factorial_zero, Nat.cast_one, div_one] at h4
        have h5 := (h4.neg.mapL Complex.ofRealCLM).mul_right (g v)
        have h6 : F n v = Complex.ofRealCLM (-(Real.exp (-Real.exp (n * (v - t))) - 1)) * g v := by
          simp only [F, Complex.ofRealCLM_apply]; congr 2; ring
        rw [h6]
        refine h5.congr_fun fun k => ?_
        simp only [a, Complex.ofRealCLM_apply]
        rw [← mul_assoc, ← Complex.ofReal_mul]
        congr 2
        rw [mul_assoc, ← Real.exp_add, neg_pow (Real.exp (n * (v - t))), ← Real.exp_nat_mul,
          show (((k + 1) * n : ℕ) : ℝ) * v = ((k + 1) * n : ℕ) * (v - t) + ((k + 1) * n : ℕ) * t by ring]
        rw [show -((((k + 1) * n : ℕ) : ℝ) * t) + (((k + 1) * n : ℕ) * (v - t) + ((k + 1) * n : ℕ) * t) =
          ((k + 1 : ℕ) : ℝ) * (n * (v - t)) by push_cast; ring]
        ring
      have h7 : HasSum (fun k => ∫ v in (0 : ℝ)..s, a k v) (∫ v in (0 : ℝ)..s, F n v) := by
        refine intervalIntegral.hasSum_integral_of_dominated_convergence
          (fun k _ => (Real.exp (n * s)) ^ (k + 1) / (k + 1).factorial * B) (fun k => ?_) (fun k => ?_) ?_ ?_
          (.of_forall fun v _ => h2 v)
        · have hga := hgi.aestronglyMeasurable_restrict_uIoc
          exact (Continuous.aestronglyMeasurable (by fun_prop)).mul
            ((Continuous.aestronglyMeasurable (by fun_prop)).mul hga)
        · refine .of_forall fun v hv => ?_
          rw [uIoc_of_le hs] at hv
          have hgv := hB v ⟨hv.1.le, hv.2⟩
          simp only [a]
          rw [← mul_assoc, ← Complex.ofReal_mul, norm_mul, Complex.norm_real, Real.norm_eq_abs, mul_assoc,
            ← Real.exp_add, abs_mul, Real.abs_exp, abs_div, abs_neg, abs_pow, abs_neg, abs_one, one_pow,
            Nat.abs_cast, one_div_mul_eq_div]
          gcongr
          rw [← Real.exp_nat_mul, Real.exp_le_exp]
          push_cast
          have : 0 ≤ ((k : ℝ) + 1) * n := by positivity
          nlinarith [mul_le_mul_of_nonneg_left (show v - t ≤ s by linarith [hv.2, ht.1]) this]
        · refine .of_forall fun v _ => ?_
          have := (summable_nat_add_iff 1).2 (Real.summable_pow_div_factorial (Real.exp (n * s)))
          exact this.mul_right B
        · simp
      have h8 (k : ℕ) : ‖∫ v in (0 : ℝ)..s, a k v‖ ≤ Real.exp (-(n * t)) ^ (k + 1) / (k + 1).factorial * C := by
        simp only [a]
        rw [intervalIntegral.integral_const_mul, norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_mul, Real.abs_exp,
          abs_div, abs_neg, abs_pow, abs_neg, abs_one, one_pow, Nat.abs_cast, one_div_mul_eq_div]
        have h9 : Real.exp (-(((k + 1) * n : ℕ) * t)) = Real.exp (-(n * t)) ^ (k + 1) := by
          rw [← Real.exp_nat_mul]; congr 1; push_cast; ring
        rw [h9]
        exact mul_le_mul_of_nonneg_left (h _) (by positivity)
      have h10 : HasSum (fun k : ℕ => Real.exp (-(n * t)) ^ (k + 1) / (k + 1).factorial * C)
          ((Real.exp (Real.exp (-(n * t))) - 1) * C) := by
        have h3 := NormedSpace.expSeries_div_hasSum_exp (𝔸 := ℝ) (Real.exp (-(n * t)))
        rw [← Real.exp_eq_exp_ℝ] at h3
        have h4 := (hasSum_nat_add_iff' 1).2 h3
        simp only [Finset.range_one, Finset.sum_singleton, pow_zero, Nat.factorial_zero, Nat.cast_one, div_one] at h4
        exact h4.mul_right C
      rw [← h7.tsum_eq, mul_comm]
      exact tsum_of_norm_bounded h10 h8
    have h2 : Tendsto (fun n : ℕ => C * (Real.exp (Real.exp (-(n * t))) - 1)) atTop (𝓝 0) := by
      have a1 : Tendsto (fun n : ℕ => -((n : ℝ) * t)) atTop atBot :=
        tendsto_neg_atTop_atBot.comp (tendsto_natCast_atTop_atTop.atTop_mul_const ht.1)
      have a2 := (Real.continuous_exp.tendsto 0).comp (Real.tendsto_exp_atBot.comp a1)
      have a3 := (a2.sub_const 1).const_mul C
      simpa using a3
    have h3 : Tendsto (fun n : ℕ => ∫ v in (0 : ℝ)..s, F n v) atTop (𝓝 0) := squeeze_zero_norm h1 h2
    have h4 : Tendsto (fun n : ℕ => ∫ v in (0 : ℝ)..s, F n v) atTop
        (𝓝 (∫ v in (0 : ℝ)..s, (Ioi t).indicator g v)) := by
      have hne : ∀ᵐ v : ℝ, v ≠ t := by simp [ae_iff]
      refine intervalIntegral.tendsto_integral_filter_of_dominated_convergence (fun _ => B) (.of_forall fun n => ?_)
        (.of_forall fun n => .of_forall fun v hv => ?_) (by simp) ?_
      · exact (Continuous.aestronglyMeasurable (by fun_prop)).mul hgi.aestronglyMeasurable_restrict_uIoc
      · rw [uIoc_of_le hs] at hv
        have hgv := hB v ⟨hv.1.le, hv.2⟩
        have a1 := Real.exp_pos (-Real.exp (n * (v - t)))
        have a2 : Real.exp (-Real.exp (n * (v - t))) ≤ 1 := Real.exp_le_one_iff.2 (neg_nonpos.2 (Real.exp_pos _).le)
        simp only [F]
        rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (by linarith)]
        calc _ ≤ 1 * B := mul_le_mul (by linarith) hgv (norm_nonneg _) zero_le_one
          _ = B := one_mul B
      · filter_upwards [hne] with v hv _
        rcases lt_or_gt_of_ne hv with hlt | hgt
        · rw [indicator_of_notMem (by simpa using hlt.le)]
          have a1 : Tendsto (fun n : ℕ => (n : ℝ) * (v - t)) atTop atBot :=
            tendsto_natCast_atTop_atTop.atTop_mul_const_of_neg (by linarith)
          have a2 := (Real.continuous_exp.tendsto _).comp (Real.tendsto_exp_atBot.comp a1).neg
          have a3 := (Complex.continuous_ofReal.tendsto _).comp (a2.const_sub 1)
          simpa [F, Function.comp_def] using a3.mul_const (g v)
        · rw [indicator_of_mem (show v ∈ Ioi t from hgt)]
          have a1 : Tendsto (fun n : ℕ => (n : ℝ) * (v - t)) atTop atTop :=
            tendsto_natCast_atTop_atTop.atTop_mul_const (by linarith)
          have a2 := Real.tendsto_exp_atBot.comp (tendsto_neg_atTop_atBot.comp (Real.tendsto_exp_atTop.comp a1))
          have a3 := (Complex.continuous_ofReal.tendsto _).comp (a2.const_sub 1)
          simpa [F, Function.comp_def] using a3.mul_const (g v)
    have h5 := tendsto_nhds_unique h4 h3
    have h6 : ∫ v in (0 : ℝ)..s, (Ioi t).indicator g v = ∫ v in t..s, g v := by
      rw [intervalIntegral.integral_of_le hs, intervalIntegral.integral_of_le ht.2.le,
        setIntegral_indicator measurableSet_Ioi]
      congr 2; ext v; simp only [mem_inter_iff, mem_Ioc, mem_Ioi]
      exact ⟨fun h => ⟨h.2, h.1.2⟩, fun h => ⟨⟨ht.1.trans h.1, h.2⟩, h.1⟩⟩
    rw [← h6, h5]
  have hin : ∀ v ∈ Ioo 0 s, g v = 0 := fun v hv => by
    have hcv : ContinuousAt g v := hg.continuousAt (Icc_mem_nhds hv.1 hv.2)
    have h1 : HasDerivAt (fun t => ∫ v in t..s, g v) (-g v) v := by
      refine intervalIntegral.integral_hasDerivAt_left ((hg.mono ?_).intervalIntegrable) ?_ hcv
      · rw [uIcc_of_le hv.2.le]; exact Icc_subset_Icc_left hv.1.le
      · exact (hg.mono Ioo_subset_Icc_self).stronglyMeasurableAtFilter isOpen_Ioo v hv
    have h2 : (fun t => ∫ v in t..s, g v) =ᶠ[𝓝 v] fun _ => 0 := by
      filter_upwards [Ioo_mem_nhds hv.1 hv.2] with t ht using key t ht
    have h3 := h1.deriv
    rw [h2.deriv_eq, deriv_const] at h3
    exact neg_eq_zero.1 h3.symm
  have h1 : EqOn g (fun _ => 0) (Icc 0 s) :=
    Set.EqOn.of_subset_closure hin hg continuousOn_const Ioo_subset_Icc_self (closure_Ioo hs'.ne).ge
  exact h1

theorem eq_zero_of_moments {h : ℝ → ℂ} {s : ℝ} (hs : 0 < s) (hh : ContinuousOn h (Icc 0 s))
    (H : ∀ m : ℕ, ∫ u in (0 : ℝ)..s, (u : ℂ) ^ m * h u = 0) : ∀ u ∈ Icc 0 s, h u = 0 := by
  have hhi : IntervalIntegrable h volume 0 s := (hh.mono (by rw [uIcc_of_le hs.le])).intervalIntegrable
  obtain ⟨B, hB⟩ := isCompact_Icc.exists_bound_of_continuousOn hh
  have hB0 : 0 ≤ B := (norm_nonneg _).trans (hB 0 ⟨le_rfl, hs.le⟩)
  refine moment (C := 0) hs hh fun n => le_of_eq ?_
  rw [norm_eq_zero]
  let a : ℕ → ℝ → ℂ := fun k v => ((n : ℂ) ^ k / k.factorial) * ((v : ℂ) ^ k * h v)
  have h2 (v : ℝ) : HasSum (fun k => a k v) ((Real.exp (n * v) : ℂ) * h v) := by
    have h3 := NormedSpace.expSeries_div_hasSum_exp (𝔸 := ℂ) ((n : ℂ) * v)
    rw [← Complex.exp_eq_exp_ℂ] at h3
    have h4 := h3.mul_right (h v)
    have h5 : ((Real.exp (n * v) : ℝ) : ℂ) = Complex.exp ((n : ℂ) * v) := by push_cast; rfl
    rw [h5]
    refine h4.congr_fun fun k => ?_
    simp only [a]; rw [mul_pow]; ring
  have h7 : HasSum (fun k => ∫ v in (0 : ℝ)..s, a k v) (∫ v in (0 : ℝ)..s, (Real.exp (n * v) : ℂ) * h v) := by
    refine intervalIntegral.hasSum_integral_of_dominated_convergence
      (fun k _ => (n * s) ^ k / k.factorial * B) (fun k => ?_) (fun k => ?_) ?_ ?_ (.of_forall fun v _ => h2 v)
    · have hga := hhi.aestronglyMeasurable_restrict_uIoc
      exact (Continuous.aestronglyMeasurable (by fun_prop)).mul
        ((Continuous.aestronglyMeasurable (by fun_prop)).mul hga)
    · refine .of_forall fun v hv => ?_
      rw [uIoc_of_le hs.le] at hv
      have hgv := hB v ⟨hv.1.le, hv.2⟩
      simp only [a]
      rw [norm_mul, norm_mul, norm_div, norm_pow, norm_pow, Complex.norm_natCast, Complex.norm_natCast,
        Complex.norm_real, Real.norm_of_nonneg hv.1.le]
      calc (n : ℝ) ^ k / k.factorial * (v ^ k * ‖h v‖) ≤ (n : ℝ) ^ k / k.factorial * (s ^ k * B) := by
            have := hv.1.le
            have := hv.2
            gcongr
        _ = _ := by rw [mul_pow]; ring
    · exact .of_forall fun v _ => (Real.summable_pow_div_factorial _).mul_right B
    · simp
  rw [← h7.tsum_eq]
  simp only [a]
  simp_rw [intervalIntegral.integral_const_mul, H, mul_zero, tsum_zero]

/-! ### Convolution of causal functions -/

/-- The convolution on the line. -/
noncomputable def conv (f g : ℝ → ℂ) : ℝ → ℂ := convolution f g (ContinuousLinearMap.mul ℂ ℂ) volume

theorem conv_apply (f g : ℝ → ℂ) (x : ℝ) : conv f g x = ∫ t, f t * g (x - t) := rfl

/-- Continuous functions with compact support in `[0, ∞)`. -/
structure Causal (f : ℝ → ℂ) : Prop where
  cont : Continuous f
  supp : HasCompactSupport f
  zero : ∀ x ≤ 0, f x = 0

/-- The function vanishes up to `a`. -/
def V (f : ℝ → ℂ) (a : ℝ) : Prop := ∀ x ≤ a, f x = 0

/-- Multiplication by the variable. -/
def D (f : ℝ → ℂ) : ℝ → ℂ := fun x => x * f x

theorem Causal.integrable {f : ℝ → ℂ} (hf : Causal f) : Integrable f := hf.cont.integrable_of_hasCompactSupport hf.supp

theorem Causal.D {f : ℝ → ℂ} (hf : Causal f) : Causal (D f) :=
  ⟨Complex.continuous_ofReal.mul hf.cont, hf.supp.mul_left, fun x hx => by simp [Titchmarsh.D, hf.zero x hx]⟩

theorem V.D {f : ℝ → ℂ} {a : ℝ} (hf : V f a) : V (D f) a := fun x hx => by simp [Titchmarsh.D, hf x hx]

theorem conv_comm (f g : ℝ → ℂ) : conv f g = conv g f := by
  refine convolution_symm _ ?_
  ext; simp

theorem V.conv {f g : ℝ → ℂ} {a b : ℝ} (hf : V f a) (hg : V g b) : V (conv f g) (a + b) := fun x hx => by
  rw [conv_apply]
  refine integral_eq_zero_of_ae (.of_forall fun t => ?_)
  rcases le_total t a with h | h
  · simp [hf t h]
  · simp [hg (x - t) (by linarith)]

theorem integrable_conv_integrand {f g : ℝ → ℂ} (hf : Integrable f) (hg : Causal g) (x : ℝ) :
    Integrable fun t => f t * g (x - t) := by
  obtain ⟨C, hC⟩ := hg.supp.exists_bound_of_continuous hg.cont
  exact hf.mul_bdd (c := C) (hg.cont.comp (by fun_prop)).aestronglyMeasurable (.of_forall fun t => hC _)

theorem causal_conv {f g : ℝ → ℂ} (hf : Integrable f) (hfs : HasCompactSupport f) (hf0 : V f 0) (hg : Causal g) :
    Causal (conv f g) := by
  have h1 : Continuous (conv f g) :=
    hg.supp.continuous_convolution_right (ContinuousLinearMap.mul ℂ ℂ) hf.locallyIntegrable hg.cont
  have h2 : HasCompactSupport (conv f g) := hfs.convolution (ContinuousLinearMap.mul ℂ ℂ) hg.supp
  have h3 : V (Titchmarsh.conv f g) (0 + 0) := hf0.conv hg.zero
  rw [add_zero] at h3
  exact ⟨h1, h2, h3⟩

theorem Causal.conv {f g : ℝ → ℂ} (hf : Causal f) (hg : Causal g) : Causal (conv f g) :=
  causal_conv hf.integrable hf.supp hf.zero hg

theorem conv_assoc {f g k : ℝ → ℂ} (hf : Integrable f) (hg : Integrable g) (hk : Causal k) :
    conv (conv f g) k = conv f (conv g k) := by
  ext x
  have hL : ∀ a b c : ℂ, ContinuousLinearMap.mul ℂ ℂ (ContinuousLinearMap.mul ℂ ℂ a b) c =
      ContinuousLinearMap.mul ℂ ℂ a (ContinuousLinearMap.mul ℂ ℂ b c) := fun a b c => by
    simp only [ContinuousLinearMap.mul_apply', mul_assoc]
  refine convolution_assoc (ContinuousLinearMap.mul ℂ ℂ) (ContinuousLinearMap.mul ℂ ℂ) (ContinuousLinearMap.mul ℂ ℂ)
    (ContinuousLinearMap.mul ℂ ℂ) hL hf.aestronglyMeasurable hg.aestronglyMeasurable
    hk.cont.aestronglyMeasurable (hf.ae_convolution_exists _ hg) (.of_forall fun y => ?_) ?_
  · exact (integrable_conv_integrand hg hk y).norm.congr (.of_forall fun t => by simp)
  · obtain ⟨C, hC⟩ := hk.supp.exists_bound_of_continuous hk.cont
    have hc : Continuous (convolution (fun x => ‖g x‖) (fun x => ‖k x‖) (ContinuousLinearMap.mul ℝ ℝ) volume) :=
      hk.supp.norm.continuous_convolution_right _ hg.norm.locallyIntegrable hk.cont.norm
    refine hf.norm.mul_bdd (c := (∫ t, ‖g t‖) * C) (hc.comp (by fun_prop)).aestronglyMeasurable
      (.of_forall fun t => ?_)
    change ‖∫ s, ‖g s‖ * ‖k (x - t - s)‖‖ ≤ _
    rw [← integral_mul_const]
    refine norm_integral_le_of_norm_le (hg.norm.mul_const C) (.of_forall fun s => ?_)
    simp only [norm_mul, norm_norm]
    exact mul_le_mul_of_nonneg_left (hC _) (norm_nonneg _)

/-- Multiplication by the variable is a derivation. -/
theorem D_conv {f g : ℝ → ℂ} (hf : Causal f) (hg : Causal g) (x : ℝ) :
    D (conv f g) x = conv (D f) g x + conv f (D g) x := by
  rw [conv_apply (D f), conv_apply f (D g), ← integral_add (integrable_conv_integrand hf.D.integrable hg x)
    (integrable_conv_integrand hf.integrable hg.D x)]
  simp only [conv_apply, D]
  rw [← integral_const_mul]
  congr 1; ext t; push_cast; ring

/-- The case of a square. -/
theorem square {f : ℝ → ℂ} (hf : Causal f) {T : ℝ} (h : V (conv f f) (2 * T)) : V f T := by
  rcases le_or_gt T 0 with hT | hT
  · exact fun x hx => hf.zero x (hx.trans hT)
  let F : ℝ → ℂ := fun x => f (T - x)
  have hFc : Continuous F := hf.cont.comp (by fun_prop)
  have hFs : HasCompactSupport F := hf.supp.comp_homeomorph (Homeomorph.subLeft T)
  have hF0 (x : ℝ) (hx : T ≤ x) : F x = 0 := hf.zero _ (by linarith)
  have hFi : Integrable F := hFc.integrable_of_hasCompactSupport hFs
  have hFF (z : ℝ) : conv F F z = conv f f (2 * T - z) := by
    rw [conv_apply, conv_apply, ← integral_sub_left_eq_self _ _ T]
    congr 1; ext t
    simp only [F]
    congr 2 <;> ring
  have hFFc : Continuous (conv F F) := hFs.continuous_convolution_right _ hFi.locallyIntegrable hFc
  have hFFi : Integrable (conv F F) := hFFc.integrable_of_hasCompactSupport (hFs.convolution _ hFs)
  set K := ∫ z, ‖conv F F z‖ with hK
  have hK0 : 0 ≤ K := integral_nonneg fun _ => norm_nonneg _
  have h1 (n : ℕ) : ‖∫ x, (Real.exp (n * x) : ℂ) * F x‖ ≤ √K := by
    let G : ℝ → ℂ := fun x => (Real.exp (n * x) : ℂ) * F x
    have hGc : Continuous G := by simp only [G]; fun_prop
    have hGs : HasCompactSupport G := hFs.mul_left
    have hGi : Integrable G := hGc.integrable_of_hasCompactSupport hGs
    have h2 : ∫ z, conv G G z = (∫ x, G x) * ∫ x, G x := integral_convolution _ hGi hGi
    have h3 (z : ℝ) : conv G G z = (Real.exp (n * z) : ℂ) * conv F F z := by
      rw [conv_apply, conv_apply, ← integral_const_mul]
      congr 1; ext t
      simp only [G]
      have : Real.exp (n * z) = Real.exp (n * t) * Real.exp (n * (z - t)) := by rw [← Real.exp_add]; congr 1; ring
      rw [this]; push_cast; ring
    have h4 : ‖∫ z, conv G G z‖ ≤ K := by
      refine norm_integral_le_of_norm_le hFFi.norm (.of_forall fun z => ?_)
      rw [h3]
      rcases le_total 0 z with hz | hz
      · rw [hFF, h _ (by linarith)]; simp
      · rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos _).le]
        refine mul_le_of_le_one_left (norm_nonneg _) (Real.exp_le_one_iff.2 ?_)
        exact mul_nonpos_of_nonneg_of_nonpos (by positivity) hz
    rw [h2, norm_mul, ← sq] at h4
    exact Real.le_sqrt_of_sq_le h4
  have h5 (n : ℕ) : ‖∫ v in (0 : ℝ)..T, (Real.exp (n * v) : ℂ) * F v‖ ≤ √K + ∫ x, ‖F x‖ := by
    have hGi : Integrable fun x => (Real.exp (n * x) : ℂ) * F x :=
      (Continuous.integrable_of_hasCompactSupport (by fun_prop) hFs.mul_left)
    have a1 := intervalIntegral.integral_Iic_add_Ioi (b := (0 : ℝ)) hGi.integrableOn hGi.integrableOn
    have a2 : ∫ x in Ioi (0 : ℝ), (Real.exp (n * x) : ℂ) * F x = ∫ v in (0 : ℝ)..T, (Real.exp (n * v) : ℂ) * F v := by
      rw [intervalIntegral.integral_of_le hT.le]
      refine setIntegral_eq_of_subset_of_forall_sdiff_eq_zero measurableSet_Ioi (fun x hx => hx.1) fun x hx => ?_
      have : T < x := by
        by_contra hc
        exact hx.2 ⟨hx.1, not_lt.1 hc⟩
      rw [hF0 x this.le, mul_zero]
    have a3 : ‖∫ x in Iic (0 : ℝ), (Real.exp (n * x) : ℂ) * F x‖ ≤ ∫ x, ‖F x‖ := by
      refine (norm_integral_le_of_norm_le (hFi.norm.integrableOn (s := Iic 0)) ?_).trans
        (setIntegral_le_integral hFi.norm (.of_forall fun _ => norm_nonneg _))
      filter_upwards [ae_restrict_mem measurableSet_Iic] with z hz
      rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos _).le]
      refine mul_le_of_le_one_left (norm_nonneg _) (Real.exp_le_one_iff.2 ?_)
      exact mul_nonpos_of_nonneg_of_nonpos (by positivity) hz
    rw [← a2, eq_sub_iff_add_eq'.2 a1]
    exact (norm_sub_le _ _).trans (add_le_add (h1 n) a3)
  have h6 := moment hT hFc.continuousOn h5
  intro x hx
  rcases le_or_gt x 0 with h0 | h0
  · exact hf.zero x h0
  · have := h6 (T - x) ⟨by linarith, by linarith⟩
    simpa [F] using this

/-! ### From squares to products -/

/-- With `A = f * g`, `B = f * xg` and `C = xf * xg` we have `B * B = B * xA - A * C`. -/
theorem step {f g : ℝ → ℂ} (hf : Causal f) (hg : Causal g) {a b r : ℝ} (hA : V (conv f g) a)
    (hB : V (conv f (D g)) r) (hC : V (conv (D f) (D g)) b) : V (conv f (D g)) ((a + min r b) / 2) := by
  have hBc := hf.conv hg.D
  refine square hBc ?_
  have hswap : conv (conv f (D g)) (conv (D f) g) = conv (conv f g) (conv (D f) (D g)) := by
    rw [conv_assoc hf.integrable hg.D.integrable (hf.D.conv hg), conv_assoc hf.integrable hg.integrable
      (hf.D.conv hg.D)]
    congr 1
    rw [conv_comm (D f) g, ← conv_assoc hg.D.integrable hg.integrable hf.D, conv_comm (D f) (D g),
      ← conv_assoc hg.integrable hg.D.integrable hf.D, conv_comm (D g) g]
  intro x hx
  have h1 : conv (conv f (D g)) (conv f (D g)) x =
      conv (conv f (D g)) (D (conv f g)) x - conv (conv f g) (conv (D f) (D g)) x := by
    rw [← hswap, conv_apply, conv_apply, conv_apply,
      ← integral_sub (integrable_conv_integrand hBc.integrable (hf.conv hg).D x)
        (integrable_conv_integrand hBc.integrable (hf.D.conv hg) x)]
    congr 1; ext t
    rw [D_conv hf hg]; ring
  have h2 : V (conv (conv f (D g)) (D (conv f g))) (r + a) := hB.conv hA.D
  have h3 : V (conv (conv f g) (conv (D f) (D g))) (a + b) := hA.conv hC
  rw [h1, h2 x (by have := min_le_left r b; linarith), h3 x (by have := min_le_right r b; linarith), sub_zero]

/-- The largest level in `[0, c]` up to which the function vanishes. -/
noncomputable def level (c : ℝ) (h : ℝ → ℂ) : ℝ := sSup {r | r ∈ Icc 0 c ∧ V h r}

theorem level_spec {c : ℝ} (hc : 0 ≤ c) {h : ℝ → ℂ} (hh : Causal h) :
    level c h ∈ Icc 0 c ∧ V h (level c h) ∧ ∀ r ∈ Icc 0 c, V h r → r ≤ level c h := by
  have hbdd : BddAbove {r | r ∈ Icc 0 c ∧ V h r} := ⟨c, fun r hr => hr.1.2⟩
  have h0 : (0 : ℝ) ∈ {r | r ∈ Icc 0 c ∧ V h r} := ⟨⟨le_rfl, hc⟩, hh.zero⟩
  have h1 : ∀ x < level c h, h x = 0 := fun x hx => by
    obtain ⟨r, hr, hxr⟩ := exists_lt_of_lt_csSup ⟨0, h0⟩ hx
    exact hr.2 x hxr.le
  refine ⟨⟨le_csSup hbdd h0, csSup_le ⟨0, h0⟩ fun r hr => hr.1.2⟩, fun x hx => ?_, fun r hr h => le_csSup hbdd ⟨hr, h⟩⟩
  have h2 : EqOn h (fun _ => 0) (closure (Iio (level c h))) :=
    Set.EqOn.closure (fun x hx => h1 x hx) hh.cont continuous_const
  rw [closure_Iio] at h2
  exact h2 hx

/-- The sequence of pairs `(f, g), (xg, f), (xf, xg), (x²g, xf), …`. -/
def pairs (f g : ℝ → ℂ) : ℕ → (ℝ → ℂ) × (ℝ → ℂ)
  | 0 => (f, g)
  | n + 1 => (D (pairs f g n).2, (pairs f g n).1)

theorem pairs_causal {f g : ℝ → ℂ} (hf : Causal f) (hg : Causal g) (n : ℕ) :
    Causal (pairs f g n).1 ∧ Causal (pairs f g n).2 := by
  induction n with
  | zero => exact ⟨hf, hg⟩
  | succ n ih => exact ⟨ih.2.D, ih.1⟩

theorem level_step {c : ℝ} (hc : 0 ≤ c) {f g : ℝ → ℂ} (hf : Causal f) (hg : Causal g) :
    level c (conv f g) + min (level c (conv (D g) f)) (level c (conv (D f) (D g))) ≤ 2 * level c (conv (D g) f) := by
  obtain ⟨a1, a2, -⟩ := level_spec hc (hf.conv hg)
  obtain ⟨b1, b2, b3⟩ := level_spec hc (hg.D.conv hf)
  obtain ⟨c1, c2, -⟩ := level_spec hc (hf.D.conv hg.D)
  rw [conv_comm (D g) f] at b2
  have h1 := step hf hg a2 b2 c2
  rw [conv_comm f (D g)] at h1
  have h2 := b3 _ ⟨?_, ?_⟩ h1
  · linarith
  · have := le_min b1.1 c1.1; linarith [a1.1]
  · have := min_le_left (level c (conv (D g) f)) (level c (conv (D f) (D g))); linarith [a1.2, b1.2]

/-- If `f * g` vanishes up to `c`, then so does `xg * f`. -/
theorem vanish_D {f g : ℝ → ℂ} (hf : Causal f) (hg : Causal g) {c : ℝ} (hc : 0 ≤ c) (h : V (conv f g) c) :
    V (conv (D g) f) c := by
  let a : ℕ → ℝ := fun n => level c (conv (pairs f g n).1 (pairs f g n).2)
  have hp := pairs_causal hf hg
  have ha0 (n : ℕ) : 0 ≤ a n := (level_spec hc ((hp n).1.conv (hp n).2)).1.1
  have hst (n : ℕ) : a n + min (a (n + 1)) (a (n + 2)) ≤ 2 * a (n + 1) := by
    have := level_step hc (hp n).1 (hp n).2
    exact this
  have h00 : a 0 = c := by
    obtain ⟨h1, -, h3⟩ := level_spec hc (hf.conv hg)
    exact le_antisymm h1.2 (h3 c ⟨hc, le_rfl⟩ h)
  have h01 : a 0 ≤ a 1 := by
    by_contra hlt
    push Not at hlt
    set d := a 0 - a 1 with hd
    have hd0 : 0 < d := by linarith
    have h1 (n : ℕ) : d ≤ a n - a (n + 1) := by
      induction n with
      | zero => exact le_rfl
      | succ n ih =>
        have h2 := hst n
        rcases le_total (a (n + 1)) (a (n + 2)) with h3 | h3
        · rw [min_eq_left h3] at h2; linarith
        · rw [min_eq_right h3] at h2
          change d ≤ a (n + 1) - a (n + 2); linarith
    have h2 (n : ℕ) : a n ≤ a 0 - n * d := by
      induction n with
      | zero => simp
      | succ n ih => have := h1 n; push_cast; linarith
    obtain ⟨n, hn⟩ := exists_nat_gt (a 0 / d)
    rw [div_lt_iff₀ hd0] at hn
    linarith [h2 n, ha0 n]
  obtain ⟨h1, h2, -⟩ := level_spec hc (hg.D.conv hf)
  have h3 : c ≤ level c (conv (D g) f) := h00.symm.le.trans h01
  exact fun x hx => h2 x (hx.trans h3)

/-- If `f * g` vanishes up to `c`, then `f(u) g(v) = 0` for `u + v ≤ c`. -/
theorem main_vanish {f g : ℝ → ℂ} (hf : Causal f) (hg : Causal g) {c : ℝ} (h : V (conv f g) c) {u v : ℝ}
    (huv : u + v ≤ c) : f u * g v = 0 := by
  rcases le_or_gt u 0 with hu | hu
  · rw [hf.zero u hu, zero_mul]
  rcases le_or_gt v 0 with hv | hv
  · rw [hg.zero v hv, mul_zero]
  have hc : 0 ≤ c := by linarith
  have key (m : ℕ) : Causal (fun x => (x : ℂ) ^ m * f x) ∧ V (conv (fun x => (x : ℂ) ^ m * f x) g) c := by
    induction m with
    | zero => simpa using ⟨hf, h⟩
    | succ m ih =>
      have h1 : (fun x : ℝ => (x : ℂ) ^ (m + 1) * f x) = D (fun x => (x : ℂ) ^ m * f x) := by
        ext x; simp only [D]; ring
      rw [h1]
      have h2 := ih.2
      rw [conv_comm] at h2
      exact ⟨ih.1.D, vanish_D hg ih.1 hc h2⟩
  have h1 := eq_zero_of_moments (h := fun t => f t * g (u + v - t)) (s := u + v) (by linarith)
    (by have := hf.cont; have := hg.cont; fun_prop) (fun m => by
      have h2 := (key m).2 (u + v) huv
      rw [conv_apply] at h2
      rw [intervalIntegral.integral_of_le (by linarith), setIntegral_eq_integral_of_forall_compl_eq_zero]
      · rw [← h2]; congr 1; ext t; ring
      · intro t ht
        rcases le_or_gt t 0 with h0 | h0
        · simp [hf.zero t h0]
        · have : u + v < t := by
            by_contra hlt
            exact ht ⟨h0, not_lt.1 hlt⟩
          simp [hg.zero (u + v - t) (by linarith)]) u ⟨hu.le, by linarith⟩
  simpa using h1

/-! ### Integrable functions -/

theorem ae_zero_of_V {f : ℝ → ℂ} (hf : Integrable f) {r : ℝ} (h : ∀ φ, Causal φ → conv f φ r = 0) :
    ∀ᵐ x, x < r → f x = 0 := by
  refine isOpen_Iio.ae_eq_zero_of_integral_contDiff_smul_eq_zero (hf.locallyIntegrable.locallyIntegrableOn _)
    fun η hη hηs hηt => ?_
  have h1 : Causal fun y => (η (r - y) : ℂ) := by
    refine ⟨Complex.continuous_ofReal.comp (hη.continuous.comp (by fun_prop)), ?_, fun y hy => ?_⟩
    · exact (hηs.comp_homeomorph (Homeomorph.subLeft r)).comp_left (g := fun x : ℝ => (x : ℂ)) (by simp)
    · have : η (r - y) = 0 := by
        by_contra hne
        have := hηt (subset_tsupport _ hne)
        simp only [mem_Iio] at this; linarith
      simp [this]
  have h2 := h _ h1
  rw [conv_apply] at h2
  rw [← h2]
  congr 1; ext t
  simp only [sub_sub_cancel, Complex.real_smul]; ring

/-- Q7809920, **Titchmarsh convolution theorem**: let `f` and `g` be integrable on `(0, κ)` and let
`∫_0^x f(t) g(x - t) dt = 0` for almost every `x` in `(0, κ)`. Then there are `a, b ≥ 0` with `a + b ≥ κ` such that
`f = 0` almost everywhere in `(0, a)` and `g = 0` almost everywhere in `(0, b)` (inside the interval `(0, κ)`, where the
functions are given). -/
theorem titchmarsh {f g : ℝ → ℂ} {κ : ℝ} (hf : IntegrableOn f (Ioo 0 κ)) (hg : IntegrableOn g (Ioo 0 κ))
    (h : ∀ᵐ x, x ∈ Ioo 0 κ → ∫ t in (0 : ℝ)..x, f t * g (x - t) = 0) :
    ∃ a b : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ κ ≤ a + b ∧ (∀ᵐ x, x ∈ Ioo 0 κ → x < a → f x = 0) ∧
      ∀ᵐ x, x ∈ Ioo 0 κ → x < b → g x = 0 := by
  rcases le_or_gt κ 0 with hκ | hκ
  · exact ⟨0, 0, le_rfl, le_rfl, by linarith, .of_forall fun x hx h => absurd hx.1 (by linarith),
      .of_forall fun x hx h => absurd hx.1 (by linarith)⟩
  set F := (Ioo 0 κ).indicator f with hF
  set G := (Ioo 0 κ).indicator g with hG
  have hFi : Integrable F := hf.integrable_indicator measurableSet_Ioo
  have hGi : Integrable G := hg.integrable_indicator measurableSet_Ioo
  have hF0 : V F 0 := fun x hx => indicator_of_notMem (fun h : x ∈ Ioo 0 κ => by linarith [h.1]) _
  have hG0 : V G 0 := fun x hx => indicator_of_notMem (fun h : x ∈ Ioo 0 κ => by linarith [h.1]) _
  have hne : ∀ᵐ x : ℝ, x ≠ κ := by simp [ae_iff]
  have hFG : ∀ᵐ x, x ≤ κ → conv F G x = 0 := by
    filter_upwards [h, hne] with x hx hxκ hxle
    rcases le_or_gt x 0 with h0 | h0
    · exact (hF0.conv hG0) x (by linarith)
    have hlt : x < κ := lt_of_le_of_ne hxle hxκ
    rw [← hx ⟨h0, hlt⟩, conv_apply, intervalIntegral.integral_of_le h0.le, integral_Ioc_eq_integral_Ioo,
      ← integral_indicator measurableSet_Ioo]
    congr 1; ext t
    by_cases ht : t ∈ Ioo 0 x
    · have h1 : t ∈ Ioo 0 κ := ⟨ht.1, ht.2.trans hlt⟩
      have h2 : x - t ∈ Ioo 0 κ := ⟨by linarith [ht.2], by linarith [ht.1]⟩
      rw [indicator_of_mem ht, hF, hG, indicator_of_mem h1, indicator_of_mem h2]
    · rw [indicator_of_notMem ht]
      rcases le_or_gt t 0 with h1 | h1
      · rw [hF0 t h1, zero_mul]
      · have : x ≤ t := not_lt.1 fun h2 => ht ⟨h1, h2⟩
        rw [hG0 (x - t) (by linarith), mul_zero]
  -- regularization
  have hFs : HasCompactSupport F := HasCompactSupport.intro' (isCompact_Icc (a := 0) (b := κ)) isClosed_Icc
    fun x hx => indicator_of_notMem (fun h => hx (Ioo_subset_Icc_self h)) _
  have hGs : HasCompactSupport G := HasCompactSupport.intro' (isCompact_Icc (a := 0) (b := κ)) isClosed_Icc
    fun x hx => indicator_of_notMem (fun h => hx (Ioo_subset_Icc_self h)) _
  have hreg {H φ : ℝ → ℂ} (hH : Integrable H) (hHs : HasCompactSupport H) (hH0 : V H 0) (hφ : Causal φ) :
      Causal (conv H φ) := causal_conv hH hHs hH0 hφ
  have hprod {φ ψ : ℝ → ℂ} (hφ : Causal φ) (hψ : Causal ψ) : V (conv (conv F φ) (conv G ψ)) κ := by
    have e1 : conv (conv F φ) (conv G ψ) = conv (conv F G) (conv ψ φ) := by
      rw [conv_assoc hFi hφ.integrable (hreg hGi hGs hG0 hψ), conv_comm φ, conv_assoc hGi hψ.integrable hφ,
        ← conv_assoc hFi hGi (hψ.conv hφ)]
    rw [e1]
    intro x hx
    rw [conv_apply]
    refine integral_eq_zero_of_ae ?_
    filter_upwards [hFG] with t ht
    rcases le_or_gt t κ with h1 | h1
    · simp [ht h1]
    · simp [(hψ.conv hφ).zero (x - t) (by linarith)]
  -- the choice of `a`
  let S : Set ℝ := {r | r ∈ Icc 0 κ ∧ ∀ φ, Causal φ → V (conv F φ) r}
  have hS0 : (0 : ℝ) ∈ S := ⟨⟨le_rfl, hκ.le⟩, fun φ hφ => (hreg hFi hFs hF0 hφ).zero⟩
  have hSb : BddAbove S := ⟨κ, fun r hr => hr.1.2⟩
  set a := sSup S with ha
  have ha0 : 0 ≤ a := le_csSup hSb hS0
  have haκ : a ≤ κ := csSup_le ⟨0, hS0⟩ fun r hr => hr.1.2
  have hFa (x : ℝ) (hx : x < a) (φ : ℝ → ℂ) (hφ : Causal φ) : conv F φ x = 0 := by
    obtain ⟨r, hr, hxr⟩ := exists_lt_of_lt_csSup ⟨0, hS0⟩ hx
    exact hr.2 φ hφ x hxr.le
  have hGb (x : ℝ) (hx : x < κ - a) (ψ : ℝ → ℂ) (hψ : Causal ψ) : conv G ψ x = 0 := by
    rcases le_or_gt x 0 with h0 | h0
    · exact (hreg hGi hGs hG0 hψ).zero x h0
    by_contra hne
    have h1 : κ - x ∈ S := ⟨⟨by linarith, by linarith⟩, fun φ hφ u hu => by
      have := main_vanish (hreg hFi hFs hF0 hφ) (hreg hGi hGs hG0 hψ) (hprod hφ hψ) (u := u) (v := x) (by linarith)
      exact (mul_eq_zero.1 this).resolve_right hne⟩
    have := le_csSup hSb h1
    linarith
  have hlev {H : ℝ → ℂ} (hH : Integrable H) {r : ℝ} (hr : ∀ x < r, ∀ φ, Causal φ → conv H φ x = 0) :
      ∀ᵐ x, x < r → H x = 0 := by
    have h1 : ∀ n : ℕ, ∀ᵐ x, x < r - 1 / ((n : ℝ) + 1) → H x = 0 := fun n =>
      ae_zero_of_V hH fun φ hφ => hr _ (by have : (0 : ℝ) < 1 / ((n : ℝ) + 1) := by positivity
                                           linarith) φ hφ
    filter_upwards [ae_all_iff.2 h1] with x hx hxr
    obtain ⟨n, hn⟩ := exists_nat_one_div_lt (sub_pos.2 hxr)
    exact hx n (by linarith)
  refine ⟨a, κ - a, ha0, by linarith, by linarith, ?_, ?_⟩
  · filter_upwards [hlev hFi hFa] with x hx hxI hxa
    rw [← hx hxa, hF, indicator_of_mem hxI]
  · filter_upwards [hlev hGi hGb] with x hx hxI hxa
    rw [← hx hxa, hG, indicator_of_mem hxI]

/-- The convolution on the half line has no zero divisors: if `f` and `g` are locally integrable on `[0, ∞)` and
`∫_0^x f(t) g(x - t) dt = 0` for almost every `x > 0`, then `f = 0` or `g = 0` almost everywhere on `(0, ∞)`. -/
theorem titchmarsh_zero_divisors {f g : ℝ → ℂ} (hf : ∀ κ, IntegrableOn f (Ioo 0 κ)) (hg : ∀ κ, IntegrableOn g (Ioo 0 κ))
    (h : ∀ᵐ x, 0 < x → ∫ t in (0 : ℝ)..x, f t * g (x - t) = 0) :
    (∀ᵐ x, 0 < x → f x = 0) ∨ ∀ᵐ x, 0 < x → g x = 0 := by
  have key (n : ℕ) : (∀ᵐ x : ℝ, 0 < x → x < n → f x = 0) ∨ ∀ᵐ x : ℝ, 0 < x → x < n → g x = 0 := by
    obtain ⟨a, b, ha, hb, hab, h1, h2⟩ := titchmarsh (hf (2 * n)) (hg (2 * n)) (by
      filter_upwards [h] with x hx hxI using hx hxI.1)
    rcases le_total (n : ℝ) a with h3 | h3
    · left; filter_upwards [h1] with x hx h0 hn using hx ⟨h0, by linarith⟩ (by linarith)
    · right; filter_upwards [h2] with x hx h0 hn using hx ⟨h0, by linarith⟩ (by linarith)
  by_cases hF : ∀ n : ℕ, ∀ᵐ x : ℝ, 0 < x → x < n → f x = 0
  · left
    filter_upwards [ae_all_iff.2 hF] with x hx h0
    obtain ⟨n, hn⟩ := exists_nat_gt x
    exact hx n h0 hn
  · right
    rw [not_forall] at hF
    obtain ⟨N, hN⟩ := hF
    have hG (n : ℕ) : ∀ᵐ x : ℝ, 0 < x → x < n → g x = 0 := by
      rcases key (max N n) with h1 | h1
      · refine absurd ?_ hN
        filter_upwards [h1] with x hx h0 hn using hx h0 (hn.trans_le (by exact_mod_cast le_max_left _ _))
      · filter_upwards [h1] with x hx h0 hn using hx h0 (hn.trans_le (by exact_mod_cast le_max_right _ _))
    filter_upwards [ae_all_iff.2 hG] with x hx h0
    obtain ⟨n, hn⟩ := exists_nat_gt x
    exact hx n h0 hn

end Thousand.Titchmarsh
