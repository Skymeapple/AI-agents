import Mathlib.Analysis.Distribution.Distribution
import Mathlib.Analysis.Distribution.SchwartzSpace.Fourier
import Mathlib.Analysis.Calculus.LineDeriv.IntegrationByParts
import Mathlib.Analysis.Fourier.Inversion
import Mathlib.Algebra.MvPolynomial.Funext
import Mathlib.RingTheory.MvPolynomial.Homogeneous
import Mathlib.LinearAlgebra.Vandermonde
import Mathlib.Topology.Algebra.MvPolynomial

/-! # The Malgrange-Ehrenpreis theorem -/

open MeasureTheory Distributions LineDeriv TopologicalSpace
open scoped ContDiff SchwartzMap FourierTransform RealInnerProductSpace

namespace Thousand.MalgrangeEhrenpreis

variable {d : ℕ}

/-- `ℝᵈ`. -/
abbrev V (d : ℕ) := EuclideanSpace ℝ (Fin d)

/-- Complex valued distributions on `ℝᵈ`. -/
abbrev Dist (d : ℕ) := 𝓓'((⊤ : Opens (V d)), ℂ)

/-- Complex valued test functions on `ℝᵈ`. -/
abbrev Test (d : ℕ) := 𝓓((⊤ : Opens (V d)), ℂ)

/-- The operator obtained from a polynomial `Q = ∑ c_m X^m` by replacing each monomial `X^m` by the product of the powers
`D i ^ m i`, `i` running through the list `l`. -/
noncomputable def op {M : Type*} [AddCommGroup M] [Module ℂ M] (l : List (Fin d)) (D : Fin d → Module.End ℂ M)
    (Q : MvPolynomial (Fin d) ℂ) : Module.End ℂ M :=
  ∑ m ∈ Q.support, Q.coeff m • (l.map fun i => D i ^ m i).prod

/-- The partial derivative `∂ᵢ` of distributions. -/
noncomputable def partialD (i : Fin d) : Module.End ℂ (Dist d) where
  toFun T := ∂_{EuclideanSpace.single i (1 : ℝ)} T
  map_add' S T := lineDerivOp_add _ S T
  map_smul' c T := by
    ext φ
    simp

/-- The constant coefficient operator `P(∂) = ∑ c_m ∂^m`, `∂^m = ∂₁^{m₁} ⋯ ∂_d^{m_d}`, on distributions. -/
noncomputable def diffOp (P : MvPolynomial (Fin d) ℂ) : Module.End ℂ (Dist d) := op (List.finRange d) partialD P

/-- The partial derivative of test functions. -/
noncomputable def dT (i : Fin d) : Module.End ℂ (Test d) :=
  (TestFunction.lineDerivCLM ℂ (EuclideanSpace.single i (1 : ℝ)) : Test d →L[ℂ] Test d).toLinearMap

/-- Real test functions as complex test functions. -/
noncomputable def J : 𝓓((⊤ : Opens (V d)), ℝ) →L[ℝ] Test d := TestFunction.postcompCLM Complex.ofRealCLM

lemma J_apply (φ : 𝓓((⊤ : Opens (V d)), ℝ)) (x : V d) : J φ x = (φ x : ℂ) := by
  simp [J]

lemma dT_apply (i : Fin d) (φ : Test d) (x : V d) : dT i φ x = fderiv ℝ φ x (EuclideanSpace.single i (1 : ℝ)) := by
  change TestFunction.lineDerivCLM ℂ _ φ x = _
  rw [TestFunction.lineDerivCLM_eq_fderivCLM]
  simp

lemma J_dT (i : Fin d) (φ : 𝓓((⊤ : Opens (V d)), ℝ)) : J (-∂_{EuclideanSpace.single i (1 : ℝ)} φ) = (-dT i) (J φ) := by
  rw [map_neg]
  change -J (TestFunction.lineDerivCLM ℝ _ φ) = -(dT i (J φ))
  congr 1
  ext x
  have hd : DifferentiableAt ℝ φ x := (φ.contDiff.differentiable (by simp)).differentiableAt
  rw [J_apply, dT_apply, TestFunction.lineDerivCLM_eq_fderivCLM]
  have e : (J φ : V d → ℂ) = fun x => (φ x : ℂ) := funext fun x => J_apply φ x
  have h := (Complex.ofRealCLM.hasFDerivAt.comp x hd.hasFDerivAt).fderiv
  rw [e]
  change _ = fderiv ℝ (Complex.ofRealCLM ∘ φ) x _
  rw [h]; simp

