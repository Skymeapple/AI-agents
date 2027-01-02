import Thousand.ComplexRouche
import Mathlib.Analysis.Complex.LocallyUniformLimit
import Mathlib.Tactic

/-!
# Hurwitz's theorem on zeros of limits of holomorphic functions
-/

open Set Filter Topology Metric Thousand.Rouche

namespace Thousand.Hurwitz

variable {G : Set ℂ} {F : ℕ → ℂ → ℂ} {f : ℂ → ℂ} {z₀ : ℂ}

theorem zerosIn_eq_of_only_zero {D : Set ℂ} (hz₀ : z₀ ∈ D) (h : ∀ z ∈ D, z ≠ z₀ → f z ≠ 0) :
    zerosIn f D = analyticOrderNatAt f z₀ := by
  have h0 : ∀ z : ℂ, z ≠ z₀ → (∑ᶠ _ : z ∈ D, analyticOrderNatAt f z) = 0 := by
    intro z hne
    by_cases hz : z ∈ D
    · by_contra hcon
      simp only [hz, finsum_true] at hcon
      exact h z hz hne (apply_eq_zero_of_analyticOrderNatAt_ne_zero hcon)
    · simp [hz]
  rw [zerosIn, finsum_eq_single _ z₀ h0]
  simp [hz₀]

/-- If `f` has no zero on the compact set `K`, then the functions `F k` have none for large `k`; they are
even closer to `f` than `|f|`. -/
theorem eventually_norm_sub_lt (hG : IsOpen G) (hF : ∀ k, DifferentiableOn ℂ (F k) G)
    (hlim : TendstoLocallyUniformlyOn F f atTop G) {K : Set ℂ} (hK : IsCompact K) (hKG : K ⊆ G)
    (h0 : ∀ z ∈ K, f z ≠ 0) : ∀ᶠ k in atTop, ∀ z ∈ K, ‖F k z - f z‖ < ‖f z‖ := by
  have hf : DifferentiableOn ℂ f G := hlim.differentiableOn (Eventually.of_forall hF) hG
  rcases K.eq_empty_or_nonempty with rfl | hne
  · simp
  obtain ⟨w, hw, hmin⟩ := hK.exists_isMinOn hne (hf.continuousOn.mono hKG).norm
  have h1 := (tendstoLocallyUniformlyOn_iff_forall_isCompact hG).1 hlim K hKG hK
  filter_upwards [Metric.tendstoUniformlyOn_iff.1 h1 _ (norm_pos_iff.2 (h0 w hw))] with k hk z hz
  have h2 := hk z hz
  rw [dist_comm, dist_eq_norm] at h2
  exact h2.trans_le (hmin hz)

