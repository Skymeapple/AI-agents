"""The viewer's API returns linked, verified results; the export stands alone."""

import json
import threading
import urllib.request

import pytest

from leanpaper.core import lean_to_paper, payload
from leanpaper.server import export_html, make_server

from leanpaper_support import EXAMPLES, RUN, example


@pytest.fixture(scope="module")
def base():
    server = make_server("127.0.0.1", 0, [EXAMPLES / "Basics.lean"], run=RUN)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    yield f"http://127.0.0.1:{server.server_address[1]}"
    server.shutdown()
    server.server_close()


def post(base, body):
    req = urllib.request.Request(base + "/api/convert", data=json.dumps(body).encode(),
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req) as res:
        return json.load(res)


def test_files_and_static_page(base):
    with urllib.request.urlopen(base + "/api/files") as res:
        assert json.load(res)["files"] == [{"name": "Basics.lean", "kind": "lean"}]
    with urllib.request.urlopen(base + "/") as res:
        assert b"leanpaper" in res.read()
    with pytest.raises(urllib.error.HTTPError):
        urllib.request.urlopen(base + "/../pyproject.toml")


def test_convert_both_ways(base):
    out = post(base, {"kind": "lean", "text": example("Basics.lean")})
    assert out["summary"]["all_verified"]
    step = next(b for b in out["blocks"] if b["step"])
    info = out["steps"][step["step"]]
    assert info["before"] and "target" in info["before"][0] and step["segs"]
    back = post(base, {"kind": "md", "text": out["markdown"]})
    assert back["lean"] == example("Basics.lean")
    back = post(base, {"kind": "tex", "text": out["latex"]})
    assert back["lean"] == example("Basics.lean")


def test_payload_exposes_what_each_step_calls():
    data = payload(lean_to_paper(example("Basics.lean"), RUN))
    rewrite = next(s for s in data["steps"].values() if s["text"] == "rw [Nat.mul_add, ih]")
    assert [r["text"] for r in rewrite["rules"]] == ["Nat.mul_add", "ih"]
    assert any(r["name"] == "Nat.mul_add" and "n * (m + k)" in r["type"] for r in rewrite["refs"])


def test_export_is_self_contained():
    html = export_html(lean_to_paper(example("Basics.lean"), RUN), "Basics.lean")
    assert "window.LEANPAPER_DATA" in html and "sumTo_formula" in html
    import re
    assert not re.search(r"<script[^>]+src=|<link\b", html), "no external scripts or styles"
    assert "url(katex" not in html and "url(fonts" not in html, "fonts are inlined"
    assert "data:font/woff2;base64," in html
