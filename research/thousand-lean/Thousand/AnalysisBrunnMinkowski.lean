import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Measure.Haar.NormedSpace
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.Analysis.MeanInequalities

/-! # The Brunn–Minkowski theorem

The proof goes through the Prékopa–Leindler inequality, by induction on the dimension. -/

open MeasureTheory Measure Set Module
open scoped ENNReal NNReal Pointwise Topology

namespace Thousand.BrunnMinkowski

/-! ## Dimension one -/

/-- On the real line `|A| + |B| ≤ |A + B|` for nonempty measurable sets. -/
lemma add_le_real {A B : Set ℝ} (hA : MeasurableSet A) (hB : MeasurableSet B) (hA0 : A.Nonempty)
    (hB0 : B.Nonempty) : volume A + volume B ≤ volume (A + B) := by
  have hcomp : ∀ K L : Set ℝ, IsCompact K → IsCompact L → K.Nonempty → L.Nonempty →
      volume K + volume L ≤ volume (K + L) := by
    intro K L hK hL hK0 hL0
    obtain ⟨k, hk, hkmax⟩ := hK.exists_isGreatest hK0
    obtain ⟨l, hl, hlmin⟩ := hL.exists_isLeast hL0
    have h1 : volume ((fun x => x + l) '' K) = volume K := by
      simp
    have h2 : volume ((fun x => k + x) '' L) = volume L := by
      simp
    have hdisj : AEDisjoint volume ((fun x => x + l) '' K) ((fun x => k + x) '' L) := by
      refine measure_mono_null (t := {k + l}) ?_ (by simp)
      rintro _ ⟨⟨x, hx, rfl⟩, ⟨y, hy, hxy⟩⟩
      have := hkmax hx
      have := hlmin hy
      simp only at hxy
      rw [mem_singleton_iff]; linarith
    rw [← h1, ← h2, ← measure_union₀ (hL.image (by fun_prop)).measurableSet.nullMeasurableSet hdisj]
    refine measure_mono (union_subset ?_ ?_)
    · rintro _ ⟨x, hx, rfl⟩; exact add_mem_add hx hl
    · rintro _ ⟨x, hx, rfl⟩; exact add_mem_add hk hx
  by_cases hA1 : volume A = 0
  · obtain ⟨a, ha⟩ := hA0
    rw [hA1, zero_add]
    calc volume B = volume ((fun x => a + x) '' B) := by simp
      _ ≤ _ := measure_mono (by rintro _ ⟨x, hx, rfl⟩; exact add_mem_add ha hx)
  by_cases hB1 : volume B = 0
  · obtain ⟨b, hb⟩ := hB0
    rw [hB1, add_zero]
    calc volume A = volume ((fun x => x + b) '' A) := by simp
      _ ≤ _ := measure_mono (by rintro _ ⟨x, hx, rfl⟩; exact add_mem_add hx hb)
  refine le_of_forall_lt fun c hc => ?_
  obtain ⟨a, ha, b, hb, hab⟩ := ENNReal.exists_lt_add_of_lt_add hc hA1 hB1
  obtain ⟨K, hKA, hK, haK⟩ := hA.exists_lt_isCompact ha
  obtain ⟨L, hLB, hL, hbL⟩ := hB.exists_lt_isCompact hb
  have hne : ∀ {S : Set ℝ} {r : ℝ≥0∞}, r < volume S → S.Nonempty := fun h =>
    nonempty_of_measure_ne_zero (ne_bot_of_gt h)
  calc c < a + b := hab
    _ ≤ volume K + volume L := add_le_add haK.le hbL.le
    _ ≤ volume (K + L) := hcomp K L hK hL (hne haK) (hne hbL)
    _ ≤ volume (A + B) := measure_mono (add_subset_add hKA hLB)

