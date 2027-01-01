import Mathlib.Data.Set.Insert
import Mathlib.Tactic

/-! # Glivenko's theorem on double negation -/

open Set

namespace Thousand.Logic2Glivenko

/-- Propositional formulas over the atoms `α`; negation is `φ → ⊥`. -/
inductive Form (α : Type*)
  | atom : α → Form α
  | bot : Form α
  | and : Form α → Form α → Form α
  | or : Form α → Form α → Form α
  | imp : Form α → Form α → Form α

variable {α : Type*}

/-- Negation. -/
abbrev Form.neg (φ : Form α) : Form α := .imp φ .bot

/-- Natural deduction for propositional logic. `Der false Γ φ` is intuitionistic derivability;
`Der true Γ φ` is classical derivability, in which double negations can be eliminated. -/
inductive Der : Bool → Set (Form α) → Form α → Prop
  | hyp {c Γ φ} : φ ∈ Γ → Der c Γ φ
  | botE {c Γ φ} : Der c Γ .bot → Der c Γ φ
  | andI {c Γ φ ψ} : Der c Γ φ → Der c Γ ψ → Der c Γ (.and φ ψ)
  | andE₁ {c Γ φ ψ} : Der c Γ (.and φ ψ) → Der c Γ φ
  | andE₂ {c Γ φ ψ} : Der c Γ (.and φ ψ) → Der c Γ ψ
  | orI₁ {c Γ φ ψ} : Der c Γ φ → Der c Γ (.or φ ψ)
  | orI₂ {c Γ φ ψ} : Der c Γ ψ → Der c Γ (.or φ ψ)
  | orE {c Γ φ ψ χ} : Der c Γ (.or φ ψ) → Der c (insert φ Γ) χ → Der c (insert ψ Γ) χ → Der c Γ χ
  | impI {c Γ φ ψ} : Der c (insert φ Γ) ψ → Der c Γ (.imp φ ψ)
  | impE {c Γ φ ψ} : Der c Γ (.imp φ ψ) → Der c Γ φ → Der c Γ ψ
  | dne {Γ φ} : Der true Γ φ.neg.neg → Der true Γ φ

/-- Intuitionistic derivability. -/
abbrev Int (Γ : Set (Form α)) (φ : Form α) : Prop := Der false Γ φ

/-- Classical derivability. -/
abbrev Cl (Γ : Set (Form α)) (φ : Form α) : Prop := Der true Γ φ

theorem Der.mono {c : Bool} {Γ : Set (Form α)} {φ : Form α} (h : Der c Γ φ) :
    ∀ {Δ}, Γ ⊆ Δ → Der c Δ φ := by
  induction h with
  | hyp h => exact fun hs => .hyp (hs h)
  | botE _ ih => exact fun hs => .botE (ih hs)
  | andI _ _ h1 h2 => exact fun hs => .andI (h1 hs) (h2 hs)
  | andE₁ _ ih => exact fun hs => .andE₁ (ih hs)
  | andE₂ _ ih => exact fun hs => .andE₂ (ih hs)
  | orI₁ _ ih => exact fun hs => .orI₁ (ih hs)
  | orI₂ _ ih => exact fun hs => .orI₂ (ih hs)
  | orE _ _ _ h1 h2 h3 =>
    exact fun hs => .orE (h1 hs) (h2 (insert_subset_insert hs)) (h3 (insert_subset_insert hs))
  | impI _ ih => exact fun hs => .impI (ih (insert_subset_insert hs))
  | impE _ _ h1 h2 => exact fun hs => .impE (h1 hs) (h2 hs)
  | dne _ ih => exact fun hs => .dne (ih hs)

theorem Der.wk {c : Bool} {Γ : Set (Form α)} {φ ψ : Form α} (h : Der c Γ φ) : Der c (insert ψ Γ) φ :=
  h.mono (subset_insert _ _)

theorem Der.here {c : Bool} {Γ : Set (Form α)} {φ : Form α} : Der c (insert φ Γ) φ :=
  .hyp (mem_insert _ _)

