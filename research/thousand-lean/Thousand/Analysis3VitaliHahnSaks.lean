import Mathlib.MeasureTheory.Function.ConvergenceInMeasure
import Mathlib.MeasureTheory.Function.LpSpace.Indicator
import Mathlib.MeasureTheory.Measure.Complex
import Mathlib.MeasureTheory.VectorMeasure.Decomposition.Jordan
import Mathlib.Topology.Baire.Lemmas
import Mathlib.Topology.Baire.CompleteMetrizable
import Mathlib.MeasureTheory.VectorMeasure.Variation.Basic
import Mathlib.MeasureTheory.Measure.Decomposition.RadonNikodym

/-! # The Vitali–Hahn–Saks theorem -/

open Filter Topology Set MeasureTheory
open scoped symmDiff ENNReal

namespace Thousand.VitaliHahnSaks

variable {Ω : Type*} {mΩ : MeasurableSpace Ω} {E : Type*} [NormedAddCommGroup E]

/-- Uniform absolute continuity of a family of vector measures with respect to `m`, in the `ε`-`δ` form. -/
def UniformlyAC {ι : Type*} (l : ι → VectorMeasure Ω E) (m : Measure Ω) : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ δ : ℝ≥0∞, 0 < δ ∧ ∀ i B, MeasurableSet B → m B < δ → ‖l i B‖ < ε

section baire

variable {m : Measure Ω} [IsFiniteMeasure m]

/-- The measure algebra of `m`, as the set of indicator functions in `L¹(m)`. -/
def algebra (m : Measure Ω) : Set (Lp ℝ 1 m) := {f | ∀ᵐ x ∂m, f x = 0 ∨ f x = 1}

lemma isClosed_algebra : IsClosed (algebra m) := by
  refine isClosed_of_closure_subset fun f hf => ?_
  obtain ⟨u, hu, hlim⟩ := mem_closure_iff_seq_limit.1 hf
  obtain ⟨n, -, hn⟩ := (tendstoInMeasure_of_tendsto_Lp hlim).exists_seq_tendsto_ae
  filter_upwards [hn, ae_all_iff.2 hu] with x h1 h2
  exact (Set.toFinite ({0, 1} : Set ℝ)).isClosed.mem_of_tendsto h1 (Eventually.of_forall fun k => h2 (n k))

/-- The element of the measure algebra given by a set. -/
noncomputable def ind {B : Set Ω} (hB : MeasurableSet B) : Lp ℝ 1 m := indicatorConstLp 1 hB (measure_ne_top m B) 1

lemma ind_mem {B : Set Ω} (hB : MeasurableSet B) : ind (m := m) hB ∈ algebra m := by
  filter_upwards [indicatorConstLp_coeFn (p := 1) (hs := hB) (hμs := measure_ne_top m B) (c := (1 : ℝ))] with x hx
  rw [ind, hx]
  by_cases h : x ∈ B <;> simp [h]

lemma exists_set {f : Lp ℝ 1 m} (hf : f ∈ algebra m) : ∃ B, ∃ hB : MeasurableSet B, f = ind hB := by
  have hB : MeasurableSet {x | f x = 1} := (Lp.stronglyMeasurable f).measurable (measurableSet_singleton 1)
  refine ⟨_, hB, Lp.ext ?_⟩
  filter_upwards [hf, indicatorConstLp_coeFn (p := 1) (hs := hB) (hμs := measure_ne_top m _) (c := (1 : ℝ))] with x h1 h2
  rw [ind, h2]
  rcases h1 with h | h <;> simp [indicator, h]

lemma dist_ind {A B : Set Ω} (hA : MeasurableSet A) (hB : MeasurableSet B) :
    dist (ind (m := m) hA) (ind hB) = m.real (A ∆ B) := by
  rw [ind, ind, dist_indicatorConstLp_eq_norm, norm_indicatorConstLp one_ne_zero ENNReal.one_ne_top]
  simp

lemma apply_sub (l : VectorMeasure Ω E) {A B : Set Ω} (hA : MeasurableSet A) (hB : MeasurableSet B) :
    l A - l B = l (A \ B) - l (B \ A) := by
  have h1 := l.of_add_of_sdiff (hA.inter hB) hA inter_subset_left
  have h2 := l.of_add_of_sdiff (hA.inter hB) hB inter_subset_right
  rw [sdiff_self_inter] at h1
  rw [inter_comm, sdiff_self_inter, inter_comm] at h2
  rw [← h1, ← h2]; abel

