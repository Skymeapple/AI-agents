"""Named scenarios: comparing investment cases under different assumptions.

A single simulation answers "what does this look like?". The question that
actually drives a decision is "what would have to be true for this to work, and
how far off are we?" -- and that needs several cases run side by side against
the same science.

A scenario file supplies the assumptions the platform cannot derive from a
research corpus: market size, deal terms, and any stage priors you know better
than the shipped defaults. Every value must carry a ``source`` block. That is
enforced rather than encouraged: a config loader that quietly accepted bare
numbers would undo the provenance discipline the rest of the system is built on,
because it is exactly where an unfounded figure would enter.

Example::

    track: solid-state-sodium
    scenarios:
      - name: Base case
        market:
          tam_usd:
            median: 12.0e9
            spread: 3.0
            source:
              grade: sourced
              detail: global grid storage market, mid estimate
              reference: <your market study>
        deal:
          check_usd: 5.0e6
          entry_ownership: 0.15
        stages:
          "Pilot and scale-up":
            cost_usd:
              low: 30.0e6
              mode: 60.0e6
              high: 150.0e6
              source:
                grade: observed
                detail: from three comparable pilot lines in our portfolio

Loading reports every problem in the file at once, each with its line and, where
the file itself determines it, the edit that fixes it. Whoever is editing -- a
person or an agent -- then needs one round trip rather than one per mistake.
Nothing is skipped silently: an unknown or repeated key is an error at every
level, because a dropped key runs to completion on a placeholder.
"""

from __future__ import annotations

import difflib
import math
from collections.abc import Callable, Iterable
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

import yaml

from .commercial.profile import CommercialProfile, Stage
from .invest.dist import Distribution, LogNormal, from_three_point
from .invest.engine import MonteCarlo, MonteCarloResult, _mean_interval
from .invest.model import DealTerms, MarketModel
from .provenance import Grade, assumed, parse_provenance

# Which distribution kind each market field expects, so a probability is not
# silently built as an unbounded PERT.
_MARKET_FIELDS: dict[str, str] = {
    "tam_usd": "lognormal",
    "peak_share": "probability",
    "gross_margin": "probability",
    "ramp_years": "pert",
    "exit_revenue_multiple": "pert",
    "years_to_exit": "pert",
}

_STAGE_FIELDS: dict[str, str] = {
    "duration_years": "pert",
    "cost_usd": "pert",
    "p_success": "probability",
    # Fraction of the stage's duration run before the previous stage's gate.
    "overlap": "probability",
}


_DEAL_NUMBERS = ("check_usd", "entry_ownership", "round_usd")
_DEAL_DISTRIBUTIONS = ("valuation_step_up", "discount_rate")
_SOURCE_KEYS = ("grade", "detail", "reference", "retrieved", "needs_review")

# A location in the file: mapping keys and list indices from the root.
Where = tuple[Any, ...]


@dataclass(frozen=True)
class Problem:
    """One thing wrong with a scenario file, located, with its fix if known.

    ``fix`` is set only when the file determines the edit. It never proposes a
    number or a source: those have to come from whoever is making the claim.
    """

    code: str
    where: str
    line: int | None
    message: str
    fix: str | None = None

    def __str__(self) -> str:
        text = f"line {self.line or '?'}: [{self.code}] {self.message}"
        return f"{text}\n    fix: {self.fix}" if self.fix else text


class ScenarioFileError(ValueError):
    """A scenario file was rejected. ``problems`` lists everything wrong with it."""

    def __init__(self, path: Path, problems: list[Problem]) -> None:
        self.problems = problems
        super().__init__(
            f"{path}: {len(problems)} problem(s)\n" + "\n".join(map(str, problems))
        )


def _closest(key: str, options: Iterable[str]) -> str | None:
    matches = difflib.get_close_matches(key, list(options), n=1)
    return matches[0] if matches else None


