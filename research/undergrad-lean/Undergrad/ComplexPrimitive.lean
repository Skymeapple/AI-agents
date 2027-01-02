import Mathlib
import Undergrad.ComplexResidue

/-!
# Primitives of holomorphic functions on simply connected open sets (entry 60)
-/

open Filter Topology Set MeasureTheory Metric intervalIntegral
open Undergrad.Contour Undergrad.Piecewise
open scoped ContDiff

namespace Undergrad.Primitive

variable {f : ℂ → ℂ} {γ η : ℝ → ℂ} {a b c d : ℝ} {U : Set ℂ}

theorem congr_Ioo {k : ℕ∞ω} {g h : ℝ → ℂ} (hg : PiecewiseContDiffOn k g a b) (e : EqOn h g (Ioo a b)) :
    PiecewiseContDiffOn k h a b := by
  obtain ⟨n, t, ht, hp⟩ := hg
  refine ⟨n, t, ht, fun i hi ↦ ?_⟩
  obtain ⟨p, hp1, hp2⟩ := hp i hi
  exact ⟨p, hp1, fun x hx ↦ (e ⟨(ht.mem_Icc hi.le).1.trans_lt hx.1,
    hx.2.trans_le (ht.mem_Icc hi).2⟩).trans (hp2 hx)⟩

theorem isCurve_shift (h : IsCurve γ a b) (s : ℝ) :
    IsCurve (fun t ↦ γ (t + s)) (a - s) (b - s) := by
  refine ⟨h.continuousOn.comp (by fun_prop) fun t ht ↦ ⟨by linarith [ht.1], by linarith [ht.2]⟩, ?_⟩
  obtain ⟨n, t, ht, hp⟩ := h.piecewise
  refine ⟨n, fun i ↦ t i - s, ⟨by rw [ht.zero], by rw [ht.last],
    fun i hi ↦ by linarith [ht.lt_succ i hi]⟩, fun i hi ↦ ?_⟩
  obtain ⟨p, hp1, hp2⟩ := hp i hi
  refine ⟨fun x ↦ p (x + s), hp1.comp (by fun_prop) fun x hx ↦ ⟨by linarith [hx.1], by linarith [hx.2]⟩,
    fun x hx ↦ hp2 ⟨by linarith [hx.1], by linarith [hx.2]⟩⟩

theorem isCurve_neg (h : IsCurve γ a b) : IsCurve (fun t ↦ γ (-t)) (-b) (-a) := by
  refine ⟨h.continuousOn.comp (by fun_prop) fun t ht ↦ ⟨by linarith [ht.2], by linarith [ht.1]⟩, ?_⟩
  obtain ⟨n, t, ht, hp⟩ := h.piecewise
  refine ⟨n, fun i ↦ -t (n - i), ⟨by simp [ht.last], by simp [ht.zero], fun i hi ↦ ?_⟩, fun i hi ↦ ?_⟩
  · have := ht.lt_succ (n - (i + 1)) (by omega)
    rw [show n - (i + 1) + 1 = n - i by omega] at this
    linarith
  · obtain ⟨p, hp1, hp2⟩ := hp (n - (i + 1)) (by omega)
    rw [show n - (i + 1) + 1 = n - i by omega] at hp1 hp2
    exact ⟨fun x ↦ p (-x), hp1.comp (by fun_prop) fun x hx ↦ ⟨by linarith [hx.2], by linarith [hx.1]⟩,
      fun x hx ↦ hp2 ⟨by linarith [hx.2], by linarith [hx.1]⟩⟩

theorem contourIntegral_neg_param (f : ℂ → ℂ) (γ : ℝ → ℂ) (a b : ℝ) :
    contourIntegral f (fun t ↦ γ (-t)) (-b) (-a) = -contourIntegral f γ a b := by
  simp only [contourIntegral]
  have h1 : ∀ t, deriv (fun t ↦ γ (-t)) t • f (γ (-t)) = -((fun s ↦ deriv γ s • f (γ s)) (-t)) :=
    fun t ↦ by rw [deriv_comp_neg]; exact neg_smul _ _
  simp only [h1]
  rw [intervalIntegral.integral_neg, intervalIntegral.integral_comp_neg
    (fun s ↦ deriv γ s • f (γ s)), neg_neg, neg_neg]

