import Thousand.LogicCompleteness

/-! # The deduction theorem

A Hilbert calculus for first-order logic with equality: logical schemes, modus ponens and generalization. In
contrast to natural deduction, the introduction of an implication is not a rule. -/

open FirstOrder Language Set
open Thousand.LogicCompleteness

universe u v w

namespace Thousand.Logic2Deduction

variable {L : Language.{u, v}} {α : Type w}

/-- `φ₁ → φ₂ → ⋯ → ψ`. -/
def chain {n : ℕ} (l : List (L.BoundedFormula α n)) (ψ : L.BoundedFormula α n) : L.BoundedFormula α n :=
  l.foldr .imp ψ

/-- The logical schemes of the Hilbert calculus. -/
inductive Scheme : ∀ {n : ℕ}, L.BoundedFormula α n → Prop
  | k {n} (φ ψ : L.BoundedFormula α n) : Scheme (φ.imp (ψ.imp φ))
  | s {n} (φ ψ χ : L.BoundedFormula α n) :
      Scheme ((φ.imp (ψ.imp χ)).imp ((φ.imp ψ).imp (φ.imp χ)))
  | dn {n} (φ : L.BoundedFormula α n) : Scheme (((φ.imp .falsum).imp .falsum).imp φ)
  | inst {n} (φ : L.BoundedFormula α (n + 1)) (t : L.Term (α ⊕ Fin n)) :
      Scheme (φ.all.imp (LogicCompleteness.inst φ t))
  | dist {n} (φ : L.BoundedFormula α n) (ψ : L.BoundedFormula α (n + 1)) :
      Scheme (((wk φ).imp ψ).all.imp (φ.imp ψ.all))
  | nonempty {n} : Scheme (n := n) (.imp (.all .falsum) .falsum)
  | refl {n} (t : L.Term (α ⊕ Fin n)) : Scheme (.equal t t)
  | symm {n} (t u : L.Term (α ⊕ Fin n)) : Scheme (.imp (.equal t u) (.equal u t))
  | trans {n} (t u s : L.Term (α ⊕ Fin n)) :
      Scheme (.imp (.equal t u) (.imp (.equal u s) (.equal t s)))
  | func {n l} (f : L.Functions l) (ts us : Fin l → L.Term (α ⊕ Fin n)) :
      Scheme (chain (List.ofFn fun i => .equal (ts i) (us i)) (.equal (.func f ts) (.func f us)))
  | rel {n l} (R : L.Relations l) (ts us : Fin l → L.Term (α ⊕ Fin n)) :
      Scheme (chain (List.ofFn fun i => .equal (ts i) (us i)) (.imp (.rel R ts) (.rel R us)))

/-- **Hilbert calculus**: `Hil Γ φ` says that `φ` can be derived from the assumptions `Γ` and the logical
schemes by modus ponens and generalization. In the generalization rule the variable `x` that is bound
does not occur in the assumptions: these are formulas in the other variables. -/
inductive Hil : ∀ {n : ℕ}, Set (L.BoundedFormula α n) → L.BoundedFormula α n → Prop
  | hyp {n} {Γ : Set (L.BoundedFormula α n)} {φ} : φ ∈ Γ → Hil Γ φ
  | scheme {n} {Γ : Set (L.BoundedFormula α n)} {φ} : Scheme φ → Hil Γ φ
  | mp {n} {Γ : Set (L.BoundedFormula α n)} {φ ψ} : Hil Γ (φ.imp ψ) → Hil Γ φ → Hil Γ ψ
  | gen {n} {Γ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α (n + 1)} :
      Hil (wk '' Γ) φ → Hil Γ φ.all

theorem Hil.mono {n : ℕ} {Γ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α n} (h : Hil Γ φ) :
    ∀ {Δ : Set (L.BoundedFormula α n)}, Γ ⊆ Δ → Hil Δ φ := by
  induction h with
  | hyp h => exact fun hs => .hyp (hs h)
  | scheme h => exact fun _ => .scheme h
  | mp _ _ h1 h2 => exact fun hs => .mp (h1 hs) (h2 hs)
  | gen _ ih => exact fun hs => .gen (ih (image_mono hs))

