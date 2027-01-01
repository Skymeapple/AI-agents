import Mathlib

/-!
# The space `H^1_0(0, 1)` and the one-dimensional Dirichlet problem (entry 71)
-/

open MeasureTheory Filter Topology Set InnerProductSpace
open scoped ENNReal ContDiff

namespace Undergrad.Dirichlet

/-- Lebesgue measure on `(0, 1)`. -/
noncomputable def μ01 : Measure ℝ := volume.restrict (Ioo 0 1)

instance : IsProbabilityMeasure μ01 := ⟨by simp [μ01]⟩

/-- The Hilbert space `L²(0, 1)`. -/
noncomputable abbrev L2 := Lp ℝ 2 μ01

/-- The Hilbert space `L²(0, 1) × L²(0, 1)`, with the norm `‖(u, v)‖² = ‖u‖² + ‖v‖²`. -/
noncomputable abbrev Y := WithLp 2 (L2 × L2)

/-- Test functions on `(0, 1)`: smooth functions with compact support contained in `(0, 1)`. -/
def IsTest (φ : ℝ → ℝ) : Prop := ContDiff ℝ ∞ φ ∧ HasCompactSupport φ ∧ tsupport φ ⊆ Ioo 0 1

/-- The pairs `(φ, φ')` for `φ` a test function. -/
def testPairs : Set Y := {U | ∃ φ, IsTest φ ∧ U.fst =ᵐ[μ01] φ ∧ U.snd =ᵐ[μ01] deriv φ}

/-- Entry 71. The space `H^1_0(0, 1)`: the closure in `H^1(0, 1)` of the space of test functions. A
function `u` of `H^1` is represented by the pair `(u, u')` of `L² × L²`, so that the norm is
`‖u‖² = ‖u‖²_{L²} + ‖u'‖²_{L²}`. -/
noncomputable def H01 : Submodule ℝ Y := (Submodule.span ℝ testPairs).topologicalClosure

theorem isClosed_H01 : IsClosed (H01 : Set Y) := Submodule.isClosed_topologicalClosure _

/-- Entry 71. `H^1_0(0, 1)` is a Hilbert space. -/
instance : CompleteSpace H01 := isClosed_H01.completeSpace_coe

theorem integral_μ01 (f : ℝ → ℝ) : ∫ x, f x ∂μ01 = ∫ x in (0 : ℝ)..1, f x := by
  rw [intervalIntegral.integral_of_le zero_le_one, integral_Ioc_eq_integral_Ioo, μ01]

