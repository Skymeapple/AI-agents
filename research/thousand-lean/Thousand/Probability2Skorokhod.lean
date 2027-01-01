import Mathlib.MeasureTheory.Measure.Portmanteau
import Mathlib.Probability.ConditionalProbability
import Mathlib.Probability.ProductMeasure
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Tactic

/-!
# Skorokhod's representation theorem
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Filter Topology Set
open scoped ENNReal

universe u

namespace Thousand.Skorokhod

section Coupling

variable {S : Type u} [MeasurableSpace S]

theorem lintegral_fiber (μ : Measure S) {i : S → ℕ} (hi : Measurable i) (f : ℕ → ℝ≥0∞) {E : Set S}
    (hE : MeasurableSet E) : ∫⁻ x in E, f (i x) ∂μ = ∑' j, f j * μ (i ⁻¹' {j} ∩ E) := by
  rw [← lintegral_map (f := f) (Measurable.of_discrete) hi, lintegral_countable']
  refine tsum_congr fun j => ?_
  rw [Measure.map_apply hi (measurableSet_singleton j), Measure.restrict_apply (hi (measurableSet_singleton j))]

/-- Splitting a probability measure `μ`: if `p ν (A j) ≤ μ (A j)` for the sets `A j = i ⁻¹' {j}` of a
countable measurable partition and `p + q = 1`, `q ≠ 0`, then `μ` is the mixture, with weight `p`, of
measures concentrated on the sets `A j`, chosen with probabilities `ν (A j)`, and, with weight `q`, of
another probability measure. -/
theorem exists_splitting (μ ν : Measure S) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] {i : S → ℕ}
    (hi : Measurable i) {p q : ℝ≥0∞} (hpq : p + q = 1) (hq : q ≠ 0)
    (h : ∀ j, p * ν (i ⁻¹' {j}) ≤ μ (i ⁻¹' {j})) :
    ∃ l : Option ℕ → Measure S, (∀ o, IsProbabilityMeasure (l o)) ∧
      (∀ x, l (some (i x)) (i ⁻¹' {i x})ᶜ = 0) ∧
      ∀ E, MeasurableSet E → p * ∫⁻ x, l (some (i x)) E ∂ν + q * l none E = μ E := by
  classical
  have hA (j : ℕ) : MeasurableSet (i ⁻¹' {j}) := hi (measurableSet_singleton j)
  have hS : Nonempty S := nonempty_of_isProbabilityMeasure μ
  have hqt : q ≠ ∞ := ne_top_of_le_ne_top ENNReal.one_ne_top (hpq ▸ le_add_self)
  let l' : ℕ → Measure S := fun j => if μ (i ⁻¹' {j}) = 0 then
    Measure.dirac (if h : (i ⁻¹' {j}).Nonempty then h.some else Classical.arbitrary S) else μ[|i ⁻¹' {j}]
  have hl' (j : ℕ) : IsProbabilityMeasure (l' j) := by
    simp only [l']; split
    · infer_instance
    · next h1 => exact cond_isProbabilityMeasure h1
  let w : ℕ → ℝ≥0∞ := fun j => q⁻¹ * (1 - p * ν (i ⁻¹' {j}) / μ (i ⁻¹' {j}))
  let l₀ : Measure S := μ.withDensity fun x => w (i x)
  have key (E : Set S) (hE : MeasurableSet E) : p * ∫⁻ x, l' (i x) E ∂ν + q * l₀ E = μ E := by
    have h1 := lintegral_fiber ν hi (fun j => l' j E) MeasurableSet.univ
    simp only [Measure.restrict_univ, inter_univ] at h1
    have h2 := lintegral_fiber μ hi (fun _ => 1) hE
    simp only [one_mul, lintegral_one, Measure.restrict_apply_univ] at h2
    rw [h1, withDensity_apply _ hE, lintegral_fiber μ hi w hE, ← ENNReal.tsum_mul_left,
      ← ENNReal.tsum_mul_left, ← ENNReal.tsum_add, h2]
    refine tsum_congr fun j => ?_
    by_cases h3 : μ (i ⁻¹' {j}) = 0
    · have h4 : μ (i ⁻¹' {j} ∩ E) = 0 := measure_mono_null inter_subset_left h3
      have h5 : p * ν (i ⁻¹' {j}) = 0 := le_antisymm (h3 ▸ h j) zero_le
      rw [h4, mul_zero, mul_zero, add_zero, mul_left_comm, h5, mul_zero]
    · have h4 : l' j E = (μ (i ⁻¹' {j}))⁻¹ * μ (i ⁻¹' {j} ∩ E) := by
        simp only [l', if_neg h3]; exact cond_apply (hA j) _ _
      have h5 : p * ν (i ⁻¹' {j}) / μ (i ⁻¹' {j}) ≤ 1 :=
        ENNReal.div_le_of_le_mul (by rw [one_mul]; exact h j)
      calc p * (l' j E * ν (i ⁻¹' {j})) + q * (w j * μ (i ⁻¹' {j} ∩ E))
          = (p * ν (i ⁻¹' {j}) / μ (i ⁻¹' {j})) * μ (i ⁻¹' {j} ∩ E) +
            (q * q⁻¹) * ((1 - p * ν (i ⁻¹' {j}) / μ (i ⁻¹' {j})) * μ (i ⁻¹' {j} ∩ E)) := by
            rw [h4]; simp only [w, ENNReal.div_eq_inv_mul]; ring
        _ = μ (i ⁻¹' {j} ∩ E) := by
            rw [ENNReal.mul_inv_cancel hq hqt, one_mul, ← add_mul, add_tsub_cancel_of_le h5, one_mul]
  refine ⟨fun o => o.elim l₀ l', ?_, ?_, key⟩
  · rintro (_ | j)
    · refine ⟨?_⟩
      have h1 := key univ MeasurableSet.univ
      simp only [measure_univ, lintegral_one, mul_one] at h1
      have hp : p ≠ ∞ := ne_top_of_le_ne_top ENNReal.one_ne_top (hpq ▸ le_self_add)
      have h2 : q * l₀ univ = q * 1 := by
        rw [mul_one]; exact (ENNReal.add_right_inj hp).1 (h1.trans hpq.symm)
      exact (ENNReal.mul_right_inj hq hqt).1 h2
    · exact hl' j
  · intro x
    show l' (i x) _ = 0
    have hne : (i ⁻¹' {i x}).Nonempty := ⟨x, rfl⟩
    simp only [l']
    split_ifs with h1
    · rw [Measure.dirac_apply' _ (hA _).compl]
      exact indicator_of_notMem (fun h => absurd hne.some_mem h) _
    · rw [cond_apply (hA _), inter_compl_self, measure_empty, mul_zero]

end Coupling

/-- The countable index set carries the discrete `σ`-algebra. -/
local instance : MeasurableSpace (Option ℕ) := ⊤

local instance : DiscreteMeasurableSpace (Option ℕ) := ⟨fun _ => trivial⟩

variable {S : Type u} [MetricSpace S] [MeasurableSpace S] [BorelSpace S]

/-- Finite partitions into small sets with null boundaries and one remaining set of small measure. -/
theorem exists_partition (ν : Measure S) [IsProbabilityMeasure ν] {s : Set S}
    (hs : TopologicalSpace.IsSeparable s) (hν : ν sᶜ = 0) {ε : ℝ} (hε : 0 < ε) :
    ∃ (k : ℕ) (i : S → ℕ), Measurable i ∧ (∀ x, i x ≤ k) ∧ (∀ j, ν (frontier (i ⁻¹' {j})) = 0) ∧
      ν (i ⁻¹' {0}) < ENNReal.ofReal ε ∧ ∀ x y, i x = i y → i x ≠ 0 → dist x y < ε := by
  classical
  have hSne : Nonempty S := nonempty_of_isProbabilityMeasure ν
  obtain ⟨c, hc, hsc⟩ := hs
  have hcne : c.Nonempty := by
    rw [← closure_nonempty_iff]
    refine Set.Nonempty.mono hsc (nonempty_iff_ne_empty.2 fun h => ?_)
    rw [h, compl_empty, measure_univ] at hν; exact one_ne_zero hν
  obtain ⟨d, rfl⟩ := hc.exists_eq_range hcne
  have hr (n : ℕ) : ∃ r ∈ Ioo (ε / 4) (ε / 2), ν (frontier (Metric.ball (d n) r)) = 0 := by
    obtain ⟨r, hr, h⟩ := exists_null_frontier_thickening ν {d n} (show ε / 4 < ε / 2 by linarith)
    exact ⟨r, hr, by rwa [Metric.thickening_singleton] at h⟩
  choose r hr hfr using hr
  set B : ℕ → Set S := fun n => Metric.ball (d n) (r n)
  have hcov : s ⊆ ⋃ n, B n := fun x hx => by
    obtain ⟨_, ⟨n, rfl⟩, hn⟩ := Metric.mem_closure_iff.1 (hsc hx) (ε / 4) (by linarith)
    exact mem_iUnion.2 ⟨n, hn.trans (hr n).1⟩
  have hU : ν (⋃ n, B n) = 1 := by
    have h1 : ν (⋃ n, B n)ᶜ = 0 := measure_mono_null (compl_subset_compl.2 hcov) hν
    exact (prob_compl_eq_zero_iff (MeasurableSet.iUnion fun n => Metric.isOpen_ball.measurableSet)).1 h1
  have hlim : Tendsto (fun k => ν (⋃ n < k, B n)ᶜ) atTop (𝓝 0) := by
    have hanti : Antitone fun k : ℕ => (⋃ n < k, B n)ᶜ := fun a b hab => by
      refine compl_subset_compl.2 fun x hx => ?_
      obtain ⟨n, hn, h⟩ := mem_iUnion₂.1 hx
      exact mem_iUnion₂.2 ⟨n, hn.trans_le hab, h⟩
    have hm : ∀ k : ℕ, NullMeasurableSet (⋃ n < k, B n)ᶜ ν := fun k =>
      (MeasurableSet.biUnion (to_countable _) fun n _ =>
        Metric.isOpen_ball.measurableSet).compl.nullMeasurableSet
    have := tendsto_measure_iInter_atTop (μ := ν) hm hanti ⟨0, measure_ne_top _ _⟩
    have e : ν (⋂ k : ℕ, (⋃ n < k, B n)ᶜ) = 0 := by
      refine measure_mono_null (fun x hx => ?_) ((prob_compl_eq_zero_iff
        (MeasurableSet.iUnion fun n => Metric.isOpen_ball.measurableSet)).2 hU)
      intro hx'
      obtain ⟨n, hn⟩ := mem_iUnion.1 hx'
      exact (mem_iInter.1 hx (n + 1)) (mem_iUnion₂.2 ⟨n, n.lt_succ_self, hn⟩)
    rwa [e] at this
  obtain ⟨k, hk⟩ := (hlim.eventually_lt_const (ENNReal.ofReal_pos.2 hε)).exists
  let i : S → ℕ := fun x => if h : ∃ n, n < k ∧ x ∈ B n then Nat.find h + 1 else 0
  have hi_eq (x y : S) (h : ∀ n < k, (y ∈ B n ↔ x ∈ B n)) : i y = i x := by
    have e : (fun n => n < k ∧ y ∈ B n) = fun n => n < k ∧ x ∈ B n := by
      ext n; exact and_congr_right (h n)
    simp only [i]
    by_cases h1 : ∃ n, n < k ∧ x ∈ B n
    · have h2 : ∃ n, n < k ∧ y ∈ B n := by obtain ⟨n, hn, hx⟩ := h1; exact ⟨n, hn, (h n hn).2 hx⟩
      rw [dif_pos h1, dif_pos h2]
      congr 1
      exact Nat.find_congr' fun {n} => and_congr_right (h n)
    · have h2 : ¬ ∃ n, n < k ∧ y ∈ B n := fun ⟨n, hn, hx⟩ => h1 ⟨n, hn, (h n hn).1 hx⟩
      rw [dif_neg h1, dif_neg h2]
  have hile (x : S) : i x ≤ k := by
    simp only [i]; split_ifs with h
    · exact (Nat.find_spec h).1
    · exact Nat.zero_le _
  have himem (x : S) (h0 : i x ≠ 0) : x ∈ B (i x - 1) := by
    have h : ∃ n, n < k ∧ x ∈ B n := by
      by_contra h; exact h0 (dif_neg h)
    have e : i x - 1 = Nat.find h := by simp only [i, dif_pos h]; rfl
    rw [e]; exact (Nat.find_spec h).2
  have hi0 (x : S) (h0 : i x = 0) : x ∈ (⋃ n < k, B n)ᶜ := by
    intro hx
    obtain ⟨n, hn, hx⟩ := mem_iUnion₂.1 hx
    have h : ∃ n, n < k ∧ x ∈ B n := ⟨n, hn, hx⟩
    simp only [i, dif_pos h] at h0
    exact Nat.succ_ne_zero _ h0
  have himeas : Measurable i := by
    have h1 : Measurable fun x => fun n : Fin k => (x ∈ B n : Prop) :=
      measurable_pi_iff.2 fun n => measurable_to_prop (by
        have : (fun x => x ∈ B n) ⁻¹' {True} = B n := by ext; simp
        rw [this]; exact Metric.isOpen_ball.measurableSet)
    refine measurable_to_countable' fun j => ?_
    have : i ⁻¹' {j} = (fun x => fun n : Fin k => (x ∈ B n : Prop)) ⁻¹'
        ((fun x => fun n : Fin k => (x ∈ B n : Prop)) '' (i ⁻¹' {j})) := by
      refine subset_antisymm (subset_preimage_image _ _) ?_
      rintro x ⟨y, hy, hxy⟩
      have : i x = i y := hi_eq y x fun n hn => by
        have := congrFun hxy ⟨n, hn⟩
        exact (iff_of_eq this).symm
      exact this.trans hy
    rw [this]
    exact h1 (Set.toFinite _).measurableSet
  refine ⟨k, i, himeas, hile, fun j => ?_, (measure_mono (show i ⁻¹' {0} ⊆ _ from hi0)).trans_lt hk, fun x y hxy h0 => ?_⟩
  · refine measure_mono_null (t := ⋃ n : ℕ, frontier (B n)) (fun x hx => ?_)
      (measure_iUnion_null fun n => hfr n)
    by_contra hcon
    simp only [mem_iUnion, not_exists] at hcon
    have h1 : ∀ᶠ y in 𝓝 x, ∀ n < k, (y ∈ B n ↔ x ∈ B n) := by
      refine (Set.finite_lt_nat k).eventually_all.2 fun n _ => ?_
      by_cases hxB : x ∈ B n
      · filter_upwards [Metric.isOpen_ball.mem_nhds hxB] with y hy using iff_of_true hy hxB
      · have h2 : x ∉ closure (B n) := fun h => hcon n
          ⟨h, by rwa [Metric.isOpen_ball.interior_eq]⟩
        filter_upwards [isClosed_closure.isOpen_compl.mem_nhds h2] with y hy
        exact iff_of_false (fun h => hy (subset_closure h)) hxB
    have h2 : ∀ᶠ y in 𝓝 x, i y = i x := h1.mono fun y hy => hi_eq x y hy
    by_cases hj : i x = j
    · exact hx.2 (mem_interior_iff_mem_nhds.2 (h2.mono fun y hy => hy.trans hj))
    · obtain ⟨y, hy, hy'⟩ := (mem_closure_iff_nhds.1 hx.1) _ h2
      exact hj (hy.symm.trans hy')
  · have h1 := himem x h0
    have h2 := himem y (hxy ▸ h0)
    rw [← hxy] at h2
    have h3 := (hr (i x - 1)).2
    calc dist x y ≤ dist x (d (i x - 1)) + dist y (d (i x - 1)) := dist_triangle_right _ _ _
      _ < r (i x - 1) + r (i x - 1) := add_lt_add h1 h2
      _ < ε := by linarith

/-- Q401905, **Skorokhod's representation theorem**: let `μ n` be Borel probability measures on a metric
space `S` which converge weakly to `ν`, and let `ν` be concentrated on a separable set (this is automatic if
`S` is separable). Then there are random elements `X n` and `X` of `S`, defined on a common
probability space, such that `X n` has law `μ n`, `X` has law `ν` and `X n ω → X ω` for almost all `ω`. -/
theorem skorokhod (μ : ℕ → ProbabilityMeasure S) (ν : ProbabilityMeasure S) {s : Set S}
    (hs : TopologicalSpace.IsSeparable s) (hν : (ν : Measure S) sᶜ = 0) (h : Tendsto μ atTop (𝓝 ν)) :
    ∃ (Ω : Type u) (_ : MeasurableSpace Ω) (P : Measure Ω) (X : ℕ → Ω → S) (X₀ : Ω → S),
      IsProbabilityMeasure P ∧ (∀ n, Measurable (X n)) ∧ Measurable X₀ ∧ (∀ n, P.map (X n) = μ n) ∧
      P.map X₀ = ν ∧ ∀ᵐ ω ∂P, Tendsto (fun n => X n ω) atTop (𝓝 (X₀ ω)) := by
  classical
  obtain ⟨δ, hδ⟩ : ∃ δ : ℕ → ℝ, δ = fun m => (1 / 2) ^ m := ⟨_, rfl⟩
  have hδ0 (m : ℕ) : 0 < δ m := by rw [hδ]; positivity
  have hδ1 (m : ℕ) : δ m ≤ 1 := by rw [hδ]; exact pow_le_one₀ (by norm_num) (by norm_num)
  have hδlim : Tendsto δ atTop (𝓝 0) := by
    rw [hδ]; exact tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
  choose k i himeas hile hfr hi0 hdist using fun m => exists_partition (ν : Measure S) hs hν (hδ0 m)
  let p : ℕ → ℝ≥0∞ := fun m => ENNReal.ofReal (1 - δ m)
  let q : ℕ → ℝ≥0∞ := fun m => ENNReal.ofReal (δ m)
  have hpq (m : ℕ) : p m + q m = 1 := by
    rw [← ENNReal.ofReal_add (by linarith [hδ1 m]) (hδ0 m).le]; simp
  have hq (m : ℕ) : q m ≠ 0 := (ENNReal.ofReal_pos.2 (hδ0 m)).ne'
  let Q : ℕ → ℕ → Prop := fun n m => ∀ j, p m * (ν : Measure S) (i m ⁻¹' {j}) ≤ (μ n : Measure S) (i m ⁻¹' {j})
  have hQ0 (n : ℕ) : Q n 0 := fun j => by simp [p, hδ]
  have hQev (m : ℕ) : ∀ᶠ n in atTop, Q n m := by
    have h1 : ∀ᶠ n in atTop, ∀ j ≤ k m,
        p m * (ν : Measure S) (i m ⁻¹' {j}) ≤ (μ n : Measure S) (i m ⁻¹' {j}) := by
      refine (Set.finite_le_nat (k m)).eventually_all.2 fun j _ => ?_
      by_cases h0 : (ν : Measure S) (i m ⁻¹' {j}) = 0
      · exact Eventually.of_forall fun n => by rw [h0, mul_zero]; exact zero_le
      · have h2 := ProbabilityMeasure.tendsto_measure_of_null_frontier_of_tendsto' h (hfr m j)
        refine (h2.eventually_const_lt ?_).mono fun n hn => hn.le
        have hp1 : p m < 1 := by
          simp only [p]
          rw [ENNReal.ofReal_lt_one]; linarith [hδ0 m]
        calc p m * (ν : Measure S) (i m ⁻¹' {j}) < 1 * (ν : Measure S) (i m ⁻¹' {j}) :=
              (ENNReal.mul_lt_mul_iff_left h0 (measure_ne_top _ _)).2 hp1
          _ = _ := one_mul _
    filter_upwards [h1] with n hn j
    by_cases hj : j ≤ k m
    · exact hn j hj
    · have : i m ⁻¹' {j} = ∅ := eq_empty_of_forall_notMem fun x hx => hj (hx ▸ hile m x)
      simp [this]
  -- the level used for the `n`-th measure
  let m : ℕ → ℕ := fun n => Nat.findGreatest (Q n) n
  have hm (n : ℕ) : Q n (m n) := Nat.findGreatest_spec (P := Q n) (Nat.zero_le n) (hQ0 n)
  have hmlim : Tendsto m atTop atTop := tendsto_atTop.2 fun M => by
    filter_upwards [hQev M, eventually_ge_atTop M] with n h1 h2
    exact Nat.le_findGreatest h2 h1
  choose l hlp hlc hlE using fun n =>
    exists_splitting (μ n : Measure S) (ν : Measure S) (himeas (m n)) (hpq (m n)) (hq (m n)) (hm n)
  let U : Measure ℝ := volume.restrict (Ioc 0 1)
  have hUp : IsProbabilityMeasure U := ⟨by simp [U]⟩
  let L : Measure (ℕ × Option ℕ → S) := Measure.infinitePi fun a => l a.1 a.2
  have : ∀ a : ℕ × Option ℕ, IsProbabilityMeasure (l a.1 a.2) := fun a => hlp a.1 a.2
  let P : Measure ((ℝ × S) × (ℕ × Option ℕ → S)) := (U.prod (ν : Measure S)).prod L
  let o : ℕ → ℝ × S → Option ℕ := fun n b => if δ (m n) < b.1 then some (i (m n) b.2) else none
  have ho (n : ℕ) : Measurable (o n) :=
    Measurable.ite (measurableSet_lt measurable_const measurable_fst)
      ((Measurable.of_discrete (f := (some : ℕ → Option ℕ))).comp ((himeas _).comp measurable_snd))
      measurable_const
  let X : ℕ → (ℝ × S) × (ℕ × Option ℕ → S) → S := fun n ω => ω.2 (n, o n ω.1)
  have hX (n : ℕ) : Measurable (X n) := by
    have h1 : Measurable fun z : (ℕ × Option ℕ → S) × Option ℕ => z.1 (n, z.2) :=
      measurable_from_prod_countable_left fun a => measurable_pi_apply (n, a)
    exact h1.comp (measurable_snd.prodMk ((ho n).comp measurable_fst))
  have hev (a : ℕ × Option ℕ) : L.map (fun y => y a) = l a.1 a.2 :=
    (measurePreserving_eval_infinitePi (fun a : ℕ × Option ℕ => l a.1 a.2) a).map_eq
  refine ⟨_, inferInstance, P, X, fun ω => ω.1.2, inferInstance, hX, by fun_prop, fun n => ?_, ?_, ?_⟩
  · -- the law of `X n`
    ext E hE
    rw [Measure.map_apply (hX n) hE, Measure.prod_apply (hX n hE)]
    have h1 (b : ℝ × S) : L (Prod.mk b ⁻¹' (X n ⁻¹' E)) = l n (o n b) E := by
      rw [← hev (n, o n b), Measure.map_apply (measurable_pi_apply _) hE]; rfl
    simp_rw [h1]
    have hmo : Measurable fun b : ℝ × S => l n (o n b) E :=
      (Measurable.of_discrete (f := fun a : Option ℕ => l n a E)).comp (ho n)
    rw [lintegral_prod _ hmo.aemeasurable]
    have h2 (t : ℝ) : ∫⁻ x, l n (o n (t, x)) E ∂(ν : Measure S) =
        (Ioi (δ (m n))).indicator (fun _ => ∫⁻ x, l n (some (i (m n) x)) E ∂(ν : Measure S)) t +
          (Iic (δ (m n))).indicator (fun _ => l n none E) t := by
      by_cases ht : δ (m n) < t
      · rw [indicator_of_mem (show t ∈ Ioi _ from ht), indicator_of_notMem (by simpa using ht), add_zero]
        simp only [o, if_pos ht]
      · rw [indicator_of_notMem (by simpa using ht), indicator_of_mem (by simpa using ht), zero_add]
        simp only [o, if_neg ht, lintegral_const, measure_univ, mul_one]
    simp_rw [h2]
    rw [lintegral_add_left (measurable_const.indicator measurableSet_Ioi),
      lintegral_indicator_const measurableSet_Ioi, lintegral_indicator_const measurableSet_Iic]
    have e1 : U (Ioi (δ (m n))) = p (m n) := by
      have : Ioi (δ (m n)) ∩ Ioc 0 1 = Ioc (δ (m n)) 1 := by
        ext t; simp only [mem_inter_iff, mem_Ioi, mem_Ioc]
        constructor
        · rintro ⟨h1, -, h2⟩; exact ⟨h1, h2⟩
        · rintro ⟨h1, h2⟩; exact ⟨h1, (hδ0 _).trans h1, h2⟩
      rw [Measure.restrict_apply measurableSet_Ioi, this, Real.volume_Ioc]
    have e2 : U (Iic (δ (m n))) = q (m n) := by
      have : Iic (δ (m n)) ∩ Ioc 0 1 = Ioc 0 (δ (m n)) := by
        ext t; simp only [mem_inter_iff, mem_Iic, mem_Ioc]
        constructor
        · rintro ⟨h1, h2, -⟩; exact ⟨h2, h1⟩
        · rintro ⟨h1, h2⟩; exact ⟨h2, h1, h2.trans (hδ1 _)⟩
      rw [Measure.restrict_apply measurableSet_Iic, this, Real.volume_Ioc, sub_zero]
    rw [e1, e2, mul_comm, mul_comm (l n none E)]
    exact hlE n E hE
  · show ((U.prod (ν : Measure S)).prod L).map (Prod.snd ∘ Prod.fst) = ν
    rw [← Measure.map_map measurable_snd measurable_fst, Measure.map_fst_prod, measure_univ, one_smul,
      Measure.map_snd_prod, measure_univ, one_smul]
  · -- almost sure convergence
    have a1 : ∀ᵐ b ∂(U.prod (ν : Measure S)), 0 < b.1 ∧ ∀ᶠ M in atTop, i M b.2 ≠ 0 := by
      have b1 : ∀ᵐ t ∂U, 0 < t := by
        filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht using ht.1
      have b2 : ∀ᵐ x ∂(ν : Measure S), ∀ᶠ M in atTop, i M x ≠ 0 := by
        have hsum : ∑' M, (ν : Measure S) (i M ⁻¹' {0}) ≠ ∞ := by
          refine ne_top_of_le_ne_top ?_ (ENNReal.tsum_le_tsum fun M => (hi0 M).le)
          rw [← ENNReal.ofReal_tsum_of_nonneg (fun M => (hδ0 M).le)
            (by rw [hδ]; exact summable_geometric_of_lt_one (by norm_num) (by norm_num))]
          exact ENNReal.ofReal_ne_top
        exact ae_eventually_notMem hsum
      exact (Measure.quasiMeasurePreserving_fst.ae b1).and (Measure.quasiMeasurePreserving_snd.ae b2)
    have a2 : ∀ᵐ ω ∂P, ∀ n, δ (m n) < ω.1.1 → i (m n) (X n ω) = i (m n) ω.1.2 := by
      rw [ae_all_iff]; intro n
      have hmeas : MeasurableSet {ω : (ℝ × S) × (ℕ × Option ℕ → S) |
          δ (m n) < ω.1.1 → i (m n) (X n ω) = i (m n) ω.1.2} := by
        have c1 : MeasurableSet {ω : (ℝ × S) × (ℕ × Option ℕ → S) | δ (m n) < ω.1.1} :=
          measurableSet_lt measurable_const (by fun_prop)
        have c2 : MeasurableSet {ω : (ℝ × S) × (ℕ × Option ℕ → S) | i (m n) (X n ω) = i (m n) ω.1.2} :=
          measurableSet_eq_fun ((himeas _).comp (hX n))
            ((himeas _).comp (measurable_snd.comp measurable_fst))
        have := c1.compl.union c2
        convert this using 1
        ext ω; simp only [mem_ofPred_eq, mem_union, mem_compl_iff]; tauto
      refine (Measure.ae_prod_iff_ae_ae hmeas).2 (ae_of_all _ fun b => ?_)
      by_cases hb : δ (m n) < b.1
      · have h1 : ∀ᵐ x ∂(l n (some (i (m n) b.2))), i (m n) x = i (m n) b.2 := hlc n b.2
        have h2 : ∀ᵐ y ∂L, i (m n) (y (n, some (i (m n) b.2))) = i (m n) b.2 :=
          (measurePreserving_eval_infinitePi (fun a : ℕ × Option ℕ => l a.1 a.2)
            (n, some (i (m n) b.2))).quasiMeasurePreserving.ae h1
        filter_upwards [h2] with y hy _
        simp only [X, o, if_pos hb]; exact hy
      · exact ae_of_all _ fun y h => absurd h hb
    filter_upwards [Measure.quasiMeasurePreserving_fst.ae a1, a2] with ω h1 h2
    rw [tendsto_iff_dist_tendsto_zero]
    refine squeeze_zero' (Eventually.of_forall fun n => dist_nonneg) ?_ (hδlim.comp hmlim)
    filter_upwards [hmlim.eventually h1.2, (hδlim.comp hmlim).eventually_lt_const h1.1] with n h3 h4
    have h5 := h2 n h4
    exact (hdist (m n) _ _ h5 (h5 ▸ h3)).le

end Thousand.Skorokhod
