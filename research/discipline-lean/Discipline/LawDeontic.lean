import Mathlib

/-! # Standard deontic logic KD: soundness and completeness (83) -/

namespace Discipline.Deontic

universe u v

/-- Formulas; `ob φ` reads "it ought to be that `φ`". -/
inductive Form (P : Type u)
  | atom (p : P)
  | bot
  | imp (φ ψ : Form P)
  | ob (φ : Form P)

namespace Form

variable {P : Type u}

/-- Negation. -/
abbrev neg (φ : Form P) : Form P := imp φ bot

/-- "It is permitted that `φ`". -/
abbrev perm (φ : Form P) : Form P := neg (ob (neg φ))

end Form

open Form

/-- A Kripke model on the worlds `W`; `R w v` says that `v` is ideal from the point of view of `w`. -/
structure Model (P : Type u) (W : Type v) where
  /-- accessibility -/
  R : W → W → Prop
  /-- truth of the atoms -/
  val : P → W → Prop

/-- The frame is serial: from each world some world is accessible. -/
def Model.Serial {P : Type u} {W : Type v} (M : Model P W) : Prop := ∀ w, ∃ v, M.R w v

/-- Truth at a world. -/
def Model.Sat {P : Type u} {W : Type v} (M : Model P W) : W → Form P → Prop
  | w, atom p => M.val p w
  | _, bot => False
  | w, imp φ ψ => M.Sat w φ → M.Sat w ψ
  | w, ob φ => ∀ v, M.R w v → M.Sat v φ

variable {P : Type u}

/-- The theorems of **KD**: propositional logic, the schemes `O(φ → ψ) → Oφ → Oψ` and
`Oφ → ¬O¬φ` (what is obligatory is permitted), modus ponens, and necessitation. -/
inductive Thm : Form P → Prop
  | weaken (φ ψ) : Thm (imp φ (imp ψ φ))
  | distrib (φ ψ χ) : Thm (imp (imp φ (imp ψ χ)) (imp (imp φ ψ) (imp φ χ)))
  | dne (φ) : Thm (imp (neg (neg φ)) φ)
  | K (φ ψ) : Thm (imp (ob (imp φ ψ)) (imp (ob φ) (ob ψ)))
  | D (φ) : Thm (imp (ob φ) (perm φ))
  | mp {φ ψ} : Thm (imp φ ψ) → Thm φ → Thm ψ
  | nec {φ} : Thm φ → Thm (ob φ)

/-- Derivability from assumptions; necessitation applies to theorems only. -/
inductive Ded (Γ : Set (Form P)) : Form P → Prop
  | thm {φ} : Thm φ → Ded Γ φ
  | hyp {φ} : φ ∈ Γ → Ded Γ φ
  | mp {φ ψ} : Ded Γ (imp φ ψ) → Ded Γ φ → Ded Γ ψ

theorem Thm.sound {φ : Form P} (h : Thm φ) {W : Type v} (M : Model P W) (hM : M.Serial) (w : W) :
    M.Sat w φ := by
  induction h generalizing w with
  | weaken => exact fun h _ => h
  | distrib => exact fun h1 h2 h3 => h1 h3 (h2 h3)
  | dne => exact fun h => by_contra h
  | K => exact fun h1 h2 v hv => h1 v hv (h2 v hv)
  | D => exact fun h1 h2 => by obtain ⟨v, hv⟩ := hM w; exact h2 v hv (h1 v hv)
  | mp _ _ ih1 ih2 => exact ih1 w (ih2 w)
  | nec _ ih => exact fun v _ => ih v

theorem Ded.sound {Γ : Set (Form P)} {φ : Form P} (h : Ded Γ φ) {W : Type v} (M : Model P W)
    (hM : M.Serial) (w : W) (hw : ∀ ψ ∈ Γ, M.Sat w ψ) : M.Sat w φ := by
  induction h with
  | thm h => exact h.sound M hM w
  | hyp h => exact hw _ h
  | mp _ _ ih1 ih2 => exact ih1 ih2

theorem Ded.mono {Γ Δ : Set (Form P)} (hs : Γ ⊆ Δ) {φ : Form P} (h : Ded Γ φ) : Ded Δ φ := by
  induction h with
  | thm h => exact .thm h
  | hyp h => exact .hyp (hs h)
  | mp _ _ ih1 ih2 => exact .mp ih1 ih2

theorem Ded.toThm {φ : Form P} (h : Ded ∅ φ) : Thm φ := by
  induction h with
  | thm h => exact h
  | hyp h => exact h.elim
  | mp _ _ ih1 ih2 => exact .mp ih1 ih2

