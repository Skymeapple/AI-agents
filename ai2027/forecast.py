"""One-year-ahead forecasts for 2027, with the method chosen by backtest.

Every series here is annual and short. Rather than trust a curve because it fits,
the script replays history: for each past year it forecasts the next one from
what was known then, and compares five simple rules. The rule with the smallest
error on the early origins is used, and its error on the latest origin, which
played no part in the choice, is reported beside it.

Intervals are the empirical errors of that rule in the backtest, not the
standard error of a fit, so they are as wide as the rule has actually been wrong.

Usage:  python ai2027/forecast.py        (offline, a few seconds)
"""
from __future__ import annotations

import datetime
import json
import sys
from pathlib import Path

import numpy as np
import yaml

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))

from sciscout.invest.dist import PERT  # noqa: E402
from sciscout.provenance import Grade, Provenance  # noqa: E402

DATA = HERE / "data"
SEED = 2027
DRAWS = 20000


# --------------------------------------------------------------------- rules
# Each takes the values known so far, oldest first, and returns the next one.


def same_level(v: np.ndarray) -> float:
    return float(v[-1])


def same_step(v: np.ndarray) -> float:
    return float(max(2 * v[-1] - v[-2], v[-1] * 0.1))


def same_growth(v: np.ndarray) -> float:
    return float(v[-1] ** 2 / v[-2])


def log_trend(v: np.ndarray) -> float:
    """Log-linear line through the last four points."""
    y = np.log(v[-4:])
    slope = np.polyfit(np.arange(len(y)), y, 1)[0]
    return float(np.exp(y[-1] + slope))


def damped_growth(v: np.ndarray) -> float:
    """Growth continues at the pace by which it last slowed, or unchanged if it sped up."""
    g1, g0 = np.log(v[-1] / v[-2]), np.log(v[-2] / v[-3])
    ratio = np.clip(g1 / g0, 0, 1) if g0 > 0 else 1.0
    return float(v[-1] * np.exp(g1 * ratio))


RULES = {f.__name__: f for f in (same_level, same_step, same_growth, log_trend, damped_growth)}
MIN_HISTORY = 3


# ------------------------------------------------------------------ backtest


def backtest(series: dict[str, dict[int, float]]) -> list[dict]:
    """Log error of every rule at every origin, using only years up to the origin."""
    rows = []
    for name, points in series.items():
        years = sorted(points)
        for i in range(MIN_HISTORY, len(years)):
            if years[i] - years[i - 1] != 1:
                continue
            known = np.array([points[y] for y in years[:i]], dtype=float)
            rows.append({"series": name, "target": years[i], **{
                rule: float(np.log(points[years[i]] / f(known))) for rule, f in RULES.items()}})
    return rows


def choose(rows: list[dict], before: int) -> str:
    """Rule with the smallest mean absolute log error on targets before ``before``."""
    early = [r for r in rows if r["target"] < before]
    return min(RULES, key=lambda k: np.mean([abs(r[k]) for r in early]))


def quantile_errors(rows: list[dict], rule: str, points=(10, 50, 90)) -> np.ndarray:
    return np.percentile([r[rule] for r in rows], points)


def coverage(rows: list[dict], rule: str) -> float:
    """Share of outcomes inside the 80% band built from the other target years only."""
    inside = []
    for r in rows:
        others = [o for o in rows if o["target"] != r["target"]]
        low, high = quantile_errors(others, rule, (10, 90))
        inside.append(low <= r[rule] <= high)
    return float(np.mean(inside))


# --------------------------------------------------------------- disciplines


def overall_shares(window: str = "core_jan_sep", terms: str = "ai") -> dict[str, float]:
    """Percentage of all works that match a vocabulary, by year."""
    data = json.loads((DATA / "disciplines.json").read_text())[window]
    return {y: round(100 * sum(c[terms].values()) / sum(c["total"].values()), 2) for y, c in data.items()}


def discipline_shares(window: str = "core_jan_sep", terms: str = "ai") -> dict[str, dict[int, float]]:
    """Percentage of each field's works that are AI-related, by year."""
    data = json.loads((DATA / "disciplines.json").read_text())[window]
    out: dict[str, dict[int, float]] = {}
    for year, counts in data.items():
        for field, total in counts["total"].items():
            n = counts[terms].get(field, 0)
            if n:
                out.setdefault(field, {})[int(year)] = 100 * n / total
    return out


