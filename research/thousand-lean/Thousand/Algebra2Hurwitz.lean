import Mathlib.Algebra.Quaternion
import Mathlib.Analysis.Quaternion
import Mathlib.LinearAlgebra.QuadraticForm.Basic
import Mathlib.LinearAlgebra.BilinearForm.Orthogonal
import Mathlib.Tactic

/-! # Hurwitz's theorem on normed division algebras

The octonions are defined with the Cayley–Dickson construction. The proof follows the construction too: a
subalgebra `S ≠ A` and a unit vector `j` orthogonal to `S` give the larger subalgebra `S + S j`, and this is
only possible if `S` is associative. -/

open Quaternion

namespace Thousand.Algebra2Hurwitz

/-- The octonions: pairs of quaternions, `(a, b)` stands for `a + b j`. -/
@[ext] structure Octonion where
  /-- The first component. -/
  fst : ℍ[ℝ]
  /-- The second component. -/
  snd : ℍ[ℝ]

namespace Octonion

instance : Add Octonion := ⟨fun x y => ⟨x.1 + y.1, x.2 + y.2⟩⟩
instance : Zero Octonion := ⟨⟨0, 0⟩⟩
instance : One Octonion := ⟨⟨1, 0⟩⟩
instance : Neg Octonion := ⟨fun x => ⟨-x.1, -x.2⟩⟩
instance : SMul ℝ Octonion := ⟨fun c x => ⟨c • x.1, c • x.2⟩⟩
/-- The multiplication `(a + b j) (c + d j) = (a c - d̄ b) + (d a + b c̄) j`. -/
instance : Mul Octonion :=
  ⟨fun x y => ⟨x.1 * y.1 - star y.2 * x.2, y.2 * x.1 + x.2 * star y.1⟩⟩

@[simp] theorem add_fst (x y : Octonion) : (x + y).1 = x.1 + y.1 := rfl
@[simp] theorem add_snd (x y : Octonion) : (x + y).2 = x.2 + y.2 := rfl
@[simp] theorem zero_fst : (0 : Octonion).1 = 0 := rfl
@[simp] theorem zero_snd : (0 : Octonion).2 = 0 := rfl
@[simp] theorem one_fst : (1 : Octonion).1 = 1 := rfl
@[simp] theorem one_snd : (1 : Octonion).2 = 0 := rfl
@[simp] theorem neg_fst (x : Octonion) : (-x).1 = -x.1 := rfl
@[simp] theorem neg_snd (x : Octonion) : (-x).2 = -x.2 := rfl
@[simp] theorem smul_fst (c : ℝ) (x : Octonion) : (c • x).1 = c • x.1 := rfl
@[simp] theorem smul_snd (c : ℝ) (x : Octonion) : (c • x).2 = c • x.2 := rfl
@[simp] theorem mul_fst (x y : Octonion) : (x * y).1 = x.1 * y.1 - star y.2 * x.2 := rfl
@[simp] theorem mul_snd (x y : Octonion) : (x * y).2 = y.2 * x.1 + x.2 * star y.1 := rfl

instance : AddCommGroup Octonion where
  add_assoc _ _ _ := by ext1 <;> simp [add_assoc]
  zero_add _ := by ext1 <;> simp
  add_zero _ := by ext1 <;> simp
  add_comm _ _ := by ext1 <;> simp [add_comm]
  neg_add_cancel _ := by ext1 <;> simp
  nsmul := nsmulRec
  zsmul := zsmulRec

instance : NonAssocRing Octonion where
  left_distrib _ _ _ := by ext1 <;> simp [mul_add, add_mul] <;> abel
  right_distrib _ _ _ := by ext1 <;> simp [mul_add, add_mul] <;> abel
  zero_mul _ := by ext1 <;> simp
  mul_zero _ := by ext1 <;> simp
  one_mul _ := by ext1 <;> simp
  mul_one _ := by ext1 <;> simp

/-- The conjugation `a + b j ↦ ā - b j`. -/
instance : StarRing Octonion where
  star x := ⟨star x.1, -x.2⟩
  star_involutive _ := by ext1 <;> simp
  star_add _ _ := by ext1 <;> simp [add_comm]
  star_mul _ _ := by ext1 <;> simp [add_comm]