theorem Ded.const {Γ : Set (Form P)} {φ ψ : Form P} (h : Ded Γ ψ) : Ded Γ (imp φ ψ) :=
  .mp (.thm (.weaken _ _)) h

/-- The deduction theorem. -/
theorem Ded.intro {Γ : Set (Form P)} {φ ψ : Form P} (h : Ded (insert φ Γ) ψ) : Ded Γ (imp φ ψ) := by
  induction h with
  | thm h => exact (Ded.thm h).const
  | @hyp χ h =>
    rcases h with rfl | h
    · exact .mp (.mp (.thm (.distrib χ (imp χ χ) χ)) (.thm (.weaken _ _))) (.thm (.weaken _ _))
    · exact (Ded.hyp h).const
  | mp _ _ ih1 ih2 => exact .mp (.mp (.thm (.distrib _ _ _)) ih1) ih2

theorem Ded.exfalso {Γ : Set (Form P)} {φ : Form P} (h : Ded Γ bot) : Ded Γ φ :=
  .mp (.thm (.dne φ)) h.const

/-- No contradiction can be derived. -/
def Consistent (Γ : Set (Form P)) : Prop := ¬ Ded Γ bot

/-- Maximal consistent sets, the worlds of the canonical model. -/
def MaxCons (Γ : Set (Form P)) : Prop := Maximal Consistent Γ

theorem exists_maxCons {Γ : Set (Form P)} (h : Consistent Γ) : ∃ M, Γ ⊆ M ∧ MaxCons M := by
  refine zorn_subset_nonempty {Δ | Consistent Δ} (fun c hc hchain hne => ?_) Γ h
  refine ⟨⋃₀ c, fun hbot => ?_, fun s hs => Set.subset_sUnion_of_mem hs⟩
  have key : ∀ {φ : Form P}, Ded (⋃₀ c) φ → ∃ Δ ∈ c, Ded Δ φ := by
    intro φ hφ
    induction hφ with
    | thm h => exact ⟨hne.some, hne.some_mem, .thm h⟩
    | hyp h => obtain ⟨Δ, hΔ, h⟩ := h; exact ⟨Δ, hΔ, .hyp h⟩
    | mp _ _ ih1 ih2 =>
      obtain ⟨Δ, hΔ, h1⟩ := ih1
      obtain ⟨Δ', hΔ', h2⟩ := ih2
      rcases hchain.total hΔ hΔ' with hs | hs
      · exact ⟨Δ', hΔ', .mp (h1.mono hs) h2⟩
      · exact ⟨Δ, hΔ, .mp h1 (h2.mono hs)⟩
  obtain ⟨Δ, hΔ, h⟩ := key hbot
  exact hc hΔ h

namespace MaxCons

variable {M : Set (Form P)} (hM : MaxCons M)
include hM

theorem mem_or_neg (φ : Form P) : φ ∈ M ∨ Ded M (neg φ) := by
  by_cases h : Consistent (insert φ M)
  · exact .inl (hM.2 h (Set.subset_insert _ _) (Set.mem_insert _ _))
  · exact .inr (not_not.1 h).intro

theorem mem_iff (φ : Form P) : φ ∈ M ↔ Ded M φ :=
  ⟨.hyp, fun h => (hM.mem_or_neg φ).resolve_right fun h' => hM.1 (.mp h' h)⟩

