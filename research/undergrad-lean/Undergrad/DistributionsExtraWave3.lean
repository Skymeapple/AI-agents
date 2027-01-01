import Mathlib
import Undergrad.DistributionsWave
import Undergrad.DistributionsLaplace

/-!
# The wave equation in three space dimensions

Entry 133 of the undergraduate list: Kirchhoff's formula gives the unique classical solution of the
Cauchy problem. The equation for spherical means is derived from the rotation invariance of the
surface measure.
-/

open MeasureTheory Filter Topology Set Metric Module
open scoped ContDiff Pointwise
open InnerProductSpace Laplacian

set_option linter.unusedSectionVars false

namespace Undergrad.Wave3

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- The surface measure of the unit sphere. -/
noncomputable abbrev surf (E : Type*) [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] : Measure (sphere (0 : E) 1) :=
  (volume : Measure E).toSphere

/-! ### Integrals over the sphere with parameters -/

section Param

variable {P : Type*} [NormedAddCommGroup P] [NormedSpace ℝ P] [FiniteDimensional ℝ P]

lemma integrable_sphere {h : sphere (0 : E) 1 → ℝ} (hh : Continuous h) : Integrable h (surf E) :=
  hh.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace h)

lemma continuous_sphInt {G : P × E → ℝ} (hG : Continuous G) :
    Continuous fun p : P => ∫ ξ : sphere (0 : E) 1, G (p, ξ) ∂(surf E) := by
  have h : Continuous (Function.uncurry fun (p : P) (ξ : sphere (0 : E) 1) => G (p, (ξ : E))) := by
    change Continuous fun q : P × sphere (0 : E) 1 => G (q.1, (q.2 : E))
    fun_prop
  have := continuous_parametric_integral_of_continuous (μ := surf E) h
    (s := (univ : Set (sphere (0 : E) 1))) isCompact_univ
  simpa using this

lemma hasFDerivAt_sphInt {G : P × E → ℝ} (hG : ContDiff ℝ 1 G) (p : P) :
    HasFDerivAt (fun p : P => ∫ ξ : sphere (0 : E) 1, G (p, ξ) ∂(surf E))
      (∫ ξ : sphere (0 : E) 1, (fderiv ℝ G (p, ξ)).comp (ContinuousLinearMap.inl ℝ P E) ∂(surf E))
      p := by
  have hc : Continuous fun q : P × sphere (0 : E) 1 =>
      (fderiv ℝ G (q.1, (q.2 : E))).comp (ContinuousLinearMap.inl ℝ P E) := by
    have h1 : Continuous fun q : P × sphere (0 : E) 1 => fderiv ℝ G (q.1, (q.2 : E)) :=
      (hG.continuous_fderiv (by simp)).comp (by fun_prop)
    exact h1.clm_comp continuous_const
  obtain ⟨M, hM⟩ := ((isCompact_closedBall p 1).prod
    (isCompact_univ : IsCompact (univ : Set (sphere (0 : E) 1)))).exists_bound_of_continuousOn
      hc.continuousOn
  refine hasFDerivAt_integral_of_dominated_of_fderiv_le (bound := fun _ => M) (𝕜 := ℝ)
    (F' := fun p (ξ : sphere (0 : E) 1) =>
      (fderiv ℝ G (p, ξ)).comp (ContinuousLinearMap.inl ℝ P E)) (s := closedBall p 1)
    (closedBall_mem_nhds p one_pos) ?_ ?_ ?_ ?_ ?_ ?_
  · exact .of_forall fun q => (hG.continuous.comp (by fun_prop :
      Continuous fun ξ : sphere (0 : E) 1 => (q, (ξ : E)))).aestronglyMeasurable
  · exact integrable_sphere (hG.continuous.comp (by fun_prop))
  · exact (hc.comp (by fun_prop : Continuous fun ξ : sphere (0 : E) 1 => (p, ξ))).aestronglyMeasurable
  · exact ae_of_all _ fun ξ q hq => hM (q, ξ) ⟨hq, mem_univ _⟩
  · exact integrable_const _
  · refine ae_of_all _ fun ξ q _ => ?_
    exact ((hG.differentiable (by simp) (q, (ξ : E))).hasFDerivAt).comp q (hasFDerivAt_prodMk_left q _)

lemma fderiv_sphInt {G : P × E → ℝ} (hG : ContDiff ℝ 1 G) (p v : P) :
    fderiv ℝ (fun p : P => ∫ ξ : sphere (0 : E) 1, G (p, ξ) ∂(surf E)) p v =
      ∫ ξ : sphere (0 : E) 1, fderiv ℝ G (p, ξ) (v, 0) ∂(surf E) := by
  rw [(hasFDerivAt_sphInt hG p).fderiv, ContinuousLinearMap.integral_apply]
  · rfl
  · have h1 : Continuous fun ξ : sphere (0 : E) 1 => fderiv ℝ G (p, (ξ : E)) :=
      (hG.continuous_fderiv (by simp)).comp (by fun_prop)
    exact (h1.clm_comp continuous_const).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)

lemma contDiff_sphInt (n : ℕ) {G : P × E → ℝ} (hG : ContDiff ℝ n G) :
    ContDiff ℝ n fun p : P => ∫ ξ : sphere (0 : E) 1, G (p, ξ) ∂(surf E) := by
  induction n generalizing G with
  | zero => exact contDiff_zero.2 (continuous_sphInt hG.continuous)
  | succ n ih =>
    push_cast at hG ⊢
    have h1 : ContDiff ℝ 1 G := hG.of_le (by simp)
    refine contDiff_succ_iff_fderiv_apply.2
      ⟨fun p => (hasFDerivAt_sphInt h1 p).differentiableAt, by simp, fun v => ?_⟩
    simp only [fderiv_sphInt h1]
    exact ih ((hG.fderiv_right le_rfl).clm_apply contDiff_const)

