import Mathlib.Analysis.CStarAlgebra.GelfandNaimarkSegal
import Mathlib.Analysis.CStarAlgebra.Hom
import Mathlib.Analysis.CStarAlgebra.ContinuousLinearMap
import Mathlib.Analysis.Normed.Lp.lpHolder
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Analysis.LocallyConvex.Separation

/-! # The Gelfand–Naimark theorem

Every C*-algebra has an isometric *-representation on a Hilbert space. The GNS construction is in Mathlib;
here we add enough positive functionals (by Hahn–Banach separation from the cone of positive elements) and
the direct sum of representations. -/

open scoped ComplexOrder InnerProductSpace ComplexConjugate

namespace Thousand.GelfandNaimark

universe u

section Functional

variable {A : Type u} [NonUnitalCStarAlgebra A] [PartialOrder A] [StarOrderedRing A]

/-- The hermitian part of a functional, `b ↦ (f b + conj (f b*)) / 2`. -/
noncomputable def hermPart (f : StrongDual ℂ A) : A →ₗ[ℂ] ℂ where
  toFun b := (f b + conj (f (star b))) / 2
  map_add' a b := by simp only [star_add, map_add]; ring
  map_smul' c a := by
    simp only [star_smul, map_smul, smul_eq_mul, map_mul, RingHom.id_apply, Complex.star_def,
      Complex.conj_conj]
    ring

/-- For every nonzero positive element there is a positive functional that does not vanish on it. -/
lemma exists_positive_functional {x : A} (hx : 0 ≤ x) (hx0 : x ≠ 0) :
    ∃ f : A →ₚ[ℂ] ℂ, f x ≠ 0 := by
  have hconv : Convex ℝ {a : A | 0 ≤ a} := fun a ha b hb s t hs ht _ =>
    add_nonneg (smul_nonneg hs ha) (smul_nonneg ht hb)
  have hnot : -x ∉ {a : A | 0 ≤ a} := fun h => hx0 (le_antisymm (neg_nonneg.1 h) hx)
  obtain ⟨f, u, hfx, hf⟩ := RCLike.geometric_hahn_banach_point_closed (𝕜 := ℂ) hconv
    CStarAlgebra.isClosed_nonneg hnot
  have hu : u < 0 := by simpa using hf 0 (le_refl (0 : A))
  have hpos : ∀ b : A, 0 ≤ b → 0 ≤ (f b).re := by
    intro b hb
    by_contra hneg
    push Not at hneg
    have h1 := hf ((u / (f b).re) • b) (smul_nonneg (div_nonneg_of_nonpos hu.le hneg.le) hb)
    have h2 : f ((u / (f b).re) • b) = ((u / (f b).re : ℝ) : ℂ) * f b := by
      rw [← Complex.coe_smul, map_smul, smul_eq_mul]
    rw [h2, RCLike.re_eq_complex_re, Complex.re_ofReal_mul, div_mul_cancel₀ _ hneg.ne] at h1
    exact lt_irrefl _ h1
  have hval : ∀ b : A, 0 ≤ b → hermPart f b = ((f b).re : ℂ) := by
    intro b hb
    change (f b + conj (f (star b))) / 2 = _
    rw [(IsSelfAdjoint.of_nonneg hb).star_eq, Complex.add_conj]
    push_cast; ring
  refine ⟨PositiveLinearMap.mk₀ (hermPart f) fun b hb => ?_, ?_⟩
  · rw [hval b hb]; exact_mod_cast hpos b hb
  · change hermPart f x ≠ 0
    rw [hval x hx]
    have h1 : -(f x).re < u := by simpa using hfx
    have h2 : 0 < (f x).re := by linarith
    exact_mod_cast h2.ne'

/-- The GNS representations separate the points: for `a ≠ 0` there is a positive functional whose GNS
representation does not vanish at `a`. -/
lemma exists_gns_ne_zero {a : A} (ha : a ≠ 0) :
    ∃ f : A →ₚ[ℂ] ℂ, f.gnsNonUnitalStarAlgHom a ≠ 0 := by
  have h1 : a * star a ≠ 0 := by simpa using ha
  set x := star (a * star a) * (a * star a) with hx
  have h2 : x ≠ 0 := by rw [hx]; simpa only [ne_eq, CStarRing.star_mul_self_eq_zero_iff] using h1
  obtain ⟨f, hf⟩ := exists_positive_functional (star_mul_self_nonneg (a * star a)) h2
  refine ⟨f, fun h0 => hf ?_⟩
  have h3 : f.gnsNonUnitalStarAlgHom a (f.toPreGNS (star a) : f.PreGNS) = 0 := by rw [h0]; rfl
  rw [PositiveLinearMap.gnsNonUnitalStarAlgHom_apply_coe] at h3
  have h4 : ‖f.leftMulMapPreGNS a (f.toPreGNS (star a))‖ = 0 := by
    rw [← UniformSpace.Completion.norm_coe, h3, norm_zero]
  have h5 := f.preGNS_norm_sq (f.leftMulMapPreGNS a (f.toPreGNS (star a)))
  rw [h4] at h5
  simpa using h5.symm

