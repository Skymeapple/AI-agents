"""The Claude backend is optional and never trusted: Lean decides, with a fake client here."""

import json
from types import SimpleNamespace

from leanpaper.core import lean_to_paper, paper_to_lean
from leanpaper.ir import UNCHECKED, VERIFIED
from leanpaper.llm import ClaudeBackend

from leanpaper_support import RUN, example


class FakeClient:
    """Stands in for ``anthropic.Anthropic``; answers from a function of the prompt."""

    def __init__(self, answer):
        self.answer = answer
        self.requests = []
        self.beta = SimpleNamespace(messages=SimpleNamespace(create=self._create))

    def _create(self, **kwargs):
        self.requests.append(kwargs)
        reply = self.answer(kwargs["messages"][0]["content"])
        if reply is None:
            return SimpleNamespace(stop_reason="refusal", content=[])
        return SimpleNamespace(stop_reason="end_turn",
                               content=[SimpleNamespace(type="text", text=json.dumps(reply))])


def test_request_shape():
    client = FakeClient(lambda p: {"formalizable": True, "tactic": "omega"})
    backend = ClaudeBackend(client=client)
    assert backend.tactic("Obvious.", "theorem t : 1 = 1 := by") == "omega"
    req = client.requests[0]
    assert req["model"] == "claude-opus-5-5"
    assert req["output_config"]["format"]["type"] == "json_schema"
    assert "thinking" not in req and "temperature" not in req and "tool_choice" not in req


def test_model_fills_in_an_unrecognised_step_and_lean_checks_it():
    def answer(prompt):
        if "moment's thought" in prompt:
            return {"formalizable": True, "tactic": "exact Nat.le_mul_self m"}
        return {"formalizable": False, "tactic": ""}

    r = paper_to_lean(example("handwritten.tex"), RUN, llm=ClaudeBackend(client=FakeClient(answer)))
    step = next(b for b in r.paper.blocks if "moment's thought" in b.text)
    assert "exact Nat.le_mul_self m" in r.lean
    assert step.provenance == "llm"
    assert step.status == VERIFIED and r.summary["all_verified"]


def test_a_wrong_answer_from_the_model_is_caught_by_lean_then_repaired():
    def answer(prompt):
        if "Lean reports" in prompt:
            block = prompt.split("moment's thought")[0].rsplit("\n", 1)[-1].split(":")[0].strip()
            return {"fixes": [{"id": block, "lean": "exact Nat.le_mul_self m"}]}
        if "moment's thought" in prompt:
            return {"formalizable": True, "tactic": "rfl"}
        return {"formalizable": False, "tactic": ""}

    backend = ClaudeBackend(client=FakeClient(answer))
    r = paper_to_lean(example("handwritten.tex"), RUN, llm=backend)
    assert "exact Nat.le_mul_self m" in r.lean and "rfl" not in r.lean
    assert r.summary["all_verified"]


def test_without_repair_a_wrong_answer_stays_failed_not_verified():
    answer = lambda p: {"formalizable": True, "tactic": "rfl"} if "moment's thought" in p else None
    r = paper_to_lean(example("handwritten.tex"), RUN, llm=ClaudeBackend(client=FakeClient(answer)),
                      repair_rounds=0)
    step = next(b for b in r.paper.blocks if "moment's thought" in b.text)
    assert step.status != VERIFIED and not r.summary["all_verified"]


def test_refusal_or_no_answer_degrades_to_sorry():
    r = paper_to_lean(example("handwritten.tex"), RUN, llm=ClaudeBackend(client=FakeClient(lambda p: None)),
                      repair_rounds=0)
    step = next(b for b in r.paper.blocks if "moment's thought" in b.text)
    assert step.status == UNCHECKED and "sorry" in r.lean


def test_polish_keeps_formulas_and_rejects_rewrites_that_change_them():
    r = lean_to_paper(example("Basics.lean"), RUN)
    blocks = {b.id: b.text for b in r.paper.blocks}

    def answer(prompt):
        return {"sentences": [
            {"id": "s3", "text": "Both sides are equal by definition (`rfl`), which settles the base case."},
            {"id": "s14", "text": "Take $3 \\cdot n$ as the witness."},
        ]}

    accepted = ClaudeBackend(client=FakeClient(answer)).polish(r.paper)
    after = r.paper.by_id()
    assert accepted == 1
    assert after["s3"].text.startswith("Both sides") and after["s3"].provenance == "llm"
    assert after["s14"].text == blocks["s14"] and after["s14"].provenance == "rule"