theorem ae_μ01 {p : ℝ → Prop} (h : ∀ x ∈ Ioo (0 : ℝ) 1, p x) : ∀ᵐ x ∂μ01, p x :=
  (ae_restrict_iff' measurableSet_Ioo).2 (.of_forall h)

theorem inner_L2 (f g : L2) : ⟪f, g⟫_ℝ = ∫ x, f x * g x ∂μ01 := by
  rw [L2.inner_def]
  refine integral_congr_ae (.of_forall fun x ↦ ?_)
  simp [mul_comm]

theorem integrable_L2 (v : L2) : Integrable v μ01 := (Lp.memLp v).integrable one_le_two

theorem intervalIntegrable_iff_μ01 {f : ℝ → ℝ} : IntervalIntegrable f volume 0 1 ↔ Integrable f μ01 :=
  intervalIntegrable_iff_integrableOn_Ioo_of_le zero_le_one

theorem intervalIntegrable_sub {f : ℝ → ℝ} (hf : Integrable f μ01) {x y : ℝ} (hx : x ∈ Icc (0 : ℝ) 1)
    (hy : y ∈ Icc (0 : ℝ) 1) : IntervalIntegrable f volume x y :=
  (intervalIntegrable_iff_μ01.2 hf).mono_set (by
    rw [uIcc_of_le (zero_le_one (α := ℝ))]; exact uIcc_subset_Icc hx hy)

theorem ae_Ioo_of_ae {p : ℝ → Prop} (h : ∀ᵐ x ∂μ01, p x) :
    ∀ᵐ x, x ∈ Ioo (0 : ℝ) 1 → p x := (ae_restrict_iff' measurableSet_Ioo).1 h

/-- Primitives only depend on the class modulo equality almost everywhere. -/
theorem primitive_congr {f g : ℝ → ℝ} (h : f =ᵐ[μ01] g) {x : ℝ} (hx : x ∈ Icc (0 : ℝ) 1) :
    ∫ t in (0 : ℝ)..x, f t = ∫ t in (0 : ℝ)..x, g t := by
  rw [intervalIntegral.integral_of_le hx.1, intervalIntegral.integral_of_le hx.1,
    integral_Ioc_eq_integral_Ioo, integral_Ioc_eq_integral_Ioo]
  refine setIntegral_congr_ae measurableSet_Ioo ?_
  filter_upwards [ae_Ioo_of_ae h] with t ht htx using ht ⟨htx.1, htx.2.trans_le hx.2⟩

theorem integral_abs_le (v : L2) : ∫ x, |v x| ∂μ01 ≤ ‖v‖ := by
  have h1 : eLpNorm v 1 μ01 ≤ eLpNorm v 2 μ01 :=
    eLpNorm_le_eLpNorm_of_exponent_le one_le_two
  have h2 : ∫ x, |v x| ∂μ01 = (eLpNorm v 1 μ01).toReal := by
    rw [eLpNorm_one_eq_lintegral_eNorm (Lp.aestronglyMeasurable v),
      ← integral_norm_eq_lintegral_eNorm (Lp.aestronglyMeasurable v)]
    rfl
  rw [h2, Lp.norm_def]
  exact ENNReal.toReal_mono (Lp.eLpNorm_ne_top v) h1

theorem abs_primitive_le (v : L2) {x : ℝ} (hx : x ∈ Icc (0 : ℝ) 1) :
    |∫ t in (0 : ℝ)..x, v t| ≤ ‖v‖ := by
  have hi := intervalIntegrable_iff_μ01.2 (integrable_L2 v)
  calc |∫ t in (0 : ℝ)..x, v t| ≤ ∫ t in (0 : ℝ)..x, |v t| :=
        intervalIntegral.abs_integral_le_integral_abs hx.1
    _ ≤ ∫ t in (0 : ℝ)..1, |v t| := intervalIntegral.integral_mono_interval le_rfl hx.1 hx.2
        (.of_forall fun _ ↦ abs_nonneg _) hi.abs
    _ ≤ ‖v‖ := by rw [← integral_μ01]; exact integral_abs_le v

theorem continuousOn_primitive {f : ℝ → ℝ} (hf : Integrable f μ01) :
    ContinuousOn (fun x ↦ ∫ t in (0 : ℝ)..x, f t) (Icc 0 1) := by
  have := intervalIntegral.continuousOn_primitive_interval' (intervalIntegrable_iff_μ01.2 hf)
    (left_mem_uIcc (a := (0 : ℝ)) (b := 1))
  rwa [uIcc_of_le zero_le_one] at this

theorem memLp_of_continuousOn {f : ℝ → ℝ} (hf : ContinuousOn f (Icc 0 1)) : MemLp f 2 μ01 := by
  obtain ⟨C, hC⟩ := isCompact_Icc.exists_bound_of_continuousOn hf
  exact MemLp.of_bound ((hf.mono Ioo_subset_Icc_self).aestronglyMeasurable measurableSet_Ioo) C
    (ae_μ01 fun x hx ↦ hC x (Ioo_subset_Icc_self hx))

/-- The bounded operator `v ↦ ∫₀ˣ v` of `L²(0, 1)`. -/
noncomputable def J : L2 →L[ℝ] L2 :=
  LinearMap.mkContinuous
    { toFun := fun v ↦ (memLp_of_continuousOn (continuousOn_primitive (integrable_L2 v))).toLp _
      map_add' := fun v w ↦ by
        rw [← MemLp.toLp_add]
        refine MemLp.toLp_congr _ _ (ae_μ01 fun x hx ↦ ?_)
        have hx := Ioo_subset_Icc_self hx
        refine (primitive_congr (Lp.coeFn_add v w) hx).trans ?_
        exact intervalIntegral.integral_add (intervalIntegrable_sub (integrable_L2 v) (by simp) hx)
          (intervalIntegrable_sub (integrable_L2 w) (by simp) hx)
      map_smul' := fun c v ↦ by
        rw [← MemLp.toLp_const_smul]
        refine MemLp.toLp_congr _ _ (ae_μ01 fun x hx ↦ ?_)
        refine (primitive_congr (Lp.coeFn_smul c v) (Ioo_subset_Icc_self hx)).trans ?_
        exact intervalIntegral.integral_smul c _ }
    1 fun v ↦ by
      have h1 := Lp.norm_le_of_ae_bound (p := 2) (μ := μ01)
        (f := (memLp_of_continuousOn (continuousOn_primitive (integrable_L2 v))).toLp _)
        (norm_nonneg v) (by
          filter_upwards [MemLp.coeFn_toLp (memLp_of_continuousOn
            (continuousOn_primitive (integrable_L2 v))), ae_μ01 fun x hx ↦ hx] with x h1 hx
          rw [h1]
          exact abs_primitive_le v (Ioo_subset_Icc_self hx))
      simpa [measureUnivNNReal] using h1

theorem J_ae (v : L2) : J v =ᵐ[μ01] fun x ↦ ∫ t in (0 : ℝ)..x, v t :=
  MemLp.coeFn_toLp (memLp_of_continuousOn (continuousOn_primitive (integrable_L2 v)))

theorem norm_J_le (v : L2) : ‖J v‖ ≤ ‖v‖ := by
  have h1 : ‖J‖ ≤ 1 := LinearMap.mkContinuous_norm_le _ zero_le_one _
  simpa using J.le_of_opNorm_le h1 v

/-- The bounded linear form `v ↦ ∫₀¹ v` of `L²(0, 1)`. -/
noncomputable def mean : L2 →L[ℝ] ℝ :=
  LinearMap.mkContinuous
    { toFun := fun v ↦ ∫ x, v x ∂μ01
      map_add' := fun v w ↦ by
        rw [integral_congr_ae (Lp.coeFn_add v w)]
        exact integral_add (integrable_L2 v) (integrable_L2 w)
      map_smul' := fun c v ↦ by
        rw [integral_congr_ae (Lp.coeFn_smul c v)]
        exact integral_smul c _ }
    1 fun v ↦ by
      rw [one_mul]
      exact (norm_integral_le_integral_norm _).trans (integral_abs_le v)

theorem mean_apply (v : L2) : mean v = ∫ x, v x ∂μ01 := rfl

/-! ### Test functions -/

theorem IsTest.eq_zero {φ : ℝ → ℝ} (h : IsTest φ) {x : ℝ} (hx : x ∉ Ioo (0 : ℝ) 1) : φ x = 0 :=
  image_eq_zero_of_notMem_tsupport fun h' ↦ hx (h.2.2 h')

theorem IsTest.deriv {φ : ℝ → ℝ} (h : IsTest φ) : IsTest (deriv φ) :=
  ⟨(contDiff_infty_iff_deriv.1 h.1).2, h.2.1.deriv, (tsupport_deriv_subset (𝕜 := ℝ)).trans h.2.2⟩

theorem IsTest.hasDerivAt {φ : ℝ → ℝ} (h : IsTest φ) (x : ℝ) : HasDerivAt φ (_root_.deriv φ x) x :=
  (h.1.differentiable (by simp) x).hasDerivAt

theorem IsTest.memLp {φ : ℝ → ℝ} (h : IsTest φ) : MemLp φ 2 μ01 :=
  memLp_of_continuousOn h.1.continuous.continuousOn

theorem IsTest.primitive_deriv {φ : ℝ → ℝ} (h : IsTest φ) (x : ℝ) :
    ∫ t in (0 : ℝ)..x, _root_.deriv φ t = φ x := by
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ ↦ h.hasDerivAt t)
    (h.deriv.1.continuous.intervalIntegrable _ _), h.eq_zero (x := 0) (by simp), sub_zero]

