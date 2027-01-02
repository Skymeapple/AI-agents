"""Command line interface.

The main verbs:

``discover``
    Find research directions in a corpus with no labels, and route each to a
    commercialisation model. This is the verb for surveying science broadly.
``harvest``
    Pull works from a source into a local corpus file. Separated from analysis so
    that scoring is reproducible: the corpus is the input you can diff.
``rank``
    Score research directions by importance, urgency and priority.
``model``
    Run the investment simulation for one direction.
``check``
    Check a scenario file without simulating, listing every problem at once.
``report``
    Do all of it and write a markdown report.

Run ``python -m sciscout.cli <verb> --help`` for arguments.
"""

from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import hashlib
import json
import sys
from pathlib import Path

from .commercial.profile import PriorLibrary
from .invest.model import DealTerms, MarketModel
from .pipeline import Pipeline
from .report import render_portfolio, render_track
from .scenarios import ScenarioFileError, ScenarioSet, render_comparison
from .scoring.sensitivity import weight_sensitivity
from .sources.base import dump_works
from .classify import classify, coverage_report
from .discovery import (
    discover,
    discover_by_discipline,
    evaluate_against_labels,
    threshold_sensitivity,
)
from .sources.local import LocalCorpus


def _load_tracks(pipeline: Pipeline, corpus: Path, label_key: str):
    result = LocalCorpus(corpus).harvest()
    for error in result.errors:
        print(f"warning: {error}", file=sys.stderr)
    if not result.works:
        print(f"error: no works loaded from {corpus}", file=sys.stderr)
        raise SystemExit(2)
    return result.works, pipeline.tracks_from_works(result.works, label_key)


def _market_from_args(args) -> MarketModel:
    """Market model for the simple `model` verb.

    Only the median market size is settable here, because a bare number on a
    command line cannot carry provenance. Anything richer belongs in a scenario
    file, where every value must state its basis -- see the `scenarios` verb.
    """
    return MarketModel.placeholder(tam_usd=args.tam)


def cmd_harvest(args) -> int:
    """Fetch works from a live source into a corpus file."""
    if args.source == "arxiv":
        from .sources.arxiv import ArxivSource

        source = ArxivSource()
    elif args.source == "openalex":
        from .sources.openalex import OpenAlexSource

        source = OpenAlexSource(mailto=args.mailto)
    else:
        print(f"error: unknown source {args.source}", file=sys.stderr)
        return 2

    result = source.harvest(args.query, limit=args.limit)
    for error in result.errors:
        print(f"warning: {error}", file=sys.stderr)
    if not result.works:
        print(
            "error: no works retrieved. If this environment blocks outbound "
            "network access, generate a local corpus instead:\n"
            "    python scripts/make_demo_corpus.py",
            file=sys.stderr,
        )
        return 1

    # Stamp the track label onto every work so the pipeline can group them.
    for work in result.works:
        work.extra.setdefault("track", args.track or "unclassified")
        work.extra.setdefault("track_name", args.track_name or args.query)
        work.extra.setdefault("sector", args.sector)

    dump_works(result.works, Path(args.out))
    print(f"{result.summary()} -> {args.out}")
    return 0


def cmd_rank(args) -> int:
    """Score and rank research directions."""
    if args.simultaneous and not args.resamples:
        print("error: --simultaneous needs --resamples", file=sys.stderr)
        return 2
    pipeline = Pipeline(
        asof=args.asof,
        draws=args.draws,
        seed=args.seed,
        resamples=args.resamples,
        simultaneous_ranks=args.simultaneous,
    )
    _, tracks = _load_tracks(pipeline, Path(args.corpus), args.label_key)
    reports = pipeline.analyse(tracks, simulate=not args.no_simulate)

    width = max(len(r.name) for r in reports)
    extra = "  prio 90%      rank 90%" if args.resamples else ""
    print(f"{'direction'.ljust(width)}  prio   imp   urg   conf  TRL  works{extra}")
    for report in reports:
        a = report.assessment
        line = (
            f"{report.name.ljust(width)}  {a.priority:.2f}  {a.importance:.2f}  "
            f"{a.urgency:.2f}  {a.confidence:.0%}   {report.profile.trl.mode}   "
            f"{len(report.track.works):5d}"
        )
        if a.priority_interval and a.rank_interval:
            line += (
                f"  {a.priority_interval[0]:.2f}-{a.priority_interval[1]:.2f}"
                f"     {a.rank_interval[0]}-{a.rank_interval[1]}"
            )
        print(line)
    if args.resamples:
        scope = (
            "Each rank set covers every direction's rank at once."
            if args.simultaneous
            else "Each rank set covers that direction's own rank; "
            "use --simultaneous to read the table as a whole."
        )
        print(
            f"\nIntervals from {args.resamples} resamples of each direction's works. "
            "Rank sets come from testing every pairwise difference in priority. "
            "Directions whose rank sets overlap are not separated by the evidence. "
            + scope
        )
    return 0


