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

/-! ## σ-finite measures -/

/-- The set where the averages of `|f|` exceed `1 / (k + 1)` by a margin infinitely often. -/
def Exceed (T : α → α) (f : α → ℝ) (k : ℕ) : Set α :=
  {x | Large fun n => birkhoffSum T (fun y => |f y| - 1 / ((k : ℝ) + 1)) n x}

/-- By the maximal ergodic theorem these invariant sets have finite measure. -/
lemma measure_exceed_lt_top [SigmaFinite μ] (hT : MeasurePreserving T μ μ) {f : α → ℝ} (hfm : Measurable f)
    (hf : Integrable f μ) (k : ℕ) : μ (Exceed T f k) < ⊤ := by
  have hb : (0 : ℝ) < 1 / ((k : ℝ) + 1) := by positivity
  set b : ℝ := 1 / ((k : ℝ) + 1) with hbdef
  by_contra hcon
  have htop : μ (Exceed T f k) = ⊤ := not_lt_top_iff.1 hcon
  obtain ⟨C, hCm, hCD, hC1, hC2⟩ := Measure.exists_subset_measure_lt_top (μ := μ)
    (measurableSet_large hT.measurable ((continuous_abs.measurable.comp hfm).sub_const b))
    (show ENNReal.ofReal ((∫ x, |f x| ∂μ) / b) < μ (Exceed T f k) by rw [htop]; exact ENNReal.ofReal_lt_top)
  let g : α → ℝ := fun x => |f x| - C.indicator (fun _ => b) x
  have hgm : Measurable g := (continuous_abs.measurable.comp hfm).sub (measurable_const.indicator hCm)
  have hind : Integrable (C.indicator fun _ => b) μ := (integrable_indicator_iff hCm).2 (integrableOn_const hC2.ne)
  have hgi : Integrable g μ := hf.abs.sub hind
  have hD := measurableSet_large hT.measurable hgm
  set D := {x | Large fun n => birkhoffSum T g n x}
  have hCD' : C ⊆ D := by
    intro x hx
    obtain ⟨j, hj⟩ := hCD hx
    refine ⟨j, hj.mono fun n hn => lt_of_lt_of_le hn (Finset.sum_le_sum fun i _ => ?_)⟩
    have : C.indicator (fun _ => b) (T^[i] x) ≤ b := indicator_le_self' (fun _ _ => hb.le) _
    change |f (T^[i] x)| - b ≤ |f (T^[i] x)| - C.indicator (fun _ => b) (T^[i] x)
    linarith
  have h1 := integral_large_nonneg hT hgi hD
  have h2 : ∫ x in D, g x ∂μ = (∫ x in D, |f x| ∂μ) - b * μ.real C := by
    change ∫ x in D, (|f x| - C.indicator (fun _ => b) x) ∂μ = _
    rw [integral_sub hf.abs.integrableOn hind.integrableOn, setIntegral_indicator hCm, inter_eq_self_of_subset_right hCD']
    simp [mul_comm]
  have h3 : ∫ x in D, |f x| ∂μ ≤ ∫ x, |f x| ∂μ :=
    setIntegral_le_integral hf.abs (Eventually.of_forall fun x => abs_nonneg _)
  rw [ENNReal.ofReal_lt_iff_lt_toReal (by positivity) hC2.ne] at hC1
  change _ < μ.real C at hC1
  rw [div_lt_iff₀ hb] at hC1
  linarith

/-- The averages at `T x` converge to the same limit as the averages at `x`. -/
lemma tendsto_shift_iff (f : α → ℝ) (x : α) (l : ℝ) :
    Tendsto (fun n => birkhoffAverage ℝ T f n (T x)) atTop (𝓝 l) ↔
      Tendsto (fun n => birkhoffAverage ℝ T f n x) atTop (𝓝 l) := by
  have h0 : Tendsto (fun n : ℕ => ((n : ℝ) + 1)⁻¹) atTop (𝓝 0) := by
    simpa [one_div] using tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)
  have h1 : Tendsto (fun n : ℕ => (n : ℝ) / (n + 1)) atTop (𝓝 1) := tendsto_natCast_div_add_atTop 1
  have key : ∀ n : ℕ, birkhoffAverage ℝ T f (n + 1) x =
      ((n : ℝ) + 1)⁻¹ * f x + (n : ℝ) / (n + 1) * birkhoffAverage ℝ T f n (T x) := by
    intro n
    rw [birkhoffAverage, birkhoffAverage, birkhoffSum_succ_apply', smul_eq_mul, smul_eq_mul]
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · simp
    · have : (n : ℝ) ≠ 0 := by positivity
      push_cast; field_simp
  rw [← tendsto_add_atTop_iff_nat (f := fun n => birkhoffAverage ℝ T f n x) 1]
  simp only [key]
  constructor
  · intro h
    simpa using (h0.mul_const (f x)).add (h1.mul h)
  · intro h
    have h2 := (h.sub (h0.mul_const (f x))).div h1 one_ne_zero
    simp only [zero_mul, sub_zero, div_one, add_sub_cancel_left] at h2
    refine h2.congr' ?_
    filter_upwards [eventually_gt_atTop 0] with n hn
    have : (n : ℝ) ≠ 0 := by positivity
    change (n : ℝ) / (n + 1) * birkhoffAverage ℝ T f n (T x) / ((n : ℝ) / (n + 1)) = _
    field_simp

lemma exists_limit [SigmaFinite μ] (hT : MeasurePreserving T μ μ) {f : α → ℝ} (hf : Integrable f μ) :
    ∀ᵐ x ∂μ, ∃ l, Tendsto (fun n => birkhoffAverage ℝ T f n x) atTop (𝓝 l) := by
  wlog hfm : Measurable f generalizing f
  · have hae := hf.1.aemeasurable.ae_eq_mk
    have h2 : ∀ᵐ x ∂μ, ∀ n, birkhoffAverage ℝ T f n x = birkhoffAverage ℝ T (hf.1.aemeasurable.mk f) n x :=
      ae_all_iff.2 fun n =>
      hT.quasiMeasurePreserving.birkhoffAverage_ae_eq_of_ae_eq ℝ hae n
    filter_upwards [this (hf.congr hae) hf.1.aemeasurable.measurable_mk, h2] with x ⟨l, hx1⟩ hx2
    exact ⟨l, hx1.congr fun n => (hx2 n).symm⟩
  have hfin : ∀ᵐ x ∂μ, ∀ k : ℕ, x ∈ Exceed T f k →
      ∃ l, Tendsto (fun n => birkhoffAverage ℝ T f n x) atTop (𝓝 l) := by
    refine ae_all_iff.2 fun k => ?_
    have hD : MeasurableSet (Exceed T f k) := measurableSet_large hT.measurable ((continuous_abs.measurable.comp hfm).sub_const _)
    have hinv : T ⁻¹' Exceed T f k = Exceed T f k := by ext x; exact (large_comp _ x).symm
    have hT' := hT.restrict_preimage hD
    rw [hinv] at hT'
    haveI : IsFiniteMeasure (μ.restrict (Exceed T f k)) :=
      ⟨by rw [Measure.restrict_apply_univ]; exact measure_exceed_lt_top hT hfm hf k⟩
    exact (ae_restrict_iff' hD).1 ((birkhoff hT' hf.restrict).mono fun x hx => ⟨_, hx⟩)
  filter_upwards [hfin] with x hx
  by_cases h : ∃ k, x ∈ Exceed T f k
  · obtain ⟨k, hk⟩ := h; exact hx k hk
  -- outside these sets the averages tend to zero
  push Not at h
  refine ⟨0, Metric.tendsto_nhds.2 fun ε hε => ?_⟩
  obtain ⟨k, hk⟩ := exists_nat_one_div_lt (show 0 < ε / 2 by positivity)
  have h1 : ¬ Large fun n => birkhoffSum T (fun y => |f y| - 1 / ((k : ℝ) + 1)) n x := h k
  simp only [Large, not_exists, not_frequently, not_lt] at h1
  filter_upwards [h1 k, eventually_gt_atTop 0] with n hn hn0
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn0
  have h2 : birkhoffSum T (fun y => |f y| - 1 / ((k : ℝ) + 1)) n x =
      birkhoffSum T (fun y => |f y|) n x - n * (1 / ((k : ℝ) + 1)) := by
    simp [birkhoffSum, Finset.sum_sub_distrib]
  have h3 : |birkhoffSum T f n x| ≤ birkhoffSum T (fun y => |f y|) n x := Finset.abs_sum_le_sum_abs _ _
  rw [h2, div_eq_mul_one_div (n : ℝ)] at hn
  rw [dist_zero_right, birkhoffAverage, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos (inv_pos.2 hn0),
    inv_mul_lt_iff₀ hn0]
  have := mul_lt_mul_of_pos_left hk hn0
  linarith