lemma hasDerivAt_sphInt {F F' : ℝ → E → ℝ} (hF : Continuous fun q : ℝ × E => F q.1 q.2)
    (hF' : Continuous fun q : ℝ × E => F' q.1 q.2)
    (h : ∀ t, ∀ y : E, HasDerivAt (fun t => F t y) (F' t y) t) (t : ℝ) :
    HasDerivAt (fun t => ∫ ξ : sphere (0 : E) 1, F t ξ ∂(surf E))
      (∫ ξ : sphere (0 : E) 1, F' t ξ ∂(surf E)) t := by
  have hc : Continuous fun q : ℝ × sphere (0 : E) 1 => F' q.1 (q.2 : E) :=
    hF'.comp (by fun_prop : Continuous fun q : ℝ × sphere (0 : E) 1 => (q.1, (q.2 : E)))
  obtain ⟨M, hM⟩ := ((isCompact_closedBall t 1).prod
    (isCompact_univ : IsCompact (univ : Set (sphere (0 : E) 1)))).exists_bound_of_continuousOn
      hc.continuousOn
  have slice : ∀ {K : ℝ → E → ℝ}, (Continuous fun q : ℝ × E => K q.1 q.2) → ∀ s,
      Continuous fun ξ : sphere (0 : E) 1 => K s ξ := fun hK s =>
    hK.comp (by fun_prop : Continuous fun ξ : sphere (0 : E) 1 => (s, (ξ : E)))
  exact (hasDerivAt_integral_of_dominated_loc_of_deriv_le (bound := fun _ => M)
    (s := closedBall t 1) (closedBall_mem_nhds t one_pos)
    (.of_forall fun s => (slice hF s).aestronglyMeasurable) (integrable_sphere (slice hF t))
    (slice hF' t).aestronglyMeasurable (ae_of_all _ fun ξ s hs => hM (s, ξ) ⟨hs, mem_univ _⟩)
    (integrable_const _) (ae_of_all _ fun ξ s _ => h s ξ)).2

end Param

/-! ### Rotation invariance -/

/-- The surface measure is invariant under linear isometries. -/
lemma integral_rotate (R : E ≃ₗᵢ[ℝ] E) (h : E → ℝ) :
    ∫ ξ : sphere (0 : E) 1, h (R ξ) ∂(surf E) = ∫ ξ : sphere (0 : E) 1, h ξ ∂(surf E) := by
  let φ : sphere (0 : E) 1 ≃ₜ sphere (0 : E) 1 :=
    { toFun := fun ξ => ⟨R ξ, by simp⟩
      invFun := fun ξ => ⟨R.symm ξ, by simp⟩
      left_inv := fun ξ => by ext; simp
      right_inv := fun ξ => by ext; simp
      continuous_toFun := by fun_prop
      continuous_invFun := by fun_prop }
  have hφ : MeasurePreserving φ (surf E) (surf E) := by
    refine ⟨φ.measurable, Measure.ext fun s hs => ?_⟩
    rw [Measure.map_apply φ.measurable hs, Measure.toSphere_apply' _ hs,
      Measure.toSphere_apply' _ (φ.measurable hs)]
    congr 1
    have e : Ioo (0 : ℝ) 1 • ((fun ξ : sphere (0 : E) 1 => (ξ : E)) '' (φ ⁻¹' s)) =
        R ⁻¹' (Ioo (0 : ℝ) 1 • ((fun ξ : sphere (0 : E) 1 => (ξ : E)) '' s)) := by
      ext y
      simp only [Set.mem_smul, mem_image, mem_preimage]
      constructor
      · rintro ⟨a, ha, _, ⟨ξ, hξ, rfl⟩, rfl⟩
        exact ⟨a, ha, _, ⟨φ ξ, hξ, rfl⟩, by simp [φ]⟩
      · rintro ⟨a, ha, _, ⟨ξ, hξ, rfl⟩, h⟩
        refine ⟨a, ha, _, ⟨φ.symm ξ, by simpa using hξ, rfl⟩, ?_⟩
        apply R.injective
        rw [← h]; simp [φ]
    exact (congrArg volume e).trans (R.measurePreserving.measure_preimage_equiv
      (f := R.toMeasurableEquiv) _)
  exact hφ.integral_comp φ.measurableEmbedding fun ξ => h ξ

/-- The infinitesimal rotation in the plane of `a` and `b`. -/
noncomputable def skew (a b : E) : E →L[ℝ] E :=
  (innerSL ℝ a).smulRight b - (innerSL ℝ b).smulRight a

lemma skew_apply (a b y : E) : skew a b y = (inner ℝ a y : ℝ) • b - (inner ℝ b y : ℝ) • a := rfl

/-- The rotation by the angle `θ` in the plane of `a` and `b`. -/
noncomputable def rot (a b : E) (θ : ℝ) (y : E) : E :=
  y + ((Real.cos θ - 1) * inner ℝ a y - Real.sin θ * inner ℝ b y) • a +
    ((Real.cos θ - 1) * inner ℝ b y + Real.sin θ * inner ℝ a y) • b

lemma norm_rot {a b : E} (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hab : inner ℝ a b = (0 : ℝ)) (θ : ℝ)
    (y : E) : ‖rot a b θ y‖ = ‖y‖ := by
  have h : ‖rot a b θ y‖ ^ 2 = ‖y‖ ^ 2 := by
    have haa : inner ℝ a a = (1 : ℝ) := by rw [real_inner_self_eq_norm_sq, ha]; norm_num
    have hbb : inner ℝ b b = (1 : ℝ) := by rw [real_inner_self_eq_norm_sq, hb]; norm_num
    have hba : inner ℝ b a = (0 : ℝ) := by rw [real_inner_comm]; exact hab
    rw [← real_inner_self_eq_norm_sq, ← real_inner_self_eq_norm_sq, rot]
    simp only [inner_add_left, inner_add_right, inner_smul_left, inner_smul_right, haa, hbb, hab,
      hba, real_inner_comm a y, real_inner_comm b y, RCLike.conj_to_real]
    linear_combination (inner ℝ a y ^ 2 + inner ℝ b y ^ 2 : ℝ) * Real.sin_sq_add_cos_sq θ
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).1 h

lemma exists_rot {a b : E} (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hab : inner ℝ a b = (0 : ℝ)) (θ : ℝ) :
    ∃ R : E ≃ₗᵢ[ℝ] E, ∀ y, R y = rot a b θ y := by
  let L : E →ₗᵢ[ℝ] E :=
    { toFun := rot a b θ
      map_add' := fun x y => by simp only [rot, inner_add_right]; module
      map_smul' := fun c y => by simp only [rot, inner_smul_right, RingHom.id_apply]; module
      norm_map' := norm_rot ha hb hab θ }
  exact ⟨L.toLinearIsometryEquiv rfl, fun y => rfl⟩

/-- Integrals of derivatives along infinitesimal rotations vanish. -/
lemma integral_skew {a b : E} (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hab : inner ℝ a b = (0 : ℝ))
    {h : E → ℝ} (hh : ContDiff ℝ 1 h) :
    ∫ ξ : sphere (0 : E) 1, fderiv ℝ h ξ (skew a b ξ) ∂(surf E) = 0 := by
  let r' : ℝ → E → E := fun θ y =>
    (-Real.sin θ * inner ℝ a y - Real.cos θ * inner ℝ b y) • a +
      (-Real.sin θ * inner ℝ b y + Real.cos θ * inner ℝ a y) • b
  have hrot : ∀ θ y, HasDerivAt (fun θ => rot a b θ y) (r' θ y) θ := fun θ y => by
    have hc := (Real.hasDerivAt_cos θ).sub_const 1
    have hs := Real.hasDerivAt_sin θ
    have h1 := ((hc.mul_const (inner ℝ a y)).sub (hs.mul_const (inner ℝ b y))).smul_const a
    have h2 := ((hc.mul_const (inner ℝ b y)).add (hs.mul_const (inner ℝ a y))).smul_const b
    exact (h1.const_add y).add h2
  have hcr : Continuous fun q : ℝ × E => rot a b q.1 q.2 := by unfold rot; fun_prop
  have hcr' : Continuous fun q : ℝ × E => r' q.1 q.2 := by fun_prop
  have h1 := hasDerivAt_sphInt (E := E) (F := fun θ y => h (rot a b θ y))
    (F' := fun θ y => fderiv ℝ h (rot a b θ y) (r' θ y)) (hh.continuous.comp hcr)
    (((hh.continuous_fderiv (by simp)).comp hcr).clm_apply hcr')
    (fun θ y => ((hh.differentiable (by simp) _).hasFDerivAt).comp_hasDerivAt θ (hrot θ y)) 0
  have h2 : (fun θ => ∫ ξ : sphere (0 : E) 1, h (rot a b θ ξ) ∂(surf E)) =
      fun _ => ∫ ξ : sphere (0 : E) 1, h ξ ∂(surf E) := funext fun θ => by
    obtain ⟨R, hR⟩ := exists_rot ha hb hab θ
    simp only [← hR]
    exact integral_rotate R h
  rw [h2] at h1
  have h3 := h1.unique (hasDerivAt_const _ _)
  rw [← h3]
  refine integral_congr_ae (ae_of_all _ fun ξ => ?_)
  have e1 : rot a b 0 (ξ : E) = ξ := by simp [rot]
  have e2 : r' 0 (ξ : E) = skew a b ξ := by simp [r', skew_apply]; abel
  simp only [e1, e2]

/-- Trace identity behind the spherical Laplacian. -/
lemma sum_skew_bilin (e : OrthonormalBasis (Fin (finrank ℝ E)) ℝ E) (B : E →L[ℝ] E →L[ℝ] ℝ) {y : E}
    (hy : ‖y‖ = 1) :
    ∑ i, ∑ j, B (skew (e i) (e j) y) (skew (e i) (e j) y) = 2 * ∑ i, B (e i) (e i) - 2 * B y y := by
  have hn : ∑ i, (inner ℝ (e i) y : ℝ) ^ 2 = 1 := by
    have := e.sum_sq_norm_inner_right y
    simpa [hy] using this
  have hyy : B y y = ∑ i, ∑ j, (inner ℝ (e i) y * inner ℝ (e j) y : ℝ) * B (e i) (e j) := by
    conv_lhs => rw [← e.sum_repr' y]
    simp only [map_sum, map_smul, sum_apply, smul_apply, smul_eq_mul, Finset.mul_sum]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
  have hex : ∀ i j, B (skew (e i) (e j) y) (skew (e i) (e j) y) =
      (inner ℝ (e i) y : ℝ) ^ 2 * B (e j) (e j) + (inner ℝ (e j) y : ℝ) ^ 2 * B (e i) (e i) -
        (inner ℝ (e j) y * inner ℝ (e i) y : ℝ) * B (e j) (e i) -
        (inner ℝ (e i) y * inner ℝ (e j) y : ℝ) * B (e i) (e j) := fun i j => by
    simp only [skew_apply, map_sub, map_smul, sub_apply, smul_apply, smul_eq_mul]
    ring
  simp only [hex, Finset.sum_sub_distrib, Finset.sum_add_distrib]
  have s1 : ∑ i, ∑ j, (inner ℝ (e i) y : ℝ) ^ 2 * B (e j) (e j) = ∑ i, B (e i) (e i) := by
    rw [← Finset.sum_mul_sum, hn, one_mul]
  have s2 : ∑ i, ∑ j, (inner ℝ (e j) y : ℝ) ^ 2 * B (e i) (e i) = ∑ i, B (e i) (e i) := by
    rw [Finset.sum_comm, s1]
  have s3 : ∑ i, ∑ j, (inner ℝ (e j) y * inner ℝ (e i) y : ℝ) * B (e j) (e i) = B y y := by
    rw [Finset.sum_comm, hyy]
  rw [s1, s2, s3, ← hyy]
  ring

lemma sum_skew_skew (e : OrthonormalBasis (Fin (finrank ℝ E)) ℝ E) (y : E) :
    ∑ i, ∑ j, skew (e i) (e j) (skew (e i) (e j) y) = (2 - 2 * (finrank ℝ E : ℝ)) • y := by
  have hin : ∀ i j, (inner ℝ (e i) (e j) : ℝ) = if i = j then 1 else 0 :=
    orthonormal_iff_ite.1 e.orthonormal
  have hex : ∀ i j, skew (e i) (e j) (skew (e i) (e j) y) =
      (if i = j then (inner ℝ (e i) y : ℝ) • e j else 0) - (inner ℝ (e i) y : ℝ) • e i -
        (inner ℝ (e j) y : ℝ) • e j + (if i = j then (inner ℝ (e j) y : ℝ) • e i else 0) :=
      fun i j => by
    have hji : (inner ℝ (e j) (e i) : ℝ) = if i = j then 1 else 0 := by
      rw [hin]; simp only [eq_comm]
    simp only [skew_apply, inner_sub_right, inner_smul_right, hin i j, hji, hin i i, hin j j]
    split_ifs <;> simp <;> module
  simp only [hex, Finset.sum_sub_distrib, Finset.sum_add_distrib, Finset.sum_ite_eq, Finset.mem_univ,
    ite_true, Finset.sum_const, Finset.card_univ, Fintype.card_fin, ← Finset.smul_sum, e.sum_repr' y]
  simp only [← Nat.cast_smul_eq_nsmul ℝ]
  module

/-- **Spherical means**: `r ∫ (Δf - D²f(ξ,ξ))(x + rξ) dσ = (d-1) ∫ Df(x + rξ) ξ dσ`. -/
lemma radial_identity {f : E → ℝ} (hf : ContDiff ℝ 2 f) (x : E) (r : ℝ) :
    r * ∫ ξ : sphere (0 : E) 1, ((Δ f) (x + r • (ξ : E)) -
        fderiv ℝ (fderiv ℝ f) (x + r • (ξ : E)) ξ ξ) ∂(surf E) =
      (finrank ℝ E - 1) * ∫ ξ : sphere (0 : E) 1, fderiv ℝ f (x + r • (ξ : E)) ξ ∂(surf E) := by
  set e := stdOrthonormalBasis ℝ E
  have hf1 : ContDiff ℝ 1 (fderiv ℝ f) := hf.fderiv_right (by norm_num)
  have hc1 : Continuous (fderiv ℝ f) := hf1.continuous
  have hc2 : Continuous (fderiv ℝ (fderiv ℝ f)) := hf1.continuous_fderiv (by simp)
  have key : ∀ i j, ∫ ξ : sphere (0 : E) 1,
      (r * fderiv ℝ (fderiv ℝ f) (x + r • (ξ : E)) (skew (e i) (e j) ξ) (skew (e i) (e j) ξ) +
        fderiv ℝ f (x + r • (ξ : E)) (skew (e i) (e j) (skew (e i) (e j) ξ))) ∂(surf E) = 0 := by
    intro i j
    by_cases hij : i = j
    · subst hij
      have : ∀ y, skew (e i) (e i) y = 0 := fun y => by rw [skew_apply, sub_self]
      simp [this]
    · have hh : ContDiff ℝ 1 fun y : E => fderiv ℝ f (x + r • y) (skew (e i) (e j) y) :=
        (hf1.comp (by fun_prop)).clm_apply (by fun_prop)
      rw [← integral_skew (e.orthonormal.1 i) (e.orthonormal.1 j) (e.orthonormal.2 hij) hh]
      refine integral_congr_ae (ae_of_all _ fun ξ => ?_)
      have h1 : HasFDerivAt (fun y : E => x + r • y) (r • ContinuousLinearMap.id ℝ E) (ξ : E) :=
        ((hasFDerivAt_id _).const_smul r).const_add x
      have h2 := ((hf1.differentiable (by simp) (x + r • (ξ : E))).hasFDerivAt).comp (ξ : E) h1
      have h3 := h2.clm_apply ((skew (e i) (e j)).hasFDerivAt (x := (ξ : E)))
      refine Eq.symm ((congrArg (fun L : E →L[ℝ] ℝ => L (skew (e i) (e j) ξ)) h3.fderiv).trans ?_)
      simp
      ring
  have hlap : ∀ z, (Δ f) z = ∑ i, fderiv ℝ (fderiv ℝ f) z (e i) (e i) := fun z => by
    rw [Laplace.laplacian_eq_sum hf]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [fderiv_clm_apply (hf1.differentiable (by simp) z) (by fun_prop)]
    simp [e]
  have hI : ∀ i j, Integrable (fun ξ : sphere (0 : E) 1 =>
      r * fderiv ℝ (fderiv ℝ f) (x + r • (ξ : E)) (skew (e i) (e j) ξ) (skew (e i) (e j) ξ) +
        fderiv ℝ f (x + r • (ξ : E)) (skew (e i) (e j) (skew (e i) (e j) ξ))) (surf E) :=
    fun i j => integrable_sphere (by fun_prop)
  have hsum : ∫ ξ : sphere (0 : E) 1, ∑ i, ∑ j,
      (r * fderiv ℝ (fderiv ℝ f) (x + r • (ξ : E)) (skew (e i) (e j) ξ) (skew (e i) (e j) ξ) +
        fderiv ℝ f (x + r • (ξ : E)) (skew (e i) (e j) (skew (e i) (e j) ξ))) ∂(surf E) = 0 := by
    rw [integral_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => hI i j]
    refine Finset.sum_eq_zero fun i _ => ?_
    rw [integral_finsetSum _ fun j _ => hI i j]
    exact Finset.sum_eq_zero fun j _ => key i j
  have hpt : ∀ ξ : sphere (0 : E) 1, ∑ i, ∑ j,
      (r * fderiv ℝ (fderiv ℝ f) (x + r • (ξ : E)) (skew (e i) (e j) ξ) (skew (e i) (e j) ξ) +
        fderiv ℝ f (x + r • (ξ : E)) (skew (e i) (e j) (skew (e i) (e j) ξ))) =
      2 * r * ((Δ f) (x + r • (ξ : E)) - fderiv ℝ (fderiv ℝ f) (x + r • (ξ : E)) ξ ξ) +
        (2 - 2 * finrank ℝ E) * fderiv ℝ f (x + r • (ξ : E)) ξ := fun ξ => by
    have hξ : ‖(ξ : E)‖ = 1 := mem_sphere_zero_iff_norm.1 ξ.2
    simp only [Finset.sum_add_distrib, ← Finset.mul_sum, ← map_sum]
    rw [sum_skew_bilin e _ hξ, sum_skew_skew, map_smul, hlap, smul_eq_mul]
    ring
  simp only [hpt] at hsum
  have hcL : Continuous (Δ f) := Laplace.continuous_laplacian hf
  rw [integral_add (integrable_sphere (by fun_prop)) (integrable_sphere (by fun_prop)),
    integral_const_mul, integral_const_mul] at hsum
  linarith

/-- In three dimensions, `∂ₜ² (t ∫ f(x + ctξ) dσ) = c² t ∫ Δf(x + ctξ) dσ`. -/
lemma deriv_deriv_mean (hd : finrank ℝ E = 3) {f : E → ℝ} (hf : ContDiff ℝ 2 f) (c : ℝ) (x : E)
    (t : ℝ) :
    deriv (fun s => deriv (fun r => r * ∫ ξ : sphere (0 : E) 1, f (x + (c * r) • (ξ : E)) ∂(surf E))
      s) t = c ^ 2 * (t * ∫ ξ : sphere (0 : E) 1, (Δ f) (x + (c * t) • (ξ : E)) ∂(surf E)) := by
  have hf1 : ContDiff ℝ 1 (fderiv ℝ f) := hf.fderiv_right (by norm_num)
  have hc0 : Continuous f := hf.continuous
  have hc1 : Continuous (fderiv ℝ f) := hf1.continuous
  have hc2 : Continuous (fderiv ℝ (fderiv ℝ f)) := hf1.continuous_fderiv (by simp)
  have hline : ∀ (s : ℝ) (y : E), HasDerivAt (fun s : ℝ => x + (c * s) • y) (c • y) s := fun s y => by
    have := (((hasDerivAt_id s).const_mul c).smul_const y).const_add x
    simpa using this
  have d1 := hasDerivAt_sphInt (E := E) (F := fun s y => f (x + (c * s) • y))
    (F' := fun s y => c * fderiv ℝ f (x + (c * s) • y) y) (by fun_prop) (by fun_prop) fun s y => by
      have := ((hf.differentiable (by simp) (x + (c * s) • y)).hasFDerivAt).comp_hasDerivAt s
        (hline s y)
      refine this.congr_deriv ?_
      simp
  have d2 := hasDerivAt_sphInt (E := E) (F := fun s y => c * fderiv ℝ f (x + (c * s) • y) y)
    (F' := fun s y => c * (c * fderiv ℝ (fderiv ℝ f) (x + (c * s) • y) y y)) (by fun_prop)
    (by fun_prop) fun s y => by
      have h1 := ((hf1.differentiable (by simp) (x + (c * s) • y)).hasFDerivAt).comp_hasDerivAt s
        (hline s y)
      have h2 := (h1.clm_apply (hasDerivAt_const s y)).const_mul c
      simpa using h2
  have e1 : (fun s => deriv (fun r => r * ∫ ξ : sphere (0 : E) 1, f (x + (c * r) • (ξ : E))
      ∂(surf E)) s) = fun s => (∫ ξ : sphere (0 : E) 1, f (x + (c * s) • (ξ : E)) ∂(surf E)) +
        s * ∫ ξ : sphere (0 : E) 1, c * fderiv ℝ f (x + (c * s) • (ξ : E)) ξ ∂(surf E) :=
    funext fun s => by
      refine ((hasDerivAt_id s).mul (d1 s)).deriv.trans ?_
      simp
  rw [e1]
  have h3 := ((d1 t).add ((hasDerivAt_id t).mul (d2 t))).deriv
  refine h3.trans ?_
  have hr := radial_identity hf x (c * t)
  have hcL : Continuous (Δ f) := Laplace.continuous_laplacian hf
  rw [integral_sub (integrable_sphere (by fun_prop)) (integrable_sphere (by fun_prop)), hd] at hr
  simp only [integral_const_mul, id]
  push_cast at hr
  linear_combination (-c) * hr

/-! ### Solutions of the wave equation -/

/-- `u(x, t)` is a **classical solution of the wave equation** `∂²u/∂t² = c² Δu` on `E × ℝ`: it is of
class `C²` in `(x, t)` and satisfies the equation at every point. -/
def IsWaveSolution (c : ℝ) (u : E → ℝ → ℝ) : Prop :=
  ContDiff ℝ 2 (fun p : E × ℝ => u p.1 p.2) ∧
    ∀ x t, deriv (fun s => deriv (fun r => u x r) s) t = c ^ 2 * (Δ (fun y => u y t)) x

/-- Directional derivative. -/
noncomputable def D {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] (v : V) (U : V → ℝ) :
    V → ℝ := fun p => fderiv ℝ U p v

section D

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]

lemma contDiff_D {n : ℕ} {U : V → ℝ} (hU : ContDiff ℝ (n + 1) U) (v : V) : ContDiff ℝ n (D v U) :=
  (hU.fderiv_right le_rfl).clm_apply contDiff_const

lemma D_comm {U : V → ℝ} (hU : ContDiff ℝ 2 U) (v w : V) : D v (D w U) = D w (D v U) := by
  have h2 : ∀ p, DifferentiableAt ℝ (fderiv ℝ U) p :=
    (hU.fderiv_right (m := 1) (by norm_num)).differentiable (by simp)
  have key : ∀ (a b p : V), D a (D b U) p = fderiv ℝ (fderiv ℝ U) p a b := fun a b p => by
    change fderiv ℝ (fun q => fderiv ℝ U q b) p a = _
    rw [fderiv_clm_apply (h2 p) (by fun_prop)]
    simp
  funext p
  rw [key, key]
  exact (hU.contDiffAt.isSymmSndFDerivAt (by simp)) v w

lemma D_add {U W : V → ℝ} (hU : Differentiable ℝ U) (hW : Differentiable ℝ W) (v : V) :
    D v (fun p => U p + W p) = fun p => D v U p + D v W p := by
  funext p
  exact congrArg (fun L : V →L[ℝ] ℝ => L v) ((hU p).hasFDerivAt.add (hW p).hasFDerivAt).fderiv

lemma D_const_mul {U : V → ℝ} (hU : Differentiable ℝ U) (a : ℝ) (v : V) :
    D v (fun p => a * U p) = fun p => a * D v U p := by
  funext p
  exact congrArg (fun L : V →L[ℝ] ℝ => L v) ((hU p).hasFDerivAt.const_mul a).fderiv

lemma D_sum {ι : Type*} (s : Finset ι) {U : ι → V → ℝ} (hU : ∀ i, Differentiable ℝ (U i)) (v : V) :
    D v (fun p => ∑ i ∈ s, U i p) = fun p => ∑ i ∈ s, D v (U i) p := by
  funext p
  have h := HasFDerivAt.fun_sum (u := s) fun i _ => (hU i p).hasFDerivAt
  refine (congrArg (fun L : V →L[ℝ] ℝ => L v) h.fderiv).trans ?_
  simp [D]

end D

/-- The time direction. -/
abbrev τ (E : Type*) [NormedAddCommGroup E] : E × ℝ := (0, 1)

lemma deriv_slice {U : E × ℝ → ℝ} (hU : Differentiable ℝ U) (x : E) (t : ℝ) :
    deriv (fun r => U (x, r)) t = D (τ E) U (x, t) := by
  have h : HasDerivAt (fun r : ℝ => (x, r)) ((0 : E), (1 : ℝ)) t :=
    (hasDerivAt_const t x).prodMk (hasDerivAt_id t)
  exact ((hU (x, t)).hasFDerivAt.comp_hasDerivAt t h).deriv

lemma fderiv_slice {U : E × ℝ → ℝ} (hU : Differentiable ℝ U) (x v : E) (t : ℝ) :
    fderiv ℝ (fun y => U (y, t)) x v = D ((v, 0) : E × ℝ) U (x, t) := by
  have h := (hU (x, t)).hasFDerivAt.comp x (hasFDerivAt_prodMk_left x t)
  exact congrArg (fun L : E →L[ℝ] ℝ => L v) h.fderiv

/-- The basis vectors of space, as directions in space-time. -/
noncomputable abbrev ee (i : Fin (finrank ℝ E)) : E × ℝ := (stdOrthonormalBasis ℝ E i, 0)

lemma laplacian_slice {U : E × ℝ → ℝ} (hU : ContDiff ℝ 2 U) (x : E) (t : ℝ) :
    (Δ (fun y => U (y, t))) x = ∑ i, D (ee i) (D (ee i) U) (x, t) := by
  have hs : ContDiff ℝ 2 fun y : E => U (y, t) := hU.comp (by fun_prop)
  rw [Laplace.laplacian_eq_sum hs]
  refine Finset.sum_congr rfl fun i _ => ?_
  have h1 : (fun y => fderiv ℝ (fun y => U (y, t)) y (stdOrthonormalBasis ℝ E i)) =
      fun y => D (ee i) U (y, t) := funext fun y => fderiv_slice (hU.differentiable (by simp)) y _ t
  rw [h1]
  exact fderiv_slice ((contDiff_D (n := 1) (by exact_mod_cast hU) _).differentiable (by simp)) x _ t

/-- The wave equation in terms of directional derivatives in space-time. -/
lemma isWaveSolution_iff {c : ℝ} {u : E → ℝ → ℝ} {U : E × ℝ → ℝ} (hu : ∀ x t, u x t = U (x, t))
    (hU : ContDiff ℝ 2 U) : IsWaveSolution c u ↔
      D (τ E) (D (τ E) U) = fun p => c ^ 2 * ∑ i, D (ee i) (D (ee i) U) p := by
  obtain rfl : u = fun x t => U (x, t) := funext fun x => funext fun t => hu x t
  have h1 : ∀ x t, deriv (fun s => deriv (fun r => U (x, r)) s) t = D (τ E) (D (τ E) U) (x, t) :=
    fun x t => by
      simp only [deriv_slice (hU.differentiable (by simp))]
      exact deriv_slice
        ((contDiff_D (n := 1) (by exact_mod_cast hU) _).differentiable (by simp)) x t
  constructor
  · rintro ⟨-, h⟩
    funext ⟨x, t⟩
    rw [← h1, h, laplacian_slice hU]
  · intro h
    refine ⟨hU, fun x t => ?_⟩
    rw [h1, h, laplacian_slice hU]

lemma IsWaveSolution.add {c : ℝ} {u v : E → ℝ → ℝ} (hu : IsWaveSolution c u)
    (hv : IsWaveSolution c v) : IsWaveSolution c fun x t => u x t + v x t := by
  have hU := hu.1
  have hV := hv.1
  rw [isWaveSolution_iff (fun _ _ => rfl) hU] at hu
  rw [isWaveSolution_iff (fun _ _ => rfl) hV] at hv
  rw [isWaveSolution_iff (fun _ _ => rfl) (hU.add hV)]
  have d : ∀ {W : E × ℝ → ℝ}, ContDiff ℝ 2 W → ∀ v, Differentiable ℝ (D v W) := fun hW v =>
    (contDiff_D (n := 1) (by exact_mod_cast hW) v).differentiable (by simp)
  have e : ∀ a, D a (D a fun p : E × ℝ => u p.1 p.2 + v p.1 p.2) = fun p =>
      D a (D a fun p : E × ℝ => u p.1 p.2) p + D a (D a fun p : E × ℝ => v p.1 p.2) p := fun a => by
    rw [D_add (hU.differentiable (by simp)) (hV.differentiable (by simp)), D_add (d hU a) (d hV a)]
  simp only [e, hu, hv, Finset.sum_add_distrib, mul_add]

lemma IsWaveSolution.const_mul {c : ℝ} {u : E → ℝ → ℝ} (hu : IsWaveSolution c u) (a : ℝ) :
    IsWaveSolution c fun x t => a * u x t := by
  have hU := hu.1
  rw [isWaveSolution_iff (fun _ _ => rfl) hU] at hu
  rw [isWaveSolution_iff (fun _ _ => rfl) (contDiff_const.mul hU)]
  have e : ∀ v, D v (D v fun p : E × ℝ => a * u p.1 p.2) = fun p =>
      a * D v (D v fun p : E × ℝ => u p.1 p.2) p := fun v => by
    rw [D_const_mul (hU.differentiable (by simp)), D_const_mul
      ((contDiff_D (n := 1) (by exact_mod_cast hU) v).differentiable (by simp))]
  simp only [e, hu, ← Finset.mul_sum]
  funext p
  ring

/-- The time derivative of a solution of class `C³` is a solution. -/
lemma IsWaveSolution.deriv_time {c : ℝ} {u : E → ℝ → ℝ} (hu : IsWaveSolution c u)
    (h3 : ContDiff ℝ 3 fun p : E × ℝ => u p.1 p.2) :
    IsWaveSolution c fun x t => deriv (fun r => u x r) t := by
  set U : E × ℝ → ℝ := fun p => u p.1 p.2
  have hU : ContDiff ℝ 2 U := hu.1
  rw [isWaveSolution_iff (U := U) (fun _ _ => rfl) hU] at hu
  have c2 : ∀ v, ContDiff ℝ 2 (D v U) := fun v => by
    exact_mod_cast contDiff_D (n := 2) (by exact_mod_cast h3) v
  have c1 : ∀ v w, ContDiff ℝ 1 (D w (D v U)) := fun v w => by
    exact_mod_cast contDiff_D (n := 1) (by exact_mod_cast c2 v) w
  rw [isWaveSolution_iff (U := D (τ E) U)
    (fun x t => deriv_slice (hU.differentiable (by simp)) x t) (c2 _), hu]
  have hd : ∀ i, Differentiable ℝ (D (ee (E := E) i) (D (ee i) U)) := fun i =>
    (c1 _ _).differentiable (by simp)
  rw [D_const_mul (Differentiable.fun_sum fun i _ => hd i), D_sum _ hd]
  have e : ∀ i, D (τ E) (D (ee i) (D (ee i) U)) = D (ee i) (D (ee i) (D (τ E) U)) := fun i => by
    rw [D_comm (c2 _), D_comm hU (τ E)]
  simp only [e]

/-! ### Kirchhoff's formula -/

/-- The unnormalised mean `t ∫ f(x + ctω) dσ(ω)`. -/
noncomputable def sphMean (c : ℝ) (f : E → ℝ) (x : E) (t : ℝ) : ℝ :=
  t * ∫ ξ : sphere (0 : E) 1, f (x + (c * t) • (ξ : E)) ∂(surf E)

lemma contDiff_sphMean (n : ℕ) (c : ℝ) {f : E → ℝ} (hf : ContDiff ℝ n f) :
    ContDiff ℝ n fun p : E × ℝ => sphMean c f p.1 p.2 :=
  contDiff_snd.mul (contDiff_sphInt n
    (G := fun q : (E × ℝ) × E => f (q.1.1 + (c * q.1.2) • q.2)) (hf.comp (by fun_prop)))

lemma fderiv_sphMean (c : ℝ) {f : E → ℝ} (hf : ContDiff ℝ 1 f) (x v : E) (t : ℝ) :
    fderiv ℝ (fun y => sphMean c f y t) x v = sphMean c (fun y => fderiv ℝ f y v) x t := by
  have hG : ContDiff ℝ 1 fun q : E × E => f (q.1 + (c * t) • q.2) := hf.comp (by fun_prop)
  have h1 := (hasFDerivAt_sphInt hG x).const_mul t
  have h2 : fderiv ℝ (fun y => sphMean c f y t) x v =
      t * fderiv ℝ (fun y => ∫ ξ : sphere (0 : E) 1, f (y + (c * t) • (ξ : E)) ∂(surf E)) x v := by
    rw [(hasFDerivAt_sphInt hG x).fderiv]
    exact congrArg (fun L : E →L[ℝ] ℝ => L v) h1.fderiv
  rw [h2, fderiv_sphInt hG, sphMean]
  congr 1
  refine integral_congr_ae (ae_of_all _ fun ξ => ?_)
  have h3 : HasFDerivAt (fun q : E × E => q.1 + (c * t) • q.2)
      (ContinuousLinearMap.fst ℝ E E + (c * t) • ContinuousLinearMap.snd ℝ E E) (x, (ξ : E)) :=
    hasFDerivAt_fst.add (hasFDerivAt_snd.const_smul (c * t))
  have h4 := ((hf.differentiable (by simp) (x + (c * t) • (ξ : E))).hasFDerivAt).comp
    (x, (ξ : E)) h3
  refine (congrArg (fun L : E × E →L[ℝ] ℝ => L (v, 0)) h4.fderiv).trans ?_
  simp

lemma laplacian_sphMean (c : ℝ) {f : E → ℝ} (hf : ContDiff ℝ 2 f) (x : E) (t : ℝ) :
    (Δ (fun y => sphMean c f y t)) x = sphMean c (Δ f) x t := by
  have hC : ContDiff ℝ 2 fun y => sphMean c f y t := by
    have h := contDiff_sphMean 2 c (f := f) (by exact_mod_cast hf)
    exact (by exact_mod_cast h : ContDiff ℝ 2 fun p : E × ℝ => sphMean c f p.1 p.2).comp
      (f := fun y : E => (y, t)) (by fun_prop)
  rw [Laplace.laplacian_eq_sum hC]
  simp only [fderiv_sphMean c (hf.of_le one_le_two),
    fderiv_sphMean c (Laplace.contDiff_partial hf _)]
  simp only [sphMean, ← Finset.mul_sum]
  congr 1
  rw [← integral_finsetSum]
  · exact integral_congr_ae (ae_of_all _ fun ξ => (Laplace.laplacian_eq_sum hf _).symm)
  · intro i _
    have : Continuous fun y => fderiv ℝ (fun y => fderiv ℝ f y (stdOrthonormalBasis ℝ E i)) y
        (stdOrthonormalBasis ℝ E i) :=
      ((Laplace.contDiff_partial hf _).continuous_fderiv (by simp)).clm_apply continuous_const
    exact integrable_sphere (this.comp (by fun_prop :
      Continuous fun ξ : sphere (0 : E) 1 => x + (c * t) • (ξ : E)))

lemma isWaveSolution_sphMean (hd : finrank ℝ E = 3) (c : ℝ) {f : E → ℝ} (hf : ContDiff ℝ 2 f) :
    IsWaveSolution c (sphMean c f) := by
  refine ⟨by exact_mod_cast contDiff_sphMean 2 c (f := f) (by exact_mod_cast hf), fun x t => ?_⟩
  rw [laplacian_sphMean c hf]
  exact deriv_deriv_mean hd hf c x t

lemma hasDerivAt_sphMean (c : ℝ) {f : E → ℝ} (hf : ContDiff ℝ 1 f) (x : E) (t : ℝ) :
    HasDerivAt (fun t => sphMean c f x t) ((∫ ξ : sphere (0 : E) 1, f (x + (c * t) • (ξ : E))
      ∂(surf E)) + t * ∫ ξ : sphere (0 : E) 1, c * fderiv ℝ f (x + (c * t) • (ξ : E)) ξ ∂(surf E))
      t := by
  have hc0 : Continuous f := hf.continuous
  have hc1 : Continuous (fderiv ℝ f) := hf.continuous_fderiv (by simp)
  have d1 := hasDerivAt_sphInt (E := E) (F := fun s y => f (x + (c * s) • y))
    (F' := fun s y => c * fderiv ℝ f (x + (c * s) • y) y) (by fun_prop) (by fun_prop) (fun s y => by
      have hl : HasDerivAt (fun s : ℝ => x + (c * s) • y) (c • y) s := by
        have := (((hasDerivAt_id s).const_mul c).smul_const y).const_add x
        simpa using this
      have := ((hf.differentiable (by simp) (x + (c * s) • y)).hasFDerivAt).comp_hasDerivAt s hl
      refine this.congr_deriv ?_
      simp) t
  refine ((hasDerivAt_id t).mul d1).congr_deriv ?_
  simp

/-- Entry 133: **Kirchhoff's formula**, the mean over the sphere of radius `|ct|` about `x`:
`u(x, t) = σ(S²)⁻¹ ∫_{S²} (f(z) + ct Df(z)ω + t g(z)) dσ(ω)`, `z = x + ctω`. -/
noncomputable def kirchhoff (c : ℝ) (f g : E → ℝ) (x : E) (t : ℝ) : ℝ :=
  ((surf E).real univ)⁻¹ * ∫ ξ : sphere (0 : E) 1, (f (x + (c * t) • (ξ : E)) +
    c * t * fderiv ℝ f (x + (c * t) • (ξ : E)) ξ + t * g (x + (c * t) • (ξ : E))) ∂(surf E)

lemma kirchhoff_eq (c : ℝ) {f g : E → ℝ} (hf : ContDiff ℝ 1 f) (hg : Continuous g) (x : E) (t : ℝ) :
    kirchhoff c f g x t =
      ((surf E).real univ)⁻¹ * (deriv (fun r => sphMean c f x r) t + sphMean c g x t) := by
  have hc0 : Continuous f := hf.continuous
  have hc1 : Continuous (fderiv ℝ f) := hf.continuous_fderiv (by simp)
  rw [(hasDerivAt_sphMean c hf x t).deriv, kirchhoff, sphMean,
    integral_add (integrable_sphere (by fun_prop)) (integrable_sphere (by fun_prop)),
    integral_add (integrable_sphere (by fun_prop)) (integrable_sphere (by fun_prop)),
    integral_const_mul, integral_const_mul, integral_const_mul]
  ring

lemma surf_pos (hd : finrank ℝ E = 3) : 0 < (surf E).real univ := by
  have : Nontrivial E := Module.nontrivial_of_finrank_pos (R := ℝ) (by omega)
  exact ENNReal.toReal_pos (fun h => Measure.toSphere_ne_zero (μ := (volume : Measure E))
    (Measure.measure_univ_eq_zero.1 h)) (measure_ne_top _ _)

/-- Entry 133: in three space dimensions, for `f` of class `C³` and `g` of class `C²`,
**Kirchhoff's formula solves the Cauchy problem** `u_tt = c² Δu`, `u(x, 0) = f(x)`,
`u_t(x, 0) = g(x)`. -/
theorem kirchhoff_solves (hd : finrank ℝ E = 3) (c : ℝ) {f g : E → ℝ} (hf : ContDiff ℝ 3 f)
    (hg : ContDiff ℝ 2 g) :
    IsWaveSolution c (kirchhoff c f g) ∧ (∀ x, kirchhoff c f g x 0 = f x) ∧
      ∀ x, deriv (fun t => kirchhoff c f g x t) 0 = g x := by
  have hf1 : ContDiff ℝ 1 f := hf.of_le (by norm_num)
  have hf2 : ContDiff ℝ 2 f := hf.of_le (by norm_num)
  have hm := surf_pos hd
  have hk : ∀ x t, kirchhoff c f g x t =
      ((surf E).real univ)⁻¹ * (deriv (fun r => sphMean c f x r) t + sphMean c g x t) :=
    kirchhoff_eq c hf1 hg.continuous
  have sf := isWaveSolution_sphMean hd c hf2
  have sg := isWaveSolution_sphMean hd c hg
  have sf' := sf.deriv_time (by exact_mod_cast contDiff_sphMean 3 c (f := f) (by exact_mod_cast hf))
  have hk' : kirchhoff c f g = fun x t =>
      ((surf E).real univ)⁻¹ * (deriv (fun r => sphMean c f x r) t + sphMean c g x t) :=
    funext fun x => funext fun t => hk x t
  refine ⟨hk' ▸ (sf'.add sg).const_mul _, fun x => ?_, fun x => ?_⟩
  · rw [hk, (hasDerivAt_sphMean c hf1 x 0).deriv, sphMean]
    simp only [mul_zero, zero_smul, add_zero, zero_mul, integral_const, smul_eq_mul]
    rw [← mul_assoc, inv_mul_cancel₀ hm.ne', one_mul]
  · have h1 : DifferentiableAt ℝ (fun t => deriv (fun r => sphMean c f x r) t) 0 :=
      ((sf'.1.comp (f := fun t : ℝ => (x, t)) (by fun_prop)).differentiable (by simp)) 0
    have h2 := (h1.hasDerivAt.add (hasDerivAt_sphMean c (hg.of_le one_le_two) x 0)).const_mul
      ((surf E).real univ)⁻¹
    simp only [hk]
    refine h2.deriv.trans ?_
    rw [sf.2, laplacian_sphMean c hf2, sphMean]
    simp only [mul_zero, zero_smul, add_zero, zero_mul, zero_add, integral_const, smul_eq_mul]
    rw [← mul_assoc, inv_mul_cancel₀ hm.ne', one_mul]

/-- A classical solution with zero Cauchy data vanishes: its spherical means, multiplied by the
radius, solve the wave equation in one dimension. -/
theorem eq_zero_of_zero_data (hd : finrank ℝ E = 3) {c : ℝ} {w : E → ℝ → ℝ}
    (hw : IsWaveSolution c w) (h0 : ∀ x, w x 0 = 0) (h1 : ∀ x, deriv (fun t => w x t) 0 = 0)
    (x : E) (t : ℝ) : w x t = 0 := by
  obtain ⟨hC, hE⟩ := hw
  set W : E × ℝ → ℝ := fun p => w p.1 p.2 with hW
  set V : ℝ → ℝ → ℝ := fun r t => r * ∫ ξ : sphere (0 : E) 1, w (x + (1 * r) • (ξ : E)) t ∂(surf E)
    with hV
  have hCs : ∀ t, ContDiff ℝ 2 fun y => w y t := fun t =>
    hC.comp (f := fun y : E => (y, t)) (by fun_prop)
  have cD : ContDiff ℝ 1 (D (τ E) W) := by
    exact_mod_cast contDiff_D (n := 1) (by exact_mod_cast hC) (τ E)
  have cDD : Continuous (D (τ E) (D (τ E) W)) := by
    exact (cD.continuous_fderiv (by simp)).clm_apply continuous_const
  have hdt : ∀ y t, HasDerivAt (fun t => w y t) (D (τ E) W (y, t)) t := fun y t => by
    have h := ((hC.comp (f := fun t : ℝ => (y, t)) (by fun_prop)).differentiable (by simp)) t
    have := h.hasDerivAt
    rwa [show deriv (W ∘ fun t : ℝ => (y, t)) t = D (τ E) W (y, t) from
      deriv_slice (hC.differentiable (by simp)) y t] at this
  have hddt : ∀ y t, HasDerivAt (fun t => D (τ E) W (y, t)) (D (τ E) (D (τ E) W) (y, t)) t :=
    fun y t => by
      have h := ((cD.comp (f := fun t : ℝ => (y, t)) (by fun_prop)).differentiable (by simp)) t
      have := h.hasDerivAt
      rwa [show deriv (D (τ E) W ∘ fun t : ℝ => (y, t)) t = D (τ E) (D (τ E) W) (y, t) from
        deriv_slice (cD.differentiable (by simp)) y t] at this
  have v1 : ∀ r t, HasDerivAt (fun t => V r t)
      (r * ∫ ξ : sphere (0 : E) 1, D (τ E) W (x + (1 * r) • (ξ : E), t) ∂(surf E)) t := fun r t =>
    (hasDerivAt_sphInt (E := E) (F := fun t y => w (x + (1 * r) • y) t)
      (F' := fun t y => D (τ E) W (x + (1 * r) • y, t))
      (hC.continuous.comp (by fun_prop : Continuous fun q : ℝ × E => (x + (1 * r) • q.2, q.1)))
      (cD.continuous.comp (by fun_prop : Continuous fun q : ℝ × E => (x + (1 * r) • q.2, q.1)))
      (fun t y => hdt _ t) t).const_mul r
  have v2 : ∀ r t, HasDerivAt
      (fun t => r * ∫ ξ : sphere (0 : E) 1, D (τ E) W (x + (1 * r) • (ξ : E), t) ∂(surf E))
      (r * ∫ ξ : sphere (0 : E) 1, D (τ E) (D (τ E) W) (x + (1 * r) • (ξ : E), t) ∂(surf E)) t :=
    fun r t => (hasDerivAt_sphInt (E := E) (F := fun t y => D (τ E) W (x + (1 * r) • y, t))
      (F' := fun t y => D (τ E) (D (τ E) W) (x + (1 * r) • y, t))
      (cD.continuous.comp (by fun_prop : Continuous fun q : ℝ × E => (x + (1 * r) • q.2, q.1)))
      (cDD.comp (by fun_prop : Continuous fun q : ℝ × E => (x + (1 * r) • q.2, q.1)))
      (fun t y => hddt _ t) t).const_mul r
  have hVsol : Wave.IsSolution c V := by
    constructor
    · have h := contDiff_sphInt (E := E) (P := ℝ × ℝ) 2
        (G := fun q : (ℝ × ℝ) × E => w (x + (1 * q.1.1) • q.2) q.1.2)
        ((by exact_mod_cast hC : ContDiff ℝ ((2 : ℕ) : WithTop ℕ∞) W).comp
          (f := fun q : (ℝ × ℝ) × E => (x + (1 * q.1.1) • q.2, q.1.2)) (by fun_prop))
      have h2 : ContDiff ℝ ((2 : ℕ) : WithTop ℕ∞) fun q : ℝ × ℝ => q.1 := contDiff_fst
      have h3 := h2.mul h
      exact_mod_cast h3
    · intro r t
      have q1 : (fun s => deriv (fun t => V r t) s) = fun s =>
          r * ∫ ξ : sphere (0 : E) 1, D (τ E) W (x + (1 * r) • (ξ : E), s) ∂(surf E) :=
        funext fun s => (v1 r s).deriv
      rw [q1, (v2 r t).deriv]
      have := deriv_deriv_mean hd (hCs t) 1 x r
      simp only [one_pow, one_mul] at this
      simp only [hV, one_mul]
      rw [this, ← mul_assoc, mul_comm (c ^ 2) r, mul_assoc, ← integral_const_mul (c ^ 2)]
      refine congrArg (fun z : ℝ => r * z) (integral_congr_ae (ae_of_all _ fun ξ => ?_))
      have q2 : (fun s => deriv (fun r' => w (x + r • (ξ : E)) r') s) = fun s =>
          D (τ E) W (x + r • (ξ : E), s) := funext fun s => (hdt (x + r • (ξ : E)) s).deriv
      have q3 := hE (x + r • (ξ : E)) t
      rw [q2, (hddt _ t).deriv] at q3
      exact q3
  have hV0 : ∀ r, V r t = 0 := fun r => Wave.eq_zero_of_zero_data hVsol
    (fun r => by simp [hV, h0]) (fun r => by
      rw [(v1 r 0).deriv]
      have : ∀ y, D (τ E) W (y, 0) = 0 := fun y => by rw [← (hdt y 0).deriv, h1]
      simp [this]) r t
  set I : ℝ → ℝ := fun r => ∫ ξ : sphere (0 : E) 1, w (x + (1 * r) • (ξ : E)) t ∂(surf E) with hI
  have hIc : Continuous I := continuous_sphInt (E := E) (P := ℝ)
    (G := fun q : ℝ × E => w (x + (1 * q.1) • q.2) t)
    (hC.continuous.comp (by fun_prop : Continuous fun q : ℝ × E => (x + (1 * q.1) • q.2, t)))
  have hI0 : I 0 = 0 := by
    have h2 : EqOn I (fun _ => 0) (closure ({0}ᶜ : Set ℝ)) :=
      EqOn.closure (fun r hr => (mul_eq_zero.1 (hV0 r)).resolve_left hr) hIc continuous_const
    exact h2 (by rw [(dense_compl_singleton (0 : ℝ)).closure_eq]; trivial)
  have h3 : (surf E).real univ * w x t = 0 := by simpa [hI] using hI0
  exact (mul_eq_zero.1 h3).resolve_left (surf_pos hd).ne'

/-- Entry 133: in three space dimensions, for `f` of class `C³` and `g` of class `C²`, **Kirchhoff's
formula gives the unique classical solution** of `u_tt = c² Δu` on `E × ℝ` with `u(x, 0) = f(x)` and
`u_t(x, 0) = g(x)`. -/
theorem wave_three_existsUnique (hd : finrank ℝ E = 3) (c : ℝ) {f g : E → ℝ} (hf : ContDiff ℝ 3 f)
    (hg : ContDiff ℝ 2 g) (u : E → ℝ → ℝ) :
    (IsWaveSolution c u ∧ (∀ x, u x 0 = f x) ∧ ∀ x, deriv (fun t => u x t) 0 = g x) ↔
      u = kirchhoff c f g := by
  obtain ⟨hv, hv0, hv1⟩ := kirchhoff_solves hd c hf hg
  constructor
  · rintro ⟨hu, hu0, hu1⟩
    have hs := hu.add (hv.const_mul (-1))
    have sl : ∀ {w : E → ℝ → ℝ}, IsWaveSolution c w → ∀ x, DifferentiableAt ℝ (fun t => w x t) 0 :=
      fun hw x => ((hw.1.comp (f := fun t : ℝ => (x, t)) (by fun_prop)).differentiable (by simp)) 0
    funext x t
    have := eq_zero_of_zero_data hd hs (fun x => by rw [hu0, hv0]; ring) (fun x => by
      refine ((sl hu x).hasDerivAt.add ((sl hv x).hasDerivAt.const_mul (-1))).deriv.trans ?_
      rw [hu1, hv1]; ring) x t
    linarith
  · rintro rfl
    exact ⟨hv, hv0, hv1⟩

end Undergrad.Wave3
