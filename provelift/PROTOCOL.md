# Protocol, written before any test-split program was translated

## Question

Does a migration agent get better by learning from a prover's verdicts, and
how much of that comes from the evidence rather than from general advice?

## What had been seen when this was written

The checker was developed on `routine_dev` (24 programs) and `hard_propose`
(10). On those, in pilots with a slightly different prompt:

- `claude-haiku-5-5`, first attempt: 22/24 routine proved, 0 refuted. Hard: 6/10
  proved with the final checker, 0 refuted, 4 undecided.
- `claude-haiku-4-5`, first attempt: 0/10 hard proved, 9 refuted, 1 unreadable.

So the learning question is asked of `claude-haiku-4-5`, which has room to
improve. `claude-haiku-5-5` without notes is the comparison with simply using
a newer model. The checker is frozen from here; its source hash is stored with
the results.

## Corpus

Written by another model (`claude-sonnet-5-6`) from a specification that does
not mention the checker. 96 programs: 60 routine, 36 hard (the specification
asks for calculations that depend on COBOL's arithmetic rules). 93 are in the
supported subset and were split at random with a fixed seed: `corpus/split.json`.

## Arms on `hard_test` (16 programs, up to 2 repairs)

| Arm | Model | Notes in the prompt | Feedback after a rejection |
|---|---|---|---|
| base | 4.5 | none | counterexample |
| blind | 4.5 | none | only that a difference exists |
| learned | 4.5 | evolved from prover verdicts on the training split | counterexample |
| prior | 4.5 | written by the same teacher model with no evidence | counterexample |
| newer | 5.5 | none | counterexample |

First attempts are drawn twice for base, learned and prior; repairs follow the
first draw only. `base` and `blind` share first attempts.

Notes evolve for at most 3 generations. A candidate replaces the current notes
only if it raises the number of first-attempt proofs on `hard_gate` (8 programs,
2 draws each), which the notes' author never sees.

`routine_test` (35 programs), first attempt only: base, learned, newer.

## Measures

- Primary: share of first attempts proved, learned minus base, on `hard_test`.
- Secondary: learned minus prior; proved after repairs, base minus blind.
- Interval: 95% bootstrap over programs. Test: exact sign-flip over program
  means, two-sided. 16 programs can only show large effects; a null result here
  is not evidence of no effect.
- `unknown` counts as not proved. Refuted and unknown are reported separately.

## Audit of the checker

Every translation reported as proved is compiled and run with the original
under cobc and the JVM on 1,000 fresh inputs. One disagreement means the checker
is unsound, and will be reported as such.

Every first attempt the checker refuted is also run on 1,000 uniformly random
inputs, to count how many wrong translations such a test would have passed.

## Amendment 1, before any test-split program was translated

The first learning run was stopped after one generation. Its notes recommended
`BigDecimal.TEN.pow(n)`, which the checker could not read, so 13 of 16 gate
attempts came back unreadable rather than right or wrong. The author of the notes
had never been told which Java the prover reads. Two changes:

- The authors of both the learned and the prior notes are now given the same
  description of the readable subset as the translator.
- The checker reads `pow` with a constant and `break`, both seen in
  translations of the training split. Java calibration was repeated with them.

That run scored 0/16 on the gate without notes and 0/16 with them. The arms,
splits, measures and number of generations are unchanged.

## Amendment 2, before any test-split program was translated

The second learning run was also stopped after one generation (gate 0/16 again).
The notes now suggested helpers such as `fit(v, 2, "1000")` that build the
modulus from a text parameter: ordinary Java, inside the described subset, and
unreadable to the checker, which only accepted a literal in place. The checker
now follows constant strings through parameters, and allows helpers overloaded
by arity. No prompt changed.

Re-checking that run's stored translations with the wider reader, with the gate's
16 attempts: no notes, 0 proved; with notes, at least 2 proved and most others no
longer refuted. Because many attempts on hard programs end `unknown`, one
secondary measure is added: the share of first attempts with no difference found
(`proved` or `unknown`). The primary measure stays as it was.

## After the experiment: a wider reader

All results above were produced by the checker of commit `be7291b`. The reader
was later extended (text, groups, tables, REDEFINES, byte views, GO TO and more)
and the translator's description of the readable Java with it, so a rerun will not
reproduce the stored numbers. The 326 distinct translations stored as proved or
refuted were checked again with the extended version: all 156 proofs stand, 168 of
170 refutations stand, and 2 refutations of one program (H2-PROPSETL) ended
`unknown` in that run. An earlier run of the extended version refuted all 170 and
left 1 proof `unknown`, so verdicts near the time limit vary with machine load.
No verdict moved between proved and refuted.

Outside steps were added after that. Checked once more with that version, all 156
proofs and all 170 refutations stand.

Text inputs then became all 256 byte values instead of printable ASCII, LOW-VALUE
and HIGH-VALUE, and the prompt says so. Checked again with that version, all 156
proofs and all 170 refutations stand.

FUNCTION (TRIM, UPPER-CASE, LOWER-CASE, LENGTH) and STRING were added next, with
a further way to prove terms about text. The prompt describes them only for a
program that uses them, which none of the experiment's does. Checked again with
that version, all 156 proofs and all 170 refutations stand.
