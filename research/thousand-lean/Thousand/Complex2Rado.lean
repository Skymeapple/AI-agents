import Mathlib.Analysis.Complex.Harmonic.Poisson
import Mathlib.Analysis.Convex.Gauge
import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-!
# Radó's theorem on harmonic functions: the sign argument

Let `Ω` be a bounded convex open set in the plane and let `μ` be a homeomorphism from the unit circle to the boundary
of `Ω`. For `p ∈ Ω` and a unit vector `n` the function `ζ ↦ Re (n̄ (μ ζ - p))` on the circle changes its sign exactly at
two points `a`, `b`, and a real affine function that vanishes at `a` and `b` has the same sign pattern, up to a factor
`±1` (`core`). This is the only geometric fact that the proof in `Thousand.RadoHarmonic` needs.
-/

set_option autoImplicit false

open Filter Topology Set Metric Complex
open scoped ComplexConjugate Real

namespace Thousand.Rado

/-- The boundary function, extended by `0` to the plane. -/
noncomputable def ext {Ω : Set ℂ} (μ : sphere (0 : ℂ) 1 ≃ₜ frontier Ω) : ℂ → ℂ := by
  classical exact fun ζ => if h : ζ ∈ sphere (0 : ℂ) 1 then (μ ⟨ζ, h⟩ : ℂ) else 0

theorem ext_apply {Ω : Set ℂ} (μ : sphere (0 : ℂ) 1 ≃ₜ frontier Ω) (ζ : sphere (0 : ℂ) 1) :
    ext μ (ζ : ℂ) = μ ζ := by
  simp only [ext, dif_pos ζ.2]

theorem continuousOn_ext {Ω : Set ℂ} (μ : sphere (0 : ℂ) 1 ≃ₜ frontier Ω) : ContinuousOn (ext μ) (sphere 0 1) := by
  rw [continuousOn_iff_continuous_domRestrict]
  have : (sphere (0 : ℂ) 1).domRestrict (ext μ) = fun ζ => (μ ζ : ℂ) := by ext1 ζ; exact ext_apply μ ζ
  rw [this]
  exact continuous_subtype_val.comp μ.continuous

/-- Polar coordinates with the centre `p`: `ψ v` is the parameter of the boundary point in the direction `v`. -/
structure Polar (g : ℂ → ℂ) (p : ℂ) (ψ : ℂ → ℂ) (r : ℂ → ℝ) : Prop where
  cont : ContinuousOn ψ (sphere 0 1)
  maps : ∀ v ∈ sphere (0 : ℂ) 1, ψ v ∈ sphere (0 : ℂ) 1
  inj : InjOn ψ (sphere 0 1)
  surj : ∀ ζ ∈ sphere (0 : ℂ) 1, ∃ v ∈ sphere (0 : ℂ) 1, ψ v = ζ
  pos : ∀ v ∈ sphere (0 : ℂ) 1, 0 < r v
  eq : ∀ v ∈ sphere (0 : ℂ) 1, g (ψ v) = p + r v * v

