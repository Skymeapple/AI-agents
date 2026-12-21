"""Tests for ladder/: each level must reject what it exists to reject."""

import json

import numpy as np
import pytest

from ladder import l2_refute, l3_lean, l4_numerics, l5_replicate
from ladder.conjecture import Conjecture, ParseError, evaluate, parse
from ladder.functions import naive, tables
from ladder.l1_propose import EnumerativeProposer, LLMProposer, Memory, RepairProposer, parse_reply, shift_constant
from ladder.l6_review import record_review
from ladder.pipeline import Config, Ladder

T = tables(6000)
FACTS = [Conjecture(e["lhs"], e["op"], str(e["rhs"]), int(e.get("n0", 1))) for e in l5_replicate.load_catalogue()]


def test_sieve_and_trial_division_agree():
    for n in range(1, 3001):
        assert {k: int(v[n]) for k, v in T.items()} == naive(n)


@pytest.mark.parametrize("bad", ["__import__('os')", "n.real", "n / 2", "n ** 9", "n ** tau", "foo", "sigma(n)", "11 ** omega"])
def test_parser_rejects_anything_outside_the_grammar(bad):
    with pytest.raises(ParseError):
        parse(bad)


def test_evaluation_is_exact_past_int64():
    env = {k: v[999990:1000001] for k, v in tables(1_000_000).items()}
    got = evaluate("n**4", env)
    assert got.dtype == object and int(got[-1]) == 10**24


def test_l2_reports_smallest_counterexample():
    r = l2_refute.refute(Conjecture("sigma", "<=", "2 * n"), T, 5000)
    assert not r.passed and r.reason == "counterexample" and r.witness == 12


def test_l2_rejects_algebraic_trivialities():
    r = l2_refute.refute(Conjecture("tau**2", ">=", "tau"), T, 5000)
    assert r.reason.startswith("trivial")


def test_l2_tightness_rules():
    assert l2_refute.refute(Conjecture("sigma", ">=", "n"), T, 5000, min_boundary=2).reason.startswith("not tight enough")
    loose = l2_refute.refute(Conjecture("sigma", ">=", "n - 3", 2), T, 5000)
    assert loose.reason.startswith("not tight") and loose.min_slack == 4
    # strict inequality: tight means slack 1 (at primes for phi < n)
    assert l2_refute.refute(Conjecture("phi", "<", "n", 2), T, 5000, min_boundary=2).passed


@pytest.mark.parametrize("junk", [("phi * 2**omega", "<=", "phi * tau", 1), ("rad * n", ">", "2 * n - 1", 2),
                                  ("2 * phi + 1", "<", "2 * sigma - 2", 2), ("sigma", ">=", "n + 1", 2)])
def test_l2_rejects_consequences_of_catalogued_facts(junk):
    assert l2_refute.follows_from(Conjecture(*junk), FACTS)


def test_fact_points_satisfy_every_fact():
    env = l2_refute.fact_points(FACTS, 2)
    assert env["n"].size >= 1000
    for f in FACTS:
        assert np.all(np.asarray(f.holds(env), dtype=bool)), f.text


def test_l4_extremal_probe_finds_counterexample_beyond_the_sieve():
    c = Conjecture("2 * 2**omega + 1", "<", "4 * omega * omega + 2 * omega", 2)
    r = l4_numerics.run(c, T, 6000)
    assert not r.passed and r.witness == 510510


def test_l4_characterises_equality_set():
    r = l4_numerics.run(Conjecture("sigma", ">=", "n + 1", 2), T, 6000)
    assert r.passed and r.boundary_class == "primes"
    r = l4_numerics.run(Conjecture("2**omega", "<=", "tau"), T, 6000)
    assert r.boundary_class == "squarefree numbers"


def test_l5_replication_and_catalogue_matching():
    c = Conjecture("2 * sigma - 2", ">=", "2 * n", 2)
    rep = l5_replicate.replicate(c, T, 1000, 10**6, 50, seed=0)
    assert rep.passed and rep.n_full == 999
    cat = l5_replicate.load_catalogue()
    assert l5_replicate.compare_catalogue(c, T, 3000, cat)["id"] == "sigma_lower"
    # strict and non-strict forms of one integer inequality coincide
    assert l5_replicate.compare_catalogue(Conjecture("phi * sigma + 1", "<=", "n**2", 2), T, 3000, cat)["id"] == "sigma_phi"
    # same equality set (the primes), different theorem: must not match
    a, b = Conjecture("sigma", ">=", "n + 1", 2), Conjecture("phi", "<=", "n - 1", 2)
    assert not l5_replicate.equivalent_on_overlap(a, l5_replicate.normal_form(a, T, 3000),
                                                  b, l5_replicate.normal_form(b, T, 3000))


def test_catalogue_entries_carry_provenance_and_are_true():
    for e in l5_replicate.load_catalogue():
        c = Conjecture(e["lhs"], e["op"], str(e["rhs"]), int(e.get("n0", 1)))
        env = {k: v[c.n0:] for k, v in T.items()}
        assert np.all(np.asarray(c.holds(env), dtype=bool)), e["id"]


