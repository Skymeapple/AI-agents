"""How much the ranking depends on the weights.

Every weight in :class:`~sciscout.scoring.importance.Weights` is a judgement
call, graded ``assumed``. Rank sets (``rank --resamples``) measure how much the
order depends on which works happen to be in the corpus; they hold the weights
fixed. This module asks the other question: if the weights were somewhat
different, would the order be?

Weights only enter when sub-scores are combined, so each track is scored once
and every weight draw just recombines its sub-scores. That keeps thousands of
draws cheap.

Two analyses:

* **Random perturbation.** Each axis's weights, and the pair of priority
  exponents, are drawn from a Dirichlet distribution centred on the current
  values. ``concentration`` sets how far they stray: for a weight ``w`` the
  standard deviation is ``sqrt(w (1 - w) / (concentration + 1))``, so at the
  default of 50 a weight of 0.30 moves by about 0.06 either way. How far real
  disagreement about the weights runs is itself an assumption, and the report
  says so.
* **One weight at a time.** Each weight is scaled by 0.5 and by 1.5, the other
  weights on its axis keep their share of the rest, and the order is compared
  with the original. This shows which weight the ranking leans on.

Both compare orders with Kendall's tau: 1 means the order is unchanged, 0 that
it is unrelated, -1 that it is reversed.
"""

from __future__ import annotations

from dataclasses import dataclass, field, replace

import numpy as np

from .importance import Assessment, Weights

_EXPONENTS = ("importance_exponent", "urgency_exponent")


@dataclass
class TrackSensitivity:
    """How one track's rank moves when the weights move."""

    track_id: str
    track_name: str
    rank: int
    rank_range: tuple[int, int]
    top_share: float


@dataclass
class WeightEffect:
    """How the order moves when one weight is scaled down and up."""

    weight: str
    value: float
    tau_low: float
    tau_high: float
    moved_low: int
    moved_high: int

    @property
    def tau_worst(self) -> float:
        return min(self.tau_low, self.tau_high)


@dataclass
class SensitivityReport:
    draws: int
    concentration: float
    top: int
    coverage: float
    tracks: list[TrackSensitivity]
    tau_median: float
    tau_low: float
    same_top_share: float
    effects: list[WeightEffect] = field(default_factory=list)


def _axes(weights: Weights) -> list[tuple[str, ...]]:
    return [
        tuple(weights.importance_weights()),
        tuple(weights.urgency_weights()),
        _EXPONENTS,
    ]


def _matrices(assessments: list[Assessment], weights: Weights):
    imp_keys = tuple(weights.importance_weights())
    urg_keys = tuple(weights.urgency_weights())
    imp = np.array([[a.importance_parts[k].value for k in imp_keys] for a in assessments])
    urg = np.array([[a.urgency_parts[k].value for k in urg_keys] for a in assessments])
    return imp_keys, urg_keys, imp, urg


def _priorities(imp, urg, w_imp, w_urg, e_imp, e_urg) -> np.ndarray:
    """Priority of every track under each row of weights: shape (draws, tracks).

    Same arithmetic as :meth:`Scorer.score`: each axis is a weighted mean of its
    sub-scores, and priority is ``importance ** e_imp * urgency ** e_urg``.
    """
    importance = (w_imp @ imp.T) / w_imp.sum(axis=1, keepdims=True)
    urgency = (w_urg @ urg.T) / w_urg.sum(axis=1, keepdims=True)
    return importance ** e_imp[:, None] * urgency ** e_urg[:, None]


def _ranks(priorities: np.ndarray, ids: list[str]) -> np.ndarray:
    """Rank 1 = highest priority; ties broken by track id so the order is fixed."""
    tiebreak = np.argsort(np.argsort(np.array(ids)))
    out = np.empty(priorities.shape, dtype=int)
    for row, values in enumerate(priorities):
        order = np.lexsort((tiebreak, -values))
        out[row, order] = np.arange(1, len(values) + 1)
    return out


def _kendall_tau(a: np.ndarray, b: np.ndarray) -> float:
    """Kendall's tau between two rankings of the same items, without ties."""
    n = len(a)
    if n < 2:
        return 1.0
    sa = np.sign(a[:, None] - a[None, :])
    sb = np.sign(b[:, None] - b[None, :])
    return float((sa * sb).sum() / (n * (n - 1)))


