import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.DSlope
import Mathlib.Analysis.Calculus.ContDiff.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Probability.Independence.Integration
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic

/-! # The theorems of Arrow and Lind and of Holmström -/

namespace Thousand.Incentives

open Finset MeasureTheory Filter Topology

/-! ### Arrow–Lind -/

section ArrowLind

variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P]

/-- The derivative of the expected utility of `A + s Z` at `s = 0`. -/
theorem hasDerivAt_expectedUtility {U : ℝ → ℝ} (hU : ContDiff ℝ 1 U) {A Z : Ω → ℝ} (hA : Measurable A) (hZ : Measurable Z) {K : ℝ} (hAK : ∀ ω, |A ω| ≤ K)
    (hZK : ∀ ω, |Z ω| ≤ K) : HasDerivAt (fun s => ∫ ω, U (A ω + s * Z ω) ∂P) (∫ ω, deriv U (A ω) * Z ω ∂P) 0 := by
  have hc := hU.continuous_deriv le_rfl
  obtain ⟨C, hC⟩ := (isCompact_Icc (a := -(2 * K)) (b := 2 * K)).exists_bound_of_continuousOn hc.continuousOn
  have hK : ∀ ω : Ω, 0 ≤ K := fun ω => (abs_nonneg _).trans (hAK ω)
  have hmem : ∀ ω, ∀ s ∈ Metric.ball (0 : ℝ) 1, A ω + s * Z ω ∈ Set.Icc (-(2 * K)) (2 * K) := by
    intro ω s hs
    have h1 : |s| ≤ 1 := by rw [Metric.mem_ball, Real.dist_eq, sub_zero] at hs; exact hs.le
    have h2 : |s * Z ω| ≤ K := by rw [abs_mul]; nlinarith [abs_nonneg (Z ω), hZK ω, abs_nonneg s]
    have h3 := abs_le.1 (hAK ω); have h4 := abs_le.1 h2
    exact ⟨by linarith [h3.1, h4.1], by linarith [h3.2, h4.2]⟩
  have meas : ∀ s : ℝ, AEStronglyMeasurable (fun ω => U (A ω + s * Z ω)) P := fun s =>
    (hU.continuous.measurable.comp (hA.add (hZ.const_mul s))).aestronglyMeasurable
  have h := (hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := P) (F := fun s ω => U (A ω + s * Z ω)) (F' := fun s ω => deriv U (A ω + s * Z ω) * Z ω)
    (bound := fun _ => C * K) (x₀ := 0) (Metric.ball_mem_nhds 0 one_pos) (Eventually.of_forall meas) ?_ ?_ ?_ (integrable_const _) ?_).2
  · simpa using h
  · obtain ⟨D, hD⟩ := (isCompact_Icc (a := -(2 * K)) (b := 2 * K)).exists_bound_of_continuousOn hU.continuous.continuousOn
    exact Integrable.of_bound (meas 0) D (Eventually.of_forall fun ω => hD _ (hmem ω 0 (Metric.mem_ball_self one_pos)))
  · exact ((hc.measurable.comp (hA.add (hZ.const_mul 0))).mul hZ).aestronglyMeasurable
  · refine Eventually.of_forall fun ω s hs => ?_
    rw [norm_mul]
    exact mul_le_mul (hC _ (hmem ω s hs)) (hZK ω) (norm_nonneg _) ((norm_nonneg _).trans (hC _ (hmem ω s hs)))
  · refine Eventually.of_forall fun ω s _ => ?_
    have h1 := (hU.differentiable one_ne_zero (A ω + s * Z ω)).hasDerivAt
    have h2 : HasDerivAt (fun s : ℝ => A ω + s * Z ω) (Z ω) s := by simpa using ((hasDerivAt_id s).mul_const (Z ω)).const_add (A ω)
    exact h1.comp s h2

