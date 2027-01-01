import Mathlib
import Undergrad.AnalysisExtraLineIntegral

/-!
# Green's theorem beyond rectangles (entry 93)

Regions between two graphs (in `x` or in `y`), and images of a rectangle by a `C^2` map.
-/

open Filter Topology Set MeasureTheory
open intervalIntegral hiding integral_indicator
open scoped Interval

namespace Undergrad.Green

open Undergrad.LineIntegral

/-- The integral `∫_γ P dx + Q dy = ∫_a^b (P (γ t) x'(t) + Q (γ t) y'(t)) dt` along `γ = (x, y)` on `[a, b]`. For
`b < a` the path is run backwards. -/
noncomputable def pathIntegral (P Q : ℝ × ℝ → ℝ) (γ : ℝ → ℝ × ℝ) (a b : ℝ) : ℝ :=
  ∫ t in a..b, form P Q (γ t) (deriv γ t)

/-- The function `∂Q/∂x - ∂P/∂y`. -/
noncomputable def curl (P Q : ℝ × ℝ → ℝ) (z : ℝ × ℝ) : ℝ := fderiv ℝ Q z (1, 0) - fderiv ℝ P z (0, 1)

/-- For a path on `[0, 1]`, this is the curve integral of Mathlib. -/
theorem pathIntegral_eq_curveIntegral (P Q : ℝ × ℝ → ℝ) {a b : ℝ × ℝ} (γ : Path a b) :
    pathIntegral P Q γ.extend 0 1 = ∫ᶜ z in γ, form P Q z :=
  (curveIntegral_eq_intervalIntegral_deriv _ _).symm

theorem form_apply (P Q : ℝ × ℝ → ℝ) (z v : ℝ × ℝ) : form P Q z v = P z * v.1 + Q z * v.2 := by
  simp [form]

theorem pathIntegral_symm (P Q : ℝ × ℝ → ℝ) (γ : ℝ → ℝ × ℝ) (a b : ℝ) :
    pathIntegral P Q γ b a = -pathIntegral P Q γ a b := integral_symm _ _

theorem pathIntegral_vertical (P Q : ℝ × ℝ → ℝ) (x c d : ℝ) :
    pathIntegral P Q (fun y ↦ (x, y)) c d = ∫ y in c..d, Q (x, y) := by
  have h : ∀ y, deriv (fun y : ℝ ↦ (x, y)) y = (0, 1) := fun y ↦
    ((hasDerivAt_const y x).prodMk (hasDerivAt_id y)).deriv
  simp [pathIntegral, form_apply, h]

theorem pathIntegral_horizontal (P Q : ℝ × ℝ → ℝ) (y c d : ℝ) :
    pathIntegral P Q (fun x ↦ (x, y)) c d = ∫ x in c..d, P (x, y) := by
  have h : ∀ x, deriv (fun x : ℝ ↦ (x, y)) x = (1, 0) := fun x ↦
    ((hasDerivAt_id x).prodMk (hasDerivAt_const x y)).deriv
  simp [pathIntegral, form_apply, h]

section Graphs

variable {a b : ℝ} {g₁ g₂ : ℝ → ℝ} {P Q : ℝ × ℝ → ℝ} {U : Set (ℝ × ℝ)}

/-- The region `a ≤ x ≤ b`, `g₁ x ≤ y ≤ g₂ x`. -/
def region (a b : ℝ) (g₁ g₂ : ℝ → ℝ) : Set (ℝ × ℝ) := {z | z.1 ∈ Icc a b ∧ z.2 ∈ Icc (g₁ z.1) (g₂ z.1)}

theorem continuousOn_param {F : ℝ × ℝ → ℝ} (hF : ContinuousOn F (Icc a b ×ˢ Icc 0 1)) :
    ContinuousOn (fun x ↦ ∫ v in (0 : ℝ)..1, F (x, v)) (Icc a b) := by
  obtain ⟨C, hC⟩ := (isCompact_Icc.prod isCompact_Icc).exists_bound_of_continuousOn hF
  intro x hx
  refine intervalIntegral.continuousWithinAt_of_dominated_interval (bound := fun _ ↦ C) ?_ ?_
    intervalIntegrable_const ?_
  · filter_upwards [self_mem_nhdsWithin] with y hy
    refine ContinuousOn.aestronglyMeasurable ?_ measurableSet_uIoc
    refine hF.comp (by fun_prop) fun v hv ↦ ⟨hy, ?_⟩
    rw [uIoc_of_le zero_le_one] at hv; exact Ioc_subset_Icc_self hv
  · filter_upwards [self_mem_nhdsWithin] with y hy
    refine ae_of_all _ fun v hv ↦ hC (y, v) ⟨hy, ?_⟩
    rw [uIoc_of_le zero_le_one] at hv; exact Ioc_subset_Icc_self hv
  · refine ae_of_all _ fun v hv ↦ ?_
    rw [uIoc_of_le zero_le_one] at hv
    exact (hF (x, v) ⟨hx, Ioc_subset_Icc_self hv⟩).comp (f := fun y ↦ (y, v)) (by fun_prop)
      fun y hy ↦ ⟨hy, Ioc_subset_Icc_self hv⟩

/-- The parametrization `(x, v) ↦ (x, g₁ x + v (g₂ x - g₁ x))` of the region by a rectangle. -/
def chart (g₁ g₂ : ℝ → ℝ) (p : ℝ × ℝ) : ℝ × ℝ := (p.1, g₁ p.1 + p.2 * (g₂ p.1 - g₁ p.1))

theorem chart_mapsTo (hle : ∀ x ∈ Icc a b, g₁ x ≤ g₂ x) :
    MapsTo (chart g₁ g₂) (Icc a b ×ˢ Icc 0 1) (region a b g₁ g₂) := fun p hp ↦ by
  have h := sub_nonneg.2 (hle _ hp.1)
  exact ⟨hp.1, by simp only [chart]; nlinarith [hp.2.1], by simp only [chart]; nlinarith [hp.2.2]⟩

theorem chart_continuousOn (h₁ : ContinuousOn g₁ (Icc a b)) (h₂ : ContinuousOn g₂ (Icc a b)) :
    ContinuousOn (chart g₁ g₂) (Icc a b ×ˢ Icc 0 1) := by
  have e1 := h₁.comp (continuousOn_fst (s := Icc a b ×ˢ Icc (0 : ℝ) 1)) fun p hp ↦ hp.1
  have e2 := h₂.comp (continuousOn_fst (s := Icc a b ×ˢ Icc (0 : ℝ) 1)) fun p hp ↦ hp.1
  exact continuousOn_fst.prodMk (e1.add (continuousOn_snd.mul (e2.sub e1)))

