import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Set.Lattice
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Tactic

/-! # Codd's theorem: relational algebra and relational calculus -/

namespace Thousand.Codd

/-- `ι` is the set of the relation names of the database schema, `ar r` the number of columns of the relation `r`, and `D` is the set of all possible values. A database gives a finite table for every relation name. -/
abbrev Database {ι : Type*} (ar : ι → ℕ) (D : Type*) := ∀ r, Finset (Fin (ar r) → D)

section

variable {ι : Type*} (ar : ι → ℕ) (D : Type*)

/-- The expressions of the relational algebra whose value is a table with `n` columns. -/
inductive Algebra : ℕ → Type _
  /-- A table of the database. -/
  | rel (r : ι) : Algebra (ar r)
  /-- The table with the one given row. -/
  | row {n : ℕ} (v : Fin n → D) : Algebra n
  /-- The union of two tables. -/
  | union {n : ℕ} (a b : Algebra n) : Algebra n
  /-- The difference of two tables. -/
  | diff {n : ℕ} (a b : Algebra n) : Algebra n
  /-- The Cartesian product of two tables. -/
  | prod {n m : ℕ} (a : Algebra n) (b : Algebra m) : Algebra (n + m)
  /-- Projection (also with permutation or repetition of the columns): the new column `i` is the old column `f i`. -/
  | proj {n m : ℕ} (f : Fin m → Fin n) (a : Algebra n) : Algebra m
  /-- The selection of the rows with equal entries in the columns `i` and `j`. -/
  | selectEq {n : ℕ} (i j : Fin n) (a : Algebra n) : Algebra n
  /-- The selection of the rows with the entry `d` in the column `i`. -/
  | selectConst {n : ℕ} (i : Fin n) (d : D) (a : Algebra n) : Algebra n

/-- The formulas of the relational calculus (first order logic with the relation names, equality, and constants for all the values) with the free variables `0, …, n - 1`. A term is a variable or a constant. In `ex φ` the variable `0` of `φ` is bound. -/
inductive Calculus : ℕ → Type _
  /-- The terms form a row of the table `r`. -/
  | rel {n : ℕ} (r : ι) (t : Fin (ar r) → Fin n ⊕ D) : Calculus n
  /-- Two terms are equal. -/
  | eq {n : ℕ} (s t : Fin n ⊕ D) : Calculus n
  /-- Negation. -/
  | not {n : ℕ} (φ : Calculus n) : Calculus n
  /-- Conjunction. -/
  | and {n : ℕ} (φ ψ : Calculus n) : Calculus n
  /-- The existential quantifier. -/
  | ex {n : ℕ} (φ : Calculus (n + 1)) : Calculus n

end

variable {ι : Type*} {ar : ι → ℕ} {D : Type*}

/-- The value of an expression of the relational algebra. -/
def Algebra.eval (I : Database ar D) : ∀ {n : ℕ}, Algebra ar D n → Set (Fin n → D)
  | _, .rel r => (I r : Set (Fin (ar r) → D))
  | _, .row v => {v}
  | _, .union a b => a.eval I ∪ b.eval I
  | _, .diff a b => a.eval I \ b.eval I
  | _, .prod a b => {v | ∃ x ∈ a.eval I, ∃ y ∈ b.eval I, v = Fin.append x y}
  | _, .proj f a => {v | ∃ x ∈ a.eval I, v = x ∘ f}
  | _, .selectEq i j a => {v | v ∈ a.eval I ∧ v i = v j}
  | _, .selectConst i d a => {v | v ∈ a.eval I ∧ v i = d}

/-- The value of a term. -/
def val {n : ℕ} (v : Fin n → D) : Fin n ⊕ D → D := Sum.elim v id

/-- The truth of a formula, where the quantifiers range over the set `A` of values. -/
def Calculus.Sat (A : Set D) (I : Database ar D) : ∀ {n : ℕ}, Calculus ar D n → (Fin n → D) → Prop
  | _, .rel r t, v => (fun i => val v (t i)) ∈ I r
  | _, .eq s t, v => val v s = val v t
  | _, .not φ, v => ¬ φ.Sat A I v
  | _, .and φ ψ, v => φ.Sat A I v ∧ ψ.Sat A I v
  | _, .ex φ, v => ∃ x ∈ A, φ.Sat A I (Fin.cons x v)

/-- The constants in a term. -/
def tconsts {n : ℕ} : Fin n ⊕ D → Set D := Sum.elim (fun _ => ∅) fun d => {d}

