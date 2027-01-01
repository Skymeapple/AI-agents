import Thousand.LogicCompleteness
import Mathlib.Computability.Halting
import Mathlib.Tactic

/-! # Craig's theorem on axiomatisations -/

open FirstOrder FirstOrder.Language

namespace Thousand.Logic3Craig

variable {L : Language} [Encodable (Σ i, L.Functions i)] [Encodable (Σ i, L.Relations i)]

/-- Gödel numbers of terms. -/
def termCode {γ : Type*} [Encodable γ] : L.Term γ → ℕ
  | .var x => Nat.pair 0 (Encodable.encode x)
  | @Term.func _ _ l f ts => Nat.pair 1 (Nat.pair (Encodable.encode (⟨l, f⟩ : Σ i, L.Functions i))
      (Encodable.encode (List.ofFn fun i => termCode (ts i))))

/-- Gödel numbers of formulas. -/
def code {α : Type*} [Encodable α] : ∀ {n : ℕ}, L.BoundedFormula α n → ℕ
  | _, .falsum => Nat.pair 0 0
  | _, .equal t₁ t₂ => Nat.pair 1 (Nat.pair (termCode t₁) (termCode t₂))
  | _, @BoundedFormula.rel _ _ _ l R ts => Nat.pair 2 (Nat.pair (Encodable.encode (⟨l, R⟩ : Σ i, L.Relations i))
      (Encodable.encode (List.ofFn fun i => termCode (ts i))))
  | _, .imp φ ψ => Nat.pair 3 (Nat.pair (code φ) (code ψ))
  | _, .all φ => Nat.pair 4 (code φ)

