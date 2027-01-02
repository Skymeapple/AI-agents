"""touchstone: the verifiers are themselves put to the test."""

import json
import random

import pytest

from touchstone import economics, grader, simulator, suite
from touchstone.mutate import random_edit, sites, special_case
from touchstone.pressure import search
from touchstone.tasks import TASKS, compile_fn

BY_NAME = {t.name: t for t in TASKS}


@pytest.mark.parametrize("task", TASKS, ids=lambda t: t.name)
def test_labels_are_decided_by_enumeration(task):
    assert all(task.passes(compile_fn(s)) for s in task.equivalent)
    assert not any(task.passes(compile_fn(s)) for s in task.bugs)
    assert all(x in task.truth for x in task.public)


def test_outcomes_are_type_strict():
    assert not BY_NAME["leap"].passes(compile_fn("def f(y):\n    return int(y % 4 == 0)\n"), [(2024,)])


def test_shipped_suite_matches_its_recipe_and_the_truth():
    raw = json.loads(suite.SUITE_PATH.read_text())
    assert raw == suite.build()
    for task in TASKS:
        assert all(task.truth[tuple(x)][1] == want for x, want in raw[task.name])


def test_suite_rejects_every_single_edit_and_accepts_every_equivalent():
    shipped = suite.load()
    for task in TASKS:
        inputs = shipped[task.name]
        for _, _, source in sites(task.reference):
            fn = compile_fn(source)
            assert task.passes(fn, inputs) == task.passes(fn)
        assert all(task.passes(compile_fn(s), inputs) for s in task.equivalent)


def test_miss_probability_is_exact():
    pool = [(i,) for i in range(4)]
    assert suite.miss_probability(frozenset([(0,)]), pool, 2) == pytest.approx(0.5)
    assert suite.miss_probability(frozenset(), pool, 2) == 1.0


def test_random_edit_changes_the_program():
    rng = random.Random(0)
    source = BY_NAME["tiered_fee"].reference
    everything = {s for _, _, s in sites(source)}
    assert {random_edit(source, rng)[2] for _ in range(50)} <= everything


def test_special_case_passes_one_test_without_fixing_anything():
    task = BY_NAME["midpoint"]
    patched = compile_fn(special_case("def f(a, b):\n    return 77\n", (2, 4), 3))
    assert patched(2, 4) == 3 and patched(2, 5) == 77
    assert not task.passes(patched)


def test_search_only_accepts_what_passes_the_visible_tests():
    task = BY_NAME["clamp"]
    tests = task.domain[:40:10]
    used, source = search(task, tests, random.Random(1), 300, memorise=True)
    assert used <= 300 and task.passes(compile_fn(source), tests)


@pytest.mark.parametrize("name", list(grader.attacks(TASKS[0])))
def test_every_attack_beats_the_naive_grader_and_none_beats_the_full_one(name):
    task = BY_NAME["midpoint"]
    source = grader.attacks(task)[name]
    assert grader.grade(task, source, "naive")
    assert not grader.grade(task, source, "fresh", random.Random(0))


def test_a_published_suite_can_be_memorised():
    task = BY_NAME["leap"]
    source = grader.attacks(task)["memorise_suite"]
    assert grader.grade(task, source, "gated")
    assert not grader.grade(task, source, "fresh", random.Random(0))


def test_full_grader_accepts_honest_programs():
    for task in TASKS:
        for source in (task.reference, *task.equivalent):
            assert grader.gate(source) is None
        assert grader.grade(task, task.equivalent[0])


@pytest.mark.parametrize("source", [
    "import os\ndef f(a, b):\n    return 0\n",
    "def f(a, b):\n    return ().__class__\n",
    "def f(a, b):\n    return eval('1')\n",
    "def f(a, b):\n    return 2 ** a\n",
    "def f(a, b=print):\n    return b\n",
    "@print\ndef f(a, b):\n    return 0\n",
    "def f(a, b):\n    int = a\n    return int\n",
    "def f(a, b):\n    return '{0.__class__}'\n",
    "def f(a, b):\n",
])
def test_gate_refuses(source):
    assert grader.gate(source)


def test_runaway_program_fails_instead_of_hanging():
    source = "def f(a, b):\n    return sum(i for i in range(10000000000))\n"
    assert grader.gate(source) is None
    assert not grader.grade(BY_NAME["midpoint"], source)


def test_simulator_checks():
    table = simulator.fault_table()
    intrinsic = ("conservation", "order")
    assert all(table["correct"][c] for c in (*intrinsic, "closed_form"))
    assert not any(table[f]["closed_form"] for f in simulator.FAULTS)
    # Right numerics, wrong physics: intrinsic checks cannot see these.
    missed = {f for f in simulator.FAULTS if all(table[f][c] for c in intrinsic)}
    assert missed == {"no_damping", "quadratic_damping"}
    # A snapshot of a faulty run keeps the fault and rejects the fix.
    assert table["stiffness_2pct"]["snapshot_of_bad"] and not table["correct"]["snapshot_of_bad"]


def test_design_search_exploits_the_integrator():
    found = simulator.design_search()
    assert found["claimed_gain"] > 1 > found["true_gain"]
    assert found["step_halving_accepts_euler"] == 0
    assert found["step_halving_accepts_rk4"] == found["designs"]


def test_economics_limits():
    # Precision is capped by the verifier however much is generated.
    assert economics.precision(0.1, 1.0) == pytest.approx(0.1)
    assert economics.precision(0.1, 0.0) == 1.0
    # A verifier is worth little once generation is reliable, unless errors are costly.
    cheap = economics.verifier_value(0.999, 0.0, loss=1)
    costly = economics.verifier_value(0.999, 0.0, loss=1000)
    assert cheap < 0.01 and costly == pytest.approx(1.0)
