import Thousand.Complex2SokhotskiCurve
import Undergrad.ComplexPrimitive
import Undergrad.ODEDependence

/-!
# The Poincaré–Bendixson theorem

The plane is `ℂ` with its real structure. The Jordan curve theorem is replaced by winding numbers: an arc of an
orbit between two consecutive crossings of a transversal, closed by a piece of the transversal, is a closed curve
whose winding number jumps across the transversal, so that the orbit cannot cross this piece again.
-/

set_option autoImplicit false

open Filter Topology Set Undergrad.ODE Undergrad.Contour Undergrad.Primitive

namespace Thousand.PoincareBendixson

/-! ## Winding numbers of an arc closed by a segment -/

/-- An arc closed by the segment between its ends. -/
theorem exists_closed {γ : ℝ → ℂ} {a b : ℝ} (h₁ : IsCurve γ a b) :
    ∃ (δ : ℝ → ℂ) (e : ℝ), IsCurve δ a e ∧ δ a = δ e ∧
      δ '' Icc a e = γ '' Icc a b ∪ segment ℝ (γ b) (γ a) ∧
      ∀ F : ℂ → ℂ, ContinuousOn F (δ '' Icc a e) → contourIntegral F δ a e =
        contourIntegral F γ a b + contourIntegral F (fun t : ℝ => γ b + t * (γ a - γ b)) 0 1 := by
  have hab := h₁.le
  set η : ℝ → ℂ := fun t => γ b + t * (γ a - γ b) with hη
  have h₃ := isCurve_shift (isCurve_segment (γ b) (γ a)) (0 - b)
  have hi (F : ℂ → ℂ) := contourIntegral_shift F η 0 1 (0 - b)
  simp only [sub_sub_cancel] at h₃ hi
  set e' : ℝ := 1 - (0 - b) with he'
  have hbe : b ≤ e' := by linarith
  set δ : ℝ → ℂ := fun t ↦ if t ≤ b then γ t else η (t + (0 - b)) with hδ
  have e1 : EqOn δ γ (Icc a b) := fun t ht ↦ by simp [hδ, ht.2]
  have e2 : EqOn δ (fun t ↦ η (t + (0 - b))) (Icc b e') := fun t ht ↦ by
    rcases ht.1.eq_or_lt with rfl | h
    · simp [hδ, hη]
    · simp [hδ, not_le.2 h]
  have hun : Icc a b ∪ Icc b e' = Icc a e' := Icc_union_Icc_eq_Icc hab hbe
  have hδ1 : IsCurve δ a b := ⟨h₁.continuousOn.congr e1,
    congr_Ioo h₁.piecewise (e1.mono Ioo_subset_Icc_self)⟩
  have hδ2 : IsCurve δ b e' := ⟨h₃.continuousOn.congr e2,
    congr_Ioo h₃.piecewise (e2.mono Ioo_subset_Icc_self)⟩
  refine ⟨δ, e', ⟨?_, hδ1.piecewise.trans hδ2.piecewise⟩, ?_, ?_, fun F hF => ?_⟩
  · rw [← hun]
    exact hδ1.continuousOn.union_of_isClosed hδ2.continuousOn isClosed_Icc isClosed_Icc
  · rw [e1 (left_mem_Icc.2 hab), e2 (right_mem_Icc.2 hbe)]
    simp [he', hη]
  · rw [← hun, image_union, e1.image_eq, e2.image_eq]
    congr 1
    rw [segment_eq_image']
    ext z
    constructor
    · rintro ⟨t, ht, rfl⟩
      exact ⟨t + (0 - b), ⟨by linarith [ht.1], by linarith [ht.2]⟩, by simp [hη]⟩
    · rintro ⟨t, ht, rfl⟩
      exact ⟨t + b, ⟨by linarith [ht.1], by linarith [ht.2]⟩, by simp [hη]⟩
  · rw [← contourIntegral_add_adjacent hδ1 hδ2 hF,
      contourIntegral_congr_Ioo F hab (e1.mono Ioo_subset_Icc_self),
      contourIntegral_congr_Ioo F hbe (e2.mono Ioo_subset_Icc_self), hi]

theorem xI_ne (x ε : ℝ) (hε : 0 < ε) : (x : ℂ) * Complex.I - ε ≠ 0 ∧ (x : ℂ) * Complex.I + ε ≠ 0 := by
  constructor <;> intro h <;> have := congrArg Complex.re h <;> simp at this <;> linarith

theorem kernel_sub (x ε : ℝ) (hε : 0 < ε) : Complex.I / ((x : ℂ) * Complex.I - ε) -
    Complex.I / ((x : ℂ) * Complex.I + ε) = -2 * Complex.I * (((1 / (1 + (x / ε) ^ 2)) * (1 / ε) : ℝ) : ℂ) := by
  obtain ⟨h1, h2⟩ := xI_ne x ε hε
  have h5 : (ε : ℂ) ≠ 0 := by exact_mod_cast hε.ne'
  have h6 : (ε : ℂ) ^ 2 + (x : ℂ) ^ 2 ≠ 0 := by
    have : (0 : ℝ) < ε ^ 2 + x ^ 2 := by positivity
    exact_mod_cast this.ne'
  have h7 : ((x : ℂ) * Complex.I - ε) * (x * Complex.I + ε) = -((ε : ℂ) ^ 2 + (x : ℂ) ^ 2) := by
    ring_nf; rw [Complex.I_sq]; ring
  have h8 : (1 + ((x : ℂ) / ε) ^ 2) = ((ε : ℂ) ^ 2 + (x : ℂ) ^ 2) / ε ^ 2 := by field_simp
  rw [div_sub_div _ _ h1 h2, h7]
  push_cast
  rw [h8]
  field_simp
  ring

theorem continuous_kernel (c s₀ ε : ℝ) (hε : ε ≠ 0) :
    Continuous fun t : ℝ => Complex.I / (((c * (t - s₀) : ℝ) : ℂ) * Complex.I + (ε : ℂ)) := by
  have h1 : Continuous fun t : ℝ => ((c * (t - s₀) : ℝ) : ℂ) * Complex.I + (ε : ℂ) := by fun_prop
  simp only [div_eq_mul_inv]
  refine (h1.inv₀ fun t h => hε ?_).const_mul _
  have h2 := congrArg Complex.re h
  rw [Complex.add_re, Complex.re_ofReal_mul, Complex.I_re, mul_zero, zero_add] at h2
  exact h2

theorem segment_integral {v q q' p : ℂ} {c s₀ ε : ℝ} (hv : v ≠ 0) (hε : 0 < ε)
    (hq : q' - q = c * Complex.I * v) (hp : p = q + s₀ * (q' - q)) :
    contourIntegral (fun w => 1 / (w - (p + ε * v))) (fun t : ℝ => q + t * (q' - q)) 0 1 -
      contourIntegral (fun w => 1 / (w - (p - ε * v))) (fun t : ℝ => q + t * (q' - q)) 0 1 =
      -2 * Complex.I * ((Real.arctan (c * (1 - s₀) / ε) - Real.arctan (c * (0 - s₀) / ε) : ℝ) : ℂ) := by
  have hderiv (t : ℝ) : deriv (fun t : ℝ => q + t * (q' - q)) t = q' - q := by
    have : HasDerivAt (fun t : ℝ => q + t * (q' - q)) (1 * (q' - q)) t :=
      ((Complex.ofRealCLM.hasDerivAt (x := t)).mul_const _).const_add q
    rw [this.deriv, one_mul]
  have hx1 (t : ℝ) : (q' - q) * (1 / (q + t * (q' - q) - (p + ε * v))) =
      c * (Complex.I / (((c * (t - s₀) : ℝ) : ℂ) * Complex.I - ε)) := by
    have h1 := (xI_ne (c * (t - s₀)) ε hε).1
    have : q + t * (q' - q) - (p + ε * v) = (((c * (t - s₀) : ℝ) : ℂ) * Complex.I - ε) * v := by
      rw [hp, hq]; push_cast; ring
    rw [this, hq]
    generalize (((c * (t - s₀) : ℝ) : ℂ) * Complex.I - ε) = d at h1 ⊢
    field_simp
  have hx2 (t : ℝ) : (q' - q) * (1 / (q + t * (q' - q) - (p - ε * v))) =
      c * (Complex.I / (((c * (t - s₀) : ℝ) : ℂ) * Complex.I + ε)) := by
    have h1 := (xI_ne (c * (t - s₀)) ε hε).2
    have : q + t * (q' - q) - (p - ε * v) = (((c * (t - s₀) : ℝ) : ℂ) * Complex.I + ε) * v := by
      rw [hp, hq]; push_cast; ring
    rw [this, hq]
    generalize (((c * (t - s₀) : ℝ) : ℂ) * Complex.I + ε) = d at h1 ⊢
    field_simp
  simp only [contourIntegral, hderiv, smul_eq_mul, hx1, hx2]
  have hc1 : Continuous fun t : ℝ => (c : ℂ) * (Complex.I / (((c * (t - s₀) : ℝ) : ℂ) * Complex.I - ε)) := by
    simpa [sub_eq_add_neg] using (continuous_kernel c s₀ (-ε) (neg_ne_zero.2 hε.ne')).const_mul _
  have hc2 : Continuous fun t : ℝ => (c : ℂ) * (Complex.I / (((c * (t - s₀) : ℝ) : ℂ) * Complex.I + ε)) :=
    (continuous_kernel c s₀ ε hε.ne').const_mul _
  rw [← intervalIntegral.integral_sub (hc1.intervalIntegrable _ _) (hc2.intervalIntegrable _ _)]
  have hF (t : ℝ) : HasDerivAt (fun t : ℝ => -2 * Complex.I * ((Real.arctan (c * (t - s₀) / ε) : ℝ) : ℂ))
      ((c : ℂ) * (Complex.I / (((c * (t - s₀) : ℝ) : ℂ) * Complex.I - ε)) -
        (c : ℂ) * (Complex.I / (((c * (t - s₀) : ℝ) : ℂ) * Complex.I + ε))) t := by
    have h1 : HasDerivAt (fun t : ℝ => c * (t - s₀) / ε) (c * 1 / ε) t :=
      (((hasDerivAt_id t).sub_const s₀).const_mul c).div_const ε
    have h2 := (h1.arctan.ofReal_comp).const_mul (-2 * Complex.I)
    refine h2.congr_deriv ?_
    rw [← mul_sub, kernel_sub _ _ hε]
    push_cast; ring
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ => hF t)
    ((hc1.sub hc2).intervalIntegrable _ _)]
  push_cast; ring

/-- The integral of `1 / (w - z)` over a segment jumps when `z` crosses the segment. -/
theorem jump {v q q' p : ℂ} {c s₀ : ℝ} (hv : v ≠ 0) (hc : c ≠ 0) (hs : s₀ ∈ Ioo (0 : ℝ) 1)
    (hq : q' - q = c * Complex.I * v) (hp : p = q + s₀ * (q' - q)) :
    ∃ L : ℂ, L ≠ 0 ∧ Tendsto (fun ε : ℝ =>
      contourIntegral (fun w => 1 / (w - (p + ε * v))) (fun t : ℝ => q + t * (q' - q)) 0 1 -
      contourIntegral (fun w => 1 / (w - (p - ε * v))) (fun t : ℝ => q + t * (q' - q)) 0 1)
      (𝓝[>] 0) (𝓝 L) := by
  have hpi := Real.pi_pos
  have hinv : Tendsto (fun ε : ℝ => ε⁻¹) (𝓝[>] 0) atTop := tendsto_inv_nhdsGT_zero
  have htop (k : ℝ) (hk : 0 < k) : Tendsto (fun ε : ℝ => Real.arctan (k / ε)) (𝓝[>] 0) (𝓝 (Real.pi / 2)) :=
    (tendsto_nhdsWithin_iff.1 Real.tendsto_arctan_atTop).1.comp (hinv.const_mul_atTop hk)
  have hbot (k : ℝ) (hk : k < 0) : Tendsto (fun ε : ℝ => Real.arctan (k / ε)) (𝓝[>] 0) (𝓝 (-(Real.pi / 2))) :=
    (tendsto_nhdsWithin_iff.1 Real.tendsto_arctan_atBot).1.comp (hinv.const_mul_atTop_of_neg hk)
  have key : ∃ l : ℝ, l ≠ 0 ∧ Tendsto (fun ε : ℝ => Real.arctan (c * (1 - s₀) / ε) -
      Real.arctan (c * (0 - s₀) / ε)) (𝓝[>] 0) (𝓝 l) := by
    have h1 : 0 < 1 - s₀ := by linarith [hs.2]
    have h0 : 0 - s₀ < 0 := by linarith [hs.1]
    rcases lt_or_gt_of_ne hc with h | h
    · exact ⟨_, by linarith, (hbot _ (mul_neg_of_neg_of_pos h h1)).sub (htop _ (mul_pos_of_neg_of_neg h h0))⟩
    · exact ⟨_, by linarith, (htop _ (mul_pos h h1)).sub (hbot _ (mul_neg_of_pos_of_neg h h0))⟩
  obtain ⟨l, hl, hlim⟩ := key
  refine ⟨-2 * Complex.I * (l : ℂ), by simp [hl], ?_⟩
  refine (((Complex.continuous_ofReal.tendsto l).comp hlim).const_mul (-2 * Complex.I)).congr' ?_
  filter_upwards [self_mem_nhdsWithin] with ε hε
  exact (segment_integral hv hε hq hp).symm

/-! ## Flows and transversals -/

/-- `Φ x` is the maximal solution of `x' = f x` in `Ω` with `Φ x 0 = x`, defined on `I x`. -/
structure IsFlow (f : ℂ → ℂ) (Ω : Set ℂ) (I : ℂ → Set ℝ) (Φ : ℂ → ℝ → ℂ) : Prop where
  isOpen : IsOpen Ω
  field : Field (fun _ => f) (univ ×ˢ Ω)
  max : ∀ x ∈ Ω, AMax f Ω 0 x (I x) (Φ x)

variable {f : ℂ → ℂ} {Ω : Set ℂ} {I : ℂ → Set ℝ} {Φ : ℂ → ℝ → ℂ} {x : ℂ}

namespace IsFlow

theorem zero_mem (h : IsFlow f Ω I Φ) (hx : x ∈ Ω) : (0 : ℝ) ∈ I x := (h.max x hx).1.mem

theorem init (h : IsFlow f Ω I Φ) (hx : x ∈ Ω) : Φ x 0 = x := (h.max x hx).1.init

theorem mem (h : IsFlow f Ω I Φ) (hx : x ∈ Ω) {t : ℝ} (ht : t ∈ I x) : Φ x t ∈ Ω :=
  ((h.max x hx).1.graph t ht).2

theorem deriv (h : IsFlow f Ω I Φ) (hx : x ∈ Ω) {t : ℝ} (ht : t ∈ I x) :
    HasDerivAt (Φ x) (f (Φ x t)) t := (h.max x hx).1.deriv t ht

theorem add (h : IsFlow f Ω I Φ) (hx : x ∈ Ω) {s : ℝ} (hs : s ∈ I x) (t : ℝ) :
    (s + t ∈ I x ↔ t ∈ I (Φ x s)) ∧ (s + t ∈ I x → Φ x (s + t) = Φ (Φ x s) t) := by
  rw [add_comm s t]
  exact flow_add h.field (h.max x hx) hs (h.max _ (h.mem hx hs)) t

theorem cont (h : IsFlow f Ω I Φ) (hx : x ∈ Ω) {t : ℝ} (ht : t ∈ I x) :
    (∀ᶠ p : ℝ × ℂ in 𝓝 (t, x), p.2 ∈ Ω ∧ p.1 ∈ I p.2) ∧
      ContinuousAt (fun p : ℝ × ℂ => Φ p.2 p.1) (t, x) := by
  obtain ⟨h1, h2⟩ := flow_continuous h.field h.max
  have h3 := h1.mem_nhds (show (t, x) ∈ {p : ℝ × ℂ | p.2 ∈ Ω ∧ p.1 ∈ I p.2} from ⟨hx, ht⟩)
  exact ⟨h3, h2.continuousAt h3⟩

/-- Time reversal. -/
theorem rev (h : IsFlow f Ω I Φ) (hf : Field (fun _ => -f) (univ ×ˢ Ω)) :
    IsFlow (-f) Ω (fun x => Neg.neg ⁻¹' I x) (fun x t => Φ x (-t)) := by
  refine ⟨h.isOpen, hf, fun x hx => ?_⟩
  have h3 := (h.max x hx).rev
  have e : ((fun p : ℝ × ℂ => (-p.1, p.2)) ⁻¹' (univ ×ˢ Ω)) = univ ×ˢ Ω := by ext; simp
  rw [e, neg_zero] at h3
  exact h3

end IsFlow

/-- The real linear form `z ↦ ⟨v, z⟩` on the plane. -/
noncomputable def ell (v : ℂ) : ℂ →L[ℝ] ℝ := v.re • Complex.reCLM + v.im • Complex.imCLM

theorem ell_apply (v z : ℂ) : ell v z = v.re * z.re + v.im * z.im := by simp [ell]

/-- `B` is an open convex set in `Ω` in which the field crosses the lines `⟨v, z⟩ = c` in the positive
direction. -/
structure Box (f : ℂ → ℂ) (Ω B : Set ℂ) (v : ℂ) : Prop where
  isOpen : IsOpen B
  convex : Convex ℝ B
  sub : B ⊆ Ω
  pos : ∀ z ∈ B, 0 < ell v (f z)

variable {B : Set ℂ} {v : ℂ} {c : ℝ}

theorem Box.ne (h : Box f Ω B v) {z : ℂ} (hz : z ∈ B) : v ≠ 0 := by
  rintro rfl; simpa [ell_apply] using h.pos z hz

theorem Box.exists_ball (hΩ : IsOpen Ω) (hf : ContinuousOn f Ω) {y : ℂ} (hy : y ∈ Ω) (h0 : f y ≠ 0) :
    ∃ r > 0, Box f Ω (Metric.ball y r) (f y) := by
  have h1 : 0 < ell (f y) (f y) := by
    rw [ell_apply]
    have := Complex.normSq_pos.2 h0
    rwa [Complex.normSq_apply] at this
  have h2 : ContinuousAt (fun z => ell (f y) (f z)) y :=
    (ell (f y)).continuous.continuousAt.comp (hf.continuousAt (hΩ.mem_nhds hy))
  obtain ⟨r, hr, h3⟩ := Metric.eventually_nhds_iff_ball.1
    ((h2.eventually (lt_mem_nhds h1)).and (hΩ.mem_nhds hy))
  exact ⟨r, hr, Metric.isOpen_ball, convex_ball y r, fun z hz => (h3 z hz).2, fun z hz => (h3 z hz).1⟩

/-- Short orbit pieces that start near a point of a box stay in the box and go forward. -/
theorem Box.short (hB : Box f Ω B v) (h : IsFlow f Ω I Φ) (hx : x ∈ B) :
    ∃ ε > 0, ∀ p ∈ Metric.ball x ε, (∀ r ∈ Ioo (-ε) ε, r ∈ I p ∧ Φ p r ∈ B) ∧ p ∈ Ω ∧
      StrictMonoOn (fun r => ell v (Φ p r)) (Ioo (-ε) ε) := by
  have hxΩ := hB.sub hx
  obtain ⟨h1, h2⟩ := h.cont hxΩ (h.zero_mem hxΩ)
  have h3 : ∀ᶠ p : ℝ × ℂ in 𝓝 ((0 : ℝ), x), Φ p.2 p.1 ∈ B :=
    h2.eventually (by
      change ∀ᶠ y in 𝓝 (Φ x 0), y ∈ B
      rw [h.init hxΩ]; exact hB.isOpen.mem_nhds hx)
  obtain ⟨ε, hε, h4⟩ := Metric.eventually_nhds_iff_ball.1 (h1.and h3)
  refine ⟨ε, hε, fun p hp => ?_⟩
  have h5 : ∀ r ∈ Ioo (-ε) ε, (p ∈ Ω ∧ r ∈ I p) ∧ Φ p r ∈ B := fun r hr => h4 (r, p) (by
    rw [← ball_prod_same]
    exact ⟨by rw [Metric.mem_ball, dist_zero_right, Real.norm_eq_abs, abs_lt]; exact hr, hp⟩)
  refine ⟨fun r hr => ⟨(h5 r hr).1.2, (h5 r hr).2⟩, (h5 0 ⟨by linarith, hε⟩).1.1, ?_⟩
  have hd : ∀ r ∈ Ioo (-ε) ε, HasDerivAt (fun r => ell v (Φ p r)) (ell v (f (Φ p r))) r := fun r hr =>
    (ell v).hasFDerivAt.comp_hasDerivAt r (h.deriv (h5 r hr).1.1 (h5 r hr).1.2)
  refine strictMonoOn_of_deriv_pos (convex_Ioo _ _)
    (fun r hr => (hd r hr).continuousAt.continuousWithinAt) fun r hr => ?_
  rw [interior_Ioo] at hr
  rw [(hd r hr).deriv]
  exact hB.pos _ (h5 r hr).2

/-- An orbit crosses a transversal in isolated times, in the positive direction. -/
theorem Box.cross (hB : Box f Ω B v) (h : IsFlow f Ω I Φ) (hx : x ∈ Ω) {t : ℝ} (ht : t ∈ I x)
    (htB : Φ x t ∈ B) (hc : ell v (Φ x t) = c) :
    ∃ ε > 0, ∀ r, 0 < r → r < ε → t + r ∈ I x ∧ t - r ∈ I x ∧ Φ x (t + r) = Φ (Φ x t) r ∧
      Φ x (t + r) ∈ B ∧ Φ x (t - r) ∈ B ∧ c < ell v (Φ x (t + r)) ∧ ell v (Φ x (t - r)) < c := by
  obtain ⟨ε, hε, h1⟩ := hB.short h htB
  obtain ⟨h2, -, h3⟩ := h1 _ (Metric.mem_ball_self hε)
  have h0 : ell v (Φ (Φ x t) 0) = c := by rw [h.init (hB.sub htB), hc]
  refine ⟨ε, hε, fun r hr hrε => ?_⟩
  have hr1 : r ∈ Ioo (-ε) ε := ⟨by linarith, hrε⟩
  have hr2 : -r ∈ Ioo (-ε) ε := ⟨by linarith, by linarith⟩
  have h00 : (0 : ℝ) ∈ Ioo (-ε) ε := ⟨by linarith, hε⟩
  obtain ⟨a1, a2⟩ := h.add hx ht r
  obtain ⟨b1, b2⟩ := h.add hx ht (-r)
  have a3 := a1.2 (h2 r hr1).1
  have b3 := b1.2 (h2 _ hr2).1
  rw [← sub_eq_add_neg] at b2 b3
  rw [b2 b3, a2 a3]
  refine ⟨a3, b3, rfl, (h2 r hr1).2, (h2 _ hr2).2, ?_, ?_⟩
  · rw [← h0]; exact h3 h00 hr1 hr
  · rw [← h0]; exact h3 hr2 h00 (by linarith)

theorem I_mul_apply {q q' : ℂ} (hv : v ≠ 0) (h : ell v q = ell v q') :
    ∃ a : ℝ, q' - q = a * Complex.I * v := by
  have hn : v.re * v.re + v.im * v.im ≠ 0 := by
    have := (Complex.normSq_pos.2 hv).ne'
    rwa [Complex.normSq_apply] at this
  rw [ell_apply, ell_apply] at h
  obtain ⟨a, ha⟩ : ∃ a : ℝ, a * (v.re * v.re + v.im * v.im) = v.re * (q'.im - q.im) - v.im * (q'.re - q.re) :=
    ⟨_, div_mul_cancel₀ _ hn⟩
  refine ⟨a, ?_⟩
  apply Complex.ext
  · have : q'.re - q.re = -(a * v.im) := by
      apply mul_left_cancel₀ hn; linear_combination (-v.re) * h + v.im * ha
    simpa using this
  · have : q'.im - q.im = a * v.re := by
      apply mul_left_cancel₀ hn; linear_combination (-v.im) * h - v.re * ha
    simpa using this

theorem IsFlow.isCurve (h : IsFlow f Ω I Φ) (hx : x ∈ Ω) {a b : ℝ} (hab : a ≤ b) (ha : a ∈ I x)
    (hb : b ∈ I x) : IsCurve (Φ x) a b := by
  have hsub : Icc a b ⊆ I x := (h.max x hx).1.conn.out ha hb
  have hc : ContinuousOn (Φ x) (I x) := fun t ht => (h.deriv hx ht).continuousAt.continuousWithinAt
  have hd : ContDiffOn ℝ 1 (Φ x) (I x) := by
    rw [show (1 : WithTop ℕ∞) = 0 + 1 by simp, contDiffOn_succ_iff_deriv_of_isOpen (h.max x hx).1.isOpen]
    refine ⟨fun t ht => (h.deriv hx ht).differentiableAt.differentiableWithinAt, by simp, ?_⟩
    rw [contDiffOn_zero]
    have h1 : ContinuousOn f Ω := h.field.cont.comp (f := fun z : ℂ => ((0 : ℝ), z)) (by fun_prop)
      fun z hz => ⟨trivial, hz⟩
    exact (h1.comp hc fun t ht => h.mem hx ht).congr fun t ht => (h.deriv hx ht).deriv
  exact ⟨hc.mono hsub, (hd.mono hsub).piecewiseContDiffOn hab⟩

theorem continuousOn_one_div {T : Set ℂ} {z : ℂ} (hz : z ∉ T) : ContinuousOn (fun w => 1 / (w - z)) T := by
  simp only [one_div]
  exact (continuousOn_id.sub continuousOn_const).inv₀ fun w hw h0 => hz (sub_eq_zero.1 h0 ▸ hw)

set_option maxHeartbeats 1000000 in
/-- **No return.** Let an injective orbit cross a transversal at the times `a < b`, and not meet the piece of the
transversal between the two crossing points at the times between `a` and `b`. Then it does not meet this
piece after `b`. -/
theorem Box.no_return (hB : Box f Ω B v) (h : IsFlow f Ω I Φ) (hx : x ∈ Ω) (hinj : InjOn (Φ x) (I x))
    {a b : ℝ} (hab : a < b) (ha : a ∈ I x) (hb : b ∈ I x) (haB : Φ x a ∈ B) (hbB : Φ x b ∈ B)
    (hac : ell v (Φ x a) = c) (hbc : ell v (Φ x b) = c)
    (hno : ∀ t ∈ Ioo a b, Φ x t ∉ segment ℝ (Φ x b) (Φ x a)) :
    ∀ t ∈ I x, b < t → Φ x t ∉ segment ℝ (Φ x b) (Φ x a) := by
  have hIc := (h.max x hx).1.conn
  have hsub : Icc a b ⊆ I x := hIc.out ha hb
  have hcurve := h.isCurve hx hab.le ha hb
  obtain ⟨δ, e, hC, hcl, himg, hint⟩ := exists_closed hcurve
  have hv := hB.ne hbB
  have hvv : 0 < ell v v := by
    rw [ell_apply]
    have := Complex.normSq_pos.2 hv
    rwa [Complex.normSq_apply] at this
  have hne : Φ x a ≠ Φ x b := fun h1 => hab.ne (hinj ha hb h1)
  set K := Φ x '' Icc a b with hK
  set S := segment ℝ (Φ x b) (Φ x a) with hS
  set O := openSegment ℝ (Φ x b) (Φ x a) with hO
  set n := windingNumber δ a e with hn
  have hSB : ∀ z ∈ S, z ∈ B ∧ ell v z = c := by
    intro z hz
    refine ⟨hB.convex.segment_subset hbB haB hz, ?_⟩
    obtain ⟨α, β, -, -, h1, rfl⟩ := hz
    rw [map_add, map_smul, map_smul, hac, hbc, smul_eq_mul, smul_eq_mul, ← add_mul, h1, one_mul]
  have hOS : O ⊆ S := openSegment_subset_segment ℝ _ _
  have hOK : ∀ p ∈ O, p ∉ K := by
    rintro p hp ⟨t, ht, rfl⟩
    rcases ht.1.eq_or_lt with rfl | h1
    · exact hne.symm (right_mem_openSegment_iff.1 hp)
    rcases ht.2.eq_or_lt with rfl | h2
    · exact hne.symm (left_mem_openSegment_iff.1 hp)
    · exact hno t ⟨h1, h2⟩ (hOS hp)
  have hKc : IsCompact K := hcurve.isCompact_image
  have hρ : ∀ p ∈ O, ∃ ρ > 0, Metric.ball p ρ ⊆ Kᶜ := fun p hp =>
    Metric.isOpen_iff.1 hKc.isClosed.isOpen_compl p (hOK p hp)
  choose! ρ hρ0 hρ using hρ
  have hoff : ∀ z, z ∉ K → ell v z ≠ c → z ∈ (δ '' Icc a e)ᶜ := by
    intro z h1 h2 h3
    rw [himg] at h3
    exact h3.elim h1 fun h4 => h2 (hSB z h4).2
  -- the winding number on the two sides of the transversal
  have half : ∀ U : Set ℂ, Convex ℝ U → (∀ z ∈ U, ell v z ≠ c) → ∀ p ∈ O, ∀ z ∈ Metric.ball p (ρ p) ∩ U,
      ∀ w ∈ Metric.ball p (ρ p) ∩ U, n z = n w := fun U hU hUc p hp z hz w hw =>
    windingNumber_eq_of_isPreconnected hC hcl ((convex_ball p (ρ p)).inter hU).isPreconnected
      (fun u hu => hoff u (hρ p hp hu.1) (hUc u hu.2)) hz hw
  have hUp : Convex ℝ (ell v ⁻¹' Ioi c) := (convex_Ioi c).is_linear_preimage (ell v).toLinearMap.isLinear
  have hDn : Convex ℝ (ell v ⁻¹' Iio c) := (convex_Iio c).is_linear_preimage (ell v).toLinearMap.isLinear
  have hell : ∀ p ∈ O, ∀ s : ℝ, ell v (p + s * v) = c + s * ell v v := fun p hp s => by
    rw [map_add, (hSB p (hOS hp)).2, ← Complex.real_smul, map_smul, smul_eq_mul]
  have hnear : ∀ p q : ℂ, ∀ r, p ∈ Metric.ball q r → ∀ᶠ s : ℝ in 𝓝[>] 0,
      p + s * v ∈ Metric.ball q r ∧ p - s * v ∈ Metric.ball q r := by
    intro p q r hp
    have h1 : Tendsto (fun s : ℝ => p + s * v) (𝓝 0) (𝓝 p) := by
      have : Continuous fun s : ℝ => p + s * v := by fun_prop
      simpa using this.tendsto 0
    have h2 : Tendsto (fun s : ℝ => p - s * v) (𝓝 0) (𝓝 p) := by
      have : Continuous fun s : ℝ => p - s * v := by fun_prop
      simpa using this.tendsto 0
    exact nhdsWithin_le_nhds ((h1.eventually (Metric.isOpen_ball.mem_nhds hp)).and
      (h2.eventually (Metric.isOpen_ball.mem_nhds hp)))
  have hex : ∀ p ∈ O, ∀ p' ∈ O, p' ∈ Metric.ball p (ρ p) → ∃ s : ℝ, 0 < s ∧
      (p' + s * v ∈ Metric.ball p (ρ p) ∧ p' - s * v ∈ Metric.ball p (ρ p)) ∧
      (p' + s * v ∈ Metric.ball p' (ρ p') ∧ p' - s * v ∈ Metric.ball p' (ρ p')) := by
    intro p hp p' hp' hpp
    exact ((eventually_mem_nhdsWithin (a := (0 : ℝ)) (s := Ioi 0)).and ((hnear p' p _ hpp).and
      (hnear p' p' _ (Metric.mem_ball_self (hρ0 p' hp'))))).exists
  have hsides : ∀ p ∈ O, ∃ s : ℝ, 0 < s ∧ p + s * v ∈ Metric.ball p (ρ p) ∧ p - s * v ∈ Metric.ball p (ρ p) := by
    intro p hp
    obtain ⟨s, hs, h1, -⟩ := hex p hp p hp (Metric.mem_ball_self (hρ0 p hp))
    exact ⟨s, hs, h1⟩
  choose! σ hσ0 hσ1 hσ2 using hsides
  have hupm : ∀ p ∈ O, ∀ s : ℝ, 0 < s → p + s * v ∈ ell v ⁻¹' Ioi c := fun p hp s hs => by
    rw [mem_preimage, hell p hp, mem_Ioi]; nlinarith
  have hdnm : ∀ p ∈ O, ∀ s : ℝ, 0 < s → p - s * v ∈ ell v ⁻¹' Iio c := fun p hp s hs => by
    have h1 := hell p hp (-s)
    rw [Complex.ofReal_neg, neg_mul, ← sub_eq_add_neg] at h1
    rw [mem_preimage, h1, mem_Iio]; nlinarith
  set up : ℂ → ℂ := fun p => n (p + σ p * v) with hup
  set dn : ℂ → ℂ := fun p => n (p - σ p * v) with hdn
  have hup' : ∀ p ∈ O, ∀ z ∈ Metric.ball p (ρ p), c < ell v z → n z = up p := fun p hp z hz hzc =>
    half _ hUp (fun u hu => ne_of_gt hu) p hp z ⟨hz, hzc⟩ _ ⟨hσ1 p hp, hupm p hp _ (hσ0 p hp)⟩
  have hdn' : ∀ p ∈ O, ∀ z ∈ Metric.ball p (ρ p), ell v z < c → n z = dn p := fun p hp z hz hzc =>
    half _ hDn (fun u hu => ne_of_lt hu) p hp z ⟨hz, hzc⟩ _ ⟨hσ2 p hp, hdnm p hp _ (hσ0 p hp)⟩
  have hOc : IsPreconnected O := (convex_openSegment _ _).isPreconnected
  have hconst : ∀ p ∈ O, ∀ p' ∈ O, up p = up p' ∧ dn p = dn p' := by
    intro p hp p' hp'
    refine hOc.induction₂ (fun p p' => up p = up p' ∧ dn p = dn p') ?_
      (fun _ _ _ _ _ _ h1 h2 => ⟨h1.1.trans h2.1, h1.2.trans h2.2⟩)
      (fun _ _ _ _ h1 => ⟨h1.1.symm, h1.2.symm⟩) hp hp'
    intro p hp
    filter_upwards [nhdsWithin_le_nhds (Metric.ball_mem_nhds p (hρ0 p hp)), self_mem_nhdsWithin] with p' h1 h2
    obtain ⟨s, hs, ⟨h3, h4⟩, h5, h6⟩ := hex p hp p' h2 h1
    exact ⟨(hup' p hp _ h3 (hupm p' h2 s hs)).symm.trans (hup' p' h2 _ h5 (hupm p' h2 s hs)),
      (hdn' p hp _ h4 (hdnm p' h2 s hs)).symm.trans (hdn' p' h2 _ h6 (hdnm p' h2 s hs))⟩
  -- the two values are different
  have hjump : ∀ p ∈ O, up p ≠ dn p := by
    intro p hp heq
    obtain ⟨c', hc'⟩ := I_mul_apply hv (hbc.trans hac.symm)
    have hc0 : c' ≠ 0 := by
      rintro rfl
      exact hne (by simpa [sub_eq_zero] using hc')
    obtain ⟨s₀, hs₀, hps⟩ : p ∈ (fun θ : ℝ => Φ x b + θ • (Φ x a - Φ x b)) '' Ioo 0 1 := by
      rw [← openSegment_eq_image']; exact hp
    obtain ⟨L, hL, hlim⟩ := jump hv hc0 hs₀ hc' (p := p) (by rw [← hps]; simp)
    have hG : ContinuousAt (fun z => contourIntegral (fun w => 1 / (w - z)) (Φ x) a b) p :=
      (differentiableOn_cauchyTransform (f := fun _ => 1) hcurve continuousOn_const).continuousOn.continuousAt
        (hKc.isClosed.isOpen_compl.mem_nhds (hOK p hp))
    have t1 : Tendsto (fun s : ℝ => p + s * v) (𝓝[>] 0) (𝓝 p) := by
      have : Continuous fun s : ℝ => p + s * v := by fun_prop
      simpa using (this.tendsto 0).mono_left nhdsWithin_le_nhds
    have t2 : Tendsto (fun s : ℝ => p - s * v) (𝓝[>] 0) (𝓝 p) := by
      have : Continuous fun s : ℝ => p - s * v := by fun_prop
      simpa using (this.tendsto 0).mono_left nhdsWithin_le_nhds
    have t3 := (((hG.tendsto.comp t1).sub (hG.tendsto.comp t2)).add hlim).const_mul (2 * Real.pi * Complex.I)⁻¹
    have hzero : Tendsto (fun _ : ℝ => (0 : ℂ)) (𝓝[>] 0) (𝓝 ((2 * Real.pi * Complex.I)⁻¹ * L)) := by
      rw [sub_self, zero_add] at t3
      refine t3.congr' ?_
      filter_upwards [self_mem_nhdsWithin, hnear p p _ (Metric.mem_ball_self (hρ0 p hp))] with s hs h1
      have hs : 0 < s := hs
      have hz (z : ℂ) (hz : z ∈ (δ '' Icc a e)ᶜ) : n z = (2 * Real.pi * Complex.I)⁻¹ *
          (contourIntegral (fun w => 1 / (w - z)) (Φ x) a b + contourIntegral (fun w => 1 / (w - z))
            (fun t : ℝ => Φ x b + t * (Φ x a - Φ x b)) 0 1) := by
        rw [hn, windingNumber, hint]
        exact continuousOn_one_div hz
      have h2 := hz _ (hoff _ (hρ p hp h1.1) (ne_of_gt (hupm p hp s hs)))
      have h3 := hz _ (hoff _ (hρ p hp h1.2) (ne_of_lt (hdnm p hp s hs)))
      have h4 := hup' p hp _ h1.1 (hupm p hp s hs)
      have h5 := hdn' p hp _ h1.2 (hdnm p hp s hs)
      have h6 : n (p + s * v) - n (p - s * v) = 0 := by rw [h4, h5, heq, sub_self]
      rw [h2, h3] at h6
      simp only [Function.comp]
      linear_combination h6
    have := tendsto_nhds_unique hzero tendsto_const_nhds
    exact mul_ne_zero (inv_ne_zero Complex.two_pi_I_ne_zero) hL this
  -- after the time `b` the orbit is on the upper side
  have hafter : ∀ p₀ ∈ O, ∀ᶠ s in 𝓝[>] (0 : ℝ), n (Φ x (b + s)) = up p₀ := by
    intro p₀ hp₀
    obtain ⟨ε₁, hε₁, h1⟩ := hB.short h hbB
    obtain ⟨ε₂, hε₂, h2⟩ := hB.cross h hx ha haB hac
    obtain ⟨ε₃, hε₃, h3⟩ := hB.cross h hx hb hbB hbc
    filter_upwards [Ioo_mem_nhdsGT (lt_min hε₁ (lt_min hε₂ hε₃))] with s hs
    have hs1 : s < ε₁ := hs.2.trans_le (min_le_left _ _)
    have hs2 : s < ε₂ := hs.2.trans_le ((min_le_right _ _).trans (min_le_left _ _))
    have hs3 : s < ε₃ := hs.2.trans_le ((min_le_right _ _).trans (min_le_right _ _))
    have hs0 := hs.1
    obtain ⟨b1, -, b2, -, -, b3, -⟩ := h3 s hs0 hs3
    have hbO : Φ x (b + s) ∈ (δ '' Icc a e)ᶜ := by
      refine hoff _ ?_ b3.ne'
      rintro ⟨t, ht, h4⟩
      have := hinj (hsub ht) b1 h4
      linarith [ht.2]
    have hnc : ContinuousAt n (Φ x (b + s)) :=
      (differentiableOn_windingNumber hC).continuousOn.continuousAt
        (hC.isCompact_image.isClosed.isOpen_compl.mem_nhds hbO)
    have hbI : s ∈ I (Φ x b) := (h.add hx hb s).1.1 b1
    have hΦc : ContinuousAt (fun p => Φ p s) (Φ x b) :=
      (h.cont (hB.sub hbB) hbI).2.comp (f := fun p : ℂ => (s, p)) (by fun_prop)
    have hcomp : Tendsto (fun p => n (Φ p s)) (𝓝[O] (Φ x b)) (𝓝 (n (Φ x (b + s)))) := by
      rw [b2] at hnc ⊢
      exact (ContinuousAt.comp (f := fun p => Φ p s) hnc hΦc).tendsto.mono_left nhdsWithin_le_nhds
    have hnebot : (𝓝[O] (Φ x b)).NeBot := by
      rw [← mem_closure_iff_nhdsWithin_neBot, hO, closure_openSegment]
      exact left_mem_segment ℝ _ _
    refine tendsto_nhds_unique hcomp (tendsto_const_nhds.congr' ?_)
    filter_upwards [self_mem_nhdsWithin, nhdsWithin_le_nhds (Metric.ball_mem_nhds _ hε₁)] with p hp hpb
    rw [(hconst p₀ hp₀ p hp).1]
    obtain ⟨c1, -, c2⟩ := h1 p hpb
    have hpΩ : p ∈ Ω := hB.sub (hSB p (hOS hp)).1
    have hpc := (hSB p (hOS hp)).2
    have hpos : ∀ r ∈ Ioc 0 s, c < ell v (Φ p r) := by
      intro r hr
      have := c2 (show (0 : ℝ) ∈ Ioo (-ε₁) ε₁ from ⟨by linarith, hε₁⟩)
        (show r ∈ Ioo (-ε₁) ε₁ from ⟨by linarith [hr.1], by linarith [hr.2]⟩) hr.1
      simpa only [h.init hpΩ, hpc] using this
    have hrI : ∀ r ∈ Icc 0 s, r ∈ I p := fun r hr => (c1 r ⟨by linarith [hr.1], by linarith [hr.2]⟩).1
    have hpath : Φ p '' Ioc 0 s ⊆ (δ '' Icc a e)ᶜ := by
      rintro _ ⟨r, hr, rfl⟩
      refine hoff _ ?_ (hpos r hr).ne'
      rintro ⟨t, ht, h4⟩
      have h5 := orbit_translate h.field (h.max x hx) (h.max p hpΩ) (hsub ht)
        (hrI r (Ioc_subset_Icc_self hr)) h4 (-r)
      rw [neg_add_cancel, h.init hpΩ] at h5
      have h6 := h5.1.2 (h.zero_mem hpΩ)
      have h7 := h5.2 h6
      rw [neg_add_eq_sub] at h6 h7
      rcases lt_trichotomy (t - r) a with h8 | h8 | h8
      · have := (h2 (a - (t - r)) (by linarith) (by linarith [ht.1, hr.2])).2.2.2.2.2.2
        rw [sub_sub_cancel, h7, hpc] at this
        exact lt_irrefl _ this
      · rw [h8] at h7
        exact hOK p hp ⟨a, left_mem_Icc.2 hab.le, h7⟩
      · exact hno _ ⟨h8, by linarith [ht.2, hr.1]⟩ (h7 ▸ hOS hp)
    have hpc' : ContinuousOn (Φ p) (Icc 0 s) := fun r hr =>
      (h.deriv hpΩ (hrI r hr)).continuousAt.continuousWithinAt
    have hconn : IsPreconnected (Φ p '' Ioc 0 s) :=
      isPreconnected_Ioc.image _ (hpc'.mono Ioc_subset_Icc_self)
    -- a point of this path close to `p`
    have hlim : Tendsto (Φ p) (𝓝[>] 0) (𝓝 p) := by
      have := (h.deriv hpΩ (h.zero_mem hpΩ)).continuousAt.tendsto
      rw [h.init hpΩ] at this
      exact this.mono_left nhdsWithin_le_nhds
    obtain ⟨r, hr, hr'⟩ := ((hlim.eventually (Metric.ball_mem_nhds p (hρ0 p hp))).and
      (Ioc_mem_nhdsGT hs0)).exists
    rw [← hup' p hp _ hr (hpos r hr')]
    exact windingNumber_eq_of_isPreconnected hC hcl hconn hpath (mem_image_of_mem _ hr')
      (mem_image_of_mem _ (right_mem_Ioc.2 hs0))
  -- the first return
  intro t₀ ht₀ hbt₀ hret
  obtain ⟨ε, hε, hcr⟩ := hB.cross h hx hb hbB hbc
  have hIbt : Icc b t₀ ⊆ I x := hIc.out hb ht₀
  have hcγ : ContinuousOn (Φ x) (Icc b t₀) := fun t ht => (h.deriv hx (hIbt ht)).continuousAt.continuousWithinAt
  have hSc : IsClosed S := by
    rw [hS, segment_eq_image']
    exact (isCompact_Icc.image (by fun_prop)).isClosed
  set R := {t ∈ Icc (b + ε / 2) t₀ | Φ x t ∈ S} with hR
  have hsmall : ∀ r, 0 < r → r < ε → Φ x (b + r) ∉ S := fun r h1 h2 h3 =>
    (hcr r h1 h2).2.2.2.2.2.1.ne' (hSB _ h3).2
  have hble : b + ε / 2 ≤ t₀ := by
    by_contra! hlt
    exact hsmall (t₀ - b) (by linarith) (by linarith) (by rwa [add_sub_cancel])
  have hRc : IsCompact R :=
    isCompact_Icc.of_isClosed_subset ((hcγ.mono (Icc_subset_Icc_left (by linarith))).preimage_isClosed_of_isClosed
      isClosed_Icc hSc) fun t ht => ht.1
  obtain ⟨t₁, ht₁, hmin⟩ := hRc.exists_isLeast ⟨t₀, ⟨hble, le_rfl⟩, hret⟩
  have hbt₁ : b < t₁ := by linarith [ht₁.1.1]
  have ht₁I : t₁ ∈ I x := hIbt ⟨hbt₁.le, ht₁.1.2⟩
  have hfirst : ∀ t ∈ Ioo b t₁, Φ x t ∉ S := by
    intro t ht h1
    rcases lt_or_ge t (b + ε / 2) with h2 | h2
    · exact hsmall (t - b) (by linarith [ht.1]) (by linarith) (by rwa [add_sub_cancel])
    · exact absurd (hmin ⟨⟨h2, ht.2.le.trans ht₁.1.2⟩, h1⟩) (not_le.2 ht.2)
  have hp₁ : Φ x t₁ ∈ O := by
    have h1 := ht₁.2
    rw [hS, ← insert_endpoints_openSegment] at h1
    rcases h1 with h1 | h1 | h1
    · exact absurd (hinj ht₁I hb h1) hbt₁.ne'
    · exact absurd (hinj ht₁I ha h1) (hab.trans hbt₁).ne'
    · exact h1
  have hconn : IsPreconnected (Φ x '' Ioo b t₁) := isPreconnected_Ioo.image _
    (hcγ.mono fun t ht => ⟨ht.1.le, ht.2.le.trans ht₁.1.2⟩)
  have hpath : Φ x '' Ioo b t₁ ⊆ (δ '' Icc a e)ᶜ := by
    rintro _ ⟨t, ht, rfl⟩ h1
    rw [himg] at h1
    rcases h1 with ⟨s, hs, h2⟩ | h1
    · have := hinj (hsub hs) (hIbt ⟨ht.1.le, ht.2.le.trans ht₁.1.2⟩) h2
      linarith [ht.1, hs.2]
    · exact hfirst t ht h1
  obtain ⟨ε', hε', hcr'⟩ := hB.cross h hx ht₁I (hSB _ ht₁.2).1 (hSB _ ht₁.2).2
  have hlim : Tendsto (fun s => Φ x (t₁ - s)) (𝓝[>] 0) (𝓝 (Φ x t₁)) := by
    have h1 : ContinuousAt (Φ x) (t₁ - 0) := by rw [sub_zero]; exact (h.deriv hx ht₁I).continuousAt
    have h2 := ContinuousAt.comp (f := fun s : ℝ => t₁ - s) (x := 0) h1 (by fun_prop)
    have h3 := h2.tendsto.mono_left (nhdsWithin_le_nhds (s := Ioi 0))
    simp only [Function.comp_def, sub_zero] at h3
    exact h3
  have hmemI : ∀ᶠ s in 𝓝[>] (0 : ℝ), s ∈ Ioo 0 (min ε' (t₁ - b)) :=
    Ioo_mem_nhdsGT (lt_min hε' (sub_pos.2 hbt₁))
  obtain ⟨s, h1, ⟨h2, h3⟩, h4⟩ := ((hafter _ hp₁).and (hmemI.and
    (hlim.eventually (Metric.ball_mem_nhds _ (hρ0 _ hp₁))))).exists
  have h5 : s < ε' := h3.trans_le (min_le_left _ _)
  have h6 : s < t₁ - b := h3.trans_le (min_le_right _ _)
  have h7 := hdn' _ hp₁ _ h4 (hcr' s h2 h5).2.2.2.2.2.2
  refine hjump _ hp₁ (h1.symm.trans (Eq.trans ?_ h7))
  exact windingNumber_eq_of_isPreconnected hC hcl hconn hpath
    (mem_image_of_mem _ ⟨by linarith, by linarith⟩) (mem_image_of_mem _ ⟨by linarith, by linarith⟩)

theorem Box.rev (hB : Box f Ω B v) : Box (-f) Ω B (-v) :=
  ⟨hB.isOpen, hB.convex, hB.sub, fun z hz => by
    have := hB.pos z hz
    rw [ell_apply] at this ⊢
    simpa using this⟩

/-- The orbit does not meet the piece of the transversal before `a` either. -/
theorem Box.no_return_before (hB : Box f Ω B v) (h : IsFlow f Ω I Φ)
    (hf' : Field (fun _ => -f) (univ ×ˢ Ω)) (hx : x ∈ Ω) (hinj : InjOn (Φ x) (I x))
    {a b : ℝ} (hab : a < b) (ha : a ∈ I x) (hb : b ∈ I x) (haB : Φ x a ∈ B) (hbB : Φ x b ∈ B)
    (hac : ell v (Φ x a) = c) (hbc : ell v (Φ x b) = c)
    (hno : ∀ t ∈ Ioo a b, Φ x t ∉ segment ℝ (Φ x b) (Φ x a)) :
    ∀ t ∈ I x, t < a → Φ x t ∉ segment ℝ (Φ x b) (Φ x a) := by
  have hneg (z : ℂ) : ell (-v) z = -ell v z := by simp [ell_apply]; ring
  have key := hB.rev.no_return (c := -c) (h.rev hf') hx (a := -b) (b := -a)
    (fun s hs t ht hst => neg_injective (hinj hs ht hst)) (by linarith) (by simpa using hb) (by simpa using ha)
    (by simpa using hbB) (by simpa using haB) (by rw [hneg, neg_neg, hbc]) (by rw [hneg, neg_neg, hac])
    (fun t ht => by
      simp only [neg_neg]
      rw [segment_symm]
      exact hno (-t) ⟨by linarith [ht.2], by linarith [ht.1]⟩)
  intro t ht hta
  have := key (-t) (by simpa using ht) (by linarith)
  simp only [neg_neg] at this
  rwa [segment_symm] at this

/-- Order on a transversal: the coordinate `⟨i v, ·⟩`. -/
theorem mem_segment_of_le {q q' z : ℂ} (hv : v ≠ 0) (hq : ell v q = c) (hq' : ell v q' = c) (hz : ell v z = c)
    (h1 : ell (Complex.I * v) q ≤ ell (Complex.I * v) z) (h2 : ell (Complex.I * v) z ≤ ell (Complex.I * v) q') :
    z ∈ segment ℝ q' q := by
  obtain ⟨a, ha⟩ := I_mul_apply hv (hq.trans hq'.symm)
  obtain ⟨b, hb⟩ := I_mul_apply hv (hq.trans hz.symm)
  have hN : 0 < ell (Complex.I * v) (Complex.I * v) := by
    have := Complex.normSq_pos.2 hv
    rw [Complex.normSq_apply] at this
    rw [ell_apply]; simp; linarith
  have e (r : ℝ) : ell (Complex.I * v) (r * Complex.I * v) = r * ell (Complex.I * v) (Complex.I * v) := by
    rw [mul_assoc, ← Complex.real_smul, map_smul, smul_eq_mul]
  have ha' : ell (Complex.I * v) q' - ell (Complex.I * v) q = a * ell (Complex.I * v) (Complex.I * v) := by
    rw [← map_sub, ha, e]
  have hb' : ell (Complex.I * v) z - ell (Complex.I * v) q = b * ell (Complex.I * v) (Complex.I * v) := by
    rw [← map_sub, hb, e]
  have hb0 : 0 ≤ b := by by_contra! h; nlinarith
  have hba : b ≤ a := by by_contra! h; nlinarith
  rw [segment_symm, segment_eq_image']
  rcases hb0.eq_or_lt with rfl | hb0
  · refine ⟨0, by simp, ?_⟩
    have : z = q := by simpa [sub_eq_zero] using hb
    simp [this]
  · have ha0 : 0 < a := hb0.trans_le hba
    refine ⟨b / a, ⟨by positivity, (div_le_one ha0).2 hba⟩, ?_⟩
    have h3 : (a : ℂ) ≠ 0 := by exact_mod_cast ha0.ne'
    have : z = q + b * Complex.I * v := by rw [← hb]; ring
    simp only [ha, Complex.real_smul, this]
    push_cast; field_simp

theorem eq_of_coord {q q' : ℂ} (hv : v ≠ 0) (hq : ell v q = c) (hq' : ell v q' = c)
    (h : ell (Complex.I * v) q = ell (Complex.I * v) q') : q = q' := by
  have := mem_segment_of_le hv hq hq hq' h.le h.ge
  rw [segment_same] at this
  exact (mem_singleton_iff.1 this).symm

theorem ell_segment {q q' z : ℂ} (hq : ell v q = c) (hq' : ell v q' = c) (hz : z ∈ segment ℝ q q') :
    ell v z = c := by
  obtain ⟨α, β, -, -, h1, rfl⟩ := hz
  rw [map_add, map_smul, map_smul, hq, hq', smul_eq_mul, smul_eq_mul, ← add_mul, h1, one_mul]

/-- `p` is a limit for `t → ∞` of points where the orbit of `x` crosses the line `⟨v, z⟩ = c`. -/
def Recurrent (Φ : ℂ → ℝ → ℂ) (v : ℂ) (c : ℝ) (x p : ℂ) : Prop :=
  ∀ U ∈ 𝓝 p, ∀ N : ℝ, ∃ t ≥ N, 0 ≤ t ∧ Φ x t ∈ U ∧ ell v (Φ x t) = c

set_option maxHeartbeats 1000000 in
theorem Box.not_two (hB : Box f Ω B v) (h : IsFlow f Ω I Φ)
    (hf' : Field (fun _ => -f) (univ ×ˢ Ω)) (hx : x ∈ Ω) (hinj : InjOn (Φ x) (I x)) (hI : Ici 0 ⊆ I x)
    {p₁ p₂ : ℂ} (hp₁ : p₁ ∈ B) (hp₂ : p₂ ∈ B) (hr₁ : Recurrent Φ v c x p₁) (hr₂ : Recurrent Φ v c x p₂) :
    ¬ ell (Complex.I * v) p₁ < ell (Complex.I * v) p₂ := by
  intro hlt
  have hv := hB.ne hp₁
  set m := ell (Complex.I * v) with hm
  set mid := (m p₁ + m p₂) / 2 with hmid
  have hS : IsCompact (segment ℝ p₁ p₂) := by
    rw [segment_eq_image']; exact isCompact_Icc.image (by fun_prop)
  obtain ⟨r, hr, hrB⟩ := hS.exists_cthickening_subset_open hB.isOpen (hB.convex.segment_subset hp₁ hp₂)
  set K := Metric.cthickening r (segment ℝ p₁ p₂) with hK
  have hKc : IsCompact K := hS.cthickening
  have hKconv : Convex ℝ K := (convex_segment p₁ p₂).cthickening r
  have hKn : ∀ p ∈ segment ℝ p₁ p₂, K ∈ 𝓝 p := fun p hp =>
    mem_of_superset (Metric.isOpen_thickening.mem_nhds (Metric.self_subset_thickening hr _ hp))
      (Metric.thickening_subset_cthickening _ _)
  set T := {t : ℝ | 0 ≤ t ∧ Φ x t ∈ K ∧ ell v (Φ x t) = c} with hT
  have hTI : ∀ t ∈ T, t ∈ I x := fun t ht => hI ht.1
  have hcγ : ContinuousOn (Φ x) (Ici 0) := fun t ht => (h.deriv hx (hI ht)).continuousAt.continuousWithinAt
  have hTc : IsClosed T := by
    have h1 : IsClosed (K ∩ ell v ⁻¹' {c}) :=
      hKc.isClosed.inter (isClosed_singleton.preimage (ell v).continuous)
    exact hcγ.preimage_isClosed_of_isClosed isClosed_Ici h1
  have hfin : ∀ N : ℝ, (T ∩ Iic N).Finite := by
    intro N
    have h1 : (Icc 0 N ∩ T).Finite := by
      refine isCompact_Icc.induction_on (p := fun s => (s ∩ T).Finite) (by simp)
        (fun s t hst ht => ht.subset (inter_subset_inter_left _ hst))
        (fun s t hs ht => by rw [union_inter_distrib_right]; exact hs.union ht) fun t _ => ?_
      by_cases htT : t ∈ T
      · obtain ⟨ε, hε, hcr⟩ := hB.cross h hx (hTI t htT) (hrB htT.2.1) htT.2.2
        refine ⟨Ioo (t - ε) (t + ε), nhdsWithin_le_nhds (Ioo_mem_nhds (by linarith) (by linarith)),
          (finite_singleton t).subset ?_⟩
        rintro u ⟨hu, huT⟩
        rcases lt_trichotomy u t with h2 | h2 | h2
        · have := (hcr (t - u) (by linarith) (by linarith [hu.1])).2.2.2.2.2.2
          rw [sub_sub_cancel, huT.2.2] at this
          exact absurd this (lt_irrefl _)
        · exact h2
        · have := (hcr (u - t) (by linarith) (by linarith [hu.2])).2.2.2.2.2.1
          rw [add_sub_cancel, huT.2.2] at this
          exact absurd this (lt_irrefl _)
      · exact ⟨Tᶜ, nhdsWithin_le_nhds (hTc.isOpen_compl.mem_nhds htT), by simp⟩
    exact h1.subset fun t ht => ⟨⟨ht.1.1, ht.2⟩, ht.1⟩
  have hfirst : ∀ P : ℝ → Prop, ∀ t₀ s, t₀ ≤ s → s ∈ T → P s →
      ∃ t ∈ T, t₀ ≤ t ∧ P t ∧ ∀ u ∈ T, t₀ ≤ u → u < t → ¬ P u := by
    intro P t₀ s hts hs hPs
    obtain ⟨t, ht, hmin⟩ := exists_min_image {u | u ∈ T ∩ Iic s ∧ t₀ ≤ u ∧ P u} id
      ((hfin s).subset fun u hu => hu.1) ⟨s, ⟨hs, self_mem_Iic⟩, hts, hPs⟩
    refine ⟨t, ht.1.1, ht.2.1, ht.2.2, fun u hu h1 h2 h3 => ?_⟩
    exact absurd (hmin u ⟨⟨hu, h2.le.trans ht.1.2⟩, h1, h3⟩) (not_le.2 h2)
  have hlast : ∀ t₀ ∈ T, ∀ t, t₀ < t → ∃ u ∈ T, t₀ ≤ u ∧ u < t ∧ ∀ w ∈ T, u < w → ¬ w < t := by
    intro t₀ ht₀ t ht
    obtain ⟨u, hu, hmax⟩ := exists_max_image {u | u ∈ T ∩ Iic t ∧ t₀ ≤ u ∧ u < t} id
      ((hfin t).subset fun u hu => hu.1) ⟨t₀, ⟨ht₀, ht.le⟩, le_rfl, ht⟩
    refine ⟨u, hu.1.1, hu.2.1, hu.2.2, fun w hw h1 h2 => ?_⟩
    exact absurd (hmax w ⟨⟨hw, h2.le⟩, hu.2.1.trans h1.le, h2⟩) (not_le.2 h1)
  have hno : ∀ u ∈ T, ∀ t ∈ T, (∀ w ∈ T, u < w → ¬ w < t) →
      ∀ w ∈ Ioo u t, Φ x w ∉ segment ℝ (Φ x t) (Φ x u) := by
    intro u hu t ht h1 w hw h2
    exact h1 w ⟨hu.1.trans hw.1.le, hKconv.segment_subset ht.2.1 hu.2.1 h2,
      ell_segment ht.2.2 hu.2.2 h2⟩ hw.1 hw.2
  -- crossings on both sides of the middle
  have hlow : ∀ N, ∃ t ≥ N, t ∈ T ∧ m (Φ x t) < mid := by
    intro N
    obtain ⟨t, h1, h2, h3, h4⟩ := hr₁ (K ∩ m ⁻¹' Iio mid) (inter_mem (hKn _ (left_mem_segment ℝ _ _))
      ((isOpen_Iio.preimage m.continuous).mem_nhds (by rw [mem_preimage, mem_Iio]; linarith))) N
    exact ⟨t, h1, ⟨h2, h3.1, h4⟩, h3.2⟩
  have hhigh : ∀ N, ∃ t ≥ N, t ∈ T ∧ mid ≤ m (Φ x t) := by
    intro N
    obtain ⟨t, h1, h2, h3, h4⟩ := hr₂ (K ∩ m ⁻¹' Ioi mid) (inter_mem (hKn _ (right_mem_segment ℝ _ _))
      ((isOpen_Ioi.preimage m.continuous).mem_nhds (by rw [mem_preimage, mem_Ioi]; linarith))) N
    exact ⟨t, h1, ⟨h2, h3.1, h4⟩, le_of_lt h3.2⟩
  obtain ⟨t₁, -, ht₁, hm₁⟩ := hlow 0
  obtain ⟨s₂, hs₂, hs₂T, hs₂m⟩ := hhigh t₁
  obtain ⟨t₂, ht₂, h12, hm₂, hmin₂⟩ := hfirst (fun t => mid ≤ m (Φ x t)) t₁ s₂ hs₂ hs₂T hs₂m
  have h12' : t₁ < t₂ := lt_of_le_of_ne h12 (by rintro rfl; linarith)
  obtain ⟨u₂, hu₂, h1u, hu2, hlast₂⟩ := hlast t₁ ht₁ t₂ h12'
  have hmu₂ : m (Φ x u₂) < mid := not_le.1 (hmin₂ u₂ hu₂ h1u hu2)
  obtain ⟨s₃, hs₃, hs₃T, hs₃m⟩ := hlow t₂
  obtain ⟨t₃, ht₃, h23, hm₃, hmin₃⟩ := hfirst (fun t => m (Φ x t) < mid) t₂ s₃ hs₃ hs₃T hs₃m
  have h23' : t₂ < t₃ := lt_of_le_of_ne h23 (by rintro rfl; linarith)
  obtain ⟨u₃, hu₃, h2u, hu3, hlast₃⟩ := hlast t₂ ht₂ t₃ h23'
  have hmu₃ : mid ≤ m (Φ x u₃) := not_lt.1 (hmin₃ u₃ hu₃ h2u hu3)
  have hafter := hB.no_return h hx hinj hu2 (hTI _ hu₂) (hTI _ ht₂) (hrB hu₂.2.1) (hrB ht₂.2.1) hu₂.2.2 ht₂.2.2
    (hno u₂ hu₂ t₂ ht₂ hlast₂)
  have hbefore := hB.no_return_before h hf' hx hinj hu3 (hTI _ hu₃) (hTI _ ht₃) (hrB hu₃.2.1) (hrB ht₃.2.1)
    hu₃.2.2 ht₃.2.2 (hno u₃ hu₃ t₃ ht₃ hlast₃)
  have h1 : m (Φ x t₃) < m (Φ x u₂) := by
    by_contra! h1
    exact hafter t₃ (hTI _ ht₃) h23' (mem_segment_of_le hv hu₂.2.2 ht₂.2.2 ht₃.2.2 h1 (by linarith))
  refine hbefore u₂ (hTI _ hu₂) (hu2.trans_le h2u) ?_
  rw [segment_symm]
  exact mem_segment_of_le hv ht₃.2.2 hu₃.2.2 hu₂.2.2 h1.le (by linarith)

theorem Box.unique (hB : Box f Ω B v) (h : IsFlow f Ω I Φ)
    (hf' : Field (fun _ => -f) (univ ×ˢ Ω)) (hx : x ∈ Ω) (hinj : InjOn (Φ x) (I x)) (hI : Ici 0 ⊆ I x)
    {p₁ p₂ : ℂ} (hp₁ : p₁ ∈ B) (hp₂ : p₂ ∈ B) (hc₁ : ell v p₁ = c) (hc₂ : ell v p₂ = c)
    (hr₁ : Recurrent Φ v c x p₁) (hr₂ : Recurrent Φ v c x p₂) : p₁ = p₂ :=
  eq_of_coord (hB.ne hp₁) hc₁ hc₂ (le_antisymm (not_lt.1 (hB.not_two h hf' hx hinj hI hp₂ hp₁ hr₂ hr₁))
    (not_lt.1 (hB.not_two h hf' hx hinj hI hp₁ hp₂ hr₁ hr₂)))

/-- Orbits that start near a point of a transversal cross the transversal soon and nearby. -/
theorem Box.hit (hB : Box f Ω B v) (h : IsFlow f Ω I Φ) {p : ℂ} (hp : p ∈ B) (hc : ell v p = c) {U : Set ℂ}
    (hU : U ∈ 𝓝 p) : ∀ᶠ z in 𝓝 p, z ∈ Ω ∧ ∃ τ : ℝ, |τ| < 1 ∧ τ ∈ I z ∧ Φ z τ ∈ U ∧ ell v (Φ z τ) = c := by
  have hpΩ := hB.sub hp
  obtain ⟨ε, hε, h1⟩ := hB.short h hp
  obtain ⟨h2, h3⟩ := h.cont hpΩ (h.zero_mem hpΩ)
  have h4 : ∀ᶠ q : ℝ × ℂ in 𝓝 ((0 : ℝ), p), Φ q.2 q.1 ∈ U := h3.eventually (by
    change ∀ᶠ y in 𝓝 (Φ p 0), y ∈ U
    rw [h.init hpΩ]; exact hU)
  obtain ⟨ε', hε', h5⟩ := Metric.eventually_nhds_iff_ball.1 h4
  set s := min (min ε ε') 1 / 2 with hs
  have hmin : 0 < min (min ε ε') 1 := lt_min (lt_min hε hε') one_pos
  have hs0 : 0 < s := half_pos hmin
  have hs1 : s < min (min ε ε') 1 := half_lt_self hmin
  have hsε : s < ε := hs1.trans_le ((min_le_left _ _).trans (min_le_left _ _))
  have hsε' : s < ε' := hs1.trans_le ((min_le_left _ _).trans (min_le_right _ _))
  have hs1 : s < 1 := hs1.trans_le (min_le_right _ _)
  obtain ⟨h6, -, h7⟩ := h1 p (Metric.mem_ball_self hε)
  have m0 : (0 : ℝ) ∈ Ioo (-ε) ε := ⟨by linarith, hε⟩
  have m1 : s ∈ Ioo (-ε) ε := ⟨by linarith, hsε⟩
  have m2 : -s ∈ Ioo (-ε) ε := ⟨by linarith, by linarith⟩
  have h0 : ell v (Φ p 0) = c := by rw [h.init hpΩ, hc]
  have h8 : c < ell v (Φ p s) := by have := h7 m0 m1 hs0; simpa only [h0] using this
  have h9 : ell v (Φ p (-s)) < c := by
    have := h7 m2 m0 (by linarith)
    simpa only [h0] using this
  have hct (r : ℝ) (hr : r ∈ Ioo (-ε) ε) : ContinuousAt (fun z => ell v (Φ z r)) p := by
    have := (h.cont hpΩ (h6 r hr).1).2.comp (f := fun z : ℂ => (r, z)) (x := p) (by fun_prop)
    exact (ell v).continuous.continuousAt.comp this
  filter_upwards [Metric.ball_mem_nhds p hε, Metric.ball_mem_nhds p hε',
    (hct s m1).eventually (lt_mem_nhds h8), (hct _ m2).eventually (gt_mem_nhds h9)] with z hz hz' h10 h11
  obtain ⟨h12, hzΩ, -⟩ := h1 z hz
  have hsub : Icc (-s) s ⊆ Ioo (-ε) ε := fun r hr => ⟨by linarith [hr.1], by linarith [hr.2]⟩
  have hcont : ContinuousOn (fun r => ell v (Φ z r)) (Icc (-s) s) := fun r hr =>
    ((ell v).continuous.continuousAt.comp
      (h.deriv hzΩ (h12 r (hsub hr)).1).continuousAt).continuousWithinAt
  obtain ⟨τ, hτ, hτc⟩ := intermediate_value_Icc (by linarith) hcont ⟨h11.le, h10.le⟩
  refine ⟨hzΩ, τ, (abs_le.2 hτ).trans_lt hs1, (h12 τ (hsub hτ)).1, h5 (τ, z) ?_, hτc⟩
  rw [← ball_prod_same]
  exact ⟨by rw [Metric.mem_ball, dist_zero_right, Real.norm_eq_abs]; exact (abs_le.2 hτ).trans_lt hsε', hz'⟩

/-! ## Limit sets -/

/-- The `ω`-limit set of a curve: the cluster points for `t → ∞`. -/
def omegaSet (γ : ℝ → ℂ) : Set ℂ := {p | MapClusterPt p atTop γ}

theorem eventually_notMem {γ : ℝ → ℂ} {Q : Set ℂ} (hQ : IsCompact Q) (h : Q ∩ omegaSet γ = ∅) :
    ∀ᶠ t in atTop, γ t ∉ Q := by
  by_contra hcon
  obtain ⟨p, hp, hp'⟩ := hQ.exists_mapClusterPt_of_frequently (not_eventually.1 hcon |>.mono fun t ht => not_not.1 ht)
  exact (h ▸ ⟨hp, hp'⟩ : p ∈ (∅ : Set ℂ))

/-- A curve that is eventually in the union of two disjoint open sets is eventually in one of them. -/
theorem eventually_or {γ : ℝ → ℂ} (hγ : ContinuousOn γ (Ici 0)) {U V : Set ℂ} (hU : IsOpen U) (hV : IsOpen V)
    (hUV : Disjoint U V) (h : ∀ᶠ t in atTop, γ t ∈ U ∪ V) :
    (∀ᶠ t in atTop, γ t ∈ U) ∨ ∀ᶠ t in atTop, γ t ∈ V := by
  obtain ⟨N, hN⟩ := eventually_atTop.1 h
  have h1 : IsPreconnected (γ '' Ici (max N 0)) :=
    isPreconnected_Ici.image _ (hγ.mono (Ici_subset_Ici.2 (le_max_right _ _)))
  have h2 : γ '' Ici (max N 0) ⊆ U ∪ V := by
    rintro _ ⟨t, ht, rfl⟩; exact hN t ((le_max_left _ _).trans ht)
  rcases h1.subset_or_subset hU hV hUV h2 with h3 | h3
  · exact Or.inl (eventually_atTop.2 ⟨_, fun t ht => h3 ⟨t, ht, rfl⟩⟩)
  · exact Or.inr (eventually_atTop.2 ⟨_, fun t ht => h3 ⟨t, ht, rfl⟩⟩)

theorem isClosed_omegaSet (γ : ℝ → ℂ) : IsClosed (omegaSet γ) := isClosed_setOf_clusterPt

theorem not_eventually {γ : ℝ → ℂ} {p : ℂ} (hp : p ∈ omegaSet γ) {U V : Set ℂ} (hU : U ∈ 𝓝 p)
    (hUV : Disjoint U V) : ¬ ∀ᶠ t in atTop, γ t ∈ V := fun h => by
  obtain ⟨t, h1, h2⟩ := ((MapClusterPt.frequently hp hU).and_eventually h).exists
  exact disjoint_left.1 hUV h1 h2

/-- The limit set of a relatively compact curve is connected. -/
theorem isPreconnected_omegaSet {γ : ℝ → ℂ} (hγ : ContinuousOn γ (Ici 0)) {K : Set ℂ} (hK : IsCompact K)
    (h : ∀ᶠ t in atTop, γ t ∈ K) : IsPreconnected (omegaSet γ) := by
  have hωK : omegaSet γ ⊆ K := fun p hp => by
    by_contra hpK
    exact not_eventually hp (hK.isClosed.isOpen_compl.mem_nhds hpK) disjoint_compl_left h
  have hω : IsCompact (omegaSet γ) := hK.of_isClosed_subset (isClosed_omegaSet γ) hωK
  rw [isPreconnected_iff_subset_of_disjoint]
  intro U V hU hV hsub hdis
  have hA : IsCompact (omegaSet γ \ V) := hω.diff hV
  have hB : IsCompact (omegaSet γ \ U) := hω.diff hU
  have hAB : Disjoint (omegaSet γ \ V) (omegaSet γ \ U) := disjoint_left.2 fun p h1 h2 =>
    (hsub h1.1).elim h2.2 h1.2
  obtain ⟨U', V', hU', hV', hAU, hBV, hd⟩ := SeparatedNhds.of_isCompact_isCompact hA hB hAB
  have hcov : omegaSet γ ⊆ U' ∪ V' := fun p hp => by
    by_cases h1 : p ∈ V
    · by_cases h2 : p ∈ U
      · exact ((hdis ▸ ⟨hp, h2, h1⟩ : p ∈ (∅ : Set ℂ))).elim
      · exact Or.inr (hBV ⟨hp, h2⟩)
    · exact Or.inl (hAU ⟨hp, h1⟩)
  have hev : ∀ᶠ t in atTop, γ t ∈ U' ∪ V' := by
    have := eventually_notMem (γ := γ) (hK.diff (hU'.union hV')) (by
      ext p; constructor
      · rintro ⟨h1, h2⟩; exact (h1.2 (hcov h2)).elim
      · exact False.elim)
    filter_upwards [this, h] with t h1 h2
    by_contra h3; exact h1 ⟨h2, h3⟩
  rcases eventually_or hγ hU' hV' hd hev with h1 | h1
  · left
    intro p hp
    by_contra hpU
    exact not_eventually hp (hV'.mem_nhds (hBV ⟨hp, hpU⟩)) hd.symm h1
  · right
    intro p hp
    by_contra hpV
    exact not_eventually hp (hU'.mem_nhds (hAU ⟨hp, hpV⟩)) hd h1

theorem subsingleton_of_finite {s : Set ℂ} (hs : IsPreconnected s) (h : s.Finite) : s.Subsingleton :=
  hs.isDiscrete_iff_subsingleton.1 h.isDiscrete

/-- If the limit set is nonempty and compact in `Ω`, the curve is eventually in a compact subset of `Ω`. -/
theorem eventually_mem_compact (hΩ : IsOpen Ω) {γ : ℝ → ℂ} (hγ : ContinuousOn γ (Ici 0))
    (hne : (omegaSet γ).Nonempty) (hc : IsCompact (omegaSet γ)) (hsub : omegaSet γ ⊆ Ω) :
    ∃ K, IsCompact K ∧ K ⊆ Ω ∧ ∀ᶠ t in atTop, γ t ∈ K := by
  obtain ⟨r, hr, hrΩ⟩ := hc.exists_cthickening_subset_open hΩ hsub
  have hcd : Continuous fun z => Metric.infDist z (omegaSet γ) := Metric.continuous_infDist_pt _
  have hmem : ∀ z, Metric.infDist z (omegaSet γ) ≤ r → z ∈ Metric.cthickening r (omegaSet γ) := fun z hz =>
    Metric.mem_cthickening_of_dist_le _ _ _ _ (hc.exists_infDist_eq_dist hne z).choose_spec.1
      ((hc.exists_infDist_eq_dist hne z).choose_spec.2 ▸ hz)
  have hQ : IsCompact {z | Metric.infDist z (omegaSet γ) = r} :=
    hc.cthickening.of_isClosed_subset (isClosed_eq hcd continuous_const) fun z hz => hmem z (le_of_eq hz)
  have hev := eventually_notMem hQ (by
    ext p; constructor
    · rintro ⟨h1, h2⟩
      have h1 : Metric.infDist p (omegaSet γ) = r := h1
      rw [Metric.infDist_zero_of_mem h2] at h1
      exact (hr.ne h1).elim
    · exact False.elim)
  have hdis : Disjoint {z | Metric.infDist z (omegaSet γ) < r} {z | r < Metric.infDist z (omegaSet γ)} :=
    disjoint_left.2 fun z (h1 : _ < r) (h2 : r < _) => lt_asymm h1 h2
  rcases eventually_or hγ (isOpen_lt hcd continuous_const) (isOpen_lt continuous_const hcd) hdis
    (hev.mono fun t ht => lt_or_gt_of_ne ht) with h1 | h1
  · exact ⟨_, hc.cthickening, hrΩ, h1.mono fun t ht => hmem _ (le_of_lt ht)⟩
  · obtain ⟨p, hp⟩ := hne
    refine absurd h1 (not_eventually hp ((isOpen_lt hcd continuous_const).mem_nhds ?_) hdis)
    change Metric.infDist p (omegaSet γ) < r
    rw [Metric.infDist_zero_of_mem hp]; exact hr

/-- The limit set of an orbit is invariant under the flow. -/
theorem IsFlow.omega_invariant (h : IsFlow f Ω I Φ) (hx : x ∈ Ω) (hI : Ici 0 ⊆ I x) {y : ℂ} (hy : y ∈ Ω)
    (hyω : y ∈ omegaSet (Φ x)) {t : ℝ} (ht : t ∈ I y) : Φ y t ∈ omegaSet (Φ x) := by
  obtain ⟨h1, h2⟩ := h.cont hy ht
  have h3 : ContinuousAt (fun z => Φ z t) y := h2.comp (f := fun z : ℂ => (t, z)) (by fun_prop)
  change MapClusterPt _ _ _
  rw [mapClusterPt_def, clusterPt_iff_frequently]
  intro U hU
  have h4 : ∀ᶠ z in 𝓝 y, Φ z t ∈ U ∧ t ∈ I z := by
    have h5 : ∀ᶠ z in 𝓝 y, z ∈ Ω ∧ t ∈ I z :=
      (show ContinuousAt (fun z : ℂ => (t, z)) y by fun_prop).eventually h1
    filter_upwards [h3.eventually hU, h5] with z h6 h7 using ⟨h6, h7.2⟩
  rw [frequently_map, frequently_atTop]
  intro N
  obtain ⟨s, hs, hs1, hs2⟩ := frequently_atTop.1 (MapClusterPt.frequently hyω h4) (Max.max 0 (N - t))
  have hsI : s ∈ I x := hI ((le_max_left (0 : ℝ) (N - t)).trans hs)
  have h5 := h.add hx hsI t
  refine ⟨s + t, by linarith [(le_max_right (0 : ℝ) (N - t)).trans hs], ?_⟩
  rw [h5.2 (h5.1.2 hs2)]; exact hs1

/-- A point of a transversal in the limit set is a limit of crossings. -/
theorem Box.recurrent (hB : Box f Ω B v) (h : IsFlow f Ω I Φ) (hx : x ∈ Ω) (hI : Ici 0 ⊆ I x) {p : ℂ}
    (hp : p ∈ B) (hc : ell v p = c) (hpω : p ∈ omegaSet (Φ x)) : Recurrent Φ v c x p := by
  intro U hU N
  obtain ⟨t, ht, -, τ, h1, h2, h3, h4⟩ := frequently_atTop.1
    (MapClusterPt.frequently hpω (hB.hit h hp hc hU)) (max 0 N + 1)
  have hN := le_max_right 0 N
  have h0 := le_max_left 0 N
  have h5 := abs_lt.1 h1
  have htI : t ∈ I x := hI (by rw [mem_Ici]; linarith)
  have h6 := h.add hx htI τ
  have h7 := h6.2 (h6.1.2 h2)
  exact ⟨t + τ, by linarith, by linarith, by rwa [h7], by rwa [h7]⟩

/-- Everything in the limit set of an injective orbit that lies on a transversal is one point. -/
theorem Box.omega_unique (hB : Box f Ω B v) (h : IsFlow f Ω I Φ)
    (hf' : Field (fun _ => -f) (univ ×ˢ Ω)) (hx : x ∈ Ω) (hinj : InjOn (Φ x) (I x)) (hI : Ici 0 ⊆ I x)
    {p₁ p₂ : ℂ} (hp₁ : p₁ ∈ B) (hp₂ : p₂ ∈ B) (hc₁ : ell v p₁ = c) (hc₂ : ell v p₂ = c)
    (h₁ : p₁ ∈ omegaSet (Φ x)) (h₂ : p₂ ∈ omegaSet (Φ x)) : p₁ = p₂ :=
  hB.unique h hf' hx hinj hI hp₁ hp₂ hc₁ hc₂ (hB.recurrent h hx hI hp₁ hc₁ h₁) (hB.recurrent h hx hI hp₂ hc₂ h₂)

/-- The limit points of an injective orbit that lies in the limit set of an injective orbit are equilibria. -/
theorem limit_points_zero (h : IsFlow f Ω I Φ) (hf : ContinuousOn f Ω) (hf' : Field (fun _ => -f) (univ ×ˢ Ω))
    (hx : x ∈ Ω) (hinj : InjOn (Φ x) (I x)) (hI : Ici 0 ⊆ I x) {y : ℂ} (hy : y ∈ Ω) (hIy : I y = univ)
    (hyω : ∀ t, Φ y t ∈ omegaSet (Φ x)) (hyinj : InjOn (Φ y) (I y)) {l : Filter ℝ}
    (hl : ∀ R : ℝ, ∀ᶠ t in l, R < |t|) {p : ℂ} (hp : p ∈ Ω) (hpl : MapClusterPt p l (Φ y)) : f p = 0 := by
  by_contra h0
  obtain ⟨r, hr, hB⟩ := Box.exists_ball h.isOpen hf hp h0
  have hpB := Metric.mem_ball_self (x := p) hr
  have hfr := MapClusterPt.frequently hpl (hB.hit h hpB rfl (Metric.ball_mem_nhds p hr))
  have hhit : ∀ R : ℝ, ∃ t, R < |t| ∧ ∃ τ : ℝ, |τ| < 1 ∧ Φ y (t + τ) ∈ Metric.ball p r ∧
      ell (f p) (Φ y (t + τ)) = ell (f p) p := by
    intro R
    obtain ⟨t, ⟨-, τ, h1, h2, h3, h4⟩, h5⟩ := (hfr.and_eventually (hl R)).exists
    have h6 := (h.add hy (by rw [hIy]; trivial : t ∈ I y) τ).2 (by rw [hIy]; trivial)
    exact ⟨t, h5, τ, h1, by rwa [h6], by rwa [h6]⟩
  obtain ⟨t, -, τ, h1, h2, h3⟩ := hhit 0
  obtain ⟨t', ht', τ', h1', h2', h3'⟩ := hhit (|t| + 2)
  have h4 := hB.omega_unique h hf' hx hinj hI h2 h2' h3 h3' (hyω _) (hyω _)
  have h5 := hyinj (by rw [hIy]; trivial) (by rw [hIy]; trivial) h4
  have h6 : |t'| ≤ |t| + |τ| + |τ'| := by
    rw [show t' = t + τ - τ' by linarith]
    exact (abs_sub _ _).trans (by linarith [abs_add_le t τ])
  linarith

/-- The cases of the Poincaré–Bendixson theorem for a flow. -/
theorem flow_cases (h : IsFlow f Ω I Φ) (hf : ContinuousOn f Ω) (hf' : Field (fun _ => -f) (univ ×ˢ Ω))
    (hx : x ∈ Ω) (hI : Ici 0 ⊆ I x) (hne : (omegaSet (Φ x)).Nonempty) (hc : IsCompact (omegaSet (Φ x)))
    (hsub : omegaSet (Φ x) ⊆ Ω) (hfin : {p ∈ omegaSet (Φ x) | f p = 0}.Finite) :
    (∃ p, f p = 0 ∧ omegaSet (Φ x) = {p}) ∨
    (∃ y ∈ Ω, f y ≠ 0 ∧ I y = univ ∧ (∃ T > 0, Function.Periodic (Φ y) T ∧ InjOn (Φ y) (Ico 0 T)) ∧
      omegaSet (Φ x) = range (Φ y)) ∨
    (∃ p ∈ omegaSet (Φ x), f p = 0) ∧ (∃ p ∈ omegaSet (Φ x), f p ≠ 0) ∧
      ∀ y ∈ omegaSet (Φ x), f y ≠ 0 → I y = univ ∧ (∀ t, Φ y t ∈ omegaSet (Φ x)) ∧
        (∃ p ∈ omegaSet (Φ x), f p = 0 ∧ Tendsto (Φ y) atBot (𝓝 p)) ∧
        ∃ p ∈ omegaSet (Φ x), f p = 0 ∧ Tendsto (Φ y) atTop (𝓝 p) := by
  have hcγ : ContinuousOn (Φ x) (Ici 0) := fun t ht => (h.deriv hx (hI ht)).continuousAt.continuousWithinAt
  obtain ⟨K, hK, -, hKev⟩ := eventually_mem_compact h.isOpen hcγ hne hc hsub
  have hconn := isPreconnected_omegaSet hcγ hK hKev
  -- orbits in the limit set are global
  have hglob : ∀ y ∈ omegaSet (Φ x), I y = univ ∧ ∀ t, Φ y t ∈ omegaSet (Φ x) := by
    intro y hy
    have hyΩ := hsub hy
    have h1 : Ici 0 ⊆ I y := global_of_compact h.field (h.max y hyΩ) hc hsub
      fun t ht _ => h.omega_invariant hx hI hyΩ hy ht
    have h2 : Ici (0 : ℝ) ⊆ Neg.neg ⁻¹' I y := global_of_compact hf' ((h.rev hf').max y hyΩ) hc hsub
      fun t ht _ => h.omega_invariant hx hI hyΩ hy ht
    have h3 : I y = univ := by
      refine eq_univ_of_forall fun t => ?_
      rcases le_total 0 t with h4 | h4
      · exact h1 h4
      · have := h2 (show -t ∈ Ici 0 by simpa using h4)
        simpa using this
    exact ⟨h3, fun t => h.omega_invariant hx hI hyΩ hy (h3 ▸ trivial)⟩
  -- the constant and the periodic orbits
  rcases orbit_trichotomy h.field (h.max x hx) with ⟨-, h0, h1⟩ | ⟨h0, T, hT, hper, hinjT⟩ | hinj
  · left
    refine ⟨x, h0, ?_⟩
    have hlim : Tendsto (Φ x) atTop (𝓝 x) := by
      rw [show Φ x = fun _ => x from funext h1]; exact tendsto_const_nhds
    ext p
    constructor
    · intro hp
      by_contra hpx
      obtain ⟨U, V, hU, hV, hpU, hxV, hd⟩ := t2_separation hpx
      exact not_eventually hp (hU.mem_nhds hpU) hd (hlim.eventually (hV.mem_nhds hxV))
    · rintro rfl
      exact hlim.mapClusterPt
  · by_cases hfx : f x = 0
    · exfalso
      obtain ⟨-, h1⟩ := equilibrium_const h.field (h.max x hx) (h.zero_mem hx) (by rw [h.init hx]; exact hfx)
      have := hinjT (left_mem_Ico.2 hT) (show T / 2 ∈ Ico 0 T from ⟨by linarith, by linarith⟩)
        ((h1 _).trans (h1 _).symm)
      linarith
    right; left
    refine ⟨x, hx, hfx, h0, ⟨T, hT, hper, hinjT⟩, ?_⟩
    have hcont : Continuous (Φ x) := continuous_iff_continuousAt.2 fun t => (h.deriv hx (h0 ▸ trivial)).continuousAt
    have hr : range (Φ x) = Φ x '' Icc 0 T := by
      refine Subset.antisymm ?_ (image_subset_range _ _)
      rintro _ ⟨t, rfl⟩
      obtain ⟨y, hy, h1⟩ := hper.exists_mem_Ico₀ hT t
      exact ⟨y, Ico_subset_Icc_self hy, h1.symm⟩
    have hrc : IsClosed (range (Φ x)) := by rw [hr]; exact (isCompact_Icc.image hcont).isClosed
    ext p
    constructor
    · intro hp
      by_contra hpr
      exact not_eventually hp (hrc.isOpen_compl.mem_nhds hpr) disjoint_compl_left
        (Eventually.of_forall fun t => mem_range_self t)
    · rintro ⟨t, rfl⟩
      change MapClusterPt _ _ _
      rw [mapClusterPt_def, clusterPt_iff_frequently]
      intro U hU
      rw [frequently_map, frequently_atTop]
      intro N
      obtain ⟨k, hk⟩ := exists_nat_gt ((N - t) / T)
      rw [div_lt_iff₀ hT] at hk
      refine ⟨t + k * T, by linarith, ?_⟩
      rw [hper.nat_mul k t]; exact mem_of_mem_nhds hU
  by_cases hreg : ∃ y ∈ omegaSet (Φ x), f y ≠ 0
  swap
  · -- only equilibria
    push Not at hreg
    left
    have hωfin : (omegaSet (Φ x)).Finite := hfin.subset fun p hp => ⟨hp, hreg p hp⟩
    have h1 := subsingleton_of_finite hconn hωfin
    obtain ⟨p, hp⟩ := hne
    exact ⟨p, hreg p hp, h1.eq_singleton_of_mem hp⟩
  by_cases hperiodic : ∃ y ∈ omegaSet (Φ x), f y ≠ 0 ∧ ¬ InjOn (Φ y) (I y)
  · -- a periodic orbit in the limit set is the whole limit set
    right; left
    obtain ⟨y, hy, hfy, hyinj⟩ := hperiodic
    have hyΩ := hsub hy
    obtain ⟨hIy, hyω⟩ := hglob y hy
    obtain ⟨T, hT, hper, hinjT⟩ : ∃ T > 0, Function.Periodic (Φ y) T ∧ InjOn (Φ y) (Ico 0 T) := by
      rcases orbit_trichotomy h.field (h.max y hyΩ) with ⟨-, h0, -⟩ | ⟨-, h1⟩ | h1
      exacts [absurd h0 hfy, h1, absurd h1 hyinj]
    refine ⟨y, hyΩ, hfy, hIy, ⟨T, hT, hper, hinjT⟩, ?_⟩
    have hcont : Continuous (Φ y) := continuous_iff_continuousAt.2 fun t =>
      (h.deriv hyΩ (hIy ▸ trivial)).continuousAt
    have hr : range (Φ y) = Φ y '' Icc 0 T := by
      refine Subset.antisymm ?_ (image_subset_range _ _)
      rintro _ ⟨t, rfl⟩
      obtain ⟨y, hy, h1⟩ := hper.exists_mem_Ico₀ hT t
      exact ⟨y, Ico_subset_Icc_self hy, h1.symm⟩
    have hrc : IsClosed (range (Φ y)) := by rw [hr]; exact (isCompact_Icc.image hcont).isClosed
    -- near the periodic orbit there are no other limit points
    have hnbhd : ∀ q ∈ range (Φ y), ∃ U, IsOpen U ∧ q ∈ U ∧ U ∩ omegaSet (Φ x) ⊆ range (Φ y) := by
      rintro _ ⟨t, rfl⟩
      have hq := hyω t
      have hqΩ := hsub hq
      have hfq : f (Φ y t) ≠ 0 := fun h0 => hfy (by
        have := (equilibrium_const h.field (h.max y hyΩ) (s := t) (hIy ▸ trivial) h0).2 t
        rw [this] at h0; exact h0)
      obtain ⟨r, hr, hB⟩ := Box.exists_ball h.isOpen hf hqΩ hfq
      have hqB := Metric.mem_ball_self (x := Φ y t) hr
      obtain ⟨U, hU, hUo, hqU⟩ := eventually_nhds_iff.1 (hB.hit h hqB rfl (Metric.ball_mem_nhds _ hr))
      refine ⟨U, hUo, hqU, fun z hz => ?_⟩
      obtain ⟨hzΩ, τ, -, h1, h2, h3⟩ := hU z hz.1
      have h4 := hB.omega_unique h hf' hx hinj hI h2 hqB h3 rfl ((hglob z hz.2).2 τ) hq
      have h5 := orbit_translate h.field (h.max z hzΩ) (h.max y hyΩ) h1 (hIy ▸ trivial : t ∈ I y) h4 (-τ)
      rw [neg_add_cancel, h.init hzΩ] at h5
      exact ⟨_, (h5.2 (h.zero_mem hzΩ)).symm⟩
    refine Subset.antisymm ?_ (range_subset_iff.2 hyω)
    have h1 : omegaSet (Φ x) ⊆ (⋃₀ {U | IsOpen U ∧ U ∩ omegaSet (Φ x) ⊆ range (Φ y)}) ∪ (range (Φ y))ᶜ := by
      intro z hz
      by_cases h2 : z ∈ range (Φ y)
      · obtain ⟨U, hU, hzU, hUr⟩ := hnbhd z h2
        exact Or.inl ⟨U, ⟨hU, hUr⟩, hzU⟩
      · exact Or.inr h2
    have h2 := isPreconnected_iff_subset_of_disjoint.1 hconn _ _
      (isOpen_sUnion fun U (hU : IsOpen U ∧ _) => hU.1) hrc.isOpen_compl h1 (by
        ext z; constructor
        · rintro ⟨h2, ⟨U, ⟨-, hU⟩, hzU⟩, h3⟩; exact (h3 (hU ⟨hzU, h2⟩)).elim
        · exact False.elim)
    rcases h2 with h2 | h2
    · intro z hz
      obtain ⟨U, ⟨-, hU⟩, hzU⟩ := h2 hz
      exact hU ⟨hzU, hz⟩
    · exact (h2 (hyω 0) (mem_range_self 0)).elim
  · -- all regular orbits are injective and join equilibria
    push Not at hperiodic
    have hlims : ∀ y ∈ omegaSet (Φ x), f y ≠ 0 → I y = univ ∧ (∀ t, Φ y t ∈ omegaSet (Φ x)) ∧
        (∃ p ∈ omegaSet (Φ x), f p = 0 ∧ Tendsto (Φ y) atBot (𝓝 p)) ∧
        ∃ p ∈ omegaSet (Φ x), f p = 0 ∧ Tendsto (Φ y) atTop (𝓝 p) := by
      intro y hy hfy
      have hyΩ := hsub hy
      obtain ⟨hIy, hyω⟩ := hglob y hy
      have hyinj := hperiodic y hy hfy
      have hcont : Continuous (Φ y) := continuous_iff_continuousAt.2 fun t =>
        (h.deriv hyΩ (hIy ▸ trivial)).continuousAt
      have hlim : ∀ η : ℝ → ℂ, Continuous η → (∀ t, η t ∈ omegaSet (Φ x)) → (∀ p ∈ omegaSet η, f p = 0) →
          ∃ p ∈ omegaSet (Φ x), f p = 0 ∧ Tendsto η atTop (𝓝 p) := by
        intro η hη h1 h2
        have h3 : omegaSet η ⊆ omegaSet (Φ x) := fun p hp => by
          by_contra hpK
          exact not_eventually hp (hc.isClosed.isOpen_compl.mem_nhds hpK) disjoint_compl_left
            (Eventually.of_forall h1)
        have h4 := isPreconnected_omegaSet hη.continuousOn hc (Eventually.of_forall h1)
        have h5 := subsingleton_of_finite h4 (hfin.subset fun p hp => ⟨h3 hp, h2 p hp⟩)
        obtain ⟨p, hp, hp'⟩ := hc.exists_mapClusterPt (u := η) (f := atTop)
          (tendsto_principal.2 (Eventually.of_forall h1))
        exact ⟨p, hp, h2 p hp', hc.tendsto_nhds_of_unique_mapClusterPt (Eventually.of_forall h1)
          fun q _ hq => h5 hq hp'⟩
      refine ⟨hIy, hyω, ?_, ?_⟩
      · obtain ⟨p, hp, h1, h2⟩ := hlim (fun t => Φ y (-t)) (by fun_prop) (fun t => hyω _) fun p hp => by
          have h1 : MapClusterPt p (map Neg.neg atTop) (Φ y) := by
            rw [mapClusterPt_def, map_map]; exact hp
          rw [Filter.map_neg_atTop] at h1
          exact limit_points_zero h hf hf' hx hinj hI hyΩ hIy hyω hyinj
            (fun R => tendsto_abs_atBot_atTop.eventually (eventually_gt_atTop R))
            (hsub (by
              by_contra hpK
              exact not_eventually hp (hc.isClosed.isOpen_compl.mem_nhds hpK) disjoint_compl_left
                (Eventually.of_forall fun t => hyω (-t)))) h1
        refine ⟨p, hp, h1, ?_⟩
        have := h2.comp tendsto_neg_atBot_atTop
        simpa [Function.comp_def] using this
      · exact hlim (Φ y) hcont hyω fun p hp => limit_points_zero h hf hf' hx hinj hI hyΩ hIy hyω hyinj
          (fun R => tendsto_abs_atTop_atTop.eventually (eventually_gt_atTop R))
          (hsub (by
            by_contra hpK
            exact not_eventually hp (hc.isClosed.isOpen_compl.mem_nhds hpK) disjoint_compl_left
              (Eventually.of_forall hyω))) hp
    right; right
    obtain ⟨y, hy, hfy⟩ := hreg
    obtain ⟨-, -, ⟨p, hp, h1, -⟩, -⟩ := hlims y hy hfy
    exact ⟨⟨p, hp, h1⟩, ⟨y, hy, hfy⟩, hlims⟩

theorem exists_flow (hΩ : IsOpen Ω) (hf : ContDiffOn ℝ 1 f Ω) : ∃ I Φ, IsFlow f Ω I Φ := by
  have hF := Field.of_contDiffOn hΩ hf
  choose! J Ψ hΨ using fun x (hx : x ∈ Ω) =>
    exists_maximal hF (t₀ := 0) (x₀ := x) (show ((0 : ℝ), x) ∈ univ ×ˢ Ω from ⟨trivial, hx⟩)
  exact ⟨J, Ψ, hΩ, hF, hΨ⟩

/-- Q248931, **Poincaré–Bendixson theorem**: let `f` be a `C¹` vector field on an open set `Ω` of the plane, and
let `γ` be a maximal solution of `x' = f x` that is defined for all `t ≥ 0`. Assume that its `ω`-limit set is
nonempty, compact and contained in `Ω`, and that it contains only finitely many equilibria. Then the limit
set is either one equilibrium; or the orbit of a nonconstant periodic solution, a simple closed curve; or a connected set that consists of
finitely many equilibria and of orbits (at least one) defined for all times, each of which converges to one of these
equilibria for `t → -∞` and to one of them for `t → ∞` (homoclinic and heteroclinic orbits). -/
theorem poincare_bendixson (hΩ : IsOpen Ω) (hf : ContDiffOn ℝ 1 f Ω) {J : Set ℝ} {γ : ℝ → ℂ}
    (hγ : AMax f Ω 0 x J γ) (hJ : Ici 0 ⊆ J) (hne : (omegaSet γ).Nonempty) (hc : IsCompact (omegaSet γ))
    (hsub : omegaSet γ ⊆ Ω) (hfin : {p ∈ omegaSet γ | f p = 0}.Finite) :
    (∃ p, f p = 0 ∧ omegaSet γ = {p}) ∨
    (∃ (η : ℝ → ℂ) (T : ℝ), 0 < T ∧ Function.Periodic η T ∧ InjOn η (Ico 0 T) ∧
      (∀ t, f (η t) ≠ 0 ∧ HasDerivAt η (f (η t)) t) ∧ omegaSet γ = range η) ∨
    IsConnected (omegaSet γ) ∧ (∃ p ∈ omegaSet γ, f p = 0) ∧ (∃ p ∈ omegaSet γ, f p ≠ 0) ∧
      ∀ y ∈ omegaSet γ, f y ≠ 0 → ∃ η : ℝ → ℂ, η 0 = y ∧
        (∀ t, η t ∈ omegaSet γ ∧ HasDerivAt η (f (η t)) t) ∧
        (∃ p ∈ omegaSet γ, f p = 0 ∧ Tendsto η atBot (𝓝 p)) ∧
        ∃ p ∈ omegaSet γ, f p = 0 ∧ Tendsto η atTop (𝓝 p) := by
  obtain ⟨I, Φ, h⟩ := exists_flow hΩ hf
  have hx : x ∈ Ω := by have := (hγ.1.graph 0 hγ.1.mem).2; rwa [hγ.1.init] at this
  obtain ⟨hJI, hγΦ⟩ := hγ.unique (h.max x hx)
  have he : γ =ᶠ[atTop] Φ x := by
    filter_upwards [eventually_ge_atTop 0] with t ht using hγΦ (hJ ht)
  have hω : omegaSet γ = omegaSet (Φ x) := by
    ext p; exact he.mapClusterPt_iff
  have hcγ : ContinuousOn γ (Ici 0) := fun t ht => (hγ.1.continuousAt (hJ ht)).continuousWithinAt
  have hconn : IsConnected (omegaSet γ) := by
    obtain ⟨K, hK, -, hKev⟩ := eventually_mem_compact hΩ hcγ hne hc hsub
    exact ⟨hne, isPreconnected_omegaSet hcγ hK hKev⟩
  rw [hω] at hne hc hsub hfin hconn ⊢
  have hf' : Field (fun _ => -f) (univ ×ˢ Ω) := Field.of_contDiffOn hΩ hf.neg
  rcases flow_cases h hf.continuousOn hf' hx (hJI ▸ hJ) hne hc hsub hfin with h1 | h1 | ⟨h1, h2, h3⟩
  · exact Or.inl h1
  · right; left
    obtain ⟨y, hy, hfy, hIy, ⟨T, hT, hper, hinj⟩, h2⟩ := h1
    refine ⟨Φ y, T, hT, hper, hinj, fun t => ⟨fun h0 => hfy ?_, h.deriv hy (hIy ▸ trivial)⟩, h2⟩
    have := (equilibrium_const h.field (h.max y hy) (s := t) (hIy ▸ trivial) h0).2 t
    rw [this] at h0; exact h0
  · refine Or.inr (Or.inr ⟨hconn, h1, h2, fun y hy hfy => ?_⟩)
    obtain ⟨h4, h5, h6, h7⟩ := h3 y hy hfy
    exact ⟨Φ y, h.init (hsub hy), fun t => ⟨h5 t, h.deriv (hsub hy) (h4 ▸ trivial)⟩, h6, h7⟩

/-- The classical special case: if a solution stays for `t ≥ 0` in a compact subset of `Ω` and its limit set contains
no equilibrium, then the limit set is the orbit of a nonconstant periodic solution. -/
theorem limit_cycle (hΩ : IsOpen Ω) (hf : ContDiffOn ℝ 1 f Ω) {J : Set ℝ} {γ : ℝ → ℂ}
    (hγ : AMax f Ω 0 x J γ) {K : Set ℂ} (hK : IsCompact K) (hKΩ : K ⊆ Ω) (hstay : ∀ t ∈ J, 0 ≤ t → γ t ∈ K)
    (h0 : ∀ p ∈ omegaSet γ, f p ≠ 0) :
    ∃ (η : ℝ → ℂ) (T : ℝ), 0 < T ∧ Function.Periodic η T ∧ InjOn η (Ico 0 T) ∧
      (∀ t, f (η t) ≠ 0 ∧ HasDerivAt η (f (η t)) t) ∧ omegaSet γ = range η := by
  have hJ : Ici 0 ⊆ J := global_of_compact (Field.of_contDiffOn hΩ hf) hγ hK hKΩ hstay
  have hev : ∀ᶠ t in atTop, γ t ∈ K := by
    filter_upwards [eventually_ge_atTop 0] with t ht using hstay t (hJ ht) ht
  have hsub : omegaSet γ ⊆ K := fun p hp => by
    by_contra hpK
    exact not_eventually hp (hK.isClosed.isOpen_compl.mem_nhds hpK) disjoint_compl_left hev
  obtain ⟨p, -, hp⟩ := hK.exists_mapClusterPt (u := γ) (f := atTop) (tendsto_principal.2 hev)
  rcases poincare_bendixson hΩ hf hγ hJ ⟨p, hp⟩ (hK.of_isClosed_subset (isClosed_omegaSet γ) hsub)
    (hsub.trans hKΩ) (by
      rw [show {p ∈ omegaSet γ | f p = 0} = ∅ from eq_empty_of_forall_notMem fun p hp => h0 p hp.1 hp.2]
      exact finite_empty) with ⟨p, h1, h2⟩ | h1 | ⟨-, ⟨p, h1, h2⟩, -⟩
  · exact absurd h1 (h0 p (h2 ▸ rfl))
  · exact h1
  · exact absurd h2 (h0 p h1)

end Thousand.PoincareBendixson
