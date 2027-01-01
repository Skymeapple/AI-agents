import Mathlib.Dynamics.BirkhoffSum.Maximal
import Mathlib.Dynamics.BirkhoffSum.QuasiMeasurePreserving
import Mathlib.Dynamics.Ergodic.Function
import Mathlib.MeasureTheory.MeasurableSpace.Invariants
import Mathlib.MeasureTheory.Function.ConditionalExpectation.Basic

/-! # Birkhoff's pointwise ergodic theorem

Mathlib has the maximal ergodic theorem; we derive the pointwise theorem from it. -/

open MeasureTheory Filter Topology Set Function

namespace Thousand.Birkhoff

/-- `a n` exceeds some positive multiple of `n` infinitely often. -/
def Large (a : ℕ → ℝ) : Prop := ∃ k : ℕ, ∃ᶠ n : ℕ in atTop, (n : ℝ) / (k + 1) < a n

lemma eventually_const_le (c : ℝ) (k : ℕ) :
    ∀ᶠ n : ℕ in atTop, c + ((n : ℝ) + 1) / (2 * k + 2) ≤ n / (k + 1) := by
  filter_upwards [tendsto_natCast_atTop_atTop.eventually_ge_atTop (c * (2 * k + 2) + 1)] with n hn
  have h1 : (n : ℝ) / (k + 1) = 2 * n / (2 * k + 2) := by field_simp
  rw [h1, ← sub_nonneg, show 2 * (n : ℝ) / (2 * k + 2) - (c + (n + 1) / (2 * k + 2)) =
    (n - (c * (2 * k + 2) + 1)) / (2 * k + 2) by field_simp; ring]
  exact div_nonneg (by linarith) (by positivity)

lemma large_shift {a b : ℕ → ℝ} {c : ℝ} (h : ∀ n, a (n + 1) = c + b n) : Large a ↔ Large b := by
  rw [← not_iff_not]
  simp only [Large, not_exists, not_frequently, not_lt]
  constructor
  · intro ha k
    filter_upwards [(tendsto_add_atTop_nat 1).eventually (ha (2 * k + 1)), eventually_const_le (-c) k]
      with n h1 h2
    rw [h] at h1
    push_cast at h1
    have h3 : (2 * (k : ℝ) + 1 + 1) = 2 * k + 2 := by ring
    rw [h3] at h1
    linarith
  · intro hb k
    obtain ⟨N, hN⟩ := eventually_atTop.1 ((hb (2 * k + 1)).and (eventually_const_le c k))
    refine eventually_atTop.2 ⟨N + 1, fun n hn => ?_⟩
    obtain ⟨n, rfl⟩ : ∃ j, n = j + 1 := ⟨n - 1, by omega⟩
    obtain ⟨h1, h2⟩ := hN n (by omega)
    rw [h]
    push_cast at h1 ⊢
    have h3 : (2 * (k : ℝ) + 1 + 1) = 2 * k + 2 := by ring
    rw [h3] at h1
    have h4 : (n : ℝ) / (2 * k + 2) ≤ (n + 1) / (2 * k + 2) := by gcongr; linarith
    have h5 : (n : ℝ) / (k + 1) ≤ (n + 1) / (k + 1) := by gcongr; linarith
    linarith

variable {α : Type*} {m : MeasurableSpace α} {μ : Measure α} {T : α → α}

lemma large_comp (g : α → ℝ) (x : α) :
    Large (fun n => birkhoffSum T g n x) ↔ Large (fun n => birkhoffSum T g n (T x)) :=
  large_shift fun n => birkhoffSum_succ_apply' T g n x