/-- Q5498822, **Birkhoff's ergodic theorem for σ-finite measures**: let `T` be a measure preserving
transformation of a σ-finite measure space and `f` an integrable real function. Then the time averages
`(1/n) ∑_{i<n} f (T^i x)` converge for almost every `x` to a function `F` that is integrable and `T`-invariant.
Moreover `∫ |F| ≤ ∫ |f|`, and `F` and `f` have the same integral over each invariant measurable set of finite
measure. -/
theorem birkhoff_sigmaFinite [SigmaFinite μ] (hT : MeasurePreserving T μ μ) {f : α → ℝ} (hf : Integrable f μ) :
    ∃ F : α → ℝ, Integrable F μ ∧ F ∘ T = F ∧
      (∀ᵐ x ∂μ, Tendsto (fun n => birkhoffAverage ℝ T f n x) atTop (𝓝 (F x))) ∧
      ∫ x, |F x| ∂μ ≤ ∫ x, |f x| ∂μ ∧
      ∀ B, MeasurableSet B → T ⁻¹' B = B → μ B < ⊤ → ∫ x in B, F x ∂μ = ∫ x in B, f x ∂μ := by
  classical
  let F : α → ℝ := fun x => if h : ∃ l, Tendsto (fun n => birkhoffAverage ℝ T f n x) atTop (𝓝 l) then h.choose else 0
  have hlim : ∀ᵐ x ∂μ, Tendsto (fun n => birkhoffAverage ℝ T f n x) atTop (𝓝 (F x)) := by
    filter_upwards [exists_limit hT hf] with x hx
    simp only [F, dif_pos hx]; exact hx.choose_spec
  have hinv : F ∘ T = F := by
    funext x
    simp only [Function.comp, F]
    by_cases h : ∃ l, Tendsto (fun n => birkhoffAverage ℝ T f n x) atTop (𝓝 l)
    · have h' : ∃ l, Tendsto (fun n => birkhoffAverage ℝ T f n (T x)) atTop (𝓝 l) :=
        h.imp fun l => (tendsto_shift_iff f x l).2
      rw [dif_pos h, dif_pos h']
      exact tendsto_nhds_unique ((tendsto_shift_iff f x _).1 h'.choose_spec) h.choose_spec
    · have h' : ¬ ∃ l, Tendsto (fun n => birkhoffAverage ℝ T f n (T x)) atTop (𝓝 l) :=
        fun h' => h (h'.imp fun l => (tendsto_shift_iff f x l).1)
      rw [dif_neg h, dif_neg h']
  -- the averages have norm at most that of `f`
  have hit : ∀ i, Integrable (fun x => f (T^[i] x)) μ := fun i => (hT.iterate i).integrable_comp_of_integrable hf
  have hAm : ∀ n, AEStronglyMeasurable (fun x => birkhoffAverage ℝ T f n x) μ := fun n =>
    (integrable_finsetSum (Finset.range n) fun i _ => hit i).aestronglyMeasurable.const_smul ((n : ℝ)⁻¹)
  have hAn : ∀ n, eLpNorm (fun x => birkhoffAverage ℝ T f n x) 1 μ ≤ eLpNorm f 1 μ := by
    intro n
    have h1 : eLpNorm (fun x => birkhoffSum T f n x) 1 μ ≤ n * eLpNorm f 1 μ := by
      have h2 := eLpNorm_sum_le (μ := μ) (p := 1) (s := Finset.range n) (f := fun i x => f (T^[i] x)) le_rfl
      have h3 : ∀ i, eLpNorm (fun x => f (T^[i] x)) 1 μ = eLpNorm f 1 μ := fun i =>
        eLpNorm_comp_measurePreserving hf.1 (hT.iterate i)
      simp only [h3, Finset.sum_const, Finset.card_range, nsmul_eq_mul] at h2
      convert h2 using 2
      funext x; simp [birkhoffSum]
    have h4 : eLpNorm (fun x => birkhoffAverage ℝ T f n x) 1 μ =
        ‖(n : ℝ)⁻¹‖ₑ * eLpNorm (fun x => birkhoffSum T f n x) 1 μ :=
      eLpNorm_const_smul ((n : ℝ)⁻¹) (fun x => birkhoffSum T f n x) 1 μ
    rw [h4]
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · simp
    have h5 : ‖(n : ℝ)⁻¹‖ₑ = (n : ENNReal)⁻¹ := by
      rw [enorm_inv (by positivity)]; simp
    rw [h5]
    calc _ ≤ (n : ENNReal)⁻¹ * (n * eLpNorm f 1 μ) := by gcongr
      _ = _ := by rw [← mul_assoc, ENNReal.inv_mul_cancel (by simpa using hn.ne') (by simp), one_mul]
  have hFm : AEStronglyMeasurable F μ := aestronglyMeasurable_of_tendsto_ae atTop hAm hlim
  have hFn : eLpNorm F 1 μ ≤ eLpNorm f 1 μ :=
    (Lp.eLpNorm_lim_le_liminf_eLpNorm hAm F hFm hlim).trans
      (liminf_le_of_le (by isBoundedDefault) fun b hb => by
        obtain ⟨n, hn⟩ := hb.exists; exact hn.trans (hAn n))
  have hfn : eLpNorm f 1 μ < ⊤ := (memLp_one_iff_integrable.2 hf).eLpNorm_lt_top
  have hFi : Integrable F μ := by
    refine ⟨hFm, ?_⟩
    rw [hasFiniteIntegral_def, ← eLpNorm_one_eq_lintegral_enorm hFm]
    exact hFn.trans_lt hfn
  refine ⟨F, hFi, hinv, hlim, ?_, fun B hB hBT hBf => ?_⟩
  · have h1 := ENNReal.toReal_mono hfn.ne hFn
    rw [eLpNorm_one_eq_lintegral_enorm hFm, eLpNorm_one_eq_lintegral_enorm hf.1, ← integral_norm_eq_lintegral_enorm hFm,
      ← integral_norm_eq_lintegral_enorm hf.1] at h1
    exact h1
  · have hT' := hT.restrict_preimage hB
    rw [hBT] at hT'
    haveI : IsFiniteMeasure (μ.restrict B) := ⟨by rw [Measure.restrict_apply_univ]; exact hBf⟩
    have h1 : F =ᵐ[μ.restrict B] (μ.restrict B)[f | MeasurableSpace.invariants T] := by
      filter_upwards [birkhoff hT' hf.restrict, ae_restrict_of_ae hlim] with x h2 h3
      exact tendsto_nhds_unique h3 h2
    rw [integral_congr_ae h1, integral_condExp (MeasurableSpace.invariants_le T)]

end Thousand.Birkhoff
