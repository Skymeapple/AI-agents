import Mathlib.Algebra.Polynomial.Laurent
import Mathlib.LinearAlgebra.Matrix.ToLinearEquiv
import Mathlib.LinearAlgebra.Matrix.Nondegenerate
import Mathlib.LinearAlgebra.FreeModule.PID
import Mathlib.Order.Int.LeastGreatest
import Mathlib.Tactic

/-! # The Birkhoff–Grothendieck theorem -/

open Matrix LaurentPolynomial Module

namespace Thousand.Algebra4BirkhoffGrothendieck

variable (k : Type*) [Field k]

/-- The polynomials in `T` inside the Laurent polynomials: the functions on the first affine line. -/
noncomputable def Rp : Subalgebra k k[T;T⁻¹] := (Polynomial.toLaurentAlg (R := k)).range

/-- The embedding of the polynomials as polynomials in `T⁻¹`. -/
noncomputable def psi : Polynomial k →ₐ[k] k[T;T⁻¹] := (invert (R := k)).toAlgHom.comp Polynomial.toLaurentAlg

/-- The polynomials in `T⁻¹` inside the Laurent polynomials: the functions on the second affine line. -/
noncomputable def Rm : Subalgebra k k[T;T⁻¹] := (psi k).range

variable {k}

theorem coeff_toLaurent_nat (p : Polynomial k) (n : ℕ) : (Polynomial.toLaurent p).coeff (n : ℤ) = p.coeff n := by
  rw [coeff_toLaurent]
  exact Finsupp.mapDomain_apply_of_injective Nat.castEmbedding.injective _ n

theorem coeff_toLaurent_neg (p : Polynomial k) {e : ℤ} (he : e < 0) : (Polynomial.toLaurent p).coeff e = 0 := by
  rw [coeff_toLaurent]
  refine Finsupp.mapDomain_notin_range _ _ ?_
  rintro ⟨n, rfl⟩
  simp at he; omega

theorem coeff_T_mul (m : ℤ) (f : k[T;T⁻¹]) (e : ℤ) : (T m * f).coeff e = f.coeff (e - m) := by
  rw [T, AddMonoidAlgebra.coeff_single_mul_apply, one_mul]; congr 1; ring

theorem coeff_C_mul (c : k) (f : k[T;T⁻¹]) (e : ℤ) : (C c * f).coeff e = c * f.coeff e := by
  rw [← smul_eq_C_mul]; rfl

theorem mem_Rp {f : k[T;T⁻¹]} : f ∈ Rp k ↔ ∀ e < 0, f.coeff e = 0 := by
  constructor
  · rintro ⟨p, rfl⟩ e he
    exact coeff_toLaurent_neg p he
  · intro h
    obtain ⟨n, p, hp⟩ := exists_T_pow f
    have h1 : Polynomial.X ^ n ∣ p := by
      refine Polynomial.X_pow_dvd_iff.2 fun d hd => ?_
      rw [← coeff_toLaurent_nat, hp, ← T_mul, coeff_T_mul]
      exact h _ (by omega)
    obtain ⟨q, rfl⟩ := h1
    refine ⟨q, ?_⟩
    rw [map_mul, Polynomial.toLaurent_X_pow, T_mul] at hp
    exact (isUnit_T (n : ℤ)).mul_right_cancel hp

theorem psi_apply (p : Polynomial k) : psi k p = invert (Polynomial.toLaurent p) := rfl

