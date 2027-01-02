import Mathlib.RingTheory.Nullstellensatz
import Mathlib.RingTheory.Ideal.KrullsHeightTheorem
import Mathlib.RingTheory.KrullDimension.Field
import Mathlib.RingTheory.KrullDimension.Polynomial
import Mathlib.RingTheory.MvPolynomial.Homogeneous
import Mathlib.NumberTheory.FunctionField
import Mathlib.Tactic

/-! # Tsen's theorem -/

open MvPolynomial

namespace Thousand.Algebra3Tsen

section dimension

variable {k : Type*} [Field k] [IsAlgClosed k] {σ : Type*} [Fintype σ]

/-- Translation by `a`. -/
noncomputable def transl (a : σ → k) : MvPolynomial σ k ≃ₐ[k] MvPolynomial σ k :=
  AlgEquiv.ofAlgHom (aeval fun i => X i + C (a i)) (aeval fun i => X i - C (a i))
    (by ext i; simp [algebraMap_eq]) (by ext i; simp [algebraMap_eq])

theorem aeval_transl (a x : σ → k) (p : MvPolynomial σ k) : aeval x (transl a p) = aeval (x + a) p := by
  have : ((aeval x).comp (transl a).toAlgHom : MvPolynomial σ k →ₐ[k] k) = aeval (x + a) := by
    ext i; simp [transl]
  exact DFunLike.congr_fun this p

theorem height_point (a : σ → k) :
    (vanishingIdeal k {a} : Ideal (MvPolynomial σ k)).height = (vanishingIdeal k {(0 : σ → k)}).height := by
  have h1 : (vanishingIdeal k {a} : Ideal (MvPolynomial σ k)) =
      (vanishingIdeal k {(0 : σ → k)}).comap (transl a).toRingEquiv := by
    ext p
    rw [mem_vanishingIdeal_singleton_iff, Ideal.mem_comap, mem_vanishingIdeal_singleton_iff]
    change _ ↔ aeval (0 : σ → k) (transl a p) = 0
    rw [aeval_transl, zero_add]
  rw [h1, RingEquiv.height_comap]

/-- Polynomials without constant term in more variables than equations have a common zero other than `0`. -/
theorem exists_common_zero {τ : Type*} [Fintype τ] (g : τ → MvPolynomial σ k) (h0 : ∀ j, aeval (0 : σ → k) (g j) = 0)
    (hcard : Fintype.card τ < Fintype.card σ) : ∃ x : σ → k, x ≠ 0 ∧ ∀ j, aeval x (g j) = 0 := by
  classical
  by_contra! hno
  set I : Ideal (MvPolynomial σ k) := Ideal.span ((Finset.univ.image g : Finset _) : Set (MvPolynomial σ k)) with hI
  have hz : zeroLocus k I = {(0 : σ → k)} := by
    rw [hI, zeroLocus_span]
    ext x
    simp only [Set.mem_setOf_eq, Set.mem_singleton_iff, Finset.coe_image, Finset.coe_univ, Set.image_univ,
      Set.forall_mem_range]
    constructor
    · intro hx
      by_contra hne
      obtain ⟨j, hj⟩ := hno x hne
      exact hj (hx j)
    · rintro rfl; exact h0
  have hrad := vanishingIdeal_zeroLocus_eq_radical (K := k) I
  rw [hz] at hrad
  have hmin : vanishingIdeal k {(0 : σ → k)} ∈ I.minimalPrimes := by
    refine ⟨⟨inferInstance, by rw [hrad]; exact Ideal.le_radical⟩, fun q hq _ => ?_⟩
    rw [hrad]; exact hq.1.radical_le_iff.2 hq.2
  have h1 : (vanishingIdeal k {(0 : σ → k)}).height ≤ (Fintype.card τ : ℕ∞) := by
    refine (Ideal.height_le_card_of_mem_minimalPrimes_span_finset hmin).trans ?_
    exact_mod_cast Finset.card_image_le
  have h2 : ringKrullDim (MvPolynomial σ k) ≤ ((Fintype.card τ : ℕ∞) : WithBot ℕ∞) := by
    rw [ringKrullDim_le_iff_isMaximal_height_le]
    intro m hm
    obtain ⟨a, rfl⟩ := (isMaximal_iff_eq_vanishingIdeal_singleton (K := k)).1 hm
    rw [height_point]
    exact_mod_cast h1
  rw [MvPolynomial.ringKrullDim_of_isNoetherianRing_of_finite, ringKrullDim_eq_zero_of_field, zero_add,
    Nat.card_eq_fintype_card] at h2
  have h3 : Fintype.card σ ≤ Fintype.card τ := by exact_mod_cast h2
  omega

end dimension

section polynomials

variable {k : Type*} [Field k] [IsAlgClosed k]

