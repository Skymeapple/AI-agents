import Buddhism.System
import Buddhism.TwoTruths
/-! # 佛身：法身、报身、化身 -/
namespace Buddhism.BuddhaBodies
open System TwoTruths Emptiness NobleTruths

/-! ## 三身一异 -/

/-- 若“三身即一”指三身各自与佛等同，则三身不能有任何差别。 -/
theorem strict_identity_collapses {X : Type} {buddha dharma enjoyment emanation : X}
    (h1 : dharma = buddha) (h2 : enjoyment = buddha) (h3 : emanation = buddha) :
    dharma = enjoyment ∧ enjoyment = emanation := ⟨h1.trans h2.symm, h2.trans h3.symm⟩

inductive Body | dharma | enjoyment | emanation
  deriving DecidableEq, Repr

/-- 三身读作一佛的三个方面，则一体而有别，没有矛盾：
一个佛，三个方面两两不同。 -/
theorem aspects_consistent :
    ∃ (Buddha View : Type) (aspect : Body → Buddha → View),
      (∀ a b : Buddha, a = b) ∧ ∀ b x y, x ≠ y → aspect x b ≠ aspect y b :=
  ⟨Unit, Body, fun x _ => x, fun _ _ => rfl, fun _ _ _ h => h⟩

/-- 见佛的阶位：凡夫、菩萨、佛。 -/
inductive Seer | ordinary | bodhisattva | buddha
  deriving DecidableEq, Repr
/-- 化身普现；报身菩萨以上得见；法身唯佛与佛乃能究尽。 -/
def sees : Seer → List Body
  | .ordinary => [.emanation]
  | .bodhisattva => [.emanation, .enjoyment]
  | .buddha => [.emanation, .enjoyment, .dharma]

theorem vision_nested :
    (∀ b ∈ sees .ordinary, b ∈ sees .bodhisattva) ∧ (∀ b ∈ sees .bodhisattva, b ∈ sees .buddha) ∧
    .enjoyment ∉ sees .ordinary ∧ .dharma ∉ sees .bodhisattva := by decide

/-! ## 化身：月映万川 -/

/-- **差别在机不在佛**：同一法身随机应现，若两人所见不同，则必是两人根机不同。 -/
theorem difference_lies_in_capacity {Buddha Being Capacity Form : Type}
    (manifest : Buddha → Capacity → Form) (capacity : Being → Capacity) (d : Buddha) {a b : Being}
    (h : manifest d (capacity a) ≠ manifest d (capacity b)) : capacity a ≠ capacity b :=
  fun e => h (congrArg (manifest d) e)

/-- 诸佛同一法身：胜义上任何两佛无可分别；世俗上（如本愿）仍可区分。 -/
theorem buddhas_share_dharma_body {Buddha : Type} (a b : Buddha) :
    (∀ P : Buddha → Prop, Ultimate P → (P a ↔ P b)) ∧
    (a ≠ b → ∃ P : Buddha → Prop, P a ∧ ¬ P b) :=
  ⟨fun _ h => samsara_nirvana h a b, fun h => ⟨(· = a), rfl, fun e => h e.symm⟩⟩

/-! ## 法身常住 -/

/-- 化身有灭：凡属世间诸法的佛身，终有不在之时。 -/
theorem emanation_passes {W : World} (A : Axioms W) (body : W.Dharma) (t : Nat) :
    ∃ t', t ≤ t' ∧ ¬ W.present t' body := A.impermanent body t

/-- **法身不是诸法之一**：若以恒常现起为法身的定义，则它不能是世间的任何一法。 -/
theorem dharma_body_not_a_dharma {W : World} (A : Axioms W) (d : W.Dharma) :
    ¬ ∀ t, W.present t d := fun h => have ⟨t, _, hn⟩ := A.impermanent d 0; hn (h t)

/-- 从时刻 `n` 起看的同一世界。 -/
def shift (W : World) (n : Nat) : World where
  Dharma := W.Dharma
  dep := W.dep
  present t := W.present (n + t)
  ignorance t := W.ignorance (n + t)
  clinging t := W.clinging (n + t)
  practice t := W.practice (n + t)

/-- **法性常住**：“若佛出世，若不出世，法性常住。”诸法无常，而法则在任何时刻起都同样成立。
因此把法身理解为法则而非某一法，“法身常住”与“诸行无常”就不相矛盾。 -/
theorem law_abides {W : World} (A : Axioms W) (n : Nat) : Axioms (shift W n) where
  conditionality t d := A.conditionality (n + t) d
  impermanent x t := by
    have ⟨t', ht, hn⟩ := A.impermanent x (n + t)
    refine ⟨t' - n, by omega, ?_⟩
    show ¬ W.present (n + (t' - n)) x
    rwa [show n + (t' - n) = t' by omega]
  clingingNeedsIgnorance t x := A.clingingNeedsIgnorance (n + t) x
  clingingPersists t x := A.clingingPersists (n + t) x
  noBacksliding t := A.noBacksliding (n + t)
  effective t := A.effective (n + t)

end Buddhism.BuddhaBodies
