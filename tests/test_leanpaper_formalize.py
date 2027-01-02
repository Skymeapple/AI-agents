"""Sentences of a paper are read back into the Lean they stand for."""

import pytest

from leanpaper.formalize import lean_name, parse_statement, sentence_to_tactic

CASES = [
    ("This is exactly `hq`.", "exact hq"),
    ("Apply `Nat.le_trans`. It remains to show $a \\le b$.", "apply Nat.le_trans"),
    ("Rewrite with `Nat.mul_add`, `ih`. It remains to show $x = y$.", "rw [Nat.mul_add, ih]"),
    ("Rewrite with `foo` in `h`. We now have $p$ (`h`).", "rw [foo] at h"),
    ("This follows by linear arithmetic over the integers and natural numbers (`omega`).", "omega"),
    ("This follows by linear arithmetic.", "omega"),
    ("This follows by simplification.", "simp"),
    ("This follows by simplification (`simp [foo]`).", "simp [foo]"),
    ("Split the goal into its parts. It remains to show (1) $q$; (2) $p$.", "constructor"),
    ("Take the witness $2 \\cdot n$. It remains to show $n \\le 2 \\cdot n$.", "exists 2 * n"),
    ("Unfold the definition of `sumTo`. It remains to show $a = b$.", "unfold sumTo"),
    ("We prove the left alternative. It remains to show $q$.", "left"),
    ("Assume $p \\to q$ (`hpq`) and $p$ (`hp`). It remains to show $q$.", "intro hpq hp"),
    ("Let $n : \\mathbb{N}$ be arbitrary. It remains to show $0 \\le n$.", "intro n"),
    ("Decompose `h`. We now have $p$ (`hp`) and $q$ (`hq`).", "obtain ⟨hp, hq⟩ := h"),
    ("We claim $q$ (`hq`), by `hpq hp`.", "have hq : q := hpq hp"),
    ("Suppose the contrary (`by_contra hn`). We now have $\\neg{}p$ (`hn`).", "by_contra hn"),
    ("Run `constructor <;> omega`. This closes the goal.", "constructor <;> omega"),
    ("The proof is the term `⟨h.2, h.1⟩`.", "exact ⟨h.2, h.1⟩"),
    ("An arbitrary remark (Lean: `decide`).", "decide"),
]


@pytest.mark.parametrize("sentence,tactic", CASES)
def test_sentence_to_tactic(sentence, tactic):
    assert sentence_to_tactic(sentence) == tactic


def test_structure_depends_on_what_follows():
    assert sentence_to_tactic("We argue by induction on $n$.", has_children=True) == "induction n with"
    assert sentence_to_tactic("We argue by induction on $n$.") == "induction n"
    case = "**Case** `succ`. Here $k : \\mathbb{N}$ and $P\\,k$ (`ih`). We must show $P\\,(k + 1)$."
    assert sentence_to_tactic(case, parent_tactic="induction n with") == "| succ k ih =>"
    assert sentence_to_tactic(case, parent_tactic="constructor") == "case succ k ih =>"
    assert sentence_to_tactic("We claim $r$ (`hr`):", has_children=True) == "have hr : r := by"


def test_unrecognised_prose_is_not_guessed():
    assert sentence_to_tactic("A moment's thought about the two cases shows the claim.") is None


def test_statement_in_the_tool_s_own_form():
    text = "Let $p\\,q : \\mathrm{Prop}$. Assume $p \\land q$ (`h`). Then $q \\land p$."
    assert parse_statement(text) == ("(p q : Prop) (h : p ∧ q)", "q ∧ p")


def test_statement_in_ordinary_prose():
    text = "Let $a$ and $b$ be natural numbers. Suppose $a \\leq b$ (`h`). Then $a + 0 \\leq 0 + b$."
    assert parse_statement(text) == ("(a b : Nat) (h : a ≤ b)", "a + 0 ≤ 0 + b")
    assert parse_statement("If $p$ then $p \\lor q$.") == ("(h1 : p)", "p ∨ q")
    assert parse_statement("We have $1 + 1 = 2$.") == ("", "1 + 1 = 2")


def test_statement_without_a_conclusion_is_rejected():
    assert parse_statement("Let $n$ be a natural number.") is None
    assert parse_statement("Primes are interesting.") is None


def test_lean_name():
    assert lean_name("sumTo_formula", "x") == "sumTo_formula"
    assert lean_name("Gauss's formula", "x") == "Gauss_s_formula"
    assert lean_name(None, "result_1") == "result_1"


def test_implicit_and_instance_arguments_keep_their_brackets():
    text = (r"Let $\{a\,b : \mathbb{N}\}$ and $[\mathrm{Inhabited}\,\alpha]$. "
            r"Assume $a \le b$ (`h`). Then $a < b + 1$.")
    assert parse_statement(text) == ("{a b : Nat} [Inhabited α] (h : a ≤ b)", "a < b + 1")
    assert parse_statement(r"Let $\lBrace s : \mathbb{C}\rBrace$. Then $s = s$.") == ("⦃s : Complex⦄", "s = s")
