import Mathlib.Probability.CDF
import Mathlib.MeasureTheory.Measure.Prod
import Mathlib.MeasureTheory.Constructions.Pi
import Thousand.ProbabilityGlivenko

/-!
# Sklar's theorem

A copula is the joint distribution function of a random vector with uniform marginals. Sklar's theorem: every
joint distribution function is a copula applied to its marginal distribution functions.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Filter Topology Set Function
open Thousand.Glivenko

namespace Thousand.Sklar

variable {ι : Type*} [Fintype ι]

/-- The uniform distribution on `[0, 1]`. -/
noncomputable def unif : Measure ℝ := volume.restrict (Icc 0 1)

instance : IsProbabilityMeasure unif := ⟨by simp [unif]⟩

/-- A function `C` on the cube `[0, 1]^ι` is a **copula** if it is the joint distribution function of a random
vector, with law `π`, all whose components are uniformly distributed on `[0, 1]`. -/
def IsCopula (C : (ι → ℝ) → ℝ) : Prop :=
  ∃ π : Measure (ι → ℝ), IsProbabilityMeasure π ∧ (∀ i, π.map (fun x => x i) = unif) ∧
    ∀ u, (∀ i, u i ∈ Icc (0 : ℝ) 1) → C u = π.real (Iic u)

theorem unif_Iic {u : ℝ} (hu : u ∈ Icc (0 : ℝ) 1) : unif.real (Iic u) = u := by
  have : Iic u ∩ Icc (0 : ℝ) 1 = Icc 0 u := by
    ext x; simp only [mem_inter_iff, mem_Iic, mem_Icc]
    constructor
    · rintro ⟨h1, h2, h3⟩; exact ⟨h2, h1⟩
    · rintro ⟨h1, h2⟩; exact ⟨h2, h1, h2.trans hu.2⟩
  rw [unif, measureReal_restrict_apply measurableSet_Iic, this, Real.volume_real_Icc_of_le hu.1, sub_zero]

