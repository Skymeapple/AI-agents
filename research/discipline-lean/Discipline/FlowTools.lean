import Undergrad.ODEAutonomous

/-! # Tools for autonomous differential equations on `[0, ∞)`

`IsSol f x` says that `x` solves `x' = f x` on `[0, ∞)`, with the one-sided derivative at `0`. -/

namespace Discipline.Flow

open Set Filter Topology Undergrad.ODE

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- `x` solves `x' = f x` on `[0, ∞)`. -/
def IsSol (f : E → E) (x : ℝ → E) : Prop :=
  ∀ t, 0 ≤ t → HasDerivWithinAt x (f (x t)) (Ici 0) t

theorem IsSol.continuousOn {f : E → E} {x : ℝ → E} (h : IsSol f x) : ContinuousOn x (Ici 0) :=
  fun t ht => (h t ht).continuousWithinAt

theorem IsSol.hasDerivAt {f : E → E} {x : ℝ → E} (h : IsSol f x) {t : ℝ} (ht : 0 < t) :
    HasDerivAt x (f (x t)) t := (h t ht.le).hasDerivAt (Ici_mem_nhds ht)

/-- Two solutions of `x' = f x` with `f` of class `C¹` and the same initial value agree. -/
theorem IsSol.unique [FiniteDimensional ℝ E] {f : E → E} (hf : ContDiff ℝ 1 f) {x y : ℝ → E}
    (hx : IsSol f x) (hy : IsSol f y) (h0 : x 0 = y 0) : ∀ t, 0 ≤ t → x t = y t := by
  intro T hT
  have cx := hx.continuousOn.mono (Icc_subset_Ici_self : Icc 0 T ⊆ Ici 0)
  have cy := hy.continuousOn.mono (Icc_subset_Ici_self : Icc 0 T ⊆ Ici 0)
  obtain ⟨R, hR⟩ := (isCompact_Icc.image_of_continuousOn cx).isBounded.subset_closedBall 0
  obtain ⟨R', hR'⟩ := (isCompact_Icc.image_of_continuousOn cy).isBounded.subset_closedBall 0
  obtain ⟨K, hK⟩ := hf.contDiffOn.exists_lipschitzOnWith one_ne_zero
    (convex_closedBall (0 : E) (max R R')) (isCompact_closedBall _ _)
  refine ODE_solution_unique_of_mem_Icc_right (v := fun _ => f)
    (s := fun _ => Metric.closedBall (0 : E) (max R R')) (K := K) (fun _ _ => hK) cx
    (fun t ht => (hx t ht.1).mono (Ici_subset_Ici.2 ht.1)) (fun t ht => ?_) cy
    (fun t ht => (hy t ht.1).mono (Ici_subset_Ici.2 ht.1)) (fun t ht => ?_) h0 ⟨hT, le_rfl⟩
  · exact Metric.closedBall_subset_closedBall (le_max_left _ _)
      (hR (mem_image_of_mem x (Ico_subset_Icc_self ht)))
  · exact Metric.closedBall_subset_closedBall (le_max_right _ _)
      (hR' (mem_image_of_mem y (Ico_subset_Icc_self ht)))

/-- Global existence from an a priori bound: if each solution on an interval `[0, b)` or beyond,
started at `x₀`, stays in a compact set `C`, then there is a solution on `[0, ∞)`. -/
theorem exists_isSol [FiniteDimensional ℝ E] {f : E → E} (hf : ContDiff ℝ 1 f) (x₀ : E) {C : Set E}
    (hC : IsCompact C)
    (h : ∀ b > 0, ∀ x : ℝ → E, x 0 = x₀ → (∀ t ∈ Ico 0 b, HasDerivAt x (f (x t)) t) →
      ∀ t ∈ Ico 0 b, x t ∈ C) : ∃ x, x 0 = x₀ ∧ IsSol f x := by
  have hF : Field (fun _ => f) (univ ×ˢ (univ : Set E)) :=
    Field.of_contDiffOn isOpen_univ hf.contDiffOn
  obtain ⟨J, γ, hm⟩ := exists_maximal hF (t₀ := 0) (x₀ := x₀) (by simp)
  have hJ : Ici (0 : ℝ) ⊆ J := global_of_compact hF hm hC (subset_univ _) fun t ht h0 => by
    obtain ⟨ε, hε, hsub⟩ := Metric.isOpen_iff.1 hm.1.isOpen t ht
    refine h (t + ε) (by linarith) γ hm.1.init (fun s hs => hm.1.deriv s ?_) t ⟨h0, by linarith⟩
    rcases le_total s t with hst | hst
    · exact hm.1.conn.out hm.1.mem ht ⟨hs.1, hst⟩
    · exact hsub (by rw [Metric.mem_ball, Real.dist_eq, abs_of_nonneg (by linarith)]; linarith [hs.2])
  exact ⟨γ, hm.1.init, fun t ht => (hm.1.deriv t (hJ ht)).hasDerivWithinAt⟩

/-- A component with `x' = x g` keeps its sign: `x t = x 0 * exp (∫ g)` in the form needed here. -/
theorem exp_form {b : ℝ} {x g : ℝ → ℝ} (hg : ContinuousOn g (Icc 0 b))
    (hx : ∀ t ∈ Icc 0 b, HasDerivWithinAt x (x t * g t) (Icc 0 b) t) :
    ∀ t ∈ Icc 0 b, ∃ c, x t = x 0 * Real.exp c := by
  intro t ht
  rcases ht.1.eq_or_lt with rfl | h0
  · exact ⟨0, by simp⟩
  have hsub : Icc 0 t ⊆ Icc 0 b := Icc_subset_Icc_right ht.2
  refine ⟨∫ s in (0 : ℝ)..t, g s, ?_⟩
  have hc : ContinuousOn (fun s => ∫ u in (0 : ℝ)..s, g u) (Icc 0 t) :=
    intervalIntegral.continuousOn_primitive_interval
      ((hg.mono hsub).integrableOn_Icc.congr_set_ae (by rw [uIcc_of_le h0.le])) |>.mono
      (by rw [uIcc_of_le h0.le])
  have key : ∀ s ∈ Icc 0 t, x s * Real.exp (-∫ u in (0 : ℝ)..s, g u) =
      x 0 * Real.exp (-∫ u in (0 : ℝ)..0, g u) := by
    apply constant_of_has_deriv_right_zero
    · exact (fun s hs => ((hx s (hsub hs)).continuousWithinAt.mono hsub)) |> fun h =>
        ContinuousOn.mul h (Real.continuous_exp.comp_continuousOn hc.neg)
    · intro s hs
      have hsb : s ∈ Icc 0 b := hsub (Ico_subset_Icc_self hs)
      have hnb : Icc 0 b ∈ 𝓝[≥] s :=
        mem_of_superset (Icc_mem_nhdsGE (hs.2.trans_le ht.2)) (Icc_subset_Icc_left hs.1)
      have h1 : HasDerivWithinAt x (x s * g s) (Ici s) s := (hx s hsb).mono_of_mem_nhdsWithin hnb
      have hgs : ContinuousWithinAt g (Ici s) s := (hg s hsb).mono_of_mem_nhdsWithin hnb
      have h2 : HasDerivWithinAt (fun s => ∫ u in (0 : ℝ)..s, g u) (g s) (Ici s) s := by
        refine intervalIntegral.integral_hasDerivWithinAt_right
          ((hg.mono (Icc_subset_Icc_right hsb.2)).intervalIntegrable_of_Icc hs.1) (t := Ioi s) ?_
          (hgs.mono Ioi_subset_Ici_self)
        exact ⟨Icc s b, mem_of_superset (Ioc_mem_nhdsGT (hs.2.trans_le ht.2)) Ioc_subset_Icc_self,
          (hg.mono (Icc_subset_Icc_left hs.1)).aestronglyMeasurable measurableSet_Icc⟩
      have := h1.mul h2.neg.exp
      convert this using 1
      ring
  have := key t ⟨h0.le, le_rfl⟩
  simp only [intervalIntegral.integral_same, neg_zero, Real.exp_zero, mul_one] at this
  rw [← this, mul_assoc, ← Real.exp_add]; simp

/-- On `[0, ∞)`, a component with `x' = x g` and positive initial value stays positive. -/
theorem pos_of_exp_form {x g : ℝ → ℝ} (hg : ContinuousOn g (Ici 0))
    (hx : ∀ t, 0 ≤ t → HasDerivWithinAt x (x t * g t) (Ici 0) t) (h0 : 0 < x 0) :
    ∀ t, 0 ≤ t → 0 < x t := fun t ht => by
  obtain ⟨c, hc⟩ := exp_form (b := t) (hg.mono Icc_subset_Ici_self)
    (fun s hs => (hx s hs.1).mono Icc_subset_Ici_self) t ⟨ht, le_rfl⟩
  rw [hc]; positivity

/-- A barrier: if `z' ≥ δ > 0` whenever `z < m` (for `t ≥ T`), then `z ≥ m` from some time on. -/
theorem eventually_ge {z z' : ℝ → ℝ} {T m δ : ℝ} (hδ : 0 < δ) (hz : ∀ t ≥ T, HasDerivAt z (z' t) t)
    (h : ∀ t ≥ T, z t < m → δ ≤ z' t) : ∀ᶠ t in atTop, m ≤ z t := by
  have hc : ContinuousOn z (Ici T) := fun t ht => (hz t ht).continuousAt.continuousWithinAt
  -- growth while below the barrier
  have grow : ∀ a ≥ T, ∀ b ≥ a, (∀ s ∈ Ioo a b, z s < m) → z a + δ * (b - a) ≤ z b := by
    intro a ha b hab hlow
    have := (convex_Icc a b).mul_sub_le_image_sub_of_le_deriv (f := z) (C := δ)
      (hc.mono fun s hs => ha.le.trans hs.1)
      (fun s hs => (hz s (ha.le.trans (interior_subset hs).1)).differentiableAt.differentiableWithinAt)
      (fun s hs => by
        rw [interior_Icc] at hs
        rw [(hz s (ha.le.trans hs.1.le)).deriv]
        exact h s (ha.le.trans hs.1.le) (hlow s hs))
      a ⟨le_rfl, hab⟩ b ⟨hab, le_rfl⟩ hab
    linarith
  obtain ⟨t₁, ht₁, hm⟩ : ∃ t₁ ≥ T, m ≤ z t₁ := by
    by_contra hcon
    push Not at hcon
    have h1 := hcon T le_rfl
    have hb : T + (m - z T) / δ ≥ T := by have := div_pos (sub_pos.2 h1) hδ; linarith
    have h2 := grow T le_rfl _ hb fun s hs => hcon s hs.1.le
    have h3 := hcon _ hb
    have : δ * (T + (m - z T) / δ - T) = m - z T := by field_simp; ring
    linarith
  filter_upwards [eventually_ge_atTop t₁] with t ht
  by_contra hlt
  push Not at hlt
  -- last time at which `z ≥ m`
  have hcI : ContinuousOn z (Icc t₁ t) := hc.mono fun s hs => ht₁.le.trans hs.1
  have hcl : IsClosed (Icc t₁ t ∩ z ⁻¹' Ici m) := hcI.preimage_isClosed_of_isClosed isClosed_Icc isClosed_Ici
  have hcomp : IsCompact (Icc t₁ t ∩ z ⁻¹' Ici m) := isCompact_Icc.of_isClosed_subset hcl inter_subset_left
  obtain ⟨s, hs, hmax⟩ := hcomp.exists_isGreatest ⟨t₁, ⟨le_rfl, ht⟩, hm⟩
  have := grow s (ht₁.le.trans hs.1.1) t hs.1.2 fun u hu => by
    by_contra hu'
    push Not at hu'
    exact absurd (hmax ⟨⟨hs.1.1.trans hu.1.le, hu.2.le⟩, hu'⟩) (not_le.2 hu.1)
  have h5 := hs.2
  simp only [mem_preimage, mem_Ici] at h5
  nlinarith [mul_nonneg hδ.le (sub_nonneg.2 hs.1.2)]

/-- If `z' ≥ δ > 0` from some time on then `z → ∞`. -/
theorem tendsto_atTop_of_deriv_ge {z z' : ℝ → ℝ} {T δ : ℝ} (hδ : 0 < δ)
    (hz : ∀ t ≥ T, HasDerivAt z (z' t) t) (h : ∀ t ≥ T, δ ≤ z' t) : Tendsto z atTop atTop :=
  tendsto_atTop.2 fun _ => eventually_ge hδ hz fun t ht _ => h t ht

/-- If `z` converges and `z'` converges then `z' → 0`. -/
theorem deriv_limit_zero {z z' : ℝ → ℝ} {T L l : ℝ} (hz : ∀ t ≥ T, HasDerivAt z (z' t) t)
    (hl : Tendsto z atTop (𝓝 l)) (hL : Tendsto z' atTop (𝓝 L)) : L = 0 := by
  rcases lt_trichotomy L 0 with h | h | h
  · obtain ⟨S, hS⟩ := eventually_atTop.1 (hL.eventually (gt_mem_nhds (show L < L / 2 by linarith)))
    have := tendsto_atTop_of_deriv_ge (z := fun t => -z t) (z' := fun t => -z' t) (T := max S T)
      (δ := -L / 2) (by linarith) (fun t ht => (hz t ((le_max_right _ _).trans ht)).neg)
      (fun t ht => by have := hS t ((le_max_left _ _).trans ht); linarith)
    exact (not_tendsto_nhds_of_tendsto_atTop this _ hl.neg).elim
  · exact h
  · obtain ⟨S, hS⟩ := eventually_atTop.1 (hL.eventually (lt_mem_nhds (show L / 2 < L by linarith)))
    have := tendsto_atTop_of_deriv_ge (z := z) (z' := z') (T := max S T)
      (δ := L / 2) (by linarith) (fun t ht => hz t ((le_max_right _ _).trans ht))
      (fun t ht => (hS t ((le_max_left _ _).trans ht)).le)
    exact (not_tendsto_nhds_of_tendsto_atTop this _ hl).elim

/-- A bounded function whose derivative has a constant sign from time `T` on converges, and stays on one
side of its limit. -/
theorem exists_limit {z z' : ℝ → ℝ} {T B : ℝ} (hz : ∀ t ≥ T, HasDerivAt z (z' t) t)
    (hB : ∀ t ≥ T, |z t| ≤ B) (h : (∀ t ≥ T, 0 ≤ z' t) ∨ ∀ t ≥ T, z' t ≤ 0) :
    ∃ l, Tendsto z atTop (𝓝 l) ∧ ((∀ t ≥ T, z t ≤ l) ∨ ∀ t ≥ T, l ≤ z t) := by
  have up : ∀ z z' : ℝ → ℝ, (∀ t ≥ T, HasDerivAt z (z' t) t) → (∀ t ≥ T, |z t| ≤ B) →
      (∀ t ≥ T, 0 ≤ z' t) → ∃ l, Tendsto z atTop (𝓝 l) ∧ ∀ t ≥ T, z t ≤ l := by
    intro z z' hz hB h
    have hm : MonotoneOn z (Ici T) := monotoneOn_of_deriv_nonneg (convex_Ici T)
      (fun t ht => (hz t ht).continuousAt.continuousWithinAt)
      (fun t ht => (hz t (interior_subset ht)).differentiableAt.differentiableWithinAt)
      (fun t ht => by rw [(hz t (interior_subset ht)).deriv]; exact h t (interior_subset ht))
    have hm' : Monotone fun t => z (max t T) := fun s t hst =>
      hm (mem_Ici.2 (le_max_right s T)) (mem_Ici.2 (le_max_right t T)) (max_le_max_right T hst)
    have hb : BddAbove (range fun t => z (max t T)) :=
      ⟨B, by rintro _ ⟨t, rfl⟩; exact (abs_le.1 (hB _ (le_max_right _ _))).2⟩
    refine ⟨_, (tendsto_atTop_ciSup hm' hb).congr' ?_, fun t ht => ?_⟩
    · filter_upwards [eventually_ge_atTop T] with t ht using by rw [max_eq_left ht]
    · have := le_ciSup hb t
      simpa [max_eq_left (show T ≤ t from ht)] using this
  rcases h with h | h
  · obtain ⟨l, h1, h2⟩ := up z z' hz hB h
    exact ⟨l, h1, Or.inl h2⟩
  · obtain ⟨l, h1, h2⟩ := up (fun t => -z t) (fun t => -z' t) (fun t ht => (hz t ht).neg)
      (fun t ht => by rw [abs_neg]; exact hB t ht) (fun t ht => by linarith [h t ht])
    exact ⟨-l, by simpa using h1.neg, Or.inr fun t ht => by linarith [h2 t ht]⟩

/-- A maximal solution that stays in a compact subset of the domain is defined for all times. -/
theorem maximal_univ [CompleteSpace E] {f : E → E} {Ω : Set E} {t₀ : ℝ} {x₀ : E} {J : Set ℝ}
    {γ : ℝ → E} (hf : Field (fun _ => f) (univ ×ˢ Ω)) (h : AMax f Ω t₀ x₀ J γ) {C : Set E}
    (hC : IsCompact C) (hCΩ : C ⊆ Ω) (hstay : ∀ t ∈ J, γ t ∈ C) : J = univ := by
  have hcl : IsClosed J := by
    refine isClosed_of_closure_subset fun b hb => by_contra fun hbJ => ?_
    have h1 := exit_compact hf h hb hbJ ((isCompact_closedBall b 1).prod hC)
      (prod_mono (subset_univ _) hCΩ)
    have h2 : ∀ᶠ t in 𝓝[J] b, t ∈ Metric.closedBall b 1 :=
      mem_nhdsWithin_of_mem_nhds (Metric.closedBall_mem_nhds b one_pos)
    have h3 : ∀ᶠ t in 𝓝[J] b, t ∈ J := self_mem_nhdsWithin
    haveI : (𝓝[J] b).NeBot := mem_closure_iff_nhdsWithin_neBot.1 hb
    obtain ⟨t, ht1, ht2, ht3⟩ := (h1.and (h2.and h3)).exists
    exact ht1 ⟨ht2, hstay t ht3⟩
  exact IsClopen.eq_univ ⟨hcl, h.1.isOpen⟩ ⟨_, h.1.mem⟩

/-- Two solutions on all of `ℝ` that agree at one time agree. -/
theorem unique_univ {f : E → E} (hf : ContDiff ℝ 1 f) {x y : ℝ → E}
    (hx : ∀ t, HasDerivAt x (f (x t)) t) (hy : ∀ t, HasDerivAt y (f (y t)) t) {s : ℝ}
    (h : x s = y s) : x = y := by
  have hF : Field (fun _ => f) (univ ×ˢ (univ : Set E)) :=
    Field.of_contDiffOn isOpen_univ hf.contDiffOn
  have hX : Sol (fun _ => f) (univ ×ˢ univ) s (x s) univ x :=
    ⟨isOpen_univ, ordConnected_univ, mem_univ _, rfl, fun _ _ => by simp, fun t _ => hx t⟩
  have hY : Sol (fun _ => f) (univ ×ˢ univ) s (x s) univ y :=
    ⟨isOpen_univ, ordConnected_univ, mem_univ _, h.symm, fun _ _ => by simp, fun t _ => hy t⟩
  funext t
  exact hX.eqOn hF hY ⟨mem_univ t, mem_univ t⟩

/-- On all of `ℝ`, a function with `x' = x g` is `x 0` times an exponential. -/
theorem exp_form_univ {x g : ℝ → ℝ} (hg : Continuous g) (hx : ∀ t, HasDerivAt x (x t * g t) t)
    (t : ℝ) : x t = x 0 * Real.exp (∫ s in (0 : ℝ)..t, g s) := by
  have h : ∀ s, HasDerivAt (fun s => x s * Real.exp (-∫ u in (0 : ℝ)..s, g u)) 0 s := fun s => by
    have := (hx s).mul (hg.integral_hasStrictDerivAt 0 s).hasDerivAt.neg.exp
    exact this.congr_deriv (by ring)
  have := is_const_of_deriv_eq_zero (fun s => (h s).differentiableAt) (fun s => (h s).deriv) t 0
  simp only [intervalIntegral.integral_same, neg_zero, Real.exp_zero, mul_one] at this
  rw [← this, mul_assoc, ← Real.exp_add]; simp

end Discipline.Flow