def cmd_sensitivity(args) -> int:
    """How much the ranking moves when the assumed weights move."""
    pipeline = Pipeline(asof=args.asof, seed=args.seed)
    _, tracks = _load_tracks(pipeline, Path(args.corpus), args.label_key)
    reports = pipeline.analyse(tracks, simulate=False)
    try:
        result = weight_sensitivity(
            [r.assessment for r in reports],
            pipeline.weights,
            draws=args.weight_draws,
            concentration=args.concentration,
            top=args.top,
            seed=args.seed,
        )
    except ValueError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    pct = f"{result.coverage:.0%}"
    width = max(len(t.track_name) for t in result.tracks)
    print(
        f"{'direction'.ljust(width)}  rank  rank {pct} over weights  in top {result.top}"
    )
    for t in result.tracks:
        span = f"{t.rank_range[0]}-{t.rank_range[1]}"
        print(f"{t.track_name.ljust(width)}  {t.rank:4d}  {span:>21}  {t.top_share:9.0%}")

    print(
        f"\n{result.draws} weight draws around the current weights "
        f"(Dirichlet, concentration {result.concentration:g}; an assumption, "
        "set with --concentration)."
    )
    print(
        f"Kendall tau against the current order: median {result.tau_median:.2f}, "
        f"{(1 - result.coverage) / 2:.0%} of draws below {result.tau_low:.2f}. "
        f"The top {result.top} stays the same set in {result.same_top_share:.0%} of draws."
    )

    print("\nOne weight at a time, scaled by 0.5 and 1.5 (others keep their shares):")
    name_width = max(len(e.weight) for e in result.effects)
    print(f"{'weight'.ljust(name_width)}  value  tau x0.5  tau x1.5  moved x0.5  moved x1.5")
    for e in result.effects:
        print(
            f"{e.weight.ljust(name_width)}  {e.value:5.2f}  {e.tau_low:8.2f}  "
            f"{e.tau_high:8.2f}  {e.moved_low:10d}  {e.moved_high:10d}"
        )
    print(
        "\nRank sets from `rank --resamples` measure sampling noise with the weights "
        "fixed; this measures the weights with the corpus fixed. A direction that "
        "is robust to both is the one to stand behind."
    )
    return 0


def cmd_model(args) -> int:
    """Run the investment simulation for one direction."""
    pipeline = Pipeline(asof=args.asof, draws=args.draws, seed=args.seed)
    _, tracks = _load_tracks(pipeline, Path(args.corpus), args.label_key)
    selected = [t for t in tracks if t.id == args.track]
    if not selected:
        print(
            f"error: no track {args.track!r}; available: "
            f"{', '.join(t.id for t in tracks)}",
            file=sys.stderr,
        )
        return 2

    reports = pipeline.analyse(
        selected,
        markets={args.track: _market_from_args(args)},
        terms={
            args.track: DealTerms.placeholder(
                check_usd=args.check, entry_ownership=args.ownership
            )
        },
    )
    print(render_track(reports[0]))
    return 0


def cmd_report(args) -> int:
    """Run everything and write a markdown report."""
    pipeline = Pipeline(asof=args.asof, draws=args.draws, seed=args.seed)
    _, tracks = _load_tracks(pipeline, Path(args.corpus), args.label_key)
    reports = pipeline.analyse(tracks)
    markdown = render_portfolio(reports, asof=args.asof)
    if args.out:
        Path(args.out).write_text(markdown)
        print(f"wrote report for {len(reports)} directions to {args.out}")
    else:
        print(markdown)
    return 0


