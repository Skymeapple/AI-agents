import Discipline.FlowTools

/-! # The SIR epidemic (29)

`S, I, R` are population sizes or fractions, with incidence `β S I` and recovery rate `g`. The basic
reproduction number in a population with `S 0` susceptibles is `β S 0 / g`. -/

namespace Discipline.SIR

open Set Filter Topology Discipline.Flow

/-- `S, I, R` solve the SIR equations on `[0, ∞)`. -/
structure Model (β g : ℝ) (S I R : ℝ → ℝ) : Prop where
  s : ∀ t, 0 ≤ t → HasDerivWithinAt S (-β * S t * I t) (Ici 0) t
  i : ∀ t, 0 ≤ t → HasDerivWithinAt I (β * S t * I t - g * I t) (Ici 0) t
  r : ∀ t, 0 ≤ t → HasDerivWithinAt R (g * I t) (Ici 0) t

/-- The vector field. -/
def field (β g : ℝ) (p : ℝ × ℝ × ℝ) : ℝ × ℝ × ℝ :=
  (-β * p.1 * p.2.1, β * p.1 * p.2.1 - g * p.2.1, g * p.2.1)

variable {β g : ℝ} {S I R : ℝ → ℝ}

/-- A priori bounds on a finite interval. -/
theorem bounds_Icc (hg : 0 < g) {b : ℝ}
    (hs : ∀ t ∈ Icc 0 b, HasDerivWithinAt S (-β * S t * I t) (Icc 0 b) t)
    (hi : ∀ t ∈ Icc 0 b, HasDerivWithinAt I (β * S t * I t - g * I t) (Icc 0 b) t)
    (hr : ∀ t ∈ Icc 0 b, HasDerivWithinAt R (g * I t) (Icc 0 b) t)
    (s0 : 0 ≤ S 0) (i0 : 0 ≤ I 0) (r0 : 0 ≤ R 0) :
    ∀ t ∈ Icc 0 b, 0 ≤ S t ∧ 0 ≤ I t ∧ 0 ≤ R t ∧ S t + I t + R t = S 0 + I 0 + R 0 := by
  have cS : ContinuousOn S (Icc 0 b) := fun t ht => (hs t ht).continuousWithinAt
  have cI : ContinuousOn I (Icc 0 b) := fun t ht => (hi t ht).continuousWithinAt
  have cR : ContinuousOn R (Icc 0 b) := fun t ht => (hr t ht).continuousWithinAt
  have pS := exp_form (x := S) (g := fun t => -β * I t) (by fun_prop)
    fun t ht => (hs t ht).congr_deriv (by ring)
  have pI := exp_form (x := I) (g := fun t => β * S t - g) (by fun_prop)
    fun t ht => (hi t ht).congr_deriv (by ring)
  have nI : ∀ t ∈ Icc 0 b, 0 ≤ I t := fun t ht => by obtain ⟨c, hc⟩ := pI t ht; rw [hc]; positivity
  have nb : ∀ t ∈ Ico 0 b, Icc 0 b ∈ 𝓝[≥] t := fun t ht =>
    mem_of_superset (Icc_mem_nhdsGE ht.2) (Icc_subset_Icc_left ht.1)
  intro t ht
  refine ⟨by obtain ⟨c, hc⟩ := pS t ht; rw [hc]; positivity, nI t ht, ?_, ?_⟩
  · have hm : MonotoneOn R (Icc 0 b) := monotoneOn_of_deriv_nonneg (convex_Icc _ _) cR
      (fun t ht => ((hr t (interior_subset ht)).mono interior_subset).differentiableWithinAt)
      (fun t ht => by
        rw [interior_Icc] at ht
        rw [((hr t (Ioo_subset_Icc_self ht)).hasDerivAt (Icc_mem_nhds ht.1 ht.2)).deriv]
        exact mul_nonneg hg.le (nI t (Ioo_subset_Icc_self ht)))
    exact r0.trans (hm ⟨le_rfl, ht.1.trans ht.2⟩ ht ht.1)
  · exact constant_of_has_deriv_right_zero (f := fun t => S t + I t + R t) (by fun_prop)
      (fun t ht => ((((hs t (Ico_subset_Icc_self ht)).add (hi t (Ico_subset_Icc_self ht))).add
        (hr t (Ico_subset_Icc_self ht))).congr_deriv (by ring)).mono_of_mem_nhdsWithin (nb t ht))
      t ht

