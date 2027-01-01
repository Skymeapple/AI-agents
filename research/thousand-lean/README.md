# The gaps of the "1000+ theorems" list in Lean

Mathlib's `docs/1000.yaml` (v4.37.1) lists 1199 theorems that have a Wikipedia article. 949 of them name
neither a declaration nor an external link. This project works them off.

- `list.csv`: the 949 entries (Wikidata id, title), extracted from the yaml file.
- `triage.csv`: first classification of every entry: `mathlib` (33) and `here` (19, proved in
  `../undergrad-lean` or `../discipline-lean`) name declarations that were checked; `near` (474) and `large`
  (374) are an AI agent's judgement of the work needed, not a measurement; `unclear` (49) titles do not
  determine a mathematical statement.
- `entries/*.csv`: the registry that counts. `proved` and `mathlib` need declarations that pass the audit;
  `partial` and `open` say in the note what is missing.
- `Thousand/`: the Lean proofs. `python check.py` builds everything and audits every named declaration; only
  propext, Classical.choice and Quot.sound are allowed as assumptions.

The list gives titles only. Which statement a title stands for is our reading, given in the docstring and the note.
The statements are written and reviewed by AI agents; no human expert has checked them.
