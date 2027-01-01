import Thousand.Analysis2Atkinson
import Mathlib.Analysis.Normed.Operator.Fredholm.Open
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.Analytic.IsolatedZeros
import Mathlib.Analysis.Calculus.FDeriv.Mul
import Mathlib.LinearAlgebra.Matrix.ToLin

/-! # The analytic Fredholm theorem -/

open Filter Topology Set Module

namespace Thousand.AnalyticFredholm

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E] [CompleteSpace E]

/-- The index of `1 - K` is zero for compact `K`: deform `K` to `0`. -/
lemma finrank_ker_eq {K : E →L[ℂ] E} (hK : IsCompactOperator K) :
    finrank ℂ (1 - K).ker = finrank ℂ (E ⧸ (1 - K).range) := by
  have hF : ∀ t : ℂ, (1 - t • K).IsFredholm := fun t => Atkinson.isFredholm_one_sub (hK.smul t)
  have hc : Continuous fun t : ℂ => (1 - t • K).index := by
    refine continuous_iff_continuousAt.2 fun t => ?_
    have h1 := (hF t).index_continuousAt
    exact ContinuousAt.comp (f := fun t : ℂ => 1 - t • K) h1
      (continuous_const.sub (continuous_id.smul continuous_const)).continuousAt
  have h1 := isPreconnected_univ.constant hc.continuousOn (mem_univ (1 : ℂ)) (mem_univ 0)
  have h2 : (1 - (0 : ℂ) • K).index = 0 := by
    rw [zero_smul, sub_zero]; exact LinearMap.index_id
  simp only [h2, one_smul] at h1
  exact_mod_cast sub_eq_zero.1 h1

