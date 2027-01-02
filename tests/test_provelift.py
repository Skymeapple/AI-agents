"""provelift: the checker proves, refutes or declines, and never guesses."""
import random
import re
import textwrap
from fractions import Fraction

import pytest

z3 = pytest.importorskip("z3")

from provelift import (calibrate, check, cli, cobol, java, loop, runtime,  # noqa: E402
                       sem, slicer, whole)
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
    good = """if (r.codeA.equals("AB ") || r.codeA.equals("   ")) {
          r.yr = new BigDecimal("2024"); r.mo = BigDecimal.ONE;
        } else { r.codeA = r.codeA.substring(0, 1) + String.format("%01d", r.n.toBigInteger())
                   + r.codeA.substring(2); }
        for (int i = 0; i < r.rate.length; i++)
          r.rate[i] = r.rate[i].add(BigDecimal.ONE).remainder(CAP);
        r.n = new BigDecimal(4);"""
    assert check.check(p, klass(good, CAP)).status == "proved"
    for a, b in (("substring(2)", "substring(0, 1)"), ("i = 0", "i = 1"), ('"AB "', '"AB"'),
                 ("i < r.rate.length", "i <= r.rate.length"),
                 ('r.codeA.equals("   ")', "r.codeA.isBlank()")):  # so is a tab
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
    ("MOVE PB TO N", "05 X PIC X(4).\n05 G REDEFINES X.\n 10 PB PIC 9(4) COMP-3.\n05 N PIC 9(4)."),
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


def test_slice_makes_what_happens_outside_a_step():
    src = slicer.Source(BATCH)
    text = src.slice("1000-interest")
    assert "OUTSIDE-STEP 1: PERFORM 2000-WRITE THRU 2000-EXIT" in text and "WS-UNUSED" not in text
    p = cobol.parse(text)
    row = {"WS-BAL": 120000, "WS-RATE": 100, "WS-INT": 0, "WS-EOF": "N", "OUTSIDE-STEP": 9}
    (kind, at), (end, out) = check.trace_cobol(p, row, [{"WS-INT": 7}])
    assert (kind, at["WS-INT"], at["OUTSIDE-STEP"], at["WS-EOF"]) == ("step", 100, 1, "N")
    assert (end, out["WS-INT"], out["WS-EOF"]) == ("end", 7, "Y")
    [(end, out)] = check.trace_cobol(p, {**row, "WS-BAL": 0}, [])
    assert (end, out["WS-INT"], out["OUTSIDE-STEP"], out["WS-EOF"]) == ("end", 0, 0, "Y")


def outside_slice(body, extra=""):
    data = BATCH.split("PROCEDURE DIVISION.")[0]
    body = textwrap.fill(body, 70, initial_indent=" " * 11, subsequent_indent=" " * 11,
                         break_on_hyphens=False)
    return slicer.Source(f"{data}PROCEDURE DIVISION.\n       P-1.\n{body}\n{extra}").slice("P-1")


@pytest.mark.parametrize("body, answer, after", [
    # the phrase ends with its sentence, its END-READ or the IF around it
    ("READ F AT END MOVE 'Y' TO WS-EOF. MOVE 1 TO WS-INT.", 1, ("Y", 100)),
    ("READ F AT END MOVE 'Y' TO WS-EOF. MOVE 1 TO WS-INT.", 0, ("N", 100)),
    ("READ F AT END MOVE 'Y' TO WS-EOF NOT AT END MOVE 2 TO WS-INT END-READ "
     "ADD 1 TO WS-INT.", 0, ("N", 300)),
    ("READ F AT END MOVE 'Y' TO WS-EOF NOT AT END MOVE 2 TO WS-INT END-READ "
     "ADD 1 TO WS-INT.", 1, ("Y", 100)),
    ("IF WS-EOF = 'N' WRITE OUT-REC INVALID KEY IF WS-RATE = 0 MOVE 'Y' TO WS-EOF "
     "END-IF END-IF MOVE 1 TO WS-INT.", 1, ("Y", 100)),
    ("EXEC CICS READ FILE('IF') END-EXEC MOVE 1 TO WS-INT.", 1, ("N", 100)),
])
def test_conditional_phrases_stay_in_the_slice(body, answer, after):
    p = cobol.parse(outside_slice(body))
    row = {c.name: "N" if c.text else 0 for c in p.linkage}
    tape = [{"OUTSIDE-RESULT": answer} if "OUTSIDE-RESULT" in row else {}]
    end, out = check.trace_cobol(p, row, tape)[-1]
    assert end == "end" and after == (out.get("WS-EOF", "N"), out["WS-INT"])


