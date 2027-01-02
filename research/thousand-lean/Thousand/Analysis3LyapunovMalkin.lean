import Undergrad.ODEStability
import Mathlib.Analysis.Calculus.ContDiff.RCLike
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.MeasureTheory.Integral.ExpDecay

/-! # The Lyapunov-Malkin theorem

Duhamel's formula and Gronwall's inequality give exponential decay of `x`; the velocity of `y` is bounded by `‖x‖`, hence
integrable. -/

open Set Filter Topology Metric NormedSpace MeasureTheory
open Undergrad.ODE

namespace Thousand.LyapunovMalkin

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E] [NormedAddCommGroup F]
  [NormedSpace ℝ F] [FiniteDimensional ℝ F]

/-- A `C¹` vector field on an open set is admissible in the sense of `Undergrad.ODE`. -/
lemma field_of_contDiffOn {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] {f : V → V} {Ω : Set V} (hΩ : IsOpen Ω)
    (hf : ContDiffOn ℝ 1 f Ω) : Field (fun _ => f) (univ ×ˢ Ω) where
  isOpen := isOpen_univ.prod hΩ
  cont := hf.continuousOn.comp continuousOn_snd fun p hp => hp.2
  lip p hp := by
    obtain ⟨K, t, ht, hK⟩ := (hf.contDiffAt (hΩ.mem_nhds hp.2)).exists_lipschitzOnWith
    obtain ⟨ε, hε, hεt⟩ := Metric.mem_nhds_iff.1 ht
    exact ⟨ε, hε, K, fun _ _ => hK.mono hεt⟩

