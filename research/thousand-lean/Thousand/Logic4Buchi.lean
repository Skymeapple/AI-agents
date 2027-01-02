import Mathlib.Computability.NFA
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Pi
import Mathlib.Tactic

/-! # The Büchi–Elgot–Trakhtenbrot theorem -/

namespace Thousand.Logic4Buchi

/-- Formulas of monadic second-order logic over words on the alphabet `α`, with `m` free variables for positions and `n` free variables for sets
of positions. The quantifiers bind the variable with the number `0`. -/
inductive MSO (α : Type*) : ℕ → ℕ → Type _
  /-- The position `i` is before the position `j`. -/
  | lt {m n} (i j : Fin m) : MSO α m n
  /-- The letter at the position `i` is `a`. -/
  | letter {m n} (a : α) (i : Fin m) : MSO α m n
  /-- The position `i` is in the set `j`. -/
  | mem {m n} (i : Fin m) (j : Fin n) : MSO α m n
  | not {m n} (φ : MSO α m n) : MSO α m n
  | and {m n} (φ ψ : MSO α m n) : MSO α m n
  /-- There is a position. -/
  | ex {m n} (φ : MSO α (m + 1) n) : MSO α m n
  /-- There is a set of positions. -/
  | exSet {m n} (φ : MSO α m (n + 1)) : MSO α m n

variable {α : Type*}

/-- The truth of a formula in the word `w` of length `N`. -/
def Sat {N : ℕ} (w : Fin N → α) : {m n : ℕ} → MSO α m n → (Fin m → Fin N) → (Fin n → Set (Fin N)) → Prop
  | _, _, .lt i j, x, _ => x i < x j
  | _, _, .letter a i, x, _ => w (x i) = a
  | _, _, .mem i j, x, X => x i ∈ X j
  | _, _, .not φ, x, X => ¬ Sat w φ x X
  | _, _, .and φ ψ, x, X => Sat w φ x X ∧ Sat w ψ x X
  | _, _, .ex φ, x, X => ∃ p, Sat w φ (Fin.cons p x) X
  | _, _, .exSet φ, x, X => ∃ S, Sat w φ x (Fin.cons S X)

/-- The language defined by a sentence. -/
def lang (φ : MSO α 0 0) : Language α := {l | Sat l.get φ Fin.elim0 Fin.elim0}

/-! ### Definable languages are regular -/

section regular

variable {Γ : Type*}