def cmd_discover(args) -> int:
    """Find research directions in a corpus without being told what they are."""
    result_harvest = LocalCorpus(Path(args.corpus)).harvest()
    for error in result_harvest.errors:
        print(f"warning: {error}", file=sys.stderr)
    works = result_harvest.works
    if not works:
        print(f"error: no works loaded from {args.corpus}", file=sys.stderr)
        return 2

    finder = discover_by_discipline if args.by_discipline else discover
    try:
        found = finder(
            works,
            threshold=args.threshold,
            min_cluster_size=args.min_cluster_size,
            method=args.method,
            citation_weight=args.citation_weight,
        )
    except ValueError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    print(f"# Discovered directions\n\n_{found.summary()}_\n")

    pipeline = Pipeline(asof=args.asof, draws=args.draws, seed=args.seed)
    available = set(pipeline.priors.sectors())

    tracks = []
    matches = {}
    for discovered in found.tracks:
        track = discovered.to_track()
        match = classify(track, available)
        track.sector = match.sector
        tracks.append(track)
        matches[discovered.label] = match

    print("| Direction | Works | Cohesion | Sector | Routing confidence |")
    print("| --- | --- | --- | --- | --- |")
    for discovered, track in zip(found.tracks, tracks):
        match = matches[discovered.label]
        print(
            f"| {discovered.label} | {discovered.size} | {discovered.cohesion:.2f} "
            f"| {track.sector} | {match.confidence:.0%} |"
        )
    print()
    print(coverage_report(matches))

    if args.evaluate:
        scores = evaluate_against_labels(found, works, args.label_key)
        print("## Discovery quality against known labels\n")
        print(
            f"- Directions recovered: **{scores['directions_recovered']} of "
            f"{scores['true_directions']}** ({scores['recovery_rate']:.0%})"
        )
        print(f"- Mean cluster purity: **{scores['mean_purity']:.2f}**")
        print(f"- Works placed in a direction: **{scores['coverage']:.0%}**")
        print(
            f"- Completeness (each true direction kept in one cluster): "
            f"**{scores['completeness']:.2f}**; V-measure **{scores['v_measure']:.2f}**"
        )
        print(
            f"- Adjusted Rand index: **{scores['adjusted_rand']:.2f}** "
            "(1 is a perfect match, 0 is chance; unlike purity it cannot be "
            "raised by splitting directions into fragments)"
        )
        print()

    if args.sensitivity:
        print("## Sensitivity to the similarity threshold\n")
        print("| Threshold | Directions | Works placed | Agreement with the run above |")
        print("| --- | --- | --- | --- |")
        grid = sorted({round(args.threshold * f, 3) for f in (0.6, 0.8, 1.0, 1.2, 1.4)})
        for row in threshold_sensitivity(
            works,
            thresholds=tuple(grid),
            reference=round(args.threshold, 3),
            min_cluster_size=args.min_cluster_size,
            method=args.method,
            citation_weight=args.citation_weight,
        ):
            print(
                f"| {row['threshold']:.3f} | {row['clusters']} | {row['coverage']:.0%} "
                f"| {row['agreement_with_reference']:.2f} |"
            )
        print(
            "\nAgreement is the adjusted Rand index against the clustering at the "
            "threshold in use. It needs no labels: if it stays near 1 the directions "
            "are a property of the corpus, and if it falls away they are a property "
            "of the threshold.\n"
        )

    if args.rank:
        reports = pipeline.analyse(tracks, simulate=not args.no_simulate)
        print("## Ranked by priority\n")
        print("| # | Direction | Priority | Importance | Urgency | Confidence | TRL |")
        print("| --- | --- | --- | --- | --- | --- | --- |")
        for index, report in enumerate(reports, start=1):
            a = report.assessment
            print(
                f"| {index} | {report.name} | {a.priority:.2f} | {a.importance:.2f} "
                f"| {a.urgency:.2f} | {a.confidence:.0%} | {report.profile.trl.mode} |"
            )
        print()
    return 0


def _check_scenarios(args, pipeline: Pipeline):
    """Check a scenario file, as the `check` and `scenarios` verbs both do.

    Shared so that a file `check` accepts is one `scenarios` will run.
    """
    _, tracks = _load_tracks(pipeline, Path(args.corpus), args.label_key)
    by_id = {t.id: t for t in tracks}
    profiles = {}

    def profile_for(track_id: str):
        if track_id not in by_id:
            raise LookupError(
                f"track {track_id!r} is not in {args.corpus}; "
                f"available: {', '.join(by_id)}"
            )
        profile = pipeline.priors.profile(by_id[track_id])
        if not profile.remaining_stages:
            raise LookupError(
                f"{profile.track_name} has no development stages remaining at "
                "its inferred readiness, so there is nothing to model"
            )
        profiles[track_id] = profile
        return profile

    try:
        scenario_set, problems = ScenarioSet.check(args.file, profile_for, args.track)
    except OSError as exc:
        print(f"error: cannot read {args.file}: {exc.strerror}", file=sys.stderr)
        raise SystemExit(2) from None
    return scenario_set, problems, profiles.get(scenario_set.track_id)


