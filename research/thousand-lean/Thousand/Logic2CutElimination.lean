import Thousand.LogicCompleteness

/-! # Cut elimination (Gentzen's Hauptsatz)

`LK` is Gentzen's sequent calculus for classical first-order logic with its structural rules, on the
formulas of Mathlib, whose primitive connectives are `⊥`, `→` and `∀`. The symbol `=` is treated as any
other relation symbol: as in Gentzen's calculus there are no rules for it. A cut-free derivation is
found by way of the calculus `G` on sets of formulas, in which all rules keep their principal formula. -/

open FirstOrder Language Set
open Thousand.LogicCompleteness (sub wk inst wkv up ext sub_sub sub_wk sub_inst inst_up wkv_ext sub_var)

universe u v w

namespace Thousand.Logic2CutElimination

variable {L : Language.{u, v}} {α : Type w}

/-- **Gentzen's calculus `LK`**. `LK c Γ Δ` says that the sequent `Γ ⊢ Δ` of lists of formulas is
derivable; the cut rule is allowed if `c = true`, so `LK false` is the calculus without cut. The
variables of a formula are indexed by `α ⊕ Fin n`; the new variable of the rule `allR` is the last
one of `n + 1` variables. -/
inductive LK (c : Bool) : ∀ {n : ℕ}, List (L.BoundedFormula α n) → List (L.BoundedFormula α n) → Prop
  /-- initial sequents -/
  | init {n} (φ : L.BoundedFormula α n) : LK c [φ] [φ]
  /-- the rule for `⊥` -/
  | botL {n} : LK c (n := n) [.falsum] []
  /-- weakening -/
  | weakL {n} {Γ Δ : List (L.BoundedFormula α n)} (φ) : LK c Γ Δ → LK c (φ :: Γ) Δ
  | weakR {n} {Γ Δ : List (L.BoundedFormula α n)} (φ) : LK c Γ Δ → LK c Γ (φ :: Δ)
  /-- contraction -/
  | contrL {n} {Γ Δ : List (L.BoundedFormula α n)} {φ} : LK c (φ :: φ :: Γ) Δ → LK c (φ :: Γ) Δ
  | contrR {n} {Γ Δ : List (L.BoundedFormula α n)} {φ} : LK c Γ (φ :: φ :: Δ) → LK c Γ (φ :: Δ)
  /-- exchange -/
  | exL {n} {Γ Γ' Δ : List (L.BoundedFormula α n)} : Γ.Perm Γ' → LK c Γ Δ → LK c Γ' Δ
  | exR {n} {Γ Δ Δ' : List (L.BoundedFormula α n)} : Δ.Perm Δ' → LK c Γ Δ → LK c Γ Δ'
  /-- implication -/
  | impL {n} {Γ Δ Γ' Δ' : List (L.BoundedFormula α n)} {φ ψ} :
      LK c Γ (φ :: Δ) → LK c (ψ :: Γ') Δ' → LK c (φ.imp ψ :: (Γ ++ Γ')) (Δ ++ Δ')
  | impR {n} {Γ Δ : List (L.BoundedFormula α n)} {φ ψ} :
      LK c (φ :: Γ) (ψ :: Δ) → LK c Γ (φ.imp ψ :: Δ)
  /-- the universal quantifier -/
  | allL {n} {Γ Δ : List (L.BoundedFormula α n)} {φ : L.BoundedFormula α (n + 1)}
      (t : L.Term (α ⊕ Fin n)) : LK c (inst φ t :: Γ) Δ → LK c (φ.all :: Γ) Δ
  | allR {n} {Γ Δ : List (L.BoundedFormula α n)} {φ : L.BoundedFormula α (n + 1)} :
      LK c (Γ.map wk) (φ :: Δ.map wk) → LK c Γ (φ.all :: Δ)
  /-- cut -/
  | cut {n} {Γ Δ Γ' Δ' : List (L.BoundedFormula α n)} (φ) : c = true →
      LK c Γ (φ :: Δ) → LK c (φ :: Γ') Δ' → LK c (Γ ++ Γ') (Δ ++ Δ')

/-- The cut-free calculus on sets of formulas with cumulative rules. -/
inductive G : ∀ {n : ℕ}, Set (L.BoundedFormula α n) → Set (L.BoundedFormula α n) → Prop
  | init {n} {Γ Δ : Set (L.BoundedFormula α n)} {φ} : φ ∈ Γ → φ ∈ Δ → G Γ Δ
  | botL {n} {Γ Δ : Set (L.BoundedFormula α n)} : .falsum ∈ Γ → G Γ Δ
  | impL {n} {Γ Δ : Set (L.BoundedFormula α n)} {φ ψ} : φ.imp ψ ∈ Γ →
      G Γ (insert φ Δ) → G (insert ψ Γ) Δ → G Γ Δ
  | impR {n} {Γ Δ : Set (L.BoundedFormula α n)} {φ ψ} : φ.imp ψ ∈ Δ →
      G (insert φ Γ) (insert ψ Δ) → G Γ Δ
  | allL {n} {Γ Δ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α (n + 1)}
      (t : L.Term (α ⊕ Fin n)) : φ.all ∈ Γ → G (insert (inst φ t) Γ) Δ → G Γ Δ
  | allR {n} {Γ Δ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α (n + 1)} : φ.all ∈ Δ →
      G (wk '' Γ) (insert φ (wk '' Δ)) → G Γ Δ

theorem G.mono {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} (h : G Γ Δ) :
    ∀ {Γ' Δ' : Set (L.BoundedFormula α n)}, Γ ⊆ Γ' → Δ ⊆ Δ' → G Γ' Δ' := by
  induction h with
  | init h1 h2 => exact fun hs hs' => .init (hs h1) (hs' h2)
  | botL h => exact fun hs _ => .botL (hs h)
  | impL h _ _ h1 h2 =>
    exact fun hs hs' => .impL (hs h) (h1 hs (insert_subset_insert hs')) (h2 (insert_subset_insert hs) hs')
  | impR h _ ih =>
    exact fun hs hs' => .impR (hs' h) (ih (insert_subset_insert hs) (insert_subset_insert hs'))
  | allL t h _ ih => exact fun hs hs' => .allL t (hs h) (ih (insert_subset_insert hs) hs')
  | allR h _ ih =>
    exact fun hs hs' => .allR (hs' h) (ih (image_mono hs) (insert_subset_insert (image_mono hs')))

/-- Derivations are stable under substitution. -/
theorem G.sub {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} (h : G Γ Δ) :
    ∀ {m : ℕ} (σ : α ⊕ Fin n → L.Term (α ⊕ Fin m)),
      G ((fun ψ => LogicCompleteness.sub ψ m σ) '' Γ) ((fun ψ => LogicCompleteness.sub ψ m σ) '' Δ) := by
  induction h with
  | init h1 h2 => exact fun σ => .init ⟨_, h1, rfl⟩ ⟨_, h2, rfl⟩
  | botL h => exact fun σ => .botL ⟨_, h, rfl⟩
  | impL h _ _ h1 h2 =>
    intro m σ
    have h1 := h1 σ
    have h2 := h2 σ
    rw [image_insert_eq] at h1 h2
    exact .impL ⟨_, h, rfl⟩ h1 h2
  | impR h _ ih =>
    intro m σ
    have ih := ih σ
    rw [image_insert_eq, image_insert_eq] at ih
    exact .impR ⟨_, h, rfl⟩ ih
  | allL t h _ ih =>
    intro m σ
    have ih := ih σ
    rw [image_insert_eq, sub_inst] at ih
    exact .allL (t.subst σ) ⟨_, h, rfl⟩ ih
  | allR h _ ih =>
    intro m σ
    have ih := ih (up σ)
    rw [image_insert_eq, image_image, image_image] at ih
    refine .allR ⟨_, h, rfl⟩ ?_
    rw [image_image, image_image]
    simpa only [sub_wk] using ih

theorem G.wk {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} (h : G Γ Δ) :
    G (LogicCompleteness.wk '' Γ) (LogicCompleteness.wk '' Δ) := h.sub (wkv n)

theorem inst_wk {n : ℕ} (φ : L.BoundedFormula α n) (t : L.Term (α ⊕ Fin n)) : inst (wk φ) t = φ := by
  rw [inst, wk, sub_sub]
  simp only [wkv_ext]
  exact sub_var φ

/-- Substitution of a term for the last variable. -/
theorem G.inst {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α (n + 1)}
    (h : G (LogicCompleteness.wk '' Γ) (insert φ (LogicCompleteness.wk '' Δ))) (t : L.Term (α ⊕ Fin n)) :
    G Γ (insert (LogicCompleteness.inst φ t) Δ) := by
  have h1 := h.sub (ext .var t)
  rw [image_insert_eq, image_image, image_image] at h1
  have h2 (ψ : L.BoundedFormula α n) : LogicCompleteness.sub (LogicCompleteness.wk ψ) n (ext .var t) = ψ :=
    inst_wk ψ t
  simp only [h2, image_id'] at h1
  exact h1

/-- The number of connectives and quantifiers. -/
def size : ∀ {n : ℕ}, L.BoundedFormula α n → ℕ
  | _, .falsum => 0
  | _, .equal _ _ => 0
  | _, .rel _ _ => 0
  | _, .imp φ ψ => size φ + size ψ + 1
  | _, .all φ => size φ + 1

theorem size_sub {n : ℕ} (φ : L.BoundedFormula α n) : ∀ {m : ℕ} (σ : α ⊕ Fin n → L.Term (α ⊕ Fin m)),
    size (sub φ m σ) = size φ := by
  induction φ with
  | falsum => intros; rfl
  | equal => intros; rfl
  | rel => intros; rfl
  | imp φ ψ h1 h2 => intro m σ; simp only [sub, size, h1, h2]
  | all φ ih => intro m σ; simp only [sub, size, ih]

theorem mem_of_insert {X : Type*} {s t : Set X} {x y : X} (hs : s ⊆ insert x t) (hy : y ∈ s) (h : y ≠ x) :
    y ∈ t := (hs hy).resolve_left h

theorem insert_sub {X : Type*} {s t : Set X} {x y : X} (hs : s ⊆ insert x t) :
    insert y s ⊆ insert x (insert y t) := by
  rw [insert_comm]; exact insert_subset_insert hs

theorem wk_sub {n : ℕ} {Γ Γ' : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α n}
    (hs : Γ ⊆ insert φ Γ') : wk '' Γ ⊆ insert (wk φ) (wk '' Γ') := by
  rw [← image_insert_eq]; exact image_mono hs

/-- `⊥` can be left out on the right. -/
theorem G.bot_right {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} (h : G Γ Δ) :
    ∀ {Δ' : Set (L.BoundedFormula α n)}, Δ ⊆ insert .falsum Δ' → G Γ Δ' := by
  induction h with
  | @init _ _ _ φ h1 h2 =>
    intro Δ' hs
    rcases hs h2 with rfl | h3
    · exact .botL h1
    · exact .init h1 h3
  | botL h => exact fun _ => .botL h
  | impL h _ _ h1 h2 => exact fun hs => .impL h (h1 (insert_sub hs)) (h2 hs)
  | impR h _ ih => exact fun hs => .impR (mem_of_insert hs h (by simp)) (ih (insert_sub hs))
  | allL t h _ ih => exact fun hs => .allL t h (ih hs)
  | allR h _ ih =>
    exact fun hs => .allR (mem_of_insert hs h (by simp)) (ih (insert_sub (wk_sub hs)))

/-- Inversion of `→` on the right. -/
theorem G.imp_right {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} (h : G Γ Δ) :
    ∀ {Γ' Δ' : Set (L.BoundedFormula α n)} {φ ψ : L.BoundedFormula α n}, Γ ⊆ Γ' →
      Δ ⊆ insert (φ.imp ψ) Δ' → φ ∈ Γ' → ψ ∈ Δ' → G Γ' Δ' := by
  induction h with
  | @init _ _ _ χ h1 h2 =>
    intro Γ' Δ' φ ψ hs hs' hφ hψ
    rcases hs' h2 with rfl | h3
    · exact .impL (hs h1) (.init hφ (mem_insert _ _)) (.init (mem_insert _ _) hψ)
    · exact .init (hs h1) h3
  | botL h => exact fun hs _ _ _ => .botL (hs h)
  | impL h _ _ h1 h2 =>
    exact fun hs hs' hφ hψ => .impL (hs h) (h1 hs (insert_sub hs') hφ (mem_insert_of_mem _ hψ))
      (h2 (insert_subset_insert hs) hs' (mem_insert_of_mem _ hφ) hψ)
  | @impR _ _ _ χ χ' h _ ih =>
    intro Γ' Δ' φ ψ hs hs' hφ hψ
    have h1 := ih (insert_subset_insert hs) (insert_sub hs') (mem_insert_of_mem _ hφ) (mem_insert_of_mem _ hψ)
    rcases hs' h with h2 | h2
    · injection h2 with h3 h4 h5
      subst h4 h5
      rwa [insert_eq_of_mem hφ, insert_eq_of_mem hψ] at h1
    · exact .impR h2 h1
  | allL t h _ ih =>
    exact fun hs hs' hφ hψ => .allL t (hs h) (ih (insert_subset_insert hs) hs' (mem_insert_of_mem _ hφ) hψ)
  | allR h _ ih =>
    exact fun hs hs' hφ hψ => .allR (mem_of_insert hs' h (by simp))
      (ih (image_mono hs) (insert_sub (wk_sub hs')) ⟨_, hφ, rfl⟩ (mem_insert_of_mem _ ⟨_, hψ, rfl⟩))

/-- Inversion of `→` on the left. -/
theorem G.imp_left {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} (h : G Γ Δ) :
    ∀ {Γ' Δ' : Set (L.BoundedFormula α n)} {φ ψ : L.BoundedFormula α n}, Γ ⊆ insert (φ.imp ψ) Γ' →
      Δ ⊆ Δ' → (φ ∈ Δ' ∨ ψ ∈ Γ') → G Γ' Δ' := by
  induction h with
  | @init _ _ _ χ h1 h2 =>
    intro Γ' Δ' φ ψ hs hs' hφ
    rcases hs h1 with rfl | h3
    · refine .impR (hs' h2) ?_
      rcases hφ with hφ | hφ
      · exact .init (mem_insert _ _) (mem_insert_of_mem _ hφ)
      · exact .init (mem_insert_of_mem _ hφ) (mem_insert _ _)
    · exact .init h3 (hs' h2)
  | botL h => exact fun hs _ _ => .botL (mem_of_insert hs h (by simp))
  | @impL _ _ _ χ χ' h _ _ h1 h2 =>
    intro Γ' Δ' φ ψ hs hs' hφ
    have h3 := h1 hs (insert_subset_insert hs') (hφ.imp (mem_insert_of_mem _) id)
    have h4 := h2 (insert_sub hs) hs' (hφ.imp id (mem_insert_of_mem _))
    rcases hs h with h5 | h5
    · injection h5 with h6 h7 h8
      subst h7 h8
      rcases hφ with hφ | hφ
      · rwa [insert_eq_of_mem hφ] at h3
      · rwa [insert_eq_of_mem hφ] at h4
    · exact .impL h5 h3 h4
  | impR h _ ih =>
    exact fun hs hs' hφ => .impR (hs' h) (ih (insert_sub hs) (insert_subset_insert hs')
      (hφ.imp (mem_insert_of_mem _) (mem_insert_of_mem _)))
  | allL t h _ ih =>
    exact fun hs hs' hφ => .allL t (mem_of_insert hs h (by simp))
      (ih (insert_sub hs) hs' (hφ.imp id (mem_insert_of_mem _)))
  | allR h _ ih =>
    exact fun hs hs' hφ => .allR (hs' h) (ih (wk_sub hs) (insert_subset_insert (image_mono hs'))
      (hφ.imp (fun h => mem_insert_of_mem _ ⟨_, h, rfl⟩) fun h => ⟨_, h, rfl⟩))

/-- Inversion of `∀` on the right. -/
theorem G.all_right {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} (h : G Γ Δ) :
    ∀ {Γ' Δ' : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α (n + 1)} (t : L.Term (α ⊕ Fin n)),
      Γ ⊆ Γ' → Δ ⊆ insert φ.all Δ' → LogicCompleteness.inst φ t ∈ Δ' → G Γ' Δ' := by
  induction h with
  | @init _ _ _ χ h1 h2 =>
    intro Γ' Δ' φ t hs hs' hφ
    rcases hs' h2 with rfl | h3
    · exact .allL t (hs h1) (.init (mem_insert _ _) hφ)
    · exact .init (hs h1) h3
  | botL h => exact fun _ hs _ _ => .botL (hs h)
  | impL h _ _ h1 h2 =>
    exact fun t hs hs' hφ => .impL (hs h) (h1 t hs (insert_sub hs') (mem_insert_of_mem _ hφ))
      (h2 t (insert_subset_insert hs) hs' hφ)
  | impR h _ ih =>
    exact fun t hs hs' hφ => .impR (mem_of_insert hs' h (by simp))
      (ih t (insert_subset_insert hs) (insert_sub hs') (mem_insert_of_mem _ hφ))
  | allL s h _ ih => exact fun t hs hs' hφ => .allL s (hs h) (ih t (insert_subset_insert hs) hs' hφ)
  | @allR _ _ _ χ h h' ih =>
    intro Γ' Δ' φ t hs hs' hφ
    have hw : LogicCompleteness.inst (LogicCompleteness.sub φ _ (up (wkv _))) (t.subst (wkv _)) =
        LogicCompleteness.wk (LogicCompleteness.inst φ t) := (sub_inst φ t (wkv _)).symm
    have h1 := ih (t.subst (wkv _)) (image_mono hs) (insert_sub (wk_sub hs'))
      (mem_insert_of_mem _ ⟨_, hφ, hw.symm⟩)
    rcases hs' h with h2 | h2
    · injection h2 with h3 h4
      subst h4
      have := h1.inst t
      rwa [insert_eq_of_mem hφ] at this
    · exact .allR h2 h1

/-- Cuts on `⊥`, equations and atomic formulas. -/
theorem G.cut_atom {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} (h : G Γ Δ) :
    ∀ {Γ' Δ' : Set (L.BoundedFormula α n)} {A : L.BoundedFormula α n}, size A = 0 → Γ ⊆ Γ' →
      Δ ⊆ insert A Δ' → G (insert A Γ') Δ' → G Γ' Δ' := by
  induction h with
  | @init _ _ _ χ h1 h2 =>
    intro Γ' Δ' A hA hs hs' h
    rcases hs' h2 with rfl | h3
    · rwa [insert_eq_of_mem (hs h1)] at h
    · exact .init (hs h1) h3
  | botL h => exact fun _ hs _ _ => .botL (hs h)
  | impL h _ _ h1 h2 =>
    intro Γ' Δ' A hA hs hs' h3
    exact .impL (hs h) (h1 hA hs (insert_sub hs') (h3.mono subset_rfl (subset_insert _ _)))
      (h2 hA (insert_subset_insert hs) hs' (h3.mono (insert_subset_insert (subset_insert _ _)) subset_rfl))
  | impR h _ ih =>
    intro Γ' Δ' A hA hs hs' h3
    exact .impR (mem_of_insert hs' h (by rintro rfl; simp [size] at hA))
      (ih hA (insert_subset_insert hs) (insert_sub hs')
        (h3.mono (insert_subset_insert (subset_insert _ _)) (subset_insert _ _)))
  | allL t h _ ih =>
    intro Γ' Δ' A hA hs hs' h3
    exact .allL t (hs h) (ih hA (insert_subset_insert hs) hs'
      (h3.mono (insert_subset_insert (subset_insert _ _)) subset_rfl))
  | allR h _ ih =>
    intro Γ' Δ' A hA hs hs' h3
    have h4 := h3.wk
    rw [image_insert_eq] at h4
    exact .allR (mem_of_insert hs' h (by rintro rfl; simp [size] at hA))
      (ih ((size_sub A _).trans hA) (image_mono hs) (insert_sub (wk_sub hs')) (h4.mono subset_rfl (subset_insert _ _)))

/-- Cuts on `∀ φ` are reduced to cuts on the instances of `φ`. -/
theorem G.cut_all {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} (h : G Γ Δ) {k : ℕ}
    (hc : ∀ {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} (φ : L.BoundedFormula α n), size φ = k →
      G Γ (insert φ Δ) → G (insert φ Γ) Δ → G Γ Δ) :
    ∀ {Γ' Δ' : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α (n + 1)}, size φ = k →
      Γ ⊆ insert φ.all Γ' → Δ ⊆ Δ' → G Γ' (insert φ.all Δ') → G Γ' Δ' := by
  induction h with
  | @init _ _ _ χ h1 h2 =>
    intro Γ' Δ' φ hφ hs hs' h
    rcases hs h1 with rfl | h3
    · rwa [insert_eq_of_mem (hs' h2)] at h
    · exact .init h3 (hs' h2)
  | botL h => exact fun _ hs _ _ => .botL (mem_of_insert hs h (by simp))
  | impL h _ _ h1 h2 =>
    intro Γ' Δ' φ hφ hs hs' h3
    exact .impL (mem_of_insert hs h (by simp))
      (h1 hφ hs (insert_subset_insert hs') (h3.mono subset_rfl (insert_subset_insert (subset_insert _ _))))
      (h2 hφ (insert_sub hs) hs' (h3.mono (subset_insert _ _) subset_rfl))
  | impR h _ ih =>
    intro Γ' Δ' φ hφ hs hs' h3
    exact .impR (hs' h) (ih hφ (insert_sub hs) (insert_subset_insert hs')
      (h3.mono (subset_insert _ _) (insert_subset_insert (subset_insert _ _))))
  | @allL _ _ _ χ t h _ ih =>
    intro Γ' Δ' φ hφ hs hs' h3
    have h4 := ih hφ (insert_sub hs) hs' (h3.mono (subset_insert _ _) subset_rfl)
    rcases hs h with h5 | h5
    · injection h5 with h6 h7
      subst h7
      refine hc _ ((size_sub _ _).trans hφ) (h3.all_right t subset_rfl ?_ (mem_insert _ _)) h4
      exact insert_subset_insert (subset_insert _ _)
    · exact .allL t h5 h4
  | allR h _ ih =>
    intro Γ' Δ' φ hφ hs hs' h3
    have h4 := h3.wk
    rw [image_insert_eq] at h4
    exact .allR (hs' h) (ih ((size_sub φ _).trans hφ) (wk_sub hs) (insert_subset_insert (image_mono hs'))
      (h4.mono subset_rfl (insert_subset_insert (subset_insert _ _))))

/-- The cut rule is admissible in `G`. -/
theorem G.cut (k : ℕ) : ∀ {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} (φ : L.BoundedFormula α n),
    size φ = k → G Γ (insert φ Δ) → G (insert φ Γ) Δ → G Γ Δ := by
  induction k using Nat.strong_induction_on with
  | _ k ih =>
  intro n Γ Δ φ hk h1 h2
  match φ, hk, h1, h2 with
  | .falsum, hk, h1, h2 => exact h1.cut_atom rfl subset_rfl subset_rfl h2
  | .equal _ _, hk, h1, h2 => exact h1.cut_atom rfl subset_rfl subset_rfl h2
  | .rel _ _, hk, h1, h2 => exact h1.cut_atom rfl subset_rfl subset_rfl h2
  | .imp φ ψ, hk, h1, h2 =>
    simp only [size] at hk
    -- `φ, Γ ⊢ ψ, Δ`, `Γ ⊢ φ, Δ` and `ψ, Γ ⊢ Δ`
    have h3 : G (insert φ Γ) (insert ψ Δ) := h1.imp_right (subset_insert _ _)
      (insert_subset_insert (subset_insert _ _)) (mem_insert _ _) (mem_insert _ _)
    have h4 : G Γ (insert φ Δ) := h2.imp_left subset_rfl (subset_insert _ _) (.inl (mem_insert _ _))
    have h5 : G (insert ψ Γ) Δ := h2.imp_left (insert_subset_insert (subset_insert _ _)) subset_rfl
      (.inr (mem_insert _ _))
    refine ih (size ψ) (by omega) ψ rfl ?_ h5
    exact ih (size φ) (by omega) φ rfl (h4.mono subset_rfl (insert_subset_insert (subset_insert _ _))) h3
  | .all φ, hk, h1, h2 =>
    simp only [size] at hk
    exact h2.cut_all (k := size φ) (ih (size φ) (by omega)) rfl subset_rfl subset_rfl h1

/-! ### The two calculi -/

theorem image_mem {X Y : Type*} (f : X → Y) (l : List X) : f '' {x | x ∈ l} = {y | y ∈ l.map f} := by
  ext; simp

theorem cons_mem {X : Type*} (x : X) (l : List X) : {y | y ∈ x :: l} = insert x {y | y ∈ l} := by
  ext; simp

theorem LK.toG {c : Bool} {n : ℕ} {Γ Δ : List (L.BoundedFormula α n)} (h : LK c Γ Δ) :
    G {φ | φ ∈ Γ} {φ | φ ∈ Δ} := by
  induction h with
  | init φ => exact .init (φ := φ) (by simp) (by simp)
  | botL => exact .botL (by simp)
  | weakL φ _ ih => exact ih.mono (fun _ h => .tail _ h) subset_rfl
  | weakR φ _ ih => exact ih.mono subset_rfl fun _ h => .tail _ h
  | contrL _ ih => exact ih.mono (fun _ h => by simpa using h) subset_rfl
  | contrR _ ih => exact ih.mono subset_rfl fun _ h => by simpa using h
  | exL hp _ ih => exact ih.mono (fun _ h => hp.subset h) subset_rfl
  | exR hp _ ih => exact ih.mono subset_rfl fun _ h => hp.subset h
  | @impL _ _ _ _ _ φ ψ _ _ h1 h2 =>
    rw [cons_mem] at h1 h2
    refine .impL (φ := φ) (ψ := ψ) (by simp) (h1.mono ?_ (insert_subset_insert ?_))
      (h2.mono (insert_subset_insert ?_) ?_)
    all_goals intro x hx; simp only [mem_setOf_eq, List.mem_cons, List.mem_append] at hx ⊢; tauto
  | @impR _ _ _ φ ψ _ ih =>
    rw [cons_mem, cons_mem] at ih
    exact .impR (φ := φ) (ψ := ψ) (by simp) (ih.mono subset_rfl
      (insert_subset_insert fun _ h => .tail _ h))
  | @allL _ _ _ φ t _ ih =>
    rw [cons_mem] at ih
    exact .allL (φ := φ) t (by simp) (ih.mono (insert_subset_insert fun _ h => .tail _ h) subset_rfl)
  | @allR _ _ _ φ _ ih =>
    rw [cons_mem, ← image_mem, ← image_mem] at ih
    exact .allR (φ := φ) (by simp) (ih.mono subset_rfl
      (insert_subset_insert (image_mono fun _ h => .tail _ h)))
  | cut φ _ _ _ h1 h2 =>
    rw [cons_mem] at h1 h2
    refine G.cut _ φ rfl (h1.mono ?_ (insert_subset_insert ?_)) (h2.mono (insert_subset_insert ?_) ?_)
    all_goals intro x hx; simp only [mem_setOf_eq, List.mem_append] at hx ⊢; tauto

section structural

variable {c : Bool} {n : ℕ}

theorem LK.contract_left {Γ' Δ : List (L.BoundedFormula α n)} :
    ∀ {Γ : List (L.BoundedFormula α n)}, LK c (Γ ++ Γ') Δ → Γ ⊆ Γ' → LK c Γ' Δ
  | [], h, _ => h
  | φ :: Γ, h, hs => by
    refine LK.contract_left (Γ := Γ) ?_ fun _ h => hs (.tail _ h)
    obtain ⟨s, t, hst⟩ := List.append_of_mem (hs (.head _) : φ ∈ Γ')
    have hp : (Γ ++ Γ').Perm (φ :: (Γ ++ (s ++ t))) := by
      rw [hst, ← List.append_assoc, ← List.append_assoc]; exact List.perm_middle
    exact .exL hp.symm (.contrL (.exL (.cons φ hp) h))

theorem LK.contract_right {Γ Δ' : List (L.BoundedFormula α n)} :
    ∀ {Δ : List (L.BoundedFormula α n)}, LK c Γ (Δ ++ Δ') → Δ ⊆ Δ' → LK c Γ Δ'
  | [], h, _ => h
  | φ :: Δ, h, hs => by
    refine LK.contract_right (Δ := Δ) ?_ fun _ h => hs (.tail _ h)
    obtain ⟨s, t, hst⟩ := List.append_of_mem (hs (.head _) : φ ∈ Δ')
    have hp : (Δ ++ Δ').Perm (φ :: (Δ ++ (s ++ t))) := by
      rw [hst, ← List.append_assoc, ← List.append_assoc]; exact List.perm_middle
    exact .exR hp.symm (.contrR (.exR (.cons φ hp) h))

theorem LK.weaken_left {Γ Δ : List (L.BoundedFormula α n)} (h : LK c Γ Δ) :
    ∀ Γ' : List (L.BoundedFormula α n), LK c (Γ' ++ Γ) Δ
  | [] => h
  | φ :: Γ' => .weakL φ (h.weaken_left Γ')

theorem LK.weaken_right {Γ Δ : List (L.BoundedFormula α n)} (h : LK c Γ Δ) :
    ∀ Δ' : List (L.BoundedFormula α n), LK c Γ (Δ' ++ Δ)
  | [] => h
  | φ :: Δ' => .weakR φ (h.weaken_right Δ')

/-- All structural rules together. -/
theorem LK.struct {Γ Δ Γ' Δ' : List (L.BoundedFormula α n)} (h : LK c Γ Δ) (h1 : Γ ⊆ Γ') (h2 : Δ ⊆ Δ') :
    LK c Γ' Δ' :=
  ((((h.weaken_left Γ').exL List.perm_append_comm).contract_left h1).weaken_right Δ'
    |>.exR List.perm_append_comm).contract_right h2

end structural

theorem G.toLK {n : ℕ} {S T : Set (L.BoundedFormula α n)} (h : G S T) :
    ∀ {Γ Δ : List (L.BoundedFormula α n)}, S = {φ | φ ∈ Γ} → T = {φ | φ ∈ Δ} → LK false Γ Δ := by
  induction h with
  | @init _ _ _ φ h1 h2 =>
    rintro Γ Δ rfl rfl
    exact (LK.init φ).struct (by simpa using h1) (by simpa using h2)
  | botL h => rintro Γ Δ rfl rfl; exact LK.botL.struct (by simpa using h) (by simp)
  | @impL _ _ _ φ ψ h _ _ h1 h2 =>
    rintro Γ Δ rfl rfl
    refine (LK.impL (h1 rfl (cons_mem φ Δ).symm) (h2 (cons_mem ψ Γ).symm rfl)).struct ?_ (by simp)
    intro x hx
    simp only [List.mem_cons, List.mem_append, or_self] at hx
    rcases hx with rfl | hx
    exacts [h, hx]
  | @impR _ _ _ φ ψ h _ ih =>
    rintro Γ Δ rfl rfl
    refine (LK.impR (ih (cons_mem φ Γ).symm (cons_mem ψ Δ).symm)).struct (by simp) ?_
    exact List.cons_subset.2 ⟨h, fun _ h => h⟩
  | @allL _ _ _ φ t h _ ih =>
    rintro Γ Δ rfl rfl
    exact (LK.allL t (ih (cons_mem _ Γ).symm rfl)).struct (List.cons_subset.2 ⟨h, fun _ h => h⟩) (by simp)
  | @allR _ _ _ φ h _ ih =>
    rintro Γ Δ rfl rfl
    refine (LK.allR (ih (image_mem _ Γ) ?_)).struct (by simp) (List.cons_subset.2 ⟨h, fun _ h => h⟩)
    rw [cons_mem, image_mem]

/-- Q376166, **Cut-elimination theorem** (Gentzen's Hauptsatz): every sequent `Γ ⊢ Δ` that has a
derivation in the sequent calculus `LK` of classical first-order logic has a derivation that does not use
the cut rule. -/
theorem cut_elimination {n : ℕ} {Γ Δ : List (L.BoundedFormula α n)} (h : LK true Γ Δ) : LK false Γ Δ :=
  h.toG.toLK rfl rfl

/-- The calculus is consistent: the empty sequent has no derivation, as no rule but cut ends in it. -/
theorem not_lk_empty {n : ℕ} : ¬LK (L := L) (α := α) (n := n) true [] [] := by
  intro h
  have h1 {S T : Set (L.BoundedFormula α n)} (h : G S T) : S = ∅ → T = ∅ → False := by
    intro hS hT
    subst hS hT
    cases h <;> simp_all
  exact h1 h.toG (by simp) (by simp)

end Thousand.Logic2CutElimination
