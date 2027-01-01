import Mathlib.Probability.BrownianMotion.Basic
import Mathlib.Probability.Moments.SubGaussian
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Monotone
import Mathlib.Analysis.Complex.ExponentialBounds

/-!
# Lévy's modulus of continuity

For a Brownian motion `B` the exact modulus of continuity on `[0, 1]` is `g(h) = (2 h log (1 / h))^{1/2}`.

Lower bound: the `2 ^ n` increments over the intervals of length `2 ^ (-n)` are independent, so it is very unlikely that all of them are
smaller than `(1 - δ) g(2 ^ (-n))`. Upper bound: the increments between points of a grid that is a little finer than `h` are controlled by the union
bound, and the other points are reached by chaining.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Filter Topology Set
open scoped ENNReal NNReal

namespace Thousand.LevyModulus

/-- The function `g(h) = (2 h log (1 / h))^{1/2}`. -/
noncomputable def g (h : ℝ) : ℝ := √(2 * h * Real.log (1 / h))

/-! ### Gaussian tails -/

theorem gaussian_tail (v : ℝ≥0) {a : ℝ} (ha : 0 ≤ a) : (gaussianReal 0 v).real {x | a ≤ |x|} ≤ 2 * Real.exp (-a ^ 2 / (2 * v)) := by
  have h1 : HasSubgaussianMGF id v (gaussianReal 0 v) := by
    constructor
    · exact fun t => integrable_exp_mul_gaussianReal t
    · intro t
      rw [mgf_gaussianReal (μ := 0) (v := v) (by simp)]; simp
  have h2 := h1.measure_ge_le ha
  have h3 := h1.neg.measure_ge_le ha
  have h4 : {x : ℝ | a ≤ |x|} ⊆ {x | a ≤ id x} ∪ {x | a ≤ (-id) x} := fun x hx => by
    rcases le_abs.1 (show a ≤ |x| from hx) with h | h
    · exact Or.inl h
    · exact Or.inr h
  refine (measureReal_mono h4).trans ((measureReal_union_le _ _).trans ?_)
  linarith

theorem gaussian_lower {v : ℝ≥0} (hv : v ≠ 0) {y : ℝ} (hy : 0 ≤ y) :
    (√(2 * Real.pi))⁻¹ * Real.exp (-(y + 1) ^ 2 / 2) ≤ (gaussianReal 0 v).real (Ioi (y * √v)) := by
  have hv0 : (0 : ℝ) < v := by exact_mod_cast pos_iff_ne_zero.2 hv
  have hs : 0 < √(v : ℝ) := Real.sqrt_pos.2 hv0
  have hsq : √(v : ℝ) ^ 2 = v := Real.sq_sqrt hv0.le
  have h1 : (gaussianReal 0 v).real (Ioc (y * √v) ((y + 1) * √v)) ≤ (gaussianReal 0 v).real (Ioi (y * √v)) :=
    measureReal_mono Ioc_subset_Ioi_self
  refine le_trans ?_ h1
  rw [measureReal_def, gaussianReal_apply_eq_integral _ hv, ENNReal.toReal_ofReal (integral_nonneg fun x => gaussianPDFReal_nonneg _ _ _)]
  have h2 : ∫ _ in Ioc (y * √v) ((y + 1) * √v), (√(2 * Real.pi * v))⁻¹ * Real.exp (-(y + 1) ^ 2 / 2) =
      (√(2 * Real.pi))⁻¹ * Real.exp (-(y + 1) ^ 2 / 2) := by
    rw [setIntegral_const, measureReal_def, Real.volume_Ioc, ENNReal.toReal_ofReal (by nlinarith), Real.sqrt_mul (by positivity), smul_eq_mul]
    field_simp; ring
  rw [← h2]
  refine setIntegral_mono_on (integrableOn_const (by rw [Real.volume_Ioc]; exact ENNReal.ofReal_ne_top)) (integrable_gaussianPDFReal _ _).integrableOn measurableSet_Ioc fun x hx => ?_
  rw [gaussianPDFReal_def]
  dsimp only
  refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 ?_) (by positivity)
  have hx0 : 0 ≤ x := (mul_nonneg hy hs.le).trans hx.1.le
  have h3 : x ^ 2 ≤ (y + 1) ^ 2 * v := by rw [← hsq, ← mul_pow]; exact pow_le_pow_left₀ hx0 hx.2 2
  rw [sub_zero, neg_div, neg_div, neg_le_neg_iff, div_le_div_iff₀ (by positivity) two_pos]
  linarith

/-! ### Deterministic estimates -/

/-- The size of the increments at the level `m`. -/
noncomputable def u (m : ℕ) : ℝ := √(m / 2 ^ m)

theorem u_nonneg (m : ℕ) : 0 ≤ u m := Real.sqrt_nonneg _

theorem u_succ {m : ℕ} (hm : 5 ≤ m) : u (m + 1) ≤ 4 / 5 * u m := by
  have hm' : (5 : ℝ) ≤ m := by exact_mod_cast hm
  rw [u, u, ← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 4 / 5), ← Real.sqrt_mul (by positivity)]
  refine Real.sqrt_le_sqrt ?_
  have h2 : (0 : ℝ) < 2 ^ m := by positivity
  rw [pow_succ, ← mul_div_assoc, div_le_div_iff₀ (by positivity) h2]
  push_cast; nlinarith

theorem u_add {n : ℕ} (hn : 5 ≤ n) (k : ℕ) : u (n + k) ≤ u n * (4 / 5) ^ k := by
  induction k with
  | zero => simp
  | succ k ih =>
    have := u_succ (m := n + k) (by omega)
    rw [← add_assoc, pow_succ]; linarith

/-- The dyadic approximation of `s` from below. -/
noncomputable def dy (s : ℝ≥0) (n : ℕ) : ℝ≥0 := ⌊s * 2 ^ n⌋₊ / 2 ^ n

theorem dy_le (s : ℝ≥0) (n : ℕ) : dy s n ≤ s := by
  rw [dy, div_le_iff₀ (by positivity)]; exact Nat.floor_le zero_le

theorem lt_dy (s : ℝ≥0) (n : ℕ) : (s : ℝ) < dy s n + 1 / 2 ^ n := by
  have h1 := Nat.lt_floor_add_one (s * 2 ^ n)
  have h2 : (s : ℝ) * 2 ^ n < ⌊s * 2 ^ n⌋₊ + 1 := by exact_mod_cast h1
  rw [dy]; push_cast
  rw [← add_div, lt_div_iff₀ (by positivity)]; exact h2