def weight_sensitivity(
    assessments: list[Assessment],
    weights: Weights | None = None,
    draws: int = 1000,
    concentration: float = 50.0,
    top: int = 5,
    seed: int = 20260918,
    coverage: float = 0.90,
) -> SensitivityReport:
    """Measure how the ranking of ``assessments`` moves with the weights.

    ``assessments`` must have been scored with ``weights`` (the default
    :class:`Weights` if omitted); their sub-scores are reused as they are.
    """
    weights = weights or Weights()
    if draws < 20:
        raise ValueError("fewer than 20 weight draws gives ranges that are noise")
    if concentration <= 0:
        raise ValueError(f"concentration must be positive, got {concentration}")
    if not 0.0 < coverage < 1.0:
        raise ValueError(f"coverage must be between 0 and 1, got {coverage}")
    n = len(assessments)
    top = max(1, min(top, n))
    ids = [a.track_id for a in assessments]
    imp_keys, urg_keys, imp, urg = _matrices(assessments, weights)

    def vector(keys) -> np.ndarray:
        return np.array([getattr(weights, k) for k in keys], dtype=float)

    base = _priorities(
        imp, urg, vector(imp_keys)[None], vector(urg_keys)[None],
        np.array([weights.importance_exponent]), np.array([weights.urgency_exponent]),
    )
    base_rank = _ranks(base, ids)[0]

    rng = np.random.default_rng(seed)

    def dirichlet(keys) -> np.ndarray:
        centre = vector(keys)
        centre = centre / centre.sum()
        return rng.dirichlet(concentration * np.maximum(centre, 1e-9), size=draws)

    exponents = dirichlet(_EXPONENTS) * (
        weights.importance_exponent + weights.urgency_exponent
    )
    drawn = _priorities(
        imp, urg, dirichlet(imp_keys), dirichlet(urg_keys), exponents[:, 0], exponents[:, 1]
    )
    ranks = _ranks(drawn, ids)

    tail = (1.0 - coverage) / 2.0
    tracks = []
    for i, a in enumerate(assessments):
        low, high = np.quantile(ranks[:, i], [tail, 1.0 - tail], method="inverted_cdf")
        tracks.append(
            TrackSensitivity(
                track_id=a.track_id,
                track_name=a.track_name,
                rank=int(base_rank[i]),
                rank_range=(int(low), int(high)),
                top_share=float((ranks[:, i] <= top).mean()),
            )
        )
    tracks.sort(key=lambda t: t.rank)

    taus = np.array([_kendall_tau(base_rank, r) for r in ranks])
    base_top = base_rank <= top
    same_top = float(((ranks <= top) == base_top).all(axis=1).mean())

    effects = []
    for keys in _axes(weights):
        for key in keys:
            value = getattr(weights, key)
            result = []
            for factor in (0.5, 1.5):
                result.append(_one_weight(weights, keys, key, factor, imp, urg, ids, base_rank))
            effects.append(
                WeightEffect(
                    weight=key,
                    value=value,
                    tau_low=result[0][0],
                    tau_high=result[1][0],
                    moved_low=result[0][1],
                    moved_high=result[1][1],
                )
            )
    effects.sort(key=lambda e: e.tau_worst)

    return SensitivityReport(
        draws=draws,
        concentration=concentration,
        top=top,
        coverage=coverage,
        tracks=tracks,
        tau_median=float(np.median(taus)),
        tau_low=float(np.quantile(taus, tail)),
        same_top_share=same_top,
        effects=effects,
    )


def _one_weight(weights, keys, key, factor, imp, urg, ids, base_rank):
    """Scale one weight, keep the others' shares of the rest; return (tau, tracks moved)."""
    total = sum(getattr(weights, k) for k in keys)
    old = getattr(weights, key)
    new = min(old * factor, total)
    others = total - old
    changes = {key: new}
    for k in keys:
        if k != key:
            share = getattr(weights, k) / others if others else 0.0
            changes[k] = share * (total - new)
    w = replace(weights, **changes)
    p = _priorities(
        imp, urg,
        np.array([list(w.importance_weights().values())]),
        np.array([list(w.urgency_weights().values())]),
        np.array([w.importance_exponent]), np.array([w.urgency_exponent]),
    )
    r = _ranks(p, ids)[0]
    return _kendall_tau(base_rank, r), int((r != base_rank).sum())

