import Mathlib
import Undergrad.Distributions

/-!
# Convolution of distributions on `ℝᵈ`

Entry 127 of the undergraduate list: convolution of a distribution with a test function, and of a
distribution with a distribution of compact support.
-/

open MeasureTheory Filter Topology Set TopologicalSpace Metric
open Function (support)
open scoped Distributions ContDiff NNReal Pointwise
open LineDeriv

set_option linter.unusedSectionVars false

namespace Undergrad.DistConv

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

/-- Test functions on the whole space. -/
abbrev Test (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E] := 𝓓((⊤ : Opens E), ℝ)

/-- Distributions on the whole space. -/
abbrev Dist (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E] := 𝓓'((⊤ : Opens E), ℝ)

/-- The test function `y ↦ φ(x - y)`. -/
noncomputable def flipT (x : E) (φ : Test E) : Test E :=
  ⟨fun y => φ (x - y), φ.contDiff.comp (by fun_prop),
    φ.hasCompactSupport.comp_homeomorph (Homeomorph.subLeft x), subset_univ _⟩

@[simp] lemma flipT_apply (x : E) (φ : Test E) (y : E) : flipT x φ y = φ (x - y) := rfl

/-- The test function `y ↦ φ(x + y)`. -/
noncomputable def shiftT (x : E) (φ : Test E) : Test E :=
  ⟨fun y => φ (x + y), φ.contDiff.comp (by fun_prop),
    φ.hasCompactSupport.comp_homeomorph (Homeomorph.addLeft x), subset_univ _⟩

@[simp] lemma shiftT_apply (x : E) (φ : Test E) (y : E) : shiftT x φ y = φ (x + y) := rfl

lemma test_differentiable (φ : Test E) : Differentiable ℝ φ := φ.contDiff.differentiable (by simp)

lemma lineDeriv_flipT (x v : E) (φ : Test E) : ∂_{v} (flipT x φ) = -flipT x (∂_{v} φ) := by
  ext y
  have h1 : HasFDerivAt (fun y : E => x - y) (-ContinuousLinearMap.id ℝ E) y :=
    (hasFDerivAt_id y).const_sub x
  have h2 := ((test_differentiable φ (x - y)).hasFDerivAt).comp y h1
  rw [Distributions.lineDeriv_testFunction_apply, neg_apply, flipT_apply,
    Distributions.lineDeriv_testFunction_apply]
  refine (congrArg (fun L : E →L[ℝ] ℝ => L v) h2.fderiv).trans ?_
  simp

lemma lineDeriv_shiftT (x v : E) (φ : Test E) : ∂_{v} (shiftT x φ) = shiftT x (∂_{v} φ) := by
  ext y
  have h1 : HasFDerivAt (fun y : E => x + y) (ContinuousLinearMap.id ℝ E) y :=
    (hasFDerivAt_id y).const_add x
  have h2 := ((test_differentiable φ (x + y)).hasFDerivAt).comp y h1
  rw [Distributions.lineDeriv_testFunction_apply, shiftT_apply,
    Distributions.lineDeriv_testFunction_apply]
  refine (congrArg (fun L : E →L[ℝ] ℝ => L v) h2.fderiv).trans ?_
  simp

/-! ### Derivatives and bounds -/

lemma differentiable_iteratedFDeriv (φ : Test E) (i : ℕ) :
    Differentiable ℝ (iteratedFDeriv ℝ i φ) :=
  φ.contDiff.differentiable_iteratedFDeriv (mod_cast ENat.natCast_lt_top i)

lemma fderiv_iteratedFDeriv_apply (φ : Test E) (i : ℕ) (z v : E) :
    fderiv ℝ (iteratedFDeriv ℝ i φ) z v = iteratedFDeriv ℝ i (∂_{v} φ : Test E) z := by
  ext m
  rw [← fderiv_continuousMultilinear_apply_const_apply (differentiable_iteratedFDeriv φ i z)]
  have h : (fun y => iteratedFDeriv ℝ i φ y m) = (∂^{m} φ : Test E) :=
    funext fun y => (Distributions.iteratedLineDeriv_testFunction_apply m φ y).symm
  rw [h, ← Distributions.lineDeriv_testFunction_apply, ← Distributions.iteratedLineDeriv_lineDeriv_comm,
    Distributions.iteratedLineDeriv_testFunction_apply]

lemma norm_iteratedFDeriv_flip (G : E → ℝ) (x y : E) (i : ℕ) :
    ‖iteratedFDeriv ℝ i (fun y => G (x - y)) y‖ = ‖iteratedFDeriv ℝ i G (x - y)‖ := by
  have h := (LinearIsometryEquiv.neg ℝ (E := E)).norm_iteratedFDeriv_comp_right
    (fun z => G (z + x)) y i
  rw [iteratedFDeriv_comp_add_right] at h
  have e : ((fun z => G (z + x)) ∘ (LinearIsometryEquiv.neg ℝ (E := E))) = fun y => G (x - y) := by
    funext y; simp [sub_eq_neg_add]
  rw [e] at h
  simpa [sub_eq_neg_add] using h