/-- Consequence of the maximal ergodic theorem: the integral of `g` over the set where its Birkhoff sums
grow linearly is nonnegative. -/
lemma integral_large_nonneg (hT : MeasurePreserving T μ μ) {g : α → ℝ} (hg : Integrable g μ)
    (hD : MeasurableSet {x | Large fun n => birkhoffSum T g n x}) :
    0 ≤ ∫ x in {x | Large fun n => birkhoffSum T g n x}, g x ∂μ := by
  set D := {x | Large fun n => birkhoffSum T g n x} with hDdef
  have hinv : ∀ x, T x ∈ D ↔ x ∈ D := fun x => (large_comp g x).symm
  have hiter : ∀ n x, T^[n] x ∈ D ↔ x ∈ D := by
    intro n
    induction n with
    | zero => simp
    | succ n ih => intro x; rw [iterate_succ_apply', hinv, ih]
  have hsum_in : ∀ n, ∀ x ∈ D, birkhoffSum T (D.indicator g) n x = birkhoffSum T g n x := fun n x hx =>
    Finset.sum_congr rfl fun i _ => indicator_of_mem ((hiter i x).2 hx) g
  have hsum_out : ∀ n, ∀ x ∉ D, birkhoffSum T (D.indicator g) n x = 0 := fun n x hx =>
    Finset.sum_eq_zero fun i _ => indicator_of_notMem (fun h => hx ((hiter i x).1 h)) g
  have hset : {x | 0 < birkhoffSumSup T (D.indicator g) x} = D := by
    ext x
    simp only [mem_setOf_eq, birkhoffSumSup, lt_iSup_iff, EReal.coe_pos]
    constructor
    · rintro ⟨n, hn⟩
      by_contra hx
      rw [hsum_out n x hx] at hn
      exact lt_irrefl _ hn
    · intro hx
      obtain ⟨k, hk⟩ := id hx
      obtain ⟨n, hn⟩ := hk.exists
      exact ⟨n, by rw [hsum_in n x hx]; exact lt_of_le_of_lt (by positivity) hn⟩
  have h := setIntegral_birkhoffSumSup_nonneg μ hT (hg.indicator hD)
  rw [hset, setIntegral_indicator hD, inter_self] at h
  exact h

lemma measurableSet_large (hT : Measurable T) {g : α → ℝ} (hg : Measurable g) :
    MeasurableSet {x | Large fun n => birkhoffSum T g n x} := by
  simp only [Large, setOf_exists]
  refine MeasurableSet.iUnion fun k => ?_
  simp only [frequently_atTop, setOf_forall, setOf_exists]
  refine MeasurableSet.iInter fun a => MeasurableSet.iUnion fun b => ?_
  exact (MeasurableSet.const (a ≤ b)).inter (s₂ := {x | (b : ℝ) / (k + 1) < birkhoffSum T g b x})
    (measurableSet_lt measurable_const (measurable_birkhoffSum hT hg))

/-- One half of the theorem: an upper bound for the averages by the conditional expectation. -/
lemma eventually_le [IsFiniteMeasure μ] (hT : MeasurePreserving T μ μ) {f : α → ℝ} (hfm : Measurable f)
    (hf : Integrable f μ) {ε : ℝ} (hε : 0 < ε) :
    ∀ᵐ x ∂μ, ∀ᶠ n in atTop,
      birkhoffAverage ℝ T f n x ≤ (μ[f | MeasurableSpace.invariants T]) x + 2 * ε := by
  have hI := MeasurableSpace.invariants_le T
  set e := μ[f | MeasurableSpace.invariants T]
  have heI : StronglyMeasurable[MeasurableSpace.invariants T] e := stronglyMeasurable_condExp
  have heT : e ∘ T = e := MeasurableSpace.comp_eq_of_measurable_invariants heI.measurable
  let g : α → ℝ := fun x => f x - (e x + ε)
  have hem : Measurable e := heI.measurable.mono hI le_rfl
  have hgm : Measurable g := hfm.sub (hem.add_const ε)
  have hei : Integrable e μ := integrable_condExp
  have hgi : Integrable g μ := hf.sub (hei.add (integrable_const ε))
  set D := {x | Large fun n => birkhoffSum T g n x}
  have hD : MeasurableSet D := measurableSet_large hT.measurable hgm
  have hDI : MeasurableSet[MeasurableSpace.invariants T] D := ⟨hD, by ext x; exact (large_comp g x).symm⟩
  have h1 : ∫ x in D, g x ∂μ = -(ε * μ.real D) := by
    have h0 : Integrable (fun x => e x + ε) μ := hei.add (integrable_const ε)
    change ∫ x in D, (f x - (e x + ε)) ∂μ = _
    rw [integral_sub hf.integrableOn h0.integrableOn, integral_add hei.integrableOn (integrable_const ε).integrableOn, setIntegral_condExp hI hf hDI]
    simp [mul_comm]
  have h2 : μ.real D ≤ 0 := by
    have := integral_large_nonneg hT hgi hD
    rw [h1] at this
    by_contra hpos
    push Not at hpos
    nlinarith [mul_pos hε hpos]
  have h3 : μ D = 0 := (measureReal_eq_zero_iff).1 (le_antisymm h2 measureReal_nonneg)
  filter_upwards [measure_eq_zero_iff_ae_notMem.1 h3] with x hx
  obtain ⟨k, hk⟩ := exists_nat_one_div_lt hε
  have h4 : ∀ᶠ n : ℕ in atTop, birkhoffSum T g n x ≤ n / (k + 1) := by
    have : ¬ Large fun n => birkhoffSum T g n x := hx
    simp only [Large, not_exists, not_frequently, not_lt] at this
    exact this k
  have hsum : ∀ n, birkhoffSum T g n x = birkhoffSum T f n x - n * (e x + ε) := by
    intro n
    have : ∀ i, e (T^[i] x) = e x := fun i => by
      induction i with
      | zero => rfl
      | succ i ih => rw [iterate_succ_apply', ← ih]; exact congrFun heT _
    simp [birkhoffSum, g, Finset.sum_sub_distrib, this, mul_add]
  filter_upwards [h4, eventually_gt_atTop 0] with n hn hn0
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn0
  rw [hsum] at hn
  rw [birkhoffAverage, smul_eq_mul, inv_mul_le_iff₀ hn0]
  have h5 : (n : ℝ) / (k + 1) ≤ n * ε := by
    rw [div_eq_mul_one_div]; exact mul_le_mul_of_nonneg_left hk.le hn0.le
  nlinarith

/-- Q5498822, **Birkhoff's ergodic theorem**: let `T` be a measure preserving transformation of a finite
measure space and `f` an integrable real function. Then the time averages
`(1/n) ∑_{i<n} f (T^i x)` converge, for almost every `x`, to the conditional expectation of `f` with
respect to the σ-algebra of `T`-invariant measurable sets. -/
theorem birkhoff [IsFiniteMeasure μ] (hT : MeasurePreserving T μ μ) {f : α → ℝ} (hf : Integrable f μ) :
    ∀ᵐ x ∂μ, Tendsto (fun n => birkhoffAverage ℝ T f n x) atTop
      (𝓝 ((μ[f | MeasurableSpace.invariants T]) x)) := by
  wlog hfm : Measurable f generalizing f
  · have hae := hf.1.aemeasurable.ae_eq_mk
    have h1 := this (hf.congr hae) hf.1.aemeasurable.measurable_mk
    have h2 : ∀ᵐ x ∂μ, ∀ n, birkhoffAverage ℝ T f n x = birkhoffAverage ℝ T (hf.1.aemeasurable.mk f) n x :=
      ae_all_iff.2 fun n =>
      hT.quasiMeasurePreserving.birkhoffAverage_ae_eq_of_ae_eq ℝ hae n
    filter_upwards [h1, h2, condExp_congr_ae (m := MeasurableSpace.invariants T) hae] with x hx1 hx2 hx3
    rw [hx3]
    exact hx1.congr fun n => (hx2 n).symm
  have hup : ∀ᵐ x ∂μ, ∀ k : ℕ, ∀ᶠ n in atTop, birkhoffAverage ℝ T f n x ≤
      (μ[f | MeasurableSpace.invariants T]) x + 2 * (1 / ((k : ℝ) + 1)) :=
    ae_all_iff.2 fun k => eventually_le hT hfm hf (by positivity)
  have hlo : ∀ᵐ x ∂μ, ∀ k : ℕ, ∀ᶠ n in atTop, birkhoffAverage ℝ T (-f) n x ≤
      (μ[-f | MeasurableSpace.invariants T]) x + 2 * (1 / ((k : ℝ) + 1)) :=
    ae_all_iff.2 fun k => eventually_le hT hfm.neg hf.neg (by positivity)
  filter_upwards [hup, hlo, condExp_neg f (MeasurableSpace.invariants T)] with x h1 h2 h3
  rw [Metric.tendsto_nhds]
  intro ε hε
  obtain ⟨k, hk⟩ := exists_nat_one_div_lt (show 0 < ε / 2 by positivity)
  filter_upwards [h1 k, h2 k] with n hn1 hn2
  have h4 : birkhoffAverage ℝ T (-f) n x = -birkhoffAverage ℝ T f n x := by
    simp [birkhoffAverage, birkhoffSum]
  rw [h3, h4, Pi.neg_apply] at hn2
  rw [Real.dist_eq, abs_lt]
  constructor <;> linarith

/-- Birkhoff's theorem for an ergodic transformation of a probability space: the time averages converge
almost everywhere to the space average. -/
theorem birkhoff_ergodic [IsProbabilityMeasure μ] (hT : Ergodic T μ) {f : α → ℝ} (hf : Integrable f μ) :
    ∀ᵐ x ∂μ, Tendsto (fun n => birkhoffAverage ℝ T f n x) atTop (𝓝 (∫ y, f y ∂μ)) := by
  set e := μ[f | MeasurableSpace.invariants T] with he
  have heI : StronglyMeasurable[MeasurableSpace.invariants T] e := stronglyMeasurable_condExp
  have heT : e ∘ T = e := MeasurableSpace.comp_eq_of_measurable_invariants heI.measurable
  obtain ⟨c, hc⟩ := hT.toPreErgodic.ae_eq_const_of_ae_eq_comp
    (heI.measurable.mono (MeasurableSpace.invariants_le T) le_rfl) heT
  have h1 : ∫ y, f y ∂μ = c := by
    rw [← integral_condExp (MeasurableSpace.invariants_le T), ← he, integral_congr_ae hc]; simp
  filter_upwards [birkhoff hT.toMeasurePreserving hf, hc] with x hx hx2
  rw [h1]
  rwa [← he, hx2] at hx

end Thousand.Birkhoff
