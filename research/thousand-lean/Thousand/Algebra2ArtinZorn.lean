import Mathlib.RingTheory.LittleWedderburn
import Mathlib.RingTheory.IntegralDomain
import Mathlib.GroupTheory.SpecificGroups.Cyclic
import Mathlib.Algebra.Ring.Associator
import Mathlib.Algebra.Ring.Subring.Basic
import Mathlib.Tactic

/-! # The Artin–Zorn theorem

First Artin's theorem is proved: two elements of an alternative ring generate an associative subring. The
proof uses the function of Kleinfeld `f w x y z = [w x, y, z] - x [w, y, z] - [x, y, z] w`, which is
alternating. -/

namespace Thousand.Algebra2ArtinZorn

variable {A : Type*} [NonAssocRing A]

/-- A ring, not assumed to be associative, is **alternative** if `(x x) y = x (x y)` and
`(y x) x = y (x x)`. -/
def Alternative (A : Type*) [NonAssocRing A] : Prop :=
  (∀ x y : A, x * x * y = x * (x * y)) ∧ ∀ x y : A, y * x * x = y * (x * x)

/-- The associator. -/
def as (x y z : A) : A := x * y * z - x * (y * z)

theorem as_add₁ (x x' y z : A) : as (x + x') y z = as x y z + as x' y z := by
  simp only [as, add_mul]; abel
theorem as_add₂ (x y y' z : A) : as x (y + y') z = as x y z + as x y' z := by
  simp only [as, add_mul, mul_add]; abel
theorem as_add₃ (x y z z' : A) : as x y (z + z') = as x y z + as x y z' := by
  simp only [as, mul_add]; abel

section alternative

variable (hA : Alternative A)
include hA

theorem as_self₁ (x z : A) : as x x z = 0 := sub_eq_zero.2 (hA.1 x z)
theorem as_self₂ (x z : A) : as z x x = 0 := sub_eq_zero.2 (hA.2 x z)

theorem as_swap₁ (x y z : A) : as x y z = -as y x z := by
  have := as_self₁ hA (x + y) z
  rw [as_add₁, as_add₂, as_add₂, as_self₁ hA, as_self₁ hA, zero_add, add_zero] at this
  exact eq_neg_of_add_eq_zero_left this

theorem as_swap₂ (x y z : A) : as x y z = -as x z y := by
  have := as_self₂ hA (y + z) x
  rw [as_add₂, as_add₃, as_add₃, as_self₂ hA, as_self₂ hA, zero_add, add_zero] at this
  exact eq_neg_of_add_eq_zero_left this

theorem as_rot (x y z : A) : as x y z = as y z x := by
  rw [as_swap₁ hA, as_swap₂ hA, neg_neg]

omit hA in
/-- The function of Kleinfeld. -/
def kl (w x y z : A) : A := as (w * x) y z - x * as w y z - as x y z * w

theorem kl_rot (w x y z : A) : kl w x y z = -kl z w x y := by
  -- the identity of Teichmüller, which holds in every ring
  have T (w x y z : A) : as (w * x) y z - as w (x * y) z + as w x (y * z) =
      w * as x y z + as w x y * z := by
    simp only [as, sub_mul, mul_sub]; abel
  have h1 := T w x y z
  have h2 := T x y z w
  rw [as_rot hA w (x * y) z, ← as_rot hA (y * z) w x] at h1
  rw [as_rot hA x (y * z) w, ← as_rot hA (z * w) x y] at h2
  rw [eq_neg_iff_add_eq_zero, kl, kl, as_rot hA w y z, as_rot hA z x y]
  have h3 : as (w * x) y z + as (z * w) x y =
      w * as x y z + as w x y * z + (x * as y z w + as x y z * w) := by
    rw [← h1, ← h2]; abel
  have e : as (w * x) y z - x * as y z w - as x y z * w + (as (z * w) x y - w * as x y z - as w x y * z) =
      as (w * x) y z + as (z * w) x y - (w * as x y z + as w x y * z + (x * as y z w + as x y z * w)) := by
    abel
  rw [e, h3, sub_self]

theorem kl_swap (w x y z : A) : kl w x y z = -kl w x z y := by
  rw [kl, kl, as_swap₂ hA (w * x), as_swap₂ hA w, as_swap₂ hA x, mul_neg, neg_mul]; abel

theorem kl_swap' (w x y z : A) : kl w x y z = -kl w y x z := by
  rw [kl_rot hA w x, kl_swap hA z w, kl_rot hA w y]

theorem kl_self (x y z : A) : kl x y x z = 0 := by
  have h : kl y z x x = 0 := by
    rw [kl, as_self₂ hA, as_self₂ hA, as_self₂ hA, mul_zero, zero_mul, sub_zero, sub_zero]
  rw [kl_rot hA, kl_swap hA, kl_rot hA, h]; simp

