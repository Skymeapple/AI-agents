import Mathlib.ModelTheory.Satisfiability
import Mathlib.ModelTheory.Quotients
import Mathlib.Order.Zorn
import Mathlib.Tactic

/-! # Gödel's completeness theorem

Mathlib defines first-order formulas and their semantics, but no proof calculus. Here a natural deduction
calculus with equality is defined, and completeness is proved by Henkin's method for languages of any
size. In `L.BoundedFormula α n` the variables are indexed by `α ⊕ Fin n`; the quantifier binds the last one
of `n + 1` variables, so the variables in `Fin n` serve as eigenvariables. -/

open FirstOrder Language Set

universe u v w w'

namespace Thousand.LogicCompleteness

variable {L : Language.{u, v}} {α : Type w} {β : Type w'} {γ : Type*}

section Syntax

/-- The extension of a substitution `σ` by a term for the last variable. -/
def ext {n m : ℕ} (σ : α ⊕ Fin n → L.Term (β ⊕ Fin m)) (t : L.Term (β ⊕ Fin m)) :
    α ⊕ Fin (n + 1) → L.Term (β ⊕ Fin m) :=
  Sum.elim (fun a => σ (.inl a)) (Fin.snoc (fun i => σ (.inr i)) t)

/-- The inclusion of `n` variables in `n + 1` variables. -/
def wkv (n : ℕ) : α ⊕ Fin n → L.Term (α ⊕ Fin (n + 1)) :=
  Sum.elim (fun a => .var (.inl a)) fun i => .var (.inr i.castSucc)

/-- The extension of a substitution under a quantifier. -/
def up {n m : ℕ} (σ : α ⊕ Fin n → L.Term (β ⊕ Fin m)) :
    α ⊕ Fin (n + 1) → L.Term (β ⊕ Fin (m + 1)) :=
  ext (fun x => (σ x).subst (wkv m)) (.var (.inr (Fin.last m)))

/-- Simultaneous substitution of terms for all variables of a formula. -/
def sub : ∀ {n : ℕ}, L.BoundedFormula α n → ∀ m : ℕ, (α ⊕ Fin n → L.Term (β ⊕ Fin m)) →
    L.BoundedFormula β m
  | _, .falsum, _, _ => .falsum
  | _, .equal t u, _, σ => .equal (t.subst σ) (u.subst σ)
  | _, .rel R ts, _, σ => .rel R fun i => (ts i).subst σ
  | _, .imp φ ψ, m, σ => .imp (sub φ m σ) (sub ψ m σ)
  | _, .all φ, m, σ => .all (sub φ (m + 1) (up σ))

/-- A formula in `n` variables as a formula in `n + 1` variables. -/
def wk {n : ℕ} (φ : L.BoundedFormula α n) : L.BoundedFormula α (n + 1) := sub φ _ (wkv n)

/-- The instance `φ[t]` of a formula for the last variable. -/
def inst {n : ℕ} (φ : L.BoundedFormula α (n + 1)) (t : L.Term (α ⊕ Fin n)) : L.BoundedFormula α n :=
  sub φ n (ext .var t)

/-- **The proof calculus**: natural deduction for classical first-order logic with equality.
`Prov Γ φ` says that `φ` has a formal proof from the assumptions in `Γ`. Domains are not empty, which is
the rule `nonempty`. -/
inductive Prov : ∀ {n : ℕ}, Set (L.BoundedFormula α n) → L.BoundedFormula α n → Prop
  /-- assumption -/
  | hyp {n} {Γ : Set (L.BoundedFormula α n)} {φ} : φ ∈ Γ → Prov Γ φ
  /-- introduction of an implication -/
  | impI {n} {Γ : Set (L.BoundedFormula α n)} {φ ψ} : Prov (insert φ Γ) ψ → Prov Γ (φ.imp ψ)
  /-- modus ponens -/
  | impE {n} {Γ : Set (L.BoundedFormula α n)} {φ ψ} : Prov Γ (φ.imp ψ) → Prov Γ φ → Prov Γ ψ
  /-- proof by contradiction -/
  | raa {n} {Γ : Set (L.BoundedFormula α n)} {φ} : Prov (insert (φ.imp .falsum) Γ) .falsum → Prov Γ φ
  /-- introduction of the universal quantifier, with a new variable -/
  | allI {n} {Γ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α (n + 1)} :
      Prov (wk '' Γ) φ → Prov Γ φ.all
  /-- elimination of the universal quantifier: any term can be substituted -/
  | allE {n} {Γ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α (n + 1)} (t : L.Term (α ⊕ Fin n)) :
      Prov Γ φ.all → Prov Γ (inst φ t)
  /-- there is something: `¬ ∀ x, ⊥` -/
  | nonempty {n} {Γ : Set (L.BoundedFormula α n)} :
      Prov Γ (.imp (.all .falsum) .falsum)
  /-- equality is reflexive -/
  | refl {n} {Γ : Set (L.BoundedFormula α n)} (t : L.Term (α ⊕ Fin n)) : Prov Γ (.equal t t)
  /-- equality is symmetric -/
  | symm {n} {Γ : Set (L.BoundedFormula α n)} {t u : L.Term (α ⊕ Fin n)} :
      Prov Γ (.equal t u) → Prov Γ (.equal u t)
  /-- equality is transitive -/
  | trans {n} {Γ : Set (L.BoundedFormula α n)} {t u s : L.Term (α ⊕ Fin n)} :
      Prov Γ (.equal t u) → Prov Γ (.equal u s) → Prov Γ (.equal t s)
  /-- functions respect equality -/
  | func {n l} {Γ : Set (L.BoundedFormula α n)} (f : L.Functions l) {ts us : Fin l → L.Term (α ⊕ Fin n)} :
      (∀ i, Prov Γ (.equal (ts i) (us i))) → Prov Γ (.equal (.func f ts) (.func f us))
  /-- relations respect equality -/
  | rel {n l} {Γ : Set (L.BoundedFormula α n)} (R : L.Relations l) {ts us : Fin l → L.Term (α ⊕ Fin n)} :
      (∀ i, Prov Γ (.equal (ts i) (us i))) → Prov Γ (.rel R ts) → Prov Γ (.rel R us)

/-! ### Substitution lemmas -/

theorem term_subst_subst {X Y Z : Type*} (t : L.Term X) (f : X → L.Term Y) (g : Y → L.Term Z) :
    (t.subst f).subst g = t.subst fun x => (f x).subst g := by
  induction t with
  | var => rfl
  | func _ _ ih => simp only [Term.subst, ih]

theorem term_subst_var {X : Type*} (t : L.Term X) : t.subst .var = t := by
  induction t with
  | var => rfl
  | func _ _ ih => simp only [Term.subst, ih]

theorem wkv_ext {n m : ℕ} (σ : α ⊕ Fin n → L.Term (β ⊕ Fin m)) (t : L.Term (β ⊕ Fin m))
    (x : α ⊕ Fin n) : (wkv n x).subst (ext σ t) = σ x := by
  rcases x with a | i
  · rfl
  · simp [wkv, ext, Term.subst]

theorem ext_subst {n m k : ℕ} (σ : α ⊕ Fin n → L.Term (β ⊕ Fin m)) (t : L.Term (β ⊕ Fin m))
    (τ : β ⊕ Fin m → L.Term (γ ⊕ Fin k)) (x : α ⊕ Fin (n + 1)) :
    (ext σ t x).subst τ = ext (fun x => (σ x).subst τ) (t.subst τ) x := by
  rcases x with a | i
  · rfl
  · refine Fin.lastCases ?_ (fun i => ?_) i <;> simp [ext]

theorem up_subst {n m k : ℕ} (σ : α ⊕ Fin n → L.Term (β ⊕ Fin m))
    (τ : β ⊕ Fin m → L.Term (γ ⊕ Fin k)) (x : α ⊕ Fin (n + 1)) :
    (up σ x).subst (up τ) = up (fun x => (σ x).subst τ) x := by
  rw [up, ext_subst]
  simp only [term_subst_subst, up]
  simp only [wkv_ext]
  congr 1
  simp [ext, Term.subst]

theorem sub_sub {n : ℕ} (φ : L.BoundedFormula α n) : ∀ {m k : ℕ} (σ : α ⊕ Fin n → L.Term (β ⊕ Fin m))
    (τ : β ⊕ Fin m → L.Term (γ ⊕ Fin k)), sub (sub φ m σ) k τ = sub φ k fun x => (σ x).subst τ := by
  induction φ with
  | falsum => intros; rfl
  | equal t u => intros; simp only [sub, term_subst_subst]
  | rel R ts => intros; simp only [sub, term_subst_subst]
  | imp φ ψ h1 h2 => intros; simp only [sub, h1, h2]
  | all φ ih =>
    intro m k σ τ
    simp only [sub, ih]
    congr 2
    funext x; exact up_subst σ τ x

theorem up_var {n : ℕ} : up (.var : α ⊕ Fin n → L.Term (α ⊕ Fin n)) = .var := by
  funext x
  rcases x with a | i
  · rfl
  · refine Fin.lastCases ?_ (fun i => ?_) i <;> simp [up, ext, wkv, Term.subst]

theorem sub_var {n : ℕ} (φ : L.BoundedFormula α n) : sub φ n .var = φ := by
  induction φ with
  | falsum => rfl
  | equal t u => simp only [sub, term_subst_var]
  | rel R ts => simp only [sub, term_subst_var]
  | imp φ ψ h1 h2 => simp only [sub, h1, h2]
  | all φ ih => simp only [sub, up_var, ih]

theorem sub_wk {n m : ℕ} (φ : L.BoundedFormula α n) (σ : α ⊕ Fin n → L.Term (β ⊕ Fin m)) :
    sub (wk φ) _ (up σ) = wk (sub φ m σ) := by
  rw [wk, wk, sub_sub, sub_sub]
  congr 1
  funext x; exact wkv_ext _ _ x

theorem sub_inst {n m : ℕ} (φ : L.BoundedFormula α (n + 1)) (t : L.Term (α ⊕ Fin n))
    (σ : α ⊕ Fin n → L.Term (β ⊕ Fin m)) :
    sub (inst φ t) m σ = inst (sub φ _ (up σ)) (t.subst σ) := by
  rw [inst, inst, sub_sub, sub_sub]
  congr 1
  funext x
  rw [ext_subst, up, ext_subst]
  simp only [term_subst_subst, wkv_ext, Term.subst, term_subst_var]
  congr 1
  simp [ext]

theorem inst_up {n m : ℕ} (φ : L.BoundedFormula α (n + 1)) (σ : α ⊕ Fin n → L.Term (β ⊕ Fin m))
    (t : L.Term (β ⊕ Fin m)) : inst (sub φ _ (up σ)) t = sub φ m (ext σ t) := by
  rw [inst, sub_sub]
  congr 1
  funext x
  rw [up, ext_subst]
  simp only [term_subst_subst, wkv_ext, Term.subst, term_subst_var]
  congr 1
  simp [ext]

/-! ### Structural properties of the calculus -/

theorem Prov.mono {n : ℕ} {Γ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α n} (h : Prov Γ φ) :
    ∀ {Δ : Set (L.BoundedFormula α n)}, Γ ⊆ Δ → Prov Δ φ := by
  induction h with
  | hyp h => exact fun hs => .hyp (hs h)
  | impI _ ih => exact fun hs => .impI (ih (insert_subset_insert hs))
  | impE _ _ h1 h2 => exact fun hs => .impE (h1 hs) (h2 hs)
  | raa _ ih => exact fun hs => .raa (ih (insert_subset_insert hs))
  | allI _ ih => exact fun hs => .allI (ih (image_mono hs))
  | allE t _ ih => exact fun hs => .allE t (ih hs)
  | nonempty => exact fun _ => .nonempty
  | refl t => exact fun _ => .refl t
  | symm _ ih => exact fun hs => .symm (ih hs)
  | trans _ _ h1 h2 => exact fun hs => .trans (h1 hs) (h2 hs)
  | func f _ ih => exact fun hs => .func f fun i => ih i hs
  | rel R _ _ h1 h2 => exact fun hs => .rel R (fun i => h1 i hs) (h2 hs)

/-- Proofs are stable under substitution. -/
theorem Prov.sub {n : ℕ} {Γ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α n} (h : Prov Γ φ) :
    ∀ {m : ℕ} (σ : α ⊕ Fin n → L.Term (β ⊕ Fin m)),
      Prov ((fun ψ => LogicCompleteness.sub ψ m σ) '' Γ) (LogicCompleteness.sub φ m σ) := by
  induction h with
  | hyp h => exact fun σ => .hyp ⟨_, h, rfl⟩
  | impI _ ih => intro m σ; refine .impI ?_; have := ih σ; rwa [image_insert_eq] at this
  | impE _ _ h1 h2 => exact fun σ => .impE (h1 σ) (h2 σ)
  | raa _ ih => intro m σ; refine .raa ?_; have := ih σ; rwa [image_insert_eq] at this
  | allI _ ih =>
    intro m σ
    refine .allI ?_
    have := ih (up σ)
    rw [image_image] at this ⊢
    simpa only [sub_wk] using this
  | allE t _ ih => intro m σ; rw [sub_inst]; exact .allE _ (ih σ)
  | nonempty => exact fun _ => .nonempty
  | refl t => exact fun _ => .refl _
  | symm _ ih => exact fun σ => .symm (ih σ)
  | trans _ _ h1 h2 => exact fun σ => .trans (h1 σ) (h2 σ)
  | func f _ ih => exact fun σ => .func f fun i => ih i σ
  | rel R _ _ h1 h2 => exact fun σ => .rel R (fun i => h1 i σ) (h2 σ)

/-- A proof uses finitely many assumptions. -/
theorem Prov.finite {n : ℕ} {Γ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α n} (h : Prov Γ φ) :
    ∃ Δ ⊆ Γ, Δ.Finite ∧ Prov Δ φ := by
  have ins {n : ℕ} {Γ Δ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α n}
      (h : Δ ⊆ insert φ Γ) (hf : Δ.Finite) : ∃ Δ' ⊆ Γ, Δ'.Finite ∧ Δ ⊆ insert φ Δ' :=
    ⟨Δ \ {φ}, by rintro x ⟨hx, hx'⟩; exact (h hx).resolve_left hx', hf.diff, by
      intro x hx
      by_cases h : x = φ
      · exact Or.inl h
      · exact Or.inr ⟨hx, h⟩⟩
  induction h with
  | @hyp _ _ φ h => exact ⟨{φ}, by simpa using h, finite_singleton _, .hyp rfl⟩
  | impI _ ih =>
    obtain ⟨Δ, h1, h2, h3⟩ := ih
    obtain ⟨Δ', h4, h5, h6⟩ := ins h1 h2
    exact ⟨Δ', h4, h5, .impI (h3.mono h6)⟩
  | impE _ _ ih1 ih2 =>
    obtain ⟨Δ, h1, h2, h3⟩ := ih1
    obtain ⟨Δ', h4, h5, h6⟩ := ih2
    exact ⟨Δ ∪ Δ', union_subset h1 h4, h2.union h5,
      .impE (h3.mono subset_union_left) (h6.mono subset_union_right)⟩
  | raa _ ih =>
    obtain ⟨Δ, h1, h2, h3⟩ := ih
    obtain ⟨Δ', h4, h5, h6⟩ := ins h1 h2
    exact ⟨Δ', h4, h5, .raa (h3.mono h6)⟩
  | allI _ ih =>
    obtain ⟨Δ, h1, h2, h3⟩ := ih
    obtain ⟨Δ', h4, h5, rfl⟩ := exists_subset_image_finite_and.1 ⟨Δ, h1, h2, rfl⟩
    exact ⟨Δ', h4, h5, .allI h3⟩
  | allE t _ ih =>
    obtain ⟨Δ, h1, h2, h3⟩ := ih
    exact ⟨Δ, h1, h2, .allE t h3⟩
  | nonempty => exact ⟨∅, empty_subset _, finite_empty, .nonempty⟩
  | refl t => exact ⟨∅, empty_subset _, finite_empty, .refl t⟩
  | symm _ ih =>
    obtain ⟨Δ, h1, h2, h3⟩ := ih
    exact ⟨Δ, h1, h2, .symm h3⟩
  | trans _ _ ih1 ih2 =>
    obtain ⟨Δ, h1, h2, h3⟩ := ih1
    obtain ⟨Δ', h4, h5, h6⟩ := ih2
    exact ⟨Δ ∪ Δ', union_subset h1 h4, h2.union h5,
      .trans (h3.mono subset_union_left) (h6.mono subset_union_right)⟩
  | func f _ ih =>
    choose Δ h1 h2 h3 using ih
    exact ⟨⋃ i, Δ i, iUnion_subset h1, finite_iUnion h2,
      .func f fun i => (h3 i).mono (subset_iUnion _ i)⟩
  | rel R _ _ ih1 ih2 =>
    choose Δ h1 h2 h3 using ih1
    obtain ⟨Δ', h4, h5, h6⟩ := ih2
    exact ⟨(⋃ i, Δ i) ∪ Δ', union_subset (iUnion_subset h1) h4, (finite_iUnion h2).union h5,
      .rel R (fun i => (h3 i).mono ((subset_iUnion _ i).trans subset_union_left))
        (h6.mono subset_union_right)⟩

theorem Prov.exfalso {n : ℕ} {Γ : Set (L.BoundedFormula α n)} (φ : L.BoundedFormula α n)
    (h : Prov Γ .falsum) : Prov Γ φ := .raa (h.mono (subset_insert _ _))

theorem Prov.cut {n : ℕ} {Γ : Set (L.BoundedFormula α n)} {φ ψ : L.BoundedFormula α n}
    (h1 : Prov Γ φ) (h2 : Prov (insert φ Γ) ψ) : Prov Γ ψ := .impE (.impI h2) h1

end Syntax

/-! ### Soundness -/

section Soundness

variable {M : Type*} [L.Structure M]

theorem realize_sub {n : ℕ} (φ : L.BoundedFormula α n) : ∀ {m : ℕ} (σ : α ⊕ Fin n → L.Term (β ⊕ Fin m))
    (v : β → M) (xs : Fin m → M), (sub φ m σ).Realize v xs ↔
      φ.Realize (fun a => (σ (.inl a)).realize (Sum.elim v xs))
        fun i => (σ (.inr i)).realize (Sum.elim v xs) := by
  have hs {n m : ℕ} (σ : α ⊕ Fin n → L.Term (β ⊕ Fin m)) (v : β → M) (xs : Fin m → M) :
      (fun a => (σ a).realize (Sum.elim v xs)) =
        Sum.elim (fun a => (σ (.inl a)).realize (Sum.elim v xs))
          fun i => (σ (.inr i)).realize (Sum.elim v xs) := by
    funext x; rcases x <;> rfl
  induction φ with
  | falsum => intros; rfl
  | equal t u =>
    intro m σ v xs
    simp only [sub, BoundedFormula.Realize, Term.realize_subst, hs]
  | rel R ts =>
    intro m σ v xs
    simp only [sub, BoundedFormula.Realize, Term.realize_subst, hs]
  | imp φ ψ h1 h2 => intro m σ v xs; simp only [sub, BoundedFormula.Realize, h1, h2]
  | all φ ih =>
    intro m σ v xs
    simp only [sub, BoundedFormula.Realize, ih]
    refine forall_congr' fun x => ?_
    have hw (t : L.Term (β ⊕ Fin m)) : (t.subst (wkv m)).realize (Sum.elim v (Fin.snoc xs x)) =
        t.realize (Sum.elim v xs) := by
      rw [Term.realize_subst]
      congr 1
      funext y
      rcases y with b | i
      · rfl
      · simp [wkv]
    refine iff_of_eq ?_
    congr 1
    · funext a; exact hw _
    · funext i
      refine Fin.lastCases ?_ (fun i => ?_) i
      · simp [up, ext]
      · simp [up, ext, hw]

theorem realize_wk {n : ℕ} (φ : L.BoundedFormula α n) (v : α → M) (xs : Fin n → M) (x : M) :
    (wk φ).Realize v (Fin.snoc xs x) ↔ φ.Realize v xs := by
  rw [wk, realize_sub]; simp [wkv]

theorem realize_inst {n : ℕ} (φ : L.BoundedFormula α (n + 1)) (t : L.Term (α ⊕ Fin n)) (v : α → M)
    (xs : Fin n → M) :
    (inst φ t).Realize v xs ↔ φ.Realize v (Fin.snoc xs (t.realize (Sum.elim v xs))) := by
  rw [inst, realize_sub]
  refine iff_of_eq ?_
  congr 1
  funext i
  refine Fin.lastCases ?_ (fun i => ?_) i <;> simp [ext]

/-- **Soundness**: provable formulas hold in every nonempty structure in which the assumptions hold. -/
theorem soundness [Nonempty M] {n : ℕ} {Γ : Set (L.BoundedFormula α n)} {φ : L.BoundedFormula α n}
    (h : Prov Γ φ) : ∀ (v : α → M) (xs : Fin n → M), (∀ ψ ∈ Γ, ψ.Realize v xs) → φ.Realize v xs := by
  induction h with
  | hyp h => exact fun v xs hΓ => hΓ _ h
  | impI _ ih =>
    intro v xs hΓ h
    exact ih v xs (by rintro ψ (rfl | hψ); exacts [h, hΓ _ hψ])
  | impE _ _ h1 h2 => exact fun v xs hΓ => h1 v xs hΓ (h2 v xs hΓ)
  | raa _ ih =>
    intro v xs hΓ
    by_contra h
    exact ih v xs (by rintro ψ (rfl | hψ); exacts [h, hΓ _ hψ])
  | allI _ ih =>
    intro v xs hΓ x
    refine ih v _ ?_
    rintro _ ⟨ψ, hψ, rfl⟩
    exact (realize_wk ψ v xs x).2 (hΓ ψ hψ)
  | allE t _ ih => exact fun v xs hΓ => (realize_inst _ t v xs).2 (ih v xs hΓ _)
  | nonempty => exact fun v xs _ h => h (Classical.arbitrary M)
  | refl t => exact fun v xs _ => rfl
  | symm _ ih => exact fun v xs hΓ => (ih v xs hΓ).symm
  | trans _ _ h1 h2 => exact fun v xs hΓ => (h1 v xs hΓ).trans (h2 v xs hΓ)
  | func f _ ih =>
    intro v xs hΓ
    exact congrArg (Structure.funMap f) (funext fun i => ih i v xs hΓ)
  | rel R _ _ h1 h2 =>
    intro v xs hΓ
    have h3 := h2 v xs hΓ
    have h4 := funext fun i => h1 i v xs hΓ
    simp only [BoundedFormula.Realize] at h3 h4 ⊢
    rwa [← h4]

end Soundness

/-! ### Maximal consistent sets with witnesses have a term model -/

section Model

/-- The assumptions do not prove a contradiction. -/
def Consistent {n : ℕ} (Γ : Set (L.BoundedFormula α n)) : Prop := ¬ Prov Γ .falsum

theorem exists_maximal {Γ : Set (L.BoundedFormula α 0)} (h : Consistent Γ) :
    ∃ Δ, Γ ⊆ Δ ∧ Consistent Δ ∧ ∀ φ, Prov Δ φ ∨ Prov Δ (φ.imp .falsum) := by
  obtain ⟨Δ, hΓΔ, hmax⟩ := zorn_subset_nonempty {Δ : Set (L.BoundedFormula α 0) | Consistent Δ}
    (fun c hc hchain hne => by
      refine ⟨⋃₀ c, fun hp => ?_, fun s hs => subset_sUnion_of_mem hs⟩
      obtain ⟨Δ, h1, h2, h3⟩ := hp.finite
      obtain ⟨s, hs, h4⟩ := hchain.directedOn.exists_mem_subset_of_finite_of_subset_sUnion hne h2 h1
      exact hc hs (h3.mono h4)) Γ h
  refine ⟨Δ, hΓΔ, hmax.prop, fun φ => ?_⟩
  by_cases hφ : Consistent (insert φ Δ)
  · left
    exact .hyp (hmax.le_of_ge hφ (subset_insert _ _) (mem_insert _ _))
  · right
    exact .impI (not_not.1 hφ)

variable (Δ : Set (L.BoundedFormula α 0))

/-- Terms are identified if their equality is provable. -/
def termSetoid : Setoid (L.Term (α ⊕ Fin 0)) where
  r t u := Prov Δ (.equal t u)
  iseqv := ⟨.refl, .symm, .trans⟩

instance termPrestructure : L.Prestructure (termSetoid Δ) where
  toStructure :=
    { funMap := fun f ts => .func f ts
      RelMap := fun R ts => Prov Δ (.rel R ts) }
  fun_equiv := fun _ _ h => .func _ h
  rel_equiv := fun _ _ h => propext ⟨.rel _ h, .rel _ fun i => (h i).symm⟩

theorem realize_term {X : Type*} (t : L.Term X) (σ : X → L.Term (α ⊕ Fin 0)) :
    t.realize (fun x => (Quotient.mk (termSetoid Δ) (σ x))) = Quotient.mk (termSetoid Δ) (t.subst σ) := by
  induction t with
  | var => rfl
  | func f ts ih =>
    simp only [Term.realize, ih, Term.subst]
    exact funMap_quotient_mk' (termSetoid Δ) f _

/-- The truth lemma: in the term model exactly the provable formulas hold. -/
theorem truth (hcon : Consistent Δ) (hmax : ∀ φ, Prov Δ φ ∨ Prov Δ (φ.imp .falsum))
    (hwit : ∀ φ : L.BoundedFormula α 1, ∃ t, Prov Δ ((inst φ t).imp φ.all))
    {n : ℕ} (φ : L.BoundedFormula α n) : ∀ σ : α ⊕ Fin n → L.Term (α ⊕ Fin 0),
      φ.Realize (M := Quotient (termSetoid Δ)) (fun a => Quotient.mk _ (σ (.inl a)))
        (fun i => Quotient.mk _ (σ (.inr i))) ↔ Prov Δ (sub φ 0 σ) := by
  have hs {n : ℕ} (σ : α ⊕ Fin n → L.Term (α ⊕ Fin 0)) :
      Sum.elim (fun a => Quotient.mk (termSetoid Δ) (σ (.inl a)))
        (fun i => Quotient.mk (termSetoid Δ) (σ (.inr i))) = fun x => Quotient.mk _ (σ x) := by
    funext x; rcases x <;> rfl
  induction φ with
  | falsum => exact fun σ => ⟨False.elim, hcon⟩
  | equal t u =>
    intro σ
    simp only [BoundedFormula.Realize, hs, realize_term]
    exact Quotient.eq
  | rel R ts =>
    intro σ
    simp only [BoundedFormula.Realize, hs, realize_term]
    exact relMap_quotient_mk' (termSetoid Δ) R _
  | imp φ ψ h1 h2 =>
    intro σ
    simp only [BoundedFormula.Realize, h1, h2, sub]
    constructor
    · intro h
      rcases hmax (sub φ 0 σ) with h3 | h3
      · exact .impI ((h h3).mono (subset_insert _ _))
      · exact .impI (.exfalso _ (.impE (h3.mono (subset_insert _ _)) (.hyp (mem_insert _ _))))
    · exact fun h h3 => .impE h h3
  | all φ ih =>
    intro σ
    have hext (t : L.Term (α ⊕ Fin 0)) :
        φ.Realize (M := Quotient (termSetoid Δ)) (fun a => Quotient.mk _ (σ (.inl a)))
          (Fin.snoc (fun i => Quotient.mk _ (σ (.inr i))) (Quotient.mk _ t)) ↔
        Prov Δ (inst (sub φ 1 (up σ)) t) := by
      rw [inst_up, ← ih]
      refine iff_of_eq ?_
      congr 1
      funext i
      refine Fin.lastCases ?_ (fun i => ?_) i <;> simp [ext]
    simp only [BoundedFormula.Realize, sub]
    constructor
    · intro h
      obtain ⟨t, ht⟩ := hwit (sub φ 1 (up σ))
      exact .impE ht ((hext t).1 (h _))
    · intro h x
      obtain ⟨t, rfl⟩ := Quotient.exists_rep x
      exact (hext t).2 (.allE t h)

end Model

/-! ### Adding witnesses -/

section Henkin

/-- The variable `c` does not occur in `φ`: substitutions that agree outside `c` have the same effect. -/
def NoOcc {n : ℕ} (c : α) (φ : L.BoundedFormula α n) : Prop :=
  ∀ (m : ℕ) (σ τ : α ⊕ Fin n → L.Term (α ⊕ Fin m)), (∀ x, x ≠ .inl c → σ x = τ x) →
    sub φ m σ = sub φ m τ

/-- If `φ[c]` is provable and `c` occurs neither in the assumptions nor in `φ`, then `∀ x, φ` is
provable. -/
theorem generalize {Γ : Set (L.BoundedFormula α 0)} {φ : L.BoundedFormula α 1} {c : α}
    (hΓ : ∀ ψ ∈ Γ, NoOcc c ψ) (hφ : NoOcc c φ) (h : Prov Γ (inst φ (.var (.inl c)))) :
    Prov Γ φ.all := by
  classical
  let σ : α ⊕ Fin 0 → L.Term (α ⊕ Fin 1) := Sum.elim
    (fun a => if a = c then .var (.inr 0) else .var (.inl a)) fun i => i.elim0
  have hσ (a : α) (ha : a ≠ c) : σ (.inl a) = .var (.inl a) := by simp [σ, ha]
  have h1 := h.sub σ
  have h2 : (fun ψ => sub ψ 1 σ) '' Γ = wk '' Γ := by
    refine image_congr fun ψ hψ => hΓ ψ hψ 1 _ _ fun x hx => ?_
    rcases x with a | i
    · exact hσ a fun h => hx (by rw [h])
    · exact i.elim0
  have h3 : sub (inst φ (.var (.inl c))) 1 σ = φ := by
    rw [inst, sub_sub]
    conv_rhs => rw [← sub_var φ]
    refine hφ 1 _ _ fun x hx => ?_
    rw [ext_subst]
    rcases x with a | i
    · exact hσ a fun h => hx (by rw [h])
    · obtain rfl : i = Fin.last 0 := Subsingleton.elim _ _
      simp only [ext, σ, Sum.elim_inr, Sum.elim_inl, Fin.snoc_last, Term.subst, if_true]
      rfl
  rw [h2, h3] at h1
  exact .allI h1

/-- Adding the Henkin formula `φ[c] → ∀ x, φ` for a new variable `c` keeps consistency. -/
theorem consistent_insert {Γ : Set (L.BoundedFormula α 0)} {φ : L.BoundedFormula α 1} {c : α}
    (hΓ : ∀ ψ ∈ Γ, NoOcc c ψ) (hφ : NoOcc c φ) (h : Consistent Γ) :
    Consistent (insert ((inst φ (.var (.inl c))).imp φ.all) Γ) := by
  intro h1
  have h2 : Prov Γ (((inst φ (.var (.inl c))).imp φ.all).imp .falsum) := .impI h1
  have h3 : Prov Γ (φ.all.imp .falsum) := by
    refine .impI (.impE (h2.mono (subset_insert _ _)) (.impI (.hyp ?_)))
    exact mem_insert_of_mem _ (mem_insert _ _)
  have h4 : Prov Γ (inst φ (.var (.inl c))) := by
    refine .raa (.impE (h2.mono (subset_insert _ _)) (.impI (.exfalso _ (.impE (.hyp ?_)
      (.hyp (mem_insert _ _))))))
    exact mem_insert_of_mem _ (mem_insert _ _)
  exact h (.impE h3 (generalize hΓ hφ h4))

variable (L α) in
/-- The tower of variable types: each level has a witness for every formula of the previous one. -/
def Level : ℕ → Type (max u v w)
  | 0 => ULift.{max u v} α
  | k + 1 => Level k ⊕ L.BoundedFormula (Level k) 1

variable (L α) in
/-- All variables: the original ones and a witness for each formula of each level. -/
abbrev Wit : Type (max u v w) := ULift.{max u v} α ⊕ Σ k, L.BoundedFormula (Level L α k) 1

/-- The inclusion of a level in the type of all variables. -/
def incl : ∀ k, Level L α k → Wit L α
  | 0 => .inl
  | k + 1 => Sum.elim (incl k) fun φ => .inr ⟨k, φ⟩

/-- Renaming of free variables. -/
def ren {X : Type*} {Y : Type*} {n : ℕ} (f : X → Y) (φ : L.BoundedFormula X n) : L.BoundedFormula Y n :=
  sub φ n (Sum.elim (fun x => .var (.inl (f x))) fun i => .var (.inr i))

theorem ren_ren {X Y Z : Type*} {n : ℕ} (f : X → Y) (g : Y → Z) (φ : L.BoundedFormula X n) :
    ren g (ren f φ) = ren (g ∘ f) φ := by
  rw [ren, ren, ren, sub_sub]
  congr 1
  funext x; rcases x <;> rfl

theorem up_ren {X Y : Type*} {n : ℕ} (f : X → Y) :
    up (L := L) (Sum.elim (fun x => .var (.inl (f x))) fun i : Fin n => .var (.inr i)) =
      Sum.elim (fun x => .var (.inl (f x))) fun i : Fin (n + 1) => .var (.inr i) := by
  funext x
  rcases x with a | i
  · rfl
  · refine Fin.lastCases ?_ (fun i => ?_) i <;> simp [up, ext, wkv, Term.subst]

theorem incl_not {k j : ℕ} (hjk : j ≤ k) (φ : L.BoundedFormula (Level L α k) 1) (x : Level L α j) :
    incl j x ≠ .inr ⟨k, φ⟩ := by
  induction j with
  | zero => exact Sum.inl_ne_inr
  | succ j ih =>
    rcases x with x | ψ
    · exact ih (by omega) x
    · intro h
      have := congrArg Sigma.fst (Sum.inr_injective h)
      simp only at this
      omega

theorem noOcc_ren {X : Type*} {n : ℕ} (f : X → α) {c : α} (hc : ∀ x, f x ≠ c)
    (φ : L.BoundedFormula X n) : NoOcc c (ren f φ) := by
  intro m σ τ h
  rw [ren, sub_sub, sub_sub]
  congr 1
  funext x
  rcases x with x | i
  · exact h _ fun h' => hc x (Sum.inl_injective h')
  · exact h _ Sum.inr_ne_inl