class _Reader:
    """Reads a scenario file, collecting problems instead of stopping at one."""

    def __init__(self, path: Path) -> None:
        self.path = path
        self.problems: list[Problem] = []
        self.lines: dict[Where, int] = {}

    def report(
        self, code: str, where: Where, message: str, fix: str | None = None
    ) -> None:
        # A value reached through a YAML alias has no line of its own, so fall
        # back to the nearest enclosing entry that does.
        line = next(
            (
                self.lines[where[:n]]
                for n in range(len(where), -1, -1)
                if where[:n] in self.lines
            ),
            None,
        )
        dotted = "".join(
            f"[{part}]" if isinstance(part, int) else f".{part}" for part in where
        ).lstrip(".")
        self.problems.append(Problem(code, dotted, line, message, fix))

    def load(self) -> Any:
        """Parse the YAML, recording line numbers and repeated keys."""
        raw = self.path.read_bytes()
        try:
            root = yaml.compose(raw, Loader=yaml.SafeLoader)
            data = yaml.safe_load(raw)
        except (yaml.YAMLError, ValueError) as exc:
            mark = getattr(exc, "problem_mark", None)
            if mark:
                self.lines[()] = mark.line + 1
            self.report("syntax", (), f"not valid YAML: {' '.join(str(exc).split())}")
            return None
        if root is not None:
            self._index(root, (), set())
        return data

    def _index(self, node: yaml.Node, where: Where, seen: set[int]) -> None:
        self.lines.setdefault(where, node.start_mark.line + 1)
        if id(node) in seen:  # an alias: its contents were indexed at the anchor
            return
        seen.add(id(node))
        if isinstance(node, yaml.SequenceNode):
            for index, child in enumerate(node.value):
                self._index(child, (*where, index), seen)
        elif isinstance(node, yaml.MappingNode):
            first: dict[str, int] = {}
            for key_node, child in node.value:
                key, line = str(key_node.value), key_node.start_mark.line + 1
                here = (*where, key)
                self.lines[here] = line
                if key in first:
                    self.report(
                        "duplicate-key",
                        here,
                        f"{key!r} is already set on line {first[key]}; YAML would "
                        "silently keep only the last one",
                    )
                first.setdefault(key, line)
                self._index(child, here, seen)

    def mapping(
        self, raw: Any, where: Where, known: Iterable[str] | None, what: str
    ) -> dict[str, Any]:
        """Return ``raw`` with only known keys, reporting the others.

        A near-miss is read as the key it was meant to be, so that its contents
        are still checked and it is not also reported as missing.
        """
        if not isinstance(raw, dict):
            self.report("type", where, f"expected a mapping, got {type(raw).__name__}")
            return {}
        raw = {str(key): value for key, value in raw.items()}
        if known is None:
            return raw
        known = tuple(known)
        kept = {key: value for key, value in raw.items() if key in known}
        for key in raw:
            if key in known:
                continue
            guess = _closest(key, [k for k in known if k not in kept])
            self.report(
                "unknown-key",
                (*where, key),
                f"unknown {what} field {key!r}; known fields are "
                f"{', '.join(sorted(known))}",
                f"rename {key!r} to {guess!r}" if guess else None,
            )
            if guess:
                kept[guess] = raw[key]
                self._alias(where, key, guess)
        return kept

    def _alias(self, where: Where, key: str, meant: str) -> None:
        """Let locations under ``meant`` resolve to the lines under ``key``."""
        old, new = (*where, key), (*where, meant)
        for place, line in list(self.lines.items()):
            if place[: len(old)] == old:
                self.lines.setdefault(new + place[len(old) :], line)

    def number(self, raw: Any, where: Where) -> float | None:
        try:
            value = math.nan if isinstance(raw, bool) else float(raw)
        except (TypeError, ValueError):
            value = math.nan
        if not math.isfinite(value):
            self.report("type", where, f"{where[-1]}: expected a number, got {raw!r}")
            return None
        return value

    def distribution(
        self, raw: Any, where: Where, context: str, kind: str
    ) -> Distribution | None:
        """Build a distribution from a config mapping, provenance required."""
        if not isinstance(raw, dict):
            self.report(
                "provenance",
                where,
                f"{context}: expected a mapping with a 'source' block, "
                f"got {type(raw).__name__}",
            )
            return None
        points = ("median", "spread") if kind == "lognormal" else ("low", "mode", "high")
        spec = self.mapping(raw, where, (*points, "source"), context)

        # Stands in for a rejected source so the numbers are still checked. It
        # cannot reach a model: a file with any problem does not load.
        provenance = assumed("rejected source block")
        source = spec.get("source")
        if source:
            source = self.mapping(source, (*where, "source"), _SOURCE_KEYS, "source")
        if source or not spec.get("source"):
            try:
                provenance = parse_provenance(source, context)
            except ValueError as exc:
                self.report("provenance", (*where, "source"), str(exc))

        missing = sorted(set(points) - set(spec))
        if missing:
            shape = (
                "a lognormal needs 'median' and 'spread' (p95/median ratio); missing"
                if kind == "lognormal"
                else "three-point spec missing"
            )
            self.report("missing", where, f"{context}: {shape} {missing}")
        values = {
            key: self.number(spec[key], (*where, key)) for key in points if key in spec
        }
        if missing or None in values.values():
            return None
        try:
            if kind == "lognormal":
                return LogNormal(values["median"], values["spread"], provenance, context)
            return from_three_point(values, provenance, context, kind=kind)
        except ValueError as exc:
            self.report("value", where, str(exc))
            return None

    def fields(
        self, raw: Any, where: Where, known: dict[str, str], what: str, context: str
    ) -> dict[str, Distribution]:
        """Build a distribution per field; ``known`` maps each to its kind."""
        built = {
            key: self.distribution(spec, (*where, key), f"{context}/{key}", known[key])
            for key, spec in self.mapping(raw, where, known, what).items()
        }
        return {key: value for key, value in built.items() if value is not None}

    def market(self, raw: Any, where: Where, name: str) -> MarketModel:
        market = MarketModel.placeholder()
        for key, value in self.fields(raw, where, _MARKET_FIELDS, "market", name).items():
            setattr(market, key, value)
        return market

    def deal(self, raw: Any, where: Where, name: str) -> DealTerms:
        spec = self.mapping(raw, where, _DEAL_NUMBERS + _DEAL_DISTRIBUTIONS, "deal")
        numbers = {
            key: self.number(spec[key], (*where, key))
            for key in _DEAL_NUMBERS
            if key in spec
        }
        deal = DealTerms.placeholder()
        if None not in numbers.values():
            for key, value in numbers.items():
                setattr(deal, key, value)
            try:
                deal.__post_init__()
            except ValueError as exc:
                self.report("value", where, f"{name}/deal: {exc}")
        for key in _DEAL_DISTRIBUTIONS:
            if key in spec:
                built = self.distribution(
                    spec[key], (*where, key), f"{name}/{key}", "pert"
                )
                if built is not None:
                    setattr(deal, key, built)
        return deal

    def scenario(self, raw: Any, where: Where, name: str) -> Scenario:
        spec = self.mapping(
            raw, where, ("name", "description", "market", "deal", "stages"), "scenario"
        )
        stages = (*where, "stages")
        return Scenario(
            name=name,
            description=" ".join(str(spec.get("description", "")).split()),
            market=(
                self.market(spec["market"], (*where, "market"), name)
                if "market" in spec
                else None
            ),
            deal=(
                self.deal(spec["deal"], (*where, "deal"), name)
                if "deal" in spec
                else None
            ),
            stage_overrides={
                stage: self.fields(
                    fields, (*stages, stage), _STAGE_FIELDS, "stage", f"{name}/{stage}"
                )
                for stage, fields in self.mapping(
                    spec.get("stages") or {}, stages, None, "stages"
                ).items()
            },
        )


