import Mathlib.RingTheory.SimpleModule.Basic
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.LinearAlgebra.FiniteDimensional.Basic
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.Algebra.Field.Subfield.Basic
import Mathlib.Algebra.Module.Hom
import Mathlib.Algebra.Ring.Subring.Basic
import Mathlib.Tactic

/-! # The Jacobson–Bourbaki theorem -/

open Module MulOpposite

namespace Thousand.Algebra3JacobsonBourbaki

variable {D : Type*} [DivisionRing D]

/-- Right multiplication by `d`, as an endomorphism of the additive group of `D`. -/
def rmul (d : D) : AddMonoid.End D := AddMonoidHom.mulRight d

@[simp] theorem rmul_apply (d x : D) : rmul d x = x * d := rfl

/-- The commutant of a division subring `K`: the additive endomorphisms of `D` that commute with the left
multiplications by elements of `K`, that is, the endomorphisms of the left `K`-vector space `D`. -/
def commutant (K : Subfield D) : Subring (AddMonoid.End D) where
  carrier := {f | ∀ x ∈ K, ∀ d, f (x * d) = x * f d}
  mul_mem' := fun {f g} hf hg x hx d => by
    change f (g (x * d)) = x * f (g d)
    rw [hg x hx, hf x hx]
  one_mem' := fun _ _ _ => rfl
  add_mem' := fun {f g} hf hg x hx d => by
    change f (x * d) + g (x * d) = x * (f d + g d)
    rw [hf x hx, hg x hx, mul_add]
  zero_mem' := fun x _ d => (mul_zero x).symm
  neg_mem' := fun {f} hf x hx d => by
    change - f (x * d) = x * - f d
    rw [hf x hx, mul_neg]

/-- The commutant of a ring `A` of additive endomorphisms (that contains the right multiplications, so that the
commutant consists of left multiplications): the `x` such that the left multiplication by `x` commutes
with `A`. -/
def fixed (A : Subring (AddMonoid.End D)) : Subfield D where
  carrier := {x | ∀ f ∈ A, ∀ d, f (x * d) = x * f d}
  mul_mem' := fun {x y} hx hy f hf d => by rw [mul_assoc, hx f hf, hy f hf, mul_assoc]
  one_mem' := fun f _ d => by rw [one_mul, one_mul]
  add_mem' := fun {x y} hx hy f hf d => by rw [add_mul, map_add, hx f hf, hy f hf, add_mul]
  zero_mem' := fun f _ d => by rw [zero_mul, zero_mul, map_zero]
  neg_mem' := fun {x} hx f hf d => by rw [neg_mul, map_neg, hx f hf, neg_mul]
  inv_mem' := fun x hx f hf d => by
    by_cases h : x = 0
    · rw [h, inv_zero, zero_mul, zero_mul, map_zero]
    · have := hx f hf (x⁻¹ * d)
      rw [mul_inv_cancel_left₀ h] at this
      rw [this, inv_mul_cancel_left₀ h]

/-- A ring of endomorphisms that contains the right multiplications, as a (right) vector space over `D`: the
scalar `d` acts by `(f • d) x = f x * d`. -/
def space (A : Subring (AddMonoid.End D)) (hA : ∀ d, rmul d ∈ A) : Submodule Dᵐᵒᵖ (D →+ D) where
  carrier := {f | f ∈ A}
  add_mem' := fun h h' => A.add_mem h h'
  zero_mem' := A.zero_mem
  smul_mem' := fun d _ hf => A.mul_mem (hA (unop d)) hf

theorem rmul_mem (K : Subfield D) (d : D) : rmul d ∈ commutant K := fun x _ y => mul_assoc x y d

/-- The commutant as the space of the `K`-linear maps. -/
def equivLin (K : Subfield D) : (D →ₗ[K] D) ≃ₗ[Dᵐᵒᵖ] space (commutant K) (rmul_mem K) where
  toFun f := ⟨f.toAddMonoidHom, fun x hx d => f.map_smul ⟨x, hx⟩ d⟩
  map_add' _ _ := rfl
  map_smul' _ _ := rfl
  invFun f := { toFun := f.1, map_add' := map_add f.1, map_smul' := fun x d => f.2 x.1 x.2 d }
  left_inv _ := rfl
  right_inv _ := rfl

theorem finrank_op : finrank Dᵐᵒᵖ D = 1 :=
  finrank_eq_one (1 : D) one_ne_zero fun w => ⟨op w, by simp⟩

