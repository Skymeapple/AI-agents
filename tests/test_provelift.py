"""provelift: the checker proves, refutes or declines, and never guesses."""
import random
from fractions import Fraction

import pytest

z3 = pytest.importorskip("z3")

from provelift import calibrate, check, cobol, java, loop, runtime, sem  # noqa: E402
from provelift.sem import Unsupported, num  # noqa: E402

needs_toolchains = pytest.mark.skipif(not runtime.available,
                                      reason="needs cobc and javac")


def program(body, work="01 W1 PIC 9(3)V99 VALUE 0.", link="05 A PIC S9(3)V99.\n05 B PIC S9(3)V99."):
    return cobol.parse(f"""IDENTIFICATION DIVISION.
PROGRAM-ID. T1 IS INITIAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
{work}
LINKAGE SECTION.
01 REC.
{link}
PROCEDURE DIVISION USING REC.
MAIN-P.
{body}
GOBACK.
""")


def klass(body, extra=""):
    return ("import java.math.BigDecimal;\nimport java.math.RoundingMode;\n"
            f"class T {{ {extra} static void run(Rec r) {{ {body} }} }}")


CAP = 'static final BigDecimal CAP = new BigDecimal("1000");'


def test_proves_a_faithful_translation():
    p = program("COMPUTE B ROUNDED = A * 1.5")
    v = check.check(p, klass("r.b = r.a.multiply(new BigDecimal(\"1.5\"))"
                             ".setScale(2, RoundingMode.HALF_UP).remainder(CAP);", CAP))
    assert v.status == "proved"


@pytest.mark.parametrize("java_body", [
    # forgets that the high-order digits are lost
    'r.b = r.a.multiply(new BigDecimal("1.5")).setScale(2, RoundingMode.HALF_UP);',
    # wrong rounding
    'r.b = r.a.multiply(new BigDecimal("1.5")).setScale(2, RoundingMode.DOWN).remainder(CAP);',
])
@pytest.mark.parametrize("tests", [0, 300])
def test_refutes_with_an_input_that_replays(java_body, tests):
    p = program("COMPUTE B ROUNDED = A * 1.5")
    v = check.check(p, klass(java_body, CAP), tests=tests)
    assert v.status == "refuted" and v.expected != v.actual
    assert check.eval_cobol(p, v.case) == v.expected


def test_solver_finds_a_difference_at_a_single_input():
    p = program("MOVE A TO B")
    v = check.check(p, klass('if (r.a.compareTo(new BigDecimal("317.77")) == 0) '
                             "{ r.b = BigDecimal.ONE; } else { r.b = r.a; }"), tests=0)
    assert v.status == "refuted" and v.case["A"] == 31777 and v.by == "solver"


def test_java_that_can_throw_is_refuted():
    p = program("COMPUTE B = 1 / A")
    v = check.check(p, klass("r.b = BigDecimal.ONE.divide(r.a, 2, RoundingMode.DOWN);"), tests=0)
    assert v.status == "refuted" and v.case["A"] == 0 and v.actual is None


def test_pro_rata_needs_the_quotient_lemma():
    """B <= A whenever the share is at most the whole, so nothing overflows."""
    p = program("IF D > 0 AND N NOT > D COMPUTE B = A * N / D ELSE MOVE 0 TO B END-IF",
                link="05 A PIC 9(7)V99.\n05 N PIC 9(3).\n05 D PIC 9(3).\n05 B PIC 9(7)V99.")
    v = check.check(p, klass(
        "if (r.d.signum() > 0 && r.n.compareTo(r.d) <= 0) "
        "r.b = r.a.multiply(r.n).divide(r.d, 2, RoundingMode.DOWN); "
        "else r.b = BigDecimal.ZERO;"))
    assert v.status == "proved"


@pytest.mark.parametrize("body", [
    "GO TO MAIN-P", "COMPUTE B = FUNCTION ABS(A)", "DISPLAY A",
    "DIVIDE A BY 3 GIVING B REMAINDER W1", "COMPUTE B = (A / 3 + 1) / 7",
    "IF 100 < 1.25 MOVE 0 TO B END-IF", "IF A / B > 1 MOVE 0 TO B END-IF",
])
def test_unmodelled_cobol_is_declined(body):
    with pytest.raises((Unsupported, check.OutOfScope)):
        p = program(body)
        check.eval_cobol(p, {"A": 100, "B": 0})


def test_helper_may_take_its_modulus_as_text():
    p = program("COMPUTE B = A * 2")
    help_ = ("static BigDecimal s(BigDecimal v, int d, String m) "
             "{ return v.setScale(d, RoundingMode.DOWN).remainder(new BigDecimal(m)); } "
             "static BigDecimal s(BigDecimal v, String m) { return s(v, 2, m); }")
    two = 'r.b = s(r.a.multiply(new BigDecimal(2)), "%s");'
    assert check.check(p, klass(two % "1000", help_)).status == "proved"
    assert check.check(p, klass(two % "100", help_)).status == "refuted"