@dataclass
class Scenario:
    """One named set of assumptions."""

    name: str
    description: str = ""
    market: MarketModel | None = None
    deal: DealTerms | None = None
    # Stage prior overrides, keyed by stage name then field.
    stage_overrides: dict[str, dict[str, Distribution]] = field(default_factory=dict)

    def market_model(self) -> MarketModel:
        return self.market or MarketModel.placeholder()

    def deal_terms(self) -> DealTerms:
        return self.deal or DealTerms.placeholder()

    def apply_to(self, profile: CommercialProfile) -> CommercialProfile:
        """Return ``profile`` with this scenario's stage overrides applied.

        Overrides name a stage that must exist and still be ahead of the
        programme. A name that matches nothing is an error rather than a
        silent no-op: a typo in a stage name would otherwise leave you
        believing you had replaced a prior when you had not.
        """
        if not self.stage_overrides:
            return profile

        # "Ahead" means ahead under some TRL the belief gives weight to, not
        # only the modal one: the engine simulates those worlds too.
        available = {stage.name for stage in profile.possible_stages()}
        unknown = set(self.stage_overrides) - available
        if unknown:
            raise ValueError(
                f"scenario {self.name!r} overrides stage(s) "
                f"{sorted(unknown)} which are not in this track's remaining "
                f"path; remaining stages are {sorted(available)}"
            )

        def patch(stage: Stage) -> Stage:
            overrides = self.stage_overrides.get(stage.name)
            if not overrides:
                return stage
            return Stage(
                name=stage.name,
                from_trl=stage.from_trl,
                to_trl=stage.to_trl,
                duration_years=overrides.get("duration_years", stage.duration_years),
                cost_usd=overrides.get("cost_usd", stage.cost_usd),
                p_success=overrides.get("p_success", stage.p_success),
                provenance=stage.provenance,
                overlap=overrides.get("overlap", stage.overlap),
            )

        return CommercialProfile(
            track_id=profile.track_id,
            track_name=profile.track_name,
            sector=profile.sector,
            sector_label=profile.sector_label,
            trl=profile.trl,
            remaining_stages=[patch(s) for s in profile.remaining_stages],
            constraints=profile.constraints,
            ledger=profile.ledger,
            stage_path=[patch(s) for s in profile.stage_path],
        )


