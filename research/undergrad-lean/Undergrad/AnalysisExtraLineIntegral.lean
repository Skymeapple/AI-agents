import Mathlib
import Undergrad.AnalysisLength

/-!
# Line integrals: scalar functions, Green's theorem on a rectangle, closed forms (entry 93)
-/

open Filter Topology Set MeasureTheory

namespace Undergrad.LineIntegral

section Scalar

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [NormedAddCommGroup F]
  [NormedSpace ℝ F] {a b c d : ℝ}

/-- Entry 93. The integral `∫_γ f ds = ∫_a^b ‖γ'(t)‖ f (γ t) dt` of a function `f` along a path
`γ : [a, b] → E`, for `a ≤ b`. -/
noncomputable def scalarIntegral (f : E → F) (γ : ℝ → E) (a b : ℝ) : F :=
  ∫ t in a..b, ‖derivWithin γ (Icc a b) t‖ • f (γ t)

/-- The integrand in `∫_γ f ds` is integrable for a `C^1` path `γ` and a function `f` continuous on `γ`. -/
theorem intervalIntegrable_scalar {f : E → F} {γ : ℝ → E} (hab : a < b) (hγ : ContDiffOn ℝ 1 γ (Icc a b))
    (hf : ContinuousOn f (γ '' Icc a b)) :
    IntervalIntegrable (fun t ↦ ‖derivWithin γ (Icc a b) t‖ • f (γ t)) volume a b := by
  refine ContinuousOn.intervalIntegrable ?_
  rw [uIcc_of_le hab.le]
  exact (hγ.continuousOn_derivWithin (uniqueDiffOn_Icc hab) le_rfl).norm.smul
    (hf.comp hγ.continuousOn (mapsTo_image _ _))

/-- Entry 93. `∫_γ 1 ds` is the length of `γ`. -/
theorem arcLength_eq_scalarIntegral [CompleteSpace E] {γ : ℝ → E} (hab : a < b) (hγ : ContDiffOn ℝ 1 γ (Icc a b)) :
    arcLength γ a b = ENNReal.ofReal (scalarIntegral (fun _ ↦ (1 : ℝ)) γ a b) := by
  rw [Length.arcLength_eq_integral (hγ.piecewiseContDiffOn hab.le) hγ.continuousOn]
  congr 1
  rw [scalarIntegral, intervalIntegral.integral_of_le hab.le, intervalIntegral.integral_of_le hab.le,
    integral_Ioc_eq_integral_Ioo, integral_Ioc_eq_integral_Ioo]
  refine setIntegral_congr_fun measurableSet_Ioo fun t ht ↦ ?_
  simp only [derivWithin_of_mem_nhds (Icc_mem_nhds ht.1 ht.2), smul_eq_mul, mul_one]