theorem tendsto_dy (s : ℝ≥0) : Tendsto (dy s) atTop (𝓝 s) := by
  rw [← NNReal.tendsto_coe]
  have h1 : Tendsto (fun n : ℕ => (s : ℝ) - 1 / 2 ^ n) atTop (𝓝 (s - 0)) := by
    refine tendsto_const_nhds.sub ?_
    simpa using tendsto_pow_atTop_nhds_zero_of_lt_one (r := (1 / 2 : ℝ)) (by norm_num) (by norm_num)
  rw [sub_zero] at h1
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le h1 tendsto_const_nhds (fun n => by have := lt_dy s n; dsimp only; linarith)
    fun n => NNReal.coe_le_coe.2 (dy_le s n)

theorem floor_double (s : ℝ≥0) (m : ℕ) : ⌊s * 2 ^ (m + 1)⌋₊ = 2 * ⌊s * 2 ^ m⌋₊ ∨ ⌊s * 2 ^ (m + 1)⌋₊ = 2 * ⌊s * 2 ^ m⌋₊ + 1 := by
  have h1 := Nat.floor_le (a := s * 2 ^ m) zero_le
  have h2 := Nat.lt_floor_add_one (s * 2 ^ m)
  have h3 : s * 2 ^ (m + 1) = 2 * (s * 2 ^ m) := by rw [pow_succ]; ring
  have h4 : 2 * ⌊s * 2 ^ m⌋₊ ≤ ⌊s * 2 ^ (m + 1)⌋₊ := Nat.le_floor (by rw [h3]; push_cast; gcongr)
  have h5 : ⌊s * 2 ^ (m + 1)⌋₊ < 2 * ⌊s * 2 ^ m⌋₊ + 2 := by
    rw [Nat.floor_lt zero_le, h3]; push_cast
    calc 2 * (s * 2 ^ m) < 2 * ((⌊s * 2 ^ m⌋₊ : ℝ≥0) + 1) := by gcongr
      _ = _ := by ring
  omega

/-- Chaining. -/
theorem chain {f : ℝ≥0 → ℝ} (hf : Continuous f) {M : ℕ}
    (h1 : ∀ m ≥ M, ∀ i < 2 ^ m, |f ((i + 1 : ℕ) / 2 ^ m) - f (i / 2 ^ m)| ≤ 2 * u m) {n : ℕ} (hn : M ≤ n) (hn5 : 5 ≤ n) {s : ℝ≥0} (hs : s ≤ 1) :
    |f (dy s n) - f s| ≤ 10 * u n := by
  have h2 (k : ℕ) : dist (f (dy s (n + k))) (f (dy s (n + (k + 1)))) ≤ 2 * u n * (4 / 5) ^ k := by
    have hnn : 0 ≤ 2 * u n * (4 / 5) ^ k := by have := u_nonneg n; positivity
    have hdd (i m : ℕ) : ((2 * i : ℕ) : ℝ≥0) / 2 ^ (m + 1) = i / 2 ^ m := by
      rw [pow_succ]; push_cast; rw [mul_comm 2 (i : ℝ≥0)]; exact mul_div_mul_right _ _ two_ne_zero
    rw [← add_assoc, dist_comm, Real.dist_eq]
    rcases floor_double s (n + k) with h | h
    · have : dy s (n + k + 1) = dy s (n + k) := by rw [dy, h, hdd, dy]
      rw [this, sub_self, abs_zero]; exact hnn
    · have e1 : dy s (n + k + 1) = (2 * ⌊s * 2 ^ (n + k)⌋₊ + 1 : ℕ) / 2 ^ (n + k + 1) := by rw [dy, h]
      have e2 : dy s (n + k) = (2 * ⌊s * 2 ^ (n + k)⌋₊ : ℕ) / 2 ^ (n + k + 1) := by rw [hdd, dy]
      rw [e1, e2]
      refine (h1 (n + k + 1) (by omega) _ ?_).trans ?_
      · have h3 : ⌊s * 2 ^ (n + k + 1)⌋₊ ≤ 2 ^ (n + k + 1) := by
          refine Nat.floor_le_of_le ?_
          push_cast; exact mul_le_of_le_one_left zero_le hs
        omega
      · have h3 := u_succ (m := n + k) (by omega)
        have h4 := u_add hn5 k
        have h5 := u_nonneg (n + k)
        linarith
  have h3 : Tendsto (fun k => f (dy s (n + k))) atTop (𝓝 (f s)) :=
    (hf.tendsto s).comp ((tendsto_dy s).comp ((tendsto_add_atTop_nat n).congr fun k => add_comm _ _))
  have h4 := dist_le_of_le_geometric_of_tendsto₀ (4 / 5) (2 * u n) (by norm_num) h2 h3
  rw [Real.dist_eq, add_zero] at h4
  refine h4.trans (le_of_eq ?_)
  ring

theorem g_mono {x y : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y) (hy : y ≤ 1 / 4) : g x ≤ g y := by
  rcases hx.eq_or_lt with rfl | hx0
  · rw [g]; simp only [mul_zero, zero_mul, Real.sqrt_zero]; exact Real.sqrt_nonneg _
  have hy0 : 0 < y := hx0.trans_le hxy
  refine Real.sqrt_le_sqrt ?_
  have he : Real.exp 1 < 4 := by have := Real.exp_one_lt_d9; linarith
  have h1 : Real.exp 1 ≤ 1 / y := by
    rw [le_div_iff₀ hy0]
    nlinarith [Real.exp_pos 1]
  have h2 : Real.exp 1 ≤ 1 / x := h1.trans (one_div_le_one_div_of_le hx0 hxy)
  have h3 := Real.log_div_self_antitoneOn h1 h2 (one_div_le_one_div_of_le hx0 hxy)
  have e (z : ℝ) : Real.log (1 / z) / (1 / z) = z * Real.log (1 / z) := by rw [div_div_eq_mul_div, div_one, mul_comm]
  simp only [e] at h3
  linarith

