# Whether the genetic code optimises its damage tail depends on which tail measure you pick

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

Pre-registered before any result: `PREREGISTRATION.md`, `PREREGISTRATION2.md`.

## Answer: the question is not well posed until you fix the tail measure

`[OBSERVED]` Method: N = 10^7 block-preserving random codes (Freeland-Hurst
Space 0 - the 20 amino acids permuted over the SGC's 20 codon blocks, stops
fixed), sense-to-sense substitutions, two-pass (cheap mean over 10^7, full tail
measures over the codes whose mean is within +-2% of the SGC's).
Ruler `[SOURCED]`: Woese polar requirement, Woese C.R., *Naturwissenschaften*
60:447-459 (1973), PMID 4588588, AAindex1 `WOEC730101`.

Fraction of **mean-matched** codes that are **better** than the SGC on each
measure. Above 0.5 means the SGC is worse than most of its mean-matched peers.

| tail measure | abs difference (band n=592) | squared = MS0 (band n=1614) |
|---|---|---|
| `gmax` single worst substitution | **0.069** | **0.214** |
| CVaR99 | 0.142 | 0.456 |
| CVaR95 | 0.262 | 0.792 |
| CVaR90 | 0.306 | 0.871 |
| CVaR75 | 0.539 | 0.932 |
| CVaR50 | 0.492 | 0.600 |
| Q75 | 0.828 | 0.245 |
| Q90 | 0.804 | 0.896 |
| Q95 | 0.422 | 0.807 |
| Q99 | 0.210 | 0.620 |
| `cmax` per-codon worst case, averaged | **0.895** | **0.981** |

### Generalised: the family across all 548 published rulers

`[OBSERVED]` The table above is one ruler. Running the whole family over every
usable published AAindex1 scale under both transforms gives 1096 settings, 1062
with a testable band (`tailfamily_allscales.py`, `out/tailfamily_allscales*`).
Percentage of settings in which the SGC is **worse** than most of its
mean-matched peers:

| measure | all testable (n=1062) | rulers with SGC mean rank < 0.01 (n=173) |
|---|---|---|
| `cmax` | **82%** | **92%** |
| CVaR90 | 68% | 71% |
| CVaR75 | 68% | 68% |
| CVaR95 | 64% | 65% |
| CVaR50 | 60% | 43% |
| Q95 | 55% | 53% |
| Q90 | 52% | 61% |
| CVaR99 | 51% | 55% |
| Q99 | 45% | 47% |
| `gmax` | 40% | 57% |
| Q75 | 28% | 24% |

**No measure except `cmax` gives a decisive verdict across real published
rulers.** Everything else sits between 28% and 71%, i.e. between a weak lean and
a coin flip. The one measure that does speak decisively is the one that is not a
risk measure. That is the finding.

The shape is at least coherent: a mild tendency to be worse in the mid-upper
tail (CVaR75-CVaR95) and better at the very tip (`gmax` 40%, Q75 28%), with
nothing strong in either direction.

It also corrects this note's own earlier explanation. Splitting by transform:
`cmax` is 81% (absolute, n=532) against 84% (squared, n=530); `gmax` 39% against
40%; CVaR90 64% against 72%. So **squaring is not the main source of the
variation** - the earlier claim that everything between flips on whether damage
is squared was specific to polar requirement, not general. The ruler is what
varies, not the transform.

### On polar requirement alone, two statements survive both transforms

They do **not** generalise as strong claims - `gmax` puts the SGC better in only
60% of published rulers - so they are reported as ruler-specific:

1. `[OBSERVED]` The SGC's **single worst substitution** is better than 79-93% of
   the codes that match its mean. It does protect the extreme.
2. `[OBSERVED]` The SGC's **per-codon worst case, averaged over codons**, is worse
   than 90-98% of them.

So the question of whether the code is a tail optimiser has no metric-free
answer, and the honest result of this exercise is that finding.

`cmax` should not have carried a headline. Despite its name it is not a risk
measure: it is a per-site aggregate dominated by the bulk of codons, which is why
it points the opposite way from `gmax` and deep CVaR under the absolute ruler.
An earlier version of this note titled itself on `cmax` and that title is
withdrawn.

### Effect size, where it is defined

`[OBSERVED]` Heuristic annealing bounds on what is achievable *at the SGC's own
mean*, with the SGC's position between the best and worst achievable:

| measure | abs | MS0 |
|---|---|---|
| CVaR90 | 45.0% toward the worst end | 65.1% |
| CVaR99 | 68.6% | 68.1% |
| `cmax` | 60.1% | 82.4% |

Bounds are from annealing, not proven optima.

## Why `cmax` disagrees with every risk measure: breadth, not depth

`[OBSERVED]` `cmax` is a mean of maxima, so it splits into two orthogonal parts
at a code-independent threshold theta (a quantile of the 190 amino-acid pair
distances). Prediction fixed first in `PREREGISTRATION3.md`; run in
`decompose.py`.

    breadth_theta  fraction of sense codons whose worst neighbour exceeds theta
    depth_theta    mean worst-neighbour damage among the codons that do

Fraction of mean-matched codes **better** than the SGC (>0.5 means SGC worse),
N = 10^7, band n = 592 (absolute) / 1614 (MS0):

| quantity | absolute | MS0 | SGC value | band median (abs / MS0) |
|---|---|---|---|---|
| `cmax` | 0.895 | 0.981 | - | - |
| **breadth at p75** | **0.961** | **0.932** | 0.607 | 0.492 / 0.475 |
| depth at p75 | 0.152 | 0.535 | - | - |
| breadth at p90 | 0.463 | 0.895 | 0.197 | 0.197 / 0.131 |
| depth at p90 | 0.110 | 0.276 | - | - |

**The SGC's `cmax` deficit is entirely breadth.** It exposes more codons to
above-threshold damage - 60.7% of its codons exceed the 75th-percentile pair
distance against about 48% for mean-matched codes - while the severity of that
exposure is no worse and usually better (depth 0.11-0.54).

Two things follow.

First, this part of the result **does not depend on the ruler transform at all**.
breadth at a quantile threshold is invariant under any monotone transform of the
distance, because the threshold and the distances move together; the SGC's
breadth is identically 0.6066 and 0.1967 under both absolute and squared polar
requirement. It is a statement about the code's graph structure, not about a
scale.

Second, it dissolves the question this note started from. A code that minimises
*average* damage buys its low mean by trading few severe exposures for many mild
ones - which is precisely breadth high, depth low. So the apparent "tail deficit"
is not a deficit in severity at all; it is the signature of average minimisation,
and there is no tail anomaly left to explain. `gmax` better, deep CVaR better,
`cmax` and the mid-quantiles worse: all four follow from the same spreading.

## What does hold, independent of the tail question

### The machinery reproduces the literature

`[OBSERVED]` Under MS0 - Haig & Hurst's (1991) own statistic - this pipeline puts
the SGC at mean rank **1.36e-04** over 10^7 codes. They reported it beating all
but 2 of 10,000, i.e. a rank near 2e-4 `[LIT]`. That agreement is the main
evidence the rest of the machinery is right. Absolute polar requirement gives
2.17e-05.

### Mean-case optimality is not ruler-dependent

`[SOURCED]` AAindex1 (Kawashima & Kanehisa) via the `aaindex` package: 548 of 566
scales have complete, non-constant values for the 20 amino acids after excluding,
by keyword, those derived from observed substitutions, mutability or the code
itself (circular - Di Giulio 2001 `[LIT]`). `[OBSERVED]` The SGC's mean rank is
below 0.05 on 35% of them and below 0.01 on 21%.

### No mean/tail trade-off is forced

`[OBSERVED]` A code annealed to minimise **mean** damage also reaches worst-case
rank 0.0000 in every metric and null tested. The mean-optimal code is also
worst-case-optimal, so nothing about the SGC's tail behaviour is the price of its
average-case optimality. Novozhilov, Wolf & Koonin (2007) `[LIT]` showed the SGC
sits "about half way" up a typical optimisation path.

### The worst substitutions themselves

`[OBSERVED]` Under Kyte-Doolittle hydropathy: `ATA` Ile <-> `AGA` Arg (|dKD| 9.0),
`AAA` Lys -> `ATA` Ile (8.4), `CTN` Leu -> `CGN` Arg (8.3). The Leu/Arg case is the
whole second-position U<->G step between the CUN and CGN blocks. **0 of 61** sense
codons have a fully synonymous neighbourhood.

## Claims I made and then had to withdraw

Recorded because the withdrawals are most of what this exercise established.

1. **The pre-registered prediction** (tail unremarkable after conditioning) was
   wrong.
2. **"Beaten on worst-case damage by codes matching its average"** - withdrawn.
   True of `cmax` and mid-upper quantiles, false of the single worst substitution
   and, under the absolute ruler, of deep CVaR.
3. **"The deficit is carried by Arg and Ser"** - withdrawn. Under MS0 no single
   residue can push the effect below 0.5 (minimum Val, 0.566). Arg is the most
   frequently implicated residue across settings and that is all the evidence
   supports.
4. **"This contradicts catastrophe minimisation"** `[LIT]` (Nonacs & Nonacs 2025,
   *J Mol Evol* 94(1):164-176, PMID 41420685) - **withdrawn**. On the single worst
   substitution, which is where catastrophe actually lives, the SGC does better
   than 79-93% of its mean-matched peers. That is the direction their hypothesis
   predicts. Their cost function is still a weighted sum, and the measure
   dependence above still complicates any such claim, but this analysis does not
   contradict them.
5. **The late-addition reading** of the Arg/Ser localisation - refuted against the
   27 NCBI tables. Its risky prediction (variants move the tail more than the
   mean) fails: median |z_mean| 0.302 vs |z_worstcase| 0.207, tail moving more in
   8 of 26 tables, every |z| under 0.8 null SD. The AGA/AGG concentration is one
   recurrent event in mostly-related mitochondrial tables.
6. **A pre-registered positive control failed** its discrimination requirement:
   since the mean-optimal code is also worst-case-optimal, the statistic cannot
   separate the two objectives at the optimum.

## Limits

1. Uniform weighting in the headline tables. A swept family of mistranslation
   weightings (per-position, w2 <= w1 <= w3, transition:transversion in [1,6])
   left the `cmax` direction intact, but the tail-measure family was not re-run
   across that sweep.
2. Space 0 holds stop codons fixed and so cannot test stop placement. A
   mobile-stop null was added; it is not validated.
3. `[ASSUMED]` His net charge 0 at pH 7.4 in the composition ruler.
4. Annealing bounds are heuristic.
5. Three bugs were found and fixed: barring residues with `-inf` degenerated the
   statistic to a uniform 0.0000; `run2.py` parsed `sys.argv` at import; an
   earlier residual-based conditional test extrapolated outside the sample
   support and reversed sign spuriously. All documented.

## This is not a solved Nobel-level question

"Why this code table" remains open, and nothing here closes it. What this
exercise produced is: one transform-free structural fact (the code exposes ~61%
of its codons to above-p75 damage against ~48% for codes matching its mean, and
is beaten on that by 93-96% of them, while being no worse in severity); the
explanation that this breadth/depth split is what makes `cmax` disagree with
every risk measure and is the expected signature of average minimisation; one
independently reproduced literature number; and seven withdrawn claims.

## Reproduce

```bash
pip install biopython numpy aaindex   # NOT added to this project's dependencies
cd research/gcode-tail
python3 -I tailfamily.py 10000000     # the tail-measure family, ~5 min
python3 -I tailfamily.py 10000000 sq  # same under MS0
python3 -I tailfamily_allscales.py 200000  # the family x 548 rulers, ~17 min
python3 -I decompose.py 10000000      # breadth vs depth, ~4 min
python3 -I decompose.py 10000000 sq   # same under MS0
python3 -I aaindex_sweep.py 200000    # polar requirement + all 548 scales, ~20 min
python3 -I polar_deep.py 10000000     # conditional cmax test, ~7 min
python3 -I diag.py                    # worst-case substitutions
python3 -I run2.py 50000 200000       # 3 nulls x 4 metrics + annealed controls
python3 -I jackknife.py               # leave-one-out on two rulers
python3 -I robust.py 150              # swept ruler x mistranslation families
python3 -I robust_jack.py 20          # localisation across that family
python3 -I variants.py 30             # the 27 natural codes
```
