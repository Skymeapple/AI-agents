import Undergrad.ODEAutonomous

/-! # The Solow growth model (62)

Capital per effective worker obeys `k' = s f(k) - m k`, where `s` is the saving rate and `m = n + g + δ`
the sum of population growth, technical progress and depreciation. -/

namespace Discipline.Solow

open Set Filter Topology Undergrad.ODE

/-- A neoclassical production function per effective worker: `f 0 = 0`, continuous, continuously
differentiable for `k > 0`, strictly concave, with the Inada conditions. -/
structure Neoclassical (f : ℝ → ℝ) : Prop where
  zero : f 0 = 0
  cont : ContinuousOn f (Ici 0)
  smooth : ContDiffOn ℝ 1 f (Ioi 0)
  concave : StrictConcaveOn ℝ (Ici 0) f
  inada_zero : Tendsto (deriv f) (𝓝[>] 0) atTop
  inada_top : Tendsto (deriv f) atTop (𝓝 0)

/-- The Cobb-Douglas function `k ^ α` with `0 < α < 1` is an example. -/
theorem cobbDouglas {α : ℝ} (h0 : 0 < α) (h1 : α < 1) : Neoclassical fun k => k ^ α where
  zero := Real.zero_rpow h0.ne'
  cont := (Real.continuous_rpow_const h0.le).continuousOn
  smooth := fun x hx => (Real.contDiffAt_rpow_const (Or.inl (ne_of_gt hx))).contDiffWithinAt
  concave := Real.strictConcaveOn_rpow h0 h1
  inada_zero := by
    have h : Tendsto (fun k : ℝ => α * (k⁻¹) ^ (1 - α)) (𝓝[>] 0) atTop :=
      ((tendsto_rpow_atTop (sub_pos.2 h1)).comp tendsto_inv_nhdsGT_zero).const_mul_atTop h0
    refine h.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with k hk
    rw [(Real.hasDerivAt_rpow_const (Or.inl (ne_of_gt hk))).deriv, Real.inv_rpow (le_of_lt hk),
      ← Real.rpow_neg (le_of_lt hk), neg_sub]
  inada_top := by
    have h := (tendsto_rpow_neg_atTop (sub_pos.2 h1)).const_mul α
    rw [mul_zero] at h
    refine h.congr' ?_
    filter_upwards [eventually_gt_atTop 0] with k hk
    rw [(Real.hasDerivAt_rpow_const (Or.inl (ne_of_gt hk))).deriv, neg_sub]