/-- The upper bound for a path which satisfies the two estimates on the dyadic grids. -/
theorem upper_path {f : ℝ≥0 → ℝ} (hf : Continuous f) {ε : ℝ} (hε : 0 ≤ ε) {r M : ℕ} (hr : 1 ≤ r)
    (h1 : ∀ m ≥ M, ∀ i < 2 ^ m, |f ((i + 1 : ℕ) / 2 ^ m) - f (i / 2 ^ m)| ≤ 2 * u m)
    (h2 : ∀ p ≥ M, ∀ i ≤ 2 ^ (p + r), ∀ d ≤ 2 ^ (r + 1),
      |f ((i + d : ℕ) / 2 ^ (p + r)) - f (i / 2 ^ (p + r))| ≤ (1 + ε) * g (d / 2 ^ (p + r)))
    {p : ℕ} (hpM : M ≤ p) (hp5 : 5 ≤ p) (hpr : r ≤ p) {h t : ℝ≥0} (hh1 : 1 / 2 ^ (p + 1) < (h : ℝ)) (hh2 : (h : ℝ) ≤ 1 / 2 ^ p) (ht : t + h ≤ 1) :
    |f (t + h) - f t| ≤ ((1 + ε) * √(1 + 2 * (1 / 2) ^ r) + 40 * √((1 / 2) ^ r)) * g h := by
  have hh0 : (0 : ℝ) < h := lt_trans (by positivity) hh1
  have hP : (0 : ℝ) < 2 ^ p := by positivity
  have hR : (0 : ℝ) < 2 ^ r := by positivity
  have hp32 : (32 : ℝ) ≤ 2 ^ p := by
    calc (32 : ℝ) = 2 ^ 5 := by norm_num
      _ ≤ 2 ^ p := pow_le_pow_right₀ (by norm_num) hp5
  have hhs : (h : ℝ) ≤ 1 / 32 := hh2.trans (one_div_le_one_div_of_le (by norm_num) hp32)
  -- the logarithm
  have hlog : p * Real.log 2 ≤ Real.log (1 / h) := by
    rw [← Real.log_pow]; refine Real.log_le_log hP ?_
    rw [le_div_iff₀ hh0]
    rwa [le_div_iff₀ hP, mul_comm] at hh2
  have hl2 : (1 : ℝ) / 2 ≤ Real.log 2 := by have := Real.log_two_gt_d9; linarith
  have hp5' : (5 : ℝ) ≤ p := by exact_mod_cast hp5
  -- the chaining error
  have hu : u (p + r) ≤ 2 * √((1 / 2) ^ r) * g h := by
    have e2 : (2 : ℝ) = √(2 ^ 2) := (Real.sqrt_sq (by norm_num)).symm
    rw [u, g]; nth_rw 2 [e2]
    rw [← Real.sqrt_mul (by positivity), ← Real.sqrt_mul (by positivity)]
    refine Real.sqrt_le_sqrt ?_
    have h3 : (1 : ℝ) / 2 ^ (p + 1) * (p * (1 / 2)) ≤ h * Real.log (1 / h) := by
      refine mul_le_mul hh1.le (le_trans ?_ hlog) (by positivity) hh0.le
      exact mul_le_mul_of_nonneg_left hl2 (by positivity)
    have h4 : ((p + r : ℕ) : ℝ) / 2 ^ (p + r) ≤ 2 * p / 2 ^ (p + r) := by
      have : (r : ℝ) ≤ p := by exact_mod_cast hpr
      push_cast
      exact div_le_div_of_nonneg_right (by linarith) (by positivity)
    refine h4.trans ?_
    have h5 : 2 * (p : ℝ) / 2 ^ (p + r) = 2 ^ 2 * (1 / 2) ^ r * (2 * (1 / 2 ^ (p + 1) * (p * (1 / 2)))) := by
      rw [pow_add, pow_succ, one_div_pow]; field_simp; ring
    rw [h5, mul_assoc 2 (h : ℝ)]
    gcongr
  have hc1 := chain hf h1 (n := p + r) (by omega) (by omega) (s := t) (le_self_add.trans ht)
  have hc2 := chain hf h1 (n := p + r) (by omega) (by omega) ht
  -- the grid points
  have hij : ⌊t * 2 ^ (p + r)⌋₊ ≤ ⌊(t + h) * 2 ^ (p + r)⌋₊ := Nat.floor_le_floor (by gcongr; exact le_self_add)
  obtain ⟨d, hd⟩ := Nat.exists_eq_add_of_le hij
  have hdr : (d : ℝ) / 2 ^ (p + r) ≤ h * (1 + 2 * (1 / 2) ^ r) := by
    have h3 := lt_dy t (p + r)
    have h4 : ((dy (t + h) (p + r) : ℝ≥0) : ℝ) ≤ t + h := by exact_mod_cast dy_le (t + h) (p + r)
    rw [dy] at h3 h4
    rw [hd] at h4
    push_cast at h3 h4
    rw [add_div] at h4
    have h5 : (1 : ℝ) / 2 ^ (p + r) ≤ h * (2 * (1 / 2) ^ r) := by
      have : (1 : ℝ) / 2 ^ (p + r) = 1 / 2 ^ (p + 1) * (2 * (1 / 2) ^ r) := by rw [pow_add, pow_succ, one_div_pow]; field_simp
      rw [this]; exact mul_le_mul_of_nonneg_right hh1.le (by positivity)
    linarith
  have hr1 : ((1 : ℝ) / 2) ^ r ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  have hd2 : d ≤ 2 ^ (r + 1) := by
    have h3 : (d : ℝ) ≤ 2 ^ r + 2 := by
      rw [div_le_iff₀ (by positivity)] at hdr
      have h5 : (h : ℝ) * (1 + 2 * (1 / 2) ^ r) * 2 ^ (p + r) ≤ 1 / 2 ^ p * (1 + 2 * (1 / 2) ^ r) * 2 ^ (p + r) :=
        mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right hh2 (by positivity)) (by positivity)
      have h6 : 1 / 2 ^ p * (1 + 2 * (1 / 2) ^ r) * 2 ^ (p + r) = (2 : ℝ) ^ r + 2 := by rw [pow_add, one_div_pow]; field_simp
      exact hdr.trans (h5.trans_eq h6)
    have h4 : d ≤ 2 ^ r + 2 := by exact_mod_cast h3
    have h5 : 2 ^ 1 ≤ 2 ^ r := Nat.pow_le_pow_right two_pos hr
    rw [pow_succ]; omega
  have hgrid := h2 p hpM ⌊t * 2 ^ (p + r)⌋₊ (Nat.floor_le_of_le (by push_cast; exact mul_le_of_le_one_left zero_le (le_self_add.trans ht))) d hd2
  rw [← hd] at hgrid
  change |f (dy (t + h) (p + r)) - f (dy t (p + r))| ≤ _ at hgrid
  have hg : g (d / 2 ^ (p + r)) ≤ √(1 + 2 * (1 / 2) ^ r) * g h := by
    have hk0 : (0 : ℝ) < 1 + 2 * (1 / 2) ^ r := by positivity
    refine (g_mono (by positivity) hdr (by nlinarith)).trans ?_
    rw [g, g, ← Real.sqrt_mul hk0.le]
    refine Real.sqrt_le_sqrt ?_
    have h3 : Real.log (1 / (h * (1 + 2 * (1 / 2) ^ r))) ≤ Real.log (1 / h) :=
      Real.log_le_log (by positivity) (one_div_le_one_div_of_le hh0 (le_mul_of_one_le_right hh0.le (by
        have : (0 : ℝ) < (1 / 2) ^ r := by positivity
        linarith)))
    calc 2 * (h * (1 + 2 * (1 / 2) ^ r)) * Real.log (1 / (h * (1 + 2 * (1 / 2) ^ r)))
        ≤ 2 * (h * (1 + 2 * (1 / 2) ^ r)) * Real.log (1 / h) := mul_le_mul_of_nonneg_left h3 (by positivity)
      _ = _ := by ring
  have h6 : (1 + ε) * g (d / 2 ^ (p + r)) ≤ (1 + ε) * (√(1 + 2 * (1 / 2) ^ r) * g h) := mul_le_mul_of_nonneg_left hg (by linarith)
  have e1 := abs_le.1 hc1
  have e2 := abs_le.1 hc2
  have e3 := abs_le.1 (hgrid.trans h6)
  have e4 : ((1 + ε) * √(1 + 2 * (1 / 2) ^ r) + 40 * √((1 / 2) ^ r)) * g h =
    (1 + ε) * (√(1 + 2 * (1 / 2) ^ r) * g h) + 20 * (2 * √((1 / 2) ^ r) * g h) := by ring
  rw [e4, abs_le]
  constructor <;> linarith [e1.1, e1.2, e2.1, e2.2, e3.1, e3.2]