def test_slice_declines_handlers_that_jump():
    with pytest.raises(sem.Unsupported, match="jumps"):
        outside_slice("EXEC CICS HANDLE CONDITION ERROR(P-2) END-EXEC.")


def test_unreadable_helpers_and_unknown_codes_become_steps_and_data():
    text = outside_slice("PERFORM P-2. IF WS-INT = DFHRESP(NORMAL) MOVE 1 TO WS-BAL.",
                         "       P-2.\n           INSPECT WS-EOF REPLACING ALL 'A' BY 'B'.")
    assert "OUTSIDE-STEP 1: PERFORM P-2" in text and "01 DFHRESP-NORMAL PIC S9(8)" in text
    cobol.parse(text)


TOTAL = """IDENTIFICATION DIVISION.
PROGRAM-ID. TOTAL IS INITIAL.
DATA DIVISION.
LINKAGE SECTION.
01 W.
   05 EOF-SW PIC X.
   05 AMT PIC S9(3).
   05 TOT PIC S9(4).
01 STEP-NO PIC 9.
PROCEDURE DIVISION USING W STEP-NO.
MAIN-P.
    MOVE 0 TO TOT
    PERFORM UNTIL EOF-SW = "Y"
      IF EOF-SW = "N"
        MOVE 1 TO STEP-NO CALL "OUTSIDE" USING W STEP-NO
        IF EOF-SW = "N" ADD AMT TO TOT END-IF
      END-IF
    END-PERFORM
    MOVE 2 TO STEP-NO
    CALL "OUTSIDE" USING W STEP-NO
    GOBACK.
"""

TOTAL_JAVA = """import java.math.BigDecimal;
class T {
  static boolean next(Rec r) {
    r.stepNo = BigDecimal.ONE;
    r.outside();
    return r.eofSw.equals("N");
  }
  static void run(Rec r) {
    r.tot = BigDecimal.ZERO;
    while (!r.eofSw.equals("Y")) {
      if (next(r)) { r.tot = r.tot.add(r.amt).remainder(new BigDecimal(10000)); }
    }
    r.stepNo = new BigDecimal(2);
    r.outside();
  }
}
"""


def test_a_proof_covers_any_number_of_outside_steps():
    v = check.check(cobol.parse(TOTAL), TOTAL_JAVA)
    assert v.status == "proved", v
    assert any("outside step answers both" in a for a in v.assumes)
    assert any("no defined COBOL result" in a for a in v.assumes)  # EOF-SW = "X" never ends
    # so what the Java does with "X" is open
    other = TOTAL_JAVA.replace('!r.eofSw.equals("Y")', 'r.eofSw.equals("N")')
    assert check.check(cobol.parse(TOTAL), other).status == "proved"


@pytest.mark.parametrize("old, new, detail", [
    (".remainder(new BigDecimal(10000))", "", "differ"),        # only after several steps
    ("r.stepNo = new BigDecimal(2);\n    r.outside();", "r.stepNo = new BigDecimal(2);", "order"),
    ("    r.stepNo = new BigDecimal(2);", "", "differ"),
    ("r.stepNo = new BigDecimal(2);", 'while (r.amt.intValue() == 77) { } r.stepNo = new BigDecimal(2);',
     "never ends"),
    ("r.stepNo = BigDecimal.ONE;\n    r.outside();", "r.stepNo = BigDecimal.ONE;\n    r.outside();\n"
     "    if (r.amt.intValue() == 5) { r.outside(); }", "differ"),
])
def test_wrong_handling_of_outside_steps_is_refuted(old, new, detail):
    assert old in TOTAL_JAVA
    p = cobol.parse(TOTAL)
    for tests in (300, 0):  # found by running, and by the solver alone
        v = check.check(p, TOTAL_JAVA.replace(old, new), tests=tests)
        assert v.status == "refuted", v
        if tests:
            assert "COBOL then" in loop.explain(p, v)
    assert detail in v.detail or v.events[0] != v.events[1] or v.expected != v.actual