theorem contourIntegral_shift (f : ℂ → ℂ) (γ : ℝ → ℂ) (a b s : ℝ) :
    contourIntegral f (fun t ↦ γ (t + s)) (a - s) (b - s) = contourIntegral f γ a b := by
  simp only [contourIntegral]
  have h1 : ∀ t, deriv (fun t ↦ γ (t + s)) t • f (γ (t + s)) =
      (fun u ↦ deriv γ u • f (γ u)) (t + s) := fun t ↦ by rw [deriv_comp_add_const]
  simp only [h1]
  rw [intervalIntegral.integral_comp_add_right (fun u ↦ deriv γ u • f (γ u)), sub_add_cancel,
    sub_add_cancel]

theorem contourIntegral_congr_Ioo {γ' : ℝ → ℂ} (f : ℂ → ℂ) (hab : a ≤ b) (h : EqOn γ γ' (Ioo a b)) :
    contourIntegral f γ a b = contourIntegral f γ' a b := by
  simp only [contourIntegral, integral_of_le hab, integral_Ioc_eq_integral_Ioo]
  refine setIntegral_congr_fun measurableSet_Ioo fun t ht ↦ ?_
  have : γ =ᶠ[𝓝 t] γ' := h.eventuallyEq_of_mem (isOpen_Ioo.mem_nhds ht)
  simp only [this.deriv_eq, h ht]

