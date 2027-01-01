# Closing the gaps in Mathlib's undergraduate list

Mathlib's [`docs/undergrad.yaml`](https://github.com/leanprover-community/mathlib4/blob/master/docs/undergrad.yaml)
lists undergraduate mathematics. 167 of its 566 entries name no Lean declaration
(`source_undergrad.yaml` is the copy used here). This project resolves them one by one, against
Lean 4.37.1 and Mathlib v4.37.1.

`entries/*.csv` records each entry:

| status | meaning |
|---|---|
| `mathlib` | Mathlib already has it; the list is out of date. Declarations named. |
| `proved` | Proved here, in `Undergrad/`. |
| `partial` | Something real is proved or exists; the note says what is missing. |
| `open` | Not done; the note says what blocks it. |

Only `mathlib` and `proved` count as done.

## Check

```bash
lake exe cache get
python check.py
```

`check.py` builds the project, then asks Lean for every declaration named in the registry. Each must
exist, must not be an axiom, and may depend only on `propext`, `Classical.choice` and `Quot.sound`. The
run also contains controls (a `sorry`, a custom axiom, a theorem using it, a missing name) that must be
rejected.

What the check cannot do: confirm that a statement says what its entry means. Several entries
are a few words long and were read in one particular way; the `note` column gives the reading. These
statements have not been reviewed by a human mathematician.