def test_values_kept_across_an_outside_step_are_not_trusted():
    stale = TOTAL_JAVA.replace("if (next(r)) { r.tot = r.tot",
                               "BigDecimal t = r.tot; if (next(r)) { r.tot = t")
    p = cobol.parse(TOTAL)
    assert check.check(p, stale, tests=0).status == "refuted"
    # a local that depends on the data is forgotten, so its use is declined
    keep = TOTAL_JAVA.replace("    r.stepNo = new BigDecimal(2);\n    r.outside();",
                              "    BigDecimal a = r.amt; r.stepNo = new BigDecimal(2);\n"
                              "    r.outside(); r.tot = r.tot.add(a).subtract(a);")
    v = check.check(p, keep, tests=0)
    assert (v.status, v.detail) == ("unsupported", "local a used after an outside step")


def test_an_answer_that_changes_nothing_is_not_an_endless_loop():
    p = cobol.parse(TOTAL)
    row = {"EOF-SW": "N", "AMT": 0, "TOT": 0, "STEP-NO": 1}
    want = check.trace_cobol(p, row, [{}] * 5)
    assert [k for k, _ in want] == ["step"] * 6
    assert check.trace_java(p, java.Interp(TOTAL_JAVA), row, [{}] * 5) == want


def test_java_may_not_take_steps_the_cobol_does_not():
    p = program("MOVE 1 TO N", link="05 N PIC 9.")
    v = check.check(p, "import java.math.BigDecimal;\nclass T { static void run(Rec r) { "
                       "r.n = BigDecimal.ONE; r.outside(); } }")
    assert v.status == "unsupported"


def test_survey_says_what_can_be_checked(tmp_path, capsys):
    got = slicer.survey(BATCH)
    assert got["1000-INTEREST"] is None and set(got) == {"0000-MAIN", "1000-INTEREST", "2000-WRITE"}
    assert "nothing but outside" in got["2000-WRITE"]
    f = tmp_path / "b.cbl"
    f.write_text(BATCH)
    assert cli.main(["scope", str(f)]) == 0 and "1000-INTEREST" in capsys.readouterr().out
    assert cli.main(["slice", str(f), "1000-INTEREST"]) == 0
    cobol.parse(capsys.readouterr().out)


@needs_toolchains
@pytest.mark.parametrize("kind", ["cobol", "records", "java", "java_text", "steps",
                                  "java_steps", "strings", "java_strings"])
def test_interpreters_agree_with_the_real_toolchains(kind):
    """Fixed seeds; `python -m provelift.cli calibrate` runs many more."""
    one = getattr(calibrate, "one_" + kind)
    got = [one(seed, 100) for seed in range(5040, 5058)]
    assert not [d for s, d in got if s == "disagree"]
    assert sum(s == "agree" for s, _ in got) >= (5 if kind == "records" else 8)


@needs_toolchains
def test_calibrate_command(capsys):
    assert cli.main(["calibrate", "4"]) == 0
    assert "java steps: " in capsys.readouterr().out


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


@needs_toolchains
@pytest.mark.parametrize("pic", ["9(2)", "S9(2)", "9(4)", "S9(4)", "9(9)", "S9(9)", "S9(18)"])
def test_bytes_of_binary_items_agree_with_cobc(pic):
    n = int(re.search(r"\d+\)", pic)[0][:-1])
    size = 1 if n <= 2 else 2 if n <= 4 else 4 if n <= 9 else 8
    p = program("MOVE B TO C MOVE X TO Y MOVE T TO X2 MOVE B2 TO D",
                link=f"05 B PIC {pic} COMP.\n05 X REDEFINES B PIC X({size}).\n05 C PIC S9({n}).\n"
                     f"05 Y PIC X({size}).\n05 T PIC X({size}).\n05 B2 PIC {pic} COMP.\n"
                     f"05 X2 REDEFINES B2 PIC X({size}).\n05 D PIC S9({n}).")
    rng, rows, mine = random.Random(4), [], []
    for row in check.sample(p, 200, rng):
        # the bytes of a number that fits, else the COBOL has no defined result
        v = rng.randint(-(10 ** n) + 1 if "S" in pic else 0, 10 ** n - 1) // rng.choice((1, 10 ** (n // 2)))
        row["T"] = v.to_bytes(size, "big", signed="S" in pic).decode("latin-1")
        mine.append(check.eval_cobol(p, row))
        assert mine[-1]["D"] == v
        rows.append(row)
    assert mine == runtime.run_cobol(p, rows)


