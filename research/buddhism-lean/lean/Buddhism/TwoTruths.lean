/-! # 二谛、四句、即非是名

胜义的陈述 = 不依赖任何命名与区分的陈述，即在一切置换下不变的谓词。 -/
namespace Buddhism.TwoTruths

variable {D : Type}

/-- 置换（重新命名）。 -/
structure Renaming (D : Type) where
  to : D → D
  inv : D → D
  left : ∀ x, inv (to x) = x
  right : ∀ x, to (inv x) = x

def Ultimate (P : D → Prop) : Prop := ∀ (r : Renaming D) x, P (r.to x) ↔ P x
/-- 分别：能区分某两个法。 -/
def Discriminates (P : D → Prop) : Prop := ∃ a b, P a ∧ ¬ P b

open Classical in
noncomputable def swapFun (a b x : D) : D := if x = a then b else if x = b then a else x

theorem swap_swap (a b x : D) : swapFun a b (swapFun a b x) = x := by
  unfold swapFun
  by_cases h1 : x = a
  · subst h1; by_cases h : b = x <;> simp [h]
  · by_cases h2 : x = b
    · subst h2; simp [h1]
    · simp [h1, h2]

noncomputable def swap (a b : D) : Renaming D :=
  ⟨swapFun a b, swapFun a b, swap_swap a b, swap_swap a b⟩

/-- **胜义无分别**：谓词是胜义的，当且仅当它不区分任何法。 -/
theorem ultimate_iff_no_discrimination (P : D → Prop) : Ultimate P ↔ ¬ Discriminates P := by
  constructor
  · intro h ⟨a, b, ha, hb⟩
    apply hb
    have := (h (swap a b) a).2 ha
    simpa [swap, swapFun] using this
  · intro h r x
    constructor
    · exact fun hp => Classical.byContradiction fun hn => h ⟨_, _, hp, hn⟩
    · exact fun hp => Classical.byContradiction fun hn => h ⟨_, _, hp, hn⟩

/-- **涅槃与世间，无有少分别**：胜义谓词对任何两者的判定都相同。
这不说两者在世俗上相同。 -/
theorem samsara_nirvana {P : D → Prop} (h : Ultimate P) (samsara nirvana : D) :
    P samsara ↔ P nirvana := by
  have h' := (ultimate_iff_no_discrimination P).1 h
  exact ⟨fun a => Classical.byContradiction fun b => h' ⟨_, _, a, b⟩,
    fun a => Classical.byContradiction fun b => h' ⟨_, _, a, b⟩⟩

/-- 世俗的区分仍然成立：只要有两个不同的法，就有能区分它们的谓词。 -/
theorem conventional_distinction {a b : D} (h : a ≠ b) : Discriminates (· = a) :=
  ⟨a, b, rfl, fun e => h e.symm⟩

/-! ## “所谓 X，即非 X，是名 X” -/

/-- 若三个 X 是同一命题，此句自相矛盾。 -/
theorem diamond_flat_inconsistent (X : Prop) : ¬ (X ∧ ¬ X) := fun ⟨a, b⟩ => b a

/-- 若“即非”是否定其胜义性，则对一切有所分别的谓词，此句都成立：
世俗上确有是 X 者，而 X 不是胜义谓词。 -/
theorem diamond_levelled {X : D → Prop} (h : Discriminates X) :
    (∃ x, X x) ∧ ¬ Ultimate X := by
  have ⟨a, _, ha, _⟩ := h
  exact ⟨⟨a, ha⟩, fun hu => (ultimate_iff_no_discrimination X).1 hu h⟩

/-! ## 四句：是、非、亦是亦非、非是非非 -/

/-- 同时否定四句，在普通逻辑（含直觉主义逻辑）中不一致。 -/
theorem catuskoti_flat_inconsistent (P : Prop) :
    ¬ (¬ P ∧ ¬ ¬ P ∧ ¬ (P ∧ ¬ P) ∧ ¬ (¬ P ∧ ¬ ¬ P)) := fun ⟨a, b, _⟩ => b a

/-- 四值逻辑的值：（被断定为真，被断定为假）。 -/
abbrev Four := Bool × Bool
def corner : Fin 4 → Four → Bool
  | 0, v => v.1 && !v.2
  | 1, v => !v.1 && v.2
  | 2, v => v.1 && v.2
  | 3, v => !v.1 && !v.2

/-- 四值逻辑中，四句恰有一句成立。所以改用四值逻辑仍不能四句皆否。 -/
theorem four_valued_exactly_one (v : Four) :
    ∃ i, corner i v = true ∧ ∀ j, corner j v = true → j = i := by
  have ⟨a, b⟩ := v
  cases a <;> cases b
  · exact ⟨3, by decide⟩
  · exact ⟨1, by decide⟩
  · exact ⟨0, by decide⟩
  · exact ⟨2, by decide⟩

/-- `none`：问题的预设不成立，无从回答（无记）。 -/
def assertible (i : Fin 4) : Option Four → Prop
  | some v => corner i v = true
  | none => False

/-- **无记**：四句皆不可说，当且仅当问题的预设不成立。火灭后去了何方，即属此类。 -/
theorem reject_all_iff_unanswerable (q : Option Four) :
    (∀ i, ¬ assertible i q) ↔ q = none := by
  cases q with
  | none => exact ⟨fun _ => rfl, fun _ _ h => h⟩
  | some v =>
    refine ⟨fun h => ?_, fun h => nomatch h⟩
    have ⟨i, hi, _⟩ := four_valued_exactly_one v
    exact absurd hi (h i)

end Buddhism.TwoTruths
