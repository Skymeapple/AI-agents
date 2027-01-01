import Undergrad.AlgebraJordan
import Mathlib.RingTheory.MvPowerSeries.Inverse
import Mathlib.RingTheory.MvPolynomial.Homogeneous
import Mathlib.RingTheory.MvPolynomial.MonomialOrder
import Mathlib.Data.Finsupp.MonomialOrder
import Mathlib.RingTheory.PowerSeries.Basic
import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Tactic

/-! # MacMahon's master theorem -/

namespace Thousand.MacMahon

open Finset MvPolynomial
open scoped MonomialOrder

/-- The coefficient of the monomial `k`. -/
local notation "co[" k "]" p:max => AddMonoidAlgebra.coeff p k

variable {n : ℕ} {S T : Type*} [CommRing S] [CommRing T]

/-- The linear form `∑ j, A i j X j`. -/
noncomputable def lin (A : Matrix (Fin n) (Fin n) S) (i : Fin n) : MvPolynomial (Fin n) S := ∑ j, C (A i j) * X j

/-- `∏ i, (∑ j, A i j X j) ^ k i`. -/
noncomputable def pw (A : Matrix (Fin n) (Fin n) S) (k : Fin n →₀ ℕ) : MvPolynomial (Fin n) S := ∏ i, lin A i ^ k i

/-- The sum of the diagonal coefficients of degree `d` (the trace of the `d`-th symmetric power of `A`). -/
noncomputable def h (A : Matrix (Fin n) (Fin n) S) (d : ℕ) : S := ∑ k ∈ univ.finsuppAntidiag d, co[k] (pw A k)

theorem mem_anti {k : Fin n →₀ ℕ} {d : ℕ} : k ∈ (univ : Finset (Fin n)).finsuppAntidiag d ↔ ∑ i, k i = d := by
  rw [mem_finsuppAntidiag]; simp

theorem pw_hom (A : Matrix (Fin n) (Fin n) S) (k : Fin n →₀ ℕ) : (pw A k).IsHomogeneous (∑ i, k i) := by
  refine IsHomogeneous.prod _ _ _ fun i _ => ?_
  have : (lin A i).IsHomogeneous 1 := IsHomogeneous.sum _ _ _ fun j _ => (isHomogeneous_X _ j).C_mul _
  simpa using this.pow (k i)

theorem pw_mul (A B : Matrix (Fin n) (Fin n) S) (k : Fin n →₀ ℕ) :
    pw (A * B) k = ∑ m ∈ univ.finsuppAntidiag (∑ i, k i), C (co[m] (pw A k)) * pw B m := by
  have h1 : ∀ i, lin (A * B) i = aeval (lin B) (lin A i) := by
    intro i
    simp only [lin, map_sum, map_mul, aeval_C, aeval_X, Matrix.mul_apply, mul_sum, sum_mul, algebraMap_eq]
    rw [sum_comm]
    exact sum_congr rfl fun j _ => sum_congr rfl fun l _ => by ring
  have h2 : pw (A * B) k = aeval (lin B) (pw A k) := by simp only [pw, h1, map_prod, map_pow]
  have h3 : pw A k = ∑ m ∈ univ.finsuppAntidiag (∑ i, k i), monomial m (co[m] (pw A k)) := by
    conv_lhs => rw [as_sum (pw A k)]
    refine sum_subset (fun m hm => ?_) fun m _ hm => by rw [notMem_support_iff.1 hm, monomial_zero]
    rw [mem_anti]
    have := pw_hom A k (mem_support_iff.1 hm)
    rw [← this, Finsupp.weight_apply]
    simp [Finsupp.sum_fintype]
  rw [h2]
  conv_lhs => rw [h3]
  rw [map_sum]
  refine sum_congr rfl fun m _ => ?_
  rw [aeval_monomial, algebraMap_eq, Finsupp.prod_fintype _ _ (by simp)]; rfl