def test_binary_bytes_beyond_the_picture_are_undefined():
    p = program("MOVE T TO X", link="05 T PIC X(2).\n05 B PIC 9(4) COMP.\n05 X REDEFINES B PIC X(2).")
    assert check.eval_cobol(p, {"T": "\x27\x0f", "B": 0})["B"] == 9999
    with pytest.raises(sem.Undefined):
        check.eval_cobol(p, {"T": "\x27\x10", "B": 0})


def test_every_byte_counts_as_input():
    """A file status such as 9 and hex 04 is the usual case, not a rare one."""
    p = program("MOVE 0 TO N MOVE S TO R", link="05 S PIC X.\n05 N PIC 9(4) COMP.\n"
                "05 G REDEFINES N.\n 10 L PIC X.\n 10 R PIC X.")
    assert check.check(p, klass("r.n = new BigDecimal(r.s.charAt(0));")).status == "proved"
    v = check.check(p, klass("r.n = new BigDecimal(r.s.charAt(0) == 4 ? 5 : r.s.charAt(0));"))
    assert v.status == "refuted" and v.case["S"] == "\x04"
    p = program('IF S = SPACES MOVE "Y" TO S END-IF', link="05 S PIC X(2).")
    v = check.check(p, klass('if (r.s.isBlank()) r.s = "Y ";'))
    assert v.status == "refuted"  # a tab is blank in Java only


def test_samples_hold_numbers_where_text_is_read_as_such():
    p = program("MOVE P TO N MOVE Q TO M", link="05 X PIC X(300).\n05 G REDEFINES X.\n"
                " 10 P PIC 9(9).\n 10 Q PIC 9(11) COMP.\n05 N PIC 9(9).\n05 M PIC 9(11).")
    java = 'if (r.x.substring(0, 9).matches("[0-9]+")) r.n = new BigDecimal(r.x.substring(0, 9));'
    assert check.check(p, klass(java)).status == "refuted"  # M is not set


def test_constants_made_by_a_helper():
    p = program("MOVE 7 TO N", link="05 N PIC 9.")
    extra = """static int f(int x) { if (x > 3) return x; return x / (x - 2); }
      static final BigDecimal C = new BigDecimal(f(%d));"""
    assert check.check(p, klass("r.n = C;", extra % 7)).status == "proved"
    v = check.check(p, klass("r.n = new BigDecimal(7);", extra % 2))
    assert v.status == "unsupported" and "may throw" in v.detail


TEXT = """
static String trim(String s) {
  int b = s.length();
  while (b > 0 && s.charAt(b - 1) == ' ') { b--; }
  int a = 0;
  while (a < b && s.charAt(a) == ' ') { a++; }
  return s.substring(a, b);
}
static String into(String old, String t) {
  return t.length() >= old.length() ? t.substring(0, old.length()) : t + old.substring(t.length());
}
static String upper(String s) {
  String out = "";
  for (int i = 0; i < s.length(); i++) {
    char c = s.charAt(i);
    out += c >= 'a' && c <= 'z' ? (char) (c - 32) : c;
  }
  return out;
}
static String upto(String s, String d) {
  int k = s.indexOf(d);
  return k < 0 ? s : s.substring(0, k);
}
"""
SUPPLIED = "STRING FUNCTION TRIM(A) ' must be supplied.' DELIMITED BY SIZE INTO M"


