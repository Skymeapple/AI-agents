"""Weight sensitivity of the ranking."""

import datetime as dt
from pathlib import Path

import numpy as np
import pytest

from sciscout.pipeline import Pipeline
from sciscout.provenance import Estimate, assumed
from sciscout.scoring.importance import Assessment, Weights
from sciscout.scoring.sensitivity import _matrices, _priorities, weight_sensitivity
from sciscout.sources.local import LocalCorpus

IMPORTANCE = ("impact", "momentum", "breadth", "evidence", "foundationality")
URGENCY = ("competition", "acceleration", "industry_entry")


def assessment(track_id, importance, urgency):
    """An assessment with the given sub-scores, priority as Scorer.score computes it."""
    w = Weights()
    imp = dict(zip(IMPORTANCE, importance))
    urg = dict(zip(URGENCY, urgency))
    i = sum(imp[k] * v for k, v in w.importance_weights().items()) / sum(w.importance_weights().values())
    u = sum(urg[k] * v for k, v in w.urgency_weights().items()) / sum(w.urgency_weights().values())
    part = lambda k, v: Estimate(v, assumed("test value"), label=k)  # noqa: E731
    return Assessment(
        track_id=track_id,
        track_name=track_id,
        importance=i,
        urgency=u,
        priority=i ** w.importance_exponent * u ** w.urgency_exponent,
        importance_parts={k: part(k, v) for k, v in imp.items()},
        urgency_parts={k: part(k, v) for k, v in urg.items()},
    )


def spread(n=6, seed=3):
    rng = np.random.default_rng(seed)
    return [
        assessment(f"t{i}", rng.uniform(0.2, 0.9, 5), rng.uniform(0.2, 0.9, 3))
        for i in range(n)
    ]


def test_recombining_sub_scores_reproduces_the_scorer_on_the_demo_corpus():
    corpus = Path(__file__).resolve().parent.parent / "data" / "demo_corpus.json"
    pipeline = Pipeline(asof=dt.date(2026, 9, 18))
    tracks = pipeline.tracks_from_works(LocalCorpus(corpus).harvest().works)
    assessments = [r.assessment for r in pipeline.analyse(tracks, simulate=False)]
    assert len(assessments) == 16
    w = pipeline.weights
    _, _, imp, urg = _matrices(assessments, w)
    recombined = _priorities(
        imp, urg,
        np.array([list(w.importance_weights().values())]),
        np.array([list(w.urgency_weights().values())]),
        np.array([w.importance_exponent]), np.array([w.urgency_exponent]),
    )[0]
    assert recombined == pytest.approx([a.priority for a in assessments], abs=1e-12)


def test_a_track_ahead_on_every_sub_score_is_first_under_any_weights():
    leader = assessment("leader", [0.95] * 5, [0.95] * 3)
    report = weight_sensitivity([leader] + spread(), draws=200, concentration=1.0)
    first = report.tracks[0]
    assert first.track_id == "leader"
    assert first.rank == 1 and first.rank_range == (1, 1) and first.top_share == 1.0


def test_weights_held_almost_fixed_leave_the_order_alone():
    report = weight_sensitivity(spread(), draws=200, concentration=1e7)
    assert report.tau_median == pytest.approx(1.0)
    assert report.same_top_share == 1.0
    assert all(t.rank_range == (t.rank, t.rank) for t in report.tracks)


def test_looser_weights_move_the_order_more():
    tight = weight_sensitivity(spread(12), draws=400, concentration=500)
    loose = weight_sensitivity(spread(12), draws=400, concentration=5)
    assert loose.tau_median < tight.tau_median


def test_a_weight_on_a_sub_score_every_track_shares_moves_nothing():
    # With urgency the same for every track, priority orders as importance does.
    # Breadth is also shared, so rescaling it shifts every importance by the
    # same affine map and cannot reorder them.
    rng = np.random.default_rng(5)
    tracks = []
    for i in range(6):
        importance = rng.uniform(0.2, 0.9, 5)
        importance[IMPORTANCE.index("breadth")] = 0.5
        tracks.append(assessment(f"t{i}", importance, [0.5, 0.5, 0.5]))
    report = weight_sensitivity(tracks, draws=50)
    breadth = next(e for e in report.effects if e.weight == "breadth")
    assert breadth.moved_low == breadth.moved_high == 0
    assert breadth.tau_low == breadth.tau_high == 1.0
    for name in URGENCY:
        effect = next(e for e in report.effects if e.weight == name)
        assert effect.moved_low == effect.moved_high == 0
    assert [e.tau_worst for e in report.effects] == sorted(e.tau_worst for e in report.effects)


def test_weight_sensitivity_is_reproducible_and_validates_its_inputs():
    tracks = spread()
    first = weight_sensitivity(tracks, draws=100, seed=9)
    again = weight_sensitivity(tracks, draws=100, seed=9)
    assert [t.rank_range for t in first.tracks] == [t.rank_range for t in again.tracks]
    assert first.tau_median == again.tau_median
    with pytest.raises(ValueError, match="noise"):
        weight_sensitivity(tracks, draws=5)
    with pytest.raises(ValueError, match="concentration"):
        weight_sensitivity(tracks, concentration=0)