/-- The constants in a formula. -/
def Calculus.consts : ∀ {n : ℕ}, Calculus ar D n → Set D
  | _, .rel _ t => ⋃ i, tconsts (t i)
  | _, .eq s t => tconsts s ∪ tconsts t
  | _, .not φ => φ.consts
  | _, .and φ ψ => φ.consts ∪ ψ.consts
  | _, .ex φ => φ.consts

/-- The values that occur in the database. -/
def values (I : Database ar D) : Set D := {d | ∃ r, ∃ v ∈ I r, ∃ i, v i = d}

/-- The answer to the query `φ` when the variables range over the set `A`. -/
def Calculus.answerIn (A : Set D) (φ : Calculus ar D n) (I : Database ar D) : Set (Fin n → D) := {v | (∀ i, v i ∈ A) ∧ φ.Sat A I v}

/-- The answer to the query `φ`: the tuples of arbitrary values for which `φ` is true. -/
def Calculus.answer (φ : Calculus ar D n) (I : Database ar D) : Set (Fin n → D) := φ.answerIn Set.univ I

/-- A query is domain independent if the answer depends only on the database: it is the same for every nonempty range of the variables that contains the constants of the query and the values in the database. -/
def Calculus.DomainIndependent (φ : Calculus ar D n) : Prop := ∀ (I : Database ar D) (A : Set D), A.Nonempty → φ.consts ∪ values I ⊆ A → φ.answerIn A I = φ.answer I

/-! ### From the calculus to the algebra -/

/-- A query that is the value of an expression of the algebra. -/
def Expr (Q : Database ar D → Set (Fin n → D)) : Prop := ∃ e : Algebra ar D n, ∀ I, e.eval I = Q I