/-- Entry 93. **Invariance of `∫_γ f ds` under reparametrization.** Let `γ` be a `C^1` path on `[a, b]`, and
`φ : [c, d] → [a, b]` a `C^1` nondecreasing function with `φ c = a`, `φ d = b`. -/
theorem scalarIntegral_comp {f : E → F} {γ : ℝ → E} {φ : ℝ → ℝ} (hab : a < b) (hcd : c < d)
    (hγ : ContDiffOn ℝ 1 γ (Icc a b)) (hf : ContinuousOn f (γ '' Icc a b))
    (hφ : ContDiffOn ℝ 1 φ (Icc c d)) (hmono : MonotoneOn φ (Icc c d)) (hc : φ c = a) (hd : φ d = b) :
    scalarIntegral f (γ ∘ φ) c d = scalarIntegral f γ a b := by
  have hm : MapsTo φ (Icc c d) (Icc a b) := fun t ht ↦
    ⟨hc ▸ hmono (left_mem_Icc.2 hcd.le) ht ht.1, hd ▸ hmono ht (right_mem_Icc.2 hcd.le) ht.2⟩
  have hg : ContinuousOn (fun t ↦ ‖derivWithin γ (Icc a b) t‖ • f (γ t)) (Icc a b) :=
    (hγ.continuousOn_derivWithin (uniqueDiffOn_Icc hab) le_rfl).norm.smul
      (hf.comp hγ.continuousOn (mapsTo_image _ _))
  have key := intervalIntegral.integral_deriv_smul_comp'' (a := c) (b := d) (f := φ)
    (f' := derivWithin φ (Icc c d)) (g := fun t ↦ ‖derivWithin γ (Icc a b) t‖ • f (γ t))
    (by rw [uIcc_of_le hcd.le]; exact hφ.continuousOn)
    (fun x hx ↦ by
      rw [min_eq_left hcd.le, max_eq_right hcd.le] at hx
      exact ((hφ.differentiableOn one_ne_zero x ⟨hx.1.le, hx.2.le⟩).hasDerivWithinAt.hasDerivAt
        (Icc_mem_nhds hx.1 hx.2)).hasDerivWithinAt)
    (by rw [uIcc_of_le hcd.le]; exact hφ.continuousOn_derivWithin (uniqueDiffOn_Icc hcd) le_rfl)
    (by rw [uIcc_of_le hcd.le]; exact hg.mono hm.image_subset)
  rw [hc, hd] at key
  rw [scalarIntegral, scalarIntegral, ← key]
  refine intervalIntegral.integral_congr fun t ht ↦ ?_
  rw [uIcc_of_le hcd.le] at ht
  have h2 := (hγ.differentiableOn one_ne_zero (φ t) (hm ht)).hasDerivWithinAt
  have h3 := (hφ.differentiableOn one_ne_zero t ht).hasDerivWithinAt
  have h4 := (h2.scomp t h3 hm).derivWithin (uniqueDiffOn_Icc hcd t ht)
  have h5 : 0 ≤ derivWithin φ (Icc c d) t := hmono.derivWithin_nonneg
  simp only [Function.comp_apply]
  rw [h4, norm_smul, Real.norm_of_nonneg h5, smul_smul]

/-- Entry 93. `∫_γ f ds` does not depend on the orientation of `γ`. -/
theorem scalarIntegral_neg (f : E → F) (γ : ℝ → E) (a b : ℝ) :
    scalarIntegral f (fun t ↦ γ (-t)) (-b) (-a) = scalarIntegral f γ a b := by
  have h1 : ∀ t, derivWithin (fun t ↦ γ (-t)) (Icc (-b) (-a)) t = -derivWithin γ (Icc a b) (-t) :=
    fun t ↦ by rw [derivWithin_comp_neg]; simp
  simp only [scalarIntegral, h1, norm_neg]
  rw [intervalIntegral.integral_comp_neg (fun t ↦ ‖derivWithin γ (Icc a b) t‖ • f (γ t)), neg_neg,
    neg_neg]

end Scalar

section Green

/-- The 1-form `P dx + Q dy` on the plane. -/
noncomputable def form (P Q : ℝ × ℝ → ℝ) (z : ℝ × ℝ) : ℝ × ℝ →L[ℝ] ℝ :=
  P z • ContinuousLinearMap.fst ℝ ℝ ℝ + Q z • ContinuousLinearMap.snd ℝ ℝ ℝ

theorem curveIntegral_horizontal (P Q : ℝ × ℝ → ℝ) (x₁ x₂ y : ℝ) :
    ∫ᶜ z in .segment (x₁, y) (x₂, y), form P Q z = ∫ x in x₁..x₂, P (x, y) := by
  rw [curveIntegral_segment]
  have h1 : ∀ t : ℝ, form P Q (AffineMap.lineMap (x₁, y) (x₂, y) t) ((x₂, y) - (x₁, y)) =
      (x₂ - x₁) * P ((x₂ - x₁) * t + x₁, y) := fun t ↦ by
    have : AffineMap.lineMap (x₁, y) (x₂, y) t = ((x₂ - x₁) * t + x₁, y) := by
      ext <;> simp [AffineMap.lineMap_apply]; ring
    rw [this]; simp [form]; ring
  simp only [h1]
  rw [intervalIntegral.integral_const_mul,
    intervalIntegral.mul_integral_comp_mul_add (f := fun x ↦ P (x, y))]
  simp

theorem curveIntegral_vertical (P Q : ℝ × ℝ → ℝ) (x y₁ y₂ : ℝ) :
    ∫ᶜ z in .segment (x, y₁) (x, y₂), form P Q z = ∫ y in y₁..y₂, Q (x, y) := by
  rw [curveIntegral_segment]
  have h1 : ∀ t : ℝ, form P Q (AffineMap.lineMap (x, y₁) (x, y₂) t) ((x, y₂) - (x, y₁)) =
      (y₂ - y₁) * Q (x, (y₂ - y₁) * t + y₁) := fun t ↦ by
    have : AffineMap.lineMap (x, y₁) (x, y₂) t = (x, (y₂ - y₁) * t + y₁) := by
      ext <;> simp [AffineMap.lineMap_apply]; ring
    rw [this]; simp [form]; ring
  simp only [h1]
  rw [intervalIntegral.integral_const_mul,
    intervalIntegral.mul_integral_comp_mul_add (f := fun y ↦ Q (x, y))]
  simp

/-- Entry 93. **Green's theorem on a rectangle** `R = [x₁, x₂] × [y₁, y₂]`. Let `P` and `Q` be continuous on `R`
and differentiable in its interior, with `∂Q/∂x - ∂P/∂y` integrable on `R`. Then the integral of `P dx + Q dy`
along the boundary of `R`, run counterclockwise, is the double integral of `∂Q/∂x - ∂P/∂y`. -/
theorem green_rectangle {P Q : ℝ × ℝ → ℝ} {x₁ x₂ y₁ y₂ : ℝ} (hx : x₁ ≤ x₂) (hy : y₁ ≤ y₂)
    (hP : ContinuousOn P (Icc x₁ x₂ ×ˢ Icc y₁ y₂)) (hQ : ContinuousOn Q (Icc x₁ x₂ ×ˢ Icc y₁ y₂))
    (hP' : DifferentiableOn ℝ P (Ioo x₁ x₂ ×ˢ Ioo y₁ y₂))
    (hQ' : DifferentiableOn ℝ Q (Ioo x₁ x₂ ×ˢ Ioo y₁ y₂))
    (hi : IntegrableOn (fun z ↦ fderiv ℝ Q z (1, 0) - fderiv ℝ P z (0, 1)) (Icc x₁ x₂ ×ˢ Icc y₁ y₂)) :
    (∫ᶜ z in .segment (x₁, y₁) (x₂, y₁), form P Q z) + (∫ᶜ z in .segment (x₂, y₁) (x₂, y₂), form P Q z) +
      (∫ᶜ z in .segment (x₂, y₂) (x₁, y₂), form P Q z) + (∫ᶜ z in .segment (x₁, y₂) (x₁, y₁), form P Q z) =
      ∫ z in Icc x₁ x₂ ×ˢ Icc y₁ y₂, (fderiv ℝ Q z (1, 0) - fderiv ℝ P z (0, 1)) := by
  have hopen : IsOpen (Ioo x₁ x₂ ×ˢ Ioo y₁ y₂) := isOpen_Ioo.prod isOpen_Ioo
  have hIcc : Icc x₁ x₂ ×ˢ Icc y₁ y₂ = Icc (x₁, y₁) (x₂, y₂) := Icc_prod_Icc _ _ _ _
  rw [hIcc] at hP hQ hi ⊢
  have key := integral_divergence_prod_Icc_of_hasFDerivAt_of_le Q (fun z ↦ -P z) (fderiv ℝ Q)
    (fun z ↦ -fderiv ℝ P z) (x₁, y₁) (x₂, y₂) ⟨hx, hy⟩ hQ hP.fun_neg
    (fun z hz ↦ (hQ'.differentiableAt (hopen.mem_nhds hz)).hasFDerivAt)
    (fun z hz ↦ (hP'.differentiableAt (hopen.mem_nhds hz)).hasFDerivAt.fun_neg)
    (by simpa only [_root_.neg_apply, ← sub_eq_add_neg] using hi)
  simp only [_root_.neg_apply, ← sub_eq_add_neg, intervalIntegral.integral_neg] at key
  rw [key, curveIntegral_horizontal, curveIntegral_horizontal, curveIntegral_vertical,
    curveIntegral_vertical, intervalIntegral.integral_symm x₁ x₂, intervalIntegral.integral_symm y₁ y₂]
  ring

end Green

section Closed

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [NormedAddCommGroup F]
  [NormedSpace ℝ F] [CompleteSpace F]

/-- Entry 93. **Poincaré lemma for 1-forms.** Let `U` be an open set which is star-shaped with respect to
`a`. A differentiable 1-form `ω` on `U` which is closed (`Dω_x (u, v) = Dω_x (v, u)`, that is
`∂ω_j/∂x_i = ∂ω_i/∂x_j`) is exact: it is the differential of a function on `U`, namely of its integral along
the segments from `a`. -/
theorem exists_hasFDerivAt_of_closed {ω : E → E →L[ℝ] F} {U : Set E} {a : E} (hU : IsOpen U)
    (hs : StarConvex ℝ a U) (hω : DifferentiableOn ℝ ω U)
    (hcl : ∀ x ∈ U, ∀ u v, fderiv ℝ ω x u v = fderiv ℝ ω x v u) :
    ∀ x ∈ U, HasFDerivAt (fun y ↦ ∫ᶜ z in .segment a y, ω z) (ω x) x := by
  intro x hx
  obtain ⟨r, hr, hrU⟩ := Metric.isOpen_iff.1 hU x hx
  set s := convexHull ℝ (insert a (Metric.ball x r))
  have hsU : s ⊆ U := by
    intro y hy
    change y ∈ convexHull ℝ (insert a (Metric.ball x r)) at hy
    rw [convexHull_insert (Metric.nonempty_ball.2 hr), (convex_ball x r).convexHull_eq,
      mem_convexJoin] at hy
    obtain ⟨p, hp, q, hq, hy⟩ := hy
    rw [mem_singleton_iff.1 hp] at hy
    exact hs.segment_subset (hrU hq) hy
  have hbs : Metric.ball x r ⊆ s := (subset_insert _ _).trans (subset_convexHull ℝ _)
  have hnhds : s ∈ 𝓝 x := mem_of_superset (Metric.ball_mem_nhds x hr) hbs
  refine HasFDerivWithinAt.hasFDerivAt ?_ hnhds
  exact (convex_convexHull ℝ _).hasFDerivWithinAt_curveIntegral_segment_of_hasFDerivWithinAt_symmetric
    (dω := fderiv ℝ ω) (fun y hy ↦ (hω.differentiableAt
      (hU.mem_nhds (hsU hy))).hasFDerivAt.hasFDerivWithinAt)
    (fun y hy u _ v _ ↦ hcl y (hsU hy) u v) (subset_convexHull ℝ _ (mem_insert _ _))
    (hbs (Metric.mem_ball_self hr))

end Closed

end Undergrad.LineIntegral