/-- Every formula over all variables comes from some level. -/
theorem exists_level {n : ℕ} (φ : L.BoundedFormula (Wit L α) n) :
    ∃ k, ∃ ψ : L.BoundedFormula (Level L α k) n, ren (incl k) ψ = φ := by
  have hup {k l : ℕ} (hkl : k ≤ l) : ∃ f : Level L α k → Level L α l, incl l ∘ f = incl k := by
    induction l, hkl using Nat.le_induction with
    | base => exact ⟨id, rfl⟩
    | succ l _ ih =>
      obtain ⟨f, hf⟩ := ih
      exact ⟨fun x => .inl (f x), hf⟩
  have hform {n k l : ℕ} (hkl : k ≤ l) (ψ : L.BoundedFormula (Level L α k) n) :
      ∃ ψ' : L.BoundedFormula (Level L α l) n, ren (incl l) ψ' = ren (incl k) ψ := by
    obtain ⟨f, hf⟩ := hup hkl
    exact ⟨ren f ψ, by rw [ren_ren, hf]⟩
  let R (k n : ℕ) : Level L α k ⊕ Fin n → L.Term (Wit L α ⊕ Fin n) :=
    Sum.elim (fun x => .var (.inl (incl k x))) fun i => .var (.inr i)
  have htermup {n k l : ℕ} (hkl : k ≤ l) (t : L.Term (Level L α k ⊕ Fin n)) :
      ∃ t' : L.Term (Level L α l ⊕ Fin n), t'.subst (R l n) = t.subst (R k n) := by
    obtain ⟨f, hf⟩ := hup hkl
    refine ⟨t.subst (Sum.elim (fun x => .var (.inl (f x))) fun i => .var (.inr i)), ?_⟩
    rw [term_subst_subst]
    congr 1
    funext x
    rcases x with x | i
    · exact congrArg (fun y => (Term.var (Sum.inl y) : L.Term (Wit L α ⊕ Fin n))) (congrFun hf x)
    · rfl
  have hterm {n : ℕ} (t : L.Term (Wit L α ⊕ Fin n)) :
      ∃ k, ∃ t' : L.Term (Level L α k ⊕ Fin n), t'.subst (R k n) = t := by
    induction t with
    | var x =>
      rcases x with (a | ⟨k, φ⟩) | i
      · exact ⟨0, .var (.inl a), rfl⟩
      · exact ⟨k + 1, .var (.inl (.inr φ)), rfl⟩
      · exact ⟨0, .var (.inr i), rfl⟩
    | func f ts ih =>
      choose k ts' h using ih
      choose us hus using fun i => htermup (Finset.le_sup (f := k) (Finset.mem_univ i)) (ts' i)
      refine ⟨Finset.univ.sup k, .func f us, ?_⟩
      simp only [Term.subst, hus, h]
  induction φ with
  | falsum => exact ⟨0, .falsum, rfl⟩
  | equal t u =>
    obtain ⟨k, t', ht⟩ := hterm t
    obtain ⟨l, u', hu⟩ := hterm u
    obtain ⟨t'', ht'⟩ := htermup (le_max_left k l) t'
    obtain ⟨u'', hu'⟩ := htermup (le_max_right k l) u'
    refine ⟨max k l, .equal t'' u'', ?_⟩
    change BoundedFormula.equal (t''.subst (R _ _)) (u''.subst (R _ _)) = _
    rw [ht', hu', ht, hu]
  | rel S ts =>
    choose k ts' h using fun i => hterm (ts i)
    choose us hus using fun i => htermup (Finset.le_sup (f := k) (Finset.mem_univ i)) (ts' i)
    refine ⟨Finset.univ.sup k, .rel S us, ?_⟩
    change BoundedFormula.rel S (fun i => (us i).subst (R _ _)) = _
    simp only [hus, h]
  | imp φ ψ h1 h2 =>
    obtain ⟨k, φ', h1⟩ := h1
    obtain ⟨l, ψ', h2⟩ := h2
    obtain ⟨φ'', h3⟩ := hform (le_max_left k l) φ'
    obtain ⟨ψ'', h4⟩ := hform (le_max_right k l) ψ'
    refine ⟨max k l, φ''.imp ψ'', ?_⟩
    change (ren _ φ'').imp (ren _ ψ'') = _
    rw [h3, h4, h1, h2]
  | all φ ih =>
    obtain ⟨k, φ', h⟩ := ih
    refine ⟨k, φ'.all, ?_⟩
    rw [← h]
    change BoundedFormula.all (sub φ' _ (up _)) = _
    rw [up_ren]; rfl

/-- The Henkin formula of a witness. -/
def henkin (c : Σ k, L.BoundedFormula (Level L α k) 1) : L.BoundedFormula (Wit L α) 0 :=
  (inst (ren (incl c.1) c.2) (.var (.inl (.inr c)))).imp (ren (incl c.1) c.2).all

theorem noOcc_henkin {c d : Σ k, L.BoundedFormula (Level L α k) 1} (hd : d.1 ≤ c.1) (hne : d ≠ c) :
    NoOcc (Sum.inr c : Wit L α) (henkin d) := by
  have h1 : NoOcc (Sum.inr c : Wit L α) (ren (incl d.1) d.2) :=
    noOcc_ren _ (fun x => incl_not hd c.2 x) d.2
  intro m σ τ h
  have h2 : up σ = up τ ∨ ∀ x, x ≠ .inl (Sum.inr c) → up σ x = up τ x := Or.inr fun x hx => by
    rcases x with a | i
    · simp only [up, ext, Sum.elim_inl]
      rw [h _ fun h' => hx (by rw [Sum.inl_injective h'])]
    · obtain rfl : i = Fin.last 0 := Fin.ext (by omega)
      simp only [up, ext, Sum.elim_inr, Fin.snoc_last]
  have h3 : sub (ren (incl d.1) d.2) (m + 1) (up σ) = sub (ren (incl d.1) d.2) (m + 1) (up τ) :=
    h2.elim (fun h => by rw [h]) fun h => h1 _ _ _ h
  simp only [henkin, sub, sub_inst, h3, Term.subst]
  rw [h _ fun h' => hne (Sum.inr_injective (Sum.inl_injective h'))]

