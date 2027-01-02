"""theoryforge: the six-level ladder.

The tests that need Lean 4 skip when no Lean is found (CI has none); the
strict-acceptance rule itself is tested on recorded Lean output, so it is
covered everywhere.
"""

import pytest

from theoryforge import benchmark, formal, pipeline, refute, replicate
from theoryforge.domain import ClaimError, evaluate, parse_claim
from theoryforge.ladder import ClaimRecord, Evidence, Ledger
from theoryforge.propose import EnumerativeProposer, Memory, parse_reply

HAVE_LEAN = formal.find_lean() is not None
needs_lean = pytest.mark.skipif(not HAVE_LEAN, reason="no Lean 4 (set THEORYFORGE_LEAN)")


# --- the claim language -----------------------------------------------------

@pytest.mark.parametrize("text", [
    "a - b <= a",                 # Python and Lean disagree on '-': must use tsub
    "a / b <= a",                 # same for '/': must use div
    "c <= a",                     # unknown variable
    "__import__('os') == a",      # not a whitelisted call
    "a ** b <= a",                # non-literal exponent
    "a <= b <= a",                # chained comparison
    "a == a",                     # same expression both sides
    "a >= 1 -> b >= 1 -> a <= b", # two hypotheses
])
def test_language_rejects(text):
    with pytest.raises(ClaimError):
        parse_claim(text)


def test_semantics_follow_lean_nat_conventions():
    t = lambda s: parse_claim(f"{s} == 0").conclusion.lhs
    assert evaluate(t("mod(7,0)"), 0, 0) == 7      # Lean: x % 0 = x
    assert evaluate(t("div(7,0)"), 0, 0) == 0      # Lean: x / 0 = 0
    assert evaluate(t("tsub(3,5)"), 0, 0) == 0     # Lean: truncated subtraction
    assert evaluate(t("gcd(0,0)"), 0, 0) == 0
    assert evaluate(t("lcm(4,0)"), 0, 0) == 0


# --- level 2: the verifier is validated on known truths and falsehoods -------

@pytest.mark.parametrize("text", [
    "gcd(a,b) * lcm(a,b) == a * b",
    "b >= 1 -> mod(a,b) < b",
    "div(a,b) * b + mod(a,b) == a",
    "a * b >= 1 -> gcd(a,b) <= min(a,b)",
])
def test_known_truths_survive(text):
    v = refute.check(text)
    assert v.passed, v.reason


@pytest.mark.parametrize("text", [
    "a <= a * b",                  # fails at b = 0
    "gcd(a,b) <= min(a,b)",        # fails at a = 0
    "lcm(a,b) >= max(a,b)",        # fails at b = 0
    "a * b <= 1000000 + a",        # true on the box, false for large a, b
])
def test_known_falsehoods_refuted_with_a_real_witness(text):
    v = refute.check(text)
    assert v.outcome == "refuted"
    w = v.witness
    assert not parse_claim(text).holds(w["a"], w["b"])


def test_interest_filters():
    assert refute.check("a + 1 <= a + 2").outcome == "loose"
    assert refute.check("min(a,b) <= min(b,a)").outcome == "equality"
    assert refute.check("a * b >= 1 -> a * b == 0").outcome == "refuted"
    assert refute.check("a >= 1000000 -> a <= 2 * a").outcome == "vacuous"
    assert refute.check("1 <= 2").outcome == "invalid"


def test_novelty_by_profile_without_merging_distinct_identities():
    seen = set()
    v1 = refute.check("min(a,b) + max(a,b) == a + b", seen_profiles=seen)
    seen.add(v1.profile)
    # the same identity restated is a duplicate ...
    assert refute.check("max(a,b) + min(a,b) == b + a", seen_profiles=seen).outcome == "duplicate"
    # ... but a different identity is not, though both have zero slack everywhere
    assert refute.check("gcd(a,b) * lcm(a,b) == a * b", seen_profiles=seen).passed


# --- level 3: the strict acceptance rule, on recorded Lean output ------------

def test_strict_accept_rule():
    ok = "'claim' depends on axioms: [propext, Quot.sound]"
    assert formal.strict_accept(ok, "claim", 3, 4) == (True, "ok")
    assert formal.strict_accept("'claim' does not depend on any axioms", "claim", 3, 4)[0]
    sorry = "'claim' depends on axioms: [sorryAx]"
    assert not formal.strict_accept(sorry, "claim", 3, 4)[0]
    native = "'claim' depends on axioms: [Lean.ofReduceBool, propext]"
    assert not formal.strict_accept(native, "claim", 3, 4)[0]
    # a kernel-rejected proof can report no sorryAx; the error line decides
    err = "/tmp/x/Claim.lean:4:10: error: omega could not prove the goal\n" + ok
    assert not formal.strict_accept(err, "claim", 3, 4)[0]
    assert formal.strict_accept(err, "claim", 5, 6)[0]                # error belongs to another theorem
    assert not formal.strict_accept("", "claim", 3, 4)[0]          # no axiom report at all


