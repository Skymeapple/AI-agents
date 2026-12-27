import Rosetta.Gate
import Rosetta.Science
/-!
# Worked examples, end to end
-/
namespace Rosetta.Examples
open Rosetta

set_option maxRecDepth 20000

/-! ## Language and logic: a syllogism

Read `P0` as "is human" and `P1` as "is mortal". -/

def premise1 : String := "对任意 x0 ， 如果 ( x0 满足 P0 ) 那么 ( x0 满足 P1 )"
def premise2 : String := "( x1 满足 P0 )"
def conclusion : String := "( x1 satisfies P1 )"

theorem syllogism : ∃ a b c, zh.read premise1 = some a ∧ zh.read premise2 = some b ∧
    en.read conclusion = some c ∧ Entails [a, b] c :=
  ⟨.all 0 (.imp (.pred 0 (.var 0)) (.pred 1 (.var 0))), .pred 0 (.var 1), .pred 1 (.var 1),
    by decide +kernel, by decide +kernel, by decide +kernel,
    check_sound (.impE (.allE (.var 1) (.hyp 0)) (.hyp 1)) (by decide +kernel)⟩

/-! ## Mathematics: `0 + n = n`, stated in Chinese, proved by induction -/

def zeroAdd : Form := .eq (.add (.lit 0) (.var 0)) (.var 0)
def zeroAddText : String := "对任意 x0 ， ( ( 0 加 x0 ) 等于 x0 )"

/-- The induction axiom for `0 + n = n`, then the arithmetic axioms. -/
def hyps : List Form := (induct 0 zeroAdd).toList ++ arith

/-- Base: `0 + 0 = 0`. Step: `0 + (n + 1) = (0 + n) + 1`, then rewrite `0 + n` to `n`. -/
def zeroAddProof : Pf :=
  .impE (.hyp 0) (.andI (.allE (.lit 0) (.hyp 1))
    (.allI 0 (.impI zeroAdd
      (.rw 9 (.eq (.add (.lit 0) (.add (.var 0) (.lit 1))) (.add (.var 9) (.lit 1)))
        (.hyp 0) (.allE (.var 0) (.allE (.lit 0) (.hyp 3)))))))

/-- Text, parsed formula, checked proof and Lean's own `Nat` meet in one statement. -/
theorem zero_add_from_text :
    zh.read zeroAddText = some (.all 0 zeroAdd) ∧ ∀ n : Nat, 0 + n = n := by
  refine ⟨by decide +kernel, ?_⟩
  have h : check hyps zeroAddProof = some (.all 0 zeroAdd) := by decide +kernel
  refine check_sound zeroAddProof h (natModel fun _ _ => True) (fun _ => (0 : Nat)) ?_
  intro g hg
  rcases List.mem_append.mp hg with hg | hg
  · exact induct_true (Option.mem_toList.mp hg) _ _
  · exact arith_true _ _ g hg

/-! ## A proposer that is wrong twice and then right -/

def guess : Nat → Pf
  | 0 => .hyp 0
  | 1 => .falseE (.all 0 zeroAdd) (.hyp 1)
  | _ => zeroAddProof

example : (solve zh hyps zeroAddText guess 2).isNone := by decide +kernel
example : (solve zh hyps zeroAddText guess 3).isSome := by decide +kernel

/-! ## Science: units

`x0` force, `x1` mass, `x2` acceleration, `x3` velocity. -/

def physics : Nat → Dim
  | 0 => ⟨1, 1, -2⟩
  | 1 => ⟨1, 0, 0⟩
  | 2 => ⟨0, 1, -2⟩
  | 3 => ⟨0, 1, -1⟩
  | _ => ⟨0, 0, 0⟩

def newton : Form := .eq (.var 0) (.mul (.var 1) (.var 2))
def aristotle : Form := .eq (.var 0) (.mul (.var 1) (.var 3))

theorem newton_units (u : Units) (ρ : Nat → Rat) :
    rescale u physics ρ 0 = rescale u physics ρ 1 * rescale u physics ρ 2 ↔
      ρ 0 = ρ 1 * ρ 2 :=
  units_invariant u physics (fun _ _ => True) newton (by decide) ρ

/-- The checker rejects `F = m v`, and rightly: its truth depends on the units. -/
theorem aristotle_units : aristotle.dimOk physics = false ∧
    ∃ (u : Units) (ρ : Nat → Rat),
      aristotle.eval (ratModel fun _ _ => True) ρ ∧
      ¬ aristotle.eval (ratModel fun _ _ => True) (rescale u physics ρ) :=
  ⟨by decide, ⟨1, 1, 2, by decide, by decide, by decide⟩, fun _ => 1,
    by simp [aristotle], by
      simp only [aristotle, Form.eval, Term.eval, rescale]
      decide +kernel⟩

/-! ## What is rejected -/

-- ill-sorted: "x0 and 1"
example : math.read "( x0 ∧ 1 )" = none := by decide +kernel
-- unfinished
example : zh.read "如果 真 那么" = none := by decide +kernel
-- a word from another language
example : en.read "( x0 等于 x0 )" = none := by decide +kernel
-- substitution that would capture a variable
example : (Form.ex 1 (.eq (.var 0) (.var 1))).subst 0 (.var 1) = none := by decide

end Rosetta.Examples