/-- `1 - K` becomes invertible after adding an operator that factors through a finite-dimensional space. -/
lemma exists_correction {K : E →L[ℂ] E} (hK : IsCompactOperator K) :
    ∃ (p : E →L[ℂ] (1 - K).ker) (j : (1 - K).ker →L[ℂ] E), IsUnit (1 - K + j.comp p) := by
  have hfin := (Atkinson.isFredholm_one_sub hK).finite_ker
  have hfin' := (Atkinson.isFredholm_one_sub hK).finite_coker
  obtain ⟨P, hP⟩ : (1 - K).ker.ClosedComplemented := Submodule.ClosedComplemented.of_finiteDimensional _
  obtain ⟨Y, hY⟩ := (1 - K).range.exists_isCompl
  have e₁ := Submodule.quotientEquivOfIsCompl _ _ hY
  haveI : FiniteDimensional ℂ Y := e₁.finiteDimensional
  have hr : finrank ℂ (1 - K).ker = finrank ℂ Y := (finrank_ker_eq hK).trans e₁.finrank_eq
  let φ : (1 - K).ker ≃ₗ[ℂ] Y := LinearEquiv.ofFinrankEq _ _ hr
  let j : (1 - K).ker →L[ℂ] E := LinearMap.toContinuousLinearMap (Y.subtype ∘ₗ φ.toLinearMap)
  have hj : ∀ z, j z = (φ z : E) := fun z => rfl
  refine ⟨P, j, ?_⟩
  have happ : ∀ x, (1 - K + j.comp P) x = (1 - K) x + (φ (P x) : E) := fun x => rfl
  have hinj : (1 - K + j.comp P).ker = ⊥ := by
    rw [LinearMap.ker_eq_bot']
    intro x hx
    have hx : (1 - K) x + (φ (P x) : E) = 0 := hx
    have h1 : (φ (P x) : E) ∈ (1 - K).range := by
      rw [eq_neg_of_add_eq_zero_right hx, ← map_neg]; exact ⟨-x, rfl⟩
    have h2 : (φ (P x) : E) = 0 := Submodule.disjoint_def.1 hY.disjoint _ h1 (φ (P x)).2
    have h3 : P x = 0 := φ.map_eq_zero_iff.1 (Subtype.ext h2)
    rw [h2, add_zero] at hx
    have h4 := hP ⟨x, hx⟩
    rw [h3] at h4
    exact (congrArg Subtype.val h4).symm
  have hsurj : (1 - K + j.comp P).range = ⊤ := by
    rw [LinearMap.range_eq_top]
    intro z
    obtain ⟨_, ⟨a, rfl⟩, y, hy, rfl⟩ :=
      Submodule.mem_sup.1 (hY.sup_eq_top ▸ Submodule.mem_top : z ∈ (1 - K).range ⊔ Y)
    refine ⟨(a - P a) + φ.symm ⟨y, hy⟩, ?_⟩
    change (1 - K) ((a - P a) + φ.symm ⟨y, hy⟩) + (φ (P ((a - P a) + φ.symm ⟨y, hy⟩)) : E) = (1 - K) a + y
    rw [map_add, map_sub, show (1 - K) (P a : E) = 0 from (P a).2,
      show (1 - K) ((φ.symm ⟨y, hy⟩ : (1 - K).ker) : E) = 0 from (φ.symm ⟨y, hy⟩).2, map_add, map_sub, hP, hP,
      sub_self, zero_add, φ.apply_symm_apply, sub_zero, add_zero]
  exact ((ContinuousLinearEquiv.ofBijective _ hinj hsurj).toUnit).isUnit

omit [CompleteSpace E] in
/-- If `1 - p g` is invertible, so is `1 - g p`. -/
lemma isUnit_swap {W : Type*} [NormedAddCommGroup W] [NormedSpace ℂ W] (g : E →L[ℂ] W) (p : W →L[ℂ] E)
    (h : IsUnit (1 - p.comp g)) : IsUnit (1 - g.comp p) := by
  obtain ⟨u, hu⟩ := h
  have h1 : ∀ v, ((↑u⁻¹ : E →L[ℂ] E) v) - p (g ((↑u⁻¹ : E →L[ℂ] E) v)) = v := fun v => by
    have := congrArg (fun L : E →L[ℂ] E => L v) u.mul_inv; rw [hu] at this; exact this
  have h2 : ∀ v, (↑u⁻¹ : E →L[ℂ] E) (v - p (g v)) = v := fun v => by
    have := congrArg (fun L : E →L[ℂ] E => L v) u.inv_mul; rw [hu] at this; exact this
  refine ⟨⟨1 - g.comp p, 1 + g.comp ((↑u⁻¹ : E →L[ℂ] E).comp p), ?_, ?_⟩, rfl⟩
  · ext w
    change (w + g ((↑u⁻¹ : E →L[ℂ] E) (p w))) - g (p (w + g ((↑u⁻¹ : E →L[ℂ] E) (p w)))) = w
    have h3 := congrArg g (h1 (p w))
    rw [map_sub] at h3
    rw [map_add, map_add, add_sub_add_comm, h3, sub_add_cancel]
  · ext w
    change (w - g (p w)) + g ((↑u⁻¹ : E →L[ℂ] E) (p (w - g (p w)))) = w
    rw [map_sub p, h2, sub_add_cancel]

/-- The determinant of a holomorphic family of operators on a finite-dimensional space is holomorphic. -/
lemma differentiableAt_det {N : Type*} [NormedAddCommGroup N] [NormedSpace ℂ N] [FiniteDimensional ℂ N]
    {T : ℂ → N →L[ℂ] N} {z : ℂ} (hT : DifferentiableAt ℂ T z) :
    DifferentiableAt ℂ (fun w => LinearMap.det (T w : N →ₗ[ℂ] N)) z := by
  let b := finBasis ℂ N
  have h1 : ∀ w, LinearMap.det (T w : N →ₗ[ℂ] N) =
      ∑ σ : Equiv.Perm (Fin (finrank ℂ N)), ((Equiv.Perm.sign σ : ℤ) : ℂ) * ∏ i, b.repr (T w (b i)) (σ i) := fun w => by
    rw [← LinearMap.det_toMatrix b, Matrix.det_apply']
    simp only [LinearMap.toMatrix_apply]; rfl
  simp only [h1]
  refine DifferentiableAt.fun_sum fun σ _ => ?_
  refine DifferentiableAt.const_mul ?_ _
  refine DifferentiableAt.fun_finsetProd fun i _ => ?_
  let ℓ : N →L[ℂ] ℂ := LinearMap.toContinuousLinearMap (b.coord (σ i))
  have h2 : DifferentiableAt ℂ (fun w => ℓ (T w (b i))) z :=
    ℓ.differentiableAt.comp z (hT.clm_apply (differentiableAt_const _))
  exact h2

/-- Near each point `1 - B` is either invertible or not invertible, the point itself being excepted. -/
lemma local_alternative {G : Set ℂ} (hG : IsOpen G) {B : ℂ → E →L[ℂ] E} (hB : DifferentiableOn ℂ B G)
    {z : ℂ} (hz : z ∈ G) (hK : IsCompactOperator (B z)) :
    (∀ᶠ w in 𝓝[≠] z, ¬ IsUnit (1 - B w)) ∨ ∀ᶠ w in 𝓝[≠] z, IsUnit (1 - B w) := by
  have hfin := (Atkinson.isFredholm_one_sub hK).finite_ker
  obtain ⟨p, j, hu⟩ := exists_correction hK
  haveI : CompleteSpace (1 - B z).ker := FiniteDimensional.completeSpace ℂ _
  let D : ℂ → E →L[ℂ] E := fun w => 1 - B w + j.comp p
  have hDd : ∀ w ∈ G, DifferentiableAt ℂ D w := fun w hw =>
    ((differentiableAt_const _).sub (hB.differentiableAt (hG.mem_nhds hw))).add_const _
  have hDu : ∀ᶠ w in 𝓝 z, IsUnit (D w) :=
    (hDd z hz).continuousAt.eventually (Units.isOpen.mem_nhds hu)
  let d : ℂ → ℂ := fun w => LinearMap.det
    ((1 - p.comp ((Ring.inverse (D w)).comp j) : (1 - B z).ker →L[ℂ] (1 - B z).ker) : (1 - B z).ker →ₗ[ℂ] (1 - B z).ker)
  have hd : ∀ᶠ w in 𝓝 z, DifferentiableAt ℂ d w := by
    filter_upwards [hDu, hG.mem_nhds hz] with w hw hwG
    refine differentiableAt_det ((differentiableAt_const _).sub ?_)
    have h1 : DifferentiableAt ℂ (fun w => Ring.inverse (D w)) w := by
      exact (differentiableAt_inverse (𝕜 := ℂ) hw).comp w (hDd w hwG)
    exact (differentiableAt_const p).clm_comp (h1.clm_comp (differentiableAt_const j))
  have hda : AnalyticAt ℂ d z := by
    obtain ⟨U, hU, hUo, hzU⟩ := eventually_nhds_iff.1 hd
    exact DifferentiableOn.analyticAt (fun w hw => (hU w hw).differentiableWithinAt) (hUo.mem_nhds hzU)
  -- `1 - B w = D w (1 - (D w)⁻¹ j p)`
  have hiff : ∀ᶠ w in 𝓝 z, IsUnit (1 - B w) ↔ d w ≠ 0 := by
    filter_upwards [hDu] with w hw
    have h1 : 1 - B w = D w * (1 - ((Ring.inverse (D w)).comp j).comp p) := by
      have h2 : D w * (((Ring.inverse (D w)).comp j).comp p) = j.comp p := by
        change D w * (Ring.inverse (D w) * (j.comp p)) = _
        rw [← mul_assoc, Ring.mul_inverse_cancel _ hw, one_mul]
      rw [mul_sub, mul_one, h2, add_sub_cancel_right]
    rw [h1, show (D w * _) = (hw.unit : E →L[ℂ] E) * _ from rfl, Units.isUnit_units_mul,
      show IsUnit (1 - ((Ring.inverse (D w)).comp j).comp p) ↔ IsUnit (1 - p.comp ((Ring.inverse (D w)).comp j))
        from ⟨isUnit_swap _ _, isUnit_swap _ _⟩]
    have h3 : ∀ T : (1 - B z).ker →L[ℂ] (1 - B z).ker, IsUnit T ↔ LinearMap.det (T : (1 - B z).ker →ₗ[ℂ] _) ≠ 0 :=
      fun T => by
        rw [← isUnit_iff_ne_zero, ← LinearMap.isUnit_iff_isUnit_det]
        constructor
        · exact fun h => h.map (ContinuousLinearMap.toLinearMapRingHom (R₁ := ℂ) (M₁ := (1 - B z).ker))
        · rintro ⟨u, hu⟩
          refine ⟨⟨T, LinearMap.toContinuousLinearMap (↑u⁻¹ : _ →ₗ[ℂ] _), ?_, ?_⟩, rfl⟩
          · ext x
            have := congrArg (fun L : (1 - B z).ker →ₗ[ℂ] (1 - B z).ker => ((L x : (1 - B z).ker) : E)) u.mul_inv
            rw [hu] at this; exact this
          · ext x
            have := congrArg (fun L : (1 - B z).ker →ₗ[ℂ] (1 - B z).ker => ((L x : (1 - B z).ker) : E)) u.inv_mul
            rw [hu] at this; exact this
    exact h3 _
  rcases hda.eventually_eq_zero_or_eventually_ne_zero with h | h
  · refine Or.inl (Filter.Eventually.filter_mono nhdsWithin_le_nhds ?_)
    filter_upwards [h, hiff] with w h1 h2
    rw [h2, not_not]; exact h1
  · refine Or.inr ?_
    filter_upwards [h, hiff.filter_mono nhdsWithin_le_nhds] with w h1 h2
    exact h2.2 h1

/-- Q4751118, **analytic Fredholm theorem**: let `G` be a connected open subset of the complex plane, `E` a
complex Banach space (for instance a Hilbert space) and `B` a holomorphic function on `G` whose values are compact
operators on `E`. Then either `1 - B z` is invertible for no `z` in `G`; or there is a subset `S` of `G`
without accumulation points in `G` such that `1 - B z` is invertible for all `z` in `G \ S`, the inverse
`(1 - B z)⁻¹` is holomorphic on `G \ S`, and for `z` in `S` the equation `B z x = x` has a nonzero
finite-dimensional space of solutions. -/
theorem analytic_fredholm {G : Set ℂ} (hG : IsOpen G) (hGc : IsPreconnected G) {B : ℂ → E →L[ℂ] E}
    (hB : DifferentiableOn ℂ B G) (hK : ∀ z ∈ G, IsCompactOperator (B z)) :
    (∀ z ∈ G, ¬ IsUnit (1 - B z)) ∨
    ∃ S ⊆ G, (∀ z ∈ G, ¬ AccPt z (𝓟 S)) ∧ (∀ z ∈ G \ S, IsUnit (1 - B z)) ∧
      DifferentiableOn ℂ (fun z => Ring.inverse (1 - B z)) (G \ S) ∧
      ∀ z ∈ S, FiniteDimensional ℂ (1 - B z).ker ∧ (1 - B z).ker ≠ ⊥ := by
  have hloc := fun z (hz : z ∈ G) => local_alternative hG hB hz (hK z hz)
  let U : Set ℂ := {z | ∀ᶠ w in 𝓝[≠] z, IsUnit (1 - B w)}
  let V : Set ℂ := {z | ∀ᶠ w in 𝓝[≠] z, ¬ IsUnit (1 - B w)}
  have hopen : ∀ p : ℂ → Prop, IsOpen {z | ∀ᶠ w in 𝓝[≠] z, p w} := fun p => by
    refine isOpen_iff_mem_nhds.2 fun z hz => ?_
    have hz : ∀ᶠ w in 𝓝[≠] z, p w := hz
    rw [eventually_nhdsWithin_iff] at hz
    filter_upwards [eventually_eventually_nhds.2 hz] with y hy
    rcases eq_or_ne y z with rfl | hne
    · exact eventually_nhdsWithin_iff.2 hy
    · refine Filter.Eventually.filter_mono nhdsWithin_le_nhds ?_
      filter_upwards [hy, isOpen_ne.mem_nhds hne] with w h1 h2 using h1 h2
  have hdis : Disjoint V U := by
    rw [Set.disjoint_left]
    intro z h1 h2
    have h1 : ∀ᶠ w in 𝓝[≠] z, ¬ IsUnit (1 - B w) := h1
    have h2 : ∀ᶠ w in 𝓝[≠] z, IsUnit (1 - B w) := h2
    obtain ⟨w, h3, h4⟩ := (h1.and h2).exists
    exact h3 h4
  rcases IsPreconnected.subset_or_subset (hopen _ : IsOpen V) (hopen _ : IsOpen U) hdis (fun z hz => hloc z hz) hGc with h | h
  · refine Or.inl fun z hz hu => ?_
    have h1 : ∀ᶠ w in 𝓝 z, IsUnit (1 - B w) :=
      (continuousAt_const.sub (hB.differentiableAt (hG.mem_nhds hz)).continuousAt).eventually
        (Units.isOpen.mem_nhds hu)
    obtain ⟨w, h2, h3⟩ := ((h1.filter_mono nhdsWithin_le_nhds).and (h hz)).exists
    exact h3 h2
  · refine Or.inr ⟨{z | z ∈ G ∧ ¬ IsUnit (1 - B z)}, fun z hz => hz.1, fun z hz hacc => ?_, fun z hz => ?_,
      fun z hz => ?_, fun z hz => ?_⟩
    · rw [accPt_iff_frequently_nhdsNE] at hacc
      obtain ⟨w, h1, h2⟩ := (hacc.and_eventually (h hz)).exists
      exact h1.2 h2
    · by_contra hcon; exact hz.2 ⟨hz.1, hcon⟩
    · have hu : IsUnit (1 - B z) := by by_contra hcon; exact hz.2 ⟨hz.1, hcon⟩
      have h2 := differentiableAt_inverse (𝕜 := ℂ) hu
      exact (DifferentiableAt.comp (f := fun z => 1 - B z) z h2
        ((differentiableAt_const _).sub (hB.differentiableAt (hG.mem_nhds hz.1)))).differentiableWithinAt
    · have hfin := (Atkinson.isFredholm_one_sub (hK z hz.1)).finite_ker
      have hfin' := (Atkinson.isFredholm_one_sub (hK z hz.1)).finite_coker
      refine ⟨hfin, fun hbot => hz.2 ?_⟩
      have h1 := finrank_ker_eq (hK z hz.1)
      rw [hbot, finrank_bot] at h1
      have h2 := finrank_zero_iff.1 h1.symm
      have h3 : (1 - B z).range = ⊤ := Submodule.Quotient.subsingleton_iff.1 h2
      exact ((ContinuousLinearEquiv.ofBijective _ hbot h3).toUnit).isUnit

end Thousand.AnalyticFredholm
