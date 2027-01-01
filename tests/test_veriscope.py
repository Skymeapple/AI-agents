"""veriscope: the shared Lean runner, the evidence grades and the scenarios."""

import dataclasses
import json

import pytest
import yaml

from veriscope import check, claims, lean, report
from veriscope.claims import Grade, weakest
from veriscope.scenarios.infusion_pump.impl import Pump
from veriscope.scenarios.stoichiometry import impl as stoichiometry

REG = claims.load()


@pytest.mark.parametrize("axiom", [
    "sorryAx", "Lean.ofReduceBool", "Lean.trustCompiler", "myAxiom",
    "t._native.native_decide.ax_1_1",  # native_decide since Lean 4.29
])
def test_only_standard_axioms_are_accepted(axiom):
    assert lean.strict_accept("'t' depends on axioms: [propext, Quot.sound]", "t")[0]
    assert not lean.strict_accept(f"'t' depends on axioms: [propext,\n {axiom}]", "t")[0]


def test_lean_does_not_inherit_secrets(monkeypatch):
    monkeypatch.setenv("ANTHROPIC_API_KEY", "secret")
    monkeypatch.setenv("LEAN_PATH", "/x")
    env = lean.clean_env(EXTRA="1")
    assert "ANTHROPIC_API_KEY" not in env
    assert env["LEAN_PATH"] == "/x" and env["EXTRA"] == "1"


def test_timeout_kills_the_whole_process_group(tmp_path):
    import time
    marker = tmp_path / "survived"
    p = lean.run(["sh", "-c", f"(sleep 2; touch {marker}) & wait"], timeout=0.3)
    assert p.timed_out
    time.sleep(2.2)
    assert not marker.exists()


# --- grades and registry -------------------------------------------------------

def test_a_chain_is_as_strong_as_its_weakest_link():
    assert weakest([Grade.PROVED, Grade.TESTED]) is Grade.TESTED
    assert weakest([Grade.PROVED, Grade.NOT_RUN]) is Grade.NOT_RUN
    assert weakest([]) is Grade.NOT_RUN
    assert [g for g in Grade if g.passed] == [Grade.TESTED, Grade.BOUNDED, Grade.PROVED]


def test_registry_and_domain_map_fit_together():
    domains = {d["id"] for d in claims.load_domains()}
    assert {s.domain for s in REG.scenarios} <= domains
    assert {p["domain"] for p in REG.projects} - {None} <= domains
    root = claims.HERE.parent
    assert all((root / p["path"]).is_dir() for p in REG.projects)
    # the same toolchain that scripts/install_lean.sh installs
    assert (root / "leanpaper/lean/lean-toolchain").read_text().strip().endswith(f":v{REG.lean}")


@pytest.mark.parametrize("edit, message", [
    (lambda d: d["claims"][-1].pop("example"), "no example"),
    (lambda d: d["claims"][-1]["assumes"].update(hw="nowhere"), "unregistered"),
    (lambda d: d.update(mutants=[]), "negative control"),
])
def test_registry_rejects_incomplete_scenarios(tmp_path, edit, message):
    data = yaml.safe_load(claims.REGISTRY.read_text())
    edit(data["scenarios"][0])
    path = tmp_path / "registry.yaml"
    path.write_text(yaml.safe_dump(data))
    with pytest.raises(ValueError, match=message):
        claims.load(path)


def test_without_lean_nothing_passes(monkeypatch):
    monkeypatch.setattr(lean, "find_lean", lambda *a: None)
    results, _ = check.check_all(REG)
    assert {r.grade for r in results} == {Grade.NOT_RUN}


def test_document_matches_stored_results():
    text = (claims.HERE.parent / "docs/FORMAL_VERIFICATION.md").read_text(encoding="utf-8")
    stored = json.loads(report.RESULTS.read_text(encoding="utf-8"))
    for marker, table in (("scenarios", report.scenarios(REG, stored)),
                          ("domains", report.domains(claims.load_domains(), REG))):
        shown = text.split(f"<!-- {marker}:begin -->\n")[1].split(f"\n<!-- {marker}:end -->")[0]
        assert shown == table, f"regenerate the {marker} section (python -m veriscope.cli)"