def test_l3_without_lean_is_not_a_pass(monkeypatch):
    monkeypatch.setattr(l3_lean, "find_lean", lambda: None)
    r = l3_lean.check(Conjecture("rad", "<=", "n"))
    assert r.status == "unavailable" and not r.passed


@pytest.mark.skipif(l3_lean.find_lean() is None, reason="no Lean 4 binary")
def test_l3_lean_certifies_true_and_refutes_false():
    assert l3_lean.check(Conjecture("2**omega", "<=", "tau"), bound=60).status == "certified_bounded"
    assert l3_lean.check(Conjecture("sigma", "<=", "2 * n"), bound=60).status == "refuted_by_lean"


def test_repair_proposer_restates_and_tightens():
    m = Memory()
    m.refuted.append({"conj": Conjecture("phi", ">=", "tau").to_dict(), "reason": "counterexample", "witnesses": [2, 6]})
    m.refuted.append({"conj": Conjecture("sigma", ">=", "n - 3", 2).to_dict(), "reason": "not tight: x", "min_slack": 4})
    got = {c.text for c in RepairProposer().propose(m, 5)}
    assert got == {"for all n >= 7: phi >= tau", "for all n >= 2: sigma >= n + 1"}
    assert shift_constant("tau * rad - 1", -2) == "tau * rad - 3"


def test_enumerative_proposer_respects_memory():
    m = Memory()
    first = EnumerativeProposer(seed=3).propose(m, 20)
    m.seen.update(c.key for c in first)
    assert not {c.key for c in EnumerativeProposer(seed=3).propose(m, 20)} & m.seen


def test_llm_proposer_parses_only_the_grammar_and_counts_api_errors():
    reply = ('{"lhs": "phi * tau", "op": ">=", "rhs": "n", "n0": 1}\n'
             '{"lhs": "__import__(\'os\')", "op": "<=", "rhs": "n"}\nnot json')
    assert [c.text for c in parse_reply(reply)] == ["for all n >= 1: phi * tau >= n"]

    def broken(prompt):
        raise RuntimeError("overloaded")

    p = LLMProposer(broken)
    assert p.propose(Memory(), 5) == [] and p.api_errors == 1 and p.parse_failures == 0


def _stub_lean(c):
    return l3_lean.LeanResult("certified_bounded", bound=10)


def test_pipeline_runs_resumes_and_never_confirms(tmp_path):
    cfg = Config(n_refute=3000, n_numeric=6000, replicate_full=300, replicate_samples=20, batch=30,
                 max_rounds=4, target=1000, seed=1)
    lad = Ladder(tmp_path, cfg, lean_check=_stub_lean, log=lambda s: None)
    assert lad.run() == "max_rounds reached"
    recs = [json.loads(x) for x in (tmp_path / "ledger.jsonl").read_text().splitlines()]
    assert len(recs) == len({r["conjecture"]["key"] for r in recs}) > 50
    assert not any(r["status"].startswith("confirmed") for r in recs)
    assert "Nothing in this report is a confirmed discovery" in (tmp_path / "REPORT.md").read_text()
    lad2 = Ladder(tmp_path, Config(**{**cfg.__dict__, "max_rounds": 1}), lean_check=_stub_lean, log=lambda s: None)
    lad2.run()
    recs2 = [json.loads(x) for x in (tmp_path / "ledger.jsonl").read_text().splitlines()]
    assert len(recs2) == len({r["conjecture"]["key"] for r in recs2}) > len(recs)


def test_pipeline_stops_at_target(tmp_path):
    cfg = Config(n_refute=3000, n_numeric=6000, replicate_full=300, replicate_samples=20, batch=30,
                 max_rounds=50, target=1, seed=1)
    lad = Ladder(tmp_path, cfg, lean_check=_stub_lean, log=lambda s: None)
    lad.climb = lambda c, rnd: {"conjecture": c.to_dict(), "round": rnd, "duplicate_of": None, "status": "awaiting_expert_review",
                                "levels": {"L2": {"passed": False, "reason": "counterexample"},
                                           "L3": {"status": "certified_bounded", "bound": 10},
                                           "L4": {"boundary_class": "primes", "n_boundary": 1, "boundary_sample": [2]}}}
    lad._write = lambda rec: lad._remember(rec)
    assert lad.run() == "target reached"


def test_l6_review_needs_a_named_reviewer_and_an_l5_survivor(tmp_path):
    led = tmp_path / "ledger.jsonl"
    rows = [{"conjecture": {"key": "k1"}, "status": "awaiting_expert_review"},
            {"conjecture": {"key": "k2"}, "status": "rejected_L2"}]
    led.write_text("".join(json.dumps(r) + "\n" for r in rows))
    with pytest.raises(ValueError):
        record_review(led, "k1", "confirmed", " ", "")
    with pytest.raises(ValueError):
        record_review(led, "k2", "confirmed", "A. Reviewer", "")
    assert record_review(led, "k1", "rejected", "A. Reviewer", "known")["status"] == "rejected_by_expert"
