"""provelift: the checker proves, refutes or declines, and never guesses."""
import random
from fractions import Fraction

import pytest

z3 = pytest.importorskip("z3")

from provelift import (calibrate, check, cli, cobol, java, loop, runtime,  # noqa: E402
                       sem, slicer)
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
    "GO TO MAIN-P", "COMPUTE B = FUNCTION ABS(A)", "CALL 'X'",
    "MOVE CORRESPONDING A TO B", "COMPUTE B = (A / 3 + 1) / 7",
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


RECORD = """05 CUST.
  10 CODE-A PIC X(3).
  10 AMT PIC S9(3).
05 DAY-G.
  10 YR PIC 9(4).
  10 MO PIC 9(2).
05 YM REDEFINES DAY-G PIC X(6).
05 RATES.
  10 RATE PIC 9(3) COMP OCCURS 3.
05 N PIC 9."""


def test_proves_text_tables_and_redefines():
    p = program("""IF CODE-A = "AB" OR SPACES MOVE "202401" TO YM
        ELSE MOVE N TO CODE-A (2:1) END-IF
        PERFORM VARYING N FROM 1 BY 1 UNTIL N > 3 ADD 1 TO RATE (N) END-PERFORM""", link=RECORD)
    good = """if (r.codeA.equals("AB ") || r.codeA.isBlank()) {
          r.yr = new BigDecimal("2024"); r.mo = BigDecimal.ONE;
        } else { r.codeA = r.codeA.substring(0, 1) + String.format("%01d", r.n.toBigInteger())
                   + r.codeA.substring(2); }
        for (int i = 0; i < r.rate.length; i++)
          r.rate[i] = r.rate[i].add(BigDecimal.ONE).remainder(CAP);
        r.n = new BigDecimal(4);"""
    assert check.check(p, klass(good, CAP)).status == "proved"
    for a, b in (("substring(2)", "substring(0, 1)"), ("i = 0", "i = 1"), ('"AB "', '"AB"'),
                 ("i < r.rate.length", "i <= r.rate.length")):
        assert check.check(p, klass(good.replace(a, b), CAP)).status == "refuted", b


def test_inputs_without_a_defined_result_are_left_out_and_reported():
    p = program("MOVE RATE (N) TO MO", link=RECORD)
    with pytest.raises(sem.Undefined):
        check.eval_cobol(p, {**check.sample(p, 1, random.Random(0))[0], "N": 0})
    at = "r.n.intValue() - 1"
    ok = check.check(p, klass(f"r.mo = r.rate[{at}].remainder(new BigDecimal(100));"))
    assert ok.status == "proved" and "no defined COBOL result" in str(ok.assumes)
    assert check.check(p, klass(f"r.mo = r.rate[{at}];")).status == "refuted"


def test_a_program_without_any_defined_result_is_not_proved():
    with pytest.raises((check.OutOfScope, Unsupported)):
        check.check(program("MOVE 7 TO N MOVE RATE (N) TO MO", link=RECORD), klass(""))


@pytest.mark.parametrize("body, link", [
    # read as digits, this once disagreed with cobc on real code
    ("MOVE PB TO N", "05 X PIC X(4).\n05 G REDEFINES X.\n 10 PB PIC 9(4) COMP.\n05 N PIC 9(4)."),
    ('IF N < "0123" MOVE 1 TO N END-IF', "05 N PIC 9(2)."),
    ("MOVE G (1:3) TO G (2:3)", "05 G PIC X(6)."),
])
def test_unmodelled_views_of_storage_are_declined(body, link):
    p = program(body, link=link)
    with pytest.raises(Unsupported):
        check.eval_cobol(p, check.sample(p, 1, random.Random(0))[0])


def test_bytes_of_a_possible_negative_zero_are_not_guessed():
    p = program("MOVE A TO S MOVE G TO T", link="05 A PIC S9V9.\n05 G.\n 10 S PIC S9.\n05 T PIC X.")
    assert check.eval_cobol(p, {"A": -10, "S": 0, "T": " "})["T"] == "q"
    with pytest.raises(sem.Undefined):
        check.eval_cobol(p, {"A": -4, "S": 0, "T": " "})