/-- Entry 29, **SIR epidemic, nonnegativity and conservation**: starting from nonnegative values, all
three classes stay nonnegative and the total population is constant. -/
theorem nonneg_conservation (hg : 0 < g) (h : Model β g S I R) (s0 : 0 ≤ S 0) (i0 : 0 ≤ I 0)
    (r0 : 0 ≤ R 0) {t : ℝ} (ht : 0 ≤ t) :
    0 ≤ S t ∧ 0 ≤ I t ∧ 0 ≤ R t ∧ S t + I t + R t = S 0 + I 0 + R 0 :=
  bounds_Icc hg (fun u hu => (h.s u hu.1).mono Icc_subset_Ici_self)
    (fun u hu => (h.i u hu.1).mono Icc_subset_Ici_self)
    (fun u hu => (h.r u hu.1).mono Icc_subset_Ici_self) s0 i0 r0 t ⟨ht, le_rfl⟩

/-- Entry 29, **SIR epidemic, well-posedness**: for nonnegative initial values there is a solution on
`[0, ∞)`, and it is unique. -/
theorem exists_unique (hg : 0 < g) {s₀ i₀ r₀ : ℝ} (s0 : 0 ≤ s₀) (i0 : 0 ≤ i₀) (r0 : 0 ≤ r₀) :
    (∃ S I R, Model β g S I R ∧ S 0 = s₀ ∧ I 0 = i₀ ∧ R 0 = r₀) ∧
    ∀ S I R S' I' R', Model β g S I R → Model β g S' I' R' → S 0 = S' 0 → I 0 = I' 0 → R 0 = R' 0 →
      ∀ t, 0 ≤ t → S t = S' t ∧ I t = I' t ∧ R t = R' t := by
  have hf : ContDiff ℝ 1 (field β g) := by unfold field; fun_prop
  constructor
  · obtain ⟨x, h0, hx⟩ := exists_isSol hf (s₀, i₀, r₀)
      (C := Icc 0 (s₀ + i₀ + r₀) ×ˢ Icc 0 (s₀ + i₀ + r₀) ×ˢ Icc 0 (s₀ + i₀ + r₀))
      (isCompact_Icc.prod (isCompact_Icc.prod isCompact_Icc)) fun b hb x h0 hx t ht => by
        have hx' : ∀ u ∈ Icc 0 t, HasDerivWithinAt x (field β g (x u)) (Icc 0 t) u := fun u hu =>
          (hx u ⟨hu.1, hu.2.trans_lt ht.2⟩).hasDerivWithinAt
        have := bounds_Icc (β := β) (S := fun t => (x t).1) (I := fun t => (x t).2.1)
          (R := fun t => (x t).2.2) hg
          (fun u hu => (hx' u hu).fst) (fun u hu => (hx' u hu).snd.fst)
          (fun u hu => (hx' u hu).snd.snd) (by simpa [h0]) (by simpa [h0]) (by simpa [h0])
          t ⟨ht.1, le_rfl⟩
        simp only [h0] at this
        obtain ⟨a1, a2, a3, a4⟩ := this
        exact ⟨⟨a1, by linarith⟩, ⟨a2, by linarith⟩, a3, by linarith⟩
    exact ⟨fun t => (x t).1, fun t => (x t).2.1, fun t => (x t).2.2,
      ⟨fun t ht => (hx t ht).fst, fun t ht => (hx t ht).snd.fst, fun t ht => (hx t ht).snd.snd⟩,
      by simp [h0], by simp [h0], by simp [h0]⟩
  · intro S I R S' I' R' h h' e1 e2 e3 t ht
    have := IsSol.unique hf (x := fun t => (S t, I t, R t)) (y := fun t => (S' t, I' t, R' t))
      (fun t ht => (h.s t ht).prodMk ((h.i t ht).prodMk (h.r t ht)))
      (fun t ht => (h'.s t ht).prodMk ((h'.i t ht).prodMk (h'.r t ht)))
      (by simp [e1, e2, e3]) t ht
    simpa using this

theorem s_antitone (hβ : 0 < β) (hg : 0 < g) (h : Model β g S I R) (s0 : 0 ≤ S 0) (i0 : 0 ≤ I 0)
    (r0 : 0 ≤ R 0) : AntitoneOn S (Ici 0) :=
  antitoneOn_of_deriv_nonpos (convex_Ici 0) (fun t ht => (h.s t ht).continuousWithinAt)
    (fun t ht => ((h.s t (interior_subset ht)).mono interior_subset).differentiableWithinAt)
    (fun t ht => by
      rw [interior_Ici] at ht
      have ht' : 0 < t := ht
      rw [((h.s t ht'.le).hasDerivAt (Ici_mem_nhds ht')).deriv]
      obtain ⟨a, b, -⟩ := nonneg_conservation hg h s0 i0 r0 ht'.le
      have := mul_nonneg (mul_nonneg hβ.le a) b
      linarith)

/-- Entry 29, **SIR epidemic, the threshold**: with `i₀ > 0`, infection grows initially (`I' 0 > 0`, and
`I` exceeds `I 0` for small times) exactly when `β S 0 / g > 1`; otherwise it never increases. -/
theorem threshold (hβ : 0 < β) (hg : 0 < g) (h : Model β g S I R) (s0 : 0 ≤ S 0) (i0 : 0 < I 0)
    (r0 : 0 ≤ R 0) :
    (0 < β * S 0 * I 0 - g * I 0 ↔ 1 < β * S 0 / g) ∧
    (1 < β * S 0 / g → ∀ᶠ t in 𝓝[>] 0, I 0 < I t) ∧
    (β * S 0 / g ≤ 1 → AntitoneOn I (Ici 0)) := by
  have h1 : 0 < β * S 0 * I 0 - g * I 0 ↔ 1 < β * S 0 / g := by
    rw [lt_div_iff₀ hg, one_mul, ← sub_mul, mul_pos_iff_of_pos_right i0, sub_pos]
  refine ⟨h1, fun hR => ?_, fun hR => ?_⟩
  · have := (hasDerivWithinAt_iff_tendsto_slope' (s := Ioi 0) (by simp)).1
      ((h.i 0 le_rfl).mono Ioi_subset_Ici_self)
    filter_upwards [this.eventually (lt_mem_nhds (h1.2 hR)), self_mem_nhdsWithin] with t ht ht0
    have ht0 : 0 < t := ht0
    rw [slope_def_field, sub_zero, div_pos_iff_of_pos_right ht0] at ht
    linarith
  · refine antitoneOn_of_deriv_nonpos (convex_Ici 0) (fun t ht => (h.i t ht).continuousWithinAt)
      (fun t ht => ((h.i t (interior_subset ht)).mono interior_subset).differentiableWithinAt)
      (fun t ht => ?_)
    rw [interior_Ici] at ht
    have ht' : 0 < t := ht
    rw [((h.i t ht'.le).hasDerivAt (Ici_mem_nhds ht')).deriv, ← sub_mul]
    obtain ⟨-, b, -⟩ := nonneg_conservation hg h s0 i0.le r0 ht'.le
    have hS := s_antitone hβ hg h s0 i0.le r0 (mem_Ici.2 le_rfl) ht'.le ht'.le
    rw [div_le_one hg] at hR
    exact mul_nonpos_of_nonpos_of_nonneg (by nlinarith) b

/-- `x ↦ s e^{-ρ (n - x)}` has at most one fixed point below `n` if `0 < s ≤ n`. -/
theorem fixed_point_unique {ρ s n x y : ℝ} (hρ : 0 < ρ) (hs : 0 < s) (hsn : s ≤ n) (hx : x < n)
    (hy : y < n) (ex : x = s * Real.exp (-ρ * (n - x))) (ey : y = s * Real.exp (-ρ * (n - y))) :
    x = y := by
  have key : ∀ x y, x < y → y < n → x = s * Real.exp (-ρ * (n - x)) →
      y = s * Real.exp (-ρ * (n - y)) → False := by
    intro x y hxy hy ex ey
    have hxn : 0 < n - x := by linarith
    have hc := strictConvexOn_exp.2 (mem_univ (-ρ * (n - x))) (mem_univ 0)
      (by nlinarith [mul_pos hρ hxn] : -ρ * (n - x) ≠ 0)
      (show 0 < (n - y) / (n - x) from div_pos (by linarith) hxn)
      (show 0 < (y - x) / (n - x) from div_pos (by linarith) hxn)
      (by rw [← add_div, div_eq_one_iff_eq hxn.ne']; ring)
    simp only [smul_eq_mul, mul_zero, add_zero, Real.exp_zero, mul_one] at hc
    rw [show (n - y) / (n - x) * (-ρ * (n - x)) = -ρ * (n - y) by field_simp] at hc
    have h2 := mul_lt_mul_of_pos_left hc hs
    rw [← ey, mul_add, show s * ((n - y) / (n - x) * Real.exp (-ρ * (n - x))) =
      (n - y) / (n - x) * (s * Real.exp (-ρ * (n - x))) by ring, ← ex] at h2
    have h3 : s * ((y - x) / (n - x)) ≤ n * ((y - x) / (n - x)) :=
      mul_le_mul_of_nonneg_right hsn (div_pos (by linarith) hxn).le
    have h4 : (n - y) / (n - x) * x + n * ((y - x) / (n - x)) = y := by field_simp; ring
    linarith
  rcases lt_trichotomy x y with h | h | h
  · exact (key x y h hy ex ey).elim
  · exact h
  · exact (key y x h hx ey ex).elim

/-- Entry 29, **SIR epidemic, final size**: if `S 0, I 0 > 0`, infection tends to zero, and the number
of susceptibles tends to a positive limit `s∞ < S 0`, which is the unique solution in
`(0, S 0 + I 0)` of the final size equation `x = S 0 exp (-(β / g) (S 0 + I 0 - x))`. -/
theorem final_size (hβ : 0 < β) (hg : 0 < g) (h : Model β g S I R) (s0 : 0 < S 0) (i0 : 0 < I 0)
    (r0 : 0 ≤ R 0) :
    Tendsto I atTop (𝓝 0) ∧ ∃ x, Tendsto S atTop (𝓝 x) ∧ x < S 0 ∧
      (x ∈ Ioo 0 (S 0 + I 0) ∧ x = S 0 * Real.exp (-(β / g) * (S 0 + I 0 - x))) ∧
      ∀ y ∈ Ioo 0 (S 0 + I 0), y = S 0 * Real.exp (-(β / g) * (S 0 + I 0 - y)) → y = x := by
  have nn := fun t (ht : 0 ≤ t) => nonneg_conservation hg h s0.le i0.le r0 ht
  have dS : ∀ t ≥ 1, HasDerivAt S (-β * S t * I t) t := fun t ht =>
    (h.s t (by linarith)).hasDerivAt (Ici_mem_nhds (by linarith))
  have dR : ∀ t ≥ 1, HasDerivAt R (g * I t) t := fun t ht =>
    (h.r t (by linarith)).hasDerivAt (Ici_mem_nhds (by linarith))
  obtain ⟨x, hx, -⟩ := exists_limit (B := S 0 + I 0 + R 0) dS (fun t ht => by
      obtain ⟨a, b, c, d⟩ := nn t (by linarith)
      rw [abs_of_nonneg a]; linarith) (Or.inr fun t ht => by
      obtain ⟨a, b, -⟩ := nn t (by linarith)
      have := mul_nonneg (mul_nonneg hβ.le a) b
      linarith)
  obtain ⟨z, hz, -⟩ := exists_limit (B := S 0 + I 0 + R 0) dR (fun t ht => by
      obtain ⟨a, b, c, d⟩ := nn t (by linarith)
      rw [abs_of_nonneg c]; linarith) (Or.inl fun t ht => mul_nonneg hg.le (nn t (by linarith)).2.1)
  have hI : Tendsto I atTop (𝓝 (S 0 + I 0 + R 0 - x - z)) := by
    refine ((tendsto_const_nhds.sub hx).sub hz).congr' ?_
    filter_upwards [eventually_ge_atTop 0] with t ht
    linarith [(nn t ht).2.2.2]
  have hz0 : S 0 + I 0 + R 0 - x - z = 0 :=
    (mul_eq_zero.1 (deriv_limit_zero dR hz (hI.const_mul g))).resolve_left hg.ne'
  rw [hz0] at hI
  -- the first integral `S exp ((β / g) R)`
  have hfi : ∀ t, 0 ≤ t → S t = S 0 * Real.exp (-(β / g) * (R t - R 0)) := fun t ht => by
    have := constant_of_has_deriv_right_zero (a := 0) (b := t)
      (f := fun t => S t * Real.exp (β / g * (R t - R 0)))
      (fun u hu => ((h.s u hu.1).continuousWithinAt.mul (Real.continuous_exp.continuousAt.comp_continuousWithinAt
        (((h.r u hu.1).continuousWithinAt.sub_const _).const_mul _))).mono Icc_subset_Ici_self)
      (fun u hu => (((h.s u hu.1).mul (((h.r u hu.1).sub_const (R 0)).const_mul (β / g)).exp).congr_deriv
        (by field_simp; ring)).mono (Ici_subset_Ici.2 hu.1)) t ⟨ht, le_rfl⟩
    simp only [sub_self, mul_zero, Real.exp_zero, mul_one] at this
    rw [← this, mul_assoc, ← Real.exp_add]; ring_nf; simp
  have hxeq : x = S 0 * Real.exp (-(β / g) * (S 0 + I 0 - x)) := by
    have h1 : Tendsto (fun t => S 0 * Real.exp (-(β / g) * (R t - R 0))) atTop
        (𝓝 (S 0 * Real.exp (-(β / g) * (z - R 0)))) :=
      ((Real.continuous_exp.tendsto _).comp ((hz.sub_const _).const_mul _)).const_mul _
    have h2 := tendsto_nhds_unique (hx.congr' (by
      filter_upwards [eventually_ge_atTop 0] with t ht using hfi t ht)) h1
    rwa [show z - R 0 = S 0 + I 0 - x by linarith] at h2
  have hρ : 0 < β / g := div_pos hβ hg
  have x0 : 0 < x := by rw [hxeq]; positivity
  have xle : x ≤ S 0 := le_of_tendsto hx (by
    filter_upwards [eventually_ge_atTop 0] with t ht
    exact s_antitone hβ hg h s0.le i0.le r0 (mem_Ici.2 le_rfl) ht ht)
  have xlt : x < S 0 := by
    have hneg : Real.exp (-(β / g) * (S 0 + I 0 - x)) < 1 :=
      Real.exp_lt_one_iff.2 (by nlinarith [mul_pos hρ (show 0 < S 0 + I 0 - x by linarith)])
    have := mul_lt_mul_of_pos_left hneg s0
    linarith
  exact ⟨hI, x, hx, xlt, ⟨⟨x0, by linarith⟩, hxeq⟩, fun y hy ey =>
    fixed_point_unique hρ s0 (by linarith) hy.2 (by linarith) ey hxeq⟩

/-- Entry 29, **the final size equation of a fully susceptible population**: the attack rate equation
`1 - z = e^{-R₀ z}` has a solution in `(0, 1)` exactly when `R₀ > 1`, and then only one. -/
theorem attack_rate {R₀ : ℝ} (h0 : 0 < R₀) :
    ((∃ z ∈ Ioo (0 : ℝ) 1, 1 - z = Real.exp (-R₀ * z)) ↔ 1 < R₀) ∧
    ∀ z ∈ Ioo (0 : ℝ) 1, ∀ z' ∈ Ioo (0 : ℝ) 1, 1 - z = Real.exp (-R₀ * z) →
      1 - z' = Real.exp (-R₀ * z') → z = z' := by
  refine ⟨⟨?_, fun h => ?_⟩, fun z hz z' hz' e e' => ?_⟩
  · rintro ⟨z, hz, e⟩
    have := Real.add_one_lt_exp (show -R₀ * z ≠ 0 by nlinarith [mul_pos h0 hz.1])
    rw [← e] at this
    nlinarith [hz.1]
  · -- at `z = log R₀ / R₀` the exponential is `1 / R₀ < 1 - z`
    have hl := Real.log_pos h
    have h1 : Real.exp (-R₀ * (Real.log R₀ / R₀)) = R₀⁻¹ := by
      rw [show -R₀ * (Real.log R₀ / R₀) = -Real.log R₀ by field_simp, Real.exp_neg, Real.exp_log h0]
    have h2 : Real.log R₀ < R₀ - 1 := Real.log_lt_sub_one_of_pos h0 h.ne'
    have h3 : Real.log R₀ / R₀ < 1 - R₀⁻¹ := by
      rw [div_lt_iff₀ h0, sub_mul, inv_mul_cancel₀ h0.ne']; linarith
    have h4 : 0 < R₀⁻¹ := inv_pos.2 h0
    have h5 : 0 < Real.log R₀ / R₀ := div_pos hl h0
    obtain ⟨z, hz, hz'⟩ := intermediate_value_Icc' (a := Real.log R₀ / R₀) (b := 1) (by linarith)
      (f := fun z => 1 - z - Real.exp (-R₀ * z)) (by fun_prop)
      (show (0 : ℝ) ∈ _ from ⟨by simp only [sub_self, zero_sub]; linarith [Real.exp_pos (-R₀ * 1)],
        by simp only [h1]; linarith⟩)
    have hz' : 1 - z - Real.exp (-R₀ * z) = 0 := hz'
    refine ⟨z, ⟨h5.trans_le hz.1, lt_of_le_of_ne hz.2 ?_⟩, by linarith⟩
    rintro rfl
    linarith [Real.exp_pos (-R₀ * 1)]
  · have := fixed_point_unique (n := 1) (s := 1) (x := 1 - z) (y := 1 - z') h0 one_pos le_rfl
      (by linarith [hz.1]) (by linarith [hz'.1]) (by rw [one_mul, sub_sub_cancel, e])
      (by rw [one_mul, sub_sub_cancel, e'])
    linarith

/-- Entry 29, **the attack rate is the limit of the final size for few initial infections**: consider
epidemics in a population of size `1` with a fraction `ε` infected and `1 - ε` susceptible at time `0`,
and let `x ε` be the final number of susceptibles (the limit of `S` at infinity, see `final_size`). As
`ε → 0`, the fraction `1 - x ε` ever infected tends to the solution `z ∈ (0, 1)` of the attack rate
equation if `R₀ = β / g > 1`, and to `0` if `R₀ ≤ 1`. -/
theorem attack_rate_limit (hβ : 0 < β) (hg : 0 < g) {z : ℝ}
    (hz : (1 < β / g ∧ z ∈ Ioo 0 1 ∧ 1 - z = Real.exp (-(β / g) * z)) ∨ (β / g ≤ 1 ∧ z = 0))
    {S I R : ℝ → ℝ → ℝ} {x : ℝ → ℝ}
    (h : ∀ ε ∈ Ioo 0 1, Model β g (S ε) (I ε) (R ε) ∧ S ε 0 = 1 - ε ∧ I ε 0 = ε ∧ R ε 0 = 0)
    (hx : ∀ ε ∈ Ioo 0 1, Tendsto (S ε) atTop (𝓝 (x ε))) :
    Tendsto (fun ε => 1 - x ε) (𝓝[>] 0) (𝓝 z) := by
  set ρ := β / g with hρd
  have hρ : 0 < ρ := div_pos hβ hg
  -- strict convexity of the exponential
  have conv : ∀ a b, 0 < a → a < b →
      b * Real.exp (-ρ * a) < a * Real.exp (-ρ * b) + (b - a) := by
    intro a b ha hab
    have hb : 0 < b := ha.trans hab
    have hc := strictConvexOn_exp.2 (mem_univ (-ρ * b)) (mem_univ 0)
      (by nlinarith [mul_pos hρ hb] : -ρ * b ≠ 0) (div_pos ha hb)
      (div_pos (sub_pos.2 hab) hb) (by field_simp; ring)
    simp only [smul_eq_mul, mul_zero, add_zero, Real.exp_zero, mul_one] at hc
    rw [show a / b * (-ρ * b) = -ρ * a by field_simp] at hc
    have := mul_lt_mul_of_pos_left hc hb
    rwa [mul_add, ← mul_assoc, mul_div_cancel₀ _ hb.ne', mul_div_cancel₀ _ hb.ne'] at this
  have z0 : 0 ≤ z := by rcases hz with h | h; exacts [h.2.1.1.le, h.2.ge]
  -- beyond `z` the function `1 - w - e^{-ρ w}` is negative
  have above : ∀ w, z < w → 1 - w - Real.exp (-ρ * w) < 0 := by
    intro w hw
    rcases hz with ⟨-, hz, e⟩ | ⟨h1, rfl⟩
    · have := conv z w hz.1 hw
      rw [← e] at this
      have h3 : 0 < z * (Real.exp (-ρ * w) - (1 - w)) := by linarith
      have := pos_of_mul_pos_right h3 hz.1.le
      linarith
    · have := Real.add_one_lt_exp (show -ρ * w ≠ 0 by nlinarith [mul_pos hρ hw])
      nlinarith
  -- the equation for the final size
  have eq : ∀ ε ∈ Ioo (0 : ℝ) 1, 0 < x ε ∧ x ε < 1 ∧
      x ε = (1 - ε) * Real.exp (-ρ * (1 - x ε)) := by
    intro ε hε
    obtain ⟨hm, e1, e2, e3⟩ := h ε hε
    obtain ⟨-, y, hy, -, ⟨hy1, hy2⟩, -⟩ := final_size hβ hg hm (by rw [e1]; linarith [hε.2])
      (by rw [e2]; exact hε.1) e3.ge
    rw [e1, e2, sub_add_cancel] at hy1 hy2
    rw [tendsto_nhds_unique (hx ε hε) hy]
    exact ⟨hy1.1, hy1.2, hy2⟩
  have low : ∀ ε ∈ Ioo (0 : ℝ) 1, z ≤ 1 - x ε := by
    intro ε hε
    obtain ⟨a1, a2, a3⟩ := eq ε hε
    by_contra hlt
    push Not at hlt
    rcases hz with ⟨-, hz, e⟩ | ⟨-, rfl⟩
    · have := conv _ z (sub_pos.2 a2) hlt
      rw [← e] at this
      have h3 : 0 < z * (x ε - Real.exp (-ρ * (1 - x ε))) := by linarith
      have h4 := pos_of_mul_pos_right h3 hz.1.le
      have h5 := mul_pos hε.1 (Real.exp_pos (-ρ * (1 - x ε)))
      linarith
    · linarith
  rw [Metric.tendsto_nhdsWithin_nhds]
  intro η hη
  -- a uniform negative bound on `[z + η, 1]`
  obtain ⟨m, hm, hmb⟩ : ∃ m > 0, ∀ w ∈ Icc (z + η) 1, 1 - w - Real.exp (-ρ * w) ≤ -m := by
    rcases (Icc (z + η) 1).eq_empty_or_nonempty with he | hne
    · exact ⟨1, one_pos, by simp [he]⟩
    · obtain ⟨w, hw, hmax⟩ := isCompact_Icc.exists_isMaxOn hne
        (f := fun w => 1 - w - Real.exp (-ρ * w)) (by fun_prop)
      exact ⟨-(1 - w - Real.exp (-ρ * w)), neg_pos.2 (above w (by linarith [hw.1])),
        fun u hu => by rw [neg_neg]; exact hmax hu⟩
  refine ⟨min m 1, lt_min hm one_pos, fun {ε} hε hd => ?_⟩
  have hε0 : 0 < ε := hε
  rw [dist_zero_right, Real.norm_of_nonneg hε0.le, lt_min_iff] at hd
  obtain ⟨a1, a2, a3⟩ := eq ε ⟨hε0, hd.2⟩
  rw [Real.dist_eq, abs_of_nonneg (sub_nonneg.2 (low ε ⟨hε0, hd.2⟩))]
  by_contra hge
  push Not at hge
  have h1 := hmb (1 - x ε) ⟨by linarith, by linarith⟩
  have h2 : Real.exp (-ρ * (1 - x ε)) ≤ 1 :=
    Real.exp_le_one_iff.2 (by nlinarith [mul_pos hρ (sub_pos.2 a2)])
  have h3 := mul_le_mul_of_nonneg_left h2 hε0.le
  linarith

end Discipline.SIR
