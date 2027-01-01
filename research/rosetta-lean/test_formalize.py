"""Tests for formalize.py. The model is a stub: these check the control flow
around it and the use of the real Lean program, not how well Claude rewrites.

Run after `lake build rosetta`: python -m pytest research/rosetta-lean -q
"""

import json
import re
import sys
from pathlib import Path
from types import SimpleNamespace as NS

import pytest

sys.path.insert(0, str(Path(__file__).parent))
import formalize as f  # noqa: E402

pytestmark = pytest.mark.skipif(not f.BINARY.exists(), reason="run `lake build rosetta` first")

GOOD = "对任意 x0 ， 如果 ( x0 满足 P0 ) 那么 ( x0 满足 P1 )"
NAMES = {"P0": "是人", "P1": "会死"}


def proposal(*sentences, names=NAMES, problem=""):
    return {"names": [{"symbol": s, "meaning": m} for s, m in names.items()],
            "readings": [{"controlled": s, "explanation": ""} for s in sentences],
            "problem": problem}


class Stub:
    """Replays answers and records requests."""

    def __init__(self, *answers, stop="end_turn"):
        self.answers, self.stop, self.requests = list(answers), stop, []
        self.beta = NS(messages=self)

    def create(self, **request):
        self.requests.append({**request, "messages": list(request["messages"])})
        text = json.dumps(self.answers.pop(0), ensure_ascii=False)
        return NS(stop_reason=self.stop,
                  content=[NS(type="thinking", thinking=""), NS(type="text", text=text)])


def test_every_example_in_the_prompt_is_accepted_by_lean():
    blocks = re.findall(r"<example>\n(.*?)\n(.*?)\n</example>", f.SYSTEM)
    assert len(blocks) == 4
    for _, sentence in blocks:
        assert f.read_controlled(sentence)["zh"] == sentence


def test_accepts_and_back_translates_without_showing_the_original():
    stub = Stub(proposal(GOOD), {"sentences": ["人都会死"]})
    result = f.formalize("凡人皆有一死", stub, "m")
    assert result.attempts == 1
    assert result.readings[0].back == "人都会死"
    assert result.readings[0].forms["lean"].startswith("( ∀ x0 :Nat,")
    assert "凡人皆有一死" not in json.dumps(stub.requests[1]["messages"], ensure_ascii=False)


def test_rejected_sentence_is_sent_back_and_corrected():
    stub = Stub(proposal("所有人都会死"), proposal(GOOD), {"sentences": ["人都会死"]})
    result = f.formalize("凡人皆有一死", stub, "m")
    assert result.attempts == 2
    assert "所有人都会死" in stub.requests[1]["messages"][-1]["content"]
    # history is only ever appended to
    assert stub.requests[1]["messages"][:1] == stub.requests[0]["messages"]


def test_never_returns_an_unchecked_sentence():
    with pytest.raises(f.FormalizeError, match="still rejected"):
        f.formalize("t", Stub(*[proposal(GOOD, "乱写")] * f.ATTEMPTS), "m")


def test_symbols_must_be_explained():
    _, faults = f.review(proposal(GOOD, names={"P0": "是人"}))
    assert len(faults) == 1 and "P1" in faults[0]
    assert f.unexplained("( x1 满足 P0 )", {"P0": "是人"}) == ["x1"]


def test_same_formula_written_twice_is_one_reading():
    readings, faults = f.review(proposal(GOOD, GOOD.replace("对任意 x0 ，", "对任意  x0 ， (") + " )"))
    assert len(readings) == 1 and not faults


def test_inexpressible_text_gives_no_reading_and_no_second_request():
    stub = Stub(proposal(names={}, problem="缺少二元关系"))
    result = f.formalize("每个人都爱着某个人", stub, "m")
    assert result.readings == [] and result.problem and len(stub.requests) == 1


def test_empty_answer_is_a_fault():
    assert f.review(proposal())[1]


@pytest.mark.parametrize("stop", ["refusal", "max_tokens", "schema_enforcement_failed"])
def test_unusable_stop_reasons_are_errors(stop):
    with pytest.raises(f.FormalizeError, match=stop):
        f.formalize("t", Stub(proposal(GOOD), stop=stop), "m")
