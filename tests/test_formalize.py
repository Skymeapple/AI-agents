"""formalize: no draft may be returned as faithful unless every check agreed.

The model is always scripted. Tests marked ``needs_lean`` use the real compiler
and run only when FORMALIZE_LEAN_PROJECT points at a built Mathlib project.
"""

import os

import pytest

from formalize import FormalizeError, LeanProject, LeanReport, formalize
from formalize.lean import PROJECT_ENV

needs_lean = pytest.mark.skipif(not os.environ.get(PROJECT_ENV), reason=f"{PROJECT_ENV} not set")

GOLDBACH = "Every even number greater than 2 is a sum of two primes."
GOLDBACH_LEAN = "∀ n : ℕ, 2 < n → Even n → ∃ p q : ℕ, p.Prime ∧ q.Prime ∧ p + q = n"
PASS = {"differences": [], "faithful": True}


def draft(statement, vocabulary=(), definitions=(), **extra):
    return {"is_proposition": True, "why_not": "", "reading": "r", "assumptions": [],
            "open_scoped": [], "statement": statement,
            "vocabulary": [dict(zip(("name", "type", "meaning"), v)) for v in vocabulary],
            "definitions": [dict(zip(("name", "binders", "type", "body", "meaning"), d))
                            for d in definitions], **extra}


class Script:
    """Plays back drafts and reviews, recording each prompt."""

    def __init__(self, drafts, reviews=(PASS,)):
        self.drafts, self.reviews, self.prompts = list(drafts), list(reviews), []

    def __call__(self, system, prompt, schema):
        keys = set(schema["properties"])
        kind = ("draft" if "statement" in keys else "review" if "faithful" in keys else "read_back")
        self.prompts.append((kind, prompt))
        if kind == "read_back":
            return {"back_translation": "literal reading"}
        return (self.drafts if kind == "draft" else self.reviews).pop(0)

    def seen(self, kind):
        return [p for k, p in self.prompts if k == kind]


class FakeLean:
    """Accepts the statement (probes fail) unless told what to report."""

    def __init__(self, reply=None):
        self.reply, self.sources = reply, []

    def check(self, source):
        self.sources.append(source)
        if self.reply:
            return self.reply(source)
        return LeanReport(accepted(source))


def line_of(source, needle):
    return next(i for i, l in enumerate(source.splitlines(), 1) if needle in l)


def accepted(source, axioms="does not depend on any axioms"):
    return (("information", line_of(source, "#print axioms"), f"'Formalized.statement' {axioms}"),
            ("error", line_of(source, "probe_true__"), "unsolved"),
            ("error", line_of(source, "probe_false__"), "unsolved"))


def test_accepted_statement_is_a_prop_and_not_a_claimed_proof():
    result = formalize(GOLDBACH, project=FakeLean(), ask=Script([draft(GOLDBACH_LEAN)]))
    assert result.ok and result.rounds == 1
    assert "def statement : Prop :=" in result.lean
    assert GOLDBACH_LEAN in result.lean
    assert "theorem" not in result.lean and "sorry" not in result.lean
    assert "probe" not in result.lean


def test_read_back_never_sees_the_original_text():
    script, lean = Script([draft(GOLDBACH_LEAN)]), FakeLean()
    result = formalize(GOLDBACH, project=lean, ask=script)
    assert GOLDBACH in result.lean
    assert GOLDBACH not in script.seen("read_back")[0]
    assert GOLDBACH in script.seen("review")[0]


def test_lean_error_goes_back_to_the_model():
    def reply(source):
        if "Nat.Prim " in source:
            return LeanReport((("error", line_of(source, "Nat.Prim "), "unknown constant"),))
        return LeanReport(accepted(source))

    script = Script([draft("∃ p, Nat.Prim p"), draft("∃ p, Nat.Prime p")])
    result = formalize("There is a prime.", project=FakeLean(reply), ask=script)
    assert result.ok and result.rounds == 2
    assert "unknown constant" in script.seen("draft")[1]
    assert len(script.seen("review")) == 1


