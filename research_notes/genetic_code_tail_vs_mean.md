# The standard genetic code is beaten on worst-case damage by codes that match its average

Date: 2027-01-02. Code, pre-registrations and archived output: `research/gcode-tail/`.

Provenance tags: `[SOURCED]` = from a named reference, loaded from a package
rather than typed; `[OBSERVED]` = computed here; `[ASSUMED]` = a judgement call
with its rationale stated; `[LIT]` = attributed to a paper found by search.

## Question

Since Woese (1965) and Haig & Hurst (1991) the structure of the standard genetic
code (SGC) has been read as minimising the **average** physicochemical damage of
single-nucleotide substitutions. Textbooks, and Nonacs & Nonacs 2025 explicitly,
instead emphasise avoidance of **catastrophic** errors. Nobody found in the
literature search had separated the two.

> **Conditional on how extreme the SGC is on the mean damage of single-nucleotide
> substitutions, is it also extreme in the tail of that damage distribution?**

Predictions and pass/fail criteria were fixed before any result was computed:
`PREREGISTRATION.md`, and `PREREGISTRATION2.md` for the follow-up.

## Answer

No. The code is far better than chance on the mean and, conditional on that
mean, **worse** than almost all of its mean-matched peers on the worst case.

### On the field's own ruler

`[SOURCED]` Woese polar requirement — Woese C.R., *Naturwissenschaften* 60:447-459
(1973), PMID 4588588, AAindex1 `WOEC730101`. `[OBSERVED]` N = 10^7
block-preserving random codes (Freeland-Hurst Space 0: the 20 amino acids
permuted over the SGC's 20 codon blocks, stops fixed), sense-to-sense
substitutions. Band = codes whose mean is within +-2% of the SGC's. `cmax` = mean
over the 61 sense codons of the largest damage among that codon's neighbours.

| damage | SGC mean rank | band n | band codes with a **better** worst case | SGC `cmax` vs band median |
|---|---|---|---|---|
| abs difference in polar requirement | 2.17e-05 | 592 | **89.5%** | 4.485 vs 4.223 |
| squared difference, i.e. MS0 | 1.36e-04 | 1614 | **98.1%** | 22.48 vs 19.36 |

**Sanity check against the literature**: MS0 is exactly Haig & Hurst's (1991)
statistic and they reported the SGC beating all but 2 of 10,000 random codes,
i.e. a rank near 2e-4. This pipeline independently gives 1.36e-04 on 10^7 codes.
That `[LIT]`/`[OBSERVED]` agreement on the established number is the main
evidence that the machinery is right.

### Across 530 published scales

`[SOURCED]` AAindex1 (Kawashima & Kanehisa), via the `aaindex` package: 548 of
566 scales have complete, non-constant values for the 20 amino acids after
excluding, by keyword, those derived from observed substitutions, mutability or
the code itself (circular - Di Giulio 2001 `[LIT]`). `[OBSERVED]` N = 2e5:

| stratum | n | median fraction of mean-matched codes with a better worst case | >0.50 |
|---|---|---|---|
| all testable scales | 530 | 0.810 | 81% |
| scales with SGC mean rank < 0.05 | 174 | 0.898 | 84% |
| scales with SGC mean rank < 0.01 | 95 | **0.915** | **91%** |

The effect is *stronger* on exactly those scales where the code's average-case
optimality is most pronounced. This is the answer to the objection that has
dogged the field since Haig & Hurst found the conclusion flipping between polar
requirement and charge: it does not turn on the choice of ruler.

### Mistranslation weighting does not overturn it

`[ASSUMED]` Freeland & Hurst's weights `[LIT]` could not be obtained, so the
plausible region was swept instead of invented: per-position weights with
w2 <= w1 <= w3 = 1 (position 2 least error-prone, 3 most) and
transition:transversion kappa in [1,6], crossed with a family of rulers built
from hand-checkable side-chain features. `[OBSERVED]` 150 settings: among rulers
where the SGC's mean rank is < 0.01, 96% still show a majority of mean-matched
codes with a better worst case. Insensitive to transition bias (Spearman of the
fraction against kappa = -0.04); stronger under first-position weighting (+0.52).

### No trade-off is being paid for

`[OBSERVED]` A code annealed to minimise **mean** damage also lands at worst-case
rank 0.0000, in every metric and null tested. So in this code space the
mean-optimal code is *also* worst-case-optimal: the SGC's worst-case mediocrity
is not the price of its average-case optimality. Novozhilov, Wolf & Koonin (2007)
`[LIT]` showed the SGC sits "about half way" up a typical optimisation path; this
says the missing half is concentrated in the worst case.

### The worst cases themselves

`[OBSERVED]` Under Kyte-Doolittle hydropathy, the SGC's largest single-nucleotide
damages are `ATA` Ile <-> `AGA` Arg (|dKD| 9.0), `AAA` Lys -> `ATA` Ile (8.4) and
`CTN` Leu -> `CGN` Arg (8.3). The Leu/Arg case is systematic: it is the whole
second-position U<->G step between the CUN and CGN blocks. **0 of 61** sense
codons have a fully synonymous neighbourhood, so degeneracy protects no codon
completely.

## What is *not* established: localisation to particular residues

An earlier version of this note claimed the deficit is "carried by Arg and Ser".
That claim does not survive its own tests and is withdrawn. Leave-one-amino-acid-out
(bar one residue from ever being the worst-case culprit, keep the mean unchanged):

| setting | residue that collapses the effect most | residues that alone push it below 0.5 |
|---|---|---|
| polar requirement, squared (MS0) | Val (0.566) | **none** |
| polar requirement, absolute | **Arg** (0.392) | Arg, Val |
| Kyte-Doolittle | **Leu** (0.177) | Leu |
| side-chain composition | **Arg** (0.117) | Arg |
| 20 sampled synthetic rulers | Arg 9/20, Ser 7/20, Pro 2, Leu 1, Cys 1 | always >=1, median 3 of 20 |

So: under the synthetic family and absolute polar requirement the deficit is
localised, usually to Arg; under MS0 - the literature's own statistic - **no
single residue suffices** and the deficit is diffuse. Squaring amplifies large
differences and spreads which pairs qualify as "worst", which plausibly explains
the split. Arg is the most frequently implicated residue across settings, and
that is all the evidence supports.

`[OBSERVED]` The evolutionary reading of the localisation was also tested and
failed (`PREREGISTRATION2.md`, `variants.py`). Across the 26 NCBI variant tables:
28 sense-codon reassignments, 14 (50.0%) in the SGC's Arg/Ser blocks against a
19.7% null share - but almost all of that is one recurrent event, AGA/AGG Arg
reassignment in 7 mostly-related mitochondrial tables; de-duplicated to 13
distinct events the share is 38.5% on tiny n with no phylogenetic correction.
Ser-block codons are never the *source* of a reassignment, only the destination.
And the risky prediction - that variants move the worst case more than the mean -
is **refuted**: median |z_mean| 0.302 against |z_worstcase| 0.207, worst moving
more in only 8 of 26 tables, with every |z| under 0.8 null SD.

## What this contradicts

- `[LIT]` Nonacs & Nonacs 2025, *J Mol Evol* 94(1):164-176 (PMID 41420685), whose
  Catastrophic Mutation Minimisation Hypothesis holds that minimising catastrophic
  mutations set the codon assignments. Their cost is a network-wide **sum** with
  catastrophic classes weighted high - still a mean. On a statistic that separates
  tail from mean, the code goes the other way.
- The textbook reading that the code's structure buffers the *most* damaging
  substitutions. Beyond what its average-case optimality already implies, it does not.

Consistent with selection on average error load alone, plus the frozen-accident
component of Koonin & Novozhilov's synthesis `[LIT]`.

## Limits

1. Uniform weighting in the headline tables; the weighted analysis is the swept
   family, not Freeland & Hurst's actual weights.
2. `cmax` is one operationalisation of "tail". `F90` (fraction above a
   code-independent threshold) agrees under some rulers and not others; only
   `cmax` was consistent, and that choice is not independently justified.
3. Space 0 holds stop codons fixed and so cannot test stop placement at all. A
   mobile-stop null was added and the direction held, but it is not validated.
4. `[ASSUMED]` His net charge taken as 0 at pH 7.4 in the composition ruler.
5. Two bugs were found and fixed in the course of this: barring residues with
   `-inf` degenerated the statistic to a uniform 0.0000, and `run2.py` parsed
   `sys.argv` at import. Both are documented; a rerun showing a jackknife table
   constant across residues has hit the first.
6. A pre-registered positive control **failed** its discrimination requirement:
   because the mean-optimal code is also worst-case-optimal, the statistic cannot
   separate the two objectives *at the optimum*. The result is therefore about
   where the SGC sits on the path, not about which objective was selected on.

## This is not a solved Nobel-level question

"Why this code table" remains open. What is here is one falsifiable, reproducible
finding with a stated scope, a literature number independently reproduced, two
refuted sub-hypotheses of my own, a failed control and two fixed bugs, all on the
record.

## Reproduce

```bash
pip install biopython numpy aaindex   # NOT added to this project's dependencies
cd research/gcode-tail
python3 -I aaindex_sweep.py 200000   # polar requirement + all 548 scales, ~20 min
python3 -I polar_deep.py 10000000    # conditional test on polar requirement, ~7 min
python3 -I polar_deep.py 10000000 sq # same, MS0 as Haig & Hurst
python3 -I diag.py                   # worst-case substitutions, band test, ~3 min
python3 -I run2.py 50000 200000      # 3 nulls x 4 metrics + annealed controls
python3 -I jackknife.py              # leave-one-out on two rulers
python3 -I robust.py 150             # swept ruler x mistranslation families
python3 -I robust_jack.py 20         # localisation across that family
python3 -I variants.py 30            # the 27 natural codes
```