theorem isCompact_region (h₁ : ContinuousOn g₁ (Icc a b)) (h₂ : ContinuousOn g₂ (Icc a b))
    (hle : ∀ x ∈ Icc a b, g₁ x ≤ g₂ x) : IsCompact (region a b g₁ g₂) := by
  have : region a b g₁ g₂ = chart g₁ g₂ '' (Icc a b ×ˢ Icc 0 1) := by
    refine Subset.antisymm (fun z hz ↦ ?_) (chart_mapsTo hle).image_subset
    rcases (hle _ hz.1).eq_or_lt with h | h
    · refine ⟨(z.1, 0), ⟨hz.1, by simp⟩, Prod.ext rfl ?_⟩
      have := hz.2.1; have := hz.2.2
      simp only [chart]; linarith
    · have h' := sub_pos.2 h
      refine ⟨(z.1, (z.2 - g₁ z.1) / (g₂ z.1 - g₁ z.1)), ⟨hz.1, div_nonneg (sub_nonneg.2 hz.2.1) h'.le,
        (div_le_one h').2 (by linarith [hz.2.2])⟩, Prod.ext rfl ?_⟩
      simp only [chart]
      rw [div_mul_cancel₀ _ h'.ne']; ring
  rw [this]
  exact (isCompact_Icc.prod isCompact_Icc).image_of_continuousOn (chart_continuousOn h₁ h₂)

/-- Fubini on the region between two graphs. -/
theorem integral_region (hab : a ≤ b) (h₁ : ContinuousOn g₁ (Icc a b)) (h₂ : ContinuousOn g₂ (Icc a b))
    (hle : ∀ x ∈ Icc a b, g₁ x ≤ g₂ x) {F : ℝ × ℝ → ℝ} (hF : ContinuousOn F (region a b g₁ g₂)) :
    ∫ z in region a b g₁ g₂, F z = ∫ x in a..b, ∫ y in (g₁ x)..(g₂ x), F (x, y) := by
  have hK := isCompact_region h₁ h₂ hle
  have hm := hK.measurableSet
  rw [← integral_indicator hm, Measure.volume_eq_prod, integral_prod _ (by
    rw [← Measure.volume_eq_prod]; exact (hF.integrableOn_compact hK).integrable_indicator hm),
    integral_of_le hab, ← integral_Icc_eq_integral_Ioc, ← integral_indicator measurableSet_Icc]
  refine integral_congr_ae (ae_of_all _ fun x ↦ ?_)
  by_cases hx : x ∈ Icc a b
  · simp only [indicator_of_mem hx]
    rw [integral_of_le (hle x hx), ← integral_Icc_eq_integral_Ioc, ← integral_indicator measurableSet_Icc]
    refine integral_congr_ae (ae_of_all _ fun y ↦ ?_)
    by_cases hy : y ∈ Icc (g₁ x) (g₂ x)
    · simp only [indicator_of_mem hy]
      exact indicator_of_mem (show (x, y) ∈ region a b g₁ g₂ from ⟨hx, hy⟩) _
    · simp only [indicator_of_notMem hy]
      exact indicator_of_notMem (fun h : (x, y) ∈ region a b g₁ g₂ ↦ hy h.2) _
  · simp only [indicator_of_notMem hx]
    have : ∀ y, (region a b g₁ g₂).indicator F (x, y) = 0 := fun y ↦
      indicator_of_notMem (fun h : (x, y) ∈ region a b g₁ g₂ ↦ hx h.1) _
    simp [this]

/-- Entry 93. **Green's theorem for the region between two graphs** `D = {a ≤ x ≤ b, g₁ x ≤ y ≤ g₂ x}`, with
`g₁ ≤ g₂` of class `C^1` on `[a, b]` and `P`, `Q` of class `C^1` on an open set containing `D`. The boundary is run
counterclockwise: the lower graph from left to right, the right side upwards, the upper graph from right to
left, the left side downwards. -/
theorem green_between_graphs (hab : a < b) (h₁ : ContDiffOn ℝ 1 g₁ (Icc a b))
    (h₂ : ContDiffOn ℝ 1 g₂ (Icc a b)) (hle : ∀ x ∈ Icc a b, g₁ x ≤ g₂ x) (hU : IsOpen U)
    (hDU : region a b g₁ g₂ ⊆ U) (hP : ContDiffOn ℝ 1 P U) (hQ : ContDiffOn ℝ 1 Q U) :
    pathIntegral P Q (fun x ↦ (x, g₁ x)) a b + pathIntegral P Q (fun y ↦ (b, y)) (g₁ b) (g₂ b) +
      pathIntegral P Q (fun x ↦ (x, g₂ x)) b a + pathIntegral P Q (fun y ↦ (a, y)) (g₂ a) (g₁ a) =
      ∫ z in region a b g₁ g₂, curl P Q z := by
  have hu := uniqueDiffOn_Icc hab
  set d₁ := derivWithin g₁ (Icc a b)
  set d₂ := derivWithin g₂ (Icc a b)
  have hd₁ : ContinuousOn d₁ (Icc a b) := h₁.continuousOn_derivWithin hu le_rfl
  have hd₂ : ContinuousOn d₂ (Icc a b) := h₂.continuousOn_derivWithin hu le_rfl
  have hD₁ : ∀ x ∈ Ioo a b, HasDerivAt g₁ (d₁ x) x := fun x hx ↦
    (h₁.differentiableOn one_ne_zero x (Ioo_subset_Icc_self hx)).hasDerivWithinAt.hasDerivAt
      (Icc_mem_nhds hx.1 hx.2)
  have hD₂ : ∀ x ∈ Ioo a b, HasDerivAt g₂ (d₂ x) x := fun x hx ↦
    (h₂.differentiableOn one_ne_zero x (Ioo_subset_Icc_self hx)).hasDerivWithinAt.hasDerivAt
      (Icc_mem_nhds hx.1 hx.2)
  have hPd : ∀ z ∈ U, HasFDerivAt P (fderiv ℝ P z) z := fun z hz ↦
    ((hP.differentiableOn one_ne_zero).differentiableAt (hU.mem_nhds hz)).hasFDerivAt
  have hQd : ∀ z ∈ U, HasFDerivAt Q (fderiv ℝ Q z) z := fun z hz ↦
    ((hQ.differentiableOn one_ne_zero).differentiableAt (hU.mem_nhds hz)).hasFDerivAt
  have hPc : ∀ v, ContinuousOn (fun z ↦ fderiv ℝ P z v) U := fun v ↦
    (hP.continuousOn_fderiv_of_isOpen hU le_rfl).clm_apply continuousOn_const
  have hQc : ∀ v, ContinuousOn (fun z ↦ fderiv ℝ Q z v) U := fun v ↦
    (hQ.continuousOn_fderiv_of_isOpen hU le_rfl).clm_apply continuousOn_const
  have hsub : ∀ x ∈ Icc a b, ∀ y ∈ Icc (g₁ x) (g₂ x), (x, y) ∈ U := fun x hx y hy ↦ hDU ⟨hx, hy⟩
  have hyc : ∀ {F : ℝ × ℝ → ℝ}, ContinuousOn F U → ∀ x ∈ Icc a b,
      IntervalIntegrable (fun y ↦ F (x, y)) volume (g₁ x) (g₂ x) := fun {F} hF x hx ↦ by
    refine ContinuousOn.intervalIntegrable ?_
    rw [uIcc_of_le (hle x hx)]
    exact hF.comp (by fun_prop) fun y hy ↦ hsub x hx y hy
  have hxc : ∀ {F : ℝ × ℝ → ℝ} {g : ℝ → ℝ}, ContinuousOn F U → ContinuousOn g (Icc a b) →
      (∀ x ∈ Icc a b, g x ∈ Icc (g₁ x) (g₂ x)) → ContinuousOn (fun x ↦ F (x, g x)) (Icc a b) :=
    fun {F g} hF hg hm ↦ hF.comp (continuousOn_id.prodMk hg) fun x hx ↦ hsub x hx _ (hm x hx)
  have hm₁ : ∀ x ∈ Icc a b, g₁ x ∈ Icc (g₁ x) (g₂ x) := fun x hx ↦ ⟨le_rfl, hle x hx⟩
  have hm₂ : ∀ x ∈ Icc a b, g₂ x ∈ Icc (g₁ x) (g₂ x) := fun x hx ↦ ⟨hle x hx, le_rfl⟩
  have hii : ∀ {f : ℝ → ℝ}, ContinuousOn f (Icc a b) → IntervalIntegrable f volume a b := fun {f} hf ↦
    ContinuousOn.intervalIntegrable (by rwa [uIcc_of_le hab.le])
  -- the integral of `Q` in `y`, written with fixed bounds
  set K : ℝ × ℝ → ℝ := fun p ↦ (g₂ p.1 - g₁ p.1) * Q (chart g₁ g₂ p) with hK
  set K' : ℝ × ℝ → ℝ := fun p ↦ (d₂ p.1 - d₁ p.1) * Q (chart g₁ g₂ p) + (g₂ p.1 - g₁ p.1) *
    (fderiv ℝ Q (chart g₁ g₂ p) (1, 0) + (d₁ p.1 + p.2 * (d₂ p.1 - d₁ p.1)) *
      fderiv ℝ Q (chart g₁ g₂ p) (0, 1)) with hK'
  have hchU : ∀ p ∈ Icc a b ×ˢ Icc (0 : ℝ) 1, chart g₁ g₂ p ∈ U := fun p hp ↦ hDU (chart_mapsTo hle hp)
  have hchc := chart_continuousOn h₁.continuousOn h₂.continuousOn
  have hfc : ∀ {f : ℝ → ℝ}, ContinuousOn f (Icc a b) →
      ContinuousOn (fun p : ℝ × ℝ ↦ f p.1) (Icc a b ×ˢ Icc (0 : ℝ) 1) := fun {f} hf ↦
    hf.comp continuousOn_fst fun p hp ↦ hp.1
  have hKc : ContinuousOn K (Icc a b ×ˢ Icc (0 : ℝ) 1) :=
    ((hfc h₂.continuousOn).sub (hfc h₁.continuousOn)).mul (hQ.continuousOn.comp hchc hchU)
  have hKc' : ContinuousOn K' (Icc a b ×ˢ Icc (0 : ℝ) 1) :=
    (((hfc hd₂).sub (hfc hd₁)).mul (hQ.continuousOn.comp hchc hchU)).add
      (((hfc h₂.continuousOn).sub (hfc h₁.continuousOn)).mul (((hQc _).comp hchc hchU).add
        (((hfc hd₁).add (continuousOn_snd.mul ((hfc hd₂).sub (hfc hd₁)))).mul
          ((hQc _).comp hchc hchU))))
  have hKG : ∀ x, ∫ v in (0 : ℝ)..1, K (x, v) = ∫ y in (g₁ x)..(g₂ x), Q (x, y) := fun x ↦ by
    have h := intervalIntegral.mul_integral_comp_mul_add (f := fun y ↦ Q (x, y)) (a := 0) (b := 1)
      (g₂ x - g₁ x) (g₁ x)
    simp only [hK, chart]
    rw [intervalIntegral.integral_const_mul]
    simp only [mul_zero, zero_add, mul_one, sub_add_cancel] at h
    rw [← h]
    congr 1
    refine intervalIntegral.integral_congr fun v _ ↦ ?_
    congr 2; ring
  have hderiv : ∀ x ∈ Ioo a b, HasDerivAt (fun x ↦ ∫ v in (0 : ℝ)..1, K (x, v))
      (∫ v in (0 : ℝ)..1, K' (x, v)) x := by
    intro x hx
    obtain ⟨C, hC⟩ := (isCompact_Icc.prod isCompact_Icc).exists_bound_of_continuousOn hKc'
    have hs : ∀ {F : ℝ × ℝ → ℝ}, ContinuousOn F (Icc a b ×ˢ Icc (0 : ℝ) 1) → ∀ y ∈ Icc a b,
        ContinuousOn (fun v ↦ F (y, v)) (Icc 0 1) := fun {F} hF y hy ↦
      hF.comp (by fun_prop) fun v hv ↦ ⟨hy, hv⟩
    have h01 : Ι (0 : ℝ) 1 ⊆ Icc 0 1 := by rw [uIoc_of_le zero_le_one]; exact Ioc_subset_Icc_self
    refine (intervalIntegral.hasDerivAt_integral_of_dominated_loc_of_deriv_le
      (F := fun x v ↦ K (x, v)) (F' := fun x v ↦ K' (x, v)) (bound := fun _ ↦ C)
      (isOpen_Ioo.mem_nhds hx) ?_ ?_ ?_ ?_ intervalIntegrable_const ?_).2
    · filter_upwards [isOpen_Ioo.mem_nhds hx] with y hy
      exact ((hs hKc y (Ioo_subset_Icc_self hy)).mono h01).aestronglyMeasurable measurableSet_uIoc
    · refine ContinuousOn.intervalIntegrable ?_
      rw [uIcc_of_le zero_le_one]; exact hs hKc x (Ioo_subset_Icc_self hx)
    · exact ((hs hKc' x (Ioo_subset_Icc_self hx)).mono h01).aestronglyMeasurable measurableSet_uIoc
    · exact ae_of_all _ fun v hv y hy ↦ hC (y, v) ⟨Ioo_subset_Icc_self hy, h01 hv⟩
    · refine ae_of_all _ fun v hv y hy ↦ ?_
      have e1 := (hD₂ y hy).sub (hD₁ y hy)
      have e2 : HasDerivAt (fun y ↦ chart g₁ g₂ (y, v)) (1, d₁ y + v * (d₂ y - d₁ y)) y :=
        (hasDerivAt_id y).prodMk ((hD₁ y hy).add (e1.const_mul v))
      have e3 := (hQd _ (hchU (y, v) ⟨Ioo_subset_Icc_self hy, h01 hv⟩)).comp_hasDerivAt y e2
      have e4 : ((1 : ℝ), d₁ y + v * (d₂ y - d₁ y)) = ((1 : ℝ), (0 : ℝ)) +
          (d₁ y + v * (d₂ y - d₁ y)) • ((0 : ℝ), (1 : ℝ)) := by ext <;> simp
      refine (e1.mul e3).congr_deriv ?_
      rw [e4, map_add, map_smul]
      rfl
  -- `∂/∂y` is integrated in `y`
  have key : ∀ x ∈ Icc a b, ∫ y in (g₁ x)..(g₂ x), curl P Q (x, y) = (∫ v in (0 : ℝ)..1, K' (x, v)) -
      (Q (x, g₂ x) * d₂ x - Q (x, g₁ x) * d₁ x) - (P (x, g₂ x) - P (x, g₁ x)) := by
    intro x hx
    have e0 : ∀ y, HasDerivAt (fun y : ℝ ↦ (x, y)) (0, 1) y := fun y ↦
      (hasDerivAt_const y x).prodMk (hasDerivAt_id y)
    have hp : ∫ y in (g₁ x)..(g₂ x), fderiv ℝ P (x, y) (0, 1) = P (x, g₂ x) - P (x, g₁ x) := by
      refine integral_eq_sub_of_hasDerivAt (f := fun y ↦ P (x, y)) (fun y hy ↦ ?_) (hyc (hPc _) x hx)
      rw [uIcc_of_le (hle x hx)] at hy
      exact (hPd _ (hsub x hx y hy)).comp_hasDerivAt y (e0 y)
    have hq1 : ∫ v in (0 : ℝ)..1, (g₂ x - g₁ x) * fderiv ℝ Q (chart g₁ g₂ (x, v)) (1, 0) =
        ∫ y in (g₁ x)..(g₂ x), fderiv ℝ Q (x, y) (1, 0) := by
      have h := intervalIntegral.mul_integral_comp_mul_add (f := fun y ↦ fderiv ℝ Q (x, y) (1, 0))
        (a := 0) (b := 1) (g₂ x - g₁ x) (g₁ x)
      simp only [mul_zero, zero_add, mul_one, sub_add_cancel] at h
      rw [intervalIntegral.integral_const_mul, ← h]
      congr 1
      refine intervalIntegral.integral_congr fun v _ ↦ ?_
      simp only [chart]
      congr 3; ring
    have hv : ∀ {F : ℝ × ℝ → ℝ}, ContinuousOn F (Icc a b ×ˢ Icc (0 : ℝ) 1) →
        IntervalIntegrable (fun v ↦ F (x, v)) volume 0 1 := fun {F} hF ↦ by
      refine ContinuousOn.intervalIntegrable ?_
      rw [uIcc_of_le zero_le_one]
      exact hF.comp (by fun_prop) fun v hv ↦ ⟨hx, hv⟩
    have hc1 : ContinuousOn (fun p ↦ (g₂ p.1 - g₁ p.1) * fderiv ℝ Q (chart g₁ g₂ p) (1, 0))
        (Icc a b ×ˢ Icc (0 : ℝ) 1) :=
      ((hfc h₂.continuousOn).sub (hfc h₁.continuousOn)).mul ((hQc _).comp hchc hchU)
    have hq2 : ∫ v in (0 : ℝ)..1, (K' (x, v) -
        (g₂ x - g₁ x) * fderiv ℝ Q (chart g₁ g₂ (x, v)) (1, 0)) =
        Q (x, g₂ x) * d₂ x - Q (x, g₁ x) * d₁ x := by
      have h := integral_eq_sub_of_hasDerivAt (a := 0) (b := 1)
        (f := fun v ↦ Q (chart g₁ g₂ (x, v)) * (d₁ x + v * (d₂ x - d₁ x)))
        (f' := fun v ↦ K' (x, v) - (g₂ x - g₁ x) * fderiv ℝ Q (chart g₁ g₂ (x, v)) (1, 0))
        (fun v hv ↦ ?_) ((hv hKc').sub (hv hc1))
      · rw [h]; simp [chart]
      · rw [uIcc_of_le zero_le_one] at hv
        have e1 : HasDerivAt (fun v ↦ chart g₁ g₂ (x, v)) ((g₂ x - g₁ x) • ((0 : ℝ), (1 : ℝ))) v := by
          refine ((hasDerivAt_const v x).prodMk
            (((hasDerivAt_id v).mul_const (g₂ x - g₁ x)).const_add (g₁ x))).congr_deriv ?_
          ext <;> simp
        have e2 := (hQd _ (hchU (x, v) ⟨hx, hv⟩)).comp_hasDerivAt v e1
        have e3 := ((hasDerivAt_id v).mul_const (d₂ x - d₁ x)).const_add (d₁ x)
        refine (e2.mul e3).congr_deriv ?_
        rw [map_smul]
        simp only [hK', smul_eq_mul, id, Function.comp]
        ring
    rw [intervalIntegral.integral_sub (hv hKc') (hv hc1), hq1] at hq2
    simp only [curl]
    rw [intervalIntegral.integral_sub (hyc (hQc _) x hx) (hyc (hPc _) x hx), hp]
    linarith
  have hG : ∫ x in a..b, ∫ v in (0 : ℝ)..1, K' (x, v) =
      (∫ y in (g₁ b)..(g₂ b), Q (b, y)) - ∫ y in (g₁ a)..(g₂ a), Q (a, y) := by
    rw [← hKG, ← hKG]
    exact integral_eq_sub_of_hasDerivAt_of_le hab.le (continuousOn_param hKc) hderiv
      (hii (continuousOn_param hKc'))
  have hpath : ∀ {g d : ℝ → ℝ}, (∀ x ∈ Ioo a b, HasDerivAt g (d x) x) →
      pathIntegral P Q (fun x ↦ (x, g x)) a b = ∫ x in a..b, (P (x, g x) + Q (x, g x) * d x) := by
    intro g d hd
    rw [pathIntegral, integral_of_le hab.le, integral_of_le hab.le, integral_Ioc_eq_integral_Ioo,
      integral_Ioc_eq_integral_Ioo]
    refine setIntegral_congr_fun measurableSet_Ioo fun x hx ↦ ?_
    have e := ((hasDerivAt_id x).prodMk (hd x hx)).deriv
    simp only [id] at e
    rw [form_apply, e]; simp
  have hcurl : ContinuousOn (curl P Q) (region a b g₁ g₂) := ((hQc _).sub (hPc _)).mono hDU
  rw [integral_region hab.le h₁.continuousOn h₂.continuousOn hle hcurl,
    intervalIntegral.integral_congr (fun x hx ↦ key x (by rwa [uIcc_of_le hab.le] at hx)),
    pathIntegral_symm _ _ _ a b, pathIntegral_vertical, pathIntegral_vertical, hpath hD₁, hpath hD₂]
  have i1 := hii (continuousOn_param hKc')
  have j1 := hii (hxc hP.continuousOn h₁.continuousOn hm₁)
  have j2 := hii (hxc hP.continuousOn h₂.continuousOn hm₂)
  have k1 : IntervalIntegrable (fun x ↦ Q (x, g₁ x) * d₁ x) volume a b := hii ((hxc hQ.continuousOn h₁.continuousOn hm₁).mul hd₁)
  have k2 : IntervalIntegrable (fun x ↦ Q (x, g₂ x) * d₂ x) volume a b := hii ((hxc hQ.continuousOn h₂.continuousOn hm₂).mul hd₂)
  rw [intervalIntegral.integral_sub (i1.sub (k2.sub k1)) (j2.sub j1),
    intervalIntegral.integral_sub i1 (k2.sub k1), intervalIntegral.integral_sub k2 k1,
    intervalIntegral.integral_sub j2 j1, intervalIntegral.integral_add j1 k1,
    intervalIntegral.integral_add j2 k2, hG, integral_symm (g₁ a) (g₂ a)]
  ring

/-- The region `c ≤ y ≤ d`, `h₁ y ≤ x ≤ h₂ y`. -/
def region' (c d : ℝ) (h₁ h₂ : ℝ → ℝ) : Set (ℝ × ℝ) := {z | z.2 ∈ Icc c d ∧ z.1 ∈ Icc (h₁ z.2) (h₂ z.2)}

/-- Entry 93. **Green's theorem for the region** `{c ≤ y ≤ d, h₁ y ≤ x ≤ h₂ y}`, with `h₁ ≤ h₂` of class `C^1` on
`[c, d]`. The boundary is run counterclockwise: the right graph upwards, the upper side from right to left, the
left graph downwards, the lower side from left to right. -/
theorem green_between_graphs' {c d : ℝ} {h₁ h₂ : ℝ → ℝ} (hcd : c < d) (hh₁ : ContDiffOn ℝ 1 h₁ (Icc c d))
    (hh₂ : ContDiffOn ℝ 1 h₂ (Icc c d)) (hle : ∀ y ∈ Icc c d, h₁ y ≤ h₂ y) (hU : IsOpen U)
    (hDU : region' c d h₁ h₂ ⊆ U) (hP : ContDiffOn ℝ 1 P U) (hQ : ContDiffOn ℝ 1 Q U) :
    pathIntegral P Q (fun y ↦ (h₂ y, y)) c d + pathIntegral P Q (fun x ↦ (x, d)) (h₂ d) (h₁ d) +
      pathIntegral P Q (fun y ↦ (h₁ y, y)) d c + pathIntegral P Q (fun x ↦ (x, c)) (h₁ c) (h₂ c) =
      ∫ z in region' c d h₁ h₂, curl P Q z := by
  have hsw : ContDiff ℝ 1 (Prod.swap : ℝ × ℝ → ℝ × ℝ) := contDiff_snd.prodMk contDiff_fst
  have hV : IsOpen (Prod.swap ⁻¹' U : Set (ℝ × ℝ)) := hU.preimage continuous_swap
  have h := green_between_graphs (P := fun z ↦ Q z.swap) (Q := fun z ↦ P z.swap) hcd hh₁ hh₂ hle hV
    (fun z hz ↦ hDU hz) (hQ.comp hsw.contDiffOn fun _ hz ↦ hz) (hP.comp hsw.contDiffOn fun _ hz ↦ hz)
  have e : ∀ g : ℝ → ℝ, DifferentiableOn ℝ g (Icc c d) →
      pathIntegral (fun z ↦ Q z.swap) (fun z ↦ P z.swap) (fun x ↦ (x, g x)) c d =
        pathIntegral P Q (fun y ↦ (g y, y)) c d := fun g hg ↦ by
    rw [pathIntegral, pathIntegral, integral_of_le hcd.le, integral_of_le hcd.le,
      integral_Ioc_eq_integral_Ioo, integral_Ioc_eq_integral_Ioo]
    refine setIntegral_congr_fun measurableSet_Ioo fun x hx ↦ ?_
    have hd := (hg.differentiableAt (Icc_mem_nhds hx.1 hx.2)).hasDerivAt
    have e1 := ((hasDerivAt_id x).prodMk hd).deriv
    have e2 := (hd.prodMk (hasDerivAt_id x)).deriv
    simp only [id] at e1 e2
    simp only [form_apply, e1, e2, Prod.swap_prod_mk]
    ring
  have hcurl : ∀ z ∈ region c d h₁ h₂, curl (fun z ↦ Q z.swap) (fun z ↦ P z.swap) z =
      -curl P Q z.swap := fun z hz ↦ by
    have hz' : z.swap ∈ U := hDU hz
    have k1 := ((hP.differentiableOn one_ne_zero).differentiableAt (hU.mem_nhds hz')).hasFDerivAt
    have k2 := ((hQ.differentiableOn one_ne_zero).differentiableAt (hU.mem_nhds hz')).hasFDerivAt
    have k3 : HasFDerivAt (Prod.swap : ℝ × ℝ → ℝ × ℝ) ((ContinuousLinearMap.snd ℝ ℝ ℝ).prod
      (ContinuousLinearMap.fst ℝ ℝ ℝ)) z := hasFDerivAt_snd.prodMk hasFDerivAt_fst
    have l1 := (k1.comp z k3).fderiv
    have l2 := (k2.comp z k3).fderiv
    change fderiv ℝ (P ∘ Prod.swap) z (1, 0) - fderiv ℝ (Q ∘ Prod.swap) z (0, 1) = _
    rw [l1, l2]
    simp [curl]
  have hset : ∫ z in region' c d h₁ h₂, curl P Q z = ∫ z in region c d h₁ h₂, curl P Q z.swap := by
    have hmp : MeasurePreserving (MeasurableEquiv.prodComm : ℝ × ℝ ≃ᵐ ℝ × ℝ) volume volume :=
      Measure.measurePreserving_swap
    exact (hmp.setIntegral_preimage_emb (MeasurableEquiv.measurableEmbedding _) (curl P Q)
      (region' c d h₁ h₂)).symm
  have hm := (isCompact_region hh₁.continuousOn hh₂.continuousOn hle).measurableSet
  rw [setIntegral_congr_fun hm hcurl, MeasureTheory.integral_neg, ← hset, pathIntegral_symm _ _ _ c d,
    e _ (hh₁.differentiableOn one_ne_zero), e _ (hh₂.differentiableOn one_ne_zero), pathIntegral_vertical,
    pathIntegral_vertical] at h
  rw [pathIntegral_symm _ _ _ c d, pathIntegral_horizontal, pathIntegral_horizontal,
    integral_symm (h₁ d) (h₂ d)]
  simp only [Prod.swap_prod_mk] at h
  rw [integral_symm (h₁ c) (h₂ c)] at h
  linarith

end Graphs

section Image

variable {P Q : ℝ × ℝ → ℝ} {U V : Set (ℝ × ℝ)} {Φ : ℝ × ℝ → ℝ × ℝ} {x₁ x₂ y₁ y₂ : ℝ}

/-- The jacobian determinant of `Φ` at `z`. -/
noncomputable def jacobian (Φ : ℝ × ℝ → ℝ × ℝ) (z : ℝ × ℝ) : ℝ :=
  (fderiv ℝ Φ z (1, 0)).1 * (fderiv ℝ Φ z (0, 1)).2 - (fderiv ℝ Φ z (0, 1)).1 * (fderiv ℝ Φ z (1, 0)).2

theorem jacobian_eq_det (Φ : ℝ × ℝ → ℝ × ℝ) (z : ℝ × ℝ) : (fderiv ℝ Φ z).det = jacobian Φ z := by
  rw [ContinuousLinearMap.det, ← LinearMap.det_toMatrix (Module.Basis.finTwoProd ℝ), Matrix.det_fin_two]
  simp [LinearMap.toMatrix_apply, jacobian]

/-- The integral of `P dx + Q dy` along the image by `Φ` of the boundary of `[x₁, x₂] × [y₁, y₂]`, run
counterclockwise in the rectangle. -/
noncomputable def boundaryIntegral (P Q : ℝ × ℝ → ℝ) (Φ : ℝ × ℝ → ℝ × ℝ) (x₁ x₂ y₁ y₂ : ℝ) : ℝ :=
  pathIntegral P Q (fun x ↦ Φ (x, y₁)) x₁ x₂ + pathIntegral P Q (fun y ↦ Φ (x₂, y)) y₁ y₂ +
    pathIntegral P Q (fun x ↦ Φ (x, y₂)) x₂ x₁ + pathIntegral P Q (fun y ↦ Φ (x₁, y)) y₂ y₁

/-- Entry 93. **Green's theorem, parametrized form**: for a `C^2` map `Φ` near the rectangle `R`, the integral of
`P dx + Q dy` along `Φ(∂R)` is the integral over `R` of `(∂Q/∂x - ∂P/∂y) ∘ Φ` times the jacobian of `Φ`. -/
theorem green_comp (hx : x₁ ≤ x₂) (hy : y₁ ≤ y₂) (hV : IsOpen V) (hRV : Icc x₁ x₂ ×ˢ Icc y₁ y₂ ⊆ V)
    (hΦ : ContDiffOn ℝ 2 Φ V) (hU : IsOpen U) (hVU : MapsTo Φ V U) (hP : ContDiffOn ℝ 1 P U)
    (hQ : ContDiffOn ℝ 1 Q U) : boundaryIntegral P Q Φ x₁ x₂ y₁ y₂ =
      ∫ z in Icc x₁ x₂ ×ˢ Icc y₁ y₂, curl P Q (Φ z) * jacobian Φ z := by
  have hΦd : ∀ z ∈ V, HasFDerivAt Φ (fderiv ℝ Φ z) z := fun z hz ↦
    ((hΦ.differentiableOn two_ne_zero).differentiableAt (hV.mem_nhds hz)).hasFDerivAt
  have hΦ1 : ContDiffOn ℝ 1 (fderiv ℝ Φ) V := hΦ.fderiv_of_isOpen hV (by norm_num)
  have hP1 : ContDiffOn ℝ 1 (fun z ↦ P (Φ z)) V := hP.comp (hΦ.of_le one_le_two) hVU
  have hQ1 : ContDiffOn ℝ 1 (fun z ↦ Q (Φ z)) V := hQ.comp (hΦ.of_le one_le_two) hVU
  let w : ℝ × ℝ → ℝ × ℝ → ℝ := fun e z ↦
    P (Φ z) * (fderiv ℝ Φ z e).1 + Q (Φ z) * (fderiv ℝ Φ z e).2
  have hA : ∀ e, ContDiffOn ℝ 1 (fun z ↦ fderiv ℝ Φ z e) V := fun e ↦ hΦ1.clm_apply contDiffOn_const
  have hw : ∀ e, ContDiffOn ℝ 1 (w e) V := fun e ↦
    (hP1.mul (contDiff_fst.comp_contDiffOn (hA e))).add (hQ1.mul (contDiff_snd.comp_contDiffOn (hA e)))
  have hwd : ∀ e, ∀ z ∈ V, ∀ v, fderiv ℝ (w e) z v =
      (P (Φ z) * (fderiv ℝ (fderiv ℝ Φ) z v e).1 +
        (fderiv ℝ Φ z e).1 * fderiv ℝ P (Φ z) (fderiv ℝ Φ z v)) +
      (Q (Φ z) * (fderiv ℝ (fderiv ℝ Φ) z v e).2 +
        (fderiv ℝ Φ z e).2 * fderiv ℝ Q (Φ z) (fderiv ℝ Φ z v)) := by
    intro e z hz v
    have k1 := ((hP.differentiableOn one_ne_zero).differentiableAt (hU.mem_nhds (hVU hz))).hasFDerivAt
    have k2 := ((hQ.differentiableOn one_ne_zero).differentiableAt (hU.mem_nhds (hVU hz))).hasFDerivAt
    have k3 := ((hΦ1.differentiableOn one_ne_zero).differentiableAt (hV.mem_nhds hz)).hasFDerivAt
    have k4 := k3.clm_apply (hasFDerivAt_const e z)
    have k5 := ((k1.comp z (hΦd z hz)).mul k4.fst).add ((k2.comp z (hΦd z hz)).mul k4.snd)
    refine (congrArg (fun L ↦ L v) k5.fderiv).trans ?_
    simp
  have hopen : Ioo x₁ x₂ ×ˢ Ioo y₁ y₂ ⊆ V :=
    (Set.prod_mono Ioo_subset_Icc_self Ioo_subset_Icc_self).trans hRV
  have hcw : ∀ e v, ContinuousOn (fun z ↦ fderiv ℝ (w e) z v) V := fun e v ↦
    ((hw e).continuousOn_fderiv_of_isOpen hV le_rfl).clm_apply continuousOn_const
  have hgreen := green_rectangle (P := w (1, 0)) (Q := w (0, 1)) hx hy ((hw _).continuousOn.mono hRV)
    ((hw _).continuousOn.mono hRV) (((hw _).differentiableOn one_ne_zero).mono hopen)
    (((hw _).differentiableOn one_ne_zero).mono hopen)
    ((((hcw _ _).sub (hcw _ _)).mono hRV).integrableOn_compact (isCompact_Icc.prod isCompact_Icc))
  have hcurl : ∀ z ∈ Icc x₁ x₂ ×ˢ Icc y₁ y₂, fderiv ℝ (w (0, 1)) z (1, 0) -
      fderiv ℝ (w (1, 0)) z (0, 1) = curl P Q (Φ z) * jacobian Φ z := fun z hz ↦ by
    have hsymm := ((hΦ.contDiffAt (hV.mem_nhds (hRV hz))).isSymmSndFDerivAt (by simp)).eq (1, 0) (0, 1)
    have hdec : ∀ (L : ℝ × ℝ →L[ℝ] ℝ) (v : ℝ × ℝ), L v = v.1 * L (1, 0) + v.2 * L (0, 1) := fun L v ↦ by
      have : v = v.1 • ((1 : ℝ), (0 : ℝ)) + v.2 • ((0 : ℝ), (1 : ℝ)) := by ext <;> simp
      conv_lhs => rw [this]
      rw [map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]
    rw [hwd _ _ (hRV hz), hwd _ _ (hRV hz), hsymm, curl, jacobian,
      hdec (fderiv ℝ P (Φ z)) (fderiv ℝ Φ z (1, 0)), hdec (fderiv ℝ P (Φ z)) (fderiv ℝ Φ z (0, 1)),
      hdec (fderiv ℝ Q (Φ z)) (fderiv ℝ Φ z (1, 0)), hdec (fderiv ℝ Q (Φ z)) (fderiv ℝ Φ z (0, 1))]
    ring
  rw [setIntegral_congr_fun (measurableSet_Icc.prod measurableSet_Icc) hcurl, curveIntegral_horizontal,
    curveIntegral_horizontal, curveIntegral_vertical, curveIntegral_vertical] at hgreen
  rw [← hgreen, boundaryIntegral]
  have hh : ∀ y ∈ Icc y₁ y₂, ∀ x ∈ Icc x₁ x₂, form P Q (Φ (x, y)) (deriv (fun x ↦ Φ (x, y)) x) =
      w (1, 0) (x, y) := fun y hy x hx ↦ by
    have e1 : HasDerivAt (fun x : ℝ ↦ (x, y)) (1, 0) x := (hasDerivAt_id x).prodMk (hasDerivAt_const x y)
    have e2 : HasDerivAt (fun x ↦ Φ (x, y)) _ x := (hΦd (x, y) (hRV ⟨hx, hy⟩)).comp_hasDerivAt x e1
    rw [e2.deriv, form_apply]
  have hv : ∀ x ∈ Icc x₁ x₂, ∀ y ∈ Icc y₁ y₂, form P Q (Φ (x, y)) (deriv (fun y ↦ Φ (x, y)) y) =
      w (0, 1) (x, y) := fun x hx y hy ↦ by
    have e1 : HasDerivAt (fun y : ℝ ↦ (x, y)) (0, 1) y := (hasDerivAt_const y x).prodMk (hasDerivAt_id y)
    have e2 : HasDerivAt (fun y ↦ Φ (x, y)) _ y := (hΦd (x, y) (hRV ⟨hx, hy⟩)).comp_hasDerivAt y e1
    rw [e2.deriv, form_apply]
  simp only [pathIntegral]
  congr 1
  · congr 1
    · congr 1
      · exact intervalIntegral.integral_congr fun x h ↦
          hh y₁ (left_mem_Icc.2 hy) x (by rwa [uIcc_of_le hx] at h)
      · exact intervalIntegral.integral_congr fun y h ↦
          hv x₂ (right_mem_Icc.2 hx) y (by rwa [uIcc_of_le hy] at h)
    · exact intervalIntegral.integral_congr fun x h ↦
        hh y₂ (right_mem_Icc.2 hy) x (by rwa [uIcc_of_ge hx] at h)
  · exact intervalIntegral.integral_congr fun y h ↦
      hv x₁ (left_mem_Icc.2 hx) y (by rwa [uIcc_of_ge hy] at h)

/-- Entry 93. **Green's theorem for the image of a rectangle** `R` by a `C^2` map `Φ` which is injective and has a
nonnegative jacobian in the interior of `R` (for instance an orientation preserving `C^2` diffeomorphism, or
polar coordinates): the integral of `P dx + Q dy` along the image of the boundary of `R` is the double integral of
`∂Q/∂x - ∂P/∂y` over `Φ(R)`. -/
theorem green_image (hx : x₁ ≤ x₂) (hy : y₁ ≤ y₂) (hV : IsOpen V) (hRV : Icc x₁ x₂ ×ˢ Icc y₁ y₂ ⊆ V)
    (hΦ : ContDiffOn ℝ 2 Φ V) (hU : IsOpen U) (hVU : MapsTo Φ V U) (hP : ContDiffOn ℝ 1 P U)
    (hQ : ContDiffOn ℝ 1 Q U) (hinj : InjOn Φ (Ioo x₁ x₂ ×ˢ Ioo y₁ y₂))
    (hJ : ∀ z ∈ Ioo x₁ x₂ ×ˢ Ioo y₁ y₂, 0 ≤ jacobian Φ z) :
    boundaryIntegral P Q Φ x₁ x₂ y₁ y₂ = ∫ z in Φ '' (Icc x₁ x₂ ×ˢ Icc y₁ y₂), curl P Q z := by
  rw [green_comp hx hy hV hRV hΦ hU hVU hP hQ]
  have hsub : Ioo x₁ x₂ ×ˢ Ioo y₁ y₂ ⊆ Icc x₁ x₂ ×ˢ Icc y₁ y₂ :=
    prod_mono Ioo_subset_Icc_self Ioo_subset_Icc_self
  have hae : (Ioo x₁ x₂ ×ˢ Ioo y₁ y₂ : Set (ℝ × ℝ)) =ᵐ[volume] Icc x₁ x₂ ×ˢ Icc y₁ y₂ := by
    rw [Measure.volume_eq_prod]; exact Measure.set_prod_ae_eq Ioo_ae_eq_Icc Ioo_ae_eq_Icc
  have hd : ∀ z ∈ V, DifferentiableAt ℝ Φ z := fun z hz =>
    (hΦ.differentiableOn (by norm_num) z hz).differentiableAt (hV.mem_nhds hz)
  have hnull : volume (Φ '' (Icc x₁ x₂ ×ˢ Icc y₁ y₂ \ Ioo x₁ x₂ ×ˢ Ioo y₁ y₂)) = 0 :=
    addHaar_image_eq_zero_of_differentiableOn_of_addHaar_eq_zero volume
      (fun z hz => (hd z (hRV hz.1)).differentiableWithinAt) (ae_eq_set.1 hae).2
  have him : Φ '' (Ioo x₁ x₂ ×ˢ Ioo y₁ y₂) =ᵐ[volume] Φ '' (Icc x₁ x₂ ×ˢ Icc y₁ y₂) :=
    ae_eq_set.2 ⟨by rw [diff_eq_empty.2 (image_mono hsub)]; exact measure_empty,
      measure_mono_null (subset_image_sdiff _ _ _) hnull⟩
  rw [← setIntegral_congr_set hae, ← setIntegral_congr_set him,
    integral_image_eq_integral_abs_det_fderiv_smul volume (measurableSet_Ioo.prod measurableSet_Ioo)
      (fun z hz => (hd z (hRV (hsub hz))).hasFDerivAt.hasFDerivWithinAt) hinj]
  refine setIntegral_congr_fun (measurableSet_Ioo.prod measurableSet_Ioo) fun z hz => ?_
  simp only [jacobian_eq_det, abs_of_nonneg (hJ z hz), smul_eq_mul, mul_comm]

/-- Polar coordinates around `c`. -/
noncomputable def polarAt (c : ℝ × ℝ) (p : ℝ × ℝ) : ℝ × ℝ :=
  (c.1 + p.1 * Real.cos p.2, c.2 + p.1 * Real.sin p.2)

/-- The closed disc with centre `c` and radius `R`. -/
def disc (c : ℝ × ℝ) (R : ℝ) : Set (ℝ × ℝ) := {z | (z.1 - c.1) ^ 2 + (z.2 - c.2) ^ 2 ≤ R ^ 2}

theorem contDiff_polarAt (c : ℝ × ℝ) : ContDiff ℝ 2 (polarAt c) := by
  unfold polarAt; fun_prop

theorem jacobian_polarAt (c z : ℝ × ℝ) : jacobian (polarAt c) z = z.1 := by
  have h1 : HasFDerivAt (fun p : ℝ × ℝ ↦ p.1) (ContinuousLinearMap.fst ℝ ℝ ℝ) z := hasFDerivAt_fst
  have h2 : HasFDerivAt (fun p : ℝ × ℝ ↦ p.2) (ContinuousLinearMap.snd ℝ ℝ ℝ) z := hasFDerivAt_snd
  have h := ((h1.mul h2.cos).const_add c.1).prodMk ((h1.mul h2.sin).const_add c.2)
  have h' : fderiv ℝ (polarAt c) z = _ := h.fderiv
  rw [jacobian, h']
  simp
  linear_combination z.1 * Real.sin_sq_add_cos_sq z.2

theorem image_polarAt (c : ℝ × ℝ) {R : ℝ} (hR : 0 ≤ R) :
    polarAt c '' (Icc 0 R ×ˢ Icc 0 (2 * Real.pi)) = disc c R := by
  ext ⟨x, y⟩
  simp only [mem_image, mem_prod, mem_Icc, Prod.exists, polarAt, Prod.mk.injEq, disc, mem_setOf_eq]
  constructor
  · rintro ⟨r, t, ⟨⟨h0, h1⟩, -⟩, rfl, rfl⟩
    have : (c.1 + r * Real.cos t - c.1) ^ 2 + (c.2 + r * Real.sin t - c.2) ^ 2 = r ^ 2 := by
      linear_combination r ^ 2 * Real.sin_sq_add_cos_sq t
    rw [this]; gcongr
  · intro h
    let w : ℂ := ⟨x - c.1, y - c.2⟩
    have hw : ‖w‖ ^ 2 = (x - c.1) ^ 2 + (y - c.2) ^ 2 := by
      rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
    have hre : ‖w‖ * Real.cos w.arg = x - c.1 := Complex.norm_mul_cos_arg w
    have him : ‖w‖ * Real.sin w.arg = y - c.2 := Complex.norm_mul_sin_arg w
    have hle : ‖w‖ ≤ R := by
      refine (sq_le_sq₀ (norm_nonneg _) hR).1 ?_
      rw [hw]; exact h
    have hpi := Real.pi_pos
    rcases le_total 0 w.arg with ha | ha
    · exact ⟨‖w‖, w.arg, ⟨⟨norm_nonneg _, hle⟩, ha, by linarith [Complex.arg_le_pi w]⟩,
        by rw [hre]; ring, by rw [him]; ring⟩
    · refine ⟨‖w‖, w.arg + 2 * Real.pi, ⟨⟨norm_nonneg _, hle⟩,
        by linarith [Complex.neg_pi_lt_arg w], by linarith⟩, ?_, ?_⟩
      · rw [Real.cos_add_two_pi, hre]; ring
      · rw [Real.sin_add_two_pi, him]; ring

theorem injOn_polarAt (c : ℝ × ℝ) (R : ℝ) :
    InjOn (polarAt c) (Ioo 0 R ×ˢ Ioo 0 (2 * Real.pi)) := by
  rintro ⟨r, t⟩ ⟨⟨hr, -⟩, ht0, ht1⟩ ⟨r', t'⟩ ⟨⟨hr', -⟩, ht0', ht1'⟩ h
  simp only [polarAt, Prod.mk.injEq, add_right_inj] at h hr hr' ht0 ht1 ht0' ht1'
  obtain ⟨h1, h2⟩ := h
  have hrr : r = r' := by
    refine (sq_eq_sq₀ hr.le hr'.le).1 ?_
    have a := Real.sin_sq_add_cos_sq t
    have b := Real.sin_sq_add_cos_sq t'
    calc r ^ 2 = (r * Real.cos t) ^ 2 + (r * Real.sin t) ^ 2 := by linear_combination -r ^ 2 * a
      _ = r' ^ 2 := by rw [h1, h2]; linear_combination r' ^ 2 * b
  subst hrr
  have hc := mul_left_cancel₀ hr.ne' h1
  have hs := mul_left_cancel₀ hr.ne' h2
  have hd : Real.cos (t - t') = 1 := by
    rw [Real.cos_sub, hc, hs]; linear_combination Real.sin_sq_add_cos_sq t'
  have := (Real.cos_eq_one_iff_of_lt_of_lt (by linarith) (by linarith)).1 hd
  rw [sub_eq_zero.1 this]

/-- Entry 93. **Green's theorem for a disc**: the integral of `P dx + Q dy` along the circle with centre `c` and
radius `R`, run once counterclockwise, is the double integral of `∂Q/∂x - ∂P/∂y` over the closed disc. -/
theorem green_disc (c : ℝ × ℝ) {R : ℝ} (hR : 0 ≤ R) (hU : IsOpen U) (hD : disc c R ⊆ U)
    (hP : ContDiffOn ℝ 1 P U) (hQ : ContDiffOn ℝ 1 Q U) :
    pathIntegral P Q (fun t ↦ (c.1 + R * Real.cos t, c.2 + R * Real.sin t)) 0 (2 * Real.pi) =
      ∫ z in disc c R, curl P Q z := by
  have him := image_polarAt c hR
  have h := green_image (Φ := polarAt c) (V := polarAt c ⁻¹' U) hR (by positivity : (0 : ℝ) ≤ 2 * Real.pi)
    (hU.preimage (contDiff_polarAt c).continuous)
    (fun z hz ↦ hD (him ▸ mem_image_of_mem _ hz)) (contDiff_polarAt c).contDiffOn hU
    (mapsTo_preimage _ _) hP hQ (injOn_polarAt c R)
    (fun z hz ↦ by rw [jacobian_polarAt]; exact hz.1.1.le)
  rw [him] at h
  rw [← h, boundaryIntegral]
  have e1 : (fun x ↦ polarAt c (x, 2 * Real.pi)) = fun x ↦ polarAt c (x, 0) := by
    funext x; simp [polarAt]
  have e2 : pathIntegral P Q (fun y ↦ polarAt c (0, y)) (2 * Real.pi) 0 = 0 := by
    have : (fun y ↦ polarAt c (0, y)) = fun _ ↦ c := by funext y; simp [polarAt]
    rw [this]; simp [pathIntegral, form]
  have e3 : pathIntegral P Q (fun x ↦ polarAt c (x, 0)) R 0 =
      -pathIntegral P Q (fun x ↦ polarAt c (x, 0)) 0 R := intervalIntegral.integral_symm _ _
  rw [e1, e2, e3]
  simp only [polarAt]
  ring

end Image

end Undergrad.Green
