import Thousand.Analysis2Eberlein
import Thousand.Analysis3VitaliHahnSaks
import Mathlib.MeasureTheory.Function.UniformIntegrable
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.VectorMeasure.WithDensity
import Mathlib.Analysis.InnerProductSpace.Dual

/-! # The Dunford–Pettis theorem -/

open MeasureTheory Filter Topology Set NormedSpace
open scoped ENNReal NNReal Pointwise

namespace Thousand.DunfordPettis

section abstract

variable {X H : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X] [NormedAddCommGroup H] [InnerProductSpace ℝ H] [CompleteSpace H]

/-- The range of an isometry from a complete space is closed. -/
lemma mem_range_of_approx {N : Type*} [NormedAddCommGroup N] [NormedSpace ℝ N] [CompleteSpace X] (J : X →ₗᵢ[ℝ] N) {F : N}
    (h : ∀ ε > 0, ∃ x, ‖F - J x‖ ≤ ε) : ∃ x, J x = F := by
  have h1 : F ∈ range J := by
    rw [← J.isometry.isClosedEmbedding.isClosed_range.closure_eq]
    refine Metric.mem_closure_iff.2 fun ε hε => ?_
    obtain ⟨x, hx⟩ := h (ε / 2) (half_pos hε)
    exact ⟨_, ⟨x, rfl⟩, by rw [dist_eq_norm]; linarith⟩
  exact h1

