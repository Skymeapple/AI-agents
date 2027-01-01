# Closing the gaps in Mathlib's undergraduate list

Mathlib's [`docs/undergrad.yaml`](https://github.com/leanprover-community/mathlib4/blob/master/docs/undergrad.yaml)
lists undergraduate mathematics. 167 of its 566 entries name no Lean declaration
(`source_undergrad.yaml` is the copy used here). This project resolves them one by one, against
Lean 4.37.1 and Mathlib v4.37.1.

## Result

All 167 entries are resolved: 146 proved here, 21 found in Mathlib (the list is out of date). The
audit covers 803 declarations. The other 399 entries were audited too: 396 name a declaration, and the
3 that only link to a file are given declarations in `check_listed.py`. So every one of the 566
entries points to declarations that pass the audit.

This is not the same as "undergraduate mathematics is finished". Some entries cover the standard cases
only; the `note` column states the limit (for example no implicit multistep methods among
the numerical schemes, Green's theorem not for an arbitrary piecewise smooth closed curve, the Dirichlet problem solved on balls only).

## Registry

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
python check.py         # the 167 entries
python check_listed.py  # the 399 entries the list already fills
```

`check.py` builds the project, then asks Lean for every declaration named in the registry. Each must
exist, must not be an axiom, and may depend only on `propext`, `Classical.choice` and `Quot.sound`. The
run also contains controls (a `sorry`, a custom axiom, a theorem using it, a missing name) that must be
rejected.

What the check cannot do: confirm that a statement says what its entry means. Several entries
are a few words long and were read in one particular way; the `note` column gives the reading. The
statements were reviewed by AI agents that did not write them, and revised; they have not been
reviewed by a human mathematician.