def test_break_leaves_only_the_inner_loop():
    p = program("COMPUTE B = 6")
    v = check.check(p, klass(
        "int n = 0; for (int i = 0; i < 3; i++) { for (int j = 0; j < 9; j++) "
        "{ if (j == 2) break; n++; } } r.b = new BigDecimal(n);"))
    assert v.status == "proved"


@pytest.mark.parametrize("body", [
    "r.b = r.a.divide(new BigDecimal(\"3\"));", "r.b = r.a.sqrt(null);",
    "r.b = new BigDecimal(\"1E+2\");", "if (r.a.equals(r.b)) { r.b = r.a; }",
    "switch (1) { }", "r.b = r.a.setScale(0);",
])
def test_unmodelled_java_is_never_proved(body):
    assert check.check(program("MOVE A TO B"), klass(body)).status == "unsupported"


def test_initial_value_takes_the_scale_of_its_field():
    """12.5 in PIC 9(4)V99 was once read back as 1.25 after a SIZE ERROR."""
    p = program("COMPUTE W1 = 99999 ON SIZE ERROR CONTINUE END-COMPUTE MOVE W1 TO B",
                work="01 W1 PIC 9(3)V99 VALUE 12.5.")
    assert check.eval_cobol(p, {"A": 0, "B": 0})["B"] == 1250


def test_second_size_clause_belongs_to_the_outer_statement():
    p = program("MULTIPLY 2 BY A ON SIZE ERROR SUBTRACT 1 FROM W1 ON SIZE ERROR CONTINUE "
                "NOT ON SIZE ERROR CONTINUE NOT ON SIZE ERROR MOVE 7 TO B END-MULTIPLY")
    assert check.eval_cobol(p, {"A": 100, "B": 0})["B"] == 700


def test_rounding_matches_decimal_module():
    import decimal as d
    rng = random.Random(0)
    modes = {m: getattr(d, "ROUND_" + m) for m in java.MODES}
    with d.localcontext(prec=80):
        for _ in range(3000):
            a, b = rng.randint(-5000, 5000), rng.choice([-7, -3, 2, 3, 8, 40])
            m = rng.choice(sorted(modes))
            got = sem.divide(num(a, 1), num(b), 1, m)
            want = (d.Decimal(a) / 10 / b).quantize(d.Decimal("0.1"), modes[m])
            assert Fraction(got.t, 10 ** got.s) == Fraction(want), (a, b, m)


def test_split_covers_the_corpus_once():
    names = sum(loop.split().values(), [])
    assert len(names) == len(set(names))
    assert set(names) == {p.stem for p in loop.CORPUS.glob("*.cbl")}


def test_distiller_never_sees_gate_or_test_programs(monkeypatch):
    sp, prompts = loop.split(), []
    monkeypatch.setattr(loop, "verify", lambda p, s: check.Verdict("compile", "x"))

    def model(prompt, draw=0):
        return {"text": "class T {}", "usd": 0, "out_tokens": 0}

    def teacher(prompt, draw=0):
        prompts.append(prompt)
        return {"text": "notes", "usd": 0, "out_tokens": 0}

    notes, history = loop.evolve(model, teacher, sp["hard_propose"], sp["hard_gate"],
                                 generations=1, log=lambda *_: None)
    assert notes == "" and not history[-1]["accepted"]  # no gain, so not adopted
    for name in sp["hard_gate"] + sp["hard_test"] + sp["routine_test"]:
        assert loop.load(name).source not in prompts[0]


@needs_toolchains
@pytest.mark.parametrize("kind", ["cobol", "java"])
def test_interpreters_agree_with_the_real_toolchains(kind):
    """Fixed seeds; `python -m provelift.cli calibrate` runs many more."""
    one = {"cobol": calibrate.one_cobol, "java": calibrate.one_java}[kind]
    got = [one(seed, 100) for seed in range(5040, 5058)]
    assert not [d for s, d in got if s == "disagree"]
    assert sum(s == "agree" for s, _ in got) >= 8


@needs_toolchains
def test_quotients_keep_38_more_digits():
    """The digit at which cobc stops dividing is visible after scaling back up."""
    p = program("COMPUTE B = A / 3 * 3", link="05 A PIC S9(3)V99.\n05 B PIC S9(3)V99.")
    rows = [{"A": a, "B": 0} for a in (100, 200, 300, 99999, -100)]
    assert runtime.run_cobol(p, rows) == [check.eval_cobol(p, r) for r in rows]


@needs_toolchains
def test_quotient_in_a_condition_is_compared_untruncated():
    p = program("IF A / 3 > 33.33 MOVE 1 TO B ELSE MOVE 2 TO B END-IF")
    rows = [{"A": a, "B": 0} for a in (9998, 9999, 10000, 10001, -10000)]
    assert runtime.run_cobol(p, rows) == [check.eval_cobol(p, r) for r in rows]


@needs_toolchains
def test_corpus_programs_agree_with_cobc():
    for name in random.Random(3).sample(sum(loop.split().values(), []), 4):
        p = loop.load(name)
        rows = check.sample(p, 200, random.Random(5))
        assert runtime.run_cobol(p, rows) == [check.eval_cobol(p, r) for r in rows], name
