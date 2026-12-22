"""End-to-end claims: links are complete, round trips are exact, and only Lean verifies."""

import re

import pytest

from leanpaper import render_md, render_tex
from leanpaper.core import lean_to_paper, paper_to_lean
from leanpaper.ir import FAILED, UNCHECKED, VERIFIED
from leanpaper.lean.runner import LeanRunner, find_tool

from leanpaper_support import RUN, example

FILES = ["Basics.lean", "Logic.lean", "Lists.lean"]
WRONG = (r"It remains to show $k \cdot (k + 1) + 2 \cdot (k + 1) = (k + 1) \cdot (k + 1 + 1)$",
         r"It remains to show $k \cdot (k + 1) + 2 \cdot k = (k + 1) \cdot (k + 1 + 1)$")


def by_status(result, status):
    return [b for b in result.paper.blocks if b.status == status]


@pytest.fixture(scope="module", params=FILES)
def converted(request):
    return example(request.param), lean_to_paper(example(request.param), RUN)


def test_every_tactic_step_has_exactly_one_sentence(converted):
    _, r = converted
    steps = [s.id for d in r.doc.decls for s in d.steps]
    linked = [b.step for b in r.paper.blocks if b.step]
    assert sorted(linked) == sorted(steps) and len(set(linked)) == len(linked)


def test_links_point_at_real_non_overlapping_code(converted):
    src, r = converted
    spans = sorted(seg for b in r.paper.blocks if b.kind in ("step", "statement", "code") for seg in b.segs)
    for (a, z), (a2, _) in zip(spans, spans[1:]):
        assert a < z <= a2, "two paper lines claim the same Lean characters"
    for b in r.paper.blocks:
        if b.step:
            own = " ".join(src[a:z] for a, z in b.segs)
            assert r.doc.step(b.step).text.split()[0] in own


def test_every_line_of_a_proof_is_linked_to_a_sentence(converted):
    src, r = converted
    covered = set()
    for b in r.paper.blocks:
        for a, z in b.segs:
            covered.update(i for i in range(a, z))
    for d in r.doc.decls:
        for i in range(d.code_start, d.stop):
            if src[i].strip() and src[i:i + 2] not in (":=", "by") and src[i - 1:i + 1] not in (":=", "by"):
                assert i in covered, f"unlinked Lean text at {src[max(i - 20, 0):i + 20]!r}"


def test_generated_paper_verifies_against_its_own_lean_run(converted):
    _, r = converted
    assert r.summary["all_verified"] and r.summary["failed"] == 0


@pytest.mark.parametrize("fmt", ["md", "tex"])
def test_anchored_paper_returns_the_identical_lean_file(converted, fmt):
    src, r = converted
    text = r.latex() if fmt == "tex" else r.markdown()
    back = paper_to_lean(text, RUN)
    assert back.lean == src
    assert back.summary["all_verified"]


@pytest.mark.parametrize("fmt", ["md", "tex"])
def test_paper_without_footer_is_rebuilt_into_lean_that_lean_accepts(converted, fmt):
    _, r = converted
    text = r.latex(anchors=False) if fmt == "tex" else r.markdown(anchors=False)
    assert "lp:" not in text and "leanpaper-map" not in text
    back = paper_to_lean(text, RUN)
    assert back.summary["lean_ok"] and back.summary["all_verified"]
    assert back.summary["verified"] == r.summary["verified"]


def test_renderers_and_parsers_are_inverse():
    r = lean_to_paper(example("Basics.lean"), RUN)
    key = lambda p: [(b.id, b.kind, b.text, b.depth, b.label, b.name) for b in p.blocks]
    assert key(render_md.parse(r.markdown())[0]) == key(r.paper)
    assert key(render_tex.parse(r.latex())[0]) == key(r.paper)


def test_a_wrong_formula_fails_on_its_own_line_only():
    md = lean_to_paper(example("Basics.lean"), RUN).markdown()
    assert WRONG[0] in md
    r = paper_to_lean(md.replace(*WRONG), RUN)
    failed = by_status(r, FAILED)
    assert [b.step for b in failed] == ["s6"]
    assert "does not match Lean's state" in failed[0].notes[0]
    assert r.summary["lean_ok"], "the Lean code itself is still correct"
    assert failed[0].paper_line == md.split("\n").index(next(l for l in md.split("\n") if WRONG[0] in l)) + 1


def test_a_reworded_but_equivalent_formula_is_proved_equivalent_by_lean():
    md = lean_to_paper(example("Basics.lean"), RUN).markdown()
    r = paper_to_lean(md.replace(r"We show $n \le 2 \cdot n$.", r"We show $2 \cdot n \ge n$."), RUN)
    assert r.summary["all_verified"]
    assert any("Lean proved it equivalent" in n for b in r.paper.blocks for n in b.notes)


def test_citing_a_different_lemma_changes_the_lean_and_lean_rejects_it():
    md = lean_to_paper(example("Basics.lean"), RUN).markdown()
    r = paper_to_lean(md.replace("`Nat.mul_comm`; the two", "`Nat.add_comm`; the two"), RUN)
    assert "Nat.add_comm" in r.lean and not r.summary["lean_ok"]
    assert by_status(r, FAILED)


def test_changing_the_argument_in_prose_changes_the_tactic():
    src = example("Basics.lean")
    md = lean_to_paper(src, RUN).markdown()
    line = "- This follows by linear arithmetic over the integers and natural numbers (`omega`). <!-- lp:s19 -->"
    assert line in md
    r = paper_to_lean(md.replace(line, "- This follows by simplification. <!-- lp:s19 -->"), RUN)
    assert r.lean != src and r.lean.count("omega") == src.count("omega") - 1
    assert r.lean.rstrip().endswith("· simp")
    assert r.summary["all_verified"], "simp also proves 2 * n % 2 = 0"


