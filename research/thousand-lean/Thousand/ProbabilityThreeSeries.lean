import Mathlib.Probability.Martingale.Convergence
import Mathlib.Probability.BorelCantelli
import Mathlib.Probability.ConditionalExpectation
import Mathlib.Probability.Independence.CharacteristicFunction
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.TaylorExpansion
import Mathlib.MeasureTheory.Measure.LevyConvergence
import Mathlib.MeasureTheory.Function.ConvergenceInDistribution
import Mathlib.Tactic
import Thousand.ProbabilityCharFunTools

/-!
# Kolmogorov's three-series theorem
-/

open MeasureTheory ProbabilityTheory Filter Topology
open Thousand.CharFunTools
open scoped ENNReal

namespace Thousand.ThreeSeries

variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P] {X : ℕ → Ω → ℝ}

/-- The series `∑ x i` of real numbers converges (not necessarily absolutely). -/
def Converges (x : ℕ → ℝ) : Prop :=
  ∃ l, Tendsto (fun n => ∑ i ∈ Finset.range n, x i) atTop (𝓝 l)

theorem Converges.tendsto_zero {x : ℕ → ℝ} (h : Converges x) : Tendsto x atTop (𝓝 0) := by
  obtain ⟨l, hl⟩ := h
  have := ((tendsto_add_atTop_iff_nat 1).2 hl).sub hl
  simpa [Finset.sum_range_succ] using this

