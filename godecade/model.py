"""Turn the Go decade into dated forecasts for other fields.

The structure is deliberately small:

* each field has two capability dates: ``useful`` (AI does routine work at an
  ordinary professional's level) and ``superhuman`` (AI beats top experts on the
  core task in a public test);
* each milestone follows an anchor -- one of those dates, or an earlier
  milestone -- after a lag;
* the lag is the one observed in Go and the comparison cases, stretched by the
  field's friction relative to Go;
* each milestone also has a chance of never happening for structural reasons.

All inputs live in ``params.yaml`` and ``evidence.yaml`` with a provenance
grade. Most are judgements; :func:`sensitivity` shows what they do to the dates.
"""

from __future__ import annotations

import copy
from dataclasses import dataclass
from pathlib import Path

import numpy as np
import yaml

from sciscout.provenance import Estimate, ProvenanceLedger, parse_provenance

PACKAGE_DIR = Path(__file__).resolve().parent
RESULTS_DIR = PACKAGE_DIR / "results"
CAPABILITIES = ("useful", "superhuman")


@dataclass
class Inputs:
    """Parsed parameters, evidence, and the ledger of every graded number."""

    params: dict
    evidence: dict
    ledger: ProvenanceLedger


def load_inputs(
    params_path: Path = PACKAGE_DIR / "params.yaml",
    evidence_path: Path = PACKAGE_DIR / "evidence.yaml",
) -> Inputs:
    """Read both files, refusing any number that lacks a provenance block."""
    params = yaml.safe_load(params_path.read_text(encoding="utf-8"))
    evidence = yaml.safe_load(evidence_path.read_text(encoding="utf-8"))
    ledger = ProvenanceLedger()

    def record(node: dict, context: str) -> None:
        value = node["value"]
        provenance = parse_provenance(node.get("source"), context)
        ledger.record(Estimate(value, provenance, label=context))

    record(params["model"]["forecast_start"], "model.forecast_start")
    record(params["model"]["shared_progress_correlation"], "model.correlation")
    for name, node in params["friction_weights"].items():
        record(node, f"friction_weights.{name}")
    for group in ("go", "pooled"):
        for stage, node in params["stage_lags"][group].items():
            record(node, f"stage_lags.{group}.{stage}")
    for section in ("domains", "backtests"):
        for name, field in params[section].items():
            record(field["friction"], f"{section}.{name}.friction")
    for name, domain in params["domains"].items():
        for capability in CAPABILITIES:
            record(domain[capability], f"domains.{name}.{capability}")
        for milestone in domain["milestones"]:
            context = f"domains.{name}.{milestone['id']}"
            record(milestone["p_never"], f"{context}.p_never")
            if not str(milestone.get("criterion", "")).strip():
                raise ValueError(f"{context}: a milestone needs a criterion")
    for key, node in params["inside_view"].items():
        record(node, f"inside_view.{key}")
        record(node["p_never"], f"inside_view.{key}.p_never")
    for name, case in params["backtests"].items():
        for stage, node in case["observed"].items():
            record(node, f"backtests.{name}.observed.{stage}")
    return Inputs(params, evidence, ledger)


def split_normal(z: np.ndarray, p10: float, p50: float, p90: float) -> np.ndarray:
    """Map standard normals onto a distribution with the three given quantiles."""
    if not p10 <= p50 <= p90:
        raise ValueError(f"quantiles out of order: {p10}, {p50}, {p90}")
    z90 = 1.2815515655446004
    scale = np.where(z < 0, (p50 - p10) / z90, (p90 - p50) / z90)
    return p50 + z * scale


def friction_factor(
    scores: dict[str, float], weights: dict[str, dict], scale: np.ndarray | float = 1.0
) -> np.ndarray | float:
    """How many times longer than Go a change takes. Go scores 0 on everything."""
    total = sum(weights[name]["value"] * score for name, score in scores.items())
    return 1.0 + scale * total


def _lag(rng: np.random.Generator, quantiles: list[float], draws: int) -> np.ndarray:
    return np.maximum(split_normal(rng.standard_normal(draws), *quantiles), 0.0)