/-- Grothendieck's criterion, for approximation by balls of a Hilbert space: a set that is within every `ε > 0` of the image
of a bounded set of a Hilbert space is relatively weakly compact. -/
lemma relatively_compact [CompleteSpace X] (i : H →L[ℝ] X) {A : Set X}
    (h : ∀ ε > 0, ∃ R : ℝ, ∀ a ∈ A, ∃ y : H, ‖y‖ ≤ R ∧ ‖a - i y‖ ≤ ε) :
    IsCompact (closure (toWeakSpace ℝ X '' A)) := by
  have hb : Bornology.IsBounded A := by
    obtain ⟨R, hR⟩ := h 1 one_pos
    refine isBounded_iff_forall_norm_le.2 ⟨‖i‖ * R + 1, fun a ha => ?_⟩
    obtain ⟨y, hy, hya⟩ := hR a ha
    have h1 := (i.le_opNorm y).trans (mul_le_mul_of_nonneg_left hy (norm_nonneg _))
    linarith [norm_le_norm_sub_add a (i y)]
  refine isCompact_closure_of_isBounded ℝ X _ (by rw [preimage_image_eq _ (toWeakSpace ℝ X).injective]; exact hb)
    fun F hF => ?_
  -- the weak-* continuous map from the dual of `H` to the bidual of `X` induced by `i`
  let Z : StrongDual ℝ X →L[ℝ] H := LinearMap.mkContinuous
    { toFun := fun φ => (InnerProductSpace.toDual ℝ H).symm (φ.comp i)
      map_add' := fun φ χ => by rw [ContinuousLinearMap.add_comp, map_add]
      map_smul' := fun c φ => by rw [ContinuousLinearMap.smul_comp, map_smulₛₗ]; rfl } ‖i‖ fun φ => by
    change ‖(InnerProductSpace.toDual ℝ H).symm (φ.comp i)‖ ≤ _
    rw [LinearIsometryEquiv.norm_map, mul_comm]; exact φ.opNorm_comp_le i
  have hZ : ∀ (φ : StrongDual ℝ X) (y : H), inner ℝ y (Z φ) = φ (i y) := fun φ y => by
    rw [real_inner_comm]
    exact InnerProductSpace.toDual_symm_apply (x := y) (y := φ.comp i)
  let Θ : WeakDual ℝ H → WeakDual ℝ (StrongDual ℝ X) := fun ψ =>
    StrongDual.toWeakDual ((WeakDual.toStrongDual ψ).comp Z)
  have hΘ : Continuous Θ := WeakDual.continuous_of_continuous_eval fun φ => WeakDual.eval_continuous (Z φ)
  have happrox : ∀ ε > 0, ∃ y : H, ‖WeakDual.toStrongDual F - inclusionInDoubleDual ℝ X (i y)‖ ≤ ε := by
    intro ε hε
    obtain ⟨R, hR⟩ := h ε hε
    let C : Set (WeakDual ℝ (StrongDual ℝ X)) := Θ '' (WeakDual.toStrongDual ⁻¹' Metric.closedBall 0 R)
    let B : Set (WeakDual ℝ (StrongDual ℝ X)) := WeakDual.toStrongDual ⁻¹' Metric.closedBall 0 ε
    have hC : IsCompact C := (WeakDual.isCompact_closedBall _ _).image hΘ
    have hB : IsCompact B := WeakDual.isCompact_closedBall _ _
    have h1 : inclusionInDoubleDualWeak ℝ X '' (toWeakSpace ℝ X '' A) ⊆ C + B := by
      rintro _ ⟨_, ⟨a, ha, rfl⟩, rfl⟩
      obtain ⟨y, hy, hya⟩ := hR a ha
      refine Set.mem_add.2 ⟨Θ (StrongDual.toWeakDual (InnerProductSpace.toDual ℝ H y)), ⟨_, ?_, rfl⟩,
        StrongDual.toWeakDual (inclusionInDoubleDual ℝ X (a - i y)), ?_, ?_⟩
      · change InnerProductSpace.toDual ℝ H y ∈ Metric.closedBall 0 R
        rw [mem_closedBall_zero_iff, LinearIsometryEquiv.norm_map]; exact hy
      · change inclusionInDoubleDual ℝ X (a - i y) ∈ Metric.closedBall 0 ε
        refine (mem_closedBall_zero_iff (E := StrongDual ℝ (StrongDual ℝ X))).2 ?_
        exact ((inclusionInDoubleDualLi ℝ).norm_map (a - i y)).trans_le hya
      · refine DFunLike.ext _ _ fun φ => ?_
        change inner ℝ y (Z φ) + φ (a - i y) = φ a
        rw [hZ, map_sub]; ring
    obtain ⟨c, ⟨ψ, hψ, rfl⟩, b, hb, hcb⟩ := Set.mem_add.1 (closure_minimal h1 (hC.add hB).isClosed hF)
    refine ⟨(InnerProductSpace.toDual ℝ H).symm (WeakDual.toStrongDual ψ), ?_⟩
    have h2 : WeakDual.toStrongDual F - inclusionInDoubleDual ℝ X
        (i ((InnerProductSpace.toDual ℝ H).symm (WeakDual.toStrongDual ψ))) = WeakDual.toStrongDual b := by
      refine ContinuousLinearMap.ext fun φ => ?_
      change F φ - φ (i _) = b φ
      rw [← hZ, InnerProductSpace.toDual_symm_apply, ← hcb]
      change ψ (Z φ) + b φ - ψ (Z φ) = b φ
      ring
    rw [h2]; exact (mem_closedBall_zero_iff (E := StrongDual ℝ (StrongDual ℝ X))).1 hb
  obtain ⟨x, hx⟩ := mem_range_of_approx (inclusionInDoubleDualLi (E := X) ℝ) (F := WeakDual.toStrongDual F) fun ε hε => by
    obtain ⟨y, hy⟩ := happrox ε hε
    exact ⟨i y, hy⟩
  exact ⟨toWeakSpace ℝ X x, hx⟩

end abstract

variable {Ω : Type*} {mΩ : MeasurableSpace Ω} {μ : Measure Ω} [IsFiniteMeasure μ]

/-- The inclusion of `L²` in `L¹`. -/
noncomputable def incl (μ : Measure Ω) [IsFiniteMeasure μ] : Lp ℝ 2 μ →L[ℝ] Lp ℝ 1 μ :=
  LinearMap.mkContinuous
    { toFun := fun y => ((Lp.memLp y).mono_exponent one_le_two).toLp y
      map_add' := fun x y => Lp.ext (by
        filter_upwards [MemLp.coeFn_toLp ((Lp.memLp (x + y)).mono_exponent one_le_two), Lp.coeFn_add x y,
          MemLp.coeFn_toLp ((Lp.memLp x).mono_exponent one_le_two), MemLp.coeFn_toLp ((Lp.memLp y).mono_exponent one_le_two),
          Lp.coeFn_add (((Lp.memLp x).mono_exponent one_le_two).toLp x) (((Lp.memLp y).mono_exponent one_le_two).toLp y)]
          with t h1 h2 h3 h4 h5
        rw [h1, h2, h5, Pi.add_apply, Pi.add_apply, h3, h4])
      map_smul' := fun c x => Lp.ext (by
        filter_upwards [MemLp.coeFn_toLp ((Lp.memLp (c • x)).mono_exponent one_le_two), Lp.coeFn_smul c x,
          MemLp.coeFn_toLp ((Lp.memLp x).mono_exponent one_le_two),
          Lp.coeFn_smul c (((Lp.memLp x).mono_exponent one_le_two).toLp x)] with t h1 h2 h3 h4
        rw [h1, h2, RingHom.id_apply, h4, Pi.smul_apply, Pi.smul_apply, h3]) }
    ((μ univ ^ (1 / (1 : ℝ≥0∞).toReal - 1 / (2 : ℝ≥0∞).toReal)).toReal) fun y => by
      change ‖((Lp.memLp y).mono_exponent one_le_two).toLp y‖ ≤ _
      rw [Lp.norm_toLp, Lp.norm_def, mul_comm, ← ENNReal.toReal_mul]
      refine ENNReal.toReal_mono (ENNReal.mul_ne_top (Lp.eLpNorm_ne_top y) ?_)
        (eLpNorm_le_eLpNorm_mul_rpow_measure_univ one_le_two (Lp.aestronglyMeasurable y))
      exact ENNReal.rpow_ne_top_of_nonneg (by norm_num) (measure_ne_top _ _)