/-- A holomorphic function on a disc without zeros on a smaller concentric circle has only finitely many zeros
inside that circle. -/
theorem finite_zeros {g : ℂ → ℂ} {ρ ρ₀ : ℝ} (hρ : 0 < ρ) (hρ' : ρ < ρ₀)
    (hg : DifferentiableOn ℂ g (ball z₀ ρ₀)) (h0 : ∀ z ∈ sphere z₀ ρ, g z ≠ 0) :
    {z ∈ ball z₀ ρ | g z = 0}.Finite := by
  by_contra hinf
  have hcl : closedBall z₀ ρ ⊆ ball z₀ ρ₀ := closedBall_subset_ball hρ'
  obtain ⟨x, hx, hacc⟩ := Set.Infinite.exists_accPt_of_subset_isCompact hinf (isCompact_closedBall z₀ ρ)
    fun z hz => ball_subset_closedBall hz.1
  have han : AnalyticOnNhd ℂ g (ball z₀ ρ₀) := fun z hz => hg.analyticAt (isOpen_ball.mem_nhds hz)
  have hz := han.eqOn_zero_of_preconnected_of_frequently_eq_zero (convex_ball _ _).isPreconnected (hcl hx)
    ((accPt_iff_frequently_nhdsNE.1 hacc).mono fun z hz => hz.2)
  obtain ⟨y, hy⟩ := NormedSpace.sphere_nonempty (x := z₀).2 hρ.le
  exact h0 y hy (hz (hcl (sphere_subset_closedBall hy)))

/-- Q1136043, **Hurwitz's theorem**: let `F k` be holomorphic functions on the connected open set `G` which
converge, uniformly on compact subsets of `G`, to a function `f` that is not identically zero on `G`. If
`f` has a zero of order `m` at `z₀ ∈ G`, then for every small enough `ρ > 0` and all sufficiently large
`k` (depending on `ρ`), `F k` has only finitely many zeros in the disc `|z - z₀| < ρ`, and precisely `m`
of them counted with multiplicity (in particular none if `m = 0`). Furthermore these zeros converge to `z₀`: for each `ε > 0` all of them satisfy
`|z - z₀| < ε` once `k` is large. -/
theorem hurwitz (hG : IsOpen G) (hGc : IsPreconnected G) (hF : ∀ k, DifferentiableOn ℂ (F k) G)
    (hlim : TendstoLocallyUniformlyOn F f atTop G) (hne : ∃ z ∈ G, f z ≠ 0) (hz₀ : z₀ ∈ G) {m : ℕ}
    (hm : analyticOrderAt f z₀ = m) :
    ∃ ρ₀ > 0, ball z₀ ρ₀ ⊆ G ∧ ∀ ρ, 0 < ρ → ρ < ρ₀ →
      (∀ᶠ k in atTop, {z ∈ ball z₀ ρ | F k z = 0}.Finite ∧ zerosIn (F k) (ball z₀ ρ) = m ∧
        (m = 0 → ∀ z ∈ ball z₀ ρ, F k z ≠ 0)) ∧
      ∀ ε > 0, ∀ᶠ k in atTop, ∀ z ∈ ball z₀ ρ, F k z = 0 → dist z z₀ < ε := by
  have hf : DifferentiableOn ℂ f G := hlim.differentiableOn (Eventually.of_forall hF) hG
  have han : AnalyticOnNhd ℂ f G := fun z hz => hf.analyticAt (hG.mem_nhds hz)
  have hev : ∀ᶠ z in 𝓝[≠] z₀, f z ≠ 0 := by
    refine (han z₀ hz₀).eventually_eq_zero_or_eventually_ne_zero.resolve_left fun h => ?_
    obtain ⟨z, hz, hfz⟩ := hne
    exact hfz (han.eqOn_zero_of_preconnected_of_eventuallyEq_zero hGc hz₀ h hz)
  obtain ⟨ρ₀, hρ₀, hball⟩ := Metric.eventually_nhds_iff_ball.1
    ((eventually_nhdsWithin_iff.1 hev).and (hG.mem_nhds hz₀))
  refine ⟨ρ₀, hρ₀, fun z hz => (hball z hz).2, fun ρ hρ hρ' => ⟨?_, fun ε hε => ?_⟩⟩
  · have hcl : closedBall z₀ ρ ⊆ ball z₀ ρ₀ := closedBall_subset_ball hρ'
    have h1 := eventually_norm_sub_lt hG hF hlim (isCompact_sphere z₀ ρ)
      (fun z hz => (hball z (hcl (sphere_subset_closedBall hz))).2)
      (fun z hz => (hball z (hcl (sphere_subset_closedBall hz))).1 (ne_of_mem_sphere hz hρ.ne'))
    have h2 : m = 0 → ∀ᶠ k in atTop, ∀ z ∈ closedBall z₀ ρ, ‖F k z - f z‖ < ‖f z‖ := fun hm0 =>
      eventually_norm_sub_lt hG hF hlim (isCompact_closedBall z₀ ρ) (fun z hz => (hball z (hcl hz)).2)
        fun z hz => by
          by_cases h : z = z₀
          · subst h; exact (han z hz₀).analyticOrderAt_eq_zero.1 (by simpa [hm0] using hm)
          · exact (hball z (hcl hz)).1 h
    filter_upwards [h1, eventually_imp_distrib_left.2 h2] with k hk hk0
    refine ⟨finite_zeros hρ hρ' ((hF k).mono fun z hz => (hball z hz).2) ?_,
      ?_, fun hm0 z hz h => ?_⟩
    · intro z hz h
      simpa [h] using hk z hz
    swap
    · simpa [h] using hk0 hm0 z (ball_subset_closedBall hz)
    rw [rouche_ball hρ hG (fun z hz => (hball z (hcl hz)).2) (hF k) hf
        fun z hz => (hk z hz).trans_le (le_add_of_nonneg_left (norm_nonneg _)),
      zerosIn_eq_of_only_zero (mem_ball_self hρ)
        fun z hz hz' => (hball z (hcl (ball_subset_closedBall hz))).1 hz',
      analyticOrderNatAt, hm, ENat.toNat_natCast]
  · have hcl : closedBall z₀ ρ \ ball z₀ ε ⊆ ball z₀ ρ₀ :=
      sdiff_subset.trans (closedBall_subset_ball hρ')
    have h1 := eventually_norm_sub_lt hG hF hlim ((isCompact_closedBall z₀ ρ).diff isOpen_ball)
      (fun z hz => (hball z (hcl hz)).2)
      (fun z hz => (hball z (hcl hz)).1 fun h => hz.2 (h ▸ mem_ball_self hε))
    filter_upwards [h1] with k hk z hz hz0
    by_contra hcon
    have := hk z ⟨ball_subset_closedBall hz, hcon⟩
    simp [hz0] at this

/-- Q1136043, **Hurwitz's theorem**, nonvanishing form: a locally uniform limit of holomorphic functions
without zeros on a connected open set has no zeros either, or it is identically zero. -/
theorem hurwitz_nonvanishing (hG : IsOpen G) (hGc : IsPreconnected G)
    (hF : ∀ k, DifferentiableOn ℂ (F k) G) (hlim : TendstoLocallyUniformlyOn F f atTop G)
    (h0 : ∀ k, ∀ z ∈ G, F k z ≠ 0) : (∀ z ∈ G, f z ≠ 0) ∨ ∀ z ∈ G, f z = 0 := by
  by_contra! hcon
  obtain ⟨⟨z₀, hz₀, hfz₀⟩, hne⟩ := hcon
  have hf : DifferentiableOn ℂ f G := hlim.differentiableOn (Eventually.of_forall hF) hG
  have han : AnalyticOnNhd ℂ f G := fun z hz => hf.analyticAt (hG.mem_nhds hz)
  have htop : analyticOrderAt f z₀ ≠ ⊤ := fun h => by
    obtain ⟨z, hz, hfz⟩ := hne
    exact hfz (han.eqOn_zero_of_preconnected_of_eventuallyEq_zero hGc hz₀ (analyticOrderAt_eq_top.1 h) hz)
  obtain ⟨ρ₀, hρ₀, hsub, h⟩ := hurwitz hG hGc hF hlim hne hz₀ (Nat.cast_analyticOrderNatAt htop).symm
  obtain ⟨k, hk⟩ := (h (ρ₀ / 2) (by linarith) (by linarith)).1.exists
  have h1 : zerosIn (F k) (ball z₀ (ρ₀ / 2)) = 0 := by
    refine finsum_mem_eq_zero_of_forall_eq_zero fun z hz => ?_
    by_contra hcon
    exact h0 k z (hsub (ball_subset_ball (by linarith) hz))
      (apply_eq_zero_of_analyticOrderNatAt_ne_zero hcon)
  rw [h1] at hk
  replace hk := hk.2.1
  have h2 := Nat.cast_analyticOrderNatAt htop
  rw [← hk] at h2
  exact (han z₀ hz₀).analyticOrderAt_eq_zero.1 h2.symm hfz₀

end Thousand.Hurwitz