/-- Q17002391, **Arrow–Lind theorem**: a public project with the random net return `Z` is shared equally by `n` persons. Each of them has the random income `A` and the utility `U`,
with a positive continuous derivative. The cost of risk `k n` of one person is defined by indifference between the share `Z / n` and its expected
value minus `k n`. If the return does not covary with the income, in the sense `E[U'(A) Z] = E[U'(A)] E[Z]` (for example if `Z` is independent
of `A`), then the total cost of risk `n * k n` of all persons tends to zero for `n → ∞`: the government may judge the project by its expected value. -/
theorem arrow_lind {U : ℝ → ℝ} (hU : ContDiff ℝ 1 U) (hU' : ∀ x, 0 < deriv U x) {A Z : Ω → ℝ} (hA : Measurable A) (hZ : Measurable Z) {K : ℝ}
    (hAK : ∀ ω, |A ω| ≤ K) (hZK : ∀ ω, |Z ω| ≤ K) (hcov : ∫ ω, deriv U (A ω) * Z ω ∂P = (∫ ω, deriv U (A ω) ∂P) * ∫ ω, Z ω ∂P) {k : ℕ → ℝ}
    (hk : ∀ n : ℕ, 0 < n → ∫ ω, U (A ω + Z ω / n) ∂P = ∫ ω, U (A ω + ((∫ ω, Z ω ∂P) / n - k n)) ∂P) :
    Tendsto (fun n : ℕ => n * k n) atTop (𝓝 0) := by
  have hK' : ∀ ω, |A ω| ≤ max K 1 := fun ω => (hAK ω).trans (le_max_left _ _)
  have hH := hasDerivAt_expectedUtility (P := P) hU hA hZ hAK hZK
  have hG := hasDerivAt_expectedUtility (P := P) (Z := fun _ => 1) hU hA measurable_const hK' (fun _ => by simp)
  rw [hcov] at hH
  simp only [mul_one] at hG
  set z := ∫ ω, Z ω ∂P
  set D := ∫ ω, deriv U (A ω) ∂P with hDdef
  let H : ℝ → ℝ := fun s => ∫ ω, U (A ω + s * Z ω) ∂P
  let G : ℝ → ℝ := fun s => ∫ ω, U (A ω + s) ∂P
  have hHG : H 0 = G 0 := by simp [H, G]
  have bdd : ∀ {f : ℝ → ℝ}, Continuous f → ∀ s : ℝ, Integrable (fun ω => f (A ω + s)) P := by
    intro f hf s
    obtain ⟨C, hC⟩ := (isCompact_Icc (a := -K + s) (b := K + s)).exists_bound_of_continuousOn hf.continuousOn
    refine Integrable.of_bound (hf.measurable.comp (hA.add_const s)).aestronglyMeasurable C (Eventually.of_forall fun ω => hC _ ?_)
    have := abs_le.1 (hAK ω); exact ⟨by linarith [this.1], by linarith [this.2]⟩
  have hD : 0 < D := by
    have hi : Integrable (fun ω => deriv U (A ω)) P := by simpa using bdd (hU.continuous_deriv le_rfl) 0
    rw [hDdef, integral_pos_iff_support_of_nonneg (fun ω => (hU' _).le) hi]
    have : Function.support (fun ω => deriv U (A ω)) = Set.univ := Set.eq_univ_of_forall fun ω => (hU' _).ne'
    rw [this]; simp
  have hmono : Monotone G := fun s t hst => integral_mono (bdd hU.continuous s) (bdd hU.continuous t) fun ω =>
    (strictMono_of_deriv_pos hU').monotone (by linarith)
  let σ : ℕ → ℝ := fun n => z / n - k n
  have hσ : ∀ n : ℕ, 0 < n → G (σ n) = H (1 / n) := fun n hn => by
    have := hk n hn
    simp only [G, H, σ]; rw [← this]
    congr 1; funext ω; congr 2; ring
  have hinv : Tendsto (fun n : ℕ => (1 : ℝ) / n) atTop (𝓝 0) := tendsto_one_div_atTop_nhds_zero_nat
  have hGσ : Tendsto (fun n => G (σ n)) atTop (𝓝 (G 0)) := by
    rw [← hHG]
    refine (hH.continuousAt.tendsto.comp hinv).congr' ?_
    filter_upwards [eventually_gt_atTop 0] with n hn using (hσ n hn).symm
  have hdG : Tendsto (dslope G 0) (𝓝 0) (𝓝 D) := by
    have := (continuousAt_dslope_same.2 hG.differentiableAt).tendsto
    rwa [dslope_same, hG.deriv] at this
  have hdH : Tendsto (dslope H 0) (𝓝 0) (𝓝 (D * z)) := by
    have := (continuousAt_dslope_same.2 hH.differentiableAt).tendsto
    rwa [dslope_same, hH.deriv] at this
  -- the certain amounts tend to zero
  have hpos : ∀ᶠ s in 𝓝 (0 : ℝ), 0 < dslope G 0 s := hdG.eventually (lt_mem_nhds hD)
  have hσ0 : Tendsto σ atTop (𝓝 0) := by
    rw [Metric.tendsto_atTop']
    intro ε hε
    obtain ⟨η, hη, hη'⟩ := Metric.eventually_nhds_iff.1 hpos
    let c := min ε (η / 2)
    have hc : 0 < c := lt_min hε (by linarith)
    have hcη : c < η := (min_le_right _ _).trans_lt (by linarith)
    have e : ∀ s, G s - G 0 = s * dslope G 0 s := fun s => by have := sub_smul_dslope G 0 s; simpa using this.symm
    have g1 : G 0 < G c := by
      have := mul_pos hc (hη' (show dist c 0 < η by simpa [abs_of_pos hc] using hcη)); rw [← e] at this; linarith
    have g2 : G (-c) < G 0 := by
      have := mul_pos hc (hη' (show dist (-c) 0 < η by simpa [abs_of_pos hc] using hcη))
      have h3 := e (-c); linarith
    obtain ⟨n, hn⟩ := eventually_atTop.1 ((hGσ.eventually (gt_mem_nhds g1)).and (hGσ.eventually (lt_mem_nhds g2)))
    refine ⟨n, fun m hm => ?_⟩
    obtain ⟨h1, h2⟩ := hn m hm.le
    have h3 : σ m < c := by by_contra h; exact absurd (hmono (not_lt.1 h)) (not_le.2 h1)
    have h4 : -c < σ m := by by_contra h; exact absurd (hmono (not_lt.1 h)) (not_le.2 h2)
    rw [Real.dist_eq, sub_zero]
    exact (abs_lt.2 ⟨h4, h3⟩).trans_le (min_le_left _ _)
  have hlim : Tendsto (fun n : ℕ => n * σ n) atTop (𝓝 z) := by
    have h1 : Tendsto (fun n : ℕ => dslope H 0 (1 / n) / dslope G 0 (σ n)) atTop (𝓝 (D * z / D)) :=
      (hdH.comp hinv).div (hdG.comp hσ0) hD.ne'
    rw [mul_div_cancel_left₀ _ hD.ne'] at h1
    refine h1.congr' ?_
    filter_upwards [eventually_gt_atTop 0, hσ0.eventually hpos] with n hn hp
    have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
    have e1 := sub_smul_dslope G 0 (σ n)
    have e2 := sub_smul_dslope H 0 (1 / n)
    rw [hσ n hn, ← hHG] at e1
    rw [← e1] at e2
    simp only [sub_zero, smul_eq_mul] at e2
    rw [div_eq_iff hp.ne']
    have : (n : ℝ) * (1 / n * dslope H 0 (1 / n)) = n * (σ n * dslope G 0 (σ n)) := by rw [e2]
    rw [← mul_assoc, mul_one_div_cancel hn', one_mul] at this
    rw [this]; ring
  have := (tendsto_const_nhds (x := z)).sub hlim
  rw [sub_self] at this
  refine this.congr' ?_
  filter_upwards [eventually_gt_atTop 0] with n hn
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  simp only [σ]; field_simp; ring

/-- The Arrow–Lind theorem for a return that is independent of the income. -/
theorem arrow_lind_indep {U : ℝ → ℝ} (hU : ContDiff ℝ 1 U) (hU' : ∀ x, 0 < deriv U x) {A Z : Ω → ℝ} (hA : Measurable A) (hZ : Measurable Z) {K : ℝ}
    (hAK : ∀ ω, |A ω| ≤ K) (hZK : ∀ ω, |Z ω| ≤ K) (hind : ProbabilityTheory.IndepFun A Z P) {k : ℕ → ℝ}
    (hk : ∀ n : ℕ, 0 < n → ∫ ω, U (A ω + Z ω / n) ∂P = ∫ ω, U (A ω + ((∫ ω, Z ω ∂P) / n - k n)) ∂P) :
    Tendsto (fun n : ℕ => n * k n) atTop (𝓝 0) := by
  refine arrow_lind hU hU' hA hZ hAK hZK ?_ hk
  have hm := (hU.continuous_deriv le_rfl).measurable
  exact (hind.comp hm measurable_id).integral_fun_mul_eq_mul_integral (hm.comp hA).aestronglyMeasurable hZ.aestronglyMeasurable

end ArrowLind

/-! ### Holmström -/

section Holmstrom

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The sharing rule `s` is budget balancing: the whole output is distributed among the team, whatever it is. -/
def Balanced (s : ι → ℝ → ℝ) : Prop := ∀ x, ∑ i, s i x = x

/-- The efforts `a` are a Nash equilibrium of the team with the output `x`, the sharing rule `s` and the private costs `v`: nobody gains by changing the own effort alone. Efforts are
nonnegative numbers; only the output is observed. -/
def IsNash (x : (ι → ℝ) → ℝ) (s : ι → ℝ → ℝ) (v : ι → ℝ → ℝ) (a : ι → ℝ) : Prop :=
  ∀ i, ∀ b, 0 ≤ b → s i (x (Function.update a i b)) - v i b ≤ s i (x a) - v i (a i)

/-- The efforts `a` with the payments `y` are Pareto efficient: there are no other efforts and payments out of the output that make somebody better off and nobody worse off. -/
def IsEfficient (x : (ι → ℝ) → ℝ) (v : ι → ℝ → ℝ) (a y : ι → ℝ) : Prop :=
  ¬ ∃ a' y' : ι → ℝ, (∀ i, 0 ≤ a' i) ∧ ∑ i, y' i ≤ x a' ∧ (∀ i, y i - v i (a i) ≤ y' i - v i (a' i)) ∧ ∃ i, y i - v i (a i) < y' i - v i (a' i)

/-- Q3984020, **Holmström's theorem** (moral hazard in teams): a team of at least two agents produces an output that depends on the efforts of all; it increases at a positive rate with each effort,
and efforts have private costs. No budget balancing sharing rule, differentiable or not, has a Nash equilibrium with positive efforts that is Pareto
efficient. -/
theorem holmstrom (hn : 2 ≤ Fintype.card ι) {x : (ι → ℝ) → ℝ} {s v : ι → ℝ → ℝ} {a : ι → ℝ} (ha : ∀ i, 0 < a i) {x' v' : ι → ℝ} (hx' : ∀ i, 0 < x' i)
    (hcont : ∀ i, Continuous fun b => x (Function.update a i b)) (hx : ∀ i, HasDerivAt (fun b => x (Function.update a i b)) (x' i) (a i))
    (hv : ∀ i, HasDerivAt (v i) (v' i) (a i)) (hs : Balanced s) (hN : IsNash x s v a) : ¬ IsEfficient x v a (fun i => s i (x a)) := by
  intro hE
  -- efficient efforts equate marginal product and marginal cost
  have foc : ∀ i, x' i = v' i := by
    intro i
    have hmax : IsLocalMax (fun b => x (Function.update a i b) - v i b) (a i) := by
      filter_upwards [lt_mem_nhds (ha i)] with b hb
      by_contra hlt
      push Not at hlt
      rw [Function.update_eq_self] at hlt
      refine hE ⟨Function.update a i b, fun j => if j = i then s i (x a) + (x (Function.update a i b) - x a) else s j (x a), fun j => ?_, ?_, fun j => ?_, i, ?_⟩
      · by_cases h : j = i
        · subst h; rw [Function.update_self]; exact hb.le
        · rw [Function.update_of_ne h]; exact (ha j).le
      · have h1 : ∀ j, (if j = i then s i (x a) + (x (Function.update a i b) - x a) else s j (x a)) =
            s j (x a) + if j = i then x (Function.update a i b) - x a else 0 := fun j => by by_cases h : j = i <;> simp [h]
        simp_rw [h1, sum_add_distrib, hs (x a)]
        simp
      · by_cases h : j = i
        · subst h; simp only [if_true, Function.update_self]; linarith
        · simp [h]
      · simp only [if_true, Function.update_self]; linarith
    have := hmax.hasDerivAt_eq_zero ((hx i).sub (hv i))
    linarith
  have left : ∀ {f : ℝ → ℝ} {d c : ℝ}, HasDerivAt f d c → 0 < d → ∀ᶠ b in 𝓝[<] c, f b < f c := by
    intro f d c h hd
    have h1 := (hasDerivAt_iff_tendsto_slope.1 h).eventually (lt_mem_nhds hd)
    have h2 : ∀ᶠ b in 𝓝[<] c, 0 < slope f c b := h1.filter_mono (nhdsWithin_mono _ fun b hb => ne_of_lt hb)
    filter_upwards [h2, self_mem_nhdsWithin] with b hb hbc
    rw [slope_def_field] at hb
    have hbc : b - c < 0 := sub_neg.2 hbc
    by_contra hge
    exact absurd (div_nonpos_of_nonneg_of_nonpos (sub_nonneg.2 (not_lt.1 hge)) hbc.le) (not_le.2 hb)
  -- each agent can lower the output by a small amount and saves at least three quarters of it
  have claim : ∀ i, ∀ᶠ δ in 𝓝[>] (0 : ℝ), s i (x a - δ) - s i (x a) ≤ -(3 / 4) * δ := by
    intro i
    let φ := fun b => x (Function.update a i b)
    have hφa : φ (a i) = x a := by simp only [φ]; rw [Function.update_eq_self]
    have e1 : ∀ᶠ b in 𝓝[<] (a i), φ b < φ (a i) := left (hx i) (hx' i)
    have e2 : ∀ᶠ b in 𝓝[<] (a i), v i b - 3 / 4 * φ b < v i (a i) - 3 / 4 * φ (a i) :=
      left (f := fun b => v i b - 3 / 4 * φ b) ((hv i).sub ((hx i).const_mul (3 / 4))) (by rw [← foc i]; linarith [hx' i])
    have e3 : ∀ᶠ b in 𝓝[<] (a i), 0 ≤ b := nhdsWithin_le_nhds ((lt_mem_nhds (ha i)).mono fun b hb => hb.le)
    obtain ⟨b₁, hb₁, hI⟩ := (mem_nhdsLT_iff_exists_Ioo_subset).1 (e1.and (e2.and e3))
    obtain ⟨b₀, hb₀, hb₀'⟩ := exists_between (show b₁ < a i from hb₁)
    have g := hI ⟨hb₀, hb₀'⟩
    have hδ₀ : 0 < φ (a i) - φ b₀ := sub_pos.2 g.1
    filter_upwards [Ioo_mem_nhdsGT hδ₀] with δ hδ
    obtain ⟨b, hb, hbφ⟩ := intermediate_value_Icc hb₀'.le (hcont i).continuousOn (show x a - δ ∈ Set.Icc (φ b₀) (φ (a i)) from ⟨by rw [← hφa]; linarith [hδ.2], by rw [hφa]; linarith [hδ.1]⟩)
    have hba : b < a i := lt_of_le_of_ne hb.2 (by rintro rfl; have : x a - δ = x a := hbφ.symm.trans hφa; linarith [hδ.1])
    obtain ⟨-, g2, g3⟩ := hI ⟨hb₀.trans_le hb.1, hba⟩
    have hnash := hN i b g3
    have hbφ' : φ b = x a - δ := hbφ
    rw [hbφ', hφa] at g2
    rw [show x (Function.update a i b) = x a - δ from hbφ] at hnash
    linarith
  obtain ⟨δ, h1, h2⟩ := ((eventually_all.2 claim).and self_mem_nhdsWithin).exists
  have h3 : ∑ i, (s i (x a - δ) - s i (x a)) ≤ ∑ _i : ι, -(3 / 4) * δ := sum_le_sum fun i _ => h1 i
  rw [sum_sub_distrib, hs, hs, sum_const, nsmul_eq_mul, card_univ] at h3
  have h4 : (2 : ℝ) ≤ Fintype.card ι := by exact_mod_cast hn
  have h2 : 0 < δ := h2
  nlinarith

/-- The hypotheses can be satisfied: two agents who share the sum of their efforts equally, with the costs `b ^ 2 / 2`. -/
example : IsNash (fun a : Fin 2 → ℝ => a 0 + a 1) (fun _ x => x / 2) (fun _ b => b ^ 2 / 2) (fun _ => 1 / 2) ∧ Balanced fun (_ : Fin 2) x => x / 2 := by
  refine ⟨fun i b _ => ?_, fun x => by simp; ring⟩
  fin_cases i <;> simp <;> nlinarith [sq_nonneg (b - 1 / 2)]

end Holmstrom

end Thousand.Incentives