theorem mem_Rm {f : k[T;T⁻¹]} : f ∈ Rm k ↔ ∀ e > 0, f.coeff e = 0 := by
  have h1 : f ∈ Rm k ↔ invert f ∈ Rp k := by
    constructor
    · rintro ⟨p, rfl⟩
      exact ⟨p, (involutive_invert (Polynomial.toLaurent p)).symm⟩
    · rintro ⟨p, hp⟩
      refine ⟨p, ?_⟩
      have hp' : Polynomial.toLaurent p = invert f := hp
      change invert (Polynomial.toLaurent p) = f
      rw [hp']; exact involutive_invert _
  rw [h1, mem_Rp]
  simp only [invert_apply]
  exact ⟨fun h e he => by simpa using h (-e) (by omega), fun h e he => h _ (by omega)⟩

theorem psi_injective : Function.Injective (psi k) := (invert (R := k)).injective.comp Polynomial.toLaurent_injective

/-- The value at the point `T⁻¹ = 0`. -/
noncomputable def ev : Rm k →+* k := Polynomial.constantCoeff.comp (AlgEquiv.ofInjective (psi k) psi_injective).symm.toRingEquiv.toRingHom

theorem ev_apply (f : Rm k) : ev f = (f : k[T;T⁻¹]).coeff 0 := by
  obtain ⟨p, rfl⟩ := (AlgEquiv.ofInjective (psi k) psi_injective).surjective f
  have h1 : ev ((AlgEquiv.ofInjective (psi k) psi_injective) p) = p.coeff 0 := by
    change Polynomial.constantCoeff ((AlgEquiv.ofInjective (psi k) psi_injective).symm _) = _
    rw [AlgEquiv.symm_apply_apply]; rfl
  rw [h1, AlgEquiv.ofInjective_apply, psi_apply, invert_apply, neg_zero]
  exact (coeff_toLaurent_nat p 0).symm

theorem isUnit_Rm (f : Rm k) (h1 : IsUnit (f : k[T;T⁻¹])) (h2 : ev f ≠ 0) : IsUnit f := by
  rw [ev_apply] at h2
  obtain ⟨p, rfl⟩ := (AlgEquiv.ofInjective (psi k) psi_injective).surjective f
  rw [AlgEquiv.ofInjective_apply, psi_apply] at h1 h2
  rw [invert_apply, neg_zero, show (0 : ℤ) = ((0 : ℕ) : ℤ) from rfl, coeff_toLaurent_nat] at h2
  have h3 : IsUnit (Polynomial.toLaurent p) := by
    have := h1.map (invert (R := k))
    rwa [involutive_invert] at this
  obtain ⟨r, hr⟩ := h3.exists_right_inv
  obtain ⟨n, r', hr'⟩ := exists_T_pow r
  have h4 : p * r' = Polynomial.X ^ n := by
    apply Polynomial.toLaurent_injective
    rw [map_mul, hr', ← mul_assoc, hr, one_mul, Polynomial.toLaurent_X_pow]
  obtain ⟨m, -, hm⟩ := (dvd_prime_pow Polynomial.prime_X n).1 ⟨r', h4.symm⟩
  rcases Nat.eq_zero_or_pos m with rfl | hm0
  · rw [pow_zero] at hm
    exact (associated_one_iff_isUnit.1 hm).map (AlgEquiv.ofInjective (psi k) psi_injective)
  · exact absurd (Polynomial.X_dvd_iff.1 ((dvd_pow_self _ hm0.ne').trans hm.symm.dvd)) h2

theorem isUnit_Rp {f : Rp k} (h : IsUnit f) : ∃ c ≠ 0, (f : k[T;T⁻¹]) = C c := by
  let E := AlgEquiv.ofInjective (Polynomial.toLaurentAlg (R := k)) Polynomial.toLaurent_injective
  obtain ⟨p, rfl⟩ := E.surjective f
  have h1 : IsUnit p := (MulEquiv.isUnit_map E).1 h
  obtain ⟨c, hc, rfl⟩ := Polynomial.isUnit_iff.1 h1
  exact ⟨c, hc.ne_zero, Polynomial.toLaurent_C c⟩

section matrix

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

theorem map_mul_diag {d : ι → ℤ} {N : Matrix ι ι k[T;T⁻¹]} (h : ∀ i j, ∀ e > d i, (N i j).coeff e = 0) :
    ∃ A : Matrix ι ι (Rm k), N = diagonal (fun i => T (d i)) * A.map (algebraMap (Rm k) k[T;T⁻¹]) ∧
      ∀ i j, ev (A i j) = (N i j).coeff (d i) := by
  refine ⟨fun i j => ⟨T (-d i) * N i j, mem_Rm.2 fun e he => ?_⟩, ?_, fun i j => ?_⟩
  · rw [coeff_T_mul]; exact h i j _ (by omega)
  · refine Matrix.ext fun i j => ?_
    rw [diagonal_mul]
    change _ = T (d i) * (T (-d i) * N i j)
    rw [← mul_assoc, ← T_add, add_neg_cancel, T_zero, one_mul]
  · rw [ev_apply]
    change (T (-d i) * N i j).coeff 0 = _
    rw [coeff_T_mul]; congr 1; ring

theorem det_diag (d : ι → ℤ) : (diagonal (fun i => (T (d i) : k[T;T⁻¹]))).det = T (∑ i, d i) := by
  rw [det_diagonal]
  have (s : Finset ι) : ∏ i ∈ s, (T (d i) : k[T;T⁻¹]) = T (∑ i ∈ s, d i) := by
    classical
    induction s using Finset.induction_on with
    | empty => simp
    | insert a s ha ih => rw [Finset.prod_insert ha, Finset.sum_insert ha, T_add, ih]
  exact this _

theorem birkhoff_left (M : Matrix ι ι k[T;T⁻¹]) (hM : IsUnit M.det) : ∃ (B : Matrix ι ι (Rp k)) (a : ι → ℤ) (A : Matrix ι ι (Rm k)),
    IsUnit B.det ∧ IsUnit A.det ∧
      B.map (algebraMap (Rp k) k[T;T⁻¹]) * M = diagonal (fun i => T (a i)) * A.map (algebraMap (Rm k) k[T;T⁻¹]) := by
  classical
  let P : ℤ → Prop := fun s => ∃ (B : Matrix ι ι (Rp k)) (d : ι → ℤ), IsUnit B.det ∧
    (∀ i j, ∀ e > d i, ((B.map (algebraMap (Rp k) k[T;T⁻¹]) * M) i j).coeff e = 0) ∧ ∑ i, d i = s
  have hdetB (B : Matrix ι ι (Rp k)) : (B.map (algebraMap (Rp k) k[T;T⁻¹])).det = B.det := (RingHom.map_det _ _).symm
  have hdetA (A : Matrix ι ι (Rm k)) : (A.map (algebraMap (Rm k) k[T;T⁻¹])).det = A.det := (RingHom.map_det _ _).symm
  have hbdd : ∃ b : ℤ, ∀ z, P z → b ≤ z := by
    have h0 : M.det ≠ 0 := hM.ne_zero
    obtain ⟨e, he⟩ : ∃ e, M.det.coeff e ≠ 0 := by
      by_contra h; push Not at h; exact h0 (LaurentPolynomial.ext fun a => h a)
    refine ⟨e, ?_⟩
    rintro _ ⟨B, d, hB, hd, rfl⟩
    obtain ⟨A, hA, -⟩ := map_mul_diag hd
    have h1 := congrArg det hA
    obtain ⟨c, hc, hc'⟩ := isUnit_Rp hB
    rw [det_mul, det_mul, hdetB, hdetA, det_diag, hc'] at h1
    have h2 := congrArg (fun f : k[T;T⁻¹] => f.coeff e) h1
    simp only [coeff_C_mul, coeff_T_mul] at h2
    by_contra hlt
    rw [mem_Rm.1 A.det.2 _ (by omega)] at h2
    exact mul_ne_zero hc he h2
  have hne : ∃ z, P z := by
    let b : ℤ := ∑ i, ∑ j, ∑ e ∈ (M i j).coeff.support, |e|
    refine ⟨_, 1, fun _ => b, by rw [det_one]; exact isUnit_one, fun i j e he => ?_, rfl⟩
    rw [Matrix.map_one _ (map_zero _) (map_one _), one_mul]
    by_contra h
    have h1 : e ≤ b := by
      have a1 := Finset.single_le_sum (f := fun e : ℤ => |e|) (fun _ _ => abs_nonneg _) (Finsupp.mem_support_iff.2 h)
      have a2 := Finset.single_le_sum (f := fun j => ∑ e ∈ (M i j).coeff.support, |e|) (fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _) (Finset.mem_univ j)
      have a3 := Finset.single_le_sum (f := fun i => ∑ j, ∑ e ∈ (M i j).coeff.support, |e|)
        (fun _ _ => Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _) (Finset.mem_univ i)
      exact (le_abs_self e).trans (a1.trans (a2.trans a3))
    exact absurd h1 (not_le.2 he)
  obtain ⟨s, ⟨B, d, hB, hd, rfl⟩, hmin⟩ := Int.exists_least_of_bdd hbdd hne
  obtain ⟨A, hA, hev⟩ := map_mul_diag hd
  refine ⟨B, d, A, hB, ?_, hA⟩
  refine isUnit_Rm _ ?_ ?_
  · have h1 := congrArg det hA
    rw [det_mul, det_mul, hdetB, hdetA, det_diag] at h1
    have h2 : IsUnit ((B.det : k[T;T⁻¹]) * M.det) := (hB.map (algebraMap (Rp k) k[T;T⁻¹])).mul hM
    rw [h1] at h2
    exact isUnit_of_mul_isUnit_right h2
  · intro h0
    have h1 : (A.map ev).det = 0 := by rw [← h0]; exact (RingHom.map_det _ _).symm
    obtain ⟨c, hc, hcA⟩ := Matrix.exists_vecMul_eq_zero_iff.2 h1
    obtain ⟨i₀, hi₀⟩ := Function.ne_iff.1 hc
    obtain ⟨j₀, hj₀, hmax⟩ := Finset.exists_max_image (Finset.univ.filter fun i => c i ≠ 0) d ⟨i₀, by simpa using hi₀⟩
    have hcj : c j₀ ≠ 0 := (Finset.mem_filter.1 hj₀).2
    let p : ι → Rp k := fun i => ⟨C (c i) * T (d j₀ - d i), mem_Rp.2 fun e he => by
      by_cases hci : c i = 0
      · rw [hci, map_zero, zero_mul]; rfl
      · have := hmax i (Finset.mem_filter.2 ⟨Finset.mem_univ _, hci⟩)
        rw [coeff_C_mul, T_apply, if_neg (by omega), mul_zero]⟩
    let Q : Matrix ι ι (Rp k) := updateRow 1 j₀ p
    have hQ : IsUnit Q.det := by
      have h2 : Q.det = p j₀ := by
        rw [← cramer_transpose_apply, transpose_one, cramer_one]; rfl
      rw [h2]
      refine IsUnit.of_mul_eq_one ⟨C (c j₀)⁻¹, mem_Rp.2 fun e he => by rw [C_apply, if_neg he.ne]⟩ (Subtype.ext ?_)
      change C (c j₀) * T (d j₀ - d j₀) * C (c j₀)⁻¹ = 1
      rw [sub_self, T_zero, mul_one, ← map_mul, mul_inv_cancel₀ hcj, map_one]
    have h3 := hmin (∑ i, Function.update d j₀ (d j₀ - 1) i) ⟨Q * B, _, by rw [det_mul]; exact hQ.mul hB, fun i j e he => ?_, rfl⟩
    · rw [Finset.sum_update_of_mem (Finset.mem_univ _), ← Finset.add_sum_erase _ _ (Finset.mem_univ j₀), Finset.sdiff_singleton_eq_erase] at h3
      omega
    · rw [Matrix.map_mul, Matrix.mul_assoc]
      set N := B.map (algebraMap (Rp k) k[T;T⁻¹]) * M with hN
      by_cases hi : i = j₀
      · subst hi
        rw [Function.update_self] at he
        rw [Matrix.mul_apply, AddMonoidAlgebra.coeff_sum, Finsupp.finsetSum_apply]
        have h4 (x) : ((Q.map (algebraMap (Rp k) k[T;T⁻¹])) i x * N x j).coeff e = c x * (N x j).coeff (e - d i + d x) := by
          rw [Matrix.map_apply, show Q i x = p x by simp [Q]]
          change (C (c x) * T (d i - d x) * N x j).coeff e = _
          rw [mul_assoc, coeff_C_mul, coeff_T_mul]; congr 2; ring
        simp only [h4]
        rcases eq_or_lt_of_le (show d i ≤ e by omega) with rfl | hlt
        · have := congrFun hcA j
          simp only [vecMul, dotProduct, Matrix.map_apply, hev, Pi.zero_apply] at this
          simpa using this
        · refine Finset.sum_eq_zero fun x _ => ?_
          rw [hd x j _ (by omega), mul_zero]
      · rw [Function.update_of_ne hi] at he
        have h4 : (Q.map (algebraMap (Rp k) k[T;T⁻¹]) * N) i j = N i j := by
          rw [Matrix.mul_apply, Finset.sum_eq_single i]
          · simp [Q, updateRow_ne hi]
          · intro x _ hx
            simp [Q, updateRow_ne hi, one_apply_ne hx.symm]
          · simp
        rw [h4]; exact hd i j e he

/-- Q4916483, **Birkhoff–Grothendieck theorem**, form for matrices: every invertible matrix `M` over the Laurent polynomials `k[T, T⁻¹]`
is a product `B D A` of an invertible matrix `B` over `k[T]`, a diagonal matrix `D` of powers of `T` and an invertible matrix `A`
over `k[T⁻¹]`. -/
theorem birkhoff_matrix (M : Matrix ι ι k[T;T⁻¹]) (hM : IsUnit M.det) : ∃ (B : Matrix ι ι (Rp k)) (a : ι → ℤ) (A : Matrix ι ι (Rm k)),
    IsUnit B.det ∧ IsUnit A.det ∧
      M = B.map (algebraMap (Rp k) k[T;T⁻¹]) * diagonal (fun i => T (a i)) * A.map (algebraMap (Rm k) k[T;T⁻¹]) := by
  obtain ⟨B, a, A, hB, hA, h⟩ := birkhoff_left M hM
  refine ⟨B⁻¹, a, A, isUnit_nonsing_inv_det _ hB, hA, ?_⟩
  rw [Matrix.mul_assoc, ← h, ← Matrix.mul_assoc, ← Matrix.map_mul, nonsing_inv_mul _ hB, Matrix.map_one _ (map_zero _) (map_one _), one_mul]

end matrix

/-! ### Vector bundles -/

section bundle

variable {V : Type*} [AddCommGroup V] [Module k[T;T⁻¹] V]

theorem denominators_p {ι : Type*} [Finite ι] (l : ι → k[T;T⁻¹]) : ∃ n : ℤ, ∀ i, T n * l i ∈ Rp k := by
  have := Fintype.ofFinite ι
  choose n p hp using fun i => exists_T_pow (l i)
  refine ⟨∑ i, n i, fun i => ?_⟩
  have h1 : (n i : ℤ) ≤ ∑ i, (n i : ℤ) := Finset.single_le_sum (f := fun i => (n i : ℤ)) (fun _ _ => Int.natCast_nonneg _) (Finset.mem_univ i)
  refine mem_Rp.2 fun e he => ?_
  have h2 : l i = T (-n i) * Polynomial.toLaurent (p i) := by rw [hp, ← T_mul, ← mul_assoc, ← T_add, neg_add_cancel, T_zero, one_mul]
  rw [h2, ← mul_assoc, ← T_add, coeff_T_mul]
  exact coeff_toLaurent_neg _ (by omega)

theorem denominators_m {ι : Type*} [Finite ι] (l : ι → k[T;T⁻¹]) : ∃ n : ℤ, ∀ i, T n * l i ∈ Rm k := by
  obtain ⟨n, hn⟩ := denominators_p fun i => invert (l i)
  refine ⟨-n, fun i => mem_Rm.2 fun e he => ?_⟩
  have := mem_Rp.1 (hn i) (-e) (by omega)
  rw [coeff_T_mul, invert_apply] at this
  rw [coeff_T_mul, ← this]; congr 1; ring

end bundle

section lattice

variable {R : Type*} [CommRing R] [Algebra k R] {V : Type*} [AddCommGroup V] [Module R V]

/-- A basis of a lattice is a basis of the whole space. -/
theorem exists_basis_of_lattice (S : Subalgebra k R) (hS : ∀ {n : ℕ} (l : Fin n → R), ∃ t : R, IsUnit t ∧ ∀ i, t * l i ∈ S)
    (P : Submodule S V) {n : ℕ} (e : Basis (Fin n) S P) (hP : Submodule.span R (P : Set V) = ⊤) :
    ∃ e' : Basis (Fin n) R V, (∀ i, e' i = e i) ∧ ∀ v ∈ P, ∀ i, e'.repr v i ∈ S := by
  have hli : LinearIndependent R fun i => (e i : V) := by
    rw [Fintype.linearIndependent_iff]
    intro l hl i
    obtain ⟨t, ht, hm⟩ := hS l
    have h1 : ∑ i, (⟨t * l i, hm i⟩ : S) • e i = 0 := by
      apply Subtype.ext
      rw [Submodule.coe_sum, Submodule.coe_zero]
      have : ∑ i, (t * l i) • (e i : V) = 0 := by simp only [mul_smul, ← Finset.smul_sum, hl, smul_zero]
      exact this
    have h2 : t * l i = 0 := congrArg Subtype.val (Fintype.linearIndependent_iff.1 e.linearIndependent _ h1 i)
    exact ht.mul_right_eq_zero.1 h2
  have h3 (v) (hv : v ∈ P) : ∑ i, ((e.repr ⟨v, hv⟩ i : S) : R) • (e i : V) = v := by
    have h1 := e.sum_repr ⟨v, hv⟩
    have := congrArg Subtype.val h1
    rw [Submodule.coe_sum] at this; exact this
  have hsp : ⊤ ≤ Submodule.span R (Set.range fun i => (e i : V)) := by
    rw [← hP]
    refine Submodule.span_le.2 fun v hv => ?_
    rw [← h3 v hv]
    exact Submodule.sum_mem _ fun i _ => Submodule.smul_mem _ _ (Submodule.subset_span ⟨i, rfl⟩)
  refine ⟨Basis.mk hli hsp, fun i => by rw [Basis.mk_apply], fun v hv i => ?_⟩
  have h4 : (Basis.mk hli hsp).repr v i = (e.repr ⟨v, hv⟩ i : S) := by
    conv_lhs => rw [← h3 v hv]
    have h5 : ∑ i, ((e.repr ⟨v, hv⟩ i : S) : R) • (e i : V) = ∑ i, ((e.repr ⟨v, hv⟩ i : S) : R) • Basis.mk hli hsp i := by
      simp only [Basis.mk_apply]
    rw [h5, Basis.repr_sum_self]
  rw [h4]; exact Subtype.property _

theorem exists_basis_lattice [IsDomain R] [IsTorsionFree R V] (S : Subalgebra k R) [IsPrincipalIdealRing S] (P : Submodule S V) (hP : P.FG) :
    ∃ n, Nonempty (Basis (Fin n) S P) := by
  have : Module.Finite S P := Module.Finite.iff_fg.2 hP
  have : IsTorsionFree S V := Module.IsTorsionFree.trans_faithfulSMul S R V
  have : IsTorsionFree S P := Subtype.val_injective.moduleIsTorsionFree _ fun _ _ => rfl
  have : Module.Free S P := Module.free_of_finite_type_torsion_free'
  exact ⟨_, ⟨Module.finBasis S P⟩⟩

/-- The change of a basis of a lattice by an invertible matrix. -/
theorem exists_basis_change (S : Subalgebra k R) (P : Submodule S V) {n : ℕ} (e : Basis (Fin n) S P) (B : Matrix (Fin n) (Fin n) S)
    (hB : IsUnit B.det) : ∃ e' : Basis (Fin n) S P, ∀ i, (e' i : V) = ∑ j, (B i j : R) • (e j : V) := by
  refine ⟨e.map (Matrix.toLinearEquiv e Bᵀ (by rwa [det_transpose])), fun i => ?_⟩
  have h : Matrix.toLinearEquiv e Bᵀ (by rwa [det_transpose]) (e i) = ∑ j, B i j • e j := by
    change Matrix.toLin e e Bᵀ (e i) = _
    rw [Matrix.toLin_self]; rfl
  rw [Basis.map_apply, h, Submodule.coe_sum]; rfl

end lattice

section bundle

variable {V : Type*} [AddCommGroup V] [Module k[T;T⁻¹] V]

instance : IsPrincipalIdealRing (Rp k) :=
  IsPrincipalIdealRing.of_surjective (Polynomial.toLaurentAlg (R := k)).rangeRestrict.toRingHom (AlgHom.rangeRestrict_surjective _)

instance : IsPrincipalIdealRing (Rm k) :=
  IsPrincipalIdealRing.of_surjective (psi k).rangeRestrict.toRingHom (AlgHom.rangeRestrict_surjective _)

theorem basis_p (P : Submodule (Rp k) V) {n : ℕ} (e : Basis (Fin n) (Rp k) P) (hP : Submodule.span k[T;T⁻¹] (P : Set V) = ⊤) :
    ∃ e' : Basis (Fin n) k[T;T⁻¹] V, (∀ i, e' i = e i) ∧ ∀ v ∈ P, ∀ i, e'.repr v i ∈ Rp k :=
  exists_basis_of_lattice (Rp k) (fun l => by obtain ⟨n, hn⟩ := denominators_p l; exact ⟨T n, isUnit_T n, hn⟩) P e hP

theorem basis_m (P : Submodule (Rm k) V) {n : ℕ} (e : Basis (Fin n) (Rm k) P) (hP : Submodule.span k[T;T⁻¹] (P : Set V) = ⊤) :
    ∃ e' : Basis (Fin n) k[T;T⁻¹] V, (∀ i, e' i = e i) ∧ ∀ v ∈ P, ∀ i, e'.repr v i ∈ Rm k :=
  exists_basis_of_lattice (Rm k) (fun l => by obtain ⟨n, hn⟩ := denominators_m l; exact ⟨T n, isUnit_T n, hn⟩) P e hP

/-- Bases `e` of `P` and `f` of `N` with `e i = T ^ (a i) • f i`. -/
def SplitsAux (P : Submodule (Rp k) V) (N : Submodule (Rm k) V) (n : ℕ) (a : Fin n → ℤ) : Prop :=
  ∃ (e : Basis (Fin n) (Rp k) P) (f : Basis (Fin n) (Rm k) N), ∀ i, (e i : V) = (T (a i) : k[T;T⁻¹]) • (f i : V)

theorem exists_splitting [IsTorsionFree k[T;T⁻¹] V] (P : Submodule (Rp k) V) (N : Submodule (Rm k) V) (hP : P.FG) (hN : N.FG)
    (hP' : Submodule.span k[T;T⁻¹] (P : Set V) = ⊤) (hN' : Submodule.span k[T;T⁻¹] (N : Set V) = ⊤) :
    ∃ (n : ℕ) (a : Fin n → ℤ), SplitsAux P N n a := by
  obtain ⟨n, ⟨e⟩⟩ := exists_basis_lattice (Rp k) P hP
  obtain ⟨m, ⟨f⟩⟩ := exists_basis_lattice (Rm k) N hN
  obtain ⟨E, hE, -⟩ := basis_p P e hP'
  obtain ⟨F, hF, -⟩ := basis_m N f hN'
  obtain rfl : n = m := by simpa using Fintype.card_congr (E.indexEquiv F)
  obtain ⟨B, a, A, hB, hA, h⟩ := birkhoff_left (F.toMatrix E)ᵀ (by rw [det_transpose, ← Basis.det_apply]; exact F.isUnit_det E)
  obtain ⟨e', he'⟩ := exists_basis_change (Rp k) P e B hB
  obtain ⟨f', hf'⟩ := exists_basis_change (Rm k) N f A hA
  refine ⟨n, a, e', f', fun i => ?_⟩
  have h1 (j) : (e j : V) = ∑ l, (F.toMatrix E)ᵀ j l • F l := by rw [← hE, ← F.sum_repr (E j)]; simp [Basis.toMatrix_apply]
  have h2 (l) : ∑ j, (B i j : k[T;T⁻¹]) * (F.toMatrix E)ᵀ j l = T (a i) * (A i l : k[T;T⁻¹]) := by
    have := congrFun (congrFun h i) l
    rw [diagonal_mul, Matrix.mul_apply] at this; exact this
  rw [he', hf', Finset.smul_sum]
  simp only [h1, Finset.smul_sum, smul_smul]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun l _ => ?_
  rw [← Finset.sum_smul, h2, hF]

/-- The number of the summands of degree at most `-m` depends only on the bundle. -/
theorem finrank_sections {P : Submodule (Rp k) V} {N : Submodule (Rm k) V}
    (hP' : Submodule.span k[T;T⁻¹] (P : Set V) = ⊤) (hN' : Submodule.span k[T;T⁻¹] (N : Set V) = ⊤) {n : ℕ} {a : Fin n → ℤ}
    (h : SplitsAux P N n a) (m : ℤ) :
    Module.finrank k[T;T⁻¹] (Submodule.span k[T;T⁻¹] {v : V | v ∈ P ∧ (T m : k[T;T⁻¹]) • v ∈ N}) = Fintype.card {i // a i + m ≤ 0} := by
  obtain ⟨e, f, hef⟩ := h
  obtain ⟨E, hE, hE'⟩ := basis_p P e hP'
  obtain ⟨F, hF, hF'⟩ := basis_m N f hN'
  have hrel (v : V) (i) : F.repr v i = T (a i) * E.repr v i := by
    have h1 : v = ∑ i, (T (a i) * E.repr v i) • F i := by
      conv_lhs => rw [← E.sum_repr v]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [hE, hef, hF, smul_smul, T_mul]
    conv_lhs => rw [h1]
    rw [Basis.repr_sum_self]
  have h1 : Submodule.span k[T;T⁻¹] {v : V | v ∈ P ∧ (T m : k[T;T⁻¹]) • v ∈ N} =
      Submodule.span k[T;T⁻¹] (Set.range fun i : {i // a i + m ≤ 0} => E i) := by
    refine le_antisymm (Submodule.span_le.2 ?_) (Submodule.span_le.2 ?_)
    · rintro v ⟨hv, hv'⟩
      rw [SetLike.mem_coe, ← E.sum_repr v]
      refine Submodule.sum_mem _ fun i _ => ?_
      by_cases hi : a i + m ≤ 0
      · exact Submodule.smul_mem _ _ (Submodule.subset_span ⟨⟨i, hi⟩, rfl⟩)
      · have h2 : E.repr v i = 0 := by
          refine LaurentPolynomial.ext fun x => ?_
          rcases lt_or_ge x 0 with hx | hx
          · exact mem_Rp.1 (hE' v hv i) x hx
          · have h3 := mem_Rm.1 (hF' _ hv' i) (x + (a i + m)) (by omega)
            rw [map_smul, Finsupp.smul_apply, smul_eq_mul, hrel, coeff_T_mul, coeff_T_mul] at h3
            rw [show x + (a i + m) - m - a i = x by ring] at h3
            exact h3
        rw [h2, zero_smul]; exact zero_mem _
    · rintro _ ⟨⟨i, hi⟩, rfl⟩
      refine Submodule.subset_span ⟨by simp only [hE]; exact (e i).2, ?_⟩
      have h2 : (T m : k[T;T⁻¹]) • E i = ((⟨T (m + a i), mem_Rm.2 fun e he => by rw [T_apply, if_neg (by omega)]⟩ : Rm k) • f i : N) := by
        rw [hE, hef, smul_smul, ← T_add]; rfl
      simp only [h2]; exact Subtype.property _
  rw [h1]
  exact finrank_span_eq_card (E.linearIndependent.comp _ Subtype.val_injective)

theorem eq_degrees {n n' : ℕ} {a : Fin n → ℤ} {a' : Fin n' → ℤ}
    (h : ∀ m : ℤ, Fintype.card {i // a i + m ≤ 0} = Fintype.card {i // a' i + m ≤ 0}) :
    Multiset.map a Finset.univ.val = Multiset.map a' Finset.univ.val := by
  classical
  have key {n : ℕ} (a : Fin n → ℤ) (x : ℤ) : Multiset.count x (Multiset.map a Finset.univ.val) + Fintype.card {i // a i + (1 - x) ≤ 0} =
      Fintype.card {i // a i + (-x) ≤ 0} := by
    rw [Multiset.count_map, Fintype.card_subtype, Fintype.card_subtype]
    change Finset.card (Finset.univ.filter fun i => x = a i) + _ = _
    rw [← Finset.card_union_of_disjoint]
    · congr 1; ext i; simp only [Finset.mem_union, Finset.mem_filter, Finset.mem_univ, true_and]; omega
    · refine Finset.disjoint_filter.2 fun i _ h1 h2 => by omega
  ext x
  have h1 := key a x
  have h2 := key a' x
  rw [h, h] at h1
  omega

/-- A splitting of the vector bundle given by `P` and `N` into the line bundles `O(a i)`: bases `e` of `P` and `f` of `N`
with `f i = T ^ (a i) • e i`. For rank one the sections over the whole line are then the polynomials of degree at most `a`. -/
def Splits (P : Submodule (Rp k) V) (N : Submodule (Rm k) V) (n : ℕ) (a : Fin n → ℤ) : Prop :=
  ∃ (e : Basis (Fin n) (Rp k) P) (f : Basis (Fin n) (Rm k) N), ∀ i, (f i : V) = (T (a i) : k[T;T⁻¹]) • (e i : V)

theorem splits_iff (P : Submodule (Rp k) V) (N : Submodule (Rm k) V) (n : ℕ) (a : Fin n → ℤ) : Splits P N n a ↔ SplitsAux P N n (-a) := by
  refine exists_congr fun e => exists_congr fun f => forall_congr' fun i => ⟨fun h => ?_, fun h => ?_⟩
  · rw [h, smul_smul, ← T_add, Pi.neg_apply, neg_add_cancel, T_zero, one_smul]
  · rw [h, smul_smul, ← T_add, Pi.neg_apply, add_neg_cancel, T_zero, one_smul]

/-- Q4916483, **Birkhoff–Grothendieck theorem**: every vector bundle on the projective line over a field `k` is a direct sum of line
bundles `O(a)`, and the degrees `a` are unique up to their order. A vector bundle is given here by its sections `P` over the affine line with the
coordinate `T` and `N` over the affine line with the coordinate `T⁻¹`, two finitely generated modules over `k[T]` and `k[T⁻¹]` that are
glued over `k[T, T⁻¹]`: both are submodules of the torsion-free `k[T, T⁻¹]`-module `V` of the sections over the intersection and generate it.
The bundle splits into the line bundles `O(a i)` if `P` and `N` have bases `e` and `f` with `f i = T ^ (a i) • e i`. -/
theorem birkhoff_grothendieck [IsTorsionFree k[T;T⁻¹] V] (P : Submodule (Rp k) V) (N : Submodule (Rm k) V) (hP : P.FG) (hN : N.FG)
    (hP' : Submodule.span k[T;T⁻¹] (P : Set V) = ⊤) (hN' : Submodule.span k[T;T⁻¹] (N : Set V) = ⊤) :
    (∃ (n : ℕ) (a : Fin n → ℤ), Splits P N n a) ∧
      ∀ (n n' : ℕ) (a : Fin n → ℤ) (a' : Fin n' → ℤ), Splits P N n a → Splits P N n' a' →
        Multiset.map a Finset.univ.val = Multiset.map a' Finset.univ.val := by
  constructor
  · obtain ⟨n, a, h⟩ := exists_splitting P N hP hN hP' hN'
    exact ⟨n, -a, (splits_iff _ _ _ _).2 (by rwa [neg_neg])⟩
  · intro n n' a a' h h'
    have h1 := eq_degrees (a := -a) (a' := -a') fun m => by
      rw [← finrank_sections hP' hN' ((splits_iff _ _ _ _).1 h) m, ← finrank_sections hP' hN' ((splits_iff _ _ _ _).1 h') m]
    have h2 := congrArg (Multiset.map (fun x : ℤ => -x)) h1
    rw [Multiset.map_map, Multiset.map_map] at h2
    have h3 {n : ℕ} (a : Fin n → ℤ) : (fun x : ℤ => -x) ∘ (-a) = a := funext fun i => neg_neg _
    rwa [h3, h3] at h2

end bundle

end Thousand.Algebra4BirkhoffGrothendieck
