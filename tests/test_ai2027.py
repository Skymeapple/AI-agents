"""Offline checks on the 2027 AI forecast study in ai2027/."""
import json
import re
import sys
from pathlib import Path

import numpy as np
import pytest
import yaml

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from ai2027 import figures, forecast  # noqa: E402

DATA = ROOT / "ai2027" / "data"
REPORT = (ROOT / "ai2027" / "REPORT.md").read_text()
GRADES = {"observed", "sourced", "assumed"}


@pytest.fixture(scope="module")
def study():
    return yaml.safe_load((DATA / "forecasts.yaml").read_text())


@pytest.fixture(scope="module")
def evidence():
    return yaml.safe_load((DATA / "evidence.yaml").read_text())


@pytest.fixture(scope="module")
def results():
    return json.loads((DATA / "results.json").read_text())


def test_every_figure_has_a_source(study, evidence):
    blocks = [x["source"] for part in study.values() for x in part] + [x["source"] for x in evidence]
    for s in blocks:
        assert s["grade"] in GRADES and s["detail"]
        if s["grade"] != "assumed":
            assert s["reference"].startswith("http")


def test_forecasts_are_resolvable_and_marked_as_judgement(study):
    ids = [f["id"] for f in study["forecasts"]]
    assert len(ids) == len(set(ids)) and 30 <= len(ids) <= 40
    for f in study["forecasts"]:
        assert 0 < f["probability"] < 1 and f["source"]["grade"] == "assumed"
        assert f["resolves_by"] and f["watch"] and f["outcome"] in ("open", "yes", "no", "unresolved")
    assert sum(s["probability"] for s in study["scenarios"]) == pytest.approx(1)


def test_speed_ratings_point_at_evidence(study, evidence):
    known = {e["id"] for e in evidence}
    for row in study["speed"]:
        assert set(row["basis"]) <= known, row["unit"]
        for dim in ("capability", "adoption", "investment", "outcome"):
            assert row[dim] in {"加速", "上升", "放缓", "持平", "回落", "无数据", "—"}


def test_report_cites_only_recorded_sources(study, evidence):
    known = {e["source"]["reference"] for e in evidence} | {p["source"]["reference"] for p in study["past"]}
    cited = set(re.findall(r"\]\((https?://[^)\s]+)\)", REPORT))
    assert cited and cited <= known


def test_report_shows_every_forecast_with_its_probability(study):
    for f in study["forecasts"]:
        row = next(r for r in REPORT.splitlines() if r.startswith(f"| {f['id']} |"))
        assert f["statement"] in row and f"| {f['probability']:.0%} |" in row


def test_report_headline_numbers_match_results(results):
    summary = REPORT.split("## 一、")[0]
    low, mid, high = results["disciplines"]["all_fields_2027"]
    assert f"{mid}%（{low}%–{high}%）" in summary
    c, u, p = results["capability"], results["adoption"]["us_end_2027"], results["productivity"]
    assert f"{c['p50']:.0f}（{c['p10']:.0f}–{c['p90']:.0f}）" in summary
    assert f"{u['p50']}%（{u['p10']}%–{u['p90']}%）" in summary
    assert f"{p['p50']} 个百分点（{p['p10']}–{p['p90']}）" in summary
    assert f"约 {c['year_end']['2026']['lag_months']} 个月" in summary


def test_results_file_is_what_the_script_produces(results):
    assert forecast.forecast_disciplines() == results["disciplines"]
    assert forecast.forecast_capability() == results["capability"]
    assert forecast.forecast_adoption() == results["adoption"]
    assert forecast.simulate_productivity() == results["productivity"]
    assert forecast.score_past() == results["past_forecasts"]


def test_quantiles_are_ordered(results):
    parts = [*results["disciplines"]["fields"].values(), results["capability"],
             results["adoption"]["us_end_2027"], results["productivity"]]
    assert all(p["p10"] < p["p50"] < p["p90"] for p in parts)


def test_backtest_never_sees_the_year_it_predicts():
    series = {"x": {2018: 1.0, 2019: 2.0, 2020: 3.0, 2021: 4.0, 2022: 5.0}}
    changed = {"x": {**series["x"], 2022: 50.0}}
    before = {r["target"]: r for r in forecast.backtest(series)}
    after = {r["target"]: r for r in forecast.backtest(changed)}
    assert before[2021] == after[2021]
    # The 2022 forecast is the same either way; only the error moves, by the change in the outcome.
    assert after[2022]["same_step"] - before[2022]["same_step"] == pytest.approx(np.log(10))


def test_rule_choice_ignores_the_held_out_year():
    rows = [{"target": 2025, **{k: 0.5 for k in forecast.RULES}, "same_growth": 0.1},
            {"target": 2026, **{k: 0.0 for k in forecast.RULES}, "same_growth": 9.0}]
    assert forecast.choose(rows, before=2026) == "same_growth"


def test_figures_are_current(results, tmp_path, monkeypatch):
    monkeypatch.setattr(figures, "HERE", tmp_path)
    for draw in (figures.disciplines, figures.sectors, figures.capability, figures.adoption):
        draw(results)
        name = f"{draw.__name__}.svg"
        assert (tmp_path / "figures" / name).read_text() == (ROOT / "ai2027" / "figures" / name).read_text()


def test_revised_probabilities_show_old_value_reason_and_evidence(study, evidence):
    known = {e["id"] for e in evidence}
    section = REPORT.split("## 12 月刷新")[1].split("\n## ")[0]
    revised = [f for f in study["forecasts"] if "revision" in f]
    assert revised and f"改了 {len(revised)} 条" in section
    for f in revised:
        r = f["revision"]
        assert r["previous_probability"] != f["probability"] and r["reason"]
        assert r["evidence"] and set(r["evidence"]) <= known
        row = next(line for line in section.splitlines() if f"（{f['id']}） |" in line)
        assert f"| {r['previous_probability']:.0%} | {f['probability']:.0%} |" in row
    assert sum(s["revision"]["previous_probability"] for s in study["scenarios"]) == pytest.approx(1)
    for s in study["scenarios"]:
        r = s["revision"]
        assert f"| {s['name']} | {r['previous_probability']:.0%} | {s['probability']:.0%} |" in section