/-- Exponential decay for `x' = A x + g` with `‖g‖ ≤ η ‖x‖` and `η` small. -/
lemma decay {A : E →L[ℝ] E} {C a η : ℝ} (hC : 0 < C) (ha : 0 < a) (hη0 : 0 < η) (hCη : C * η = a / 2)
    (hexp : ∀ t : ℝ, 0 ≤ t → ‖exp (t • A)‖ ≤ C * Real.exp (-a * t)) {J : Set ℝ} (hJ : IsOpen J) (hJc : J.OrdConnected)
    {t₀ : ℝ} (ht₀ : t₀ ∈ J) {x g : ℝ → E} (hg : ContinuousOn g J) (hx : ∀ t ∈ J, HasDerivAt x (A (x t) + g t) t) {T : ℝ}
    (hT : T ∈ J) (hT0 : t₀ ≤ T) (hb : ∀ t ∈ Icc t₀ T, ‖g t‖ ≤ η * ‖x t‖) :
    ‖x T‖ ≤ C * Real.exp (-(a / 2) * (T - t₀)) * ‖x t₀‖ := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  have hduh := (constant_coeff A hJ hJc hg ht₀ (x t₀) x).1 ⟨rfl, hx⟩
  have hxc : ContinuousOn x J := fun t ht => (hx t ht).continuousAt.continuousWithinAt
  have hsub : Icc t₀ T ⊆ J := hJc.out ht₀ hT
  have hφc : ContinuousOn (fun t => Real.exp (a * (t - t₀)) * ‖x t‖) J :=
    (by fun_prop : Continuous fun t : ℝ => Real.exp (a * (t - t₀))).continuousOn.mul hxc.norm
  have hgr := integral_gronwall hJ hφc hT0 hsub (K := a / 2) (c := C * ‖x t₀‖)
    (by positivity) (fun t _ => by positivity) (by positivity) fun t ht => by
      have htJ := hsub ht
      have hI : uIcc t₀ t ⊆ J := by
        rw [uIcc_of_le ht.1]; exact (Icc_subset_Icc_right ht.2).trans hsub
      have h1 : ‖∫ s in t₀..t, exp ((t - s) • A) (g s)‖ ≤
          ∫ s in t₀..t, (a / 2) * Real.exp (-a * (t - t₀)) * (Real.exp (a * (s - t₀)) * ‖x s‖) := by
        refine intervalIntegral.norm_integral_le_of_norm_le ht.1 ?_
          (((hφc.mono hI).const_smul ((a / 2) * Real.exp (-a * (t - t₀)))).intervalIntegrable)
        refine Filter.Eventually.of_forall fun s hs => ?_
        have h2 := hb s ⟨hs.1.le, hs.2.trans ht.2⟩
        calc _ ≤ ‖exp ((t - s) • A)‖ * ‖g s‖ := ContinuousLinearMap.le_opNorm _ _
          _ ≤ (C * Real.exp (-a * (t - s))) * (η * ‖x s‖) := by
              gcongr
              exact hexp _ (by linarith [hs.2])
          _ = (C * η) * (Real.exp (-a * (t - t₀)) * Real.exp (a * (s - t₀))) * ‖x s‖ := by
              rw [← Real.exp_add, show -a * (t - t₀) + a * (s - t₀) = -a * (t - s) by ring]
              ring
          _ = _ := by rw [hCη]; ring
      rw [intervalIntegral.integral_const_mul] at h1
      have h3 : ‖x t‖ ≤ C * Real.exp (-a * (t - t₀)) * ‖x t₀‖ +
          (a / 2) * Real.exp (-a * (t - t₀)) * ∫ s in t₀..t, Real.exp (a * (s - t₀)) * ‖x s‖ := by
        rw [hduh t htJ]
        refine (norm_add_le _ _).trans (add_le_add ?_ h1)
        exact ContinuousLinearMap.le_of_opNorm_le _ (hexp _ (by linarith [ht.1])) _
      have h4 : Real.exp (a * (t - t₀)) * Real.exp (-a * (t - t₀)) = 1 := by
        rw [← Real.exp_add, show a * (t - t₀) + -a * (t - t₀) = 0 by ring, Real.exp_zero]
      calc _ ≤ Real.exp (a * (t - t₀)) * (C * Real.exp (-a * (t - t₀)) * ‖x t₀‖ +
            (a / 2) * Real.exp (-a * (t - t₀)) * ∫ s in t₀..t, Real.exp (a * (s - t₀)) * ‖x s‖) := by gcongr
        _ = (Real.exp (a * (t - t₀)) * Real.exp (-a * (t - t₀))) * (C * ‖x t₀‖ +
            (a / 2) * ∫ s in t₀..t, Real.exp (a * (s - t₀)) * ‖x s‖) := by ring
        _ = _ := by rw [h4, one_mul]
  have h5 : Real.exp (-a * (T - t₀)) * Real.exp (a * (T - t₀)) = 1 := by
    rw [← Real.exp_add, show -a * (T - t₀) + a * (T - t₀) = 0 by ring, Real.exp_zero]
  calc ‖x T‖ = Real.exp (-a * (T - t₀)) * (Real.exp (a * (T - t₀)) * ‖x T‖) := by
        rw [← mul_assoc, h5, one_mul]
    _ ≤ Real.exp (-a * (T - t₀)) * (C * ‖x t₀‖ * Real.exp (a / 2 * (T - t₀))) := by gcongr
    _ = C * (Real.exp (-a * (T - t₀)) * Real.exp (a / 2 * (T - t₀))) * ‖x t₀‖ := by ring
    _ = _ := by rw [← Real.exp_add]; congr 3; ring

