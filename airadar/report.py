"""The daily report.

Ordered so the reader meets the claim and its warrant together: every growth
figure says whether the radar measured it or a page stated it, every heuristic
says it is one, and the radar's own forecasting record sits in the same document
as its forecasts.
"""

from __future__ import annotations

from sciscout.provenance import Estimate, Grade, ProvenanceLedger

from .pipeline import Analysis
from .iterate import LIKE_FOR_LIKE_N, MIN_APPS_PER_EVAL, MIN_IMPROVEMENT, MIN_WIN_SHARE
from .params import KNOBS

TOP_N = 25
MOVERS_N = 15


def _link(analysis: Analysis, app_id: str) -> str:
    app = analysis.apps.get(app_id)
    return f"[{app.name}]({app.url})" if app else app_id


def _evidence_ledger(analysis: Analysis) -> ProvenanceLedger:
    ledger = ProvenanceLedger()
    for score in analysis.scores[:TOP_N]:
        for signal in score.signals:
            for o in signal.evidence:
                ledger.record(Estimate(o.value, o.provenance(), label=f"{o.app_id} {o.metric}"))
    return ledger


def render(analysis: Analysis) -> str:
    a = analysis
    lines = [f"# AI app radar — {a.date.isoformat()}", ""]

    ledger = _evidence_ledger(a)
    counts = ledger.counts()
    total = sum(counts.values()) or 1
    healthy = sum(1 for h in a.health if h.consecutive_failures == 0)
    lines += [
        f"**{len(a.apps)} apps tracked** · {len(a.scores)} with growth evidence · "
        f"{len(a.baseline_only)} baseline-only (growth measurable from the next run) · "
        f"sources healthy {healthy}/{len(a.health)}",
        "",
        f"Evidence behind the top {min(TOP_N, len(a.scores))}: "
        f"{counts[Grade.OBSERVED] / total:.0%} measured by the radar from APIs, "
        f"{counts[Grade.SOURCED] / total:.0%} read off pages or reported by companies "
        f"(sourced, needs review).",
        "",
    ]
    if a.ingest_log:
        lines += ["Ingested today:", ""] + [f"- {entry}" for entry in a.ingest_log] + [""]

    lines += ["## Fastest-growing apps", ""]
    if not a.scores:
        lines += ["_No growth evidence yet._", ""]
    else:
        lines += [
            "Score is the evidence-weighted percentile of each app's growth signals, shrunk toward "
            "0.5 when evidence is thin. Evidence is the summed signal weight: below ~0.7 means one "
            "page-read signal.",
            "",
            "| # | App | Kind | Tags | Score | Evidence | Strongest signal | Flags |",
            "| --- | --- | --- | --- | --- | --- | --- | --- |",
        ]
        for rank, s in enumerate(a.scores[:TOP_N], 1):
            app = a.apps[s.app_id]
            flags = "; ".join(s.anomalies) or ""
            if flags and s.app_id in a.reviews:
                r = a.reviews[s.app_id]
                flags += f" — **reviewed {r['observed_on']}: {r['verdict']}** ([checked]({r['source_url']}))"
            lines.append(
                f"| {rank} | {_link(a, s.app_id)} | {app.kind.value} | {', '.join(app.tags[:3])} | "
                f"{s.score:.2f} | {s.evidence:.2f} | {s.headline()} | {flags} |"
            )
        lines.append("")
    if a.movers:
        lines += [
            "### Measured since the last reading", "",
            "Stars gained between the radar's own two latest readings of each app, not a gain a "
            "page stated. ≈ marks a rounded page reading (accurate to about ±50). Per day before is "
            "the pace between the two readings before that, so a faster or slower day shows; – "
            "means the radar has no earlier pair.", "",
            "| App | Previous | Now | Change | Per day | Per day before |",
            "| --- | --- | --- | --- | --- | --- |",
        ]
        for m in a.movers[:MOVERS_N]:
            def mark(rounded: bool) -> str:
                return "≈" if rounded else ""
            lines.append(
                f"| {_link(a, m.app_id)} | {mark(m.before_rounded)}{m.before:,.0f} ({m.start.isoformat()}) | "
                f"{mark(m.after_rounded)}{m.after:,.0f} | {mark(m.rounded)}{m.change:+,.0f} | "
                f"{mark(m.rounded)}{m.per_day:+,.0f} | "
                + (f"{mark(m.prior_rounded)}{m.prior_per_day:+,.0f} |" if m.prior_per_day is not None else "– |")
            )
        lines += ["", f"{len(a.movers)} apps were read on both runs.", ""]
    if a.gone:
        lines += ["### Removed from the ranking", "",
                  "Pages found gone (deleted or made private). Their observations are kept; "
                  "they are not scored while gone.", ""]
        for app_id, row in sorted(a.gone.items()):
            lines.append(f"- {_link(a, app_id)}: gone since {row['observed_on']} "
                         f"([checked]({row['source_url']})). {row['note']}".rstrip())
        lines.append("")

    if a.out_of_scope:
        lines += ["### Out of scope", "",
                  f"{len(a.out_of_scope)} apps judged not to be AI apps (swept in by a topic search) "
                  "are left out of the ranking. Their observations are kept.", ""]
        for app_id, row in sorted(a.out_of_scope.items())[:20]:
            lines.append(f"- {_link(a, app_id)}: since {row['observed_on']} "
                         f"([checked]({row['source_url']})). {row['note']}".rstrip())
        if len(a.out_of_scope) > 20:
            lines.append(f"- … and {len(a.out_of_scope) - 20} more (`scope.jsonl`).")
        lines.append("")

    if a.clones:
        lines += ["### Possible clone campaigns", "",
                  "Repo names shared by many owners, all first seen within a week, most of them tying "
                  "another member's star count to within 2%: the pattern of the fake \"ai--manus\" repos deleted on 2026-11-15. "
                  "Review, then `mark-out-of-scope` the members still listed.", "",
                  "| Repo name | Owners | Still ranked | Already left out | First seen within | Median stars | Star twins |",
                  "| --- | --- | --- | --- | --- | --- | --- |"]
        for c in a.clones:
            lines.append(f"| {c['name']} | {c['owners']} | {len(c['active'])} | {c['left_out']} | "
                         f"{c['span_days']}d | {c['median_stars']:,.0f} | {c['twin_share']:.0%} |")
        lines.append("")

    if a.term_intake:
        lines += ["### Automatic search terms", "",
                  "Terms mined from emergent groupings and searched on GitHub today. A term whose "
                  "intake is mostly off-topic (no direction tag) is marked ⚠ and should be dropped "
                  "or made a generic term.", "",
                  "| Term | Repos today | With a direction tag | Off-topic examples |",
                  "| --- | --- | --- | --- |"]
        for t in a.term_intake:
            warn = " ⚠" if t["apps"] and t["on_topic"] * 2 < t["apps"] else ""
            lines.append(f"| {t['term']}{warn} | {t['apps']} | {t['on_topic']} | "
                         f"{', '.join(t['off_examples']) or '–'} |")
        lines.append("")

    lines += ["## Directions", ""]
    if not a.directions:
        lines += ["_Too few tagged apps with growth evidence to form directions._", ""]
    else:
        lines += [
            "Top-quartile share is the fraction of a direction's scored apps in the top quarter of "
            "the whole ranking. Status compares the mean score with the previous snapshot.",
            "",
            "| Direction | Status | Top-quartile share | Mean score | Change | Apps (open / commercial) | Leaders |",
            "| --- | --- | --- | --- | --- | --- | --- |",
        ]
        for d in a.directions[:20]:
            change = f"{d.change:+.2f}" if d.change is not None else "–"
            leaders = ", ".join(_link(a, i) for i, _ in d.scored[:3])
            lines.append(
                f"| {d.key} | {d.status} | {d.top_share:.0%} | {d.mean_score:.2f} | {change} | "
                f"{len(d.members)} ({d.open_count} / {d.commercial_count}) | {leaders} |"
            )
        lines.append("")

    if a.emergent:
        lines += [
            "### Emergent groupings",
            "",
            "Lexical clusters whose distinctive terms match no existing tag — candidate directions "
            "the vocabulary has not named yet.",
            "",
        ]
        for g in a.emergent:
            members = ", ".join(_link(a, m) for m in g.members[:6])
            lines.append(f"- **{g.label}** (cohesion {g.cohesion:.2f}): {members}")
        lines.append("")
    if a.pairs:
        lines += ["### Convergence", "", "Tag pairs that co-occur on several top-quartile apps:", ""]
        lines += [f"- {x} + {y}: {n} apps" for x, y, n in a.pairs[:10]] + [""]

    lines += [
        "## Innovation hypotheses",
        "",
        "_Graded assumed: these are rule-based patterns in the direction table, worth research "
        "time, not established gaps._",
        "",
    ]
    if a.opportunities:
        for o in a.opportunities:
            lead = f" Leaders: {', '.join(o.evidence)}." if o.evidence else ""
            seen = ""
            if o.verdict:
                v = o.verdict
                seen = (f" **Researched {v['observed_on']}: {v['verdict']}** "
                        f"([source]({v['source_url']})). {v['note']}".rstrip())
            lines.append(f"- **{o.kind}: {o.direction}**: {o.rationale}.{lead}{seen}")
    else:
        lines.append("_None triggered today._")
    lines.append("")

    lines += ["## How well is the radar doing?", "", "### Forecast scorecard", ""]
    if a.evaluations:
        lines += [
            "Each day's ranking is a forecast. Once its horizon passes it is scored against the "
            "growth that actually followed, measured with the fixed default parameters. "
            "*Spearman, forecast top N* ranks only the forecast's own top N apps: how well it orders "
            "the leaders. It is not comparable with October's rows, whose top N was the whole, much "
            "more varied pool (a narrow band of leaders is harder to order). *Lift* is the top-k hit "
            "rate over what random picks would get: the leader-picking figure comparable across pool "
            "sizes. *RBO* is rank-biased overlap (Webber, Moffat and Zobel 2010): the overlap of the "
            "forecast's and the outcome's top-d lists at every depth, weighted so the top 25 carry 90% "
            "of it, with ties counted at their expected overlap. It needs no cut-off. In brackets it is "
            "rescaled so a random order scores 0 and a perfect one 1, which is the RBO figure "
            "comparable across pool sizes. "
            "Each row is frozen the first day the daily run scores it, so later records (a repo move, "
            "a late reading) do not change a published score.",
            "",
            "| Made on | Horizon | Apps compared | Spearman | Spearman, forecast top N | Precision@k | Lift "
            "| RBO (over chance) |",
            "| --- | --- | --- | --- | --- | --- | --- | --- |",
        ]
        shown = a.evaluations[-10:]
        for e in shown:
            rho = f"{e.spearman:.2f}" if e.spearman is not None else "–"
            prec = f"{e.precision_at_k:.0%} (k={e.k})" if e.precision_at_k is not None else "–"
            top = f"{e.spearman_top:.2f} (N={e.top_n})" if e.spearman_top is not None else "–"
            lift = f"{e.lift:.0f}×" if e.lift is not None else "–"
            overlap = (f"{e.rbo:.2f} ({e.rbo_vs_chance:.2f}){'†' if e.rbo_backfilled else ''}"
                       if e.rbo is not None and e.rbo_vs_chance is not None else "–")
            lines.append(f"| {e.made_on} | {e.horizon_days}d | {e.apps} | {rho} | {top} | {prec} | {lift} "
                         f"| {overlap} |")
        if any(e.rbo_backfilled for e in shown):
            lines += ["", "† Scored before RBO was added: its RBO is computed from the recorded forecast, "
                          "and its other figures are the frozen ones."]
    else:
        lines.append(
            "_No forecast has matured yet. The first scorecard appears once a forecast is "
            "older than its horizon and the same apps have been observed again._"
        )
    if a.evidence_split:
        lines += [
            "",
            "#### Like-for-like, by kind of evidence",
            "",
            "Each forecast's own top N, split by the strongest evidence behind each app's score on the day "
            "it was made: *measured* (the radar's own change between two readings), *stated by API* (a "
            "newly found repo's stars over its age), *stated on a page*, *company-reported*. Spearman "
            "within each kind shows which kind a weak like-for-like figure comes from.",
            "",
            "| Made on | Kind of evidence | Apps | Spearman |",
            "| --- | --- | --- | --- |",
        ]
        recent = sorted({c.made_on for c in a.evidence_split})[-10:]
        for c in a.evidence_split:
            if c.made_on in recent:
                rho = f"{c.spearman:.2f}" if c.spearman is not None else "–"
                lines.append(f"| {c.made_on} | {c.evidence} | {c.apps} | {rho} |")
    rows = [r for r in a.persistence if r.get("with_gain", 0) >= MIN_APPS_PER_EVAL]
    if rows:
        def fmt(value, pct=False):
            if value is None:
                return "–"
            return f"{value:.0%}" if pct else f"{value:.2f}"

        def trio(r, attr, pct=False):
            return " / ".join(fmt(getattr(r[key], attr), pct) for key in ("forecast", "abs", "rel"))

        lines += [
            "",
            "#### Against a naive baseline",
            "",
            "Does the scoring model add anything over the raw measurements? Each matured forecast beside two "
            "naive forecasts of the *same apps*: rank by the latest measured gain alone, in stars or likes "
            "per day (*absolute*) or relative growth per day (*relative*); apps with no measured gain rank "
            "last. All three are scored the same way against the same fixed yardstick. Cells read "
            "forecast / absolute / relative. Report-only: nothing tunes on it.",
            "",
            "| Made on | Apps (with a measured gain) | Spearman | Spearman, own top N | Precision@k |",
            "| --- | --- | --- | --- | --- |",
        ]
        for r in rows[-10:]:
            lines.append(f"| {r['made_on']} | {r['forecast'].apps} ({r['with_gain']}) | {trio(r, 'spearman')} | "
                         f"{trio(r, 'spearman_top')} | {trio(r, 'precision_at_k', pct=True)} |")
        wins = {key: sum(1 for r in rows if r["forecast"].spearman_top is not None
                         and r[key].spearman_top is not None
                         and r["forecast"].spearman_top > r[key].spearman_top) for key in ("abs", "rel")}
        lines += ["", f"Over all {len(rows)} matured forecasts, the forecast's own top N is ordered better than "
                      f"the absolute baseline's on {wins['abs']} and the relative baseline's on {wins['rel']}."]
        picked = [r for r in rows if r.get("selection")]
        if picked:
            lines += [
                "",
                "Which leaders each picks: the apps only the forecast put in its top N, only the relative "
                "baseline did, and both did, with the mean realised percentile of each group (1.00 = the "
                "fastest grower among all apps compared). Forecast-only picks outgrowing baseline-only picks "
                "means the forecast chooses leaders better even where it orders them worse.",
                "",
                "| Made on | Shared | Only forecast | Only relative | Grew: shared / only forecast / only relative |",
                "| --- | --- | --- | --- | --- |",
            ]
            for r in picked[-10:]:
                sel = r["selection"]
                grew = " / ".join(fmt(sel[k]) for k in ("pct_shared", "pct_only_forecast", "pct_only_baseline"))
                lines.append(f"| {r['made_on']} | {sel['shared']} | {sel['only_forecast']} | "
                             f"{sel['only_baseline']} | {grew} |")
    lines += ["", "### Self-tuning", ""]
    if a.tuning is not None:
        verdict = "**Adopted**" if a.tuning.adopted else "No change"
        lines.append(f"{verdict}: {a.tuning.reason}.")
        t = a.tuning
        if t.candidates_tried and t.baseline is not None:
            lines += [
                "",
                f"Every one-step candidate, backtested over the same {t.days} matured days. The objective is "
                f"the like-for-like rank correlation: each day's forecast scored on its own top "
                f"{LIKE_FOR_LIKE_N} apps (the user's choice, 2026-11-19; full-pool Spearman rose with pool "
                f"size). A candidate must raise its mean by at least {MIN_IMPROVEMENT:+.2f}, win on at least "
                f"{MIN_WIN_SHARE:.0%} of days, and not lower the mean top-15 hit rate.",
                "",
                "| Candidate | Mean top-100 Spearman | Change | Days better | Top-15 hit rate (current) |",
                "| --- | --- | --- | --- | --- |",
                f"| current settings | {t.baseline:.3f} | – | – | – |",
            ]
            for c in sorted(t.candidates_tried, key=lambda c: -c["spearman_top"]):
                lines.append(
                    f"| {c['knob']} → {c['value']:g} | {c['spearman_top']:.3f} | "
                    f"{c['spearman_top'] - t.baseline:+.3f} | {c['win_share']:.0%} | "
                    f"{c['precision']:.1%} ({c['base_precision']:.1%}) |"
                )
    else:
        lines.append("_Tuning was not run._")
    lines += ["", "| Parameter | Value | Basis |", "| --- | --- | --- |"]
    for name in KNOBS:
        lines.append(f"| {name} | {a.params[name]:g} | {a.params.provenance[name]} |")
    if a.watch_added:
        lines += ["", f"Watch list expanded with: {', '.join(a.watch_added)}."]
    lines.append("")

    lines += ["## Source health", "", "| Collector | Last OK | Consecutive failures | Last count | Last error |",
              "| --- | --- | --- | --- | --- |"]
    for h in a.health:
        err = (h.last_errors[0][:120] + "…") if h.last_errors else ""
        flag = " ⚠" if h.flagged else ""
        lines.append(f"| {h.collector}{flag} | {h.last_ok or 'never'} | {h.consecutive_failures} | "
                     f"{h.last_count} | {err} |")
    lines.append("")

    measured = sum(
        1 for score in a.scores for s in score.signals
        if s.kind == "delta" and s.method.value != "reported"
    )
    if a.scores and not measured:
        lines += [
            "## Caveat for today",
            "",
            "No growth here was measured between two of the radar's own snapshots yet. Every signal "
            "is a gain stated by a page, a rate a company reported, or the difference between two "
            "company-reported figures. Measured deltas start from the next run that re-observes "
            "these apps.",
            "",
        ]
    return "\n".join(lines)