/-- Entry 62, **capital per effective worker**: let capital obey `K' = s F(K, A L) - δ K`, let technology
and labour grow at the rates `g` and `n`, and let `F` have constant returns to scale. Then `k = K / (A L)`
obeys `k' = s f(k) - (n + g + δ) k` with `f(k) = F(k, 1)`. -/
theorem per_effective_worker {F : ℝ → ℝ → ℝ} (hF : ∀ c K N, 0 < c → F (c * K) (c * N) = c * F K N)
    {s δ n g t : ℝ} {K A L : ℝ → ℝ} (hA0 : 0 < A t) (hL0 : 0 < L t)
    (hK : HasDerivAt K (s * F (K t) (A t * L t) - δ * K t) t)
    (hA : HasDerivAt A (g * A t) t) (hL : HasDerivAt L (n * L t) t) :
    HasDerivAt (fun t => K t / (A t * L t))
      (s * F (K t / (A t * L t)) 1 - (n + g + δ) * (K t / (A t * L t))) t := by
  have hN : 0 < A t * L t := mul_pos hA0 hL0
  have h1 := hF (A t * L t) (K t / (A t * L t)) 1 hN
  rw [mul_div_cancel₀ _ hN.ne', mul_one] at h1
  refine (hK.div (hA.mul hL) hN.ne').congr_deriv ?_
  simp only [Pi.mul_apply]
  rw [h1]
  field_simp
  ring

variable {f : ℝ → ℝ} (hf : Neoclassical f)
include hf

namespace Neoclassical

theorem diff {k : ℝ} (hk : 0 < k) : DifferentiableAt ℝ f k :=
  ((hf.smooth.contDiffAt (Ioi_mem_nhds hk)).differentiableAt one_ne_zero)

/-- The average product `f(k) / k` is strictly decreasing. -/
theorem average_lt {a b : ℝ} (ha : 0 < a) (hab : a < b) : f b / b < f a / a := by
  have hb := ha.trans hab
  have h := hf.concave.2 (show (0 : ℝ) ∈ Ici 0 from le_refl (0 : ℝ)) (show b ∈ Ici 0 from hb.le) hb.ne
    (sub_pos.2 ((div_lt_one hb).2 hab)) (div_pos ha hb) (sub_add_cancel 1 (a / b))
  simp only [smul_eq_mul, mul_zero, zero_add, hf.zero, div_mul_cancel₀ _ hb.ne'] at h
  rw [lt_div_iff₀ ha]
  calc f b / b * a = a / b * f b := by ring
    _ < f a := h

theorem tangent_lt {k x : ℝ} (hk : 0 < k) (hx : 0 ≤ x) (hne : x ≠ k) :
    f x < f k + deriv f k * (x - k) := by
  rcases lt_or_gt_of_ne hne with h | h
  · have := hf.concave.deriv_lt_slope hx (show k ∈ Ici 0 from hk.le) h (hf.diff hk)
    rw [slope_def_field, lt_div_iff₀ (sub_pos.2 h)] at this
    linarith
  · have := hf.concave.slope_lt_deriv (show k ∈ Ici 0 from hk.le) (show x ∈ Ici 0 from hx) h
      (hf.diff hk)
    rw [slope_def_field, div_lt_iff₀ (sub_pos.2 h)] at this
    linarith

/-- Entry 62, **existence and uniqueness of the steady state** `k* > 0` with `s f(k*) = m k*`. -/
theorem steady_state {s m : ℝ} (hs : 0 < s) (hm : 0 < m) : ∃! k, 0 < k ∧ s * f k = m * k := by
  obtain ⟨a, ha1, ha0⟩ := ((hf.inada_zero.eventually_gt_atTop (m / s)).and
    self_mem_nhdsWithin).exists
  have ha0 : 0 < a := ha0
  have hga : m * a ≤ s * f a := by
    have := hf.tangent_lt ha0 le_rfl ha0.ne
    rw [hf.zero] at this
    have h2 : m < s * deriv f a := by rw [div_lt_iff₀ hs] at ha1; linarith
    nlinarith
  obtain ⟨c, hc1, hc0⟩ := ((hf.inada_top.eventually_lt_const (show 0 < m / (2 * s) by positivity)).and
    (eventually_gt_atTop 0)).exists
  obtain ⟨b, hb1, hb2, hb3⟩ := ((eventually_ge_atTop (2 * s * f c / m)).and
    ((eventually_gt_atTop c).and (eventually_ge_atTop a))).exists
  have hgb : s * f b ≤ m * b := by
    have h1 := hf.tangent_lt hc0 (hc0.trans hb2).le hb2.ne'
    rw [lt_div_iff₀ (by positivity)] at hc1
    rw [div_le_iff₀ hm] at hb1
    have h2 : 0 < b - c := sub_pos.2 hb2
    nlinarith [mul_lt_mul_of_pos_right hc1 h2, mul_lt_mul_of_pos_left h1 hs, mul_pos hm hc0]
  have hcont : ContinuousOn (fun k => s * f k - m * k) (Icc a b) :=
    ((hf.cont.mono fun x (hx : x ∈ Icc a b) => ha0.le.trans hx.1).const_mul s).sub (by fun_prop)
  obtain ⟨k, hk, hk0⟩ := intermediate_value_Icc' hb3 hcont
    (show (0 : ℝ) ∈ Icc _ _ from ⟨sub_nonpos.2 hgb, sub_nonneg.2 hga⟩)
  refine ⟨k, ⟨ha0.trans_le hk.1, sub_eq_zero.1 hk0⟩, ?_⟩
  rintro l ⟨hl0, hl⟩
  have hk' : s * f k = m * k := sub_eq_zero.1 hk0
  have hkp := ha0.trans_le hk.1
  have e : ∀ x, 0 < x → s * f x = m * x → f x / x = m / s := fun x hx h => by
    rw [div_eq_div_iff hx.ne' hs.ne']; linarith
  rcases lt_trichotomy l k with h | h | h
  · have := hf.average_lt hl0 h
    rw [e l hl0 hl, e k hkp hk'] at this; exact absurd this (lt_irrefl _)
  · exact h
  · have := hf.average_lt hkp h
    rw [e l hl0 hl, e k hkp hk'] at this; exact absurd this (lt_irrefl _)

theorem growth_pos {s m k x : ℝ} (hs : 0 < s) (hk : 0 < k) (h : s * f k = m * k) (hx : 0 < x)
    (hxk : x < k) : 0 < s * f x - m * x := by
  have h1 := hf.average_lt hx hxk
  rw [div_lt_div_iff₀ hk hx] at h1
  have h2 : 0 < (s * f x - m * x) * k := by nlinarith [mul_lt_mul_of_pos_left h1 hs]
  exact pos_of_mul_pos_left h2 hk.le

theorem growth_neg {s m k x : ℝ} (hs : 0 < s) (hk : 0 < k) (h : s * f k = m * k)
    (hxk : k < x) : s * f x - m * x < 0 := by
  have h1 := hf.average_lt hk hxk
  have hx := hk.trans hxk
  rw [div_lt_div_iff₀ hx hk] at h1
  have h2 : (s * f x - m * x) * k < 0 := by nlinarith [mul_lt_mul_of_pos_left h1 hs]
  exact neg_of_mul_neg_left h2 hk.le

theorem field (s m : ℝ) :
    Field (fun _ k => s * f k - m * k) ((univ : Set ℝ) ×ˢ Ioi (0 : ℝ)) :=
  Field.of_contDiffOn isOpen_Ioi
    ((contDiffOn_const.mul hf.smooth).sub (contDiffOn_const.mul contDiffOn_id))

/-- Entry 62, **global stability of the steady state**: for every initial capital `k₀ > 0` the equation
`k' = s f(k) - m k` has a maximal solution in `k > 0`. Each such solution exists for all later times,
its distance to the steady state `k*` never increases, and it converges to `k*`. -/
theorem global_stability {s m ks : ℝ} (hs : 0 < s) (hks : 0 < ks) (h : s * f ks = m * ks)
    {k₀ : ℝ} (hk₀ : 0 < k₀) :
    (∃ J k, AMax (fun k => s * f k - m * k) (Ioi 0) 0 k₀ J k) ∧
    ∀ J k, AMax (fun k => s * f k - m * k) (Ioi 0) 0 k₀ J k →
      Ici 0 ⊆ J ∧ (∀ t₁ t₂, 0 ≤ t₁ → t₁ ≤ t₂ → |k t₂ - ks| ≤ |k t₁ - ks|) ∧
        Tendsto k atTop (𝓝 ks) := by
  have hF := hf.field s m
  refine ⟨exists_maximal hF ⟨mem_univ _, hk₀⟩, fun J k hk => ?_⟩
  have hc : ContinuousOn k J := fun t ht => (hk.1.deriv t ht).continuousAt.continuousWithinAt
  have hpos : ∀ t ∈ J, 0 < k t := fun t ht => (hk.1.graph t ht).2
  have h0J := hk.1.mem
  have hk0 := hk.1.init
  -- a solution that meets the steady state is constant
  have hmeet : ∀ t ∈ J, k t = ks → k₀ = ks := fun t ht hkt => by
    have := (equilibrium_const hF hk ht (by rw [hkt]; linarith)).2 t
    rw [← this, hkt]
  -- hence solutions do not cross it
  have hside : ∀ t ∈ J, (k₀ < ks → k t < ks) ∧ (ks < k₀ → ks < k t) := by
    intro t ht
    have hsub : uIcc 0 t ⊆ J := hk.1.conn.uIcc_subset h0J ht
    have hiv := intermediate_value_uIcc (hc.mono hsub)
    constructor
    · intro hlt
      by_contra hge
      obtain ⟨r, hr, hr'⟩ := hiv (show ks ∈ uIcc (k 0) (k t) from
        mem_uIcc.2 (Or.inl ⟨hk0 ▸ hlt.le, not_lt.1 hge⟩))
      exact hlt.ne (hmeet r (hsub hr) hr')
    · intro hlt
      by_contra hge
      obtain ⟨r, hr, hr'⟩ := hiv (show ks ∈ uIcc (k 0) (k t) from
        mem_uIcc.2 (Or.inr ⟨not_lt.1 hge, hk0 ▸ hlt.le⟩))
      exact hlt.ne' (hmeet r (hsub hr) hr')
  have hdiff : DifferentiableOn ℝ k (interior J) := fun t ht =>
    (hk.1.deriv t (interior_subset ht)).differentiableAt.differentiableWithinAt
  -- a limit in `k > 0` is the steady state
  have hlimit : Ici 0 ⊆ J → ∀ p, 0 < p → Tendsto k atTop (𝓝 p) → p = ks := by
    intro hJ p hp hl
    have h1 := limit_equilibrium hF hk hJ hp hl
    rcases lt_trichotomy p ks with h2 | h2 | h2
    · exact absurd h1 (hf.growth_pos hs hks h hp h2).ne'
    · exact h2
    · exact absurd h1 (hf.growth_neg hs hks h h2).ne
  -- `t ↦ k (max t 0)` is a convenient extension to all times
  have hext : ∀ p, Tendsto (fun t => k (max t 0)) atTop (𝓝 p) → Tendsto k atTop (𝓝 p) := by
    intro p hp
    refine hp.congr' ?_
    filter_upwards [eventually_ge_atTop 0] with t ht
    rw [max_eq_left ht]
  rcases lt_trichotomy k₀ ks with hlt | heq | hgt
  · have hmono : MonotoneOn k J := by
      refine monotoneOn_of_deriv_nonneg hk.1.conn.convex hc hdiff fun t ht => ?_
      have ht := interior_subset ht
      rw [(hk.1.deriv t ht).deriv]
      exact (hf.growth_pos hs hks h (hpos t ht) ((hside t ht).1 hlt)).le
    have hJ : Ici 0 ⊆ J := global_of_compact hF hk (C := Icc k₀ ks) isCompact_Icc
      (fun x hx => hk₀.trans_le hx.1) fun t ht ht0 =>
        ⟨hk0 ▸ hmono h0J ht ht0, ((hside t ht).1 hlt).le⟩
    have hlt' : ∀ t, 0 ≤ t → k t < ks := fun t ht => (hside t (hJ ht)).1 hlt
    refine ⟨hJ, fun t₁ t₂ h1 h2 => ?_, ?_⟩
    · have e1 := hlt' t₁ h1
      have e2 := hlt' t₂ (h1.trans h2)
      have e3 := hmono (hJ h1) (hJ (h1.trans h2)) h2
      rw [abs_of_neg (sub_neg.2 e1), abs_of_neg (sub_neg.2 e2)]; linarith
    · have hm : Monotone fun t => k (max t 0) := fun a b hab =>
        hmono (hJ (le_max_right a 0)) (hJ (le_max_right b 0)) (max_le_max_right _ hab)
      have hb : BddAbove (range fun t => k (max t 0)) :=
        ⟨ks, by rintro _ ⟨t, rfl⟩; exact (hlt' _ (le_max_right _ _)).le⟩
      have hl := hext _ (tendsto_atTop_ciSup hm hb)
      have hp : 0 < ⨆ t, k (max t 0) := (hpos _ (hJ (show (0 : ℝ) ≤ max 0 0 from le_max_right 0 0))).trans_le (le_ciSup hb 0)
      rwa [hlimit hJ _ hp hl] at hl
  · have h1 := equilibrium_const hF hk h0J (by rw [hk0, heq]; linarith)
    refine ⟨by rw [h1.1]; exact subset_univ _, fun t₁ t₂ _ _ => by rw [h1.2, h1.2], ?_⟩
    rw [show k = fun _ => ks from funext fun t => (h1.2 t).trans heq]
    exact tendsto_const_nhds
  · have hmono : AntitoneOn k J := by
      refine antitoneOn_of_deriv_nonpos hk.1.conn.convex hc hdiff fun t ht => ?_
      have ht := interior_subset ht
      rw [(hk.1.deriv t ht).deriv]
      exact (hf.growth_neg hs hks h ((hside t ht).2 hgt)).le
    have hJ : Ici 0 ⊆ J := global_of_compact hF hk (C := Icc ks k₀) isCompact_Icc
      (fun x hx => hks.trans_le hx.1) fun t ht ht0 =>
        ⟨((hside t ht).2 hgt).le, hk0 ▸ hmono h0J ht ht0⟩
    have hlt' : ∀ t, 0 ≤ t → ks < k t := fun t ht => (hside t (hJ ht)).2 hgt
    refine ⟨hJ, fun t₁ t₂ h1 h2 => ?_, ?_⟩
    · have e1 := hlt' t₁ h1
      have e2 := hlt' t₂ (h1.trans h2)
      have e3 := hmono (hJ h1) (hJ (h1.trans h2)) h2
      rw [abs_of_pos (sub_pos.2 e1), abs_of_pos (sub_pos.2 e2)]; linarith
    · have hm : Antitone fun t => k (max t 0) := fun a b hab =>
        hmono (hJ (le_max_right a 0)) (hJ (le_max_right b 0)) (max_le_max_right _ hab)
      have hb : ks ∈ lowerBounds (range fun t => k (max t 0)) := by
        rintro _ ⟨t, rfl⟩; exact (hlt' _ (le_max_right _ _)).le
      have hl := hext _ (tendsto_atTop_ciInf hm ⟨ks, hb⟩)
      have hp : 0 < ⨅ t, k (max t 0) := hks.trans_le (le_ciInf fun t => hb ⟨t, rfl⟩)
      rwa [hlimit hJ _ hp hl] at hl

/-- Entry 62, **the golden rule**: there is exactly one capital stock `k_g > 0` with `f'(k_g) = m`. It is
the steady state of the saving rate `s_g = f'(k_g) k_g / f(k_g)`, which lies strictly between `0` and
`1`, and steady state consumption `(1 - s) f(k)` is smaller for every other saving rate `s`. -/
theorem golden_rule {m : ℝ} (hm : 0 < m) :
    (∃! k, 0 < k ∧ deriv f k = m) ∧
    ∀ kg, 0 < kg → deriv f kg = m →
      let sg := deriv f kg * kg / f kg
      0 < sg ∧ sg < 1 ∧ sg * f kg = m * kg ∧
        ∀ s k, 0 < s → 0 < k → s * f k = m * k → s ≠ sg → (1 - s) * f k < (1 - sg) * f kg := by
  have hanti : StrictAntiOn (deriv f) (Ioi 0) :=
    (hf.concave.subset Ioi_subset_Ici_self (convex_Ioi 0)).strictAntiOn_deriv fun x hx => hf.diff hx
  refine ⟨?_, fun kg hkg hd => ?_⟩
  · obtain ⟨a, ha1, ha0⟩ := ((hf.inada_zero.eventually_gt_atTop m).and self_mem_nhdsWithin).exists
    have ha0 : 0 < a := ha0
    obtain ⟨b, hb1, hb2⟩ := ((hf.inada_top.eventually_lt_const hm).and (eventually_ge_atTop a)).exists
    have hcont : ContinuousOn (deriv f) (Icc a b) :=
      (hf.smooth.continuousOn_deriv_of_isOpen isOpen_Ioi le_rfl).mono
        fun x hx => ha0.trans_le hx.1
    obtain ⟨k, hk, hk'⟩ := intermediate_value_Icc' hb2 hcont
      (show m ∈ Icc _ _ from ⟨hb1.le, ha1.le⟩)
    have hk0 := ha0.trans_le hk.1
    exact ⟨k, ⟨hk0, hk'⟩, fun l hl => hanti.injOn hl.1 hk0 (hl.2.trans hk'.symm)⟩
  · have h1 := hf.tangent_lt hkg le_rfl hkg.ne
    rw [hf.zero, hd] at h1
    have h2 : m * kg < f kg := by linarith
    have h3 : 0 < f kg := (mul_pos hm hkg).trans h2
    have h4 : deriv f kg * kg / f kg * f kg = m * kg := by rw [div_mul_cancel₀ _ h3.ne', hd]
    refine ⟨by rw [hd]; positivity, by rw [hd, div_lt_one h3]; exact h2, h4,
      fun s k hs hk hsk hne => ?_⟩
    have hkk : k ≠ kg := by
      rintro rfl
      exact hne (mul_right_cancel₀ h3.ne' (hsk.trans h4.symm))
    have h5 := hf.tangent_lt hkg hk.le hkk
    rw [hd] at h5
    rw [sub_mul, sub_mul, h4, hsk]; linarith

end Neoclassical

end Discipline.Solow