@pytest.mark.parametrize("body, link, row", [
    # a division that leaves its receiver alone does not read it
    ("DIVIDE 7 BY N GIVING T", "05 N PIC 9.\n05 G PIC X.\n05 T REDEFINES G PIC 9.",
     {"N": 2, "G": "A"}),
    # a possible -0 matters only where its bytes are read
    ("MOVE A TO S IF N = 1 MOVE G TO H MOVE T TO G2 END-IF",
     "05 A PIC S9V9.\n05 N PIC 9.\n05 G.\n 10 S PIC S9.\n05 H PIC X.\n05 T PIC X.\n05 G2 PIC X.",
     {"A": -4, "N": 2, "S": 1, "H": "a", "T": "b", "G2": "c"}),
])
def test_proofs_do_not_silently_leave_out_defined_inputs(body, link, row):
    p = program(body, link=link)
    check.eval_cobol(p, row)  # defined
    syms, domain, inputs = check.symbols(p)
    _, undef = check.cobol_term(p, inputs, domain)
    at = [(x, z3.IntVal(ord(row[n]) if isinstance(row[n], str) else row[n]))
          for n, v in syms.items() for x in (v if isinstance(v, list) else [v])]
    assert undef is False or z3.is_false(z3.simplify(z3.substitute(undef, *at)))


def test_possible_negative_zero_merged_with_bytes_is_declined():
    p = program("MOVE A TO S IF N = 1 MOVE T TO G END-IF",
                link="05 A PIC S9V9.\n05 N PIC 9.\n05 G.\n 10 S PIC S9.\n05 T PIC X.")
    _, domain, inputs = check.symbols(p)
    with pytest.raises(check.OutOfScope):
        check.cobol_term(p, inputs, domain)


@pytest.mark.parametrize("make", [calibrate.one_symbolic, calibrate.one_symbolic_java])
def test_symbolic_run_equals_the_concrete_one(make):
    """Proofs rest on the symbolic run, calibration on the concrete one."""
    got = [make(seed, 60) for seed in range(20)]
    assert not [d for s, d in got if s == "disagree"]
    assert sum(s == "agree" for s, _ in got) >= 8


BATCH = """      * a comment
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BATCH1.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC                 PIC X(80).
       WORKING-STORAGE SECTION.
       01  WS-TOTALS.
           05 WS-BAL               PIC S9(9)V99.
           05 WS-RATE              PIC S9(4)V99.
           05 WS-INT               PIC S9(9)V99.
           05 WS-UNUSED            PIC Z(5)9.99.
       01  WS-EOF                  PIC X.
           88 AT-END               VALUE 'Y'.
       PROCEDURE DIVISION.
       0000-MAIN.
           PERFORM 1000-INTEREST
           STOP RUN.
       1000-INTEREST.
           COMPUTE WS-INT = (WS-BAL * WS-RATE) / 1200
           IF WS-INT NOT = 0
              PERFORM 2000-WRITE THRU 2000-EXIT
           END-IF
           SET AT-END TO TRUE.
       2000-WRITE.
           WRITE OUT-REC.
       2000-EXIT.
           EXIT.
"""


def test_slice_runs_up_to_the_first_outside_step():
    src = slicer.Source(BATCH)
    text = src.slice("1000-interest")
    assert "STOPPED-AT 1: 2000-WRITE" in text and "WS-UNUSED" not in text
    p = cobol.parse(text)
    row = {"WS-BAL": 120000, "WS-RATE": 100, "WS-INT": 0, "WS-EOF": "N", "STOPPED-AT": 9}
    out = check.eval_cobol(p, row)
    assert (out["WS-INT"], out["STOPPED-AT"], out["WS-EOF"]) == (100, 1, "N")
    out = check.eval_cobol(p, {**row, "WS-BAL": 0})
    assert (out["WS-INT"], out["STOPPED-AT"], out["WS-EOF"]) == (0, 0, "Y")
    if runtime.available:
        rows = check.sample(p, 50, random.Random(0))
        assert runtime.run_cobol(p, rows) == [check.eval_cobol(p, r) for r in rows]


def test_survey_says_what_can_be_checked(tmp_path, capsys):
    got = slicer.survey(BATCH)
    assert got["1000-INTEREST"] is None and set(got) == {"0000-MAIN", "1000-INTEREST", "2000-WRITE"}
    assert "data" in got["2000-WRITE"]
    f = tmp_path / "b.cbl"
    f.write_text(BATCH)
    assert cli.main(["scope", str(f)]) == 0 and "1000-INTEREST" in capsys.readouterr().out
    assert cli.main(["slice", str(f), "1000-INTEREST"]) == 0
    cobol.parse(capsys.readouterr().out)


@needs_toolchains
@pytest.mark.parametrize("kind", ["cobol", "records", "java", "java_text"])
def test_interpreters_agree_with_the_real_toolchains(kind):
    """Fixed seeds; `python -m provelift.cli calibrate` runs many more."""
    one = getattr(calibrate, "one_" + kind)
    got = [one(seed, 100) for seed in range(5040, 5058)]
    assert not [d for s, d in got if s == "disagree"]
    assert sum(s == "agree" for s, _ in got) >= (5 if kind == "records" else 8)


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