theorem Converges.sub {x y : ℕ → ℝ} (h : Converges x) (h' : Converges y) :
    Converges fun i => x i - y i := by
  obtain ⟨l, hl⟩ := h
  obtain ⟨m, hm⟩ := h'
  exact ⟨l - m, by simpa [Finset.sum_sub_distrib] using hl.sub hm⟩

/-- Changing finitely many terms does not affect convergence. -/
theorem Converges.congr {x y : ℕ → ℝ} (h : Converges x) (he : ∀ᶠ i in atTop, x i = y i) :
    Converges y := by
  obtain ⟨l, hl⟩ := h
  obtain ⟨N, hN⟩ := eventually_atTop.1 he
  refine ⟨l + ∑ i ∈ Finset.range N, (y i - x i), (hl.add_const _).congr' ?_⟩
  filter_upwards [eventually_ge_atTop N] with n hn
  have : ∑ i ∈ Finset.range N, (y i - x i) = ∑ i ∈ Finset.range n, (y i - x i) := by
    refine Finset.sum_subset (Finset.range_mono hn) fun i _ hi => ?_
    rw [hN i (by simpa using hi), sub_self]
  rw [this, Finset.sum_sub_distrib]; ring

/-- The truncation `x 1_{|x| ≤ A}`. -/
noncomputable def trunc (A x : ℝ) : ℝ := if |x| ≤ A then x else 0

theorem measurable_trunc (A : ℝ) : Measurable (trunc A) :=
  Measurable.ite (measurableSet_le continuous_abs.measurable measurable_const) measurable_id measurable_const

theorem abs_trunc_le {A : ℝ} (hA : 0 ≤ A) (x : ℝ) : |trunc A x| ≤ A := by
  unfold trunc; split_ifs with h
  · exact h
  · simpa using hA

/-- Khinchin–Kolmogorov: a series of independent centred variables with summable variances converges
almost surely. -/
theorem ae_converges_of_summable_variance {Z : ℕ → Ω → ℝ} (hm : ∀ i, Measurable (Z i))
    (h2 : ∀ i, MemLp (Z i) 2 P) (h0 : ∀ i, ∫ ω, Z i ω ∂P = 0) (hi : iIndepFun Z P)
    (hs : Summable fun i => Var[Z i; P]) : ∀ᵐ ω ∂P, Converges fun i => Z i ω := by
  have hsm (i : ℕ) : StronglyMeasurable (Z i) := (hm i).stronglyMeasurable
  let ℱ := Filtration.natural Z hsm
  let M : ℕ → Ω → ℝ := fun n ω => ∑ i ∈ Finset.range (n + 1), Z i ω
  have hM2 (n : ℕ) : MemLp (M n) 2 P := memLp_finsetSum _ fun i _ => h2 i
  have hadp : StronglyAdapted ℱ M := fun n =>
    Finset.stronglyMeasurable_fun_sum _ fun i hi =>
      (Filtration.stronglyAdapted_natural hsm i).mono
        (ℱ.mono (Nat.lt_succ_iff.1 (Finset.mem_range.1 hi)))
  have hmart : Martingale M ℱ P := by
    refine martingale_of_condExp_sub_eq_zero_nat hadp (fun n => (hM2 n).integrable one_le_two)
      fun n => ?_
    have e : M (n + 1) - M n = Z (n + 1) := by
      ext ω; simp [M, Finset.sum_range_succ _ (n + 1)]
    rw [e]
    have h1 := condExp_indep_eq (μ := P) (hm (n + 1)).comap_le (ℱ.le n)
      (comap_measurable (Z (n + 1))).stronglyMeasurable
      (hi.indep_comap_natural_of_lt hsm (Nat.lt_succ_self n))
    filter_upwards [h1] with ω hω
    rw [hω, h0]; rfl
  have hbdd : ∀ n, eLpNorm (M n) 1 P ≤ ENNReal.ofReal (√(∑' i, Var[Z i; P])) := by
    intro n
    refine (eLpNorm_le_eLpNorm_of_exponent_le one_le_two).trans ?_
    have hv : Var[M n; P] = ∑ i ∈ Finset.range (n + 1), Var[Z i; P] := by
      have e : M n = ∑ i ∈ Finset.range (n + 1), Z i := by ext ω; simp [M]
      rw [e]
      exact IndepFun.variance_sum (fun i _ => h2 i) fun i _ j _ hij => hi.indepFun hij
    have hmean : ∫ ω, M n ω ∂P = 0 := by
      simp only [M]
      rw [integral_finsetSum _ fun i _ => (h2 i).integrable one_le_two]; simp [h0]
    have hint : ∫ ω, M n ω ^ 2 ∂P = Var[M n; P] := by
      rw [variance_eq_integral (hM2 n).aestronglyMeasurable.aemeasurable, hmean]; simp
    rw [(hM2 n).eLpNorm_eq_integral_rpow_norm two_ne_zero ENNReal.ofNat_ne_top]
    refine ENNReal.ofReal_le_ofReal ?_
    simp only [ENNReal.toReal_ofNat, Real.rpow_ofNat, Real.norm_eq_abs, sq_abs]
    rw [hint, hv, ← one_div, ← Real.sqrt_eq_rpow]
    exact Real.sqrt_le_sqrt (hs.sum_le_tsum _ fun i _ => variance_nonneg _ _)
  have hconv := hmart.submartingale.exists_ae_tendsto_of_bdd
    ((iSup_le hbdd).trans_lt ENNReal.ofReal_lt_top)
  filter_upwards [hconv] with ω ⟨c, hc⟩
  exact ⟨c, (tendsto_add_atTop_iff_nat 1).1 hc⟩

/-- If a series of independent, centred and uniformly bounded variables converges almost surely after
adding constants, its variances are summable. -/
theorem summable_variance_of_ae_converges {Y : ℕ → Ω → ℝ} {A : ℝ} (hA : 0 < A)
    (hm : ∀ i, Measurable (Y i)) (hb : ∀ i ω, |Y i ω| ≤ A) (hi : iIndepFun Y P)
    (hc : ∀ᵐ ω ∂P, Converges fun i => Y i ω) : Summable fun i => Var[Y i; P] := by
  by_contra hns
  have hV0 (i : ℕ) : 0 ≤ Var[Y i; P] := variance_nonneg _ _
  have hdiv : Tendsto (fun n => ∑ i ∈ Finset.range n, Var[Y i; P]) atTop atTop :=
    (not_summable_iff_tendsto_nat_atTop_of_nonneg hV0).1 hns
  let S : ℕ → Ω → ℝ := fun n ω => ∑ i ∈ Finset.range n, Y i ω
  have hSm (n : ℕ) : Measurable (S n) := by fun_prop
  obtain ⟨L, hLm, hL⟩ : ∃ L : Ω → ℝ, Measurable L ∧ ∀ᵐ ω ∂P, Tendsto (fun n => S n ω) atTop (𝓝 (L ω)) :=
    measurable_limit_of_tendsto_metrizable_ae (fun n => (hSm n).aemeasurable) hc
  have hY2 (i : ℕ) : MemLp (Y i) 2 P :=
    .of_bound (hm i).aestronglyMeasurable A (ae_of_all _ (hb i))
  -- estimate of one characteristic function
  have hφ (i : ℕ) {t : ℝ} (ht : |t| * (64 * A) ≤ 1) :
      ‖charFun (P.map (Y i)) t‖ ≤ Real.exp (-(t ^ 2 / 4 * Var[Y i; P])) := by
    set c := ∫ ω, Y i ω ∂P with hcdef
    have hcA : |c| ≤ A := by
      have := norm_integral_le_of_norm_le_const (μ := P) (f := Y i) (ae_of_all _ (hb i))
      simpa using this
    let Z : Ω → ℝ := fun ω => Y i ω - c
    have hZ2 : MemLp Z 2 P := (hY2 i).sub (memLp_const c)
    have hZ0 : ∫ ω, Z ω ∂P = 0 := by
      simp only [Z]
      rw [integral_sub ((hY2 i).integrable one_le_two) (integrable_const _)]; simp [hcdef]
    have hZb (ω : Ω) : |Z ω| ≤ 2 * A := by
      calc _ ≤ |Y i ω| + |c| := abs_sub _ _
        _ ≤ _ := by linarith [hb i ω]
    have hZv : Var[Z; P] = Var[Y i; P] := variance_sub_const (hm i).aestronglyMeasurable c
    have hZe : Var[Z; P] = ∫ ω, Z ω ^ 2 ∂P := by
      rw [variance_eq_integral hZ2.aestronglyMeasurable.aemeasurable, hZ0]; simp
    have hshift : ‖charFun (P.map (Y i)) t‖ = ‖charFun (P.map Z) t‖ := by
      have e : Z = (fun x => x + -c) ∘ Y i := by ext ω; simp [Z, sub_eq_add_neg]
      rw [e, ← Measure.map_map (by fun_prop) (hm i), charFun_map_add_const, norm_mul]
      have : ‖Complex.exp ((inner ℝ (-c) t : ℝ) * Complex.I)‖ = 1 := Complex.norm_exp_ofReal_mul_I _
      rw [this, mul_one]
    have h1 := norm_charFun_sub_le hZ2 hZ0 t
    have h3 : ∫ ω, min ((t * Z ω) ^ 2) (|t * Z ω| ^ 3) ∂P ≤ 1 / 32 * (t ^ 2 * Var[Z; P]) := by
      rw [hZe, ← integral_const_mul, ← integral_const_mul]
      refine integral_mono_of_nonneg (ae_of_all _ fun ω => by positivity)
        ((hZ2.integrable_sq.const_mul _).const_mul _) (ae_of_all _ fun ω => ?_)
      refine (min_le_right _ _).trans ?_
      have h4 : |t * Z ω| ≤ 1 / 32 := by
        rw [abs_mul]
        calc _ ≤ |t| * (2 * A) := by gcongr; exact hZb ω
          _ ≤ _ := by linarith
      calc |t * Z ω| ^ 3 = |t * Z ω| * (t * Z ω) ^ 2 := by rw [← sq_abs (t * Z ω)]; ring
        _ ≤ 1 / 32 * (t * Z ω) ^ 2 := by gcongr
        _ = _ := by ring
    have h5 : t ^ 2 * Var[Z; P] ≤ 1 := by
      have h6 : Var[Z; P] ≤ (2 * A) ^ 2 := by
        rw [hZe]
        calc _ ≤ ∫ _, (2 * A) ^ 2 ∂P := integral_mono hZ2.integrable_sq (integrable_const _) fun ω => by
              rw [← sq_abs]; simp only; gcongr; exact hZb ω
          _ = _ := by simp
      have h7 : (|t| * (2 * A)) ^ 2 ≤ 1 := by
        refine pow_le_one₀ (by positivity) ?_
        nlinarith [mul_nonneg (abs_nonneg t) hA.le]
      calc _ ≤ t ^ 2 * (2 * A) ^ 2 := by gcongr
        _ = (|t| * (2 * A)) ^ 2 := by rw [mul_pow |t|, sq_abs]
        _ ≤ 1 := h7
    have h8 : ‖((1 - t ^ 2 * Var[Z; P] / 2 : ℝ) : ℂ)‖ = 1 - t ^ 2 * Var[Z; P] / 2 := by
      rw [Complex.norm_real, Real.norm_of_nonneg (by linarith)]
    rw [hshift, ← hZv]
    calc _ ≤ ‖((1 - t ^ 2 * Var[Z; P] / 2 : ℝ) : ℂ)‖ +
          ‖charFun (P.map Z) t - ((1 - t ^ 2 * Var[Z; P] / 2 : ℝ) : ℂ)‖ := by
          rw [add_comm]; exact norm_le_norm_sub_add _ _
      _ ≤ (1 - t ^ 2 * Var[Z; P] / 2) + 4 * (1 / 32 * (t ^ 2 * Var[Z; P])) := by
          rw [h8]; gcongr; exact h1.trans (by gcongr)
      _ ≤ -(t ^ 2 / 4 * Var[Z; P]) + 1 := by
          have : 0 ≤ t ^ 2 * Var[Z; P] := by have := variance_nonneg Z P; positivity
          linarith
      _ ≤ _ := Real.add_one_le_exp _
  -- the limit law has a characteristic function that vanishes near `0` except at `0`
  have hzero {t : ℝ} (ht0 : t ≠ 0) (ht : |t| * (64 * A) ≤ 1) : charFun (P.map L) t = 0 := by
    have hlim : Tendsto (fun n => charFun (P.map (S n)) t) atTop (𝓝 (charFun (P.map L) t)) := by
      have := (tendstoInDistribution_of_ae_tendsto (fun n => (hSm n).aemeasurable)
        hLm.aemeasurable hL).tendsto
      exact ProbabilityMeasure.tendsto_iff_tendsto_charFun.1 this t
    have hle (n : ℕ) : ‖charFun (P.map (S n)) t‖ ≤
        Real.exp (-(t ^ 2 / 4 * ∑ i ∈ Finset.range n, Var[Y i; P])) := by
      have h1 := congrFun ((hi.restrict (Finset.range n)).charFun_map_fun_finsetSum_eq_prod
        fun i _ => (hm i).aemeasurable) t
      rw [h1, Finset.prod_apply, norm_prod, Finset.mul_sum, ← Finset.sum_neg_distrib, Real.exp_sum]
      exact Finset.prod_le_prod₀ (fun _ _ => norm_nonneg _) fun i _ => hφ i ht
    have h0 : Tendsto (fun n => ‖charFun (P.map (S n)) t‖) atTop (𝓝 0) := by
      refine squeeze_zero (fun _ => norm_nonneg _) hle ?_
      exact Real.tendsto_exp_neg_atTop_nhds_zero.comp (hdiv.const_mul_atTop (by positivity))
    exact norm_eq_zero.1 (tendsto_nhds_unique hlim.norm h0)
  have hcont : Tendsto (charFun (P.map L)) (𝓝[≠] 0) (𝓝 1) := by
    have h1 : charFun (P.map L) 0 = 1 := by
      have : IsProbabilityMeasure (P.map L) := inferInstance
      simp
    rw [← h1]
    exact (continuous_charFun.tendsto 0).mono_left nhdsWithin_le_nhds
  have hev : ∀ᶠ t in 𝓝[≠] (0 : ℝ), charFun (P.map L) t = 0 := by
    have h1 : Tendsto (fun t : ℝ => |t| * (64 * A)) (𝓝 0) (𝓝 0) := by
      have : Continuous fun t : ℝ => |t| * (64 * A) := by fun_prop
      simpa using this.tendsto 0
    filter_upwards [(h1.mono_left nhdsWithin_le_nhds).eventually_le_const one_pos,
      self_mem_nhdsWithin] with t h2 h3 using hzero h3 h2
  exact one_ne_zero (tendsto_nhds_unique (hcont.congr' hev) tendsto_const_nhds)

/-- Q3527233, **Kolmogorov's three-series theorem**: let `X 0, X 1, …` be independent real random
variables, let `A > 0` and let `Y n = X n 1_{|X n| ≤ A}` be the truncated variables. Then the random
series `∑ X n` converges almost surely if and only if the three series of numbers
`∑ P (|X n| > A)`, `∑ E Y n` and `∑ Var (Y n)` converge. As `A > 0` is arbitrary, convergence of the
three series for one `A` implies it for every `A`. -/
theorem three_series (hm : ∀ n, Measurable (X n)) (hi : iIndepFun X P) {A : ℝ} (hA : 0 < A) :
    (∀ᵐ ω ∂P, Converges fun n => X n ω) ↔
      ∑' n, P {ω | A < |X n ω|} ≠ ∞ ∧
      Converges (fun n => ∫ ω, trunc A (X n ω) ∂P) ∧
      Summable fun n => Var[fun ω => trunc A (X n ω); P] := by
  let Y : ℕ → Ω → ℝ := fun n ω => trunc A (X n ω)
  have hYm (n : ℕ) : Measurable (Y n) := (measurable_trunc A).comp (hm n)
  have hYb (n : ℕ) (ω : Ω) : |Y n ω| ≤ A := abs_trunc_le hA.le _
  have hYi : iIndepFun Y P := hi.comp (fun _ => trunc A) fun _ => measurable_trunc A
  have hY2 (i : ℕ) : MemLp (Y i) 2 P :=
    .of_bound (hYm i).aestronglyMeasurable A (ae_of_all _ (hYb i))
  let Z : ℕ → Ω → ℝ := fun n ω => Y n ω - ∫ ω', Y n ω' ∂P
  have hZ (hs : Summable fun n => Var[Y n; P]) : ∀ᵐ ω ∂P, Converges fun i => Z i ω := by
    refine ae_converges_of_summable_variance (fun i => (hYm i).sub_const _)
      (fun i => (hY2 i).sub (memLp_const _)) (fun i => ?_)
      (hYi.comp (fun i x => x - ∫ ω', Y i ω' ∂P) fun i => by fun_prop) ?_
    · simp only [Z]
      rw [integral_sub ((hY2 i).integrable one_le_two) (integrable_const _)]; simp
    · refine hs.congr fun i => ?_
      exact (variance_sub_const (hYm i).aestronglyMeasurable _).symm
  have hXY {ω : Ω} (h : ∀ᶠ n in atTop, ω ∉ {ω | A < |X n ω|}) : ∀ᶠ n in atTop, Y n ω = X n ω :=
    h.mono fun n hn => if_pos (not_lt.1 hn)
  constructor
  · intro hc
    have h1 : ∑' n, P {ω | A < |X n ω|} ≠ ∞ := by
      intro htop
      have hmeas (n : ℕ) : MeasurableSet {ω | A < |X n ω|} :=
        measurableSet_lt measurable_const (continuous_abs.measurable.comp (hm n))
      have hind : iIndepSet (fun n => {ω | A < |X n ω|}) P := by
        rw [iIndepSet_iff_meas_biInter hmeas]
        intro s
        exact hi.measure_inter_preimage_eq_mul s (sets := fun _ => {x | A < |x|})
          fun i _ => measurableSet_lt measurable_const continuous_abs.measurable
      have hl := measure_limsup_eq_one hmeas hind htop
      have hae : ∀ᵐ ω ∂P, ω ∈ limsup (fun n => {ω | A < |X n ω|}) atTop :=
        (prob_compl_eq_zero_iff (MeasurableSet.measurableSet_limsup hmeas)).2 hl
      obtain ⟨ω, h2, h3⟩ := (hc.and hae).exists
      rw [mem_limsup_iff_frequently_mem] at h3
      have h4 := h2.tendsto_zero.abs
      rw [abs_zero] at h4
      obtain ⟨n, h5, h6⟩ := (h3.and_eventually (h4.eventually_lt_const hA)).exists
      exact lt_asymm h5 h6
    have hYc : ∀ᵐ ω ∂P, Converges fun n => Y n ω := by
      filter_upwards [hc, ae_eventually_notMem h1] with ω h2 h3
      exact h2.congr ((hXY h3).mono fun _ h => h.symm)
    have h3 : Summable fun n => Var[Y n; P] := summable_variance_of_ae_converges hA hYm hYb hYi hYc
    refine ⟨h1, ?_, h3⟩
    obtain ⟨ω, h4, h5⟩ := (hYc.and (hZ h3)).exists
    have h6 := h4.sub h5
    simpa [Z, Y] using h6
  · rintro ⟨h1, ⟨m, h2⟩, h3⟩
    filter_upwards [hZ h3, ae_eventually_notMem h1] with ω ⟨l, h4⟩ h5
    have h6 : Converges fun n => Y n ω := by
      refine ⟨l + m, (h4.add h2).congr fun n => ?_⟩
      rw [← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl fun i _ => by simp [Z, Y]
    exact h6.congr (hXY h5)

end Thousand.ThreeSeries
