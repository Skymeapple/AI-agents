import Buddhism.NobleTruths
import Buddhism.TwoTruths
/-! # 慈悲 -/
namespace Buddhism.Compassion
open NobleTruths TwoTruths

variable {B : Type}

/-! ## 舍：怨亲平等 -/

/-- 平等心：对各有情的关切，在任意互换身份之下不变。 -/
def Impartial (care : B → Nat) : Prop := ∀ (r : Renaming B) b, care (r.to b) = care b

/-- **怨亲平等**：平等心恰是对一切有情关切相同。 -/
theorem impartial_iff_equal (care : B → Nat) : Impartial care ↔ ∀ a b, care a = care b := by
  constructor
  · intro h a b
    have := h (swap a b) a
    simpa [swap, swapFun] using this.symm
  · exact fun h r b => h _ _

/-! ## 同体大悲：寂天的论证 -/

/-- `care b s`：认为有情 `b` 所受的苦 `s` 应当除去。
苦无主：是否应除，与是谁之苦无关。 -/
def Ownerless {S : Type} (care : B → S → Prop) : Prop := ∀ s a b, care a s ↔ care b s

/-- **自他平等**：苦无主，又认为自己的苦当除，则一切有情的苦都当除。 -/
theorem ownerless_extends_self_care {S : Type} {care : B → S → Prop} (h : Ownerless care)
    (me : B) (hme : ∀ s, care me s) : ∀ b s, care b s := fun b s => (h s me b).1 (hme s)

/-- **缺口**：仅凭苦无主（无我）推不出慈悲，漠视一切苦同样满足它。
“自己的苦当除”这个前提不可少。 -/
theorem ownerless_allows_indifference :
    ∃ care : B → Unit → Prop, Ownerless care ∧ ∀ b s, ¬ care b s :=
  ⟨fun _ _ => False, fun _ _ _ => Iff.rfl, fun _ _ h => h⟩

/-! ## 悲而不苦

`well t b`：时刻 `t` 有情 `b` 安乐。悲 = 见苦则助；它与执取是两件事。 -/

/-- 悲：凡不安乐者，皆施以救助。 -/
def Compassionate (well help : Nat → B → Prop) : Prop := ∀ t b, ¬ well t b → help t b

/-- 爱见大悲：执取他人必须安乐，则在无常的世间，自己反复受苦。 -/
theorem attached_compassion_suffers {well : Nat → B → Prop} (h : WorldImpermanent well)
    {cling : B → Prop} (hc : ∃ b, cling b) (T : Nat) :
    ∃ t, T ≤ t ∧ Dukkha well (fun _ => cling) t := clinging_brings_dukkha h hc T

/-- **大悲无苦**：无论世间如何，都可以普救一切苦者而自己无苦，只要不执取。 -/
theorem compassion_without_dukkha (well : Nat → B → Prop) :
    ∃ (help : Nat → B → Prop) (cling : B → Prop),
      Compassionate well help ∧ ∀ t, ¬ Dukkha well (fun _ => cling) t :=
  ⟨fun t b => ¬ well t b, fun _ => False, fun _ _ h => h,
    no_clinging_no_dukkha well fun _ h => h⟩

/-! ## 自利利他

二人各自选择是否助人：助人者付出 `c`，受助者得 `g`，且 `c < g`。 -/

def payoff (c g : Int) (iHelp youHelp : Bool) : Int :=
  (if youHelp then g else 0) - (if iHelp then c else 0)

/-- **利他即自利**：
一、只计自己，则不论对方如何，不助总是更优；
二、自他并计，则不论对方如何，相助总是更优；
三、人人如第二种心，每个人自己所得也多于人人如第一种心。 -/
theorem mutual_benefit {c g : Int} (hc : 0 < c) (hg : c < g) :
    (∀ y, payoff c g true y < payoff c g false y) ∧
    (∀ y, payoff c g false y + payoff c g y false < payoff c g true y + payoff c g y true) ∧
    payoff c g false false < payoff c g true true := by
  refine ⟨fun y => ?_, fun y => ?_, ?_⟩
  · cases y <;> simp [payoff] <;> omega
  · cases y <;> simp [payoff] <;> omega
  · simp [payoff]; omega

/-- 但单方行慈者，自己所得最少：上面第三条依赖相互性，慈悲不能只以自利为据。 -/
theorem unilateral_cost {c g : Int} (hc : 0 < c) (hg : c < g) (i y : Bool) :
    payoff c g true false ≤ payoff c g i y := by
  cases i <;> cases y <;> simp [payoff] <;> omega

end Buddhism.Compassion