end Functional

section DirectSum

variable {A : Type u} [NonUnitalCStarAlgebra A] {ι : Type u} {H : ι → Type u}
  [∀ i, NormedAddCommGroup (H i)] [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]

/-- The direct sum of *-representations, on the Hilbert sum of the spaces. -/
noncomputable def directSum (π : ∀ i, A →⋆ₙₐ[ℂ] (H i →L[ℂ] H i)) :
    A →⋆ₙₐ[ℂ] (lp H 2 →L[ℂ] lp H 2) where
  toFun a := lp.mapCLM 2 (fun i => π i a) (norm_nonneg a)
    fun i => NonUnitalStarAlgHom.norm_apply_le (π i) a
  map_smul' c a := by ext v i; simp
  map_zero' := by ext v i; simp
  map_add' a b := by ext v i; simp
  map_mul' a b := by ext v i; simp
  map_star' a := by
    refine (ContinuousLinearMap.eq_adjoint_iff _ _).2 fun v w => ?_
    rw [lp.inner_eq_tsum, lp.inner_eq_tsum]
    refine tsum_congr fun i => ?_
    simp only [lp.coe_mapCLM_apply, map_star, ContinuousLinearMap.star_eq_adjoint,
      ContinuousLinearMap.adjoint_inner_left]

lemma directSum_apply (π : ∀ i, A →⋆ₙₐ[ℂ] (H i →L[ℂ] H i)) (a : A) (v : lp H 2) (i : ι) :
    directSum π a v i = π i a (v i) := rfl

lemma directSum_ne_zero (π : ∀ i, A →⋆ₙₐ[ℂ] (H i →L[ℂ] H i)) {a : A} {i : ι} (h : π i a ≠ 0) :
    directSum π a ≠ 0 := by
  classical
  intro h0
  refine h (ContinuousLinearMap.ext fun w => ?_)
  have h1 := directSum_apply π a (lp.single 2 i w) i
  rw [h0] at h1
  simpa using h1.symm

end DirectSum

/-- Q2226682, **Gelfand–Naimark theorem**: every C*-algebra `A` (unital or not) is isometrically
*-isomorphic to a (norm closed) *-algebra of bounded operators on a Hilbert space: there are a complex
Hilbert space `H` and an isometric *-homomorphism from `A` to the bounded operators on `H`. -/
theorem gelfand_naimark (A : Type u) [NonUnitalCStarAlgebra A] :
    ∃ (H : Type u) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H)
      (π : A →⋆ₙₐ[ℂ] (H →L[ℂ] H)), Isometry π := by
  letI := CStarAlgebra.spectralOrder A
  haveI := CStarAlgebra.spectralOrderedRing A
  choose f hf using fun a : {a : A // a ≠ 0} => exists_gns_ne_zero a.2
  let π := directSum fun a => (f a).gnsNonUnitalStarAlgHom
  refine ⟨_, inferInstance, inferInstance, inferInstance, π, NonUnitalStarAlgHom.isometry π ?_⟩
  refine (injective_iff_map_eq_zero π).2 fun a ha => ?_
  by_contra h0
  exact directSum_ne_zero (fun a => (f a).gnsNonUnitalStarAlgHom) (hf ⟨a, h0⟩) ha

/-- The Gelfand–Naimark theorem for unital C*-algebras: the isometric representation can be chosen
unital. -/
theorem gelfand_naimark_unital (A : Type u) [CStarAlgebra A] :
    ∃ (H : Type u) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H)
      (π : A →⋆ₐ[ℂ] (H →L[ℂ] H)), Isometry π := by
  letI := CStarAlgebra.spectralOrder A
  haveI := CStarAlgebra.spectralOrderedRing A
  choose f hf using fun a : {a : A // a ≠ 0} => exists_gns_ne_zero a.2
  let π₀ := directSum fun a => (f a).gnsNonUnitalStarAlgHom
  have h1 : π₀ 1 = 1 := by
    ext v i
    rw [directSum_apply]
    change (f i).gnsStarAlgHom 1 (v i) = _
    rw [map_one]; rfl
  let π : A →⋆ₐ[ℂ] _ :=
    { π₀ with
      map_one' := h1
      commutes' := fun r => by
        change π₀ (algebraMap ℂ A r) = _
        rw [Algebra.algebraMap_eq_smul_one, Algebra.algebraMap_eq_smul_one, map_smul, h1] }
  refine ⟨_, inferInstance, inferInstance, inferInstance, π, NonUnitalStarAlgHom.isometry π ?_⟩
  refine (injective_iff_map_eq_zero π).2 fun a ha => ?_
  by_contra h0
  exact directSum_ne_zero (fun a => (f a).gnsNonUnitalStarAlgHom) (hf ⟨a, h0⟩) ha

end Thousand.GelfandNaimark
