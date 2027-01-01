import Discipline.FlowTools

/-! # Two-species competition (33) -/

namespace Discipline.Competition

open Set Filter Topology Discipline.Flow

/-- The Lotka-Volterra competition equations on `[0, ∞)`:
`x' = r₁ x (1 - (x + α y) / K₁)`, `y' = r₂ y (1 - (y + β x) / K₂)`. -/
structure Model (r₁ r₂ K₁ K₂ α β : ℝ) (x y : ℝ → ℝ) : Prop where
  dx : ∀ t, 0 ≤ t → HasDerivWithinAt x (r₁ * x t * (1 - (x t + α * y t) / K₁)) (Ici 0) t
  dy : ∀ t, 0 ≤ t → HasDerivWithinAt y (r₂ * y t * (1 - (y t + β * x t) / K₂)) (Ici 0) t

/-- The vector field. -/
noncomputable def field (r₁ r₂ K₁ K₂ α β : ℝ) (p : ℝ × ℝ) : ℝ × ℝ :=
  (r₁ * p.1 * (1 - (p.1 + α * p.2) / K₁), r₂ * p.2 * (1 - (p.2 + β * p.1) / K₂))

variable {r₁ r₂ K₁ K₂ α β : ℝ} {x y : ℝ → ℝ}

/-- Exchange of the two species. -/
theorem Model.symm (h : Model r₁ r₂ K₁ K₂ α β x y) : Model r₂ r₁ K₂ K₁ β α y x := ⟨h.dy, h.dx⟩

/-- Positivity of a component on a finite interval. -/
theorem pos_Icc {b : ℝ}
    (hx : ∀ t ∈ Icc 0 b, HasDerivWithinAt x (r₁ * x t * (1 - (x t + α * y t) / K₁)) (Icc 0 b) t)
    (cy : ContinuousOn y (Icc 0 b)) (x0 : 0 < x 0) : ∀ t ∈ Icc 0 b, 0 < x t := by
  have cx : ContinuousOn x (Icc 0 b) := fun t ht => (hx t ht).continuousWithinAt
  intro t ht
  obtain ⟨c, hc⟩ := exp_form (x := x) (g := fun t => r₁ * (1 - (x t + α * y t) / K₁))
    (by fun_prop) (fun t ht => (hx t ht).congr_deriv (by ring)) t ht
  rw [hc]; positivity

/-- A component never exceeds `x 0 + K₁`. -/
theorem le_Icc (hr : 0 < r₁) (hK : 0 < K₁) (hα : 0 ≤ α) {b : ℝ}
    (hx : ∀ t ∈ Icc 0 b, HasDerivWithinAt x (r₁ * x t * (1 - (x t + α * y t) / K₁)) (Icc 0 b) t)
    (x0 : 0 < x 0) (py : ∀ t ∈ Icc 0 b, 0 < y t) : ∀ t ∈ Icc 0 b, x t ≤ x 0 + K₁ := by
  have cx : ContinuousOn x (Icc 0 b) := fun t ht => (hx t ht).continuousWithinAt
  refine fun t ht => image_le_of_deriv_right_lt_deriv_boundary' (B := fun _ => x 0 + K₁)
    (B' := fun _ => 0) cx (fun t ht => (hx t (Ico_subset_Icc_self ht)).mono_of_mem_nhdsWithin
      (mem_of_superset (Icc_mem_nhdsGE ht.2) (Icc_subset_Icc_left ht.1))) (by linarith)
    continuousOn_const (fun t _ => hasDerivWithinAt_const _ _ _) (fun t ht he => ?_) ht
  have hy := mul_nonneg hα (py t (Ico_subset_Icc_self ht)).le
  have h1 : 1 < (x t + α * y t) / K₁ := by rw [lt_div_iff₀ hK]; linarith
  rw [he] at h1 ⊢
  exact mul_neg_of_pos_of_neg (by positivity) (by linarith)