theorem Expr.congr {Q Q' : Database ar D → Set (Fin n → D)} (h : Expr Q) (h' : ∀ I, Q I = Q' I) : Expr Q' := by
  obtain ⟨e, he⟩ := h; exact ⟨e, fun I => (he I).trans (h' I)⟩

theorem Expr.diff {Q Q' : Database ar D → Set (Fin n → D)} (h : Expr Q) (h' : Expr Q') : Expr fun I => Q I \ Q' I := by
  obtain ⟨e, he⟩ := h; obtain ⟨e', he'⟩ := h'; exact ⟨.diff e e', fun I => by rw [Algebra.eval, he, he']⟩

theorem Expr.union {Q Q' : Database ar D → Set (Fin n → D)} (h : Expr Q) (h' : Expr Q') : Expr fun I => Q I ∪ Q' I := by
  obtain ⟨e, he⟩ := h; obtain ⟨e', he'⟩ := h'; exact ⟨.union e e', fun I => by rw [Algebra.eval, he, he']⟩

theorem Expr.inter {Q Q' : Database ar D → Set (Fin n → D)} (h : Expr Q) (h' : Expr Q') : Expr fun I => Q I ∩ Q' I :=
  (h.diff (h.diff h')).congr fun _ => Set.diff_diff_right_self _ _

theorem Expr.empty [Nonempty D] : Expr fun _ : Database ar D => (∅ : Set (Fin n → D)) :=
  ⟨.diff (.row fun _ => Classical.arbitrary D) (.row fun _ => Classical.arbitrary D), fun _ => Set.diff_self⟩

theorem Expr.biUnion [Nonempty D] {κ : Type*} (s : Finset κ) {Q : κ → Database ar D → Set (Fin n → D)} (h : ∀ i ∈ s, Expr (Q i)) : Expr fun I => ⋃ i ∈ s, Q i I := by
  classical
  induction s using Finset.induction_on with
  | empty => exact Expr.empty.congr fun I => by simp
  | insert a s ha ih =>
    exact ((h a (Finset.mem_insert_self _ _)).union (ih fun i hi => h i (Finset.mem_insert_of_mem hi))).congr fun I => by rw [Finset.set_biUnion_insert]

theorem Expr.select {κ : Type*} (s : Finset κ) {Q : Database ar D → Set (Fin n → D)} (h : Expr Q) {P : κ → (Fin n → D) → Prop}
    (hP : ∀ i, (∃ a b, ∀ v, P i v ↔ v a = v b) ∨ ∃ a d, ∀ v, P i v ↔ v a = d) : Expr fun I => {v | v ∈ Q I ∧ ∀ i ∈ s, P i v} := by
  classical
  induction s using Finset.induction_on with
  | empty => exact h.congr fun I => by simp
  | insert a s ha ih =>
    obtain ⟨e, he⟩ := ih
    rcases hP a with ⟨x, y, hxy⟩ | ⟨x, d, hxd⟩
    · refine ⟨.selectEq x y e, fun I => ?_⟩
      ext v; simp only [Algebra.eval, he, Set.mem_setOf_eq, Finset.forall_mem_insert, hxy]; tauto
    · refine ⟨.selectConst x d e, fun I => ?_⟩
      ext v; simp only [Algebra.eval, he, Set.mem_setOf_eq, Finset.forall_mem_insert, hxd]; tauto

theorem tconsts_finite (t : Fin n ⊕ D) : (tconsts t).Finite := by
  rcases t with i | d
  · exact Set.finite_empty
  · exact Set.finite_singleton d

theorem Calculus.consts_finite : ∀ {n : ℕ} (φ : Calculus ar D n), φ.consts.Finite
  | _, .rel _ t => Set.finite_iUnion fun i => tconsts_finite (t i)
  | _, .eq s t => (tconsts_finite s).union (tconsts_finite t)
  | _, .not φ => φ.consts_finite
  | _, .and φ ψ => φ.consts_finite.union ψ.consts_finite
  | _, .ex φ => φ.consts_finite

/-- The values in the database and finitely many constants are the value of an expression. -/
theorem Expr.range [Nonempty D] [Finite ι] {C : Set D} (hC : C.Finite) : Expr fun I : Database ar D => {v : Fin 1 → D | v 0 ∈ C ∪ values I} := by
  classical
  haveI := Fintype.ofFinite ι
  have h1 : Expr fun _ : Database ar D => ⋃ d ∈ hC.toFinset, ({fun _ => d} : Set (Fin 1 → D)) := Expr.biUnion _ fun d _ => ⟨.row fun _ => d, fun _ => rfl⟩
  have h2 : Expr fun I : Database ar D => ⋃ x ∈ (Finset.univ : Finset (Σ r, Fin (ar r))), {v : Fin 1 → D | ∃ w ∈ (I x.1 : Set (Fin (ar x.1) → D)), v = w ∘ fun _ => x.2} :=
    Expr.biUnion _ fun x _ => ⟨.proj (fun _ => x.2) (.rel x.1), fun _ => rfl⟩
  refine (h1.union h2).congr fun I => ?_
  ext v
  simp only [Set.mem_union, Set.mem_iUnion, Set.Finite.mem_toFinset, Set.mem_singleton_iff, Finset.mem_univ, Set.mem_setOf_eq, values, exists_prop, true_and, Finset.mem_coe]
  refine or_congr ⟨?_, fun h => ⟨v 0, h, funext fun i => by rw [Subsingleton.elim i 0]⟩⟩ ⟨?_, ?_⟩
  · rintro ⟨d, hd, rfl⟩; exact hd
  · rintro ⟨⟨r, i⟩, w, hw, rfl⟩; exact ⟨r, w, hw, i, rfl⟩
  · rintro ⟨r, w, hw, i, h⟩; exact ⟨⟨r, i⟩, w, hw, funext fun j => by rw [Subsingleton.elim j 0]; exact h.symm⟩

theorem append_mem {m n : ℕ} {A : Set D} {x : Fin m → D} {y : Fin n → D} : (∀ i, Fin.append x y i ∈ A) ↔ (∀ i, x i ∈ A) ∧ ∀ i, y i ∈ A := by
  constructor
  · intro h; exact ⟨fun i => by simpa using h (Fin.castAdd n i), fun i => by simpa using h (Fin.natAdd m i)⟩
  · rintro ⟨h1, h2⟩ i
    refine Fin.addCases (fun i => ?_) (fun i => ?_) i
    · rw [Fin.append_left]; exact h1 i
    · rw [Fin.append_right]; exact h2 i

theorem split {m n : ℕ} (v : Fin (m + n) → D) : ∃ x y, v = Fin.append x y :=
  ⟨fun i => v (Fin.castAdd n i), fun i => v (Fin.natAdd m i), (Fin.append_castAdd_natAdd).symm⟩

theorem Expr.power {A : Database ar D → Set D} (h : Expr fun I => {v : Fin 1 → D | v 0 ∈ A I}) : ∀ n, Expr fun I => {v : Fin n → D | ∀ i, v i ∈ A I}
  | 0 => ⟨.row Fin.elim0, fun I => by ext v; simp [Algebra.eval, Subsingleton.elim v Fin.elim0]⟩
  | n + 1 => by
    obtain ⟨e, he⟩ := Expr.power h n
    obtain ⟨e', he'⟩ := h
    refine ⟨.prod e e', fun I => ?_⟩
    ext v
    simp only [Algebra.eval, he, he', Set.mem_setOf_eq]
    constructor
    · rintro ⟨x, hx, y, hy, rfl⟩
      exact append_mem.2 ⟨hx, fun i => by rw [Subsingleton.elim i 0]; exact hy⟩
    · intro hv
      obtain ⟨x, y, rfl⟩ := split v
      have := append_mem.1 hv
      exact ⟨x, this.1, y, this.2 0, rfl⟩

/-- Every formula with the variables restricted to the values of the database and to finitely many constants is the value of an expression. -/
theorem Expr.sat [Nonempty D] [Finite ι] {C : Set D} (hC : C.Finite) : ∀ {n : ℕ} (φ : Calculus ar D n), Expr fun I => φ.answerIn (C ∪ values I) I
  | n, .rel r t => by
    obtain ⟨e, he⟩ := Expr.power (Expr.range (ar := ar) hC) n
    have h1 : Expr fun I : Database ar D => {v : Fin (n + ar r) → D | ∃ x ∈ {v : Fin n → D | ∀ i, v i ∈ C ∪ values I}, ∃ y ∈ (I r : Set (Fin (ar r) → D)), v = Fin.append x y} :=
      ⟨.prod e (.rel r), fun I => by simp only [Algebra.eval, he]⟩
    obtain ⟨e', he'⟩ := h1.select (Finset.univ : Finset (Fin (ar r))) (P := fun i v => val (fun j => v (Fin.castAdd _ j)) (t i) = v (Fin.natAdd n i)) fun i => by
      rcases t i with j | d
      · exact .inl ⟨_, _, fun v => Iff.rfl⟩
      · exact .inr ⟨Fin.natAdd n i, d, fun v => eq_comm⟩
    refine ⟨.proj (Fin.castAdd (ar r)) e', fun I => ?_⟩
    ext v
    simp only [Algebra.eval, he', Set.mem_setOf_eq, Calculus.answerIn, Calculus.Sat, Finset.mem_univ, true_imp_iff]
    constructor
    · rintro ⟨_, ⟨⟨x, hx, y, hy, rfl⟩, h2⟩, rfl⟩
      have e1 : (Fin.append x y) ∘ Fin.castAdd (ar r) = x := funext fun i => Fin.append_left _ _ _
      have e2 : (fun j => Fin.append x y (Fin.castAdd _ j)) = x := e1
      rw [e1]
      refine ⟨hx, ?_⟩
      have : (fun i => val x (t i)) = y := funext fun i => by have := h2 i; rw [e2, Fin.append_right] at this; exact this
      rw [this]; exact hy
    · rintro ⟨h1, h2⟩
      refine ⟨_, ⟨⟨v, h1, _, h2, rfl⟩, fun i => ?_⟩, funext fun i => (Fin.append_left _ _ _).symm⟩
      rw [Fin.append_right]; simp only [Fin.append_left]
  | n, .eq s t => by
    have hp := Expr.power (Expr.range (ar := ar) hC) n
    by_cases h : ∃ a b : D, s = .inr a ∧ t = .inr b
    · obtain ⟨a, b, rfl, rfl⟩ := h
      by_cases hab : a = b
      · exact hp.congr fun I => by ext v; simp [Calculus.answerIn, Calculus.Sat, val, hab]
      · exact Expr.empty.congr fun I => by ext v; simp [Calculus.answerIn, Calculus.Sat, val, hab]
    · refine (hp.select (Finset.univ : Finset Unit) (P := fun _ v => val v s = val v t) fun _ => ?_).congr fun I => by ext v; simp [Calculus.answerIn, Calculus.Sat]
      rcases s with i | a <;> rcases t with j | b
      · exact .inl ⟨i, j, fun v => Iff.rfl⟩
      · exact .inr ⟨i, b, fun v => Iff.rfl⟩
      · exact .inr ⟨j, a, fun v => eq_comm⟩
      · exact absurd ⟨a, b, rfl, rfl⟩ h
  | n, .not φ => ((Expr.power (Expr.range (ar := ar) hC) n).diff (Expr.sat hC φ)).congr fun I => by
      ext v; simp only [Calculus.answerIn, Calculus.Sat, Set.mem_diff, Set.mem_setOf_eq]; tauto
  | n, .and φ ψ => ((Expr.sat hC φ).inter (Expr.sat hC ψ)).congr fun I => by
      ext v; simp only [Calculus.answerIn, Calculus.Sat, Set.mem_inter_iff, Set.mem_setOf_eq]; tauto
  | n, .ex φ => by
    obtain ⟨e, he⟩ := Expr.sat hC φ
    refine ⟨.proj Fin.succ e, fun I => ?_⟩
    ext v
    simp only [Algebra.eval, he, Calculus.answerIn, Calculus.Sat, Set.mem_setOf_eq]
    constructor
    · rintro ⟨x, ⟨h1, h2⟩, rfl⟩
      refine ⟨fun i => h1 _, x 0, h1 0, ?_⟩
      rwa [show (Fin.cons (x 0) (x ∘ Fin.succ) : Fin (n + 1) → D) = x from Fin.cons_self_tail x]
    · rintro ⟨h1, a, ha, h2⟩
      exact ⟨Fin.cons a v, ⟨fun i => Fin.cases ha h1 i, h2⟩, funext fun i => by rw [Function.comp_apply, Fin.cons_succ]⟩

/-! ### From the algebra to the calculus -/

/-- Renaming of the free variables. -/
def Calculus.rename : ∀ {n m : ℕ}, (Fin n → Fin m) → Calculus ar D n → Calculus ar D m
  | _, _, ρ, .rel r t => .rel r fun i => Sum.map ρ id (t i)
  | _, _, ρ, .eq s t => .eq (Sum.map ρ id s) (Sum.map ρ id t)
  | _, _, ρ, .not φ => .not (φ.rename ρ)
  | _, _, ρ, .and φ ψ => .and (φ.rename ρ) (ψ.rename ρ)
  | _, _, ρ, .ex φ => .ex (φ.rename (Fin.cons 0 fun i => (ρ i).succ))

theorem val_map {n m : ℕ} (ρ : Fin n → Fin m) (v : Fin m → D) (t : Fin n ⊕ D) : val v (Sum.map ρ id t) = val (v ∘ ρ) t := by
  rcases t with i | d <;> rfl

theorem tconsts_map {n m : ℕ} (ρ : Fin n → Fin m) (t : Fin n ⊕ D) : tconsts (Sum.map ρ id t) = tconsts t := by
  rcases t with i | d <;> rfl

theorem Calculus.sat_rename (A : Set D) (I : Database ar D) : ∀ {n m : ℕ} (ρ : Fin n → Fin m) (φ : Calculus ar D n) (v : Fin m → D), (φ.rename ρ).Sat A I v ↔ φ.Sat A I (v ∘ ρ)
  | _, _, ρ, .rel r t, v => by simp only [rename, Sat, val_map]
  | _, _, ρ, .eq s t, v => by simp only [rename, Sat, val_map]
  | _, _, ρ, .not φ, v => by simp only [rename, Sat, sat_rename A I ρ φ]
  | _, _, ρ, .and φ ψ, v => by simp only [rename, Sat, sat_rename A I ρ φ, sat_rename A I ρ ψ]
  | n, m, ρ, .ex φ, v => by
    simp only [rename, Sat, sat_rename A I _ φ]
    refine exists_congr fun x => and_congr_right fun _ => ?_
    have : (Fin.cons x v : Fin (m + 1) → D) ∘ (Fin.cons 0 fun i => (ρ i).succ : Fin (n + 1) → Fin (m + 1)) = Fin.cons x (v ∘ ρ) := by
      funext i; refine Fin.cases ?_ (fun i => ?_) i <;> simp
    rw [this]

theorem Calculus.consts_rename : ∀ {n m : ℕ} (ρ : Fin n → Fin m) (φ : Calculus ar D n), (φ.rename ρ).consts = φ.consts
  | _, _, ρ, .rel r t => by simp only [rename, consts, tconsts_map]
  | _, _, ρ, .eq s t => by simp only [rename, consts, tconsts_map]
  | _, _, ρ, .not φ => by simp only [rename, consts, consts_rename ρ φ]
  | _, _, ρ, .and φ ψ => by simp only [rename, consts, consts_rename ρ φ, consts_rename ρ ψ]
  | _, _, ρ, .ex φ => by simp only [rename, consts, consts_rename _ φ]

/-- Several existential quantifiers. -/
theorem exists_block {m : ℕ} : ∀ (n : ℕ) (φ : Calculus ar D (n + m)), ∃ ψ : Calculus ar D m, ψ.consts = φ.consts ∧
    ∀ A I v, ψ.Sat A I v ↔ ∃ u : Fin n → D, (∀ i, u i ∈ A) ∧ φ.Sat A I (Fin.append u v)
  | 0, φ => by
    refine ⟨φ.rename (Fin.cast (Nat.zero_add m)), Calculus.consts_rename _ _, fun A I v => ?_⟩
    rw [Calculus.sat_rename]
    have : ∀ u : Fin 0 → D, v ∘ Fin.cast (Nat.zero_add m) = Fin.append u v := fun u => by
      funext i
      refine Fin.addCases (fun i => i.elim0) (fun i => ?_) i
      rw [Fin.append_right]; simp
    constructor
    · intro h; exact ⟨Fin.elim0, fun i => i.elim0, by rw [← this]; exact h⟩
    · rintro ⟨u, -, h⟩; rw [this u]; exact h
  | n + 1, φ => by
    let σ : Fin (n + 1 + m) → Fin (n + m + 1) := Fin.addCases (fun i => Fin.cases 0 (fun i => (Fin.castAdd m i).succ) i) fun j => (Fin.natAdd n j).succ
    obtain ⟨ψ, h1, h2⟩ := exists_block n (.ex (φ.rename σ))
    refine ⟨ψ, h1.trans (Calculus.consts_rename σ φ), fun A I v => ?_⟩
    have hσ : ∀ (x : D) (u : Fin n → D), (Fin.cons x (Fin.append u v) : Fin (n + m + 1) → D) ∘ σ = Fin.append (Fin.cons x u : Fin (n + 1) → D) v := by
      intro x u; funext i
      refine Fin.addCases (fun i => ?_) (fun j => ?_) i
      · rw [Fin.append_left, Function.comp_apply]; simp only [σ, Fin.addCases_left]
        refine Fin.cases ?_ (fun i => ?_) i
        · simp
        · simp only [Fin.cases_succ, Fin.cons_succ, Fin.append_left]
      · rw [Fin.append_right, Function.comp_apply]; simp only [σ, Fin.addCases_right, Fin.cons_succ, Fin.append_right]
    rw [h2]
    simp only [Calculus.Sat, Calculus.sat_rename, hσ]
    constructor
    · rintro ⟨u, hu, x, hx, h⟩; exact ⟨Fin.cons x u, fun i => Fin.cases hx hu i, h⟩
    · rintro ⟨u, hu, h⟩
      refine ⟨fun i => u i.succ, fun i => hu _, u 0, hu 0, ?_⟩
      rwa [show (Fin.cons (u 0) fun i => u i.succ : Fin (n + 1) → D) = u from Fin.cons_self_tail u]

/-- A finite conjunction of equations between terms. -/
theorem exists_eqs {n : ℕ} {κ : Type*} (s : Finset κ) (a b : κ → Fin n ⊕ D) (φ : Calculus ar D n) :
    ∃ ψ : Calculus ar D n, ψ.consts = φ.consts ∪ ⋃ i ∈ s, (tconsts (a i) ∪ tconsts (b i)) ∧ ∀ A I v, ψ.Sat A I v ↔ φ.Sat A I v ∧ ∀ i ∈ s, val v (a i) = val v (b i) := by
  classical
  induction s using Finset.induction_on with
  | empty => exact ⟨φ, by simp, by simp⟩
  | insert x s hx ih =>
    obtain ⟨ψ, h1, h2⟩ := ih
    refine ⟨.and ψ (.eq (a x) (b x)), ?_, fun A I v => ?_⟩
    · rw [Calculus.consts, h1, Finset.set_biUnion_insert, Calculus.consts]; ext; simp only [Set.mem_union]; tauto
    · rw [Calculus.Sat, h2, Calculus.Sat, Finset.forall_mem_insert]; tauto

/-- The translation of an expression into a formula, for every range of the variables that is large enough. -/
theorem exists_formula [Nonempty D] : ∀ {n : ℕ} (e : Algebra ar D n), ∃ φ : Calculus ar D n, ∀ (I : Database ar D) (A : Set D), φ.consts ∪ values I ⊆ A →
    (∀ v ∈ e.eval I, ∀ i, v i ∈ A) ∧ ∀ v : Fin n → D, (∀ i, v i ∈ A) → (φ.Sat A I v ↔ v ∈ e.eval I)
  | _, .rel r => by
    refine ⟨.rel r fun i => .inl i, fun I A hA => ⟨fun v hv i => hA (.inr ⟨r, v, hv, i, rfl⟩), fun v _ => Iff.rfl⟩⟩
  | n, .row w => by
    obtain ⟨ψ, h1, h2⟩ := exists_eqs (ar := ar) (Finset.univ : Finset (Fin n)) (fun i => .inl i) (fun i => .inr (w i)) (.eq (.inr (Classical.arbitrary D)) (.inr (Classical.arbitrary D)))
    refine ⟨ψ, fun I A hA => ⟨?_, fun v _ => ?_⟩⟩
    · rintro v rfl i
      refine hA (.inl ?_)
      rw [h1]; exact .inr (Set.mem_iUnion₂.2 ⟨i, Finset.mem_univ _, .inr rfl⟩)
    · rw [h2]; simp only [Calculus.Sat, val, Finset.mem_univ, true_imp_iff, Algebra.eval, Set.mem_singleton_iff, true_and]
      exact ⟨fun h => funext h, fun h i => by rw [h]; rfl⟩
  | _, .union a b => by
    obtain ⟨φ, h⟩ := exists_formula a; obtain ⟨ψ, h'⟩ := exists_formula b
    refine ⟨.not (.and (.not φ) (.not ψ)), fun I A hA => ?_⟩
    obtain ⟨h1, h2⟩ := h I A fun d hd => hA (hd.imp_left .inl); obtain ⟨h1', h2'⟩ := h' I A fun d hd => hA (hd.imp_left .inr)
    refine ⟨fun v hv => hv.elim (h1 v) (h1' v), fun v hv => ?_⟩
    simp only [Calculus.Sat, h2 v hv, h2' v hv, Algebra.eval, Set.mem_union]; tauto
  | _, .diff a b => by
    obtain ⟨φ, h⟩ := exists_formula a; obtain ⟨ψ, h'⟩ := exists_formula b
    refine ⟨.and φ (.not ψ), fun I A hA => ?_⟩
    obtain ⟨h1, h2⟩ := h I A fun d hd => hA (hd.imp_left .inl); obtain ⟨h1', h2'⟩ := h' I A fun d hd => hA (hd.imp_left .inr)
    refine ⟨fun v hv => h1 v hv.1, fun v hv => ?_⟩
    simp only [Calculus.Sat, h2 v hv, h2' v hv, Algebra.eval, Set.mem_diff]
  | _, .prod (n := n) (m := m) a b => by
    obtain ⟨φ, h⟩ := exists_formula a; obtain ⟨ψ, h'⟩ := exists_formula b
    refine ⟨.and (φ.rename (Fin.castAdd m)) (ψ.rename (Fin.natAdd n)), fun I A hA => ?_⟩
    simp only [Calculus.consts, Calculus.consts_rename] at hA
    obtain ⟨h1, h2⟩ := h I A fun d hd => hA (hd.imp_left .inl); obtain ⟨h1', h2'⟩ := h' I A fun d hd => hA (hd.imp_left .inr)
    refine ⟨?_, fun v hv => ?_⟩
    · rintro _ ⟨x, hx, y, hy, rfl⟩; exact append_mem.2 ⟨h1 x hx, h1' y hy⟩
    · obtain ⟨x, y, rfl⟩ := split v
      have hxy := append_mem.1 hv
      have e1 : (Fin.append x y) ∘ Fin.castAdd m = x := funext fun i => Fin.append_left _ _ _
      have e2 : (Fin.append x y) ∘ Fin.natAdd n = y := funext fun i => Fin.append_right _ _ _
      simp only [Calculus.Sat, Calculus.sat_rename, e1, e2, h2 x hxy.1, h2' y hxy.2, Algebra.eval, Set.mem_setOf_eq]
      constructor
      · rintro ⟨hx, hy⟩; exact ⟨x, hx, y, hy, rfl⟩
      · rintro ⟨x', hx, y', hy, hh⟩
        have hx' : x = x' := e1.symm.trans (by rw [hh]; exact funext fun i => Fin.append_left _ _ _)
        have hy' : y = y' := e2.symm.trans (by rw [hh]; exact funext fun i => Fin.append_right _ _ _)
        rw [hx', hy']; exact ⟨hx, hy⟩
  | _, .proj (n := n) (m := m) f a => by
    obtain ⟨φ, h⟩ := exists_formula a
    obtain ⟨χ, c1, c2⟩ := exists_eqs (Finset.univ : Finset (Fin m)) (fun i => .inl (Fin.natAdd n i)) (fun i => .inl (Fin.castAdd m (f i))) (φ.rename (Fin.castAdd m))
    obtain ⟨ψ, d1, d2⟩ := exists_block n χ
    refine ⟨ψ, fun I A hA => ?_⟩
    rw [d1, c1, Calculus.consts_rename] at hA
    obtain ⟨h1, h2⟩ := h I A fun d hd => hA (hd.imp_left .inl)
    refine ⟨?_, fun v _ => ?_⟩
    · rintro _ ⟨x, hx, rfl⟩ i; exact h1 x hx _
    · rw [d2]
      simp only [c2, Calculus.sat_rename, Algebra.eval, Set.mem_setOf_eq, val, Sum.elim_inl, Fin.append_left, Fin.append_right, Finset.mem_univ, true_imp_iff]
      have e1 : ∀ u : Fin n → D, (Fin.append u v) ∘ Fin.castAdd m = u := fun u => funext fun i => Fin.append_left _ _ _
      simp only [e1]
      constructor
      · rintro ⟨u, hu, h3, h4⟩; exact ⟨u, (h2 u hu).1 h3, funext h4⟩
      · rintro ⟨u, hu, rfl⟩; exact ⟨u, h1 u hu, (h2 u (h1 u hu)).2 hu, fun _ => rfl⟩
  | _, .selectEq i j a => by
    obtain ⟨φ, h⟩ := exists_formula a
    refine ⟨.and φ (.eq (.inl i) (.inl j)), fun I A hA => ?_⟩
    obtain ⟨h1, h2⟩ := h I A fun d hd => hA (hd.imp_left .inl)
    exact ⟨fun v hv => h1 v hv.1, fun v hv => and_congr (h2 v hv) Iff.rfl⟩
  | _, .selectConst i d a => by
    obtain ⟨φ, h⟩ := exists_formula a
    refine ⟨.and φ (.eq (.inl i) (.inr d)), fun I A hA => ?_⟩
    obtain ⟨h1, h2⟩ := h I A fun d hd => hA (hd.imp_left .inl)
    exact ⟨fun v hv => h1 v hv.1, fun v hv => and_congr (h2 v hv) Iff.rfl⟩

/-- Q5139948, **Codd's theorem**: the relational algebra and the domain independent queries of the relational calculus have the same expressive power. For every database schema with finitely many relation names and every nonempty set `D` of values: for every domain independent query `φ` there is an expression of the algebra that has for
every (finite) database the same answer as `φ`, and for every expression of the algebra there is a domain independent query with the same answers. -/
theorem codd [Nonempty D] [Finite ι] (n : ℕ) :
    (∀ φ : Calculus ar D n, φ.DomainIndependent → ∃ e : Algebra ar D n, ∀ I, e.eval I = φ.answer I) ∧
      ∀ e : Algebra ar D n, ∃ φ : Calculus ar D n, φ.DomainIndependent ∧ ∀ I, φ.answer I = e.eval I := by
  refine ⟨fun φ hφ => ?_, fun e => ?_⟩
  · obtain ⟨d⟩ := ‹Nonempty D›
    haveI : Nonempty D := ⟨d⟩
    obtain ⟨e, he⟩ := Expr.sat (φ.consts_finite.union (Set.finite_singleton d)) φ
    exact ⟨e, fun I => (he I).trans (hφ I _ ⟨d, .inl (.inr rfl)⟩ (Set.union_subset_union_left _ Set.subset_union_left))⟩
  · obtain ⟨φ, h⟩ := exists_formula e
    have key : ∀ (I : Database ar D) (A : Set D), φ.consts ∪ values I ⊆ A → φ.answerIn A I = e.eval I := by
      intro I A hA
      obtain ⟨h1, h2⟩ := h I A hA
      ext v
      exact ⟨fun hv => (h2 v hv.1).1 hv.2, fun hv => ⟨h1 v hv, (h2 v (h1 v hv)).2 hv⟩⟩
    exact ⟨φ, fun I A _ hA => (key I A hA).trans (key I _ (Set.subset_univ _)).symm, fun I => key I _ (Set.subset_univ _)⟩

end Thousand.Codd