/-- Concatenation of two curves in `U`. -/
theorem exists_concat (hf : ContinuousOn f U) (h₁ : IsCurve γ a b) (h₂ : IsCurve η c d) (e : γ b = η c)
    (hU₁ : γ '' Icc a b ⊆ U) (hU₂ : η '' Icc c d ⊆ U) :
    ∃ (δ : ℝ → ℂ) (e : ℝ), IsCurve δ a e ∧ δ a = γ a ∧ δ e = η d ∧ δ '' Icc a e ⊆ U ∧
      contourIntegral f δ a e = contourIntegral f γ a b + contourIntegral f η c d := by
  have hab := h₁.le
  have hcd := h₂.le
  have h₃ := isCurve_shift h₂ (c - b)
  have hi := contourIntegral_shift f η c d (c - b)
  rw [sub_sub_cancel] at h₃ hi
  set e' := d - (c - b) with he'
  have hbe : b ≤ e' := by linarith
  set δ : ℝ → ℂ := fun t ↦ if t ≤ b then γ t else η (t + (c - b)) with hδ
  have e1 : EqOn δ γ (Icc a b) := fun t ht ↦ by simp [hδ, ht.2]
  have e2 : EqOn δ (fun t ↦ η (t + (c - b))) (Icc b e') := fun t ht ↦ by
    rcases ht.1.eq_or_lt with rfl | h
    · simp [hδ, e]
    · simp [hδ, not_le.2 h]
  have hun : Icc a b ∪ Icc b e' = Icc a e' := Icc_union_Icc_eq_Icc hab hbe
  have hδ1 : IsCurve δ a b := ⟨h₁.continuousOn.congr e1,
    congr_Ioo h₁.piecewise (e1.mono Ioo_subset_Icc_self)⟩
  have hδ2 : IsCurve δ b e' := ⟨h₃.continuousOn.congr e2,
    congr_Ioo h₃.piecewise (e2.mono Ioo_subset_Icc_self)⟩
  have hδU : δ '' Icc a e' ⊆ U := by
    rw [← hun, image_union, e1.image_eq, e2.image_eq]
    refine union_subset hU₁ ?_
    rintro _ ⟨t, ht, rfl⟩
    exact hU₂ ⟨t + (c - b), ⟨by linarith [ht.1], by linarith [ht.2]⟩, rfl⟩
  refine ⟨δ, e', ⟨?_, hδ1.piecewise.trans hδ2.piecewise⟩, e1 (left_mem_Icc.2 hab), ?_, hδU, ?_⟩
  · rw [← hun]
    exact hδ1.continuousOn.union_of_isClosed hδ2.continuousOn isClosed_Icc isClosed_Icc
  · rw [e2 (right_mem_Icc.2 hbe)]
    simp [he']
  · rw [← contourIntegral_add_adjacent hδ1 hδ2 (hf.mono hδU),
      contourIntegral_congr_Ioo f hab (e1.mono Ioo_subset_Icc_self),
      contourIntegral_congr_Ioo f hbe (e2.mono Ioo_subset_Icc_self), hi]

/-- The segment from `w` to `z` is a curve. -/
theorem isCurve_segment (w z : ℂ) : IsCurve (fun t : ℝ ↦ w + t * (z - w)) 0 1 := by
  have h : ContDiff ℝ 1 (fun t : ℝ ↦ w + t * (z - w)) :=
    contDiff_const.add (Complex.ofRealCLM.contDiff.mul contDiff_const)
  exact ⟨h.continuous.continuousOn, 1, fun i ↦ i, ⟨by simp, by simp, fun i _ ↦ by simp⟩,
    fun i _ ↦ ⟨_, h.contDiffOn, fun _ _ ↦ rfl⟩⟩

theorem segment_image_subset {w z u : ℂ} {r : ℝ} (hw : w ∈ ball u r) (hz : z ∈ ball u r) :
    (fun t : ℝ ↦ w + t * (z - w)) '' Icc 0 1 ⊆ ball u r := by
  rintro _ ⟨t, ht, rfl⟩
  have := (convex_ball u r).add_smul_sub_mem hw hz ht
  simpa using this

/-- Two points of a connected open set are joined by a piecewise `C^1` curve in this set. -/
theorem exists_isCurve (hU : IsOpen U) (hc : IsPreconnected U) {x z : ℂ} (hx : x ∈ U) (hz : z ∈ U) :
    ∃ (γ : ℝ → ℂ) (a b : ℝ), IsCurve γ a b ∧ γ a = x ∧ γ b = z ∧ γ '' Icc a b ⊆ U := by
  let P : ℂ → ℂ → Prop := fun x z ↦
    ∃ (γ : ℝ → ℂ) (a b : ℝ), IsCurve γ a b ∧ γ a = x ∧ γ b = z ∧ γ '' Icc a b ⊆ U
  refine hc.induction₂ P (fun w hw ↦ ?_) ?_ ?_ hx hz
  · obtain ⟨r, hr, hrU⟩ := Metric.isOpen_iff.1 hU w hw
    filter_upwards [mem_nhdsWithin_of_mem_nhds (ball_mem_nhds w hr)] with y hy
    exact ⟨_, 0, 1, isCurve_segment w y, by simp, by simp,
      (segment_image_subset (mem_ball_self hr) hy).trans hrU⟩
  · rintro x y z - - - ⟨γ, a, b, h1, h2, h3, h4⟩ ⟨η, c, d, h5, h6, h7, h8⟩
    obtain ⟨δ, e, k1, k2, k3, k4, -⟩ :=
      exists_concat (f := fun _ ↦ 0) continuousOn_const h1 h5 (h3.trans h6.symm) h4 h8
    exact ⟨δ, a, e, k1, k2.trans h2, k3.trans h7, k4⟩
  · rintro x y - - ⟨γ, a, b, h1, h2, h3, h4⟩
    refine ⟨_, _, _, isCurve_neg h1, by simpa using h3, by simpa using h2, ?_⟩
    rintro _ ⟨t, ht, rfl⟩
    exact h4 ⟨-t, ⟨by linarith [ht.2], by linarith [ht.1]⟩, rfl⟩

/-- A holomorphic function on a connected open set `U` whose integral along every closed curve in `U`
vanishes has a primitive on `U`. -/
theorem exists_primitive_of_closed (hU : IsOpen U) (hc : IsPreconnected U) (hf : DifferentiableOn ℂ f U)
    (h0 : ∀ (γ : ℝ → ℂ) (a b : ℝ), IsCurve γ a b → γ a = γ b → γ '' Icc a b ⊆ U →
      contourIntegral f γ a b = 0) :
    ∃ F : ℂ → ℂ, ∀ z ∈ U, HasDerivAt F (f z) z := by
  classical
  rcases U.eq_empty_or_nonempty with rfl | ⟨x, hx⟩
  · exact ⟨0, by simp⟩
  choose! Γ A B h1 h2 h3 h4 using fun z (hz : z ∈ U) ↦ exists_isCurve hU hc hx hz
  refine ⟨fun z ↦ contourIntegral f (Γ z) (A z) (B z), fun w hw ↦ ?_⟩
  obtain ⟨r, hr, hrU⟩ := Metric.isOpen_iff.1 hU w hw
  obtain ⟨G, hG⟩ := (hf.mono hrU).isExactOn_ball
  have key : ∀ z ∈ ball w r, contourIntegral f (Γ z) (A z) (B z) =
      contourIntegral f (Γ w) (A w) (B w) + (G z - G w) := by
    intro z hz
    have hzU := hrU hz
    have hsU := segment_image_subset (mem_ball_self hr) hz
    have hs := isCurve_segment w z
    have hseg := contourIntegral_eq_sub_of_hasDerivAt hs (hf.continuousOn.mono (hsU.trans hrU))
      fun u hu ↦ hG u (hsU hu)
    obtain ⟨δ, e, k1, k2, k3, k4, k5⟩ := exists_concat hf.continuousOn (h1 w hw) hs
      (by simpa using h3 w hw) (h4 w hw) (hsU.trans hrU)
    obtain ⟨ε, e', l1, l2, l3, l4, l5⟩ := exists_concat hf.continuousOn k1 (isCurve_neg (h1 z hzU))
      (by rw [k3, neg_neg, h3 z hzU]; simp) k4 (by
        rintro _ ⟨t, ht, rfl⟩
        exact h4 z hzU ⟨-t, ⟨by linarith [ht.2], by linarith [ht.1]⟩, rfl⟩)
    have := h0 ε _ e' l1 (by rw [l2, k2, l3, neg_neg, h2 z hzU, h2 w hw]) l4
    rw [l5, k5, contourIntegral_neg_param, hseg] at this
    simp only [Complex.ofReal_one, Complex.ofReal_zero, one_mul, zero_mul, add_zero,
      add_sub_cancel] at this
    linear_combination -this
  refine (((hG w (mem_ball_self hr)).sub_const (G w)).const_add
    (contourIntegral f (Γ w) (A w) (B w))).congr_of_eventuallyEq ?_
  filter_upwards [ball_mem_nhds w hr] with z hz using key z hz

/-- Entry 60. A holomorphic function on a simply connected open set has a primitive on this set. -/
theorem exists_primitive_of_isSimplyConnected (hU : IsOpen U) (hs : IsSimplyConnected U)
    (hf : DifferentiableOn ℂ f U) : ∃ F : ℂ → ℂ, ∀ z ∈ U, HasDerivAt F (f z) z :=
  exists_primitive_of_closed hU hs.isPathConnected.isConnected.isPreconnected hf
    fun _ _ _ h1 h2 h3 ↦ Residue.cauchy_theorem hU hf h1 h2 h3
      fun _ hz ↦ Residue.windingNumber_eq_zero_of_isSimplyConnected hU hs h1 h2 h3 hz

/-- Entry 60. Cauchy's theorem on a simply connected open set: the integral of a holomorphic function along
a closed curve vanishes. -/
theorem contourIntegral_eq_zero_of_isSimplyConnected (hU : IsOpen U) (hs : IsSimplyConnected U)
    (hf : DifferentiableOn ℂ f U) (hγ : IsCurve γ a b) (hcl : γ a = γ b) (hγU : γ '' Icc a b ⊆ U) :
    contourIntegral f γ a b = 0 :=
  Residue.cauchy_theorem hU hf hγ hcl hγU
    fun _ hz ↦ Residue.windingNumber_eq_zero_of_isSimplyConnected hU hs hγ hcl hγU hz

/-- Entry 60. On a connected open set, two primitives of the same function differ by a constant. -/
theorem primitive_unique (hU : IsOpen U) (hc : IsPreconnected U) {F G : ℂ → ℂ}
    (hF : ∀ z ∈ U, HasDerivAt F (f z) z) (hG : ∀ z ∈ U, HasDerivAt G (f z) z) :
    ∃ c, ∀ z ∈ U, F z = G z + c := by
  have h : ∀ z ∈ U, HasDerivAt (fun w ↦ F w - G w) 0 z := fun z hz ↦ by
    simpa using (hF z hz).fun_sub (hG z hz)
  obtain ⟨c, hc⟩ := hU.exists_is_const_of_deriv_eq_zero hc
    (fun z hz ↦ (h z hz).differentiableAt.differentiableWithinAt) fun z hz ↦ (h z hz).deriv
  exact ⟨c, fun z hz ↦ by rw [← hc z hz]; ring⟩

end Undergrad.Primitive