@[simp] theorem star_fst (x : Octonion) : (star x).1 = star x.1 := rfl
@[simp] theorem star_snd (x : Octonion) : (star x).2 = -x.2 := rfl

instance : Module ℝ Octonion where
  one_smul _ := by ext1 <;> simp
  mul_smul _ _ _ := by ext1 <;> simp [mul_smul]
  smul_zero _ := by ext1 <;> simp
  smul_add _ _ _ := by ext1 <;> simp
  add_smul _ _ _ := by ext1 <;> simp [add_smul]
  zero_smul _ := by ext1 <;> simp

/-- The squared norm of an octonion. -/
def normSq (x : Octonion) : ℝ := Quaternion.normSq x.1 + Quaternion.normSq x.2

/-- The first component as a linear map. -/
def fstₗ : Octonion →ₗ[ℝ] ℍ[ℝ] := ⟨⟨fun x => x.1, fun _ _ => rfl⟩, fun _ _ => rfl⟩
/-- The second component as a linear map. -/
def sndₗ : Octonion →ₗ[ℝ] ℍ[ℝ] := ⟨⟨fun x => x.2, fun _ _ => rfl⟩, fun _ _ => rfl⟩

instance : FiniteDimensional ℝ Octonion :=
  FiniteDimensional.of_injective (fstₗ.prod sndₗ) fun x y h => Octonion.ext (congrArg Prod.fst h)
    (congrArg Prod.snd h)

/-- The octonions are not associative. -/
theorem not_assoc : ∃ x y z : Octonion, x * (y * z) ≠ x * y * z := by
  refine ⟨⟨⟨0, 1, 0, 0⟩, 0⟩, ⟨⟨0, 0, 1, 0⟩, 0⟩, ⟨0, 1⟩, fun h => ?_⟩
  have := congrArg (fun x : Octonion => x.2.imK) h
  simp at this
  norm_num at this

end Octonion

section composition

/-- A **Euclidean composition algebra**: a real algebra `A` with `1`, not assumed to be associative,
commutative or of finite dimension, with a positive definite quadratic form `Q` that respects products.
(So `‖x‖ = √(Q x)` is a norm that comes from an inner product, and `‖x y‖ = ‖x‖ ‖y‖`.) -/
structure IsComposition {A : Type*} [NonAssocRing A] [Module ℝ A] (Q : QuadraticForm ℝ A) : Prop where
  /-- `(c x) y = c (x y)`. -/
  smul_mul : ∀ (c : ℝ) (x y : A), c • x * y = c • (x * y)
  /-- `x (c y) = c (x y)`. -/
  mul_smul : ∀ (c : ℝ) (x y : A), x * c • y = c • (x * y)
  /-- `Q` is positive definite. -/
  pos : Q.PosDef
  /-- `Q` is multiplicative. -/
  map_mul : ∀ x y, Q (x * y) = Q x * Q y

variable {A : Type*} [NonAssocRing A] [Module ℝ A] {Q : QuadraticForm ℝ A}

/-- The symmetric bilinear form of `Q`, twice the inner product. -/
local notation "B" => QuadraticMap.polar Q

/-- The conjugation. -/
def conj (Q : QuadraticForm ℝ A) (x : A) : A := QuadraticMap.polar Q x 1 • 1 - x

theorem add_eq (x y : A) : Q (x + y) = Q x + Q y + B x y := by rw [QuadraticMap.polar]; ring

theorem B_comm (x y : A) : B x y = B y x := QuadraticMap.polar_comm _ _ _

theorem eq_of_B (hQ : IsComposition Q) {x y : A} (h : ∀ z, B x z = B y z) : x = y := by
  have h1 : B (x - y) (x - y) = 0 := by rw [QuadraticMap.polar_sub_left, h, sub_self]
  rw [QuadraticMap.polar_self] at h1
  by_contra hne
  have := hQ.pos _ (sub_ne_zero.2 hne)
  simp at h1
  linarith

theorem B_mul_left (hQ : IsComposition Q) (x y z : A) : B (x * y) (x * z) = Q x * B y z := by
  simp only [QuadraticMap.polar, ← mul_add, hQ.map_mul]; ring

theorem B_mul_right (hQ : IsComposition Q) (x y z : A) : B (x * z) (y * z) = B x y * Q z := by
  simp only [QuadraticMap.polar, ← add_mul, hQ.map_mul]; ring

