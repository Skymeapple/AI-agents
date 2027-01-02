import Mathlib.RingTheory.Noetherian.Basic
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.Algebra.Module.Opposite
import Mathlib.Tactic

/-! # Levitzky's theorem -/

namespace Thousand.Algebra2Levitzky

variable {R : Type*} [Ring R]

/-- `S` is nilpotent: for some `n` every product of `n` elements of `S` is `0`. For an ideal `I` this
is `I ^ n = 0`. -/
def Nilpotent (S : Set R) : Prop := ∃ n : ℕ, ∀ l : List R, l.length = n → (∀ x ∈ l, x ∈ S) → l.prod = 0

theorem Nilpotent.mono {S T : Set R} (hT : Nilpotent T) (h : S ⊆ T) : Nilpotent S :=
  hT.imp fun _ hn l hl hS => hn l hl fun x hx => h (hS x hx)

/-- If products of two elements of `S` lie in the nilpotent set `T`, then `S` is nilpotent. -/
theorem Nilpotent.of_mul {S T : Set R} (hT : Nilpotent T) (h : ∀ x ∈ S, ∀ y ∈ S, x * y ∈ T) :
    Nilpotent S := by
  obtain ⟨n, hn⟩ := hT
  have key (k : ℕ) : ∀ l : List R, l.length = 2 * k → (∀ x ∈ l, x ∈ S) →
      ∃ l' : List R, l'.length = k ∧ (∀ x ∈ l', x ∈ T) ∧ l'.prod = l.prod := by
    induction k with
    | zero => intro l hl _; exact ⟨[], rfl, by simp, by rw [List.length_eq_zero_iff.1 hl]⟩
    | succ k ih =>
      intro l hl hS
      match l, hl, hS with
      | a :: b :: l, hl, hS =>
        obtain ⟨l', h1, h2, h3⟩ := ih l (by simp at hl; omega) fun x hx => hS x (by simp [hx])
        refine ⟨(a * b) :: l', by simp [h1], ?_, by simp [h3, mul_assoc]⟩
        intro x hx
        rcases List.mem_cons.1 hx with rfl | hx
        · exact h a (hS a (by simp)) b (hS b (by simp))
        · exact h2 x hx
  refine ⟨2 * n, fun l hl hS => ?_⟩
  obtain ⟨l', h1, h2, h3⟩ := key n l hl hS
  rw [← h3, hn l' h1 h2]

/-- If `N` is a nilpotent two-sided ideal and `a R a ⊆ N`, then `a` lies in a nilpotent two-sided ideal
that contains `N`. -/
theorem exists_larger {N : Ideal R} (hN : ∀ x ∈ N, ∀ r, x * r ∈ N) (hnil : Nilpotent (N : Set R)) {a : R}
    (ha : ∀ x, a * x * a ∈ N) :
    ∃ M : Ideal R, N ≤ M ∧ a ∈ M ∧ (∀ x ∈ M, ∀ r, x * r ∈ M) ∧ Nilpotent (M : Set R) := by
  let S : Set R := {y | y ∈ N ∨ ∃ t, y = a * t}
  have hS (y : R) (hy : y ∈ S) (r : R) : y * r ∈ S := by
    rcases hy with hy | ⟨t, rfl⟩
    · exact .inl (hN y hy r)
    · exact .inr ⟨t * r, mul_assoc _ _ _⟩
  have hM : ∀ x ∈ Ideal.span S, ∀ r, x * r ∈ Ideal.span S := by
    intro x hx r
    induction hx using Submodule.span_induction with
    | mem x hx => exact Ideal.subset_span (hS x hx r)
    | zero => simp
    | add x y _ _ h1 h2 => rw [add_mul]; exact add_mem h1 h2
    | smul c x _ h => rw [smul_eq_mul, mul_assoc]; exact Ideal.mul_mem_left _ c h
  have h1 : ∀ s ∈ S, ∀ y ∈ Ideal.span S, y * s ∈ N := by
    intro s hs y hy
    induction hy using Submodule.span_induction with
    | mem y hy =>
      rcases hs with hs | ⟨t, rfl⟩
      · exact N.mul_mem_left y hs
      · rcases hy with hy | ⟨u, rfl⟩
        · exact hN y hy _
        · rw [← mul_assoc]; exact hN _ (ha u) t
    | zero => simp
    | add x y _ _ h1 h2 => rw [add_mul]; exact add_mem h1 h2
    | smul c x _ h => rw [smul_eq_mul, mul_assoc]; exact N.mul_mem_left c h
  refine ⟨Ideal.span S, fun x hx => Ideal.subset_span (.inl hx),
    Ideal.subset_span (.inr ⟨1, (mul_one a).symm⟩), hM, hnil.of_mul fun x hx y hy => ?_⟩
  induction hy using Submodule.span_induction generalizing x with
  | mem y hy => exact h1 y hy x hx
  | zero => simp
  | add y z _ _ h1 h2 => rw [mul_add]; exact add_mem (h1 x hx) (h2 x hx)
  | smul c y _ h => rw [smul_eq_mul, ← mul_assoc]; exact h _ (hM x hx c)

/-- In a left Noetherian ring there is a nilpotent two-sided ideal that contains every element `a` for
which the right ideal `a R` is nil. -/
theorem exists_radical (R : Type*) [Ring R] [IsNoetherianRing R] :
    ∃ N : Ideal R, Nilpotent (N : Set R) ∧ ∀ a : R, (∀ x, IsNilpotent (a * x)) → a ∈ N := by
  obtain ⟨N, ⟨hN, hnil⟩, hmax⟩ := WellFounded.has_min
    (wellFounded_gt (α := Ideal R)) {N | (∀ x ∈ N, ∀ r, x * r ∈ N) ∧ Nilpotent (N : Set R)}
    ⟨⊥, by simp +contextual, 1, fun l hl h => by
      obtain ⟨x, rfl⟩ := List.length_eq_one_iff.1 hl
      simpa using h⟩
  refine ⟨N, hnil, ?_⟩
  by_contra! hcon
  obtain ⟨c, hc, hcN⟩ := hcon
  -- the left annihilator of `a` modulo `N`
  let ann (a : R) : Ideal R := Submodule.comap (LinearMap.toSpanSingleton R R a) N
  have mem_ann (a r : R) : r ∈ ann a ↔ r * a ∈ N := Iff.rfl
  obtain ⟨_, ⟨a, ⟨ha, haN⟩, rfl⟩, hamax⟩ := WellFounded.has_min (wellFounded_gt (α := Ideal R))
    (ann '' {a | (∀ x, IsNilpotent (a * x)) ∧ a ∉ N}) ⟨_, c, ⟨hc, hcN⟩, rfl⟩
  have key (x : R) : a * x * a ∈ N := by
    classical
    have hex : ∃ k, (a * x) ^ k ∈ N := by
      obtain ⟨k, hk⟩ := ha x
      exact ⟨k, by rw [hk]; exact N.zero_mem⟩
    have hk := Nat.find_spec hex
    have hmin := fun m => Nat.find_min hex (m := m)
    generalize Nat.find hex = k at *
    match k with
    | 0 => exact absurd (by simpa using hN _ hk a) haN
    | 1 => exact hN _ (by simpa using hk) a
    | k + 2 =>
      have hb : (a * x) ^ (k + 1) ∉ N := hmin _ (by omega)
      have hle : ann a ≤ ann ((a * x) ^ (k + 1)) := fun r hr => by
        rw [mem_ann, pow_succ', ← mul_assoc, ← mul_assoc]
        exact hN _ (hN _ hr _) _
      have hnb : ∀ y, IsNilpotent ((a * x) ^ (k + 1) * y) := fun y => by
        rw [pow_succ', mul_assoc, mul_assoc]; exact ha _
      have heq : ann a = ann ((a * x) ^ (k + 1)) := by
        by_contra hne
        exact hamax _ ⟨_, ⟨hnb, hb⟩, rfl⟩ (lt_of_le_of_ne hle hne)
      rw [← mem_ann, heq, mem_ann, ← pow_succ']
      exact hk
  obtain ⟨M, h1, h2, h3, h4⟩ := exists_larger hN hnil key
  exact hmax M ⟨h3, h4⟩ (lt_of_le_of_ne h1 fun h => haN (h ▸ h2))

/-- Q6535741, **Levitzky's theorem**: in a left Noetherian ring every nil left ideal is nilpotent. -/
theorem levitzky_left [IsNoetherianRing R] (I : Ideal R) (hI : ∀ x ∈ I, IsNilpotent x) :
    Nilpotent (I : Set R) := by
  obtain ⟨N, hN, h⟩ := exists_radical R
  refine hN.mono fun a ha => h a fun x => ?_
  obtain ⟨n, hn⟩ := hI (x * a) (I.mul_mem_left x ha)
  refine ⟨n + 1, ?_⟩
  have e (m : ℕ) : (a * x) ^ (m + 1) = a * (x * a) ^ m * x := by
    induction m with
    | zero => simp
    | succ m ih => rw [pow_succ, ih, pow_succ]; noncomm_ring
  rw [e, hn]; simp

/-- Q6535741, **Levitzky's theorem**: in a left Noetherian ring every nil right ideal is nilpotent. -/
theorem levitzky_right [IsNoetherianRing R] (I : Submodule Rᵐᵒᵖ R) (hI : ∀ x ∈ I, IsNilpotent x) :
    Nilpotent (I : Set R) := by
  obtain ⟨N, hN, h⟩ := exists_radical R
  exact hN.mono fun a ha => h a fun x => hI _ (I.smul_mem (.op x) ha)

theorem Nilpotent.unop {S : Set Rᵐᵒᵖ} (h : Nilpotent S) : Nilpotent (MulOpposite.unop '' S) := by
  obtain ⟨n, hn⟩ := h
  refine ⟨n, fun l hl hS => ?_⟩
  have := hn (l.map MulOpposite.op).reverse (by simpa using hl) (by
    simp only [List.mem_reverse, List.mem_map]
    rintro _ ⟨x, hx, rfl⟩
    obtain ⟨y, hy, rfl⟩ := hS x hx
    exact hy)
  rw [← MulOpposite.op_list_prod] at this
  simpa using this

/-- Q6535741, **Levitzky's theorem** for right Noetherian rings, as it is usually stated: every nil
one-sided ideal (a subgroup `I` of `R` with `I R ⊆ I` or `R I ⊆ I`) is nilpotent. -/
theorem levitzky [IsNoetherianRing Rᵐᵒᵖ] (I : AddSubgroup R)
    (hside : (∀ x ∈ I, ∀ r, x * r ∈ I) ∨ ∀ x ∈ I, ∀ r, r * x ∈ I) (hI : ∀ x ∈ I, IsNilpotent x) :
    Nilpotent (I : Set R) := by
  obtain ⟨N, hN, h⟩ := exists_radical Rᵐᵒᵖ
  refine hN.unop.mono fun a ha => ⟨.op a, h _ fun x => ?_, rfl⟩
  have hnil : IsNilpotent (x.unop * a) := by
    rcases hside with hs | hs
    · obtain ⟨n, hn⟩ := hI _ (hs a ha x.unop)
      refine ⟨n + 1, ?_⟩
      have e (m : ℕ) : (x.unop * a) ^ (m + 1) = x.unop * (a * x.unop) ^ m * a := by
        induction m with
        | zero => simp
        | succ m ih => rw [pow_succ, ih, pow_succ]; noncomm_ring
      rw [e, hn]; simp
    · exact hI _ (hs a ha _)
  obtain ⟨n, hn⟩ := hnil
  exact ⟨n, MulOpposite.unop_injective (by simpa using hn)⟩

end Thousand.Algebra2Levitzky
