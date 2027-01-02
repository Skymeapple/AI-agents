# The genetic code’s worst-case deficit is carried by Arg and Ser, not by its architecture

Date: 2027-01-02. Code and archived output: `research/gcode-tail/`.

Tags used below: `[SOURCED]` = value from a named reference, loaded from a
package rather than typed; `[OBSERVED]` = computed here from data in this repo's
sense of the word; `[ASSUMED]` = a judgement call, rationale stated;
`[LIT]` = claim attributed to a paper found by literature search.

## Question

Since Woese (1965) and Haig & Hurst (1991) the structure of the standard
genetic code (SGC) has been read as minimising the **average** physicochemical
damage of single-nucleotide substitutions. Textbook accounts, and a recent
explicit hypothesis, instead emphasise avoidance of **catastrophic** errors.

> **Conditional on how extreme the SGC is on the mean damage of single-nucleotide
> substitutions, is it also extreme in the tail of that damage distribution?**

The prediction and the pass/fail criteria were written down before any result
was computed: `research/gcode-tail/PREREGISTRATION.md`.

## Answer

No — and the deviation has a sign. Under rulers that are independent of the
code, the SGC is in the top ~0.3–0.5% of block-preserving random codes on mean
damage, but sits at the **median** on per-site worst-case damage, and is beaten
on worst-case by 96–100% of the random codes that match its own mean.

