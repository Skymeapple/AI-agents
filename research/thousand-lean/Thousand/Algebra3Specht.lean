import Thousand.Algebra2BrauerNesbitt
import Mathlib.Analysis.Matrix.Order
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Algebra.MonoidAlgebra.Basic

/-! # Specht's theorem on unitary equivalence of matrices -/

open Matrix
open scoped ComplexOrder MatrixOrder

namespace Thousand.Algebra3Specht

variable {n : Type*} [Fintype n] [DecidableEq n]

/-- The word `W(A, Aᴴ)`: the product of the factors `A` (for `false`) and `Aᴴ` (for `true`). -/
def word (A : Matrix n n ℂ) (w : List Bool) : Matrix n n ℂ := (w.map fun b => if b then Aᴴ else A).prod

/-- Words as a representation of the free monoid. -/
noncomputable def rep (A : Matrix n n ℂ) : MonoidAlgebra ℂ (FreeMonoid Bool) →ₐ[ℂ] Matrix n n ℂ :=
  MonoidAlgebra.lift ℂ _ _ (FreeMonoid.lift fun b => if b then Aᴴ else A)

theorem rep_word (A : Matrix n n ℂ) (w : FreeMonoid Bool) : rep A (MonoidAlgebra.of ℂ _ w) = word A w.toList := by
  rw [rep, MonoidAlgebra.lift_of, FreeMonoid.lift_apply, word]

/-- The space `ℂ ^ n` with the action of the words in `A` and `Aᴴ`. -/
def Mod (_ : Matrix n n ℂ) : Type _ := n → ℂ

variable (A : Matrix n n ℂ)

