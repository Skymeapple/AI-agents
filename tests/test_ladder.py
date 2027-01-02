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
                                  ("2 * phi + 1", "<", "2 * sigma - 2", 2), ("sigma", ">=", "n + 1", 2),
                                  ("2 * omega * sigma + 1", ">", "tau + 2 * n", 2)])
def test_l2_recognises_consequences_of_catalogued_facts(junk):
    assert l2_refute.follows_from(Conjecture(*junk), FACTS)


def test_l2_marks_consequences_instead_of_rejecting_them():
    r = l2_refute.refute(Conjecture("phi * 2**omega", "<=", "phi * tau"), T, 5000, 2, FACTS)
    assert r.passed and r.follows_from_facts
    # phi(n) >= sqrt(n / 2) needs more than the catalogued facts
    assert not l2_refute.refute(Conjecture("2 * phi * phi", ">=", "n"), T, 5000, 2, FACTS).follows_from_facts
    # phi * tau >= n does follow: phi * 2**omega >= n and 2**omega <= tau
    assert l2_refute.follows_from(Conjecture("phi * tau", ">=", "n"), FACTS)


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


def _no_mathlib(cands):
    return None


def _small_cfg(**kw):
    base = dict(n_refute=3000, n_numeric=6000, replicate_full=300, replicate_samples=20, batch=30, seed=1)
    return Config(**{**base, **kw})


def test_pipeline_runs_resumes_and_never_confirms(tmp_path):
    cfg = _small_cfg(max_rounds=4, target=1000)
    lad = Ladder(tmp_path, cfg, lean_check=_stub_lean, mathlib_prove=_no_mathlib, log=lambda s: None)
    assert lad.run() == "max_rounds reached"
    recs = [json.loads(x) for x in (tmp_path / "ledger.jsonl").read_text().splitlines()]
    assert len(recs) == len({r["conjecture"]["key"] for r in recs}) > 50
    assert not any(r["status"].startswith("confirmed") for r in recs)
    # consequences of known facts are never counted towards the target
    assert all(not r["levels"]["L2"].get("follows_from_facts") for r in recs if r["status"] == "awaiting_expert_review")
    assert "Nothing in this report is a confirmed discovery" in (tmp_path / "REPORT.md").read_text()
    lad2 = Ladder(tmp_path, Config(**{**cfg.__dict__, "max_rounds": 1}), lean_check=_stub_lean,
                  mathlib_prove=_no_mathlib, log=lambda s: None)
    lad2.run()
    recs2 = [json.loads(x) for x in (tmp_path / "ledger.jsonl").read_text().splitlines()]
    assert len(recs2) == len({r["conjecture"]["key"] for r in recs2}) > len(recs)


def test_pipeline_files_mathlib_proofs_as_proved_from_known(tmp_path):
    def prove_all(cands):
        return l3_lean.MathlibBatch({c.key: True for c in cands}, {c.key: "-- stub" for c in cands}, 1.0)

    lad = Ladder(tmp_path, _small_cfg(max_rounds=12, target=1000), lean_check=_stub_lean,
                 mathlib_prove=prove_all, log=lambda s: None)
    lad.run()
    st = {json.loads(x)["status"] for x in (tmp_path / "ledger.jsonl").read_text().splitlines()}
    assert "proved_from_known" in st and "awaiting_expert_review" not in st
    assert "derived_from_known" not in st  # proved ones are filed as proved, not merely derived


def test_pipeline_files_unproved_consequences_as_derived(tmp_path):
    lad = Ladder(tmp_path, _small_cfg(), lean_check=_stub_lean, mathlib_prove=_no_mathlib, log=lambda s: None)
    rec = lad.climb(Conjecture("phi * 2**omega", "<=", "phi * tau"), 1)
    assert rec["status"] == "derived_from_known" and rec["levels"]["L3"]["mathlib"] == "unavailable"


def test_pipeline_stops_at_target(tmp_path):
    lad = Ladder(tmp_path, _small_cfg(max_rounds=50, target=1), lean_check=_stub_lean,
                 mathlib_prove=_no_mathlib, log=lambda s: None)
    lad.climb_batch = lambda cands, rnd: [
        {"conjecture": c.to_dict(), "round": rnd, "duplicate_of": None, "status": "awaiting_expert_review",
         "levels": {"L2": {"passed": False, "reason": "counterexample"},
                    "L3": {"status": "certified_bounded", "bound": 10},
                    "L4": {"boundary_class": "primes", "n_boundary": 1, "boundary_sample": [2]}}} for c in cands]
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


# --- Mathlib ------------------------------------------------------------------

def test_mathlib_theorem_script_shape():
    one = l3_lean.mathlib_theorem(Conjecture("2**omega", "<=", "tau"), "t")
    assert "interval_cases n" in one and "pow_omega_le_tau n (by omega)" in one and "omega_pos n h2" in one
    two = l3_lean.mathlib_theorem(Conjecture("sigma", ">=", "n + 1", 2), "t")
    assert "interval_cases" not in two and "(2 : Int)" not in two and "((msigma n : Nat) : Int)" in two
    assert "sorry" not in one + two and "native_decide" not in one + two