theorem Hil.weaken {n : ℕ} {Γ : Set (L.BoundedFormula α n)} {ψ : L.BoundedFormula α n}
    (φ : L.BoundedFormula α n) (h : Hil Γ ψ) : Hil Γ (φ.imp ψ) := .mp (.scheme (.k ψ φ)) h

theorem Hil.self {n : ℕ} {Γ : Set (L.BoundedFormula α n)} (φ : L.BoundedFormula α n) :
    Hil Γ (φ.imp φ) :=
  .mp (.mp (.scheme (.s φ (φ.imp φ) φ)) (.scheme (.k _ _))) (.scheme (.k _ _))

theorem deduction_aux {n : ℕ} {Δ : Set (L.BoundedFormula α n)} {ψ : L.BoundedFormula α n}
    (h : Hil Δ ψ) : ∀ {Γ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α n},
      Δ = insert φ Γ → Hil Γ (φ.imp ψ) := by
  induction h with
  | hyp h =>
    rintro Γ φ rfl
    rcases h with rfl | h
    · exact .self _
    · exact .weaken _ (.hyp h)
  | scheme h => exact fun _ => .weaken _ (.scheme h)
  | mp _ _ h1 h2 => exact fun he => .mp (.mp (.scheme (.s _ _ _)) (h1 he)) (h2 he)
  | gen _ ih =>
    rintro Γ φ rfl
    exact .mp (.scheme (.dist _ _)) (.gen (ih (image_insert_eq ..)))

/-- Q1182249, **Deduction theorem** for the Hilbert calculus of first-order logic with equality: `φ → ψ`
can be derived from `Γ` if and only if `ψ` can be derived from `Γ` together with `φ`. -/
theorem deduction {n : ℕ} {Γ : Set (L.BoundedFormula α n)} {φ ψ : L.BoundedFormula α n} :
    Hil (insert φ Γ) ψ ↔ Hil Γ (φ.imp ψ) :=
  ⟨fun h => deduction_aux h rfl, fun h => .mp (h.mono (subset_insert _ _)) (.hyp (mem_insert _ _))⟩

/-! ### The Hilbert calculus proves the same formulas as natural deduction -/

theorem Hil.chain {n : ℕ} {Γ : Set (L.BoundedFormula α n)} {ψ : L.BoundedFormula α n}
    (l : List (L.BoundedFormula α n)) (h : Hil Γ (chain l ψ)) (hl : ∀ φ ∈ l, Hil Γ φ) : Hil Γ ψ := by
  induction l with
  | nil => exact h
  | cons a l ih => exact ih (.mp h (hl a (by simp))) fun φ hφ => hl φ (by simp [hφ])

theorem prov_chain {n : ℕ} {ψ : L.BoundedFormula α n} (l : List (L.BoundedFormula α n)) :
    ∀ {Γ : Set (L.BoundedFormula α n)}, (∀ Δ, Γ ⊆ Δ → (∀ φ ∈ l, Prov Δ φ) → Prov Δ ψ) →
      Prov Γ (chain l ψ) := by
  induction l with
  | nil => exact fun h => h _ subset_rfl (by simp)
  | cons a l ih =>
    intro Γ h
    refine .impI (ih fun Δ hΔ hl => h Δ ((subset_insert _ _).trans hΔ) ?_)
    intro φ hφ
    rcases List.mem_cons.1 hφ with rfl | hφ
    · exact .hyp (hΔ (mem_insert _ _))
    · exact hl φ hφ

theorem inst_wk_last {n : ℕ} (φ : L.BoundedFormula α (n + 1)) :
    inst (sub φ _ (up (wkv n))) (.var (.inr (Fin.last n))) = φ := by
  rw [inst_up]
  conv_rhs => rw [← sub_var φ]
  congr 1
  funext x
  rcases x with a | i
  · rfl
  · refine Fin.lastCases ?_ (fun i => ?_) i <;> simp [LogicCompleteness.ext, wkv]

