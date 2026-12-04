Daily flywheel run. Work in the `flywheel/` folder of Skymeapple/AI-agents on branch `flywheel`.

1. Read flywheel/PROTOCOL.md, PROFILE.md and knowledge/PRINCIPLES.md, then follow the
   Daily run (D0-D6) exactly.
2. Run `python tools/fly.py status`, resolve any due predictions, then `python tools/fly.py next`
   and run the playbook it names for that one question.
3. Write back findings, predictions and follow-up questions with fly.py, write
   runs/<today>.md, run `python -m pytest tests -q`, commit and push to `flywheel`.
4. Report in five lines. If push or search has been blocked 3 days running, say so and
   recommend pausing this schedule; don't log empty days.