theorem exists_polar {Ω : Set ℂ} (ho : IsOpen Ω) (hc : Convex ℝ Ω) (hb : Bornology.IsBounded Ω)
    (μ : sphere (0 : ℂ) 1 ≃ₜ frontier Ω) {p : ℂ} (hp : p ∈ Ω) : ∃ ψ r, Polar (ext μ) p ψ r := by
  classical
  set s : Set ℂ := (fun x => p + x) ⁻¹' Ω with hs
  have hs0 : s ∈ 𝓝 (0 : ℂ) := (ho.preimage (by fun_prop)).mem_nhds (by simpa [hs] using hp)
  have hsc : Convex ℝ s := hc.translate_preimage_right p
  have hsb : Bornology.IsVonNBounded ℝ s := by
    rw [NormedSpace.isVonNBounded_iff]
    have : s = (fun x => -p + x) '' Ω := by
      ext x; simp only [hs, mem_preimage, mem_image]
      exact ⟨fun h => ⟨p + x, h, by ring⟩, fun ⟨y, hy, hyx⟩ => by rw [← hyx]; simpa using hy⟩
    rw [this]
    exact (LipschitzWith.of_dist_le_mul (K := 1) fun x y => by simp).isBounded_image hb
  have hg : ∀ v : ℂ, v ≠ 0 → 0 < gauge s v := fun v hv => (gauge_pos (absorbent_nhds_zero hs0) hsb).2 hv
  have hgc : Continuous (gauge s) := continuous_gauge hsc hs0
  have hfr (x : ℂ) : p + x ∈ frontier Ω ↔ gauge s x = 1 := by
    rw [gauge_eq_one_iff_mem_frontier hsc hs0, hs]
    have := (Homeomorph.addLeft p).preimage_frontier Ω
    rw [show (fun x => p + x) ⁻¹' Ω = (Homeomorph.addLeft p) ⁻¹' Ω from rfl, ← this]; rfl
  have hne (v : ℂ) (hv : v ∈ sphere (0 : ℂ) 1) : v ≠ 0 := ne_of_mem_sphere hv one_ne_zero
  have hmem (v : sphere (0 : ℂ) 1) : p + ((gauge s v)⁻¹ : ℝ) * (v : ℂ) ∈ frontier Ω := by
    rw [hfr, ← real_smul, gauge_smul_of_nonneg (inv_nonneg.2 (gauge_nonneg _)), smul_eq_mul,
      inv_mul_cancel₀ (hg _ (hne v v.2)).ne']
  let τ : sphere (0 : ℂ) 1 → frontier Ω := fun v => ⟨_, hmem v⟩
  have hτ : Continuous τ := by
    refine Continuous.subtype_mk ?_ _
    have h1 : Continuous fun v : sphere (0 : ℂ) 1 => (gauge s v)⁻¹ :=
      (hgc.comp continuous_subtype_val).inv₀ fun v => (hg _ (hne v v.2)).ne'
    exact continuous_const.add ((continuous_ofReal.comp h1).mul continuous_subtype_val)
  let ψ : ℂ → ℂ := fun v => if h : v ∈ sphere (0 : ℂ) 1 then (μ.symm (τ ⟨v, h⟩) : ℂ) else 0
  have hψ (v : sphere (0 : ℂ) 1) : ψ v = μ.symm (τ v) := by simp only [ψ, dif_pos v.2]
  refine ⟨ψ, fun v => (gauge s v)⁻¹, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [continuousOn_iff_continuous_domRestrict]
    have : (sphere (0 : ℂ) 1).domRestrict ψ = fun v => (μ.symm (τ v) : ℂ) := by ext1 v; exact hψ v
    rw [this]
    exact continuous_subtype_val.comp (μ.symm.continuous.comp hτ)
  · intro v hv; rw [hψ ⟨v, hv⟩]; exact (μ.symm (τ ⟨v, hv⟩)).2
  · intro v hv w hw hvw
    rw [hψ ⟨v, hv⟩, hψ ⟨w, hw⟩] at hvw
    have h1 := congrArg Subtype.val (μ.symm.injective (Subtype.val_injective hvw))
    simp only [τ, add_right_inj] at h1
    have h2 := congrArg norm h1
    rw [norm_mul, norm_mul, mem_sphere_zero_iff_norm.1 hv, mem_sphere_zero_iff_norm.1 hw, mul_one, mul_one,
      norm_real, norm_real, Real.norm_of_nonneg (inv_nonneg.2 (gauge_nonneg _)),
      Real.norm_of_nonneg (inv_nonneg.2 (gauge_nonneg _))] at h2
    rw [h2] at h1
    exact mul_left_cancel₀ (ofReal_ne_zero.2 (inv_pos.2 (hg w (hne w hw))).ne') h1
  · intro ζ hζ
    set x : ℂ := μ ⟨ζ, hζ⟩ - p with hx
    have hgx : gauge s x = 1 := by
      rw [← hfr, hx, add_sub_cancel]; exact (μ ⟨ζ, hζ⟩).2
    have hx0 : x ≠ 0 := by rintro h; rw [h, gauge_zero] at hgx; exact zero_ne_one hgx
    have hnx : 0 < ‖x‖ := norm_pos_iff.2 hx0
    have hv : ((‖x‖⁻¹ : ℝ) : ℂ) * x ∈ sphere (0 : ℂ) 1 := by
      rw [mem_sphere_zero_iff_norm, norm_mul, norm_real, Real.norm_of_nonneg (by positivity), inv_mul_cancel₀ hnx.ne']
    refine ⟨_, hv, ?_⟩
    rw [hψ ⟨_, hv⟩]
    have h1 : τ ⟨_, hv⟩ = μ ⟨ζ, hζ⟩ := by
      ext1
      simp only [τ]
      rw [← real_smul (x := ‖x‖⁻¹), gauge_smul_of_nonneg (by positivity), hgx, smul_eq_mul, mul_one, inv_inv, real_smul,
        ← mul_assoc, ← ofReal_mul, mul_inv_cancel₀ hnx.ne', ofReal_one, one_mul, hx, add_sub_cancel]
    rw [h1, Homeomorph.symm_apply_apply]
  · exact fun v hv => inv_pos.2 (hg v (hne v hv))
  · intro v hv
    rw [hψ ⟨v, hv⟩, ext_apply, Homeomorph.apply_symm_apply]

/-! ### Affine functions on the circle -/

theorem affine_zeros {a b N : ℂ} {m : ℝ} (ha : a ∈ sphere (0 : ℂ) 1) (hb : b ∈ sphere (0 : ℂ) 1) (hab : a ≠ b)
    (hN : N ≠ 0 ∨ m ≠ 0) (h1 : (conj N * a).re = m) (h2 : (conj N * b).re = m) :
    (∀ ζ ∈ sphere (0 : ℂ) 1, (conj N * ζ).re = m → ζ = a ∨ ζ = b) ∧
      (∃ ζ ∈ sphere (0 : ℂ) 1, m < (conj N * ζ).re) ∧ ∃ ζ ∈ sphere (0 : ℂ) 1, (conj N * ζ).re < m := by
  have hN0 : N ≠ 0 := by
    rintro rfl
    simp at h1
    exact hN.elim (fun h => h rfl) fun h => h h1.symm
  have hc : conj N ≠ 0 := (map_ne_zero _).2 hN0
  have hsq (ζ : ℂ) (hζ : ζ ∈ sphere (0 : ℂ) 1) : (conj N * ζ).re ^ 2 + (conj N * ζ).im ^ 2 = ‖N‖ ^ 2 := by
    have : ‖conj N * ζ‖ ^ 2 = ‖N‖ ^ 2 := by rw [norm_mul, norm_conj, mem_sphere_zero_iff_norm.1 hζ, mul_one]
    rw [← this, ← normSq_eq_norm_sq, normSq_apply]; ring
  have hinj {x y : ℂ} (h : (conj N * x).re = (conj N * y).re) (h' : (conj N * x).im = (conj N * y).im) : x = y :=
    mul_left_cancel₀ hc (Complex.ext h h')
  have h3 : (conj N * a).im = -(conj N * b).im := by
    have e1 := hsq a ha
    have e2 := hsq b hb
    rw [h1] at e1; rw [h2] at e2
    have e3 : (conj N * a).im ^ 2 = (conj N * b).im ^ 2 := by linarith
    rcases sq_eq_sq_iff_eq_or_eq_neg.1 e3 with h | h
    · exact absurd (hinj (h1.trans h2.symm) h) hab
    · exact h
  have h4 : (conj N * a).im ≠ 0 := fun h => hab (hinj (h1.trans h2.symm) (by rw [h3] at h ⊢; linarith))
  have h5 : m ^ 2 < ‖N‖ ^ 2 := by
    have := hsq a ha
    rw [h1] at this
    have := sq_pos_of_ne_zero h4
    linarith
  have h6 := abs_lt_of_sq_lt_sq h5 (norm_nonneg N)
  have hn : 0 < ‖N‖ := norm_pos_iff.2 hN0
  have hu : ((‖N‖⁻¹ : ℝ) : ℂ) * N ∈ sphere (0 : ℂ) 1 := by
    rw [mem_sphere_zero_iff_norm, norm_mul, norm_real, Real.norm_of_nonneg (by positivity), inv_mul_cancel₀ hn.ne']
  have hu' : conj N * (((‖N‖⁻¹ : ℝ) : ℂ) * N) = (‖N‖ : ℝ) := by
    rw [mul_left_comm, conj_mul', ← ofReal_pow, ← ofReal_mul]; congr 1; field_simp
  refine ⟨fun ζ hζ h => ?_, ⟨_, hu, ?_⟩, ⟨-(((‖N‖⁻¹ : ℝ) : ℂ) * N), ?_, ?_⟩⟩
  · have e1 := hsq a ha
    have e2 := hsq ζ hζ
    rw [h1] at e1; rw [h] at e2
    have e3 : (conj N * ζ).im ^ 2 = (conj N * a).im ^ 2 := by linarith
    rcases sq_eq_sq_iff_eq_or_eq_neg.1 e3 with h' | h'
    · exact .inl (hinj (h.trans h1.symm) h')
    · exact .inr (hinj (h.trans h2.symm) (by linarith))
  · rw [hu', ofReal_re]; exact (abs_lt.1 h6).2
  · rw [mem_sphere_zero_iff_norm, norm_neg]; exact mem_sphere_zero_iff_norm.1 hu
  · rw [mul_neg, hu', neg_re, ofReal_re]; linarith [(abs_lt.1 h6).1]

theorem pos_of_preconnected {T : Set ℂ} (hT : IsPreconnected T) {f : ℂ → ℝ} (hf : ContinuousOn f T)
    (h0 : ∀ x ∈ T, f x ≠ 0) {x y : ℂ} (hx : x ∈ T) (hy : y ∈ T) (h : 0 < f x) : 0 < f y := by
  by_contra hlt
  obtain ⟨z, hz, hz0⟩ := hT.intermediate_value hy hx hf ⟨not_lt.1 hlt, h.le⟩
  exact h0 z hz hz0

theorem isPreconnected_halfCircle {n : ℂ} (hn : ‖n‖ = 1) :
    IsPreconnected {v | v ∈ sphere (0 : ℂ) 1 ∧ 0 < (conj n * v).re} := by
  have hnn : n * conj n = 1 := by rw [mul_conj', hn]; simp
  have h1 : {v | v ∈ sphere (0 : ℂ) 1 ∧ 0 < (conj n * v).re} =
      (fun θ : ℝ => n * exp (θ * I)) '' Ioo (-(π / 2)) (π / 2) := by
    ext v
    constructor
    · rintro ⟨hv, h⟩
      have hnv : ‖conj n * v‖ = 1 := by rw [norm_mul, norm_conj, hn, mem_sphere_zero_iff_norm.1 hv, one_mul]
      refine ⟨arg (conj n * v), abs_lt.1 (abs_arg_lt_pi_div_two_iff.2 (.inl h)), ?_⟩
      have h2 := norm_mul_exp_arg_mul_I (conj n * v)
      rw [hnv, ofReal_one, one_mul] at h2
      simp only
      rw [h2, ← mul_assoc, hnn, one_mul]
    · rintro ⟨θ, hθ, rfl⟩
      refine ⟨?_, ?_⟩
      · rw [mem_sphere_zero_iff_norm, norm_mul, hn, norm_exp_ofReal_mul_I, one_mul]
      · rw [← mul_assoc, mul_comm (conj n), hnn, one_mul, exp_ofReal_mul_I_re]
        exact Real.cos_pos_of_mem_Ioo hθ
  rw [h1]
  exact isPreconnected_Ioo.image _ (by fun_prop)

theorem circle_eq_of_re_eq_zero {n v : ℂ} (hn : ‖n‖ = 1) (hv : v ∈ sphere (0 : ℂ) 1) (h : (conj n * v).re = 0) :
    v = I * n ∨ v = -(I * n) := by
  have hnn : n * conj n = 1 := by rw [mul_conj', hn]; simp
  have h1 : (conj n * v).im ^ 2 = 1 := by
    have : ‖conj n * v‖ ^ 2 = 1 := by rw [norm_mul, norm_conj, hn, mem_sphere_zero_iff_norm.1 hv]; norm_num
    rw [← normSq_eq_norm_sq, normSq_apply, h] at this
    linarith
  have h2 : v = n * (conj n * v) := by rw [← mul_assoc, hnn, one_mul]
  rcases mul_self_eq_one_iff.1 ((sq _).symm.trans h1) with h3 | h3
  · left
    have : conj n * v = I := Complex.ext (by simpa using h) (by simpa using h3)
    rw [h2, this, mul_comm]
  · right
    have : conj n * v = -I := Complex.ext (by simpa using h) (by simpa using h3)
    rw [h2, this]; ring

theorem average_pos {Φ : ℂ → ℝ} (hΦ : ContinuousOn Φ (sphere 0 1)) (h0 : ∀ ζ ∈ sphere (0 : ℂ) 1, 0 ≤ Φ ζ) {x : ℂ}
    (hx : x ∈ sphere (0 : ℂ) 1) (hpos : 0 < Φ x) : 0 < Real.circleAverage Φ 0 1 := by
  have hcirc (θ : ℝ) : circleMap 0 1 θ ∈ sphere (0 : ℂ) 1 := circleMap_mem_sphere 0 zero_le_one θ
  have hx' := hx
  rw [← abs_one, ← image_circleMap_Ioc] at hx'
  obtain ⟨θ, hθ, rfl⟩ := hx'
  rw [Real.circleAverage_def, smul_eq_mul]
  refine mul_pos (by positivity) ?_
  exact intervalIntegral.integral_pos (a := 0) (b := 2 * π) (f := fun θ => Φ (circleMap 0 1 θ)) (by positivity)
    (hΦ.comp (continuous_circleMap 0 1).continuousOn fun θ _ => hcirc θ) (fun θ _ => h0 _ (hcirc θ))
    ⟨θ, Ioc_subset_Icc_self hθ, hpos⟩

/-- The sign argument. -/
theorem core {g ψ : ℂ → ℂ} {r : ℂ → ℝ} {p : ℂ} (hg : ContinuousOn g (sphere 0 1)) (H : Polar g p ψ r) {n N : ℂ} {m : ℝ}
    (hn : ‖n‖ = 1) (hN : N ≠ 0 ∨ m ≠ 0) (ha : (conj N * ψ (I * n)).re = m) (hb : (conj N * ψ (-(I * n))).re = m)
    {W : ℂ → ℝ} (hW : ContinuousOn W (sphere 0 1)) (hW0 : ∀ ζ ∈ sphere (0 : ℂ) 1, 0 < W ζ) :
    Real.circleAverage (fun ζ => (conj n * (g ζ - p)).re * ((conj N * ζ).re - m) * W ζ) 0 1 ≠ 0 := by
  have hnn : conj n * n = 1 := by rw [conj_mul', hn]; simp
  have hin : I * n ∈ sphere (0 : ℂ) 1 := by rw [mem_sphere_zero_iff_norm, norm_mul, norm_I, hn, one_mul]
  have hin' : -(I * n) ∈ sphere (0 : ℂ) 1 := by
    rw [mem_sphere_zero_iff_norm, norm_neg, norm_mul, norm_I, hn, one_mul]
  have hab : ψ (I * n) ≠ ψ (-(I * n)) := fun h => by
    have h1 := H.inj hin hin' h
    have h2 : I * n = 0 := by linear_combination h1 / 2
    exact ne_of_mem_sphere hin one_ne_zero h2
  obtain ⟨hz, ⟨x, hx, hxp⟩, ⟨y, hy, hyn⟩⟩ := affine_zeros (H.maps _ hin) (H.maps _ hin') hab hN ha hb
  set q : ℂ → ℝ := fun ζ => (conj N * ζ).re - m with hq
  have hqc : Continuous q := by simp only [hq]; fun_prop
  -- the sign of `q` on the two half circles
  have hhalf (e : ℂ) (he : ‖e‖ = 1) (hen : e = n ∨ e = -n) :
      IsPreconnected (ψ '' {v | v ∈ sphere (0 : ℂ) 1 ∧ 0 < (conj e * v).re}) ∧
        ∀ ζ ∈ ψ '' {v | v ∈ sphere (0 : ℂ) 1 ∧ 0 < (conj e * v).re}, q ζ ≠ 0 := by
    refine ⟨(isPreconnected_halfCircle he).image _ (H.cont.mono fun v hv => hv.1), ?_⟩
    rintro ζ ⟨v, ⟨hv, hv0⟩, rfl⟩ h
    have h1 : v = I * n ∨ v = -(I * n) :=
      (hz _ (H.maps v hv) (sub_eq_zero.1 h)).imp (fun h => H.inj hv hin h) fun h => H.inj hv hin' h
    have h2 : (conj n * v).re = 0 := by
      rcases h1 with rfl | rfl
      · rw [mul_left_comm, hnn]; simp
      · rw [mul_neg, mul_left_comm, hnn]; simp
    rcases hen with rfl | rfl
    · exact hv0.ne' h2
    · rw [map_neg, neg_mul, neg_re, h2] at hv0; simp at hv0
  obtain ⟨hP, hP0⟩ := hhalf n hn (.inl rfl)
  obtain ⟨hQ, hQ0⟩ := hhalf (-n) (by rwa [norm_neg]) (.inr rfl)
  have hdecomp (ζ : ℂ) (hζ : ζ ∈ sphere (0 : ℂ) 1) (h0 : q ζ ≠ 0) :
      ζ ∈ ψ '' {v | v ∈ sphere (0 : ℂ) 1 ∧ 0 < (conj n * v).re} ∨
        ζ ∈ ψ '' {v | v ∈ sphere (0 : ℂ) 1 ∧ 0 < (conj (-n) * v).re} := by
    obtain ⟨v, hv, rfl⟩ := H.surj ζ hζ
    rcases lt_trichotomy (conj n * v).re 0 with h | h | h
    · right; exact ⟨v, ⟨hv, by rw [map_neg, neg_mul, neg_re]; linarith⟩, rfl⟩
    · refine absurd ?_ h0
      rcases circle_eq_of_re_eq_zero hn hv h with rfl | rfl
      · simp only [hq, ha, sub_self]
      · simp only [hq, hb, sub_self]
    · left; exact ⟨v, ⟨hv, h⟩, rfl⟩
  have hG (v : ℂ) (hv : v ∈ sphere (0 : ℂ) 1) : (conj n * (g (ψ v) - p)).re = r v * (conj n * v).re := by
    rw [H.eq v hv, add_sub_cancel_left, mul_left_comm, re_ofReal_mul]
  have hnS : n ∈ sphere (0 : ℂ) 1 := mem_sphere_zero_iff_norm.2 hn
  have hnP : ψ n ∈ ψ '' {v | v ∈ sphere (0 : ℂ) 1 ∧ 0 < (conj n * v).re} := ⟨n, ⟨hnS, by rw [hnn]; simp⟩, rfl⟩
  -- the product has a constant sign
  have hsign : ∃ s : ℝ, (∀ ζ ∈ sphere (0 : ℂ) 1, 0 ≤ s * ((conj n * (g ζ - p)).re * q ζ)) ∧
      0 < s * ((conj n * (g (ψ n) - p)).re * q (ψ n)) := by
    have hqx : 0 < q x := sub_pos.2 hxp
    have hqy : q y < 0 := sub_neg.2 hyn
    have hGn : 0 < (conj n * (g (ψ n) - p)).re := by
      rw [hG n hnS, hnn]; simpa using H.pos n hnS
    have key (s : ℝ) (h1 : ∀ ζ ∈ ψ '' {v | v ∈ sphere (0 : ℂ) 1 ∧ 0 < (conj n * v).re}, 0 < s * q ζ)
        (h2 : ∀ ζ ∈ ψ '' {v | v ∈ sphere (0 : ℂ) 1 ∧ 0 < (conj (-n) * v).re}, s * q ζ < 0) :
        (∀ ζ ∈ sphere (0 : ℂ) 1, 0 ≤ s * ((conj n * (g ζ - p)).re * q ζ)) ∧
          0 < s * ((conj n * (g (ψ n) - p)).re * q (ψ n)) := by
      constructor
      · intro ζ hζ
        by_cases h0 : q ζ = 0
        · rw [h0]; simp
        rw [mul_left_comm]
        rcases hdecomp ζ hζ h0 with h | h
        · have h3 := h1 ζ h
          obtain ⟨v, ⟨hv, hv0⟩, rfl⟩ := h
          rw [hG v hv]
          exact (mul_pos (mul_pos (H.pos v hv) hv0) h3).le
        · have h3 := h2 ζ h
          obtain ⟨v, ⟨hv, hv0⟩, rfl⟩ := h
          rw [map_neg, neg_mul, neg_re] at hv0
          rw [hG v hv]
          exact (mul_pos_of_neg_of_neg (mul_neg_of_pos_of_neg (H.pos v hv) (by linarith)) h3).le
      · rw [mul_left_comm]; exact mul_pos hGn (h1 _ hnP)
    have hnegc : Continuous fun ζ => -q ζ := hqc.neg
    rcases lt_or_gt_of_ne (hP0 _ hnP) with h | h
    · have a1 : ∀ ζ ∈ ψ '' {v | v ∈ sphere (0 : ℂ) 1 ∧ 0 < (conj n * v).re}, 0 < -q ζ := fun ζ hζ =>
        pos_of_preconnected hP hnegc.continuousOn (fun z hz => neg_ne_zero.2 (hP0 z hz)) hnP hζ (neg_pos.2 h)
      have hxQ := (hdecomp x hx hqx.ne').resolve_left fun h' => by linarith [a1 x h']
      refine ⟨-1, key (-1) (fun ζ hζ => by linarith [a1 ζ hζ]) fun ζ hζ => ?_⟩
      linarith [pos_of_preconnected hQ hqc.continuousOn hQ0 hxQ hζ hqx]
    · have a1 : ∀ ζ ∈ ψ '' {v | v ∈ sphere (0 : ℂ) 1 ∧ 0 < (conj n * v).re}, 0 < q ζ := fun ζ hζ =>
        pos_of_preconnected hP hqc.continuousOn hP0 hnP hζ h
      have hyQ := (hdecomp y hy hqy.ne).resolve_left fun h' => by linarith [a1 y h']
      refine ⟨1, key 1 (fun ζ hζ => by linarith [a1 ζ hζ]) fun ζ hζ => ?_⟩
      linarith [pos_of_preconnected hQ hnegc.continuousOn (fun z hz => neg_ne_zero.2 (hQ0 z hz)) hyQ hζ (neg_pos.2 hqy)]
  obtain ⟨s, hs1, hs2⟩ := hsign
  intro h0
  set Φ : ℂ → ℝ := fun ζ => s * ((conj n * (g ζ - p)).re * q ζ * W ζ) with hΦ
  have hΦc : ContinuousOn Φ (sphere 0 1) := by
    refine continuousOn_const.mul ((ContinuousOn.mul ?_ hqc.continuousOn).mul hW)
    exact continuous_re.comp_continuousOn (continuousOn_const.mul (hg.sub continuousOn_const))
  have h1 : Real.circleAverage Φ 0 1 = s * 0 := by
    rw [← h0]; exact Real.circleAverage_fun_smul (a := s)
  rw [mul_zero] at h1
  refine (average_pos hΦc (fun ζ hζ => ?_) (H.maps n hnS) ?_).ne' h1
  · have : Φ ζ = s * ((conj n * (g ζ - p)).re * q ζ) * W ζ := by simp only [hΦ]; ring
    rw [this]; exact mul_nonneg (hs1 ζ hζ) (hW0 ζ hζ).le
  · have : Φ (ψ n) = s * ((conj n * (g (ψ n) - p)).re * q (ψ n)) * W (ψ n) := by simp only [hΦ]; ring
    rw [this]; exact mul_pos hs2 (hW0 _ (H.maps n hnS))

end Thousand.Rado
