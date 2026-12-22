# EU legal acts, structurally encoded in Lean 4

**This is not a formalisation of all EU law, and it does not verify what the law
means.** It encodes the *structure* of the EU acts in one public dataset and has
Lean's kernel prove or refute ten consistency properties for each act.

- **Encoded:** 117,328 regulations, directives, decisions, ECSC general decisions
  and recommendations, 1971 to 2022. Nearly all have date metadata; 94,148 have text, and
  93,717 of those have recognisable articles (383,384 articles).
- **Verified:** 117,328 kernel-checked theorems, one per act, 0 rejected, no
  axioms, no `sorry`, no `native_decide`.
- **Failures:** 4,714 failed checks in 4,443 acts, plus 10,206 acts that take
  effect before their adoption date, which is counted but is not a defect.

## What is missing

- Obligations, conditions, exceptions, definitions' content: none of it is encoded.
- The Treaties, case law, international agreements, other act types, consolidated
  versions, annexes, acts before 1971 and after the dataset ends.
- Text of 23,180 acts the dataset has only as PDF (21,699) or not at all. For these
  only the date properties are checked.
- Paragraphs and internal references are not judged in articles that amend other
  acts, because the numbers there belong to the other act.

## Method

1. `fetch.py` downloads metadata and HTML from Zenodo record
   [8174176](https://doi.org/10.5281/zenodo.8174176) (Moodley, Brandsma,
   Blom-Hansen; CC BY 4.0), which was taken from EUR-Lex.
2. `extract.py` reads out article numbers, paragraph numbers, cross-references,
   citations, defined terms and the signature date. Quoted amendment text is skipped,
   and an ambiguous heading is read in the act's favour.
3. `encode.py` writes each act as numbers and predicts the ten verdicts in Python.
4. `lean/EULaw.lean` defines the properties as propositions, with checkers proved
   equivalent. `fail_sound` turns a `fail` verdict into a proof that the property is false.
5. `lean/Load.lean` adds every act as a Lean definition, with a theorem stating its
   verdicts. The kernel computes them again, including citation lookups in a search tree
   of all 117,328 acts.
6. `classify.py` assigns each failure a probable cause. This step is a heuristic
   in Python, not a proof.

A theorem says something about the *encoded* act. Whether the encoding matches the
published act depends on the extractor, which is not verified.

## Verdicts (proved by the kernel)

| Property | Applicable | Pass | Fail |
|---|---|---|---|
| Articles are numbered 1, 2, 3, … | 93,717 | 93,488 | 229 |
| Paragraph numbers follow outline order | 21,650 | 21,184 | 466 |
| Internal references name an existing article | 10,892 | 10,619 | 273 |
| … and an existing paragraph or point | 5,565 | 5,385 | 180 |
| Cited acts exist in the registry | 87,314 | 85,292 | 2,022 |
| Cited acts were not adopted later | 87,314 | 86,979 | 335 |
| No term defined twice in an article | 2,779 | 2,773 | 6 |
| Signature date equals recorded adoption date | 92,805 | 92,105 | 700 |
| Entry into force is not after expiry | 88,671 | 88,168 | 503 |
| *Not retroactive (observation, often lawful)* | 112,860 | 102,654 | 10,206 |

## Failures by probable cause

| Property | Probable cause | Count |
|---|---|---|
| Article numbering | gap: no such heading in the digitised text | 85 |
| | our extractor missed a heading that is there | 71 |
| | same number used twice | 55 |
| | out of order, or lettered article | 11 |
| | stray high number, often quoted text | 7 |
| Paragraph numbering | our extractor missed a number that is there | 314 |
| | gap in the digitised text | 71 |
| | first paragraph has no number | 54 |
| | same number used twice | 25 |
| | out of order | 2 |
| Article references | number fits the Treaties or a parent act that the sentence does not name | 96 |
| | past the last article | 88 |
| | the target article is missing from the numbering (knock-on) | 50 |
| | our extractor missed a heading | 39 |
| Paragraph references | the article has no numbered paragraphs or points | 108 |
| | that number is missing inside the article | 46 |
| | past the last paragraph | 26 |
| Citation exists | no such act, cited by at most 2 acts (misprint or missing record) | 829 |
| | at least 3 acts cite it, so the *metadata* probably lacks it | 620 |
| | number exists only as another type of act | 562 |
| | impossible: numbered in a later year than the citing act | 11 |
| Citation not later | adopted up to a year later (companion or forthcoming act) | 291 |
| | metadata adoption date too early | 31 |
| | impossible: adopted more than a year later | 13 |
| Definitions | same term defined twice in one article | 6 |
| Signature date | one day apart | 332 |
| | 2 to 31 days apart | 216 |
| | same day and month, different year | 78 |
| | more than 31 days apart | 73 |
| | impossible calendar date | 1 |
| Expiry | expired before it was adopted | 354 |
| | expired between adoption and entry into force | 149 |

Every failed check, with detail, is in [`failures.csv`](failures.csv).

## How far to trust the categories

A `fail` is a certain statement about the encoding and only a lead about the law.
A random sample was read by hand against the source text (one reader, small samples):

| Category | Genuine in the digitised text |
|---|---|
| Article gap | 10 of 12 |
| Article number used twice | 5 of 12 |
| Paragraph gap | about 2 of 8 |
| Paragraph number used twice | 1 or 2 of 5 |

Examples: Decision 97/767 goes from Article 9 to 11; Regulation 698/2003 has two
Articles 3; Regulation 1102/89 heads one article "Artikel 8"; Regulation 2965/82 has
"Artice 3". These are defects of the EUR-Lex text in the dataset and may not be in the
printed Official Journal. The other categories were looked at but not scored.
The metadata lacks some major acts, such as Regulations 1272/2008 and 1126/2008.

## Running it

Needs Python 3 and Lean 4.24.0 on `PATH` (no Mathlib), and downloads about 0.7 GB.

```bash
EULAW_WORK=/some/empty/dir ./run.sh
```

`negative_control.sh` then falsifies one verdict in each of 200 acts; the kernel
rejects all 200. `audit.py SEED N 0,1,2` prints random failures for review.
