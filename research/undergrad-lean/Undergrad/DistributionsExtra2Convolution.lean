import Mathlib
import Undergrad.DistributionsExtraConvolution

/-!
# Commutativity and support of the convolution of distributions

Entry 127 of the undergraduate list: `T * S = S * T` for distributions of compact support, and
`supp (T * S) ⊆ supp T + supp S`.
-/

open MeasureTheory Filter Topology Set TopologicalSpace Metric
open Function (support)
open scoped Distributions ContDiff NNReal Pointwise BoundedContinuousFunction
open LineDeriv

set_option linter.unusedSectionVars false
set_option synthInstance.maxHeartbeats 400000

namespace Undergrad.DistConv

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

/-! ### Support -/

/-- Entry 127: **`supp (T * S) ⊆ supp T + supp S`**, for `S` with compact support. -/
theorem dsupport_convDist_subset (T S : Dist E) (hS : IsCompact (Distribution.dsupport S)) :
    Distribution.dsupport (convDist T S hS) ⊆
      Distribution.dsupport T + Distribution.dsupport S := by
  have hcl : IsClosed (Distribution.dsupport T + Distribution.dsupport S) :=
    (Distribution.isClosed_dsupport (f := T)).add_right_of_isCompact hS
  intro x hx
  refine (Distribution.mem_dsupport_iff _).1 hx _ (fun φ hφ => ?_) hcl
  rw [convDist_apply]
  refine vanish_of_disjoint T _ fun y hy hyT => ?_
  have h1 : tsupport (smear S hS φ) ⊆ tsupport φ - Distribution.dsupport S := by
    refine closure_minimal (fun z hz => ?_)
      (isCompact_sub_dsupport S hS φ.hasCompactSupport.isCompact).isClosed
    by_contra hcon
    exact hz (smear_support S φ le_rfl z hcon)
  obtain ⟨p, hp, s, hs, rfl⟩ := h1 hy
  exact hφ hp ⟨p - s, hyT, s, hs, by simp⟩

/-! ### Distributions and integrals -/

/-- Families of bounded continuous functions, the `i`-th with values in the `i`-linear forms. -/
def JetSp (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E] (N : ℕ) : Type _ :=
  (i : Fin (N + 1)) → E →ᵇ (E [×(i : ℕ)]→L[ℝ] ℝ)

noncomputable instance (N : ℕ) : NormedAddCommGroup (JetSp E N) := Pi.normedAddCommGroup
noncomputable instance (N : ℕ) : NormedSpace ℝ (JetSp E N) := Pi.normedSpace
instance (N : ℕ) : CompleteSpace (JetSp E N) :=
  inferInstanceAs (CompleteSpace ((i : Fin (N + 1)) → E →ᵇ (E [×(i : ℕ)]→L[ℝ] ℝ)))

/-- The `i`-th component. -/
noncomputable def JetSp.proj (N : ℕ) (i : Fin (N + 1)) :
    JetSp E N →L[ℝ] (E →ᵇ (E [×(i : ℕ)]→L[ℝ] ℝ)) :=
  LinearMap.mkContinuous ⟨⟨fun g : JetSp E N => g i, fun _ _ => rfl⟩, fun _ _ => rfl⟩ 1 fun g => by
    rw [one_mul]; exact norm_le_pi_norm g i

/-- The jet of order `N` of a test function, in a Banach space. -/
noncomputable def jet (N : ℕ) :
    Test E →ₗ[ℝ] JetSp E N where
  toFun φ i := BoundedContinuousFunction.ofNormedAddCommGroup (iteratedFDeriv ℝ i φ)
    (differentiable_iteratedFDeriv φ i).continuous
    (((differentiable_iteratedFDeriv φ i).continuous.bounded_above_of_compact_support
      (φ.hasCompactSupport.iteratedFDeriv i)).choose)
    (((differentiable_iteratedFDeriv φ i).continuous.bounded_above_of_compact_support
      (φ.hasCompactSupport.iteratedFDeriv i)).choose_spec)
  map_add' φ ψ := by
    funext i; ext1 x
    exact iteratedFDeriv_add_apply (φ.contDiff.of_le (by exact_mod_cast le_top)).contDiffAt
      (ψ.contDiff.of_le (by exact_mod_cast le_top)).contDiffAt
  map_smul' c φ := by
    funext i; ext1 x
    exact iteratedFDeriv_const_smul_apply (φ.contDiff.of_le (by exact_mod_cast le_top)).contDiffAt

lemma jet_apply (N : ℕ) (φ : Test E) (i : Fin (N + 1)) (x : E) :
    jet N φ i x = iteratedFDeriv ℝ i φ x := rfl