def simulate_domain(
    params: dict, name: str, shared: np.ndarray, seed: int, lag_group: str = "pooled"
) -> dict[str, np.ndarray]:
    """Sampled dates for one field. ``inf`` marks a milestone that never comes.

    Every listed milestone is still open at the start date, so draws that put one
    in the past contradict what we can see and are discarded.
    """
    domain = params["domains"][name]
    index = list(params["domains"]).index(name)
    rng = np.random.default_rng([seed, index])
    draws = shared.size
    start = params["model"]["forecast_start"]["value"]
    rho = params["model"]["shared_progress_correlation"]["value"]
    z = np.sqrt(rho) * shared + np.sqrt(1 - rho) * rng.standard_normal(draws)

    dates = {c: split_normal(z, *domain[c]["value"]) for c in CAPABILITIES}
    # Useful-level ability cannot arrive after superhuman ability.
    dates["useful"] = np.minimum(dates["useful"], dates["superhuman"])
    # The weights are uncertain by roughly half in either direction.
    weight_scale = np.exp(rng.normal(0.0, 0.35, draws))
    friction = friction_factor(
        domain["friction"]["value"], params["friction_weights"], weight_scale
    )
    keep = np.ones(draws, dtype=bool)
    if domain.get("superhuman_open", True):
        keep &= dates["superhuman"] >= start
    for milestone in domain["milestones"]:
        lag = _lag(rng, params["stage_lags"][lag_group][milestone["stage"]]["value"], draws)
        date = dates[milestone["after"]] + lag * friction
        never = rng.random(draws) < milestone["p_never"]["value"]
        dates[milestone["id"]] = np.where(never, np.inf, date)
        keep &= date >= start
    if keep.mean() < 0.02:
        raise ValueError(f"{name}: inputs contradict the milestones still being open")
    return {key: values[keep] for key, values in dates.items()} | {
        "_kept": np.array([keep.mean()])
    }


def simulate(
    params: dict, draws: int = 40_000, seed: int = 2016, lag_group: str = "pooled"
) -> dict[str, dict[str, np.ndarray]]:
    shared = np.random.default_rng(seed).standard_normal(draws)
    return {n: simulate_domain(params, n, shared, seed, lag_group) for n in params["domains"]}


def inside_view(params: dict, key: str, draws: int = 40_000, seed: int = 2016) -> np.ndarray:
    """Dates for a milestone already under way, judged on direct evidence."""
    node = params["inside_view"][key]
    index = list(params["inside_view"]).index(key)
    rng = np.random.default_rng([seed, 2000 + index])
    dates = split_normal(rng.standard_normal(draws), *node["value"])
    never = rng.random(draws) < node["p_never"]["value"]
    dates = np.where(never, np.inf, dates)
    return dates[dates >= params["model"]["forecast_start"]["value"]]


def summarise(dates: np.ndarray) -> dict:
    """Whether it happens, and when it does -- two questions, kept apart.

    The quantiles are over draws in which the milestone ever happens, so they say
    "if it comes, around then"; ``by`` is the unconditional probability.
    """
    low, mid, high = np.quantile(dates[np.isfinite(dates)], [0.1, 0.5, 0.9])
    return {
        "p10": round(float(low), 1),
        "p50": round(float(mid), 1),
        "p90": round(float(high), 1),
        # "by 2030" means by the end of 2030.
        "by": {str(y): round(float(np.mean(dates < y + 1)), 3) for y in (2030, 2035, 2040)},
    }


def backtest(params: dict, draws: int = 40_000, seed: int = 2016) -> list[dict]:
    """Predict the comparison cases from Go's lags alone, then check the record."""
    rows = []
    for index, (name, case) in enumerate(params["backtests"].items()):
        rng = np.random.default_rng([seed, 1000 + index])
        scale = np.exp(rng.normal(0.0, 0.35, draws))
        friction = friction_factor(case["friction"]["value"], params["friction_weights"], scale)
        for stage, node in case["observed"].items():
            lag = _lag(rng, params["stage_lags"]["go"][stage]["value"], draws) * friction
            low, mid, high = (case["start"] + np.quantile(lag, [0.1, 0.5, 0.9])).tolist()
            seen = node["value"]
            if seen is None:
                # Still not happened: only a prediction wholly in the past is wrong.
                hit = high >= params["model"]["forecast_start"]["value"]
            else:
                hit = low <= seen <= high
            rows.append(
                {
                    "case": name,
                    "stage": stage,
                    "predicted": [round(low, 1), round(mid, 1), round(high, 1)],
                    "observed": seen,
                    "hit": bool(hit),
                }
            )
    return rows


def sensitivity(params: dict, draws: int = 20_000, seed: int = 2016) -> dict[str, dict]:
    """Re-run with one modelling choice changed at a time."""
    start = params["model"]["forecast_start"]["value"]

    def stretched(factor: float) -> dict:
        changed = copy.deepcopy(params)
        for domain in changed["domains"].values():
            for capability in CAPABILITIES:
                node = domain[capability]
                node["value"] = [
                    start + (v - start) * factor if v > start else v for v in node["value"]
                ]
        return changed

    flat = copy.deepcopy(params)
    for node in flat["friction_weights"].values():
        node["value"] = 0.0
    variants = {
        "能力进展快一倍": (stretched(0.5), "pooled"),
        "能力进展慢一倍": (stretched(2.0), "pooled"),
        "各领域摩擦与围棋相同": (flat, "pooled"),
        "只用围棋的时滞": (params, "go"),
    }
    out = {}
    for label, (variant, group) in variants.items():
        runs = simulate(variant, draws, seed, group)
        out[label] = {
            f"{d}.{m['id']}": round(float(np.mean(runs[d][m["id"]] < 2036)), 3)
            for d in params["domains"]
            for m in params["domains"][d]["milestones"]
        }
    return out