@pytest.mark.parametrize("old, new, verdict", [
    (SUPPLIED, 'r.m = into(r.m, trim(r.a) + " must be supplied.");', "proved"),
    # drops a tab, too
    (SUPPLIED, 'r.m = into(r.m, r.a.strip() + " must be supplied.");', "refuted"),
    # clears the rest of the target
    (SUPPLIED, 'r.m = String.format("%-30s", trim(r.a) + " must be supplied.").substring(0, 30);', "refuted"),
    ("STRING 'User ' DELIMITED BY SIZE A DELIMITED BY SPACE ' added' DELIMITED BY SIZE INTO M",
     'r.m = into(r.m, "User " + upto(r.a, " ") + " added");', "proved"),
    ("STRING A DELIMITED BY '  ' '.' DELIMITED BY SIZE INTO M",
     'r.m = into(r.m, upto(r.a, " ") + ".");', "refuted"),
    ("IF FUNCTION LENGTH(FUNCTION TRIM(A)) = 0 MOVE 1 TO N END-IF",
     "if (trim(r.a).isEmpty()) { r.n = BigDecimal.ONE; }", "proved"),
    ("IF FUNCTION LENGTH(FUNCTION TRIM(A)) = 0 MOVE 1 TO N END-IF",
     "if (r.a.isBlank()) { r.n = BigDecimal.ONE; }", "refuted"),
    ("MOVE FUNCTION UPPER-CASE(A) TO M",
     'r.m = (upper(r.a) + " ".repeat(30)).substring(0, 30);', "proved"),
    ("MOVE FUNCTION UPPER-CASE(A) TO M",
     'r.m = (r.a.toUpperCase() + " ".repeat(30)).substring(0, 30);', "unsupported"),
    ("IF N > 0 AND N < 11 MOVE A(1:N) TO M END-IF",
     "if (r.n.signum() > 0 && r.n.compareTo(BigDecimal.TEN) <= 0) "
     '{ r.m = String.format("%-30s", r.a.substring(0, r.n.intValue())); }', "proved"),
    ("MOVE 29 TO N STRING A DELIMITED BY SIZE INTO M WITH POINTER N ON OVERFLOW MOVE 7 TO N",
     "r.m = r.m.substring(0, 28) + r.a.substring(0, 2); r.n = new BigDecimal(7);", "proved"),
    ("IF A(1:1) = '\"' OR A(2:1) = \"'\" MOVE 1 TO N END-IF",
     r"if (r.a.charAt(0) == '\u0022' || r.a.charAt(1) == '\'') { r.n = BigDecimal.ONE; }", "proved"),
    ("IF A(1:1) = LOW-VALUE MOVE 1 TO N END-IF",
     r"if (r.a.charAt(0) == '\u0001') { r.n = BigDecimal.ONE; }", "refuted"),
])
def test_text_whose_length_depends_on_the_data(old, new, verdict):
    p = program(old, link="05 A PIC X(10).\n05 M PIC X(30).\n05 N PIC 9(2).")
    v = check.check(p, klass(new, TEXT))
    assert v.status == verdict, v


@pytest.mark.parametrize("body", [
    "STRING A B DELIMITED BY SIZE INTO A",             # source and target overlap
    "MOVE FUNCTION CURRENT-DATE TO A",                 # the clock, outside a slice
    "MOVE FUNCTION TRIM(A) TO N",                      # text as a number
    "IF FUNCTION TRIM(A) = LOW-VALUES MOVE 1 TO N END-IF",
    "STRING A DELIMITED BY SIZE INTO B WITH POINTER N",
    "MOVE FUNCTION NUMVAL(A) TO N",
    "MOVE FUNCTION LENGTH(A(1:2)) TO N",               # GnuCOBOL 3.1.2 says 2, 3.2 says 4
])
def test_unmodelled_text_is_declined(body):
    with pytest.raises((Unsupported, check.OutOfScope)):
        check.segments(program(body, link="05 A PIC X(4).\n05 B PIC X(4).\n05 N PIC 9(2)."))


def test_the_clock_is_an_outside_step():
    src = slicer.Source("""IDENTIFICATION DIVISION.
PROGRAM-ID. CLOCK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NOW PIC X(21).
01 YR PIC X(4).
PROCEDURE DIVISION.
STAMP.
    MOVE FUNCTION CURRENT-DATE TO NOW
    MOVE NOW(1:4) TO YR.
""")
    text = src.slice("STAMP")
    assert "OUTSIDE-STEP 1: MOVE FUNCTION CURRENT-DATE TO NOW" in text
    good = "r.outside_step = BigDecimal.ONE; r.outside(); r.yr = r.now.substring(0, 4);"
    p = cobol.parse(text)
    step = next(c.java for c in p.linkage if c.name == "OUTSIDE-STEP")
    assert check.check(p, klass(good.replace("outside_step", step))).status == "proved"
    bad = good.replace("(0, 4)", "(1, 5)").replace("outside_step", step)
    assert check.check(p, klass(bad)).status == "refuted"