theorem aeval_zero_of_homogeneous {R S σ : Type*} [CommRing R] [CommRing S] [Algebra R S] {f : MvPolynomial σ R} {d : ℕ}
    (hd : 0 < d) (hf : f.IsHomogeneous d) : aeval (0 : σ → S) f = 0 := by
  have h := hf.aeval_smul (S := S) 0 0
  rwa [zero_smul, zero_pow hd.ne', zero_smul] at h

/-- Systems of forms of degree `d` over `k[t]` in more than `r d` variables have a common zero. -/
theorem system_poly {ι τ : Type*} [Fintype ι] [Fintype τ] {d : ℕ} (hd : 0 < d) (f : τ → MvPolynomial ι (Polynomial k))
    (hf : ∀ l, (f l).IsHomogeneous d) (hcard : Fintype.card τ * d < Fintype.card ι) :
    ∃ x : ι → Polynomial k, x ≠ 0 ∧ ∀ l, aeval x (f l) = 0 := by
  classical
  -- a bound for the degrees of the coefficients
  obtain ⟨c, hc⟩ : ∃ c, ∀ l m, ((f l).coeff m).natDegree ≤ c := by
    refine ⟨Finset.univ.sup fun l => (f l).support.sup fun m => ((f l).coeff m).natDegree, fun l m => ?_⟩
    by_cases hm : m ∈ (f l).support
    · exact (Finset.le_sup (f := fun m => ((f l).coeff m).natDegree) hm).trans
        (Finset.le_sup (f := fun l => (f l).support.sup fun m => ((f l).coeff m).natDegree) (Finset.mem_univ l))
    · rw [notMem_support_iff.1 hm]; simp
  set N := Fintype.card τ * (c + 1) with hN
  let σ := ι × Fin (N + 1)
  -- the generic point
  let y : ι → Polynomial (MvPolynomial σ k) := fun i => ∑ j : Fin (N + 1), Polynomial.C (X (i, j)) * Polynomial.X ^ (j : ℕ)
  let φ : Polynomial k →+* Polynomial (MvPolynomial σ k) := Polynomial.mapRingHom C
  let G : τ → Polynomial (MvPolynomial σ k) := fun l => eval₂ φ y (f l)
  have hdeg (l) : (G l).natDegree ≤ d * N + c := by
    change (eval₂ φ y (f l)).natDegree ≤ _
    rw [eval₂_eq]
    refine Polynomial.natDegree_sum_le_of_forall_le _ _ fun m hm => ?_
    refine Polynomial.natDegree_mul_le.trans ?_
    have h1 : (φ ((f l).coeff m)).natDegree ≤ c := (Polynomial.natDegree_map_le).trans (hc l m)
    have h2 : (∏ i ∈ m.support, y i ^ m i).natDegree ≤ d * N := by
      refine (Polynomial.natDegree_prod_le _ _).trans ?_
      have h3 : ∀ i, (y i).natDegree ≤ N := fun i =>
        Polynomial.natDegree_sum_le_of_forall_le _ _ fun j _ =>
          (Polynomial.natDegree_C_mul_X_pow_le _ _).trans (Nat.lt_succ_iff.1 j.2)
      have h4 : ∑ i ∈ m.support, m i = d := by
        have := hf l (mem_support_iff.1 hm)
        rw [← this, Finsupp.weight_apply, Finsupp.sum]; simp
      calc ∑ i ∈ m.support, (y i ^ m i).natDegree ≤ ∑ i ∈ m.support, m i * N :=
            Finset.sum_le_sum fun i _ => Polynomial.natDegree_pow_le.trans (Nat.mul_le_mul_left _ (h3 i))
        _ = d * N := by rw [← Finset.sum_mul, h4]
    omega
  -- specialisation
  have hspec (a : σ → k) (l : τ) : (G l).map (aeval a : MvPolynomial σ k →ₐ[k] k).toRingHom =
      aeval (fun i => ∑ j : Fin (N + 1), Polynomial.C (a (i, j)) * Polynomial.X ^ (j : ℕ)) (f l) := by
    change Polynomial.mapRingHom _ (eval₂ φ y (f l)) = _
    rw [hom_eval₂, aeval_def]
    congr 1
    · refine RingHom.ext fun p => ?_
      change Polynomial.map _ (Polynomial.map _ p) = p
      rw [Polynomial.map_map]
      have : ((aeval a : MvPolynomial σ k →ₐ[k] k).toRingHom.comp C) = RingHom.id k := by
        ext x; simp
      rw [this, Polynomial.map_id]
    · funext i
      change Polynomial.map _ (∑ j : Fin (N + 1), _) = _
      rw [Polynomial.map_sum]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [Polynomial.map_mul, Polynomial.map_pow, Polynomial.map_X, Polynomial.map_C]
      simp
  obtain ⟨a, ha0, ha⟩ := exists_common_zero (k := k) (σ := σ) (τ := τ × Fin (d * N + c + 1))
    (fun q => (G q.1).coeff q.2) (fun q => by
      have h1 := congrArg (fun p => p.coeff (q.2 : ℕ)) (hspec 0 q.1)
      simp only [Polynomial.coeff_map] at h1
      refine h1.trans ?_
      have h2 : (fun i : ι => ∑ j : Fin (N + 1), Polynomial.C ((0 : σ → k) (i, j)) * Polynomial.X ^ (j : ℕ)) = 0 := by
        funext i; simp
      rw [h2, aeval_zero_of_homogeneous hd (hf q.1), Polynomial.coeff_zero]) (by
      simp only [σ, Fintype.card_prod, Fintype.card_fin]
      have h1 : (Fintype.card τ * d + 1) * (N + 1) ≤ Fintype.card ι * (N + 1) := Nat.mul_le_mul_right _ hcard
      refine lt_of_lt_of_le ?_ h1
      have h2 : Fintype.card τ * (d * N + c + 1) = Fintype.card τ * d * N + N := by rw [hN]; ring
      rw [h2]; ring_nf; omega)
  refine ⟨fun i => ∑ j : Fin (N + 1), Polynomial.C (a (i, j)) * Polynomial.X ^ (j : ℕ), ?_, fun l => ?_⟩
  · intro h
    refine ha0 (funext fun ⟨i, j⟩ => ?_)
    have h1 := congrArg (fun p : Polynomial k => p.coeff (j : ℕ)) (congrFun h i)
    simp only [Polynomial.finsetSum_coeff, Polynomial.coeff_C_mul, Polynomial.coeff_X_pow, Pi.zero_apply,
      Polynomial.coeff_zero] at h1
    rw [Finset.sum_eq_single j (fun b _ hb => by rw [if_neg (fun h => hb (Fin.ext h.symm)), mul_zero]) (by simp)] at h1
    simpa using h1
  · rw [← hspec]
    ext e
    rw [Polynomial.coeff_map, Polynomial.coeff_zero]
    by_cases he : e < d * N + c + 1
    · exact ha (l, ⟨e, he⟩)
    · rw [Polynomial.coeff_eq_zero_of_natDegree_lt (by have := hdeg l; omega), map_zero]

/-- The same over the field of rational functions. -/
theorem system_ratFunc {K : Type*} [Field K] [Algebra (Polynomial k) K] [IsFractionRing (Polynomial k) K]
    {ι τ : Type*} [Fintype ι] [Fintype τ] {d : ℕ} (hd : 0 < d) (f : τ → MvPolynomial ι K)
    (hf : ∀ l, (f l).IsHomogeneous d) (hcard : Fintype.card τ * d < Fintype.card ι) :
    ∃ x : ι → K, x ≠ 0 ∧ ∀ l, aeval x (f l) = 0 := by
  classical
  have hinj : Function.Injective (algebraMap (Polynomial k) K) := IsFractionRing.injective _ _
  have h1 (l) : ∃ (s : Polynomial k) (g : MvPolynomial ι (Polynomial k)), s ≠ 0 ∧ g.IsHomogeneous d ∧
      g.map (algebraMap (Polynomial k) K) = C (algebraMap _ K s) * f l := by
    obtain ⟨s, hs⟩ := IsLocalization.exist_integer_multiples (nonZeroDivisors (Polynomial k)) (f l).support
      fun m => (f l).coeff m
    choose! u hu using hs
    have h2 : (∑ m ∈ (f l).support, monomial m (u m)).map (algebraMap (Polynomial k) K) =
        C (algebraMap (Polynomial k) K (s : Polynomial k)) * f l := by
      rw [map_sum]
      conv_rhs => rw [(f l).as_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun m hm => ?_
      rw [map_monomial, hu m hm, C_mul_monomial, Algebra.smul_def]
    refine ⟨s, _, nonZeroDivisors.ne_zero s.2, ?_, h2⟩
    refine IsHomogeneous.sum _ _ _ fun m hm => isHomogeneous_monomial _ ?_
    have := hf l (mem_support_iff.1 hm)
    rw [← this, Finsupp.weight_apply, Finsupp.degree_apply, Finsupp.sum]; simp
  choose s g hs hg hgf using h1
  obtain ⟨x, hx0, hx⟩ := system_poly hd g hg hcard
  refine ⟨fun i => algebraMap _ K (x i), fun h => hx0 (funext fun i => hinj ?_), fun l => ?_⟩
  · rw [Pi.zero_apply, map_zero]; exact congrFun h i
  · have h2 := congrArg (algebraMap (Polynomial k) K) (hx l)
    rw [map_zero, aeval_def, hom_eval₂, Algebra.algebraMap_self, RingHom.comp_id] at h2
    have h3 := congrArg (eval fun i => algebraMap _ K (x i)) (hgf l)
    rw [eval_map, map_mul, eval_C] at h3
    have h4 : eval₂ (algebraMap (Polynomial k) K) (fun i => algebraMap _ K (x i)) (g l) = 0 := h2
    rw [h4] at h3
    have h5 := (mul_eq_zero.1 h3.symm).resolve_left (fun h => hs l ((map_eq_zero_iff _ hinj).1 h))
    rw [aeval_def, Algebra.algebraMap_self, eval₂_id]; exact h5

end polynomials

/-- Q7849521, **Tsen's theorem**: let `k` be an algebraically closed field and let `F` be the function field of
an algebraic curve over `k`, that is, a finite extension of the field `k(t)` of rational functions. Then `F` is
quasi-algebraically closed: every homogeneous polynomial over `F` of degree `d ≥ 1` in `n > d` variables has a
zero other than `0`. -/
theorem tsen (k F : Type*) [Field k] [IsAlgClosed k] [Field F] [Algebra (RatFunc k) F] [FunctionField k F]
    {n d : ℕ} (hd : 0 < d) (hn : d < n) (f : MvPolynomial (Fin n) F) (hf : f.IsHomogeneous d) :
    ∃ x : Fin n → F, x ≠ 0 ∧ aeval x f = 0 := by
  classical
  let K := RatFunc k
  let e := Module.finBasis K F
  let r := Module.finrank K F
  have hr : 0 < r := Module.finrank_pos
  -- the form in the coordinates
  let f' : MvPolynomial (Fin n × Fin r) F := aeval (fun i => ∑ j, C (e j) * X (i, j)) f
  have hf' : f'.IsHomogeneous d := by
    have := hf.aeval (fun i => ∑ j, C (e j) * X (i, j) : Fin n → MvPolynomial (Fin n × Fin r) F) (n := 1) fun i =>
      IsHomogeneous.sum _ _ _ fun j _ => by
        simpa using (isHomogeneous_C (Fin n × Fin r) (e j)).mul (isHomogeneous_X F (i, j))
    rwa [one_mul] at this
  let h : Fin r → MvPolynomial (Fin n × Fin r) K := fun l => ∑ m ∈ f'.support, monomial m (e.repr (f'.coeff m) l)
  have hh (l) : (h l).IsHomogeneous d := by
    refine IsHomogeneous.sum _ _ _ fun m hm => isHomogeneous_monomial _ ?_
    have := hf' (mem_support_iff.1 hm)
    rw [← this, Finsupp.weight_apply, Finsupp.degree_apply, Finsupp.sum]; simp
  obtain ⟨y, hy0, hy⟩ := system_ratFunc (k := k) (K := K) hd h hh (by
    simp only [Fintype.card_prod, Fintype.card_fin]
    rw [mul_comm]; exact Nat.mul_lt_mul_of_pos_right hn hr)
  refine ⟨fun i => ∑ j, y (i, j) • e j, fun h0 => hy0 (funext fun ⟨i, j⟩ => ?_), ?_⟩
  · exact Fintype.linearIndependent_iff.1 e.linearIndependent (fun j => y (i, j)) (congrFun h0 i) j
  · have h1 : aeval (fun i => ∑ j, y (i, j) • e j) f = aeval (fun p => algebraMap K F (y p)) f' := by
      have hA : (aeval (fun p => algebraMap K F (y p)) : MvPolynomial (Fin n × Fin r) F →ₐ[F] F).comp
          (aeval (fun i => ∑ j, C (e j) * X (i, j))) = aeval (fun i => ∑ j, y (i, j) • e j) := by
        refine algHom_ext fun i => ?_
        rw [AlgHom.comp_apply, aeval_X, aeval_X, map_sum]
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [map_mul, aeval_X, Algebra.smul_def, mul_comm]
        congr 1
        exact aeval_C _ _
      exact (DFunLike.congr_fun hA f).symm
    have h2 : aeval (fun p => algebraMap K F (y p)) f' = ∑ l, aeval y (h l) • e l := by
      rw [aeval_def, eval₂_eq]
      simp only [h, map_sum, aeval_monomial, Finset.sum_smul]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun m _ => ?_
      conv_lhs => rw [Algebra.algebraMap_self, RingHom.id_apply, ← e.sum_repr (f'.coeff m), Finset.sum_mul]
      refine Finset.sum_congr rfl fun l _ => ?_
      rw [Algebra.algebraMap_self, RingHom.id_apply, Algebra.smul_def, Algebra.smul_def, map_mul, Finsupp.prod, map_prod]
      simp only [map_pow]
      ring
    rw [h1, h2]
    exact Finset.sum_eq_zero fun l _ => by rw [hy l, zero_smul]

end Thousand.Algebra3Tsen