@dataclass
class ScenarioOutcome:
    """A scenario paired with what it produced."""

    scenario: Scenario
    result: MonteCarloResult

    @property
    def assumption_share(self) -> float:
        return self.result.variance_by_grade()[Grade.ASSUMED]


@dataclass
class ScenarioSet:
    """A track's scenarios, loaded from a file."""

    track_id: str
    scenarios: list[Scenario]
    source_path: Path | None = None

    @classmethod
    def from_file(cls, path: str | Path) -> "ScenarioSet":
        """Load a file, or raise :class:`ScenarioFileError` listing its problems."""
        scenario_set, reader = cls._read(Path(path))
        if reader.problems:
            raise ScenarioFileError(reader.path, reader.problems)
        return scenario_set

    @classmethod
    def check(
        cls,
        path: str | Path,
        profiles: Callable[[str], CommercialProfile],
        track: str | None = None,
    ) -> tuple["ScenarioSet", list[Problem]]:
        """Load a file and check it against the science, without simulating.

        ``profiles`` returns the profile for a track id, or raises ``LookupError``
        saying what is wrong with that track. ``track`` overrides the file's own.
        The returned set is only fit to run if the list of problems is empty.
        """
        scenario_set, reader = cls._read(Path(path))
        scenario_set.track_id = track or scenario_set.track_id
        if scenario_set.track_id:
            try:
                profile = profiles(scenario_set.track_id)
            except LookupError as exc:
                reader.report("track", ("track",), str(exc.args[0]))
            else:
                available = sorted({s.name for s in profile.possible_stages()})
                for index, scenario in enumerate(scenario_set.scenarios):
                    for stage in scenario.stage_overrides:
                        if stage in available:
                            continue
                        guess = _closest(stage, available)
                        reader.report(
                            "unknown-stage",
                            ("scenarios", index, "stages", stage),
                            f"scenario {scenario.name!r} overrides stage {stage!r}, "
                            "which is not in this track's remaining path; remaining "
                            f"stages are {available}",
                            f"rename {stage!r} to {guess!r}" if guess else None,
                        )
        return scenario_set, sorted(reader.problems, key=lambda p: p.line or 0)

    @classmethod
    def _read(cls, path: Path) -> tuple["ScenarioSet", _Reader]:
        reader = _Reader(path)
        data = reader.load()
        scenario_set = cls(track_id="", scenarios=[], source_path=path)
        if reader.problems and data is None:
            return scenario_set, reader
        top = reader.mapping(data, (), ("track", "scenarios"), "top-level")

        scenario_set.track_id = str(top.get("track") or "").strip()
        if not scenario_set.track_id:
            reader.report("missing", (), "needs a 'track' naming the direction to model")
        entries = top.get("scenarios")
        if not isinstance(entries, list) or not entries:
            reader.report(
                "missing", ("scenarios",), "needs a non-empty 'scenarios' list"
            )
            return scenario_set, reader

        seen: set[str] = set()
        for index, raw in enumerate(entries):
            where = ("scenarios", index)
            given = raw.get("name") if isinstance(raw, dict) else None
            name = str(given or f"scenario {index + 1}").strip()
            if name in seen:
                reader.report(
                    "duplicate-name", (*where, "name"), f"duplicate scenario name {name!r}"
                )
            seen.add(name)
            scenario_set.scenarios.append(reader.scenario(raw, where, name))
        return scenario_set, reader

    def run(
        self, profile: CommercialProfile, draws: int = 20_000, seed: int = 20260918
    ) -> list[ScenarioOutcome]:
        """Run every scenario against the same science.

        All scenarios share one seed so that differences between them come from
        the assumptions rather than from sampling noise. Comparing scenarios run
        on different seeds would mix the two, and with heavy-tailed market
        distributions the noise can be large enough to reverse a ranking.
        """
        engine = MonteCarlo(draws=draws, seed=seed)
        return [
            ScenarioOutcome(
                scenario,
                engine.run(
                    scenario.apply_to(profile),
                    scenario.market_model(),
                    scenario.deal_terms(),
                ),
            )
            for scenario in self.scenarios
        ]