lemma incl_coe (y : Lp ℝ 2 μ) : incl μ y =ᵐ[μ] y :=
  MemLp.coeFn_toLp ((Lp.memLp y).mono_exponent one_le_two)

/-- Relative weak compactness gives uniformly small integrals over small sets. -/
lemma uniform_integral {F : Set (Lp ℝ 1 μ)} (hF : Eberlein.RelSeqCompact ℝ F) {ε : ℝ} (hε : 0 < ε) :
    ∃ δ : ℝ≥0∞, 0 < δ ∧ ∀ f ∈ F, ∀ B, MeasurableSet B → μ B < δ → |∫ x in B, f x ∂μ| < ε := by
  by_contra hcon
  push Not at hcon
  choose f hf B hB hBm hfB using fun n : ℕ => hcon ((n : ℝ≥0∞) + 1)⁻¹ (ENNReal.inv_pos.2 (by finiteness))
  obtain ⟨g, φ, hφ, hlim⟩ := hF f hf
  have hint : ∀ f : Lp ℝ 1 μ, Integrable f μ := fun f => memLp_one_iff_integrable.1 (Lp.memLp f)
  have hlim' : ∀ A, MeasurableSet A → Tendsto (fun n => ∫ x in A, f (φ n) x ∂μ) atTop (𝓝 (∫ x in A, g x ∂μ)) := by
    intro A hA
    let L : StrongDual ℝ (Lp ℝ 1 μ) := LinearMap.mkContinuous
      { toFun := fun f => ∫ x in A, f x ∂μ
        map_add' := fun f g => by
          rw [← integral_add (hint f).integrableOn (hint g).integrableOn]
          exact integral_congr_ae (ae_restrict_of_ae (Lp.coeFn_add f g))
        map_smul' := fun c f => by
          rw [RingHom.id_apply, ← integral_smul]
          exact integral_congr_ae (ae_restrict_of_ae (Lp.coeFn_smul c f)) } 1 fun f => by
        rw [one_mul, L1.norm_eq_integral_norm]
        exact (norm_integral_le_integral_norm _).trans
          (setIntegral_le_integral (hint f).norm (Eventually.of_forall fun _ => norm_nonneg _))
    exact ((Eberlein.continuous_eval L).tendsto _).comp hlim
  have h1 := VitaliHahnSaks.uniform_of_pointwise (m := μ) (l := fun n => μ.withDensityᵥ (f (φ n)))
    (fun n => VitaliHahnSaks.signed_ac (Measure.withDensityᵥ_absolutelyContinuous μ _)) (fun A hA => by
      simp only [withDensityᵥ_apply (hint _) hA]; exact (hlim' A hA).cauchySeq)
  obtain ⟨δ, hδ, h⟩ := h1 ε hε
  obtain ⟨n, hn⟩ := ENNReal.exists_inv_nat_lt hδ.ne'
  have h2 := h n (B (φ n)) (hB _) ((hBm (φ n)).trans_le ((ENNReal.inv_le_inv.2 ?_).trans hn.le))
  · rw [withDensityᵥ_apply (hint _) (hB _), Real.norm_eq_abs] at h2
    exact absurd h2 (not_lt.2 (hfB _))
  · calc (n : ℝ≥0∞) ≤ φ n := by exact_mod_cast hφ.le_apply
      _ ≤ _ := le_self_add

/-- Q1530275, **Dunford–Pettis theorem**: let `μ` be a finite measure. A set `F` of integrable functions is uniformly
integrable (bounded in `L¹` with uniformly absolutely continuous integrals) if and only if it is relatively compact in the
weak topology of `L¹(μ)`. -/
theorem dunford_pettis (F : Set (Lp ℝ 1 μ)) :
    UniformIntegrable (fun f : F => ((f : Lp ℝ 1 μ) : Ω → ℝ)) 1 μ ↔ IsCompact (closure (toWeakSpace ℝ (Lp ℝ 1 μ) '' F)) := by
  constructor
  · intro hF
    refine relatively_compact (incl μ) fun ε hε => ?_
    obtain ⟨C, hC⟩ := ((uniformIntegrable_iff le_rfl ENNReal.one_ne_top).1 hF).2 (ENNReal.ofReal ε) (ENNReal.ofReal_pos.2 hε)
    refine ⟨(ENNReal.ofReal C * μ univ ^ (2 : ℝ≥0∞).toReal⁻¹).toReal, fun f hf => ?_⟩
    have hSm : MeasurableSet {x | C ≤ ‖f x‖₊} :=
      measurableSet_le measurable_const (Lp.stronglyMeasurable f).measurable.nnnorm
    have hym : AEStronglyMeasurable ({x | C ≤ ‖f x‖₊}ᶜ.indicator f) μ :=
      (Lp.aestronglyMeasurable f).indicator hSm.compl
    have hyb : ∀ᵐ x ∂μ, ‖{x | C ≤ ‖f x‖₊}ᶜ.indicator f x‖ ≤ C := Eventually.of_forall fun x => by
      by_cases hx : C ≤ ‖f x‖₊
      · rw [indicator_of_notMem (by simpa using hx), norm_zero]; exact C.coe_nonneg
      · rw [indicator_of_mem hx]; exact_mod_cast (not_le.1 hx).le
    have hy : MemLp ({x | C ≤ ‖f x‖₊}ᶜ.indicator f) 2 μ := MemLp.of_bound hym C hyb
    refine ⟨hy.toLp _, ?_, ?_⟩
    · rw [Lp.norm_toLp]
      refine ENNReal.toReal_mono (ENNReal.mul_ne_top ENNReal.ofReal_ne_top
        (ENNReal.rpow_ne_top_of_nonneg (by norm_num) (measure_ne_top _ _))) ?_
      rw [mul_comm]; exact eLpNorm_le_of_ae_bound hym hyb
    · rw [Lp.norm_def]
      refine ENNReal.toReal_le_of_le_ofReal hε.le (le_trans (le_of_eq (eLpNorm_congr_ae ?_)) (hC ⟨f, hf⟩))
      filter_upwards [Lp.coeFn_sub f (incl μ (hy.toLp _)), incl_coe (hy.toLp _), hy.coeFn_toLp] with x h1 h2 h3
      rw [h1, Pi.sub_apply, h2, h3]
      have := congrFun (indicator_self_add_compl {x | C ≤ ‖f x‖₊} (f : Ω → ℝ)) x
      rw [Pi.add_apply] at this
      change _ = {x | C ≤ ‖f x‖₊}.indicator f x
      linarith
  · intro hF
    have hseq : Eberlein.RelSeqCompact ℝ F := ((Eberlein.eberlein_smulian (𝕜 := ℝ) F).out 1 3).2 hF
    have hcc : Eberlein.RelCountCompact ℝ F := ((Eberlein.eberlein_smulian (𝕜 := ℝ) F).out 2 3).2 hF
    obtain ⟨C, hC⟩ := isBounded_iff_forall_norm_le.1 hcc.isBounded
    refine ⟨unifIntegrable_iff'.2 fun ε hε => ?_, (iSup_le fun f => ?_).trans_lt (ENNReal.ofReal_lt_top (r := C))⟩
    · obtain ⟨η, hη, hηε⟩ : ∃ η : ℝ, 0 < η ∧ ENNReal.ofReal (2 * η) ≤ ε := by
        rcases eq_or_ne ε ⊤ with rfl | h
        · exact ⟨1, one_pos, le_top⟩
        · refine ⟨ε.toReal / 2, half_pos (ENNReal.toReal_pos hε.ne' h), ?_⟩
          rw [mul_div_cancel₀ _ two_ne_zero, ENNReal.ofReal_toReal h]
      obtain ⟨δ, hδ, h⟩ := uniform_integral hseq hη
      obtain ⟨δ', hδ', hδ''⟩ := exists_between hδ
      refine ⟨δ', hδ', fun f B hB hBm => ?_⟩
      have hint : Integrable (f : Lp ℝ 1 μ) μ := memLp_one_iff_integrable.1 (Lp.memLp _)
      have hP : MeasurableSet {x | 0 ≤ (f : Lp ℝ 1 μ) x} :=
        measurableSet_le measurable_const (Lp.stronglyMeasurable _).measurable
      have h1 := h f f.2 (B ∩ {x | 0 ≤ (f : Lp ℝ 1 μ) x}) (hB.inter hP) ((measure_mono inter_subset_left).trans_lt (hBm.trans_lt hδ''))
      have h2 := h f f.2 (B \ {x | 0 ≤ (f : Lp ℝ 1 μ) x}) (hB.diff hP) ((measure_mono sdiff_subset).trans_lt (hBm.trans_lt hδ''))
      have h3 : ∫ x in B, ‖(f : Lp ℝ 1 μ) x‖ ∂μ ≤ 2 * η := by
        rw [← integral_inter_add_sdiff hP hint.norm.integrableOn]
        have e1 : ∫ x in B ∩ {x | 0 ≤ (f : Lp ℝ 1 μ) x}, ‖(f : Lp ℝ 1 μ) x‖ ∂μ =
            ∫ x in B ∩ {x | 0 ≤ (f : Lp ℝ 1 μ) x}, (f : Lp ℝ 1 μ) x ∂μ :=
          setIntegral_congr_fun (hB.inter hP) fun x hx => Real.norm_of_nonneg hx.2
        have e2 : ∫ x in B \ {x | 0 ≤ (f : Lp ℝ 1 μ) x}, ‖(f : Lp ℝ 1 μ) x‖ ∂μ =
            -∫ x in B \ {x | 0 ≤ (f : Lp ℝ 1 μ) x}, (f : Lp ℝ 1 μ) x ∂μ := by
          rw [← integral_neg]
          exact setIntegral_congr_fun (hB.diff hP) fun x hx => Real.norm_of_nonpos (not_le.1 hx.2).le
        rw [e1, e2]
        linarith [(abs_lt.1 h1).2, (abs_lt.1 h2).1]
      rw [eLpNorm_one_eq_lintegral_enorm (Lp.aestronglyMeasurable _).restrict, ← ofReal_integral_norm_eq_lintegral_enorm hint.integrableOn]
      exact (ENNReal.ofReal_le_ofReal h3).trans hηε
    · have h1 := hC f f.2
      rw [Lp.norm_def] at h1
      have h2 := ENNReal.ofReal_le_ofReal h1
      rwa [ENNReal.ofReal_toReal (Lp.eLpNorm_ne_top _)] at h2

end Thousand.DunfordPettis