def test_no_lean_means_no_pass(monkeypatch):
    monkeypatch.setattr(formal, "find_lean", lambda: None)
    r = formal.prove(parse_claim("b >= 1 -> mod(a,b) < b"))
    assert r.outcome == "unavailable" and not r.passed


@needs_lean
def test_lean_classifies_routine_consequence_and_false():
    assert formal.prove(parse_claim("min(a,b) + max(a,b) == a + b")).outcome == "routine"
    assert formal.prove(parse_claim("gcd(a,b) * lcm(a,b) == a * b")).outcome == "routine"
    bg = [parse_claim("a * b >= 1 -> 1 <= a")]
    r = formal.prove(parse_claim("a * b >= 1 -> 1 <= b"), background=bg)
    assert r.outcome == "consequence"                  # the swapped instance of a known fact
    r = formal.prove(parse_claim("a <= a * b"))
    assert not r.passed and r.outcome == "unproved"    # false: not even the bounded form


# --- levels 4 and 5 ----------------------------------------------------------

def test_benchmark_flags_integrity_failure_for_a_proved_claim():
    false = parse_claim("a * b <= 1000000")
    ok, outcome, _ = benchmark.run(false, benchmark.BenchPolicy(points=500))
    assert not ok and outcome == "refuted"
    ok, outcome, _ = benchmark.run(false, benchmark.BenchPolicy(points=500), proved=True)
    assert outcome == "integrity_failure"


def test_registry_catches_restatements():
    assert replicate.known_match(parse_claim("a * b == lcm(a,b) * gcd(a,b)"), 20)
    assert replicate.known_match(parse_claim("b * a >= 1 -> lcm(a,b) >= max(b,a)"), 20)
    assert replicate.known_match(parse_claim("a <= a + gcd(a,b) * b"), 20) is None


@needs_lean
def test_lean_replication_agrees_with_python():
    ok, outcome, _ = replicate.lean_replicate(parse_claim("div(a,b) * b + mod(a,b) == a"))
    assert ok and outcome == "replicated"


# --- level 6 and the ladder --------------------------------------------------

def test_level_is_contiguous_and_six_needs_a_person():
    rec = ClaimRecord("T1", "x", "test")
    for lvl in (1, 2):
        rec.add(Evidence(lvl, True, "ok"))
    rec.add(Evidence(3, False, "bounded"))
    rec.add(Evidence(4, True, "passed"))              # a benchmark pass does not skip level 3
    assert rec.level == 2 and rec.status == "bounded"
    with pytest.raises(ValueError):
        rec.confirm("Reviewer", "ref")                # below level 5
    rec.add(Evidence(3, True, "proved"))
    rec.add(Evidence(5, True, "replicated_not_in_registry"))
    assert rec.level == 5 and rec.status == "awaiting human review"
    with pytest.raises(ValueError):
        rec.confirm("", "ref")                        # no anonymous confirmation
    rec.confirm("Reviewer", "arXiv:0000.00000")
    assert rec.level == 6


def test_pipeline_never_grants_level_six(tmp_path, monkeypatch):
    # Even with every automatic level forced to pass, the pipeline stops at 5.
    monkeypatch.setattr(formal, "prove", lambda c, p=None, bg=(): formal.FormalResult(
        "proved", True, "forced", "-- forced"))
    monkeypatch.setattr(replicate, "run", lambda c, box=40: (True, "replicated_not_in_registry", {}))
    led = pipeline.run(_Fixed(["lcm(a,b) <= a * b + gcd(a,b)"]), tmp_path / "l.json", log=lambda *_: None)
    (rec,) = led.records.values()
    assert rec.level == 5 and rec.get(6) is None


def test_ledger_round_trip_and_memory(tmp_path):
    led = pipeline.run(_Fixed(["a <= a * b", "b >= 1 -> mod(a,b) <= a"]), tmp_path / "l.json",
                       pipeline.RunOptions(max_formal=0), log=lambda *_: None)
    again = Ledger(tmp_path / "l.json")
    assert [r.text for r in again.records.values()] == [r.text for r in led.records.values()]
    mem, _ = pipeline.memory_from(again)
    assert mem.refuted and mem.refuted[0][0] == "a <= a * b"
    assert "a <= a * b" in mem.seen


# --- level 1 -----------------------------------------------------------------

def test_enumerative_proposer_skips_what_memory_has_seen():
    p = EnumerativeProposer()
    first = [x.text for x in p.propose(Memory(), 5)]
    mem = Memory(seen=set(first))
    assert not set(first) & {x.text for x in p.propose(mem, 5)}


def test_claude_reply_parsing_is_defensive():
    assert parse_reply("no json here") == []
    assert parse_reply('[{"claim": "a <= b"}, {"nope": 1}, 3]')[0].text == "a <= b"
    assert len(parse_reply('[{"claim": "a <= b"}, {"nope": 1}, 3]')) == 1


class _Fixed:
    def __init__(self, texts):
        self.texts = texts

    def propose(self, memory, budget):
        from theoryforge.propose import Proposal
        for t in self.texts:
            yield Proposal(t, "test")
