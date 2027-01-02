import Mathlib.Probability.Moments.Tilted
import Mathlib.Probability.Moments.MGFAnalytic
import Mathlib.Probability.IdentDistrib
import Mathlib.Analysis.SpecialFunctions.Log.ENNRealLogExp
import Mathlib.Tactic

/-!
# Cramér's theorem on large deviations
-/

open MeasureTheory ProbabilityTheory Filter Topology Set
open scoped ENNReal

namespace Thousand.Cramer

variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P] {X : ℕ → Ω → ℝ}

/-- The rate function: the Legendre transform `sup_t (t x - Λ t)` of the logarithmic moment generating
function `Λ t = log E exp (t X)`, with values in `(-∞, ∞]`. -/
noncomputable def rate (X : Ω → ℝ) (P : Measure Ω) (x : ℝ) : EReal :=
  ⨆ t : ℝ, ((t * x - cgf X P t : ℝ) : EReal)

theorem mul_log_le {c : ℝ} (hc : 0 ≤ c) {p : ℝ≥0∞} {b : ℝ} (h : p ≤ ENNReal.ofReal (Real.exp b)) :
    (c : EReal) * ENNReal.log p ≤ ((c * b : ℝ) : EReal) := by
  have h1 := ENNReal.log_monotone h
  rw [ENNReal.log_ofReal_of_pos (Real.exp_pos b), Real.log_exp] at h1
  rw [EReal.coe_mul]
  exact mul_le_mul_of_nonneg_left h1 (by exact_mod_cast hc)

theorem le_mul_log {c : ℝ} (hc : 0 ≤ c) {p : ℝ≥0∞} {b : ℝ} (h : ENNReal.ofReal (Real.exp b) ≤ p) :
    ((c * b : ℝ) : EReal) ≤ (c : EReal) * ENNReal.log p := by
  have h1 := ENNReal.log_monotone h
  rw [ENNReal.log_ofReal_of_pos (Real.exp_pos b), Real.log_exp] at h1
  rw [EReal.coe_mul]
  exact mul_le_mul_of_nonneg_left h1 (by exact_mod_cast hc)

section One

variable {Y : Ω → ℝ} (hexp : ∀ t, Integrable (fun ω => Real.exp (t * Y ω)) P)
include hexp

theorem mem_interior (t : ℝ) : t ∈ interior (integrableExpSet Y P) := by
  have : integrableExpSet Y P = univ := eq_univ_of_forall hexp
  simp [this]

theorem mul_mean_le_cgf (t : ℝ) : t * ∫ ω, Y ω ∂P ≤ cgf Y P t := by
  have hY : Integrable Y P := by
    simpa using (integrable_pow_of_mem_interior_integrableExpSet (mem_interior hexp 0) 1)
  set m := ∫ ω, Y ω ∂P with hm
  have h1 : 1 ≤ ∫ ω, Real.exp (t * Y ω) * Real.exp (-(t * m)) ∂P := by
    calc (1 : ℝ) = ∫ ω, (t * Y ω - t * m + 1) ∂P := by
          have h3 : Integrable (fun ω => t * Y ω - t * m) P := (hY.const_mul t).sub (integrable_const _)
          rw [integral_add h3 (integrable_const _), integral_sub (hY.const_mul t) (integrable_const _), integral_const_mul]
          simp [hm]
      _ ≤ _ := integral_mono (((hY.const_mul t).sub (integrable_const _)).add (integrable_const _))
          ((hexp t).mul_const _) fun ω => by
            simp only [← Real.exp_add]; exact Real.add_one_le_exp _
  rw [integral_mul_const] at h1
  have h2 : Real.exp (t * m) ≤ mgf Y P t := by
    have := mul_le_mul_of_nonneg_right h1 (Real.exp_pos (t * m)).le
    rwa [one_mul, mul_assoc, ← Real.exp_add, neg_add_cancel, Real.exp_zero, mul_one] at this
  rw [cgf, Real.le_log_iff_exp_le (mgf_pos (hexp t))]
  exact h2

