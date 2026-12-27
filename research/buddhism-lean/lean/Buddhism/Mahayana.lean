/-! # 大乘专题：菩萨愿、佛性、唯识、因陀罗网 -/
namespace Buddhism.Mahayana

/-! ## 菩萨愿 -/

/-- 严格的“先度尽众生，后自成佛”：我入涅槃之前，其他一切众生都已先入。 -/
def Postpones {B : Type} (enter : B → Nat → Prop) (i : B) : Prop :=
  ∀ t, enter i t → ∀ j, j ≠ i → ∃ t', t' < t ∧ enter j t'

/-- **两位菩萨互相等待，则谁也不入**。 -/
theorem two_postponing_deadlock {B : Type} {enter : B → Nat → Prop} {i j : B} (hij : i ≠ j)
    (hi : Postpones enter i) (hj : Postpones enter j) :
    ∀ t, ¬ enter i t ∧ ¬ enter j t := by
  intro t
  induction t using Nat.strongRecOn with
  | _ t ih =>
    constructor
    · intro h
      have ⟨t', ht, h'⟩ := hi t h j (Ne.symm hij)
      exact (ih t' ht).2 h'
    · intro h
      have ⟨t', ht, h'⟩ := hj t h i hij
      exact (ih t' ht).1 h'

/-- 较弱的读法“不先于众生”（可以同时）没有此困难：众生皆发此愿而皆成就。 -/
theorem together_is_possible (B : Type) :
    ∃ enter : B → Nat → Prop,
      (∀ i t, enter i t → ∀ j, ∃ t', t' ≤ t ∧ enter j t') ∧ ∀ i, ∃ t, enter i t :=
  ⟨fun _ t => t = 0, fun _ t h _ => ⟨t, Nat.le_refl t, h⟩, fun _ => ⟨0, rfl⟩⟩

/-! ## 佛性：成佛的可达性 -/

variable {S : Type}

inductive Reach (step : S → S → Prop) : S → S → Prop
  | refl (s) : Reach step s s
  | head {a b c} : step a b → Reach step b c → Reach step a c

def BuddhaNature (step : S → S → Prop) (buddha : S → Prop) (s : S) : Prop :=
  ∃ b, buddha b ∧ Reach step s b
/-- 陷阱：非空、无佛、走不出去的状态集。对应“一阐提”。 -/
def Trap (step : S → S → Prop) (buddha : S → Prop) (A : S → Prop) : Prop :=
  (∃ s, A s) ∧ (∀ s, A s → ¬ buddha s) ∧ ∀ a b, A a → step a b → A b

/-- **一切众生悉有佛性，当且仅当没有走不出去的陷阱**。 -/
theorem universal_buddha_nature_iff (step : S → S → Prop) (buddha : S → Prop) :
    (∀ s, BuddhaNature step buddha s) ↔ ¬ ∃ A, Trap step buddha A := by
  constructor
  · intro h ⟨A, ⟨s, hs⟩, hn, hc⟩
    have ⟨b, hb, hr⟩ := h s
    have : ∀ a c, Reach step a c → A a → A c := by
      intro a c hr
      induction hr with
      | refl => exact id
      | head hab _ ih => exact fun ha => ih (hc _ _ ha hab)
    exact hn b (this s b hr hs) hb
  · intro h s
    apply Classical.byContradiction
    intro hs
    apply h
    refine ⟨fun x => ¬ BuddhaNature step buddha x, ⟨s, hs⟩, ?_, ?_⟩
    · exact fun x hx hb => hx ⟨x, hb, .refl x⟩
    · exact fun a b ha hab ⟨c, hc, hr⟩ => ha ⟨c, hc, .head hab hr⟩

/-- 悉有佛性是实质主张，不是逻辑必然：两种世界都有模型。 -/
theorem buddha_nature_independent :
    (∃ (step : Bool → Bool → Prop) (buddha : Bool → Prop), (∃ s, buddha s) ∧
      ∀ s, BuddhaNature step buddha s) ∧
    (∃ (step : Bool → Bool → Prop) (buddha : Bool → Prop), (∃ s, buddha s) ∧
      ¬ ∀ s, BuddhaNature step buddha s) := by
  refine ⟨⟨fun _ b => b = true, fun b => b = true, ⟨true, rfl⟩,
    fun s => ⟨true, rfl, .head rfl (.refl _)⟩⟩,
    ⟨fun a b => a = b, fun b => b = true, ⟨true, rfl⟩, ?_⟩⟩
  rw [universal_buddha_nature_iff]
  exact fun h => h ⟨fun b => b = false, ⟨false, rfl⟩, fun s hs => by simp [hs],
    fun a b ha hab => hab ▸ ha⟩

/-! ## 唯识 -/

/-- **所缘不可还原**：若两个不同的外境给出相同的了别，则没有方法由了别确定外境。
这只说外境不可知，并不推出外境不存在。 -/
theorem experience_underdetermines {W E : Type} (exp : W → E) {a b : W} (hab : a ≠ b)
    (h : exp a = exp b) : ¬ ∃ recover : E → W, ∀ w, recover (exp w) = w := by
  intro ⟨r, hr⟩
  exact hab ((hr a).symm.trans ((congrArg r h).trans (hr b)))

/-- 三性：`base` 是依他起；`overlay` 是遍计所执的能所二取。 -/
structure Cognition (P O : Type) where
  base : P
  overlay : Option O
/-- 转依：去掉遍计所执。 -/
def Cognition.awaken {P O} (e : Cognition P O) : Cognition P O := { e with overlay := none }
/-- 圆成实：依他起上没有遍计所执。 -/
def Cognition.Perfected {P O} (e : Cognition P O) : Prop := e.overlay = none

/-- 圆成实与依他起非异非不异：转依不改变依他起，而转依前后相同，当且仅当本无遍计所执。 -/
theorem three_natures {P O} (e : Cognition P O) :
    e.awaken.Perfected ∧ e.awaken.base = e.base ∧ (e.awaken = e ↔ e.Perfected) := by
  have ⟨b, o⟩ := e
  refine ⟨rfl, rfl, ?_⟩
  simp only [Cognition.awaken, Cognition.Perfected, Cognition.mk.injEq, true_and]
  exact eq_comm

/-! ## 因陀罗网 -/

/-- 帝网：任何两法都辗转相依。 -/
def IndraNet (dep : S → S → Prop) : Prop := ∀ i j, Relation.TransGen dep i j

/-- **一即一切**：若某法所依遍及一切，而一切又都依待它，则全体成帝网。
只需一个枢纽，不必逐对假设。 -/
theorem one_is_all {dep : S → S → Prop} (hub : S) (out : ∀ j, Relation.TransGen dep hub j)
    (back : ∀ i, Relation.TransGen dep i hub) : IndraNet dep :=
  fun i j => (back i).trans (out j)

/-- 帝网与良基不相容：圆融的世界没有最底层的法。 -/
theorem indra_net_no_foundation [Nonempty S] {dep : S → S → Prop} (h : IndraNet dep) :
    ¬ WellFounded fun c d => dep d c := by
  intro wf
  have ⟨s⟩ := ‹Nonempty S›
  induction s using wf.induction with
  | _ s ih =>
    have : ∀ a b, Relation.TransGen dep a b → ∃ c, dep a c := by
      intro a b hr
      induction hr with
      | single h => exact ⟨_, h⟩
      | tail _ _ ih => exact ih
    have ⟨c, hc⟩ := this s s (h s s)
    exact ih c hc

end Buddhism.Mahayana