/-- All Henkin formulas together can be added to a consistent set. -/
theorem consistent_henkin {Γ : Set (L.BoundedFormula α 0)} (h : Consistent Γ) :
    Consistent (ren (fun a => (.inl ⟨a⟩ : Wit L α)) '' Γ ∪ range henkin) := by
  classical
  set Γ' := ren (fun a => (.inl ⟨a⟩ : Wit L α)) '' Γ with hΓ'
  have h0 : Consistent Γ' := by
    intro hp
    let σ : Wit L α ⊕ Fin 0 → L.Term (α ⊕ Fin 1) := Sum.elim
      (Sum.elim (fun a => .var (.inl a.down)) fun _ => .var (.inr 0)) fun i => i.elim0
    have h1 := hp.sub σ
    have h2 : (fun ψ => sub ψ 1 σ) '' Γ' = wk '' Γ := by
      rw [hΓ', image_image]
      refine image_congr fun ψ _ => ?_
      rw [ren, sub_sub, wk]
      congr 1
      funext x
      rcases x with a | i
      · rfl
      · exact i.elim0
    rw [h2] at h1
    exact h (.impE .nonempty (.allI h1))
  have hfin (S : Finset (Σ k, L.BoundedFormula (Level L α k) 1)) : Consistent (Γ' ∪ henkin '' ↑S) := by
    induction S using Finset.strongInduction with
    | H S ih =>
    rcases S.eq_empty_or_nonempty with rfl | hne
    · simpa using h0
    obtain ⟨c, hc, hmax⟩ := S.exists_max_image (fun c => c.1) hne
    have h1 := ih (S.erase c) (Finset.erase_ssubset hc)
    have h2 := consistent_insert (Γ := Γ' ∪ henkin '' ↑(S.erase c)) (φ := ren (incl c.1) c.2)
      (c := Sum.inr c) (by
        rintro _ (⟨ψ, -, rfl⟩ | ⟨d, hd, rfl⟩)
        · exact noOcc_ren _ (fun x => Sum.inl_ne_inr) ψ
        · rw [Finset.mem_coe, Finset.mem_erase] at hd
          exact noOcc_henkin (hmax d hd.2) hd.1)
      (noOcc_ren _ (fun x => incl_not le_rfl c.2 x) c.2) h1
    have h3 : insert (henkin c) (Γ' ∪ henkin '' ↑(S.erase c)) = Γ' ∪ henkin '' ↑S := by
      rw [← union_insert, ← image_insert_eq, ← Finset.coe_insert, Finset.insert_erase hc]
    rw [← h3]; exact h2
  intro hp
  obtain ⟨Δ, h1, h2, h3⟩ := hp.finite
  obtain ⟨T, hT, hTf, hTe⟩ := exists_subset_image_finite_and.1
    ⟨Δ ∩ range henkin, by rw [image_univ]; exact inter_subset_right, h2.inter_of_left _, rfl⟩
  refine hfin hTf.toFinset (h3.mono fun ψ hψ => ?_)
  rcases h1 hψ with h4 | h4
  · exact Or.inl h4
  · right
    rw [Finite.coe_toFinset, ← hTe]; exact ⟨hψ, h4⟩

end Henkin

/-- Model existence: a consistent set of formulas is satisfied in some nonempty structure. -/
theorem exists_model {Γ : Set (L.BoundedFormula α 0)} (h : Consistent Γ) :
    ∃ (M : Type (max u v w)) (_ : L.Structure M) (_ : Nonempty M) (x : α → M),
      ∀ φ ∈ Γ, φ.Realize x default := by
  obtain ⟨Δ, hΔ, hcon, hmax⟩ := exists_maximal (consistent_henkin h)
  have hwit (φ : L.BoundedFormula (Wit L α) 1) : ∃ t, Prov Δ ((inst φ t).imp φ.all) := by
    obtain ⟨k, ψ, rfl⟩ := exists_level φ
    exact ⟨_, .hyp (hΔ (Or.inr ⟨⟨k, ψ⟩, rfl⟩))⟩
  let M := Quotient (termSetoid Δ)
  obtain ⟨t, -⟩ := hwit .falsum
  refine ⟨M, inferInstance, ⟨Quotient.mk _ t⟩, fun a => Quotient.mk _ (.var (.inl (.inl ⟨a⟩))), ?_⟩
  intro φ hφ
  have h1 : Prov Δ (ren (fun a => (.inl ⟨a⟩ : Wit L α)) φ) := .hyp (hΔ (Or.inl ⟨φ, hφ, rfl⟩))
  have h2 := (truth Δ hcon hmax hwit (ren (fun a => (.inl ⟨a⟩ : Wit L α)) φ) .var).2
    (by rw [sub_var]; exact h1)
  rw [ren, realize_sub] at h2
  exact (iff_of_eq (congrArg₂ (φ.Realize (M := M)) rfl (Subsingleton.elim _ _))).1 h2

/-- Q902052, **Gödel's completeness theorem**: for a first-order language `L` of any size, a formula `φ`
has a formal proof from a set `Γ` of formulas (with free variables from `α`) if and only if `φ` holds in
every nonempty structure and for every assignment of the variables that satisfies `Γ`. -/
theorem completeness (Γ : Set (L.Formula α)) (φ : L.Formula α) :
    Prov Γ φ ↔ ∀ (M : Type (max u v w)) [L.Structure M] [Nonempty M] (x : α → M),
      (∀ ψ ∈ Γ, ψ.Realize x) → φ.Realize x := by
  constructor
  · intro h M _ _ x hx
    exact soundness h x default hx
  · intro h
    refine .raa (not_not.1 fun hcon => ?_)
    obtain ⟨M, _, _, x, hx⟩ := exists_model (Γ := insert (φ.imp .falsum) Γ) hcon
    exact hx _ (mem_insert _ _) (h M x fun ψ hψ => hx ψ (mem_insert_of_mem _ hψ))

/-- Q902052, **Gödel's completeness theorem** for theories: a sentence is a semantic consequence of a
theory `T`, in the sense of Mathlib, if and only if it has a formal proof from `T`. -/
theorem completeness_theory (T : L.Theory) (φ : L.Sentence) : T ⊨ᵇ φ ↔ Prov T φ := by
  rw [completeness]
  constructor
  · intro h M _ _ x hx
    have hM : M ⊨ T := ⟨fun ψ hψ => by
      have := hx ψ hψ
      rwa [Subsingleton.elim x default] at this⟩
    have h1 := h (Theory.ModelType.of T M) x default
    exact h1
  · intro h M x xs
    have h1 := h M x fun ψ hψ => by
      have h2 : ψ.Realize (default : Empty → M) := Theory.realize_sentence_of_mem T hψ
      rwa [Subsingleton.elim x default]
    rwa [Subsingleton.elim xs default]

/-- **Model existence theorem**: a theory has a model if and only if it proves no contradiction. -/
theorem satisfiable_iff_consistent (T : L.Theory) : T.IsSatisfiable ↔ Consistent T := by
  constructor
  · rintro ⟨M⟩ h
    exact soundness (M := M) h default default fun ψ hψ => Theory.realize_sentence_of_mem T hψ
  · intro h
    obtain ⟨M, _, _, x, hx⟩ := exists_model h
    have hM : M ⊨ T := ⟨fun ψ hψ => by
      have := hx ψ hψ
      rwa [Subsingleton.elim x default] at this⟩
    exact Theory.Model.isSatisfiable M

end Thousand.LogicCompleteness