theorem Model.pos (h : Model r₁ r₂ K₁ K₂ α β x y) (x0 : 0 < x 0) {t : ℝ} (ht : 0 ≤ t) : 0 < x t :=
  pos_Icc (fun u hu => (h.dx u hu.1).mono Icc_subset_Ici_self)
    (fun u hu => (h.dy u hu.1).continuousWithinAt.mono Icc_subset_Ici_self) x0 t ⟨ht, le_rfl⟩

theorem Model.le (hr : 0 < r₁) (hK : 0 < K₁) (hα : 0 ≤ α) (h : Model r₁ r₂ K₁ K₂ α β x y)
    (x0 : 0 < x 0) (y0 : 0 < y 0) {t : ℝ} (ht : 0 ≤ t) : x t ≤ x 0 + K₁ :=
  le_Icc hr hK hα (fun u hu => (h.dx u hu.1).mono Icc_subset_Ici_self) x0
    (fun u hu => h.symm.pos y0 hu.1) t ⟨ht, le_rfl⟩

/-- Entry 33, **competition, well-posedness**: from positive initial values there is a solution on
`[0, ∞)`; it is unique, stays positive, and is bounded by `x 0 + K₁` and `y 0 + K₂`. -/
theorem exists_unique (hr₁ : 0 < r₁) (hr₂ : 0 < r₂) (hK₁ : 0 < K₁) (hK₂ : 0 < K₂) (hα : 0 ≤ α)
    (hβ : 0 ≤ β) {x₀ y₀ : ℝ} (hx₀ : 0 < x₀) (hy₀ : 0 < y₀) :
    (∃ x y, Model r₁ r₂ K₁ K₂ α β x y ∧ x 0 = x₀ ∧ y 0 = y₀ ∧
      ∀ t, 0 ≤ t → x t ∈ Ioc 0 (x₀ + K₁) ∧ y t ∈ Ioc 0 (y₀ + K₂)) ∧
    (∀ x y x' y', Model r₁ r₂ K₁ K₂ α β x y → Model r₁ r₂ K₁ K₂ α β x' y' → x 0 = x' 0 →
      y 0 = y' 0 → ∀ t, 0 ≤ t → x t = x' t ∧ y t = y' t) := by
  have hf : ContDiff ℝ 1 (field r₁ r₂ K₁ K₂ α β) := by unfold field; fun_prop
  constructor
  · obtain ⟨z, h0, hz⟩ := exists_isSol hf (x₀, y₀) (C := Icc 0 (x₀ + K₁) ×ˢ Icc 0 (y₀ + K₂))
      (isCompact_Icc.prod isCompact_Icc) fun b hb z h0 hz t ht => by
        have hz' : ∀ u ∈ Icc 0 t, HasDerivWithinAt z (field r₁ r₂ K₁ K₂ α β (z u)) (Icc 0 t) u :=
          fun u hu => (hz u ⟨hu.1, hu.2.trans_lt ht.2⟩).hasDerivWithinAt
        have hx := fun u hu => (hz' u hu).fst
        have hy := fun u hu => (hz' u hu).snd
        have cz : ContinuousOn z (Icc 0 t) := fun u hu => (hz' u hu).continuousWithinAt
        have px := pos_Icc (x := fun t => (z t).1) (y := fun t => (z t).2) hx
          (by fun_prop) (by simpa [h0])
        have py := pos_Icc (x := fun t => (z t).2) (y := fun t => (z t).1) hy
          (by fun_prop) (by simpa [h0])
        have bx := le_Icc (x := fun t => (z t).1) (y := fun t => (z t).2) hr₁ hK₁ hα hx
          (by simpa [h0]) py
        have bdy := le_Icc (x := fun t => (z t).2) (y := fun t => (z t).1) hr₂ hK₂ hβ hy
          (by simpa [h0]) px
        simp only [h0] at bx bdy
        have m : t ∈ Icc 0 t := ⟨ht.1, le_rfl⟩
        exact ⟨⟨(px t m).le, bx t m⟩, (py t m).le, bdy t m⟩
    have hm : Model r₁ r₂ K₁ K₂ α β (fun t => (z t).1) (fun t => (z t).2) :=
      ⟨fun t ht => (hz t ht).fst, fun t ht => (hz t ht).snd⟩
    have e1 : (z 0).1 = x₀ := by rw [h0]
    have e2 : (z 0).2 = y₀ := by rw [h0]
    have p1 : 0 < (z 0).1 := by rwa [e1]
    have p2 : 0 < (z 0).2 := by rwa [e2]
    exact ⟨_, _, hm, e1, e2, fun t ht =>
      ⟨⟨hm.pos p1 ht, e1 ▸ hm.le hr₁ hK₁ hα p1 p2 ht⟩,
        hm.symm.pos p2 ht, e2 ▸ hm.symm.le hr₂ hK₂ hβ p2 p1 ht⟩⟩
  · intro x y x' y' h h' e1 e2 t ht
    have := IsSol.unique hf (x := fun t => (x t, y t)) (y := fun t => (x' t, y' t))
      (fun t ht => (h.dx t ht).prodMk (h.dy t ht)) (fun t ht => (h'.dx t ht).prodMk (h'.dy t ht))
      (by simp [e1, e2]) t ht
    simpa using this

/-- Entry 33, **competitive exclusion**: if `K₁ > α K₂` and `β K₁ > K₂` (species 1 limits species 2 more
than species 2 limits itself, and species 2 limits species 1 less than species 1 limits itself), then
every solution with positive initial values converges to `(K₁, 0)`: species 1 excludes species 2. -/
theorem exclusion (hr₁ : 0 < r₁) (hr₂ : 0 < r₂) (hK₁ : 0 < K₁) (hK₂ : 0 < K₂) (hα : 0 ≤ α)
    (hβ : 0 ≤ β) (h1 : α * K₂ < K₁) (h2 : K₂ < β * K₁) (h : Model r₁ r₂ K₁ K₂ α β x y)
    (x0 : 0 < x 0) (y0 : 0 < y 0) : Tendsto x atTop (𝓝 K₁) ∧ Tendsto y atTop (𝓝 0) := by
  have px := fun t (ht : 0 ≤ t) => h.pos x0 ht
  have py := fun t (ht : 0 ≤ t) => h.symm.pos y0 ht
  have dx : ∀ t ≥ 1, HasDerivAt (fun t => Real.log (x t)) (r₁ * (1 - (x t + α * y t) / K₁)) t :=
    fun t ht => by
      have ht0 : 0 < t := by linarith
      have hp := (px t ht0.le).ne'
      exact (((h.dx t ht0.le).hasDerivAt (Ici_mem_nhds ht0)).log hp).congr_deriv (by field_simp)
  have dy : ∀ t ≥ 1, HasDerivAt (fun t => Real.log (y t)) (r₂ * (1 - (y t + β * x t) / K₂)) t :=
    fun t ht => by
      have ht0 : 0 < t := by linarith
      have hp := (py t ht0.le).ne'
      exact (((h.dy t ht0.le).hasDerivAt (Ici_mem_nhds ht0)).log hp).congr_deriv (by field_simp)
  -- a weight `c > 1` with `c K₂ ≤ β K₁` and `c α K₂ ≤ K₁`
  obtain ⟨c, hc1, hc2, hc3⟩ : ∃ c > 1, c * K₂ ≤ β * K₁ ∧ c * (α * K₂) ≤ K₁ := by
    have a1 : 1 < β * K₁ / K₂ := by rwa [lt_div_iff₀ hK₂, one_mul]
    rcases (mul_nonneg hα hK₂.le).eq_or_lt with h0 | h0
    · refine ⟨_, a1, by rw [div_mul_cancel₀ _ hK₂.ne'], ?_⟩
      rw [← h0, mul_zero]; exact hK₁.le
    · have a2 : 1 < K₁ / (α * K₂) := by rwa [lt_div_iff₀ h0, one_mul]
      refine ⟨_, lt_min a1 a2, ?_, ?_⟩
      · rw [← le_div_iff₀ hK₂]; exact min_le_left _ _
      · rw [← le_div_iff₀ h0]; exact min_le_right _ _
  -- `c log x / r₁ - log y / r₂` grows at least linearly
  have hV : Tendsto (fun t => c / r₁ * Real.log (x t) - 1 / r₂ * Real.log (y t)) atTop atTop := by
    refine tendsto_atTop_of_deriv_ge (T := 1) (δ := c - 1) (by linarith)
      (fun t ht => ((dx t ht).const_mul (c / r₁)).sub ((dy t ht).const_mul (1 / r₂)))
      (fun t ht => ?_)
    have e : c / r₁ * (r₁ * (1 - (x t + α * y t) / K₁)) - 1 / r₂ * (r₂ * (1 - (y t + β * x t) / K₂)) =
        c - 1 + (x t * (β * K₁ - c * K₂) + y t * (K₁ - c * (α * K₂))) / (K₁ * K₂) := by
      field_simp; ring
    rw [e]
    have := px t (by linarith)
    have := py t (by linarith)
    have : 0 ≤ (x t * (β * K₁ - c * K₂) + y t * (K₁ - c * (α * K₂))) / (K₁ * K₂) :=
      div_nonneg (add_nonneg (mul_nonneg (by linarith) (by linarith))
        (mul_nonneg (by linarith) (by linarith))) (by positivity)
    linarith
  -- hence `log y → -∞`
  have hly : Tendsto (fun t => Real.log (y t)) atTop atBot := by
    rw [tendsto_atBot]
    intro m
    filter_upwards [hV.eventually_ge_atTop (c / r₁ * Real.log (x 0 + K₁) - 1 / r₂ * m),
      eventually_ge_atTop 0] with t ht ht0
    have a1 := Real.log_le_log (px t ht0) (h.le hr₁ hK₁ hα x0 y0 ht0)
    have a2 := mul_le_mul_of_nonneg_left a1 (show 0 ≤ c / r₁ by positivity)
    have a3 : 1 / r₂ * Real.log (y t) ≤ 1 / r₂ * m := by linarith
    exact le_of_mul_le_mul_left a3 (by positivity)
  have hy : Tendsto y atTop (𝓝 0) := by
    refine (Real.tendsto_exp_atBot.comp hly).congr' ?_
    filter_upwards [eventually_ge_atTop 0] with t ht using Real.exp_log (py t ht)
  refine ⟨?_, hy⟩
  rw [Metric.tendsto_atTop']
  -- barriers for `log x` on both sides of `log K₁`
  have up : ∀ ε > 0, ∀ᶠ t in atTop, x t ≤ K₁ + ε := fun ε hε => by
    have := eventually_ge (z := fun t => -Real.log (x t)) (m := -Real.log (K₁ + ε)) (T := 1)
      (δ := r₁ * (ε / K₁)) (by positivity) (fun t ht => (dx t ht).neg) (fun t ht hlt => by
        have ht0 : 0 ≤ t := by linarith
        have hl : K₁ + ε < x t := (Real.log_lt_log_iff (by positivity) (px t ht0)).1 (by linarith)
        have : ε / K₁ + 1 ≤ (x t + α * y t) / K₁ := by
          rw [div_add_one hK₁.ne']
          exact div_le_div_of_nonneg_right (by linarith [mul_nonneg hα (py t ht0).le]) hK₁.le
        nlinarith)
    filter_upwards [this, eventually_ge_atTop 0] with t ht ht0
    exact (Real.log_le_log_iff (px t ht0) (by positivity)).1 (by linarith)
  have lo : ∀ ε > 0, ε < K₁ → ∀ᶠ t in atTop, K₁ - ε ≤ x t := fun ε hε hεK => by
    obtain ⟨T, hT⟩ := eventually_atTop.1 ((show Tendsto (fun t => α * y t) atTop (𝓝 0) by
      simpa using hy.const_mul α).eventually (gt_mem_nhds (half_pos hε)))
    have hpos : 0 < K₁ - ε := by linarith
    have := eventually_ge (z := fun t => Real.log (x t)) (m := Real.log (K₁ - ε)) (T := max T 1)
      (δ := r₁ * (ε / 2 / K₁)) (by positivity) (fun t ht => dx t ((le_max_right _ _).trans ht))
      (fun t ht hlt => by
        have ht0 : 0 ≤ t := by linarith [(le_max_right T 1).trans ht]
        have hl : x t < K₁ - ε := (Real.log_lt_log_iff (px t ht0) hpos).1 hlt
        have hyT := hT t ((le_max_left _ _).trans ht)
        have : (x t + α * y t) / K₁ ≤ 1 - ε / 2 / K₁ := by
          rw [one_sub_div hK₁.ne']
          exact div_le_div_of_nonneg_right (by linarith) hK₁.le
        exact mul_le_mul_of_nonneg_left (by linarith) hr₁.le)
    filter_upwards [this, eventually_ge_atTop 0] with t ht ht0
    exact (Real.log_le_log_iff hpos (px t ht0)).1 ht
  intro ε hε
  have hδ : 0 < min (ε / 2) (K₁ / 2) := lt_min (by linarith) (by linarith)
  have hev := (up (ε / 2) (by linarith)).and
    (lo _ hδ ((min_le_right _ _).trans_lt (by linarith)))
  obtain ⟨N, hN⟩ := eventually_atTop.1 hev
  refine ⟨N, fun t ht => ?_⟩
  obtain ⟨a, b⟩ := hN t (le_of_lt ht)
  have := min_le_left (ε / 2) (K₁ / 2)
  rw [Real.dist_eq, abs_lt]; constructor <;> linarith

/-- Entry 33, **competitive exclusion**, with the roles of the species exchanged: if `K₂ > β K₁` and
`α K₂ > K₁`, every solution with positive initial values converges to `(0, K₂)`. -/
theorem exclusion' (hr₁ : 0 < r₁) (hr₂ : 0 < r₂) (hK₁ : 0 < K₁) (hK₂ : 0 < K₂) (hα : 0 ≤ α)
    (hβ : 0 ≤ β) (h1 : β * K₁ < K₂) (h2 : K₁ < α * K₂) (h : Model r₁ r₂ K₁ K₂ α β x y)
    (x0 : 0 < x 0) (y0 : 0 < y 0) : Tendsto x atTop (𝓝 0) ∧ Tendsto y atTop (𝓝 K₂) :=
  (exclusion hr₂ hr₁ hK₂ hK₁ hβ hα h1 h2 h.symm y0 x0).symm

/-- If `α K₂ > K₁`, a small population of species 1 cannot invade species 2 near its carrying capacity:
some positive solution has `x < K₁ / 2` for all times. -/
theorem exists_not_invading (hr₁ : 0 < r₁) (hr₂ : 0 < r₂) (hK₁ : 0 < K₁) (hK₂ : 0 < K₂) (hα : 0 ≤ α)
    (hβ : 0 ≤ β) (h1 : K₁ < α * K₂) : ∃ x y, Model r₁ r₂ K₁ K₂ α β x y ∧ 0 < x 0 ∧ 0 < y 0 ∧
      ∀ t, 0 ≤ t → x t < K₁ / 2 := by
  have hα' : 0 < α := by
    rcases hα.eq_or_lt with h | h
    · rw [← h, zero_mul] at h1; linarith
    · exact h
  -- the strip `x < ε`, `y ≥ m`
  obtain ⟨m, hm1, hm2⟩ := exists_between (show K₁ / α < K₂ by rwa [div_lt_iff₀' hα'])
  have hm0 : 0 < m := (div_pos hK₁ hα').trans hm1
  have hm1' : K₁ < α * m := by rwa [div_lt_iff₀' hα'] at hm1
  let ε := min (K₁ / 2) ((K₂ - m) / (β + 1))
  have hε : 0 < ε := lt_min (by linarith) (div_pos (by linarith) (by linarith))
  have hβε : m + β * ε < K₂ := by
    have h2 : ε * (β + 1) ≤ K₂ - m := (le_div_iff₀ (by linarith)).1 (min_le_right _ _)
    linarith
  obtain ⟨x, y, h, hx0, hy0, -⟩ := (exists_unique (r₁ := r₁) (r₂ := r₂) hr₁ hr₂ hK₁ hK₂ hα hβ
    (half_pos hε) hK₂).1
  have x0 : 0 < x 0 := by rw [hx0]; exact half_pos hε
  have y0 : 0 < y 0 := by rw [hy0]; exact hK₂
  refine ⟨x, y, h, x0, y0, ?_⟩
  suffices hs : ∀ t, 0 ≤ t → x t < ε from fun t ht => (hs t ht).trans_le (min_le_left _ _)
  have cx : ContinuousOn x (Ici 0) := fun t ht => (h.dx t ht).continuousWithinAt
  have cy : ContinuousOn y (Ici 0) := fun t ht => (h.dy t ht).continuousWithinAt
  by_contra hcon
  push Not at hcon
  obtain ⟨t₁, ht₁, hx₁⟩ := hcon
  have hcl : IsCompact (Icc 0 t₁ ∩ x ⁻¹' Ici ε) := isCompact_Icc.of_isClosed_subset
    ((cx.mono Icc_subset_Ici_self).preimage_isClosed_of_isClosed isClosed_Icc isClosed_Ici)
    inter_subset_left
  obtain ⟨T, ⟨hT, hxT⟩, hmin⟩ := hcl.exists_isLeast ⟨t₁, ⟨ht₁, le_rfl⟩, hx₁⟩
  have hxT : ε ≤ x T := hxT
  have hlt : ∀ t ∈ Ico 0 T, x t < ε := fun t ht => by
    by_contra hc
    exact absurd (hmin ⟨⟨ht.1, ht.2.le.trans hT.2⟩, not_lt.1 hc⟩) (not_le.2 ht.2)
  have hym : ∀ t ∈ Icc 0 T, m ≤ y t := fun t ht => by
    have := image_le_of_deriv_right_lt_deriv_boundary' (f := fun t => -y t) (B := fun _ => -m)
      (B' := fun _ => 0) (a := 0) (b := T) (cy.neg.mono Icc_subset_Ici_self)
      (fun t ht => (h.dy t ht.1).neg.mono (Ici_subset_Ici.2 ht.1)) (by rw [hy0]; linarith)
      continuousOn_const (fun t _ => hasDerivWithinAt_const _ _ _) (fun t ht he => by
        have he : y t = m := neg_injective he
        have hx := mul_le_mul_of_nonneg_left (hlt t ht).le hβ
        have : (y t + β * x t) / K₂ < 1 := by rw [div_lt_one hK₂, he]; linarith
        have := mul_pos (mul_pos hr₂ (he ▸ hm0)) (sub_pos.2 this)
        linarith) ht
    linarith
  have hanti : AntitoneOn x (Icc 0 T) := by
    refine antitoneOn_of_deriv_nonpos (convex_Icc _ _) (cx.mono Icc_subset_Ici_self)
      (fun t ht => ?_) (fun t ht => ?_) <;> rw [interior_Icc] at ht
    · exact ((h.dx t ht.1.le).hasDerivAt (Ici_mem_nhds ht.1)).differentiableAt.differentiableWithinAt
    · rw [((h.dx t ht.1.le).hasDerivAt (Ici_mem_nhds ht.1)).deriv]
      have px := h.pos x0 ht.1.le
      have := mul_le_mul_of_nonneg_left (hym t (Ioo_subset_Icc_self ht)) hα
      have : 1 ≤ (x t + α * y t) / K₁ := by rw [le_div_iff₀ hK₁]; linarith
      exact mul_nonpos_of_nonneg_of_nonpos (by positivity) (by linarith)
  have := hanti ⟨le_rfl, hT.1⟩ ⟨hT.1, le_rfl⟩ hT.1
  linarith

/-- Entry 33, **competitive exclusion, the conditions are necessary** (up to equality): if every solution
with positive initial values converges to `(K₁, 0)`, then `α K₂ ≤ K₁` and `K₂ ≤ β K₁`. -/
theorem exclusion_necessary (hr₁ : 0 < r₁) (hr₂ : 0 < r₂) (hK₁ : 0 < K₁) (hK₂ : 0 < K₂) (hα : 0 ≤ α)
    (hβ : 0 ≤ β) (H : ∀ x y, Model r₁ r₂ K₁ K₂ α β x y → 0 < x 0 → 0 < y 0 →
      Tendsto x atTop (𝓝 K₁) ∧ Tendsto y atTop (𝓝 0)) : α * K₂ ≤ K₁ ∧ K₂ ≤ β * K₁ := by
  constructor
  · by_contra hcon
    obtain ⟨x, y, h, x0, y0, hx⟩ := exists_not_invading (r₁ := r₁) (r₂ := r₂) (β := β) hr₁ hr₂ hK₁ hK₂
      hα hβ (not_le.1 hcon)
    have := le_of_tendsto (H x y h x0 y0).1 (by
      filter_upwards [eventually_ge_atTop 0] with t ht using (hx t ht).le)
    linarith
  · by_contra hcon
    push Not at hcon
    obtain ⟨x, y, h, hx0, hy0, -⟩ := (exists_unique (r₁ := r₁) (r₂ := r₂) hr₁ hr₂ hK₁ hK₂ hα hβ
      one_pos one_pos).1
    have y0 : 0 < y 0 := by rw [hy0]; exact one_pos
    obtain ⟨hx, hy⟩ := H x y h (by rw [hx0]; exact one_pos) y0
    have py := fun t (ht : 0 ≤ t) => h.symm.pos y0 ht
    -- the growth rate of `y` tends to a positive limit, so `log y → ∞`
    have hg : Tendsto (fun t => r₂ * (1 - (y t + β * x t) / K₂)) atTop
        (𝓝 (r₂ * (1 - (0 + β * K₁) / K₂))) :=
      (((hy.add (hx.const_mul β)).div_const K₂).const_sub 1).const_mul r₂
    have hpos : 0 < r₂ * (1 - (0 + β * K₁) / K₂) :=
      mul_pos hr₂ (sub_pos.2 (by rw [zero_add, div_lt_one hK₂]; exact hcon))
    obtain ⟨S, hS⟩ := eventually_atTop.1 (hg.eventually (lt_mem_nhds (half_lt_self hpos)))
    have hlog := tendsto_atTop_of_deriv_ge (z := fun t => Real.log (y t)) (T := max S 1)
      (half_pos hpos) (fun t ht => by
        have ht0 : 0 < t := by linarith [(le_max_right S 1).trans ht]
        have hp := (py t ht0.le).ne'
        exact (((h.dy t ht0.le).hasDerivAt (Ici_mem_nhds ht0)).log hp).congr_deriv
          (show _ = r₂ * (1 - (y t + β * x t) / K₂) by field_simp))
      (fun t ht => (hS t ((le_max_left _ _).trans ht)).le)
    obtain ⟨t, h1, h2, h3⟩ := ((hlog.eventually_gt_atTop 0).and
      ((hy.eventually (gt_mem_nhds one_pos)).and (eventually_ge_atTop 0))).exists
    exact absurd (Real.log_neg (py t h3) h2) (not_lt.2 h1.le)

end Discipline.Competition
