import Mathlib.Analysis.Normed.Operator.Fredholm.Basic
import Mathlib.Analysis.Normed.Operator.Compact.FredholmAlternative
import Mathlib.Analysis.Normed.Operator.Compact.FiniteDimension
import Mathlib.Analysis.Normed.Operator.Banach
import Mathlib.Analysis.LocallyConvex.HahnBanach
import Mathlib.Analysis.RCLike.Lemmas

/-! # Atkinson's theorem -/

open Topology Module End
open LinearMap.FiniteRangeSetoid

namespace Thousand.Atkinson

variable {𝕜 E F : Type*} [RCLike 𝕜] [NormedAddCommGroup E] [NormedSpace 𝕜 E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace 𝕜 F] [CompleteSpace F]

/-- Between Banach spaces an operator with finite-dimensional kernel and cokernel is Fredholm. -/
theorem isFredholm_of_finite (u : E →L[𝕜] F) (h1 : FiniteDimensional 𝕜 u.ker)
    (h2 : FiniteDimensional 𝕜 (F ⧸ u.range)) : u.IsFredholm := by
  obtain ⟨P, hP⟩ : u.ker.ClosedComplemented := Submodule.ClosedComplemented.of_finiteDimensional _
  let N : Submodule 𝕜 E := P.ker
  have hNc : IsClosed (N : Set E) := P.isClosed_ker
  haveI : CompleteSpace N := hNc.completeSpace_coe
  obtain ⟨Y, hY⟩ := u.range.exists_isCompl
  haveI : FiniteDimensional 𝕜 Y := (Submodule.quotientEquivOfIsCompl _ _ hY).finiteDimensional
  haveI : CompleteSpace Y := FiniteDimensional.complete 𝕜 Y
  let w : (N × Y) →L[𝕜] F := (u.comp N.subtypeL).coprod Y.subtypeL
  have hw : ∀ n y, w (n, y) = u n + y := fun n y => rfl
  have hinj : w.ker = ⊥ := by
    rw [LinearMap.ker_eq_bot']
    rintro ⟨n, y⟩ h
    have h : u n + (y : F) = 0 := h
    have h3 : (y : F) ∈ u.range := by
      rw [eq_neg_of_add_eq_zero_right h, ← map_neg]; exact ⟨-(n : E), rfl⟩
    have h4 : (y : F) = 0 := Submodule.disjoint_def.1 hY.disjoint _ h3 y.2
    have h5 : u n = 0 := by rw [h4, add_zero] at h; exact h
    have h6 : (n : E) = 0 := by
      have h7 := hP ⟨n, h5⟩
      have h8 : P n = 0 := n.2
      rw [h8] at h7
      exact (congrArg Subtype.val h7).symm
    ext <;> simp [h4, h6]
  have hsurj : w.range = ⊤ := by
    rw [LinearMap.range_eq_top]
    intro z
    obtain ⟨r, ⟨x, rfl⟩, y, hy, rfl⟩ := Submodule.mem_sup.1 (hY.sup_eq_top ▸ Submodule.mem_top : z ∈ u.range ⊔ Y)
    refine ⟨(⟨x - P x, ?_⟩, ⟨y, hy⟩), ?_⟩
    · change P (x - P x) = 0
      rw [map_sub, hP, sub_self]
    · change u (x - P x) + y = u x + y
      rw [map_sub, show u (P x : E) = 0 from (P x).2, sub_zero]
  let e := ContinuousLinearEquiv.ofBijective w hinj hsurj
  have he : ∀ (n : N) (y : Y), e.symm (u n + y) = (n, y) := fun n y => by
    rw [← hw]; exact e.symm_apply_apply (n, y)
  let v : F →L[𝕜] E := N.subtypeL.comp ((ContinuousLinearMap.fst 𝕜 N Y).comp e.symm.toContinuousLinearMap)
  refine ContinuousLinearMap.IsFredholm.of_isQuasiInverse (v := v) ⟨?_, ?_⟩
  · change (v.toLinearMap ∘ₗ u.toLinearMap) ≈ LinearMap.id
    rw [equiv_iff_hasFiniteRange]
    have : v.toLinearMap ∘ₗ u.toLinearMap - LinearMap.id =
        -((u.ker.subtypeL.comp P : E →L[𝕜] E) : E →ₗ[𝕜] E) := by
      ext x
      have hx : P (x - P x) = 0 := by rw [map_sub, hP, sub_self]
      have h3 : e.symm (u (x - P x) + ((0 : Y) : F)) = (⟨x - P x, hx⟩, 0) := he ⟨x - P x, hx⟩ 0
      have h4 : u (x - P x) + ((0 : Y) : F) = u x := by
        rw [map_sub, show u (P x : E) = 0 from (P x).2]; simp
      change ((e.symm (u x)).1 : E) - x = -(P x : E)
      rw [h4] at h3
      rw [h3]; simp
    rw [this]
    exact (LinearMap.HasFiniteRange.comp_left (u := (P : E →ₗ[𝕜] u.ker)) (by simp) u.ker.subtype).neg
  · change (u.toLinearMap ∘ₗ v.toLinearMap) ≈ LinearMap.id
    rw [equiv_iff_hasFiniteRange]
    have : u.toLinearMap ∘ₗ v.toLinearMap - LinearMap.id =
        -(Y.subtype ∘ₗ (LinearMap.snd 𝕜 N Y ∘ₗ e.symm.toLinearMap)) := by
      ext z
      change u ((e.symm z).1 : E) - z = -((e.symm z).2 : F)
      have h3 : u ((e.symm z).1 : E) + ((e.symm z).2 : F) = z := e.apply_symm_apply z
      rw [sub_eq_iff_eq_add, neg_add_eq_sub, eq_sub_iff_add_eq]; exact h3
    rw [this]
    exact (LinearMap.HasFiniteRange.comp_left (by simp) Y.subtype).neg

/-- Riesz: `1 - K` is Fredholm for compact `K`. -/
theorem isFredholm_one_sub {K : E →L[𝕜] E} (hK : IsCompactOperator K) : (1 - K).IsFredholm := by
  have hmem : ∀ x, x ∈ (1 - K).ker ↔ K x = x := fun x => by
    change x - K x = 0 ↔ _
    rw [sub_eq_zero, eq_comm]
  have hfin : FiniteDimensional 𝕜 (1 - K).ker := by
    refine FiniteDimensional.of_isCompactOperator_id (𝕜 := 𝕜) ?_
    have h1 : IsCompactOperator (K ∘ (1 - K).ker.subtypeL) := hK.comp_clm _
    have h2 := IsCompactOperator.codRestrict (V := (1 - K).ker)
      (f := (K.comp (1 - K).ker.subtypeL : (1 - K).ker →ₗ[𝕜] E)) h1
      (fun x => by rw [hmem]; change K (K x) = K x; exact congrArg K ((hmem x).1 x.2)) (1 - K).isClosed_ker
    convert h2 using 1
    ext x
    exact ((hmem x).1 x.2).symm
  refine isFredholm_of_finite _ hfin ?_
  by_contra hinf
  have hrank : Module.rank 𝕜 (1 - K).ker ≤ Module.rank 𝕜 (E ⧸ (1 - K).range) :=
    (Module.rank_lt_aleph0 𝕜 _).le.trans (by
      rw [← not_lt, Module.rank_lt_aleph0_iff]; exact hinf)
  obtain ⟨f, hf⟩ := rank_le_iff_exists_linearMap.1 hrank
  obtain ⟨g, hg⟩ := Module.projective_lifting_property (1 - K).range.mkQ f (Submodule.mkQ_surjective _)
  obtain ⟨P, hP⟩ : (1 - K).ker.ClosedComplemented := Submodule.ClosedComplemented.of_finiteDimensional _
  let G : E →L[𝕜] E := (LinearMap.toContinuousLinearMap g).comp P
  have hG : IsCompactOperator G :=
    ((isCompactOperator_id (E := (1 - K).ker)).comp_clm P).clm_comp (LinearMap.toContinuousLinearMap g)
  have hgf : ∀ x, (1 - K).range.mkQ (x - (K - G) x) = f (P x) := fun x => by
    have h1 : x - (K - G) x = (1 - K) x + g (P x) := by
      change x - (K x - g (P x)) = x - K x + g (P x); abel
    have h2 : (1 - K).range.mkQ ((1 - K) x) = 0 := (Submodule.Quotient.mk_eq_zero _).2 ⟨x, rfl⟩
    rw [h1, map_add, h2, zero_add]; exact LinearMap.congr_fun hg (P x)
  rcases (hK.sub hG).hasEigenvalue_or_mem_resolventSet (T := K - G) (one_ne_zero (α := 𝕜)) with h | h
  · obtain ⟨x, hx⟩ := h.exists_hasEigenvector
    have h1 : (K - G) x = x := by simpa using hx.apply_eq_smul
    have h2 := hgf x
    rw [h1, sub_self, map_zero] at h2
    have h3 : P x = 0 := hf (by rw [← h2, map_zero])
    have h4 : G x = 0 := by change g (P x) = 0; rw [h3, map_zero]
    have h5 : K x = x := by
      have : K x - G x = x := h1
      rwa [h4, sub_zero] at this
    have h6 := hP ⟨x, (hmem x).2 h5⟩
    rw [h3] at h6
    exact hx.2 (congrArg Subtype.val h6).symm
  · rw [spectrum.mem_resolventSet_iff, map_one] at h
    obtain ⟨S, hS⟩ := h
    have hsurj : Function.Surjective f := fun q => by
      obtain ⟨y, rfl⟩ := Submodule.mkQ_surjective _ q
      refine ⟨P ((↑S⁻¹ : E →L[𝕜] E) y), ?_⟩
      rw [← hgf]
      congr 1
      have h1 : (S : E →L[𝕜] E) ((↑S⁻¹ : E →L[𝕜] E) y) = y :=
        congrArg (fun L : E →L[𝕜] E => L y) S.mul_inv
      rw [hS] at h1; exact h1
    exact hinf (Module.Finite.of_surjective f hsurj)

/-- A continuous operator with finite-dimensional range is compact. -/
lemma isCompactOperator_of_finiteRange {w : E →L[𝕜] F} (h : LinearMap.HasFiniteRange w.toLinearMap) :
    IsCompactOperator w := by
  haveI : FiniteDimensional 𝕜 w.range := Module.Finite.iff_fg.2 (LinearMap.hasFiniteRange_iff_range.1 h)
  haveI : LocallyCompactSpace w.range := by
    haveI := FiniteDimensional.proper 𝕜 w.range; infer_instance
  let w' : E →L[𝕜] w.range := w.codRestrict _ fun x => ⟨x, rfl⟩
  exact ((isCompactOperator_id (E := w.range)).comp_clm w').clm_comp w.range.subtypeL

/-- The meaning of Mathlib's `IsFredholm` between Banach spaces: closed range and finite-dimensional kernel
and cokernel. -/
theorem isFredholm_iff (u : E →L[𝕜] F) : u.IsFredholm ↔
    IsClosed (u.range : Set F) ∧ FiniteDimensional 𝕜 u.ker ∧ FiniteDimensional 𝕜 (F ⧸ u.range) :=
  ⟨fun h => ⟨h.isClosed_range, h.finite_ker, h.finite_coker⟩, fun h => isFredholm_of_finite u h.2.1 h.2.2⟩

/-- Q4815899, **Atkinson's theorem**: a bounded operator `u : E → F` between real or complex Banach spaces is
Fredholm (closed range, finite-dimensional kernel and cokernel) if and only if it is invertible modulo
compact operators: there is a bounded operator `v : F → E` such that `v u - 1` and `u v - 1` are compact. -/
theorem atkinson (u : E →L[𝕜] F) : u.IsFredholm ↔ ∃ v : F →L[𝕜] E,
    IsCompactOperator (v.comp u - ContinuousLinearMap.id 𝕜 E) ∧
    IsCompactOperator (u.comp v - ContinuousLinearMap.id 𝕜 F) := by
  constructor
  · intro h
    obtain ⟨v, h1, h2⟩ := ContinuousLinearMap.isFredholm_iff_exists_isQuasiInverse.1 h
    refine ⟨v, isCompactOperator_of_finiteRange ?_, isCompactOperator_of_finiteRange ?_⟩
    · exact equiv_iff_hasFiniteRange.1 h1.equiv
    · exact equiv_iff_hasFiniteRange.1 h2.equiv
  · rintro ⟨v, h1, h2⟩
    have hvu : (v.comp u).IsFredholm := by
      have := isFredholm_one_sub (K := -(v.comp u - ContinuousLinearMap.id 𝕜 E)) h1.neg
      convert this using 1; ext x; simp
    have huv : (u.comp v).IsFredholm := by
      have := isFredholm_one_sub (K := -(u.comp v - ContinuousLinearMap.id 𝕜 F)) h2.neg
      convert this using 1; ext x; simp
    refine isFredholm_of_finite u ?_ ?_
    · haveI := hvu.finite_ker
      have hle : u.ker ≤ (v.comp u).ker := fun x hx => by
        change v (u x) = 0
        rw [show u x = 0 from hx, map_zero]
      exact Submodule.finiteDimensional_of_le hle
    · haveI : FiniteDimensional 𝕜 (F ⧸ (u.comp v).range) := huv.finite_coker
      have hle : (u.comp v).range ≤ u.range := by rintro _ ⟨x, rfl⟩; exact ⟨v x, rfl⟩
      exact Module.Finite.of_surjective (Submodule.factor hle) (Submodule.factor_surjective hle)

end Thousand.Atkinson