def test_a_merge_is_still_proved_after_learning_from_counterexamples():
    x, y = z3.Int("x"), z3.Int("y")
    rows = {"x": [0] * 4, "y": [0] * 4}  # tells nothing apart
    sw = check.Sweeper([x >= 0, x <= 40], rows, float("inf"))
    parts = [z3.If(x == k, y + k, y - 1) for k in range(40)]
    assert not any(z3.is_false(sw.run(z3.simplify(a != b))) for a, b in zip(parts, parts[1:]))
    assert sw.n > 4
    twice = z3.simplify(z3.If(x > 7, y * 2, y) - z3.If(x >= 8, y + y, y))
    assert z3.is_int_value(z3.simplify(sw.run(twice)))


def test_runs_of_blanks_at_different_places_are_told_apart():
    a = [z3.Int(f"A#{i}") for i in range(20)]
    b = [z3.Int(f"n{i}") for i in range(200)]
    never = z3.Sum([z3.If(x * 7 > i, i, 1) for i, x in enumerate(b)]) < 0  # a large term
    facts = [z3.And(x >= 0, x <= 255) for x in a + b] + [a[0] != a[-1]]
    runs = [z3.And(*(x == 32 for x in part)) for part in (a[:-1], a[1:])]
    for one, two in (runs, runs[::-1]):
        bad = z3.Or(z3.And(one, z3.Not(never)), z3.And(two, never))
        assert check._by_extent(bad, facts, float("inf"))[0] == z3.sat


def test_a_loop_condition_on_an_impossible_path_ends_the_loop():
    x = z3.Int("x")
    for witness in ([], [check.Sweeper([], {"x": [0, 1, 2, 3]}, float("inf"))]):
        cobol.WITNESS[:] = witness
        try:
            assert cobol.settle(x > 7, [x > 5, x < 5]) is True
            assert cobol.settle(x > 7, [x < 5]) is False
            assert cobol.settle(x > 1, [x < 5]) is not True
        finally:
            cobol.WITNESS.clear()


def test_a_long_list_of_values_is_written_on_several_lines():
    codes = [f"'{i}, '" for i in range(200, 400)]
    src = slicer.Source("""IDENTIFICATION DIVISION.
PROGRAM-ID. P.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C PIC X(5).
   88 KNOWN VALUES """ + ",\n".join(codes) + """.
01 N PIC 9.
PROCEDURE DIVISION.
CHECK-CODE.
    IF KNOWN MOVE 1 TO N ELSE MOVE 0 TO N.
""")
    text = src.slice("CHECK-CODE")
    assert max(map(len, text.split("\n"))) < 512
    assert all(c in text for c in codes)
    for code, known in (("200, ", 1), ("399, ", 1), ("200  ", 0)):
        assert check.eval_cobol(cobol.parse(text), {"C": code, "N": 5})["N"] == known


def test_part_of_a_redefining_group_keeps_its_place_in_a_slice():
    src = slicer.Source("""IDENTIFICATION DIVISION.
PROGRAM-ID. P.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 9(4) BINARY.
01 V REDEFINES B.
   05 HIGH-PART PIC X.
   05 LOW-PART PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 0 TO B MOVE "A" TO LOW-PART.
""")
    assert check.eval_cobol(cobol.parse(src.slice("MAIN-P")), {"B": 7})["B"] == 65


