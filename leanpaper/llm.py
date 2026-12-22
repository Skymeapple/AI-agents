"""The optional language-model backend (Claude, through the Anthropic SDK).

Everything in this package works without it.  When a credential is available
it adds three things the fixed sentence patterns cannot do:

* ``statement`` / ``tactic``: read a free-form sentence of a paper and propose
  the Lean statement or tactic it stands for;
* ``repair``: given the Lean file written for a paper and Lean's errors,
  propose corrected Lean for the failing lines (the caller recompiles and
  repeats, a bounded number of times);
* ``polish``: rewrite the generated sentences of a paper so they read better.

The model is never trusted.  Whatever Lean it proposes is compiled by Lean
before any line is marked verified, and a polished sentence is discarded
unless it contains exactly the formulas and code the original did.  Blocks it
touched are labelled ``llm``.

The model defaults to ``claude-opus-5-5`` and can be changed with
``LEANPAPER_MODEL``.  Requests opt in to server-side refusal fallbacks; set
``LEANPAPER_NO_FALLBACK=1`` to turn that off.
"""

from __future__ import annotations

import json
import os
import re
from collections import Counter

from .ir import Paper

MODEL = os.environ.get("LEANPAPER_MODEL", "claude-opus-5-5")
FALLBACK_BETA = "server-side-fallback-2026-07-01"

SYSTEM = """You translate between mathematical prose and Lean 4.

You are given Lean 4 source and sentences from a paper. Write Lean 4 that the \
Lean compiler will accept: it is compiled immediately and your output is discarded \
if it fails, so prefer simple, robust tactics (omega, simp, decide, rfl, exact, \
constructor, induction ... with, cases, rw) and only lemmas you are sure exist. \
The Lean must say what the sentence says, not merely something provable: do not \
weaken a statement to make it easier, and do not use sorry. Use core Lean 4 only \
unless the source already imports another library."""

_STATEMENT = {
    "type": "object",
    "properties": {
        "formalizable": {"type": "boolean"},
        "binders": {"type": "string",
                    "description": "Lean binders, e.g. \"(n : Nat) (h : 0 < n)\"; empty if none"},
        "conclusion": {"type": "string", "description": "The Lean proposition after the colon"},
    },
    "required": ["formalizable", "binders", "conclusion"],
    "additionalProperties": False,
}
_TACTIC = {
    "type": "object",
    "properties": {
        "formalizable": {"type": "boolean"},
        "tactic": {"type": "string", "description": "One Lean 4 tactic, without indentation"},
    },
    "required": ["formalizable", "tactic"],
    "additionalProperties": False,
}
_REPAIR = {
    "type": "object",
    "properties": {
        "fixes": {"type": "array", "items": {
            "type": "object",
            "properties": {"id": {"type": "string"}, "lean": {"type": "string"}},
            "required": ["id", "lean"], "additionalProperties": False}},
    },
    "required": ["fixes"],
    "additionalProperties": False,
}
_POLISH = {
    "type": "object",
    "properties": {
        "sentences": {"type": "array", "items": {
            "type": "object",
            "properties": {"id": {"type": "string"}, "text": {"type": "string"}},
            "required": ["id", "text"], "additionalProperties": False}},
    },
    "required": ["sentences"],
    "additionalProperties": False,
}


def available() -> bool:
    """True when the SDK is installed and some credential is configured."""
    try:
        import anthropic  # noqa: F401
    except ImportError:
        return False
    return bool(os.environ.get("ANTHROPIC_API_KEY") or os.environ.get("ANTHROPIC_AUTH_TOKEN")
                or os.environ.get("ANTHROPIC_PROFILE"))