/-- The layer cake formula for functions with values in `[0, ∞]`. -/
lemma lintegral_layer {α : Type*} [MeasurableSpace α] {μ : Measure α} [SFinite μ] {f : α → ℝ≥0∞}
    (hf : Measurable f) : ∫⁻ x, f x ∂μ = ∫⁻ c in Ioi (0 : ℝ), μ {x | ENNReal.ofReal c < f x} := by
  have h1 : ∀ a : ℝ≥0∞, ∫⁻ c in Ioi (0 : ℝ), {c : ℝ | ENNReal.ofReal c < a}.indicator 1 c = a := by
    intro a
    have hm : MeasurableSet {c : ℝ | ENNReal.ofReal c < a} :=
      measurableSet_lt ENNReal.measurable_ofReal measurable_const
    rw [lintegral_indicator_one hm, restrict_apply hm]
    induction a with
    | top => simp
    | coe A =>
      have : {c : ℝ | ENNReal.ofReal c < (A : ℝ≥0∞)} ∩ Ioi 0 = Ioo 0 (A : ℝ) := by
        ext c
        simp only [mem_inter_iff, mem_setOf_eq, mem_Ioi, mem_Ioo]
        rw [and_comm]
        refine and_congr_right fun hc => ?_
        rw [← ENNReal.ofReal_coe_nnreal, ENNReal.ofReal_lt_ofReal_iff_of_nonneg hc.le]
      rw [this, Real.volume_Ioo, sub_zero, ENNReal.ofReal_coe_nnreal]
  have hm : MeasurableSet {z : α × ℝ | ENNReal.ofReal z.2 < f z.1} :=
    measurableSet_lt (by fun_prop) (hf.comp measurable_fst)
  calc ∫⁻ x, f x ∂μ = ∫⁻ x, (∫⁻ c in Ioi (0 : ℝ), {c : ℝ | ENNReal.ofReal c < f x}.indicator 1 c) ∂μ := by
        simp_rw [h1]
    _ = ∫⁻ c in Ioi (0 : ℝ), ∫⁻ x, {c : ℝ | ENNReal.ofReal c < f x}.indicator 1 c ∂μ :=
        lintegral_lintegral_swap
          (f := fun x c => {c : ℝ | ENNReal.ofReal c < f x}.indicator (1 : ℝ → ℝ≥0∞) c)
          ((measurable_one.indicator hm : Measurable ({z : α × ℝ | ENNReal.ofReal z.2 < f z.1}.indicator
            (1 : α × ℝ → ℝ≥0∞)))).aemeasurable
    _ = _ := by
        refine lintegral_congr fun c => ?_
        rw [← lintegral_indicator_one (measurableSet_lt measurable_const hf)]
        rfl

/-- The Prékopa–Leindler inequality for a measure `μ` on a real vector space. -/
def PL (E : Type*) [AddCommGroup E] [Module ℝ E] [MeasurableSpace E] (μ : Measure E) : Prop :=
  ∀ (f g h : E → ℝ≥0∞), Measurable f → Measurable g → Measurable h → ∀ s t : ℝ≥0, 0 < s → 0 < t →
    s + t = 1 → (∀ x y, f x ^ (s : ℝ) * g y ^ (t : ℝ) ≤ h ((s : ℝ) • x + (t : ℝ) • y)) →
    (∫⁻ x, f x ∂μ) ^ (s : ℝ) * (∫⁻ x, g x ∂μ) ^ (t : ℝ) ≤ ∫⁻ x, h x ∂μ

lemma rpow_mul_rpow_self {s t : ℝ≥0} (hst : s + t = 1) (c : ℝ≥0∞) :
    c ^ (s : ℝ) * c ^ (t : ℝ) = c := by
  rw [← ENNReal.rpow_add_of_nonneg _ _ s.coe_nonneg t.coe_nonneg, ← NNReal.coe_add, hst]; simp

