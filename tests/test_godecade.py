"""The Go-decade forecasts.

These pin what the report promises: no number without a source, every milestone
checkable, dates that cannot contradict each other, and published tables that
match the model.
"""

import copy
import json

import numpy as np
import pytest
import yaml

from godecade.model import (
    PACKAGE_DIR,
    backtest,
    inside_view,
    load_inputs,
    simulate,
    split_normal,
    summarise,
)
from godecade.report import README, RESULTS_DIR, build_results, render_readme, timeline_svg
from sciscout.provenance import parse_provenance

DRAWS = 8_000


@pytest.fixture(scope="module")
def inputs():
    return load_inputs()


@pytest.fixture(scope="module")
def results(inputs):
    return build_results(inputs)


def test_every_evidence_entry_is_graded_and_linked(inputs):
    seen = set()
    for group, entries in inputs.evidence.items():
        for entry in entries:
            parse_provenance(entry["source"], entry["id"])
            assert entry["source"]["reference"].startswith("http")
            assert entry["claim"].strip()
            assert entry["id"] not in seen
            seen.add(entry["id"])


def test_domains_point_at_evidence_that_exists(inputs):
    for domain in inputs.params["domains"].values():
        assert domain["evidence"]
        assert set(domain["evidence"]) <= set(inputs.evidence)


@pytest.mark.parametrize("missing", ["source", "criterion"])
def test_unsourced_or_uncheckable_inputs_are_refused(tmp_path, missing):
    params = yaml.safe_load((PACKAGE_DIR / "params.yaml").read_text(encoding="utf-8"))
    if missing == "source":
        del params["domains"]["law"]["useful"]["source"]
    else:
        params["domains"]["law"]["milestones"][0]["criterion"] = " "
    path = tmp_path / "params.yaml"
    path.write_text(yaml.safe_dump(params, allow_unicode=True), encoding="utf-8")
    with pytest.raises(ValueError):
        load_inputs(params_path=path)


def test_split_normal_hits_its_quantiles():
    z = np.random.default_rng(0).standard_normal(200_000)
    got = np.quantile(split_normal(z, 2028.0, 2030.0, 2037.0), [0.1, 0.5, 0.9])
    assert got == pytest.approx([2028.0, 2030.0, 2037.0], abs=0.1)


def test_same_seed_same_dates(inputs):
    first = simulate(inputs.params, DRAWS)
    second = simulate(inputs.params, DRAWS)
    for name, dates in first.items():
        for key, values in dates.items():
            np.testing.assert_array_equal(values, second[name][key])


def test_milestones_follow_their_anchor_and_stay_in_the_future(inputs):
    for name, dates in simulate(inputs.params, DRAWS).items():
        assert (dates["superhuman"] >= 2027).all()
        for m in inputs.params["domains"][name]["milestones"]:
            assert (dates[m["id"]] >= dates[m["after"]]).all()
            assert (dates[m["id"]] >= 2027).all()


def test_more_friction_means_later(inputs):
    slower = copy.deepcopy(inputs.params)
    slower["domains"]["law"]["friction"]["value"]["regulation"] = 3
    faster = copy.deepcopy(inputs.params)
    faster["domains"]["law"]["friction"]["value"]["regulation"] = 0
    late = summarise(simulate(slower, DRAWS)["law"]["associate"])["by"]["2035"]
    early = summarise(simulate(faster, DRAWS)["law"]["associate"])["by"]["2035"]
    assert late < early


def test_certain_never_is_never(inputs):
    params = copy.deepcopy(inputs.params)
    params["inside_view"]["sport.lines"]["p_never"]["value"] = 1.0
    assert np.isinf(inside_view(params, "sport.lines", DRAWS)).all()


def test_intervals_are_ordered_and_odds_never_fall(results):
    for row in results["milestones"]:
        f = row["forecast"]
        assert f["p10"] <= f["p50"] <= f["p90"]
        assert 0 <= f["by"]["2030"] <= f["by"]["2035"] <= f["by"]["2040"] <= 1
        assert row["criterion"].strip()


def test_inside_view_rows_keep_the_generic_model_output(inputs, results):
    revised = {r["key"] for r in results["milestones"] if "generic" in r}
    assert revised == set(inputs.params["inside_view"])


def test_backtest_reports_its_misses(inputs):
    rows = backtest(inputs.params, DRAWS)
    misses = {(r["case"], r["stage"]) for r in rows if not r["hit"]}
    # Go's lags run too fast for chess, and repricing never came there.
    assert ("chess", "adoption") in misses
    assert ("chess", "reprice") in misses


def test_published_files_match_the_model(inputs, results):
    saved = json.loads((RESULTS_DIR / "results.json").read_text(encoding="utf-8"))
    assert [r["key"] for r in saved["milestones"]] == [r["key"] for r in results["milestones"]]
    for old, new in zip(saved["milestones"], results["milestones"]):
        assert old["forecast"]["by"] == pytest.approx(new["forecast"]["by"], abs=0.01)
    text = README.read_text(encoding="utf-8")
    assert render_readme(text, saved, inputs) == text
    assert (RESULTS_DIR / "timeline.svg").read_text(encoding="utf-8") == timeline_svg(saved)
