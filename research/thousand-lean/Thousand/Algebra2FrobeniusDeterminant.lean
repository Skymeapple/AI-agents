import Mathlib.RingTheory.MvPolynomial.IrreducibleQuadratic
import Mathlib.RingTheory.SimpleModule.IsAlgClosed
import Mathlib.RepresentationTheory.Maschke
import Mathlib.LinearAlgebra.Matrix.Block
import Mathlib.LinearAlgebra.Matrix.Permutation
import Mathlib.LinearAlgebra.Matrix.MvPolynomial
import Mathlib.LinearAlgebra.Matrix.StdBasis
import Mathlib.Algebra.Algebra.Subalgebra.Pi
import Mathlib.Algebra.Group.Conj
import Mathlib.Tactic

/-! # Frobenius' theorem on the group determinant -/

open MvPolynomial Module Matrix

namespace Thousand.Algebra2FrobeniusDeterminant

section generic

variable {k σ : Type*} [Field k]

/-- A matrix of variables. -/
noncomputable def gen {n : ℕ} (f : Fin n → Fin n → σ) : Matrix (Fin n) (Fin n) (MvPolynomial σ k) :=
  .of fun i j => X (f i j)

theorem eval_gen {n : ℕ} (f : Fin n → Fin n → σ) (v : σ → k) :
    eval v (gen (k := k) f).det = (Matrix.of fun i j => v (f i j)).det := by
  rw [RingHom.map_det]; congr 1; ext i j; simp [gen]

theorem vars_gen [DecidableEq σ] {n : ℕ} (f : Fin n → Fin n → σ) {s : σ}
    (h : s ∈ (gen (k := k) f).det.vars) : ∃ i j, f i j = s := by
  have h1 : (gen (k := k) f).det =
      rename (fun p : Fin n × Fin n => f p.1 p.2) (mvPolynomialX (Fin n) (Fin n) k).det := by
    rw [AlgHom.map_det]; congr 1; ext i j; simp [gen]
  rw [h1] at h
  obtain ⟨p, -, hp⟩ := Finset.mem_image.1 (vars_rename _ _ h)
  exact ⟨_, _, hp⟩

