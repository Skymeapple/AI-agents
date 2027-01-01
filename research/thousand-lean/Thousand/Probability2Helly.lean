import Mathlib.Probability.CDF
import Mathlib.MeasureTheory.Measure.Portmanteau
import Mathlib.Order.Monotone.Extension
import Mathlib.Topology.EMetricSpace.VariationOnFromTo
import Mathlib.Topology.Sequences
import Mathlib.Topology.Algebra.Module.Cardinality
import Mathlib.Tactic

/-!
# Helly's selection theorem and the Helly–Bray theorem
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Filter Topology Set

namespace Thousand.Helly

/-- Diagonal argument: a sequence of functions with values in `[a, b]` has a subsequence converging at each
point of a given countable set. -/
theorem exists_subseq_countable {α : Type*} {D : Set α} (hD : D.Countable) (f : ℕ → α → ℝ) {a b : ℝ}
    (hf : ∀ n, ∀ x ∈ D, f n x ∈ Icc a b) :
    ∃ φ : ℕ → ℕ, StrictMono φ ∧ ∀ x ∈ D, ∃ l, Tendsto (fun n => f (φ n) x) atTop (𝓝 l) := by
  have := hD.to_subtype
  have hK : IsCompact (univ.pi fun _ : D => Icc a b) := isCompact_univ_pi fun _ => isCompact_Icc
  obtain ⟨g, -, φ, hφ, hlim⟩ := hK.isSeqCompact (x := fun n (x : D) => f n x)
    fun n x _ => hf n x x.2
  exact ⟨φ, hφ, fun x hx => ⟨g ⟨x, hx⟩, (tendsto_pi_nhds.1 hlim) ⟨x, hx⟩⟩⟩

theorem selection_real (f : ℕ → ℝ → ℝ) (hm : ∀ n, Monotone (f n)) {a b : ℝ}
    (hf : ∀ n x, f n x ∈ Icc a b) :
    ∃ φ : ℕ → ℕ, StrictMono φ ∧ ∀ x, ∃ l, Tendsto (fun n => f (φ n) x) atTop (𝓝 l) := by
  obtain ⟨φ, hφ, hq⟩ := exists_subseq_countable (D := range ((↑) : ℚ → ℝ)) (countable_range _) f
    fun n x _ => hf n x
  set g : ℕ → ℝ → ℝ := fun n => f (φ n)
  have hU (x : ℝ) : IsBoundedUnder (· ≤ ·) atTop fun n => g n x :=
    isBoundedUnder_of ⟨b, fun n => (hf _ x).2⟩
  have hL (x : ℝ) : IsBoundedUnder (· ≥ ·) atTop fun n => g n x :=
    isBoundedUnder_of ⟨a, fun n => (hf _ x).1⟩
  set N := {x : ℝ | liminf (fun n => g n x) atTop < limsup (fun n => g n x) atTop} with hN
  have hlt {x y : ℝ} (hxy : x < y) : limsup (fun n => g n x) atTop ≤ liminf (fun n => g n y) atTop := by
    obtain ⟨q, hxq, hqy⟩ := exists_rat_btwn hxy
    obtain ⟨l, hl⟩ := hq q ⟨q, rfl⟩
    refine le_trans (b := l) ?_ ?_
    · rw [← hl.limsup_eq]
      exact limsup_le_limsup (Eventually.of_forall fun n => hm _ hxq.le) (hL x).isCoboundedUnder_le
        hl.isBoundedUnder_le
    · rw [← hl.liminf_eq]
      exact liminf_le_liminf (Eventually.of_forall fun n => hm _ hqy.le) hl.isBoundedUnder_ge
        (hU y).isCoboundedUnder_ge
  have hNc : N.Countable := by
    have hex : ∀ x ∈ N, ∃ q : ℚ, liminf (fun n => g n x) atTop < q ∧ (q : ℝ) < limsup (fun n => g n x) atTop :=
      fun x hx => exists_rat_btwn hx
    choose! r hr using hex
    refine MapsTo.countable_of_injOn (f := r) (t := univ) (fun _ _ => mem_univ _) ?_ countable_univ
    intro x hx y hy hxy
    by_contra hne
    rcases lt_or_gt_of_ne hne with h | h
    · have := (hr x hx).2.trans_le (hlt h) |>.trans (hr y hy).1
      rw [hxy] at this; exact lt_irrefl _ this
    · have := (hr y hy).2.trans_le (hlt h) |>.trans (hr x hx).1
      rw [hxy] at this; exact lt_irrefl _ this
  obtain ⟨ψ, hψ, hconv⟩ := exists_subseq_countable hNc g fun n x _ => hf _ x
  refine ⟨φ ∘ ψ, hφ.comp hψ, fun x => ?_⟩
  by_cases hx : x ∈ N
  · exact hconv x hx
  · refine ⟨limsup (fun n => g n x) atTop, ?_⟩
    have h1 : Tendsto (fun n => g n x) atTop (𝓝 (limsup (fun n => g n x) atTop)) :=
      tendsto_of_le_liminf_of_limsup_le (not_lt.1 hx) le_rfl (hU x) (hL x)
    exact h1.comp hψ.tendsto_atTop