/-! ### The estimates for Brownian motion -/

section
variable {Ω : Type*} {mΩ : MeasurableSpace Ω} {P : Measure Ω} {B : ℝ≥0 → Ω → ℝ}

theorem borel_cantelli [IsProbabilityMeasure P] {A : ℕ → Set Ω} {b : ℕ → ℝ} (hb : Summable b) (h : ∀ᶠ n in atTop, P.real (A n) ≤ b n) :
    ∀ᵐ ω ∂P, ∀ᶠ n in atTop, ω ∉ A n := by
  obtain ⟨N, hN⟩ := eventually_atTop.1 h
  have hb' := (summable_nat_add_iff N).2 hb
  have h1 : ∑' n, P (A (n + N)) ≠ ∞ := by
    refine ne_top_of_le_ne_top hb'.tsum_ofReal_ne_top (ENNReal.tsum_le_tsum fun n => ?_)
    rw [← ofReal_measureReal]; exact ENNReal.ofReal_le_ofReal (hN _ (Nat.le_add_left _ _))
  filter_upwards [ae_eventually_notMem h1] with ω hω
  obtain ⟨K, hK⟩ := eventually_atTop.1 hω
  refine eventually_atTop.2 ⟨K + N, fun n hn => ?_⟩
  have := hK (n - N) (by omega)
  rwa [Nat.sub_add_cancel (by omega)] at this

theorem incr_law (hB : IsPreBrownianReal B P) (s e : ℝ≥0) : HasLaw (fun ω => B (s + e) ω - B s ω) (gaussianReal 0 e) P := by
  have h1 := hB.hasLaw_sub (s + e) s
  have h2 : nnDist (s + e).val s.val = e := by
    refine NNReal.eq ?_
    rw [coe_nnDist, Real.dist_eq]
    change |((s + e : ℝ≥0) : ℝ) - s| = e
    push_cast; rw [add_sub_cancel_left, NNReal.abs_eq]
  rw [h2] at h1
  exact h1

theorem incr_tail (hB : IsPreBrownianReal B P) (s e : ℝ≥0) {a : ℝ} (ha : 0 ≤ a) :
    P.real {ω | a ≤ |B (s + e) ω - B s ω|} ≤ 2 * Real.exp (-a ^ 2 / (2 * e)) := by
  have h1 := incr_law hB s e
  have h2 := gaussian_tail e ha
  rw [← h1.map_eq, map_measureReal_apply_of_aemeasurable h1.aemeasurable (measurableSet_le measurable_const (by fun_prop))] at h2
  exact h2

theorem ae_level (hB : IsPreBrownianReal B P) :
    ∀ᵐ ω ∂P, ∀ᶠ m : ℕ in atTop, ∀ i < 2 ^ m, |B ((i + 1 : ℕ) / 2 ^ m) ω - B (i / 2 ^ m) ω| ≤ 2 * u m := by
  haveI : IsProbabilityMeasure P := hB.isGaussianProcess.isProbabilityMeasure
  have h1 := borel_cantelli (P := P) (A := fun m => ⋃ i ∈ Finset.range (2 ^ m), {ω | 2 * u m ≤ |B (i / 2 ^ m + 1 / 2 ^ m) ω - B (i / 2 ^ m) ω|})
    (b := fun m => 2 * (1 / 2) ^ m) (summable_geometric_two.mul_left 2) (.of_forall fun m => by
      refine (measureReal_biUnion_finset_le _ _).trans ?_
      have h2 : ∀ i ∈ Finset.range (2 ^ m), P.real {ω | 2 * u m ≤ |B (i / 2 ^ m + 1 / 2 ^ m) ω - B (i / 2 ^ m) ω|} ≤ 2 * (1 / 4) ^ m := fun i _ => by
        refine (incr_tail hB _ _ (by have := u_nonneg m; positivity)).trans ?_
        have h3 : -(2 * u m) ^ 2 / (2 * ((1 / 2 ^ m : ℝ≥0) : ℝ)) = m * (-2) := by
          rw [mul_pow, u, Real.sq_sqrt (by positivity)]; push_cast; field_simp
        rw [h3, Real.exp_nat_mul]
        have h4 : Real.exp (-2) ≤ 1 / 4 := by
          have h5 : (2 : ℝ) ≤ Real.exp 1 := by have := Real.exp_one_gt_d9; linarith
          have h6 : (4 : ℝ) ≤ Real.exp 2 := by
            rw [show (2 : ℝ) = 1 + 1 by norm_num, Real.exp_add]; nlinarith
          rw [Real.exp_neg, ← one_div]; exact one_div_le_one_div_of_le (by norm_num) h6
        gcongr
      refine (Finset.sum_le_sum h2).trans (le_of_eq ?_)
      rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]; push_cast
      rw [show (1 / 4 : ℝ) = 1 / 2 * (1 / 2) by norm_num, mul_pow, one_div_pow]; field_simp)
  filter_upwards [h1] with ω hω
  filter_upwards [hω] with m hm i hi
  simp only [mem_iUnion, not_exists, Finset.mem_range, mem_ofPred_eq, not_le] at hm
  have h2 := (hm i hi).le
  rwa [← add_div, ← Nat.cast_add_one] at h2