def test_deleting_a_step_leaves_a_goal_open_and_says_so():
    md = lean_to_paper(example("Basics.lean"), RUN).markdown()
    r = paper_to_lean("\n".join(l for l in md.split("\n") if "lp:s19 " not in l), RUN)
    assert not r.summary["lean_ok"]
    assert any("unsolved goals" in n for b in by_status(r, FAILED) for n in b.notes)


def test_an_added_sentence_becomes_a_checked_tactic():
    md = lean_to_paper(example("Basics.lean"), RUN).markdown().split("\n")
    i = next(k for k, l in enumerate(md) if "lp:s9 " in l)
    r = paper_to_lean("\n".join(md[:i] + [r"- We must show $q \land p$."] + md[i:]), RUN)
    assert "show q ∧ p" in r.lean and r.summary["all_verified"]
    added = next(b for b in r.paper.blocks if b.text == r"We must show $q \land p$.")
    assert added.status == VERIFIED and added.step


def test_editing_the_statement_rewrites_the_lean_statement():
    md = lean_to_paper(example("Basics.lean"), RUN).markdown()
    r = paper_to_lean(md.replace(r"Then $q \land p$.", r"Then $p \land q$."), RUN)
    assert "(h : p ∧ q) : p ∧ q" in r.lean
    assert not r.summary["lean_ok"], "the old proof does not prove the new statement"


def test_sorry_is_never_reported_as_verified():
    src = "theorem hard (n : Nat) : n + 0 = n := by\n  sorry\n"
    r = lean_to_paper(src, RUN)
    step = next(b for b in r.paper.blocks if b.step)
    qed = next(b for b in r.paper.blocks if b.kind == "qed")
    assert step.status == UNCHECKED and qed.status == UNCHECKED
    stmt = next(b for b in r.paper.blocks if b.kind == "statement")
    assert stmt.status == UNCHECKED and "not proved" in stmt.notes[0]
    assert not r.summary["all_verified"] and r.summary["sorry"] == 1


def test_a_lean_error_is_reported_on_the_step_that_caused_it():
    src = "theorem wrong (n : Nat) : n + 1 = n := by\n  omega\n"
    r = lean_to_paper(src, RUN)
    step = next(b for b in r.paper.blocks if b.step)
    assert step.status == FAILED and step.notes[0].startswith("Lean:")
    assert next(b for b in r.paper.blocks if b.kind == "qed").status == FAILED


def test_hand_written_latex_paper():
    r = paper_to_lean(example("handwritten.tex"), RUN)
    assert "theorem double_le (n : Nat) : n ≤ 2 * n := by\n  omega" in r.lean
    assert "theorem sum_comm_example (a b : Nat) (h : a ≤ b) : a + 0 ≤ 0 + b := by" in r.lean
    assert r.summary["failed"] == 0 and r.summary["unchecked"] == 3
    unknown = next(b for b in r.paper.blocks if "moment's thought" in b.text)
    assert unknown.status == UNCHECKED and "not recognised" in unknown.notes[0]
    assert unknown.paper_line == 30
    assert all(b.status == VERIFIED for b in r.paper.blocks if b.decl in ("d1", "d2") and b.status)


def test_statement_that_does_not_match_lean_is_flagged():
    md = lean_to_paper(example("Basics.lean"), RUN).markdown()
    # Change the prose of an unedited... statement but keep the Lean: simulate by
    # verifying a paper whose statement formula was altered after assembly.
    from leanpaper.verify import verify
    r = lean_to_paper(example("Basics.lean"), RUN)
    stmt = next(b for b in r.paper.blocks if b.id == "d4.stmt")
    stmt.text = stmt.text.replace(r"m \bmod 2 = 0", r"m \bmod 2 = 1")
    summary = verify(r.paper, r.doc, RUN)
    assert stmt.status == FAILED and summary["failed"] == 1 and md


@pytest.mark.skipif(not find_tool("lean"), reason="Lean is not installed")
def test_real_lean_agrees_with_the_recording(tmp_path):
    src = example("Basics.lean")
    live = LeanRunner(cache_dir=tmp_path)(src)
    recorded = RUN(src)
    strip = lambda d: {k: v for k, v in d.items() if k != "version"}
    assert strip(live) == strip(recorded)


def test_rewrite_rule_with_a_nested_tactic_block_is_not_a_false_alarm():
    src = ("theorem nested (a b : Nat) (h : 0 < 1 → a = b) : a + 0 = b := by\n"
           "  rw [Nat.add_zero, h (by decide)]\n")
    r = lean_to_paper(src, RUN)
    assert r.summary["all_verified"], [b.notes for b in by_status(r, FAILED)]


def test_implicit_arguments_survive_a_rebuild_from_prose():
    src = ("theorem lt_succ_of_le' {a b : Nat} (h : a ≤ b) : a < b + 1 := by\n  omega\n\n"
           "theorem use_it (n : Nat) : n < n + 1 := by\n  exact lt_succ_of_le' (Nat.le_refl n)\n")
    r = lean_to_paper(src, RUN)
    stmt = next(b for b in r.paper.blocks if b.kind == "statement")
    assert r"\{a\,b : \mathbb{N}\}" in stmt.text and stmt.status == VERIFIED
    back = paper_to_lean(r.markdown(anchors=False), RUN)
    assert "{a b : Nat}" in back.lean
    assert back.summary["all_verified"], [b.notes for b in by_status(back, FAILED)]