/-- A test function with integral `0` is the derivative of a test function. -/
theorem IsTest.primitive {χ : ℝ → ℝ} (h : IsTest χ) (h0 : ∫ t in (0 : ℝ)..1, χ t = 0) :
    IsTest (fun x ↦ ∫ t in (0 : ℝ)..x, χ t) ∧ _root_.deriv (fun x ↦ ∫ t in (0 : ℝ)..x, χ t) = χ := by
  have hd : ∀ x, HasDerivAt (fun x ↦ ∫ t in (0 : ℝ)..x, χ t) (χ x) x := fun x ↦
    h.1.continuous.integral_hasStrictDerivAt 0 x |>.hasDerivAt
  have hd' : _root_.deriv (fun x ↦ ∫ t in (0 : ℝ)..x, χ t) = χ := funext fun x ↦ (hd x).deriv
  obtain ⟨a, b, ha, hb, hab⟩ : ∃ a b : ℝ, 0 < a ∧ b < 1 ∧ tsupport χ ⊆ Icc a b := by
    have hK : IsCompact (tsupport χ) := h.2.1
    rcases (tsupport χ).eq_empty_or_nonempty with he | hne
    · exact ⟨1, 0, one_pos, one_pos, by simp [he]⟩
    · obtain ⟨a, ha, ha'⟩ := hK.exists_isLeast hne
      obtain ⟨b, hb, hb'⟩ := hK.exists_isGreatest hne
      exact ⟨a, b, (h.2.2 ha).1, (h.2.2 hb).2, fun x hx ↦ ⟨ha' hx, hb' hx⟩⟩
  have hz : ∀ x, x ∉ Icc a b → χ x = 0 := fun x hx ↦
    image_eq_zero_of_notMem_tsupport fun h' ↦ hx (hab h')
  have hsupp : Function.support (fun x ↦ ∫ t in (0 : ℝ)..x, χ t) ⊆ Icc a b := by
    intro x hx
    by_contra hxab
    refine hx ?_
    rw [mem_Icc, not_and_or, not_le, not_le] at hxab
    rcases hxab with hxa | hxb
    · refine intervalIntegral.integral_zero_ae (.of_forall fun t ht ↦ hz t fun ht' ↦ ?_)
      have := ht.2
      rcases le_max_iff.1 this with h1 | h1 <;> linarith [ht'.1]
    · simp only
      rw [← intervalIntegral.integral_add_adjacent_intervals (b := 1)
        (h.1.continuous.intervalIntegrable _ _) (h.1.continuous.intervalIntegrable _ _), h0, zero_add]
      refine intervalIntegral.integral_zero_ae (.of_forall fun t ht ↦ hz t fun ht' ↦ ?_)
      have := ht.1
      rcases min_lt_iff.1 this with h1 | h1 <;> linarith [ht'.2]
  have htsupp : tsupport (fun x ↦ ∫ t in (0 : ℝ)..x, χ t) ⊆ Icc a b :=
    closure_minimal hsupp isClosed_Icc
  refine ⟨⟨contDiff_infty_iff_deriv.2 ⟨fun x ↦ (hd x).differentiableAt, by rw [hd']; exact h.1⟩,
    HasCompactSupport.of_support_subset_isCompact isCompact_Icc hsupp,
    htsupp.trans fun x hx ↦ ⟨ha.trans_le hx.1, hx.2.trans_lt hb⟩⟩, hd'⟩

theorem exists_isTest_integral_one : ∃ ρ, IsTest ρ ∧ ∫ t in (0 : ℝ)..1, ρ t = 1 := by
  let f : ContDiffBump (1 / 2 : ℝ) := ⟨1 / 8, 1 / 4, by norm_num, by norm_num⟩
  have hs : tsupport (f.normed volume) ⊆ Ioo 0 1 := by
    rw [f.tsupport_normed_eq, Real.closedBall_eq_Icc]
    intro x hx
    have h1 : (1 / 2 : ℝ) - 1 / 4 ≤ x := hx.1
    have h2 : x ≤ (1 / 2 : ℝ) + 1 / 4 := hx.2
    constructor <;> linarith
  refine ⟨f.normed volume, ⟨f.contDiff_normed, f.hasCompactSupport_normed, hs⟩, ?_⟩
  rw [← integral_μ01, μ01, setIntegral_eq_integral_of_forall_compl_eq_zero, f.integral_normed]
  exact fun x hx ↦ image_eq_zero_of_notMem_tsupport fun h ↦ hx (hs h)

/-- du Bois-Reymond lemma: a function of `L²(0, 1)` whose derivative in the sense of distributions is zero
is constant. -/
theorem ae_const_of_orthogonal (w : L2) (h : ∀ φ, IsTest φ → ∫ x, w x * deriv φ x ∂μ01 = 0) :
    ∃ C : ℝ, w =ᵐ[μ01] fun _ ↦ C := by
  obtain ⟨ρ, hρ, hρ1⟩ := exists_isTest_integral_one
  set C := ∫ x, w x * ρ x ∂μ01
  refine ⟨C, ?_⟩
  have hwi : ∀ ψ, IsTest ψ → Integrable (fun x ↦ w x * ψ x) μ01 := fun ψ hψ ↦
    (Lp.memLp w).integrable_mul hψ.memLp
  have hloc : LocallyIntegrableOn (fun x ↦ w x - C) (Ioo 0 1) volume :=
    IntegrableOn.locallyIntegrableOn ((integrable_L2 w).sub (integrable_const C))
  have key := isOpen_Ioo.ae_eq_zero_of_integral_contDiff_smul_eq_zero hloc fun ψ h1 h2 h3 ↦ by
    have hψ : IsTest ψ := ⟨h1, h2, h3⟩
    set m := ∫ t in (0 : ℝ)..1, ψ t
    have hχ : IsTest fun x ↦ ψ x - m * ρ x := by
      refine ⟨h1.sub (contDiff_const.mul hρ.1), h2.sub hρ.2.1.mul_left, ?_⟩
      refine (tsupport_sub ψ fun x ↦ m * ρ x).trans (union_subset h3 ?_)
      exact (tsupport_mul_subset_right (f := fun _ ↦ m) (g := ρ)).trans hρ.2.2
    have hi1 : IntervalIntegrable ψ volume 0 1 := h1.continuous.intervalIntegrable _ _
    have hi2 : IntervalIntegrable (fun x ↦ m * ρ x) volume 0 1 :=
      (continuous_const.mul hρ.1.continuous).intervalIntegrable _ _
    have hχ0 : ∫ t in (0 : ℝ)..1, (ψ t - m * ρ t) = 0 := by
      rw [intervalIntegral.integral_sub hi1 hi2, intervalIntegral.integral_const_mul, hρ1, mul_one,
        sub_self]
    obtain ⟨h4, h5⟩ := hχ.primitive hχ0
    have h6 := h _ h4
    rw [h5] at h6
    have h7 : ∫ x, w x * (ψ x - m * ρ x) ∂μ01 = (∫ x, w x * ψ x ∂μ01) - m * C := by
      rw [← integral_const_mul, ← integral_sub (hwi ψ hψ) ((hwi ρ hρ).const_mul m)]
      refine integral_congr_ae (.of_forall fun x ↦ ?_)
      simp only; ring
    have h8 : ∫ x, ψ x • (w x - C) = ∫ x, ψ x * (w x - C) ∂μ01 := by
      exact (setIntegral_eq_integral_of_forall_compl_eq_zero (s := Ioo 0 1)
        (f := fun x ↦ ψ x * (w x - C)) fun x hx ↦ by rw [hψ.eq_zero hx, zero_mul]).symm
    have h9 : ∫ x, ψ x * (w x - C) ∂μ01 = (∫ x, w x * ψ x ∂μ01) - C * m := by
      have h10 : Integrable ψ μ01 := hψ.memLp.integrable one_le_two
      rw [show m = ∫ x, ψ x ∂μ01 from (integral_μ01 ψ).symm, ← integral_const_mul,
        ← integral_sub (hwi ψ hψ) (h10.const_mul C)]
      refine integral_congr_ae (.of_forall fun x ↦ ?_)
      simp only; ring
    rw [h8, h9]
    linarith
  refine (ae_restrict_iff' measurableSet_Ioo).2 ?_
  filter_upwards [key] with x hx hx1 using sub_eq_zero.1 (hx hx1)

/-! ### Description of `H^1_0` -/

/-- The bounded operator `v ↦ (∫₀ˣ v, v)`. -/
noncomputable def ofDeriv : L2 →L[ℝ] Y :=
  ((WithLp.prodContinuousLinearEquiv 2 ℝ L2 L2).symm : (L2 × L2) →L[ℝ] Y).comp
    (J.prod (ContinuousLinearMap.id ℝ L2))

theorem ofDeriv_fst (v : L2) : (ofDeriv v).fst = J v := rfl
theorem ofDeriv_snd (v : L2) : (ofDeriv v).snd = v := rfl

theorem testPair_eq {φ : ℝ → ℝ} (h : IsTest φ) :
    ofDeriv (h.deriv.memLp.toLp _) ∈ testPairs ∧ mean (h.deriv.memLp.toLp _) = 0 := by
  have h1 := h.deriv.memLp.coeFn_toLp
  refine ⟨⟨φ, h, ?_, h1⟩, ?_⟩
  · filter_upwards [J_ae (h.deriv.memLp.toLp _), ae_μ01 fun x hx ↦ hx] with x h2 hx
    rw [ofDeriv_fst, h2, primitive_congr h1 (Ioo_subset_Icc_self hx), h.primitive_deriv]
  · rw [mean_apply, integral_congr_ae h1, integral_μ01, h.primitive_deriv, h.eq_zero (by simp)]

theorem eq_ofDeriv_of_mem_testPairs {U : Y} (hU : U ∈ testPairs) :
    U = ofDeriv U.snd ∧ mean U.snd = 0 := by
  obtain ⟨φ, h, h1, h2⟩ := hU
  have h3 : U.snd = h.deriv.memLp.toLp _ :=
    Lp.ext (h2.trans h.deriv.memLp.coeFn_toLp.symm)
  have h4 := testPair_eq h
  rw [← h3] at h4
  refine ⟨?_, h4.2⟩
  obtain ⟨φ', h', h5, h6⟩ := h4.1
  refine WithLp.ofLp_injective 2 (Prod.ext ?_ rfl)
  change U.fst = (ofDeriv U.snd).fst
  refine Lp.ext (h1.trans ?_)
  filter_upwards [J_ae U.snd, ae_μ01 fun x hx ↦ hx] with x h7 hx
  rw [ofDeriv_fst, h7, primitive_congr h2 (Ioo_subset_Icc_self hx), h.primitive_deriv]

theorem mem_H01_iff_ofDeriv (U : Y) : U ∈ H01 ↔ U = ofDeriv U.snd ∧ mean U.snd = 0 := by
  constructor
  · let snd : Y →L[ℝ] L2 := WithLp.sndL 2 ℝ L2 L2
    let K : Submodule ℝ Y := LinearMap.ker ((ContinuousLinearMap.id ℝ Y - ofDeriv.comp snd).prod
      (mean.comp snd) : Y →ₗ[ℝ] Y × ℝ)
    have hK : IsClosed (K : Set Y) :=
      ((ContinuousLinearMap.id ℝ Y - ofDeriv.comp snd).prod (mean.comp snd)).isClosed_ker
    have hmem : ∀ V : Y, V ∈ K ↔ V = ofDeriv V.snd ∧ mean V.snd = 0 := fun V ↦ by
      change (V - ofDeriv V.snd, mean V.snd) = 0 ↔ _
      rw [Prod.mk_eq_zero, sub_eq_zero]
    have hle : H01 ≤ K := Submodule.topologicalClosure_minimal _
      (Submodule.span_le.2 fun V hV ↦ (hmem V).2 (eq_ofDeriv_of_mem_testPairs hV)) hK
    exact fun hU ↦ (hmem U).1 (hle hU)
  · rintro ⟨hU, h0⟩
    let D : Submodule ℝ L2 := Submodule.span ℝ {v | ofDeriv v ∈ testPairs}
    have hv : U.snd ∈ D.topologicalClosure := by
      rw [← Submodule.orthogonal_orthogonal_eq_closure, Submodule.mem_orthogonal]
      intro w hw
      obtain ⟨C, hC⟩ := ae_const_of_orthogonal w fun φ hφ ↦ by
        have h1 := (Submodule.mem_orthogonal' _ _).1 hw _
          (Submodule.subset_span (testPair_eq hφ).1)
        rw [inner_L2] at h1
        rw [← h1]
        refine integral_congr_ae ?_
        filter_upwards [hφ.deriv.memLp.coeFn_toLp] with x hx
        rw [hx]
      rw [inner_L2]
      have h2 : ∫ x, w x * U.snd x ∂μ01 = ∫ x, C * U.snd x ∂μ01 := by
        refine integral_congr_ae ?_
        filter_upwards [hC] with x hx
        rw [hx]
      rw [h2, integral_const_mul, ← mean_apply, h0, mul_zero]
    have h1 : ofDeriv U.snd ∈ closure (ofDeriv '' D) :=
      image_closure_subset_closure_image ofDeriv.continuous ⟨_, hv, rfl⟩
    rw [hU]
    refine closure_mono ?_ h1
    rintro _ ⟨v, hv, rfl⟩
    have h2 : D ≤ (Submodule.span ℝ testPairs).comap (ofDeriv : L2 →ₗ[ℝ] Y) :=
      Submodule.span_le.2 fun v hv ↦ Submodule.subset_span hv
    exact h2 hv

/-- Entry 71. Description of `H^1_0(0, 1)`: a pair `(u, v)` of functions of `L²(0, 1)` is in `H^1_0(0, 1)`
(with `v = u'`) if and only if `u x = ∫₀ˣ v` for almost every `x` and `∫₀¹ v = 0`. That is, `u` has an
absolutely continuous representative with derivative `v` which vanishes at `0` and at `1`. -/
theorem mem_H01_iff (U : Y) : U ∈ H01 ↔
    (U.fst =ᵐ[μ01] fun x ↦ ∫ t in (0 : ℝ)..x, U.snd t) ∧ ∫ t in (0 : ℝ)..1, U.snd t = 0 := by
  rw [mem_H01_iff_ofDeriv, mean_apply, integral_μ01]
  refine and_congr_left fun _ ↦ ⟨fun h ↦ ?_, fun h ↦ ?_⟩
  · have h1 : U.fst = J U.snd := congrArg WithLp.fst h
    rw [h1]; exact J_ae _
  · refine WithLp.ofLp_injective 2 (Prod.ext ?_ rfl)
    exact Lp.ext (h.trans (J_ae _).symm)

/-- Entry 71. **Poincaré's inequality** in `H^1_0(0, 1)`: `‖u‖_{L²} ≤ ‖u'‖_{L²}`. -/
theorem poincare {U : Y} (hU : U ∈ H01) : ‖U.fst‖ ≤ ‖U.snd‖ := by
  have h1 : U.fst = J U.snd := congrArg WithLp.fst ((mem_H01_iff_ofDeriv U).1 hU).1
  rw [h1]
  exact norm_J_le _

end Undergrad.Dirichlet