theorem ae_grid (hB : IsPreBrownianReal B P) {ε : ℝ} (hε : 0 < ε) (r : ℕ) :
    ∀ᵐ ω ∂P, ∀ᶠ p : ℕ in atTop, ∀ i ≤ 2 ^ (p + r), ∀ d ≤ 2 ^ (r + 1),
      |B ((i + d : ℕ) / 2 ^ (p + r)) ω - B (i / 2 ^ (p + r)) ω| ≤ (1 + ε) * g (d / 2 ^ (p + r)) := by
  haveI : IsProbabilityMeasure P := hB.isGaussianProcess.isProbabilityMeasure
  set q : ℝ := (1 + ε) ^ 2 with hq
  have hq1 : 1 < q := by rw [hq]; nlinarith
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hg0 (x : ℝ) : 0 ≤ g x := Real.sqrt_nonneg _
  -- a single increment
  have hone (p : ℕ) (hp : 1 ≤ p) (i d : ℕ) (hd : d ≤ 2 ^ (r + 1)) :
      P.real {ω | (1 + ε) * g (d / 2 ^ (p + r)) < |B (i / 2 ^ (p + r) + d / 2 ^ (p + r)) ω - B (i / 2 ^ (p + r)) ω|} ≤
        2 * Real.exp (-(q * ((p - 1) * Real.log 2))) := by
    rcases Nat.eq_zero_or_pos d with rfl | hd0
    · have : {ω | (1 + ε) * g ((0 : ℕ) / 2 ^ (p + r)) < |B (i / 2 ^ (p + r) + (0 : ℕ) / 2 ^ (p + r)) ω - B (i / 2 ^ (p + r)) ω|} = ∅ := by
        refine eq_empty_of_forall_notMem fun ω hω => ?_
        have hω' : (1 + ε) * g ((0 : ℕ) / 2 ^ (p + r)) < |B (i / 2 ^ (p + r) + (0 : ℕ) / 2 ^ (p + r)) ω - B (i / 2 ^ (p + r)) ω| := hω
        have h1 := hg0 ((0 : ℕ) / 2 ^ (p + r))
        simp only [Nat.cast_zero, zero_div, add_zero, sub_self, abs_zero] at hω' h1
        nlinarith
      rw [this, measureReal_empty]; positivity
    have hδ0 : (0 : ℝ) < d / 2 ^ (p + r) := by have : (0 : ℝ) < d := by exact_mod_cast hd0
                                               positivity
    have hδ1 : (d : ℝ) / 2 ^ (p + r) ≤ 2 / 2 ^ p := by
      have : (d : ℝ) ≤ 2 ^ (r + 1) := by exact_mod_cast hd
      rw [div_le_div_iff₀ (by positivity) (by positivity), pow_add]
      calc (d : ℝ) * 2 ^ p ≤ 2 ^ (r + 1) * 2 ^ p := by gcongr
        _ = _ := by ring
    have hlog : (p - 1) * Real.log 2 ≤ Real.log (1 / (d / 2 ^ (p + r))) := by
      have h1 : Real.log (2 ^ p / 2) ≤ Real.log (1 / (d / 2 ^ (p + r))) := by
        refine Real.log_le_log (by positivity) ?_
        rw [← one_div_div]; exact one_div_le_one_div_of_le hδ0 hδ1
      rwa [Real.log_div (by positivity) two_ne_zero, Real.log_pow, ← sub_one_mul] at h1
    have hp' : (1 : ℝ) ≤ p := by exact_mod_cast hp
    have hlog0 : 0 ≤ Real.log (1 / (d / 2 ^ (p + r))) := le_trans (mul_nonneg (by linarith) hl.le) hlog
    refine (measureReal_mono (ofPred_subset_ofPred.2 fun ω hω => le_of_lt hω)).trans ((incr_tail hB (i / 2 ^ (p + r)) (d / 2 ^ (p + r))
      (a := (1 + ε) * g (d / 2 ^ (p + r))) (mul_nonneg (by linarith) (hg0 _))).trans ?_)
    have h3 : -((1 + ε) * g (d / 2 ^ (p + r))) ^ 2 / (2 * ((d / 2 ^ (p + r) : ℝ≥0) : ℝ)) = -(q * Real.log (1 / (d / 2 ^ (p + r)))) := by
      have e : ((d / 2 ^ (p + r) : ℝ≥0) : ℝ) = d / 2 ^ (p + r) := by push_cast; rfl
      rw [e, mul_pow, ← hq, g, Real.sq_sqrt (by positivity)]
      generalize Real.log (1 / (d / 2 ^ (p + r))) = L
      field_simp
    rw [h3]
    gcongr
  -- the union bound
  set c : ℝ := ((2 ^ r + 1) * (2 ^ (r + 1) + 1)) * (2 * Real.exp (q * Real.log 2)) with hc
  have hρ1 : 2 * Real.exp (-(q * Real.log 2)) < 1 := by
    have : 2 * Real.exp (-(q * Real.log 2)) = Real.exp (Real.log 2 * (1 - q)) := by
      nth_rw 1 [← Real.exp_log (two_pos : (0 : ℝ) < 2)]; rw [← Real.exp_add]; congr 1; ring
    rw [this]; exact Real.exp_lt_one_iff.2 (by nlinarith)
  have h1 := borel_cantelli (P := P) (A := fun p => ⋃ i ∈ Finset.range (2 ^ (p + r) + 1), ⋃ d ∈ Finset.range (2 ^ (r + 1) + 1),
      {ω | (1 + ε) * g (d / 2 ^ (p + r)) < |B (i / 2 ^ (p + r) + d / 2 ^ (p + r)) ω - B (i / 2 ^ (p + r)) ω|})
    (b := fun p => c * (2 * Real.exp (-(q * Real.log 2))) ^ p) ((summable_geometric_of_lt_one (by positivity) hρ1).mul_left c) (by
      filter_upwards [eventually_ge_atTop 1] with p hp
      refine (measureReal_biUnion_finset_le _ _).trans ?_
      have h2 : ∀ i ∈ Finset.range (2 ^ (p + r) + 1), P.real (⋃ d ∈ Finset.range (2 ^ (r + 1) + 1),
          {ω | (1 + ε) * g (d / 2 ^ (p + r)) < |B (i / 2 ^ (p + r) + d / 2 ^ (p + r)) ω - B (i / 2 ^ (p + r)) ω|}) ≤
          (2 ^ (r + 1) + 1) * (2 * Real.exp (-(q * ((p - 1) * Real.log 2)))) := fun i _ => by
        refine (measureReal_biUnion_finset_le _ _).trans ((Finset.sum_le_sum fun d hd => hone p hp i d
          (Nat.lt_succ_iff.1 (Finset.mem_range.1 hd))).trans (le_of_eq ?_))
        rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]; push_cast; rfl
      refine (Finset.sum_le_sum h2).trans ?_
      rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
      have h3 : ((2 ^ (p + r) + 1 : ℕ) : ℝ) ≤ 2 ^ p * (2 ^ r + 1) := by
        have : (1 : ℝ) ≤ 2 ^ p := one_le_pow₀ (by norm_num)
        push_cast; rw [pow_add]; linarith
      have h4 : Real.exp (-(q * ((p - 1) * Real.log 2))) = Real.exp (q * Real.log 2) * Real.exp (-(q * Real.log 2)) ^ p := by
        rw [← Real.exp_nat_mul, ← Real.exp_add]; congr 1; ring
      refine (mul_le_mul_of_nonneg_right h3 (by positivity)).trans (le_of_eq ?_)
      rw [h4, hc, mul_pow]; ring)
  filter_upwards [h1] with ω hω
  filter_upwards [hω] with p hp i hi d hd
  simp only [mem_iUnion, not_exists, Finset.mem_range, mem_ofPred_eq, not_lt] at hp
  have h2 := hp i (Nat.lt_succ_iff.2 hi) d (Nat.lt_succ_iff.2 hd)
  rwa [← add_div, ← Nat.cast_add] at h2