def test_split_script_shape():
    src = l3_lean.mathlib_theorem(Conjecture("2**omega", "<=", "tau"), "t", strategy="split")
    assert "interval_cases n" in src and "omega_cases n h2" in src and "prime_power_facts n h2 hw" in src
    assert "sorry" not in src and "native_decide" not in src
    with pytest.raises(ValueError):
        l3_lean.mathlib_theorem(Conjecture("tau", ">=", "1"), "t", strategy="nope")


def test_mathlib_prove_retries_only_the_unproved_with_split(monkeypatch):
    a, b = Conjecture("tau", ">=", "1"), Conjecture("sigma", ">=", "n")
    calls = []

    def fake(cands, timeout=0, heartbeats=0, strategy="facts"):
        calls.append((strategy, [c.key for c in cands]))
        ok = {c.key: (c is a if strategy == "facts" else True) for c in cands}
        return l3_lean.MathlibBatch(ok, {c.key: strategy for c in cands}, 1.0, "",
                                    {k: strategy for k, v in ok.items() if v})

    monkeypatch.setattr(l3_lean, "mathlib_batch", fake)
    got = l3_lean.mathlib_prove([a, b])
    assert calls == [("facts", [a.key, b.key]), ("split", [b.key])]
    assert got.proved == {a.key: True, b.key: True} and got.strategy == {a.key: "facts", b.key: "split"}
    assert got.sources[b.key] == "split" and got.seconds == 2.0


def test_every_lean_lemma_named_in_the_catalogue_exists():
    facts = (l3_lean.MATHLIB_PROJECT / "LadderProofs" / "Facts.lean").read_text()
    named = {e["lean_lemma"] for e in l5_replicate.load_catalogue() if e.get("lean_lemma")}
    used = {lem for lem, _ in l3_lean.FACT_LEMMAS}
    for lem in named | used:
        assert f"theorem {lem} " in facts, lem
    assert "sorry" not in facts


needs_mathlib = pytest.mark.skipif(l3_lean.find_mathlib() is None, reason="no built Mathlib project in ladder/lean")


@needs_mathlib
def test_mathlib_proves_catalogue_facts_and_not_falsehoods():
    cat = [e for e in l5_replicate.load_catalogue() if e.get("lean_lemma")]
    true = [Conjecture(e["lhs"], e["op"], str(e["rhs"]), int(e.get("n0", 1))) for e in cat]
    false = [Conjecture("sigma", "<=", "2 * n"), Conjecture("phi", ">=", "tau")]
    got = l3_lean.mathlib_batch(true + false)
    assert all(got.proved[c.key] for c in true), [c.text for c in true if not got.proved[c.key]]
    assert not any(got.proved[c.key] for c in false)


@needs_mathlib
def test_split_proves_a_survivor_of_the_fact_library_and_not_falsehoods():
    # survived the fact library in the example run; equality at powers of 2
    true = Conjecture("4 * n - 2", "<=", "2 * 2**omega * 2**omega + rad * sigma - 8", 2)
    false = [Conjecture("2 * phi", ">=", "n", 2),  # fails at n = 6 (omega >= 2 case)
             Conjecture("omega", ">=", "2", 2)]    # fails exactly at prime powers
    got = l3_lean.mathlib_batch([true] + false, strategy="split")
    assert got.proved[true.key]
    assert not any(got.proved[c.key] for c in false)


@needs_mathlib
def test_added_facts_prove_former_survivors_and_not_falsehoods():
    # awaited review in the example run; the facts added for the omega >= 2 case settle them
    true = [Conjecture("omega * phi + tau * 2**omega", ">", "rad + omega + 1", 2),  # rad_phi_omega
            Conjecture("2 * rad * tau", "<=", "2 * sigma * 2**omega - 4", 2)]       # tau_rad
    false = [Conjecture("rad * tau", "<=", "n", 2)]  # fails at n = 2
    got = l3_lean.mathlib_batch(true + false)
    assert all(got.proved[c.key] for c in true), [c.text for c in true if not got.proved[c.key]]
    assert not any(got.proved[c.key] for c in false)


@needs_mathlib
def test_mathlib_definitions_match_python():
    import os
    import subprocess

    bin_dir, proj = l3_lean.find_mathlib()
    src = proj / ".lake" / "defs_check.lean"
    src.write_text("import LadderProofs.Facts\nopen Ladder\n"
                   "#eval do\n  for n in List.range 61 do\n"
                   "    IO.println s!\"{[n, mtau n, msigma n, mphi n, momega n, mrad n]}\"\n")
    try:
        out = subprocess.run([f"{bin_dir}/lake", "env", "lean", str(src)], cwd=proj, capture_output=True, text=True,
                             timeout=600, env={**os.environ, "PATH": bin_dir + os.pathsep + os.environ["PATH"]}).stdout
    finally:
        src.unlink()
    rows = [json.loads(x) for x in out.splitlines() if x.startswith("[")]
    assert len(rows) == 61, out[-500:]
    for n, *vals in rows[1:]:
        want = naive(n)
        assert vals == [want[k] for k in ("tau", "sigma", "phi", "omega", "rad")], n