/-- The case of two functions on the line with supremum 1. -/
lemma pl_real_normalized {f g h : ℝ → ℝ≥0∞} (hf : Measurable f) (hg : Measurable g) (hh : Measurable h)
    {s t : ℝ≥0} (hs : 0 < s) (ht : 0 < t) (hst : s + t = 1)
    (H : ∀ x y, f x ^ (s : ℝ) * g y ^ (t : ℝ) ≤ h ((s : ℝ) • x + (t : ℝ) • y))
    (hf1 : ⨆ x, f x = 1) (hg1 : ⨆ x, g x = 1) :
    (∫⁻ x, f x) ^ (s : ℝ) * (∫⁻ x, g x) ^ (t : ℝ) ≤ ∫⁻ x, h x := by
  refine (ENNReal.geom_mean_le_arith_mean2_weighted s t _ _ hst).trans ?_
  have hmeas : ∀ {f : ℝ → ℝ≥0∞}, Measurable f → ∀ c, MeasurableSet {x | ENNReal.ofReal c < f x} :=
    fun hf c => measurableSet_lt measurable_const hf
  have hanti : ∀ f : ℝ → ℝ≥0∞, Measurable fun c : ℝ => volume {x | ENNReal.ofReal c < f x} := fun f =>
    Antitone.measurable fun a b hab => measure_mono fun x hx =>
      (ENNReal.ofReal_le_ofReal hab).trans_lt hx
  rw [lintegral_layer hf, lintegral_layer hg, lintegral_layer hh, ← lintegral_const_mul _ (hanti f),
    ← lintegral_const_mul _ (hanti g), ← lintegral_add_left ((hanti f).const_mul _)]
  refine lintegral_mono fun c => ?_
  set a := ENNReal.ofReal c
  rcases le_or_gt 1 a with ha | ha
  · have h1 : ∀ f : ℝ → ℝ≥0∞, ⨆ x, f x = 1 → {x | a < f x} = ∅ := fun f hf1 =>
      eq_empty_of_forall_notMem fun x hx =>
        absurd (le_iSup f x) (not_le.2 (hf1 ▸ ha.trans_lt hx))
    rw [h1 f hf1, h1 g hg1]; simp
  · have h1 : ∀ f : ℝ → ℝ≥0∞, ⨆ x, f x = 1 → {x | a < f x}.Nonempty := fun f hf1 =>
by
      obtain ⟨x, hx⟩ := lt_iSup_iff.1 (hf1.symm ▸ ha : a < ⨆ x, f x)
      exact ⟨x, hx⟩
    have h2 : ∀ (r : ℝ≥0) (S : Set ℝ), volume ((r : ℝ) • S) = r * volume S := fun r S => by
      rw [addHaar_smul]; simp
    rw [← h2, ← h2]
    refine (add_le_real ((hmeas hf c).const_smul₀ _) ((hmeas hg c).const_smul₀ _)
      ((h1 f hf1).smul_set) ((h1 g hg1).smul_set)).trans (measure_mono ?_)
    rintro _ ⟨_, ⟨x, hx, rfl⟩, _, ⟨y, hy, rfl⟩, rfl⟩
    refine lt_of_lt_of_le ?_ (H x y)
    rw [← rpow_mul_rpow_self hst a]
    exact ENNReal.mul_lt_mul (ENNReal.rpow_lt_rpow hx hs) (ENNReal.rpow_lt_rpow hy ht)