theorem prov_of_scheme {n : ℕ} {φ : L.BoundedFormula α n} (h : Scheme φ) :
    ∀ Γ : Set (L.BoundedFormula α n), Prov Γ φ := by
  cases h with
  | k φ ψ => exact fun Γ => .impI (.impI (.hyp (by simp)))
  | s φ ψ χ =>
    exact fun Γ => .impI (.impI (.impI (.impE (φ := ψ) (.impE (φ := φ) (.hyp (by simp)) (.hyp (by simp)))
      (.impE (φ := φ) (.hyp (by simp)) (.hyp (by simp))))))
  | dn φ => exact fun Γ => .impI (.raa (.impE (φ := φ.imp .falsum) (.hyp (by simp)) (.hyp (by simp))))
  | inst φ t => exact fun Γ => .impI (.allE t (.hyp (mem_insert _ _)))
  | dist φ ψ =>
    intro Γ
    refine .impI (.impI (.allI ?_))
    have h1 : Prov (wk '' insert φ (insert ((wk φ).imp ψ).all Γ)) ((wk φ).imp ψ) := by
      have h2 : Prov (wk '' insert φ (insert ((wk φ).imp ψ).all Γ))
          (.all (sub ((wk φ).imp ψ) _ (up (wkv _)))) :=
        .hyp ⟨((wk φ).imp ψ).all, by simp, rfl⟩
      have h3 := Prov.allE (.var (.inr (Fin.last _))) h2
      rwa [inst_wk_last] at h3
    exact .impE h1 (.hyp ⟨φ, by simp, rfl⟩)
  | nonempty => exact fun _ => .nonempty
  | refl t => exact fun _ => .refl t
  | symm t u => exact fun _ => .impI (.symm (.hyp (mem_insert _ _)))
  | trans t u s => exact fun _ => .impI (.impI (.trans (u := u) (.hyp (by simp)) (.hyp (by simp))))
  | func f ts us =>
    exact fun Γ => prov_chain _ fun Δ _ h => .func f fun i => h _ (List.mem_ofFn.2 ⟨i, rfl⟩)
  | rel R ts us =>
    refine fun Γ => prov_chain _ fun Δ _ h => .impI (.rel R (ts := ts) (fun i => ?_) (.hyp (by simp)))
    exact (h _ (List.mem_ofFn.2 ⟨i, rfl⟩)).mono (subset_insert _ _)

/-- The Hilbert calculus and natural deduction derive the same formulas from the same assumptions; so the
Hilbert calculus is sound and complete too. -/
theorem hil_iff_prov {n : ℕ} {Γ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α n} :
    Hil Γ φ ↔ Prov Γ φ := by
  constructor
  · intro h
    induction h with
    | hyp h => exact .hyp h
    | scheme h => exact prov_of_scheme h _
    | mp _ _ h1 h2 => exact .impE h1 h2
    | gen _ ih => exact .allI ih
  · intro h
    induction h with
    | hyp h => exact .hyp h
    | impI _ ih => exact deduction.1 ih
    | impE _ _ h1 h2 => exact .mp h1 h2
    | raa _ ih => exact .mp (.scheme (.dn _)) (deduction.1 ih)
    | allI _ ih => exact .gen ih
    | allE t _ ih => exact .mp (.scheme (.inst _ t)) ih
    | nonempty => exact .scheme .nonempty
    | refl t => exact .scheme (.refl t)
    | symm _ ih => exact .mp (.scheme (.symm _ _)) ih
    | trans _ _ h1 h2 => exact .mp (.mp (.scheme (.trans _ _ _)) h1) h2
    | func f _ ih =>
      refine Hil.chain _ (.scheme (.func f _ _)) fun φ hφ => ?_
      obtain ⟨i, rfl⟩ := List.mem_ofFn.1 hφ
      exact ih i
    | rel R _ _ h1 h2 =>
      refine .mp (Hil.chain _ (.scheme (.rel R _ _)) fun φ hφ => ?_) h2
      obtain ⟨i, rfl⟩ := List.mem_ofFn.1 hφ
      exact h1 i

end Thousand.Logic2Deduction