def cmd_check(args) -> int:
    """Check a scenario file without simulating. Exit 0 if it is fit to run."""
    scenario_set, problems, _ = _check_scenarios(args, Pipeline())
    digest = hashlib.sha256(Path(args.file).read_bytes()).hexdigest()
    if args.json:
        receipt = {
            "ok": not problems,
            "file": args.file,
            "sha256": digest,
            "corpus": args.corpus,
            "corpus_sha256": hashlib.sha256(Path(args.corpus).read_bytes()).hexdigest(),
            "track": scenario_set.track_id,
            "scenarios": len(scenario_set.scenarios),
            "problems": [dataclasses.asdict(p) for p in problems],
        }
        print(json.dumps(receipt, indent=2, ensure_ascii=False))
    elif problems:
        print(ScenarioFileError(Path(args.file), problems))
    else:
        print(
            f"ok: {args.file}: {len(scenario_set.scenarios)} scenarios for "
            f"{scenario_set.track_id} (sha256 {digest[:12]})"
        )
    return 1 if problems else 0


def cmd_scenarios(args) -> int:
    """Compare named scenarios for one research direction."""
    pipeline = Pipeline(asof=args.asof, draws=args.draws, seed=args.seed)
    scenario_set, problems, profile = _check_scenarios(args, pipeline)
    if problems:
        print(f"error: {ScenarioFileError(Path(args.file), problems)}", file=sys.stderr)
        return 2

    outcomes = scenario_set.run(profile, draws=args.draws, seed=args.seed)
    markdown = render_comparison(outcomes, profile.track_name)
    if args.out:
        Path(args.out).write_text(markdown)
        print(f"wrote {len(outcomes)} scenarios to {args.out}")
    else:
        print(markdown)
    return 0


def cmd_sectors(args) -> int:
    """List the sectors that commercialisation priors exist for."""
    library = PriorLibrary()
    for sector in library.sectors():
        stages = library.stages(sector)
        print(f"{sector}: {len(stages)} stages")
        for stage in stages:
            print(
                f"    TRL {stage.from_trl}-{stage.to_trl}  {stage.name}  "
                f"[{stage.provenance.grade.value}]"
            )
    return 0