/-- A probability measure on the line with `P(U ≤ u) = u` for `0 < u < 1` is uniform. -/
theorem eq_unif {ν : Measure ℝ} [IsProbabilityMeasure ν] (h : ∀ u ∈ Ioo (0 : ℝ) 1, ν.real (Iic u) = u) :
    ν = unif := by
  have h0 : ∀ x ≤ 0, ν.real (Iic x) = 0 := by
    intro x hx
    refine le_antisymm (le_of_forall_gt_imp_ge_of_dense fun ε hε => ?_) measureReal_nonneg
    have h1 : min ε (1 / 2) ∈ Ioo (0 : ℝ) 1 := ⟨by positivity, (min_le_right _ _).trans_lt (by norm_num)⟩
    calc ν.real (Iic x) ≤ ν.real (Iic (min ε (1 / 2))) :=
          measureReal_mono (Iic_subset_Iic.2 (hx.trans h1.1.le))
      _ ≤ ε := by rw [h _ h1]; exact min_le_left _ _
  have h1 : ∀ x, 1 ≤ x → ν.real (Iic x) = 1 := by
    intro x hx
    refine le_antisymm measureReal_le_one (le_of_forall_lt_imp_le_of_dense fun c hc => ?_)
    have h1 : max c (1 / 2) ∈ Ioo (0 : ℝ) 1 := ⟨lt_max_of_lt_right (by norm_num), max_lt hc (by norm_num)⟩
    calc c ≤ ν.real (Iic (max c (1 / 2))) := by rw [h _ h1]; exact le_max_left _ _
      _ ≤ ν.real (Iic x) := measureReal_mono (Iic_subset_Iic.2 (h1.2.le.trans hx))
  refine Measure.eq_of_cdf _ _ (StieltjesFunction.ext fun x => ?_)
  rw [cdf_eq_real, cdf_eq_real]
  rcases le_or_gt x 0 with hx | hx
  · rw [h0 x hx]
    refine (le_antisymm ?_ measureReal_nonneg).symm
    calc unif.real (Iic x) ≤ unif.real (Iic 0) := measureReal_mono (Iic_subset_Iic.2 hx)
      _ = 0 := unif_Iic (by simp)
  rcases lt_or_ge x 1 with hx' | hx'
  · rw [h x ⟨hx, hx'⟩, unif_Iic ⟨hx.le, hx'.le⟩]
  · rw [h1 x hx']
    refine (le_antisymm measureReal_le_one ?_).symm
    calc (1 : ℝ) = unif.real (Iic 1) := (unif_Iic (by simp)).symm
      _ ≤ _ := measureReal_mono (Iic_subset_Iic.2 hx')

/-! ### The distributional transform -/

/-- The distributional transform `F(x-) + v (F(x) - F(x-))`. -/
noncomputable def transform (ν : Measure ℝ) (p : ℝ × ℝ) : ℝ :=
  ν.real (Iio p.1) + p.2 * (ν.real (Iic p.1) - ν.real (Iio p.1))

theorem measurable_transform (ν : Measure ℝ) [IsProbabilityMeasure ν] : Measurable (transform ν) := by
  have h1 : Measurable fun x : ℝ => ν.real (Iio x) :=
    Monotone.measurable fun a b h => measureReal_mono (Iio_subset_Iio h)
  have h2 : Measurable fun x : ℝ => ν.real (Iic x) :=
    Monotone.measurable fun a b h => measureReal_mono (Iic_subset_Iic.2 h)
  have h3 : Measurable fun p : ℝ × ℝ => ν.real (Iio p.1) := h1.comp measurable_fst
  have h4 : Measurable fun p : ℝ × ℝ => ν.real (Iic p.1) := h2.comp measurable_fst
  exact h3.add (measurable_snd.mul (h4.sub h3))

theorem jump (ν : Measure ℝ) [IsProbabilityMeasure ν] (x : ℝ) :
    ν.real (Iic x) = ν.real (Iio x) + ν.real {x} := by
  rw [← measureReal_union (by simp) (measurableSet_singleton x), Iio_union_right]

/-- The distributional transform of a random variable is uniformly distributed. -/
theorem map_transform (ν : Measure ℝ) [IsProbabilityMeasure ν] : (ν.prod unif).map (transform ν) = unif := by
  have hm := measurable_transform ν
  haveI : IsProbabilityMeasure ((ν.prod unif).map (transform ν)) := inferInstance
  -- two inequalities
  have key : ∀ u ∈ Ioo (0 : ℝ) 1, u ≤ (ν.prod unif).real (transform ν ⁻¹' Iic u) ∧
      (ν.prod unif).real (transform ν ⁻¹' Iio u) ≤ u := by
    intro u hu
    obtain ⟨b, hb⟩ := ((tendsto_cdf_atTop ν).eventually_const_lt hu.2).exists
    set q := quantile ν u
    have hq1 : u ≤ ν.real (Iio q) + ν.real {q} := by
      rw [← jump, ← cdf_eq_real]; exact le_cdf_quantile hu.1 hb.le
    have hq2 : ν.real (Iio q) ≤ u := measure_Iio_quantile_le hu.1
    set l := ν.real (Iio q)
    set p := ν.real {q}
    have hp : 0 ≤ p := measureReal_nonneg
    obtain ⟨v, hv, hv'⟩ : ∃ v ∈ Icc (0 : ℝ) 1, l + v * p = u := by
      rcases hp.eq_or_lt with h | h
      · exact ⟨0, by simp, by rw [← h] at hq1 ⊢; linarith⟩
      · exact ⟨(u - l) / p, ⟨div_nonneg (by linarith) hp, (div_le_one h).2 (by linarith)⟩, by field_simp; ring⟩
    have hA : (ν.prod unif).real (Iio q ×ˢ Icc (0 : ℝ) 1 ∪ {q} ×ˢ Iic v) = u := by
      rw [measureReal_union _ ((measurableSet_singleton _).prod measurableSet_Iic), measureReal_prod_prod,
        measureReal_prod_prod, unif_Iic hv]
      · have : unif.real (Icc (0 : ℝ) 1) = 1 := by simp [unif]
        rw [this, mul_one, mul_comm]; exact hv'
      · refine disjoint_left.2 ?_
        rintro ⟨x, y⟩ ⟨h1, -⟩ ⟨h2, -⟩
        exact (ne_of_lt h1) h2
    have hae : ∀ᵐ z ∂(ν.prod unif), z.2 ∈ Icc (0 : ℝ) 1 := by
      have : ∀ᵐ y ∂unif, y ∈ Icc (0 : ℝ) 1 := ae_restrict_mem measurableSet_Icc
      exact (Measure.quasiMeasurePreserving_snd (μ := ν) (ν := unif)).ae this
    constructor
    · refine hA.symm.trans_le ?_
      refine ENNReal.toReal_mono (measure_ne_top _ _) (measure_mono_ae ?_)
      filter_upwards [hae] with z hz
      rintro (⟨h1, -⟩ | ⟨h1, h2⟩)
      · show transform ν z ≤ u
        have h3 : ν.real (Iic z.1) ≤ l := measureReal_mono (Iic_subset_Iio.2 h1)
        have h4 : ν.real (Iio z.1) ≤ ν.real (Iic z.1) := measureReal_mono Iio_subset_Iic_self
        unfold transform
        nlinarith [hz.2]
      · show transform ν z ≤ u
        have h1 : z.1 = q := h1
        have h2 : z.2 ≤ v := h2
        unfold transform
        rw [jump, h1, add_sub_cancel_left, ← hv']
        gcongr
    · refine le_trans ?_ hA.le
      refine ENNReal.toReal_mono (measure_ne_top _ _) (measure_mono_ae ?_)
      filter_upwards [hae] with z hz h
      have h : transform ν z < u := h
      unfold transform at h
      have h4 : ν.real (Iio z.1) ≤ ν.real (Iic z.1) := measureReal_mono Iio_subset_Iic_self
      rcases lt_trichotomy z.1 q with h1 | h1 | h1
      · exact Or.inl ⟨h1, hz⟩
      · refine Or.inr ⟨h1, ?_⟩
        rw [jump, h1, add_sub_cancel_left, ← hv'] at h
        exact (lt_of_mul_lt_mul_right (by linarith : z.2 * p < v * p) hp).le
      · exfalso
        have h5 : ν.real (Iic q) ≤ ν.real (Iio z.1) := measureReal_mono (Iic_subset_Iio.2 h1)
        rw [jump] at h5
        nlinarith [hz.1]
  refine eq_unif fun u hu => ?_
  rw [map_measureReal_apply hm measurableSet_Iic]
  refine le_antisymm (le_of_forall_gt_imp_ge_of_dense fun w hw => ?_) (key u hu).1
  rcases lt_or_ge w 1 with h1 | h1
  · refine le_trans ?_ (key w ⟨hu.1.trans hw, h1⟩).2
    exact measureReal_mono (preimage_mono (Iic_subset_Iio.2 hw))
  · exact measureReal_le_one.trans h1

/-- Almost surely, `X ≤ x` if and only if the transform of `X` is at most `F(x)`. -/
theorem transform_le_iff (ν : Measure ℝ) [IsProbabilityMeasure ν] (x : ℝ) :
    ∀ᵐ z ∂(ν.prod unif), (z.1 ≤ x ↔ transform ν z ≤ cdf ν x) := by
  have hm := measurable_transform ν
  have hae : ∀ᵐ z ∂(ν.prod unif), z.2 ∈ Icc (0 : ℝ) 1 := by
    have : ∀ᵐ y ∂unif, y ∈ Icc (0 : ℝ) 1 := ae_restrict_mem measurableSet_Icc
    exact (Measure.quasiMeasurePreserving_snd (μ := ν) (ν := unif)).ae this
  have h1 : (Prod.fst ⁻¹' Iic x : Set (ℝ × ℝ)) ≤ᵐ[ν.prod unif] (transform ν ⁻¹' Iic (cdf ν x) : Set (ℝ × ℝ)) := by
    filter_upwards [hae] with z hz h
    have h : z.1 ≤ x := h
    show transform ν z ≤ cdf ν x
    have h4 : ν.real (Iio z.1) ≤ ν.real (Iic z.1) := measureReal_mono Iio_subset_Iic_self
    have h5 : ν.real (Iic z.1) ≤ ν.real (Iic x) := measureReal_mono (Iic_subset_Iic.2 h)
    rw [cdf_eq_real]
    unfold transform
    nlinarith [hz.2]
  have h2 : (ν.prod unif) (transform ν ⁻¹' Iic (cdf ν x)) ≤ (ν.prod unif) (Prod.fst ⁻¹' Iic x) := by
    rw [← ENNReal.toReal_le_toReal (measure_ne_top _ _) (measure_ne_top _ _)]
    have h3 : (ν.prod unif).real (transform ν ⁻¹' Iic (cdf ν x)) = cdf ν x := by
      rw [← map_measureReal_apply hm measurableSet_Iic, map_transform, unif_Iic ⟨cdf_nonneg ν x, cdf_le_one ν x⟩]
    have h4 : (ν.prod unif).real (Prod.fst ⁻¹' Iic x) = cdf ν x := by
      rw [← map_measureReal_apply measurable_fst measurableSet_Iic, measurePreserving_fst.map_eq, cdf_eq_real]
    exact (h3.trans h4.symm).le
  have h3 := ae_eq_of_ae_subset_of_measure_ge h1 h2 (measurable_fst measurableSet_Iic).nullMeasurableSet
    (measure_ne_top _ _)
  filter_upwards [h3] with z hz
  exact hz

/-! ### Copulas -/

theorem marginal_prob {μ : Measure (ι → ℝ)} [IsProbabilityMeasure μ] (i : ι) :
    IsProbabilityMeasure (μ.map (fun x => x i)) :=
  inferInstance

omit [Fintype ι] in
theorem Iic_eq (u : ι → ℝ) : Iic u = ⋂ i, (fun x : ι → ℝ => x i) ⁻¹' Iic (u i) := by
  ext x; simp [Pi.le_def]

/-- Copulas satisfy a Lipschitz condition. -/
theorem copula_sub_le {C : (ι → ℝ) → ℝ} (hC : IsCopula C) {u w : ι → ℝ} (hu : ∀ i, u i ∈ Icc (0 : ℝ) 1)
    (hw : ∀ i, w i ∈ Icc (0 : ℝ) 1) : C u - C w ≤ ∑ i, |u i - w i| := by
  obtain ⟨π, hπ, h1, h2⟩ := hC
  rw [h2 u hu, h2 w hw]
  have h3 : Iic u ⊆ Iic w ∪ ⋃ i, (fun x : ι → ℝ => x i) ⁻¹' Ioc (w i) (u i) := by
    intro x hx
    by_cases h : x ≤ w
    · exact Or.inl h
    · right
      simp only [Pi.le_def, not_forall, not_le] at h
      obtain ⟨i, hi⟩ := h
      exact mem_iUnion.2 ⟨i, hi, hx i⟩
  have h4 : π.real (Iic u) ≤ π.real (Iic w) + ∑ i, π.real ((fun x : ι → ℝ => x i) ⁻¹' Ioc (w i) (u i)) :=
    (measureReal_mono h3).trans ((measureReal_union_le _ _).trans
      (by gcongr; exact measureReal_iUnion_fintype_le _))
  have h5 (i : ι) : π.real ((fun x : ι → ℝ => x i) ⁻¹' Ioc (w i) (u i)) ≤ |u i - w i| := by
    rw [← map_measureReal_apply (measurable_pi_apply i) measurableSet_Ioc, h1 i]
    calc unif.real (Ioc (w i) (u i)) ≤ volume.real (Ioc (w i) (u i)) := by
          refine ENNReal.toReal_mono (by simp) (Measure.restrict_apply_le _ _)
      _ = max (u i - w i) 0 := by simp [Measure.real, ENNReal.toReal_ofReal']
      _ ≤ _ := max_le (le_abs_self _) (abs_nonneg _)
  have := Finset.sum_le_sum fun i (_ : i ∈ Finset.univ) => h5 i
  linarith

theorem copula_continuousOn {C : (ι → ℝ) → ℝ} (hC : IsCopula C) :
    ContinuousOn C {u | ∀ i, u i ∈ Icc (0 : ℝ) 1} := by
  intro w hw
  refine tendsto_iff_norm_sub_tendsto_zero.2 ?_
  have h1 : Tendsto (fun u : ι → ℝ => ∑ i, |u i - w i|) (𝓝[{u | ∀ i, u i ∈ Icc (0 : ℝ) 1}] w) (𝓝 0) := by
    have h : Continuous fun u : ι → ℝ => ∑ i, |u i - w i| := by fun_prop
    have h2 := h.tendsto w
    simp only [sub_self, abs_zero, Finset.sum_const_zero] at h2
    exact h2.mono_left nhdsWithin_le_nhds
  refine squeeze_zero' (Eventually.of_forall fun _ => norm_nonneg _) ?_ h1
  filter_upwards [self_mem_nhdsWithin] with u hu
  rw [Real.norm_eq_abs, abs_le]
  constructor
  · have := copula_sub_le hC hw hu
    have h3 : ∑ i, |w i - u i| = ∑ i, |u i - w i| := Finset.sum_congr rfl fun i _ => abs_sub_comm _ _
    linarith
  · exact copula_sub_le hC hu hw

/-- The transform of all coordinates of a random vector, with the same randomization. -/
noncomputable def vtransform (μ : Measure (ι → ℝ)) (z : (ι → ℝ) × ℝ) (i : ι) : ℝ :=
  transform (μ.map fun x => x i) (z.1 i, z.2)

omit [Fintype ι] in
theorem measurable_coord (i : ι) : Measurable fun z : (ι → ℝ) × ℝ => (z.1 i, z.2) :=
  ((measurable_pi_apply i).comp measurable_fst).prodMk measurable_snd

theorem map_coord (μ : Measure (ι → ℝ)) [IsProbabilityMeasure μ] (i : ι) :
    (μ.prod unif).map (fun z : (ι → ℝ) × ℝ => (z.1 i, z.2)) = (μ.map fun x => x i).prod unif := by
  have := Measure.map_prod_map μ unif (measurable_pi_apply i : Measurable fun x : ι → ℝ => x i) measurable_id
  rw [Measure.map_id] at this
  exact this.symm

theorem measurable_vtransform (μ : Measure (ι → ℝ)) [IsProbabilityMeasure μ] : Measurable (vtransform μ) := by
  refine measurable_pi_iff.2 fun i => ?_
  haveI := marginal_prob (μ := μ) i
  have h : (fun z => vtransform μ z i) =
      transform (μ.map fun x => x i) ∘ fun z : (ι → ℝ) × ℝ => (z.1 i, z.2) := rfl
  rw [h]
  have h2 : Measurable (transform (μ.map fun x => x i)) := measurable_transform _
  have h3 : Measurable fun z : (ι → ℝ) × ℝ => (z.1 i, z.2) := measurable_coord i
  exact h2.comp h3

theorem map_vtransform (μ : Measure (ι → ℝ)) [IsProbabilityMeasure μ] (i : ι) :
    ((μ.prod unif).map (vtransform μ)).map (fun x => x i) = unif := by
  haveI := marginal_prob (μ := μ) i
  have h2 : ((μ.prod unif).map (vtransform μ)).map (fun x => x i) =
      (μ.prod unif).map ((fun x : ι → ℝ => x i) ∘ vtransform μ) :=
    Measure.map_map (g := fun x : ι → ℝ => x i) (measurable_pi_apply i) (measurable_vtransform μ)
  rw [h2]
  have h1 := Measure.map_map (μ := μ.prod unif) (measurable_transform (μ.map fun x => x i)) (measurable_coord i)
  rw [map_coord, map_transform] at h1
  exact h1.symm

theorem vtransform_le_iff (μ : Measure (ι → ℝ)) [IsProbabilityMeasure μ] (x : ι → ℝ) :
    ∀ᵐ z ∂(μ.prod unif), ∀ i, (z.1 i ≤ x i ↔ vtransform μ z i ≤ cdf (μ.map fun x => x i) (x i)) := by
  refine ae_all_iff.2 fun i => ?_
  haveI := marginal_prob (μ := μ) i
  have := transform_le_iff (μ.map fun x => x i) (x i)
  rw [← map_coord μ i] at this
  exact ae_of_ae_map (measurable_coord i).aemeasurable this

/-- Q1131601, **Sklar's theorem** (existence): let `μ` be the law of a random vector `(X_i)`, with marginal
distribution functions `F_i`. Then there is a copula `C` such that the joint distribution function is
`P(X_i ≤ x_i for all i) = C((F_i(x_i))_i)`. -/
theorem sklar_exists (μ : Measure (ι → ℝ)) [IsProbabilityMeasure μ] :
    ∃ C, IsCopula C ∧ ∀ x : ι → ℝ, μ.real (Iic x) = C fun i => cdf (μ.map fun x => x i) (x i) := by
  refine ⟨fun u => ((μ.prod unif).map (vtransform μ)).real (Iic u),
    ⟨_, inferInstance, map_vtransform μ, fun u _ => rfl⟩, fun x => ?_⟩
  have h1 : μ.real (Iic x) = (μ.prod unif).real (Prod.fst ⁻¹' Iic x) := by
    rw [← map_measureReal_apply measurable_fst measurableSet_Iic, measurePreserving_fst.map_eq]
  show _ = ((μ.prod unif).map (vtransform μ)).real (Iic fun i => cdf (μ.map fun x => x i) (x i))
  rw [h1, map_measureReal_apply (measurable_vtransform μ) measurableSet_Iic]
  refine measureReal_congr ?_
  filter_upwards [vtransform_le_iff μ x] with z hz
  exact forall_congr' hz

/-- **Sklar's theorem** (uniqueness): two copulas which give the same joint distribution function with the
marginals `F_i` agree at all points `u` such that each `u_i` is in the closure of the range of `F_i`. -/
theorem sklar_unique (μ : Measure (ι → ℝ)) {C C' : (ι → ℝ) → ℝ} (hC : IsCopula C) (hC' : IsCopula C')
    (h : ∀ x : ι → ℝ, μ.real (Iic x) = C fun i => cdf (μ.map fun x => x i) (x i))
    (h' : ∀ x : ι → ℝ, μ.real (Iic x) = C' fun i => cdf (μ.map fun x => x i) (x i))
    {u : ι → ℝ} (hu : ∀ i, u i ∈ closure (range (cdf (μ.map fun x => x i)))) : C u = C' u := by
  set S : Set (ι → ℝ) := univ.pi fun i => range (cdf (μ.map fun x => x i)) with hS
  have h1 : EqOn C C' S := by
    intro w hw
    choose x hx using fun i => hw i (mem_univ i)
    have : w = fun i => cdf (μ.map fun x => x i) (x i) := funext fun i => (hx i).symm
    rw [this, ← h, ← h']
  have hsub : S ⊆ {u | ∀ i, u i ∈ Icc (0 : ℝ) 1} := by
    intro w hw i
    obtain ⟨y, hy⟩ := hw i (mem_univ i)
    exact hy ▸ ⟨cdf_nonneg _ _, cdf_le_one _ _⟩
  have hcl : IsClosed {u : ι → ℝ | ∀ i, u i ∈ Icc (0 : ℝ) 1} := by
    have : {u : ι → ℝ | ∀ i, u i ∈ Icc (0 : ℝ) 1} = univ.pi fun _ => Icc (0 : ℝ) 1 := by ext; simp only [Set.mem_pi, mem_univ, true_imp_iff, mem_ofPred_eq]
    rw [this]; exact isClosed_set_pi fun _ _ => isClosed_Icc
  have hT : closure S ⊆ {u | ∀ i, u i ∈ Icc (0 : ℝ) 1} := closure_minimal hsub hcl
  have h2 : EqOn C C' (closure S) :=
    h1.of_subset_closure ((copula_continuousOn hC).mono hT) ((copula_continuousOn hC').mono hT) subset_closure
      subset_rfl
  refine h2 ?_
  rw [hS, closure_pi_set]
  exact fun i _ => hu i

/-- **Sklar's theorem** (uniqueness for continuous marginals): if all marginal distribution functions are
continuous, then the copula is unique on the cube. -/
theorem sklar_unique_of_continuous (μ : Measure (ι → ℝ)) {C C' : (ι → ℝ) → ℝ}
    (hμ : ∀ i, Continuous (cdf (μ.map fun x => x i))) (hC : IsCopula C) (hC' : IsCopula C')
    (h : ∀ x : ι → ℝ, μ.real (Iic x) = C fun i => cdf (μ.map fun x => x i) (x i))
    (h' : ∀ x : ι → ℝ, μ.real (Iic x) = C' fun i => cdf (μ.map fun x => x i) (x i))
    {u : ι → ℝ} (hu : ∀ i, u i ∈ Icc (0 : ℝ) 1) : C u = C' u := by
  refine sklar_unique μ hC hC' h h' fun i => ?_
  have h1 : Ioo (0 : ℝ) 1 ⊆ range (cdf (μ.map fun x => x i)) := by
    intro y hy
    obtain ⟨a, ha⟩ := ((tendsto_cdf_atBot (μ.map fun x => x i)).eventually_lt_const hy.1).exists
    obtain ⟨b, hb⟩ := ((tendsto_cdf_atTop (μ.map fun x => x i)).eventually_const_lt hy.2).exists
    exact mem_range_of_exists_le_of_exists_ge (hμ i) ⟨a, ha.le⟩ ⟨b, hb.le⟩
  have h2 := closure_mono h1
  rw [closure_Ioo zero_ne_one] at h2
  exact h2 (hu i)

/-- **Sklar's theorem** (converse): if `C` is a copula and `ν_i` are probability measures on the line with
distribution functions `F_i`, then `C((F_i(x_i))_i)` is the joint distribution function of a random vector with
the marginals `ν_i`. -/
theorem sklar_converse {C : (ι → ℝ) → ℝ} (hC : IsCopula C) (ν : ι → Measure ℝ)
    [∀ i, IsProbabilityMeasure (ν i)] :
    ∃ μ : Measure (ι → ℝ), IsProbabilityMeasure μ ∧ (∀ i, μ.map (fun x => x i) = ν i) ∧
      ∀ x : ι → ℝ, μ.real (Iic x) = C fun i => cdf (ν i) (x i) := by
  classical
  obtain ⟨π, hπ, h1, h2⟩ := hC
  set Q : ι → ℝ → ℝ := fun i u => if u ∈ Ioo (0 : ℝ) 1 then quantile (ν i) u else 0 with hQ
  have hQ1 (i : ι) {u : ℝ} (hu : u ∈ Ioo (0 : ℝ) 1) (x : ℝ) : Q i u ≤ x ↔ u ≤ cdf (ν i) x := by
    simp only [hQ, if_pos hu]
    obtain ⟨b, hb⟩ := ((tendsto_cdf_atTop (ν i)).eventually_const_lt hu.2).exists
    exact ⟨fun h => (le_cdf_quantile hu.1 hb.le).trans (monotone_cdf _ h), fun h => quantile_le hu.1 h⟩
  have hQm (i : ι) : Measurable (Q i) := by
    refine measurable_of_Iic fun x => ?_
    have : Q i ⁻¹' Iic x = (Ioo 0 1 ∩ Iic (cdf (ν i) x)) ∪ ((Ioo 0 1)ᶜ ∩ {_u : ℝ | (0 : ℝ) ≤ x}) := by
      ext u
      by_cases hu : u ∈ Ioo (0 : ℝ) 1
      · have := hQ1 i hu x
        simp only [mem_preimage, mem_Iic, this, mem_union, mem_inter_iff, hu, true_and, mem_compl_iff,
          not_true_eq_false, false_and, or_false]
      · have h0 : Q i u = 0 := if_neg hu
        simp only [mem_preimage, mem_Iic, h0, mem_union, mem_inter_iff, hu, false_and, mem_compl_iff,
          not_false_eq_true, true_and, false_or, mem_ofPred_eq]
    rw [this]
    exact (measurableSet_Ioo.inter measurableSet_Iic).union (measurableSet_Ioo.compl.inter (.const _))
  set R : (ι → ℝ) → ι → ℝ := fun u i => Q i (u i) with hR
  have hRm : Measurable R := measurable_pi_iff.2 fun i => (hQm i).comp (measurable_pi_apply i)
  have hae : ∀ᵐ u ∂π, ∀ i, u i ∈ Ioo (0 : ℝ) 1 := by
    refine ae_all_iff.2 fun i => ae_of_ae_map (f := fun x : ι → ℝ => x i) (measurable_pi_apply i).aemeasurable ?_
    rw [h1 i, unif, ← restrict_Ioo_eq_restrict_Icc]
    exact ae_restrict_mem measurableSet_Ioo
  haveI hp : IsProbabilityMeasure (π.map R) := inferInstance
  refine ⟨π.map R, hp, fun i => ?_, fun x => ?_⟩
  · haveI := marginal_prob (μ := π.map R) i
    refine Measure.eq_of_cdf _ _ (StieltjesFunction.ext fun x => ?_)
    rw [cdf_eq_real, map_measureReal_apply (measurable_pi_apply i) measurableSet_Iic,
      map_measureReal_apply hRm ((measurable_pi_apply i) measurableSet_Iic)]
    calc π.real (R ⁻¹' ((fun x => x i) ⁻¹' Iic x)) = π.real ((fun u => u i) ⁻¹' Iic (cdf (ν i) x)) := by
          refine measureReal_congr ?_
          filter_upwards [hae] with u hu
          exact hQ1 i (hu i) x
      _ = cdf (ν i) x := by
          rw [← map_measureReal_apply (measurable_pi_apply i) measurableSet_Iic, h1 i,
            unif_Iic ⟨cdf_nonneg _ x, cdf_le_one _ x⟩]
  · rw [h2 _ fun i => ⟨cdf_nonneg _ _, cdf_le_one _ _⟩, map_measureReal_apply hRm measurableSet_Iic]
    refine measureReal_congr ?_
    filter_upwards [hae] with u hu
    exact forall_congr' fun i => hQ1 i (hu i) (x i)

end Thousand.Sklar
