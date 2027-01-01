import Mathlib.Analysis.Complex.HasPrimitives
import Mathlib.Analysis.Calculus.FDeriv.Measurable
import Mathlib.MeasureTheory.Integral.IntervalIntegral.AbsolutelyContinuousFun
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls
import Mathlib.Topology.Baire.LocallyCompactRegular
import Mathlib.Topology.Baire.Lemmas
import Mathlib.Topology.Order.Separable
import Mathlib.Tactic

/-!
# The Looman-Menchoff theorem

A continuous function on an open subset of the plane whose partial derivatives exist everywhere and satisfy the Cauchy-Riemann equations
is holomorphic.

The set of points near which `f` is not holomorphic is relatively closed. By the Baire category theorem, if it is not empty, it has a
portion on which the difference quotients of `f` are bounded. Menchoff's lemma bounds the integral of `f` over the boundary of a square
by the area of the part of the square outside this set. Subdividing one finds that the integral vanishes.
-/

set_option autoImplicit false

open MeasureTheory Set Filter Topology Metric
open scoped ENNReal NNReal

namespace Thousand.LoomanMenchoff

/-! ### Menchoff's lemma -/

/-- The one-dimensional estimate. -/
theorem one_dim {g g' : ℝ → ℝ} {a b N : ℝ} {K : Set ℝ} (hK : IsCompact K) (hK0 : K.Nonempty) (hKs : K ⊆ Icc a b) (hN : 0 ≤ N)
    (hd : ∀ y ∈ K, HasDerivAt g (g' y) y) (hl : ∀ y ∈ K, ∀ t ∈ Icc a b, |g t - g y| ≤ N * |t - y|) :
    |g b - g a - ∫ y in K, g' y| ≤ 5 * N * volume.real (Icc a b \ K) := by
  obtain ⟨k, hk, hkm⟩ := hK.exists_isGreatest hK0
  obtain ⟨j, hj, hjm⟩ := hK.exists_isLeast hK0
  have hab : a ≤ b := (hKs hk).1.trans (hKs hk).2
  have hL : LipschitzOnWith ⟨N, hN⟩ g K := LipschitzOnWith.of_dist_le_mul fun x hx y hy => by
    rw [Real.dist_eq, Real.dist_eq]; exact hl y hy x (hKs hx)
  obtain ⟨G, hG, hGg⟩ := hL.extend_real
  have hG' (x y : ℝ) : |G x - G y| ≤ N * |x - y| := by
    have := hG.dist_le_mul x y; rwa [Real.dist_eq, Real.dist_eq] at this
  have hfin : volume (Icc a b \ K) ≠ ∞ := (measure_mono sdiff_subset).trans_lt measure_Icc_lt_top |>.ne
  have hk2 : b - k ≤ volume.real (Icc a b \ K) := by
    have h1 : Ioc k b ⊆ Icc a b \ K := fun x hx => ⟨⟨(hKs hk).1.trans hx.1.le, hx.2⟩, fun h => (hkm h).not_gt hx.1⟩
    have h2 := measureReal_mono h1 hfin
    rwa [Real.volume_real_Ioc_of_le (hKs hk).2] at h2
  have hj2 : j - a ≤ volume.real (Icc a b \ K) := by
    have h1 : Ico a j ⊆ Icc a b \ K := fun x hx => ⟨⟨hx.1, hx.2.le.trans (hKs hj).2⟩, fun h => (hjm h).not_gt hx.2⟩
    have h2 := measureReal_mono h1 hfin
    rwa [Real.volume_real_Ico_of_le (hKs hj).1] at h2
  have hint : ∫ x in a..b, deriv G x = G b - G a := (hG.lipschitzOnWith.absolutelyContinuousOnInterval).integral_deriv_eq_sub
  have hdG (x : ℝ) : ‖deriv G x‖ ≤ N := norm_deriv_le_of_lipschitz hG
  have hGi : IntegrableOn (deriv G) (Icc a b) :=
    Measure.integrableOn_of_bounded measure_Icc_lt_top.ne (measurable_deriv G).aestronglyMeasurable (.of_forall hdG)
  have hsplit : ∫ x in a..b, deriv G x = (∫ x in K, deriv G x) + ∫ x in Icc a b \ K, deriv G x := by
    rw [intervalIntegral.integral_of_le hab, ← integral_Icc_eq_integral_Ioc, ← setIntegral_union disjoint_sdiff_self_right
      (measurableSet_Icc.diff hK.measurableSet) (hGi.mono_set hKs) (hGi.mono_set sdiff_subset), union_sdiff_cancel hKs]
  have hrest : |∫ x in Icc a b \ K, deriv G x| ≤ N * volume.real (Icc a b \ K) :=
    norm_setIntegral_le_of_norm_le_const hfin.lt_top fun x _ => hdG x
  have hKe : ∫ x in K, deriv G x = ∫ x in K, g' x := by
    refine setIntegral_congr_ae hK.measurableSet ?_
    have h1 : ∀ᵐ x : ℝ, x ∉ {x ∈ K | 𝓝[K \ {x}] x = ⊥} := by
      refine measure_eq_zero_iff_ae_notMem.1 (Countable.measure_zero ?_ _)
      exact countable_ofPred_isolated_within
    filter_upwards [h1, hG.ae_differentiableAt_real] with x hx hGx hxK
    have h2 : UniqueDiffWithinAt ℝ K x := by
      rw [uniqueDiffWithinAt_iff_accPt, accPt_principal_iff_nhdsWithin]
      exact ⟨fun h => hx ⟨hxK, h⟩⟩
    have h3 : HasDerivWithinAt G (g' x) K x := (hd x hxK).hasDerivWithinAt.congr (fun y hy => (hGg hy).symm) (hGg hxK).symm
    exact h2.eq_deriv _ hGx.hasDerivAt.hasDerivWithinAt h3
  have e1 := hl k hk b (right_mem_Icc.2 hab)
  have e2 := hl j hj a (left_mem_Icc.2 hab)
  have e3 := hG' b k
  have e4 := hG' a j
  rw [← hGg hk] at e3
  rw [← hGg hj] at e4
  have f1 : N * |b - k| ≤ N * volume.real (Icc a b \ K) := by
    rw [abs_of_nonneg (by linarith [(hKs hk).2])]; gcongr
  have f2 : N * |a - j| ≤ N * volume.real (Icc a b \ K) := by
    rw [abs_sub_comm, abs_of_nonneg (by linarith [(hKs hj).1])]; gcongr
  rw [abs_le] at e1 e2 e3 e4 hrest ⊢
  rw [hint, hKe] at hsplit
  constructor <;> linarith [e1.1, e1.2, e2.1, e2.2, e3.1, e3.2, e4.1, e4.2, hrest.1, hrest.2]

/-- **Menchoff's lemma**, for one of the two partial derivatives. -/
theorem menchoff {F : ℝ → ℝ → ℝ} (hF : Continuous F.uncurry) {E : Set (ℝ × ℝ)} (hE : IsCompact E) {a b c d a' b' c' d' N ρ p q : ℝ}
    (hN : 0 ≤ N) (hρ0 : 0 ≤ ρ) (hEs : E ⊆ Icc a b ×ˢ Icc c d) (hp : (p, d) ∈ E) (hq : (q, c) ∈ E) (ha : a' ≤ a) (hb : b ≤ b') (hc : c' ≤ c)
    (hd : d ≤ d') (hρ : b' - a' ≤ ρ * (d' - c')) (hdiff : ∀ z ∈ E, DifferentiableAt ℝ (F z.1) z.2)
    (hlx : ∀ z ∈ E, ∀ x ∈ Icc a b, |F x z.2 - F z.1 z.2| ≤ N * |x - z.1|)
    (hly : ∀ z ∈ E, ∀ y ∈ Icc c d, |F z.1 y - F z.1 z.2| ≤ N * |y - z.2|) :
    |(∫ x in a..b, (F x d - F x c)) - ∫ z in E, deriv (F z.1) z.2| ≤
      (3 * ρ + 5) * N * volume.real ((Icc a' b' ×ˢ Icc c' d') \ E) := by
  have hpI := hEs hp
  have hqI := hEs hq
  have hab : a ≤ b := hpI.1.1.trans hpI.1.2
  have hcd : c ≤ d := hpI.2.1
  have hEm := hE.measurableSet
  have hmd : Measurable fun z : ℝ × ℝ => deriv (F z.1) z.2 := measurable_deriv_with_param hF
  -- the derivative is bounded on `E`
  have hline (t : ℝ) : ∀ᵐ z : ℝ × ℝ, z.2 ≠ t := by
    have h1 : (volume : Measure (ℝ × ℝ)) (univ ×ˢ {t}) = 0 := by
      rw [Measure.volume_eq_prod, Measure.prod_prod, Real.volume_singleton, mul_zero]
    filter_upwards [measure_eq_zero_iff_ae_notMem.1 h1] with z hz h
    exact hz ⟨mem_univ _, h⟩
  have hdb : ∀ᵐ z : ℝ × ℝ, z ∈ E → ‖deriv (F z.1) z.2‖ ≤ N := by
    filter_upwards [hline c, hline d] with z h1 h2 hz
    have h3 := (hEs hz).2
    have h4 : Icc c d ∈ 𝓝 z.2 := Icc_mem_nhds (lt_of_le_of_ne h3.1 h1.symm) (lt_of_le_of_ne h3.2 h2)
    exact (hdiff z hz).hasDerivAt.le_of_lip' hN (by filter_upwards [h4] with y hy using hly z hz y hy)
  have hi : IntegrableOn (fun z : ℝ × ℝ => deriv (F z.1) z.2) E :=
    Measure.integrableOn_of_bounded hE.measure_lt_top.ne hmd.aestronglyMeasurable ((ae_restrict_iff' hEm).2 hdb)
  have hii : Integrable (E.indicator fun z : ℝ × ℝ => deriv (F z.1) z.2) := hi.integrable_indicator hEm
  let S (x : ℝ) : Set ℝ := {y | (x, y) ∈ E}
  have hSc (x : ℝ) : IsCompact (S x) := by
    have h1 : IsClosed (S x) := hE.isClosed.preimage (by fun_prop)
    exact isCompact_Icc.of_isClosed_subset h1 fun y hy => (hEs hy).2
  let H : ℝ → ℝ := fun x => ∫ y in S x, deriv (F x) y
  have hH (x : ℝ) : ∫ y, E.indicator (fun z : ℝ × ℝ => deriv (F z.1) z.2) (x, y) = H x := by
    change _ = ∫ y in S x, deriv (F x) y
    rw [← integral_indicator (hSc x).measurableSet]; rfl
  have hHi : Integrable H := by
    have := hii.integral_prod_left
    simpa only [hH] using this
  have hH0 (x : ℝ) (hx : x ∉ Icc a b) : H x = 0 := by
    have : S x = ∅ := eq_empty_of_forall_notMem fun y hy => hx (hEs hy).1
    simp [H, this]
  have hEH : ∫ z in E, deriv (F z.1) z.2 = ∫ x in a..b, H x := by
    rw [← integral_indicator hEm, Measure.volume_eq_prod, integral_prod _ hii, intervalIntegral.integral_of_le hab,
      ← integral_Icc_eq_integral_Ioc, ← integral_indicator measurableSet_Icc]
    refine integral_congr_ae (.of_forall fun x => ?_)
    change ∫ y, _ = _
    rw [hH]
    by_cases hx : x ∈ Icc a b
    · rw [indicator_of_mem hx]
    · rw [indicator_of_notMem hx, hH0 x hx]
  -- the area of the complement
  set T : Set (ℝ × ℝ) := (Icc a b ×ˢ Icc c' d') \ E with hT
  have hTm : MeasurableSet T := (measurableSet_Icc.prod measurableSet_Icc).diff hEm
  have hQfin : volume ((Icc a' b' ×ˢ Icc c' d') \ E) ≠ ∞ :=
    ((measure_mono sdiff_subset).trans_lt (isCompact_Icc.prod isCompact_Icc).measure_lt_top).ne
  have hTs : T ⊆ (Icc a' b' ×ˢ Icc c' d') \ E := sdiff_subset_sdiff_left (prod_mono (Icc_subset_Icc ha hb) Subset.rfl)
  have hTfin : volume T ≠ ∞ := ((measure_mono hTs).trans_lt hQfin.lt_top).ne
  have hTi : Integrable (T.indicator (1 : ℝ × ℝ → ℝ)) := (integrable_indicator_iff hTm).2 (integrableOn_const hTfin)
  let A : ℝ → ℝ := fun x => ∫ y, T.indicator (1 : ℝ × ℝ → ℝ) (x, y)
  have hAi : Integrable A := hTi.integral_prod_left
  have hA0 (x : ℝ) : 0 ≤ A x := integral_nonneg fun y => indicator_nonneg (fun _ _ => zero_le_one) _
  have hA (x : ℝ) (hx : x ∈ Icc a b) : A x = volume.real (Icc c' d' \ S x) := by
    rw [← integral_indicator_one (measurableSet_Icc.diff (hSc x).measurableSet)]
    refine integral_congr_ae (.of_forall fun y => ?_)
    have : (x, y) ∈ T ↔ y ∈ Icc c' d' \ S x := ⟨fun h => ⟨h.1.2, h.2⟩, fun h => ⟨⟨hx, h.1⟩, h.2⟩⟩
    by_cases h : y ∈ Icc c' d' \ S x
    · simp only [indicator_of_mem h, indicator_of_mem (this.2 h), Pi.one_apply]
    · simp only [indicator_of_notMem h, indicator_of_notMem (mt this.1 h)]
  have hAT : ∫ x in a..b, A x ≤ volume.real T := by
    rw [intervalIntegral.integral_of_le hab, ← integral_indicator_one hTm, Measure.volume_eq_prod, integral_prod _ hTi]
    exact setIntegral_le_integral hAi (.of_forall hA0)
  have hWc : Continuous fun x => F x d - F x c :=
    (hF.comp (continuous_id.prodMk continuous_const)).sub (hF.comp (continuous_id.prodMk continuous_const))
  have hpt (x : ℝ) (hx : x ∈ Icc a b) : ‖F x d - F x c - H x‖ ≤ (3 * ρ + 5) * N * A x := by
    rw [hA x hx, Real.norm_eq_abs]
    have hfin : volume (Icc c' d' \ S x) ≠ ∞ := ((measure_mono sdiff_subset).trans_lt measure_Icc_lt_top).ne
    rcases (S x).eq_empty_or_nonempty with h | h
    · have e0 : H x = 0 := by simp [H, h]
      have hcd' : c' ≤ d' := by linarith
      have e1 := hlx _ hp x hx
      have e2 := hly _ hp c (left_mem_Icc.2 hcd)
      have e3 := hlx _ hq p hpI.1
      have e4 := hlx _ hq x hx
      have g1 : |x - p| ≤ b' - a' := by rw [abs_le]; constructor <;> linarith [hx.1, hx.2, hpI.1.1, hpI.1.2]
      have g2 : |c - d| ≤ d' - c' := by rw [abs_le]; constructor <;> linarith
      have g3 : |p - q| ≤ b' - a' := by rw [abs_le]; constructor <;> linarith [hqI.1.1, hqI.1.2, hpI.1.1, hpI.1.2]
      have g4 : |x - q| ≤ b' - a' := by rw [abs_le]; constructor <;> linarith [hx.1, hx.2, hqI.1.1, hqI.1.2]
      have k1 := e1.trans (mul_le_mul_of_nonneg_left (g1.trans hρ) hN)
      have k2 := e2.trans (mul_le_mul_of_nonneg_left g2 hN)
      have k3 := e3.trans (mul_le_mul_of_nonneg_left (g3.trans hρ) hN)
      have k4 := e4.trans (mul_le_mul_of_nonneg_left (g4.trans hρ) hN)
      have k5 : 0 ≤ N * (d' - c') := mul_nonneg hN (by linarith)
      rw [e0, h, sdiff_empty, Real.volume_real_Icc_of_le hcd', sub_zero]
      rw [abs_le] at k1 k2 k3 k4 ⊢
      constructor <;> linarith [k1.1, k1.2, k2.1, k2.2, k3.1, k3.2, k4.1, k4.2]
    · have h1 := one_dim (g := F x) (g' := deriv (F x)) (hSc x) h (fun y hy => (hEs hy).2) hN (fun y hy => (hdiff _ hy).hasDerivAt)
        fun y hy t ht => hly _ hy t ht
      refine h1.trans ?_
      have h2 : volume.real (Icc c d \ S x) ≤ volume.real (Icc c' d' \ S x) :=
        measureReal_mono (sdiff_subset_sdiff_left (Icc_subset_Icc hc hd)) hfin
      have h3 : 0 ≤ ρ * N * volume.real (Icc c' d' \ S x) := by positivity
      have h4 := mul_le_mul_of_nonneg_left h2 (by positivity : 0 ≤ 5 * N)
      linarith
  rw [hEH, ← intervalIntegral.integral_sub (hWc.intervalIntegrable _ _) hHi.intervalIntegrable]
  calc _ ≤ ∫ x in a..b, (3 * ρ + 5) * N * A x :=
        intervalIntegral.norm_integral_le_of_norm_le hab (.of_forall fun x hx => hpt x (Ioc_subset_Icc_self hx))
          ((hAi.const_mul _).intervalIntegrable)
    _ = (3 * ρ + 5) * N * ∫ x in a..b, A x := intervalIntegral.integral_const_mul _ _
    _ ≤ _ := mul_le_mul_of_nonneg_left (hAT.trans (measureReal_mono hTs hQfin)) (by positivity)

/-! ### Integrals over the boundary of a rectangle -/

/-- The integral of `F` over the boundary of `[a, b] × [c, d]`. -/
noncomputable def bd (F : ℂ → ℂ) (a b c d : ℝ) : ℂ :=
  (∫ x in a..b, F (x + c * Complex.I)) - (∫ x in a..b, F (x + d * Complex.I)) + Complex.I * (∫ y in c..d, F (b + y * Complex.I)) -
    Complex.I * ∫ y in c..d, F (a + y * Complex.I)

section
variable {F : ℂ → ℂ} (hF : Continuous F)
include hF

theorem cont_h (c : ℝ) : Continuous fun x : ℝ => F (x + c * Complex.I) := hF.comp (by fun_prop)

theorem cont_v (a : ℝ) : Continuous fun y : ℝ => F (a + y * Complex.I) := hF.comp (by fun_prop)

theorem bd_split_h (a m b c d : ℝ) : bd F a b c d = bd F a m c d + bd F m b c d := by
  have h (t : ℝ) := intervalIntegral.integral_add_adjacent_intervals (μ := volume) ((cont_h hF t).intervalIntegrable a m)
    ((cont_h hF t).intervalIntegrable m b)
  rw [bd, bd, bd, ← h c, ← h d]; ring

theorem bd_split_v (a b c m d : ℝ) : bd F a b c d = bd F a b c m + bd F a b m d := by
  have h (t : ℝ) := intervalIntegral.integral_add_adjacent_intervals (μ := volume) ((cont_v hF t).intervalIntegrable c m)
    ((cont_v hF t).intervalIntegrable m d)
  rw [bd, bd, bd, ← h a, ← h b]; ring

theorem bd_zero {a b c d : ℝ} (hab : a ≤ b) (hcd : c ≤ d) (h : ∀ x ∈ Ioo a b, ∀ y ∈ Ioo c d, DifferentiableAt ℂ F (x + y * Complex.I)) :
    bd F a b c d = 0 := by
  have h1 := Complex.integral_boundary_rect_eq_zero_of_continuousOn_of_differentiableOn F (a + c * Complex.I) (b + d * Complex.I)
    hF.continuousOn (by
      intro z hz
      have h2 : z.re ∈ Ioo a b := by simpa [hab] using hz.1
      have h3 : z.im ∈ Ioo c d := by simpa [hcd] using hz.2
      have := h _ h2 _ h3
      rw [Complex.re_add_im] at this
      exact this.differentiableWithinAt)
  simpa [bd] using h1

theorem re_im_integral {g : ℝ → ℂ} (hg : Continuous g) (a b : ℝ) :
    (∫ x in a..b, g x).re = ∫ x in a..b, (g x).re ∧ (∫ x in a..b, g x).im = ∫ x in a..b, (g x).im :=
  ⟨(Complex.reCLM.intervalIntegral_comp_comm (hg.intervalIntegrable a b)).symm,
    (Complex.imCLM.intervalIntegral_comp_comm (hg.intervalIntegrable a b)).symm⟩

end

/-- The estimate for one rectangle `Q`, when the difference quotients are bounded on a compact set `E ⊆ Q` outside of which the function is
holomorphic. -/
theorem bd_le {F : ℂ → ℂ} (hF : Continuous F) {E : Set (ℝ × ℝ)} (hE : IsCompact E) (hE0 : E.Nonempty) {a' b' c' d' N ρ : ℝ} (hN : 0 ≤ N)
    (hρ0 : 0 ≤ ρ) (hEs : E ⊆ Icc a' b' ×ˢ Icc c' d') (hρ : b' - a' ≤ ρ * (d' - c')) (hρ' : d' - c' ≤ ρ * (b' - a'))
    (hhol : ∀ z ∈ (Icc a' b' ×ˢ Icc c' d') \ E, DifferentiableAt ℂ F (z.1 + z.2 * Complex.I)) {P : ℝ × ℝ → ℂ}
    (hx : ∀ z ∈ E, HasDerivAt (fun x : ℝ => F (x + z.2 * Complex.I)) (P z) z.1)
    (hy : ∀ z ∈ E, HasDerivAt (fun y : ℝ => F (z.1 + y * Complex.I)) (Complex.I * P z) z.2)
    (hlx : ∀ z ∈ E, ∀ x ∈ Icc a' b', ‖F (x + z.2 * Complex.I) - F (z.1 + z.2 * Complex.I)‖ ≤ N * |x - z.1|)
    (hly : ∀ z ∈ E, ∀ y ∈ Icc c' d', ‖F (z.1 + y * Complex.I) - F (z.1 + z.2 * Complex.I)‖ ≤ N * |y - z.2|) :
    ‖bd F a' b' c' d'‖ ≤ 4 * (3 * ρ + 5) * N * volume.real ((Icc a' b' ×ˢ Icc c' d') \ E) := by
  -- the smallest rectangle that contains `E`
  obtain ⟨z₁, hz₁, hm₁⟩ := hE.exists_isMinOn hE0 continuous_fst.continuousOn
  obtain ⟨z₂, hz₂, hm₂⟩ := hE.exists_isMaxOn hE0 continuous_fst.continuousOn
  obtain ⟨z₃, hz₃, hm₃⟩ := hE.exists_isMinOn hE0 continuous_snd.continuousOn
  obtain ⟨z₄, hz₄, hm₄⟩ := hE.exists_isMaxOn hE0 continuous_snd.continuousOn
  have i₁ := hEs hz₁
  have i₂ := hEs hz₂
  have i₃ := hEs hz₃
  have i₄ := hEs hz₄
  have hab : z₁.1 ≤ z₂.1 := hm₁ hz₂
  have hcd : z₃.2 ≤ z₄.2 := hm₃ hz₄
  have hEs' : E ⊆ Icc z₁.1 z₂.1 ×ˢ Icc z₃.2 z₄.2 := fun z hz => ⟨⟨hm₁ hz, hm₂ hz⟩, ⟨hm₃ hz, hm₄ hz⟩⟩
  have hred : bd F a' b' c' d' = bd F z₁.1 z₂.1 z₃.2 z₄.2 := by
    rw [bd_split_h hF a' z₁.1 b', bd_split_h hF z₁.1 z₂.1 b', bd_split_v hF z₁.1 z₂.1 c' z₃.2 d', bd_split_v hF z₁.1 z₂.1 z₃.2 z₄.2 d',
      bd_zero hF i₁.1.1 (i₁.2.1.trans i₁.2.2) fun x hx y hy => ?_, bd_zero hF i₂.1.2 (i₁.2.1.trans i₁.2.2) fun x hx y hy => ?_,
      bd_zero hF hab i₃.2.1 fun x hx y hy => ?_, bd_zero hF hab i₄.2.2 fun x hx y hy => ?_]
    · ring
    · exact hhol (x, y) ⟨⟨⟨i₁.1.1.trans hx.1.le, hx.2.le.trans i₂.1.2⟩, ⟨i₄.2.1.trans hy.1.le, hy.2.le⟩⟩,
        fun h => (hm₄ h : y ≤ z₄.2).not_gt hy.1⟩
    · exact hhol (x, y) ⟨⟨⟨i₁.1.1.trans hx.1.le, hx.2.le.trans i₂.1.2⟩, ⟨hy.1.le, hy.2.le.trans i₃.2.2⟩⟩,
        fun h => (hm₃ h : z₃.2 ≤ y).not_gt hy.2⟩
    · exact hhol (x, y) ⟨⟨⟨i₂.1.1.trans hx.1.le, hx.2.le⟩, Ioo_subset_Icc_self hy⟩, fun h => (hm₂ h : x ≤ z₂.1).not_gt hx.1⟩
    · exact hhol (x, y) ⟨⟨⟨hx.1.le, hx.2.le.trans i₁.1.2⟩, Ioo_subset_Icc_self hy⟩, fun h => (hm₁ h : z₁.1 ≤ x).not_gt hx.2⟩
  rw [hred]
  set m := volume.real ((Icc a' b' ×ˢ Icc c' d') \ E) with hm
  have hxs : Icc z₁.1 z₂.1 ⊆ Icc a' b' := Icc_subset_Icc i₁.1.1 i₂.1.2
  have hys : Icc z₃.2 z₄.2 ⊆ Icc c' d' := Icc_subset_Icc i₃.2.1 i₄.2.2
  -- derivatives of the real and imaginary parts
  have dxr (z : ℝ × ℝ) (hz : z ∈ E) : HasDerivAt (fun x : ℝ => (F (x + z.2 * Complex.I)).re) (P z).re z.1 :=
    Complex.reCLM.hasFDerivAt.comp_hasDerivAt _ (hx z hz)
  have dxi (z : ℝ × ℝ) (hz : z ∈ E) : HasDerivAt (fun x : ℝ => (F (x + z.2 * Complex.I)).im) (P z).im z.1 :=
    Complex.imCLM.hasFDerivAt.comp_hasDerivAt _ (hx z hz)
  have dyr (z : ℝ × ℝ) (hz : z ∈ E) : HasDerivAt (fun y : ℝ => (F (z.1 + y * Complex.I)).re) (-(P z).im) z.2 := by
    have := Complex.reCLM.hasFDerivAt.comp_hasDerivAt _ (hy z hz)
    simpa using! this
  have dyi (z : ℝ × ℝ) (hz : z ∈ E) : HasDerivAt (fun y : ℝ => (F (z.1 + y * Complex.I)).im) (P z).re z.2 := by
    have := Complex.imCLM.hasFDerivAt.comp_hasDerivAt _ (hy z hz)
    simpa using! this
  -- Menchoff's lemma for these functions
  let E' : Set (ℝ × ℝ) := Prod.swap ⁻¹' E
  have hE' : IsCompact E' := by
    have : E' = Prod.swap '' E := by rw [image_swap_eq_preimage_swap]
    rw [this]; exact hE.image continuous_swap
  have hmp : MeasurePreserving (Prod.swap : ℝ × ℝ → ℝ × ℝ) volume volume := Measure.measurePreserving_swap
  have hme : MeasurableEmbedding (Prod.swap : ℝ × ℝ → ℝ × ℝ) := MeasurableEquiv.prodComm.measurableEmbedding
  have hm' : volume.real ((Icc c' d' ×ˢ Icc a' b') \ E') = m := by
    have h1 : (Icc c' d' ×ˢ Icc a' b') \ E' = Prod.swap ⁻¹' ((Icc a' b' ×ˢ Icc c' d') \ E) := by
      ext z; exact ⟨fun h => ⟨⟨h.1.2, h.1.1⟩, h.2⟩, fun h => ⟨⟨h.1.2, h.1.1⟩, h.2⟩⟩
    rw [h1, hm, measureReal_def, measureReal_def, hmp.measure_preimage_emb hme]
  have hswap (g : ℝ × ℝ → ℝ) : ∫ z in E', g z.swap = ∫ z in E, g z := hmp.setIntegral_preimage_emb hme g E
  have cF : Continuous fun z : ℝ × ℝ => F (z.1 + z.2 * Complex.I) := hF.comp (by fun_prop)
  have cF' : Continuous fun z : ℝ × ℝ => F (z.2 + z.1 * Complex.I) := hF.comp (by fun_prop)
  have M1 := menchoff (F := fun x y => (F (x + y * Complex.I)).re) (Complex.continuous_re.comp cF) hE hN hρ0 hEs' (p := z₄.1) (q := z₃.1)
    hz₄ hz₃ i₁.1.1 i₂.1.2 i₃.2.1 i₄.2.2 hρ (fun z hz => (dyr z hz).differentiableAt)
    (fun z hz x hx => (by simpa using (Complex.abs_re_le_norm _).trans (hlx z hz x (hxs hx))))
    (fun z hz y hy => (by simpa using (Complex.abs_re_le_norm _).trans (hly z hz y (hys hy))))
  have M2 := menchoff (F := fun x y => (F (x + y * Complex.I)).im) (Complex.continuous_im.comp cF) hE hN hρ0 hEs' (p := z₄.1) (q := z₃.1)
    hz₄ hz₃ i₁.1.1 i₂.1.2 i₃.2.1 i₄.2.2 hρ (fun z hz => (dyi z hz).differentiableAt)
    (fun z hz x hx => (by simpa using (Complex.abs_im_le_norm _).trans (hlx z hz x (hxs hx))))
    (fun z hz y hy => (by simpa using (Complex.abs_im_le_norm _).trans (hly z hz y (hys hy))))
  have M3 := menchoff (F := fun y x => (F (x + y * Complex.I)).re) (Complex.continuous_re.comp cF') hE' hN hρ0
    (fun z hz => ⟨(hEs' hz).2, (hEs' hz).1⟩) (p := z₂.2) (q := z₁.2)
    hz₂ hz₁ i₃.2.1 i₄.2.2 i₁.1.1 i₂.1.2 hρ' (fun z hz => (dxr z.swap hz).differentiableAt)
    (fun z hz y hy => (by simpa using (Complex.abs_re_le_norm _).trans (hly z.swap hz y (hys hy))))
    (fun z hz x hx => (by simpa using (Complex.abs_re_le_norm _).trans (hlx z.swap hz x (hxs hx))))
  have M4 := menchoff (F := fun y x => (F (x + y * Complex.I)).im) (Complex.continuous_im.comp cF') hE' hN hρ0
    (fun z hz => ⟨(hEs' hz).2, (hEs' hz).1⟩) (p := z₂.2) (q := z₁.2)
    hz₂ hz₁ i₃.2.1 i₄.2.2 i₁.1.1 i₂.1.2 hρ' (fun z hz => (dxi z.swap hz).differentiableAt)
    (fun z hz y hy => (by simpa using (Complex.abs_im_le_norm _).trans (hly z.swap hz y (hys hy))))
    (fun z hz x hx => (by simpa using (Complex.abs_im_le_norm _).trans (hlx z.swap hz x (hxs hx))))
  have J1 : ∫ z in E, deriv (fun y : ℝ => (F (z.1 + y * Complex.I)).re) z.2 = -∫ z in E, (P z).im := by
    rw [← integral_neg]; exact setIntegral_congr_fun hE.measurableSet fun z hz => (dyr z hz).deriv
  have J2 : ∫ z in E, deriv (fun y : ℝ => (F (z.1 + y * Complex.I)).im) z.2 = ∫ z in E, (P z).re :=
    setIntegral_congr_fun hE.measurableSet fun z hz => (dyi z hz).deriv
  have J3 : ∫ z in E', deriv (fun x : ℝ => (F (x + z.1 * Complex.I)).re) z.2 = ∫ z in E, (P z).re := by
    rw [← hswap]; exact setIntegral_congr_fun hE'.measurableSet fun z hz => (dxr z.swap hz).deriv
  have J4 : ∫ z in E', deriv (fun x : ℝ => (F (x + z.1 * Complex.I)).im) z.2 = ∫ z in E, (P z).im := by
    rw [← hswap]; exact setIntegral_congr_fun hE'.measurableSet fun z hz => (dxi z.swap hz).deriv
  rw [J1, ← hm] at M1
  rw [J2, ← hm] at M2
  rw [J3, hm'] at M3
  rw [J4, hm'] at M4
  have ih (g : ℝ → ℝ → ℂ) (hg : ∀ t, Continuous (g t)) (s t a b : ℝ) :
      ((∫ x in a..b, g s x) - ∫ x in a..b, g t x).re = ∫ x in a..b, ((g s x).re - (g t x).re) ∧
      ((∫ x in a..b, g s x) - ∫ x in a..b, g t x).im = ∫ x in a..b, ((g s x).im - (g t x).im) := by
    have c1 (t : ℝ) := (Complex.continuous_re.comp (hg t)).intervalIntegrable (μ := volume) a b
    have c2 (t : ℝ) := (Complex.continuous_im.comp (hg t)).intervalIntegrable (μ := volume) a b
    constructor
    · rw [Complex.sub_re, (re_im_integral hF (hg s) a b).1, (re_im_integral hF (hg t) a b).1, ← intervalIntegral.integral_sub]
      · exact c1 s
      · exact c1 t
    · rw [Complex.sub_im, (re_im_integral hF (hg s) a b).2, (re_im_integral hF (hg t) a b).2, ← intervalIntegral.integral_sub]
      · exact c2 s
      · exact c2 t
  have h1 := ih (fun c x => F (x + c * Complex.I)) (fun c => cont_h hF c) z₄.2 z₃.2 z₁.1 z₂.1
  have h2 := ih (fun c x => F (c + x * Complex.I)) (fun c => cont_v hF c) z₂.1 z₁.1 z₃.2 z₄.2
  rw [← h1.1] at M1
  rw [← h1.2] at M2
  rw [← h2.1] at M3
  rw [← h2.2] at M4
  have hbd : bd F z₁.1 z₂.1 z₃.2 z₄.2 = -((∫ x in z₁.1..z₂.1, F (x + z₄.2 * Complex.I)) - ∫ x in z₁.1..z₂.1, F (x + z₃.2 * Complex.I)) +
      Complex.I * ((∫ y in z₃.2..z₄.2, F (z₂.1 + y * Complex.I)) - ∫ y in z₃.2..z₄.2, F (z₁.1 + y * Complex.I)) := by rw [bd]; ring
  rw [hbd]
  generalize ((∫ x in z₁.1..z₂.1, F (x + z₄.2 * Complex.I)) - ∫ x in z₁.1..z₂.1, F (x + z₃.2 * Complex.I)) = A at *
  generalize ((∫ y in z₃.2..z₄.2, F (z₂.1 + y * Complex.I)) - ∫ y in z₃.2..z₄.2, F (z₁.1 + y * Complex.I)) = B at *
  refine (Complex.norm_le_abs_re_add_abs_im _).trans ?_
  have r1 : (-A + Complex.I * B).re = -A.re - B.im := by simp; ring
  have r2 : (-A + Complex.I * B).im = -A.im + B.re := by simp
  rw [r1, r2]
  rw [abs_le] at M1 M2 M3 M4
  have q1 : |-A.re - B.im| ≤ 2 * ((3 * ρ + 5) * N * m) := by rw [abs_le]; constructor <;> linarith [M1.1, M1.2, M4.1, M4.2]
  have q2 : |-A.im + B.re| ≤ 2 * ((3 * ρ + 5) * N * m) := by rw [abs_le]; constructor <;> linarith [M2.1, M2.2, M3.1, M3.2]
  linarith

/-! ### Subdivision -/

/-- A bound by the area of a set that holds for small rectangles holds for all. -/
theorem halving {F : ℂ → ℂ} (hF : Continuous F) {X : Set (ℝ × ℝ)} (hX : volume X ≠ ∞) {a₀ b₀ c₀ d₀ δ C ρ : ℝ}
    (h : ∀ a b c d, a ≤ b → c ≤ d → Icc a b ⊆ Icc a₀ b₀ → Icc c d ⊆ Icc c₀ d₀ → b - a ≤ δ → d - c ≤ δ → b - a ≤ ρ * (d - c) →
      d - c ≤ ρ * (b - a) → ‖bd F a b c d‖ ≤ C * volume.real (X ∩ Ioc a b ×ˢ Ioc c d)) (n : ℕ) :
    ∀ a b c d, a ≤ b → c ≤ d → Icc a b ⊆ Icc a₀ b₀ → Icc c d ⊆ Icc c₀ d₀ → b - a ≤ 2 ^ n * δ → d - c ≤ 2 ^ n * δ → b - a ≤ ρ * (d - c) →
      d - c ≤ ρ * (b - a) → ‖bd F a b c d‖ ≤ C * volume.real (X ∩ Ioc a b ×ˢ Ioc c d) := by
  induction n with
  | zero => simpa using h
  | succ n ih =>
    intro a b c d hab hcd h1 h2 h3 h4 h5 h6
    have hfin (Y : Set (ℝ × ℝ)) : volume (X ∩ Y) ≠ ∞ := ((measure_mono inter_subset_left).trans_lt hX.lt_top).ne
    obtain ⟨m, hm⟩ : ∃ m, m = (a + b) / 2 := ⟨_, rfl⟩
    obtain ⟨l, hl⟩ := (⟨_, rfl⟩ : ∃ l, l = (c + d) / 2)
    have am : a ≤ m := by linarith
    have mb : m ≤ b := by linarith
    have cl : c ≤ l := by linarith
    have ld : l ≤ d := by linarith
    have e1 : X ∩ Ioc a b ×ˢ Ioc c d = (X ∩ Ioc a m ×ˢ Ioc c d) ∪ (X ∩ Ioc m b ×ˢ Ioc c d) := by
      rw [← inter_union_distrib_left, ← union_prod, Ioc_union_Ioc_eq_Ioc am mb]
    have e2 (s : Set ℝ) : X ∩ s ×ˢ Ioc c d = (X ∩ s ×ˢ Ioc c l) ∪ (X ∩ s ×ˢ Ioc l d) := by
      rw [← inter_union_distrib_left, ← prod_union, Ioc_union_Ioc_eq_Ioc cl ld]
    have v2 (s : Set ℝ) (hs : MeasurableSet s) : volume.real (X ∩ s ×ˢ Ioc c d) =
        volume.real (X ∩ s ×ˢ Ioc c l) + volume.real (X ∩ s ×ˢ Ioc l d) := by
      rw [inter_comm X, inter_comm X, inter_comm X, ← measureReal_restrict_apply (hs.prod measurableSet_Ioc),
        ← measureReal_restrict_apply (hs.prod measurableSet_Ioc), ← measureReal_restrict_apply (hs.prod measurableSet_Ioc),
        ← Ioc_union_Ioc_eq_Ioc cl ld, prod_union]
      haveI : IsFiniteMeasure (volume.restrict X) := ⟨by rw [Measure.restrict_apply_univ]; exact hX.lt_top⟩
      refine measureReal_union ?_ (hs.prod measurableSet_Ioc)
      exact disjoint_left.2 fun z hz hz' => hz.2.2.not_gt hz'.2.1
    have v1 : volume.real (X ∩ Ioc a b ×ˢ Ioc c d) = volume.real (X ∩ Ioc a m ×ˢ Ioc c d) + volume.real (X ∩ Ioc m b ×ˢ Ioc c d) := by
      rw [inter_comm X, inter_comm X, inter_comm X, ← measureReal_restrict_apply (measurableSet_Ioc.prod measurableSet_Ioc),
        ← measureReal_restrict_apply (measurableSet_Ioc.prod measurableSet_Ioc),
        ← measureReal_restrict_apply (measurableSet_Ioc.prod measurableSet_Ioc), ← Ioc_union_Ioc_eq_Ioc am mb, union_prod]
      haveI : IsFiniteMeasure (volume.restrict X) := ⟨by rw [Measure.restrict_apply_univ]; exact hX.lt_top⟩
      refine measureReal_union ?_ (measurableSet_Ioc.prod measurableSet_Ioc)
      exact disjoint_left.2 fun z hz hz' => hz.1.2.not_gt hz'.1.1
    rw [v1, v2 _ measurableSet_Ioc, v2 _ measurableSet_Ioc, bd_split_h hF a m b, bd_split_v hF a m c l d, bd_split_v hF m b c l d]
    rw [pow_succ] at h3 h4
    have i1 : Icc a m ⊆ Icc a₀ b₀ := (Icc_subset_Icc_right mb).trans h1
    have i2 : Icc m b ⊆ Icc a₀ b₀ := (Icc_subset_Icc_left am).trans h1
    have i3 : Icc c l ⊆ Icc c₀ d₀ := (Icc_subset_Icc_right ld).trans h2
    have i4 : Icc l d ⊆ Icc c₀ d₀ := (Icc_subset_Icc_left cl).trans h2
    have k1 := ih a m c l am cl i1 i3 (by linarith) (by linarith) (by rw [hm, hl]; linarith) (by rw [hm, hl]; linarith)
    have k2 := ih a m l d am ld i1 i4 (by linarith) (by linarith) (by rw [hm, hl]; linarith) (by rw [hm, hl]; linarith)
    have k3 := ih m b c l mb cl i2 i3 (by linarith) (by linarith) (by rw [hm, hl]; linarith) (by rw [hm, hl]; linarith)
    have k4 := ih m b l d mb ld i2 i4 (by linarith) (by linarith) (by rw [hm, hl]; linarith) (by rw [hm, hl]; linarith)
    have t1 := norm_add_le (bd F a m c l + bd F a m l d) (bd F m b c l + bd F m b l d)
    have t2 := norm_add_le (bd F a m c l) (bd F a m l d)
    have t3 := norm_add_le (bd F m b c l) (bd F m b l d)
    linarith

/-- The integral over the boundary of a rectangle vanishes, if the difference quotients are bounded on a compact set outside of which the
function is holomorphic. -/
theorem bd_eq_zero {F : ℂ → ℂ} (hF : Continuous F) {E : Set (ℝ × ℝ)} (hE : IsCompact E) {a₀ b₀ c₀ d₀ N : ℝ} (hN : 0 ≤ N)
    (hab : a₀ < b₀) (hcd : c₀ < d₀) (hhol : ∀ z ∈ (Icc a₀ b₀ ×ˢ Icc c₀ d₀) \ E, DifferentiableAt ℂ F (z.1 + z.2 * Complex.I)) {P : ℝ × ℝ → ℂ}
    (hx : ∀ z ∈ E, HasDerivAt (fun x : ℝ => F (x + z.2 * Complex.I)) (P z) z.1)
    (hy : ∀ z ∈ E, HasDerivAt (fun y : ℝ => F (z.1 + y * Complex.I)) (Complex.I * P z) z.2)
    (hlx : ∀ z ∈ E, ∀ x ∈ Icc a₀ b₀, ‖F (x + z.2 * Complex.I) - F (z.1 + z.2 * Complex.I)‖ ≤ N * |x - z.1|)
    (hly : ∀ z ∈ E, ∀ y ∈ Icc c₀ d₀, ‖F (z.1 + y * Complex.I) - F (z.1 + z.2 * Complex.I)‖ ≤ N * |y - z.2|) :
    bd F a₀ b₀ c₀ d₀ = 0 := by
  have pab : 0 < b₀ - a₀ := by linarith
  have pcd : 0 < d₀ - c₀ := by linarith
  set ρ := (b₀ - a₀) / (d₀ - c₀) + (d₀ - c₀) / (b₀ - a₀) with hρ
  have hρ0 : 0 ≤ ρ := by positivity
  have r1 : b₀ - a₀ ≤ ρ * (d₀ - c₀) := by
    have : (b₀ - a₀) / (d₀ - c₀) * (d₀ - c₀) = b₀ - a₀ := div_mul_cancel₀ _ pcd.ne'
    have h2 : 0 ≤ (d₀ - c₀) / (b₀ - a₀) * (d₀ - c₀) := by positivity
    rw [hρ, add_mul]; linarith
  have r2 : d₀ - c₀ ≤ ρ * (b₀ - a₀) := by
    have : (d₀ - c₀) / (b₀ - a₀) * (b₀ - a₀) = d₀ - c₀ := div_mul_cancel₀ _ pab.ne'
    have h2 : 0 ≤ (b₀ - a₀) / (d₀ - c₀) * (b₀ - a₀) := by positivity
    rw [hρ, add_mul]; linarith
  set C := 4 * (3 * ρ + 5) * N with hC
  have hC0 : 0 ≤ C := by positivity
  have hfin (δ : ℝ) : volume (cthickening δ E) ≠ ∞ := hE.isBounded.cthickening.measure_lt_top.ne
  have key (δ : ℝ) (hδ : 0 < δ) : ‖bd F a₀ b₀ c₀ d₀‖ ≤ C * volume.real (cthickening δ E \ E) := by
    set X := cthickening δ E \ E with hXdef
    have hX : volume X ≠ ∞ := ((measure_mono sdiff_subset).trans_lt (hfin δ).lt_top).ne
    have small : ∀ a b c d, a ≤ b → c ≤ d → Icc a b ⊆ Icc a₀ b₀ → Icc c d ⊆ Icc c₀ d₀ → b - a ≤ δ → d - c ≤ δ → b - a ≤ ρ * (d - c) →
        d - c ≤ ρ * (b - a) → ‖bd F a b c d‖ ≤ C * volume.real (X ∩ Ioc a b ×ˢ Ioc c d) := by
      intro a b c d hab' hcd' h1 h2 h3 h4 h5 h6
      have hQc : IsCompact (Icc a b ×ˢ Icc c d) := isCompact_Icc.prod isCompact_Icc
      have hdiff : (Icc a b ×ˢ Icc c d) \ (E ∩ Icc a b ×ˢ Icc c d) = (Icc a b ×ˢ Icc c d) \ E := by
        ext z; exact ⟨fun h => ⟨h.1, fun h' => h.2 ⟨h', h.1⟩⟩, fun h => ⟨h.1, fun h' => h.2 h'.1⟩⟩
      rcases (E ∩ Icc a b ×ˢ Icc c d).eq_empty_or_nonempty with h | h
      · rw [bd_zero hF hab' hcd' fun x hx y hy => ?_, norm_zero]
        · positivity
        · refine hhol (x, y) ⟨⟨h1 (Ioo_subset_Icc_self hx), h2 (Ioo_subset_Icc_self hy)⟩, fun hz => ?_⟩
          exact (h ▸ (⟨hz, Ioo_subset_Icc_self hx, Ioo_subset_Icc_self hy⟩ : (x, y) ∈ E ∩ Icc a b ×ˢ Icc c d) : (x, y) ∈ (∅ : Set (ℝ × ℝ)))
      · have := bd_le hF (hE.inter_right hQc.isClosed) h hN hρ0 inter_subset_right h5 h6 (fun z hz => by
          rw [hdiff] at hz; exact hhol z ⟨⟨h1 hz.1.1, h2 hz.1.2⟩, hz.2⟩) (fun z hz => hx z hz.1) (fun z hz => hy z hz.1)
          (fun z hz x hx => hlx z hz.1 x (h1 hx)) (fun z hz y hy => hly z hz.1 y (h2 hy))
        refine this.trans (mul_le_mul_of_nonneg_left ?_ hC0)
        rw [hdiff]
        obtain ⟨e, heE, heQ⟩ := h
        have s1 : (Icc a b ×ˢ Icc c d) \ E ⊆ X ∩ Icc a b ×ˢ Icc c d := by
          refine fun z hz => ⟨⟨mem_cthickening_of_dist_le z e δ E heE ?_, hz.2⟩, hz.1⟩
          rw [Prod.dist_eq, Real.dist_eq, Real.dist_eq]
          refine max_le ((abs_le.2 ⟨?_, ?_⟩).trans h3) ((abs_le.2 ⟨?_, ?_⟩).trans h4) <;>
            linarith [hz.1.1.1, hz.1.1.2, hz.1.2.1, hz.1.2.2, heQ.1.1, heQ.1.2, heQ.2.1, heQ.2.2]
        have s2 : (Ioc a b ×ˢ Ioc c d : Set (ℝ × ℝ)) =ᵐ[volume] Icc a b ×ˢ Icc c d := by
          rw [Measure.volume_eq_prod]
          exact Measure.set_prod_ae_eq Ioc_ae_eq_Icc Ioc_ae_eq_Icc
        have s3 : volume.real (X ∩ Ioc a b ×ˢ Ioc c d) = volume.real (X ∩ Icc a b ×ˢ Icc c d) :=
          measureReal_congr (ae_eq_set_inter (by rfl) s2)
        rw [s3]
        exact measureReal_mono s1 ((measure_mono inter_subset_left).trans_lt hX.lt_top).ne
    obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (((b₀ - a₀) + (d₀ - c₀)) / δ) (one_lt_two : (1 : ℝ) < 2)
    rw [div_lt_iff₀ hδ] at hn
    refine (halving hF hX small n a₀ b₀ c₀ d₀ hab.le hcd.le Subset.rfl Subset.rfl (by linarith) (by linarith) r1 r2).trans ?_
    exact mul_le_mul_of_nonneg_left (measureReal_mono inter_subset_left hX) hC0
  have hlim : Tendsto (fun n : ℕ => volume.real (cthickening (1 / ((n : ℝ) + 1)) E)) atTop (𝓝 (volume.real E)) := by
    have h1 := (tendsto_measure_cthickening_of_isCompact (μ := volume) hE).comp (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ))
    exact (ENNReal.tendsto_toReal hE.measure_lt_top.ne).comp h1
  have hlim2 : Tendsto (fun n : ℕ => C * volume.real (cthickening (1 / ((n : ℝ) + 1)) E \ E)) atTop (𝓝 0) := by
    have h1 := (hlim.sub_const (volume.real E)).const_mul C
    rw [sub_self, mul_zero] at h1
    refine h1.congr fun n => ?_
    rw [measureReal_sdiff (self_subset_cthickening E) hE.measurableSet (hfin _)]
  rw [← norm_eq_zero]
  exact le_antisymm (ge_of_tendsto hlim2 (.of_forall fun n => key _ (by positivity))) (norm_nonneg _)

/-! ### The theorem -/

theorem bd_symm_h (F : ℂ → ℂ) (a b c d : ℝ) : bd F b a c d = -bd F a b c d := by
  rw [bd, bd, intervalIntegral.integral_symm a b, intervalIntegral.integral_symm a b]; ring

theorem bd_symm_v (F : ℂ → ℂ) (a b c d : ℝ) : bd F a b d c = -bd F a b c d := by
  rw [bd, bd, intervalIntegral.integral_symm c d, intervalIntegral.integral_symm c d]; ring

/-- The theorem for functions that are continuous on the whole plane. -/
theorem holo_of_cont {F : ℂ → ℂ} (hF : Continuous F) {U : Set ℂ} (hU : IsOpen U) {P : ℂ → ℂ}
    (hx : ∀ z ∈ U, HasDerivAt (fun x : ℝ => F (x + z.im * Complex.I)) (P z) z.re)
    (hy : ∀ z ∈ U, HasDerivAt (fun y : ℝ => F (z.re + y * Complex.I)) (Complex.I * P z) z.im) : ∀ z ∈ U, DifferentiableAt ℂ F z := by
  let H : Set ℂ := {z | ∀ᶠ w in 𝓝 z, DifferentiableAt ℂ F w}
  have hH : IsOpen H := isOpen_setOf_eventually_nhds
  by_contra hcon
  push Not at hcon
  obtain ⟨z₀, hz₀U, hz₀⟩ := hcon
  let X : Set ℂ := U ∩ Hᶜ
  have hz₀X : z₀ ∈ X := ⟨hz₀U, fun h => hz₀ h.self_of_nhds⟩
  haveI : Nonempty X := ⟨⟨z₀, hz₀X⟩⟩
  haveI : LocallyCompactSpace X := (hU.isLocallyClosed.inter hH.isClosed_compl.isLocallyClosed).locallyCompactSpace
  let A : ℕ → Set X := fun n => {z | ∀ h : ℝ, |h| ≤ 1 / ((n : ℝ) + 1) →
    ‖F (z + h) - F z‖ ≤ n * |h| ∧ ‖F (z + h * Complex.I) - F z‖ ≤ n * |h|}
  have hAc (n : ℕ) : IsClosed (A n) := by
    have : A n = ⋂ h : ℝ, ⋂ _ : |h| ≤ 1 / ((n : ℝ) + 1), {z : X | ‖F (z + h) - F z‖ ≤ n * |h|} ∩
        {z : X | ‖F (z + h * Complex.I) - F z‖ ≤ n * |h|} := by
      ext z; simp [A]
    rw [this]
    refine isClosed_iInter fun h => isClosed_iInter fun _ => (isClosed_le ?_ continuous_const).inter (isClosed_le ?_ continuous_const)
    · exact ((hF.comp (by fun_prop)).sub (hF.comp continuous_subtype_val)).norm
    · exact ((hF.comp (by fun_prop)).sub (hF.comp continuous_subtype_val)).norm
  have bound {g : ℝ → ℂ} {g' : ℂ} {t : ℝ} (hg : HasDerivAt g g' t) : ∃ δ > 0, ∀ h : ℝ, |h| < δ → ‖g (t + h) - g t‖ ≤ (‖g'‖ + 1) * |h| := by
    have h1 := hg.isBigO_sub
    have h2 : ∀ᶠ y in 𝓝 t, ‖g y - g t‖ ≤ (‖g'‖ + 1) * ‖y - t‖ := by
      have h3 := (hasDerivAt_iff_isLittleO.1 hg).def one_pos
      filter_upwards [h3] with y hy
      have h4 := norm_add_le (g y - g t - (y - t) • g') ((y - t) • g')
      rw [sub_add_cancel, norm_smul] at h4
      rw [one_mul] at hy
      linarith
    obtain ⟨δ, hδ, h3⟩ := Metric.eventually_nhds_iff.1 h2
    refine ⟨δ, hδ, fun h hh => ?_⟩
    have := h3 (y := t + h) (by rw [Real.dist_eq, add_sub_cancel_left]; exact hh)
    rwa [add_sub_cancel_left] at this
  have hAu : ⋃ n, A n = univ := by
    refine eq_univ_of_forall fun z => mem_iUnion.2 ?_
    obtain ⟨δ₁, hδ₁, h1⟩ := bound (hx z z.2.1)
    obtain ⟨δ₂, hδ₂, h2⟩ := bound (hy z z.2.1)
    obtain ⟨n, hn⟩ := exists_nat_gt (1 / δ₁ + 1 / δ₂ + (‖P z‖ + 1) + (‖Complex.I * P z‖ + 1))
    have p1 : 0 < 1 / δ₁ := by positivity
    have p2 : 0 < 1 / δ₂ := by positivity
    have p3 := norm_nonneg (P z)
    have p4 := norm_nonneg (Complex.I * P z)
    refine ⟨n, fun h hh => ?_⟩
    have q1 : 1 / ((n : ℝ) + 1) < δ₁ := by rw [one_div_lt (by positivity) hδ₁]; linarith
    have q2 : 1 / ((n : ℝ) + 1) < δ₂ := by rw [one_div_lt (by positivity) hδ₂]; linarith
    have r1 := h1 h (hh.trans_lt q1)
    have r2 := h2 h (hh.trans_lt q2)
    have e0 : ((z : ℂ).re : ℂ) + (z : ℂ).im * Complex.I = z := Complex.re_add_im _
    have e1 : (((z : ℂ).re + h : ℝ) : ℂ) + (z : ℂ).im * Complex.I = z + h := by
      conv_rhs => rw [← e0]
      push_cast; ring
    have e2 : ((z : ℂ).re : ℂ) + (((z : ℂ).im + h : ℝ) : ℂ) * Complex.I = z + h * Complex.I := by
      conv_rhs => rw [← e0]
      push_cast; ring
    rw [e1, e0] at r1
    rw [e2, e0] at r2
    exact ⟨r1.trans (mul_le_mul_of_nonneg_right (by linarith) (abs_nonneg _)),
      r2.trans (mul_le_mul_of_nonneg_right (by linarith) (abs_nonneg _))⟩
  obtain ⟨n, z₁, hz₁⟩ := nonempty_interior_of_iUnion_of_closed hAc hAu
  obtain ⟨r, hr, hrA⟩ := Metric.mem_nhds_iff.1 (mem_interior_iff_mem_nhds.1 hz₁)
  obtain ⟨r', hr', hrU⟩ := Metric.isOpen_iff.1 hU z₁ z₁.2.1
  have hAz (z : ℂ) (hz : z ∈ X) (hd : dist z z₁ < r) (h : ℝ) (hh : |h| ≤ 1 / ((n : ℝ) + 1)) :
      ‖F (z + h) - F z‖ ≤ n * |h| ∧ ‖F (z + h * Complex.I) - F z‖ ≤ n * |h| := hrA (show (⟨z, hz⟩ : X) ∈ ball z₁ r from hd) h hh
  have hn1 : 0 < 1 / ((n : ℝ) + 1) := by positivity
  obtain ⟨s, hs, hs1, hs2, hs3⟩ : ∃ s > 0, 2 * s < r ∧ 2 * s < r' ∧ 2 * s ≤ 1 / ((n : ℝ) + 1) := by
    refine ⟨min r (min r' (1 / ((n : ℝ) + 1))) / 3, by positivity, ?_, ?_, ?_⟩
    all_goals
      have m0 : 0 < min r (min r' (1 / ((n : ℝ) + 1))) := by positivity
      have m1 := min_le_left r (min r' (1 / ((n : ℝ) + 1)))
      have m2 := (min_le_right r (min r' (1 / ((n : ℝ) + 1)))).trans (min_le_left _ _)
      have m3 := (min_le_right r (min r' (1 / ((n : ℝ) + 1)))).trans (min_le_right _ _)
      linarith
  set x₁ := (z₁ : ℂ).re
  set y₁ := (z₁ : ℂ).im
  have hdist (x y : ℝ) (h1 : x ∈ Icc (x₁ - s) (x₁ + s)) (h2 : y ∈ Icc (y₁ - s) (y₁ + s)) : dist (x + y * Complex.I : ℂ) z₁ ≤ 2 * s := by
    rw [dist_eq_norm]
    refine (Complex.norm_le_abs_re_add_abs_im _).trans ?_
    have e1 : (x + y * Complex.I - z₁ : ℂ).re = x - x₁ := by simp [x₁]
    have e2 : (x + y * Complex.I - z₁ : ℂ).im = y - y₁ := by simp [y₁]
    rw [e1, e2]
    have a1 : |x - x₁| ≤ s := abs_le.2 ⟨by linarith [h1.1], by linarith [h1.2]⟩
    have a2 : |y - y₁| ≤ s := abs_le.2 ⟨by linarith [h2.1], by linarith [h2.2]⟩
    linarith
  have hord (a b c d : ℝ) (hab : a ≤ b) (hcd : c ≤ d) (h1 : Icc a b ⊆ Icc (x₁ - s) (x₁ + s)) (h2 : Icc c d ⊆ Icc (y₁ - s) (y₁ + s)) :
      bd F a b c d = 0 := by
    rcases hab.eq_or_lt with rfl | hab
    · simp [bd]
    rcases hcd.eq_or_lt with rfl | hcd
    · simp [bd]
    let E : Set (ℝ × ℝ) := (Icc a b ×ˢ Icc c d) ∩ {p | (p.1 + p.2 * Complex.I : ℂ) ∈ Hᶜ}
    have hE : IsCompact E := (isCompact_Icc.prod isCompact_Icc).inter_right (hH.isClosed_compl.preimage (by fun_prop))
    have hU' (p : ℝ × ℝ) (hp : p ∈ Icc a b ×ˢ Icc c d) : (p.1 + p.2 * Complex.I : ℂ) ∈ U :=
      hrU ((hdist _ _ (h1 hp.1) (h2 hp.2)).trans_lt hs2)
    have hre (p : ℝ × ℝ) : (p.1 + p.2 * Complex.I : ℂ).re = p.1 := by simp
    have him (p : ℝ × ℝ) : (p.1 + p.2 * Complex.I : ℂ).im = p.2 := by simp
    have habs {t u l m e : ℝ} (ht : t ∈ Icc l m) (hu : u ∈ Icc l m) (hlm : Icc l m ⊆ Icc (e - s) (e + s)) : |t - u| ≤ 1 / ((n : ℝ) + 1) := by
      have k1 := hlm ht
      have k2 := hlm hu
      refine (abs_le.2 ⟨?_, ?_⟩).trans hs3 <;> linarith [k1.1, k1.2, k2.1, k2.2]
    refine bd_eq_zero hF hE (N := n) (Nat.cast_nonneg n) hab hcd (fun z hz => ?_) (P := fun p => P (p.1 + p.2 * Complex.I)) (fun z hz => ?_)
      (fun z hz => ?_) (fun z hz x hx => ?_) fun z hz y hy => ?_
    · by_contra hnd
      refine hz.2 ⟨hz.1, fun h => hnd ?_⟩
      exact Eventually.self_of_nhds h
    · have := hx _ (hU' z hz.1)
      rwa [hre, him] at this
    · have := hy _ (hU' z hz.1)
      rwa [hre, him] at this
    · have h3 := (hAz _ ⟨hU' z hz.1, hz.2⟩ ((hdist _ _ (h1 hz.1.1) (h2 hz.1.2)).trans_lt hs1) (x - z.1) (habs hx hz.1.1 h1)).1
      have e : (z.1 + z.2 * Complex.I + ((x - z.1 : ℝ) : ℂ) : ℂ) = x + z.2 * Complex.I := by push_cast; ring
      rwa [e] at h3
    · have h3 := (hAz _ ⟨hU' z hz.1, hz.2⟩ ((hdist _ _ (h1 hz.1.1) (h2 hz.1.2)).trans_lt hs1) (y - z.2) (habs hy hz.1.2 h2)).2
      have e : (z.1 + z.2 * Complex.I + ((y - z.2 : ℝ) : ℂ) * Complex.I : ℂ) = z.1 + y * Complex.I := by push_cast; ring
      rwa [e] at h3
  have hall (a b c d : ℝ) (ha : a ∈ Icc (x₁ - s) (x₁ + s)) (hb : b ∈ Icc (x₁ - s) (x₁ + s)) (hc : c ∈ Icc (y₁ - s) (y₁ + s))
      (hd : d ∈ Icc (y₁ - s) (y₁ + s)) : bd F a b c d = 0 := by
    rcases le_total a b with h1 | h1 <;> rcases le_total c d with h2 | h2
    · exact hord _ _ _ _ h1 h2 (Icc_subset_Icc ha.1 hb.2) (Icc_subset_Icc hc.1 hd.2)
    · rw [bd_symm_v, hord _ _ _ _ h1 h2 (Icc_subset_Icc ha.1 hb.2) (Icc_subset_Icc hd.1 hc.2), neg_zero]
    · rw [bd_symm_h, hord _ _ _ _ h1 h2 (Icc_subset_Icc hb.1 ha.2) (Icc_subset_Icc hc.1 hd.2), neg_zero]
    · rw [bd_symm_h, bd_symm_v, hord _ _ _ _ h1 h2 (Icc_subset_Icc hb.1 ha.2) (Icc_subset_Icc hd.1 hc.2), neg_zero, neg_zero]
  have hcons : Complex.IsConservativeOn F (ball (z₁ : ℂ) s) := by
    intro z w hzw
    rw [← add_eq_zero_iff_eq_neg, Complex.wedgeIntegral_add_wedgeIntegral_eq]
    have hmem {v : ℂ} (hv : v ∈ ball (z₁ : ℂ) s) : v.re ∈ Icc (x₁ - s) (x₁ + s) ∧ v.im ∈ Icc (y₁ - s) (y₁ + s) := by
      rw [mem_ball, dist_eq_norm] at hv
      have h1 := abs_le.1 ((Complex.abs_re_le_norm (v - z₁)).trans hv.le)
      have h2 := abs_le.1 ((Complex.abs_im_le_norm (v - z₁)).trans hv.le)
      rw [Complex.sub_re] at h1
      rw [Complex.sub_im] at h2
      exact ⟨⟨by linarith [h1.1], by linarith [h1.2]⟩, ⟨by linarith [h2.1], by linarith [h2.2]⟩⟩
    have hz := hmem (hzw ⟨left_mem_uIcc, left_mem_uIcc⟩)
    have hw := hmem (hzw ⟨right_mem_uIcc, right_mem_uIcc⟩)
    exact hall _ _ _ _ hz.1 hw.1 hz.2 hw.2
  have hdiff := (Complex.isConservativeOn_and_continuousOn_iff_isDifferentiableOn isOpen_ball).1 ⟨hcons, hF.continuousOn⟩
  refine z₁.2.2 ?_
  filter_upwards [isOpen_ball.mem_nhds (mem_ball_self hs)] with w hw
  exact hdiff.differentiableAt (isOpen_ball.mem_nhds hw)

/-- Q2309760, **Looman-Menchoff theorem**: let `U` be an open subset of the plane and `f = u + iv` a function on `U`. Then `f` is holomorphic
on `U` if and only if `f` is continuous on `U` and the partial derivatives of `u` and `v` exist at every point of `U` and satisfy the
Cauchy-Riemann equations `∂u/∂x = ∂v/∂y`, `∂u/∂y = -∂v/∂x`. -/
theorem looman_menchoff {U : Set ℂ} (hU : IsOpen U) (f : ℂ → ℂ) :
    DifferentiableOn ℂ f U ↔ ContinuousOn f U ∧ ∀ z ∈ U, ∃ ux uy vx vy : ℝ,
      HasDerivAt (fun x : ℝ => (f (x + z.im * Complex.I)).re) ux z.re ∧ HasDerivAt (fun y : ℝ => (f (z.re + y * Complex.I)).re) uy z.im ∧
      HasDerivAt (fun x : ℝ => (f (x + z.im * Complex.I)).im) vx z.re ∧ HasDerivAt (fun y : ℝ => (f (z.re + y * Complex.I)).im) vy z.im ∧
      ux = vy ∧ uy = -vx := by
  have lx (z : ℂ) : HasDerivAt (fun x : ℝ => (x + z.im * Complex.I : ℂ)) 1 z.re := by
    simpa using ((hasDerivAt_id z.re).ofReal_comp).add_const (z.im * Complex.I)
  have ly (z : ℂ) : HasDerivAt (fun y : ℝ => (z.re + y * Complex.I : ℂ)) Complex.I z.im := by
    simpa using (((hasDerivAt_id z.im).ofReal_comp).mul_const Complex.I).const_add (z.re : ℂ)
  constructor
  · intro hf
    refine ⟨hf.continuousOn, fun z hz => ?_⟩
    have hd : HasDerivAt f (deriv f z) z := (hf.differentiableAt (hU.mem_nhds hz)).hasDerivAt
    have hx : HasDerivAt (fun x : ℝ => f (x + z.im * Complex.I)) (deriv f z) z.re := by
      have := HasDerivAt.comp_of_eq z.re hd (lx z) (Complex.re_add_im z).symm
      rw [mul_one] at this; exact this
    have hy : HasDerivAt (fun y : ℝ => f (z.re + y * Complex.I)) (Complex.I * deriv f z) z.im := by
      have := HasDerivAt.comp_of_eq z.im hd (ly z) (Complex.re_add_im z).symm
      rw [mul_comm] at this; exact this
    refine ⟨(deriv f z).re, -(deriv f z).im, (deriv f z).im, (deriv f z).re, Complex.reCLM.hasFDerivAt.comp_hasDerivAt _ hx, ?_,
      Complex.imCLM.hasFDerivAt.comp_hasDerivAt _ hx, ?_, rfl, rfl⟩
    · refine (Complex.reCLM.hasFDerivAt.comp_hasDerivAt _ hy).congr_deriv ?_
      change (Complex.I * deriv f z).re = _
      rw [Complex.I_mul_re]
    · refine (Complex.imCLM.hasFDerivAt.comp_hasDerivAt _ hy).congr_deriv ?_
      change (Complex.I * deriv f z).im = _
      rw [Complex.I_mul_im]
  · rintro ⟨hc, h⟩ z₀ hz₀
    refine DifferentiableAt.differentiableWithinAt ?_
    obtain ⟨r, hr, hrU⟩ := Metric.isOpen_iff.1 hU z₀ hz₀
    -- replace `f` by a function that is continuous on the plane
    let cl : ℂ → ℂ := fun z => (max (z₀.re - r / 3) (min (z₀.re + r / 3) z.re) : ℝ) +
      (max (z₀.im - r / 3) (min (z₀.im + r / 3) z.im) : ℝ) * Complex.I
    have hcl : Continuous cl := by fun_prop
    have hclU (z : ℂ) : cl z ∈ U := by
      refine hrU ?_
      rw [mem_ball, dist_eq_norm]
      refine (Complex.norm_le_abs_re_add_abs_im _).trans_lt ?_
      have a1 : |(cl z - z₀).re| ≤ r / 3 := by
        have : (cl z - z₀).re = max (z₀.re - r / 3) (min (z₀.re + r / 3) z.re) - z₀.re := by simp [cl]
        rw [this, abs_le]
        exact ⟨by linarith [le_max_left (z₀.re - r / 3) (min (z₀.re + r / 3) z.re)],
          by linarith [max_le (by linarith : z₀.re - r / 3 ≤ z₀.re + r / 3) (min_le_left (z₀.re + r / 3) z.re)]⟩
      have a2 : |(cl z - z₀).im| ≤ r / 3 := by
        have : (cl z - z₀).im = max (z₀.im - r / 3) (min (z₀.im + r / 3) z.im) - z₀.im := by simp [cl]
        rw [this, abs_le]
        exact ⟨by linarith [le_max_left (z₀.im - r / 3) (min (z₀.im + r / 3) z.im)],
          by linarith [max_le (by linarith : z₀.im - r / 3 ≤ z₀.im + r / 3) (min_le_left (z₀.im + r / 3) z.im)]⟩
      linarith
    have hF : Continuous (f ∘ cl) := hc.comp_continuous hcl hclU
    let V : Set ℂ := Ioo (z₀.re - r / 3) (z₀.re + r / 3) ×ℂ Ioo (z₀.im - r / 3) (z₀.im + r / 3)
    have hV : IsOpen V := isOpen_Ioo.reProdIm isOpen_Ioo
    have hclV (z : ℂ) (hz : z ∈ V) : cl z = z := by
      have h1 : z.re ∈ Ioo _ _ := hz.1
      have h2 : z.im ∈ Ioo _ _ := hz.2
      simp only [cl]
      rw [min_eq_right h1.2.le, max_eq_right h1.1.le, min_eq_right h2.2.le, max_eq_right h2.1.le, Complex.re_add_im]
    have hz₀V : z₀ ∈ V := ⟨⟨by linarith, by linarith⟩, ⟨by linarith, by linarith⟩⟩
    choose! ux uy vx vy h1 h2 h3 h4 h5 h6 using h
    have hVU (z : ℂ) (hz : z ∈ V) : z ∈ U := by have := hclU z; rwa [hclV z hz] at this
    have key := holo_of_cont hF hV (P := fun z => ux z + vx z * Complex.I) (fun z hz => ?_) (fun z hz => ?_) z₀ hz₀V
    · refine key.congr_of_eventuallyEq ?_
      filter_upwards [hV.mem_nhds hz₀V] with z hz
      rw [Function.comp_apply, hclV z hz]
    · have g1 : HasDerivAt (fun x : ℝ => f (x + z.im * Complex.I)) (ux z + vx z * Complex.I) z.re := by
        have := (h1 z (hVU z hz)).ofReal_comp.add ((h3 z (hVU z hz)).ofReal_comp.mul_const Complex.I)
        refine this.congr_of_eventuallyEq (.of_forall fun x => ?_)
        exact (Complex.re_add_im _).symm
      refine g1.congr_of_eventuallyEq ?_
      have : ∀ᶠ x : ℝ in 𝓝 z.re, (x + z.im * Complex.I : ℂ) ∈ V :=
        (lx z).continuousAt.eventually_mem (hV.mem_nhds (by rw [Complex.re_add_im]; exact hz))
      filter_upwards [this] with x hx
      rw [Function.comp_apply, hclV _ hx]
    · have g1 : HasDerivAt (fun y : ℝ => f (z.re + y * Complex.I)) (Complex.I * (ux z + vx z * Complex.I)) z.im := by
        have := (h2 z (hVU z hz)).ofReal_comp.add ((h4 z (hVU z hz)).ofReal_comp.mul_const Complex.I)
        refine (this.congr_of_eventuallyEq (.of_forall fun x => ?_)).congr_deriv ?_
        · exact (Complex.re_add_im _).symm
        · rw [← h5 z (hVU z hz), h6 z (hVU z hz)]; push_cast; linear_combination (-(vx z : ℂ)) * Complex.I_mul_I
      refine g1.congr_of_eventuallyEq ?_
      have : ∀ᶠ y : ℝ in 𝓝 z.im, (z.re + y * Complex.I : ℂ) ∈ V :=
        (ly z).continuousAt.eventually_mem (hV.mem_nhds (by rw [Complex.re_add_im]; exact hz))
      filter_upwards [this] with x hx
      rw [Function.comp_apply, hclV _ hx]

end Thousand.LoomanMenchoff