/-- The commutant of `K` has dimension `[D : K]` over `D`. -/
theorem commutant_finite (K : Subfield D) [Module.Finite K D] :
    Module.Finite Dᵐᵒᵖ (space (commutant K) (rmul_mem K)) ∧
      finrank Dᵐᵒᵖ (space (commutant K) (rmul_mem K)) = finrank K D := by
  let b := Module.finBasis K D
  let e := (b.constr Dᵐᵒᵖ (M' := D)).trans (equivLin K)
  haveI : Module.Finite Dᵐᵒᵖ D := Module.finite_of_finrank_eq_succ finrank_op
  refine ⟨Module.Finite.equiv e, ?_⟩
  rw [← e.finrank_eq, Module.finrank_pi_fintype]
  simp [finrank_op]

theorem fixed_commutant (K : Subfield D) : fixed (commutant K) = K := by
  ext x
  constructor
  · intro hx
    obtain ⟨C, hC⟩ := exists_isCompl (K ∙ (1 : D))
    let f : D →ₗ[K] D := (K ∙ (1 : D)).projection C hC
    have h1 : f 1 = 1 := Submodule.projection_apply_of_mem_left hC (Submodule.mem_span_singleton_self 1)
    have h2 := hx f.toAddMonoidHom (fun y hy d => f.map_smul ⟨y, hy⟩ d) 1
    change f (x * 1) = x * f 1 at h2
    rw [h1, mul_one] at h2
    have h3 : x ∈ K ∙ (1 : D) := by
      rw [← h2]; exact Submodule.projection_apply_mem hC x
    obtain ⟨k, hk⟩ := Submodule.mem_span_singleton.1 h3
    rw [← hk]
    change (k : D) * 1 ∈ K
    rw [mul_one]; exact k.2
  · exact fun hx f hf d => hf x hx d

section converse

variable (A : Subring (AddMonoid.End D)) (hA : ∀ d, rmul d ∈ A)

include hA

theorem simple : IsSimpleModule A D := by
  rw [isSimpleModule_iff_toSpanSingleton_surjective]
  refine ⟨inferInstance, fun x hx y => ⟨⟨rmul (x⁻¹ * y), hA _⟩, ?_⟩⟩
  change x * (x⁻¹ * y) = y
  rw [mul_inv_cancel_left₀ hx]

omit hA in
theorem exists_min {K V α : Type*} [DivisionRing K] [AddCommGroup V] [Module K V] [Module.Finite K V] [Nonempty α]
    (U : α → Submodule K V) : ∃ s, ∀ t, U t ≤ U s → U t = U s := by
  obtain ⟨s, hs⟩ := Nat.sInf_mem (Set.range_nonempty fun s => finrank K (U s))
  exact ⟨s, fun t ht => Submodule.eq_of_le_of_finrank_le ht (le_of_eq_of_le hs (Nat.sInf_le ⟨t, rfl⟩))⟩

/-- Density: an endomorphism that commutes with the commutant of `A` agrees with an element of `A` on any
finite set. -/
theorem dense {f : AddMonoid.End D} (hf : f ∈ commutant (fixed A)) (s : Finset D) : ∃ a ∈ A, ∀ m ∈ s, f m = a m := by
  haveI := simple A hA
  have h1 (φ : Module.End A D) (d : D) : φ d = φ 1 * d := by
    have := φ.map_smul ⟨rmul d, hA d⟩ 1
    change φ (1 * d) = φ 1 * d at this
    rwa [one_mul] at this
  have h2 (φ : Module.End A D) : φ 1 ∈ fixed A := fun g hg d => by
    have := φ.map_smul ⟨g, hg⟩ d
    change φ (g d) = g (φ d) at this
    rw [h1, h1 φ d] at this
    exact this.symm
  let F : Module.End (Module.End A D) D :=
    { toFun := f
      map_add' := map_add f
      map_smul' := fun φ d => by
        change f (φ d) = φ (f d)
        rw [h1, h1 φ (f d)]; exact hf _ (h2 φ) d }
  obtain ⟨r, hr⟩ := jacobson_density F s
  exact ⟨r.1, r.2, hr⟩

omit hA in
/-- The elements of a space of endomorphisms that vanish on a set. -/
def ann (S : Submodule Dᵐᵒᵖ (D →+ D)) (s : Finset D) : Submodule Dᵐᵒᵖ S where
  carrier := {a | ∀ m ∈ s, a.1 m = 0}
  add_mem' := fun {a b} ha hb m hm => by
    change a.1 m + b.1 m = 0
    rw [ha m hm, hb m hm, add_zero]
  zero_mem' := fun _ _ => rfl
  smul_mem' := fun c a ha m hm => by
    change a.1 m * unop c = 0
    rw [ha m hm, zero_mul]

omit hA in
/-- A finite set on which the elements of a space of finite dimension are determined. -/
theorem exists_finset (S : Submodule Dᵐᵒᵖ (D →+ D)) [Module.Finite Dᵐᵒᵖ S] :
    ∃ s : Finset D, ∀ a ∈ S, (∀ m ∈ s, a m = 0) → a = 0 := by
  classical
  obtain ⟨s, hs⟩ := exists_min (K := Dᵐᵒᵖ) (V := S) (ann S)
  refine ⟨s, fun a ha has => ?_⟩
  refine AddMonoidHom.ext fun m => ?_
  have h1 : ann S (insert m s) ≤ ann S s := fun b hb x hx => hb x (Finset.mem_insert_of_mem hx)
  have h2 := hs _ h1
  have h3 : (⟨a, ha⟩ : S) ∈ ann S s := has
  rw [← h2] at h3
  exact h3 m (Finset.mem_insert_self m s)

theorem commutant_fixed [Module.Finite Dᵐᵒᵖ (space A hA)] : commutant (fixed A) = A := by
  classical
  obtain ⟨s, hs⟩ := exists_finset (space A hA)
  refine le_antisymm (fun f hf => ?_) fun f hf x hx d => hx f hf d
  obtain ⟨a, ha, hfa⟩ := dense A hA hf s
  have : f = a := by
    refine AddMonoidHom.ext fun m => ?_
    obtain ⟨b, hb, hfb⟩ := dense A hA hf (insert m s)
    have h1 : b - a = 0 := hs _ (A.sub_mem hb ha) fun x hx => by
      change b x - a x = 0
      rw [← hfb x (Finset.mem_insert_of_mem hx), ← hfa x hx, sub_self]
    have h2 := hfb m (Finset.mem_insert_self m s)
    rw [sub_eq_zero.1 h1] at h2
    exact h2
  rw [this]; exact ha

theorem fixed_finite [Module.Finite Dᵐᵒᵖ (space A hA)] : Module.Finite (fixed A) D := by
  obtain ⟨s, hs⟩ := exists_finset (space A hA)
  refine ⟨⟨s, ?_⟩⟩
  obtain ⟨C, hC⟩ := exists_isCompl (Submodule.span (fixed A) (s : Set D))
  let f : D →ₗ[fixed A] D := C.projection _ hC.symm
  have hf : f.toAddMonoidHom ∈ commutant (fixed A) := fun y hy d => f.map_smul ⟨y, hy⟩ d
  rw [commutant_fixed A hA] at hf
  have h1 := hs _ hf fun m hm => (Submodule.projection_apply_eq_zero_iff hC.symm).2 (Submodule.subset_span hm)
  have h2 : ∀ x, f x = 0 := fun x => DFunLike.congr_fun h1 x
  rw [eq_top_iff]
  exact fun x _ => (Submodule.projection_apply_eq_zero_iff hC.symm).1 (h2 x)

end converse

/-- Q6119825, **Jacobson–Bourbaki theorem**: let `D` be a division ring. Taking commutants gives a bijection
between the division subrings `K` of `D` such that `D` has finite dimension as a left vector space over `K`, and
the rings `A` of endomorphisms of the additive group of `D` that contain the right multiplications and have
finite dimension over `D` (acting through the right multiplications). Here the dimension of the ring that
corresponds to `K` is `[D : K]`, and the ring is the ring of all endomorphisms of the `K`-vector space `D`. -/
theorem jacobson_bourbaki :
    ∃ e : {K : Subfield D // Module.Finite K D} ≃
        {A : Subring (AddMonoid.End D) // ∃ hA : ∀ d, rmul d ∈ A, Module.Finite Dᵐᵒᵖ (space A hA)},
      (∀ K, ((e K).1 : Set (AddMonoid.End D)) = {f | ∀ x ∈ K.1, ∀ d, f (x * d) = x * f d}) ∧
      (∀ A, ((e.symm A).1 : Set D) = {x | ∀ f ∈ A.1, ∀ d, f (x * d) = x * f d}) ∧
      (∀ K, finrank Dᵐᵒᵖ (space (e K).1 (e K).2.1) = finrank K.1 D) ∧
      (∀ K K', K.1 ≤ K'.1 ↔ (e K').1 ≤ (e K).1) := by
  let e : {K : Subfield D // Module.Finite K D} ≃
        {A : Subring (AddMonoid.End D) // ∃ hA : ∀ d, rmul d ∈ A, Module.Finite Dᵐᵒᵖ (space A hA)} :=
    { toFun := fun K => ⟨commutant K.1, rmul_mem K.1, haveI := K.2; (commutant_finite K.1).1⟩
      invFun := fun A => ⟨fixed A.1, haveI := A.2.2; fixed_finite A.1 A.2.1⟩
      left_inv := fun K => Subtype.ext (fixed_commutant K.1)
      right_inv := fun A => Subtype.ext (haveI := A.2.2; commutant_fixed A.1 A.2.1) }
  refine ⟨e, fun K => rfl, fun A => rfl, fun K => ?_, fun K K' => ⟨fun h f hf x hx => hf x (h hx), fun h => ?_⟩⟩
  · haveI := K.2
    exact (commutant_finite K.1).2
  · rw [← fixed_commutant K.1, ← fixed_commutant K'.1]
    exact fun x hx f hf => hx f (h hf)

end Thousand.Algebra3JacobsonBourbaki
