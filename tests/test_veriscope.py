"""veriscope: the shared Lean runner, the evidence grades and the scenarios."""

import pytest

from veriscope import lean


@pytest.mark.parametrize("axiom", [
    "sorryAx", "Lean.ofReduceBool", "Lean.trustCompiler", "myAxiom",
    "t._native.native_decide.ax_1_1",  # native_decide since Lean 4.36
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