/-- A map of class `C¹` with zero derivative at the origin that vanishes for `x = 0` is at most `η ‖x‖` near the origin. -/
lemma remainder {G : Type*} [NormedAddCommGroup G] [NormedSpace ℝ G] {X : E × F → G} {Ω : Set (E × F)} (hΩ : IsOpen Ω)
    (h0 : (0 : E × F) ∈ Ω) (hX : ContDiffOn ℝ 1 X Ω) (hX' : fderiv ℝ X 0 = 0) (hXy : ∀ y, ((0 : E), y) ∈ Ω → X (0, y) = 0)
    {η : ℝ} (hη : 0 < η) : ∃ r > 0, ∀ p ∈ ball (0 : E × F) r, ‖X p‖ ≤ η * ‖p.1‖ := by
  have hc : ContinuousAt (fderiv ℝ X) 0 :=
    (hX.continuousOn_fderiv_of_isOpen hΩ le_rfl).continuousAt (hΩ.mem_nhds h0)
  have h1 : ∀ᶠ p in 𝓝 (0 : E × F), ‖fderiv ℝ X p‖ < η := by
    refine hc.norm.eventually (gt_mem_nhds ?_)
    simpa [hX'] using hη
  obtain ⟨r, hr, hball⟩ := Metric.eventually_nhds_iff_ball.1 (h1.and (hΩ.mem_nhds h0))
  refine ⟨r, hr, fun p hp => ?_⟩
  have hp' : ((0 : E), p.2) ∈ ball (0 : E × F) r := by
    rw [mem_ball_zero_iff] at hp ⊢
    refine lt_of_le_of_lt ?_ hp
    rw [Prod.norm_def, norm_zero, max_eq_right (norm_nonneg _)]; exact norm_snd_le p
  have h2 := (convex_ball (0 : E × F) r).norm_image_sub_le_of_norm_fderiv_le (𝕜 := ℝ) (f := X) (C := η)
    (fun q hq => (hX.contDiffAt (hΩ.mem_nhds (hball q hq).2)).differentiableAt one_ne_zero)
    (fun q hq => (hball q hq).1.le) hp' hp
  rw [hXy _ (hball _ hp').2, sub_zero] at h2
  refine h2.trans_eq ?_
  have : p - ((0 : E), p.2) = (p.1, 0) := by ext <;> simp
  rw [this, Prod.norm_def, norm_zero, max_eq_left (norm_nonneg _)]

/-- Q6707093, **Lyapunov-Malkin theorem**: consider `x' = A x + X (x, y)`, `y' = Y (x, y)` where all eigenvalues of `A`
(complex roots of its characteristic polynomial) have negative real part, and `X`, `Y` are of class `C¹` near the origin,
have zero derivative there and vanish for `x = 0`. Then the zero solution is stable, asymptotically (even exponentially) stable
with respect to `x`, and along every solution that starts close to the origin `x t → 0` and `y t` converges. -/
theorem lyapunov_malkin {A : E →L[ℝ] E} (hspec : ∀ μ : ℂ, Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0 → μ.re < 0)
    {Ω : Set (E × F)} (hΩ : IsOpen Ω) (h0 : (0 : E × F) ∈ Ω) {X : E × F → E} {Y : E × F → F}
    (hX : ContDiffOn ℝ 1 X Ω) (hY : ContDiffOn ℝ 1 Y Ω) (hX' : fderiv ℝ X 0 = 0) (hY' : fderiv ℝ Y 0 = 0)
    (hXy : ∀ y, ((0 : E), y) ∈ Ω → X (0, y) = 0) (hYy : ∀ y, ((0 : E), y) ∈ Ω → Y (0, y) = 0) :
    ∃ δ > 0, ∃ C > 0, ∃ a > 0, ∀ t₀ p J γ, ‖p‖ < δ → AMax (fun q => (A q.1 + X q, Y q)) Ω t₀ p J γ →
      Ici t₀ ⊆ J ∧ (∀ t, t₀ ≤ t → ‖γ t‖ ≤ C * ‖p‖) ∧
      (∀ t, t₀ ≤ t → ‖(γ t).1‖ ≤ C * Real.exp (-a * (t - t₀)) * ‖p.1‖) ∧
      Tendsto (fun t => (γ t).1) atTop (𝓝 0) ∧ ∃ c : F, Tendsto (fun t => (γ t).2) atTop (𝓝 c) := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  haveI : CompleteSpace F := FiniteDimensional.complete ℝ F
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  haveI : ProperSpace F := FiniteDimensional.proper ℝ F
  obtain ⟨C₀, a, hC₀, ha, hexp₀⟩ := exp_decay A hspec
  set C := max C₀ 1 with hCdef
  have hC1 : 1 ≤ C := le_max_right _ _
  have hC : 0 < C := by linarith
  have hexp : ∀ t : ℝ, 0 ≤ t → ‖exp (t • A)‖ ≤ C * Real.exp (-a * t) := fun t ht =>
    (hexp₀ t ht).trans (by gcongr; exact le_max_left _ _)
  set η := a / (2 * C) with hη
  have hη0 : 0 < η := by positivity
  have hCη : C * η = a / 2 := by rw [hη]; field_simp
  obtain ⟨r₁, hr₁, hXr⟩ := remainder hΩ h0 hX hX' hXy hη0
  obtain ⟨r₃, hr₃, hYr⟩ := remainder hΩ h0 hY hY' hYy hη0
  obtain ⟨r₂, hr₂, hball⟩ := Metric.isOpen_iff.1 hΩ 0 h0
  set r := min r₁ (min r₂ r₃) / 2 with hr
  have hr0 : 0 < r := by positivity
  have hm1 : min r₁ (min r₂ r₃) ≤ r₁ := min_le_left _ _
  have hm2 : min r₁ (min r₂ r₃) ≤ r₂ := (min_le_right _ _).trans (min_le_left _ _)
  have hm3 : min r₁ (min r₂ r₃) ≤ r₃ := (min_le_right _ _).trans (min_le_right _ _)
  have hf : Field (fun _ => fun q : E × F => (A q.1 + X q, Y q)) (univ ×ˢ Ω) := field_of_contDiffOn hΩ
    (((A.contDiff.comp contDiff_fst).contDiffOn.add hX).prodMk hY)
  refine ⟨r / (C + 1), by positivity, C + 1, by positivity, a / 2, by positivity, fun t₀ p J γ hp h => ?_⟩
  have hp' : (C + 1) * ‖p‖ < r := by rw [lt_div_iff₀ (by positivity)] at hp; linarith
  have hp1 : ‖p.1‖ ≤ ‖p‖ := norm_fst_le p
  have hp2 : ‖p.2‖ ≤ ‖p‖ := norm_snd_le p
  have hγc : ContinuousOn γ J := fun t ht => (h.1.continuousAt ht).continuousWithinAt
  have hγΩ : MapsTo γ J Ω := fun t ht => (h.1.graph t ht).2
  have hx : ∀ t ∈ J, HasDerivAt (fun t => (γ t).1) (A (γ t).1 + X (γ t)) t := fun t ht => (h.1.deriv t ht).fst
  have hy : ∀ t ∈ J, HasDerivAt (fun t => (γ t).2) (Y (γ t)) t := fun t ht => (h.1.deriv t ht).snd
  have hYc : ContinuousOn (fun t => Y (γ t)) J := hY.continuousOn.comp hγc hγΩ
  -- the integral of the exponential bound
  have hprim : ∀ s : ℝ, HasDerivAt (fun s => -(‖p.1‖ * Real.exp (-(a / 2) * (s - t₀))))
      ((a / 2) * Real.exp (-(a / 2) * (s - t₀)) * ‖p.1‖) s := fun s => by
    have h1 : HasDerivAt (fun s : ℝ => -(a / 2) * (s - t₀)) (-(a / 2)) s := by
      simpa using ((hasDerivAt_id s).sub_const t₀).const_mul (-(a / 2))
    exact ((h1.exp.const_mul ‖p.1‖).neg).congr_deriv (by ring)
  -- the estimates, as long as the solution stays in the ball of radius `r`
  have hest : ∀ T ∈ J, t₀ ≤ T → (∀ t ∈ Icc t₀ T, ‖γ t‖ ≤ r) →
      ‖(γ T).1‖ ≤ C * Real.exp (-(a / 2) * (T - t₀)) * ‖p.1‖ ∧
      ‖Y (γ T)‖ ≤ (a / 2) * Real.exp (-(a / 2) * (T - t₀)) * ‖p.1‖ := by
    intro T hT hT0 hstay
    have h1 := decay hC ha hη0 hCη hexp h.1.isOpen h.1.conn h.1.mem (hX.continuousOn.comp hγc hγΩ) hx hT hT0
      fun t ht => hXr (γ t) (by rw [mem_ball_zero_iff]; exact (hstay t ht).trans_lt (by linarith))
    rw [h.1.init] at h1
    refine ⟨h1, (hYr (γ T) (by
      rw [mem_ball_zero_iff]; exact (hstay T (right_mem_Icc.2 hT0)).trans_lt (by linarith))).trans ?_⟩
    calc η * ‖(γ T).1‖ ≤ η * (C * Real.exp (-(a / 2) * (T - t₀)) * ‖p.1‖) := mul_le_mul_of_nonneg_left h1 hη0.le
      _ = (C * η) * Real.exp (-(a / 2) * (T - t₀)) * ‖p.1‖ := by ring
      _ = _ := by rw [hCη]
  have hestn : ∀ T ∈ J, t₀ ≤ T → (∀ t ∈ Icc t₀ T, ‖γ t‖ ≤ r) → ‖γ T‖ ≤ (C + 1) * ‖p‖ := by
    intro T hT hT0 hstay
    have hsub : Icc t₀ T ⊆ J := h.1.conn.out h.1.mem hT
    have h1 := (hest T hT hT0 hstay).1
    have h2 : Real.exp (-(a / 2) * (T - t₀)) ≤ 1 := by rw [Real.exp_le_one_iff]; nlinarith
    have h3 : ‖(γ T).1‖ ≤ C * ‖p.1‖ := h1.trans (by
      calc _ ≤ C * 1 * ‖p.1‖ := by gcongr
        _ = _ := by ring)
    have h4 : ‖(γ T).2 - p.2‖ ≤ ‖p.1‖ := by
      have hI : uIcc t₀ T ⊆ J := by rwa [uIcc_of_le hT0]
      have h5 := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t ht => hy t (hI ht)) (hYc.mono hI).intervalIntegrable
      rw [h.1.init] at h5
      have hci : Continuous fun s : ℝ => (a / 2) * Real.exp (-(a / 2) * (s - t₀)) * ‖p.1‖ := by fun_prop
      have h6 := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun s (_ : s ∈ uIcc t₀ T) => hprim s)
        (hci.intervalIntegrable _ _)
      rw [← h5]
      refine (intervalIntegral.norm_integral_le_of_norm_le hT0 ?_ (hci.intervalIntegrable _ _)).trans ?_
      · exact Eventually.of_forall fun s hs => (hest s (hsub ⟨hs.1.le, hs.2⟩) hs.1.le fun t ht =>
          hstay t ⟨ht.1, ht.2.trans hs.2⟩).2
      · rw [h6, sub_self, mul_zero, Real.exp_zero, mul_one]
        have : 0 ≤ ‖p.1‖ * Real.exp (-(a / 2) * (T - t₀)) := by positivity
        linarith
    have h5 : ‖(γ T).2‖ ≤ ‖p.1‖ + ‖p.2‖ := by
      calc ‖(γ T).2‖ = ‖((γ T).2 - p.2) + p.2‖ := by rw [sub_add_cancel]
        _ ≤ _ := (norm_add_le _ _).trans (by gcongr)
    rw [Prod.norm_def]
    refine max_le (h3.trans ?_) (h5.trans ?_) <;> nlinarith [norm_nonneg p, norm_nonneg p.1]
  -- the solution never reaches the sphere of radius `r`
  have hlt : ∀ T ∈ J, t₀ ≤ T → ‖γ T‖ < r := by
    intro T hT hT0
    by_contra hcon
    push Not at hcon
    have hsub : Icc t₀ T ⊆ J := h.1.conn.out h.1.mem hT
    have hn : ContinuousOn (fun t => ‖γ t‖) (Icc t₀ T) := (hγc.mono hsub).norm
    have hstart : ‖γ t₀‖ < r := by
      rw [h.1.init]; nlinarith [norm_nonneg p]
    set S := {t | t ∈ Icc t₀ T ∧ ‖γ t‖ = r}
    have hSc : IsCompact S := by
      have := hn.preimage_isClosed_of_isClosed isClosed_Icc (isClosed_singleton (x := r))
      exact isCompact_Icc.of_isClosed_subset this fun t ht => ht.1
    have hSne : S.Nonempty := by
      obtain ⟨s, hs, hsr⟩ := intermediate_value_Icc hT0 hn ⟨hstart.le, hcon⟩
      exact ⟨s, hs, hsr⟩
    obtain ⟨s, ⟨hs, hsr⟩, hmin⟩ := hSc.exists_isLeast hSne
    have hbefore : ∀ t ∈ Icc t₀ s, ‖γ t‖ ≤ r := by
      intro t ht
      by_contra hgt
      push Not at hgt
      obtain ⟨u, hu, hur⟩ := intermediate_value_Icc ht.1
        (hn.mono (Icc_subset_Icc_right (ht.2.trans hs.2))) ⟨hstart.le, hgt.le⟩
      have h1 : s ≤ u := hmin ⟨⟨hu.1, hu.2.trans (ht.2.trans hs.2)⟩, hur⟩
      have h2 : t = s := le_antisymm ht.2 (h1.trans hu.2)
      rw [h2, hsr] at hgt
      exact lt_irrefl _ hgt
    have h3 := hestn s (hsub hs) hs.1 hbefore
    rw [hsr] at h3
    linarith
  have hr2 : closedBall (0 : E × F) r ⊆ Ω := (closedBall_subset_ball (by linarith)).trans hball
  have hglob : Ici t₀ ⊆ J := global_of_compact hf h (isCompact_closedBall 0 r) hr2 fun t ht ht0 => by
    rw [mem_closedBall_zero_iff]; exact (hlt t ht ht0).le
  have hstay : ∀ T, ∀ t ∈ Icc t₀ T, ‖γ t‖ ≤ r := fun T t ht => (hlt t (hglob ht.1) ht.1).le
  have hdec : ∀ t, t₀ ≤ t → ‖(γ t).1‖ ≤ C * Real.exp (-(a / 2) * (t - t₀)) * ‖p.1‖ := fun t ht =>
    (hest t (hglob ht) ht (hstay t)).1
  refine ⟨hglob, fun t ht => hestn t (hglob ht) ht (hstay t), fun t ht => (hdec t ht).trans ?_, ?_, ?_⟩
  · have : 0 ≤ Real.exp (-(a / 2) * (t - t₀)) * ‖p.1‖ := by positivity
    nlinarith
  · have h1 : Tendsto (fun t : ℝ => C * Real.exp (-(a / 2) * (t - t₀)) * ‖p.1‖) atTop (𝓝 0) := by
      have h2 : Tendsto (fun t : ℝ => -(a / 2) * (t - t₀)) atTop atBot :=
        (tendsto_atTop_add_const_right _ (-t₀) tendsto_id).const_mul_atTop_of_neg (by linarith)
      simpa using ((Real.tendsto_exp_atBot.comp h2).const_mul C).mul_const ‖p.1‖
    exact squeeze_zero_norm' ((eventually_ge_atTop t₀).mono hdec) h1
  · have hint : IntegrableOn (fun t => Y (γ t)) (Ioi t₀) := by
      have h1 : IntegrableOn (fun s : ℝ => (a / 2) * Real.exp (-(a / 2) * (s - t₀)) * ‖p.1‖) (Ioi t₀) := by
        have h2 := (integrableOn_exp_mul_Ioi (show -(a / 2) < 0 by linarith) t₀).const_mul
          ((a / 2) * Real.exp ((a / 2) * t₀) * ‖p.1‖)
        refine h2.congr (Eventually.of_forall fun s => ?_)
        change a / 2 * Real.exp (a / 2 * t₀) * ‖p.1‖ * Real.exp (-(a / 2) * s) =
          a / 2 * Real.exp (-(a / 2) * (s - t₀)) * ‖p.1‖
        rw [show -(a / 2) * (s - t₀) = a / 2 * t₀ + -(a / 2) * s by ring, Real.exp_add]; ring
      refine h1.mono' ((hYc.mono ((Ioi_subset_Ici_self).trans hglob)).aestronglyMeasurable measurableSet_Ioi) ?_
      filter_upwards [ae_restrict_mem measurableSet_Ioi] with s hs
      have hs : t₀ < s := hs
      exact (hest s (hglob hs.le) hs.le (hstay s)).2
    have h1 := intervalIntegral_tendsto_integral_Ioi t₀ hint tendsto_id
    refine ⟨p.2 + ∫ t in Ioi t₀, Y (γ t), (h1.const_add p.2).congr' ?_⟩
    filter_upwards [eventually_ge_atTop t₀] with T hT
    have hI : uIcc t₀ T ⊆ J := by rw [uIcc_of_le hT]; exact Icc_subset_Ici_self.trans hglob
    have h5 := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t ht => hy t (hI ht)) (hYc.mono hI).intervalIntegrable
    rw [h.1.init] at h5
    change p.2 + ∫ t in t₀..T, Y (γ t) = _
    rw [h5]; abel

end Thousand.LyapunovMalkin