/-! ### Artin's theorem -/

omit hA in
/-- The product `g l₁ (g l₂ (g l₃ ⋯))` of a word. -/
def word (g : Bool → A) : List Bool → A
  | [] => 1
  | b :: l => g b * word g l

theorem as_word (g : Bool → A) (n : ℕ) : ∀ p q r : List Bool, p.length + q.length + r.length = n →
    as (word g p) (word g q) (word g r) = 0 := by
  have one₁ (y z : A) : as 1 y z = 0 := by simp [as]
  have one₂ (y z : A) : as y 1 z = 0 := by simp [as]
  have one₃ (y z : A) : as y z 1 = 0 := by simp [as]
  induction n using Nat.strong_induction_on with
  | _ n ihn =>
    suffices key : ∀ s : ℕ, ∀ p q r : List Bool, p.length + q.length + r.length = n →
        p.length * q.length + q.length * r.length + r.length * p.length = s →
        as (word g p) (word g q) (word g r) = 0 from fun p q r h => key _ p q r h rfl
    intro s
    induction s using Nat.strong_induction_on with
    | _ s ihs =>
      -- the case that the first two words start with the same letter and the first one is not longer
      have main : ∀ (x : Bool) (p q r : List Bool), (x :: p).length + (x :: q).length + r.length = n →
          (x :: p).length * (x :: q).length + (x :: q).length * r.length + r.length * (x :: p).length = s →
          p.length ≤ q.length → as (word g (x :: p)) (word g (x :: q)) (word g r) = 0 := by
        intro x p q r hn hs hle
        simp only [List.length_cons] at hn hs
        have ih (p' q' r' : List Bool) (h : p'.length + q'.length + r'.length < n) :
            as (word g p') (word g q') (word g r') = 0 := ihn _ h p' q' r' rfl
        have hx : g x = word g [x] := (mul_one _).symm
        rcases eq_or_ne p [] with rfl | hp
        · have h1 := kl_self hA (g x) (word g q) (word g r)
          rw [kl, as_self₁ hA, mul_zero, sub_zero, hx, ih q [x] r (by simp at hn ⊢; omega), zero_mul,
            sub_zero, ← hx] at h1
          change as (g x * 1) (g x * word g q) (word g r) = 0
          rw [mul_one, as_swap₁ hA, h1, neg_zero]
        · have hp' : 0 < p.length := List.length_pos_iff.2 hp
          have h1 : as (word g (x :: p)) (word g (x :: q)) (word g r) =
              kl (g x) (word g p) (word g (x :: q)) (word g r) := by
            rw [kl, hx, ih [x] (x :: q) r (by simp; omega), ih p (x :: q) r (by simp; omega), mul_zero,
              zero_mul, sub_zero, sub_zero, ← hx]; rfl
          have h2 : as (word g (x :: x :: q)) (word g p) (word g r) =
              kl (g x) (word g (x :: q)) (word g p) (word g r) := by
            rw [kl, hx, ih [x] p r (by simp; omega), ih (x :: q) p r (by simp; omega), mul_zero,
              zero_mul, sub_zero, sub_zero, ← hx]; rfl
          rw [h1, kl_swap' hA, ← h2, ihs _ ?_ (x :: x :: q) p r (by simp; omega) rfl, neg_zero]
          rw [← hs]
          simp only [List.length_cons]
          nlinarith
      have main' : ∀ (x : Bool) (p q r : List Bool), (x :: p).length + (x :: q).length + r.length = n →
          (x :: p).length * (x :: q).length + (x :: q).length * r.length + r.length * (x :: p).length = s →
          as (word g (x :: p)) (word g (x :: q)) (word g r) = 0 := by
        intro x p q r hn hs
        rcases le_total p.length q.length with h | h
        · exact main x p q r hn hs h
        · rw [as_swap₁ hA, main x q p r (by rw [← hn]; ring) (by rw [← hs]; ring) h, neg_zero]
      intro p q r hn hs
      match p, q, r, hn, hs with
      | [], q, r, _, _ => exact one₁ _ _
      | p, [], r, _, _ => exact one₂ _ _
      | p, q, [], _, _ => exact one₃ _ _
      | a :: p, b :: q, c :: r, hn, hs =>
        by_cases hab : a = b
        · subst hab; exact main' a p q _ hn hs
        by_cases hac : a = c
        · subst hac
          rw [as_swap₂ hA, main' a p r (b :: q) (by rw [← hn]; ring) (by rw [← hs]; ring), neg_zero]
        · have hbc : b = c := by cases a <;> cases b <;> cases c <;> simp_all
          subst hbc
          rw [as_rot hA]; exact main' b q r (a :: p) (by rw [← hn]; ring) (by rw [← hs]; ring)

theorem word_append (g : Bool → A) (p q : List Bool) : word g p * word g q = word g (p ++ q) := by
  induction p with
  | nil => exact one_mul _
  | cons b p ih =>
    have h := as_word hA g _ [b] p q rfl
    have hb : word g [b] = g b := mul_one _
    rw [hb, as, sub_eq_zero] at h
    rw [List.cons_append, word, word, ← ih]
    exact h

/-- **Artin's theorem**: two elements of an alternative ring lie in an associative subring. -/
theorem artin (x y : A) : ∃ S : Subring A, x ∈ S ∧ y ∈ S ∧ ∀ a ∈ S, ∀ b ∈ S, ∀ c ∈ S,
    a * b * c = a * (b * c) := by
  let g : Bool → A := fun b => if b then x else y
  let S₀ := AddSubgroup.closure (Set.range (word g))
  have hmul : ∀ a ∈ S₀, ∀ b ∈ S₀, a * b ∈ S₀ := by
    intro a ha b hb
    induction ha, hb using AddSubgroup.closure_induction₂ with
    | mem a b ha hb =>
      obtain ⟨p, rfl⟩ := ha
      obtain ⟨q, rfl⟩ := hb
      rw [word_append hA]
      exact AddSubgroup.subset_closure ⟨_, rfl⟩
    | zero_left => simp
    | zero_right => simp
    | add_left _ _ _ _ _ _ h1 h2 => rw [add_mul]; exact add_mem h1 h2
    | add_right _ _ _ _ _ _ h1 h2 => rw [mul_add]; exact add_mem h1 h2
    | neg_left _ _ _ _ h => rw [neg_mul]; exact neg_mem h
    | neg_right _ _ _ _ h => rw [mul_neg]; exact neg_mem h
  have hneg₁ (a b c : A) : as (-a) b c = -as a b c := by simp only [as, neg_mul]; abel
  have hneg₂ (a b c : A) : as a (-b) c = -as a b c := by simp only [as, neg_mul, mul_neg]; abel
  have hneg₃ (a b c : A) : as a b (-c) = -as a b c := by simp only [as, mul_neg]; abel
  have hass : ∀ a ∈ S₀, ∀ b ∈ S₀, ∀ c ∈ S₀, as a b c = 0 := by
    intro a ha b hb c hc
    induction ha using AddSubgroup.closure_induction with
    | zero => simp [as]
    | add _ _ _ _ h1 h2 => rw [as_add₁, h1, h2, add_zero]
    | neg _ _ h => rw [hneg₁, h, neg_zero]
    | mem a ha =>
      induction hb using AddSubgroup.closure_induction with
      | zero => simp [as]
      | add _ _ _ _ h1 h2 => rw [as_add₂, h1, h2, add_zero]
      | neg _ _ h => rw [hneg₂, h, neg_zero]
      | mem b hb =>
        induction hc using AddSubgroup.closure_induction with
        | zero => simp [as]
        | add _ _ _ _ h1 h2 => rw [as_add₃, h1, h2, add_zero]
        | neg _ _ h => rw [hneg₃, h, neg_zero]
        | mem c hc =>
          obtain ⟨p, rfl⟩ := ha
          obtain ⟨q, rfl⟩ := hb
          obtain ⟨r, rfl⟩ := hc
          exact as_word hA g _ p q r rfl
  refine ⟨{ S₀ with
    mul_mem' := fun {a b} ha hb => hmul a ha b hb
    one_mem' := AddSubgroup.subset_closure ⟨[], rfl⟩ }, ?_, ?_, fun a ha b hb c hc => ?_⟩
  · exact AddSubgroup.subset_closure ⟨[true], by simp [word, g]⟩
  · exact AddSubgroup.subset_closure ⟨[false], by simp [word, g]⟩
  · exact sub_eq_zero.1 (hass a ha b hb c hc)

end alternative

/-- The powers `a (a (a ⋯))`. -/
def npow (a : A) : ℕ → A
  | 0 => 1
  | k + 1 => a * npow a k

theorem npow_mem {S : Subring A} {a : A} (ha : a ∈ S) (k : ℕ) : npow a k ∈ S := by
  induction k with
  | zero => exact S.one_mem
  | succ k ih => exact S.mul_mem ha ih

/-- The ring structure of an associative subring. -/
@[reducible] def ringOf (S : Subring A) (hS : ∀ a ∈ S, ∀ b ∈ S, ∀ c ∈ S, a * b * c = a * (b * c)) :
    Ring S :=
  { (inferInstance : NonAssocRing S) with
    mul_assoc := fun a b c => Subtype.ext (hS a a.2 b b.2 c c.2) }

/-- Q2558669, **Artin–Zorn theorem**: a finite alternative division ring is a field. Here `A` is a ring with
`1 ≠ 0` that is not assumed to be associative or commutative; it is alternative, and every `a ≠ 0` has a
two-sided inverse. The conclusion is that the multiplication of `A` is associative and commutative. -/
theorem artin_zorn [Finite A] [Nontrivial A] (hA : Alternative A)
    (hinv : ∀ a : A, a ≠ 0 → ∃ b, a * b = 1 ∧ b * a = 1) :
    (∀ a b c : A, a * b * c = a * (b * c)) ∧ ∀ a b : A, a * b = b * a := by
  -- the inverse of `a` is a power of `a`
  have hpow (a : A) (ha : a ≠ 0) : ∃ k, npow a k * a = 1 := by
    obtain ⟨b, hab, hba⟩ := hinv a ha
    obtain ⟨T, haT, hbT, hT⟩ := artin hA a b
    letI := ringOf T hT
    let u : Tˣ := ⟨⟨a, haT⟩, ⟨b, hbT⟩, Subtype.ext hab, Subtype.ext hba⟩
    have hu : (u : T) ^ orderOf u = 1 := by
      rw [← Units.val_pow_eq_pow_val, pow_orderOf_eq_one, Units.val_one]
    have hpos : 0 < orderOf u := orderOf_pos u
    obtain ⟨k, hk⟩ : ∃ k, orderOf u = k + 1 := ⟨orderOf u - 1, by omega⟩
    have hc (k : ℕ) : (((u : T) ^ k : T) : A) = npow a k := by
      induction k with
      | zero => rw [pow_zero]; rfl
      | succ k ih => rw [pow_succ', npow, ← ih]; rfl
    refine ⟨k, ?_⟩
    rw [hk, pow_succ] at hu
    have := congrArg Subtype.val hu
    rw [← hc k]
    exact this
  -- associative subrings are fields
  have hfield (S : Subring A) (hS : ∀ a ∈ S, ∀ b ∈ S, ∀ c ∈ S, a * b * c = a * (b * c)) :
      (∀ a ∈ S, ∀ b ∈ S, a * b = b * a) ∧ ∃ t ∈ S, ∀ a ∈ S, a = 0 ∨ ∃ k, a = npow t k := by
    letI := ringOf S hS
    have hnz : NoZeroDivisors S := ⟨fun {a b} hab => by
      by_contra! h
      obtain ⟨k, hk⟩ := hpow a fun h0 => h.1 (Subtype.ext h0)
      refine h.2 (Subtype.ext ?_)
      have h1 := hS _ (npow_mem a.2 k) a a.2 b b.2
      have h2 : (a : A) * b = 0 := congrArg Subtype.val hab
      rw [hk, one_mul, h2, mul_zero] at h1
      exact h1⟩
    have : Nontrivial S := ⟨⟨0, 1, fun h => zero_ne_one (α := A) (congrArg Subtype.val h)⟩⟩
    have : IsDomain S := NoZeroDivisors.to_isDomain S
    have hF : IsField S := Finite.isDomain_to_isField S
    refine ⟨fun a ha b hb => congrArg Subtype.val (hF.mul_comm ⟨a, ha⟩ ⟨b, hb⟩), ?_⟩
    letI := hF.toField
    obtain ⟨t, ht⟩ := IsCyclic.exists_monoid_generator (α := Sˣ)
    have hc (k : ℕ) : (((t : S) ^ k : S) : A) = npow ((t : S) : A) k := by
      induction k with
      | zero => rw [pow_zero]; rfl
      | succ k ih => rw [pow_succ', npow, ← ih]; rfl
    refine ⟨_, (t : S).2, fun a ha => ?_⟩
    by_cases h0 : a = 0
    · exact .inl h0
    · obtain ⟨k, hk⟩ := ht (Units.mk0 (⟨a, ha⟩ : S) fun h => h0 (congrArg Subtype.val h))
      refine .inr ⟨k, ?_⟩
      rw [← hc]
      exact (congrArg (fun u : Sˣ => ((u : S) : A)) hk).symm
  constructor
  · intro x y z
    obtain ⟨S, hx, hy, hS⟩ := artin hA x y
    obtain ⟨-, t, ht, h⟩ := hfield S hS
    obtain ⟨S', ht', hz, hS'⟩ := artin hA t z
    have hmem (a : A) (ha : a ∈ S) : a ∈ S' := by
      rcases h a ha with rfl | ⟨k, rfl⟩
      · exact S'.zero_mem
      · exact npow_mem ht' k
    exact hS' x (hmem x hx) y (hmem y hy) z hz
  · intro x y
    obtain ⟨S, hx, hy, hS⟩ := artin hA x y
    exact (hfield S hS).1 x hx y hy

end Thousand.Algebra2ArtinZorn