/-- The determinant of a matrix of different variables is irreducible. -/
theorem irreducible_gen (n : ℕ) : ∀ (f : Fin (n + 1) → Fin (n + 1) → σ),
    (∀ i j i' j', f i j = f i' j' → i = i' ∧ j = j') → Irreducible (gen (k := k) f).det := by
  classical
  induction n with
  | zero =>
    intro f _
    rw [Matrix.det_fin_one]; exact prime_X.irreducible
  | succ n ih =>
    intro f hf
    have hA := ih (fun i j => f i.succ j.succ) fun i j i' j' h => by
      obtain ⟨h1, h2⟩ := hf _ _ _ _ h
      exact ⟨Fin.succ_injective _ h1, Fin.succ_injective _ h2⟩
    set A := (gen (k := k) fun i j => f i.succ j.succ).det with hAdef
    let B : MvPolynomial σ k := ∑ j : Fin (n + 1), (-1) ^ (j.succ : ℕ) * X (f 0 j.succ) *
      (gen (k := k) fun i l => f i.succ (j.succ.succAbove l)).det
    have hdet : (gen (k := k) f).det = A * X (f 0 0) + B := by
      rw [Matrix.det_succ_row_zero, Fin.sum_univ_succ]
      congr 1
      simp only [Fin.val_zero, pow_zero, one_mul, mul_comm A]
      rfl
    have hAv : f 0 0 ∉ A.vars := fun h => by
      obtain ⟨i, j, hij⟩ := vars_gen _ h
      exact Fin.succ_ne_zero _ (hf _ _ _ _ hij).1
    have hBv : f 0 0 ∉ B.vars := fun h => by
      obtain ⟨j, -, hj⟩ := Finset.mem_biUnion.1 (vars_sum_subset _ _ h)
      rcases Finset.mem_union.1 (vars_mul _ _ hj) with h1 | h1
      · have h2 : ((-1) ^ (j.succ : ℕ) * X (f 0 j.succ) : MvPolynomial σ k) =
            C ((-1) ^ (j.succ : ℕ)) * X (f 0 j.succ) := by simp
        rw [h2] at h1
        generalize (-1 : k) ^ (j.succ : ℕ) = u at h1
        rcases Finset.mem_union.1 (vars_mul _ _ h1) with h3 | h3
        · simp [vars_C] at h3
        · rw [vars_X, Finset.mem_singleton] at h3
          exact Fin.succ_ne_zero _ (hf _ _ _ _ h3).2.symm
      · obtain ⟨i, l, hil⟩ := vars_gen _ h1
        exact Fin.succ_ne_zero _ (hf _ _ _ _ hil).1
    rw [hdet]
    refine irreducible_mul_X_add A B (f 0 0) hA.ne_zero hAv hBv (hA.isRelPrime_iff_not_dvd.2 fun hAB => ?_)
    -- evaluation at the matrix of a transposition
    let τ : Equiv.Perm (Fin (n + 2)) := Equiv.swap 0 1
    let v : σ → k := fun s => if ∃ i, f i (τ i) = s then 1 else 0
    have hv (i j) : v (f i j) = if τ i = j then 1 else 0 := by
      have : (∃ i', f i' (τ i') = f i j) ↔ τ i = j := by
        constructor
        · rintro ⟨i', h⟩
          obtain ⟨rfl, rfl⟩ := hf _ _ _ _ h; rfl
        · rintro rfl; exact ⟨i, rfl⟩
      simp only [v, this]
    have h1 : eval v (gen (k := k) f).det = -1 := by
      rw [eval_gen]
      have : (Matrix.of fun i j => v (f i j)) = τ.permMatrix k := by
        ext i j; rw [Matrix.of_apply, hv]; simp [Equiv.Perm.permMatrix, PEquiv.toMatrix_apply, eq_comm]
      rw [this, Matrix.det_permutation, Equiv.Perm.sign_swap (by simp)]; simp
    have h2 : eval v A = 0 := by
      rw [hAdef, eval_gen]
      refine Matrix.det_eq_zero_of_row_eq_zero 0 fun j => ?_
      rw [Matrix.of_apply, hv, if_neg]
      have : τ (Fin.succ 0) = 0 := Equiv.swap_apply_right _ _
      rw [this]; exact (Fin.succ_ne_zero j).symm
    have h3 : eval v B = 0 := by
      obtain ⟨c, hc⟩ := hAB
      rw [hc, map_mul, h2, zero_mul]
    rw [hdet, map_add, map_mul, h2, h3] at h1
    simp at h1

end generic

/-- The linear change of variables by a matrix. -/
noncomputable def chg {k I J : Type*} [Field k] [Fintype I] (A : Matrix J I k) :
    MvPolynomial J k →ₐ[k] MvPolynomial I k := aeval fun j => ∑ i, C (A j i) * X i

theorem chg_chg {k I J : Type*} [Field k] [Fintype I] [Fintype J] [DecidableEq I] [DecidableEq J]
    {A : Matrix J I k} {B : Matrix I J k} (h : A * B = 1) :
    (chg B).comp (chg A) = AlgHom.id k _ := by
  ext1 j
  simp only [AlgHom.comp_apply, chg, aeval_X, map_sum, map_mul, AlgHom.id_apply]
  have h1 (i : I) : (aeval fun j => ∑ i, C (B j i) * X i) (C (A j i) : MvPolynomial I k) *
      ∑ l, C (B i l) * X l = ∑ l, C (A j i * B i l) * (X l : MvPolynomial J k) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun l _ => ?_
    rw [show (C (A j i) : MvPolynomial I k) = algebraMap k _ (A j i) from rfl, AlgHom.commutes, map_mul,
      mul_assoc]; rfl
  simp only [h1]
  rw [Finset.sum_comm]
  simp only [← Finset.sum_mul, ← map_sum, ← Matrix.mul_apply, h, Matrix.one_apply]
  simp

/-- An invertible linear change of variables. -/
noncomputable def chgEquiv {k I J : Type*} [Field k] [Fintype I] [Fintype J] [DecidableEq I] [DecidableEq J]
    {A : Matrix J I k} {B : Matrix I J k} (h : A * B = 1) (h' : B * A = 1) :
    MvPolynomial J k ≃ₐ[k] MvPolynomial I k :=
  AlgEquiv.ofAlgHom (chg A) (chg B) (chg_chg h') (chg_chg h)

section center

variable (k : Type*) [Field k]

theorem finrank_center_congr {A B : Type*} [Ring A] [Ring B] [Algebra k A] [Algebra k B] (e : A ≃ₐ[k] B) :
    finrank k (Subalgebra.center k A) = finrank k (Subalgebra.center k B) := by
  have h (x : A) (hx : x ∈ Subalgebra.center k A) : e x ∈ Subalgebra.center k B := by
    rw [Subalgebra.mem_center_iff]
    intro b
    obtain ⟨a, rfl⟩ := e.surjective b
    rw [← map_mul, ← map_mul, Subalgebra.mem_center_iff.1 hx a]
  refine LinearEquiv.finrank_eq (LinearEquiv.ofBijective
    (e.toLinearMap.restrict (p := (Subalgebra.center k A).toSubmodule)
      (q := (Subalgebra.center k B).toSubmodule) h) ⟨?_, ?_⟩)
  · intro x y hxy
    exact Subtype.ext (e.injective (congrArg Subtype.val hxy))
  · rintro ⟨y, hy⟩
    refine ⟨⟨e.symm y, (Subalgebra.mem_center_iff (R := k)).2 fun a => e.injective ?_⟩,
      Subtype.ext (e.apply_symm_apply y)⟩
    rw [map_mul, map_mul, e.apply_symm_apply, (Subalgebra.mem_center_iff (R := k)).1 hy]

theorem finrank_center_pi_matrix {r : ℕ} (d : Fin r → ℕ) [∀ i, NeZero (d i)] :
    finrank k (Subalgebra.center k (Π i, Matrix (Fin (d i)) (Fin (d i)) k)) = r := by
  let φ : (Fin r → k) →ₗ[k] (Subalgebra.center k (Π i, Matrix (Fin (d i)) (Fin (d i)) k)) :=
    { toFun := fun c => ⟨fun i => scalar _ (c i), by
        rw [Subalgebra.mem_center_iff]
        intro b; funext i
        exact (Matrix.scalar_commute (c i) (fun _ => mul_comm _ _) (b i)).symm⟩
      map_add' := fun c c' => Subtype.ext (funext fun i => map_add _ _ _)
      map_smul' := fun c c' => Subtype.ext (funext fun i => by
        ext a b
        by_cases hab : a = b <;> simp [Matrix.scalar_apply, Matrix.diagonal_apply, hab]) }
  have hφ : Function.Bijective φ := by
    constructor
    · intro c c' h
      funext i
      have h1 := congrFun (congrFun (congrFun (congrArg Subtype.val h) i) 0) 0
      simpa [φ, Matrix.scalar_apply] using h1
    · rintro ⟨z, hz⟩
      have h1 (i) : z i ∈ Set.range (scalar (Fin (d i))) := by
        rw [← Matrix.center_eq_range, Semigroup.mem_center_iff]
        intro b
        have := congrFun (Subalgebra.mem_center_iff.1 hz (Pi.single i b)) i
        simpa using this
      choose c hc using h1
      exact ⟨c, Subtype.ext (funext hc)⟩
  rw [← (LinearEquiv.ofBijective φ hφ).finrank_eq]; simp

theorem finrank_center_group (G : Type*) [Group G] [Finite G] :
    finrank k (Subalgebra.center k (MonoidAlgebra k G)) = Nat.card (ConjClasses G) := by
  have : Finite (ConjClasses G) := Quotient.finite _
  have : Fintype (ConjClasses G) := Fintype.ofFinite _
  have hc (z : MonoidAlgebra k G) : z ∈ Subalgebra.center k (MonoidAlgebra k G) ↔
      ∀ a b, z.coeff (a * b) = z.coeff (b * a) := by
    rw [Subalgebra.mem_center_iff]
    constructor
    · intro h a b
      have h1 := congrArg (fun x => x.coeff b) (h (MonoidAlgebra.single a⁻¹ 1))
      simpa using h1
    · intro h y
      induction y using MonoidAlgebra.induction_linear with
      | zero => simp
      | add x y hx hy => rw [add_mul, mul_add, hx, hy]
      | single g c =>
        ext x
        simp [h g⁻¹ x, mul_comm]
  let φ : Subalgebra.center k (MonoidAlgebra k G) →ₗ[k] (ConjClasses G → k) :=
    { toFun := fun z => Quotient.lift z.1.coeff fun a b h => by
        obtain ⟨c, hc'⟩ := isConj_iff.1 h
        rw [← hc', (hc _).1 z.2, inv_mul_cancel_left]
      map_add' := fun z z' => by ext x; obtain ⟨x, rfl⟩ := ConjClasses.exists_rep x; rfl
      map_smul' := fun z z' => by ext x; obtain ⟨x, rfl⟩ := ConjClasses.exists_rep x; rfl }
  have hφ : Function.Bijective φ := by
    constructor
    · intro z z' h
      refine Subtype.ext (MonoidAlgebra.ext (Finsupp.ext fun x => ?_))
      exact congrFun h (ConjClasses.mk x)
    · intro F
      have : Fintype G := Fintype.ofFinite G
      refine ⟨⟨⟨Finsupp.equivFunOnFinite.symm fun g => F (ConjClasses.mk g)⟩, (hc _).2 fun a b => ?_⟩, ?_⟩
      · exact congrArg F (ConjClasses.mk_eq_mk_iff_isConj.2 (isConj_iff.2 ⟨b, by simp [mul_assoc]⟩))
      · ext x; obtain ⟨x, rfl⟩ := ConjClasses.exists_rep x; rfl
  rw [(LinearEquiv.ofBijective φ hφ).finrank_eq, finrank_fintype_fun_eq_card, Nat.card_eq_fintype_card]

end center

/-- The determinant of a block matrix with blocks `W i`, each of them repeated `d i` times. -/
theorem det_blocks {R : Type*} [CommRing R] {r : ℕ} {d : Fin r → ℕ}
    (W : ∀ i, Matrix (Fin (d i)) (Fin (d i)) R)
    (M : Matrix (Σ i, Fin (d i) × Fin (d i)) (Σ i, Fin (d i) × Fin (d i)) R)
    (h1 : ∀ i x y, M ⟨i, x⟩ ⟨i, y⟩ = if x.2 = y.2 then W i x.1 y.1 else 0)
    (h2 : ∀ i j x y, i ≠ j → M ⟨i, x⟩ ⟨j, y⟩ = 0) : M.det = ∏ i, (W i).det ^ d i := by
  have hM : M.BlockTriangular Sigma.fst := by
    rintro ⟨i, x⟩ ⟨j, y⟩ h
    exact h2 _ _ _ _ (ne_of_gt h)
  rw [hM.det_fintype]
  refine Finset.prod_congr rfl fun i _ => ?_
  rw [← Matrix.det_reindex_self (Equiv.sigmaSubtype i)]
  have : reindex (Equiv.sigmaSubtype i) (Equiv.sigmaSubtype i) (M.toSquareBlock Sigma.fst i) =
      blockDiagonal fun _ : Fin (d i) => W i := by
    ext x y
    rw [blockDiagonal_apply]; exact h1 i x y
  rw [this, det_blockDiagonal]; simp

variable {k G : Type*} [Field k] [Group G] [Fintype G] [DecidableEq G]

/-- Q5505098, **Frobenius determinant theorem**: let `G` be a finite group and `k` an algebraically closed
field whose characteristic does not divide the order of `G` (for instance `ℂ`). The determinant of the
matrix `(x_{g h⁻¹})` in independent variables `x_g` is the product of the powers `P i ^ d i` of pairwise
nonproportional irreducible polynomials, where the exponent `d i` is the degree of `P i`, and the number of
the `P i` is the number of conjugacy classes of `G`. -/
theorem frobenius_determinant [IsAlgClosed k] [NeZero (Nat.card G : k)] :
    ∃ (r : ℕ) (d : Fin r → ℕ) (P : Fin r → MvPolynomial G k),
      r = Nat.card (ConjClasses G) ∧
      (∀ i, Irreducible (P i) ∧ (P i).IsHomogeneous (d i) ∧ (P i).totalDegree = d i) ∧
      (∀ i j, i ≠ j → ¬Associated (P i) (P j)) ∧
      (Matrix.of fun g h : G => (X (g * h⁻¹) : MvPolynomial G k)).det = ∏ i, P i ^ d i := by
  classical
  obtain ⟨r, d, hd, ⟨e⟩⟩ := IsSemisimpleRing.exists_algEquiv_pi_matrix_of_isAlgClosed k (MonoidAlgebra k G)
  let J := Σ i, Fin (d i) × Fin (d i)
  let bG : Basis G k (MonoidAlgebra k G) := MonoidAlgebra.basis G k
  let bJ : Basis J k (Π i, Matrix (Fin (d i)) (Fin (d i)) k) := Pi.basis fun i => stdBasis k _ _
  let A : Matrix J G k := LinearMap.toMatrix bG bJ e.toLinearMap
  let B : Matrix G J k := LinearMap.toMatrix bJ bG e.symm.toLinearMap
  have hAB : A * B = 1 := by
    rw [← LinearMap.toMatrix_comp]; convert LinearMap.toMatrix_id bJ; ext1 x; simp
  have hBA : B * A = 1 := by
    rw [← LinearMap.toMatrix_comp]; convert LinearMap.toMatrix_id bG; ext1 x; simp
  have hJ (z : Π i, Matrix (Fin (d i)) (Fin (d i)) k) (j : J) : bJ.repr z j = z j.1 j.2.1 j.2.2 := by
    obtain ⟨i, a, b⟩ := j
    change (Pi.basis fun i => stdBasis k (Fin (d i)) (Fin (d i))).repr z ⟨i, (a, b)⟩ = z i a b
    rw [Pi.basis_repr]; simp [stdBasis]
  have hJ' (i) (x : Fin (d i) × Fin (d i)) : bJ ⟨i, x⟩ = Pi.single i (Matrix.single x.1 x.2 1) := by
    rw [← stdBasis_eq_single]; exact Pi.basis_apply _ _
  have hA (j : J) (g : G) : A j g = e (MonoidAlgebra.single g 1) j.1 j.2.1 j.2.2 := by
    exact (LinearMap.toMatrix_apply _ _ _ _ _).trans (hJ _ _)
  let Φ := chgEquiv hAB hBA
  let D (i : Fin r) : MvPolynomial J k := (gen fun a b => (⟨i, (a, b)⟩ : J)).det
  have hinj (i : Fin r) (a b a' b' : Fin (d i)) (h : (⟨i, (a, b)⟩ : J) = ⟨i, (a', b')⟩) :
      a = a' ∧ b = b' := by
    simpa using h
  have hD (i) : Irreducible (D i) := by
    have h1 (n : ℕ) (hn : n = d i) (hn0 : n ≠ 0) (f : Fin n → Fin n → J)
        (hf : ∀ i j i' j', f i j = f i' j' → i = i' ∧ j = j') : Irreducible (gen (k := k) f).det := by
      obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hn0
      exact irreducible_gen m f hf
    exact h1 (d i) rfl (hd i).ne _ (hinj i)
  let W (i : Fin r) : Matrix (Fin (d i)) (Fin (d i)) (MvPolynomial G k) :=
    .of fun a b => ∑ g, C (e (MonoidAlgebra.single g 1) i a b) * X g
  have hW (i) : Φ (D i) = (W i).det := by
    change Φ.toAlgHom (D i) = _
    rw [AlgHom.map_det]
    congr 1
    ext1 a b
    change aeval _ (X _) = _
    rw [aeval_X]
    exact Finset.sum_congr rfl fun g _ => by rw [hA]
  have hhom (i) : (W i).det.IsHomogeneous (d i) := by
    rw [Matrix.det_apply]
    refine IsHomogeneous.sum _ _ _ fun σ _ => ?_
    have h1 : (∏ a, W i (σ a) a).IsHomogeneous (d i) := by
      have := IsHomogeneous.prod Finset.univ (fun a => W i (σ a) a) (fun _ => 1) fun a _ =>
        IsHomogeneous.sum _ _ _ fun g _ => isHomogeneous_C_mul_X _ _
      simpa using this
    rcases Int.units_eq_one_or (Equiv.Perm.sign σ) with h | h
    · rwa [h, one_smul]
    · rw [h, Units.neg_smul, one_smul]; exact h1.neg
  have hirr (i) : Irreducible (W i).det := by
    rw [← hW]; exact (MulEquiv.irreducible_iff Φ).2 (hD i)
  refine ⟨r, d, fun i => (W i).det, ?_, fun i => ⟨hirr i, hhom i, (hhom i).totalDegree (hirr i).ne_zero⟩,
    fun i j hij h => ?_, ?_⟩
  · rw [← finrank_center_group k G, finrank_center_congr k e, finrank_center_pi_matrix]
  · -- evaluation at the matrices `0` in block `i` and `1` in the others
    have h1 : D i ∣ D j := by
      have := h.dvd
      simp only [← hW] at this
      exact (map_dvd_iff Φ).1 this
    let v : J → k := fun s => if s.1 = i then 0 else if s.2.1 = s.2.2 then 1 else 0
    have h2 : eval v (D i) = 0 := by
      rw [eval_gen]
      have : NeZero (d i) := hd i
      exact Matrix.det_eq_zero_of_row_eq_zero 0 fun b => by simp [v]
    have h3 : eval v (D j) = 1 := by
      rw [eval_gen]
      have : (Matrix.of fun a b => v ⟨j, (a, b)⟩) = (1 : Matrix (Fin (d j)) (Fin (d j)) k) := by
        ext a b
        simp [v, hij.symm, Matrix.one_apply]
      rw [this, Matrix.det_one]
    obtain ⟨c, hc⟩ := h1
    rw [hc, map_mul, h2, zero_mul] at h3
    exact zero_ne_one h3
  · -- the group matrix is conjugate to a block matrix
    let L (g : G) : Matrix J J k := LinearMap.toMatrix bJ bJ (LinearMap.mulLeft k (e (MonoidAlgebra.single g 1)))
    have hL (g a b : G) : (B * L g * A) a b = if g = a * b⁻¹ then 1 else 0 := by
      have h1 : B * L g * A = LinearMap.toMatrix bG bG (LinearMap.mulLeft k (MonoidAlgebra.single g 1)) := by
        rw [← LinearMap.toMatrix_comp, ← LinearMap.toMatrix_comp]
        refine congrArg _ (LinearMap.ext fun x => ?_)
        change e.symm (e _ * e x) = _ * x
        rw [← map_mul, e.symm_apply_apply]
      rw [h1, LinearMap.toMatrix_apply]
      change (MonoidAlgebra.single g (1 : k) * MonoidAlgebra.single b 1).coeff a = _
      rw [MonoidAlgebra.single_mul_single, mul_one, MonoidAlgebra.coeff_single, Finsupp.single_apply]
      by_cases h : a = g * b
      · rw [if_pos h, if_pos (eq_mul_inv_iff_mul_eq.2 h.symm)]
      · rw [if_neg h, if_neg fun h' => h (eq_mul_inv_iff_mul_eq.1 h').symm]
    let N : Matrix J J (MvPolynomial G k) := ∑ g, (X g : MvPolynomial G k) • (L g).map (C (σ := G))
    have h1 : (Matrix.of fun g h : G => (X (g * h⁻¹) : MvPolynomial G k)) = B.map (C (σ := G)) * N * A.map (C (σ := G)) := by
      rw [Matrix.mul_sum, Matrix.sum_mul]
      ext1 a b
      have h2 (g : G) : B.map (C (σ := G)) * ((X g : MvPolynomial G k) • (L g).map (C (σ := G))) * A.map (C (σ := G)) =
          (X g : MvPolynomial G k) • (B * L g * A).map (C (σ := G)) := by
        rw [Matrix.mul_smul, Matrix.smul_mul, Matrix.map_mul, Matrix.map_mul]
      simp only [h2, Matrix.sum_apply, Matrix.smul_apply, Matrix.map_apply, hL]
      simp
    rw [h1, det_conj_of_mul_eq_one (by rw [← Matrix.map_mul, hBA, Matrix.map_one _ (map_zero _) (map_one _)])
      (by rw [← Matrix.map_mul, hAB, Matrix.map_one _ (map_zero _) (map_one _)])]
    have hLe (g : G) (i i') (x : Fin (d i) × Fin (d i)) (y : Fin (d i') × Fin (d i')) :
        L g ⟨i, x⟩ ⟨i', y⟩ = (e (MonoidAlgebra.single g 1) *
          Pi.single i' (Matrix.single y.1 y.2 1) : Π i, Matrix (Fin (d i)) (Fin (d i)) k) i x.1 x.2 := by
      refine (LinearMap.toMatrix_apply _ _ _ _ _).trans ?_
      rw [hJ, hJ']; rfl
    refine det_blocks W N (fun i x y => ?_) fun i j x y hij => ?_
    · simp only [N, Matrix.sum_apply, Matrix.smul_apply, Matrix.map_apply, hLe, Pi.mul_apply,
        Pi.single_eq_same, smul_eq_mul]
      by_cases h : x.2 = y.2
      · simp [h, W, mul_comm]
      · simp [h]
    · simp only [N, Matrix.sum_apply, Matrix.smul_apply, Matrix.map_apply, hLe, Pi.mul_apply,
        Pi.single_eq_of_ne hij, smul_eq_mul]
      simp

end Thousand.Algebra2FrobeniusDeterminant
