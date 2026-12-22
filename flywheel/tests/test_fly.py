import datetime as dt
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))
import fly  # noqa: E402

D = dt.date(2026, 12, 4)


def q(i, tag, value=3, status="open", added="2026-12-01", done_on=None, text="question text here"):
    r = {"id": f"Q{i:03d}", "tag": tag, "value": value, "text": text, "added": added, "status": status}
    if done_on:
        r["done_on"] = done_on
    return r


def test_weights_parse_profile_and_sum_to_one():
    w = fly.weights()
    assert "ai-trajectory" in w and "math-formal" in w
    assert abs(sum(w.values()) - 1.0) < 1e-9


def test_exploit_prefers_weight_times_value():
    w = {"a": 0.5, "b": 0.1}
    qs = [q(1, "a", value=2), q(2, "b", value=5)]
    best, why = fly.pick(qs, w, on=D)
    assert best["id"] == "Q001" and why.startswith("exploit")  # 0.5*2 > 0.1*5


def test_freshness_penalises_tag_just_worked_on():
    w = {"a": 0.5, "b": 0.3}
    qs = [q(1, "a"), q(2, "b"), q(9, "a", status="done", done_on="2026-12-03")]
    best, _ = fly.pick(qs, w, on=D)
    assert best["id"] == "Q002"  # a: 0.5*3/2 = 0.75 < b: 0.9


def test_every_fifth_pick_explores_least_covered_tag():
    w = {"a": 0.9, "b": 0.1}
    done = [q(10 + i, "a", status="done", done_on="2026-12-0%d" % (i + 1)) for i in range(4)]
    qs = done + [q(1, "a", value=5), q(2, "b", value=1)]
    best, why = fly.pick(qs, w, on=D)
    assert best["id"] == "Q002" and why.startswith("explore")


def test_empty_queue():
    assert fly.pick([], {}, on=D) == (None, "queue empty")


def test_related_needs_same_tag_and_word_overlap():
    qq = q(1, "a", text="When will AI reach average scientist proficiency in chemistry?")
    fs = [{"id": "F1", "tag": "a", "claim": "AI proficiency in chemistry is below the average scientist"},
          {"id": "F2", "tag": "b", "claim": "AI proficiency in chemistry is below the average scientist"},
          {"id": "F3", "tag": "a", "claim": "Rockets cost money"}]
    assert [f["id"] for f in fly.related(qq, fs)] == ["F1"]


def test_brier():
    ps = [{"p": 0.8, "outcome": "hit"}, {"p": 0.8, "outcome": "miss"}, {"p": 0.5, "outcome": None}]
    b, n = fly.brier(ps)
    assert n == 2 and abs(b - (0.04 + 0.64) / 2) < 1e-9


def test_roundtrip_and_due(tmp_path):
    fly.save("p", [{"id": "P001", "claim": "x", "p": 0.6, "resolve_on": "2026-12-01", "outcome": None}], tmp_path)
    fly.save("f", [{"id": "F001", "tag": "a", "claim": "y", "recheck_on": "2027-01-01"}], tmp_path)
    f_due, p_due = fly.due(on=D, root=tmp_path)
    assert [p["id"] for p in p_due] == ["P001"] and f_due == []
    assert fly.next_id(fly.load("p", tmp_path), "P") == "P002"


def test_seed_files_are_valid():
    for kind in ("q", "f", "p"):
        rows = fly.load(kind)
        assert rows, kind
        assert len({r["id"] for r in rows}) == len(rows)
    tags = set(fly.weights())
    assert all(r["tag"] in tags for r in fly.load("q") + fly.load("f"))