/-- Core of the theorem, by Baire's category theorem on the measure algebra. -/
theorem uniform_of_pointwise {l : ℕ → VectorMeasure Ω E} (hl : ∀ n, UniformlyAC (fun _ : Unit => l n) m)
    (hlim : ∀ B, MeasurableSet B → CauchySeq fun n => l n B) : UniformlyAC l m := by
  intro ε hε
  -- closeness in the measure algebra gives closeness of the values
  have hclose : ∀ n, ∀ η > 0, ∃ δ > 0, ∀ A B, MeasurableSet A → MeasurableSet B → m.real (A ∆ B) < δ →
      ‖l n A - l n B‖ < η := by
    intro n η hη
    obtain ⟨δ, hδ, h⟩ := hl n (η / 2) (half_pos hη)
    obtain ⟨d, hd0, hd⟩ := ENNReal.lt_iff_exists_nnreal_btwn.1 hδ
    refine ⟨d, by exact_mod_cast hd0, fun A B hA hB hAB => ?_⟩
    have h1 : m (A ∆ B) < δ := by
      refine lt_trans ?_ hd
      rw [measureReal_def] at hAB
      rw [← ENNReal.ofReal_toReal (measure_ne_top m (A ∆ B)), ← ENNReal.ofReal_coe_nnreal]
      exact (ENNReal.ofReal_lt_ofReal_iff (by exact_mod_cast hd0)).2 hAB
    rw [apply_sub _ hA hB]
    have h2 := h () _ (hA.diff hB) ((measure_mono subset_union_left).trans_lt h1)
    have h3 := h () _ (hB.diff hA) ((measure_mono subset_union_right).trans_lt h1)
    linarith [norm_sub_le (l n (A \ B)) (l n (B \ A))]
  let X := algebra m
  haveI : CompleteSpace X := isClosed_algebra.completeSpace_coe
  haveI : Nonempty X := ⟨⟨_, ind_mem MeasurableSet.empty⟩⟩
  choose S hS hSf using fun f : X => exists_set f.2
  have hdist : ∀ f : X, ∀ B (hB : MeasurableSet B), dist f ⟨ind hB, ind_mem hB⟩ = m.real (S f ∆ B) := fun f B hB => by
    rw [Subtype.dist_eq, hSf f]; exact dist_ind (hS f) hB
  have hdist2 : ∀ f g : X, dist f g = m.real (S f ∆ S g) := fun f g => by
    rw [Subtype.dist_eq, hSf f, hSf g, dist_ind]
  have hcont : ∀ n, Continuous fun f : X => l n (S f) := by
    intro n
    refine Metric.continuous_iff.2 fun g η hη => ?_
    obtain ⟨δ, hδ, h⟩ := hclose n η hη
    refine ⟨δ, hδ, fun f hf => ?_⟩
    rw [dist_eq_norm]; exact h _ _ (hS f) (hS g) (by rw [← hdist2]; exact hf)
  have hη : 0 < ε / 6 := by positivity
  let F : ℕ → Set X := fun k => {f | ∀ i ≥ k, ‖l i (S f) - l k (S f)‖ ≤ ε / 6}
  have hFc : ∀ k, IsClosed (F k) := fun k => by
    simp only [F, setOf_forall]
    exact isClosed_iInter fun i => isClosed_iInter fun _ => isClosed_le ((hcont i).sub (hcont k)).norm continuous_const
  have hFu : ⋃ k, F k = univ := eq_univ_of_forall fun f => by
    obtain ⟨k, hk⟩ := Metric.cauchySeq_iff'.1 (hlim _ (hS f)) _ hη
    exact mem_iUnion.2 ⟨k, fun i hi => by rw [← dist_eq_norm]; exact (hk i hi).le⟩
  obtain ⟨k, f₀, hf₀⟩ := nonempty_interior_of_iUnion_of_closed hFc hFu
  obtain ⟨ρ, hρ, hball⟩ := Metric.isOpen_iff.1 isOpen_interior f₀ hf₀
  have hval : ∀ n B (hB : MeasurableSet B), l n (S ⟨ind hB, ind_mem hB⟩) = l n B := by
    intro n B hB
    have h0 : m.real (S ⟨ind hB, ind_mem hB⟩ ∆ B) = 0 := by rw [← hdist _ B hB, dist_self]
    refine eq_of_forall_dist_le fun η hη => ?_
    obtain ⟨δ, hδ, h⟩ := hclose n η hη
    rw [dist_eq_norm]; exact (h _ _ (hS _) hB (by rw [h0]; exact hδ)).le
  -- near `S f₀` the differences are small
  have hnear : ∀ A, MeasurableSet A → m.real (S f₀ ∆ A) < ρ → ∀ i ≥ k, ‖l i A - l k A‖ ≤ ε / 6 := by
    intro A hA hAρ i hi
    have h1 : (⟨ind hA, ind_mem hA⟩ : X) ∈ F k := interior_subset (hball (by
      rw [Metric.mem_ball, dist_comm, hdist f₀ A hA]; exact hAρ))
    have h2 := h1 i hi
    rwa [hval, hval] at h2
  have hsmall : ∀ B, MeasurableSet B → m.real B < ρ → ∀ i ≥ k, ‖l i B - l k B‖ ≤ ε / 3 := by
    intro B hB hBρ i hi
    have hm1 : m.real (S f₀ ∆ (S f₀ ∪ B)) < ρ := (measureReal_mono (by
      intro x hx; rcases hx with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · exact absurd (Or.inl h1) h2
      · exact h1.resolve_left h2)).trans_lt hBρ
    have hm2 : m.real (S f₀ ∆ (S f₀ \ B)) < ρ := (measureReal_mono (by
      intro x hx; rcases hx with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · by_contra h; exact h2 ⟨h1, h⟩
      · exact absurd h1.1 h2)).trans_lt hBρ
    have h1 := hnear _ ((hS f₀).union hB) hm1 i hi
    have h2 := hnear _ ((hS f₀).diff hB) hm2 i hi
    have h3 : ∀ n, l n B = l n (S f₀ ∪ B) - l n (S f₀ \ B) := fun n => by
      have := (l n).of_union (disjoint_sdiff_left (s := B) (t := S f₀)) ((hS f₀).diff hB) hB
      rw [sdiff_union_self] at this
      rw [this]; abel
    rw [h3 i, h3 k, sub_sub_sub_comm]
    linarith [norm_sub_le (l i (S f₀ ∪ B) - l k (S f₀ ∪ B)) (l i (S f₀ \ B) - l k (S f₀ \ B))]
  -- finitely many indices
  choose δ hδ hδl using fun n => hl n (ε / 3) (by positivity)
  refine ⟨min (ENNReal.ofReal ρ) ((Finset.range (k + 1)).inf' ⟨0, by simp⟩ δ), lt_min (ENNReal.ofReal_pos.2 hρ)
    ((Finset.lt_inf'_iff _).2 fun i _ => hδ i), fun i B hB hBm => ?_⟩
  have h1 : ∀ j ≤ k, ‖l j B‖ < ε / 3 := fun j hj => hδl j () B hB ((hBm.trans_le (min_le_right _ _)).trans_le
    (Finset.inf'_le _ (Finset.mem_range.2 (by omega))))
  rcases le_total i k with hi | hi
  · linarith [h1 i hi]
  · have h2 := hsmall B hB ((ENNReal.lt_ofReal_iff_toReal_lt (measure_ne_top _ _)).1 (hBm.trans_le (min_le_left _ _))) i hi
    have h3 : ‖l i B‖ ≤ ‖l i B - l k B‖ + ‖l k B‖ := by
      simpa using norm_add_le (l i B - l k B) (l k B)
    linarith [h1 k le_rfl]

end baire

/-- For a signed measure absolute continuity has the `ε`-`δ` form. -/
lemma signed_ac {m : Measure Ω} [IsFiniteMeasure m] {s : SignedMeasure Ω} (h : s ≪ᵥ m.toENNRealVectorMeasure) :
    UniformlyAC (fun _ : Unit => s) m := by
  have h1 : s.totalVariation ≪ m := (SignedMeasure.totalVariation_absolutelyContinuous_iff s m).2
    (SignedMeasure.totalVariation_absolutelyContinuous_iff s m |>.1 (by
      have := (SignedMeasure.absolutelyContinuous_ennreal_iff s m.toENNRealVectorMeasure).1 h
      rwa [VectorMeasure.ennrealToMeasure_toENNRealVectorMeasure] at this))
  intro ε hε
  have hfin : ∫⁻ x, s.totalVariation.rnDeriv m x ∂m ≠ ⊤ := (Measure.lintegral_rnDeriv_lt_top _ _).ne
  obtain ⟨δ, hδ, hd⟩ := exists_pos_setLIntegral_lt_of_measure_lt hfin (ENNReal.ofReal_pos.2 hε).ne'
  refine ⟨δ, hδ, fun _ B hB hBm => ?_⟩
  have h2 := hd B hBm
  rw [Measure.setLIntegral_rnDeriv h1] at h2
  have h3 : ‖s B‖ ≤ s.totalVariation.real B := by
    conv_lhs => rw [← s.toSignedMeasure_toJordanDecomposition]
    rw [JordanDecomposition.toSignedMeasure, Measure.toSignedMeasure_sub_apply hB, SignedMeasure.totalVariation,
      measureReal_add_apply, Real.norm_eq_abs]
    have a1 : 0 ≤ s.toJordanDecomposition.posPart.real B := measureReal_nonneg
    have a2 : 0 ≤ s.toJordanDecomposition.negPart.real B := measureReal_nonneg
    rw [abs_le]; constructor <;> linarith
  refine h3.trans_lt ?_
  rw [measureReal_def]
  exact (ENNReal.lt_ofReal_iff_toReal_lt (measure_ne_top _ _)).1 h2

lemma complex_ac {m : Measure Ω} [IsFiniteMeasure m] {c : ComplexMeasure Ω} (h : c ≪ᵥ m.toENNRealVectorMeasure) :
    UniformlyAC (fun _ : Unit => c) m := by
  obtain ⟨h1, h2⟩ := (ComplexMeasure.absolutelyContinuous_ennreal_iff c _).1 h
  intro ε hε
  obtain ⟨δ₁, hδ₁, H1⟩ := signed_ac h1 (ε / 2) (half_pos hε)
  obtain ⟨δ₂, hδ₂, H2⟩ := signed_ac h2 (ε / 2) (half_pos hε)
  refine ⟨min δ₁ δ₂, lt_min hδ₁ hδ₂, fun u B hB hBm => ?_⟩
  have h3 := H1 u B hB (hBm.trans_le (min_le_left _ _))
  have h4 := H2 u B hB (hBm.trans_le (min_le_right _ _))
  have h5 := Complex.norm_le_abs_re_add_abs_im (c B)
  have h6 : ‖ComplexMeasure.re c B‖ = |(c B).re| := rfl
  have h7 : ‖ComplexMeasure.im c B‖ = |(c B).im| := rfl
  rw [h6] at h3; rw [h7] at h4
  change ‖c B‖ < ε
  linarith

/-- Q7936914, **Vitali–Hahn–Saks theorem**: let `m` be a finite measure on a measurable space and let `l n` be complex
measures, each absolutely continuous with respect to `m`, such that the limit of `l n B` exists for every measurable set
`B`. Then the absolute continuity is uniform in `n`: for every `ε > 0` there is `δ > 0` with `|l n B| < ε` for all `n`
whenever `m B < δ`. Moreover the limit is a (countably additive) complex measure, absolutely continuous with respect to
`m`. -/
theorem vitali_hahn_saks {m : Measure Ω} [IsFiniteMeasure m] {l : ℕ → ComplexMeasure Ω}
    (hac : ∀ n, l n ≪ᵥ m.toENNRealVectorMeasure)
    (hlim : ∀ B, MeasurableSet B → ∃ c, Tendsto (fun n => l n B) atTop (𝓝 c)) :
    UniformlyAC l m ∧ ∃ L : ComplexMeasure Ω, L ≪ᵥ m.toENNRealVectorMeasure ∧
      ∀ B, MeasurableSet B → Tendsto (fun n => l n B) atTop (𝓝 (L B)) := by
  classical
  have hU : UniformlyAC l m := uniform_of_pointwise (fun n => complex_ac (hac n)) fun B hB =>
    (hlim B hB).choose_spec.cauchySeq
  refine ⟨hU, ?_⟩
  let L₀ : Set Ω → ℂ := fun B => if h : MeasurableSet B then (hlim B h).choose else 0
  have hL₀ : ∀ B, MeasurableSet B → Tendsto (fun n => l n B) atTop (𝓝 (L₀ B)) := fun B hB => by
    simp only [L₀, dif_pos hB]; exact (hlim B hB).choose_spec
  have hle : ∀ ε : ℝ, 0 < ε → ∃ δ : ℝ≥0∞, 0 < δ ∧ ∀ B, MeasurableSet B → m B < δ → ‖L₀ B‖ ≤ ε := by
    intro ε hε
    obtain ⟨δ, hδ, h⟩ := hU ε hε
    exact ⟨δ, hδ, fun B hB hBm => le_of_tendsto (hL₀ B hB).norm (Eventually.of_forall fun n => (h n B hB hBm).le)⟩
  let L : ComplexMeasure Ω :=
    { measureOf' := L₀
      empty' := tendsto_nhds_unique (hL₀ ∅ MeasurableSet.empty) (by simp)
      not_measurable' := fun B hB => by simp only [L₀, dif_neg hB]
      m_iUnion' := by
        intro f hf hd
        rw [HasSum, SummationFilter.unconditional_filter, Metric.tendsto_atTop]
        intro ε hε
        obtain ⟨δ, hδ, h⟩ := hle (ε / 2) (half_pos hε)
        have hsum : ∑' i, m (f i) ≠ ⊤ := by rw [← measure_iUnion hd hf]; exact measure_ne_top _ _
        obtain ⟨s, hs⟩ := eventually_atTop.1 ((ENNReal.tendsto_tsum_compl_atTop_zero hsum).eventually (gt_mem_nhds hδ))
        refine ⟨s, fun t ht => ?_⟩
        have hUm : MeasurableSet (⋃ i : {i // i ∉ t}, f i) := MeasurableSet.iUnion fun i => hf _
        have h1 : m (⋃ i : {i // i ∉ t}, f i) < δ := (measure_iUnion_le _).trans_lt (hs t ht)
        have hsplit : (⋃ i, f i) = (⋃ i ∈ t, f i) ∪ ⋃ i : {i // i ∉ t}, f i := by
          ext x; simp only [mem_iUnion, mem_union, Subtype.exists, exists_prop]
          constructor
          · rintro ⟨i, hi⟩
            by_cases hit : i ∈ t
            · exact Or.inl ⟨i, hit, hi⟩
            · exact Or.inr ⟨i, hit, hi⟩
          · rintro (⟨i, -, hi⟩ | ⟨i, -, hi⟩) <;> exact ⟨i, hi⟩
        have hdis : Disjoint (⋃ i ∈ t, f i) (⋃ i : {i // i ∉ t}, f i) := by
          simp only [disjoint_iUnion_left, disjoint_iUnion_right]
          intro i j hjt
          exact hd fun h => i.2 (h ▸ hjt)
        have hFm : MeasurableSet (⋃ i ∈ t, f i) := Finset.measurableSet_biUnion t fun i _ => hf i
        have h2 : L₀ (⋃ i, f i) = (∑ i ∈ t, L₀ (f i)) + L₀ (⋃ i : {i // i ∉ t}, f i) := by
          refine tendsto_nhds_unique (hL₀ _ (MeasurableSet.iUnion hf))
            (((tendsto_finsetSum t fun i _ => hL₀ _ (hf i)).add (hL₀ _ hUm)).congr fun n => ?_)
          rw [hsplit, (l n).of_union hdis hFm hUm, (l n).of_biUnion_finset (fun i _ j _ hij => hd hij) fun i _ => hf i]
        rw [h2, dist_eq_norm]
        have h3 := h _ hUm h1
        rw [show (∑ i ∈ t, L₀ (f i)) - ((∑ i ∈ t, L₀ (f i)) + L₀ (⋃ i : {i // i ∉ t}, f i)) =
          -L₀ (⋃ i : {i // i ∉ t}, f i) by ring, norm_neg]
        linarith }
  refine ⟨L, VectorMeasure.AbsolutelyContinuous.mk fun B hB hB0 => ?_, hL₀⟩
  rw [Measure.toENNRealVectorMeasure_apply_measurable hB] at hB0
  have h1 : ‖L₀ B‖ ≤ 0 := le_of_forall_pos_le_add fun ε hε => by
    obtain ⟨δ, hδ, h⟩ := hle ε hε
    rw [zero_add]; exact h B hB (by rw [hB0]; exact hδ)
  exact norm_le_zero_iff.1 h1

end Thousand.VitaliHahnSaks