/-- A distribution with compact support is a continuous functional of a jet. -/
lemma exists_jet (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) :
    ∃ N : ℕ, ∃ Λ : JetSp E N →L[ℝ] ℝ,
      ∀ φ : Test E, S φ = Λ (jet N φ) := by
  obtain ⟨C, hC, N, h⟩ := exists_bound_global S hS
  have hinj : Function.Injective (jet (E := E) N) := fun φ ψ hφ => by
    ext x
    exact congrArg (fun g : JetSp E N => g ⟨0, by omega⟩ x fun i => Fin.elim0 i) hφ
  let e := LinearEquiv.ofInjective (jet (E := E) N) hinj
  let f : LinearMap.range (jet (E := E) N) →ₗ[ℝ] ℝ :=
    { toFun := fun z => S (e.symm z)
      map_add' := fun a b => by rw [map_add, map_add]
      map_smul' := fun a b => by rw [map_smul, map_smul]; rfl }
  have hf : ∀ z, ‖f z‖ ≤ C * ‖z‖ := fun z => by
    obtain ⟨φ, rfl⟩ := e.surjective z
    change |S (e.symm (e φ))| ≤ _
    rw [e.symm_apply_apply]
    refine h φ _ (norm_nonneg _) fun i hi y => ?_
    have h1 := (jet N φ ⟨i, by omega⟩).norm_coe_le_norm y
    exact h1.trans (norm_le_pi_norm (jet N φ) ⟨i, by omega⟩)
  obtain ⟨Λ, hΛ, -⟩ := exists_extension_norm_eq _ (f.mkContinuous C hf)
  refine ⟨N, Λ, fun φ => ?_⟩
  have h1 := hΛ (e φ)
  have h2 : (f.mkContinuous C hf) (e φ) = S φ := by
    change S (e.symm (e φ)) = _
    rw [e.symm_apply_apply]
  exact (h1.trans h2).symm

variable [MeasurableSpace E] [BorelSpace E] (μ : Measure E) [μ.IsAddHaarMeasure]

/-- The distribution with density a test function. -/
noncomputable def ofTest (a : Test E) : Dist E := Distribution.ofFun ⊤ a μ ⊤

lemma ofTest_apply (a φ : Test E) : ofTest μ a φ = ∫ x, φ x * a x ∂μ :=
  Distribution.ofFun_apply ((a.contDiff.continuous.locallyIntegrable (μ := μ)).locallyIntegrableOn _)

lemma isCompact_dsupport_ofTest (a : Test E) :
    IsCompact (Distribution.dsupport (ofTest μ a)) := by
  refine a.hasCompactSupport.isCompact.of_isClosed_subset Distribution.isClosed_dsupport
    fun x hx => (Distribution.mem_dsupport_iff _).1 hx _ (fun φ hφ => ?_) (isClosed_tsupport _)
  rw [ofTest_apply]
  refine integral_eq_zero_of_ae (ae_of_all _ fun y => ?_)
  by_cases hy : y ∈ tsupport a
  · have : φ y = 0 := image_eq_zero_of_notMem_tsupport fun h => hφ h hy
    simp [this]
  · simp [image_eq_zero_of_notMem_tsupport hy]

lemma continuous_jet_shift (N : ℕ) (φ : Test E) : Continuous fun x => jet N (shiftT x φ) := by
  refine continuous_pi fun i => Metric.continuous_iff.2 fun x ε hε => ?_
  obtain ⟨δ, hδ, h⟩ := unif_of_compact (differentiable_iteratedFDeriv φ i).continuous
    (φ.hasCompactSupport.iteratedFDeriv i) (half_pos hε)
  refine ⟨δ, hδ, fun x' hx' => lt_of_le_of_lt ?_ (half_lt_self hε)⟩
  refine (BoundedContinuousFunction.dist_le (half_pos hε).le).2 fun y => ?_
  have e : ∀ z, iteratedFDeriv ℝ i (shiftT z φ) y = iteratedFDeriv ℝ i φ (z + y) := fun z => by
    have h1 : ((shiftT z φ : Test E) : E → ℝ) = fun y => φ (y + z) :=
      funext fun y => by rw [shiftT_apply, add_comm]
    rw [h1, iteratedFDeriv_comp_add_right]
    exact congrArg _ (add_comm y z)
  rw [dist_eq_norm, jet_apply, jet_apply, e, e]
  exact h _ _ (by simpa using hx')

/-- Entry 127, exchange of a distribution with compact support and an integral:
`⟨S_y, ∫ a(x) φ(x + y) dx⟩ = ∫ a(x) ⟨S_y, φ(x + y)⟩ dx`. -/
lemma apply_smear_ofTest (S : Dist E) (hS : IsCompact (Distribution.dsupport S)) (a φ : Test E) :
    S (smear (ofTest μ a) (isCompact_dsupport_ofTest μ a) φ) = ofTest μ a (smear S hS φ) := by
  obtain ⟨N, Λ, hΛ⟩ := exists_jet S hS
  have hc : Continuous fun x => a x • jet N (shiftT x φ) :=
    a.contDiff.continuous.smul (continuous_jet_shift N φ)
  have hs : HasCompactSupport fun x => a x • jet N (shiftT x φ) := a.hasCompactSupport.smul_right
  have hi : Integrable (fun x => a x • jet N (shiftT x φ)) μ :=
    hc.integrable_of_hasCompactSupport hs
  have h1 : jet N (smear (ofTest μ a) (isCompact_dsupport_ofTest μ a) φ) =
      ∫ x, a x • jet N (shiftT x φ) ∂μ := by
    funext i; ext y m
    let ev : JetSp E N →L[ℝ] ℝ :=
      (ContinuousMultilinearMap.apply ℝ (fun _ : Fin (i : ℕ) => E) ℝ m).comp
        ((BoundedContinuousFunction.evalCLM ℝ y).comp (JetSp.proj N i))
    have h2 : ev (∫ x, a x • jet N (shiftT x φ) ∂μ) = ∫ x, ev (a x • jet N (shiftT x φ)) ∂μ :=
      (ev.integral_comp_comm hi).symm
    change _ = ev (∫ x, a x • jet N (shiftT x φ) ∂μ)
    rw [h2, jet_apply, ← Distributions.iteratedLineDeriv_testFunction_apply, iteratedLineDeriv_smear,
      smear_apply, ofTest_apply]
    refine integral_congr_ae (ae_of_all _ fun x => ?_)
    have h3 : ((shiftT x φ : Test E) : E → ℝ) = fun y => φ (y + x) :=
      funext fun y => by rw [shiftT_apply, add_comm]
    have h4 : ev (a x • jet N (shiftT x φ)) =
        a x * iteratedFDeriv ℝ i (shiftT x φ) y m := by
      rw [map_smul]; rfl
    simp only [h4, shiftT_apply]
    rw [h3, iteratedFDeriv_comp_add_right, Distributions.iteratedLineDeriv_testFunction_apply,
      mul_comm]
  rw [hΛ, h1, ← Λ.integral_comp_comm hi, ofTest_apply]
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  simp only [map_smul, ← hΛ, smear_apply, smul_eq_mul, mul_comm]

/-! ### Regularisation -/

/-- `ψ_ρ(y) = ∫ ρ(x) ψ(y + x) dx`. -/
noncomputable def moll (ρ ψ : Test E) : Test E :=
  smear (ofTest μ ρ) (isCompact_dsupport_ofTest μ ρ) ψ

lemma moll_apply (ρ ψ : Test E) (y : E) : moll μ ρ ψ y = ∫ x, ψ (y + x) * ρ x ∂μ := by
  rw [moll, smear_apply, ofTest_apply]; rfl

lemma moll_shiftT (ρ ψ : Test E) (x : E) : moll μ ρ (shiftT x ψ) = shiftT x (moll μ ρ ψ) := by
  ext y
  rw [shiftT_apply, moll_apply, moll_apply]
  simp only [shiftT_apply, add_assoc]

/-- The regularisation of `T` by `ρ` is a function, and it is dual to `moll ρ`. -/
lemma apply_moll (T : Dist E) (hT : IsCompact (Distribution.dsupport T)) (ρ ψ : Test E) :
    ofTest μ (convTest T hT ρ) ψ = T (moll μ ρ ψ) := by
  have h := apply_smear_ofTest μ T hT (reflT ψ) (reflT ρ)
  have e1 : smear (ofTest μ (reflT ψ)) (isCompact_dsupport_ofTest μ (reflT ψ)) (reflT ρ) =
      moll μ ρ ψ := by
    ext y
    rw [smear_apply, ofTest_apply, moll_apply, ← integral_sub_left_eq_self _ μ (-y)]
    refine integral_congr_ae (ae_of_all _ fun x => ?_)
    simp only [shiftT_apply, reflT, flipT_apply]
    rw [mul_comm]; congr 2 <;> abel
  rw [e1] at h
  rw [h, ofTest_apply, ofTest_apply, ← integral_neg_eq_self]
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  have e2 : convTest T hT ρ (-x) = smear T hT (reflT ρ) x := by
    rw [convTest, reflT, flipT_apply, zero_sub, neg_neg]
  simp only [e2, reflT, flipT_apply, zero_sub]
  rw [mul_comm]

/-- Regularisation by a bump of small support converges, tested against a distribution. -/
lemma exists_moll_close (U : Dist E) (φ : Test E) {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ ρ : Test E, (∀ x, 0 ≤ ρ x) → ∫ x, ρ x ∂μ = 1 → support ρ ⊆ ball 0 δ →
      |U (moll μ ρ φ) - U φ| ≤ ε := by
  have hK : IsCompact (tsupport φ - closedBall (0 : E) 1) := by
    rw [← Set.image2_sub, ← Set.image_prod]
    exact (φ.hasCompactSupport.isCompact.prod (isCompact_closedBall 0 1)).image continuous_sub
  obtain ⟨C, hC, N, hN⟩ := exists_bound U hK
  have hη : 0 < ε / (C + 1) := by positivity
  choose δ hδ hu using fun i : ℕ => unif_of_compact (differentiable_iteratedFDeriv φ i).continuous
    (φ.hasCompactSupport.iteratedFDeriv i) hη
  obtain ⟨d, hd, hdi⟩ : ∃ d > 0, ∀ i ∈ Finset.range (N + 1), d ≤ δ i := by
    refine ⟨(Finset.range (N + 1)).inf' ⟨0, by simp⟩ δ, ?_, fun i hi => Finset.inf'_le _ hi⟩
    exact (Finset.lt_inf'_iff _).2 fun i _ => hδ i
  refine ⟨min d 1, by positivity, fun ρ h0 h1 hs => ?_⟩
  rw [← map_sub]
  have hρi : Integrable ρ μ :=
    ρ.contDiff.continuous.integrable_of_hasCompactSupport ρ.hasCompactSupport
  have hsmall : ∀ x, ρ x ≠ 0 → ‖x‖ < min d 1 := fun x hx => mem_ball_zero_iff.1 (hs hx)
  have hsupp : tsupport (moll μ ρ φ - φ : Test E) ⊆ tsupport φ - closedBall (0 : E) 1 := by
    refine closure_minimal (fun y hy => ?_) hK.isClosed
    by_contra hcon
    have h2 : ∀ x, ρ x ≠ 0 ∨ x = 0 → φ (y + x) = 0 := fun x hx =>
      image_eq_zero_of_notMem_tsupport fun h => hcon ⟨y + x, h, x, by
        rw [mem_closedBall_zero_iff]
        rcases hx with hx | rfl
        · exact (hsmall x hx).le.trans (min_le_right _ _)
        · simp, by simp⟩
    refine hy ?_
    have h3 : φ y = 0 := by simpa using h2 0 (Or.inr rfl)
    rw [sub_apply, h3, moll_apply, sub_zero]
    refine integral_eq_zero_of_ae (ae_of_all _ fun x => ?_)
    by_cases hx : ρ x = 0
    · simp [hx]
    · simp [h2 x (Or.inl hx)]
  refine (hN _ hsupp (ε / (C + 1)) hη.le fun i hi y => ?_).trans ?_
  · refine ContinuousMultilinearMap.opNorm_le_bound hη.le fun m => ?_
    have e : iteratedFDeriv ℝ i (moll μ ρ φ - φ : Test E) y m =
        ∫ x, (iteratedFDeriv ℝ i φ (y + x) m - iteratedFDeriv ℝ i φ y m) * ρ x ∂μ := by
      have h2 : iteratedFDeriv ℝ i (moll μ ρ φ - φ : Test E) y =
          iteratedFDeriv ℝ i (moll μ ρ φ) y - iteratedFDeriv ℝ i φ y :=
        iteratedFDeriv_sub_apply
          ((moll μ ρ φ).contDiff.of_le (by exact_mod_cast le_top)).contDiffAt
          (φ.contDiff.of_le (by exact_mod_cast le_top)).contDiffAt
      have hcm : Continuous fun x => iteratedFDeriv ℝ i φ (y + x) m := by
        have := (differentiable_iteratedFDeriv φ i).continuous
        have h4 : Continuous fun z => iteratedFDeriv ℝ i φ z m :=
          (ContinuousMultilinearMap.apply ℝ (fun _ : Fin i => E) ℝ m).continuous.comp this
        exact h4.comp (by fun_prop)
      have hi1 : Integrable (fun x => iteratedFDeriv ℝ i φ (y + x) m * ρ x) μ :=
        (hcm.mul ρ.contDiff.continuous).integrable_of_hasCompactSupport
          ρ.hasCompactSupport.mul_left
      simp only [sub_mul]
      rw [integral_sub hi1 (hρi.const_mul _), integral_const_mul, h1, mul_one, h2, sub_apply,
        ← Distributions.iteratedLineDeriv_testFunction_apply m (moll μ ρ φ), moll,
        iteratedLineDeriv_smear, smear_apply, ofTest_apply]
      simp only [shiftT_apply, Distributions.iteratedLineDeriv_testFunction_apply]
    rw [e]
    have hb : ∀ x, ‖(iteratedFDeriv ℝ i φ (y + x) m - iteratedFDeriv ℝ i φ y m) * ρ x‖ ≤
        (ε / (C + 1) * ∏ j, ‖m j‖) * ρ x := fun x => by
      by_cases hx : ρ x = 0
      · simp [hx]
      rw [norm_mul, Real.norm_of_nonneg (h0 x)]
      refine mul_le_mul_of_nonneg_right ?_ (h0 x)
      have h2 := hu i (y + x) y (by
        rw [dist_eq_norm, add_sub_cancel_left]
        exact (hsmall x hx).trans_le ((min_le_left _ _).trans
          (hdi i (Finset.mem_range.2 (by omega)))))
      have h3 := ContinuousMultilinearMap.le_opNorm
        (iteratedFDeriv ℝ i φ (y + x) - iteratedFDeriv ℝ i φ y) m
      exact h3.trans (mul_le_mul_of_nonneg_right h2 (by positivity))
    refine (norm_integral_le_of_norm_le (hρi.const_mul _) (ae_of_all _ hb)).trans_eq ?_
    rw [integral_const_mul, h1, mul_one]
  · rw [← mul_div_assoc, div_le_iff₀ (by positivity)]; nlinarith

lemma exists_bump {δ : ℝ} (hδ : 0 < δ) : ∃ ρ : Test E, (∀ x, 0 ≤ ρ x) ∧ ∫ x, ρ x ∂μ = 1 ∧
    support ρ ⊆ ball 0 δ := by
  let b : ContDiffBump (0 : E) := ⟨δ / 2, δ, half_pos hδ, half_lt_self hδ⟩
  exact ⟨⟨b.normed μ, b.contDiff_normed, b.hasCompactSupport_normed, subset_univ _⟩,
    b.nonneg_normed, b.integral_normed, b.support_normed_eq.subset⟩

omit [MeasurableSpace E] [BorelSpace E] in
/-- Entry 127: **the convolution of two distributions with compact support is commutative**,
`T * S = S * T`. Equivalently, `⟨T_x, ⟨S_y, φ(x + y)⟩⟩ = ⟨S_y, ⟨T_x, φ(x + y)⟩⟩`. -/
theorem convDist_comm (T S : Dist E) (hT : IsCompact (Distribution.dsupport T))
    (hS : IsCompact (Distribution.dsupport S)) : convDist T S hS = convDist S T hT := by
  let _ : MeasurableSpace E := borel E
  have : BorelSpace E := ⟨rfl⟩
  let μ : Measure E := Measure.addHaar
  ext φ
  refine eq_of_abs_sub_le_all fun ε hε => ?_
  obtain ⟨d, hd, h1⟩ := exists_moll_close μ T (smear S hS φ) (half_pos hε)
  obtain ⟨d', hd', h2⟩ := exists_moll_close μ (convDist S T hT) φ (half_pos hε)
  obtain ⟨ρ, r0, r1, rs⟩ := exists_bump μ (lt_min hd hd')
  have h1 := h1 ρ r0 r1 (rs.trans (ball_subset_ball (min_le_left _ _)))
  have h2 := h2 ρ r0 r1 (rs.trans (ball_subset_ball (min_le_right _ _)))
  have key : T (moll μ ρ (smear S hS φ)) = convDist S T hT (moll μ ρ φ) := by
    rw [← apply_moll μ T hT, ← apply_smear_ofTest μ S hS, convDist_apply]
    congr 1
    ext y
    rw [smear_apply, apply_moll, moll_shiftT, smear_apply]
  rw [convDist_apply T S]
  rw [key] at h1
  have := abs_sub_le (T (smear S hS φ)) (convDist S T hT (moll μ ρ φ)) (convDist S T hT φ)
  rw [abs_sub_comm (T (smear S hS φ)) (convDist S T hT (moll μ ρ φ))] at this
  linarith

end Undergrad.DistConv