def render_comparison(outcomes: list[ScenarioOutcome], track_name: str) -> str:
    """Markdown table comparing scenarios side by side."""
    if not outcomes:
        return "_No scenarios to compare._"

    lines = [
        f"# Scenario comparison: {track_name}",
        "",
        f"_{outcomes[0].result.draws:,} draws per scenario, shared seed "
        f"{outcomes[0].result.seed} so differences reflect assumptions rather "
        "than sampling noise._",
        "",
        "| Scenario | P(market) | NPV P10 | NPV P50 | NPV P90 | E[MOIC] | MOIC if it works | P(loss) | Spread from gate luck | Of the rest, from assumptions |",
        "| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |",
    ]

    def money(value: float) -> str:
        magnitude = abs(value)
        sign = "-" if value < 0 else ""
        if magnitude >= 1e9:
            return f"{sign}${magnitude / 1e9:,.2f}B"
        return f"{sign}${magnitude / 1e6:,.0f}M"

    for outcome in outcomes:
        result = outcome.result
        npv = result.percentiles(result.project_npv)
        lines.append(
            f"| {outcome.scenario.name} | {result.expected_success_rate():.0%} "
            f"| {money(npv[10])} | {money(npv[50])} | {money(npv[90])} "
            f"| {result.expected_moic():.2f}x | {result.conditional_moic():.2f}x "
            f"| {result.probability_of_loss():.0%} "
            f"| {result.variance_decomposition().gate_luck:.0%} "
            f"| {outcome.assumption_share:.0%} |"
        )
    lines.append("")

    described = [o for o in outcomes if o.scenario.description]
    if described:
        for outcome in described:
            lines.append(f"- **{outcome.scenario.name}** — {outcome.scenario.description}")
        lines.append("")

    # The spread across scenarios is usually the most decision-relevant number
    # on the page: it says how much the answer depends on what you assumed.
    moics = [o.result.expected_moic() for o in outcomes]
    best = max(outcomes, key=lambda o: o.result.expected_moic())
    worst = min(outcomes, key=lambda o: o.result.expected_moic())
    lines.append(
        f"Expected multiple ranges from **{min(moics):.2f}x** ({worst.scenario.name}) "
        f"to **{max(moics):.2f}x** ({best.scenario.name}). "
        "The gap between scenarios is the part of the answer that comes from your "
        "assumptions rather than from the science, so it is the first thing to "
        "narrow if the decision is close."
    )
    lines.append("")

    # Is that gap bigger than the sampling noise? The scenarios share their
    # random numbers, so the per-draw differences are paired and their mean is
    # known far more tightly than either scenario's own mean.
    if best is not worst and len(best.result.moic_given_inputs):
        gap = best.result.moic_given_inputs - worst.result.moic_given_inputs
        low, high = _mean_interval(gap, 0.90)
        verdict = (
            "resolved at this draw count"
            if low > 0 or high < 0
            else "not distinguishable from sampling noise at this draw count; run more draws"
        )
        lines.append(
            f"Difference between them: {gap.mean():+.2f}x, 90% sampling interval "
            f"{low:+.2f}x to {high:+.2f}x \u2014 {verdict}."
        )
        lines.append("")
    return "\n".join(lines)
