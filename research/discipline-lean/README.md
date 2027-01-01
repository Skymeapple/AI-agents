# Core theorems of the other disciplines

No accepted list of "theorems that undergraduate physics, chemistry, biology, … should have proved"
was found (see `reports/Formal verification by discipline.md`), so a completion rate could not even be
computed. `list.csv` is a proposal for such a list. **The selection is ours (`assumed`), not taken from a
syllabus**; each row states what has to be proved, so that a proof can be compared with it.

What is proved is mathematics: that a conclusion follows from a model. Whether the model describes
nature, patients or markets is not something a proof can show.

`entries/*.csv` records the state of each row with the statuses of `../undergrad-lean` (`mathlib`,
`proved`, `partial`, `open`); only the first two count as done.

## Check

The Mathlib build is shared with `../undergrad-lean`; run `lake exe cache get` there first.

```bash
python check.py
```

The statements have not been reviewed by a human expert of the discipline.