/-- A test function as a Schwartz function. -/
noncomputable def toSchwartz : Test d →L[ℂ] 𝓢(V d, ℂ) :=
  TestFunction.mkCLM ℂ (fun φ => HasCompactSupport.toSchwartzMap φ.hasCompactSupport (φ.contDiff.of_le (by simp)))
    (fun _ _ => by ext; rfl) (fun _ _ => by ext; rfl) fun K hK => by
      let A : 𝓓^{⊤}_{K}(V d, ℂ) →ₗ[ℂ] 𝓢(V d, ℂ) :=
        { toFun := fun φ => HasCompactSupport.toSchwartzMap (TestFunction.ofSupportedIn hK φ).hasCompactSupport
            ((TestFunction.ofSupportedIn hK φ).contDiff.of_le (by simp))
          map_add' := fun _ _ => by ext; rfl
          map_smul' := fun _ _ => by ext; rfl }
      change Continuous A
      obtain ⟨R, hR⟩ := K.isCompact.isBounded.subset_closedBall 0
      refine (ContDiffMapSupportedIn.withSeminorms ℂ (V d) ℂ ⊤ K).continuous_of_isBounded
        (schwartz_withSeminorms ℂ (V d) ℂ) A (.of_real fun ⟨k, n⟩ => ⟨{n}, max R 0 ^ k, fun φ => ?_⟩)
      rw [Finset.sup_singleton]
      refine SchwartzMap.seminorm_le_bound ℂ k n _ (by positivity) fun x => ?_
      change ‖x‖ ^ k * ‖iteratedFDeriv ℝ n φ x‖ ≤ _
      by_cases hx : x ∈ K
      · have h1 : ‖x‖ ≤ max R 0 := by
          have := hR hx
          rw [mem_closedBall_zero_iff] at this; exact this.trans (le_max_left _ _)
        exact mul_le_mul (pow_le_pow_left₀ (norm_nonneg _) h1 k)
          (ContDiffMapSupportedIn.norm_iteratedFDeriv_apply_le_seminorm_top ℂ) (norm_nonneg _) (by positivity)
      · have h1 : iteratedFDeriv ℝ n φ x = 0 := by
          refine Function.notMem_support.1 fun h => hx ?_
          exact φ.tsupport_subset (support_iteratedFDeriv_subset n h)
        rw [h1, norm_zero, mul_zero]; positivity

lemma toSchwartz_apply (φ : Test d) (x : V d) : toSchwartz φ x = φ x := rfl

/-! ## Polynomials of operators -/

section op

variable {M : Type*} [AddCommGroup M] [Module ℂ M] {l : List (Fin d)} {D : Fin d → Module.End ℂ M}

lemma op_eq {Q : MvPolynomial (Fin d) ℂ} {s : Finset (Fin d →₀ ℕ)} (hs : Q.support ⊆ s) :
    op l D Q = ∑ m ∈ s, Q.coeff m • (l.map fun i => D i ^ m i).prod :=
  Finset.sum_subset hs fun m _ hm => by rw [MvPolynomial.notMem_support_iff.1 hm, zero_smul]

lemma op_add (P Q : MvPolynomial (Fin d) ℂ) : op l D (P + Q) = op l D P + op l D Q := by
  classical
  rw [op_eq (s := P.support ∪ Q.support) MvPolynomial.support_add, op_eq (s := P.support ∪ Q.support) Finset.subset_union_left,
    op_eq (Q := Q) (s := P.support ∪ Q.support) Finset.subset_union_right, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun m _ => by rw [MvPolynomial.coeff_add, add_smul]

lemma op_smul (c : ℂ) (Q : MvPolynomial (Fin d) ℂ) : op l D (c • Q) = c • op l D Q := by
  rw [op_eq (s := Q.support) MvPolynomial.support_smul, op, Finset.smul_sum]
  exact Finset.sum_congr rfl fun m _ => by rw [MvPolynomial.coeff_smul, smul_assoc]

lemma op_C (c : ℂ) : op l D (MvPolynomial.C c) = c • 1 := by
  classical
  rw [op_eq (s := {0}) (by rw [MvPolynomial.C_apply]; exact MvPolynomial.support_monomial_subset), Finset.sum_singleton, MvPolynomial.coeff_zero_C]
  congr 1
  refine List.prod_eq_one fun x hx => ?_
  obtain ⟨i, -, rfl⟩ := List.mem_map.1 hx
  simp

lemma op_sum {ι : Type*} (s : Finset ι) (Q : ι → MvPolynomial (Fin d) ℂ) : op l D (∑ j ∈ s, Q j) = ∑ j ∈ s, op l D (Q j) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [op]
  | insert j s hj ih => rw [Finset.sum_insert hj, Finset.sum_insert hj, op_add, ih]

/-- On a joint eigenfunctional of the `D i` the operator acts as multiplication by the value of the polynomial. -/
lemma op_eigen (hl : l.Perm (List.finRange d)) {L : M →ₗ[ℂ] ℂ} {ζ : Fin d → ℂ} (h : ∀ i φ, L (D i φ) = ζ i * L φ)
    (Q : MvPolynomial (Fin d) ℂ) (φ : M) : L (op l D Q φ) = MvPolynomial.eval ζ Q * L φ := by
  have hp : ∀ i (k : ℕ) φ, L ((D i ^ k) φ) = ζ i ^ k * L φ := fun i k => by
    induction k with
    | zero => intro φ; simp
    | succ k ih => intro φ; rw [pow_succ, Module.End.mul_apply, ih, h, pow_succ, mul_assoc]
  have hm : ∀ (m : Fin d →₀ ℕ) (l : List (Fin d)) φ, L ((l.map fun i => D i ^ m i).prod φ) = (l.map fun i => ζ i ^ m i).prod * L φ := by
    intro m l
    induction l with
    | nil => intro φ; simp
    | cons i l ih => intro φ; rw [List.map_cons, List.prod_cons, Module.End.mul_apply, hp, ih, List.map_cons, List.prod_cons, mul_assoc]
  rw [op, LinearMap.sum_apply, map_sum, MvPolynomial.eval_eq', Finset.sum_mul]
  refine Finset.sum_congr rfl fun m _ => ?_
  rw [LinearMap.smul_apply, map_smul, hm, smul_eq_mul, mul_assoc]
  congr 2
  rw [(hl.map _).prod_eq, ← List.ofFn_eq_map, List.prod_ofFn]

end op

/-- The operators on distributions are transposed to the operators on test functions. -/
lemma transpose (l : List (Fin d)) (P : MvPolynomial (Fin d) ℂ) {T : Dist d} {T' : Test d →ₗ[ℂ] ℂ} (h : ∀ φ, T φ = T' (J φ))
    (φ : 𝓓((⊤ : Opens (V d)), ℝ)) : op l partialD P T φ = T' (op l.reverse (fun i => -dT i) P (J φ)) := by
  have h1 : ∀ (i : Fin d) (T : Dist d) (T' : Test d →ₗ[ℂ] ℂ), (∀ φ, T φ = T' (J φ)) →
      ∀ φ, partialD i T φ = (T' ∘ₗ (-dT i)) (J φ) := fun i T T' h φ => by
    change ∂_{EuclideanSpace.single i (1 : ℝ)} T φ = T' ((-dT i) (J φ))
    rw [Distribution.lineDerivOp_apply_apply, h, J_dT]
  have h2 : ∀ (i : Fin d) (k : ℕ) (T : Dist d) (T' : Test d →ₗ[ℂ] ℂ), (∀ φ, T φ = T' (J φ)) →
      ∀ φ, (partialD i ^ k) T φ = (T' ∘ₗ (-dT i) ^ k) (J φ) := fun i k => by
    induction k with
    | zero => intro T T' h φ; exact h φ
    | succ k ih =>
      intro T T' h φ
      rw [pow_succ, Module.End.mul_apply, ih _ _ (h1 i T T' h), pow_succ']; rfl
  have h3 : ∀ (m : Fin d →₀ ℕ) (l : List (Fin d)) (T : Dist d) (T' : Test d →ₗ[ℂ] ℂ), (∀ φ, T φ = T' (J φ)) →
      ∀ φ, (l.map fun i => partialD i ^ m i).prod T φ = (T' ∘ₗ (l.reverse.map fun i => (-dT i) ^ m i).prod) (J φ) := by
    intro m l
    induction l with
    | nil => intro T T' h φ; exact h φ
    | cons i l ih =>
      intro T T' h φ
      rw [List.map_cons, List.prod_cons, Module.End.mul_apply, h2 i (m i) _ _ (ih T T' h), List.reverse_cons, List.map_append,
        List.prod_append]
      simp
  rw [op, op, LinearMap.sum_apply, LinearMap.sum_apply, map_sum]
  have : ∀ (s : Finset (Fin d →₀ ℕ)) (g : (Fin d →₀ ℕ) → Dist d), (∑ m ∈ s, g m) φ = ∑ m ∈ s, g m φ := fun s g => by
    classical
    induction s using Finset.induction_on with
    | empty => rfl
    | insert j s hj ih => rw [Finset.sum_insert hj, Finset.sum_insert hj, ← ih]; rfl
  rw [this]
  refine Finset.sum_congr rfl fun m _ => ?_
  rw [LinearMap.smul_apply, LinearMap.smul_apply, map_smul]
  change P.coeff m • ((l.map fun i => partialD i ^ m i).prod T φ) = _
  rw [h3 m l T T' h]; rfl

/-! ## The choice of the numbers `a j` and of the vector `η` -/

section choice

open Polynomial

/-- The polynomial `λ ↦ Q (2 λ η - X)` with coefficients in the polynomials in `X`. -/
noncomputable def shift (b : Fin d → ℂ) : MvPolynomial (Fin d) ℂ →ₐ[ℂ] (MvPolynomial (Fin d) ℂ)[X] :=
  MvPolynomial.aeval fun i => Polynomial.C (-MvPolynomial.X i) + Polynomial.C (MvPolynomial.C (b i)) * Polynomial.X

lemma shift_monomial (b : Fin d → ℂ) (m : Fin d →₀ ℕ) (s : Finset (Fin d)) :
    (∏ i ∈ s, (Polynomial.C (-MvPolynomial.X i) + Polynomial.C (MvPolynomial.C (b i)) * Polynomial.X :
      (MvPolynomial (Fin d) ℂ)[X]) ^ m i).natDegree ≤ ∑ i ∈ s, m i ∧
    (∏ i ∈ s, (Polynomial.C (-MvPolynomial.X i) + Polynomial.C (MvPolynomial.C (b i)) * Polynomial.X :
      (MvPolynomial (Fin d) ℂ)[X]) ^ m i).coeff (∑ i ∈ s, m i) = MvPolynomial.C (∏ i ∈ s, b i ^ m i) := by
  classical
  have h1 : ∀ i, (Polynomial.C (-MvPolynomial.X i) + Polynomial.C (MvPolynomial.C (b i)) * Polynomial.X :
      (MvPolynomial (Fin d) ℂ)[X]).natDegree ≤ 1 := fun i => by
    rw [add_comm]; exact natDegree_linear_le
  have h2 : ∀ i, ((Polynomial.C (-MvPolynomial.X i) + Polynomial.C (MvPolynomial.C (b i)) * Polynomial.X :
      (MvPolynomial (Fin d) ℂ)[X]) ^ m i).natDegree ≤ m i := fun i =>
    natDegree_pow_le_of_le (m i) (h1 i) |>.trans (by simp)
  have h3 : ∀ i, ((Polynomial.C (-MvPolynomial.X i) + Polynomial.C (MvPolynomial.C (b i)) * Polynomial.X :
      (MvPolynomial (Fin d) ℂ)[X]) ^ m i).coeff (m i) = MvPolynomial.C (b i ^ m i) := fun i => by
    have := coeff_pow_of_natDegree_le (m := m i) (h1 i)
    rw [mul_one] at this
    rw [this]; simp
  induction s using Finset.induction_on with
  | empty => simp
  | insert i s hi ih =>
    rw [Finset.prod_insert hi, Finset.sum_insert hi, Finset.prod_insert hi]
    refine ⟨natDegree_mul_le_of_le (h2 i) ih.1, ?_⟩
    rw [coeff_mul_add_eq_of_natDegree_le (h2 i) ih.1, h3, ih.2, map_mul]

lemma shift_coeff (b : Fin d → ℂ) (Q : MvPolynomial (Fin d) ℂ) :
    (shift b Q).natDegree ≤ Q.totalDegree ∧
    (shift b Q).coeff Q.totalDegree = MvPolynomial.C (MvPolynomial.eval b (MvPolynomial.homogeneousComponent Q.totalDegree Q)) := by
  have e : shift b Q = ∑ m ∈ Q.support, Polynomial.C (MvPolynomial.C (Q.coeff m)) *
      ∏ i, (Polynomial.C (-MvPolynomial.X i) + Polynomial.C (MvPolynomial.C (b i)) * Polynomial.X :
        (MvPolynomial (Fin d) ℂ)[X]) ^ m i := by
    rw [shift, MvPolynomial.aeval_eq_eval₂Hom, MvPolynomial.coe_eval₂Hom, MvPolynomial.eval₂_eq']; rfl
  have hdeg : ∀ m ∈ Q.support, ∑ i, m i ≤ Q.totalDegree := fun m hm => by
    have := MvPolynomial.le_totalDegree hm
    rwa [Finsupp.sum_fintype _ _ fun _ => rfl] at this
  constructor
  · rw [e]
    refine natDegree_sum_le_of_forall_le _ _ fun m hm => ?_
    exact (natDegree_C_mul_le _ _).trans ((shift_monomial b m Finset.univ).1.trans (hdeg m hm))
  · rw [e, finsetSum_coeff, MvPolynomial.homogeneousComponent_apply, map_sum, map_sum, Finset.sum_filter]
    refine Finset.sum_congr rfl fun m hm => ?_
    rw [coeff_C_mul]
    have hd : m.degree = ∑ i, m i := Finsupp.degree_eq_sum m
    split_ifs with h
    · rw [← h, hd, (shift_monomial b m Finset.univ).2, MvPolynomial.eval_monomial, Finsupp.prod_fintype _ _ fun _ => pow_zero _,
        map_mul]
    · rw [coeff_eq_zero_of_natDegree_lt, mul_zero]
      refine (shift_monomial b m Finset.univ).1.trans_lt (lt_of_le_of_ne (hdeg m hm) fun h' => h (hd.trans h'))

/-- The polynomial `Q (2 a - X)`. -/
noncomputable def reflect (b : Fin d → ℂ) : MvPolynomial (Fin d) ℂ →ₐ[ℂ] MvPolynomial (Fin d) ℂ :=
  MvPolynomial.aeval fun i => MvPolynomial.C (b i) - MvPolynomial.X i

lemma eval_shift (b : Fin d → ℂ) (c : ℂ) (Q : MvPolynomial (Fin d) ℂ) :
    (shift b Q).eval (MvPolynomial.C c) = reflect (fun i => c * b i) Q := by
  let A : MvPolynomial (Fin d) ℂ →ₐ[ℂ] MvPolynomial (Fin d) ℂ :=
    ((Polynomial.aeval (MvPolynomial.C c : MvPolynomial (Fin d) ℂ)).restrictScalars ℂ).comp (shift b)
  have h : A = reflect fun i => c * b i := by
    refine MvPolynomial.algHom_ext fun i => ?_
    have h1 : shift b (MvPolynomial.X i) =
      Polynomial.C (-MvPolynomial.X i) + Polynomial.C (MvPolynomial.C (b i)) * Polynomial.X := MvPolynomial.aeval_X _ i
    have h2 : reflect (fun i => c * b i) (MvPolynomial.X i) = MvPolynomial.C (c * b i) - MvPolynomial.X i :=
      MvPolynomial.aeval_X _ i
    change Polynomial.aeval (MvPolynomial.C c : MvPolynomial (Fin d) ℂ) (shift b (MvPolynomial.X i)) = _
    rw [h1, h2, Polynomial.coe_aeval_eq_eval, eval_add, eval_C, eval_mul, eval_C, eval_X, map_mul]
    ring
  have h3 := congrArg (fun B : MvPolynomial (Fin d) ℂ →ₐ[ℂ] MvPolynomial (Fin d) ℂ => B Q) h
  refine Eq.trans ?_ h3
  change _ = Polynomial.aeval (MvPolynomial.C c : MvPolynomial (Fin d) ℂ) (shift b Q)
  rw [Polynomial.coe_aeval_eq_eval]

lemma eval_reflect (b z : Fin d → ℂ) (Q : MvPolynomial (Fin d) ℂ) :
    MvPolynomial.eval z (reflect b Q) = MvPolynomial.eval (fun i => b i - z i) Q := by
  induction Q using MvPolynomial.induction_on with
  | C r => simp [reflect, MvPolynomial.algebraMap_eq]
  | add p q hp hq => rw [map_add, map_add, map_add, hp, hq]
  | mul_X p i hp =>
    rw [map_mul, map_mul, map_mul, hp, reflect, MvPolynomial.aeval_X, map_sub, MvPolynomial.eval_C, MvPolynomial.eval_X,
      MvPolynomial.eval_X]

lemma eval_conj (z : Fin d → ℂ) (P : MvPolynomial (Fin d) ℂ) :
    MvPolynomial.eval (fun i => starRingEnd ℂ (z i)) (MvPolynomial.map (starRingEnd ℂ) P) = starRingEnd ℂ (MvPolynomial.eval z P) := by
  induction P using MvPolynomial.induction_on with
  | C r => rw [MvPolynomial.map_C, MvPolynomial.eval_C, MvPolynomial.eval_C]
  | add p q hp hq => rw [map_add, map_add, map_add, map_add, hp, hq]
  | mul_X p i hp => rw [map_mul, map_mul, map_mul, map_mul, hp, MvPolynomial.map_X, MvPolynomial.eval_X, MvPolynomial.eval_X]

lemma exists_weights (m : ℕ) : ∃ a : Fin (m + 1) → ℂ, ∀ k ≤ m, ∑ j, a j * ((j : ℕ) : ℂ) ^ k = if k = m then 1 else 0 := by
  classical
  let v : Fin (m + 1) → ℂ := fun j => ((j : ℕ) : ℂ)
  have hv : Function.Injective v := fun i j h => Fin.ext (Nat.cast_injective (R := ℂ) h)
  have hdet : IsUnit (Matrix.vandermonde v).det := isUnit_iff_ne_zero.2 (Matrix.det_vandermonde_ne_zero_iff.2 hv)
  refine ⟨Matrix.vecMul (Pi.single (Fin.last m) 1) (Matrix.vandermonde v)⁻¹, fun k hk => ?_⟩
  have h1 := congrFun (Matrix.vecMul_vecMul (Pi.single (Fin.last m) (1 : ℂ)) (Matrix.vandermonde v)⁻¹ (Matrix.vandermonde v))
    ⟨k, Nat.lt_succ_of_le hk⟩
  rw [Matrix.nonsing_inv_mul _ hdet, Matrix.vecMul_one] at h1
  refine Eq.trans ?_ (h1.trans ?_)
  · rw [Matrix.vecMul, dotProduct]; rfl
  · rw [Pi.single_apply]
    simp only [Fin.ext_iff, Fin.val_last]

/-- The combination of the reflected polynomials is a nonzero constant. -/
lemma combination {Q : MvPolynomial (Fin d) ℂ} (hQ : Q ≠ 0) :
    ∃ (η : Fin d → ℝ) (n : ℕ) (a : Fin n → ℂ) (c : ℂ), c ≠ 0 ∧
      ∑ j : Fin n, a j • reflect (fun i => 2 * ((((j : ℕ) : ℝ) * η i : ℝ) : ℂ)) Q = MvPolynomial.C c := by
  obtain ⟨η, hη⟩ : ∃ η : Fin d → ℝ, MvPolynomial.eval (fun i => 2 * (η i : ℂ))
      (MvPolynomial.homogeneousComponent Q.totalDegree Q) ≠ 0 := by
    by_contra! hcon
    have h1 : MvPolynomial.homogeneousComponent Q.totalDegree Q = 0 := by
      refine MvPolynomial.funext_set (fun _ => Set.range fun r : ℝ => (r : ℂ))
        (fun _ => Set.infinite_range_of_injective Complex.ofReal_injective) fun x hx => ?_
      choose r hr using fun i => hx i (Set.mem_univ i)
      have := hcon fun i => r i / 2
      rw [map_zero, ← this]
      congr 2
      funext i
      rw [← hr i]; push_cast; ring
    have hne : Q.support.Nonempty := MvPolynomial.support_nonempty.2 hQ
    obtain ⟨m, hm, hmd⟩ := Finset.exists_mem_eq_sup Q.support hne fun s => s.sum fun _ e => e
    have h2 := congrArg (fun q : MvPolynomial (Fin d) ℂ => q.coeff m) h1
    change (MvPolynomial.homogeneousComponent Q.totalDegree Q).coeff m = (0 : MvPolynomial (Fin d) ℂ).coeff m at h2
    rw [MvPolynomial.coeff_homogeneousComponent, MvPolynomial.coeff_zero, if_pos] at h2
    · exact MvPolynomial.mem_support_iff.1 hm h2
    · rw [Finsupp.degree_eq_sum, MvPolynomial.totalDegree, hmd, Finsupp.sum_fintype _ _ fun _ => rfl]
  obtain ⟨a, ha⟩ := exists_weights Q.totalDegree
  refine ⟨η, _, a, _, hη, ?_⟩
  obtain ⟨h1, h2⟩ := shift_coeff (fun i => 2 * (η i : ℂ)) Q
  rw [← h2]
  have h3 : ∀ j : Fin (Q.totalDegree + 1), reflect (fun i => 2 * ((((j : ℕ) : ℝ) * η i : ℝ) : ℂ)) Q =
      ∑ k ∈ Finset.range (Q.totalDegree + 1), (shift (fun i => 2 * (η i : ℂ)) Q).coeff k * MvPolynomial.C (((j : ℕ) : ℂ) ^ k) := by
    intro j
    have h4 := eval_shift (fun i => 2 * (η i : ℂ)) ((j : ℕ) : ℂ) Q
    rw [eval_eq_sum_range' (Nat.lt_succ_of_le h1)] at h4
    simp only [map_pow]
    rw [h4]
    congr 2
    funext i; push_cast; ring
  simp only [h3, Finset.smul_sum]
  rw [Finset.sum_comm]
  have h5 : ∀ k ∈ Finset.range (Q.totalDegree + 1), ∑ j, a j • ((shift (fun i => 2 * (η i : ℂ)) Q).coeff k *
      MvPolynomial.C (((j : Fin (Q.totalDegree + 1)) : ℕ) ^ k : ℂ)) =
      if k = Q.totalDegree then (shift (fun i => 2 * (η i : ℂ)) Q).coeff k else 0 := by
    intro k hk
    have h6 := ha k (Nat.lt_succ_iff.1 (Finset.mem_range.1 hk))
    have h7 : ∑ j, a j • ((shift (fun i => 2 * (η i : ℂ)) Q).coeff k *
      MvPolynomial.C (((j : Fin (Q.totalDegree + 1)) : ℕ) ^ k : ℂ)) = (shift (fun i => 2 * (η i : ℂ)) Q).coeff k *
        MvPolynomial.C (∑ j, a j * ((j : ℕ) : ℂ) ^ k) := by
      rw [map_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [MvPolynomial.smul_eq_C_mul, map_mul]; ring
    rw [h7, h6]
    split_ifs <;> simp
  rw [Finset.sum_congr rfl h5, Finset.sum_ite_eq' , if_pos (Finset.self_mem_range_succ _)]

end choice

/-! ## The Fourier-Laplace transform -/

/-- The weight `x ↦ e^{⟨a, x⟩}`. -/
noncomputable def weight (a : V d) (x : V d) : ℂ := Complex.exp ((⟪a, x⟫ : ℝ) : ℂ)

lemma contDiff_weight (a : V d) {n : ℕ∞ω} : ContDiff ℝ n (weight a) :=
  (Complex.ofRealCLM.contDiff.comp (innerSL ℝ a).contDiff).cexp

/-- The Schwartz function `x ↦ e^{⟨a, x⟩} φ x`. -/
noncomputable def G (a : V d) : Test d →L[ℂ] 𝓢(V d, ℂ) := toSchwartz ∘L TestFunction.smulLeftCLM ⊤ ℂ ⊤ (weight a)

lemma G_apply (a : V d) (φ : Test d) (x : V d) : G a φ x = weight a x * φ x := by
  change TestFunction.smulLeftCLM ⊤ ℂ ⊤ (weight a) φ x = _
  rw [TestFunction.smulLeftCLM_apply_apply (contDiff_weight a), smul_eq_mul]

/-- The transform `φ ↦ ∫ φ x e^{⟨a, x⟩ - 2 π i ⟨x, ξ⟩} dx`. -/
noncomputable def L (a ξ : V d) : Test d →ₗ[ℂ] ℂ where
  toFun φ := 𝓕 (G a φ) ξ
  map_add' φ ψ := by rw [map_add, FourierTransform.fourier_add]; rfl
  map_smul' c φ := by rw [map_smul, FourierTransform.fourier_smul]; rfl

/-- The point of `ℂᵈ` at which the transform is taken. -/
noncomputable def ζ (a ξ : V d) (i : Fin d) : ℂ := (a i : ℂ) - 2 * Real.pi * Complex.I * (ξ i : ℂ)

lemma L_dT (a ξ : V d) (i : Fin d) (φ : Test d) : L a ξ ((-dT i) φ) = ζ a ξ i * L a ξ φ := by
  let m : V d := EuclideanSpace.single i (1 : ℝ)
  have h1 : G a (dT i φ) = ∂_{m} (G a φ) - (a i : ℂ) • G a φ := by
    ext x
    have hφ : DifferentiableAt ℝ φ x := (φ.contDiff.differentiable (by simp)).differentiableAt
    have hw : HasFDerivAt (weight a) (weight a x • (Complex.ofRealCLM ∘L innerSL ℝ a)) x :=
      ((Complex.ofRealCLM.hasFDerivAt (x := ⟪a, x⟫)).comp x (innerSL ℝ a).hasFDerivAt).cexp
    have hG : (G a φ : V d → ℂ) = fun x => weight a x * φ x := funext (G_apply a φ)
    change G a (dT i φ) x = (∂_{m} (G a φ)) x - (a i : ℂ) * G a φ x
    rw [SchwartzMap.lineDerivOp_apply_eq_fderiv, hG]
    change _ = fderiv ℝ (weight a * ⇑φ) x m - (a i : ℂ) * (weight a x * φ x)
    rw [(hw.mul hφ.hasFDerivAt).fderiv, G_apply, dT_apply]
    have h2 : ⟪a, m⟫ = a i := by simp [m, EuclideanSpace.inner_single_right]
    change _ = weight a x * fderiv ℝ φ x m + φ x * (weight a x * ((⟪a, m⟫ : ℝ) : ℂ)) - _
    rw [h2]; ring
  have h2 : 𝓕 (∂_{m} (G a φ)) ξ = 2 * Real.pi * Complex.I * (ξ i : ℂ) * 𝓕 (G a φ) ξ := by
    rw [SchwartzMap.fourier_lineDerivOp_eq]
    change (2 * Real.pi * Complex.I) • (SchwartzMap.smulLeftCLM ℂ (fun x => ⟪x, m⟫) (𝓕 (G a φ)) ξ) = _
    rw [SchwartzMap.smulLeftCLM_apply_apply (by fun_prop)]
    have h2 : ⟪ξ, m⟫ = ξ i := by simp [m, EuclideanSpace.inner_single_right]
    rw [h2, Complex.real_smul, smul_eq_mul]; ring
  have h3 : L a ξ (dT i φ) = 𝓕 (∂_{m} (G a φ)) ξ - (a i : ℂ) * L a ξ φ := by
    change 𝓕 (G a (dT i φ)) ξ = _
    rw [h1, sub_eq_add_neg, ← neg_smul, FourierTransform.fourier_add, FourierTransform.fourier_smul]
    change _ + -(a i : ℂ) * 𝓕 (G a φ) ξ = _ - _ * 𝓕 (G a φ) ξ
    ring
  rw [LinearMap.neg_apply, map_neg, h3, h2, ζ]
  change _ = _ * 𝓕 (G a φ) ξ
  change -(_ - _ * 𝓕 (G a φ) ξ) = _
  ring

/-- Fourier inversion at the origin. -/
lemma integral_L (a : V d) (φ : Test d) : ∫ ξ, L a ξ φ = φ 0 := by
  have h1 := (G a φ).continuous.fourierInv_fourier_eq (G a φ).integrable (𝓕 (G a φ)).integrable
  have h2 := congrFun h1 0
  rw [Real.fourierInv_eq] at h2
  simp only [inner_zero_right, AddChar.map_zero_eq_one, one_smul] at h2
  rw [G_apply, weight, inner_zero_right, Complex.ofReal_zero, Complex.exp_zero, one_mul] at h2
  exact h2

/-- Integration against a bounded measurable function. -/
noncomputable def integralAgainst (W : V d → ℂ) (hW : Measurable W) (hW1 : ∀ x, ‖W x‖ ≤ 1) : 𝓢(V d, ℂ) →L[ℂ] ℂ :=
  (LinearMap.mkContinuous
    { toFun := fun f : Lp ℂ 1 (volume : Measure (V d)) => ∫ x, W x * f x
      map_add' := fun f g => by
        have hi : ∀ f : Lp ℂ 1 (volume : Measure (V d)), Integrable fun x => W x * f x := fun f =>
          (L1.integrable_coeFn f).bdd_mul hW.aestronglyMeasurable (Filter.Eventually.of_forall hW1)
        rw [← integral_add (hi f) (hi g)]
        refine integral_congr_ae ?_
        filter_upwards [Lp.coeFn_add f g] with x hx
        rw [hx, Pi.add_apply, mul_add]
      map_smul' := fun c f => by
        rw [RingHom.id_apply, smul_eq_mul, ← integral_const_mul]
        refine integral_congr_ae ?_
        filter_upwards [Lp.coeFn_smul c f] with x hx
        rw [hx, Pi.smul_apply, smul_eq_mul]; ring } 1 fun f => by
      rw [one_mul, L1.norm_eq_integral_norm]
      refine norm_integral_le_of_norm_le (L1.integrable_coeFn f).norm (Filter.Eventually.of_forall fun x => ?_)
      rw [norm_mul]; exact mul_le_of_le_one_left (norm_nonneg _) (hW1 x)) ∘L SchwartzMap.toLpCLM ℂ ℂ 1 volume

lemma integralAgainst_apply {W : V d → ℂ} (hW : Measurable W) (hW1 : ∀ x, ‖W x‖ ≤ 1) (f : 𝓢(V d, ℂ)) :
    integralAgainst W hW hW1 f = ∫ x, W x * f x := by
  refine integral_congr_ae ?_
  filter_upwards [f.coeFn_toLp one_ne_zero volume] with x hx
  change W x * (f.toLp 1 volume) x = _
  rw [hx]

/-- Q2226750, **Malgrange-Ehrenpreis theorem**: every nonzero linear partial differential operator `P(∂)` on `ℝᵈ` with
constant (complex) coefficients has a fundamental solution: a distribution `E` with `P(∂) E = δ₀`. -/
theorem malgrange_ehrenpreis {P : MvPolynomial (Fin d) ℂ} (hP : P ≠ 0) :
    ∃ E : Dist d, diffOp P E = Distribution.mapCLM Complex.ofRealCLM (Distribution.delta 0) := by
  have hQ : MvPolynomial.map (starRingEnd ℂ) P ≠ 0 := fun h =>
    hP (MvPolynomial.map_injective _ (starRingEnd ℂ).injective (h.trans (map_zero _).symm))
  obtain ⟨η, n, a, c, hc, hcomb⟩ := combination hQ
  set Q := MvPolynomial.map (starRingEnd ℂ) P with hQdef
  let b : Fin n → V d := fun j => WithLp.toLp 2 fun i => ((j : ℕ) : ℝ) * η i
  let p : Fin n → V d → ℂ := fun j ξ => MvPolynomial.eval (ζ (b j) ξ) P
  have hp : ∀ j, Continuous (p j) := fun j => by
    refine (MvPolynomial.continuous_eval P).comp (continuous_pi fun i => ?_)
    unfold ζ; fun_prop
  let W : Fin n → V d → ℂ := fun j ξ => starRingEnd ℂ (p j ξ) / p j ξ
  have hWm : ∀ j, Measurable (W j) := fun j => (Complex.continuous_conj.comp (hp j)).measurable.div (hp j).measurable
  have hW1 : ∀ j ξ, ‖W j ξ‖ ≤ 1 := fun j ξ => by
    change ‖starRingEnd ℂ (p j ξ) / p j ξ‖ ≤ 1
    rw [norm_div, RCLike.norm_conj]; exact div_self_le_one _
  -- the value of the reflected polynomial
  have hrefl : ∀ j ξ, MvPolynomial.eval (ζ (b j) ξ) (reflect (fun i => 2 * ((((j : ℕ) : ℝ) * η i : ℝ) : ℂ)) Q) =
      starRingEnd ℂ (p j ξ) := fun j ξ => by
    have h1 : ∀ i, 2 * ((((j : ℕ) : ℝ) * η i : ℝ) : ℂ) - ζ (b j) ξ i = starRingEnd ℂ (ζ (b j) ξ i) := fun i => by
      have : (b j) i = ((j : ℕ) : ℝ) * η i := rfl
      simp only [ζ, this, map_sub, map_mul, Complex.conj_ofReal, Complex.conj_I, map_ofNat]; ring
    rw [eval_reflect, funext h1, hQdef, eval_conj]
  let T' : Test d →L[ℂ] ℂ := ∑ j, (c⁻¹ * a j) • (integralAgainst (W j) (hWm j) (hW1 j) ∘L
    (FourierTransform.fourierCLM ℂ 𝓢(V d, ℂ)) ∘L G (b j))
  have hT' : ∀ φ, T' φ = ∑ j, (c⁻¹ * a j) * ∫ ξ, W j ξ * L (b j) ξ φ := fun φ => by
    have h1 : T' φ = ∑ j, ((c⁻¹ * a j) • (integralAgainst (W j) (hWm j) (hW1 j) ∘L
      (FourierTransform.fourierCLM ℂ 𝓢(V d, ℂ)) ∘L G (b j))) φ := by simp [T']
    rw [h1]
    refine Finset.sum_congr rfl fun j _ => ?_
    change (c⁻¹ * a j) * integralAgainst (W j) (hWm j) (hW1 j) (𝓕 (G (b j) φ)) = _
    rw [integralAgainst_apply]; rfl
  let E : Dist d := ContinuousLinearMap.toUniformConvergenceCLM _ _ _ ((T'.restrictScalars ℝ) ∘L J)
  refine ⟨E, ?_⟩
  ext φ
  rw [diffOp, transpose (List.finRange d) P (T := E) (T' := T'.toLinearMap) (fun φ => rfl) φ]
  change T' _ = ((φ 0 : ℝ) : ℂ)
  have hperm : (List.finRange d).reverse.Perm (List.finRange d) := List.reverse_perm _
  have h1 : ∀ j ξ, W j ξ * L (b j) ξ (op (List.finRange d).reverse (fun i => -dT i) P (J φ)) =
      L (b j) ξ (op (List.finRange d).reverse (fun i => -dT i) (reflect (fun i => 2 * ((((j : ℕ) : ℝ) * η i : ℝ) : ℂ)) Q) (J φ)) := by
    intro j ξ
    rw [op_eigen hperm (fun i φ => L_dT (b j) ξ i φ), op_eigen hperm (fun i φ => L_dT (b j) ξ i φ), hrefl, ← mul_assoc]
    congr 1
    change starRingEnd ℂ (p j ξ) / p j ξ * p j ξ = _
    by_cases h0 : p j ξ = 0
    · simp [h0]
    · rw [div_mul_cancel₀ _ h0]
  rw [hT']
  simp only [h1, integral_L]
  have h2 : ∑ j, a j • op (List.finRange d).reverse (fun i => -dT i)
      (reflect (fun i => 2 * ((((j : ℕ) : ℝ) * η i : ℝ) : ℂ)) Q) (J φ) = c • J φ := by
    have h3 := congrArg (fun R => op (List.finRange d).reverse (fun i => -dT i) R (J φ)) hcomb
    simp only [op_sum, op_smul, op_C] at h3
    rw [LinearMap.sum_apply] at h3
    exact h3
  have h4 := congrArg (fun ψ : Test d => ψ 0) h2
  have h5 : ∀ (s : Finset (Fin n)) (g : Fin n → Test d), (∑ j ∈ s, g j) 0 = ∑ j ∈ s, g j 0 := fun s g => by
    classical
    induction s using Finset.induction_on with
    | empty => rfl
    | insert j s hj ih => rw [Finset.sum_insert hj, Finset.sum_insert hj, ← ih]; rfl
  simp only [h5] at h4
  have h6 : c • J φ 0 = c * (φ 0 : ℂ) := by rw [J_apply]; rfl
  calc _ = c⁻¹ * ∑ j, a j * (op (List.finRange d).reverse (fun i => -dT i)
        (reflect (fun i => 2 * ((((j : ℕ) : ℝ) * η i : ℝ) : ℂ)) Q) (J φ)) 0 := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun j _ => mul_assoc _ _ _
    _ = c⁻¹ * (c * (φ 0 : ℂ)) := by rw [← h6]; exact congrArg (c⁻¹ * ·) h4
    _ = _ := by rw [inv_mul_cancel_left₀ hc]

end Thousand.MalgrangeEhrenpreis
