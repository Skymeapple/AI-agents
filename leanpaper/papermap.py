"""The machine-readable footer a generated paper carries.

A paper written by this tool ends with one comment holding the Lean source it
was generated from and a fingerprint of every sentence.  That is what lets an
edited paper be turned back into Lean precisely: sentences whose fingerprint
is unchanged keep their original Lean code, and only what the author touched
has to be re-derived.  The footer is compressed and base64-encoded so that
nothing in the Lean source can end the comment early.
"""

from __future__ import annotations

import base64
import hashlib
import json
import re
import zlib

from .ir import Paper

MARK = "leanpaper-map:"


def fingerprint(text: str) -> str:
    return hashlib.sha256(re.sub(r"\s+", " ", text).strip().encode()).hexdigest()[:12]


def encode(paper: Paper) -> str:
    data = {"lean": paper.lean,
            "blocks": {b.id: fingerprint(b.text) for b in paper.blocks}}
    return base64.b64encode(zlib.compress(json.dumps(data).encode(), 9)).decode()


def decode(payload: str) -> dict | None:
    try:
        return json.loads(zlib.decompress(base64.b64decode(payload.strip())))
    except Exception:
        return None


def find(text: str) -> dict | None:
    m = re.search(re.escape(MARK) + r"\s*([A-Za-z0-9+/=]+)", text)
    return decode(m.group(1)) if m else None