def test_equations_as_written_by_chemists():
    for text, balanced in stoichiometry.EQUATIONS:
        assert stoichiometry.conform(stoichiometry.encode(text))[0] == balanced, text


def test_pump_stays_within_the_cap_after_the_clock_is_set_back():
    pump = Pump(window=10, cap=5)
    assert pump.request(100, 5)
    assert not pump.request(95, 5)      # the same window, seen from an earlier time
    assert pump.request(110, 5)


# --- with the pinned Lean ------------------------------------------------------

LEAN, WHY_NOT = check.find_lean(REG.lean)
needs_lean = pytest.mark.skipif(LEAN is None, reason=WHY_NOT)


@needs_lean
def test_scenarios_reproduce_the_stored_results():
    """Includes the Lean statement of every theorem, so none can be weakened unnoticed."""
    results, _ = check.check_all(REG)
    stored = json.loads(report.RESULTS.read_text(encoding="utf-8"))["scenarios"]
    assert [r.to_dict() for r in results] == stored
    assert all(r.grade.passed for r in results)


@needs_lean
@pytest.mark.parametrize("theorem, assumes, example, grade", [
    ("theorem cheat (n : Nat) : n + 0 = n := rfl", {}, "", Grade.PROVED),  # the control
    ("theorem cheat (n : Nat) : n = n + 1 := sorry", {}, "", Grade.FAILED),
    ("axiom bad (n : Nat) : n = n + 1\ntheorem cheat (n : Nat) : n = n + 1 := bad n", {}, "", Grade.FAILED),
    ("theorem cheat (n : Nat) : n + 0 = n ∧ 9 + 9 = 18 := ⟨rfl, by native_decide⟩", {}, "", Grade.FAILED),
    ("theorem cheat (n : Nat) (h : n < 3) : n < 4 := by omega", {}, "", Grade.FAILED),  # hidden hypothesis
    ("theorem cheat (n : Nat) (h : n < 3) : n < 4 := by omega", {"h": "timing"}, "cheat 1 (by decide)", Grade.PROVED),
    ("theorem cheat (n : Nat) (h : n < 3) : n < 4 := by omega", {"h": "timing"}, "cheat 1", Grade.FAILED),
    ("theorem cheat (n : Nat) (h : n < 0) : n = 5 := by omega", {"h": "timing"}, "cheat 1 (by decide)", Grade.FAILED),
], ids=["honest", "sorry", "axiom", "native_decide", "hidden", "registered", "open", "contradictory"])
def test_cheating_is_not_graded_proved(tmp_path, monkeypatch, theorem, assumes, example, grade):
    tank = next(s for s in REG.scenarios if s.id == "tank_level")
    model = (tank.path / "Model.lean").read_text(encoding="utf-8")
    (tmp_path / "Model.lean").write_text(
        model.replace("end TankLevel", f"{theorem}\n\nend TankLevel"), encoding="utf-8")
    monkeypatch.setattr(claims.Scenario, "path", property(lambda self: tmp_path))
    s = dataclasses.replace(tank, mutants=(), claims=(claims.Claim("cheat", "", assumes, example),))
    r = check.check(s, LEAN)
    assert r.claims[0]["grade"] is grade, r.claims


@needs_lean
def test_code_that_differs_from_the_model_is_refuted(monkeypatch):
    from veriscope.scenarios.tank_level import impl
    monkeypatch.setattr(impl.Controller, "update", lambda self, reading: reading <= self.lo)
    tank = dataclasses.replace(next(s for s in REG.scenarios if s.id == "tank_level"), mutants=())
    r = check.check(tank, LEAN)
    assert r.code_matches["grade"] is Grade.REFUTED and r.grade is Grade.REFUTED
    assert r.code_matches["first_difference"]["python"] != r.code_matches["first_difference"]["lean"]