`[OBSERVED]` N = 10^6 random codes, Freeland–Hurst "Space 0" null (the 20 amino
acids permuted over the SGC's 20 codon blocks, stops fixed), sense-to-sense
substitutions, uniform weighting. `cmax` = mean over the 61 sense codons of the
largest damage among that codon's single-nucleotide sense neighbours.
Band = random codes whose mean damage is within ±2% of the SGC's.

| amino-acid distance | mean rank | `cmax` rank | band n | band codes with **better** worst case | SGC `cmax` vs band median |
|---|---|---|---|---|---|
| Kyte–Doolittle hydropathy | 3.10e-03 | 0.488 | 4267 | **99.39%** | 6.321 vs 5.572 |
| side-chain composition + charge | 5.15e-03 | 0.734 | 12018 | **100.00%** | 3.459 vs 3.089 |
| Risler 1988 (structure) | 3.97e-04 | 0.022 | 944 | **96.19%** | 2.849 vs 2.734 |
| McLachlan 1971 (chemical) | 0.00e+00 | 0.000 | 0 | not testable | — |

Direction is the same under the two nulls that let stop codons move, and whether
or not nonsense substitutions are scored (`research/gcode-tail/out/`).

### The finding does not rest on a forced trade-off

`[OBSERVED]` A code annealed to minimise **mean** damage also lands at
`cmax` rank 0.0000 — in every metric and every null tested. So in this code
space there is no mean/worst-case trade-off to pay for: the mean-optimal code is
also worst-case-optimal. The SGC's residual sub-optimality is therefore
concentrated almost entirely in the worst case, not spread across it.

That is the substance of the result. Novozhilov, Wolf & Koonin (2007) `[LIT]`
showed the SGC is "about half way" up a typical optimisation path. This says
*which coordinate the missing half lives in*.

### But the deficit is carried by one or two residues, not by the architecture

`[OBSERVED]` Leave-one-amino-acid-out: bar each amino acid in turn from ever
being the worst-case culprit, keep the mean statistic unchanged, redo the
band-matched test (`jackknife.py`, 300k codes per bar, `out/jackknife.txt`).

| barred | Kyte–Doolittle | composition |
|---|---|---|
| **Leu** | **0.177** | 0.980 |
| **Arg** | 0.721 | **0.117** |
| Ile | 0.908 | 1.000 |
| Ser | 0.943 | 0.970 |
| Gly | 0.991 | 0.951 |
| other 15 | 0.986 – 1.000 | 0.987 – 1.000 |

Barring Leu under hydropathy, or Arg under composition, collapses the effect
from ~0.99 to ~0.12–0.18; every other residue leaves it ≥0.90. So the SGC's
excess worst-case damage is **localised to the placement of one or two amino
acids**, and which one depends on the ruler. Both are the residues involved in
the worst substitutions above, and both reach hydrophobic blocks by the same
second-position U↔G step (CUN↔CGN, AUA↔AGA).

This was the adversarial review's main objection and it is substantially
upheld. The band-matched numbers above are still facts about the code, but
"the code's residual sub-optimality is concentrated in the worst case" must be
read as "…and that concentration is itself carried by Arg, and under hydropathy
Leu", not as a diffuse architectural property. The question that replaces it:
**is the worst-case deficit of the code entirely the price of where Arg and Ser
sit?** (Answered below, across the whole ruler family.)
Arg's codon allocation is already the standing exception in biosynthetic and
coevolution accounts of code expansion `[LIT]`, which makes this testable
against the late-addition hypothesis rather than merely suggestive.

### What the worst cases actually are

`[OBSERVED]` Under Kyte–Doolittle, the SGC's largest single-nucleotide damages:

| substitution | |ΔKD| |
|---|---|
| `ATA` Ile ↔ `AGA` Arg | 9.0 |
| `AAA` Lys → `ATA` Ile | 8.4 |
| `CTN` Leu → `CGN` Arg | 8.3 |

The Leu/Arg case is systematic, not incidental: it is the whole second-position
U↔G step between the CUN and CGN blocks. Also `[OBSERVED]`: **0 of 61** sense
codons have a fully synonymous neighbourhood, so degeneracy protects no codon
completely.

### Closing the two gaps: sweep the parameters instead of inventing them

Both admitted gaps — no Woese polar requirement, no mistranslation weighting —
are "the right constants cannot be obtained". Rather than invent them, the
plausible region was swept (`robust.py`, `out/robust.json`):

- **ruler family**: random non-negative weightings of seven amino-acid features,
  every one derivable from the side-chain structure and checkable by hand
  (atom counts, charge, aromaticity, H-bond donors, H-bond acceptors, Pro's
  ring constraint). `[ASSUMED]` weights, sampled, not chosen.
- **mistranslation family**: per-position weights with w2 <= w1 <= w3 = 1
  (position 2 least error-prone, 3 most) and transition:transversion
  kappa in [1, 6]. Worst case becomes the largest *weighted* per-channel risk.

`[OBSERVED]` 150 sampled (ruler x weighting) settings, N = 150k codes each:

| stratum | n | median fraction of mean-matched codes with a better worst case | >0.50 |
|---|---|---|---|
| all sampled rulers | 150 | 0.899 | 91% |
| rulers with SGC mean rank < 0.05 | 79 | 0.868 | 86% |
| rulers with SGC mean rank < 0.01 | 23 | 0.886 | 96% |

So mistranslation weighting does **not** overturn it, and the direction survives
the ruler family — but the magnitude does not: the ~0.99 seen under
Kyte-Doolittle is typically ~0.87-0.90. Transition bias is irrelevant
(Spearman of the fraction against kappa = -0.04); the effect is *stronger* when
first-position errors are weighted more (against w1, +0.52).

### Where the deficit actually lives: Arg and Ser

`[OBSERVED]` Repeating the leave-one-out across 20 independently sampled rulers
and weightings (`robust_jack.py`, `out/robust_jack.json`):

- In **20 of 20** settings, barring a **single** amino acid pushes the fraction
  below 0.5 — median 0.910 to 0.077, a median drop of 0.766.
- The number of residues whose single removal does this is **median 3 of 20**.
  A diffuse architectural property would give ~0; "any residue matters" would
  give 20.
- The load-bearing residue is **Arg in 9/20 and Ser in 7/20** settings (16/20
  together; a uniform argmin over 20 residues would put 2/20 on any named pair),
  then Pro 2, Leu 1, Cys 1.

This is the result, stated at the strength the evidence supports:

> **The standard code's worst-case deficit, relative to codes that match its
> average-case optimality, is not an architectural property. Across every ruler
> tested it is carried by a handful of residues, and predominantly by Arg and
> Ser.**

Those are exactly the two standing anomalies of code-evolution theory `[LIT]`:
Arg is the classic exception to biosynthetic and coevolution accounts and is
often argued to be a late addition, and Ser is the only amino acid with two
disjoint, non-adjacent codon blocks (UCN and AGY). The claim is therefore
testable against the late-addition hypothesis, and it predicted that variant
codes reassigning Arg or Ser codons should move the worst-case statistic
disproportionately to their effect on the mean. That prediction was tested
below and **failed**.

### Tested against the 27 natural codes — and mostly not supported

The late-addition reading above was a hypothesis, so it was tested.
Predictions fixed first in `PREREGISTRATION2.md`; run in `variants.py`,
output in `out/variants.txt`. Data: all NCBI translation tables `[SOURCED]`.

**P1 — are reassigned sense codons concentrated in the Arg/Ser blocks?**
`[OBSERVED]` 28 sense-codon reassignments across the 26 variant tables, 14 of
them (50.0%) in the SGC's Arg or Ser blocks against a 19.7% null share. The bet
(>=40%) is met on that count — but the pre-registered confound bites: the
concentration is almost entirely one recurrent event, **AGA/AGG Arg
reassignment, which recurs in 7 tables (5, 9, 13, 14, 21, 24, 33), all
mitochondrial and many closely related**. De-duplicated to 13 distinct
reassignments, the share is 38.5% — still about twice the baseline, but below
the bet, on n = 13, without phylogenetic correction.

A second thing the prediction got wrong: **Ser-block codons are never the source
of a reassignment, only the destination** (R→S, five times). Arg codons move
away; Ser is what they become. So the Arg half of the finding has suggestive
support and **the Ser half has none in this form**. That distinction was not in
the prediction and is a genuine correction to it.

**P2 — do variants move the worst case more than the mean?** `[OBSERVED]`
**Refuted.** Over 30 sampled rulers, median |z_mean| = 0.302 against median
|z_worstcase| = 0.207, and the worst case moves more in only 8 of 26 tables.
Also worth stating: every |z| is below 0.8 null standard deviations, so the
natural variants barely move either statistic — consistent with variant codes
retaining near-optimal placement `[LIT]`.

**So:** the Arg/Ser result stands as a statement about the *structure* of the
standard code, which is what the null analysis measures. The evolutionary
reading floated above — that the deficit is the price of late, loosely
constrained additions — does **not** get support from the variant codes, and
the one risky prediction it made is refuted. That interpretation should be
treated as open, and this note no longer advances it.

## What this contradicts

- `[LIT]` Nonacs & Nonacs 2025, *J Mol Evol* 94(1):164–176, "Avoiding
  Catastrophic Mutations Accurately Predicts Amino Acid to Codon Pairing"
  (PMID 41420685), argues that minimising catastrophic mutations set the
  codon assignments. Their cost is a **network-wide sum** with catastrophic
  classes weighted high — i.e. still a mean. On a statistic that isolates the
  tail from the mean, the SGC goes the other way.
- The textbook reading that the code's structure buffers the *most* damaging
  substitutions. On these rulers it does not, beyond what its average-case
  optimality already implies.

It is consistent with selection on average error load alone, and with the
frozen-accident component of Koonin & Novozhilov's `[LIT]` synthesis.

## Limits — read before using this

1. **The field-standard ruler was not tested.** Woese's polar requirement is the
   scale on which the "one in a million" result rests. Its values could not be
   obtained with provenance in this session (genome.jp blocked by network
   policy; search returned no table), so it was **not used** rather than typed
   from memory. Haig & Hurst `[LIT]` already showed the answer flips between
   polar requirement and charge, so this gap is material.
2. **No mistranslation weighting.** Freeland & Hurst's 1-in-10^6 headline
   `[LIT]` depends on weighting errors by known mistranslation bias. This
   analysis weights all 549 substitutions equally. Adding transition/
   transversion and codon-position weights could move the conditional picture
   and is the first thing to do next.
3. **One bug was found and fixed.** The first jackknife run barred residues with
   `-inf`, which made `cmax` degenerate (every code scored `-inf`) and returned
   a uniform, meaningless 0.0000. Masking with `0.0` is correct and is what the
   table above reports. Anyone rerunning this should check that the barred
   table is *not* constant across residues.
4. **`cmax` is one operationalisation of "tail".** The alternative tested here,
   `F90` (fraction of substitutions above a code-independent damage threshold),
   agrees under two metrics (0.81, 0.998) and not under a third (0.43). Only
   `cmax` was consistent. A tail statistic whose behaviour does not depend on
   the choice is still needed.
5. **Risler 1988 may be circular**, being derived from substitutions observed in
   structural alignments (Di Giulio 2001; Knight, per reviewer comment in
   Novozhilov et al.) `[LIT]`. PAM, BLOSUM, GONNET, DAYHOFF, BENNER and the
   GENETIC matrix were excluded for the same reason. Note that the two rulers
   most likely to be contaminated by observed substitution data (Risler,
   McLachlan) are exactly the two that make the SGC look *best*.
6. `[ASSUMED]` Net charge of His taken as 0 at pH 7.4.
7. The Space 0 null cannot test stop-codon placement at all, because it holds
   stops fixed. The mobile-stop null added here is a partial fix, not a
   validated one.

## This is not a solved Nobel-level question

"Why this code table" remains open. What is here is one falsifiable,
reproducible, scope-limited finding bearing on it, with its pre-registration,
its failed checks and its blocked inputs on the record.

## Reproduce

```bash
pip install biopython numpy   # NOT added to this project's dependencies
cd research/gcode-tail && python3 -I diag.py      # ~3 min, seeded, exact
cd research/gcode-tail && python3 -I run2.py 50000 200000
cd research/gcode-tail && python3 -I jackknife.py  # ~6 min
cd research/gcode-tail && python3 -I robust.py 150       # ruler x weighting sweep, ~7 min
cd research/gcode-tail && python3 -I robust_jack.py 20   # localisation across rulers, ~4 min
cd research/gcode-tail && python3 -I variants.py 30      # the 27 natural codes, ~3 min
```