lemma pl_real : PL ℝ volume := by
  intro f g h hf hg hh s t hs ht hst H
  have hs' : (0 : ℝ) < s := hs
  have ht' : (0 : ℝ) < t := ht
  -- bounded functions, by scaling
  have hbdd : ∀ f g : ℝ → ℝ≥0∞, Measurable f → Measurable g → ⨆ x, f x ≠ ∞ → ⨆ x, g x ≠ ∞ →
      (∀ x y, f x ^ (s : ℝ) * g y ^ (t : ℝ) ≤ h ((s : ℝ) • x + (t : ℝ) • y)) →
      (∫⁻ x, f x) ^ (s : ℝ) * (∫⁻ x, g x) ^ (t : ℝ) ≤ ∫⁻ x, h x := by
    intro f g hf hg hF hG H
    set F := ⨆ x, f x with hFdef
    set G := ⨆ x, g x with hGdef
    have hzero : ∀ f : ℝ → ℝ≥0∞, ⨆ x, f x = 0 → ∫⁻ x, f x = 0 := fun f h0 => by
      rw [ENNReal.iSup_eq_zero] at h0; simp [h0]
    by_cases hF0 : F = 0
    · rw [hzero f hF0, ENNReal.zero_rpow_of_pos hs', zero_mul]; exact zero_le
    by_cases hG0 : G = 0
    · rw [hzero g hG0, ENNReal.zero_rpow_of_pos ht', mul_zero]; exact zero_le
    have key := pl_real_normalized (f := fun x => F⁻¹ * f x) (g := fun x => G⁻¹ * g x)
      (h := fun x => (F⁻¹ ^ (s : ℝ) * G⁻¹ ^ (t : ℝ)) * h x) (hf.const_mul _) (hg.const_mul _)
      (hh.const_mul _) hs ht hst (fun x y => by
        rw [ENNReal.mul_rpow_of_nonneg _ _ hs'.le, ENNReal.mul_rpow_of_nonneg _ _ ht'.le,
          mul_mul_mul_comm]
        exact mul_le_mul_right (H x y) _)
      (by rw [← ENNReal.mul_iSup, ← hFdef, ENNReal.inv_mul_cancel hF0 hF])
      (by rw [← ENNReal.mul_iSup, ← hGdef, ENNReal.inv_mul_cancel hG0 hG])
    rw [lintegral_const_mul _ hf, lintegral_const_mul _ hg, lintegral_const_mul _ hh,
      ENNReal.mul_rpow_of_nonneg _ _ hs'.le, ENNReal.mul_rpow_of_nonneg _ _ ht'.le,
      mul_mul_mul_comm] at key
    have hF1 : F⁻¹ ^ (s : ℝ) ≠ 0 := by
      simp [ENNReal.rpow_eq_zero_iff, hs', hs'.le, hF, not_lt.2 hs'.le]
    have hG1 : G⁻¹ ^ (t : ℝ) ≠ 0 := by
      simp [ENNReal.rpow_eq_zero_iff, ht', ht'.le, hG, not_lt.2 ht'.le]
    have hF2 : F⁻¹ ^ (s : ℝ) ≠ ∞ := ENNReal.rpow_ne_top_of_nonneg hs'.le (by simpa using hF0)
    have hG2 : G⁻¹ ^ (t : ℝ) ≠ ∞ := ENNReal.rpow_ne_top_of_nonneg ht'.le (by simpa using hG0)
    exact (ENNReal.mul_le_mul_iff_right (mul_ne_zero hF1 hG1) (ENNReal.mul_ne_top hF2 hG2)).1 key
  -- truncation
  have htr : ∀ n : ℕ, (∫⁻ x, min (f x) n) ^ (s : ℝ) * (∫⁻ x, min (g x) n) ^ (t : ℝ) ≤ ∫⁻ x, h x := by
    intro n
    have hn : ∀ f : ℝ → ℝ≥0∞, ⨆ x, min (f x) (n : ℝ≥0∞) ≠ ∞ := fun f =>
      ne_top_of_le_ne_top (ENNReal.natCast_ne_top n) (iSup_le fun x => min_le_right _ _)
    refine hbdd _ _ (hf.min measurable_const) (hg.min measurable_const) (hn f) (hn g) fun x y => ?_
    refine le_trans ?_ (H x y)
    gcongr <;> exact min_le_left _ _
  have hsup : ∀ {f : ℝ → ℝ≥0∞}, Measurable f → ∀ {r : ℝ}, 0 < r →
      (∫⁻ x, f x) ^ r = ⨆ n : ℕ, (∫⁻ x, min (f x) n) ^ r ∧
        Monotone fun n : ℕ => (∫⁻ x, min (f x) n) ^ r := by
    intro f hf r hr
    have hmono : Monotone fun (n : ℕ) x => min (f x) (n : ℝ≥0∞) := fun a b hab x =>
      min_le_min le_rfl (by exact_mod_cast hab)
    have h1 : ∫⁻ x, f x = ⨆ n : ℕ, ∫⁻ x, min (f x) n := by
      rw [← lintegral_iSup (fun n => hf.min measurable_const) hmono]
      refine lintegral_congr fun x => ?_
      rw [← inf_iSup_eq, ENNReal.iSup_natCast, inf_top_eq]
    have h2 : Monotone fun n : ℕ => ∫⁻ x, min (f x) n := fun a b hab => lintegral_mono (hmono hab)
    refine ⟨?_, fun a b hab => ENNReal.rpow_le_rpow (h2 hab) hr.le⟩
    rw [h1]
    exact Monotone.map_iSup_of_continuousAt (f := fun x : ℝ≥0∞ => x ^ r)
      ENNReal.continuous_rpow_const.continuousAt (ENNReal.monotone_rpow_of_nonneg hr.le)
      (ENNReal.zero_rpow_of_pos hr)
  rw [(hsup hf hs').1, (hsup hg ht').1, ENNReal.iSup_mul]
  refine iSup_le fun i => ?_
  rw [ENNReal.mul_iSup]
  refine iSup_le fun j => ?_
  exact (mul_le_mul' ((hsup hf hs').2 (le_max_left i j)) ((hsup hg ht').2 (le_max_right i j))).trans
    (htr (max i j))

/-! ## Induction on the dimension -/

lemma PL.prod {X Y : Type*} [AddCommGroup X] [Module ℝ X] [MeasurableSpace X] [AddCommGroup Y] [Module ℝ Y]
    [MeasurableSpace Y] {μ : Measure X} {ν : Measure Y} [SFinite μ] [SFinite ν] (hX : PL X μ) (hY : PL Y ν) :
    PL (X × Y) (μ.prod ν) := by
  intro f g h hf hg hh s t hs ht hst H
  rw [lintegral_prod _ hf.aemeasurable, lintegral_prod _ hg.aemeasurable, lintegral_prod _ hh.aemeasurable]
  refine hX _ _ _ hf.lintegral_prod_right' hg.lintegral_prod_right' hh.lintegral_prod_right'
    s t hs ht hst fun x₁ x₂ => ?_
  exact hY _ _ _ (hf.comp measurable_prodMk_left) (hg.comp measurable_prodMk_left)
    (hh.comp measurable_prodMk_left) s t hs ht hst fun y₁ y₂ => H (x₁, y₁) (x₂, y₂)

lemma PL.of_linearMap {X Y : Type*} [AddCommGroup X] [Module ℝ X] [MeasurableSpace X] [AddCommGroup Y]
    [Module ℝ Y] [MeasurableSpace Y] {μ : Measure X} {ν : Measure Y} (e : X →ₗ[ℝ] Y)
    (he : MeasurePreserving e μ ν) (hX : PL X μ) : PL Y ν := by
  intro f g h hf hg hh s t hs ht hst H
  rw [← he.lintegral_comp hf, ← he.lintegral_comp hg, ← he.lintegral_comp hh]
  refine hX _ _ _ (hf.comp he.measurable) (hg.comp he.measurable) (hh.comp he.measurable) s t hs ht hst
    fun x y => ?_
  simpa using H (e x) (e y)

lemma pl_pi (n : ℕ) : PL (Fin n → ℝ) volume := by
  induction n with
  | zero =>
    intro f g h _ _ _ s t _ _ _ H
    have huniv : (volume : Measure (Fin 0 → ℝ)) univ = 1 := by
      rw [volume_pi, ← pi_univ univ, pi_pi]; simp
    simp only [lintegral_unique, huniv, mul_one]
    exact (H _ _).trans_eq (congrArg h (Subsingleton.elim _ _))
  | succ n ih =>
    have he := (volume_preserving_piFinSuccAbove (fun _ : Fin (n + 1) => ℝ) 0).symm
    have hcons : ∀ z, (MeasurableEquiv.piFinSuccAbove (fun _ : Fin (n + 1) => ℝ) 0).symm z =
        Fin.cons z.1 z.2 := fun z => by
      funext i; refine Fin.cases ?_ (fun j => ?_) i <;> simp [MeasurableEquiv.piFinSuccAbove]
    refine (pl_real.prod ih).of_linearMap (e :=
      { toFun := (MeasurableEquiv.piFinSuccAbove (fun _ : Fin (n + 1) => ℝ) 0).symm
        map_add' := fun a b => by
          simp only [hcons]; funext i; refine Fin.cases ?_ (fun j => ?_) i <;> simp
        map_smul' := fun c a => by
          simp only [hcons]; funext i; refine Fin.cases ?_ (fun j => ?_) i <;> simp }) he

/-- The Prékopa–Leindler inequality for a Haar measure on a finite-dimensional real space. -/
theorem prekopa_leindler {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
    [MeasurableSpace E] [BorelSpace E] (μ : Measure E) [μ.IsAddHaarMeasure] : PL E μ := by
  let e : E ≃L[ℝ] (Fin (finrank ℝ E) → ℝ) := (ContinuousLinearEquiv.ofFinrankEq (by simp)).symm.symm
  let ν : Measure E := volume.map e.symm
  haveI : ν.IsAddHaarMeasure := e.symm.isAddHaarMeasure_map volume
  have h1 : PL E ν := (pl_pi _).of_linearMap e.symm.toLinearMap
    ⟨e.symm.continuous.measurable, rfl⟩
  have h2 : μ = addHaarScalarFactor μ ν • ν := isAddLeftInvariant_eq_smul μ ν
  intro f g h hf hg hh s t hs ht hst H
  have h3 := h1 f g h hf hg hh s t hs ht hst H
  rw [h2]
  simp only [lintegral_smul_measure, ENNReal.smul_def, smul_eq_mul]
  rw [ENNReal.mul_rpow_of_nonneg _ _ s.coe_nonneg, ENNReal.mul_rpow_of_nonneg _ _ t.coe_nonneg, mul_mul_mul_comm,
    rpow_mul_rpow_self hst]
  gcongr

/-! ## The Brunn–Minkowski inequality -/

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] (μ : Measure E) [μ.IsAddHaarMeasure]

/-- Multiplicative form for compact sets. -/
lemma multiplicative {K L : Set E} (hK : IsCompact K) (hL : IsCompact L) {s t : ℝ≥0} (hs : 0 < s)
    (ht : 0 < t) (hst : s + t = 1) :
    μ K ^ (s : ℝ) * μ L ^ (t : ℝ) ≤ μ ((s : ℝ) • K + (t : ℝ) • L) := by
  have hM : IsCompact ((s : ℝ) • K + (t : ℝ) • L) := (hK.smul _).add (hL.smul _)
  have h := prekopa_leindler μ (K.indicator 1) (L.indicator 1) (((s : ℝ) • K + (t : ℝ) • L).indicator 1)
    (measurable_one.indicator hK.measurableSet) (measurable_one.indicator hL.measurableSet)
    (measurable_one.indicator hM.measurableSet) s t hs ht hst fun x y => by
      by_cases hx : x ∈ K
      · by_cases hy : y ∈ L
        · rw [indicator_of_mem hx, indicator_of_mem hy,
            indicator_of_mem (add_mem_add (smul_mem_smul_set hx) (smul_mem_smul_set hy))]
          simp
        · rw [indicator_of_notMem hy, ENNReal.zero_rpow_of_pos (by exact_mod_cast ht), mul_zero]
          exact zero_le
      · rw [indicator_of_notMem hx, ENNReal.zero_rpow_of_pos (by exact_mod_cast hs), zero_mul]
        exact zero_le
  rwa [lintegral_indicator_one hK.measurableSet, lintegral_indicator_one hL.measurableSet,
    lintegral_indicator_one hM.measurableSet] at h

lemma compact_case (hn : 0 < finrank ℝ E) {K L : Set E} (hK : IsCompact K) (hL : IsCompact L)
    (hK0 : μ K ≠ 0) (hL0 : μ L ≠ 0) :
    μ K ^ (1 / (finrank ℝ E : ℝ)) + μ L ^ (1 / (finrank ℝ E : ℝ)) ≤
      μ (K + L) ^ (1 / (finrank ℝ E : ℝ)) := by
  set n := finrank ℝ E
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  -- `a` and `b` are the `n`-th roots of the volumes
  obtain ⟨a, ha⟩ : ∃ a : ℝ≥0, (a : ℝ≥0∞) = μ K ^ (1 / (n : ℝ)) :=
    ⟨_, ENNReal.coe_toNNReal (ENNReal.rpow_ne_top_of_nonneg (by positivity) hK.measure_lt_top.ne)⟩
  obtain ⟨b, hb⟩ : ∃ b : ℝ≥0, (b : ℝ≥0∞) = μ L ^ (1 / (n : ℝ)) :=
    ⟨_, ENNReal.coe_toNNReal (ENNReal.rpow_ne_top_of_nonneg (by positivity) hL.measure_lt_top.ne)⟩
  have hroot : ∀ (c : ℝ≥0) (x : ℝ≥0∞), (c : ℝ≥0∞) = x ^ (1 / (n : ℝ)) → x = (c : ℝ≥0∞) ^ n := by
    intro c x h
    rw [h, ← ENNReal.rpow_natCast, ← ENNReal.rpow_mul, one_div, inv_mul_cancel₀ hn'.ne', ENNReal.rpow_one]
  have ha0 : 0 < a := by
    rw [pos_iff_ne_zero]; rintro rfl
    exact hK0 (by rw [hroot 0 _ ha]; simp [hn.ne'])
  have hb0 : 0 < b := by
    rw [pos_iff_ne_zero]; rintro rfl
    exact hL0 (by rw [hroot 0 _ hb]; simp [hn.ne'])
  have hscale : ∀ (c : ℝ≥0) (S : Set E), μ ((c : ℝ) • S) = (c : ℝ≥0∞) ^ n * μ S := by
    intro c S
    rw [addHaar_smul, abs_of_nonneg (by positivity), ENNReal.ofReal_pow c.coe_nonneg, ENNReal.ofReal_coe_nnreal]
  have hunit : ∀ (c : ℝ≥0) (S : Set E), 0 < c → μ S = (c : ℝ≥0∞) ^ n → μ (((c⁻¹ : ℝ≥0) : ℝ) • S) = 1 := by
    intro c S hc hS
    rw [hscale, hS, ← mul_pow, ← ENNReal.coe_mul, inv_mul_cancel₀ hc.ne']; simp
  have hab : 0 < a + b := add_pos ha0 hb0
  have h := multiplicative μ (hK.smul ((a⁻¹ : ℝ≥0) : ℝ)) (hL.smul ((b⁻¹ : ℝ≥0) : ℝ))
    (s := a / (a + b)) (t := b / (a + b)) (div_pos ha0 hab) (div_pos hb0 hab)
    (by rw [← add_div, div_self hab.ne'])
  rw [hunit a K ha0 (hroot a _ ha), hunit b L hb0 (hroot b _ hb)] at h
  have h1 : ((a / (a + b) : ℝ≥0) : ℝ) • (((a⁻¹ : ℝ≥0) : ℝ) • K) +
      ((b / (a + b) : ℝ≥0) : ℝ) • (((b⁻¹ : ℝ≥0) : ℝ) • L) = (((a + b)⁻¹ : ℝ≥0) : ℝ) • (K + L) := by
    have h2 : a / (a + b) * a⁻¹ = (a + b)⁻¹ := by field_simp
    have h3 : b / (a + b) * b⁻¹ = (a + b)⁻¹ := by field_simp
    rw [smul_smul, smul_smul, ← NNReal.coe_mul, ← NNReal.coe_mul, h2, h3, smul_add]
  rw [h1, hscale, ENNReal.one_rpow, ENNReal.one_rpow, one_mul] at h
  have h4 : ((a + b : ℝ≥0) : ℝ≥0∞) ^ n ≤ μ (K + L) := by
    calc ((a + b : ℝ≥0) : ℝ≥0∞) ^ n = ((a + b : ℝ≥0) : ℝ≥0∞) ^ n * 1 := (mul_one _).symm
      _ ≤ ((a + b : ℝ≥0) : ℝ≥0∞) ^ n * ((((a + b)⁻¹ : ℝ≥0) : ℝ≥0∞) ^ n * μ (K + L)) := by gcongr
      _ = μ (K + L) := by
        rw [← mul_assoc, ← mul_pow, ← ENNReal.coe_mul, mul_inv_cancel₀ hab.ne']; simp
  calc μ K ^ (1 / (n : ℝ)) + μ L ^ (1 / (n : ℝ)) = ((a + b : ℝ≥0) : ℝ≥0∞) := by
        rw [← ha, ← hb, ENNReal.coe_add]
    _ = (((a + b : ℝ≥0) : ℝ≥0∞) ^ n) ^ (1 / (n : ℝ)) := by
        rw [← ENNReal.rpow_natCast, ← ENNReal.rpow_mul, mul_one_div_cancel hn'.ne', ENNReal.rpow_one]
    _ ≤ _ := ENNReal.rpow_le_rpow h4 (by positivity)

/-- Q3915398, **Brunn–Minkowski theorem**: let `μ` be Lebesgue measure on `ℝ^n` (any Haar measure on a real
normed space of finite dimension `n ≥ 1`) and `A`, `B` nonempty measurable sets, for example nonempty
compact sets. Then `μ(A + B)^(1/n) ≥ μ(A)^(1/n) + μ(B)^(1/n)`, where `A + B` is the Minkowski sum (its
outer measure is meant if it is not measurable). -/
theorem brunn_minkowski (hn : 0 < finrank ℝ E) {A B : Set E} (hA : MeasurableSet A) (hB : MeasurableSet B)
    (hA0 : A.Nonempty) (hB0 : B.Nonempty) :
    μ A ^ (1 / (finrank ℝ E : ℝ)) + μ B ^ (1 / (finrank ℝ E : ℝ)) ≤
      μ (A + B) ^ (1 / (finrank ℝ E : ℝ)) := by
  have hr : (0 : ℝ) < 1 / finrank ℝ E := by positivity
  by_cases hA1 : μ A = 0
  · obtain ⟨a, ha⟩ := hA0
    rw [hA1, ENNReal.zero_rpow_of_pos hr, zero_add]
    refine ENNReal.rpow_le_rpow ?_ hr.le
    calc μ B = μ ((fun x => a + x) '' B) := by simp
      _ ≤ _ := measure_mono (by rintro _ ⟨x, hx, rfl⟩; exact add_mem_add ha hx)
  by_cases hB1 : μ B = 0
  · obtain ⟨b, hb⟩ := hB0
    rw [hB1, ENNReal.zero_rpow_of_pos hr, add_zero]
    refine ENNReal.rpow_le_rpow ?_ hr.le
    calc μ A = μ ((fun x => x + b) '' A) := by simp
      _ ≤ _ := measure_mono (by rintro _ ⟨x, hx, rfl⟩; exact add_mem_add hx hb)
  have hpos : ∀ {x : ℝ≥0∞}, x ≠ 0 → x ^ (1 / (finrank ℝ E : ℝ)) ≠ 0 := fun hx h =>
    hx ((ENNReal.rpow_eq_zero_iff_of_pos hr).1 h)
  have happ : ∀ {S : Set E}, MeasurableSet S → ∀ {c : ℝ≥0∞}, c < μ S ^ (1 / (finrank ℝ E : ℝ)) →
      ∃ K ⊆ S, IsCompact K ∧ μ K ≠ 0 ∧ c < μ K ^ (1 / (finrank ℝ E : ℝ)) := by
    intro S hS c hc
    have h1 : c ^ (finrank ℝ E : ℝ) < μ S := by
      rwa [one_div, ENNReal.lt_rpow_inv_iff (by exact_mod_cast hn)] at hc
    obtain ⟨K, hKS, hK, hcK⟩ := hS.exists_lt_isCompact h1
    refine ⟨K, hKS, hK, ne_bot_of_gt hcK, ?_⟩
    rwa [one_div, ENNReal.lt_rpow_inv_iff (by exact_mod_cast hn)]
  refine le_of_forall_lt fun c hc => ?_
  obtain ⟨a, ha, b, hb, hab⟩ := ENNReal.exists_lt_add_of_lt_add hc (hpos hA1) (hpos hB1)
  obtain ⟨K, hKA, hK, hK0, haK⟩ := happ hA ha
  obtain ⟨L, hLB, hL, hL0, hbL⟩ := happ hB hb
  calc c < a + b := hab
    _ ≤ _ := add_le_add haK.le hbL.le
    _ ≤ _ := compact_case μ hn hK hL hK0 hL0
    _ ≤ _ := ENNReal.rpow_le_rpow (measure_mono (add_subset_add hKA hLB)) hr.le

end Thousand.BrunnMinkowski
