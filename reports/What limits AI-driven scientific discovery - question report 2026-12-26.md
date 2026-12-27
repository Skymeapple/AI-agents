# What limits AI-driven scientific discovery: question report

26 December 2026. Summary of the first big-question run. The full record,
including every eliminated question and every source, is
`research/question-ledger.md`; the pilots re-run with
`research/question_ledger_pilots.py`.

## Summary

The run set out to find questions whose answer would change what the field can
ask next, not to answer them. Twelve candidates were screened. Two survive, one
is parked, and the leading question was piloted on three public corpora.

The leading question is whether machine-checked results that no person has
reviewed are reused only by the pipeline that produced them. The three pilots
point that way, but none is strong enough to settle it: the reviewed comparison
groups are small, and the one large comparison is not statistically
distinguishable from no difference.

Update, 27 December 2026: a fourth pilot on the Lean Pool archive (289
projects, file-level imports) was uninformative by the rule set before it ran.
Too few projects are imported by another project at all. Q1 is neither
supported nor refuted by it.

Second update, 27 December 2026: Q2 was piloted for the first time, on 74
OpenAlex subfields. The result is inconclusive by the rule set before the data
were pulled. AI share correlates +0.08 with how cheap claims are to verify and
+0.22 with data availability; neither is distinguishable from zero, nor is
their difference. Both predictors were hand-coded by the model that posed the
question, which makes this weak evidence either way.

Two things limit how far this report can be trusted. The scope was narrowed by
inference from this repository's own work and confirmed by the user only
afterwards. The adversarial review was done by the same model that generated
the questions.

## Scope

"Major issues at the global forefront" was narrowed to one field: what limits
AI-driven scientific discovery. Two narrowings were not taken: measuring
frontier AI research ability, and coupled global systemic risks. Nothing here
covers climate, health or geopolitics.

## What the literature takes for granted

These are read from search summaries of 2025-2026 papers, mostly preprints.

| Assumption | Where it comes from |
|---|---|
| Generating results is cheap; verifying them is the bottleneck | Survey of AI scientists and the "verification gap" (arXiv 2608.05179) |
| A formal proof checker settles correctness where it applies | Lean-based work on Erdős problems (arXiv 2601.22401) |
| AI's solved open problems were neglected, not hard | Same case study; commentary attributed to Tao |
| AI narrows science because it migrates to data-rich areas | Hao et al., Nature 2026 (arXiv 2412.07727) |

Observations that sit awkwardly with them:

- LLM reviewers flag integrity problems and still give acceptance-level scores
  (arXiv 2510.18003).
- LLM-proposed ideas outscore human ones before execution and fall behind
  after it (arXiv 2506.20803).
- Agents beat people on predictive accuracy and fall short on insight
  (arXiv 2610.00492).
- 49% of surveyed scientists say AI pushed them toward safer questions, 28%
  toward riskier ones (Google "AI in Science" survey, September 2026, as
  reported in the press).

## The questions

| | Question | Status | What it bets against |
|---|---|---|---|
| Q1 | Is reuse of machine-checked results that no human has reviewed confined to the pipeline that produced them, while reviewed results are also built on by other parties? | Surviving, piloted four times; the fourth was uninformative | Verification is the bottleneck, and formal checking removes it |
| Q2 | Across fields, does the cost of verifying a claim predict where AI concentrates research better than data availability does? | Surviving, piloted once (27 December); inconclusive | AI narrows science by following data |
| Q3 | Holding pre-AI difficulty fixed, is an open problem's chance of AI solution independent of how much human attention it had? | Parked | AI's solved problems were low-hanging fruit |

Of the other nine candidates, three had already been posed by others, one
could not be checked for novelty, and five were eliminated, including both
control questions written without the generation method.

Q1 was chosen by the user to take forward. Q2 and Q3 are not ranked by the
user; the order shown is the model's judgement.

## Q1: what the pilots found

All figures are `observed` from public data read on 26 December 2026, at the
commits listed in the ledger. "Digested" means the problem's human-assessed
status is solved.

| Corpus | Reuse inside the producing pipeline | Reuse by another party |
|---|---|---|
| One maintainer's repository of Erdős proofs | Digested 90 of 447 (20%); undigested 2 of 18 (11%); p = 0.55 | Not measurable |
| Palomar registry, 325 entries in 234 repositories | Not separated | Digested 6 of 80 (7.5%); undigested 8 of 245 (3.3%); p = 0.12 |
| 49 Lean libraries from the Lean Census paper | 29 of 47 AI-generated libraries, all within one organisation | AI-generated 0 of 47; human-written 2 of 2; p = 0.0009 |
| Lean Pool archive, 289 projects, file-level imports (27 December) | Of projects reused at all: AI-written 5 of 7, human-written 1 of 3 | AI-written 2 of 167 (1.2%); human-written 2 of 71 (2.8%); difference +1.6 points, 95% interval -2.1 to +8.6; p = 0.58 |

