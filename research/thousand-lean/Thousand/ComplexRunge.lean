import Thousand.ComplexPompeiu
import Mathlib.Analysis.Normed.Algebra.Spectrum
import Mathlib.Analysis.Normed.Algebra.GelfandFormula
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Geometry.Manifold.PartitionOfUnity
import Mathlib.Topology.ContinuousMap.Units
import Mathlib.Tactic

/-!
# Runge's approximation theorem
-/

open MeasureTheory Set Filter Topology Polynomial Thousand.Pompeiu

namespace Thousand.Runge

/-- The quotient of polynomials `p / q`, where all roots of `q` (the possible poles) lie in `A`. -/
def IsRationalWithPolesIn (A : Set ℂ) (p q : ℂ[X]) : Prop :=
  q ≠ 0 ∧ ∀ z, q.IsRoot z → z ∈ A

variable {K : Set ℂ}

/-- The coordinate function on `K`. -/
noncomputable def X' (K : Set ℂ) : C(K, ℂ) := ⟨fun z => z, continuous_subtype_val⟩

/-- The function `1 / (z - a)` on `K`, for `a ∉ K`. -/
noncomputable def R' (K : Set ℂ) (a : (Kᶜ : Set ℂ)) : C(K, ℂ) :=
  ⟨fun z => ((z : ℂ) - a)⁻¹, by
    have (z : K) : (z : ℂ) - a ≠ 0 := sub_ne_zero.2 fun h => a.2 (h ▸ z.2)
    fun_prop (disch := exact this _)⟩