theorem B_mul_mul (hQ : IsComposition Q) (x y z w : A) :
    B (x * y) (z * w) + B (x * w) (z * y) = B x z * B y w := by
  have h1 := B_mul_right hQ x z (y + w)
  have h2 := B_mul_right hQ x z y
  have h3 := B_mul_right hQ x z w
  rw [add_eq, mul_add x, mul_add z, QuadraticMap.polar_add_left, QuadraticMap.polar_add_right,
    QuadraticMap.polar_add_right] at h1
  linarith

theorem adj_left (hQ : IsComposition Q) (x y z : A) : B (x * y) z = B y (conj Q x * z) := by
  have := B_mul_mul hQ x y 1 z
  rw [one_mul, one_mul] at this
  rw [conj, sub_mul, hQ.smul_mul, one_mul, QuadraticMap.polar_sub_right, QuadraticMap.polar_smul_right,
    smul_eq_mul, B_comm y (x * z)]
  linarith

theorem adj_right (hQ : IsComposition Q) (x y z : A) : B (x * y) z = B x (z * conj Q y) := by
  have := B_mul_mul hQ x y z 1
  rw [mul_one, mul_one] at this
  rw [conj, mul_sub, hQ.mul_smul, mul_one, QuadraticMap.polar_sub_right, QuadraticMap.polar_smul_right,
    smul_eq_mul, mul_comm]
  linarith