WHOLE = """IDENTIFICATION DIVISION.
PROGRAM-ID. LISTING.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IN-FILE ASSIGN TO INDATA
        ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
        RECORD KEY IS IN-KEY FILE STATUS IS STAT.
DATA DIVISION.
FILE SECTION.
FD IN-FILE.
01 IN-REC.
   05 IN-KEY PIC X(3).
   05 FILLER PIC X(5).
WORKING-STORAGE SECTION.
01 ROW.
   05 K PIC X(3).
   05 V PIC 9(3).
   05 FILLER PIC X(2).
01 STAT PIC X(2).
01 SHOWN PIC 9(4) VALUE 7.
01 RC PIC S9(9) BINARY.
01 TM PIC S9(9) BINARY.
PROCEDURE DIVISION.
MAIN-P.
    OPEN INPUT IN-FILE.
    PERFORM CHECK-P.
    PERFORM NEXT-P UNTIL STAT = "10".
    CLOSE IN-FILE.
    DISPLAY "COUNT " SHOWN.
    GOBACK.
NEXT-P.
    READ IN-FILE INTO ROW AT END CONTINUE
      NOT AT END ADD 1 TO SHOWN DISPLAY K " " V "." ROW
    END-READ.
CHECK-P.
    IF STAT NOT = "00"
      DISPLAY "STATUS " STAT
      MOVE 12 TO RC MOVE 0 TO TM
      CALL "CEE3ABD" USING RC, TM
    END-IF.
"""
WHOLE_JAVA = {"MAIN-P": """
    r.outsideStep = BigDecimal.ZERO;
    r.outsideStep = new BigDecimal(3); r.outside();
    r.outsideStep = new BigDecimal(1); r.outside();
    while (!r.stat.equals("10")) { r.outsideStep = new BigDecimal(2); r.outside(); }
    r.outsideStep = new BigDecimal(4); r.outside();
    r.outsideStep = new BigDecimal(5); r.outside();""", "NEXT-P": """
    r.outsideStep = BigDecimal.ONE; r.outside();
    if (r.outsideResult.compareTo(BigDecimal.ONE) != 0) {
      r.shown = r.shown.add(BigDecimal.ONE).remainder(new BigDecimal(10000));
      r.outsideStep = new BigDecimal(2); r.outside();
    }""", "CHECK-P": """
    r.outsideStep = BigDecimal.ZERO;
    if (!r.stat.equals("00")) {
      r.outsideStep = BigDecimal.ONE; r.outside();
      r.rc = new BigDecimal(12); r.tm = BigDecimal.ZERO;
      r.outsideStep = new BigDecimal(2); r.outside();
    }"""}


def _whole_java():
    java = {k: klass(v) for k, v in WHOLE_JAVA.items()}
    java["NEXT-P"] = java["NEXT-P"].replace("r.outsideStep = BigDecimal.ONE;",
                                            "r.outsideStep = BigDecimal.ZERO; r.outsideStep = BigDecimal.ONE;")
    return java


def test_every_paragraph_of_a_whole_program_is_proved():
    cut = whole.slices(slicer.Source(WHOLE, display=True))
    assert [s.name for s in cut] == ["MAIN-P", "CHECK-P", "NEXT-P"]
    for s in cut:
        v = check.check(s.prog, _whole_java()[s.name])
        assert v.status == "proved", (s.name, s.steps, v)


@needs_toolchains
def test_whole_program_runs_like_the_original(tmp_path):
    path = tmp_path / "p.cbl"
    path.write_text("\n".join("       " + x for x in WHOLE.splitlines()))
    good = _whole_java()
    bad = {**good, "CHECK-P": good["CHECK-P"].replace("new BigDecimal(12)", "new BigDecimal(13)")}
    cases = [["AAA001xx", "BBB002\x00\xff"], [], None]
    for java, same in ((good, [True, True, True]), (bad, [True, True, False])):
        d = tmp_path / str(len(list(tmp_path.iterdir())))
        d.mkdir()
        b = whole.Bench(d, path, [], whole.assemble(path.read_text(), [], java))
        got = [b.run({"INDATA": c}) for c in cases]
        assert [x == y for x, y in got] == same, got
    assert got[0][0] == (0, b"AAA 001.AAA001xx\nBBB 002.BBB002\x00\xff\nCOUNT 0009\n")
    assert got[2][0] == (12, b"STATUS 35\n")


@pytest.mark.parametrize("old, new, why", [
    ("    GOBACK.\nNEXT-P", "    IF SHOWN = 1 GOBACK END-IF.\nNEXT-P", "does not end with GOBACK"),
    ('DISPLAY "STATUS " STAT', "GOBACK", "the end of the run below CHECK-P"),
])
def test_whole_programs_that_do_not_fit_the_argument_are_declined(old, new, why):
    assert WHOLE.count(old) == 1
    with pytest.raises(Unsupported, match=why):
        whole.slices(slicer.Source(WHOLE.replace(old, new), display=True))
