import Undergrad.ODEDependence
import Undergrad.ODELinear

/-! # Differentiability of the solution in the initial value (entries 77, 79)

In finite dimension, for a field `f` of class `C¹`, the map `x ↦ Φ(t, x)` is differentiable, and its derivative
solves the variational equation `W' = f'(γ(t)) W`, `W(0) = 1`. -/

namespace Undergrad.ODE

open Set Filter Topology Metric Asymptotics

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {f : E → E} {Ω : Set E} {x₀ : E}
  {J : Set ℝ} {γ : ℝ → E}

/-- Uniform differentiability along a compact set: for `f` of class `C¹`, the remainder
`f(y) - f(p) - f'(p)(y - p)` is at most `ε |y - p|` for all `p` in a compact set and `y` near `p`. -/
theorem uniform_remainder (hΩ : IsOpen Ω) (hf : ContDiffOn ℝ 1 f Ω) {C : Set E} (hC : IsCompact C)
    (hCΩ : C ⊆ Ω) {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ p ∈ C, ∀ y, dist y p < δ → ‖f y - f p - fderiv ℝ f p (y - p)‖ ≤ ε * ‖y - p‖ := by
  refine hC.induction_on (p := fun C => ∃ δ > 0, ∀ p ∈ C, ∀ y, dist y p < δ →
    ‖f y - f p - fderiv ℝ f p (y - p)‖ ≤ ε * ‖y - p‖) ⟨1, one_pos, by simp⟩
    (fun s t hst ⟨δ, hδ, h⟩ => ⟨δ, hδ, fun p hp => h p (hst hp)⟩) ?_ ?_
  · rintro s t ⟨δ₁, h₁, H₁⟩ ⟨δ₂, h₂, H₂⟩
    refine ⟨min δ₁ δ₂, lt_min h₁ h₂, fun p hp y hy => ?_⟩
    rcases hp with hp | hp
    · exact H₁ p hp y (hy.trans_le (min_le_left _ _))
    · exact H₂ p hp y (hy.trans_le (min_le_right _ _))
  · intro p₀ hp₀
    have hc : ContinuousAt (fderiv ℝ f) p₀ :=
      (hf.continuousOn_fderiv_of_isOpen hΩ le_rfl).continuousAt (hΩ.mem_nhds (hCΩ hp₀))
    obtain ⟨r, hr, hr'⟩ := Metric.eventually_nhds_iff_ball.1
      ((hc.eventually (ball_mem_nhds _ (half_pos hε))).and (hΩ.mem_nhds (hCΩ hp₀)))
    refine ⟨ball p₀ (r / 2), mem_nhdsWithin_of_mem_nhds (ball_mem_nhds _ (half_pos hr)), r / 2,
      half_pos hr, fun p hp y hy => ?_⟩
    have hp1 : p ∈ ball p₀ r := ball_subset_ball (by linarith) hp
    have hy1 : y ∈ ball p₀ r := mem_ball.2
      ((dist_triangle _ _ _).trans_lt (by linarith [mem_ball.1 hp]))
    refine (convex_ball p₀ r).norm_image_sub_le_of_norm_hasFDerivWithin_le'
      (f' := fderiv ℝ f) (φ := fderiv ℝ f p) (fun z hz => ?_) (fun z hz => ?_) hp1 hy1
    · exact (((hf.differentiableOn one_ne_zero) z (hr' z hz).2).differentiableAt
        (hΩ.mem_nhds (hr' z hz).2)).hasFDerivAt.hasFDerivWithinAt
    · have h1 := (hr' z hz).1
      have h2 := (hr' p hp1).1
      rw [← dist_eq_norm]
      exact (dist_triangle_right _ _ (fderiv ℝ f p₀)).trans (by linarith)

/-- Entry 79, **variational equation**: let `f` be `C¹` on the open set `Ω`, let `Φ x` be the maximal
solution of `y' = f y`, `y(0) = x`, with interval `I x`, and let `t ∈ I x₀`. Then `x ↦ Φ x t` is
differentiable at `x₀`. Its derivative is `W t`, where `W` is the solution on `I x₀` of the linear
equation `W' = f'(Φ x₀ s) ∘ W`, `W 0 = 1`. -/
theorem flow_hasFDerivAt [FiniteDimensional ℝ E] (hΩ : IsOpen Ω) (hf : ContDiffOn ℝ 1 f Ω)
    {I : E → Set ℝ} {Φ : E → ℝ → E} (hΦ : ∀ x ∈ Ω, AMax f Ω 0 x (I x) (Φ x)) (hx₀ : x₀ ∈ Ω) :
    ∃ W : ℝ → E →L[ℝ] E, W 0 = 1 ∧
      (∀ t ∈ I x₀, HasDerivAt W ((fderiv ℝ f (Φ x₀ t)).comp (W t)) t) ∧
      ∀ t ∈ I x₀, HasFDerivAt (fun x => Φ x t) (W t) x₀ := by
  have hF := Field.of_contDiffOn hΩ hf
  have h := hΦ x₀ hx₀
  have hIo := h.1.isOpen
  have hcγ : ContinuousOn (Φ x₀) (I x₀) := fun t ht => (h.1.continuousAt ht).continuousWithinAt
  have hΦΩ : ∀ t ∈ I x₀, Φ x₀ t ∈ Ω := fun t ht => (h.1.graph t ht).2
  have hA : ContinuousOn (fun t => fderiv ℝ f (Φ x₀ t)) (I x₀) :=
    (hf.continuousOn_fderiv_of_isOpen hΩ le_rfl).comp hcγ hΦΩ
  -- the linear equation in the space of operators
  let P : ℝ → (E →L[ℝ] E) →L[ℝ] (E →L[ℝ] E) :=
    fun t => ContinuousLinearMap.compL ℝ E E E (fderiv ℝ f (Φ x₀ t))
  have hP : ContinuousOn P (I x₀) :=
    (ContinuousLinearMap.compL ℝ E E E).continuous.comp_continuousOn hA
  obtain ⟨W, hW0, hW⟩ := linear_exists (b := fun _ => 0) hIo h.1.conn hP continuousOn_const h.1.mem 1
  have hW' : ∀ t ∈ I x₀, HasDerivAt W ((fderiv ℝ f (Φ x₀ t)).comp (W t)) t := fun t ht =>
    (hW t ht).congr_deriv (by simp [P])
  refine ⟨W, hW0, hW', fun t ht => ?_⟩
  -- a compact interval around `0` and `t`, and bounds on it
  have hsub : uIcc 0 t ⊆ I x₀ := h.1.conn.uIcc_subset h.1.mem ht
  have hmin : min 0 t ∈ I x₀ := hsub ⟨le_rfl, min_le_max⟩
  have hmax : max 0 t ∈ I x₀ := hsub ⟨min_le_max, le_rfl⟩
  obtain ⟨δ, hδ, L, H⟩ := continuous_dependence hF h hmin hmax
  obtain ⟨K, hK⟩ := isCompact_uIcc.exists_bound_of_continuousOn (hA.mono hsub)
  have hK0 : 0 ≤ K := (norm_nonneg _).trans (hK 0 left_mem_uIcc)
  set M := max L 0
  set B := M * (|t| * Real.exp (K * |t|)) with hB
  have hB0 : 0 ≤ B := by positivity
  rw [hasFDerivAt_iff_isLittleO, isLittleO_iff]
  intro c hc
  obtain ⟨r, hr, hrem⟩ := uniform_remainder hΩ hf (C := Φ x₀ '' uIcc 0 t)
    (isCompact_uIcc.image_of_continuousOn (hcγ.mono hsub))
    (image_subset_iff.2 fun s hs => hΦΩ s (hsub hs)) (ε := c / (B + 1)) (by positivity)
  filter_upwards [ball_mem_nhds x₀ hδ, ball_mem_nhds x₀ (show 0 < r / (M + 1) by positivity),
    hΩ.mem_nhds hx₀] with x h1 h2 hxΩ
  obtain ⟨hJ, hd⟩ := H x _ _ h1 (hΦ x hxΩ)
  have hdM : ∀ s ∈ uIcc 0 t, ‖Φ x s - Φ x₀ s‖ ≤ M * ‖x - x₀‖ := fun s hs => by
    rw [← dist_eq_norm, ← dist_eq_norm]
    exact (hd s hs).trans (mul_le_mul_of_nonneg_right (le_max_left _ _) dist_nonneg)
  have hdr : ∀ s ∈ uIcc 0 t, dist (Φ x s) (Φ x₀ s) < r := fun s hs => by
    rw [dist_eq_norm]
    refine (hdM s hs).trans_lt ?_
    have h3 := (lt_div_iff₀ (by positivity)).1 (mem_ball.1 h2)
    rw [dist_eq_norm] at h3
    nlinarith [norm_nonneg (x - x₀)]
  -- the remainder of the flow solves a linear equation with a small right side
  let g : ℝ → E := fun s => Φ x s - Φ x₀ s - W s (x - x₀)
  let ρ : ℝ → E := fun s => f (Φ x s) - f (Φ x₀ s) - fderiv ℝ f (Φ x₀ s) (Φ x s - Φ x₀ s)
  have hg : ∀ s ∈ uIcc 0 t, HasDerivAt g (fderiv ℝ f (Φ x₀ s) (g s) + ρ s) s := fun s hs => by
    have e1 := ((hΦ x hxΩ).1.deriv s (hJ hs)).sub (h.1.deriv s (hsub hs))
    have e2 := (hW' s (hsub hs)).clm_apply (hasDerivAt_const s (x - x₀))
    refine (e1.sub e2).congr_deriv ?_
    simp only [g, ρ, map_sub, ContinuousLinearMap.comp_apply, map_zero, add_zero]
    abel
  set η := c / (B + 1) * (M * ‖x - x₀‖) with hη
  have hη0 : 0 ≤ η := by positivity
  have hρ : ∀ s ∈ uIcc 0 t, ‖ρ s‖ ≤ η := fun s hs =>
    (hrem _ (mem_image_of_mem _ hs) _ (hdr s hs)).trans
      (mul_le_mul_of_nonneg_left (hdM s hs) (by positivity))
  have hg0 : g 0 = 0 := by
    simp [g, (hΦ x hxΩ).1.init, h.1.init, hW0]
  have hgb : ‖g t‖ ≤ gronwallBound 0 K η |t| := by
    rcases le_total 0 t with h0 | h0
    · rw [uIcc_of_le h0] at hg hρ hK
      have := linear_bound (A := fun s => fderiv ℝ f (Φ x₀ s)) (b := ρ) hK0 hη0 hK hρ
        (right_mem_Icc.2 h0) hg
      simpa [hg0, abs_of_nonneg h0] using this
    · rw [uIcc_of_ge h0] at hg hρ hK
      have hn : ∀ s ∈ Icc 0 (-t), -s ∈ Icc t 0 := fun s hs => ⟨by linarith [hs.2], by linarith [hs.1]⟩
      have := linear_bound (γ := fun s => g (-s)) (A := fun s => -fderiv ℝ f (Φ x₀ (-s)))
        (b := fun s => -ρ (-s)) (a := 0) (c := -t) (d := -t) hK0 hη0
        (fun s hs => by rw [norm_neg]; exact hK _ (hn s hs))
        (fun s hs => by rw [norm_neg]; exact hρ _ (hn s hs)) (right_mem_Icc.2 (by linarith))
        (fun s hs => by
          refine ((hg _ (hn s hs)).scomp s (hasDerivAt_neg s)).congr_deriv ?_
          simp [add_comm])
      simpa [hg0, abs_of_nonpos h0] using this
  have hgr : gronwallBound 0 K η |t| ≤ η * (|t| * Real.exp (K * |t|)) := by
    rcases hK0.eq_or_lt with h0 | h0
    · rw [← h0, gronwallBound_K0]; simp
    · rw [gronwallBound_of_K_ne_0 h0.ne']; beta_reduce; rw [zero_mul, zero_add, div_mul_eq_mul_div, div_le_iff₀ h0]
      have h5 := Real.add_one_le_exp (-(K * |t|))
      have h6 : Real.exp (-(K * |t|)) * Real.exp (K * |t|) = 1 := by rw [← Real.exp_add]; simp
      have h7 : Real.exp (K * |t|) - 1 ≤ |t| * Real.exp (K * |t|) * K := by
        nlinarith [Real.exp_pos (K * |t|)]
      calc _ ≤ η * (|t| * Real.exp (K * |t|) * K) := mul_le_mul_of_nonneg_left h7 hη0
        _ = _ := by ring
  refine (hgb.trans hgr).trans ?_
  have : η * (|t| * Real.exp (K * |t|)) = B / (B + 1) * (c * ‖x - x₀‖) := by rw [hη, hB]; ring
  rw [this]
  exact mul_le_of_le_one_left (by positivity) ((div_le_one (by positivity)).2 (by linarith))

end Undergrad.ODE
