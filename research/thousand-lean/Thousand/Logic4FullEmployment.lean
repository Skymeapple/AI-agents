import Mathlib.Computability.Halting
import Mathlib.Tactic

/-! # The full employment theorem for compiler writers -/

open Nat.Partrec

namespace Thousand.Logic4FullEmployment

/-- The size of a program: the number of its instructions. -/
def size : Code → ℕ
  | .zero => 1
  | .succ => 1
  | .left => 1
  | .right => 1
  | .pair a b => size a + size b + 1
  | .comp a b => size a + size b + 1
  | .prec a b => size a + size b + 1
  | .rfind' a => size a + 1

/-- There are only finitely many programs of a given size. -/
theorem finite_size_le (n : ℕ) : {c | size c ≤ n}.Finite := by
  induction n with
  | zero => refine Set.Finite.subset Set.finite_empty fun c hc => ?_; cases c <;> simp [size] at hc
  | succ n ih =>
    refine (((((Set.toFinite {Code.zero, Code.succ, Code.left, Code.right}).union (ih.image2 Code.pair ih)).union
      (ih.image2 Code.comp ih)).union (ih.image2 Code.prec ih)).union (ih.image Code.rfind')).subset fun c hc => ?_
    have h : size c ≤ n + 1 := hc
    cases c with
    | zero => simp
    | succ => simp
    | left => simp
    | right => simp
    | pair a b => simp only [size] at h; exact .inl (.inl (.inl (.inr ⟨a, show size a ≤ n by omega, b, show size b ≤ n by omega, rfl⟩)))
    | comp a b => simp only [size] at h; exact .inl (.inl (.inr ⟨a, show size a ≤ n by omega, b, show size b ≤ n by omega, rfl⟩))
    | prec a b => simp only [size] at h; exact .inl (.inr ⟨a, show size a ≤ n by omega, b, show size b ≤ n by omega, rfl⟩)
    | rfind' a => simp only [size] at h; exact .inr ⟨a, show size a ≤ n by omega, rfl⟩

/-- Q5508180, **full employment theorem** (for the writers of compilers), general form: let the size of programs be measured
by any function for which only finitely many programs have a given size. Then there is no computable function that turns
every program into an equivalent program of the smallest possible size. -/
theorem full_employment_of_finite (s : Code → ℕ) (hs : ∀ n, {c | s c = n}.Finite) :
    ¬ ∃ opt : Code → Code, Computable opt ∧ ∀ c, (opt c).eval = c.eval ∧ ∀ c' : Code, c'.eval = c.eval → s (opt c) ≤ s c' := by
  classical
  rintro ⟨opt, hopt, h⟩
  obtain ⟨c₀, hc₀⟩ := Code.exists_code.1 Nat.Partrec.none
  -- `c` never halts iff its optimised version is one of the finitely many smallest programs that never halt
  have hfin : {c | s c = s (opt c₀) ∧ c.eval = c₀.eval}.Finite := (hs _).subset fun c hc => hc.1
  have hd : ComputablePred fun c : Code => c.eval ∈ ({fun _ => Part.none} : Set (ℕ →. ℕ)) := by
    have h1 : PrimrecPred fun c : Code => c ∈ hfin.toFinset.toList :=
      ((PrimrecRel.exists_mem_list (R := fun a b : Code => a = b) Primrec.eq).comp
        (Primrec.const hfin.toFinset.toList) Primrec.id).of_eq fun c => by simp
    have h2 : ComputablePred fun c : Code => opt c ∈ hfin.toFinset.toList := ⟨inferInstance, h1.decide.to_comp.comp hopt⟩
    refine h2.of_eq fun c => ?_
    rw [Finset.mem_toList, Set.Finite.mem_toFinset]
    change _ ↔ c.eval = fun _ => Part.none
    constructor
    · intro hc
      rw [← (h c).1, hc.2, hc₀]
    · intro hc
      have h2 : c.eval = c₀.eval := by rw [hc₀]; exact hc
      exact ⟨le_antisymm ((h c).2 _ ((h c₀).1.trans h2.symm)) ((h c₀).2 _ ((h c).1.trans h2)), (h c).1.trans h2⟩
  have := ComputablePred.rice _ hd Nat.Partrec.none Nat.Partrec.zero rfl
  have h3 := congrFun (Set.mem_singleton_iff.1 this) 0
  exact Part.some_ne_none _ h3

/-- Q5508180, **full employment theorem**: there is no compiler that replaces every program by an equivalent program with
the smallest possible number of instructions. -/
theorem full_employment :
    ¬ ∃ opt : Code → Code, Computable opt ∧ ∀ c, (opt c).eval = c.eval ∧ ∀ c' : Code, c'.eval = c.eval → size (opt c) ≤ size c' :=
  full_employment_of_finite size fun n => (finite_size_le n).subset fun _ h => le_of_eq h

end Thousand.Logic4FullEmployment