def _date(text: str) -> dt.date:
    return dt.date.fromisoformat(text)


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="sciscout",
        description=(
            "Track research directions, score their importance and urgency, and "
            "model the investment case for pursuing them."
        ),
    )
    sub = parser.add_subparsers(dest="command", required=True)

    def add_common(p: argparse.ArgumentParser) -> None:
        p.add_argument("--corpus", default="data/demo_corpus.json", help="corpus JSON file")
        p.add_argument(
            "--label-key",
            default="track",
            help="key in Work.extra used to group works into directions",
        )
        p.add_argument("--asof", type=_date, default=dt.date.today(), help="analysis date")
        p.add_argument("--draws", type=int, default=20_000, help="Monte Carlo draws")
        p.add_argument("--seed", type=int, default=20260918, help="random seed")

    harvest = sub.add_parser("harvest", help="fetch works from a live source")
    harvest.add_argument("--source", choices=["arxiv", "openalex"], required=True)
    harvest.add_argument("--query", required=True)
    harvest.add_argument("--limit", type=int, default=200)
    harvest.add_argument("--out", required=True)
    harvest.add_argument("--track", help="track id to stamp onto harvested works")
    harvest.add_argument("--track-name", help="human-readable track name")
    harvest.add_argument("--sector", default="generic")
    harvest.add_argument("--mailto", help="contact email for the OpenAlex polite pool")
    harvest.set_defaults(func=cmd_harvest)

    rank = sub.add_parser("rank", help="score and rank research directions")
    add_common(rank)
    rank.add_argument("--no-simulate", action="store_true", help="skip Monte Carlo")
    rank.add_argument(
        "--resamples",
        type=int,
        default=0,
        help="bootstrap resamples for priority intervals and rank sets (e.g. 200); 0 skips them",
    )
    rank.add_argument(
        "--simultaneous",
        action="store_true",
        help="rank sets that cover every direction's rank at once (wider)",
    )
    rank.set_defaults(func=cmd_rank)

    sensitivity = sub.add_parser(
        "sensitivity", help="how much the ranking depends on the assumed weights"
    )
    add_common(sensitivity)
    sensitivity.add_argument(
        "--weight-draws", type=int, default=1000, help="random weight draws (default 1000)"
    )
    sensitivity.add_argument(
        "--concentration",
        type=float,
        default=50.0,
        help="Dirichlet concentration: higher keeps draws closer to the current weights",
    )
    sensitivity.add_argument(
        "--top", type=int, default=5, help="report how often each direction is in the top N"
    )
    sensitivity.set_defaults(func=cmd_sensitivity)

    model = sub.add_parser("model", help="run the investment simulation for one direction")
    add_common(model)
    model.add_argument("--track", required=True)
    model.add_argument("--tam", type=float, default=2.0e9, help="median addressable market (USD)")
    model.add_argument("--check", type=float, default=5.0e6, help="entry cheque (USD)")
    model.add_argument("--ownership", type=float, default=0.15, help="entry ownership fraction")
    model.set_defaults(func=cmd_model)

    report = sub.add_parser("report", help="full markdown report")
    add_common(report)
    report.add_argument("--out", help="output file; prints to stdout if omitted")
    report.set_defaults(func=cmd_report)

    scenarios = sub.add_parser(
        "scenarios", help="compare named scenarios from a YAML file"
    )
    add_common(scenarios)
    scenarios.add_argument("--file", required=True, help="scenario YAML file")
    scenarios.add_argument("--track", help="override the track named in the file")
    scenarios.add_argument("--out", help="output file; prints to stdout if omitted")
    scenarios.set_defaults(func=cmd_scenarios)

    check = sub.add_parser(
        "check", help="check a scenario file, listing every problem, without simulating"
    )
    check.add_argument("--file", required=True, help="scenario YAML file")
    check.add_argument("--corpus", default="data/demo_corpus.json", help="corpus JSON file")
    check.add_argument("--label-key", default="track", help="as for `scenarios`")
    check.add_argument("--track", help="override the track named in the file")
    check.add_argument("--json", action="store_true", help="machine-readable receipt")
    check.set_defaults(func=cmd_check)

    discovery = sub.add_parser(
        "discover", help="find research directions in a corpus without labels"
    )
    add_common(discovery)
    discovery.add_argument(
        "--threshold", type=float, default=0.16, help="clustering similarity floor"
    )
    discovery.add_argument("--min-cluster-size", type=int, default=3)
    discovery.add_argument(
        "--by-discipline",
        action="store_true",
        help="cluster within each discipline; scales further, splits cross-disciplinary work",
    )
    discovery.add_argument(
        "--evaluate",
        action="store_true",
        help="score discovery against labels, where the corpus carries them",
    )
    discovery.add_argument("--rank", action="store_true", help="also score and rank")
    discovery.add_argument(
        "--method",
        choices=["auto", "dense", "scalable"],
        default="auto",
        help="dense is exact; scalable clusters micro-clusters; auto picks by corpus size",
    )
    discovery.add_argument(
        "--citation-weight",
        type=float,
        default=1.0,
        help="weight of shared references beside shared vocabulary (0 disables)",
    )
    discovery.add_argument(
        "--sensitivity",
        action="store_true",
        help="report how the directions change as the threshold moves",
    )
    discovery.add_argument("--no-simulate", action="store_true")
    discovery.set_defaults(func=cmd_discover)

    sectors = sub.add_parser("sectors", help="list commercialisation priors by sector")
    sectors.set_defaults(func=cmd_sectors)

    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    try:
        return args.func(args)
    except BrokenPipeError:
        # Piping into `head` closes stdout early. Exit quietly rather than
        # tracebacking, and redirect the fd so the interpreter's own flush at
        # shutdown does not raise a second time.
        import os

        os.dup2(os.open(os.devnull, os.O_WRONLY), sys.stdout.fileno())
        return 0
    except KeyboardInterrupt:
        return 130


if __name__ == "__main__":
    raise SystemExit(main())
