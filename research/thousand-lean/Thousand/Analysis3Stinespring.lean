import Thousand.Analysis3Dilation
import Mathlib.Analysis.CStarAlgebra.CompletelyPositiveMap
import Mathlib.Analysis.InnerProductSpace.StarOrder

/-! # The Stinespring factorization theorem -/

open Filter Topology Thousand.Dilation
open scoped ComplexConjugate InnerProductSpace CStarAlgebra

namespace Thousand.Stinespring

universe u v

variable {A : Type u} [CStarAlgebra A] [PartialOrder A] [StarOrderedRing A] {H : Type v} [NormedAddCommGroup H]
  [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A nonnegative matrix of operators defines a nonnegative form. -/
lemma form_nonneg {n : ℕ} {M : CStarMatrix (Fin n) (Fin n) (H →L[ℂ] H)} (hM : 0 ≤ M) (h : Fin n → H) :
    0 ≤ RCLike.re (∑ i, ∑ j, ⟪h i, M i j (h j)⟫_ℂ) := by
  rw [StarOrderedRing.nonneg_iff] at hM
  induction hM using AddSubmonoid.closure_induction with
  | mem M hM =>
    obtain ⟨Y, rfl⟩ := hM
    have h3 : ∑ i, ∑ j, ⟪h i, (star Y * Y) i j (h j)⟫_ℂ = ∑ k, ⟪∑ i, Y k i (h i), ∑ j, Y k j (h j)⟫_ℂ := by
      have e : ∀ i j, ⟪h i, (star Y * Y) i j (h j)⟫_ℂ = ∑ k, ⟪Y k i (h i), Y k j (h j)⟫_ℂ := fun i j => by
        rw [CStarMatrix.mul_apply, show (∑ k, star Y i k * Y k j) (h j) = ∑ k, (star Y i k * Y k j) (h j) from
          map_sum (ContinuousLinearMap.apply ℂ H (h j)) _ _, inner_sum]
        refine Finset.sum_congr rfl fun k _ => ?_
        rw [CStarMatrix.star_apply, ContinuousLinearMap.star_eq_adjoint]
        exact ContinuousLinearMap.adjoint_inner_right _ _ _
      simp only [e, sum_inner]
      simp only [inner_sum]
      calc _ = ∑ i, ∑ k, ∑ j, ⟪Y k i (h i), Y k j (h j)⟫_ℂ := Finset.sum_congr rfl fun i _ => Finset.sum_comm
        _ = _ := Finset.sum_comm
    change 0 ≤ RCLike.re (∑ i, ∑ j, ⟪h i, (star Y * Y) i j (h j)⟫_ℂ)
    rw [h3, map_sum]
    exact Finset.sum_nonneg fun k _ => inner_self_nonneg
  | zero =>
    refine le_of_eq ?_
    have : ∀ i j, ⟪h i, (0 : CStarMatrix (Fin n) (Fin n) (H →L[ℂ] H)) i j (h j)⟫_ℂ = 0 := fun i j => inner_zero_right _
    simp only [this, Finset.sum_const_zero, map_zero]
  | add M N _ _ h1 h2 =>
    have : ∀ i j, ⟪h i, (M + N) i j (h j)⟫_ℂ = ⟪h i, M i j (h j)⟫_ℂ + ⟪h i, N i j (h j)⟫_ℂ := fun i j =>
      inner_add_right _ _ _
    simp only [this, Finset.sum_add_distrib, map_add] at h1 h2 ⊢
    exact add_nonneg h1 h2

/-- The Stinespring kernel of a completely positive map is positive semidefinite. -/
lemma nonneg (Φ : A →CP (H →L[ℂ] H)) {n : ℕ} (a : Fin n → A) (h : Fin n → H) :
    0 ≤ RCLike.re (∑ i, ∑ j, ⟪h i, Φ (star (a i) * a j) (h j)⟫_ℂ) := by
  let X : CStarMatrix (Fin n) (Fin n) A := CStarMatrix.ofMatrix (Matrix.of fun i j => if i.1 = 0 then a j else 0)
  let M : CStarMatrix (Fin n) (Fin n) A := CStarMatrix.ofMatrix (Matrix.of fun i j => star (a i) * a j)
  have hX : M = star X * X := by
    ext i j
    have hn : 0 < n := i.pos
    rw [CStarMatrix.mul_apply, Finset.sum_eq_single (⟨0, hn⟩ : Fin n)]
    · rw [CStarMatrix.star_apply]; simp [X, M]
    · intro k _ hk
      have : k.1 ≠ 0 := fun h0 => hk (Fin.ext h0)
      simp [X, this]
    · simp
  have hM : 0 ≤ M := hX ▸ star_mul_self_nonneg X
  exact form_nonneg (CompletelyPositiveMap.map_cstarMatrix_nonneg Φ M hM) h

lemma kernel (Φ : A →CP (H →L[ℂ] H)) :
    Mercer.IsPosSemidefKernel fun p q : A × H => ⟪p.2, Φ (star p.1 * q.1) q.2⟫_ℂ := by
  have hstar : ∀ a : A, Φ (star a) = star (Φ a) := fun a => map_star Φ a
  refine ⟨fun p q => ?_, fun n x c => ?_⟩
  · rw [inner_conj_symm, ← ContinuousLinearMap.adjoint_inner_right, ← ContinuousLinearMap.star_eq_adjoint, ← hstar,
      star_mul, star_star]
  · refine (nonneg Φ (fun i => (x i).1) fun i => c i • (x i).2).trans_eq (congrArg _ ?_)
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [map_smul, inner_smul_left, inner_smul_right, mul_assoc]

/-- `(π, V)` is a Stinespring representation of `Φ` on the Hilbert space `K`: `Φ a = V* π(a) V`. -/
def IsStinespring {K : Type*} [NormedAddCommGroup K] [InnerProductSpace ℂ K] [CompleteSpace K]
    (Φ : A →CP (H →L[ℂ] H)) (π : A →⋆ₐ[ℂ] (K →L[ℂ] K)) (V : H →L[ℂ] K) : Prop :=
  ∀ a, Φ a = ContinuousLinearMap.adjoint V ∘L π a ∘L V

/-- The representation is minimal: the vectors `π(a) V h` span a dense subspace of `K`. -/
def IsMinimal {K : Type*} [NormedAddCommGroup K] [InnerProductSpace ℂ K] (π : A → (K →L[ℂ] K)) (V : H →L[ℂ] K) : Prop :=
  Total ℂ fun p : A × H => π p.1 (V p.2)

lemma gram {K : Type*} [NormedAddCommGroup K] [InnerProductSpace ℂ K] [CompleteSpace K] {Φ : A →CP (H →L[ℂ] H)}
    {π : A →⋆ₐ[ℂ] (K →L[ℂ] K)} {V : H →L[ℂ] K} (h : IsStinespring Φ π V) (a b : A) (x y : H) :
    ⟪π a (V x), π b (V y)⟫_ℂ = ⟪x, Φ (star a * b) y⟫_ℂ := by
  rw [h]
  change _ = ⟪x, ContinuousLinearMap.adjoint V (π (star a * b) (V y))⟫_ℂ
  rw [ContinuousLinearMap.adjoint_inner_right, map_mul, map_star]
  change _ = ⟪V x, star (π a) (π b (V y))⟫_ℂ
  rw [ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_right]

lemma exists_rep (Φ : A →CP (H →L[ℂ] H)) :
    ∃ (K : Type (max u v)) (_ : NormedAddCommGroup K) (_ : InnerProductSpace ℂ K) (_ : CompleteSpace K)
      (π : A →⋆ₐ[ℂ] (K →L[ℂ] K)) (V : H →L[ℂ] K), IsStinespring Φ π V ∧ IsMinimal π V := by
  obtain ⟨K, _, _, _, φ, hφ, hφ0⟩ := Mercer.exists_feature (kernel Φ)
  have hφ : ∀ a b x y, ⟪φ (a, x), φ (b, y)⟫_ℂ = ⟪x, Φ (star a * b) y⟫_ℂ := fun a b x y => hφ (a, x) (b, y)
  have htot : Total ℂ φ := total_of_orthogonal hφ0
  -- left multiplication is bounded
  have hbound : ∀ (c : A) (ξ : A × H →₀ ℂ), ‖Finsupp.linearCombination ℂ (fun p : A × H => φ (c * p.1, p.2)) ξ‖ ≤
      ‖c‖ * ‖Finsupp.linearCombination ℂ φ ξ‖ := by
    intro c ξ
    obtain ⟨d, hd⟩ := CStarAlgebra.nonneg_iff_eq_star_mul_self.1 (sub_nonneg.2 (CStarAlgebra.star_mul_le_algebraMap_norm_sq c))
    have key : (‖Finsupp.linearCombination ℂ (fun p : A × H => φ (d * p.1, p.2)) ξ‖ : ℂ) ^ 2 =
        (‖c‖ : ℂ) ^ 2 * (‖Finsupp.linearCombination ℂ φ ξ‖ : ℂ) ^ 2 -
          (‖Finsupp.linearCombination ℂ (fun p : A × H => φ (c * p.1, p.2)) ξ‖ : ℂ) ^ 2 := by
      have h1 := norm_sq_linearCombination (𝕜 := ℂ) (fun p : A × H => φ (d * p.1, p.2)) ξ
      have h2 := norm_sq_linearCombination (𝕜 := ℂ) φ ξ
      have h3 := norm_sq_linearCombination (𝕜 := ℂ) (fun p : A × H => φ (c * p.1, p.2)) ξ
      refine h1.trans ?_
      rw [show (‖Finsupp.linearCombination ℂ φ ξ‖ : ℂ) ^ 2 = _ from h2,
        show (‖Finsupp.linearCombination ℂ (fun p : A × H => φ (c * p.1, p.2)) ξ‖ : ℂ) ^ 2 = _ from h3,
        Finset.mul_sum, ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun p _ => ?_
      rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun q _ => ?_
      have e : star (d * p.1) * (d * q.1) = ((‖c‖ : ℂ) ^ 2) • (star p.1 * q.1) - star (c * p.1) * (c * q.1) := by
        calc star (d * p.1) * (d * q.1) = star p.1 * (star d * d) * q.1 := by rw [star_mul]; noncomm_ring
          _ = _ := by
            rw [← hd, star_mul, mul_sub, sub_mul, Algebra.algebraMap_eq_smul_one, mul_smul_comm, smul_mul_assoc, mul_one]
            congr 1
            · rw [← Complex.ofReal_pow, Complex.coe_smul]
            · noncomm_ring
      rw [hφ, hφ, hφ, e, map_sub, map_smul]
      change _ * ⟪p.2, ((‖c‖ : ℂ) ^ 2) • Φ (star p.1 * q.1) q.2 - Φ (star (c * p.1) * (c * q.1)) q.2⟫_ℂ = _
      rw [inner_sub_right, inner_smul_right]; ring
    have h4 : ‖Finsupp.linearCombination ℂ (fun p : A × H => φ (d * p.1, p.2)) ξ‖ ^ 2 =
        ‖c‖ ^ 2 * ‖Finsupp.linearCombination ℂ φ ξ‖ ^ 2 -
          ‖Finsupp.linearCombination ℂ (fun p : A × H => φ (c * p.1, p.2)) ξ‖ ^ 2 := by exact_mod_cast key
    refine le_of_sq_le_sq ?_ (by positivity)
    rw [mul_pow]; linarith [sq_nonneg ‖Finsupp.linearCombination ℂ (fun p : A × H => φ (d * p.1, p.2)) ξ‖]
  choose π₀ hπ₀ using fun c : A => htot.exists_operator (hbound c)
  have hπ : ∀ c a x, π₀ c (φ (a, x)) = φ (c * a, x) := fun c a x => hπ₀ c (a, x)
  let π : A →⋆ₐ[ℂ] (K →L[ℂ] K) :=
    { toFun := π₀
      map_one' := htot.ext fun p => by rw [hπ₀, one_mul]; rfl
      map_mul' := fun a b => htot.ext fun p => by
        change _ = π₀ a (π₀ b (φ (p.1, p.2)))
        rw [hπ₀, hπ, hπ, mul_assoc]
      map_zero' := htot.ext fun p => htot.ext_inner fun q => by
        change _ = ⟪φ (q.1, q.2), (0 : K)⟫_ℂ
        rw [hπ₀, hφ]; simp
      map_add' := fun a b => htot.ext fun p => htot.ext_inner fun q => by
        change _ = ⟪φ (q.1, q.2), π₀ a (φ (p.1, p.2)) + π₀ b (φ (p.1, p.2))⟫_ℂ
        rw [hπ₀, hπ, hπ, inner_add_right, hφ, hφ, hφ, add_mul, mul_add, map_add]
        exact inner_add_right _ _ _
      commutes' := fun c => htot.ext fun p => htot.ext_inner fun q => by
        rw [Algebra.algebraMap_eq_smul_one, Algebra.algebraMap_eq_smul_one]
        change _ = ⟪φ (q.1, q.2), c • φ (p.1, p.2)⟫_ℂ
        rw [hπ₀, inner_smul_right, hφ, hφ, smul_mul_assoc, one_mul, mul_smul_comm, map_smul]
        exact inner_smul_right _ _ _
      map_star' := fun a => htot.ext fun p => htot.ext_inner fun q => by
        rw [ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_right]
        change ⟪φ (q.1, q.2), π₀ (star a) (φ (p.1, p.2))⟫_ℂ = ⟪π₀ a (φ (q.1, q.2)), φ (p.1, p.2)⟫_ℂ
        rw [hπ, hπ, hφ, hφ, star_mul, mul_assoc] }
  let V₀ : H →ₗ[ℂ] K :=
    { toFun := fun h => φ (1, h)
      map_add' := fun x y => htot.ext_inner fun p => by
        rw [inner_add_right]; change ⟪φ (p.1, p.2), _⟫_ℂ = ⟪φ (p.1, p.2), _⟫_ℂ + ⟪φ (p.1, p.2), _⟫_ℂ
        rw [hφ, hφ, hφ, map_add, inner_add_right]
      map_smul' := fun c x => htot.ext_inner fun p => by
        rw [RingHom.id_apply, inner_smul_right]; change ⟪φ (p.1, p.2), _⟫_ℂ = c * ⟪φ (p.1, p.2), _⟫_ℂ
        rw [hφ, hφ, map_smul, inner_smul_right] }
  let V : H →L[ℂ] K := V₀.mkContinuous √‖Φ 1‖ fun h => by
    change ‖φ (1, h)‖ ≤ _
    refine le_of_sq_le_sq ?_ (by positivity)
    have h1 : ‖φ (1, h)‖ ^ 2 = RCLike.re ⟪φ (1, h), φ (1, h)⟫_ℂ := (inner_self_eq_norm_sq _).symm
    rw [h1, hφ, star_one, one_mul, mul_pow, Real.sq_sqrt (norm_nonneg _)]
    calc _ ≤ ‖h‖ * ‖Φ 1 h‖ := re_inner_le_norm _ _
      _ ≤ ‖h‖ * (‖Φ 1‖ * ‖h‖) := mul_le_mul_of_nonneg_left ((Φ 1).le_opNorm h) (norm_nonneg _)
      _ = _ := by ring
  have hV : ∀ h, V h = φ (1, h) := fun h => rfl
  have hπV : ∀ a h, π a (V h) = φ (a, h) := fun a h => by
    rw [hV]; change π₀ a (φ (1, h)) = _; rw [hπ, mul_one]
  refine ⟨K, inferInstance, inferInstance, inferInstance, π, V, fun a => ?_, ?_⟩
  · ext1 h
    refine ext_inner_left ℂ fun x => ?_
    change _ = ⟪x, ContinuousLinearMap.adjoint V (π a (V h))⟫_ℂ
    rw [ContinuousLinearMap.adjoint_inner_right, hπV, hV, hφ, star_one, one_mul]
  · change Total ℂ fun p : A × H => π p.1 (V p.2)
    simp only [hπV]; exact htot

/-- Q7617407, **Stinespring factorization theorem**: let `A` be a unital C*-algebra, `H` a Hilbert space and
`Φ : A → B(H)` a completely positive map. Then there are a Hilbert space `K`, a unital *-homomorphism `π : A → B(K)` and a
bounded operator `V : H → K` with `‖Φ 1‖ = ‖V‖²` and `Φ a = V* π(a) V` for all `a`. The representation can be taken minimal
(the `π(a) V h` span a dense subspace of `K`), and two minimal representations are unitarily equivalent. -/
theorem stinespring (Φ : A →CP (H →L[ℂ] H)) :
    (∃ (K : Type (max u v)) (_ : NormedAddCommGroup K) (_ : InnerProductSpace ℂ K) (_ : CompleteSpace K)
      (π : A →⋆ₐ[ℂ] (K →L[ℂ] K)) (V : H →L[ℂ] K), ‖Φ 1‖ = ‖V‖ ^ 2 ∧
        (∀ a, Φ a = ContinuousLinearMap.adjoint V ∘L π a ∘L V) ∧ IsMinimal π V) ∧
    ∀ (K K' : Type*) [NormedAddCommGroup K] [InnerProductSpace ℂ K] [CompleteSpace K] [NormedAddCommGroup K']
      [InnerProductSpace ℂ K'] [CompleteSpace K'] (π : A →⋆ₐ[ℂ] (K →L[ℂ] K)) (V : H →L[ℂ] K)
      (π' : A →⋆ₐ[ℂ] (K' →L[ℂ] K')) (V' : H →L[ℂ] K'),
      IsStinespring Φ π V → IsMinimal π V → IsStinespring Φ π' V' → IsMinimal π' V' →
        ∃ W : K ≃ₗᵢ[ℂ] K', (∀ h, W (V h) = V' h) ∧ ∀ a z, W (π a z) = π' a (W z) := by
  constructor
  · obtain ⟨K, i1, i2, i3, π, V, h, hm⟩ := exists_rep Φ
    refine ⟨K, i1, i2, i3, π, V, ?_, h, hm⟩
    rw [h 1, map_one, sq, ← ContinuousLinearMap.norm_adjoint_comp_self V]; rfl
  · intro K K' _ _ _ _ _ _ π V π' V' h hm h' hm'
    obtain ⟨W, hW⟩ := exists_unitary hm hm' fun p q => by rw [gram h, gram h']
    have hW : ∀ a x, W (π a (V x)) = π' a (V' x) := fun a x => hW (a, x)
    refine ⟨W, fun x => by simpa using hW 1 x, fun a z => ?_⟩
    have := hm.ext (S := (W : K →L[ℂ] K') ∘L π a) (T := π' a ∘L (W : K →L[ℂ] K')) fun p => by
      change W (π a (π p.1 (V p.2))) = π' a (W (π p.1 (V p.2)))
      have h1 : π a (π p.1 (V p.2)) = π (a * p.1) (V p.2) := by rw [map_mul]; rfl
      have h2 : π' a (π' p.1 (V' p.2)) = π' (a * p.1) (V' p.2) := by rw [map_mul]; rfl
      rw [h1, hW, hW, h2]
    exact congrArg (fun R : K →L[ℂ] K' => R z) this

end Thousand.Stinespring
