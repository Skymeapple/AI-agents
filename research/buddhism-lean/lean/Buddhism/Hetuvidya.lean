/-! # 因明：因三相与九句因

`p` 是宗的主词（有法），`H` 是因，`S` 是所立法。同品、异品都除开 `p`。 -/
namespace Buddhism.Hetuvidya

variable {X : Type}

def Sapaksha (S : X → Prop) (p x : X) : Prop := x ≠ p ∧ S x
def Vipaksha (S : X → Prop) (p x : X) : Prop := x ≠ p ∧ ¬ S x

/-- 因三相：遍是宗法性、同品定有性、异品遍无性。 -/
structure Trairupya (H S : X → Prop) (p : X) : Prop where
  subject : H p
  similar : ∃ x, Sapaksha S p x ∧ H x
  dissimilar : ∀ x, Vipaksha S p x → ¬ H x

/-- 遍充：凡有因处皆有所立法，主词也包括在内。 -/
def Pervasion (H S : X → Prop) : Prop := ∀ x, H x → S x

/-- **三相具足仍不蕴涵结论**（在除宗有法的读法下）。 -/
theorem trairupya_not_deductive :
    ∃ (H S : Bool → Prop) (p : Bool), Trairupya H S p ∧ ¬ S p :=
  ⟨fun _ => True, fun x => x = true, false,
    ⟨trivial, ⟨true, ⟨by decide, rfl⟩, trivial⟩,
      fun x ⟨h1, h2⟩ => by cases x <;> simp_all⟩, by decide⟩

/-- **缺的恰是遍充**：三相具足时，结论成立当且仅当遍充成立。 -/
theorem conclusion_iff_pervasion {H S : X → Prop} {p : X} (h : Trairupya H S p) :
    S p ↔ Pervasion H S := by
  constructor
  · intro hs x hx
    by_cases e : x = p
    · exact e ▸ hs
    · exact Classical.byContradiction fun hn => h.dissimilar x ⟨e, hn⟩ hx
  · exact fun hv => hv p h.subject

/-! ## 九句因 -/

/-- 因在某一品中的分布：遍有、一分有、遍无。 -/
inductive Dist | all | some | none
  deriving DecidableEq, Repr
def Dist.list : List Dist := [.all, .some, .none]

def IsDist (H Q : X → Prop) : Dist → Prop
  | .all => (∃ x, Q x) ∧ ∀ x, Q x → H x
  | .some => (∃ x, Q x ∧ H x) ∧ ∃ x, Q x ∧ ¬ H x
  | .none => ∀ x, Q x → ¬ H x

inductive Verdict | valid | contradictory | inconclusive
  deriving DecidableEq, Repr
/-- 陈那的判定：正因、相违、不定。 -/
def verdict : Dist → Dist → Verdict
  | .all, .none | .some, .none => .valid
  | .none, .all | .none, .some => .contradictory
  | _, _ => .inconclusive

def wheel : List (Dist × Dist) := Dist.list.flatMap fun s => Dist.list.map fun v => (s, v)

/-- 九句中：正因二、相违二、不定五。 -/
theorem wheel_counts :
    (wheel.filter fun q => verdict q.1 q.2 = .valid).length = 2 ∧
    (wheel.filter fun q => verdict q.1 q.2 = .contradictory).length = 2 ∧
    (wheel.filter fun q => verdict q.1 q.2 = .inconclusive).length = 5 := by decide

/-- 九句因与因三相一致：判为正因，当且仅当后二相成立。 -/
theorem wheel_correct {H S : X → Prop} {p : X} {s v : Dist}
    (hs : IsDist H (Sapaksha S p) s) (hv : IsDist H (Vipaksha S p) v) :
    verdict s v = .valid ↔
      (∃ x, Sapaksha S p x ∧ H x) ∧ ∀ x, Vipaksha S p x → ¬ H x := by
  have h2 : (∃ x, Sapaksha S p x ∧ H x) ↔ s ≠ .none := by
    cases s with
    | all => have ⟨⟨x, hx⟩, h⟩ := hs; simp; exact ⟨x, hx, h x hx⟩
    | some => simp; exact hs.1
    | none => simp; exact hs
  have h3 : (∀ x, Vipaksha S p x → ¬ H x) ↔ v = .none := by
    cases v with
    | all => have ⟨⟨x, hx⟩, h⟩ := hv; simp; exact ⟨x, hx, h x hx⟩
    | some => simp; exact hv.1
    | none => simp; exact hv
  rw [h2, h3]
  cases s <;> cases v <;> decide

end Buddhism.Hetuvidya
