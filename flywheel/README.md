# Flywheel

A reusable loop for autonomous, ongoing research on the topics you care about. Each run
reads what earlier runs learned, answers one question well, and writes back findings,
forecasts and follow-up questions, so the next run starts further ahead.

Built on 2026-12-04 from a study of 300+ sessions, 200 artifacts and the two earlier loops
in `Skymeapple/AI-agents` (`research-lab`, `ai-radar`). It keeps what worked there (pre-registered
success criteria, a learnings file that rewrites the rules, provenance on every number) and
fixes what leaked (results stranded in temporary containers, no shared memory across sessions,
automation that ran on with nothing to do).

| File | Role |
|---|---|
| `PROFILE.md` | Your interest map with weights, how you ask, the quality bar |
| `PROTOCOL.md` | The daily run (D0-D6) and weekly synthesis (W1-W4) |
| `playbooks/` | Seven task types that recur in your history, with what worked |
| `knowledge/PRINCIPLES.md` | Cross-session lessons, each backed by several sessions |
| `knowledge/findings.jsonl` | Atomic claims with source, confidence and re-check date |
| `knowledge/predictions.jsonl` | Dated forecasts, resolved later for a calibration score |
| `knowledge/questions.jsonl` | The research queue |
| `knowledge/catalog.json` | Index of the 200 most recent artifacts by theme |
| `tools/fly.py` | Memory and scheduler (standard-library Python) |
| `schedules/` | Prompts for the daily and weekly scheduled runs |

## Use

```bash
python tools/fly.py status      # queue, due re-checks, predictions to resolve, calibration
python tools/fly.py next        # the question to work on now, and related findings to read
python -m pytest tests -q       # 9 tests
```

By hand, say "run the flywheel" in any session that has this repository. On a schedule, the
prompts in `schedules/` drive it. Add a question any time:
`python tools/fly.py add-question --tag math-formal --value 4 "..."`.

## How it compounds

1. **Memory.** Findings, principles and the queue live in git, not in a container.
2. **Selection.** `next` weighs your interests, the question's value and how recently that
   theme was worked, and every fifth run explores the least-covered theme.
3. **Correction.** Forecasts get resolve dates and a Brier score; a principle a resolved
   forecast contradicts is demoted.
4. **Personalisation.** Weekly, tag weights move toward what you engaged with.