theorem imp_mem (φ ψ : Form P) : imp φ ψ ∈ M ↔ (φ ∈ M → ψ ∈ M) := by
  constructor
  · intro h h'
    exact (hM.mem_iff _).2 (.mp (.hyp h) (.hyp h'))
  · intro h
    rw [hM.mem_iff]
    rcases hM.mem_or_neg φ with h' | h'
    · exact (Ded.hyp (h h')).const
    · exact ((h'.mono (Set.subset_insert _ _)).mp (.hyp (Set.mem_insert _ _))).exfalso.intro

end MaxCons

/-- What follows from the obligations in `M` is obligatory according to `M`. -/
theorem Ded.ob {M : Set (Form P)} {φ : Form P} (h : Ded {ψ | Form.ob ψ ∈ M} φ) : Ded M (Form.ob φ) := by
  induction h with
  | thm h => exact .thm (.nec h)
  | hyp h => exact .hyp h
  | mp _ _ ih1 ih2 => exact .mp (.mp (.thm (.K _ _)) ih1) ih2

/-- The canonical model. -/
def canonical (P : Type u) : Model P {M : Set (Form P) // MaxCons M} where
  R M N := ∀ φ, ob φ ∈ M.1 → φ ∈ N.1
  val p M := atom p ∈ M.1

theorem canonical_serial : (canonical P).Serial := by
  rintro ⟨M, hM⟩
  have hc : Consistent {ψ | ob ψ ∈ M} := fun h => by
    have h1 : Ded M (ob bot) := h.ob
    have h2 : Ded M (ob (neg bot)) := .thm (.nec (Ded.intro (Γ := ∅) (.hyp (Set.mem_insert _ _))).toThm)
    exact hM.1 (.mp (.mp (.thm (.D _)) h1) h2)
  obtain ⟨N, hN, hN'⟩ := exists_maxCons hc
  exact ⟨⟨N, hN'⟩, fun φ h => hN h⟩

theorem truth (φ : Form P) : ∀ M : {M : Set (Form P) // MaxCons M}, (canonical P).Sat M φ ↔ φ ∈ M.1 := by
  induction φ with
  | atom p => exact fun M => Iff.rfl
  | bot => exact fun M => ⟨fun h => h.elim, fun h => M.2.1 (.hyp h)⟩
  | imp φ ψ ih1 ih2 => exact fun M => by rw [M.2.imp_mem, ← ih1, ← ih2]; rfl
  | ob φ ih =>
    refine fun M => ⟨fun h => ?_, fun h N hN => (ih N).2 (hN φ h)⟩
    by_contra hno
    have hc : Consistent (insert (neg φ) {ψ | ob ψ ∈ M.1}) := fun hbot =>
      hno ((M.2.mem_iff _).2 (Ded.ob (.mp (.thm (.dne φ)) hbot.intro)))
    obtain ⟨N, hN, hN'⟩ := exists_maxCons hc
    have h1 : φ ∈ N := (ih ⟨N, hN'⟩).1 (h ⟨N, hN'⟩ fun ψ hψ => hN (Set.mem_insert_of_mem _ hψ))
    exact hN'.1 (.mp (.hyp (hN (Set.mem_insert _ _))) (.hyp h1))

/-- Entry 83, **soundness and strong completeness of KD**: `φ` can be derived from the assumptions `Γ`
iff `φ` is true at every world of every serial Kripke model at which all of `Γ` is true. -/
theorem ded_iff_serial (Γ : Set (Form P)) (φ : Form P) :
    Ded Γ φ ↔ ∀ (W : Type u) (M : Model P W), M.Serial → ∀ w, (∀ ψ ∈ Γ, M.Sat w ψ) → M.Sat w φ := by
  refine ⟨fun h W M hM w hw => h.sound M hM w hw, fun h => ?_⟩
  by_contra hno
  have hc : Consistent (insert (neg φ) Γ) := fun hbot => hno (.mp (.thm (.dne φ)) hbot.intro)
  obtain ⟨M, hM, hM'⟩ := exists_maxCons hc
  have h1 := (truth φ ⟨M, hM'⟩).1 (h _ (canonical P) canonical_serial ⟨M, hM'⟩ fun ψ hψ =>
    (truth ψ _).2 (hM (Set.mem_insert_of_mem _ hψ)))
  exact hM'.1 (.mp (.hyp (hM (Set.mem_insert _ _))) (.hyp h1))

/-- Entry 83, **deontic consistency**: the theorems of standard deontic logic KD are exactly the formulas
that are valid on all serial Kripke frames. -/
theorem thm_iff_serial (φ : Form P) :
    Thm φ ↔ ∀ (W : Type u) (M : Model P W), M.Serial → ∀ w, M.Sat w φ := by
  refine ⟨fun h W M hM w => h.sound M hM w, fun h => Ded.toThm ((ded_iff_serial ∅ φ).2 ?_)⟩
  exact fun W M hM w _ => h W M hM w

/-- Entry 83, soundness holds for worlds in any universe. -/
theorem sound {φ : Form P} (h : Thm φ) {W : Type v} (M : Model P W) (hM : M.Serial) (w : W) :
    M.Sat w φ := h.sound M hM w

/-- KD is consistent. -/
theorem not_thm_bot : ¬ Thm (bot : Form P) := fun h =>
  h.sound (W := Unit) ⟨fun _ _ => True, fun _ _ => True⟩ (fun w => ⟨w, trivial⟩) ()

/-- Entry 83: conflicting obligations `Oφ` and `O¬φ` are inconsistent in KD. -/
theorem no_conflict (φ : Form P) : ¬ Consistent {ob φ, ob (neg φ)} := fun h =>
  h (.mp (.mp (.thm (.D φ)) (.hyp (by simp))) (.hyp (by simp)))

end Discipline.Deontic
