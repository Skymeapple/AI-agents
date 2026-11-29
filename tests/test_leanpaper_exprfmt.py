"""Formulas survive the trip Lean -> LaTeX -> Lean, so the paper cannot misstate one."""

import pytest

from leanpaper.exprfmt import canonical, from_latex, to_latex

EXPRESSIONS = [
    "2 * sumTo n = n * (n + 1)",
    "∀ (n m k : Nat), n * (m + k) = n * m + n * k",
    "∃ m, n ≤ m ∧ m % 2 = 0",
    "x ^ (n + 1) = x ^ n * x",
    "h₁ : a✝ ∈ s",
    "fun x => f x.1 (g x)",
    "xs.length = (xs ++ []).length",
    "¬p ∨ q → p → q",
    "a[i]! = b",
    "foo_bar x' y",
    "(p → q) → (q → r) → p → r",
    "x :: xs ++ [] = x :: xs",
    "P : Nat → Prop",
    "α → β × γ",
    "{a b : Nat}",
    "⦃s : Nat⦄",
    "[Field K]",
    "s.Gammaℝ = Complex.Gammaℝ s",
]


@pytest.mark.parametrize("expr", EXPRESSIONS)
def test_round_trip_is_exact(expr):
    assert from_latex(to_latex(expr)) == expr


def test_application_is_spaced_and_commands_do_not_run_into_letters():
    assert to_latex("f x") == r"f\,x"
    assert to_latex("¬p") == r"\neg{}p"
    assert to_latex("sumTo n") == r"\mathrm{sumTo}\,n"


def test_exponent_group_is_braced_whole():
    assert to_latex("x ^ (n + 1)") == "x^{(n + 1)}"


def test_hand_written_latex_is_understood():
    assert canonical(from_latex(r"2\cdot n \leq m")) == canonical("2 * n ≤ m")
    assert canonical(from_latex(r"a \wedge b \implies c")) == canonical("a ∧ b → c")
    assert from_latex(r"\frac{n+1}{2}") == "(n+1) / (2)"
    assert canonical(from_latex(r"n \in \mathbb{N}")) == canonical("n ∈ Nat")


def test_canonical_ignores_spacing_but_not_content():
    assert canonical("n*(n+1)") == canonical("n * (n + 1)")
    assert canonical("f x") != canonical("fx")
    assert canonical("2 * k") != canonical("2 * (k + 1)")


def test_mathlib_blackboard_letters():
    assert to_latex("a b : ℝ") == r"a\,b : \mathbb{R}"
    assert canonical(from_latex(to_latex("x : ℝ"))) == canonical("x : ℝ") == canonical("x : Real")