end One

section Sum

variable (hm : ∀ n, Measurable (X n)) (hi : iIndepFun X P) (hd : ∀ n, IdentDistrib (X n) (X 0) P P)
  (hexp : ∀ t, Integrable (fun ω => Real.exp (t * X 0 ω)) P)
include hm hi hd hexp

theorem integrable_exp_sum (n : ℕ) (t : ℝ) :
    Integrable (fun ω => Real.exp (t * (∑ i ∈ Finset.range n, X i) ω)) P :=
  hi.integrable_exp_mul_sum hm fun i _ =>
    ((hd i).comp (u := fun x => Real.exp (t * x)) (by fun_prop)).integrable_iff.2 (hexp t)

theorem cgf_sum_eq (n : ℕ) : cgf (∑ i ∈ Finset.range n, X i) P = fun t => n * cgf (X 0) P t := by
  ext t
  rw [hi.cgf_sum hm fun i _ =>
    ((hd i).comp (u := fun x => Real.exp (t * x)) (by fun_prop)).integrable_iff.2 (hexp t)]
  have (i : ℕ) : cgf (X i) P t = cgf (X 0) P t := by
    rw [cgf, cgf, mgf_congr_identDistrib (hd i)]
  simp [this]

/-- The Chernoff bound, for all real `t`. -/
theorem upper {x : ℝ} (hx : ∫ ω, X 0 ω ∂P < x) {n : ℕ} (hn : 0 < n) (t : ℝ) :
    (((n : ℝ)⁻¹ : ℝ) : EReal) * ENNReal.log (P {ω | n * x ≤ ∑ i ∈ Finset.range n, X i ω}) ≤
      ((-(t * x - cgf (X 0) P t) : ℝ) : EReal) := by
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  rcases le_total 0 t with ht | ht
  · have h := measure_ge_le_exp_cgf (μ := P) (X := ∑ i ∈ Finset.range n, X i) (n * x) ht
      (integrable_exp_sum hm hi hd hexp n t)
    rw [cgf_sum_eq hm hi hd hexp] at h
    simp only [Finset.sum_apply] at h
    refine (mul_log_le (by positivity) (ENNReal.le_ofReal_iff_toReal_le (measure_ne_top _ _)
      (Real.exp_pos _).le |>.2 h)).trans (EReal.coe_le_coe_iff.2 (le_of_eq ?_))
    field_simp; ring
  · have h0 : P {ω | n * x ≤ ∑ i ∈ Finset.range n, X i ω} ≤ ENNReal.ofReal (Real.exp 0) := by
      simpa using prob_le_one
    refine (mul_log_le (by positivity) h0).trans (EReal.coe_le_coe_iff.2 ?_)
    have := mul_mean_le_cgf hexp t
    nlinarith

