import Mathlib.Analysis.Complex.OpenMapping
import Mathlib.Analysis.Complex.Schwarz
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Inverse

/-!
# Bloch's theorem

If `f` is holomorphic on the unit disc and `|f'(0)| = 1`, then there is a disc on which `f` is injective and whose
image contains a disc of an absolute radius. We follow Landau's proof and get the radius `1/50`.
-/

set_option autoImplicit false

open Set Filter Topology Metric

namespace Thousand.Bloch

/-- Q266291, **Bloch's theorem**: let `h` be holomorphic on the open unit disc with `|h'(0)| = 1`. Then there is a
disc `ball a t` inside the unit disc on which `h` is injective and whose image contains a disc of radius `1/50`.
On this disc there is a holomorphic inverse `g` of `h` with values in `ball a t`, so that `h` maps an open subset
of the unit disc biholomorphically onto a disc of radius `1/50`. -/
theorem bloch {h : ℂ → ℂ} (hh' : DifferentiableOn ℂ h (ball 0 1)) (h0 : ‖deriv h 0‖ = 1) :
    ∃ a t w, 0 < t ∧ ball a t ⊆ ball 0 1 ∧ InjOn h (ball a t) ∧ ball w (1 / 50) ⊆ h '' ball a t ∧
      ∃ g : ℂ → ℂ, DifferentiableOn ℂ g (ball w (1 / 50)) ∧
        ∀ v ∈ ball w (1 / 50), g v ∈ ball a t ∧ h (g v) = v := by
  obtain ⟨c, hc⟩ : ∃ c : ℂ, c = 0 := ⟨0, rfl⟩
  obtain ⟨r, hr⟩ : ∃ r : ℝ, r = 49 / 50 := ⟨_, rfl⟩
  have hr0 : 0 < r := by rw [hr]; norm_num
  have hball : closedBall c r ⊆ ball 0 1 := by rw [hc]; exact closedBall_subset_ball (by rw [hr]; norm_num)
  have hh : ∀ z ∈ closedBall c r, AnalyticAt ℂ h z := fun z hz =>
    hh'.analyticAt (isOpen_ball.mem_nhds (hball hz))
  have hcont : ContinuousOn (fun z => ‖deriv h z‖ * (r - dist z c)) (closedBall c r) := fun z hz =>
    ((hh z hz).deriv.continuousAt.norm.mul (by fun_prop)).continuousWithinAt
  obtain ⟨a, ha, hmax⟩ := (isCompact_closedBall c r).exists_isMaxOn ⟨c, mem_closedBall_self hr0.le⟩ hcont
  have hMa : 49 / 50 ≤ ‖deriv h a‖ * (r - dist a c) := by
    have h1 := hmax (mem_closedBall_self hr0.le)
    simp only [dist_self, sub_zero, mem_ofPred_eq] at h1
    rw [hc, h0, hr, one_mul] at h1; rw [hc, hr]; exact h1
  set A := ‖deriv h a‖ with hA
  have hs0 : 0 < r - dist a c := by
    by_contra h0
    have := mul_nonpos_of_nonneg_of_nonpos (norm_nonneg (deriv h a)) (not_lt.1 h0)
    linarith
  have hA0 : 0 < A := by
    by_contra h0
    have := mul_nonpos_of_nonpos_of_nonneg (not_lt.1 h0) hs0.le
    linarith
  set s := (r - dist a c) / 2 with hs
  have hspos : 0 < s := by linarith
  have hsub : ∀ z ∈ ball a s, z ∈ closedBall c r ∧ s ≤ r - dist z c := by
    intro z hz
    have h1 := dist_triangle z a c
    have h2 : dist z a < s := hz
    exact ⟨mem_closedBall.2 (by linarith), by linarith⟩
  have hbound : ∀ z ∈ ball a s, ‖deriv h z‖ ≤ 2 * A := by
    intro z hz
    obtain ⟨h1, h2⟩ := hsub z hz
    have h3 : ‖deriv h z‖ * (r - dist z c) ≤ A * (r - dist a c) := hmax h1
    have h4 : ‖deriv h z‖ * s ≤ A * (2 * s) := by
      calc _ ≤ ‖deriv h z‖ * (r - dist z c) := by gcongr
        _ ≤ _ := by rw [hs]; linarith
    by_contra h5
    rw [not_le] at h5
    have := mul_lt_mul_of_pos_right h5 hspos
    linarith
  have hder : ∀ z ∈ ball a s, ‖deriv h z - deriv h a‖ ≤ 3 * A / s * ‖z - a‖ := by
    intro z hz
    have h1 := Complex.dist_le_div_mul_dist_of_mapsTo_ball (f := deriv h) (c := a) (R₁ := s)
      (R₂ := 3 * A) (fun z hz => (hh z (hsub z hz).1).deriv.differentiableAt.differentiableWithinAt)
      (fun z hz => by
        rw [mem_closedBall, dist_eq_norm]
        exact (norm_sub_le _ _).trans (by linarith [hbound z hz])) hz
    rwa [dist_eq_norm, dist_eq_norm] at h1
  set t := s / 6 with ht
  have ht0 : 0 < t := by positivity
  have htsub : closedBall a t ⊆ ball a s := closedBall_subset_ball (by rw [ht]; linarith)
  have hlip : ∀ z ∈ closedBall a t, ∀ w ∈ closedBall a t, A / 2 * ‖z - w‖ ≤ ‖h z - h w‖ := by
    intro z hz w hw
    have h1 := (convex_closedBall a t).norm_image_sub_le_of_norm_hasDerivWithin_le
      (f := fun z => h z - deriv h a * z) (f' := fun z => deriv h z - deriv h a) (C := 3 * A / s * t)
      (fun w hw => by
        have h2 := (hh w (hsub w (htsub hw)).1).differentiableAt.hasDerivAt
        have h3 := h2.sub ((hasDerivAt_id w).const_mul (deriv h a))
        simp only [mul_one] at h3
        exact h3.hasDerivWithinAt)
      (fun w hw => (hder w (htsub hw)).trans (by
        have : ‖w - a‖ ≤ t := by simpa [dist_eq_norm] using hw
        gcongr))
      hw hz
    have h2 : 3 * A / s * t = A / 2 := by rw [ht]; field_simp; ring
    rw [h2] at h1
    have h3 : ‖deriv h a * (z - w)‖ = A * ‖z - w‖ := by rw [norm_mul]
    have h4 : deriv h a * (z - w) = (h z - h w) - ((h z - deriv h a * z) - (h w - deriv h a * w)) := by
      ring
    have h5 := norm_sub_le (h z - h w) ((h z - deriv h a * z) - (h w - deriv h a * w))
    rw [← h4, h3] at h5
    linarith
  have hsph : ∀ z ∈ sphere a t, A * t / 2 ≤ ‖h z - h a‖ := by
    intro z hz
    have hz' : ‖z - a‖ = t := by rwa [mem_sphere, dist_eq_norm] at hz
    have := hlip z (sphere_subset_closedBall hz) a (mem_closedBall_self ht0.le)
    rw [hz'] at this; linarith
  have hd : DiffContOnCl ℂ h (ball a t) :=
    DifferentiableOn.diffContOnCl_ball (U := closedBall a t) (fun z hz =>
      (hh z (hsub z (htsub hz)).1).differentiableAt.differentiableWithinAt) subset_rfl
  have hne : ∃ᶠ z in 𝓝 a, h z ≠ h a := by
    have h1 : ∀ᶠ z in 𝓝[≠] a, h z ≠ h a :=
      (hh a ha).differentiableAt.hasDerivAt.eventually_ne (norm_pos_iff.1 hA0)
    exact h1.frequently.filter_mono nhdsWithin_le_nhds
  have hAt : 1 / 50 ≤ A * t / 2 / 2 := by
    have : A * t / 2 / 2 = A * (r - dist a c) / 48 := by rw [ht, hs]; ring
    rw [this]; linarith
  have himg : ball (h a) (1 / 50) ⊆ h '' ball a t := by
    intro v hv
    obtain ⟨z, hz, rfl⟩ := hd.ball_subset_image_closedBall ht0 hsph hne (ball_subset_ball hAt hv)
    refine ⟨z, ?_, rfl⟩
    rcases (mem_closedBall.1 hz).lt_or_eq with h1 | h1
    · exact h1
    · have h2 := hsph z h1
      rw [mem_ball, dist_eq_norm] at hv
      linarith
  have hBC : ball a t ⊆ closedBall a t := ball_subset_closedBall
  have himg' : ∀ v, ∃ z, v ∈ ball (h a) (1 / 50) → z ∈ ball a t ∧ h z = v := by
    intro v
    by_cases hv : v ∈ ball (h a) (1 / 50)
    · obtain ⟨z, hz⟩ := himg hv
      exact ⟨z, fun _ => hz⟩
    · exact ⟨0, fun h => absurd h hv⟩
  choose g hg using himg'
  refine ⟨a, t, h a, ht0, fun z hz => hball (hsub z (htsub (hBC hz))).1, fun z hz w hw hzw => ?_,
    fun v hv => ⟨g v, hg v hv⟩, g, fun v hv => ?_, fun v hv => hg v hv⟩
  · have h1 := hlip z (hBC hz) w (hBC hw)
    rw [hzw, sub_self, norm_zero] at h1
    have h2 : ‖z - w‖ ≤ 0 := by
      by_contra h3
      have := mul_pos (half_pos hA0) (not_le.1 h3)
      linarith
    exact sub_eq_zero.1 (norm_le_zero_iff.1 h2)
  · have hcont : ContinuousAt g v := by
      refine tendsto_iff_norm_sub_tendsto_zero.2 ?_
      have h1 : Tendsto (fun w => 2 / A * ‖w - v‖) (𝓝 v) (𝓝 0) := by
        have h2 : Continuous fun w : ℂ => 2 / A * ‖w - v‖ := by fun_prop
        simpa using h2.tendsto v
      refine squeeze_zero' (Eventually.of_forall fun _ => norm_nonneg _) ?_ h1
      filter_upwards [isOpen_ball.mem_nhds hv] with w hw
      have h2 := hlip (g w) (hBC (hg w hw).1) (g v) (hBC (hg v hv).1)
      rw [(hg w hw).2, (hg v hv).2] at h2
      calc ‖g w - g v‖ = 2 / A * (A / 2 * ‖g w - g v‖) := by field_simp
        _ ≤ _ := by gcongr
    have hz := (hBC (hg v hv).1)
    have hder' := (hh _ (hsub _ (htsub hz)).1).differentiableAt.hasDerivAt
    have hne' : deriv h (g v) ≠ 0 := by
      intro h3
      have h1 := hder _ (htsub hz)
      rw [h3, zero_sub, norm_neg] at h1
      have h4 : ‖g v - a‖ ≤ t := by simpa [dist_eq_norm] using hz
      have h5 : A ≤ 3 * A / s * t := h1.trans (by gcongr)
      have h2 : 3 * A / s * t = A / 2 := by rw [ht]; field_simp; ring
      linarith
    exact (hder'.of_local_left_inverse hcont hne'
      (by filter_upwards [isOpen_ball.mem_nhds hv] with w hw using (hg w hw).2)).differentiableAt.differentiableWithinAt

end Thousand.Bloch
