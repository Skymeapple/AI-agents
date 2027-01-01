import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.ExteriorAlgebra.OfAlternating
import Mathlib.LinearAlgebra.Determinant
import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Tactic

/-! # The Amitsur–Levitzki theorem

The proof of Rosset: with the exterior algebra on `e₁, …, e₂ₙ` the matrix `A = ∑ Aᵢ eᵢ` has a square with
entries in a commutative ring, all of whose powers have trace zero; so `A ^ (2 n) = 0`. -/

open Matrix Polynomial

namespace Thousand.Algebra2AmitsurLevitzki

section nilpotent

variable {n : Type*} [Fintype n] [DecidableEq n] {R : Type*} [CommRing R]

/-- Jacobi's formula for the derivative of a determinant. -/
theorem derivative_det (N : Matrix n n R[X]) :
    derivative N.det = (N.adjugate * N.map derivative).trace := by
  have h1 : (N.adjugate * N.map derivative).trace = ∑ i, (N.updateCol i fun j => derivative (N j i)).det := by
    rw [Matrix.trace]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← Matrix.cramer_apply, Matrix.cramer_eq_adjugate_mulVec]
    rfl
  rw [h1, Matrix.det_apply]
  simp only [Matrix.det_apply, map_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun σ _ => ?_
  rw [Units.smul_def, map_zsmul, derivative_prod_finset, ← Finset.smul_sum]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ i), Matrix.updateCol_self, mul_comm]
  congr 1
  exact Finset.prod_congr rfl fun j hj => (Matrix.updateCol_ne (Finset.ne_of_mem_erase hj)).symm