theorem regular_congr {L L' : Language Γ} (h : L.IsRegular) (e : ∀ u, u ∈ L' ↔ u ∈ L) : L'.IsRegular := by
  rwa [show L' = L from Set.ext e]

theorem regular_of_dfa {σ : Type*} [Fintype σ] (M : DFA Γ σ) : M.accepts.IsRegular := Language.isRegular_iff.2 ⟨σ, inferInstance, M, rfl⟩

/-- The automaton that looks for a position with `P` and later one with `Q`. -/
def look (P Q : Γ → Prop) (F : Set (Prop × Prop)) : DFA Γ (Prop × Prop) where
  step s a := (s.1 ∨ P a, s.2 ∨ (s.1 ∧ Q a))
  start := (False, False)
  accept := F

theorem look_eval (P Q : Γ → Prop) (F) (u : List Γ) (s t : Prop) : (look P Q F).evalFrom (s, t) u =
    (s ∨ ∃ p : Fin u.length, P (u.get p), t ∨ (s ∧ ∃ q : Fin u.length, Q (u.get q)) ∨ ∃ p q : Fin u.length, p < q ∧ P (u.get p) ∧ Q (u.get q)) := by
  induction u generalizing s t with
  | nil => simp
  | cons a u ih =>
    rw [DFA.evalFrom_cons]
    change (look P Q F).evalFrom (s ∨ P a, t ∨ (s ∧ Q a)) u = _
    rw [ih]
    refine Prod.ext (propext ?_) (propext ?_)
    · change _ ↔ s ∨ ∃ p : Fin (u.length + 1), _
      rw [Fin.exists_fin_succ]; simp only [or_assoc]; rfl
    · change _ ↔ t ∨ (s ∧ ∃ q : Fin (u.length + 1), _) ∨ ∃ p q : Fin (u.length + 1), _
      simp only [Fin.exists_fin_succ, Fin.succ_lt_succ_iff, Fin.succ_pos, Fin.not_lt_zero, lt_irrefl, false_and, true_and, false_or, exists_false, or_false]
      change _ ↔ t ∨ (s ∧ (Q a ∨ ∃ q : Fin u.length, Q (u.get q))) ∨ (∃ q : Fin u.length, P a ∧ Q (u.get q)) ∨
        ∃ p q : Fin u.length, p < q ∧ P (u.get p) ∧ Q (u.get q)
      simp only [exists_and_left]
      tauto

theorem regular_ex (P : Γ → Prop) : Language.IsRegular ({u | ∃ p : Fin u.length, P (u.get p)} : Language Γ) := by
  have := regular_of_dfa (look P P {s | s.1})
  refine regular_congr (this) fun u => ?_
  change _ ↔ ((look P P {s | s.1}).evalFrom (False, False) u).1
  rw [look_eval]; simp; rfl

theorem regular_ex₂ (P Q : Γ → Prop) : Language.IsRegular ({u | ∃ p q : Fin u.length, p < q ∧ P (u.get p) ∧ Q (u.get q)} : Language Γ) := by
  have := regular_of_dfa (look P Q {s | s.2})
  refine regular_congr (this) fun u => ?_
  change _ ↔ ((look P Q {s | s.2}).evalFrom (False, False) u).2
  rw [look_eval]; simp; rfl

theorem regular_univ : Language.IsRegular (Set.univ : Language Γ) := by
  have := regular_of_dfa (look (fun _ : Γ => True) (fun _ => True) Set.univ)
  exact regular_congr this fun u => ⟨fun _ => trivial, fun _ => trivial⟩

theorem regular_forall {m : ℕ} (L : Fin m → Language Γ) (h : ∀ i, (L i).IsRegular) : Language.IsRegular ({u | ∀ i, u ∈ L i} : Language Γ) := by
  induction m with
  | zero => exact regular_congr regular_univ fun u => ⟨fun _ => trivial, fun _ i => i.elim0⟩
  | succ m ih =>
    exact regular_congr ((h 0).inf (ih (fun i => L i.succ) fun i => h _)) fun u => Fin.forall_fin_succ

/-- The image of a regular language under a map of the letters is regular. -/
theorem regular_map {Δ : Type*} (f : Γ → Δ) {L : Language Γ} (h : L.IsRegular) : Language.IsRegular ({v | ∃ u ∈ L, u.map f = v} : Language Δ) := by
  obtain ⟨σ, _, M, rfl⟩ := h
  let M' : NFA Δ σ := ⟨fun s b => {t | ∃ a, f a = b ∧ M.step s a = t}, {M.start}, M.accept⟩
  have h1 (v : List Δ) (S : Set σ) : M'.evalFrom S v = {t | ∃ s ∈ S, ∃ u : List Γ, u.map f = v ∧ M.evalFrom s u = t} := by
    induction v generalizing S with
    | nil => ext t; simp
    | cons b v ih =>
      rw [NFA.evalFrom_cons, ih]
      ext t
      constructor
      · rintro ⟨s', hs', u, rfl, rfl⟩
        obtain ⟨s, hs, a, rfl, rfl⟩ := M'.mem_stepSet.1 hs'
        exact ⟨s, hs, a :: u, rfl, by rw [DFA.evalFrom_cons]⟩
      · rintro ⟨s, hs, u, hu, rfl⟩
        cases u with
        | nil => simp at hu
        | cons a u =>
          rw [List.map_cons, List.cons.injEq] at hu
          exact ⟨M.step s a, M'.mem_stepSet.2 ⟨s, hs, a, hu.1, rfl⟩, u, hu.2, by rw [DFA.evalFrom_cons]⟩
  have h2 := regular_of_dfa M'.toDFA (σ := Set σ)
  rw [NFA.toDFA_correct] at h2
  refine regular_congr (h2) fun v => ?_
  rw [NFA.mem_accepts]
  change _ ↔ ∃ S ∈ M.accept, S ∈ M'.evalFrom {M.start} v
  rw [h1]
  constructor
  · rintro ⟨u, hu, rfl⟩; exact ⟨_, hu, M.start, rfl, u, rfl, rfl⟩
  · rintro ⟨_, hu, _, rfl, u, rfl, rfl⟩; exact ⟨u, hu, rfl⟩

end regular

/-- Letters with marks for the free variables. -/
abbrev Ext (α : Type*) (m n : ℕ) := α × (Fin m → Prop) × (Fin n → Prop)

/-- Every position variable marks exactly one position. -/
def Valid (m n : ℕ) : Language (Ext α m n) := {u | ∀ i, ∃! p : Fin u.length, (u.get p).2.1 i}

theorem regular_valid (m n : ℕ) : (Valid (α := α) m n).IsRegular := by
  refine regular_forall (fun i => ({u | ∃! p : Fin u.length, (u.get p).2.1 i} : Language (Ext α m n))) fun i => ?_
  refine regular_congr ((regular_ex fun a : Ext α m n => a.2.1 i).inf (regular_ex₂ (fun a : Ext α m n => a.2.1 i) (fun a => a.2.1 i)).compl) fun u => ?_
  constructor
  · rintro ⟨p, hp, h⟩
    refine ⟨⟨p, hp⟩, ?_⟩
    rintro ⟨q, r, hqr, hq, hr⟩
    exact hqr.ne ((h q hq).trans (h r hr).symm)
  · rintro ⟨⟨p, hp⟩, h⟩
    refine ⟨p, hp, fun q hq => ?_⟩
    rcases lt_trichotomy q p with h1 | h1 | h1
    · exact (h ⟨q, p, h1, hq, hp⟩).elim
    · exact h1
    · exact (h ⟨p, q, h1, hp, hq⟩).elim

/-- The marked words that satisfy a formula. -/
def Good {m n : ℕ} (φ : MSO α m n) : Language (Ext α m n) :=
  {u | ∃ x : Fin m → Fin u.length, (∀ i p, (u.get p).2.1 i ↔ x i = p) ∧ Sat (fun p => (u.get p).1) φ x fun j => {p | (u.get p).2.2 j}}

theorem valid_iff {m n : ℕ} (u : List (Ext α m n)) : u ∈ Valid m n ↔ ∃ x : Fin m → Fin u.length, ∀ i p, (u.get p).2.1 i ↔ x i = p := by
  constructor
  · intro h
    choose x hx hx' using h
    exact ⟨x, fun i p => ⟨fun h => (hx' i p h).symm, fun h => h ▸ hx i⟩⟩
  · rintro ⟨x, hx⟩ i
    exact ⟨x i, (hx i _).2 rfl, fun p hp => ((hx i p).1 hp).symm⟩

theorem good_of {m n : ℕ} (φ : MSO α m n) (K : Language (Ext α m n)) (hK : K.IsRegular)
    (h : ∀ (u : List (Ext α m n)) (x : Fin m → Fin u.length), (∀ i p, (u.get p).2.1 i ↔ x i = p) →
      (u ∈ K ↔ Sat (fun p => (u.get p).1) φ x fun j => {p | (u.get p).2.2 j})) : (Good φ).IsRegular := by
  refine regular_congr ((regular_valid m n).inf hK) fun u => ?_
  constructor
  · rintro ⟨x, hx, hs⟩; exact ⟨(valid_iff u).2 ⟨x, hx⟩, (h u x hx).2 hs⟩
  · rintro ⟨h1, h2⟩
    obtain ⟨x, hx⟩ := (valid_iff u).1 h1
    exact ⟨x, hx, (h u x hx).1 h2⟩

theorem good_iff {m n : ℕ} (φ : MSO α m n) (u : List (Ext α m n)) (x : Fin m → Fin u.length) (hx : ∀ i p, (u.get p).2.1 i ↔ x i = p) :
    u ∈ Good φ ↔ Sat (fun p => (u.get p).1) φ x fun j => {p | (u.get p).2.2 j} := by
  refine ⟨?_, fun h => ⟨x, hx, h⟩⟩
  rintro ⟨y, hy, h⟩
  have : x = y := funext fun i => ((hx i _).1 ((hy i _).2 rfl))
  rw [this]; exact h

/-- Words as functions: the same truth value for words that are equal letter by letter. -/
theorem sat_cast {N N' : ℕ} (e : N = N') (w : Fin N → α) (w' : Fin N' → α) {m n : ℕ} (φ : MSO α m n) (x : Fin m → Fin N) (x' : Fin m → Fin N')
    (X : Fin n → Set (Fin N)) (X' : Fin n → Set (Fin N')) (h1 : ∀ p, w p = w' (Fin.cast e p)) (h2 : ∀ i, Fin.cast e (x i) = x' i)
    (h3 : ∀ j p, p ∈ X j ↔ Fin.cast e p ∈ X' j) : Sat w φ x X ↔ Sat w' φ x' X' := by
  subst e
  obtain rfl : w = w' := funext h1
  obtain rfl : x = x' := funext h2
  obtain rfl : X = X' := funext fun j => Set.ext fun p => h3 j p
  rfl

theorem regular_good {m n : ℕ} (φ : MSO α m n) : (Good φ).IsRegular := by
  induction φ with
  | @lt m n i j =>
    refine good_of _ _ (regular_ex₂ (fun a : Ext α m n => a.2.1 i) (fun a => a.2.1 j)) fun u x hx => ?_
    constructor
    · rintro ⟨p, q, hpq, hp, hq⟩
      change x i < x j
      rwa [(hx i p).1 hp, (hx j q).1 hq]
    · exact fun h => ⟨x i, x j, h, (hx i _).2 rfl, (hx j _).2 rfl⟩
  | @letter m n a i =>
    refine good_of _ _ (regular_ex fun b : Ext α m n => b.2.1 i ∧ b.1 = a) fun u x hx => ?_
    constructor
    · rintro ⟨p, hp, h⟩
      change (u.get (x i)).1 = a
      rw [(hx i p).1 hp]; exact h
    · exact fun h => ⟨x i, (hx i _).2 rfl, h⟩
  | @mem m n i j =>
    refine good_of _ _ (regular_ex fun b : Ext α m n => b.2.1 i ∧ b.2.2 j) fun u x hx => ?_
    constructor
    · rintro ⟨p, hp, h⟩
      change (u.get (x i)).2.2 j
      rw [(hx i p).1 hp]; exact h
    · exact fun h => ⟨x i, (hx i _).2 rfl, h⟩
  | not φ ih =>
    refine good_of _ _ ih.compl fun u x hx => ?_
    exact not_congr (good_iff φ u x hx)
  | and φ ψ ih ih' =>
    refine good_of _ _ (ih.inf ih') fun u x hx => ?_
    exact and_congr (good_iff φ u x hx) (good_iff ψ u x hx)
  | @ex m n φ ih =>
    let f : Ext α (m + 1) n → Ext α m n := fun a => (a.1, fun i => a.2.1 i.succ, a.2.2)
    refine good_of _ _ (regular_map f ih) fun u x hx => ?_
    constructor
    · rintro ⟨u', ⟨y, hy, hs⟩, rfl⟩
      have e : u'.length = (u'.map f).length := by simp
      refine ⟨Fin.cast e (y 0), (sat_cast e _ _ φ y _ _ _ (fun p => by simp [f]) (fun i => ?_) fun j p => by simp [f]).1 hs⟩
      refine Fin.cases rfl (fun i => ?_) i
      rw [Fin.cons_succ]
      refine ((hx i _).1 ?_).symm
      have : (u'.get (y i.succ)).2.1 i.succ := (hy _ _).2 rfl
      simpa [f] using this
    · rintro ⟨p, hs⟩
      let u' : List (Ext α (m + 1) n) := List.ofFn fun q => ((u.get q).1, Fin.cons (q = p) (u.get q).2.1, (u.get q).2.2)
      have e : u.length = u'.length := by simp [u']
      have hu' (q : Fin u.length) : u'.get (Fin.cast e q) = ((u.get q).1, Fin.cons (q = p) (u.get q).2.1, (u.get q).2.2) := by simp [u']
      refine ⟨u', ⟨fun i => Fin.cast e ((Fin.cons p x : Fin (m + 1) → _) i), fun i q => ?_, ?_⟩, ?_⟩
      · obtain ⟨q, rfl⟩ : ∃ q', Fin.cast e q' = q := ⟨Fin.cast e.symm q, by simp⟩
        rw [hu', Fin.cast_inj]
        refine Fin.cases ?_ (fun i => ?_) i
        · exact eq_comm
        · simp only [Fin.cons_succ]; exact hx i q
      · refine (sat_cast e _ _ φ _ _ _ _ (fun q => ?_) (fun i => rfl) fun j q => ?_).1 hs
        · rw [hu']
        · rw [Set.mem_ofPred_eq, Set.mem_ofPred_eq, hu']
      · rw [List.map_ofFn]
        conv_rhs => rw [← List.ofFn_get u]
        rfl
  | @exSet m n φ ih =>
    let f : Ext α m (n + 1) → Ext α m n := fun a => (a.1, a.2.1, fun i => a.2.2 i.succ)
    refine good_of _ _ (regular_map f ih) fun u x hx => ?_
    constructor
    · rintro ⟨u', ⟨y, hy, hs⟩, rfl⟩
      have e : u'.length = (u'.map f).length := by simp
      refine ⟨{p | (u'.get (Fin.cast e.symm p)).2.2 0}, (sat_cast e _ _ φ y _ _ _ (fun p => by simp [f]) (fun i => ?_) fun j p => ?_).1 hs⟩
      · refine ((hx i _).1 ?_).symm
        have : (u'.get (y i)).2.1 i := (hy _ _).2 rfl
        simpa [f] using this
      · refine Fin.cases ?_ (fun j => ?_) j
        · simp
        · simp [f]
    · rintro ⟨S, hs⟩
      let u' : List (Ext α m (n + 1)) := List.ofFn fun q => ((u.get q).1, (u.get q).2.1, Fin.cons (q ∈ S) (u.get q).2.2)
      have e : u.length = u'.length := by simp [u']
      have hu' (q : Fin u.length) : u'.get (Fin.cast e q) = ((u.get q).1, (u.get q).2.1, Fin.cons (q ∈ S) (u.get q).2.2) := by simp [u']
      refine ⟨u', ⟨fun i => Fin.cast e (x i), fun i q => ?_, ?_⟩, ?_⟩
      · obtain ⟨q, rfl⟩ : ∃ q', Fin.cast e q' = q := ⟨Fin.cast e.symm q, by simp⟩
        rw [hu', Fin.cast_inj]
        exact hx i q
      · refine (sat_cast e _ _ φ _ _ _ _ (fun q => ?_) (fun i => rfl) fun j q => ?_).1 hs
        · rw [hu']
        · refine Iff.trans ?_ (iff_of_eq (congrArg (fun a : Ext α m (n + 1) => a.2.2 j) (hu' q))).symm
          refine Fin.cases ?_ (fun j => ?_) j
          · rfl
          · rfl
      · rw [List.map_ofFn]
        conv_rhs => rw [← List.ofFn_get u]
        rfl

theorem regular_lang (φ : MSO α 0 0) : (lang φ).IsRegular := by
  refine regular_congr (regular_map (fun a : Ext α 0 0 => a.1) (regular_good φ)) fun l => ?_
  constructor
  · intro h
    have e : l.length = (l.map fun a => ((a, Fin.elim0, Fin.elim0) : Ext α 0 0)).length := by simp
    refine ⟨l.map fun a => (a, Fin.elim0, Fin.elim0), ⟨Fin.elim0, fun i => i.elim0, ?_⟩, by simp [Function.comp_def]⟩
    exact (sat_cast e _ _ φ _ _ _ _ (fun p => by simp) (fun i => i.elim0) fun j => j.elim0).1 h
  · rintro ⟨u, ⟨x, -, hs⟩, rfl⟩
    have e : u.length = (u.map fun a : Ext α 0 0 => a.1).length := by simp
    exact (sat_cast e _ _ φ _ _ _ _ (fun p => by simp) (fun i => i.elim0) fun j => j.elim0).1 hs

/-! ### Regular languages are definable -/

namespace MSO

variable {m n : ℕ}

/-- A false sentence. -/
def ff : MSO α m n := ex (lt 0 0)
def all (φ : MSO α (m + 1) n) : MSO α m n := not (ex (not φ))
def imp (φ ψ : MSO α m n) : MSO α m n := not (and φ (not ψ))
/-- The conjunction of a list of formulas. -/
def conj : List (MSO α m n) → MSO α m n
  | [] => not ff
  | φ :: l => and φ (conj l)
/-- Quantification over all set variables. -/
def exSets : {n : ℕ} → MSO α m n → MSO α m 0
  | 0, φ => φ
  | _ + 1, φ => exSets (exSet φ)

end MSO

open MSO

section sat

variable {N m n : ℕ} (w : Fin N → α) (x : Fin m → Fin N) (X : Fin n → Set (Fin N))

theorem sat_ff : ¬ Sat w (ff : MSO α m n) x X := by rintro ⟨p, hp⟩; exact lt_irrefl p hp
theorem sat_all (φ : MSO α (m + 1) n) : Sat w (all φ) x X ↔ ∀ p, Sat w φ (Fin.cons p x) X := by simp only [all, Sat, not_exists, not_not]
theorem sat_imp (φ ψ : MSO α m n) : Sat w (imp φ ψ) x X ↔ (Sat w φ x X → Sat w ψ x X) := by simp only [imp, Sat, not_and, not_not]
theorem sat_conj (l : List (MSO α m n)) : Sat w (conj l) x X ↔ ∀ φ ∈ l, Sat w φ x X := by
  induction l with
  | nil => simp only [conj, Sat, List.not_mem_nil, false_implies, implies_true, iff_true]; exact sat_ff w x X
  | cons φ l ih => simp only [conj, Sat, ih, List.mem_cons, forall_eq_or_imp]
theorem sat_exSets (φ : MSO α m n) : Sat w (exSets φ) x Fin.elim0 ↔ ∃ X : Fin n → Set (Fin N), Sat w φ x X := by
  induction n with
  | zero => exact ⟨fun h => ⟨_, h⟩, fun ⟨X, h⟩ => by rwa [show (Fin.elim0 : Fin 0 → Set (Fin N)) = X from funext fun i => i.elim0]⟩
  | succ n ih =>
    rw [exSets, ih]
    exact ⟨fun ⟨X, S, h⟩ => ⟨_, h⟩, fun ⟨X, h⟩ => ⟨fun i => X i.succ, X 0, by rwa [show (Fin.cons (X 0) fun i => X i.succ : Fin (n + 1) → _) = X from Fin.cons_self_tail X]⟩⟩

end sat

section run

variable {n : ℕ} (M : DFA α (Fin n)) (L : List α)

open Classical in
/-- The formula for the run of an automaton: the set `X s` contains the positions after which the automaton is in the state `s`. -/
noncomputable def runFormula : MSO α 0 n :=
  conj [
    -- a first position with the letter `a` is in the set of the state after `a`
    conj (L.map fun a => all (imp (and (not (ex (lt 0 1))) (letter a 0)) (mem 0 (M.step M.start a)))),
    -- the transitions
    conj (L.flatMap fun a => (List.finRange n).map fun s =>
      all (all (imp (and (and (lt 1 0) (not (ex (and (lt 2 0) (lt 0 1))))) (and (letter a 0) (mem 1 s))) (mem 0 (M.step s a))))),
    -- the last state is accepting
    conj (((List.finRange n).filter fun s => s ∉ M.accept).map fun s => all (imp (not (ex (lt 1 0))) (not (mem 0 s)))),
    -- the empty word
    if M.start ∈ M.accept then not ff else ex (not ff)]

theorem sat_runFormula (hL : ∀ a, a ∈ L) (l : List α) (X) : Sat l.get (runFormula M L) Fin.elim0 X ↔
      (∀ p : Fin l.length, (∀ r, ¬ r < p) → p ∈ X (M.step M.start (l.get p))) ∧
      (∀ p q : Fin l.length, p < q → (∀ r, ¬ (p < r ∧ r < q)) → ∀ s, p ∈ X s → q ∈ X (M.step s (l.get q))) ∧
      (∀ s ∉ M.accept, ∀ p : Fin l.length, (∀ r, ¬ p < r) → p ∉ X s) ∧ (M.start ∉ M.accept → Nonempty (Fin l.length)) := by
  classical
  rw [runFormula, sat_conj]
  simp only [List.forall_mem_cons, List.not_mem_nil, false_implies, implies_true, and_true]
  refine and_congr ?_ (and_congr ?_ (and_congr ?_ ?_))
  · rw [sat_conj]
    simp only [List.forall_mem_map, sat_all, sat_imp, Sat, not_exists]
    exact ⟨fun h p hp => h _ (hL _) p ⟨hp, rfl⟩, fun h a _ p ⟨h1, h2⟩ => h2 ▸ h p h1⟩
  · rw [sat_conj]
    simp only [List.forall_mem_flatMap, List.forall_mem_map, sat_all, sat_imp, Sat, not_exists]
    exact ⟨fun h p q h1 h2 s hs => h _ (hL _) s (List.mem_finRange _) p q ⟨⟨h1, h2⟩, rfl, hs⟩,
      fun h a _ s _ p q ⟨⟨h1, h2⟩, h3, hs⟩ => h3 ▸ h p q h1 h2 s hs⟩
  · rw [sat_conj]
    simp only [List.forall_mem_map, sat_all, sat_imp, Sat, not_exists, List.mem_filter, List.mem_finRange, true_and, decide_eq_true_iff]
    exact Iff.rfl
  · split_ifs with h
    · simp only [Sat, h, not_true, false_implies, iff_true]; exact sat_ff _ _ _
    · simp only [Sat, h, not_false_iff, true_implies]
      exact ⟨fun ⟨p, _⟩ => ⟨p⟩, fun ⟨p⟩ => ⟨p, sat_ff _ _ _⟩⟩

theorem sat_run (hL : ∀ a, a ∈ L) (l : List α) : (∃ X, Sat l.get (runFormula M L) Fin.elim0 X) ↔ l ∈ M.accepts := by
  simp only [sat_runFormula M L hL]
  let st : ℕ → Fin n := fun p => M.eval (l.take p)
  have h0 : st 0 = M.start := rfl
  have hs (p : Fin l.length) : st (p + 1) = M.step (st p) (l.get p) := by
    simp only [st]
    rw [List.take_succ_eq_append_getElem p.2, DFA.eval_append_singleton]; rfl
  have hend : st l.length = M.eval l := by simp only [st]; rw [List.take_length]
  have hlast (p : Fin l.length) (hp : ∀ r, ¬ p < r) : (p : ℕ) + 1 = l.length := by
    by_contra h
    exact hp ⟨p + 1, by omega⟩ (Fin.lt_def.2 (Nat.lt_succ_self _))
  constructor
  · rintro ⟨X, h1, h2, h3, h4⟩
    have hX (k : ℕ) (hk : k < l.length) : (⟨k, hk⟩ : Fin l.length) ∈ X (st (k + 1)) := by
      induction k with
      | zero =>
        have := h1 ⟨0, hk⟩ fun r hr => Nat.not_lt_zero _ (Fin.lt_def.1 hr)
        rwa [← h0, ← hs ⟨0, hk⟩] at this
      | succ k ih =>
        have := h2 ⟨k, by omega⟩ ⟨k + 1, hk⟩ (Fin.lt_def.2 (Nat.lt_succ_self _)) (fun r ⟨hr, hr'⟩ => by
          have a1 := Fin.lt_def.1 hr; have a2 := Fin.lt_def.1 hr'; simp only at a1 a2; omega) _ (ih (by omega))
        rwa [← hs ⟨k + 1, hk⟩] at this
    rw [DFA.mem_accepts, ← hend]
    by_contra hacc
    rcases Nat.eq_zero_or_pos l.length with hl | hl
    · rw [hl] at hacc
      obtain ⟨p⟩ := h4 hacc
      have := p.2; omega
    · have := hX (l.length - 1) (by omega)
      rw [Nat.sub_add_cancel hl] at this
      exact h3 _ hacc _ (fun r hr => by have a1 := Fin.lt_def.1 hr; have := r.2; simp only at a1; omega) this
  · intro hl
    rw [DFA.mem_accepts, ← hend] at hl
    refine ⟨fun s => {p | st (p + 1) = s}, fun p hp => ?_, fun p q hpq hq s hps => ?_, fun s hs' p hp hps => ?_, fun h => ?_⟩
    · have hp0 : (p : ℕ) = 0 := by
        by_contra h
        exact hp ⟨0, by have := p.2; omega⟩ (Fin.lt_def.2 (Nat.pos_of_ne_zero h))
      change st (p + 1) = _
      rw [hs, hp0]; rfl
    · have hq' : (q : ℕ) = p + 1 := by
        by_contra h
        have := Fin.lt_def.1 hpq
        have := q.2
        exact hq ⟨p + 1, by omega⟩ ⟨Fin.lt_def.2 (Nat.lt_succ_self _), Fin.lt_def.2 (by simp only; omega)⟩
      change st (q + 1) = _
      have hps' : st (p + 1) = s := hps
      rw [hs, hq', hps']
    · have hps' : st (p + 1) = s := hps
      rw [hlast p hp] at hps'
      exact hs' (hps' ▸ hl)
    · by_contra h'
      have : l.length = 0 := by
        by_contra h''
        exact h' ⟨⟨0, by omega⟩⟩
      rw [this] at hl; exact h hl

end run

/-- Q107709489, **Büchi–Elgot–Trakhtenbrot theorem**: a language of finite words over a finite alphabet is regular (the language of a finite
automaton) iff it is definable by a sentence of monadic second-order logic. -/
theorem buchi_elgot_trakhtenbrot [Finite α] (L : Language α) : L.IsRegular ↔ ∃ φ : MSO α 0 0, lang φ = L := by
  constructor
  · rintro ⟨σ, _, M, rfl⟩
    have := Fintype.ofFinite α
    let M' := DFA.reindex (Fintype.equivFin σ) M
    refine ⟨exSets (runFormula M' Finset.univ.toList), Set.ext fun l => ?_⟩
    have h := sat_run M' Finset.univ.toList (fun a => by simp) l
    rw [DFA.accepts_reindex] at h
    exact (sat_exSets _ _ _).trans h
  · rintro ⟨φ, rfl⟩; exact regular_lang φ

end Thousand.Logic4Buchi