def test_difference_in_meaning_goes_back_to_the_model():
    script = Script([draft("∀ n : ℕ, 0 < n"), draft("∀ n : ℕ, 0 ≤ n")],
                    [{"differences": ["fails at n = 0"], "faithful": False}, PASS])
    result = formalize("Natural numbers are nonnegative.", project=FakeLean(), ask=script)
    assert result.ok and result.rounds == 2
    assert "fails at n = 0" in script.seen("draft")[1]


@pytest.mark.parametrize("review", [
    {"differences": ["domain differs"], "faithful": True},
    {"differences": [], "faithful": False},
])
def test_inconsistent_review_is_not_acceptance(review):
    result = formalize("x", project=FakeLean(), ask=Script([draft("True")] * 2, [review] * 2),
                       max_rounds=2)
    assert result.status == "failed" and not result.ok and result.problems


def test_silence_from_lean_is_not_acceptance():
    result = formalize("x", project=FakeLean(lambda s: LeanReport(())),
                       ask=Script([draft("True")]), max_rounds=1)
    assert result.problems == ("Lean did not confirm the statement",)


def test_nonstandard_axiom_is_rejected():
    lean = FakeLean(lambda s: LeanReport(accepted(s, "depends on axioms: [propext, sorryAx]")))
    result = formalize("x", project=lean, ask=Script([draft("True")]), max_rounds=1)
    assert not result.ok and "sorryAx" in result.problems[0]


def test_timeout_is_rejected():
    lean = FakeLean(lambda s: LeanReport((), timed_out=True))
    result = formalize("x", project=lean, ask=Script([draft("True")]), max_rounds=1)
    assert not result.ok and "timed out" in result.problems[0]


@pytest.mark.parametrize("bad", [
    "True)\n#eval IO.println 1\n(True", "True) axiom h : False", "sorry", "by_elab foo",
    "True -- rest", "True /- rest", "by run_tac foo", 'include_str "x" = ""',
    "True) end Formalized", "True) @[simp] (True",
])
def test_fragment_that_is_more_than_a_term_never_reaches_lean(bad):
    lean = FakeLean()
    result = formalize("x", project=lean, ask=Script([draft(bad)]), max_rounds=1)
    assert not result.ok and result.problems
    assert lean.sources == []


@pytest.mark.parametrize("fine", ["∀ n : ℕ, n%2 < 2", "∀ s : Finset ℕ, 0 ≤ #s ",
                                  "∀ a : ℤ, a - -a = 2 * a", "∀ I : Set ℝ, IsOpen I → I.end = 1"])
def test_ordinary_terms_are_not_mistaken_for_commands(fine):
    lean = FakeLean()
    formalize("x", project=lean, ask=Script([draft(fine)]), max_rounds=1)
    assert lean.sources


def test_undefined_words_become_parameters_not_axioms():
    vocab = [("Person", "Type", "people"), ("Mortal", "Person → Prop", "is mortal")]
    result = formalize("All men are mortal.", project=FakeLean(),
                       ask=Script([draft("∀ x, Mortal x", vocab)]))
    assert "def statement (Person : Type) (Mortal : Person → Prop) : Prop" in result.lean
    assert "axiom" not in result.lean
    assert [t.meaning for t in result.vocabulary] == ["people", "is mortal"]


def test_unused_parameter_is_rejected():
    result = formalize("x", project=FakeLean(), max_rounds=1,
                       ask=Script([draft("True", [("P", "Prop", "p")])]))
    assert result.problems == ("the parameter `P` is never used",)


def test_question_is_reported_as_not_a_proposition():
    script = Script([draft("", is_proposition=False, why_not="a question")])
    result = formalize("Is it raining?", project=FakeLean(), ask=script)
    assert result.status == "not_a_proposition" and result.problems == ("a question",)
    assert not result.ok