def forecast_disciplines() -> dict:
    series = discipline_shares()
    last = max(max(p) for p in series.values())
    rows = backtest(series)
    rule = choose(rows, before=last)
    low, mid, high = np.exp(quantile_errors(rows, rule))
    fields = {}
    for name, p in series.items():
        v = np.array([p[y] for y in sorted(p)])
        centre = RULES[rule](v)
        fields[name] = {
            "shares": {str(y): round(p[y], 3) for y in sorted(p)},
            "step_prev": round(p[last - 1] - p[last - 2], 3),
            "step_last": round(p[last] - p[last - 1], 3),
            "growth_prev": round(100 * (p[last - 1] / p[last - 2] - 1), 1),
            "growth_last": round(100 * (p[last] / p[last - 1] - 1), 1),
            "p10": round(centre * low, 2), "p50": round(centre * mid, 2), "p90": round(centre * high, 2),
        }
    held_out = [r for r in rows if r["target"] == last]
    whole = np.array([overall_shares()[str(y)] for y in range(last - 2, last + 1)])
    countries = json.loads((DATA / "disciplines.json").read_text())["countries_core_jan_sep"]

    def speeding_up(terms: str) -> list[str]:
        return sorted(n for n, p in discipline_shares(terms=terms).items()
                      if p[last] - p[last - 1] > p[last - 1] - p[last - 2])
    return {
        "rule": rule,
        "chosen_on_targets_before": last,
        "mean_abs_log_error": {
            k: {"early": round(float(np.mean([abs(r[k]) for r in rows if r["target"] < last])), 4),
                "held_out": round(float(np.mean([abs(r[k]) for r in held_out])), 4)} for k in RULES},
        "held_out_bias": round(float(np.mean([r[rule] for r in held_out])), 4),
        "coverage_80": round(coverage(rows, rule), 3),
        "all_fields": {t: overall_shares(terms=t) for t in ("ai", "narrow", "genai")},
        "all_fields_every_source": overall_shares("jan_sep"),
        "all_fields_2027": [round(float(RULES[rule](whole) * f), 1) for f in (low, mid, high)],
        "speeding_up": speeding_up("ai"),
        "speeding_up_on_both_vocabularies": sorted(set(speeding_up("ai")) & set(speeding_up("narrow"))),
        "countries": {c: {y: round(100 * v["ai"] / v["total"], 2) for y, v in d.items()}
                      for c, d in countries.items()},
        "fields": fields,
    }


# --------------------------------------------------------------- capability


def frontier(rows: list[dict], country: str, on: datetime.date, public_only: bool = True) -> float | None:
    """Best Epoch Capabilities Index among a country's models released by ``on``."""
    scores = [r["eci"] for r in rows if country in r["country"] and r["date"] <= on.isoformat()
              and not (public_only and r["access"] == "Limited access")]
    return max(scores) if scores else None


def lag_months(rows: list[dict], on: datetime.date) -> float | None:
    """Months since the US frontier first reached the level of China's best model on ``on``."""
    china = frontier(rows, "China", on)
    if china is None:
        return None
    reached = [r["date"] for r in rows if "United States" in r["country"] and r["eci"] >= china
               and r["access"] != "Limited access"]
    return round((on - datetime.date.fromisoformat(min(reached))).days / 30.44, 1)