/-- Lower bound by exponential tilting: if `Λ' t = x + δ` with `t ≥ 0`, then the limit inferior is at
least `-(t x - Λ t) - 2 t δ`. -/
theorem lower {x t δ ε : ℝ} (ht : 0 ≤ t) (hδ : 0 < δ) (hε : 0 < ε)
    (hder : deriv (cgf (X 0) P) t = x + δ) :
    ∀ᶠ n : ℕ in atTop, ((-(t * x - cgf (X 0) P t) - 2 * t * δ - ε : ℝ) : EReal) ≤
      (((n : ℝ)⁻¹ : ℝ) : EReal) * ENNReal.log (P {ω | n * x ≤ ∑ i ∈ Finset.range n, X i ω}) := by
  set Λ := cgf (X 0) P with hΛ
  set V := iteratedDeriv 2 Λ t with hV
  have h1 : Tendsto (fun n : ℕ => V / δ ^ 2 / n) atTop (𝓝 0) := tendsto_const_div_atTop_nhds_zero_nat _
  have h2 : Tendsto (fun n : ℕ => Real.log 2 / n) atTop (𝓝 0) := tendsto_const_div_atTop_nhds_zero_nat _
  filter_upwards [eventually_gt_atTop 0, h1.eventually_le_const (show (0 : ℝ) < 1 / 2 by norm_num),
    h2.eventually_le_const hε] with n hn h3 h4
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  set S : Ω → ℝ := ∑ i ∈ Finset.range n, X i with hS
  have hSm : Measurable S := by fun_prop
  have hSe := integrable_exp_sum hm hi hd hexp n
  have hint := mem_interior hSe t
  have hc := cgf_sum_eq hm hi hd hexp n
  let Q := P.tilted (t * S ·)
  have hQ : IsProbabilityMeasure Q := isProbabilityMeasure_tilted (hSe t)
  have hmean : ∫ ω, S ω ∂Q = n * (x + δ) := by
    rw [integral_tilted_mul_self hint, hc, deriv_const_mul_field, hder]
  have hvar : Var[S; Q] = n * V := by
    rw [variance_tilted_mul hint, hc, iteratedDeriv_const_mul_field]
  have hS2 : MemLp S 2 Q := memLp_tilted_mul hint 2
  let A : Set Ω := {ω | |S ω - n * (x + δ)| < n * δ}
  have hAm : MeasurableSet A := measurableSet_lt (by fun_prop) measurable_const
  have hQA : 1 / 2 ≤ Q A := by
    have h5 := meas_ge_le_variance_div_sq hS2 (c := n * δ) (by positivity)
    rw [hmean, hvar] at h5
    have h6 : ENNReal.ofReal (n * V / (n * δ) ^ 2) ≤ 1 / 2 := by
      rw [show (1 / 2 : ℝ≥0∞) = ENNReal.ofReal (1 / 2) by
        rw [ENNReal.ofReal_div_of_pos two_pos]; simp]
      refine ENNReal.ofReal_le_ofReal (le_trans (le_of_eq ?_) h3)
      field_simp
    have h7 : Aᶜ = {ω | n * δ ≤ |S ω - n * (x + δ)|} := by ext ω; simp [A]
    have h8 := prob_add_prob_compl (μ := Q) hAm
    rw [h7] at h8
    have h9 : Q {ω | n * δ ≤ |S ω - n * (x + δ)|} ≤ 1 / 2 := h5.trans h6
    by_contra hcon
    rw [not_le] at hcon
    have := ENNReal.add_lt_add_of_lt_of_le (ne_top_of_le_ne_top (by simp) h9) hcon h9
    rw [h8] at this
    simp [ENNReal.inv_two_add_inv_two] at this
  have hQle : Q A ≤ ENNReal.ofReal (Real.exp (t * (n * (x + 2 * δ)) - n * Λ t)) * P A := by
    rw [tilted_mul_apply_cgf' hAm (hSe t), hc, ← setLIntegral_const]
    refine setLIntegral_mono measurable_const fun ω hω => ?_
    refine ENNReal.ofReal_le_ofReal (Real.exp_le_exp.2 ?_)
    have h5 : S ω ≤ n * (x + 2 * δ) := by
      have hω' : |S ω - n * (x + δ)| < n * δ := hω
      have := (abs_lt.1 hω').2; linarith
    gcongr
  have hsub : P A ≤ P {ω | n * x ≤ ∑ i ∈ Finset.range n, X i ω} := by
    refine measure_mono fun ω hω => ?_
    have hω' : |S ω - n * (x + δ)| < n * δ := hω
    have h5 := (abs_lt.1 hω').1
    have h6 : S ω = ∑ i ∈ Finset.range n, X i ω := by simp [S]
    show n * x ≤ ∑ i ∈ Finset.range n, X i ω
    rw [← h6]; linarith
  have hfin : ENNReal.ofReal (Real.exp (-(t * (n * (x + 2 * δ)) - n * Λ t) - Real.log 2)) ≤
      P {ω | n * x ≤ ∑ i ∈ Finset.range n, X i ω} := by
    refine le_trans ?_ hsub
    have h5 := hQA.trans hQle
    set E := t * (n * (x + 2 * δ)) - n * Λ t
    calc _ = ENNReal.ofReal (Real.exp (-E)) * (1 / 2) := by
          rw [Real.exp_sub, Real.exp_log two_pos, ENNReal.ofReal_div_of_pos two_pos]
          simp [div_eq_mul_inv]
      _ ≤ ENNReal.ofReal (Real.exp (-E)) * (ENNReal.ofReal (Real.exp E) * P A) := by gcongr
      _ = P A := by
          rw [← mul_assoc, ← ENNReal.ofReal_mul (Real.exp_pos _).le, ← Real.exp_add]; simp
  refine le_trans (EReal.coe_le_coe_iff.2 ?_) (le_mul_log (by positivity) hfin)
  have h5 : (n : ℝ)⁻¹ * (-(t * (n * (x + 2 * δ)) - n * Λ t) - Real.log 2) =
      -(t * x - Λ t) - 2 * t * δ - Real.log 2 / n := by field_simp; ring
  rw [h5]; linarith

/-- Q55647729, **Cramér's theorem** (large deviations): let `X 0, X 1, …` be independent, identically
distributed real random variables whose logarithmic moment generating function
`Λ t = log E exp (t X)` is finite for all real `t`. Then for every `x > E X`
`lim (1 / n) log P (X 0 + … + X (n - 1) ≥ n x) = -Λ* x`, where `Λ* x = sup_t (t x - Λ t)` is the
Legendre transform of `Λ`. Logarithms, `Λ*` and the limit take values in the extended reals; the value
`-∞` occurs if `P (X ≥ x) = 0`. -/
theorem cramer {x : ℝ} (hx : ∫ ω, X 0 ω ∂P < x) :
    Tendsto (fun n : ℕ => (((n : ℝ)⁻¹ : ℝ) : EReal) *
      ENNReal.log (P {ω | n * x ≤ ∑ i ∈ Finset.range n, X i ω})) atTop (𝓝 (-rate (X 0) P x)) := by
  set Λ := cgf (X 0) P with hΛ
  have hneg (t : ℝ) : -rate (X 0) P x ≤ ((-(t * x - Λ t) : ℝ) : EReal) := by
    rw [EReal.coe_neg, EReal.neg_le_neg_iff]
    exact le_iSup (fun t : ℝ => ((t * x - cgf (X 0) P t : ℝ) : EReal)) t
  refine tendsto_order.2 ⟨fun a ha => ?_, fun a ha => ?_⟩
  swap
  · -- upper bound
    filter_upwards [eventually_gt_atTop 0] with n hn
    refine lt_of_le_of_lt ?_ ha
    rw [EReal.le_neg]
    refine iSup_le fun t => ?_
    rw [EReal.le_neg, ← EReal.coe_neg]
    exact upper hm hi hd hexp hx hn t
  by_cases hP : P {ω | x < X 0 ω} = 0
  · -- `X ≤ x` almost surely
    have hae : ∀ᵐ ω ∂P, X 0 ω ≤ x := by
      rw [ae_iff]; simpa using hP
    set p := P {ω | x ≤ X 0 ω} with hp
    have hpm : MeasurableSet {ω | x ≤ X 0 ω} := measurableSet_le measurable_const (hm 0)
    have h1 (t : ℝ) : ((-(t * x - Λ t) : ℝ) : EReal) =
        ENNReal.log (ENNReal.ofReal (∫ ω, Real.exp (t * (X 0 ω - x)) ∂P)) := by
      have e : ∫ ω, Real.exp (t * (X 0 ω - x)) ∂P = mgf (X 0) P t * Real.exp (-(t * x)) := by
        rw [mgf, ← integral_mul_const]
        congr 1; ext ω; rw [← Real.exp_add]; ring_nf
      have hpos := mgf_pos (hexp t)
      rw [e, ENNReal.log_ofReal_of_pos (by positivity), Real.log_mul hpos.ne' (Real.exp_pos _).ne',
        Real.log_exp, hΛ, cgf]
      congr 1; ring
    have h2 : Tendsto (fun t : ℝ => ∫ ω, Real.exp (t * (X 0 ω - x)) ∂P) atTop
        (𝓝 (∫ ω, {ω | x ≤ X 0 ω}.indicator (fun _ => (1 : ℝ)) ω ∂P)) := by
      refine tendsto_integral_filter_of_dominated_convergence (fun _ => 1)
        (Eventually.of_forall fun t => ?_) ?_ (integrable_const _) ?_
      · have := hm 0
        exact (by fun_prop : Measurable fun ω => Real.exp (t * (X 0 ω - x))).aestronglyMeasurable
      · filter_upwards [eventually_ge_atTop 0] with t ht
        filter_upwards [hae] with ω hω
        rw [Real.norm_of_nonneg (Real.exp_pos _).le, Real.exp_le_one_iff]
        exact mul_nonpos_of_nonneg_of_nonpos ht (by linarith)
      · filter_upwards [hae] with ω hω
        rcases hω.lt_or_eq with h | h
        · rw [indicator_of_notMem (by simpa using h)]
          exact Real.tendsto_exp_atBot.comp (tendsto_id.atTop_mul_const_of_neg (by linarith))
        · simp [h]
    have h3 : -rate (X 0) P x ≤ ENNReal.log p := by
      have e : ENNReal.ofReal (∫ ω, {ω | x ≤ X 0 ω}.indicator (fun _ => (1 : ℝ)) ω ∂P) = p := by
        rw [integral_indicator hpm]; simp [hp]
      have h4 := ((ENNReal.continuous_log.comp ENNReal.continuous_ofReal).tendsto _).comp h2
      simp only [Function.comp_def, e] at h4
      exact ge_of_tendsto' h4 fun t => (h1 t) ▸ hneg t
    filter_upwards [eventually_gt_atTop 0] with n hn
    refine ha.trans_le (h3.trans ?_)
    have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
    have h5 : p ^ n ≤ P {ω | n * x ≤ ∑ i ∈ Finset.range n, X i ω} := by
      have h6 := hi.measure_inter_preimage_eq_mul (Finset.range n) (sets := fun _ => Ici x)
        fun _ _ => measurableSet_Ici
      have h7 (i : ℕ) : P (X i ⁻¹' Ici x) = p := (hd i).measure_mem_eq measurableSet_Ici
      simp only [h7, Finset.prod_const, Finset.card_range] at h6
      rw [← h6]
      refine measure_mono fun ω hω => ?_
      have h8 := Finset.sum_le_sum (s := Finset.range n) (f := fun _ => x) (g := fun i => X i ω)
        fun i hi => by simpa using (mem_iInter₂.1 hω i hi)
      simpa using h8
    have h6 := mul_le_mul_of_nonneg_left (ENNReal.log_monotone h5)
      (show (0 : EReal) ≤ (((n : ℝ)⁻¹ : ℝ) : EReal) by exact_mod_cast (by positivity : (0 : ℝ) ≤ (n : ℝ)⁻¹))
    refine le_trans (le_of_eq ?_) h6
    rw [ENNReal.log_pow, ← mul_assoc, ← EReal.coe_natCast, ← EReal.coe_mul, inv_mul_cancel₀ hn',
      EReal.coe_one, one_mul]
  · -- exponential tilting
    have hdiff : Differentiable ℝ Λ := fun t =>
      (analyticAt_cgf (mem_interior hexp t)).differentiableAt
    have hdc : Continuous (deriv Λ) := continuous_iff_continuousAt.2 fun t =>
      (analyticAt_cgf (mem_interior hexp t)).deriv.continuousAt
    have hd0 : deriv Λ 0 - x < 0 := by
      rw [hΛ, deriv_cgf_zero (mem_interior hexp 0)]; simpa using hx
    -- a point where the derivative of `Λ t - t x` is positive
    obtain ⟨η, hη, hη2⟩ : ∃ η > 0, P {ω | x + η ≤ X 0 ω} ≠ 0 := by
      by_contra! hcon
      refine hP ?_
      have e : {ω | x < X 0 ω} = ⋃ n : ℕ, {ω | x + 1 / ((n : ℝ) + 1) ≤ X 0 ω} := by
        ext ω
        simp only [mem_ofPred_eq, mem_iUnion]
        refine ⟨fun h => ?_, fun ⟨n, h⟩ => ?_⟩
        · obtain ⟨n, hn⟩ := exists_nat_one_div_lt (sub_pos.2 h)
          exact ⟨n, by linarith⟩
        · have : (0 : ℝ) < 1 / ((n : ℝ) + 1) := by positivity
          linarith
      rw [e]
      exact measure_iUnion_null fun n => hcon _ (by positivity)
    set q := P.real {ω | x + η ≤ X 0 ω} with hq
    have hq0 : 0 < q := ENNReal.toReal_pos hη2 (measure_ne_top _ _)
    have hgrow {t : ℝ} (ht : 0 ≤ t) : Real.log q + t * η ≤ Λ t - t * x := by
      have h1 := measure_ge_le_exp_cgf (μ := P) (X := X 0) (x + η) ht (hexp t)
      have h2 := (Real.log_le_iff_le_exp hq0).2 h1
      linarith
    obtain ⟨T, hT, hT2⟩ : ∃ T > 0, 0 < Λ T - T * x := by
      refine ⟨(|Real.log q| + 1) / η, by positivity, ?_⟩
      have := hgrow (t := (|Real.log q| + 1) / η) (by positivity)
      rw [div_mul_cancel₀ _ hη.ne'] at this
      linarith [neg_abs_le (Real.log q)]
    have hΛ0 : Λ 0 = 0 := cgf_zero
    obtain ⟨T', ⟨hT'0, hT'T⟩, hT'⟩ := exists_deriv_eq_slope (fun t => Λ t - t * x) hT
      (by have := hdiff.continuous; fun_prop) (by fun_prop)
    have hder (t : ℝ) : deriv (fun t => Λ t - t * x) t = deriv Λ t - x := by
      rw [deriv_fun_sub (hdiff t) (by fun_prop)]; simp
    rw [hder] at hT'
    have hpos' : 0 < deriv Λ T' - x := by
      rw [hT']; simp only [hΛ0]; apply div_pos <;> linarith
    obtain ⟨c, hac, hcr⟩ := EReal.lt_iff_exists_real_btwn.1 ha
    obtain ⟨r, hcr', hr⟩ := EReal.lt_iff_exists_real_btwn.1 hcr
    have hcr2 : c < r := by exact_mod_cast hcr'
    set δ := min ((deriv Λ T' - x) / 2) ((r - c) / (4 * T')) with hδ
    have hδ0 : 0 < δ := lt_min (by linarith) (div_pos (by linarith) (by linarith))
    obtain ⟨t, ⟨ht0, htT⟩, ht⟩ := intermediate_value_Icc hT'0.le (f := fun t => deriv Λ t - x)
      (by fun_prop) (show δ ∈ Icc (deriv Λ 0 - x) (deriv Λ T' - x) from
        ⟨by linarith, (min_le_left _ _).trans (by linarith)⟩)
    have hlow := lower hm hi hd hexp (x := x) ht0 hδ0 (show 0 < (r - c) / 2 by linarith)
      (by rw [← hΛ]; linarith)
    filter_upwards [hlow] with n hn
    refine hac.trans_le (le_trans (EReal.coe_le_coe_iff.2 ?_) hn)
    have h1 : r < -(t * x - Λ t) := by exact_mod_cast hr.trans_le (hneg t)
    have h2 : 2 * t * δ ≤ (r - c) / 2 := by
      calc 2 * t * δ ≤ 2 * T' * ((r - c) / (4 * T')) := by
            gcongr; exact min_le_right _ _
        _ = _ := by field_simp; ring
    linarith

end Sum

end Thousand.Cramer