/-- The functions on `K` which are quotients of polynomials with poles in `A \ K`. -/
noncomputable def alg (K A : Set ℂ) : Subalgebra ℂ C(K, ℂ) :=
  Algebra.adjoin ℂ ({X' K} ∪ R' K '' {a | (a : ℂ) ∈ A})

theorem exists_quotient {A : Set ℂ} {g : C(K, ℂ)} (hg : g ∈ alg K A) :
    ∃ p q : ℂ[X], IsRationalWithPolesIn (A ∩ Kᶜ) p q ∧ ∀ z : K, g z = p.eval (z : ℂ) / q.eval (z : ℂ) := by
  have hne {p q : ℂ[X]} (h : IsRationalWithPolesIn (A ∩ Kᶜ) p q) (z : K) : q.eval (z : ℂ) ≠ 0 :=
    fun h0 => (h.2 z h0).2 z.2
  induction hg using Algebra.adjoin_induction with
  | mem g hg =>
    rcases hg with hg | ⟨a, ha, rfl⟩
    · rw [mem_singleton_iff.1 hg]
      exact ⟨X, 1, ⟨one_ne_zero, by simp⟩, fun z => by simp [X']⟩
    · refine ⟨1, X - C (a : ℂ), ⟨X_sub_C_ne_zero _, fun z hz => ?_⟩, fun z => by simp [R']⟩
      rw [IsRoot.def, eval_sub, eval_X, eval_C, sub_eq_zero] at hz
      exact hz ▸ ⟨ha, a.2⟩
  | algebraMap r => exact ⟨C r, 1, ⟨one_ne_zero, by simp⟩, fun z => by simp⟩
  | add g h _ _ ih1 ih2 =>
    obtain ⟨p, q, hpq, e⟩ := ih1
    obtain ⟨p', q', hpq', e'⟩ := ih2
    refine ⟨p * q' + p' * q, q * q', ⟨mul_ne_zero hpq.1 hpq'.1, fun z hz => ?_⟩, fun z => ?_⟩
    · rw [root_mul] at hz; exact hz.elim (hpq.2 z) (hpq'.2 z)
    · have := hne hpq z; have := hne hpq' z
      rw [ContinuousMap.add_apply, e, e']; simp only [eval_add, eval_mul]; field_simp
  | mul g h _ _ ih1 ih2 =>
    obtain ⟨p, q, hpq, e⟩ := ih1
    obtain ⟨p', q', hpq', e'⟩ := ih2
    refine ⟨p * p', q * q', ⟨mul_ne_zero hpq.1 hpq'.1, fun z hz => ?_⟩, fun z => ?_⟩
    · rw [root_mul] at hz; exact hz.elim (hpq.2 z) (hpq'.2 z)
    · rw [ContinuousMap.mul_apply, e, e', eval_mul, eval_mul, div_mul_div_comm]

section

variable [CompactSpace K] [Nonempty K]

/-- The coordinate function as an element of the closure of `alg K A`. -/
noncomputable def xB (K A : Set ℂ) [CompactSpace K] : (alg K A).topologicalClosure :=
  ⟨X' K, (alg K A).le_topologicalClosure (Algebra.subset_adjoin (Or.inl rfl))⟩

/-- Pole pushing: if `A` meets each bounded component of the complement of `K`, then `z ↦ 1 / (z - ζ)` lies
in the closed algebra, for each `ζ ∉ K`. -/
theorem mem_resolventSet {A : Set ℂ}
    (hA : ∀ z ∉ K, Bornology.IsBounded (connectedComponentIn Kᶜ z) → (connectedComponentIn Kᶜ z ∩ A).Nonempty)
    {ζ : ℂ} (hζ : ζ ∉ K) : ζ ∈ resolventSet ℂ (xB K A) := by
  have hcl : IsClosed ((alg K A).topologicalClosure : Set C(K, ℂ)) :=
    (alg K A).isClosed_topologicalClosure
  have hspec : spectrum ℂ ((xB K A : (alg K A).topologicalClosure) : C(K, ℂ)) = K := by
    rw [ContinuousMap.spectrum_eq_range]
    exact Subtype.range_coe
  by_contra hcon
  have hσ : ζ ∈ spectrum ℂ (xB K A) := hcon
  have hb := Subalgebra.isBounded_connectedComponentIn_spectrum_compl (alg K A).topologicalClosure
    (xB K A) hσ
  rw [hspec] at hb
  obtain ⟨a, haζ, haA⟩ := hA ζ hζ hb
  have haK : a ∉ K := connectedComponentIn_subset _ _ haζ
  have ha : a ∈ spectrum ℂ (xB K A) := by
    rw [Subalgebra.spectrum_eq_union_sUnion_connectedComponentIn (alg K A).topologicalClosure, hspec]
    exact Or.inr (mem_biUnion ⟨hσ, hζ⟩ haζ)
  refine ha ?_
  have hR : R' K ⟨a, haK⟩ ∈ (alg K A).topologicalClosure :=
    (alg K A).le_topologicalClosure (Algebra.subset_adjoin (Or.inr ⟨⟨a, haK⟩, haA, rfl⟩))
  have hmul : (algebraMap ℂ (alg K A).topologicalClosure a - xB K A) * -⟨R' K ⟨a, haK⟩, hR⟩ = 1 := by
    refine Subtype.ext (ContinuousMap.ext fun z => ?_)
    have hz : (z : ℂ) - a ≠ 0 := sub_ne_zero.2 fun h => haK (h ▸ z.2)
    show (a - (z : ℂ)) * -((z : ℂ) - a)⁻¹ = 1
    rw [mul_neg, ← neg_mul, neg_sub, mul_inv_cancel₀ hz]
  exact IsUnit.of_mul_eq_one _ hmul

/-- A function holomorphic near `K` belongs to the closed algebra. -/
theorem mem_closure {A U : Set ℂ} {f : ℂ → ℂ} (hK : IsCompact K) (hU : IsOpen U) (hKU : K ⊆ U)
    (hf : DifferentiableOn ℂ f U)
    (hA : ∀ z ∉ K, Bornology.IsBounded (connectedComponentIn Kᶜ z) → (connectedComponentIn Kᶜ z ∩ A).Nonempty) :
    ∃ g ∈ (alg K A).topologicalClosure, ∀ z : K, g z = f z := by
  obtain ⟨V, hV, hKV, hVU, hVc⟩ := exists_open_between_and_isCompact_closure hK hU hKU
  obtain ⟨W, hW, hKW, hWV, hWc⟩ := exists_open_between_and_isCompact_closure hK hV hKV
  obtain ⟨χ, hχ, -, hχ0, hχ1⟩ := exists_contDiff_zero_iff_one_iff_of_isClosed (n := 1)
    hV.isClosed_compl isClosed_closure (disjoint_left.2 fun z hz hz' => hz (hWV hz'))
  set φ : ℂ → ℂ := fun z => (χ z : ℂ) * f z with hφdef
  have hsupp : tsupport φ ⊆ closure V := by
    refine closure_mono fun z hz => by_contra fun h => hz ?_
    simp [φ, (hχ0 z).1 h]
  have hφ : ContDiff ℝ 1 φ := by
    rw [contDiff_iff_contDiffAt]
    intro z
    by_cases hz : z ∈ closure V
    · have h1 : ContDiffAt ℝ 1 f z :=
        ((hf.analyticAt (hU.mem_nhds (hVU hz))).contDiffAt (n := 1)).restrict_scalars ℝ
      exact (Complex.ofRealCLM.contDiff.contDiffAt.comp z hχ.contDiffAt).mul h1
    · have h1 : φ =ᶠ[𝓝 z] fun _ => 0 := by
        filter_upwards [isClosed_closure.isOpen_compl.mem_nhds hz] with w hw
        exact image_eq_zero_of_notMem_tsupport fun h => hw (hsupp h)
      exact contDiffAt_const.congr_of_eventuallyEq h1
  have hφc : HasCompactSupport φ := hVc.of_isClosed_subset (isClosed_tsupport _) hsupp
  have hφf : EqOn φ f W := fun z hz => by simp [φ, (hχ1 z).1 (subset_closure hz)]
  have hD0 : ∀ z ∈ W, dbar φ z = 0 := fun z hz => by
    refine dbar_eq_zero_of_differentiableAt ?_
    have h1 : φ =ᶠ[𝓝 z] f := eventually_of_mem (hW.mem_nhds hz) hφf
    exact h1.differentiableAt_iff.2
      (hf.differentiableAt (hU.mem_nhds (hVU (subset_closure (hWV (subset_closure hz))))))
  have hDc : Continuous (dbar φ) := continuous_dbar hφ
  have hDs : HasCompactSupport (dbar φ) := by
    refine HasCompactSupport.intro hφc fun z hz => ?_
    have : fderiv ℝ φ z = 0 :=
      image_eq_zero_of_notMem_tsupport fun h' => hz (tsupport_fderiv_subset ℝ h')
    simp [dbar, this]
  have : CompleteSpace (alg K A).topologicalClosure :=
    (alg K A).isClosed_topologicalClosure.completeSpace_coe
  let F : ℂ → (alg K A).topologicalClosure := fun ζ => dbar φ ζ • resolvent (xB K A) ζ
  have hFc : Continuous F := by
    rw [continuous_iff_continuousAt]
    intro ζ
    by_cases hζ : ζ ∈ K
    · have h1 : F =ᶠ[𝓝 ζ] fun _ => 0 := by
        filter_upwards [hW.mem_nhds (hKW hζ)] with w hw
        simp [F, hD0 w hw]
      exact continuousAt_const.congr h1.symm
    · exact hDc.continuousAt.smul
        (spectrum.hasDerivAt_resolvent_const_left (mem_resolventSet hA hζ)).continuousAt
  have hFs : HasCompactSupport F := hDs.smul_right
  have hFi : Integrable F := hFc.integrable_of_hasCompactSupport hFs
  refine ⟨(-(2 * Real.pi : ℂ))⁻¹ • ((∫ ζ, F ζ : (alg K A).topologicalClosure) : C(K, ℂ)),
    Subalgebra.smul_mem _ (Subtype.prop _) _, fun z => ?_⟩
  let L : (alg K A).topologicalClosure →L[ℂ] ℂ :=
    (ContinuousMap.evalCLM ℂ z).comp (alg K A).topologicalClosure.toSubmodule.subtypeL
  have h1 : ((∫ ζ, F ζ : (alg K A).topologicalClosure) : C(K, ℂ)) z = ∫ ζ, L (F ζ) :=
    (L.integral_comp_comm hFi).symm
  have h2 (ζ : ℂ) : L (F ζ) = dbar φ ζ / (ζ - z) := by
    by_cases hζ : ζ ∈ K
    · simp [F, hD0 ζ (hKW hζ)]
    · have hr := mem_resolventSet hA hζ
      have h3 : (algebraMap ℂ _ ζ - xB K A) * resolvent (xB K A) ζ = 1 := by
        rw [spectrum.resolvent_eq hr]; exact hr.mul_val_inv
      have h4 : (ζ - (z : ℂ)) * ((resolvent (xB K A) ζ : (alg K A).topologicalClosure) : C(K, ℂ)) z = 1 :=
        congrArg (fun g : (alg K A).topologicalClosure => (g : C(K, ℂ)) z) h3
      have h5 : ζ - (z : ℂ) ≠ 0 := left_ne_zero_of_mul_eq_one h4
      show dbar φ ζ * ((resolvent (xB K A) ζ : (alg K A).topologicalClosure) : C(K, ℂ)) z = _
      rw [eq_div_iff h5, mul_assoc, mul_comm _ (ζ - (z : ℂ)), h4, mul_one]
  rw [ContinuousMap.smul_apply, h1]
  simp only [h2]
  rw [integral_dbar hφ hφc, hφf (hKW z.2), smul_eq_mul, inv_mul_cancel_left₀]
  simp [Real.pi_ne_zero]

end

/-- Q1505529, **Runge's theorem**: let `K` be a compact subset of the complex plane, `f` a function
holomorphic on an open set containing `K`, and `A` a set which contains at least one point of every
bounded connected component of the complement of `K`. Then `f` is the uniform limit on `K` of rational
functions all of whose poles lie in `A` (and outside `K`). -/
theorem runge {K U A : Set ℂ} {f : ℂ → ℂ} (hK : IsCompact K) (hU : IsOpen U) (hKU : K ⊆ U)
    (hf : DifferentiableOn ℂ f U)
    (hA : ∀ z ∉ K, Bornology.IsBounded (connectedComponentIn Kᶜ z) →
      (connectedComponentIn Kᶜ z ∩ A).Nonempty) :
    ∀ ε > 0, ∃ p q : ℂ[X], IsRationalWithPolesIn (A ∩ Kᶜ) p q ∧
      ∀ z ∈ K, ‖f z - p.eval z / q.eval z‖ < ε := by
  intro ε hε
  rcases K.eq_empty_or_nonempty with rfl | hne
  · exact ⟨0, 1, ⟨one_ne_zero, by simp⟩, by simp⟩
  have := isCompact_iff_compactSpace.1 hK
  have := hne.to_subtype
  obtain ⟨g, hg, hgf⟩ := mem_closure hK hU hKU hf hA
  obtain ⟨h, hh, hgh⟩ := Metric.mem_closure_iff.1 hg ε hε
  obtain ⟨p, q, hpq, e⟩ := exists_quotient hh
  refine ⟨p, q, hpq, fun z hz => ?_⟩
  have h1 := (ContinuousMap.dist_lt_iff hε).1 hgh ⟨z, hz⟩
  rwa [hgf, e, dist_eq_norm] at h1

/-- Q1505529, **Runge's theorem**, polynomial form: if the complement of the compact set `K` is connected,
every function holomorphic on an open set containing `K` is the uniform limit on `K` of polynomials. -/
theorem runge_polynomial {K U : Set ℂ} {f : ℂ → ℂ} (hK : IsCompact K) (hU : IsOpen U) (hKU : K ⊆ U)
    (hf : DifferentiableOn ℂ f U) (hc : IsConnected Kᶜ) :
    ∀ ε > 0, ∃ p : ℂ[X], ∀ z ∈ K, ‖f z - p.eval z‖ < ε := by
  intro ε hε
  obtain ⟨p, q, hpq, h⟩ := runge (A := ∅) hK hU hKU hf (fun z hz hb => by
    rw [hc.isPreconnected.connectedComponentIn hz] at hb
    have := hb.union hK.isBounded
    rw [compl_union_self] at this
    exact absurd this (NormedSpace.unbounded_univ ℂ ℂ)) ε hε
  have hdeg : q.degree = 0 := by
    by_contra h0
    obtain ⟨z, hz⟩ := Complex.exists_root (f := q) (by
      rw [degree_eq_natDegree hpq.1] at h0 ⊢
      exact_mod_cast Nat.pos_of_ne_zero (by exact_mod_cast h0))
    exact (hpq.2 z hz).1
  refine ⟨C (q.coeff 0)⁻¹ * p, fun z hz => ?_⟩
  have h1 := h z hz
  rw [eq_C_of_degree_eq_zero hdeg, eval_C] at h1
  rwa [eval_mul, eval_C, mul_comm, ← div_eq_mul_inv]

end Thousand.Runge