/-- Q3984017, **Helly's selection theorem**: a sequence of increasing functions on a set `I` of real
numbers (for example an interval) which is uniformly bounded, `a ≤ f n ≤ b`, has a subsequence that
converges at every point of `I`; the limit is again increasing. -/
theorem helly_selection {I : Set ℝ} (f : ℕ → ℝ → ℝ) (hm : ∀ n, MonotoneOn (f n) I) {a b : ℝ}
    (hf : ∀ n, ∀ x ∈ I, f n x ∈ Icc a b) :
    ∃ (φ : ℕ → ℕ) (g : ℝ → ℝ), StrictMono φ ∧ MonotoneOn g I ∧
      ∀ x ∈ I, Tendsto (fun n => f (φ n) x) atTop (𝓝 (g x)) := by
  have hext (n : ℕ) : ∃ F : ℝ → ℝ, Monotone F ∧ EqOn (f n) F I :=
    (hm n).exists_monotone_extension ⟨a, by rintro _ ⟨x, hx, rfl⟩; exact (hf n x hx).1⟩
      ⟨b, by rintro _ ⟨x, hx, rfl⟩; exact (hf n x hx).2⟩
  choose F hF hFf using hext
  rcases le_or_gt a b with hab | hab
  swap
  · have hI : I = ∅ := eq_empty_of_forall_notMem fun x hx => by
      have := hf 0 x hx; linarith [this.1, this.2]
    subst hI
    exact ⟨id, 0, strictMono_id, by simp [MonotoneOn], by simp⟩
  obtain ⟨φ, hφ, hconv⟩ := selection_real (fun n x => max a (min b (F n x)))
    (fun n x y hxy => max_le_max le_rfl (min_le_min le_rfl (hF n hxy))) (a := a) (b := b)
    fun n x => ⟨le_max_left _ _, max_le hab (min_le_left _ _)⟩
  choose g hg using hconv
  have hg' : ∀ x ∈ I, Tendsto (fun n => f (φ n) x) atTop (𝓝 (g x)) := fun x hx => by
    refine (hg x).congr fun n => ?_
    rw [← hFf _ hx, min_eq_right (hf _ x hx).2, max_eq_right (hf _ x hx).1]
  exact ⟨φ, g, hφ, fun x hx y hy hxy => le_of_tendsto_of_tendsto' (hg' x hx) (hg' y hy)
    fun n => hm _ hx hy hxy, hg'⟩

/-- Q3984017, **Helly's selection theorem** for functions of bounded variation: if the functions `f n` on a
set `I` of real numbers are uniformly bounded and their total variations on `I` are bounded by a common
constant `V`, a subsequence converges at every point of `I`, and the limit has variation at most `V`. -/
theorem helly_selection_boundedVariation {I : Set ℝ} (f : ℕ → ℝ → ℝ) {C V : NNReal}
    (hf : ∀ n, ∀ x ∈ I, |f n x| ≤ C) (hV : ∀ n, eVariationOn (f n) I ≤ V) :
    ∃ (φ : ℕ → ℕ) (g : ℝ → ℝ), StrictMono φ ∧ eVariationOn g I ≤ V ∧
      ∀ x ∈ I, Tendsto (fun n => f (φ n) x) atTop (𝓝 (g x)) := by
  rcases I.eq_empty_or_nonempty with rfl | ⟨c, hc⟩
  · exact ⟨id, 0, strictMono_id, by simp [eVariationOn.subsingleton], by simp⟩
  have hbv (n : ℕ) : LocallyBoundedVariationOn (f n) I :=
    BoundedVariationOn.locallyBoundedVariationOn (ne_top_of_le_ne_top (by simp) (hV n))
  set v : ℕ → ℝ → ℝ := fun n => variationOnFromTo (f n) I c
  have hv (n : ℕ) (x : ℝ) : v n x ∈ Icc (-(V : ℝ)) V := by
    have h1 (s : Set ℝ) : (eVariationOn (f n) (I ∩ s)).toReal ≤ V :=
      ENNReal.toReal_le_coe_of_le_coe ((eVariationOn.mono _ inter_subset_left).trans (hV n))
    have h2 (s : Set ℝ) : 0 ≤ (eVariationOn (f n) (I ∩ s)).toReal := ENNReal.toReal_nonneg
    simp only [v, variationOnFromTo]
    split_ifs
    · exact ⟨by linarith [h2 (Icc c x), V.coe_nonneg], h1 _⟩
    · exact ⟨by linarith [h1 (Icc x c)], by linarith [h2 (Icc x c), V.coe_nonneg]⟩
  obtain ⟨φ, g₁, hφ, -, h₁⟩ := helly_selection v
    (fun n => variationOnFromTo.monotoneOn (hbv n) hc) fun n x _ => hv n x
  obtain ⟨ψ, g₂, hψ, -, h₂⟩ := helly_selection (fun n x => v (φ n) x - f (φ n) x)
    (fun n => variationOnFromTo.sub_self_monotoneOn (hbv _) hc) (a := -V - C) (b := V + C)
    fun n x hx => by
      have h3 := hv (φ n) x; have h4 := abs_le.1 (hf (φ n) x hx)
      exact ⟨by linarith [h3.1, h4.2], by linarith [h3.2, h4.1]⟩
  have hlim : ∀ x ∈ I, Tendsto (fun n => f (φ (ψ n)) x) atTop (𝓝 (g₁ x - g₂ x)) := fun x hx => by
    refine (((h₁ x hx).comp hψ.tendsto_atTop).sub (h₂ x hx)).congr fun n => ?_
    simp
  refine ⟨φ ∘ ψ, fun x => g₁ x - g₂ x, hφ.comp hψ, ?_, hlim⟩
  by_contra! hcon
  obtain ⟨n, hn⟩ := (eVariationOn.lowerSemicontinuous_aux (F := fun n => f (φ (ψ n))) (p := atTop)
    hlim hcon).exists
  exact (hn.trans_le (hV _)).false

/-- The half-open intervals whose end points are continuity points of the function `F`. -/
def intervals (F : ℝ → ℝ) : Set (Set ℝ) :=
  {s | ∃ a b, ContinuousAt F a ∧ ContinuousAt F b ∧ s = Ioc a b}

/-- Q5709171, **Helly–Bray theorem**, with its converse: let `μ n` and `ν` be probability measures on `ℝ` with
distribution functions `F n` and `F`. Then `F n x → F x` at every continuity point `x` of `F` if and only
if `∫ g dF n → ∫ g dF` for every bounded continuous function `g`. -/
theorem helly_bray (μ : ℕ → Measure ℝ) [∀ n, IsProbabilityMeasure (μ n)] (ν : Measure ℝ)
    [IsProbabilityMeasure ν] :
    (∀ x, ContinuousAt (cdf ν) x → Tendsto (fun n => cdf (μ n) x) atTop (𝓝 (cdf ν x))) ↔
      ∀ g : ℝ → ℝ, Continuous g → (∃ C, ∀ x, |g x| ≤ C) →
        Tendsto (fun n => ∫ x, g x ∂μ n) atTop (𝓝 (∫ x, g x ∂ν)) := by
  let M : ℕ → ProbabilityMeasure ℝ := fun n => ⟨μ n, inferInstance⟩
  let N : ProbabilityMeasure ℝ := ⟨ν, inferInstance⟩
  have hweak : Tendsto M atTop (𝓝 N) ↔ ∀ g : ℝ → ℝ, Continuous g → (∃ C, ∀ x, |g x| ≤ C) →
      Tendsto (fun n => ∫ x, g x ∂μ n) atTop (𝓝 (∫ x, g x ∂ν)) := by
    rw [ProbabilityMeasure.tendsto_iff_forall_integral_tendsto]
    refine ⟨fun h g hg ⟨C, hC⟩ => h (BoundedContinuousFunction.ofNormedAddCommGroup g hg C hC), fun h g => ?_⟩
    exact h g g.continuous ⟨‖g‖, fun x => g.norm_coe_le_norm x⟩
  rw [← hweak]
  constructor
  · intro h
    have hmeas (ρ : Measure ℝ) [IsProbabilityMeasure ρ] (a b : ℝ) :
        ρ.real (Ioc a b) = if a ≤ b then cdf ρ b - cdf ρ a else 0 := by
      split_ifs with hab
      · rw [cdf_eq_real, cdf_eq_real, ← Iic_sdiff_Iic, measureReal_sdiff (Iic_subset_Iic.2 hab)
          measurableSet_Iic]
      · rw [Ioc_eq_empty (fun h => hab h.le), measureReal_empty]
    have hdense : Dense {x | ContinuousAt (cdf ν) x} := by
      have := Set.Countable.dense_compl ℝ (monotone_cdf ν).countable_not_continuousAt
      simpa [compl_ofPred] using this
    refine IsPiSystem.tendsto_probabilityMeasure_of_tendsto_of_mem (S := intervals (cdf ν)) ?_ ?_ ?_ ?_
    · rintro _ ⟨a, b, ha, hb, rfl⟩ _ ⟨c, d, hc, hd, rfl⟩ -
      refine ⟨max a c, min b d, ?_, ?_, Ioc_inter_Ioc⟩
      · rcases max_choice a c with h | h <;> rwa [h]
      · rcases min_choice b d with h | h <;> rwa [h]
    · rintro _ ⟨a, b, -, -, rfl⟩; exact measurableSet_Ioc
    · intro u hu x hx
      obtain ⟨l, r, hxlr, hsub⟩ := mem_nhds_iff_exists_Ioo_subset.1 (hu.mem_nhds hx)
      obtain ⟨a, ha, ha1⟩ := hdense.exists_between hxlr.1
      obtain ⟨b, hb, hb1⟩ := hdense.exists_between hxlr.2
      exact ⟨_, ⟨a, b, ha, hb, rfl⟩, Ioc_mem_nhds ha1.2 hb1.1,
        (Ioc_subset_Ioo ha1.1.le hb1.2).trans hsub⟩
    · rintro _ ⟨a, b, ha, hb, rfl⟩
      rw [← NNReal.tendsto_coe]
      show Tendsto (fun n => (μ n).real (Ioc a b)) atTop (𝓝 (ν.real (Ioc a b)))
      simp only [hmeas]
      split_ifs
      · exact (h b hb).sub (h a ha)
      · exact tendsto_const_nhds
  · intro h x hx
    have h0 : (N : Measure ℝ) (frontier (Iic x)) = 0 := by
      rw [frontier_Iic]
      show ν {x} = 0
      have h1 := (cdf ν).measure_singleton x
      rw [measure_cdf, (monotone_cdf ν).continuousWithinAt_Iio_iff_leftLim_eq.1
        hx.continuousWithinAt] at h1
      simpa using h1
    have h2 := ProbabilityMeasure.tendsto_measure_of_null_frontier_of_tendsto' h h0
    simp only [cdf_eq_real]
    exact (ENNReal.tendsto_toReal (measure_ne_top ν _)).comp h2

end Thousand.Helly
