/-! # 道：修行的收敛、四果、四禅 -/
namespace Buddhism.Path

/-- 不退：余惑从不增加。 -/
def NoBacksliding (m : Nat → Nat) : Prop := ∀ t, m (t + 1) ≤ m t
/-- 修必有功：余惑未尽时修行，则余惑减少。 -/
def Effective (practice : Nat → Prop) (m : Nat → Nat) : Prop :=
  ∀ t, practice t → m t ≠ 0 → m (t + 1) < m t

theorem antitone {m} (h : NoBacksliding m) {s t : Nat} (hst : s ≤ t) : m t ≤ m s := by
  induction t with
  | zero => have : s = 0 := by omega
            subst this; exact Nat.le_refl _
  | succ t ih =>
    by_cases e : s = t + 1
    · subst e; exact Nat.le_refl _
    · exact Nat.le_trans (h t) (ih (by omega))

/-- **道谛**：修必有功且不退，则只要一再修行（不必不间断），余惑必尽，且尽后不复起。 -/
theorem recurrent_practice_completes {practice m} (hb : NoBacksliding m)
    (he : Effective practice m) (hp : ∀ T, ∃ t, T ≤ t ∧ practice t) :
    ∃ T, ∀ t, T ≤ t → m t = 0 := by
  have key : ∀ n s, m s ≤ n → ∃ T, m T = 0 := by
    intro n
    induction n with
    | zero => exact fun s hs => ⟨s, by omega⟩
    | succ n ih =>
      intro s hs
      have ⟨t, hst, ht⟩ := hp s
      by_cases h0 : m t = 0
      · exact ⟨t, h0⟩
      · have := he t ht h0
        have := antitone hb hst
        exact ih (t + 1) (by omega)
  have ⟨T, hT⟩ := key (m 0) 0 (Nat.le_refl _)
  exact ⟨T, fun t ht => by have := antitone hb ht; omega⟩

/-- 不间断的修行，至多 `m 0` 步完成。 -/
theorem continuous_practice_bound {practice m} (hb : NoBacksliding m)
    (he : Effective practice m) (hp : ∀ t, practice t) : m (m 0) = 0 := by
  have key : ∀ t, m t ≤ m 0 - t := by
    intro t
    induction t with
    | zero => exact Nat.le_refl _
    | succ t ih =>
      by_cases h : m t = 0
      · have := hb t; omega
      · have := he t (hp t) h; omega
  have := key (m 0); omega

/-- **不退这个前提不可少**：若会退，则一再修行也可能永不完成。 -/
theorem backsliding_defeats_practice :
    ∃ (practice : Nat → Prop) (m : Nat → Nat), Effective practice m ∧
      (∀ T, ∃ t, T ≤ t ∧ practice t) ∧ ∀ t, m t ≠ 0 := by
  refine ⟨fun t => t % 2 = 1, fun t => 1 + t % 2, ?_, fun T => ⟨2 * T + 1, by omega, by omega⟩,
    fun t => by show 1 + t % 2 ≠ 0; omega⟩
  intro t ht _
  have ht : t % 2 = 1 := ht
  show 1 + (t + 1) % 2 < 1 + t % 2
  omega

/-! ## 四果与十结 -/

/-- 十结：身见、疑、戒禁取、欲贪、嗔、色贪、无色贪、慢、掉举、无明。 -/
inductive Fetter
  | selfView | doubt | rites | sensualDesire | illWill
  | formDesire | formlessDesire | conceit | restlessness | ignorance
  deriving DecidableEq, Repr
open Fetter

/-- 每一结的强度：0 已断，1 薄，2 全。 -/
abbrev Mind := Fetter → Fin 3

def StreamEnterer (m : Mind) : Prop := m selfView = 0 ∧ m doubt = 0 ∧ m rites = 0
def OnceReturner (m : Mind) : Prop := StreamEnterer m ∧ m sensualDesire ≤ 1 ∧ m illWill ≤ 1
def NonReturner (m : Mind) : Prop := StreamEnterer m ∧ m sensualDesire = 0 ∧ m illWill = 0
def Arahant (m : Mind) : Prop := ∀ f, m f = 0

theorem fruits_nested (m : Mind) :
    (Arahant m → NonReturner m) ∧ (NonReturner m → OnceReturner m) ∧
    (OnceReturner m → StreamEnterer m) := by
  refine ⟨fun h => ⟨⟨h _, h _, h _⟩, h _, h _⟩, fun h => ⟨h.1, ?_, ?_⟩, fun h => h.1⟩
  · rw [h.2.1]; decide
  · rw [h.2.2]; decide

/-- 四果两两不同：每一级都有恰止于此者。 -/
theorem fruits_strict :
    (∃ m, StreamEnterer m ∧ ¬ OnceReturner m) ∧ (∃ m, OnceReturner m ∧ ¬ NonReturner m) ∧
    (∃ m, NonReturner m ∧ ¬ Arahant m) := by
  refine ⟨⟨fun f => match f with | selfView | doubt | rites => 0 | _ => 2, ⟨rfl, rfl, rfl⟩, ?_⟩,
    ⟨fun f => match f with | selfView | doubt | rites => 0 | _ => 1,
      ⟨⟨rfl, rfl, rfl⟩, by decide, by decide⟩, ?_⟩,
    ⟨fun f => match f with | selfView | doubt | rites | sensualDesire | illWill => 0 | _ => 1,
      ⟨⟨rfl, rfl, rfl⟩, rfl, rfl⟩, ?_⟩⟩
  · exact fun h => absurd h.2.1 (by decide)
  · exact fun h => absurd h.2.1 (by decide)
  · exact fun h => absurd (h ignorance) (by decide)

/-! ## 四禅（论书归纳的禅支） -/

/-- 寻、伺、喜、乐、心一境性、舍。 -/
inductive Factor | applied | sustained | joy | ease | onePointed | equanimity
  deriving DecidableEq, Repr
open Factor

def jhana : Fin 4 → List Factor
  | 0 => [applied, sustained, joy, ease, onePointed]
  | 1 => [joy, ease, onePointed]
  | 2 => [ease, onePointed]
  | 3 => [equanimity, onePointed]

/-- 前三禅依次只减不增；第四禅舍乐而得舍；心一境性贯穿始终。 -/
theorem jhana_progression :
    (∀ f ∈ jhana 1, f ∈ jhana 0) ∧ (∀ f ∈ jhana 2, f ∈ jhana 1) ∧
    ease ∉ jhana 3 ∧ equanimity ∈ jhana 3 ∧ ∀ i, onePointed ∈ jhana i := by decide

end Buddhism.Path
