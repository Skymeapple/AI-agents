# Flywheel protocol

The loop that turns each session into input for the next. It runs on a schedule
(daily light pass, weekly synthesis) and can be started by hand at any time with
"run the flywheel". The repository is the memory; a session that doesn't push has
produced nothing.

```
       ┌──────────── PROFILE.md (what matters to you) ◄──────────┐
       ▼                                                          │
  D2 pick question ──► D3 run playbook ──► D4 verify ──► D5 write back ──► W3 reweight
  (fly.py next)        (playbooks/*)       (gates)       findings, predictions,   (weekly, from
       ▲                                                 new questions             your feedback)
       └──────────── knowledge/ (findings, principles, open questions) ◄───────────┘
```

## Daily run (~1 session, 60–120 min of work)

**D0. Access and quota check (2 min).** Confirm the repo can be pushed, that search works
(Tavily, else WebSearch), and note anything blocked. If push is blocked, stop after D1 and
report the exact fix. Never do work that can't be saved (principle W1).

**D1. Sync and triage.**
`python tools/fly.py status` shows the queue, findings due for re-check and predictions
that have reached their resolve date. Resolve due predictions first: look up what happened,
then `fly.py resolve <id> --outcome hit|miss|partial --note "..."`. A miss that contradicts
a principle means editing PRINCIPLES.md today.

**D2. Pick one question.** `python tools/fly.py next` scores open questions as
profile weight × value × freshness, and every fifth run picks the least-covered tag instead
(exploration, so the loop doesn't narrow onto what it already knows). Before starting, read
any findings the command lists as related; don't redo finished work (W6).

**D3. Run the matching playbook** from `playbooks/`. Write the success criterion into the
run log *before* the work. Use subagents for source reading so raw pages stay out of the
main context.

**D4. Verify.** Every number gets a provenance label. Every citation is a URL retrieved in
this run. Simulations are rerun from a clean checkout. Anything unchecked is labelled
unverified in the output. Proof claims need a kernel check.

**D5. Write back (the step that makes it a flywheel).**
- 1–5 atomic findings: `fly.py add-finding --tag T --claim "..." --source URL|session --confidence low|med|high --recheck 90`
- Any dated forecast: `fly.py add-prediction --claim "..." --resolve-on YYYY-MM-DD --p 0.7`
- 1–3 follow-up questions the work raised: `fly.py add-question --tag T --value 1-5 "..."`
- `fly.py done <question-id> --output <link>`
- Log at `runs/YYYY-MM-DD.md`: question, criterion, result, verdict, what was learned.
- Commit and push. Publish the deliverable as an artifact only if it's for reading (playbook says).

**D6. Report** in five lines: question, verdict against criterion, top finding, what is
blocked, tomorrow's likely pick.

## Weekly synthesis (Sunday)

**W1. Digest.** `fly.py digest --days 7 > digests/YYYY-Www.md`: new findings by tag,
predictions resolved (hit rate so far), questions closed and opened.

**W2. Consolidate.** Merge findings that say the same thing; promote a finding to
PRINCIPLES.md when three or more runs support it; demote a principle when a resolved
prediction contradicts it.

**W3. Reweight the profile.** Raise a tag's weight by up to 0.03 when you engaged with its
output that week (replied, asked a follow-up, shared the artifact); lower it by 0.02 when
three outputs in a row got no response. Renormalise to 1.0 and note the change in PROFILE.md.

**W4. Calibration.** Report the Brier score over resolved predictions. If the loop is
overconfident (mean p on misses > 0.6), say so and widen future intervals.

## Rules that never bend

1. No invented data or citations. No upgrading `assumed` to `sourced` without a reference.
2. No work that can't be saved. Push before reporting.
3. Honest verdicts against the stated criterion: "3.7x, not 10x" is a good result.
4. One question per daily run. Depth beats breadth (W3).
5. Don't schedule more automation (PR check-ins, extra loops) without asking you.
6. Blocked for 3 days running on the same external dependency: pause the schedule and
   ask, rather than logging empty days.