def test_text_cannot_close_the_docstring():
    lean = FakeLean()
    formalize("one -/ axiom h : False /- two", project=lean, ask=Script([draft("True")]))
    assert "-/ axiom" not in lean.sources[0]


def test_model_failure_is_raised():
    def ask(*_):
        raise FormalizeError("refusal")
    with pytest.raises(FormalizeError):
        formalize("x", project=FakeLean(), ask=ask)


# --- Real compiler ----------------------------------------------------------

SOCRATES = [("Person", "Type", "people"), ("Mortal", "Person → Prop", "is mortal"),
            ("socrates", "Person", "Socrates")]

ACCEPTED = [
    ("goldbach", draft(GOLDBACH_LEAN), "neither"),
    ("false claim stays false", draft("∀ n : ℕ, n < 5"), None),
    ("refuted", draft("(2 : ℕ) + 2 = 5"), "refutes"),
    ("proved", draft("(2 : ℕ) + 2 = 4"), "proves"),
    ("vacuous", draft("∀ n : ℕ, n < 0 → ∃ p q : ℕ, p.Prime ∧ q.Prime ∧ p + q = n"), "proves"),
    ("scoped notation", draft("Tendsto (fun n : ℕ => 1 / (n : ℝ)) atTop (𝓝 0)".replace(
        "Tendsto", "Filter.Tendsto").replace("atTop", "Filter.atTop"),
        open_scoped=["Topology"]), "neither"),
    ("vocabulary", draft("(∀ x, Mortal x) → Mortal socrates", SOCRATES), "proves"),
    ("instance parameter", draft("∃ x, Mortal x", SOCRATES[:2] + [
        ("instFintype", "Fintype Person", "finitely many people")]), "neither"),
    ("definition", draft("∃ n, Perfect n ∧ Odd n", definitions=[
        ("Perfect", "(n : ℕ)", "Prop", "0 < n ∧ ∑ d ∈ n.properDivisors, d = n", "perfect")]),
        "neither"),
    ("definition in parameter type", draft("∀ x, Good x", [("Good", "Pt → Prop", "good")],
        [("Pt", "", "Type", "ℝ × ℝ", "a point")]), "neither"),
    ("multi-line", draft("∀ ε : ℝ, 0 < ε →\n  ∃ δ : ℝ, 0 < δ ∧\n    δ < ε"), None),
]


@needs_lean
@pytest.mark.parametrize("d,probe", [c[1:] for c in ACCEPTED], ids=[c[0] for c in ACCEPTED])
def test_real_lean_accepts(d, probe):
    result = formalize("x", ask=Script([d]), max_rounds=1)
    assert result.ok, result.problems
    if probe:
        assert probe in result.probe
    # What the caller receives must compile by itself, without the probes.
    assert not [m for m in LeanProject().check(result.lean).messages if m[0] == "error"]


@needs_lean
@pytest.mark.parametrize("statement", [
    "∀ n : ℕ, Nat.Prim n",       # unknown name
    "(2 : ℕ) + 2",               # not a proposition
    "∀ x : α, x = x",            # undeclared type must not be auto-bound
    "∀ n : ℕ, (n > 2",           # unbalanced
    "True) (True",               # not one term
])
def test_real_lean_rejects(statement):
    result = formalize("x", ask=Script([draft(statement)]), max_rounds=1)
    assert result.status == "failed" and result.problems and not result.back_translation


@needs_lean
def test_real_lean_does_not_see_api_keys(monkeypatch):
    monkeypatch.setenv("ANTHROPIC_API_KEY", "secret")
    source = 'run_cmd do\n  if (← IO.getEnv "ANTHROPIC_API_KEY").isSome then throwError "leaked"\n'
    report = LeanProject().check("import Lean\nopen Lean Elab Command\n" + source)
    assert not [m for m in report.messages if m[0] == "error"]


@needs_lean
def test_real_lean_timeout_is_reported():
    assert LeanProject(timeout=0.05).check("import Mathlib").timed_out