instance : AddCommGroup (Mod A) := inferInstanceAs (AddCommGroup (n → ℂ))
instance : Module ℂ (Mod A) := inferInstanceAs (Module ℂ (n → ℂ))
instance : Module.Finite ℂ (Mod A) := inferInstanceAs (Module.Finite ℂ (n → ℂ))
noncomputable instance : Module (MonoidAlgebra ℂ (FreeMonoid Bool)) (Mod A) :=
  Module.compHom (n → ℂ) ((Matrix.toLinAlgEquiv' : Matrix n n ℂ ≃ₐ[ℂ] _).toAlgHom.comp (rep A)).toRingHom

theorem smul_def (a : MonoidAlgebra ℂ (FreeMonoid Bool)) (v : Mod A) : a • v = (rep A a *ᵥ (v : n → ℂ) : n → ℂ) := rfl

instance : IsScalarTower ℂ (MonoidAlgebra ℂ (FreeMonoid Bool)) (Mod A) := ⟨fun c a v => by
  rw [smul_def, smul_def, map_smul]
  exact Matrix.smul_mulVec _ _ _⟩

theorem rep_gen (b : Bool) : rep A (MonoidAlgebra.of ℂ _ (FreeMonoid.of b)) = if b then Aᴴ else A := by
  rw [rep_word, word]; simp

theorem word_cons (b : Bool) (w : List Bool) : word A (b :: w) = (if b then Aᴴ else A) * word A w := List.prod_cons

/-- The image of the words is closed under the adjoint. -/
theorem exists_star (a : MonoidAlgebra ℂ (FreeMonoid Bool)) : ∃ a', rep A a' = (rep A a)ᴴ := by
  induction a using MonoidAlgebra.induction_on with
  | of w =>
    rw [rep_word]
    induction w.toList with
    | nil => exact ⟨1, by rw [map_one]; simp [word]⟩
    | cons b l ih =>
      obtain ⟨a', ha'⟩ := ih
      refine ⟨a' * MonoidAlgebra.of ℂ _ (FreeMonoid.of (!b)), ?_⟩
      rw [map_mul, ha', rep_gen, word_cons, conjTranspose_mul]
      cases b <;> simp
  | add a b ha hb =>
    obtain ⟨a', ha'⟩ := ha
    obtain ⟨b', hb'⟩ := hb
    exact ⟨a' + b', by rw [map_add, map_add, ha', hb', conjTranspose_add]⟩
  | smul c a ha =>
    obtain ⟨a', ha'⟩ := ha
    exact ⟨star c • a', by rw [map_smul, map_smul, ha', conjTranspose_smul]⟩

theorem pair_add {u v w : n → ℂ} (hv : star u ⬝ᵥ v = 0) (hw : star u ⬝ᵥ w = 0) : star u ⬝ᵥ (v + w) = 0 := by
  rw [dotProduct_add, hv, hw, add_zero]

theorem pair_mul {M : Matrix n n ℂ} {u v : n → ℂ} (h : star (Mᴴ *ᵥ u) ⬝ᵥ v = 0) : star u ⬝ᵥ (M *ᵥ v) = 0 := by
  rw [dotProduct_mulVec]
  rwa [star_mulVec, conjTranspose_conjTranspose] at h

instance : IsSemisimpleModule (MonoidAlgebra ℂ (FreeMonoid Bool)) (Mod A) := by
  refine (isSemisimpleModule_iff _ _).2 ⟨fun U => ?_⟩
  let C : Submodule (MonoidAlgebra ℂ (FreeMonoid Bool)) (Mod A) :=
    { carrier := {v | ∀ u ∈ U, star (u : n → ℂ) ⬝ᵥ (v : n → ℂ) = 0}
      add_mem' := fun {v w} hv hw u hu => pair_add (hv u hu) (hw u hu)
      zero_mem' := fun u _ => dotProduct_zero _
      smul_mem' := fun a v hv u hu => by
        obtain ⟨a', ha'⟩ := exists_star A a
        have h1 := hv (a' • u) (U.smul_mem a' hu)
        rw [smul_def, ha'] at h1
        exact pair_mul h1 }
  refine ⟨C, disjoint_iff.2 ?_, codisjoint_iff.2 ?_⟩
  · rw [eq_bot_iff]
    rintro v ⟨hv, hv'⟩
    exact dotProduct_star_self_eq_zero.1 (hv' v hv)
  · rw [eq_top_iff]
    rintro v -
    let K : Submodule ℂ (EuclideanSpace ℂ n) :=
      (show Submodule ℂ (n → ℂ) from U.restrictScalars ℂ).map (WithLp.linearEquiv 2 ℂ (n → ℂ)).symm.toLinearMap
    obtain ⟨y, hy, z, hz, hyz⟩ := K.exists_add_mem_mem_orthogonal (WithLp.toLp 2 (v : n → ℂ))
    obtain ⟨u, hu, rfl⟩ := hy
    have h1 : (v : n → ℂ) = (u : n → ℂ) + WithLp.ofLp z := congrArg WithLp.ofLp hyz
    have h2 : (WithLp.ofLp z : Mod A) ∈ C := by
      intro w hw
      have := (Submodule.mem_orthogonal K z).1 hz (WithLp.toLp 2 (w : n → ℂ)) ⟨w, hw, rfl⟩
      rw [EuclideanSpace.inner_eq_star_dotProduct] at this
      rw [dotProduct_comm]; exact this
    exact Submodule.mem_sup.2 ⟨u, hu, _, h2, h1.symm⟩

theorem trace_eq (A B : Matrix n n ℂ) (h : ∀ w, (word A w).trace = (word B w).trace)
    (a : MonoidAlgebra ℂ (FreeMonoid Bool)) : (rep A a).trace = (rep B a).trace := by
  induction a using MonoidAlgebra.induction_on with
  | of w => rw [rep_word, rep_word, h]
  | add a b ha hb => rw [map_add, map_add, trace_add, trace_add, ha, hb]
  | smul c a ha => rw [map_smul, map_smul, trace_smul, trace_smul, ha]

/-- Q7574438, **Specht's theorem**: two complex `n × n` matrices `A` and `B` are unitarily equivalent if and only if
`tr W(A, Aᴴ) = tr W(B, Bᴴ)` for all words `W` in two letters. -/
theorem specht (A B : Matrix n n ℂ) :
    (∃ U ∈ unitaryGroup n ℂ, B = U * A * Uᴴ) ↔ ∀ w, (word A w).trace = (word B w).trace := by
  constructor
  · rintro ⟨U, hU, rfl⟩ w
    have hU1 : Uᴴ * U = 1 := (mem_unitaryGroup_iff').1 hU
    have hU2 : U * Uᴴ = 1 := (mem_unitaryGroup_iff).1 hU
    have h1 : word (U * A * Uᴴ) w = U * word A w * Uᴴ := by
      induction w with
      | nil => simp [word, hU2]
      | cons b w ih =>
        have h2 : ∀ C : Matrix n n ℂ, word C (b :: w) = (if b then Cᴴ else C) * word C w := fun C => List.prod_cons
        rw [h2, h2, ih]
        have h3 : (if b then (U * A * Uᴴ)ᴴ else U * A * Uᴴ) = U * (if b then Aᴴ else A) * Uᴴ := by
          cases b <;> simp [Matrix.mul_assoc]
        rw [h3]
        calc _ = U * (if b then Aᴴ else A) * (Uᴴ * U) * word A w * Uᴴ := by simp only [Matrix.mul_assoc]
          _ = _ := by rw [hU1, Matrix.mul_one]; simp only [Matrix.mul_assoc]
    rw [h1, Matrix.trace_mul_comm, ← Matrix.mul_assoc, hU1, Matrix.one_mul]
  · intro h
    obtain ⟨e⟩ := Algebra2BrauerNesbitt.brauer_nesbitt (k := ℂ) (A := MonoidAlgebra ℂ (FreeMonoid Bool)) (Mod A) (Mod B)
      (.inl (ringChar.eq_zero)) (fun a => by
        have h1 := trace_eq A B h a
        rw [← Matrix.trace_toLin'_eq, ← Matrix.trace_toLin'_eq] at h1
        exact h1)
    let f : (n → ℂ) ≃ₗ[ℂ] (n → ℂ) := e.restrictScalars ℂ
    let X : Matrix n n ℂ := LinearMap.toMatrix' f.toLinearMap
    let Y : Matrix n n ℂ := LinearMap.toMatrix' f.symm.toLinearMap
    have hYX : Y * X = 1 := by
      rw [← LinearMap.toMatrix'_comp]; simp
    have hXY : X * Y = 1 := mul_eq_one_comm.1 hYX
    have hX (b : Bool) : X * (if b then Aᴴ else A) = (if b then Bᴴ else B) * X := by
      have h0 (v : Mod A) : e ((MonoidAlgebra.of ℂ _ (FreeMonoid.of b)) • v) =
        (rep B (MonoidAlgebra.of ℂ _ (FreeMonoid.of b)) *ᵥ (e v : n → ℂ) : n → ℂ) := e.map_smul _ v
      have h0' (v : n → ℂ) : f (rep A (MonoidAlgebra.of ℂ _ (FreeMonoid.of b)) *ᵥ v) =
        rep B (MonoidAlgebra.of ℂ _ (FreeMonoid.of b)) *ᵥ f v := h0 v
      refine Matrix.toLin'.injective (LinearMap.ext fun v => ?_)
      have h1 := h0' v
      rw [rep_gen, rep_gen] at h1
      rw [Matrix.toLin'_mul, Matrix.toLin'_mul, Matrix.toLin'_toMatrix']
      exact h1
    have h1 : X * A = B * X := hX false
    have h2 : X * Aᴴ = Bᴴ * X := hX true
    have h3 : A * Xᴴ = Xᴴ * B := by
      have := congrArg conjTranspose h2
      simpa using this
    set P := Xᴴ * X with hP
    have hPA : P * A = A * P := by rw [hP, Matrix.mul_assoc, h1, ← Matrix.mul_assoc, ← h3, Matrix.mul_assoc]
    have hP0 : 0 ≤ P := (Matrix.posSemidef_conjTranspose_mul_self X).nonneg
    set R := CFC.sqrt P with hR
    have hRR : R * R = P := CFC.sqrt_mul_sqrt_self P hP0
    have hRH : Rᴴ = R := (CFC.sqrt_nonneg P).posSemidef.isHermitian
    have hRA : R * A = A * R := (Commute.cfcₙ_nnreal (show Commute P A from hPA) NNReal.sqrt).eq
    have hdet : IsUnit R.det := by
      have h4 : IsUnit P.det := by
        rw [hP, Matrix.det_mul, Matrix.det_conjTranspose]
        have : IsUnit X.det := Matrix.isUnit_det_of_right_inverse hXY
        exact this.star.mul this
      rw [← hRR, Matrix.det_mul] at h4
      exact isUnit_of_mul_isUnit_left h4
    have hr1 := Matrix.nonsing_inv_mul R hdet
    have hr2 := Matrix.mul_nonsing_inv R hdet
    have hRi : (R⁻¹)ᴴ = R⁻¹ := by rw [Matrix.conjTranspose_nonsing_inv, hRH]
    have hU : (X * R⁻¹)ᴴ * (X * R⁻¹) = 1 := by
      rw [conjTranspose_mul, hRi]
      calc R⁻¹ * Xᴴ * (X * R⁻¹) = R⁻¹ * P * R⁻¹ := by rw [hP]; simp only [Matrix.mul_assoc]
        _ = (R⁻¹ * R) * (R * R⁻¹) := by rw [← hRR]; simp only [Matrix.mul_assoc]
        _ = 1 := by rw [hr1, hr2, Matrix.one_mul]
    have hU' : (X * R⁻¹) * (X * R⁻¹)ᴴ = 1 := mul_eq_one_comm.1 hU
    refine ⟨X * R⁻¹, mem_unitaryGroup_iff'.2 hU, ?_⟩
    have h5 : R⁻¹ * A = A * R⁻¹ := by
      calc R⁻¹ * A = R⁻¹ * A * (R * R⁻¹) := by rw [hr2, Matrix.mul_one]
        _ = R⁻¹ * (A * R) * R⁻¹ := by simp only [Matrix.mul_assoc]
        _ = (R⁻¹ * R) * A * R⁻¹ := by rw [← hRA]; simp only [Matrix.mul_assoc]
        _ = A * R⁻¹ := by rw [hr1, Matrix.one_mul]
    have h6 : X * R⁻¹ * A = B * (X * R⁻¹) := by
      rw [Matrix.mul_assoc, h5, ← Matrix.mul_assoc, h1, Matrix.mul_assoc]
    rw [h6, Matrix.mul_assoc, hU', Matrix.mul_one]

end Thousand.Algebra3Specht