theorem tendsto_lower {δ : ℝ} (hδ : δ ∈ Ioo (0 : ℝ) 1) : ∀ᶠ n : ℕ in atTop,
    (n : ℝ) ≤ 2 ^ n * ((√(2 * Real.pi))⁻¹ * Real.exp (-((1 - δ) * √(2 * (n * Real.log 2)) + 1) ^ 2 / 2)) := by
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  set κ : ℝ := Real.log 2 * (1 - (1 - δ) ^ 2) with hκ
  have hκ0 : 0 < κ := mul_pos hl (by nlinarith [hδ.1, hδ.2])
  have h1 : Tendsto (fun n : ℕ => κ / 2 * √n) atTop atTop :=
    (Real.tendsto_sqrt_atTop.comp tendsto_natCast_atTop_atTop).const_mul_atTop (by positivity)
  have h2 : Tendsto (fun n : ℕ => (κ / 2 * (n : ℝ)) ^ 1 * Real.exp (-(κ / 2 * (n : ℝ)))) atTop (𝓝 0) :=
    (Real.tendsto_pow_mul_exp_neg_atTop_nhds_zero 1).comp (tendsto_natCast_atTop_atTop.const_mul_atTop (by positivity))
  set c0 : ℝ := (√(2 * Real.pi))⁻¹ * Real.exp (-1 / 2) with hc0
  have hc0' : 0 < c0 := by positivity
  filter_upwards [h1.eventually_ge_atTop ((1 - δ) * √(2 * Real.log 2)), h2.eventually (gt_mem_nhds (show 0 < κ / 2 * c0 by positivity))]
    with n h3 h4
  have hn0 : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  have e1 : √(2 * (n * Real.log 2)) = √n * √(2 * Real.log 2) := by rw [← Real.sqrt_mul hn0]; congr 1; ring
  have e2 : √(2 * (n * Real.log 2)) ^ 2 = 2 * (n * Real.log 2) := Real.sq_sqrt (by positivity)
  have e3 : √(n : ℝ) * √n = n := Real.mul_self_sqrt hn0
  have h5 : (1 - δ) * √(2 * (n * Real.log 2)) ≤ κ / 2 * n := by
    rw [e1]
    have := mul_le_mul_of_nonneg_left h3 (Real.sqrt_nonneg (n : ℝ))
    calc _ = √(n : ℝ) * ((1 - δ) * √(2 * Real.log 2)) := by ring
      _ ≤ _ := this
      _ = κ / 2 * (√(n : ℝ) * √n) := by ring
      _ = _ := by rw [e3]
  have h6 : κ / 2 * n - 1 / 2 ≤ n * Real.log 2 + -((1 - δ) * √(2 * (n * Real.log 2)) + 1) ^ 2 / 2 := by
    have : ((1 - δ) * √(2 * (n * Real.log 2)) + 1) ^ 2 = (1 - δ) ^ 2 * (2 * (n * Real.log 2)) + 2 * ((1 - δ) * √(2 * (n * Real.log 2))) + 1 := by
      linear_combination (1 - δ) ^ 2 * e2
    rw [this]
    have e4 : κ * n = n * Real.log 2 - (1 - δ) ^ 2 * (n * Real.log 2) := by rw [hκ]; ring
    linarith
  have h7 : (2 : ℝ) ^ n = Real.exp (n * Real.log 2) := by rw [Real.exp_nat_mul, Real.exp_log two_pos]
  have h8 : c0 * Real.exp (κ / 2 * n) ≤ 2 ^ n * ((√(2 * Real.pi))⁻¹ * Real.exp (-((1 - δ) * √(2 * (n * Real.log 2)) + 1) ^ 2 / 2)) := by
    rw [h7, mul_left_comm, ← Real.exp_add, hc0, mul_assoc, ← Real.exp_add]
    refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 ?_) (by positivity)
    linarith
  refine le_trans ?_ h8
  rw [pow_one, Real.exp_neg, ← div_eq_mul_inv, div_lt_iff₀ (Real.exp_pos _)] at h4
  have h9 : κ / 2 * n ≤ κ / 2 * (c0 * Real.exp (κ / 2 * n)) := by linarith
  exact le_of_mul_le_mul_left h9 (by positivity)