class ClaudeBackend:
    """Calls Claude with a JSON schema and returns the parsed object, or ``None``."""

    def __init__(self, client=None, model: str = MODEL, effort: str = "medium"):
        if client is None:
            import anthropic
            client = anthropic.Anthropic()
        self.client = client
        self.model = model
        self.effort = effort
        self.calls = 0
        self.last_error: str | None = None

    def _ask(self, prompt: str, schema: dict) -> dict | None:
        self.calls += 1
        kwargs = dict(
            model=self.model,
            max_tokens=16000,
            system=SYSTEM,
            messages=[{"role": "user", "content": prompt}],
            output_config={"effort": self.effort,
                           "format": {"type": "json_schema", "schema": schema}},
        )
        if not os.environ.get("LEANPAPER_NO_FALLBACK"):
            kwargs.update(betas=[FALLBACK_BETA], fallbacks="default")
        try:
            response = self.client.beta.messages.create(**kwargs)
        except Exception as e:  # network, auth, rate limit: degrade to "no answer"
            self.last_error = f"{type(e).__name__}: {e}"
            return None
        if getattr(response, "stop_reason", None) in ("refusal", "max_tokens"):
            self.last_error = f"model stopped: {response.stop_reason}"
            return None
        text = next((b.text for b in response.content if getattr(b, "type", "") == "text"), None)
        if not text:
            return None
        try:
            return json.loads(text)
        except ValueError:
            self.last_error = "model returned invalid JSON"
            return None

    def statement(self, text: str, context: str) -> tuple[str, str] | None:
        out = self._ask(
            "Lean source so far:\n```lean\n" + context + "\n```\n\n"
            "Formalise this statement from the paper as Lean binders and a conclusion "
            "(it will be written as `theorem name <binders> : <conclusion>`). If it is not "
            "a precise mathematical statement, set formalizable to false.\n\n" + text, _STATEMENT)
        if not out or not out.get("formalizable") or not out.get("conclusion", "").strip():
            return None
        return out.get("binders", "").strip(), out["conclusion"].strip()

    def tactic(self, text: str, context: str) -> str | None:
        out = self._ask(
            "Lean proof so far:\n```lean\n" + context + "\n```\n\n"
            "Give the single Lean 4 tactic that carries out this proof step from the paper. "
            "If the sentence is commentary and not a proof step, set formalizable to false.\n\n"
            + text, _TACTIC)
        if not out or not out.get("formalizable"):
            return None
        tactic = out.get("tactic", "").strip()
        return tactic if tactic and not re.match(r"sorry\b", tactic) else None

    def repair(self, paper: Paper, draft, doc) -> dict | None:
        """Corrected Lean for the paper blocks whose code Lean rejected."""
        errors = [m for m in doc.messages if m["severity"] == "error"]
        lines = draft.lean.split("\n")
        starts, pos = [], 0
        for ln in lines:
            starts.append(pos)
            pos += len(ln) + 1
        at_line = {}
        for block_id, offset in draft.anchors.items():
            line = max(i for i, s in enumerate(starts) if s <= offset)
            at_line[line] = block_id
        listing = "\n".join(
            f"{i + 1:4d} [{at_line.get(i, ''):>6}] {ln}" for i, ln in enumerate(lines))
        sentences = "\n".join(f"{b.id}: {b.text}" for b in paper.blocks
                              if b.kind in ("statement", "step"))
        report = "\n".join(
            f"line {draft.lean.count(chr(10), 0, m['start']) + 1}: {m['text']}" for m in errors[:12])
        out = self._ask(
            "This Lean file was written from a paper, one line per sentence. The id in "
            "brackets says which sentence a line came from.\n\n```\n" + listing + "\n```\n\n"
            "The paper's sentences:\n" + sentences + "\n\nLean reports:\n" + report + "\n\n"
            "Return corrected Lean for the sentences that need it. For a proof step give one "
            "tactic. For a statement give `<binders> : <conclusion>`. Keep each fix faithful "
            "to its sentence.", _REPAIR)
        if not out:
            return None
        kinds = {b.id: b.kind for b in paper.blocks}
        fixes: dict = {}
        for f in out.get("fixes", []):
            lean = f.get("lean", "").strip()
            if not lean or f.get("id") not in kinds:
                continue
            if kinds[f["id"]] == "statement":
                binders, sep, concl = lean.rpartition(" : ") if lean.startswith("(") else ("", ":", lean)
                if lean.startswith("(") and sep:
                    fixes[f["id"]] = (binders.strip(), concl.strip())
                else:
                    fixes[f["id"]] = ("", lean.lstrip(": ").strip())
            elif kinds[f["id"]] == "step":
                fixes[f["id"]] = lean
        return fixes or None

    def polish(self, paper: Paper) -> int:
        """Reword generated sentences; returns how many rewrites were accepted."""
        targets = [b for b in paper.blocks if b.kind in ("statement", "step") and b.provenance == "rule"]
        if not targets:
            return 0
        out = self._ask(
            "Rewrite each sentence of this machine-written proof so it reads like a careful "
            "mathematics paper. Keep every $...$ formula and every `code` span exactly as it "
            "is, character for character, and do not add or remove any. Return every id.\n\n"
            + json.dumps([{"id": b.id, "text": b.text} for b in targets], ensure_ascii=False),
            _POLISH)
        if not out:
            return 0
        by_id = {b.id: b for b in targets}
        accepted = 0
        for s in out.get("sentences", []):
            b = by_id.get(s.get("id"))
            text = " ".join(s.get("text", "").split())
            if b is None or not text or text == b.text:
                continue
            if _spans(text) != _spans(b.text):
                continue  # a formula or a citation changed: keep the checked wording
            b.text, b.provenance = text, "llm"
            accepted += 1
        return accepted


def _spans(text: str) -> Counter:
    return Counter(re.findall(r"\$[^$]+\$|``\s?.+?\s?``|`[^`]+`", text))


def default_backend():
    """A backend if one can be built here, else ``None`` (rules only)."""
    return ClaudeBackend() if available() else None