/-- On test functions supported in a fixed compact set, a distribution is controlled by finitely
many derivatives. -/
lemma exists_bound (T : Dist E) {K : Set E} (hK : IsCompact K) :
    ∃ C : ℝ, 0 ≤ C ∧ ∃ N : ℕ, ∀ ψ : Test E, tsupport ψ ⊆ K → ∀ B : ℝ, 0 ≤ B →
      (∀ i ≤ N, ∀ y, ‖iteratedFDeriv ℝ i ψ y‖ ≤ B) → |T ψ| ≤ C * B := by
  let K' : Compacts E := ⟨K, hK⟩
  let j : 𝓓_{K'}(E, ℝ) →L[ℝ] Test E :=
    TestFunction.ofSupportedInCLM ℝ (show (K' : Set E) ⊆ (⊤ : Opens E) from subset_univ _)
  let q : Seminorm ℝ 𝓓_{K'}(E, ℝ) := (normSeminorm ℝ ℝ).comp (T ∘L j).toLinearMap
  have hq : Continuous q := continuous_norm.comp (T ∘L j).continuous
  obtain ⟨s, C, -, hC⟩ := Seminorm.bound_of_continuous
    (ContDiffMapSupportedIn.withSeminorms ℝ E ℝ ⊤ K') q hq
  refine ⟨C, C.2, s.sup id, fun ψ hψ B hB h => ?_⟩
  let ψ' : 𝓓_{K'}(E, ℝ) := ⟨ψ, ψ.contDiff, fun x hx =>
    image_eq_zero_of_notMem_tsupport fun h => hx (hψ h)⟩
  have h1 : T ψ = T (j ψ') := rfl
  have h2 := hC ψ'
  rw [h1, ← Real.norm_eq_abs]
  refine le_trans h2 ?_
  change (C : ℝ) * (s.sup (ContDiffMapSupportedIn.seminorm ℝ E ℝ ⊤ K')) ψ' ≤ _
  refine mul_le_mul_of_nonneg_left (Seminorm.finset_sup_apply_le hB fun i hi => ?_) C.2
  exact (ContDiffMapSupportedIn.seminorm_top_le_iff ℝ hB i ψ').2 fun x _ =>
    h i (Finset.le_sup (f := id) hi) x

/-! ### Convolution with a test function -/

/-- Entry 127: the **convolution of a distribution with a test function**,
`(T * φ)(x) = ⟨T, φ(x - ·)⟩`. -/
noncomputable def convFn (T : Dist E) (φ : Test E) (x : E) : ℝ := T (flipT x φ)

lemma flipT_add (x : E) (φ ψ : Test E) : flipT x (φ + ψ) = flipT x φ + flipT x ψ := rfl
lemma flipT_smul (x : E) (c : ℝ) (φ : Test E) : flipT x (c • φ) = c • flipT x φ := rfl

lemma unif_of_compact {F : Type*} [NormedAddCommGroup F] {f : E → F} (hc : Continuous f)
    (hs : HasCompactSupport f) {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ a b : E, dist a b < δ → ‖f a - f b‖ ≤ ε := by
  obtain ⟨δ, hδ, h⟩ := Metric.uniformContinuous_iff.1 (hs.uniformContinuous_of_continuous hc) ε hε
  exact ⟨δ, hδ, fun a b hab => by have := (h hab).le; rwa [dist_eq_norm] at this⟩

lemma taylor_of_compact {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] {f : E → F}
    (hf : ContDiff ℝ 1 f) (hs : HasCompactSupport f) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ h in 𝓝 (0 : E), ∀ z, ‖f (z + h) - f z - fderiv ℝ f z h‖ ≤ ε * ‖h‖ := by
  obtain ⟨δ, hδ, h⟩ := unif_of_compact (hf.continuous_fderiv (by simp)) (hs.fderiv ℝ) hε
  filter_upwards [ball_mem_nhds (0 : E) hδ] with v hv z
  have hv' : ‖v‖ < δ := mem_ball_zero_iff.1 hv
  have := (convex_ball z δ).norm_image_sub_le_of_norm_hasFDerivWithin_le' (𝕜 := ℝ)
    (f := f) (f' := fderiv ℝ f) (φ := fderiv ℝ f z) (x := z) (y := z + v) (C := ε)
    (fun x _ => (hf.differentiable (by simp) x).hasFDerivAt.hasFDerivWithinAt)
    (fun x hx => h x z (mem_ball.1 hx)) (mem_ball_self hδ)
    (by simpa [mem_ball, dist_eq_norm] using hv')
  simpa using this

/-- Uniform first order expansion of the derivatives of a test function. -/
lemma eventually_taylor (φ : Test E) (i : ℕ) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ h in 𝓝 (0 : E), ∀ z, ‖iteratedFDeriv ℝ i φ (z + h) - iteratedFDeriv ℝ i φ z -
      fderiv ℝ (iteratedFDeriv ℝ i φ) z h‖ ≤ ε * ‖h‖ := by
  exact taylor_of_compact (φ.contDiff.iteratedFDeriv_right (m := 1) (i := i) (by simp))
    (φ.hasCompactSupport.iteratedFDeriv i) hε

/-- Entry 127: `T * φ` is differentiable, and `∂ᵥ(T * φ) = T * ∂ᵥφ`. -/
lemma hasFDerivAt_convFn (T : Dist E) (φ : Test E) (x : E) :
    ∃ L : E →L[ℝ] ℝ, HasFDerivAt (convFn T φ) L x ∧ ∀ v, L v = convFn T (∂_{v} φ) x := by
  let L₀ : E →ₗ[ℝ] ℝ :=
    { toFun := fun v => convFn T (∂_{v} φ) x
      map_add' := fun v w => by
        simp only [convFn]; rw [lineDerivOp_left_add, flipT_add, map_add]
      map_smul' := fun c v => by
        simp only [convFn]; rw [lineDerivOp_left_smul, flipT_smul, map_smul]; rfl }
  refine ⟨L₀.toContinuousLinearMap, ?_, fun v => rfl⟩
  have hK : IsCompact (closedBall x 1 - tsupport φ) := by
    rw [← Set.image2_sub, ← Set.image_prod]
    exact ((isCompact_closedBall x 1).prod φ.hasCompactSupport.isCompact).image continuous_sub
  obtain ⟨C, hC, N, hN⟩ := exists_bound T hK
  rw [hasFDerivAt_iff_isLittleO_nhds_zero, Asymptotics.isLittleO_iff]
  intro ε hε
  have hε' : 0 < ε / (C + 1) := by positivity
  have hev : ∀ᶠ h in 𝓝 (0 : E), ∀ i ∈ Finset.range (N + 1), ∀ z,
      ‖iteratedFDeriv ℝ i φ (z + h) - iteratedFDeriv ℝ i φ z -
        fderiv ℝ (iteratedFDeriv ℝ i φ) z h‖ ≤ ε / (C + 1) * ‖h‖ :=
    (Filter.eventually_all_finset _).2 fun i _ => eventually_taylor φ i hε'
  filter_upwards [hev, closedBall_mem_nhds (0 : E) one_pos] with h hh hh1
  have hh1' : ‖h‖ ≤ 1 := mem_closedBall_zero_iff.1 hh1
  set ψ : Test E := flipT (x + h) φ - flipT x φ - flipT x (∂_{h} φ) with hψ
  have e : convFn T φ (x + h) - convFn T φ x - L₀.toContinuousLinearMap h = T ψ := by
    rw [hψ, map_sub, map_sub]; rfl
  have hflip : ∀ (y : E) (χ : Test E), y ∈ closedBall x 1 → tsupport χ ⊆ tsupport φ →
      support (flipT y χ) ⊆ closedBall x 1 - tsupport φ := fun y χ hy hχ z hz =>
    ⟨y, hy, y - z, hχ (subset_tsupport _ hz), by simp⟩
  have hsupp : tsupport ψ ⊆ closedBall x 1 - tsupport φ := by
    refine closure_minimal ?_ hK.isClosed
    have h1 : support ψ ⊆ support (flipT (x + h) φ) ∪ support (flipT x φ) ∪
        support (flipT x (∂_{h} φ)) := by
      intro z hz
      by_contra hcon
      simp only [mem_union, not_or, Function.notMem_support] at hcon
      exact hz (by rw [hψ, sub_apply, sub_apply, hcon.1.1, hcon.1.2, hcon.2]; simp)
    refine h1.trans (union_subset (union_subset ?_ ?_) ?_)
    · exact hflip _ _ (by simpa [dist_eq_norm] using hh1') le_rfl
    · exact hflip _ _ (mem_closedBall_self zero_le_one) le_rfl
    · refine hflip _ _ (mem_closedBall_self zero_le_one) ?_
      have : ((∂_{h} φ : Test E) : E → ℝ) = fun y => fderiv ℝ φ y h :=
        funext fun y => Distributions.lineDeriv_testFunction_apply h y φ
      rw [this]; exact tsupport_fderiv_apply_subset ℝ h
  rw [e, Real.norm_eq_abs]
  refine (hN ψ hsupp (ε / (C + 1) * ‖h‖) (by positivity) fun i hi y => ?_).trans ?_
  · set G : Test E := ∂_{h} φ with hG
    have h1 : (ψ : E → ℝ) = fun y => (fun z => φ (z + h) - φ z - G z) (x - y) := by
      funext y
      simp only [hψ, sub_apply, flipT_apply]
      rw [show x + h - y = x - y + h by abel]
    rw [h1]
    refine (norm_iteratedFDeriv_flip (fun z => φ (z + h) - φ z - G z) x y i).le.trans ?_
    have c1 : ContDiff ℝ i fun z => φ (z + h) :=
      (φ.contDiff.of_le (by exact_mod_cast le_top)).comp (by fun_prop)
    have c2 : ContDiff ℝ i φ := φ.contDiff.of_le (by exact_mod_cast le_top)
    have c3 : ContDiff ℝ i G := G.contDiff.of_le (by exact_mod_cast le_top)
    have h2 : iteratedFDeriv ℝ i (fun z => φ (z + h) - φ z - G z) (x - y) =
        iteratedFDeriv ℝ i φ (x - y + h) - iteratedFDeriv ℝ i φ (x - y) -
          fderiv ℝ (iteratedFDeriv ℝ i φ) (x - y) h := by
      rw [fderiv_iteratedFDeriv_apply, ← iteratedFDeriv_comp_add_right]
      have := iteratedFDeriv_sub_apply (x := x - y) (c1.sub c2).contDiffAt c3.contDiffAt
      refine this.trans ?_
      rw [← hG]
      congr 1
      exact iteratedFDeriv_sub_apply c1.contDiffAt c2.contDiffAt
    rw [h2]
    exact hh i (Finset.mem_range.2 (by omega)) _
  · have : C / (C + 1) ≤ 1 := (div_le_one (by positivity)).2 (by linarith)
    calc C * (ε / (C + 1) * ‖h‖) = C / (C + 1) * (ε * ‖h‖) := by ring
      _ ≤ 1 * (ε * ‖h‖) := by gcongr
      _ = _ := one_mul _

/-- Entry 127, **derivative rule**: `∂ᵥ(T * φ) = T * ∂ᵥφ`. -/
theorem fderiv_convFn (T : Dist E) (φ : Test E) (x v : E) :
    fderiv ℝ (convFn T φ) x v = convFn T (∂_{v} φ) x := by
  obtain ⟨L, hL, h⟩ := hasFDerivAt_convFn T φ x
  rw [hL.fderiv, h]

/-- Entry 127, **derivative rule**: `T * ∂ᵥφ = (∂ᵥT) * φ`. -/
theorem convFn_lineDeriv (T : Dist E) (φ : Test E) (v : E) :
    convFn T (∂_{v} φ) = convFn (∂_{v} T) φ := by
  funext x
  rw [convFn, convFn, Distribution.lineDerivOp_apply_apply, lineDeriv_flipT, neg_neg]

/-- Entry 127: **the convolution of a distribution with a test function is smooth**. -/
theorem contDiff_convFn (T : Dist E) (φ : Test E) : ContDiff ℝ ∞ (convFn T φ) := by
  rw [contDiff_infty]
  intro n
  induction n generalizing φ with
  | zero =>
    exact contDiff_zero.2 (continuous_iff_continuousAt.2 fun x =>
      (hasFDerivAt_convFn T φ x).choose_spec.1.continuousAt)
  | succ n ih =>
    push_cast
    refine contDiff_succ_iff_fderiv_apply.2 ⟨fun x =>
      (hasFDerivAt_convFn T φ x).choose_spec.1.differentiableAt, by simp, fun v => ?_⟩
    simp only [fderiv_convFn]
    exact ih _

/-- Entry 127: on locally integrable functions this is the usual convolution. -/
theorem convFn_ofFun [MeasurableSpace E] [BorelSpace E] {μ : Measure E} {f : E → ℝ}
    (hf : LocallyIntegrable f μ) (φ : Test E) (x : E) :
    convFn (Distribution.ofFun ⊤ f μ ⊤) φ x = ∫ y, f y * φ (x - y) ∂μ := by
  rw [convFn, Distribution.ofFun_apply (hf.locallyIntegrableOn _)]
  exact integral_congr_ae (ae_of_all _ fun y => mul_comm _ _)

/-- Entry 127: **`δ₀ * φ = φ`**. -/
theorem delta_convFn (φ : Test E) : convFn (Distribution.delta 0) φ = φ := by
  funext x
  rw [convFn, Distribution.delta_apply, flipT_apply, sub_zero]

/-! ### Distributions with compact support -/

/-- A distribution vanishes on the test functions supported off its support. -/
lemma vanish_of_disjoint (S : Dist E) (u : Test E)
    (hu : tsupport u ⊆ (Distribution.dsupport S)ᶜ) : S u = 0 := by
  rw [Distribution.dsupport_compl_eq] at hu
  obtain ⟨t, htc⟩ := u.hasCompactSupport.isCompact.elim_finite_subcover
    (ι := {a : Set E // Distribution.IsVanishingOn S a ∧ IsOpen a}) (fun a => a.1)
    (fun a => a.2.2) (fun x hx => by
      obtain ⟨a, ha, hxa⟩ := hu hx
      exact mem_iUnion.2 ⟨⟨a, ha⟩, hxa⟩)
  obtain ⟨χ, -, -, h1⟩ := Distributions.exists_partitionOfUnity u.hasCompactSupport.isCompact
    (ι := t) (fun a => ⟨a.1.1, a.1.2.2⟩) (fun x hx => by
      obtain ⟨a, ha, hxa⟩ := mem_iUnion₂.1 (htc hx)
      exact mem_iUnion.2 ⟨⟨a, ha⟩, hxa⟩)
  have hu' : u = ∑ a : t, TestFunction.smulLeftCLM ⊤ ℝ ⊤ (χ a) u := by
    ext x
    rw [sum_apply]
    simp only [TestFunction.smulLeftCLM_apply_apply (χ _).contDiff, smul_eq_mul]
    rw [← Finset.sum_mul]
    by_cases hx : x ∈ tsupport u
    · rw [h1 x hx, one_mul]
    · rw [image_eq_zero_of_notMem_tsupport hx, mul_zero]
  rw [hu', map_sum]
  refine Finset.sum_eq_zero fun a _ => a.1.2.1 _ ?_
  rw [TestFunction.smulLeftCLM_apply (χ a).contDiff]
  exact (tsupport_smul_subset_left _ _).trans (χ a).tsupport_subset

/-- A distribution with compact support is controlled by finitely many derivatives, uniformly on
all test functions. -/
lemma exists_bound_global (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) :
    ∃ C : ℝ, 0 ≤ C ∧ ∃ N : ℕ, ∀ ψ : Test E, ∀ B : ℝ, 0 ≤ B →
      (∀ i ≤ N, ∀ y, ‖iteratedFDeriv ℝ i ψ y‖ ≤ B) → |S ψ| ≤ C * B := by
  obtain ⟨r, hr⟩ := hS.isBounded.subset_closedBall (0 : E)
  have hr0 : (0 : ℝ) < |r| + 1 := by positivity
  let χ : ContDiffBump (0 : E) := ⟨|r| + 1, |r| + 2, hr0, by linarith⟩
  have hχ : ContDiff ℝ ∞ (χ : E → ℝ) := χ.contDiff
  have hχc : HasCompactSupport (χ : E → ℝ) := χ.hasCompactSupport
  obtain ⟨C, hC, N, hN⟩ := exists_bound S hχc.isCompact
  -- bounds for the derivatives of the cut-off function
  have hb : ∀ i : ℕ, ∃ M, ∀ x, ‖iteratedFDeriv ℝ i (χ : E → ℝ) x‖ ≤ M := fun i =>
    (hχ.continuous_iteratedFDeriv (m := i) (by exact_mod_cast le_top)).bounded_above_of_compact_support
      (hχc.iteratedFDeriv i)
  choose M hM using hb
  have hM0 : ∀ i, 0 ≤ M i := fun i => (norm_nonneg _).trans (hM i 0)
  set A : ℝ := ∑ i ∈ Finset.range (N + 1), ∑ k ∈ Finset.range (i + 1), (i.choose k : ℝ) * M k with hA
  have hA0 : 0 ≤ A := Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun k _ =>
    mul_nonneg (by positivity) (hM0 k)
  refine ⟨C * A, by positivity, N, fun ψ B hB h => ?_⟩
  set ψ' : Test E := TestFunction.smulLeftCLM ⊤ ℝ ⊤ (χ : E → ℝ) ψ with hψ'
  have e : ((ψ' : Test E) : E → ℝ) = fun x => χ x * ψ x := by
    funext x
    rw [hψ', TestFunction.smulLeftCLM_apply_apply hχ, smul_eq_mul]
  have h1 : S ψ = S ψ' := by
    rw [← sub_eq_zero, ← map_sub]
    refine vanish_of_disjoint S _ ?_
    have h2 : support (ψ - ψ' : Test E) ⊆ (ball (0 : E) (|r| + 1))ᶜ := fun x hx hxb => by
      refine hx ?_
      rw [sub_apply, e]
      simp only
      rw [χ.one_of_mem_closedBall (ball_subset_closedBall hxb), one_mul, sub_self]
    refine (closure_minimal h2 isOpen_ball.isClosed_compl).trans (compl_subset_compl.2 ?_)
    exact hr.trans (closedBall_subset_ball (by linarith [le_abs_self r]))
  rw [h1, mul_assoc]
  refine hN ψ' ?_ (A * B) (by positivity) fun i hi y => ?_
  · rw [e]
    exact (tsupport_mul_subset_left (f := (χ : E → ℝ)) (g := ψ))
  · rw [e]
    have h3 := norm_iteratedFDeriv_mul_le (𝕜 := ℝ) hχ ψ.contDiff y (n := i) (by exact_mod_cast le_top)
    refine h3.trans ?_
    calc _ ≤ ∑ k ∈ Finset.range (i + 1), (i.choose k : ℝ) * M k * B := by
          refine Finset.sum_le_sum fun k hk => ?_
          have := hM k y
          have := hM0 k
          gcongr
          exact h (i - k) (by omega) y
      _ = (∑ k ∈ Finset.range (i + 1), (i.choose k : ℝ) * M k) * B := by rw [Finset.sum_mul]
      _ ≤ A * B := by
          refine mul_le_mul_of_nonneg_right ?_ hB
          exact Finset.single_le_sum (f := fun i => ∑ k ∈ Finset.range (i + 1), (i.choose k : ℝ) * M k)
            (fun i _ => Finset.sum_nonneg fun k _ => mul_nonneg (by positivity) (hM0 k))
            (Finset.mem_range.2 (by omega))

/-- The reflected test function `x ↦ φ(-x)`. -/
noncomputable def reflT (φ : Test E) : Test E := flipT 0 φ

lemma shiftT_eq (x : E) (φ : Test E) : shiftT x φ = flipT (-x) (reflT φ) := by
  ext y
  simp [reflT]; congr 1; abel

lemma isCompact_sub_dsupport (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) {K : Set E}
    (hK : IsCompact K) : IsCompact (K - Distribution.dsupport S) := by
  rw [← Set.image2_sub, ← Set.image_prod]
  exact (hK.prod hS).image continuous_sub

lemma smear_support (S : Dist E) {K : Set E} (φ : Test E) (hφ : tsupport φ ⊆ K) (x : E)
    (hx : x ∉ K - Distribution.dsupport S) : S (shiftT x φ) = 0 := by
  refine vanish_of_disjoint S _ fun y hy hyS => hx ?_
  have h1 : tsupport (shiftT x φ) ⊆ (fun y => x + y) ⁻¹' tsupport φ :=
    closure_minimal (fun z hz => subset_tsupport _ (show φ (x + z) ≠ 0 from hz))
      ((isClosed_tsupport _).preimage (by fun_prop))
  exact ⟨x + y, hφ (h1 hy), y, hyS, by simp⟩

/-- For `S` with compact support, the test function `x ↦ ⟨S, φ(x + ·)⟩`. -/
noncomputable def smear (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) (φ : Test E) :
    Test E := by
  refine ⟨fun x => S (shiftT x φ), ?_, ?_, subset_univ _⟩
  · have h : (fun x => S (shiftT x φ)) = fun x => convFn S (reflT φ) (-x) :=
      funext fun x => by rw [shiftT_eq]; rfl
    rw [h]
    exact (contDiff_convFn S _).comp contDiff_neg
  · exact HasCompactSupport.intro (isCompact_sub_dsupport S hS φ.hasCompactSupport.isCompact)
      fun x hx => smear_support S φ le_rfl x hx

lemma smear_apply (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) (φ : Test E) (x : E) :
    smear S hS φ x = S (shiftT x φ) := rfl

lemma lineDeriv_smear (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) (φ : Test E) (v : E) :
    ∂_{v} (smear S hS φ) = smear S hS (∂_{v} φ) := by
  ext x
  have h : ((smear S hS φ : Test E) : E → ℝ) = fun x => convFn S (reflT φ) (-x) :=
    funext fun x => by rw [smear_apply, shiftT_eq]; rfl
  obtain ⟨L, hL, hLv⟩ := hasFDerivAt_convFn S (reflT φ) (-x)
  have h1 : HasFDerivAt (fun x : E => -x) (-ContinuousLinearMap.id ℝ E) x :=
    (hasFDerivAt_id x).neg
  have h2 := hL.comp x h1
  rw [Distributions.lineDeriv_testFunction_apply, h, smear_apply]
  refine (congrArg (fun L : E →L[ℝ] ℝ => L v) h2.fderiv).trans ?_
  have h3 : (L.comp (-ContinuousLinearMap.id ℝ E)) v = -L v := by simp
  refine h3.trans ?_
  rw [hLv, reflT, lineDeriv_flipT, convFn, shiftT_eq, reflT, ← map_neg]
  congr 1
  ext y; simp

lemma norm_iteratedFDeriv_lineDeriv_le (φ : Test E) (i : ℕ) (v z : E) :
    ‖iteratedFDeriv ℝ i (∂_{v} φ : Test E) z‖ ≤ ‖iteratedFDeriv ℝ (i + 1) φ z‖ * ‖v‖ := by
  rw [← fderiv_iteratedFDeriv_apply, ← norm_fderiv_iteratedFDeriv]
  exact ContinuousLinearMap.le_opNorm _ _

lemma norm_iteratedFDeriv_iteratedLineDeriv_le {n : ℕ} (φ : Test E) (j : ℕ) (m : Fin n → E)
    (z : E) : ‖iteratedFDeriv ℝ j (∂^{m} φ : Test E) z‖ ≤
      ‖iteratedFDeriv ℝ (j + n) φ z‖ * ∏ i, ‖m i‖ := by
  induction n generalizing j with
  | zero => simp
  | succ n ih =>
    rw [iteratedLineDerivOp_succ_left, Fin.prod_univ_succ]
    refine (norm_iteratedFDeriv_lineDeriv_le _ j (m 0) z).trans ?_
    calc _ ≤ ‖iteratedFDeriv ℝ (j + 1 + n) φ z‖ * (∏ i, ‖Fin.tail m i‖) * ‖m 0‖ := by
          gcongr; exact ih (j + 1) _
      _ = _ := by rw [show j + 1 + n = j + (n + 1) by omega]; simp only [Fin.tail]; ring

lemma iteratedLineDeriv_smear (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) (φ : Test E)
    {n : ℕ} (m : Fin n → E) : ∂^{m} (smear S hS φ) = smear S hS (∂^{m} φ) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [iteratedLineDerivOp_succ_left, iteratedLineDerivOp_succ_left, ih, lineDeriv_smear]

/-- `φ ↦ (x ↦ ⟨S, φ(x + ·)⟩)` is continuous on the space of test functions. -/
noncomputable def smearCLM (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) :
    Test E →L[ℝ] Test E :=
  TestFunction.mkCLM ℝ (smear S hS)
    (fun f g => by ext x; rw [add_apply, smear_apply, smear_apply, smear_apply, ← map_add]; rfl)
    (fun c f => by ext x; rw [smul_apply, smear_apply, smear_apply, ← map_smul]; rfl)
    (by
      intro K hK
      let K' : Compacts E := ⟨(K : Set E) - Distribution.dsupport S,
        isCompact_sub_dsupport S hS K.isCompact⟩
      let Ψ : 𝓓_{K}(E, ℝ) →ₗ[ℝ] 𝓓_{K'}(E, ℝ) :=
        { toFun := fun f => ⟨smear S hS (TestFunction.ofSupportedIn hK f),
            (smear S hS _).contDiff, fun x hx => smear_support S _ f.tsupport_subset x hx⟩
          map_add' := fun f g => by
            ext x
            change S _ = S _ + S _
            rw [← map_add]; rfl
          map_smul' := fun c f => by
            ext x
            change S _ = c • S _
            rw [← map_smul]; rfl }
      have hΨ : Continuous Ψ := by
        refine WithSeminorms.continuous_of_isBounded
          (ContDiffMapSupportedIn.withSeminorms ℝ E ℝ ⊤ K)
          (ContDiffMapSupportedIn.withSeminorms ℝ E ℝ ⊤ K') Ψ fun i => ?_
        obtain ⟨C, hC, N, hN⟩ := exists_bound_global S hS
        refine ⟨Finset.range (N + i + 1), ⟨C, hC⟩, fun f => ?_⟩
        set B := (Finset.range (N + i + 1)).sup (ContDiffMapSupportedIn.seminorm ℝ E ℝ ⊤ K) f with hB
        have hB0 : 0 ≤ B := apply_nonneg _ _
        change (ContDiffMapSupportedIn.seminorm ℝ E ℝ ⊤ K' i) (Ψ f) ≤ C * B
        refine (ContDiffMapSupportedIn.seminorm_top_le_iff ℝ (by positivity) i _).2 fun x _ => ?_
        refine ContinuousMultilinearMap.opNorm_le_bound (by positivity) fun m => ?_
        set φ : Test E := TestFunction.ofSupportedIn hK f with hφ
        have h1 : iteratedFDeriv ℝ i (Ψ f) x m = S (shiftT x (∂^{m} φ)) := by
          change iteratedFDeriv ℝ i (smear S hS φ) x m = _
          rw [← Distributions.iteratedLineDeriv_testFunction_apply, iteratedLineDeriv_smear,
            smear_apply]
        rw [h1, Real.norm_eq_abs, mul_assoc]
        refine hN _ _ (by positivity) fun j hj y => ?_
        have h2 : ((shiftT x (∂^{m} φ) : Test E) : E → ℝ) =
            fun y => (∂^{m} φ : Test E) (y + x) := funext fun y => by rw [shiftT_apply, add_comm]
        rw [h2, iteratedFDeriv_comp_add_right]
        refine (norm_iteratedFDeriv_iteratedLineDeriv_le φ j m _).trans ?_
        gcongr
        refine le_trans (ContDiffMapSupportedIn.norm_iteratedFDeriv_apply_le_seminorm_top ℝ (f := f)) ?_
        exact Seminorm.le_finset_sup_apply (Finset.mem_range.2 (by omega))
      exact (TestFunction.continuous_ofSupportedIn (subset_univ _)).comp hΨ)

/-- Entry 127: the **convolution `T * S` of two distributions**, `S` with compact support:
`⟨T * S, φ⟩ = ⟨T_x, ⟨S_y, φ(x + y)⟩⟩`. -/
noncomputable def convDist (T S : Dist E) (hS : IsCompact (Distribution.dsupport S)) : Dist E :=
  (T : Test E →L[ℝ] ℝ) ∘L smearCLM S hS

theorem convDist_apply (T S : Dist E) (hS : IsCompact (Distribution.dsupport S)) (φ : Test E) :
    convDist T S hS φ = T (smear S hS φ) := rfl

/-- The convolution `S * φ` is a test function when `S` has compact support. -/
noncomputable def convTest (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) (φ : Test E) :
    Test E := reflT (smear S hS (reflT φ))

theorem convTest_eq (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) (φ : Test E) :
    (convTest S hS φ : E → ℝ) = convFn S φ := by
  funext x
  rw [convTest, reflT, flipT_apply, smear_apply, convFn, shiftT_eq]
  congr 1
  ext y; simp [reflT]

/-- Entry 127, **associativity**: `(T * S) * φ = T * (S * φ)` for every test function `φ`. -/
theorem convDist_convFn (T S : Dist E) (hS : IsCompact (Distribution.dsupport S)) (φ : Test E) :
    convFn (convDist T S hS) φ = convFn T (convTest S hS φ) := by
  funext x
  rw [convFn, convDist_apply, convFn]
  congr 1
  ext z
  rw [smear_apply, flipT_apply, convTest_eq, convFn]
  congr 1
  ext y
  simp only [shiftT_apply, flipT_apply]
  congr 1; abel

/-- The support of `δ₀` is compact. -/
lemma isCompact_dsupport_delta : IsCompact (Distribution.dsupport (Distribution.delta 0 : Dist E)) := by
  rw [Distribution.dsupport_delta 0 trivial]; exact isCompact_singleton

/-- Entry 127: **`T * δ₀ = T`** for every distribution `T`. -/
theorem convDist_delta (T : Dist E) :
    convDist T (Distribution.delta 0) isCompact_dsupport_delta = T := by
  ext φ
  rw [convDist_apply]
  congr 1
  ext x
  rw [smear_apply, Distribution.delta_apply, shiftT_apply, add_zero]

/-- Entry 127: **`δ₀ * S = S`** for every distribution `S` with compact support. -/
theorem delta_convDist (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) :
    convDist (Distribution.delta 0) S hS = S := by
  ext φ
  rw [convDist_apply, Distribution.delta_apply, smear_apply]
  congr 1
  ext x
  rw [shiftT_apply, zero_add]

/-- Entry 127, **derivatives**: `∂ᵥ(T * S) = (∂ᵥT) * S`. -/
theorem lineDeriv_convDist_left (T S : Dist E) (hS : IsCompact (Distribution.dsupport S)) (v : E) :
    ∂_{v} (convDist T S hS) = convDist (∂_{v} T) S hS := by
  ext φ
  rw [Distribution.lineDerivOp_apply_apply, convDist_apply, convDist_apply,
    Distribution.lineDerivOp_apply_apply, lineDeriv_smear]
  exact congrArg T (map_neg (smearCLM S hS) _)

lemma isCompact_dsupport_lineDeriv (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) (v : E) :
    IsCompact (Distribution.dsupport (∂_{v} S : Dist E)) :=
  hS.of_isClosed_subset Distribution.isClosed_dsupport (Distribution.dsupport_lineDerivOp_subset v)

/-- Entry 127, **derivatives**: `∂ᵥ(T * S) = T * ∂ᵥS`. -/
theorem lineDeriv_convDist_right (T S : Dist E) (hS : IsCompact (Distribution.dsupport S)) (v : E) :
    ∂_{v} (convDist T S hS) =
      convDist T (∂_{v} S) (isCompact_dsupport_lineDeriv S hS v) := by
  ext φ
  rw [Distribution.lineDerivOp_apply_apply, convDist_apply, convDist_apply]
  congr 1
  ext x
  rw [smear_apply, smear_apply, Distribution.lineDerivOp_apply_apply, lineDeriv_shiftT]
  congr 1

end Undergrad.DistConv