/-- Every intuitionistic derivation is classical. -/
theorem Der.toClassical {c : Bool} {Γ : Set (Form α)} {φ : Form α} (h : Der c Γ φ) : Cl Γ φ := by
  induction h with
  | hyp h => exact .hyp h
  | botE _ ih => exact .botE ih
  | andI _ _ h1 h2 => exact .andI h1 h2
  | andE₁ _ ih => exact .andE₁ ih
  | andE₂ _ ih => exact .andE₂ ih
  | orI₁ _ ih => exact .orI₁ ih
  | orI₂ _ ih => exact .orI₂ ih
  | orE _ _ _ h1 h2 h3 => exact .orE h1 h2 h3
  | impI _ ih => exact .impI ih
  | impE _ _ h1 h2 => exact .impE h1 h2
  | dne _ ih => exact .dne ih

theorem Der.nn {c : Bool} {Γ : Set (Form α)} {φ : Form α} (h : Der c Γ φ) : Der c Γ φ.neg.neg :=
  .impI (.impE .here h.wk)

/-- To prove `¬¬ψ` from `¬¬φ` it suffices to prove it from `φ`. -/
theorem Der.nnBind {c : Bool} {Γ : Set (Form α)} {φ ψ : Form α} (h : Der c Γ φ.neg.neg)
    (h2 : Der c (insert φ Γ) ψ.neg.neg) : Der c Γ ψ.neg.neg := by
  refine .impI (.impE h.wk (.impI (.impE (φ := ψ.neg) ?_ (.wk .here))))
  exact h2.mono (insert_subset_insert (subset_insert _ _))

theorem nn_of_classical {c : Bool} {Γ : Set (Form α)} {φ : Form α} (h : Der c Γ φ) :
    Int Γ φ.neg.neg := by
  induction h with
  | hyp h => exact (Der.hyp h).nn
  | botE _ ih => exact ih.nnBind (.nn (.botE .here))
  | andI _ _ h1 h2 => exact h1.nnBind (h2.wk.nnBind (.nn (.andI (.wk .here) .here)))
  | andE₁ _ ih => exact ih.nnBind (.nn (.andE₁ .here))
  | andE₂ _ ih => exact ih.nnBind (.nn (.andE₂ .here))
  | orI₁ _ ih => exact ih.nnBind (.nn (.orI₁ .here))
  | orI₂ _ ih => exact ih.nnBind (.nn (.orI₂ .here))
  | orE _ _ _ h1 h2 h3 =>
    exact h1.nnBind (.orE .here (h2.mono (insert_subset_insert (subset_insert _ _)))
      (h3.mono (insert_subset_insert (subset_insert _ _))))
  | @impI _ Γ φ ψ _ ih =>
    -- from `¬(φ → ψ)` follow `¬¬φ` and `¬ψ`
    refine .impI (.impE .here (.impI (.botE (.impE (φ := ψ.neg) ?_ ?_))))
    · exact ih.mono (insert_subset_insert (subset_insert _ _))
    · exact .impI (.impE (φ := φ.imp ψ) (.hyp (by simp)) (.impI (.hyp (by simp))))
  | impE _ _ h1 h2 => exact h1.nnBind (h2.wk.nnBind (.nn (.impE (.wk .here) .here)))
  | dne _ ih =>
    exact .impI (.impE ih.wk (.impI (.impE .here (.wk .here))))

/-- Q5299605, **Glivenko's theorem**: a propositional formula `φ` can be derived from `Γ` in classical
logic if and only if its double negation `¬¬φ` can be derived from `Γ` in intuitionistic logic. -/
theorem glivenko (Γ : Set (Form α)) (φ : Form α) : Cl Γ φ ↔ Int Γ φ.neg.neg :=
  ⟨nn_of_classical, fun h => .dne h.toClassical⟩

/-- Q5299605, **Glivenko's theorem** for negated formulas: classical and intuitionistic propositional logic
derive the same negations. -/
theorem glivenko_neg (Γ : Set (Form α)) (φ : Form α) : Cl Γ φ.neg ↔ Int Γ φ.neg := by
  refine ⟨fun h => ?_, Der.toClassical⟩
  exact .impI (.impE (nn_of_classical h).wk (.nn .here))

end Thousand.Logic2Glivenko
