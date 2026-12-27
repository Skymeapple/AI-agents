import Buddhism.Marks
/-! # 阿毗达磨的分类：蕴、处、界、诸法

法数本身取自论书；这里验证的是各种分类之间互相吻合。 -/
namespace Buddhism.Abhidharma
open Buddhism.Marks (Skandha)

/-- 六根门：眼、耳、鼻、舌、身、意。 -/
inductive Sense | eye | ear | nose | tongue | body | mind
  deriving DecidableEq, Repr
def Sense.all : List Sense := [.eye, .ear, .nose, .tongue, .body, .mind]

/-- 十二处：六内处、六外处。 -/
inductive Ayatana | inner (s : Sense) | outer (s : Sense)
  deriving DecidableEq, Repr
/-- 十八界：六根、六境、六识。 -/
inductive Dhatu | faculty (s : Sense) | object (s : Sense) | consciousness (s : Sense)
  deriving DecidableEq, Repr

def Ayatana.all : List Ayatana := Sense.all.map .inner ++ Sense.all.map .outer
def Dhatu.all : List Dhatu :=
  Sense.all.map .faculty ++ Sense.all.map .object ++ Sense.all.map .consciousness

/-- 界归入处：六识界都归入意处。 -/
def Dhatu.toAyatana : Dhatu → Ayatana
  | .faculty s => .inner s
  | .object s => .outer s
  | .consciousness _ => .inner .mind

theorem ayatana_twelve : Ayatana.all.length = 12 ∧ Ayatana.all.Nodup ∧ ∀ a, a ∈ Ayatana.all := by
  refine ⟨by decide, by decide, fun a => ?_⟩
  cases a <;> rename_i s <;> cases s <;> decide

theorem dhatu_eighteen : Dhatu.all.length = 18 ∧ Dhatu.all.Nodup ∧ ∀ a, a ∈ Dhatu.all := by
  refine ⟨by decide, by decide, fun a => ?_⟩
  cases a <;> rename_i s <;> cases s <;> decide

/-- 十八界是十二处的细分：每一处都有对应的界，意处对应七界，其余各处恰对应一界。 -/
theorem dhatu_refines_ayatana : ∀ a ∈ Ayatana.all,
    (Dhatu.all.filter (·.toAyatana = a)).length = if a = .inner .mind then 7 else 1 := by decide

/-! ## 五位：说一切有部七十五法与唯识百法 -/

/-- 法的类别。心所中受与想各自成蕴，其余归行蕴。 -/
inductive Kind | form | mind | feeling | perception | otherMental | dissociated | unconditioned
  deriving DecidableEq, Repr
def Kind.all : List Kind :=
  [.form, .mind, .feeling, .perception, .otherMental, .dissociated, .unconditioned]

/-- 所属之蕴；无为法不属于任何蕴。 -/
def Kind.skandha : Kind → Option Skandha
  | .form => some .form
  | .mind => some .consciousness
  | .feeling => some .feeling
  | .perception => some .perception
  | .otherMental | .dissociated => some .formations
  | .unconditioned => none

/-- 《俱舍论》系统：色 11、心 1、心所 46、不相应行 14、无为 3。 -/
def kosha : Kind → Nat
  | .form => 11 | .mind => 1 | .feeling => 1 | .perception => 1
  | .otherMental => 44 | .dissociated => 14 | .unconditioned => 3
/-- 《百法明门论》：色 11、心 8、心所 51、不相应行 24、无为 6。 -/
def hundred : Kind → Nat
  | .form => 11 | .mind => 8 | .feeling => 1 | .perception => 1
  | .otherMental => 49 | .dissociated => 24 | .unconditioned => 6

def total (c : Kind → Nat) (p : Kind → Bool) : Nat := ((Kind.all.filter p).map c).sum

theorem totals : total kosha (fun _ => true) = 75 ∧ total hundred (fun _ => true) = 100 := by
  decide

/-- **五蕴摄尽有为法，且不摄无为法**。 -/
theorem skandhas_cover_exactly_conditioned (k : Kind) :
    k.skandha = none ↔ k = .unconditioned := by cases k <;> decide

/-- 两个系统的有为法数：72 与 94。 -/
theorem conditioned_totals :
    total kosha (·.skandha.isSome) = 72 ∧ total hundred (·.skandha.isSome) = 94 := by decide

/-! ## 道品 -/

/-- 八正道。 -/
inductive PathFactor
  | view | resolve | speech | action | livelihood | effort | mindfulness | concentration
  deriving DecidableEq, Repr
/-- 三学：戒、定、慧。 -/
inductive Training | morality | concentration | wisdom
  deriving DecidableEq, Repr
def PathFactor.training : PathFactor → Training
  | .view | .resolve => .wisdom
  | .speech | .action | .livelihood => .morality
  | .effort | .mindfulness | .concentration => .concentration

/-- 八正道遍及三学，缺一学则道不全。 -/
theorem path_covers_trainings (t : Training) : ∃ f : PathFactor, f.training = t := by
  cases t
  · exact ⟨.speech, rfl⟩
  · exact ⟨.effort, rfl⟩
  · exact ⟨.view, rfl⟩

/-- 三十七道品：四念处、四正勤、四神足、五根、五力、七觉支、八正道。 -/
theorem thirty_seven : [4, 4, 4, 5, 5, 7, 8].sum = 37 := by decide
/-- 一念三千：十界互具，各具十如是，再乘三种世间。 -/
theorem three_thousand : 10 * 10 * 10 * 3 = 3000 := by decide

end Buddhism.Abhidharma
