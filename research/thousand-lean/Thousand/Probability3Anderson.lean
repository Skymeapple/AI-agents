import Thousand.AnalysisBrunnMinkowski
import Mathlib.Analysis.Convex.Measure
import Mathlib.MeasureTheory.Integral.Layercake
import Mathlib.Tactic

/-!
# Anderson's theorem

Let `K` be a convex symmetric body and `f` a nonnegative even integrable function with convex superlevel sets. The integral of `f` over
the translates `K + cy` does not increase when `K` is moved away from the origin.
-/

set_option autoImplicit false

open MeasureTheory Set Filter Topology Module
open scoped ENNReal NNReal Pointwise

namespace Thousand.Anderson

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] (μ : Measure E) [μ.IsAddHaarMeasure]

omit [FiniteDimensional ℝ E] [BorelSpace E] [MeasurableSpace E] in
/-- The translate of a convex set. -/
theorem convex_shift {A : Set E} (hA : Convex ℝ A) (y : E) : Convex ℝ {x | x + y ∈ A} := by
  have := hA.translate_preimage_left (z := y)
  exact this

/-- The theorem for two symmetric convex sets. -/
theorem measure_inter_le {K A : Set E} (hK : Convex ℝ K) (hKs : ∀ x ∈ K, -x ∈ K) (hA : Convex ℝ A) (hAs : ∀ x ∈ A, -x ∈ A) (y : E)
    {c : ℝ} (hc0 : 0 ≤ c) (hc1 : c < 1) : μ (K ∩ {x | x + y ∈ A}) ≤ μ (K ∩ {x | x + c • y ∈ A}) := by
  have hCm : NullMeasurableSet (K ∩ {x | x + y ∈ A}) μ := (hK.inter (convex_shift hA y)).nullMeasurableSet μ
  obtain ⟨S, hS, hSm, hSe⟩ := hCm.exists_measurable_subset_ae_eq
  rw [← measure_congr hSe, hSm.measure_eq_iSup_isCompact]
  refine iSup₂_le fun L hL => iSup_le fun hLc => ?_
  have hnL : IsCompact (-L) := hLc.neg
  let s : ℝ≥0 := ⟨(1 + c) / 2, by linarith⟩
  let t : ℝ≥0 := ⟨(1 - c) / 2, by linarith⟩
  have hs : (s : ℝ) = (1 + c) / 2 := rfl
  have ht : (t : ℝ) = (1 - c) / 2 := rfl
  have hst : s + t = 1 := NNReal.eq (by push_cast; rw [hs, ht]; ring)
  have h1 := BrunnMinkowski.multiplicative μ hLc hnL (s := s) (t := t) (NNReal.coe_pos.1 (by rw [hs]; linarith))
    (NNReal.coe_pos.1 (by rw [ht]; linarith)) hst
  rw [Measure.measure_neg, ← ENNReal.rpow_add_of_nonneg _ _ s.coe_nonneg t.coe_nonneg, ← NNReal.coe_add, hst, NNReal.coe_one, ENNReal.rpow_one] at h1
  refine h1.trans (measure_mono ?_)
  rintro _ ⟨_, ⟨x, hx, rfl⟩, _, ⟨z, hz, rfl⟩, rfl⟩
  have hx' := hS (hL hx)
  have hz' := hS (hL (Set.mem_neg.1 hz))
  have hs0 : (0 : ℝ) ≤ s := s.2
  have ht0 : (0 : ℝ) ≤ t := t.2
  have hst' : (s : ℝ) + t = 1 := by rw [hs, ht]; ring
  refine ⟨hK hx'.1 (by simpa using hKs _ hz'.1) hs0 ht0 hst', ?_⟩
  have h2 : z - y ∈ A := by
    have := hAs _ hz'.2
    rwa [neg_add, neg_neg, ← sub_eq_add_neg] at this
  have h3 := hA hx'.2 h2 hs0 ht0 hst'
  have h4 : (s : ℝ) • (x + y) + (t : ℝ) • (z - y) = (s : ℝ) • x + (t : ℝ) • z + c • y := by
    have : c = (s : ℝ) - t := by rw [hs, ht]; ring
    rw [this]; module
  rw [h4] at h3; exact h3

/-- Q4753992, **Anderson's theorem**: let `K` be a convex subset of a finite-dimensional space with `-K = K`, and let `f` be a
nonnegative integrable function with `f(-x) = f(x)` whose superlevel sets `{x | t ≤ f x}` are convex. Then
`∫_K f(x + cy) dx ≥ ∫_K f(x + y) dx` for every `y` and every `0 ≤ c ≤ 1`. -/
theorem anderson {K : Set E} (hK : Convex ℝ K) (hKs : ∀ x ∈ K, -x ∈ K) {f : E → ℝ} (hf0 : ∀ x, 0 ≤ f x) (hfs : ∀ x, f (-x) = f x)
    (hfi : Integrable f μ) (hfc : ∀ t, Convex ℝ {x | t ≤ f x}) (y : E) {c : ℝ} (hc0 : 0 ≤ c) (hc1 : c ≤ 1) :
    ∫ x in K, f (x + y) ∂μ ≤ ∫ x in K, f (x + c • y) ∂μ := by
  rcases hc1.eq_or_lt with rfl | hc1
  · rw [one_smul]
  have hi (z : E) : Integrable (fun x => f (x + z)) (μ.restrict K) := (hfi.comp_add_right z).restrict
  have hKm : NullMeasurableSet K μ := hK.nullMeasurableSet μ
  have hsup (z : E) (t : ℝ) : (μ.restrict K) {x | t ≤ f (x + z)} = μ (K ∩ {x | x + z ∈ {x | t ≤ f x}}) := by
    rw [Measure.restrict_apply₀' hKm, inter_comm]; rfl
  have key (z : E) : ENNReal.ofReal (∫ x in K, f (x + z) ∂μ) = ∫⁻ t in Ioi (0 : ℝ), μ (K ∩ {x | x + z ∈ {x | t ≤ f x}}) := by
    rw [ofReal_integral_eq_lintegral_ofReal (hi z) (.of_forall fun x => hf0 _),
      lintegral_eq_lintegral_meas_le _ (.of_forall fun x => hf0 _) (hi z).aemeasurable]
    simp only [hsup]
  refine (ENNReal.ofReal_le_ofReal_iff (integral_nonneg fun x => hf0 _)).1 ?_
  rw [key, key]
  exact lintegral_mono fun t => measure_inter_le μ hK hKs (hfc t) (fun x hx => by
    change t ≤ f (-x); rw [hfs]; exact hx) y hc0 hc1

end Thousand.Anderson
