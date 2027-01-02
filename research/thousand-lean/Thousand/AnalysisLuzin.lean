import Mathlib.MeasureTheory.Measure.Regular
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Topology.TietzeExtension
import Mathlib.Analysis.SpecificLimits.Basic

/-! # Luzin's theorem -/

open Set MeasureTheory Measure TopologicalSpace
open scoped ENNReal

namespace Thousand.Luzin

/-- Luzin's theorem for Borel measurable functions. -/
theorem luzin_borel {X Y : Type*} [TopologicalSpace X] [T2Space X] [MeasurableSpace X] [BorelSpace X]
    {μ : Measure X} [μ.InnerRegularCompactLTTop]
    [TopologicalSpace Y] [SecondCountableTopology Y] [MeasurableSpace Y] [BorelSpace Y]
    {f : X → Y} (hf : Measurable f) {A : Set X} (hA : MeasurableSet A) (hμA : μ A ≠ ∞)
    {ε : ℝ≥0∞} (hε : ε ≠ 0) : ∃ E ⊆ A, IsCompact E ∧ μ (A \ E) < ε ∧ ContinuousOn f E := by
  rcases isEmpty_or_nonempty Y with hY | hY
  · haveI : IsEmpty X := ⟨fun x => hY.elim (f x)⟩
    exact ⟨∅, empty_subset _, isCompact_empty, by
      rw [Set.eq_empty_of_isEmpty A]; simpa using pos_iff_ne_zero.2 hε, by simp⟩
  obtain ⟨B, hB⟩ := exists_countable_basis Y
  have hBne : B.Nonempty := by
    obtain ⟨y⟩ := hY
    obtain ⟨t, ht, -⟩ := mem_sUnion.1 (hB.2.2.sUnion_eq ▸ mem_univ y)
    exact ⟨t, ht⟩
  obtain ⟨u, hu⟩ := hB.1.exists_eq_range hBne
  have hopen : ∀ n, IsOpen (u n) := fun n => hB.2.2.isOpen (hu ▸ mem_range_self n)
  obtain ⟨δ, hδ0, hδ⟩ := ENNReal.exists_pos_sum_of_countable' (ε := ε / 2)
    (by simpa using hε) ℕ
  -- approximate both `f ∈ u n` and `f ∉ u n` by compact sets
  have hm1 : ∀ n, MeasurableSet (A ∩ f ⁻¹' u n) := fun n => hA.inter (hf (hopen n).measurableSet)
  have hm2 : ∀ n, MeasurableSet (A \ f ⁻¹' u n) := fun n => hA.diff (hf (hopen n).measurableSet)
  have h1 : ∀ n, ∃ K ⊆ A ∩ f ⁻¹' u n, IsCompact K ∧ μ ((A ∩ f ⁻¹' u n) \ K) < δ n := fun n =>
    (hm1 n).exists_isCompact_diff_lt (measure_ne_top_of_subset inter_subset_left hμA) (hδ0 n).ne'
  have h2 : ∀ n, ∃ K ⊆ A \ f ⁻¹' u n, IsCompact K ∧ μ ((A \ f ⁻¹' u n) \ K) < δ n := fun n =>
    (hm2 n).exists_isCompact_diff_lt (measure_ne_top_of_subset diff_subset hμA) (hδ0 n).ne'
  choose K hKs hKc hKμ using h1
  choose L hLs hLc hLμ using h2
  refine ⟨⋂ n, (K n ∪ L n), fun x hx => ?_, ?_, ?_, ?_⟩
  · rcases mem_iInter.1 hx 0 with h | h
    exacts [(hKs 0 h).1, (hLs 0 h).1]
  · exact ((hKc 0).union (hLc 0)).of_isClosed_subset
      (isClosed_iInter fun n => ((hKc n).union (hLc n)).isClosed) (iInter_subset _ 0)
  · have hsub : A \ ⋂ n, (K n ∪ L n) ⊆ (⋃ n, (A ∩ f ⁻¹' u n) \ K n) ∪ ⋃ n, (A \ f ⁻¹' u n) \ L n := by
      rintro x ⟨hxA, hx⟩
      simp only [mem_iInter, mem_union, not_forall, not_or] at hx
      obtain ⟨n, hn1, hn2⟩ := hx
      by_cases hxu : x ∈ f ⁻¹' u n
      · exact .inl (mem_iUnion.2 ⟨n, ⟨hxA, hxu⟩, hn1⟩)
      · exact .inr (mem_iUnion.2 ⟨n, ⟨hxA, hxu⟩, hn2⟩)
    have h3 : μ (⋃ n, (A ∩ f ⁻¹' u n) \ K n) < ε / 2 :=
      ((measure_iUnion_le _).trans (ENNReal.tsum_le_tsum fun n => (hKμ n).le)).trans_lt hδ
    have h4 : μ (⋃ n, (A \ f ⁻¹' u n) \ L n) < ε / 2 :=
      ((measure_iUnion_le _).trans (ENNReal.tsum_le_tsum fun n => (hLμ n).le)).trans_lt hδ
    calc _ ≤ _ := (measure_mono hsub).trans (measure_union_le _ _)
      _ < ε / 2 + ε / 2 := ENNReal.add_lt_add h3 h4
      _ = ε := ENNReal.add_halves ε
  · rw [hB.2.2.continuousOn_iff]
    intro t ht
    obtain ⟨n, rfl⟩ : t ∈ range u := hu ▸ ht
    refine ⟨(L n)ᶜ, (hLc n).isClosed.isOpen_compl, ?_⟩
    ext x
    constructor
    · rintro ⟨hxu, hxE⟩
      exact ⟨fun hxL => (hLs n hxL).2 hxu, hxE⟩
    · rintro ⟨hxL, hxE⟩
      exact ⟨(hKs n ((mem_iInter.1 hxE n).resolve_right hxL)).2, hxE⟩

/-- Q1361393, **Luzin's theorem**: let `μ` be a Radon measure on a Hausdorff space `X` (every measurable
set of finite measure is approximated from inside by compact sets), `f : X → Y` a `μ`-measurable function (equal to a
Borel function outside a null set; for instance a Lebesgue measurable function on `ℝ`) into a second countable space, and `A` a measurable set of finite measure. For every `ε > 0` there is a
compact set `E ⊆ A` with `μ (A \ E) < ε` such that the restriction of `f` to `E` is continuous. -/
theorem luzin {X Y : Type*} [TopologicalSpace X] [T2Space X] [MeasurableSpace X] [BorelSpace X]
    {μ : Measure X} [μ.InnerRegularCompactLTTop]
    [TopologicalSpace Y] [SecondCountableTopology Y] [MeasurableSpace Y] [BorelSpace Y]
    {f : X → Y} (hf : AEMeasurable f μ) {A : Set X} (hA : MeasurableSet A) (hμA : μ A ≠ ∞)
    {ε : ℝ≥0∞} (hε : ε ≠ 0) : ∃ E ⊆ A, IsCompact E ∧ μ (A \ E) < ε ∧ ContinuousOn f E := by
  obtain ⟨g, hg, hfg⟩ := hf
  obtain ⟨N, hsub, hN, hN0⟩ := exists_measurable_superset_of_null (ae_iff.1 hfg)
  obtain ⟨E, hEA, hE, hlt, hc⟩ := luzin_borel hg (hA.diff hN)
    (ne_top_of_le_ne_top hμA (measure_mono diff_subset)) hε
  refine ⟨E, hEA.trans diff_subset, hE, lt_of_le_of_lt ?_ hlt, hc.congr fun x hx => ?_⟩
  · calc μ (A \ E) ≤ μ (((A \ N) \ E) ∪ N) := measure_mono fun x hx => by
          by_cases h : x ∈ N
          · exact Or.inr h
          · exact Or.inl ⟨⟨hx.1, h⟩, hx.2⟩
      _ ≤ μ ((A \ N) \ E) + μ N := measure_union_le _ _
      _ = μ ((A \ N) \ E) := by rw [hN0, add_zero]
  · by_contra h
    exact (hEA hx).2 (hsub h)

/-- The classical form of Luzin's theorem: a Lebesgue measurable function on `[a, b]` agrees with a continuous
function on a compact set whose complement in `[a, b]` has Lebesgue measure less than `ε`. -/
theorem luzin_Icc {a b : ℝ} {f : ℝ → ℝ} (hf : AEMeasurable f volume) {ε : ℝ≥0∞} (hε : ε ≠ 0) :
    ∃ E ⊆ Icc a b, IsCompact E ∧ volume (Icc a b \ E) < ε ∧ ∃ g : ℝ → ℝ, Continuous g ∧ EqOn f g E := by
  obtain ⟨E, hE, hc, hμ, hcont⟩ := luzin (μ := volume) hf (measurableSet_Icc (a := a) (b := b))
    (by simp) hε
  obtain ⟨g, hg⟩ := ContinuousMap.exists_restrict_eq hc.isClosed
    ⟨E.domRestrict f, continuousOn_iff_continuous_domRestrict.1 hcont⟩
  exact ⟨E, hE, hc, hμ, g, g.continuous, fun x hx => (DFunLike.congr_fun hg ⟨x, hx⟩).symm⟩

end Thousand.Luzin