def forecast_capability() -> dict:
    rows = json.loads((DATA / "official.json").read_text())["eci"]
    last = datetime.date(2026, 12, 31)

    def back(months: int) -> datetime.date:
        m = last.year * 12 + last.month - 1 - months
        return datetime.date(m // 12, m % 12 + 1, 28)

    at = {m: frontier(rows, "United States", back(m)) for m in range(0, 37, 3)}
    at[0] = frontier(rows, "United States", last)
    # Forecast twelve months ahead by repeating the gain of the previous twelve.
    errors = [at[m] - (2 * at[m + 12] - at[m + 24]) for m in range(0, 13, 3)]
    gain = at[0] - at[12]
    return {
        "year_end": {str(y): {"us": frontier(rows, "United States", datetime.date(y, 12, 31)),
                              "china": frontier(rows, "China", datetime.date(y, 12, 31)),
                              "lag_months": lag_months(rows, datetime.date(y, 12, 31))}
                     for y in (2023, 2024, 2025, 2026)},
        "gain_2026": round(gain, 1), "gain_2025": round(at[12] - at[24], 1),
        "backtest_errors": [round(e, 1) for e in errors],
        "p10": round(at[0] + gain - 10, 0), "p50": round(at[0] + gain, 0), "p90": round(at[0] + gain + 10, 0),
        "interval_note": "assumed: +/-10 points, wider than any of the five overlapping backtest errors",
        "curve": {c: [[d.isoformat(), frontier(rows, n, d)] for d in
                      (datetime.date(y, m, 28) for y in (2024, 2025, 2026) for m in range(1, 13))]
                  for c, n in (("us", "United States"), ("china", "China"))},
    }


# ----------------------------------------------------------------- adoption


def forecast_adoption() -> dict:
    d = json.loads((DATA / "official.json").read_text())
    use = {c: v[0] for c, v in d["btos_national"]["All firms"].items()}
    expect = {c: v[0] for c, v in d["btos_expected_in_six_months"]["All firms"].items()}
    cycles = sorted(use)
    y = np.array([use[c] for c in cycles])
    slope = float(np.polyfit(np.arange(len(y)), y, 1)[0])
    half = len(y) // 2
    first, second = (float(np.polyfit(np.arange(half), y[part], 1)[0]) for part in (slice(0, half), slice(-half, None)))
    # Firms say whether they expect to use AI in six months, which is 13 cycles.
    surprise = np.array([use[cycles[i + 13]] - expect[cycles[i]] for i in range(len(cycles) - 13)])
    level = float(y[-3:].mean())
    sectors = {}
    for name, cells in d["btos_sector"].items():
        v = [cells[c][0] for c in cycles if c in cells]
        if len(v) == len(cycles) and name != "XX":
            sectors[name] = {"start": round(float(np.mean(v[:6])), 1), "end": round(float(np.mean(v[-6:])), 1)}
    eu = {code: {"label": e["label"], **e["share"]} for code, e in d["eurostat"].items()}
    return {
        "us_series": {d["btos_collection_start"][c]: use[c] for c in cycles},
        "us_slope_per_year": round(slope * 26, 1),
        "us_slope_first_half_per_year": round(first * 26, 1),
        "us_slope_second_half_per_year": round(second * 26, 1),
        "expectation_surprise_mean": round(float(surprise.mean()), 2),
        "expectation_surprise_range": [round(float(surprise.min()), 1), round(float(surprise.max()), 1)],
        "us_mid_2027": [round(expect[cycles[-1]] + float(e), 1)
                        for e in (surprise.min(), surprise.mean(), surprise.max())],
        "us_end_2027": {"p10": round(level + 0.5 * slope * 26, 1), "p50": round(level + slope * 26, 1),
                        "p90": round(level + 1.5 * slope * 26, 1),
                        "note": "assumed: half to one and a half times the observed slope"},
        "us_sectors": sectors,
        "eu": eu,
    }


# ------------------------------------------------------------- productivity


def load_inputs() -> list[dict]:
    return yaml.safe_load((DATA / "forecasts.yaml").read_text())["productivity_inputs"]


def simulate_productivity(draws: int = DRAWS, seed: int = SEED) -> dict:
    """US labour-productivity growth in 2027 attributable to AI, in percentage points.

    (rise in the share of hours saved) x (share of saved time that becomes output)
    + output from automation that no worker reports as saved time.
    """
    rng = np.random.default_rng(seed)
    x, grades = {}, {}
    for spec in load_inputs():
        src = spec["source"]
        prov = Provenance(Grade(src["grade"]), src["detail"], src.get("reference"))
        x[spec["id"]] = PERT(spec["low"], spec["mode"], spec["high"], prov, spec["id"]).sample(draws, rng)
        grades[spec["id"]] = src["grade"]
    y = x["hours_saved_rise"] * x["pass_through"] + x["automation"]
    share = {k: float(np.corrcoef(v, y)[0, 1] ** 2) for k, v in x.items()}
    total = sum(share.values())
    return {
        "p10": round(float(np.percentile(y, 10)), 2), "p50": round(float(np.percentile(y, 50)), 2),
        "p90": round(float(np.percentile(y, 90)), 2), "mean": round(float(y.mean()), 2),
        "prob_above_half_point": round(float((y > 0.5).mean()), 2),
        "variance_share": {k: round(v / total, 2) for k, v in share.items()},
        "variance_share_assumed": round(sum(v for k, v in share.items() if grades[k] == "assumed") / total, 2),
    }


# ----------------------------------------------------------- past forecasts


def score_past() -> dict:
    past = yaml.safe_load((DATA / "forecasts.yaml").read_text())["past"]
    done = [(p["probability"], p["outcome"] == "yes") for p in past if p["outcome"] in ("yes", "no")]
    hits = np.mean([o for _, o in done])
    return {
        "resolved": len(done), "unresolved": len(past) - len(done),
        "brier": round(float(np.mean([(p - o) ** 2 for p, o in done])), 3),
        "brier_always_half": 0.25,
        "mean_probability": round(float(np.mean([p for p, _ in done])), 2), "share_happened": round(float(hits), 2),
    }


def main() -> None:
    result = {
        "disciplines": forecast_disciplines(),
        "capability": forecast_capability(),
        "adoption": forecast_adoption(),
        "productivity": simulate_productivity(),
        "past_forecasts": score_past(),
    }
    (DATA / "results.json").write_text(json.dumps(result, indent=1, ensure_ascii=False) + "\n")
    for name, part in result.items():
        print(name, json.dumps({k: v for k, v in part.items()
                                if k not in ("fields", "eu", "curve", "us_series")}, ensure_ascii=False))


if __name__ == "__main__":
    main()