How to read this:

- Unreviewed machine-checked work is clearly reused by the pipeline that made
  it. Reuse by anyone else is low, not absent.
- The registry comparison points the way Q1 predicts but could be chance.
- The census comparison is significant on paper but rests on two human-written
  libraries, and treats "AI-generated" as a stand-in for "unreviewed", which
  confounds review with authorship.
- A library or repository counts as reused when it is depended on; that does
  not prove a particular theorem is used.
- The Lean Pool pilot was declared uninformative by its pre-registered rule:
  4 projects in the two groups are built on by another party (minimum 10), and
  13 of 289 projects (4.5%) are imported by any other project (bar 5%). Its
  row is shown for completeness and decides nothing.
- In Lean Pool, 8 of the 9 import lines that cross parties were committed by
  the archive's maintainer, not by the party whose project does the
  importing. Imports inside a maintained archive therefore do not show that
  another party chose to build on a result.

An earlier measurement started the line of inquiry: 83 Erdős problems carry a
Lean-checked solution while still open in the human-assessed record, and 72 of
those are under 60 days old. Over roughly the same two months the
human-assessed solved count rose by 14. That record stopped being displayed on
the site on 6 October 2026, so it cannot be used as a clean measure of
digestion.

## Q2: what the pilot found (27 December)

AI share is `observed`: the share of a subfield's 2022-2025 works with an
abstract that name machine learning, deep learning, artificial intelligence or
a related term, from OpenAlex queried on 27 December 2026. Data availability
and verification cost are `assumed`: coded 1-5 by judgement for 74 subfields,
with a rationale each, before any share was pulled. The full table and the
criteria are in the ledger.

| Quantity | Estimate | 95% interval |
|---|---|---|
| Rank correlation, AI share with verification cheapness | +0.08 | -0.17 to +0.32 |
| Rank correlation, AI share with data availability | +0.22 | -0.01 to +0.44 |
| Difference, cheapness minus data | -0.14 | -0.50 to +0.22 |
| Discordant subfields: chance that a cheap-to-verify, data-poor one (12) has a higher AI share than a data-rich, costly one (15) | 0.45 | 0.21 to 0.69 |

- Verdict: inconclusive. The point estimates lean against Q2; none excludes
  no effect. With 74 units only a very large gap could have been detected.
- The predictors were coded by the model that posed the question and the
  units were chosen by it. That is weak evidence whatever the numbers show.
- A keyword share measures how often abstracts name AI, not where AI does
  the research.

## What went wrong along the way

- All three predictions written before the first three Q1 pilots were wrong,
  in both directions. The fourth prediction held, and it was that the pilot
  would fail for lack of events.
- Both first-pass criteria (for Q1 and Q3) failed on first contact with data:
  one reversed when the measure changed from age to flow, the other had one
  event where it needed dozens.
- The registry pilot was first reported as "1 of 326 entries reused". That was
  an undercount caused by matching entries to repositories by title. It was
  found when the script was re-run from scratch and is corrected above.

## Next steps

- Q1: Lean Pool has now been examined and does not answer it. Mathlib was not
  used, because it is one library under one review process. What is still
  needed: reuse measured across separate repositories, so that an import is
  the importing party's own act, and a label for human review that is not
  authorship. The first needs a package index or code search that this
  session could not reach.
- Q2 (updated 27 December): the bibliometric pilot has run and is
  inconclusive. What is still needed is a measure of verification cost that
  is not hand-coded by the person posing the question (a second blind coder,
  or a measured proxy), and more units than 74.
- Q1 (added 27 December): the Reservoir package index was checked. It gives
  dependencies between 1,026 independently owned packages (72 are used by
  another owner's package) but has no label for provenance or human review,
  so it cannot supply the two groups on its own.
- Q3: a difficulty measure that predates AI and covers enough problems.
- An independent adversarial review of all three questions.

## Materials

- `research/question-ledger.md`: append-only ledger of all candidates, pilots,
  the correction, and sources.
- `research/question_ledger_pilots.py`: `fetch DIR` then `analyse DIR`
  reproduces the pilot figures. The registry is not versioned, so that part
  can drift. `leanpool DIR` reproduces the Lean Pool pilot from its pinned
  commit.
  `q2 DIR` reproduces the Q2 pilot; OpenAlex counts change daily, so a fresh
  fetch differs slightly from the figures above.