/-- A matrix over a commutative ring in which the positive integers are invertible is nilpotent if the
traces of its powers vanish. -/
theorem pow_card_eq_zero (hR : ∀ j : ℕ, IsUnit ((j : R) + 1)) (M : Matrix n n R) (h : ∀ j : ℕ, (M ^ (j + 1)).trace = 0) :
    M ^ Fintype.card n = 0 := by
  nontriviality R
  let M' : Matrix n n R[X] := M.map C
  have hM' (j : ℕ) : (M' ^ (j + 1)).trace = 0 := by
    rw [show M' ^ (j + 1) = (M ^ (j + 1)).map C from (map_pow (C : R →+* R[X]).mapMatrix M _).symm]
    have := congrArg C (h j)
    rw [map_zero] at this
    rw [← this]
    exact (AddMonoidHom.map_trace (C : R →+* R[X]).toAddMonoidHom _).symm
  let N : Matrix n n R[X] := 1 - (X : R[X]) • M'
  have hq : N.det = M.charpolyRev := rfl
  have hY : N.adjugate = M.charpolyRev • 1 + (X : R[X]) • (N.adjugate * M') := by
    have := N.adjugate_mul
    rw [hq] at this
    rw [← this]
    simp only [N, mul_sub, mul_one, Matrix.mul_smul]
    abel
  have hdvd (k : ℕ) : ∀ j, X ^ k ∣ (N.adjugate * M' ^ (j + 1)).trace := by
    induction k with
    | zero => simp
    | succ k ih =>
      intro j
      have : (N.adjugate * M' ^ (j + 1)).trace = X * (N.adjugate * M' ^ (j + 1 + 1)).trace := by
        conv_lhs => rw [hY]
        rw [add_mul, Matrix.trace_add, Matrix.smul_mul, Matrix.trace_smul, one_mul, hM', smul_zero,
          zero_add, Matrix.smul_mul, Matrix.trace_smul, mul_assoc, ← pow_succ', smul_eq_mul]
      rw [this, pow_succ']
      exact mul_dvd_mul_left _ (ih _)
  have h0 : (N.adjugate * M').trace = 0 := by
    by_contra hne
    have := (X_pow_dvd_iff.1 (hdvd ((N.adjugate * M').trace.natDegree + 1) 0)) _ (Nat.lt_succ_self _)
    rw [zero_add, pow_one] at this
    exact hne (leadingCoeff_eq_zero.1 this)
  have hder : derivative M.charpolyRev = 0 := by
    have e : N.map derivative = -M' := by
      ext1 i j
      simp [N, M', Matrix.one_apply, apply_ite]
    rw [← hq, derivative_det, e, mul_neg, Matrix.trace_neg, h0, neg_zero]
  have hrev : M.charpolyRev = 1 := by
    ext j
    rcases j with _ | j
    · rw [coeff_zero_eq_eval_zero, M.eval_charpolyRev]; simp
    · have h1 := congrArg (fun p : R[X] => p.coeff j) hder
      simp only [coeff_derivative, coeff_zero] at h1
      rw [(hR j).mul_left_eq_zero.1 h1, coeff_one]; simp
  have hchar : M.charpoly = X ^ Fintype.card n := by
    have hdeg := M.charpoly_natDegree_eq_dim
    ext j
    rcases le_or_gt j (Fintype.card n) with hj | hj
    · have h1 := M.charpoly.coeff_reverse (Fintype.card n - j)
      rw [M.reverse_charpoly, hrev, hdeg, revAt_le (Nat.sub_le _ _), Nat.sub_sub_self hj] at h1
      rw [← h1, coeff_one, coeff_X_pow]
      congr 1
      simp only [eq_iff_iff]
      omega
    · rw [coeff_eq_zero_of_natDegree_lt (by omega), coeff_X_pow, if_neg (by omega)]
  have := Matrix.aeval_self_charpoly M
  rwa [hchar, map_pow, aeval_X] at this

end nilpotent

section exterior

variable {n : Type*} [Fintype n] [DecidableEq n] {K : Type*} [CommRing K] {V : Type*} [AddCommGroup V]
  [Module K V]

open ExteriorAlgebra

theorem ι_swap (v w : V) : ι K v * ι K w = -(ι K w * ι K v) := eq_neg_of_add_eq_zero_left (ι_add_mul_swap v w)

/-- Products of two vectors are central in the exterior algebra. -/
theorem ι_mul_ι_mem_center (v w : V) : ι K v * ι K w ∈ Subalgebra.center K (ExteriorAlgebra K V) := by
  rw [Subalgebra.mem_center_iff]
  intro z
  induction z using ExteriorAlgebra.induction with
  | algebraMap r => exact (Algebra.commutes r _)
  | ι x => rw [← mul_assoc, ι_swap x v, neg_mul, mul_assoc, ι_swap x w, mul_neg, neg_neg, mul_assoc]
  | mul a b ha hb => rw [mul_assoc, hb, ← mul_assoc, ha, mul_assoc]
  | add a b ha hb => rw [add_mul, mul_add, ha, hb]

/-- A matrix whose entries are vectors in an exterior algebra satisfies `A ^ (2 n) = 0`. -/
theorem pow_two_mul_card_eq_zero (hK : ∀ j : ℕ, IsUnit ((j : K) + 1)) (v : Matrix n n V) :
    (v.map (ι K)) ^ (2 * Fintype.card n) = 0 := by
  set A : Matrix n n (ExteriorAlgebra K V) := v.map (ι K) with hA
  have hc (i j : n) : (A * A) i j ∈ Subalgebra.center K (ExteriorAlgebra K V) := by
    rw [Matrix.mul_apply]
    exact sum_mem fun l _ => ι_mul_ι_mem_center _ _
  let B : Matrix n n (Subalgebra.center K (ExteriorAlgebra K V)) := Matrix.of fun i j => ⟨(A * A) i j, hc i j⟩
  let φ : Subalgebra.center K (ExteriorAlgebra K V) →+* ExteriorAlgebra K V :=
    (Subalgebra.center K (ExteriorAlgebra K V)).val.toRingHom
  have hB (j : ℕ) : (B ^ j).map φ = (A * A) ^ j := by
    have : B.map φ = A * A := rfl
    rw [← this]
    exact map_pow φ.mapMatrix B j
  have hunit (j : ℕ) : IsUnit ((j : Subalgebra.center K (ExteriorAlgebra K V)) + 1) := by
    have := (hK j).map (algebraMap K (Subalgebra.center K (ExteriorAlgebra K V)))
    simpa using this
  have htr (j : ℕ) : (B ^ (j + 1)).trace = 0 := by
    set Y := A * (A * A) ^ j with hY
    -- the entries of `Y` anticommute with vectors
    have hodd (a b : n) (w : V) : ι K w * Y a b = -(Y a b * ι K w) := by
      rw [hY, Matrix.mul_apply, Finset.mul_sum, Finset.sum_mul, ← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun l _ => ?_
      have hz : ((A * A) ^ j) l b ∈ Subalgebra.center K (ExteriorAlgebra K V) := by
        rw [← hB]; exact ((B ^ j) l b).2
      rw [Subalgebra.mem_center_iff] at hz
      change ι K w * (ι K (v a l) * _) = -(ι K (v a l) * _ * ι K w)
      rw [← mul_assoc, ι_swap, neg_mul, mul_assoc, hz, mul_assoc]
    have h1 : (A * Y).trace = -(Y * A).trace := by
      rw [Matrix.trace, Matrix.trace, ← Finset.sum_neg_distrib]
      simp only [Matrix.diag_apply, Matrix.mul_apply]
      rw [Finset.sum_comm' (t' := Finset.univ) (s' := fun _ => Finset.univ) (by simp)]
      simp only [Finset.sum_neg_distrib]
      rw [← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun a _ => ?_
      rw [← Finset.sum_neg_distrib]
      exact Finset.sum_congr rfl fun b _ => hodd _ _ _
    have h2 : A * Y = (A * A) ^ (j + 1) := by rw [hY, ← mul_assoc, pow_succ']
    have h3 : Y * A = (A * A) ^ (j + 1) := by
      have : Commute A ((A * A) ^ j) := ((Commute.refl A).mul_right (Commute.refl A)).pow_right j
      rw [hY, this.eq, mul_assoc, pow_succ]
    rw [h2, h3, ← hB] at h1
    have h4 : φ (B ^ (j + 1)).trace = ((B ^ (j + 1)).map φ).trace :=
      AddMonoidHom.map_trace φ.toAddMonoidHom _
    rw [← h4, ← map_neg] at h1
    have h5 : (B ^ (j + 1)).trace = -(B ^ (j + 1)).trace := Subtype.val_injective h1
    have h6 := hunit 1
    refine (h6.mul_left_eq_zero (a := (B ^ (j + 1)).trace)).1 ?_
    rw [Nat.cast_one, mul_add, mul_one]
    nth_rw 2 [h5]
    exact add_neg_cancel _
  have := pow_card_eq_zero hunit B htr
  rw [pow_mul, pow_two, ← hB, this]
  exact Matrix.map_zero _ (map_zero φ)

end exterior

/-- The standard polynomial `∑ sign(σ) a_{σ 1} a_{σ 2} ⋯ a_{σ m}`. -/
def standard {S : Type*} [Ring S] (m : ℕ) (a : Fin m → S) : S :=
  ∑ σ : Equiv.Perm (Fin m), (Equiv.Perm.sign σ : ℤ) • (List.ofFn fun i => a (σ i)).prod

theorem map_standard {S T : Type*} [Ring S] [Ring T] (f : S →+* T) (m : ℕ) (a : Fin m → S) :
    f (standard m a) = standard m fun i => f (a i) := by
  simp only [standard, map_sum, map_zsmul, map_list_prod, List.map_ofFn]
  rfl

theorem sum_pow {S ι : Type*} [Semiring S] [Fintype ι] (x : ι → S) (m : ℕ) :
    (∑ i, x i) ^ m = ∑ f : Fin m → ι, (List.ofFn fun j => x (f j)).prod := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [pow_succ', ih, ← (Fin.consEquiv fun _ => ι).sum_comp, Fintype.sum_prod_type, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun f _ => ?_
    simp [List.ofFn_succ]

section main

variable {n : Type*} [Fintype n] [DecidableEq n]

theorem amitsur_levitzki_aux {K : Type*} [CommRing K] (hK : ∀ j : ℕ, IsUnit ((j : K) + 1))
    (m : ℕ) (hm : m = 2 * Fintype.card n) (A : Fin m → Matrix n n K) : standard _ A = 0 := by
  let e : Fin m → (Fin m → K) := fun i => Pi.single i 1
  let Λ := ExteriorAlgebra K (Fin m → K)
  let v : Matrix n n (Fin m → K) := Matrix.of fun a b i => A i a b
  have hv : v.map (ExteriorAlgebra.ι K) = ∑ i, (A i).map fun c => c • ExteriorAlgebra.ι K (e i) := by
    ext1 a b
    have : v a b = ∑ i, A i a b • e i := by
      ext j; simp [v, e, Finset.sum_apply, Pi.single_apply]
    rw [Matrix.map_apply, this, map_sum, Matrix.sum_apply]
    simp
  have hprod (j : ℕ) (f : Fin j → Fin m) :
      (List.ofFn fun i => (A (f i)).map fun c => c • ExteriorAlgebra.ι K (e (f i))).prod =
        (List.ofFn fun i => A (f i)).prod.map
          fun c => c • (List.ofFn fun i => ExteriorAlgebra.ι K (e (f i))).prod := by
    induction j with
    | zero => ext1 a b; simp [Matrix.one_apply]
    | succ j ih =>
      rw [List.ofFn_succ, List.prod_cons, ih fun i => f i.succ, List.ofFn_succ, List.prod_cons,
        List.ofFn_succ, List.prod_cons]
      ext1 a b
      simp only [Matrix.mul_apply, Matrix.map_apply, Finset.sum_smul, smul_mul_smul_comm]
  -- the determinant as a linear function on the exterior algebra
  let D : ExteriorAlgebra K (Fin m → K) →ₗ[K] K := ExteriorAlgebra.liftAlternating
    (Function.update (fun _ => 0) m Matrix.detRowAlternating)
  have hD (f : Fin m → Fin m) : D (List.ofFn fun i => ExteriorAlgebra.ι K (e (f i))).prod =
      Matrix.det (Matrix.of fun i => e (f i)) := by
    have := ExteriorAlgebra.liftAlternating_apply_ιMulti (R := K)
      (Function.update (fun _ => 0) m Matrix.detRowAlternating) fun i => e (f i)
    rw [ExteriorAlgebra.ιMulti_apply] at this
    rw [this, Function.update_self]
    rfl
  have h0 := pow_two_mul_card_eq_zero hK v
  rw [← hm, hv, sum_pow] at h0
  simp only [hprod] at h0
  ext1 a b
  have h1 := congrArg (fun M => D (M a b)) h0
  simp only [Matrix.sum_apply, Matrix.map_apply, map_sum, map_smul, Matrix.zero_apply, map_zero, hD] at h1
  rw [Matrix.zero_apply, ← h1, standard, Matrix.sum_apply]
  -- only the permutations contribute
  have hnot (f : Fin m → Fin m) (hf : ¬Function.Bijective f) : Matrix.det (Matrix.of fun i => e (f i)) = 0 := by
    have hinj : ¬Function.Injective f := fun h => hf (Finite.injective_iff_bijective.1 h)
    simp only [Function.Injective, not_forall] at hinj
    obtain ⟨i, j, h, hij⟩ := hinj
    refine Matrix.det_zero_of_row_eq hij ?_
    funext l
    simp [h]
  rw [← Finset.sum_subset (Finset.subset_univ
    (Finset.univ.map ⟨fun σ : Equiv.Perm (Fin m) => (σ : Fin m → Fin m), DFunLike.coe_injective⟩))]
  · rw [Finset.sum_map]
    refine Finset.sum_congr rfl fun σ _ => ?_
    have hdet : Matrix.det (Matrix.of fun i => e (σ i)) = ((Equiv.Perm.sign σ : ℤ) : K) := by
      have : (Matrix.of fun i => e (σ i)) = (1 : Matrix (Fin m) (Fin m) K).submatrix σ id := by
        ext i j; simp [e, Matrix.one_apply, Pi.single_apply, eq_comm]
      rw [this, Matrix.det_permute, Matrix.det_one, mul_one]
    refine Eq.trans ?_ (congrArg ((List.ofFn fun i => A (σ i)).prod a b • ·)
      hdet).symm
    rw [Matrix.smul_apply, zsmul_eq_mul, smul_eq_mul, mul_comm]
  · intro f _ hf
    rw [hnot f fun h => hf (Finset.mem_map.2 ⟨Equiv.ofBijective f h, Finset.mem_univ _, rfl⟩), smul_zero]

/-- Q4746948, **Amitsur–Levitzki theorem**: the algebra of `n × n` matrices over a commutative ring `R`
satisfies the standard identity of degree `2 n`: for all matrices `A₁, …, A₂ₙ`, the sum over all
permutations `σ` of `sign(σ) A_{σ 1} A_{σ 2} ⋯ A_{σ (2 n)}` is zero. -/
theorem amitsur_levitzki {R : Type*} [CommRing R] (A : Fin (2 * Fintype.card n) → Matrix n n R) :
    ∑ σ : Equiv.Perm (Fin (2 * Fintype.card n)),
      (Equiv.Perm.sign σ : ℤ) • (List.ofFn fun i => A (σ i)).prod = 0 := by
  -- it suffices to treat matrices of independent variables over `ℤ`, and these have rational coefficients
  let ι := Fin (2 * Fintype.card n) × n × n
  let G : Fin (2 * Fintype.card n) → Matrix n n (MvPolynomial ι ℤ) :=
    fun i => Matrix.of fun a b => MvPolynomial.X (i, a, b)
  have hG : standard _ G = 0 := by
    let f : MvPolynomial ι ℤ →+* MvPolynomial ι ℚ := MvPolynomial.map (Int.castRingHom ℚ)
    have hf : Function.Injective f := MvPolynomial.map_injective _ Int.cast_injective
    have h1 := map_standard f.mapMatrix _ G
    have hu (j : ℕ) : IsUnit ((j : MvPolynomial ι ℚ) + 1) := by
      have : ((j : MvPolynomial ι ℚ) + 1) = algebraMap ℚ _ (j + 1) := by simp
      rw [this]
      exact (IsUnit.mk0 _ (by positivity)).map _
    rw [amitsur_levitzki_aux hu _ rfl] at h1
    ext1 a b
    have h2 : f (standard _ G a b) = 0 := congrFun (congrFun h1 a) b
    exact hf (by rw [Matrix.zero_apply, map_zero]; exact h2)
  let g : MvPolynomial ι ℤ →+* R := MvPolynomial.eval₂Hom (Int.castRingHom R) fun x => A x.1 x.2.1 x.2.2
  have h1 := map_standard g.mapMatrix _ G
  rw [hG, map_zero] at h1
  have h2 : (fun i => g.mapMatrix (G i)) = A := by
    funext i; ext a b; simp [G, g]
  rw [h2] at h1
  exact h1.symm

end main

end Thousand.Algebra2AmitsurLevitzki