theorem Q_one [Nontrivial A] (hQ : IsComposition Q) : Q 1 = 1 := by
  have h1 := hQ.map_mul 1 1
  rw [mul_one] at h1
  have h2 := hQ.pos 1 one_ne_zero
  exact (mul_left_cancel₀ h2.ne' (by rw [mul_one]; exact h1)).symm

theorem conj_conj [Nontrivial A] (hQ : IsComposition Q) (x : A) : conj Q (conj Q x) = x := by
  have h1 : B 1 1 = 2 := by rw [QuadraticMap.polar_self, Q_one hQ]; norm_num
  rw [conj, conj, QuadraticMap.polar_sub_left, QuadraticMap.polar_smul_left, h1, smul_eq_mul,
    sub_sub_eq_add_sub, mul_two, add_sub_cancel_right, add_comm, add_sub_cancel_right]

theorem conj_mul_mul [Nontrivial A] (hQ : IsComposition Q) (x y : A) : conj Q x * (x * y) = Q x • y := by
  refine eq_of_B hQ fun z => ?_
  rw [adj_left hQ, conj_conj hQ, B_mul_left hQ, QuadraticMap.polar_smul_left, smul_eq_mul]

theorem mul_mul_conj [Nontrivial A] (hQ : IsComposition Q) (x y : A) : y * x * conj Q x = Q x • y := by
  refine eq_of_B hQ fun z => ?_
  rw [adj_right hQ, conj_conj hQ, B_mul_right hQ, QuadraticMap.polar_smul_left, smul_eq_mul, mul_comm]

theorem conj_add (x y : A) : conj Q (x + y) = conj Q x + conj Q y := by
  simp only [conj, QuadraticMap.polar_add_left, add_smul]; abel

theorem conj_mul_rev [Nontrivial A] (hQ : IsComposition Q) (x y : A) :
    conj Q (x * y) = conj Q y * conj Q x := by
  have h0 (u z : A) : B (conj Q u) z = B 1 (u * z) := by
    have := adj_left hQ (conj Q u) 1 z
    rwa [mul_one, conj_conj hQ] at this
  refine eq_of_B hQ fun z => ?_
  rw [h0, B_comm, adj_right hQ, one_mul, adj_left hQ, adj_left hQ, conj_conj hQ, B_comm _ (y * z),
    adj_right hQ]

/-- `j̄ = -j` and `j² = -1` for a unit vector `j` orthogonal to `1`; the linearized identities. -/
theorem lin_left [Nontrivial A] (hQ : IsComposition Q) (x y z : A) :
    conj Q x * (y * z) + conj Q y * (x * z) = B x y • z := by
  have h := conj_mul_mul hQ (x + y) z
  simp only [conj_add, add_mul, mul_add] at h
  rw [conj_mul_mul hQ, conj_mul_mul hQ, add_eq, add_smul,
    add_smul] at h
  have e : conj Q x * (y * z) + conj Q y * (x * z) =
      Q x • z + conj Q y * (x * z) + (conj Q x * (y * z) + Q y • z) - (Q x • z + Q y • z) := by abel
  rw [e, h]; abel

theorem lin_right [Nontrivial A] (hQ : IsComposition Q) (x y z : A) :
    z * x * conj Q y + z * y * conj Q x = B x y • z := by
  have h := mul_mul_conj hQ (x + y) z
  simp only [conj_add, add_mul, mul_add] at h
  rw [mul_mul_conj hQ, mul_mul_conj hQ, add_eq, add_smul,
    add_smul] at h
  have e : z * x * conj Q y + z * y * conj Q x =
      Q x • z + z * y * conj Q x + (z * x * conj Q y + Q y • z) - (Q x • z + Q y • z) := by abel
  rw [e, h]; abel

/-! ### Doubling a subalgebra -/

variable {C : Type*} [NonAssocRing C] [StarRing C] [Module ℝ C]

/-- An embedding of the algebra with involution `C` into `A`. -/
structure IsEmbedding (Q : QuadraticForm ℝ A) (φ : C →ₗ[ℝ] A) : Prop where
  /-- units -/
  one : φ 1 = 1
  /-- products -/
  mul : ∀ x y, φ (x * y) = φ x * φ y
  /-- conjugation -/
  star : ∀ x, φ (star x) = conj Q (φ x)
  /-- injectivity -/
  inj : Function.Injective φ

/-- A proper subalgebra of finite dimension has an orthogonal unit vector. -/
theorem exists_unit (hQ : IsComposition Q) [FiniteDimensional ℝ C] {φ : C →ₗ[ℝ] A}
    (hs : ¬Function.Surjective φ) : ∃ j, Q j = 1 ∧ ∀ a, B (φ a) j = 0 := by
  let b : LinearMap.BilinForm ℝ A := QuadraticMap.polarBilin Q
  have hb (x y : A) : b x y = B x y := rfl
  have hsymm : b.IsRefl := fun x y h => by rw [hb, B_comm]; exact h
  have hself (x : A) (h : B x x = 0) : x = 0 := by
    rw [QuadraticMap.polar_self] at h
    by_contra hne
    have := hQ.pos _ hne
    simp at h
    linarith
  let S := LinearMap.range φ
  have hnd : (b.restrict S).Nondegenerate := by
    constructor
    · intro x h; exact Subtype.ext (hself _ (h x))
    · intro x h; exact Subtype.ext (hself _ (h x))
  obtain ⟨w, hw⟩ : ∃ w, w ∉ S := by
    by_contra! h
    exact hs fun x => h x
  let u : S := ((b.restrict S).toDual hnd).symm ((b w).comp S.subtype)
  have hu (s : S) : b u s = b w s := LinearMap.BilinForm.apply_toDual_symm_apply (hB := hnd) _ s
  obtain ⟨v, hv, hv0⟩ : ∃ v, (∀ a, B (φ a) v = 0) ∧ v ≠ 0 := by
    refine ⟨w - u, fun a => ?_, fun h => hw (by rw [sub_eq_zero.1 h]; exact u.2)⟩
    have := hu ⟨φ a, a, rfl⟩
    rw [hb, hb] at this
    rw [QuadraticMap.polar_sub_right, B_comm, ← this, B_comm, sub_self]
  have hpos := hQ.pos v hv0
  refine ⟨(√(Q v))⁻¹ • v, ?_, fun a => ?_⟩
  · rw [QuadraticMap.map_smul, smul_eq_mul, ← mul_inv, Real.mul_self_sqrt hpos.le, inv_mul_cancel₀ hpos.ne']
  · rw [QuadraticMap.polar_smul_right, hv, smul_zero]

variable [Nontrivial A] (hQ : IsComposition Q) {φ : C →ₗ[ℝ] A} (hφ : IsEmbedding Q φ) {j : A} (hj : Q j = 1)
  (hj0 : ∀ a, QuadraticMap.polar (⇑Q) (φ a) j = 0)
include hQ hφ hj0

theorem conj_j : conj Q j = -j := by
  have := hj0 1
  rw [hφ.one, B_comm] at this
  rw [conj, this, zero_smul, zero_sub]

/-- `S j` is orthogonal to `S`. -/
theorem orth (a c : C) : B (φ a) (φ c * j) = 0 := by
  rw [B_comm, adj_left hQ, ← hφ.star, ← hφ.mul, B_comm]; exact hj0 _

theorem conj_mul_j (a : C) : conj Q (φ a * j) = -(φ a * j) := by
  have := orth hQ hφ hj0 1 a
  rw [hφ.one, B_comm] at this
  rw [conj, this, zero_smul, zero_sub]

theorem mul_j (a : C) : φ a * j = j * φ (star a) := by
  have h1 := conj_mul_j hQ hφ hj0 a
  rw [conj_mul_rev hQ, conj_j hQ hφ hj0, ← hφ.star, neg_mul] at h1
  exact (neg_injective h1).symm

theorem rule1 (a b : C) : φ a * (φ b * j) = φ (b * a) * j := by
  have h1 := lin_left hQ (φ (star a)) j (φ (star b))
  rw [hj0, zero_smul, ← hφ.star, star_star, conj_j hQ hφ hj0, neg_mul, ← hφ.mul, ← star_mul,
    ← mul_j hQ hφ hj0, ← mul_j hQ hφ hj0] at h1
  exact add_neg_eq_zero.1 h1

theorem rule2 (a b : C) : φ a * j * φ b = φ (a * star b) * j := by
  have h1 := lin_right hQ j (φ (star b)) (φ a)
  rw [B_comm, hj0, zero_smul, ← hφ.star, star_star, conj_j hQ hφ hj0, mul_neg, ← hφ.mul] at h1
  exact add_neg_eq_zero.1 h1

include hj

theorem rule3 (a b : C) : φ a * j * (φ b * j) = -φ (star b * a) := by
  have h1 := lin_left hQ (φ a * j) (φ b) j
  rw [B_comm, orth hQ hφ hj0, zero_smul, conj_mul_j hQ hφ hj0, neg_mul, ← hφ.star] at h1
  have h2 := mul_mul_conj hQ j (φ a)
  rw [hj, one_smul, conj_j hQ hφ hj0, mul_neg] at h2
  rw [neg_eq_iff_eq_neg.1 h2, mul_neg, ← hφ.mul] at h1
  rw [← sub_eq_zero, ← neg_eq_zero, ← h1]; abel

/-- The multiplication of `S + S j` is that of the Cayley–Dickson construction. -/
theorem double_mul (a b c d : C) : (φ a + φ b * j) * (φ c + φ d * j) =
    φ (a * c - star d * b) + φ (d * a + b * star c) * j := by
  rw [add_mul, mul_add, mul_add, rule1 hQ hφ hj0, rule2 hQ hφ hj0, rule3 hQ hφ hj hj0, ← hφ.mul, map_sub,
    map_add, add_mul]
  abel

theorem double_Q (a b : C) : Q (φ a + φ b * j) = Q (φ a) + Q (φ b) := by
  rw [add_eq, orth hQ hφ hj0, hQ.map_mul, hj, mul_one, add_zero]

theorem double_inj {a b a' b' : C} (h : φ a + φ b * j = φ a' + φ b' * j) : a = a' ∧ b = b' := by
  have h1 : φ (a - a') + φ (b - b') * j = 0 := by
    rw [map_sub, map_sub, sub_mul, ← sub_eq_zero.2 h]; abel
  have h2 := double_Q hQ hφ hj hj0 (a - a') (b - b')
  rw [h1, map_zero] at h2
  have h3 := hQ.pos.nonneg (φ (a - a'))
  have h4 := hQ.pos.nonneg (φ (b - b'))
  have h5 (c : C) (hc : Q (φ c) = 0) : c = 0 :=
    hφ.inj ((hQ.pos.anisotropic _ hc).trans (map_zero φ).symm)
  exact ⟨sub_eq_zero.1 (h5 _ (by linarith)), sub_eq_zero.1 (h5 _ (by linarith))⟩

omit hQ hφ hj0 hj [Nontrivial A] in
theorem Q_conj [Nontrivial A] (hQ : IsComposition Q) (x : A) : Q (conj Q x) = Q x := by
  rcases eq_or_ne x 0 with rfl | hx
  · simp [conj]
  · have h1 := congrArg Q (conj_mul_mul hQ x 1)
    rw [mul_one, hQ.map_mul, QuadraticMap.map_smul, Q_one hQ, smul_eq_mul, mul_one] at h1
    exact mul_right_cancel₀ (hQ.pos x hx).ne' h1

/-- A proper subalgebra is associative. -/
theorem assoc_of_unit (d a c : C) : d * (a * c) = d * a * c := by
  have key (b : C) : B (φ (d * (a * c)) - φ (d * a * c)) (φ b) = 0 := by
    have h1 := hQ.map_mul (φ a + φ b * j) (φ c + φ d * j)
    rw [double_mul hQ hφ hj hj0, double_Q hQ hφ hj hj0, double_Q hQ hφ hj hj0, double_Q hQ hφ hj hj0,
      sub_eq_add_neg, map_add, map_neg, add_eq, map_add, add_eq, QuadraticMap.map_neg,
      QuadraticMap.polar_neg_right, hφ.mul a c, hφ.mul (star d) b, hφ.mul d a, hφ.mul b (star c),
      hφ.star, hφ.star, hQ.map_mul, hQ.map_mul, hQ.map_mul, hQ.map_mul, Q_conj hQ, Q_conj hQ] at h1
    rw [QuadraticMap.polar_sub_left, hφ.mul, hφ.mul (d * a), adj_left hQ, adj_right hQ, hφ.mul a,
      hφ.mul d a]
    linarith
  have h2 := key (d * (a * c) - d * a * c)
  rw [← map_sub, QuadraticMap.polar_self] at h2
  have h3 : Q (φ (d * (a * c) - d * a * c)) = 0 := by simpa using h2
  have h4 := hφ.inj ((hQ.pos.anisotropic _ h3).trans (map_zero φ).symm)
  exact sub_eq_zero.1 h4

/-- An algebra `D` that is the Cayley–Dickson double of `C` is embedded into `A`. -/
theorem double_embedding {D : Type*} [NonAssocRing D] [StarRing D] [Module ℝ D] (p q : D →ₗ[ℝ] C)
    (hinj : ∀ x y, p x = p y → q x = q y → x = y) (hp1 : p 1 = 1) (hq1 : q 1 = 0)
    (hp : ∀ x y, p (x * y) = p x * p y - star (q y) * q x)
    (hq : ∀ x y, q (x * y) = q y * p x + q x * star (p y)) (hps : ∀ x, p (star x) = star (p x))
    (hqs : ∀ x, q (star x) = -q x) :
    ∃ ψ : D →ₗ[ℝ] A, IsEmbedding Q ψ ∧ ∀ x, Q (ψ x) = Q (φ (p x)) + Q (φ (q x)) := by
  let ψ : D →ₗ[ℝ] A :=
    { toFun := fun x => φ (p x) + φ (q x) * j
      map_add' := fun x y => by simp only [map_add, add_mul]; abel
      map_smul' := fun c x => by simp only [map_smul, hQ.smul_mul, smul_add, RingHom.id_apply] }
  have hψ (x : D) : ψ x = φ (p x) + φ (q x) * j := rfl
  refine ⟨ψ, ⟨?_, fun x y => ?_, fun x => ?_, fun x y h => ?_⟩, fun x => double_Q hQ hφ hj hj0 _ _⟩
  · rw [hψ, hp1, hq1, hφ.one, map_zero, zero_mul, add_zero]
  · rw [hψ, hψ, hψ, double_mul hQ hφ hj hj0, hp, hq]
  · rw [hψ, hψ, hps, hqs, conj_add, conj_mul_j hQ hφ hj0, hφ.star, map_neg, neg_mul]
  · obtain ⟨h1, h2⟩ := double_inj hQ hφ hj hj0 h
    exact hinj x y h1 h2

end composition

/-- `A` with the form `Q` is isomorphic to the algebra `C` with the form `N`. -/
def IsIso {A C : Type*} [NonAssocRing A] [Module ℝ A] [NonAssocRing C] [Module ℝ C] (Q : A → ℝ)
    (N : C → ℝ) : Prop :=
  ∃ e : C ≃ₗ[ℝ] A, (∀ x y, e (x * y) = e x * e y) ∧ ∀ x, Q (e x) = N x

/-- Q1139430, **Hurwitz's theorem** on normed division algebras: let `A ≠ 0` be a real algebra with `1`,
not assumed to be associative or commutative, with a positive definite quadratic form `Q` such that
`Q (x y) = Q x * Q y` (the square of a Euclidean norm with `‖x y‖ = ‖x‖ ‖y‖`). Then `A` is isomorphic to the
real numbers, the complex numbers, the quaternions or the octonions, and `Q` is the square of the usual
absolute value there. -/
theorem hurwitz {A : Type*} [NonAssocRing A] [Module ℝ A] [Nontrivial A] {Q : QuadraticForm ℝ A}
    (hQ : IsComposition Q) :
    IsIso Q (fun x : ℝ => x ^ 2) ∨ IsIso Q (fun z : ℂ => Complex.normSq z) ∨
      IsIso Q (fun q : ℍ[ℝ] => Quaternion.normSq q) ∨ IsIso Q Octonion.normSq := by
  have iso {C : Type} [NonAssocRing C] [StarRing C] [Module ℝ C] {φ : C →ₗ[ℝ] A} (hφ : IsEmbedding Q φ)
      (hs : Function.Surjective φ) {N : C → ℝ} (hN : ∀ x, Q (φ x) = N x) : IsIso Q N :=
    ⟨LinearEquiv.ofBijective φ ⟨hφ.inj, hs⟩, hφ.mul, hN⟩
  -- the real numbers
  let φ₁ : ℝ →ₗ[ℝ] A := LinearMap.toSpanSingleton ℝ A 1
  have e₁ (r : ℝ) : φ₁ r = r • 1 := rfl
  have n₁ (r : ℝ) : Q (φ₁ r) = r ^ 2 := by
    rw [e₁, QuadraticMap.map_smul, Q_one hQ, smul_eq_mul, mul_one, sq]
  have h₁ : IsEmbedding Q φ₁ := by
    refine ⟨one_smul _ _, fun x y => ?_, fun x => ?_, fun x y h => ?_⟩
    · rw [e₁, e₁, e₁, hQ.smul_mul, one_mul, smul_smul]
    · rw [star_trivial, conj, e₁, QuadraticMap.polar_smul_left, QuadraticMap.polar_self, Q_one hQ,
        ← sub_smul]
      congr 1; simp; ring
    · exact smul_left_injective ℝ (one_ne_zero (α := A)) h
  by_cases s₁ : Function.Surjective φ₁
  · exact .inl (iso h₁ s₁ n₁)
  -- the complex numbers
  obtain ⟨j₁, hj₁, ho₁⟩ := exists_unit hQ s₁
  obtain ⟨φ₂, h₂, n₂⟩ := double_embedding (D := ℂ) hQ h₁ hj₁ ho₁ Complex.reLm Complex.imLm
    (fun x y h1 h2 => Complex.ext h1 h2) rfl rfl (fun x y => by simp; ring) (fun x y => by simp; ring)
    (fun x => by simp) (fun x => by simp)
  have n₂' (z : ℂ) : Q (φ₂ z) = Complex.normSq z := by
    rw [n₂, n₁, n₁, Complex.normSq_apply]; simp [sq]
  by_cases s₂ : Function.Surjective φ₂
  · exact .inr (.inl (iso h₂ s₂ n₂'))
  -- the quaternions
  obtain ⟨j₂, hj₂, ho₂⟩ := exists_unit hQ s₂
  let p : ℍ[ℝ] →ₗ[ℝ] ℂ := ⟨⟨fun q => ⟨q.re, q.imI⟩, fun _ _ => rfl⟩, fun c q => by apply Complex.ext <;> simp⟩
  let q : ℍ[ℝ] →ₗ[ℝ] ℂ := ⟨⟨fun q => ⟨q.imJ, q.imK⟩, fun _ _ => rfl⟩, fun c q => by apply Complex.ext <;> simp⟩
  have hp (x : ℍ[ℝ]) : p x = ⟨x.re, x.imI⟩ := rfl
  have hq (x : ℍ[ℝ]) : q x = ⟨x.imJ, x.imK⟩ := rfl
  obtain ⟨φ₃, h₃, n₃⟩ := double_embedding (D := ℍ[ℝ]) hQ h₂ hj₂ ho₂ p q
    (fun x y h1 h2 => by
      rw [hp, hp, Complex.mk.injEq] at h1
      rw [hq, hq, Complex.mk.injEq] at h2
      exact QuaternionAlgebra.ext h1.1 h1.2 h2.1 h2.2)
    (by rw [hp]; rfl) (by rw [hq]; rfl)
    (fun x y => by rw [hp, hp, hp, hq, hq]; apply Complex.ext <;> simp <;> ring)
    (fun x y => by rw [hq, hq, hq, hp, hp]; apply Complex.ext <;> simp <;> ring)
    (fun x => by rw [hp, hp]; apply Complex.ext <;> simp)
    (fun x => by rw [hq, hq]; apply Complex.ext <;> simp)
  have n₃' (x : ℍ[ℝ]) : Q (φ₃ x) = Quaternion.normSq x := by
    rw [n₃, n₂', n₂', Quaternion.normSq_def', Complex.normSq_apply, Complex.normSq_apply, hp, hq]; ring
  by_cases s₃ : Function.Surjective φ₃
  · exact .inr (.inr (.inl (iso h₃ s₃ n₃')))
  -- the octonions
  obtain ⟨j₃, hj₃, ho₃⟩ := exists_unit hQ s₃
  obtain ⟨φ₄, h₄, n₄⟩ := double_embedding (D := Octonion) hQ h₃ hj₃ ho₃ Octonion.fstₗ Octonion.sndₗ
    (fun x y h1 h2 => Octonion.ext h1 h2) rfl rfl (fun x y => rfl) (fun x y => rfl) (fun x => rfl)
    (fun x => rfl)
  have n₄' (x : Octonion) : Q (φ₄ x) = x.normSq := by rw [n₄, n₃', n₃']; rfl
  by_cases s₄ : Function.Surjective φ₄
  · exact .inr (.inr (.inr (iso h₄ s₄ n₄')))
  · obtain ⟨j₄, hj₄, ho₄⟩ := exists_unit hQ s₄
    obtain ⟨x, y, z, h⟩ := Octonion.not_assoc
    exact absurd (assoc_of_unit hQ h₄ hj₄ ho₄ x y z) h

/-- The octonions are a composition algebra: the squared norm is a positive definite quadratic form and it
is multiplicative (the eight-square identity). So all four cases of the theorem occur; the other three
algebras are contained in the octonions. -/
theorem octonion_isComposition : ∃ Q : QuadraticForm ℝ Octonion, (∀ x, Q x = x.normSq) ∧ IsComposition Q := by
  have e (x : Octonion) : x.normSq = x.1.re ^ 2 + x.1.imI ^ 2 + x.1.imJ ^ 2 + x.1.imK ^ 2 +
      (x.2.re ^ 2 + x.2.imI ^ 2 + x.2.imJ ^ 2 + x.2.imK ^ 2) := by
    rw [Octonion.normSq, Quaternion.normSq_def', Quaternion.normSq_def']
  let Q : QuadraticForm ℝ Octonion := QuadraticMap.ofPolar Octonion.normSq
    (fun c x => by rw [e, e]; simp; ring)
    (fun x y z => by simp only [QuadraticMap.polar, e]; simp; ring)
    (fun c x y => by simp only [QuadraticMap.polar, e]; simp; ring)
  have hQ (x : Octonion) : Q x = x.normSq := rfl
  refine ⟨Q, hQ, ⟨fun c x y => ?_, fun c x y => ?_, fun x hx => ?_, fun x y => ?_⟩⟩
  · ext1 <;> simp [smul_sub]
  · ext1 <;> simp [smul_sub]
  · rw [hQ]
    have h1 : 0 ≤ Quaternion.normSq x.1 := Quaternion.normSq_nonneg
    have h2 : 0 ≤ Quaternion.normSq x.2 := Quaternion.normSq_nonneg
    refine lt_of_le_of_ne (add_nonneg h1 h2) fun h => hx ?_
    have h3 : Quaternion.normSq x.1 + Quaternion.normSq x.2 = 0 := h.symm
    exact Octonion.ext (Quaternion.normSq_eq_zero.1 (by linarith))
      (Quaternion.normSq_eq_zero.1 (by linarith))
  · rw [hQ, hQ, hQ, e, e, e]
    simp
    ring

end Thousand.Algebra2Hurwitz