theorem h_mul_comm (A B : Matrix (Fin n) (Fin n) S) (d : ℕ) : h (A * B) d = h (B * A) d := by
  have key : ∀ A B : Matrix (Fin n) (Fin n) S, h (A * B) d =
      ∑ k ∈ univ.finsuppAntidiag d, ∑ m ∈ univ.finsuppAntidiag d, co[m] (pw A k) * co[k] (pw B m) := by
    intro A B
    refine sum_congr rfl fun k hk => ?_
    rw [pw_mul, mem_anti.1 hk, coeff_sum]; simp only [coeff_C_mul]
  rw [key, key, sum_comm]
  exact sum_congr rfl fun k _ => sum_congr rfl fun m _ => mul_comm _ _

theorem h_map (f : S →+* T) (A : Matrix (Fin n) (Fin n) S) (d : ℕ) : h (A.map f) d = f (h A d) := by
  have h1 : ∀ i, lin (A.map f) i = map f (lin A i) := fun i => by simp [lin]
  simp only [h, map_sum, pw, h1, ← map_pow, ← map_prod, coeff_map]

/-! ### Triangular matrices -/

theorem coeff_prod_le (m : MonomialOrder (Fin n)) {ι : Type*} (s : Finset ι) (f : ι → MvPolynomial (Fin n) S)
    (a : ι → Fin n →₀ ℕ) (hf : ∀ i, m.degree (f i) ≼[m] a i) :
    m.degree (∏ i ∈ s, f i) ≼[m] ∑ i ∈ s, a i ∧ co[∑ i ∈ s, a i] (∏ i ∈ s, f i) = ∏ i ∈ s, co[a i] (f i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [m.degree_one]
  | insert i s hi ih =>
    rw [prod_insert hi, sum_insert hi, prod_insert hi]
    refine ⟨?_, by rw [m.coeff_mul_of_add_of_degree_le (hf i) ih.1, ih.2]⟩
    refine (m.degree_mul_le).trans ?_
    rw [map_add, map_add]; exact add_le_add (hf i) ih.1

theorem diag_triangular {A : Matrix (Fin n) (Fin n) S} (hA : ∀ i j, j < i → A i j = 0) (k : Fin n →₀ ℕ) :
    co[k] (pw A k) = ∏ i, A i i ^ k i := by
  let m : MonomialOrder (Fin n) := MonomialOrder.lex
  have hd : ∀ i, m.degree (lin A i) ≼[m] Finsupp.single i 1 := by
    intro i
    refine m.degree_sum_le.trans (Finset.sup_le fun j _ => ?_)
    rcases lt_or_ge j i with hj | hj
    · rw [hA i j hj, C_0, zero_mul, m.degree_zero, map_zero]; exact bot_le
    · refine (m.degree_mul_le).trans ?_
      rw [map_add, m.degree_C, map_zero, zero_add]
      refine (m.degree_X_le_single).trans ?_
      rcases hj.eq_or_lt with rfl | hj
      · exact le_rfl
      · exact (MonomialOrder.lex_lt_iff.2 (Finsupp.Lex.single_lt_iff.2 hj)).le
  have hc : ∀ i, co[Finsupp.single i 1] (lin A i) = A i i := by
    intro i
    rw [lin, coeff_sum, sum_eq_single i]
    · simp [coeff_C_mul]
    · intro j _ hj; rw [coeff_C_mul, X, coeff_monomial, if_neg, mul_zero]
      intro h; exact hj (Finsupp.single_left_injective one_ne_zero h.symm)
    · simp
  have hp : ∀ i (q : ℕ), m.degree (lin A i ^ q) ≼[m] q • Finsupp.single i 1 ∧
      co[q • Finsupp.single i 1] (lin A i ^ q) = A i i ^ q := by
    intro i q
    have := coeff_prod_le m (range q) (fun _ => lin A i) (fun _ => Finsupp.single i 1) fun _ => hd i
    simpa [hc] using this
  have := (coeff_prod_le m univ (fun i => lin A i ^ k i) (fun i => k i • Finsupp.single i 1) fun i => (hp i _).1).2
  have hk : ∑ i, k i • (Finsupp.single i 1 : Fin n →₀ ℕ) = k := by
    conv_rhs => rw [← Finsupp.sum_single k, Finsupp.sum_fintype _ _ (by simp)]
    exact sum_congr rfl fun i _ => by simp
  rw [hk] at this
  rw [pw, this]; exact prod_congr rfl fun i _ => (hp i _).2

/-- The statement to be proved for all matrices, in one variable. -/
def Good (A : Matrix (Fin n) (Fin n) S) : Prop :=
  PowerSeries.mk (h A) * (A.charpolyRev : PowerSeries S) = 1

theorem good_triangular {A : Matrix (Fin n) (Fin n) S} (hA : ∀ i j, j < i → A i j = 0) : Good A := by
  have h1 : PowerSeries.mk (h A) = ∏ i, PowerSeries.mk fun d => A i i ^ d := by
    ext d
    rw [PowerSeries.coeff_mk, PowerSeries.coeff_prod, h]
    refine sum_congr (by ext; simp) fun k _ => ?_
    rw [diag_triangular hA]; simp
  have h2 : A.charpolyRev = ∏ i, (1 - Polynomial.X * Polynomial.C (A i i)) := by
    rw [Matrix.charpolyRev, Matrix.det_of_isUpperTriangular]
    · simp
    · intro i j hij
      have hij : j < i := hij
      simp [hA i j hij, Matrix.one_apply_ne hij.ne']
  have h3 : ∀ c : S, PowerSeries.mk (fun d => c ^ d) * ((1 - Polynomial.X * Polynomial.C c : Polynomial S) : PowerSeries S) = 1 := by
    intro c
    push_cast
    ext d
    rw [mul_sub, mul_one, ← mul_assoc]
    rcases d with _ | d
    · simp
    · simp [PowerSeries.coeff_succ_mul_X, pow_succ, PowerSeries.coeff_one]
  unfold Good
  rw [h1, h2]
  have : ((∏ i, (1 - Polynomial.X * Polynomial.C (A i i)) : Polynomial S) : PowerSeries S) =
      ∏ i, ((1 - Polynomial.X * Polynomial.C (A i i) : Polynomial S) : PowerSeries S) :=
    map_prod Polynomial.coeToPowerSeries.ringHom _ _
  rw [this, ← prod_mul_distrib]
  exact prod_eq_one fun i _ => h3 _

theorem good_conj {A P Q : Matrix (Fin n) (Fin n) S} (hPQ : P * Q = 1) (hg : Good (Q * A * P)) : Good A := by
  have hQP : Q * P = 1 := mul_eq_one_comm.1 hPQ
  have h1 : h (Q * A * P) = h A := by
    funext d; rw [h_mul_comm, ← mul_assoc, hPQ, one_mul]
  have h2 : (Q * A * P).charpolyRev = A.charpolyRev := by
    have e : ∀ A B : Matrix (Fin n) (Fin n) S, (A * B).map (Polynomial.C : S →+* _) = A.map Polynomial.C * B.map Polynomial.C :=
      fun A B => Matrix.map_mul
    have e1 : Q.map (Polynomial.C : S →+* _) * P.map Polynomial.C = 1 := by rw [← e, hQP]; simp
    have : (1 - (Polynomial.X : Polynomial S) • (Q * A * P).map Polynomial.C) =
        Q.map Polynomial.C * (1 - (Polynomial.X : Polynomial S) • A.map Polynomial.C) * P.map Polynomial.C := by
      rw [e, e, mul_sub, sub_mul, mul_one, e1, Matrix.mul_smul, Matrix.smul_mul]
    rw [Matrix.charpolyRev, this, Matrix.det_mul, Matrix.det_mul, mul_right_comm, ← Matrix.det_mul, e1, Matrix.det_one,
      one_mul, Matrix.charpolyRev]
  unfold Good at hg ⊢; rwa [h1, h2] at hg

theorem good_complex (A : Matrix (Fin n) (Fin n) ℂ) : Good A := by
  let f : Module.End ℂ (Fin n → ℂ) := Matrix.toLin' A
  obtain ⟨b, hb⟩ := Undergrad.Reduction.isTriangularizable_of_isAlgClosed f
  let e : Fin (Module.finrank ℂ (Fin n → ℂ)) ≃ Fin n := finCongr (by simp)
  let b' := b.reindex e
  let c := Pi.basisFun ℂ (Fin n)
  refine good_conj (P := c.toMatrix b') (Q := b'.toMatrix c) (c.toMatrix_mul_toMatrix_flip b') (good_triangular ?_)
  have h1 : b'.toMatrix c * A * c.toMatrix b' = LinearMap.toMatrix b' b' f := by
    rw [← basis_toMatrix_mul_linearMap_toMatrix_mul_basis_toMatrix b' c b' c f]
    congr 2
    rw [← LinearMap.toMatrix_toLin c c A]; rfl
  rw [h1]
  intro i j hij
  have := hb (show e.symm j < e.symm i from hij)
  rw [LinearMap.toMatrix_apply] at this ⊢
  simpa [b'] using this

/-- One coefficient of the identity. -/
noncomputable def defect (A : Matrix (Fin n) (Fin n) S) (d : ℕ) : S :=
  ∑ p ∈ antidiagonal d, h A p.1 * A.charpolyRev.coeff p.2 - if d = 0 then 1 else 0

theorem good_iff (A : Matrix (Fin n) (Fin n) S) : Good A ↔ ∀ d, defect A d = 0 := by
  unfold Good defect
  rw [PowerSeries.ext_iff]
  refine forall_congr' fun d => ?_
  rw [PowerSeries.coeff_mul, PowerSeries.coeff_one, sub_eq_zero]; simp

theorem defect_map (f : S →+* T) (A : Matrix (Fin n) (Fin n) S) (d : ℕ) : defect (A.map f) d = f (defect A d) := by
  have h1 : (A.map f).charpolyRev = A.charpolyRev.map f := by
    rw [Matrix.charpolyRev, Matrix.charpolyRev, ← Polynomial.coe_mapRingHom, RingHom.map_det]
    congr 1; ext i j : 2
    by_cases hij : i = j <;> simp [hij]
  simp only [defect, h_map, h1, Polynomial.coeff_map, map_sub, map_sum, map_mul]
  congr 1; split_ifs <;> simp

theorem good (A : Matrix (Fin n) (Fin n) S) : Good A := by
  have univ0 : ∀ d, defect (Matrix.mvPolynomialX (Fin n) (Fin n) ℤ) d = 0 := by
    intro d
    apply map_injective (Int.castRingHom ℂ) Int.cast_injective
    rw [map_zero]
    refine MvPolynomial.funext fun x => ?_
    rw [map_zero]
    have := (good_iff _).1 (good_complex (Matrix.of fun i j => x (i, j))) d
    have e : (Matrix.of fun i j => x (i, j)) = (Matrix.mvPolynomialX (Fin n) (Fin n) ℤ).map
        ((eval x).comp (map (Int.castRingHom ℂ))) := by ext; simp
    rw [e, defect_map] at this
    exact this
  rw [good_iff]
  intro d
  have e : A = (Matrix.mvPolynomialX (Fin n) (Fin n) ℤ).map (eval₂Hom (Int.castRingHom S) fun p => A p.1 p.2) := by
    ext; simp
  rw [e, defect_map, univ0, map_zero]

/-! ### Many variables -/

variable {R : Type*} [CommRing R]

/-- `X i ↦ t X i`. -/
noncomputable def grade : MvPolynomial (Fin n) R →+* Polynomial (MvPolynomial (Fin n) R) :=
  eval₂Hom (Polynomial.C.comp C) fun i => Polynomial.X * Polynomial.C (X i)

theorem coeff_grade (p : MvPolynomial (Fin n) R) (j : ℕ) (m : Fin n →₀ ℕ) :
    co[m] ((grade p).coeff j) = if ∑ i, m i = j then co[m] p else 0 := by
  induction p using MvPolynomial.monomial_add_induction_on with
  | C r =>
    have : grade (C r : MvPolynomial (Fin n) R) = Polynomial.C (C r) := by simp [grade]
    rw [this, Polynomial.coeff_C, coeff_C]
    by_cases hm : m = 0
    · subst hm; by_cases hj : j = 0 <;> simp [hj, eq_comm]
    · rw [if_neg hm, ite_self]; split_ifs <;> simp [coeff_C, hm]
  | monomial_add k r p _ _ ih =>
    have : grade (monomial k r : MvPolynomial (Fin n) R) =
        Polynomial.C (monomial k r) * Polynomial.X ^ (∑ i, k i) := by
      rw [grade, coe_eval₂Hom, eval₂_monomial, Finsupp.prod_fintype _ _ (by simp), monomial_eq,
        Finsupp.prod_fintype _ _ (by simp)]
      simp only [mul_pow, prod_mul_distrib, prod_pow_eq_pow_sum, RingHom.comp_apply, map_mul, map_prod, map_pow]
      ring
    rw [map_add, Polynomial.coeff_add, AddMonoidAlgebra.coeff_add, AddMonoidAlgebra.coeff_add, Finsupp.add_apply,
      Finsupp.add_apply, ih, this, Polynomial.coeff_C_mul, Polynomial.coeff_X_pow,
      coeff_monomial]
    by_cases hk : m = k
    · subst hk; by_cases hj : ∑ i, m i = j
      · subst hj; simp
      · simp [hj, Ne.symm hj]
    · rw [if_neg hk]; split_ifs <;> simp [Ne.symm hk, hk]

/-- The matrix with the entries `X i * A i j`. -/
noncomputable def XA (A : Matrix (Fin n) (Fin n) R) : Matrix (Fin n) (Fin n) (MvPolynomial (Fin n) R) :=
  Matrix.of fun i j => X i * C (A i j)

theorem coeff_h_XA (A : Matrix (Fin n) (Fin n) R) (d : ℕ) (m : Fin n →₀ ℕ) :
    co[m] (h (XA A) d) = if ∑ i, m i = d then co[m] (pw A m) else 0 := by
  have h1 : ∀ k : Fin n →₀ ℕ, pw (XA A) k = C (monomial k 1) * map C (pw A k) := by
    intro k
    have : ∀ i, lin (XA A) i = C (X i) * map C (lin A i) := fun i => by
      simp only [lin, XA, Matrix.of_apply, map_sum, mul_sum, map_mul, map_C, map_X, mul_assoc]
    simp only [pw, this, mul_pow, prod_mul_distrib, map_prod, map_pow]
    congr 1
    rw [monomial_eq, C_1, one_mul, Finsupp.prod_fintype _ _ (by simp), map_prod]
    simp only [map_pow]
  have h2 : h (XA A) d = ∑ k ∈ univ.finsuppAntidiag d, monomial k (co[k] (pw A k)) := by
    refine sum_congr rfl fun k _ => ?_
    rw [h1, coeff_C_mul, coeff_map, mul_comm, C_mul_monomial, mul_one]
  rw [h2, coeff_sum]
  simp only [coeff_monomial]
  rw [sum_ite_eq]; simp only [mem_anti]

theorem charpolyRev_XA (A : Matrix (Fin n) (Fin n) R) : (XA A).charpolyRev = grade (1 - XA A).det := by
  rw [Matrix.charpolyRev, RingHom.map_det]
  congr 1; ext i j : 2
  by_cases hij : i = j <;> simp [hij, XA, grade] <;> ring

/-- The power series with the coefficients on the left side of the theorem. -/
noncomputable def series (A : Matrix (Fin n) (Fin n) R) : MvPowerSeries (Fin n) R := fun k => co[k] (pw A k)

/-- **MacMahon's master theorem**, product form. -/
theorem macMahon_mul (A : Matrix (Fin n) (Fin n) R) :
    series A * ((1 - XA A).det : MvPowerSeries (Fin n) R) = 1 := by
  ext m
  have key := (good_iff _).1 (good (XA A)) (∑ i, m i)
  rw [defect, sub_eq_zero] at key
  have key := congrArg (fun p => co[m] p) key
  rw [coeff_sum] at key
  simp only [coeff_mul, coeff_h_XA, charpolyRev_XA, coeff_grade] at key
  rw [sum_comm] at key
  rw [MvPowerSeries.coeff_mul, MvPowerSeries.coeff_one]
  have hm : (∑ i, m i = 0) ↔ m = 0 := by
    rw [sum_eq_zero_iff]; simp [Finsupp.ext_iff]
  trans co[m] (if ∑ i, m i = 0 then (1 : MvPolynomial (Fin n) R) else 0)
  · rw [← key]
    refine sum_congr rfl fun p hp => ?_
    rw [HasAntidiagonal.mem_antidiagonal] at hp
    rw [sum_eq_single (∑ i, p.1 i, ∑ i, p.2 i)]
    · simp only [if_true, coeff_coe]; rfl
    · rintro ⟨i, j⟩ _ hne
      by_cases h1 : ∑ i, p.1 i = i
      · by_cases h2 : ∑ i, p.2 i = j
        · exact absurd (by rw [h1, h2]) hne
        · simp [h2]
      · simp [h1]
    · intro h; refine absurd ?_ h
      rw [HasAntidiagonal.mem_antidiagonal, ← sum_add_distrib, ← hp]; rfl
  · simp only [hm]
    split_ifs with h
    · simp [h]
    · simp

/-- Q6722024, **MacMahon Master theorem**: for an `n × n` matrix `A` over a commutative ring, the coefficient of
`x₁^k₁ ⋯ xₙ^kₙ` in `∏ i, (∑ j, a i j x j) ^ k i` is the coefficient of the same monomial in the power series
`1 / det (δ i j - x i a i j)`. -/
theorem macMahon (A : Matrix (Fin n) (Fin n) R) (k : Fin n →₀ ℕ) :
    co[k] (∏ i, (∑ j, C (A i j) * X j) ^ k i) =
      MvPowerSeries.coeff k (MvPowerSeries.invOfUnit
        ((Matrix.of fun i j => (if i = j then 1 else 0) - X i * C (A i j) : Matrix _ _ (MvPolynomial (Fin n) R)).det :
          MvPowerSeries (Fin n) R) 1) := by
  have h1 : (Matrix.of fun i j => (if i = j then 1 else 0) - X i * C (A i j) : Matrix _ _ (MvPolynomial (Fin n) R)) =
      1 - XA A := by
    ext i j : 2; simp [XA, Matrix.one_apply]
  rw [h1]
  have h2 := macMahon_mul A
  set D : MvPowerSeries (Fin n) R := ((1 - XA A).det : MvPowerSeries (Fin n) R)
  have h3 : MvPowerSeries.constantCoeff (series A) = 1 := by
    change co[0] (pw A 0) = 1
    simp [pw]
  have h4 : MvPowerSeries.constantCoeff D = ((1 : Rˣ) : R) := by
    have := congrArg MvPowerSeries.constantCoeff h2
    rwa [map_mul, h3, one_mul, map_one] at this
  have h5 : MvPowerSeries.invOfUnit D 1 = series A := by
    rw [← one_mul (MvPowerSeries.invOfUnit D 1), ← h2, mul_assoc, MvPowerSeries.mul_invOfUnit D 1 h4, mul_one]
  rw [h5]; rfl

end Thousand.MacMahon
