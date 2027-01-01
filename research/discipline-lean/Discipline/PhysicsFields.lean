import Mathlib

/-! # Directional derivatives of scalar fields, shared by the files on field equations -/

namespace Discipline.Fields

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]

/-- The derivative of the scalar field `f` in the direction `v`, as a scalar field. -/
noncomputable def D (v : V) (f : V → ℝ) (p : V) : ℝ := fderiv ℝ f p v

theorem contDiff_D {n : ℕ} {f : V → ℝ} (hf : ContDiff ℝ (n + 1 : ℕ) f) (v : V) :
    ContDiff ℝ n (D v f) :=
  (hf.fderiv_right (m := n) (by norm_cast)).clm_apply contDiff_const

theorem differentiable_D {f : V → ℝ} (hf : ContDiff ℝ 2 f) (v : V) : Differentiable ℝ (D v f) :=
  (contDiff_D (n := 1) hf v).differentiable (by norm_num)

/-- Partial derivatives of a `C²` field commute. -/
theorem D_comm {f : V → ℝ} (hf : ContDiff ℝ 2 f) (v w : V) : D v (D w f) = D w (D v f) := by
  funext p
  have h : ∀ a b : V, D a (D b f) p = fderiv ℝ (fderiv ℝ f) p a b := fun a b => by
    have h1 : DifferentiableAt ℝ (fderiv ℝ f) p :=
      ((hf.fderiv_right (m := 1) (by norm_num)).differentiable (by norm_num)) p
    have h2 : D b f = fun q => fderiv ℝ f q b := rfl
    rw [h2, D, fderiv_clm_apply h1 (differentiableAt_const b)]
    simp
  rw [h, h]
  exact (hf.contDiffAt.isSymmSndFDerivAt (by simp)) v w

theorem D_add {f g : V → ℝ} (hf : Differentiable ℝ f) (hg : Differentiable ℝ g) (v : V) :
    D v (fun p => f p + g p) = fun p => D v f p + D v g p := by
  funext p; simp only [D]; rw [fderiv_fun_add (hf p) (hg p)]; rfl

theorem D_add3 {f g h : V → ℝ} (hf : Differentiable ℝ f) (hg : Differentiable ℝ g)
    (hh : Differentiable ℝ h) (v : V) :
    D v (fun p => f p + g p + h p) = fun p => D v f p + D v g p + D v h p := by
  rw [D_add (f := fun p => f p + g p) (hf.fun_add hg) hh, D_add hf hg]

theorem D_sub {f g : V → ℝ} (hf : Differentiable ℝ f) (hg : Differentiable ℝ g) (v : V) :
    D v (fun p => f p - g p) = fun p => D v f p - D v g p := by
  funext p; simp only [D]; rw [fderiv_fun_sub (hf p) (hg p)]; rfl

theorem D_neg {f : V → ℝ} (v : V) : D v (fun p => -f p) = fun p => -D v f p := by
  funext p; simp only [D]; rw [fderiv_fun_neg]; rfl

theorem D_const_mul {f : V → ℝ} (hf : Differentiable ℝ f) (c : ℝ) (v : V) :
    D v (fun p => c * f p) = fun p => c * D v f p := by
  funext p; simp only [D]; rw [fderiv_const_mul (hf p)]; rfl

theorem D_mul {f g : V → ℝ} (hf : Differentiable ℝ f) (hg : Differentiable ℝ g) (v : V) :
    D v (fun p => f p * g p) = fun p => D v f p * g p + f p * D v g p := by
  funext p; simp only [D]; rw [fderiv_fun_mul (hf p) (hg p)]
  simp [smul_eq_mul]; ring

@[simp] theorem D_zero (v : V) : D v (fun _ => (0 : ℝ)) = fun _ => 0 := by
  funext p; simp [D]

/-- A function on `[0, h]` with zero derivative is constant. -/
theorem const_of_deriv_zero {f : ℝ → ℝ} {h : ℝ}
    (hf : ∀ z ∈ Set.Icc 0 h, HasDerivWithinAt f 0 (Set.Icc 0 h) z) {z : ℝ} (hz : z ∈ Set.Icc 0 h) :
    f z = f 0 := by
  have := (convex_Icc 0 h).norm_image_sub_le_of_norm_hasDerivWithin_le (C := 0) hf (by simp)
    (Set.left_mem_Icc.2 (hz.1.trans hz.2)) hz
  rw [zero_mul, norm_le_zero_iff, sub_eq_zero] at this
  exact this

/-- Differentiation under the integral over a bounded interval, for a continuous derivative. -/
theorem hasDerivAt_intervalIntegral {F F' : ℝ → ℝ → ℝ} (hF : Continuous (Function.uncurry F))
    (hF' : Continuous (Function.uncurry F')) (hd : ∀ s t, HasDerivAt (fun s => F s t) (F' s t) s)
    (a b s₀ : ℝ) : HasDerivAt (fun s => ∫ t in a..b, F s t) (∫ t in a..b, F' s₀ t) s₀ := by
  obtain ⟨C, hC⟩ := ((isCompact_closedBall s₀ 1).prod (isCompact_uIcc (a := a) (b := b))
    ).exists_bound_of_continuousOn hF'.continuousOn
  have h1 : ∀ s, Continuous (F s) := fun s => hF.comp (Continuous.prodMk_right s)
  have h2 : ∀ s, Continuous (F' s) := fun s => hF'.comp (Continuous.prodMk_right s)
  exact (intervalIntegral.hasDerivAt_integral_of_dominated_loc_of_deriv_le (bound := fun _ => C)
    (Metric.ball_mem_nhds s₀ one_pos) (.of_forall fun s => (h1 s).aestronglyMeasurable)
    ((h1 s₀).intervalIntegrable a b) (h2 s₀).aestronglyMeasurable
    (.of_forall fun t ht s hs => hC (s, t) ⟨Metric.ball_subset_closedBall hs,
      Set.uIoc_subset_uIcc ht⟩) intervalIntegrable_const
    (.of_forall fun t _ s _ => hd s t)).2

end Discipline.Fields