theorem ae_lower (hB : IsPreBrownianReal B P) {δ : ℝ} (hδ : δ ∈ Ioo (0 : ℝ) 1) :
    ∀ᵐ ω ∂P, ∀ᶠ n : ℕ in atTop, ∃ k < 2 ^ n, (1 - δ) * g (1 / 2 ^ n) < B ((k + 1 : ℕ) / 2 ^ n) ω - B (k / 2 ^ n) ω := by
  haveI : IsProbabilityMeasure P := hB.isGaussianProcess.isProbabilityMeasure
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have h1 := borel_cantelli (P := P) (A := fun n => ⋂ k ∈ Finset.range (2 ^ n), (fun ω => B ((k + 1 : ℕ) / 2 ^ n) ω - B (k / 2 ^ n) ω) ⁻¹'
      Iic ((1 - δ) * g (1 / 2 ^ n))) (b := fun n => Real.exp (-1) ^ n) (summable_geometric_of_lt_one (Real.exp_pos _).le (Real.exp_lt_one_iff.2 (by norm_num))) (by
    filter_upwards [tendsto_lower hδ] with n hn
    have hmono : Monotone fun k : ℕ => (k : ℝ≥0) / 2 ^ n := fun i j hij => by dsimp only; gcongr
    have hind := hB.hasIndepIncrements.nat hmono
    have h2 := hind.measure_inter_preimage_eq_mul (Finset.range (2 ^ n)) (sets := fun _ => Iic ((1 - δ) * g (1 / 2 ^ n))) fun _ _ => measurableSet_Iic
    set ρ : ℝ := (√(2 * Real.pi))⁻¹ * Real.exp (-((1 - δ) * √(2 * (n * Real.log 2)) + 1) ^ 2 / 2) with hρ
    have h3 (k : ℕ) : P.real ((fun ω => B ((k + 1 : ℕ) / 2 ^ n) ω - B (k / 2 ^ n) ω) ⁻¹' Iic ((1 - δ) * g (1 / 2 ^ n))) ≤ Real.exp (-ρ) := by
      have h4 := incr_law hB (k / 2 ^ n) (1 / 2 ^ n)
      rw [← add_div, ← Nat.cast_add_one] at h4
      have hv : (1 / 2 ^ n : ℝ≥0) ≠ 0 := by positivity
      have h5 := gaussian_lower hv (y := (1 - δ) * √(2 * (n * Real.log 2))) (mul_nonneg (by linarith [hδ.2]) (Real.sqrt_nonneg _))
      have h6 : (1 - δ) * √(2 * (n * Real.log 2)) * √((1 / 2 ^ n : ℝ≥0) : ℝ) = (1 - δ) * g (1 / 2 ^ n) := by
        rw [mul_assoc, ← Real.sqrt_mul (by positivity), g]
        congr 2
        push_cast; rw [one_div_one_div, Real.log_pow]; ring
      rw [h6] at h5
      rw [← map_measureReal_apply_of_aemeasurable h4.aemeasurable measurableSet_Iic, h4.map_eq, ← compl_Ioi, measureReal_compl measurableSet_Ioi,
        probReal_univ]
      have := Real.add_one_le_exp (-ρ)
      linarith
    have h4 : P.real (⋂ k ∈ Finset.range (2 ^ n), (fun ω => B ((k + 1 : ℕ) / 2 ^ n) ω - B (k / 2 ^ n) ω) ⁻¹' Iic ((1 - δ) * g (1 / 2 ^ n))) =
        ∏ k ∈ Finset.range (2 ^ n), P.real ((fun ω => B ((k + 1 : ℕ) / 2 ^ n) ω - B (k / 2 ^ n) ω) ⁻¹' Iic ((1 - δ) * g (1 / 2 ^ n))) := by
      rw [measureReal_def, h2, ENNReal.toReal_prod]; rfl
    rw [h4]
    refine (Finset.prod_le_prod₀ (fun _ _ => measureReal_nonneg) fun k _ => h3 k).trans ?_
    rw [Finset.prod_const, Finset.card_range, ← Real.exp_nat_mul, ← Real.exp_nat_mul]
    refine Real.exp_le_exp.2 ?_
    push_cast; linarith)
  filter_upwards [h1] with ω hω
  filter_upwards [hω] with n hn
  simp only [mem_iInter, not_forall, Finset.mem_range, mem_preimage, mem_Iic, not_le, exists_prop] at hn
  exact hn

/-- Q6711207, **Lévy's modulus of continuity theorem**: for a Brownian motion `B`, almost surely
`limsup_{h → 0+} sup_{0 ≤ t ≤ 1 - h} |B(t + h) - B(t)| / (2 h log (1 / h))^{1/2} = 1`. The supremum and the upper limit are taken in `[0, ∞]`. -/
theorem levy_modulus (hB : IsBrownianReal B P) : ∀ᵐ ω ∂P,
    limsup (fun h : ℝ≥0 => ⨆ t : ℝ≥0, ⨆ _ : t + h ≤ 1, ENNReal.ofReal (|B (t + h) ω - B t ω| / √(2 * h * Real.log (1 / h)))) (𝓝[>] 0) = 1 := by
  have hr (k : ℕ) : ∃ r : ℕ, 1 ≤ r ∧ (1 + 1 / ((k : ℝ) + 1)) * √(1 + 2 * (1 / 2) ^ r) + 40 * √((1 / 2) ^ r) < 1 + 2 * (1 / ((k : ℝ) + 1)) := by
    have h1 : Tendsto (fun r : ℕ => ((1 : ℝ) / 2) ^ r) atTop (𝓝 0) := tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
    have h2 : Tendsto (fun r : ℕ => (1 + 1 / ((k : ℝ) + 1)) * √(1 + 2 * (1 / 2) ^ r) + 40 * √((1 / 2) ^ r)) atTop
        (𝓝 ((1 + 1 / ((k : ℝ) + 1)) * √(1 + 2 * 0) + 40 * √0)) :=
      (((h1.const_mul 2).const_add 1).sqrt.const_mul _).add (h1.sqrt.const_mul 40)
    have h3 : (1 + 1 / ((k : ℝ) + 1)) * √(1 + 2 * 0) + 40 * √0 < 1 + 2 * (1 / ((k : ℝ) + 1)) := by
      have : (0 : ℝ) < 1 / ((k : ℝ) + 1) := by positivity
      simp only [mul_zero, add_zero, Real.sqrt_one, Real.sqrt_zero, mul_one]; linarith
    obtain ⟨r, h4, h5⟩ := ((eventually_ge_atTop 1).and (h2.eventually (gt_mem_nhds h3))).exists
    exact ⟨r, h4, h5⟩
  choose r hr1 hr2 using hr
  have hk (k : ℕ) : (0 : ℝ) < 1 / ((k : ℝ) + 1) := by positivity
  have hδ (k : ℕ) : 1 / ((k : ℝ) + 2) ∈ Ioo (0 : ℝ) 1 := by
    have : (0 : ℝ) ≤ k := Nat.cast_nonneg k
    exact ⟨by positivity, by rw [div_lt_one (by positivity)]; linarith⟩
  filter_upwards [hB.cont, ae_level hB.toIsPreBrownianReal, ae_all_iff.2 fun k => ae_grid hB.toIsPreBrownianReal (hk k) (r k),
    ae_all_iff.2 fun k => ae_lower hB.toIsPreBrownianReal (hδ k)] with ω hc h1 h2 h3
  refine le_antisymm ?_ ?_
  · have hup (k : ℕ) : limsup (fun h : ℝ≥0 => ⨆ t : ℝ≥0, ⨆ _ : t + h ≤ 1, ENNReal.ofReal (|B (t + h) ω - B t ω| /
        √(2 * h * Real.log (1 / h)))) (𝓝[>] 0) ≤ ENNReal.ofReal (1 + 2 * (1 / ((k : ℝ) + 1))) := by
      obtain ⟨M, hM⟩ := eventually_atTop.1 (h1.and (h2 k))
      refine limsup_le_of_le (by isBoundedDefault) ?_
      have hsmall : ∀ᶠ h : ℝ≥0 in 𝓝[>] 0, h ≤ (1 / 2) ^ (M + 5 + r k) := by
        filter_upwards [Ioc_mem_nhdsGT (show (0 : ℝ≥0) < (1 / 2) ^ (M + 5 + r k) by positivity)] with h hh using hh.2
      filter_upwards [hsmall, self_mem_nhdsWithin] with h hh hh0
      have hh0' : (0 : ℝ) < h := hh0
      have hh' : (h : ℝ) ≤ (1 / 2) ^ (M + 5 + r k) := by exact_mod_cast hh
      obtain ⟨p, hp1, hp2⟩ := exists_nat_pow_near_of_lt_one hh0' (hh'.trans (pow_le_one₀ (by norm_num) (by norm_num))) (by norm_num : (0 : ℝ) < 1 / 2)
        (by norm_num)
      have hp : M + 5 + r k < p + 1 := (pow_lt_pow_iff_right_of_lt_one₀ (by norm_num : (0 : ℝ) < 1 / 2) (by norm_num)).1 (hp1.trans_le hh')
      refine iSup₂_le fun t ht => ENNReal.ofReal_le_ofReal ?_
      have h4 := upper_path (f := fun t => B t ω) hc (hk k).le (hr1 k) (fun m hm => (hM m hm).1) (fun m hm => (hM m hm).2) (p := p) (by omega) (by omega)
        (by omega) (by rwa [one_div_pow] at hp1) (by rwa [one_div_pow] at hp2) ht
      have h5 : 0 ≤ g h := Real.sqrt_nonneg _
      change |B (t + h) ω - B t ω| / g h ≤ _
      have h6 := hk k
      refine div_le_of_le_mul₀ h5 (by positivity) (h4.trans (mul_le_mul_of_nonneg_right (hr2 k).le h5))
    have hlim : Tendsto (fun k : ℕ => ENNReal.ofReal (1 + 2 * (1 / ((k : ℝ) + 1)))) atTop (𝓝 (ENNReal.ofReal (1 + 2 * 0))) :=
      ENNReal.tendsto_ofReal ((tendsto_one_div_add_atTop_nhds_zero_nat.const_mul 2).const_add 1)
    rw [mul_zero, add_zero, ENNReal.ofReal_one] at hlim
    exact ge_of_tendsto' hlim hup
  · have hlow (k : ℕ) : ENNReal.ofReal (1 - 1 / ((k : ℝ) + 2)) ≤ limsup (fun h : ℝ≥0 => ⨆ t : ℝ≥0, ⨆ _ : t + h ≤ 1,
        ENNReal.ofReal (|B (t + h) ω - B t ω| / √(2 * h * Real.log (1 / h)))) (𝓝[>] 0) := by
      have hseq : Tendsto (fun n : ℕ => (1 : ℝ≥0) / 2 ^ n) atTop (𝓝[>] 0) := by
        refine tendsto_nhdsWithin_iff.2 ⟨?_, .of_forall fun n => by rw [mem_Ioi]; positivity⟩
        rw [← NNReal.tendsto_coe]
        have := tendsto_pow_atTop_nhds_zero_of_lt_one (r := (1 / 2 : ℝ)) (by norm_num) (by norm_num)
        refine this.congr fun n => ?_
        push_cast; rw [one_div_pow]
      refine le_limsup_of_frequently_le (hseq.frequently (Eventually.frequently ?_)) (by isBoundedDefault)
      filter_upwards [h3 k, eventually_ge_atTop 1] with n hn hn1
      obtain ⟨i, hi, h4⟩ := hn
      have hi' : (i : ℝ≥0) / 2 ^ n + 1 / 2 ^ n ≤ 1 := by
        rw [← add_div, div_le_one (by positivity)]; exact_mod_cast hi
      refine le_trans ?_ (le_iSup₂ (f := fun (t : ℝ≥0) (_ : t + 1 / 2 ^ n ≤ 1) =>
        ENNReal.ofReal (|B (t + 1 / 2 ^ n) ω - B t ω| / √(2 * ((1 / 2 ^ n : ℝ≥0) : ℝ) * Real.log (1 / ((1 / 2 ^ n : ℝ≥0) : ℝ))))) (i / 2 ^ n) hi')
      refine ENNReal.ofReal_le_ofReal ?_
      have e1 : ((1 / 2 ^ n : ℝ≥0) : ℝ) = 1 / 2 ^ n := by push_cast; rfl
      have hg : 0 < g (1 / 2 ^ n) := by
        refine Real.sqrt_pos.2 (mul_pos (by positivity) (Real.log_pos ?_))
        rw [one_div_one_div]; exact one_lt_pow₀ (by norm_num) (by omega)
      rw [e1]
      change _ ≤ _ / g (1 / 2 ^ n)
      rw [le_div_iff₀ hg, ← add_div, ← Nat.cast_add_one]
      exact h4.le.trans (le_abs_self _)
    have h0 : Tendsto (fun k : ℕ => 1 / ((k : ℝ) + 2)) atTop (𝓝 0) := by
      have := (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)).comp (tendsto_add_atTop_nat 1)
      refine this.congr fun k => ?_
      simp only [Function.comp_apply]; push_cast; ring
    have hlim : Tendsto (fun k : ℕ => ENNReal.ofReal (1 - 1 / ((k : ℝ) + 2))) atTop (𝓝 (ENNReal.ofReal (1 - 0))) :=
      ENNReal.tendsto_ofReal (h0.const_sub 1)
    rw [sub_zero, ENNReal.ofReal_one] at hlim
    exact le_of_tendsto' hlim hlow

end

end Thousand.LevyModulus