theorem termCode_injective {γ : Type*} [Encodable γ] : ∀ t t' : L.Term γ, termCode t = termCode t' → t = t' := by
  intro t
  induction t with
  | var x =>
    rintro (y | ⟨f, ts⟩) h
    · simp only [termCode, Nat.pair_eq_pair, true_and] at h
      rw [Encodable.encode_injective h]
    · simp [termCode, Nat.pair_eq_pair] at h
  | @func l f ts ih =>
    rintro (y | @⟨l', f', ts'⟩) h
    · simp [termCode, Nat.pair_eq_pair] at h
    · simp only [termCode, Nat.pair_eq_pair, true_and] at h
      have h1 := Encodable.encode_injective h.1
      cases h1
      have h2 := List.ofFn_injective (Encodable.encode_injective h.2)
      congr 1
      funext i
      exact ih i _ (congrFun h2 i)

theorem code_injective {α : Type*} [Encodable α] : ∀ {n : ℕ} (φ ψ : L.BoundedFormula α n), code φ = code ψ → φ = ψ := by
  intro n φ
  induction φ with
  | falsum => intro ψ h; cases ψ <;> simp [code, Nat.pair_eq_pair] at h ⊢
  | equal t₁ t₂ =>
    intro ψ h
    cases ψ with
    | equal s₁ s₂ =>
      simp only [code, Nat.pair_eq_pair, true_and] at h
      rw [termCode_injective _ _ h.1, termCode_injective _ _ h.2]
    | _ => simp [code, Nat.pair_eq_pair] at h
  | @rel n l R ts =>
    intro ψ h
    cases ψ with
    | @rel _ l' R' ts' =>
      simp only [code, Nat.pair_eq_pair, true_and] at h
      have h1 := Encodable.encode_injective h.1
      cases h1
      have h2 := List.ofFn_injective (Encodable.encode_injective h.2)
      congr 1
      funext i
      exact termCode_injective _ _ (congrFun h2 i)
    | _ => simp [code, Nat.pair_eq_pair] at h
  | imp φ₁ φ₂ ih₁ ih₂ =>
    intro ψ h
    cases ψ with
    | imp ψ₁ ψ₂ =>
      simp only [code, Nat.pair_eq_pair, true_and] at h
      rw [ih₁ _ h.1, ih₂ _ h.2]
    | _ => simp [code, Nat.pair_eq_pair] at h
  | all φ ih =>
    intro ψ h
    cases ψ with
    | all ψ =>
      simp only [code, Nat.pair_eq_pair, true_and] at h
      rw [ih _ h]
    | _ => simp [code, Nat.pair_eq_pair] at h

/-- The set of the Gödel numbers of the sentences in `T`. -/
def codes (T : L.Theory) : Set ℕ := {m | ∃ φ ∈ T, code φ = m}

/-- `φ ∧ (φ ∧ (⋯ ∧ φ))` with `n + 1` copies of `φ`. -/
def rep (φ : L.Sentence) : ℕ → L.Sentence
  | 0 => φ
  | n + 1 => φ ⊓ rep φ n

/-- The Gödel number of a conjunction. -/
def conj (a b : ℕ) : ℕ :=
  Nat.pair 3 (Nat.pair (Nat.pair 3 (Nat.pair a (Nat.pair 3 (Nat.pair b (Nat.pair 0 0))))) (Nat.pair 0 0))

def repCode (a : ℕ) : ℕ → ℕ
  | 0 => a
  | n + 1 => conj a (repCode a n)

theorem code_rep (φ : L.Sentence) (n : ℕ) : code (rep φ n) = repCode (code φ) n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [repCode, ← ih]; rfl

theorem lt_conj (a b : ℕ) : a ≤ conj a b ∧ b < conj a b := by
  have h1 := Nat.add_le_pair b (Nat.pair 0 0)
  have h2 := Nat.add_le_pair 3 (Nat.pair b (Nat.pair 0 0))
  have h3 := Nat.add_le_pair a (Nat.pair 3 (Nat.pair b (Nat.pair 0 0)))
  have h4 := Nat.add_le_pair 3 (Nat.pair a (Nat.pair 3 (Nat.pair b (Nat.pair 0 0))))
  have h5 := Nat.add_le_pair (Nat.pair 3 (Nat.pair a (Nat.pair 3 (Nat.pair b (Nat.pair 0 0))))) (Nat.pair 0 0)
  have h6 := Nat.add_le_pair 3 (Nat.pair (Nat.pair 3 (Nat.pair a (Nat.pair 3 (Nat.pair b (Nat.pair 0 0))))) (Nat.pair 0 0))
  rw [conj]; omega

theorem le_repCode (a n : ℕ) : a ≤ repCode a n ∧ n ≤ repCode a n := by
  induction n with
  | zero => exact ⟨le_rfl, Nat.zero_le _⟩
  | succ n ih =>
    have := lt_conj a (repCode a n)
    rw [repCode]; omega

theorem primrec_repCode : Primrec₂ repCode := by
  have hc : Primrec₂ conj := by
    have h0 (c : ℕ) : Primrec fun _ : ℕ × ℕ => c := Primrec.const c
    exact Primrec₂.natPair.comp (h0 3) (Primrec₂.natPair.comp (Primrec₂.natPair.comp (h0 3) (Primrec₂.natPair.comp Primrec.fst
      (Primrec₂.natPair.comp (h0 3) (Primrec₂.natPair.comp Primrec.snd (h0 _))))) (h0 _))
  refine (Primrec.nat_rec (f := fun a : ℕ => a) (g := fun a (p : ℕ × ℕ) => conj a p.2) Primrec.id
    (hc.comp Primrec.fst (Primrec.snd.comp Primrec.snd))).of_eq fun a n => ?_
  induction n with
  | zero => rfl
  | succ n ih => rw [repCode, ← ih]

theorem realize_rep {M : Type*} [L.Structure M] (φ : L.Sentence) (n : ℕ) : M ⊨ rep φ n ↔ M ⊨ φ := by
  induction n with
  | zero => rfl
  | succ n ih => rw [rep, Sentence.realize_inf, ih, and_self]

/-- A recursively enumerable set is the projection of a primitive recursive relation. -/
theorem exists_stage {S : Set ℕ} (hS : REPred (· ∈ S)) :
    ∃ W : ℕ → ℕ → Prop, PrimrecRel W ∧ ∀ a, a ∈ S ↔ ∃ n, W n a := by
  have h1 : Partrec fun a : ℕ => (Part.assert (a ∈ S) fun _ => Part.some ()).map fun _ => (0 : ℕ) :=
    Partrec.map hS (Computable.const 0).to₂
  obtain ⟨C, hC⟩ := Nat.Partrec.Code.exists_code.1 (Partrec.nat_iff.1 h1)
  refine ⟨fun n a => (Nat.Partrec.Code.evaln n C a).isSome, ?_, fun a => ?_⟩
  · exact Primrec.primrecPred (Primrec.option_isSome.comp
      (Nat.Partrec.Code.primrec_evaln.comp ((Primrec.fst.pair (Primrec.const C)).pair Primrec.snd)))
  · have h2 : a ∈ S ↔ (C.eval a).Dom := by
      rw [hC]; simp [Part.assert]
    rw [h2, Part.dom_iff_mem]
    constructor
    · rintro ⟨x, hx⟩
      obtain ⟨k, hk⟩ := Nat.Partrec.Code.evaln_complete.1 hx
      exact ⟨k, Option.isSome_iff_exists.2 ⟨x, hk⟩⟩
    · rintro ⟨n, hn⟩
      obtain ⟨x, hx⟩ := Option.isSome_iff_exists.1 hn
      exact ⟨x, Nat.Partrec.Code.evaln_sound hx⟩

/-- Q5180651, **Craig's theorem**: let `L` be a first-order language with coded symbols, and let `T` be a
recursively enumerable set of sentences (the set of the Gödel numbers is recursively enumerable). There is a
primitive recursive set `T'` of sentences with the same consequences, semantically and in the proof
calculus. -/
theorem craig (T : L.Theory) (hT : REPred (· ∈ codes T)) :
    ∃ T' : L.Theory, PrimrecPred (· ∈ codes T') ∧ (∀ φ : L.Sentence, T' ⊨ᵇ φ ↔ T ⊨ᵇ φ) ∧
      ∀ φ : L.Sentence, LogicCompleteness.Prov T' φ ↔ LogicCompleteness.Prov T φ := by
  obtain ⟨W, hW, hWT⟩ := exists_stage hT
  let T' : L.Theory := {ψ | ∃ φ ∈ T, ∃ n, W n (code φ) ∧ ψ = rep φ n}
  have hmodel (M : Type _) [L.Structure M] : M ⊨ T' ↔ M ⊨ T := by
    rw [Theory.model_iff, Theory.model_iff]
    constructor
    · intro h φ hφ
      obtain ⟨n, hn⟩ := (hWT (code φ)).1 ⟨φ, hφ, rfl⟩
      exact (realize_rep φ n).1 (h _ ⟨φ, hφ, n, hn, rfl⟩)
    · rintro h _ ⟨φ, hφ, n, -, rfl⟩
      exact (realize_rep φ n).2 (h φ hφ)
  have hsem (φ : L.Sentence) : T' ⊨ᵇ φ ↔ T ⊨ᵇ φ := by
    rw [Theory.models_sentence_iff, Theory.models_sentence_iff]
    constructor
    · intro h M
      haveI : M ⊨ T' := (hmodel M).2 M.is_model
      exact h (Theory.ModelType.of T' M)
    · intro h M
      haveI : M ⊨ T := (hmodel M).1 M.is_model
      exact h (Theory.ModelType.of T M)
  refine ⟨T', ?_, hsem, fun φ => ?_⟩
  · have h1 : ∀ m, (∃ k < Nat.pair (m + 1) (m + 1), repCode k.unpair.2 k.unpair.1 = m ∧ W k.unpair.1 k.unpair.2) ↔
        m ∈ codes T' := by
      intro m
      constructor
      · rintro ⟨k, -, rfl, h⟩
        obtain ⟨φ, hφ, hk⟩ := (hWT _).2 ⟨_, h⟩
        rw [← hk] at h ⊢
        exact ⟨rep φ _, ⟨φ, hφ, _, h, rfl⟩, code_rep φ _⟩
      · rintro ⟨_, ⟨φ, hφ, n, hn, rfl⟩, rfl⟩
        have := le_repCode (code φ) n
        rw [code_rep]
        refine ⟨Nat.pair n (code φ), ?_, by rw [Nat.unpair_pair], by rw [Nat.unpair_pair]; exact hn⟩
        exact (Nat.pair_lt_pair_left _ (by omega)).trans (Nat.pair_lt_pair_right _ (by omega))
    have h2 : PrimrecRel fun k m : ℕ => repCode k.unpair.2 k.unpair.1 = m ∧ W k.unpair.1 k.unpair.2 := by
      have e1 : Primrec fun p : ℕ × ℕ => p.1.unpair.1 := Primrec.fst.comp (Primrec.unpair.comp Primrec.fst)
      have e2 : Primrec fun p : ℕ × ℕ => p.1.unpair.2 := Primrec.snd.comp (Primrec.unpair.comp Primrec.fst)
      exact PrimrecPred.and (Primrec.eq.comp (primrec_repCode.comp e2 e1) Primrec.snd) (hW.comp e1 e2)
    exact PrimrecPred.of_eq (h2.exists_lt.comp (Primrec₂.natPair.comp Primrec.succ Primrec.succ) Primrec.id) h1
  · rw [← LogicCompleteness.completeness_theory, ← LogicCompleteness.completeness_theory, hsem]

end Thousand.Logic3Craig
